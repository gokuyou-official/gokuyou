set +e
curl -s -m 20 https://appmikke.com/_next/static/chunks/B16iYNQY.js -o c.js
python3 - <<'PY'
import re
s=open('c.js',encoding='utf-8',errors='ignore').read()
for k in ['ownership','expanded','verify','トークン']:
    for m in list(re.finditer(k,s))[:4]:
        print('##',k,':',s[max(0,m.start()-350):m.start()+350].replace('\n',' '))
PY
