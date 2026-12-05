# Guia de Uso — SOCORRO BOOT

O SOCORRO BOOT é um toolkit bootável (USB/ISO) para diagnosticar, reparar e
recuperar PCs Windows. Destinado a técnicos de TI.

## Inicialização

1. Grave a ISO em um pendrive usando `.\scripts\usb\make-bootable-usb.ps1` ou
   Ventoy.
2. Inicie o computador a partir do pendrive (menu de boot: geralmente F12, F2,
   Esc ou Del).
3. Selecione UEFI ou BIOS legado conforme o sistema alvo.
4. O WinPE carrega o launcher SOCORRO BOOT com tema escuro.

## Launcher

- **Categorias:** Diagnóstico, Reparo, Recuperação de Dados, Redefinição de
  Senha, Rede, Ferramentas.
- **Busca:** localize ferramentas por nome ou descrição.
- **Favoritos:** marque ferramentas usadas com frequência.
- **Assistente de diagnóstico guiado:** escolha o sintoma ("o PC não liga",
  "lento", "disco com erro", "sem Windows", "esqueci a senha") para receber a
  ferramenta recomendada.
- **Aviso legal:** exibido para ferramentas de senha e recuperação de dados.

## Exemplos de uso

| Sintoma | Ferramenta sugerida |
|---------|---------------------|
| PC não inicia o Windows | Diagnóstico de disco, recuperação de dados |
| Computador lento | Limpeza, diagnóstico de hardware, gerenciador de tarefas |
| Disco com erro | chkdsk, TestDisk, CrystalDiskInfo |
| Esqueci a senha | Redefinição de senha (com aviso legal) |
| Sem rede | Drivers de rede, diagnóstico de adaptador |

## Aviso legal

Use apenas em equipamentos de sua propriedade ou com autorização expressa do
proprietário. O projeto não se responsabiliza por danos ou perda de dados.
