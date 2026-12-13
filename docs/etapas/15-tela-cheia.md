# Etapa 15 — Tela cheia no mapa

**Data:** 2026-12-13

## Objetivo

Botão de tela cheia no canto superior direito do mapa (até a etapa 21 ele ficava no canto inferior direito). Em tela cheia, o título "Embedded Brazil Roadmap" aparece centralizado no alto, na fonte Dancing Script do título da abertura.

## Como funciona

- **Botão:** `#map-fullscreen` fica no canto superior direito do mapa, com ícone de expandir ou recolher.
  - O rótulo acessível é "Tela cheia" ou "Sair da tela cheia" nos seis idiomas (`map.fullscreen`, `map.fullscreen.exit`).
  - O painel começa logo abaixo do botão (`top: 66px`), com altura máxima de `100% - 78px`.
  - No celular o painel fica embaixo do mapa, e o botão continua no canto superior direito do mapa.
- **O que vai para a tela cheia:** o cartão inteiro (`#map-card`), com navegação, mapa, painel e dica.
  - O mapa ocupa todo o espaço que sobra, e o enquadramento se ajusta sozinho (ResizeObserver).
  - Na tela cheia do celular, a área do mapa rola para dar acesso ao painel.
- **Título:** `.map-fs-title` só aparece em tela cheia: branco, em Dancing Script, sobre o fundo escuro do site.
- **Saída:** pelo botão ou pela tecla Esc. O evento `fullscreenchange` sincroniza a classe `is-fullscreen`, o ícone e o rótulo.
- **Compatibilidade:**
  - usa a API padrão e o prefixo `webkit` do Safari;
  - onde o navegador não permite tela cheia de elementos (Safari do iPhone), o botão fica escondido.

## Verificação

- O e2e entra e sai da tela cheia e confere que o título aparece e some.
- Playwright em 1440, 800 e 390 px:
  - botão a 12 px do canto do mapa, fora e dentro da tela cheia;
  - em tela cheia, o mapa ocupa toda a altura que sobra (728 de 900 px no desktop);
  - nenhum erro de console.
