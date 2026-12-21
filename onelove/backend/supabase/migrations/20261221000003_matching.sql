-- Likes and matches.
create table public.likes (
  liker_id uuid not null references public.profiles (id) on delete cascade,
  video_id uuid not null references public.videos (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (liker_id, video_id)
);
create index on public.likes (video_id);

create table public.matches (
  id uuid primary key default gen_random_uuid(),
  user_a uuid not null references public.profiles (id) on delete cascade,
  user_b uuid not null references public.profiles (id) on delete cascade,
  state text not null default 'waiting' check (state in ('waiting', 'active', 'ended')),
  activated_at timestamptz,
  ended_at timestamptz,
  ended_by uuid references public.profiles (id) on delete set null,
  created_at timestamptz not null default now(),
  unique (user_a, user_b),
  check (user_a < user_b)
);
create index on public.matches (user_b);

-- Every pair of videos the two people matched on. video_a belongs to user_a, video_b to user_b.
create table public.match_videos (
  match_id uuid not null references public.matches (id) on delete cascade,
  video_a uuid not null references public.videos (id) on delete cascade,
  video_b uuid not null references public.videos (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (match_id, video_a, video_b)
);

alter table public.likes enable row level security;
alter table public.matches enable row level security;
alter table public.match_videos enable row level security;
revoke all on public.likes, public.matches, public.match_videos from anon, authenticated;
grant select on public.likes, public.matches, public.match_videos to authenticated;

-- Only likes you gave. Who liked you is never readable.
create policy "own likes" on public.likes for select to authenticated
  using (liker_id = (select auth.uid()));

-- Waiting matches are left out on purpose: the row would say who is waiting.
create policy "own active and ended matches" on public.matches for select to authenticated
  using ((select auth.uid()) in (user_a, user_b) and state <> 'waiting');

create policy "videos of own matches" on public.match_videos for select to authenticated
  using (exists (select 1 from public.matches m where m.id = match_id)); -- filtered by the policy above
