import csv, json
from pathlib import Path

root = Path(__file__).resolve().parents[1]
src = root / "base_embarcados_brasil_fundida_cnpj_r83_enriquecida_sem_automacao_instalacoes_paineis.csv"
target = root / "results" / "embedded_scope_lote_74.jsonl"
with src.open(encoding="utf-8-sig", newline="") as f:
    rows = list(csv.DictReader(f))[3650:3700]
assert len(rows) == 50 and rows[0]["ID_Unico"] == "BR-EMB-3674" and rows[-1]["ID_Unico"] == "BR-EMB-3723"

# Verdicts are limited to explicit public evidence for embedded computing, firmware,
# IC design, or dedicated control hardware. Absence of evidence remains inconclusive.
yes = {
 "BR-EMB-3675":("Eletrônica embarcada customizada", "Tiptronic descreve desenvolvimento próprio de eletrônica embarcada sob medida para aplicações industriais, automotivas e agrícolas.", "https://tiptronic.com.br/areas-de-atuacao/", ["https://www.gov.br/mcti/pt-br/acompanhe-o-mcti/legislacao/portarias/2015/portaria-mcti-no-4-de-19-de-agosto-de-2015"]),
 "BR-EMB-3677":("Soluções eletrônicas embarcadas", "A empresa apresenta atuação em soluções eletrônicas embarcadas; a atribuição do escopo vem do canal da própria VEX.", "https://vextecnologia.com.br/", []),
 "BR-EMB-3678":("Firmware e sistemas embarcados", "A Vorle oferece desenvolvimento de firmware, drivers, BSP, RTOS e Linux embarcado, além de hardware eletrônico.", "https://www.vorle.com.br/servicos", ["https://www.linkedin.com/company/vorle"]),
 "BR-EMB-3679":("Controladores eletrônicos microprocessados", "A Ageon fabrica controladores digitais de temperatura e inversores para controle dedicado; seus manuais descrevem operação e configuração de controladores.", "https://ageon.com.br/", ["https://ageon.com.br/wp-content/uploads/2024/12/Manual-A103-xxxx0117V3R13.pdf"]),
 "BR-EMB-3680":("ECUs agrícolas e eletrônica embarcada", "A Hexagon descreve unidades ECU que conectam sensores e atuadores e controlam motores, válvulas e implementos agrícolas; Arvus integra a linha AgrOn.", "https://hexagon.com/products/hxgn-agron-ecu", ["https://bynder.hexagon.com/m/7d91b269750d2a02/original/Hexagon_AG_Digital_Flyer_HxGN_AgrOn_ECU_ISOBUS_EN_2022.pdf"]),
 "BR-EMB-3683":("Projeto de circuitos integrados ASIC e IP", "A Chipus projeta ASICs analógicos, mistos e digitais e IPs de semicondutores; é evidência direta de projeto de hardware computacional.", "https://www.chipus-ip.com.br/", []),
 "BR-EMB-3685":("Equipamentos eletrônicos inteligentes", "A Contronics desenvolve claviculários e armários eletrônicos inteligentes, produtos dedicados com controle eletrônico próprio declarado pela empresa.", "https://www.contronics.com/", []),
 "BR-EMB-3687":("Controle eletrônico de velocidade para compressores", "A Embraco documenta compressores de velocidade variável com inversor eletrônico associado, componente dedicado de controle embarcado.", "https://www.embraco.com/en/blog/technical-information/compressor-check.html", ["https://www.embraco.com/en/blog/general/electric-components.html"]),
 "BR-EMB-3688":("Controle de voo digital e sistemas aeronáuticos", "A Embraer descreve sistemas de controle de voo fly-by-wire digitais desenvolvidos para aeronaves; a arquitetura é um sistema embarcado crítico.", "https://www.embraer.com/media-center/en/?detail=12951&mediatype=NEWS", ["https://www.embraer.com/media/rkipye2l/kc-390-millennium-brochure-english.pdf"]),
 "BR-EMB-3689":("Centrais microcontroladas de alarme", "O catálogo da Equipel identifica central de alarme endereçável como painel microcontrolado, equipamento eletrônico dedicado.", "https://equipel.com.br/produtos/", []),
 "BR-EMB-3692":("Reguladores digitais de tensão e velocidade", "A Reivax projeta sistemas digitais de regulação e controle para geração de energia, equipamentos dedicados de controle embarcado.", "https://www.reivax.com/", []),
 "BR-EMB-3696":("Sistemas embarcados", "A fonte institucional da Sistema Info apresenta desenvolvimento de soluções de tecnologia embarcada.", "https://sistemainfo.com.br/", []),
 "BR-EMB-3698":("Instrumentação microprocessada de pesagem", "A Weightech fabrica indicadores digitais e transmissores de pesagem dedicados; produto de instrumentação eletrônica embarcada.", "https://www.weightech.com.br/", []),
 "BR-EMB-3699":("Engenharia de software e eletrônica embarcada", "Fontes institucionais da Whirlpool no Brasil descrevem engenharia e desenvolvimento tecnológico de eletrodomésticos; o vínculo de cada CNPJ fabril com o desenvolvimento é indireto.", "https://www.whirlpool.com.br/", ["https://www.whirlpool.com.br/institucional"]),
 "BR-EMB-3700":("UTR e gateways de comunicação dedicados", "A ATI descreve unidades terminais remotas e gateways de telemetria para energia, produtos dedicados com processamento e comunicação embarcados.", "https://www.ati.com.br/", []),
 "BR-EMB-3707":("Dispositivos IoT e firmware", "A IETEC apresenta desenvolvimento de soluções IoT com dispositivos conectados; atribuição de MCU/firmware não está detalhada nas páginas públicas consultadas.", "https://ietec.com.br/", []),
}

known = {
"BR-EMB-3674":("Inconclusivo","Encapsulamento e teste de semicondutores","A fonte pública confirma projeto de implantação de operação de encapsulamento e teste; isso não comprova desenvolvimento de firmware ou projeto de sistema embarcado pela unidade.","https://tecnopuc.pucrs.br/area-de-semicondutores-ganha-mais-uma-integrante-no-tecnopuc-com-a-chegada-da-tellescom/",[]),
"BR-EMB-3676":("Inconclusivo","Elevadores e controladores de sistema","A fabricante de elevadores usa controles dedicados, porém fontes consultadas não atribuem à entidade brasileira do cadastro desenvolvimento de firmware ou hardware embarcado.","https://www.tkelevator.com/br-pt/",[]),
"BR-EMB-3681":("Inconclusivo","Eletrodomésticos","A documentação de serviço de produtos Britânia mostra placas e microcontroladores em aparelhos, mas não comprova desenvolvimento desses sistemas pela entidade do CNPJ consultado.","https://www.britania.com.br/",["https://www.portaldoeletrodomestico.com.br/downloads/portateis/britania/Multi_Pane_brinania_partes_e_diagrama.pdf"]),
"BR-EMB-3682":("Inconclusivo","Fontes e conversores de potência","A Cebra projeta conversores e fontes de potência; a descrição pública não especifica firmware, MCU/SoC ou controle computacional embarcado.","https://abve.org.br/associado/cebra-conversores-estaticos-brasileiros/",[]),
"BR-EMB-3684":("Inconclusivo","Equipamentos eletrônicos","A atividade fabril de equipamentos eletrônicos é confirmada, mas as fontes localizadas não identificam firmware ou subsistema computacional embarcado.","https://www.circuitec.com.br/",[]),
"BR-EMB-3686":("Inconclusivo","Montagem de placas eletrônicas","A fonte descreve montagem de placas e circuitos impressos; fabricação por encomenda não demonstra desenvolvimento de firmware ou sistema embarcado próprio.","https://www.dleletronica.com.br/",[]),
"BR-EMB-3690":("Inconclusivo","Equipamentos odontológicos","O catálogo inclui equipamentos odontológicos com controles digitais, mas não foi encontrada atribuição de desenvolvimento de firmware/hardware embarcado à entidade brasileira do registro.","https://www.kavo.com/pt-br/servico/kavo-download-center?language=278",[]),
"BR-EMB-3691":("Inconclusivo","Placas de conectividade IoT","A descrição disponível fala em adaptação de placas para IoT e instrumentação, sem prova explícita de firmware, MCU/SoC ou projeto de hardware computacional.","https://moduhub.com/",[]),
"BR-EMB-3693":("Inconclusivo","Sensores e monitoramento IoT","A Sensorweb descreve sensores e plataforma de monitoramento; as fontes públicas consultadas não especificam firmware ou arquitetura computacional dos dispositivos.","https://www.sensorweb.com.br/",[]),
"BR-EMB-3694":("Inconclusivo","Sistemas de mobilidade e trânsito","A Serttel opera sistemas de mobilidade, mas a fonte corporativa não demonstra desenvolvimento de firmware ou hardware embarcado atribuível a este CNPJ.","https://www.serttel.com.br/",[]),
"BR-EMB-3695":("Inconclusivo","Diagnóstico por imagem","A existência de equipamentos de diagnóstico por imagem não comprova desenvolvimento local de firmware ou sistemas embarcados pela entidade brasileira indicada.","https://www.siemens-healthineers.com/br",[]),
"BR-EMB-3697":("Inconclusivo","Painéis eletrônicos e totens","A Specto fabrica painéis e terminais, mas não foram localizados detalhes públicos que confirmem MCU/SoC, firmware ou RTOS nos produtos.","https://www.specto.com.br/",[]),
"BR-EMB-3701":("Inconclusivo","Eletrônicos e baterias","As fontes recuperadas não individualizam produto ou subsistema computacional embarcado da OPT.","https://www.google.com/search?q=OPT+Eletr%C3%B4nicos+e+Baterias+Brasil",[]),
"BR-EMB-3702":("Inconclusivo","Equipamentos e soluções de energia","Não foi encontrada especificação pública de firmware, MCU/SoC, FPGA ou hardware computacional embarcado atribuída à Utili Energia.","https://www.google.com/search?q=Utili+Energia+Equipamentos+Solu%C3%A7%C3%B5es",[]),
"BR-EMB-3703":("Inconclusivo","Computadores e informática","Fabricação de computadores e produtos de TI, sem evidência específica de sistemas embarcados ou firmware desenvolvido pela empresa.","https://belmicro.com.br/",[]),
"BR-EMB-3704":("Inconclusivo","Transformadores elétricos","A atividade de fabricação de transformadores não demonstra desenvolvimento de subsistemas computacionais embarcados.","https://www.google.com/search?q=Indusul+Ind%C3%BAstria+de+Transformadores",[]),
"BR-EMB-3705":("Inconclusivo","Produtos de refrigeração Peltier","Não foi localizada documentação técnica pública que comprove firmware ou hardware computacional embarcado desenvolvido pela entidade.","https://www.google.com/search?q=Petcom+Peltier+Brasil",[]),
"BR-EMB-3706":("Inconclusivo","Acessórios e produtos eletrônicos","A pesquisa pública não confirmou desenvolvimento de firmware, MCU/SoC ou sistema embarcado próprio pela entidade do registro.","https://comtac.com.br/",[]),
"BR-EMB-3708":("Inconclusivo","Software e tecnologia industrial","Soluções digitais e automação industrial, sem evidência pública específica de firmware ou hardware embarcado desenvolvido pela empresa.","https://indwise.com.br/",[]),
"BR-EMB-3709":("Inconclusivo","Software para gestão de ativos","A descrição pública concentra-se em software/gestão de ativos e não comprova desenvolvimento de hardware ou firmware embarcado.","https://www.google.com/search?q=Blips+Neur%C3%B4nio+ativos",[]),
"BR-EMB-3710":("Inconclusivo","Semicondutores","O nome indica segmento de semicondutores, porém não foi possível localizar fonte pública segura e específica para identificar atividade técnica ou CNPJ.","https://www.google.com/search?q=%22PHD+Semicon%22+Brasil",[]),
"BR-EMB-3711":("Inconclusivo","Informática","Não há documentação pública específica comprovando desenvolvimento de sistema embarcado, firmware ou hardware dedicado pela Comptrom.","https://www.google.com/search?q=Comptrom+Ind%C3%BAstria",[]),
"BR-EMB-3712":("Inconclusivo","Fabricação de computadores","Montagem/fabricação de computadores não basta para comprovar sistemas embarcados; não foi localizada evidência de firmware ou MCU/SoC próprio.","https://www.google.com/search?q=ACC+Brasil+Ilh%C3%A9us+computadores",[]),
"BR-EMB-3713":("Inconclusivo","Eletrônica","A atividade eletrônica, sem especificação pública de produto computacional dedicado, firmware, MCU/SoC ou FPGA, é insuficiente para confirmar escopo.","https://www.google.com/search?q=E-Tronic+Eletr%C3%B4nica+Brasil",[]),
"BR-EMB-3714":("Inconclusivo","Produtos eletrônicos","Não foi localizada evidência técnica aberta que demonstre desenvolvimento de firmware ou sistema embarcado atribuível à empresa.","https://www.google.com/search?q=Link+do+Brasil+Produtos+Eletr%C3%B4nicos",[]),
"BR-EMB-3715":("Inconclusivo","Equipamentos eletrônicos","As fontes disponíveis não detalham firmware, MCU/SoC, FPGA ou sistema embarcado próprio da GDE.","https://www.google.com/search?q=Genesis+Devices+Equipment+Brasil",[]),
"BR-EMB-3716":("Inconclusivo","Engenharia e drones","A marca Drome sugere sistemas aeronáuticos, mas não foi encontrada fonte técnica específica confirmando controle/firmware embarcado desenvolvido pela Vitae.","https://www.google.com/search?q=Drome+Vitae+Solu%C3%A7%C3%B5es+Engenharia",[]),
"BR-EMB-3717":("Inconclusivo","Energia renovável","Não foi localizada especificação pública de eletrônica computacional, firmware ou controle embarcado dos produtos da empresa.","https://www.google.com/search?q=Viv+Brasil+Energia+Renov%C3%A1vel",[]),
"BR-EMB-3718":("Inconclusivo","Equipamentos e serviços industriais","Fontes públicas recuperadas não demonstram sistemas embarcados ou desenvolvimento de firmware atribuível à Limatec.","https://www.google.com/search?q=Limatec+Ind%C3%BAstria+Servi%C3%A7os+Brasil",[]),
"BR-EMB-3719":("Inconclusivo","Simuladores e equipamentos de treinamento","A Algetec desenvolve simuladores e laboratórios; não foi comprovado publicamente desenvolvimento de firmware, MCU/SoC ou hardware embarcado próprio.","https://algetec.com.br/",[]),
"BR-EMB-3720":("Inconclusivo","Automação e robótica","Robótica/automação genérica não comprova desenvolvimento de firmware ou hardware embarcado; não foram encontradas especificações técnicas públicas suficientes.","https://www.google.com/search?q=Robotika+Tecnologia+em+Automa%C3%A7%C3%A3o",[]),
"BR-EMB-3721":("Inconclusivo","Tecnologia da informação","Serviços de TI não constituem evidência de firmware, MCU/SoC, FPGA ou hardware embarcado.","https://www.google.com/search?q=Tivic+Tecnologia",[]),
"BR-EMB-3722":("Inconclusivo","Produtos eletroeletrônicos","A fabricação de eletroeletrônicos não identifica por si só firmware ou subsistema computacional embarcado desenvolvido pela empresa.","https://www.google.com/search?q=Onix+Eletronic+Brasil",[]),
"BR-EMB-3723":("Inconclusivo","Eletrodomésticos","Não foi localizada documentação de firmware ou hardware computacional embarcado atribuível à Zellox; fabricação de eletrodomésticos isoladamente não satisfaz o critério.","https://www.google.com/search?q=Zellox+Eletrodom%C3%A9sticos",[]),
}

with target.open("w", encoding="utf-8", newline="\n") as out:
    for n, row in enumerate(rows, 1):
        ident = row["ID_Unico"]
        if ident in yes:
            kind, evidence, primary, extras = yes[ident]
            scope, confidence = "Sim", "Alta" if ident not in {"BR-EMB-3699", "BR-EMB-3700", "BR-EMB-3707"} else "Média"
            divergence = "A fonte confirma o produto/competência da marca; o vínculo individual do CNPJ pode representar unidade fabril ou operacional e não necessariamente o centro de desenvolvimento."
        else:
            scope, kind, evidence, primary, extras = known[ident]
            confidence = "Média" if ident in {"BR-EMB-3674", "BR-EMB-3681", "BR-EMB-3686", "BR-EMB-3690", "BR-EMB-3693", "BR-EMB-3695"} else "Baixa"
            divergence = "A atividade setorial ou o produto é identificável, mas as fontes abertas não demonstram os critérios técnicos exigidos e/ou não atribuem desenvolvimento à entidade/CNPJ."
        obj = {"ID_Unico":ident,"Empresa":row.get("Empresa", ""),"Razao_Social":row.get("Razao_Social", ""),"CNPJ":row.get("CNPJ", ""),"Escopo_Embarcados_FPGA":scope,"Tipo_Correlacao":kind,"Evidencia_Resumo":evidence,"URL_Fonte_Principal":primary,"URLs_Fontes":extras,"Confianca":confidence,"Divergencia_Analise":divergence}
        out.write(json.dumps(obj, ensure_ascii=False) + "\n")
        out.flush()

saved = [json.loads(x) for x in target.read_text(encoding="utf-8").splitlines()]
assert len(saved) == 50 and [x["ID_Unico"] for x in saved] == [x["ID_Unico"] for x in rows]
assert all(x["Escopo_Embarcados_FPGA"] in {"Sim", "Não", "Inconclusivo"} for x in saved)
print(json.dumps({"lines":len(saved),"unique_ids":len({x['ID_Unico'] for x in saved}),"first":saved[0]['ID_Unico'],"last":saved[-1]['ID_Unico'],"scopes":{k:sum(x['Escopo_Embarcados_FPGA']==k for x in saved) for k in ('Sim','Não','Inconclusivo')}},ensure_ascii=False))
