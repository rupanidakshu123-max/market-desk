O="Origin: https://rupanidakshu123-max.github.io"
chk(){ echo "=== $1"; curl -s -m 15 -D /tmp/h -o /tmp/b -H "$O" -A "Mozilla/5.0" "$1"; grep -i -E "^HTTP|access-control-allow-origin|content-length" /tmp/h | tr -d '\r' | sed 's/^/H /'; head -c 400 /tmp/b | tr '\n' ' ' | sed 's/^/B /'; echo; }
chk "https://api.gateio.ws/api/v4/futures/usdt/contracts/BTC_USDT"
chk "https://api.gateio.ws/api/v4/futures/usdt/order_book?contract=BTC_USDT&limit=300&interval=1"
chk "https://www.okx.com/api/v5/public/instruments?instType=SWAP&instId=BTC-USDT-SWAP"
chk "https://www.okx.com/api/v5/market/books-full?instId=BTC-USDT-SWAP&sz=1500"
curl -s "https://www.okx.com/api/v5/market/books-full?instId=BTC-USDT-SWAP&sz=1500" | python3 -c "import json,sys;d=json.load(sys.stdin)['data'][0];a=d['asks'];b=d['bids'];m=(float(a[0][0])+float(b[0][0]))/2;print('OKXSPAN',len(a),len(b),round((float(a[-1][0])-m)/m*100,3),round((m-float(b[-1][0]))/m*100,3))"
curl -s "https://www.deribit.com/api/v2/public/get_order_book?instrument_name=BTC-PERPETUAL&depth=1000" | python3 -c "import json,sys;d=json.load(sys.stdin)['result'];a=d['asks'];b=d['bids'];m=(a[0][0]+b[0][0])/2;print('DERSPAN',len(a),len(b),round((a[-1][0]-m)/m*100,3),round((m-b[-1][0])/m*100,3), a[0])"
for n in 3 4 5; do curl -s -H 'Content-Type: application/json' -d "{\"type\":\"l2Book\",\"coin\":\"BTC\",\"nSigFigs\":$n}" https://api.hyperliquid.xyz/info | python3 -c "import json,sys;d=json.load(sys.stdin)['levels'];b,a=d;m=(float(a[0]['px'])+float(b[0]['px']))/2;print('HL$n',len(a),len(b),round((float(a[-1]['px'])-m)/m*100,3),round((m-float(b[-1]['px']))/m*100,3))"; done
python3 - <<'P'
import json,urllib.request,time
def g(u): return json.load(urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'Mozilla/5.0'})))
d=g('https://www.okx.com/api/v5/public/liquidation-orders?instType=SWAP&instFamily=BTC-USDT&state=filled&limit=100')['data']
det=[x for r in d for x in r['details']]; ts=[int(x['ts']) for x in det]
print('OKXLIQ rows',len(d),'details',len(det),'span_h',round((max(ts)-min(ts))/3.6e6,2),'age_h',round((time.time()*1000-max(ts))/3.6e6,2), det[0])
print('OKXLIQ keys', list(d[0].keys()))
r=g('https://api.gateio.ws/api/v4/futures/usdt/liq_orders?contract=BTC_USDT&limit=1000'); t=[x['time'] for x in r]
print('GATELIQ',len(r),'span_h',round((max(t)-min(t))/3600,2))
r=g('https://api.gateio.ws/api/v4/futures/usdt/liq_orders?limit=1000'); t=[x['time'] for x in r]
print('GATELIQALL',len(r),'span_h',round((max(t)-min(t))/3600,2), len(set(x['contract'] for x in r)))
P
node - <<'J'
const w = new WebSocket('wss://fx-ws.gateio.ws/v4/ws/usdt'); let n=0;
w.onopen = () => w.send(JSON.stringify({time:Math.floor(Date.now()/1000), channel:'futures.public_liquidates', event:'subscribe', payload:['!all']}));
w.onmessage = e => { if (++n <= 4) console.log('GATEWS', String(e.data).slice(0, 400)); };
const o = new WebSocket('wss://ws.okx.com:443/ws/v5/public'); let k=0;
o.onopen = () => o.send(JSON.stringify({op:'subscribe', args:[{channel:'liquidation-orders', instType:'SWAP'}]}));
o.onmessage = e => { if (++k <= 3) console.log('OKXWS', String(e.data).slice(0, 400)); };
const b = new WebSocket('wss://stream.bybit.com/v5/public/linear'); let j=0;
b.onopen = () => b.send(JSON.stringify({op:'subscribe', args:['orderbook.500.BTCUSDT']}));
b.onmessage = e => { if (++j <= 2) console.log('BYBITOB', String(e.data).length, String(e.data).slice(0, 250)); };
setTimeout(() => process.exit(0), 90000);
J
