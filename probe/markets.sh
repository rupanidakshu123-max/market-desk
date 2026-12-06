python3 - <<'P'
import json,urllib.request,time
B='https://api.bitget.com'
def g(u): return json.load(urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'Mozilla/5.0'})))
for s in ['BTCUSDT','ETHUSDT','SOLUSDT','HYPEUSDT','MSTRUSDT']:
  t=g(f'{B}/api/v2/mix/market/ticker?symbol={s}&productType=usdt-futures')['data'][0]
  print('TK',s,t['markPrice'],'hi24',t['high24h'],'lo24',t['low24h'],'fund',t['fundingRate'])
for s,gr,n in [('BTCUSDT','1H',12),('MSTRUSDT','1H',12),('MSTRUSDT','1D',12)]:
  for x in g(f'{B}/api/v2/mix/market/candles?symbol={s}&productType=usdt-futures&granularity={gr}&limit={n+2}')['data'][-n:]: print('C',s,gr,time.strftime('%m-%d %H:%M',time.gmtime(int(x[0])/1000)),x[1:5])
d=g(B+'/api/v2/mix/market/merge-depth?symbol=BTCUSDT&productType=usdt-futures&precision=scale2&limit=max')['data']
ak={}
for p,q in d['asks']: p=float(p);k=int(p//250)*250; ak[k]=ak.get(k,0)+p*float(q)
print('BTCASKS',[(k,round(v/1e6,1)) for k,v in sorted(ak.items())][:12])
print('ACC',[x['longAccountRatio'] for x in g(B+'/api/v2/mix/market/account-long-short?symbol=BTCUSDT&period=1h')['data'][-4:]])
P
