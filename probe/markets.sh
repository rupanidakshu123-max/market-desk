python3 - <<'P'
import json,urllib.request,time
B='https://api.bitget.com'
def g(u): return json.load(urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'Mozilla/5.0'})))
for s in ['BTCUSDT','ETHUSDT','SOLUSDT','HYPEUSDT','MSTRUSDT']:
  t=g(f'{B}/api/v2/mix/market/ticker?symbol={s}&productType=usdt-futures')['data'][0]
  print('TK',s,t['markPrice'],'hi24',t['high24h'],'lo24',t['low24h'])
for x in g(f'{B}/api/v2/mix/market/candles?symbol=BTCUSDT&productType=usdt-futures&granularity=15m&limit=10')['data'][-8:]: print('C',time.strftime('%H:%M',time.gmtime(int(x[0])/1000)),x[1:5])
print('ACC',[x['longAccountRatio'] for x in g(B+'/api/v2/mix/market/account-long-short?symbol=BTCUSDT&period=1h')['data'][-3:]])
P
