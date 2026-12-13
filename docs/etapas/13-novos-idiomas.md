# Etapa 13 — Francês, neerlandês e guarani

**Data:** 2026-12-13

## Objetivo

Ampliar a aba de idiomas com línguas faladas na América do Sul, cada uma representada pela bandeira de um vizinho do Brasil.

## Aba de idiomas

| Botão | Idioma | Bandeira | `<html lang>` |
| --- | --- | --- | --- |
| PT | Português | Brasil (`br.svg`) | `pt-BR` |
| EN | Inglês | **Guiana** (`gy.svg`, antes EUA) | `en-US` |
| ES | Espanhol | Peru (`pe.svg`) | `es-MX` |
| FR | **Francês** | **Guiana Francesa** (`gf.svg`) | `fr-GF` |
| NL | **Neerlandês** | **Suriname** (`sr.svg`) | `nl-SR` |
| GN | **Guarani** | **Paraguai** (`py.svg`) | `gn` |

- **Bandeiras:** SVG feitos à mão, 18×12, como as demais.
  - Guiana: a "Golden Arrowhead" (triângulos amarelo e vermelho com bordas branca e preta sobre verde).
  - Guiana Francesa: a bandeira regional, com amarelo e verde em diagonal (verde no alto, do lado oposto ao mastro) e estrela vermelha. Oficialmente o território usa a bandeira da França.
  - Suriname: listras verde, branca, vermelha, branca e verde (2:1:4:1:2), com estrela amarela.
  - Paraguai: vermelho, branco e azul, com o escudo simplificado a um círculo verde e uma estrela amarela, porque o escudo real fica ilegível no tamanho do botão.
- `us.svg` foi removido.

## Traduções

- `site/js/i18n.js` ganhou os dicionários `fr`, `nl` e `gn`, com as mesmas 113 chaves do português.
  - Os nomes dos novos idiomas (`lang.fr`, `lang.nl`, `lang.gn`) foram acrescentados aos dicionários existentes.
- **Guarani:** foi usado o guarani paraguaio com os empréstimos do espanhol de uso corrente ("empresa", "FPGA", "firmware").
  - A tradução não foi revisada por um falante nativo. Vale pedir essa revisão antes de divulgar a versão em guarani.
- **Números e datas:** os navegadores não têm dados de localização para guarani.
  - `INTL_LOCALES` usa `es-PY` para plural e números.
  - A data do rodapé é montada pela nova `fmtDate()`, com os meses em guarani (jasyteĩ … jasypakõi).
  - Francês e neerlandês usam o Intl normal (`fr-GF`, `nl-SR`).
- **Países vizinhos:** os nomes no balão "Em breve" foram estendidos aos três idiomas novos.
  - `tools/build_south_america.py` passou a ler `NAME_FR` e `NAME_NL` do Natural Earth.
  - Os nomes em guarani (Mborívia, Paraguái, Perũ, Gujána Hyãsia…) ficam num dicionário no próprio script.
  - `site/data/geo/america-do-sul.json` foi regenerado.

## Layout

Com seis botões a aba ficou mais larga, e o CSS ganhou três ajustes:

- Abaixo de 1180px, a aba mostra só as bandeiras. O nome do idioma continua no `title` e no `aria-label`.
- Abaixo de 1040px, o menu desce para uma segunda linha. Antes isso só acontecia no celular (720px).
- Links do menu não quebram linha (`white-space: nowrap`).
- Campos de filtro da busca não passam da largura da tela. Em guarani, a opção "Oñehesa'ỹijo gueteri (embarcado / ijykeregua)" alargava a página no celular.

## Verificação

- As chaves dos seis dicionários foram comparadas por script: 113 em cada, sem faltas nem sobras.
- `tests/e2e.mjs` passou a trocar para FR, NL e GN, conferindo o `lang` da página e o menu traduzido.
- Testes: Python 8 OK, unitários Node 4 OK, e2e 1 OK.
- Playwright (1440, 1180, 1100, 1000, 800, 390 e 360 px):
  - nenhuma largura com rolagem horizontal;
  - nenhum erro de console ou requisição falha;
  - rodapé em guarani: "Marandu oñembopyahu 13 jasypakõi 2026 · 3.405 marandu";
  - em francês: "3 405 enregistrements";
  - vizinhos em neerlandês: "Argentinië — Binnenkort".
