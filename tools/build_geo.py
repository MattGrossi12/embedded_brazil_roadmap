#!/usr/bin/env python3
"""Pipeline de geodados do Embedded Brazil Roadmap.

Baixa (com cache) as malhas municipais e a população do Censo 2022 do IBGE,
monta os agrupamentos de cidades (>= 500 mil habitantes) de cada estado e
gera os arquivos que o site consome:

    site/data/geo/brasil.json      regiões + estados (nível país / região)
    site/data/geo/uf/<UF>.json     cidades e agrupamentos de cada estado

Todas as geometrias derivam da MESMA malha municipal (qualidade "minima"),
portanto as fronteiras de agrupamentos, estados e regiões coincidem
exatamente em qualquer nível de zoom.

Uso:
    tools/.venv/Scripts/python tools/build_geo.py      (Windows)
    tools/.venv/bin/python tools/build_geo.py          (Linux/macOS)

Regras de agrupamento: ver docs/etapas/02-pipeline-de-geodados.md (base) e
docs/etapas/14-capitais-ilhas-e-reagrupamento.md (capitais, baías e
reagrupamento por empresas). Lê o database.csv para contar empresas.
"""
from __future__ import annotations

import json
import math
import sys
import time
import urllib.request
from collections import Counter
from pathlib import Path

import numpy as np
import shapely
from shapely.geometry import MultiPolygon, Polygon, shape
from shapely.ops import polylabel, unary_union

ROOT = Path(__file__).resolve().parent.parent
CACHE = ROOT / "tools" / ".cache" / "ibge"
OUT = ROOT / "site" / "data" / "geo"

USER_AGENT = "embedded-brazil-roadmap-build"
THRESHOLD = 300_000          # população mínima de um agrupamento (era 500 mil até a etapa 16)
SPLIT_ABOVE = 2_000_000      # agrupamentos acima disso são subdivididos
MAP_WIDTH = 1000.0           # largura do mapa do Brasil em unidades SVG

API_MALHA_UF = ("https://servicodados.ibge.gov.br/api/v3/malhas/estados/{uf}"
                "?formato=application/vnd.geo%2Bjson&qualidade=minima&intrarregiao=municipio")
API_MUNICIPIOS = "https://servicodados.ibge.gov.br/api/v1/localidades/municipios"
# Censo 2022 — população residente por município (tabela SIDRA 4709, variável 93)
API_POPULACAO = "https://apisidra.ibge.gov.br/values/t/4709/n6/all/v/93/p/2022"

REGION_ORDER = ["N", "NE", "CO", "SE", "S"]

# Capitais: sempre ficam como cidade própria no mapa, mesmo abaixo de
# THRESHOLD, e nunca são absorvidas por um agrupamento.
CAPITALS = {
    "1100205": "Porto Velho", "1200401": "Rio Branco", "1302603": "Manaus",
    "1400100": "Boa Vista", "1501402": "Belém", "1600303": "Macapá",
    "1721000": "Palmas", "2111300": "São Luís", "2211001": "Teresina",
    "2304400": "Fortaleza", "2408102": "Natal", "2507507": "João Pessoa",
    "2611606": "Recife", "2704302": "Maceió", "2800308": "Aracaju",
    "2927408": "Salvador", "3106200": "Belo Horizonte", "3205309": "Vitória",
    "3304557": "Rio de Janeiro", "3550308": "São Paulo", "4106902": "Curitiba",
    "4205407": "Florianópolis", "4314902": "Porto Alegre", "5002704": "Campo Grande",
    "5103403": "Cuiabá", "5208707": "Goiânia", "5300108": "Brasília",
}

# Reagrupamento por empresas: um agrupamento com menos de FEW_COMPANIES
# empresas que faz divisa com outro de mais de MANY_COMPANIES é desfeito e
# seus municípios vão para os vizinhos fortes.
FEW_COMPANIES = 2
MANY_COMPANIES = 4
# Alcance máximo: o agrupamento só é desfeito se todos os seus municípios
# ficarem a até esta distância (em linha reta) do núcleo que os recebe.
# Evita que um polo "engula" regiões distantes, como o interior inteiro.
MAX_REACH_KM = 180
# Área máxima de uma região com empresas: acima disso ela é dividida em
# partes contínuas. Regiões sem empresas (ex.: interior da Amazônia) e
# municípios que sozinhos passam do limite ficam como estão.
MAX_AREA_KM2 = 17_500

# A malha do IBGE atribui a água de baías aos municípios (Florianópolis fica
# "colada" no continente). Nessas baías, a água é recortada com a linha de
# costa do Natural Earth 1:10m. Cada entrada é um ponto dentro da água.
NE_LAND_URL = ("https://raw.githubusercontent.com/nvkelso/natural-earth-vector/"
               "master/geojson/ne_10m_land.geojson")
NE_LAND_CACHE = ROOT / "tools" / ".cache" / "naturalearth" / "ne_10m_land.geojson"
BAYS = {
    "SC": [("Baías Norte e Sul (Florianópolis)", -48.57, -27.56),
           ("Baía da Babitonga", -48.68, -26.28)],
    "ES": [("Baía de Vitória", -40.33, -20.27)],
    "MA": [("Estreito dos Mosquitos e Baía de São Marcos (São Luís)", -44.22, -2.72)],
    "BA": [("Baía de Todos os Santos", -38.67, -12.85)],
    "SP": [("Estuário de Santos", -46.36, -23.94)],
    "PR": [("Baía de Paranaguá", -48.43, -25.44)],
}
MIN_BAY_KM2 = 20


# --------------------------------------------------------------------------- #
# Download com cache
# --------------------------------------------------------------------------- #
def fetch_json(url: str, cache_name: str, path: Path | None = None):
    path = path or CACHE / cache_name
    if path.exists():
        return json.loads(path.read_text(encoding="utf-8"))
    path.parent.mkdir(parents=True, exist_ok=True)
    last_err = None
    for attempt in range(4):
        try:
            req = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
            with urllib.request.urlopen(req, timeout=120) as resp:
                raw = resp.read().decode("utf-8")
            data = json.loads(raw)
            path.write_text(raw, encoding="utf-8")
            return data
        except Exception as err:  # noqa: BLE001 — repetir em qualquer falha de rede
            last_err = err
            time.sleep(2 * (attempt + 1))
    raise RuntimeError(f"Falha ao baixar {url}: {last_err}")


def bay_water(sigla: str, geoms: list, land) -> object | None:
    """Água das baías de BAYS dentro do território do estado (lon/lat)."""
    bays = BAYS.get(sigla)
    if not bays:
        return None
    from shapely.geometry import Point
    water = unary_union(geoms).difference(land)
    picked = []
    for name, lon, lat in bays:
        pt = Point(lon, lat)
        cands = [w for w in polygons_of(water) if w.distance(pt) < 0.03]
        if not cands:
            raise RuntimeError(f"Baía não encontrada: {name} ({sigla})")
        w = min(cands, key=lambda w: w.distance(pt))
        km2 = w.area * 111.32 ** 2 * math.cos(math.radians(lat))
        if km2 < MIN_BAY_KM2:
            raise RuntimeError(f"Baía pequena demais: {name} ({km2:.0f} km²)")
        print(f"   recorte {sigla}: {name}, {km2:.0f} km²")
        picked.append(w)
    return unary_union(picked)


def load_land(bounds):
    fc = fetch_json(NE_LAND_URL, "", path=NE_LAND_CACHE)
    from shapely.geometry import box
    area = box(*bounds)
    return unary_union([shape(f["geometry"]).intersection(area) for f in fc["features"]
                        if shape(f["geometry"]).intersects(area)])


# --------------------------------------------------------------------------- #
# Projeção (Mercator) para coordenadas SVG
# --------------------------------------------------------------------------- #
class Projection:
    def __init__(self, lon_min: float, lat_min: float, lon_max: float, lat_max: float):
        self.lon0 = math.radians(lon_min)
        self.k = MAP_WIDTH / (math.radians(lon_max) - self.lon0)
        self.y_top = self._merc(math.radians(lat_max))
        self.height = (self.y_top - self._merc(math.radians(lat_min))) * self.k

    @staticmethod
    def _merc(phi):
        return np.log(np.tan(np.pi / 4 + phi / 2))

    def __call__(self, coords: np.ndarray) -> np.ndarray:
        lon = np.radians(coords[:, 0])
        lat = np.radians(coords[:, 1])
        x = (lon - self.lon0) * self.k
        y = (self.y_top - self._merc(lat)) * self.k
        return np.column_stack([x, y])


# --------------------------------------------------------------------------- #
# Serialização de geometria
# --------------------------------------------------------------------------- #
def polygons_of(geom):
    if geom.is_empty:
        return []
    if isinstance(geom, Polygon):
        return [geom]
    if isinstance(geom, MultiPolygon):
        return list(geom.geoms)
    # GeometryCollection resultante de uniões: manter só as áreas
    return [g for g in getattr(geom, "geoms", []) if isinstance(g, Polygon)]


def ring_to_path(coords, nd: int) -> str:
    out, last = [], None
    for x, y in coords[:-1]:  # o último ponto repete o primeiro
        p = (round(x, nd), round(y, nd))
        if p != last:
            out.append(f"{p[0]:g} {p[1]:g}")
            last = p
    if len(out) < 3:
        return ""
    return "M" + "L".join(out) + "Z"


def to_path(geom, nd: int = 2) -> str:
    parts = []
    for poly in polygons_of(geom):
        parts.append(ring_to_path(poly.exterior.coords, nd))
        for hole in poly.interiors:
            parts.append(ring_to_path(hole.coords, nd))
    return "".join(p for p in parts if p)


def label_point(geom, nd: int = 2):
    polys = polygons_of(geom)
    biggest = max(polys, key=lambda p: p.area)
    tol = max(math.sqrt(biggest.area) / 200, 0.01)
    pt = polylabel(biggest, tolerance=tol)
    return [round(pt.x, nd), round(pt.y, nd)]


def bbox_of(geom, nd: int = 2):
    x0, y0, x1, y1 = geom.bounds
    return [round(x0, nd), round(y0, nd), round(x1 - x0, nd), round(y1 - y0, nd)]


# --------------------------------------------------------------------------- #
# Agrupamento de cidades
# --------------------------------------------------------------------------- #
class Unit:
    """Uma cidade isolada (>= THRESHOLD) ou um agrupamento de municípios."""

    def __init__(self, munis: list[dict], standalone: bool):
        self.munis = munis
        self.standalone = standalone
        self.anchor = None  # núcleo fixo (código) depois de receber municípios
        self._geom = None

    @property
    def pop(self) -> int:
        return sum(m["pop"] for m in self.munis)

    @property
    def core(self) -> dict:
        if self.anchor:
            return next(m for m in self.munis if m["code"] == self.anchor)
        return max(self.munis, key=lambda m: m["pop"])

    @property
    def capital(self) -> bool:
        # A capital pode virar núcleo de um agrupamento (ao receber um pedaço
        # solto de um vizinho), mas continua sendo a capital e o rótulo.
        return self.core["code"] in CAPITALS

    @property
    def geom(self):
        if self._geom is None:
            self._geom = unary_union([m["geom"] for m in self.munis])
        return self._geom

    def absorb(self, other: "Unit"):
        self.munis += other.munis
        self.standalone = False
        self._geom = None


def build_units(munis: list[dict]) -> list[Unit]:
    """Cidades >= THRESHOLD e capitais ficam isoladas; as demais partem das
    regiões geográficas imediatas do IBGE e são fundidas até que todo
    agrupamento some ao menos THRESHOLD habitantes (ou até sobrarem só
    capitais por perto, caso de estados pouco populosos como AC e RR)."""
    alone = lambda m: m["pop"] >= THRESHOLD or m["code"] in CAPITALS  # noqa: E731
    cities = [Unit([m], True) for m in munis if alone(m)]
    capitals = [u for u in cities if u.capital]
    cities = [u for u in cities if not u.capital]
    by_imediata: dict[int, list[dict]] = {}
    for m in munis:
        if not alone(m):
            by_imediata.setdefault(m["imediata"], []).append(m)
    groups = [Unit(ms, False) for ms in by_imediata.values()]

    while True:
        small = [g for g in groups if g.pop < THRESHOLD]
        if not small or (len(groups) == 1 and not cities):
            break
        g = min(small, key=lambda u: u.pop)
        others = [h for h in groups if h is not g]
        neighbors = [h for h in others if g.geom.intersects(h.geom)]
        target = None
        if neighbors:
            inter = g.core["intermediaria"]
            same = [h for h in neighbors if h.core["intermediaria"] == inter]
            target = min(same or neighbors, key=lambda u: u.pop)
        elif others:
            c = g.geom.centroid
            target = min(others, key=lambda u: u.geom.centroid.distance(c))
        elif cities:
            # Só restam cidades grandes: funde com a mais próxima, que passa
            # a ser o núcleo de um agrupamento.
            c = g.geom.centroid
            target = min(cities, key=lambda u: u.geom.centroid.distance(c))
            cities.remove(target)
            groups.append(target)
        if target is None:
            break
        target.absorb(g)
        groups.remove(g)

    split_groups = []
    for g in groups:
        split_groups.extend(split_large(g))
    return capitals + cities + split_groups


def shares_border(a, b) -> bool:
    """Divisa de verdade (linha), não só um ponto em comum."""
    return a.intersects(b) and a.intersection(b).length > 0


def rebalance(units: list[Unit], counts: dict[str, int], log: list[str]) -> list[Unit]:
    """Desfaz agrupamentos com poucas empresas ao lado de vizinhos fortes.

    Um agrupamento com menos de FEW_COMPANIES empresas que faz divisa com
    algum vizinho de mais de MANY_COMPANIES é dividido entre esses vizinhos
    fortes (capitais ficam de fora: elas sempre são só a cidade). Cada
    município vai para o vizinho cujo núcleo está mais perto por um caminho
    de municípios contíguos, então todo agrupamento continua contínuo.

    É uma passada só, com as vizinhanças originais: quem recebe municípios
    não passa a "alcançar" os vizinhos do agrupamento desfeito (senão um
    polo litorâneo engoliria o interior inteiro em cadeia). Quem recebe
    mantém o nome do seu núcleo, onde estão as empresas."""
    import heapq

    def n_companies(u: Unit) -> int:
        return sum(counts.get(m["code"], 0) for m in u.munis)

    weak = []
    for g in units:
        if g.standalone or n_companies(g) >= FEW_COMPANIES:
            continue
        # Só vizinhos fortes da mesma região intermediária do IBGE (o polo
        # regional): evita, por exemplo, mandar o litoral da Baixada
        # Santista para regiões do planalto.
        inter = g.core["intermediaria"]
        strong = [h for h in units if h is not g and not h.capital
                  and h.core["intermediaria"] == inter
                  and n_companies(h) > MANY_COMPANIES and shares_border(g.geom, h.geom)]
        if strong:
            # Se o grupo faz divisa com o polo da sua própria região imediata
            # do IBGE (cidade maior que o núcleo dele), vai inteiro para esse
            # polo, mesmo com poucas empresas: Guarujá e Bertioga vão para
            # Santos, não para o planalto.
            polo = [h for h in units if h is not g and not h.capital
                    and h.core["imediata"] == g.core["imediata"]
                    and h.core["pop"] > g.core["pop"] and shares_border(g.geom, h.geom)]
            if polo:
                strong = [max(polo, key=lambda h: h.core["pop"])]
            weak.append((n_companies(g), g.pop, g, strong))
    for _, _, g, strong in sorted(weak, key=lambda w: (w[0], w[1])):

        # Dijkstra a partir do núcleo de cada vizinho forte, andando só pelos
        # municípios do próprio vizinho e do agrupamento desfeito.
        owner = {m["code"]: i for i, h in enumerate(strong) for m in h.munis}
        loose = {m["code"]: m for m in g.munis}
        nodes = {**{m["code"]: m for h in strong for m in h.munis}, **loose}
        pts = {c: m["geom"].representative_point() for c, m in nodes.items()}
        tree = shapely.STRtree([m["geom"] for m in nodes.values()])
        codes = list(nodes)
        adj = {c: [codes[j] for j in tree.query(nodes[c]["geom"])
                   if codes[j] != c and shares_border(nodes[c]["geom"], nodes[codes[j]]["geom"])]
               for c in nodes}
        heap = [(0.0, h.core["code"], i) for i, h in enumerate(strong)]
        dest: dict[str, int] = {}
        seen: set[tuple[str, int]] = set()
        while heap:
            d, c, i = heapq.heappop(heap)
            if (c, i) in seen:
                continue
            seen.add((c, i))
            if c in loose:
                if c in dest:
                    continue
                dest[c] = i
            for nb in adj[c]:
                if (nb in loose and nb not in dest) or owner.get(nb) == i:
                    heapq.heappush(heap, (d + pts[c].distance(pts[nb]), nb, i))
        for c, m in loose.items():
            if c not in dest:  # sem caminho contíguo (ilha): vai para o mais próximo
                dest[c] = min(range(len(strong)), key=lambda k: strong[k].geom.distance(m["geom"]))
        reach = max(km(strong[dest[c]].core["ll"], m["ll"]) for c, m in loose.items())
        got = Counter(dest.values())
        split = ", ".join(f"{strong[i].core['name']} +{n}" for i, n in got.most_common())
        what = (f"{g.core['name']} ({len(g.munis)} municípios, {n_companies(g)} empresa(s)) "
                f"-> {split}; alcance {reach:.0f} km")
        if reach > MAX_REACH_KM:
            log.append(f"mantido  {what}")
            continue
        for h in strong:
            h.anchor = h.anchor or h.core["code"]
        for c, m in loose.items():
            strong[dest[c]].munis.append(m)
        for i in got:
            strong[i].standalone = False
            strong[i]._geom = None
        units.remove(g)
        log.append(f"desfeito {what}")
    return units


# Uma região está "dentro" de outra quando a vizinha cobre ao menos esta
# fração da sua borda em terra (divisas com outras regiões e com outros
# estados; mar e fronteira com outros países não contam) e ao menos
# ENCLAVE_TOTAL da borda inteira.
ENCLAVE_LAND = 0.6
ENCLAVE_TOTAL = 0.5


def find_enclave(units: list[Unit], others):
    """A região mais "cercada" por uma única vizinha, ou None."""
    worst = None
    for a in units:
        bd = a.geom.boundary
        total = bd.length
        shares = {id(b): (b, bd.intersection(b.geom).length) for b in units
                  if b is not a and a.geom.intersects(b.geom)}
        if not shares or not total:
            continue
        land = sum(x for _, x in shares.values())
        if others is not None:
            land += bd.intersection(others).length
        b, shared = max(shares.values(), key=lambda x: x[1])
        if land and shared / land >= ENCLAVE_LAND and shared / total >= ENCLAVE_TOTAL:
            if worst is None or shared / land > worst[2]:
                worst = (a, b, shared / land)
    return worst


def fix_enclaves(units: list[Unit], others, log: list[str]) -> list[Unit]:
    """Nenhuma região fica dentro de outra (ex.: Palmas dentro da Região de
    Gurupi, Sorocaba dentro da Região de Itu).

    Se a região de dentro é capital, tem a cidade-núcleo maior ou é uma
    cidade com THRESHOLD habitantes, a de fora é redividida entre os dois
    núcleos: cada município vai para o mais perto por um caminho contínuo.
    Se a sobra da de fora ficar abaixo de THRESHOLD (e o núcleo dela for o
    menor), a de dentro fica com tudo. Nos outros casos, a de dentro é
    absorvida pela de fora."""
    for _ in range(60):
        hit = find_enclave(units, others)
        if not hit:
            break
        inner, outer, frac = hit
        before = f"{inner.core['name']} dentro de {outer.core['name']} ({frac:.0%} da divisa)"
        # A de dentro mantém sua região se for capital, a maior cidade das
        # duas ou uma cidade que sozinha já tem THRESHOLD habitantes.
        inner_wins = inner.capital or (not outer.capital and (
            inner.core["pop"] >= outer.core["pop"] or inner.core["pop"] >= THRESHOLD))
        if not inner_wins:
            outer.anchor = outer.anchor or outer.core["code"]
            outer.munis += inner.munis
            outer.standalone = False
            outer._geom = None
            units.remove(inner)
            log.append(f"enclave  {before} -> absorvida por {outer.core['name']}")
            continue
        inner.anchor = inner.core["code"]
        take = split_between(inner, outer)
        rest = [m for m in outer.munis if m not in take]
        # Sobra pequena vai toda para a de dentro, a não ser que a de fora
        # tenha o núcleo maior (aí a sobra já tem o seu polo e fica).
        if not rest or (sum(m["pop"] for m in rest) < THRESHOLD
                        and outer.core["pop"] <= inner.core["pop"]):
            take, rest = outer.munis, []
        inner.munis += take
        inner.standalone = False
        inner._geom = None
        if rest:
            outer.munis = rest
            outer.anchor = outer.anchor if any(m["code"] == outer.anchor for m in rest) else None
            outer._geom = None
            what = f"{inner.core['name']} +{len(take)}, {outer.core['name']} fica com {len(rest)}"
        else:
            units.remove(outer)
            what = f"{inner.core['name']} fica com tudo (+{len(take)})"
        log.append(f"enclave  {before} -> {what}")
    return units


def split_between(inner: Unit, outer: Unit) -> list[dict]:
    """Municípios de `outer` mais perto (por caminho contínuo) do núcleo de
    `inner` do que do núcleo de `outer`."""
    import heapq
    ms = inner.munis + outer.munis
    tree = shapely.STRtree([m["geom"] for m in ms])
    adj = {i: [int(j) for j in tree.query(m["geom"])
               if int(j) != i and shares_border(m["geom"], ms[int(j)]["geom"])]
           for i, m in enumerate(ms)}
    n_in = len(inner.munis)
    c_in, c_out = inner.core["ll"], outer.core["ll"]
    heap = [(km(c_in, ms[i]["ll"]), i, 0) for i in range(n_in)]
    core_out = next(i for i in range(n_in, len(ms)) if ms[i]["code"] == outer.core["code"])
    heap.append((0.0, core_out, 1))
    heapq.heapify(heap)
    label: dict[int, int] = {}
    while heap:
        d, i, side = heapq.heappop(heap)
        if i in label:
            continue
        label[i] = side
        for j in adj[i]:
            if j not in label and (j >= n_in or side == 0):
                heapq.heappush(heap, (d + km(ms[i]["ll"], ms[j]["ll"]), j, side))
    return [ms[i] for i in range(n_in, len(ms))
            if label.get(i, 0 if km(c_in, ms[i]["ll"]) < km(c_out, ms[i]["ll"]) else 1) == 0]


def fix_contiguity(units: list[Unit], log: list[str]) -> list[Unit]:
    """Todo agrupamento fica contínuo.

    Uma região imediata do IBGE que cerca uma cidade isolada (ex.: a de
    Porto Alegre) fica partida quando a cidade sai dela, e a bisseção de
    grupos grandes também pode partir um grupo. Cada agrupamento fica só
    com a parte contínua que contém o núcleo; um pedaço solto com pelo menos
    THRESHOLD habitantes vira um agrupamento próprio, e um menor vai para a
    maior vizinha direta: a que tem a cidade-núcleo mais populosa, que pode
    ser uma capital (o pedaço de Guaíba e Eldorado do Sul, separado da
    Região de Canoas por Porto Alegre, vai para Porto Alegre).
    Pedaços sem vizinho (ilhas) ficam onde estão."""
    changed = True
    while changed:
        changed = False
        for g in [u for u in units if not u.standalone]:
            comps = components(g.munis)
            if len(comps) < 2:
                continue
            core = g.core["code"]
            main = next(c for c in comps if any(m["code"] == core for m in c))
            for piece in (c for c in comps if c is not main):
                piece_geom = unary_union([m["geom"] for m in piece])
                pop = sum(m["pop"] for m in piece)
                names = ", ".join(sorted(m["name"] for m in piece)[:4])
                if pop >= THRESHOLD:
                    target = Unit(piece, False)
                    units.append(target)
                    what = f"novo agrupamento ({target.core['name']})"
                else:
                    nbs = [h for h in units if h is not g and shares_border(piece_geom, h.geom)]
                    if not nbs:
                        continue  # ilha: fica com o agrupamento
                    # Primeiro um vizinho da mesma região imediata do IBGE do
                    # pedaço (Itanhaém e Peruíbe vão para Praia Grande, não
                    # para São Paulo); entre eles, o maior polo: a
                    # cidade-núcleo mais populosa.
                    imed = Counter()
                    for m in piece:
                        imed[m["imediata"]] += m["pop"]
                    home = imed.most_common(1)[0][0]
                    same = [h for h in nbs if h.core["imediata"] == home]
                    target = max(same or nbs, key=lambda h: (h.core["pop"], h.pop))
                    target.anchor = target.anchor or target.core["code"]
                    target.munis += piece
                    target.standalone = False
                    target._geom = None
                    what = target.core["name"]
                g.munis = [m for m in g.munis if m not in piece]
                g._geom = None
                log.append(f"contínuo {g.core['name']}: pedaço solto ({len(piece)} município(s): "
                           f"{names}{'…' if len(piece) > 4 else ''}) -> {what}")
                changed = True
            if changed:
                break
    return units


def limit_area(units: list[Unit], counts: dict[str, int], log: list[str]) -> list[Unit]:
    """Divide regiões com empresas maiores que MAX_AREA_KM2.

    Bisseção equilibrada e contínua: uma parte cresce a partir do núcleo, a
    outra a partir do município mais distante dele; a cada passo, a parte
    de menor área anexa o município vizinho mais perto da sua semente. As
    duas ficam contínuas e com áreas parecidas. Repete até todas as partes
    caberem no limite (ou terem um município só)."""
    def area(ms):
        return sum(m["km2"] for m in ms)

    def has_companies(u):
        return any(counts.get(m["code"], 0) for m in u.munis)

    out = []
    for u in units:
        if u.standalone or len(u.munis) < 2 or area(u.munis) <= MAX_AREA_KM2 or not has_companies(u):
            out.append(u)
            continue
        parts = [u.munis]
        done = []
        while parts:
            ms = parts.pop()
            if len(ms) < 2 or area(ms) <= MAX_AREA_KM2:
                done.append(ms)
                continue
            seed_a = next((m for m in ms if m["code"] == u.core["code"]), None) \
                or max(ms, key=lambda m: m["pop"])
            # Testa como segunda semente os 6 municípios mais distantes do
            # núcleo e fica com a divisão em que nenhuma parte "embrulha" a
            # outra (menor fração da borda de uma parte encostada na outra).
            far = sorted((m for m in ms if m is not seed_a),
                         key=lambda m: -km(seed_a["ll"], m["ll"]))[:6]
            options = [bisect_balanced(ms, seed_a, b) for b in far]
            parts += min(options, key=wrap_score)
        done = merge_small_parts(done, area)
        first = True
        pieces = []
        for ms in sorted(done, key=lambda ms: not any(m["code"] == u.core["code"] for m in ms)):
            piece = Unit(ms, False)
            if first:  # a parte com o núcleo mantém nome (e capital)
                piece.anchor = u.core["code"]
                first = False
            pieces.append(piece)
        out += pieces
        log.append(f"área     {u.core['name']} ({area(u.munis):,.0f} km²) -> "
                   + ", ".join(f"{p.core['name']} {area(p.munis):,.0f} km²" for p in pieces))
    return out


def merge_small_parts(parts: list[list[dict]], area) -> list[list[dict]]:
    """Junta partes pequenas (< 30% do limite) à vizinha menor da mesma
    região, se a soma couber no limite. A bisseção às vezes deixa sobras."""
    parts = [list(p) for p in parts]
    while True:
        geoms = [unary_union([m["geom"] for m in p]) for p in parts]
        best = None
        for i, p in enumerate(parts):
            if area(p) >= 0.3 * MAX_AREA_KM2:
                continue
            nbs = [j for j in range(len(parts)) if j != i and shares_border(geoms[i], geoms[j])
                   and area(p) + area(parts[j]) <= MAX_AREA_KM2]
            if nbs:
                j = min(nbs, key=lambda j: area(parts[j]))
                if best is None or area(p) < area(parts[best[0]]):
                    best = (i, j)
        if best is None:
            return parts
        i, j = best
        parts[j] += parts[i]
        del parts[i]


def wrap_score(halves: list[list[dict]]) -> float:
    """Maior fração da borda de uma metade que encosta na outra metade."""
    if not all(halves):
        return math.inf
    g = [unary_union([m["geom"] for m in h]) for h in halves]
    shared = g[0].boundary.intersection(g[1]).length
    return max(shared / x.boundary.length for x in g if x.boundary.length)


def bisect_balanced(ms: list[dict], seed_a: dict, seed_b: dict) -> list[list[dict]]:
    tree = shapely.STRtree([m["geom"] for m in ms])
    adj = {i: [int(j) for j in tree.query(m["geom"])
               if int(j) != i and shares_border(m["geom"], ms[int(j)]["geom"])]
           for i, m in enumerate(ms)}
    idx = {id(m): i for i, m in enumerate(ms)}
    seeds = [idx[id(seed_a)], idx[id(seed_b)]]
    owner = {seeds[0]: 0, seeds[1]: 1}
    size = [ms[seeds[0]]["km2"], ms[seeds[1]]["km2"]]
    while len(owner) < len(ms):
        grown = False
        for side in sorted((0, 1), key=lambda k: size[k]):
            frontier = {j for i, o in owner.items() if o == side for j in adj[i] if j not in owner}
            if not frontier:
                continue
            j = min(frontier, key=lambda j: km(ms[seeds[side]]["ll"], ms[j]["ll"]))
            owner[j] = side
            size[side] += ms[j]["km2"]
            grown = True
            break
        if not grown:  # restos sem ligação (ilhas): vão para a parte mais perto
            for j in range(len(ms)):
                if j not in owner:
                    owner[j] = min((0, 1), key=lambda k: km(ms[seeds[k]]["ll"], ms[j]["ll"]))
    return [[ms[i] for i in range(len(ms)) if owner[i] == side] for side in (0, 1)]


def area_km2(geom) -> float:
    """Área em km² de uma geometria em lon/lat (Lambert azimutal equivalente)."""
    if geom.is_empty:
        return 0.0
    lon0, lat0 = map(math.radians, geom.centroid.coords[0])
    radius = 6371.0072  # raio autálico

    def laea(c):
        lon, lat = np.radians(c[:, 0]), np.radians(c[:, 1])
        k = np.sqrt(2 / (1 + math.sin(lat0) * np.sin(lat)
                         + math.cos(lat0) * np.cos(lat) * np.cos(lon - lon0)))
        x = radius * k * np.cos(lat) * np.sin(lon - lon0)
        y = radius * k * (math.cos(lat0) * np.sin(lat)
                          - math.sin(lat0) * np.cos(lat) * np.cos(lon - lon0))
        return np.column_stack([x, y])

    return shapely.transform(geom, laea).area


def components(munis: list[dict]) -> list[list[dict]]:
    """Componentes conexos de municípios (vizinhos = divisa em linha)."""
    tree = shapely.STRtree([m["geom"] for m in munis])
    seen, out = set(), []
    for i in range(len(munis)):
        if i in seen:
            continue
        stack, comp = [i], []
        seen.add(i)
        while stack:
            j = stack.pop()
            comp.append(munis[j])
            for k in tree.query(munis[j]["geom"]):
                k = int(k)
                if k not in seen and shares_border(munis[j]["geom"], munis[k]["geom"]):
                    seen.add(k)
                    stack.append(k)
        out.append(comp)
    return out


def km(a, b) -> float:
    """Distância em linha reta entre dois pontos (lon, lat), em km."""
    lon1, lat1, lon2, lat2 = map(math.radians, (*a, *b))
    h = (math.sin((lat2 - lat1) / 2) ** 2
         + math.cos(lat1) * math.cos(lat2) * math.sin((lon2 - lon1) / 2) ** 2)
    return 6371 * 2 * math.asin(math.sqrt(h))


def split_large(unit: Unit) -> list[Unit]:
    """Divide agrupamentos muito populosos (> SPLIT_ABOVE) por bisseção
    geográfica ao longo do eixo mais extenso, cortando na mediana de
    população. Cada metade mantém ao menos THRESHOLD habitantes."""
    if unit.standalone or unit.pop <= SPLIT_ABOVE or len(unit.munis) < 2:
        return [unit]
    pts = {m["code"]: m["geom"].representative_point() for m in unit.munis}
    x0, y0, x1, y1 = unit.geom.bounds
    axis = "x" if (x1 - x0) >= (y1 - y0) else "y"
    ordered = sorted(unit.munis, key=lambda m: getattr(pts[m["code"]], axis))
    half, acc, cut = unit.pop / 2, 0, 1
    for i, m in enumerate(ordered):
        acc += m["pop"]
        if acc >= half:
            cut = max(1, min(i + 1, len(ordered) - 1))
            break
    a, b = Unit(ordered[:cut], False), Unit(ordered[cut:], False)
    if a.pop < THRESHOLD or b.pop < THRESHOLD:
        return [unit]
    return split_large(a) + split_large(b)


def color_units(units: list[Unit]) -> list[int]:
    """Coloração gulosa: vizinhos recebem tons diferentes (0..3)."""
    order = sorted(range(len(units)), key=lambda i: -units[i].pop)
    colors = [-1] * len(units)
    for i in order:
        used = {colors[j] for j in range(len(units))
                if j != i and colors[j] >= 0 and units[i].geom.intersects(units[j].geom)}
        colors[i] = next(c for c in range(8) if c not in used) % 4
    return colors


# --------------------------------------------------------------------------- #
# Principal
# --------------------------------------------------------------------------- #
def main() -> int:
    print("1/4 Metadados de municípios e população (Censo 2022)…")
    meta = fetch_json(API_MUNICIPIOS, "municipios.json")
    pop_rows = fetch_json(API_POPULACAO, "populacao_censo2022.json")
    population = {}
    for row in pop_rows[1:]:
        try:
            population[row["D1C"]] = int(row["V"])
        except (KeyError, ValueError):
            continue

    ufs: dict[str, dict] = {}
    muni_meta: dict[str, dict] = {}
    for m in meta:
        im = m["regiao-imediata"]
        uf = im["regiao-intermediaria"]["UF"]
        sigla = uf["sigla"]
        ufs.setdefault(sigla, {"code": uf["id"], "name": uf["nome"],
                               "region": uf["regiao"]["sigla"]})
        muni_meta[str(m["id"])] = {
            "code": str(m["id"]), "name": m["nome"], "uf": sigla,
            "imediata": im["id"], "intermediaria": im["regiao-intermediaria"]["id"],
            "pop": population.get(str(m["id"]), 0),
        }
    missing = [c for c, m in muni_meta.items() if m["pop"] == 0]
    if missing:
        print(f"   aviso: {len(missing)} municípios sem população no SIDRA")

    print("2/4 Malhas municipais por UF (IBGE, qualidade mínima)…")
    raw_geoms: dict[str, list] = {}
    for sigla in sorted(ufs):
        fc = fetch_json(API_MALHA_UF.format(uf=sigla), f"malha_{sigla}.json")
        raw_geoms[sigla] = [(f["properties"]["codarea"], shape(f["geometry"]))
                            for f in fc["features"]]

    all_bounds = np.array([g.bounds for lst in raw_geoms.values() for _, g in lst])
    lon_min, lat_min = all_bounds[:, 0].min(), all_bounds[:, 1].min()
    lon_max, lat_max = all_bounds[:, 2].max(), all_bounds[:, 3].max()
    proj = Projection(lon_min, lat_min, lon_max, lat_max)

    print("   linha de costa do Natural Earth 1:10m para recortar baías…")
    land = load_land((lon_min - 1, lat_min - 1, lon_max + 1, lat_max + 1))
    water = {s: bay_water(s, [g for _, g in raw_geoms[s]], land) for s in BAYS}

    print("   empresas por município (database.csv)…")
    import build_companies as bc
    by_name = {(m["uf"], bc.norm(m["name"])): c for c, m in muni_meta.items()}
    counts = bc.count_by_municipio(bc.DEFAULT_CSV, by_name) if bc.DEFAULT_CSV.exists() else Counter()
    print(f"   {sum(counts.values())} empresas ligadas a {len(counts)} municípios")
    for code, name in CAPITALS.items():
        if muni_meta.get(code, {}).get("name") != name:
            raise RuntimeError(f"Capital com código errado: {code} {name}")
    rebalance_log: list[str] = []

    print("3/4 Agrupamentos por estado…")
    (OUT / "uf").mkdir(parents=True, exist_ok=True)
    state_geoms: dict[str, object] = {}
    summary = []
    # Contorno de cada estado (lon/lat), para saber que parte da borda de uma
    # região faz divisa com outro estado (e não com o mar ou outro país).
    state_raw = {s: unary_union([shapely.make_valid(g) for _, g in raw_geoms[s]]) for s in ufs}
    for sigla in sorted(ufs):
        near = [state_raw[o] for o in ufs
                if o != sigla and state_raw[o].intersects(state_raw[sigla].buffer(0.05))]
        others = shapely.make_valid(shapely.transform(unary_union(near), proj)) if near else None
        munis = []
        for code, g in raw_geoms[sigla]:
            info = dict(muni_meta[code])
            g = shapely.make_valid(g)
            if water.get(sigla) is not None:
                cut = g.difference(water[sigla])
                # Ilhas pequenas que o Natural Earth não tem (ex.: Madre de
                # Deus) sumiriam: nesses casos o município fica como no IBGE.
                if cut.area >= 0.15 * g.area:
                    g = cut
                else:
                    print(f"   recorte ignorado em {info['name']} ({sigla}): ilha fora da costa do Natural Earth")
            rp = g.representative_point()
            info["ll"] = (rp.x, rp.y)
            info["km2"] = area_km2(g)
            info["geom"] = shapely.make_valid(shapely.transform(g, proj))
            munis.append(info)
        units = build_units(munis)
        log: list[str] = []
        units = rebalance(units, counts, log)
        units = fix_contiguity(units, log)
        for _ in range(4):  # enclaves e limite de área até estabilizar
            units = fix_enclaves(units, others, log)
            units = limit_area(units, counts, log)
            if not find_enclave(units, others):
                break
        left = find_enclave(units, others)
        if left:
            log.append(f"AVISO    enclave restante: {left[0].core['name']} dentro de "
                       f"{left[1].core['name']} ({left[2]:.0%} da divisa em terra)")
        rebalance_log += [f"   {sigla}: {line}" for line in log]
        colors = color_units(units)
        state_geom = unary_union([u.geom for u in units])
        state_geoms[sigla] = state_geom

        out_units = []
        for u, ci in zip(units, colors):
            core = u.core
            kind = "city" if u.standalone else "group"
            out_units.append({
                "id": ("c" if kind == "city" else "r") + core["code"],
                "type": kind,
                "core": core["name"],
                "pop": u.pop,
                "km2": round(sum(m["km2"] for m in u.munis)),
                "ci": ci,
                "label": label_point(core["geom"] if u.capital else u.geom),
                "bbox": bbox_of(u.geom),
                "path": to_path(u.geom, 2),
                "munis": sorted(([m["code"], m["name"]] for m in u.munis),
                                key=lambda x: x[1]),
            })
            if u.capital:
                out_units[-1]["capital"] = True
        out_units.sort(key=lambda x: x["core"])
        doc = {"uf": sigla, "name": ufs[sigla]["name"], "threshold": THRESHOLD,
               "units": out_units}
        (OUT / "uf" / f"{sigla}.json").write_text(
            json.dumps(doc, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
        n_city = sum(1 for x in out_units if x["type"] == "city")
        summary.append(f"   {sigla}: {n_city} cidades + {len(out_units) - n_city} agrupamentos")
    print("\n".join(summary))
    n_done = sum(1 for line in rebalance_log if "desfeito" in line)
    print(f"   reagrupamento por empresas: {n_done} agrupamento(s) desfeito(s)")
    print("\n".join(rebalance_log))

    print("4/4 Estados e regiões (nível país)…")
    states = []
    for sigla in sorted(ufs, key=lambda s: ufs[s]["name"]):
        g = state_geoms[sigla]
        states.append({
            "uf": sigla, "code": ufs[sigla]["code"], "name": ufs[sigla]["name"],
            "region": ufs[sigla]["region"], "label": label_point(g, 1),
            "bbox": bbox_of(g, 1), "path": to_path(g, 1),
        })
    regions = []
    for rid in REGION_ORDER:
        members = [s for s in states if s["region"] == rid]
        g = unary_union([state_geoms[s["uf"]] for s in members])
        regions.append({
            "id": rid, "states": [s["uf"] for s in members],
            "label": label_point(g, 1), "bbox": bbox_of(g, 1), "path": to_path(g, 1),
        })
    brasil = {
        "source": "IBGE — malhas territoriais (API v3, qualidade mínima) e Censo 2022",
        "projection": "Mercator",
        "width": MAP_WIDTH, "height": round(proj.height, 1),
        "regions": regions, "states": states,
    }
    (OUT / "brasil.json").write_text(
        json.dumps(brasil, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")

    total = sum(f.stat().st_size for f in OUT.rglob("*.json"))
    print(f"Concluído: {len(states)} estados, {len(regions)} regiões, "
          f"{total / 1024:.0f} KB em {OUT.relative_to(ROOT)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
