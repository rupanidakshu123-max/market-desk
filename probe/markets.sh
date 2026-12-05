python3 - <<'P'
import json,urllib.request,datetime
B='https://api.bitget.com'
def g(u): return json.load(urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'Mozilla/5.0'})))
f=lambda ts: datetime.datetime.fromtimestamp(ts/1000, datetime.UTC).strftime('%Y-%m-%d')
d=g(f'{B}/api/v2/mix/market/candles?symbol=BTCUSDT&productType=usdt-futures&granularity=1W&limit=300')['data']
for _ in range(14):
  o=g(f'{B}/api/v2/mix/market/history-candles?symbol=BTCUSDT&productType=usdt-futures&granularity=1W&limit=200&endTime={int(d[0][0])-1}')['data']
  if not o: break
  d=o+d
W=[(int(x[0]),float(x[1]),float(x[2]),float(x[3]),float(x[4]),float(x[6])) for x in d]
print('n',len(W),f(W[0][0]))
for x in W: 
  if x[3]<60000: print('W',f(x[0]),x[1:5])
cl=[x[4] for x in W]
def sma(n): return round(sum(cl[-n:])/n,1) if len(cl)>=n else None
print('SMA50w',sma(50),'SMA100w',sma(100),'SMA200w',sma(200))
P
python3 - <<'P'
import json,urllib.request,time
B='https://api.bitget.com'
def g(u): return json.load(urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'Mozilla/5.0'})))
t=g(B+'/api/v2/mix/market/ticker?symbol=BTCUSDT&productType=usdt-futures')['data'][0]; print('TK',t['lastPr'],t['low24h'])
h=g(B+'/api/v2/mix/market/candles?symbol=BTCUSDT&productType=usdt-futures&granularity=15m&limit=16')['data']
for x in h[-10:]: print('15m',time.strftime('%H:%M',time.gmtime(int(x[0])/1000)),x[1:5])
P
