// Serves HLS and posters from R2 to whoever holds a link signed by Postgres (private.media_url):
// /v1/{expires}/{signature}/{video_id}/{file}. MEDIA_SIGNING_KEY is the key in Supabase Vault.
// On a developer's computer the worker's /v1 route does the same (backend/worker/app/main.py).
// ponytail: every request reads R2; put the Cache API in front if R2 reads start to cost.

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/;
const FILE = /^(\d+\/)?[\w-]+\.(m3u8|ts|jpg)$/; // master.m3u8, poster.jpg, 480/index.m3u8, 480/003.ts

export async function token(key, videoId, expires) {
  const encode = (text) => new TextEncoder().encode(text);
  const hmac = await crypto.subtle.importKey("raw", encode(key), { name: "HMAC", hash: "SHA-256" }, false, ["sign"]);
  const signature = new Uint8Array(await crypto.subtle.sign("HMAC", hmac, encode(`${expires}/${videoId}`)));
  return btoa(String.fromCharCode(...signature)).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}

// The object's key in R2, or null.
export async function allowed(key, path, now = Date.now() / 1000) {
  const [, version, expires, signature = "", videoId, ...rest] = path.split("/");
  const file = rest.join("/");
  if (version !== "v1" || !/^\d+$/.test(expires) || Number(expires) < now) return null;
  if (!UUID.test(videoId) || !FILE.test(file)) return null;
  const expected = await token(key, videoId, expires);
  let difference = expected.length ^ signature.length;
  for (let i = 0; i < expected.length; i++) difference |= expected.charCodeAt(i) ^ signature.charCodeAt(i);
  return difference === 0 ? `${videoId}/${file}` : null;
}

export default {
  async fetch(request, env) {
    if (request.method !== "GET" && request.method !== "HEAD") return new Response(null, { status: 405 });
    const key = await allowed(env.MEDIA_SIGNING_KEY, new URL(request.url).pathname);
    if (!key) return new Response(null, { status: 403 });
    const object = await env.MEDIA.get(key);
    if (!object) return new Response(null, { status: 404 });
    const headers = new Headers();
    object.writeHttpMetadata(headers);
    // The link expires within two hours; the files themselves never change.
    headers.set("cache-control", "public, max-age=3600");
    headers.set("access-control-allow-origin", "*");
    headers.set("etag", object.httpEtag);
    return new Response(request.method === "HEAD" ? null : object.body, { headers });
  },
};
