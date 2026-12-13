set +e
UA='Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 Mobile/15E148 Safari/604.1'
for u in https://appmikke.com/claim https://appmikke.com/mypage https://appmikke.com/developers https://appmikke.com/help; do
  curl -sL -m 25 -A "$UA" "$u" -o p.html; echo "===== $u $(wc -c < p.html)"
  for c in $(grep -oE '/_next/static/chunks/[^"]+\.js' p.html | sort -u); do curl -s -m 20 "https://appmikke.com$c" -o c.js; grep -oE '.{0,120}(verif|token|claim|ownership|meta name|appmikke-site|txt).{0,160}' c.js | grep -iE 'api/|meta|verif|token' | head -6; done | sort -u | head -25
  python3 -c "import re,html;s=open('p.html',errors='ignore').read();t=re.sub(r'<script.*?</script>|<style.*?</style>','',s,flags=re.S);t=html.unescape(re.sub(r'<[^>]+>',' ',t));t=re.sub(r'\s+',' ',t);i=t.find('確認');print(t[max(0,i-300):i+900])"
done
