python3 - <<'P'
import json,urllib.request,time
B='https://api.bitget.com'
def g(u): return json.load(urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'Mozilla/5.0'})))
print('NOW',time.strftime('%H:%M UTC',time.gmtime()))
for s in ['BTCUSDT','ETHUSDT','MSTRUSDT','NVDAUSDT','SOXLUSDT','NDX100USDT']:
  t=g(f'{B}/api/v2/mix/market/ticker?symbol={s}&productType=usdt-futures')['data'][0]; print('TK',s,t['markPrice'],'hi24',t['high24h'],'fund',t['fundingRate'],'oi',t['holdingAmount'])
for gr,n in (('15m',6),('4H',2)):
  for x in g(f'{B}/api/v2/mix/market/candles?symbol=BTCUSDT&productType=usdt-futures&granularity={gr}&limit={n+2}')['data'][-n:]: print('C',gr,time.strftime('%H:%M',time.gmtime(int(x[0])/1000)),x[1:5],round(float(x[6])/1e6))
print('ACC',[x['longAccountRatio'] for x in g(B+'/api/v2/mix/market/account-long-short?symbol=BTCUSDT&period=5m')['data'][-3:]])
print('TAKER5m',[(round(float(x['buyVolume'])),round(float(x['sellVolume']))) for x in g(B+'/api/v2/mix/market/taker-buy-sell?symbol=BTCUSDT&period=5m')['data'][-6:]])
d=g(B+'/api/v2/mix/market/merge-depth?symbol=BTCUSDT&productType=usdt-futures&precision=scale2&limit=max')['data']
ak={};bk={}
for p,q in d['asks']: p=float(p);k=int(p//250)*250; ak[k]=ak.get(k,0)+p*float(q)
for p,q in d['bids']: p=float(p);k=int(p//250)*250; bk[k]=bk.get(k,0)+p*float(q)
print('ASKS',[(k,round(v/1e6,1)) for k,v in sorted(ak.items())][:6]); print('BIDS',[(k,round(v/1e6,1)) for k,v in sorted(bk.items(),reverse=True)][:6])
l=g(B+'/api/v3/market/liquidations?category=USDT-FUTURES&symbol=BTCUSDT&limit=100')['data']['list']; now=time.time()*1000
r=[x for x in l if int(x['ts'])>now-3600000]; print('LIQ1h long$',round(sum(float(x['price'])*float(x['amount']) for x in r if x['side']=='sell')),'short$',round(sum(float(x['price'])*float(x['amount']) for x in r if x['side']=='buy')))
P
