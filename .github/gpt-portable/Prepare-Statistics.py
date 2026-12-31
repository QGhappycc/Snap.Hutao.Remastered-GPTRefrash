"""Write synthetic samples only in the hosted, network-blocked cache test."""
from datetime import datetime, timedelta, timezone
from pathlib import Path
import json
import os
import re
import sqlite3
import sys

assert os.environ.get('GITHUB_ACTIONS') == 'true' and os.environ.get('RUNNER_ENVIRONMENT') == 'github-hosted'
temp = Path(os.environ['RUNNER_TEMP']).resolve()
profile = Path(sys.argv[1]).resolve()
assert profile.name == 'Snap.Hutao.Data' and profile.parent.parent == temp
assert re.fullmatch(r'Home [0-9a-f-]{36}', profile.parent.name)
assert (profile / 'settings.json').is_file()
db = profile / 'Userdata.db'
assert not db.exists()
baseline = temp / 'SignedOutHome.db'
assert baseline.is_file() and not baseline.is_symlink()
with sqlite3.connect(baseline.as_uri() + '?mode=ro', uri=True) as original:
    assert original.execute('SELECT COUNT(*) FROM users').fetchone()[0] == 0
    assert original.execute('SELECT COUNT(*) FROM gacha_archives').fetchone()[0] == 0
    with sqlite3.connect(db) as copy:
        original.backup(copy)
        # Cover the existing local archive UI here. Live and Offline use the new guest pivot.
        copy.execute('INSERT INTO gacha_archives (InnerId, Uid, IsSelected) VALUES (?, ?, 1)',
                     ('00000000-0000-4000-8000-000000000001', '100000000'))

# Use the provider's 04:00 UTC+8 rollovers. Deliberately different counts and
# ratios let UI Automation distinguish tabs, periods, and empty reports.
now = datetime.now(timezone.utc)
current = now + timedelta(hours=4)
month = (current.year - 2024) * 12 + current.month - 7
abyss = 97 + month - int(current.day < 16)
theater = 3 + month
stamp = int(now.timestamp() * 1000)
cache = profile / 'Cache' / 'PublicStatistics'
cache.mkdir()
def save(name, sample):
    dest = cache / (name + '.json')
    dest.write_text(json.dumps(sample, separators=(',', ':')), encoding='utf-8')
    stale = now.timestamp() - 7200
    os.utime(dest, (stale, stale))

def floor(rate):
    return [dict(Floor=11, Ranks=[dict(Item=10000003, Rate=rate)]), dict(Floor=12, Ranks=[])]

def summary(period, count):
    return dict(ScheduleId=period, RecordTotal=count, SpiralAbyssTotal=count, SpiralAbyssPassed=count,
                SpiralAbyssFullStar=0, SpiralAbyssStarTotal=34 * count, SpiralAbyssBattleTotal=25 * count,
                Timestamp=stamp if count else 0)

save(f'kirara-abyss-{abyss}', dict(
    summary=summary(abyss, 8), usage=floor(.5), appearance=floor(.25),
    holding=[dict(AvatarId=10000003, HoldingRate=.75,
                  Constellations=[dict(Item=i, Rate=float(i == 0)) for i in range(7)])],
    teams=[dict(Floor=11, Up=[dict(Item='10000003,10000014,10000015,10000016', Rate=3)],
                Down=[dict(Item='10000006,10000020,10000023,10000024', Rate=2)])]))
save(f'abyss-{abyss-1}', dict(summary=summary(abyss-1, 0)))
save(f'kirara-theater-{theater}', dict(ScheduleId=theater, RecordTotal=4, Timestamp=stamp,
                               BackupAvatarRates=[dict(Item=10000003, Rate=.5)]))
save(f'theater-{theater-1}', dict(ScheduleId=theater-1, RecordTotal=0, Timestamp=0, BackupAvatarRates=[]))

# This source uses its own history IDs, calendar dates and team identity keys.
# Never copy a real profile, a network response, or externally hosted images.
for delta, total in ((0, 8), (1, 40)):
    index = abyss - 97 + 2024 * 12 + 6 - delta
    day = f'{index // 12:04}-{index % 12 + 1:02}-16'
    heroes = [
        dict(name='甲', ename='Alpha', avatar='portrait-one', use=3, own=6,
             c0_rate=80, c1_rate=0, c2_rate=0, c3_rate=0, c4_rate=0, c5_rate=0, c6_rate=20),
        dict(name='乙', ename='Beta', avatar='portrait-two', use=2, own=2),
    ]
    party = dict(role=[dict(avatar=h['avatar']) for h in heroes], use=2, up_use_num=1, down_use_num=1)
    save(f'yshelper-{abyss-delta}', dict(
        code=200, top_own=total, update=day, last_update=day + ' 04:00',
        history_list=[dict(value=105), dict(value=102)],
        result=[[dict(list=heroes)], [], [], [party]]))

# A fixed table for the current character + weapon events and a previous
# character banner. It never goes into the package or the live test profile.
asia = now.astimezone(timezone(timedelta(hours=8)))
def banner(group, days):
    start = asia - timedelta(days=days)
    return dict(group=group, start=start.strftime('%Y-%m-%d 06:00:00'),
                end=(start + timedelta(days=16)).strftime('%Y-%m-%d 17:59:59'))

save('paimon-banners', [banner(3, 28), banner(3, 6), banner(4, 6), banner(5, 120)])
for code, age, total in [(300001, 28, 321), (300002, 6, 901), (400001, 6, 432)]:
    save(f'paimon-wish-{code}', dict(
        time=now.isoformat(timespec='seconds'), total=dict(users=50, all=total, legendary=5, rare=30),
        pityAverage=dict(legendary=51.75), median=dict(legendary=60),
        pullByDay=[dict(day=(asia - timedelta(days=age)).strftime('%Y-%m-%dT23:00:00.000Z'))]))
