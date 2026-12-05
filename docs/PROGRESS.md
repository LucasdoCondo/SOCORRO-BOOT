# Progresso — SOCORRO BOOT

## Fases concluídas

| Fase | Escopo | Status | Commit |
|------|--------|--------|--------|
| Fase 0 | Fundação: estrutura, docs, .gitignore, README | ✅ | cf3316d |
| Fase 1 | Launcher C# com diagnóstico guiado por sintomas + relatório do sistema | ✅ | d058df0 |
| Fase 2 | Build PEBakery + scripts USB, drivers, validação de sintaxe PS | ✅ | 38c13fd / 9f1af5f |
| Fase 3 | SHA-256 verificado | ⚠️ Preparado (runbook criado) | — |
| Fase 4 | QA em VM (UEFI/BIOS) + matriz de compatibilidade | ⚠️ Preparado (matriz criada) | — |
| Fase 5 | Revisão de segurança final + entrega | ⚠️ Preparado (revisão criada) | — |

## Limitações de ambiente (bloqueadores para fases 3, 4, 5)

| Limitação | Impacto | Como resolver |
|-----------|---------|---------------|
| Não foi possível baixar binários oficiais | SHA-256 de 8 ferramentas permanece `PENDENTE_VERIFICACAO` | Usuário executa `docs/VERIFICACAO_SHA256.md` |
| Windows ADK não detectado | Build real de WinPE não testado | Instalar ADK + WinPE add-on |
| PEBakery não detectado | Script `.script` não executado | Instalar PEBakery |
| QEMU/VirtualBox não detectados | Teste de boot em UEFI/BIOS não executado | Instalar hypervisor, rodar `docs/QA_MATRIZ.md` |
| PowerShell 5.1 (não 7) | Scripts com `#requires -Version 7.0` não rodam aqui | Instalar PowerShell 7 |

## Próximos passos (usuário)

1. **Fase 3:** Executar `docs/VERIFICACAO_SHA256.md` — baixar cada binário da `officialSource`, calcular `Get-FileHash`, atualizar `configs/catalog.json`
2. **Fase 4:** Executar `docs/QA_MATRIZ.md` — build WinPE, gravar USB, testar em VM UEFI/BIOS
3. **Fase 5:** Revisar `docs/REVISAO_SEGURANCA_FINAL.md`, corrigir itens pendentes, criar tag final

## Estado do repositório

- Branch: `fase-0-fundacao`
- Working tree: limpo
- Tag `v1.0.0`: aponta para cf3316d (fase 0)
- Total de arquivos rastreados: 34 (sem binários, ISOs, WIMs, caches nem segredos)
