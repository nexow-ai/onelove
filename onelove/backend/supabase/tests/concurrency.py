# /// script
# requires-python = ">=3.12"
# dependencies = ["psycopg[binary]>=3.2"]
# ///
"""Do parallel likes and endings respect the one-match rule, and do parallel workers each get their own
video? pgTAP runs in one session, so it can't tell.

Run with `make test-concurrency`. Adds its own users to the local database and removes them again. The
workers also take any other upload waiting there.
"""

import os
import threading
import uuid
from concurrent.futures import ThreadPoolExecutor

import psycopg

DB = os.environ.get("DB_URL", "postgresql://postgres:postgres@127.0.0.1:55322/postgres")
WORKER_DB = os.environ.get("WORKER_DB_URL", "postgresql://worker:local-worker@127.0.0.1:55322/postgres")
DOMAIN = "concurrency.example.test"


def add_users(db, count):
    """Free users with one ready video each, as (user id, video id)."""
    users = [(uuid.uuid4(), uuid.uuid4()) for _ in range(count)]
    for user, video in users:
        db.execute("insert into auth.users (id, email) values (%s, %s)", (user, f"{user}@{DOMAIN}"))
        db.execute(
            "insert into public.profiles (id, display_name, birthdate, gender, status)"
            " values (%s, 'Test', '1995-01-01', 'nonbinary', 'live')",
            (user,),
        )
        db.execute(
            "insert into public.videos (id, user_id, status) values (%s, %s, 'ready')",
            (video, user),
        )
    return users


def at_once(calls):
    """Run (user, sql, argument) calls in one session each, all released at the same moment."""
    start = threading.Barrier(len(calls))

    def run(call):
        user, sql, argument = call
        with psycopg.connect(DB) as db:
            db.execute("select set_config('request.jwt.claims', %s, true)", (f'{{"sub":"{user}"}}',))
            start.wait(timeout=30)
            db.execute(sql, (argument,))

    with ThreadPoolExecutor(len(calls)) as pool:
        list(pool.map(run, calls))  # re-raises errors, deadlocks included


def like(user, video):
    return user, "select public.like_video(%s)", video


def states(db, users):
    ids = [user for user, _ in users]
    rows = db.execute(
        "select state, count(*) from public.matches where user_a = any(%s) or user_b = any(%s) group by state",
        (ids, ids),
    )
    return dict(rows.fetchall())


def check_rule(db):
    """Nobody has two active matches, and nobody waits while both sides are free."""
    over = db.execute(
        "select count(*) from (select u from public.matches m join auth.users a on a.id = m.user_a,"
        " unnest(array[m.user_a, m.user_b]) u where m.state = 'active' and a.email like %s"
        " group by u having count(*) > 1) x",
        (f"%{DOMAIN}",),
    ).fetchone()[0]
    stuck = db.execute(
        "select count(*) from public.matches m join auth.users a on a.id = m.user_a"
        " where m.state = 'waiting' and a.email like %s"
        " and private.has_free_slot(m.user_a) and private.has_free_slot(m.user_b)",
        (f"%{DOMAIN}",),
    ).fetchone()[0]
    assert over == 0, f"{over} free users have more than one active match"
    assert stuck == 0, f"{stuck} matches wait although both sides are free"


def everyone_likes_one_person(db):
    popular, *fans = add_users(db, 21)
    at_once([like(popular[0], video) for _, video in fans])
    at_once([like(fan, popular[1]) for fan, _ in fans])
    assert states(db, [popular]) == {"active": 1, "waiting": 19}, states(db, [popular])
    check_rule(db)


def pairs_like_each_other(db):
    for _ in range(2):  # 25 pairs at a time: Postgres allows 100 connections
        users = add_users(db, 50)
        pairs = list(zip(users[::2], users[1::2], strict=True))
        at_once([like(a[0], b[1]) for a, b in pairs] + [like(b[0], a[1]) for a, b in pairs])
        assert states(db, users) == {"active": 25}, f"a pair missed each other: {states(db, users)}"


def many_matches_end(db):
    left, right = add_users(db, 8), add_users(db, 8)
    for a in left:  # everyone matches with everyone on the other side: 64 matches, 8 can be active
        at_once([like(a[0], b[1]) for b in right] + [like(b[0], a[1]) for b in right])
    check_rule(db)
    ended = 0
    while active := db.execute(
        "select id, user_a from public.matches where state = 'active' and (user_a = any(%s) or user_b = any(%s))",
        ([u for u, _ in left], [u for u, _ in left]),
    ).fetchall():
        at_once([(user, "select public.end_match(%s)", match) for match, user in active])
        ended += len(active)
        check_rule(db)
    assert ended == 64, f"only {ended} of 64 matches ever became active"


def workers_never_share_a_video(db):
    [(user, _)] = add_users(db, 1)
    videos = {uuid.uuid4() for _ in range(10)}
    for video in videos:
        db.execute(
            "insert into public.videos (id, user_id, status, liveness_words, raw_path, uploaded_at)"
            " values (%s, %s, 'uploaded', '{piano,cactus}', %s, now())",
            (video, user, f"{user}/{video}.mp4"),
        )
    start = threading.Barrier(20)

    def claim(_):
        with psycopg.connect(WORKER_DB) as worker:
            start.wait(timeout=30)
            return [row[0] for row in worker.execute("select video_id from private.claim_video()")]

    with ThreadPoolExecutor(20) as pool:
        claimed = [video for rows in pool.map(claim, range(20)) for video in rows]
    assert len(claimed) == len(set(claimed)), "two workers got the same video"
    assert videos <= set(claimed), f"{len(videos - set(claimed))} uploads were not taken"


if __name__ == "__main__":
    with psycopg.connect(DB, autocommit=True) as db:
        try:
            for scenario in (
                everyone_likes_one_person,
                pairs_like_each_other,
                many_matches_end,
                workers_never_share_a_video,
            ):
                scenario(db)
                print("ok  ", scenario.__name__.replace("_", " "))
        finally:
            db.execute("delete from auth.users where email like %s", (f"%{DOMAIN}",))
