#!/usr/bin/env python3
"""Converte database.csv -> site/data/companies.json.

É a ponte entre a base de referência e o site: sempre que o database.csv
mudar, basta rodar este script (ou dar push na main — o GitHub Actions roda
o script antes de publicar). Nada no front-end precisa ser alterado; áreas
de atuação, classes e porte novos aparecem automaticamente.

O que o script faz:
  1. valida que as colunas obrigatórias existem;
  2. liga cada empresa ao município do IBGE (Cidade_Sede + UF, com fallback
     para Municipios_Consolidados) e daí à cidade/agrupamento do mapa;
  3. normaliza área de atuação, classe, porte, FPGA, CNPJ e links;
  4. grava um JSON compacto e imprime um relatório de casamento.

Uso:
    python tools/build_companies.py [caminho/do/database.csv] [--strict]

--strict: falha (código 1) se alguma empresa com UF não for ligada a um
município — útil para revisar a base antes de publicar.

Biblioteca padrão apenas (roda no GitHub Actions sem instalar nada).
Requer site/data/geo/uf/*.json (gerados por tools/build_geo.py).
"""
from __future__ import annotations

import csv
import hashlib
import io
import json
import re
import sys
import unicodedata
from collections import Counter
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DEFAULT_CSV = ROOT / "database.csv"
GEO_UF = ROOT / "site" / "data" / "geo" / "uf"
OUT = ROOT / "site" / "data" / "companies.json"

# --------------------------------------------------------------------------- #
# Configuração do mapeamento de colunas
# --------------------------------------------------------------------------- #
COL = {
    "id": "ID_Unico",
    "name": "Empresa",
    "legal": "Razao_Social",
    "cnpj": "CNPJ",
    "cnpjs": "CNPJs_Formatados",
    "uf": "UF",
    "city": "Cidade_Sede",
    "cities": "Municipios_Consolidados",
    "area": "Categoria_Embarcados",       # "Área de atuação" do filtro de busca
    "classe": "Classe_Atuacao",
    "segment": "Segmento_Especialidade",
    "fpga": "Trabalha_com_FPGA",
    "size": "Porte",
    "site_type": "Tipo_Unidade",
    "desc": "Descricao_Atuacao_Atualizada",
    "desc_fallback": "Descricao_Consolidada",
    "site": "Site",
    "linkedin": "LinkedIn",
    "instagram": "Instagram",
}
REQUIRED = ["id", "name", "uf", "city", "area"]

# Rótulos conhecidos -> chave usada nas traduções do site (site/js/i18n.js).
# Valores novos ganham uma chave automática e são exibidos com o texto original.
AREA_KEYS = {
    "Produto próprio": "produto_proprio",
    "Desenvolvimento (firmware/hardware)": "desenvolvimento",
    "Fabricação/EMS": "fabricacao_ems",
    "ICT/Instituto de P&D": "ict",
    # "Design house de CI" é exibida como desenvolvimento eletrônico amplo: o foco
    # do levantamento são sistemas embarcados, não projeto de circuitos integrados.
    "Design house de CI": "eletronica_ampla",
    "Desenvolvimento eletrônico amplo": "eletronica_ampla",
    "Candidata (embarcados / adjacente)": "candidata",
}
# Nome exibido no lugar do texto do CSV (fallback do site quando falta tradução).
AREA_DISPLAY = {"eletronica_ampla": "Desenvolvimento eletrônico amplo"}
CLASS_KEYS = {
    "Empresas que produzem suas soluções para comercializar livremente": "comercial",
    "Fabricante de produtos que utilizam suas próprias soluções": "fabricante",
    "Centro de Pesquisa Público": "pesquisa_publica",
    "Centro de Pesquisa Privado": "pesquisa_privada",
    "Centros interligados a PDI sem necessariamente ter fins lucrativos": "pdi",
    "Candidata / A classificar": "candidata",
}
SIZE_KEYS = {
    "micro": "micro", "microempresa": "micro", "pequena": "pequena", "media": "media",
    "grande": "grande", "multinacional": "multinacional", "desconhecido": "desconhecido",
}
NO_UF = {"", "SEM_UF"}


def norm(text: str) -> str:
    """Minúsculas, sem acentos e sem pontuação (para casar nomes de cidades)."""
    text = unicodedata.normalize("NFD", text or "")
    text = "".join(ch for ch in text if unicodedata.category(ch) != "Mn")
    return re.sub(r"[^a-z0-9]+", " ", text.lower()).strip()


def slug(text: str) -> str:
    return norm(text).replace(" ", "_")[:48] or "outros"


def clean(value) -> str:
    return re.sub(r"\s+", " ", str(value or "")).strip()


def city_candidates(*fields: str) -> list[str]:
    """'Manaus (polo; conferir)' -> 'Manaus'; 'Pecém / Caucaia' -> ['Pecém', 'Caucaia']."""
    out = []
    for field in fields:
        field = re.sub(r"\(.*?\)", "", field or "")  # remove observações entre parênteses
        for part in re.split(r"[/;|]", field):
            part = part.strip(" -–,.")
            if part and norm(part) not in {"nao informado", "sem uf municipio", ""}:
                out.append(part)
    return out


def first_url(value: str) -> str:
    for token in re.split(r"[\s;,|]+", value or ""):
        token = token.strip()
        if token and ("." in token) and not token.startswith("@"):
            return token
    return ""


def load_municipios() -> dict[tuple[str, str], dict]:
    index = {}
    files = sorted(GEO_UF.glob("*.json"))
    if not files:
        raise SystemExit(f"ERRO: nenhum arquivo em {GEO_UF}. Rode tools/build_geo.py antes.")
    for f in files:
        doc = json.loads(f.read_text(encoding="utf-8"))
        for unit in doc["units"]:
            for code, name in unit["munis"]:
                index[(doc["uf"], norm(name))] = {
                    "muni": code, "name": name, "unit": unit["id"],
                    "unitCore": unit["core"], "unitKind": unit["type"],
                }
    return index


def count_by_municipio(csv_path: Path, munis: dict[tuple[str, str], str]) -> Counter:
    """Empresas por código de município, com o mesmo casamento de cidade do
    main(). `munis` mapeia (UF, nome normalizado) -> código IBGE. Usado pelo
    build_geo.py para reagrupar o mapa conforme a distribuição de empresas."""
    text = csv_path.read_bytes().decode("utf-8-sig")
    reader = csv.DictReader(io.StringIO(text, newline=""))
    header = reader.fieldnames or []
    get = lambda row, key: clean(row.get(COL[key], "")) if COL[key] in header else ""  # noqa: E731
    counts, seen = Counter(), set()
    for row in reader:
        cid = get(row, "id")
        if not cid or not get(row, "name") or cid in seen:
            continue
        seen.add(cid)
        uf = get(row, "uf").upper()
        if uf in NO_UF:
            continue
        for cand in city_candidates(get(row, "city"), get(row, "cities")):
            code = munis.get((uf, norm(cand)))
            if code:
                counts[code] += 1
                break
    return counts


def main(argv: list[str]) -> int:
    args = [a for a in argv if not a.startswith("--")]
    strict = "--strict" in argv
    csv_path = Path(args[0]) if args else DEFAULT_CSV
    if not csv_path.exists():
        print(f"ERRO: {csv_path} não encontrado", file=sys.stderr)
        return 1

    raw = csv_path.read_bytes()
    text = raw.decode("utf-8-sig")
    # newline="" preserva quebras de linha dentro de campos entre aspas
    reader = csv.DictReader(io.StringIO(text, newline=""))
    header = reader.fieldnames or []
    missing = [COL[k] for k in REQUIRED if COL[k] not in header]
    if missing:
        print(f"ERRO: colunas obrigatórias ausentes no CSV: {', '.join(missing)}", file=sys.stderr)
        return 1
    get = lambda row, key: clean(row.get(COL[key], "")) if COL[key] in header else ""  # noqa: E731

    municipios = load_municipios()
    companies, areas, classes = [], {}, {}
    stats = Counter()
    unmatched = Counter()
    seen_ids = set()

    for row in reader:
        cid, name = get(row, "id"), get(row, "name")
        if not cid or not name:
            stats["ignoradas (sem id/nome)"] += 1
            continue
        if cid in seen_ids:
            stats["ignoradas (id duplicado)"] += 1
            continue
        seen_ids.add(cid)

        uf = get(row, "uf").upper()
        uf = None if uf in NO_UF else uf
        loc = None
        if uf:
            for cand in city_candidates(get(row, "city"), get(row, "cities")):
                loc = municipios.get((uf, norm(cand)))
                if loc:
                    break
            if loc:
                stats["ligadas a município"] += 1
            else:
                stats["só com UF (cidade não identificada)"] += 1
                unmatched[(uf, get(row, "city"))] += 1
        else:
            stats["sem UF"] += 1

        area_keys = []
        for label in filter(None, (clean(x) for x in get(row, "area").split(";"))):
            key = AREA_KEYS.get(label, slug(label))
            areas.setdefault(key, AREA_DISPLAY.get(key, label))
            if key not in area_keys:
                area_keys.append(key)

        classe_label = get(row, "classe")
        classe = None
        if classe_label:
            classe = CLASS_KEYS.get(classe_label, slug(classe_label))
            classes.setdefault(classe, classe_label)

        fpga_raw = norm(get(row, "fpga"))
        fpga = True if fpga_raw == "sim" else False if fpga_raw in {"nao", "não"} else None
        cnpj = get(row, "cnpj") or clean(get(row, "cnpjs").split(";")[0])

        c = {
            "id": cid,
            "name": name,
            "legalName": get(row, "legal") or None,
            "cnpj": cnpj or None,
            "uf": uf,
            "city": loc["name"] if loc else (city_candidates(get(row, "city")) or [None])[0],
            "muni": loc["muni"] if loc else None,
            "unit": loc["unit"] if loc else None,
            "unitCore": loc["unitCore"] if loc else None,
            "unitKind": loc["unitKind"] if loc else None,
            "areas": area_keys,
            "classe": classe,
            "segment": get(row, "segment") or None,
            "fpga": fpga,
            "size": SIZE_KEYS.get(norm(get(row, "size"))),
            "siteType": get(row, "site_type") or None,
            "description": get(row, "desc") or get(row, "desc_fallback") or None,
            "site": first_url(get(row, "site")) or None,
            "linkedin": first_url(get(row, "linkedin")) or None,
            "instagram": first_url(get(row, "instagram")) or None,
        }
        companies.append({k: v for k, v in c.items() if v not in (None, "", [])})

    if not companies:
        print("ERRO: nenhuma empresa válida no CSV", file=sys.stderr)
        return 1

    doc = {
        "sample": False,
        "source": csv_path.name,
        "sourceSha256": hashlib.sha256(raw).hexdigest(),
        "generatedAt": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "total": len(companies),
        "areas": areas,
        "classes": classes,
        "companies": companies,
    }
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(doc, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")

    print(f"{OUT.relative_to(ROOT)}: {len(companies)} empresas, {OUT.stat().st_size / 1024:.0f} KB")
    for k, v in stats.most_common():
        print(f"  {k}: {v}")
    print(f"  áreas de atuação: {len(areas)} | classes: {len(classes)}")
    if unmatched:
        print("  cidades não identificadas (corrija Cidade_Sede/Municipios_Consolidados no CSV):")
        for (uf, city), n in unmatched.most_common(15):
            print(f"    {n:3}x {uf} / {city}")
    if strict and unmatched:
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
