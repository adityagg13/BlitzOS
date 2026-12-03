#requires -Version 5.1
<#
    BlitzOS one-shot build.

      .\build.ps1          rebuild from the existing blitz/ working copy
      .\build.ps1 -Fresh   reset blitz/ from upstream-src/ first

    Steps: assets -> rebrand -> package -> copy to dist\
#>
param(
    [switch]$Fresh,
    [string]$Version = '1.0.0'
)

$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot

function Step([string]$m) { Write-Host "`n=== $m ===" -ForegroundColor Cyan }

# 0. upstream source + working copy
$upstreamSrc = "$root\upstream-src"
if (!(Test-Path "$upstreamSrc\src\playbook\playbook.conf")) {
    Step 'Fetching upstream 0.4.1 source'
    $notice = Join-Path $root 'NOTICE'
    if (!(Test-Path $notice)) { throw 'NOTICE not found; cannot determine the upstream source.' }
    $m = [regex]::Match([System.IO.File]::ReadAllText($notice), 'https://github\.com/[^/\s]+/[^/\s\),]+')
    if (!$m.Success) { throw 'Could not read the upstream repository from NOTICE.' }
    $archive = "$($m.Value)/archive/refs/tags/0.4.1.zip"
    $zip = "$root\upstream-0.4.1.zip"
    if (!(Test-Path $zip)) {
        & curl.exe -L --retry 3 -sS -o $zip $archive
        if ($LASTEXITCODE -ne 0) { throw 'Could not download the upstream 0.4.1 source' }
    }
    & tar.exe -xf $zip -C $root
    $extracted = Get-ChildItem $root -Directory | Where-Object { $_.Name -like '*-0.4.1' } | Select-Object -First 1
    if ($extracted) { Rename-Item $extracted.FullName $upstreamSrc -Force }
    Write-Host '  upstream-src/ ready'
}

if ($Fresh -or !(Test-Path "$root\blitz\src\playbook\playbook.conf")) {
    Step 'Resetting working copy from upstream-src'
    if (Test-Path "$root\blitz") { Remove-Item "$root\blitz" -Recurse -Force }
    Copy-Item $upstreamSrc "$root\blitz" -Recurse -Force
    Write-Host '  blitz/ reset'
}

if (!(Test-Path "$root\blitz\src\playbook\playbook.conf")) {
    throw "Working copy missing. Run with -Fresh to create it from upstream-src/."
}

# 1. brand assets
Step 'Generating brand assets'
& "$root\tools\make-assets.ps1" -Root $root

# 2. rebrand
Step 'Applying BlitzOS identity'
& "$root\tools\rebrand.ps1" -Root $root -Version $Version

# 3. package
Step 'Packaging playbook'
$pb = "$root\blitz\src\playbook"
$out = "BlitzOS_v$Version.apbx"
Get-ChildItem $pb -Filter '*.apbx' -File | Remove-Item -Force -EA 0
Push-Location $pb
try {
    & powershell -nop -ep bypass -c "& '..\dependencies\local-build.ps1' -FileName 'BlitzOS_v$Version' -ReplaceOldPlaybook -DontOpenPbLocation"
} finally {
    Pop-Location
}

# 4. publish
Step 'Publishing to dist'
New-Item -ItemType Directory -Force -Path "$root\dist" | Out-Null
Copy-Item "$pb\$out" "$root\dist\$out" -Force
$f = Get-Item "$root\dist\$out"
Write-Host ("  dist\{0}  ({1:N1} MB)" -f $out, ($f.Length / 1MB)) -ForegroundColor Green
