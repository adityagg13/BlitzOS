#requires -Version 5.1
<#
    BlitzOS rebrand engine.

    Works on the working copy in  <Root>\blitz  (a copy of AtlasOS v0.4.1).
    Applies, in order:
      1. text rebrand   Atlas -> Blitz, atlas -> blitz
      2. file/folder rename (deepest first)
      3. playbook.conf rewrite (identity, links, new UniqueId)
      4. brand asset injection (icon, avatar, wallpapers, OEM logo)
      5. shortcut (.url) rewrite
      6. verification report

    The pristine copy in <Root>\atlas-src is never touched.
#>
param(
    [string]$Root = (Split-Path -Parent $PSScriptRoot),
    [string]$Discord = 'https://discord.gg/gtjEQ3BHav',
    [string]$YouTube = 'https://youtube.com/@developerruntime',
    [string]$Instagram = 'https://www.instagram.com/aditya.gg13',
    [string]$GitHub = 'https://github.com/adityagg13/BlitzOS',
    [string]$Version = '1.0.0'
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$src = Join-Path $Root 'blitz'
$pb  = Join-Path $src 'src\playbook'
if (!(Test-Path (Join-Path $pb 'playbook.conf'))) { throw "playbook.conf not found under $pb" }

function Say([string]$m) { Write-Host "  $m" }
function Head([string]$m) { Write-Host "`n$m" -ForegroundColor Cyan }

$textExts = @('*.ps1','*.psm1','*.psd1','*.cmd','*.bat','*.yml','*.yaml','*.xml',
              '*.theme','*.url','*.conf','*.reg','*.json','*.md','*.txt','*.inf','*.ini','*.csv')

# ------------------------------------------------------------------ 1. text
Head '1/6  Rewriting text'
$files   = Get-ChildItem $src -Recurse -File -Include $textExts -Force
$changed = 0

foreach ($f in $files) {
    $bytes  = [System.IO.File]::ReadAllBytes($f.FullName)
    if ($bytes.Length -eq 0) { continue }
    if ([Array]::IndexOf($bytes, [byte]0) -ge 0) { continue }   # skip binary-ish

    $hasBom = ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF)
    $stripped = $bytes
    if ($hasBom) {
        $stripped = [byte[]]::new($bytes.Length - 3)
        [Array]::Copy($bytes, 3, $stripped, 0, $stripped.Length)
    }

    $text = [System.Text.Encoding]::UTF8.GetString($stripped)
    if ($text -notmatch 'Atlas|atlas') { continue }

    $new = $text -creplace 'Atlas', 'Blitz' -creplace 'atlas', 'blitz'
    $enc = [System.Text.UTF8Encoding]::new($hasBom)
    [System.IO.File]::WriteAllText($f.FullName, $new, $enc)
    $changed++
}
Say "rewrote $changed file(s)"

# 1b. UTF-16 text files (Task Scheduler XML exports and friends)
$utf16 = 0
foreach ($f in Get-ChildItem $src -Recurse -File -Include $textExts -Force) {
    $b = [System.IO.File]::ReadAllBytes($f.FullName)
    if ($b.Length -eq 0) { continue }
    if ([Array]::IndexOf($b, [byte]0) -lt 0) { continue }
    $t = [System.Text.Encoding]::Unicode.GetString($b)
    if ($t -notmatch 'Atlas|atlas') { continue }
    $n = $t -creplace 'Atlas', 'Blitz' -creplace 'atlas', 'blitz'
    [System.IO.File]::WriteAllText($f.FullName, $n, [System.Text.UnicodeEncoding]::new($false, $true))
    $utf16++
}
Say "rewrote $utf16 UTF-16 file(s)"

# ------------------------------------------------------------------ 2. rename
Head '2/6  Renaming files and folders'
$items = Get-ChildItem $src -Recurse -Force | Sort-Object { $_.FullName.Length } -Descending
$renamed = 0
foreach ($i in $items) {
    if ($i.Name -cmatch 'Atlas|atlas') {
        $newName = $i.Name -creplace 'Atlas', 'Blitz' -creplace 'atlas', 'blitz'
        Rename-Item -LiteralPath $i.FullName -NewName $newName -Force
        $renamed++
    }
}
Say "renamed $renamed item(s)"

# rename does not touch file contents; the PS module path pointer is content-only
$psPathFile = Join-Path $src '.blitzPsModulesPath'
if (Test-Path $psPathFile) {
    [System.IO.File]::WriteAllText($psPathFile, 'src\playbook\Executables\BlitzModules\Scripts\Modules', [System.Text.UTF8Encoding]::new($false))
    Say 'patched .blitzPsModulesPath'
}

# ------------------------------------------------------------------ 2b. theme names
Head '2b/6  Dropping upstream version numbers from theme names'
$wpMap = [ordered]@{
    'blitz-v0.4.x-dark'  = 'blitz-dark'
    'blitz-v0.4.x-light' = 'blitz-light'
    'blitz-v0.3.x-dark'  = 'blitz-rings-dark'
    'blitz-v0.3.x-light' = 'blitz-rings-light'
}

$renamedThemes = 0
$themeItems = Get-ChildItem $src -Recurse -Force | Sort-Object { $_.FullName.Length } -Descending
foreach ($i in $themeItems) {
    $newName = $i.Name
    foreach ($k in $wpMap.Keys) {
        if ($newName -clike "$k*") { $newName = $newName -replace [regex]::Escape($k), $wpMap[$k]; break }
    }
    if ($newName -ne $i.Name) {
        Rename-Item -LiteralPath $i.FullName -NewName $newName -Force
        $renamedThemes++
    }
}
Say "renamed $renamedThemes item(s)"

$rewrittenThemes = 0
foreach ($f in Get-ChildItem $src -Recurse -File -Include $textExts -Force) {
    $bytes = [System.IO.File]::ReadAllBytes($f.FullName)
    if ($bytes.Length -eq 0) { continue }
    if ([Array]::IndexOf($bytes, [byte]0) -ge 0) { continue }
    $t = [System.Text.Encoding]::UTF8.GetString($bytes)
    $n = $t
    foreach ($k in $wpMap.Keys) { $n = $n -replace [regex]::Escape($k), $wpMap[$k] }
    $n = $n -replace 'Blitz v0\.4\.x Dark',  'Blitz Dark'
    $n = $n -replace 'Blitz v0\.4\.x Light', 'Blitz Light'
    $n = $n -replace 'Blitz v0\.3\.x Dark',  'Blitz Rings Dark'
    $n = $n -replace 'Blitz v0\.3\.x Light', 'Blitz Rings Light'
    if ($n -ne $t) {
        [System.IO.File]::WriteAllText($f.FullName, $n, [System.Text.UTF8Encoding]::new($false))
        $rewrittenThemes++
    }
}
Say "updated $rewrittenThemes file(s) referencing them"

# ------------------------------------------------------------------ 3. manifest
Head '3/6  Rebuilding playbook.conf'
$confPath = Join-Path $pb 'playbook.conf'
$conf = [System.IO.File]::ReadAllText($confPath)
$conf = $conf.TrimStart([char]0xFEFF)

# deterministic per version: rebuilding the same version keeps the same identity
$md5 = [System.Security.Cryptography.MD5]::Create()
$hash = $md5.ComputeHash([System.Text.Encoding]::UTF8.GetBytes("BlitzOS $Version"))
$guid = ([guid]::new([byte[]]$hash)).ToString().ToUpper()

$desc = @'

BlitzOS is a fast, private and lightweight Windows build.

Everything unneeded is removed, everything useful stays. BlitzOS keeps your apps,
your games and your drivers working while cutting the background noise.

Supported: Windows 10 22H2 and Windows 11 24H2.

'@ -replace "`r`n", "`n"

$repl = @{
    '(?s)<Title>.*?</Title>'               = "<Title>BLITZ OS Playbook v$Version</Title>"
    '(?s)<ShortDescription>.*?</ShortDescription>' = '<ShortDescription>BLITZ OS - a fast, private Windows build for 10 and 11</ShortDescription>'
    '(?s)<Description>.*?</Description>'   = "<Description><![CDATA[$desc]]></Description>"
    '(?s)<Details>.*?</Details>'           = '<Details>BlitzOS removes telemetry, bloatware and background noise from Windows and keeps the machine fast, quiet and usable.</Details>'
    '(?s)<ProgressText>.*?</ProgressText>' = '<ProgressText><![CDATA[BlitzOS is configuring Windows now. Do not close this window - the machine may restart while it works.]]></ProgressText>'
    '(?s)<Version>.*?</Version>'           = "<Version>$Version</Version>"
    '(?s)<UniqueId>.*?</UniqueId>'         = "<UniqueId>$guid</UniqueId>"
    '(?s)<DonateLink>.*?</DonateLink>'     = '<DonateLink></DonateLink>'
}
foreach ($k in $repl.Keys) { $conf = [regex]::Replace($conf, $k, $repl[$k]) }

# no website or install guide: drop those manifest entries entirely
foreach ($el in 'InstallGuide', 'Git', 'Website') {
    $conf = [regex]::Replace($conf, "\s*<$el>.*?</$el>", '')
}

# every "Learn more" link -> the community server (only public link we have)
$conf = [regex]::Replace($conf, 'Link="[^"]*"', "Link=`"$Discord`"")

[System.IO.File]::WriteAllText($confPath, $conf, [System.Text.UTF8Encoding]::new($false))
Say "title   BLITZ OS Playbook v$Version"
Say "unique  $guid"

# sanity: parses as XML?
$x = [xml]$conf
Say "xml ok  name=$($x.Playbook.Name)  builds=$(($x.Playbook.SupportedBuilds.string) -join ',')"

# ------------------------------------------------------------------ 4. assets
Head '4/6  Injecting brand assets'
$brand = Join-Path $Root 'branding'
$wpDir = Join-Path $brand 'wallpapers'
$exec  = Join-Path $pb 'Executables'

Copy-Item (Join-Path $brand 'logo-512.png') (Join-Path $pb 'playbook.png') -Force
Say 'playbook.png      <- logo-512'

$avatarDst = Get-ChildItem $exec -Filter 'user.png' -File | Select-Object -First 1
if ($avatarDst) { Copy-Item (Join-Path $brand 'avatar.png') $avatarDst.FullName -Force; Say 'user.png          <- avatar' }

$wpDst = Get-ChildItem $pb -Recurse -Directory -Filter 'Wallpapers' | Select-Object -First 1
if (!$wpDst) { throw 'Wallpapers folder not found in playbook' }
$brandWp = @(Get-ChildItem $wpDir -File -Filter *.png | Select-Object -ExpandProperty Name)
foreach ($stale in Get-ChildItem $wpDst.FullName -File | Where-Object { $_.Name -notin $brandWp }) {
    Remove-Item $stale.FullName -Force
}
foreach ($w in Get-ChildItem $wpDir -File -Filter *.png) {
    Copy-Item $w.FullName (Join-Path $wpDst.FullName $w.Name) -Force
}
Say ("wallpapers        <- " + (Get-ChildItem $wpDst.FullName -File).Count + " files in " + $wpDst.Name)

# OEM logo (System > About shows this) - 120x120 24bpp BMP
$oemBmpPath = Join-Path $brand 'oemlogo.bmp'
$icon = [System.Drawing.Image]::FromFile((Join-Path $brand 'logo-512.png'))
$oem = [System.Drawing.Bitmap]::new(120, 120, [System.Drawing.Imaging.PixelFormat]::Format24bppRgb)
$og  = [System.Drawing.Graphics]::FromImage($oem)
$og.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$og.Clear([System.Drawing.Color]::Black)
$og.DrawImage($icon, 0, 0, 120, 120)
$og.Dispose(); $icon.Dispose()
$oem.Save($oemBmpPath, [System.Drawing.Imaging.ImageFormat]::Bmp)
$oem.Dispose()
Copy-Item $oemBmpPath (Join-Path $wpDst.Parent.FullName 'oemlogo.bmp') -Force
Say 'oemlogo.bmp       <- 120x120'

$folderIco = Join-Path $brand 'blitz-folder.ico'
$icoDst = Join-Path $wpDst.Parent.FullName 'Other\blitz-folder.ico'
if ((Test-Path $folderIco) -and (Test-Path $icoDst)) {
    Copy-Item $folderIco $icoDst -Force
    Say 'blitz-folder.ico  <- brand folder icon'
} else {
    Say 'WARNING: folder icon not replaced'
}

# ------------------------------------------------------------------ 5. oem yml + urls
Head '5/6  OEM information and shortcuts'

$oemYml = Join-Path $pb 'Configuration\tweaks\misc\config-oem-information.yml'
if (Test-Path $oemYml) {
    $y = [System.IO.File]::ReadAllText($oemYml)

    if ($y -notmatch 'oemlogo') {
        $logoBlock = @"

  - !registryValue:
    path: 'HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\OEMInformation'
    value: 'Logo'
    data: '%windir%\BlitzModules\oemlogo.bmp'
    type: REG_EXPAND_SZ
"@
        $y = $y.TrimEnd() + "`r`n" + $logoBlock + "`r`n"
    }

    $y = $y -replace "data: 'Blitz Team'", "data: 'BlitzOS'"
    $y = $y -replace "data: 'https://discord\.blitzos\.net'", "data: '$Discord'"
    $y = $y -replace "data: 'https://github\.com/Blitz-OS/Blitz'", "data: '$Discord'"

    # SupportPhone held the old repo URL - drop the whole entry
    $y = [regex]::Replace($y, "(?s)\s*-\s*!registryValue:\s*\r?\n\s*path:\s*'[^']*'\s*\r?\n\s*value:\s*'SupportPhone'\s*\r?\n\s*data:\s*[^\r\n]*\r?\n\s*type:\s*REG_SZ", '')

    [System.IO.File]::WriteAllText($oemYml, $y, [System.Text.UTF8Encoding]::new($true))
    Say 'oem info          <- BlitzOS + logo + Discord support link'
}

# remove every shipped link shortcut that points at a site or repo we do not run
$staleLink = 'docs\.blitzos\.net|blitzos\.(?:dev|net)|github\.com/blitzos|github\.com/Blitz-OS/Blitz(?![-\w])'
$removedUrls = 0
foreach ($u in Get-ChildItem $src -Recurse -File -Filter '*.url' -Force) {
    $body = [System.IO.File]::ReadAllText($u.FullName)
    if ($body -match $staleLink) {
        Remove-Item $u.FullName -Force
        Say ('removed link      ' + (Split-Path -Leaf $u.FullName))
        $removedUrls++
    }
}
Say "removed $removedUrls stale shortcut(s)"

# multichoice is Zusier's GPL tool; keep its real upstream source for attribution
$ack = Get-ChildItem $pb -Recurse -File -Filter 'Blitz Utilities (Zusier).url' | Select-Object -First 1
if ($ack) {
    $body = "[InternetShortcut]`r`nURL=https://github.com/Atlas-OS/Atlas-Utilities`r`n"
    [System.IO.File]::WriteAllText($ack.FullName, $body, [System.Text.ASCIIEncoding]::new())
    Say 'shortcut          Blitz Utilities (Zusier).url -> upstream source'
}

$desktop = Get-ChildItem $pb -Recurse -Directory -Filter '*Desktop' | Select-Object -First 1
if ($desktop) {
    $urlMap = [ordered]@{
        'Discord'   = $Discord
        'YouTube'   = $YouTube
        'Instagram' = $Instagram
        'GitHub'    = $GitHub
    }
    foreach ($k in $urlMap.Keys) {
        $p = Join-Path $desktop.FullName "Blitz $k.url"
        $body = "[InternetShortcut]`r`nURL=$($urlMap[$k])`r`n"
        [System.IO.File]::WriteAllText($p, $body, [System.Text.ASCIIEncoding]::new())
        Say ("shortcut          " + (Split-Path -Leaf $p) + " -> " + $urlMap[$k])
    }
}

# ------------------------------------------------------------------ 5b. dead links
Head '5b/6 Cleaning dead links'

# the source readme is upstream's; replace it with ours (no dead CDN/banner links)
$srcReadme = Join-Path $src 'README.md'
if (Test-Path $srcReadme) {
    $readme = @"
# BlitzOS - playbook source

Rebranded build of the upstream v0.4.1 playbook (see ``../NOTICE``). Everything
that gets packaged is in ``src/playbook``; ``src/release-zip`` holds the extras
that ship next to it.

- Build: ``.\build.ps1`` from the repository root
- Identity: BlitzOS 1.0.0 - builds 19045 (Windows 10 22H2) and 26100 (Windows 11 24H2)
- Community: $Discord
- Video: $YouTube
- Instagram: $Instagram
- Source: $GitHub

GPL-3.0. See ``../LICENSE`` and ``../NOTICE`` in the repository root.
"@ -replace "`r`n", "`n"
    [System.IO.File]::WriteAllText($srcReadme, $readme, [System.Text.UTF8Encoding]::new($false))
    Say 'source readme     <- rewritten'
}

# ko-fi account in the upstream funding file does not exist for us
$funding = Join-Path $src 'FUNDING.yml'
if (Test-Path $funding) { Remove-Item $funding -Force; Say 'removed           FUNDING.yml' }

# binary-source verification file: point the hashes back at the real upstream repo
$modsReadme = Join-Path $pb 'Executables\BlitzModules\README.md'
if (Test-Path $modsReadme) {
    $r = [System.IO.File]::ReadAllText($modsReadme)
    $r = $r -replace 'https://github\.com/Blitz-OS/Blitz-Utilities', 'https://github.com/Atlas-OS/Atlas-Utilities'
    $r = $r -replace 'https://github\.com/Blitz-OS/utilities', 'https://github.com/Atlas-OS/utilities'
    [System.IO.File]::WriteAllText($modsReadme, $r, [System.Text.UTF8Encoding]::new($false))
    Say 'binary hashes     <- upstream source restored'
}

# the NVIDIA helper told people to read a doc shortcut we no longer ship
foreach ($c in Get-ChildItem $pb -Recurse -File -Include *.cmd,*.bat -Force) {
    $t = [System.IO.File]::ReadAllText($c.FullName)
    if ($t -notmatch "Must Read First") { continue }
    $t = $t -replace "See 'Must Read First' for more info\.", "Questions? Ask in the BlitzOS Discord: $Discord"
    [System.IO.File]::WriteAllText($c.FullName, $t, [System.Text.UTF8Encoding]::new($false))
    Say ('patched           ' + (Split-Path -Leaf $c.FullName))
}

$legacyPattern = 'https://docs\.blitzos\.net[^\s"''<>\)]*|https://(?:www\.)?blitzos\.(?:dev|net)[^\s"''<>\)]*|https://github\.com/blitzos[^\s"''<>\)]*|https://github\.com/Blitz-OS/Blitz(?![-\w])[^\s"''<>\)]*|https://discord\.gg/blitzos'
$dead = 0
foreach ($f in Get-ChildItem $src -Recurse -File -Include $textExts -Force) {
    $bytes = [System.IO.File]::ReadAllBytes($f.FullName)
    if ($bytes.Length -eq 0) { continue }
    if ([Array]::IndexOf($bytes, [byte]0) -ge 0) { continue }
    $h = [System.Text.Encoding]::UTF8.GetString($bytes)
    if ($h -notmatch $legacyPattern) { continue }
    $n = [regex]::Replace($h, $legacyPattern, $Discord)
    [System.IO.File]::WriteAllText($f.FullName, $n, [System.Text.UTF8Encoding]::new($false))
    $dead++
}
Say "rewrote $dead file(s) pointing at a dead site"

# .lnk files are binary: the old AUMID/metadata survives text rewriting
$lnkFixed = 0
$latin1 = [System.Text.Encoding]::GetEncoding(28591)
foreach ($l in Get-ChildItem $pb -Recurse -File -Filter *.lnk -Force) {
    $bytes = [System.IO.File]::ReadAllBytes($l.FullName)
    if ($bytes.Length -eq 0) { continue }
    $t = $latin1.GetString($bytes)
    if ($t -notmatch '(?i)atlas') { continue }
    $n = $t -replace 'win11-atlas', 'blitzos-app' -replace 'win10-atlas', 'blitzos-app' -replace 'Atlas', 'Blitz' -replace 'atlas', 'blitz'
    [System.IO.File]::WriteAllBytes($l.FullName, $latin1.GetBytes($n))
    $lnkFixed++
}
Say "patched $lnkFixed .lnk file(s)"

# ------------------------------------------------------------------ 6. verify
Head '6/6  Verification'
$left = Get-ChildItem $src -Recurse -File -Include $textExts -Force |
        Select-String -Pattern 'Atlas(?!OS 0\.4\.1)|atlas' -CaseSensitive -List |
        Where-Object { $_.Path -notmatch 'BlitzModules\\(README\.md|Acknowledgements)' }
if ($left) {
    Say "WARNING: $($left.Count) file(s) still reference Atlas:"
    $left | ForEach-Object { Say ('   ' + $_.Path.Replace($src + '\','')) }
} else {
    Say 'clean: no Atlas references left'
}

$dead = Get-ChildItem $src -Recurse -File -Include $textExts -Force |
        Select-String -Pattern 'https?://[^\s"''<>\)]*blitzos\.(?:dev|net)|github\.com/blitzos|github\.com/Blitz-OS/Blitz(?![-\w])|discord\.gg/blitzos' -List |
        Where-Object { $_.Path -notmatch 'BlitzModules\\(README\.md|Acknowledgements)' }
if ($dead) {
    Say "WARNING: $($dead.Count) file(s) still point at a placeholder link:"
    $dead | ForEach-Object { Say ('   ' + $_.Path.Replace($src + '\','')) }
} else {
    Say 'clean: no placeholder links left'
}

$bc = ([xml][System.IO.File]::ReadAllText($confPath)).Playbook
Say "name=$($bc.Name) user=$($bc.Username) version=$($bc.Version) builds=$(($bc.SupportedBuilds.string) -join ',')"

Write-Host "`nRebrand complete." -ForegroundColor Green
