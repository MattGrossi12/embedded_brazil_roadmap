import csv, json
from pathlib import Path

source = Path('base_embarcados_brasil_fundida_cnpj_r83_enriquecida_sem_automacao_instalacoes_paineis.csv')
target = Path('results/embedded_scope_lote_25.jsonl')

# Directly evidenced embedded/R&D cases; other classifications remain inconclusive
# where publicly located material did not establish the requested technical scope.
evidence = {
 'BR-EMB-1223': ('Sim','Robôs móveis e software embarcado','Vaga técnica pública da própria empresa descreve desenvolvimento de sistemas embarcados em robôs, integração de sensores e Linux/ROS.','https://pt.linkedin.com/posts/human-robotics_rob%C3%B3tica-amr-ros-python-slam-engenharia-vaga-tecnologia-inteligenciaartificial-curitiba-activity-7325618806251261956-b5Wv',['https://pt.linkedin.com/posts/human-robotics_rob%C3%B3tica-amr-ros-python-slam-engenharia-vaga-tecnologia-inteligenciaartificial-curitiba-activity-7325618806251261956-b5Wv','https://www.humanrobotics.ai/contato'],'Alta','Fonte confirma escopo embarcado da empresa, mas não valida independentemente o CNPJ informado.'),
 'BR-EMB-1228': ('Sim','Ensino e desenvolvimento em sistemas embarcados','Material institucional da UFPR associa DELT e projeto pedagógico de Engenharia Elétrica a Sistemas Embarcados; há também disciplina institucional de sistemas embarcados.','https://www.eletrica.ufpr.br/p/_media/graduacao%3Aformulario-de-inscricao-alegra-2020.pdf',['https://www.eletrica.ufpr.br/p/_media/graduacao%3Aformulario-de-inscricao-alegra-2020.pdf','https://www.tads.ufpr.br/ementas/ementas/ficha2/1033'],'Alta','Escopo acadêmico comprovado na universidade; descrição agrupa departamentos e não indica atividade empresarial.'),
 'BR-EMB-1230': ('Sim','Ensino e pesquisa em sistemas embarcados','Fonte institucional da UEL documenta laboratório de Robótica e Sistemas Embarcados e capacitação em desenvolvimento de sistemas embarcados.','https://sites.uel.br/prograd/wp-content/uploads/catalogo_cursos/2025/estrutura_recursos/estrutura_recursos.pdf',['https://sites.uel.br/prograd/wp-content/uploads/catalogo_cursos/2025/estrutura_recursos/estrutura_recursos.pdf','https://portal.uel.br/evento/minicurso-de-desenvolvimento-de-sistemas-embarcados-e-vscode/'],'Alta','Evidência confirma estrutura acadêmica institucional, sem detalhar a execução no CNPJ cadastrado.'),
 'BR-EMB-1231': ('Sim','Pesquisa e desenvolvimento de sistemas embarcados','A página institucional do LSEC/UEM declara pesquisa e desenvolvimento de sistemas embarcados computacionais e de comunicação.','https://cpr.uem.br/pite/index.php/infraestrutura-tecnologica/laboratorios/2467-laboratorio-de-sistemas-embarcados-e-comunicacoes-lsec',['https://cpr.uem.br/pite/index.php/infraestrutura-tecnologica/laboratorios/2467-laboratorio-de-sistemas-embarcados-e-comunicacoes-lsec'],'Alta','Laboratório pertence ao DIN/UEM; fonte não individualiza a atuação da unidade/CNPJ regional listada.'),
 'BR-EMB-1232': ('Sim','Ensino e pesquisa em sistemas embarcados','Documento institucional da UNIOESTE registra laboratório usado em disciplina de Sistemas Embarcados e em projetos de pesquisa.','https://midas.unioeste.br/sgav/arqVrtConteudo/download?arqCntCodigo=591972',['https://midas.unioeste.br/sgav/arqVrtConteudo/download?arqCntCodigo=591972'],'Média','Documento comprova uso acadêmico, mas o laboratório e o escopo técnico são descritos de forma limitada.'),
 'BR-EMB-1233': ('Sim','P&D em hardware e sistemas embarcados','Material institucional do Itaipu Parquetec cita desenvolvimento de hardware/software, gerenciamento eletrônico de baterias e vagas de TIC em sistemas embarcados.','https://www.itaipuparquetec.org.br/wp-content/uploads/2025/07/Aceleracao-do-ecossistema-de-inovacao-empreendedorismo-e-pesquisa-do-Parque-Tecnologico-Itaipu.pdf',['https://www.itaipuparquetec.org.br/wp-content/uploads/2025/07/Aceleracao-do-ecossistema-de-inovacao-empreendedorismo-e-pesquisa-do-Parque-Tecnologico-Itaipu.pdf','https://d676e6gwpn3ec.cloudfront.net/concursos/1070/4_936825.pdf'],'Média','Fontes confirmam trabalho do ecossistema Parquetec, mas parte da evidência pode envolver parceiros/projetos e não a entidade/CNPJ isoladamente.'),
 'BR-EMB-1244': ('Sim','Mecatrônica e módulos eletrônicos automotivos','A Brose descreve produtos mecatrônicos com eletrônica integrada, unidades de controle de portas e sensores com interfaces CAN/LIN.','https://www.brose.com/de-en/purchasing/',['https://www.brose.com/de-en/purchasing/'],'Alta','Portfólio corporativo global confirma eletrônica embarcada; escopo da unidade brasileira de São José dos Pinhais não foi separado.'),
 'BR-EMB-1257': ('Sim','Engenharia e software embarcado automotivo','Anúncios profissionais públicos da PACCAR/DAF em Ponta Grossa identificam funções de desenvolvimento de produto Embedded Engineer.','https://br.linkedin.com/in/david-carvalho-andrade-25394649',['https://br.linkedin.com/in/david-carvalho-andrade-25394649','https://www.dafcaminhoes.com.br/pt-br/a-daf/daf-caminhoes-brasil/tecnologia-de-classe-mundial'],'Média','Indício público de equipe/atividade embedded local, mas evidência provém de perfil profissional e não especifica produtos, firmware ou CNPJ da unidade.'),
}

with source.open(encoding='utf-8-sig', newline='') as f:
    rows = list(csv.DictReader(f))[1200:1250]
assert len(rows) == 50, f'Expected 50 rows, got {len(rows)}'
assert [r['ID_Unico'] for r in rows] == [f'BR-EMB-{n}' for n in range(1211,1261)]
target.parent.mkdir(parents=True, exist_ok=True)
with target.open('w', encoding='utf-8', newline='\n') as out:
    for row in rows:
        if row['ID_Unico'] in evidence:
            scope, kind, summary, primary, urls, confidence, divergence = evidence[row['ID_Unico']]
        else:
            scope = 'Inconclusivo'
            kind = 'Atividade cadastrada sem prova técnica específica localizada'
            summary = ('As fontes públicas consultadas não comprovaram que esta entidade desenvolva sistemas embarcados, firmware, MCU/SoC, FPGA, RTOS/Linux embarcado ou hardware embarcado; automação, operação industrial, software corporativo ou fabricação genérica não bastam para confirmar o escopo.')
            primary = row.get('Site','').strip()
            urls = [primary] if primary else []
            confidence = 'Baixa'
            divergence = ('Registro agrupa marca/unidade ou não informa CNPJ' if not row.get('CNPJ','').strip() or '/' in row.get('Empresa','') else 'Não localizada evidência técnica que confirme escopo embarcado; isso não prova ausência de atuação.')
        obj = {'ID_Unico':row.get('ID_Unico',''),'Empresa':row.get('Empresa',''),'Razao_Social':row.get('Razao_Social',''),'CNPJ':row.get('CNPJ',''),'Escopo_Embarcados_FPGA':scope,'Tipo_Correlacao':kind,'Evidencia_Resumo':summary,'URL_Fonte_Principal':primary,'URLs_Fontes':urls,'Confianca':confidence,'Divergencia_Analise':divergence}
        out.write(json.dumps(obj, ensure_ascii=False) + '\n')
        out.flush()

# Validate line count, required keys, IDs and byte-for-byte source identity fields.
written = [json.loads(line) for line in target.read_text(encoding='utf-8').splitlines()]
assert len(written) == 50
assert [x['ID_Unico'] for x in written] == [r['ID_Unico'] for r in rows]
assert all(set(x) == {'ID_Unico','Empresa','Razao_Social','CNPJ','Escopo_Embarcados_FPGA','Tipo_Correlacao','Evidencia_Resumo','URL_Fonte_Principal','URLs_Fontes','Confianca','Divergencia_Analise'} for x in written)
assert all(x['Escopo_Embarcados_FPGA'] in {'Sim','Não','Inconclusivo'} and isinstance(x['URLs_Fontes'],list) for x in written)
print(json.dumps({'linhas':len(written),'ids_corretos':True,'campos_validados':True,'contagens':{k:sum(x['Escopo_Embarcados_FPGA']==k for x in written) for k in ('Sim','Não','Inconclusivo')},'arquivo':str(target.resolve())},ensure_ascii=False))
