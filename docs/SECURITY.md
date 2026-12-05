# Politica de Seguranca — Socorro Boot

## Objetivo

O Socorro Boot e um kit de recuperacao e manutenção de Windows destinado a tecnicos de TI. Este documento define as regras de seguranca da cadeia de suprimentos, verificacao de artefatos e uso responsavel das ferramentas contidas no catalogo (`configs/catalog.json`).

## Cadeia de suprimentos (supply chain)

1. **Nao redistribuir arquivos da Microsoft.** WIM, WinPE, ISOs de instalacao ou qualquer binario da Microsoft nao sao empacotados neste repositorio. O build baixa os componentes das fontes oficiais ou utiliza mídia fornecida pelo usuario.
2. **Nenhuma ferramenta de terceiros cuja licenca proiba redistribuicao** e incluida automaticamente. O campo `redistributable` do catalogo deve ser `true` para que o binario seja copiado para a imagem de boot.
3. **Fontes oficiais apenas.** O campo `officialSource` deve apontar para a pagina do desenvolvedor/projeto. Downloads de espelhos nao verificados, sites de "portaveis" de origem desconhecida, repositorios piratas ou crackeds sao proibidos.
4. **Sem cracks, keygens, versões piratas ou ativadores.** Qualquer ferramenta cujo propósito seja burlar licenciamento esta fora de escopo e sera removida.

## Verificacao de integridade (SHA-256)

Antes de incluir ou distribuir qualquer ferramenta no catalogo:

1. **Baixe da fonte oficial.** Acesse o campo `officialSource` da entrada e baixe apenas do site do desenvolvedor/projeto. Nunca use espelhos nao verificados, sites de "portaveis" de origem desconhecida ou repositorios piratas.
2. **Calcule o SHA-256.** No PowerShell 7, execute:
   ```powershell
   Get-FileHash -Path "<caminho-do-binario-baixado>" -Algorithm SHA256
   ```
   Ou, para verificar varios arquivos de uma vez, use o script de verificacao:
   ```powershell
   pwsh -File scripts/build/verify-catalog-hashes.ps1 -CatalogPath configs/catalog.json
   ```
3. **Confira contra o hash publicado.** Quando o desenvolvedor publicar o SHA-256 na pagina oficial, compare com o valor calculado. Eles devem ser identicos.
4. **Verifique a assinatura digital.** Quando o desenvolvedor fornecer assinatura (Authenticode/GPG), verifique-a antes de usar o binario:
   ```powershell
   Get-AuthenticodeSignature -FilePath "<caminho-do-exe>"
   ```
5. **Atualize o catalogo.** Substitua o campo `sha256` de `PENDENTE_VERIFICACAO` pelo hash real verificado e defina `hashStatus` como `"VERIFIED"`. Mantenha `hashStatus` como `"PENDENTE"` enquanto nao houver hash confirmado.
6. **O validador CI.** O script `src/shared/catalog_loader.py` rejeita entradas com hash ausente, formato invalido ou campos obrigatorios faltantes. O script `scripts/build/verify-catalog-hashes.ps1` avisa sobre entradas com `sha256` ainda em `PENDENTE_VERIFICACAO`.

### Tabela de status de hash

| `hashStatus` | Significado |
|--------------|-------------|
| `PENDENTE` | Hash ainda nao verificado. O binario nao foi baixado da fonte oficial ou o hash nao foi conferido. |
| `VERIFIED` | Hash SHA-256 calculado e conferido com a fonte oficial. |

## Ferramentas de redefinicao de senha

Ferramentas da categoria `password-reset` (ex.: chntpw/Offline NT Password Editor):

- Devem possuir o campo `legalNotice` preenchido com aviso de uso responsavel.
- Podem ser usadas **apenas em equipamento proprio ou explicitamente autorizado** pelo proprietario.
- A redefinicao de senha pode **bloquear acesso a dados criptografados** (EFS, BitLocker, senhas salvas no navegador).
- O tecnico e o operador respondem integralmente por qualquer uso indevido ou acesso nao autorizado a contas de terceiros.

## Fora de escopo

Os seguintes itens **nao fazem parte** do Socorro Boot e nunca serao incluidos:

- Malware, ransomware, spyware ou qualquer codigo malicioso.
- Ferramentas ofensivas de pentest/ataque (ex.: brute force de rede, exploits, keyloggers).
- Utilitarios para burlar licenciamento de software (cracks, keygens, loaders, ativadores).
- Arquivos binarios da Microsoft (WIM/WinPE prontos) redistribuidos sem autorizacao.

## Responsabilidade

O uso deste kit e por conta e risco do tecnico. Os mantenedores nao se responsabilizam por danos, perda de dados ou acesso nao autorizado decorrente do uso das ferramentas.

## Contato de seguranca

Relate problemas de seguranca ou duvidas sobre licenca por issue no repositorio do projeto.
