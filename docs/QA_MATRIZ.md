# Matriz de Compatibilidade e QA — SOCORRO BOOT (Fase 4)

Este documento é o plano de testes para validar o boot do SOCORRO BOOT em
diferentes firmwares (UEFI e BIOS legado) e configurações de hardware.

## Regras de operação

- **Testes de boot e gravação de USB só em VM ou mídia descartável confirmada.**
- Nunca grave em disco físico real sem confirmação explícita do dispositivo (nome, tamanho, número).
- Todas as observações devem ser comprovadas por comando ou captura de tela.

## Ambiente de teste necessário

| Item | Versão mínima | Status nesta máquina |
|------|---------------|----------------------|
| Windows ADK + WinPE add-on | Windows 10/11 ADK | ❌ Não detectado |
| PEBakery | Última versão estável | ❌ Não detectado |
| QEMU / VirtualBox / VMware / Hyper-V | Qualquer hypervisor com UEFI + BIOS | ❌ Não detectado |
| PowerShell 7 | 7.x | ❌ Apenas PS 5.1 detectado |
| .NET SDK 8 | 8.0+ | ✅ Detectado |

## Matriz de compatibilidade (preencher após testes)

| # | Cenário | Firmware | Disco | Resultado | Observações | Evidência |
|---|---------|----------|-------|-----------|-------------|-----------|
| QA-01 | Boot inicial | UEFI | NVMe | Pendente | | |
| QA-02 | Boot inicial | UEFI | SATA AHCI | Pendente | | |
| QA-03 | Boot inicial | UEFI | RAID/Intel VMD | Pendente | Driver injetado? | |
| QA-04 | Boot inicial | BIOS legado (MBR) | SATA IDE | Pendente | | |
| QA-05 | Boot inicial | BIOS legado (MBR) | NVMe | Pendente | | |
| QA-06 | Launcher abre | UEFI | Qualquer | Pendente | Tema escuro, sem GPU | |
| QA-07 | Launcher abre | BIOS | Qualquer | Pendente | Resolução baixa | |
| QA-08 | Rede cabeada funciona | UEFI | Qualquer | Pendente | ipconfig /all | |
| QA-09 | Wi-Fi funciona | UEFI | Qualquer | Pendente | Driver injetado? | |
| QA-10 | Ferramenta: CPU-Z | UEFI | Qualquer | Pendente | Execução sem erro | |
| QA-11 | Ferramenta: CrystalDiskInfo | UEFI | Qualquer | Pendente | S.M.A.R.T. leitura | |
| QA-12 | Ferramenta: TestDisk | UEFI | Qualquer | Pendente | Detecção de disco | |
| QA-13 | Ferramenta: chntpw | UEFI | Qualquer | Pendente | Aviso legal exibido | |
| QA-14 | Relatório do sistema | UEFI | Qualquer | Pendente | Arquivo salvo no desktop | |
| QA-15 | Reinicialização limpa | UEFI/BIOS | Qualquer | Pendente | Sem residuos | |

## Roteiro de execução (para o usuário)

```powershell
# 1. Build do WinPE (requer ADK + PEBakery + mídia Windows do usuário)
.\scripts\build\build-pe.ps1 `
    -MediaPath "C:\caminho\para\windows.iso" `
    -PEBakeryPath "C:\caminho\para\PEBakery" `
    -OutputPath "output\socorro-boot.iso"

# 2. Verificar hash da ISO
Get-FileHash -Path output\socorro-boot.iso -Algorithm SHA256

# 3. Gravar pendrive (somente mídia descartável confirmada)
.\scripts\usb\make-bootable-usb.ps1 -USBDevice "D:" -ISO "output\socorro-boot.iso"

# 4. Testar em VM (UEFI e BIOS) e preencher a matriz acima
```

## Critério de conclusão da Fase 4

- [ ] Todas as linhas QA-01 a QA-15 preenchidas com resultado
- [ ] Boot confirmado em UEFI e BIOS legado
- [ ] Launcher funcional sem GPU (driver gráfico básico)
- [ ] Pelo menos 1 ferramenta de cada categoria executada com sucesso
- [ ] Nenhum loop infinito ou travamento crítico observado
