$ErrorActionPreference = 'Stop'
$root = Get-Location
$w1 = 5,4,3,2,9,8,7,6,5,4,3,2
$w2 = 6,5,4,3,2,9,8,7,6,5,4,3,2
function Valid([string]$c){
    $d=$c-replace '\D','';if($d.Length-ne 14){return $false};$s=0
    for($i=0;$i-lt 12;$i++){$s+=[int]([string]$d[$i])*$w1[$i]};$r=11-($s%11);if($r-ge 10){$r=0};if($r-ne [int]([string]$d[12])){return $false}
    $s=0;for($i=0;$i-lt 13;$i++){$s+=[int]([string]$d[$i])*$w2[$i]};$r=11-($s%11);if($r-ge 10){$r=0};$r-eq [int]([string]$d[13])
}
$status='Pendente '+[char]0x2014+' busca secund'+[char]0xE1+'ria';$logs=@()
for($r=29;$r-le 33;$r++){
    $p=Join-Path $root ('outputs\rodada_{0:D2}_2026-12-12\rodada_{0:D2}_cnpj_log.csv'-f $r);$l=@(Import-Csv $p);$logs+=$l
    [pscustomobject]@{Rodada=$r;Linhas=$l.Count;Preenchidos=@($l|? Status -eq 'Preenchido').Count;Pendentes=@($l|? Status -eq $status).Count;Invalidos=@($l|?{($_.Status -eq 'Preenchido') -and -not(Valid $_.CNPJ)}).Count}
}
$final=Import-Csv (Join-Path $root 'outputs\rodada_33_2026-12-12\base_unica_embarcados_brasil_v5_codex_r33.csv');$pend=@(Import-Csv (Join-Path $root 'outputs\rodada_33_2026-12-12\pendentes_busca_secundaria.csv'))
$missing=@($final|?{[string]::IsNullOrWhiteSpace([string]$_.CNPJ)}).Count;$valid=@($final|?{(-not [string]::IsNullOrWhiteSpace([string]$_.CNPJ)) -and (Valid $_.CNPJ)}).Count;$invalid=@($final|?{(-not [string]::IsNullOrWhiteSpace([string]$_.CNPJ)) -and -not(Valid $_.CNPJ)}).Count
$notProcessed=$missing-$pend.Count;$filledCycle=@($logs|? Status -eq 'Preenchido').Count;$pendingCycle=@($logs|? Status -eq $status).Count
Write-Output ('FINAL BaseRows={0} Missing={1} ValidCNPJ={2} InvalidCNPJ={3} PendingAggregate={4} NotProcessed={5} FilledThisCycle={6} PendingThisCycle={7}' -f $final.Count,$missing,$valid,$invalid,$pend.Count,$notProcessed,$filledCycle,$pendingCycle)
$ids=@($final|% ID_Unico);Write-Output ('UniqueIDs={0} DuplicateIDs={1}' -f (@($ids|select -Unique).Count,($ids.Count-@($ids|select -Unique).Count)))
$badPending=@($pend|?{ -not [string]::IsNullOrWhiteSpace([string]$_.CNPJ)}).Count;Write-Output ('PendingWithCNPJ={0}' -f $badPending)
$base=Import-Csv (Join-Path $root 'outputs\rodada_28_2026-12-12\base_unica_embarcados_brasil_v5_codex_r28.csv');$p23=@(Import-Csv (Join-Path $root 'outputs\rodada_28_2026-12-12\pendentes_busca_secundaria.csv'));$coverage=$true
for($r=29;$r-le 33;$r++){
    $pendingIds=@($p23|% ID_Unico);$eligible=@($base|?{[string]::IsNullOrWhiteSpace([string]$_.CNPJ)-and($pendingIds-notcontains [string]$_.ID_Unico)}|select -First 50);$log=@(Import-Csv (Join-Path $root ('outputs\rodada_{0:D2}_2026-12-12\rodada_{0:D2}_cnpj_log.csv'-f $r)))
    if($eligible.Count-ne 50 -or (@($eligible|% ID_Unico)-join '|') -ne (@($log|% ID_Unico)-join '|')){$coverage=$false;Write-Output ('CoverageMismatch R{0}'-f $r)}
    $base=Import-Csv (Join-Path $root ('outputs\rodada_{0:D2}_2026-12-12\base_unica_embarcados_brasil_v5_codex_r{0:D2}.csv'-f $r));$p23=@(Import-Csv (Join-Path $root ('outputs\rodada_{0:D2}_2026-12-12\pendentes_busca_secundaria.csv'-f $r)))
}
Write-Output ('TargetCoverageOK={0}' -f $coverage)
