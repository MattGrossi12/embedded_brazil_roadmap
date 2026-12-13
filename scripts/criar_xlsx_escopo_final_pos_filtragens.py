from __future__ import annotations

import csv
import re
from collections import Counter
from pathlib import Path

from openpyxl import Workbook, load_workbook
from openpyxl.chart import BarChart, Reference
from openpyxl.styles import Alignment, Border, Font, PatternFill, Side
from openpyxl.worksheet.table import Table, TableStyleInfo
from openpyxl.utils import get_column_letter


ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "base_escopo_final_somente_desenvolvedoras_embarcados.csv"
OUT_DIR = ROOT / "outputs" / "escopo_final_pos_filtragens_2026-12-13"
OUTPUT = OUT_DIR / "escopo_final_pos_filtragens.xlsx"


def clean(value: object) -> str:
    if value is None:
        return ""
    return re.sub(r"[\x00-\x08\x0B\x0C\x0E-\x1F]", "", str(value))


with SOURCE.open("r", encoding="utf-8-sig", newline="") as handle:
    rows = list(csv.DictReader(handle))

columns = [
    ("ID_Unico", "ID"),
    ("Empresa", "Empresa"),
    ("Razao_Social", "Razão social"),
    ("CNPJ", "CNPJ"),
    ("UF", "UF"),
    ("Cidade_Sede", "Cidade"),
    ("Categoria_Embarcados", "Categoria embarcados"),
    ("Trabalha_com_FPGA", "Trabalha com FPGA"),
    ("Escopo_Embarcados_FPGA", "Escopo embarcados/FPGA"),
    ("Tipo_Correlacao_Embarcados_FPGA", "Tipo de correlação"),
    ("Segmento_Especialidade", "Segmento / especialidade"),
    ("Descricao_Atuacao_Atualizada", "Descrição de atuação"),
    ("Site", "Site"),
    ("URL_Verificada_Presenca_Digital", "URL verificada"),
    ("Status_Validacao_Digital_Rodada", "Status validação digital"),
    ("Evidencia_Embarcados_FPGA", "Evidência embarcados/FPGA"),
]

navy = "233B50"
blue = "336B87"
gray = "5C5855"
white = "FFFFFF"
light_blue = "DCE8EF"
light_green = "E2F0D9"
thin_blue = Side(style="thin", color="B8C7D1")
thin_gray = Side(style="thin", color="D9E1E8")

wb = Workbook()
summary = wb.active
summary.title = "Resumo"
detail = wb.create_sheet("Lista final")
for sheet in wb.worksheets:
    sheet.sheet_view.showGridLines = False

summary.sheet_properties.tabColor = navy
detail.sheet_properties.tabColor = blue
summary["B2"] = "Escopo final de empresas de sistemas embarcados"
summary["B2"].font = Font(name="Helvetica Neue", size=14, bold=True, color=navy)
summary["B3"] = "Base após as filtragens aplicadas no levantamento"
summary["B3"].font = Font(name="Helvetica Neue", size=10, italic=True, color=gray)
for col in range(2, 8):
    summary.cell(2, col).border = Border(bottom=thin_blue)

scope_counts = Counter(row.get("Escopo_Embarcados_FPGA", "") or "Sem classificação" for row in rows)
category_counts = Counter(row.get("Categoria_Embarcados", "") or "Sem categoria" for row in rows)

summary["B5"] = "Indicador"
summary["C5"] = "Valor"
for cell in summary["B5:C5"][0]:
    cell.fill = PatternFill("solid", fgColor=navy)
    cell.font = Font(name="Helvetica Neue", size=10, bold=True, color=white)
    cell.alignment = Alignment(horizontal="center", vertical="center")

metrics = [
    ("Total de empresas no escopo final", len(rows)),
    ("Escopo confirmado como Sim", scope_counts.get("Sim", 0)),
    ("Escopo inconclusivo remanescente", scope_counts.get("Inconclusivo", 0)),
    ("Com FPGA indicado", sum(row.get("Trabalha_com_FPGA", "").strip().lower() == "sim" for row in rows)),
    ("CNPJs preenchidos", sum(bool(row.get("CNPJ", "").strip()) for row in rows)),
]
for idx, (label, value) in enumerate(metrics, start=6):
    summary.cell(idx, 2, label)
    summary.cell(idx, 3, value)
    summary.cell(idx, 2).font = Font(name="Helvetica Neue", size=10, bold=idx == 6, color=navy)
    summary.cell(idx, 3).font = Font(name="Helvetica Neue", size=10, bold=idx == 6, color=navy)
    summary.cell(idx, 3).number_format = "#,##0"
    summary.cell(idx, 2).border = Border(bottom=thin_gray)
    summary.cell(idx, 3).border = Border(bottom=thin_gray)
    if idx == 6:
        summary.cell(idx, 2).fill = PatternFill("solid", fgColor=light_green)
        summary.cell(idx, 3).fill = PatternFill("solid", fgColor=light_green)

summary["B13"] = "Categoria embarcados"
summary["C13"] = "Registros"
for cell in summary["B13:C13"][0]:
    cell.fill = PatternFill("solid", fgColor=blue)
    cell.font = Font(name="Helvetica Neue", size=10, bold=True, color=white)
    cell.alignment = Alignment(horizontal="center", vertical="center")
for idx, (label, value) in enumerate(category_counts.most_common(), start=14):
    summary.cell(idx, 2, label)
    summary.cell(idx, 3, value)
    summary.cell(idx, 2).font = Font(name="Helvetica Neue", size=10, color=navy)
    summary.cell(idx, 3).font = Font(name="Helvetica Neue", size=10, color="000000")
    summary.cell(idx, 3).number_format = "#,##0"
    summary.cell(idx, 2).border = Border(bottom=thin_gray)
    summary.cell(idx, 3).border = Border(bottom=thin_gray)

summary["B22"] = "Nota"
summary["B22"].font = Font(name="Helvetica Neue", size=10, bold=True, color=navy)
summary["B23"] = "A aba Lista final contém somente os registros que permaneceram após todas as filtragens aplicadas no levantamento."
summary["B23"].font = Font(name="Helvetica Neue", size=10, italic=True, color=gray)
summary["B23"].alignment = Alignment(wrap_text=True, vertical="top")

chart = BarChart()
chart.type = "bar"
chart.style = 10
chart.title = "Empresas por categoria"
chart.y_axis.title = "Categoria"
chart.x_axis.title = "Registros"
chart.add_data(Reference(summary, min_col=3, min_row=13, max_row=min(22, 13 + len(category_counts))), titles_from_data=True)
chart.set_categories(Reference(summary, min_col=2, min_row=14, max_row=min(22, 13 + len(category_counts))))
chart.height = 8
chart.width = 13
summary.add_chart(chart, "F5")
summary.column_dimensions["A"].width = 2
summary.column_dimensions["B"].width = 42
summary.column_dimensions["C"].width = 14
summary.column_dimensions["D"].width = 3
summary.column_dimensions["E"].width = 3
summary.column_dimensions["F"].width = 18
summary.column_dimensions["G"].width = 18
summary.freeze_panes = "B5"


detail["B2"] = "Lista final"
detail["B2"].font = Font(name="Helvetica Neue", size=14, bold=True, color=navy)
detail["B3"] = f"{len(rows):,} empresas".replace(",", ".")
detail["B3"].font = Font(name="Helvetica Neue", size=10, italic=True, color=gray)
for col in range(2, 18):
    detail.cell(2, col).border = Border(bottom=thin_blue)

for col_idx, (_, label) in enumerate(columns, start=2):
    cell = detail.cell(5, col_idx, label)
    cell.fill = PatternFill("solid", fgColor=navy)
    cell.font = Font(name="Helvetica Neue", size=10, bold=True, color=white)
    cell.alignment = Alignment(horizontal="center", vertical="center", wrap_text=True)

for row_idx, row in enumerate(rows, start=6):
    for col_idx, (key, _) in enumerate(columns, start=2):
        cell = detail.cell(row_idx, col_idx, clean(row.get(key, "")))
        cell.font = Font(name="Helvetica Neue", size=10, color="000000")
        cell.alignment = Alignment(vertical="top", wrap_text=key in {"Segmento_Especialidade", "Descricao_Atuacao_Atualizada", "Evidencia_Embarcados_FPGA", "Site", "URL_Verificada_Presenca_Digital"})
    if row_idx % 2 == 0:
        for col_idx in range(2, 18):
            detail.cell(row_idx, col_idx).fill = PatternFill("solid", fgColor=light_blue)

last_row = 5 + len(rows)
last_col = 1 + len(columns)
ref = f"B5:{get_column_letter(last_col)}{last_row}"
table = Table(displayName="EscopoFinal", ref=ref)
table.tableStyleInfo = TableStyleInfo(name="TableStyleMedium2", showFirstColumn=False, showLastColumn=False, showRowStripes=True, showColumnStripes=False)
detail.add_table(table)
detail.freeze_panes = "B6"
widths = [16, 34, 34, 20, 7, 18, 24, 16, 20, 44, 64, 64, 42, 52, 24, 64]
for idx, width in enumerate(widths, start=2):
    detail.column_dimensions[get_column_letter(idx)].width = width
detail.column_dimensions["A"].width = 2
detail.row_dimensions[5].height = 34

OUT_DIR.mkdir(parents=True, exist_ok=True)
wb.save(OUTPUT)
check = load_workbook(OUTPUT, read_only=True, data_only=False)
assert check.sheetnames == ["Resumo", "Lista final"]
assert check["Lista final"].max_row == len(rows) + 5
check.close()
print({"output": str(OUTPUT), "rows": len(rows), "categories": category_counts.most_common()})
