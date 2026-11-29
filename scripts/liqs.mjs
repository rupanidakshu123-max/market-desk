// Pulls 24h liquidation history for the most-traded coins across the big derivatives exchanges from Coinalyze
// and writes a compact summary the site reads. Runs on a schedule in GitHub Actions; the API key stays a repo secret.
import { writeFileSync, mkdirSync } from 'node:fs';
const KEY = process.env.COINALYZE_KEY;
if (!KEY) { console.log('No COINALYZE_KEY secret set: skipping.'); process.exit(0); }
const API = 'https://api.coinalyze.net/v1';
const COINS = ['BTC','ETH','SOL','XRP','DOGE','BNB','HYPE','SUI','ZEC','LINK','ADA','AVAX','LTC','PEPE','TRUMP','WLFI','ENA','TON','TRX','WIF'];
const MAX_SYMBOLS = 160;
const sleep = ms => new Promise(r => setTimeout(r, ms));
let used = 0, windowStart = Date.now();
async function api(path, cost = 1){
  // Coinalyze allows 40 calls a minute and charges one call per symbol
  if (used + cost > 38) { const wait = 61000 - (Date.now() - windowStart); if (wait > 0) await sleep(wait); used = 0; windowStart = Date.now(); }
  used += cost;
  for (let i = 0; i < 6; i++) {
    const r = await fetch(API + path, {headers:{api_key:KEY}});
    if (r.status === 429) { const ra = +r.headers.get('retry-after') || 30; console.log('429, waiting', ra); await sleep(ra * 1000 + 500); used = cost; windowStart = Date.now(); continue; }
    if (!r.ok) throw new Error(`${r.status} ${path.slice(0, 80)} ${(await r.text()).slice(0, 200)}`);
    return r.json();
  }
  throw new Error('rate limited');
}
const exchanges = await api('/exchanges');
const exName = Object.fromEntries(exchanges.map(e => [e.code, e.name]));
const markets = await api('/future-markets');
console.log('markets', markets.length, 'sample', JSON.stringify(markets[0]));
const norm = a => String(a || '').toUpperCase().replace(/^(1000000|10000|1000|1M|K)(?=[A-Z]{2,})/, '');
const perps = markets.filter(m => m.is_perpetual && COINS.includes(norm(m.base_asset)) && !m.expire_at);
// spread the budget across coins, biggest coins first, and across as many exchanges as possible
const byCoin = Object.fromEntries(COINS.map(c => [c, perps.filter(m => norm(m.base_asset) === c)]));
const picked = []; let round = 0;
while (picked.length < MAX_SYMBOLS && COINS.some(c => byCoin[c].length > round)) { for (const c of COINS) { const m = byCoin[c][round]; if (m && picked.length < MAX_SYMBOLS) picked.push(m); } round++; }
console.log('symbols', picked.length, 'of', perps.length);
const now = Math.floor(Date.now() / 1000), from = now - 24 * 3600 - 1800;
const coins = {}, usedEx = {};
const WINS = {'1h':3600, '4h':4 * 3600, '12h':12 * 3600, '24h':24 * 3600};
for (let i = 0; i < picked.length; i += 20) {
  const batch = picked.slice(i, i + 20), q = batch.map(m => m.symbol).join(',');
  let res;
  try { res = await api(`/liquidation-history?symbols=${encodeURIComponent(q)}&interval=15min&from=${from}&to=${now}&convert_to_usd=true`, batch.length); }
  catch (e) { console.log('batch failed', e.message); continue; }
  if (i === 0) console.log('sample', JSON.stringify(res[0]).slice(0, 300));
  for (const row of res) {
    const m = batch.find(x => x.symbol === row.symbol); if (!m) continue;
    const coin = norm(m.base_asset), ex = m.exchange, c = coins[coin] = coins[coin] || {bins:{}, ex:{}};
    usedEx[ex] = exName[ex] || ex;
    const e = c.ex[ex] = c.ex[ex] || Object.fromEntries(Object.keys(WINS).map(k => [k, [0, 0]]));
    for (const h of row.history || []) {
      const L = +h.l || 0, S = +h.s || 0; if (!L && !S) continue;
      const b = c.bins[h.t] = c.bins[h.t] || [0, 0]; b[0] += L; b[1] += S;
      for (const [k, sec] of Object.entries(WINS)) if (h.t + 900 > now - sec) { e[k][0] += L; e[k][1] += S; }
    }
  }
}
const out = {updated:now * 1000, interval:'15min', source:'Coinalyze', exchanges:usedEx, coins:{}};
for (const [coin, c] of Object.entries(coins)) {
  out.coins[coin] = {bins:Object.entries(c.bins).map(([t, [L, S]]) => [+t * 1000, Math.round(L), Math.round(S)]).sort((a, b) => a[0] - b[0]),
    ex:Object.fromEntries(Object.entries(c.ex).map(([k, w]) => [k, Object.fromEntries(Object.entries(w).map(([wk, [L, S]]) => [wk, [Math.round(L), Math.round(S)]]))]))};
}
const tot = Object.values(out.coins).reduce((a, c) => a + c.bins.reduce((x, b) => x + (b[0] + b[1]) * (b[0] > now * 1000 - 864e5 - 9e5 ? 1 : 0), 0), 0);
console.log('coins', Object.keys(out.coins).length, 'exchanges', Object.values(usedEx).join(', '), '24h total ~', Math.round(tot));
if (!Object.keys(out.coins).length) { console.log('Nothing collected; not publishing.'); process.exit(1); }
mkdirSync('/tmp/liqdata', {recursive:true}); writeFileSync('/tmp/liqdata/liqs.json', JSON.stringify(out));
