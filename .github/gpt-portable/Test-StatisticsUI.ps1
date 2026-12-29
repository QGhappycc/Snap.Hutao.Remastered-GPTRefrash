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
$kirara = '^(Kirara Cloud|绮良良云|綺良良雲)'
$periodTabs = @('Public statistics','公开统计','公開統計')

function Confirm-Community([int]$Period, [int]$Total) {
    $ready = $false
    $label = ''
    for ($i = 0; $i -lt 40; $i++) {
        Start-Sleep -Milliseconds 550
        $rows = @(Get-ApplicationPeers)
        $label = ($rows | Where-Object { $_.Id -eq 'CommunityStatisticsSummary' -and $_.Name -match "#$Period\b" } | Select-Object -First 1).Name
        if (!$label -or $label -notmatch 'YShelper|提瓦特小助手') { continue }
        $action = $rows | Where-Object { $_.Id -eq 'CommunitySwitchPeriod' } | Select-Object -First 1
        if (!$action -or !$action.Peer.Current.IsEnabled) { continue }
        if ($Scenario -eq 'Offline' -and $label -notmatch $missing) { throw 'Uncached community page did not report offline status' }
        if ($Scenario -eq 'Cached') {
            if ($label -notmatch '(Cached|缓存|快取)' -or $label -notmatch "(Sample size |样本 |樣本 )$Total\b") { throw 'Incorrect community sample size or cache status' }
            if (($Total -lt 30) -ne ($label -match $minor)) { throw 'Incorrect community small-sample indicator' }
        }
        if ($label -match $hasSamples -and $rows.Id -notcontains 'CommunityCharacters') { continue }
        if ($label -match "$missing|$emptyReport" -and $rows.Id -contains 'CommunityCharacters') { continue }
        $ready = $true
        break
    }
    if (!$ready) {
        $seen = @($rows.Id | Where-Object { $_ -match '^(Community|Abyss|Exception)' } | Sort-Object -Unique)
        throw "No community summary for #$Period. Visible controls $($seen -join ',')"
    }
    Write-Output "::notice::Signed-out $Scenario community $label"
}

function Test-CommunityFilters {
    Confirm-ReadingState 'CommunityCharacters' '37[.,]5\s*[%％]'
    Confirm-ReadingState 'CommunityCharacters' '75[.,]0\s*[%％]'
    Confirm-ReadingState 'CommunityCharacters' '50[.,]0\s*[%％]'
    foreach ($order in 'Usage','Ownership','Appearance') {
        Invoke-ReadingButton "CommunityOrder$order"
        Start-Sleep -Milliseconds 650
        $rows = @(Get-ApplicationPeers)
        $names = @($rows.Name | Where-Object { $_ -in 'Alpha','Beta','甲','乙' })
        $top = if ($order -eq 'Usage') { @('Beta','乙') } else { @('Alpha','甲') }
        if ($names.Count -lt 2 -or $names[0] -notin $top) { throw "Community $order did not reorder the sample" }
    }
    $box = ($rows | Where-Object { $_.Id -eq 'CommunityCharacterFilter' } | Select-Object -First 1).Peer
    $pattern = $null
    if (!$box -or !$box.TryGetCurrentPattern([ValuePattern]::Pattern, [ref]$pattern)) { throw 'Character filter is not accessible' }
    $pattern.SetValue('alpha')
    Start-Sleep -Milliseconds 900
    $rows = @(Get-ApplicationPeers)
    if (!($rows.Name -cmatch '^(Alpha|甲)$') -or ($rows.Name -cmatch '^(Beta|乙)$')) { throw 'Community character filter did not limit the data' }
    Select-ReadingControl @('Teams','队伍出场','隊伍出場') 'CommunityTeamsTab' $true
    Confirm-ReadingState 'CommunityTeams' '(Alpha|甲) · (Beta|乙)'
    Confirm-ReadingState 'CommunityTeams' '25[.,]0\s*[%％]'
    $pattern.SetValue('')
    Select-ReadingControl @('Characters','角色') 'CommunityCharactersTab' $true
    Confirm-ReadingState 'CommunityCharacters' '^(Beta|乙)$'
    Write-Output '::notice::Rank order, character filter and team appearances verified with a separate YShelper-shaped fixture'
}

function Confirm-Statistics([string]$Page, [int]$Period, [bool]$Previous = $false) {
    $summary = ''
    $ready = $false
    for ($i = 0; $i -lt 38; $i++) {
        Start-Sleep -Milliseconds 550
        $rows = @(Get-ApplicationPeers)
        $summary = ($rows | Where-Object { $_.Id -eq ($Page + 'StatisticsSummary') -and $_.Name -match "$kirara|^Hutao Extended" } | Select-Object -First 1).Name
        if (!$summary -or ($Period -and $summary -notmatch "#$Period\b")) { continue }
        $refresh = $rows | Where-Object { $_.Id -eq ($Page + 'RefreshStatistics') } | Select-Object -First 1
        if (!$refresh -or !$refresh.Peer.Current.IsEnabled) { continue }
        if ($rows.Id -notcontains ($Page + 'SwitchPeriod')) { continue }
        if ($Scenario -eq 'Offline' -or ($Page -eq 'Wish' -and $Scenario -eq 'Cached')) {
            if ($summary -notmatch $missing -or $summary -match $stored) { throw "$Page should have an unavailable label without a report" }
        } elseif ($Scenario -eq 'Cached') {
            if ($Previous -and $summary -notmatch '^Hutao Extended') { throw "Wrong historical $Page cache source" }
            if (!$Previous -and $summary -notmatch $kirara) { throw "Wrong current $Page cache source" }
            if ($summary -notmatch $stored) { throw "$Page should show a labeled cached report" }
            if ($Previous) {
                if ($summary -notmatch $emptyReport) { throw "$Page should have no previous samples" }
            } else {
                $count = if ($Page -eq 'Abyss') { 8 } else { 4 }
                if ($summary -notmatch $minor -or $summary -notmatch "(Sample size |样本 |樣本 )$count\b") { throw "Missing $Page sample size or warning" }
                if ($Page -eq 'Abyss' -and $summary -notmatch '(Floors with records |有记录的楼层 |有紀錄的樓層 )11\b') { throw 'Missing floor 11' }
            }
        } elseif ($Page -eq 'Wish') {
            if ($summary -notmatch $kirara -or $summary -notmatch '[1-9][0-9]* (wishes counted|次祈愿|次祈願)') { throw 'Missing live Kirara item count' }
        } elseif (!$Previous -or $Page -eq 'Abyss') {
            if ($summary -notmatch $kirara -or $summary -notmatch $hasSamples) { throw "Missing live $Page sample from Kirara" }
            if ($rows.Id -notcontains ($Page + 'Overview')) { continue }
            if ($Page -eq 'Abyss' -and $summary -notmatch 'Floors with records|有记录的楼层|有紀錄的樓層') { throw 'No populated live floors' }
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
    if ($page -eq 'Abyss') {
        $phase = 'Community overview and effective sample size'
        Confirm-Community $period 8
        if ($Scenario -eq 'Cached') {
            $phase = 'Community character and team table'
            Test-CommunityFilters
        }
        if ($Scenario -eq 'Live' -and $Region -eq 'cn_gf01' -and (@(Get-ApplicationPeers).Id -contains 'CommunityCharacters')) {
            try { & "$PSScriptRoot\Save-HomePreview.ps1" -ApplicationId $ApplicationId -Version $Version -Community }
            catch { Write-Output '::notice::No separate community preview on this worker' }
            $phase = 'Inspect the signed-out team table on the live feed'
            Select-ReadingControl @('Teams','队伍出场','隊伍出場') 'CommunityTeamsTab' $true
            Confirm-ReadingState 'CommunityTeams' 'YShelper|提瓦特小助手'
            $teamTable = @(Get-ApplicationPeers)
            if (($teamTable.Name -match '^([^·%#]{1,72} · ){2,3}[^·%#]{1,72}$') -and ($teamTable.Name -match '\d+[.,]\d\s*[%％]')) {
                Write-Output '::notice::Live team table shows a party and its rate'
                try { & "$PSScriptRoot\Save-HomePreview.ps1" -ApplicationId $ApplicationId -Version $Version -Teams }
                catch { Write-Output '::notice::No separate team preview on this worker' }
            }
            Select-ReadingControl @('Characters','角色') 'CommunityCharactersTab' $true
            Confirm-ReadingState 'CommunityCharacters' 'YShelper|提瓦特小助手'
        }
        $phase = 'Previous community statistics'
        Invoke-ReadingButton 'CommunitySwitchPeriod'
        Confirm-Community ($period - 1) 40
        $phase = 'Return to the current community period'
        Invoke-ReadingButton 'CommunitySwitchPeriod'
        Confirm-Community $period 8
        if ($Scenario -eq 'Cached') {
            Invoke-ReadingButton 'CommunityRefreshStatistics'
            Start-Sleep -Milliseconds 800
            Confirm-Community $period 8
        }
        $phase = 'Open separate floor statistics'
        Select-ReadingControl @('By floor','分层统计','分層統計') 'AbyssStatisticsTab' $true
    }
    Confirm-Statistics $page $period
    if ($Scenario -eq 'Cached') {
        $phase = "$page sample rates"
        Confirm-ReadingState ($page + 'Overview') '50[.,]000\s*[%％]'
        if ($page -eq 'Theater') {
            Confirm-ReadingState 'TheaterCharacterCount' '2 / 4'
            Write-Output '::notice::Alternate Cast counts matched the controlled Theater sample'
        }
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
    if ($Scenario -eq 'Live' -and $page -eq 'Theater' -and $Region -eq 'cn_gf01') {
        try { & "$PSScriptRoot\Save-HomePreview.ps1" -ApplicationId $ApplicationId -Version $Version -Theater }
        catch { Write-Output '::notice::No separate signed-out Theater preview on this worker' }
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
function Confirm-Tally([bool]$Previous) {
    $period = if ($Previous) { 'Previous|上期' } else { 'Current|本期' }
    for ($i = 0; $i -lt 55; $i++) {
        Start-Sleep -Milliseconds 500
        $rows = @(Get-ApplicationPeers)
        $label = ($rows | Where-Object { $_.Id -eq 'WishTallySummary' -and $_.Name -match '^Paimon\.moe' } | Select-Object -First 1).Name
        if (!$label -or $label -notmatch $period) { continue }
        $action = $rows | Where-Object { $_.Id -eq 'WishSwitchPeriod' } | Select-Object -First 1
        if (!$action -or !$action.Peer.Current.IsEnabled) { continue }
        $counts = @($rows | Where-Object { $_.Id -eq 'WishTallyPulls' } | ForEach-Object { [long]($_.Name -replace '[^\d]','') })
        if ($Scenario -eq 'Offline') {
            if ($label -notmatch $missing -or $counts.Count -or $label -match $stored) { throw 'Expected no tally or cache when offline' }
        } else {
            if (!$counts.Count -or $rows.Id -notcontains 'WishTallyUsers' -or $rows.Id -notcontains 'WishTallyLegendary' -or
                $rows.Id -notcontains 'WishTallyAverage' -or $rows.Id -notcontains 'WishTallyMedian') { continue }
            if ($Scenario -eq 'Cached') {
                if ($label -notmatch $stored) { throw 'Missing Tally cache label' }
                if ($Previous -and ($counts.Count -ne 1 -or $counts[0] -ne 321)) { throw 'Incorrect prior Tally cache' }
                if (!$Previous -and ($counts.Count -ne 2 -or $counts -notcontains 901 -or $counts -notcontains 432)) { throw 'Incorrect current Tally cache' }
            } elseif ($counts.Count -lt 2 -or ($counts | Measure-Object -Maximum).Maximum -lt 100000) { throw 'Missing large live character and weapon samples' }
        }
        if ($Previous -and $rows.Id -contains 'WishStatisticsSummary') { throw 'Current item totals leaked into previous Tally' }
        Write-Output "::notice::Signed-out $Scenario $label, separate banner counts $($counts -join '/')"
        return
    }
    $seen = @($rows.Id | Where-Object { $_ -match '^(GuestWish|Wish|Exception)' } | Sort-Object -Unique)
    throw "No Paimon.moe Tally for $period. Visible controls $($seen -join ',')"
}

$phase = 'Open public wishes without an account'
Select-ReadingControl @('Wish History','祈愿记录','祈願紀錄') '' $false
$wishTab = if ($Scenario -eq 'Cached') { 'WishStatisticsTab' } else { 'GuestWishStatisticsTab' }
Select-ReadingControl $periodTabs $wishTab $true
Confirm-Tally $false
Confirm-Statistics 'Wish' 0
if ($Scenario -eq 'Live' -and $Region -eq 'cn_gf01') {
    try { & "$PSScriptRoot\Save-HomePreview.ps1" -ApplicationId $ApplicationId -Version $Version -Wishes }
    catch { Write-Output '::notice::No separate signed-out wish preview on this worker' }
}
$phase = 'Previous and current public wish banners'
Invoke-ReadingButton 'WishSwitchPeriod'
Confirm-Tally $true
Invoke-ReadingButton 'WishSwitchPeriod'
Confirm-Tally $false
Invoke-ReadingButton 'WishRefreshStatistics'
Confirm-Tally $false
Confirm-Statistics 'Wish' 0
$phase = 'Legacy cloud notice without a sign-in form'
Select-ReadingControl @('Hutao Passport','胡桃通行证','胡桃通行證') '' $false
Confirm-ReadingState 'LegacyCloudStatus' 'UIGF'
$phase = 'Feedback links'
Select-ReadingControl @('Feedback Center','反馈中心','回饋中心') '' $false
Confirm-ReadingState '' 'GitHub Discussions'
Write-Output "::notice::Legacy cloud status and repository feedback verified for $Scenario"
$phase = 'Portable update check in Settings'
Select-ReadingControl @('Settings','设置','設定','設置') '' $false
Confirm-ReadingState 'PortableCheckUpdate' 'Check Update|检查更新|檢查更新'
$invoked = $false
foreach ($row in @(Get-ApplicationPeers)) {
    if ($row.Id -ne 'PortableCheckUpdate' -or !$row.Peer.Current.IsEnabled) { continue }
    $action = $null
    if ($row.Peer.TryGetCurrentPattern([InvokePattern]::Pattern, [ref]$action)) {
        $action.Invoke()
        $invoked = $true
        break
    }
}
if (!$invoked) { throw 'Settings has no accessible Check Update action' }
$errorText = 'Failed to check updates|检查更新时发生错误|檢查更新時發生錯誤'
$currentText = 'You are up to date|当前已是最新版本|目前已是最新版本'
if ($Scenario -eq 'Live') {
    Confirm-ReadingState 'PortableCheckUpdate' "$errorText|$currentText"
    $currentUI = @(Get-ApplicationPeers)
    if ($currentUI.Name -match $currentText) {
        Write-Output '::notice::Settings checked the stable release against this installed version'
    } else {
        Write-Output '::notice::Hosted GitHub version check unavailable, reported explicitly'
    }
} else {
    Confirm-ReadingState 'PortableCheckUpdate' $errorText
    Write-Output '::notice::Settings offline update check reported a failure instead of claiming to be current'
}
