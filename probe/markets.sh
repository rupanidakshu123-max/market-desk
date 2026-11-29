node - <<'J'
const seen = [];
const w = new WebSocket('wss://ws.bitget.com/v3/ws/public');
w.onopen = () => w.send(JSON.stringify({op:'subscribe', args:[{instType:'usdt-futures', topic:'liquidation'}]}));
w.onmessage = e => { if (e.data === 'pong') return; const m = JSON.parse(e.data); if (!Array.isArray(m.data)) { console.log('BGMSG', String(e.data).slice(0, 300)); return; } for (const d of m.data) { seen.push(d); if (seen.length <= 25 || /BTC|ETH/.test(d.symbol)) console.log('BGWS', JSON.stringify(d)); } };
setInterval(() => w.send('ping'), 20000);
setTimeout(async () => {
  for (const s of ['BTCUSDT', 'ETHUSDT']) { const r = await (await fetch(`https://api.bitget.com/api/v3/market/liquidations?category=USDT-FUTURES&symbol=${s}&limit=20`)).json(); for (const x of r.data.list.slice(0, 8)) console.log('BGREST', JSON.stringify(x)); }
  process.exit(0);
}, 150000);
J
