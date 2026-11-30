B=https://api.bitget.com
echo "== ticker"; curl -s "$B/api/v2/mix/market/ticker?symbol=EVAAUSDT&productType=usdt-futures" | python3 -c "import json,sys;d=json.load(sys.stdin)['data'][0];print('last',d['lastPr'],'hi',d['high24h'],'lo',d['low24h'],'oi',d['holdingAmount'],'fund',d['fundingRate'],'mark',d['markPrice'],'index',d['indexPrice'])"
for gr in 15m 1H; do echo "== $gr"; curl -s "$B/api/v2/mix/market/candles?symbol=EVAAUSDT&productType=usdt-futures&granularity=$gr&limit=100" | python3 -c "
import json,sys,datetime;d=json.load(sys.stdin)['data']
for x in d[-(24 if '$gr'=='15m' else 16):]: print(datetime.datetime.fromtimestamp(int(x[0])/1000, datetime.UTC).strftime('%m-%d %H:%M'),'o',x[1],'h',x[2],'l',x[3],'c',x[4],'qv',round(float(x[6])))
import statistics
c=[float(x[4]) for x in d]; h=[float(x[2]) for x in d]; l=[float(x[3]) for x in d]
def ema(a,n):
  k=2/(n+1);e=a[0];o=[]
  for v in a: e=v*k+e*(1-k);o.append(e)
  return o
e20=ema(c,20)[-1];e50=ema(c,50)[-1]
g=[max(c[i]-c[i-1],0) for i in range(1,len(c))];ls=[max(c[i-1]-c[i],0) for i in range(1,len(c))]
ag=sum(g[:14])/14;al=sum(ls[:14])/14
for i in range(14,len(g)): ag=(ag*13+g[i])/14; al=(al*13+ls[i])/14
tr=[max(h[i]-l[i],abs(h[i]-c[i-1]),abs(l[i]-c[i-1])) for i in range(1,len(c))]; atr=sum(tr[-14:])/14
print('EMA20',round(e20,3),'EMA50',round(e50,3),'RSI',round(100-100/(1+ag/al),1) if al else 100,'ATR',round(atr,3))"; done
echo "== acct"; curl -s "$B/api/v2/mix/market/account-long-short?symbol=EVAAUSDT&period=5m" | python3 -c "
import json,sys,datetime
for x in json.load(sys.stdin)['data'][-4:]: print(datetime.datetime.fromtimestamp(int(x['ts'])/1000, datetime.UTC).strftime('%H:%M'), x['longAccountRatio'])"
echo "== oi5m"; curl -s "$B/api/v2/mix/market/open-interest?symbol=EVAAUSDT&productType=usdt-futures"; echo
echo "== depth"; curl -s "$B/api/v2/mix/market/merge-depth?symbol=EVAAUSDT&productType=usdt-futures&precision=scale0&limit=max" | python3 -c "
import json,sys;d=json.load(sys.stdin)['data'];b=[(float(p),float(q)) for p,q in d['bids']];a=[(float(p),float(q)) for p,q in d['asks']]
print('top bids',sorted(b,key=lambda x:-x[0]*x[1])[:5]);print('top asks',sorted(a,key=lambda x:-x[0]*x[1])[:5])"
