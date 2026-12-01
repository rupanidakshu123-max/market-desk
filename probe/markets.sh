B=https://api.bitget.com
curl -s "$B/api/v2/mix/market/ticker?symbol=ANTUSDT&productType=usdt-futures" | python3 -c "import json,sys;d=json.load(sys.stdin)['data'][0];print('TK last',d['lastPr'],'hi',d['high24h'],'lo',d['low24h'],'mark',d['markPrice'],'oi',d['holdingAmount'],'fund',d['fundingRate'])"
for gr in 5m 15m; do curl -s "$B/api/v2/mix/market/candles?symbol=ANTUSDT&productType=usdt-futures&granularity=$gr&limit=60" | python3 -c "
import json,sys,datetime;d=json.load(sys.stdin)['data']
for x in d[-(12 if '$gr'=='5m' else 10):]: print('$gr',datetime.datetime.fromtimestamp(int(x[0])/1000, datetime.UTC).strftime('%H:%M'),x[1:5],round(float(x[6])))
c=[float(x[4]) for x in d]
g=[max(c[i]-c[i-1],0) for i in range(1,len(c))];ls=[max(c[i-1]-c[i],0) for i in range(1,len(c))]
ag=sum(g[:14])/14;al=sum(ls[:14])/14
for i in range(14,len(g)): ag=(ag*13+g[i])/14; al=(al*13+ls[i])/14
def ema(a,n):
  k=2/(n+1);e=a[0]
  for v in a: e=v*k+e*(1-k)
  return e
print('$gr','EMA20',round(ema(c,20),2),'RSI',round(100-100/(1+ag/al),1))"; done
