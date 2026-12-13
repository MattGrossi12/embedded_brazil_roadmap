import test from 'node:test';
import assert from 'node:assert/strict';
import { parseRoute, routeFor, parentRoute, isRouteHash } from '../site/js/router.js';
import { generatePCB, seedFrom } from '../site/js/pcb.js';
import { safeUrl } from '../site/js/dom.js';

const geoIdx = {
  regionsById: new Map([['SE', {}]]),
  statesById: new Map([['SP', { uf: 'SP', region: 'SE' }]]),
};

test('router parses valid and invalid hashes', () => {
  assert.deepEqual(parseRoute('#/', geoIdx), { level: 'country' });
  assert.deepEqual(parseRoute('#/r/SE', geoIdx), { level: 'region', region: 'SE' });
  assert.deepEqual(parseRoute('#/s/SP', geoIdx), { level: 'state', region: 'SE', uf: 'SP' });
  assert.deepEqual(parseRoute('#/s/SP/c3509502', geoIdx), { level: 'unit', region: 'SE', uf: 'SP', unit: 'c3509502' });
  assert.deepEqual(parseRoute('#/s/SP/x3509502', geoIdx), { level: 'state', region: 'SE', uf: 'SP' });
  assert.deepEqual(parseRoute('#/s/XX/c3509502', geoIdx), { level: 'country' });
  assert.deepEqual(parseRoute('#/r/XX', geoIdx), { level: 'country' });
  assert.equal(isRouteHash(''), true);
  assert.equal(isRouteHash('#'), true);
  assert.equal(isRouteHash('#/s/SP'), true);
  assert.equal(isRouteHash('#busca'), false);
});

test('router creates routes and parents', () => {
  assert.equal(routeFor({ level: 'country' }), '#/');
  assert.equal(routeFor({ level: 'region', region: 'SE' }), '#/r/SE');
  assert.equal(routeFor({ level: 'state', uf: 'SP' }), '#/s/SP');
  assert.equal(routeFor({ level: 'unit', uf: 'SP', unit: 'c3509502' }), '#/s/SP/c3509502');
  assert.deepEqual(parentRoute({ level: 'unit', uf: 'SP' }), { level: 'state', uf: 'SP' });
  assert.deepEqual(parentRoute({ level: 'state', region: 'SE' }), { level: 'region', region: 'SE' });
});

test('PCB generation is deterministic and seed-sensitive', () => {
  const a = generatePCB([0, 0, 180, 120], 6, 123);
  assert.ok(a.traces.length + a.vias.length > 0);
  assert.deepEqual(a, generatePCB([0, 0, 180, 120], 6, 123));
  assert.notDeepEqual(a, generatePCB([0, 0, 180, 120], 6, 124));
  assert.equal(seedFrom('abc'), seedFrom('abc'));
  assert.notEqual(seedFrom('abc'), seedFrom('abd'));
});

test('safeUrl allows http(s) and rejects unsafe schemes', () => {
  assert.equal(safeUrl('javascript:alert(1)'), null);
  assert.equal(safeUrl('data:text/html,x'), null);
  assert.match(safeUrl('https://example.com/path'), /^https:\/\/example\.com\/path$/);
  assert.match(safeUrl('example.com'), /^https:\/\/example\.com\/?$/);
});
