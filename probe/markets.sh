for u in "https://cdn.cboe.com/api/global/delayed_quotes/quotes/_VIX.json" "https://cdn.cboe.com/api/global/delayed_quotes/quotes/_TNX.json" "https://cdn.cboe.com/api/global/delayed_quotes/charts/historical/_VIX.json"; do
 echo "=== $u"; curl -s -m 15 -D /tmp/h -o /tmp/b -H "Origin: https://rupanidakshu123-max.github.io" -A "Mozilla/5.0" "$u"; grep -i -E "^HTTP|access-control-allow-origin|cache-control" /tmp/h | tr -d '\r' | sed 's/^/H /'; head -c 500 /tmp/b | sed 's/^/B /'; echo
done
