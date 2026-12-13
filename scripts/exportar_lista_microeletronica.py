import csv
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "base_embarcados_brasil_fundida_cnpj_r83_escopo_embarcados_fpga_final_sem_universidades_institutos_federais_sem_empresas_solicitadas.csv"
OUTPUT = ROOT / "empresas_microeletronica_58.csv"
MARKDOWN = ROOT / "results" / "lista_empresas_microeletronica_58.md"

with SOURCE.open("r", encoding="utf-8-sig", newline="") as handle:
    rows = list(csv.DictReader(handle))

selected = [row for row in rows if row.get("Marca_Microeletronica") == "Sim"]
fields = [
    "ID_Unico", "Empresa", "Razao_Social", "CNPJ", "UF", "Cidade_Sede",
    "Segmento_Especialidade", "Descricao_Atuacao_Atualizada", "Marca_Microeletronica",
    "Escopo_Embarcados_FPGA", "Evidencia_Presenca_Digital", "URL_Verificada_Presenca_Digital",
]

with OUTPUT.open("w", encoding="utf-8-sig", newline="") as handle:
    writer = csv.DictWriter(handle, fieldnames=fields, extrasaction="ignore")
    writer.writeheader()
    writer.writerows(selected)

lines = [
    "# Empresas marcadas como microeletrônica",
    "",
    f"Total: {len(selected)} registros",
    f"Nomes distintos: {len({row.get('Empresa') for row in selected if row.get('Empresa')})}",
    f"CNPJs distintos: {len({row.get('CNPJ') for row in selected if row.get('CNPJ')})}",
    "",
]
for idx, row in enumerate(selected, start=1):
    lines.append(f"{idx}. {row.get('Empresa', '')} | CNPJ: {row.get('CNPJ', '')} | {row.get('UF', '')} | {row.get('Cidade_Sede', '')}")
MARKDOWN.parent.mkdir(parents=True, exist_ok=True)
MARKDOWN.write_text("\n".join(lines) + "\n", encoding="utf-8")

print({"rows": len(selected), "distinct_names": len({row.get('Empresa') for row in selected if row.get('Empresa')}), "distinct_cnpjs": len({row.get('CNPJ') for row in selected if row.get('CNPJ')}), "csv": str(OUTPUT), "markdown": str(MARKDOWN)})
