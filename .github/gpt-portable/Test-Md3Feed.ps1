$ErrorActionPreference = 'Stop'
$RepoFull = 'QGhappycc/Snap.Hutao.Remastered-GPTRefrash'
$text = [IO.File]::ReadAllText("$PSScriptRoot/Update-Portable.cmd")
$first = $text.IndexOf('function Select-Md3Release')
$last = $text.IndexOf('function Get-LatestReleaseInfo')
. ([scriptblock]::Create($text.Substring($first, $last-$first)))

function New-TestRelease([string]$Version) {
    [pscustomobject]@{
        tag_name="v$Version"; draft=$false; prerelease=$false
        html_url="https://github.com/$RepoFull/releases/tag/v$Version"
        assets=@(
            @{name="Snap.Hutao.Remastered-$Version-Portable-Full-win-x64.zip";state='uploaded';size=999}
            @{name='SHA256SUMS.txt';state='uploaded';size=222}
        )
    }
}
$stable=New-TestRelease '0.2.99.261231'
$md3=New-TestRelease '2.0.200.261231'
$next=New-TestRelease '2.0.201.270101'
$draft=New-TestRelease '2.0.205.270105'
$draft.draft=$true
$preview=New-TestRelease '2.0.204.270104'
$preview.prerelease=$true
$missing=New-TestRelease '2.0.203.270103'
$missing.assets=$missing.assets[0]
$wrong=New-TestRelease '2.0.202.270102'
$wrong.html_url=$stable.html_url
$invalid=@($stable,$draft,$preview,$missing,$wrong,(New-TestRelease '2.0.222.261232'),(New-TestRelease '2.0.300.270101'))
$blocked=$false
try { $null=Select-Md3Release $invalid } catch { $blocked=$true }
if (!$blocked) { throw 'Invalid packages offered' }
$selected=Select-Md3Release ($invalid+@($next,$md3))
if ($selected.Version -ne '2.0.201.270101') { throw 'Incorrect channel or ordering' }
Write-Output 'MD3 updater isolation passed'
