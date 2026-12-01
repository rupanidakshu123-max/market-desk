B=https://api.bitget.com
curl -s "$B/api/v2/mix/market/tickers?productType=usdt-futures" | python3 -c "
import json,sys;d=json.load(sys.stdin)['data']
for x in d:
  if any(k in x['symbol'] for k in ('ANTH','ANT','CLAUDE')): print('TK',x['symbol'],x['lastPr'],'24h',round(float(x['change24h'])*100,2),'hi',x['high24h'],'lo',x['low24h'],'oi',x['holdingAmount'],'fund',x['fundingRate'],'vol',x['usdtVolume'])"
for s in ANTHUSDT ANTUSDT; do for gr in 1H 1D; do curl -s "$B/api/v2/mix/market/candles?symbol=$s&productType=usdt-futures&granularity=$gr&limit=60" | python3 -c "
import json,sys,datetime;j=json.load(sys.stdin);d=j.get('data') or []
for x in d[-(20 if '$gr'=='1H' else 25):]: print('$s $gr',datetime.datetime.fromtimestamp(int(x[0])/1000, datetime.UTC).strftime('%m-%d %H:%M'),x[1:5],round(float(x[6])))
if d:
  c=[float(x[4]) for x in d];h=[float(x[2]) for x in d];l=[float(x[3]) for x in d]
  g=[max(c[i]-c[i-1],0) for i in range(1,len(c))];ls=[max(c[i-1]-c[i],0) for i in range(1,len(c))]
  ag=sum(g[:14])/14;al=sum(ls[:14])/14
  for i in range(14,len(g)): ag=(ag*13+g[i])/14; al=(al*13+ls[i])/14
  def ema(a,n):
    k=2/(n+1);e=a[0]
    for v in a: e=v*k+e*(1-k)
    return e
  tr=[max(h[i]-l[i],abs(h[i]-c[i-1]),abs(l[i]-c[i-1])) for i in range(1,len(c))]
  print('$s $gr','EMA20',round(ema(c,20),2),'EMA50',round(ema(c,50),2),'RSI',round(100-100/(1+ag/al),1) if al else 100,'ATR',round(sum(tr[-14:])/14,2),'n',len(d))"; done; done
