"""Gera o contorno dos países da América do Sul em volta do Brasil.

Os países são só um adorno do mapa (ao clicar, o site mostra "Em breve").
Saída: site/data/geo/america-do-sul.json, na mesma projeção do brasil.json.

Fonte: Natural Earth, Admin 0 – Countries, escala 1:50m (domínio público).
O contorno do Brasil continua sendo o do IBGE. Na fronteira, cada vizinho é
estendido até encostar no contorno do IBGE, e o que sobrepõe o Brasil é
removido. Assim não sobram frestas nem sobreposições entre as duas fontes.

Uso (com o venv de tools/, que tem shapely):
    tools/.venv/Scripts/python tools/build_south_america.py
Precisa do cache do IBGE (tools/.cache/ibge), criado por build_geo.py.
"""

from __future__ import annotations

import json
import sys
import urllib.request
from pathlib import Path

import numpy as np
import shapely
from shapely.geometry import box, shape
from shapely.ops import unary_union

import build_geo as bg

NE_URL = ("https://raw.githubusercontent.com/nvkelso/natural-earth-vector/"
          "master/geojson/ne_50m_admin_0_countries.geojson")
NE_CACHE = bg.ROOT / "tools" / ".cache" / "naturalearth" / "ne_50m_admin_0_countries.geojson"
OUT_FILE = bg.OUT / "america-do-sul.json"

# Guiana Francesa faz parte da França no Natural Earth: recorta só a parte sul-americana.
FRENCH_GUIANA_BOX = box(-55.0, 1.5, -51.0, 6.5)
FRENCH_GUIANA_NAMES = {"pt": "Guiana Francesa", "en": "French Guiana", "es": "Guayana Francesa",
                       "fr": "Guyane", "nl": "Frans-Guyana", "gn": "Gujána Hyãsia",
                       "qu": "Fransis Guyana"}
# O Natural Earth não traz nomes em guarani.
GUARANI_NAMES = {
    "ARG": "Argentina", "BOL": "Mborívia", "CHL": "Chile", "COL": "Kolómbia",
    "ECU": "Ekuador", "GUY": "Gujána", "PRY": "Paraguái", "PER": "Perũ",
    "SUR": "Surinam", "URY": "Uruguái", "VEN": "Venesuéla",
}
# Nem em quéchua (grafia da Wikipédia em runasimi).
QUECHUA_NAMES = {
    "ARG": "Arhintina", "BOL": "Bulibiya", "CHL": "Chili", "COL": "Kulumbya",
    "ECU": "Ikwadur", "GUY": "Guyana", "PRY": "Paraguay", "PER": "Piruw",
    "SUR": "Surinam", "URY": "Uruguay", "VEN": "Winisuyla",
}
# Só o continente: corta ilhas distantes (Galápagos, Ilha de Páscoa, Juan Fernández),
# que esticariam o limite do zoom para o meio do Pacífico.
CONTINENT_BOX = box(-82.0, -56.5, -34.0, 13.5)
SKIP = {"BRA", "FLK"}          # Brasil vem do IBGE; Malvinas ficam fora da área visível
FIT_DEG = 0.12                 # quanto um vizinho pode crescer para encostar no Brasil (graus)
SIMPLIFY = 0.35                # tolerância de simplificação, em unidades SVG


def load_natural_earth() -> dict:
    if not NE_CACHE.exists():
        NE_CACHE.parent.mkdir(parents=True, exist_ok=True)
        req = urllib.request.Request(NE_URL, headers={"User-Agent": bg.USER_AGENT})
        with urllib.request.urlopen(req, timeout=180) as resp:
            NE_CACHE.write_bytes(resp.read())
    return json.loads(NE_CACHE.read_text(encoding="utf-8"))


def brazil_ibge():
    """Contorno do Brasil (IBGE) e a projeção usada pelo build_geo.py."""
    meta = bg.fetch_json(bg.API_MUNICIPIOS, "municipios.json")
    ufs = sorted({m["regiao-imediata"]["regiao-intermediaria"]["UF"]["sigla"] for m in meta})
    geoms = []
    for sigla in ufs:
        fc = bg.fetch_json(bg.API_MALHA_UF.format(uf=sigla), f"malha_{sigla}.json")
        geoms.extend(shape(f["geometry"]) for f in fc["features"])
    b = np.array([g.bounds for g in geoms])
    proj = bg.Projection(b[:, 0].min(), b[:, 1].min(), b[:, 2].max(), b[:, 3].max())
    return unary_union([g.buffer(0) for g in geoms]), proj


def main() -> int:
    print("1/3 Contorno do Brasil (cache do IBGE)…")
    brazil, proj = brazil_ibge()

    print("2/3 Países da América do Sul (Natural Earth 1:50m)…")
    ne = load_natural_earth()
    ne_brazil = None
    picked = []
    for f in ne["features"]:
        p = f["properties"]
        iso = p.get("ADM0_A3")
        if iso == "BRA":
            ne_brazil = shape(f["geometry"])
        if iso == "FRA":
            g = shape(f["geometry"]).intersection(FRENCH_GUIANA_BOX)
            picked.append(("GUF", FRENCH_GUIANA_NAMES, g))
        elif p.get("CONTINENT") == "South America" and iso not in SKIP:
            names = {lang: p.get(f"NAME_{lang.upper()}") or p["NAME"]
                     for lang in ("pt", "en", "es", "fr", "nl")}
            names["gn"] = GUARANI_NAMES.get(iso, names["es"])
            names["qu"] = QUECHUA_NAMES.get(iso, names["es"])
            picked.append((iso, names, shape(f["geometry"]).intersection(CONTINENT_BOX)))
    if ne_brazil is None:
        raise RuntimeError("Brasil não encontrado no Natural Earth")

    # Frestas entre as fontes ficam onde o Brasil do Natural Earth passa do
    # contorno do IBGE: o vizinho cresce só para dentro dessa faixa.
    gap_zone = ne_brazil.buffer(FIT_DEG)
    countries = []
    for iso, names, g in picked:
        grown = g.union(g.buffer(FIT_DEG).intersection(gap_zone))
        fitted = grown.difference(brazil)
        projected = shapely.transform(fitted, proj)
        projected = projected.simplify(SIMPLIFY, preserve_topology=True)
        if projected.is_empty:
            continue
        countries.append({
            "id": iso, "name": names,
            "label": bg.label_point(projected, 1), "path": bg.to_path(projected, 1),
        })
    countries.sort(key=lambda c: c["name"]["pt"])

    print("3/3 Gravando…")
    doc = {
        "source": "Natural Earth — Admin 0 Countries 1:50m (domínio público); "
                  "fronteiras ajustadas ao contorno do IBGE",
        "projection": "Mercator (mesma do brasil.json)",
        "countries": countries,
    }
    OUT_FILE.write_text(json.dumps(doc, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
    print(f"Concluído: {len(countries)} países, {OUT_FILE.stat().st_size / 1024:.0f} KB "
          f"em {OUT_FILE.relative_to(bg.ROOT)}")
    for c in countries:
        print(f"   {c['id']}  {c['name']['pt']}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
