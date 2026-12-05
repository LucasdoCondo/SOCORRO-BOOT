# Drivers injetados no WinPE (SOCORRO BOOT)

Esta pasta contém **referências** a drivers de dispositivo. Os binários de
driver **não são versionados no Git** (são baixados das fontes oficiais dos
fabricantes durante o build, com SHA-256 verificado).

## Categorias de driver necessárias

| Categoria | Finalidade | Exemplo de fabricantes |
|-----------|------------|------------------------|
| `nvme/`   | Controladores de armazenamento NVMe | Samsung, Intel, WD, Kioxia |
| `raid/`   | Controladores RAID / HBA | LSI/Broadcom, Adaptec, MegaRAID |
| `intel-vmd/` | Volume Management Device (Intel Optane/RAID) | Intel |
| `usb3/`   | Controladores USB 3.0 / 3.1 / 3.2 | Intel, ASMedia, Renesas |
| `network/`| Adaptadores de rede cabeada e Wi-Fi | Intel, Realtek, Broadcom, Qualcomm Atheros |

## Estrutura esperada em cada subpasta

```
drivers/nvme/    → *.inf, *.sys, *.cat
drivers/raid/    → *.inf, *.sys, *.cat
drivers/intel-vmd/ → *.inf, *.sys, *.cat
drivers/usb3/    → *.inf, *.sys, *.cat
drivers/network/ → *.inf, *.sys, *.cat
```

## Fluxo durante o build (build-pe.ps1)

1. Baixar pacotes de driver das fontes oficiais dos fabricantes.
2. Verificar o SHA-256 de cada pacote antes de extrair.
3. Extrair os arquivos `.inf`, `.sys` e `.cat` para as subpastas acima.
4. PEBakery injeta os drivers na imagem WinPE montada.

## Fontes oficiais (exemplos — verificar versão e hash no momento do build)

- Intel (chipset, VMD, RAID, Wi-Fi AX): https://downloadcenter.intel.com/
- Realtek (Ethernet, Wi-Fi RTL): https://www.realtek.com/
- Broadcom / LSI (RAID, Ethernet): https://www.broadcom.com/
- Samsung (NVMe): https://semiconductor.samsung.com/consumer-storage/support/tools/
- WD / Kioxia (NVMe): sites de suporte respectivos

## Regras de licenciamento

- Somente drivers cujos termos permitam redistribuição no toolkit.
- Não incluir utilitários cuja função principal seja burlar licenciamento.
- Manter registro da versão e do hash SHA-256 de cada driver injetado.
