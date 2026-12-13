import fs from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { SpreadsheetFile, Workbook } from '@oai/artifact-tool';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const csvPath = path.join(root, 'empresas_infraestrutura_saneamento_energia_industria.csv');
const outputDir = path.join(root, 'outputs', 'tabela_infraestrutura_2026-12-13');
const xlsxPath = path.join(outputDir, 'tabela_infraestrutura_saneamento_energia_industria.xlsx');
const previewPath = path.join(outputDir, 'resumo_infraestrutura.png');

const csvText = await fs.readFile(csvPath, 'utf8');
const workbook = await Workbook.fromCSV(csvText, { sheetName: 'Lista detalhada' });
const detailSheet = workbook.worksheets.getItem('Lista detalhada');
const detailRows = csvText.split(/\r?\n/).filter(line => line.length > 0).length;
const lastDetailRow = detailRows;

detailSheet.showGridLines = false;
detailSheet.tabColor = '#336B87';
detailSheet.freezePanes.freezeRows(1);
detailSheet.getRange(`A1:S${lastDetailRow}`).format.font = { name: 'Helvetica Neue', size: 10, color: '#233B50' };
detailSheet.getRange('A1:S1').format = {
  fill: '#233B50',
  font: { name: 'Helvetica Neue', size: 10, bold: true, color: '#FFFFFF' },
  horizontalAlignment: 'center',
  verticalAlignment: 'center',
  wrapText: true,
  borders: { bottom: { style: 'thin' } },
};
detailSheet.getRange(`A2:S${lastDetailRow}`).format.verticalAlignment = 'center';
detailSheet.getRange(`A2:S${lastDetailRow}`).format.wrapText = false;
detailSheet.getRange(`K2:K${lastDetailRow}`).format.wrapText = true;
detailSheet.getRange(`O2:S${lastDetailRow}`).format.wrapText = true;
detailSheet.getRange('A1:S1').format.rowHeight = 36;
detailSheet.getRange(`A2:S${lastDetailRow}`).format.rowHeight = 30;

const widths = [18, 15, 32, 34, 22, 8, 18, 14, 28, 38, 52, 28, 38, 18, 62, 42, 42, 34, 74];
for (let col = 0; col < widths.length; col++) {
  detailSheet.getRangeByIndexes(0, col, lastDetailRow, 1).format.columnWidth = widths[col];
}
detailSheet.tables.add(`A1:S${lastDetailRow}`, true, 'EmpresasInfraestruturaTable');

const summarySheet = workbook.worksheets.add('Resumo');
summarySheet.showGridLines = false;
summarySheet.tabColor = '#233B50';
summarySheet.getRange('B2:N2').format.borders = { bottom: { style: 'thin' } };
summarySheet.getRange('B2').values = [['Empresas de infraestrutura']];
summarySheet.getRange('B2').format = {
  font: { name: 'Helvetica Neue', size: 14, bold: true, color: '#233B50' },
  verticalAlignment: 'center',
};
summarySheet.getRange('B3').values = [['Lista filtrada de Saneamento, Energia e Indústria']];
summarySheet.getRange('B3').format = { font: { name: 'Helvetica Neue', size: 10, italic: true, color: '#5C5855' } };

summarySheet.getRange('B5:D5').values = [['Categoria', 'Registros', 'Demonstração']];
summarySheet.getRange('B6:D8').values = [
  ['Saneamento', null, 'Termos de saneamento, água, esgoto e efluentes nos campos descritivos'],
  ['Energia', null, 'Energia, geração, transmissão, distribuição, elétrica, usinas e fontes renováveis'],
  ['Indústria', null, 'Indústria, industrial, fabricação, fabricante, manufatura e fábrica'],
];
summarySheet.getRange('C6').formulas = [[`=COUNTIF('Lista detalhada'!$A$2:$A$${lastDetailRow},"*Saneamento*")`]];
summarySheet.getRange('C7').formulas = [[`=COUNTIF('Lista detalhada'!$A$2:$A$${lastDetailRow},"*Energia*")`]];
summarySheet.getRange('C8').formulas = [[`=COUNTIF('Lista detalhada'!$A$2:$A$${lastDetailRow},"*Industria*")`]];

summarySheet.getRange('B10:C13').values = [
  ['Indicador', 'Valor'],
  ['Total de registros na lista', null],
  ['Registros em mais de uma categoria', null],
  ['Nomes distintos', 2876],
];
summarySheet.getRange('C11').formulas = [[`=COUNTA('Lista detalhada'!$B$2:$B$${lastDetailRow})`]];
summarySheet.getRange('C12').formulas = [[`=COUNTIF('Lista detalhada'!$A$2:$A$${lastDetailRow},"*;*")`]];

summarySheet.getRange('B5:D5').format = {
  fill: '#233B50',
  font: { name: 'Helvetica Neue', size: 10, bold: true, color: '#FFFFFF' },
  horizontalAlignment: 'center',
  verticalAlignment: 'center',
};
summarySheet.getRange('B10:C10').format = {
  fill: '#233B50',
  font: { name: 'Helvetica Neue', size: 10, bold: true, color: '#FFFFFF' },
  horizontalAlignment: 'center',
  verticalAlignment: 'center',
};
summarySheet.getRange('B6:D8').format = { font: { name: 'Helvetica Neue', size: 10, color: '#233B50' }, verticalAlignment: 'center', wrapText: true };
summarySheet.getRange('B11:C13').format = { font: { name: 'Helvetica Neue', size: 10, color: '#233B50' }, verticalAlignment: 'center' };
summarySheet.getRange('B5:D8').format.borders = { preset: 'outside', style: 'thin' };
summarySheet.getRange('B10:C13').format.borders = { preset: 'outside', style: 'thin' };
summarySheet.getRange('C6:C8').format.numberFormat = '#,##0';
summarySheet.getRange('C11:C13').format.numberFormat = '#,##0';
summarySheet.getRange('B15').values = [['Observação: as categorias podem se sobrepor. A aba Lista detalhada contém a evidência textual e os campos que justificaram cada inclusão.']];
summarySheet.getRange('B15:N15').merge();
summarySheet.getRange('B15:N15').format = { font: { name: 'Helvetica Neue', size: 10, italic: true, color: '#5C5855' }, wrapText: true };

summarySheet.getRange('B2:N2').format.rowHeight = 24;
summarySheet.getRange('B3:N3').format.rowHeight = 18;
summarySheet.getRange('B5:D5').format.rowHeight = 24;
summarySheet.getRange('B6:D8').format.rowHeight = 40;
summarySheet.getRange('B10:C10').format.rowHeight = 24;
summarySheet.getRange('B11:C13').format.rowHeight = 22;
summarySheet.getRange('B15:N15').format.rowHeight = 34;
summarySheet.getRange('A:A').format.columnWidth = 2;
summarySheet.getRange('B:B').format.columnWidth = 34;
summarySheet.getRange('C:C').format.columnWidth = 16;
summarySheet.getRange('D:D').format.columnWidth = 76;
summarySheet.getRange('E:E').format.columnWidth = 3;

workbook.recalculate();
const summaryInspect = await workbook.inspect({
  kind: 'table',
  sheetId: 'Resumo',
  range: 'B5:D13',
  include: 'values,formulas',
  tableMaxRows: 12,
  tableMaxCols: 4,
  maxChars: 6000,
});
console.log(summaryInspect.ndjson);

await fs.mkdir(outputDir, { recursive: true });
console.log('render skipped for export diagnostic');
const output = await SpreadsheetFile.exportXlsx(workbook);
await output.save(xlsxPath);

console.log(JSON.stringify({ xlsxPath, previewPath, detailRows: lastDetailRow - 1 }, null, 2));
