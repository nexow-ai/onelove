-- People, their preferences, blocks, and server-side settings.
create extension if not exists postgis with schema extensions;

-- Helpers in here are not reachable through the Data API.
create schema private;

-- Postgres lets everyone run a new function, and Supabase also grants it to the API roles. Undo both,
-- so a function is only callable when a migration grants it. The first statement has no schema on
-- purpose: a per-schema revoke cannot remove the built-in grant.
alter default privileges revoke execute on functions from public;
alter default privileges in schema public revoke execute on functions from anon, authenticated;

-- One row, typed columns: a wrong name or type fails when the migration runs, not at runtime.
create table public.app_config (
  only_row boolean primary key default true check (only_row),
  min_views_for_score int not null default 50 check (min_views_for_score > 0),
  view_min_ms int not null default 2000 check (view_min_ms >= 0),
  resee_days int not null default 30 check (resee_days >= 0),
  premium_max_active int check (premium_max_active > 0) -- null = unlimited
);
insert into public.app_config default values;

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  display_name text not null check (char_length(display_name) between 1 and 40),
  birthdate date not null,
  gender text not null check (gender in ('woman', 'man', 'nonbinary')),
  city text,
  location extensions.geography(point, 4326),
  job text,
  interests text[] not null default '{}',
  looking_for text,
  is_premium boolean not null default false,
  premium_until timestamptz,
  joined_at timestamptz not null default now(),
  total_views bigint not null default 0 check (total_views >= 0),
  status text not null default 'onboarding'
    check (status in ('onboarding', 'live', 'suspended', 'deleted'))
);

create table public.user_prefs (
  user_id uuid primary key references public.profiles (id) on delete cascade,
  age_min int not null default 18 check (age_min >= 18),
  age_max int not null default 99,
  max_distance_km int check (max_distance_km > 0), -- null = any distance
  genders text[] not null default '{woman,man,nonbinary}',
  check (age_max >= age_min)
);

create table public.blocks (
  blocker_id uuid not null references public.profiles (id) on delete cascade,
  blocked_id uuid not null references public.profiles (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (blocker_id, blocked_id),
  check (blocker_id <> blocked_id)
);
create index on public.blocks (blocked_id);

-- Row access. Clients read only their own rows and write nothing directly: every change, and every
-- look at somebody else, goes through a function that returns only what the screen needs.
alter table public.app_config enable row level security;
alter table public.profiles enable row level security;
alter table public.user_prefs enable row level security;
alter table public.blocks enable row level security;

revoke all on public.app_config, public.profiles, public.user_prefs, public.blocks from anon, authenticated;
grant select on public.profiles, public.user_prefs, public.blocks to authenticated;

create policy "own profile" on public.profiles for select to authenticated
  using (id = (select auth.uid()));
create policy "own preferences" on public.user_prefs for select to authenticated
  using (user_id = (select auth.uid()));
create policy "own blocks" on public.blocks for select to authenticated
  using (blocker_id = (select auth.uid()));

-- No `set search_path` here and on video_score: it would stop Postgres from inlining them, which
-- doubles the time of get_feed. Safe because both use built-ins only and callers pin the path.
create function private.age(birthdate date) returns int
language sql stable as
$$ select extract(year from pg_catalog.age(current_date, birthdate))::int $$;

create function private.is_premium(p public.profiles) returns boolean
language sql stable set search_path = '' as
$$ select p.is_premium and (p.premium_until is null or p.premium_until > now()) $$;

create function private.is_blocked(a uuid, b uuid) returns boolean
language sql stable set search_path = '' as
$$
  select exists (
    select 1 from public.blocks
    where (blocker_id = a and blocked_id = b) or (blocker_id = b and blocked_id = a)
  )
$$;
