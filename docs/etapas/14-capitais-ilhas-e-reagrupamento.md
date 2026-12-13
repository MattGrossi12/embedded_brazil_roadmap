# Etapa 14 — Capitais, ilhas, divisas e reagrupamento por empresas

**Data:** 2026-12-13

## Objetivo

Corrigir quatro problemas do mapa por estado e tornar o agrupamento mais racional:

1. Florianópolis aparecia colada ao continente, sem a água entre a ilha e o continente.
2. Porto Alegre não aparecia no mapa. A forma existia, mas o rótulo e a contagem de empresas não.
3. Divisas entre cidades e agrupamentos sumiam em alguns trechos, como entre Curitiba e a Região de Colombo.
4. Agrupamentos enormes com quase nenhuma empresa ficavam ao lado de vizinhos fortes. O exemplo era a Região de Apucarana: 50 municípios e 1 empresa, entre Maringá (6) e Londrina (11).
5. Agrupamentos partidos: a Região de Canoas tinha um pedaço (Guaíba, Eldorado do Sul…) que nem encostava no resto dela, separado por Porto Alegre.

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
- Toda capital tem unidade própria, mesmo abaixo de 500 mil habitantes, e nunca é absorvida por um agrupamento. Passaram a aparecer Rio Branco, Macapá, Boa Vista, Vitória e Palmas.
  - Uma capital pode ser o **núcleo** de um agrupamento quando recebe um pedaço solto de vizinho (ver seção 5): é o caso de Porto Alegre, São Paulo, São Luís e Macapá. Ela continua marcada como capital e o rótulo fica sobre a própria cidade.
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

## 5. Agrupamentos contínuos

A região imediata do IBGE de Porto Alegre cerca a capital. Quando Porto Alegre sai dela como cidade própria, o que sobra fica partido: o pedaço a oeste (Guaíba, Eldorado do Sul, Barra do Ribeiro…) continuava na Região de Canoas sem encostar nela. A bisseção de grupos grandes também partia alguns grupos.

A função `fix_contiguity()` roda depois do reagrupamento por empresas:

- cada agrupamento fica só com a parte contínua que contém o seu núcleo (municípios ligados por divisa);
- um pedaço solto com pelo menos 500 mil habitantes vira um agrupamento próprio;
- um pedaço menor vai para a **maior vizinha direta**, a que tem a cidade-núcleo mais populosa. Pode ser uma capital.
  - Medir pela população do grupo inteiro mandaria o pedaço de Guaíba para a Região de Novo Hamburgo (57 municípios), e não para Porto Alegre.
- pedaços sem vizinho (ilhas: Fernando de Noronha, Ilhabela) ficam com o seu agrupamento.

| UF | Pedaço solto | Foi para |
| --- | --- | --- |
| RS | Guaíba, Eldorado do Sul, Barra do Ribeiro e mais 4 (da Região de Canoas) | Porto Alegre ("Região de Porto Alegre") |
| RS | São José do Norte (da Região de Pelotas) | Região de Canoas |
| SP | Valinhos e Vinhedo (da Região de Sumaré) | Campinas ("Região de Campinas") |
| SP | 16 municípios de Aguaí a Caconde (da Região de Rio Claro) | Região de Limeira |
| SP | Cotia, Embu das Artes e mais 6 (da Região de Diadema) | novo agrupamento: Região de Cotia |
| SP | São Caetano do Sul e Mairiporã (da Região de Mauá) | São Paulo ("Região de São Paulo") |
| RJ | Angra dos Reis, Itaguaí e mais 6 (da Região de Belford Roxo) | novo agrupamento: Região de Angra dos Reis |
| MA | Axixá, Bacabeira, Icatu e mais 5 (da Região de São José de Ribamar) | São Luís ("Região de São Luís") |
| MA | Alcântara | Região de Pinheiro |
| AP | Itaubal (da Região de Santana) | Macapá ("Região de Macapá") |

Uma checagem sobre a malha do IBGE confirma que nenhum agrupamento ficou partido em terra.

Campinas, ao receber Valinhos e Vinhedo, passou de cidade (`c3509502`) a agrupamento (`r3509502`). O e2e agora lê o id de Campinas dos dados em vez de fixá-lo.

## 6. Limite de área: 17.500 km²

Uma região com empresas pode ter no máximo **17.500 km²** (`MAX_AREA_KM2`). A Região de Chapecó, por exemplo, tem cerca de 15.500 km².

- **Onde vale:** só em regiões com pelo menos 1 empresa.
  - Aplicar no país todo levaria o mapa de 203 para cerca de 610 unidades, quase todas no Norte e no Centro-Oeste, com pouca gente e nenhuma empresa. As regiões vazias e enormes ficam como estão.
  - Um município que sozinho passa do limite (64 no país, como Altamira, com 160 mil km²) também não tem como ser dividido.
- **Como divide** (`limit_area()`): bisseção equilibrada e contínua.
  - Uma parte cresce a partir do núcleo e a outra a partir do município mais distante dele.
  - A cada passo, a parte de menor área anexa o município vizinho mais perto da sua semente.
  - Repete até todas as partes caberem no limite.
  - Partes com menos de 30% do limite são juntadas à vizinha menor quando a soma cabe. Sobraram só três pequenas: Luís Eduardo Magalhães (BA), Curuá e Tucumã (PA).
  - A parte com o núcleo mantém o nome; a capital continua capital.
- **Área:** é calculada para cada município em projeção equivalente (Lambert azimutal) e gravada em cada unidade (`km2`).
- **Ordem no pipeline:** população (etapa 02) → reagrupamento por empresas → continuidade → limite de área. O limite é a última regra, então pode redividir um agrupamento que recebeu municípios.
  - Exemplo: a Região de Londrina, que absorveu Apucarana e Cornélio Procópio, tinha 26.019 km². Agora são a Região de Londrina (14.790 km²) e a de Santo Antônio da Platina (11.230 km²).
- **Resultado:** 56 regiões foram divididas e o mapa foi de 203 para 397 unidades.
  - Muitas partes novas não têm empresas, porque são o interior de regiões grandes cuja empresa fica no núcleo. No RS, a Região de Santa Maria virou oito: Santa Maria, Alegrete, Uruguaiana, Sant'Ana do Livramento, São Gabriel, Santiago, Cachoeira do Sul e Rosário do Sul.
- **Painel:** o texto dos agrupamentos ("somam pelo menos 500 mil habitantes") foi revisto nos seis idiomas. Agora diz "em geral" e cita o limite de área.
- **Teste:** `tests/test_geo.py` confere que nenhuma região com empresas e mais de um município passa de 17.500 km².

## Verificação

- `tests/test_geo.py` (novo) confere três coisas: cada estado tem exatamente uma unidade de capital, com a capital como núcleo, e cada município está em uma única unidade.
- Testes: Python 10 OK, unitários Node 4 OK, e2e 1 OK.
- O `companies.json` foi regenerado. As 3.272 empresas com cidade continuam ligadas a uma unidade.
- Playwright nos 27 estados: todas as capitais aparecem rotuladas e nenhum erro de console.
  - 130 das 161 unidades com empresas mostram a contagem já no zoom do estado.
  - As 31 restantes ficam em regiões metropolitanas densas (17 em SP) e aparecem ao aproximar o zoom.
- Capturas conferidas:
  - Florianópolis aparece como ilha, com água dos dois lados;
  - Curitiba tem divisa nítida com as regiões de Colombo e São José dos Pinhais;
  - a Região de Porto Alegre (62 empresas, com Guaíba e Eldorado do Sul) e a Região de Canoas (34) aparecem contínuas, com rótulo e contagem.
