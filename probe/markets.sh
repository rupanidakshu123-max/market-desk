python3 - <<'P'
import json,urllib.request,time
B='https://api.bitget.com'
def g(u): return json.load(urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'Mozilla/5.0'})))
print('NOW',time.strftime('%H:%M UTC',time.gmtime()))
for s in ['BTCUSDT','ETHUSDT','MSTRUSDT','NVDAUSDT','SOXLUSDT']:
  t=g(f'{B}/api/v2/mix/market/ticker?symbol={s}&productType=usdt-futures')['data'][0]; print('TK',s,t['markPrice'],'hi24',t['high24h'],'lo24',t['low24h'],'fund',t['fundingRate'],'oi',t['holdingAmount'])
for gr,n in (('15m',10),('1H',4),('4H',2)):
  for x in g(f'{B}/api/v2/mix/market/candles?symbol=BTCUSDT&productType=usdt-futures&granularity={gr}&limit={n+2}')['data'][-n:]: print('C',gr,time.strftime('%H:%M',time.gmtime(int(x[0])/1000)),x[1:5],round(float(x[6])/1e6))
print('ACC',[x['longAccountRatio'] for x in g(B+'/api/v2/mix/market/account-long-short?symbol=BTCUSDT&period=5m')['data'][-3:]])
l=g(B+'/api/v3/market/liquidations?category=USDT-FUTURES&symbol=BTCUSDT&limit=100')['data']['list']; now=time.time()*1000
r=[x for x in l if int(x['ts'])>now-2*3600000]; print('LIQ2h long$',round(sum(float(x['price'])*float(x['amount']) for x in r if x['side']=='sell')),'short$',round(sum(float(x['price'])*float(x['amount']) for x in r if x['side']=='buy')))
P
