O="Origin: https://rupanidakshu123-max.github.io"
chk(){ echo "=== $1"; curl -s -m 15 -D /tmp/h -o /tmp/b -H "$O" -A "Mozilla/5.0" "$1"; grep -i -E "^HTTP|access-control-allow-origin" /tmp/h | tr -d '\r' | sed 's/^/H /'; head -c 300 /tmp/b | tr '\n' ' ' | sed 's/^/B /'; echo; }
chk "https://fapi.binance.com/fapi/v1/depth?symbol=BTCUSDT&limit=1000"
chk "https://api.bybit.com/v5/market/orderbook?category=linear&symbol=BTCUSDT&limit=500"
chk "https://www.okx.com/api/v5/market/books?instId=BTC-USDT-SWAP&sz=400"
chk "https://www.okx.com/api/v5/public/liquidation-orders?instType=SWAP&instFamily=BTC-USDT&state=filled&limit=100"
chk "https://www.okx.com/api/v5/public/liquidation-orders?instType=SWAP&state=filled&limit=100"
chk "https://api.hyperliquid.xyz/info"
curl -s -m 15 -D /tmp/h -o /tmp/b -H "$O" -H 'Content-Type: application/json' -d '{"type":"l2Book","coin":"BTC"}' https://api.hyperliquid.xyz/info; grep -i -E "^HTTP|access-control-allow-origin" /tmp/h | tr -d '\r'; head -c 200 /tmp/b; echo
chk "https://indexer.dydx.trade/v4/trades/perpetualMarket/BTC-USD?limit=100"
chk "https://futures.kraken.com/derivatives/api/v3/orderbook?symbol=PF_XBTUSD"
chk "https://www.deribit.com/api/v2/public/get_order_book?instrument_name=BTC-PERPETUAL&depth=1000"
chk "https://api.coinbase.com/api/v3/brokerage/market/product_book?product_id=BTC-USD&limit=500"
chk "https://api.coinalyze.net/v1/exchanges"
chk "https://api.gateio.ws/api/v4/futures/usdt/liq_orders?contract=BTC_USDT&limit=100"
chk "https://contract.mexc.com/api/v1/contract/depth/BTC_USDT"
node - <<'J'
const tests = {
  binance:['wss://fstream.binance.com/ws/!forceOrder@arr', null],
  bybit:['wss://stream.bybit.com/v5/public/linear', {op:'subscribe', args:['allLiquidation.BTCUSDT','allLiquidation.ETHUSDT','allLiquidation.SOLUSDT','allLiquidation.DOGEUSDT','allLiquidation.XRPUSDT']}],
  okx:['wss://ws.okx.com:8443/ws/v5/public', {op:'subscribe', args:[{channel:'liquidation-orders', instType:'SWAP'}]}],
  gate:['wss://fx-ws.gateio.ws/v4/ws/usdt', {time:Math.floor(Date.now()/1000), channel:'futures.public_liquidates', event:'subscribe', payload:['!all']}],
  hl:['wss://api.hyperliquid.xyz/ws', {method:'subscribe', subscription:{type:'trades', coin:'BTC'}}],
};
const res = {};
for (const [k, [u, sub]] of Object.entries(tests)) {
  res[k] = {open:false, n:0, sample:'', err:''};
  try { const w = new WebSocket(u); w.onopen = () => { res[k].open = true; if (sub) w.send(JSON.stringify(sub)); };
    w.onmessage = e => { res[k].n++; if (res[k].n <= 3) res[k].sample += String(e.data).slice(0, 220) + ' || '; };
    w.onerror = e => { res[k].err = String(e.message || e.type); }; w.onclose = e => { res[k].close = e.code; };
  } catch (e) { res[k].err = e.message; }
}
setTimeout(() => { for (const k in res) console.log('WS', k, JSON.stringify(res[k])); process.exit(0); }, 60000);
J
