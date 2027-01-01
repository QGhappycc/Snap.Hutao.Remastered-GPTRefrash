# Windows PowerShell 5.1. Exercise only a disposable copy of our own portable application.
param(
    [Parameter(Mandatory)][string]$InstallRoot,
    [ValidateSet('Default','Preview','Disabled','Live','Offline','Cached')][string]$Scenario = 'Default',
    [string]$Origin = 'fresh',
    [ValidateSet('cn_gf01','os_usa')][string]$Region = 'cn_gf01',
    [switch]$Explore,
    [ValidateSet("Light","Dark","Bing","Official")][string]$WallpaperTest
)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
trap { Write-Output "::error::Home $Origin $Scenario line $($_.InvocationInfo.ScriptLineNumber) $($_.Exception.Message -replace '[\r\n]+',' ')"; exit 1 }
if ($env:GITHUB_ACTIONS -ne 'true' -or $env:RUNNER_ENVIRONMENT -ne 'github-hosted' -or !$env:RUNNER_TEMP) { throw 'Requires a hosted test worker' }
$InstallRoot = (Resolve-Path -LiteralPath $InstallRoot).Path
if (!$InstallRoot.StartsWith("$env:RUNNER_TEMP\", [StringComparison]::OrdinalIgnoreCase)) { throw 'Outside disposable work area' }
$version = '2.0.201.270101'
if ((Get-Content "$InstallRoot\portable-version.txt" -Raw).Trim() -ne $version) { throw 'Unexpected portable version' }
$exe = "$InstallRoot\App\Snap.Hutao.Remastered.exe"
if ((Get-Item $exe).VersionInfo.ProductVersion -ne $version) { throw 'Unexpected executable version' }

. "$PSScriptRoot/HomeTestProfile.ps1"
$upgraded = $Origin -ne 'fresh'
if ($upgraded) {
    if ($Scenario -ne 'Default' -or $Origin -notmatch '^0\.(1\.3\.261225|2\.[4-9]\.261226|2\.1[01]\.261227|2\.12\.261228)$' -or
        (Split-Path $InstallRoot -Leaf) -ne $Origin -or !(Test-Path "$InstallRoot\Snap.Hutao.Data\marker.txt")) {
        throw 'Not an isolated archived installation'
    }
    # Exercise the upgraded directory and its preserved settings in place.
    $root = $InstallRoot
} else {
    $root = Join-Path $env:RUNNER_TEMP ('Home ' + [guid]::NewGuid())
}
$profile = "$root\Snap.Hutao.Data"
$cache = "$profile\Cache\Calendar"
New-Item -ItemType Directory -Path $cache -Force | Out-Null
$utf8 = [Text.UTF8Encoding]::new($false)
if ($upgraded) {
    $prior = Get-Content "$profile\settings.json" -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($prior.'Snap::Hutao::Application::Update::LastVersion' -ne $Origin -or
        !$prior.'Snap::Hutao::Web::Homa::ExcludedAnnouncementIds'.'9000001') { throw 'Prior settings missing' }
} else {
    $null = New-Item -ItemType Junction -Path "$root\App" -Target "$InstallRoot\App"
    Copy-Item "$InstallRoot\Snap.Hutao.Portable.exe","$InstallRoot\portable-version.txt" $root
    $state = New-HomeTestProfile $version $Scenario
    if ($WallpaperTest) {
        Add-Type -AssemblyName System.Drawing
        $folder = (New-Item -ItemType Directory -Path "$root\Wallpaper").FullName
        $image = [Drawing.Bitmap]::new(1600,900)
        $brush = [Drawing.Drawing2D.LinearGradientBrush]::new([Drawing.Rectangle]::new(0,0,1600,900),[Drawing.Color]::MidnightBlue,[Drawing.Color]::White,25.0)
        $graphics = [Drawing.Graphics]::FromImage($image)
        try {
            $graphics.FillRectangle($brush,0,0,1600,900)
            $graphics.FillEllipse([Drawing.Brushes]::Coral,1020,100,340,340)
            $image.Save("$folder\contrast.png",[Drawing.Imaging.ImageFormat]::Png)
        } finally { $graphics.Dispose(); $brush.Dispose(); $image.Dispose() }
    }
    if ((($Explore -or $WallpaperTest) -and $Scenario -eq 'Default') -or $Scenario -eq 'Live') {
        # Leave all dashboard tiles at their factory settings for the layout check.
        foreach ($key in @($state.Keys)) {
            if ($key -like 'Snap::Hutao::UI::Home::Card::*::Presented') { $state.Remove($key) }
        }
    }
    [IO.File]::WriteAllText("$profile\settings.json", ($state | ConvertTo-Json -Depth 6), $utf8)
    if ($WallpaperTest) {
        $locale = if ($WallpaperTest -in 'Bing','Official' -or $env:HUTAO_MD3_CAPTURE -eq 'Chinese') { 'cn_gf01' } else { 'os_usa' }
        python "$PSScriptRoot\Prepare-HomeLocale.py" $profile $locale
        if ($LASTEXITCODE) { throw 'Missing disposable database' }
        @"
import sqlite3, sys
source = {'Bing':'HutaoBing','Official':'HutaoOfficialLauncher'}.get(sys.argv[3], 'LocalFolder')
theme = 'Dark' if sys.argv[3] in ('Dark','Official') else 'Light'
with sqlite3.connect(sys.argv[1]) as db:
    assert db.execute('SELECT count(*) FROM users').fetchone()[0] == 0
    db.executemany('INSERT INTO settings (Key, Value) VALUES (?, ?) ON CONFLICT(Key) DO UPDATE SET Value=excluded.Value', [
        ('Snap::Hutao::UI::BackgroundImage::Type', source),
        ('Snap::Hutao::UI::BackgroundImage::Path', sys.argv[2]),
        ('Snap::Hutao::Globalization::Region::Announcement', 'cn_gf01'),
        ('Snap::Hutao::UI::ElementTheme', theme),
    ])
"@ | python - "$profile\Userdata.db" $folder $WallpaperTest
        if ($LASTEXITCODE) { throw 'Could not configure wallpaper in app database' }
    }
    if ($Scenario -eq 'Live') {
        python "$PSScriptRoot\Prepare-HomeLocale.py" $profile $Region
        if ($LASTEXITCODE) { throw 'Unable to prepare a signed-out regional profile' }
    }
}

if ($Scenario -notin 'Live','Offline') {
    $now = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
    $calendar = @{
        events = @(
            @{id=81; name='Event sample'; start_time=($now-300); end_time=($now+86400); rewards=@(@{id=201; name='Primogem'; rarity='5'; amount=20})},
            @{id=82; name='Preview sample'; start_time=0; end_time=0},
            @{id=83; name='Expired sample'; start_time=($now-86400); end_time=($now-5)}
        )
        challenges = @(@{id=0; name='Challenge sample'; start_time=($now-60); end_time=($now+7200)})
        banners = @(@{id=84; name='Wish sample'; version='7.3'; start_time=($now-60); end_time=($now+7200); characters=@(@{id=10000002; name='Ayaka'; rarity=5})})
        announcements = @(@{title='Forbidden notice'})
    } | ConvertTo-Json -Depth 9
    # Exercise a shuffled official response with three categories and an ignored login alert.
    $start = [DateTime]::UtcNow.AddDays(-1).ToString('yyyy-MM-dd HH:mm:ss')
    $end = [DateTime]::UtcNow.AddDays(2).ToString('yyyy-MM-dd HH:mm:ss')
    $rows = foreach ($pair in '26:Miliastra','2:Game','1:Event') {
        $key, $label = $pair.Split(':')
        @{ type_id=[int]$key; type_label=$label; list=@(@{ann_id=[int]$key; title="Official $label title"; subtitle="Official $label banner"; start_time=$start; end_time=$end; login_alert=1; banner='https://sdk-webstatic.mihoyo.com/upload/ann/2025/10/23/d030bb81196ef3fff410d9f9c4d6120d_5245917935282258365_transformed.jpg'}) }
    }
    $news = @{retcode=0; data=@{timezone=8; list=@($rows)}} | ConvertTo-Json -Depth 8
    $body = @{retcode=0; data=@{list=@(@{ann_id=1; content='<p>Event details</p>'},@{ann_id=2; content='<p>Game details</p>'},@{ann_id=26; content='<p>Miliastra details</p>'})}} | ConvertTo-Json -Depth 8
    [IO.File]::WriteAllText("$cache\news-List-cn_gf01-zh-cn.json", $news, $utf8)
    [IO.File]::WriteAllText("$cache\news-Content-cn_gf01-zh-cn.json", $body, $utf8)
    $today = [DateTime]::UtcNow.AddHours(8)
    $month = $today.ToString('yyyyMM')
    $awards = foreach ($i in 1..([DateTime]::DaysInMonth($today.Year, $today.Month))) {
        @{ name="Public reward $i"; cnt=$i; icon='https://webstatic.mihoyo.com/upload/event/2020/09/29/01ba12730bd86c8858c1e2d86c7d150d_1448304511922419521.png' }
    }
    $preview = @{retcode=0; data=@{month=$today.Month; awards=@($awards)}} | ConvertTo-Json -Depth 6
    [IO.File]::WriteAllText("$cache\rewards-cn-zh-cn-$month.json",$preview,$utf8)
    $items = @{}
    foreach ($n in -1,0,1) {
        $id = 10999010 + $n
        $day = [DateTime]::UtcNow.AddDays($n)
        $items[[string]$id] = @{id=$id; name='Birthday sample'; birthday=@($day.Month,$day.Day); rank=4; release=1601251200}
    }
    $roster = @{data=@{items=$items}} | ConvertTo-Json -Depth 7
    foreach ($lang in 'en-us','zh-cn','zh-tw') {
        [IO.File]::WriteAllText("$cache\schedule-$lang.json",$calendar,$utf8)
    }
    foreach ($lang in 'en','chs','cht') {
        [IO.File]::WriteAllText("$cache\birthdays-$lang.json",$roster,$utf8)
    }
}

if ($Scenario -eq 'Cached') {
    if ($Explore) {
        python "$PSScriptRoot\Prepare-Statistics.py" $profile
        if ($LASTEXITCODE) { throw 'Unable to prepare statistics fixtures' }
        # Localized names are deliberately synthetic. Only a successful reference
        # match to the real bundled set 15007 can display its localized name.
        $wiki = Join-Path $profile 'Cache\Wiki'
        New-Item -ItemType Directory -Path $wiki -Force | Out-Null
        function New-WikiFixture([string]$Path, $Value) {
            [IO.File]::WriteAllText("$wiki\$Path.json", ($Value | ConvertTo-Json -Depth 12 -Compress), $utf8)
        }
        $heroes = @{}
        foreach ($id in 10000001..10000160) {
            $alias = "Hero$id"
            $heroes[[string]$id] = @{ id=$id; name=$alias }
            $page = @{ns=0; title="$alias/攻略"; revisions=@(@{'*'='|圣遗物1={{图标|圣遗物|测试套装|||4件套}}'})}
            New-WikiFixture "avatar-$id" @{query=@{pages=@{'1'=$page}}}
        }
        New-WikiFixture 'names-avatar' @{data=@{items=$heroes}}
        New-WikiFixture 'names-reliquary' @{data=@{items=@{'15007'=@{id=15007; name='测试套装'}}}}
        New-WikiFixture 'names-weapon' @{data=@{items=@{'11401'=@{id=11401; name='测试单手剑'}}}}
        New-WikiFixture 'teams' @{query=@{results=@{'1'=@{fulltext='Hero10000003/攻略# test'; printouts=@{'主C角色'=@('Hero10000003'); '辅助角色'=@('Hero10000002')}}}}}
    }
    # Force a refresh while retaining valid cached feeds.
    Get-ChildItem $cache -Filter 'news-*.json' | ForEach-Object { $_.LastWriteTimeUtc = [DateTime]::UtcNow.AddHours(-2) }
    Get-ChildItem $cache -Filter 'rewards-*.json' | ForEach-Object { $_.LastWriteTimeUtc = [DateTime]::UtcNow.AddHours(-13) }
    Get-ChildItem $cache -Filter 'schedule-*.json' | ForEach-Object { $_.LastWriteTimeUtc = [DateTime]::UtcNow.AddHours(-2) }
    Get-ChildItem $cache -Filter 'birthdays-*.json' | ForEach-Object { $_.LastWriteTimeUtc = [DateTime]::UtcNow.AddDays(-2) }
}

$proc = $null
$block = $null
$ready = $false
$eventsVisible = $false
$birthdayVisible = $false
$homeVisible = $false
$previewVisible = $false
$observedNames = @()
$newsRetry = $false
$rewardRetry = $false
$lastScreen = ''
try {
    if ($Scenario -in 'Offline','Cached') {
        $ruleName = 'Hutao-Calendar-Test-' + [guid]::NewGuid()
        $block = New-NetFirewallRule -Name $ruleName -DisplayName $ruleName -Direction Outbound -Program $exe -Profile Any -Action Block
    }
    $launcher = Start-Process "$root\Snap.Hutao.Portable.exe" -WorkingDirectory $root -ArgumentList '--skip-update-check' -PassThru
    if (!$launcher.WaitForExit(45000) -or $launcher.ExitCode) { throw 'Launcher failed' }
    $windowReady = $false
    $started = [Diagnostics.Stopwatch]::StartNew()
    for ($i = 0; $started.Elapsed.TotalSeconds -lt 65; $i++) {
        Start-Sleep 1
        if (!$proc) {
            $proc = Get-Process -Name 'Snap.Hutao.Remastered' -ErrorAction SilentlyContinue |
                Where-Object { $_.Path -eq $exe -or $_.Path -eq "$root\App\Snap.Hutao.Remastered.exe" } | Select-Object -First 1
            if (!$proc) { continue }
        }
        if ($proc.HasExited) { throw "Application exited before Home became available. Exit $($proc.ExitCode). $lastScreen" }
        $proc.Refresh()
        $dbReady = Test-Path "$profile\Userdata.db"
        if (!$proc.MainWindowHandle -or !$proc.Responding -or !$dbReady) {
            $lastScreen = "PID=$($proc.Id) handle=$($proc.MainWindowHandle) responsive=$($proc.Responding) db=$dbReady"
            continue
        }
        if (!$windowReady) {
            # Let WinUI attach its XAML provider before the first desktop query.
            Start-Sleep 5
            $windowReady = $true
        }
        $snapshot = powershell.exe -NonInteractive -NoProfile -File "$PSScriptRoot\Read-HomeWindow.ps1" -ApplicationId $proc.Id -Version $version
        if ($LASTEXITCODE -or !$snapshot) { throw 'Could not read the test window' }
        $view = [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($snapshot)) | ConvertFrom-Json
        $names = @($view.Names)
        $ids = @($view.Ids)
        $joined = $names -join '|'
        if (($ids -contains 'HutaoAnnouncementControl') -or ($ids -contains 'HomeSignInClaim') -or ($ids -contains 'HomeSignInResign') -or ($ids -contains 'HomeRedeemCodes') -or $joined -match 'homa\.hutaorp\.org|ERR_SECURE_CONNECTION_ERROR|Forbidden notice|Expired sample|01/01 08:00 .*1970') {
            throw 'Unexpected tool notice, claim control, code button or expired activity is visible'
        }
        $observedNames = @($names | Where-Object { $_ -match 'sample|Home|Calendar|material|birthday' } | Select-Object -First 14)
        $markers = @($ids | Where-Object { $_ -match '^(Home|Calendar|Guide|Birthday|Exception)' } | Sort-Object -Unique | Select-Object -First 15)
        $faults = @([regex]::Matches($joined,'[A-Za-z.]+Exception\b|0x[0-9A-Fa-f]{8}') | ForEach-Object { $_.Value } | Select-Object -Unique -First 6)
        $lastScreen = "UIA=$($ids.Count) windows=$($view.Classes -join ',') ids=$($markers -join ',') faults=$($faults -join ',')"
        if ($faults.Count) { throw "Application error on Home. $lastScreen" }
        $eventsVisible = $joined -match 'Event sample' -and $joined -match 'Challenge sample' -and $joined -match 'Wish sample'
        $previewVisible = $joined -match 'Preview sample'
        $birthdayVisible = $joined -match 'Birthday sample'
        # Passive XAML panels need not have UIA peers. Verify all seven selectable
        # calendar days and the rendered birthday row, including its empty state.
        $days = @($names | Where-Object { $_ -eq 'Snap.Hutao.Remastered.ViewModel.Calendar.CalendarDay' }).Count
        $emptyDay = ($names -contains 'That day is not the birthday of any character') -or
            ($names -contains '当天没有角色过生日') -or ($names -contains '當天沒有角色過生日')
        $homeVisible = $days -eq 7 -and ($emptyDay -or ($ids -contains 'HomeBirthdayName'))
        $welcome = ($ids -contains 'HomeGreeting') -or ($joined -match 'Welcome to Teyvat|欢迎来到提瓦特大陆|歡迎來到提瓦特大陸')
        $guest = ($ids -contains 'HomeSignInGuest') -or ($ids -contains 'HomeSignInSummary') -or ($joined -match 'Reward preview|本月奖励预览|本月獎勵預覽')
        $tabs = (($ids -contains 'HomeEventsTab') -and ($ids -contains 'HomeGameNewsTab') -and ($ids -contains 'HomeMiliastraTab')) -or
            (($names -contains 'Event') -and ($names -contains 'Game') -and ($names -contains 'Miliastra')) -or
            (($names -contains '活动公告') -and ($names -contains '游戏公告') -and ($names -contains '千星奇域'))
        $banner = $joined -match 'Official Event (title|banner)'
        if ($Scenario -eq 'Offline') {
            $guest = ($ids -contains 'HomeSignInStatus') -and ($ids -contains 'HomeSignInRetry')
            $tabs = $ids -contains 'HomeNewsRetry'
        }
        $lastScreen += " calendarDays=$days emptyDay=$emptyDay welcome=$welcome guest=$guest tabs=$tabs eventBanner=$banner"
        $homeVisible = $homeVisible -and $welcome -and $guest -and $tabs -and ($banner -or $Scenario -in 'Live','Offline')
        if ($Scenario -eq 'Live') {
            if (!$newsRetry -and $ids -contains 'HomeNewsRetry') {
                powershell.exe -NonInteractive -NoProfile -File "$PSScriptRoot\Test-ReadingUI.ps1" -ApplicationId $proc.Id -Version $version -Scenario RetryNews
                if ($LASTEXITCODE) { throw 'Unable to retry public news' }
                $newsRetry = $true
            }
            if (!$rewardRetry -and $ids -contains 'HomeSignInRetry') {
                powershell.exe -NonInteractive -NoProfile -File "$PSScriptRoot\Test-ReadingUI.ps1" -ApplicationId $proc.Id -Version $version -Scenario RetryRewards
                if ($LASTEXITCODE) { throw 'Unable to retry the public reward calendar' }
                $rewardRetry = $true
            }
            $language,$roster,$site = if ($Region -eq 'os_usa') { 'en-us','en','os' } else { 'zh-cn','chs','cn' }
            $scheduleFile = Get-Item "$cache\schedule-$language.json" -ErrorAction SilentlyContinue
            $birthdayFile = Get-Item "$cache\birthdays-$roster.json" -ErrorAction SilentlyContinue
            $newsFile = Get-Item "$cache\news-List-$Region-$language.json" -ErrorAction SilentlyContinue
            $bodyFile = Get-Item "$cache\news-Content-$Region-$language.json" -ErrorAction SilentlyContinue
            $rewardFile = Get-ChildItem "$cache\rewards-$site-$language-*.json" | Select-Object -First 1
            if ($scheduleFile -and $birthdayFile -and $newsFile -and $rewardFile -and $bodyFile) {
                $actual = Get-Content $newsFile.FullName -Raw -Encoding UTF8 | ConvertFrom-Json
                $eventRows = @($actual.data.list | Where-Object { $_.type_id -eq 1 } | ForEach-Object { $_.list })
                $content = Get-Content $bodyFile.FullName -Raw -Encoding UTF8 | ConvertFrom-Json
                $matched = @($eventRows | Where-Object {
                    $_.ann_id -in $content.data.list.ann_id -and $_.banner -match '^https://' -and
                        (($_.subtitle -and $joined.Contains($_.subtitle)) -or ($_.title -and $joined.Contains($_.title)))
                })
                $month = Get-Content $rewardFile.FullName -Raw -Encoding UTF8 | ConvertFrom-Json
                $homeVisible = $homeVisible -and $matched.Count -gt 0 -and $month.data.awards.Count -ge 28
                $lastScreen += " region=$Region events=$($matched.Count) rewards=$($month.data.awards.Count)"
                $response = Get-Content $scheduleFile.FullName -Raw -Encoding UTF8 | ConvertFrom-Json
                $records = Get-Content $birthdayFile.FullName -Raw -Encoding UTF8 | ConvertFrom-Json
                $visible = @(@($response.events) + @($response.banners) + @($response.challenges) | Where-Object { $_.name -and $joined.Contains($_.name) })
                if ($visible.Count -gt 0 -and @($records.data.items.PSObject.Properties).Count -gt 0 -and $homeVisible) {
                    Write-Output "::notice::Windows signed-out Home $Region matched $($visible.Count) calendar entries and $($matched.Count) official event cards and details with $($month.data.awards.Count) public check-in days"
                    $ready = $true
                }
            }
        } elseif ($Scenario -eq 'Offline') {
            if ($started.Elapsed.TotalSeconds -ge 15 -and $homeVisible -and !(Get-ChildItem $cache -Filter '*.json')) { $ready = $true }
        } elseif ($Scenario -eq 'Disabled') {
            if ($eventsVisible -or $previewVisible) { throw 'Disabled activity calendar still displayed' }
            if ($homeVisible -and $birthdayVisible -and $started.Elapsed.TotalSeconds -ge 9) { $ready = $true }
        } elseif ($homeVisible -and $eventsVisible -and $birthdayVisible -and ($previewVisible -eq ($Scenario -eq 'Preview'))) {
            $ready = $true
        }
        if ($ready -and $proc.Responding -and !$proc.HasExited) { break }
    }
    if (!$ready -or !$proc -or $proc.HasExited -or !$proc.Responding) {
        $files = @(Get-ChildItem "$cache" -Filter '*.json' | ForEach-Object { $_.Name })
        Write-Output "::notice::Home $Scenario cache $($files -join ',')"
        throw "Home check failed. Activity=$eventsVisible birthday=$birthdayVisible preview=$previewVisible dashboard=$homeVisible. $lastScreen. Observed $($observedNames -join ' / ')"
    }
    if ($Scenario -eq 'Cached') {
        $recent = @(Get-ChildItem $cache -Filter '*.json' | Where-Object { $_.LastWriteTimeUtc -gt [DateTime]::UtcNow.AddMinutes(-30) })
        if ($recent.Count) { throw 'Expected to use the cache without a successful network refresh' }
        Write-Output '::notice::Offline Home retained an older event schedule and public birthday corrections'
    }
    if ($Scenario -in 'Default','Live' -and $Region -eq 'cn_gf01') {
        if ($WallpaperTest -in 'Bing','Official') {
            $feedName = if ($WallpaperTest -eq 'Bing') { 'bing' } else { 'launcher' }
            $sourceFile = "$profile\Cache\Wallpapers\$feedName.json"
            for ($tick=0; $tick -lt 15 -and !(Test-Path $sourceFile); $tick++) { Start-Sleep 1 }
            if (Test-Path $sourceFile) { Write-Output "::notice::Application retrieved live $feedName metadata" }
            else { Write-Output "::warning::No cached $feedName data on this worker. Inspect fallback and preview." }
            # A successful metadata lookup alone does not prove Windows can display the wallpaper.
            $decoded = $false
            $images = "$profile\Cache\ImageCache"
            for ($wait=0; $wait -lt 30 -and !$decoded; $wait++) {
                if (Test-Path $images) {
                    foreach ($file in (Get-ChildItem $images -File | Where-Object { $_.Length -gt 50000 -and $_.Extension -ne '.tmp' })) {
                        try { $bitmap = [Drawing.Image]::FromFile($file.FullName) } catch { continue }
                        try {
                            if ($bitmap.Width -ge 1000 -and $bitmap.Height -ge 500) {
                                Write-Output "::notice::Decoded $feedName wallpaper on Windows at $($bitmap.Width) x $($bitmap.Height)"
                                $decoded = $true
                                break
                            }
                        } finally { $bitmap.Dispose() }
                    }
                }
                if (!$decoded) { Start-Sleep 1 }
            }
            if (!$decoded) {
                Write-Output "::warning::Inspect $feedName wallpaper preview for network or codec issues"
                foreach ($log in (Get-ChildItem $profile -Recurse -Filter '*.log' | Select-Object -Last 2)) {
                    Select-String -LiteralPath $log.FullName -Pattern 'Failed to decode the background|Failed to download the background|Failed to present background' |
                        Select-Object -Last 3 | ForEach-Object { Write-Host ($_.Line.Substring(0,[Math]::Min(280,$_.Line.Length))) }
                }
            }
            Start-Sleep 3
        }
        # Some hosted sessions do not expose DirectComposition pixels via PrintWindow.
        # The UI Automation and feed checks above are required on every worker.
        try { & "$PSScriptRoot\Save-HomePreview.ps1" -ApplicationId $proc.Id -Version $version -WallpaperTest $WallpaperTest }
        catch { Write-Output "::notice::No separate Home image. $($_.Exception.Message)" }
        if ($proc.HasExited -or !$proc.Responding) { throw 'Home became unavailable after layout' }
    }
    if ($Scenario -eq 'Default' -and !$upgraded) {
        powershell.exe -NonInteractive -NoProfile -File "$PSScriptRoot\Test-HomeNotice.ps1" -ApplicationId $proc.Id -Profile $profile -Version $version -Edition md3 -Dismiss
        if ($LASTEXITCODE) { throw 'In-app Home notice test failed' }
    }
    if ($Explore -or $Scenario -eq 'Live') {
        if ($upgraded -or $Scenario -notin 'Default','Offline','Cached','Live') { throw 'Unexpected exploration scenario' }
        powershell.exe -NonInteractive -NoProfile -File "$PSScriptRoot\Test-ReadingUI.ps1" -ApplicationId $proc.Id -Version $version -Scenario $Scenario -Region $Region
        if ($LASTEXITCODE) {
            $proc.Refresh()
            if (!$proc.HasExited) {
                try { & "$PSScriptRoot\Save-HomePreview.ps1" -ApplicationId $proc.Id -Version $version -Diagnostic }
                catch { Write-Host $_.Exception.Message }
            }
            foreach ($log in (Get-ChildItem $profile -Recurse -Filter '*.log' | Select-Object -Last 3)) {
                Select-String -LiteralPath $log.FullName -Pattern 'Exception|HRESULT|at Snap.Hutao.Remastered.UI.Xaml' |
                    Select-Object -Last 12 | ForEach-Object { Write-Host ($_.Line.Substring(0,[Math]::Min(260,$_.Line.Length))) }
            }
            throw "In-app reading check failed for $Scenario"
        }
    }
    if ($upgraded) {
        $saved = Get-Content "$profile\settings.json" -Raw -Encoding UTF8 | ConvertFrom-Json
        if ($saved.'Snap::Hutao::Application::Update::LastVersion' -ne $version -or
            $saved.'Snap::Hutao::Application::Elevation::AutoRestartAsAdmin' -ne $false) {
            throw 'Upgraded Home did not use the existing profile or lost administrator preference'
        }
    }
    Write-Output "::notice::Home $Origin $Scenario verified on $version with a welcome and no legacy tool notices. $lastScreen"
} finally {
    if ($proc -and !$proc.HasExited) {
        $null = $proc.CloseMainWindow()
        if (!$proc.WaitForExit(5000)) { $proc.Kill(); $null = $proc.WaitForExit(5000) }
    }
    if ($block) { Remove-NetFirewallRule -Name $block.Name }
    if ($Scenario -eq 'Preview' -and $ready -and !$upgraded) {
        python "$PSScriptRoot\Prepare-HomeLocale.py" $profile seed
        if ($LASTEXITCODE) { throw 'Unable to save the empty Home database' }
    }
    if (!$upgraded -and (Test-Path "$root\App")) { [IO.Directory]::Delete("$root\App") }
}
