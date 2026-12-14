set +e
curl -s -m 20 https://appmikke.com/_next/static/chunks/B4AKoLjR.js -o c.js
python3 - <<'PY'
s=open('c.js',encoding='utf-8',errors='ignore').read()
import re
for m in re.finditer(r'\(be,\{',s):
    print('USE', s[max(0,m.start()-700):m.start()+250].replace('\n',' ')); print('----')
for kw in ['確認待ち','掲載内容を編集','編集','詳細']:
    i=s.find(kw)
    if i>=0: print('KW',kw, s[max(0,i-300):i+200].replace('\n',' ')); print('----')
PY
