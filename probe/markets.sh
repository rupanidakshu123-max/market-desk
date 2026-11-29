O="Origin: https://rupanidakshu123-max.github.io"
feed(){ echo "=== $1"; curl -s -m 20 -D /tmp/h -o /tmp/b -H "$O" -A "Mozilla/5.0" "$2"; grep -i -E "^HTTP|access-control-allow-origin" /tmp/h | tr -d '\r' | sed 's/^/H /'; python3 - "$3" <<'P'
import sys,json,re
t=open('/tmp/b',errors='ignore').read()
if sys.argv[1]=='j':
  try:
    d=json.loads(t); print('S',d.get('status'),d.get('message','')); [print('T',x['pubDate'],'|',x['title'][:110]) for x in d.get('items',[])[:25]]
  except Exception as e: print('ERR',e,t[:200])
else:
  for m in re.findall(r'<item>.*?<title>(?:<!\[CDATA\[)?(.*?)(?:\]\]>)?</title>.*?<pubDate>(.*?)</pubDate>',t,re.S)[:25]: print('T',m[1],'|',m[0][:110])
P
}
R="https://api.rss2json.com/v1/api.json?rss_url="
enc(){ python3 -c "import urllib.parse,sys;print(urllib.parse.quote(sys.argv[1],safe=''))" "$1"; }
feed cnbc-top "https://www.cnbc.com/id/100003114/device/rss/rss.html" x
feed cnbc-20910258 "https://www.cnbc.com/id/20910258/device/rss/rss.html" x
feed cnbc-tech-19854910 "https://www.cnbc.com/id/19854910/device/rss/rss.html" x
feed cnbc-15839069 "https://www.cnbc.com/id/15839069/device/rss/rss.html" x
feed cnbc-10000664 "https://www.cnbc.com/id/10000664/device/rss/rss.html" x
feed mw "https://feeds.content.dowjones.io/public/rss/mw_marketpulse" x
feed ct "$R$(enc https://cointelegraph.com/rss)" j
feed cd "$R$(enc https://www.coindesk.com/arc/outboundfeeds/rss/)" j
feed gn-semis "$R$(enc 'https://news.google.com/rss/search?q=semiconductor+stocks+OR+Nvidia+OR+SOXX+when:1d&hl=en-US&gl=US&ceid=US:en')" j
feed gn-macro "$R$(enc 'https://news.google.com/rss/search?q=Fed+OR+CPI+OR+tariffs+OR+%22stock+market%22+when:1d&hl=en-US&gl=US&ceid=US:en')" j
feed gn-direct "https://news.google.com/rss/search?q=Nvidia+when:1d&hl=en-US&gl=US&ceid=US:en" x
