# Arquitetura — SOCORRO BOOT

O SOCORRO BOOT segue uma arquitetura modular em camadas, projetada para boot
em UEFI e BIOS legado, com suporte a Secure Boot (quando a mídia de origem o
permitir), NVMe/RAID/Intel VMD/USB 3, Wi-Fi e rede cabeada.

```
socorro-boot/
├── src/launcher/           # Launcher C# (WinPE): menu, busca, categorias, logs, aviso legal
├── src/shared/             # Carregador e validador de catalog.json
├── src/winpe/              # Personalização WinPE: drivers, startnet.cmd, wallpaper
├── configs/                # catalog.schema.json, catalog.json (validado)
├── scripts/build/          # PEBakery + PowerShell: build-pe.ps1, PEBakery .script
├── scripts/usb/            # make-bootable-usb.ps1: Ventoy + gravação direta GPT/MBR
├── tools/portable/         # Referências (hashes) a ferramentas portáveis (sem binários no git)
├── docs/                   # Documentação em pt-BR
├── tests/                  # QA: matriz UEFI/BIOS, hardware real
└── releases/               # Artefatos de build (ISO, hashes)
```

## Fluxo de build

1. Usuário fornece mídia Windows (ISO) — nunca redistribuída pelo projeto.
2. `build-pe.ps1` verifica Windows ADK + PEBakery, monta WinPE a partir da mídia.
3. Drivers (NVMe, RAID, Intel VMD, USB 3) são injetados.
4. Launcher C# e ferramentas do catálogo são copiados para o WinPE.
5. WIM/ISO de saída é gerada com hash SHA-256 exibido.
6. `make-bootable-usb.ps1` grava em pendrive (Ventoy ou direto UEFI/BIOS).

## Launcher (WinPE)

- Binário C# single-file, self-contained, sem .NET runtime no WinPE.
- Tema escuro, suporte a teclado/mouse/touch, driver gráfico básico.
- Categorias: Diagnóstico, Reparo, Recuperação de Dados, Redefinição de Senha, Rede, Ferramentas.
- Busca, favoritos e descrição de cada ferramenta em pt-BR.
- Assistente de diagnóstico guiado ("o PC não liga", "lento", "disco com erro", "sem Windows", "esqueci a senha").
- Aviso legal visível para ferramentas de senha e recuperação de dados.

## Catálogo de ferramentas

`configs/catalog.json` é versionado e validado por `configs/catalog.schema.json`.
Cada entrada inclui: id, nome, categoria, versão, fonte oficial, SHA-256, licença,
redistribuível, arquitetura, caminho de execução, descrição pt-BR, requer admin, aviso legal.

## Segurança

- Nenhum binário grande versionado no Git (use releases/artefatos).
- SHA-256 verificado na fonte oficial para cada ferramenta.
- Assinatura verificada quando existir.
- Sem ferramentas ofensivas, malware ou utilitários cuja função principal seja burlar licenciamento.
