$ErrorActionPreference='Stop'
$root=Get-Location
$pendingStatus='Pendente '+[char]0x2014+' busca secund'+[char]0xE1+'ria'
$w1=5,4,3,2,9,8,7,6,5,4,3,2;$w2=6,5,4,3,2,9,8,7,6,5,4,3,2
function Test-Cnpj([string]$x){$d=$x-replace '\D','';if($d.Length-ne 14){return $false};$s=0;for($i=0;$i-lt 12;$i++){$s+=[int]([string]$d[$i])*$w1[$i]};$r=11-($s%11);if($r-ge 10){$r=0};if($r-ne [int]([string]$d[12])){return $false};$s=0;for($i=0;$i-lt 13;$i++){$s+=[int]([string]$d[$i])*$w2[$i]};$r=11-($s%11);if($r-ge 10){$r=0};$r-eq [int]([string]$d[13])}
function Add-Field([string]$a,[string]$b){if([string]::IsNullOrWhiteSpace($b)){return $a};if([string]::IsNullOrWhiteSpace($a)){return $b};if($a.Contains($b)){return $a};($a.TrimEnd()+' ; '+$b).TrimStart(' ;')}
function Add-Token([string]$a,[string]$b){if([string]::IsNullOrWhiteSpace($a)){return $b};if($a.Contains($b)){return $a};($a.TrimEnd()+' + '+$b).TrimStart(' +')}
$results=@{}
function Add-Result([string]$id,[string]$cnpj,[string]$razao){if(-not(Test-Cnpj $cnpj)){throw "Invalid CNPJ: $id / $cnpj"};$script:results[$id]=[pscustomobject]@{CNPJ=$cnpj;Razao=$razao;Fonte='Pesquisa orientada por subagente; fontes verificadas no recorte';Observacao='CNPJ localizado na busca orientada; registro consolidado na base principal.'}}

# R40 - Turing
Add-Result 'BR-EMB-2081' '29.958.609/0004-00' 'NIDEC GLOBAL APPLIANCE BRASIL LTDA.'
Add-Result 'BR-EMB-2082' '86.046.448/0001-61' 'CONDOR S.A.'
Add-Result 'BR-EMB-2094' '83.661.074/0001-04' 'FUNDACAO EDUCACIONAL DE CRICIUMA'
Add-Result 'BR-EMB-2095' '84.592.369/0001-20' 'FUNDACAO UNIVERSIDADE DO OESTE DE SANTA CATARINA'
Add-Result 'BR-EMB-2123' '58.900.754/0001-88' 'LANDIS+GYR EQUIPAMENTOS DE MEDICAO LTDA.'

# R41 - Avicenna
Add-Result 'BR-EMB-2134' '85.070.068/0001-08' 'GONCALVES & TORTOLA S/A'
Add-Result 'BR-EMB-2135' '00.993.264/0001-93' 'INTEGRADA COOPERATIVA AGROINDUSTRIAL'
Add-Result 'BR-EMB-2136' '78.588.415/0001-15' 'COMPANHIA CACIQUE DE CAFE SOLUVEL'
Add-Result 'BR-EMB-2139' '03.776.284/0001-09' 'SERVICO NACIONAL DE APRENDIZAGEM INDUSTRIAL - SENAI'
Add-Result 'BR-EMB-2140' '10.652.179/0001-15' 'INSTITUTO FEDERAL DE EDUCACAO, CIENCIA E TECNOLOGIA DO PARANA'
Add-Result 'BR-EMB-2151' '07.654.943/0001-87' 'MECTRON - ENGENHARIA, INDUSTRIA E COMERCIO S.A.'
Add-Result 'BR-EMB-2152' '45.218.484/0001-88' 'GESPI INDUSTRIA E COMERCIO DE EQUIPAMENTOS AERONAUTICOS LTDA'
Add-Result 'BR-EMB-2153' '55.763.775/0001-00' 'ELEB EQUIPAMENTOS LTDA'
Add-Result 'BR-EMB-2157' '29.739.737/0001-02' 'ELEVADORES OTIS LTDA'
Add-Result 'BR-EMB-2158' '00.028.986/0001-08' 'ELEVADORES ATLAS SCHINDLER LTDA.'
Add-Result 'BR-EMB-2159' '46.550.505/0006-35' 'MITSUBISHI ELECTRIC DO BRASIL COMERCIO E SERVICOS LTDA.'
Add-Result 'BR-EMB-2160' '08.515.495/0001-01' 'MOTOMAN ROBOTICA DO BRASIL LTDA'
Add-Result 'BR-EMB-2161' '48.763.155/0001-06' 'KUKA ROBOTER DO BRASIL LTDA'
Add-Result 'BR-EMB-2162' '02.270.974/0001-10' 'FANUC SOUTH AMERICA EQUIPAMENTOS DE AUTOMACAO E SERVICOS LTDA.'
Add-Result 'BR-EMB-2166' '40.331.350/0001-55' 'COMAU DO BRASIL AUTOMACAO E SERVICOS INDUSTRIAIS LTDA'
Add-Result 'BR-EMB-2171' '61.193.074/0001-86' 'SPIRAX SARCO LTDA.'
Add-Result 'BR-EMB-2172' '62.158.480/0001-70' 'DANFOSS DO BRASIL INDUSTRIA E COMERCIO LTDA.'
Add-Result 'BR-EMB-2173' '72.908.817/0001-73' 'BOSCH REXROTH LTDA.'
Add-Result 'BR-EMB-2175' '50.981.018/0003-51' 'SEW-EURODRIVE BRASIL LTDA.'

# R43 - Franklin
Add-Result 'BR-EMB-2231' '08.585.033/0003-14' 'MOBIS BRASIL FABRICACAO DE AUTO PECAS LTDA.'
Add-Result 'BR-EMB-2233' '01.340.384/0001-54' 'AUTOLIV DO BRASIL LTDA.'
Add-Result 'BR-EMB-2234' '60.857.349/0012-29' 'ZF AUTOMOTIVE BRASIL LTDA.'
Add-Result 'BR-EMB-2237' '56.167.091/0001-09' 'MAHLE BEHR GERENCIAMENTO TERMICO BRASIL LTDA.'
Add-Result 'BR-EMB-2239' '25.043.386/0001-40' 'PHINIA DELPHI BRASIL LTDA.'
Add-Result 'BR-EMB-2240' '00.001.180/0001-26' 'CENTRAIS ELETRICAS BRASILEIRAS S.A. - ELETROBRAS'
Add-Result 'BR-EMB-2242' '01.637.895/0088-93' 'VOTORANTIM CIMENTOS S.A.'
Add-Result 'BR-EMB-2243' '62.258.884/0025-03' 'INTERCEMENT BRASIL S.A.'
Add-Result 'BR-EMB-2244' '60.869.336/0081-00' 'CSN CIMENTOS BRASIL S.A.'
Add-Result 'BR-EMB-2245' '61.064.838/0001-33' 'SAINT-GOBAIN DO BRASIL PRODUTOS INDUSTRIAIS E PARA CONSTRUCAO LTDA.'
Add-Result 'BR-EMB-2246' '17.500.224/0002-46' 'USIMINAS MECANICA S.A.'
Add-Result 'BR-EMB-2248' '35.820.448/0133-86' 'WHITE MARTINS GASES INDUSTRIAIS LTDA.'
Add-Result 'BR-EMB-2249' '33.592.510/0447-98' 'VALE S.A.'
Add-Result 'BR-EMB-2251' '21.040.001/0001-30' 'UNIVERSIDADE FEDERAL DE ITAJUBA'
Add-Result 'BR-EMB-2252' '02.359.572/0003-59' 'ANGLO AMERICAN MINERIO DE FERRO BRASIL S.A.'
Add-Result 'BR-EMB-2254' '42.416.651/0008-83' 'NEXA RECURSOS MINERAIS S.A.'
Add-Result 'BR-EMB-2255' '16.521.601/0001-80' 'CODEME ENGENHARIA S.A.'
Add-Result 'BR-EMB-2256' '01.178.298/0020-50' 'FAURECIA AUTOMOTIVE DO BRASIL LTDA.'
Add-Result 'BR-EMB-2257' '02.645.941/0009-65' 'OPMOBILITY EXTERIOR DO BRASIL LTDA.'
Add-Result 'BR-EMB-2259' '16.694.812/0001-14' 'TEKSID DO BRASIL LTDA.'
Add-Result 'BR-EMB-2260' '24.502.351/0007-54' 'PIRELLI COMERCIAL DE PNEUS BRASIL LTDA.'
Add-Result 'BR-EMB-2262' '07.624.772/0001-43' 'PARQUE TECNOLOGICO DE BELO HORIZONTE'
Add-Result 'BR-EMB-2263' '26.269.977/0001-00' 'FUNDACAO BIOMINAS'
Add-Result 'BR-EMB-2269' '11.472.927/0001-40' 'GAS NATURAL ACU S.A.'
Add-Result 'BR-EMB-2271' '09.309.027/0001-35' 'PERENCO PETROLEO E GAS DO BRASIL LTDA.'
Add-Result 'BR-EMB-2272' '07.864.634/0003-01' 'BRAM OFFSHORE TRANSPORTES MARITIMOS LTDA.'
Add-Result 'BR-EMB-2274' '03.562.124/0001-59' 'WILSON SONS SERVICOS MARITIMOS LTDA.'
Add-Result 'BR-EMB-2276' '07.526.557/0068-17' 'AMBEV S.A.'

function Process-Round([int]$round,[string]$sourceCsv,[string]$sourcePendingCsv){
  $rows=@(Import-Csv -LiteralPath $sourceCsv -Encoding UTF8);$old=@(Import-Csv -LiteralPath $sourcePendingCsv -Encoding UTF8);$oldIds=@($old|%{[string]$_.ID_Unico})
  $next=@($rows|?{[string]::IsNullOrWhiteSpace([string]$_.CNPJ)-and$oldIds-notcontains [string]$_.ID_Unico}|select -First 50);if($next.Count-ne 50){throw "Expected 50 for R$round, found $($next.Count)"};$roundIds=@($next|%{[string]$_.ID_Unico})
  $log=foreach($row in $next){$id=[string]$row.ID_Unico;if($results.ContainsKey($id)){$h=$results[$id];[pscustomobject]@{Rodada=$round;ID_Unico=$id;Empresa=$row.Empresa;UF=$row.UF;Cidade_Sede=$row.Cidade_Sede;Status='Preenchido';CNPJ=$h.CNPJ;Razao_Social_Encontrada=$h.Razao;Fonte=$h.Fonte;Observacao=$h.Observacao}}else{[pscustomobject]@{Rodada=$round;ID_Unico=$id;Empresa=$row.Empresa;UF=$row.UF;Cidade_Sede=$row.Cidade_Sede;Status=$pendingStatus;CNPJ='';Razao_Social_Encontrada='';Fonte='Busca orientada por subagente';Observacao='Nao encontrado com seguranca no recorte; encaminhado para busca secundaria.'}}}
  foreach($row in $rows){$id=[string]$row.ID_Unico;$h=if(($roundIds-contains $id)-and$results.ContainsKey($id)){$results[$id]}else{$null};$lr=$log|? ID_Unico -eq $id|select -First 1;if($null-ne $h){$row.CNPJ=$h.CNPJ;$row.Raiz_CNPJ=(($h.CNPJ-replace '\D','').Substring(0,8));if([string]::IsNullOrWhiteSpace([string]$row.Razao_Social)){$row.Razao_Social=$h.Razao};$row.Fontes=Add-Field ([string]$row.Fontes) $h.Fonte;$row.Origem_Dados=Add-Token ([string]$row.Origem_Dados) ("Codex_CNPJ_R$round");$row.Etapa_Pesquisa=Add-Token ([string]$row.Etapa_Pesquisa) ("CNPJ Codex R$round");$q=0;if([int]::TryParse([string]$row.Qtd_Fontes,[ref]$q)){$row.Qtd_Fontes=[string]($q+1)}}elseif($null-ne $lr){$row.Etapa_Pesquisa=Add-Token ([string]$row.Etapa_Pesquisa) $pendingStatus;$row.Origem_Dados=Add-Token ([string]$row.Origem_Dados) ("Codex_CNPJ_R${round}_PENDENTE")}}
  $dir=Join-Path $root ("outputs\rodada_{0:D2}_2026-12-12"-f $round);New-Item -ItemType Directory -Path $dir -Force|Out-Null;$out=Join-Path $dir ("base_unica_embarcados_brasil_v5_codex_r{0:D2}.csv"-f $round);$lp=Join-Path $dir ("rodada_{0:D2}_cnpj_log.csv"-f $round);$pp=Join-Path $dir 'pendentes_busca_secundaria.csv';$rows|Export-Csv -LiteralPath $out -NoTypeInformation -Encoding UTF8;$log|Export-Csv -LiteralPath $lp -NoTypeInformation -Encoding UTF8
  $all=@($old);foreach($item in @($log|? Status -eq $pendingStatus)){$all+=[pscustomobject]@{Rodada_Origem=$round;ID_Unico=$item.ID_Unico;Empresa=$item.Empresa;UF=$item.UF;Cidade_Sede=$item.Cidade_Sede;Status_CNPJ=$pendingStatus;Motivo=$item.Observacao;Proxima_Acao='Buscar em fonte cadastral, municipal ou societaria especifica e confirmar a entidade juridica.'}};$all|Export-Csv -LiteralPath $pp -NoTypeInformation -Encoding UTF8
  [pscustomobject]@{Round=$round;Base=$out;Pending=$pp;Log=$lp;Selected=$next.Count;Filled=@($log|? Status -eq 'Preenchido').Count;PendingRound=@($log|? Status -eq $pendingStatus).Count;PendingAggregate=$all.Count}
}
$r38=Join-Path $root 'outputs\rodada_38_2026-12-12';$s=@();$s+=Process-Round 39 (Join-Path $r38 'base_unica_embarcados_brasil_v5_codex_r38.csv') (Join-Path $r38 'pendentes_busca_secundaria.csv');$s+=Process-Round 40 $s[-1].Base $s[-1].Pending;$s+=Process-Round 41 $s[-1].Base $s[-1].Pending;$s+=Process-Round 42 $s[-1].Base $s[-1].Pending;$s+=Process-Round 43 $s[-1].Base $s[-1].Pending;$s|Format-Table -AutoSize|Out-String
