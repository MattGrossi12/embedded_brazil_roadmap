$source = 'C:\Users\Matheus Grossi\Downloads\base_embarcados_brasil_fundida_cnpj_r83.csv'
$batchDir = Join-Path $PSScriptRoot 'research_batches'
$destination = Join-Path $PSScriptRoot 'base_embarcados_brasil_fundida_cnpj_r83_atualizada.csv'

$rows = @(Import-Csv -LiteralPath $source)
$results = @()
Get-ChildItem -LiteralPath $batchDir -Filter 'results_*.json' | Sort-Object Name | ForEach-Object {
    $parsed = Get-Content -LiteralPath $_.FullName -Raw | ConvertFrom-Json
    if ($parsed -is [array]) { $results += $parsed } else { $results += @($parsed) }
}

$byId = @{}
foreach ($item in $results) { if ($item.ID_Unico) { $byId[$item.ID_Unico] = $item } }
$date = (Get-Date).ToString('yyyy-MM-dd')

foreach ($row in $rows) {
    $item = $byId[$row.ID_Unico]
    if ($null -ne $item) {
        if ($item.URL_presenca_confirmada) {
            if ($item.Tipo_presenca -eq 'site') { $row.Site = $item.URL_presenca_confirmada }
            if ($item.Tipo_presenca -eq 'linkedin') { $row.LinkedIn = $item.URL_presenca_confirmada }
            $row.Fonte_Presenca_Digital = $item.URL_presenca_confirmada
        }
        $row.Status_Presenca_Digital = $item.Status
        $row.Escopo_Presenca_Digital = $item.Evidencia_resumida
        $row.Rodada_Presenca_Digital = 'Lote 01-05 / 2026-12-12'
        $row.Data_Consulta_Presenca_Digital = $date
        $row.Metodo_Presenca_Digital = 'Pesquisa web e validação por nome, CNPJ, cidade e atividade'
        if ($item.Descricao_200) { $row.Descricao_Consolidada = $item.Descricao_200 }
        $row | Add-Member -NotePropertyName Divergencia_Presenca_Digital -NotePropertyValue $item.Divergencia -Force
        $row | Add-Member -NotePropertyName Marcacao_Microeletronica -NotePropertyValue $item.Microeletronica -Force
        $row | Add-Member -NotePropertyName Marcacao_Automacao_Eletrica_Paineis -NotePropertyValue $item.Marcacao_Automacao_Eletrica_Paineis -Force
        $row | Add-Member -NotePropertyName Termos_Marcacao_Presenca_Digital -NotePropertyValue $item.Termos_marcacao -Force
    }
}

$rows | Export-Csv -LiteralPath $destination -NoTypeInformation -Encoding UTF8
Write-Output "Atualizado: $destination"
Write-Output "Resultados consolidados: $($byId.Count)"
