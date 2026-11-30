B=https://api.bitget.com
echo "== ticker"; curl -s "$B/api/v2/mix/market/ticker?symbol=EVAAUSDT&productType=usdt-futures" | python3 -c "import json,sys;d=json.load(sys.stdin)['data'][0];print('last',d['lastPr'],'hi',d['high24h'],'lo',d['low24h'],'open24',d['open24h'],'oi',d['holdingAmount'],'fund',d['fundingRate'],'mark',d['markPrice'],'index',d['indexPrice'],'qv',d['quoteVolume'])"
for gr in 1H 15m 4H; do echo "== $gr"; curl -s "$B/api/v2/mix/market/candles?symbol=EVAAUSDT&productType=usdt-futures&granularity=$gr&limit=120" | python3 -c "
import json,sys,datetime;d=json.load(sys.stdin)['data']
n={'1H':16,'15m':20,'4H':10}['$gr']
for x in d[-n:]: print(datetime.datetime.fromtimestamp(int(x[0])/1000, datetime.UTC).strftime('%m-%d %H:%M'),'o',x[1],'h',x[2],'l',x[3],'c',x[4],'qv',round(float(x[6])))
c=[float(x[4]) for x in d]; h=[float(x[2]) for x in d]; l=[float(x[3]) for x in d]
def ema(a,n):
  k=2/(n+1);e=a[0];o=[]
  for v in a: e=v*k+e*(1-k);o.append(e)
  return o
g=[max(c[i]-c[i-1],0) for i in range(1,len(c))];ls=[max(c[i-1]-c[i],0) for i in range(1,len(c))]
ag=sum(g[:14])/14;al=sum(ls[:14])/14
for i in range(14,len(g)): ag=(ag*13+g[i])/14; al=(al*13+ls[i])/14
tr=[max(h[i]-l[i],abs(h[i]-c[i-1]),abs(l[i]-c[i-1])) for i in range(1,len(c))]
print('EMA20',round(ema(c,20)[-1],3),'EMA50',round(ema(c,50)[-1],3),'RSI',round(100-100/(1+ag/al),1) if al else 100,'ATR',round(sum(tr[-14:])/14,3),'maxH',max(h[-30:]))"; done
for e in account-long-short position-long-short taker-buy-sell; do echo "== $e"; curl -s "$B/api/v2/mix/market/$e?symbol=EVAAUSDT&period=1h" | python3 -c "
import json,sys,datetime
for x in json.load(sys.stdin)['data'][-14:]: print(datetime.datetime.fromtimestamp(int(x.pop('ts'))/1000, datetime.UTC).strftime('%m-%d %H:%M'), list(x.values())[:2])"; done
echo "== funding"; curl -s "$B/api/v2/mix/market/history-fund-rate?symbol=EVAAUSDT&productType=usdt-futures&pageSize=6" | python3 -c "
import json,sys,datetime
for x in json.load(sys.stdin)['data']: print(datetime.datetime.fromtimestamp(int(x['fundingTime'])/1000, datetime.UTC).strftime('%m-%d %H:%M'), x['fundingRate'])"
echo "== liqs"; curl -s "$B/api/v3/market/liquidations?category=USDT-FUTURES&symbol=EVAAUSDT&limit=100" | python3 -c "
import json,sys,time;l=json.load(sys.stdin)['data']['list'];now=time.time()*1000
for h in (1,4,12):
  r=[x for x in l if int(x['ts'])>now-h*3.6e6];print(h,'h n',len(r),'long$',round(sum(float(x['price'])*float(x['amount']) for x in r if x['side']=='sell')),'short$',round(sum(float(x['price'])*float(x['amount']) for x in r if x['side']=='buy')))
print('oldest h', round((now-min(int(x['ts']) for x in l))/3.6e6,1))"
echo "== depth"; curl -s "$B/api/v2/mix/market/merge-depth?symbol=EVAAUSDT&productType=usdt-futures&precision=scale0&limit=max" | python3 -c "
import json,sys;d=json.load(sys.stdin)['data'];b=[(float(p),float(q)) for p,q in d['bids']];a=[(float(p),float(q)) for p,q in d['asks']];m=(a[0][0]+b[0][0])/2
for pct in (1,2):print(pct,'% bids',round(sum(p*q for p,q in b if p>=m*(1-pct/100))),'asks',round(sum(p*q for p,q in a if p<=m*(1+pct/100))))"
echo "== gate"; curl -s "https://api.gateio.ws/api/v4/futures/usdt/contracts/EVAA_USDT" | python3 -c "import json,sys;d=json.load(sys.stdin);print('gate fund',d['funding_rate'],'last',d['last_price'],'pos',d.get('position_size'))"
