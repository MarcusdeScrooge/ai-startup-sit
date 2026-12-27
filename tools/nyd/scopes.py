"""Every name must be declared where it is used (R89). A small reader of blocks: a `local function` that stands lower than its first
call compiles, and fails only when that line runs. usage: python3 tools/nyd/scopes.py [files]"""
import re,sys,glob,os
os.chdir(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
KNOWN=set("""_G game script workspace math string table bit32 utf8 os task coroutine debug buffer vector typeof type tostring tonumber print warn error assert pcall xpcall
select next pairs ipairs setmetatable getmetatable rawget rawset rawequal rawlen unpack require Instance Vector3 Vector2 Vector3int16 Vector2int16 CFrame Color3 UDim UDim2 Enum Ray Rect
Region3 BrickColor NumberRange NumberSequence NumberSequenceKeypoint ColorSequence ColorSequenceKeypoint TweenInfo Random RaycastParams OverlapParams PhysicalProperties PathWaypoint
DateTime Font Content tick time wait spawn delay elapsedTime shared newproxy loadstring getfenv setfenv collectgarbage gcinfo settings plugin Axes Faces CatalogSearchParams SharedTable self""".split())
KW=set("and break do else elseif end false for function if in local nil not or repeat return then true until while".split())
TOK=re.compile(r'--\[(=*)\[.*?\]\1\]|--[^\n]*|\[(=*)\[.*?\]\2\]|"(?:\\.|[^"\\\n])*"|\'(?:\\.|[^\'\\\n])*\'|`(?:\\.|[^`\\])*`|(?P<n>[A-Za-z_]\w*)|(?P<num>0[xX][\da-fA-F_]+|0[bB][01_]+|\d[\d_]*\.?\d*(?:[eE][+-]?\d+)?|\.\d+(?:[eE][+-]?\d+)?)|(?P<s>\.\.\.|\.\.=|\.\.|::|->|==|~=|<=|>=|//=|//|[-+*/%^]=|[^\s\w])',re.S)
def check(f):
    src=open(f).read(); T=[]
    for m in TOK.finditer(src):
        if m['n']: T.append((m['n'],'k' if m['n'] in KW else 'n',m.start()))
        elif m['num']: T.append((m['num'],'0',m.start()))
        elif m['s']: T.append((m['s'],'s',m.start()))
        elif not m[0].startswith('--'):
            T.append(('""','0',m.start()))
            if m[0][0]=='`': # names inside of `{...}` are used too
                for q in re.finditer(r'\{([^}]*)\}',m[0]):
                    T.append(('(','s',m.start()))
                    T+= [(x[0],'k' if x[0] in KW else 'n',m.start()) if re.match(r'[A-Za-z_]',x[0]) else (x[0],'s',m.start()) for x in re.finditer(r'[A-Za-z_]\w*|[^\s\w]',q[1])]; T.append((')','s',m.start()))
    blocks=[('main',set())]; br=[]; bad={}; i=0; loops=[]; n=len(T); after=set()
    val=lambda j:T[j][0] if 0<=j<n else ''
    def names(j): # a list of names up to something else; types are skipped
        o=[]
        while j<n and (T[j][1]=='n' or val(j)=='...'):
            o.append(val(j)); j+=1
            if val(j)==':' : # a type
                d=0; j+=1
                while j<n and not (d==0 and val(j) in (',',')','=','in')):
                    d+=val(j) in '({<' and 1 or 0; d-=val(j) in ')}>' and 1 or 0; j+=1
            if val(j)==',': j+=1
            else: break
        return o,j
    def body(j,own): # from the bracket of the parameters into the block of the function
        o,j=names(j+1); blocks.append(('function',set(o)|own)); br.append('|'); return j+1
    while i<n:
        t,k,at=T[i]
        if k=='k':
            if t=='local':
                if val(i+1)=='function': blocks[-1][1].add(val(i+2)); i=body(i+3,set()); continue
                o,j=names(i+1); 
                # `local x = function ... x() ...`: x is not there yet; everything else is taken as declared at once
                if val(j)=='=' and val(j+1)=='function' and len(o)==1:
                    blocks[-1][1].discard(o[0]) if False else None
                    seen=any(o[0] in b[1] for b in blocks)
                    i=body(j+2,set()) ; blocks[-1]=(blocks[-1][0],blocks[-1][1],o[0] if not seen else None); blocks[-1][1].discard(None); LATE.append((len(blocks),o[0])); continue
                blocks[-1][1].update(o); i=j; continue
            if t=='function':
                j=i+1; own=set()
                if T[j][1]=='n':
                    if val(j+1) not in '.:' : 
                        if not any(val(j) in b[1] for b in blocks): bad.setdefault('function '+val(j),at)
                    elif not any(val(j) in b[1] for b in blocks) and val(j) not in KNOWN: bad.setdefault(val(j),at)
                    while val(j)!='(':
                        if val(j)==':': own={'self'}
                        j+=1
                i=body(j,own); continue
            if t=='for': o,j=names(i+1); loops.append((o,len(br))); i=j; continue
            if t=='while': loops.append(([],len(br)))
            elif t=='do':
                own=set(loops.pop()[0]) if loops and loops[-1][1]==len(br) else set(); blocks.append(('do',own)); br.append('|')
            elif t=='repeat': blocks.append(('repeat',set())); br.append('|')
            elif t=='until': after=blocks.pop()[1]; br.pop()
            elif t=='if':
                p=T[i-1] if i else ('','k'); ex=(p[1]=='s' and p[0] not in (')',']','}',';')) or p[0] in ('return','and','or','not') or (p[0] in ('else','then') and br and br[-1]=='?')
                if ex: br.append('?')
                else: loops.append(('if',len(br)))
            elif t=='then':
                if br and br[-1]=='?': pass
                else: loops.pop(); blocks.append(('if',set())); br.append('|')
            elif t in('else','elseif'):
                if br and br[-1]=='?':
                    if t=='else': br.pop()
                else:
                    blocks.pop(); br.pop()
                    if t=='else': blocks.append(('if',set())); br.append('|')
                    else: loops.append(('if',len(br)))
            elif t=='end':
                b=blocks.pop(); br.pop()
                if LATE and LATE[-1][0]==len(blocks)+1: blocks[-1][1].add(LATE.pop()[1])
            i+=1; continue
        if k=='s':
            if t in '({[': br.append(t)
            elif t in ')}]' and br: br.pop()
            i+=1; continue
        if k=='n':
            p=val(i-1); key=br and br[-1]=='{' and val(i+1)=='=' and p in ('{',',',';')
            if p not in ('.',':') and not key and not any(t in b[1] for b in blocks) and t not in KNOWN and not t=='continue' and t not in after: bad.setdefault(t,at)
            if p==':' and T[i-2][0]==':' : pass
        i+=1
    if len(blocks)!=1 or br: print('SCOPES: the reader lost its way in',f,len(blocks),br[:3])
    return [(w,src.count('\n',0,a)+1) for w,a in bad.items()]
fail=0
for f in sys.argv[1:] or sorted(glob.glob('src_r55/*.lua')):
    if os.path.basename(f)[:-4] in ('geom_v3','showroom','v3meta'): continue
    LATE=[]
    try: r=check(f)
    except IndexError as e: print('SCOPES: cannot read',f,e); fail=1; continue
    if r: fail=1; print('NOT DECLARED HERE in',f,'  '.join('%s:%d'%q for q in r))
sys.exit(fail)
