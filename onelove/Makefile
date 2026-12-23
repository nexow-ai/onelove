# Single entry point for local work and CI. `make help` lists the targets.
SHELL := /bin/bash
.DEFAULT_GOAL := help
APP := apps/onelove
DEV := -t lib/main_dev.dart --dart-define-from-file=env/dev.json
# The worker against the local stack: Supabase Storage stands in for R2, keys from `supabase status`.
WORKER_ENV := eval "$$(cd backend && supabase status -o env 2>/dev/null)" \
	&& export DATABASE_URL=postgresql://worker:local-worker@127.0.0.1:55322/postgres MEDIA_SIGNING_KEY=local-only-media-key \
	&& for s in RAW MEDIA; do export $${s}_S3_URL=$$STORAGE_S3_URL $${s}_S3_KEY_ID=$$S3_PROTOCOL_ACCESS_KEY_ID \
		$${s}_S3_SECRET=$$S3_PROTOCOL_ACCESS_KEY_SECRET $${s}_S3_REGION=$$S3_PROTOCOL_REGION; done

.PHONY: help setup codegen db seed-media worker web android format format-check analyze test test-app test-ui \
        test-db test-concurrency test-sign-up test-fairness test-worker test-pipeline goldens check icons site test-site

help: ## List the available targets
	@grep -hE '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-18s\033[0m %s\n", $$1, $$2}'

setup: ## Install dependencies, generate code, enable the git hook
	flutter pub get
	$(MAKE) codegen
	cd backend/worker && uv sync
	cd site && npm ci
	git config core.hooksPath onelove/tool/hooks

codegen: ## Generate the Riverpod, Freezed and JSON code
	cd $(APP) && dart run build_runner build && dart format lib # generators ignore our line length

# Running the app -------------------------------------------------------------------------------

db: seed-media ## Start local Supabase and reset it to the test users (Studio: http://127.0.0.1:55323)
	cd backend && (supabase status >/dev/null 2>&1 || supabase start) && supabase db reset

seed-media: ## Draw the test users' videos (needs ffmpeg)
	uv run -q tool/seed_media.py

worker: ## Check recordings, and serve media on :55330 as the CDN would (local Supabase must run)
	$(WORKER_ENV) && cd backend/worker && uv run uvicorn app.main:app --port 55330

web: ## Run the app in Chrome
	cd $(APP) && flutter run -d chrome $(DEV)

android: ## Run the app on a connected Android device or emulator
	adb reverse tcp:55321 tcp:55321 && adb reverse tcp:55330 tcp:55330
	cd $(APP) && flutter run --flavor dev $(DEV)

site: ## Run the landing page (onelove.wtf) at http://localhost:4321
	cd site && npm run dev

# Checks ----------------------------------------------------------------------------------------

format: ## Format Dart and Python
	dart format apps packages
	cd backend/worker && uv run -q ruff format . ../supabase/tests ../../tool

format-check: ## Check formatting and Python lint without changing files
	dart format --output=none --set-exit-if-changed apps packages
	cd backend/worker && uv run -q ruff format --check . ../supabase/tests ../../tool && uv run -q ruff check . ../supabase/tests ../../tool

analyze: ## Analyze the Dart code (infos fail too)
	flutter analyze --fatal-infos

test-app: ## App widget tests
	cd $(APP) && flutter test

test-ui: ## Design system tests, goldens included
	cd packages/onelove_ui && flutter test

test-worker: ## Worker and media CDN tests
	cd backend/worker && uv run -q pytest -q -m "not pipeline"
	node --test backend/media/*.test.js

test-pipeline: ## Check two recorded clips end to end (local Supabase must run; downloads the whisper model once)
	$(WORKER_ENV) && cd backend/worker && uv run -q pytest -q -m pipeline

test-site: ## Type-check and build the landing page
	cd site && npm run check && npm run build

test-db: ## Lint the SQL and run the pgTAP tests (local Supabase must run)
	cd backend && supabase db lint --schema public,private --level warning --fail-on warning && supabase test db

test-concurrency: ## Parallel likes and endings keep the one-match rule
	uv run -q backend/supabase/tests/concurrency.py

test-sign-up: ## Sign up through the real API, and try to break in
	uv run -q backend/supabase/tests/sign_up.py

test-fairness: ## Simulate 1,000 people in the fair queue, about two minutes
	uv run -q backend/supabase/tests/fairness.py

test: test-app test-ui test-worker test-site test-db test-concurrency test-sign-up test-pipeline ## All but the fairness simulation

check: format-check analyze test ## Everything to run before a pull request

goldens: ## Redraw the design system goldens (Linux only)
	cd packages/onelove_ui && flutter test --update-goldens test/golden_test.dart

icons: ## Regenerate icons and splash from assets/branding, then put the brand kit's web files back
	dart pub global activate flutter_launcher_icons
	cd $(APP) && dart pub global run flutter_launcher_icons -f flutter_launcher_icons.yaml
	cd $(APP) && dart run flutter_native_splash:create --path=flutter_native_splash.yaml
	cp -r docs/branding/flutter/web/{icons,manifest.json,favicon.ico,favicon.png,favicon.svg,og-image.png} $(APP)/web/
	git checkout -- $(APP)/web/index.html
