#!/usr/bin/env node
/* Debug: test the page's X25519 field primitives against a BigInt reference. */
'use strict';
const fs = require('fs'), crypto = require('crypto'), vm = require('vm');
const html = fs.readFileSync(process.argv[2] || 'app/assets/index.html', 'utf8');
const blocks = [...html.matchAll(/<script(?:\s[^>]*)?>([\s\S]*?)<\/script>/gi)].map(m => m[1]);
function makeEl() { const t = function () {}; return new Proxy(t, { get(t, k) { if (k === 'style') return new Proxy({}, { get: () => '', set: () => true }); if (typeof k === 'symbol') return undefined; if (['classList'].includes(k)) return { add(){},remove(){},contains(){return false;} }; return makeEl(); }, set() { return true; }, apply() { return makeEl(); } }); }
const storage = {};
const sandbox = { console, atob, btoa,
  document: { getElementById: () => makeEl(), querySelector: () => makeEl(), querySelectorAll: () => [], addEventListener() {}, createElement: () => makeEl(), body: makeEl(), documentElement: makeEl(), readyState: 'loading', cookie: '' },
  navigator: { userAgent: 'node' }, location: { href: '', search: '', hash: '', reload() {} },
  localStorage: { getItem: k => (k in storage ? storage[k] : null), setItem: (k, v) => { storage[k] = String(v); }, removeItem: k => { delete storage[k]; } },
  setTimeout: () => 0, setInterval: () => 0, clearTimeout() {}, clearInterval() {}, requestAnimationFrame: () => 0,
  crypto: { getRandomValues: a => crypto.randomFillSync(a) } };
sandbox.window = sandbox;
vm.createContext(sandbox);
blocks.forEach((code, i) => { try { vm.runInContext(code, sandbox, { filename: `b${i}.js` }); } catch (e) {} });

/* expose internals via an eval that reconstructs them: they are closed over in the IIFE.
   Instead, test via the public scalarmult + a BigInt ladder as cross-check. */
const jsX = vm.runInContext('X25519.scalarmult', sandbox);

const P = 2n ** 255n - 19n;
const mod = a => ((a % P) + P) % P;
const be = hex => BigInt('0x' + hex);
function le2big(u8) { let x = 0n; for (let i = 31; i >= 0; i--) x = (x << 8n) | BigInt(u8[i]); return x; }
function big2le(x) { const b = new Uint8Array(32); for (let i = 0; i < 32; i++) { b[i] = Number(x & 255n); x >>= 8n; } return b; }
function clamp(k) { const k2 = new Uint8Array(k); k2[0] &= 248; k2[31] &= 127; k2[31] |= 64; return k2; }
function refX25519(kb, ub) {          /* plain BigInt Montgomery ladder */
  const k = le2big(clamp(kb));
  let x1 = le2big(ub) & ((1n << 255n) - 1n);
  let x2 = 1n, z2 = 0n, x3 = x1, z3 = 1n, swap = 0n;
  const cswap = (s, a, b) => (s ? [b, a] : [a, b]);
  for (let t = 254; t >= 0; t--) {
    const kt = (k >> BigInt(t)) & 1n;
    swap ^= kt;
    [x2, x3] = cswap(swap, x2, x3); [z2, z3] = cswap(swap, z2, z3);
    swap = kt;
    const A = mod(x2 + z2), AA = mod(A * A), B = mod(x2 - z2), BB = mod(B * B), E = mod(AA - BB);
    const C = mod(x3 + z3), D = mod(x3 - z3), DA = mod(D * A), CB = mod(C * B);
    x3 = mod((DA + CB) ** 2n); z3 = mod(x1 * mod((DA - CB) ** 2n));
    x2 = mod(AA * BB); z2 = mod(E * mod(AA + 121665n * E));
  }
  [x2, x3] = cswap(swap, x2, x3); [z2, z3] = cswap(swap, z2, z3);
  /* z2^(p-2) via square-and-multiply (direct BigInt pow overflows) */
  let r = 1n, b = mod(z2), e = P - 2n;
  while (e > 0n) { if (e & 1n) r = mod(r * b); b = mod(b * b); e >>= 1n; }
  return big2le(mod(x2 * r));
}

/* 1) roundtrip via public API: pub(9-scalarmult) then verify against ref */
let bad = 0;
for (let i = 0; i < 200; i++) {
  const k = crypto.randomBytes(32), u = crypto.randomBytes(32);
  const mine = Buffer.from(jsX(k, u)).toString('hex');
  const ref = Buffer.from(refX25519(k, u)).toString('hex');
  if (mine !== ref) { if (bad++ < 3) console.log(`#${i} MINE ${mine}\n#${i} REF  ${ref}`); }
}
console.log(bad === 0 ? 'ladder matches BigInt reference (200 cases)' : `ladder MISMATCHES: ${bad}/200`);
