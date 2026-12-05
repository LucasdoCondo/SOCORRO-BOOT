# Wi-Fi e rede no WinPE (SOCORRO BOOT)

## Suporte de rede planejado

O WinPE base inclui suporte a adaptadores de rede cabeada (Ethernet) comuns
via drivers injetados (Intel, Realtek, Broadcom).

### Wi-Fi
O suporte a Wi-Fi no WinPE é limitado porque a maioria dos adaptadores Wi-Fi
exige firmware e drivers específicos que não estão incluídos por padrão.

Durante o build, injetar drivers de Wi-Fi dos fabricantes:
- Intel (AX200, AX210, etc.): https://downloadcenter.intel.com/
- Realtek (RTL8821CE, RTL8822CE, etc.): https://www.realtek.com/

### Teste de rede
No WinPE, usar:
- ipconfig /all
- netsh wlan show interfaces (se driver Wi-Fi instalado)
- ping <host>
