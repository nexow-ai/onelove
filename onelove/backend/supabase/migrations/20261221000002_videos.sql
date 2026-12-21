-- Videos, who watched them, and the score.
create table public.videos (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  status text not null default 'uploaded'
    check (status in ('uploaded', 'processing', 'rejected', 'ready', 'removed')),
  duration_s int check (duration_s between 1 and 120),
  -- Object names in the private `videos` bucket; the client asks storage for signed URLs.
  -- Phase 3 moves playback to HLS on a CDN.
  video_path text unique,
  poster_path text unique,
  -- A tiny, already blurred JPEG as a data URI: the only thing the waiting line sends about a person.
  -- ponytail: someone determined could shrink the posters they liked and compare. Send generic
  -- images instead if that turns out to matter.
  poster_blur text check (char_length(poster_blur) < 4000),
  views int not null default 0 check (views >= 0),
  likes int not null default 0 check (likes >= 0),
  created_at timestamptz not null default now(),
  check (status <> 'ready' or (video_path is not null and poster_path is not null))
);
create index on public.videos (user_id) where status = 'ready';

create table public.video_views (
  video_id uuid not null references public.videos (id) on delete cascade,
  viewer_id uuid not null references public.profiles (id) on delete cascade,
  watched_ms int not null,
  created_at timestamptz not null default now(),
  -- Moves on every watch, while the counters only move on the first one. Without it, a person seen
  -- again after `resee_days` would never leave the front of the queue.
  last_seen_at timestamptz not null default now(),
  primary key (video_id, viewer_id)
);
create index on public.video_views (viewer_id, last_seen_at);

alter table public.videos enable row level security;
alter table public.video_views enable row level security;
revoke all on public.videos, public.video_views from anon, authenticated;
grant select on public.videos to authenticated;

-- Views, likes and score are private to the creator.
create policy "own videos" on public.videos for select to authenticated
  using (user_id = (select auth.uid()));

-- 0 to 10, or null until the video has enough views to be meaningful.
create function private.video_score(views int, likes int, min_views int) returns numeric
language sql immutable as
$$ select case when views >= min_views then 10.0 * likes / views end $$;

-- Mean of the person's scored videos; null until one has enough views.
create function private.user_score(uid uuid) returns numeric
language sql stable set search_path = '' as
$$
  select avg(private.video_score(v.views, v.likes, c.min_views_for_score))
  from public.videos v cross join public.app_config c
  where v.user_id = uid and v.status = 'ready'
$$;

-- Can the caller watch this storage object? Asked by storage when the client requests a signed URL.
create function private.can_watch(object_name text) returns boolean
language sql stable security definer set search_path = '' as
$$
  select exists (
    select 1
    from public.videos v join public.profiles p on p.id = v.user_id
    where (v.video_path = object_name or v.poster_path = object_name)
      and (v.user_id = auth.uid()
        or (v.status = 'ready' and p.status = 'live' and not private.is_blocked(auth.uid(), v.user_id)))
  )
$$;
grant usage on schema private to authenticated;
grant execute on function private.can_watch(text) to authenticated;

insert into storage.buckets (id, name, public) values ('videos', 'videos', false)
on conflict (id) do nothing;

create policy "watch ready videos" on storage.objects for select to authenticated
  using (bucket_id = 'videos' and private.can_watch(name));
