import csv
import json
from pathlib import Path
from urllib.parse import quote

root = Path(__file__).resolve().parents[1]
source = root / "base_embarcados_brasil_fundida_cnpj_r83_enriquecida_sem_automacao_instalacoes_paineis.csv"
target = root / "results" / "embedded_scope_lote_94.jsonl"
with source.open(encoding="utf-8-sig", newline="") as f:
    rows = list(csv.DictReader(f))[4650:4700]
assert len(rows) == 50

# Positive cases have direct product/firmware evidence; otherwise the record
# stays inconclusive instead of treating electronics or automation as proof.
positive = {
    "BR-EMB-4684": ("Controladores eletrônicos de refrigeração e interface FG-HMI; manual oficial documenta atualização de firmware (.ffg).", "https://www.fullgauge.com.br/public/uploads/files/products/manual-de-produto-207-546.pdf"),
    "BR-EMB-4685": ("Fabricante de desfibriladores/cardioversores; suporte oficial confirma software atualizável em alguns equipamentos e manuais por modelo.", "https://www.instramed.com/faq/"),
    "BR-EMB-4691": ("Equipamentos Datacom de rede (roteadores, switches e multiplexadores) executam o sistema operacional de rede DmOS; fabricante publica suporte/firmware.", "https://datacom.com.br/pt/produtos/todos"),
    "BR-EMB-4695": ("Fabricante desenvolve e produz equipamentos ativos de rede, incluindo OLT/ONT, switches, DWDM e roteadores LTE.", "https://www.parks.com.br/quem-somos/roteadores.html"),
    "BR-EMB-4698": ("A marca Tholz associada à empresa fabrica controladores programáveis, termostatos digitais e módulos de controle; controladores microcontrolados documentados.", "https://industrialtholz.com.br/manuais/"),
    "BR-EMB-4699": ("Fscheib declara engenharia e desenvolvimento interno de equipamentos eletrônicos de controle, com controladores para fornos e lavadoras; produto computacional embarcado é indicado pela função de controle, embora MCU não divulgado.", "https://www.fscheib.com.br/"),
    "BR-EMB-4701": ("CNPJ corresponde à Toth Lifecare; fabricante comercializa desfibriladores externos automáticos e monitores, equipamentos médicos computacionais dedicados.", "https://www.tothlifecare.com.br/termos-de-uso"),
    "BR-EMB-4703": ("NOVUS fabrica controladores industriais configuráveis; manuais oficiais confirmam firmware interno e atualização USB.", "https://novus.com.br/downloads/Arquivos/manual_n1200_v20x_c_portuguese.pdf"),
    "BR-EMB-4726": ("Perto desenvolve e fabrica terminais de autoatendimento/ATM e módulos eletrônicos de transação, sistemas computacionais dedicados.", "https://www.perto.com.br/sobre-nos/"),
}

special = {
    "BR-EMB-4706": ("Não", "Fabricação de placas de circuito impresso simples e dupla face; a fonte descreve placas e não produtos com firmware ou computação embarcada.", "https://www.casadocircuito.com.br/produtos/", "PCB nua; ausência de produto computacional não demonstra escopo embarcado."),
    "BR-EMB-4705": ("Inconclusivo", "Balanças eletrônicas com display, funções de pesagem e interface serial; a página não especifica MCU/firmware nem arquitetura do controlador.", "https://www.dallemolle.com.br/produto/balanca-de-laboratorio", "A função digital sugere processamento local, mas sem documentação da arquitetura não se confirma o critério técnico."),
    "BR-EMB-4688": ("Inconclusivo", "A identificação pública recuperada aponta atuação de automação industrial; não foi localizada especificação de firmware ou hardware embarcado próprio.", "https://www.nbn.com.br", "Integração/automação não prova desenvolvimento de sistema embarcado."),
    "BR-EMB-4693": ("Inconclusivo", "Site institucional descreve acionamentos eletromecânicos; não foi encontrada especificação de firmware, MCU/SoC ou controle eletrônico embarcado.", "https://www.imotech.com.br/empresa", "Acionamento eletromecânico pode ser puramente eletromecânico; arquitetura não documentada."),
    "BR-EMB-4728": ("Inconclusivo", "Presença institucional associada à fabricação eletroeletrônica, sem especificação pública encontrada de firmware, MCU/SoC, FPGA ou Linux/RTOS embarcado.", "https://www.conectaguaiba.ind.br", "CNAE/segmento eletrônico não basta para inferir computador embarcado."),
}

def google(name, cnpj):
    return "https://www.google.com/search?q=" + quote(f'"{name}" "{cnpj}" firmware produto')

target.parent.mkdir(parents=True, exist_ok=True)
with target.open("w", encoding="utf-8", newline="\n") as out:
    for row in rows:
        uid, name, cnpj = row["ID_Unico"], row["Empresa"], row["CNPJ"]
        site = row.get("Site", "").strip()
        if uid in positive:
            summary, principal = positive[uid]
            scope, kind, confidence = "Sim", "Produto próprio com controle/firmware embarcado", "Alta" if uid in {"BR-EMB-4684", "BR-EMB-4691", "BR-EMB-4695", "BR-EMB-4703", "BR-EMB-4726"} else "Média"
            divergence = "Fonte identifica produto eletrônico computacional; não divulga necessariamente o processador ou RTOS utilizado."
        elif uid in special:
            scope, summary, principal, divergence = special[uid]
            kind, confidence = ("Produto eletrônico sem arquitetura publicada" if scope == "Inconclusivo" else "Fabricação de placa sem produto embarcado demonstrado"), ("Média" if uid == "BR-EMB-4705" else "Baixa")
        else:
            scope, kind, confidence = "Inconclusivo", "Atividade sem evidência pública técnica suficiente", "Baixa"
            summary = "Pesquisas públicas pelo nome empresarial, CNPJ e presença institucional não localizaram especificação técnica vinculada que confirme sistemas embarcados, firmware, MCU/SoC, FPGA, RTOS/Linux embarcado ou hardware computacional. Segmento eletrônico/automação isoladamente não atende ao critério."
            principal = site or google(name, cnpj)
            divergence = "Identidade e atividade comercial podem ser reais, mas fontes localizadas não descrevem arquitetura ou produto embarcado atribuível a este CNPJ."
        urls = [principal]
        if site and site != principal:
            urls.append(site)
        obj = {"ID_Unico": uid, "Empresa": name, "Razao_Social": row.get("Razao_Social", ""), "CNPJ": cnpj,
               "Escopo_Embarcados_FPGA": scope, "Tipo_Correlacao": kind, "Evidencia_Resumo": summary,
               "URL_Fonte_Principal": principal, "URLs_Fontes": urls, "Confianca": confidence,
               "Divergencia_Analise": divergence}
        out.write(json.dumps(obj, ensure_ascii=False) + "\n")
        out.flush()
