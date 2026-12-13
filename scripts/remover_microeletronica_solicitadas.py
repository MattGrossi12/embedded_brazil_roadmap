import csv
import re
import unicodedata
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
GENERAL_SOURCE = ROOT / "base_embarcados_brasil_fundida_cnpj_r83_escopo_embarcados_fpga_final_sem_universidades_institutos_federais_sem_empresas_solicitadas.csv"
TABLE_SOURCE = ROOT / "empresas_infraestrutura_saneamento_energia_industria_sem_universidades_institutos_federais_sem_empresas_solicitadas.csv"
MICRO_SOURCE = ROOT / "empresas_microeletronica_58.csv"
GENERAL_OUTPUT = ROOT / "base_embarcados_brasil_fundida_cnpj_r83_escopo_embarcados_fpga_final_sem_universidades_institutos_federais_sem_empresas_solicitadas_sem_microeletronica_solicitadas.csv"
TABLE_OUTPUT = ROOT / "empresas_infraestrutura_saneamento_energia_industria_sem_universidades_institutos_federais_sem_empresas_solicitadas_sem_microeletronica_solicitadas.csv"
MICRO_OUTPUT = ROOT / "empresas_microeletronica_58_sem_empresas_solicitadas.csv"
REMOVED_OUTPUT = ROOT / "empresas_removidas_microeletronica_solicitadas.csv"
REPORT_OUTPUT = ROOT / "results" / "relatorio_remocao_microeletronica_solicitadas.md"


def normalize(value):
    text = str(value or "").upper()
    return "".join(ch for ch in unicodedata.normalize("NFD", text) if unicodedata.category(ch) != "Mn")


targets = [
    ("Tellescom", re.compile(r"\bTELLESCOM\b"), None),
    ("Impinj", re.compile(r"\bIMPINJ\b"), "43.872.764"),
    ("ITT / Unisinos", re.compile(r"\bITT\s*CHIP\b|\bUNISINOS\b"), "92.959.006"),
    ("Zilia / Smart Modular", re.compile(r"\bZILIA\b|\bSMART MODULAR\b"), "11.576.445"),
    ("Tera Semicondutores", re.compile(r"\bTERA\s+INDUSTRIA\s+DE\s+SEMICONDUTORES\b"), "21.315.035"),
    ("EnSilica", re.compile(r"\bENSILICA\b"), None),
]


def read_csv(path):
    with path.open("r", encoding="utf-8-sig", newline="") as handle:
        return list(csv.DictReader(handle))


def write_csv(path, rows, fieldnames):
    with path.open("w", encoding="utf-8-sig", newline="") as handle:
        writer = csv.DictWriter(handle, fieldnames=fieldnames, extrasaction="ignore")
        writer.writeheader()
        writer.writerows(rows)


def matched_targets(row):
    text = " ".join(normalize(row.get(field, "")) for field in ("Empresa", "Razao_Social"))
    cnpj = str(row.get("CNPJ", ""))
    result = []
    for label, pattern, cnpj_root in targets:
        if pattern.search(text) or (cnpj_root and cnpj_root in cnpj):
            result.append(label)
    return result


general_rows = read_csv(GENERAL_SOURCE)
removed = []
kept_general = []
for row in general_rows:
    labels = matched_targets(row)
    if labels:
        item = dict(row)
        item["Empresa_Alvo_Remocao"] = "; ".join(labels)
        removed.append(item)
    else:
        kept_general.append(row)

write_csv(GENERAL_OUTPUT, kept_general, list(general_rows[0].keys()))
write_csv(REMOVED_OUTPUT, removed, list(general_rows[0].keys()) + ["Empresa_Alvo_Remocao"])

removed_ids = {row.get("ID_Unico") for row in removed}
table_rows = read_csv(TABLE_SOURCE)
kept_table = [row for row in table_rows if row.get("ID_Unico") not in removed_ids]
write_csv(TABLE_OUTPUT, kept_table, list(table_rows[0].keys()))

micro_rows = read_csv(MICRO_SOURCE)
kept_micro = [row for row in micro_rows if row.get("ID_Unico") not in removed_ids]
write_csv(MICRO_OUTPUT, kept_micro, list(micro_rows[0].keys()))

counts = {label: sum(label in matched_targets(row) for row in general_rows) for label, _, _ in targets}
REPORT_OUTPUT.parent.mkdir(parents=True, exist_ok=True)
report = [
    "# Remoção de microeletrônica solicitada",
    "",
    f"- CSV geral antes: {len(general_rows)}",
    f"- CSV geral removido: {len(removed)}",
    f"- CSV geral depois: {len(kept_general)}",
    f"- Tabela de infraestrutura antes: {len(table_rows)}",
    f"- Tabela de infraestrutura removido: {len(table_rows) - len(kept_table)}",
    f"- Tabela de infraestrutura depois: {len(kept_table)}",
    f"- Lista de microeletrônica antes: {len(micro_rows)}",
    f"- Lista de microeletrônica depois: {len(kept_micro)}",
    "",
    "## Registros encontrados por alvo",
    "",
    *[f"- {label}: {count}" for label, count in counts.items()],
    "",
    "Tera foi interpretada como Tera Indústria de Semicondutores. Teracom, Terasaki e IOTERA foram preservadas.",
]
REPORT_OUTPUT.write_text("\n".join(report) + "\n", encoding="utf-8")

print({
    "general_before": len(general_rows),
    "removed": len(removed),
    "general_after": len(kept_general),
    "table_before": len(table_rows),
    "table_after": len(kept_table),
    "micro_before": len(micro_rows),
    "micro_after": len(kept_micro),
    "counts": counts,
    "general_output": str(GENERAL_OUTPUT),
    "table_output": str(TABLE_OUTPUT),
    "micro_output": str(MICRO_OUTPUT),
    "removed_output": str(REMOVED_OUTPUT),
    "report_output": str(REPORT_OUTPUT),
})
