#!/usr/bin/env python3
"""Gera site/data/companies.json com empresas FICTÍCIAS para o rascunho do
front-end (antes da integração com o database.csv).

As empresas são posicionadas em municípios reais para exercitar a navegação
região > estado > cidade/agrupamento, mas nomes, CNPJs e descrições são
placeholders explícitos. O arquivo sai marcado com "sample": true e o site
exibe um aviso de "dados fictícios" enquanto essa marca existir.

Uso:  python tools/build_sample_companies.py   (requer site/data/geo/uf/*.json)
"""
from __future__ import annotations

import itertools
import json
from datetime import date
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
GEO = ROOT / "site" / "data" / "geo" / "uf"
OUT = ROOT / "site" / "data" / "companies.json"

# (UF, município, quantidade de empresas fictícias)
PLACES = [
    ("SP", "São Paulo", 6), ("SP", "Campinas", 5), ("SP", "São José dos Campos", 3),
    ("SP", "São Carlos", 2), ("SP", "Barueri", 2), ("MG", "Santa Rita do Sapucaí", 4),
    ("MG", "Belo Horizonte", 3), ("RJ", "Rio de Janeiro", 3), ("ES", "Vitória", 2),
    ("AM", "Manaus", 4), ("PR", "Curitiba", 3), ("SC", "Florianópolis", 3),
    ("SC", "Joinville", 1), ("RS", "Porto Alegre", 3), ("PE", "Recife", 3),
    ("CE", "Fortaleza", 1), ("BA", "Salvador", 1), ("DF", "Brasília", 2),
    ("GO", "Goiânia", 1), ("PA", "Belém", 1),
]

AREAS = ["produto_proprio", "desenvolvimento", "fabricacao_ems", "ict", "design_house", "candidata"]
SIZES = ["micro", "pequena", "media", "grande", "multinacional", "desconhecido"]
SEGMENTS = [
    "IoT industrial / telemetria", "Firmware para dispositivos médicos",
    "Eletrônica automotiva", "Automação e controle embarcado",
    "Projeto de hardware (PCB)", "Sistemas de energia e medição",
    "Visão computacional embarcada", "Aceleração em FPGA",
]
UNIT_TYPES = ["Matriz", "Filial", "Centro de P&D", "Fábrica"]


def main():
    lookup = {}
    for f in GEO.glob("*.json"):
        doc = json.loads(f.read_text(encoding="utf-8"))
        for unit in doc["units"]:
            for code, name in unit["munis"]:
                lookup[(doc["uf"], name)] = (code, unit["id"], unit["core"], unit["type"])

    cyc_area, cyc_size = itertools.cycle(AREAS), itertools.cycle(SIZES)
    cyc_seg, cyc_type = itertools.cycle(SEGMENTS), itertools.cycle(UNIT_TYPES)
    companies, n = [], 0
    for uf, city, qty in PLACES:
        code, unit, unit_core, unit_kind = lookup[(uf, city)]
        for _ in range(qty):
            n += 1
            seg = next(cyc_seg)
            companies.append({
                "id": f"exemplo-{n:03d}",
                "name": f"Empresa Exemplo {n:02d}",
                "legalName": f"Empresa Exemplo {n:02d} Ltda. (fictícia)",
                "cnpj": f"00.000.000/0001-{n:02d}",
                "uf": uf, "city": city, "muni": code,
                "unit": unit, "unitCore": unit_core, "unitKind": unit_kind,
                "area": next(cyc_area), "segment": seg,
                "fpga": "FPGA" in seg, "size": next(cyc_size), "siteType": next(cyc_type),
                "description": (f"Empresa fictícia usada no rascunho do front-end. Atua com {seg.lower()} "
                                f"em {city} ({uf}). Os dados reais virão do database.csv."),
                "site": "https://example.com", "linkedin": "", "instagram": "",
            })
    OUT.write_text(json.dumps({"sample": True, "generatedAt": date.today().isoformat(),
                               "companies": companies}, ensure_ascii=False, indent=1),
                   encoding="utf-8")
    print(f"{OUT.relative_to(ROOT)}: {len(companies)} empresas fictícias")


if __name__ == "__main__":
    main()
