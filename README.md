# SOCORRO BOOT

**SOCORRO BOOT** é um toolkit bootável (USB/ISO) para diagnosticar, reparar e
recuperar PCs Windows, com launcher moderno, catálogo de ferramentas
atualizável e diagnóstico guiado por sintomas. Alternativa ao Hiren's BootCD
PE, focada em técnicos de TI.

> **Projeto pessoal em desenvolvimento.** Use apenas em equipamentos de sua
> propriedade ou com autorização expressa do proprietário.

---

## O que a ferramenta faz

O SOCORRO BOOT inicializa um ambiente **Windows PE** (WinPE) a partir de um
pendrive ou ISO e apresenta um launcher gráfico com:

| Funcção | Descrição |
|---------|-----------|
| **Diagnóstico guiado** | Selecione o sintoma ("PC não liga", "lento", "disco com erro", "arquivos perdidos", "esqueci a senha") e o launcher sugere a ferramenta certa. |
| **Catálogo de ferramentas** | CPU-Z, CrystalDiskInfo, MemTest86, TestDisk, PhotoRec, Rufus, Ventoy e chntpw, organizadas por categoria. |
| **Relatório do sistema** | Gera um relatório com `systeminfo`, `ipconfig /all`, `sfc /verifyonly`, `DISM /CheckHealth` e `wmic`, salvo no desktop do WinPE. |
| **Execução direta** | Cada ferramenta pode ser executada individualmente com um clique. |
| **Aviso legal** | Exibido no rodapé e antes de ações sensíveis (redefinição de senha). |

---

## Modos de uso

O SOCORRO BOOT pode ser iniciado de duas formas:

### 1. Modo Bootável (pendrive USB ou ISO) — modo principal

Ideal para PCs que **não iniciam o Windows**. Você grava a imagem em um
pendrive e inicializa o computador a partir dele.

**Passos:**
1. Gere a ISO com o build do WinPE (requer Windows ADK + PEBakery + mídia
   Windows do próprio usuário).
2. Grave a ISO em um pendrive (Ventoy ou gravação direta GPT+UEFI / MBR+BIOS).
3. Reinicie o PC alvo e selecione o pendrive no menu de boot (F12, F2, Esc ou Del).
4. O WinPE carrega e o launcher SOCORRO BOOT abre automaticamente.

Consulte:
- [`docs/BUILD.md`](docs/BUILD.md) — guia de build reprodutível
- [`docs/BOOTUSB.md`](docs/BOOTUSB.md) — criação de pendrive bootável

### 2. Modo Direto no Windows (launcher autônomo)

Para **testes e desenvolvimento**, você pode compilar e executar o launcher C#
diretamente em uma instalação do Windows, sem precisar de WinPE.

**Passos:**
```powershell
# Entre na pasta do projeto
cd C:\caminho\para\SOCORRO-BOOT

# Compile o launcher
dotnet build src/launcher/SocorroBoot.csproj -c Release

# Execute o launcher diretamente
.\src\launcher\bin\Release\net8.0-windows\win-x64\SocorroBoot.exe
```

> ⚠️ No modo direto, apenas as ferramentas já disponíveis no Windows (sfc, dism,
> chkdsk, ipconfig, etc.) funcionarão. Ferramentas de terceiros (CPU-Z,
> TestDisk, etc.) precisam ser baixadas e colocadas nas pastas de `tools/`.

---

## Requisitos para build

| Item | Versão | Obrigatório |
|------|--------|-------------|
| Windows ADK + WinPE add-on | Windows 10/11 | ✅ Para build da ISO |
| PEBakery | Última versão estável | ✅ Para build da ISO |
| .NET SDK 8 | 8.0+ | ✅ Para compilar o launcher |
| Mídia Windows (ISO do usuário) | Windows 10/11 | ✅ Fonte do boot.wim (não redistribuída pelo projeto) |
| PowerShell 7 | 7.x | ✅ Para os scripts de build |

---

## Começando (guia rápido)

```powershell
# 1. Clone o repositório
git clone https://github.com/LucasdoCondo/SOCORRO-BOOT.git
cd SOCORRO-BOOT

# 2. Compile o launcher (modo direto, sem WinPE)
dotnet build src/launcher/SocorroBoot.csproj -c Release

# 3. Execute o launcher para testar
.\src\launcher\bin\Release\net8.0-windows\win-x64\SocorroBoot.exe

# 4. Para gerar a ISO bootável (requer ADK + PEBakery + ISO do Windows)
.\scripts\build\build-pe.ps1 `
    -MediaPath "C:\caminho\para\windows.iso" `
    -PEBakeryPath "C:\caminho\para\PEBakery" `
    -OutputPath "output\socorro-boot.iso"

# 5. Grave o pendrive (somente mídia descartável confirmada)
.\scripts\usb\make-bootable-usb.ps1 -USBDevice "D:" -ISO "output\socorro-boot.iso"
```

> **Aviso de segurança:** a gravação de USB é destrutiva e apaga TODO o
> conteúdo do dispositivo. Nunca grave em disco físico real sem confirmação
> explícita do dispositivo (nome, tamanho, número). Use VM ou mídia
> descartável para testes.

---

## Catálogo de ferramentas

O catálogo (`configs/catalog.json`) lista 8 ferramentas com versão, fonte
oficial, licença e status de verificação SHA-256:

| Ferramenta | Categoria | Fonte oficial | SHA-256 | Status |
|------------|-----------|---------------|---------|--------|
| CPU-Z | Diagnóstico | cpuid.com | Pendente | ⏳ |
| CrystalDiskInfo | Diagnóstico | crystalmark.info | Pendente | ⏳ |
| MemTest86 | Diagnóstico | memtest86.com | Pendente | ⏳ |
| TestDisk | Recuperação de dados | cgsecurity.org | Pendente | ⏳ |
| PhotoRec | Recuperação de dados | cgsecurity.org | Pendente | ⏳ |
| Rufus | Sistema | rufus.ie | Pendente | ⏳ |
| Ventoy | Sistema | ventoy.net | Pendente | ⏳ |
| chntpw | Redefinição de senha | github.com/poggio/chntpw | Pendente | ⏳ |

> Antes de distribuir, verifique o SHA-256 de cada binário na fonte oficial
> (`docs/VERIFICACAO_SHA256.md`).

---

## Regras rígidas de licença

- **Não redistribuir** arquivos prontos da Microsoft (WIM/WinPE). O build usa
  a mídia Windows do próprio usuário.
- Ferramentas de terceiros só são incluídas se a licença permitir
  redistribuição, baixadas da fonte oficial com verificação de SHA-256.
- Sem cracks, keygens, versões piratas ou "portables" de origem desconhecida.
- Ferramentas de redefinição de senha (chntpw) incluem aviso legal: uso apenas
  em equipamento próprio ou com autorização expressa.

---

## Estrutura do repositório

```
SOCORRO-BOOT/
├── src/launcher/           # Launcher C# (WinPE, tema escuro, catálogo)
├── src/shared/             # Carregador e validador de catálogo
├── src/winpe/              # Personalização WinPE (startnet.cmd, drivers)
├── configs/                # catalog.schema.json, catalog.json
├── scripts/build/          # build-pe.ps1, pebakery-script.script, verify-catalog-hashes.ps1
├── scripts/usb/            # make-bootable-usb.ps1 (Ventoy + direto)
├── docs/                   # Documentação (pt-BR)
├── .gitignore              # Não versionar segredos, ISOs, WIMs, binários
└── README.md               # Este arquivo
```

---

## Documentação detalhada

| Documento | Conteúdo |
|-----------|----------|
| [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) | Arquitetura e camadas |
| [`docs/DECISIONS.md`](docs/DECISIONS.md) | Decisões de design |
| [`docs/PROGRESS.md`](docs/PROGRESS.md) | Progresso por fase |
| [`docs/SECURITY.md`](docs/SECURITY.md) | Política de segurança e cadeia de suprimentos |
| [`docs/USO.md`](docs/USO.md) | Guia de uso do toolkit |
| [`docs/BOOTUSB.md`](docs/BOOTUSB.md) | Criação de pendrive bootável |
| [`docs/BUILD.md`](docs/BUILD.md) | Guia de build reprodutível |
| [`docs/ROADMAP.md`](docs/ROADMAP.md) | Planejamento de versões |
| [`docs/VERIFICACAO_SHA256.md`](docs/VERIFICACAO_SHA256.md) | Runbook de verificação SHA-256 |
| [`docs/QA_MATRIZ.md`](docs/QA_MATRIZ.md) | Matriz de compatibilidade UEFI/BIOS |
| [`docs/REVISAO_SEGURANCA_FINAL.md`](docs/REVISAO_SEGURANCA_FINAL.md) | Auditoria de segurança final |

---

## Aviso legal

O SOCORRO BOOT é fornecido "como está", sem garantias. Use apenas em
computadores de sua propriedade ou com autorização expressa do proprietário.
O projeto não se responsabiliza por danos, perda de dados ou uso indevido.
Ferramentas de redefinição de senha podem bloquear acesso a dados criptografados
(EFS, BitLocker, senhas salvas).
