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
