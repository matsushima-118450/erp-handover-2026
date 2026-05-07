param(
    [int]$Port = 8787,
    [string]$HostName = "localhost",
    [switch]$NoOpen,
    [switch]$RunAsAdmin,
    [switch]$ElevatedRelaunch
)

$ErrorActionPreference = "Stop"

function Test-IsAdministrator {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = [Security.Principal.WindowsPrincipal]::new($identity)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Restart-AsAdministrator {
    if (-not $PSCommandPath) {
        throw "PSCommandPath が取得できないため、管理者権限での再実行に失敗しました。"
    }

    $argList = @(
        "-NoProfile",
        "-ExecutionPolicy", "Bypass",
        "-File", "`"$PSCommandPath`"",
        "-Port", $Port,
        "-HostName", "`"$HostName`"",
        "-RunAsAdmin",
        "-ElevatedRelaunch"
    )

    if ($NoOpen) {
        $argList += "-NoOpen"
    }

    Start-Process -FilePath "powershell.exe" -Verb RunAs -ArgumentList $argList | Out-Null
}

if ($RunAsAdmin -and -not $ElevatedRelaunch -and -not (Test-IsAdministrator)) {
    Write-Host "管理者権限が必要なため、昇格して再起動します..."
    Restart-AsAdministrator
    exit 0
}

function Get-ContentType {
    param([string]$Path)

    $ext = [System.IO.Path]::GetExtension($Path).ToLowerInvariant()
    switch ($ext) {
        ".html" { "text/html; charset=utf-8" }
        ".htm"  { "text/html; charset=utf-8" }
        ".js"   { "application/javascript; charset=utf-8" }
        ".css"  { "text/css; charset=utf-8" }
        ".json" { "application/json; charset=utf-8" }
        ".md"   { "text/markdown; charset=utf-8" }
        ".txt"  { "text/plain; charset=utf-8" }
        ".png"  { "image/png" }
        ".jpg"  { "image/jpeg" }
        ".jpeg" { "image/jpeg" }
        ".gif"  { "image/gif" }
        ".svg"  { "image/svg+xml" }
        ".ico"  { "image/x-icon" }
        default  { "application/octet-stream" }
    }
}

function Resolve-SafePath {
    param(
        [string]$WebRoot,
        [string]$RawPath
    )

    $decoded = [System.Uri]::UnescapeDataString($RawPath)
    if ([string]::IsNullOrWhiteSpace($decoded) -or $decoded -eq "/") {
        $decoded = "/index.html"
    }

    $relative = $decoded.TrimStart('/') -replace '/', [System.IO.Path]::DirectorySeparatorChar
    $candidate = [System.IO.Path]::GetFullPath((Join-Path $WebRoot $relative))
    $rootFull = [System.IO.Path]::GetFullPath($WebRoot)

    if (-not $candidate.StartsWith($rootFull, [System.StringComparison]::OrdinalIgnoreCase)) {
        return $null
    }

    return $candidate
}

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$webRoot = [System.IO.Path]::GetFullPath((Split-Path -Parent $scriptDir))

$listener = [System.Net.HttpListener]::new()
$prefix = "http://$HostName`:$Port/"
$listener.Prefixes.Add($prefix)

try {
    $listener.Start()
}
catch {
    Write-Error "サーバーを起動できませんでした。ポート $Port が使用中か、権限不足の可能性があります。`n$($_.Exception.Message)`n必要なら -RunAsAdmin を付けて実行してください。"
    exit 1
}

$entryUrl = "http://$HostName`:$Port/viewer/index.html"
Write-Host "Simple server started: $prefix"
Write-Host "Web root: $webRoot"
Write-Host "Open: $entryUrl"
Write-Host "Stop: Ctrl + C"

if (-not $NoOpen) {
    Start-Process $entryUrl | Out-Null
}

try {
    while ($listener.IsListening) {
        $context = $listener.GetContext()
        $request = $context.Request
        $response = $context.Response

        try {
            $targetPath = Resolve-SafePath -WebRoot $webRoot -RawPath $request.Url.AbsolutePath

            if ($request.Url.AbsolutePath -eq "/") {
                $targetPath = Join-Path $webRoot "viewer\index.html"
            }

            if (-not $targetPath) {
                $response.StatusCode = 403
                $bytes = [System.Text.Encoding]::UTF8.GetBytes("403 Forbidden")
                $response.ContentType = "text/plain; charset=utf-8"
                $response.OutputStream.Write($bytes, 0, $bytes.Length)
                continue
            }

            if (Test-Path -LiteralPath $targetPath -PathType Container) {
                $targetPath = Join-Path $targetPath "index.html"
            }

            if (-not (Test-Path -LiteralPath $targetPath -PathType Leaf)) {
                $response.StatusCode = 404
                $bytes = [System.Text.Encoding]::UTF8.GetBytes("404 Not Found")
                $response.ContentType = "text/plain; charset=utf-8"
                $response.OutputStream.Write($bytes, 0, $bytes.Length)
                continue
            }

            $contentType = Get-ContentType -Path $targetPath
            $response.ContentType = $contentType

            $fileBytes = [System.IO.File]::ReadAllBytes($targetPath)
            $response.StatusCode = 200
            $response.ContentLength64 = $fileBytes.Length
            $response.OutputStream.Write($fileBytes, 0, $fileBytes.Length)
        }
        catch {
            $response.StatusCode = 500
            $bytes = [System.Text.Encoding]::UTF8.GetBytes("500 Internal Server Error")
            $response.ContentType = "text/plain; charset=utf-8"
            $response.OutputStream.Write($bytes, 0, $bytes.Length)
        }
        finally {
            $response.OutputStream.Close()
        }
    }
}
finally {
    if ($listener.IsListening) {
        $listener.Stop()
    }
    $listener.Close()
    Write-Host "Server stopped."
}
