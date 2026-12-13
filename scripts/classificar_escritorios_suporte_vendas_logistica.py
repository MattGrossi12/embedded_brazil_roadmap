import csv
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "base_embarcados_brasil_fundida_cnpj_r83_escopo_embarcados_fpga_final_sem_universidades_institutos_federais_sem_empresas_solicitadas_sem_microeletronica_solicitadas.csv"
OUTPUT = ROOT / "empresas_escritorios_suporte_vendas_logistica.csv"
REPORT = ROOT / "results" / "relatorio_escritorios_suporte_vendas_logistica.md"

assessments = {
    "BR-EMB-0394": ("Provável escritório/filial comercial", "A página/catalogação oficial da Schneider lista filial comercial em Belo Horizonte; a linha não tem CNPJ e não comprova operação produtiva local.", "https://download.se.com/files?p_Doc_Ref=Catalogo+Completo+Acti9#page=157"),
    "BR-EMB-0601": ("Provável escritório/filial comercial", "A documentação oficial da Schneider lista filial comercial no Rio de Janeiro; a linha não tem CNPJ e não comprova operação produtiva local.", "https://download.se.com/files?p_Doc_Ref=Catalogo+Completo+Acti9#page=157"),
    "BR-EMB-1579": ("Provável comercial, com divergência cadastral", "O CNPJ da linha é o da matriz em São Paulo, enquanto a documentação separa filiais comerciais e fábricas; a unidade MG não deve ser tratada como P&D/fábrica sem validação adicional.", "https://download.se.com/files?p_Doc_Ref=Catalogo+Completo+Acti9#page=157"),
    "BR-EMB-3501": ("Confirmado: atendimento comercial", "O CESAR identifica São Paulo como Atendimento Comercial e Recife como matriz. A linha representa o escritório comercial de São Paulo.", "https://cesar.org.br/onde-estamos/"),
    "BR-EMB-3512": ("Confirmado: escritório comercial", "A Daten informa escritórios comerciais em São Paulo, Salvador e Recife, e fábrica em Ilhéus. A linha de São Paulo é comercial.", "https://daten.com.br/onde-estamos.php"),
    "BR-EMB-3550": ("Confirmado: sede comercial", "A Lifemed informa matriz comercial em São Paulo, produção em duas unidades de Pelotas e distribuição/assistência técnica por representantes.", "https://www.lifemed.com.br/sobre"),
    "BR-EMB-3602": ("Confirmado: escritório de vendas", "A Weightech informa sede em Florianópolis, escritórios de vendas em São Paulo e Miami e atividade de P&D na sede.", "https://blog.weightech.com.br/2017/08/mercado-de-pesagem-ganha-poderoso.html"),
}

with SOURCE.open("r", encoding="utf-8-sig", newline="") as handle:
    rows = list(csv.DictReader(handle))

selected = []
for row in rows:
    if row.get("ID_Unico") not in assessments:
        continue
    status, reason, source = assessments[row["ID_Unico"]]
    item = {
        "ID_Unico": row.get("ID_Unico", ""),
        "Empresa": row.get("Empresa", ""),
        "Razao_Social": row.get("Razao_Social", ""),
        "CNPJ": row.get("CNPJ", ""),
        "UF": row.get("UF", ""),
        "Cidade_Sede": row.get("Cidade_Sede", ""),
        "Tipo_Unidade": row.get("Tipo_Unidade", ""),
        "Classe_Atuacao": row.get("Classe_Atuacao", ""),
        "Segmento_Especialidade": row.get("Segmento_Especialidade", ""),
        "Descricao_Atuacao_Atualizada": row.get("Descricao_Atuacao_Atualizada", ""),
        "Status_Escritorio_Suporte_Vendas_Logistica": status,
        "Justificativa_Verificacao": reason,
        "Fonte_Verificacao": source,
    }
    selected.append(item)

fields = list(selected[0].keys()) if selected else []
with OUTPUT.open("w", encoding="utf-8-sig", newline="") as handle:
    writer = csv.DictWriter(handle, fieldnames=fields)
    writer.writeheader()
    writer.writerows(selected)

lines = [
    "# Escritórios, suporte, vendas e logística",
    "",
    f"Registros confirmados ou prováveis na triagem: {len(selected)}",
    "",
    "A lista separa escritórios comerciais/filiais de unidades que ainda podem ter engenharia, fábrica ou logística. Ela não altera o escopo geral.",
    "",
]
for idx, row in enumerate(selected, start=1):
    lines.append(f"{idx}. {row['Empresa']} ({row['UF']}, {row['Cidade_Sede']}) — {row['Status_Escritorio_Suporte_Vendas_Logistica']}")
    lines.append(f"   {row['Justificativa_Verificacao']}")
REPORT.parent.mkdir(parents=True, exist_ok=True)
REPORT.write_text("\n".join(lines) + "\n", encoding="utf-8")

print({"rows": len(selected), "output": str(OUTPUT), "report": str(REPORT)})
