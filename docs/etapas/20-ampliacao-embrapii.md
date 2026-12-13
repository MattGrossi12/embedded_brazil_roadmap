# Etapa 20 — Ampliação EMBRAPII (3.237 registros)

**Data:** 2026-12-13

## O que entrou

O `database.csv` foi trocado pela versão nova da base, que tem 3.237 registros; antes eram 3.226. Nenhum registro saiu, e as colunas continuam as mesmas.

- **11 unidades EMBRAPII novas:**
  - IF Goiás (Goiânia);
  - CIn-UFPE (Recife);
  - DCC-UFMG (Belo Horizonte);
  - IF-MG (Formiga);
  - IF-PB (João Pessoa);
  - ITEC-FURG (Rio Grande);
  - MOVE-UFSC (Florianópolis);
  - SENAI ISI Sensoriamento (São Leopoldo);
  - VIRTUS CC-UFCG e NUTES-UEPB (Campina Grande);
  - FutureGrid-Lactec (Curitiba).

  Todas estão marcadas como "Nao" no filtro de laboratórios fora de embarcados, ou seja, continuam na base.
- **4 registros do Centro Wernher von Braun (Campinas) atualizados:** fontes e evidências receberam a consulta EMBRAPII.
  - Os registros são BR-EMB-0162, 1287, 2441 e 3500.
  - Os quatro continuam como registros separados na base.

## Sobreposições

Nenhum registro novo repete outro, mas três são unidades distintas de instituições que já tinham registro:

- FutureGrid e Lactec (BR-EMB-0105);
- IF Goiás e "IFG / SENAI Ítalo Bologna" (BR-EMB-1106);
- ISI Sensoriamento e ISI Metalmecânica (BR-EMB-0051).

## Efeito no mapa

- A unidade IF-MG deu a primeira empresa à Região de Pará de Minas (MG), que tem 23.489 km².
- Com isso, o limite de 17.500 km² passou a valer para ela, e a região foi dividida em Pará de Minas (12.605 km²) e Formiga (10.884 km²).
- O resto do mapa não mudou.

## Verificação

- **Empresas:** 3.104 estão ligadas a um município; todos os 11 registros novos foram ligados. 107 não têm estado e 26 têm estado mas não têm cidade.
- **Mapa:** nenhuma região ficou dentro de outra. Nos 27 estados, a soma das regiões com "Sem cidade identificada" é igual ao total do estado.
- **Testes:** Python 11 OK, unitários Node 4 OK, e2e 1 OK.
