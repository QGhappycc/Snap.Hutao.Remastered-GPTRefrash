# Windows PowerShell 5.1. Exercise only a disposable copy of our own portable application.
param(
    [Parameter(Mandatory)][string]$InstallRoot,
    [ValidateSet('Default','Preview','Disabled','Live','Offline','Cached')][string]$Scenario = 'Default',
    [string]$Origin = 'fresh'
)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
trap { Write-Output "::error::Home $Origin $Scenario line $($_.InvocationInfo.ScriptLineNumber) $($_.Exception.Message -replace '[\r\n]+',' ')"; exit 1 }
if ($env:GITHUB_ACTIONS -ne 'true' -or $env:RUNNER_ENVIRONMENT -ne 'github-hosted' -or !$env:RUNNER_TEMP) { throw 'Requires a hosted test worker' }
$InstallRoot = (Resolve-Path -LiteralPath $InstallRoot).Path
if (!$InstallRoot.StartsWith("$env:RUNNER_TEMP\", [StringComparison]::OrdinalIgnoreCase)) { throw 'Outside disposable work area' }
$version = '0.2.10.261227'
if ((Get-Content "$InstallRoot\portable-version.txt" -Raw).Trim() -ne $version) { throw 'Unexpected portable version' }
$exe = "$InstallRoot\App\Snap.Hutao.Remastered.exe"
if ((Get-Item $exe).VersionInfo.ProductVersion -ne $version) { throw 'Unexpected executable version' }

. "$PSScriptRoot/HomeTestProfile.ps1"
$upgraded = $Origin -ne 'fresh'
if ($upgraded) {
    if ($Scenario -ne 'Default' -or $Origin -notmatch '^0\.(1\.3\.261225|2\.[4-9]\.261226)$' -or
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
    [IO.File]::WriteAllText("$profile\settings.json", ($state | ConvertTo-Json -Depth 6), $utf8)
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
    # Force a refresh attempt while retaining a usable fallback for both services.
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
        if (($ids -contains 'HutaoAnnouncementControl') -or ($ids -contains 'GameAnnouncementPivot') -or ($ids -contains 'HomeRedeemCodes') -or $joined -match 'Forbidden notice|Expired sample|01/01 08:00 .*1970') {
            throw 'Obsolete announcement, empty code button or expired activity is visible'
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
        $lastScreen += " calendarDays=$days emptyDay=$emptyDay"
        if ($Scenario -eq 'Live') {
            $scheduleFile = Get-ChildItem -Path "$cache\schedule-*.json" | Select-Object -First 1
            $birthdayFile = Get-ChildItem -Path "$cache\birthdays-*.json" | Select-Object -First 1
            if ($scheduleFile -and $birthdayFile) {
                $response = Get-Content $scheduleFile.FullName -Raw -Encoding UTF8 | ConvertFrom-Json
                $records = Get-Content $birthdayFile.FullName -Raw -Encoding UTF8 | ConvertFrom-Json
                $visible = @(@($response.events) + @($response.banners) + @($response.challenges) | Where-Object { $_.name -and $joined.Contains($_.name) })
                if ($visible.Count -gt 0 -and @($records.data.items.PSObject.Properties).Count -gt 0 -and $homeVisible) {
                    Write-Output "::notice::Windows fetched both public feeds without a user and displayed $($visible.Count) matching names"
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
    if ($upgraded) {
        $saved = Get-Content "$profile\settings.json" -Raw -Encoding UTF8 | ConvertFrom-Json
        if ($saved.'Snap::Hutao::Application::Update::LastVersion' -ne $version -or
            $saved.'Snap::Hutao::Application::Elevation::AutoRestartAsAdmin' -ne $false) {
            throw 'Upgraded Home did not use the existing profile or lost administrator preference'
        }
    }
    Write-Output "::notice::Home $Origin $Scenario verified on $version with no announcement controls. $lastScreen"
} finally {
    if ($proc -and !$proc.HasExited) {
        $null = $proc.CloseMainWindow()
        if (!$proc.WaitForExit(5000)) { $proc.Kill(); $null = $proc.WaitForExit(5000) }
    }
    if ($block) { Remove-NetFirewallRule -Name $block.Name }
    if (!$upgraded -and (Test-Path "$root\App")) { [IO.Directory]::Delete("$root\App") }
}
