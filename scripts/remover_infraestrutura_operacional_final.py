from __future__ import annotations

import csv
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
GENERAL_IN = ROOT / "base_escopo_embarcados_final_sem_333_nao_aderentes.csv"
GENERAL_OUT = ROOT / "base_escopo_final_sem_333_sem_infra_operacional.csv"
CRITICAL_IN = ROOT / "empresas_infraestrutura_critica_final.csv"
CRITICAL_OUT = ROOT / "clp_instrumentacao_remanescente.csv"
REMOVED_OUT = ROOT / "empresas_removidas_infra_operacional.csv"
REPORT_OUT = ROOT / "results" / "relatorio_remocao_infra_operacional_final.md"

FORBIDDEN = {
    "Saneamento de água",
    "Distribuição de energia elétrica",
    "Transmissão de energia",
    "Instalações de usinas fotovoltaicas",
}
CLP_CATEGORY = "CLP / instrumentação"


def read_csv(path: Path) -> tuple[list[str], list[dict[str, str]]]:
    with path.open("r", encoding="utf-8-sig", newline="") as handle:
        reader = csv.DictReader(handle)
        return reader.fieldnames or [], list(reader)


def write_csv(path: Path, fields: list[str], rows: list[dict[str, str]]) -> None:
    with path.open("w", encoding="utf-8-sig", newline="") as handle:
        writer = csv.DictWriter(handle, fieldnames=fields, extrasaction="ignore")
        writer.writeheader()
        writer.writerows(rows)


def categories(row: dict[str, str]) -> set[str]:
    return set(filter(None, (row.get("Categorias_Infraestrutura_Critica", "").split("; "))))


def main() -> None:
    critical_fields, critical_rows = read_csv(CRITICAL_IN)
    forbidden_rows = [row for row in critical_rows if categories(row) & FORBIDDEN]
    forbidden_ids = {row.get("ID_Unico", "") for row in forbidden_rows if row.get("ID_Unico", "")}
    clp_rows = [
        row for row in critical_rows
        if CLP_CATEGORY in categories(row) and not (categories(row) & FORBIDDEN)
    ]

    general_fields, general_rows = read_csv(GENERAL_IN)
    removed_general = [row for row in general_rows if row.get("ID_Unico", "") in forbidden_ids]
    kept_general = [row for row in general_rows if row.get("ID_Unico", "") not in forbidden_ids]

    write_csv(GENERAL_OUT, general_fields, kept_general)
    write_csv(CRITICAL_OUT, critical_fields, clp_rows)
    write_csv(REMOVED_OUT, critical_fields, forbidden_rows)

    report = [
        "# Remoção de saneamento, distribuição, transmissão e usinas fotovoltaicas",
        "",
        f"- IDs únicos marcados para remoção: {len(forbidden_ids)}",
        f"- Base geral antes: {len(general_rows):,}".replace(",", "."),
        f"- Base geral depois: {len(kept_general):,}".replace(",", "."),
        f"- Registros removidos da base geral: {len(removed_general)}",
        f"- Registros CLP/instrumentação remanescentes para análise: {len(clp_rows):,}".replace(",", "."),
        "",
        "Foram removidos todos os registros que continham pelo menos uma das quatro categorias solicitadas, mesmo quando também estavam marcados como CLP/instrumentação.",
    ]
    REPORT_OUT.parent.mkdir(parents=True, exist_ok=True)
    REPORT_OUT.write_text("\n".join(report) + "\n", encoding="utf-8")

    print(f"forbidden_ids={len(forbidden_ids)}")
    print(f"general_in={len(general_rows)}")
    print(f"general_out={len(kept_general)}")
    print(f"general_removed={len(removed_general)}")
    print(f"clp_remaining={len(clp_rows)}")


if __name__ == "__main__":
    main()
