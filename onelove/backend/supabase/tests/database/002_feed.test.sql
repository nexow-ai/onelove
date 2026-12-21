-- Fair queue, view counting and score.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = public, extensions;

select plan(23);

create function pg_temp.sign_in(n int) returns void language sql as
$$ select set_config('request.jwt.claims', json_build_object('sub', '00000000-0000-0000-0000-0000000000' || lpad(n::text, 2, '0'))::text, true) $$;
create function pg_temp.person(n int) returns uuid language sql as
$$ select ('00000000-0000-0000-0000-0000000000' || lpad(n::text, 2, '0'))::uuid $$;
create function pg_temp.video(n int) returns uuid language sql as
$$ select ('10000000-0000-0000-0000-0000000000' || lpad(n::text, 2, '0'))::uuid $$;
create function pg_temp.feed() returns text language sql as
$$ select string_agg(display_name, ',' order by n) from get_feed() with ordinality f(video_id, user_id, display_name, age, city, job, interests, looking_for, distance_km, video_path, poster_path, liked_by_me, n) $$;

delete from auth.users; -- the seed; rolled back below

-- 1 watches (a man looking for women). 2 to 6 are women looking for men, joined 10 days ago.
insert into auth.users (id, email) select pg_temp.person(n), n || '@pgtap.example.test' from generate_series(1, 6) n;
insert into profiles (id, display_name, birthdate, gender, status, joined_at, total_views, location)
select pg_temp.person(n), 'P' || n, '1995-01-01', case n when 1 then 'man' else 'woman' end, 'live',
  now() - interval '10 days', n * 100, extensions.st_point(2.17, 41.38)
from generate_series(1, 6) n;
insert into user_prefs (user_id, genders)
select pg_temp.person(n), case n when 1 then '{woman}' else '{man}' end::text[] from generate_series(1, 6) n;
insert into videos (id, user_id, status, video_path, poster_path, views)
select pg_temp.video(n), pg_temp.person(n), 'ready', n || '.mp4', n || '.jpg', 10 from generate_series(1, 6) n;

select pg_temp.sign_in(1);
select is(pg_temp.feed(), 'P2,P3,P4,P5,P6', 'fewest views per day come first');

update profiles set joined_at = now() - interval '100 days' where id = pg_temp.person(6);
select is(pg_temp.feed(), 'P6,P2,P3,P4,P5', '600 views in 100 days is less than 200 in 10');
update profiles set joined_at = now() - interval '10 days' where id = pg_temp.person(6);
update profiles set joined_at = now(), total_views = 5 where id = pg_temp.person(5);
select is(pg_temp.feed(), 'P5,P2,P3,P4,P6', 'a new account counts as one day old');

select is((select count(*)::int from get_feed(2)), 2, 'max_items limits the page');
select is((select string_agg(display_name, ',') from get_feed(10, array[pg_temp.person(5), pg_temp.person(2), null])),
  'P3,P4,P6', 'people already loaded are left out');

insert into videos (id, user_id, status, video_path, poster_path, views)
values (pg_temp.video(20), pg_temp.person(5), 'ready', '20.mp4', '20.jpg', 3),
       (pg_temp.video(21), pg_temp.person(5), 'processing', null, null, 0);
select is((select video_id from get_feed(1)), pg_temp.video(20), 'a person is shown with their least-viewed ready video');

-- Preferences work both ways
update user_prefs set genders = '{woman}' where user_id = pg_temp.person(2);
select is(pg_temp.feed(), 'P5,P3,P4,P6', 'someone not looking for you is not shown');
update user_prefs set age_max = 20 where user_id = pg_temp.person(3);
select is(pg_temp.feed(), 'P5,P4,P6', 'your age has to fit their preferences');
update user_prefs set max_distance_km = 5 where user_id = pg_temp.person(1);
update profiles set location = extensions.st_point(2.82, 41.98) where id = pg_temp.person(4); -- Girona
select is(pg_temp.feed(), 'P5,P6', 'too far away is not shown');
update user_prefs set max_distance_km = null where user_id = pg_temp.person(1);
update user_prefs set genders = '{man}', age_max = 99;
update user_prefs set genders = '{woman}' where user_id = pg_temp.person(1);

insert into blocks values (pg_temp.person(4), pg_temp.person(1));
select is(pg_temp.feed(), 'P5,P2,P3,P6', 'blocked people disappear, whoever blocked');
select throws_ok($$select like_video(pg_temp.video(4))$$, 'P0002', null, 'blocked people cannot be liked');
delete from blocks;
update profiles set status = 'suspended' where id = pg_temp.person(4);
select is(pg_temp.feed(), 'P5,P2,P3,P6', 'suspended people disappear');

-- Views
select record_view(pg_temp.video(2), 1999);
select is((select views from videos where id = pg_temp.video(2)), 10, 'a view under VIEW_MIN_MS does not count');
select record_view(pg_temp.video(2), 2000);
select record_view(pg_temp.video(2), 9000);
select is((select views from videos where id = pg_temp.video(2)), 11, 'a view counts once per viewer');
select is((select total_views from profiles where id = pg_temp.person(2)), 201::bigint, 'and counts for the person');
select is(pg_temp.feed(), 'P5,P3,P6', 'someone just seen is not shown again');
update video_views set last_seen_at = now() - interval '31 days', created_at = now() - interval '31 days';
select is(pg_temp.feed(), 'P5,P2,P3,P6', 'they come back after resee_days');
select record_view(pg_temp.video(2), 3000);
select is(pg_temp.feed(), 'P5,P3,P6', 'and leave again when re-watched, although the view is not counted twice');
select throws_ok($$select record_view(pg_temp.video(1), 5000)$$, 'P0002', null, 'own views do not count');

-- Score and the Premium queue
delete from videos where user_id = pg_temp.person(5);
update videos set views = 100, likes = 50 where id = pg_temp.video(1); -- viewer scores 5
update videos set views = 100, likes = 40 where id = pg_temp.video(3); -- 4: exactly one below
update videos set views = 100, likes = 39 where id = pg_temp.video(6); -- 3.9
select is((select score from get_my_videos()), 5.0, 'score is 10 x likes / views');
select is(pg_temp.feed(), 'P3,P6', 'free viewers see every score');
update profiles set is_premium = true where id = pg_temp.person(1);
select is(pg_temp.feed(), 'P3', 'Premium viewers see scores from one below their own');
insert into videos (id, user_id, status, video_path, poster_path, views, likes)
values (pg_temp.video(22), pg_temp.person(6), 'ready', '22.mp4', '22.jpg', 49, 0);
select is(pg_temp.feed(), 'P3,P6', 'and videos too new to have a score');

select * from finish();
rollback;
