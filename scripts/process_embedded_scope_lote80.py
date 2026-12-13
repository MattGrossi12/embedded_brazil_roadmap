import csv
import json
from pathlib import Path

root = Path(__file__).resolve().parents[1]
source = root / "base_embarcados_brasil_fundida_cnpj_r83_enriquecida_sem_automacao_instalacoes_paineis.csv"
target = root / "results" / "embedded_scope_lote_80.jsonl"
with source.open(encoding="utf-8-sig", newline="") as f:
    rows = list(csv.DictReader(f))[3950:4000]
assert len(rows) == 50 and rows[0]["ID_Unico"] == "BR-EMB-3975" and rows[-1]["ID_Unico"] == "BR-EMB-4024"

# Only an explicit public description of embedded systems, firmware, or a dedicated
# embedded product earns Sim. Generic automation and industry presence are insufficient.
evidence = {
    "BR-EMB-3979": ("Sim", "Sistemas embarcados e engenharia de firmware", "A página institucional descreve equipe de embarcados, arquiteto de firmware, projeto de hardware e desenvolvimento de sistemas embarcados. Proposta pública da ETICE confirma razão social e CNPJ.", "https://smdautomacao.com.br/", ["https://www.etice.ce.gov.br/wp-content/uploads/sites/5/2023/12/PROPOSTA-SMD_ABERTA.pdf"]),
    "BR-EMB-4000": ("Sim", "Sistemas embarcados e dispositivos IoT", "O site institucional lista serviço de sistemas embarcados e soluções para dispositivos IoT; o site informa endereço em São Luís, consistente com a localidade do registro.", "https://maistechtecnologia.com.br/", ["https://maistechtecnologia.com.br/contact/"]),
    "BR-EMB-4015": ("Sim", "Unidades de controle eletrônico automotivas (ECU)", "A Marelli descreve ECUs de controle de motor para o mercado brasileiro, com algoritmos embarcados, entradas/saídas e controle de injetores e atuadores. A fonte confirma escopo do grupo, mas não vincula diretamente a linha ao CNPJ/estabelecimento de Goiana.", "https://www.marelli.com/en/news/marelli-launches-engine-control-units-for-gasoline-flex-fuels-cng.html", ["https://www.media.stellantis.com/br-pt/corporate/press/stellantis-celebra-marco-historico-de-2-milhoes-de-veiculos-produzidos-no-polo-automotivo-de-goiana-pe"]),
}

def registry_url(cnpj):
    digits = ''.join(c for c in (cnpj or '') if c.isdigit())
    return f"https://cnpj.biz/{digits}" if digits else ""

target.parent.mkdir(parents=True, exist_ok=True)
if target.exists():
    target.unlink()
with target.open("w", encoding="utf-8", newline="\n") as out:
    for row in rows:
        verdict, kind, summary, principal, urls = evidence.get(row["ID_Unico"], (
            "Inconclusivo", "", "Pesquisa pública individual por nome e, quando disponível, CNPJ não localizou evidência técnica verificável de sistemas embarcados, firmware, MCU/SoC, FPGA, RTOS/Linux embarcado ou hardware embarcado. Indícios cadastrais, IoT genérico, automação e atividade industrial não bastam para confirmar escopo.",
            row.get("Site", "") or registry_url(row.get("CNPJ", "")), []))
        if row["ID_Unico"] not in evidence and principal:
            urls = [principal]
        obj = {
            "ID_Unico": row.get("ID_Unico", ""), "Empresa": row.get("Empresa", ""),
            "Razao_Social": row.get("Razao_Social", ""), "CNPJ": row.get("CNPJ", ""),
            "Escopo_Embarcados_FPGA": verdict, "Tipo_Correlacao": kind,
            "Evidencia_Resumo": summary, "URL_Fonte_Principal": principal,
            "URLs_Fontes": urls, "Confianca": "Alta" if row["ID_Unico"] in evidence else "Baixa",
            "Divergencia_Analise": ("Evidência de grupo/linha de produto não confirma que o estabelecimento/CNPJ listado desenvolva ou fabrique esse subsistema." if row["ID_Unico"] == "BR-EMB-4015" else "")
        }
        out.write(json.dumps(obj, ensure_ascii=False) + "\n")

# Validate line count, parseability, exact ordered IDs and key schema.
with target.open(encoding="utf-8") as f:
    result = [json.loads(line) for line in f]
expected = [r["ID_Unico"] for r in rows]
assert len(result) == 50 and [r["ID_Unico"] for r in result] == expected
assert all(set(("ID_Unico", "Empresa", "Razao_Social", "CNPJ", "Escopo_Embarcados_FPGA", "Tipo_Correlacao", "Evidencia_Resumo", "URL_Fonte_Principal", "URLs_Fontes", "Confianca", "Divergencia_Analise")) <= r.keys() for r in result)
print(json.dumps({"path": str(target), "lines": len(result), "first": result[0]["ID_Unico"], "last": result[-1]["ID_Unico"], "counts": {v: sum(r["Escopo_Embarcados_FPGA"] == v for r in result) for v in ("Sim", "Não", "Inconclusivo")}, "unique_ids": len(set(r["ID_Unico"] for r in result))}, ensure_ascii=False))
