python3 - <<'P'
import json,urllib.request,time
def g(u): return json.load(urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'Mozilla/5.0'})))
t=g('https://api.bitget.com/api/v2/mix/market/ticker?symbol=BTCUSDT&productType=usdt-futures')['data'][0]; print('BTC',t['markPrice'],time.strftime('%H:%M UTC',time.gmtime()))
now=int(time.time()*1000)
d=g(f'https://www.deribit.com/api/v2/public/get_volatility_index_data?currency=BTC&resolution=3600&start_timestamp={now-4*3600*1000}&end_timestamp={now}')['result']['data']
print('DVOL',[round(x[4],1) for x in d[-4:]])
P
