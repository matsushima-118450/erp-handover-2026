param(
    [Parameter(Mandatory = $false)]
    [string]$SourceDir = (Get-Location).Path,

    [Parameter(Mandatory = $false)]
    [string]$OutputDir = (Join-Path (Get-Location).Path "text_ocr"),

    [Parameter(Mandatory = $false)]
    [switch]$InstallTools,

    [Parameter(Mandatory = $false)]
    [switch]$ForceOcr,

    [Parameter(Mandatory = $false)]
    [int]$MinChars = 120,

    [Parameter(Mandatory = $false)]
    [string]$OcrLanguage = "jpn+eng"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Test-CommandExists {
    param([Parameter(Mandatory = $true)][string]$CommandName)
    return [bool](Get-Command $CommandName -ErrorAction SilentlyContinue)
}

function Refresh-Path {
    $machinePath = [System.Environment]::GetEnvironmentVariable("Path", "Machine")
    $userPath = [System.Environment]::GetEnvironmentVariable("Path", "User")
    $env:Path = "$machinePath;$userPath"
}

function Install-FirstAvailableWingetPackage {
    param(
        [Parameter(Mandatory = $true)][string[]]$PackageIds,
        [Parameter(Mandatory = $true)][string]$DisplayName
    )

    foreach ($id in $PackageIds) {
        try {
            Write-Host "Trying to install $DisplayName with winget id: $id"
            winget install --id $id -e --silent --accept-package-agreements --accept-source-agreements
            if ($LASTEXITCODE -eq 0) {
                Write-Host "$DisplayName installed via $id"
                return $true
            }
        } catch {
            Write-Warning "Install attempt failed for ${id}: $($_.Exception.Message)"
        }
    }

    return $false
}

function Ensure-Tools {
    param([switch]$AllowInstall)

    $hasPdfToText = (Test-CommandExists -CommandName "pdftotext")
    $hasPdfToPpm = (Test-CommandExists -CommandName "pdftoppm")
    $hasTesseract = (Test-CommandExists -CommandName "tesseract")

    if ($hasPdfToText -and $hasPdfToPpm -and $hasTesseract) {
        return
    }

    if (-not $AllowInstall) {
        throw "Required tools are missing. Re-run with -InstallTools to auto-install pdftotext/pdftoppm/tesseract."
    }

    if (-not (Test-CommandExists -CommandName "winget")) {
        throw "winget is not available. Install Poppler and Tesseract manually, then rerun."
    }

    if (-not ($hasPdfToText -and $hasPdfToPpm)) {
        $ok = Install-FirstAvailableWingetPackage -PackageIds @(
            "oschwartz10612.Poppler",
            "Poppler.Poppler"
        ) -DisplayName "Poppler"

        if (-not $ok) {
            throw "Failed to install Poppler via winget."
        }
    }

    if (-not $hasTesseract) {
        $ok = Install-FirstAvailableWingetPackage -PackageIds @(
            "UB-Mannheim.TesseractOCR",
            "Tesseract-OCR.Tesseract"
        ) -DisplayName "Tesseract OCR"

        if (-not $ok) {
            throw "Failed to install Tesseract via winget."
        }
    }

    Refresh-Path

    if (-not (Test-CommandExists -CommandName "pdftotext")) { throw "pdftotext not found after install." }
    if (-not (Test-CommandExists -CommandName "pdftoppm")) { throw "pdftoppm not found after install." }
    if (-not (Test-CommandExists -CommandName "tesseract")) { throw "tesseract not found after install." }
}

function Get-FileTextLength {
    param([Parameter(Mandatory = $true)][string]$Path)
    if (-not (Test-Path -LiteralPath $Path)) { return 0 }
    $text = Get-Content -LiteralPath $Path -Raw -Encoding UTF8
    if ($null -eq $text) { return 0 }
    return $text.Length
}

function Convert-PdfByTextLayer {
    param(
        [Parameter(Mandatory = $true)][string]$PdfPath,
        [Parameter(Mandatory = $true)][string]$TxtPath
    )

    $parentDir = Split-Path -Parent $TxtPath
    if (-not (Test-Path -LiteralPath $parentDir)) {
        New-Item -ItemType Directory -Path $parentDir -Force | Out-Null
    }

    & pdftotext -enc UTF-8 -layout $PdfPath $TxtPath
    if ($LASTEXITCODE -ne 0) {
        throw "pdftotext failed for: $PdfPath"
    }
}

function Convert-PdfByOcr {
    param(
        [Parameter(Mandatory = $true)][string]$PdfPath,
        [Parameter(Mandatory = $true)][string]$TxtPath,
        [Parameter(Mandatory = $true)][string]$Language
    )

    $parentDir = Split-Path -Parent $TxtPath
    if (-not (Test-Path -LiteralPath $parentDir)) {
        New-Item -ItemType Directory -Path $parentDir -Force | Out-Null
    }

    $tempRoot = Join-Path $env:TEMP ("pdf_ocr_" + [guid]::NewGuid().ToString("N"))
    New-Item -ItemType Directory -Path $tempRoot -Force | Out-Null

    try {
        $imgPrefix = Join-Path $tempRoot "page"
        & pdftoppm -r 300 -png $PdfPath $imgPrefix
        if ($LASTEXITCODE -ne 0) {
            throw "pdftoppm failed for: $PdfPath"
        }

        $images = Get-ChildItem -LiteralPath $tempRoot -Filter "page-*.png" | Sort-Object Name
        if (-not $images -or $images.Count -eq 0) {
            throw "No rendered page images found for: $PdfPath"
        }

        if (Test-Path -LiteralPath $TxtPath) {
            Remove-Item -LiteralPath $TxtPath -Force
        }

        foreach ($img in $images) {
            $ocrBase = Join-Path $tempRoot ("ocr_" + [System.IO.Path]::GetFileNameWithoutExtension($img.Name))
            & tesseract $img.FullName $ocrBase -l $Language --oem 1 --psm 6 txt
            if ($LASTEXITCODE -ne 0) {
                throw "tesseract failed for image: $($img.FullName)"
            }

            $ocrTextPath = "$ocrBase.txt"
            if (Test-Path -LiteralPath $ocrTextPath) {
                $pageText = Get-Content -LiteralPath $ocrTextPath -Raw -Encoding UTF8
                Add-Content -LiteralPath $TxtPath -Value $pageText -Encoding UTF8
                Add-Content -LiteralPath $TxtPath -Value "`r`n----- PAGE BREAK -----`r`n" -Encoding UTF8
            }
        }
    } finally {
        if (Test-Path -LiteralPath $tempRoot) {
            Remove-Item -LiteralPath $tempRoot -Recurse -Force
        }
    }
}

Write-Host "SourceDir: $SourceDir"
Write-Host "OutputDir: $OutputDir"

Ensure-Tools -AllowInstall:$InstallTools

if (-not (Test-Path -LiteralPath $OutputDir)) {
    New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null
}

$pdfFiles = Get-ChildItem -Path $SourceDir -Filter *.pdf -Recurse | Sort-Object FullName
if (-not $pdfFiles -or $pdfFiles.Count -eq 0) {
    Write-Host "No PDF files found under: $SourceDir"
    exit 0
}

$report = New-Object System.Collections.Generic.List[object]

foreach ($pdf in $pdfFiles) {
    $relative = $pdf.FullName.Substring($SourceDir.Length).TrimStart('\\')
    $relativeDir = Split-Path -Parent $relative
    $targetDir = if ([string]::IsNullOrWhiteSpace($relativeDir)) { $OutputDir } else { Join-Path $OutputDir $relativeDir }
    $txtName = ([System.IO.Path]::GetFileNameWithoutExtension($pdf.Name) + ".txt")
    $txtPath = Join-Path $targetDir $txtName

    $method = "text-layer"
    $status = "ok"

    try {
        Convert-PdfByTextLayer -PdfPath $pdf.FullName -TxtPath $txtPath
        $chars = Get-FileTextLength -Path $txtPath

        if ($ForceOcr -or $chars -lt $MinChars) {
            $method = "ocr"
            Convert-PdfByOcr -PdfPath $pdf.FullName -TxtPath $txtPath -Language $OcrLanguage
            $chars = Get-FileTextLength -Path $txtPath
        }

        Write-Host "[$method] $($pdf.Name) -> $txtPath (chars=$chars)"

        $report.Add([pscustomobject]@{
            SourcePdf = $pdf.FullName
            OutputTxt = $txtPath
            Method = $method
            Characters = $chars
            Status = $status
        }) | Out-Null
    } catch {
        $status = "error"
        $message = $_.Exception.Message
        Write-Warning "Failed: $($pdf.FullName) : $message"

        $report.Add([pscustomobject]@{
            SourcePdf = $pdf.FullName
            OutputTxt = $txtPath
            Method = $method
            Characters = 0
            Status = "${status}: $message"
        }) | Out-Null
    }
}

$reportPath = Join-Path $OutputDir "conversion_report.csv"
$report | Export-Csv -LiteralPath $reportPath -NoTypeInformation -Encoding UTF8

$okCount = ($report | Where-Object { $_.Status -eq "ok" }).Count
$errCount = ($report | Where-Object { $_.Status -like "error*" }).Count

Write-Host "Completed. ok=$okCount, error=$errCount"
Write-Host "Report: $reportPath"
