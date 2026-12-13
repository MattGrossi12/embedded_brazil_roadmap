# Etapa 16 — População mínima de 300 mil

**Data:** 2026-12-13

## Mudança

O mínimo de população de cada região (`THRESHOLD` no `tools/build_geo.py`) caiu de **500 mil** para **300 mil** habitantes.

- **Cidades próprias:** municípios com 300 mil habitantes ou mais passam a ser uma região só deles, porque a cidade sozinha já atinge o mínimo. Entram, por exemplo, Maringá, São Vicente e Praia Grande.
- **Fusão:** os agrupamentos são fundidos até somar 300 mil.
- **Divisão de grupos grandes:** o limite (`SPLIT_ABOVE`) era "4 × o mínimo" e foi **fixado em 2 milhões**. Assim, ele não cai para 1,2 milhão junto com o mínimo.
- **Outras regras:** capitais, reagrupamento por empresas, continuidade e limite de 17.500 km² continuam iguais. Todas as capitais já têm 300 mil habitantes ou mais.
- **Textos do site:** o painel e o "Sobre o projeto" foram trocados para 300 mil nos seis idiomas. São 24 trocas no `i18n.js`.

## Resultado

| | 500 mil | 300 mil |
| --- | --- | --- |
| Cidades próprias | — | 74 |
| Unidades no mapa | 397 | 402 |
| Agrupamentos desfeitos por poucas empresas | 8 | 30 |
| Regiões divididas pelo limite de área | 56 | 44 |

- **Por que o total quase não mudou:** o limite de área já dividia boa parte do interior.
- **Por que mais grupos foram desfeitos:** com grupos menores, mais deles têm menos de 2 empresas ao lado de um vizinho forte.

### Caso a revisar: Baixada Santista (resolvido na [etapa 17](17-regiao-dentro-de-regiao.md))

Santos tem exatamente 4 empresas, e a regra exige **mais de 4** para um vizinho receber municípios. São Vicente e Praia Grande viraram cidades próprias. Com isso, o grupo de Guarujá (8 municípios, 1 empresa) foi dividido entre regiões do planalto:

- Guarujá e Bertioga → Região de Mogi das Cruzes;
- Cubatão → Região de São Bernardo do Campo;
- Mongaguá, Itanhaém e Peruíbe → Região de Cotia.

Cada caso está dentro dos 180 km de alcance, mas junta litoral e planalto.

## Verificação

- O `companies.json` foi regenerado: 3.272 empresas ligadas a uma unidade.
- Testes: Python 11 OK, unitários Node 4 OK, e2e 1 OK.
- Nenhum agrupamento ficou partido em terra; só ilhas (Fernando de Noronha e Ilhabela).
- Todas as capitais aparecem rotuladas.
- No zoom do estado inteiro, 148 das 204 regiões com empresas mostram a contagem. As demais aparecem ao aproximar o zoom.
