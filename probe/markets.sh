B=https://api.bitget.com
for s in NVDAUSDT SOXXUSDT SOXLUSDT SP500USDT NDX100USDT; do curl -s "$B/api/v2/mix/market/ticker?symbol=$s&productType=usdt-futures" | python3 -c "import json,sys;d=json.load(sys.stdin)['data'][0];print('TK',d['symbol'],'last',d['lastPr'],'open24',d['open24h'],'chg24',round(float(d['change24h'])*100,2),'hi',d['high24h'],'lo',d['low24h'])"; done
curl -s "$B/api/v2/mix/market/candles?symbol=NVDAUSDT&productType=usdt-futures&granularity=1H&limit=40" | python3 -c "
import json,sys,datetime
for x in json.load(sys.stdin)['data'][-30:]: print('1H',datetime.datetime.fromtimestamp(int(x[0])/1000, datetime.UTC).strftime('%m-%d %H:%M'),x[1:5],round(float(x[6])))"
curl -s "$B/api/v2/mix/market/candles?symbol=NVDAUSDT&productType=usdt-futures&granularity=1D&limit=10" | python3 -c "
import json,sys,datetime
for x in json.load(sys.stdin)['data'][-8:]: print('1D',datetime.datetime.fromtimestamp(int(x[0])/1000, datetime.UTC).strftime('%m-%d %H:%M'),x[1:5])"
