# 001: Core loop rules

2026-12-21. Answers the open decisions in section 10 of the spec that phases 5 and 6 need, and records where
the code differs from the spec.

## Answers

| # | Question | Decision |
| --- | --- | --- |
| 1 | Premium match limit | Unlimited (`premium_max_active` is null) |
| 2 | Inactive matches | End after 7 days without messages. **To build in Phase 7**, with chat |
| 3 | Both sides busy | A match waits until both people have a free slot |
| 5 | Waiting line limit | None |
| 6 | Unlike after a match | Only drops a waiting match. An active one stays open |
| 7 | Matched people in the feed | Keep showing them |
| 10 | Score visibility | Private to the creator |

Still open: 4 (Soul-mate and the free slot), 8 (video hosting), 9 (recording on the web).

Not covered by the spec:

- A pair matches once. After a match ends they leave each other's feed, and new likes don't bring it back.
- When Premium lapses, active matches stay. Nothing new activates until the person is under the limit.

## Differences from the spec

- **Score** is computed by `private.video_score`, not a generated column, which could not read `app_config`.
- **`video_views.last_seen_at`** moves on every watch. Views count once, so without it someone seen again after
  `resee_days` would stay at the front of the queue for good.
- **`get_feed` takes the people already loaded.** Those skipped before the view counted are still first in line.
- **A like counts as a view**, so a score cannot pass 10.
- **The waiting line is a count and blurs.** The `matches` row would say who is waiting.
- **`profiles.interested_in` is gone.** `user_prefs.genders` says the same.
- **Fonts are bundled.** `google_fonts` downloads from Google at runtime, a GDPR problem in the EU. Flutter web does
  the same for its engine and for missing glyphs, so `web/flutter_bootstrap.js` points both at our own server.
  Before launch, host Noto fonts there, or emoji and non-Latin names show as boxes on the web.
- **The worker has no job queue yet.** Nothing needs one before Phase 3.

## What "fair" means here

`make test-fairness` simulates 1,000 people. With as many men as women, the most-seen person gets 1.07 times the
views per day of the least-seen. With 75% men and an age range of 8 years, it stays even within each gender (1.2
among men, 1.03 among women), but women get 7 to 8 times the views men get, because there are three men watching
for every woman. The queue cannot fix that. The gender balance at launch can.
