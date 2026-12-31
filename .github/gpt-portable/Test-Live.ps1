param(
    [ValidateSet('Full','Update')][string]$Mode,
    [Parameter(Mandatory)][ValidatePattern('^[a-f0-9]{64}$')][string]$AppHash,
    [Parameter(Mandatory)][ValidatePattern('^[a-f0-9]{64}$')][string]$LauncherHash,
    [Parameter(Mandatory)][ValidatePattern('^[a-f0-9]{64}$')][string]$ResourceHash
)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
. "$PSScriptRoot/LocalSyncFixture.ps1"
trap { Write-Output "::error::$($_.Exception.Message -replace '[\r\n]+', ' ')"; exit 1 }
$repo = 'QGhappycc/Snap.Hutao.Remastered-GPTRefrash'
$tag = 'v0.2.14.261231'
$previous = '0.2.13.261228'
$prefix = "https://github.com/$repo/releases/download/$tag"
$previousPrefix = "https://github.com/$repo/releases/download/v$previous"
$work = Join-Path $env:RUNNER_TEMP "Hutao $Mode"
$full = Join-Path $env:RUNNER_TEMP 'Hutao Full'
$scriptHash = 'f99e0305eb4a8c4175399bb5086b3cf1ff554f529d018c3a56f072487dc33270'
$offlineImages = 'App/BundledImages/manifest.json'
$offlineMetadata = 'App/BundledMetadata/CHS/GenshinMetadata.hutaobin'

function Assert-FileHash([string]$Path, [string]$Digest) {
    if ((Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash -ne $Digest) {
        throw "File mismatch for $Path"
    }
}
function Get-ReleaseFile([string]$Url, [string]$Path, [string]$Digest) {
    curl.exe --fail --silent --show-error --location --retry 3 -o $Path $Url
    if ($LASTEXITCODE) { throw "Could not download $Path" }
    Assert-FileHash $Path $Digest
}
function Confirm-Assets {
    Assert-FileHash $offlineImages '8d3c341f3914839777e235fdb447304e460d9f9f485dda1cf84ad1a6c09580e2'
    Assert-FileHash $offlineMetadata 'f331c69b2b6bf7c7a9b8915a57efaa46ab6f58b512c559dbca679ecddc495fb4'
    if (@(Get-ChildItem App/BundledMetadata -File -Recurse -Filter '*.hutaobin').Count -ne 15) { throw 'Missing offline metadata' }
    if (@(Get-ChildItem App/BundledImages -File -Recurse).Count -lt 13265) { throw 'Missing offline images' }
}

New-Item -ItemType Directory -Path $work | Out-Null
Set-Location $work
if ($Mode -eq 'Full') {
    Get-ReleaseFile "$prefix/Update-Portable.cmd" 'Update-Portable.cmd' $scriptHash
} else {
    # Use actual 0.2.13 binaries with the same offline resources, verified above.
    Get-ReleaseFile "$previousPrefix/Snap.Hutao.Remastered-$previous-Portable-Update-win-x64.zip" 'previous.zip' 'c0b7d1dea1e4a2644e63a40e1d483a542df73e0cf8c99105e0b96d4aca0e89f6'
    7z.exe x -y previous.zip | Out-Null
    if ($LASTEXITCODE) { throw 'Cannot extract previous version' }
    Assert-FileHash 'Update-Portable.cmd' 'f5c9b9946b8852872ecab0a3707410326e4f51bc59a16e0590bdad51d4f8568a'
    Assert-FileHash 'App/Snap.Hutao.Remastered.exe' '6ae82c01ebdb5536cfc9be4db7e4397e46f050c8aa6d98639c2a51ab458feb40'
    Assert-FileHash 'Snap.Hutao.Portable.exe' '9dbe4edcc7e08ebaa03107755102ad1c7d502e6f333470acee064ae05e369f4e'
    if ((Get-Content portable-version.txt -Raw).Trim() -ne $previous) { throw 'Wrong initial version' }
    # Test the prior launcher separately before the updater replaces it.
    Push-Location $work
    try {
        & "$PSScriptRoot/repair/Test-Launcher.ps1" -Version $previous -Path $work
    } finally {
        Pop-Location
    }
    foreach ($dir in 'BundledImages','BundledMetadata') {
        Move-Item -LiteralPath "$full\App\$dir" -Destination "App\$dir"
    }
    Confirm-Assets
    New-Item -ItemType Directory Snap.Hutao.Data,App/OfflineContentDelivery | Out-Null
    $markers = @('Snap.Hutao.Data/marker.txt','App/OfflineContentDelivery/marker.txt','App/BundledImages/marker.txt','App/BundledMetadata/marker.txt')
    $token = [guid]::NewGuid().ToString()
    foreach ($path in $markers) { Set-Content -Encoding ascii -LiteralPath $path -Value $token }
    & "$PSScriptRoot/Test-FrameRateUI.ps1" -Mode Previous
    if (!(Test-Path 'Snap.Hutao.Data/Userdata.db')) { throw 'Previous profile not initialized' }
    $startupHash = (Get-FileHash -LiteralPath 'Snap.Hutao.Data/settings.json').Hash
    $profileHash = (Get-FileHash -LiteralPath 'Snap.Hutao.Data/Userdata.db').Hash
    New-LocalSyncFixture $work
}
$checkedBefore = Test-Path 'App/.local-components-checked'
$selection = cmd.exe /d /c 'Update-Portable.cmd -CheckOnly -NonInteractive' | Out-String
$expected = "$prefix/Snap.Hutao.Remastered-0.2.14.261231-Portable-$Mode-win-x64.zip"
if ($LASTEXITCODE -or !$selection.Contains($expected)) { throw "Expected $Mode from $tag. $selection" }
Write-Output "::notice::Selected $expected"
if ((Test-Path 'App/.local-components-checked') -ne $checkedBefore) { throw 'A read-only update check must not migrate files' }
$install = cmd.exe /d /c 'Update-Portable.cmd -NonInteractive -NoLaunch' | Out-String
if ($LASTEXITCODE -or !(Test-Path 'App/Snap.Hutao.Remastered.exe')) {
    throw "Installation failed. $(($install -split '[\r\n]+' | Select-Object -Last 10) -join ' ')"
}
if ($Mode -eq 'Full') {
    if (Test-Path 'App/OfflineContentDelivery') { throw 'Unexpected legacy components on fresh install' }
    if (!(Test-Path 'App/.local-components-checked')) { throw 'Local check did not finish' }
    New-Item -ItemType Directory -Force Snap.Hutao.Data | Out-Null
    Set-Content -Encoding ascii -LiteralPath 'Snap.Hutao.Data/marker.txt' -Value 'clean'
    Write-Output '::notice::Full install finished without any previous installation or legacy files'
} else {
    Confirm-LocalSyncFixture $work
    Assert-FileHash 'Snap.Hutao.Data/Userdata.db' $profileHash
    Assert-FileHash 'Snap.Hutao.Data/settings.json' $startupHash
    Write-Output '::notice::Preserved settings.json including previous administrator opt-out'
    Write-Output '::notice::0.2.13 updater preserved the exact profile database and recovered the inert fixtures'
}
if ((Get-Content portable-version.txt -Raw).Trim() -ne '0.2.14.261231') { throw 'Installed version mismatch' }
Assert-FileHash 'App/Snap.Hutao.Remastered.exe' $AppHash
Assert-FileHash 'Snap.Hutao.Portable.exe' $LauncherHash
Assert-FileHash 'App/resources.pri' $ResourceHash
Assert-FileHash 'Update-Portable.cmd' $scriptHash
foreach ($binary in 'App/Snap.Hutao.Remastered.exe','Snap.Hutao.Portable.exe') {
    if ((Get-Item -LiteralPath $binary).VersionInfo.ProductVersion -ne '0.2.14.261231') { throw "Wrong product version for $binary" }
}
Confirm-Assets
Assert-FileHash 'App/FpsUnlocker/Snap.Hutao.FpsUnlocker.exe' 'c868299dce4989d453ff574cd45863b2f47eff335c22c7a9a5c607abaefd7e4b'
Assert-FileHash 'App/FpsUnlocker/UnlockerStub.dll' 'cc0f0dd8c9c6e331af69c8bfe59f7d060dc11d8aa75eb77974a6e408a180b17e'
Assert-FileHash 'App/FpsUnlocker/LICENSE-genshin-fps-unlock.txt' '73c11c87979300e8d4197e2604b090f97d2eaa55a1030d2b825b80101fc94dca'
if ($Mode -eq 'Update') {
    foreach ($path in $markers) {
        if ((Get-Content -LiteralPath $path -Raw).Trim() -ne $token) { throw "Lost data in $path" }
    }
    Write-Output '::notice::Confirmed user data, local directory, image and metadata markers after 0.2.13 upgrade'
}
$result = cmd.exe /d /c 'Update-Portable.cmd -CheckOnly -NonInteractive' | Out-String
if ($LASTEXITCODE -or $result.Contains('.zip') -or !$result.Contains($tag)) { throw 'Current version check failed' }
Write-Output "::notice::$Mode verified the application, launcher, script, standalone component, offline resources and current version"
