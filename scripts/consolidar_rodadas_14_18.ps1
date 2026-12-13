$ErrorActionPreference = 'Stop'
$root = Get-Location
$pendingStatus = 'Pendente ' + [char]0x2014 + ' busca secund' + [char]0xE1 + 'ria'
$w1 = 5,4,3,2,9,8,7,6,5,4,3,2
$w2 = 6,5,4,3,2,9,8,7,6,5,4,3,2

function Test-Cnpj([string]$cnpj) {
    $d = $cnpj -replace '\D', ''
    if ($d.Length -ne 14) { return $false }
    $sum = 0
    for ($i=0; $i -lt 12; $i++) { $sum += [int]([string]$d[$i]) * $w1[$i] }
    $check = 11 - ($sum % 11); if ($check -ge 10) { $check = 0 }
    if ($check -ne [int]([string]$d[12])) { return $false }
    $sum = 0
    for ($i=0; $i -lt 13; $i++) { $sum += [int]([string]$d[$i]) * $w2[$i] }
    $check = 11 - ($sum % 11); if ($check -ge 10) { $check = 0 }
    return $check -eq [int]([string]$d[13])
}
function Add-Field([string]$current,[string]$value) {
    if ([string]::IsNullOrWhiteSpace($value)) { return $current }
    if ([string]::IsNullOrWhiteSpace($current)) { return $value }
    if ($current.Contains($value)) { return $current }
    return (($current.TrimEnd() + ' ; ' + $value).TrimStart(' ;'))
}
function Add-Token([string]$current,[string]$token) {
    if ([string]::IsNullOrWhiteSpace($current)) { return $token }
    if ($current.Contains($token)) { return $current }
    return (($current.TrimEnd() + ' + ' + $token).TrimStart(' +'))
}

$results = @{}
function Add-Result([string]$id,[string]$cnpj,[string]$razao) {
    if (-not (Test-Cnpj $cnpj)) { throw "Invalid CNPJ in mapping: $id / $cnpj" }
    $results[$id] = [pscustomobject]@{
        CNPJ=$cnpj; Razao=$razao
        Fonte='Pesquisa orientada por subagente; fontes verificadas no recorte'
        Observacao='CNPJ localizado na busca orientada; registro consolidado na base principal.'
    }
}

# Maxwell - R14
Add-Result 'BR-EMB-0731' '03.437.141/0001-64' 'SARTORIUS DO BRASIL LTDA'
Add-Result 'BR-EMB-0732' '03.010.937/0001-36' 'EPPENDORF DO BRASIL LTDA'
Add-Result 'BR-EMB-0734' '60.039.401/0002-68' 'XYLEM BRASIL SOLUCOES PARA AGUA LTDA'
Add-Result 'BR-EMB-0735' '00.369.633/0001-71' 'CAMPBELL SCIENTIFIC DO BRASIL LTDA'
Add-Result 'BR-EMB-0736' '14.771.952/0001-13' 'VAISALA DO BRASIL LTDA'
Add-Result 'BR-EMB-0737' '03.548.170/0001-01' 'HOBECO SUDAMERICANA LTDA'
Add-Result 'BR-EMB-0738' '04.919.751/0001-67' 'HIDROMARES PROJETOS AMBIENTAIS LTDA'
Add-Result 'BR-EMB-0740' '11.677.441/0001-49' 'RADIX ENGENHARIA E DESENVOLVIMENTO DE SOFTWARE S.A.'
Add-Result 'BR-EMB-0741' '05.882.640/0003-58' 'AUTOMASAFETY CONSULTORIA INDUSTRIA E COMERCIO LTDA'
Add-Result 'BR-EMB-0742' '47.922.042/0001-43' 'SENSE ELETRONICA LTDA'
Add-Result 'BR-EMB-0743' '64.126.675/0001-64' 'PEPPERL+FUCHS LTDA'
Add-Result 'BR-EMB-0744' '68.404.912/0003-24' 'PHOENIX CONTACT INDUSTRIA E COMERCIO LIMITADA'
Add-Result 'BR-EMB-0746' '88.176.995/0001-97' 'NOVUS PRODUTOS ELETRONICOS LTDA'
Add-Result 'BR-EMB-0747' '92.859.974/0007-39' 'ALTUS SISTEMAS DE AUTOMACAO S.A.'
Add-Result 'BR-EMB-0749' '49.423.619/0001-06' 'ENDRESS+HAUSER CONTROLE E AUTOMACAO LTDA'
Add-Result 'BR-EMB-0750' '01.528.473/0001-29' 'KROHNE CONAUT INSTRUMENTACAO LTDA'
Add-Result 'BR-EMB-0751' '45.655.461/0001-30' 'MSA DO BRASIL EQUIPAMENTOS E INSTRUMENTOS DE SEGURANCA LTDA'
Add-Result 'BR-EMB-0752' '05.904.868/0001-30' 'KONGSBERG MARITIME DO BRASIL LTDA'
Add-Result 'BR-EMB-0753' '36.176.600/0001-52' 'WARTSILA BRASIL LTDA'
Add-Result 'BR-EMB-0755' '44.013.159/0031-31' 'SIEMENS ENERGY BRASIL LTDA'
Add-Result 'BR-EMB-0756' '48.600.191/0001-59' 'ROLLS-ROYCE SOLUTIONS BRASIL LTDA'
Add-Result 'BR-EMB-0757' '34.151.100/0009-98' 'SOTREQ S.A.'
Add-Result 'BR-EMB-0760' '48.600.191/0001-59' 'ROLLS-ROYCE SOLUTIONS BRASIL LTDA'
Add-Result 'BR-EMB-0762' '02.957.511/0001-21' 'ROHDE & SCHWARZ DO BRASIL LTDA'
Add-Result 'BR-EMB-0763' '88.031.539/0001-59' 'AEL SISTEMAS S.A.'
Add-Result 'BR-EMB-0765' '11.127.460/0001-00' 'ISRAEL AEROSPACE INDUSTRIES LTD'
Add-Result 'BR-EMB-0766' '07.978.782/0001-87' 'EWAVE DO BRASIL INFORMATICA LTDA'
Add-Result 'BR-EMB-0769' '02.960.701/0001-06' 'VIXTEAM CONSULTORIA E SISTEMAS S.A.'
Add-Result 'BR-EMB-0772' '11.677.441/0001-49' 'RADIX ENGENHARIA E DESENVOLVIMENTO DE SOFTWARE S.A.'
Add-Result 'BR-EMB-0775' '92.859.974/0007-39' 'ALTUS SISTEMAS DE AUTOMACAO S.A.'
Add-Result 'BR-EMB-0776' '88.176.995/0001-97' 'NOVUS PRODUTOS ELETRONICOS LTDA'

# Dirac - R15
Add-Result 'BR-EMB-0782' '46.323.754/0023-99' 'ROCKWELL AUTOMATION DO BRASIL LTDA'
Add-Result 'BR-EMB-0797' '57.582.793/0005-45' 'FESTO BRASIL LTDA'
Add-Result 'BR-EMB-0799' '57.029.431/0011-70' 'ATLAS COPCO BRASIL LTDA'
Add-Result 'BR-EMB-0800' '33.592.510/0220-42' 'VALE S.A.'
Add-Result 'BR-EMB-0801' '17.469.701/0104-82' 'ARCELORMITTAL BRASIL S.A.'
Add-Result 'BR-EMB-0802' '16.628.281/0006-76' 'SAMARCO MINERACAO S.A.'
Add-Result 'BR-EMB-0803' '16.404.287/0461-47' 'SUZANO S.A.'
Add-Result 'BR-EMB-0805' '48.122.295/0032-00' 'TECHNIPFMC DO BRASIL LTDA'
Add-Result 'BR-EMB-0806' '61.150.751/0175-88' 'PRYSMIAN CABOS E SISTEMAS DO BRASIL S.A.'
Add-Result 'BR-EMB-0807' '28.910.529/0001-61' 'FLEXIBRAS TUBOS FLEXIVEIS LTDA'
Add-Result 'BR-EMB-0811' '28.152.650/0001-71' 'EDP ESPIRITO SANTO DISTRIBUICAO DE ENERGIA S.A.'
Add-Result 'BR-EMB-0812' '28.151.363/0001-47' 'COMPANHIA ESPIRITO-SANTENSE DE SANEAMENTO - CESAN'
Add-Result 'BR-EMB-0813' '32.479.123/0001-43' 'UNIVERSIDADE FEDERAL DO ESPIRITO SANTO'
Add-Result 'BR-EMB-0814' '10.838.653/0001-06' 'INSTITUTO FEDERAL DO ESPIRITO SANTO'
Add-Result 'BR-EMB-0815' '03.810.810/0001-00' 'SERVICO NACIONAL DE APRENDIZAGEM INDUSTRIAL - DR/ES'
Add-Result 'BR-EMB-0816' '16.865.089/0001-99' 'VOLARE VEICULOS LTDA'
Add-Result 'BR-EMB-0817' '83.249.078/0001-71' 'BRAMETAL S.A.'
Add-Result 'BR-EMB-0818' '89.086.144/0012-79' 'RANDONCORP S.A.'
Add-Result 'BR-EMB-0824' '27.178.359/0036-30' 'COOPERATIVA DE LATICINIOS SELITA'
Add-Result 'BR-EMB-0825' '27.942.085/0001-83' 'COOPERATIVA AGROPECUARIA CENTRO SERRANA'
Add-Result 'BR-EMB-0826' '28.053.619/0001-83' 'CHOCOLATES GAROTO LTDA.'
Add-Result 'BR-EMB-0827' '28.053.619/0001-83' 'CHOCOLATES GAROTO LTDA.'
Add-Result 'BR-EMB-0828' '28.154.847/0003-01' 'REALCAFE SOLUVEL DO BRASIL S.A.'

# Bacon - R16
Add-Result 'BR-EMB-0832' '08.862.530/0014-75' 'TIGRE MATERIAIS E SOLUCOES PARA CONSTRUCAO LTDA.'
Add-Result 'BR-EMB-0835' '01.797.671/0001-98' 'MIZU S.A.'
Add-Result 'BR-EMB-0836' '29.067.113/0372-78' 'POLIMIX CONCRETO LTDA.'
Add-Result 'BR-EMB-0837' '35.820.448/0179-69' 'WHITE MARTINS GASES INDUSTRIAIS LTDA.'
Add-Result 'BR-EMB-0838' '00.331.788/0046-10' 'AIR LIQUIDE BRASIL LTDA.'
Add-Result 'BR-EMB-0841' '42.150.391/0033-58' 'BRASKEM S.A.'
Add-Result 'BR-EMB-0843' '33.453.598/0040-30' 'RAIZEN COMBUSTIVEIS S.A.'
Add-Result 'BR-EMB-0844' '61.602.199/0078-00' 'COMPANHIA ULTRAGAZ S.A.'
Add-Result 'BR-EMB-0845' '19.791.896/0052-42' 'SUPERGASBRAS ENERGIA LTDA.'
Add-Result 'BR-EMB-0846' '06.980.064/0102-26' 'NACIONAL GAS BUTANO DISTRIBUIDORA LTDA.'
Add-Result 'BR-EMB-0847' '27.316.538/0001-66' 'VPORTS AUTORIDADE PORTUARIA S.A.'
Add-Result 'BR-EMB-0848' '20.391.326/0001-02' 'PORTO CENTRAL COMPLEXO INDUSTRIAL PORTUARIO S.A.'
Add-Result 'BR-EMB-0849' '28.497.394/0001-54' 'PORTOCEL TERMINAL ESPECIALIZADO DE BARRA DO RIACHO S.A.'
Add-Result 'BR-EMB-0850' '42.278.291/0002-05' 'LOG-IN LOGISTICA INTERMODAL S.A.'
Add-Result 'BR-EMB-0851' '03.852.972/0030-37' 'WILSON SONS TERMINAIS E LOGISTICA LTDA.'

# Ramanujan - R17
Add-Result 'BR-EMB-0889' '03.585.974/0016-59' 'OMNILINK TECNOLOGIA S.A.'
Add-Result 'BR-EMB-0891' '02.756.315/0001-99' 'TRACKER DO BRASIL LTDA.'
Add-Result 'BR-EMB-0896' '84.496.066/0008-80' 'PST ELETRONICA LTDA.'
Add-Result 'BR-EMB-0899' '33.067.745/0059-43' 'ERICSSON TELECOMUNICACOES LTDA.'
Add-Result 'BR-EMB-0900' '01.108.177/0043-28' 'NOKIA SOLUTIONS AND NETWORKS DO BRASIL TELECOMUNICACOES LTDA.'
Add-Result 'BR-EMB-0901' '02.975.504/0007-48' 'HUAWEI DO BRASIL TELECOMUNICACOES LTDA.'
Add-Result 'BR-EMB-0903' '25.103.570/0001-38' 'PADTEC MARINE NETWORKS LTDA.'
Add-Result 'BR-EMB-0908' '58.295.213/0001-78' 'PHILIPS MEDICAL SYSTEMS LTDA.'
Add-Result 'BR-EMB-0909' '02.022.569/0010-74' 'GE HEALTHCARE CLINICAL SYSTEMS EQUIPAMENTOS MEDICOS LTDA.'
Add-Result 'BR-EMB-0910' '01.449.930/0001-90' 'SIEMENS HEALTHCARE DIAGNOSTICOS LTDA.'
Add-Result 'BR-EMB-0918' '55.979.736/0007-30' 'ALLIAGE S.A. INDUSTRIAS MEDICO ODONTOLOGICA'
Add-Result 'BR-EMB-0920' '55.979.736/0007-30' 'ALLIAGE S.A. INDUSTRIAS MEDICO ODONTOLOGICA'
Add-Result 'BR-EMB-0921' '07.404.500/0001-38' 'DETRONIX INDUSTRIA ELETRONICA LTDA.'

# Tesla - R18
Add-Result 'BR-EMB-0945' '60.864.428/0008-80' 'PRODUTOS ELETRONICOS METALTEX LTDA'
Add-Result 'BR-EMB-0952' '19.859.784/0017-01' 'DISTRIBUIDORA CUMMINS MINAS LTDA'
Add-Result 'BR-EMB-0953' '34.151.100/0033-18' 'SOTREQ S.A.'
Add-Result 'BR-EMB-0955' '17.312.448/0002-24' 'TRACBEL S.A.'
Add-Result 'BR-EMB-0956' '27.227.982/0001-05' 'VENAC VEICULOS NACIONAIS LIMITADA'
Add-Result 'BR-EMB-0957' '39.786.983/0004-11' 'VD COMERCIO DE VEICULOS LTDA'
Add-Result 'BR-EMB-0959' '23.668.907/0001-29' 'VITORIA CAMINHOES LTDA'
Add-Result 'BR-EMB-0960' '88.610.324/0005-16' 'AGRALE SOCIEDADE ANONIMA'
Add-Result 'BR-EMB-0962' '00.985.004/0004-19' 'PME MAQUINAS E EQUIPAMENTOS LTDA'
Add-Result 'BR-EMB-0967' '09.429.074/0004-65' 'INSTITUTO HARDWARE BR - HBR'
Add-Result 'BR-EMB-0968' '11.189.429/0001-95' 'CITS AMAZONAS'
Add-Result 'BR-EMB-0969' '05.994.459/0001-71' 'SIDIA INSTITUTO DE CIENCIA E TECNOLOGIA'
Add-Result 'BR-EMB-0970' '04.802.134/0002-68' 'INSTITUTO DE DESENVOLVIMENTO TECNOLOGICO'
Add-Result 'BR-EMB-0971' '04.153.540/0001-66' 'FUNDACAO CENTRO DE ANALISE, PESQUISA E INOVACAO TECNOLOGICA'
Add-Result 'BR-EMB-0972' '04.280.196/0001-76' 'UNIVERSIDADE DO ESTADO DO AMAZONAS'
Add-Result 'BR-EMB-0973' '04.378.626/0001-97' 'FUNDACAO UNIVERSIDADE DO AMAZONAS'
Add-Result 'BR-EMB-0974' '03.776.255/0006-43' 'INSTITUTO SENAI DE INOVACAO EM MICROELETRONICA'
Add-Result 'BR-EMB-0976' '00.280.273/0001-37' 'SAMSUNG ELETRONICA DA AMAZONIA LTDA'
Add-Result 'BR-EMB-0977' '00.801.450/0001-83' 'LG ELECTRONICS DA AMAZONIA LTDA'
Add-Result 'BR-EMB-0978' '07.666.567/0007-36' 'MK ELETRODOMESTICOS MONDIAL S.A.'
Add-Result 'BR-EMB-0980' '11.283.356/0002-87' 'PHILCO ELETRONICOS S.A.'
Add-Result 'BR-EMB-0981' '24.227.491/0001-76' 'TCL SEMP INDUSTRIA E COMERCIO DE ELETROELETRONICOS S.A.'
Add-Result 'BR-EMB-0985' '04.454.120/0001-10' 'FLEXTRONICS DA AMAZONIA LTDA'
Add-Result 'BR-EMB-0986' '07.637.620/0001-85' 'SALCOMP INDUSTRIAL ELETRONICA DA AMAZONIA LTDA'
Add-Result 'BR-EMB-0987' '84.501.873/0004-10' 'TUTIPLAST INDUSTRIA E COMERCIO LTDA'
Add-Result 'BR-EMB-0988' '05.156.224/0001-00' 'COELMATIC LTDA'

function Process-Round([int]$round,[string]$sourceCsv,[string]$sourcePendingCsv) {
    $rows=@(Import-Csv -LiteralPath $sourceCsv -Encoding UTF8)
    $sourcePending=@(Import-Csv -LiteralPath $sourcePendingCsv -Encoding UTF8)
    $pendingIds=@($sourcePending|%{[string]$_.ID_Unico})
    $next=@($rows|?{[string]::IsNullOrWhiteSpace([string]$_.CNPJ) -and $pendingIds -notcontains [string]$_.ID_Unico}|Select-Object -First 50)
    if($next.Count -ne 50){throw "Expected 50 companies for round $round, found $($next.Count)"}
    $roundIds=@($next|%{[string]$_.ID_Unico})
    $log=foreach($row in $next){
        $id=[string]$row.ID_Unico
        if($results.ContainsKey($id)){$hit=$results[$id];[pscustomobject]@{Rodada=$round;ID_Unico=$id;Empresa=$row.Empresa;UF=$row.UF;Cidade_Sede=$row.Cidade_Sede;Status='Preenchido';CNPJ=$hit.CNPJ;Razao_Social_Encontrada=$hit.Razao;Fonte=$hit.Fonte;Observacao=$hit.Observacao}}
        else{[pscustomobject]@{Rodada=$round;ID_Unico=$id;Empresa=$row.Empresa;UF=$row.UF;Cidade_Sede=$row.Cidade_Sede;Status=$pendingStatus;CNPJ='';Razao_Social_Encontrada='';Fonte='Busca orientada por subagente';Observacao='Nao encontrado com seguranca no recorte; encaminhado para busca secundaria.'}}
    }
    foreach($row in $rows){
        $id=[string]$row.ID_Unico
        $hit=if(($roundIds -contains $id) -and $results.ContainsKey($id)){$results[$id]}else{$null}
        $logRow=$log|? ID_Unico -eq $id|Select-Object -First 1
        if($null -ne $hit){$row.CNPJ=$hit.CNPJ;$row.Raiz_CNPJ=(($hit.CNPJ -replace '\D','').Substring(0,8));if([string]::IsNullOrWhiteSpace([string]$row.Razao_Social)){$row.Razao_Social=$hit.Razao};$row.Fontes=Add-Field ([string]$row.Fontes) $hit.Fonte;$row.Origem_Dados=Add-Token ([string]$row.Origem_Dados) ("Codex_CNPJ_R$round");$row.Etapa_Pesquisa=Add-Token ([string]$row.Etapa_Pesquisa) ("CNPJ Codex R$round");$q=0;if([int]::TryParse([string]$row.Qtd_Fontes,[ref]$q)){$row.Qtd_Fontes=[string]($q+1)}}
        elseif($null -ne $logRow){$row.Etapa_Pesquisa=Add-Token ([string]$row.Etapa_Pesquisa) $pendingStatus;$row.Origem_Dados=Add-Token ([string]$row.Origem_Dados) ("Codex_CNPJ_R${round}_PENDENTE")}
    }
    $dir=Join-Path $root ("outputs\rodada_{0:D2}_2026-12-12" -f $round);New-Item -ItemType Directory -Path $dir -Force|Out-Null
    $out=Join-Path $dir ("base_unica_embarcados_brasil_v5_codex_r{0:D2}.csv" -f $round);$logPath=Join-Path $dir ("rodada_{0:D2}_cnpj_log.csv" -f $round);$pendingPath=Join-Path $dir 'pendentes_busca_secundaria.csv'
    $rows|Export-Csv -LiteralPath $out -NoTypeInformation -Encoding UTF8;$log|Export-Csv -LiteralPath $logPath -NoTypeInformation -Encoding UTF8
    $all=@($sourcePending);foreach($item in @($log|? Status -eq $pendingStatus)){$all+=[pscustomobject]@{Rodada_Origem=$round;ID_Unico=$item.ID_Unico;Empresa=$item.Empresa;UF=$item.UF;Cidade_Sede=$item.Cidade_Sede;Status_CNPJ=$pendingStatus;Motivo=$item.Observacao;Proxima_Acao='Buscar em fonte cadastral, municipal ou societaria especifica e confirmar a entidade juridica.'}}
    $all|Export-Csv -LiteralPath $pendingPath -NoTypeInformation -Encoding UTF8
    [pscustomobject]@{Round=$round;Base=$out;Pending=$pendingPath;Log=$logPath;Selected=$next.Count;Filled=@($log|? Status -eq 'Preenchido').Count;PendingRound=@($log|? Status -eq $pendingStatus).Count;PendingAggregate=$all.Count}
}

$r13=Join-Path $root 'outputs\rodada_13_2026-12-12';$summaries=@()
$summaries+=Process-Round 14 (Join-Path $r13 'base_unica_embarcados_brasil_v5_codex_r13.csv') (Join-Path $r13 'pendentes_busca_secundaria.csv')
$summaries+=Process-Round 15 $summaries[-1].Base $summaries[-1].Pending
$summaries+=Process-Round 16 $summaries[-1].Base $summaries[-1].Pending
$summaries+=Process-Round 17 $summaries[-1].Base $summaries[-1].Pending
$summaries+=Process-Round 18 $summaries[-1].Base $summaries[-1].Pending
$summaries|Format-Table -AutoSize|Out-String
