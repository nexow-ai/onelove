FROM ghcr.io/astral-sh/uv:python3.13-bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends ffmpeg && rm -rf /var/lib/apt/lists/*
WORKDIR /srv
ENV UV_COMPILE_BYTECODE=1 UV_LINK_MODE=copy HF_HOME=/srv/models
COPY pyproject.toml uv.lock ./
RUN uv sync --locked --no-dev
# The speech model is part of the image, so the worker never downloads anything while it runs.
RUN .venv/bin/python -c "from faster_whisper import WhisperModel; WhisperModel('small', compute_type='int8')"
ENV HF_HUB_OFFLINE=1
COPY app app
USER nobody
EXPOSE 8000
# The environment is ready: call it directly, so nothing needs to be writable at runtime.
CMD [".venv/bin/uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
