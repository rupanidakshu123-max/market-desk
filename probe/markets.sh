B=https://api.bitget.com
curl -s "$B/api/v2/mix/market/ticker?symbol=EVAAUSDT&productType=usdt-futures" | python3 -c "import json,sys;d=json.load(sys.stdin)['data'][0];print('TK last',d['lastPr'],'oi',d['holdingAmount'],'fund',d['fundingRate'],'mark',d['markPrice'],'idx',d['indexPrice'])"
curl -s "$B/api/v2/mix/market/candles?symbol=EVAAUSDT&productType=usdt-futures&granularity=1m&limit=40" | python3 -c "
import json,sys,datetime
for x in json.load(sys.stdin)['data'][-30:]: print('1m',datetime.datetime.fromtimestamp(int(x[0])/1000, datetime.UTC).strftime('%H:%M'),x[1:5],round(float(x[6])))"
curl -s "$B/api/v2/mix/market/candles?symbol=EVAAUSDT&productType=usdt-futures&granularity=15m&limit=8" | python3 -c "
import json,sys,datetime
for x in json.load(sys.stdin)['data'][-5:]: print('15m',datetime.datetime.fromtimestamp(int(x[0])/1000, datetime.UTC).strftime('%H:%M'),x[1:5],round(float(x[6])))"
curl -s "$B/api/v2/mix/market/account-long-short?symbol=EVAAUSDT&period=5m" | python3 -c "import json,sys;print('ACC',[x['longAccountRatio'] for x in json.load(sys.stdin)['data'][-6:]])"
curl -s "$B/api/v2/mix/market/taker-buy-sell?symbol=EVAAUSDT&period=5m" | python3 -c "import json,sys;print('TAKER',[(x['buyVolume'],x['sellVolume']) for x in json.load(sys.stdin)['data'][-6:]])"
curl -s "$B/api/v3/market/liquidations?category=USDT-FUTURES&symbol=EVAAUSDT&limit=100" | python3 -c "
import json,sys,time;l=json.load(sys.stdin)['data']['list'];now=time.time()*1000
r=[x for x in l if int(x['ts'])>now-0.6*3.6e6];print('LIQ35m long$',round(sum(float(x['price'])*float(x['amount']) for x in r if x['side']=='sell')),'short$',round(sum(float(x['price'])*float(x['amount']) for x in r if x['side']=='buy')),len(r))"
