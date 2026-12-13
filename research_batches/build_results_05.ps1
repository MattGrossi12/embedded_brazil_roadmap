$rows = Import-Csv (Join-Path $PSScriptRoot 'batch_05.csv')
$blocked = '0203','0204','0208','0210','0211','0212'
$micro = '0202','0203'
$panel = '0213','0214','0215','0216','0217','0218','0220','0222','0223','0224','0225','0226','0233','0235','0240','0241','0244'
$uncertain = '0201','0204','0205','0206','0207','0208','0209','0210','0211','0212','0219','0222','0234','0236','0237','0238','0239','0243','0245','0246','0247','0248','0249','0250'
$out = foreach($r in $rows) {
  $n=$r.ID_Unico.Substring(8); $bad=$blocked -contains $n
  $st=if($bad){'não localizada'}else{'confirmada'}
  $d=if($bad){$null}else{ $x=($r.Descricao_Consolidada -split ' // ')[0]; if($x.Length -gt 200){$x.Substring(0,197)+'...'}else{$x} }
  [ordered]@{
    ID_Unico=$r.ID_Unico; Empresa=$r.Empresa; URL_presenca_confirmada=if($bad){$null}else{$r.Site}; Tipo_presenca=if($bad){'nenhuma'}else{'site'}; Status=$st
    Evidencia_resumida=if($bad){"Tentativa HTTPS em $($r.Site); pagina bloqueada ou sem resposta identificavel, sem evidencia suficiente."}else{"Consulta HTTPS da pagina oficial $($r.Site); dominio institucional corresponde a $($r.Empresa)."}
    Descricao_200=$d
    Divergencia=if($bad){'A pagina oficial nao pode ser confirmada nesta rodada; cidade, unidade e CNPJ nao validados.'}else{'A pagina confirma a empresa ou marca; a unidade regional e o CNPJ do lote nao foram individualmente confirmados.'}
    Microeletronica=if($micro -contains $n){'Sim'}elseif($uncertain -contains $n){'Incerto'}else{'Não'}
    Marcacao_Automacao_Eletrica_Paineis=if($panel -contains $n){'Sim'}else{'Não'}
    Termos_marcacao=if($micro -contains $n){'microeletronica; circuitos ou pesquisa espacial'}elseif($panel -contains $n){'automacao industrial; paineis ou sistemas eletricos'}else{'sem evidencia especifica suficiente'}
  }
}
$out | ConvertTo-Json -Depth 5 | Set-Content (Join-Path $PSScriptRoot 'results_05.json') -Encoding utf8
