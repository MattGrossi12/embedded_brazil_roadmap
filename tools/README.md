# tools/ — scripts de geração de dados e assets

Scripts executados **localmente** para gerar os arquivos estáticos de `site/`.
O site publicado não executa nenhum deles; ele só lê os JSON/SVG gerados.

| Script | Gera | Dependências |
| --- | --- | --- |
| `build_geo.py` | `site/data/geo/brasil.json` e `site/data/geo/uf/<UF>.json` | `shapely` (ver `requirements.txt`) + acesso à API do IBGE |
| `gen_circuit_bg.py` | `site/assets/circuit-bg.svg` | só a biblioteca padrão |
| `build_sample_companies.py` | `site/data/companies.json` (dados **fictícios** do rascunho) | só a biblioteca padrão; exige `build_geo.py` antes |

## Preparar o ambiente (uma vez)

```sh
python -m venv tools/.venv
tools/.venv/Scripts/python -m pip install -r tools/requirements.txt   # Windows
# tools/.venv/bin/python -m pip install -r tools/requirements.txt     # Linux/macOS
```

`tools/.venv/` e `tools/.cache/` estão no `.gitignore`.

## Regenerar tudo

```sh
tools/.venv/Scripts/python tools/build_geo.py
python tools/gen_circuit_bg.py
python tools/build_sample_companies.py
```

- `build_geo.py` guarda os downloads do IBGE em `tools/.cache/ibge/`. Apague essa pasta para forçar um novo download.
- `gen_circuit_bg.py --seed N` gera outro desenho de circuito. A mesma semente sempre produz o mesmo SVG.

Detalhes do algoritmo de agrupamento: [docs/etapas/02-pipeline-de-geodados.md](../docs/etapas/02-pipeline-de-geodados.md).
