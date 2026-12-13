$ErrorActionPreference = 'Stop'

$sourceCsv = Join-Path (Get-Location) 'outputs\rodada_06_2026-12-12\base_unica_embarcados_brasil_v5_codex_r06.csv'
$sourcePendingCsv = Join-Path (Get-Location) 'outputs\rodada_06_2026-12-12\pendentes_busca_secundaria.csv'
$outputDir = Join-Path (Get-Location) 'outputs\rodada_07_2026-12-12'
$outputCsv = Join-Path $outputDir 'base_unica_embarcados_brasil_v5_codex_r07.csv'
$logCsv = Join-Path $outputDir 'rodada_07_cnpj_log.csv'
$pendingCsv = Join-Path $outputDir 'pendentes_busca_secundaria.csv'
$pendingStatus = 'Pendente ' + [char]0x2014 + ' busca secund' + [char]0xE1 + 'ria'

New-Item -ItemType Directory -Path $outputDir -Force | Out-Null
$rows = @(Import-Csv -LiteralPath $sourceCsv -Encoding UTF8)
$sourcePending = @(Import-Csv -LiteralPath $sourcePendingCsv -Encoding UTF8)
$pendingIds = @($sourcePending | ForEach-Object { [string]$_.ID_Unico })
$next = @($rows | Where-Object {
    [string]::IsNullOrWhiteSpace([string]$_.CNPJ) -and $pendingIds -notcontains [string]$_.ID_Unico
} | Select-Object -First 50)

if ($next.Count -ne 50) { throw "Expected 50 companies for round 7, found $($next.Count)" }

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
Add-Result 'BR-EMB-0367' '19.690.445/0001-79' 'HITACHI KOKUSAI LINEAR EQUIPAMENTOS ELETRONICOS S/A' 'https://sistemas.meioambiente.mg.gov.br/licenciamento/site/view-externo?id=37692 ; https://publicidadelegal.em.com.br/wp-content/uploads/2025/02/EDITAL-EM-HITACHI-KOKUSAI-LINEAR-EQUIPAMENTOS-ELETRONICOS-S.A.-2x9-21-02-2025.pdf#page=1' 'CNPJ e sede em Santa Rita do Sapucai confirmados em licenciamento ambiental e ato societario.'
Add-Result 'BR-EMB-0368' '47.922.042/0001-43' 'SENSE ELETRONICA LTDA' 'https://www.sense.com.br/arquivos/produtos/arq7/UL-BR%2016.0320X.pdf#page=1 ; https://www.sense.com.br/arquivos/produtos/arq9/CCL-KD01.pdf#page=1' 'CNPJ confirmado em certificados do fabricante; sede em Santa Rita do Sapucai.'
Add-Result 'BR-EMB-0369' '18.149.211/0001-56' 'LEUCOTRON EQUIPAMENTOS LTDA' 'https://s3.amazonaws.com/el.com.br/portal/uploads/12420/documentos/422/5d77dc751ef487558d7ef971c5a7fb74.pdf#page=65 ; https://leucotron.com.br/' 'CNPJ da Leucotron Equipamentos confirmado em declaracao tecnica; site institucional confirma sede em Santa Rita do Sapucai.'
Add-Result 'BR-EMB-0372' '04.188.944/0001-95' 'MAXTRACK INDUSTRIAL LTDA' 'https://ajuda.getrak.com.br/hc/pt-br/article_attachments/5558320738203#page=36 ; https://www.gov.br/mcti/pt-br/acompanhe-o-mcti/lei-do-bem/arquivo/relatorio-p-d/relatorio-anual-lei-11-196-05-ano-base-2013.pdf#page=51' 'CNPJ e endereco em Betim confirmados em manual e relatorio do MCTI.'
Add-Result 'BR-EMB-0375' '92.859.974/0004-96' 'ALTUS SISTEMAS DE AUTOMACAO S.A.' 'https://www.altus.com.br/wp-content/uploads/2025/03/condicoes-gerais-de-fornecimento.pdf#page=3 ; https://raizlegal.com.br/empresa/92859974000496' 'CNPJ de estabelecimento da Altus em Belo Horizonte identificado em fonte institucional e cadastral.'
Add-Result 'BR-EMB-0377' '16.701.716/0001-56' 'STELLANTIS AUTOMOVEIS BRASIL LTDA' 'https://manfrinopolis.pr.gov.br/wp-content/uploads/2026/11/INEXIGIBILIDADE-11-2026-INTEGRA.pdf#page=138' 'CNPJ confirmado para a Stellantis Automoveis Brasil com endereco em Betim.'
Add-Result 'BR-EMB-0378' '36.519.422/0001-15' 'IVG BRASIL LTDA' 'https://supplier.idvgroup.com/supplier/Portal/News/Viewer/T2orSURLdHVDNHM9 ; https://www.iveco.com/brasil/Conheca-a-IVECO/Saiba-mais-sobre-a-IVECO' 'CNPJ atual da entidade responsavel pela operacao Iveco em Sete Lagoas, apos alteracao de razao social.'
Add-Result 'BR-EMB-0379' '59.104.273/0037-30' 'MERCEDES-BENZ DO BRASIL LTDA.' 'https://www.gov.br/mme/pt-br/arquivos/do-31-10-2013-s1.pdf#page=53 ; https://www.solutudo.com.br/empresas/mg/jz-fora/industria-automotiva/mercedes-benz-do-brasil-ltda-3492138' 'CNPJ de estabelecimento da unidade de Juiz de Fora confirmado em documento oficial.'
Add-Result 'BR-EMB-0380' '33.592.510/0008-20' 'VALE S.A.' 'https://sistemas.meioambiente.mg.gov.br/reunioes/uploads/vmxwDga1B0YH2aU8BGYTpD6cRtKndymG.pdf#page=8 ; https://vale.com/documents/d/guest/cl-hc-1085-eia-006-00_vf#page=32' 'CNPJ de estabelecimento da Vale identificado para Nova Lima em fonte ambiental e documento da empresa.'
Add-Result 'BR-EMB-0381' '60.894.730/0025-82' 'USINAS SIDERURGICAS DE MINAS GERAIS S/A - USIMINAS' 'https://www.camaradomsilverio.mg.gov.br/wp-content/uploads/2026/04/Resp.-Req.-No-007-2026-Alex-Evangelista-Coelho.pdf#page=47 ; https://www.usiminas.com/wp-content/uploads/2024/04/USIMINAS_RELATORIO-DE-SUSTENTABILIDADE-2023_PORTUGUES.pdf#page=18' 'CNPJ da filial em Ipatinga confirmado em documento publico; relatorio institucional confirma o centro de P&D na cidade.'
Add-Result 'BR-EMB-0382' '17.227.422/0001-05' 'GERDAU S.A.' 'https://mestregeo.com.br/cnpj/mg/ouro-branco/gerdau-17227422000105' 'CNPJ identificado para a unidade da Gerdau em Ouro Branco.'
Add-Result 'BR-EMB-0383' '17.469.701/0066-12' 'ARCELORMITTAL BRASIL S.A.' 'https://brasil.arcelormittal.com/certificados-politicas/monlevade/qualidade/ca50-serie-grossa?asDoc=#page=1 ; https://sistemas.meioambiente.mg.gov.br/licenciamento/site/view-externo?id=33788' 'CNPJ da unidade ArcelorMittal Monlevade confirmado no certificado do fabricante e no licenciamento estadual.'
Add-Result 'BR-EMB-0384' '17.155.276/0001-41' 'NANSEN INSTRUMENTOS DE PRECISAO LTDA.' 'https://app-compras.cemig.com.br/ver-documento/?token=eyJhbGciOiJIUzI1NiJ9.eyJhdWN0aW9uSWQiOjIxNDg2LCJkZXNjcmlwdGlvbiI6IlJhelx1MDBmNWVzIFJlY3Vyc2FpcyAtIE5hbnNlbiBJbnN0cnVtZW50b3MgZGUgUHJlY2lzXHUwMGUzbyBMVERBLnBkZiIsInVzZXJJZCI6MCwiY29tcGFueUlkIjoiY29tbW9uIn0.jEuq3VSonVcMdQr9t7_eSx0ydfO_99izb4C9PUm2orI#page=1 ; https://imprensaoficial.rr.gov.br/app/_edicoes/2013/10/doe-20131003.pdf#page=20' 'CNPJ e endereco em Contagem confirmados em documento de compras e diario oficial.'
Add-Result 'BR-EMB-0390' '19.884.626/0001-36' 'ORTENG EQUIPAMENTOS E SISTEMAS LTDA' 'https://codemge.com.br/wp-content/uploads/licitacoes/477448162-concorrencia-no-005_2007-pi-265-07-_-pasta-03-recibos-pag-765-a-1293.pdf#page=132 ; https://casadosdados.com.br/solucao/cnpj/orteng-equipamentos-e-sistemas-ltda-19884626000136' 'CNPJ e sede em Contagem confirmados em documento da Codemge e consulta cadastral.'
Add-Result 'BR-EMB-0392' '33.449.988/0003-91' 'ABB ELETRIFICACAO LTDA' 'https://new.abb.com/BR/EMPRESA/BRASIL/UNIDADES ; https://cnes2.datasus.gov.br/Mod_Conjunto.asp?VCo_Unidade=3118602189003' 'CNPJ de estabelecimento da ABB Eletrificacao em Contagem identificado em pagina de unidades e cadastro publico.'
Add-Result 'BR-EMB-0395' '46.323.754/0022-08' 'ROCKWELL AUTOMATION DO BRASIL LTDA' 'https://www.efirma.com.br/empresa/rockwell-automation-brasil-ltda-belo-horizonte-savassi ; https://indicecnpj.com.br/empresa/rockwell-automation-do-brasil-ltda-46323754002208' 'CNPJ de estabelecimento da Rockwell em Belo Horizonte identificado em fontes cadastrais.'
Add-Result 'BR-EMB-0398' '49.423.619/0001-06' 'ENDRESS+HAUSER (BRASIL) INSTRUMENTACAO E AUTOMACAO LTDA' 'https://www.br.endress.com/pt/endress-hauser-grupo/Not%C3%ADcias-e-Hist%C3%B3rias/mudanca-endress-hauser-sc-itatiba ; https://portal.endress.com/wa001/dla/5000758/0764/000/02/Certificado%20DEKRA13.0006X%2C%20iss2.pdf#page=2' 'CNPJ confirmado em certificado do fabricante; a fonte institucional confirma o centro de excelencia em Belo Horizonte.'
Add-Result 'BR-EMB-0399' '86.527.934/0001-00' 'JFL EQUIPAMENTOS ELETRONICOS INDUSTRIA E COMERCIO LTDA' 'https://jflalarmes.com.br/politica-de-privacidade/ ; https://sistemas.meioambiente.mg.gov.br/licenciamento/site/view-externo?id=40496' 'CNPJ e sede em Santa Rita do Sapucai confirmados no site oficial e licenciamento ambiental.'
Add-Result 'BR-EMB-0400' '04.034.304/0001-20' 'HDL DA AMAZONIA INDUSTRIA ELETRONICA LTDA' 'https://legrand-hdl.s3.amazonaws.com/perfil/le12573aa_r2_hdl_m-90_180e_280e_guiainstalacao_web.pdf#page=11 ; https://www.legrand.com.br/arquivos/iso9001.pdf#page=2' 'CNPJ da HDL confirmado em manual do produto; a certificacao do grupo confirma a operacao em Santa Rita do Sapucai.'
Add-Result 'BR-EMB-0403' '24.492.886/0001-04' 'FUNDACAO INSTITUTO NACIONAL DE TELECOMUNICACOES' 'https://www.pmsrs.mg.gov.br/termo-de-parceria/termo-de-cooperacao-001-2021/ ; https://inatel.br/home/quem-somos-geo' 'CNPJ da mantenedora do Inatel confirmado em termo de cooperacao municipal e pagina institucional.'
Add-Result 'BR-EMB-0404' '17.217.985/0001-04' 'UNIVERSIDADE FEDERAL DE MINAS GERAIS - UFMG' 'https://ufmg.br/storage/1/2/e/2/12e265f6bc2feb41ca15fdf89edc03df_16812160160064_587731589.pdf#page=9 ; https://prefeitura.pbh.gov.br/sites/default/files/estrutura-de-governo/fundacao-municipal-de-cultura/transparencia/2023/42-048-01.017788.23.25-01.2023.3103.0006.00.00-universidade-federal-de-minas-gerais-ufmg-protocolo-de-estagio-obrigatorio.pdf#page=7' 'CNPJ institucional da UFMG confirmado em documento do MEC e instrumento publico de Belo Horizonte.'
Add-Result 'BR-EMB-0405' '21.040.001/0001-30' 'UNIVERSIDADE FEDERAL DE ITAJUBA - UNIFEI' 'https://lat-efei.org.br/termos-e-condicoes/ ; https://www.gov.br/mme/pt-br/assuntos/ee/quem-e-quem/academia-1/unifei/' 'CNPJ institucional da Unifei confirmado em termo oficial do laboratorio e pagina do Governo Federal.'
Add-Result 'BR-EMB-0406' '17.220.203/0001-96' 'CENTRO FEDERAL DE EDUCACAO TECNOLOGICA DE MINAS GERAIS - CEFET-MG' 'https://www.dgdi.cefetmg.br/wp-content/uploads/sites/252/2024/07/ANEXO-DEL_CGOV_01_24-Plano-de-Integridade-CEFETMG_2024-2027.pdf#page=6 ; https://www.ccont.cefetmg.br/wp-content/uploads/sites/87/2024/03/TEP-01-2024-Lato-Sensu-SEAI.pdf#page=1' 'CNPJ institucional do CEFET-MG confirmado em documentos oficiais da propria instituicao.'
Add-Result 'BR-EMB-0410' '01.862.295/0001-78' 'EMPRESA 1 LTDA' 'https://www.bndes.gov.br/SiteBNDES/bndes/bndes_pt/Galerias/Convivencia/Prosoft/detalhe_fornecedor.html?fornecedor=73763 ; https://www.empresa1.com.br/transporte/' 'CNPJ da Empresa 1, desenvolvedora do SIGOM, confirmado no cadastro de fornecedor do BNDES e site institucional.'
Add-Result 'BR-EMB-0411' '41.657.081/0001-84' 'EMPRESA DE TRANSPORTES E TRANSITO DE BELO HORIZONTE S/A - BHTRANS' 'https://www.camaraipatinga.mg.gov.br/uploads/files/contaspublicas/0e76316e7d4705cd50c6e4653b058dbf.pdf#page=51 ; https://prefeitura.pbh.gov.br/transparencia/licitacoes-e-contratos/editais-e-contratos/bhtrans' 'CNPJ da BHTRANS confirmado em documento de contratacao publica.'
Add-Result 'BR-EMB-0414' '20.367.629/0001-81' 'HELICOPTEROS DO BRASIL S/A - HELIBRAS' 'https://sistemas.meioambiente.mg.gov.br/licenciamento/uploads/k6TR9wTIJhKFzD_pttW0iQ8AY0GW5oqq.pdf#page=2 ; https://www.helibras.com.br/sites/g/files/jlcbta216/files/2025-03/shipping_policy_helibras_-_production_mro_materials_-_spare_parts_-_rev_12_2025.pdf#page=15' 'CNPJ e localizacao em Itajuba confirmados em licenciamento estadual e documento oficial da Helibras.'
Add-Result 'BR-EMB-0415' '00.444.232/0007-24' 'INDUSTRIA DE MATERIAL BELICO DO BRASIL - IMBEL' 'https://contratos.sistema.gov.br/storage/arp/2026_01/319859/MMws2GXK9TWP9ZC0rZye4pi16pyCBz3CliK2zXbe.pdf#page=1 ; https://www.imbel.gov.br/quem-somos' 'CNPJ especifico da Fabrica de Itajuba confirmado em documento de contratacao e pagina institucional da IMBEL.'

$pendingNotes = @{
    'BR-EMB-0366' = 'Linear Equipamentos Eletronicos (Hitachi): a busca encontrou a entidade Hitachi Kokusai Linear no mesmo polo, mas nao confirmou se o registro e uma entidade juridica distinta ou apenas alias historico.'
    'BR-EMB-0370' = 'Registro composto Sinctronics e Flex; nao foi localizado CNPJ unico para a unidade de Santa Rita do Sapucai.'
    'BR-EMB-0371' = 'Registro composto Lucec e Maxtrack; a busca confirmou Maxtrack em Betim, mas nao uma entidade unica para o registro em Belo Horizonte.'
    'BR-EMB-0373' = 'Mestria Automacao e Tecnologia: a busca primaria confirmou a atuacao em Belo Horizonte, mas nao localizou CNPJ seguro.'
    'BR-EMB-0374' = 'Smar: a busca primaria nao individualizou CNPJ seguro para a unidade de Belo Horizonte.'
    'BR-EMB-0376' = 'WEG: existem varias entidades e estabelecimentos do grupo em Betim; a busca nao individualizou o CNPJ da unidade indicada.'
    'BR-EMB-0385' = 'Elo Sistemas: o CNPJ localizado corresponde a entidade com sede em Porto Alegre, sem confirmacao segura da unidade de Belo Horizonte.'
    'BR-EMB-0386' = 'Itron: a busca primaria nao localizou CNPJ seguro para a unidade de Belo Horizonte.'
    'BR-EMB-0387' = 'Landis+Gyr: a fonte institucional localiza a empresa no Parana e nao confirmou CNPJ para a unidade de Belo Horizonte.'
    'BR-EMB-0388' = 'CEMIG: existem CNPJs distintos para CEMIG, CEMIG Distribuicao e CEMIG GT; nao foi escolhido um unico para o P&D Smart Grid.'
    'BR-EMB-0389' = 'Taesa: a busca confirmou contato em Belo Horizonte, mas nao localizou CNPJ seguro para a engenharia de protecao.'
    'BR-EMB-0391' = 'Toshiba Infraestrutura: a busca primaria nao confirmou CNPJ seguro para a unidade de Betim.'
    'BR-EMB-0393' = 'Siemens: a pagina de localizacoes confirma presenca em Belo Horizonte, mas nao individualiza o CNPJ da unidade.'
    'BR-EMB-0394' = 'Schneider Electric: a busca primaria nao localizou CNPJ seguro para a unidade de Minas Gerais.'
    'BR-EMB-0396' = 'Emerson: a busca primaria nao localizou CNPJ seguro para a unidade de Minas Gerais.'
    'BR-EMB-0397' = 'Yokogawa: o site confirma endereco em Belo Horizonte, mas nao informou CNPJ da unidade brasileira.'
    'BR-EMB-0401' = 'Registro composto ZTE e Datacom; nao foi escolhido um unico CNPJ para a unidade de Santa Rita do Sapucai.'
    'BR-EMB-0402' = 'Registro composto 42Tech e Inatel Competence Center; as entidades e CNPJs nao foram individualizados com seguranca.'
    'BR-EMB-0407' = 'SENAI ISI Engenharia de Superficies e Automacao: unidade institucional sem CNPJ proprio confirmado na busca.'
    'BR-EMB-0408' = 'Tacom Engenharia e Projetos: a busca primaria nao localizou CNPJ seguro para Belo Horizonte.'
    'BR-EMB-0409' = 'Transdata Smart: foi encontrado CNPJ de estabelecimento em Curitiba, sem confirmacao da unidade de Belo Horizonte registrada na base.'
    'BR-EMB-0412' = 'Registro composto Perkons e Consilux; nao foi escolhido um unico CNPJ para a unidade de Minas Gerais.'
    'BR-EMB-0413' = 'Registro composto Foton e Agrale; as entidades juridicas e a unidade mineira nao foram individualizadas.'
}

if (($results.Count + $pendingNotes.Count) -ne $next.Count) {
    throw "Round 7 mapping does not cover all selected companies"
}

$roundLog = foreach ($row in $next) {
    $id = [string]$row.ID_Unico
    if ($results.ContainsKey($id)) {
        $hit = $results[$id]
        [pscustomobject]@{
            Rodada = 7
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
            Rodada = 7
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
        $row.Origem_Dados = Add-Token ([string]$row.Origem_Dados) 'Codex_CNPJ_R7'
        $row.Etapa_Pesquisa = Add-Token ([string]$row.Etapa_Pesquisa) 'CNPJ Codex R7'
        $oldQty = 0
        if ([int]::TryParse([string]$row.Qtd_Fontes, [ref]$oldQty)) { $row.Qtd_Fontes = [string]($oldQty + 1) }
    }
    elseif ($pendingNotes.ContainsKey($id)) {
        $row.Etapa_Pesquisa = Add-Token ([string]$row.Etapa_Pesquisa) $pendingStatus
        $row.Origem_Dados = Add-Token ([string]$row.Origem_Dados) 'Codex_CNPJ_R7_PENDENTE'
    }
}

$rows | Export-Csv -LiteralPath $outputCsv -NoTypeInformation -Encoding UTF8
$roundLog | Export-Csv -LiteralPath $logCsv -NoTypeInformation -Encoding UTF8

$allPending = @($sourcePending)
foreach ($item in ($roundLog | Where-Object { [string]$_.Status -eq $pendingStatus })) {
    $allPending += [pscustomobject]@{
        Rodada_Origem = 7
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
