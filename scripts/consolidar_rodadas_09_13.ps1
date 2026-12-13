$ErrorActionPreference = 'Stop'

$root = Get-Location
$pendingStatus = 'Pendente ' + [char]0x2014 + ' busca secund' + [char]0xE1 + 'ria'
$w1 = 5,4,3,2,9,8,7,6,5,4,3,2
$w2 = 6,5,4,3,2,9,8,7,6,5,4,3,2

function Test-Cnpj([string]$cnpj) {
    $d = $cnpj -replace '\D', ''
    if ($d.Length -ne 14) { return $false }
    $sum = 0
    for ($i = 0; $i -lt 12; $i++) { $sum += [int]([string]$d[$i]) * $w1[$i] }
    $check = 11 - ($sum % 11)
    if ($check -ge 10) { $check = 0 }
    if ($check -ne [int]([string]$d[12])) { return $false }
    $sum = 0
    for ($i = 0; $i -lt 13; $i++) { $sum += [int]([string]$d[$i]) * $w2[$i] }
    $check = 11 - ($sum % 11)
    if ($check -ge 10) { $check = 0 }
    return $check -eq [int]([string]$d[13])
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
function Add-Result([string]$id, [string]$cnpj, [string]$razao) {
    if (-not (Test-Cnpj $cnpj)) { throw "Invalid CNPJ in mapping: $id / $cnpj" }
    $results[$id] = [pscustomobject]@{
        CNPJ = $cnpj
        Razao = $razao
        Fonte = 'Pesquisa orientada por subagente; fontes consultadas registradas no levantamento da rodada'
        Observacao = 'CNPJ localizado na busca orientada; registro consolidado na base principal.'
    }
}

# Darwin — primeiro recorte de 50 empresas
Add-Result 'BR-EMB-0475' '68.404.912/0003-24' 'PHOENIX CONTACT INDUSTRIA E COMERCIO LIMITADA'
Add-Result 'BR-EMB-0479' '13.743.249/0005-62' 'KEYENCE BRASIL COMERCIO DE PRODUTOS ELETRONICOS LTDA'
Add-Result 'BR-EMB-0482' '64.126.675/0005-98' 'PEPPERL+FUCHS LTDA.'
Add-Result 'BR-EMB-0486' '57.582.793/0003-83' 'FESTO BRASIL LTDA.'
Add-Result 'BR-EMB-0488' '57.029.431/0026-56' 'ATLAS COPCO BRASIL LTDA.'
Add-Result 'BR-EMB-0489' '07.083.656/0007-50' 'SANDVIK MINING AND ROCK TECHNOLOGY DO BRASIL LTDA'
Add-Result 'BR-EMB-0490' '28.763.819/0004-72' 'EPIROC BRASIL COMERCIALIZACAO DE PRODUTOS E SERVICOS PARA MINERACAO E CONSTRUCAO LTDA.'
Add-Result 'BR-EMB-0492' '04.754.557/0005-00' 'CATERPILLAR BRASIL COMERCIO DE MAQUINAS E PECAS LTDA.'
Add-Result 'BR-EMB-0493' '44.021.095/0016-81' 'LIEBHERR BRASIL LTDA.'
Add-Result 'BR-EMB-0494' '16.622.284/0001-98' 'METSO OUTOTEC BRASIL INDUSTRIA E COMERCIO LTDA.'
Add-Result 'BR-EMB-0495' '43.711.951/0004-24' 'FLSMIDTH INDUSTRIAL SOLUTIONS LTDA.'
Add-Result 'BR-EMB-0497' '08.894.666/0001-42' 'TENOVA DO BRASIL SERVICOS ESPECIALIZADOS LTDA.'
Add-Result 'BR-EMB-0499' '33.131.541/0001-08' 'COMPANHIA BRASILEIRA DE METALURGIA E MINERACAO'
Add-Result 'BR-EMB-0501' '92.660.604/0119-74' 'YARA BRASIL FERTILIZANTES S/A'
Add-Result 'BR-EMB-0503' '97.837.181/0011-19' 'DEXCO S.A.'
Add-Result 'BR-EMB-0505' '25.648.387/0001-18' 'FUNDACAO UNIVERSIDADE FEDERAL DE UBERLANDIA'
Add-Result 'BR-EMB-0506' '21.195.755/0001-69' 'UNIVERSIDADE FEDERAL DE JUIZ DE FORA'
Add-Result 'BR-EMB-0507' '25.944.455/0001-96' 'UNIVERSIDADE FEDERAL DE VICOSA'
Add-Result 'BR-EMB-0508' '22.078.679/0001-74' 'UNIVERSIDADE FEDERAL DE LAVRAS'
Add-Result 'BR-EMB-0509' '23.354.848/0001-14' 'FUNDACAO EDUCACIONAL DE PATOS DE MINAS'
Add-Result 'BR-EMB-0510' '08.689.024/0001-01' 'VALLOUREC SOLUCOES TUBULARES DO BRASIL S.A.'
Add-Result 'BR-EMB-0511' '33.390.170/0013-12' 'APERAM INOX AMERICA DO SUL S A'
Add-Result 'BR-EMB-0512' '42.278.796/0001-99' 'CELULOSE NIPO-BRASILEIRA S.A. - CENIBRA'
Add-Result 'BR-EMB-0513' '35.820.448/0030-70' 'WHITE MARTINS GASES INDUSTRIAIS LTDA'
Add-Result 'BR-EMB-0516' '18.279.158/0001-08' 'RIMA INDUSTRIAL S/A'
Add-Result 'BR-EMB-0517' '61.409.892/0009-20' 'COMPANHIA BRASILEIRA DE ALUMINIO'
Add-Result 'BR-EMB-0519' '23.063.118/0001-64' 'FUNDACAO GORCEIX'
Add-Result 'BR-EMB-0520' '23.070.659/0001-10' 'UNIVERSIDADE FEDERAL DE OURO PRETO'

# Raman — segundo recorte de 50 empresas
Add-Result 'BR-EMB-0541' '55.979.736/0010-36' 'ALLIAGE S/A INDUSTRIAS MEDICO ODONTOLOGICA'
Add-Result 'BR-EMB-0542' '48.015.119/0023-70' 'GNATUS EQUIPAMENTOS MEDICO ODONTOLOGICOS S/A'
Add-Result 'BR-EMB-0546' '01.449.930/0015-95' 'SIEMENS HEALTHCARE DIAGNOSTICOS LTDA'
Add-Result 'BR-EMB-0548' '61.185.922/0001-05' 'DRAGER DO BRASIL LTDA'
Add-Result 'BR-EMB-0562' '10.517.104/0010-12' 'FEV AMERICA LATINA LTDA.'
Add-Result 'BR-EMB-0566' '33.000.167/0001-01' 'PETROLEO BRASILEIRO S.A. - PETROBRAS'
Add-Result 'BR-EMB-0567' '11.677.441/0001-49' 'RADIX ENGENHARIA E DESENVOLVIMENTO DE SOFTWARE S.A.'
Add-Result 'BR-EMB-0568' '92.859.974/0007-39' 'ALTUS SISTEMAS DE AUTOMACAO S.A.'
Add-Result 'BR-EMB-0569' '27.718.877/0001-79' 'MIRAKULO SOFTWARE LTDA'
Add-Result 'BR-EMB-0570' '14.606.676/0001-38' 'RIO ANALYTICS SOLUCOES EM INFORMATICA E ENGENHARIA LTDA'

# Feynman — terceiro recorte de 50 empresas
Add-Result 'BR-EMB-0577' '00.444.232/0006-43' 'INDUSTRIA DE MATERIAL BELICO DO BRASIL IMBEL'
Add-Result 'BR-EMB-0578' '42.515.882/0003-30' 'NUCLEBRAS EQUIPAMENTOS PESADOS S.A.'
Add-Result 'BR-EMB-0579' '10.827.182/0001-22' 'ITAGUAI CONSTRUCOES NAVAIS S.A.'
Add-Result 'BR-EMB-0582' '23.100.444/0006-09' 'SAAB BRASIL LTDA.'
Add-Result 'BR-EMB-0584' '05.904.868/0001-30' 'KONGSBERG MARITIME DO BRASIL LTDA.'
Add-Result 'BR-EMB-0585' '36.176.600/0001-52' 'WARTSILA BRASIL LTDA.'
Add-Result 'BR-EMB-0590' '16.328.932/0001-06' 'HALLIBURTON PRODUTOS LTDA.'
Add-Result 'BR-EMB-0591' '16.328.932/0002-89' 'HALLIBURTON PRODUTOS LTDA.'
Add-Result 'BR-EMB-0592' '48.122.295/0001-03' 'TECHNIPFMC DO BRASIL LTDA.'
Add-Result 'BR-EMB-0595' '04.954.351/0001-92' 'SUBSEA 7 DO BRASIL SERVICOS LTDA.'
Add-Result 'BR-EMB-0596' '05.101.651/0001-91' 'SAIPEM DO BRASIL SERVICOS DE PETROLEO LTDA.'
Add-Result 'BR-EMB-0597' '10.409.062/0001-05' 'SBM OFFSHORE DO BRASIL LTDA.'
Add-Result 'BR-EMB-0598' '05.217.376/0001-76' 'MODEC SERVICOS DE PETROLEO DO BRASIL LTDA.'
Add-Result 'BR-EMB-0602' '46.323.754/0010-74' 'ROCKWELL AUTOMATION DO BRASIL LTDA.'
Add-Result 'BR-EMB-0607' '34.213.025/0002-76' 'FLUXO SOLUCOES INTEGRADAS LTDA.'

# Anscombe — quarto recorte de 50 empresas
Add-Result 'BR-EMB-0625' '23.274.194/0001-19' 'FURNAS CENTRAIS ELÉTRICAS S.A.'
Add-Result 'BR-EMB-0626' '02.831.210/0002-38' 'OPERADOR NACIONAL DO SISTEMA ELÉTRICO ONS'
Add-Result 'BR-EMB-0627' '42.288.886/0001-60' 'CENTRO DE PESQUISAS DE ENERGIA ELÉTRICA CEPEL'
Add-Result 'BR-EMB-0628' '72.060.999/0001-75' 'FUNDACAO COORDENACAO DE PROJETOS, PESQUISAS E ESTUDOS TECNOLOGICOS'
Add-Result 'BR-EMB-0629' '33.555.921/0001-70' 'FACULDADES CATOLICAS'
Add-Result 'BR-EMB-0630' '08.711.015/0001-70' 'INSTITUTO MILITAR DE ENGENHARIA'
Add-Result 'BR-EMB-0631' '42.441.758/0001-05' 'CENTRO FEDERAL DE EDUCACAO TECNOLOGICA CELSO SUCKOW DA FONSECA'
Add-Result 'BR-EMB-0632' '01.263.896/0004-07' 'INSTITUTO NACIONAL DE TECNOLOGIA'
Add-Result 'BR-EMB-0633' '00.662.270/0003-20' 'INSTITUTO NACIONAL DE METROLOGIA, QUALIDADE E TECNOLOGIA - INMETRO'
Add-Result 'BR-EMB-0634' '03.848.688/0001-52' 'SERVIÇO NACIONAL DE APRENDIZAGEM INDUSTRIAL - DEPARTAMENTO REGIONAL DO RIO DE JANEIRO'
Add-Result 'BR-EMB-0635' '16.701.716/0046-58' 'STELLANTIS AUTOMOVEIS BRASIL LTDA.'
Add-Result 'BR-EMB-0636' '06.020.318/0005-44' 'VOLKSWAGEN TRUCK & BUS INDÚSTRIA E COMÉRCIO DE VEÍCULOS LTDA.'
Add-Result 'BR-EMB-0639' '33.042.730/0017-71' 'COMPANHIA SIDERÚRGICA NACIONAL'
Add-Result 'BR-EMB-0640' '35.820.448/0001-36' 'WHITE MARTINS GASES INDUSTRIAIS LTDA.'
Add-Result 'BR-EMB-0643' '88.020.102/0005-43' 'DIGICON S.A. CONTROLE ELETRONICO PARA MECANICA'
Add-Result 'BR-EMB-0646' '33.033.440/0005-28' 'NCR BRASIL LTDA.'
Add-Result 'BR-EMB-0655' '05.535.694/0004-28' 'PRODATA MOBILITY BRASIL S.A.'
Add-Result 'BR-EMB-0658' '03.585.974/0003-34' 'OMNILINK TECNOLOGIA S.A.'
Add-Result 'BR-EMB-0659' '02.762.221/0004-75' 'ITURAN SISTEMAS DE MONITORAMENTO LTDA.'
Add-Result 'BR-EMB-0665' '33.067.745/0008-01' 'ERICSSON TELECOMUNICAÇÕES LTDA.'
Add-Result 'BR-EMB-0671' '03.549.807/0002-57' 'PADTEC S.A.'

# Confucius — quinto recorte de 50 empresas
Add-Result 'BR-EMB-0678' '81.054.900/0003-85' 'CONSILUX TECNOLOGIA LTDA'
Add-Result 'BR-EMB-0681' '80.590.045/0009-50' 'DATAPROM EQUIPAMENTOS E SERVICOS DE INFORMATICA INDUSTRIAL LTDA'
Add-Result 'BR-EMB-0682' '07.312.099/0002-97' 'DATALOGIC DO BRASIL LTDA'
Add-Result 'BR-EMB-0688' '88.979.042/0009-14' 'URANO IND DE BALANCAS E EQUIPAMENTOS ELETRONICOS LTDA'
Add-Result 'BR-EMB-0693' '58.295.213/0003-30' 'PHILIPS MEDICAL SYSTEMS LTDA'
Add-Result 'BR-EMB-0694' '00.029.372/0009-06' 'GE HEALTHCARE DO BRASIL COMERCIO E SERVICOS PARA EQUIPAMENTOS MEDICO-HOSPITALARES LTDA'
Add-Result 'BR-EMB-0695' '01.449.930/0009-47' 'SIEMENS HEALTHCARE DIAGNOSTICOS LTDA'
Add-Result 'BR-EMB-0703' '55.979.736/0003-07' 'DABI'
Add-Result 'BR-EMB-0705' '55.979.736/0006-50' 'ALLIAGE S/A INDUSTRIAS MEDICO ODONTOLOGICA'
Add-Result 'BR-EMB-0707' '37.109.097/0001-85' 'WEM EQUIPAMENTOS ELETRONICOS LTDA'
Add-Result 'BR-EMB-0708' '01.772.798/0005-86' 'MEDTRONIC COMERCIAL LTDA'
Add-Result 'BR-EMB-0710' '56.998.701/0012-79' 'ABBOTT LABORATORIOS DO BRASIL LTDA'
Add-Result 'BR-EMB-0711' '49.351.786/0006-95' 'BAXTER HOSPITALAR LTDA'
Add-Result 'BR-EMB-0712' '01.440.590/0007-21' 'FRESENIUS MEDICAL CARE LTDA'
Add-Result 'BR-EMB-0713' '31.673.254/0010-95' 'LABORATORIOS B. BRAUN S.A.'
Add-Result 'BR-EMB-0721' '33.131.079/0003-00' 'CARL ZEISS DO BRASIL LTDA'
Add-Result 'BR-EMB-0724' '03.290.250/0004-44' 'AGILENT TECHNOLOGIES BRASIL LTDA'
Add-Result 'BR-EMB-0726' '58.752.460/0002-37' 'SHIMADZU DO BRASIL COMERCIO LTDA'
Add-Result 'BR-EMB-0727' '00.158.141/0002-18' 'WATERS TECHNOLOGIES DO BRASIL LTDA'

function Process-Round([int]$round, [string]$sourceCsv, [string]$sourcePendingCsv) {
    $sourceRows = @(Import-Csv -LiteralPath $sourceCsv -Encoding UTF8)
    $sourcePending = @(Import-Csv -LiteralPath $sourcePendingCsv -Encoding UTF8)
    $pendingIds = @($sourcePending | ForEach-Object { [string]$_.ID_Unico })
    $next = @($sourceRows | Where-Object {
        [string]::IsNullOrWhiteSpace([string]$_.CNPJ) -and $pendingIds -notcontains [string]$_.ID_Unico
    } | Select-Object -First 50)
    if ($next.Count -ne 50) { throw "Expected 50 companies for round $round, found $($next.Count)" }
    $roundIds = @($next | ForEach-Object { [string]$_.ID_Unico })

    $roundResults = @($next | Where-Object { $results.ContainsKey([string]$_.ID_Unico) })
    if ($roundResults.Count -ne 0 -and ($roundResults.Count -ne @($results.Keys | Where-Object { $next.ID_Unico -contains $_ }).Count)) { throw "Round $round mapping mismatch" }
    $roundLog = foreach ($row in $next) {
        $id = [string]$row.ID_Unico
        if (($roundIds -contains $id) -and $results.ContainsKey($id)) {
            $hit = $results[$id]
            [pscustomobject]@{
                Rodada = $round; ID_Unico = $id; Empresa = $row.Empresa; UF = $row.UF; Cidade_Sede = $row.Cidade_Sede
                Status = 'Preenchido'; CNPJ = $hit.CNPJ; Razao_Social_Encontrada = $hit.Razao; Fonte = $hit.Fonte; Observacao = $hit.Observacao
            }
        } else {
            [pscustomobject]@{
                Rodada = $round; ID_Unico = $id; Empresa = $row.Empresa; UF = $row.UF; Cidade_Sede = $row.Cidade_Sede
                Status = $pendingStatus; CNPJ = ''; Razao_Social_Encontrada = ''; Fonte = 'Busca orientada por subagente';
                Observacao = 'Não encontrado com segurança no recorte; encaminhado para busca secundária.'
            }
        }
    }

    foreach ($row in $sourceRows) {
        $id = [string]$row.ID_Unico
        $hit = if (($roundIds -contains $id) -and $results.ContainsKey($id)) { $results[$id] } else { $null }
        $logRow = $roundLog | Where-Object { $_.ID_Unico -eq $id } | Select-Object -First 1
        if ($null -ne $hit) {
            $row.CNPJ = $hit.CNPJ
            $row.Raiz_CNPJ = (($hit.CNPJ -replace '\D', '').Substring(0, 8))
            if ([string]::IsNullOrWhiteSpace([string]$row.Razao_Social)) { $row.Razao_Social = $hit.Razao }
            $row.Fontes = Add-Field ([string]$row.Fontes) $hit.Fonte
            $row.Origem_Dados = Add-Token ([string]$row.Origem_Dados) ("Codex_CNPJ_R$round")
            $row.Etapa_Pesquisa = Add-Token ([string]$row.Etapa_Pesquisa) ("CNPJ Codex R$round")
            $oldQty = 0
            if ([int]::TryParse([string]$row.Qtd_Fontes, [ref]$oldQty)) { $row.Qtd_Fontes = [string]($oldQty + 1) }
        } elseif ($null -ne $logRow -and [string]$logRow.Status -eq $pendingStatus) {
            $row.Etapa_Pesquisa = Add-Token ([string]$row.Etapa_Pesquisa) $pendingStatus
            $row.Origem_Dados = Add-Token ([string]$row.Origem_Dados) ("Codex_CNPJ_R${round}_PENDENTE")
        }
    }

    $dir = Join-Path $root ("outputs\rodada_{0:D2}_2026-12-12" -f $round)
    New-Item -ItemType Directory -Path $dir -Force | Out-Null
    $outCsv = Join-Path $dir ("base_unica_embarcados_brasil_v5_codex_r{0:D2}.csv" -f $round)
    $logCsv = Join-Path $dir ("rodada_{0:D2}_cnpj_log.csv" -f $round)
    $pendingCsv = Join-Path $dir 'pendentes_busca_secundaria.csv'
    $sourceRows | Export-Csv -LiteralPath $outCsv -NoTypeInformation -Encoding UTF8
    $roundLog | Export-Csv -LiteralPath $logCsv -NoTypeInformation -Encoding UTF8

    $allPending = @($sourcePending)
    foreach ($item in ($roundLog | Where-Object { [string]$_.Status -eq $pendingStatus })) {
        $allPending += [pscustomobject]@{
            Rodada_Origem = $round; ID_Unico = $item.ID_Unico; Empresa = $item.Empresa; UF = $item.UF; Cidade_Sede = $item.Cidade_Sede
            Status_CNPJ = $pendingStatus; Motivo = $item.Observacao
            Proxima_Acao = 'Buscar em fonte cadastral, municipal ou societaria especifica e confirmar a entidade juridica.'
        }
    }
    $allPending | Export-Csv -LiteralPath $pendingCsv -NoTypeInformation -Encoding UTF8

    [pscustomobject]@{ Round=$round; Base=$outCsv; Log=$logCsv; Pending=$pendingCsv; Selected=$next.Count
        Filled=@($roundLog | Where-Object Status -eq 'Preenchido').Count; PendingRound=@($roundLog | Where-Object Status -eq $pendingStatus).Count
        PendingAggregate=$allPending.Count }
}

$r08 = Join-Path $root 'outputs\rodada_08_2026-12-12'
$summaries = @()
$r08Base = Join-Path $r08 'base_unica_embarcados_brasil_v5_codex_r08.csv'
$r08Pending = Join-Path $r08 'pendentes_busca_secundaria.csv'
$summaries += Process-Round 9 $r08Base $r08Pending
$summaries += Process-Round 10 $summaries[-1].Base $summaries[-1].Pending
$summaries += Process-Round 11 $summaries[-1].Base $summaries[-1].Pending
$summaries += Process-Round 12 $summaries[-1].Base $summaries[-1].Pending
$summaries += Process-Round 13 $summaries[-1].Base $summaries[-1].Pending
$summaries | Format-Table -AutoSize | Out-String
