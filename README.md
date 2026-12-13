# Embedded Brazil Roadmap

This is the embedded brazil roadmap, a place to find companies in the field and informations about that.

Mapa interativo das empresas e centros de pesquisa que desenvolvem **sistemas embarcados, firmware, hardware e FPGA no Brasil**. A navegação é hierárquica (país → região → estado → cidade), há busca por nome, estado e área de atuação, e o site está em português, inglês, espanhol, francês, neerlandês, guarani e quéchua.

> **Status:** site integrado ao `database.csv` (3.405 registros), revisado (Alibaba OCR) e testado (13 testes em `tests/`). Publicado em https://mattgrossi12.github.io/embedded_brazil_roadmap/.
> Acompanhe em [docs/etapas/](docs/etapas/README.md).

## Atualizar a base de empresas

1. Substitua o `database.csv`.
2. Opcional: `python tools/build_companies.py` para conferir o relatório e ver o resultado localmente.
3. Faça commit e push. Na `main`, o GitHub Actions regenera os dados e publica o site.

Detalhes: [docs/etapas/05-integracao-database.md](docs/etapas/05-integracao-database.md).

## Ver o site localmente

```sh
python -m http.server 8000 --directory site
# abrir http://localhost:8000
```

## Estrutura do repositório

| Caminho | Conteúdo |
| --- | --- |
| [`site/`](site/README.md) | O site (HTML/CSS/JS estático), publicado no GitHub Pages |
| [`tools/`](tools/README.md) | Scripts que geram os dados e assets do site (empresas a partir do CSV, geodados do IBGE, fundo de circuito) |
| [`docs/etapas/`](docs/etapas/README.md) | Diário de desenvolvimento: um README por etapa |
| `database.csv` | **Base de referência** das empresas (fonte única dos dados do site) |
| `.github/workflows/pages.yml` | Regenera os dados a partir do `database.csv` e publica `site/` no GitHub Pages a cada push na `main` |
| `MCP-tools.md` | Referência de ferramentas externas (assets 2D/3D, revisão de código) |
| demais arquivos e pastas | Rascunhos da pesquisa que originou a base: bases intermediárias, scripts de consolidação, lotes de validação e relatórios |

## Fluxo de branches

- `develop`: desenvolvimento.
- `main`: versão publicada. O merge na `main` dispara o deploy no GitHub Pages.

## Créditos

Feito por **Matheus Grossi**, autor também do *Brazil Silicon Roadmap*, que inspirou a identidade visual deste projeto.
Geodados e população: [IBGE](https://www.ibge.gov.br/), com malhas territoriais e Censo 2022.
