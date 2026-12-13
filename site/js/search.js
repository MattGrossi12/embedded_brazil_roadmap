// Busca de empresas: nome (sem acentos), estado e área de atuação.

import { h } from './dom.js';
import { t, tn } from './i18n.js';
import { normalize, compareText } from './data.js';
import { REGION_COLORS } from './map.js';

const PAGE = 24;

export function setupSearch(root, { geo, companies, openCompany }) {
  const form = root.querySelector('form');
  const qInput = form.elements.q;
  const ufSelect = form.elements.uf;
  const areaSelect = form.elements.area;
  const countEl = root.querySelector('[data-role="count"]');
  const listEl = root.querySelector('[data-role="results"]');
  const moreBtn = root.querySelector('[data-role="more"]');

  const areas = [...new Set(companies.list.map((c) => c.area).filter(Boolean))];
  const states = [...geo.states].sort((a, b) => compareText(a.name, b.name));
  let shown = PAGE;
  let results = [];

  function fillSelects() {
    const uf = ufSelect.value;
    const area = areaSelect.value;
    ufSelect.replaceChildren(
      h('option', { value: '' }, t('search.state.all')),
      ...states.map((s) => h('option', { value: s.uf }, `${s.name} (${s.uf})`)),
    );
    const sortedAreas = [...areas].sort((a, b) => compareText(t(`area.${a}`), t(`area.${b}`)));
    areaSelect.replaceChildren(
      h('option', { value: '' }, t('search.area.all')),
      ...sortedAreas.map((a) => h('option', { value: a }, t(`area.${a}`))),
    );
    ufSelect.value = uf;
    areaSelect.value = area;
  }

  function run() {
    const terms = normalize(qInput.value).split(/\s+/).filter(Boolean);
    const uf = ufSelect.value;
    const area = areaSelect.value;
    results = companies.list.filter((c) => (!uf || c.uf === uf)
      && (!area || c.area === area)
      && terms.every((term) => c._q.includes(term)));
    shown = PAGE;
    draw();
  }

  function draw() {
    countEl.textContent = tn('search.count', results.length);
    if (!results.length) {
      listEl.replaceChildren(h('li', { class: 'empty' }, t('search.none')));
      moreBtn.hidden = true;
      return;
    }
    listEl.replaceChildren(...results.slice(0, shown).map((c) => h('li', {},
      h('button', { type: 'button', class: 'result-card', onclick: () => openCompany(c) },
        h('span', { class: 'result-top' },
          h('span', { class: 'region-dot', style: `--dot:${REGION_COLORS[c.region] ?? '#999'}`, 'aria-hidden': 'true' }),
          h('span', { class: 'result-loc' }, [c.city, c.uf].filter(Boolean).join(' / '))),
        h('strong', { class: 'result-name' }, c.name),
        c.area ? h('span', { class: 'chip chip-area' }, t(`area.${c.area}`)) : null))));
    moreBtn.hidden = shown >= results.length;
  }

  let timer = 0;
  qInput.addEventListener('input', () => {
    clearTimeout(timer);
    timer = setTimeout(run, 150);
  });
  ufSelect.addEventListener('change', run);
  areaSelect.addEventListener('change', run);
  form.addEventListener('submit', (e) => {
    e.preventDefault();
    run();
  });
  form.addEventListener('reset', () => setTimeout(run, 0));
  moreBtn.addEventListener('click', () => {
    shown += PAGE;
    draw();
  });
  document.addEventListener('langchange', () => {
    fillSelects();
    draw();
  });

  fillSelects();
  run();
}
