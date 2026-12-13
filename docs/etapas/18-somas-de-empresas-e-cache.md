# Etapa 18 — Somas de empresas e cache dos dados

**Data:** 2026-12-13

## Problema

Logo depois da publicação da etapa 17, alguns estados mostravam um total maior que a soma das regiões. Em Sergipe, por exemplo, o estado tinha 6 empresas, mas as regiões somavam só 3.

## Causa

Os dados estavam certos: a soma bate em todos os estados no site publicado. O problema era o **cache do navegador**:

- `companies.json` e os mapas `data/geo/uf/<UF>.json` são arquivos separados.
- Cada empresa aponta para o id da sua região, por exemplo `r2804805`.
- Quando os agrupamentos mudam, os ids mudam junto.
- Se o navegador junta o `companies.json` novo com um mapa antigo guardado em cache, as empresas apontam para regiões que o mapa não tem e somem da soma.

Com os mapas da etapa 16 e as empresas da etapa 17, 23 estados ficavam com a soma errada. Sergipe ficava com exatamente 6 no estado e 3 nas regiões.

## Correção

- **`site/js/data.js`:** os dados são carregados com `fetch(url, { cache: 'no-cache' })`. O navegador sempre confere com o servidor e recebe uma resposta 304, sem baixar de novo, quando nada mudou. Assim, empresas e mapas são sempre da mesma publicação.
- **`site/js/panel.js`:** por segurança, uma empresa cuja região não existe no mapa carregado entra na seção "Sem cidade identificada" do estado. Antes ela sumia da contagem.

Em SP (19) e RS (7) há empresas com estado mas sem município na planilha. Elas já apareciam nessa seção e continuam lá.

## Verificação

- Em todos os 27 estados, a soma das regiões mais a seção "Sem cidade identificada" é igual ao total do estado.
- Simulamos Sergipe com o mapa antigo: o total continua 6, com 3 empresas nas regiões e 3 na seção.
- Testes: unitários Node 4 OK, e2e 1 OK.
