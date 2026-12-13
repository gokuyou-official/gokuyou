set +e
UA='Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/131.0 Safari/537.36'
curl -sL -m 25 -A "$UA" https://findupapp.com/ja -o f.html
for c in $(grep -oE '/_next/static/chunks/[^"]+\.js' f.html | sort -u); do curl -s -m 20 "https://findupapp.com$c" -o c.js; if grep -q 'submitApp\|registerButton' c.js; then echo "== $c"; grep -oE '.{0,200}(fetch|axios|createServerReference|action)\(.{0,200}' c.js | head -8; grep -oE '"[0-9a-f]{40,42}"' c.js | head -5; fi; done
curl -s -m 20 https://findupapp.com/llms.txt | head -40
curl -s -m 20 https://findupapp.com/robots.txt | head -20
