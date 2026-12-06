python3 - <<'P'
import json,urllib.request,time
B='https://api.bitget.com'
def g(u): return json.load(urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'Mozilla/5.0'})))
for s in ['BTCUSDT','ETHUSDT','SOLUSDT','HYPEUSDT','MSTRUSDT']:
  t=g(f'{B}/api/v2/mix/market/ticker?symbol={s}&productType=usdt-futures')['data'][0]
  print('TK',s,t['markPrice'],'hi24',t['high24h'],'lo24',t['low24h'],'fund',t['fundingRate'])
for s in ['BTCUSDT','MSTRUSDT']:
  for x in g(f'{B}/api/v2/mix/market/candles?symbol={s}&productType=usdt-futures&granularity=1H&limit=8')['data'][-6:]: print('C',s,time.strftime('%H:%M',time.gmtime(int(x[0])/1000)),x[1:5])
print('MSTRFUND',[(time.strftime('%H:%M',time.gmtime(int(x['fundingTime'])/1000)),x['fundingRate']) for x in g(B+'/api/v2/mix/market/history-fund-rate?symbol=MSTRUSDT&productType=usdt-futures&pageSize=2')['data']])
print('ACC',[x['longAccountRatio'] for x in g(B+'/api/v2/mix/market/account-long-short?symbol=BTCUSDT&period=1h')['data'][-3:]])
d=g(B+'/api/v2/mix/market/merge-depth?symbol=BTCUSDT&productType=usdt-futures&precision=scale2&limit=max')['data']
ak={};bk={}
for p,q in d['asks']: p=float(p);k=int(p//250)*250; ak[k]=ak.get(k,0)+p*float(q)
for p,q in d['bids']: p=float(p);k=int(p//250)*250; bk[k]=bk.get(k,0)+p*float(q)
print('ASKS',[(k,round(v/1e6,1)) for k,v in sorted(ak.items())][:6]); print('BIDS',[(k,round(v/1e6,1)) for k,v in sorted(bk.items(),reverse=True)][:6])
P
