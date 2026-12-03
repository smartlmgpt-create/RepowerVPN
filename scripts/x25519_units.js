#!/usr/bin/env node
/* Debug 2: unit-test each field primitive of the page's X25519 against BigInt. */
'use strict';
const fs = require('fs'), crypto = require('crypto'), vm = require('vm');
const html = fs.readFileSync(process.argv[2] || 'app/assets/index.html', 'utf8');
const start = html.indexOf('var X25519 = (function(){');
if (start < 0) { console.error('X25519 IIFE not found'); process.exit(2); }
const retAt = html.indexOf('return { scalarmult: ladder, base:', start);
if (retAt < 0) { console.error('scalarmult return not found'); process.exit(2); }
const end = html.indexOf('})();', retAt);
let src = html.slice(start, end + 5);
src = src.replace('return { scalarmult: ladder, base: (function(){ var b=new Uint8Array(32); b[0]=9; return b; })() };',
  'return { scalarmult: ladder, fe:fe, fromBytes:fromBytes, toBytes:toBytes, carry:carry, mul:mul, mulInt:mulInt, add:add, sub:sub, invert:invert, geP:geP };');
const sandbox = { console, Uint8Array, Float64Array, Math, window: {} };
sandbox.window = sandbox;
vm.createContext(sandbox);
const X = vm.runInContext(src + '\nX25519;', sandbox, { filename: 'x.js' });

const P = 2n ** 255n - 19n;
const mod = a => ((a % P) + P) % P;
function le2big(u8) { let x = 0n; for (let i = 31; i >= 0; i--) x = (x << 8n) | BigInt(u8[i]); return x; }
function fe2big(f) { let x = 0n; for (let i = 15; i >= 0; i--) x = (x << 16n) | BigInt(Math.round(f[i])); return x; }
function big2fe(x) { const f = new Float64Array(16); for (let i = 0; i < 16; i++) { f[i] = Number(x & 65535n); x >>= 16n; } return f; }
function big2le(x) { const b = new Uint8Array(32); for (let i = 0; i < 32; i++) { b[i] = Number(x & 255n); x >>= 8n; } return b; }

function rand32() { return new Uint8Array(crypto.randomBytes(32)); }
function randFe() { return big2fe(mod(le2big(rand32()))); }

let fails = 0;
function chk(label, ok, extra) { if (!ok) { fails++; if (fails < 6) console.log('FAIL', label, extra || ''); } }

/* toBytes(fromBytes(x)) == x for canonical x */
for (let i = 0; i < 500; i++) {
  const b = big2le(mod(le2big(rand32())));
  const rt = Buffer.from(X.toBytes(X.fromBytes(b))).toString('hex');
  chk('roundtrip', rt === Buffer.from(b).toString('hex'), rt);
}
/* mul / add / sub / mulInt — results are mod-p correct but may be non-canonical
   (limb value ≡ want mod p, limbs < 2^16, total < 2^256) */
for (let i = 0; i < 500; i++) {
  const a = randFe(), b = randFe();
  const ab = fe2big(a), bb = fe2big(b);

  const okShape = f => { let v = 0n; for (let i2 = 0; i2 < 16; i2++) { if (Math.round(f[i2]) < 0 || Math.round(f[i2]) > 65535) return false; v += BigInt(Math.round(f[i2])) << BigInt(16 * i2); } return v < (1n << 256n); };
  const mr = X.mul(a, b);
  chk('mul', fe2big(mr) % P === mod(ab * bb) % P && okShape(mr), `got ${fe2big(mr)} want ${mod(ab*bb)}`);
  const ar = X.add(a, b);
  chk('add', fe2big(ar) % P === mod(ab + bb) % P && okShape(ar), '');
  const sr = X.sub(a, b);
  chk('sub', fe2big(sr) % P === mod(ab - bb) % P && okShape(sr), '');
  const c = 121665;
  const ir = X.mulInt(a, c);
  chk('mulInt', fe2big(ir) % P === mod(ab * BigInt(c)) % P && okShape(ir), '');
}
/* invert: product ≡ 1 mod p, canonical output via toBytes must be 0x01||0x00*31 */
for (let i = 0; i < 100; i++) {
  const a = randFe(), ab = fe2big(a);
  if (ab === 0n) continue;
  const inv = X.invert(a);
  chk('invert', fe2big(X.mul(inv, a)) % P === 1n && okShape(inv), '');
  chk('invert-canonical', Buffer.from(X.toBytes(X.mul(inv, X.fromBytes(big2le(ab))))).toString('hex') === Buffer.from(big2le(1n)).toString('hex'), '');
}
console.log(fails === 0 ? 'field primitives OK (roundtrip, mul, add, sub, mulInt, invert)' : `FAILURES: ${fails}`);
