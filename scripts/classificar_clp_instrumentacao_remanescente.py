from __future__ import annotations

import csv
import re
import unicodedata
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "clp_instrumentacao_remanescente.csv"
OUTPUT = ROOT / "clp_instrumentacao_classificado.csv"
REPORT = ROOT / "results" / "relatorio_classificacao_clp_instrumentacao.md"


def norm(value: str) -> str:
    value = unicodedata.normalize("NFKD", value or "")
    return "".join(ch for ch in value if not unicodedata.combining(ch)).lower()


def compact(value: str, limit: int = 520) -> str:
    return re.sub(r"\s+", " ", value or "").strip()[:limit]


DEV_DIRECT = re.compile(
    r"firmware|hardware embarcado|sistemas? embarcados?|microcontrol|fpga|ecu|"
    r"sensores? inteligentes?|sensores? embarcados?|dispositivos? iot|"
    r"eletronica embarcada|computacao embarcada|design house|produto eletronico",
    re.I,
)
DEV_VERB_TERM = re.compile(
    r"(?:desenvolv|fabric|produz|projeta|engenharia|manufatura|montagem|design|"
    r"industrializa).{0,100}(?:sensor|clp|plc|instrument|controlador|hardware|"
    r"firmware|embarc|iot|eletron|dispositivo)|"
    r"(?:sensor|clp|plc|instrument|controlador|hardware|firmware|embarc|iot|"
    r"eletron).{0,100}(?:desenvolv|fabric|produz|projeta|engenharia|manufatura|"
    r"montagem|design|industrializa)",
    re.I,
)
USER_OPERATION = re.compile(
    r"operacao|operador|usuaria|usuario|planta|usina|fabrica|producao|processo|"
    r"controle de processo|automacao de processo|instrumentacao de processo|"
    r"linha de producao|manutencao industrial|supervisao de planta|"
    r"siderurg|mineracao|minera[cç]|celulose|quimic|cimento|agroindustrial|"
    r"frigor|cervej|papel e celulose",
    re.I,
)
TYPE_USER = re.compile(
    r"operacao usuaria|operacao/uso|usuaria de automacao|usuaria de telemetria|"
    r"aplicacao/uso|manutencao e operacao",
    re.I,
)
TECH_VENDOR_NAME = re.compile(
    r"rohde|tektronix|fluke|spi integracao|ska automacao|tramontina eletronica|"
    r"honeywell|leonardo|national instruments|eplan|digimed|acirtele service|"
    r"omron|siemens|emerson|yokogawa|festo|phoenix|pilz|altus|smar|sick|balluff|"
    r"pepperl|turck|keyence|metso|datalogic",
    re.I,
)
OPERATOR_ENTITY = re.compile(
    r"mrs logistica|vli logistica|aperam bioenergia|thyssenkrupp|tenova|magnesita|rhi|"
    r"sicoob|banestes|copersucar|ctc|mausa|zanini|oji papeis|kimberly|suzano|"
    r"agc vidros|novelis|villares|crown embalagens|agraria agroindustrial|"
    r"crown|oij|logistica|ferroviaria|siderurg|metalurg|celulose|papel|vidros|"
    r"agroindustrial|embalagens",
    re.I,
)
INTEGRATOR = re.compile(
    r"integra[cç]|instala[cç]|comission|manutenc|consult|servic|fornece|"
    r"solu[cç][aã]o|engenharia|automacao|instrumentacao|sistemas? de controle|"
    r"clp|plc|ihm|rtu|utr|sdcd|sensores? industriais?",
    re.I,
)
PRODUCT_OR_DEV_CATEGORY = re.compile(
    r"produto proprio|desenvolvimento \(firmware/hardware\)|fabricacao/ems|"
    r"design house|hardware|eletronica|p\&d",
    re.I,
)


def main() -> None:
    with SOURCE.open("r", encoding="utf-8-sig", newline="") as handle:
        reader = csv.DictReader(handle)
        fields = reader.fieldnames or []
        rows = list(reader)

    extra_fields = [
        "Classificacao_CLP_Instrumentacao",
        "Motivo_Classificacao_CLP_Instrumentacao",
        "Evidencia_Classificacao_CLP_Instrumentacao",
    ]
    output_fields = fields + extra_fields
    results: list[dict[str, str]] = []
    counts = {}

    for row in rows:
        identity = norm(" ".join(row.get(k, "") for k in ("Empresa", "Razao_Social")))
        segment = norm(" ".join(row.get(k, "") for k in (
            "Segmento_Especialidade", "Descricao_Atuacao_Atualizada", "Descricao_Consolidada",
            "Especialidades_Automacao_Industrial", "Tipo_Correlacao_Embarcados_FPGA",
            "Evidencia_Embarcados_FPGA", "Classificacao_Automacao_Industrial",
        )))
        text = identity + " " + segment
        dev_direct = bool(DEV_DIRECT.search(segment))
        dev_verb = bool(DEV_VERB_TERM.search(segment))
        user_operation = bool(USER_OPERATION.search(text))
        integrator = bool(INTEGRATOR.search(text))
        product_category = bool(PRODUCT_OR_DEV_CATEGORY.search(row.get("Categoria_Embarcados", "")))
        scope_yes = row.get("Escopo_Embarcados_FPGA", "") == "Sim"
        type_user = bool(TYPE_USER.search(norm(row.get("Tipo_Correlacao_Embarcados_FPGA", ""))))
        tech_vendor_name = bool(TECH_VENDOR_NAME.search(identity))
        strong_user = (
            type_user
            and not tech_vendor_name
            and bool(OPERATOR_ENTITY.search(identity))
            and bool(USER_OPERATION.search(text))
        )

        if strong_user:
            classification = "Meramente usuária de CLP/instrumentação"
            reason = "A própria classificação da base descreve operação/uso, telemetria ou aplicação interna. Não há evidência de produto, sensor ou sistema embarcado desenvolvido pela entidade."
        elif (dev_direct and (dev_verb or scope_yes or product_category)) or row.get("Categoria_Embarcados", "") == "Desenvolvimento (firmware/hardware)":
            classification = "Desenvolve sensores/sistemas embarcados"
            reason = "Há evidência textual de sensores, hardware, firmware, sistemas embarcados ou produto eletrônico associada a desenvolvimento, fabricação, engenharia ou P&D."
        elif integrator and not (dev_direct or dev_verb):
            classification = "Fornecedor/integrador; desenvolvimento embarcado não comprovado"
            reason = "A empresa aparece como fornecedora, integradora, instaladora ou prestadora de automação/instrumentação. Isso não comprova desenvolvimento próprio de sensores ou embarcados."
        elif scope_yes or dev_direct or dev_verb:
            classification = "Possível desenvolvedora; evidência insuficiente"
            reason = "Há sinais técnicos de eletrônica/embarcados, mas a fonte disponível não permite confirmar se a empresa desenvolve o produto ou apenas o integra/utiliza."
        else:
            classification = "Inconclusivo"
            reason = "A linha contém referência a CLP/instrumentação, mas não há evidência pública suficiente para definir uso operacional ou desenvolvimento próprio."

        result = dict(row)
        result["Classificacao_CLP_Instrumentacao"] = classification
        result["Motivo_Classificacao_CLP_Instrumentacao"] = reason
        result["Evidencia_Classificacao_CLP_Instrumentacao"] = compact(
            row.get("Evidencia_Embarcados_FPGA", "") or row.get("Descricao_Atuacao_Atualizada", "")
        )
        results.append(result)
        counts[classification] = counts.get(classification, 0) + 1

    with OUTPUT.open("w", encoding="utf-8-sig", newline="") as handle:
        writer = csv.DictWriter(handle, fieldnames=output_fields, extrasaction="ignore")
        writer.writeheader()
        writer.writerows(results)

    report = [
        "# Classificação de empresas CLP / instrumentação remanescentes",
        "",
        f"- Registros analisados: {len(rows):,}".replace(",", "."),
        "",
        "| Classificação | Registros |",
        "|---|---:|",
    ]
    for label, count in sorted(counts.items(), key=lambda item: (-item[1], item[0])):
        report.append(f"| {label} | {count} |")
    report.extend([
        "",
        "A classificação usa a evidência já consolidada na base final. ‘Fornecedor/integrador’ foi separado de ‘meramente usuária’ para evitar tratar uma empresa que vende ou integra CLP como desenvolvedora de sensores/embarcados sem prova técnica.",
    ])
    REPORT.parent.mkdir(parents=True, exist_ok=True)
    REPORT.write_text("\n".join(report) + "\n", encoding="utf-8")

    print(f"rows={len(rows)}")
    for label, count in sorted(counts.items(), key=lambda item: (-item[1], item[0])):
        print(f"{label}={count}")


if __name__ == "__main__":
    main()
