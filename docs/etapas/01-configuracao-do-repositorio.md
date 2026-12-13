# Etapa 01 — Configuração do repositório

**Data:** 2026-12-13 · **Branch:** `develop` · **Commit:** `chore: importa os rascunhos da pesquisa…`

## Objetivo

Versionar o material de pesquisa existente antes de começar o site, para que todo o desenvolvimento parta de um estado registrado.

## O que foi feito

1. A pasta local `developing_flow/` foi ligada ao repositório [MattGrossi12/embedded_brazil_roadmap](https://github.com/MattGrossi12/embedded_brazil_roadmap). Como a pasta já tinha arquivos, usamos `git init` + `git fetch` + `git reset origin/main` no lugar de `git clone`, com o mesmo resultado.
2. O trabalho foi para a branch **`develop`**. A `main` fica reservada para o que for publicado no GitHub Pages.
3. Primeiro commit com os rascunhos: 635 arquivos (≈488 MB). São as bases intermediárias da pesquisa, os scripts de consolidação, os lotes de validação, os resultados e a base de referência **`database.csv`**.
4. `MCP-tools.md` (referência de ferramentas externas) foi copiado para a raiz, como o próprio documento recomenda.

## Arquivos de configuração

| Arquivo | Função |
| --- | --- |
| `.gitignore` | Ignora `node_modules/` (atalho/junction para dependências locais do runtime, fora do projeto), `tools/.venv/`, `tools/.cache/` e lixo de sistema. |
| `.gitattributes` | Marca `*.csv`, `*.jsonl` e `*.json` como `-text` para preservar os dados **byte a byte** (sem conversão CRLF/LF no Windows). Planilhas, `.rar` e `.png` são binários. |

## Verificações antes do commit (repositório público)

- **Busca por credenciais:** padrões de chaves reais (`sk-…`, `ghp_…`, `AKIA…`, `AIza…`, chaves privadas PEM) e arquivos `.env`/`*.pem`/`*.key`. Os únicos acertos foram falsos positivos: o slug de empresa `sk-tecnologia-ltda`, URLs de "secretarias" e a palavra "tokens" em descrições.
- **Tamanho:** o maior arquivo tem 11,7 MB, abaixo do limite de 100 MB por arquivo do GitHub.

## Próxima etapa

[02 — Pipeline de geodados](02-pipeline-de-geodados.md)
