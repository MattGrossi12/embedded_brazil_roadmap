$ErrorActionPreference = 'Stop'

$baseCsv = Join-Path (Get-Location) 'outputs\rodada_04_2026-12-12\base_unica_embarcados_brasil_v5_codex_r04.csv'
$pendingCsv = Join-Path (Get-Location) 'outputs\rodada_04_2026-12-12\pendentes_busca_secundaria.csv'
$outputDir = Join-Path (Get-Location) 'outputs\inclusao_sirineo_2026-12-12'
$outputCsv = Join-Path $outputDir 'base_unica_embarcados_brasil_v5_codex_r04_sirineo.csv'
$logCsv = Join-Path $outputDir 'inclusao_sirineo_log.csv'
$outputPendingCsv = Join-Path $outputDir 'pendentes_busca_secundaria.csv'

$id = 'BR-EMB-CODEX-SIRINEO-0001'
$cnpj = '40.203.514/0001-69'
$raiz = '40203514'
$primarySource = 'https://compiler.sirineothings.io'
$companySource = 'https://sirineotechnologies.com/'
$registrySource = 'https://empresas.serasaexperian.com.br/consulta-gratis/SIRINEO-TECHNOLOGIES-LTDA-ME-40203514000169'
$sourceList = ($primarySource + ' ; ' + $companySource + ' ; ' + $registrySource)
$city = 'Goi' + [char]0xE2 + 'nia'
$notIdentified = 'N' + [char]0xE3 + 'o identificado'
$classOwn = 'Empresas que produzem suas solu' + [char]0xE7 + [char]0xF5 + 'es para comercializar livremente'
$segment = 'Compilador cloud e grava' + [char]0xE7 + [char]0xE3 + 'o USB/OTG; sistemas embarcados, IoT e educa' + [char]0xE7 + [char]0xE3 + 'o tecnol' + [char]0xF3 + 'gica'
$description = 'Plataforma SiriNEO Things Compiler para compilar e gravar sistemas embarcados pelo navegador, inclusive em dispositivos m' + [char]0xF3 + 'veis, com monitor serial, Terminal AT, bibliotecas, suporte a placas SiriNEO, ESP32, Arduino e Raspberry Pi Pico, agente para Raspberry Pi e recursos de educa' + [char]0xE7 + [char]0xE3 + 'o e comunidade.'
$inclusionStage = 'Inclus' + [char]0xE3 + 'o por solicita' + [char]0xE7 + [char]0xE3 + 'o + CNPJ Codex'
$origin = 'Solicita' + [char]0xE7 + [char]0xE3 + 'o do usu' + [char]0xE1 + 'rio + Codex_Inclusao_SiriNEO'

New-Item -ItemType Directory -Path $outputDir -Force | Out-Null
$rows = @(Import-Csv -LiteralPath $baseCsv -Encoding UTF8)
$pending = @(Import-Csv -LiteralPath $pendingCsv -Encoding UTF8)

if (@($rows | Where-Object { [string]$_.ID_Unico -eq $id }).Count -gt 0) {
    throw "ID already exists: $id"
}
if (@($rows | Where-Object { ([string]$_.CNPJ -replace '\D', '') -eq ($cnpj -replace '\D', '') }).Count -gt 0) {
    throw "CNPJ already exists in base: $cnpj"
}

$newRow = [ordered]@{
    ID_Unico = $id
    Empresa = 'SiriNEO Technologies'
    Razao_Social = 'SIRINEO TECHNOLOGIES LTDA - ME'
    CNPJ = $cnpj
    Raiz_CNPJ = $raiz
    CNAE = '4752-1/00'
    Regiao = 'Centro-Oeste'
    UF = 'GO'
    Cidade_Sede = $city
    Municipios_Consolidados = $city
    Latitude = ''
    Longitude = ''
    Tipo_Unidade = 'Matriz'
    Classe_Atuacao = $classOwn
    Categoria_Embarcados = 'Produto próprio'
    Trabalha_com_FPGA = $notIdentified
    Porte = 'Microempresa'
    Confianca = 'Alta'
    Nivel_Evidencia = 'Codex inclusão'
    Segmento_Especialidade = $segment
    Descricao_Consolidada = $description
    Site = $primarySource
    Fontes = $sourceList
    Status_Geografico = 'Consolidada / Localizada'
    Etapa_Pesquisa = $inclusionStage
    Origem_Dados = $origin
    Qtd_Fontes = '3'
    IDs_Origem = 'USUARIO_SIRINEO'
}

$rowObject = [pscustomobject]$newRow
$rows += $rowObject
$rows | Export-Csv -LiteralPath $outputCsv -NoTypeInformation -Encoding UTF8

$log = [pscustomobject]@{
    Tipo = 'Inclusão individual'
    ID_Unico = $id
    Empresa = 'SiriNEO Technologies'
    Status = 'Preenchido'
    CNPJ = $cnpj
    Razao_Social_Encontrada = 'SIRINEO TECHNOLOGIES LTDA - ME'
    Fonte = $sourceList
    Observacao = 'Empresa indicada pelo usu' + [char]0xE1 + 'rio; identidade comercial confirmada no site institucional e CNPJ localizado em cadastro empresarial. O produto Compiler foi associado ao escopo de sistemas embarcados e IoT.'
}
@($log) | Export-Csv -LiteralPath $logCsv -NoTypeInformation -Encoding UTF8

$pending | Export-Csv -LiteralPath $outputPendingCsv -NoTypeInformation -Encoding UTF8

"Output: $outputCsv"
"Log: $logCsv"
"Pending aggregate: $outputPendingCsv"
"Base rows: $($rows.Count)"
"Pending rows: $($pending.Count)"
