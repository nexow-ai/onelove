# /// script
# requires-python = ">=3.12"
# dependencies = ["psycopg[binary]>=3.2"]
# ///
"""Does the fair queue even out views per day? Simulates 1,000 people in a transaction that is rolled back.

Run with `make test-fairness`. Everyone starts at zero views after joining 1 to 15 days ago.
"""

import os
import sys

import psycopg

DB = os.environ.get("DB_URL", "postgresql://postgres:postgres@127.0.0.1:55322/postgres")
SESSIONS = 1600  # of 10 videos each: about 2 views per person and day

SETUP = """
select setseed(0.42);
delete from auth.users;
insert into auth.users (id, email)
select id, id || '@fairness.example.test' from (select gen_random_uuid() as id from generate_series(1, 1000)) u;
insert into public.profiles (id, display_name, birthdate, gender, status, joined_at)
select id, 'Test', current_date - make_interval(days => (365.25 * (20 + 25 * random()))::int),
  case when random() < {men} then 'man' else 'woman' end, 'live', now() - make_interval(secs => 86400 * (1 + 14 * random()))
from auth.users;
insert into public.user_prefs (user_id, genders, age_min, age_max)
select id, case gender when 'man' then '{{woman}}' else '{{man}}' end::text[],
  case when {picky} then greatest(18, private.age(birthdate) - 8) else 18 end,
  case when {picky} then private.age(birthdate) + 8 else 99 end
from public.profiles;
insert into public.videos (user_id, status, video_path, poster_path)
select id, 'ready', id || '.mp4', id || '.jpg' from public.profiles;
"""

WATCH = """
do $$
declare viewer uuid;
begin
  for i in 1..%d loop
    select id into viewer from public.profiles order by random() limit 1;
    perform set_config('request.jwt.claims', json_build_object('sub', viewer)::text, true);
    perform public.record_view(f.video_id, 5000) from public.get_feed(10) f;
  end loop;
end $$
"""

RESULT = """
select gender, count(*), percentile_cont(0.5) within group (order by perday),
  percentile_cont(0.05) within group (order by perday), percentile_cont(0.95) within group (order by perday),
  min(perday), max(perday)
from (
  select gender, total_views / (extract(epoch from now() - joined_at) / 86400) as perday
  from public.profiles where joined_at < now() - interval '7 days'
) p group by gender order by gender
"""


def simulate(name, men, picky):
    print(f"\n{name}\n  {'':6} people  median views/day   p5    p95   p95/p5   min    max   max/min")
    worst = 0
    with psycopg.connect(DB) as db:
        db.execute(SETUP.format(men=men, picky=picky))
        db.execute(WATCH % SESSIONS)
        for gender, people, median, p5, p95, low, high in db.execute(RESULT):
            spread, ratio = (float(b / a) if a else float("inf") for a, b in ((p5, p95), (low, high)))
            worst = max(worst, spread)
            print(
                f"  {gender:6} {people:6}  {median:16.2f} {p5:6.2f} {p95:6.2f} {spread:7.2f} {low:6.2f} {high:6.2f} {ratio:8.2f}"
            )
        db.rollback()
    return worst


if __name__ == "__main__":
    scenarios = {
        "balanced": ("As many men as women, any age", 0.5, "false"),
        "skewed": ("75% men, as on many dating apps, ages within 8 years", 0.75, "true"),
    }
    for key in sys.argv[1:] or scenarios:
        simulate(*scenarios[key])
