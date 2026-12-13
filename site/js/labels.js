// Rótulos de categorias vindas do database.csv (área de atuação e classe).
// Categorias conhecidas são traduzidas pelo i18n; categorias novas, que
// aparecerem numa atualização da base, são exibidas com o texto original do CSV.

import { tOr } from './i18n.js';

let areaLabels = {};
let classLabels = {};

export function setLabelSources(companies) {
  areaLabels = companies.areaLabels ?? {};
  classLabels = companies.classLabels ?? {};
}

export const areaLabel = (key) => tOr(`area.${key}`, areaLabels[key] ?? key);
export const classLabel = (key) => tOr(`class.${key}`, classLabels[key] ?? key);

/** Todas as áreas presentes na base (chaves). */
export function allAreas(companies) {
  const keys = new Set(Object.keys(areaLabels));
  for (const c of companies.list) c.areas.forEach((a) => keys.add(a));
  return [...keys];
}
