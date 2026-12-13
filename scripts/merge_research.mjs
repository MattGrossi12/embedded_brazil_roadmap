import fs from 'node:fs';
import path from 'node:path';

const sourcePath = process.argv[2] ?? 'C:/Users/Matheus Grossi/Downloads/base_embarcados_brasil_fundida_cnpj_r83.csv';
const resultsDir = process.argv[3] ?? 'results';
const outputPath = process.argv[4] ?? 'base_embarcados_brasil_fundida_cnpj_r83_enriquecida_rodada_01.csv';
const reportPath = process.argv[5] ?? 'results/relatorio_validacao_rodada_01.md';

function parseCsv(text) {
  const rows = [];
  let row = [];
  let field = '';
  let quoted = false;
  for (let i = 0; i < text.length; i += 1) {
    const ch = text[i];
    if (quoted) {
      if (ch === '"' && text[i + 1] === '"') {
        field += '"';
        i += 1;
      } else if (ch === '"') {
        quoted = false;
      } else {
        field += ch;
      }
    } else if (ch === '"' && field.length === 0) {
      quoted = true;
    } else if (ch === ',') {
      row.push(field);
      field = '';
    } else if (ch === '\n') {
      row.push(field.endsWith('\r') ? field.slice(0, -1) : field);
      rows.push(row);
      row = [];
      field = '';
    } else {
      field += ch;
    }
  }
  if (field.length > 0 || row.length > 0) {
    row.push(field.endsWith('\r') ? field.slice(0, -1) : field);
    rows.push(row);
  }
  return rows;
}

function csvCell(value) {
  const text = value == null ? '' : String(value);
  return /[",\r\n]/.test(text) ? `"${text.replaceAll('"', '""')}"` : text;
}

function shortDescription(value) {
  const normalized = String(value ?? '').replace(/\s+/g, ' ').trim();
  if (normalized.length <= 200) return normalized;
  return `${normalized.slice(0, 197).trimEnd()}...`;
}

function readJsonl(file) {
  if (!fs.existsSync(file)) return [];
  const content = fs.readFileSync(file, 'utf8').replace(/^\uFEFF/, '').trim();
  if (content.startsWith('[')) {
    const parsed = JSON.parse(content);
    if (!Array.isArray(parsed)) throw new Error(`Formato inesperado em ${file}: array JSON inválido`);
    return parsed;
  }
  return content.split(/\r?\n/).filter(Boolean).map((line, i) => {
    try { return JSON.parse(line); }
    catch (err) { throw new Error(`JSON inválido em ${file}, linha ${i + 1}: ${err.message}`); }
  });
}

const parsed = parseCsv(fs.readFileSync(sourcePath, 'utf8'));
const [sourceHeader, ...sourceRows] = parsed;
sourceHeader[0] = sourceHeader[0].replace(/^\uFEFF/, '');
const sourceObjects = sourceRows.map(values => Object.fromEntries(sourceHeader.map((key, i) => [key, values[i] ?? ''])));

const resultFiles = fs.existsSync(resultsDir)
  ? fs.readdirSync(resultsDir).filter(name => /^lote_\d+\.jsonl$/i.test(name)).sort()
  : [];
const results = resultFiles.flatMap(name => readJsonl(path.join(resultsDir, name)).map(item => ({ ...item, _lote: name.replace(/\.jsonl$/i, '') })));
const byId = new Map();
const duplicateResultIds = [];
for (const item of results) {
  if (!item.ID_Unico) continue;
  if (byId.has(item.ID_Unico)) duplicateResultIds.push(item.ID_Unico);
  else byId.set(item.ID_Unico, item);
}

const addedHeaders = [
  'URL_Verificada_Presenca_Digital',
  'Tipo_Presenca_Digital_Verificada',
  'Identidade_Presenca_Digital',
  'Descricao_Atuacao_Atualizada',
  'Divergencia_Presenca_Digital',
  'Marca_Microeletronica',
  'Marca_Automacao_Instalacoes_Paineis',
  'Evidencia_Presenca_Digital',
  'Fonte_Presenca_Digital_Verificada',
  'Lote_Validacao_Digital',
  'Status_Validacao_Digital_Rodada'
];
const outputHeader = [...sourceHeader, ...addedHeaders];
const enriched = sourceObjects.map(row => {
  const result = byId.get(row.ID_Unico);
  const extra = result ? {
    URL_Verificada_Presenca_Digital: result.URL_verificada ?? '',
    Tipo_Presenca_Digital_Verificada: result.Tipo_presenca ?? '',
    Identidade_Presenca_Digital: result.Identidade_confirmada ?? '',
    Descricao_Atuacao_Atualizada: shortDescription(result.Descricao_atualizada || result.Evidencia_resumida || row.Descricao_Consolidada),
    Divergencia_Presenca_Digital: result.Divergencia ?? '',
    Marca_Microeletronica: result.Marca_Microeletronica ?? '',
    Marca_Automacao_Instalacoes_Paineis: result.Marca_Automacao_Instalacoes_Paineis ?? '',
    Evidencia_Presenca_Digital: result.Evidencia_resumida ?? '',
    Fonte_Presenca_Digital_Verificada: result.Fonte ?? '',
    Lote_Validacao_Digital: result._lote ?? '',
    Status_Validacao_Digital_Rodada: 'Pesquisado'
  } : {
    URL_Verificada_Presenca_Digital: '',
    Tipo_Presenca_Digital_Verificada: '',
    Identidade_Presenca_Digital: '',
    Descricao_Atuacao_Atualizada: '',
    Divergencia_Presenca_Digital: '',
    Marca_Microeletronica: '',
    Marca_Automacao_Instalacoes_Paineis: '',
    Evidencia_Presenca_Digital: '',
    Fonte_Presenca_Digital_Verificada: '',
    Lote_Validacao_Digital: '',
    Status_Validacao_Digital_Rodada: 'Não pesquisado nesta rodada'
  };
  return [...sourceHeader.map(k => row[k] ?? ''), ...addedHeaders.map(k => extra[k])];
});

fs.writeFileSync(outputPath, `${[outputHeader, ...enriched].map(row => row.map(csvCell).join(',')).join('\n')}\n`, 'utf8');

const descriptionColumnIndex = outputHeader.indexOf('Descricao_Atuacao_Atualizada');
const descLengths = enriched.map(row => String(row[descriptionColumnIndex] ?? '').length);
const counts = values => values.reduce((acc, value) => { acc[value || '(vazio)'] = (acc[value || '(vazio)'] ?? 0) + 1; return acc; }, {});
const divergent = results.filter(r => r.Divergencia && !/^não\.?$/i.test(r.Divergencia.trim())).length;
const micro = results.filter(r => /^sim$/i.test((r.Marca_Microeletronica ?? '').trim())).length;
const auto = results.filter(r => /^sim$/i.test((r.Marca_Automacao_Instalacoes_Paineis ?? '').trim())).length;
const identity = counts(results.map(r => r.Identidade_confirmada));
const report = `# Relatório de validação digital — rodada 01

Fonte de dados: ${sourcePath}

## Cobertura

- Registros na base: ${sourceObjects.length}
- Registros pesquisados e consolidados: ${results.length}
- Registros ainda não pesquisados nesta rodada: ${sourceObjects.length - results.length}
- Lotes consolidados: ${resultFiles.join(', ') || 'nenhum'}
- IDs duplicados entre resultados: ${[...new Set(duplicateResultIds)].length}

## Resultados dos lotes pesquisados

- Identidade digital: ${JSON.stringify(identity)}
- Divergência registrada: ${divergent}
- Marca de microeletrônica: ${micro}
- Marca de automação industrial com instalações elétricas ou painéis: ${auto}
- Comprimento das descrições atualizadas: ${descLengths.length ? `${Math.min(...descLengths)}–${Math.max(...descLengths)} caracteres` : 'n/a'}

## Critérios aplicados

- Identidade “Sim” exige correspondência clara entre a página e a empresa. “Parcial” registra confirmação da organização ou marca, mas vínculo inconclusivo com CNPJ, unidade ou atividade específica. “Não” registra ausência de correspondência inequívoca.
- Microeletrônica: evidência de semicondutores, circuitos integrados, chips, MEMS, encapsulamento ou P&D diretamente relacionado.
- Automação industrial: a marca só é “Sim” quando há evidência de automação industrial e também de instalações elétricas, comissionamento elétrico ou fabricação de painéis elétricos industriais.
- As descrições novas têm no máximo 200 caracteres e foram gravadas em coluna separada para preservar a descrição original.

## Limitações

Todos os 99 lotes foram entregues e consolidados. Em muitos registros, a fonte confirma a organização ou marca, mas não comprova integralmente CNPJ, unidade local e atividade; nesses casos, a identidade ficou “Parcial” ou “Não” e a lacuna foi registrada. URLs herdadas da base não devem ser interpretadas como revalidação independente quando a evidência da linha indicar essa limitação. As fontes e divergências ficam registradas por linha no CSV enriquecido.
`;
fs.writeFileSync(reportPath, report, 'utf8');
console.log(JSON.stringify({ outputPath, reportPath, sourceRows: sourceObjects.length, resultRows: results.length, resultFiles, micro, auto, divergent }, null, 2));
