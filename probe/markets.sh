B=https://api.bitget.com
curl -s "$B/api/v2/mix/market/ticker?symbol=EVAAUSDT&productType=usdt-futures" | python3 -c "import json,sys;d=json.load(sys.stdin)['data'][0];print('TK last',d['lastPr'],'hi',d['high24h'],'lo',d['low24h'],'oi',d['holdingAmount'],'fund',d['fundingRate'],'mark',d['markPrice'],'idx',d['indexPrice'])"
for gr in 15m 1H; do curl -s "$B/api/v2/mix/market/candles?symbol=EVAAUSDT&productType=usdt-futures&granularity=$gr&limit=100" | python3 -c "
import json,sys,datetime;d=json.load(sys.stdin)['data']
for x in d[-(12 if '$gr'=='15m' else 6):]: print('$gr',datetime.datetime.fromtimestamp(int(x[0])/1000, datetime.UTC).strftime('%H:%M'),x[1:5],round(float(x[6])))
c=[float(x[4]) for x in d];h=[float(x[2]) for x in d];l=[float(x[3]) for x in d]
g=[max(c[i]-c[i-1],0) for i in range(1,len(c))];ls=[max(c[i-1]-c[i],0) for i in range(1,len(c))]
ag=sum(g[:14])/14;al=sum(ls[:14])/14
for i in range(14,len(g)): ag=(ag*13+g[i])/14; al=(al*13+ls[i])/14
def ema(a,n):
  k=2/(n+1);e=a[0]
  for v in a: e=v*k+e*(1-k)
  return e
tr=[max(h[i]-l[i],abs(h[i]-c[i-1]),abs(l[i]-c[i-1])) for i in range(1,len(c))]
print('$gr','EMA20',round(ema(c,20),3),'EMA50',round(ema(c,50),3),'RSI',round(100-100/(1+ag/al),1),'ATR',round(sum(tr[-14:])/14,3))"; done
curl -s "$B/api/v2/mix/market/account-long-short?symbol=EVAAUSDT&period=5m" | python3 -c "import json,sys;print('ACC',[x['longAccountRatio'] for x in json.load(sys.stdin)['data'][-6:]])"
curl -s "$B/api/v2/mix/market/taker-buy-sell?symbol=EVAAUSDT&period=5m" | python3 -c "import json,sys;print('TAKER',[(x['buyVolume'],x['sellVolume']) for x in json.load(sys.stdin)['data'][-6:]])"
curl -s "$B/api/v2/mix/market/history-fund-rate?symbol=EVAAUSDT&productType=usdt-futures&pageSize=3" | python3 -c "import json,sys;print('FUND',[(x['fundingTime'],x['fundingRate']) for x in json.load(sys.stdin)['data']])"
curl -s "$B/api/v3/market/liquidations?category=USDT-FUTURES&symbol=EVAAUSDT&limit=100" | python3 -c "
import json,sys,time;l=json.load(sys.stdin)['data']['list'];now=time.time()*1000
r=[x for x in l if int(x['ts'])>now-3*3.6e6];print('LIQ3h long$',round(sum(float(x['price'])*float(x['amount']) for x in r if x['side']=='sell')),'short$',round(sum(float(x['price'])*float(x['amount']) for x in r if x['side']=='buy')))"
curl -s "https://api.gateio.ws/api/v4/futures/usdt/contracts/EVAA_USDT" | python3 -c "import json,sys;d=json.load(sys.stdin);print('GATE fund',d['funding_rate'],'last',d['last_price'])"
