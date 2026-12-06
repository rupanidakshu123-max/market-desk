python3 - <<'P'
import json,urllib.request,time
B='https://api.bitget.com'
def g(u): return json.load(urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'Mozilla/5.0'})))
out={}
for s in ['BTCUSDT','ETHUSDT','SOLUSDT','HYPEUSDT','MSTRUSDT']:
  try:
    t=g(f'{B}/api/v2/mix/market/ticker?symbol={s}&productType=usdt-futures')['data'][0]
    d=g(f'{B}/api/v2/mix/market/candles?symbol={s}&productType=usdt-futures&granularity=1D&limit=90')['data']
    h=g(f'{B}/api/v2/mix/market/candles?symbol={s}&productType=usdt-futures&granularity=4H&limit=200')['data']
    try: tiers=g(f'{B}/api/v2/mix/market/query-position-lever?symbol={s}&productType=usdt-futures')['data']
    except Exception as e: tiers=str(e)
    out[s]=dict(last=t['lastPr'],mark=t['markPrice'],chg=t['change24h'],lo=t['low24h'],hi=t['high24h'],fund=t['fundingRate'],d=[[x[0],x[4],x[2],x[3]] for x in d],h=[[x[0],x[4]] for x in h],tiers=tiers)
  except Exception as e: out[s]=str(e)
  time.sleep(0.3)
print('JSON'+json.dumps(out))
P
