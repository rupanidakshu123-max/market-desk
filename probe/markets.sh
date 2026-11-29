O="Origin: https://rupanidakshu123-max.github.io"
chk(){ echo "=== $1"; curl -s -m 15 -D /tmp/h -o /tmp/b -H "$O" -A "Mozilla/5.0" "$1"; grep -i -E "^HTTP|access-control-allow-origin" /tmp/h | tr -d '\r' | sed 's/^/H /'; head -c 700 /tmp/b | tr '\n' ' ' | sed 's/^/B /'; echo; python3 - <<'P'
import json
try:
  d=json.load(open('/tmp/b')); l=(d.get('data') or {}).get('list') if isinstance(d.get('data'),dict) else d.get('data')
  if isinstance(l,list) and l:
    ts=[int(x.get('ts') or x.get('time') or 0) for x in l]; import time
    syms=set(x.get('symbol') for x in l)
    print('N',len(l),'span_h',round((max(ts)-min(ts))/3.6e6,2),'age_h',round((time.time()*1000-max(ts))/3.6e6,2),'syms',len(syms),list(syms)[:8],'cursor',(d.get('data') or {}).get('cursor') if isinstance(d.get('data'),dict) else None)
except Exception as e: print('parse',e)
P
}
B=https://api.bitget.com/api/v3/market/liquidations
chk "$B?category=USDT-FUTURES&limit=100"
chk "$B?category=USDT-FUTURES"
chk "$B?category=USDT-FUTURES&limit=500"
chk "$B?category=USDT-FUTURES&symbol=BTCUSDT&limit=100"
chk "$B?category=USDT-FUTURES&symbol=BTCUSDT&limit=500"
NOW=$(($(date +%s)*1000)); ST=$((NOW-86400000))
chk "$B?category=USDT-FUTURES&symbol=BTCUSDT&limit=100&startTime=$ST&endTime=$((ST+3600000))"
chk "$B?category=USDT-FUTURES&limit=100&startTime=$ST&endTime=$((ST+3600000))"
chk "https://api.bitget.com/api/v2/mix/market/tickers?productType=usdt-futures"
