-- What a signed-in client can and cannot reach directly. Everything else is for the RPCs.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = public, extensions;

select plan(17);

insert into auth.users (id, email)
select ('00000000-0000-0000-0000-00000000000' || n)::uuid, n || '@pgtap.example.test' from generate_series(1, 3) n;
insert into profiles (id, display_name, birthdate, gender, status)
select ('00000000-0000-0000-0000-00000000000' || n)::uuid, 'P' || n, '1995-01-01', 'woman', 'live' from generate_series(1, 3) n;
insert into user_prefs (user_id)
select ('00000000-0000-0000-0000-00000000000' || n)::uuid from generate_series(1, 3) n;
insert into videos (id, user_id, status, video_path, poster_path, poster_blur)
select ('10000000-0000-0000-0000-00000000000' || n)::uuid, ('00000000-0000-0000-0000-00000000000' || n)::uuid,
  'ready', n || '.mp4', n || '.jpg', 'blur' || n from generate_series(1, 3) n;

-- 1 and 2 are matched; 3 and 1 like each other too, so that match has to wait.
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-000000000002"}', true);
select like_video('10000000-0000-0000-0000-000000000001');
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-000000000003"}', true);
select like_video('10000000-0000-0000-0000-000000000001');
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-000000000001"}', true);
select like_video('10000000-0000-0000-0000-000000000002');
select like_video('10000000-0000-0000-0000-000000000003');
select is((select state from matches where user_b = '00000000-0000-0000-0000-000000000003'), 'waiting', 'setup: one match waits');

set local role authenticated;

select results_eq('select id from profiles', $$values ('00000000-0000-0000-0000-000000000001'::uuid)$$,
  'only the own profile is readable');
select results_eq('select user_id from user_prefs', $$values ('00000000-0000-0000-0000-000000000001'::uuid)$$,
  'only own preferences are readable');
select results_eq('select user_id from videos', $$values ('00000000-0000-0000-0000-000000000001'::uuid)$$,
  'other people''s views, likes and transcripts are not readable');
select is((select count(*)::int from likes where liker_id <> auth.uid()), 0, 'who liked you is not readable');
select is((select count(*)::int from likes), 2, 'own likes are readable');
select results_eq('select state from matches', $$values ('active'::text)$$, 'the waiting match is not readable');
select is((select count(*)::int from match_videos), 1, 'videos of the waiting match are not readable');
select results_eq('select total, blurs from get_waiting_line()', $$values (1, array['blur3'])$$,
  'the waiting line is a count and blurs');

select throws_ok('select * from app_config', '42501', null, 'settings are not readable');
select throws_ok('select * from video_views', '42501', null, 'views are not readable');
select throws_ok($$update profiles set is_premium = true$$, '42501', null, 'nobody can make themselves Premium');
select throws_ok($$insert into likes (liker_id, video_id) values (auth.uid(), '10000000-0000-0000-0000-000000000002')$$,
  '42501', null, 'likes only go through like_video');
select throws_ok($$select private.promote_waiting(auth.uid())$$, '42501', null, 'private helpers are not callable');

set local role anon;
select throws_ok('select * from get_feed()', '42501', null, 'signed-out visitors get no feed');
reset role;

-- A new function is closed until someone grants it, and this list is the place that notices.
select set_eq(
  $$select p.proname::text from pg_proc p where p.pronamespace = 'public'::regnamespace
      and has_function_privilege('authenticated', p.oid, 'execute')$$,
  array['get_feed', 'record_view', 'like_video', 'unlike_video', 'end_match', 'get_liked_videos',
        'get_my_matches', 'get_waiting_line', 'get_my_videos', 'get_onboarding_step', 'set_birthdate', 'set_consent'],
  'exactly these functions are callable');
select is_empty(
  $$select relname from pg_class where relnamespace = 'public'::regnamespace and relkind = 'r' and not relrowsecurity$$,
  'every table has RLS');

select * from finish();
rollback;
