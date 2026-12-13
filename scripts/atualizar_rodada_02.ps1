$ErrorActionPreference = 'Stop'

$sourceCsv = Join-Path (Get-Location) 'outputs\rodada_01_2026-12-12\base_unica_embarcados_brasil_v5_codex_r01.csv'
$r1LogCsv = Join-Path (Get-Location) 'outputs\rodada_01_2026-12-12\rodada_01_cnpj_log.csv'
$outputDir = Join-Path (Get-Location) 'outputs\rodada_02_2026-12-12'
$outputCsv = Join-Path $outputDir 'base_unica_embarcados_brasil_v5_codex_r02.csv'
$logCsv = Join-Path $outputDir 'rodada_02_cnpj_log.csv'
$pendingCsv = Join-Path $outputDir 'pendentes_busca_secundaria.csv'
$pendingStatus = 'Pendente ' + [char]0x2014 + ' busca secund' + [char]0xE1 + 'ria'

New-Item -ItemType Directory -Path $outputDir -Force | Out-Null
$rows = @(Import-Csv -LiteralPath $sourceCsv -Encoding UTF8)
$r1Log = @(Import-Csv -LiteralPath $r1LogCsv -Encoding UTF8)
$r1Ids = @($r1Log | ForEach-Object { [string]$_.ID_Unico })
$next = @($rows | Where-Object {
    [string]::IsNullOrWhiteSpace([string]$_.CNPJ) -and $r1Ids -notcontains [string]$_.ID_Unico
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
Add-Result 'BR-EMB-0092' '75.339.051/0001-41' 'DOCOL INDUSTRIA E COMERCIO LTDA' 'https://www.joinville.sc.gov.br/wp-content/uploads/2025/04/Protocolo-93452025-EIV-LD-138kV-SE-Docol-SE-Pirabeiraba.pdf#page=87' 'CNPJ da Docol confirmado em fonte municipal e documentação de produto.'
Add-Result 'BR-EMB-0093' '07.019.308/0001-28' 'BRITANIA ELETRONICOS S.A.' 'https://www.radardatelecom.com/inmetro/registro/003904-2026 ; https://suporte.philco.com.br/sfsites/c/sfc/servlet.shepherd/document/download/0692T00000Hb8xfQAB#page=13' 'Grupo Britânia/Philco possui mais de uma entidade; foi usada a entidade eletrônica identificada em Joinville.'
Add-Result 'BR-EMB-0094' '84.709.955/0001-02' 'CIA INDUSTRIAL H. CARLOS SCHNEIDER' 'https://loja.ciser.com.br/termsAndConditions ; https://www.ciser.com.br/politica-de-cookies' 'CNPJ matriz da Ciser confirmado em fonte institucional.'
Add-Result 'BR-EMB-0095' '00.882.430/0001-84' 'BMW DO BRASIL LTDA' 'https://www.bmwgroup-werke.com/araquari/pt.html ; https://www.abdi.com.br/wp-content/uploads/2024/03/Acordo-de-Cooperacao-Tecnica-no-001-2020.pdf#page=1' 'Foi usada a matriz da BMW do Brasil localizada em Araquari; existem filiais históricas no complexo.'
Add-Result 'BR-EMB-0096' '59.275.792/0020-12' 'GENERAL MOTORS DO BRASIL LTDA' 'https://wwwold.joinville.sc.gov.br/public/portaladm/pdf/jornal/63f7d4a6a8f18fe197f01be73d7401a8.pdf#page=183' 'Filial da GM identificada no estabelecimento de Joinville.'
Add-Result 'BR-EMB-0098' '62.032.180/0007-36' 'HYDRA CORONA SISTEMAS DE AQUECIMENTO DE AGUA LTDA' 'https://www.solutudo.com.br/empresas/sc/tubarao/industrias/dexco-hydra-corona-sistemas-de-aquecimento-de-agua-ltda-12463233 ; https://blog.eletrolar.com.br/manuais/Manual%20104336.pdf#page=1' 'Entidade atual da marca Hydra em Tubarão; manual histórico registra CNPJ anterior da operação Duratex.'
Add-Result 'BR-EMB-0099' '02.921.346/0001-58' 'ANJO QUIMICA DO BRASIL LTDA' 'https://www.anjo.com.br/unidades ; https://www.anjo.com.br/documentos/download/ZmlsZXMvZmlsZXMvcHJvZHV0b3MvYXJxdWl2b180NDUwLnBkZg%3D%3D#page=3' 'CNPJ matriz da Anjo confirmado em fonte institucional.'
Add-Result 'BR-EMB-0100' '08.944.802/0001-61' 'MOHAWK REVESTIMENTOS CRICIUMA LTDA' 'https://portal.doe.sea.sc.gov.br/repositorio/2025/20250723/Jornal/22560.pdf#page=77 ; https://ccb.org.br/site/wp-content/uploads/2025/07/Relatorio_053_2025.pdf#page=67' 'Entidade atual da operação Eliane/Mohawk em Criciúma.'
Add-Result 'BR-EMB-0101' '83.261.420/0001-59' 'BISTEK SUPERMERCADOS LTDA' 'https://aenove.com.br/associados/ ; https://jucaradar.com/empresas/cnpj/bistek-supermercados-ltda-83261420000159/' 'CNPJ matriz do Bistek confirmado em Nova Veneza.'
Add-Result 'BR-EMB-0102' '85.782.878/0001-89' 'PAMPLONA ALIMENTOS S.A.' 'https://www.pamplona.com.br/_v/file/ada2dbe1-6987-4a7a-ad6e-9c9a55300ae0/Publicacao-Legal.pdf#page=1 ; https://www.pamplonaalimentossa.com/contact-us/' 'Correspondência usada para a entidade Pamplona em Rio do Sul.'
Add-Result 'BR-EMB-0105' '01.715.975/0001-69' 'INSTITUTO DE TECNOLOGIA PARA O DESENVOLVIMENTO' 'https://mapaosc.ipea.gov.br/detalhar/673249 ; https://storage2.assembleia.leg.br/file/public-media/transparencia/licitacoes/2025/AAs2XSPzNwNI1KVRDSIQxQeoPzPCcN9r.pdf#page=123' 'CNPJ do Instituto Lactec confirmado.'
Add-Result 'BR-EMB-0106' '68.644.715/0001-10' 'CENTRO INTERNACIONAL DE TECNOLOGIA DE SOFTWARE CITS' 'https://www.cits.br/cits/ ; https://senge2.325web.com/wp-content/uploads/2019/10/CITS.pdf#page=4' 'CNPJ do CITS confirmado em Curitiba.'
Add-Result 'BR-EMB-0108' '82.373.077/0015-77' 'TOTVS LARGE ENTERPRISE TECNOLOGIA S.A.' 'https://apicatalog.mziq.com/filemanager/v2/d/d3be5d49-62e7-4def-a3e1-ab25ff09f153/98b5ff25-243c-e5b1-aa0a-4a4c183929b9#page=1 ; https://www.econodata.com.br/consulta-empresa/82373077001577-totvs-large-enterprise-tecnologia-sa' 'Estabelecimento atual da operação TOTVS/Bematech em Curitiba; a marca Bematech também aparece em registros legados.'
Add-Result 'BR-EMB-0109' '51.775.690/0001-91' 'FURUKAWA ELECTRIC LATAM S.A.' 'https://www.fapex.org.br/Fapex/Harp/sys/web/pub/arquivos/pdf/documentos/licitacoes/tmp664634eb60a5b_t_W69LADAmGM_ailDV3obRacW4wskk1xrIW3uKsSvsX%219Q--.pdf#page=3 ; https://www.furukawaelectric.com/en/company/group/cs_america.html' 'CNPJ da Furukawa Electric LatAm confirmado em Curitiba.'
Add-Result 'BR-EMB-0110' '44.013.159/0012-79' 'SIEMENS ENERGY BRASIL LTDA.' 'https://pesquisa.in.gov.br/imprensa/servlet/INPDFViewer?captchafield=firstAccess&data=21%2F09%2F2005&jornal=1&pagina=79#page=1 ; https://www.receita.fazenda.pr.gov.br/' 'CNPJ histórico da unidade Siemens em Curitiba; a razão social foi normalizada para a operação atual do grupo.'
Add-Result 'BR-EMB-0111' '45.990.181/0012-31' 'ROBERT BOSCH LTDA' 'https://www.gov.br/mdic/pt-br/images/REPOSITORIO/sdci/Rota_2030/PPP/UTFPRa_-a_Fomentoa_aa_PDIa_ea_Empreendedorismo.pdf#page=108 ; https://www.bosch.com.br/nossa-empresa/bosch-no-brasil/curitiba/' 'Filial Bosch identificada em Curitiba.'
Add-Result 'BR-EMB-0112' '43.999.424/0001-14' 'VOLVO DO BRASIL VEICULOS LTDA' 'https://portal-api.sinir.gov.br/wp-content/uploads/2025/09/RELATORIO_GREEN_ELETRON_EEE_2023_02.04.25.pdf#page=103 ; https://jucaradar.com/empresas/cnpj/volvo-do-brasil-veiculos-ltda-43999424000114/' 'CNPJ matriz da Volvo do Brasil em Curitiba.'
Add-Result 'BR-EMB-0113' '00.913.443/0001-73' 'RENAULT DO BRASIL LTDA' 'https://www.novafatima.pr.gov.br/public/admin/globalarq/licitacao/arquivo/c430781230fb4a7caea69a998f5018ee.pdf#page=18' 'CNPJ da Renault do Brasil confirmado em São José dos Pinhais.'
Add-Result 'BR-EMB-0114' '59.104.422/0103-84' 'VOLKSWAGEN DO BRASIL INDUSTRIA DE VEICULOS AUTOMOTORES LTDA' 'https://www.nsb.pr.gov.br/iacontrol_uploads/ ; https://www.vw.com.br/pt/volkswagen/volkswagen-do-brasil.html' 'Foi usada a entidade Volkswagen do estabelecimento de São José dos Pinhais; Audi possui CNPJ separado no mesmo complexo.'
Add-Result 'BR-EMB-0115' '01.844.555/0023-98' 'CNH INDUSTRIAL BRASIL LTDA' 'https://newholland.com.br/conecta/termos.html ; https://www.mercedes.pr.gov.br/arquivos/licitacoes/2025/03/HABILITACAO_PREGAO_13_2025.pdf#page=52' 'Filial/estabelecimento da CNH Industrial em Curitiba.'
Add-Result 'BR-EMB-0118' '81.054.900/0001-13' 'CONSILUX TECNOLOGIA LTDA' 'https://registro.inmetro.gov.br/consulta/detalhe.aspx?NumeroRegistro=006306%2F2017&pag=2 ; https://www.detran.ms.gov.br/wp-content/uploads/2024/05/Auto-Declaracao-4100062.pdf#page=2' 'CNPJ da Consilux confirmado em Curitiba.'
Add-Result 'BR-EMB-0121' '18.434.112/0001-16' 'EXATI TECNOLOGIA E DESENVOLVIMENTO LTDA' 'https://www.transparencia.curitiba.pr.gov.br/sgp/contratodetalhe.aspx?e=971&n=24106&o=10&s=1 ; https://exati.com/pt-br/contato' 'CNPJ da Exati confirmado em Curitiba.'
Add-Result 'BR-EMB-0122' '10.788.616/0001-22' 'AURO SOLUCOES TECNOLOGICAS INDUSTRIA E COMERCIO DE EQUIPAMENTOS LTDA' 'https://aurotecnologia.com.br/contato/ ; https://www.efirma.com.br/empresas/pr/curitiba/industria-eletroeletronica/auro-tecnologia-alto-gloria' 'CNPJ da Auro confirmado em Curitiba.'
Add-Result 'BR-EMB-0124' '01.245.055/0001-24' 'HENRY EQUIPAMENTOS ELETRONICOS E SISTEMAS LTDA' 'https://henry.com.br/fale-conosco/ ; https://ilhota.sc.gov.br/wp-content/uploads/2023/07/2229643_Credenciamento_da_Empresa___HENRY_EQUIPAMENTOS_ELETRONICOS_E_SISTEMAS_LTDA.pdf#page=8' 'CNPJ da Henry confirmado em Pinhais.'
Add-Result 'BR-EMB-0125' '61.092.565/0031-56' 'MADIS RODBEL SOLUCOES DE PONTO E ACESSO LTDA' 'https://www.klooks.com.br/empresas/cnpj/61092565000130/filiais ; https://docs.trt10.jus.br/docs/pub/pub000015529.pdf#page=58' 'Foi usada a filial ativa atualmente identificada em Curitiba; há filial histórica baixada na cidade.'
Add-Result 'BR-EMB-0126' '07.312.099/0001-06' 'DATALOGIC DO BRASIL LTDA.' 'https://casadosdados.com.br/solucao/cnpj/datalogic-do-brasil-ltda-07312099000106 ; https://www.econodata.com.br/consulta-empresa/07312099000106-datalogic-do-brasil-ltda' 'Identidade corporativa confirmada; a matriz atual está em Sorocaba e não foi confirmada unidade ativa em Curitiba.'
Add-Result 'BR-EMB-0127' '00.769.222/0003-35' 'SICK SOLUCAO EM SENSORES LTDA.' 'https://casadosdados.com.br/solucao/cnpj/sick-solucao-em-sensores-ltda-00769222000335 ; https://tools.sick.com/spmcerts/ISO-9001_SICK-Group_en_Multi-Site.pdf#page=9' 'Identidade corporativa confirmada; a base cadastral encontrada fica em São Bernardo do Campo, sem unidade Curitiba confirmada.'
Add-Result 'BR-EMB-0128' '92.859.974/0001-43' 'ALTUS SISTEMAS DE AUTOMACAO S.A.' 'https://www.altus.com.br/wp-content/uploads/2025/03/condicoes-gerais-de-fornecimento.pdf#page=3 ; https://indicecnpj.com.br/empresa/altus-sistemas-de-automacao-s-a-92859974000305' 'CNPJ matriz da Altus; a antiga filial de Curitiba foi encontrada como baixada.'
Add-Result 'BR-EMB-0129' '43.443.043/0001-54' 'VALMET CELULOSE, PAPEL E ENERGIA LTDA' 'https://www.valmet.com/contact/valmet-locations/araucaria/ ; https://jucaradar.com/empresas/cnpj/valmet-celulose-papel-e-energia-ltda-43443043000154/' 'Entidade atual da unidade Valmet em Araucária, na região metropolitana de Curitiba.'
Add-Result 'BR-EMB-0130' '76.483.817/0001-20' 'COMPANHIA PARANAENSE DE ENERGIA' 'https://www.copel.com/site/fornecedores-e-parceiros/ ; https://mid-transparencia.curitiba.pr.gov.br/convenios/termos/2K_PMC_Copel_Eficiencia_Energetica.pdf' 'CNPJ da Copel; a subsidiária Copel Distribuição pode aparecer em contratos específicos de smart grid.'
Add-Result 'BR-EMB-0131' '76.484.013/0001-45' 'COMPANHIA DE SANEAMENTO DO PARANA - SANEPAR' 'https://www.sanepar.com.br/ ; https://ri.sanepar.com.br/docs/Ata-de-reuniao-do-Conselho-de-Administracao-Sanepar-2026-03-26-rnNB9z6b.pdf#page=1' 'CNPJ confirmado na página institucional da Sanepar em Curitiba.'
Add-Result 'BR-EMB-0132' '77.388.007/0001-57' 'BOTICA COMERCIAL FARMACEUTICA LTDA' 'https://www.qualidadegrupoboticario.com.br/wp-content/uploads/2024/11/edital-chamada-de-desafios-gb.pdf#page=1 ; https://cnes2.datasus.gov.br/Mod_Basico.asp?VCo_Unidade=4125507493169' 'CNPJ da operação do Grupo Boticário em São José dos Pinhais.'
Add-Result 'BR-EMB-0133' '76.487.032/0001-25' 'ELECTROLUX DO BRASIL S.A.' 'https://api.electrolux-medialibrary.com/asset/21e93e49-1a4c-4136-b7f5-cd80e13e9545/E4RM3Q/1f688f9f-a35e-4342-8acc-b0dabf061908/PDF/1f688f9f-a35e-4342-8acc-b0dabf061908.pdf#page=52 ; https://www.assurant.com.br/documents/librariesprovider3/nossos-representantes-1/electrolux-2025.pdf?sfvrsn=3f281805_5#page=1' 'CNPJ matriz da Electrolux do Brasil em Curitiba.'
Add-Result 'BR-EMB-0136' '11.111.752/0001-46' 'CONTINENTAL AUTOMOTIVE DO BRASIL LTDA' 'https://lei.bloomberg.com/leis/view/529900WDW2ZO1TA4AG35 ; https://mover.fundep.ufmg.br/wp-content/uploads/2022/07/Relatorio-Semestral-Linha-IV-1o-2022.pdf#page=37' 'Identidade corporativa confirmada, mas as fontes localizam a base cadastral em Várzea Paulista/SP; unidade de Pinhais não confirmada.'
Add-Result 'BR-EMB-0137' '01.641.045/0015-03' 'YAZAKI DO BRASIL LTDA' 'https://maiscnpj.com.br/cnpj/01641045001503-yazaki-do-brasil-ltda ; https://cnpjaberto.com.br/cnpj/01641045001503' 'Filial ativa da Yazaki identificada em Curitiba.'
Add-Result 'BR-EMB-0138' '01.965.363/0001-24' 'SUMIDENSO DO BRASIL INDUSTRIAS ELETRICAS LTDA' 'https://sumitomoelectric.com/company/office_group_companies ; https://casadosdados.com.br/solucao/cnpj/sumidenso-do-brasil-industrias-eletricas-ltda-01965363000124' 'Entidade brasileira do grupo Sumitomo para chicotes automotivos; a sede encontrada fica em Pará de Minas/MG, sem unidade Curitiba confirmada.'
Add-Result 'BR-EMB-0139' '07.111.023/0001-12' 'HI TECHNOLOGIES LTDA' 'https://hilab.com.br/politica-de-privacidade/ ; https://transparencia.oabpr.org.br/wp-content/uploads/2021/04/contrato-de-prestacao-de-servicos-covid19-Hi-technologies.pdf#page=2' 'CNPJ matriz da Hi Technologies/Hilab confirmado em Curitiba.'
Add-Result 'BR-EMB-0143' '12.456.606/0001-15' 'TECSOIL AUTOMACAO E SISTEMAS S.A.' 'https://www.solinftec.com/pt-br/contato/ ; https://cnpjcheck.com.br/empresa/pdf/12456606000115#page=1' 'CNPJ matriz da Solinftec confirmado; sede cadastral em Araçatuba e unidade PR não confirmada.'
Add-Result 'BR-EMB-0144' '55.064.562/0001-90' 'MAQUINAS AGRICOLAS JACTO S.A.' 'https://loja.jacto.com/termosdeuso ; https://www.valorconsultores.com.br/painel/fotos/arquivo/laudo-de-avaliao-de-bens-7e0eb.pdf#page=62' 'CNPJ corporativo da Jacto confirmado; a sede encontrada fica em Pompéia/SP e a unidade PR não foi individualizada.'
Add-Result 'BR-EMB-0146' '76.492.701/0001-57' 'BRITANIA ELETRODOMESTICOS SA' 'https://registro.inmetro.gov.br/consulta/detalhe.aspx?NumeroRegistro=006271%2F2017&pag=1 ; https://raizlegal.com.br/empresa/76492701000157' 'CNPJ da matriz Britânia confirmado em Curitiba.'
Add-Result 'BR-EMB-0147' '07.666.567/0001-40' 'MK ELETRODOMESTICOS MONDIAL S.A.' 'https://www.mondial.com.br/politica-de-privacidade ; https://www.reclameaqui.com.br/empresa/mondial-eletrodomestico/sobre/' 'CNPJ corporativo da Mondial confirmado; a sede encontrada fica em Conceição do Jacuípe/BA e a unidade de engenharia PR não foi individualizada.'

$pendingNotes = @{
    'BR-EMB-0090' = 'Inovaparq/Pollux Labs: não foi localizada entidade jurídica única e segura para o registro composto.'
    'BR-EMB-0091' = 'Logigo/Automação: não foi localizada correspondência pública suficientemente segura em Joinville.'
    'BR-EMB-0103' = 'Soprano: as fontes localizadas não confirmaram unidade ou CNPJ compatível em Campo Erê/SC.'
    'BR-EMB-0104' = 'Vega Sistemas Eletrônicos: não foi localizada correspondência pública suficientemente segura em Chapecó.'
    'BR-EMB-0120' = 'Tacom/Transdata: foram encontrados CNPJs de entidades distintas; o registro composto não permite escolher um único CNPJ com segurança.'
    'BR-EMB-0135' = 'Marechal/Wabco/ZF: registro composto e sem confirmação de uma unidade jurídica única no Paraná.'
    'BR-EMB-0140' = 'Lifemed/Olidef: foram encontradas entidades e sedes distintas; não foi confirmada uma única unidade PR correspondente.'
    'BR-EMB-0141' = 'Gnatus/Alliage: a marca histórica e a entidade atual foram identificadas, mas a unidade PR do registro composto não foi confirmada.'
    'BR-EMB-0142' = 'Tecnomapas/GeoAgro: Tecnomapas encontrada com matriz em Cuiabá/MT e GeoAgro sem correspondência única em Curitiba.'
}

$roundLog = foreach ($row in $next) {
    $id = [string]$row.ID_Unico
    if ($results.ContainsKey($id)) {
        $hit = $results[$id]
        [pscustomobject]@{
            Rodada = 2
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
            Rodada = 2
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
        $row.Origem_Dados = Add-Token ([string]$row.Origem_Dados) 'Codex_CNPJ_R2'
        $row.Etapa_Pesquisa = Add-Token ([string]$row.Etapa_Pesquisa) 'CNPJ Codex R2'
        $oldQty = 0
        if ([int]::TryParse([string]$row.Qtd_Fontes, [ref]$oldQty)) { $row.Qtd_Fontes = [string]($oldQty + 1) }
    }
    elseif ($pendingNotes.ContainsKey($id)) {
        $row.Etapa_Pesquisa = Add-Token ([string]$row.Etapa_Pesquisa) $pendingStatus
        $row.Origem_Dados = Add-Token ([string]$row.Origem_Dados) 'Codex_CNPJ_R2_PENDENTE'
    }
}

# Registra explicitamente na base os sete não encontrados da rodada 1.
foreach ($old in ($r1Log | Where-Object { [string]$_.Status -eq 'Pendente' })) {
    $row = $rows | Where-Object { [string]$_.ID_Unico -eq [string]$old.ID_Unico } | Select-Object -First 1
    if ($null -ne $row) {
        $row.Etapa_Pesquisa = Add-Token ([string]$row.Etapa_Pesquisa) $pendingStatus
        $row.Origem_Dados = Add-Token ([string]$row.Origem_Dados) 'Codex_CNPJ_R1_PENDENTE'
    }
}

$rows | Export-Csv -LiteralPath $outputCsv -NoTypeInformation -Encoding UTF8
$roundLog | Export-Csv -LiteralPath $logCsv -NoTypeInformation -Encoding UTF8

$allPending = @()
foreach ($old in ($r1Log | Where-Object { [string]$_.Status -eq 'Pendente' })) {
    $allPending += [pscustomobject]@{
        Rodada_Origem = 1
        ID_Unico = $old.ID_Unico
        Empresa = $old.Empresa
        UF = $old.UF
        Cidade_Sede = $old.Cidade_Sede
        Status_CNPJ = $pendingStatus
        Motivo = $old.Observacao
        Proxima_Acao = 'Buscar em fonte cadastral/municipal específica e confirmar entidade jurídica.'
    }
}
foreach ($item in ($roundLog | Where-Object { $_.Status -eq $pendingStatus })) {
    $allPending += [pscustomobject]@{
        Rodada_Origem = 2
        ID_Unico = $item.ID_Unico
        Empresa = $item.Empresa
        UF = $item.UF
        Cidade_Sede = $item.Cidade_Sede
        Status_CNPJ = $pendingStatus
        Motivo = $item.Observacao
        Proxima_Acao = 'Buscar em fonte cadastral/municipal específica e confirmar entidade jurídica.'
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
