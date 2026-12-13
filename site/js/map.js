// Mapa interativo em SVG: país -> região -> estado -> cidade/agrupamento.
// Toda a geometria já vem projetada (Mercator) em unidades SVG pelo
// pipeline tools/build_geo.py; aqui só desenhamos e animamos o viewBox.

import { t, getLang } from './i18n.js';
import { generatePCB, seedFrom } from './pcb.js';

const NS = 'http://www.w3.org/2000/svg';

export const REGION_COLORS = {
  N: '#7ccf6b',
  NE: '#ff8a65',
  CO: '#ffd54f',
  SE: '#a387e8',
  S: '#4fc3f7',
};

const UNIT_SHADES = [0, 9, -9, -18]; // variação de luminosidade por cor (ci)
const STATE_SHADES = [0, 7, -5, 12, -8, 4, 15, -2, 9];

function svgEl(tag, attrs = {}, parent = null) {
  const node = document.createElementNS(NS, tag);
  for (const [k, v] of Object.entries(attrs)) {
    if (v !== undefined && v !== null) node.setAttribute(k, v);
  }
  if (parent) parent.appendChild(node);
  return node;
}

function shade(hex, dl) {
  const n = parseInt(hex.slice(1), 16);
  let r = (n >> 16) / 255;
  let g = ((n >> 8) & 255) / 255;
  let b = (n & 255) / 255;
  const max = Math.max(r, g, b);
  const min = Math.min(r, g, b);
  let h = 0;
  let s = 0;
  const l = (max + min) / 2;
  if (max !== min) {
    const d = max - min;
    s = l > 0.5 ? d / (2 - max - min) : d / (max + min);
    if (max === r) h = (g - b) / d + (g < b ? 6 : 0);
    else if (max === g) h = (b - r) / d + 2;
    else h = (r - g) / d + 4;
    h *= 60;
  }
  const nl = Math.min(86, Math.max(24, l * 100 + dl));
  return `hsl(${h.toFixed(0)} ${(s * 100).toFixed(0)}% ${nl.toFixed(0)}%)`;
}

const easeInOut = (x) => (x < 0.5 ? 4 * x * x * x : 1 - (-2 * x + 2) ** 3 / 2);

export class BrazilMap {
  /**
   * @param {SVGSVGElement} svg
   * @param {object} opts
   * @param {(kind:string,id:string)=>string} opts.describe  texto do tooltip
   * @param {(kind:string,id:string)=>void} opts.onActivate  clique/Enter em um elemento
   * @param {()=>void} opts.onBack  clique direito: volta um nível
   * @param {(uf:string,unitId:string)=>number} opts.unitCount  nº de empresas por unidade
   * @param {HTMLElement} opts.tooltip
   * @param {HTMLElement} opts.soon  balão "Em breve" dos países vizinhos
   */
  constructor(svg, opts) {
    this.svg = svg;
    this.opts = opts;
    this.view = { level: 'country' };
    this.unitsUF = null;
    this.raf = 0;
    this.reduceMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  }

  setup(geo) {
    this.geo = geo;
    const pad = 24;
    this.home = [-pad, -pad, geo.width + 2 * pad, geo.height + 2 * pad];
    this.vb = [...this.home];
    this.applyViewBox();
    this.svg.replaceChildren();

    this.statesById = new Map(geo.states.map((s) => [s.uf, s]));
    this.regionsById = new Map(geo.regions.map((r) => [r.id, r]));

    // Ordem das camadas (de baixo para cima). Trilhas de PCB, bordas,
    // contornos e rótulos não recebem eventos: os cliques atravessam até os
    // estados/unidades interativos.
    const defs = svgEl('defs', {}, this.svg);
    // Países vizinhos: só adorno, abaixo do Brasil (ver setNeighbors)
    this.gNeighbors = svgEl('g', { class: 'layer-neighbors' }, this.svg);
    this.neighborPaths = new Map();
    const root = svgEl('g', { class: 'map-root' }, this.svg);
    this.gStates = svgEl('g', { class: 'layer-states' }, root);
    this.gPcbCountry = svgEl('g', { class: 'layer-pcb pcb-country', 'aria-hidden': 'true' }, root);
    this.gUnits = svgEl('g', { class: 'layer-units' }, root);
    this.gPcbDetail = svgEl('g', { class: 'layer-pcb pcb-detail hidden', 'aria-hidden': 'true' }, root);
    this.gBorders = svgEl('g', { class: 'layer-borders', 'aria-hidden': 'true' }, root);
    this.gUnitBorders = svgEl('g', { class: 'layer-borders', 'aria-hidden': 'true' }, root);
    this.gOutline = svgEl('g', { class: 'layer-outline', 'aria-hidden': 'true' }, root);
    this.hoverPath = svgEl('path', { class: 'hover-outline', 'aria-hidden': 'true' }, root);
    this.gRegions = svgEl('g', { class: 'layer-regions' }, root);
    this.gLabels = svgEl('g', { class: 'layer-labels', 'aria-hidden': 'true' }, this.svg);
    this.gSignature = svgEl('g', { class: 'layer-signature', 'aria-hidden': 'true' }, this.svg);

    this.statePaths = new Map();
    const idxInRegion = {};
    for (const s of geo.states) {
      const i = (idxInRegion[s.region] = (idxInRegion[s.region] ?? -1) + 1);
      const p = svgEl('path', {
        d: s.path,
        class: 'state',
        'data-kind': 'state',
        'data-id': s.uf,
      }, this.gStates);
      p.style.setProperty('--fill', shade(REGION_COLORS[s.region], STATE_SHADES[i % STATE_SHADES.length]));
      this.statePaths.set(s.uf, p);
      svgEl('path', { d: s.path, class: 'border' }, this.gBorders);
    }

    // PCB do país inteiro, recortada pelo contorno do Brasil
    const clipBR = svgEl('clipPath', { id: 'clip-pcb-brasil' }, defs);
    for (const r of geo.regions) svgEl('path', { d: r.path }, clipBR);
    this.clipDetail = svgEl('path', {}, svgEl('clipPath', { id: 'clip-pcb-detail' }, defs));
    this.drawPCB(this.gPcbCountry, 'clip-pcb-brasil', generatePCB([0, 0, geo.width, geo.height], 6, 20261213));
    this.detailKey = null;

    this.regionPaths = new Map();
    for (const r of geo.regions) {
      const p = svgEl('path', {
        d: r.path,
        class: 'region',
        'data-kind': 'region',
        'data-id': r.id,
      }, this.gRegions);
      this.regionPaths.set(r.id, p);
    }

    // Assinatura do autor, na posição equivalente à do Brazil Silicon Roadmap
    const sx = geo.width * 0.455;
    const sy = geo.height * 0.35;
    this.signature = svgEl('text', {
      x: sx,
      y: sy,
      class: 'signature',
      'text-anchor': 'middle',
      transform: `rotate(-18 ${sx} ${sy})`,
    }, this.gSignature);

    this.bindEvents();
    this.refreshText();
  }

  /**
   * Desenha uma placa em dois grupos recortados: trilhas e anéis das vias
   * mesclados em "multiply" (viram um tom escuro da cor de cada região) e os
   * furos das vias em claro, por cima.
   */
  drawPCB(layer, clipId, { traces, vias }) {
    const clip = `url(#${clipId})`;
    const ink = svgEl('g', { class: 'pcb-ink', 'clip-path': clip });
    svgEl('path', { d: traces, class: 'pcb-traces' }, ink);
    svgEl('path', { d: vias, class: 'pcb-via-ring' }, ink);
    const holes = svgEl('g', { class: 'pcb-holes', 'clip-path': clip });
    svgEl('path', { d: vias, class: 'pcb-via-hole' }, holes);
    layer.replaceChildren(ink, holes);
  }

  /** PCB de detalhe da região/estado em foco (densidade ajustada ao zoom). */
  updateDetailPCB(view) {
    const deep = view.level === 'state' || view.level === 'unit';
    const key = deep ? `s:${view.uf}` : view.level === 'region' ? `r:${view.region}` : null;
    if (key === this.detailKey) return false;
    this.detailKey = key;
    this.gPcbDetail.classList.add('hidden');
    if (!key) {
      this.gPcbDetail.replaceChildren();
      return false;
    }
    const shape = deep ? this.statesById.get(view.uf) : this.regionsById.get(view.region);
    const [x, y, w, h] = shape.bbox;
    this.clipDetail.setAttribute('d', shape.path);
    const step = Math.max(w, h) / 160;
    this.drawPCB(this.gPcbDetail, 'clip-pcb-detail', generatePCB([x, y, w, h], step, seedFrom(key)));
    return true;
  }

  /**
   * Desenha os países da América do Sul em volta do Brasil (data/geo/america-do-sul.json).
   * São só um adorno: ao clicar, mostram o balão "Em breve".
   */
  setNeighbors(doc) {
    this.neighbors = new Map(doc.countries.map((c) => [c.id, c]));
    this.gNeighbors.replaceChildren();
    this.neighborPaths.clear();
    for (const c of doc.countries) {
      const p = svgEl('path', {
        d: c.path,
        class: 'neighbor interactive',
        'data-kind': 'country',
        'data-id': c.id,
        tabindex: '0',
        role: 'button',
      }, this.gNeighbors);
      this.neighborPaths.set(c.id, p);
    }
    this.refreshNeighborText();
  }

  neighborName(id) {
    const c = this.neighbors?.get(id);
    return c ? (c.name[getLang()] ?? c.name.pt) : '';
  }

  refreshNeighborText() {
    for (const [id, p] of this.neighborPaths) {
      p.setAttribute('aria-label', `${this.neighborName(id)} — ${t('map.soon')}`);
    }
  }

  /** Balão "Em breve" sobre o país clicado, no ponto do clique. */
  showSoon(el, clientX, clientY) {
    const bubble = this.opts.soon;
    if (!bubble) return;
    this.hideTooltip();
    clearTimeout(this.soonTimer);
    bubble.replaceChildren();
    const name = document.createElement('strong');
    name.textContent = this.neighborName(el.dataset.id);
    const msg = document.createElement('span');
    msg.textContent = t('map.soon');
    bubble.append(name, msg);
    bubble.hidden = false;
    const host = bubble.offsetParent?.getBoundingClientRect() ?? { left: 0, top: 0, width: innerWidth };
    const half = bubble.offsetWidth / 2;
    const x = Math.min(Math.max(clientX - host.left, half + 6), host.width - half - 6);
    const y = Math.max(clientY - host.top, bubble.offsetHeight + 12);
    bubble.style.left = `${x}px`;
    bubble.style.top = `${y}px`;
    bubble.classList.remove('pop');
    void bubble.offsetWidth; // reinicia a animação
    bubble.classList.add('pop');
    this.soonTimer = setTimeout(() => this.hideSoon(), 2200);
  }

  hideSoon() {
    clearTimeout(this.soonTimer);
    if (this.opts.soon) this.opts.soon.hidden = true;
  }

  setHover(el) {
    // regiões e países vizinhos não ganham contorno de destaque
    if (!el || el.dataset.kind === 'region' || el.dataset.kind === 'country') {
      this.hoverPath.removeAttribute('d');
      return;
    }
    this.hoverPath.setAttribute('d', el.getAttribute('d'));
  }

  bindEvents() {
    const target = (e) => e.target.closest?.('[data-kind].interactive');

    // Clique com o botão direito volta um nível (ignorado no toque longo).
    let lastPointer = 'mouse';
    this.svg.addEventListener('pointerdown', (e) => {
      lastPointer = e.pointerType;
    });
    this.svg.addEventListener('contextmenu', (e) => {
      if (lastPointer === 'touch' || this.view.level === 'country') return;
      e.preventDefault();
      this.opts.onBack();
    });

    this.svg.addEventListener('click', (e) => {
      const el = target(e);
      if (!el) return this.hideSoon();
      if (el.dataset.kind === 'country') return this.showSoon(el, e.clientX, e.clientY);
      this.hideSoon();
      this.opts.onActivate(el.dataset.kind, el.dataset.id);
    });
    this.svg.addEventListener('keydown', (e) => {
      if (e.key !== 'Enter' && e.key !== ' ') return;
      const el = target(e);
      if (!el) return;
      e.preventDefault();
      if (el.dataset.kind === 'country') {
        const r = el.getBoundingClientRect();
        return this.showSoon(el, r.left + r.width / 2, r.top + r.height / 2);
      }
      this.opts.onActivate(el.dataset.kind, el.dataset.id);
    });
    this.svg.addEventListener('pointermove', (e) => {
      const el = target(e);
      if (el !== this.hovered) {
        this.hovered = el;
        this.setHover(el);
      }
      if (!el || e.pointerType === 'touch') return this.hideTooltip();
      this.showTooltip(el, e.clientX, e.clientY);
    });
    this.svg.addEventListener('pointerleave', () => {
      this.hovered = null;
      this.setHover(null);
      this.hideTooltip();
    });
    this.svg.addEventListener('focusin', (e) => {
      const el = target(e);
      if (!el) return;
      this.setHover(el);
      const r = el.getBoundingClientRect();
      this.showTooltip(el, r.left + r.width / 2, r.top + r.height / 2);
    });
    this.svg.addEventListener('focusout', () => {
      this.setHover(null);
      this.hideTooltip();
    });

    let resizeTimer = 0;
    this.resizeObserver = new ResizeObserver(() => {
      clearTimeout(resizeTimer);
      resizeTimer = setTimeout(() => this.renderLabels(), 120);
    });
    this.resizeObserver.observe(this.svg);
  }

  showTooltip(el, clientX, clientY) {
    const tip = this.opts.tooltip;
    const text = this.opts.describe(el.dataset.kind, el.dataset.id);
    if (!text) return this.hideTooltip();
    tip.textContent = text;
    tip.hidden = false;
    const host = tip.offsetParent?.getBoundingClientRect() ?? { left: 0, top: 0, width: innerWidth };
    let x = clientX - host.left + 14;
    const y = clientY - host.top + 16;
    const w = tip.offsetWidth;
    if (x + w > host.width - 8) x = clientX - host.left - w - 14;
    tip.style.transform = `translate(${Math.max(4, x)}px, ${y}px)`;
  }

  hideTooltip() {
    this.opts.tooltip.hidden = true;
  }

  /** Atualiza textos dependentes do idioma (aria-labels, assinatura, rótulos). */
  refreshText() {
    for (const [id, p] of this.regionPaths) p.setAttribute('aria-label', t(`region.${id}`));
    for (const [uf, p] of this.statePaths) p.setAttribute('aria-label', this.statesById.get(uf).name);
    if (this.unitDoc) {
      for (const u of this.unitDoc.units) this.unitPaths.get(u.id)?.setAttribute('aria-label', unitName(u));
    }
    this.refreshNeighborText();
    this.signature.textContent = t('signature');
    this.svg.setAttribute('aria-label', t('map.aria'));
    this.renderLabels();
  }

  /**
   * Mostra um nível do mapa.
   * @param {{level:string, region?:string, uf?:string, unit?:string}} view
   * @param {object|null} stateDoc  conteúdo de data/geo/uf/<UF>.json (níveis state/unit)
   */
  show(view, stateDoc = null) {
    this.view = view;
    this.svg.dataset.level = view.level;
    const deep = view.level === 'state' || view.level === 'unit';

    for (const [uf, p] of this.statePaths) {
      const s = this.statesById.get(uf);
      const inRegion = s.region === view.region;
      p.classList.toggle('dim', view.level !== 'country' && !inRegion);
      p.classList.toggle('context', deep && inRegion && uf !== view.uf);
      p.classList.toggle('current', deep && uf === view.uf);
      const interactive = view.level === 'region' ? inRegion : deep ? uf !== view.uf : false;
      this.setInteractive(p, interactive);
    }
    for (const [id, p] of this.regionPaths) {
      this.setInteractive(p, view.level === 'country' || (view.level === 'region' && id !== view.region));
      p.classList.toggle('current', id === view.region);
    }

    if (deep && stateDoc) this.renderUnits(stateDoc);
    else this.clearUnits();

    this.gOutline.replaceChildren();
    if (deep) {
      svgEl('path', { d: this.statesById.get(view.uf).path, class: 'state-outline' }, this.gOutline);
    }
    if (this.unitPaths) {
      const sel = view.level === 'unit' ? this.unitPaths.get(view.unit) : null;
      for (const p of this.unitPaths.values()) p.classList.toggle('selected', p === sel);
      if (sel) svgEl('path', { d: sel.getAttribute('d'), class: 'unit-outline' }, this.gOutline);
    }

    this.updateDetailPCB(view);
    this.hovered = null;
    this.setHover(null);
    this.hideTooltip();
    this.hideSoon();
    return this.zoomTo(this.targetBox(view, stateDoc));
  }

  setInteractive(p, on) {
    p.classList.toggle('interactive', on);
    if (on) {
      p.setAttribute('tabindex', '0');
      p.setAttribute('role', 'button');
    } else {
      p.removeAttribute('tabindex');
      p.removeAttribute('role');
    }
  }

  renderUnits(doc) {
    if (this.unitsUF === doc.uf) return;
    this.clearUnits();
    this.unitsUF = doc.uf;
    this.unitDoc = doc;
    this.unitPaths = new Map();
    const base = REGION_COLORS[this.statesById.get(doc.uf).region];
    for (const u of doc.units) {
      const p = svgEl('path', {
        d: u.path,
        class: `unit unit-${u.type}`,
        'data-kind': 'unit',
        'data-id': u.id,
        'aria-label': unitName(u),
      }, this.gUnits);
      p.style.setProperty('--fill', shade(base, UNIT_SHADES[u.ci % UNIT_SHADES.length]));
      this.setInteractive(p, true);
      this.unitPaths.set(u.id, p);
      svgEl('path', { d: u.path, class: 'border border-unit' }, this.gUnitBorders);
    }
  }

  clearUnits() {
    this.gUnits.replaceChildren();
    this.gUnitBorders.replaceChildren();
    this.unitsUF = null;
    this.unitDoc = null;
    this.unitPaths = null;
  }

  targetBox(view, stateDoc) {
    if (view.level === 'region') return padBox(this.regionsById.get(view.region).bbox, 0.06);
    if (view.level === 'state') return padBox(this.statesById.get(view.uf).bbox, 0.08);
    if (view.level === 'unit') {
      const st = padBox(this.statesById.get(view.uf).bbox, 0.08);
      const u = stateDoc?.units.find((x) => x.id === view.unit);
      if (!u) return st;
      // Centraliza a unidade, mas aproxima no máximo 2,5x em relação ao
      // estado: a malha simplificada fica grosseira em zoom muito alto.
      const ub = padBox(u.bbox, 0.5);
      const w = Math.min(st[2], Math.max(ub[2], st[2] / 2.5));
      const hgt = Math.min(st[3], Math.max(ub[3], st[3] / 2.5));
      const cx = ub[0] + ub[2] / 2;
      const cy = ub[1] + ub[3] / 2;
      return [cx - w / 2, cy - hgt / 2, w, hgt];
    }
    return [...this.home];
  }

  applyViewBox() {
    this.svg.setAttribute('viewBox', this.vb.map((v) => v.toFixed(2)).join(' '));
  }

  zoomTo(target) {
    cancelAnimationFrame(this.raf);
    this.gLabels.classList.add('hidden');
    const from = [...this.vb];
    const duration = this.reduceMotion ? 0 : 650;
    return new Promise((resolve) => {
      const start = performance.now();
      const step = (now) => {
        const k = duration ? Math.min(1, (now - start) / duration) : 1;
        const e = easeInOut(k);
        this.vb = from.map((v, i) => v + (target[i] - v) * e);
        this.applyViewBox();
        if (k < 1) {
          this.raf = requestAnimationFrame(step);
        } else {
          this.renderLabels();
          this.gLabels.classList.remove('hidden');
          if (this.detailKey) this.gPcbDetail.classList.remove('hidden');
          resolve();
        }
      };
      this.raf = requestAnimationFrame(step);
    });
  }

  /** Escala atual: pixels de tela por unidade SVG. */
  scale() {
    const r = this.svg.getBoundingClientRect();
    if (!r.width || !r.height) return 1;
    return Math.min(r.width / this.vb[2], r.height / this.vb[3]);
  }

  renderLabels() {
    if (!this.geo) return;
    this.gLabels.replaceChildren();
    const px = 1 / this.scale();
    const placed = [];
    const { level } = this.view;

    if (level === 'country') {
      for (const s of this.geo.states) this.placeLabel(placed, s.label, [s.uf], 12 * px, 'lbl-uf', true);
      return;
    }
    if (level === 'region') {
      const states = this.geo.states.filter((s) => s.region === this.view.region);
      for (const s of states) this.placeLabel(placed, s.label, [s.name, s.uf], 13 * px, 'lbl-state', false);
      return;
    }
    if (!this.unitDoc) return;
    const count = (u) => this.opts.unitCount(this.unitDoc.uf, u.id);
    const units = [...this.unitDoc.units].sort((a, b) => {
      if (a.id === this.view.unit) return -1;
      if (b.id === this.view.unit) return 1;
      return (count(b) > 0) - (count(a) > 0) || b.pop - a.pop;
    });
    for (const u of units) {
      const n = count(u);
      const texts = u.type === 'city' ? [u.core] : [unitName(u), u.core];
      this.placeLabel(placed, u.label, texts, 11.5 * px, `lbl-unit lbl-${u.type}`, u.id === this.view.unit, n);
    }
  }

  /**
   * Posiciona um rótulo evitando sobreposição. Tenta cada texto em ordem
   * (do mais longo ao mais curto) e descarta o rótulo se nenhum couber.
   */
  placeLabel(placed, [x, y], texts, size, cls, force, count = 0) {
    const g = svgEl('g', { class: `lbl ${cls}` }, this.gLabels);
    let ty = y;
    if (count > 0) {
      const r = size * (0.95 + Math.min(Math.log2(count), 6) * 0.12);
      svgEl('circle', { cx: x, cy: y - r * 0.2, r, class: 'lbl-bubble' }, g);
      const c = svgEl('text', { x, y: y - r * 0.2, class: 'lbl-count', 'font-size': size * 0.95, dy: '0.35em' }, g);
      c.textContent = count;
      ty = y + r + size * 0.85;
    }
    const txt = svgEl('text', { x, y: ty, 'font-size': size, dy: '0.35em' }, g);
    const margin = size * 0.25;
    for (let i = 0; i < texts.length; i += 1) {
      txt.textContent = texts[i];
      const b = g.getBBox();
      const box = [b.x - margin, b.y - margin, b.x + b.width + margin, b.y + b.height + margin];
      const free = !placed.some((o) => box[0] < o[2] && box[2] > o[0] && box[1] < o[3] && box[3] > o[1]);
      if (free || (force && i === texts.length - 1)) {
        placed.push(box);
        return;
      }
    }
    g.remove();
  }
}

export function unitName(u) {
  return u.type === 'city' ? u.core : t('unit.group', { name: u.core });
}

function padBox([x, y, w, h], f) {
  const p = Math.max(w, h) * f;
  return [x - p, y - p, w + 2 * p, h + 2 * p];
}
