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

Regras de agrupamento: ver docs/etapas/02-pipeline-geodados.md
"""
from __future__ import annotations

import json
import math
import sys
import time
import urllib.request
from pathlib import Path

import numpy as np
import shapely
from shapely.geometry import MultiPolygon, Polygon, shape
from shapely.ops import polylabel, unary_union

ROOT = Path(__file__).resolve().parent.parent
CACHE = ROOT / "tools" / ".cache" / "ibge"
OUT = ROOT / "site" / "data" / "geo"

USER_AGENT = "embedded-brazil-roadmap-build"
THRESHOLD = 500_000          # população mínima de um agrupamento
SPLIT_ABOVE = 4 * THRESHOLD  # agrupamentos acima disso são subdivididos
MAP_WIDTH = 1000.0           # largura do mapa do Brasil em unidades SVG

API_MALHA_UF = ("https://servicodados.ibge.gov.br/api/v3/malhas/estados/{uf}"
                "?formato=application/vnd.geo%2Bjson&qualidade=minima&intrarregiao=municipio")
API_MUNICIPIOS = "https://servicodados.ibge.gov.br/api/v1/localidades/municipios"
# Censo 2022 — população residente por município (tabela SIDRA 4709, variável 93)
API_POPULACAO = "https://apisidra.ibge.gov.br/values/t/4709/n6/all/v/93/p/2022"

REGION_ORDER = ["N", "NE", "CO", "SE", "S"]


# --------------------------------------------------------------------------- #
# Download com cache
# --------------------------------------------------------------------------- #
def fetch_json(url: str, cache_name: str):
    path = CACHE / cache_name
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
        self._geom = None

    @property
    def pop(self) -> int:
        return sum(m["pop"] for m in self.munis)

    @property
    def core(self) -> dict:
        return max(self.munis, key=lambda m: m["pop"])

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
    """Cidades >= THRESHOLD ficam isoladas; as demais partem das regiões
    geográficas imediatas do IBGE e são fundidas até que todo agrupamento
    some ao menos THRESHOLD habitantes."""
    cities = [Unit([m], True) for m in munis if m["pop"] >= THRESHOLD]
    by_imediata: dict[int, list[dict]] = {}
    for m in munis:
        if m["pop"] < THRESHOLD:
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
    return cities + split_groups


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
    proj = Projection(all_bounds[:, 0].min(), all_bounds[:, 1].min(),
                      all_bounds[:, 2].max(), all_bounds[:, 3].max())

    print("3/4 Agrupamentos por estado…")
    (OUT / "uf").mkdir(parents=True, exist_ok=True)
    state_geoms: dict[str, object] = {}
    summary = []
    for sigla in sorted(ufs):
        munis = []
        for code, g in raw_geoms[sigla]:
            info = dict(muni_meta[code])
            info["geom"] = shapely.make_valid(shapely.transform(g, proj))
            munis.append(info)
        units = build_units(munis)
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
                "ci": ci,
                "label": label_point(u.geom),
                "bbox": bbox_of(u.geom),
                "path": to_path(u.geom, 2),
                "munis": sorted(([m["code"], m["name"]] for m in u.munis),
                                key=lambda x: x[1]),
            })
        out_units.sort(key=lambda x: x["core"])
        doc = {"uf": sigla, "name": ufs[sigla]["name"], "threshold": THRESHOLD,
               "units": out_units}
        (OUT / "uf" / f"{sigla}.json").write_text(
            json.dumps(doc, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
        n_city = sum(1 for x in out_units if x["type"] == "city")
        summary.append(f"   {sigla}: {n_city} cidades + {len(out_units) - n_city} agrupamentos")
    print("\n".join(summary))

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
