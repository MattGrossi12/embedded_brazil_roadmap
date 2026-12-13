import csv
import re
import unicodedata
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
GENERAL_SOURCE = ROOT / "base_embarcados_brasil_fundida_cnpj_r83_escopo_embarcados_fpga_final.csv"
TABLE_SOURCE = ROOT / "empresas_infraestrutura_saneamento_energia_industria.csv"
GENERAL_OUTPUT = ROOT / "base_embarcados_brasil_fundida_cnpj_r83_escopo_embarcados_fpga_final_sem_universidades_institutos_federais.csv"
TABLE_OUTPUT = ROOT / "empresas_infraestrutura_saneamento_energia_industria_sem_universidades_institutos_federais.csv"
REMOVED_OUTPUT = ROOT / "empresas_removidas_universidades_institutos_federais.csv"
REPORT_OUTPUT = ROOT / "results" / "relatorio_remocao_universidades_institutos_federais.md"

NAME_FIELDS = ["Empresa", "Razao_Social"]


def normalize(value):
    text = str(value or "").upper()
    return "".join(ch for ch in unicodedata.normalize("NFD", text) if unicodedata.category(ch) != "Mn")


patterns = [
    ("Universidade ou nome universitário", re.compile(r"\bUNIVERSIDADE\b|\bUNIVERSIT")),
    ("Instituto Federal", re.compile(r"\bINSTITUTO FEDERAL\b|\bCENTRO FEDERAL DE EDUCACAO TECNOLOGICA\b")),
    ("Sigla de universidade/federal", re.compile(r"\b(?:UF[A-Z]{2,4}|IF[A-Z]{2,4}|UNIF[A-Z]*|UNESP|UNICAMP|USP|ITA|IME|CEFET[A-Z-]*|PUC[A-Z]*|FURG|UCS|UPF|UEPA|UNIVALI|UDESC|UEM|UEL|UNIOESTE|UNIRV|UEMS|UFGD|UPE|UFRPE|UNIMONTES|MACKENZIE)\b")),
]


def removal_reason(row):
    hits = []
    for field in NAME_FIELDS:
        value = normalize(row.get(field, ""))
        if not value:
            continue
        for label, pattern in patterns:
            if pattern.search(value):
                hits.append(f"{label} em {field}")
    return sorted(set(hits))


def read_csv(path):
    with path.open("r", encoding="utf-8-sig", newline="") as handle:
        return list(csv.DictReader(handle))


def write_csv(path, rows, fieldnames):
    with path.open("w", encoding="utf-8-sig", newline="") as handle:
        writer = csv.DictWriter(handle, fieldnames=fieldnames, extrasaction="ignore")
        writer.writeheader()
        writer.writerows(rows)


general_rows = read_csv(GENERAL_SOURCE)
removed = []
kept_general = []
for row in general_rows:
    reasons = removal_reason(row)
    if reasons:
        item = dict(row)
        item["Motivo_Remocao"] = "; ".join(reasons)
        item["Campos_Identificacao"] = "; ".join(field for field in NAME_FIELDS if any(field in reason for reason in reasons))
        removed.append(item)
    else:
        kept_general.append(row)

write_csv(GENERAL_OUTPUT, kept_general, list(general_rows[0].keys()))
write_csv(REMOVED_OUTPUT, removed, list(general_rows[0].keys()) + ["Motivo_Remocao", "Campos_Identificacao"])

table_rows = read_csv(TABLE_SOURCE)
removed_ids = {row.get("ID_Unico") for row in removed}
kept_table = [row for row in table_rows if row.get("ID_Unico") not in removed_ids]
write_csv(TABLE_OUTPUT, kept_table, list(table_rows[0].keys()))

REPORT_OUTPUT.parent.mkdir(parents=True, exist_ok=True)
report = [
    "# Remoção de universidades e institutos federais",
    "",
    f"- Registros no CSV geral antes: {len(general_rows)}",
    f"- Registros removidos do CSV geral: {len(removed)}",
    f"- Registros no CSV geral depois: {len(kept_general)}",
    f"- Registros na tabela de infraestrutura antes: {len(table_rows)}",
    f"- Registros removidos da tabela: {len(table_rows) - len(kept_table)}",
    f"- Registros na tabela depois: {len(kept_table)}",
    "",
    "A identificação usa Empresa e Razao_Social, procurando nomes explícitos de universidades, institutos federais, CEFETs e siglas institucionais reconhecíveis. Empresas privadas e centros de pesquisa sem identificação universitária explícita foram preservados.",
]
REPORT_OUTPUT.write_text("\n".join(report) + "\n", encoding="utf-8")

print({
    "general_before": len(general_rows),
    "removed": len(removed),
    "general_after": len(kept_general),
    "table_before": len(table_rows),
    "table_after": len(kept_table),
    "general_output": str(GENERAL_OUTPUT),
    "table_output": str(TABLE_OUTPUT),
    "removed_output": str(REMOVED_OUTPUT),
    "report_output": str(REPORT_OUTPUT),
})
