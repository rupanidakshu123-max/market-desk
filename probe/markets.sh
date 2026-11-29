for g in 1W 1D 1H 5m; do
curl -s -m 15 "https://api.bitget.com/api/v2/mix/market/candles?symbol=BTCUSDT&productType=usdt-futures&granularity=$g&limit=300" | python3 -c "
import json,sys,datetime;d=json.load(sys.stdin)['data'];t=[int(x[0]) for x in d]
print('$g',len(d),[datetime.datetime.utcfromtimestamp(x/1000).strftime('%a %Y-%m-%d %H:%M') for x in t[-3:]])"
done
for s in SOXLUSDT NVDAUSDT; do curl -s -m 15 "https://api.bitget.com/api/v2/mix/market/candles?symbol=$s&productType=usdt-futures&granularity=1W&limit=300" | python3 -c "
import json,sys,datetime;d=json.load(sys.stdin)['data'];print('$s 1W',len(d))"; done
# market-wide liquidations: how many pages for 24h
python3 - <<'P'
import json,urllib.request,time
cur='';oldest=None;n=0;pages=0;usd=0
while pages<60:
  u='https://api.bitget.com/api/v3/market/liquidations?category=USDT-FUTURES&limit=100'+('&cursor='+cur if cur else '')
  d=json.load(urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'Mozilla/5.0'})))['data'];l=d['list'];pages+=1;n+=len(l)
  usd+=sum(float(x['price'])*float(x['amount']) for x in l)
  oldest=min(int(x['ts']) for x in l) if l else oldest
  if not l or oldest<time.time()*1000-864e5 or not d.get('cursor'):break
  cur=d['cursor'];time.sleep(0.25)
print('LIQALL pages',pages,'n',n,'covers_h',round((time.time()*1000-oldest)/3.6e6,1),'usd',round(usd))
P
