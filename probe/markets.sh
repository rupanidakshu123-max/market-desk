set -e
KW='NVDA|SOX|SPX|US500|SP500|500|NAS|NDX|US100|US30|DJI|QQQ|SPY|VIX|AMD|TSM|AVGO|MU|INTC|ASML|ARM|SMCI|QCOM|MRVL|AAPL|MSFT|TSLA|META|GOOG|AMZN|COIN|MSTR|HOOD|CRCL|PLTR|XAU|GOLD|XAG|SILVER|DXY|OIL|WTI|BRENT|USOIL|UKOIL|ON$|X$|STOCK'
echo "=== USDT-FUTURES symbols (count)"; curl -s "https://api.bitget.com/api/v2/mix/market/tickers?productType=USDT-FUTURES" > fut.json
python3 - <<'PY'
import json,re
d=json.load(open('fut.json'))['data']; print(len(d))
kw=re.compile(r'(NVDA|SOX|SPX|US500|SP500|NAS|NDX|US100|US30|DJI|QQQ|SPY|VIX|AMD|TSM|AVGO|MU|INTC|ASML|ARM|SMCI|QCOM|MRVL|AAPL|MSFT|TSLA|META|GOOG|AMZN|COIN|MSTR|HOOD|CRCL|PLTR|XAU|GOLD|XAG|SILVER|DXY|OIL|WTI|BRENT|NATGAS|COPPER|EUR|JPY|GBP)')
hits=[x for x in d if kw.search(x['symbol'])]
for x in sorted(hits,key=lambda x:x['symbol']): print('FUT', x['symbol'], x.get('lastPr'), 'vol24hUSDT', x.get('usdtVolume') or x.get('quoteVolume'))
PY
echo "=== SPOT symbols"; curl -s "https://api.bitget.com/api/v2/spot/market/tickers" > spot.json
python3 - <<'PY'
import json,re
d=json.load(open('spot.json'))['data']; print(len(d))
kw=re.compile(r'^(NVDA|SOX|SPX|SPY|QQQ|VIX|AMD|TSM|AVGO|MU|INTC|ASML|ARM|SMCI|QCOM|MRVL|AAPL|MSFT|TSLA|META|GOOG|AMZN|COIN|MSTR|HOOD|CRCL|PLTR|XAU|PAXG|DXY|US500|NAS)')
hits=[x for x in d if kw.search(x['symbol'])]
for x in sorted(hits,key=lambda x:x['symbol']): print('SPOT', x['symbol'], x.get('lastPr'), 'vol', x.get('usdtVolume'))
PY
echo "=== Top 40 USDT-FUTURES by volume"
python3 - <<'PY'
import json
d=json.load(open('fut.json'))['data']
for x in sorted(d,key=lambda x:-float(x.get('usdtVolume') or 0))[:40]: print('TOPFUT', x['symbol'], x['lastPr'], round(float(x.get('usdtVolume') or 0)/1e6),'M')
PY
echo "=== contract info sample for stock/index"
curl -s "https://api.bitget.com/api/v2/mix/market/contracts?productType=USDT-FUTURES" > c.json
python3 - <<'PY'
import json,re
d=json.load(open('c.json'))['data']
kw=re.compile(r'(NVDA|SOX|SPX|US500|NAS|NDX|QQQ|SPY|VIX|AMD|TSM|AVGO|MU|INTC|ASML|ARM|XAU|GOLD|DXY|OIL|TSLA|AAPL|MSTR|COIN)')
for x in d:
  if kw.search(x['symbol']): print('CONTRACT', x['symbol'], x.get('baseCoin'), x.get('symbolType'), x.get('symbolStatus'), x.get('launchTime'), {k:v for k,v in x.items() if k in ('openTime','offTime','limitOpenTime','deliveryTime','maintainTime','maxLever')})
PY
echo "=== candle test for a stock contract"
SYM=$(python3 -c "import json,re;d=json.load(open('fut.json'))['data'];h=[x['symbol'] for x in d if re.search('NVDA',x['symbol'])];print(h[0] if h else '')")
echo "sym=$SYM"; [ -n "$SYM" ] && curl -s "https://api.bitget.com/api/v2/mix/market/candles?symbol=$SYM&productType=usdt-futures&granularity=15m&limit=3" | head -c 400; echo
