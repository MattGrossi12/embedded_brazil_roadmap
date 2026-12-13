# Etapa 22 — Quéchua e bandeira da Argentina para o espanhol

**Data:** 2026-12-13

## Mudanças

- **Quéchua (`qu`):** sétimo idioma do site.
  - O botão "QU" usa a bandeira do **Peru**.
  - O texto é em quéchua sureño (runasimi), com a grafia padrão de três vogais.
  - Termos técnicos de uso corrente seguem o espanhol: empresa, estado, FPGA, hardware.
- **Espanhol:** para não repetir a bandeira do Peru, o botão "ES" passou a usar a da **Argentina** (`assets/flags/ar.svg`). O `<html lang>` do espanhol mudou de `es-MX` para `es-AR`.

## Detalhes do quéchua

- **Dicionário:** 116 chaves em `site/js/i18n.js`, as mesmas dos outros seis idiomas. Cada dicionário ganhou `lang.qu` ("Runasimi").
- **Locale:**
  - `<html lang="qu-PE">`;
  - os navegadores não têm dados de quéchua no `Intl`, então números e plurais seguem o padrão do Peru (`es-PE`).
- **Data do rodapé:** os meses usam os nomes do calendário andino (qhulla puquy … qhapaq raymi). Exemplo: "13 qhapaq raymi 2026".
- **Países vizinhos no mapa:** nomes em quéchua no `tools/build_south_america.py` (`QUECHUA_NAMES`), seguindo a grafia da Wikipédia em runasimi. Exemplos: Piruw, Bulibiya, Arhintina, Winisuyla. O arquivo `america-do-sul.json` foi regenerado.
- **Idioma do navegador:** quem usa o navegador em quéchua (`qu`) já entra no site nesse idioma.

## Layout

Com sete botões, os nomes dos idiomas deixavam a barra larga demais entre 1181 e 1217 px, no francês. Por isso, o ponto em que a aba passa a mostrar só as bandeiras subiu de 1180 para **1240 px**.

## Verificação

- **Barra de idiomas:** conferida de 360 a 1920 px, em passos de 7 px, nos sete idiomas. Não há rolagem horizontal em nenhuma largura.
- **e2e:** confere `es-AR` e `qu-PE` e o menu em quéchua ("Kaymanta").
- **Testes:** Python 11 OK, unitários Node 4 OK, e2e 1 OK.
