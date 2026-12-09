import json, sys, urllib.request, urllib.error
def rpc(url, method, params=None, sid=None, rid=1):
    body = {"jsonrpc":"2.0","id":rid,"method":method}
    if params is not None: body["params"]=params
    req = urllib.request.Request(url, data=json.dumps(body).encode(), method="POST",
        headers={"User-Agent":"Mozilla/5.0 (compatible; gokuyou-mcp/1.0)","Content-Type":"application/json","Accept":"application/json, text/event-stream","MCP-Protocol-Version":"2025-06-18", **({"Mcp-Session-Id":sid} if sid else {})})
    try:
        r = urllib.request.urlopen(req, timeout=60)
    except urllib.error.HTTPError as e:
        print("HTTP", e.code, method, e.read().decode()[:1500]); raise SystemExit(1)
    s = r.headers.get("Mcp-Session-Id") or sid
    raw = r.read().decode()
    if raw.startswith("event:") or "\ndata:" in raw or raw.startswith("data:"):
        raw = "\n".join(l[5:].strip() for l in raw.splitlines() if l.startswith("data:"))
    return s, (json.loads(raw) if raw.strip() else {})
def session(url):
    sid, init = rpc(url, "initialize", {"protocolVersion":"2025-06-18","capabilities":{},"clientInfo":{"name":"gokuyou-actions","version":"1"}})
    try:
        req = urllib.request.Request(url, data=json.dumps({"jsonrpc":"2.0","method":"notifications/initialized"}).encode(), method="POST",
            headers={"User-Agent":"Mozilla/5.0 (compatible; gokuyou-mcp/1.0)","Content-Type":"application/json","Accept":"application/json, text/event-stream", **({"Mcp-Session-Id":sid} if sid else {})})
        urllib.request.urlopen(req, timeout=30).read()
    except Exception as e: print("notify err", e)
    return sid
mode = sys.argv[1]
if mode == "list":
    for url in ["https://appmikke.com/api/mcp", "https://appmikke.com/api/mcp?web=1"]:
        sid = session(url)
        _, res = rpc(url, "tools/list", {}, sid, 2)
        print("=====", url)
        for t in res.get("result",{}).get("tools",[]):
            print("TOOL", t["name"], "::", t.get("description","")[:600])
            print("SCHEMA", json.dumps(t.get("inputSchema",{}), ensure_ascii=False)[:3000])
elif mode == "call":
    url, name, args = sys.argv[2], sys.argv[3], json.loads(sys.argv[4])
    sid = session(url)
    _, res = rpc(url, "tools/call", {"name":name,"arguments":args}, sid, 3)
    print(json.dumps(res, ensure_ascii=False)[:6000])

elif mode == "callfile":
    import base64
    url, name, path = sys.argv[2], sys.argv[3], sys.argv[4]
    args = json.load(open(path, encoding="utf-8"))
    if "screenshot_path" in args:
        args["screenshot_base64"] = base64.b64encode(open(args.pop("screenshot_path"),"rb").read()).decode()
    sid = session(url)
    _, res = rpc(url, "tools/call", {"name":name,"arguments":args}, sid, 3)
    import re, subprocess
    out = json.dumps(res, ensure_ascii=False)
    secrets = sorted(set(re.findall(r'https://appmikke\.com/[^"\\ ]*(?:manage|claim|token)[^"\\ ]*', out)))
    red = out
    for u in secrets: red = red.replace(u, "[REDACTED]")
    red = re.sub(r'(management[^"]*"\s*:\s*")[^"]+', r'\1[REDACTED]', red)
    print(red[:6000])
    m = re.findall(r'"management_url"\s*:\s*"([^"]+)"', out.replace('\\"','"'))
    payload = json.dumps({"management_url": m[:1], "links": secrets[:3]}).encode()[:440]
    enc = subprocess.run(["openssl","pkeyutl","-encrypt","-pubin","-inkey","scripts/appmikke_pub.pem","-pkeyopt","rsa_padding_mode:oaep"], input=payload, capture_output=True).stdout
    import base64; print("ENC", base64.b64encode(enc).decode())
