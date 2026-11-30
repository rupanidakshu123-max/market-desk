B=https://api.bitget.com
curl -s "$B/api/v2/mix/market/ticker?symbol=EVAAUSDT&productType=usdt-futures" | python3 -c "import json,sys;d=json.load(sys.stdin)['data'][0];print('TK last',d['lastPr'],'hi',d['high24h'],'oi',d['holdingAmount'],'fund',d['fundingRate'])"
curl -s "$B/api/v2/mix/market/candles?symbol=EVAAUSDT&productType=usdt-futures&granularity=15m&limit=12" | python3 -c "
import json,sys,datetime
for x in json.load(sys.stdin)['data'][-6:]: print('C',datetime.datetime.fromtimestamp(int(x[0])/1000, datetime.UTC).strftime('%H:%M'),x[1:5],round(float(x[6])))"
curl -s "$B/api/v2/mix/market/account-long-short?symbol=EVAAUSDT&period=5m" | python3 -c "import json,sys;print('ACC',[x['longAccountRatio'] for x in json.load(sys.stdin)['data'][-4:]])"
