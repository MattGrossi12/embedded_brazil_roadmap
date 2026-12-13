# Etapa 24 — Água e barras do mapa em cinza

**Data:** 2026-12-13

## Mudanças

Partes do mapa que eram brancas passaram para o cinza do painel lateral, `--surface` (#3a3d43):

- **Água em volta do mapa:** o fundo de `.map-stage`, que era um degradê branco e azulado, agora é `var(--surface)`.
- **Barra de cima do mapa:** é a barra com "Voltar" e o caminho Brasil › região › estado. `.map-toolbar` entrou no grupo das superfícies escuras, junto com o painel, o topo e a busca, então os textos e bordas ficam claros.
- **Barra de baixo:** a dica de uso (`.map-hint`) recebeu o mesmo tratamento, para não sobrar uma faixa branca.
- **Fundo de circuito:** em `tools/gen_circuit_bg.py`, os chips e pads de `circuit-bg.svg` passaram a ser preenchidos com o mesmo cinza; antes eram quase brancos. Sobre a água cinza, agora só aparecem as trilhas e os contornos.
- **Ajustes de legibilidade:** "Carregando mapa…" ficou em texto claro. Os links do caminho e o hover dos botões das barras usam as cores das superfícies escuras.

## Verificação

- O país e Santa Catarina foram conferidos em 1440 px.
- O e2e passa (1 OK) e os unitários Node também (4 OK).
