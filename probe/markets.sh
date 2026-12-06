python3 - <<'P'
import json,urllib.request,time
B='https://api.bitget.com'
def g(u): return json.load(urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'Mozilla/5.0'})))
print('NOW',time.strftime('%a %H:%M UTC',time.gmtime()))
for s in ['BTCUSDT','ETHUSDT','SOLUSDT','HYPEUSDT','MSTRUSDT','SP500USDT','NDX100USDT','NVDAUSDT','SOXXUSDT','XAUUSDT']:
  try:
    t=g(f'{B}/api/v2/mix/market/ticker?symbol={s}&productType=usdt-futures')['data'][0]
    d=g(f'{B}/api/v2/mix/market/candles?symbol={s}&productType=usdt-futures&granularity=1H&limit=60')['data']
    fri=[x for x in d if time.gmtime(int(x[0])/1000).tm_wday==4 and time.gmtime(int(x[0])/1000).tm_hour==20]
    print('TK',s,t['markPrice'],'24h',round(float(t['change24h'])*100,2),'fri20utc_close',fri[-1][4] if fri else None,'hi24',t['high24h'],'lo24',t['low24h'])
  except Exception as e: print('ERR',s,e)
for x in g(B+'/api/v2/mix/market/candles?symbol=BTCUSDT&productType=usdt-futures&granularity=1H&limit=6')['data'][-5:]: print('BTC1H',time.strftime('%H:%M',time.gmtime(int(x[0])/1000)),x[1:5])
for x in g(B+'/api/v2/mix/market/candles?symbol=SP500USDT&productType=usdt-futures&granularity=1H&limit=6')['data'][-5:]: print('SPX1H',time.strftime('%H:%M',time.gmtime(int(x[0])/1000)),x[1:5])
P
