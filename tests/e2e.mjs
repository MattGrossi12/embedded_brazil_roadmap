import { spawn } from 'node:child_process';
import { once } from 'node:events';
import net from 'node:net';
import assert from 'node:assert/strict';
import { test, before, after } from 'node:test';
import { chromium } from '../node_modules/playwright-core/index.mjs';

const requestedPort = Number(process.env.E2E_PORT ?? 0);
let port;
let server;
let browser;
let page;

async function findFreePort() {
  if (requestedPort > 0) return requestedPort;
  const probe = net.createServer();
  await new Promise((resolve, reject) => {
    probe.once('error', reject);
    probe.listen(0, '127.0.0.1', resolve);
  });
  const address = probe.address();
  port = address.port;
  await new Promise((resolve, reject) => {
    probe.close((err) => (err ? reject(err) : resolve()));
  });
  return port;
}

before(async () => {
  port = await findFreePort();
  server = spawn(process.platform === 'win32' ? 'python' : 'python3', ['-m', 'http.server', String(port), '--bind', '127.0.0.1', '--directory', 'site'], { stdio: ['ignore', 'pipe', 'pipe'] });
  const deadline = Date.now() + 5000;
  while (Date.now() < deadline) {
    try {
      const response = await fetch(`http://127.0.0.1:${port}/`);
      if (response.ok) break;
    } catch { /* processo ainda iniciando */ }
    await new Promise((resolve) => setTimeout(resolve, 50));
  }
  if (Date.now() >= deadline) throw new Error('servidor HTTP não iniciou em 5s');
  browser = await chromium.launch({ executablePath: 'C:/Program Files/Google/Chrome/Application/chrome.exe', headless: true });
  page = await browser.newPage({ viewport: { width: 1440, height: 1000 } });
});

after(async () => { await browser?.close(); server?.kill(); });

test('site navigates, searches, translates, and has no site failures', async () => {
  const consoleErrors = [];
  const failed = [];
  page.on('console', (m) => { if (m.type() === 'error') consoleErrors.push(m.text()); });
  page.on('requestfailed', (r) => { if (new URL(r.url()).hostname === '127.0.0.1') failed.push(r.url()); });
  await page.goto(`http://127.0.0.1:${port}/`, { waitUntil: 'networkidle' });
  await page.locator('#map-status').waitFor({ state: 'hidden' });
  // Neighbouring countries are decoration only: a click shows "Em breve" and does not navigate.
  await page.locator('#map .neighbor').first().waitFor();
  assert.equal(await page.locator('#map .neighbor').count(), 12);
  await page.evaluate(() => document.querySelector('#map').scrollIntoView({ block: 'center', behavior: 'instant' }));
  const argPoint = await page.evaluate(() => {
    const m = document.querySelector('#map').getBoundingClientRect();
    for (let y = m.top + 5; y < m.bottom; y += 15) for (let x = m.left + 5; x < m.right; x += 15) {
      if (document.elementFromPoint(x, y)?.dataset?.id === 'ARG') return [x, y];
    }
    return null;
  });
  assert.ok(argPoint, 'Argentina should be visible at country level');
  await page.mouse.click(argPoint[0], argPoint[1]);
  await page.locator('#map-soon').waitFor({ state: 'visible' });
  assert.match(await page.locator('#map-soon').innerText(), /Argentina[\s\S]*Em breve/i);
  assert.match(page.url(), /\/(#\/?)?$/);
  // Mouse wheel zooms out to the whole of South America; "Centralizar" restores the framing.
  const homeViewBox = await page.locator('#map').getAttribute('viewBox');
  const mapBox = await page.locator('#map').boundingBox();
  await page.mouse.move(mapBox.x + mapBox.width / 2, mapBox.y + mapBox.height / 2);
  for (let i = 0; i < 3; i++) await page.mouse.wheel(0, 120);
  await page.locator('#map-fit').waitFor({ state: 'visible' });
  const zoomedWidth = Number((await page.locator('#map').getAttribute('viewBox')).split(' ')[2]);
  assert.ok(zoomedWidth > Number(homeViewBox.split(' ')[2]) * 1.3, 'wheel should zoom out');
  await page.locator('#map-fit').click();
  await page.locator('#map-fit').waitFor({ state: 'hidden' });
  await page.waitForFunction((vb) => document.querySelector('#map').getAttribute('viewBox') === vb, homeViewBox);
  const region = page.locator('#map [data-kind="region"].interactive').first();
  await region.click();
  assert.match(page.url(), /#\/r\//);
  await page.locator('#map [data-kind="state"].interactive').first().click();
  assert.match(page.url(), /#\/s\/[A-Z]{2}$/);
  await page.locator('#map [data-kind="unit"].interactive').first().click();
  assert.match(page.url(), /#\/s\/[A-Z]{2}\/[cr]\d{7}$/);
  await page.locator('#map').click({ button: 'right' });
  assert.match(page.url(), /#\/s\/[A-Z]{2}$/);
  await page.getByRole('button', { name: /Voltar|Back/ }).click();
  assert.match(page.url(), /#\/r\//);
  await page.locator('#breadcrumb a').last().click();
  assert.match(page.url(), /#\/$/);
  // Campinas is a known populated unit; its id (c… city or r… group) comes from the data.
  const campinas = await page.evaluate(() => fetch('data/geo/uf/SP.json').then((r) => r.json())
    .then((d) => d.units.find((u) => u.core === 'Campinas').id));
  await page.goto(`http://127.0.0.1:${port}/#/s/SP/${campinas}`, { waitUntil: 'networkidle' });
  await page.locator('#panel .company-item').first().waitFor();
  await page.locator('#panel .company-item').first().click();
  await page.locator('#company-dialog').waitFor({ state: 'visible' });
  await page.getByRole('button', { name: /Ver no mapa|Show on map/ }).click();
  assert.match(page.url(), /#\/s\/[A-Z]{2}\/[cr]\d{7}$/);
  const allCount = Number((await page.locator('[data-role=count]').textContent()).replace(/\D/g, ''));
  const search = page.locator('input[name=q]');
  await search.fill('novus');
  await page.waitForTimeout(250);
  const novusCards = page.locator('.result-card');
  assert.ok(await novusCards.count() > 0);
  for (const name of await novusCards.locator('.result-name').allTextContents()) {
    assert.match(name, /novus/i);
  }

  await page.locator('select[name=uf]').selectOption('SP');
  const spCards = page.locator('.result-card');
  assert.ok(await spCards.count() > 0);
  for (const location of await spCards.locator('.result-loc').allTextContents()) {
    assert.match(location, /\bSP\b/);
  }

  await page.getByRole('button', { name: /Limpar filtros|Clear filters/ }).click();
  await page.waitForTimeout(50);
  assert.equal(await search.inputValue(), '');
  assert.equal(await page.locator('select[name=uf]').inputValue(), '');
  const restoredCount = Number((await page.locator('[data-role=count]').textContent()).replace(/\D/g, ''));
  assert.equal(restoredCount, allCount);
  await page.locator('[data-lang="en"]').click();
  assert.equal(await page.locator('html').getAttribute('lang'), 'en-US');
  assert.match(await page.locator('body').innerText(), /Map|Find companies/);
  await page.locator('[data-lang="es"]').click();
  assert.equal(await page.locator('html').getAttribute('lang'), 'es-AR');
  for (const [code, htmlLang, word] of [['fr', 'fr-GF', /Carte/], ['nl', 'nl-SR', /Kaart/], ['gn', 'gn', /Yvy ra'ãnga/], ['qu', 'qu-PE', /Kaymanta/]]) {
    await page.locator(`[data-lang="${code}"]`).evaluate((b) => b.click());
    assert.equal(await page.locator('html').getAttribute('lang'), htmlLang);
    assert.match(await page.locator('.mainnav').innerText(), word);
  }
  const fsButton = page.locator('#map-fullscreen');
  await fsButton.click();
  await page.waitForFunction(() => document.fullscreenElement?.id === 'map-card');
  await page.locator('.map-fs-title').waitFor({ state: 'visible' });
  await fsButton.click();
  await page.waitForFunction(() => document.fullscreenElement === null);
  await page.locator('.map-fs-title').waitFor({ state: 'hidden' });
  assert.equal(consoleErrors.length, 0, consoleErrors.join('\n'));
  assert.equal(failed.length, 0, failed.join('\n'));
});
