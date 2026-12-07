#!/usr/bin/env node
// Check the app UI (app/assets/index.html) outside the WebView, by running the page's own
// code with stubbed DOM / native bridge:
//   1) every <script> block must parse;
//   2) buildConfig() for each protocol / route mode: the tun inbound carries nothing that
//      makes Xray touch netlink on Android, and the local HTTP proxy (127.0.0.1:10809) exists;
//   3) subscriptions: usage header parsing, config sync on refresh, request <-> result mapping,
//      HTTP errors, refresh-all ordering, list cap.
// Usage: node check_index_js.js <path/to/index.html>
'use strict';
const fs = require('fs');
const path = require('path');
const vm = require('vm');
const { webcrypto } = require('crypto');

const file = process.argv[2];
if (!file) { console.error('usage: node check_index_js.js <index.html>'); process.exit(2); }
const html = fs.readFileSync(file, 'utf8');
const scriptTags = [...html.matchAll(/<script\b([^>]*)>([\s\S]*?)<\/script>/gi)];
const scripts = scriptTags.map(m => {
  const src = m[1].match(/\bsrc=["']([^"']+)["']/i);
  return { name: src ? src[1] : `inline-${m.index}.js`,
    code: src ? fs.readFileSync(path.join(path.dirname(file), src[1].replace(/\//g, path.sep)), 'utf8') : m[2] };
});
console.log(`script blocks: ${scripts.length}`);

// 1) syntax
scripts.forEach(script => new vm.Script(script.code, { filename: script.name }));
console.log('syntax: all blocks parse');

// 2) permissive DOM stubs so the top-level code of the page can run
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
function makeIconButton(title) {
  const attributes = { title };
  let html = '<svg></svg>';
  let text = '';
  const el = {
    addEventListener() {},
    setAttribute(name, value) { attributes[name] = String(value); },
    getAttribute(name) { return attributes[name] || null; },
  };
  Object.defineProperty(el, 'innerHTML', {
    get() { return html; },
    set(value) { html = String(value); text = ''; },
  });
  Object.defineProperty(el, 'textContent', {
    get() { return text; },
    set(value) { text = String(value); html = ''; },
  });
  return el;
}
function makeSelect() {
  return { firstChild: null, appendChild() {}, addEventListener() {}, value: '', disabled: false };
}
const iconButtons = {
  btnShare: makeIconButton('اشتراک‌گذاری'),
  btnQlog: makeIconButton('لاگ'),
};
const packSelects = { selPackTheme: makeSelect(), selPackLayout: makeSelect() };
const authElements = Object.fromEntries(
  ['mozillaAuthStatus', 'mozillaAuthState', 'btnMozillaAuth', 'btnMozillaLogout']
    .map(id => [id, { textContent: '', disabled: false, style: {} }]),
);
const storage = { polyv5_cfg: JSON.stringify({
  route: 'smart', ads: true, fail: true, best: true, mtu: 1500, loglevel: 'warning',
  autoSub: true, bypass: '', warpFb: true,
}) };
const sandbox = {
  console, atob, btoa,   // WebView globals the vm context does not have by default
  document: {
    getElementById: id => authElements[id] || iconButtons[id] || packSelects[id] || makeEl(), querySelector: () => makeEl(), querySelectorAll: () => [],
    addEventListener() {}, createElement: () => makeEl(),
    body: makeEl(), documentElement: makeEl(), readyState: 'loading', cookie: '',
  },
  crypto: webcrypto,
  addEventListener() {},
  navigator: { userAgent: 'node' },
  location: { href: '', search: '', hash: '', reload() {} },
  localStorage: {
    getItem: k => (k in storage ? storage[k] : null),
    setItem: (k, v) => { storage[k] = String(v); },
    removeItem: k => { delete storage[k]; },
  },
  // timers never fire here; tests that need the timeout logic call the code directly
  setTimeout: () => 0, setInterval: () => 0, clearTimeout() {}, clearInterval() {},
  requestAnimationFrame: () => 0,
};
sandbox.window = sandbox;
vm.createContext(sandbox);

scripts.forEach(script => {
  try { vm.runInContext(script.code, sandbox, { filename: script.name }); }
  catch (e) { console.log(`note: ${script.name} stopped at top level (DOM stub): ${e.message}`); }
});

const run = code => vm.runInContext(code, sandbox, { filename: 'check.js' });
let checks = 0;
const ok = cond => { checks++; if (!cond) throw new Error('check failed: ' + new Error().stack.split('\n')[2]); };
const initialLang = run('LANG');
run("LANG='fa'");
ok(run("tr('اتصال برقرار شد')") === 'اتصال برقرار شد');
run("LANG='en'");
ok(run("tr('اتصال برقرار شد')") === 'Connected');
run("LANG='ru'");
ok(run("tr('اتصال برقرار شد')") === 'Подключено');
ok(run("RU_NAV.pgHome") === 'Главная' && run("RU_TEXT.stateBig") === 'Нет соединения');
run("LANG='en'; applyLang()");
ok(run("document.getElementById('btnShare').innerHTML") === '<svg></svg>');
ok(run("document.getElementById('btnQlog').innerHTML") === '<svg></svg>');
ok(run("document.getElementById('btnShare').getAttribute('aria-label')") === 'Share');
run("LANG='ru'; applyLang()");
ok(run("document.getElementById('btnShare').innerHTML") === '<svg></svg>');
ok(run("document.getElementById('btnQlog').getAttribute('aria-label')") === 'Журнал');
run("LANG='en'; updateMozillaAuthUI({configured:true,state:'refresh_pending',signedIn:false})");
ok(authElements.mozillaAuthStatus.textContent === 'Refreshing your session…');
ok(authElements.btnMozillaAuth.textContent === 'Refreshing…' && authElements.btnMozillaAuth.disabled);
ok(authElements.btnMozillaLogout.style.display === '');
run("LANG='ru'; updateMozillaAuthUI({configured:true,state:'token_expired',signedIn:false})");
ok(authElements.mozillaAuthStatus.textContent === 'Срок сеанса истёк. Войдите снова.');
ok(authElements.btnMozillaLogout.style.display === '');
const contentPackPath = path.resolve(path.dirname(file), '..', '..', 'updates', 'content-packs', 'content-pack-2.json');
const contentPack = JSON.parse(fs.readFileSync(contentPackPath, 'utf8'));
run(`CONTENT_PACK=validateContentPack(${JSON.stringify(contentPack)})`);
run("LANG='en'");
ok(run("tr('متوجه شدم')") === 'Understood');
run("LANG='ru'");
ok(run("tr('متوجه شدم')") === 'Понятно');
run("LANG='fa'");
ok(run("tr('متوجه شدم')") === 'متوجه شدم');
const privacyRouteText = 'در حالت VPN، مسیرهای IPv4 و IPv6 از تونل عبور می‌کنند و DNS از DoH رمزگذاری‌شده استفاده می‌کند. هنگام تعویض سرور، مسیر VPN حفظ می‌شود. خود برنامه برای مدیریت اتصال و برنامه‌هایی که در Per-App انتخاب کرده‌اید خارج از تونل هستند.';
ok(run(`TX[${JSON.stringify(privacyRouteText)}]`) === undefined);
ok(run(`TXS[${JSON.stringify(privacyRouteText)}]`).startsWith('While VPN is active'));
ok(run(`RU_TXS[${JSON.stringify(privacyRouteText)}]`).startsWith('При активном VPN'));
ok(run("contentPackFlag('mozillaAuthPreview')") === false);
run("CONTENT_PACK.featureFlags.mozillaAuthPreview=true");
ok(run("contentPackFlag('mozillaAuthPreview')") === true);
const legacyPack = JSON.parse(JSON.stringify(contentPack));
legacyPack.version = 1;
delete legacyPack.featureFlags.mozillaAuthPreview;
run(`CONTENT_PACK=validateContentPack(${JSON.stringify(legacyPack)})`);
ok(run("CONTENT_PACK.featureFlags.mozillaAuthPreview") === false);
run('CONTENT_PACK=null');
ok(run("contentPackFlag('mozillaAuthPreview')") === false);
const unsafePack = JSON.parse(JSON.stringify(contentPack));
unsafePack.themes.ocean.colors.bg = 'url(https://example.invalid)';
ok(run(`(function(){try{validateContentPack(${JSON.stringify(unsafePack)});return false;}catch(e){return true;}})()`));
const executablePack = JSON.parse(JSON.stringify(contentPack));
executablePack.scripts = { startup: 'alert(1)' };
ok(run(`(function(){try{validateContentPack(${JSON.stringify(executablePack)});return false;}catch(e){return true;}})()`));
run('CONTENT_PACK=null');
run(`LANG=${JSON.stringify(initialLang)}`);
ok(run('S.cfg.autoReconnect') === true && JSON.parse(storage.polyv5_cfg).autoReconnect === true);
const normalizedErrors = JSON.parse(run(`(function(){
  var oldLang=LANG, oldState=S.state, oldFail=S.cfg.fail, oldWarp=S.cfg.warpFb;
  var oldCurrent=S.curId, oldConnecting=S.connectingId, oldSetStateUI=setStateUI, messages=[];
  S.cfg.fail=false; S.cfg.warpFb=false; S.curId=null; S.connectingId=null;
  setStateUI=function(message){ messages.push(message); };
  LANG='en'; handleState('error:SocketTimeoutException: Read timed out'); var enTimeout=messages.pop();
  handleState('error:TLS handshake failure with technical details'); var enGeneric=messages.pop();
  LANG='ru'; handleState('error:timeout'); var ruTimeout=messages.pop();
  LANG='fa'; handleState('error:connection refused'); var faGeneric=messages.pop();
  LANG=oldLang; S.state=oldState; S.cfg.fail=oldFail; S.cfg.warpFb=oldWarp;
  S.curId=oldCurrent; S.connectingId=oldConnecting; setStateUI=oldSetStateUI;
  return JSON.stringify([enTimeout,enGeneric,ruTimeout,faGeneric]);
})()`));
ok(normalizedErrors[0] === 'Timeout — no response' && normalizedErrors[1] === 'Connection error');
ok(normalizedErrors[2] === 'Тайм-аут — нет ответа' && normalizedErrors[3] === 'خطای اتصال');
console.log('connection errors: timeout and generic messages are localized without exposing raw errors');
const WARP_EPS_RE = /^(162\.159\.(192|193|195)\.\d+|188\.114\.\d+):\d{4,5}$/;

// ---------------------------------------------------------------- config
const protos = ['vless', 'vmess', 'trojan', 'ss', 'socks', 'http'];
const routes = ['global', 'smart', 'noir'];
let combos = 0;
for (const route of routes) {
  if (run(`S.cfg.route = ${JSON.stringify(route)}; S.cfg.route`) !== route) throw new Error(`route "${route}" not applied`);
  for (const proto of protos) {
    const srv = {
      id: 't1', proto, host: 'ipfast.kingmna.com', port: 443, uuid: '00000000-0000-0000-0000-000000000000',
      flow: '', aid: 0, scy: 'auto', password: 'x', method: 'aes-128-gcm', user: '', pass: '', net: 'tcp',
      tls: true, security: 'reality', sni: 'ipfast.kingmna.com', path: '/', host2: '',
    };
    // buildConfig() returns the JSON text that is handed to the Android bridge
    const cfg = JSON.parse(run(`buildConfig(${JSON.stringify(srv)})`));
    const tun = cfg.inbounds.find(i => i.protocol === 'tun');
    const http = cfg.inbounds.find(i => i.protocol === 'http');
    ok(tun && tun.settings && tun.settings.name);                        // empty name -> Xray enumerates interfaces
    ok(!('autoOutboundsInterface' in tun.settings));
    ok(!('autoSystemRoutingTable' in tun.settings));
    ok(http && http.listen === '127.0.0.1' && http.port === 10809);      // native side dials this port
    // DNS: tun port 53 must be hijacked and answered locally, or a server that carries no
    // UDP leaves the VPN "connected" with no working name resolution at all
    ok(cfg.outbounds.length === 4 && cfg.outbounds.some(o => o.protocol === 'dns' && o.tag === 'dns'));
    const r0 = cfg.routing.rules[0];
    ok(r0.inboundTag && r0.inboundTag[0] === 'tun' && r0.port === 53 && r0.outboundTag === 'dns');
    ok(cfg.dns && cfg.dns.queryStrategy === 'UseIP');
    ok(cfg.dns.servers.length === 2);
    ok(cfg.dns.servers.every(server => /^https:\/\/(1\.1\.1\.1|8\.8\.8\.8)\/dns-query$/.test(server)));
    ok(!JSON.stringify(cfg.dns.servers).match(/178\.22\.122\.100|185\.51\.200\.2|:53/));
    ok(cfg.routing.rules.length >= 2);
    combos++;
  }
}
console.log(`buildConfig: ${combos} combinations OK (tun safe, loopback proxy 127.0.0.1:10809)`);

// Server failover must start the next core without stopping the Android VPN service/TUN.
const failoverEvents = JSON.parse(run(`(function(){
  var oldServers=S.servers, oldPing=S.ping, oldCur=S.curId, oldIdx=S.failIdx;
  var oldNb=nb, oldConnect=doConnect, oldTimeout=setTimeout, events=[];
  nb=function(name){ events.push(name); };
  doConnect=function(id){ events.push('connect:'+id); };
  setTimeout=function(callback){ callback(); return 0; };
  S.servers=[{id:'old',name:'Old',host:'old.example'},{id:'next',name:'Next',host:'next.example'}];
  S.ping={}; S.curId='old'; S.failIdx=0;
  failoverNext();
  S.servers=oldServers; S.ping=oldPing; S.curId=oldCur; S.failIdx=oldIdx;
  nb=oldNb; doConnect=oldConnect; setTimeout=oldTimeout;
  return JSON.stringify(events);
})()`));
ok(failoverEvents.includes('connect:next') && !failoverEvents.includes('disconnect'));
console.log('failover: next server starts without disconnecting the VPN tunnel');
const warpSwitchStart = html.indexOf("document.getElementById('btnWarp')");
const warpSwitchEnd = html.indexOf("document.getElementById('warpReg')", warpSwitchStart);
const warpSwitchHandler = html.slice(warpSwitchStart, warpSwitchEnd);
ok(warpSwitchStart >= 0 && warpSwitchEnd > warpSwitchStart &&
  warpSwitchHandler.includes("connectWarp('manual-switch')") && !warpSwitchHandler.includes("nb('disconnect')"));
console.log('manual WARP switch: replacement keeps the existing VPN route');

// Android's replacement builder must cover IPv6 and keep the old TUN until establishment.
const vpnSvcPath = path.resolve(path.dirname(file), '..', 'smali', 'io', 'polyvpn', 'VpnSvc.smali');
const vpnSvc = fs.readFileSync(vpnSvcPath, 'utf8');
const connectStart = vpnSvc.indexOf('.method private declared-synchronized connect(');
const connectEnd = vpnSvc.indexOf('.end method', connectStart);
const connectBody = vpnSvc.slice(connectStart, connectEnd);
const stopCoreStart = vpnSvc.indexOf('.method private stopCore()V');
const stopCoreEnd = vpnSvc.indexOf('.end method', stopCoreStart);
const stopCoreBody = vpnSvc.slice(stopCoreStart, stopCoreEnd);
ok(/const-string v1, "fd00:1111:2222:1::1"\s+const\/16 v2, 0x80/.test(connectBody));
ok(/const-string v1, "::"\s+const\/4 v2, 0x0\s+invoke-virtual \{v0, v1, v2\}, Landroid\/net\/VpnService\$Builder;->addRoute/.test(connectBody));
ok(connectBody.indexOf('Builder;->establish()') < connectBody.indexOf('->closeTunDescriptor('));
ok(!stopCoreBody.includes('->tun:') && !stopCoreBody.includes('closeTun'));
console.log('Android VPN service: IPv6 default route and TUN-preserving core replacement verified');

// Requests made by the excluded app itself must fail closed instead of retrying outside the VPN.
const projectRoot = path.resolve(path.dirname(file), '..', '..');
const ipFetchStart = html.indexOf('function fetchIpViaRequest()');
const ipFetchEnd = html.indexOf('\n}', ipFetchStart);
const ipFetch = html.slice(ipFetchStart, ipFetchEnd);
ok(ipFetchStart >= 0 && ipFetch.includes('https://api.ip.sb/geoip'));
ok(!ipFetch.includes('http://') && !ipFetch.includes('ip-api.com'));
ok(!/\bfetch\s*\(/.test(html));
const networkPolicy = fs.readFileSync(path.join(projectRoot, 'java_src', 'NetworkPolicy.java'), 'utf8');
ok(networkPolicy.includes('"disconnected".equals(value)'));
ok(networkPolicy.includes('Could not read VPN state; refusing direct network access'));
ok(networkPolicy.includes('url.openConnection(throughTunnel ? TUNNEL_PROXY : Proxy.NO_PROXY)'));
ok(networkPolicy.includes('"CONNECT " + authority + ":" + port + " HTTP/1.1\\r\\n"'));
const mainActivity = fs.readFileSync(path.resolve(path.dirname(file), '..', 'smali', 'io', 'polyvpn', 'MainActivity.smali'), 'utf8');
const openConnStart = mainActivity.indexOf('.method openConn(');
const openConnEnd = mainActivity.indexOf('.end method', openConnStart);
ok(openConnStart >= 0 && mainActivity.slice(openConnStart, openConnEnd).includes('NetworkPolicy;->requiresTunnel()Z'));
const subFetch = fs.readFileSync(path.resolve(path.dirname(file), '..', 'smali', 'io', 'polyvpn', 'MainActivity$Bridge$10.smali'), 'utf8');
ok(subFetch.includes('NetworkPolicy;->requiresTunnel()Z'));
ok(subFetch.includes('if-nez v7, :cond_f'));
ok(subFetch.includes('NetworkPolicy;->openConnection(Ljava/net/URL;Z)Ljava/net/URLConnection;'));
const openUrlStart = mainActivity.indexOf('.method openUrl(');
const openUrlEnd = mainActivity.indexOf('.end method', openUrlStart);
ok(mainActivity.slice(openUrlStart, openUrlEnd).includes('NetworkPolicy;->requiresTunnel()Z'));
const tcpStart = mainActivity.indexOf('.method static tcp(');
const tcpEnd = mainActivity.indexOf('.end method', tcpStart);
ok(tcpStart >= 0 && mainActivity.slice(tcpStart, tcpEnd).includes('NetworkPolicy;->connectSocket(Ljava/net/Socket;Ljava/lang/String;II)V'));
const warpSmali = fs.readFileSync(path.resolve(path.dirname(file), '..', 'smali_classes4', 'io', 'polyvpn', 'WarpHttp.smali'), 'utf8');
ok(warpSmali.includes('invoke-static {}, Lio/polyvpn/NetworkPolicy;->requiresTunnel()Z'));
ok(!warpSmali.includes('sget-object v2, Lio/polyvpn/VpnSvc;->state:Ljava/lang/String;'));
const updater = fs.readFileSync(path.join(projectRoot, 'java_src', 'DeltaUpdateManager.java'), 'utf8');
const contentPacks = fs.readFileSync(path.join(projectRoot, 'java_src', 'ContentPackManager.java'), 'utf8');
const warpHttp = fs.readFileSync(path.join(projectRoot, 'java_src', 'WarpHttp.java'), 'utf8');
ok(updater.includes('NetworkPolicy.openConnection(url, throughTunnel)'));
ok(contentPacks.includes('NetworkPolicy.openConnection(url, tunnelFirst)'));
ok(warpHttp.includes('boolean viaProxy = NetworkPolicy.requiresTunnel()'));
ok(warpHttp.includes('viaProxy = viaProxy || NetworkPolicy.requiresTunnel()'));
ok(!warpHttp.includes('for (int attempt = 0; attempt < 2; attempt++)'));
console.log('app-owned IP, subscription, updater, content-pack, and WARP requests fail closed through the VPN');

const authManager = fs.readFileSync(path.join(projectRoot, 'java_src', 'MozillaAuthManager.java'), 'utf8');
const authStore = fs.readFileSync(path.join(projectRoot, 'java_src', 'MozillaTokenStore.java'), 'utf8');
const authConfig = fs.readFileSync(path.join(projectRoot, 'java_src', 'MozillaOAuthConfig.java'), 'utf8');
const authManifest = fs.readFileSync(path.resolve(path.dirname(file), '..', 'AndroidManifest.xml'), 'utf8');
ok(authConfig.includes('static final String CLIENT_ID = ""'));
ok(authConfig.includes('static final String REDIRECT_URI = "io.repower.vpn:/oauth2redirect"'));
ok(authManager.includes('code_challenge_method", "S256"'));
ok(authManager.includes('OAuthPkce.matches(expectedState, actualState)'));
ok(authManager.includes('NetworkPolicy.openConnection('));
ok(authStore.includes('AES/GCM/NoPadding') && authStore.includes('"AndroidKeyStore"'));
ok(authManifest.includes('android:scheme="io.repower.vpn" android:path="/oauth2redirect"'));
ok(!authManager.includes('a2270f727f45f648'));
console.log('Mozilla OAuth scaffold: PKCE/state, Keystore encryption, redirect, and disabled client config verified');

// ---------------------------------------------------------------- WARP (configless fallback)
// without an identity the warp config must fail loudly, never build a half config
let threw = false;
try { run(`buildConfig({id:'__warp__', proto:'warp', host:'cloudflare', port:2408, name:'Cloudflare WARP'})`); }
catch (e) { threw = true; }
ok(threw);
// with a stored identity: wireguard outbound carrying the WARP registration material
const warpRun = (expr) => run(`(function(){
  LS_.setItem('polyv5_warp', JSON.stringify({ priv:'PRIVPRIVPRIVPRIVPRIVPRIVPRIVPRIVPRIV0=', pub:'PUBPUB==',
    id:'devid123', token:'tok', v4:'172.16.0.2/32', v4ip:'172.16.0.2',
    peer:'bmXOC+F1FxEMF9dyiK2H5/1SUtzH0JuVo51h2wPfgyo=', cid:'AAAA', at:${Date.now()}, epIdx:0 }));
  try { return JSON.stringify({ ok:true, v: ${expr} }); } catch(e) { return JSON.stringify({ ok:false, err:String(e) }); }
})()`);
const warpJson = JSON.parse(warpRun(`JSON.parse(buildConfig({id:'__warp__', proto:'warp', host:'cloudflare', port:2408, name:'Cloudflare WARP'}))`));
ok(warpJson.ok);
const wcfg = warpJson.v;
const wg = wcfg.outbounds.find(o => o.protocol === 'wireguard');
ok(wg && wg.tag === 'proxy');
ok(wg.settings.secretKey === 'PRIVPRIVPRIVPRIVPRIVPRIVPRIVPRIVPRIV0=');
ok(Array.isArray(wg.settings.address) && wg.settings.address[0] === '172.16.0.2');
ok(wg.settings.peers.length === 1);
const wpeer = wg.settings.peers[0];
ok(wpeer.publicKey === 'bmXOC+F1FxEMF9dyiK2H5/1SUtzH0JuVo51h2wPfgyo=');   // Cloudflare WARP server key
ok(wpeer.allowedIps.join() === '0.0.0.0/0,::/0');
ok(WARP_EPS_RE.test(wpeer.endpoint));                                     // a known Cloudflare edge endpoint
ok(JSON.stringify(wpeer.reserved) === JSON.stringify([0,0,0]));           // client_id 'AAAAAA==' -> 3 bytes
ok(wcfg.inbounds.find(i => i.protocol === 'http').port === 10809);        // tunnel proxy still present
ok(wcfg.inbounds.find(i => i.protocol === 'tun').settings.name === 'xray0');
ok(wcfg.outbounds.length === 4);
// reserved decoding and endpoint rotation
ok(run(`JSON.stringify(warpReserved('AAAA'))`) === '[0,0,0]');
ok(run(`JSON.stringify(warpReserved('////'))`) === '[255,255,255]');
ok(run(`JSON.stringify(warpReserved('xyz!'))`) === 'null');
ok(JSON.parse(run(`JSON.stringify(warpIdNow())`)).id === 'devid123');
const rot = JSON.parse(run(`(function(){ warpRotEp(); warpRotEp(); var i=warpIdNow().epIdx; warpRotEp();
  return JSON.stringify({i2:i, i3:warpIdNow().epIdx, len:WARP.EPS.length, ep:warpEp(warpIdNow())}); })()`));
ok(rot.i2 === 2 && rot.i3 === 3 && rot.len >= 6 && WARP_EPS_RE.test(rot.ep));
ok(JSON.parse(run(`JSON.stringify(WARP_SRV())`)).proto === 'warp');
// curSrv/srvById resolve the virtual warp server
ok(JSON.parse(run(`(function(){ var prev=S.curId; S.curId='__warp__'; var r=JSON.stringify({n:curSrv().name, p:srvById('__warp__').proto}); S.curId=prev; return r; })()`)).n === 'Cloudflare WARP');
// the page's own X25519 must agree with Node's OpenSSL on 3 pairs
{
  const crypto = require('crypto');
  const PKCS8 = Buffer.from('302e020100300506032b656e04220420', 'hex');
  const SPKI = Buffer.from('302a300506032b656e032100', 'hex');
  const nodeX = (priv, u) => new Uint8Array(crypto.diffieHellman({
    privateKey: crypto.createPrivateKey({ key: Buffer.concat([PKCS8, priv]), format: 'der', type: 'pkcs8' }),
    publicKey: crypto.createPublicKey({ key: Buffer.concat([SPKI, u]), format: 'der', type: 'spki' }) }));
  for (let i = 0; i < 3; i++) {
    const k = crypto.randomBytes(32), u = crypto.randomBytes(32);
    const js = Buffer.from(run(`X25519.scalarmult(new Uint8Array([${[...k].join(',')}]), new Uint8Array([${[...u].join(',')}]))`));
    ok(Buffer.compare(js, Buffer.from(nodeX(k, u))) === 0);
  }
}
console.log('WARP: configless outbound (wireguard), identity guard, endpoint rotation, X25519 vs OpenSSL');

// ---------------------------------------------------------------- usage header
const ui = info => run(`JSON.stringify(parseUserInfo(${JSON.stringify(info || '')}))`);
let u = JSON.parse(ui('upload=100; download=950; total=2000; expire=1700000000'));
ok(u.used === 1050 && u.left === 950 && u.download === 950 && u.upload === 100);
u = JSON.parse(ui('download=5; total=10; upload=2'));                   // other key order
ok(u.left === 3 && u.used === 7);
u = JSON.parse(ui('')); ok(Object.keys(u).length === 0);
ok(JSON.stringify(JSON.parse(ui(null))) === '{}');
console.log('parseUserInfo: any key order, missing header -> empty');

// ---------------------------------------------------------------- sync on refresh
const link = (host, name, extra) => `vless://11111111-1111-1111-1111-111111111111@${host}:443?type=ws&security=tls${extra || ''}#${encodeURIComponent(name)}`;
const parsed = run(`JSON.stringify(['${link('1.1.1.1', 'A old')}', '${link('2.2.2.2', 'B')}'].map(parseLink))`);
const out = JSON.parse(run(`(function(){
  var a = parseLink(${JSON.stringify(link('1.1.1.1', 'A old', '&path=/old'))}); a.id='idA'; a.src='sub1';
  var b = parseLink(${JSON.stringify(link('2.2.2.2', 'B'))}); b.id='idB'; b.src='sub1';
  var m = parseLink(${JSON.stringify(link('9.9.9.9', 'M'))}); m.id='idM'; m.src='manual';
  var c = parseLink(${JSON.stringify(link('3.3.3.3', 'C'))}); c.id='idC'; c.src='sub2';
  S.servers=[a,b,m,c]; S.curId='idA'; S.subs=[{u:'u1',n:'sub1'},{u:'u2',n:'sub2'}];
  // sub1 now lists: A (path changed), C (belongs to sub2 already -> ignored), D (new); B is gone
  var list=[parseLink(${JSON.stringify(link('1.1.1.1', 'A new', '&path=/new'))}), parseLink(${JSON.stringify(link('3.3.3.3', 'C'))}),
            parseLink(${JSON.stringify(link('4.4.4.4', 'D'))}), parseLink(${JSON.stringify(link('4.4.4.4', 'D dup'))})];
  var r = syncServers(list, 'sub1');
  return JSON.stringify({r:r, ids:S.servers.map(function(s){return s.id;}), names:S.servers.map(function(s){return s.name;}),
    srcs:S.servers.map(function(s){return s.src;}), cur:S.curId});
})()`));
// A's path changed: full identity differs -> the old A is dropped and the new one appended
// (a changed path is a different connection), B is gone, C stays with sub2, M stays manual
ok(out.r.added === 2 && out.r.updated === 0 && out.r.removed === 2 && out.r.total === 4);
ok(out.names[0] === 'M' && out.names[2] === 'A new' && out.names[3] === 'D');
ok(out.srcs[2] === 'sub1' && out.cur === null);                          // selection of the removed config cleared
console.log(`syncServers: ${out.r.added} appended, ${out.r.removed} removed; other sources untouched`);

// ---------------------------------------------------------------- request <-> result mapping
const res = JSON.parse(run(`(function(){
  var calls=[]; var _nb = nb; nb = function(name, a, b){ calls.push([name,a,b]); };
  S.subs=[{u:'https://one',n:'s1',info:''},{u:'https://two',n:'s2'}]; S.servers=[];
  fetchSub(S.subs[0]); fetchSub(S.subs[1]);
  var id1 = calls[0][2], id2 = calls[1][2];
  var firstBusy = SUBS_STATE['https://one'].busy, secondBusy = SUBS_STATE['https://two'].busy;
  // answer for "two" arrives first
  onSubResult(id2, {code:200, body:'${link('5.5.5.5','T2')}', info:'upload=1; download=2; total=10', via:'vpn'});
  var oneUntouched = SUBS_STATE['https://one'].busy === true;
  onSubResult(id1, {code:404, body:'<html>404</html>'});
  onSubResult('unknown-id', {code:200, body:'${link('6.6.6.6','X')}'});
  onSubResult(id2, {code:200, body:'${link('7.7.7.7','late')}'});
  var st1=SUBS_STATE['https://one'], st2=SUBS_STATE['https://two'];
  // 200 with a page that has no links is an error, not "OK"
  // (fetchSub() carries the previous usage info into the busy state, as here)
  SUBS_STATE['https://two']={busy:true,pendingId:'z',info:'upload=1; download=2; total=10'}; onSubResult('z',{code:200, body:'<html>login</html>', info:'upload=1; download=2; total=10'});
  nb = _nb;
  return JSON.stringify({firstBusy:firstBusy, secondBusy:secondBusy, oneUntouched:oneUntouched,
    err1:st1.err, info1:st1.info, ok2:st2.ok, info2:st2.info, n2:st2.n, via2:st2.via,
    srcs:S.servers.map(function(s){return s.src;}), hosts:S.servers.map(function(s){return s.host;}),
    emptyErr:SUBS_STATE['https://two'].err, emptyInfo:SUBS_STATE['https://two'].info, busyLeft:!!SUBS_STATE['https://two'].busy});
})()`));
if (!(res.firstBusy && res.secondBusy && res.oneUntouched)) { console.log("mapping state:", JSON.stringify(res)); ok(false); }
ok(res.err1 === 'HTTP 404' && res.info1 === '');
ok(res.ok2 === true && res.n2 === 1 && res.via2 === 'vpn' && res.info2 === 'upload=1; download=2; total=10');
ok(res.srcs.join() === 's2' && res.hosts.join() === '5.5.5.5');            // wrong id / late answer ignored
ok(res.emptyErr.indexOf('HTTP 200') === 0 && res.emptyInfo === 'upload=1; download=2; total=10' && !res.busyLeft);
console.log('onSubResult: answers mapped by id, HTTP 404 / link-less page = error, usage kept');

// ---------------------------------------------------------------- list cap
const cap = JSON.parse(run(`(function(){
  function mk(i, src){ return {id:'x'+i, proto:'vless', host:'10.0.0.'+(i%250+1), port:443, uuid:'u'+i, src:src, name:'n'+i}; }
  var l=[]; for(var i=0;i<6;i++) l.push(mk(i,'Free A')); for(i=6;i<10;i++) l.push(mk(i,'manual')); for(i=10;i<14;i++) l.push(mk(i,'Free B'));
  S.servers=l; S.subs=[{u:'a',n:'Free A',free:true},{u:'b',n:'Free B',free:true}]; S.curId='x6';
  cleanServers(10);
  return JSON.stringify(S.servers.map(function(s){return s.src[0]+s.id;}));
})()`));
ok(cap.length === 10 && cap.filter(s => s[0] === 'm').length === 4);
// the four oldest free configs (x0..x3) go first; everything else keeps its order
ok(cap.join() === 'Fx4,Fx5,mx6,mx7,mx8,mx9,Fx10,Fx11,Fx12,Fx13');
console.log('cleanServers: capped at 10, manual configs kept (' + cap.filter(s => s[0] === 'm').length + ' manual, ' + cap.filter(s => s[0] === 'F').length + ' free)');

// ---------------------------------------------------------------- body formats
const bodies = JSON.parse(run(`JSON.stringify([
  parseSubBody('vless://a@1.1.1.1:443#x\\n\\ntrojan://p@2.2.2.2:443#y\\n# comment'),
  parseSubBody(b64e('ss://YWVzLTEyOC1nY206cHc@3.3.3.3:8388#z\\nvless://a@4.4.4.4:443')),
  parseSubBody('<html>nothing here</html>')])`));
ok(bodies[0].length === 2 && bodies[1].length === 2 && bodies[2].length === 0);
ok(run(`JSON.stringify(parseLink('vless://u@h.com:443?type=xhttp&mode=packet-up&security=tls#n').xmode)`) === '"packet-up"');
console.log('parseSubBody: plain, base64, HTML page');

// ---------------------------------------------------------------- manual add identity
const manual = JSON.parse(run(`(function(){
  S.servers=[];
  // same server, same uuid, different transport: two configs, not one
  var l1 = parseLink('vless://u@h.com:443?type=tcp&security=reality&pbk=K1&flow=xtls-rprx-vision#a');
  var l2 = parseLink('vless://u@h.com:443?type=ws&security=tls&path=/w2#b');
  var added1 = mergeServers([l1], 'manual');
  var added2 = mergeServers([l2], 'manual');
  // a third that differs only in name is the same config and must not duplicate
  var l3 = parseLink('vless://u@h.com:443?type=tcp&security=reality&pbk=K1&flow=xtls-rprx-vision#renamed');
  var added3 = mergeServers([l3], 'manual');
  // manual add accepts a base64 blob and multi-line text (parseSubBody, not a plain split)
  var blob = parseSubBody(b64e('vless://u@h.com:443?type=tcp#x\\nvless://u@i.com:443?type=tcp#y')).map(parseLink).filter(Boolean);
  var added4 = mergeServers(blob, 'manual');
  return JSON.stringify({added1:added1, added2:added2, added3:added3, added4:added4, total:S.servers.length});
})()`));
ok(manual.added1 === 1 && manual.added2 === 1 && manual.added3 === 0 && manual.added4 === 2);
ok(manual.total === 4);
console.log(`srvKey/mergeServers: ${manual.added1}+${manual.added2}+${manual.added4} manual configs with one shared host:port:uuid, rename deduped`);

// ---------------------------------------------------------------- stream settings vs this core
const streams = JSON.parse(run(`(function(){
  var h2 = streamSettings(parseLink('vmess://'+b64e(JSON.stringify({add:'h.com', port:'443', id:'u', net:'h2', host:'w', path:'/p', tls:'tls'}))+'#n'));
  var hdr = streamSettings(parseLink('vless://u@h.com:443?type=tcp&headerType=http&path=/h&host=hh#n'));
  var realWs = streamSettings(parseLink('vless://u@h.com:443?type=ws&security=reality&pbk=K&sni=s#n'));
  var realTcp = streamSettings(parseLink('vless://u@h.com:443?type=tcp&security=reality&pbk=K&sni=s#n'));
  return JSON.stringify({h2:h2, hdr:hdr, realWs:realWs, realTcp:realTcp});
})()`));
ok(streams.h2.network === 'tcp' && !streams.h2.httpSettings);         // h2 transport was removed from this core
const hdrs = streams.hdr.tcpSettings.header.request.headers;
ok(Array.isArray(hdrs.Pragma) && hdrs.Pragma[0] === 'no-cache');        // string values fail the JSON schema
ok(streams.realWs.security === 'tls' && streams.realWs.realitySettings === undefined); // REALITY is tcp/grpc/xhttp only
ok(streams.realTcp.security === 'reality' && streams.realTcp.realitySettings && streams.realTcp.realitySettings.publicKey === 'K');
// removed-features that fail the whole core config if emitted: allowInsecure, unknown
// fingerprint, legacy VLESS flow
const tls1 = JSON.parse(run(`JSON.stringify(streamSettings(parseLink('vless://u@h.com:443?type=tcp&security=tls&sni=s.com&allowInsecure=1&fp=notafp#n')).tlsSettings)`));
ok(tls1.allowInsecure === undefined);
ok(tls1.fingerprint === undefined);                                    // unknown fingerprint is dropped
const tls2 = JSON.parse(run(`JSON.stringify(streamSettings(parseLink('vless://u@h.com:443?type=tcp&security=tls&fp=FireFox#n')).tlsSettings)`));
ok(tls2.fingerprint === 'firefox');
const realFp = JSON.parse(run(`JSON.stringify(streamSettings(parseLink('vless://u@h.com:443?type=tcp&security=reality&pbk=K&fp=smtp#n')).realitySettings)`));
ok(realFp.fingerprint === 'chrome');                                   // reality falls back to chrome
const fl1 = JSON.parse(run(`JSON.stringify(parseLink('vless://u@h.com:443?type=tcp&security=tls&flow=xtls-rprx-direct#n'))`));
const ob1 = JSON.parse(run(`JSON.stringify(outboundFor(parseLink('vless://u@h.com:443?type=tcp&security=tls&flow=xtls-rprx-direct#n')))`));
ok(ob1.settings.vnext[0].users[0].flow === '');                        // legacy flow is dropped
const ob2 = JSON.parse(run(`JSON.stringify(outboundFor(parseLink('vless://u@h.com:443?type=tcp&security=tls&flow=xtls-rprx-vision-udp443#n')))`));
ok(ob2.settings.vnext[0].users[0].flow === 'xtls-rprx-vision-udp443'); // supported flow is kept
const obT = JSON.parse(run(`JSON.stringify(outboundFor(parseLink('trojan://p@h.com:443?flow=xtls-rprx-direct&security=tls#n')))`));
ok(!obT.settings.servers[0].flow);                                     // trojan never carries a flow
console.log('streamSettings: h2->tcp fallback, header values are arrays, REALITY guarded to tcp/grpc/xhttp');
console.log('tlsSettings: no allowInsecure, fingerprints whitelisted, VLESS flow whitelisted');

async function checkV12Features() {
  const configLink = 'vless://11111111-1111-1111-1111-111111111111@vpn.example:443?type=tcp&security=tls#backup-test';
  run(`LS_.setItem('polyv5_servers', JSON.stringify([{id:'backup-test', name:'آزمایش', link:${JSON.stringify(configLink)}}]));
    LS_.setItem('polyv5_warp', JSON.stringify({priv:'warp-private-key',token:'warp-token'}));
    LS_.setItem('polyv5_cfg', JSON.stringify({autoReconnect:true,bypass:'com.example.app'}));
    LS_.setItem('polyv5_reconnect_id', 'backup-test');`);
  const backup = await run(`encryptBackupPayload(makeBackupPayload(), 'correct horse battery staple')`);
  ok(backup.startsWith('RPVPN-BACKUP-1:'));
  ok(!backup.includes('warp-private-key') && !backup.includes(configLink));
  const payload = await run(`decryptBackupPayload(${JSON.stringify(backup)}, 'correct horse battery staple')`);
  ok(payload.values.polyv5_warp.includes('warp-private-key'));
  ok(payload.values.polyv5_servers.includes(configLink));
  ok(payload.values.polyv5_cfg.includes('com.example.app'));
  ok(payload.values.polyv5_reconnect_id === 'backup-test');

  const missingKeyPayload = { ...payload, values: { ...payload.values } };
  delete missingKeyPayload.values.polyv5_warp;
  const incompleteBackup = await run(`encryptBackupPayload(${JSON.stringify(missingKeyPayload)}, 'test password')`);
  let incompleteBackupRejected = false;
  try { await run(`decryptBackupPayload(${JSON.stringify(incompleteBackup)}, 'test password')`); }
  catch { incompleteBackupRejected = true; }
  ok(incompleteBackupRejected);

  let wrongPasswordRejected = false;
  try { await run(`decryptBackupPayload(${JSON.stringify(backup)}, 'incorrect password')`); }
  catch { wrongPasswordRejected = true; }
  ok(wrongPasswordRejected);

  const prefix = 'RPVPN-BACKUP-1:';
  const envelope = JSON.parse(Buffer.from(backup.slice(prefix.length), 'base64').toString('utf8'));
  const ciphertext = Buffer.from(envelope.data, 'base64');
  ciphertext[0] ^= 1;
  envelope.data = ciphertext.toString('base64');
  const tampered = prefix + Buffer.from(JSON.stringify(envelope)).toString('base64');
  let tamperedBackupRejected = false;
  try { await run(`decryptBackupPayload(${JSON.stringify(tampered)}, 'correct horse battery staple')`); }
  catch { tamperedBackupRejected = true; }
  ok(tamperedBackupRejected);

  run(`LS_.setItem('polyv5_servers', '[]'); restoreBackupPayload(${JSON.stringify(payload)})`);
  ok(run(`JSON.parse(LS_.getItem('polyv5_servers'))[0].id`) === 'backup-test');

  const privateLog = '{"privateKey":"warp-secret","token":"auth-secret","password":"pass-secret"}';
  const unsafeLog = `vless://uuid@203.0.113.8:443 ${privateLog} https://sub.example/secret 11111111-1111-1111-1111-111111111111`;
  const safeLog = run(`redactDiagnostics(${JSON.stringify(unsafeLog)})`);
  for (const secret of ['warp-secret', 'auth-secret', 'pass-secret', '203.0.113.8',
    'https://sub.example/secret', '11111111-1111-1111-1111-111111111111', 'uuid@']) {
    ok(!safeLog.includes(secret));
  }
  ok(safeLog.includes('[CONFIG REDACTED]') && safeLog.includes('[URL REDACTED]'));

  const decodedQr = run(`(function(){
    var text=${JSON.stringify(configLink)}, qr=qrcode(0,'L'), quiet=4, scale=4;
    qr.addData(text,'Byte'); qr.make();
    var count=qr.getModuleCount(), width=(count+quiet*2)*scale;
    var rgba=new Uint8ClampedArray(width*width*4);
    for(var y=0;y<width;y++) for(var x=0;x<width;x++){
      var r=Math.floor(y/scale)-quiet, c=Math.floor(x/scale)-quiet;
      var dark=r>=0&&c>=0&&r<count&&c<count&&qr.isDark(r,c), i=(y*width+x)*4, v=dark?0:255;
      rgba[i]=rgba[i+1]=rgba[i+2]=v; rgba[i+3]=255;
    }
    var result=jsQR(rgba,width,width,{inversionAttempts:'attemptBoth'});
    return result&&result.data;
  })()`);
  ok(decodedQr === configLink);
}

checkV12Features().then(() => {
  console.log(`ALL OK: ${checks} assertions`);
}).catch(error => {
  console.error(error.stack || error);
  process.exitCode = 1;
});
