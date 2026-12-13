$ErrorActionPreference = 'Stop'

$sourceCsv = 'C:\Users\Matheus Grossi\Downloads\base_unica_embarcados_brasil_v5_codex.csv'
$outputDir = Join-Path (Get-Location) 'outputs\rodada_01_2026-12-12'
$outputCsv = Join-Path $outputDir 'base_unica_embarcados_brasil_v5_codex_r01.csv'
$logCsv = Join-Path $outputDir 'rodada_01_cnpj_log.csv'

New-Item -ItemType Directory -Path $outputDir -Force | Out-Null
$rows = Import-Csv -LiteralPath $sourceCsv -Encoding UTF8
$missing = @($rows | Where-Object { [string]::IsNullOrWhiteSpace([string]$_.CNPJ) } | Select-Object -First 50)

$results = @{}
function Add-Result([string]$id, [string]$cnpj, [string]$razao, [string]$sourceUrl) {
    $results[$id] = [pscustomobject]@{
        CNPJ = $cnpj
        Razao = $razao
        Fonte = $sourceUrl
    }
}

Add-Result 'BR-EMB-0011' '29.958.609/0001-50' 'NIDEC GLOBAL APPLIANCE BRASIL LTDA' 'https://www.embraco.com/wp-content/uploads/2020/01/general-conditios-of-supply.pdf'
Add-Result 'BR-EMB-0021' '55.962.369/0014-91' 'AGCO DO BRASIL SOLUCOES AGRICOLAS LTDA.' 'https://www.solutudo.com.br/empresas/rs/canoas/maquinas-agricolas/agco-do-brasil-solucoes-agricolas-ltda-5989000'
Add-Result 'BR-EMB-0027' '00.763.047/0001-07' 'TCA TECNOLOGIA EM COMPONENTES AUTOMOTIVOS S/A' 'https://www.infoville.com.br/cnpj/00763047000107'
Add-Result 'BR-EMB-0028' '00.205.097/0001-79' 'EUROCABLE BRASIL IMPORTACAO E EXPORTACAO LTDA' 'https://casadosdados.com.br/solucao/cnpj/eurocable-brasil-importacao-e-exportacao-ltda-00205097000179'
Add-Result 'BR-EMB-0033' '03.549.807/0001-76' 'PADTEC S.A.' 'https://www.padtec.com.br/en/support/rma/'
Add-Result 'BR-EMB-0041' '89.850.341/0012-12' 'GRENDENE S.A.' 'https://cnpjaberto.com.br/cnpj/89850341001212'
Add-Result 'BR-EMB-0042' '01.763.720/0001-71' 'VENTISOL INDUSTRIA E COMERCIO S.A.' 'https://www.ventisol.com.br/empresa'
Add-Result 'BR-EMB-0044' '29.999.813/0001-19' 'T&D SUSTENTAVEL COMERCIO E INSTALACOES LTDA' 'https://estagio.uff.br/td-sustentavel-comercio-e-instalacoes-ltda'
Add-Result 'BR-EMB-0045' '05.662.773/0001-57' 'PIXEON MEDICAL SYSTEMS S.A. COMERCIO E DESENVOLVIMENTO DE SOFTWARE' 'https://www.acate.com.br/wp-content/uploads/2024/10/ATESTADO-DE-EXCLUSIVIDADE-PIXEON-MEDICAL-SYSTEMS-S.-A.-COMERCIO-E-DESENVOLVIMENTO-DE-SOFTWARE.pdf'
Add-Result 'BR-EMB-0046' '40.281.347/0001-74' 'AUTOTRAC COMERCIO E TELECOMUNICACOES S.A.' 'https://www.autotrac.com.br/mkt/seja-um-concessionario/'
Add-Result 'BR-EMB-0047' '03.112.879/0001-51' 'SASCAR TECNOLOGIA E SEGURANCA AUTOMOTIVA S.A.' 'https://go.connectedfleet.michelin.com/pt-br/lp-brasil/brand-sascar'
Add-Result 'BR-EMB-0048' '11.008.806/0001-42' 'SIGHRA TECNOLOGIA EM RASTREAMENTO LTDA' 'https://www.efirma.com.br/empresa/sighra-tecnologia-rastreamento-ltda'
Add-Result 'BR-EMB-0049' '07.409.720/0001-54' '3 SIL SOLUCOES INTEGRADAS EM LOGISTICAS DE FROTAS AUTOMOTIVAS LTDA' 'https://www.3stecnologia.com.br/contato.html'
Add-Result 'BR-EMB-0050' '04.163.433/0001-19' 'ICATEL-TELEMATICA SERVICOS E COMERCIO LTDA.' 'https://www.anatel.gov.br/Portal/verificaDocumentos/documento.asp?documentoPath=349604.pdf&filtro=1&numeroPublicacao=349604&pub=original'
Add-Result 'BR-EMB-0051' '03.775.069/0021-29' 'SERVICO NACIONAL DE APRENDIZAGEM INDUSTRIAL - SENAI' 'https://www.gov.br/anp/pt-br/composicao/diretoria-colegiada/reunioes-da-diretoria-colegiada/decisoes-em-circuito-deliberativo/pas/2024/217-circuitos-deliberativos.pdf'
Add-Result 'BR-EMB-0053' '84.429.695/0001-11' 'WEG S.A.' 'https://www.rad.cvm.gov.br/ENETCONSULTA/frmDownloadDocumento.aspx?CodigoInstituicao=1&Tela=99&descTipo=IPE&numProtocolo=1427657&numSequencia=952369&numVersao=1'
Add-Result 'BR-EMB-0054' '84.429.695/0001-11' 'WEG S.A.' 'https://www.rad.cvm.gov.br/ENETCONSULTA/frmDownloadDocumento.aspx?CodigoInstituicao=1&Tela=99&descTipo=IPE&numProtocolo=1427657&numSequencia=952369&numVersao=1'
Add-Result 'BR-EMB-0055' '84.429.695/0001-11' 'WEG S.A.' 'https://www.rad.cvm.gov.br/ENETCONSULTA/frmDownloadDocumento.aspx?CodigoInstituicao=1&Tela=99&descTipo=IPE&numProtocolo=1427657&numSequencia=952369&numVersao=1'
Add-Result 'BR-EMB-0058' '04.629.488/0001-71' 'KHRONOS SEGURANCA PRIVADA LTDA.' 'https://contratos.comprasnet.gov.br/gescon/consulta/download-arquivo-contrato/724415'
Add-Result 'BR-EMB-0059' '05.653.764/0001-08' 'NICE BRASIL INDUSTRIA E COMERCIO DE ELETRONICOS E AUTOMACAO LTDA' 'https://pesquisa.in.gov.br/imprensa/servlet/INPDFViewer?captchafield=firstAccess&data=04/12/2020&jornal=515&pagina=61'
Add-Result 'BR-EMB-0060' '92.791.243/0002-94' 'CELULOSE IRANI S.A.' 'https://consultacnpj.org/cnpj/92791243000294/celulose-irani-sa.html'
Add-Result 'BR-EMB-0061' '29.958.609/0001-50' 'NIDEC GLOBAL APPLIANCE BRASIL LTDA' 'https://www.embraco.com/wp-content/uploads/2020/01/general-conditios-of-supply.pdf'
Add-Result 'BR-EMB-0062' '59.105.999/0057-30' 'WHIRLPOOL S.A.' 'https://casadosdados.com.br/solucao/cnpj/whirlpool-sa-59105999005730'
Add-Result 'BR-EMB-0063' '23.635.798/0001-43' 'SCHULZ COMPRESSORES LTDA' 'https://www.schulz.com.br/pt_BR/politica-de-privacidade'
Add-Result 'BR-EMB-0064' '84.683.374/0003-00' 'TUPY S.A.' 'https://api.mziq.com/mzfilemanager/v2/d/5ab6a371-dd2f-452a-b6b2-22c97ed0abbb/3c7ea8ff-9e6e-561b-3305-8cb37c80b4d2?origin=2'
Add-Result 'BR-EMB-0065' '01.533.865/0001-86' 'HAHNTEL LTDA' 'https://casadosdados.com.br/solucao/cnpj/hahntel-ltda-01533865000186'
Add-Result 'BR-EMB-0066' '65.047.250/0001-22' 'AKAER ENGENHARIA S.A.' 'https://servicos.sjc.sp.gov.br/downloads/espo628.pdf'
Add-Result 'BR-EMB-0068' '97.544.713/0001-58' 'QUATENUS - SISTEMAS INTELIGENTES DE LOCALIZACAO GLOBAL LTDA' 'https://qbm01.quatenus-system.com.br/'
Add-Result 'BR-EMB-0069' '80.680.093/0001-81' 'SENIOR SISTEMAS S.A.' 'https://d2nytdlptrqhdi.cloudfront.net/wp-content/uploads/2026/05/18152312/Politica-de-Privacidade_14052026_VF.pdf'
Add-Result 'BR-EMB-0070' '82.643.537/0001-34' 'ELECTRO ACO ALTONA S.A.' 'https://www.altona.com.br/br/termos-de-uso/'
Add-Result 'BR-EMB-0071' '79.379.491/0001-83' 'HAVAN S.A.' 'https://portal.doe.sea.sc.gov.br/repositorio/2022/20220412/Jornal/2878.pdf'
Add-Result 'BR-EMB-0072' '57.006.264/0001-70' 'ZEN S.A. INDUSTRIA METALURGICA' 'https://portal.jfsc.jus.br/novo_portal/conteudo/mostraConteudoArquivo.php?idValorCampoMateria=1909'
Add-Result 'BR-EMB-0073' '14.759.173/0001-00' 'WEG-CESTARI INDUSTRIA DE REDUTORES E MOTORREDUTORES S/A' 'https://static.weg.net/medias/h44/he8/WEG_Global_Corporate_Data_2021.pdf'
Add-Result 'BR-EMB-0076' '85.117.687/0001-00' 'REASON TECNOLOGIA S.A.' 'https://www.escavador.com/diarios/6208687/DOU/secao-1/2026-02-03?page=6'
Add-Result 'BR-EMB-0078' '78.626.363/0001-24' 'FUNDACAO CENTROS DE REFERENCIA EM TECNOLOGIAS INOVADORAS' 'https://certi.org.br/institucional/'
Add-Result 'BR-EMB-0079' '03.774.688/0054-67' 'SERVICO NACIONAL DE APRENDIZAGEM INDUSTRIAL - SENAI' 'https://transparencia.fiesc.com.br/media/documentos/1_-_Edital_PP_005-19_-_Jardinagem_Fiesc-SESI-SENAI_Diversas_Regi%C3%B5es1.pdf'
Add-Result 'BR-EMB-0080' '83.899.526/0001-82' 'UNIVERSIDADE FEDERAL DE SANTA CATARINA' 'https://abmes.org.br/arquivos/documentos/Ap_Jean%2520Martina_UFSC.pdf'
Add-Result 'BR-EMB-0081' '83.472.803/0001-76' 'DIGITRO TECNOLOGIA S.A.' 'https://portal.crea-sc.org.br/wp-content/uploads/2024/07/Para-Publicacao-Site-DIGITRO.pdf'
Add-Result 'BR-EMB-0083' '85.236.743/0001-18' 'AUDACES AUTOMACAO E INFORMATICA INDUSTRIAL LTDA' 'https://store.audaces.com/contact'
Add-Result 'BR-EMB-0084' '03.813.865/0001-65' 'NEXXERA TECNOLOGIA E SERVICOS S.A.' 'https://www.sertras.com/v3/wp-content/uploads/formidable/65/03813865000165-Inscricao-Municipal-08-08-2022.pdf'
Add-Result 'BR-EMB-0085' '10.903.643/0001-07' 'INVOLVES SOLUCOES TECNOLOGICAS S.A.' 'https://involves.com/pt-br/politica-de-privacidade/'
Add-Result 'BR-EMB-0086' '04.394.546/0001-25' 'AGRINESS SISTEMAS E TECNOLOGIAS DE INFORMACAO S.A.' 'https://centraldebalancos.estaleiro.serpro.gov.br/centralbalancos/servicesapi/api/Demonstracao/pdf/204039'
Add-Result 'BR-EMB-0089' '08.823.013/0001-72' 'PUMATRONIX EQUIPAMENTOS ELETRONICOS LTDA' 'https://registro.inmetro.gov.br/consulta/detalhe.aspx?NumeroRegistro=009848%2F2019&pag=1'

$pendingNotes = @{
    'BR-EMB-0019' = 'Registro composto Foxconn / GBR; as fontes apontam entidades jurídicas distintas.'
    'BR-EMB-0026' = 'Não houve correspondência pública suficientemente segura para Protelec Eletrônica em Caxias do Sul.'
    'BR-EMB-0036' = 'Registro composto Bionext / Magnamed; as fontes apontam entidades e sedes distintas.'
    'BR-EMB-0043' = 'Registro composto Surya / Solis Tecnologia; identidade jurídica não confirmada.'
    'BR-EMB-0067' = 'Registro composto Enersonic / TekSea; há CNPJs distintos para as duas entidades.'
    'BR-EMB-0087' = 'Fênix encontrada com CNPJ em Santa Rita do Sapucaí/MG, incompatível com a unidade de São José/SC.'
    'BR-EMB-0088' = 'Axxon / Controle de Acesso não teve identidade jurídica confirmada na unidade de Florianópolis.'
}

$roundLog = foreach ($row in $missing) {
    $id = [string]$row.ID_Unico
    if ($results.ContainsKey($id)) {
        $hit = $results[$id]
        [pscustomobject]@{
            Rodada = 1
            ID_Unico = $id
            Empresa = $row.Empresa
            UF = $row.UF
            Cidade_Sede = $row.Cidade_Sede
            Status = 'Preenchido'
            CNPJ = $hit.CNPJ
            Razao_Social_Encontrada = $hit.Razao
            Fonte = $hit.Fonte
            Observacao = 'Correspondência pública localizada; manter revisão de identidade para registros compostos.'
        }
    }
    else {
        [pscustomobject]@{
            Rodada = 1
            ID_Unico = $id
            Empresa = $row.Empresa
            UF = $row.UF
            Cidade_Sede = $row.Cidade_Sede
            Status = 'Pendente'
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
        if (-not ([string]$row.Fontes).Contains($hit.Fonte)) { $row.Fontes = (([string]$row.Fontes).TrimEnd() + ' ; ' + $hit.Fonte).TrimStart(' ;') }
        if (-not ([string]$row.Origem_Dados).Contains('Codex_CNPJ_R1')) { $row.Origem_Dados = (([string]$row.Origem_Dados).TrimEnd() + ' + Codex_CNPJ_R1').TrimStart(' +') }
        if (-not ([string]$row.Etapa_Pesquisa).Contains('CNPJ Codex R1')) { $row.Etapa_Pesquisa = (([string]$row.Etapa_Pesquisa).TrimEnd() + ' + CNPJ Codex R1').TrimStart(' +') }
        $oldQty = 0
        if ([int]::TryParse([string]$row.Qtd_Fontes, [ref]$oldQty)) { $row.Qtd_Fontes = [string]($oldQty + 1) }
    }
}

$rows | Export-Csv -LiteralPath $outputCsv -NoTypeInformation -Encoding UTF8
$roundLog | Export-Csv -LiteralPath $logCsv -NoTypeInformation -Encoding UTF8

"Output: $outputCsv"
"Log: $logCsv"
"Round rows: $($missing.Count)"
"Filled: $(($roundLog | Where-Object Status -eq 'Preenchido').Count)"
"Pending: $(($roundLog | Where-Object Status -eq 'Pendente').Count)"
