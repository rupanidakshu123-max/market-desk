curl -s "https://api.bitget.com/api/v2/mix/market/contracts?productType=USDT-FUTURES" > c.json
python3 - <<'PY'
import json
d={x['symbol']:x for x in json.load(open('c.json'))['data']}
for s in ['SNDKUSDT','DRAMUSDT','SP500USDT','NDX100USDT','SOXLUSDT','NVDAUSDT','XAUUSDT','DXYUSDT','SPXUSDT','HYPEUSDT','SAMSUNGEMUSDT','AMDLUSDT','MUUUSDT']:
  x=d.get(s); print('C', s, json.dumps({k:x[k] for k in x if k not in ('supportMarginCoins',)})[:700] if x else 'MISSING')
PY
for g in 1m 15m 4H 1D; do echo "K $g"; curl -s "https://api.bitget.com/api/v2/mix/market/candles?symbol=SOXLUSDT&productType=usdt-futures&granularity=$g&limit=300" | python3 -c "import json,sys;d=json.load(sys.stdin);a=d.get('data') or [];print(d.get('code'),len(a),a[0][:6] if a else None,a[-1][:6] if a else None)"; done
echo "T"; curl -s "https://api.bitget.com/api/v2/mix/market/ticker?symbol=SOXLUSDT&productType=usdt-futures" | head -c 700; echo
cat > ws.mjs <<'JS'
const ws = new WebSocket('wss://ws.bitget.com/v2/ws/public'); const seen={};
ws.onopen=()=>ws.send(JSON.stringify({op:'subscribe',args:[{instType:'USDT-FUTURES',channel:'ticker',instId:'SOXLUSDT'},{instType:'USDT-FUTURES',channel:'candle15m',instId:'NVDAUSDT'},{instType:'USDT-FUTURES',channel:'trade',instId:'BTCUSDT'}]}));
ws.onmessage=e=>{const s=String(e.data);let k='x';try{const m=JSON.parse(s);k=(m.event||m.action)+':'+(m.arg&&m.arg.channel)}catch(_){};seen[k]=(seen[k]||0)+1;if(seen[k]<=1)console.log('W',k,s.slice(0,500));};
setTimeout(()=>{console.log('W COUNTS',JSON.stringify(seen));process.exit(0)},12000);
JS
node ws.mjs
