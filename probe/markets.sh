python3 - <<'P'
import json,urllib.request,time
B='https://api.bitget.com'
def g(u): return json.load(urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'Mozilla/5.0'})))
print('CUR',g(B+'/api/v2/mix/market/current-fund-rate?symbol=MSTRUSDT&productType=usdt-futures')['data'])
print('HIST',[(time.strftime('%m-%d %H:%M',time.gmtime(int(x['fundingTime'])/1000)),x['fundingRate']) for x in g(B+'/api/v2/mix/market/history-fund-rate?symbol=MSTRUSDT&productType=usdt-futures&pageSize=8')['data']])
t=g(B+'/api/v2/mix/market/ticker?symbol=MSTRUSDT&productType=usdt-futures')['data'][0]; print('TK',t['markPrice'],t['fundingRate'],t.get('bidPr'),t.get('askPr'))
t=g(B+'/api/v2/mix/market/ticker?symbol=BTCUSDT&productType=usdt-futures')['data'][0]; print('BTC',t['markPrice'])
print('NOW',time.strftime('%H:%M',time.gmtime()))
P
