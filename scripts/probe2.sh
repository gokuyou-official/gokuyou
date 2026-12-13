set +e
check(){ base=$1; key=$2; t=$3; r=$(curl -s -m 20 "$base/rest/v1/$t?select=*&limit=50" -H "apikey: $key" -H "Authorization: Bearer $key"); python3 - "$t" "$r" <<'PY'
import sys,json
t,r=sys.argv[1],sys.argv[2]
try:
  d=json.loads(r)
except Exception: print(t,'NONJSON',r[:120]); sys.exit()
if isinstance(d,list):
  cols=sorted({k for row in d for k in row})
  emails=sum(1 for row in d for v in row.values() if isinstance(v,str) and '@' in v and '.' in v.split('@')[-1])
  print(t,'ROWS_VISIBLE',len(d),'COLS',cols,'EMAIL_LIKE_VALUES',emails)
else: print(t,'DENIED/ERR',str(d)[:160])
PY
}
for t in events kingen_submissions page_views profiles public_steps today_steps records; do check https://fnxzkkzcveujonysoxtp.supabase.co "sb_publishable_DPH-TyxDCj6ynUIyoxdFgg_iNwHsBO8" $t; done
echo ---- yarakashi
for t in records tonight_state push_subscriptions page_views profiles; do check https://vktzbishexpahdmvvwcb.supabase.co "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InZrdHpiaXNoZXhwYWhkbXZ2d2NiIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzgyMjkxODksImV4cCI6MjA5MzgwNTE4OX0.S8gWP0oEd63BYLLqPvmdV0OT9yUpH-locooZsQcVNqs" $t; done
