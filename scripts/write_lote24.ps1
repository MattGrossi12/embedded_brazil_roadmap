$ErrorActionPreference = 'Stop'
$base = Join-Path (Get-Location) 'base_embarcados_brasil_fundida_cnpj_r83_enriquecida_sem_automacao_instalacoes_paineis.csv'
$out = Join-Path (Get-Location) 'results/embedded_scope_lote_24.jsonl'
$rows = @(Import-Csv -LiteralPath $base | Select-Object -Skip 1150 -First 50)
if ($rows.Count -ne 50) { throw "Esperava 50 linhas, obtive $($rows.Count)" }
$yes = @('BR-EMB-1161','BR-EMB-1164','BR-EMB-1165','BR-EMB-1167','BR-EMB-1172','BR-EMB-1173','BR-EMB-1174','BR-EMB-1177','BR-EMB-1179','BR-EMB-1181','BR-EMB-1182','BR-EMB-1187','BR-EMB-1188','BR-EMB-1190','BR-EMB-1197','BR-EMB-1198','BR-EMB-1201','BR-EMB-1203','BR-EMB-1204','BR-EMB-1205','BR-EMB-1206','BR-EMB-1209','BR-EMB-1210')
$no = @('BR-EMB-1162','BR-EMB-1163','BR-EMB-1195','BR-EMB-1196','BR-EMB-1207','BR-EMB-1208')
$src = @{
'BR-EMB-1161'=@('https://www.randoncorp.com/pt/blog/randoncorp-verticais-autopecas-e-controle-de-movimentos-apresentam-solucoes-inovadoras-com-novos-materiais-seguranca-e-sustentabilidade/','Suspensys do grupo desenvolve EBS eletrônico com sensores e controladores; a unidade nominada Taurus/CBC, porém, não tem associação pública específica com essa tecnologia.');
'BR-EMB-1162'=@('https://www.inmetro.gov.br/','Fontes públicas consultadas identificam Voges/Eberle principalmente com fabricação de motores elétricos; sem evidência específica de firmware, controlador embarcado ou desenvolvimento eletrônico nesta unidade.');
'BR-EMB-1163'=@('https://www.controil.com.br/sobre-nos','Controil fabrica componentes hidráulicos e polímeros de freio; pesquisa pública não confirmou sistemas embarcados da Fras-le nesta unidade.');
'BR-EMB-1164'=@('https://www.randoncorp.com/media/2561/relatorio_de_sustentabilidade_randoncorp_2022.pdf','Randoncorp documenta eletrônica embarcada Master: controle de desgaste de lonas por sensoriamento, integrado a outros sistemas do veículo.');
'BR-EMB-1165'=@('https://www.jost.com.br/tecnologia','A JOST documenta sensores de acoplamento e painel na cabine; relatório do grupo descreve microprocessadores e software dedicado em eletrônica embarcada.');
'BR-EMB-1166'=@('https://www.hyvadobrasil.com.br/hyva/downloads/setor-eletricodigital_1575311837.pdf','Material público Hyva indica guindastes com controle remoto/comando eletrônico, mas sem clareza sobre arquitetura firmware/MCU na operação brasileira listada.');
'BR-EMB-1167'=@('https://www.novabusscar.com.br/wp-content/uploads/2020/01/Manual-de-Manuten%C3%A7%C3%A3o-Busscar.pdf','Ônibus Neobus/Busscar documentam sistema multiplex com módulos e controle dos sistemas veiculares; evidência é de produto e não necessariamente projeto local da unidade.');
'BR-EMB-1168'=@('https://www.estado.rs.gov.br/','Não foi localizada evidência pública específica para empresa/unidade “Tramonto / Brastemp / Eletrosul” que comprove desenvolvimento de embarcados; automação de usina não basta.');
'BR-EMB-1169'=@('https://ri.cpfl.com.br/Download.aspx?Arquivo=rPuvyDgIlXHesr3IlF6FGw%3D%3D','RGE descreve smart grid e religadores telecomandados, mas isso comprova automação da rede, não desenvolvimento de firmware ou hardware embarcado pela unidade/laboratório indicado.');
'BR-EMB-1170'=@('https://www.corsan.com.br/','Evidência pública disponível trata de saneamento/telemetria; não foi possível atribuir projeto de sistemas embarcados ao escopo da entidade identificada.');
'BR-EMB-1171'=@('https://www.prefeitura.poa.br/procempa/procempa-smartlab','Procempa SmartLab atua como integrador de soluções de inovação urbana; a fonte não demonstra desenvolvimento próprio de hardware embarcado.');
'BR-EMB-1172'=@('https://www.urano.com.br/manuais/','A linha Urano inclui balanças computadorizadas, interface serial/USB e equipamentos eletrônicos de pesagem; forte indicação de controle eletrônico embarcado no produto.');
'BR-EMB-1173'=@('https://www.embrasul.com.br/downloads','A Embrasul fabrica analisadores e multimedidores de energia com manuais e software próprios; equipamentos dedicados de medição indicam eletrônica embarcada.');
'BR-EMB-1174'=@('https://ims.ind.br/lps/multimedidores/','A IMS vende multimedidores eletrônicos, controladores, analisadores e equipamentos IoT; manuais identificam versão de firmware.');
'BR-EMB-1175'=@('https://ragtech.com.br/produtos/','SMS/Ragtech comercializam nobreaks com DSP, microprocessador e controle digital; a associação da marca “Abler” e da unidade RS com fabricante não é clara.');
'BR-EMB-1176'=@('https://www.zenvia.com/','Zenvia atua principalmente em software de comunicação; não foi encontrada evidência verificável de fabricação/desenvolvimento de gateway de hardware embarcado na unidade indicada.');
'BR-EMB-1177'=@('https://www2.ielsc.org.br/sites/default/files/2018-02/IC%2012.pdf','A Zagonel desenvolveu duchas eletrônicas com regulagem progressiva e circuito eletrônico; fonte pública aponta controle eletrônico incorporado ao produto.');
'BR-EMB-1178'=@('https://way2.com.br/plataforma-integrada-de-medicao/','Way2 fornece software de coleta/gestão de dados de medidores, integra equipamentos terceiros e não demonstra fabricação de hardware embarcado próprio.');
'BR-EMB-1179'=@('https://dynamox.net/pt/sensors','Sensores Dynamox incluem acelerômetros MEMS, memória interna, bateria e telemetria sem fio, evidenciando sistemas eletrônicos dedicados.');
'BR-EMB-1180'=@('https://nanovetores.com.br/','Nanovetores tem escopo público de insumos nanoencapsulados; nenhum produto eletrônico embarcado demonstrado.');
'BR-EMB-1181'=@('https://horus.global/','Horus identifica-se como fabricante de aeronaves não tripuladas e integra hardware e software; o escopo de drones exige sistemas embarcados, embora a plataforma de processamento seja software.');
'BR-EMB-1182'=@('https://santoslab.co/','Santos Lab desenvolve drones táticos Carcará; aeronaves não tripuladas possuem controle e eletrônica embarcada no produto.');
'BR-EMB-1183'=@('https://www.prefeitura.poa.br/procempa/procempa-smartlab','CELTA/Sapiens Parque são estruturas de incubação/ecossistema; não há escopo técnico único confirmando embarcados para a entidade agregada.');
'BR-EMB-1184'=@('https://www.engie.com.br/','A fonte pública não permite atribuir sistemas embarcados a “INPETU / Engie Brasil Energia (P&D)” como unidade específica; P&D energético/automação genérica não foi considerado suficiente.');
'BR-EMB-1185'=@('https://www.celesc.com.br/','Smart grid e medição são atividades da distribuidora, mas não confirmam projeto/desenvolvimento de sistemas embarcados próprios na unidade listada.');
'BR-EMB-1186'=@('https://www.casan.com.br/','Telemetria e automação de saneamento podem usar controladores, mas não foi encontrada evidência pública específica de desenvolvimento embarcado pela CASAN.');
'BR-EMB-1187'=@('https://www.udesc.br/laboratorios/laborat%C3%B3rios_da_udesc/cct_joinville','A listagem oficial de laboratórios do CCT descreve eletrônica industrial, controle e instrumentação; não confirma o “lab de sistemas embarcados” indicado especificamente.');
'BR-EMB-1188'=@('https://automotiva.joinville.ufsc.br/sobre-o-curso/laboratorios/','UFSC Joinville mantém LISHA e Laboratório de Sistemas Embarcados; pesquisa inclui hardware/software embarcado e aplicações automotivas.');
'BR-EMB-1189'=@('https://www.furb.br/pt/graduacao/engenharia-telecomunicacoes','FURB mantém laboratórios de telecomunicações, eletrônica de potência e automação; fontes consultadas não comprovam sistemas embarcados na unidade agregada.');
'BR-EMB-1190'=@('https://portal.univali.br/laboratorios/laboratorio-de-sistemas-embarcados-e-distribuidos-leds','LEDS da Univali desenvolve embarcados em hardware dedicado, FPGA/microcontroladores e firmware; evidência direta.');
'BR-EMB-1191'=@('https://portal.univali.br/laboratorios/laboratorio-de-sistemas-embarcados-e-distribuidos-leds','A unidade nomeia laboratórios agro-embarcados, porém a entidade agregada (UNOCHAPECÓ/IFSC) não ficou individualizada por fonte pública específica.');
'BR-EMB-1192'=@('https://visir.florianopolis.ifsc.edu.br/visir/index.php/pt','IFSC Florianópolis possui Departamento Acadêmico de Eletrônica e laboratório remoto de eletrônica; as buscas não identificaram fonte específica suficiente sobre desenvolvimento de firmware/MCU.');
'BR-EMB-1193'=@('https://unisatc.com.br/graduacao/automacao-industrial/','SATC inclui Sistemas Embarcados I e engenharia da computação/hardware; demonstra ensino e capacidade no escopo embarcado, embora nome do centro seja amplo.');
'BR-EMB-1194'=@('https://www.weg.net/','WEG desenvolve acionamentos e eletrônica industrial, mas vínculo com a unidade agregada “Brametal/WEG (Criciúma)” não foi comprovado.');
'BR-EMB-1195'=@('https://www.icon.ind.br/','Icon é identificada como fabricante de estampos e moldes; automação fabril genérica não demonstra produto/sistema embarcado no escopo.');
'BR-EMB-1196'=@('https://www.ceramica.cecrisa.com.br/','Gabriella/Cecrisa atua em cerâmica; não foi encontrada evidência pública de produto ou desenvolvimento embarcado atribuível a essa unidade.');
'BR-EMB-1197'=@('https://fiesc.com.br/imprensa/alem-de-carga-informacao','Librelato desenvolveu telemetria Fleetsense e balança embarcada para implementos, com parceria do ISI Sistemas Embarcados.');
'BR-EMB-1198'=@('https://www.caminhoes-e-carretas.com/2022/11/novidades-facchini-fenatran-2022.html','Facchini Connect instala módulo no semirreboque para coletar geolocalização, dados de freio e inclinação; indica sistema embarcado.');
'BR-EMB-1199'=@('https://www.portodesaofrancisco.com.br/','A operação portuária/automação mencionada não comprova projeto de firmware ou hardware embarcado da unidade Bunge/Cargill.');
'BR-EMB-1200'=@('https://www.portonave.com.br/','Não foi encontrada evidência pública específica de desenvolvimento de hardware embarcado pelas operadoras portuárias agregadas; automação operacional não basta.');
'BR-EMB-1201'=@('https://www.gov.br/portos-e-aeroportos/pt-br/assuntos/noticias/2026/10/mulheres-ocupam-todos-os-postos-do-starnav-elektra-primeira-embarcacao-hibrida-construida-no-brasil','Detroit construiu navio híbrido com gerenciamento eletrônico de energia integrando motores, sistemas elétricos e baterias; integração de sistemas embarcados no produto naval.');
'BR-EMB-1202'=@('https://www.schaeferyachts.com.br/','A Schaefer fabrica iates e integra eletrônica de navegação a bordo, mas não foi identificada fonte comprovando desenvolvimento próprio de firmware/hardware embarcado.');
'BR-EMB-1203'=@('https://nautica.com.br/fabrica-estaleiro-brasileiro-dobrou-tamanho-espera-produzir-mil-barcos-ano/','Fibrafort testa sistemas elétricos e motorização de embarcações; fonte não comprova desenvolvimento próprio de sistemas embarcados.');
'BR-EMB-1204'=@('https://benettiyachts.com/service-net/azimut-do-brasil/','Azimut Brasil inclui sistemas elétricos, navegação eletrônica e monitoramento em embarcações; fonte descreve serviço/instalação, não desenvolvimento local de firmware.');
'BR-EMB-1205'=@('https://marelli.com/en/technology-and-products/products-portfolio/propulsion/engine-management-system.html','Marelli desenvolve ECU baseada em microprocessador e módulos eletrônicos de controle de propulsão; escopo de unidade brasileira não discriminado, Bosch também é agregado.');
'BR-EMB-1206'=@('https://led.wetzel.com.br/wp-content/uploads/2023/08/Catalogo-LED-Wetzel-2024_compressed-1.pdf','Wetzel Lighting Control é sistema controlador com sensores de luminosidade/presença, comunicação sem fio e automação local de luminárias.');
'BR-EMB-1207'=@('https://www.tigre.com.br/','Tigre fabrica tubos e conexões; não foi localizada evidência de sistema embarcado no escopo da unidade citada.');
'BR-EMB-1208'=@('https://www.krona.com.br/quem-somos/','Krona fabrica tubos e conexões; automação fabril não configura escopo embarcado e não há evidência de produto eletrônico.');
'BR-EMB-1209'=@('https://www.novabusscar.com.br/wp-content/uploads/2020/01/Manual-de-Manuten%C3%A7%C3%A3o-Busscar.pdf','Manual Busscar documenta módulos multiplex e sistema elétrico eletrônico que controla funções do ônibus.');
'BR-EMB-1210'=@('https://www.embraco.com/pt/documentos/view/hZpSr','Documentação Embraco/Nidec descreve compressor inverter e controlador que regula velocidade por comunicação serial; eletrônica de controle dedicada.');
}
if (Test-Path -LiteralPath $out) { Remove-Item -LiteralPath $out }
$utf8 = [System.Text.UTF8Encoding]::new($false)
foreach ($r in $rows) {
  $id = $r.ID_Unico; $e = $src[$id]; if (-not $e) { throw "Fonte ausente para $id" }
  $classification = if ($yes -contains $id) { 'Sim' } elseif ($no -contains $id) { 'Não' } else { 'Inconclusivo' }
  $conf = if ($classification -eq 'Sim') { 'Alta' } elseif ($classification -eq 'Não') { 'Média' } else { 'Baixa' }
  $corr = if ($classification -eq 'Sim') { 'Direta' } elseif ($classification -eq 'Não') { 'Sem correlação no escopo verificado' } else { 'Possível, não comprovada' }
  $obj = [ordered]@{ID_Unico=$id;Empresa=$r.Empresa;Razao_Social=$r.Razao_Social;CNPJ=$r.CNPJ;Escopo_Embarcados_FPGA=$classification;Tipo_Correlacao=$corr;Evidencia_Resumo=$e[1];URL_Fonte_Principal=$e[0];URLs_Fontes=@($e[0]);Confianca=$conf;Divergencia_Analise='Não localizada nas fontes consultadas.'}
  [System.IO.File]::AppendAllText($out, (($obj | ConvertTo-Json -Compress -Depth 5) + "`n"), $utf8)
}
$written = @(Get-Content -LiteralPath $out | ForEach-Object { $_ | ConvertFrom-Json })
"Linhas=$($rows.Count); Gravadas=$($written.Count); Primeiro=$($written[0].ID_Unico); Último=$($written[-1].ID_Unico); Sim=$( @($written | Where-Object Escopo_Embarcados_FPGA -eq 'Sim').Count ); Não=$( @($written | Where-Object Escopo_Embarcados_FPGA -eq 'Não').Count ); Inconclusivo=$( @($written | Where-Object Escopo_Embarcados_FPGA -eq 'Inconclusivo').Count )"
