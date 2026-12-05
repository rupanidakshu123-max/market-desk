python3 - <<'P'
import json,urllib.request,time
B='https://api.bitget.com'
def g(u): return json.load(urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'Mozilla/5.0'})))
t=g(B+'/api/v2/mix/market/ticker?symbol=BTCUSDT&productType=usdt-futures')['data'][0]; print('TK',t['lastPr'],'lo24',t['low24h'],'fund',t['fundingRate'],'oi',t['holdingAmount'])
for x in g(B+'/api/v2/mix/market/candles?symbol=BTCUSDT&productType=usdt-futures&granularity=5m&limit=8')['data'][-6:]: print('5m',time.strftime('%H:%M',time.gmtime(int(x[0])/1000)),x[1:5])
print('ACC',[x['longAccountRatio'] for x in g(B+'/api/v2/mix/market/account-long-short?symbol=BTCUSDT&period=5m')['data'][-4:]])
print('TAKER',[(round(float(x['buyVolume'])),round(float(x['sellVolume']))) for x in g(B+'/api/v2/mix/market/taker-buy-sell?symbol=BTCUSDT&period=5m')['data'][-6:]])
P
