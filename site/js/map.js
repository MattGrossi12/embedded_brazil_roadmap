// Mapa interativo em SVG: país -> região -> estado -> cidade/agrupamento.
// Toda a geometria já vem projetada (Mercator) em unidades SVG pelo
// pipeline tools/build_geo.py; aqui só desenhamos e animamos o viewBox.

import { t } from './i18n.js';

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
   * @param {(uf:string,unitId:string)=>number} opts.unitCount  nº de empresas por unidade
   * @param {HTMLElement} opts.tooltip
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

    const root = svgEl('g', { class: 'map-root' }, this.svg);
    this.gStates = svgEl('g', { class: 'layer-states' }, root);
    this.gUnits = svgEl('g', { class: 'layer-units' }, root);
    this.gOutline = svgEl('g', { class: 'layer-outline' }, root);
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
    }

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

  bindEvents() {
    const target = (e) => e.target.closest?.('[data-kind].interactive');
    this.svg.addEventListener('click', (e) => {
      const el = target(e);
      if (el) this.opts.onActivate(el.dataset.kind, el.dataset.id);
    });
    this.svg.addEventListener('keydown', (e) => {
      if (e.key !== 'Enter' && e.key !== ' ') return;
      const el = target(e);
      if (!el) return;
      e.preventDefault();
      this.opts.onActivate(el.dataset.kind, el.dataset.id);
    });
    this.svg.addEventListener('pointermove', (e) => {
      const el = target(e);
      if (!el || e.pointerType === 'touch') return this.hideTooltip();
      this.showTooltip(el, e.clientX, e.clientY);
    });
    this.svg.addEventListener('pointerleave', () => this.hideTooltip());
    this.svg.addEventListener('focusin', (e) => {
      const el = target(e);
      if (!el) return;
      const r = el.getBoundingClientRect();
      this.showTooltip(el, r.left + r.width / 2, r.top + r.height / 2);
    });
    this.svg.addEventListener('focusout', () => this.hideTooltip());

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
    if (view.level === 'unit' && this.unitPaths) {
      const sel = this.unitPaths.get(view.unit);
      for (const p of this.unitPaths.values()) p.classList.toggle('selected', p === sel);
      if (sel) this.gUnits.appendChild(sel); // traz para frente (contorno visível)
    }

    this.hideTooltip();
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
    }
  }

  clearUnits() {
    this.gUnits.replaceChildren();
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
