"""Checks uploaded recordings one at a time: length, both liveness words, then HLS for the media store.

The rules for the queue live in Postgres (the recording migration); this file only does the work.
Started by main.py when DATABASE_URL is set.

Settings, from the environment:
  DATABASE_URL                       as the `worker` role
  RAW_S3_URL, RAW_S3_KEY_ID, RAW_S3_SECRET, RAW_S3_REGION, RAW_BUCKET (raw)          Supabase Storage
  MEDIA_S3_URL, MEDIA_S3_KEY_ID, MEDIA_S3_SECRET, MEDIA_S3_REGION, MEDIA_BUCKET (media)  R2
  WHISPER_MODEL (small)
"""

import functools
import itertools
import logging
import os
import re
import subprocess
import tempfile
import time
import unicodedata
from difflib import SequenceMatcher
from pathlib import Path

import boto3
import numpy
import psycopg
from botocore.config import Config
from botocore.exceptions import BotoCoreError, ClientError

from app import media

log = logging.getLogger("pipeline")

MIN_SECONDS, MAX_SECONDS = 20, 120
# Words from the list someone may say besides their two. More means they're reading the list out.
EXTRA_WORDS = 3
TYPES = {".m3u8": "application/vnd.apple.mpegurl", ".ts": "video/mp2t", ".jpg": "image/jpeg"}


def store(kind: str):
    """An S3 client and bucket for RAW or MEDIA."""

    def env(name, default=None):
        return os.environ.get(f"{kind}_S3_{name}", default)

    client = boto3.client(
        "s3",
        endpoint_url=env("URL"),
        aws_access_key_id=env("KEY_ID"),
        aws_secret_access_key=env("SECRET"),
        region_name=env("REGION", "auto"),
        config=Config(s3={"addressing_style": "path"}),
    )
    return client, os.environ.get(f"{kind}_BUCKET", kind.lower())


def words_in(text: str) -> list[str]:
    """Lowercase words without accents. Neighbours are joined too, for a word heard as two ("cac tus")."""
    plain = unicodedata.normalize("NFKD", text.lower()).encode("ascii", "ignore").decode()
    words = re.findall(r"[a-z0-9]+", plain)
    return words + [a + b for a, b in itertools.pairwise(words)]


def said(words: list[str], transcript: str, all_words: list[str]) -> bool:
    """Both words were said, and not half the list."""
    spoken = words_in(transcript)
    heard = {w for w in all_words if any(SequenceMatcher(None, w, s).ratio() >= 0.8 for s in spoken)}
    return set(words) <= heard and len(heard - set(words)) <= EXTRA_WORDS


@functools.cache
def whisper():
    from faster_whisper import WhisperModel

    return WhisperModel(os.environ.get("WHISPER_MODEL", "small"), device="cpu", compute_type="int8")


def transcribe(path: Path) -> tuple[str, str]:
    # ffmpeg decodes, as 16 kHz mono floats: faster-whisper 1.2.1's own decoder fails with PyAV 19.
    pcm = subprocess.run(
        ["ffmpeg", "-v", "error", "-i", str(path), "-ac", "1", "-ar", "16000", "-f", "f32le", "-"],
        capture_output=True,
        check=True,
    ).stdout
    # Never give whisper the words as a hint: it would hear them whether they were said or not.
    segments, info = whisper().transcribe(
        numpy.frombuffer(pcm, numpy.float32), beam_size=5, condition_on_previous_text=False
    )
    return " ".join(s.text.strip() for s in segments), info.language


def check(source: Path, words: list[str], all_words: list[str], out: Path) -> tuple[str, dict]:
    """("ok", details) with HLS in out/, or (reason, {}) for the person to record again."""
    try:
        info = media.probe(source)
    except subprocess.CalledProcessError:
        return "unreadable", {}
    if not (info["video"] and info["audio"]):
        return "unreadable", {}
    # The app counts 20 and 120 s from the start button; files run a little short or over.
    if info["duration"] < MIN_SECONDS - 1:
        return "too_short", {}
    if info["duration"] > MAX_SECONDS + 1:
        return "too_long", {}
    transcript, language = transcribe(source)
    if not said(words, transcript, all_words):
        return "liveness", {}
    media.transcode(source, out, info["short_side"])
    return "ok", {
        "duration_s": min(MAX_SECONDS, round(info["duration"])),
        "transcript": transcript,
        "language": language,
        "poster_blur": media.blur(out / "poster.jpg"),
    }


def process(db: psycopg.Connection, raw, media_store, job) -> None:
    video_id, raw_path, words, all_words = job
    (raw_client, raw_bucket), (media_client, media_bucket) = raw, media_store
    try:
        with tempfile.TemporaryDirectory() as tmp:
            source, out = Path(tmp) / "source", Path(tmp) / "out"
            raw_client.download_file(raw_bucket, raw_path, str(source))
            outcome, details = check(source, words, all_words, out)
            if outcome != "ok":
                db.execute("select private.video_rejected(%s, %s)", (video_id, outcome))
                log.info("%s rejected: %s", video_id, outcome)
                return
            for file in sorted(p for p in out.rglob("*") if p.is_file()):
                media_client.upload_file(
                    str(file),
                    media_bucket,
                    f"{video_id}/{file.relative_to(out)}",
                    ExtraArgs={
                        "ContentType": TYPES[file.suffix],
                        "CacheControl": "public, max-age=31536000, immutable",
                    },
                )
            db.execute(
                "select private.video_checked(%s, %s, %s, %s, %s)",
                (video_id, details["duration_s"], details["transcript"], details["language"], details["poster_blur"]),
            )
            log.info("%s waits for review", video_id)
    except Exception:
        log.exception("%s failed", video_id)
        db.execute("select private.video_failed(%s)", (video_id,))


def sweep(db: psycopg.Connection, raw, media_store) -> None:
    """Deletes raw files of decided videos and media of rejected or removed ones."""
    (raw_client, raw_bucket), (media_client, media_bucket) = raw, media_store
    for video_id, raw_path, delete_media in db.execute("select * from private.files_to_delete()").fetchall():
        try:
            if raw_path:
                raw_client.delete_object(Bucket=raw_bucket, Key=raw_path)
            if delete_media:
                # ponytail: one request per file (about 100 a video): Supabase Storage refuses boto3's batch delete.
                listed = media_client.list_objects_v2(Bucket=media_bucket, Prefix=f"{video_id}/").get("Contents", [])
                for file in listed:
                    media_client.delete_object(Bucket=media_bucket, Key=file["Key"])
        except (BotoCoreError, ClientError):
            log.exception("could not delete the files of %s; trying again next time", video_id)
            continue
        db.execute("select private.files_deleted(%s)", (video_id,))


def work_once(db: psycopg.Connection, raw, media_store) -> int:
    """Everything waiting now. Returns how many videos were checked."""
    sweep(db, raw, media_store)
    done = 0
    while job := db.execute("select * from private.claim_video()").fetchone():
        process(db, raw, media_store, job)
        done += 1
    sweep(db, raw, media_store)
    return done


def run() -> None:
    """Forever: woken by finish_recording's notification, and every 30 s anyway."""
    raw, media_store = store("RAW"), store("MEDIA")
    while True:
        try:
            with psycopg.connect(os.environ["DATABASE_URL"], autocommit=True) as db:
                db.execute("listen videos")
                while True:
                    work_once(db, raw, media_store)
                    for _ in db.notifies(timeout=30, stop_after=1):
                        pass
        except Exception:  # the database or a store went away: never stop for good
            log.exception("worker loop failed, starting again in 5 s")
            time.sleep(5)
