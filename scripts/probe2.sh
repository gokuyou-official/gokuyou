set +e
UA='Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/131.0 Safari/537.36'
curl -sL -m 25 -A "$UA" https://findupapp.com/ja/submit -o s.html; echo "len $(wc -c < s.html)"
python3 -c "import re,html;s=open('s.html',errors='ignore').read();t=re.sub(r'<script.*?</script>|<style.*?</style>','',s,flags=re.S);t=html.unescape(re.sub(r'<[^>]+>',' ',t));print(re.sub(r'\s+',' ',t)[:1200])"
for c in $(grep -oE '/_next/static/chunks/app/[^"]*submit[^"]+\.js' s.html | sort -u); do curl -s -m 20 "https://findupapp.com$c" -o c.js; echo "== $c $(wc -c < c.js)"; grep -oE '.{0,200}(/api/|fetch\().{0,260}' c.js | head -8; grep -oE 'createServerReference\)?\("[0-9a-f]+"' c.js | head; done
