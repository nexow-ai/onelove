-- Likes, matches and the one-match rule.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = public, extensions;

select plan(27);

create function pg_temp.sign_in(n int) returns void language sql as
$$ select set_config('request.jwt.claims', json_build_object('sub', '00000000-0000-0000-0000-0000000000' || lpad(n::text, 2, '0'))::text, true) $$;
create function pg_temp.person(n int) returns uuid language sql as
$$ select ('00000000-0000-0000-0000-0000000000' || lpad(n::text, 2, '0'))::uuid $$;
create function pg_temp.video(n int) returns uuid language sql as
$$ select ('10000000-0000-0000-0000-0000000000' || lpad(n::text, 2, '0'))::uuid $$;
-- `a` likes the video of `b`
create function pg_temp.likes(a int, b int) returns uuid language sql as
$$ select pg_temp.sign_in(a); select like_video(pg_temp.video(b)) $$;
create function pg_temp.mutual(a int, b int) returns uuid language sql as
$$ select pg_temp.likes(a, b); select pg_temp.likes(b, a) $$;
create function pg_temp.state(a int, b int) returns text language sql as
$$ select state from matches where user_a = least(pg_temp.person(a), pg_temp.person(b)) and user_b = greatest(pg_temp.person(a), pg_temp.person(b)) $$;
create function pg_temp.end_of(who int, other int) returns void language sql as
$$ select pg_temp.sign_in(who);
   select end_match(id) from matches where user_a = least(pg_temp.person(who), pg_temp.person(other)) and user_b = greatest(pg_temp.person(who), pg_temp.person(other)) $$;

delete from auth.users; -- the seed; rolled back below
insert into auth.users (id, email) select pg_temp.person(n), n || '@pgtap.example.test' from generate_series(1, 9) n;
insert into profiles (id, display_name, birthdate, gender, status)
select pg_temp.person(n), 'P' || n, '1995-01-01', 'nonbinary', 'live' from generate_series(1, 9) n;
insert into user_prefs (user_id) select pg_temp.person(n) from generate_series(1, 9) n;
insert into videos (id, user_id, status, video_path, poster_path, poster_blur)
select pg_temp.video(n), pg_temp.person(n), 'ready', n || '.mp4', n || '.jpg', 'blur' || n from generate_series(1, 9) n;

-- Likes
select is(pg_temp.likes(1, 2), null, 'a one-sided like is no match');
select is(pg_temp.likes(1, 2), null, 'liking twice does nothing');
select is((select row(views, likes)::text from videos where id = pg_temp.video(2)), '(1,1)', 'a like counts once, and as a view');
select throws_ok($$select pg_temp.likes(1, 1)$$, 'P0002', null, 'nobody can like themselves');

-- One match at a time
select isnt(pg_temp.likes(2, 1), null, 'the like that starts a match returns it');
select is(pg_temp.state(1, 2), 'active', 'both free: the match is active');
select is(pg_temp.mutual(3, 1), null, 'a like that has to wait says nothing');
select is(pg_temp.state(1, 3), 'waiting', 'a second match waits for a free user');
update matches set created_at = now() - interval '1 hour' where user_b = pg_temp.person(3);
select pg_temp.mutual(4, 1);
select pg_temp.sign_in(1);
select is((select total from get_waiting_line()), 2, 'the waiting line grows');
select is((select blurs from get_waiting_line()), '{blur3,blur4}'::text[], 'oldest first');
select results_eq('select display_name, matched_videos from get_my_matches()', $$values ('P2'::text, 1)$$,
  'only the active match is listed');

-- Ending
select pg_temp.sign_in(5);
select throws_ok($$select end_match(id) from matches where state = 'active'$$, 'P0002', null, 'only the two people can end a match');
select pg_temp.end_of(2, 1);
select is(pg_temp.state(1, 2), 'ended', 'either side can end it');
select is(pg_temp.state(1, 3), 'active', 'the oldest waiting match is next');
select is(pg_temp.state(1, 4), 'waiting', 'the newer one keeps waiting');

-- A waiting match whose other side is busy is skipped
select pg_temp.mutual(4, 5);
select is(pg_temp.state(4, 5), 'active', '4 found someone else meanwhile');
select pg_temp.mutual(1, 6);
select pg_temp.end_of(1, 3);
select is(pg_temp.state(1, 4) || ',' || pg_temp.state(1, 6), 'waiting,active', 'the oldest match with both sides free is next');

-- A pair matches once
insert into videos (id, user_id, status, video_path, poster_path) values (pg_temp.video(12), pg_temp.person(2), 'ready', '12.mp4', '12.jpg');
select is(pg_temp.likes(1, 12), null, 'a new like does not bring an ended match back');
select is(pg_temp.state(1, 2), 'ended', 'it stays ended');
select is((select count(*)::int from get_feed(20) where user_id = pg_temp.person(2)), 0, 'and they leave the feed');

-- Unlike
select pg_temp.sign_in(1);
select unlike_video(pg_temp.video(4));
select is(pg_temp.state(1, 4), null, 'unliking drops a waiting match');
select is((select likes from videos where id = pg_temp.video(4)), 1, 'and takes the like back (5 still likes 4)');
select unlike_video(pg_temp.video(6));
select is(pg_temp.state(1, 6), 'active', 'unliking does not close an active match');

-- Premium
update profiles set is_premium = true where id = pg_temp.person(7);
select pg_temp.mutual(7, 8);
select pg_temp.mutual(7, 9);
select is(pg_temp.state(7, 8) || ',' || pg_temp.state(7, 9), 'active,active', 'Premium has several active matches');
select pg_temp.mutual(7, 1);
select is(pg_temp.state(1, 7), 'waiting', 'but not with a free user who is busy');
update profiles set premium_until = now() - interval '1 day' where id = pg_temp.person(7);
select pg_temp.end_of(1, 6);
select is(pg_temp.state(1, 7), 'waiting', 'after Premium lapses, nothing new activates');
select is(pg_temp.state(7, 8) || ',' || pg_temp.state(7, 9), 'active,active', 'but existing matches stay');

select * from finish();
rollback;
