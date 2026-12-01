B=https://api.bitget.com
curl -s "$B/api/v2/mix/market/ticker?symbol=ANTUSDT&productType=usdt-futures" | python3 -c "import json,sys;d=json.load(sys.stdin)['data'][0];print('TK last',d['lastPr'],'hi',d['high24h'],'mark',d['markPrice'],'oi',d['holdingAmount'],'fund',d['fundingRate'])"
curl -s "$B/api/v2/mix/market/candles?symbol=ANTUSDT&productType=usdt-futures&granularity=1m&limit=8" | python3 -c "
import json,sys,datetime
for x in json.load(sys.stdin)['data'][-6:]: print('1m',datetime.datetime.fromtimestamp(int(x[0])/1000, datetime.UTC).strftime('%H:%M'),x[1:5])"
