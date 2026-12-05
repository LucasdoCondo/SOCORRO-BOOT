# Pendrive Bootável — SOCORRO BOOT

Crie um pendrive bootável com o SOCORRO BOOT para diagnosticar e reparar PCs
que não iniciam o Windows (estilo Hiren's Boot CD).

## Pré-requisitos

- ISO do SOCORRO BOOT gerada pelo build (`scripts\build\build-pe.ps1`).
- Pendrive USB (mínimo 8 GB, recomendado 16 GB+).
- Executar como Administrador.
- **Confirmação explícita do dispositivo-alvo** antes de qualquer gravação.

## Opção A — Script próprio de gravação USB (GPT+UEFI e MBR+BIOS)

```powershell
.\scripts\usb\make-bootable-usb.ps1 -USBDevice "D:" -ISO "output\socorro-boot.iso"
```

O script solicitará confirmação do dispositivo (nome, tamanho, número) antes de
gravar. Nunca grava sem confirmação explícita.

## Opção B — Ventoy

1. Instale o Ventoy no pendrive (site oficial: ventoy.net).
2. Copie a ISO do SOCORRO BOOT para o pendrive.
3. Inicie o computador a partir do pendrive e selecione a ISO.

## O que o pendrive contém

- WinPE com drivers injetados (NVMe, RAID, Intel VMD, USB 3, rede).
- Launcher SOCORRO BOOT com catálogo de ferramentas.
- Ferramentas portáteis referenciadas em `configs/catalog.json`.

## Aviso

A gravação de USB é destrutiva: apaga todo o conteúdo do pendrive. Use mídia
descartável confirmada. Nunca grave em disco físico real do sistema sem
confirmação explícita.
