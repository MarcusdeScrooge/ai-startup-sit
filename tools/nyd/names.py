"""Names used like globals that exist nowhere: a forgotten `local max` compiles and fails only when its line runs in the game."""
import re,sys,glob,os
os.chdir(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
OK={"Arms":{"sign"},"Atlas":{"goal"},"Guards":{"S"},"Life":{"back"},"Photo":{"S"}} # declared in a way this simple reader does not see
fail=0
known=set("_G game script workspace math string table bit32 utf8 os task coroutine debug buffer typeof type tostring tonumber print warn error assert pcall xpcall select next pairs ipairs setmetatable getmetatable rawget rawset rawequal rawlen unpack require Instance Vector3 Vector2 CFrame Color3 UDim UDim2 Enum BrickColor Ray Region3 TweenInfo NumberSequence NumberSequenceKeypoint ColorSequence ColorSequenceKeypoint NumberRange Rect RaycastParams OverlapParams Random DateTime PhysicalProperties Font tick time wait spawn delay Content elapsedTime shared settings vector newproxy Axes Faces PathWaypoint CatalogSearchParams SharedTable gcinfo collectgarbage loadstring".split())
TOK=re.compile(r'--\[(=*)\[.*?\]\1\]|--[^\n]*|\[(=*)\[.*?\]\2\]|"(?:\\.|[^"\\\n])*"|\'(?:\\.|[^\'\\\n])*\'|`(?:\\.|[^`\\])*`',re.S)
for f in sorted(glob.glob('src_r55/*.lua')):
    n=os.path.basename(f)[:-4]
    if n in ('geom_v3','showroom','v3meta'): continue
    s=TOK.sub(' "" ',open(f).read())
    decl=set(re.findall(r'\blocal\s+function\s+(\w+)',s))|set(re.findall(r'\bfunction\s+(\w+)\s*\(',s))
    for m in re.finditer(r'\blocal\s+([\w\s,:]+?)(?==|\n|;| in | do|$| local| if| for| return| function|\))',s): decl|=set(re.findall(r'\w+',m[1]))
    for m in re.finditer(r'\bfor\s+([\w\s,]+?)(?:=|\bin\b)',s): decl|=set(re.findall(r'\w+',m[1]))
    for m in re.finditer(r'function\s*[\w.:]*\s*\(([^)]*)\)',s): decl|=set(re.findall(r'\w+',m[1]))
    used=re.findall(r'(?<![\w.:])([A-Za-z_]\w*)\s*(?=[\(\.\[:])',s); kw=set("and break do else elseif end false for function if in local nil not or repeat return then true until while continue self".split())
    bad={u for u in used if u not in decl and u not in known and u not in kw}
    bad-=OK.get(n,set())
    if bad: fail=1; print('UNKNOWN NAMES in',f,sorted(bad))
    # used above the line where the file declares it (then it is a global that is empty): R81, the camera asked for `street`
    first={}
    for m in re.finditer(r'(?m)^local\s+(?:function\s+)?([\w, ]+)',s):
        for w in re.findall(r'\w+',m[1]): first.setdefault(w,m.start())
    early=set()
    for m in re.finditer(r'(?m)^[ \t]+local\s+function\s+(\w+)',s): first.setdefault(m[1],m.start()) # R89: inside a function too (Estate `away`: two calls stood above it)
    for w,at in first.items():
        head=s[:at]
        if re.search(r'\blocal\s+(?:function\s+)?[\w,\s]*\b%s\b|\bfor\s[\w\s,]*\b%s\b|function\s*[\w.:]*\s*\([^)]*\b%s\b[^)]*\)'%(w,w,w),head): continue
        if re.search(r'(?<![\w.:"])%s\s*[\(\.\[:]'%w,head): early.add(w)
    if early: fail=1; print('USED BEFORE ITS LOCAL in',f,sorted(early))
sys.exit(fail)
