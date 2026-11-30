B=https://api.bitget.com
g(){ curl -s -m 15 "$1"; echo; }
echo "== ticker"; g "$B/api/v2/mix/market/ticker?symbol=EVAAUSDT&productType=usdt-futures"
echo "== oi"; g "$B/api/v2/mix/market/open-interest?symbol=EVAAUSDT&productType=usdt-futures"
echo "== funding hist"; g "$B/api/v2/mix/market/history-fund-rate?symbol=EVAAUSDT&productType=usdt-futures&pageSize=20"
echo "== contract"; g "$B/api/v2/mix/market/contracts?symbol=EVAAUSDT&productType=usdt-futures"
echo "== acct ls"; g "$B/api/v2/mix/market/account-long-short?symbol=EVAAUSDT&period=1h" | head -c 3000; echo
echo "== pos ls"; g "$B/api/v2/mix/market/position-long-short?symbol=EVAAUSDT&period=1h" | head -c 3000; echo
echo "== taker"; g "$B/api/v2/mix/market/taker-buy-sell?symbol=EVAAUSDT&period=1h" | head -c 3000; echo
echo "== oi hist"; g "$B/api/v3/market/open-interest?category=USDT-FUTURES&symbol=EVAAUSDT" | head -c 1500; echo
for gr in 1H 4H 1D; do echo "== candles $gr"; curl -s "$B/api/v2/mix/market/candles?symbol=EVAAUSDT&productType=usdt-futures&granularity=$gr&limit=200" | python3 -c "
import json,sys,datetime;d=json.load(sys.stdin)['data']
for x in d[-48:]: print(datetime.datetime.utcfromtimestamp(int(x[0])/1000).strftime('%m-%d %H:%M'),'o',x[1],'h',x[2],'l',x[3],'c',x[4],'qv',round(float(x[6])))"; done
echo "== depth"; curl -s "$B/api/v2/mix/market/merge-depth?symbol=EVAAUSDT&productType=usdt-futures&precision=scale0&limit=max" | python3 -c "
import json,sys;d=json.load(sys.stdin)['data'];b=[(float(p),float(q)) for p,q in d['bids']];a=[(float(p),float(q)) for p,q in d['asks']];m=(a[0][0]+b[0][0])/2
for pct in (0.5,1,2,5):
  print(pct,'% bids',round(sum(p*q for p,q in b if p>=m*(1-pct/100))),'asks',round(sum(p*q for p,q in a if p<=m*(1+pct/100))))"
echo "== liqs"; curl -s "$B/api/v3/market/liquidations?category=USDT-FUTURES&symbol=EVAAUSDT&limit=100" | python3 -c "
import json,sys,time;l=json.load(sys.stdin)['data']['list'];now=time.time()*1000
for h in (1,4,24):
  r=[x for x in l if int(x['ts'])>now-h*3.6e6];print(h,'h n',len(r),'long$',round(sum(float(x['price'])*float(x['amount']) for x in r if x['side']=='sell')),'short$',round(sum(float(x['price'])*float(x['amount']) for x in r if x['side']=='buy')))"
for ex in binance; do :; done
echo "== okx"; curl -s "https://www.okx.com/api/v5/public/funding-rate?instId=EVAA-USDT-SWAP"; echo; curl -s "https://www.okx.com/api/v5/public/open-interest?instType=SWAP&instId=EVAA-USDT-SWAP"; echo
echo "== hl"; curl -s -H 'Content-Type: application/json' -d '{"type":"metaAndAssetCtxs"}' https://api.hyperliquid.xyz/info | python3 -c "
import json,sys;m,c=json.load(sys.stdin);[print(u['name'],x) for u,x in zip(m['universe'],c) if u['name']=='EVAA']"
echo "== gate"; curl -s "https://api.gateio.ws/api/v4/futures/usdt/contracts/EVAA_USDT" | head -c 900; echo
