set +e
UA='Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/131.0 Safari/537.36'
echo "===== GFORM"
curl -sL -m 25 -A "$UA" "https://docs.google.com/forms/d/e/1FAIpQLSdP5OjNRauemw5u0edn-i2AEQpmqR88jD40guTDFJVLqvZUbA/viewform" -o g.html
python3 - <<'PY'
import re,json,html
s=open('g.html',encoding='utf-8',errors='ignore').read()
print('login', 'accounts.google.com/ServiceLogin' in s, len(s))
m=re.search(r'FB_PUBLIC_LOAD_DATA_ = (.*?);</script>',s,re.S)
if m:
    d=json.loads(m.group(1))
    for it in d[1][1]:
        try:
            title=it[1]; typ=it[3]; ent=it[4][0][0] if it[4] else None; req=it[4][0][2] if it[4] else None
            opts=[o[0] for o in (it[4][0][1] or [])] if it[4] and it[4][0][1] else []
            print('Q',ent,typ,req,title,'|',(it[2] or '')[:120].replace('\n',' '),'|',opts[:6])
        except Exception as e: print('ERR',e,str(it)[:200])
    print('EMAILCOLLECT', d[1][10] if len(d[1])>10 else None)
PY
echo "===== FINDUP"
curl -sL -m 25 -A "$UA" https://findupapp.com/ja -o f.html
grep -oE '/_next/static/chunks/[^"]+\.js' f.html | sort -u > chunks.txt
wc -l < chunks.txt
for c in $(cat chunks.txt); do curl -s -m 20 "https://findupapp.com$c" | grep -oE '"/api/[a-zA-Z0-9/_-]+"|fetch\("[^"]+"|/api/[a-zA-Z0-9/_-]+' ; done | sort | uniq -c | sort -rn | head -20
grep -oE '"(submit|register|add)[^"]{0,60}"' f.html | sort -u | head
