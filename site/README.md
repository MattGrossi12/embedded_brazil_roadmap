# site/ — front-end do Embedded Brazil Roadmap

Site estático (HTML + CSS + JavaScript em módulos ES), **sem etapa de build**:
o conteúdo desta pasta é publicado como está no GitHub Pages.

## Rodar localmente

Os módulos ES e o `fetch` dos JSON não funcionam via `file://`, então é preciso um servidor HTTP:

```sh
python -m http.server 8000 --directory site
# abrir http://localhost:8000
```

## Estrutura

```
site/
├── index.html            esqueleto da página (textos estáticos com data-i18n)
├── css/styles.css        estilos (identidade do Brazil Silicon Roadmap)
├── js/
│   ├── main.js           ponto de entrada: carrega dados, rotas, painel
│   ├── map.js            mapa SVG: camadas, zoom animado, tooltip, rótulos
│   ├── panel.js          painel do nível atual (sobre o lado direito do mapa)
│   ├── search.js         busca por nome / estado / área de atuação
│   ├── company.js        diálogo com os detalhes da empresa
│   ├── router.js         rotas no hash (#/r/SE, #/s/SP, #/s/SP/c3509502)
│   ├── i18n.js           dicionários PT / EN / ES e formatação por localidade
│   ├── data.js           carregamento e índices (por UF, região e unidade)
│   ├── labels.js         rótulos de área/classe (tradução ou texto original do CSV)
│   ├── pcb.js            gerador procedural das trilhas de PCB dentro do mapa
│   └── dom.js            helper h() sem innerHTML + validação de URLs
├── data/
│   ├── geo/brasil.json   regiões e estados (gerado por tools/build_geo.py)
│   ├── geo/uf/<UF>.json  cidades e agrupamentos de cada estado (idem)
│   ├── geo/america-do-sul.json  países vizinhos, só adorno (tools/build_south_america.py)
│   └── companies.json    empresas (gerado do database.csv por tools/build_companies.py)
└── assets/               fundo de circuito, bandeiras e favicon (SVG)
```

## Hierarquia do mapa

| Nível | Rota | O que aparece | Clique leva a |
| --- | --- | --- | --- |
| País | `#/` | 27 estados coloridos pelas 5 regiões, assinatura do autor | região |
| Região | `#/r/SE` | estados da região com nome | estado |
| Estado | `#/s/SP` | cidades com 300 mil+ habitantes, capitais e agrupamentos ("Região de X") | cidade/agrupamento |
| Cidade/agrupamento | `#/s/SP/c3509502` | lista alfabética de empresas no painel | detalhes da empresa |

Ids de unidade: `c` + código IBGE para cidade isolada; `r` + código IBGE da maior cidade para agrupamento.

## Contrato de dados: `data/companies.json`

Gerado por `tools/build_companies.py`; não edite à mão. Campos vazios são omitidos.

```json
{
  "sample": false,
  "generatedAt": "2026-12-13T12:00:00Z",
  "areas": { "produto_proprio": "Produto próprio" },
  "classes": { "comercial": "Empresas que produzem suas soluções para comercializar livremente" },
  "companies": [
    {
      "id": "string única",
      "name": "Nome exibido",
      "legalName": "Razão social",
      "cnpj": "00.000.000/0000-00",
      "uf": "SP", "city": "Campinas", "muni": "3509502",
      "unit": "c3509502", "unitCore": "Campinas", "unitKind": "city | group",
      "areas": ["produto_proprio"],
      "classe": "comercial",
      "segment": "texto livre", "fpga": true, "size": "micro | pequena | media | grande | multinacional | desconhecido",
      "siteType": "Matriz | Filial | …", "description": "texto",
      "site": "https://…", "linkedin": "https://…", "instagram": "https://…"
    }
  ]
}
```

Com `"sample": true`, o site exibe o aviso de dados fictícios. Empresas sem `unit` ficam na seção "sem cidade identificada" do estado; sem `uf`, aparecem só na busca.

## Interação

- Clique esquerdo: desce um nível. **Clique direito: volta um nível.** O botão "Voltar" e o breadcrumb fazem o mesmo.
- Teclado: Tab percorre as áreas clicáveis do mapa; Enter/Espaço ativam.

## Decisões

- **Segurança:** todo texto vindo dos dados entra no DOM via `textContent` (helper `h()`); links passam por `safeUrl()`, que só aceita `http(s)`.
- **Acessibilidade:** elementos clicáveis do SVG recebem `tabindex`, `role="button"` e `aria-label`; Enter/Espaço ativam. O painel lateral oferece a mesma navegação em lista. `prefers-reduced-motion` desliga as animações.
- **Rótulos:** o tamanho da fonte é recalculado após cada zoom para ficar constante na tela, e um algoritmo guloso esconde rótulos que se sobrepõem (as unidades com empresas têm prioridade).
- **Idioma:** português, inglês, espanhol, francês, neerlandês, guarani ou quéchua. É escolhido pela aba de bandeiras (canto superior direito), fica salvo em `localStorage` e, na primeira visita, segue o idioma do navegador.
