set +e
UA='Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 Mobile/15E148 Safari/604.1'
for u in https://appmikke.com/developers https://appmikke.com/claim https://appmikke.com/; do curl -sL -m 25 -A "$UA" "$u" -o p.html; grep -oE '/_next/static/chunks/[^"]+\.js|/assets/[^"]+\.js' p.html; done | sort -u > all.txt
wc -l < all.txt
for c in $(cat all.txt); do curl -s -m 20 "https://appmikke.com$c" -o c.js; grep -q '確認用トークン\|トークンを発行\|所有確認' c.js || continue; echo "== $c"; grep -oE '.{0,300}(トークンを発行|所有確認を|確認用トークン|所有確認する).{0,200}' c.js | head -8; done
