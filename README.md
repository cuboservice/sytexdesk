# SytexDesk

Cliente de acesso remoto da SYTEX. **É um derivado do [RustDesk](https://github.com/rustdesk/rustdesk)**
(versão 1.5.3), mantido sob a mesma licença: **GNU AGPL-3.0** (arquivo [`LICENCE`](LICENCE)).
Todo o crédito do software original é dos autores do RustDesk (Purslane Ltd. e colaboradores);
os avisos de copyright originais foram mantidos. O README original está em [`README-RustDesk.md`](README-RustDesk.md).

## O que muda em relação ao RustDesk

Só a marca e o servidor padrão. O resto do código é o do RustDesk, sem nenhuma checagem de segurança desligada.

- Nome do aplicativo `SytexDesk` e ícones da SYTEX.
- Servidor de ID/relay próprio embutido como padrão, com a chave pública desse servidor.
- Identificador do app no macOS próprio (`br.com.sytex.sytexdesk`), para não colidir com o RustDesk oficial.

As trocas não são commits espalhados pelo código: são aplicadas no build pelo script
[`.github/sytex/aplicar-marca.sh`](.github/sytex/aplicar-marca.sh), que falha se algum trecho do upstream mudar.
Os ícones prontos ficam em [`.github/sytex/icones/`](.github/sytex/icones/), gerados por `gerar_icones.py`.

## Build

Pelo GitHub Actions: workflow **SytexDesk (Windows x86_64 + macOS arm64)** (`.github/workflows/sytexdesk.yml`),
disparo manual. Os instaladores saem como artefatos da execução: `.exe` portátil do Windows e `.dmg` do macOS.
Não há assinatura de código (sem certificado), então o Windows SmartScreen e o Gatekeeper do macOS avisam na primeira abertura.

## Licença

GNU Affero General Public License v3.0. Quem distribuir o SytexDesk deve oferecer o código-fonte
correspondente, que é este repositório.
