#requires -Version 7.0
<#
.SYNOPSIS
    Build de WinPE do SOCORRO BOOT usando PEBakery + Windows ADK.

.DESCRIPTION
    Gera uma imagem ISO bootavel (UEFI + BIOS legado) do SOCORRO BOOT a partir
    da mÃ­dia Windows do proprio usuario. NAO redistribui WIM/WinPE da Microsoft.

.PARAMETER MediaPath
    Caminho para a ISO do Windows (fornecida pelo usuario). Obrigatorio.
.PARAMETER PEBakeryPath
    Pasta onde o PEBakery esta instalado. Obrigatorio.
.PARAMETER OutputPath
    Caminho de saida da ISO gerada. Padrao: output\socorro-boot.iso
.PARAMETER WorkDir
    Diretorio de trabalho temporario dentro do repositorio. Padrao: ./winpe_temp
.PARAMETER LauncherPath
    Caminho para o launcher C# ja compilado (SocorroBoot.exe).
    Padrao: ./src/launcher/bin/Release/net8.0-windows/win-x64\SocorroBoot.exe
.PARAMETER CatalogPath
    Caminho para configs/catalog.json. Padrao: ./configs/catalog.json
.PARAMETER DriversDir
    Pasta contendo os drivers a injetar. Padrao: ./src/winpe/drivers

.NOTES
    Requer: Windows ADK com WinPE add-on, PEBakery, .NET SDK 8 (launcher),
    mÃ­dia Windows do usuario. Executar como Administrador.
    Nenhuma gravacao em disco fisico e feita sem confirmacao explicita.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string] $MediaPath,

    [Parameter(Mandatory = $true)]
    [string] $PEBakeryPath,

    [string] $OutputPath = "output\socorro-boot.iso",

    [string] $WorkDir = "winpe_temp",

    [string] $LauncherPath = "src\launcher\bin\Release\net8.0-windows\win-x64\SocorroBoot.exe",

    [string] $CatalogPath = "configs\catalog.json",

    [string] $DriversDir = "src\winpe\drivers"
)

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

Write-Host "=== SOCORRO BOOT - Build de WinPE ===" -ForegroundColor Cyan
Write-Host ""

# -------------------------------------------------------------------
# 1. Verificar privilegios de administrador
# -------------------------------------------------------------------
$currentPrincipal = [Security.Principal.WindowsPrincipal]::new([Security.Principal.WindowsIdentity]::GetCurrent())
$isAdmin = $currentPrincipal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Error "Este script deve ser executado como Administrador."
    exit 1
}

# -------------------------------------------------------------------
# 2. Resolver caminhos absolutos a partir da raiz do repositorio
# -------------------------------------------------------------------
$projectRoot = (Get-Item ".").FullName

function Resolve-ProjectPath {
    param([string] $RelativePath)
    $combined = Join-Path -Path $projectRoot -ChildPath $RelativePath
    return (Resolve-Path -Path $combined -ErrorAction SilentlyContinue)
}

$resolvedMediaPath = (Resolve-Path -Path $MediaPath -ErrorAction SilentlyContinue)
$resolvedPEBakeryPath = (Resolve-Path -Path $PEBakeryPath -ErrorAction SilentlyContinue)
$resolvedLauncherPath = (Resolve-ProjectPath -RelativePath $LauncherPath)
$resolvedCatalogPath = (Resolve-ProjectPath -RelativePath $CatalogPath)
$resolvedDriversDir = (Resolve-ProjectPath -RelativePath $DriversDir)
$resolvedOutputPath = (Resolve-Path -Path $OutputPath -ErrorAction SilentlyContinue)

# -------------------------------------------------------------------
# 3. Validar entradas obrigatorias
# -------------------------------------------------------------------
if (-not $resolvedMediaPath) {
    Write-Error "Midia Windows nao encontrada: $MediaPath"
    exit 1
}

$bootWimPath = Join-Path -Path $resolvedMediaPath -ChildPath "sources\boot.wim"
if (-not (Test-Path -Path $bootWimPath)) {
    Write-Error "boot.wim nao encontrado na midia: $bootWimPath"
    Write-Host "Forneca uma ISO/imagem do Windows que contenha sources\boot.wim." -ForegroundColor Yellow
    exit 1
}

if (-not $resolvedPEBakeryPath) {
    Write-Error "PEBakery nao encontrado: $PEBakeryPath"
    exit 1
}

if (-not $resolvedLauncherPath) {
    Write-Error "Launcher nao encontrado: $LauncherPath"
    Write-Host "Compile o launcher primeiro: dotnet build src/launcher/SocorroBoot.csproj -c Release" -ForegroundColor Yellow
    exit 1
}

if (-not $resolvedCatalogPath) {
    Write-Error "Catalogo nao encontrado: $CatalogPath"
    exit 1
}

# -------------------------------------------------------------------
# 4. Detectar Windows ADK (ferramentas DISM)
# -------------------------------------------------------------------
$adkCandidatePaths = @(
    "C:\Program Files (x86)\Windows Kits\10\Assessment and Deployment Kit",
    "C:\Program Files\Windows Kits\10\Assessment and Deployment Kit",
    "C:\Program Files (x86)\Windows Kits\11\Assessment and Deployment Kit",
    "C:\Program Files\Windows Kits\11\Assessment and Deployment Kit"
)

$adkFound = $false
foreach ($candidate in $adkCandidatePaths) {
    if (Test-Path -Path $candidate) {
        $adkFound = $true
        Write-Host "Windows ADK detectado: $candidate" -ForegroundColor Green
        break
    }
}

if (-not $adkFound) {
    Write-Error "Windows ADK nao encontrado em nenhum dos caminhos padrao."
    Write-Host "Instale o Windows ADK com o WinPE add-on e aponte PEBakeryPath corretamente." -ForegroundColor Yellow
    exit 1
}

# Verificar se DISM esta disponivel (ferramenta essencial do ADK)
$dismExe = Get-Command -Name "dism.exe" -ErrorAction SilentlyContinue
if (-not $dismExe) {
    $dismCandidates = Get-ChildItem -Path $adkCandidatePaths -Filter "dism.exe" -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($dismCandidates) {
        Write-Host "DISM localizado: $($dismCandidates.FullName)" -ForegroundColor Green
    } else {
        Write-Warning "DISM nao encontrado no PATH nem no ADK detectado."
    }
}

# -------------------------------------------------------------------
# 5. Verificar executavel do PEBakery
# -------------------------------------------------------------------
$pebakeryExe = Join-Path -Path $resolvedPEBakeryPath -ChildPath "PEBakery.exe"
if (-not (Test-Path -Path $pebakeryExe)) {
    $candidates = Get-ChildItem -Path $resolvedPEBakeryPath -Filter "*.exe" -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($candidates) {
        $pebakeryExe = $candidates.FullName
    } else {
        Write-Error "PEBakery.exe nao encontrado em: $resolvedPEBakeryPath"
        exit 1
    }
}
Write-Host "PEBakery: $pebakeryExe" -ForegroundColor Green

# -------------------------------------------------------------------
# 6. Verificar script PEBakery
# -------------------------------------------------------------------
$peScript = Join-Path -Path $projectRoot -ChildPath "scripts\build\pebakery-script.script"
if (-not (Test-Path -Path $peScript)) {
    Write-Error "Script PEBakery nao encontrado: $peScript"
    exit 1
}

# -------------------------------------------------------------------
# 7. Verificar launcher e catalogo
# -------------------------------------------------------------------
if (-not (Test-Path -Path $resolvedLauncherPath)) {
    Write-Error "Launcher nao encontrado: $resolvedLauncherPath"
    exit 1
}
if (-not (Test-Path -Path $resolvedCatalogPath)) {
    Write-Error "Catalogo nao encontrado: $resolvedCatalogPath"
    exit 1
}

# -------------------------------------------------------------------
# 8. Hash da midia de origem (rastreabilidade / integridade)
# -------------------------------------------------------------------
$mediaHash = Get-FileHash -Path $resolvedMediaPath -Algorithm SHA256
Write-Host "Midia Windows: $resolvedMediaPath" -ForegroundColor Yellow
Write-Host "SHA-256 da midia: $($mediaHash.Hash)" -ForegroundColor Yellow

# -------------------------------------------------------------------
# 9. Preparar diretorios de trabalho (apenas dentro do repositorio)
# -------------------------------------------------------------------
$resolvedWorkDir = (Resolve-ProjectPath -RelativePath $WorkDir)
if (Test-Path -Path $resolvedWorkDir) {
    Remove-Item -Recurse -Force -Path $resolvedWorkDir | Out-Null
}
New-Item -ItemType Directory -Path $resolvedWorkDir -Force | Out-Null

$outputDir = Split-Path -Parent -Path $resolvedOutputPath
if ($outputDir -and -not (Test-Path -Path $outputDir)) {
    New-Item -ItemType Directory -Path $outputDir -Force | Out-Null
}

# -------------------------------------------------------------------
# 10. Executar PEBakery
# -------------------------------------------------------------------
Write-Host "Executando PEBakery... isso pode demorar varios minutos." -ForegroundColor Cyan

$pebArgs = @(
    "/script", $peScript,
    "/media", $resolvedMediaPath,
    "/workdir", $resolvedWorkDir,
    "/output", $resolvedOutputPath
)

try {
    & $pebakeryExe @pebArgs
    $pebakeryExitCode = $LASTEXITCODE
    if ($pebakeryExitCode -ne 0) {
        Write-Error "PEBakery falhou com codigo de saida $pebakeryExitCode"
        exit $pebakeryExitCode
    }
} catch {
    Write-Error "Excecao ao executar PEBakery: $_"
    exit 1
}

# -------------------------------------------------------------------
# 11. Verificar saida
# -------------------------------------------------------------------
if (-not (Test-Path -Path $resolvedOutputPath)) {
    Write-Error "ISO nao gerada: $resolvedOutputPath"
    exit 1
}

$isoHash = Get-FileHash -Path $resolvedOutputPath -Algorithm SHA256
$isoSizeMB = [math]::Round(((Get-Item -Path $resolvedOutputPath).Length) / 1MB, 2)

Write-Host "" -ForegroundColor Cyan
Write-Host "=== BUILD CONCLUIDO ===" -ForegroundColor Green
Write-Host "ISO: $resolvedOutputPath" -ForegroundColor Green
Write-Host "Tamanho: $isoSizeMB MB" -ForegroundColor Green
Write-Host "SHA-256: $($isoHash.Hash)" -ForegroundColor Green
Write-Host "" -ForegroundColor Cyan
Write-Host "Proximos passos:" -ForegroundColor Cyan
Write-Host "  1. Verificar o hash SHA-256 antes de distribuir."
Write-Host "  2. Gravar em pendrive com scripts\usb\make-bootable-usb.ps1 (somente midia descartavel confirmada)."
Write-Host "  3. Testar em VM (UEFI e BIOS legado)." -ForegroundColor Cyan
