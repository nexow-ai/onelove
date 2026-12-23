-- Test users for local development. Never run against a shared database: everyone has the same password.
-- Emails are user<N>@onelove.test. apps/onelove/lib/dev/sign_in_screen.dart lists the first six.
-- Their clips are drawn by tool/seed_media.py.

-- Local values only. Production: a random key with vault.create_secret, the same one in the Cloudflare
-- Worker, and a password for the worker role, all set in the dashboard.
select vault.create_secret('local-only-media-key', 'media_signing_key');
alter role worker login password 'local-worker';

create temp table person (n int primary key, id uuid default gen_random_uuid(), name text, gender text, job text);
insert into person (n, name, gender, job) values
  (1, 'Marc', 'man', 'architect'),       (2, 'Laia', 'woman', 'designer'),
  (3, 'Pol', 'man', 'baker'),            (4, 'Carla', 'woman', 'nurse'),
  (5, 'Júlia', 'woman', 'lawyer'),       (6, 'Àlex', 'nonbinary', 'sound engineer'),
  (7, 'Noa', 'woman', 'teacher'),        (8, 'Emma', 'woman', 'biologist'),
  (9, 'Berta', 'woman', 'chef'),         (10, 'Sofia', 'woman', 'journalist'),
  (11, 'Aina', 'woman', 'physio'),       (12, 'Jan', 'man', 'developer'),
  (13, 'Nil', 'man', 'photographer'),    (14, 'Martina', 'woman', 'musician'),
  (15, 'Oriol', 'man', 'carpenter'),     (16, 'Clara', 'woman', 'engineer'),
  (17, 'Biel', 'man', 'bartender'),      (18, 'Marta', 'woman', 'vet'),
  (19, 'Arnau', 'man', 'geologist'),     (20, 'Paula', 'woman', 'translator'),
  (21, 'Hugo', 'man', 'gardener'),       (22, 'Irene', 'woman', 'pharmacist'),
  (23, 'Leo', 'man', 'barista'),         (24, 'Ona', 'woman', 'illustrator'),
  (25, 'Pau', 'man', 'paramedic'),       (26, 'Elena', 'woman', 'economist'),
  (27, 'Roger', 'man', 'historian'),     (28, 'Mireia', 'woman', 'librarian'),
  (29, 'Bruno', 'man', 'tailor'),        (30, 'Queralt', 'woman', 'climber'),
  (31, 'Eric', 'man', 'pilot'),          (32, 'Judit', 'woman', 'editor'),
  (33, 'Gerard', 'man', 'luthier'),      (34, 'Sara', 'woman', 'dentist'),
  (35, 'Adrià', 'man', 'cook'),          (36, 'Txell', 'woman', 'florist'),
  (37, 'Iker', 'man', 'surf teacher'),   (38, 'Lucía', 'woman', 'data analyst'),
  (39, 'Ariel', 'nonbinary', 'dancer'),  (40, 'Mar', 'nonbinary', 'potter');

insert into auth.users (
  instance_id, id, aud, role, email, encrypted_password, email_confirmed_at, raw_app_meta_data, raw_user_meta_data,
  created_at, updated_at, confirmation_token, recovery_token, email_change, email_change_token_new
)
select '00000000-0000-0000-0000-000000000000', id, 'authenticated', 'authenticated', 'user' || n || '@onelove.test',
  extensions.crypt('onelove-dev', extensions.gen_salt('bf', 6)), now(),
  '{"provider": "email", "providers": ["email"]}', '{}', now(), now(), '', '', '', ''
from person;
insert into auth.identities (user_id, provider_id, provider, identity_data, created_at, updated_at)
select id, id::text, 'email', jsonb_build_object('sub', id, 'email', 'user' || n || '@onelove.test'), now(), now()
from person;

-- Around Barcelona, 22 to 41 years old, joined 5 to 40 days ago.
insert into public.profiles (id, display_name, birthdate, gender, city, location, job, interests, looking_for, is_premium, joined_at, status)
select id, name, current_date - make_interval(years => 22 + n * 7 % 20, days => n * 5), gender, 'Barcelona',
  extensions.st_point(2.17 + ((n * 37) % 21 - 10) * 0.006, 41.39 + ((n * 23) % 21 - 10) * 0.004), job,
  (array['climbing', 'jazz', 'sourdough disasters', 'sea swimming', 'board games', 'bad puns', 'film cameras', 'hiking in Montseny'])[1 + n % 7 : 2 + n % 7],
  (array['something serious', 'a slow start', 'seeing where it goes'])[1 + n % 3],
  n in (5, 20, 21), now() - make_interval(days => 5 + n * 11 % 36), 'live'
from person;
update public.profiles set joined_at = now() - interval '2 hours' where display_name = 'Àlex';

-- They said yes to everything, so they skip the sign-up steps.
insert into public.consents (user_id, kind, version, language, granted)
select p.id, t.kind, t.version, t.language, true from person p cross join public.legal_texts t;

insert into public.user_prefs (user_id, genders)
select id, case
    when gender = 'nonbinary' or n % 5 = 0 then '{woman,man,nonbinary}'
    when gender = 'man' then '{woman}'
    else '{man}'
  end::text[]
from person;

-- One video each, plus a second one for four people. Some are past the 50 views that make a score.
-- The ids name their folders in seed-media/, drawn by `make seed-media`.
insert into public.videos (id, user_id, status, duration_s, media_stored, poster_blur, views, likes, created_at)
select ('00000000-0000-4000-8000-' || lpad(v::text, 12, '0'))::uuid, p.id, 'ready', 4, true,
  'data:image/jpeg;base64,' || (array[
    '/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAA0JCgsKCA0LCgsODg0PEyAVExISEyccHhcgLikxMC4pLSwzOko+MzZGNywtQFdBRkxOUlNSMj5aYVpQYEpRUk//2wBDAQ4ODhMREyYVFSZPNS01T09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT0//wAARCAAgABIDASIAAhEBAxEB/8QAGQAAAgMBAAAAAAAAAAAAAAAAAAIEBQYD/8QAIRAAAgIBBAIDAAAAAAAAAAAAAQMAAgQFERITISIxMmH/xAAYAQACAwAAAAAAAAAAAAAAAAAEBQIDBv/EAB0RAAIBBQEBAAAAAAAAAAAAAAECAAMEERIhEwX/2gAMAwEAAhEDEQA/AL+960G9iAIq3LZ9LAyn1XtyjVCr8eUj4WJkabkirGmwt+ywuA2sctUw+mJpISP2wk8QjQzPZ72Vyl2Wfg+YrslrdQoSfUCc3W5Xig7WBjFfmqy+hPYmr3gFzwczLoO8QkAMOwhBfMzQCqk//9k=',
    '/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAA0JCgsKCA0LCgsODg0PEyAVExISEyccHhcgLikxMC4pLSwzOko+MzZGNywtQFdBRkxOUlNSMj5aYVpQYEpRUk//2wBDAQ4ODhMREyYVFSZPNS01T09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT0//wAARCAAgABIDASIAAhEBAxEB/8QAGQAAAgMBAAAAAAAAAAAAAAAAAAUBBAYD/8QAIRAAAgICAQQDAAAAAAAAAAAAAQIAAwQRBRITITEyYXH/xAAWAQEBAQAAAAAAAAAAAAAAAAADBQT/xAAdEQACAgIDAQAAAAAAAAAAAAAAAgERAxIEExRR/9oADAMBAAIRAxEAPwBmzqg2xAEhLUs+DAxVnizLYUVv07nGjDv4y8B7SwaVm5ELljGDCTK7D6Eq9/7hNekh2Z7LzjRl1uG158wyuUOTnoA+1Amf5S5nyCN+pWotZblbZ9yVmdfVv8HW+ujbi/x7hFS3npH5CXd0MtSf/9k=',
    '/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAA0JCgsKCA0LCgsODg0PEyAVExISEyccHhcgLikxMC4pLSwzOko+MzZGNywtQFdBRkxOUlNSMj5aYVpQYEpRUk//2wBDAQ4ODhMREyYVFSZPNS01T09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT0//wAARCAAgABIDASIAAhEBAxEB/8QAGQAAAgMBAAAAAAAAAAAAAAAAAAYCBAcF/8QAJBAAAQQBBAEFAQAAAAAAAAAAAQACAwQFBhESIUEUMTNRYXH/xAAYAQADAQEAAAAAAAAAAAAAAAACAwUBBP/EABwRAAICAgMAAAAAAAAAAAAAAAABAhEDEhMUQf/aAAwDAQACEQMRAD8A0F8jY28nuAH6oxTxS/G8O/hS7qF89jjXhk48vKoYeC3jbjWSzF7XfZUqMLhsYo2rHVCrCbr3QkciBsTNQ5D09qJwft32q1fLCzl4wJAWgJZ1PbfNkHN5HYLm0LD4bcbw477ruxYX169DTetGxifodoS/HecY2nfwEKLpMSf/2Q=='
  ])[1 + v % 3],
  views, views * (2 + v % 5) / 10, now() - make_interval(days => 4, mins => v)
from generate_series(1, 44) v
join person p on p.n = case when v <= 40 then v else v - 40 end
-- The first eleven have few views, so they come up first and the prepared situations are easy to find.
cross join lateral (select case when p.n = 6 then 0 when p.n <= 11 then p.n % 4 else 20 + v * 13 % 120 end as views) x;
update public.profiles p set total_views = (select sum(views) from public.videos v where v.user_id = p.id);

-- Prepared situations, made with the real functions so that they follow the real rules.
create function pg_temp.likes(liker text, liked text) returns void language plpgsql as
$$
begin
  perform set_config('request.jwt.claims', json_build_object('sub', (select id from person where name = liker))::text, true);
  perform public.like_video((select v.id from public.videos v join person p on p.id = v.user_id where p.name = liked order by v.created_at desc limit 1));
end
$$;
do $$
declare pair text[];
begin
  -- Three people already like Marc. The first he likes back becomes his match, the others wait.
  foreach pair slice 1 in array array[['Laia', 'Marc'], ['Noa', 'Marc'], ['Emma', 'Marc']] loop
    perform pg_temp.likes(pair[1], pair[2]);
  end loop;
  -- Pol has his one match and three people waiting. Júlia is Premium and has two.
  foreach pair slice 1 in array array[['Pol', 'Carla'], ['Pol', 'Berta'], ['Pol', 'Sofia'], ['Pol', 'Aina'], ['Júlia', 'Jan'], ['Júlia', 'Nil']] loop
    perform pg_temp.likes(pair[1], pair[2]);
    perform pg_temp.likes(pair[2], pair[1]);
  end loop;
end $$;
