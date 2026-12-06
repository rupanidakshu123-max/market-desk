python3 - <<'P'
import json,urllib.request,time
B='https://api.bitget.com'
def g(u): return json.load(urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'Mozilla/5.0'})))
t=g(B+'/api/v2/mix/market/ticker?symbol=BTCUSDT&productType=usdt-futures')['data'][0]; print('BTC',t['markPrice'])
for x in g(B+'/api/v2/mix/market/candles?symbol=BTCUSDT&productType=usdt-futures&granularity=15m&limit=10')['data'][-8:]: print('15m',time.strftime('%H:%M',time.gmtime(int(x[0])/1000)),x[1:5])
d=g(B+'/api/v2/mix/market/merge-depth?symbol=BTCUSDT&productType=usdt-futures&precision=scale2&limit=max')['data']
bk={};ak={}
for p,q in d['bids']: p=float(p);k=int(p//100)*100; bk[k]=bk.get(k,0)+p*float(q)
for p,q in d['asks']: p=float(p);k=int(p//100)*100; ak[k]=ak.get(k,0)+p*float(q)
print('BIDS',[(k,round(v/1e6,1)) for k,v in sorted(bk.items(),reverse=True)][:10]); print('ASKS',[(k,round(v/1e6,1)) for k,v in sorted(ak.items())][:10])
P
