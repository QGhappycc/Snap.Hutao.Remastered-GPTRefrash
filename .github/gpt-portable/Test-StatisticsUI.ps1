# Dot-sourced by Test-ReadingUI.ps1 after verifying the disposable app process.
if ($Scenario -notin 'Cached','Offline','Live') { throw 'Unexpected statistics scenario' }
$now = [DateTime]::UtcNow.AddHours(4)
$months = (($now.Year - 2024) * 12) + $now.Month - 7
$seasons = @{ Abyss = 97 + $months - [int]($now.Day -lt 16); Theater = 3 + $months }
$missing = 'Data unavailable|暂时无法获取数据|暫時無法取得資料'
$emptyReport = 'No public samples|暂无公开样本|暫無公開樣本'
$hasSamples = 'Sample size |样本 [0-9]|樣本 [0-9]'
$minor = 'Small sample|样本较少|樣本較少'
$stored = 'Cached|缓存|快取'
$periodTabs = @('Public statistics','公开统计','公開統計')

function Confirm-Statistics([string]$Page, [int]$Period, [bool]$Previous = $false) {
    $summary = ''
    $ready = $false
    for ($i = 0; $i -lt 38; $i++) {
        Start-Sleep -Milliseconds 550
        $rows = @(Get-ApplicationPeers)
        $summary = ($rows | Where-Object { $_.Id -eq ($Page + 'StatisticsSummary') -and $_.Name -match '^Hutao Extended' } | Select-Object -First 1).Name
        if (!$summary -or ($Period -and $summary -notmatch "#$Period\b")) { continue }
        $refresh = $rows | Where-Object { $_.Id -eq ($Page + 'RefreshStatistics') } | Select-Object -First 1
        if (!$refresh -or !$refresh.Peer.Current.IsEnabled) { continue }
        if ($Page -ne 'Wish' -and $rows.Id -notcontains ($Page + 'SwitchPeriod')) { continue }
        if ($Scenario -eq 'Offline' -or $Page -eq 'Wish') {
            if ($summary -notmatch $missing -or $summary -match $stored) { throw "$Page should have an unavailable label without a report" }
        } elseif ($Scenario -eq 'Cached') {
            if ($summary -notmatch $stored) { throw "$Page should show a labeled cached report" }
            if ($Previous) {
                if ($summary -notmatch $emptyReport) { throw "$Page should have no previous samples" }
            } else {
                $count = if ($Page -eq 'Abyss') { 8 } else { 4 }
                if ($summary -notmatch $minor -or $summary -notmatch "(Sample size |样本 |樣本 )$count\b") { throw "Missing $Page sample size or warning" }
                if ($Page -eq 'Abyss' -and $summary -notmatch '(Floors with records |有记录的楼层 |有紀錄的樓層 )11\b') { throw 'Missing floor 11' }
            }
        } elseif ($summary -notmatch "$missing|$emptyReport|$hasSamples") {
            throw "Unknown $Page public report state"
        }
        if ($summary -match "$missing|$emptyReport" -and $rows.Id -contains ($Page + 'Overview')) { continue }
        $ready = $true
        break
    }
    if (!$ready) {
        $seen = @($rows.Id | Where-Object { $_ -match '^(HomeGreeting|Abyss|Theater|LegacyCloud|Wish|WikiAvatar|WikiWeapon|Exception)' } | Sort-Object -Unique)
        throw "No $Page summary for #$Period. Visible controls $($seen -join ',')"
    }
    # Only a localizable, numeric status is recorded. No account or archive data.
    Write-Output "::notice::Signed-out $Scenario $Page $summary"
}

foreach ($page in 'Abyss','Theater') {
    $phase = "Open $page public statistics"
    $nav = if ($page -eq 'Abyss') { @('Spiral Abyss','深境螺旋') } else { @('Imaginarium Theater','幻想真境剧诗','幻想真境劇詩') }
    Select-ReadingControl $nav '' $false
    $period = $seasons[$page]
    Confirm-Statistics $page $period
    if ($Scenario -eq 'Cached') {
        $phase = "$page sample rates"
        Confirm-ReadingState ($page + 'Overview') '50[.,]000\s*[%％]'
        if ($page -eq 'Abyss') {
            $phase = 'Appearance rate'
            Select-ReadingControl @('Character Appearance','角色出场','角色出場') 'AbyssAppearance' $true
            Confirm-ReadingState 'AbyssOverview' '25[.,]000\s*[%％]'
            $phase = 'Team counts'
            Select-ReadingControl @('Teams','队伍出场','隊伍出場') 'AbyssTeams' $true
            Confirm-ReadingState 'AbyssOverview' 'Played 3 Times|上场 3 次|上場 3 次'
            $phase = 'Ownership rate'
            Select-ReadingControl @('Character Constellation','角色持有') 'AbyssOwnership' $true
            Confirm-ReadingState 'AbyssOverview' '75[.,]000\s*[%％]'
            $phase = 'Usage rate'
            Select-ReadingControl @('Character Usage','角色使用') 'AbyssUsage' $true
            Confirm-ReadingState 'AbyssOverview' '50[.,]000\s*[%％]'
            Write-Output '::notice::Abyss UI distinguished usage, appearance, team counts and ownership from a controlled offline sample'
        }
    }
    if ($Scenario -eq 'Live' -and $page -eq 'Abyss' -and $Region -eq 'cn_gf01') {
        $ui = @(Get-ApplicationPeers)
        if ($ui.Id -contains 'AbyssOverview') {
            try { & "$PSScriptRoot\Save-HomePreview.ps1" -ApplicationId $ApplicationId -Version $Version -Abyss }
            catch { Write-Output '::notice::No separate signed-out public Abyss preview on this worker' }
        }
    }
    $phase = "$page previous period"
    Invoke-ReadingButton ($page + 'SwitchPeriod')
    Confirm-Statistics $page ($period - 1) $true
    $phase = "$page current period"
    Invoke-ReadingButton ($page + 'SwitchPeriod')
    Confirm-Statistics $page $period
    if ($Scenario -ne 'Live') {
        $phase = "$page manual refresh"
        Invoke-ReadingButton ($page + 'RefreshStatistics')
        Start-Sleep -Milliseconds 800
        Confirm-Statistics $page $period
    }
}
if ($Scenario -eq 'Cached') {
    $phase = 'Open public wishes with a local empty archive'
    Select-ReadingControl @('Wish History','祈愿记录','祈願紀錄') '' $false
    Select-ReadingControl $periodTabs 'WishStatisticsTab' $true
    Confirm-Statistics 'Wish' 0
    Invoke-ReadingButton 'WishRefreshStatistics'
    Confirm-Statistics 'Wish' 0
}
$phase = 'Legacy cloud notice without a sign-in form'
Select-ReadingControl @('Hutao Passport','胡桃通行证','胡桃通行證') '' $false
Confirm-ReadingState 'LegacyCloudStatus' 'UIGF'
$phase = 'Feedback links'
Select-ReadingControl @('Feedback Center','反馈中心','回饋中心') '' $false
Confirm-ReadingState '' 'GitHub Discussions'
Write-Output "::notice::Legacy cloud status and repository feedback verified for $Scenario"
