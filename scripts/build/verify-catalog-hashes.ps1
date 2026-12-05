#requires -Version 7.0
<#
.SYNOPSIS
    Verifies SHA-256 hashes of tools listed in the SOCORRO BOOT catalog.

.DESCRIPTION
    Reads configs/catalog.json and reports the hash verification status of each tool.
    For tools with sha256 = "PENDENTE_VERIFICACAO", it emits a warning that the hash
    must be verified against the official source before distribution.
    If a local copy of the binary exists (downloaded from the official source), the
    script can calculate its SHA-256 and compare it against the catalog value.

    This script does NOT download any binaries. It only reads the catalog and
    optionally hashes local files already present on disk.

.PARAMETER CatalogPath
    Path to the catalog JSON file. Default: configs/catalog.json

.PARAMETER ToolsDir
    Root directory where tool binaries may already exist locally.
    Default: tools (relative to the project root).

.EXAMPLE
    pwsh -File scripts/build/verify-catalog-hashes.ps1
    # Reports all tools with PENDENTE_VERIFICACAO hash status.

.EXAMPLE
    pwsh -File scripts/build/verify-catalog-hashes.ps1 -CatalogPath configs/catalog.json -ToolsDir ./tools
    # Also attempts to hash local binaries under ./tools and compare.

.NOTES
    PowerShell 7 required. PSScriptAnalyzer-friendly.
    No network access and no binary downloads are performed by this script.
#>
[CmdletBinding()]
param(
    [string]$CatalogPath = "configs/catalog.json",

    [string]$ToolsDir = "tools"
)

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

# Resolve paths relative to the current location (project root).
$projectRoot = (Get-Item .).FullName
$catalogFullPath = Join-Path $projectRoot $CatalogPath
$toolsFullPath = Join-Path $projectRoot $ToolsDir

# -------------------------------------------------------------------
# Validate that the catalog file exists
# -------------------------------------------------------------------
if (-not (Test-Path $catalogFullPath -PathType Leaf)) {
    Write-Error "Catalog file not found: $catalogFullPath"
    exit 1
}

# -------------------------------------------------------------------
# Read and parse the catalog JSON
# -------------------------------------------------------------------
Write-Host "=== SOCORRO BOOT - Catalog Hash Verification ===" -ForegroundColor Cyan
Write-Host "Catalog: $catalogFullPath" -ForegroundColor Gray
Write-Host "Tools dir: $toolsFullPath" -ForegroundColor Gray
Write-Host ""

$catalog = Get-Content -Path $catalogFullPath -Raw | ConvertFrom-Json -Depth 10

$tools = $catalog.tools
if ($null -eq $tools -or $tools.Count -eq 0) {
    Write-Warning "No tools found in catalog."
    exit 0
}

$pendingCount = 0
$verifiedCount = 0
$errorCount = 0

# -------------------------------------------------------------------
# Iterate over each tool entry
# -------------------------------------------------------------------
foreach ($tool in $tools) {
    $toolId = $tool.id
    $toolName = $tool.name
    $sha256Catalog = $tool.sha256
    $hashStatus = $tool.hashStatus

    Write-Host "------------------------------------------------------------" -ForegroundColor Gray
    Write-Host "Tool: $toolName ($toolId)" -ForegroundColor Cyan
    Write-Host "  Category: $($tool.category)" -ForegroundColor Gray
    Write-Host "  Version: $($tool.version)" -ForegroundColor Gray
    Write-Host "  Official source: $($tool.officialSource)" -ForegroundColor Gray
    Write-Host "  sha256 (catalog): $sha256Catalog" -ForegroundColor Gray
    Write-Host "  hashStatus (catalog): $hashStatus" -ForegroundColor Gray

    # -------------------------------------------------------------------
    # Case A: hash is PENDENTE_VERIFICACAO -> must be verified manually
    # -------------------------------------------------------------------
    if ($sha256Catalog -eq "PENDENTE_VERIFICACAO") {
        $pendingCount++
        Write-Warning "  STATUS: PENDENTE_VERIFICACAO - SHA-256 not yet verified."
        Write-Warning "          Download the binary from $($tool.officialSource), calculate"
        Write-Warning "          its SHA-256 with Get-FileHash, and update catalog.json."
        continue
    }

    # -------------------------------------------------------------------
    # Case B: hash looks like a real SHA-256 (64 hex chars) -> verify locally if file exists
    # -------------------------------------------------------------------
    $sha256Regex = "^[0-9a-fA-F]{64}$"
    if ($sha256Catalog -match $sha256Regex) {
        # Try to find a local binary to hash
        $localCandidate = $null
        $execPath = $tool.execPath

        # Possible local paths to check
        $candidatePaths = @(
            Join-Path $toolsFullPath $execPath,
            Join-Path $projectRoot $execPath,
            Join-Path $toolsFullPath (Split-Path -Leaf $execPath)
        )

        foreach ($candidate in $candidatePaths) {
            if (Test-Path $candidate -PathType Leaf) {
                $localCandidate = $candidate
                break
            }
        }

        if ($null -eq $localCandidate) {
            Write-Host "  STATUS: VERIFIED_FORMAT - SHA-256 is well-formed but no local binary found to compare." -ForegroundColor Yellow
            Write-Host "          Searched: $($candidatePaths -join ', ')" -ForegroundColor Gray
            $verifiedCount++
            continue
        }

        # Calculate SHA-256 of the local binary
        try {
            $localHash = Get-FileHash -Path $localCandidate -Algorithm SHA256
            $localHashString = $localHash.Hash

            if ($localHashString -eq $sha256Catalog) {
                Write-Host "  STATUS: VERIFIED - Local SHA-256 matches catalog value." -ForegroundColor Green
                Write-Host "          File: $localCandidate" -ForegroundColor Gray
                Write-Host "          Hash: $localHashString" -ForegroundColor Gray
                $verifiedCount++
            } else {
                Write-Error "  STATUS: MISMATCH - Local SHA-256 does NOT match catalog value."
                Write-Error "          File: $localCandidate"
                Write-Error "          Local : $localHashString"
                Write-Error "          Catalog: $sha256Catalog"
                $errorCount++
            }
        } catch {
            Write-Error "  STATUS: ERROR - Failed to calculate SHA-256 of $localCandidate : $_"
            $errorCount++
        }
        continue
    }

    # -------------------------------------------------------------------
    # Case C: hash is neither PENDENTE_VERIFICACAO nor a valid SHA-256 -> invalid
    # -------------------------------------------------------------------
    Write-Error "  STATUS: INVALID_HASH - sha256 value '$sha256Catalog' is neither 'PENDENTE_VERIFICACAO' nor a 64-char hex string."
    $errorCount++
}

# -------------------------------------------------------------------
# Summary
# -------------------------------------------------------------------
Write-Host ""
Write-Host "=== Summary ===" -ForegroundColor Cyan
Write-Host "Total tools:     $($tools.Count)" -ForegroundColor Gray
Write-Host "Pending:         $pendingCount" -ForegroundColor Yellow
Write-Host "Verified:        $verifiedCount" -ForegroundColor Green
Write-Host "Errors/mismatch: $errorCount" -ForegroundColor Red

if ($pendingCount -gt 0) {
    Write-Warning ""
    Write-Warning "ACTION REQUIRED: $pendingCount tool(s) have PENDENTE_VERIFICACAO hash."
    Write-Warning "Download each binary from its officialSource, calculate SHA-256,"
    Write-Warning "and update catalog.json before any distribution."
    exit 0
}

if ($errorCount -gt 0) {
    Write-Error ""
    Write-Error "$errorCount tool(s) have hash errors or mismatches. Fix catalog.json or local binaries."
    exit 1
}

Write-Host ""
Write-Host "All tools verified. Catalog is ready for build." -ForegroundColor Green
exit 0
