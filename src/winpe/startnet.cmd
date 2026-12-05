@echo off
:: startnet.cmd — Inicialização do WinPE no SOCORRO BOOT
:: Executa automaticamente ao iniciar o ambiente WinPE.

:: Definir codificação para pt-BR
chcp 65001 >nul
set PATH=%PATH%;%SystemRoot%\System32;%SystemRoot%;%SystemRoot%\System32\Wbem

:: Iniciar o launcher SOCORRO BOOT
:: O launcher está em: %SystemDrive%\Program Files\SocorroBoot\SocorroBoot.exe
if exist "%SystemDrive%\Program Files\SocorroBoot\SocorroBoot.exe" (
    echo Iniciando SOCORRO BOOT...
    start "" "%SystemDrive%\Program Files\SocorroBoot\SocorroBoot.exe"
) else (
    echo Launcher SOCORRO BOOT não encontrado.
    echo Verifique se o build incluiu o executável em Program Files\SocorroBoot.
    pause
)

:: Manter a sessão aberta (opcional, para depuração)
:: pause
