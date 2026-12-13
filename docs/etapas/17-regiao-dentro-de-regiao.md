# Etapa 17 — Nenhuma região dentro de outra

**Data:** 2026-12-13

## Problema

Algumas regiões estavam dentro de outras. A Região de Palmas estava cercada pela de Gurupi, e a de Sorocaba pela de Itu. Isso acontecia porque a cidade grande virava região própria e os municípios pequenos em volta se juntavam num grupo que a envolvia.

## Regra nova: `fix_enclaves` (`tools/build_geo.py`)

Uma região está **dentro** de outra quando a divisa entre as duas é:

- pelo menos **60%** da divisa em terra da região de dentro (`ENCLAVE_LAND`), contando também a divisa com outros estados;
- pelo menos **50%** do contorno total dela, com o litoral incluído (`ENCLAVE_TOTAL`).

O segundo critério evita marcar cidades do litoral. Encontrado um caso, o script decide assim:

- **A região de dentro vence** quando:
  - é capital;
  - ou, se a de fora não for capital, sua cidade-núcleo é maior que a da região de fora ou tem 300 mil habitantes ou mais.

  Nesse caso, a região de fora é repartida entre os dois núcleos. Cada município vai para o núcleo mais próximo, andando pela vizinhança. Se a parte que sobra para a região de fora ficar abaixo de 300 mil habitantes, a região de dentro fica com tudo.
- **Caso contrário**, a região de dentro é absorvida pela de fora. Isso vale, por exemplo, para cidades coladas numa capital.

A regra roda junto com o limite de 17.500 km², até 4 vezes, porque cada uma pode criar casos para a outra. Se ainda sobrar um caso, o log mostra `AVISO enclave restante`. Nesta versão não sobrou nenhum.

### Divisão por área

A divisão de regiões acima de 17.500 km² passou a escolher a segunda semente entre os 6 municípios mais distantes do núcleo. Fica a opção em que nenhuma metade envolve a outra. Antes, a semente era sempre o município mais distante. Em Moju e Barcarena (PA), as metades ficavam uma dentro da outra.

## Reagrupamento por empresas mais local

O reagrupamento da etapa 14 passou a ser mais local:

- **Mesma região intermediária do IBGE:** um grupo com poucas empresas só é repartido entre vizinhos fortes da mesma região intermediária. Assim ele não vai para o outro lado de uma serra ou para outra metrópole.
- **Polo da mesma região imediata:** se houver um vizinho maior na mesma região imediata do IBGE, o grupo inteiro vai para ele.
- **Pedaço solto:** um pedaço que ficou separado do seu grupo vai primeiro para um vizinho da mesma região imediata. Entre os candidatos, vence o de maior núcleo.

## Resultados

| Caso | Antes | Agora |
| --- | --- | --- |
| Palmas (TO) | cercada por Gurupi | Palmas fica com o entorno. Depois o limite de área a divide em regiões próprias (Paranã, Dianópolis, Peixe…). Gurupi fica com 8 municípios |
| Sorocaba (SP) | cercada por Itu | Sorocaba fica com 16 municípios e Itu com 6 |
| Maringá (PR) | cercada por Sarandi | Maringá fica com o grupo inteiro (23 municípios) |
| Aparecida de Goiânia, Várzea Grande, Olinda, Paulista | regiões presas dentro da capital | absorvidas por Goiânia, Cuiabá e Recife |
| Baixada Santista (SP) | Guarujá, Cubatão e Bertioga iam para o planalto; Itanhaém e Peruíbe iam para Cotia | Região de Santos (Santos, Guarujá, Cubatão e Bertioga) e Região de Praia Grande (Praia Grande, Mongaguá, Itanhaém, Peruíbe, Itariri e Pedro de Toledo). São Vicente fica como cidade própria |

No total, a regra resolveu 55 casos de região dentro de outra. São 443 unidades no mapa, contra 402 na etapa 16; a maior parte da diferença vem das divisões por área depois das fusões.

## Verificação

- Um script à parte confere as geometrias finais e não encontrou nenhuma região dentro de outra.
- Nenhum agrupamento ficou partido em terra; só ilhas.
- Testes: Python 11 OK, unitários Node 4 OK, e2e 1 OK.
- O `companies.json` foi regenerado: 3.272 empresas ligadas a uma unidade.
- Todas as capitais aparecem rotuladas.
