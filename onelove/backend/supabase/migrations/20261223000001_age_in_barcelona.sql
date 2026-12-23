-- Ages by Barcelona's date in every session, as set_birthdate already did (decision 002). With the
-- session's date, adults_only ran again on every update of a profile and refused someone who had turned
-- 18 in Barcelona while it was still the day before on the server.
-- Still no `set search_path`, so Postgres can inline it (see 20261221000001_profiles.sql).
create or replace function private.age(birthdate date) returns int
language sql stable as
$$ select extract(year from pg_catalog.age((pg_catalog.now() at time zone 'Europe/Madrid')::date, birthdate))::int $$;
