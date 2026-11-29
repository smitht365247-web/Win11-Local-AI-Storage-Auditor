<#
.SYNOPSIS
    Hardened v1.2 (r3): Strictly read-only Windows 10/11 Local AI storage auditor.
    Scans Ollama, HuggingFace, Whisper, PyTorch, and pip caches (plus optional
    -ExtraPaths) using a stack-based reparse-point-skipping walker, captures
    unreadable/long-path errors in SkippedPaths (links and cloud placeholders are
    counted separately in LinksSkipped), flags large/orphaned blobs,
    and writes a console table + UTF-8 CSV report (Windows PowerShell 5.1 compatible).
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [string[]]$ExtraPaths = @(),

    [Parameter(Mandatory = $false)]
    [string]$OutputFolder = $PSScriptRoot,

    [Parameter(Mandatory = $false)]
    [double]$LargeFileThresholdGB = 2.0,

    [Parameter(Mandatory = $false)]
    [switch]$SkipDefaultPaths
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Export-ToolkitCsv {
    param(
        [AllowNull()] [object]$Rows,
        [Parameter(Mandatory = $true)] [string]$LiteralPath,
        [Parameter(Mandatory = $true)] [string[]]$Columns
    )
    $outDir = Split-Path -Parent $LiteralPath
    if ($outDir -and -not (Test-Path -LiteralPath $outDir)) {
        New-Item -ItemType Directory -Path $outDir -Force | Out-Null
    }
    $data = @()
    if ($null -ne $Rows) {
        $data = @($Rows | Where-Object { $null -ne $_ })
    }
    if ($data.Count -eq 0) {
        $header = ($Columns | ForEach-Object { '"' + (($_ -replace '"', '""')) + '"' }) -join ','
        $utf8WithBom = New-Object System.Text.UTF8Encoding $true
        [System.IO.File]::WriteAllText($LiteralPath, $header + "`r`n", $utf8WithBom)
        return
    }
    $data | Select-Object -Property $Columns | Export-Csv -LiteralPath $LiteralPath -NoTypeInformation -Encoding UTF8
}

if ([string]::IsNullOrWhiteSpace($OutputFolder)) { $OutputFolder = if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).ProviderPath } }
if ($OutputFolder -match '^[A-Za-z]:$') { $OutputFolder += '\' }
if (-not (Test-Path -LiteralPath $OutputFolder -PathType Container)) {
    New-Item -ItemType Directory -Path $OutputFolder -Force | Out-Null
}
$OutputFolder = (Resolve-Path -LiteralPath $OutputFolder).ProviderPath

$targets = @()
if (-not $SkipDefaultPaths) {
    $homeDir = if ($env:USERPROFILE) { $env:USERPROFILE } else { [Environment]::GetFolderPath('UserProfile') }
    $localAppData = if ($env:LOCALAPPDATA) { $env:LOCALAPPDATA } else { [Environment]::GetFolderPath('LocalApplicationData') }
    if ([string]::IsNullOrWhiteSpace($homeDir)) {
        Write-Host "ERROR: Could not find your user profile folder (USERPROFILE is not set)." -ForegroundColor Red
        exit 1
    }
    $ollamaRoot = if ($env:OLLAMA_MODELS) { $env:OLLAMA_MODELS } else { Join-Path $homeDir ".ollama" }
    $hfRoot     = if ($env:HF_HOME) { $env:HF_HOME } else { Join-Path $homeDir ".cache\huggingface" }
    $whisperRoot = Join-Path $homeDir ".cache\whisper"
    $torchRoot  = if ($env:TORCH_HOME) { $env:TORCH_HOME } else { Join-Path $homeDir ".cache\torch" }
    $pipRoot    = if ($localAppData) { Join-Path $localAppData "pip\Cache" } else { Join-Path $homeDir "AppData\Local\pip\Cache" }

    $targets += @{ Category = "Ollama";      Path = $ollamaRoot }
    $targets += @{ Category = "HuggingFace"; Path = $hfRoot }
    $targets += @{ Category = "Whisper";     Path = $whisperRoot }
    $targets += @{ Category = "PyTorch";     Path = $torchRoot }
    $targets += @{ Category = "pip";         Path = $pipRoot }
}

$extraIdx = 0
foreach ($ep in $ExtraPaths) {
    if ([string]::IsNullOrWhiteSpace($ep)) { continue }
    $extraIdx++
    $cleanEp = $ep.Trim()
    if ($cleanEp -match '^[A-Za-z]:$') { $cleanEp += '\' }
    $targets += @{ Category = ("Extra_" + $extraIdx); Path = $cleanEp }
}

Write-Host "Scanning local AI model & cache directories (v1.2, read-only)..." -ForegroundColor Cyan

$largeThresholdBytes = [int64]([math]::Round($LargeFileThresholdGB * 1GB))
$summaryRows = New-Object System.Collections.Generic.List[object]
$flaggedRows = New-Object System.Collections.Generic.List[object]
$grandTotalBytes = [int64]0
$totalSkippedPaths = 0
$totalLinks = 0

foreach ($t in $targets) {
    $cat = $t.Category
    $scanPath = $t.Path
    if (-not (Test-Path -LiteralPath $scanPath -PathType Container)) {
        $summaryRows.Add([PSCustomObject]@{
            Category     = $cat
            Path         = $scanPath
            Status       = "NOT_FOUND"
            FileCount    = 0
            SizeGB       = 0.0
            FlaggedCount = 0
            SkippedPaths = 0
            LinksSkipped = 0
        })
        continue
    }

    $resolved = (Resolve-Path -LiteralPath $scanPath).ProviderPath
    if ($resolved -match '^[A-Za-z]:$') { $resolved += '\' }

    # Stack-based walker that skips directory reparse points/junctions and tracks unreadable/long-path errors
    $dirStack = New-Object 'System.Collections.Generic.Stack[string]'
    $dirStack.Push($resolved)
    $catBytes = [int64]0
    $catFiles = 0
    $catFlagged = 0
    $catSkipped = 0
    $catLinks = 0

    while ($dirStack.Count -gt 0) {
        $currDir = $dirStack.Pop()
        try {
            $subDirs = @(Get-ChildItem -LiteralPath $currDir -Directory -Force -ErrorAction Stop)
            foreach ($sd in $subDirs) {
                if ($sd.Attributes -band [IO.FileAttributes]::ReparsePoint) {
                    # Junction/symlinked folder: not followed, so nothing is counted twice
                    $catLinks++
                    continue
                }
                $dirStack.Push($sd.FullName)
            }
        } catch {
            $catSkipped++
        }
        try {
            $filesInDir = @(Get-ChildItem -LiteralPath $currDir -File -Force -ErrorAction Stop)
            foreach ($f in $filesInDir) {
                if ($f.Attributes -band [IO.FileAttributes]::ReparsePoint) {
                    # Symlinked file (e.g. HuggingFace snapshots pointing at blobs) or cloud placeholder:
                    # its real copy is counted where it lives, so it is not an error
                    $catLinks++
                    continue
                }
                $catFiles++
                $catBytes += [int64]$f.Length
                $isOrphan = ($f.Name -match '(?i)(\.partial$|\.tmp$|\.incomplete$|-partial-)')
                $isLarge  = ($f.Length -ge $largeThresholdBytes)
                if ($isOrphan -or $isLarge) {
                    $catFlagged++
                    $reason = if ($isOrphan -and $isLarge) { "ORPHAN_AND_LARGE" } elseif ($isOrphan) { "ORPHAN_PARTIAL" } else { "LARGE_BLOB" }
                    $flaggedRows.Add([PSCustomObject]@{
                        Category     = $cat
                        FlagReason   = $reason
                        SizeGB       = [math]::Round(($f.Length / 1GB), 4)
                        SizeMB       = [math]::Round(($f.Length / 1MB), 2)
                        FilePath     = $f.FullName
                        LastWriteUtc = $f.LastWriteTimeUtc.ToString("yyyy-MM-ddTHH:mm:ssZ")
                    })
                }
            }
        } catch {
            $catSkipped++
        }
    }

    $grandTotalBytes += $catBytes
    $totalSkippedPaths += $catSkipped
    $totalLinks += $catLinks
    $summaryRows.Add([PSCustomObject]@{
        Category     = $cat
        Path         = $resolved
        Status       = "SCANNED"
        FileCount    = $catFiles
        SizeGB       = [math]::Round(($catBytes / 1GB), 4)
        FlaggedCount = $catFlagged
        SkippedPaths = $catSkipped
        LinksSkipped = $catLinks
    })
}

$stamp = Get-Date -Format "yyyyMMdd_HHmmss"
$summaryCsv = Join-Path $OutputFolder ("ai_storage_audit_{0}.csv" -f $stamp)
$flaggedCsv = Join-Path $OutputFolder ("ai_storage_flagged_{0}.csv" -f $stamp)

$summaryCols = @("Category", "Path", "Status", "FileCount", "SizeGB", "FlaggedCount", "SkippedPaths", "LinksSkipped")
$flaggedCols = @("Category", "FlagReason", "SizeGB", "SizeMB", "FilePath", "LastWriteUtc")
try {
    Export-ToolkitCsv -Rows $summaryRows -LiteralPath $summaryCsv -Columns $summaryCols
    Export-ToolkitCsv -Rows $flaggedRows -LiteralPath $flaggedCsv -Columns $flaggedCols
} catch {
    $fallback = Join-Path (@([Environment]::GetFolderPath('MyDocuments'), $(if ($env:USERPROFILE) { Join-Path $env:USERPROFILE 'Documents' }), [System.IO.Path]::GetTempPath()) | Where-Object { -not [string]::IsNullOrWhiteSpace($_) } | Select-Object -First 1) "AI-Storage-Audit"
    Write-Warning "Could not write the reports to '$OutputFolder' ($($_.Exception.Message)). Saving them in '$fallback' instead."
    $summaryCsv = Join-Path $fallback (Split-Path -Leaf $summaryCsv)
    $flaggedCsv = Join-Path $fallback (Split-Path -Leaf $flaggedCsv)
    Export-ToolkitCsv -Rows $summaryRows -LiteralPath $summaryCsv -Columns $summaryCols
    Export-ToolkitCsv -Rows $flaggedRows -LiteralPath $flaggedCsv -Columns $flaggedCols
}

Write-Host ""
Write-Host "LOCAL AI STORAGE AUDIT SUMMARY (v1.2 - READ-ONLY)" -ForegroundColor Cyan
$summaryRows | Format-Table Category, Status, FileCount, SizeGB, FlaggedCount, SkippedPaths, LinksSkipped, Path -AutoSize | Out-String -Width 4096 | Write-Host
Write-Host ("Total Scanned Footprint: {0} GB | Flagged Files: {1} | Unreadable (SkippedPaths): {2} | Links not followed: {3}" -f ([math]::Round($grandTotalBytes / 1GB, 4)), $flaggedRows.Count, $totalSkippedPaths, $totalLinks) -ForegroundColor Green
if ($totalSkippedPaths -gt 0) {
    Write-Warning "$totalSkippedPaths folder(s) or file(s) could not be read, so the totals above may be too low."
}
Write-Host "Summary CSV: $summaryCsv" -ForegroundColor Green
Write-Host "Flagged CSV: $flaggedCsv" -ForegroundColor Green
exit 0
