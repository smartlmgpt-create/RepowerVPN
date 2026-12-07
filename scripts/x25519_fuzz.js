#!/usr/bin/env node
/* Fuzz the page's own X25519 (the pure-JS implementation embedded in index.html)
   against Node's OpenSSL-backed X25519.
     - RFC 7748 test vector 1 (and the base-point public-key derivation)
     - 3000 random (priv, u) pairs: js scalar must equal Node diffieHellman
     - edge cases: u = base 9, u = 0 (result 0), u = 2^255-1, clamped extremes
   Usage: node scripts/x25519_fuzz.js app/assets/index.html */
'use strict';
const fs = require('fs');
const crypto = require('crypto');
const vm = require('vm');

const file = process.argv[2] || 'app/assets/index.html';
const html = fs.readFileSync(file, 'utf8');
const blocks = [...html.matchAll(/<script(?:\s[^>]*)?>([\s\S]*?)<\/script>/gi)].map(m => m[1]);

function makeEl() {
  const target = function () {};
  return new Proxy(target, {
    get(t, k) {
      if (k === 'classList') return { add() {}, remove() {}, toggle() {}, contains() { return false; } };
      if (k === 'style') return new Proxy({}, { get: () => '', set: () => true });
      if (k === 'dataset') return {};
      if (k === 'children' || k === 'childNodes') return [];
      if (k === 'addEventListener') return () => {};
      if (k === 'querySelectorAll') return () => [];
      if (k === 'getAttribute' || k === 'getContext') return () => null;
      if (k === 'value' || k === 'textContent' || k === 'innerHTML' || k === 'className' || k === 'id') return '';
      if (k === 'length') return 0;
      if (typeof k === 'symbol') return undefined;
      return makeEl();
    },
    set() { return true; },
    apply() { return makeEl(); },
  });
}
const storage = {};
const sandbox = {
  console, atob, btoa,
  addEventListener() {},
  document: { getElementById: () => makeEl(), querySelector: () => makeEl(), querySelectorAll: () => [],
    addEventListener() {}, createElement: () => makeEl(), body: makeEl(), documentElement: makeEl(), readyState: 'loading', cookie: '' },
  navigator: { userAgent: 'node' },
  location: { href: '', search: '', hash: '', reload() {} },
  localStorage: { getItem: k => (k in storage ? storage[k] : null), setItem: (k, v) => { storage[k] = String(v); }, removeItem: k => { delete storage[k]; } },
  setTimeout: () => 0, setInterval: () => 0, clearTimeout() {}, clearInterval() {},
  requestAnimationFrame: () => 0,
  crypto: { getRandomValues: a => crypto.randomFillSync(a) },
};
sandbox.window = sandbox;
vm.createContext(sandbox);
blocks.forEach((code, i) => { try { vm.runInContext(code, sandbox, { filename: `b${i}.js` }); } catch (e) { console.log(`block ${i}: ${e.message}`); } });

const jsX = vm.runInContext('X25519.scalarmult', sandbox, { filename: 'x.js' });
const jsBase = vm.runInContext('X25519.base', sandbox, { filename: 'x.js' });
if (typeof jsX !== 'function') { console.error('X25519.scalarmult not found in page'); process.exit(2); }

/* --- Node X25519 helpers (raw 32-byte keys via DER wrappers) --- */
const PKCS8 = Buffer.from('302e020100300506032b656e04220420', 'hex');
const SPKI = Buffer.from('302a300506032b656e032100', 'hex');
function nodeX25519(privRaw, uRaw) {
  const priv = crypto.createPrivateKey({ key: Buffer.concat([PKCS8, privRaw]), format: 'der', type: 'pkcs8' });
  const pub = crypto.createPublicKey({ key: Buffer.concat([SPKI, uRaw]), format: 'der', type: 'spki' });
  return new Uint8Array(crypto.diffieHellman({ privateKey: priv, publicKey: pub }));
}

let n = 0;
function eq(js, ref, label) {
  n++;
  const a = Buffer.from(js).toString('hex'), b = Buffer.from(ref).toString('hex');
  if (a !== b) { console.error(`MISMATCH ${label}\n  js : ${a}\n  ref: ${b}`); process.exit(1); }
}
const hexToU8 = h => new Uint8Array(Buffer.from(h, 'hex'));

/* RFC 7748 §5.2 vector 1 */
const v1k = hexToU8('a546e36bf0527c9d3b16154b82465edd62144c0ac1fc5a18506a2244ba449ac4');
const v1u = hexToU8('e6db6867583030db3594c1a424b15f7c726624ec26b3353b10a903a6d0ab1c4c');
eq(jsX(v1k, v1u), nodeX25519(Buffer.from(v1k), Buffer.from(v1u)), 'rfc7748 vector1');
/* RFC 7748 §6.1: public key of the scalar (base point 9) */
eq(jsX(v1k, jsBase), nodeX25519(Buffer.from(v1k), Buffer.from(jsBase)), 'rfc7748 pubkey');
console.log('RFC 7748 vectors: OK');

/* edge cases Node accepts */
const edges = {
  'u=base9': jsBase,
  'u=1': hexToU8('01' + '00'.repeat(31)),
  'u=2^255-1': hexToU8('ff'.repeat(31) + '7f'),
  'u=p-1': hexToU8('ec' + 'ff'.repeat(30) + '7f'),
  'priv=max': hexToU8('ff'.repeat(32)),
  'priv=1': hexToU8('01' + '00'.repeat(31)),
};
for (const [label, u] of Object.entries(edges)) {
  for (const [lk, k] of [['randpriv', crypto.randomBytes(32)], ['privmax', edges['priv=max']], ['priv1', edges['priv1']]]) {
    try { eq(jsX(k, u), nodeX25519(Buffer.from(k), Buffer.from(u)), `${label}/${lk}`); }
    catch (e) { console.log(`skip ${label}/${lk} (openssl refused: ${e.message.split('\n')[0]})`); }
  }
}
/* u = all zero -> result must be all zero (RFC) */
const z = new Uint8Array(32);
eq(jsX(crypto.randomBytes(32), z), new Uint8Array(32), 'u=0 -> 0');
console.log('edge cases: OK');

/* fuzz */
for (let i = 0; i < 3000; i++) {
  const k = crypto.randomBytes(32);
  let u = crypto.randomBytes(32);
  if (i % 10 === 0) u[31] &= 0x7f;                    /* both masked and unmasked bit-255 inputs */
  eq(jsX(k, u), nodeX25519(k, u), `fuzz#${i}`);
}
console.log(`ALL OK: ${n} X25519 matches against OpenSSL`);
