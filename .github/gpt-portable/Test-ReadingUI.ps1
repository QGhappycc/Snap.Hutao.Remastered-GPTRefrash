# Only inspect and interact with the disposable WinUI process started by Test-HomeUI.
using namespace System.Windows.Automation
param(
    [Parameter(Mandatory)][int]$ApplicationId,
    [Parameter(Mandatory)][string]$Version,
    [Parameter(Mandatory)][ValidateSet('Default','Offline','Cached','RetryNews','RetryRewards','Live')][string]$Scenario,
    [ValidateSet('cn_gf01','os_usa')][string]$Region = 'cn_gf01'
)
$ErrorActionPreference = 'Stop'
if ($env:GITHUB_ACTIONS -ne 'true' -or $env:RUNNER_ENVIRONMENT -ne 'github-hosted' -or !$env:RUNNER_TEMP) { throw 'Requires a hosted test worker' }
$app = Get-Process -Id $ApplicationId
if ($app.ProcessName -ne 'Snap.Hutao.Remastered' -or !$app.Path.StartsWith("$env:RUNNER_TEMP\", [StringComparison]::OrdinalIgnoreCase)) { throw 'Unexpected test process' }
if ((Get-Item -LiteralPath $app.Path).VersionInfo.ProductVersion -ne $Version) { throw 'Unexpected product version' }
Add-Type -AssemblyName UIAutomationClient,UIAutomationTypes
$phase = 'Locate main window'
trap { Write-Output "::error::Reading UI $Scenario at $phase line $($_.InvocationInfo.ScriptLineNumber) $($_.Exception.Message -replace '[\r\n]+',' ')"; exit 1 }

function Get-ApplicationPeers {
    $app.Refresh()
    if ($app.HasExited -or !$app.Responding) { throw 'Application closed or unresponsive' }
    $owned = [PropertyCondition]::new([AutomationElement]::ProcessIdProperty, $ApplicationId)
    $largest = @()
    foreach ($window in [AutomationElement]::RootElement.FindAll([TreeScope]::Children, $owned)) {
        try {
            if (!$window.Current.Name.Contains($Version) -and $window.Current.NativeWindowHandle -ne $app.MainWindowHandle.ToInt32()) { continue }
            $screen = [AutomationElement]::FromHandle([IntPtr]$window.Current.NativeWindowHandle)
            if (!$screen -or $screen.Current.ProcessId -ne $ApplicationId) { continue }
            $elements = $screen.FindAll([TreeScope]::Descendants, [Condition]::TrueCondition)
            if ($elements.Count -gt $largest.Count) { $largest = $elements }
        } catch [ElementNotAvailableException] { continue }
    }
    foreach ($peer in $largest) {
        try {
            $name = $peer.Current.Name
            $id = $peer.Current.AutomationId
            if ($id -eq 'HutaoAnnouncementControl' -or $name -match '\b(?:snap)?hutaorp\.org|ERR_SECURE_CONNECTION_ERROR|SSL connection|AvatarCollocation|WeaponCollocation|[a-zA-Z]+Exception\b') {
                throw 'A retired endpoint, error or temporary tool notification appeared'
            }
            [pscustomobject]@{ Peer=$peer; Name=$name; Id=$id; Class=$peer.Current.ClassName }
        } catch [ElementNotAvailableException] { continue }
    }
}

function Select-ReadingControl([string[]]$Names, [string]$AutomationId, [bool]$IsTab) {
    $known = @()
    for ($i=0; $i -lt 8; $i++) {
        $rows = @(Get-ApplicationPeers)
        $known = @($rows | Where-Object { $_.Class -match 'Pivot|TabItem|NavigationViewItem' } | ForEach-Object { $_.Class } | Sort-Object -Unique)
        foreach ($row in $rows) {
            if ($row.Name -notin $Names -and (!$AutomationId -or $row.Id -ne $AutomationId)) { continue }
            $peer = $row.Peer
            try {
                for ($level=0; $level -lt 5 -and $null -ne $peer; $level++) {
                    $current = $peer.Current
                    if ($current.ProcessId -ne $ApplicationId -or !$current.IsEnabled) { break }
                    if (($IsTab -and ($current.ClassName -match 'Pivot.*Item|TabItem|RadioButton' -or $current.ControlType -eq [ControlType]::TabItem)) -or
                        (!$IsTab -and $current.ClassName -match 'NavigationViewItem|ListViewItem|TreeViewItem')) {
                        $action = $null
                        if ($peer.TryGetCurrentPattern([ScrollItemPattern]::Pattern, [ref]$action)) { try { $action.ScrollIntoView() } catch {} }
                        if (!$IsTab -and $peer.TryGetCurrentPattern([InvokePattern]::Pattern, [ref]$action)) { $action.Invoke(); return }
                        if ($peer.TryGetCurrentPattern([SelectionItemPattern]::Pattern, [ref]$action)) { $action.Select(); return }
                        if ($peer.TryGetCurrentPattern([InvokePattern]::Pattern, [ref]$action)) { $action.Invoke(); return }
                    }
                    $peer = [TreeWalker]::ControlViewWalker.GetParent($peer)
                }
            } catch [ElementNotAvailableException] { continue } catch [ElementNotEnabledException] { continue }
        }
        Start-Sleep -Milliseconds 500
    }
    throw "No selectable $($Names[0]) control among $($known -join ',')"
}

function Confirm-ReadingState([string]$Id, [string]$NamePattern) {
    $diagnostic = ''
    Write-Host "Testing $phase for $Id"
    for ($attempt=0; $attempt -lt 16; $attempt++) {
        Start-Sleep -Milliseconds 650
        $rows = @(Get-ApplicationPeers)
        $markers = @($rows.Id | Where-Object { $_ -match '^(Related|Md3|Nav|Community|Abyss|Theater|LegacyCloud|Wish|Wiki|Home|GameAnnouncement|Exception|AvatarSuggest|WeaponSuggest)' } | Sort-Object -Unique)
        $diagnostic = "elements=$($rows.Count) markers=$($markers -join ',')"
        if ((!$Id -or $rows.Id -contains $Id) -and ($rows.Name -match $NamePattern).Count -gt 0) { return }
    }
    $filter = [PropertyCondition]::new([AutomationElement]::ProcessIdProperty, $ApplicationId)
    foreach ($window in [AutomationElement]::RootElement.FindAll([TreeScope]::Children, $filter)) {
        try {
            $nodes = $window.FindAll([TreeScope]::Descendants, [Condition]::TrueCondition)
            if ($window.Current.Name -eq 'Snap Hutao Exception Report') {
                foreach ($node in $nodes) {
                    $pattern = $null
                    if ($node.TryGetCurrentPattern([ValuePattern]::Pattern, [ref]$pattern) -and $pattern.Current.IsReadOnly) {
                        Write-Host ($pattern.Current.Value -split "\r?\n" | Select-Object -First 35 | Out-String)
                    } elseif ($node.TryGetCurrentPattern([TextPattern]::Pattern, [ref]$pattern)) {
                        Write-Host ($pattern.DocumentRange.GetText(4000))
                    }
                }
            }
            $summary = @($nodes | ForEach-Object { $_.Current.Name } | Where-Object { $_ } | Select-Object -First 12)
            Write-Host "Owned window $($window.Current.Name) $($window.Current.ClassName) $($nodes.Count) $($summary -join ' / ')"
        } catch [ElementNotAvailableException] { continue }
    }
    $app.Refresh()
    throw "Expected $Id ($NamePattern). $diagnostic Main=$($app.MainWindowTitle)"
}

function Save-ReadingWorkspace([string]$Page, [string]$Marker) {
    try {
        if ($env:HUTAO_MD3_CAPTURE -in 'Chinese','Official') { $Page += $env:HUTAO_MD3_CAPTURE }
        & "$PSScriptRoot\Save-HomePreview.ps1" -ApplicationId $ApplicationId -Version $Version -Workspace $Page -Marker $Marker
    } catch { Write-Host "Image unavailable for $Page. $($_.Exception.Message)" }
}

function Invoke-ReadingButton([string]$AutomationId) {
    $elements = @(Get-ApplicationPeers)
    foreach ($row in $elements) {
        if ($row.Id -ne $AutomationId) { continue }
        $peer = $row.Peer
        for ($level=0; $level -lt 7 -and $null -ne $peer; $level++) {
            if ($peer.Current.ProcessId -ne $ApplicationId) { break }
            $action = $null
            if ($peer.Current.ControlType -eq [ControlType]::Button -and $peer.TryGetCurrentPattern([InvokePattern]::Pattern, [ref]$action)) {
                $action.Invoke()
                return
            }
            $peer = [TreeWalker]::ControlViewWalker.GetParent($peer)
        }
    }
    throw "No selectable button for $AutomationId"
}

function New-ReadingArchive([string]$Page) {
    # The host and process were checked at script entry. Never interact with another window or an account.
    if ($Page -notin 'Achievement','Backpack' -or $Scenario -ne 'Default' -or $env:HUTAO_MD3_TOUR -ne '1') { throw 'Unexpected archive check' }
    $create = if ($Page -eq 'Achievement') { 'Create New Archive' } else { 'Create Archive' }
    $title = if ($Page -eq 'Achievement') { 'Set the name of the achievement archive' } else { 'Name your backpack archive' }
    $opened = $false
    for ($attempt=0; !$opened -and $attempt -lt 12; $attempt++) {
        $controls = @(Get-ApplicationPeers)
        foreach ($row in $controls) {
            if ($row.Name -cne $create -or !$row.Peer.Current.IsEnabled -or $row.Peer.Current.ControlType -ne [ControlType]::Button) { continue }
            $action = $null
            if ($row.Peer.TryGetCurrentPattern([InvokePattern]::Pattern, [ref]$action)) {
                $action.Invoke()
                $opened = $true
                break
            }
        }
        Start-Sleep -Milliseconds 450
    }
    if (!$opened) { throw "Could not select $create" }
    $owner = [PropertyCondition]::new([AutomationElement]::ProcessIdProperty, $ApplicationId)
    $label = "MD3 $Page"
    for ($attempt=0; $attempt -lt 16; $attempt++) {
        Start-Sleep -Milliseconds 450
        foreach ($window in [AutomationElement]::RootElement.FindAll([TreeScope]::Children, $owner)) {
            try {
                $nodes = $window.FindAll([TreeScope]::Descendants, [Condition]::TrueCondition)
                $valid = $false
                $confirm = $null
                $field = $null
                foreach ($node in $nodes) {
                    $info = $node.Current
                    if ($info.ProcessId -ne $ApplicationId) { continue }
                    if ($info.Name -ceq $title) { $valid = $true }
                    if (!$info.IsEnabled -or $info.IsOffscreen) { continue }
                    if ($info.Name -ceq 'Confirm' -and $info.ControlType -eq [ControlType]::Button) { $confirm = $node }
                    if ($info.ControlType -eq [ControlType]::Edit -and !$info.IsPassword) {
                        $v = $null
                        if ($node.TryGetCurrentPattern([ValuePattern]::Pattern, [ref]$v) -and !$v.Current.IsReadOnly) { $field = $v }
                    }
                }
                if (!$valid -or !$confirm -or !$field) { continue }
                $field.SetValue($label)
                Start-Sleep -Milliseconds 350
                $click = $null
                if ($field.Current.Value -cne $label -or !$confirm.TryGetCurrentPattern([InvokePattern]::Pattern, [ref]$click)) { throw "Archive dialog $Page did not accept the test name" }
                $click.Invoke()
                Confirm-ReadingState '' $label
                Start-Sleep 2
                Write-Output "::notice::Created a disposable $Page archive from the new dialog and verified its selection"
                return
            } catch [ElementNotAvailableException] { continue }
        }
    }
    throw "Could not inspect owned $Page dialog"
}

if ($Scenario -in 'RetryNews','RetryRewards') {
    $phase = $Scenario
    $button = if ($Scenario -eq 'RetryNews') { 'HomeNewsRetry' } else { 'HomeSignInRetry' }
    Invoke-ReadingButton $button
    Write-Output "::notice::Selected $button once after a public feed was unavailable"
} elseif ($Scenario -eq 'Default') {
    # A preview can leave the last news tab active. Establish the expected state first.
    $phase = 'Restore Event after preview'
    Select-ReadingControl @('Event') 'HomeEventsTab' $true
    Confirm-ReadingState '' '^Official Event (title|banner)$'
    $phase = 'Default card order'
    # Restrict the search to the content between the greeting and the Event card.
    # Several labels are duplicated by the side navigation pane.
    $headers = @('^(Game Launcher|启动游戏|啟動遊戲)$','^(Wish History|祈愿记录|祈願紀錄)$',
        '^(Achievements|成就管理)$','^(Realtime Notes|实时便笺|即時便箋)$',
        "^(Traveler's Diary|旅行者札记|旅行者札記)$",'Birthday sample','Reward preview|本月奖励预览|本月獎勵預覽')
    $layout = $false
    for ($i=0; $i -lt 6; $i++) {
        $rows = @(Get-ApplicationPeers)
        $start = [Array]::IndexOf($rows.Id, 'HomeGreeting')
        $end = [Array]::IndexOf($rows.Name, 'Official Event title')
        if ($end -lt 0) { $end = [Array]::IndexOf($rows.Name, 'Official Event banner') }
        if ($start -ge 0 -and $end -gt $start) {
            $tiles = $rows[$start..$end]
            $missing = @($headers | Where-Object { !($tiles.Name -match $_) })
            if (!$missing.Count -and $tiles.Id -contains 'HomeGamePathPrompt' -and !($tiles.Name -match 'Event sample|Wish sample|Challenge sample')) {
                $layout = $true
                break
            }
        }
        Start-Sleep -Milliseconds 600
    }
    if (!$layout) { throw "Expected seven dashboard tiles between greeting $start and game card $end. Missing $($missing -join ',')" }
    Write-Output '::notice::Home displayed its welcome, all seven default dashboard cards and the official event section before the optional schedule'
    foreach ($section in 'Game','Miliastra','Event') {
        $phase = "Activate $section"
        $tab = switch ($section) { 'Event' {'HomeEventsTab'} 'Game' {'HomeGameNewsTab'} 'Miliastra' {'HomeMiliastraTab'} }
        Select-ReadingControl @($section) $tab $true
        Confirm-ReadingState '' "^Official $section (title|banner)$"
    }
    Write-Output '::notice::Selected Event, Game and Miliastra in the packaged app and matched their respective cards'
    $phase = 'Use the setup card from an installation with no game path'
    Invoke-ReadingButton 'HomeGamePathPrompt'
    Confirm-ReadingState 'GamePathPicker' 'Select Game Path|选择游戏路径|選擇遊戲路徑'
    Write-Output '::notice::Selected the Home setup card and reached the path picker without opening a file or starting a game'
    $phase = 'MD3 launcher to Settings'
    Start-Sleep -Seconds 2
    Save-ReadingWorkspace 'Launcher' 'GamePathPicker'
    Invoke-ReadingButton 'RelatedSetting'
    Confirm-ReadingState 'RelatedAnnouncement' 'Settings|设置|設定'
    Start-Sleep -Seconds 2
    Confirm-ReadingState 'Md3WallpaperSource' '.'
    Save-ReadingWorkspace 'Settings' 'Md3WallpaperSource'
    if ($env:HUTAO_MD3_TOUR -eq '1') {
        $phase = 'Check MD3 updates in Settings'
        Confirm-ReadingState 'PortableCheckUpdate' 'Check Update|检查更新|檢查更新'
        $invoked = $false
        foreach ($row in @(Get-ApplicationPeers)) {
            if ($row.Id -ne 'PortableCheckUpdate' -or !$row.Peer.Current.IsEnabled) { continue }
            $action = $null
            if ($row.Peer.TryGetCurrentPattern([ScrollItemPattern]::Pattern, [ref]$action)) { try { $action.ScrollIntoView() } catch {} }
            if ($row.Peer.TryGetCurrentPattern([InvokePattern]::Pattern, [ref]$action)) {
                $action.Invoke()
                $invoked = $true
                break
            }
        }
        if (!$invoked) { throw 'No accessible MD3 update action' }
        if ($env:HUTAO_MD3_PUBLIC -eq '1') {
            Confirm-ReadingState 'PortableCheckUpdate' 'You are up to date|当前已是最新版本|目前已是最新版本'
            Write-Output '::notice::Settings recognized this published MD3 build while the original owns Latest'
        } else {
            Confirm-ReadingState 'PortableCheckUpdate' 'Failed to check updates|检查更新时发生错误|檢查更新時發生錯誤'
            Write-Output '::notice::Settings offered no other edition while MD3 was unpublished'
        }
    }
    $phase = 'MD3 Settings to Home'
    Invoke-ReadingButton 'RelatedAnnouncement'
    Confirm-ReadingState 'Md3Launch' 'HUTAO'
    Start-Sleep -Seconds 2
    $phase = 'MD3 launch shortcut'
    Invoke-ReadingButton 'Md3Launch'
    Confirm-ReadingState 'GamePathPicker' 'Select Game Path|选择游戏路径|選擇遊戲路徑'
    Write-Output '::notice::Verified MD3 contextual actions and Home launch shortcut'
    if ($env:HUTAO_MD3_TOUR -eq '1') {
        $routes = @{
            DailyNote='RelatedCultivation'; GachaLog='RelatedWikiWeapon'; Achievement='RelatedDailyNote'
            AvatarProperty='RelatedWikiAvatar'; Cultivation='RelatedBackpack'; Backpack='RelatedCultivation'
            SpiralAbyssRecord='RelatedRoleCombat'; RoleCombat='RelatedHardChallenge'; HardChallenge='RelatedSpiralAbyssRecord'
            WikiAvatar='RelatedWikiMonster'; WikiWeapon='RelatedWikiAvatar'; WikiMonster='RelatedWikiWeapon'
            Plugin='RelatedSetting'; HutaoPassport='RelatedFeedback'; Feedback='RelatedAnnouncement'
        }
        foreach ($route in ($routes.Keys | Sort-Object)) {
            Start-Sleep -Milliseconds 900
            $phase = "MD3 navigation $route"
            Select-ReadingControl @("Nav$route") "Nav$route" $false
            Confirm-ReadingState $routes[$route] '.'
            # The feedback page includes a diagnostic device identifier.
            if ($route -ne 'Feedback') { Save-ReadingWorkspace $route $routes[$route] }
            Write-Output "::notice::Verified $route in the signed-out UI"
            if ($route -in 'Achievement','Backpack') {
                $phase = "MD3 new $route archive"
                New-ReadingArchive $route
                Save-ReadingWorkspace ($route + 'Archive') $routes[$route]
            }
        }
    }
} elseif ($Scenario -in 'Cached','Offline') {
    $phase = 'Character wiki'
    Select-ReadingControl @('Character WIKI','角色资料','角色資料') '' $false
    if ($Scenario -eq 'Cached') {
        Confirm-ReadingState 'WikiAvatarPairings' 'BWIKI recommendations|哔哩哔哩 Wiki 搭配推荐|嗶哩嗶哩 Wiki 搭配推薦|CC BY-NC-SA 4.0'
        Confirm-ReadingState 'WikiAvatarPairings' 'Noblesse Oblige|昔日宗室之仪|昔日宗室之儀'
    } else {
        Confirm-ReadingState 'WikiAvatarPairings' 'Compatible by weapon type|按武器类型匹配|依武器類型配對'
    }
    Write-Output "::notice::Character wiki rendered $Scenario equipment without retired statistics errors"
    $phase = 'Weapon wiki'
    Select-ReadingControl @('Weapon WIKI','武器资料','武器資料') '' $false
    Confirm-ReadingState 'WikiWeaponPairings' 'Compatible by weapon type|按武器类型匹配|依武器類型配對|BWIKI recommendations|哔哩哔哩 Wiki 搭配推荐'
    Start-Sleep -Seconds 2
    $last = @(Get-ApplicationPeers)
    if ($last.Id -notcontains 'WikiWeaponPairings') { throw 'Weapon page lost its equipment matches' }
    Write-Output "::notice::Weapon wiki rendered $Scenario character matches without retired statistics errors"
}

if ($Scenario -in 'Cached','Offline','Live') {
    . "$PSScriptRoot\Test-StatisticsUI.ps1"
}
