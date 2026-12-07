python3 - <<'P'
import json,urllib.request,time
B='https://api.bitget.com'
def g(u): return json.load(urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'Mozilla/5.0'})))
print('NOW',time.strftime('%a %H:%M UTC',time.gmtime()))
allt=g(B+'/api/v2/mix/market/tickers?productType=usdt-futures')['data']
for x in allt:
  if any(k in x['symbol'] for k in ('SOXL','SOXX','KORU','EWY','NVDA','MU','SMH','TSM','AVGO','AMD')): print('TK',x['symbol'],x['lastPr'],'24h',round(float(x['change24h'])*100,2),'open24',x['open24h'],'hi',x['high24h'],'lo',x['low24h'])
for s in ['SOXLUSDT','NVDAUSDT']:
  for x in g(f'{B}/api/v2/mix/market/candles?symbol={s}&productType=usdt-futures&granularity=1H&limit=30')['data'][-12:]: print('C',s,time.strftime('%d %H:%M',time.gmtime(int(x[0])/1000)),x[1:5])
P
