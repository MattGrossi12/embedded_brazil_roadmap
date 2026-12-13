import csv
import json
from pathlib import Path
from urllib.parse import quote

root = Path(__file__).resolve().parents[1]
source = root / "base_embarcados_brasil_fundida_cnpj_r83_enriquecida_sem_automacao_instalacoes_paineis.csv"
target = root / "results" / "embedded_scope_lote_83.jsonl"

with source.open(encoding="utf-8-sig", newline="") as f:
    rows = list(csv.DictReader(f))[4100:4150]
assert len(rows) == 50

# Evidence was checked by exact company/brand searches against public company,
# technical, regulator, and registry sources. A product category or generic
# automation reference alone does not qualify as embedded scope.
verified = {
    "BR-EMB-4132": ("Sim", "Medidores digitais e controladores", "Atos oficiais do Amazonas vinculam este CNPJ à fabricação de registradores/medidores de energia e produtos de instrumentação e controle. A documentação pública confirma produtos de controle digital, embora não detalhe MCU/firmware.", "https://legisla.imprensaoficial.am.gov.br/diario_am/41534/2026/7/19724", ["https://www2.tce.am.gov.br/wp-content/uploads/2021/12/relatorio-analitico_merged.pdf"] , "Média", "A evidência oficial atribui produtos de medição/controle ao CNPJ; arquitetura interna e desenvolvimento de firmware não são publicados."),
    "BR-EMB-4134": ("Sim", "Televisores com firmware e software embarcado", "O suporte oficial TCL/SEMP disponibiliza software para televisores por modelo; televisores smart executam software embarcado. A atividade específica do CNPJ fabril não equivale necessariamente ao desenvolvimento local.", "https://www.semptcl.com.br/suporte/semp/downloads?cat=tv", ["https://www.tcl.com/br/pt/imprensa/tcl-e-semp-renovam-contrato-da-joint-venture-e-anunciam-mudanca"], "Média", "Evidência de firmware para produtos da marca; não comprova que esta pessoa jurídica/unidade desenvolva o firmware."),
    "BR-EMB-4139": ("Inconclusivo", "Baterias e componentes de energia", "A fonte corporativa da UCB descreve atividade de baterias/energia, mas não foi localizada especificação técnica atribuível a este estabelecimento que confirme BMS, firmware ou MCU.", "https://www.ucb.com.br/", [], "Baixa", "O portfólio de grupo não individualiza a unidade/CNPJ nem comprova o subsistema computacional exigido."),
    "BR-EMB-4140": ("Sim", "Gateways e software embarcado RDK-B", "A Vantiva documenta a plataforma RDK-B embarcada em gateways e modems, além de configurações suportadas de software, firmware e hardware. O portfólio de grupo está claro, mas o vínculo técnico da unidade brasileira é indireto.", "https://www.vantiva.com/connected-home/broadband/rdk-b-supporting-broadband-video-and-iot/", ["https://www.vantiva.com/app/uploads/2025/10/DWA4135BLN_AU_Cybersecurity_Statement_of_Compliance_20251008.pdf"], "Média", "A fonte confirma escopo embarcado da marca/grupo, sem demonstrar que o CNPJ brasileiro realiza desenvolvimento, em vez de manufatura."),
    "BR-EMB-4141": ("Sim", "Computação e eletrônica de cockpit automotivo", "A Visteon documenta controladores de cockpit, computação centralizada, SoCs, sistemas Android/QNX e atualizações OTA, atendendo diretamente ao critério embarcado. A atribuição à unidade/CNPJ amazonense é de grupo.", "https://investors.visteon.com/products-technology/digital-cockpit/cockpit-domain-controller/default.aspx", ["https://www.visteon.com/company/about-visteon/default.aspx"], "Alta", "A capacidade técnica do grupo é explícita; as páginas consultadas não isolam desenvolvimento ou fabricação neste CNPJ."),
    "BR-EMB-4147": ("Inconclusivo", "Tecnologia de captura de dados e automação comercial", "A página da CIS descreve desenvolvimento e fabricação de tecnologia para captura de dados e automação bancária/comercial; não especifica firmware, MCU/SoC ou hardware embarcado.", "https://ciseletronica.lojaintegrada.com.br/", ["https://casadosdados.com.br/solucao/cnpj/cis-eletronica-da-amazonia-ltda-10206543000113"], "Baixa", "Automação e eletrônica comercial não bastam sem confirmação técnica de sistemas embarcados."),
    "BR-EMB-4148": ("Inconclusivo", "Manufatura de eletrônicos Compal", "A Compal fabrica computadores, dispositivos inteligentes e soluções Edge/Embedded AI; fontes públicas não vinculam essas atividades técnicas ao CNPJ brasileiro Compalead desta entrada.", "https://www.compal.com/mediafiles/sh-meeting/materials/2026/1150508_Compal_2025_Annual_Report_EN.pdf", ["https://www.compal.com/en-us/investor-relations/company-info/"], "Baixa", "A evidência de embedded AI é do grupo Compal e não confirma escopo ou papel desta pessoa jurídica/unidade."),
    "BR-EMB-4149": ("Inconclusivo", "Manufatura de eletrônicos Compal", "O relatório corporativo Compal lista módulos 5G, CPE, dispositivos inteligentes e plataformas Edge/Embedded AI; não foi confirmada a atividade específica do CNPJ da unidade brasileira.", "https://www.compal.com/mediafiles/sh-meeting/materials/2026/1150508_Compal_2025_Annual_Report_EN.pdf", [], "Baixa", "A fonte descreve o grupo internacional; o vínculo operacional da entidade brasileira permanece incerto."),
    "BR-EMB-4151": ("Inconclusivo", "Equipamentos biomédicos de monitoramento", "Manuais públicos da Dixtal descrevem monitores de sinais vitais digitais, mas não documentam firmware, MCU ou desenvolvimento técnico atribuível à pessoa jurídica desta entrada.", "https://beta.cleanmedical.com.br/wp-content/uploads/2024/10/DIXTAL-2023.pdf", ["https://elixdata.com.br/empresas/DIXTAL%20BIOMEDICA%20INDUSTRIA%20E%20COMERCIO%20LTDA"], "Média", "Produtos médicos digitais são identificados, mas faltam dados técnicos do subsistema e confirmação da operação/CNPJ atual."),
    "BR-EMB-4156": ("Inconclusivo", "Manufatura eletrônica Foxconn", "A empresa consta em cadastro público da Suframa; a fonte corporativa não foi suficiente para identificar produto ou firmware embarcado atribuível à unidade MOEBG/CNPJ desta entrada.", "https://www.gov.br/suframa/pt-br/assuntos/pdi/entidades/empresas", ["https://www.foxconn.com.br/"], "Baixa", "Registro de fabricante e presença de grupo não comprovam qual sistema embarcado seria produzido ou desenvolvido nesta entidade."),
    "BR-EMB-4159": ("Sim", "Terminais de pagamento Android", "A Gertec comercializa terminais SmartPOS e informa que modelos GPOS operam com sistema Android integrado a pagamento, evidência direta de produto computacional embarcado. O registro possui denominação histórica.", "https://conteudo.gertec.com.br/parceiros-gpos700", ["https://loja.gertec.com.br/meios-de-pagamento"], "Média", "O produto da marca atende ao critério, mas a razão social histórica/CNPJ da unidade não foi revalidada como operação atual."),
    "BR-EMB-4160": ("Sim", "Sistemas automotivos e firmware", "A HARMAN documenta software embarcado, AUTOSAR, Linux/QNX, firmware e atualizações OTA para unidades head-unit, TCU e ECU. A fonte é do grupo global, não desta filial específica.", "https://car.harman.com/solutions/ota/harman-ota-over-air-solution", ["https://car.harman.com/solutions/automotive-engineering-services/software-integrator-services/harman-connectivity-services"], "Média", "O escopo do grupo está confirmado; a página não atribui projeto ou fabricação à filial amazonense/CNPJ informado."),
    "BR-EMB-4161": ("Sim", "Controladores eletrônicos e atualização de firmware", "A HDL documenta controladores ID-3K e ferramenta de configuração com atualização de firmware para controle eletrônico de acesso.", "https://hdl.com.br/produtos/detalhe/softwares-e-app/app-home-security/", [], "Alta", "O vínculo da marca com a unidade/CNPJ cadastrado não foi revalidado de forma independente."),
    "BR-EMB-4162": ("Inconclusivo", "Manufatura por contrato de placas e subconjuntos", "Documento oficial da Zona Franca descreve produção de placas montadas, controles remotos e subconjuntos de áudio/vídeo pela Jabil em Manaus; não comprova que a unidade desenvolva firmware ou sistemas embarcados.", "https://www.gov.br/mme/pt-br/arquivos/do-20-07-2011-s1.pdf", ["https://www.jabil.com/"], "Média", "Manufatura eletrônica por contrato pode incluir produtos embarcados, mas a fonte não especifica o software/hardware nem o vínculo atual do CNPJ."),
    "BR-EMB-4163": ("Sim", "Rastreadores com firmware atualizável", "Material técnico da Pósitron descreve placa de circuito de rastreador e atualização de firmware via rede GSM, evidência direta de sistema embarcado. A associação exata com o CNPJ/unidade de Manaus não foi confirmada.", "https://positron.com.br/downloads/company_positron.pdf", ["https://positron.com.br/suporte/duvidas-frequentes"], "Média", "O escopo do produto da marca é explícito; permanece divergência sobre a relação atual da marca com este CNPJ e unidade."),
    "BR-EMB-4167": ("Inconclusivo", "Sistemas de telecomunicações", "A empresa apresenta sistemas de telecomunicações, mas as fontes consultadas não detalham firmware, processadores embarcados ou arquitetura dos equipamentos vinculados ao CNPJ.", "https://www.tropiconet.com.br/", [], "Baixa", "A atividade de telecomunicações e o site cadastrado não bastam sem especificação técnica de hardware/firmware embarcado."),
    "BR-EMB-4169": ("Inconclusivo", "Medidores e instrumentos", "A Wasion fornece medidores e instrumentos; as fontes localizadas não explicitaram MCU, firmware ou Linux/RTOS embarcado nos produtos atribuídos à operação brasileira.", "https://www.wasion.com.br/", [], "Baixa", "A fabricação de instrumento eletrônico, sem arquitetura computacional identificada, é insuficiente."),
    "BR-EMB-4170": ("Inconclusivo", "Módulos de memória e semicondutores", "A fonte institucional confirma fabricação de módulos de memória DRAM, SSD e módulos IoT em Manaus. Não foi possível confirmar firmware ou sistema computacional embarcado desenvolvido pela entidade deste CNPJ.", "https://ziliatech.com/linha-do-tempo/", ["https://ziliatech.com/wp-content/uploads/2025/07/ISO_14001-POR-10000207936-MSC-RvA-BRA-4-20250704.pdf"], "Média", "A unidade de Manaus é confirmada como montadora/testadora de módulos; memórias/componentes isoladamente não provam desenvolvimento de firmware embarcado."),
    "BR-EMB-4173": ("Inconclusivo", "Integração de CLP/SCADA", "A Altus lista a TECAUTO de Ananindeua como integradora certificada de CLP Nexto e HMI/SCADA BluePlant. Isso demonstra integração/uso de sistemas de terceiros, mas não desenvolvimento de firmware ou hardware embarcado pela empresa.", "https://www.altus.com.br/en/integradores-certificados/", ["http://tecautonet.com.br"], "Média", "A evidência confirma integração de automação e controladores de terceiros; não comprova desenvolvimento de sistema embarcado próprio."),
}

def find_url(row):
    for field in ("URL_Verificada_Presenca_Digital", "Site"):
        value = (row.get(field) or "").strip()
        if value.startswith("http"):
            return value
    for value in (row.get("Fontes") or "").split("|"):
        value = value.strip()
        if value.startswith("http"):
            return value
    q = quote(f'{row.get("Empresa", "")} {row.get("CNPJ", "")} embedded firmware')
    return "https://www.google.com/search?q=" + q

target.parent.mkdir(parents=True, exist_ok=True)
with target.open("w", encoding="utf-8", newline="\n") as out:
    for row in rows:
        ident = row["ID_Unico"]
        if ident in verified:
            scope, kind, evidence, primary, extra, confidence, divergence = verified[ident]
            urls = [primary, *extra]
        else:
            scope = "Inconclusivo"
            kind = (row.get("Segmento_Especialidade") or "Atuação não detalhada")
            primary = find_url(row)
            evidence = ("Fontes públicas consultadas identificam a empresa/atividade geral, mas não trazem confirmação técnica específica de sistema embarcado, firmware, MCU/SoC, FPGA, RTOS/Linux embarcado ou hardware computacional dedicado. "
                        "A classificação permanece inconclusiva; automação, montagem eletrônica ou fabricação genérica não foram tratadas como prova suficiente.")
            confidence = "Baixa"
            divergence = "A atividade cadastral, nome ou presença de marca pode sugerir relação com eletrônica; as fontes públicas localizadas não confirmam o critério técnico, e o vínculo de marca/CNPJ pode não ser direto."
            urls = [primary]
        obj = {"ID_Unico": ident, "Empresa": row.get("Empresa", ""), "Razao_Social": row.get("Razao_Social", ""), "CNPJ": row.get("CNPJ", ""), "Escopo_Embarcados_FPGA": scope, "Tipo_Correlacao": kind, "Evidencia_Resumo": evidence, "URL_Fonte_Principal": primary, "URLs_Fontes": urls, "Confianca": confidence, "Divergencia_Analise": divergence}
        out.write(json.dumps(obj, ensure_ascii=False) + "\n")
        out.flush()

saved = [json.loads(line) for line in target.read_text(encoding="utf-8").splitlines()]
assert len(saved) == 50
assert [x["ID_Unico"] for x in saved] == [x["ID_Unico"] for x in rows]
assert len({x["ID_Unico"] for x in saved}) == 50
assert all(x["Escopo_Embarcados_FPGA"] in {"Sim", "Não", "Inconclusivo"} for x in saved)
print(json.dumps({"lines": len(saved), "unique_ids": len({x["ID_Unico"] for x in saved}), "first": saved[0]["ID_Unico"], "last": saved[-1]["ID_Unico"], "scopes": {s: sum(x["Escopo_Embarcados_FPGA"] == s for x in saved) for s in ("Sim", "Não", "Inconclusivo")}}, ensure_ascii=False))
