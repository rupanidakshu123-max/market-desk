python3 - <<'P'
import json,urllib.request,time
B='https://api.bitget.com'
def g(u): return json.load(urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'Mozilla/5.0'})))
print('NOW',time.strftime('%H:%M UTC',time.gmtime()))
for s in ['BTCUSDT','ETHUSDT','MSTRUSDT','SP500USDT','NDX100USDT','NVDAUSDT','XAUUSDT']:
  t=g(f'{B}/api/v2/mix/market/ticker?symbol={s}&productType=usdt-futures')['data'][0]; print('TK',s,t['markPrice'],'fund',t['fundingRate'],'oi',t['holdingAmount'])
for x in g(B+'/api/v2/mix/market/candles?symbol=BTCUSDT&productType=usdt-futures&granularity=15m&limit=8')['data'][-7:]: print('15m',time.strftime('%H:%M',time.gmtime(int(x[0])/1000)),x[1:5],round(float(x[6])/1e6))
print('ACC',[x['longAccountRatio'] for x in g(B+'/api/v2/mix/market/account-long-short?symbol=BTCUSDT&period=5m')['data'][-6:]])
print('TAKER5m',[(round(float(x['buyVolume'])),round(float(x['sellVolume']))) for x in g(B+'/api/v2/mix/market/taker-buy-sell?symbol=BTCUSDT&period=5m')['data'][-8:]])
print('OIHIST',g(B+'/api/v2/mix/market/open-interest?symbol=BTCUSDT&productType=usdt-futures')['data'])
l=g(B+'/api/v3/market/liquidations?category=USDT-FUTURES&symbol=BTCUSDT&limit=100')['data']['list']; now=time.time()*1000
r=[x for x in l if int(x['ts'])>now-3600000]; print('LIQ1h long$',round(sum(float(x['price'])*float(x['amount']) for x in r if x['side']=='sell')),'short$',round(sum(float(x['price'])*float(x['amount']) for x in r if x['side']=='buy')))
P
curl -s "https://www.okx.com/api/v5/public/funding-rate?instId=BTC-USDT-SWAP" | python3 -c "import json,sys;print('OKXFUND',json.load(sys.stdin)['data'][0]['fundingRate'])"
curl -s "https://www.okx.com/api/v5/public/open-interest?instType=SWAP&instId=BTC-USDT-SWAP" | python3 -c "import json,sys;print('OKXOI',json.load(sys.stdin)['data'][0]['oiCcy'])"
