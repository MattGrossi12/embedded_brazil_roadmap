# Etapa 09 — Ajustes pós-publicação

**Data:** 2026-12-13

## Área "Design house de CI" → "Desenvolvimento eletrônico amplo"

O foco do levantamento são empresas de sistemas embarcados, não projeto de circuitos integrados. Por isso a área que o `database.csv` chama de "Design house de CI" passou a ser exibida como **Desenvolvimento eletrônico amplo**. São 17 empresas, todas com ICT/Instituto de P&D como segunda área, exceto uma.

| Idioma | Rótulo |
| --- | --- |
| PT | Desenvolvimento eletrônico amplo |
| EN | Broad electronics development |
| ES | Desarrollo electrónico amplio |

O CSV não foi alterado: a troca é feita no conversor. Em `tools/build_companies.py`:

- `AREA_KEYS` mapeia tanto "Design house de CI" quanto "Desenvolvimento eletrônico amplo" para a chave `eletronica_ampla`. Assim a base pode usar qualquer um dos dois nomes.
- `AREA_DISPLAY` define o nome gravado no `companies.json`.

As traduções ficam em `site/js/i18n.js` (`area.eletronica_ampla`).

## Links pessoais no rodapé

O rodapé ganhou uma linha com o LinkedIn do autor e o perfil do GitHub, que exibe o README pessoal:

- https://www.linkedin.com/in/matheus-grossi/
- https://github.com/MattGrossi12

Os textos dos links são fixos nos três idiomas: "LinkedIn" e "Github profile".

## Verificação

- Filtro de área mostra o novo rótulo nos três idiomas e retorna as 17 empresas.
- Nenhuma ocorrência de "Design house de CI" no `companies.json`.
- Rodapé conferido nos três idiomas.
- 13 testes passando.
