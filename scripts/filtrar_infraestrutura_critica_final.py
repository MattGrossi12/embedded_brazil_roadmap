from __future__ import annotations

import csv
import re
import unicodedata
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "base_escopo_embarcados_final_sem_333_nao_aderentes.csv"
OUTPUT = ROOT / "empresas_infraestrutura_critica_final.csv"
REPORT = ROOT / "results" / "relatorio_infraestrutura_critica_final.md"


def norm(value: str) -> str:
    value = unicodedata.normalize("NFKD", value or "")
    return "".join(ch for ch in value if not unicodedata.combining(ch)).lower()


def compact(value: str, limit: int = 600) -> str:
    return re.sub(r"\s+", " ", value or "").strip()[:limit]


CATEGORIES = {
    "Saneamento de água": re.compile(
        r"saneamento|agua e esgoto|abastecimento de agua|tratamento de agua|tratamento de esgoto|"
        r"hidrometria|macromedicao|telemetria hidrica|rede de agua|efluentes|saneamento basico|"
        r"companhia de agua|companhia de saneamento|water and wastewater",
        re.I,
    ),
    "Distribuição de energia elétrica": re.compile(
        r"energisa|neoenergia|equatorial|enel|cpfl|cemig|copel|edp|celesc|light|elektro|"
        r"coelba|cosern|celpe|rge sul|ceee|distribuidora[s]? de energia|"
        r"distribuicao de energia eletrica|distribuicao eletrica",
        re.I,
    ),
    "Transmissão de energia": re.compile(
        r"taesa|isa cteep|cteep|sterlite|transmissora[s]?|transmissao de energia|"
        r"linhas? de transmissao|transmissao eletrica|eletrosul|eletronorte|furnas|"
        r"eletrobras transmissao|grid solutions",
        re.I,
    ),
    "CLP / instrumentação": re.compile(
        r"\bclp\b|\bplc\b|controlador(?:es)? de processo|instrumentacao|instrumentacao industrial|"
        r"transmissor(?:es)?|controle distribuido|\bsdcd\b|\bscd\b|\brtu\b|\butr\b|\bihm\b|"
        r"sensores? industriais?|medicao industrial",
        re.I,
    ),
    "Instalações de usinas fotovoltaicas": re.compile(
        r"instalacao(?:es)? .*fotovolta|usina[s]? fotovolta|epc .*solar|engenharia .*fotovolta|"
        r"implantacao .*fotovolta|construcao .*usina .*solar|parque[s]? solar|usina[s]? solar",
        re.I,
    ),
}

OPERATOR_NAMES = re.compile(
    r"sanepar|caern|agespisa|caesb|saneago|casan|copasa|compesa|embasa|cagece|"
    r"cagepa|deso|casal|cosanpa|aguas do rio|cedae|corsan|copel|cemig|energisa|"
    r"neoenergia|equatorial|enel|cpfl|edp|celesc|light|elektro|coelba|cosern|"
    r"celpe|rge sul|ceee|aes brasil|taesa|isa cteep|cteep|sterlite|transmissora|"
    r"eletrosul|eletronorte|furnas|eletrobras",
    re.I,
)


def main() -> None:
    with SOURCE.open("r", encoding="utf-8-sig", newline="") as handle:
        reader = csv.DictReader(handle)
        source_fields = reader.fieldnames or []
        source_rows = list(reader)

    output_fields = source_fields + [
        "Categorias_Infraestrutura_Critica",
        "Termos_Encontrados_Infraestrutura",
        "Papel_Infraestrutura_Critica",
    ]
    selected: list[dict[str, str]] = []
    counts = {name: 0 for name in CATEGORIES}
    for row in source_rows:
        identity = norm(" ".join(row.get(k, "") for k in ("Empresa", "Razao_Social")))
        technical = norm(" ".join(row.get(k, "") for k in (
            "Segmento_Especialidade", "Descricao_Atuacao_Atualizada", "Descricao_Consolidada",
            "Especialidades_Automacao_Industrial", "Justificativa_Automacao",
        )))
        text = identity + " " + technical
        matched: list[str] = []
        terms: list[str] = []
        for category, pattern in CATEGORIES.items():
            match = pattern.search(text)
            if match:
                matched.append(category)
                terms.append(match.group(0))

        if not matched:
            continue
        result = dict(row)
        result["Categorias_Infraestrutura_Critica"] = "; ".join(matched)
        result["Termos_Encontrados_Infraestrutura"] = "; ".join(dict.fromkeys(terms))
        result["Papel_Infraestrutura_Critica"] = (
            "Operadora/concessionária/ativo"
            if OPERATOR_NAMES.search(identity)
            else "Fornecedor/fabricante/engenharia ou vínculo a confirmar"
        )
        selected.append(result)
        for category in matched:
            counts[category] += 1

    with OUTPUT.open("w", encoding="utf-8-sig", newline="") as handle:
        writer = csv.DictWriter(handle, fieldnames=output_fields, extrasaction="ignore")
        writer.writeheader()
        writer.writerows(selected)

    overlaps = sum(";" in row["Categorias_Infraestrutura_Critica"] for row in selected)
    report = [
        "# Empresas de infraestrutura crítica remanescentes",
        "",
        f"- Base final analisada: {len(source_rows):,}".replace(",", "."),
        f"- Registros com pelo menos um dos cinco critérios: {len(selected):,}".replace(",", "."),
        f"- Registros em mais de uma categoria: {overlaps}",
        "",
        "## Contagem por categoria",
        "",
        "| Categoria | Registros |",
        "|---|---:|",
    ]
    for category, count in counts.items():
        report.append(f"| {category} | {count} |")
    report.extend([
        "",
        "A seleção é textual e preserva a empresa quando qualquer campo técnico ou cadastral contém evidência do critério. Uma mesma empresa pode aparecer em mais de uma categoria.",
    ])
    REPORT.parent.mkdir(parents=True, exist_ok=True)
    REPORT.write_text("\n".join(report) + "\n", encoding="utf-8")

    print(f"source={len(source_rows)}")
    print(f"selected={len(selected)}")
    print(f"overlaps={overlaps}")
    for category, count in counts.items():
        print(f"{category}={count}")


if __name__ == "__main__":
    main()
