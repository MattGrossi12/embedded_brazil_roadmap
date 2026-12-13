# Etapa 07 — Testes e conferência (agente Codex, GPT Luna 5.6)

**Data:** 2026-12-13 · **Agente:** Codex CLI, modelo `gpt-5.6-luna`, `model_reasoning_effort="medium"`, sandbox `workspace-write`

## Objetivo

Um agente independente escreve e roda os testes do site e do conversor. Ele não pode alterar o código existente: só cria e edita arquivos em `tests/`.

## Como o agente foi chamado

```bash
codex exec -m gpt-5.6-luna -c model_reasoning_effort="medium" -s workspace-write \
  -C developing_flow -o relatorio.md - < tarefa.md
```

Foram duas rodadas:

1. **Testes.** Criação das três suítes abaixo. O agente também tentou a revisão OCR, mas ela não roda dentro do sandbox (ver [etapa 06](06-revisao-ocr.md)).
2. **Revisão e reforço dos testes.** Revisão OCR em modo delegado. Além disso:
   - a asserção de busca do e2e, que sempre passava (`count() >= 0`), virou uma verificação real;
   - a porta fixa 8765 deu lugar a uma porta livre (ou à variável `E2E_PORT`).

Depois de cada rodada, os testes foram rodados de novo fora do agente. Também foi conferido que `git diff` não mostrava mudanças fora de `tests/` e que o `site/data/companies.json` estava idêntico (sha256).

## Suítes

| Arquivo | O que cobre | Resultado |
| --- | --- | --- |
| `tests/test_build_companies.py` | Conversor do CSV: quebra de linha dentro de aspas e cidade com parênteses; cidade com barra e UF especial; coluna obrigatória ausente (sai com código 1); id duplicado ignorado; área com vários valores e arquivo com BOM | 5 testes, OK |
| `tests/test_consistency.py` | `companies.json` gerado contra os geodados e o CSV: toda `unit` existe na UF; total igual ao do CSV; ids únicos | 3 testes, OK |
| `tests/unit.test.mjs` | Roteador (leitura de hashes válidos e inválidos, rotas e nível pai), gerador de PCB (determinístico e sensível à semente), `safeUrl` | 4 testes, OK |
| `tests/e2e.mjs` | Playwright + Chrome: região → estado → cidade; clique direito e botão Voltar sobem um nível; breadcrumb; ficha da empresa e "Ver no mapa"; busca por nome, filtro de UF e limpar; atributo `lang` em EN e ES | 1 teste (fluxo completo), OK |

## Como rodar

```bash
python -m unittest discover -s tests -p "test_*.py"
node --test tests/unit.test.mjs
node tests/e2e.mjs        # precisa do playwright-core em node_modules/ e do Chrome instalado
```
