# Etapa 14 — Capitais, ilhas, divisas e reagrupamento por empresas

**Data:** 2026-12-13

## Objetivo

Corrigir quatro problemas do mapa por estado e tornar o agrupamento mais racional:

1. Florianópolis aparecia colada ao continente, sem a água entre a ilha e o continente.
2. Porto Alegre não aparecia no mapa. A forma existia, mas o rótulo e a contagem de empresas não.
3. Divisas entre cidades e agrupamentos sumiam em alguns trechos, como entre Curitiba e a Região de Colombo.
4. Agrupamentos enormes com quase nenhuma empresa ficavam ao lado de vizinhos fortes. O exemplo era a Região de Apucarana: 50 municípios e 1 empresa, entre Maringá (6) e Londrina (11).

## 1. Baías recortadas (Florianópolis)

A malha municipal do IBGE atribui a água das baías aos municípios. Na qualidade "mínima", e também na "intermediária" e na "máxima", a Ilha de Santa Catarina fica ligada ao continente pelas baías Norte e Sul.

- **Correção:** o `build_geo.py` usa a linha de costa do Natural Earth 1:10m (`ne_10m_land`), em que a ilha é um polígono separado.
  - Em baías escolhidas, a água (território do estado menos a terra do Natural Earth) é recortada de todos os municípios antes da projeção.
  - Como a mesma água sai de todos, as divisas continuam coincidindo.
- **Baías recortadas** (`BAYS` no script):

  | UF | Baía | Área |
  | --- | --- | --- |
  | SC | Baías Norte e Sul (Florianópolis) | 437 km² |
  | SC | Baía da Babitonga | 241 km² |
  | ES | Baía de Vitória | 61 km² |
  | MA | Estreito dos Mosquitos e Baía de São Marcos (São Luís) | 87 km² |
  | BA | Baía de Todos os Santos | 1.124 km² |
  | SP | Estuário de Santos | 68 km² |
  | PR | Baía de Paranaguá | 743 km² |

- **Escolha da lista:** é curada, não o litoral inteiro. A comparação IBGE × Natural Earth achou dezenas de diferenças, do delta do Amazonas às reentrâncias do Maranhão. Trocar a costa do país inteiro mudaria muito o desenho. Entraram as baías ligadas a capitais em ilha (Florianópolis, Vitória, São Luís) e a polos importantes.
- **Proteção para ilhas pequenas:** se o recorte deixar um município com menos de 15% da área, ele fica como no IBGE. É o caso de Madre de Deus (BA), ilha que o Natural Earth não tem.

## 2. Capitais sempre no mapa

- `CAPITALS` no `build_geo.py` lista as 27 capitais pelo código IBGE. O script confere o nome de cada uma.
- Toda capital é uma cidade própria, mesmo abaixo de 500 mil habitantes, e nunca é absorvida por um agrupamento. Passaram a aparecer como cidade Rio Branco, Macapá, Boa Vista, Vitória e Palmas.
  - Em AC, AP e RR, o restante do estado vira um agrupamento abaixo de 500 mil: não há outro grupo com quem fundir.
- **Rótulos:** a unidade ganhou `"capital": true` no JSON. No `map.js`, capitais vêm primeiro na fila de rótulos e são sempre desenhadas, em negrito.
  - Antes, Porto Alegre perdia o espaço para a Região de Canoas, mais populosa, e Florianópolis para a Região de São José.
- **Rótulos deslocados:** quando um rótulo colide, ele tenta pontos vizinhos que ainda caiam dentro da própria unidade (`isPointInFill`) antes de ser descartado. Assim a Região de Canoas (39 empresas) continua visível ao lado de Porto Alegre.

## 3. Divisas reforçadas

As divisas entre cidades e agrupamentos eram uma linha branca de 0,8 px, que sumia sob as trilhas da placa e entre vizinhos de tom parecido. Agora são duas passadas:

- um contorno escuro de 3 px (`.border-unit-casing`);
- uma linha branca de 1,3 px por cima.

## 4. Reagrupamento por empresas

Depois do agrupamento por população (etapa 02), entra a função `rebalance()`:

- **Regra:** um agrupamento com **menos de 2 empresas** que faz divisa com algum vizinho de **mais de 4** é desfeito. Seus municípios vão para esses vizinhos fortes. Capitais nunca recebem municípios.
- **Divisão:** cada município vai para o vizinho cujo núcleo está mais perto por um caminho de municípios contíguos (Dijkstra a partir de cada núcleo). Todo agrupamento continua contínuo.
- **Alcance máximo de 180 km:** o agrupamento só é desfeito se todos os seus municípios ficarem a até 180 km, em linha reta, do núcleo que os recebe.
  - Sem esse limite, a primeira versão fez a Região de Camaçari engolir metade da Bahia e a Região de Sete Lagoas ir do norte de Minas à Zona da Mata.
- **Uma passada só:** a regra usa as vizinhanças originais, sem reação em cadeia. Quem recebe municípios mantém o nome do seu núcleo, onde estão as empresas.
- **Contagem:** usa o mesmo casamento de cidades do `build_companies.py` (nova função `count_by_municipio`).

### Resultado (8 agrupamentos desfeitos)

| UF | Desfeito | Municípios / empresas | Para onde foi | Alcance |
| --- | --- | --- | --- | --- |
| PR | Apucarana | 50 / 1 | Londrina +29, Maringá +18, Guarapuava +3 | 109 km |
| PR | Cornélio Procópio | 43 / 1 | Londrina +43 | 159 km |
| MG | Ubá | 69 / 0 | Juiz de Fora +69 | 122 km |
| PA | Castanhal | 14 / 0 | Ananindeua +14 | 123 km |
| PE | Garanhuns | 22 / 1 | Caruaru +22 | 151 km |
| RJ | Cabo Frio | 6 / 0 | Macaé +6 | 74 km |
| RS | Capão da Canoa | 23 / 1 | Novo Hamburgo +13, Canoas +5, Caxias do Sul +5 | 123 km |
| SP | Ourinhos | 28 / 0 | Marília +19, Bauru +9 | 134 km |

Outros 20 casos foram **mantidos** porque o vizinho forte ficaria longe demais (190 km a 639 km). Exemplos:

- Várzea Grande → Sinop (626 km), porque Cuiabá, capital, não recebe;
- Teófilo Otoni → Sete Lagoas (583 km);
- Jacobina → Camaçari (396 km).

O script imprime a lista completa a cada execução.

Em Paraná, o resultado é o pedido: a Região de Apucarana deixou de existir, dividida entre Londrina (agora "Região de Londrina", 13 empresas) e Maringá.

### Limitação

O reagrupamento depende do `database.csv` no momento em que o `build_geo.py` roda. O GitHub Actions só regenera o `companies.json`. Quando a base mudar bastante, rode `build_geo.py` e depois `build_companies.py` à mão.

## Verificação

- `tests/test_geo.py` (novo) confere três coisas: cada estado tem exatamente uma capital, a capital é uma cidade de um município só, e cada município está em uma única unidade.
- Testes: Python 10 OK, unitários Node 4 OK, e2e 1 OK.
- O `companies.json` foi regenerado. As 3.272 empresas com cidade continuam ligadas a uma unidade.
- Playwright nos 27 estados: todas as capitais aparecem rotuladas e nenhum erro de console.
  - 131 das 160 unidades com empresas mostram a contagem já no zoom do estado.
  - As 29 restantes ficam em regiões metropolitanas densas (15 em SP) e aparecem ao aproximar o zoom.
- Capturas conferidas:
  - Florianópolis aparece como ilha, com água dos dois lados;
  - Curitiba tem divisa nítida com as regiões de Colombo e São José dos Pinhais;
  - Porto Alegre e a Região de Canoas aparecem com rótulo e contagem.
