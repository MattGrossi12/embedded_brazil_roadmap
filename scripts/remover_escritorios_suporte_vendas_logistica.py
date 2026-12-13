from __future__ import annotations

import csv
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
GENERAL_IN = ROOT / (
    "base_embarcados_brasil_fundida_cnpj_r83_escopo_embarcados_fpga_final_"
    "sem_universidades_institutos_federais_sem_empresas_solicitadas_"
    "sem_microeletronica_solicitadas.csv"
)
GENERAL_OUT = ROOT / (
    "base_embarcados_brasil_fundida_cnpj_r83_escopo_embarcados_fpga_final_"
    "sem_universidades_institutos_federais_sem_empresas_solicitadas_"
    "sem_microeletronica_solicitadas_sem_escritorios.csv"
)
INFRA_IN = ROOT / (
    "empresas_infraestrutura_saneamento_energia_industria_"
    "sem_universidades_institutos_federais_sem_empresas_solicitadas_"
    "sem_microeletronica_solicitadas.csv"
)
INFRA_OUT = ROOT / (
    "empresas_infraestrutura_saneamento_energia_industria_"
    "sem_universidades_institutos_federais_sem_empresas_solicitadas_"
    "sem_microeletronica_solicitadas_sem_escritorios.csv"
)
REMOVED_OUT = ROOT / "empresas_removidas_escritorios_suporte_vendas_logistica.csv"
REPORT_OUT = ROOT / "results" / "relatorio_remocao_escritorios_suporte_vendas_logistica.md"

REMOVED_IDS = {
    "BR-EMB-0394",
    "BR-EMB-0601",
    "BR-EMB-1579",
    "BR-EMB-3501",
    "BR-EMB-3512",
    "BR-EMB-3550",
    "BR-EMB-3602",
}


def read_csv(path: Path) -> tuple[list[str], list[dict[str, str]]]:
    with path.open("r", encoding="utf-8-sig", newline="") as fh:
        reader = csv.DictReader(fh)
        rows = list(reader)
        return reader.fieldnames or [], rows


def write_csv(path: Path, fieldnames: list[str], rows: list[dict[str, str]]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("w", encoding="utf-8-sig", newline="") as fh:
        writer = csv.DictWriter(fh, fieldnames=fieldnames, extrasaction="ignore")
        writer.writeheader()
        writer.writerows(rows)


def filter_file(path: Path) -> tuple[list[str], list[dict[str, str]], list[dict[str, str]]]:
    fieldnames, rows = read_csv(path)
    removed = [row for row in rows if row.get("ID_Unico", "") in REMOVED_IDS]
    kept = [row for row in rows if row.get("ID_Unico", "") not in REMOVED_IDS]
    return fieldnames, kept, removed


def main() -> None:
    general_fields, general_kept, general_removed = filter_file(GENERAL_IN)
    infra_fields, infra_kept, infra_removed = filter_file(INFRA_IN)

    write_csv(GENERAL_OUT, general_fields, general_kept)
    write_csv(INFRA_OUT, infra_fields, infra_kept)
    write_csv(REMOVED_OUT, general_fields, general_removed)

    report = [
        "# Remoção de escritórios, suporte, vendas e logística",
        "",
        f"- Base geral de entrada: {len(general_kept) + len(general_removed):,}".replace(",", "."),
        f"- Base geral após remoção: {len(general_kept):,}".replace(",", "."),
        f"- Registros removidos da base geral: {len(general_removed)}",
        f"- Registros removidos da tabela de infraestrutura: {len(infra_removed)}",
        "",
        "Foram removidos somente os IDs previamente classificados como unidades predominantemente comerciais, de suporte ou vendas. ABB não foi removida em bloco, pois possui unidades fabris, de engenharia e logística além de escritórios.",
        "",
        "## Registros removidos",
        "",
        "| ID | Empresa | Justificativa |\n|---|---|---|",
    ]
    for row in general_removed:
        reason = row.get("Divergencia_Presenca_Digital", "") or row.get("Descricao_Atuacao_Atualizada", "")
        report.append(f"| {row.get('ID_Unico','')} | {row.get('Empresa','')} | {reason.replace('|', '/')[:240]} |")
    REPORT_OUT.parent.mkdir(parents=True, exist_ok=True)
    REPORT_OUT.write_text("\n".join(report) + "\n", encoding="utf-8")

    print(f"general_in={len(general_kept) + len(general_removed)}")
    print(f"general_out={len(general_kept)}")
    print(f"general_removed={len(general_removed)}")
    print(f"infra_in={len(infra_kept) + len(infra_removed)}")
    print(f"infra_out={len(infra_kept)}")
    print(f"infra_removed={len(infra_removed)}")
    print(f"missing_ids={sorted(REMOVED_IDS - {r.get('ID_Unico','') for r in general_removed})}")


if __name__ == "__main__":
    main()
