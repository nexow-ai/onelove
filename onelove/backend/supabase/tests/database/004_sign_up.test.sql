-- Birthdate, consents and the order of the steps. tests/sign_up.py does the same through the real API.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = public, extensions;

select plan(33);

delete from auth.users; -- the seed; rolled back below
delete from legal_texts;

create function pg_temp.person(n int) returns uuid language sql immutable as
$$ select ('00000000-0000-0000-0000-' || to_char(n, 'FM000000000000'))::uuid $$;
create function pg_temp.act_as(n int) returns void language sql as
$$ select set_config('request.jwt.claims', json_build_object('sub', pg_temp.person(n))::text, true) $$;
create function pg_temp.years_ago(years int, days int default 0) returns date language sql as
$$ select ((now() at time zone 'Europe/Madrid')::date - make_interval(years => years) + make_interval(days => days))::date $$;

insert into auth.users (id, email) select pg_temp.person(n), n || '@pgtap.example.test' from generate_series(1, 5) n;

-- Birthdate
select pg_temp.act_as(1);
select is(get_onboarding_step(), 'birthdate', 'someone new starts with the birthdate');
select throws_ok('select set_birthdate(null)', '22023', null, 'the birthdate is required');
select throws_ok($$select set_birthdate(current_date + 5)$$, '22023', null, 'not born yet');
select throws_ok($$select set_birthdate('1850-01-01')$$, '22023', null, 'nobody is that old');
select throws_ok($$select set_consent('terms', 'v1', 'en', true)$$, '42501', null, 'no consent before the birthdate');
select is(set_birthdate(pg_temp.years_ago(18)), 'terms', '18 today is old enough');
select is(set_birthdate('1990-01-01'), 'terms', 'a second birthdate is ignored');
select is((select birthdate from profiles where id = auth.uid()), pg_temp.years_ago(18), 'and the first one stays');

select pg_temp.act_as(2);
select is(set_birthdate(pg_temp.years_ago(18, 1)), 'too_young', '18 tomorrow is too young');
select is((select birthdate from profiles where id = auth.uid()), null, 'a minor''s birthdate is not kept');
select is(set_birthdate('1990-01-01'), 'too_young', 'trying an older birthdate does not help');
select throws_ok($$select set_consent('terms', 'v1', 'en', true)$$, '42501', null, 'a minor cannot go on');

-- The age check uses Barcelona's date in every session, not only in set_birthdate. At any moment Pago
-- Pago is a day behind Barcelona or Kiritimati a day ahead.
set local timezone = 'Pacific/Pago_Pago';
select lives_ok($$update profiles set birthdate = birthdate where id = pg_temp.person(1)$$,
  '18 today in Barcelona stays an adult where it is still yesterday');
set local timezone = 'Pacific/Kiritimati';
select throws_ok($$update profiles set birthdate = pg_temp.years_ago(18, 1) where id = pg_temp.person(2)$$,
  '23514', null, '18 tomorrow in Barcelona is a minor where it is already tomorrow');
reset timezone;
select throws_ok(
  $$insert into profiles (id, birthdate) values (pg_temp.person(5), pg_temp.years_ago(17))$$,
  '23514', null, 'the table refuses minors too');

-- Consents
select pg_temp.act_as(1);
select throws_ok($$select set_consent('terms', 'v1', 'en', true)$$, '22023', null, 'nothing published, nothing to accept');
select is(get_onboarding_step(), 'terms', 'without published texts nobody gets past the terms');

insert into legal_texts (kind, version, language, body, published_at) values
  ('terms', 'v1', 'en', 'Terms', now() - interval '2 days'),
  ('privacy', 'v1', 'en', 'Privacy', now() - interval '2 days'),
  ('biometric_matching', 'v1', 'en', 'Face and voice', now() - interval '2 days'),
  ('terms', 'v2', 'en', 'Terms from tomorrow', now() + interval '1 day');

select throws_ok($$select set_consent('terms', 'v1', 'en', false)$$, '22023', null, 'the terms are not optional');
select throws_ok($$select set_consent('terms', 'v2', 'en', true)$$, '22023', null, 'tomorrow''s version cannot be accepted yet');
select throws_ok($$select set_consent('terms', 'v1', 'xx', true)$$, '23503', null, 'only a text that exists can be accepted');
select is(set_consent('terms', 'v1', 'en', true), 'terms', 'the privacy policy is still missing');
select is(set_consent('privacy', 'v1', 'en', true), 'biometric_matching', 'then face and voice');
select is(set_consent('biometric_matching', 'v1', 'en', false), 'recording', 'saying no is fine');
select is(set_consent('biometric_matching', 'v1', 'en', true), 'recording', 'and can change');
select set_consent('biometric_matching', 'v1', 'en', true);
select results_eq(
  $$select kind, version, granted from consents where user_id = auth.uid() order by id$$,
  $$values ('terms', 'v1', true), ('privacy', 'v1', true), ('biometric_matching', 'v1', false), ('biometric_matching', 'v1', true)$$,
  'every answer is kept with its version, repeated ones once');

-- Going live, and a new version
select throws_ok(
  $$update profiles set status = 'live' where id = auth.uid()$$, '23514', null, 'nobody goes live without a name and gender');
update profiles set status = 'live', display_name = 'One', gender = 'woman' where id = auth.uid();
select is(get_onboarding_step(), 'done', 'a live profile is done');
update legal_texts set published_at = now() where version = 'v2';
select is(get_onboarding_step(), 'terms', 'a new version asks again, live or not');
select throws_ok($$select set_consent('terms', 'v1', 'en', true)$$, '22023', null, 'the old version no longer counts');
select is(set_consent('terms', 'v2', 'en', true), 'done', 'accepting it is enough');

-- Who can read what
select pg_temp.act_as(3);
select set_birthdate('1990-01-01');
set local role authenticated;
select is((select count(*)::int from consents), 0, 'other people''s consents are not readable');
select throws_ok(
  $$insert into consents (user_id, kind, version, language, granted) values (auth.uid(), 'terms', 'v2', 'en', true)$$,
  '42501', null, 'consents only go through set_consent');
set local role anon;
select is((select count(*)::int from legal_texts), 4, 'the texts are readable before signing in');
reset role;

select * from finish();
rollback;
