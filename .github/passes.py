"""Game passes of NEW YORK: NO RULES (R96). Reads assets/passes.json, creates what is missing (by name), prints the list.
Never prints the key, never deletes, never creates a name twice."""
import json, os, sys, time, uuid, urllib.request, urllib.error
KEY=os.environ['ROBLOX_API_KEY']; U='3589564206'; B=f'https://apis.roblox.com/game-passes/v1/universes/{U}/game-passes'
def call(method,url,fields=None,image=None):
    h={'x-api-key':KEY}; data=None
    if fields is not None:
        b=uuid.uuid4().hex; out=bytearray()
        for k,v in fields.items(): out+=f'--{b}\r\nContent-Disposition: form-data; name="{k}"\r\n\r\n{v}\r\n'.encode()
        if image: out+=f'--{b}\r\nContent-Disposition: form-data; name="imageFile"; filename="{os.path.basename(image)}"\r\nContent-Type: image/png\r\n\r\n'.encode()+open(image,'rb').read()+b'\r\n'
        out+=f'--{b}--\r\n'.encode(); data=bytes(out); h['Content-Type']=f'multipart/form-data; boundary={b}'
    try:
        with urllib.request.urlopen(urllib.request.Request(url,data=data,headers=h,method=method),timeout=60) as r: return r.status,r.read().decode()
    except urllib.error.HTTPError as e: return e.code,e.read().decode()[:600]
def listing():
    out,token=[], ''
    while True:
        s,t=call('GET',B+'/creator?passView=Full&pageSize=50'+(f'&pageToken={token}' if token else ''))
        if s!=200: s,t=call('GET',B+'/creator'+(f'?pageToken={token}' if token else ''))
        if s!=200: print('LIST',s,t); sys.exit(1)
        d=json.loads(t); out+=d.get('gamePasses') or d.get('data') or []; token=d.get('nextPageToken') or ''
        if not token: return out
def show(l):
    for p in l: print('PASS',json.dumps(p,ensure_ascii=False)[:500])
have=listing(); print('HAVE',len(have)); show(have)
want=json.load(open('assets/passes.json'))
if want.get('create'):
    names={p.get('name') for p in have}
    for w in want['passes']:
        if w['name'] in names: print('SKIP',w['name']); continue
        s,t=call('POST',B,dict(name=w['name'],description=w['description'],isForSale='true',price=str(w['price'])),w.get('image'))
        print('CREATE',w['id'],s,t[:400])
        if s not in (200,201): sys.exit(1)
        time.sleep(1)
    time.sleep(4); have=listing(); print('NOW',len(have)); show(have)
