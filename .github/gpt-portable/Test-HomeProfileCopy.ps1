# Validate the notice and profile isolation using only the signed-out installation
# created by Test-Live on this disposable worker. Never open a developer profile.
param(
    [Parameter(Mandatory)][ValidatePattern('^2\.0\.2\d\d\.\d{6}$')][string]$Version,
    [Parameter(Mandatory)][ValidatePattern('^[a-f0-9]{64}$')][string]$ArchiveHash
)
$ErrorActionPreference = 'Stop'
if ($env:GITHUB_ACTIONS -ne 'true' -or $env:RUNNER_ENVIRONMENT -ne 'github-hosted' -or !$env:RUNNER_TEMP) { throw 'Hosted test required' }
$prior = Join-Path $env:RUNNER_TEMP 'Hutao Update'
$origin = Join-Path $prior 'Snap.Hutao.Data'
$root = Join-Path $env:RUNNER_TEMP 'MD3 copy test'
if (!(Test-Path "$origin/marker.txt") -or !(Test-Path "$origin/Userdata.db") -or (Test-Path $root)) { throw 'Unexpected fixture' }
$before = @{}
foreach ($file in 'Userdata.db','settings.json') { $before[$file] = (Get-FileHash "$origin/$file").Hash }
$null = New-Item -ItemType Directory -Path $root
Set-Location -LiteralPath $root
$archive = "Snap.Hutao.Remastered-$Version-Portable-Update-win-x64.zip"
curl.exe -fsSL --retry 3 --max-time 180 -o $archive "https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/download/v$Version/$archive"
if ($LASTEXITCODE -or (Get-FileHash $archive).Hash -ne $ArchiveHash) { throw 'MD3 asset mismatch' }
7z.exe x -y $archive | Out-Null
if ($LASTEXITCODE -or (Get-Content portable-version.txt -Raw).Trim() -ne $Version) { throw 'Unexpected MD3 package' }
foreach ($folder in 'BundledImages','BundledMetadata') {
    Copy-Item -LiteralPath "$prior\App\$folder" -Destination "App\$folder" -Recurse
}
$profile = Join-Path $root 'Snap.Hutao.Data'
@'
from pathlib import Path
import os, sqlite3, json, uuid, shutil
tmp = Path(os.environ["RUNNER_TEMP"]).resolve()
origin = tmp / 'Hutao Update' / 'Snap.Hutao.Data'
target = tmp / 'MD3 copy test' / 'Snap.Hutao.Data'
sample = tmp / 'Anonymous copy source'
key = 'Snap::Hutao::Application::ProfileDataFolderPath'
assert origin.resolve() == origin and target.parent == Path.cwd().resolve()
prefs = json.loads((origin / 'settings.json').read_text(encoding='utf-8-sig'))
assert Path(prefs[key]).resolve() == origin
assert prefs['Snap::Hutao::Application::Elevation::AutoRestartAsAdmin'] is False
sample.mkdir()
with sqlite3.connect((origin / 'Userdata.db').as_uri()+'?mode=ro', uri=True) as src:
    assert src.execute('SELECT COUNT(*) FROM users').fetchone()[0] == 0
    with sqlite3.connect(sample / 'Userdata.db') as prior:
        src.backup(prior)
        archive = str(uuid.uuid4()).upper()
        prior.execute("INSERT INTO gacha_archives(InnerId,Uid,IsSelected) VALUES(?,?,0)",(archive,"100000000"))
        prior.execute("INSERT INTO gacha_items(InnerId,ArchiveId,GachaType,Id,ItemId,QueryType,Time) VALUES (?,?,301,424242,11301,301,?)",
                      (str(uuid.uuid4()).upper(),archive,"2026-12-31 23:59:00+08:00"))
        prior.execute("INSERT INTO settings(Key,Value) VALUES(?,?) ON CONFLICT(Key) DO UPDATE SET Value=excluded.Value",
                      ('Snap::Hutao::Globalization::PrimaryLanguage','zh-Hans'))
    prior.close()
src.close()
prefs[key] = str(sample)
(sample/'settings.json').write_text(json.dumps(prefs), encoding='utf-8')
shutil.copytree(sample, target)
copied = json.loads((target/'settings.json').read_text(encoding='utf-8'))
assert Path(copied.pop(key)) == sample
(target/'settings.json').write_text(json.dumps(copied), encoding='utf-8')
'@ | python -
if ($LASTEXITCODE) { throw 'Could not prepare the signed-out copy' }
$seed = Join-Path $env:RUNNER_TEMP 'Anonymous copy source'
$seedHash = (Get-FileHash "$seed/Userdata.db").Hash
$app = $null
try {
    $launcher = Start-Process "$root\Snap.Hutao.Portable.exe" -WorkingDirectory $root -ArgumentList '--skip-update-check' -PassThru
    if (!$launcher.WaitForExit(45000) -or $launcher.ExitCode) { throw 'MD3 launcher failed' }
    for ($i=0; $i -lt 55; $i++) {
        Start-Sleep -Seconds 1
        $app = Get-Process -Name 'Snap.Hutao.Remastered' -ErrorAction SilentlyContinue |
            Where-Object { $_.Path -eq "$root\App\Snap.Hutao.Remastered.exe" -and $_.MainWindowHandle -and $_.Responding } | Select-Object -First 1
        if ($app -and (Test-Path "$profile\Cache\Announcements\home.json")) { break }
    }
    if (!$app) { throw 'No responsive MD3 window' }
    Start-Sleep -Seconds 5
    powershell.exe -NonInteractive -NoProfile -File "$PSScriptRoot\Test-HomeNotice.ps1" -ApplicationId $app.Id -Profile $profile -Version $Version -Edition md3 -Dismiss
    if ($LASTEXITCODE) { throw 'No Home notice in copied profile' }
} finally {
    if ($app -and !$app.HasExited) {
        $null = $app.CloseMainWindow()
        if (!$app.WaitForExit(5000)) { $app.Kill(); $null = $app.WaitForExit(5000) }
    }
}
foreach ($file in 'Userdata.db','settings.json') {
    if ((Get-FileHash "$origin/$file").Hash -ne $before[$file]) { throw 'Original signed-out profile changed' }
}
if ((Get-FileHash "$seed/Userdata.db").Hash -ne $seedHash) { throw 'The source database was modified' }
@'
import json,sqlite3
from pathlib import Path
p = Path('Snap.Hutao.Data').resolve()
prefs=json.loads((p/'settings.json').read_text(encoding='utf-8-sig'))
assert Path(prefs['Snap::Hutao::Application::ProfileDataFolderPath']).resolve()==p
assert prefs['Snap::Hutao::Application::Elevation::AutoRestartAsAdmin'] is False
with sqlite3.connect((p/'Userdata.db').as_uri()+'?mode=ro',uri=True) as db:
    assert db.execute("PRAGMA quick_check").fetchone()[0] == 'ok'
    assert db.execute("SELECT COUNT(*) FROM users").fetchone()[0] == 0
    assert db.execute("SELECT ItemId FROM gacha_items WHERE Id=424242").fetchone()[0] == 11301
    assert db.execute("SELECT Value FROM settings WHERE Key=?",('Snap::Hutao::Globalization::PrimaryLanguage',)).fetchone()[0] == 'zh-Hans'
    assert db.execute("SELECT Value FROM settings WHERE Key=?",('Snap::Hutao::Game::Island::FrameRate',)).fetchone()[0] == '144'
'@ | python -
if ($LASTEXITCODE) { throw 'Copied profile integrity check failed' }
Write-Output '::notice::MD3 opened an independent copy after clearing only the copied data path. Synthetic wish, settings and language survived. Both source databases stayed unchanged. No accounts used.'
