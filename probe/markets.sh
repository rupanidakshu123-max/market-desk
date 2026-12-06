python3 - <<'P'
import json,urllib.request,time,statistics as st
B='https://api.bitget.com'
def g(u): return json.load(urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'Mozilla/5.0'})))
d=g(f'{B}/api/v2/mix/market/candles?symbol=BTCUSDT&productType=usdt-futures&granularity=1H&limit=200')['data']
for _ in range(120):
  try: o=g(f'{B}/api/v2/mix/market/history-candles?symbol=BTCUSDT&productType=usdt-futures&granularity=1H&limit=200&endTime={int(d[0][0])-1}')['data']
  except Exception as e: time.sleep(1); continue
  if not o: break
  d=o+d; time.sleep(0.07)
H={int(x[0]):(float(x[1]),float(x[2]),float(x[3]),float(x[4])) for x in d}
print('hours',len(H),'from',time.strftime('%Y-%m-%d',time.gmtime(min(H)/1000)))
hr=3600000
rows=[]
for t in sorted(H):
  tm=time.gmtime(t/1000)
  if tm.tm_wday!=4 or tm.tm_hour!=20: continue   # Fri 20:00 UTC candle -> close at 21:00 UTC (US close)
  fri=H[t][3]
  sun=t+(2*24+2)*hr   # Sun 22:00 candle close = 23:00 UTC (CME open)
  mon=sun+22*hr       # Mon 20:00 candle close = 21:00 UTC (US close)
  if any(k not in H for k in (sun,mon)): continue
  wk=[H[k] for k in range(t+hr,sun+hr,hr) if k in H]
  wlow=min(x[2] for x in wk); sunc=H[sun][3]
  mon_bars=[H[k] for k in range(sun+hr,mon+hr,hr) if k in H]
  monc=H[mon][3]; monlow=min(x[2] for x in mon_bars); monhigh=max(x[1] for x in mon_bars)
  W=sunc/fri-1; R=sunc/wlow-1; M=monc/sunc-1
  fill = (monhigh>=fri) if W<0 else (monlow<=fri)
  rows.append((time.strftime('%Y-%m-%d',tm),W*100,R*100,M*100,fill,(monlow/sunc-1)*100,(monhigh/sunc-1)*100))
n=len(rows); print('weekends',n)
def rep(name,s):
  if not s: print(name,'n0'); return
  m=[r[3] for r in s]
  print(name,'n',len(s),'Mon avg %.2f%% median %.2f%% down %d%%'%(st.mean(m),st.median(m),100*sum(x<0 for x in m)/len(m)),'gapfill %d%%'%(100*sum(r[4] for r in s)/len(s)),'avg Mon low %.2f%% high %.2f%%'%(st.mean(r[5] for r in s),st.mean(r[6] for r in s)))
rep('ALL',rows)
rep('weekend down >3% vs Fri close',[r for r in rows if r[1]<-3])
rep('weekend up >3% vs Fri close',[r for r in rows if r[1]>3])
rep('bounce from weekend low >5%',[r for r in rows if r[2]>5])
rep('bounce>5% AND still below Fri close',[r for r in rows if r[2]>5 and r[1]<0])
print('corr W,M %.2f'%st.correlation([r[1] for r in rows],[r[3] for r in rows]))
for r in rows:
  if r[2]>5 or abs(r[1])>4: print('EV',r[0],'W %.1f bounce %.1f Mon %.1f fill %s'%(r[1],r[2],r[3],r[4]))
P
