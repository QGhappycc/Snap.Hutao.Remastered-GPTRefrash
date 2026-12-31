# Capture only the signed-out app window in an isolated hosted test profile.
using namespace System.Windows.Automation
param([Parameter(Mandatory)][int]$ApplicationId,[Parameter(Mandatory)][string]$Version,[switch]$Abyss,[switch]$Community,[switch]$Teams,[switch]$Theater,[switch]$Wishes,[string]$WallpaperTest,[switch]$Diagnostic,[ValidatePattern('^[a-zA-Z]+$')][string]$Workspace,[string]$Marker)
$ErrorActionPreference = 'Stop'
if ($env:GITHUB_ACTIONS -ne 'true' -or $env:RUNNER_ENVIRONMENT -ne 'github-hosted' -or !$env:RUNNER_TEMP) { throw 'Requires a hosted test worker' }
$proc = Get-Process -Id $ApplicationId
if ($proc.ProcessName -ne 'Snap.Hutao.Remastered' -or !$proc.Path.StartsWith("$env:RUNNER_TEMP\",[StringComparison]::OrdinalIgnoreCase) -or
    (Get-Item -LiteralPath $proc.Path).VersionInfo.ProductVersion -ne $Version) { throw 'Unexpected preview process' }
Add-Type -AssemblyName UIAutomationClient,UIAutomationTypes,System.Drawing
if (!('HomeWindowPreview' -as [type])) {
Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class HomeWindowPreview
{
    [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr hwnd, out uint owner);
    [DllImport("user32.dll")] public static extern bool ShowWindowAsync(IntPtr hwnd, int command);
    [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr hwnd, IntPtr after, int x, int y, int width, int height, uint flags);
    [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr hwnd, IntPtr hdc, uint flags);
}
'@
}
$filter = [PropertyCondition]::new([AutomationElement]::ProcessIdProperty, $ApplicationId)
$greeting = [PropertyCondition]::new([AutomationElement]::AutomationIdProperty, 'HomeGreeting')
$preview = [PropertyCondition]::new([AutomationElement]::AutomationIdProperty, 'HomeSignInGuest')
if ($Abyss) {
    $greeting = [PropertyCondition]::new([AutomationElement]::AutomationIdProperty, 'AbyssStatisticsSummary')
    $preview = [PropertyCondition]::new([AutomationElement]::AutomationIdProperty, 'AbyssOverview')
}
if ($Community) {
    $greeting = [PropertyCondition]::new([AutomationElement]::AutomationIdProperty, 'CommunityStatisticsSummary')
    $preview = [PropertyCondition]::new([AutomationElement]::AutomationIdProperty, 'CommunityCharacters')
}
if ($Teams) {
    $greeting = [PropertyCondition]::new([AutomationElement]::AutomationIdProperty, 'CommunityStatisticsSummary')
    $preview = [PropertyCondition]::new([AutomationElement]::AutomationIdProperty, 'CommunityTeams')
}
if ($Theater) {
    $greeting = [PropertyCondition]::new([AutomationElement]::AutomationIdProperty, 'TheaterStatisticsSummary')
    $preview = [PropertyCondition]::new([AutomationElement]::AutomationIdProperty, 'TheaterOverview')
}
if ($Wishes) {
    $greeting = [PropertyCondition]::new([AutomationElement]::AutomationIdProperty, 'WishTallySummary')
    $preview = [PropertyCondition]::new([AutomationElement]::AutomationIdProperty, 'WishTallyPulls')
}
if ($Workspace) {
    $greeting = [PropertyCondition]::new([AutomationElement]::AutomationIdProperty, $Marker)
    $preview = $greeting
}
$window = $null
foreach ($win in [AutomationElement]::RootElement.FindAll([TreeScope]::Children, $filter)) {
    try {
        if (!$Diagnostic -and !$Workspace -and !$win.Current.Name.Contains($Version)) { continue }
        $item = [AutomationElement]::FromHandle([IntPtr]$win.Current.NativeWindowHandle)
        if ($Diagnostic -and $win.Current.Name -eq 'Snap Hutao Exception Report' -and $item.Current.ProcessId -eq $ApplicationId) {
            $window = $item
            break
        }
        if ($item.FindFirst([TreeScope]::Descendants, $greeting) -and $item.FindFirst([TreeScope]::Descendants, $preview)) {
            $window = $item
            break
        }
    } catch [ElementNotAvailableException] { continue }
}
if (!$window) { throw 'No signed-out Home window' }
$handle = [IntPtr]$window.Current.NativeWindowHandle
function Confirm-Window {
    [uint32]$owner = 0
    if (!$handle -or $proc.HasExited -or ![HomeWindowPreview]::GetWindowThreadProcessId($handle, [ref]$owner) -or $owner -ne $ApplicationId) {
        throw 'Lost the disposable app window'
    }
}
Confirm-Window
function Save-AppWindow([string]$Photo) {
    Confirm-Window
    $box = $window.Current.BoundingRectangle
    if (($box.Width -lt 640 -and !$Diagnostic) -or $box.Width -gt 4096 -or ($box.Height -lt 400 -and !$Diagnostic) -or $box.Height -gt 3000) { throw 'Unexpected preview size' }
    $image = [Drawing.Bitmap]::new([int]$box.Width,[int]$box.Height,[Drawing.Imaging.PixelFormat]::Format24bppRgb)
    try {
        $graphics = [Drawing.Graphics]::FromImage($image)
        try {
            $hdc = $graphics.GetHdc()
            try { $ok = [HomeWindowPreview]::PrintWindow($handle, $hdc, 2) }
            finally { $graphics.ReleaseHdc($hdc) }
        } finally { $graphics.Dispose() }
        if (!$ok) { throw 'No window render available' }
        $colors = [Collections.Generic.HashSet[int]]::new()
        # Sample the content densely enough to include glyphs on flat light or dark pages.
        for ($x=140; $x -lt ($box.Width-20) -and $colors.Count -le 80; $x+=3) {
            for ($y=60; $y -lt ($box.Height-20); $y+=3) { $null = $colors.Add($image.GetPixel($x,$y).ToArgb()) }
        }
        if ($Diagnostic -or $colors.Count -gt 80) {
            $image.Save("$env:RUNNER_TEMP\Home-$Photo.png",[Drawing.Imaging.ImageFormat]::Png)
            Write-Output "::notice::Rendered the signed-out $Photo view at $($box.Width) x $($box.Height)"
        } else {
            Write-Output '::notice::No composited window image on this worker. Used the accessibility checks.'
        }
    } finally { $image.Dispose() }
}
if ($Diagnostic) { Save-AppWindow 'Diagnostic'; return }
if ($Workspace) { Save-AppWindow $Workspace; return }
# Restore before sizing. A fresh profile can be maximized on a small test monitor.
$null = [HomeWindowPreview]::ShowWindowAsync($handle,9)
Start-Sleep 1
Confirm-Window
$null = [HomeWindowPreview]::SetWindowPos($handle,[IntPtr]::Zero,0,0,1920,1140,20)
Start-Sleep 6
if ($Abyss) {
    Save-AppWindow 'Abyss'
    return
}
if ($Community) {
    Save-AppWindow 'Community'
    return
}
if ($Teams) {
    Save-AppWindow 'Teams'
    return
}
if ($Theater) {
    Save-AppWindow 'Theater'
    return
}
if ($Wishes) {
    Save-AppWindow 'Wishes'
    return
}
if ($WallpaperTest) {
    if ($WallpaperTest -eq 'Dark') {
        $null = [HomeWindowPreview]::SetWindowPos($handle,[IntPtr]::Zero,0,0,1040,820,20)
        Start-Sleep 3
    }
    Save-AppWindow $WallpaperTest
    return
}
Save-AppWindow 'zh-CN'

function Find-InHome([string]$Id) {
    $match = [PropertyCondition]::new([AutomationElement]::AutomationIdProperty, $Id)
    return $window.FindFirst([TreeScope]::Descendants, $match)
}
# On narrow screens the preview and event cards are lower on the page.
# Scroll only the Home viewer, leaving the sidebar and calendar untouched.
$ancestor = $window.FindFirst([TreeScope]::Descendants, $greeting)
while ($ancestor -and $ancestor.Current.ProcessId -eq $ApplicationId) {
    $scroll = $null
    if ($ancestor.TryGetCurrentPattern([ScrollPattern]::Pattern, [ref]$scroll) -and $scroll.Current.VerticallyScrollable) {
        $clip = $scroll.Current.VerticalViewSize
        if ($clip -gt 0 -and $clip -lt 100) {
            $step = if ($window.Current.BoundingRectangle.Width -lt 1300) { 0.93 } else { 0.29 }
            $percent = [Math]::Min(100.0, $step * 100 * $clip / (100 - $clip))
            $scroll.SetScrollPercent([ScrollPattern]::NoScroll, $percent)
            Start-Sleep 3
            Save-AppWindow 'Event'
        }
        break
    }
    $ancestor = [TreeWalker]::ControlViewWalker.GetParent($ancestor)
}
foreach ($section in 'GameNews','Miliastra','Events') {
    Confirm-Window
    $tab = Find-InHome "Home${section}Tab"
    if (!$tab -or $tab.Current.ProcessId -ne $ApplicationId) { throw "Missing $section tab" }
    $selection = $null
    if ($tab.TryGetCurrentPattern([SelectionItemPattern]::Pattern, [ref]$selection)) { $selection.Select() }
    elseif ($tab.TryGetCurrentPattern([InvokePattern]::Pattern, [ref]$selection)) { $selection.Invoke() }
    else { throw "Cannot select $section" }
    Start-Sleep 4
    if ($section -ne 'Events') { Save-AppWindow $section }
}
