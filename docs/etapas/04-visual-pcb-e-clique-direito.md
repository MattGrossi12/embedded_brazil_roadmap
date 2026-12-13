# Etapa 04 — Visual de placa de circuito e clique direito

**Data:** 2026-12-13 · **Arquivos:** [`site/js/pcb.js`](../../site/js/pcb.js), [`site/js/map.js`](../../site/js/map.js), [`site/css/styles.css`](../../site/css/styles.css)

## Pedido (feedback do rascunho)

1. Aplicar dentro do mapa do Brasil a aparência de uma placa de circuito impresso, como na imagem de referência, mantendo uma cor por região.
2. Clique com o botão direito sobre o mapa volta um nível na hierarquia.

## Placa de circuito impresso

**Gerador procedural** (`site/js/pcb.js`), determinístico, com PRNG mulberry32: o mesmo seed gera sempre a mesma placa. Ele desenha três elementos:

- **Barramentos:** de 3 a 12 trilhas paralelas que seguem juntas, com curvas de 45°, como na referência. As trilhas paralelas são deslocamentos da mesma "espinha", com junções em esquadria. As pontas são escalonadas e cada uma termina numa via.
- **Trilhas avulsas:** curtas, com via nas duas pontas.
- **Vias soltas:** pequenas grades de vias.

Uma grade de ocupação evita trilhas sobrepostas, e a geração para quando ~50% da placa está coberta.

**Uma cor por região:**

- As trilhas são desenhadas em cinza neutro, num grupo com `mix-blend-mode: multiply`. O resultado é um tom mais escuro da cor de cada região, sem precisar de uma cor por região no código.
- Os furos das vias ficam num grupo separado, em branco e com mesclagem normal.

**Recorte e níveis:**

| Nível | Placa |
| --- | --- |
| País | uma placa nacional recortada pelo contorno do Brasil (passo de 6 unidades ≈ 5–6 px) |
| Região | placa de detalhe gerada para a região em foco, com densidade proporcional ao zoom (passo = maior lado / 160) |
| Estado / cidade | placa de detalhe do estado em foco, desenhada **sobre** os agrupamentos |

As áreas fora do foco ficam lisas (cinza ou tom claro) para dar contraste. A placa de detalhe aparece com um fade ao fim da animação de zoom.

**Traço constante na tela:** `vector-effect: non-scaling-stroke` mantém as trilhas com ~1,4 px em qualquer zoom. As vias são subcaminhos de comprimento zero (`M x y h0`) com ponta redonda e traço não escalável, o que as mantém com tamanho fixo na tela.

**Camadas novas no SVG**, de baixo para cima:

```
estados → PCB do país → agrupamentos → PCB de detalhe → bordas dos estados →
bordas dos agrupamentos → contornos (estado/agrupamento selecionado) → destaque de hover → regiões
```

As bordas são cópias dos contornos sem preenchimento, desenhadas acima das trilhas para que os limites continuem legíveis. O destaque de hover deixou de ser um `stroke` no próprio elemento, que ficaria escondido sob a placa, e passou a ser um caminho próprio acima dela. Nenhuma dessas camadas recebe eventos: os cliques atravessam até os estados e agrupamentos.

O fundo de circuito fora do mapa, introduzido na etapa 03, continua igual.

## Clique direito

- `contextmenu` sobre o mapa → `preventDefault()` e navegação para o nível pai (cidade → estado → região → país). O botão "Voltar" usa a mesma função.
- No nível país, o menu de contexto normal do navegador continua disponível.
- O toque longo em celulares também dispara `contextmenu`; ele é ignorado (`pointerType === 'touch'`) para não voltar de nível sem querer.
- A dica abaixo do mapa ganhou o texto "Botão direito do mouse: voltar um nível" nos três idiomas.

## Verificação

Playwright + Chrome: o clique direito em `#/s/SP/c3509502` levou a `#/s/SP`. Os níveis país, região, estado e cidade foram renderizados sem erros de console, e a placa aparece com as cores de cada região.
