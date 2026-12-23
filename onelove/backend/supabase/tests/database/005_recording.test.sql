-- Recording: the words, the upload, the worker's queue and what the app sees. backend/worker/tests run the
-- real pipeline against these functions.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = public, extensions;

select plan(39);

delete from auth.users; -- the seed; rolled back below
grant worker to postgres; -- to act as the worker
update app_config set recordings_per_day = 3, media_base_url = 'https://media.example.test';

create function pg_temp.person(n int) returns uuid language sql immutable as
$$ select ('00000000-0000-0000-0000-' || to_char(n, 'FM000000000000'))::uuid $$;
create function pg_temp.act_as(n int) returns void language sql as
$$ select set_config('request.jwt.claims', json_build_object('sub', pg_temp.person(n))::text, true) $$;
create function pg_temp.latest(n int) returns uuid language sql as
$$ select id from videos where user_id = pg_temp.person(n) order by created_at desc, id limit 1 $$;
-- What a finished upload leaves behind.
create function pg_temp.upload(n int) returns void language sql as
$$ insert into storage.objects (bucket_id, name) select 'raw', raw_path from videos where id = pg_temp.latest(n) $$;

-- Four people past the birthdate and the consents.
insert into auth.users (id, email) select pg_temp.person(n), n || '@pgtap.example.test' from generate_series(1, 4) n;
insert into profiles (id, birthdate) select pg_temp.person(n), '1995-01-01' from generate_series(1, 4) n;
insert into consents (user_id, kind, version, language, granted)
select pg_temp.person(n), t.kind, t.version, t.language, true from generate_series(1, 4) n cross join legal_texts t;

-- Starting
select pg_temp.act_as(1);
select is(get_onboarding_step(), 'recording', 'after the consents comes the video');
create temp table started as select * from start_recording();
grant select on started to authenticated, worker;
select ok((select cardinality(words) = 2 and words[1] <> words[2]
             and words <@ (select array_agg(word) from private.liveness_words) from started),
  'two different words from the list');
select results_eq(
  $$select status, raw_path from videos where id = (select video_id from started)$$,
  $$select 'recording'::text, pg_temp.person(1) || '/' || (select video_id from started) || '.mp4'$$,
  'the recording waits for its upload');
select is((select count(*)::int from private.liveness_words), 100, 'a hundred words, about 5,000 pairs');

-- Uploading
set local role authenticated;
select lives_ok(
  $$insert into storage.objects (bucket_id, name) select 'raw', raw_path from videos where id = (select video_id from started)$$,
  'you can upload your own recording');
select throws_ok(
  $$insert into storage.objects (bucket_id, name) values ('raw', '00000000-0000-0000-0000-000000000002/x.mp4')$$,
  '42501', null, 'but not into someone else''s place');
select throws_ok(
  $$insert into storage.objects (bucket_id, name) select 'raw', raw_path from videos where id = (select video_id from started)$$,
  '23505', null, 'nor replace it');
select is((select count(*)::int from storage.objects where bucket_id = 'raw'), 0, 'and the app cannot read raw files');
reset role;

select is(finish_recording((select video_id from started)), 'processing', 'once uploaded, the video is checked');
select is((select status from videos where id = (select video_id from started)), 'uploaded', 'and queued');
select throws_ok('select start_recording()', '42501', null, 'no second recording while one is checked');
select throws_ok($$select finish_recording((select video_id from started))$$, '22023', null, 'finishing twice does nothing');

select pg_temp.act_as(2);
select start_recording();
select throws_ok($$select finish_recording(pg_temp.latest(2))$$, '22023', null, 'nothing uploaded, nothing to finish');
update videos set created_at = now() - interval '16 minutes' where id = pg_temp.latest(2);
set local role authenticated;
select throws_ok(
  $$insert into storage.objects (bucket_id, name) select 'raw', raw_path from videos where user_id = auth.uid()$$,
  '42501', null, 'after the deadline the upload is refused');
reset role;
select pg_temp.upload(2);
select throws_ok($$select finish_recording(pg_temp.latest(2))$$, '22023', null, 'and so is finishing');

select pg_temp.act_as(3);
select start_recording() from generate_series(1, 3);
select throws_ok('select start_recording()', '54000', null, 'a few recordings a day at most');

-- Who may do what
select ok(not has_function_privilege('authenticated', 'private.claim_video()', 'execute'), 'the app cannot claim videos');
select ok(not has_function_privilege('authenticated', 'private.video_checked(uuid, int, text, text, text)', 'execute'),
  'nor mark them checked');
select ok(has_function_privilege('worker', 'private.claim_video()', 'execute'), 'the worker can');
select ok(not has_table_privilege('worker', 'public.videos', 'select'), 'the worker cannot read the tables');
select ok(not has_function_privilege('worker', 'private.review_video(uuid, boolean)', 'execute')
    and not has_function_privilege('authenticated', 'private.review_video(uuid, boolean)', 'execute'),
  'only the team approves, from Studio');

-- The worker's queue
set local role worker;
create temp table job as select * from private.claim_video();
create temp table second_job as select * from private.claim_video();
select private.video_checked((select video_id from job), 25, 'hola, piano y cactus', 'es', 'data:image/jpeg;base64,x');
reset role;
select results_eq('select video_id, words from job', 'select video_id, words from started', 'the worker gets the upload and its words');
select is((select cardinality(all_words) from job), 100, 'and the whole list, to catch someone reading it out');
select is((select count(*)::int from second_job), 0, 'a claimed video is nobody else''s');

select pg_temp.act_as(1);
select is(get_onboarding_step(), 'processing', 'a checked video still waits for a person');
select matches((select video_url from get_my_videos()),
  '^https://media\.example\.test/v1/\d+/[A-Za-z0-9_-]{43}/' || (select video_id from started) || '/master\.m3u8$',
  'its owner can watch it already');
select ok((select split_part(poster_url, '/', 5)::bigint from get_my_videos())
    between extract(epoch from now() + interval '1 hour') and extract(epoch from now() + interval '2 hours'),
  'links last one to two hours');
select is(private.review_video((select video_id from started), true), 'ready', 'the team approves it');
select is(get_onboarding_step(), 'profile', 'and the profile comes next');

-- Turned down by the worker: the person records again
select pg_temp.act_as(2);
select start_recording();
select pg_temp.upload(2);
select finish_recording(pg_temp.latest(2));
set local role worker;
select private.video_rejected((select video_id from private.claim_video()), 'liveness');
reset role;
select is(get_onboarding_step(), 'recording', 'without the words, back to recording');
select is((select reject_reason from get_my_videos() limit 1), 'liveness', 'and the app can say why');

-- A broken job is tried three times
select pg_temp.act_as(4);
select start_recording();
select pg_temp.upload(4);
select finish_recording(pg_temp.latest(4));
set local role worker;
select private.video_failed((select video_id from private.claim_video()));
select private.video_failed((select video_id from private.claim_video()));
reset role;
select is((select status from videos where id = pg_temp.latest(4)), 'uploaded', 'twice it goes back in the queue');
set local role worker;
select private.video_failed((select video_id from private.claim_video()));
reset role;
select results_eq($$select status, reject_reason from videos where id = pg_temp.latest(4)$$,
  $$values ('rejected'::text, 'failed'::text)$$, 'the third time it is given up');

-- Cleaning up
update videos set status = 'removed', reject_reason = null where id = (select video_id from started);
update videos set status = 'review', media_stored = true where id = pg_temp.latest(3);
set local role worker;
create temp table to_delete as select * from private.files_to_delete();
reset role;
select set_eq('select video_id, delete_media from to_delete',
  $$select id, id = (select video_id from started) from videos
    where user_id in (pg_temp.person(1), pg_temp.person(2), pg_temp.person(4))$$,
  'raw files of decided videos go, and the media of a removed one');
select results_eq($$select status, reject_reason from videos where user_id = pg_temp.person(2) order by created_at limit 1$$,
  $$values ('rejected'::text, 'expired'::text)$$, 'a recording never sent expires');
set local role worker;
select private.files_deleted(video_id) from to_delete;
create temp table to_delete_again as select * from private.files_to_delete();
reset role;
select is((select count(*)::int from to_delete_again), 0, 'deleted files are not listed again');
select is((select count(*)::int from videos where raw_path is not null and status <> 'recording'), 1,
  'only the raw file still waiting for a person is kept');

-- Links
select is(private.media_token('test-key', '00000000-0000-4000-8000-000000000001', 1767225600),
  'YTTKANhuMWHW8xaebvQLJWzihvpavN7LwZkz6B1uBv0', 'the signature the worker and Cloudflare check too');
select pg_temp.act_as(1);
select is((select count(*)::int from get_my_videos()), 0, 'a removed video is gone for its owner');

select * from finish();
rollback;
