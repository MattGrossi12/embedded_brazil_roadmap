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
SOURCE = ROOT / "clp_instrumentacao_classificado.csv"
OUT_DIR = ROOT / "outputs" / "clp_instrumentacao_classificacao_2026-12-13"
OUTPUT = OUT_DIR / "clp_instrumentacao_classificacao.xlsx"


def clean(value: object) -> str:
    if value is None:
        return ""
    return re.sub(r"[\x00-\x08\x0B\x0C\x0E-\x1F]", "", str(value))


with SOURCE.open("r", encoding="utf-8-sig", newline="") as handle:
    rows = list(csv.DictReader(handle))

classifications = [
    "Meramente usuária de CLP/instrumentação",
    "Desenvolve sensores/sistemas embarcados",
    "Fornecedor/integrador; desenvolvimento embarcado não comprovado",
    "Possível desenvolvedora; evidência insuficiente",
    "Inconclusivo",
]
sheet_names = {
    classifications[0]: "Usuárias",
    classifications[1]: "Desenvolvedoras",
    classifications[2]: "Fornecedoras_integradoras",
    classifications[3]: "Possíveis desenvolvedoras",
    classifications[4]: "Inconclusivo",
}
columns = [
    ("ID_Unico", "ID"),
    ("Empresa", "Empresa"),
    ("Razao_Social", "Razão social"),
    ("CNPJ", "CNPJ"),
    ("UF", "UF"),
    ("Cidade_Sede", "Cidade"),
    ("Categoria_Embarcados", "Categoria embarcados"),
    ("Escopo_Embarcados_FPGA", "Escopo embarcados"),
    ("Classificacao_CLP_Instrumentacao", "Classificação CLP/instrumentação"),
    ("Motivo_Classificacao_CLP_Instrumentacao", "Motivo"),
    ("Evidencia_Classificacao_CLP_Instrumentacao", "Evidência resumida"),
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
light_red = "FCE4D6"
light_green = "E2F0D9"
light_yellow = "FFF2CC"
thin_blue = Side(style="thin", color="B8C7D1")
thin_gray = Side(style="thin", color="D9E1E8")

wb = Workbook()
summary = wb.active
summary.title = "Resumo"
all_sheet = wb.create_sheet("Lista consolidada")
sheets = {label: wb.create_sheet(sheet_names[label]) for label in classifications}
for sheet in wb.worksheets:
    sheet.sheet_view.showGridLines = False

summary.sheet_properties.tabColor = navy
all_sheet.sheet_properties.tabColor = blue
for label, sheet in sheets.items():
    sheet.sheet_properties.tabColor = "6B8E9F"

summary["B2"] = "Classificação de CLP e instrumentação remanescentes"
summary["B2"].font = Font(name="Helvetica Neue", size=14, bold=True, color=navy)
summary["B3"] = "Usuárias operacionais versus desenvolvedoras de sensores e sistemas embarcados"
summary["B3"].font = Font(name="Helvetica Neue", size=10, italic=True, color=gray)
for col in range(2, 8):
    summary.cell(2, col).border = Border(bottom=thin_blue)

summary["B5"] = "Classificação"
summary["C5"] = "Registros"
summary["D5"] = "Interpretação"
for cell in summary["B5:D5"][0]:
    cell.fill = PatternFill("solid", fgColor=navy)
    cell.font = Font(name="Helvetica Neue", size=10, bold=True, color=white)
    cell.alignment = Alignment(horizontal="center", vertical="center")

interpretations = {
    classifications[0]: "Uso operacional de CLP/instrumentação, sem evidência de produto próprio.",
    classifications[1]: "Evidência de sensores, hardware, firmware, produto eletrônico ou sistemas embarcados.",
    classifications[2]: "Fornece ou integra automação/instrumentação, mas não há prova de desenvolvimento embarcado próprio.",
    classifications[3]: "Há sinais técnicos, porém a base não permite confirmar autoria ou desenvolvimento.",
    classifications[4]: "Evidência insuficiente para classificar com segurança.",
}
counts = {label: sum(row.get("Classificacao_CLP_Instrumentacao") == label for row in rows) for label in classifications}
fills = {
    classifications[0]: light_red,
    classifications[1]: light_green,
    classifications[2]: light_blue,
    classifications[3]: light_yellow,
    classifications[4]: "F2F2F2",
}
for idx, label in enumerate(classifications, start=6):
    summary.cell(idx, 2, label)
    summary.cell(idx, 3, counts[label])
    summary.cell(idx, 4, interpretations[label])
    for col in range(2, 5):
        cell = summary.cell(idx, col)
        cell.fill = PatternFill("solid", fgColor=fills[label])
        cell.border = Border(bottom=thin_gray)
        cell.alignment = Alignment(vertical="top", wrap_text=col == 4)
        cell.font = Font(name="Helvetica Neue", size=10, bold=(label == classifications[0] or label == classifications[1]) if col == 2 else False, color=navy if col == 2 else "000000")
    summary.cell(idx, 3).number_format = "#,##0"

summary["B13"] = "Total analisado"
summary["C13"] = len(rows)
summary["B13"].font = Font(name="Helvetica Neue", size=10, bold=True, color=navy)
summary["C13"].font = Font(name="Helvetica Neue", size=10, bold=True, color=navy)
summary["C13"].number_format = "#,##0"
summary["B15"] = "Critério"
summary["B15"].font = Font(name="Helvetica Neue", size=10, bold=True, color=navy)
summary["B16"] = "Usuárias: só foram classificadas como usuárias as entidades com indicação operacional explícita e sem evidência de desenvolvimento próprio. Fornecedoras e integradoras ficaram separadas para não confundir venda/integração de CLP com desenvolvimento de sensores embarcados."
summary["B16"].font = Font(name="Helvetica Neue", size=10, italic=True, color=gray)
summary["B16"].alignment = Alignment(wrap_text=True, vertical="top")

chart = BarChart()
chart.type = "bar"
chart.style = 10
chart.title = "Registros por classificação"
chart.y_axis.title = "Classificação"
chart.x_axis.title = "Registros"
chart.add_data(Reference(summary, min_col=3, min_row=5, max_row=10), titles_from_data=True)
chart.set_categories(Reference(summary, min_col=2, min_row=6, max_row=10))
chart.height = 8
chart.width = 13
summary.add_chart(chart, "F5")
summary.column_dimensions["A"].width = 2
summary.column_dimensions["B"].width = 46
summary.column_dimensions["C"].width = 14
summary.column_dimensions["D"].width = 66
summary.column_dimensions["E"].width = 3
summary.column_dimensions["F"].width = 18
summary.column_dimensions["G"].width = 18
summary.freeze_panes = "B5"


def write_detail(sheet, title: str, detail_rows: list[dict[str, str]], table_name: str) -> None:
    sheet["B2"] = title
    sheet["B2"].font = Font(name="Helvetica Neue", size=14, bold=True, color=navy)
    sheet["B3"] = f"{len(detail_rows):,} registros".replace(",", ".")
    sheet["B3"].font = Font(name="Helvetica Neue", size=10, italic=True, color=gray)
    for col in range(2, 17):
        sheet.cell(2, col).border = Border(bottom=thin_blue)
    for col_idx, (_, label) in enumerate(columns, start=2):
        cell = sheet.cell(5, col_idx, label)
        cell.fill = PatternFill("solid", fgColor=navy)
        cell.font = Font(name="Helvetica Neue", size=10, bold=True, color=white)
        cell.alignment = Alignment(horizontal="center", vertical="center", wrap_text=True)
    for row_idx, row in enumerate(detail_rows, start=6):
        for col_idx, (key, _) in enumerate(columns, start=2):
            cell = sheet.cell(row_idx, col_idx, clean(row.get(key, "")))
            cell.font = Font(name="Helvetica Neue", size=10, color="000000")
            cell.alignment = Alignment(vertical="top", wrap_text=key in {"Motivo_Classificacao_CLP_Instrumentacao", "Evidencia_Classificacao_CLP_Instrumentacao", "Segmento_Especialidade", "Descricao_Atuacao_Atualizada", "Site", "URL_Verificada_Presenca_Digital"})
        if row_idx % 2 == 0:
            for col_idx in range(2, 17):
                sheet.cell(row_idx, col_idx).fill = PatternFill("solid", fgColor=light_blue)
    last_row = 5 + len(detail_rows)
    last_col = 1 + len(columns)
    ref = f"B5:{get_column_letter(last_col)}{last_row}"
    table = Table(displayName=table_name, ref=ref)
    table.tableStyleInfo = TableStyleInfo(name="TableStyleMedium2", showFirstColumn=False, showLastColumn=False, showRowStripes=True, showColumnStripes=False)
    sheet.add_table(table)
    sheet.freeze_panes = "B6"
    widths = [16, 34, 34, 20, 7, 18, 24, 18, 44, 62, 58, 56, 64, 42, 52]
    for idx, width in enumerate(widths, start=2):
        sheet.column_dimensions[get_column_letter(idx)].width = width
    sheet.column_dimensions["A"].width = 2
    sheet.row_dimensions[5].height = 34


write_detail(all_sheet, "Lista consolidada", rows, "CLPInstrumentacaoConsolidada")
for label, sheet in sheets.items():
    safe = re.sub(r"[^A-Za-z0-9]", "", sheet.title)[:20] or "Tabela"
    write_detail(sheet, sheet.title, [row for row in rows if row.get("Classificacao_CLP_Instrumentacao") == label], f"CLP{safe}")

OUT_DIR.mkdir(parents=True, exist_ok=True)
wb.save(OUTPUT)
check = load_workbook(OUTPUT, read_only=True, data_only=False)
assert len(check.sheetnames) == 7
assert check["Lista consolidada"].max_row == len(rows) + 5
check.close()
print({"output": str(OUTPUT), "rows": len(rows), "counts": counts})
