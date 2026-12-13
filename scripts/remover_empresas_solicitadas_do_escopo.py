import csv
import re
import unicodedata
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
GENERAL_SOURCE = ROOT / "base_embarcados_brasil_fundida_cnpj_r83_escopo_embarcados_fpga_final_sem_universidades_institutos_federais.csv"
TABLE_SOURCE = ROOT / "empresas_infraestrutura_saneamento_energia_industria_sem_universidades_institutos_federais.csv"
SUFFIX = "_sem_universidades_institutos_federais_sem_empresas_solicitadas"
GENERAL_OUTPUT = ROOT / f"base_embarcados_brasil_fundida_cnpj_r83_escopo_embarcados_fpga_final{SUFFIX}.csv"
TABLE_OUTPUT = ROOT / f"empresas_infraestrutura_saneamento_energia_industria{SUFFIX}.csv"
REMOVED_OUTPUT = ROOT / "empresas_removidas_escopo_solicitadas.csv"
REPORT_OUTPUT = ROOT / "results" / "relatorio_remocao_empresas_solicitadas.md"


def normalize(value):
    text = str(value or "").upper()
    return "".join(ch for ch in unicodedata.normalize("NFD", text) if unicodedata.category(ch) != "Mn")


target_patterns = [
    ("HT Micron", re.compile(r"\bHT\s*MICRON\b")),
    ("Chipus", re.compile(r"\bCHIPUS\b")),
    ("CSN", re.compile(r"\bCSN\b|COMPANHIA SIDERURGICA NACIONAL")),
    ("Petrobras", re.compile(r"\bPETROBRAS\b|PETROLEO BRASILEIRO|\bTRANSPETRO\b")),
    ("Braskem", re.compile(r"\bBRASKEM\b")),
    ("Vale", re.compile(r"\bVALE\s*S\.?A\.?\b|\bVALE\s*/\s*VETORIAL\b|\bAUTOMACAO\s+VALE\s*/\s*V2COM\b|\bVALE\s+AUTOMACAO\b|INSTITUTO TECNOLOGICO VALE")),
    ("CEITEC", re.compile(r"\bCEITEC\b|CENTRO NACIONAL DE TECNOLOGIA ELETRONICA AVANCADA")),
    ("BRF", re.compile(r"\bBRF\b")),
    ("Klabin", re.compile(r"\bKLABIN\b")),
    ("Cocamar", re.compile(r"\bCOCAMAR\b")),
    ("Lowçucar / Lightsweet", re.compile(r"\bLOWCUCAR\b|\bLIGHTSWEET\b")),
]


def read_csv(path):
    with path.open("r", encoding="utf-8-sig", newline="") as handle:
        return list(csv.DictReader(handle))


def write_csv(path, rows, fieldnames):
    with path.open("w", encoding="utf-8-sig", newline="") as handle:
        writer = csv.DictWriter(handle, fieldnames=fieldnames, extrasaction="ignore")
        writer.writeheader()
        writer.writerows(rows)


def matches(row):
    text = " ".join(normalize(row.get(field, "")) for field in ("Empresa", "Razao_Social"))
    return [label for label, pattern in target_patterns if pattern.search(text)]


general_rows = read_csv(GENERAL_SOURCE)
removed = []
kept_general = []
for row in general_rows:
    labels = matches(row)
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

counts = {label: sum(label in matches(row) for row in general_rows) for label, _ in target_patterns}
REPORT_OUTPUT.parent.mkdir(parents=True, exist_ok=True)
report = [
    "# Remoção de empresas solicitadas do escopo",
    "",
    f"- CSV geral antes: {len(general_rows)}",
    f"- CSV geral removido: {len(removed)}",
    f"- CSV geral depois: {len(kept_general)}",
    f"- Tabela de infraestrutura antes: {len(table_rows)}",
    f"- Tabela de infraestrutura removido: {len(table_rows) - len(kept_table)}",
    f"- Tabela de infraestrutura depois: {len(kept_table)}",
    "",
    "## Registros encontrados por alvo",
    "",
    *[f"- {label}: {count}" for label, count in counts.items()],
    "",
    "A remoção foi aplicada sobre Empresa e Razao_Social. HT foi interpretado como HT Micron, preservando HTM e HTP. Vale foi interpretado como Vale S.A. e unidades explicitamente nomeadas como Vale, sem remover Valeo ou referências geográficas como Vale do Paraíba.",
]
REPORT_OUTPUT.write_text("\n".join(report) + "\n", encoding="utf-8")

print({
    "general_before": len(general_rows),
    "removed": len(removed),
    "general_after": len(kept_general),
    "table_before": len(table_rows),
    "table_after": len(kept_table),
    "counts": counts,
    "general_output": str(GENERAL_OUTPUT),
    "table_output": str(TABLE_OUTPUT),
    "removed_output": str(REMOVED_OUTPUT),
    "report_output": str(REPORT_OUTPUT),
})
