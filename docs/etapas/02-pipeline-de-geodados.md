# Etapa 02 — Pipeline de geodados

**Data:** 2026-12-13 · **Script:** [`tools/build_geo.py`](../../tools/build_geo.py)

## Objetivo

Produzir a geometria do mapa hierárquico, **país → região → estado → cidade/agrupamento**. Requisito: municípios pequenos são agrupados até somar pelo menos 500 mil habitantes, e cada grupo é chamado de "Região de (maior cidade do núcleo)".

## Fontes (IBGE, APIs públicas)

| Dado | Endpoint |
| --- | --- |
| Malha municipal por UF (GeoJSON, qualidade mínima) | `servicodados.ibge.gov.br/api/v3/malhas/estados/{UF}?intrarregiao=municipio&qualidade=minima` |
| Municípios + regiões geográficas imediatas/intermediárias | `servicodados.ibge.gov.br/api/v1/localidades/municipios` |
| População residente, Censo 2022 (tabela 4709, variável 93) | `apisidra.ibge.gov.br/values/t/4709/n6/all/v/93/p/2022` |

Os downloads ficam em cache em `tools/.cache/ibge/`, fora do git.

## Decisão: uma única malha para todos os níveis

Estados e regiões **não** usam a malha estadual do IBGE. São obtidos dissolvendo (`unary_union`) a própria malha municipal. Assim, as fronteiras de agrupamentos, estados e regiões coincidem exatamente em qualquer zoom, sem frestas nem sobreposições. Teste feito antes da decisão: os 645 municípios de SP se dissolvem num contorno limpo, sem buracos espúrios.

## Algoritmo de agrupamento (por estado)

> **Etapa 16:** o mínimo passou de 500 mil para **300 mil** habitantes. Os números abaixo descrevem a regra original; o limite de divisão de grupos grandes continua em 2 milhões.

1. **Cidades isoladas:** todo município com **≥ 500.000** habitantes vira uma unidade própria (ex.: Campinas, Guarulhos, Uberlândia). Desde a etapa 14, as **capitais** também, qualquer que seja a população.
2. **Sementes:** os demais municípios começam agrupados pela **região geográfica imediata** do IBGE, que já representa a área de influência de uma cidade-polo.
3. **Fusão:** enquanto existir grupo com menos de 500 mil habitantes, o menor deles é fundido com um vizinho, escolhido nesta ordem:
   - vizinho que encosta nele **e** está na mesma região intermediária do IBGE;
   - qualquer vizinho que encosta nele;
   - o grupo mais próximo pelo centróide.

   Entre os candidatos, vence o de menor população, para manter os grupos equilibrados. Se só restarem cidades isoladas por perto, o grupo é absorvido pela cidade mais próxima, que passa a ser o núcleo de um agrupamento.
4. **Divisão:** grupos acima de **2 milhões** são divididos por bisseção geográfica no eixo mais extenso, cortando na mediana da população. Cada metade mantém ≥ 500 mil. Isso evita, por exemplo, uma "Região de Mogi das Cruzes" com 34 municípios e 5,7 milhões de pessoas; a Grande SP passa a ter as regiões de Carapicuíba, Diadema, Mauá e Mogi das Cruzes.
5. **Nome:** "Região de" + maior município do grupo.
6. **Cores:** coloração gulosa do grafo de vizinhança (4 tons), para que agrupamentos vizinhos não fiquem com a mesma cor.

**Exceção:** estados com população total pequena viram um único agrupamento. Exemplos: Roraima (636 mil, "Região de Boa Vista") e Amapá. Desde a etapa 14, a capital fica separada e o restante do estado forma um agrupamento, mesmo abaixo de 500 mil.

**Etapa 14:** depois destes passos, agrupamentos com poucas empresas ao lado de vizinhos fortes são redistribuídos, e baías são recortadas da malha. Ver [14-capitais-ilhas-e-reagrupamento.md](14-capitais-ilhas-e-reagrupamento.md).

**Etapa 17:** nenhuma região pode ficar dentro de outra; a de fora é repartida ou a de dentro é absorvida. Ver [17-regiao-dentro-de-regiao.md](17-regiao-dentro-de-regiao.md).

## Resultado

- 27 estados, 5 regiões e **204 unidades**: cidades isoladas + agrupamentos entre 500 mil e 1,97 milhão de habitantes (o maior).
- SP: 9 cidades + 26 agrupamentos. MG: 4 + 17. RJ: 4 + 7. DF: só Brasília.
- Tamanho: `brasil.json` ≈ 222 KB e todos os `uf/*.json` juntos ≈ 641 KB (o GitHub Pages serve com gzip).
- 1 município sem população no SIDRA: Boa Esperança do Norte (MT), criado depois do Censo. Ele entra com população 0 no agrupamento vizinho.

## Formato de saída

- **Projeção:** Mercator, normalizada para 1000 unidades SVG de largura. Os caminhos já saem como strings `d` de `<path>`, prontas para o navegador.
- `brasil.json`: `regions[]` (id, estados, contorno, bbox, ponto do rótulo) e `states[]` (UF, nome, região, contorno, bbox, rótulo).
- `uf/<UF>.json`: `units[]` com `id` (`c`/`r` + código IBGE), `type` (`city`/`group`), `core`, `pop`, `ci` (cor), `label`, `bbox`, `path` e `munis` (`[código, nome]` de todos os municípios incluídos). A lista `munis` é a que a integração com o `database.csv` vai usar para ligar cada empresa à sua unidade.

O ponto do rótulo é o polo de inacessibilidade (`polylabel`) do maior polígono, que fica sempre dentro da forma, ao contrário do centróide.

## Próxima etapa

[03 — Rascunho do front-end](03-rascunho-do-front-end.md)
