$ErrorActionPreference = 'Stop'

$sourceCsv = Join-Path (Get-Location) 'outputs\rodada_07_2026-12-12\base_unica_embarcados_brasil_v5_codex_r07.csv'
$sourcePendingCsv = Join-Path (Get-Location) 'outputs\rodada_07_2026-12-12\pendentes_busca_secundaria.csv'
$outputDir = Join-Path (Get-Location) 'outputs\rodada_08_2026-12-12'
$outputCsv = Join-Path $outputDir 'base_unica_embarcados_brasil_v5_codex_r08.csv'
$logCsv = Join-Path $outputDir 'rodada_08_cnpj_log.csv'
$pendingCsv = Join-Path $outputDir 'pendentes_busca_secundaria.csv'
$pendingStatus = 'Pendente ' + [char]0x2014 + ' busca secund' + [char]0xE1 + 'ria'

New-Item -ItemType Directory -Path $outputDir -Force | Out-Null
$rows = @(Import-Csv -LiteralPath $sourceCsv -Encoding UTF8)
$sourcePending = @(Import-Csv -LiteralPath $sourcePendingCsv -Encoding UTF8)
$pendingIds = @($sourcePending | ForEach-Object { [string]$_.ID_Unico })
$next = @($rows | Where-Object {
    [string]::IsNullOrWhiteSpace([string]$_.CNPJ) -and $pendingIds -notcontains [string]$_.ID_Unico
} | Select-Object -First 50)

if ($next.Count -ne 50) { throw "Expected 50 companies for round 8, found $($next.Count)" }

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
Add-Result 'BR-EMB-0417' '17.161.936/0008-73' 'DELP ENGENHARIA MECANICA S/A' 'https://sistemas.meioambiente.mg.gov.br/licenciamento/site/view-externo?id=21199 ; https://delp.com.br/' 'CNPJ de estabelecimento da Delp confirmado em licenciamento ambiental; a empresa confirma sede fabril em Vespasiano.'
Add-Result 'BR-EMB-0419' '00.740.161/0001-11' 'HEXAGON MINING TECNOLOGIA E SISTEMAS LTDA' 'https://casadosdados.com.br/solucao/cnpj/hexagon-mining-tecnologia-e-sistemas-ltda-00740161000111 ; https://ibram.org.br/pdf/Portfolio_Associados-DIGITAL_v2.pdf#page=58' 'CNPJ da Hexagon Mining identificado para Belo Horizonte; o portfolio setorial confirma a operacao local.'
Add-Result 'BR-EMB-0423' '11.272.927/0001-05' 'DTI SISTEMAS LTDA' 'https://casadosdados.com.br/solucao/cnpj/dti-sistemas-ltda-11272927000105 ; https://www.ihm.com.br/contato/' 'CNPJ da DTI confirmado para Belo Horizonte em fonte cadastral; a referencia de laboratorio IoT foi mantida no registro.'
Add-Result 'BR-EMB-0427' '14.633.154/0002-06' 'ECO DIAGNOSTICA LTDA' 'https://ecodiagnostica.com.br/politica-de-privacidade/ ; https://www.saude.mg.gov.br/wp-content/uploads/2023/11/NGC-DVMC-44.-2023-28a.pdf#page=1' 'CNPJ e sede em Corinto confirmados na politica de privacidade e em documento da Secretaria de Saude de Minas Gerais.'
Add-Result 'BR-EMB-0428' '19.400.787/0001-07' 'QUIBASA QUIMICA BASICA LTDA' 'https://www.bioclin.com.br/en/ ; https://grupobioclin.com.br/institucional' 'CNPJ da entidade juridica da marca Bioclin confirmado no site oficial; fabrica em Belo Horizonte.'
Add-Result 'BR-EMB-0433' '05.488.977/0001-13' 'CONPROVE INDUSTRIA E COMERCIO DE PRODUTOS ELETROELETRONICOS LTDA' 'https://casadosdados.com.br/solucao/cnpj/conprove-industria-e-comercio-de-produtos-eletroeletronicos-ltda-05488977000113 ; https://diarioeletronicoccmg.fazenda.mg.gov.br/opendiario/opencms/system/modules/br.gov.mg.sef.diarioeletronico/elements/detalhes_decisoes.jsp?anoIntimacao=2023&idAcordao=23500232a&idIntimacao=2056&idItemIntimacao=2&idItemSessao=1&idSessao=101&nmTipoIntimacao=Comunicado&numeroIntimacao=45' 'CNPJ e sede em Uberlandia confirmados em consulta cadastral e decisao da Secretaria de Fazenda de MG.'
Add-Result 'BR-EMB-0434' '71.208.516/0001-74' 'ALGAR TELECOM S.A.' 'https://www.rad.cvm.gov.br/ENETCONSULTA/frmDownloadDocumento.aspx?CodigoInstituicao=1&Tela=99&descTipo=IPE&numProtocolo=1595490&numSequencia=1120196&numVersao=1#page=1 ; https://loja.algar.com.br/institucional/onde-estamos/' 'CNPJ e sede em Uberlandia confirmados em comunicacao a CVM e pagina institucional da Algar.'
Add-Result 'BR-EMB-0444' '26.167.898/0008-57' 'KHRONOS MONITORAMENTO ELETRONICO LTDA' 'https://grupokhronos.com.br/unidades/ ; https://guiapj.com.br/consulta-cnpj/26167898000857' 'CNPJ de filial da Khronos em Belo Horizonte confirmado na pagina de unidades e fonte cadastral.'
Add-Result 'BR-EMB-0445' '61.099.008/0029-42' 'DIMAS DE MELO PIMENTA SISTEMAS DE PONTO E ACESSO LTDA' 'https://www.escavador.com/diarios/6052541/DOMBH-MG/P/2025-04-17?page=25 ; https://camarajanuaria.mg.gov.br/site/images/contratos/contratos2014/contrato_2014_005.pdf#page=1' 'CNPJ da filial Dimep em Belo Horizonte confirmado em diario oficial e contrato publico.'
Add-Result 'BR-EMB-0450' '82.373.077/0002-52' 'TOTVS LARGE ENTERPRISE TECNOLOGIA S.A.' 'https://www.datastone.com.br/consulta/empresa/82373077000171-totvs-large-enterprise-tecnologia ; https://diariooficial.imprensaoficial.com.br/doflash/prototipo/2020/Mar%C3%A7o/25/empresarial/pdf/pg_0054.pdf#page=1' 'CNPJ de filial em Belo Horizonte identificado para a operacao TOTVS/Bematech.'
Add-Result 'BR-EMB-0453' '03.616.814/0003-05' 'INGENICO DO BRASIL LTDA' 'https://cnpjcheck.com.br/empresa/ingenico-do-brasil-ltda-03616814000305 ; https://www.econodata.com.br/consulta-empresa/03616814000143-ingenico-do-brasil-ltda' 'CNPJ de filial da Ingenico em Belo Horizonte confirmado em fonte cadastral.'
Add-Result 'BR-EMB-0457' '03.585.974/0012-25' 'OMNILINK TECNOLOGIA S.A.' 'https://indicecnpj.com.br/empresa/omnilink-tecnologia-s-a-03585974001225 ; https://raizlegal.com.br/empresa/03585974001225' 'CNPJ de filial da Omnilink em Belo Horizonte identificado em fontes cadastrais; a situacao do estabelecimento deve ser revisada na busca secundaria.'
Add-Result 'BR-EMB-0465' '06.164.639/0001-99' 'JFA ELETRONICOS INDUSTRIA E COMERCIO LTDA' 'https://loja.jfaeletronicos.com/contato ; https://registro.inmetro.gov.br/consulta/detalhe.aspx?NumeroRegistro=011081%2F2026&pag=1' 'CNPJ e endereco em Belo Horizonte confirmados no canal oficial e registro do Inmetro.'

$pendingNotes = @{
    'BR-EMB-0416' = 'Registro composto Excalibur e Avibras; a busca nao individualizou uma entidade juridica brasileira unica para a unidade de Itajuba.'
    'BR-EMB-0418' = 'Aker Solutions: a busca primaria nao localizou CNPJ seguro para a unidade de Belo Horizonte.'
    'BR-EMB-0420' = 'Registro composto Modis e Radix; nao foi escolhido um unico CNPJ para a unidade mineira.'
    'BR-EMB-0421' = 'Registro composto Smar e Chemtech; as marcas apontam entidades distintas e nao foi escolhido um unico CNPJ.'
    'BR-EMB-0422' = 'IHM Stefanini: o site confirma atendimento em Belo Horizonte, mas nao informou CNPJ da unidade.'
    'BR-EMB-0424' = 'Registro composto Sydle e Take Blip; nao foi individualizado CNPJ seguro para o laboratorio de hardware.'
    'BR-EMB-0425' = 'Registro composto Bionext e Magnamed; nao foi confirmada uma unica entidade juridica para a unidade MG.'
    'BR-EMB-0429' = 'Toth Lifecare: a politica oficial informa entidade sediada em Campo Bom/RS, sem confirmacao de unidade em Belo Horizonte.'
    'BR-EMB-0430' = 'Registro composto Transformadores Minusa e WEG; as empresas e os CNPJs sao distintos e a unidade de Betim nao foi individualizada.'
    'BR-EMB-0431' = 'Isoelectric Brasil: o CNPJ localizado corresponde a estabelecimento no Parana, sem confirmacao da unidade de Contagem.'
    'BR-EMB-0432' = 'Treetech Sistemas Digitais: a busca confirmou a marca, mas nao localizou CNPJ seguro para a unidade de Belo Horizonte.'
    'BR-EMB-0435' = 'Registro composto Sankhya e Solinftec; nao foi escolhido um unico CNPJ para a unidade de Uberlandia.'
    'BR-EMB-0436' = 'Jacto: a busca primaria nao localizou CNPJ seguro para uma unidade em Uberlandia.'
    'BR-EMB-0438' = 'CNH Industrial: a busca primaria nao localizou estabelecimento seguro em Uberlandia.'
    'BR-EMB-0439' = 'Registro composto Cargill e ADM; foram encontradas entidades e estabelecimentos distintos, sem escolha de um unico CNPJ.'
    'BR-EMB-0440' = 'Registro composto Engeselt e Energisa; o site confirma atuacao em Cataguases, mas nao localizou CNPJ seguro.'
    'BR-EMB-0441' = 'Soprano: a busca primaria confirmou a marca em Minas Gerais, mas nao localizou CNPJ seguro da unidade.'
    'BR-EMB-0442' = 'Registro composto Pado e Papaiz; nao foi escolhida uma unica entidade juridica para as fechaduras eletronicas.'
    'BR-EMB-0446' = 'TopData: foi localizado CNPJ da empresa fora de Minas Gerais, sem confirmacao de unidade em Belo Horizonte.'
    'BR-EMB-0447' = 'Henry: a busca confirmou fornecimento da marca em Belo Horizonte, mas nao localizou CNPJ seguro da unidade.'
    'BR-EMB-0448' = 'Control iD: o CNPJ confirmado para a empresa esta associado a Sao Paulo; nao foi localizada filial segura em Belo Horizonte.'
    'BR-EMB-0454' = 'Verifone: a busca primaria nao individualizou CNPJ seguro para a unidade de Belo Horizonte.'
    'BR-EMB-0455' = 'Autotrac: a busca primaria nao localizou CNPJ seguro para a unidade mineira.'
    'BR-EMB-0456' = 'Sascar: o CNPJ confirmado corresponde a sede em Barueri e nao foi confirmada unidade em Belo Horizonte.'
    'BR-EMB-0458' = 'Sighra: o CNPJ localizado corresponde a entidade com sede fora de Minas Gerais, sem confirmacao de unidade em Belo Horizonte.'
    'BR-EMB-0459' = 'Quatenus: o CNPJ localizado corresponde a sede em Joinville/SC, sem confirmacao de unidade em Belo Horizonte.'
    'BR-EMB-0460' = '3S Tecnologia: a busca confirmou a marca e o segmento, mas nao localizou CNPJ seguro para a unidade mineira.'
    'BR-EMB-0461' = 'Linear-HCS: a busca encontrou referencias de produtos, mas nao individualizou CNPJ seguro para Belo Horizonte.'
    'BR-EMB-0462' = 'PPA: o CNPJ da Motoppar foi confirmado em rodada anterior, mas nao foi localizada unidade especifica em Belo Horizonte.'
    'BR-EMB-0463' = 'Garen: o CNPJ foi confirmado em rodada anterior para a entidade em Garca, sem confirmacao de unidade em Belo Horizonte.'
    'BR-EMB-0464' = 'IPEC: foram encontrados registros de entidades com a mesma marca, sem correspondencia segura para a unidade MG.'
    'BR-EMB-0466' = 'Banda Audioparts: o CNPJ localizado nao confirmou uma unidade juridica em Belo Horizonte.'
    'BR-EMB-0467' = 'Taramps: a empresa foi identificada em rodada anterior fora de Minas Gerais; a referencia a Belo Horizonte nao confirmou filial.'
    'BR-EMB-0468' = 'Stetsom: o CNPJ confirmado em rodada anterior corresponde a unidade fora de Minas Gerais, sem filial mineira confirmada.'
    'BR-EMB-0469' = 'Soundigital: o CNPJ localizado corresponde a entidade em Gravatai/RS, sem confirmacao de unidade em Belo Horizonte.'
    'BR-EMB-0470' = 'Exatron: a politica oficial informa sede no Rio Grande do Sul, sem confirmacao da unidade de Belo Horizonte.'
    'BR-EMB-0471' = 'Full Gauge: a politica oficial informa entidade sediada fora de Minas Gerais, sem confirmacao da unidade de Belo Horizonte.'
}

if (($results.Count + $pendingNotes.Count) -ne $next.Count) {
    throw "Round 8 mapping does not cover all selected companies"
}

$roundLog = foreach ($row in $next) {
    $id = [string]$row.ID_Unico
    if ($results.ContainsKey($id)) {
        $hit = $results[$id]
        [pscustomobject]@{
            Rodada = 8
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
            Rodada = 8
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
        $row.Origem_Dados = Add-Token ([string]$row.Origem_Dados) 'Codex_CNPJ_R8'
        $row.Etapa_Pesquisa = Add-Token ([string]$row.Etapa_Pesquisa) 'CNPJ Codex R8'
        $oldQty = 0
        if ([int]::TryParse([string]$row.Qtd_Fontes, [ref]$oldQty)) { $row.Qtd_Fontes = [string]($oldQty + 1) }
    }
    elseif ($pendingNotes.ContainsKey($id)) {
        $row.Etapa_Pesquisa = Add-Token ([string]$row.Etapa_Pesquisa) $pendingStatus
        $row.Origem_Dados = Add-Token ([string]$row.Origem_Dados) 'Codex_CNPJ_R8_PENDENTE'
    }
}

$rows | Export-Csv -LiteralPath $outputCsv -NoTypeInformation -Encoding UTF8
$roundLog | Export-Csv -LiteralPath $logCsv -NoTypeInformation -Encoding UTF8

$allPending = @($sourcePending)
foreach ($item in ($roundLog | Where-Object { [string]$_.Status -eq $pendingStatus })) {
    $allPending += [pscustomobject]@{
        Rodada_Origem = 8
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
