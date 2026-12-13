$ErrorActionPreference = 'Stop'

$sourceCsv = Join-Path (Get-Location) 'outputs\rodada_05_2026-12-12\base_unica_embarcados_brasil_v5_codex_r05.csv'
$sourcePendingCsv = Join-Path (Get-Location) 'outputs\rodada_05_2026-12-12\pendentes_busca_secundaria.csv'
$outputDir = Join-Path (Get-Location) 'outputs\rodada_06_2026-12-12'
$outputCsv = Join-Path $outputDir 'base_unica_embarcados_brasil_v5_codex_r06.csv'
$logCsv = Join-Path $outputDir 'rodada_06_cnpj_log.csv'
$pendingCsv = Join-Path $outputDir 'pendentes_busca_secundaria.csv'
$pendingStatus = 'Pendente ' + [char]0x2014 + ' busca secund' + [char]0xE1 + 'ria'

New-Item -ItemType Directory -Path $outputDir -Force | Out-Null
$rows = @(Import-Csv -LiteralPath $sourceCsv -Encoding UTF8)
$sourcePending = @(Import-Csv -LiteralPath $sourcePendingCsv -Encoding UTF8)
$pendingIds = @($sourcePending | ForEach-Object { [string]$_.ID_Unico })
$next = @($rows | Where-Object {
    [string]::IsNullOrWhiteSpace([string]$_.CNPJ) -and $pendingIds -notcontains [string]$_.ID_Unico
} | Select-Object -First 50)

if ($next.Count -ne 50) { throw "Expected 50 companies for round 6, found $($next.Count)" }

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
Add-Result 'BR-EMB-0312' '60.864.428/0001-04' 'PRODUTOS ELETRONICOS METALTEX LTDA' 'https://www.metaltex.com.br/assets/produtos/pdf/m_dfel.pdf#page=1 ; https://www.fazenda.sp.gov.br/nfe/empresas/atos_de_credenciamento/comunicado_deat_serie_nfe_53_2009.pdf#page=8' 'CNPJ confirmado em manual do fabricante e cadastro fiscal paulista; endereco em Sao Paulo.'
Add-Result 'BR-EMB-0315' '24.441.206/0001-15' 'TRON CONTROLES ELETRICOS LTDA' 'https://www.jusbrasil.com.br/diarios/112271018/dou-secao-3-09-05-2016-pg-130 ; https://tron.ind.br/' 'CNPJ confirmado em ato societario publicado e site institucional da Tron em Sao Paulo.'
Add-Result 'BR-EMB-0318' '88.979.042/0001-67' 'URANO - INDUSTRIA DE BALANCAS E EQUIPAMENTOS ELETRONICOS LTDA' 'https://www.urano.com.br/media/wysiwyg/manuais/11.50.302.0355_1.1%20%28Man%20Oper%20SAT%20UR%29.pdf#page=5 ; https://portal.fazenda.sp.gov.br/servicos/sat/Paginas/Modelo-de-equipamento-SAT-Homologa%C3%A7%C3%A3o.aspx/1000' 'CNPJ e razao social confirmados em manual do fabricante e lista oficial de homologacao.'
Add-Result 'BR-EMB-0319' '55.064.562/0010-81' 'MAQUINAS AGRICOLAS JACTO S/A' 'https://www.fazenda.sp.gov.br/nfe/empresas/atos_de_credenciamento/comunicado_deat_NF-e_100_2009.pdf#page=28 ; https://cetesb.sp.gov.br/eiarima/eia/EIA-Proc-227-24-e-amb-324-23-Anel-Viario-Pompeia-Paulopolis-Eixo-SP-Conc.pdf#page=153' 'CNPJ de estabelecimento em Pompeia confirmado em cadastro fiscal e documento ambiental estadual.'
Add-Result 'BR-EMB-0323' '11.325.650/0001-23' 'TRIMBLE BRASIL LTDA' 'https://www.trimble.com/en/our-company/legal ; https://portal-adm.campinas.sp.gov.br/sites/default/files/secretarias/arquivos-avulsos/118/2024/08/08-150005/Of%C3%ADcio%20de%20Aceite%2002%20-%20Prefeitura%20da%20Est%C3%A2ncia%20de%20Atibaia.pdf#page=1' 'CNPJ confirmado para Trimble Brasil com referencia de operacao em Campinas.'
Add-Result 'BR-EMB-0326' '61.064.911/0019-04' 'CATERPILLAR BRASIL LTDA' 'https://www.solutudo.com.br/empresas/sp/piracicaba/maquinas-e-equipamentos/caterpillar-brasil-ltda-193114 ; https://www.piracicaba.sp.gov.br/' 'Filial da Caterpillar em Piracicaba identificada com CNPJ especifico do estabelecimento.'
Add-Result 'BR-EMB-0327' '01.844.555/0028-00' 'CNH INDUSTRIAL BRASIL LTDA' 'https://casadosdados.com.br/solucao/cnpj/cnh-industrial-brasil-ltda-01844555002800' 'CNPJ de estabelecimento da CNH Industrial identificado para a unidade fabril de Piracicaba.'
Add-Result 'BR-EMB-0328' '44.410.199/0001-00' 'KOMATSU DO BRASIL LTDA' 'https://www.emtu.sp.gov.br/emtu/licitacoes-e-contratos/contratos.fss ; https://www.komatsu.com.br/' 'CNPJ confirmado em documento de transporte metropolitano; site institucional confirma a fabrica em Suzano.'
Add-Result 'BR-EMB-0329' '52.311.289/0001-63' 'MARCHESAN IMPLEMENTOS E MAQUINAS AGRICOLAS TATU S A' 'https://www.marchesan.com.br/declaracao-de-privacidade1 ; https://www.tcmpa.tc.br/mural-de-licitacoes/licitacoes/arquivo-s3/mRGcuETM3IjMx8lMygDMxEzXPRUQDJVRN9VRE91UBNVSV1UFB1L3cTN2QzNz8SMwAzN48yN48iMyAjM/8ERBNkUF1EIFREITF0UJVVUTVEU#page=2' 'CNPJ confirmado na declaracao de privacidade da fabricante e em documento de orgao publico; sede em Matao.'
Add-Result 'BR-EMB-0330' '52.311.347/0001-59' 'BALDAN IMPLEMENTOS AGRICOLAS S.A.' 'https://www.jornalodiasp.com.br/wp-content/uploads/2024/10/ODIA_25-10-24_DIGITAL-Manifesto.pdf#page=1 ; https://midias.baldan.com.br/wp-content/uploads/2025/08/instruction-manual-cria12820b.pdf#page=64' 'CNPJ e sede em Matao confirmados em ato societario e manual do fabricante.'
Add-Result 'BR-EMB-0331' '44.944.668/0001-62' 'JUMIL - JUSTINO DE MORAIS, IRMAOS S/A' 'https://www.jumil.com.br/contato ; https://www.solutudo.com.br/empresas/sp/batatais/maquinas-e-equipamentos/jumil-justino-de-morais-irmaos-sa-1005862' 'CNPJ confirmado para a Jumil com sede em Batatais.'
Add-Result 'BR-EMB-0332' '01.298.443/0002-54' 'MAGNAMED TECNOLOGIA MEDICA S.A.' 'https://magnamed.com.br/politica-de-privacidade/ ; https://www.gov.br/anvisa/pt-br/assuntos/noticias-anvisa/2024/magnamed-tecnologia-medica-s-a' 'CNPJ de estabelecimento em Cotia identificado em fontes institucionais e regulatoria.'
Add-Result 'BR-EMB-0334' '61.100.244/0001-30' 'FANEM LTDA' 'https://fanem.com.br/home/contato/ ; https://diariooficial.prefeitura.sp.gov.br/md_epubli_visualizar.php?zTR6p5oX9gFkSgvWxKhl0fXHiWCcvqT_SOXlztlR0W1uS7H3cVeTWvqJtxWELr7nzZyu4_-thTVOyvws_7vjQ7vW2zaukxlvDhKbMINa_gmFX42e7XeRfm0pX4_okL7E=#page=1' 'CNPJ confirmado em diario oficial municipal e endereco conferido no site da Fanem em Guarulhos.'
Add-Result 'BR-EMB-0339' '56.014.475/0001-91' 'DELTRONIX EQUIPAMENTOS LTDA' 'https://www.deltronix.com.br/contato ; https://www.deltronix.com.br/' 'CNPJ informado no site oficial da Deltronix; endereco em Ribeirao Preto.'
Add-Result 'BR-EMB-0340' '54.611.678/0001-30' 'WEM EQUIPAMENTOS ELETRONICOS LTDA' 'https://comprasnet3.ba.gov.br/PopUp/PopUpDetalheFornecedor.asp?txtAcaoBotao=F&txtCpfCnpj=54611678000130 ; https://cnpj.biz/54611678000130' 'CNPJ e razao social confirmados para a WEM em Ribeirao Preto.'
Add-Result 'BR-EMB-0341' '01.772.798/0001-52' 'MEDTRONIC COMERCIAL LTDA' 'https://rondonia.ro.gov.br/wp-content/uploads/2020/10/11.MEDTRONIC.pdf#page=100 ; https://www.anvisa.gov.br/' 'CNPJ e razao social confirmados em documento da JUCESP; endereco em Sao Paulo.'
Add-Result 'BR-EMB-0345' '54.253.661/0001-58' 'OPTO ELETRONICA S.A.' 'https://www.opto.com.br/ ; https://cnpj.biz/54253661000158' 'CNPJ da Opto Eletronica identificado para Sao Carlos em fonte cadastral e site institucional.'
Add-Result 'BR-EMB-0346' '05.287.902/0001-74' 'ASGA SISTEMAS LTDA' 'https://www.gov.br/mcti/pt-br/acompanhe-o-mcti/lei-de-tics/arquivos/relatorio-de-resultados-2022.pdf ; https://web.bndes.gov.br/bib/jspui/bitstream/1408/19660/1/Premio37_Mestrado.pdf#page=322' 'CNPJ da AsGa Sistemas confirmado em relatorio do MCTI e referencia do BNDES; sede em Paulinia.'
Add-Result 'BR-EMB-0352' '04.740.975/0001-07' 'ACURA TECHNOLOGIES LTDA' 'https://www.fazenda.sp.gov.br/nfe/empresas/atos_de_credenciamento/comunicado_deat_serie_nfe_53_2009.pdf#page=5 ; https://www.impinj.com/partners/acura-technologies-ltda' 'CNPJ confirmado em cadastro fiscal e pagina de parceiro; operacao em Sao Bernardo do Campo, SP.'
Add-Result 'BR-EMB-0353' '04.709.662/0001-96' 'SEAL SISTEMAS E TECNOLOGIA DE INFORMACAO LTDA' 'https://inddex.com.br/empresa/04709662000196/seal-sistemas-de-tecnologia-de-informacao-ltda ; https://br.linkedin.com/company/seal-sistemas' 'CNPJ da Seal Sistemas identificado para Sao Paulo; a referencia a Honeywell foi mantida como associacao de marca.'
Add-Result 'BR-EMB-0354' '09.021.935/0001-29' 'ZEBRA TECHNOLOGIES DO BRASIL - COMERCIO DE PRODUTOS DE INFORMATICA LTDA' 'https://www.lawinsider.com/pt/contracts/jOfNpgsdFYH' 'CNPJ da Zebra Technologies do Brasil confirmado em aviso de privacidade para Sao Paulo.'
Add-Result 'BR-EMB-0355' '07.312.099/0001-06' 'DATALOGIC DO BRASIL LTDA' 'https://www.gov.br/mdic/pt-br/assuntos/competitividade-industrial/lei-de-informatica/arquivos/portaria-2014/datalogic.pdf ; https://casadosdados.com.br/solucao/cnpj/datalogic-do-brasil-ltda-07312099000106' 'CNPJ da Datalogic do Brasil confirmado em documento oficial e fonte cadastral.'
Add-Result 'BR-EMB-0357' '05.535.694/0001-85' 'PRODATA MOBILITY BRASIL S.A.' 'https://abtmobile.benfacil.prodatamobility.com.br/info/policy.html ; https://centraldebalancos.estaleiro.serpro.gov.br/centralbalancos/servicesapi/api/Demonstracao/pdf/235861#page=9' 'CNPJ e razao social confirmados em politica institucional e balanco registrado.'
Add-Result 'BR-EMB-0358' '88.020.102/0002-09' 'DIGICON S.A. CONTROLE ELETRONICO PARA MECANICA' 'https://www.digicon.com.br/contato/ ; https://www.escavador.com/diarios/729008/DOESP/cidade-de-sao-paulo/2018-10-25?page=71' 'CNPJ de estabelecimento da Digicon confirmado para a unidade paulista; contato atual em Barueri.'
Add-Result 'BR-EMB-0360' '03.018.444/0001-42' 'ASSOCIACAO DO LABORATORIO DE SISTEMAS INTEGRAVEIS TECNOLOGICO LSI-TEC' 'https://www.lsitec.org.br/institucional/ ; https://sintse.tse.jus.br/documentos/2010/Nov/7/diario-oficial-da-uniao-secao-1/ministerio-da-defesa-decreto-de-5-de-novembro-de-2010-admite-no-quadro-suplementar-da-ordem-do-merito-naval-no-grau-de-grande-oficial-1#page=1' 'CNPJ da associacao LSI-TEC confirmado; registro corresponde a entidade do laboratorio.'
Add-Result 'BR-EMB-0361' '60.633.674/0001-55' 'INSTITUTO DE PESQUISAS TECNOLOGICAS DO ESTADO DE SAO PAULO S.A. - IPT' 'https://ipt.br/wp-content/uploads/2023/09/Dados-cadastrais_IPT_SP_Exp.20.07.2023.pdf#page=1 ; https://www.sp.gov.br/sp/institucional/estrutura/empresas/ipt' 'CNPJ e sede em Sao Paulo confirmados no cadastro institucional do IPT e no portal do Governo de SP.'

$pendingNotes = @{
    'BR-EMB-0311' = 'Margirius Continental: fontes confirmaram a empresa e a sede em Porto Ferreira, mas a busca nao localizou CNPJ seguro.'
    'BR-EMB-0313' = 'Finder Componentes: foi localizado CNPJ associado a unidade em Sao Caetano do Sul, mas a base indica Sao Paulo e a correspondencia de estabelecimento ficou pendente.'
    'BR-EMB-0316' = 'Registro composto Digi-Tron e Toledo do Brasil; nao foi escolhido um unico CNPJ para a entidade indicada.'
    'BR-EMB-0317' = 'Filizola: a busca primaria nao localizou CNPJ seguro para a unidade SP.'
    'BR-EMB-0320' = 'Registro composto Brudden e JactoClean; nao foi escolhida uma unica entidade juridica.'
    'BR-EMB-0321' = 'Solinftec: foram localizados CNPJs de entidades distintas, incluindo Solinftec Participacoes e Tecsoil, sem correspondencia unica segura.'
    'BR-EMB-0322' = 'Hexagon Agriculture: foi localizado CNPJ em documento de privacidade, mas sem confirmacao segura da unidade de Ribeirao Preto.'
    'BR-EMB-0324' = 'Topcon Positioning: o CNPJ localizado corresponde a entidade com situacao historica dissolvida; a unidade atual ficou pendente.'
    'BR-EMB-0333' = 'Registro composto Dixtal e Philips Medical Systems; as entidades juridicas e estabelecimentos nao foram individualizados com seguranca.'
    'BR-EMB-0335' = 'Registro composto Takaoka e KTK Industria; nao foi localizado CNPJ seguro para a unidade de Sao Bernardo do Campo.'
    'BR-EMB-0336' = 'Registro composto Dabi Atlante e Alliage; a busca confirmou a marca e o grupo, mas nao uma unica entidade para o registro.'
    'BR-EMB-0337' = 'Gnatus: foram encontrados CNPJs conflitantes para entidades com nomes juridicos semelhantes; pendente de confirmacao cadastral.'
    'BR-EMB-0338' = 'Registro composto Saevo e Alliage; a marca Saevo esta ligada ao grupo Alliage, mas nao foi escolhida uma unica entidade juridica.'
    'BR-EMB-0342' = 'GE HealthCare Brasil: a busca primaria nao localizou CNPJ seguro para a unidade de Barueri.'
    'BR-EMB-0343' = 'Siemens Healthineers: foram localizados varios CNPJs/estabelecimentos da Siemens Healthcare, sem individualizacao segura da unidade paulista.'
    'BR-EMB-0344' = 'Registro composto Brainlab e Elekta; nao foi escolhido um unico CNPJ para as duas empresas.'
    'BR-EMB-0347' = 'Registro composto Padtec e Ideal Antenas; nao foi localizado CNPJ unico que corresponda ao registro.'
    'BR-EMB-0348' = 'Registro composto Smarter e EMS Eletronica; a busca primaria nao confirmou uma unica entidade juridica.'
    'BR-EMB-0349' = 'Registro composto PCI Componentes e Tecnomont; nao foi localizado CNPJ seguro para a empresa registrada.'
    'BR-EMB-0350' = 'Registro composto Giga Security e Multilaser; as marcas pertencem ao grupo, mas o CNPJ especifico do registro nao foi individualizado.'
    'BR-EMB-0351' = 'Viaonda RFID: o site informa CNPJ com sede em Limeira, enquanto a base registra Campinas; pendente de confirmacao da unidade.'
    'BR-EMB-0356' = 'Tacom Sistemas: a busca primaria nao localizou CNPJ seguro para a empresa em Sao Paulo.'
    'BR-EMB-0362' = 'SENAI ISI Manufatura Avancada e Microeletronica: trata-se de unidade institucional e a busca nao individualizou CNPJ proprio.'
    'BR-EMB-0363' = 'Registro composto Unicamp, Instituto Eldorado e polo Embrapii; existem entidades e CNPJs distintos e nao foi escolhido um unico CNPJ.'
}

if (($results.Count + $pendingNotes.Count) -ne $next.Count) {
    throw "Round 6 mapping does not cover all selected companies"
}

$roundLog = foreach ($row in $next) {
    $id = [string]$row.ID_Unico
    if ($results.ContainsKey($id)) {
        $hit = $results[$id]
        [pscustomobject]@{
            Rodada = 6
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
            Rodada = 6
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
        $row.Origem_Dados = Add-Token ([string]$row.Origem_Dados) 'Codex_CNPJ_R6'
        $row.Etapa_Pesquisa = Add-Token ([string]$row.Etapa_Pesquisa) 'CNPJ Codex R6'
        $oldQty = 0
        if ([int]::TryParse([string]$row.Qtd_Fontes, [ref]$oldQty)) { $row.Qtd_Fontes = [string]($oldQty + 1) }
    }
    elseif ($pendingNotes.ContainsKey($id)) {
        $row.Etapa_Pesquisa = Add-Token ([string]$row.Etapa_Pesquisa) $pendingStatus
        $row.Origem_Dados = Add-Token ([string]$row.Origem_Dados) 'Codex_CNPJ_R6_PENDENTE'
    }
}

$rows | Export-Csv -LiteralPath $outputCsv -NoTypeInformation -Encoding UTF8
$roundLog | Export-Csv -LiteralPath $logCsv -NoTypeInformation -Encoding UTF8

$allPending = @($sourcePending)
foreach ($item in ($roundLog | Where-Object { [string]$_.Status -eq $pendingStatus })) {
    $allPending += [pscustomobject]@{
        Rodada_Origem = 6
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
