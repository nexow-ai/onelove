// node --test backend/media
import assert from "node:assert/strict";
import { test } from "node:test";
import worker, { allowed, token } from "./worker.js";

const VIDEO = "00000000-0000-4000-8000-000000000001";

test("the same signature as Postgres and the worker", async () => {
  // 005_recording.test.sql and backend/worker/tests/test_media_links.py check the same value.
  assert.equal(await token("test-key", VIDEO, 1767225600), "YTTKANhuMWHW8xaebvQLJWzihvpavN7LwZkz6B1uBv0");
});

test("links", async () => {
  const sig = await token("key", VIDEO, 2000);
  assert.equal(await allowed("key", `/v1/2000/${sig}/${VIDEO}/480/003.ts`, 1000), `${VIDEO}/480/003.ts`);
  assert.equal(await allowed("key", `/v1/2000/${sig}/${VIDEO}/poster.jpg`, 2001), null, "expired");
  assert.equal(await allowed("key", `/v1/3000/${sig}/${VIDEO}/poster.jpg`, 1000), null, "longer than signed");
  assert.equal(await allowed("other", `/v1/2000/${sig}/${VIDEO}/poster.jpg`, 1000), null, "another key");
  const other = "00000000-0000-4000-8000-000000000002";
  assert.equal(await allowed("key", `/v1/2000/${sig}/${other}/poster.jpg`, 1000), null, "another video");
  assert.equal(await allowed("key", `/v1/2000/${sig.slice(1)}/${VIDEO}/poster.jpg`, 1000), null, "a cut signature");
  for (const file of ["../x.jpg", "480/../../x.ts", "secret.txt", "a/b/c.ts", ""]) {
    assert.equal(await allowed("key", `/v1/2000/${sig}/${VIDEO}/${file}`, 1000), null, file);
  }
});

test("serves from R2", async () => {
  const expires = Math.floor(Date.now() / 1000) + 3600;
  const base = `https://media.example.test/v1/${expires}/${await token("key", VIDEO, expires)}/${VIDEO}`;
  const env = {
    MEDIA_SIGNING_KEY: "key",
    MEDIA: {
      get: async (key) =>
        key === `${VIDEO}/master.m3u8`
          ? {
              body: "#EXTM3U",
              httpEtag: '"1"',
              writeHttpMetadata: (headers) => headers.set("content-type", "application/vnd.apple.mpegurl"),
            }
          : null,
    },
  };
  const found = await worker.fetch(new Request(`${base}/master.m3u8`), env);
  assert.equal(found.status, 200);
  assert.equal(await found.text(), "#EXTM3U");
  assert.equal(found.headers.get("content-type"), "application/vnd.apple.mpegurl");
  assert.equal(found.headers.get("access-control-allow-origin"), "*");
  assert.equal((await worker.fetch(new Request(`${base}/poster.jpg`), env)).status, 404, "not in R2");
  assert.equal((await worker.fetch(new Request(`${base}/master.m3u8`, { method: "POST" }), env)).status, 405);
  const forged = base.replace(/\/v1\/\d+\//, `/v1/${expires + 10}/`);
  assert.equal((await worker.fetch(new Request(`${forged}/master.m3u8`), env)).status, 403, "a changed expiry");
});
