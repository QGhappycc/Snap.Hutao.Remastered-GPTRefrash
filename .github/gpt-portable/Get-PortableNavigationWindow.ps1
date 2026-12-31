# A title can be shared by the startup and changelog windows. Find the actual
# navigation pane owned by the validated process, even after a window change.
using namespace System.Windows.Automation

function Get-PortableNavigationWindow([Diagnostics.Process]$Process, [string]$Version, [string]$Executable) {
    if ($env:GITHUB_ACTIONS -ne 'true' -or $env:RUNNER_ENVIRONMENT -ne 'github-hosted' -or !$env:RUNNER_TEMP -or
        !$Executable.StartsWith("$env:RUNNER_TEMP\", [StringComparison]::OrdinalIgnoreCase) -or
        $Process.ProcessName -ne 'Snap.Hutao.Remastered' -or $Process.Path -ne $Executable -or
        (Get-Item -LiteralPath $Executable).VersionInfo.ProductVersion -ne $Version) {
        throw 'Expected the verified application on the disposable Windows worker'
    }
    $owned = [PropertyCondition]::new([AutomationElement]::ProcessIdProperty, $Process.Id)
    $launcher = @('Game Launcher','Launch Game','启动游戏','啟動遊戲')
    $limit = [datetime]::UtcNow.AddSeconds(70)
    do {
        $Process.Refresh()
        if ($Process.HasExited) { throw 'Application exited while waiting for navigation' }
        $windows = [AutomationElement]::RootElement.FindAll([TreeScope]::Children, $owned)
        $counts = @()
        foreach ($window in $windows) {
            try {
                if (!$window.Current.Name.Contains($Version) -or !$window.Current.NativeWindowHandle) { continue }
                $screen = [AutomationElement]::FromHandle([IntPtr]$window.Current.NativeWindowHandle)
                if (!$screen -or $screen.Current.ProcessId -ne $Process.Id) { continue }
                $elements = $screen.FindAll([TreeScope]::Descendants, [Condition]::TrueCondition)
                $counts += $elements.Count
                foreach ($item in $elements) {
                    if ($item.Current.ProcessId -ne $Process.Id) { continue }
                    if ($item.Current.ClassName -match 'NavigationViewItem|ListViewItem' -and $item.Current.Name -in $launcher) {
                        Write-Host "Verified the application navigation tree and version $Version"
                        return $screen
                    }
                }
            } catch [ElementNotAvailableException] { continue }
        }
        Start-Sleep -Milliseconds 550
    } while ([datetime]::UtcNow -lt $limit)
    throw "Navigation unavailable. Windows $($windows.Count). Matching UI element counts $($counts -join ',')"
}
