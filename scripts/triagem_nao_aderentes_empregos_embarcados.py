from __future__ import annotations

import csv
import re
import unicodedata
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / (
    "base_embarcados_brasil_fundida_cnpj_r83_escopo_embarcados_fpga_final_"
    "sem_universidades_institutos_federais_sem_empresas_solicitadas_"
    "sem_microeletronica_solicitadas_sem_escritorios.csv"
)
OUTPUT = ROOT / "candidatos_nao_aderentes_empregos_embarcados.csv"
SUMMARY_OUTPUT = ROOT / "candidatos_nao_aderentes_empregos_embarcados_resumo.csv"
REPORT = ROOT / "results" / "relatorio_triagem_nao_aderentes_empregos_embarcados.md"


def norm(value: str) -> str:
    value = unicodedata.normalize("NFKD", value or "")
    value = "".join(ch for ch in value if not unicodedata.combining(ch))
    return value.lower()


def compact(value: str, limit: int = 420) -> str:
    value = re.sub(r"\s+", " ", value or "").strip()
    return value[:limit]


# Foco em operadores e fabricantes não eletrônicos. Fornecedores de eletrônica,
# automotivo eletrônico, robótica e P&D não entram somente por aparecerem em um
# polo industrial.
CORE_TERMS = re.compile(
    r"sanepar|copel|tetra pak|tetrapak|heineken|ambev|bunge|cargill|louis dreyfus|"
    r"\badm\b|gerdau|votorantim|guardian glass|porto do acu|furnas|eletrobras|cmoc|"
    r"\byara\b|mosaic|heringer|raizen|sao martinho|bp bunge|\bcosan\b|"
    r"santo antonio energia|saneamento|agua e esgoto|abastecimento de agua|"
    r"cervej|laticin|frigor|alimentos|bebidas|gr[aã]os|minera[cç]|siderurg|"
    r"celulose|papel|quimic|cimento|petrole|refinaria|porto do|terminal portu|"
    r"concessionaria|distribuicao de energia|geracao de energia|transmissao de energia|"
    r"sistema eletrico|usina hidreletrica|usina termica",
    re.I,
)
SECTOR_STRONG = re.compile(
    r"saneamento|agua|esgoto|cervej|laticin|frigor|alimentos|bebidas|graos|"
    r"mineracao|minera[cç]|siderurg|celulose|papel|quimic|cimento|petrole|oleo e gas|"
    r"porto|terminal|usina|concessionaria|geracao de energia|transmissao de energia|"
    r"distribuicao de energia|sistema eletrico",
    re.I,
)
OPERATOR_TERMS = re.compile(
    r"operacao|operadora|usuaria|supervisao|planta|usina|fabrica|fabricacao|"
    r"processo|terminal|instrumentacao|automacao|controle de processos|rede eletrica|"
    r"saneamento|agua|esgoto|embalagem|envase|cervejaria|bebida|alimento|"
    r"mineracao|siderurg|quimica|celulose|logistica|porto",
    re.I,
)
POSITIVE_TERMS = re.compile(
    r"firmware|fpga|mcu|soc|rtos|linux embarcado|hardware embarcado|ecu|"
    r"microcontrolador|computacao embarcada|computador de bordo|design house|"
    r"produto eletronico|equipamento eletronico|eletronica embarcada|robotica|"
    r"desenvolvimento de dispositivos|engenharia embarcada|sistemas? embarcados?|"
    r"sensores? embarcados?|solucoes embarcadas|hardware|iot|eletronica|"
    r"eletronico|controladores?|telemetria",
    re.I,
)
INTEGRATOR_NAME = re.compile(
    r"automacao|engenharia|solucoes|tecnologia|instrumentacao|controles|controls|"
    r"sistemas|robot|sick|balluff|pepperl|ifm|sulzer|flowserve|ksb|alfa laval|"
    r"gea|buhler|metso|weir|conaut|alutal|exati|fluxo",
    re.I,
)
OPERATOR_IDENTITY = re.compile(
    r"copel|sanepar|cemig|taesa|light|enel|neoenergia|energisa|equatorial|cpfl|edp|"
    r"elektro|furnas|eletrobras|eletronorte|eletronuclear|itaipu|santo antonio energia|"
    r"cesan|saneago|caesb|copasa|casan|corsan|compesa|embasa|cagece|cagepa|deso|casal|"
    r"cosanpa|aguas do rio|igua|sama|bunge|cargill|louis dreyfus|\badm\b|heineken|"
    r"ambev|jbs|aurora|itambe|lactalis|raizen|sao martinho|\bcosan\b|gerdau|usiminas|"
    r"aperam|cenibra|suzano|veracel|arcelormittal|ternium|votorantim|mosaic|yara|cmoc|"
    r"kinross|anglogold|bamin|lundin|porto do|terminal de|aeroporto|inframerica|"
    r"trensurb|riogaleao|wilson sons|log-in|coca-cola|coca cola|tetra pak|tetrapak",
    re.I,
)
TECH_EMPLOYER_EXCEPTION = re.compile(
    r"taurus|komatsu|panasonic|saipem|sbm|modec|procempa|porto digital|censipam|"
    r"marelli|faurecia|stellantis|jaguar|denso|valeo|sick|balluff|pepperl|ifm|"
    r"kawasaki|mac jee|savannah|slb|schlumberger|aero|naval group|digicon|datacom",
    re.I,
)
NEGATIVE_EVIDENCE = re.compile(
    r"nao (comprov|confirm|localiz|demonstr)|sem evid[êe]ncia|insuficiente|"
    r"automacao.*(isoladamente|nao)|atividade.*sem prova|escopo.*nao demonstrado",
    re.I,
)
VENDOR_EXCEPTIONS = re.compile(
    r"abb|siemens|schneider|weg|eaton|honeywell|emerson|rockwell|yokogawa|"
    r"hitachi energy|sungrow|huawei digital power|moura|unicoba|denso|valeo|"
    r"kawasaki|jaguar land rover|hexagon|casale|corvalent|polycomp|brasic|"
    r"getrotech|sagemcom|krones|sidel",
    re.I,
)


def read_rows() -> tuple[list[str], list[dict[str, str]]]:
    with SOURCE.open("r", encoding="utf-8-sig", newline="") as handle:
        reader = csv.DictReader(handle)
        return reader.fieldnames or [], list(reader)


def main() -> None:
    fieldnames, rows = read_rows()
    candidates: list[dict[str, str]] = []
    explicit_user_examples = re.compile(r"sanepar|copel|tetra pak|tetrapak", re.I)

    for row in rows:
        if row.get("Escopo_Embarcados_FPGA", "") == "Sim":
            continue
        identity = norm(" ".join(row.get(k, "") for k in ("Empresa", "Razao_Social")))
        descriptive = norm(" ".join(row.get(k, "") for k in (
            "Segmento_Especialidade", "Descricao_Atuacao_Atualizada",
            "Tipo_Correlacao_Embarcados_FPGA", "Evidencia_Embarcados_FPGA",
        )))
        all_text = identity + " " + descriptive
        identity_core = bool(CORE_TERMS.search(identity))
        sector_core = bool(SECTOR_STRONG.search(descriptive))
        if not (identity_core or sector_core):
            continue
        if VENDOR_EXCEPTIONS.search(identity) and not explicit_user_examples.search(identity):
            continue
        has_operator_context = bool(OPERATOR_TERMS.search(descriptive))
        evidence_is_negative = bool(NEGATIVE_EVIDENCE.search(descriptive))
        technical_text = norm(" ".join(row.get(k, "") for k in (
            "Segmento_Especialidade", "Tipo_Correlacao_Embarcados_FPGA",
            "Evidencia_Embarcados_FPGA",
        )))
        has_positive_evidence = bool(POSITIVE_TERMS.search(technical_text))
        has_positive_segment = bool(POSITIVE_TERMS.search(norm(" ".join(row.get(k, "") for k in (
            "Segmento_Especialidade", "Tipo_Correlacao_Embarcados_FPGA"
        )))))
        is_known_operator = bool(OPERATOR_IDENTITY.search(identity))
        if not (has_operator_context or explicit_user_examples.search(identity)):
            continue
        if not explicit_user_examples.search(identity) and TECH_EMPLOYER_EXCEPTION.search(identity):
            decision = "Revisar antes de excluir"
            reason = "A empresa ou grupo tem potencial de engenharia eletrônica, automotiva, aeroespacial, robótica ou P&D. A unidade precisa ser confirmada antes de retirar do guia."
        elif not explicit_user_examples.search(identity) and not is_known_operator and has_positive_segment:
            decision = "Revisar antes de excluir"
            reason = "Há indícios técnicos de produto, P&D, eletrônica ou sistemas embarcados. O setor adjacente não basta para excluir uma possível empregadora."
        elif not explicit_user_examples.search(identity) and not identity_core and INTEGRATOR_NAME.search(identity):
            decision = "Revisar antes de excluir"
            reason = "A organização parece integradora, fornecedora ou empresa de engenharia. O setor final é adjacente, mas não há base suficiente para excluí-la automaticamente do guia."
        elif has_positive_evidence and not evidence_is_negative and not explicit_user_examples.search(identity):
            decision = "Revisar antes de excluir"
            reason = "Há indícios técnicos de produto, P&D, eletrônica ou sistemas embarcados, embora o negócio principal seja industrial ou de infraestrutura. Não excluir sem confirmação do papel de engenharia local."
        elif explicit_user_examples.search(identity):
            decision = "Exclusão recomendada"
            reason = "Negócio principal identificado como embalagem/processamento, saneamento ou energia; a linha não demonstrou desenvolvimento próprio de firmware, hardware embarcado ou FPGA."
        elif evidence_is_negative or "usuaria" in descriptive or "operacao" in descriptive:
            decision = "Exclusão recomendada"
            reason = "Registro descreve operação/uso de automação ou infraestrutura, sem evidência de produto, firmware, hardware embarcado ou FPGA próprio."
        else:
            decision = "Revisar antes de excluir"
            reason = "Setor principal parece não embarcado, mas a evidência pública da unidade ou do papel de engenharia ainda é insuficiente para uma exclusão automática."

        item = dict(row)
        item["Decisao_Triagem_Aderencia"] = decision
        item["Motivo_Triagem_Aderencia"] = reason
        item["Evidencia_Triagem_Aderencia"] = compact(row.get("Evidencia_Embarcados_FPGA", ""))
        item["Fonte_Triagem_Aderencia"] = row.get("URL_Fonte_Principal_Embarcados_FPGA", "") or row.get("Site", "")
        candidates.append(item)

    output_fields = fieldnames + [
        "Decisao_Triagem_Aderencia",
        "Motivo_Triagem_Aderencia",
        "Evidencia_Triagem_Aderencia",
        "Fonte_Triagem_Aderencia",
    ]
    with OUTPUT.open("w", encoding="utf-8-sig", newline="") as handle:
        writer = csv.DictWriter(handle, fieldnames=output_fields, extrasaction="ignore")
        writer.writeheader()
        writer.writerows(candidates)

    summary_fields = [
        "ID_Unico", "Empresa", "Razao_Social", "CNPJ", "UF", "Cidade_Sede",
        "Categoria_Embarcados", "Escopo_Embarcados_FPGA",
        "Decisao_Triagem_Aderencia", "Motivo_Triagem_Aderencia",
        "Evidencia_Triagem_Aderencia", "Fonte_Triagem_Aderencia",
    ]
    with SUMMARY_OUTPUT.open("w", encoding="utf-8-sig", newline="") as handle:
        writer = csv.DictWriter(handle, fieldnames=summary_fields, extrasaction="ignore")
        writer.writeheader()
        writer.writerows(candidates)

    excluded = sum(row["Decisao_Triagem_Aderencia"] == "Exclusão recomendada" for row in candidates)
    review = len(candidates) - excluded
    report = [
        "# Triagem de aderência a empregos em sistemas embarcados",
        "",
        f"- Base analisada: {len(rows):,}".replace(",", "."),
        f"- Candidatos apontados: {len(candidates):,}".replace(",", "."),
        f"- Exclusão recomendada: {excluded}",
        f"- Revisão antes de excluir: {review}",
        "",
        "Critério: o diretório deve priorizar organizações que desenvolvem produto, firmware, hardware, FPGA ou engenharia embarcada. Empresas que apenas operam automação, redes, usinas, linhas de envase ou plantas industriais foram separadas como candidatas à exclusão. Fornecedores eletrônicos, automotivos, robótica e P&D foram preservados quando havia evidência positiva.",
        "",
        "## Exclusão recomendada",
        "",
        "| ID | Empresa | Motivo | Fonte |\n|---|---|---|---|",
    ]
    for row in candidates:
        if row["Decisao_Triagem_Aderencia"] != "Exclusão recomendada":
            continue
        source = row.get("Fonte_Triagem_Aderencia", "").replace("|", "/")
        report.append(f"| {row.get('ID_Unico','')} | {row.get('Empresa','')} | {row.get('Motivo_Triagem_Aderencia','')} | {source} |")
    report.extend(["", "## Revisar antes de excluir", "", "| ID | Empresa | Motivo |", "|---|---|---|"])
    for row in candidates:
        if row["Decisao_Triagem_Aderencia"] != "Revisar antes de excluir":
            continue
        report.append(f"| {row.get('ID_Unico','')} | {row.get('Empresa','')} | {row.get('Motivo_Triagem_Aderencia','')} |")
    REPORT.parent.mkdir(parents=True, exist_ok=True)
    REPORT.write_text("\n".join(report) + "\n", encoding="utf-8")

    print(f"base={len(rows)}")
    print(f"candidates={len(candidates)}")
    print(f"exclude={excluded}")
    print(f"review={review}")
    print("examples=" + ", ".join(row.get("Empresa", "") for row in candidates if explicit_user_examples.search(norm(row.get("Empresa", "")))))


if __name__ == "__main__":
    main()
