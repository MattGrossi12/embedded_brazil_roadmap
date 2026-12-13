$ErrorActionPreference = 'Stop'
$root = Get-Location
$pendingStatus = 'Pendente ' + [char]0x2014 + ' busca secund' + [char]0xE1 + 'ria'
$w1 = 5,4,3,2,9,8,7,6,5,4,3,2
$w2 = 6,5,4,3,2,9,8,7,6,5,4,3,2
function Test-Cnpj([string]$cnpj) {
    $d=$cnpj-replace '\D','';if($d.Length-ne 14){return $false};$s=0
    for($i=0;$i-lt 12;$i++){$s += [int]([string]$d[$i])*$w1[$i]};$r=11-($s%11);if($r-ge 10){$r=0};if($r-ne [int]([string]$d[12])){return $false}
    $s=0;for($i=0;$i-lt 13;$i++){$s += [int]([string]$d[$i])*$w2[$i]};$r=11-($s%11);if($r-ge 10){$r=0};$r-eq [int]([string]$d[13])
}
function Add-Field([string]$current,[string]$value){if([string]::IsNullOrWhiteSpace($value)){return $current};if([string]::IsNullOrWhiteSpace($current)){return $value};if($current.Contains($value)){return $current};(($current.TrimEnd()+' ; '+$value).TrimStart(' ;'))}
function Add-Token([string]$current,[string]$token){if([string]::IsNullOrWhiteSpace($current)){return $token};if($current.Contains($token)){return $current};(($current.TrimEnd()+' + '+$token).TrimStart(' +'))}
$results=@{}
function Add-Result([string]$id,[string]$cnpj,[string]$razao){if(-not(Test-Cnpj $cnpj)){throw "Invalid CNPJ in mapping: $id / $cnpj"};$results[$id]=[pscustomobject]@{CNPJ=$cnpj;Razao=$razao;Fonte='Pesquisa orientada por subagente; fontes verificadas no recorte';Observacao='CNPJ localizado na busca orientada; registro consolidado na base principal.'}}

# R34 - Lovelace
Add-Result 'BR-EMB-1777' '93.189.694/0008-04' 'WEATHERFORD INDUSTRIA E COMERCIO LTDA.'
Add-Result 'BR-EMB-1778' '06.134.590/0001-21' 'EXPRO DO BRASIL SERVICOS LTDA.'
Add-Result 'BR-EMB-1779' '02.976.581/0006-31' 'TETRA TECHNOLOGIES DO BRASIL LTDA.'
Add-Result 'BR-EMB-1780' '08.689.024/0011-83' 'VALLOUREC SOLUCOES TUBULARES DO BRASIL S.A.'
Add-Result 'BR-EMB-1781' '60.882.628/0001-90' 'CONFAB INDUSTRIAL S.A. (ATUAL TENARISCONFAB)'
Add-Result 'BR-EMB-1782' '34.151.100/0009-98' 'SOTREQ S.A.'
Add-Result 'BR-EMB-1783' '43.474.212/0005-47' 'ALFA LAVAL LTDA.'
Add-Result 'BR-EMB-1784' '33.574.575/0003-39' 'SULZER BRASIL S.A.'
Add-Result 'BR-EMB-1785' '33.273.681/0001-10' 'FLOWSERVE DO BRASIL LTDA.'
Add-Result 'BR-EMB-1786' '61.193.074/0001-86' 'SPIRAX SARCO LTDA.'
Add-Result 'BR-EMB-1787' '62.158.480/0001-70' 'DANFOSS DO BRASIL INDUSTRIA E COMERCIO LTDA.'
Add-Result 'BR-EMB-1788' '54.823.455/0001-36' 'PARKER HANNIFIN INDUSTRIA E COMERCIO LTDA.'
Add-Result 'BR-EMB-1789' '72.908.817/0001-73' 'BOSCH REXROTH LTDA.'
Add-Result 'BR-EMB-1792' '02.263.430/0001-21' 'IFM ELECTRONIC LTDA.'
Add-Result 'BR-EMB-1793' '13.743.249/0001-39' 'KEYENCE BRASIL COMERCIO DE PRODUTOS ELETRONICOS LTDA.'
Add-Result 'BR-EMB-1794' '02.469.056/0001-15' 'PILZ DO BRASIL SISTEMAS ELETRONICOS DE SEGURANCA E AUTOMACAO INDUSTRIAL LTDA.'
Add-Result 'BR-EMB-1801' '03.837.858/0001-01' 'SCHWEITZER ENGINEERING LABORATORIES COMERCIAL LTDA.'
Add-Result 'BR-EMB-1802' '02.782.918/0001-65' 'ARTECHE EDC EQUIPAMENTOS E SISTEMAS S.A.'
Add-Result 'BR-EMB-1806' '62.158.480/0001-70' 'DANFOSS DO BRASIL INDUSTRIA E COMERCIO LTDA.'
Add-Result 'BR-EMB-1807' '54.823.455/0001-36' 'PARKER HANNIFIN INDUSTRIA E COMERCIO LTDA.'
Add-Result 'BR-EMB-1808' '72.908.817/0001-73' 'BOSCH REXROTH LTDA.'

# R35 - Ohm
Add-Result 'BR-EMB-1826' '05.876.349/0001-05' 'ONESUBSEA DO BRASIL LTDA. (ANTERIORMENTE AKER SOLUTIONS DO BRASIL LTDA.)'
Add-Result 'BR-EMB-1830' '34.307.295/0001-65' 'COMPANHIA DE GAS DO ESPIRITO SANTO - ES GAS'
Add-Result 'BR-EMB-1831' '02.709.449/0001-59' 'PETROBRAS TRANSPORTE S.A. - TRANSPETRO'
Add-Result 'BR-EMB-1833' '01.417.222/0001-77' 'MRS LOGISTICA S.A.'
Add-Result 'BR-EMB-1839' '61.338.844/0001-31' 'HONEYWELL DO BRASIL LTDA.'
Add-Result 'BR-EMB-1840' '34.776.007/0001-11' 'SIEMENS BRASIL LTDA.'

# R36 - Banach
Add-Result 'BR-EMB-1880' '55.983.274/0001-30' 'OLIDEF CZ INDUSTRIA E COMERCIO DE APARELHOS HOSPITALARES LTDA.'
Add-Result 'BR-EMB-1881' '61.374.161/0001-30' 'BAUMER S.A.'
Add-Result 'BR-EMB-1882' '59.233.783/0001-04' 'SERCON INDUSTRIA E COMERCIO DE APARELHOS MEDICOS E HOSPITALARES LTDA.'
Add-Result 'BR-EMB-1884' '50.109.271/0001-58' 'DEDINI S/A INDUSTRIAS DE BASE'
Add-Result 'BR-EMB-1886' '33.453.598/0124-82' 'RAIZEN S.A.'
Add-Result 'BR-EMB-1889' '10.394.422/0001-42' 'HYUNDAI MOTOR BRASIL MONTADORA DE AUTOMOVEIS LTDA.'
Add-Result 'BR-EMB-1890' '89.637.490/0126-66' 'KLABIN S.A.'
Add-Result 'BR-EMB-1891' '11.547.756/0001-71' 'OJI PAPEIS ESPECIAIS LTDA.'
Add-Result 'BR-EMB-1892' '17.469.701/0049-11' 'ARCELORMITTAL BRASIL S.A.'
Add-Result 'BR-EMB-1894' '33.611.500/0178-60' 'GERDAU S.A.'
Add-Result 'BR-EMB-1898' '07.419.960/0001-30' 'LIEBHERR AEROSPACE BRASIL LTDA.'
Add-Result 'BR-EMB-1899' '13.198.370/0001-27' 'AGC VIDROS DO BRASIL LTDA.'
Add-Result 'BR-EMB-1900' '54.823.455/0008-02' 'PARKER HANNIFIN INDUSTRIA E COMERCIO LTDA.'
Add-Result 'BR-EMB-1901' '12.637.366/0001-55' 'CAOA CHERY AUTOMOVEIS LTDA.'
Add-Result 'BR-EMB-1903' '54.516.661/0002-84' 'JOHNSON & JOHNSON DO BRASIL INDUSTRIA E COMERCIO DE PRODUTOS PARA SAUDE LTDA.'
Add-Result 'BR-EMB-1904' '33.000.167/0822-48' 'PETROLEO BRASILEIRO S.A. - PETROBRAS'
Add-Result 'BR-EMB-1906' '60.561.800/0041-09' 'NOVELIS DO BRASIL LTDA.'
Add-Result 'BR-EMB-1907' '42.566.752/0001-64' 'VILLARES METALS S.A.'
Add-Result 'BR-EMB-1908' '45.985.371/0001-08' '3M DO BRASIL LTDA.'
Add-Result 'BR-EMB-1910' '42.150.391/0040-87' 'BRASKEM S.A.'
Add-Result 'BR-EMB-1911' '33.000.167/0643-47' 'PETROLEO BRASILEIRO S.A. - PETROBRAS'

# R37 - Harvey
Add-Result 'BR-EMB-1929' '60.894.730/0063-08' 'USINAS SIDERURGICAS DE MINAS GERAIS S.A. - USIMINAS'
Add-Result 'BR-EMB-1930' '33.000.167/0147-57' 'PETROLEO BRASILEIRO S.A. - PETROBRAS'
Add-Result 'BR-EMB-1931' '33.958.695/0006-82' 'UNIPAR CARBOCLORO S.A.'
Add-Result 'BR-EMB-1932' '92.660.604/0157-08' 'YARA BRASIL FERTILIZANTES S.A.'
Add-Result 'BR-EMB-1938' '92.794.437/0001-62' 'METALURGICA FALLGATTER LTDA.'
Add-Result 'BR-EMB-1939' '91.693.531/0001-62' 'ASSOCIACAO PRO-ENSINO SUPERIOR EM NOVO HAMBURGO - ASPEUR'
Add-Result 'BR-EMB-1940' '95.438.412/0002-03' 'UNIVERSIDADE DE SANTA CRUZ DO SUL - UNISC'
Add-Result 'BR-EMB-1941' '33.009.911/0338-19' 'SOUZA CRUZ LTDA.'
Add-Result 'BR-EMB-1943' '92.660.604/0013-16' 'YARA BRASIL FERTILIZANTES S.A.'
Add-Result 'BR-EMB-1944' '01.640.625/0001-80' 'TECON RIO GRANDE S.A.'
Add-Result 'BR-EMB-1945' '94.845.674/0001-30' 'REFINARIA DE PETROLEO RIOGRANDENSE S.A.'

# R38 - Fermat
Add-Result 'BR-EMB-1978' '76.630.573/0002-41' 'CIA DE CIMENTO ITAMBE'
Add-Result 'BR-EMB-1980' '80.228.885/0005-43' 'IBEMA COMPANHIA BRASILEIRA DE PAPEL'
Add-Result 'BR-EMB-1981' '77.890.846/0031-94' 'COOPERATIVA AGRARIA AGROINDUSTRIAL'
Add-Result 'BR-EMB-1982' '07.689.002/0001-89' 'EMBRAER S.A.'
Add-Result 'BR-EMB-1983' '11.262.624/0001-01' 'ATECH - NEGOCIOS EM TECNOLOGIAS S.A.'
Add-Result 'BR-EMB-1984' '07.689.002/0001-89' 'EMBRAER S.A.'
Add-Result 'BR-EMB-1986' '10.318.824/0001-68' 'V2COM PARTICIPACOES LTDA.'
Add-Result 'BR-EMB-1988' '81.329.823/0008-33' 'SKA AUTOMACAO DE ENGENHARIAS LTDA.'
Add-Result 'BR-EMB-1990' '24.595.008/0001-06' 'AUTAZA TECNOLOGIA S.A.'
Add-Result 'BR-EMB-1993' '02.957.511/0001-21' 'ROHDE & SCHWARZ DO BRASIL LTDA.'
Add-Result 'BR-EMB-1994' '19.651.511/0001-00' 'KEYSIGHT TECHNOLOGIES MEDICAO BRASIL LTDA.'
Add-Result 'BR-EMB-1996' '01.784.233/0001-95' 'NATIONAL INSTRUMENTS BRAZIL LTDA.'
Add-Result 'BR-EMB-1997' '11.262.624/0001-01' 'ATECH - NEGOCIOS EM TECNOLOGIAS S.A.'
Add-Result 'BR-EMB-2000' '11.262.624/0001-01' 'ATECH - NEGOCIOS EM TECNOLOGIAS S.A.'
Add-Result 'BR-EMB-2001' '11.262.624/0001-01' 'ATECH - NEGOCIOS EM TECNOLOGIAS S.A.'
Add-Result 'BR-EMB-2002' '11.262.624/0001-01' 'ATECH - NEGOCIOS EM TECNOLOGIAS S.A.'
Add-Result 'BR-EMB-2003' '81.329.823/0001-67' 'SKA AUTOMACAO DE ENGENHARIAS LTDA.'
Add-Result 'BR-EMB-2004' '37.133.444/0001-05' 'SPIN ENGENHARIA DE AUTOMACAO LTDA.'
Add-Result 'BR-EMB-2007' '87.124.582/0001-04' 'PROCERGS - CENTRO DE TECNOLOGIA DA INFORMACAO E COMUNICACAO DO ESTADO DO RS S.A.'
Add-Result 'BR-EMB-2008' '02.016.507/0001-69' 'COMPANHIA DE GERACAO E TRANSMISSAO DE ENERGIA ELETRICA DO SUL DO BRASIL'
Add-Result 'BR-EMB-2010' '88.674.080/0001-01' 'TRAMONTINA ELETRIK S.A.'
Add-Result 'BR-EMB-2011' '88.037.668/0001-54' 'TRAMONTINA MULTI S.A.'
Add-Result 'BR-EMB-2013' '88.611.264/0001-22' 'INTRAL S.A. INDUSTRIA DE MATERIAIS ELETRICOS'
Add-Result 'BR-EMB-2015' '89.463.822/0001-12' 'LUPATECH S.A.'
Add-Result 'BR-EMB-2018' '91.013.698/0001-35' 'KEKO ACESSORIOS S.A.'
Add-Result 'BR-EMB-2019' '31.008.318/0001-42' 'GUERRA IMPLEMENTOS RODOVIARIOS S.A.'
Add-Result 'BR-EMB-2020' '03.509.978/0001-71' 'FACCHINI S.A.'

function Process-Round([int]$round,[string]$sourceCsv,[string]$sourcePendingCsv){
    $rows=@(Import-Csv -LiteralPath $sourceCsv -Encoding UTF8);$sourcePending=@(Import-Csv -LiteralPath $sourcePendingCsv -Encoding UTF8);$pendingIds=@($sourcePending|%{[string]$_.ID_Unico})
    $next=@($rows|?{[string]::IsNullOrWhiteSpace([string]$_.CNPJ)-and$pendingIds-notcontains [string]$_.ID_Unico}|select -First 50);if($next.Count-ne 50){throw "Expected 50 companies for round $round, found $($next.Count)"};$roundIds=@($next|%{[string]$_.ID_Unico})
    $log=foreach($row in $next){$id=[string]$row.ID_Unico;if($results.ContainsKey($id)){$hit=$results[$id];[pscustomobject]@{Rodada=$round;ID_Unico=$id;Empresa=$row.Empresa;UF=$row.UF;Cidade_Sede=$row.Cidade_Sede;Status='Preenchido';CNPJ=$hit.CNPJ;Razao_Social_Encontrada=$hit.Razao;Fonte=$hit.Fonte;Observacao=$hit.Observacao}}else{[pscustomobject]@{Rodada=$round;ID_Unico=$id;Empresa=$row.Empresa;UF=$row.UF;Cidade_Sede=$row.Cidade_Sede;Status=$pendingStatus;CNPJ='';Razao_Social_Encontrada='';Fonte='Busca orientada por subagente';Observacao='Nao encontrado com seguranca no recorte; encaminhado para busca secundaria.'}}}
    foreach($row in $rows){$id=[string]$row.ID_Unico;$hit=if(($roundIds-contains $id)-and$results.ContainsKey($id)){$results[$id]}else{$null};$logRow=$log|? ID_Unico -eq $id|select -First 1;if($null-ne $hit){$row.CNPJ=$hit.CNPJ;$row.Raiz_CNPJ=(($hit.CNPJ-replace '\D','').Substring(0,8));if([string]::IsNullOrWhiteSpace([string]$row.Razao_Social)){$row.Razao_Social=$hit.Razao};$row.Fontes=Add-Field ([string]$row.Fontes) $hit.Fonte;$row.Origem_Dados=Add-Token ([string]$row.Origem_Dados) ("Codex_CNPJ_R$round");$row.Etapa_Pesquisa=Add-Token ([string]$row.Etapa_Pesquisa) ("CNPJ Codex R$round");$q=0;if([int]::TryParse([string]$row.Qtd_Fontes,[ref]$q)){$row.Qtd_Fontes=[string]($q+1)}}elseif($null-ne $logRow){$row.Etapa_Pesquisa=Add-Token ([string]$row.Etapa_Pesquisa) $pendingStatus;$row.Origem_Dados=Add-Token ([string]$row.Origem_Dados) ("Codex_CNPJ_R${round}_PENDENTE")}}
    $dir=Join-Path $root ("outputs\rodada_{0:D2}_2026-12-12"-f $round);New-Item -ItemType Directory -Path $dir -Force|Out-Null;$out=Join-Path $dir ("base_unica_embarcados_brasil_v5_codex_r{0:D2}.csv"-f $round);$logPath=Join-Path $dir ("rodada_{0:D2}_cnpj_log.csv"-f $round);$pendingPath=Join-Path $dir 'pendentes_busca_secundaria.csv';$rows|Export-Csv -LiteralPath $out -NoTypeInformation -Encoding UTF8;$log|Export-Csv -LiteralPath $logPath -NoTypeInformation -Encoding UTF8
    $all=@($sourcePending);foreach($item in @($log|? Status -eq $pendingStatus)){$all+=[pscustomobject]@{Rodada_Origem=$round;ID_Unico=$item.ID_Unico;Empresa=$item.Empresa;UF=$item.UF;Cidade_Sede=$item.Cidade_Sede;Status_CNPJ=$pendingStatus;Motivo=$item.Observacao;Proxima_Acao='Buscar em fonte cadastral, municipal ou societaria especifica e confirmar a entidade juridica.'}};$all|Export-Csv -LiteralPath $pendingPath -NoTypeInformation -Encoding UTF8
    [pscustomobject]@{Round=$round;Base=$out;Pending=$pendingPath;Log=$logPath;Selected=$next.Count;Filled=@($log|? Status -eq 'Preenchido').Count;PendingRound=@($log|? Status -eq $pendingStatus).Count;PendingAggregate=$all.Count}
}
$r33=Join-Path $root 'outputs\rodada_33_2026-12-12';$summaries=@();$summaries+=Process-Round 34 (Join-Path $r33 'base_unica_embarcados_brasil_v5_codex_r33.csv') (Join-Path $r33 'pendentes_busca_secundaria.csv');$summaries+=Process-Round 35 $summaries[-1].Base $summaries[-1].Pending;$summaries+=Process-Round 36 $summaries[-1].Base $summaries[-1].Pending;$summaries+=Process-Round 37 $summaries[-1].Base $summaries[-1].Pending;$summaries+=Process-Round 38 $summaries[-1].Base $summaries[-1].Pending;$summaries|Format-Table -AutoSize|Out-String
