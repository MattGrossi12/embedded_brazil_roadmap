# Etapa 08 — Publicação no GitHub Pages

**Data:** 2026-12-13 · **Endereço:** https://mattgrossi12.github.io/embedded_brazil_roadmap/

## O que foi feito

1. A `develop` foi levada para a `main` por fast-forward. A `main` só tinha o commit inicial.
2. O GitHub Pages foi habilitado com a fonte "GitHub Actions", equivalente a Settings > Pages > Source = GitHub Actions:

   ```bash
   gh api -X POST repos/MattGrossi12/embedded_brazil_roadmap/pages -f build_type=workflow
   ```

3. O workflow [`pages.yml`](../../.github/workflows/pages.yml) regenerou o `companies.json` a partir do `database.csv` e publicou a pasta `site/`.
   - A primeira execução falhou no `configure-pages`: começou segundos antes de o Pages ser habilitado.
   - A reexecução passou, em 15 s.

## Verificação

O site publicado foi aberto no Chrome (Playwright) direto em `#/s/SP/c3509502`. Resultado:

- título correto;
- painel de Campinas com 122 empresas;
- rodapé "Base atualizada em 13 de dezembro de 2026 · 3.405 registros";
- nenhum erro no console.

## Fluxo a partir de agora

- Desenvolvimento na `develop`; quando estiver pronto, merge na `main`.
- Todo push na `main` que mude `database.csv`, `site/**`, `tools/build_companies.py` ou o workflow publica o site de novo.
- Também dá para publicar manualmente: aba Actions > "Deploy do site (GitHub Pages)" > Run workflow.
