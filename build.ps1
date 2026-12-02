#requires -Version 5.1
<#
    BlitzOS one-shot build.

      .\build.ps1          rebuild from the existing blitz/ working copy
      .\build.ps1 -Fresh   reset blitz/ from atlas-src/ first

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
$atlasSrc = "$root\atlas-src"
if (!(Test-Path "$atlasSrc\src\playbook\playbook.conf")) {
    Step 'Fetching AtlasOS 0.4.1 source'
    $zip = "$root\atlas-0.4.1.zip"
    if (!(Test-Path $zip)) {
        & curl.exe -L --retry 3 -sS -o $zip 'https://github.com/Atlas-OS/Atlas/archive/refs/tags/0.4.1.zip'
        if ($LASTEXITCODE -ne 0) { throw 'Could not download AtlasOS 0.4.1' }
    }
    & tar.exe -xf $zip -C $root
    if (Test-Path "$root\Atlas-0.4.1") { Rename-Item "$root\Atlas-0.4.1" $atlasSrc -Force }
    Write-Host '  atlas-src/ ready'
}

if ($Fresh -or !(Test-Path "$root\blitz\src\playbook\playbook.conf")) {
    Step 'Resetting working copy from atlas-src'
    if (Test-Path "$root\blitz") { Remove-Item "$root\blitz" -Recurse -Force }
    Copy-Item $atlasSrc "$root\blitz" -Recurse -Force
    Write-Host '  blitz/ reset'
}

if (!(Test-Path "$root\blitz\src\playbook\playbook.conf")) {
    throw "Working copy missing. Run with -Fresh to create it from atlas-src/."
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
