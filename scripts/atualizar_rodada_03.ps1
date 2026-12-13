$ErrorActionPreference = 'Stop'

$sourceCsv = Join-Path (Get-Location) 'outputs\rodada_02_2026-12-12\base_unica_embarcados_brasil_v5_codex_r02.csv'
$r2LogCsv = Join-Path (Get-Location) 'outputs\rodada_02_2026-12-12\rodada_02_cnpj_log.csv'
$r2PendingCsv = Join-Path (Get-Location) 'outputs\rodada_02_2026-12-12\pendentes_busca_secundaria.csv'
$outputDir = Join-Path (Get-Location) 'outputs\rodada_03_2026-12-12'
$outputCsv = Join-Path $outputDir 'base_unica_embarcados_brasil_v5_codex_r03.csv'
$logCsv = Join-Path $outputDir 'rodada_03_cnpj_log.csv'
$pendingCsv = Join-Path $outputDir 'pendentes_busca_secundaria.csv'
$pendingStatus = 'Pendente ' + [char]0x2014 + ' busca secund' + [char]0xE1 + 'ria'

New-Item -ItemType Directory -Path $outputDir -Force | Out-Null
$rows = @(Import-Csv -LiteralPath $sourceCsv -Encoding UTF8)
$r2Log = @(Import-Csv -LiteralPath $r2LogCsv -Encoding UTF8)
$r2Pending = @(Import-Csv -LiteralPath $r2PendingCsv -Encoding UTF8)
$processedIds = @($r2Log | ForEach-Object { [string]$_.ID_Unico })
$processedIds += @($r2Pending | ForEach-Object { [string]$_.ID_Unico })
$next = @($rows | Where-Object {
    [string]::IsNullOrWhiteSpace([string]$_.CNPJ) -and $processedIds -notcontains [string]$_.ID_Unico
} | Select-Object -First 50)

function Add-Result([string]$id, [string]$cnpj, [string]$razao, [string]$sourceUrl, [string]$obs) {
    $results[$id] = [pscustomobject]@{
        CNPJ = $cnpj
        Razao = $razao
        Fonte = $sourceUrl
        Observacao = $obs
    }
}

function Add-Field([string]$current, [string]$value) {
    if ([string]::IsNullOrWhiteSpace($value)) { return $current }
    if ([string]::IsNullOrWhiteSpace($current)) { return $value }
    if ($current.Contains($value)) { return $current }
    return (($current.TrimEnd() + ' ; ' + $value).TrimStart(' ;'))
}

function Add-Token([string]$current, [string]$token) {
    if ([string]::IsNullOrWhiteSpace($current)) { return $token }
    if ($current.Contains($token)) { return $current }
    return (($current.TrimEnd() + ' + ' + $token).TrimStart(' +'))
}

$results = @{}
Add-Result 'BR-EMB-0150' '03.776.284/0001-09' 'SERVICO NACIONAL DE APRENDIZAGEM INDUSTRIAL - SENAI' 'https://www.escavador.com/diarios/5768266/DOEPR/diario-oficial-executivo/2023-07-19?page=53 ; https://embrapii.org.br/unidades/eletroquimica-industrial-senai-isi-eletroquimica/' 'CNPJ da entidade SENAI/Departamento Regional do Parana usado para a unidade ISI Eletroquimica.'
Add-Result 'BR-EMB-0151' '75.101.873/0001-90' 'UNIVERSIDADE TECNOLOGICA FEDERAL DO PARANA' 'https://www.utfpr.edu.br/comissoes/permanentes/cpa/documentos/relatorios-de-autoavaliacao/relatorio_autoavaliacao_utfpr_2024_final.pdf/%40%40display-file/file#page=24 ; https://www.utfpr.edu.br/cursos/programas-de-pos-graduacao/cpgei-ct/contato' 'CNPJ institucional da UTFPR, que abriga o CPGEI em Curitiba.'
Add-Result 'BR-EMB-0152' '77.964.393/0001-88' 'INSTITUTO DE TECNOLOGIA DO PARANA - TEC PAR' 'https://www.tecpar.br/sites/tecpar/arquivos_restritos/files/documento/2025-06/cartaanualtecpar_2024_subscrita_cad.pdf#page=5 ; https://www.paranaprojetos.pr.gov.br/sites/parana-projetos/files/documento/2024-03/documentos_de_habilitacao_-_diretiva_patrimonial.pdf#page=142' 'CNPJ institucional do Tecpar confirmado em documento anual e documento publico do Parana.'
Add-Result 'BR-EMB-0153' '15.077.663/0001-81' 'DIXI VEXT COMERCIO DE EQUIPAMENTOS ELETRONICOS E SISTEMAS LTDA' 'https://portal.londrina.pr.gov.br/images/stories/jornalOficial/Jornal-5555-Assinado.pdf#page=56' 'Correspondencia local para Dixe/Londrina Eletronica; a fonte municipal registra a razao social DIXI VEXT.'
Add-Result 'BR-EMB-0159' '09.429.074/0002-01' 'INSTITUTO HARDWARE BR - HBR' 'https://casadosdados.com.br/solucao/cnpj/instituto-hardware-br-hbr-09429074000201 ; https://www.econodata.com.br/consulta-empresa/09429074000201-instituto-hardware-br-hbr?pagina_semelhantes=2' 'Filial Campinas do Instituto Hardware BR identificada.'
Add-Result 'BR-EMB-0160' '02.641.663/0001-10' 'FUNDACAO CPQD - CENTRO DE PESQUISA E DESENVOLVIMENTO EM TELECOMUNICACOES' 'https://portal-adm.campinas.sp.gov.br/sites/default/files/secretarias/arquivos-complementares/3628/2024/03/14-090507/20231113749_anexos_TELECAMP.pdf#page=1 ; https://www.cpqd.com.br/sobre-o-cpqd/informacoes-cadastrais/page/2/' 'CNPJ do CPQD confirmado em documento municipal e pagina institucional.'
Add-Result 'BR-EMB-0161' '04.822.500/0001-60' 'CENTRO DE TECNOLOGIA DA INFORMACAO RENATO ARCHER' 'https://www.gov.br/cti/pt-br/acesso-a-informacao/servidores/Acordodecooperao2.pdf#page=10 ; https://www.gov.br/cti/pt-br/canais_atendimento/fale-conosco/formulario-de-contato' 'CNPJ institucional do CTI Renato Archer confirmado em fontes oficiais.'
Add-Result 'BR-EMB-0163' '01.899.564/0001-70' 'IDEA SISTEMAS ELETRONICOS S.A.' 'https://toreva.com.br/consulta-cnpj/01899564000170-idea-sistemas-eletronicos-s-a ; https://www.efirma.com.br/empresa/idea-sistemas-eletronicos-sa' 'CNPJ da Idea Sistemas Eletronicos confirmado.'
Add-Result 'BR-EMB-0165' '03.549.807/0001-76' 'PADTEC S.A.' 'https://www.padtec.com.br/wp-content/uploads/2020/07/2026.03.05-FC-Endereco.pdf#page=3 ; https://indicecnpj.com.br/empresa/padtec-s-a-03549807000257' 'CNPJ corporativo da Padtec usado para a unidade de Campinas.'
Add-Result 'BR-EMB-0166' '84.534.254/0005-03' 'TROPICO SISTEMAS E TELECOMUNICACOES DA AMAZONIA LTDA' 'https://casadosdados.com.br/solucao/cnpj/tropico-sistemas-e-telecomunicacoes-da-amazonia-ltda-84534254000503 ; https://www.escavador.com/diarios/6047357/DOMCPS-SP/P/2025-04-04?page=18' 'Filial Campinas da Tropico identificada.'
Add-Result 'BR-EMB-0167' '96.499.728/0001-89' 'VENTURUS CENTRO DE INOVACAO TECNOLOGICA' 'https://www.solutudo.com.br/empresas/sp/campinas/atividades-profissionais-especializada-cientifica-tecnica/venturus-centro-de-inovacao-tecnologica-775248 ; https://www.venturus.org.br/venturus/sobre' 'CNPJ da Venturus confirmado em Campinas.'
Add-Result 'BR-EMB-0168' '06.176.586/0002-07' 'SAMSUNG INSTITUTO DE DESENVOLVIMENTO PARA A INFORMATICA' 'https://www.sijur.com.br/dou/2026/09/08/resolucao-cati-173-secretaria-de-ciencia-e-tecnologia-para-transformacao-digital.html ; https://web3.icmc.usp.br/web/SVGRAD/Empresas_cadastradas.pdf#page=35' 'Filial Campinas do SiDi identificada sob a razao social cadastral do instituto.'
Add-Result 'BR-EMB-0169' '05.684.573/0001-03' 'FLEXTRONICS INSTITUTO DE TECNOLOGIA LTDA' 'https://autenticidade.cetesb.sp.gov.br/pdf/02060103670129102021.pdf#page=1' 'CNPJ do Flex Instituto de Tecnologia em Sorocaba.'
Add-Result 'BR-EMB-0170' '74.404.229/0001-28' 'FLEXTRONICS INTERNATIONAL TECNOLOGIA LTDA' 'https://jucaradar.com/empresas/cnpj/flextronics-international-tecnologia-ltda-74404229000128/ ; https://www.imprensaoficial.com.br/Certificacao/GatewayCertificaPDF.aspx?notarizacaoID=0674250d-b42c-47cf-bbc7-44a457382c08#page=1' 'CNPJ matriz da Flextronics International Tecnologia usado para a empresa em Sorocaba.'
Add-Result 'BR-EMB-0175' '45.990.181/0001-89' 'ROBERT BOSCH LTDA' 'https://www.bosch.com.br/provedor/ ; https://www.bosch.com.br/nossa-empresa/bosch-no-brasil/campinas/' 'CNPJ matriz da Bosch confirmado para a operacao de Campinas.'
Add-Result 'BR-EMB-0176' '59.104.273/0001-29' 'MERCEDES-BENZ DO BRASIL LTDA' 'https://www.gov.br/inss/pt-br/centrais-de-conteudo/publicacoes/acordos-de-cooperacao-tecnica-acts/sao-paulo-sp/acordo-de-cooperacao-tecnica-inss-e-mercedes-benz-do-brasil-e-anexos-sei-no-18817312-1_ocultado.pdf#page=18 ; https://casadosdados.com.br/solucao/cnpj/mercedes-benz-do-brasil-ltda-59104273000129' 'CNPJ matriz da Mercedes-Benz do Brasil, com engenharia e operacao em Sao Bernardo do Campo.'
Add-Result 'BR-EMB-0177' '59.104.422/0057-04' 'VOLKSWAGEN DO BRASIL INDUSTRIA DE VEICULOS AUTOMOTORES LTDA' 'https://www.cimag.org.br/gerenciamento/pages/Editais/0292025-e17e99413d1ec6dd24dbebaf23df416a_documentos-da-empresa-volkswagen-do-bra.pdf#page=74 ; https://portal-api.sinir.gov.br/wp-content/uploads/2026/02/ANEXO_I___RELACAO_DE_EMPRESAS_ADERENTES_AO_SISTEMA.pdf#page=15' 'Estabelecimento da Volkswagen identificado em Sao Bernardo do Campo.'
Add-Result 'BR-EMB-0178' '59.275.792/0001-50' 'GENERAL MOTORS DO BRASIL LTDA' 'https://www.gov.br/mdh/pt-br/sdh/sobre/licitacoes/documentos-e-proposta-gm/%40%40download/file/documentos-site.pdf#page=2 ; https://www.solutudo.com.br/empresas/sp/s-caetano-sul/industria-automotiva/general-motors-do-brasil-ltda-1995245' 'CNPJ matriz da GM usado para a operacao de engenharia em Sao Caetano/Sao Paulo.'
Add-Result 'BR-EMB-0179' '59.104.760/0006-04' 'TOYOTA DO BRASIL LTDA' 'https://media.toyota.com.br/53255b15-5d42-4383-82e7-89e9794591eb.pdf#page=80 ; https://www3.mte.gov.br/sistemas/mediador/imagemAnexo/MR007950_20232023_02_16T16_32_56.pdf#page=1' 'Filial industrial da Toyota em Sorocaba, CNPJ explicitamente indicado em relatorio e acordo coletivo.'
Add-Result 'BR-EMB-0180' '01.192.333/0001-22' 'HONDA AUTOMOVEIS DO BRASIL LTDA' 'https://mestregeo.com.br/cnpj/sp/sumare/honda-automoveis-do-brasil-01192333000122 ; https://www.solutudo.com.br/empresas/sp/sumare/industria-automotiva/honda-automoveis-do-brasil-ltda-3577775' 'CNPJ matriz da Honda do Brasil; a unidade industrial de Sumare e o centro de P&D ficam no mesmo complexo corporativo.'
Add-Result 'BR-EMB-0181' '59.104.901/0001-76' 'SCANIA LATIN AMERICA LTDA' 'https://smabc.org.br/tribuna/edicao-no-5674/ ; https://pesquisa.in.gov.br/imprensa/servlet/INPDFViewer?captchafield=firstAccess&data=14%2F11%2F2023&jornal=530&pagina=231#page=1' 'CNPJ da Scania Latin America em Sao Bernardo do Campo.'
Add-Result 'BR-EMB-0183' '11.111.752/0001-46' 'CONTINENTAL AUTOMOTIVE DO BRASIL LTDA' 'https://lei.bloomberg.com/leis/view/529900WDW2ZO1TA4AG35 ; https://mover.fundep.ufmg.br/wp-content/uploads/2022/07/Relatorio-Semestral-Linha-IV-1o-2022.pdf#page=37' 'CNPJ corporativo da Continental; a base cadastral encontrada fica em Varzea Paulista, no estado de Sao Paulo.'
Add-Result 'BR-EMB-0184' '03.509.521/0001-67' 'VISTEON SISTEMAS AUTOMOTIVOS LTDA' 'https://maiscnpj.com.br/cnpj/03509521000167-visteon-sistemas-automotivos-ltda ; https://www.solutudo.com.br/empresas/sp/guarulhos/ferramentas-industriais/visteon-sistemas-automotivos-ltda-1367028' 'CNPJ da Visteon Sistemas Automotivos confirmado em Guarulhos.'
Add-Result 'BR-EMB-0186' '59.280.685/0001-10' 'ZF DO BRASIL LTDA' 'https://www.zf.com/brazil/media/media_in_/documents/portal_de_fornecedores/cg_compras_diretas/Protocolo_logstico_ZF_Amrica-do_Sul_rev.05.pdf#page=1 ; https://www.zf.com/brazil/pt/historia_da_zf_na_america_do_sul/ZF_na_America_do_Sul.html' 'CNPJ matriz da ZF do Brasil usado para a operacao de Sorocaba.'
Add-Result 'BR-EMB-0189' '01.641.045/0001-08' 'YAZAKI DO BRASIL LTDA' 'https://www.econodata.com.br/consulta-empresa/01641045001503-yazaki-do-brasil-ltda ; https://casadosdados.com.br/solucao/cnpj/filiais/yazaki-do-brasil-ltda-01641045002151' 'CNPJ matriz da Yazaki do Brasil; a empresa possui filiais em Sao Paulo.'
Add-Result 'BR-EMB-0193' '07.689.002/0001-89' 'EMBRAER S.A.' 'https://api.mziq.com/mzfilemanager/v2/d/12a56b3a-7b37-4dba-b80a-f3358bf66b71/4f47984e-9b74-d1dd-f932-2d796f89d1f5?origin=2#page=3 ; https://www.embraer.com/media/sp2fhhgd/14001_embraer-sa_brasil_val2025_pt-1.pdf?rmode=pad&v=1dbf37d3054ffa0#page=2' 'CNPJ da Embraer S.A. confirmado em documento corporativo e certificacao.'
Add-Result 'BR-EMB-0194' '60.181.468/0001-51' 'AVIBRAS INDUSTRIA AEROESPACIAL S.A.' 'https://abimde.org.br/media/declaracao/DECL.EXCL_031.24_AVIBRAS_-_Representacao-Manifesto.pdf#page=1 ; https://avibras.com.br/' 'CNPJ da Avibras confirmado em fonte setorial e site institucional.'
Add-Result 'BR-EMB-0195' '65.047.250/0001-22' 'AKAER ENGENHARIA LTDA' 'https://pitsjc.org.br/empresas/akaer-engenharia-ltda/ ; https://www.akaer.com.br/' 'CNPJ da Akaer Engenharia confirmado em Sao Jose dos Campos.'
Add-Result 'BR-EMB-0196' '01.773.463/0001-59' 'OMNISYS ENGENHARIA LTDA' 'https://abimde.org.br/media/declaracao/DECL.EXCL_016.23_OMNISYS_RENOVACAO_REN_029.21-Manifesto.pdf#page=1 ; https://www.omnisys.com.br/politica-de-privacidade.html' 'CNPJ da Omnisys confirmado em documento setorial e pagina institucional.'
Add-Result 'BR-EMB-0198' '13.944.554/0001-99' 'VISIONA TECNOLOGIA ESPACIAL S.A.' 'https://www.gov.br/defesa/pt-br/assuntos/aerolevantamento/arquivos/2025/relacao-de-empresas-de-aerolevantamento-categoria-c-30_11_2025.pdf#page=3 ; https://www.visionaespacial.com.br/contato' 'CNPJ da Visiona confirmado em relacao oficial e pagina de contato.'
Add-Result 'BR-EMB-0199' '04.318.188/0001-71' 'ORBITAL ENGENHARIA S.A.' 'https://www.gov.br/cetene/pt-br/acesso-a-informacao/licitacoes-contratos-fundacoes/documentos/carta_aditiva___0118010901_-ref-0297-fundep-24472-consolidacao-do-sistema-multiusuario-do-cetene.pdf#page=2 ; https://spaceindustry.aeb.gov.br/pt-br/catalogo/empresa/orbital-engenharia/' 'CNPJ da Orbital Engenharia confirmado em documento publico e catalogo da AEB.'
Add-Result 'BR-EMB-0200' '00.011.009/0001-06' 'FIBRAFORTE ENGENHARIA INDUSTRIA E COMERCIO LTDA' 'https://ifi.dcta.mil.br/images/produtoseservicos/cesaer/pdf/GERAL_TODOS_ESTADOS_181004.pdf#page=131 ; https://www.gov.br/aeb/pt-br/centrais-de-conteudo/publicacoes/catalogo-da-industria-espacial-brasileira/catalogo-de-fornecedores-do-centro-espacial-de-alcantara/2-edicao-catalogo-da-industria-espacial-brasileira-1.pdf/%40%40download/file#page=70' 'CNPJ da Fibraforte confirmado em catalogos oficiais do setor espacial.'
Add-Result 'BR-EMB-0202' '01.263.896/0005-98' 'INSTITUTO NACIONAL DE PESQUISAS ESPACIAIS' 'https://www.inpe.br/institucional/sobre_inpe/relacoes_institucionais/arquivos/INPExPrefeitura_Municipal_SJC.pdf#page=1 ; https://www.gov.br/inpe/pt-br/acesso-a-informacao/convenios-e-transferencias/termos-de-execucao-descentralizada-ted-do-inpe/repositorio-de-documentos/2018/apoio-para-o-monitoramento-por-satelites-da-cobertura-da-terra-do-bioma-amazonia#page=12' 'CNPJ da unidade do INPE em Sao Jose dos Campos confirmado em documento institucional.'

$pendingNotes = @{
    'BR-EMB-0148' = 'Condor: fontes confirmam a empresa e sua sede no Rio de Janeiro, mas nao confirmaram CNPJ seguro para a unidade P&D indicada no Parana.'
    'BR-EMB-0149' = 'TCE/Microsol: denominacao composta sem correspondencia juridica unica e segura em Curitiba.'
    'BR-EMB-0156' = 'Siscobra/Inga Eletronica: foram encontradas entidades de nomes proximos, mas nao uma correspondencia segura para o registro composto em Maringa.'
    'BR-EMB-0157' = 'Pleiades: empresa e atividade em Campinas confirmadas, mas o CNPJ da entidade nao foi localizado em fonte suficientemente segura.'
    'BR-EMB-0162' = 'Von Braun Labs: fontes confirmam o centro em Campinas, mas nao foi localizado CNPJ seguro da entidade sem fins lucrativos.'
    'BR-EMB-0173' = 'Sanmina do Brasil: foram encontrados registros de entidades Sanmina-SCI distintas em Hortolandia, sem escolha segura para este registro.'
    'BR-EMB-0174' = 'Celestica do Brasil: nao foi localizado CNPJ seguro para a unidade indicada em Hortolandia.'
    'BR-EMB-0182' = 'Marelli Cofap/Magneti Marelli: registro composto com varias entidades e filiais; nao foi escolhido um unico CNPJ por aproximacao.'
    'BR-EMB-0185' = 'Aptiv/Delphi: registro localizado em Piracicaba aparece baixado e nao confirma a entidade atual de engenharia.'
    'BR-EMB-0187' = 'BorgWarner Brasil: nao foi localizado CNPJ seguro para a unidade indicada em Itatiba.'
    'BR-EMB-0188' = 'Valeo Sistemas Automotivos: nao foi localizado CNPJ seguro para a unidade indicada em Itatiba.'
    'BR-EMB-0190' = 'Kostal: nao foi localizado CNPJ seguro para a entidade em Sao Bernardo do Campo.'
    'BR-EMB-0191' = 'Brose do Brasil: foi localizado registro com localidade divergente da linha em Sao Bernardo do Campo; manter para confirmacao secundaria.'
    'BR-EMB-0192' = 'Hella/Forvia: registro composto e sem CNPJ unico confirmado para a unidade em Indaiatuba.'
    'BR-EMB-0197' = 'Saab Sensores e Sistemas: nao foi localizado CNPJ seguro para a unidade em Sao Bernardo do Campo.'
    'BR-EMB-0201' = 'Cenic Engenharia: resultados encontrados nao confirmam entidade ativa e correspondente em Sao Jose dos Campos.'
    'BR-EMB-0203' = 'ITA/DCTA: localizacao institucional confirmada, mas nao foi localizado CNPJ seguro para o registro composto.'
}

$roundLog = foreach ($row in $next) {
    $id = [string]$row.ID_Unico
    if ($results.ContainsKey($id)) {
        $hit = $results[$id]
        [pscustomobject]@{
            Rodada = 3
            ID_Unico = $id
            Empresa = $row.Empresa
            UF = $row.UF
            Cidade_Sede = $row.Cidade_Sede
            Status = 'Preenchido'
            CNPJ = $hit.CNPJ
            Razao_Social_Encontrada = $hit.Razao
            Fonte = $hit.Fonte
            Observacao = $hit.Observacao
        }
    }
    else {
        [pscustomobject]@{
            Rodada = 3
            ID_Unico = $id
            Empresa = $row.Empresa
            UF = $row.UF
            Cidade_Sede = $row.Cidade_Sede
            Status = $pendingStatus
            CNPJ = ''
            Razao_Social_Encontrada = ''
            Fonte = ''
            Observacao = $pendingNotes[$id]
        }
    }
}

foreach ($row in $rows) {
    $id = [string]$row.ID_Unico
    if ($results.ContainsKey($id)) {
        $hit = $results[$id]
        $row.CNPJ = $hit.CNPJ
        $row.Raiz_CNPJ = (($hit.CNPJ -replace '\D', '').Substring(0, 8))
        if ([string]::IsNullOrWhiteSpace([string]$row.Razao_Social)) { $row.Razao_Social = $hit.Razao }
        $row.Fontes = Add-Field ([string]$row.Fontes) $hit.Fonte
        $row.Origem_Dados = Add-Token ([string]$row.Origem_Dados) 'Codex_CNPJ_R3'
        $row.Etapa_Pesquisa = Add-Token ([string]$row.Etapa_Pesquisa) 'CNPJ Codex R3'
        $oldQty = 0
        if ([int]::TryParse([string]$row.Qtd_Fontes, [ref]$oldQty)) { $row.Qtd_Fontes = [string]($oldQty + 1) }
    }
    elseif ($pendingNotes.ContainsKey($id)) {
        $row.Etapa_Pesquisa = Add-Token ([string]$row.Etapa_Pesquisa) $pendingStatus
        $row.Origem_Dados = Add-Token ([string]$row.Origem_Dados) 'Codex_CNPJ_R3_PENDENTE'
    }
}

$rows | Export-Csv -LiteralPath $outputCsv -NoTypeInformation -Encoding UTF8
$roundLog | Export-Csv -LiteralPath $logCsv -NoTypeInformation -Encoding UTF8

$allPending = @($r2Pending)
foreach ($item in ($roundLog | Where-Object { [string]$_.Status -eq $pendingStatus })) {
    $allPending += [pscustomobject]@{
        Rodada_Origem = 3
        ID_Unico = $item.ID_Unico
        Empresa = $item.Empresa
        UF = $item.UF
        Cidade_Sede = $item.Cidade_Sede
        Status_CNPJ = $pendingStatus
        Motivo = $item.Observacao
        Proxima_Acao = 'Buscar em fonte cadastral, municipal ou societaria especifica e confirmar a entidade juridica.'
    }
}
$allPending | Export-Csv -LiteralPath $pendingCsv -NoTypeInformation -Encoding UTF8

"Output: $outputCsv"
"Log: $logCsv"
"Pending aggregate: $pendingCsv"
"Round rows: $($next.Count)"
"Filled: $(($roundLog | Where-Object Status -eq 'Preenchido').Count)"
"Pending: $(($roundLog | Where-Object Status -eq $pendingStatus).Count)"
"Pending aggregate count: $($allPending.Count)"
