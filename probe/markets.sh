for q in "candles?granularity=1W&limit=300&startTime=$(( ($(date +%s)-86400*1500)*1000 ))&endTime=$(( $(date +%s)*1000 ))" "history-candles?granularity=1W&limit=200" "history-candles?granularity=1D&limit=200" "history-candles?granularity=1W&limit=200&endTime=$(( $(date +%s)*1000 ))" "candles?granularity=1D&limit=1000" "candles?granularity=1W&limit=1000"; do
curl -s -m 15 "https://api.bitget.com/api/v2/mix/market/$q&symbol=BTCUSDT&productType=usdt-futures" | python3 -c "
import json,sys,datetime;j=json.load(sys.stdin);d=j.get('data') or [];t=[int(x[0]) for x in d]
print('C','${q%%&*}',j.get('code'),j.get('msg'),len(d),[datetime.datetime.utcfromtimestamp(x/1000).strftime('%Y-%m-%d') for x in (t[:1]+t[-1:])])"
done
python3 - <<'P'
import json,urllib.request,time
cur='';n=0;pages=0
while pages<16:
  u='https://api.bitget.com/api/v3/market/liquidations?category=USDT-FUTURES&limit=100'+('&cursor='+cur if cur else '')
  d=json.load(urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'Mozilla/5.0'})))['data'];l=d['list'];pages+=1;n+=len(l)
  print('LIQP',pages,len(l),round((time.time()*1000-min(int(x['ts']) for x in l))/3.6e6,1) if l else '-', d.get('cursor'))
  if not l or not d.get('cursor'):break
  cur=d['cursor'];time.sleep(0.25)
P
