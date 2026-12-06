python3 - <<'P'
import json,urllib.request,time
B='https://api.bitget.com'
def g(u): return json.load(urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'Mozilla/5.0'})))
def ind(d):
  c=[float(x[4]) for x in d]
  gg=[max(c[i]-c[i-1],0) for i in range(1,len(c))];ll=[max(c[i-1]-c[i],0) for i in range(1,len(c))]
  ag=sum(gg[:14])/14;al=sum(ll[:14])/14
  for i in range(14,len(gg)): ag=(ag*13+gg[i])/14; al=(al*13+ll[i])/14
  def ema(n):
    k=2/(n+1);e=c[0]
    for v in c: e=v*k+e*(1-k)
    return round(e,4)
  return ema(20),ema(50),round(100-100/(1+ag/al),1) if al else 100
for s in ['BTCUSDT','ETHUSDT','SOLUSDT','HYPEUSDT','MSTRUSDT']:
  t=g(f'{B}/api/v2/mix/market/ticker?symbol={s}&productType=usdt-futures')['data'][0]
  print('TK',s,t['markPrice'],'hi24',t['high24h'],'lo24',t['low24h'],'chg',round(float(t['change24h'])*100,2),'fund',t['fundingRate'])
  for gr in ('1H','4H','1D'):
    d=g(f'{B}/api/v2/mix/market/candles?symbol={s}&productType=usdt-futures&granularity={gr}&limit=150')['data']
    e20,e50,r=ind(d)
    lows=[float(x[3]) for x in d[-12:]]; highs=[float(x[2]) for x in d[-12:]]
    print(' ',gr,'EMA20',e20,'EMA50',e50,'RSI',r,'last12 lo',min(lows),'hi',max(highs))
  d=g(f'{B}/api/v2/mix/market/candles?symbol={s}&productType=usdt-futures&granularity=4H&limit=10')['data']
  print('  4Hbars',[(time.strftime('%d %H',time.gmtime(int(x[0])/1000)),x[2],x[3],x[4]) for x in d[-8:]])
  d=g(f'{B}/api/v2/mix/market/candles?symbol={s}&productType=usdt-futures&granularity=1D&limit=40')['data']
  print('  1Dbars',[(time.strftime('%m-%d',time.gmtime(int(x[0])/1000)),x[2],x[3],x[4]) for x in d[-12:]])
  try: print('  ACC',[x['longAccountRatio'] for x in g(f'{B}/api/v2/mix/market/account-long-short?symbol={s}&period=4h')['data'][-3:]])
  except Exception as e: print('  ACC n/a')
  time.sleep(0.2)
P
