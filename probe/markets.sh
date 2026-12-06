python3 - <<'P'
import json,urllib.request,time
B='https://api.bitget.com'
def g(u): return json.load(urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'Mozilla/5.0'})))
d=g(f'{B}/api/v2/mix/market/candles?symbol=BTCUSDT&productType=usdt-futures&granularity=1H&limit=200')['data']
for _ in range(27):
  o=g(f'{B}/api/v2/mix/market/history-candles?symbol=BTCUSDT&productType=usdt-futures&granularity=1H&limit=200&endTime={int(d[0][0])-1}')['data']
  if not o: break
  d=o+d; time.sleep(0.12)
H={int(x[0]):(float(x[1]),float(x[4])) for x in d}
print('hours',len(H),time.strftime('%Y-%m-%d',time.gmtime(min(H)/1000)))
res=[]
for t in sorted(H):
  tm=time.gmtime(t/1000)
  if tm.tm_hour!=0: continue
  t8=t+7*3600000
  if any(k not in H for k in (t8,t-24*3600000,t-2*3600000,t-3600000)): continue
  o=H[t][0]; c=H[t8][1]
  prev24=H[t-3600000][1]/H[t-24*3600000][0]-1
  prev2=H[t-3600000][1]/H[t-2*3600000][0]-1
  res.append((tm.tm_wday,c>o,(c/o-1)*100,prev24*100,prev2*100))
n=len(res); print('sessions',n,'green %.0f%%'%(100*sum(r[1] for r in res)/n),'avg move %.2f%%'%(sum(r[2] for r in res)/n),'avg |move| %.2f%%'%(sum(abs(r[2]) for r in res)/n))
def sub(name,f):
  s=[r for r in res if f(r)]
  if s: print(name,'n',len(s),'green %.0f%%'%(100*sum(r[1] for r in s)/len(s)),'avg %.2f%%'%(sum(r[2] for r in s)/len(s)))
sub('Monday Asia',lambda r:r[0]==0)
sub('after prev24 > +4%',lambda r:r[3]>4)
sub('after prev24 < -4%',lambda r:r[3]<-4)
sub('after prev2 < -0.5%',lambda r:r[4]<-0.5)
sub('after prev2 > +0.5%',lambda r:r[4]>0.5)
sub('prev24>+4 & prev2<-0.5',lambda r:r[3]>4 and r[4]<-0.5)
t=g(B+'/api/v2/mix/market/ticker?symbol=BTCUSDT&productType=usdt-futures')['data'][0]; print('NOW',t['markPrice'],time.strftime('%H:%M',time.gmtime()))
for x in d[-4:]: print('1H',time.strftime('%H:%M',time.gmtime(int(x[0])/1000)),x[1:5])
P
