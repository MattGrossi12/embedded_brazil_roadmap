from __future__ import annotations

import csv
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
GENERAL_IN = ROOT / (
    "base_embarcados_brasil_fundida_cnpj_r83_escopo_embarcados_fpga_final_"
    "sem_universidades_institutos_federais_sem_empresas_solicitadas_"
    "sem_microeletronica_solicitadas_sem_escritorios.csv"
)
GENERAL_OUT = ROOT / "base_escopo_embarcados_final_sem_333_nao_aderentes.csv"
INFRA_IN = ROOT / (
    "empresas_infraestrutura_saneamento_energia_industria_"
    "sem_universidades_institutos_federais_sem_empresas_solicitadas_"
    "sem_microeletronica_solicitadas_sem_escritorios.csv"
)
INFRA_OUT = ROOT / "infraestrutura_sem_333_nao_aderentes.csv"
CANDIDATES = ROOT / "candidatos_nao_aderentes_empregos_embarcados_resumo.csv"
REMOVED_OUT = ROOT / "empresas_removidas_nao_aderentes_empregos_embarcados.csv"
REPORT_OUT = ROOT / "results" / "relatorio_remocao_nao_aderentes_empregos_embarcados.md"


def read_csv(path: Path) -> tuple[list[str], list[dict[str, str]]]:
    with path.open("r", encoding="utf-8-sig", newline="") as handle:
        reader = csv.DictReader(handle)
        return reader.fieldnames or [], list(reader)


def write_csv(path: Path, fieldnames: list[str], rows: list[dict[str, str]]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("w", encoding="utf-8-sig", newline="") as handle:
        writer = csv.DictWriter(handle, fieldnames=fieldnames, extrasaction="ignore")
        writer.writeheader()
        writer.writerows(rows)


def main() -> None:
    candidate_fields, candidate_rows = read_csv(CANDIDATES)
    candidate_ids = {row.get("ID_Unico", "") for row in candidate_rows if row.get("ID_Unico", "")}

    general_fields, general_rows = read_csv(GENERAL_IN)
    general_removed = [row for row in general_rows if row.get("ID_Unico", "") in candidate_ids]
    general_kept = [row for row in general_rows if row.get("ID_Unico", "") not in candidate_ids]

    infra_fields, infra_rows = read_csv(INFRA_IN)
    infra_removed = [row for row in infra_rows if row.get("ID_Unico", "") in candidate_ids]
    infra_kept = [row for row in infra_rows if row.get("ID_Unico", "") not in candidate_ids]

    write_csv(GENERAL_OUT, general_fields, general_kept)
    write_csv(INFRA_OUT, infra_fields, infra_kept)
    write_csv(REMOVED_OUT, candidate_fields, candidate_rows)

    report = [
        "# Remoção de empresas não aderentes a empregos em sistemas embarcados",
        "",
        f"- Registros marcados na planilha: {len(candidate_ids)}",
        f"- Base geral antes da remoção: {len(general_rows):,}".replace(",", "."),
        f"- Base geral após a remoção: {len(general_kept):,}".replace(",", "."),
        f"- Registros efetivamente removidos da base geral: {len(general_removed)}",
        f"- Registros removidos da tabela de infraestrutura: {len(infra_removed)}",
        f"- IDs marcados que não foram encontrados na base geral: {len(candidate_ids - {row.get('ID_Unico','') for row in general_removed})}",
        "",
        "Foram removidos os registros classificados como ‘Exclusão recomendada’ e ‘Revisar antes de excluir’ na planilha de triagem. Os registros retirados foram preservados em arquivo de auditoria.",
    ]
    REPORT_OUT.parent.mkdir(parents=True, exist_ok=True)
    REPORT_OUT.write_text("\n".join(report) + "\n", encoding="utf-8")

    print(f"candidate_ids={len(candidate_ids)}")
    print(f"general_in={len(general_rows)}")
    print(f"general_out={len(general_kept)}")
    print(f"general_removed={len(general_removed)}")
    print(f"infra_in={len(infra_rows)}")
    print(f"infra_out={len(infra_kept)}")
    print(f"infra_removed={len(infra_removed)}")
    print(f"missing_general={len(candidate_ids - {row.get('ID_Unico','') for row in general_removed})}")


if __name__ == "__main__":
    main()
