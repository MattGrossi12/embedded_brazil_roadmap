$ErrorActionPreference = 'Stop'

$sourceCsv = Join-Path (Get-Location) 'outputs\rodada_03_2026-12-12\base_unica_embarcados_brasil_v5_codex_r03.csv'
$r3LogCsv = Join-Path (Get-Location) 'outputs\rodada_03_2026-12-12\rodada_03_cnpj_log.csv'
$r3PendingCsv = Join-Path (Get-Location) 'outputs\rodada_03_2026-12-12\pendentes_busca_secundaria.csv'
$outputDir = Join-Path (Get-Location) 'outputs\rodada_04_2026-12-12'
$outputCsv = Join-Path $outputDir 'base_unica_embarcados_brasil_v5_codex_r04.csv'
$logCsv = Join-Path $outputDir 'rodada_04_cnpj_log.csv'
$pendingCsv = Join-Path $outputDir 'pendentes_busca_secundaria.csv'
$pendingStatus = 'Pendente ' + [char]0x2014 + ' busca secund' + [char]0xE1 + 'ria'

New-Item -ItemType Directory -Path $outputDir -Force | Out-Null
$rows = @(Import-Csv -LiteralPath $sourceCsv -Encoding UTF8)
$r3Log = @(Import-Csv -LiteralPath $r3LogCsv -Encoding UTF8)
$r3Pending = @(Import-Csv -LiteralPath $r3PendingCsv -Encoding UTF8)
$processedIds = @($r3Log | ForEach-Object { [string]$_.ID_Unico })
$processedIds += @($r3Pending | ForEach-Object { [string]$_.ID_Unico })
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
Add-Result 'BR-EMB-0204' '33.067.745/0099-30' 'ERICSSON TELECOMUNICACOES S.A.' 'https://inatel.br/iot-cidades/documents/2019-conv-inatel-ericsson-tim-11-02-202.pdf#page=1 ; https://cnpj.biz/33067745009930' 'Filial de pesquisa e desenvolvimento da Ericsson identificada em Indaiatuba.'
Add-Result 'BR-EMB-0205' '01.108.177/0034-37' 'NOKIA SOLUTIONS AND NETWORKS DO BRASIL TELECOMUNICACOES LTDA.' 'https://www.nokia.com/sites/default/files/2025-08/binding-corporate-rules-for-data-controller_public-version-legal-entities.pdf#page=28 ; https://pesquisa.in.gov.br/imprensa/servlet/INPDFViewer?captchafield=firstAccess&data=08%2F05%2F2023&jornal=515&pagina=7#page=1' 'CNPJ do estabelecimento Nokia em Sao Paulo identificado em documento corporativo e Diario Oficial.'
Add-Result 'BR-EMB-0206' '02.975.504/0001-52' 'HUAWEI DO BRASIL TELECOMUNICACOES LTDA.' 'https://www.prodesp.sp.gov.br/wp-content/uploads/2025/06/PRO.01.7763_SPARKOO.pdf#page=1 ; https://www.huawei.com/br/contact-us' 'CNPJ da Huawei do Brasil em Sao Paulo confirmado em termo da Prodesp e contato institucional.'
Add-Result 'BR-EMB-0207' '05.216.804/0001-46' 'ZTE DO BRASIL INDUSTRIA COMERCIO SERVICOS E PARTICIPACOES LTDA.' 'https://www.gov.br/mme/pt-br/arquivos/do-27-05-2013-s1.pdf/%40%40download/file#page=7 ; https://www.zte.com.cn/global/about/company_overview.html' 'CNPJ da ZTE do Brasil confirmado para a unidade de Hortolandia.'
Add-Result 'BR-EMB-0208' '00.028.666/0001-58' 'CISCO DO BRASIL LTDA' 'https://casadosdados.com.br/solucao/cnpj/cisco-do-brasil-ltda-00028666000158 ; https://www.cisco.com/c/en/us/about/supplier-information/access-non-manufacturing-supplier-connection/existing-supplier-guidelines-information/accounts-payable-information/invoice-payment-latin-america.html' 'CNPJ matriz da Cisco do Brasil em Sao Paulo.'
Add-Result 'BR-EMB-0209' '49.074.412/0001-65' 'NEC LATIN AMERICA S.A.' 'https://diariooficial.prefeitura.sp.gov.br/md_epubli_visualizar.php?EagffJTqfzhWvDs2UsKpzBqtTJjoaX1j61BSK3y30R8Nk10CM3Tmp8r6kHCz8hlRfet3M-TY0Ysj1pGu0iWl6Jgd65iuqZ_xvfTyfYUBECVGWlWP2ShT06UtcHZfAGbwFb=#page=1 ; https://br.nec.com/pt_BR/about/contact/index.html' 'CNPJ ativo da NEC Latin America em Sao Paulo confirmado no Cadesp e site institucional.'
Add-Result 'BR-EMB-0210' '51.775.690/0001-91' 'FURUKAWA ELECTRIC LATAM S.A.' 'https://www.fapex.org.br/Fapex/Harp/sys/web/pub/arquivos/pdf/documentos/licitacoes/tmp664634eb60a5b_t_W69LADAmGM_ailDV3obRacW4wskk1xrIW3uKsSvsX%219Q--.pdf#page=3 ; https://www.furukawaelectric.com/en/company/group/cs_america.html' 'CNPJ corporativo da Furukawa Electric LatAm; a unidade especifica de Sorocaba deve ser confirmada em etapa secundaria.'
Add-Result 'BR-EMB-0211' '02.820.966/0001-09' 'TERACOM TELEMATICA S.A.' 'https://datacom.com.br/pt/lgpd/politica-de-privacidade ; https://datacom.com.br/pt/institucional' 'CNPJ da entidade Datacom confirmado; a sede cadastral fica no Rio Grande do Sul e a unidade SP nao foi individualizada.'
Add-Result 'BR-EMB-0213' '34.776.007/0002-00' 'SIEMENS INFRAESTRUTURA E INDUSTRIA LTDA.' 'https://imprensaoficial.jundiai.sp.gov.br/wp-content/uploads/2025/11/464636b3-cbb8-41d6-930d-d35c0afc9117_Edicao-57XX-XX-11-2025.pdf#page=36 ; https://literature.rockwellautomation.com/idc/groups/literature/documents/br/2800-br001_-pt-p.pdf#page=9' 'CNPJ da unidade Siemens Infraestrutura e Industria em Jundiai.'
Add-Result 'BR-EMB-0214' '33.449.965/0001-15' 'ABB AUTOMACAO LTDA.' 'https://new.abb.com/BR/EMPRESA/BRASIL/UNIDADES ; https://www.escavador.com/diarios/6207569/DOESP/empresarial-atos-empresariais/2026-02-02?page=6' 'CNPJ da ABB Automacao em Sorocaba confirmado em pagina de unidades e documento societario.'
Add-Result 'BR-EMB-0215' '82.743.287/0001-04' 'SCHNEIDER ELECTRIC BRASIL LTDA.' 'https://www.drb-assessoria.com.br/2mve/2Manual-residencial.pdf#page=138' 'CNPJ da Schneider Electric Brasil identificado para a unidade de Guararema.'
Add-Result 'BR-EMB-0216' '46.323.754/0001-83' 'ROCKWELL AUTOMATION DO BRASIL LTDA.' 'https://www.rockwellautomation.com/pt-br/company/about-us.html ; https://maiscnpj.com.br/cnpj/46323754000183-rockwell-automation-do-brasil-ltda' 'CNPJ da Rockwell Automation do Brasil em Sao Paulo.'
Add-Result 'BR-EMB-0217' '43.213.776/0001-00' 'EMERSON PROCESS MANAGEMENT LTDA.' 'https://www.emerson.com/is/content/emerson/en/corporate/shared-assets/documents/br-terms-and-conditions-english-21-09-2016.pdf#page=1 ; https://www.efirma.com.br/empresa/emerson-process-management-ltda' 'CNPJ ativo da Emerson Process Management em Sorocaba.'
Add-Result 'BR-EMB-0218' '53.761.607/0001-50' 'YOKOGAWA AMERICA DO SUL LTDA.' 'https://www.yokogawa.com/br/contact/ ; https://web-material3.yokogawa.com/42/34958/tabs/ISO%2045001%20-%20527.019_21%20-%20Certificado%20Ingl%C3%AAs.pdf#page=1' 'CNPJ da Yokogawa America do Sul em Barueri confirmado em fontes institucionais.'
Add-Result 'BR-EMB-0219' '49.423.619/0001-06' 'ENDRESS + HAUSER CONTROLE E AUTOMACAO LTDA.' 'https://www.br.endress.com/pt/endress-hauser-grupo/Not%C3%ADcias-e-Hist%C3%B3rias/mudanca-endress-hauser-sc-itatiba ; https://www.br.endress.com/pt/fale-conosco' 'CNPJ atual da Endress+Hauser Controle e Automacao em Itatiba.'
Add-Result 'BR-EMB-0220' '57.582.793/0001-11' 'FESTO BRASIL LTDA.' 'https://www.festo.com/br/pt/e/informacao-legal/-id_3741 ; https://suap.ifsp.edu.br/documento_eletronico/conteudo_documento/1141895/' 'CNPJ da Festo Brasil em Sao Paulo confirmado na pagina legal da empresa.'
Add-Result 'BR-EMB-0221' '02.545.405/0001-30' 'SMC AUTOMACAO DO BRASIL LTDA.' 'https://www.saobernardo.sp.gov.br/documents/10181/1230203/NM%2B2273%2Bde%2B30.12.2021%2B-%2BConteu%CC%81do%20Integral.pdf/a61a3c2c-8408-6a72-c7f1-3947f5cbe89a#page=18 ; https://smcbr.com.br/filiais/' 'CNPJ da matriz SMC em Sao Bernardo do Campo confirmado em documento municipal e site da rede.'
Add-Result 'BR-EMB-0222' '68.404.912/0001-62' 'PHOENIX CONTACT INDUSTRIA E COMERCIO LTDA.' 'https://www.phoenixcontact.com/pt-br/impresso ; https://www.phoenixcontact.com/pt-br/empresa' 'CNPJ da Phoenix Contact em Sao Paulo confirmado no expediente legal.'
Add-Result 'BR-EMB-0223' '07.384.827/0001-95' 'WAGO ELETROELETRONICOS LTDA.' 'https://www.tim.pl/api/v1/assets/MDAwMi0wMDAwMS01NzA1Mi8wMDAyLTAwMDAxLTU3MDUyXzcucGRm.pdf#page=1 ; https://casadosdados.com.br/solucao/cnpj/wago-eletroeletronicos-ltda-07384827000195' 'CNPJ da Wago Eletroeletronicos confirmado; a base cadastral atual fica em Jundiai.'
Add-Result 'BR-EMB-0224' '08.219.189/0001-10' 'BECKHOFF AUTOMACAO INDUSTRIAL LTDA.' 'https://www.beckhoff.com/pt-br/company/ ; https://casadosdados.com.br/solucao/cnpj/beckhoff-automacao-industrial-ltda-08219189000110' 'CNPJ da Beckhoff em Santo Andre confirmado no site institucional e cadastro publico.'
Add-Result 'BR-EMB-0225' '02.911.307/0001-70' 'B&R AUTOMACAO INDUSTRIAL LTDA.' 'https://www.br-automation.com/fileadmin/GTC_Brazil_2024-43d2ac6b.pdf#page=1 ; https://casadosdados.com.br/solucao/cnpj/bandr-automacao-industrial-ltda-02911307000170' 'CNPJ da B&R Automacao Industrial em Campinas.'
Add-Result 'BR-EMB-0226' '51.224.830/0001-33' 'OMRON ELETRONICA DO BRASIL LTDA.' 'https://www.omron.com/br/pt/privacidade/ ; https://www.quemcuidaomron.com.br/pdfs/politica-de-privacidade-e-protecao-de-dados.pdf#page=11' 'CNPJ da Omron Eletronica do Brasil em Sao Paulo.'
Add-Result 'BR-EMB-0227' '13.743.249/0001-39' 'KEYENCE BRASIL COMERCIO DE PRODUTOS ELETRONICOS LTDA.' 'https://www.keyence.com.br/about-us/network/local.jsp ; https://guiapj.com.br/consulta-cnpj/13743249000139' 'CNPJ matriz da Keyence Brasil em Sao Paulo confirmado.'
Add-Result 'BR-EMB-0228' '52.702.990/0001-03' 'BALLUFF CONTROLES ELETRICOS LTDA.' 'https://www.balluff.com/pt-br/legal-documents/marca ; https://www.balluff.com/assets/pdf/utilisation-conditions/utilisation-conditions-br.pdf#page=1' 'CNPJ matriz da Balluff confirmado; a unidade logistica posterior em Hortolandia possui filial distinta.'
Add-Result 'BR-EMB-0229' '14.709.866/0001-80' 'TURCK DO BRASIL AUTOMACAO LTDA.' 'https://www.turck.com.br/pt/informacoes-legais-128.php ; https://casadosdados.com.br/solucao/cnpj/turck-do-brasil-automacao-ltda-14709866000180' 'CNPJ da Turck do Brasil em Sao Paulo confirmado em pagina legal e cadastro publico.'
Add-Result 'BR-EMB-0230' '64.126.675/0001-64' 'PEPPERL+FUCHS LTDA.' 'https://files.pepperl-fuchs.com/webcat/navi/productInfo/cert/certb152.pdf?v=20240917184124#page=1 ; https://www.quotepf.com/br/ondecomprar/' 'CNPJ da Pepperl+Fuchs confirmado em certificado e pagina de localizacao em Sao Bernardo do Campo.'
Add-Result 'BR-EMB-0231' '02.263.430/0001-21' 'IFM ELECTRONIC LTDA.' 'https://www.ifm.com/locations/br ; https://www.klooks.com.br/empresas/cnpj/02263430000121-ifm-electronic-ltda' 'CNPJ matriz da ifm electronic em Sao Paulo; a empresa tambem possui centro logistico em Santa Catarina.'
Add-Result 'BR-EMB-0232' '00.769.222/0001-73' 'SICK SOLUCAO EM SENSORES LTDA.' 'https://www.sick.com/br/pt/declaracao-de-privacidade-sick/w/dataprotection ; https://casadosdados.com.br/solucao/cnpj/sick-solucao-em-sensores-ltda-00769222000173' 'CNPJ matriz da SICK em Sao Paulo confirmado em fonte institucional e cadastro publico.'
Add-Result 'BR-EMB-0233' '02.469.056/0001-15' 'PILZ DO BRASIL SISTEMAS ELETRONICOS DE SEGURANCA E AUTOMACAO INDUSTRIAL LTDA.' 'https://cnpjcheck.com.br/empresa/pdf/02469056000115#page=1 ; https://www.pilz.com/pt-BR/company/purchase' 'CNPJ da Pilz do Brasil confirmado; o endereco cadastral atual fica em Indaiatuba.'
Add-Result 'BR-EMB-0234' '88.176.995/0002-78' 'NOVUS PRODUTOS ELETRONICOS LTDA.' 'https://casadosdados.com.br/solucao/cnpj/novus-produtos-eletronicos-ltda-88176995000278 ; https://www.reclameaqui.com.br/empresa/novus-produtos-eletronicos/sobre/' 'Filial de Sao Paulo da Novus Produtos Eletronicos identificada.'
Add-Result 'BR-EMB-0235' '92.859.974/0005-77' 'ALTUS SISTEMAS DE AUTOMACAO S.A.' 'https://www.altus.com.br/wp-content/uploads/2025/03/condicoes-gerais-de-fornecimento.pdf#page=3 ; https://www.efirma.com.br/empresa/altus-sistemas-automacao-sa-sao-paulo' 'Filial de Sao Paulo da Altus identificada no documento de condicoes gerais.'
Add-Result 'BR-EMB-0236' '05.156.224/0002-91' 'COELMATIC S.A.' 'https://www.coel.com.br/fale-conosco/ ; https://www.guiaavacr.com.br/coel/' 'Correspondencia para Coelmatic/Coel Controles Eletricos; CNPJ de filial em Sao Paulo.'
Add-Result 'BR-EMB-0240' '84.584.994/0007-16' 'WEG EQUIPAMENTOS ELETRICOS S.A.' 'https://mediador.trabalho.gov.br/sistemas/mediador/imagemAnexo/MR031740_20252025_06_05T15_55_12.pdf#page=1 ; https://www.weg.net/institutional/BR/pt/contact' 'Estabelecimento WEG identificado em Sertaozinho em acordo coletivo.'
Add-Result 'BR-EMB-0241' '46.761.730/0001-06' 'SMAR EQUIPAMENTOS INDUSTRIAIS LTDA MASSA FALIDA' 'https://www.smar.com.br/public/img/produtos/arquivos/tt383mp.pdf#page=47 ; https://jucaradar.com/empresas/cnpj/smar-equipamentos-industriais-ltda-massa-falida-46761730000106/' 'CNPJ da Smar Equipamentos Industriais em Sertaozinho confirmado em manual e cadastro publico.'
Add-Result 'BR-EMB-0242' '47.038.294/0001-04' 'RENK ZANINI EQUIPAMENTOS INDUSTRIAIS LTDA.' 'https://sassof.sp.gov.br/wp-content/uploads/2023/11/SASSOF_-_Pregao_Presencial_N.o_001-2022_-_Parte_6.pdf#page=7 ; https://www.jusbrasil.com.br/nome/zanini-renk/cnpj-cYSJQ5aJ9b' 'CNPJ da Renk Zanini em Cravinhos confirmado em documento de empresa e cadastro publico.'
Add-Result 'BR-EMB-0243' '00.965.449/0001-94' 'GASCAT INDUSTRIA E COMERCIO LTDA.' 'https://algas.com.br/wp-content/uploads/2025/09/HABILITACAO-GASCAT-2.pdf#page=21 ; https://www.gascat.com.br/contato' 'CNPJ da Gascat em Indaiatuba confirmado em documento da JUCESP e site institucional.'
Add-Result 'BR-EMB-0244' '34.213.025/0001-95' 'FLUXO SOLUCOES INTEGRADAS LTDA.' 'https://basedeconhecimento.cgu.gov.br/server/api/core/bitstreams/a64f752c-5cc4-4120-abaa-b5c99116293b/content#page=1 ; https://www.cgu.gov.br/' 'CNPJ da Fluxo Solucoes Integradas confirmado em nota tecnica da CGU.'
Add-Result 'BR-EMB-0247' '60.882.719/0006-30' 'ITRON SOLUCOES PARA ENERGIA E AGUA LTDA.' 'https://algas.com.br/wp-content/uploads/2018/12/HABILITACAO-ITRON.pdf#page=12 ; https://www.itron.com/br' 'Filial da Itron em Americana identificada em protocolo societario.'
Add-Result 'BR-EMB-0250' '07.143.006/0001-67' 'WAY2 TECHNOLOGY LTDA.' 'https://conteudo.way2.com.br/politica-de-privacidade ; https://programathor.com.br/companies/3955' 'CNPJ da Way2 Technology confirmado em politica de privacidade e perfil empresarial.'
Add-Result 'BR-EMB-0251' '60.891.033/0001-09' 'KRON INSTRUMENTOS ELETRICOS LTDA.' 'https://conecta.onip.org.br/guias/19 ; https://kron.com.br/onde-comprar/' 'CNPJ da Kron Instrumentos Eletricos em Sao Paulo confirmado em guia empresarial.'
Add-Result 'BR-EMB-0253' '87.723.474/0001-40' 'IMS SOLUCOES EM ENERGIA LTDA.' 'https://ims.ind.br/ ; https://ims.ind.br/' 'CNPJ da IMS Power Quality confirmado no site institucional; a empresa informa filial de servicos em Sao Paulo.'
Add-Result 'BR-EMB-0254' '53.775.862/0001-52' 'INSTRUTHERM INSTRUMENTOS DE MEDICAO LTDA.' 'https://www.instrutherm.com.br/home-left ; https://www.instrutherm.com.br/procedimento-envio' 'CNPJ da Instrutherm confirmado no site institucional em Sao Paulo.'
Add-Result 'BR-EMB-0255' '10.719.113/0001-03' 'MINIPA DO BRASIL LTDA.' 'https://www.jusbrasil.com.br/nome/minipa/cnpj-2aJR_w1-EoK ; https://www.minipa.com.br/' 'CNPJ da Minipa do Brasil em Sao Paulo identificado em fonte cadastral.'
Add-Result 'BR-EMB-0256' '43.823.525/0001-30' 'HK FERRAMENTAS IMPORTACAO E EXPORTACAO LTDA.' 'https://www.econodata.com.br/consulta-empresa/43823525000210-hk-ferramentas-importacao-e-exportacao-ltda ; https://www.hikariferramentas.com.br/' 'CNPJ matriz associado a Hikari Ferramentas; a marca possui filial distinta.'
Add-Result 'BR-EMB-0257' '58.877.465/0001-05' 'SYSPAC ELETRONICA LTDA.' 'https://www.syspac.com.br/ ; https://device.report/m/57c776bc1c9d3f7194becd6ae974cefd357dc33b28cd9240d39b21cc1f35a739' 'CNPJ da Syspac confirmado em site institucional e certificado de conformidade.'

$pendingNotes = @{
    'BR-EMB-0238' = 'Ageon: fontes confirmam a empresa, mas localizam a sede em Palhoca/SC; nao foi confirmado CNPJ seguro para a unidade SP indicada.'
    'BR-EMB-0246' = 'Landis+Gyr: foi localizado CNPJ da entidade em Curitiba, mas nao foi confirmada unidade juridica correspondente em Barueri.'
    'BR-EMB-0248' = 'Elster/Honeywell: foram encontradas entidades distintas e localidades diferentes; nao foi escolhido um unico CNPJ para o registro composto.'
    'BR-EMB-0249' = 'Elo Sistemas Eletronicos: a unidade de Sao Paulo encontrada aparece inativa; a unidade ativa localizada fica em outra cidade.'
    'BR-EMB-0252' = 'Embrasul: a entidade encontrada tem sede em Porto Alegre e nao foi confirmada unidade SP correspondente.'
}

$roundLog = foreach ($row in $next) {
    $id = [string]$row.ID_Unico
    if ($results.ContainsKey($id)) {
        $hit = $results[$id]
        [pscustomobject]@{
            Rodada = 4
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
            Rodada = 4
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
        $row.Origem_Dados = Add-Token ([string]$row.Origem_Dados) 'Codex_CNPJ_R4'
        $row.Etapa_Pesquisa = Add-Token ([string]$row.Etapa_Pesquisa) 'CNPJ Codex R4'
        $oldQty = 0
        if ([int]::TryParse([string]$row.Qtd_Fontes, [ref]$oldQty)) { $row.Qtd_Fontes = [string]($oldQty + 1) }
    }
    elseif ($pendingNotes.ContainsKey($id)) {
        $row.Etapa_Pesquisa = Add-Token ([string]$row.Etapa_Pesquisa) $pendingStatus
        $row.Origem_Dados = Add-Token ([string]$row.Origem_Dados) 'Codex_CNPJ_R4_PENDENTE'
    }
}

$rows | Export-Csv -LiteralPath $outputCsv -NoTypeInformation -Encoding UTF8
$roundLog | Export-Csv -LiteralPath $logCsv -NoTypeInformation -Encoding UTF8

$allPending = @($r3Pending)
foreach ($item in ($roundLog | Where-Object { [string]$_.Status -eq $pendingStatus })) {
    $allPending += [pscustomobject]@{
        Rodada_Origem = 4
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
