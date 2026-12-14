set +e
UA='Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 Mobile/15E148 Safari/604.1'
curl -sL -m 25 -A "$UA" https://appmikke.com/my-apps -o p.html; echo "len $(wc -c < p.html)"
for c in $(grep -oE '/_next/static/chunks/[^"]+\.js|/assets/[^"]+\.js' p.html | sort -u); do curl -s -m 20 "https://appmikke.com$c" -o c.js; python3 - "$c" <<'PY'
import sys,re
s=open('c.js',encoding='utf-8',errors='ignore').read()
hits=[k for k in ['所有確認','トークン','web-ownership','確認待ち','ownership'] if k in s]
if hits:
    print('==',sys.argv[1],hits)
    for k in ['所有確認','web-ownership','確認待ち']:
        for m in list(re.finditer(re.escape(k),s))[:3]:
            print('  ',k,':',s[max(0,m.start()-400):m.start()+200].replace('\n',' '))
PY
done
