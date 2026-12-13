# Etapa 06 — Revisão de código (Alibaba Open Code Review)

**Data:** 2026-12-13 · **Ferramenta:** `@alibaba-group/open-code-review` (CLI `ocr` v1.14.12) · **Revisor:** agente Codex (GPT Luna 5.6, esforço médio)

## Objetivo

Revisar todo o código escrito desde os rascunhos (`984e3bd..HEAD`) com o Alibaba Open Code Review, seguindo a política do [`MCP-tools.md`](../../MCP-tools.md) §4.7. Cada achado precisa de arquivo, linha, severidade, evidência e correção sugerida, e falsos positivos precisam ser descartados. Nenhum comentário remoto é publicado.

## Como foi feito

O `ocr` está instalado globalmente (`npm install -g @alibaba-group/open-code-review`). Nenhum provedor de LLM foi configurado. Por isso foi usado o **modo delegado**: o `ocr` gera a lista de arquivos e as regras, e um agente externo faz a análise.

1. Dentro do sandbox do Codex, o `ocr` falha com "load rules: resolve repo dir: Acesso negado". Por isso as saídas foram geradas fora dele:

   ```bash
   ocr delegate preview --from 984e3bd --color never > .ocr-delegate/preview.md
   ocr delegate rule --from 984e3bd --color never \
     .github/workflows/pages.yml site/index.html site/css/styles.css site/js/*.js \
     tools/build_companies.py tools/build_geo.py tools/gen_circuit_bg.py > .ocr-delegate/rules.md
   ```

   A pasta `.ocr-delegate/` fica fora do git (`.gitignore`).

2. As regras vieram em quatro grupos:
   - workflows do GitHub Actions;
   - regra padrão (HTML e CSS);
   - JavaScript;
   - Python.

   `site/data/**` ficou de fora porque são dados gerados.

3. O agente Codex revisou os 15 arquivos aplicando essas regras, **sem permissão para alterá-los**.

4. Cada achado foi conferido manualmente antes de ser corrigido.

## Resultado

| Severidade | Arquivo | Achado | Decisão |
| --- | --- | --- | --- |
| média | `.github/workflows/pages.yml` | O job `deploy` não tinha `timeout-minutes`. Um passo travado prenderia o runner até o limite padrão de 6 h. | **Corrigido:** `timeout-minutes: 10`. |

Falsos positivos descartados pelo agente e confirmados na conferência:

- **XSS:** todo texto vindo do CSV entra no DOM via `textContent`, pelo helper `h()` de `site/js/dom.js`. Não há `innerHTML` com dados.
- **Links externos:** passam por `safeUrl`, que só aceita `http:` e `https:`. Isso bloqueia `javascript:` e similares.
- **Actions sem SHA fixo:** todas são `actions/*` (first-party), que a regra aceita por tag.
- **`except Exception` em `build_geo.py`:** é o retry de rede, e o erro é relançado depois da última tentativa.

O workflow já tinha permissões mínimas (`contents: read`, `pages: write`, `id-token: write`) e `concurrency` com `cancel-in-progress`.

## Como repetir

```bash
ocr delegate preview --from <commit-base> --color never
ocr delegate rule --from <commit-base> --color never <arquivos>
```

Entregue as duas saídas ao agente revisor. Com um provedor configurado (`ocr auth`), também dá para usar o modo nativo (`ocr review`).
