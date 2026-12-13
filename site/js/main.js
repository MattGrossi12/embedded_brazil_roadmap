// Ponto de entrada do site.

import { initLang, setLang, getLang, t, tn, locale, fmtNumber } from './i18n.js';
import { loadGeo, loadState, loadCompanies, loadNeighbors } from './data.js';
import { BrazilMap, REGION_COLORS, unitName } from './map.js';
import { renderPanel } from './panel.js';
import { setupSearch } from './search.js';
import { setupCompanyDialog, openCompany } from './company.js';
import { parseRoute, routeFor, isRouteHash, parentRoute } from './router.js';
import { h } from './dom.js';
import { setLabelSources } from './labels.js';

const $ = (sel) => document.querySelector(sel);

let geo;
let companies;
let map;
let view = { level: 'country' };
let stateDoc = null;
let navToken = 0;

async function main() {
  initLang();
  setupLangTabs();
  setupNavScroll();
  $('#year').textContent = String(new Date().getFullYear());

  try {
    geo = await loadGeo();
    companies = await loadCompanies(geo);
  } catch (err) {
    console.error(err);
    showStatus('map.error');
    return;
  }
  $('#map-status').hidden = true;
  $('#draft-banner').hidden = !companies.sample;
  setLabelSources(companies);
  renderUpdated();
  document.addEventListener('langchange', renderUpdated);

  map = new BrazilMap($('#map'), {
    tooltip: $('#map-tooltip'),
    soon: $('#map-soon'),
    fitButton: $('#map-fit'),
    describe,
    onActivate,
    onBack: goBack,
    unitCount: (uf, id) => companies.byUnit.get(`${uf}/${id}`)?.length ?? 0,
  });
  map.setup(geo);
  // Vizinhos são só adorno: se o arquivo faltar, o mapa funciona igual.
  loadNeighbors()
    .then((doc) => map.setNeighbors(doc))
    .catch((err) => console.warn('Países vizinhos não carregados:', err));

  setupCompanyDialog($('#company-dialog'), { onViewOnMap, unitLabel });
  setupSearch($('#busca'), { geo, companies, openCompany });

  $('#map-back').addEventListener('click', goBack);
  window.addEventListener('hashchange', () => {
    if (isRouteHash(location.hash)) navigate();
  });
  document.addEventListener('langchange', () => {
    map.refreshText();
    renderChrome();
  });

  navigate();
}

function showStatus(key) {
  const el = $('#map-status');
  el.dataset.i18n = key;
  el.textContent = t(key);
  el.hidden = false;
}

async function navigate() {
  const token = ++navToken;
  let next = parseRoute(isRouteHash(location.hash) ? location.hash : '', map);
  let doc = null;
  if (next.uf) {
    try {
      doc = await loadState(next.uf);
    } catch (err) {
      console.error(err);
      next = { level: 'region', region: next.region };
    }
    if (token !== navToken) return; // outra navegação começou enquanto carregava
    if (doc && next.level === 'unit' && !doc.units.some((u) => u.id === next.unit)) {
      next = { level: 'state', region: next.region, uf: next.uf };
      history.replaceState(null, '', routeFor(next));
    }
  }
  view = next;
  stateDoc = doc;
  renderChrome();
  await map.show(view, doc);
}

/** Breadcrumb, botão voltar, dica, legenda e painel (tudo que depende do nível). */
function renderChrome() {
  const crumbs = [{ label: t('crumb.brazil'), href: routeFor({ level: 'country' }) }];
  if (view.region) crumbs.push({ label: t(`region.${view.region}`), href: routeFor({ level: 'region', region: view.region }) });
  if (view.uf) crumbs.push({ label: map.statesById.get(view.uf).name, href: routeFor({ level: 'state', uf: view.uf }) });
  if (view.level === 'unit' && stateDoc) {
    const u = stateDoc.units.find((x) => x.id === view.unit);
    if (u) crumbs.push({ label: unitName(u), href: routeFor(view) });
  }
  $('#breadcrumb').replaceChildren(...crumbs.map((c, i) => h('li', {},
    i === crumbs.length - 1
      ? h('span', { 'aria-current': 'page' }, c.label)
      : h('a', { href: c.href }, c.label))));

  $('#map-back').hidden = view.level === 'country';
  $('#map-hint').textContent = view.level === 'country'
    ? `${t('map.hint.country')} · ${t('map.hint.zoom')}`
    : `${t(`map.hint.${view.level}`)} · ${t('map.hint.back')}`;
  renderLegend();
  renderPanel($('#panel'), { view, geo, stateDoc, companies, openCompany });
}

/** Legenda: regiões nos níveis país/região; tipos de unidade nos níveis estado/cidade
 *  (a região continua acessível pelo breadcrumb, e a legenda menor cobre menos o mapa). */
function renderLegend() {
  const deep = view.level === 'state' || view.level === 'unit';
  const legend = $('#legend');
  legend.classList.toggle('legend-compact', deep);
  if (deep) {
    legend.replaceChildren(h('ul', { class: 'legend-units' },
      h('li', {}, h('span', { class: 'unit-icon unit-icon-city', 'aria-hidden': 'true' }), t('legend.city')),
      h('li', {}, h('span', { class: 'unit-icon unit-icon-group', 'aria-hidden': 'true' }), t('legend.group'))));
    return;
  }
  legend.replaceChildren(
    h('p', { class: 'legend-title' }, t('legend.title')),
    h('ul', {}, geo.regions.map((r) => h('li', {},
      h('a', {
        href: routeFor({ level: 'region', region: r.id }),
        class: r.id === view.region ? 'active' : null,
        'aria-current': r.id === view.region ? 'true' : null,
      },
      h('span', { class: 'region-dot', style: `--dot:${REGION_COLORS[r.id]}`, 'aria-hidden': 'true' }),
      t(`region.${r.id}`))))),
  );
}

function describe(kind, id) {
  if (kind === 'country') return `${map.neighborName(id)} — ${t('map.soon')}`;
  if (kind === 'region') {
    const r = map.regionsById.get(id);
    return `${t(`region.${id}`)} — ${tn('count.states', r.states.length)} · ${tn('count.companies', companies.byRegion.get(id)?.length ?? 0)}`;
  }
  if (kind === 'state') {
    const s = map.statesById.get(id);
    return `${s.name} (${s.uf}) — ${tn('count.companies', companies.byUF.get(id)?.length ?? 0)}`;
  }
  if (kind === 'unit' && stateDoc) {
    const u = stateDoc.units.find((x) => x.id === id);
    if (!u) return '';
    return `${unitName(u)} — ${tn('count.companies', companies.byUnit.get(`${stateDoc.uf}/${id}`)?.length ?? 0)}`;
  }
  return '';
}

/** Rodapé: data de geração da base e total de registros. */
function renderUpdated() {
  const el = $('#data-updated');
  const when = companies.generatedAt ? new Date(companies.generatedAt) : null;
  if (!when || Number.isNaN(when.getTime())) {
    el.hidden = true;
    return;
  }
  el.textContent = t('footer.updated', {
    date: when.toLocaleDateString(locale(), { day: '2-digit', month: 'long', year: 'numeric' }),
    n: fmtNumber(companies.list.length),
  });
  el.hidden = false;
}

function goBack() {
  if (view.level !== 'country') location.hash = routeFor(parentRoute(view));
}

function onActivate(kind, id) {
  if (kind === 'region') location.hash = routeFor({ level: 'region', region: id });
  else if (kind === 'state') location.hash = routeFor({ level: 'state', uf: id });
  else if (kind === 'unit' && view.uf) location.hash = routeFor({ level: 'unit', uf: view.uf, unit: id });
}

function onViewOnMap(c) {
  location.hash = routeFor({ level: 'unit', uf: c.uf, unit: c.unit });
  $('#mapa').scrollIntoView({ behavior: 'smooth', block: 'start' });
}

function unitLabel(c) {
  if (!c.unitCore) return null;
  return c.unitKind === 'city' ? c.unitCore : t('unit.group', { name: c.unitCore });
}

function setupLangTabs() {
  const buttons = [...document.querySelectorAll('[data-lang]')];
  const sync = () => buttons.forEach((b) => b.setAttribute('aria-pressed', String(b.dataset.lang === getLang())));
  buttons.forEach((b) => b.addEventListener('click', () => setLang(b.dataset.lang)));
  document.addEventListener('langchange', sync);
  sync();
}

/** Links do menu rolam até a seção sem trocar o hash (que guarda a rota do mapa). */
function setupNavScroll() {
  document.querySelectorAll('[data-scroll]').forEach((a) => {
    a.addEventListener('click', (e) => {
      const target = document.getElementById(a.dataset.scroll);
      if (!target) return;
      e.preventDefault();
      target.scrollIntoView({ behavior: 'smooth', block: 'start' });
    });
  });
}

main();
