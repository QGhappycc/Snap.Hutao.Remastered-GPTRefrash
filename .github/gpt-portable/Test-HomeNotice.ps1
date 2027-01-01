# Inspect only our isolated, signed-out test window. Accept future notices without pinning dates.
using namespace System.Windows.Automation
param(
    [Parameter(Mandatory)][int]$ApplicationId,
    [Parameter(Mandatory)][string]$Profile,
    [Parameter(Mandatory)][string]$Version,
    [ValidateSet('md3','original')][string]$Edition,
    [switch]$Dismiss
)
$ErrorActionPreference = 'Stop'
if ($env:RUNNER_ENVIRONMENT -ne 'github-hosted' -or !$env:RUNNER_TEMP -or
    !$Profile.StartsWith("$env:RUNNER_TEMP\", [StringComparison]::OrdinalIgnoreCase)) { throw 'Expected hosted disposable profile' }
$file = Join-Path $Profile 'Cache\Announcements\home.json'
for ($n = 0; $n -lt 24 -and !(Test-Path -LiteralPath $file); $n++) { Start-Sleep -Milliseconds 500 }
if (!(Test-Path -LiteralPath $file)) { throw 'The app did not cache a valid public Home feed' }
$data = Get-Content -LiteralPath $file -Raw -Encoding UTF8 | ConvertFrom-Json
$items = if ($null -ne $data.announcements) { $data.announcements } else { $data }
$now = [DateTimeOffset]::UtcNow
$selected = $items | Where-Object {
    $data.enabled -ne $false -and $_.enabled -ne $false -and (!$_.target -or $_.target -in 'all',$Edition) -and
    (!$_.startTime -or [DateTimeOffset]$_.startTime -le $now) -and (!$_.endTime -or [DateTimeOffset]$_.endTime -gt $now)
} | Select-Object -First 1
function Read-NoticeScreen {
    $value = powershell.exe -NonInteractive -NoProfile -File "$PSScriptRoot\Read-HomeWindow.ps1" -ApplicationId $ApplicationId -Version $Version
    if ($LASTEXITCODE -or !$value) { throw 'Could not inspect the test window' }
    return [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($value)) | ConvertFrom-Json
}
$screen = Read-NoticeScreen
if (!$selected) {
    if ($screen.Ids -contains 'EditionBanner') { throw 'Inactive Home notice visible' }
    Write-Output "::notice::No active Home notice for $Edition"
    return
}
$sample = if ($selected.message) { $selected.message } else { $selected.title }
$translations = if ($sample -is [string]) { $sample } else { $sample.PSObject.Properties.Value }
$match = @($translations | Where-Object { ($screen.Names -join '|').Contains($_) })
if (!$match.Count -or ($screen.Ids -notcontains 'EditionBanner') -or
    ($selected.url -and $screen.Ids -notcontains 'HomeNoticeLink') -or
    (($selected.dismissible -ne $false) -ne ($screen.Ids -contains 'DismissHomeNotice'))) {
    throw "Home notice mismatch for $Edition $($selected.id). UIA: $($screen.Ids -match 'Notice|Banner' -join ',')"
}
Write-Output "::notice::Live Home feed matched $Edition $($selected.id), text, action and dismiss state."
if (!$Dismiss -or $selected.dismissible -eq $false) { return }
Add-Type -AssemblyName UIAutomationClient,UIAutomationTypes
$filter = [PropertyCondition]::new([AutomationElement]::ProcessIdProperty, $ApplicationId)
$button = [PropertyCondition]::new([AutomationElement]::AutomationIdProperty, 'DismissHomeNotice')
foreach ($window in [AutomationElement]::RootElement.FindAll([TreeScope]::Children, $filter)) {
    if (!$window.Current.Name.Contains($Version)) { continue }
    $close = $window.FindFirst([TreeScope]::Descendants, $button)
    if ($close) { break }
}
if (!$close) { throw 'No dismiss control in test window' }
$close.GetCurrentPattern([InvokePattern]::Pattern).Invoke()
Start-Sleep -Milliseconds 700
$screen = Read-NoticeScreen
$settings = Get-Content "$Profile\settings.json" -Raw -Encoding UTF8 | ConvertFrom-Json
$key = "Snap::Hutao::UI::Home::Notices::$Edition"
if ($screen.Ids -contains 'EditionBanner' -or $settings.$key.Split('|') -notcontains $selected.id) {
    throw 'Home notice dismissal or persistence failed'
}
Write-Output "::notice::Dismissed $($selected.id) in the Windows UI and confirmed its per-edition setting."
