# 1796882580
python3 - <<'P'
import json,urllib.request,time
B='https://api.bitget.com'
def g(u): return json.load(urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'Mozilla/5.0'})))
print('NOW',time.strftime('%H:%M UTC',time.gmtime()))
for s in ['XAUUSDT','PAXGUSDT','SOXLUSDT','NVDAUSDT','AVGOUSDT','MUUSDT','BTCUSDT','NDX100USDT','SP500USDT']:
  try:
    t=g(f'{B}/api/v2/mix/market/ticker?symbol={s}&productType=usdt-futures')['data'][0]; print('TK',s,t['markPrice'],'hi24',t['high24h'],'lo24',t['low24h'],'fund',t['fundingRate'])
  except Exception as e: print('ERR',s)
for s in ['XAUUSDT','SOXLUSDT']:
  try:
    d=g(f'{B}/api/v2/mix/market/candles?symbol={s}&productType=usdt-futures&granularity=15m&limit=14')['data']
    for x in d[-13:]: print('C',s,time.strftime('%H:%M',time.gmtime(int(x[0])/1000)),x[1:5])
  except Exception as e: print('ERRC',s)
P
