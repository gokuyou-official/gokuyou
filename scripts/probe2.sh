set +e
curl -s -m 20 https://appmikke.com/_next/static/chunks/B4AKoLjR.js -o c.js
grep -oE '.{0,500}\(be,\{.{0,300}' c.js | head -4
echo ----
grep -oE '.{0,200}(掲載内容を編集|編集する|管理する|詳細を開く|status===`pending`|確認待ち).{0,200}' c.js | head -10
