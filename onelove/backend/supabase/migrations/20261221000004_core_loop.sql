-- The core loop: watch, like, match one at a time. The client never decides who sees whom.
--
-- Every function here runs as its owner and bypasses RLS, so each one checks auth.uid() itself.

-- What the app may know about a video and the person in it. No birthdate, location, score, view
-- count or Premium status.
create type public.video_card as (
  video_id uuid,
  user_id uuid,
  display_name text,
  age int,
  city text,
  job text,
  interests text[],
  looking_for text,
  distance_km int,
  video_path text,
  poster_path text,
  liked_by_me boolean
);

create function private.to_card(
  v public.videos, p public.profiles, viewer_location extensions.geography, liked boolean
) returns public.video_card
language sql stable set search_path = '' as
$$
  select row(
    v.id, p.id, p.display_name, private.age(p.birthdate), p.city, p.job, p.interests, p.looking_for,
    -- Rounded up to whole kilometres, so nobody can be pinned to a street.
    greatest(1, ceil(extensions.st_distance(p.location, viewer_location) / 1000))::int,
    v.video_path, v.poster_path, liked
  )::public.video_card
$$;

-- Fair queue ------------------------------------------------------------------------------------

-- People with the fewest views per day come first, each with their least-viewed video.
-- `exclude`: people this session already loaded. Someone skipped before the view counted is still at
-- the front of the queue, so without it the next page would repeat them.
-- ponytail: scans every live profile. Precompute the queue if this gets slow (load test: Phase 13).
create function public.get_feed(max_items int default 10, exclude uuid[] default '{}')
returns setof public.video_card
language sql volatile security definer set search_path = '' as
$$
  with me as (
    select p.id, p.gender, p.location, private.age(p.birthdate) as age,
      f.age_min, f.age_max, f.genders, f.max_distance_km,
      -- Premium viewers skip videos scoring over a point below their own score.
      case when private.is_premium(p) then private.user_score(p.id) - 1 end as min_score,
      c.min_views_for_score, c.resee_days
    from public.profiles p
    join public.user_prefs f on f.user_id = p.id
    cross join public.app_config c
    where p.id = auth.uid() and p.status = 'live'
  ),
  hidden as (
    select v.user_id as id
    from me
    join public.video_views w on w.viewer_id = me.id
      and w.last_seen_at > now() - make_interval(days => me.resee_days)
    join public.videos v on v.id = w.video_id
    union all select b.blocked_id from me join public.blocks b on b.blocker_id = me.id
    union all select b.blocker_id from me join public.blocks b on b.blocked_id = me.id
    union all
    select case when m.user_a = me.id then m.user_b else m.user_a end
    from me join public.matches m on me.id in (m.user_a, m.user_b) and m.state = 'ended'
    union all select unnest(exclude)
  )
  select private.to_card(
    v, p, me.location,
    exists (select 1 from public.likes l where l.liker_id = me.id and l.video_id = v.id)
  )
  from me
  join public.profiles p on p.id <> me.id and p.status = 'live'
  join public.user_prefs f on f.user_id = p.id
  cross join lateral (
    select * from public.videos v
    where v.user_id = p.id and v.status = 'ready'
      and coalesce(private.video_score(v.views, v.likes, me.min_views_for_score) >= me.min_score, true)
    order by v.views, random()
    limit 1
  ) v
  where p.id not in (select id from hidden where id is not null)
    and p.gender = any (me.genders) and me.gender = any (f.genders)
    and private.age(p.birthdate) between me.age_min and me.age_max
    and me.age between f.age_min and f.age_max
    and (me.max_distance_km is null
      or extensions.st_dwithin(p.location, me.location, me.max_distance_km * 1000))
    and (f.max_distance_km is null
      or extensions.st_dwithin(p.location, me.location, f.max_distance_km * 1000))
  order by p.total_views / greatest(1, extract(epoch from now() - p.joined_at) / 86400), random()
  limit least(greatest(max_items, 1), 20)
$$;

-- Returns the owner of a video the caller may watch, or raises.
create function private.owner_of_watchable(vid uuid) returns uuid
language plpgsql stable set search_path = '' as
$$
declare
  owner uuid;
begin
  if not exists (select 1 from public.profiles where id = auth.uid() and status = 'live') then
    raise exception 'profile is not live' using errcode = '42501';
  end if;
  select v.user_id into owner
  from public.videos v join public.profiles p on p.id = v.user_id
  where v.id = vid and v.status = 'ready' and p.status = 'live' and v.user_id <> auth.uid()
    and not private.is_blocked(auth.uid(), v.user_id);
  if owner is null then
    raise exception 'video not found' using errcode = 'P0002';
  end if;
  return owner;
end
$$;

-- One counted view per viewer and video; later watches only move last_seen_at.
create function private.count_view(vid uuid, owner uuid, ms int) returns void
language plpgsql set search_path = '' as
$$
declare
  first_time boolean;
begin
  insert into public.video_views as w (video_id, viewer_id, watched_ms)
  values (vid, auth.uid(), ms)
  on conflict (video_id, viewer_id) do update
    set last_seen_at = now(), watched_ms = greatest(w.watched_ms, excluded.watched_ms)
  returning xmax = 0 into first_time;

  if first_time then
    update public.videos set views = views + 1 where id = vid;
    update public.profiles set total_views = total_views + 1 where id = owner;
  end if;
end
$$;

create function public.record_view(video_id uuid, watched_ms int) returns void
language plpgsql security definer set search_path = '' as
$$
declare
  owner uuid := private.owner_of_watchable(record_view.video_id);
begin
  if record_view.watched_ms >= (select view_min_ms from public.app_config) then
    perform private.count_view(record_view.video_id, owner, record_view.watched_ms);
  end if;
end
$$;

-- One match at a time ---------------------------------------------------------------------------
--
-- Two locks, always taken in this order, so they cannot deadlock:
--   1. the pair: two people liking each other at the same moment must not miss each other;
--   2. matching: slots are counted and filled by one transaction at a time.
-- ponytail: lock 2 is global. Plain likes never take it, only mutual ones, unlikes and endings.
-- Lock both people's profiles in id order instead if matching volume makes it a bottleneck.

create function private.lock_pair(a uuid, b uuid) returns void
language sql volatile set search_path = '' as
$$ select pg_advisory_xact_lock(hashtextextended(least(a, b)::text || greatest(a, b)::text, 0)) $$;

create function private.lock_matching() returns void
language sql volatile set search_path = '' as
$$ select pg_advisory_xact_lock(1, 1) $$;

-- Call with lock_matching held.
create function private.has_free_slot(uid uuid) returns boolean
language sql stable set search_path = '' as
$$
  select p.status = 'live' and coalesce(
    (select count(*) from public.matches where uid in (user_a, user_b) and state = 'active')
      < case when private.is_premium(p) then c.premium_max_active else 1 end,
    true) -- premium_max_active null: unlimited
  from public.profiles p cross join public.app_config c
  where p.id = uid
$$;

-- Activates the oldest waiting matches whose other side is also free, until `uid` has no slot left.
-- Call with lock_matching held.
create function private.promote_waiting(uid uuid) returns void
language plpgsql set search_path = '' as
$$
declare
  next_match uuid;
begin
  while private.has_free_slot(uid) loop
    select m.id into next_match
    from public.matches m
    where m.state = 'waiting' and uid in (m.user_a, m.user_b)
      and private.has_free_slot(case when m.user_a = uid then m.user_b else m.user_a end)
      and not private.is_blocked(m.user_a, m.user_b)
    order by m.created_at, m.id
    limit 1;
    exit when not found;
    update public.matches set state = 'active', activated_at = now() where id = next_match;
  end loop;
end
$$;

-- Returns the match if this like just started one, so the app can celebrate it. Null otherwise,
-- also when the match has to wait: the app must not learn that this person liked back.
create function public.like_video(video_id uuid) returns uuid
language plpgsql security definer set search_path = '' as
$$
declare
  me uuid := auth.uid();
  owner uuid := private.owner_of_watchable(like_video.video_id);
  m public.matches;
begin
  perform private.lock_pair(me, owner);

  insert into public.likes (liker_id, video_id) values (me, like_video.video_id) on conflict do nothing;
  if not found then
    return null;
  end if;
  -- A like is a view too. Otherwise likes could outnumber views and push a score over 10.
  perform private.count_view(like_video.video_id, owner, (select view_min_ms from public.app_config));
  update public.videos set likes = likes + 1 where id = like_video.video_id;

  if not exists (
    select 1 from public.likes l join public.videos v on v.id = l.video_id
    where l.liker_id = owner and v.user_id = me and v.status = 'ready'
  ) then
    return null;
  end if;

  perform private.lock_matching();
  insert into public.matches (user_a, user_b) values (least(me, owner), greatest(me, owner))
  on conflict (user_a, user_b) do nothing;
  select * into m from public.matches where user_a = least(me, owner) and user_b = greatest(me, owner);

  if m.state = 'ended' then -- a pair matches once
    return null;
  end if;

  insert into public.match_videos (match_id, video_a, video_b)
  select m.id,
    case when m.user_a = me then v.id else like_video.video_id end,
    case when m.user_a = me then like_video.video_id else v.id end
  from public.likes l join public.videos v on v.id = l.video_id
  where l.liker_id = owner and v.user_id = me and v.status = 'ready'
  on conflict do nothing;

  if m.state = 'waiting' and private.has_free_slot(me) and private.has_free_slot(owner) then
    update public.matches set state = 'active', activated_at = now() where id = m.id;
    return m.id;
  end if;
  return null;
end
$$;

-- Drops a waiting match once no mutual videos are left. An active match stays open, with its videos.
create function public.unlike_video(video_id uuid) returns void
language plpgsql security definer set search_path = '' as
$$
declare
  me uuid := auth.uid();
  owner uuid := (select v.user_id from public.videos v where v.id = unlike_video.video_id);
begin
  perform private.lock_pair(me, owner);

  delete from public.likes l where l.liker_id = me and l.video_id = unlike_video.video_id;
  if not found then
    return;
  end if;
  update public.videos set likes = likes - 1 where id = unlike_video.video_id;

  perform private.lock_matching();
  delete from public.match_videos mv using public.matches m
  where m.id = mv.match_id and m.state = 'waiting'
    and m.user_a = least(me, owner) and m.user_b = greatest(me, owner)
    and unlike_video.video_id in (mv.video_a, mv.video_b);
  delete from public.matches m
  where m.state = 'waiting' and m.user_a = least(me, owner) and m.user_b = greatest(me, owner)
    and not exists (select 1 from public.match_videos mv where mv.match_id = m.id);
end
$$;

create function public.end_match(match_id uuid) returns void
language plpgsql security definer set search_path = '' as
$$
declare
  m public.matches;
begin
  perform private.lock_matching();
  update public.matches set state = 'ended', ended_at = now(), ended_by = auth.uid()
  where id = end_match.match_id and state = 'active' and auth.uid() in (user_a, user_b)
  returning * into m;
  if not found then
    raise exception 'match not found' using errcode = 'P0002';
  end if;
  perform private.promote_waiting(m.user_a);
  perform private.promote_waiting(m.user_b);
end
$$;

-- What the Likes, Match and Profile tabs show ----------------------------------------------------

create function public.get_liked_videos() returns setof public.video_card
language sql stable security definer set search_path = '' as
$$
  select private.to_card(v, p, me.location, true)
  from public.likes l
  join public.profiles me on me.id = l.liker_id
  join public.videos v on v.id = l.video_id and v.status = 'ready'
  join public.profiles p on p.id = v.user_id and p.status = 'live'
  where l.liker_id = auth.uid() and not private.is_blocked(me.id, p.id)
  order by l.created_at desc
$$;

-- poster_path: the video of theirs you liked last.
create function public.get_my_matches()
returns table (
  match_id uuid, user_id uuid, display_name text, age int, poster_path text,
  matched_videos int, activated_at timestamptz
)
language sql stable security definer set search_path = '' as
$$
  select m.id, p.id, p.display_name, private.age(p.birthdate), v.poster_path,
    (select count(*)::int from public.match_videos mv where mv.match_id = m.id), m.activated_at
  from public.matches m
  join public.profiles p on p.id = case when m.user_a = auth.uid() then m.user_b else m.user_a end
  left join lateral (
    select v.poster_path
    from public.match_videos mv
    join public.videos v on v.id in (mv.video_a, mv.video_b) and v.user_id = p.id
    where mv.match_id = m.id
    order by mv.created_at desc
    limit 1
  ) v on true
  where auth.uid() in (m.user_a, m.user_b) and m.state = 'active' and not private.is_blocked(m.user_a, m.user_b)
  order by m.activated_at desc
$$;

-- How many people wait, and the first three as blurs. Never who.
create function public.get_waiting_line() returns table (total int, blurs text[])
language sql stable security definer set search_path = '' as
$$
  select count(*)::int, coalesce((array_agg(w.poster_blur order by w.created_at, w.id))[1:3], '{}')
  from (
    select m.id, m.created_at, (
      select v.poster_blur
      from public.match_videos mv
      join public.videos v on v.id in (mv.video_a, mv.video_b) and v.user_id <> auth.uid()
      where mv.match_id = m.id
      order by mv.created_at desc
      limit 1
    ) as poster_blur
    from public.matches m
    where auth.uid() in (m.user_a, m.user_b) and m.state = 'waiting'
      and not private.is_blocked(m.user_a, m.user_b)
  ) w
$$;

create function public.get_my_videos()
returns table (
  video_id uuid, status text, video_path text, poster_path text, views int, likes int, score numeric
)
language sql stable security definer set search_path = '' as
$$
  select v.id, v.status, v.video_path, v.poster_path, v.views, v.likes,
    round(private.video_score(v.views, v.likes, c.min_views_for_score), 1)
  from public.videos v cross join public.app_config c
  where v.user_id = auth.uid() and v.status <> 'removed'
  order by v.created_at desc
$$;

grant execute on function
  public.get_feed(int, uuid[]),
  public.record_view(uuid, int),
  public.like_video(uuid),
  public.unlike_video(uuid),
  public.end_match(uuid),
  public.get_liked_videos(),
  public.get_my_matches(),
  public.get_waiting_line(),
  public.get_my_videos()
to authenticated;
