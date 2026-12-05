# Guia de Build Reprodutível — SOCORRO BOOT

Este documento descreve como gerar a mesma ISO do SOCORRO BOOT a partir do
repositório + a mídia Windows do próprio usuário.

## Pré-requisitos

1. **Windows ADK** (Assessment and Deployment Kit) com WinPE add-on.
   - Baixe do site oficial da Microsoft.
   - Verifique SHA-256 do instalador.
2. **PEBakery** (ou PhoenixPE / Win11PE SE).
   - Baixe do site oficial do PEBakery.
3. **Mídia Windows do usuário** (ISO do Windows 10/11).
   - Fornecida pelo usuário; nunca redistribuída pelo projeto.
   - Verifique SHA-256 da ISO da Microsoft.
4. **.NET SDK 8** (para compilar o launcher C#).
   - Baixo de dotnet.microsoft.com.

## Passos da build

```powershell
# 1. Entre na pasta do projeto
cd C:\Users\Administrador\Documents\LDC\PROJETOS\winrescue

# 2. Compile o launcher C# (saída em src/launcher/bin/Release/)
dotnet build src/launcher/SocorroBoot.csproj -c Release -r win-x64 --self-contained

# 3. Execute o build do WinPE (requer ADK + PEBakery + mídia do usuário)
.\scripts\build\build-pe.ps1 `
    -MediaPath "C:\caminho\para\windows.iso" `
    -PEBakeryPath "C:\caminho\para\PEBakery" `
    -OutputPath "output\socorro-boot.iso"

# 4. Verifique o hash SHA-256 da ISO gerada
Get-FileHash output\socorro-boot.iso -Algorithm SHA256
```

## Saída esperada

- `output\socorro-boot.iso` — imagem bootável UEFI + BIOS legado.
- Hash SHA-256 exibido ao final do build para verificação de integridade.

## Limitações

- Sem Windows ADK / PEBakery / mídia Windows nesta máquina de desenvolvimento.
- Build real de WinPE exige o ambiente completo listado acima.
