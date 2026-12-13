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
  for (let i = 0; i < 3 && /Ãƒ|Ã‚|Ã¢|ï¿½/.test(s); i++) {
    const next = Buffer.from(s, 'latin1').toString('utf8');
    if (next === s) break;
    s = next;
  }
  return s;
}

function norm(value) {
  return fixMojibake(value).normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase();
}

function compact(value, max = 260) {
  const s = fixMojibake(value).replace(/\s+/g, ' ').trim();
  return s.length > max ? `${s.slice(0, max - 1)}…` : s;
}

const sourceFile = path.resolve('base_embarcados_brasil_fundida_cnpj_r83_escopo_embarcados_fpga_final.csv');
const outputFile = path.resolve('empresas_infraestrutura_saneamento_energia_industria.csv');
const reportFile = path.resolve('results/relatorio_infraestrutura_saneamento_energia_industria.md');
const rows = readCsv(sourceFile);

const evidenceFields = [
  'Empresa', 'Razao_Social', 'CNAE', 'Classe_Atuacao', 'Categoria_Embarcados',
  'Segmento_Especialidade', 'Descricao_Consolidada', 'Descricao_Atuacao_Atualizada'
];

const rules = {
  Saneamento: [
    /\bsaneament\w*/, /agua\s+e\s+esgoto/, /abastecimento\s+de\s+agua/, /tratamento\s+de\s+(agua|esgoto|efluente)/,
    /aguas?\s+residuais/, /efluentes?/, /esgotamento\s+sanitario/
  ],
  Energia: [
    /\benergia\b/, /eletric\w*/, /gerac[aã]o\s+de\s+energia/, /transmiss[aã]o\s+de\s+energia/, /distribui[cç][aã]o\s+de\s+energia/,
    /usinas?\s+(hidreletric|termoeletric|eletric)/, /hidreletric\w*/, /termoeletric\w*/, /eolic\w*/, /solar\w*/, /smart\s+grid/
  ],
  Industria: [
    /\bindustri\w*/, /industrial\w*/, /manufatur\w*/, /fabrica[cç][aã]o/, /fabricante/, /\bfabrica\b/
  ]
};

function classify(row) {
  const matches = [];
  for (const field of evidenceFields) {
    const raw = fixMojibake(row[field] ?? '');
    if (!raw.trim()) continue;
    const value = norm(raw);
    for (const [category, patterns] of Object.entries(rules)) {
      const hits = patterns.filter(pattern => pattern.test(value));
      if (hits.length) matches.push({ category, field, text: compact(raw) });
    }
  }
  const categories = [...new Set(matches.map(m => m.category))];
  if (!categories.length) return null;

  const byCategory = categories.map(category => {
    const first = matches.find(m => m.category === category);
    return `${category}: ${first.field} = ${first.text}`;
  });

  return {
    Categoria_Infraestrutura: categories.join('; '),
    Evidencia_Classificacao: byCategory.join(' | '),
    Campos_Classificacao: [...new Set(matches.map(m => m.field))].join('; ')
  };
}

const selected = [];
for (const row of rows) {
  const classification = classify(row);
  if (!classification) continue;
  selected.push({
    Categoria_Infraestrutura: classification.Categoria_Infraestrutura,
    ID_Unico: row.ID_Unico,
    Empresa: fixMojibake(row.Empresa),
    Razao_Social: fixMojibake(row.Razao_Social),
    CNPJ: row.CNPJ,
    UF: row.UF,
    Cidade_Sede: fixMojibake(row.Cidade_Sede),
    CNAE: fixMojibake(row.CNAE),
    Classe_Atuacao: fixMojibake(row.Classe_Atuacao),
    Segmento_Especialidade: fixMojibake(row.Segmento_Especialidade),
    Descricao_Atuacao_Atualizada: fixMojibake(row.Descricao_Atuacao_Atualizada),
    Site: row.Site,
    URL_Verificada_Presenca_Digital: row.URL_Verificada_Presenca_Digital,
    Escopo_Embarcados_FPGA: row.Escopo_Embarcados_FPGA,
    Evidencia_Embarcados_FPGA: fixMojibake(row.Evidencia_Embarcados_FPGA),
    URL_Fonte_Principal_Embarcados_FPGA: row.URL_Fonte_Principal_Embarcados_FPGA,
    Divergencia_Presenca_Digital: fixMojibake(row.Divergencia_Presenca_Digital),
    Campos_Classificacao: classification.Campos_Classificacao,
    Evidencia_Classificacao: classification.Evidencia_Classificacao
  });
}

const headers = Object.keys(selected[0] ?? {});
const csv = [headers, ...selected.map(row => headers.map(h => row[h] ?? ''))]
  .map(row => row.map(csvEscape).join(','))
  .join('\r\n') + '\r\n';
fs.writeFileSync(outputFile, '\uFEFF' + csv, 'utf8');

const categoryCounts = Object.fromEntries(Object.keys(rules).map(category => [
  category, selected.filter(row => row.Categoria_Infraestrutura.split('; ').includes(category)).length
]));
const uniqueNames = new Set(selected.map(row => row.Empresa).filter(Boolean));
const overlap = selected.filter(row => row.Categoria_Infraestrutura.includes(';')).length;
const report = [
  '# Empresas de infraestrutura',
  '',
  `Fonte: ${path.basename(sourceFile)}`,
  `Registros na lista final: ${rows.length}`,
  `Registros selecionados: ${selected.length}`,
  `Empresas com nome distinto: ${uniqueNames.size}`,
  '',
  '## Contagem por categoria',
  '',
  ...Object.entries(categoryCounts).map(([category, count]) => `- ${category}: ${count}`),
  `- Soma das categorias: ${Object.values(categoryCounts).reduce((a, b) => a + b, 0)}`,
  `- Registros em mais de uma categoria: ${overlap}`,
  '',
  '## Método',
  '',
  'A seleção foi feita nos campos cadastrais e descritivos da lista final: Empresa, Razao_Social, CNAE, Classe_Atuacao, Categoria_Embarcados, Segmento_Especialidade, Descricao_Consolidada e Descricao_Atuacao_Atualizada. A coluna Evidencia_Classificacao preserva o campo e o trecho que acionaram cada categoria. As categorias podem se sobrepor.'
].join('\n') + '\n';
fs.writeFileSync(reportFile, report, 'utf8');

console.log(JSON.stringify({ sourceRows: rows.length, selectedRows: selected.length, uniqueNames: uniqueNames.size, categoryCounts, overlap, outputFile, reportFile }, null, 2));
