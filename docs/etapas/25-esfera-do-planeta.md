# Etapa 25 — Esfera do planeta presa ao continente

**Data:** 2026-12-13

## Problema

A esfera atrás do mapa era um enfeite em CSS (`.map-stage::before`) fixo no centro da área do mapa. O fundo de circuito também se apagava em círculo em volta desse centro. Ao arrastar o mapa ou diminuir o zoom, o continente saía da esfera.

## Mudança

A esfera agora é desenhada dentro do próprio SVG do mapa (`drawGlobe` em `site/js/map.js`), nas coordenadas do mapa. Assim ela acompanha o zoom e o arraste, como numa vista em corte do planeta.

- **Centro e raio:** o script toma pontos ao longo dos contornos do Brasil e dos países vizinhos. O centro é o meio da caixa que os contém, e o raio é a maior distância até esses pontos mais 4%. Com isso, o continente inteiro fica dentro da esfera.
- **Camadas,** de baixo para cima, logo abaixo dos países vizinhos:
  1. disco no cinza do painel (`--surface`), com contorno lilás suave;
  2. fundo de circuito (`circuit-bg.svg`), repetido como textura da superfície;
  3. sombreamento radial: um leve brilho no alto à esquerda e uma borda lilás.
- **Circuito só no nível do país:** nos níveis de região, estado e cidade, o zoom engrossaria demais as trilhas. Por isso o circuito some com uma transição, e fica só o cinza.
- **Limite do zoom:** o zoom mínimo passou a incluir a esfera inteira. Ao afastar ao máximo, ela aparece completa, com o continente no centro.
- **O que saiu:** o halo em CSS, a camada `.circuit-bg` fixa e a máscara circular dela. Fora da esfera fica só o cinza do painel.

## Verificação

- Playwright em 1800 px:
  - vista inicial;
  - zoom ao máximo para fora: a esfera aparece inteira, com o continente centralizado;
  - arraste: a esfera acompanha o continente;
  - Rio de Janeiro: sem circuito, mar cinza.
- Nenhum erro de console.
- Testes: e2e 1 OK, unitários Node 4 OK.
