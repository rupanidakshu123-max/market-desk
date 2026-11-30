B=https://api.bitget.com
for e in account-long-short position-long-short taker-buy-sell; do echo "== $e"; curl -s "$B/api/v2/mix/market/$e?symbol=EVAAUSDT&period=1h" | python3 -c "
import json,sys,datetime
for x in json.load(sys.stdin)['data'][-12:]: print(datetime.datetime.fromtimestamp(int(x.pop('ts'))/1000, datetime.UTC).strftime('%m-%d %H:%M'), x)"; done
echo "== funding"; curl -s "$B/api/v2/mix/market/history-fund-rate?symbol=EVAAUSDT&productType=usdt-futures&pageSize=12" | python3 -c "
import json,sys,datetime
for x in json.load(sys.stdin)['data']: print(datetime.datetime.fromtimestamp(int(x['fundingTime'])/1000, datetime.UTC).strftime('%m-%d %H:%M'), x['fundingRate'])"
echo "== cur funding"; curl -s "$B/api/v2/mix/market/current-fund-rate?symbol=EVAAUSDT&productType=usdt-futures"; echo
echo "== ticker"; curl -s "$B/api/v2/mix/market/ticker?symbol=EVAAUSDT&productType=usdt-futures" | python3 -c "import json,sys;d=json.load(sys.stdin)['data'][0];print(d['lastPr'],d['high24h'],d['low24h'],d['holdingAmount'],d['fundingRate'])"
