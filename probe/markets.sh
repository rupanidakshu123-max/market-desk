B=https://api.bitget.com
curl -s "$B/api/v2/mix/market/ticker?symbol=EVAAUSDT&productType=usdt-futures" | python3 -c "import json,sys;d=json.load(sys.stdin)['data'][0];print('TK last',d['lastPr'],'mark',d['markPrice'],'idx',d['indexPrice'],'fund',d['fundingRate'])"
curl -s "$B/api/v2/mix/market/candles?symbol=EVAAUSDT&productType=usdt-futures&granularity=1m&limit=10" | python3 -c "
import json,sys,datetime
for x in json.load(sys.stdin)['data'][-6:]: print('1m',datetime.datetime.fromtimestamp(int(x[0])/1000, datetime.UTC).strftime('%H:%M'),x[1:5],round(float(x[6])))"
curl -s "$B/api/v2/mix/market/history-mark-candles?symbol=EVAAUSDT&productType=usdt-futures&granularity=1m&limit=15" | python3 -c "
import json,sys,datetime
for x in json.load(sys.stdin)['data'][-12:]: print('MK',datetime.datetime.fromtimestamp(int(x[0])/1000, datetime.UTC).strftime('%H:%M'),x[1:5])"
