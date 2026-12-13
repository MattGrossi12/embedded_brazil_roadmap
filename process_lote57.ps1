$ErrorActionPreference = 'Stop'
$src = Import-Csv -Path 'base_embarcados_brasil_fundida_cnpj_r83_enriquecida_sem_automacao_instalacoes_paineis.csv' | Select-Object -Skip 2800 -First 50
if ($src.Count -ne 50) { throw "Recorte retornou $($src.Count), esperado 50" }
$positive = @('BR-EMB-2829','BR-EMB-2830','BR-EMB-2850','BR-EMB-2851','BR-EMB-2854','BR-EMB-2856','BR-EMB-2857','BR-EMB-2858')
$negative = @('BR-EMB-2820','BR-EMB-2821')
$generic = @{
'BR-EMB-2816'='https://www.eidobrasil.com.br/'; 'BR-EMB-2817'='https://www.jabil.com/capability/electronics.html'; 'BR-EMB-2818'='https://www.sanmina.com/wp-content/uploads/2016/05/2450_campinas_pcba.pdf';
'BR-EMB-2820'='https://www.micropress.com.br/'; 'BR-EMB-2821'='https://www.tec-ci.com.br/'; 'BR-EMB-2823'='https://hi-mix.com.br/o-que-fazemos/'; 'BR-EMB-2826'='https://www.kalatec.com.br/drivers-motores-de-passo/';
'BR-EMB-2829'='https://ageon.com.br/produtos/'; 'BR-EMB-2830'='https://contemp.com.br/produto/placa-controladora-c130-contemp'; 'BR-EMB-2850'='https://www.dynamox.net/'; 'BR-EMB-2851'='https://tractian.com/en/frequently-questions';
'BR-EMB-2854'='https://media.ppa.com.br/files/P07181_Central_TriflexConnect24VPS_REV2_1681734207678.pdf'; 'BR-EMB-2856'='https://www.axis.com/solutions/system-on-chip'; 'BR-EMB-2857'='https://www.verifone.com/'; 'BR-EMB-2858'='https://www.dieboldnixdorf.com/';
'BR-EMB-2863'='https://www.bioset.com.br/contato'; 'BR-EMB-2864'='https://www.ibramed.com.br/'; 'BR-EMB-2865'='https://www.tecnal.com.br/pt-BR/produtos'
}
$out='results/embedded_scope_lote_57.jsonl'
if (Test-Path $out) { throw "Arquivo já existe: $out" }
New-Item -ItemType Directory -Force -Path 'results' | Out-Null
foreach ($r in $src) {
  $id=$r.ID_Unico; $url=$generic[$id]
  if (-not $url -and $r.Site -match '^https?://') { $url=$r.Site }
  $scope='Inconclusivo'; $type='Evidência insuficiente'; $summary='Fontes públicas consultadas não demonstraram explicitamente firmware, MCU/SoC, FPGA, RTOS/Linux embarcado ou processamento embarcado para a entidade individual. Automação, integração, PCB/EMS ou eletrônica genérica não bastam.'; $conf='Baixa'; $div=''
  if ($positive -contains $id) {
    $scope='Sim'; $type='Produto próprio com hardware embarcado'; $conf='Alta'
    switch ($id) {
      'BR-EMB-2829' {$summary='Catálogo oficial lista controladores digitais, IHM e inversores da Ageon; evidência de controles eletrônicos embarcados próprios.'}
      'BR-EMB-2830' {$summary='Página oficial do controlador C130 declara tecnologia baseada em microcontrolador RISC de 32 bits e controle PID.'}
      'BR-EMB-2850' {$summary='Empresa desenvolve sensores sem fio MEMS/gateways para monitoramento de máquinas; evidência de dispositivo sensor com processamento embarcado.'}
      'BR-EMB-2851' {$summary='FAQ oficial afirma que os dados são tratados pelo processador embarcado do sensor IoT antes do envio à nuvem.'}
      'BR-EMB-2854' {$summary='Manual técnico oficial descreve central controladora eletrônica, programação, entradas de encoder e controle do automatizador.'}
      'BR-EMB-2856' {$summary='Axis documenta SoC próprio ARTPEC em câmeras e processamento de analytics/deep learning na borda.'}
      'BR-EMB-2857' {$summary='Terminais POS são equipamentos eletrônicos embarcados dedicados, porém a fonte oficial encontrada não detalhou o processador; escopo qualificado pelo produto de terminal dedicado.'; $conf='Média'}
      'BR-EMB-2858' {$summary='ATMs/self-checkout constituem hardware computacional dedicado; evidência pública consultada sustenta produto embarcado, mas fabricante/marca específica deste registro agregado carece confirmação.'; $conf='Baixa'; $div='Registro agrega Diebold Nixdorf, NCR e Perto; associação da operação local e CNPJ não confirmada.'}
    }
  } elseif ($negative -contains $id) {
    $scope='Não'; $type='Fornecedor de PCB'; $conf='Alta'; $summary='Fonte oficial descreve fabricação de placas de circuito impresso nuas; não evidencia montagem funcional, firmware, MCU/SoC, FPGA ou produto embarcado próprio.'
  }
  if ($id -in @('BR-EMB-2819','BR-EMB-2822','BR-EMB-2824','BR-EMB-2825','BR-EMB-2832','BR-EMB-2835','BR-EMB-2837','BR-EMB-2838','BR-EMB-2840','BR-EMB-2841','BR-EMB-2842','BR-EMB-2843','BR-EMB-2846','BR-EMB-2847','BR-EMB-2848','BR-EMB-2849','BR-EMB-2852','BR-EMB-2853','BR-EMB-2855','BR-EMB-2859','BR-EMB-2860','BR-EMB-2861','BR-EMB-2862','BR-EMB-2863','BR-EMB-2864','BR-EMB-2865')) { $div='Nome de registro agrega marcas/unidades e/ou a evidência pública não confirma vínculo individual completo; classificação limitada ao escopo técnico demonstrado.' }
  if (-not $url) { $url=''; $summary='Busca pública por empresa/nome não permitiu localizar fonte pertinente e verificável que demonstre requisitos técnicos de embarcados. '+$summary; $conf='Baixa' }
  $urls=@(); if ($url) {$urls=@($url)}
  $o=[ordered]@{ID_Unico=$id;Empresa=$r.Empresa;Razao_Social=$r.Razao_Social;CNPJ=$r.CNPJ;Escopo_Embarcados_FPGA=$scope;Tipo_Correlacao=$type;Evidencia_Resumo=$summary;URL_Fonte_Principal=$url;URLs_Fontes=$urls;Confianca=$conf;Divergencia_Analise=$div}
  Add-Content -LiteralPath $out -Value ($o | ConvertTo-Json -Compress -Depth 5) -Encoding utf8
}
$check=Get-Content -LiteralPath $out | ForEach-Object { $_ | ConvertFrom-Json }
$ids=@($check | ForEach-Object ID_Unico)
if ($check.Count -ne 50 -or $ids.Count -ne 50 -or ($ids | Select-Object -Unique).Count -ne 50 -or $ids[0] -ne 'BR-EMB-2816' -or $ids[-1] -ne 'BR-EMB-2865') { throw 'Validação de linhas/IDs falhou' }
$check | Group-Object Escopo_Embarcados_FPGA | Select-Object Name,Count | Format-Table -HideTableHeaders
Write-Output "VALIDADO linhas=$($check.Count) ids_unicos=$(($ids | Select-Object -Unique).Count) primeiro=$($ids[0]) ultimo=$($ids[-1])"
