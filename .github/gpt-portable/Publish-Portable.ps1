# Manual finalization only. CI creates drafts and cannot implicitly promote MD3.
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][long]$DraftId,
    [Parameter(Mandatory)][ValidatePattern('^[a-f0-9]{40}$')][string]$Commit,
    [Parameter(Mandatory)][string]$NotesFile,
    [Parameter(Mandatory)][hashtable]$Headers
)
$ErrorActionPreference = 'Stop'
$repo = 'QGhappycc/Snap.Hutao.Remastered-GPTRefrash'
$api = "https://api.github.com/repos/$repo/releases"
$source = Get-Content -LiteralPath "$PSScriptRoot/build.py" -Raw
$channel = [regex]::Match($source, "(?m)^channel = '(original|md3)'").Groups[1].Value
$version = [regex]::Match($source, "(?m)^version = '([0-9.]+)'").Groups[1].Value
$rules = @{ original='^0\.2\.[0-9]+\.[0-9]{6}$'; md3='^2\.0\.2[0-9]{2}\.[0-9]{6}$' }
if (!$channel -or $version -cnotmatch $rules[$channel]) { throw 'Invalid channel or version' }
$null = [datetime]::ParseExact($version.Substring($version.Length-6), 'yyMMdd', [cultureinfo]::InvariantCulture)
$tag = "v$version"
$body = [IO.File]::ReadAllText((Resolve-Path -LiteralPath $NotesFile).Path)
if (!$body.Trim() -or $body -match 'YYMMDD|0\.2\.x|2\.0\.2xx') { throw 'Expected user-facing release notes' }
$prior = Invoke-RestMethod "$api/latest" -Headers $Headers
if ($prior.tag_name -cnotmatch '^v0\.2\.[0-9]+\.[0-9]{6}$') { throw 'Check the default release first' }
if ($channel -eq 'original' -and [version]$version -le [version]$prior.tag_name.Substring(1)) { throw 'Original release must advance' }
$draft = Invoke-RestMethod "$api/$DraftId" -Headers $Headers
if (!$draft.draft -or $draft.prerelease -or $draft.target_commitish -cne $Commit -or $draft.tag_name -cne $tag) { throw 'Unexpected draft' }
$expected = @("Snap.Hutao.Remastered-$version-Portable-Full-win-x64.zip","Snap.Hutao.Remastered-$version-Portable-Update-win-x64.zip",'Update-Portable.cmd','SHA256SUMS.txt')
if ($draft.assets.Count -ne 4 -or (Compare-Object -CaseSensitive $expected $draft.assets.name)) { throw 'Unexpected assets' }
foreach ($asset in $draft.assets) {
    if ($asset.state -ne 'uploaded' -or $asset.size -le 0 -or $asset.digest -cnotmatch '^sha256:[a-f0-9]{64}$') { throw "Invalid asset $($asset.name)" }
}
$primary = if ($channel -eq 'original') { 'true' } else { 'false' }
if ($PSCmdlet.ShouldProcess("$repo $tag", "Publish with make_latest=$primary")) {
    # Supply the tag explicitly when converting a draft. GitHub may otherwise generate an untagged name.
    $data = @{
        tag_name=$tag
        target_commitish=$Commit
        name=$draft.name
        draft=$false
        prerelease=$false
        make_latest=$primary
        body=$body
    } | ConvertTo-Json
    $published = Invoke-RestMethod "$api/$DraftId" -Method Patch -ContentType 'application/json; charset=utf-8' -Body ([Text.Encoding]::UTF8.GetBytes($data)) -Headers $Headers
    $latest = Invoke-RestMethod "$api/latest" -Headers $Headers
    $expectedLatest = if ($channel -eq 'original') { $published.id } else { $prior.id }
    if ($published.id -ne $DraftId -or $published.draft -or $published.prerelease -or $published.tag_name -cne $tag -or
        $published.name -cne $draft.name -or $published.target_commitish -cne $Commit -or $published.assets.Count -ne 4 -or
        $latest.id -ne $expectedLatest) { throw 'Verify release state before retrying' }
    [pscustomobject]@{ Release=$published.html_url; Latest=$latest.tag_name; Assets=$published.assets.Count }
}
