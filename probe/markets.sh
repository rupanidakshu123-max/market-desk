python3 - <<'P'
import json,urllib.request,time
B='https://api.bitget.com'
def g(u): return json.load(urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'Mozilla/5.0'})))
print('NOW',time.strftime('%H:%M UTC',time.gmtime()))
for s in ['BTCUSDT','ETHUSDT','MSTRUSDT','SOLUSDT','HYPEUSDT']:
  t=g(f'{B}/api/v2/mix/market/ticker?symbol={s}&productType=usdt-futures')['data'][0]; print('TK',s,t['markPrice'])
for x in g(B+'/api/v2/mix/market/candles?symbol=BTCUSDT&productType=usdt-futures&granularity=15m&limit=8')['data'][-6:]: print('15m',time.strftime('%H:%M',time.gmtime(int(x[0])/1000)),x[1:5],round(float(x[6])/1e6))
print('ACC',[x['longAccountRatio'] for x in g(B+'/api/v2/mix/market/account-long-short?symbol=BTCUSDT&period=5m')['data'][-3:]])
P
