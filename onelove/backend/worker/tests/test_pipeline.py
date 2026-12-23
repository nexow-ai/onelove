"""The whole pipeline on two clips, against the local stack and the real whisper model: `make test-pipeline`.

The clips' voices are made with espeak-ng (tests/fixtures/README).
"""

import os
import subprocess
import uuid
from pathlib import Path

import psycopg
import pytest
from fastapi.testclient import TestClient

from app import pipeline

pytestmark = pytest.mark.pipeline

ADMIN = "postgresql://postgres:postgres@127.0.0.1:55322/postgres"
FIXTURES = Path(__file__).parent / "fixtures"


def keys(store, prefix: str) -> list[str]:
    client, bucket = store
    return sorted(o["Key"] for o in client.list_objects_v2(Bucket=bucket, Prefix=prefix).get("Contents", []))


@pytest.fixture
def person():
    raw, media = pipeline.store("RAW"), pipeline.store("MEDIA")
    uid = uuid.uuid4()
    with psycopg.connect(ADMIN, autocommit=True) as db:
        db.execute("insert into auth.users (id, email) values (%s, %s)", (uid, f"{uid}@pipeline.example.test"))
        db.execute("insert into public.profiles (id, birthdate) values (%s, '1995-01-01')", (uid,))
        yield db, uid, raw, media
        videos = [v for (v,) in db.execute("select id from public.videos where user_id = %s", (uid,)).fetchall()]
        db.execute("delete from auth.users where id = %s", (uid,))
        for client, bucket, prefix in [(*raw, f"{uid}/")] + [(*media, f"{v}/") for v in videos]:
            for key in keys((client, bucket), prefix):
                client.delete_object(Bucket=bucket, Key=key)


def upload(db, raw, uid, voice: str, folder: Path) -> uuid.UUID:
    """A 22-second portrait clip with the voice, uploaded and queued as the app would."""
    video = uuid.uuid4()
    clip = folder / f"{video}.mp4"
    subprocess.run(
        ["ffmpeg", "-v", "error", "-f", "lavfi", "-i", "testsrc2=size=720x1280:rate=30", "-i", FIXTURES / voice]
        + ["-af", "apad", "-t", "22", "-c:v", "libx264", "-preset", "ultrafast", "-c:a", "aac", clip],
        check=True,
    )
    client, bucket = raw
    client.upload_file(str(clip), bucket, f"{uid}/{video}.mp4")
    db.execute(
        "insert into public.videos (id, user_id, status, liveness_words, raw_path, uploaded_at)"
        " values (%s, %s, 'uploaded', '{piano,cactus}', %s, now())",
        (video, uid, f"{uid}/{video}.mp4"),
    )
    return video


def test_pipeline(person, tmp_path):
    db, uid, raw, media = person
    said = upload(db, raw, uid, "says_piano_cactus.ogg", tmp_path)
    silent = upload(db, raw, uid, "says_no_words.ogg", tmp_path)

    with psycopg.connect(os.environ["DATABASE_URL"], autocommit=True) as worker:
        pipeline.work_once(worker, raw, media)

        outcome = db.execute(
            "select id, status, reject_reason, transcript from public.videos where user_id = %s", (uid,)
        ).fetchall()
        assert {v: (s, r) for v, s, r, _ in outcome} == {said: ("review", None), silent: ("rejected", "liveness")}
        assert "piano" in next(t for v, _, _, t in outcome if v == said).lower()
        # The rejected raw file is gone. The other stays until a person has watched it.
        assert keys(raw, f"{uid}/") == [f"{uid}/{said}.mp4"]
        assert keys(media, f"{silent}/") == []

        # It plays as HLS through a signed link, the way the app gets it.
        from app.main import app

        client = TestClient(app)
        url = db.execute("select private.media_url(%s, 'master.m3u8')", (said,)).fetchone()[0]
        master = client.get("/" + url.split("/", 3)[3])
        assert master.status_code == 200
        assert {"480/index.m3u8", "720/index.m3u8", "360/index.m3u8"} <= set(master.text.split())
        variant = client.get("/" + url.split("/", 3)[3].replace("master.m3u8", "480/index.m3u8"))
        segment = variant.text.split()[-2]  # the last segment, before #EXT-X-ENDLIST
        assert client.get("/" + url.split("/", 3)[3].replace("master.m3u8", f"480/{segment}")).status_code == 200

        # Approved: the raw file goes too.
        db.execute("select private.review_video(%s, true)", (said,))
        pipeline.sweep(worker, raw, media)
        assert keys(raw, f"{uid}/") == []
        assert f"{said}/poster.jpg" in keys(media, f"{said}/")
