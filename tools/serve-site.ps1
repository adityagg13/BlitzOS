#requires -Version 5.1
<#
    Tiny static server for the BlitzOS site. No Python, no dependencies.

        .\tools\serve-site.ps1              # http://localhost:8080, opens browser
        .\tools\serve-site.ps1 -Port 8081   # different port
        .\tools\serve-site.ps1 -NoOpen      # do not open a browser

    Ctrl+C stops it.
#>
param(
    [int]$Port = 8080,
    [switch]$NoOpen
)

$ErrorActionPreference = 'Stop'
$root = [System.IO.Path]::GetFullPath((Join-Path (Split-Path $PSScriptRoot -Parent) 'site'))
if (!(Test-Path (Join-Path $root 'index.html'))) {
    throw "site/index.html not found next to $PSScriptRoot"
}

$prefix = "http://localhost:$Port/"
$listener = [System.Net.HttpListener]::new()
$listener.Prefixes.Add($prefix)

try {
    $listener.Start()
} catch {
    throw "Could not listen on $prefix. Try -Port 8081. $($_.Exception.Message)"
}

$mime = @{
    '.html'  = 'text/html; charset=utf-8'
    '.css'   = 'text/css; charset=utf-8'
    '.js'    = 'application/javascript; charset=utf-8'
    '.json'  = 'application/json; charset=utf-8'
    '.txt'   = 'text/plain; charset=utf-8'
    '.xml'   = 'application/xml; charset=utf-8'
    '.svg'   = 'image/svg+xml'
    '.png'   = 'image/png'
    '.jpg'   = 'image/jpeg'
    '.jpeg'  = 'image/jpeg'
    '.webp'  = 'image/webp'
    '.ico'   = 'image/x-icon'
    '.woff2' = 'font/woff2'
    '.woff'  = 'font/woff'
}

function Send-Text($ctx, [int]$code, [string]$text) {
    $bytes = [System.Text.Encoding]::UTF8.GetBytes($text)
    $ctx.Response.StatusCode = $code
    $ctx.Response.ContentType = 'text/plain; charset=utf-8'
    $ctx.Response.ContentLength64 = $bytes.Length
    $ctx.Response.OutputStream.Write($bytes, 0, $bytes.Length)
    $ctx.Response.Close()
}

Write-Host "BlitzOS site -> $prefix" -ForegroundColor Cyan
Write-Host "Serving $root" -ForegroundColor DarkGray
Write-Host "Ctrl+C to stop" -ForegroundColor DarkGray
if (!$NoOpen) { Start-Process $prefix }

try {
    while ($listener.IsListening) {
        try {
            $ctx = $listener.GetContext()
            $rel = [System.Uri]::UnescapeDataString($ctx.Request.Url.AbsolutePath).TrimStart('/')
            if ([string]::IsNullOrWhiteSpace($rel)) { $rel = 'index.html' }

            $full = [System.IO.Path]::GetFullPath((Join-Path $root $rel))
            if (!$full.StartsWith($root, [System.StringComparison]::OrdinalIgnoreCase)) {
                Send-Text $ctx 403 'Forbidden'
                continue
            }

            if (Test-Path $full -PathType Container) {
                $full = Join-Path $full 'index.html'
            }

            if (!(Test-Path $full -PathType Leaf)) {
                Send-Text $ctx 404 "Not found: /$rel"
                continue
            }

            $ext = [System.IO.Path]::GetExtension($full).ToLowerInvariant()
            $type = if ($mime.ContainsKey($ext)) { $mime[$ext] } else { 'application/octet-stream' }
            $bytes = [System.IO.File]::ReadAllBytes($full)

            $ctx.Response.StatusCode = 200
            $ctx.Response.ContentType = $type
            $ctx.Response.ContentLength64 = $bytes.Length
            $ctx.Response.OutputStream.Write($bytes, 0, $bytes.Length)
            $ctx.Response.Close()
        } catch {
            # a disconnected client is not fatal
            try { $ctx.Response.Abort() } catch { }
        }
    }
} finally {
    $listener.Stop()
    $listener.Close()
}
