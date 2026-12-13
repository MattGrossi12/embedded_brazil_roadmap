import fs from 'node:fs';
import path from 'node:path';

function parseCsv(text) {
  const rows = [];
  let row = [];
  let cell = '';
  let quoted = false;
  text = text.replace(/^\uFEFF/, '');
  for (let i = 0; i < text.length; i++) {
    const c = text[i];
    if (quoted) {
      if (c === '"' && text[i + 1] === '"') { cell += '"'; i++; }
      else if (c === '"') quoted = false;
      else cell += c;
    } else if (c === '"') quoted = true;
    else if (c === ',') { row.push(cell); cell = ''; }
    else if (c === '\n') { row.push(cell); rows.push(row); row = []; cell = ''; }
    else if (c !== '\r') cell += c;
  }
  if (cell.length || row.length) { row.push(cell); rows.push(row); }
  return rows;
}

function readCsv(file) {
  const rows = parseCsv(fs.readFileSync(file, 'utf8'));
  const headers = rows.shift();
  return rows.filter(r => r.length || r.some(Boolean)).map(r => Object.fromEntries(headers.map((h, i) => [h, r[i] ?? ''])));
}

function csvEscape(value) {
  const s = value == null ? '' : String(value);
  return /[",\r\n]/.test(s) ? `"${s.replaceAll('"', '""')}"` : s;
}

function fixMojibake(value) {
  let s = value == null ? '' : String(value);
  for (let i = 0; i < 3 && /Ã|Â|â|�/.test(s); i++) {
    try {
      const next = Buffer.from(s, 'latin1').toString('utf8');
      if (next === s) break;
      s = next;
    } catch { break; }
  }
  return s;
}

function normalizeClassification(value) {
  const s = fixMojibake(value).trim().normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase();
  if (s === 'sim') return 'Sim';
  if (s === 'nao' || s === 'não') return 'Não';
  if (s === 'inconclusivo') return 'Inconclusivo';
  return value ? fixMojibake(value).trim() : 'Pendente';
}

function readResults(resultsDir) {
  const byId = new Map();
  for (let lot = 1; lot <= 99; lot++) {
    const file = path.join(resultsDir, `embedded_scope_lote_${String(lot).padStart(2, '0')}.jsonl`);
    if (!fs.existsSync(file)) throw new Error(`Lote ausente: ${file}`);
    const lines = fs.readFileSync(file, 'utf8').split(/\r?\n/).map(line => line.replace(/^\uFEFF/, '')).filter(Boolean);
    for (const line of lines) {
      const item = JSON.parse(line);
      if (!item.ID_Unico) throw new Error(`ID_Unico ausente em ${file}`);
      byId.set(item.ID_Unico, item);
    }
  }
  return byId;
}

function writeCsv(file, rows) {
  const headers = Object.keys(rows[0] ?? {});
  const text = [headers, ...rows.map(r => headers.map(h => r[h] ?? ''))]
    .map(r => r.map(csvEscape).join(','))
    .join('\r\n') + '\r\n';
  fs.writeFileSync(file, '\uFEFF' + text, 'utf8');
}

const root = process.cwd();
const sourceFile = path.join(root, 'base_embarcados_brasil_fundida_cnpj_r83_enriquecida_sem_automacao_instalacoes_paineis.csv');
const resultsDir = path.join(root, 'results');
const fullOut = path.join(root, 'base_embarcados_brasil_fundida_cnpj_r83_escopo_embarcados_fpga.csv');
const noOut = path.join(root, 'empresas_sem_correlacao_embarcados_fpga.csv');
const inconclusiveOut = path.join(root, 'empresas_inconclusivas_embarcados_fpga.csv');
const reportOut = path.join(root, 'results', 'relatorio_escopo_embarcados_fpga.md');

const sourceRows = readCsv(sourceFile);
const resultById = readResults(resultsDir);
const extraHeaders = [
  'Escopo_Embarcados_FPGA', 'Tipo_Correlacao_Embarcados_FPGA', 'Evidencia_Embarcados_FPGA',
  'URL_Fonte_Principal_Embarcados_FPGA', 'URLs_Fontes_Embarcados_FPGA', 'Confianca_Embarcados_FPGA',
  'Divergencia_Embarcados_FPGA', 'Lote_Analise_Embarcados_FPGA', 'Status_Analise_Embarcados_FPGA'
];

const enriched = sourceRows.map(row => {
  const result = resultById.get(row.ID_Unico);
  const classification = normalizeClassification(result?.Escopo_Embarcados_FPGA);
  return {
    ...row,
    Escopo_Embarcados_FPGA: classification,
    Tipo_Correlacao_Embarcados_FPGA: fixMojibake(result?.Tipo_Correlacao ?? ''),
    Evidencia_Embarcados_FPGA: fixMojibake(result?.Evidencia_Resumo ?? ''),
    URL_Fonte_Principal_Embarcados_FPGA: result?.URL_Fonte_Principal ?? '',
    URLs_Fontes_Embarcados_FPGA: Array.isArray(result?.URLs_Fontes) ? JSON.stringify(result.URLs_Fontes) : (result?.URLs_Fontes ?? ''),
    Confianca_Embarcados_FPGA: fixMojibake(result?.Confianca ?? ''),
    Divergencia_Embarcados_FPGA: fixMojibake(result?.Divergencia_Analise ?? ''),
    Lote_Analise_Embarcados_FPGA: result ? (result.Lote_Analise ?? '') : '',
    Status_Analise_Embarcados_FPGA: result ? 'Pesquisado nesta rodada' : 'Pendente nesta rodada'
  };
});

const missingIds = sourceRows.filter(r => !resultById.has(r.ID_Unico)).map(r => r.ID_Unico);
if (missingIds.length) throw new Error(`IDs sem resultado: ${missingIds.slice(0, 10).join(', ')}${missingIds.length > 10 ? '...' : ''}`);

writeCsv(fullOut, enriched);
writeCsv(noOut, enriched.filter(r => r.Escopo_Embarcados_FPGA === 'Não'));
writeCsv(inconclusiveOut, enriched.filter(r => r.Escopo_Embarcados_FPGA === 'Inconclusivo'));

const counts = Object.fromEntries(['Sim', 'Não', 'Inconclusivo', 'Pendente'].map(k => [k, enriched.filter(r => r.Escopo_Embarcados_FPGA === k).length]));
const report = `# Validação de escopo em sistemas embarcados/FPGA\n\n` +
  `- Registros na base: ${sourceRows.length}\n` +
  `- Lotes consolidados: 99 de 99, com ${resultById.size} resultados distintos\n` +
  `- Sim: ${counts.Sim}\n` +
  `- Não: ${counts['Não']}\n` +
  `- Inconclusivo: ${counts.Inconclusivo}\n` +
  `- Pendente: ${counts.Pendente}\n\n` +
  `“Não” significa que as fontes consultadas indicaram escopo claramente sem correlação com sistemas embarcados/FPGA. “Inconclusivo” significa que não houve evidência técnica pública suficiente para confirmar ou excluir a correlação; não deve ser interpretado como “Não”.\n\n` +
  `A análise registra fontes e limitações por linha. Em diversos lotes, os agentes reportaram que a pesquisa pública individual não foi exaustiva; por isso, as classificações inconclusivas devem receber prioridade em uma segunda rodada de validação.\n`;
fs.writeFileSync(reportOut, report, 'utf8');

console.log(JSON.stringify({ sourceRows: sourceRows.length, resultRows: resultById.size, counts, fullOut, noOut, inconclusiveOut, reportOut }, null, 2));
