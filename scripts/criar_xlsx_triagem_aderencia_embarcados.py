from __future__ import annotations

import csv
import re
from pathlib import Path

from openpyxl import Workbook, load_workbook
from openpyxl.chart import BarChart, Reference
from openpyxl.styles import Alignment, Border, Font, PatternFill, Side
from openpyxl.worksheet.table import Table, TableStyleInfo
from openpyxl.utils import get_column_letter


ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "candidatos_nao_aderentes_empregos_embarcados_resumo.csv"
OUT_DIR = ROOT / "outputs" / "triagem_aderencia_embarcados_2026-12-13"
OUTPUT = OUT_DIR / "triagem_aderencia_empregos_embarcados.xlsx"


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
    ("Categoria_Embarcados", "Categoria"),
    ("Escopo_Embarcados_FPGA", "Escopo atual"),
    ("Decisao_Triagem_Aderencia", "Decisão da triagem"),
    ("Motivo_Triagem_Aderencia", "Motivo"),
    ("Evidencia_Triagem_Aderencia", "Evidência resumida"),
    ("Fonte_Triagem_Aderencia", "Fonte principal"),
]

wb = Workbook()
summary = wb.active
summary.title = "Resumo"
exclude_sheet = wb.create_sheet("Exclusão recomendada")
review_sheet = wb.create_sheet("Revisar antes de excluir")

navy = "233B50"
blue = "336B87"
light_blue = "DCE8EF"
light_amber = "FFF2CC"
light_red = "FCE4D6"
gray = "5C5855"
white = "FFFFFF"
thin_blue = Side(style="thin", color="B8C7D1")
thin_gray = Side(style="thin", color="D9E1E8")

for sheet in (summary, exclude_sheet, review_sheet):
    sheet.sheet_view.showGridLines = False

summary.sheet_properties.tabColor = navy
exclude_sheet.sheet_properties.tabColor = "C0504D"
review_sheet.sheet_properties.tabColor = "D6A84F"

summary["B2"] = "Triagem de aderência a empregos em sistemas embarcados"
summary["B2"].font = Font(name="Helvetica Neue", size=14, bold=True, color=navy)
summary["B3"] = "Empresas que podem sair ou precisam de revisão antes da exclusão"
summary["B3"].font = Font(name="Helvetica Neue", size=10, italic=True, color=gray)
for col in range(2, 8):
    summary.cell(2, col).border = Border(bottom=thin_blue)

summary["B5"] = "Decisão"
summary["C5"] = "Registros"
for cell in summary["B5:C5"][0]:
    cell.fill = PatternFill("solid", fgColor=navy)
    cell.font = Font(name="Helvetica Neue", size=10, bold=True, color=white)
    cell.alignment = Alignment(horizontal="center", vertical="center")

exclude_rows = [row for row in rows if row.get("Decisao_Triagem_Aderencia") == "Exclusão recomendada"]
review_rows = [row for row in rows if row.get("Decisao_Triagem_Aderencia") == "Revisar antes de excluir"]
summary_data = [
    ("Exclusão recomendada", len(exclude_rows)),
    ("Revisar antes de excluir", len(review_rows)),
    ("Total apontado", len(rows)),
]
for idx, (label, count) in enumerate(summary_data, start=6):
    summary.cell(idx, 2, label)
    summary.cell(idx, 3, count)
    summary.cell(idx, 2).font = Font(name="Helvetica Neue", size=10, bold=idx == 8, color=navy if idx != 6 else "9C0006")
    summary.cell(idx, 3).font = Font(name="Helvetica Neue", size=10, bold=idx == 8, color=navy)
    summary.cell(idx, 3).number_format = "#,##0"
    summary.cell(idx, 2).border = Border(bottom=thin_gray)
    summary.cell(idx, 3).border = Border(bottom=thin_gray)
    if idx == 6:
        summary.cell(idx, 2).fill = PatternFill("solid", fgColor=light_red)
        summary.cell(idx, 3).fill = PatternFill("solid", fgColor=light_red)
    elif idx == 7:
        summary.cell(idx, 2).fill = PatternFill("solid", fgColor=light_amber)
        summary.cell(idx, 3).fill = PatternFill("solid", fgColor=light_amber)

summary["B11"] = "Regra de leitura"
summary["B11"].font = Font(name="Helvetica Neue", size=10, bold=True, color=navy)
summary["B12"] = "Exclusão recomendada: operação/infraestrutura sem evidência de produto, firmware, hardware embarcado ou FPGA próprio."
summary["B13"] = "Revisar antes de excluir: há possível eletrônica, P&D, integração, automotivo, robótica, IoT ou unidade técnica."
summary["B12"].alignment = Alignment(wrap_text=True, vertical="top")
summary["B13"].alignment = Alignment(wrap_text=True, vertical="top")
summary["B12"].font = Font(name="Helvetica Neue", size=10, color=gray)
summary["B13"].font = Font(name="Helvetica Neue", size=10, color=gray)

chart = BarChart()
chart.type = "bar"
chart.style = 10
chart.title = "Registros por decisão"
chart.y_axis.title = "Decisão"
chart.x_axis.title = "Registros"
data = Reference(summary, min_col=3, min_row=5, max_row=7)
cats = Reference(summary, min_col=2, min_row=6, max_row=7)
chart.add_data(data, titles_from_data=True)
chart.set_categories(cats)
chart.height = 6.5
chart.width = 12
summary.add_chart(chart, "E5")
summary.column_dimensions["A"].width = 2
summary.column_dimensions["B"].width = 34
summary.column_dimensions["C"].width = 14
summary.column_dimensions["D"].width = 3
summary.column_dimensions["E"].width = 18
summary.column_dimensions["F"].width = 18
summary.column_dimensions["G"].width = 18
summary.freeze_panes = "B5"


def write_detail(sheet, title: str, detail_rows: list[dict[str, str]], fill: str, table_name: str) -> None:
    sheet["B2"] = title
    sheet["B2"].font = Font(name="Helvetica Neue", size=14, bold=True, color=navy)
    sheet["B3"] = f"{len(detail_rows):,} registros".replace(",", ".")
    sheet["B3"].font = Font(name="Helvetica Neue", size=10, italic=True, color=gray)
    for col in range(2, 14):
        sheet.cell(2, col).border = Border(bottom=thin_blue)

    header_row = 5
    for col_idx, (_, label) in enumerate(columns, start=2):
        cell = sheet.cell(header_row, col_idx, label)
        cell.fill = PatternFill("solid", fgColor=navy)
        cell.font = Font(name="Helvetica Neue", size=10, bold=True, color=white)
        cell.alignment = Alignment(horizontal="center", vertical="center", wrap_text=True)

    for row_idx, row in enumerate(detail_rows, start=header_row + 1):
        for col_idx, (key, _) in enumerate(columns, start=2):
            cell = sheet.cell(row_idx, col_idx, clean(row.get(key, "")))
            cell.font = Font(name="Helvetica Neue", size=10, color="000000")
            cell.alignment = Alignment(vertical="top", wrap_text=key in {"Motivo_Triagem_Aderencia", "Evidencia_Triagem_Aderencia", "Fonte_Triagem_Aderencia"})
        for col_idx in range(2, 14):
            sheet.cell(row_idx, col_idx).fill = PatternFill("solid", fgColor=fill if row_idx % 2 == 0 else "FFFFFF")

    last_row = header_row + len(detail_rows)
    last_col = 1 + len(columns)
    ref = f"B{header_row}:{get_column_letter(last_col)}{last_row}"
    tab = Table(displayName=table_name, ref=ref)
    tab.tableStyleInfo = TableStyleInfo(name="TableStyleMedium2", showFirstColumn=False, showLastColumn=False, showRowStripes=True, showColumnStripes=False)
    sheet.add_table(tab)
    sheet.freeze_panes = "B6"
    widths = [16, 34, 34, 20, 7, 18, 26, 18, 24, 62, 60, 52]
    for idx, width in enumerate(widths, start=2):
        sheet.column_dimensions[get_column_letter(idx)].width = width
    sheet.column_dimensions["A"].width = 2
    sheet.row_dimensions[5].height = 30
    sheet.auto_filter.ref = ref


write_detail(exclude_sheet, "Exclusão recomendada", exclude_rows, light_red, "ExclusaoRecomendada")
write_detail(review_sheet, "Revisar antes de excluir", review_rows, light_amber, "RevisarAntesExcluir")

OUT_DIR.mkdir(parents=True, exist_ok=True)
wb.save(OUTPUT)

check = load_workbook(OUTPUT, read_only=True, data_only=False)
assert check.sheetnames == ["Resumo", "Exclusão recomendada", "Revisar antes de excluir"]
assert check["Exclusão recomendada"].max_row == len(exclude_rows) + 5
assert check["Revisar antes de excluir"].max_row == len(review_rows) + 5
check.close()

print({"output": str(OUTPUT), "rows": len(rows), "exclude": len(exclude_rows), "review": len(review_rows)})
