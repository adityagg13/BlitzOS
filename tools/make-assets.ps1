#requires -Version 5.1
<#
    BlitzOS asset generator
    Draws the whole brand kit with GDI+ so no external tooling is required.
    Output:
      branding\logo.svg, logo-512.png, logo-256.png, logo-128.png
      branding\avatar.png
      branding\wallpapers\*.png
      (copies into blitz\src\playbook\... are done by rebrand.ps1)
#>
param(
    [string]$Root = (Split-Path -Parent $PSScriptRoot)
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

# ---------------------------------------------------------------- palette
$C_BG1   = [System.Drawing.Color]::FromArgb(255,   6,   9,  14)   # near black
$C_BG2   = [System.Drawing.Color]::FromArgb(255,  14,  27,  46)   # deep navy
$C_BG3   = [System.Drawing.Color]::FromArgb(255,  10,  16,  26)
$C_CYAN  = [System.Drawing.Color]::FromArgb(255,   0, 229, 255)
$C_BLUE  = [System.Drawing.Color]::FromArgb(255,  46, 107, 255)
$C_WHITE = [System.Drawing.Color]::FromArgb(255, 255, 255, 255)
$C_LIGHT1= [System.Drawing.Color]::FromArgb(255, 236, 242, 249)
$C_LIGHT2= [System.Drawing.Color]::FromArgb(255, 208, 221, 236)
$C_INK   = [System.Drawing.Color]::FromArgb(255,  10,  16,  26)

function C([int]$a, [System.Drawing.Color]$c) {
    [System.Drawing.Color]::FromArgb($a, $c.R, $c.G, $c.B)
}

# ---------------------------------------------------------------- shapes
function New-RoundRect([single]$x, [single]$y, [single]$w, [single]$h, [single]$r) {
    $p = [System.Drawing.Drawing2D.GraphicsPath]::new()
    $d = $r * 2
    $p.AddArc($x,        $y,        $d, $d, 180, 90)
    $p.AddArc($x+$w-$d,  $y,        $d, $d, 270, 90)
    $p.AddArc($x+$w-$d,  $y+$h-$d,  $d, $d,   0, 90)
    $p.AddArc($x,        $y+$h-$d,  $d, $d,  90, 90)
    $p.CloseFigure()
    return $p
}

# lightning bolt, normalised 0..1 inside the given box
function New-BoltPath([single]$x, [single]$y, [single]$w, [single]$h) {
    $n = @(
        @(0.615, 0.010),
        @(0.170, 0.560),
        @(0.452, 0.560),
        @(0.352, 0.990),
        @(0.845, 0.415),
        @(0.548, 0.415)
    )
    $pts = foreach ($p in $n) {
        [System.Drawing.PointF]::new([single]($x + $p[0]*$w), [single]($y + $p[1]*$h))
    }
    $path = [System.Drawing.Drawing2D.GraphicsPath]::new()
    $path.AddPolygon([System.Drawing.PointF[]]$pts)
    return $path
}

function Add-Glow($g, [single]$cx, [single]$cy, [single]$r, [System.Drawing.Color]$col, [int]$alpha) {
    $path = [System.Drawing.Drawing2D.GraphicsPath]::new()
    $path.AddEllipse($cx-$r, $cy-$r, $r*2, $r*2)
    $br = [System.Drawing.Drawing2D.PathGradientBrush]::new($path)
    $br.CenterColor = C $alpha $col
    $br.SurroundColors = [System.Drawing.Color[]]@((C 0 $col))
    $br.CenterPoint = [System.Drawing.PointF]::new($cx, $cy)
    $g.FillPath($br, $path)
    $br.Dispose(); $path.Dispose()
}

function Add-Grid($g, [single]$w, [single]$h, [int]$step, [int]$alpha, [System.Drawing.Color]$col) {
    $pen = [System.Drawing.Pen]::new((C $alpha $col), 2)
    for ($x = 0; $x -le $w; $x += $step) { $g.DrawLine($pen, $x, 0, $x, $h) }
    for ($y = 0; $y -le $h; $y += $step) { $g.DrawLine($pen, 0, $y, $w, $y) }
    $pen.Dispose()
}

function Draw-Wordmark($g, [string]$text, [single]$x, [single]$y, [single]$size, [System.Drawing.Color]$col, [single]$tracking) {
    $font  = [System.Drawing.Font]::new('Segoe UI Semibold', $size, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Pixel)
    $brush = [System.Drawing.SolidBrush]::new($col)
    $fmt   = [System.Drawing.StringFormat]::GenericTypographic
    $cx    = $x
    foreach ($ch in $text.ToCharArray()) {
        $s = [string]$ch
        $g.DrawString($s, $font, $brush, $cx, $y, $fmt)
        $cx += $g.MeasureString($s, $font, [System.Drawing.PointF]::new(0,0), $fmt).Width + $tracking
    }
    $font.Dispose(); $brush.Dispose()
}

function Draw-Bolt($g, [single]$x, [single]$y, [single]$w, [single]$h,
                   [System.Drawing.Color]$from, [System.Drawing.Color]$to, [single]$angle = 60) {
    $path = New-BoltPath $x $y $w $h
    $rf   = [System.Drawing.RectangleF]::new($x, $y, $w, $h)
    $br   = [System.Drawing.Drawing2D.LinearGradientBrush]::new($rf, $from, $to, $angle)
    $g.FillPath($br, $path)
    $br.Dispose(); $path.Dispose()
}

function New-Bitmap([int]$w, [int]$h) {
    $bmp = [System.Drawing.Bitmap]::new($w, $h, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g   = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode     = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.PixelOffsetMode   = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAlias
    return @{ Bitmap = $bmp; Graphics = $g }
}

function Save-Png($bmp, [string]$path) {
    $dir = Split-Path -Parent $path
    if (!(Test-Path $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
    $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
    "  wrote {0}  ({1:N0} KB)" -f (Split-Path -Leaf $path), ((Get-Item $path).Length/1KB)
}

# ---------------------------------------------------------------- icon / avatar
function New-AppIcon([int]$size, [string]$path, [switch]$Circle) {
    $o = New-Bitmap $size $size
    $bmp = $o.Bitmap; $g = $o.Graphics
    $g.Clear([System.Drawing.Color]::Transparent)

    $inset = [single]($size * 0.03)
    $box   = [single]($size - ($inset * 2))
    if ($Circle) {
        $shape = [System.Drawing.Drawing2D.GraphicsPath]::new()
        $shape.AddEllipse($inset, $inset, $box, $box)
    } else {
        $shape = New-RoundRect $inset $inset $box $box ([single]($size * 0.225))
    }

    $rf = [System.Drawing.RectangleF]::new($inset, $inset, $box, $box)
    $bg = [System.Drawing.Drawing2D.LinearGradientBrush]::new($rf, $C_BG2, $C_BG1, 135)
    $g.FillPath($bg, $shape)
    $bg.Dispose()

    # inner hairline
    $pen = [System.Drawing.Pen]::new((C 70 $C_CYAN), [single]($size * 0.008))
    $g.DrawPath($pen, $shape)
    $pen.Dispose()

    # bolt
    $bh = [single]($size * 0.52)
    $bw = [single]($size * 0.52)
    $bx = [single](($size - $bw) / 2)
    $by = [single](($size - $bh) / 2)

    Add-Glow $g ($size/2) ($size/2) ([single]($size*0.58)) $C_CYAN 55
    Draw-Bolt $g $bx $by $bw $bh $C_CYAN $C_BLUE 55

    $g.Dispose()
    Save-Png $bmp $path
    $bmp.Dispose()
}

# ---------------------------------------------------------------- folder icon
function New-FolderIcon([int]$size, [string]$path) {
    $o = New-Bitmap $size $size
    $bmp = $o.Bitmap; $g = $o.Graphics
    $g.Clear([System.Drawing.Color]::Transparent)

    $rf = [System.Drawing.RectangleF]::new(0, 0, $size, $size)
    $gold1 = [System.Drawing.Color]::FromArgb(255, 255, 216, 132)
    $gold2 = [System.Drawing.Color]::FromArgb(255, 238, 162, 48)
    $bg = [System.Drawing.Drawing2D.LinearGradientBrush]::new($rf, $gold1, $gold2, 115)

    # back tab, then body - same brush so the join has no seam
    $tab  = New-RoundRect ([single]($size*0.11)) ([single]($size*0.17)) ([single]($size*0.44)) ([single]($size*0.22)) ([single]($size*0.05))
    $body = New-RoundRect ([single]($size*0.09)) ([single]($size*0.28)) ([single]($size*0.82)) ([single]($size*0.58)) ([single]($size*0.07))
    $g.FillPath($bg, $tab)
    $g.FillPath($bg, $body)

    # bolt
    $bw = [single]($size * 0.34)
    $bh = [single]($size * 0.42)
    $bx = [single](($size - $bw) / 2)
    $by = [single]($size * 0.355)
    Draw-Bolt $g $bx $by $bw $bh $C_BLUE $C_BG1 60

    $bg.Dispose()
    $g.Dispose()
    Save-Png $bmp $path
    $bmp.Dispose()
}

# pack a PNG frame into a 32bpp DIB (BITMAPINFOHEADER + BGRA + AND mask)
function Get-IconDib([string]$pngPath, [int]$size) {
    $src  = [System.Drawing.Bitmap]::FromFile($pngPath)
    $rect = [System.Drawing.Rectangle]::new(0, 0, $size, $size)
    $data = $src.LockBits($rect, [System.Drawing.Imaging.ImageLockMode]::ReadOnly, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $buf  = [byte[]]::new($data.Stride * $size)
    [System.Runtime.InteropServices.Marshal]::Copy($data.Scan0, $buf, 0, $buf.Length)
    $src.UnlockBits($data)
    $src.Dispose()

    $ms = [System.IO.MemoryStream]::new()
    $bw = [System.IO.BinaryWriter]::new($ms)

    # BITMAPINFOHEADER (height is doubled: XOR + AND)
    $bw.Write([UInt32]40)
    $bw.Write([Int32]$size)
    $bw.Write([Int32]($size * 2))
    $bw.Write([UInt16]1)
    $bw.Write([UInt16]32)
    $bw.Write([UInt32]0)
    $bw.Write([UInt32]($size * $size * 4))
    $bw.Write([Int32]0)
    $bw.Write([Int32]0)
    $bw.Write([UInt32]0)
    $bw.Write([UInt32]0)

    # XOR bitmap, bottom-up
    for ($y = $size - 1; $y -ge 0; $y--) { $bw.Write($buf, $y * $data.Stride, $size * 4) }

    # AND mask: alpha channel does the work, so all rows stay zero
    $maskRow = [int]([math]::Ceiling($size / 32.0) * 4)
    $bw.Write([byte[]]::new($maskRow * $size))

    $bw.Flush()
    $out = $ms.ToArray()
    $bw.Dispose(); $ms.Dispose()
    return $out
}

# build a multi-resolution .ico from PNG frames
function Save-Ico([object[]]$frames, [string]$path) {
    $blobs = foreach ($f in $frames) { ,(Get-IconDib $f.Path $f.Size) }

    $ms = [System.IO.MemoryStream]::new()
    $bw = [System.IO.BinaryWriter]::new($ms)
    $bw.Write([UInt16]0); $bw.Write([UInt16]1); $bw.Write([UInt16]$frames.Count)

    $offset = 6 + (16 * $frames.Count)
    for ($i = 0; $i -lt $frames.Count; $i++) {
        $dim = if ($frames[$i].Size -ge 256) { 0 } else { $frames[$i].Size }
        $bw.Write([byte]$dim); $bw.Write([byte]$dim)
        $bw.Write([byte]0); $bw.Write([byte]0)
        $bw.Write([UInt16]1); $bw.Write([UInt16]32)
        $bw.Write([UInt32]$blobs[$i].Length); $bw.Write([UInt32]$offset)
        $offset += $blobs[$i].Length
    }
    foreach ($b in $blobs) { $bw.Write([byte[]]$b) }

    $bw.Flush()
    [System.IO.File]::WriteAllBytes($path, $ms.ToArray())
    $bw.Dispose(); $ms.Dispose()
    "  wrote {0}  ({1:N0} KB)" -f (Split-Path -Leaf $path), ((Get-Item $path).Length/1KB)
}

# ---------------------------------------------------------------- social card
function New-SocialCard([string]$path) {
    $w = 1200; $h = 630
    $o = New-Bitmap $w $h
    $bmp = $o.Bitmap; $g = $o.Graphics

    $rf = [System.Drawing.RectangleF]::new(0, 0, $w, $h)
    $bg = [System.Drawing.Drawing2D.LinearGradientBrush]::new($rf, $C_BG2, $C_BG1, 115)
    $g.FillRectangle($bg, $rf)
    $bg.Dispose()

    Add-Grid $g $w $h 80 7 $C_CYAN
    Add-Glow $g 190 80 540 $C_BLUE 95
    Add-Glow $g 1080 580 480 $C_CYAN 40

    # watermark bolt on the right
    Draw-Bolt $g 900 120 240 390 ([System.Drawing.Color]::FromArgb(26, 143, 182, 255)) ([System.Drawing.Color]::FromArgb(10, 79, 141, 255)) 60

    # app mark
    $shape = New-RoundRect 72 76 76 76 18
    $ibg = [System.Drawing.Drawing2D.LinearGradientBrush]::new([System.Drawing.RectangleF]::new(72, 76, 76, 76), $C_BG2, $C_BG1, 135)
    $g.FillPath($ibg, $shape); $ibg.Dispose()
    $pen = [System.Drawing.Pen]::new((C 90 $C_CYAN), 1.5)
    $g.DrawPath($pen, $shape); $pen.Dispose()
    Draw-Bolt $g 90 92 40 44 $C_CYAN $C_BLUE 55

    $white  = [System.Drawing.SolidBrush]::new($C_WHITE)
    $light  = [System.Drawing.SolidBrush]::new($C_LIGHT1)
    $accent = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(255, 143, 182, 255))
    $muted  = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(255, 147, 160, 180))
    $faint  = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(255, 124, 137, 154))

    $fBrand = [System.Drawing.Font]::new('Segoe UI', 34, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
    $fHead  = [System.Drawing.Font]::new('Segoe UI', 66, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
    $fSub   = [System.Drawing.Font]::new('Segoe UI', 22, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Pixel)
    $fFine  = [System.Drawing.Font]::new('Segoe UI', 18, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Pixel)

    $g.DrawString('BlitzOS', $fBrand, $light, 166, 88)
    $g.DrawString('One pass.', $fHead, $white, 68, 232)
    $g.DrawString('A faster Windows.', $fHead, $accent, 68, 326)
    $g.DrawString('Debloat, privacy and performance for Windows 10 22H2 and Windows 11 24H2.', $fSub, $muted, 72, 456)
    $g.DrawString('Free  ·  GPL-3.0  ·  6.7 MB playbook', $fFine, $faint, 72, 520)

    $fBrand.Dispose(); $fHead.Dispose(); $fSub.Dispose(); $fFine.Dispose()
    $white.Dispose(); $light.Dispose(); $accent.Dispose(); $muted.Dispose(); $faint.Dispose()
    $g.Dispose()
    Save-Png $bmp $path
    $bmp.Dispose()
}

# ---------------------------------------------------------------- wallpapers
function New-Wallpaper([int]$w, [int]$h, [string]$path, [string]$style, [bool]$light) {
    $o = New-Bitmap $w $h
    $bmp = $o.Bitmap; $g = $o.Graphics

    if ($light) { $top = $C_LIGHT1; $bot = $C_LIGHT2; $ink = $C_INK }
    else        { $top = $C_BG2;    $bot = $C_BG1;    $ink = $C_WHITE }

    $rf = [System.Drawing.RectangleF]::new(0, 0, $w, $h)
    $bg = [System.Drawing.Drawing2D.LinearGradientBrush]::new($rf, $top, $bot, 120)
    $g.FillRectangle($bg, $rf)
    $bg.Dispose()

    Add-Grid $g $w $h ([int]($w/24)) $(if($light){9}else{7}) $ink

    switch ($style) {
        'hero' {
            $bh = [single]($h * 0.62)
            $bw = $bh
            $cx = [single]($w * 0.70)
            $cy = [single]($h * 0.47)
            Add-Glow $g $cx $cy ([single]($h*0.75)) $C_CYAN $(if($light){38}else{62})
            Draw-Bolt $g ([single]($cx-$bw/2)) ([single]($cy-$bh/2)) $bw $bh $C_CYAN $C_BLUE 55

            $m = [single]($w * 0.055)
            Draw-Wordmark $g 'BLITZOS' $m ([single]($h*0.76)) ([single]($h*0.060)) (C 205 $ink) ([single]($h*0.012))
            Draw-Wordmark $g 'FAST BY DEFAULT' $m ([single]($h*0.845)) ([single]($h*0.020)) (C 105 $ink) ([single]($h*0.010))
        }
        'rings' {
            $cx = [single]($w/2); $cy = [single]($h*0.44)
            for ($i = 1; $i -le 9; $i++) {
                $r  = [single]($h * 0.10 * $i)
                $pn = [System.Drawing.Pen]::new((C (14 - $i) $ink), 3)
                $g.DrawEllipse($pn, $cx-$r, $cy-$r, $r*2, $r*2)
                $pn.Dispose()
            }
            Add-Glow $g $cx $cy ([single]($h*0.45)) $C_CYAN $(if($light){30}else{52})
            $bh = [single]($h * 0.30)
            Draw-Bolt $g ([single]($cx-$bh/2)) ([single]($cy-$bh/2)) $bh $bh $C_CYAN $C_BLUE 55
            $tw = [single]($h*0.075)
            Draw-Wordmark $g 'BLITZOS' ([single]($w/2 - $tw*3.1)) ([single]($h*0.70)) $tw (C 200 $ink) ([single]($h*0.014))
        }
        'solid' {
            Add-Glow $g ([single]($w/2)) ([single]($h/2)) ([single]($h*0.55)) $C_CYAN 40
            $bh = [single]($h * 0.34)
            Draw-Bolt $g ([single]($w/2-$bh/2)) ([single]($h*0.20)) $bh $bh $C_CYAN $C_BLUE 55
            $tw = [single]($h*0.085)
            Draw-Wordmark $g 'BLITZOS' ([single]($w/2 - $tw*3.1)) ([single]($h*0.62)) $tw (C 210 $ink) ([single]($h*0.016))
        }
    }

    $g.Dispose()
    Save-Png $bmp $path
    $bmp.Dispose()
}

function New-Lockscreen([string]$path) {
    $w = 1920; $h = 1080
    $o = New-Bitmap $w $h
    $bmp = $o.Bitmap; $g = $o.Graphics

    $rf = [System.Drawing.RectangleF]::new(0, 0, $w, $h)
    $bg = [System.Drawing.Drawing2D.LinearGradientBrush]::new($rf, $C_BG2, $C_BG1, 90)
    $g.FillRectangle($bg, $rf)
    $bg.Dispose()
    Add-Grid $g $w $h 90 8 $C_WHITE
    Add-Glow $g ($w/2) ($h*0.44) 520 $C_CYAN 60

    # shield-ish rounded square
    $sz = 250.0
    $x  = ($w/2) - ($sz/2)
    $y  = ($h*0.44) - ($sz/2)
    $shape = New-RoundRect $x $y $sz $sz ($sz*0.225)
    $br = [System.Drawing.Drawing2D.LinearGradientBrush]::new([System.Drawing.RectangleF]::new($x,$y,$sz,$sz), $C_BG2, $C_BG1, 135)
    $g.FillPath($br, $shape); $br.Dispose()
    $pn = [System.Drawing.Pen]::new((C 90 $C_CYAN), 2.5)
    $g.DrawPath($pn, $shape); $pn.Dispose()
    $b = $sz * 0.52
    Draw-Bolt $g ([single]($x + ($sz-$b)/2)) ([single]($y + ($sz-$b)/2)) $b $b $C_CYAN $C_BLUE 55

    $tw = 76.0
    Draw-Wordmark $g 'BLITZOS' ([single]($w/2 - $tw*3.05)) ([single]($h*0.66)) $tw (C 230 $C_WHITE) ([single]($h*0.015))
    Draw-Wordmark $g 'FAST BY DEFAULT' ([single]($w/2 - 150)) ([single]($h*0.745)) 26 (C 120 $C_WHITE) 9

    $g.Dispose()
    Save-Png $bmp $path
    $bmp.Dispose()
}

# ---------------------------------------------------------------- svg source
function Write-LogoSvg([string]$path) {
    $svg = @'
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512" width="512" height="512" role="img" aria-label="BlitzOS">
  <defs>
    <linearGradient id="bg" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0" stop-color="#0E1B2E"/>
      <stop offset="1" stop-color="#06090E"/>
    </linearGradient>
    <linearGradient id="bolt" x1="0.15" y1="0" x2="0.9" y2="1">
      <stop offset="0" stop-color="#7DF9FF"/>
      <stop offset="0.45" stop-color="#00E5FF"/>
      <stop offset="1" stop-color="#2E6BFF"/>
    </linearGradient>
    <filter id="glow" x="-60%" y="-60%" width="220%" height="220%">
      <feGaussianBlur stdDeviation="26" result="b"/>
      <feMerge><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge>
    </filter>
  </defs>
  <rect x="15" y="15" width="482" height="482" rx="108" fill="url(#bg)" stroke="#00E5FF" stroke-opacity="0.28" stroke-width="4"/>
  <g filter="url(#glow)">
    <polygon points="312,22 100,300 231,300 190,490 434,220 289,220 348,22" fill="url(#bolt)"/>
  </g>
</svg>
'@
    Set-Content -Path $path -Value $svg -Encoding UTF8
    "  wrote {0}" -f (Split-Path -Leaf $path)
}

# ---------------------------------------------------------------- run
$brandDir = Join-Path $Root 'branding'
$wpDir    = Join-Path $brandDir 'wallpapers'

Write-Host 'Brand tokens' -ForegroundColor Cyan
Write-Host '  BG   #06090E  /  #0E1B2E'
Write-Host '  CYAN #00E5FF'
Write-Host '  BLUE #2E6BFF'

Write-Host 'Logo' -ForegroundColor Cyan
Write-LogoSvg  (Join-Path $brandDir 'logo.svg')
New-AppIcon 512 (Join-Path $brandDir 'logo-512.png')
New-AppIcon 256 (Join-Path $brandDir 'logo-256.png')
New-AppIcon 128 (Join-Path $brandDir 'logo-128.png')
New-AppIcon 448 (Join-Path $brandDir 'avatar.png') -Circle

Write-Host 'Folder icon' -ForegroundColor Cyan
$icoTmp = Join-Path $brandDir '_ico'
New-Item -ItemType Directory -Force -Path $icoTmp | Out-Null
$frames = foreach ($s in 16,20,24,32,40,48,64,128,256) {
    $p = Join-Path $icoTmp "$s.png"
    New-FolderIcon $s $p | Out-Null
    @{ Size = $s; Path = $p }
}
Save-Ico $frames (Join-Path $brandDir 'blitz-folder.ico')
Remove-Item $icoTmp -Recurse -Force

Write-Host 'Wallpapers' -ForegroundColor Cyan
New-Item -ItemType Directory -Force -Path $wpDir | Out-Null
Get-ChildItem $wpDir -File -Filter *.png | Remove-Item -Force
New-Wallpaper 3840 2160 (Join-Path $wpDir 'blitz-dark.png')        'hero'  $false
New-Wallpaper 3840 2160 (Join-Path $wpDir 'blitz-light.png')       'hero'  $true
New-Wallpaper 3840 2160 (Join-Path $wpDir 'blitz-rings-dark.png')  'rings' $false
New-Wallpaper 3840 2160 (Join-Path $wpDir 'blitz-rings-light.png') 'rings' $true
New-Wallpaper 3840 2160 (Join-Path $wpDir 'blitz-solid.png')       'solid' $false
New-Lockscreen (Join-Path $wpDir 'lockscreen.png')

Write-Host 'Web extras' -ForegroundColor Cyan
$siteDir = Join-Path $Root 'site'
if (Test-Path $siteDir) {
    $og = Join-Path $siteDir 'assets\img\og.png'
    New-SocialCard $og | Out-Null
    Copy-Item $og (Join-Path $brandDir 'og.png') -Force

    $favTmp = Join-Path $brandDir '_fav'
    New-Item -ItemType Directory -Force -Path $favTmp | Out-Null
    $favFrames = foreach ($s in 16, 32, 48) {
        $p = Join-Path $favTmp "$s.png"
        New-AppIcon $s $p | Out-Null
        @{ Size = $s; Path = $p }
    }
    Save-Ico $favFrames (Join-Path $siteDir 'favicon.ico')
    Remove-Item $favTmp -Recurse -Force
} else {
    Write-Host '  site/ not found, skipping web extras'
}

Write-Host 'Done.' -ForegroundColor Green
