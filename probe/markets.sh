O="Origin: https://rupanidakshu123-max.github.io"
echo "=== liq REST"; for s in BTCUSDT SOXLUSDT; do curl -s -D /tmp/h -o /tmp/b -H "$O" "https://api.bitget.com/api/v3/market/liquidations?category=USDT-FUTURES&symbol=$s&limit=5"; grep -i "^HTTP\|access-control-allow-origin" /tmp/h | tr -d '\r' | sed 's/^/H /'; head -c 900 /tmp/b | sed 's/^/L /'; echo; done
curl -s "https://api.bitget.com/api/v3/market/liquidations?category=USDT-FUTURES" | head -c 600 | sed 's/^/LALL /'; echo
echo "=== depth REST"; for p in scale0 scale1 scale2 scale3; do curl -s "https://api.bitget.com/api/v2/mix/market/merge-depth?symbol=BTCUSDT&productType=usdt-futures&precision=$p&limit=max" | python3 -c "
import json,sys;d=json.load(sys.stdin);x=d.get('data') or {};a=x.get('asks') or [];b=x.get('bids') or []
print('D','$p',d.get('code'),d.get('msg'),'asks',len(a),'bids',len(b),'range',(b[-1][0] if b else None),'..',(a[-1][0] if a else None),'scale',x.get('scale'),'prec',x.get('precision'),'sample',a[:2])"; done
curl -s -D /tmp/h -o /tmp/b -H "$O" "https://api.bitget.com/api/v2/mix/market/merge-depth?symbol=SOXLUSDT&productType=usdt-futures&precision=scale0&limit=max"; grep -i "access-control-allow-origin" /tmp/h | sed 's/^/H /'; python3 -c "
import json;d=json.load(open('/tmp/b'));x=d.get('data') or {};a=x.get('asks') or [];b=x.get('bids') or [];print('D SOXL',d.get('code'),len(a),len(b),(b[-1][0] if b else None),'..',(a[-1][0] if a else None))"
cat > ws.mjs <<'JS'
const out={};
function probe(url, sub, label, ms){ return new Promise(res=>{ const ws=new WebSocket(url); const seen={};
  ws.onopen=()=>ws.send(JSON.stringify(sub));
  ws.onmessage=e=>{const s=String(e.data);let k='x';try{const m=JSON.parse(s);k=(m.event||m.action||'?')+':'+((m.arg&&(m.arg.channel||m.arg.topic))||'-');}catch(_){k='text'};seen[k]=(seen[k]||0)+1;if(seen[k]<=2)console.log('W',label,k,s.slice(0,900));};
  ws.onerror=e=>console.log('W',label,'ERR',e.message);
  setTimeout(()=>{console.log('W',label,'COUNTS',JSON.stringify(seen));ws.close();res();},ms);});}
await probe('wss://ws.bitget.com/v3/ws/public',{op:'subscribe',args:[{instType:'usdt-futures',topic:'liquidation'}]},'LIQV3',45000);
await probe('wss://ws.bitget.com/v2/ws/public',{op:'subscribe',args:[{instType:'USDT-FUTURES',channel:'books',instId:'BTCUSDT'}]},'BOOKS',6000);
process.exit(0);
JS
node ws.mjs 2>&1 | python3 -c "
import sys,json
for line in sys.stdin:
  if 'BOOKS' in line and 'snapshot' in line:
    try:
      j=json.loads(line.split(' ',3)[3]); d=j['data'][0]; print('W BOOKS snapshot levels asks',len(d['asks']),'bids',len(d['bids']),'range',d['bids'][-1][0],'..',d['asks'][-1][0])
    except Exception as e: print(line[:300])
  else: print(line.rstrip()[:900])"
