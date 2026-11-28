// Connects to Bitget public websocket the same way the page does and prints what comes back.
const url = 'wss://ws.bitget.com/v2/ws/public';
const ws = new WebSocket(url);
const seen = {};
const t0 = Date.now();
ws.onopen = () => {
  console.log('OPEN', url);
  ws.send(JSON.stringify({op:'subscribe', args:[
    {instType:'SPOT', channel:'ticker', instId:'BTCUSDT'},
    {instType:'SPOT', channel:'trade', instId:'BTCUSDT'},
    {instType:'SPOT', channel:'candle1m', instId:'BTCUSDT'},
    {instType:'SPOT', channel:'candle15m', instId:'BTCUSDT'},
    {instType:'SPOT', channel:'candle4H', instId:'BTCUSDT'},
    {instType:'SPOT', channel:'candle1D', instId:'BTCUSDT'}
  ]}));
};
ws.onmessage = ev => {
  const s = String(ev.data);
  let key = 'other';
  try { const m = JSON.parse(s); key = (m.event || m.action || '?') + ':' + (m.arg ? m.arg.channel : '-'); } catch (e) { key = 'text:' + s.slice(0, 20); }
  seen[key] = (seen[key] || 0) + 1;
  if (seen[key] <= 2) console.log(`[${((Date.now()-t0)/1000).toFixed(1)}s]`, key, s.slice(0, 600));
};
ws.onerror = e => console.log('ERROR', e.message || e.type);
ws.onclose = e => console.log('CLOSE', e.code, e.reason);
setTimeout(() => { console.log('COUNTS', JSON.stringify(seen)); ws.close(); process.exit(0); }, 20000);
