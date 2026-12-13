# Etapa 23 — Padronização dos nomes na base

**Data:** 2026-12-13

## O que entrou

O `database.csv` foi trocado pela versão em que os nomes das empresas foram padronizados.

- **O que mudou:** 387 registros tiveram só o campo `Empresa` alterado.
- **O que não mudou:** nenhum registro entrou ou saiu e nenhum outro campo mudou. Os mapas continuam iguais, porque o agrupamento só depende de quantas empresas há em cada município.
- **O que foi regenerado:** o `companies.json`, com 3.237 empresas, das quais 3.104 estão ligadas a um município.

## Pontos para revisar na base

A padronização deixou nomes em caixa alta com só a inicial maiúscula e acrescentou o ponto em "Ltda.". Alguns casos, porém, pioraram:

- **"S/A" virou "S/a":** 10 nomes, como "CAS Tecnologia S/a" e "Brasemi Semicondutores S/a".
- **Siglas e marcas perderam a caixa alta:**
  - Control iD → Control Id (8 registros);
  - TECPAR → Tecpar;
  - CASNAV → Casnav;
  - CEPEDI → Cepedi;
  - FUCAPI → Fucapi;
  - CETENE → Cetene;
  - VIRTUS → Virtus;
  - iTrois → Itrois;
  - "RF COM" → "RF com", entre outros.

Esses nomes foram importados como vieram. A correção deve ser feita no `database.csv`.
