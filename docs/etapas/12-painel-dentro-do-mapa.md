# Etapa 12 — Painel dentro do mapa e mapa mais largo

**Data:** 2026-12-13

## Objetivo

A legenda dentro do mapa (lista de regiões no nível país, tipos de unidade nos níveis estado/cidade) repetia o que o painel ao lado já mostra. A legenda foi removida e o painel passou para dentro do mapa. Com isso, o mapa ocupa toda a largura e ganha amplitude horizontal.

## Mudanças

- **Legenda removida:** saem o `#legend`, a `renderLegend()` do `main.js`, os estilos `.legend*` e as chaves `legend.*` do i18n.
  - As regiões continuam no painel, com cor e contagem.
  - Os tipos de unidade continuam no painel, com ícone, população e número de municípios de cada item.
- **Painel dentro do mapa:** o `#panel` foi para dentro do `.map-stage`.
  - Em telas largas fica sobre o lado direito do mapa: 340 px, com 12 px de margem e rolagem própria.
  - Com até 900 px de largura, volta a ficar abaixo do mapa, dentro do mesmo cartão.
- **Mapa mais largo:** a seção do mapa deixou de ser uma grade de duas colunas. O cartão vai até 1800 px (antes, 1380 px incluindo o painel).
- **Altura:** passou do `.map-stage` para o `#map`. Assim o painel pode crescer abaixo do mapa no celular sem ser cortado.

## Enquadramento com o painel por cima

O painel cobre parte do mapa. Por isso o enquadramento de cada nível (`frame()` em `map.js`):

- centraliza o conteúdo na parte livre, à esquerda do painel;
- gera um viewBox com a mesma proporção da tela.

A largura coberta vem de `overlayRight()`, passado pelo `main.js`. Ela vale zero quando o painel não está sobreposto.

Ajustes relacionados:

- Ao redimensionar a janela sem zoom manual, o enquadramento é recalculado.
- O limite de deslocamento do zoom livre (`clampView`) mudou. Quando a vista é maior que a América do Sul, ela pode se mover desde que o continente continue inteiro na tela, em vez de ser recentralizada à força. Assim o continente não fica escondido atrás do painel.

## Verificação

Capturas no Chrome em quatro tamanhos:

- 1600×950, nível país e Campinas;
- 1280×720, Nordeste;
- 390×844, Rio Grande do Sul, com o painel abaixo do mapa.

Também conferidos zoom, arraste, pinça e "Centralizar" com o painel sobreposto. Os 13 testes passam.

## Bandeira do espanhol

Na aba de idiomas, a bandeira do México foi trocada pela do **Peru** no botão ES. O arquivo novo é `site/assets/flags/pe.svg`, com as faixas vermelha, branca e vermelha, sem o brasão. O `mx.svg` foi removido.
