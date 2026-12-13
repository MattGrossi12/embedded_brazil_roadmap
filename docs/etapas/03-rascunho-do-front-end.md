# Etapa 03 — Rascunho do front-end

**Data:** 2026-12-13 · **Pasta:** [`site/`](../../site/) · **Status:** aprovado pelo usuário, com ajustes (ver etapas 04 e 05)

## Objetivo

Entregar o front-end completo com **dados fictícios**, para validar layout, navegação e identidade visual antes de ligar a base real.

## O que está pronto

| Requisito | Implementação |
| --- | --- |
| Mapa com todos os estados e nomes | 27 estados com sigla (nível país) e nome completo (nível região) |
| Hierarquia por regiões | País → Região → Estado → Cidade/agrupamento, com zoom animado, breadcrumb, botão Voltar e rotas no hash (voltar/avançar do navegador funcionam) |
| Agrupamentos ≥ 500 mil hab. | "Região de X" no mapa e no painel, com população e a lista de municípios incluídos |
| Lista alfabética de empresas ao clicar na cidade | Painel lateral, ordenado com `Intl.Collator('pt-BR')` |
| Detalhes ao clicar no nome | Diálogo modal com localização, área, segmento, porte, FPGA, CNPJ, links e "Ver no mapa" |
| Busca com filtros | Nome (sem acento, vários termos), estado, área de atuação; resultados em cartões com "Mostrar mais" |
| Fundo de circuitos integrados | `assets/circuit-bg.svg` gerado proceduralmente, com esmaecimento circular atrás do mapa (como no pôster). Desde a etapa 25, o circuito fica na superfície de uma esfera presa ao continente |
| Nome do autor | "Feito por: Matheus Grossi" na diagonal sobre o centro-norte do mapa, na mesma posição e estilo (laranja com contorno escuro) do Brazil Silicon Roadmap; traduzido nos 3 idiomas |
| Idiomas PT / EN / ES | Aba com as bandeiras do Brasil, dos EUA e do México no canto superior direito (o México foi trocado pelo Peru na etapa 12; na etapa 13 os EUA deram lugar à Guiana e entraram francês, neerlandês e guarani); escolha salva no navegador |
| Identidade visual | Cores das regiões, título em fonte cursiva (Dancing Script) e moldura quadriculada preta e branca, como no pôster original |

## Assets 2D e ferramentas externas

Consultamos o `MCP-tools.md`. A ferramenta indicada para SVG é o **VectorCraft** (via MCP), mas **nenhum servidor MCP do ArtCraft estava conectado** nesta sessão. Seguindo o fallback da seção 4.5 do documento, os assets foram produzidos assim:

- **Fundo de circuito:** script Python determinístico (`tools/gen_circuit_bg.py`) que desenha trilhas de PCB com curvas de 45°, vias, pads e chips QFP, em 17 KB de SVG.
- **Bandeiras e favicon:** SVG escritos à mão (`assets/flags/*.svg`, `assets/favicon.svg`). Não usamos emoji de bandeira porque o Windows não o renderiza.

## Verificação

Testamos com Playwright + Chrome headless, em 1440×1000 e no mobile (390×844):

- país → Sudeste → São Paulo → Campinas → diálogo da empresa;
- troca para inglês num agrupamento de MG e busca em espanhol filtrando por SP;
- **zero erros de console** e zero requisições com falha.

Problemas encontrados e corrigidos durante a verificação:

- botões com `hidden` continuavam visíveis (corrigido com `[hidden] { display: none !important }`);
- "null" na legenda;
- zoom excessivo no nível cidade (limitado a 2,5× do enquadramento do estado);
- legenda cobrindo rótulos (versão compacta nos níveis profundos);
- tons quase brancos em agrupamentos do Sudeste.

## Dados fictícios

`tools/build_sample_companies.py` gera 53 "Empresa Exemplo NN" em municípios reais, para exercitar todos os níveis. O arquivo sai com `"sample": true` e o site mostra um aviso amarelo enquanto essa marca existir.

## Pendências para a integração (etapa 04)

- Confirmar qual coluna do `database.csv` será a **"área de atuação"** do filtro. O rascunho usa as categorias de `Categoria_Embarcados`; outra candidata é `Classe_Atuacao`.
- Ligar `Cidade_Sede` + `UF` ao código IBGE do município (normalização de nomes) e daí à unidade do mapa.
- Tratar os 107 registros sem UF/município (`SEM_UF`).
- Definir quais colunas aparecem no diálogo da empresa.

## Como visualizar

```sh
python -m http.server 8000 --directory site
# abrir http://localhost:8000
```
