python3 - <<'P'
import json,urllib.request,time
B='https://api.bitget.com'
def g(u): return json.load(urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'Mozilla/5.0'})))
time.sleep(max(0,(4*3600+20)-(time.time()%86400)) if (time.time()%86400)<4*3600+20 and (time.time()%86400)>3*3600+50 else 0)
print('NOW',time.strftime('%H:%M:%S UTC',time.gmtime()))
for s in ['BTCUSDT','ETHUSDT','MSTRUSDT','SOXLUSDT','NVDAUSDT','NDX100USDT']:
  t=g(f'{B}/api/v2/mix/market/ticker?symbol={s}&productType=usdt-futures')['data'][0]; print('TK',s,t['markPrice'],'hi24',t['high24h'],'fund',t['fundingRate'])
for gr,n in (('15m',6),('4H',3)):
  for x in g(f'{B}/api/v2/mix/market/candles?symbol=BTCUSDT&productType=usdt-futures&granularity={gr}&limit={n+2}')['data'][-n:]: print('C',gr,time.strftime('%d %H:%M',time.gmtime(int(x[0])/1000)),x[1:5])
print('ACC',[x['longAccountRatio'] for x in g(B+'/api/v2/mix/market/account-long-short?symbol=BTCUSDT&period=5m')['data'][-3:]])
print('OI',g(B+'/api/v2/mix/market/open-interest?symbol=BTCUSDT&productType=usdt-futures')['data']['openInterestList'][0]['size'])
P
