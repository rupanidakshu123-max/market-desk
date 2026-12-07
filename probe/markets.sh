python3 - <<'P'
import json,urllib.request,time
B='https://api.bitget.com'
def g(u): return json.load(urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'Mozilla/5.0'})))
print('NOW',time.strftime('%H:%M UTC',time.gmtime()))
for s in ['BTCUSDT','ETHUSDT','MSTRUSDT','NVDAUSDT','NDX100USDT']:
  t=g(f'{B}/api/v2/mix/market/ticker?symbol={s}&productType=usdt-futures')['data'][0]; print('TK',s,t['markPrice'],t['lastPr'],'hi24',t['high24h'],'open24',t['open24h'])
for x in g(B+'/api/v2/mix/market/candles?symbol=BTCUSDT&productType=usdt-futures&granularity=5m&limit=10')['data'][-8:]: print('5m',time.strftime('%H:%M',time.gmtime(int(x[0])/1000)),x[1:5],round(float(x[6])/1e6))
d=g(B+'/api/v2/mix/market/candles?symbol=BTCUSDT&productType=usdt-futures&granularity=1D&limit=3')['data']
for x in d: print('1D',time.strftime('%d %H:%M',time.gmtime(int(x[0])/1000)),x[1:5])
P
