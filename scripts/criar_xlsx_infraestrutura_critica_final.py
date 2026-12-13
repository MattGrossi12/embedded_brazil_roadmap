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
SOURCE = ROOT / "empresas_infraestrutura_critica_final.csv"
OUT_DIR = ROOT / "outputs" / "infraestrutura_critica_final_2026-12-13"
OUTPUT = OUT_DIR / "infraestrutura_critica_final.xlsx"


def clean(value: object) -> str:
    if value is None:
        return ""
    return re.sub(r"[\x00-\x08\x0B\x0C\x0E-\x1F]", "", str(value))


with SOURCE.open("r", encoding="utf-8-sig", newline="") as handle:
    rows = list(csv.DictReader(handle))

category_names = [
    "Saneamento de água",
    "Distribuição de energia elétrica",
    "Transmissão de energia",
    "CLP / instrumentação",
    "Instalações de usinas fotovoltaicas",
]
sheet_by_category = {
    "Saneamento de água": "Saneamento",
    "Distribuição de energia elétrica": "Distribuição elétrica",
    "Transmissão de energia": "Transmissão",
    "CLP / instrumentação": "CLP Instrumentação",
    "Instalações de usinas fotovoltaicas": "Usinas fotovoltaicas",
}
columns = [
    ("ID_Unico", "ID"),
    ("Empresa", "Empresa"),
    ("Razao_Social", "Razão social"),
    ("CNPJ", "CNPJ"),
    ("UF", "UF"),
    ("Cidade_Sede", "Cidade"),
    ("Categorias_Infraestrutura_Critica", "Categorias encontradas"),
    ("Papel_Infraestrutura_Critica", "Papel provável"),
    ("Termos_Encontrados_Infraestrutura", "Termos encontrados"),
    ("Categoria_Embarcados", "Categoria embarcados"),
    ("Escopo_Embarcados_FPGA", "Escopo embarcados"),
    ("Segmento_Especialidade", "Segmento / especialidade"),
    ("Descricao_Atuacao_Atualizada", "Descrição de atuação"),
    ("Site", "Site"),
    ("URL_Verificada_Presenca_Digital", "URL verificada"),
]

navy = "233B50"
blue = "336B87"
gray = "5C5855"
white = "FFFFFF"
light_blue = "DCE8EF"
light_yellow = "FFF2CC"
thin_blue = Side(style="thin", color="B8C7D1")
thin_gray = Side(style="thin", color="D9E1E8")

wb = Workbook()
summary = wb.active
summary.title = "Resumo"
detail = wb.create_sheet("Lista consolidada")
category_sheets = {category: wb.create_sheet(sheet_by_category[category]) for category in category_names}

for sheet in wb.worksheets:
    sheet.sheet_view.showGridLines = False

summary.sheet_properties.tabColor = navy
detail.sheet_properties.tabColor = blue
for sheet in category_sheets.values():
    sheet.sheet_properties.tabColor = "6B8E9F"

summary["B2"] = "Infraestrutura crítica remanescente no escopo final"
summary["B2"].font = Font(name="Helvetica Neue", size=14, bold=True, color=navy)
summary["B3"] = "Saneamento, energia, transmissão, CLP/instrumentação e usinas fotovoltaicas"
summary["B3"].font = Font(name="Helvetica Neue", size=10, italic=True, color=gray)
for col in range(2, 8):
    summary.cell(2, col).border = Border(bottom=thin_blue)

summary["B5"] = "Categoria"
summary["C5"] = "Registros"
summary["D5"] = "Observação"
for cell in summary["B5:D5"][0]:
    cell.fill = PatternFill("solid", fgColor=navy)
    cell.font = Font(name="Helvetica Neue", size=10, bold=True, color=white)
    cell.alignment = Alignment(horizontal="center", vertical="center")

counts: dict[str, int] = {}
for category in category_names:
    counts[category] = sum(category in row.get("Categorias_Infraestrutura_Critica", "").split("; ") for row in rows)
overlaps = sum(";" in row.get("Categorias_Infraestrutura_Critica", "") for row in rows)
summary_rows = [
    ("Saneamento de água", counts["Saneamento de água"], "Operadoras e fornecedores com evidência textual de água, esgoto ou saneamento"),
    ("Distribuição de energia elétrica", counts["Distribuição de energia elétrica"], "Distribuidoras, grupos elétricos e registros técnicos associados"),
    ("Transmissão de energia", counts["Transmissão de energia"], "Transmissoras, ativos e fornecedores de transmissão"),
    ("CLP / instrumentação", counts["CLP / instrumentação"], "CLP, PLC, RTU, instrumentação, sensores e controle de processo"),
    ("Instalações de usinas fotovoltaicas", counts["Instalações de usinas fotovoltaicas"], "Usinas, EPC, engenharia ou implantação fotovoltaica/solar"),
]
for idx, values in enumerate(summary_rows, start=6):
    for col_idx, value in enumerate(values, start=2):
        cell = summary.cell(idx, col_idx, value)
        cell.font = Font(name="Helvetica Neue", size=10, color=navy if col_idx == 2 else "000000")
        cell.alignment = Alignment(vertical="top", wrap_text=col_idx == 4)
        cell.border = Border(bottom=thin_gray)
    summary.cell(idx, 3).number_format = "#,##0"

summary["B12"] = "Total de registros selecionados"
summary["C12"] = len(rows)
summary["B13"] = "Registros em mais de uma categoria"
summary["C13"] = overlaps
summary["B12"].font = Font(name="Helvetica Neue", size=10, bold=True, color=navy)
summary["C12"].font = Font(name="Helvetica Neue", size=10, bold=True, color=navy)
summary["B13"].font = Font(name="Helvetica Neue", size=10, color=gray)
summary["C13"].font = Font(name="Helvetica Neue", size=10, color=gray)
summary["C12"].number_format = "#,##0"
summary["C13"].number_format = "#,##0"
summary["B15"] = "Nota"
summary["B15"].font = Font(name="Helvetica Neue", size=10, bold=True, color=navy)
summary["B16"] = "O filtro é textual. A coluna Papel provável diferencia operadora/concessionária/ativo de fornecedor/fabricante/engenharia ou vínculo a confirmar."
summary["B16"].font = Font(name="Helvetica Neue", size=10, italic=True, color=gray)
summary["B16"].alignment = Alignment(wrap_text=True, vertical="top")

chart = BarChart()
chart.type = "bar"
chart.style = 10
chart.title = "Registros por categoria"
chart.y_axis.title = "Categoria"
chart.x_axis.title = "Registros"
chart.add_data(Reference(summary, min_col=3, min_row=5, max_row=10), titles_from_data=True)
chart.set_categories(Reference(summary, min_col=2, min_row=6, max_row=10))
chart.height = 8
chart.width = 13
summary.add_chart(chart, "F5")
summary.column_dimensions["A"].width = 2
summary.column_dimensions["B"].width = 34
summary.column_dimensions["C"].width = 14
summary.column_dimensions["D"].width = 68
summary.column_dimensions["E"].width = 3
summary.column_dimensions["F"].width = 18
summary.column_dimensions["G"].width = 18
summary.freeze_panes = "B5"


def detail_rows(category: str | None = None) -> list[dict[str, str]]:
    if category is None:
        return rows
    return [row for row in rows if category in row.get("Categorias_Infraestrutura_Critica", "").split("; ")]


def write_sheet(sheet, title: str, sheet_rows: list[dict[str, str]], table_name: str) -> None:
    sheet["B2"] = title
    sheet["B2"].font = Font(name="Helvetica Neue", size=14, bold=True, color=navy)
    sheet["B3"] = f"{len(sheet_rows):,} registros".replace(",", ".")
    sheet["B3"].font = Font(name="Helvetica Neue", size=10, italic=True, color=gray)
    for col in range(2, 17):
        sheet.cell(2, col).border = Border(bottom=thin_blue)

    header_row = 5
    for col_idx, (_, label) in enumerate(columns, start=2):
        cell = sheet.cell(header_row, col_idx, label)
        cell.fill = PatternFill("solid", fgColor=navy)
        cell.font = Font(name="Helvetica Neue", size=10, bold=True, color=white)
        cell.alignment = Alignment(horizontal="center", vertical="center", wrap_text=True)

    for row_idx, row in enumerate(sheet_rows, start=header_row + 1):
        for col_idx, (key, _) in enumerate(columns, start=2):
            cell = sheet.cell(row_idx, col_idx, clean(row.get(key, "")))
            cell.font = Font(name="Helvetica Neue", size=10, color="000000")
            cell.alignment = Alignment(vertical="top", wrap_text=key in {"Segmento_Especialidade", "Descricao_Atuacao_Atualizada", "Site", "URL_Verificada_Presenca_Digital"})
        if row_idx % 2 == 0:
            for col_idx in range(2, 17):
                sheet.cell(row_idx, col_idx).fill = PatternFill("solid", fgColor=light_blue)

    last_row = header_row + len(sheet_rows)
    last_col = 1 + len(columns)
    ref = f"B{header_row}:{get_column_letter(last_col)}{last_row}"
    table = Table(displayName=table_name, ref=ref)
    table.tableStyleInfo = TableStyleInfo(name="TableStyleMedium2", showFirstColumn=False, showLastColumn=False, showRowStripes=True, showColumnStripes=False)
    sheet.add_table(table)
    sheet.freeze_panes = "B6"
    widths = [16, 34, 34, 20, 7, 18, 42, 42, 30, 24, 18, 56, 64, 42, 52]
    for idx, width in enumerate(widths, start=2):
        sheet.column_dimensions[get_column_letter(idx)].width = width
    sheet.column_dimensions["A"].width = 2
    sheet.row_dimensions[5].height = 34


write_sheet(detail, "Lista consolidada", rows, "InfraCriticaConsolidada")
for category, sheet in category_sheets.items():
    safe_name = re.sub(r"[^A-Za-z0-9]", "", sheet.title)[:20] or "Categoria"
    write_sheet(sheet, sheet.title, detail_rows(category), f"Tabela{safe_name}")

OUT_DIR.mkdir(parents=True, exist_ok=True)
wb.save(OUTPUT)

check = load_workbook(OUTPUT, read_only=True, data_only=False)
assert len(check.sheetnames) == 7
assert check["Lista consolidada"].max_row == len(rows) + 5
for category, sheet in category_sheets.items():
    assert check[sheet.title].max_row == len(detail_rows(category)) + 5
check.close()

print({"output": str(OUTPUT), "selected": len(rows), "counts": counts, "overlaps": overlaps})
