# 003: Recording and video

2026-12-22. Phase 3 of the spec.

## Decisions

| Topic | Decision |
| --- | --- |
| Video host (open decision 8) | Cloudflare R2 in the EU, with our own HLS made by ffmpeg in the worker |
| Speech to text | faster-whisper (`small`, int8, CPU) in the worker. Voices never leave our servers |
| Moderation until Phase 8 | A person approves every video in Supabase Studio |
| Recording on the web (open decision 9) | App only. The web says "Record your video in the app" |
| Device check (App Attest, Play Integrity) | Before the beta, once the Play Console and Apple accounts exist |

## How it works

```
app: start_recording() → two words → record 20 s to 2 min → resumable upload → finish_recording()
worker: probe → whisper → both words said? → HLS 480/720/360 + poster → media store → 'review'
team: approve in Studio → 'ready' → raw file deleted
app: URLs signed by Postgres → Cloudflare Worker checks the signature → R2
```

- **Two words, not one.** With one word out of 100, someone could prepare 100 fake videos in advance. With two
  there are about 10,000 combinations. The words are spelled the same in English, Spanish and Catalan, so the
  check works whatever language people speak.
- **Reading out the list fails.** The list is public in this repo. A video that says more than 3 other words from
  it is rejected, so one video can't cover every combination.
- **Whisper gets no hint.** Given the words as a prompt, it would "hear" them.
- **The upload goes to a private `raw` bucket.** People can only create `raw/{user_id}/{video_id}.mp4` for their
  own video, while it waits for its upload and within `app_config.upload_deadline`. They can't read, replace or
  delete it. The raw file is deleted once the video is approved or rejected.
- **Metadata is removed** when the video is converted: phones store the place it was recorded.
- **The worker connects as the `worker` role**, which can only call the six functions it needs. It has no
  service key.

## Playback URLs

`{media_base_url}/v1/{expires}/{signature}/{video_id}/{file}`

- `signature` is the HMAC-SHA256 of `{expires}/{video_id}`, base64url without padding, with the key
  `media_signing_key` in Supabase Vault. Postgres signs (`private.media_url`). The Cloudflare Worker
  (`backend/media/worker.js`) checks in production and the Python worker's `/v1` route checks locally. A
  shared test value keeps all three in step.
- `expires` is the next full hour plus one hour. URLs stay the same for an hour, so the CDN and players can cache
  them. Segment URLs in the playlists are relative, so the token carries over without rewriting them.
- Chrome, Safari, Android and iOS play HLS natively. Firefox doesn't yet: hls.js in Phase 12 if that matters.

## Reviewing videos

In Studio's SQL editor:

```sql
select id, duration_s, language, transcript, private.media_url(id, 'master.m3u8') as watch
from videos where status = 'review' order by uploaded_at;

select private.review_video('<video id>', true);  -- false turns it down; the person is asked for a new one
```

Open the `watch` link in Safari, Chrome or VLC.

## Setting up production

- **R2:** a bucket `onelove-media` in the EU jurisdiction, and an access key for the worker.
- **Cloudflare Worker:** `cd backend/media && npx wrangler deploy`, then `npx wrangler secret put MEDIA_SIGNING_KEY`.
- **Supabase:** `select vault.create_secret('<random key>', 'media_signing_key');` with the same key, a password
  for the `worker` role, and `app_config.media_base_url` set to the Worker's address.
- **Worker:** its environment as in the Makefile's `WORKER_ENV`, with `MEDIA_*` pointing at R2.

## Needed before real people sign up

- The device check, which also enforces "app only" on the server.
- Automatic moderation and age estimation (Phase 8). Until then every video waits for a person.
- Where the worker runs (EU), with its database password and storage keys.
- Deleting a person's media from R2 when they delete their account (Phase 8).
