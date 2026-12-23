from app.main import allowed, token

VIDEO = "00000000-0000-4000-8000-000000000001"


def test_same_signature_as_postgres_and_cloudflare():
    # 005_recording.test.sql and backend/media/worker.test.js check the same value.
    assert token("test-key", VIDEO, 1767225600) == "YTTKANhuMWHW8xaebvQLJWzihvpavN7LwZkz6B1uBv0"


def test_links():
    sig = token("key", VIDEO, 2000)
    assert allowed("key", "2000", sig, VIDEO, "480/003.ts", now=1000)
    assert allowed("key", "2000", sig, VIDEO, "poster.jpg", now=1000)
    assert not allowed("key", "2000", sig, VIDEO, "poster.jpg", now=2001), "expired"
    assert not allowed("key", "3000", sig, VIDEO, "poster.jpg", now=1000), "longer than signed"
    assert not allowed("other", "2000", sig, VIDEO, "poster.jpg", now=1000), "another key"
    other = "00000000-0000-4000-8000-000000000002"
    assert not allowed("key", "2000", sig, other, "poster.jpg", now=1000), "another video"
    for file in ("../x.jpg", "480/../../x.ts", "secret.txt", "a/b/c.ts", ""):
        assert not allowed("key", "2000", sig, VIDEO, file, now=1000), file
