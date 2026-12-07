python3 - <<'P'
import json,urllib.request,time
B='https://api.bitget.com'
def g(u): return json.load(urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'Mozilla/5.0'})))
print('NOW',time.strftime('%H:%M UTC',time.gmtime()))
for s in ['BTCUSDT','ETHUSDT','MSTRUSDT','NVDAUSDT','SOXLUSDT']:
  t=g(f'{B}/api/v2/mix/market/ticker?symbol={s}&productType=usdt-futures')['data'][0]; print('TK',s,t['markPrice'],'hi24',t['high24h'],'fund',t['fundingRate'])
for gr,n in (('15m',6),('1H',4),('4H',2)):
  for x in g(f'{B}/api/v2/mix/market/candles?symbol=BTCUSDT&productType=usdt-futures&granularity={gr}&limit={n+2}')['data'][-n:]: print('C',gr,time.strftime('%H:%M',time.gmtime(int(x[0])/1000)),x[1:5])
print('ACC',[x['longAccountRatio'] for x in g(B+'/api/v2/mix/market/account-long-short?symbol=BTCUSDT&period=5m')['data'][-3:]])
d=g(B+'/api/v2/mix/market/merge-depth?symbol=BTCUSDT&productType=usdt-futures&precision=scale2&limit=max')['data']
ak={}
for p,q in d['asks']: p=float(p);k=int(p//250)*250; ak[k]=ak.get(k,0)+p*float(q)
print('ASKS',[(k,round(v/1e6,1)) for k,v in sorted(ak.items())][:6])
P
