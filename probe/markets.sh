B=https://api.bitget.com
curl -s "$B/api/v2/mix/market/ticker?symbol=ANTUSDT&productType=usdt-futures" | python3 -c "import json,sys;d=json.load(sys.stdin)['data'][0];print('TK last',d['lastPr'],'hi',d['high24h'],'lo',d['low24h'],'mark',d['markPrice'],'oi',d['holdingAmount'],'fund',d['fundingRate'])"
for gr in 15m 1H; do curl -s "$B/api/v2/mix/market/candles?symbol=ANTUSDT&productType=usdt-futures&granularity=$gr&limit=60" | python3 -c "
import json,sys,datetime;d=json.load(sys.stdin)['data']
for x in d[-(14 if '$gr'=='15m' else 8):]: print('$gr',datetime.datetime.fromtimestamp(int(x[0])/1000, datetime.UTC).strftime('%H:%M'),x[1:5],round(float(x[6])))
c=[float(x[4]) for x in d];h=[float(x[2]) for x in d];l=[float(x[3]) for x in d]
g=[max(c[i]-c[i-1],0) for i in range(1,len(c))];ls=[max(c[i-1]-c[i],0) for i in range(1,len(c))]
ag=sum(g[:14])/14;al=sum(ls[:14])/14
for i in range(14,len(g)): ag=(ag*13+g[i])/14; al=(al*13+ls[i])/14
def ema(a,n):
  k=2/(n+1);e=a[0]
  for v in a: e=v*k+e*(1-k)
  return e
tr=[max(h[i]-l[i],abs(h[i]-c[i-1]),abs(l[i]-c[i-1])) for i in range(1,len(c))]
print('$gr','EMA20',round(ema(c,20),2),'EMA50',round(ema(c,50),2),'RSI',round(100-100/(1+ag/al),1),'ATR',round(sum(tr[-14:])/14,2))"; done
curl -s "$B/api/v2/mix/market/history-fund-rate?symbol=ANTUSDT&productType=usdt-futures&pageSize=4" | python3 -c "import json,sys,datetime;print('FUND',[(datetime.datetime.fromtimestamp(int(x['fundingTime'])/1000, datetime.UTC).strftime('%H:%M'),x['fundingRate']) for x in json.load(sys.stdin)['data']])"
