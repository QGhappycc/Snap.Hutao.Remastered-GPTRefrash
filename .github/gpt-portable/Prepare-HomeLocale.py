"""Use the app's own schema for disposable, signed-out regional profiles."""
import os
from pathlib import Path
import re
import sqlite3
import sys

assert os.environ.get('GITHUB_ACTIONS') == 'true' and os.environ.get('RUNNER_ENVIRONMENT') == 'github-hosted'
temp = Path(os.environ['RUNNER_TEMP']).resolve()
profile = Path(sys.argv[1]).resolve()
region = sys.argv[2]
assert profile.name == 'Snap.Hutao.Data' and profile.parent.parent == temp
assert re.fullmatch(r'Home [0-9a-f-]{36}', profile.parent.name)
assert (profile / 'settings.json').is_file()
assert region in ('seed', 'cn_gf01', 'os_usa')

# Include any WAL pages. The anonymous seed contains no users. Both live runs
# start without a Calendar cache, so they have to read the actual game feeds.
baseline = temp / 'SignedOutHome.db'
db = profile / 'Userdata.db'
src, dst = (db, baseline) if region == 'seed' else (baseline, db)
assert src.is_file() and not src.is_symlink() and not dst.exists()
with sqlite3.connect(src.as_uri() + '?mode=ro', uri=True) as original:
    assert original.execute('SELECT COUNT(*) FROM users').fetchone()[0] == 0
    with sqlite3.connect(dst) as target:
        original.backup(target)
        if region != 'seed':
            locale = 'zh-Hans' if region == 'cn_gf01' else 'en'
            target.executemany('INSERT INTO settings (Key, Value) VALUES (?, ?) ON CONFLICT(Key) DO UPDATE SET Value=excluded.Value', [
                ('Snap::Hutao::Globalization::Region::Announcement', region),
                ('Snap::Hutao::Globalization::PrimaryLanguage', locale),
            ])
        assert target.execute('SELECT COUNT(*) FROM users').fetchone()[0] == 0
