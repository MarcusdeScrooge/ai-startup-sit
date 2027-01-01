"""R174: .tools/bake/BAKE* (tools/shelf/bake.sh) -> assets/shelf.rbxm. The collision shapes of things nobody runs into are cut out of the files:
they were 50 of the 54 MB. usage: python3 tools/shelf/pack.py   (needs .tools/lune, node 22)"""
import struct,os,subprocess,glob,base64,collections,hashlib
R=os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); D=R+'/.tools/bake/'
def node(js,data): return subprocess.run(['node','-e',js],input=data,capture_output=True,check=True).stdout
unz=lambda d:node('process.stdout.write(require("zlib").zstdDecompressSync(require("fs").readFileSync(0)))',d)
def lz4(src):
    o=bytearray();i=0
    while i<len(src):
        t=src[i];i+=1;l=t>>4
        if l==15:
            while True:
                c=src[i];i+=1;l+=c
                if c!=255: break
        o+=src[i:i+l];i+=l
        if i>=len(src): break
        off=src[i]|src[i+1]<<8;i+=2;m=t&15
        if m==15:
            while True:
                c=src[i];i+=1;m+=c
                if c!=255: break
        for _ in range(m+4): o.append(o[-off])
    return bytes(o)
def chunks(b):
    at=32
    while at<len(b):
        name=b[at:at+4]; c,u,_=struct.unpack('<III',b[at+4:at+16]); d=b[at+16:at+16+(c or u)]; at+=16+(c or u)
        if c: d=unz(d) if d[:4]==b'\x28\xb5\x2f\xfd' else lz4(d)
        yield name,d
BLOCK=b'CSGPHS\0\0\0\0BLOCK' # what the engine itself writes for a piece made with CollisionFidelity.Box
def ints(raw,n): # interleaved big-endian bytes
    return [int.from_bytes(bytes(raw[k*n+i] for k in range(4)),'big') for i in range(n)]
def weave(v): return bytes(x.to_bytes(4,'big')[k] for k in range(4) for x in v)
def patch(b):
    head=b[:32]; cs=list(chunks(b)); count={}; fid={}; cut=0
    for n,d in cs:
        if n==b'INST': tid,ln=struct.unpack('<II',d[:8]); count[tid]=struct.unpack('<I',d[9+ln:13+ln])[0]
        if n==b'PROP':
            tid,ln=struct.unpack('<II',d[:8])
            if d[8:8+ln]==b'Locked': fid[tid]=[2 if x else 0 for x in d[9+ln:9+ln+count[tid]]]   # the mark of Stock.bake
    sst=next(d for n,d in cs if n==b'SSTR'); ver,num=struct.unpack('<II',sst[:8]); at=8; strings=[]
    for _ in range(num): h=sst[at:at+16]; l=struct.unpack('<I',sst[at+16:at+20])[0]; strings.append((h,sst[at+20:at+20+l])); at+=20+l
    empty=len(strings); used=set(); new=[]
    for n,d in cs:
        if n==b'PROP':
            tid,ln=struct.unpack('<II',d[:8]); name=d[8:8+ln]; typ=d[8+ln]
            if name==b'Locked': # nothing stays locked
                d=d[:9+ln]+bytes(count[tid])
            if typ==0x1C:
                v=ints(d[9+ln:],count[tid])
                if name==b'PhysicalConfigData' and tid in fid: w=[empty if f==2 else x for x,f in zip(v,fid[tid])]; cut+=sum(1 for f in fid[tid] if f==2); v=w   # 2: Box
                used|=set(v); d=d[:9+ln]+weave(v)
        new.append([n,d])
    order=sorted(used); to={o:i for i,o in enumerate(order)}; strings.append((hashlib.md5(BLOCK).digest(),BLOCK))
    for c in new:
        n,d=c
        if n==b'SSTR': c[1]=struct.pack('<II',ver,len(order))+b''.join(strings[o][0]+struct.pack('<I',len(strings[o][1]))+strings[o][1] for o in order)
        if n==b'PROP':
            ln=struct.unpack('<I',d[4:8])[0]
            if d[8+ln]==0x1C: c[1]=d[:9+ln]+weave([to[x] for x in ints(d[9+ln:],count[struct.unpack('<I',d[:4])[0]])])
    return head+b''.join(n+struct.pack('<III',0,len(d),0)+d for n,d in new),cut
if __name__=='__main__':
    for f in glob.glob(D+'*.rbxm'): os.remove(f)
    n=0
    for f in sorted(glob.glob(D+'BAKE*')):
        s=open(f).read().split(':'); raw=unz(base64.b64decode(s[2])); assert len(raw)==int(s[1]),f
        b,cut=patch(raw); n+=cut; open(f+'.rbxm','wb').write(b)
    print('shapes cut',n); open(R+'/.tools/merge.luau','w').write('''local fs=require("@lune/fs") local rb=require("@lune/roblox") local all,names={},{}
for _,f in ipairs(fs.readDir(".tools/bake")) do if f:match("%.rbxm$") then for _,m in ipairs(rb.deserializeModel(fs.readFile(".tools/bake/"..f))) do assert(not names[m.Name],m.Name.." twice") names[m.Name]=true all[#all+1]=m end end end
table.sort(all,function(a,b) return a.Name<b.Name end) local box=rb.Instance.new("Folder") box.Name="NYDAssets" local n,c=0,{} for _,m in ipairs(all) do m.Parent=box for _,d in ipairs(m:GetDescendants()) do n+=1 c[d.ClassName]=(c[d.ClassName] or 0)+1 end end
fs.writeDir("assets") fs.writeFile("assets/shelf.rbxm",rb.serializeModel({box})) print("models",#all,"things",n) for k,v in pairs(c) do print(k,v) end''')
    print(subprocess.run([R+'/.tools/lune','run','.tools/merge.luau'],cwd=R,capture_output=True,text=True)); print(os.path.getsize(R+'/assets/shelf.rbxm'))
