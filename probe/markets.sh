B=https://api.bitget.com
python3 - <<'P'
import json,urllib.request,datetime
B='https://api.bitget.com'
def g(u): return json.load(urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'Mozilla/5.0'})))
t=g(B+'/api/v2/mix/market/ticker?symbol=BTCUSDT&productType=usdt-futures')['data'][0]
print('TK last',t['lastPr'],'hi24',t['high24h'],'lo24',t['low24h'],'chg',round(float(t['change24h'])*100,2),'fund',t['fundingRate'],'oi',t['holdingAmount'])
def candles(gr,limit=300,chunks=1):
  d=g(f'{B}/api/v2/mix/market/candles?symbol=BTCUSDT&productType=usdt-futures&granularity={gr}&limit={limit}')['data']
  for _ in range(chunks-1):
    o=g(f'{B}/api/v2/mix/market/history-candles?symbol=BTCUSDT&productType=usdt-futures&granularity={gr}&limit=200&endTime={int(d[0][0])-1}')['data']
    if not o: break
    d=o+d
  return [(int(x[0]),float(x[1]),float(x[2]),float(x[3]),float(x[4]),float(x[6])) for x in d]
f=lambda ts: datetime.datetime.fromtimestamp(ts/1000, datetime.UTC).strftime('%m-%d %H:%M')
def ind(c):
  cl=[x[4] for x in c]
  def ema(n):
    k=2/(n+1);e=cl[0]
    for v in cl: e=v*k+e*(1-k)
    return round(e,1)
  g_=[max(cl[i]-cl[i-1],0) for i in range(1,len(cl))];l_=[max(cl[i-1]-cl[i],0) for i in range(1,len(cl))]
  ag=sum(g_[:14])/14;al=sum(l_[:14])/14
  for i in range(14,len(g_)): ag=(ag*13+g_[i])/14; al=(al*13+l_[i])/14
  tr=[max(c[i][2]-c[i][3],abs(c[i][2]-c[i-1][4]),abs(c[i][3]-c[i-1][4])) for i in range(1,len(c))]
  return dict(ema20=ema(20),ema50=ema(50),ema200=ema(200) if len(cl)>=200 else None,rsi=round(100-100/(1+ag/al),1),atr=round(sum(tr[-14:])/14,1))
def piv(c,k):
  out=[]
  for i in range(k,len(c)-k):
    if all(c[i][3]<=c[j][3] for j in range(i-k,i+k+1)): out.append(('L',f(c[i][0]),c[i][3]))
    if all(c[i][2]>=c[j][2] for j in range(i-k,i+k+1)): out.append(('H',f(c[i][0]),c[i][2]))
  return out
D=candles('1D',90,3); H4=candles('4H',300); H1=candles('1H',300)
print('1D n',len(D),ind(D)); print('4H',ind(H4)); print('1H',ind(H1))
for x in D[-25:]: print('D',f(x[0]),x[1:5],round(x[5]/1e6))
for x in H4[-24:]: print('4H',f(x[0]),x[1:5],round(x[5]/1e6))
print('PIV1D',[p for p in piv(D,3) if p[0]=='L'][-10:], [p for p in piv(D,3) if p[0]=='H'][-6:])
print('PIV4H',[p for p in piv(H4,4) if p[0]=='L'][-10:], [p for p in piv(H4,4) if p[0]=='H'][-6:])
# volume profile over last 30 days of 1H (by typical price) in $500 bins
vp={}
for x in H1+[]:
  tp=(x[2]+x[3]+x[4])/3; b=int(tp//500)*500; vp[b]=vp.get(b,0)+x[5]
top=sorted(vp.items(),key=lambda z:-z[1])[:10]
print('VP 1H(~12d) top',[(b,round(v/1e9,2)) for b,v in sorted(top)])
vp={}
for x in H4:
  tp=(x[2]+x[3]+x[4])/3; b=int(tp//1000)*1000; vp[b]=vp.get(b,0)+x[5]
print('VP 4H(50d)',[(b,round(v/1e9,2)) for b,v in sorted(vp.items())])
d=g(B+'/api/v2/mix/market/merge-depth?symbol=BTCUSDT&productType=usdt-futures&precision=scale2&limit=max')['data']
bids=[(float(p),float(q)) for p,q in d['bids']]; m=float(d['asks'][0][0])
bk={}
for p,q in bids: k=int(p//250)*250; bk[k]=bk.get(k,0)+p*q
print('BIDWALLS',[(k,round(v/1e6,2)) for k,v in sorted(bk.items(),key=lambda z:-z[1])[:8]],'range',bids[-1][0])
asks=[(float(p),float(q)) for p,q in d['asks']]; ak={}
for p,q in asks: k=int(p//250)*250; ak[k]=ak.get(k,0)+p*q
print('ASKWALLS',[(k,round(v/1e6,2)) for k,v in sorted(ak.items(),key=lambda z:-z[1])[:6]],'range',asks[-1][0])
a=g(B+'/api/v2/mix/market/account-long-short?symbol=BTCUSDT&period=4h')['data'][-4:]
print('ACC',[(f(int(x['ts'])),x['longAccountRatio']) for x in a])
P
curl -s -H 'Content-Type: application/json' -d '{"type":"l2Book","coin":"BTC","nSigFigs":3}' https://api.hyperliquid.xyz/info | python3 -c "
import json,sys;b,a=json.load(sys.stdin)['levels'];print('HLBIDS',[(x['px'],round(float(x['sz'])*float(x['px'])/1e6,1)) for x in b]);print('HLASKS',[(x['px'],round(float(x['sz'])*float(x['px'])/1e6,1)) for x in a[:10]])"
