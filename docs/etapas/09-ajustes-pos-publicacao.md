# Etapa 09 — Ajustes pós-publicação

**Data:** 2026-12-13

## Área "Design house de CI" → "Desenvolvimento eletrônico amplo"

O foco do levantamento são empresas de sistemas embarcados, não projeto de circuitos integrados. Por isso a área que o `database.csv` chama de "Design house de CI" passou a ser exibida como **Desenvolvimento eletrônico amplo**. São 17 empresas, todas com ICT/Instituto de P&D como segunda área, exceto uma.

| Idioma | Rótulo |
| --- | --- |
| PT | Desenvolvimento eletrônico amplo |
| EN | Broad electronics development |
| ES | Desarrollo electrónico amplio |

O CSV não foi alterado: a troca é feita no conversor. Em `tools/build_companies.py`:

- `AREA_KEYS` mapeia tanto "Design house de CI" quanto "Desenvolvimento eletrônico amplo" para a chave `eletronica_ampla`. Assim a base pode usar qualquer um dos dois nomes.
- `AREA_DISPLAY` define o nome gravado no `companies.json`.

As traduções ficam em `site/js/i18n.js` (`area.eletronica_ampla`).

## Links pessoais no rodapé

O rodapé ganhou uma linha com o LinkedIn do autor e o perfil do GitHub, que exibe o README pessoal:

- https://www.linkedin.com/in/matheus-grossi/
- https://github.com/MattGrossi12

Os textos dos links são fixos nos três idiomas: "LinkedIn" e "Github profile".

## Fundo cinza escuro

O fundo da página passou para cinza escuro (`--bg: #2b2d31`). Os cartões continuam brancos: mapa, painel lateral, filtros e resultados.

O texto que fica direto sobre o fundo ganhou cores claras próprias (`--on-bg`, `--on-bg-muted`, `--on-bg-line`):

- título e subtítulo;
- títulos de seção;
- contagem de resultados e aviso de "nenhuma empresa";
- rodapé, que ficou num tom um pouco mais escuro (`#232528`).

O "Sistemas embarcados · FPGA · Hardware" usa o laranja de destaque (`--accent`), que tem contraste melhor no escuro.

## Caixas em cinza escuro

O painel lateral do mapa passou de branco para um cinza escuro mais claro que o fundo (`--surface: #3a3d43`). A mesma cor foi aplicada à barra do topo e às caixas interativas da busca: filtros, cartões de resultado e botão "Mostrar mais".

Dentro dessas caixas, as variáveis de texto e borda (`--ink`, `--ink-2`, `--muted`, `--line`, `--card`) são redefinidas para tons claros. Também ganharam versão escura:

- campos e listas de seleção (`--surface-sunken`, com `color-scheme: dark`);
- hover (`--surface-hover`);
- chips;
- contadores e marcadores do painel;
- aba de idiomas.

O mapa e a ficha da empresa (diálogo) continuam brancos.

O logo da barra do topo é o mesmo arquivo do favicon, em azul-escuro. Por isso ganhou um selo claro, só no topo, para continuar legível.

## "Sobre o projeto" acima do mapa

A seção saiu do fim da página e passou a ficar entre a abertura e o mapa, centralizada como a abertura. O menu do topo seguiu a nova ordem: Sobre · Mapa · Buscar empresas. A linha de fontes ("Fontes: malhas territoriais e Censo 2022 do IBGE…") foi removida da seção, nos três idiomas.

## Verificação

- Filtro de área mostra o novo rótulo nos três idiomas e retorna as 17 empresas.
- Nenhuma ocorrência de "Design house de CI" no `companies.json`.
- Rodapé conferido nos três idiomas.
- Página conferida em captura de tela no Chrome: topo, busca e rodapé no fundo escuro.
- 13 testes passando.
