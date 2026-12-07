python3 - <<'P'
import json,urllib.request,time
B='https://api.bitget.com'
def g(u): return json.load(urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'Mozilla/5.0'})))
print('NOW',time.strftime('%H:%M UTC',time.gmtime()))
for s in ['BTCUSDT','ETHUSDT','MSTRUSDT','SOLUSDT','HYPEUSDT','NVDAUSDT','SOXLUSDT']:
  t=g(f'{B}/api/v2/mix/market/ticker?symbol={s}&productType=usdt-futures')['data'][0]; print('TK',s,t['markPrice'],'hi24',t['high24h'],'lo24',t['low24h'],'fund',t['fundingRate'],'oi',t['holdingAmount'])
def ind(d):
  c=[float(x[4]) for x in d]
  gg=[max(c[i]-c[i-1],0) for i in range(1,len(c))];ll=[max(c[i-1]-c[i],0) for i in range(1,len(c))]
  ag=sum(gg[:14])/14;al=sum(ll[:14])/14
  for i in range(14,len(gg)): ag=(ag*13+gg[i])/14; al=(al*13+ll[i])/14
  def ema(n):
    k=2/(n+1);e=c[0]
    for v in c: e=v*k+e*(1-k)
    return round(e,2)
  return ema(20),ema(50),round(100-100/(1+ag/al),1)
for s in ['BTCUSDT','MSTRUSDT','ETHUSDT']:
  for gr,n in (('15m',6),('1H',3)):
    d=g(f'{B}/api/v2/mix/market/candles?symbol={s}&productType=usdt-futures&granularity={gr}&limit=120')['data']
    for x in d[-n:]: print('C',s,gr,time.strftime('%H:%M',time.gmtime(int(x[0])/1000)),x[1:5])
    print(s,gr,'EMA20/50/RSI',ind(d))
print('ACC',[x['longAccountRatio'] for x in g(B+'/api/v2/mix/market/account-long-short?symbol=BTCUSDT&period=5m')['data'][-3:]])
print('TAKER5m',[(round(float(x['buyVolume'])),round(float(x['sellVolume']))) for x in g(B+'/api/v2/mix/market/taker-buy-sell?symbol=BTCUSDT&period=5m')['data'][-6:]])
d=g(B+'/api/v2/mix/market/merge-depth?symbol=BTCUSDT&productType=usdt-futures&precision=scale2&limit=max')['data']
ak={};bk={}
for p,q in d['asks']: p=float(p);k=int(p//250)*250; ak[k]=ak.get(k,0)+p*float(q)
for p,q in d['bids']: p=float(p);k=int(p//250)*250; bk[k]=bk.get(k,0)+p*float(q)
print('ASKS',[(k,round(v/1e6,1)) for k,v in sorted(ak.items())][:6]); print('BIDS',[(k,round(v/1e6,1)) for k,v in sorted(bk.items(),reverse=True)][:6])
P
