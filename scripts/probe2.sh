set +e
for c in /_next/static/chunks/5306-a25db81e0588cd5f.js "/_next/static/chunks/app/%5Blocale%5D/page-72cdd9547cfb7176.js"; do curl -s -m 20 "https://findupapp.com$c" -o c.js; echo "== $c $(wc -c < c.js)"; grep -oE '.{0,160}/api/.{0,220}' c.js | head -6; grep -oE '.{0,120}submitApp.{0,200}' c.js | head -3; done
