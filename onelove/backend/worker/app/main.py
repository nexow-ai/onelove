import base64
import hashlib
import hmac
import logging
import os
import re
import threading
import time
from contextlib import asynccontextmanager

from fastapi import FastAPI, HTTPException, Response

UUID = re.compile(r"[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}")
FILE = re.compile(r"(\d+/)?[\w-]+\.(m3u8|ts|jpg)")  # master.m3u8, poster.jpg, 480/index.m3u8, 480/003.ts


def token(key: str, video_id: str, expires: int) -> str:
    """The same signature as private.media_token in Postgres and backend/media/worker.js."""
    digest = hmac.new(key.encode(), f"{expires}/{video_id}".encode(), hashlib.sha256).digest()
    return base64.urlsafe_b64encode(digest).rstrip(b"=").decode()


def allowed(key: str, expires: str, signature: str, video_id: str, file: str, now: float | None = None) -> bool:
    return bool(
        expires.isdigit()
        and int(expires) >= (time.time() if now is None else now)
        and UUID.fullmatch(video_id)
        and FILE.fullmatch(file)
        and hmac.compare_digest(signature, token(key, video_id, int(expires)))
    )


@asynccontextmanager
async def lifespan(_: FastAPI):
    if os.environ.get("DATABASE_URL"):
        from app import pipeline

        logging.basicConfig(level=logging.INFO)
        threading.Thread(target=pipeline.run, daemon=True).start()
    yield


app = FastAPI(title="OneLove worker", docs_url=None, redoc_url=None, openapi_url=None, lifespan=lifespan)


@app.get("/health")
def health() -> dict[str, str]:
    return {"status": "ok"}


# On this computer only: what the Cloudflare Worker does in production, from the local `media` bucket.
if key := os.environ.get("MEDIA_SIGNING_KEY"):
    from app.pipeline import TYPES, store

    media_client, media_bucket = store("MEDIA")

    @app.get("/v1/{expires}/{signature}/{video_id}/{file:path}")
    def serve(expires: str, signature: str, video_id: str, file: str) -> Response:
        if not allowed(key, expires, signature, video_id, file):
            raise HTTPException(403)
        try:
            body = media_client.get_object(Bucket=media_bucket, Key=f"{video_id}/{file}")["Body"].read()
        except media_client.exceptions.NoSuchKey:
            raise HTTPException(404) from None
        return Response(
            body,
            media_type=TYPES[file[file.rindex(".") :]],
            headers={"Cache-Control": "public, max-age=3600", "Access-Control-Allow-Origin": "*"},
        )
