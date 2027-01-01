# Use genuine, hash-pinned previous applications and their original updaters.
param(
    [Parameter(Mandatory)][string]$ArchiveHash, [Parameter(Mandatory)][string]$FullHash,
    [Parameter(Mandatory)][string]$AppHash, [Parameter(Mandatory)][string]$ResourceHash,
    [Parameter(Mandatory)][string]$LauncherHash, [Parameter(Mandatory)][string]$ScriptHash,
    [string]$DraftDirectory, [switch]$PreviousOnly
)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
trap { Write-Output "::error::$version line $($_.InvocationInfo.ScriptLineNumber) $($_.Exception.Message -replace '[\r\n]+',' ')"; exit 1 }
if ($env:GITHUB_ACTIONS -ne 'true' -or $env:RUNNER_ENVIRONMENT -ne 'github-hosted' -or !$env:RUNNER_TEMP) { throw 'Hosted runner required' }
. "$PSScriptRoot/../HomeTestProfile.ps1"
$catalog = Get-Content -LiteralPath "$PSScriptRoot/published.json" -Raw -Encoding UTF8 | ConvertFrom-Json
$root = Join-Path $env:RUNNER_TEMP 'Update from earlier releases'
$base = 'https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/download'
$latest = '0.2.15.270101'
$output = "Snap.Hutao.Remastered-$latest-Portable-Update-win-x64.zip"
$complete = "Snap.Hutao.Remastered-$latest-Portable-Full-win-x64.zip"
New-Item -ItemType Directory -Path $root | Out-Null
function Confirm-Hash([string]$File, [string]$Hash) {
    if ((Get-FileHash -LiteralPath $File -Algorithm SHA256).Hash -ne $Hash) { throw "Wrong checksum $File" }
}
function Fetch([string]$Address, [string]$File, [string]$Hash) {
    curl.exe -fsSL --retry 3 -o $File $Address
    if ($LASTEXITCODE) { throw "Cannot download $File" }
    Confirm-Hash $File $Hash
}
function Confirm-Resources {
    Confirm-Hash 'App/BundledImages/manifest.json' '8d3c341f3914839777e235fdb447304e460d9f9f485dda1cf84ad1a6c09580e2'
    Confirm-Hash 'App/BundledMetadata/CHS/GenshinMetadata.hutaobin' 'f331c69b2b6bf7c7a9b8915a57efaa46ab6f58b512c559dbca679ecddc495fb4'
}
# For pre-publication only, replay the API response and download calls against
# the four verified candidate assets. All version selection, validation, staging
# and installation logic belongs to the original updater. Live runs use it as-is.
function New-DraftReplay {
    $source = [IO.File]::ReadAllText("$work\Update-Portable.cmd")
    $index = $source.IndexOf("try {" + [Environment]::NewLine + '    $rawDir = ')
    if ($index -lt 0) { throw 'Updater entry point missing' }
    $fixture = @'
function Invoke-RestMethod {
    param([string]$Uri)
    if ($Uri -ne 'https://api.github.com/repositories/1508607949/releases/latest') { throw 'Wrong API address' }
    $files = foreach ($f in Get-ChildItem -LiteralPath $env:HUTAO_TEST_DRAFT -File) {
        [pscustomobject]@{name=$f.Name; size=$f.Length; state='uploaded'}
    }
    return [pscustomobject]@{tag_name='v0.2.15.270101'; html_url='https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/tag/v0.2.15.270101'; draft=$false; prerelease=$false; assets=$files}
}
function Invoke-FileDownload {
    param([string]$Url, [string]$Destination, [bool]$AllowResume)
    $file = [IO.Path]::GetFileName($Url)
    if ($Url -cne "https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/download/v0.2.15.270101/$file") { throw 'Wrong candidate address' }
    [IO.File]::Copy((Join-Path $env:HUTAO_TEST_DRAFT $file), $Destination, $true)
}
'@
    [IO.File]::WriteAllText("$work\Replay.cmd",$source.Insert($index,$fixture + [Environment]::NewLine),[Text.UTF8Encoding]::new($false))
}
$command = 'Update-Portable.cmd'
if ($DraftDirectory) {
    $env:HUTAO_TEST_DRAFT = (Resolve-Path $DraftDirectory).Path
    $pool = $env:HUTAO_TEST_DRAFT
    Confirm-Hash "$pool/$output" $ArchiveHash
    Confirm-Hash "$pool/$complete" $FullHash
    $command = 'Replay.cmd'
} else {
    $pool = $root
    Fetch "$base/v$latest/$output" "$pool/$output" $ArchiveHash
    Fetch "$base/v$latest/$complete" "$pool/$complete" $FullHash
}
# Reuse the same verified offline snapshot between cases, never another app.
7z.exe x -y "-o$root" "$pool/$complete" 'App/BundledImages/*' 'App/BundledMetadata/*' | Out-Null
if ($LASTEXITCODE) { throw 'Cannot extract verified offline resources' }
$tested = 0
foreach ($entry in $catalog.PSObject.Properties) {
    $version = $entry.Name
    if ($PreviousOnly -and $version -ne "0.2.14.261231") { continue }
    $work = Join-Path $root $version
    New-Item -ItemType Directory -Path $work | Out-Null
    Push-Location $work
    try {
        $previous = "Snap.Hutao.Remastered-$version-Portable-Update-win-x64.zip"
        Fetch "$base/v$version/$previous" 'previous.zip' $entry.Value.assets.$previous
        Fetch "$base/v$version/Update-Portable.cmd" 'standalone.cmd' $entry.Value.assets.'Update-Portable.cmd'
        7z.exe x -y previous.zip | Out-Null
        if ($LASTEXITCODE -or (Get-Content portable-version.txt -Raw).Trim() -ne $version) { throw 'Incorrect previous ZIP' }
        Confirm-Hash 'App/Snap.Hutao.Remastered.exe' $entry.Value.application
        Confirm-Hash 'Snap.Hutao.Portable.exe' $entry.Value.launcher
        Confirm-Hash 'Update-Portable.cmd' $entry.Value.assets.'Update-Portable.cmd'
        if ($DraftDirectory) { New-DraftReplay }
        $full = cmd.exe /d /c "$command -CheckOnly -NonInteractive" | Out-String
        if ($LASTEXITCODE -or !$full.Contains("$base/v$latest/$complete")) { throw 'Full selection failed' }
        foreach ($dir in 'BundledImages','BundledMetadata') {
            Move-Item -LiteralPath "$root\App\$dir" -Destination "App\$dir"
        }
        Confirm-Resources
        New-Item -ItemType Directory -Force -Path 'App/OfflineContentDelivery','Snap.Hutao.Data','_update_tmp' | Out-Null
        $markers = @('App/BundledImages/marker.txt','App/BundledMetadata/marker.txt','App/OfflineContentDelivery/marker.txt','Snap.Hutao.Data/marker.txt')
        $nonce = [guid]::NewGuid().ToString()
        foreach ($marker in $markers) { Set-Content -LiteralPath $marker -Value $nonce -Encoding ascii }
        $state = New-HomeTestProfile $version 'Default'
        [IO.File]::WriteAllText("$work\Snap.Hutao.Data\settings.json", ($state | ConvertTo-Json -Depth 6), [Text.UTF8Encoding]::new($false))
        $settingsHash = (Get-FileHash 'Snap.Hutao.Data/settings.json').Hash
        $check = cmd.exe /d /c "$command -CheckOnly -NonInteractive" | Out-String
        if ($LASTEXITCODE -or !$check.Contains("$base/v$latest/$output") -or (Test-Path 'App/.local-components-checked')) { throw 'Update selection failed' }
        if (!$DraftDirectory) { Copy-Item "$pool/$output" "_update_tmp/$output" }
        $install = cmd.exe /d /c "$command -NonInteractive -NoLaunch" | Out-String
        if ($LASTEXITCODE -or (Get-Content portable-version.txt -Raw).Trim() -ne $latest) { throw "Upgrade failed. $(($install -split '[\r\n]+' | Select-Object -Last 5) -join ' ')" }
        Confirm-Hash 'App/Snap.Hutao.Remastered.exe' $AppHash
        Confirm-Hash 'App/resources.pri' $ResourceHash
        Confirm-Hash 'Snap.Hutao.Portable.exe' $LauncherHash
        Confirm-Hash 'Update-Portable.cmd' $ScriptHash
        Confirm-Hash 'Snap.Hutao.Data/settings.json' $settingsHash
        Confirm-Resources
        foreach ($marker in $markers) {
            if ((Get-Content $marker -Raw).Trim() -ne $nonce) { throw "Lost $marker" }
        }
        & "$PSScriptRoot/../Test-HomeUI.ps1" -InstallRoot $work -Scenario Default -Origin $version
        if ($LASTEXITCODE) { throw 'Home check failed' }
        foreach ($dir in 'BundledImages','BundledMetadata') {
            Move-Item -LiteralPath "App\$dir" -Destination "$root\App\$dir"
        }
        $tested++
        Write-Output "::notice::$version verified both package URLs and updated to $latest with a clean Home, unchanged settings, local files and resources"
    } finally {
        Pop-Location
    }
}
$expectedCount = if ($PreviousOnly) { 1 } else { 12 }
if ($tested -ne $expectedCount) { throw "Expected $expectedCount preceding installations, saw $tested" }
