# Etapa 10 — Países da América do Sul em volta do Brasil

**Data:** 2026-12-13 · **Script:** [`tools/build_south_america.py`](../../tools/build_south_america.py)

## Objetivo

Completar as laterais do mapa com o traçado dos países da América do Sul. Eles são **só um adorno**: não têm empresas nem navegação. Ao clicar num país, aparece sobre ele o balão "Em breve", com o nome do país.

## Dados

- **Fonte:** Natural Earth, *Admin 0 – Countries*, escala 1:50m (domínio público).
- **Países:** 12 — Argentina, Bolívia, Chile, Colômbia, Equador, Guiana, Guiana Francesa, Paraguai, Peru, Suriname, Uruguai e Venezuela.
  - A Guiana Francesa é recortada do polígono da França.
  - As Malvinas ficam de fora, porque estão fora da área visível.
  - Ilhas distantes do continente (Galápagos, Páscoa, Juan Fernández) são recortadas. Ver a [etapa 11](11-zoom-e-arraste.md).
- **Nomes:** em PT/EN/ES, vindos do próprio Natural Earth (`NAME_PT`, `NAME_EN`, `NAME_ES`). A etapa 13 acrescentou FR/NL (`NAME_FR`, `NAME_NL`) e guarani, escrito à mão no script.
- **Projeção:** a mesma do `brasil.json` (Mercator, largura 1000). O script recalcula os limites a partir do cache do IBGE criado pelo `build_geo.py`.
- **Fronteira com o Brasil:** o Brasil continua sendo o do IBGE.
  - O Natural Earth e o IBGE não coincidem exatamente. Por isso cada vizinho cresce até 0,12° só na faixa ocupada pelo Brasil do Natural Earth, e depois o contorno do IBGE é subtraído.
  - Resultado: nenhuma fresta e nenhuma sobreposição na fronteira.
- **Saída:** `site/data/geo/america-do-sul.json`, 57 KB, simplificado a 0,35 unidade.

## No site

- **Camada:** os países ficam numa camada abaixo do Brasil, em cinza claro, com bordas brancas.
  - Não entram na navegação por níveis.
  - Ao passar o mouse, escurecem levemente e mostram o tooltip "País — Em breve". Não ganham o contorno escuro de destaque.
- **Clique, Enter ou espaço:** abrem o balão laranja "Em breve" no ponto clicado. Em inglês é "Coming soon"; em espanhol, "Próximamente".
  - O balão some sozinho em cerca de 2 s, ou ao clicar em outro lugar ou mudar de nível.
  - O endereço (hash) não muda.
- **Clique direito:** sobre um país, continua voltando um nível, como no resto do mapa.
- **Carregamento:** o arquivo é carregado depois do mapa e não bloqueia nada. Se faltar, o mapa funciona igual.

## Verificação

- O e2e (`tests/e2e.mjs`) clica na Argentina no nível país e confere três coisas:
  - o balão "Argentina / Em breve";
  - que a URL não muda;
  - que existem 12 países.
- Conferido manualmente no Chrome:
  - no nível país e no Rio Grande do Sul, a fronteira com Argentina e Uruguai está sem frestas;
  - o balão em espanhol mostra "URUGUAY / Próximamente" e some sozinho;
  - o clique direito sobre o Uruguai, no RS, volta para a região Sul.
