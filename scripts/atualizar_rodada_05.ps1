$ErrorActionPreference = 'Stop'

$sourceCsv = Join-Path (Get-Location) 'outputs\inclusao_sirineo_2026-12-12\base_unica_embarcados_brasil_v5_codex_r04_sirineo.csv'
$sourcePendingCsv = Join-Path (Get-Location) 'outputs\inclusao_sirineo_2026-12-12\pendentes_busca_secundaria.csv'
$outputDir = Join-Path (Get-Location) 'outputs\rodada_05_2026-12-12'
$outputCsv = Join-Path $outputDir 'base_unica_embarcados_brasil_v5_codex_r05.csv'
$logCsv = Join-Path $outputDir 'rodada_05_cnpj_log.csv'
$pendingCsv = Join-Path $outputDir 'pendentes_busca_secundaria.csv'
$pendingStatus = 'Pendente ' + [char]0x2014 + ' busca secund' + [char]0xE1 + 'ria'

New-Item -ItemType Directory -Path $outputDir -Force | Out-Null
$rows = @(Import-Csv -LiteralPath $sourceCsv -Encoding UTF8)
$sourcePending = @(Import-Csv -LiteralPath $sourcePendingCsv -Encoding UTF8)
$pendingIds = @($sourcePending | ForEach-Object { [string]$_.ID_Unico })
$next = @($rows | Where-Object {
    [string]::IsNullOrWhiteSpace([string]$_.CNPJ) -and $pendingIds -notcontains [string]$_.ID_Unico
} | Select-Object -First 50)

if ($next.Count -ne 50) { throw "Expected 50 companies for round 5, found $($next.Count)" }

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
Add-Result 'BR-EMB-0258' '03.585.974/0001-72' 'OMNILINK TECNOLOGIA S.A.' 'https://old.omnilink.com.br/wp-content/uploads/2024/10/1.NC-Omnilink-Termo-de-Emissao-Versao-Final-27.09.2024.pdf#page=51' 'CNPJ da Omnilink Tecnologia confirmado em documento societario; sede em Barueri.'
Add-Result 'BR-EMB-0259' '03.112.879/0001-51' 'SASCAR TECNOLOGIA E SEGURANCA AUTOMOTIVA LTDA.' 'https://connectedfleet.michelin.com/pt-br/politica-de-privacidade-website ; https://go.connectedfleet.michelin.com/pt-br/lp-brasil/brand-sascar' 'CNPJ da Sascar confirmado nas paginas da Michelin Connected Fleet para a operacao em Barueri.'
Add-Result 'BR-EMB-0262' '16.613.061/0001-64' 'ITURAN SERVICOS LTDA.' 'https://ituran.com.br/seja-parceiro/' 'CNPJ da Ituran Servicos confirmado no site institucional para Sao Paulo.'
Add-Result 'BR-EMB-0263' '02.756.315/0001-99' 'TRACKER DO BRASIL LTDA' 'https://www.situacaocadastral.info/cnpj/tracker-do-brasil-ltda-02756315000199' 'CNPJ da Tracker do Brasil identificado para Sao Paulo.'
Add-Result 'BR-EMB-0264' '84.496.066/0001-04' 'PST ELETRONICA LTDA' 'https://stoneridge.com.br/contato-stoneridge-brasil/ ; https://stoneridge.com.br/politica-de-privacidade/' 'CNPJ da PST Eletronica, detentora da marca Positron, confirmado no site da Stoneridge.'
Add-Result 'BR-EMB-0269' '11.273.485/0001-03' 'TARAMPS ELECTRONICS LTDA' 'https://www.taramps.com.br/wp-content/uploads/2024/05/MN_020458_R00_HV3.000_CHIPEO_ESP.pdf#page=13' 'CNPJ da Taramps Electronics confirmado em manual do fabricante; sede em Alfredo Marcondes.'
Add-Result 'BR-EMB-0270' '61.974.911/0001-04' 'STETSOM INDUSTRIA ELETRONICA LTDA' 'https://stetsom.com.br/pt/politica-de-privacidade/' 'CNPJ da Stetsom confirmado na politica de privacidade; sede em Presidente Prudente.'
Add-Result 'BR-EMB-0276' '59.717.553/0006-17' 'GRUPO MULTI S.A.' 'https://www.gov.br/fnde/pt-br/acesso-a-informacao/acoes-e-programas/acoes/compras-governamentais/licitacoes/pregao-para-registro-de-preco-nacional/2025/pregao-eletronico-no-90007-2025/ListadeVerificaoItem2_MultiS.ADQUAL.pdf#page=126' 'Filial do Grupo Multi identificada em Extrema; CNPJ especifico da unidade fabril.'
Add-Result 'BR-EMB-0279' '46.267.514/0001-09' 'WHIRLPOOL DO BRASIL LTDA.' 'https://assets.ctfassets.net/qfxflpv0atz9/35O4ywll6LAYwV9GILxFja/913d10bc0d25f963acdd3110e89d044d/whirlpool-s.a.-_-material-publicitario-_limpa_.pdf#page=1 ; https://www.whirlpoolcorp.com/global-locations.html' 'CNPJ da Whirlpool do Brasil confirmado para a sede latino-americana em Sao Paulo.'
Add-Result 'BR-EMB-0280' '76.487.032/0002-06' 'ELECTROLUX DO BRASIL S.A.' 'https://storage.googleapis.com/bucket-sindicato-metalurgicos-sao-carlos/editais_public/ACT_Electrolux_2025_2026_f6ef9f480e/ACT_Electrolux_2025_2026_f6ef9f480e.pdf#page=5' 'CNPJ de estabelecimento da Electrolux em Sao Carlos confirmado em acordo coletivo.'
Add-Result 'BR-EMB-0281' '09.115.657/0001-79' 'MIDEA DO BRASIL AR-CONDICIONADO LTDA.' 'https://www.midea.com.br/seguranca-e-privacidade' 'CNPJ da Midea do Brasil Ar-Condicionado confirmado em pagina institucional.'
Add-Result 'BR-EMB-0282' '02.172.568/0001-15' 'DAIKIN AR CONDICIONADO BRASIL LTDA.' 'https://registro.inmetro.gov.br/consulta/detalhe.aspx?NumeroRegistro=001167%2F2021&pag=2' 'CNPJ da Daikin Ar Condicionado Brasil confirmado em registro do Inmetro.'
Add-Result 'BR-EMB-0285' '01.472.720/0001-12' 'MOTOROLA MOBILITY COMERCIO DE PRODUTOS ELETRONICOS LTDA.' 'https://www.motorola.com.br/institucional/contrato-de-compra-e-venda' 'CNPJ da Motorola Mobility confirmado no contrato da loja oficial; sede em Jaguariuna.'
Add-Result 'BR-EMB-0286' '07.275.920/0001-61' 'LENOVO TECNOLOGIA (BRASIL) LIMITADA' 'https://www.prodesp.sp.gov.br/wp-content/uploads/2025/10/SEI_0083614409_Ata-COMPLETA.pdf#page=36 ; https://www.empresaqui.com.br/detalhes-de-empresas/07275920000161-LENOVO-TECNOLOGIA-BRASIL-LIMITADA' 'CNPJ da Lenovo Tecnologia Brasil confirmado para a unidade de Indaiatuba.'
Add-Result 'BR-EMB-0287' '72.381.189/0010-01' 'DELL COMPUTADORES DO BRASIL LTDA' 'https://portal-adm.campinas.sp.gov.br/sites/default/files/secretarias/arquivos-avulsos/118/2024/08/08-150005/Of%C3%ADcio%20de%20Aceite%2002%20-%20Prefeitura%20da%20Est%C3%A2ncia%20de%20Atibaia.pdf#page=1 ; https://radardocnpj.com.br/empresa/72381189001001' 'Filial ativa da Dell em Hortolandia identificada em documento de contratacao.'
Add-Result 'BR-EMB-0288' '22.086.683/0003-46' 'HP BRASIL INDUSTRIA E COMERCIO DE EQUIPAMENTOS ELETRONICOS LTDA.' 'https://www.cjf.jus.br/cjf/transparencia-publica-1/licitacoes-e-contratos/contratos-e-aditivos/contratos-vigentes/hp-brasil-industria-e-comercio-de-equipamentos-eletronicos-ltda/outros-documentos/proposta.pdf#page=11' 'CNPJ da filial HP em Sorocaba confirmado em proposta contratual.'
Add-Result 'BR-EMB-0289' '02.765.294/0001-78' 'DIEBOLD BRASIL LTDA' 'https://captario.com.br/empresa/02765294000178 ; https://www.diebold.com.br/politica-de-privacidade/' 'CNPJ da Diebold Brasil identificado para Sao Paulo; site institucional confirma a operacao local.'
Add-Result 'BR-EMB-0290' '33.033.440/0001-02' 'NCR BRASIL LTDA' 'https://www.escavador.com/diarios/5745526/DOESP/empresarial/2023-05-31?page=7 ; https://www.gov.br/mme/pt-br/arquivos/do-25-01-2013-s1.pdf/%40%40download/file?t0ZFxeEHOLk=44VCC#page=18' 'CNPJ da NCR Brasil confirmado em ato societario e documento oficial.'
Add-Result 'BR-EMB-0292' '01.394.860/0001-10' 'VERIFONE DO BRASIL LTDA' 'https://www.verifone.com/legal/politica-de-privacidade-brazil ; https://casadosdados.com.br/solucao/cnpj/verifone-do-brasil-ltda-01394860000110' 'CNPJ da Verifone do Brasil confirmado para Sao Paulo.'
Add-Result 'BR-EMB-0294' '52.556.578/0001-22' 'ELGIN S.A.' 'https://dadosadm.mogidascruzes.sp.gov.br/media/arquivos/cb859741-e640-4d2d-8c11-fa59746464cc/CIF_001-2024_-_Certificado_de_Incentivo_Fi_OCDTyT4.pdf#page=1 ; https://raizlegal.com.br/empresa/52556578000122' 'CNPJ da Elgin confirmado para a matriz em Mogi das Cruzes.'
Add-Result 'BR-EMB-0295' '53.485.215/0001-06' 'SWEDA INFORMATICA LTDA' 'https://www.fazenda.sp.gov.br/RegimeEspecial/Consulta_Entrada/ConsultaRegimesConcedidos.aspx?cdRegime=R01028 ; https://www.cartaobndes.gov.br/cartaobndes/PaginasCartao/Catalogo.asp?Acao=DF&CTRL=&Cod=554' 'CNPJ da Sweda Informatica confirmado em cadastro fiscal e catalogo empresarial.'
Add-Result 'BR-EMB-0296' '45.170.289/0001-25' 'DARUMA TELECOMUNICACOES E INFORMATICA S.A.' 'https://www.gov.br/mme/pt-br/arquivos/do-04-05-2010-s1.pdf#page=23 ; https://www.gov.br/ibama/pt-br/acesso-a-informacao/arquivos/arquivos/01-avc-2651micros-v1-0-pdf#page=108' 'CNPJ da Daruma confirmado em documento oficial; sede historica em Taubate.'
Add-Result 'BR-EMB-0297' '61.099.008/0001-41' 'DIMAS DE MELO PIMENTA SISTEMAS DE PONTO E ACESSO LTDA' 'https://s3.amazonaws.com/downloads.dimep.com.br/LDI-211%20-%20Termo%20de%20Garantia%20-%20Rev.05%20-%2007_19%20%28Web%29.pdf#page=1 ; https://dimep.pandape.infojobs.com.br/Privacy/Index/Cookies' 'CNPJ da Dimep confirmado em documento e politica institucional.'
Add-Result 'BR-EMB-0298' '08.238.299/0001-29' 'CONTROLID IND COM DE HARD E SERV DE TECNOLOGIA LTDA' 'https://loja.controlid.com.br/' 'CNPJ da Control iD confirmado no canal oficial.'
Add-Result 'BR-EMB-0300' '61.092.565/0001-30' 'MADIS RODBEL SOLUCOES DE PONTO E ACESSO LTDA' 'https://www.gov.br/trabalho-e-emprego/pt-br/assuntos/itens-para-verificar/uncategorised/rep-registrados-no-ministerio-do-trabalho ; https://fapesp.br/13371/extrato-de-termo-de-aditamento-2-contrato-fapesp-no-0052016' 'CNPJ da Madis Rodbel confirmado em registros do Ministerio do Trabalho e Fapesp.'
Add-Result 'BR-EMB-0301' '45.876.059/0001-86' 'TOPDATA PROCESSAMENTO DE DADOS LTDA' 'https://www.escavador.com/diarios/5476574/DOESP/executivo-i/2022-03-09?page=225' 'CNPJ da TopData identificado em documento oficial de contratacao em Sao Paulo.'
Add-Result 'BR-EMB-0302' '05.653.764/0006-04' 'NICE BRASIL INDUSTRIA E COMERCIO DE ELETRONICOS E AUTOMACAO LTDA' 'https://legislacao.limeira.sp.leg.br/Limeira-SP/DecretosMunicipais/322-2023/Arquivos/1#page=1' 'CNPJ de filial da Nice Brasil confirmado em ato municipal de Limeira.'
Add-Result 'BR-EMB-0303' '52.605.821/0001-55' 'MOTOPPAR INDUSTRIA E COMERCIO DE AUTOMATIZADORES LTDA' 'https://www.ppa.com.br/brasil/termo-de-garantia-ppa' 'CNPJ da fabricante dos produtos PPA confirmado no termo de garantia oficial.'
Add-Result 'BR-EMB-0304' '13.246.724/0001-61' 'GAREN AUTOMACAO S.A.' 'https://mediador.trabalho.gov.br/sistemas/mediador/imagemAnexo/MR069274_20252025_11_06T10_50_05.pdf#page=1 ; https://suporte.segbr.com.br/hc/pt-br/article_attachments/18308191754259#page=6' 'CNPJ da Garen confirmado em documento trabalhista e termo tecnico; sede em Garca.'
Add-Result 'BR-EMB-0309' '04.034.304/0003-92' 'HDL DA AMAZONIA INDUSTRIA ELETRONICA LTDA' 'https://www.hdl.com.br/sites/default/files/downloads/roteiro_para_interligacao_de_centrais.pdf#page=1 ; https://www.legrand.com.br/sites/g/files/ocwmcr1221/files/2025-05/iso9001.pdf#page=2' 'Filial da HDL em Itu identificada em manual e certificado do grupo Legrand.'

$pendingNotes = @{
    'BR-EMB-0260' = 'Autotrac: a busca primaria nao localizou CNPJ seguro para a unidade de Barueri.'
    'BR-EMB-0261' = 'Registro composto zatix, Omint e LoJack; as marcas apontam entidades juridicas distintas e nao foi escolhido um unico CNPJ.'
    'BR-EMB-0266' = 'Registro composto Quantum e Tury; foram encontradas entidades distintas e nao foi escolhido um unico CNPJ.'
    'BR-EMB-0265' = 'Olimpus Automotive: o CNPJ localizado corresponde a Tecnologia Quantum em Sao Bernardo do Campo, sem confirmacao da localizacao Sao Paulo registrada na base.'
    'BR-EMB-0267' = 'Faaftech: o CNPJ localizado corresponde a empresa com endereco em Goiania, sem confirmacao da localizacao Sao Paulo registrada na base.'
    'BR-EMB-0268' = 'Soft Eletronica: a fonte institucional localiza a empresa fora da unidade SP indicada e nao confirmou o CNPJ da unidade.'
    'BR-EMB-0272' = 'Soundigital: foi localizado CNPJ da entidade em Gravatai/RS, mas nao foi confirmada unidade correspondente em Sao Paulo.'
    'BR-EMB-0273' = 'JFA: fontes confirmam entidades e estabelecimentos em Minas Gerais, mas nao confirmaram a unidade SP indicada.'
    'BR-EMB-0274' = 'Registro composto Hayonik e Frahm; nao foi escolhido um unico CNPJ para a unidade SP.'
    'BR-EMB-0275' = 'Registro composto Gradiente e IGB; foram identificadas entidades historicas distintas e nao foi escolhido um unico CNPJ.'
    'BR-EMB-0271' = 'Banda Audioparts: o CNPJ localizado corresponde a matriz em Paulinia, sem confirmacao da localizacao Braganca Paulista registrada na base.'
    'BR-EMB-0277' = 'Registro composto Philco e Britania; as fontes confirmam as marcas no mesmo grupo, mas nao uma unica entidade para a unidade SP.'
    'BR-EMB-0284' = 'Samsung: existem varios estabelecimentos em Campinas e a fonte primaria nao individualizou o CNPJ do P&D indicado.'
    'BR-EMB-0299' = 'Henry: o CNPJ encontrado corresponde a matriz em Pinhais/PR e nao confirma a unidade SP indicada.'
    'BR-EMB-0291' = 'Registro composto Ingenico e Worldline; a fonte localiza a entidade Ingenico em Sao Paulo e nao confirma a unidade Barueri registrada na base.'
    'BR-EMB-0305' = 'IPEC: foram encontrados CNPJs distintos para entidades com a mesma marca, sem correspondencia segura para o registro.'
    'BR-EMB-0306' = 'RGC Automacao: a busca primaria nao localizou CNPJ seguro para a empresa em Garca.'
    'BR-EMB-0307' = 'Registro composto Acton e Rossi; as marcas apontam entidades distintas e nao foi escolhido um unico CNPJ.'
    'BR-EMB-0308' = 'JFL: os CNPJs encontrados correspondem a matriz e filial em Minas Gerais, sem confirmacao da unidade SP.'
    'BR-EMB-0310' = 'Registro composto Steck e Schneider; as fontes confirmam entidades juridicas distintas e nao foi escolhido um unico CNPJ.'
}

if (($results.Count + $pendingNotes.Count) -ne $next.Count) {
    throw "Round 5 mapping does not cover all selected companies"
}

$roundLog = foreach ($row in $next) {
    $id = [string]$row.ID_Unico
    if ($results.ContainsKey($id)) {
        $hit = $results[$id]
        [pscustomobject]@{
            Rodada = 5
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
            Rodada = 5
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
        $row.Origem_Dados = Add-Token ([string]$row.Origem_Dados) 'Codex_CNPJ_R5'
        $row.Etapa_Pesquisa = Add-Token ([string]$row.Etapa_Pesquisa) 'CNPJ Codex R5'
        $oldQty = 0
        if ([int]::TryParse([string]$row.Qtd_Fontes, [ref]$oldQty)) { $row.Qtd_Fontes = [string]($oldQty + 1) }
    }
    elseif ($pendingNotes.ContainsKey($id)) {
        $row.Etapa_Pesquisa = Add-Token ([string]$row.Etapa_Pesquisa) $pendingStatus
        $row.Origem_Dados = Add-Token ([string]$row.Origem_Dados) 'Codex_CNPJ_R5_PENDENTE'
    }
}

$rows | Export-Csv -LiteralPath $outputCsv -NoTypeInformation -Encoding UTF8
$roundLog | Export-Csv -LiteralPath $logCsv -NoTypeInformation -Encoding UTF8

$allPending = @($sourcePending)
foreach ($item in ($roundLog | Where-Object { [string]$_.Status -eq $pendingStatus })) {
    $allPending += [pscustomobject]@{
        Rodada_Origem = 5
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
