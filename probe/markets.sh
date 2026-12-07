python3 - <<'P'
import json,urllib.request,time
B='https://api.bitget.com'
def g(u): return json.load(urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'Mozilla/5.0'})))
print('NOW',time.strftime('%H:%M UTC',time.gmtime()))
for s in ['BTCUSDT','ETHUSDT','MSTRUSDT','SOXLUSDT','NVDAUSDT','NDX100USDT','SP500USDT','SOXXUSDT','MUUSDT']:
  t=g(f'{B}/api/v2/mix/market/ticker?symbol={s}&productType=usdt-futures')['data'][0]; print('TK',s,t['markPrice'],'hi24',t['high24h'],'lo24',t['low24h'],'fund',t['fundingRate'])
for s,gr,n in (('BTCUSDT','15m',6),('BTCUSDT','4H',3),('SOXLUSDT','1H',6),('NVDAUSDT','1H',5)):
  for x in g(f'{B}/api/v2/mix/market/candles?symbol={s}&productType=usdt-futures&granularity={gr}&limit={n+2}')['data'][-n:]: print('C',s,gr,time.strftime('%d %H:%M',time.gmtime(int(x[0])/1000)),x[1:5])
print('ACC',[x['longAccountRatio'] for x in g(B+'/api/v2/mix/market/account-long-short?symbol=BTCUSDT&period=5m')['data'][-3:]])
P
