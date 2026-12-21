# OneLove — Implementation Plan

> For Claude Code. Put this file at `docs/PLAN.md` in the repo and reference it from `CLAUDE.md`.
> Work **one phase at a time, in order**. Each task ends with a **Done when** check: don't move on until it passes.
> If a decision below turns out wrong in practice, stop and ask before changing it.

---

## 0. What we're building

OneLove is a video-first dating app. Flutter for **iOS, Android and web** from one codebase.

**Core rules (source of truth for all logic):**

| Area | Rule |
| --- | --- |
| Onboarding | User records a **20–120 s** intro **in the app** (no uploads, ever). A random word is shown on screen; the user must say it (liveness). The AI pipeline transcribes the video and pre-fills the profile; the user confirms/edits every field and fills missing ones. Then the account is live and the video enters the feed. |
| More videos | Users can record extra videos (always in-app). Each is a separate feed item. |
| Feed | Full-screen vertical video. Swipe up/down (can go back). One **heart** button (bottom centre) = like. No dislike. A liked video stays in the feed and goes to the user's Liked list. Likes can be undone. |
| Fair queue | Priority = `total_views / days_since_join` (min 1 day). **Lowest goes first.** Queue is **per person**: when a person reaches the front, show their least-viewed video. No boosts, no virality. |
| Score | `score = 10 × likes / views` per video. Hidden until `views ≥ MIN_VIEWS_FOR_SCORE` (default 50). User score = mean of their scored videos. |
| Premium queue | Premium viewers draw from a second queue: videos with score ≥ (viewer's score − 1), plus unscored new videos, ordered by the same views-per-day rule. |
| Matching | A match happens on **videos**: A likes any video of B and B likes any video of A. One chat per pair of people; every matched video pair is pinned as context in that chat. Chat suggests openers from both transcripts. |
| **One match at a time** | **Free users: max 1 active match.** While matched they can still watch and like. New mutual likes go to a **waiting line** (shown as a count + blurred thumbnails). When the active match ends (either side ends it), the oldest waiting match activates. **Premium: several active matches** (`PREMIUM_MAX_ACTIVE`, default unlimited — see open decisions). |
| Soul-mate finder (Premium) | One AI pick **per day** until the user has an active soul-mate conversation; resumes when it ends. Candidates ranked **Premium users first**, then free. Signals: profile metadata, video score, appearance matched to the user's likes, voice embeddings, transcript meaning. If the Premium user likes the pick, the target gets a **priority notification** with the Premium user's most-liked video → Match / Not now. |
| Monetisation | Free with ads (full-screen video ad every 10 feed items, never in chat/onboarding). Premium €50/month: multi-match, daily Soul-mate pick, filtered feed, no ads. |
| Trust | Recorded-live only, liveness word, device integrity (App Attest / Play Integrity), moderation before publishing, report/block everywhere, 18+, EU hosting, GDPR export/delete. |

---

## 1. Tech stack

> Use the latest **stable** versions at the time you start; don't pin from memory. Run `flutter --version` and check pub.dev before adding a package.

### Client — one Flutter project (`apps/onelove`)
| Concern | Choice |
| --- | --- |
| Targets | iOS, Android, Web (Flutter Web for the website + web app) |
| State | `flutter_riverpod` (+ `riverpod_generator`) |
| Routing | `go_router` (deep links for match notifications) |
| Models | `freezed` + `json_serializable` |
| Backend SDK | `supabase_flutter` |
| Camera / recording | `camera` (record only; no gallery picker anywhere) |
| Playback | `video_player` with HLS; preload next 2 videos |
| Fonts / SVG | `google_fonts` (Unbounded, Bricolage Grotesque), `flutter_svg` |
| Push | `firebase_messaging` (FCM + APNs) |
| Payments | `purchases_flutter` (RevenueCat), entitlement `premium` |
| Ads | `google_mobile_ads` + UMP consent; `app_tracking_transparency` on iOS. Web: no ads at launch. |
| Integrity | App Attest (iOS) / Play Integrity (Android) via a small platform channel or package |
| Icons / splash | `flutter_launcher_icons`, `flutter_native_splash` (configs in the brand kit) |

### Backend
| Concern | Choice |
| --- | --- |
| Core | **Supabase, EU region** (Postgres + Auth + Realtime + Storage + Edge Functions). Business rules live in **Postgres functions (RPC)** with **RLS on every table**. |
| Geo | PostGIS for distance filters |
| Worker | **Python (FastAPI + a job queue, e.g. Redis-backed)** in an EU region (Cloud Run / Fly.io / Hetzner). Does: transcode, STT, liveness, LLM extraction, moderation, embeddings, Soul-mate jobs, openers. |
| Video | Raw upload to Supabase Storage (private bucket) → worker transcodes to **HLS** with ffmpeg → **Cloudflare R2 + CDN** with signed URLs. (Alternative: Mux, EU. Decide in Phase 3.) |
| Vector DB | **Qdrant** (EU; Qdrant Cloud or self-hosted). One point per video, named vectors `visual`, `voice`, `text` + payload filters. |
| AI | STT: Whisper-class model (self-hosted `faster-whisper` or an EU API). LLM for field extraction + openers: Claude API, JSON schema output. Visual embeddings: SigLIP/CLIP-class on sampled frames. Voice: speaker-embedding model (ECAPA/WavLM-class). Text: multilingual embedding model. Keep every provider behind an interface. |
| Moderation | Provider behind an interface (nudity, violence, minors, spam) + human review queue. |
| Secrets | Infisical (or Supabase Vault). Never commit keys; add `gitleaks` to CI. |
| Analytics | Privacy-friendly, EU (e.g. PostHog EU). |

---

## 2. Repository layout

```
onelove/
├── CLAUDE.md                      # conventions + pointer to docs/PLAN.md
├── docs/PLAN.md                   # this file
├── apps/onelove/                  # Flutter app (ios/, android/, web/)
│   ├── lib/
│   │   ├── main_dev.dart | main_prod.dart
│   │   ├── app/ (router, bootstrap, env)
│   │   ├── features/
│   │   │   ├── auth/ onboarding/ recording/ profile/
│   │   │   ├── feed/ likes/ matches/ chat/
│   │   │   ├── premium/ soulmate/ ads/
│   │   │   ├── safety/ (report, block) settings/ (privacy, export, delete)
│   │   │   └── landing/ (web-only marketing routes)
│   │   └── shared/ (api, models, utils)
│   └── assets/branding/           # from OneLove-Brand-Kit.zip
├── packages/onelove_ui/           # design system package (tokens, theme, sticker widgets)
├── backend/
│   ├── supabase/
│   │   ├── migrations/            # SQL, one file per change
│   │   ├── functions/             # Edge Functions (webhooks: RevenueCat, worker callbacks)
│   │   ├── tests/                 # pgTAP tests for RPCs and RLS
│   │   └── seed.sql
│   └── worker/                    # Python service
│       ├── app/ (api, jobs, providers/, pipelines/)
│       └── tests/
└── .github/workflows/             # flutter, supabase, worker CI
```

---

## 3. Design system (`packages/onelove_ui`)

From the OneLove brand book:

- **Colours:** lime `#C8FF3D`, hot pink `#FF3EA5`, blue `#3D5AFE`, ink `#111111`, white. Text on lime/pink = ink; text on blue = white. Pink text on white = `#B8006E`.
- **Type:** Unbounded Black (display, big numbers), Bricolage Grotesque (UI; ExtraBold for tags/buttons).
- **Sticker look:** 3 px ink border, radius 10 (chips) / 16 (inputs) / 28 (cards), **hard shadow** `Offset(4,4)` ink, **no blur**, optional tilt −4°…+3°.
- Widgets to build: `OLTheme` (light/dark), `StickerBox`, `StickerTag` (name tag), `StickerChip`, `StickerButton`, `HeartLikeButton` (lime SVG heart, pop to 1.2× on tap, respects reduced motion), `MatchBadge` ("1/1"), `FairQueueChip`, `RecordedLiveBadge`, `OLLogo` (mark / wordmark / match mark from SVG).

**Done when:** a `widgetbook`-style gallery screen shows every widget in light and dark; golden tests pass.

---

## 4. Data model (Postgres)

All tables have RLS. `auth.users` is the identity; `profiles.id = auth.users.id`.

```sql
profiles(id uuid pk, display_name text, birthdate date, gender text, interested_in text[],
         city text, location geography(point), job text, interests text[], looking_for text,
         is_premium bool default false, premium_until timestamptz,
         joined_at timestamptz default now(), total_views bigint default 0,
         status text check (status in ('onboarding','live','suspended','deleted')))

user_prefs(user_id pk fk, age_min int, age_max int, max_distance_km int, genders text[])

consents(user_id fk, kind text,               -- 'terms','biometric_matching','ads_personalised',...
         granted bool, granted_at timestamptz, version text)

videos(id uuid pk, user_id fk, status text,   -- 'uploaded','processing','rejected','ready','removed'
       duration_s int, liveness_word text, liveness_passed bool,
       hls_url text, poster_url text, transcript text, language text,
       views int default 0, likes int default 0,
       score numeric generated always as (case when views>=50 then 10.0*likes/views end) stored,
       created_at timestamptz)

video_views(video_id fk, viewer_id fk, watched_ms int, created_at timestamptz,
            primary key (video_id, viewer_id))  -- one counted view per viewer per video

likes(liker_id fk, video_id fk, created_at timestamptz, primary key (liker_id, video_id))

matches(id uuid pk, user_a uuid, user_b uuid,   -- user_a < user_b
        state text check (state in ('waiting','active','ended')),
        is_soulmate bool default false,
        activated_at timestamptz, ended_at timestamptz, ended_by uuid,
        created_at timestamptz, unique(user_a, user_b))

match_videos(match_id fk, video_a uuid, video_b uuid, created_at timestamptz)  -- every matched pair

messages(id uuid pk, match_id fk, sender_id fk, body text, created_at timestamptz)

soulmate_picks(id uuid pk, user_id fk, candidate_id fk, video_id fk, score numeric,
               pick_date date, action text check (action in ('pending','liked','skipped')),
               target_response text check (target_response in ('pending','matched','declined')),
               unique(user_id, pick_date))

subscriptions(user_id pk fk, entitlement text, active bool, expires_at timestamptz, source text)
reports(id, reporter_id, target_user_id, target_video_id, reason, created_at, status)
blocks(blocker_id, blocked_id, created_at, primary key(blocker_id, blocked_id))
openers(match_id fk, text text[], created_at)
```

**Done when:** migrations apply cleanly on a fresh project; pgTAP tests prove a user can only read their own matches/messages and public `ready` videos.

---

## 5. Core logic (Postgres RPCs + worker jobs)

### 5.1 Fair queue — `rpc get_feed(limit int default 10)`
1. Candidates = `profiles` with `status='live'`, matching the viewer's prefs **both ways** (gender, age, distance), excluding self, blocked either way, and users whose videos the viewer saw in the last `RESEE_DAYS`.
2. `priority = total_views / greatest(1, days_since(joined_at))`. Order **ascending**, tiebreak random.
3. For each candidate take their **least-viewed `ready` video**.
4. **Premium viewer:** filter to videos where `score is null or score >= viewer_score - 1`.
5. Return HLS URL (signed), poster, display fields, `liked_by_me`.
- A **view counts** once per viewer per video after `VIEW_MIN_MS` (default 2000 ms) watched: `rpc record_view(video_id, watched_ms)` updates `videos.views` and `profiles.total_views`.
- Insert an ad slot every 10th item client-side (free users only).

**Done when:** a simulation test with 1,000 synthetic users shows views per day per user converge (max/min ratio within a tolerance you report), and Premium filtering is verified.

### 5.2 Likes and matching — `rpc like_video(video_id)` / `rpc unlike_video(video_id)`
In **one transaction**:
1. Insert like; increment `videos.likes`.
2. Check whether the video owner has liked **any** video of the liker.
3. If mutual: upsert `matches` for the pair and add the `match_videos` row.
4. **Activation (one-match rule):**
   - `slots(user) = 1` if free, `PREMIUM_MAX_ACTIVE` if premium.
   - Lock both users' active-match counts (`select … for update`).
   - If **both** have a free slot → `state='active'`, notify both, enqueue openers job.
   - Else → `state='waiting'` (it appears in each user's waiting line).
5. Unlike removes the like; if the pair's match is `waiting` and no mutual video pairs remain, delete it. (An `active` match is not closed by an unlike — see open decisions.)

`rpc end_match(match_id)`: set `ended`, notify the other user ("This chat ended"), then for **each** of the two users run `promote_waiting(user)`, which activates the oldest waiting match where both sides now have a slot.

**Done when:** pgTAP tests cover: free user with active match gets new matches as `waiting`; ending promotes the oldest; premium gets several `active`; concurrent likes don't exceed slots (test with parallel sessions).

### 5.3 Chat
- Supabase Realtime on `messages` filtered by `match_id`; only `active` matches accept messages (RLS + check).
- Header shows all `match_videos` pairs; "1/1 MATCH" badge for free users.
- Openers: worker job takes both transcripts → LLM → 3 short openers in the users' language → `openers` table.

### 5.4 Onboarding and video pipeline
**Client:**
1. Camera screen: show a random word from a server list (`rpc start_recording()` returns `video_id` + `liveness_word`).
2. Record 20–120 s (enforce min/max in UI). No pause/gallery.
3. Resumable upload to private bucket `raw/{user_id}/{video_id}.mp4` + attestation token.

**Worker (`pipeline_video`):**
1. Verify attestation + duration + codec sanity.
2. Transcode to HLS (3 renditions max) + poster → R2; delete raw after success.
3. Extract audio → STT (+ language).
4. **Liveness:** the liveness word must appear in the transcript (fuzzy match) → else `rejected` with a retry prompt.
5. Moderation (frames + transcript) → flagged goes to human review.
6. First video only: LLM extraction into a strict JSON schema `{name, age, city, job, interests[], looking_for}` with null for unknown → `profile_draft`.
7. Embeddings (only if `biometric_matching` consent for visual/voice): sample ~1 frame/s → visual vector (mean); audio → voice vector; transcript → text vector → Qdrant upsert with payload `{user_id, video_id, gender, age, geo, is_premium, score, consent_flags}`.
8. Mark `ready`; push "Your video is live" (or open profile confirmation on first video).

**Client:** profile confirmation screen with "✦ from video" tags; missing fields highlighted; confirm → `status='live'`.

**Done when:** an end-to-end test records a video on a device/emulator, passes liveness, pre-fills fields and shows the video in another test user's feed.

### 5.5 Soul-mate finder (Premium) — daily job `soulmate_daily`
For each premium user **without** an active `is_soulmate` match and without today's pick:
1. **Taste query:** mean `visual` vector of videos they liked; their own `voice` and `text` vectors; their metadata.
2. Qdrant search with filters: mutual prefs, not blocked, not already matched/picked, `consent_flags.biometric_matching = true`, `ready`.
3. **Rank:** `fused = w_v·visual + w_a·voice + w_t·text + w_m·metadata_fit + w_s·score_norm`; start with equal weights; **Premium candidates first** (take the best Premium candidate if `fused ≥ PREMIUM_MIN_FUSED`, else best free).
4. Store `soulmate_picks`; push "Today's soul-mate pick".
- `rpc soulmate_like(pick_id)` → send the target a **priority notification** with the Premium user's most-liked video. `rpc soulmate_respond(pick_id, accept)` → accept creates a match with `is_soulmate=true` through the normal activation rules (see open decision on free slots).
- Picks pause while a soul-mate chat is active; resume the day after it ends.

**Done when:** with seeded test users, each premium user gets exactly one pick a day, Premium-first ordering is verified, and the like → notification → match flow works end to end.

---

## 6. Monetisation

- **RevenueCat:** products `premium_monthly` (€50) on App Store + Google Play; entitlement `premium`. Webhook → Edge Function → `subscriptions` + `profiles.is_premium`. The client reads entitlement for UI, but **the server is the source of truth** (slots, queues, ads).
- Paywall entry points: waiting-line card ("Want more than one match?"), Soul-mate teaser, filtered-feed toggle.
- **Ads:** free users only; full-screen video ad every 10th feed item; never in chat, onboarding or recording. UMP consent first; ATT prompt on iOS before personalised ads. Frequency caps server-configurable.

**Done when:** sandbox purchase flips a test user to premium within seconds, a second active match is allowed, ads disappear; cancellation reverts at expiry.

---

## 7. Safety, privacy and compliance

- **18+** at signup (birthdate) + age-estimation check in moderation; suspected minors are suspended pending review.
- **Consents** stored with version: terms, **biometric matching** (separate, explicit), personalised ads, notifications. Visual/voice embeddings are only created and searched with biometric consent; withdrawal deletes those vectors.
- **RLS** on every table; signed short-lived URLs for media; no public buckets.
- Report and block on every video, profile and chat; review queue in an internal admin view (Supabase dashboard or a small Flutter web admin route behind a role).
- **GDPR:** in-app data export (JSON + videos) and full account deletion (DB rows, storage, Qdrant points, RevenueCat alias) within 30 days; deletion removes videos from the feed immediately.
- EU regions for DB, storage, worker, vector DB, analytics.
- Rate limits on likes, reports and recordings; `gitleaks` + dependency scanning in CI.

---

## 8. Phases and tasks

> Tick tasks as you go. Each phase ends with a demo-able build.

### Phase 0 — Foundations
- [ ] Monorepo skeleton (layout in §2), `CLAUDE.md`, lint rules (`very_good_analysis` or `flutter_lints` strict), commit hooks.
- [ ] Flutter project with flavors `dev` / `prod` (bundle IDs, Firebase projects, Supabase URLs).
- [ ] Supabase EU projects (dev, prod); local Supabase via CLI.
- [ ] Worker skeleton (FastAPI, `/health`, job queue, Dockerfile).
- [ ] CI: `flutter analyze`, `flutter test`, `supabase db lint` + pgTAP, worker pytest, gitleaks.
- [ ] Brand kit: icons, splash, web manifest applied.
- **Done when:** CI is green and the app launches on iOS, Android and Chrome with the OneLove icon and splash.

### Phase 1 — Design system and app shell
- [ ] `packages/onelove_ui` (§3) with gallery + golden tests.
- [ ] Router with tabs: Feed · Likes · Match · Profile. Web landing route for signed-out visitors.
- **Done when:** gallery reviewed; navigation works on all three targets.

### Phase 2 — Auth and consent
- [ ] Sign in with Apple, Google and email OTP (Supabase Auth).
- [ ] Birthdate gate (18+), terms + privacy + biometric consent screens (biometric optional but explained).
- **Done when:** a new user reaches the recording screen; consents stored with versions.

### Phase 3 — Recording and video pipeline
- [ ] Camera screen with liveness word, 20–120 s limits, retake.
- [ ] Resumable upload + attestation.
- [ ] Worker: verify → transcode HLS → R2/CDN → STT → liveness → moderation.
- [ ] Decide Mux vs self-transcode (write the decision in `docs/decisions/`).
- **Done when:** a recorded video plays back as HLS from the CDN; a video without the liveness word is rejected with a clear retry message.

### Phase 4 — AI profile
- [ ] LLM extraction with strict JSON schema + validation.
- [ ] Confirmation screen ("✦ from video", missing fields).
- [ ] Extra videos flow.
- **Done when:** 10 test recordings in Spanish/English/Catalan produce correct drafts with no invented values (unknown = null).

### Phase 5 — Feed and fair queue
- [ ] `get_feed`, `record_view`, preload, swipe back, Fair queue chip, Recorded live badge.
- [ ] Score computation and user score.
- [ ] Premium queue filter (behind entitlement flag).
- **Done when:** simulation test (§5.1) passes; feed scrolls smoothly with ≤ 1 s start time on mid-range Android over 4G.

### Phase 6 — Likes, matching and one-match rule
- [ ] Heart button, Liked list, undo.
- [ ] `like_video` / `unlike_video` / `end_match` / `promote_waiting` with pgTAP + concurrency tests.
- [ ] Match screen: active match card, "1/1" badge, waiting line (count + blurred thumbnails), "End this match".
- [ ] "It's a match" moment with the match mark.
- **Done when:** all §5.2 tests pass and the full flow works between two devices.

### Phase 7 — Chat
- [ ] Realtime chat, pinned matched videos, openers, push notifications, read state.
- [ ] Report / block / end match from chat.
- **Done when:** messages arrive in < 1 s between devices; blocked users disappear everywhere.

### Phase 8 — Safety and privacy
- [ ] Report flows, review queue, suspension.
- [ ] Data export and account deletion (all stores).
- [ ] Age estimation in moderation.
- **Done when:** deletion test proves no rows, files or vectors remain for the user.

### Phase 9 — Premium and billing
- [ ] RevenueCat products, paywall, webhook, entitlement sync.
- [ ] Multi-match slots, filtered feed toggle, no ads.
- **Done when:** sandbox purchase/cancel flows pass on iOS and Android.

### Phase 10 — Soul-mate finder
- [ ] Qdrant collection + indexing from the pipeline (consent-aware).
- [ ] `soulmate_daily` job, pick screen, priority notification, respond flow.
- [ ] Offline evaluation: log pick → like → match → conversation length to tune weights.
- **Done when:** §5.5 checks pass with seeded data.

### Phase 11 — Ads
- [ ] UMP + ATT, ad slot every 10th item for free users, server-side frequency config.
- **Done when:** test ads show only for free users and never in chat/onboarding.

### Phase 12 — Web
- [ ] Landing page (brand, how it works, download links, legal pages) as Flutter Web routes; SEO meta from brand kit `head-snippet.html`.
- [ ] Web app: feed + chat + settings for signed-in users (recording: allow on web only if camera capture works reliably; otherwise send users to the app).
- **Done when:** Lighthouse performance ≥ 80 on the landing route; OG image shows when the link is shared.

### Phase 13 — Beta readiness
- [ ] Analytics events for the KPIs (time to first match by gender, onboarding completion, D1/D7/D30, ad revenue per user, infra cost per user).
- [ ] Crash reporting, alerting, backups, load test (feed RPC at 10× beta traffic).
- [ ] App Store / Play listing assets (icons from the brand kit), privacy labels, data-safety form.
- **Done when:** TestFlight + Play internal testing builds are live for the Barcelona beta.

---

## 9. Conventions for Claude Code

- Small PRs per task; conventional commits (`feat(feed): …`).
- **Never** bypass RLS with the service key in client code; service key only in the worker and Edge Functions.
- Business rules (slots, queues, scoring) live **server-side** in SQL/RPC; the client never decides who sees whom.
- Every RPC gets pgTAP tests; every widget in `onelove_ui` gets a golden test.
- Ask before adding a new dependency or external provider; write decisions to `docs/decisions/NNN-title.md`.
- Config values (`MIN_VIEWS_FOR_SCORE`, `VIEW_MIN_MS`, `RESEE_DAYS`, `PREMIUM_MAX_ACTIVE`, ad frequency, Soul-mate weights) live in a `app_config` table, not hard-coded.
- Copy follows the brand voice: short, direct, no pressure, no shaming.

---

## 10. Open decisions (ask Alex before implementing)

1. **Premium match limit:** unlimited, or a cap (e.g. 5)?
2. **Inactive matches:** does an active match end automatically after N days without messages?
3. **Both sides busy:** confirm a new match waits until **both** people have a free slot.
4. **Soul-mate and the free slot:** does a Soul-mate match use a free user's one slot?
5. **Waiting line limit:** max number of waiting matches per user?
6. **Unlike after match:** does unliking close an active match, or only a waiting one?
7. **Users with an active match in the feed:** keep showing them to others (default) or hide them while their slot is full?
8. **Video hosting:** Mux vs Cloudflare R2 + own transcoding.
9. **Web recording:** allow onboarding on web, or app only?
10. **Score visibility:** private to the creator (recommended) or shown to others?
