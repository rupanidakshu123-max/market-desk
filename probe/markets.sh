python3 - <<'P'
import json,urllib.request,time
B='https://api.bitget.com'
def g(u): return json.load(urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'Mozilla/5.0'})))
for s in ['BTCUSDT','MSTRUSDT','ETHUSDT']:
  t=g(f'{B}/api/v2/mix/market/ticker?symbol={s}&productType=usdt-futures')['data'][0]; print('TK',s,t['markPrice'],t['high24h'],t['low24h'],t['fundingRate'],t['holdingAmount'])
for gr,n in (('15m',12),('1H',10),('4H',8)):
  d=g(f'{B}/api/v2/mix/market/candles?symbol=BTCUSDT&productType=usdt-futures&granularity={gr}&limit=120')['data']
  for x in d[-n:]: print(gr,time.strftime('%m-%d %H:%M',time.gmtime(int(x[0])/1000)),x[1:5],round(float(x[6])/1e6))
  c=[float(x[4]) for x in d]
  gg=[max(c[i]-c[i-1],0) for i in range(1,len(c))];ll=[max(c[i-1]-c[i],0) for i in range(1,len(c))]
  ag=sum(gg[:14])/14;al=sum(ll[:14])/14
  for i in range(14,len(gg)): ag=(ag*13+gg[i])/14; al=(al*13+ll[i])/14
  def ema(n):
    k=2/(n+1);e=c[0]
    for v in c: e=v*k+e*(1-k)
    return round(e)
  print(gr,'EMA20',ema(20),'EMA50',ema(50),'RSI',round(100-100/(1+ag/al),1))
print('ACC',[(time.strftime('%H:%M',time.gmtime(int(x['ts'])/1000)),x['longAccountRatio']) for x in g(B+'/api/v2/mix/market/account-long-short?symbol=BTCUSDT&period=4h')['data'][-6:]])
print('TAKER1h',[(round(float(x['buyVolume'])),round(float(x['sellVolume']))) for x in g(B+'/api/v2/mix/market/taker-buy-sell?symbol=BTCUSDT&period=1h')['data'][-8:]])
P
