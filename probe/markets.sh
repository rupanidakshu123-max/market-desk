python3 - <<'P'
import json,urllib.request,time
B='https://api.bitget.com'
def g(u): return json.load(urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'Mozilla/5.0'})))
t=g(B+'/api/v2/mix/market/ticker?symbol=BTCUSDT&productType=usdt-futures')['data'][0]; print('TK',t['lastPr'],'lo24',t['low24h'],'hi24',t['high24h'],'fund',t['fundingRate'],'oi',t['holdingAmount'])
for x in g(B+'/api/v2/mix/market/candles?symbol=BTCUSDT&productType=usdt-futures&granularity=5m&limit=12')['data'][-10:]: print('5m',time.strftime('%H:%M',time.gmtime(int(x[0])/1000)),x[1:5],round(float(x[6])/1e6,1))
for x in g(B+'/api/v2/mix/market/candles?symbol=BTCUSDT&productType=usdt-futures&granularity=1H&limit=6')['data'][-4:]: print('1H',time.strftime('%H:%M',time.gmtime(int(x[0])/1000)),x[1:5])
print('ACC',[x['longAccountRatio'] for x in g(B+'/api/v2/mix/market/account-long-short?symbol=BTCUSDT&period=5m')['data'][-6:]])
print('TAKER',[(round(float(x['buyVolume'])),round(float(x['sellVolume']))) for x in g(B+'/api/v2/mix/market/taker-buy-sell?symbol=BTCUSDT&period=5m')['data'][-6:]])
d=g(B+'/api/v2/mix/market/merge-depth?symbol=BTCUSDT&productType=usdt-futures&precision=scale2&limit=max')['data']
bk={}
for p,q in d['bids']: p=float(p);k=int(p//250)*250; bk[k]=bk.get(k,0)+p*float(q)
print('BIDWALLS',[(k,round(v/1e6,1)) for k,v in sorted(bk.items(),key=lambda z:-z[1])[:5]])
P
curl -s "https://www.okx.com/api/v5/public/funding-rate?instId=BTC-USDT-SWAP" | python3 -c "import json,sys;print('OKXFUND',json.load(sys.stdin)['data'][0]['fundingRate'])"
