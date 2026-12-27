# A fresh UIA client avoids caching a Win32-only provider during WinUI startup.
# Read only the owned test process and exclude its separate WebView2 window.
using namespace System.Windows.Automation
param([Parameter(Mandatory)][int]$ApplicationId, [Parameter(Mandatory)][string]$Version)
$ErrorActionPreference = 'Stop'
if ($env:GITHUB_ACTIONS -ne 'true' -or $env:RUNNER_ENVIRONMENT -ne 'github-hosted' -or !$env:RUNNER_TEMP) { throw 'Hosted worker required' }
$app = Get-Process -Id $ApplicationId
if ($app.ProcessName -ne 'Snap.Hutao.Remastered' -or !$app.Path.StartsWith("$env:RUNNER_TEMP\", [StringComparison]::OrdinalIgnoreCase)) { throw 'Unexpected test process' }
Add-Type -AssemblyName UIAutomationClient,UIAutomationTypes
$sample = @{ Names = @(); Ids = @(); Classes = @() }
$handles = @()
if ($app.MainWindowTitle.Contains($Version)) { $handles += $app.MainWindowHandle }
$filter = [PropertyCondition]::new([AutomationElement]::ProcessIdProperty, $ApplicationId)
foreach ($window in [AutomationElement]::RootElement.FindAll([TreeScope]::Children, $filter)) {
    try {
        $handle = [IntPtr]$window.Current.NativeWindowHandle
        if ($handle -and $window.Current.Name.Contains($Version) -and $handles -notcontains $handle) { $handles += $handle }
    } catch [ElementNotAvailableException] { continue }
}
foreach ($handle in $handles) {
    try {
        $screen = [AutomationElement]::FromHandle($handle)
        if ($screen.Current.ProcessId -ne $ApplicationId) { continue }
        $elements = $screen.FindAll([TreeScope]::Descendants, [Condition]::TrueCondition)
        $sample.Classes += "$($screen.Current.ClassName)=$($elements.Count)"
        if ($elements.Count -le $sample.Ids.Count) { continue }
        $names = @()
        $ids = @()
        foreach ($element in $elements) {
            $names += $element.Current.Name
            $ids += $element.Current.AutomationId
            if ($elements.Count -le 5) { $sample.Classes += $element.Current.ClassName }
        }
        $sample.Names = $names
        $sample.Ids = $ids
    } catch [ElementNotAvailableException] { continue }
}
# Avoid a Windows PowerShell code-page conversion of localized event names.
[Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes(($sample | ConvertTo-Json -Compress)))
