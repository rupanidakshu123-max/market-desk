python3 - <<'P'
import json,urllib.request,time
B='https://api.bitget.com'
def g(u): return json.load(urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'Mozilla/5.0'})))
print('NOW',time.strftime('%H:%M UTC',time.gmtime()))
t=g(B+'/api/v2/mix/market/ticker?symbol=BTCUSDT&productType=usdt-futures')['data'][0]; print('TK',t['markPrice'],'hi24',t['high24h'],'fund',t['fundingRate'],'oi',t['holdingAmount'])
for x in g(B+'/api/v2/mix/market/candles?symbol=BTCUSDT&productType=usdt-futures&granularity=15m&limit=6')['data'][-4:]: print('15m',time.strftime('%H:%M',time.gmtime(int(x[0])/1000)),x[1:5])
print('ACC',[x['longAccountRatio'] for x in g(B+'/api/v2/mix/market/account-long-short?symbol=BTCUSDT&period=5m')['data'][-3:]])
d=g(B+'/api/v2/mix/market/merge-depth?symbol=BTCUSDT&productType=usdt-futures&precision=scale2&limit=max')['data']
ak={};bk={}
for p,q in d['asks']: p=float(p);k=int(p//250)*250; ak[k]=ak.get(k,0)+p*float(q)
for p,q in d['bids']: p=float(p);k=int(p//250)*250; bk[k]=bk.get(k,0)+p*float(q)
print('ASKS',[(k,round(v/1e6,1)) for k,v in sorted(ak.items())][:7]); print('BIDS',[(k,round(v/1e6,1)) for k,v in sorted(bk.items(),reverse=True)][:6])
P
