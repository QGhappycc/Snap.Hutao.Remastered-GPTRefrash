# Use only the downloaded test copy after closing every UI test process.
$ErrorActionPreference = 'Stop'
if ($env:GITHUB_ACTIONS -ne 'true' -or $env:RUNNER_ENVIRONMENT -ne 'github-hosted' -or !$env:RUNNER_TEMP -or $env:HUTAO_MD3_PUBLIC -ne '1') { throw 'Requires a hosted test worker and a public MD3 build' }
$root = Join-Path $env:RUNNER_TEMP 'Review'
if ((Resolve-Path -LiteralPath $root).Path -ne $root -or ((Get-Item -LiteralPath $root).Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw 'Unexpected test location' }
Set-Location -LiteralPath $root
$version = (Get-Content -LiteralPath portable-version.txt -Raw).Trim()
if ($version -cnotmatch '^2\.0\.2\d\d\.\d{6}$') { throw 'MD3 required' }
if ((Get-FileHash Update-Portable.cmd).Hash -ne (Get-FileHash "$PSScriptRoot/Update-Portable.cmd").Hash) { throw 'Unexpected installed updater' }
$prefix = "https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/download/v$version"
$expected = "$prefix/Snap.Hutao.Remastered-$version-Portable-Update-win-x64.zip"
$current = cmd.exe /d /c 'Update-Portable.cmd -NonInteractive -NoLaunch -CheckOnly' | Out-String
if ($LASTEXITCODE -or !$current.Contains("v$version") -or $current.Contains('/releases/download/')) { throw "Unexpected current release. $current" }
$choice = cmd.exe /d /c 'Update-Portable.cmd -NonInteractive -NoLaunch -CheckOnly -Force' | Out-String
if ($LASTEXITCODE -or !$choice.Contains($expected)) { throw "Unexpected MD3 update. $choice" }
New-Item -ItemType Directory -Path 'Snap.Hutao.Data' -Force | Out-Null
Copy-Item -LiteralPath "$env:RUNNER_TEMP/SignedOutHome.db" -Destination 'Snap.Hutao.Data/Userdata.db'
Set-Content -LiteralPath 'Snap.Hutao.Data/marker.txt' -Encoding ascii -Value ([guid]::NewGuid().ToString())
$files = 'Snap.Hutao.Data/Userdata.db','Snap.Hutao.Data/marker.txt','App/Snap.Hutao.Remastered.exe','App/resources.pri',
    'App/BundledImages/manifest.json','App/BundledMetadata/CHS/GenshinMetadata.hutaobin','portable-version.txt','Snap.Hutao.Portable.exe','Update-Portable.cmd'
$before = @{}
foreach ($file in $files) { $before[$file] = (Get-FileHash -LiteralPath $file).Hash }
$install = cmd.exe /d /c 'Update-Portable.cmd -NonInteractive -NoLaunch -Force' | Out-String
if ($LASTEXITCODE -or !$install.Contains($expected) -or !(Test-Path 'App/.local-components-checked')) { throw "MD3 reinstall failed. $install" }
foreach ($file in $files) {
    if ((Get-FileHash -LiteralPath $file).Hash -ne $before[$file]) { throw "Mismatch in $file" }
}
Write-Output '::notice::Reapplied the published MD3 Update archive with matching executable, launcher, resources, updater, offline assets and signed-out profile.'

# Exercise the actual previous public MD3 updater without -Force. The installation
# is disposable and shares no directories with the developer's profile or app.
$previous = '2.0.200.261231'
$old = Join-Path $env:RUNNER_TEMP 'Prior MD3'
if (Test-Path -LiteralPath $old) { throw 'Previous worker folder already exists' }
$null = New-Item -ItemType Directory -Path $old
Set-Location -LiteralPath $old
$archive = "Snap.Hutao.Remastered-$previous-Portable-Update-win-x64.zip"
curl.exe -fsSL --retry 3 --max-time 180 -o $archive "https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/download/v$previous/$archive"
if ($LASTEXITCODE -or (Get-FileHash -LiteralPath $archive).Hash -ne '84e3e08167c165c84b40c169a24bcfc2e46bfa68e39bbd07578715256824c042') { throw 'Previous MD3 archive mismatch' }
7z.exe x -y $archive | Out-Null
if ($LASTEXITCODE -or (Get-Content portable-version.txt -Raw).Trim() -ne $previous -or
    (Get-FileHash Update-Portable.cmd).Hash -ne 'ad8fe4e15a46fa193c4fe9a8889ba44266000f1baee339a2263c944f2b27b547') { throw 'Unexpected previous MD3 updater' }
foreach ($folder in 'BundledImages','BundledMetadata') {
    Move-Item -LiteralPath "$root\App\$folder" -Destination "App\$folder"
}
Copy-Item -LiteralPath "$root\Snap.Hutao.Data" -Destination 'Snap.Hutao.Data' -Recurse
$state = @{
    'Snap::Hutao::Application::Update::LastVersion' = $previous
    'Snap::Hutao::Application::Elevation::AutoRestartAsAdmin' = $false
}
[IO.File]::WriteAllText("$old\Snap.Hutao.Data\settings.json", ($state | ConvertTo-Json), [Text.UTF8Encoding]::new($false))
$settingsHash = (Get-FileHash 'Snap.Hutao.Data/settings.json').Hash
$choice = cmd.exe /d /c 'Update-Portable.cmd -NonInteractive -NoLaunch -CheckOnly' | Out-String
if ($LASTEXITCODE -or !$choice.Contains($expected)) { throw "Old MD3 selected a different update. $choice" }
$install = cmd.exe /d /c 'Update-Portable.cmd -NonInteractive -NoLaunch' | Out-String
if ($LASTEXITCODE -or !$install.Contains($expected) -or (Get-FileHash 'Snap.Hutao.Data/settings.json').Hash -ne $settingsHash) {
    throw "Previous MD3 upgrade failed. $install"
}
foreach ($file in $files) {
    if ((Get-FileHash -LiteralPath $file).Hash -ne $before[$file]) { throw "Unexpected change in $file after MD3 upgrade" }
}
Write-Output "::notice::MD3 $previous upgraded to $version via its unmodified updater, preserving database, settings and offline assets."
