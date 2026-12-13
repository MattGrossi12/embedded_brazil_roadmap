import csv
import re
import sys
from pathlib import Path

from openpyxl import Workbook, load_workbook
from openpyxl.chart import BarChart, Reference
from openpyxl.styles import Alignment, Border, Font, PatternFill, Side
from openpyxl.worksheet.table import Table, TableStyleInfo

ROOT = Path(__file__).resolve().parents[1]
SOURCE = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else ROOT / "empresas_infraestrutura_saneamento_energia_industria.csv"
OUT_DIR = ROOT / "outputs" / "tabela_infraestrutura_2026-12-13"
OUTPUT = OUT_DIR / (sys.argv[2] if len(sys.argv) > 2 else "tabela_infraestrutura_saneamento_energia_industria.xlsx")


def clean_text(value):
    if value is None:
        return ""
    return re.sub(r"[\x00-\x08\x0B\x0C\x0E-\x1F]", "", str(value))

with SOURCE.open("r", encoding="utf-8-sig", newline="") as handle:
    rows = list(csv.DictReader(handle))

headers = list(rows[0].keys()) if rows else []
categories = {"Saneamento": 0, "Energia": 0, "Industria": 0}
for row in rows:
    for category in categories:
        if category in (row.get("Categoria_Infraestrutura") or "").split("; "):
            categories[category] += 1

overlap = sum(";" in (row.get("Categoria_Infraestrutura") or "") for row in rows)
unique_names = len({row.get("Empresa", "") for row in rows if row.get("Empresa", "")})

wb = Workbook()
summary = wb.active
summary.title = "Resumo"
detail = wb.create_sheet("Lista detalhada")

navy = "233B50"
blue = "336B87"
gray = "5C5855"
white = "FFFFFF"
thin_blue = Side(style="thin", color="B8C7D1")

for sheet in (summary, detail):
    sheet.sheet_view.showGridLines = False

summary.sheet_properties.tabColor = navy
summary["B2"] = "Empresas de infraestrutura"
summary["B2"].font = Font(name="Helvetica Neue", size=14, bold=True, color=navy)
summary["B2"].alignment = Alignment(vertical="center")
for col in range(2, 15):
    summary.cell(2, col).border = Border(bottom=thin_blue)
summary["B3"] = "Lista filtrada de Saneamento, Energia e Indústria"
summary["B3"].font = Font(name="Helvetica Neue", size=10, italic=True, color=gray)

summary["B5"] = "Categoria"
summary["C5"] = "Registros"
summary["D5"] = "Demonstração"
summary_rows = [
    ("Saneamento", categories["Saneamento"], "Termos de saneamento, água, esgoto e efluentes nos campos descritivos"),
    ("Energia", categories["Energia"], "Energia, geração, transmissão, distribuição, elétrica, usinas e fontes renováveis"),
    ("Indústria", categories["Industria"], "Indústria, industrial, fabricação, fabricante, manufatura e fábrica"),
]
for r_idx, values in enumerate(summary_rows, start=6):
    for c_idx, value in enumerate(values, start=2):
        summary.cell(r_idx, c_idx, value)

summary["B10"] = "Indicador"
summary["C10"] = "Valor"
summary["B11"] = "Total de registros na lista"
summary["C11"] = len(rows)
summary["B12"] = "Registros em mais de uma categoria"
summary["C12"] = overlap
summary["B13"] = "Nomes distintos"
summary["C13"] = unique_names
summary["B14"] = "Soma das categorias"
summary["C14"] = sum(categories.values())

for cell in summary["5:5"] + summary["10:10"]:
    cell.fill = PatternFill("solid", fgColor=navy)
    cell.font = Font(name="Helvetica Neue", size=10, bold=True, color=white)
    cell.alignment = Alignment(horizontal="center", vertical="center", wrap_text=True)
for row_idx in range(6, 9):
    for cell in summary[row_idx][1:4]:
        cell.font = Font(name="Helvetica Neue", size=10, color=navy)
        cell.alignment = Alignment(vertical="center", wrap_text=True)
for row_idx in range(11, 15):
    for cell in summary[row_idx][1:3]:
        cell.font = Font(name="Helvetica Neue", size=10, color=navy)
        cell.alignment = Alignment(vertical="center", wrap_text=True)
for cell_range in ("C6:C8", "C11:C14"):
    for row in summary[cell_range]:
        for cell in row:
            cell.number_format = "#,##0"
for cell_range in ("B5:D8", "B10:C14"):
    for row in summary[cell_range]:
        for cell in row:
            cell.border = Border(left=thin_blue, right=thin_blue, top=thin_blue, bottom=thin_blue)

summary["B16"] = "Observação: as categorias podem se sobrepor. A aba Lista detalhada contém a evidência textual e os campos que justificaram cada inclusão."
summary.merge_cells("B16:N16")
summary["B16"].font = Font(name="Helvetica Neue", size=10, italic=True, color=gray)
summary["B16"].alignment = Alignment(wrap_text=True, vertical="center")

summary.row_dimensions[2].height = 24
summary.row_dimensions[3].height = 18
summary.row_dimensions[5].height = 24
for r_idx in range(6, 9):
    summary.row_dimensions[r_idx].height = 40
summary.row_dimensions[10].height = 24
for r_idx in range(11, 15):
    summary.row_dimensions[r_idx].height = 22
summary.row_dimensions[16].height = 34
for col, width in {"A": 2, "B": 34, "C": 16, "D": 76, "E": 3}.items():
    summary.column_dimensions[col].width = width

chart = BarChart()
chart.type = "bar"
chart.style = 10
chart.title = "Registros por categoria"
chart.y_axis.title = "Categoria"
chart.x_axis.title = "Registros"
data = Reference(summary, min_col=3, min_row=5, max_row=8)
cats = Reference(summary, min_col=2, min_row=6, max_row=8)
chart.add_data(data, titles_from_data=True)
chart.set_categories(cats)
chart.height = 8
chart.width = 15
summary.add_chart(chart, "F5")

detail.sheet_properties.tabColor = blue
detail.freeze_panes = "A2"
detail.append(headers)
for row in rows:
    detail.append([clean_text(row.get(header, "")) for header in headers])

table_ref = f"A1:S{len(rows) + 1}"
table = Table(displayName="EmpresasInfraestruturaTable", ref=table_ref)
table.tableStyleInfo = TableStyleInfo(name="TableStyleMedium2", showFirstColumn=False, showLastColumn=False, showRowStripes=True, showColumnStripes=False)
detail.add_table(table)

header_fill = PatternFill("solid", fgColor=navy)
for cell in detail[1]:
    cell.fill = header_fill
    cell.font = Font(name="Helvetica Neue", size=10, bold=True, color=white)
    cell.alignment = Alignment(horizontal="center", vertical="center", wrap_text=True)
detail.row_dimensions[1].height = 36

widths = [18, 15, 32, 34, 22, 8, 18, 14, 28, 38, 52, 28, 38, 18, 62, 42, 42, 34, 74]
for idx, width in enumerate(widths, start=1):
    detail.column_dimensions[chr(64 + idx)].width = width

wrap_columns = {11, 15, 16, 17, 18, 19}
for row_idx in range(2, len(rows) + 2):
    detail.row_dimensions[row_idx].height = 30
    for col_idx, cell in enumerate(detail[row_idx], start=1):
        cell.font = Font(name="Helvetica Neue", size=10, color=navy)
        cell.alignment = Alignment(vertical="center", wrap_text=col_idx in wrap_columns)
        if col_idx in {12, 13, 16} and isinstance(cell.value, str) and cell.value.startswith("http"):
            cell.hyperlink = cell.value
            cell.style = "Hyperlink"

OUT_DIR.mkdir(parents=True, exist_ok=True)
wb.active = 0
wb.calculation.fullCalcOnLoad = True
wb.calculation.forceFullCalc = True
wb.calculation.calcMode = "auto"
wb.save(OUTPUT)

check = load_workbook(OUTPUT, read_only=False, data_only=False)
assert check.sheetnames == ["Resumo", "Lista detalhada"]
assert check["Lista detalhada"].max_row == len(rows) + 1
assert check["Lista detalhada"].max_column == len(headers)
assert check["Resumo"]["C11"].value == len(rows)
check.close()

print({
    "output": str(OUTPUT),
    "rows": len(rows),
    "columns": len(headers),
    "categories": categories,
    "overlap": overlap,
    "unique_names": unique_names,
})
