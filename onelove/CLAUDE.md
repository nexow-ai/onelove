# OneLove

Video-first dating app. Flutter (iOS, Android, web) + Supabase + a Python worker.

- **Spec:** `docs/ONELOVE_IMPLEMENTATION_PLAN.md`. Work one phase at a time, in order.
- **Decisions that change or complete the spec:** `docs/decisions/`. They win over the spec.
- The rest of the repo (`../backend`, `../mobile`, `../docs`) is an older, unrelated app.

## Commands

`make help` lists everything. First time: `make setup`, `make db`, then `make web` or `make android`.
Before a pull request: `make check`. Local Supabase uses ports 5532x. Android builds need a full JDK (21, as in CI).

## Rules

- **This repo is public.** Never commit the investor deck, keys, or anything confidential.
- Who sees whom, slots, queues and scores are decided in Postgres functions, never in the client.
- Every table has RLS. Clients cannot write to tables; they call functions granted by name in a migration.
  `001_access.test.sql` lists the callable ones and fails when that list changes.
- Never return who liked someone, who waits, or another person's birthdate, location, score or Premium status.
- Anything that fills or frees a match slot must hold `private.lock_matching()`.
- Tunable numbers live in `app_config`.
- Import Material from `package:material_ui`, not `package:flutter/material.dart`: go_router and Riverpod use it.
- New RPC: pgTAP tests. New `onelove_ui` widget: goldens (`make goldens`) and an entry in the gallery.
- Ask before adding a dependency or an external provider.
- Copy is short and direct: no pressure, no shaming.
