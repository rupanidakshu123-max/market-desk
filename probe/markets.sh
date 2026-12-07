python3 - <<'P'
import json,urllib.request,time
B='https://api.bitget.com'
def g(u): return json.load(urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'Mozilla/5.0'})))
print('NOW',time.strftime('%H:%M UTC',time.gmtime()))
for s in ['BTCUSDT','ETHUSDT','MSTRUSDT','SOLUSDT','NVDAUSDT','SOXLUSDT','SP500USDT','NDX100USDT','ANTUSDT']:
  try:
    t=g(f'{B}/api/v2/mix/market/ticker?symbol={s}&productType=usdt-futures')['data'][0]; print('TK',s,t['markPrice'],'hi24',t['high24h'],'lo24',t['low24h'],'fund',t['fundingRate'])
  except Exception as e: print('ERR',s)
for s in ['BTCUSDT','ETHUSDT']:
  d=g(f'{B}/api/v2/mix/market/candles?symbol={s}&productType=usdt-futures&granularity=1H&limit=12')['data']
  for x in d[-11:]: print('C',s,time.strftime('%H:%M',time.gmtime(int(x[0])/1000)),x[1:5],round(float(x[6])/1e6))
for x in g(B+'/api/v2/mix/market/candles?symbol=BTCUSDT&productType=usdt-futures&granularity=4H&limit=4')['data'][-3:]: print('4H',time.strftime('%H:%M',time.gmtime(int(x[0])/1000)),x[1:5])
print('ACC',[x['longAccountRatio'] for x in g(B+'/api/v2/mix/market/account-long-short?symbol=BTCUSDT&period=1h')['data'][-4:]])
P
