# Verificação de Integridade SHA-256 — SOCORRO BOOT (Fase 3)

Este documento é o runbook para verificar o hash SHA-256 de cada ferramenta do
catálogo (`configs/catalog.json`) e atualizá-lo com o valor real antes de
qualquer distribuição.

## Regras de ouro

- **Nunca invente hashes.** Calcule sempre a partir do binário baixado da fonte oficial.
- **Baixe da `officialSource` listada no catálogo.** Não use espelhos não oficiais.
- **Verifique a assinatura digital** quando existir (Authenticode/GPG).
- Ferramentas com `redistributable: false` não podem ser empacotadas no ISO; devem ser baixadas pelo usuário final ou referenciadas por link.

## Passo a passo (PowerShell)

```powershell
# 1. Entre na pasta do projeto
cd C:\Users\Administrador\Documents\LDC\PROJETOS\winrescue

# 2. Baixe o binário da fonte oficial (exemplo para CPU-Z)
#    Acesse https://www.cpuid.com/softwares/cpu-z.html e baixe o instalador/zip oficial
#    Salve em: tools/diagnostic/cpu-z/cpuz.exe (ou o caminho do execPath)

# 3. Calcule o SHA-256
Get-FileHash -Path "tools/diagnostic/cpu-z/cpuz.exe" -Algorithm SHA256

# 4. Atualize configs/catalog.json:
#    - sha256: "<hash de 64 hex>"
#    - hashStatus: "VERIFIED"
#    - version: "<versão real do baixado>"

# 5. Repita para cada ferramenta (veja tabela abaixo)

# 6. Valide o catálogo
python src/shared/catalog_loader.py configs/catalog.json configs/catalog.schema.json
```

## Tabela de verificação (8 ferramentas)

| # | Ferramenta | officialSource | execPath | sha256 | hashStatus | Verificado em |
|---|------------|----------------|----------|--------|------------|---------------|
| 1 | cpu-z | https://www.cpuid.com/softwares/cpu-z.html | tools/diagnostic/cpu-z/cpuz.exe | PENDENTE_VERIFICACAO | PENDENTE | |
| 2 | crystaldiskinfo | https://crystalmark.info/en/software/crystaldiskinfo/ | tools/diagnostic/crystaldiskinfo/DiskInfo64.exe | PENDENTE_VERIFICACAO | PENDENTE | |
| 3 | memtest86 | https://www.memtest86.com/download/ | tools/diagnostic/memtest86/memtest86-free-usb.img | PENDENTE_VERIFICACAO | PENDENTE | |
| 4 | testdisk | https://www.cgsecurity.org/wiki/TestDisk_Download | tools/data-recovery/testdisk/testdisk_win.exe | PENDENTE_VERIFICACAO | PENDENTE | |
| 5 | photorec | https://www.cgsecurity.org/wiki/PhotoRec_Download | tools/data-recovery/photorec/photorec_win.exe | PENDENTE_VERIFICACAO | PENDENTE | |
| 6 | rufus | https://rufus.ie/ | tools/system/rufus/rufus.exe | PENDENTE_VERIFICACAO | PENDENTE | |
| 7 | ventoy | https://www.ventoy.net/en/download.html | tools/system/ventoy/Ventoy2Disk.exe | PENDENTE_VERIFICACAO | PENDENTE | |
| 8 | chntpw | https://github.com/poggio/chntpw | tools/password-reset/chntpw/chntpw.exe | PENDENTE_VERIFICACAO | PENDENTE | |

## Critério de conclusão da Fase 3

- [ ] Todas as 8 ferramentas têm `sha256` com 64 caracteres hex (não `PENDENTE_VERIFICACAO`)
- [ ] Todas as 8 ferramentas têm `hashStatus: "VERIFIED"`
- [ ] `python src/shared/catalog_loader.py configs/catalog.json configs/catalog.schema.json` retorna OK
- [ ] Assinatura digital verificada quando disponível (Authenticode/GPG)
- [ ] Versões `version` conferidas e atualizadas se necessário

## Script auxiliar (já no repositório)

`scripts/build/verify-catalog-hashes.ps1` — lê o catálogo e reporta quais entradas ainda estão pendentes.

```powershell
pwsh -File scripts/build/verify-catalog-hashes.ps1 -CatalogPath configs/catalog.json
```
