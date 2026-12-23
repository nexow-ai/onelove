# /// script
# requires-python = ">=3.12"
# dependencies = ["pillow>=11"]
# ///
"""Draws a short video for every seeded person: brand gradients and cartoon faces, nobody real.

Each becomes HLS and a poster in seed-media/{video_id}/, made by the worker's own code, like a real
recording. Run with `make seed-media`. Needs ffmpeg. Videos that already exist are kept.
"""

import random
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).parent.parent
sys.path.insert(0, str(ROOT / "backend/worker"))
from app.media import transcode

OUT = ROOT / "backend/supabase/seed-media"
VIDEOS = 44  # as many as seed.sql uses
SIZE = W, H = 540, 960

BACKGROUNDS = [("#FF8CC8", "#FF3EA5"), ("#8C9BFF", "#3D5AFE"), ("#E6FFA0", "#A5DC1E")]
SKIN = ["#F6D3BC", "#EBBF9B", "#C98F63", "#8D5A3B"]
HAIR = ["#2A1B17", "#5A3825", "#C89550", "#A8432F", "#111111"]
CLOTHES = ["#111111", "#22364D", "#F4F0EA", "#C8FF3D", "#3D5AFE", "#FF3EA5"]


def gradient(top, bottom):
    strip = Image.new("RGB", (1, 2))
    strip.putpixel((0, 0), Image.new("RGB", (1, 1), top).getpixel((0, 0)))
    strip.putpixel((0, 1), Image.new("RGB", (1, 1), bottom).getpixel((0, 0)))
    return strip.resize(SIZE, Image.Resampling.BILINEAR)


def person(rng):
    skin, hair, clothes = rng.choice(SKIN), rng.choice(HAIR), rng.choice(CLOTHES)
    image = Image.new("RGBA", SIZE)
    draw = ImageDraw.Draw(image)
    line = {"outline": "#111111", "width": 7}
    if rng.random() < 0.5:  # long hair behind the shoulders
        draw.rounded_rectangle((130, 250, 410, 760), 130, fill=hair, **line)
    draw.ellipse((40, 640, 500, 1240), fill=clothes, **line)
    draw.rounded_rectangle((225, 540, 315, 700), 40, fill=skin, **line)
    draw.ellipse((160, 270, 380, 590), fill=skin, **line)
    draw.pieslice((150, 235, 390, 500), 180, 360, fill=hair, **line)
    for x in (225, 315):
        draw.ellipse((x - 11, 425, x + 11, 450), fill="#111111")
    draw.arc((225, 465, 315, 535), 20, 160, fill="#111111", width=8)
    return image


def make(number):
    folder = OUT / f"00000000-0000-4000-8000-{number:012}"  # the ids seed.sql gives
    if (folder / "master.m3u8").exists():
        return
    rng = random.Random(number)
    video, background, face = (OUT / f"{number:02}{end}" for end in (".mp4", "-bg.png", "-face.png"))
    back, front = gradient(*BACKGROUNDS[number % 3]), person(rng)
    back.save(background)
    front.save(face)
    # The person sways and a quiet note plays, so playback, looping and sound can be checked.
    subprocess.run(
        ["ffmpeg", "-v", "error", "-y", "-threads", "2"]
        + ["-loop", "1", "-r", "24", "-t", "4", "-i", background, "-loop", "1", "-r", "24", "-t", "4", "-i", face]
        + ["-f", "lavfi", "-t", "4", "-i", f"sine=frequency={220 + 12 * number}:sample_rate=44100"]
        + ["-filter_complex", "[0][1]overlay=x='22*sin(PI*t/2)':y='12*sin(PI*t)'[v];[2]volume=0.15[a]"]
        + ["-map", "[v]", "-map", "[a]", "-c:v", "libx264", "-preset", "veryfast", "-crf", "30", "-pix_fmt", "yuv420p"]
        + ["-c:a", "aac", "-b:a", "48k", "-movflags", "+faststart", "-shortest", video],
        check=True,
    )
    transcode(video, folder, min(SIZE))
    for temporary in (video, background, face):
        temporary.unlink()


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    for old in [*OUT.glob("*.mp4"), *OUT.glob("*.jpg")]:  # the layout before Phase 3
        old.unlink()
    with ThreadPoolExecutor(3) as pool:
        list(pool.map(make, range(1, VIDEOS + 1)))
    print(f"{VIDEOS} videos in {OUT}")
