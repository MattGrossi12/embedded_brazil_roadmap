# Etapa 05 — Integração com o `database.csv`

**Data:** 2026-12-13 · **Script:** [`tools/build_companies.py`](../../tools/build_companies.py)

## Objetivo

Os dados das empresas vêm diretamente do `database.csv`. Atualizar o CSV precisa ser suficiente para atualizar o site inteiro.

## Como atualizar a base (fluxo do dia a dia)

1. Substitua o `database.csv` na raiz do repositório.
2. (Opcional, para conferir localmente) `python tools/build_companies.py`: imprime o relatório de casamento e regenera `site/data/companies.json`.
3. Faça commit e push. Ao chegar na `main`, o workflow `.github/workflows/pages.yml` roda o conversor e publica o site.

Nada no front-end precisa mudar: contagens, listas, filtros de estado e área de atuação, classes e data de atualização saem do arquivo gerado. Se uma atualização trouxer uma **categoria nova**, ela aparece automaticamente, com o texto original do CSV nos três idiomas, até ganhar uma tradução em `site/js/i18n.js`.

## Arquitetura

```
database.csv ──(tools/build_companies.py)──► site/data/companies.json ──(fetch)──► site
                         ▲
        site/data/geo/uf/*.json (municípios IBGE → cidade/agrupamento)
```

Por que não ler o CSV direto no navegador: o arquivo tem 8,3 MB e 84 colunas, quase todas de controle da pesquisa (lotes, rodadas, evidências). O conversor publica só as 20 colunas que o site usa: 1,8 MB, ou ~450 KB com gzip. Ele também faz o casamento com o IBGE uma única vez, e não a cada visita.

Biblioteca padrão apenas: roda no GitHub Actions sem instalar nada.

## Mapeamento de colunas

| Campo no site | Coluna do CSV | Tratamento |
| --- | --- | --- |
| `id` | `ID_Unico` | obrigatório, único (duplicados são ignorados) |
| `name` / `legalName` | `Empresa` / `Razao_Social` | |
| `cnpj` | `CNPJ` (ou o 1º de `CNPJs_Formatados`) | |
| `uf`, `city`, `muni`, `unit` | `UF`, `Cidade_Sede`, `Municipios_Consolidados` | ver "Casamento com o IBGE" |
| `areas` | `Categoria_Embarcados` | **área de atuação** do filtro; vários valores separados por `;` |
| `classe` | `Classe_Atuacao` | exibida como "Classificação" |
| `segment` | `Segmento_Especialidade` | |
| `fpga` | `Trabalha_com_FPGA` | Sim / Não / vazio |
| `size` | `Porte` | normalizado (Micro, Pequena, Média, Grande, Multinacional, Desconhecido) |
| `siteType` | `Tipo_Unidade` | texto original |
| `description` | `Descricao_Atuacao_Atualizada` (ou `Descricao_Consolidada`) | |
| `site`, `linkedin`, `instagram` | `Site`, `LinkedIn`, `Instagram` | 1º link válido; o site só aceita http(s) |

Para mudar a coluna da área de atuação, ou qualquer outra, basta editar o dicionário `COL` no início do script. A validação exige as colunas `ID_Unico`, `Empresa`, `UF`, `Cidade_Sede` e `Categoria_Embarcados`; se alguma faltar, o script (e o deploy) falham com uma mensagem clara.

## Casamento com o IBGE

1. Para cada empresa com UF, o script tenta `Cidade_Sede` e, em seguida, cada parte de `Municipios_Consolidados` (separadas por `/`, `;` ou `|`). Observações entre parênteses são removidas antes, como em "Manaus (polo; conferir endereço)".
2. A comparação ignora acentos, caixa e pontuação, e é restrita à UF da empresa.
3. O primeiro município encontrado define a cidade ou agrupamento do mapa (`unit`).

**Resultado com a base atual (3.405 registros):**

| Situação | Registros | Onde aparecem |
| --- | --- | --- |
| Ligados a um município | 3.272 (96,1%) | mapa (cidade/agrupamento), painel e busca |
| UF conhecida, cidade "Não informado" | 26 (19 SP, 7 RS) | painel do estado, em "Empresas sem cidade identificada", e busca |
| Sem UF (`SEM_UF`) | 107 | busca (filtro de estado "Sem localização definida"); o painel do país informa a quantidade |

Esses casos aparecem no relatório do script. Para corrigi-los, preencha `Cidade_Sede` no CSV. `--strict` faz o script falhar enquanto houver cidades não identificadas.

## Mudanças no front-end

- `companies.json` agora traz `areas` (lista), `classe` e os mapas `areas`/`classes` com os rótulos originais.
- `site/js/labels.js` traduz as categorias conhecidas e usa o texto do CSV para as novas.
- A busca filtra por qualquer uma das áreas da empresa e ganhou a opção de estado "Sem localização definida".
- O painel do estado lista as empresas sem cidade identificada.
- O diálogo da empresa mostra a "Classificação".
- O rodapé mostra "Base atualizada em ⟨data⟩ · ⟨n⟩ registros", a partir de `generatedAt`.
- O aviso de dados fictícios some automaticamente (`"sample": false`).
- O gerador de dados fictícios (`tools/build_sample_companies.py`) foi removido.

## Verificação

- Conversor: 3.405 de 3.405 registros. Um bug inicial lia 3.406, porque `splitlines()` quebrava campos com quebra de linha entre aspas; foi corrigido com `io.StringIO(newline="")`. Os IDs são únicos.
- Playwright: São Paulo com 1.110 empresas; Campinas com 122, em ordem alfabética, e diálogo com os dados reais; busca "novus" → 9 resultados; rodapé traduzido; sem erros de console.
