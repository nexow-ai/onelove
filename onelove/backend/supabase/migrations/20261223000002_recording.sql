-- Recording and the video pipeline (Phase 3). See docs/decisions/003-recording-and-video.md.
--
-- The app gets two words, records, uploads the raw file to the private `raw` bucket and says it's done.
-- The worker checks length and both words, makes HLS for the media store (R2 in production, the local
-- `media` bucket here) and leaves the video for a person to approve. Only then can it reach the feed.

-- Settings -------------------------------------------------------------------------------------------

alter table public.app_config
  add column recordings_per_day int not null default 5 check (recordings_per_day > 0),
  add column upload_deadline interval not null default '15 minutes' check (upload_deadline > interval '0'),
  -- The Cloudflare Worker in production, the worker's own /v1 route on this computer.
  add column media_base_url text not null default 'http://127.0.0.1:55330';

-- Videos ---------------------------------------------------------------------------------------------

-- Media now lives under {id}/ in the media store, so the paths go. The `videos` bucket stays, empty.
drop policy "watch ready videos" on storage.objects;
drop function private.can_watch(text);

alter table public.videos
  drop column video_path,
  drop column poster_path,
  drop constraint videos_status_check,
  add constraint videos_status_check
    check (status in ('recording', 'uploaded', 'processing', 'review', 'ready', 'rejected', 'removed')),
  add column liveness_words text[] check (cardinality(liveness_words) = 2),
  -- In the `raw` bucket until a decision is made, then deleted and null.
  add column raw_path text unique,
  add column uploaded_at timestamptz,
  add column claimed_at timestamptz,
  add column attempts int not null default 0,
  -- HLS and poster under {id}/ in the media store.
  add column media_stored boolean not null default false,
  add column transcript text,
  add column language text,
  add column reject_reason text
    check (reject_reason in ('liveness', 'too_short', 'too_long', 'unreadable', 'expired', 'failed', 'review')),
  add constraint rejected_has_reason check ((status = 'rejected') = (reject_reason is not null));
create index on public.videos (uploaded_at) where status in ('uploaded', 'processing');

-- Spelled the same in English, Spanish and Catalan (accents aside), so the check works whatever language
-- someone speaks, and unlikely in an introduction. Public in this repo: the worker also refuses videos that
-- say many of them, or one recording reading the whole list would pass every pair.
create table private.liveness_words (word text primary key check (word ~ '^[a-z]{4,}$'));
alter table private.liveness_words enable row level security;
insert into private.liveness_words (word) values
  ('panda'), ('koala'), ('puma'), ('jaguar'), ('cobra'), ('condor'), ('alpaca'), ('hamster'), ('lemur'), ('dingo'),
  ('okapi'), ('tapir'), ('iguana'), ('anaconda'), ('orca'), ('tarantula'), ('chihuahua'), ('husky'), ('beagle'),
  ('pizza'), ('sushi'), ('tofu'), ('kiwi'), ('mango'), ('salsa'), ('paella'), ('tequila'), ('vodka'), ('kebab'),
  ('wasabi'), ('ramen'), ('burrito'), ('mozzarella'), ('tiramisu'), ('hummus'), ('falafel'), ('mojito'),
  ('tapioca'), ('quinoa'), ('piano'), ('banjo'), ('tuba'), ('oboe'), ('marimba'), ('bongo'), ('tango'), ('ballet'),
  ('jazz'), ('reggae'), ('golf'), ('judo'), ('karate'), ('rugby'), ('bingo'), ('domino'), ('sudoku'), ('karaoke'),
  ('origami'), ('pinball'), ('casino'), ('taxi'), ('robot'), ('radio'), ('sofa'), ('radar'), ('laser'),
  ('tractor'), ('gondola'), ('emoji'), ('pixel'), ('ninja'), ('samurai'), ('atlas'), ('opera'), ('motel'),
  ('album'), ('bonsai'), ('cactus'), ('lava'), ('tsunami'), ('tornado'), ('safari'), ('sauna'), ('tundra'),
  ('sahara'), ('oasis'), ('delta'), ('paris'), ('berlin'), ('toronto'), ('chicago'), ('miami'), ('dubai'),
  ('bali'), ('cuba'), ('panama'), ('peru'), ('chile'), ('malta'), ('oslo');

-- Where someone is in sign-up. New: `processing` while a video is checked, `profile` once one is approved.
create or replace function private.onboarding_step(uid uuid) returns text
language sql stable set search_path = '' as
$$
  select case
    when p.id is null then 'birthdate'
    when p.status in ('suspended', 'deleted') then case when p.birthdate is null then 'too_young' else 'suspended' end
    when private.current_answer(uid, 'terms') is not true or private.current_answer(uid, 'privacy') is not true
      then 'terms'
    when private.current_answer(uid, 'biometric_matching') is null then 'biometric_matching'
    when p.status = 'onboarding' then (
      select case
        when bool_or(v.status = 'ready') then 'profile'
        when bool_or(v.status in ('uploaded', 'processing', 'review')) then 'processing'
        else 'recording'
      end
      from public.videos v
      where v.user_id = uid
    )
    else 'done'
  end
  from (select) one_row left join public.profiles p on p.id = uid
$$;

-- Media URLs -----------------------------------------------------------------------------------------

-- {expires}/{video_id}, signed with the Vault key. The Cloudflare Worker and the local route check it the
-- same way (backend/media/worker.js, backend/worker/app/main.py); the three tests share one value.
create function private.media_token(key text, video_id uuid, expires bigint) returns text
language sql immutable as
$$
  select rtrim(translate(encode(extensions.hmac(expires || '/' || video_id, key, 'sha256'), 'base64'), '+/', '-_'), '=')
$$;

-- Valid for one to two hours, and the same all hour long, so players and the CDN can cache it.
-- The token sits in the path: HLS playlists name their parts relatively, and those keep it.
-- Null without a key in Vault.
create function private.media_url(video_id uuid, file text) returns text
language sql stable security definer set search_path = '' as
$$
  select c.media_base_url || '/v1/' || e.expires || '/' || private.media_token(k.decrypted_secret, video_id, e.expires)
    || '/' || video_id || '/' || file
  from public.app_config c
  cross join (select extract(epoch from date_trunc('hour', now()) + interval '2 hours')::bigint as expires) e
  left join vault.decrypted_secrets k on k.name = 'media_signing_key'
$$;

alter type public.video_card rename attribute video_path to video_url;
alter type public.video_card rename attribute poster_path to poster_url;

create or replace function private.to_card(
  v public.videos, p public.profiles, viewer_location extensions.geography, liked boolean
) returns public.video_card
language sql stable set search_path = '' as
$$
  select row(
    v.id, p.id, p.display_name, private.age(p.birthdate), p.city, p.job, p.interests, p.looking_for,
    -- Rounded up to whole kilometres, so nobody can be pinned to a street.
    greatest(1, ceil(extensions.st_distance(p.location, viewer_location) / 1000))::int,
    private.media_url(v.id, 'master.m3u8'), private.media_url(v.id, 'poster.jpg'), liked
  )::public.video_card
$$;

-- poster_url: the video of theirs you liked last.
drop function public.get_my_matches();
create function public.get_my_matches()
returns table (
  match_id uuid, user_id uuid, display_name text, age int, poster_url text,
  matched_videos int, activated_at timestamptz
)
language sql stable security definer set search_path = '' as
$$
  select m.id, p.id, p.display_name, private.age(p.birthdate), private.media_url(v.id, 'poster.jpg'),
    (select count(*)::int from public.match_videos mv where mv.match_id = m.id), m.activated_at
  from public.matches m
  join public.profiles p on p.id = case when m.user_a = auth.uid() then m.user_b else m.user_a end
  left join lateral (
    select v.id
    from public.match_videos mv
    join public.videos v on v.id in (mv.video_a, mv.video_b) and v.user_id = p.id
    where mv.match_id = m.id
    order by mv.created_at desc
    limit 1
  ) v on true
  where auth.uid() in (m.user_a, m.user_b) and m.state = 'active' and not private.is_blocked(m.user_a, m.user_b)
  order by m.activated_at desc
$$;

-- Your own videos, also while they wait for approval, and why one was turned down.
drop function public.get_my_videos();
create function public.get_my_videos()
returns table (
  video_id uuid, status text, reject_reason text, video_url text, poster_url text,
  views int, likes int, score numeric
)
language sql stable security definer set search_path = '' as
$$
  select v.id, v.status, v.reject_reason,
    case when v.media_stored then private.media_url(v.id, 'master.m3u8') end,
    case when v.media_stored then private.media_url(v.id, 'poster.jpg') end,
    v.views, v.likes, round(private.video_score(v.views, v.likes, c.min_views_for_score), 1)
  from public.videos v cross join public.app_config c
  where v.user_id = auth.uid() and v.status not in ('removed', 'recording')
  order by v.created_at desc
$$;

-- Recording, for the app ---------------------------------------------------------------------------

-- Two words to say, and where to upload. Only at the `recording` step, a few times a day.
-- ponytail: two calls at the same moment can both pass the daily limit; lock the profile if that matters.
create function public.start_recording() returns table (video_id uuid, words text[])
language plpgsql volatile security definer set search_path = '' as
$$
declare
  uid uuid := auth.uid();
  new_id uuid := gen_random_uuid();
begin
  if private.onboarding_step(uid) is distinct from 'recording' then
    raise exception 'not at the recording step' using errcode = '42501';
  end if;
  if (select count(*) from public.videos v where v.user_id = uid and v.created_at > now() - interval '1 day')
      >= (select c.recordings_per_day from public.app_config c) then
    raise exception 'too many recordings today' using errcode = '54000';
  end if;
  return query
  insert into public.videos (id, user_id, status, liveness_words, raw_path)
  values (new_id, uid, 'recording',
    (select array_agg(w.word) from (select l.word from private.liveness_words l order by random() limit 2) w),
    uid || '/' || new_id || '.mp4')
  returning id, liveness_words;
end
$$;

-- The upload is complete: queue it for the worker.
create function public.finish_recording(video_id uuid) returns text
language plpgsql volatile security definer set search_path = '' as
$$
begin
  update public.videos v set status = 'uploaded', uploaded_at = now()
  from public.app_config c
  where v.id = finish_recording.video_id and v.user_id = auth.uid() and v.status = 'recording'
    and v.created_at > now() - c.upload_deadline
    and exists (select 1 from storage.objects o where o.bucket_id = 'raw' and o.name = v.raw_path);
  if not found then
    raise exception 'no recording to finish' using errcode = '22023';
  end if;
  perform pg_notify('videos', finish_recording.video_id::text);
  return private.onboarding_step(auth.uid());
end
$$;

grant execute on function
  public.get_my_matches(),
  public.get_my_videos(),
  public.start_recording(),
  public.finish_recording(uuid)
to authenticated;

-- Only your own recording, only while it's open, and never read, replaced or deleted by the app.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('raw', 'raw', false, 64 * 1024 * 1024, '{video/mp4,video/quicktime}')
on conflict (id) do nothing;

create function private.can_upload(object_name text) returns boolean
language sql stable security definer set search_path = '' as
$$
  select exists (
    select 1
    from public.videos v cross join public.app_config c
    where v.raw_path = object_name and v.user_id = auth.uid() and v.status = 'recording'
      and v.created_at > now() - c.upload_deadline
  )
$$;
grant execute on function private.can_upload(text) to authenticated;

create policy "upload own recording" on storage.objects for insert to authenticated
  with check (bucket_id = 'raw' and private.can_upload(name));

-- The worker -----------------------------------------------------------------------------------------

-- The next upload to check. Locked rows are skipped, so two workers never take the same video. A job whose
-- worker died is taken again after ten minutes, at most three times. Also returns every liveness word.
create function private.claim_video()
returns table (video_id uuid, raw_path text, words text[], all_words text[])
language sql volatile security definer set search_path = '' as
$$
  update public.videos v set status = 'processing', attempts = v.attempts + 1, claimed_at = now()
  where v.id = (
    select w.id
    from public.videos w
    where w.attempts < 3
      and (w.status = 'uploaded' or (w.status = 'processing' and w.claimed_at < now() - interval '10 minutes'))
    order by w.uploaded_at
    limit 1
    for update skip locked
  )
  returning v.id, v.raw_path, v.liveness_words, (select array_agg(l.word order by l.word) from private.liveness_words l)
$$;

-- Passed the checks and stored as HLS: waits for a person.
create function private.video_checked(
  video_id uuid, duration_s int, transcript text, language text, poster_blur text
) returns void
language sql volatile security definer set search_path = '' as
$$
  update public.videos v
  set status = 'review', duration_s = video_checked.duration_s, transcript = video_checked.transcript,
    language = video_checked.language, poster_blur = video_checked.poster_blur, media_stored = true
  where v.id = video_checked.video_id and v.status = 'processing'
$$;

create function private.video_rejected(video_id uuid, reason text) returns void
language sql volatile security definer set search_path = '' as
$$
  update public.videos v set status = 'rejected', reject_reason = reason
  where v.id = video_rejected.video_id and v.status = 'processing'
$$;

-- Something broke on our side: try again, or give up after the third time.
create function private.video_failed(video_id uuid) returns void
language sql volatile security definer set search_path = '' as
$$
  update public.videos v
  set status = case when v.attempts >= 3 then 'rejected' else 'uploaded' end,
    reject_reason = case when v.attempts >= 3 then 'failed' end
  where v.id = video_failed.video_id and v.status = 'processing'
$$;

-- Ends recordings that were never sent, and lists the files that can go: raw files once a video is
-- decided, and the media of videos that were turned down or removed.
create function private.files_to_delete() returns table (video_id uuid, raw_path text, delete_media boolean)
language sql volatile security definer set search_path = '' as
$$
  with expired as (
    update public.videos v set status = 'rejected', reject_reason = 'expired'
    from public.app_config c
    where v.status = 'recording' and v.created_at < now() - c.upload_deadline
    returning v.id
  ), stuck as (
    update public.videos v set status = 'rejected', reject_reason = 'failed'
    where v.status = 'processing' and v.attempts >= 3 and v.claimed_at < now() - interval '10 minutes'
    returning v.id
  )
  select v.id, v.raw_path, v.media_stored and v.status in ('rejected', 'removed')
  from public.videos v
  where (v.raw_path is not null and v.status in ('ready', 'rejected', 'removed'))
    or (v.media_stored and v.status in ('rejected', 'removed'))
    or v.id in (select id from expired union all select id from stuck)
$$;

create function private.files_deleted(video_id uuid) returns void
language sql volatile security definer set search_path = '' as
$$
  update public.videos v
  set raw_path = null, media_stored = v.media_stored and v.status = 'ready'
  where v.id = files_deleted.video_id and v.status in ('ready', 'rejected', 'removed')
$$;

-- Production: `alter role worker login password '…'` in the dashboard, never in git.
do $$
begin
  if not exists (select from pg_roles where rolname = 'worker') then
    create role worker nologin;
  end if;
end
$$;
grant usage on schema private to worker;
grant execute on function
  private.claim_video(),
  private.video_checked(uuid, int, text, text, text),
  private.video_rejected(uuid, text),
  private.video_failed(uuid),
  private.files_to_delete(),
  private.files_deleted(uuid)
to worker;

-- The team, in Studio, after watching the raw file: select private.review_video('…', true);
create function private.review_video(video_id uuid, approve boolean) returns text
language sql volatile set search_path = '' as
$$
  update public.videos v
  set status = case when approve then 'ready' else 'rejected' end,
    reject_reason = case when approve then null else 'review' end
  where v.id = review_video.video_id and v.status = 'review'
  returning v.status
$$;
