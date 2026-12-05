# Decisões de Design — SOCORRO BOOT

| Decisão | Justificativa | Status |
|---------|---------------|--------|
| Base de boot: Windows PE via Windows ADK + WinPE add-on | Padrão da Microsoft para ambientes de recuperação Windows; compatível com drivers NVMe/RAID/USB 3 | Confirmado |
| Motor de build: PEBakery / PhoenixPE / Win11PE SE | Reaproveita motor existente, menos trabalho inicial, comunidade ativa | Confirmado (Fase 0) |
| Launcher: C# publicação autossuficiente (single-file) | Sem runtime extra no WinPE, baixo consumo de RAM, familiar no ecossistema Windows | Confirmado (Fase 0) |
| Multiboot: Ventoy + script próprio de gravação USB | Máxima flexibilidade; Ventoy para ISOs, script próprio para controle total UEFI/BIOS | Confirmado (Fase 0) |
| Não redistribuir WIM da Microsoft | Licenciamento rígido; build usa mídia do próprio usuário | Regra imutável |
| Ferramentas de senha com aviso legal | Uso responsável; apenas equipamento próprio ou autorizado | Regra imutável |
| Catálogo em JSON Schema validado | Atualização fácil sem refazer tudo; rastreabilidade de versões e hashes | Confirmado |
| Código/identificadores em inglês; UI e docs em pt-BR | Padronização técnica e acessibilidade para usuários brasileiros | Regra do projeto |

## Registrado em

- `docs/ARCHITECTURE.md`
- `docs/DECISIONS.md` (este arquivo)
- `docs/PROGRESS.md`
- `docs/SECURITY.md`
