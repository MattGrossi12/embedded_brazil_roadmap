// Carregamento e indexação dos dados (geometria + empresas).

const cache = new Map();

function getJSON(url) {
  if (!cache.has(url)) {
    const p = fetch(url).then((r) => {
      if (!r.ok) throw new Error(`${r.status} ao carregar ${url}`);
      return r.json();
    });
    p.catch(() => cache.delete(url)); // permite nova tentativa após falha
    cache.set(url, p);
  }
  return cache.get(url);
}

export const loadGeo = () => getJSON('data/geo/brasil.json');

const UF_RE = /^[A-Z]{2}$/;
export function loadState(uf) {
  if (!UF_RE.test(uf)) return Promise.reject(new Error(`UF inválida: ${uf}`));
  return getJSON(`data/geo/uf/${uf}.json`);
}

/** Remove acentos e normaliza caixa para buscas. */
export function normalize(s) {
  return String(s ?? '')
    .normalize('NFD')
    .replace(/[̀-ͯ]/g, '')
    .toLowerCase()
    .trim();
}

const collator = new Intl.Collator('pt-BR', { sensitivity: 'base', numeric: true });
export const byName = (a, b) => collator.compare(a.name, b.name);
export const compareText = (a, b) => collator.compare(a, b);

/**
 * Carrega as empresas e monta os índices usados pelo mapa e pela busca.
 * @param {object} geo  conteúdo de brasil.json (para mapear UF -> região)
 */
export async function loadCompanies(geo) {
  const doc = await getJSON('data/companies.json');
  const regionOf = new Map(geo.states.map((s) => [s.uf, s.region]));
  const list = doc.companies
    .filter((c) => c && c.id && c.name)
    .map((c) => ({ ...c, region: regionOf.get(c.uf) ?? null, _q: normalize(`${c.name} ${c.legalName ?? ''} ${c.city ?? ''}`) }))
    .sort(byName);

  const byId = new Map();
  const byUF = new Map();
  const byUnit = new Map(); // chave: `${uf}/${unitId}`
  const byRegion = new Map();
  for (const c of list) {
    byId.set(c.id, c);
    push(byUF, c.uf, c);
    if (c.unit) push(byUnit, `${c.uf}/${c.unit}`, c);
    if (c.region) push(byRegion, c.region, c);
  }
  return { sample: Boolean(doc.sample), list, byId, byUF, byUnit, byRegion };
}

function push(map, key, value) {
  const arr = map.get(key);
  if (arr) arr.push(value);
  else map.set(key, [value]);
}
