O="https://rupanidakshu123-max.github.io"
for u in \
 "https://min-api.cryptocompare.com/data/v2/news/?lang=EN" \
 "https://data-api.coindesk.com/news/v1/article/list?lang=EN&limit=5" \
 "https://api.bitget.com/api/v2/public/annoucements?language=en_US" \
 "https://cointelegraph.com/rss" \
 "https://www.coindesk.com/arc/outboundfeeds/rss/" \
 "https://feeds.content.dowjones.io/public/rss/mw_topstories" \
 "https://www.cnbc.com/id/100003114/device/rss/rss.html" \
 "https://api.rss2json.com/v1/api.json?rss_url=https%3A%2F%2Fcointelegraph.com%2Frss" ; do
  echo "=== $u"
  curl -s -m 15 -D /tmp/h -o /tmp/b -H "Origin: $O" -A "Mozilla/5.0" "$u"; grep -i -E "^HTTP|access-control-allow-origin" /tmp/h | tr -d '\r'; head -c 300 /tmp/b | tr '\n' ' '; echo
done
