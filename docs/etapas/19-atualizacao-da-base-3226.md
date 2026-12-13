# Etapa 19 — Atualização da base (3.226 registros)

**Data:** 2026-12-13

## O que entrou

O `database.csv` foi trocado pela versão nova da base.

- **Registros:** 3.226; antes eram 3.405.
  - 185 registros saíram, porque a base nova os filtrou como laboratórios ou ramos fora de embarcados.
  - 6 unidades EMBRAPII entraram: IF-CE e LESC-UFC (Fortaleza), CEEI-UFCG (Campina Grande), EDGE-UFAL (Maceió), IEM-UFSM (Santa Maria) e Instituto Metrópole Digital (Natal).
- **Colunas novas:** `Filtro_Laboratorio_Ramo_Nao_Embarcados` e `Justificativa_Filtro`.
  - Todos os registros que ficaram estão marcados com "Não" nesse filtro, então o site não precisa ler essas colunas.
  - Nos 6 novos o valor é "Nao", sem acento; a justificativa é a competência oficial EMBRAPII em sistemas embarcados.
  - Os outros campos dos registros que permaneceram não mudaram.

## Efeito no mapa

O reagrupamento por empresas e o limite de área dependem da contagem de empresas. Por isso os mapas foram regenerados junto com o `companies.json`.

- **Limite de área:** Goianésia, Patos de Minas, Juazeiro do Norte, Bacabal, Parnaíba e Santa Cruz do Sul ficaram sem empresas. Como o limite de 17.500 km² só vale para regiões com empresas, essas regiões deixaram de ser divididas.
- **Catanduva (SP):** com 0 empresas, deixou de ser desfeita e passou a cercar São José do Rio Preto. A regra da [etapa 17](17-regiao-dentro-de-regiao.md) repartiu a região: Rio Preto ficou com 30 municípios e Catanduva com 21.
- **Lajeado (RS):** deixou de ser juntada a Santa Cruz do Sul.
- **Total:** o reagrupamento por empresas desfez 22 agrupamentos; antes eram 24.

## Verificação

- **Empresas:** 3.226 no total. 3.093 estão ligadas a um município, 107 não têm estado e 26 têm estado mas não têm cidade (19 em SP e 7 em RS).
- **Mapa:** nenhuma região ficou dentro de outra. Nos 27 estados, a soma das regiões com "Sem cidade identificada" é igual ao total.
- **Testes:** Python 11 OK, unitários Node 4 OK, e2e 1 OK.
