from __future__ import annotations

import csv
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
GENERAL_IN = ROOT / "base_escopo_final_sem_333_sem_infra_operacional.csv"
CLASSIFIED_IN = ROOT / "clp_instrumentacao_classificado.csv"
GENERAL_OUT = ROOT / "base_escopo_final_somente_desenvolvedoras_embarcados.csv"
REMOVED_OUT = ROOT / "empresas_removidas_clp_nao_desenvolvedoras.csv"
REPORT_OUT = ROOT / "results" / "relatorio_remocao_clp_nao_desenvolvedoras.md"

REMOVE_CLASSES = {
    "Meramente usuária de CLP/instrumentação",
    "Fornecedor/integrador; desenvolvimento embarcado não comprovado",
    "Inconclusivo",
    "Possível desenvolvedora; evidência insuficiente",
}


def read_csv(path: Path) -> tuple[list[str], list[dict[str, str]]]:
    with path.open("r", encoding="utf-8-sig", newline="") as handle:
        reader = csv.DictReader(handle)
        return reader.fieldnames or [], list(reader)


def write_csv(path: Path, fields: list[str], rows: list[dict[str, str]]) -> None:
    with path.open("w", encoding="utf-8-sig", newline="") as handle:
        writer = csv.DictWriter(handle, fieldnames=fields, extrasaction="ignore")
        writer.writeheader()
        writer.writerows(rows)


def main() -> None:
    classified_fields, classified_rows = read_csv(CLASSIFIED_IN)
    removed_clp = [
        row for row in classified_rows
        if row.get("Classificacao_CLP_Instrumentacao", "") in REMOVE_CLASSES
    ]
    removed_ids = {row.get("ID_Unico", "") for row in removed_clp if row.get("ID_Unico", "")}

    general_fields, general_rows = read_csv(GENERAL_IN)
    removed_general = [row for row in general_rows if row.get("ID_Unico", "") in removed_ids]
    kept_general = [row for row in general_rows if row.get("ID_Unico", "") not in removed_ids]

    write_csv(GENERAL_OUT, general_fields, kept_general)
    write_csv(REMOVED_OUT, classified_fields, removed_clp)

    report = [
        "# Remoção de CLP/instrumentação sem desenvolvimento embarcado comprovado",
        "",
        f"- Registros classificados para remoção: {len(removed_clp)}",
        f"- Base geral antes: {len(general_rows):,}".replace(",", "."),
        f"- Base geral depois: {len(kept_general):,}".replace(",", "."),
        f"- Registros efetivamente removidos da base geral: {len(removed_general)}",
        f"- IDs classificados que não foram encontrados na base geral: {len(removed_ids - {row.get('ID_Unico','') for row in removed_general})}",
        "",
        "Foram removidas as classificações: meramente usuária, fornecedora/integradora sem desenvolvimento comprovado, inconclusiva e possível desenvolvedora com evidência insuficiente. Foram mantidos os registros classificados como desenvolvedores de sensores/sistemas embarcados.",
    ]
    REPORT_OUT.parent.mkdir(parents=True, exist_ok=True)
    REPORT_OUT.write_text("\n".join(report) + "\n", encoding="utf-8")

    print(f"classified_rows={len(classified_rows)}")
    print(f"removed_clp={len(removed_clp)}")
    print(f"general_in={len(general_rows)}")
    print(f"general_out={len(kept_general)}")
    print(f"general_removed={len(removed_general)}")
    print(f"missing_general={len(removed_ids - {row.get('ID_Unico','') for row in removed_general})}")


if __name__ == "__main__":
    main()
