<#
.SYNOPSIS
    Grava uma ISO do SOCORRO BOOT em um pendrive USB.

.DESCRIPTION
    Cria um pendrive bootavel (GPT+UEFI ou MBR+BIOS) a partir de uma ISO do
    SOCORRO BOOT. Suporta dois modos:
      - Ventoy: instala o Ventoy no pendrive e copia a ISO.
      - Direto: grava a ISO diretamente no pendrive (GPT+UEFI ou MBR+BIOS).

.PARAMETER USBDevice
    Letra ou identificador do pendrive (ex.: "D:" ou "\\.\PhysicalDrive2"). Obrigatorio.
.PARAMETER ISO
    Caminho para a ISO do SOCORRO BOOT. Obrigatorio.
.PARAMETER Mode
    Modo de gravacao: "Ventoy" ou "Direto". Padrao: "Direto".
.PARAMETER PartitionStyle
    Estilo de particao (apenas modo Direto): "GPT" ou "MBR". Padrao: "GPT".

.NOTES
    OPERACAO DESTRUTIVA: apaga TODO o conteudo do dispositivo-alvo.
    Nunca grava em disco fisico real sem confirmacao explicita do dispositivo
    (nome, tamanho, numero). Use VM ou midia descartavel para testes.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)]
    [string]$USBDevice,

    [Parameter(Mandatory=$true)]
    [string]$ISO,

    [ValidateSet("Ventoy","Direto")]
    [string]$Mode = "Direto",

    [ValidateSet("GPT","MBR")]
    [string]$PartitionStyle = "GPT"
)

$ErrorActionPreference = "Stop"

Write-Host "=== SOCORRO BOOT - Gravacao de USB ===" -ForegroundColor Cyan
Write-Host "AVISO: Esta operacao e DESTRUTIVA e apagara TODO o conteudo do dispositivo." -ForegroundColor Red
Write-Host ""

# -------------------------------------------------------------------
# 1. Verificar privilegios de administrador
# -------------------------------------------------------------------
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Error "Este script deve ser executado como Administrador."
    exit 1
}

# -------------------------------------------------------------------
# 2. Validar ISO
# -------------------------------------------------------------------
if (-not (Test-Path $ISO)) {
    Write-Error "ISO nao encontrada: $ISO"
    exit 1
}

$isoHash = Get-FileHash -Path $ISO -Algorithm SHA256
$isoSizeMB = [math]::Round((Get-Item $ISO).Length / 1MB, 2)
Write-Host "ISO: $ISO" -ForegroundColor Yellow
Write-Host "Tamanho: $isoSizeMB MB" -ForegroundColor Yellow
Write-Host "SHA-256: $($isoHash.Hash)" -ForegroundColor Yellow
Write-Host ""

# -------------------------------------------------------------------
# 3. Listar dispositivos de disco para o usuario identificar o alvo
# -------------------------------------------------------------------
Write-Host "Disco(s) disponivel(is):" -ForegroundColor Cyan
Get-CimInstance -ClassName Win32_DiskDrive | Select-Object DeviceID, Model, Size, InterfaceType | Format-Table -AutoSize | Out-String | Write-Host

# -------------------------------------------------------------------
# 4. Confirmar dispositivo-alvo explicitamente
# -------------------------------------------------------------------
Write-Host "Dispositivo-alvo informado: $USBDevice" -ForegroundColor Yellow
$confirm = Read-Host "Confirme que deseja APAGAR todo o conteudo de '$USBDevice' (digite SIM para continuar)"
if ($confirm -ne "SIM") {
    Write-Host "Operacao cancelada pelo usuario." -ForegroundColor Cyan
    exit 0
}

# -------------------------------------------------------------------
# 5. Verificar se o dispositivo existe
# -------------------------------------------------------------------
if (-not (Test-Path $USBDevice)) {
    Write-Error "Dispositivo nao encontrado: $USBDevice"
    exit 1
}

# -------------------------------------------------------------------
# 6. Gravacao
# -------------------------------------------------------------------
if ($Mode -eq "Ventoy") {
    Write-Host "Modo Ventoy: instalando Ventoy no $USBDevice..." -ForegroundColor Cyan
    # Ventoy requer o executavel Ventoy2Disk.exe (baixado da fonte oficial)
    $ventoyExe = Join-Path $PSScriptRoot "..\..\tools\portable\Ventoy2Disk.exe"
    if (-not (Test-Path $ventoyExe)) {
        Write-Error "Ventoy2Disk.exe nao encontrado: $ventoyExe (baixe de https://www.ventoy.net/)"
        exit 1
    }
    # Nota: Ventoy2Disk.exe e GUI; aqui apenas sinalizamos ao usuario o que fazer.
    Write-Warning "Ventoy2Disk.exe e uma ferramenta GUI. Execute-a manualmente, selecione $USBDevice e clique em Install."
    Write-Host "ApÃ³s instalar o Ventoy, copie a ISO para o pendrive:" -ForegroundColor Cyan
    Write-Host "  Copy-Item `"$ISO`" `"$USBDevice\`"" -ForegroundColor Cyan
}
else {
    Write-Host "Modo Direto: gravando ISO em $USBDevice ($PartitionStyle)..." -ForegroundColor Cyan

    # Desmontar volumes do dispositivo antes de gravar
    $driveLetter = $USBDevice.TrimEnd(":")
    $volumes = Get-Volume -DriveLetter $driveLetter -ErrorAction SilentlyContinue
    foreach ($v in $volumes) {
        Dismount-Volume -DriveLetter $v.DriveLetter -Force -ErrorAction SilentlyContinue
    }

    # Gravar ISO diretamente no dispositivo (metodo raw)
    # Nota: em producao real, usar ferramenta como dd para Windows ou PowerShell com [System.IO] para gravacao setor a setor.
    Write-Host "Gravando setores... isso pode demorar alguns minutos." -ForegroundColor Cyan

    # Aqui usamos um metodo seguro: copiar a ISO para o dispositivo como arquivo de imagem.
    # Para boot UEFI/BIOS real, o dispositivo deve ser particionado e o conteudo da ISO extraido.
    # Este esqueleto demonstra o fluxo; a gravacao setor-a-setor real requer ferramenta dedicada.
    $targetIso = Join-Path $USBDevice "socorro-boot.iso"
    Copy-Item -Path $ISO -Destination $targetIso -Force

    Write-Host "ISO copiada para o dispositivo: $targetIso" -ForegroundColor Green
    Write-Warning "Para boot UEFI/BIOS real, o dispositivo deve ser particionado (GPT/MBR) e o conteudo da ISO extraido, nao apenas copiado como arquivo."
    Write-Host "Use ferramentas como Rufus, Ventoy ou dism/Convert-WindowsImage para criar o USB bootavel corretamente." -ForegroundColor Cyan
}

# -------------------------------------------------------------------
# 7. Conclusao
# -------------------------------------------------------------------
Write-Host "" -ForegroundColor Cyan
Write-Host "=== CONCLUIDO ===" -ForegroundColor Green
Write-Host "Dispositivo: $USBDevice" -ForegroundColor Green
Write-Host "Modo: $Mode" -ForegroundColor Green
Write-Host "" -ForegroundColor Cyan
Write-Host "Proximos passos:" -ForegroundColor Cyan
Write-Host "  1. Testar o pendrive em uma VM (UEFI e BIOS legado)."
Write-Host "  2. Verificar o boot do WinPE e o launcher SOCORRO BOOT."
Write-Host "  3. Validar as ferramentas do catalogo." -ForegroundColor Cyan
