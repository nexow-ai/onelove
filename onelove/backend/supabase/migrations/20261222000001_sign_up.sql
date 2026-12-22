-- Signing up: birthdate, consents, and which step comes next.

-- A profile starts with only a birthdate. The rest comes later, but nobody goes live without it.
alter table public.profiles
  alter column display_name drop not null,
  alter column birthdate drop not null,
  alter column gender drop not null,
  add constraint complete_when_live check (status <> 'live' or num_nulls(display_name, birthdate, gender) = 0),
  -- Depends on today's date, which is safe here: an adult stays an adult.
  add constraint adults_only check (private.age(birthdate) >= 18);

-- What people are asked to agree to. Every version stays, as proof of what somebody saw.
-- Only a migration may publish one. Drafts are in legal_drafts.sql, which never runs in production.
create table public.legal_texts (
  kind text not null check (kind in ('terms', 'privacy', 'biometric_matching')),
  version text not null,
  language text not null,
  body text not null,
  published_at timestamptz not null,
  primary key (kind, version, language)
);

-- A log: rows are only added. The latest one per person and kind counts.
create table public.consents (
  id bigint generated always as identity primary key,
  user_id uuid not null references public.profiles (id) on delete cascade,
  kind text not null,
  version text not null,
  language text not null,
  granted boolean not null,
  decided_at timestamptz not null default now(),
  foreign key (kind, version, language) references public.legal_texts
);
create index on public.consents (user_id, kind, id desc);

alter table public.legal_texts enable row level security;
alter table public.consents enable row level security;
revoke all on public.legal_texts, public.consents from anon, authenticated;
grant select on public.legal_texts to anon, authenticated;
grant select on public.consents to authenticated;

create policy "published texts" on public.legal_texts for select to anon, authenticated
  using (published_at <= now());
create policy "own consents" on public.consents for select to authenticated
  using (user_id = (select auth.uid()));

-- The version people have to answer now, or null when nothing is published.
create function private.current_version(of_kind text) returns text
language sql stable set search_path = '' as
$$
  select version from public.legal_texts
  where kind = of_kind and published_at <= now()
  order by published_at desc limit 1
$$;

-- What this person answered to the current version, or null if they have not.
create function private.current_answer(uid uuid, of_kind text) returns boolean
language sql stable set search_path = '' as
$$
  select granted from public.consents
  where user_id = uid and kind = of_kind and version = private.current_version(of_kind)
  order by id desc limit 1
$$;

-- What stands between this person and the app. Without published texts nobody gets past 'terms'.
create function private.onboarding_step(uid uuid) returns text
language sql stable set search_path = '' as
$$
  select case
    when p.id is null then 'birthdate'
    when p.status in ('suspended', 'deleted') then case when p.birthdate is null then 'too_young' else 'suspended' end
    when private.current_answer(uid, 'terms') is not true or private.current_answer(uid, 'privacy') is not true
      then 'terms'
    when private.current_answer(uid, 'biometric_matching') is null then 'biometric_matching'
    when p.status = 'onboarding' then 'recording'
    else 'done'
  end
  from (select) one_row left join public.profiles p on p.id = uid
$$;

create function public.get_onboarding_step() returns text
language sql stable security definer set search_path = '' as
$$ select private.onboarding_step(auth.uid()) $$;

-- Works once. Minors are locked out without keeping their birthdate, so a second try with another
-- date changes nothing. Barcelona's date, or people turning 18 there would be locked out until the
-- server's midnight has passed too.
create function public.set_birthdate(birthdate date) returns text
language plpgsql volatile security definer set search_path = '' set timezone = 'Europe/Madrid' as
$$
declare
  adult boolean := private.age(set_birthdate.birthdate) >= 18;
begin
  if set_birthdate.birthdate is null
    or set_birthdate.birthdate not between current_date - interval '120 years' and current_date then
    raise exception 'not a birthdate' using errcode = '22023';
  end if;
  insert into public.profiles (id, birthdate, status)
  values (
    auth.uid(),
    case when adult then set_birthdate.birthdate end,
    case when adult then 'onboarding' else 'suspended' end
  )
  on conflict (id) do nothing;
  return private.onboarding_step(auth.uid());
end
$$;

create function public.set_consent(kind text, version text, language text, granted boolean) returns text
language plpgsql volatile security definer set search_path = '' as
$$
begin
  if private.onboarding_step(auth.uid()) in ('birthdate', 'too_young', 'suspended') then
    raise exception 'not allowed to sign up' using errcode = '42501';
  end if;
  if set_consent.version is distinct from private.current_version(set_consent.kind) then
    raise exception 'not the current version' using errcode = '22023';
  end if;
  if set_consent.kind <> 'biometric_matching' and not set_consent.granted then
    raise exception 'required' using errcode = '22023';
  end if;
  -- Repeating the same answer adds nothing to the log.
  if private.current_answer(auth.uid(), set_consent.kind) is distinct from set_consent.granted then
    insert into public.consents (user_id, kind, version, language, granted)
    values (auth.uid(), set_consent.kind, set_consent.version, set_consent.language, set_consent.granted);
  end if;
  return private.onboarding_step(auth.uid());
end
$$;

grant execute on function
  public.get_onboarding_step(), public.set_birthdate(date), public.set_consent(text, text, text, boolean)
to authenticated;

-- Supabase also takes sign-ups with a password, and keeps that password when the owner of the address
-- confirms it later with a code. So a stranger could register your address and wait for you to join.
-- OneLove has no passwords: forget them the moment an address is confirmed.
create function private.forget_password() returns trigger
language plpgsql set search_path = '' as
$$
begin
  new.encrypted_password := null;
  return new;
end
$$;
create trigger forget_password_on_confirm before update of email_confirmed_at on auth.users
  for each row when (old.email_confirmed_at is null and new.email_confirmed_at is not null)
  execute function private.forget_password();
