"""Video work with ffmpeg. No Python packages, so tool/seed_media.py uses it too."""

import base64
import json
import subprocess
from pathlib import Path

# Short side of each HLS rendition and its bitrate. Players start with the first one listed.
RENDITIONS = {480: "1200k", 720: "2500k", 360: "700k"}


def probe(path: Path) -> dict:
    """Length in seconds, which tracks there are and the picture's short side. Raises on an unreadable file."""
    out = subprocess.run(
        ["ffprobe", "-v", "error", "-show_entries", "format=duration:stream=codec_type,width,height", "-of", "json"]
        + [str(path)],
        capture_output=True,
        text=True,
        check=True,
    ).stdout
    info = json.loads(out)
    streams = info.get("streams", [])
    video = next((s for s in streams if s.get("codec_type") == "video"), None)
    return {
        "duration": float(info.get("format", {}).get("duration", 0)),
        "video": video is not None,
        "audio": any(s.get("codec_type") == "audio" for s in streams),
        "short_side": min(video["width"], video["height"]) if video else 0,
    }


def transcode(source: Path, out: Path, short_side: int) -> None:
    """HLS in out/: master.m3u8, one folder per rendition (never larger than the source), and poster.jpg.

    Metadata is dropped: phones write where a video was recorded into it.
    """
    sizes = [s for s in RENDITIONS if s <= short_side] or [short_side - short_side % 2]
    split = f"[0:v]split={len(sizes)}" + "".join(f"[s{i}]" for i in range(len(sizes)))
    scales = [f"[s{i}]scale='if(gt(iw,ih),-2,{s})':'if(gt(iw,ih),{s},-2)'[v{i}]" for i, s in enumerate(sizes)]
    args = ["ffmpeg", "-v", "error", "-y", "-i", str(source), "-map_metadata", "-1"]
    args += ["-filter_complex", ";".join([split, *scales])]
    for i, size in enumerate(sizes):
        rate = RENDITIONS.get(size, "700k")
        args += [
            "-map",
            f"[v{i}]",
            "-map",
            "0:a:0",
            f"-b:v:{i}",
            rate,
            f"-maxrate:v:{i}",
            rate,
            f"-bufsize:v:{i}",
            rate,
        ]
    args += ["-c:v", "libx264", "-preset", "veryfast", "-profile:v", "main", "-pix_fmt", "yuv420p", "-r", "30"]
    args += ["-force_key_frames", "expr:gte(t,n_forced*4)", "-c:a", "aac", "-b:a", "96k", "-ac", "1"]
    args += ["-f", "hls", "-hls_time", "4", "-hls_playlist_type", "vod", "-master_pl_name", "master.m3u8"]
    args += ["-hls_segment_filename", f"{out}/%v/%03d.ts"]
    args += ["-var_stream_map", " ".join(f"v:{i},a:{i},name:{s}" for i, s in enumerate(sizes)), f"{out}/%v/index.m3u8"]
    out.mkdir(parents=True, exist_ok=True)
    subprocess.run(args, check=True, capture_output=True)

    poster = f"scale='if(gt(iw,ih),-2,{min(720, short_side)})':'if(gt(iw,ih),{min(720, short_side)},-2)'"
    subprocess.run(
        ["ffmpeg", "-v", "error", "-y", "-ss", "1", "-i", str(source), "-map_metadata", "-1", "-frames:v", "1"]
        + ["-vf", poster, "-q:v", "4", str(out / "poster.jpg")],
        check=True,
        capture_output=True,
    )


def blur(poster: Path) -> str:
    """A tiny, blurred copy as a data URI: all the waiting line shows of someone."""
    jpeg = subprocess.run(
        ["ffmpeg", "-v", "error", "-i", str(poster), "-vf", "scale=18:-2,gblur=sigma=1.5", "-q:v", "8"]
        + ["-f", "image2", "-c:v", "mjpeg", "-"],
        capture_output=True,
        check=True,
    ).stdout
    return "data:image/jpeg;base64," + base64.b64encode(jpeg).decode()
