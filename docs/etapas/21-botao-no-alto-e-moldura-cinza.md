# Etapa 21 — Botão de tela cheia no alto e moldura cinza

**Data:** 2026-12-13

## Mudanças

- **Botão de tela cheia:** saiu do canto inferior direito e foi para o canto **superior** direito do mapa.
  - O painel lateral começa logo abaixo do botão (`top: 66px`, ou seja, 12 + 42 + 12 px).
  - A altura máxima do painel continua `100% - 78px`, então ele termina a 12 px da borda de baixo.
  - No celular o painel já fica embaixo do mapa. A regra que levava o botão para o pé do mapa foi removida, e agora ele fica no canto superior direito do mapa.
- **Moldura do mapa:** as casas brancas da moldura quadriculada passaram para o cinza do painel lateral, `--surface` (#3a3d43). As casas escuras (#1b1f2e) continuam como estavam.

Arquivo alterado: `site/css/styles.css`.

## Verificação

Conferido com o Playwright em 1440 px, em tela cheia e em 390 px:

- o botão fica a 12 px do canto superior direito do mapa;
- em tela cheia, o painel começa 12 px abaixo do botão;
- a moldura aparece em escuro e cinza.

O e2e passa (1 OK).
