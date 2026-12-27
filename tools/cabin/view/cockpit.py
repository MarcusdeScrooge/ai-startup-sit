import sys,re,holes,glbv,cv2,numpy as np
S=open('/home/claude/ai-startup-sit/src_r55/CabinData.lua').read()
def eyes():
    d={}
    for m in re.finditer(r'^ (\w+)=\{eye=\{([^}]*)\},hide=\{([^}]*)\},hub=\{([^}]*)\}',S,re.M):d[m[1]]=dict(eye=np.array([float(x) for x in m[2].split(',')]),hide=re.findall(r'"(\w+)"',m[3]),hub=np.array([float(x) for x in m[4].split(',')]))
    return d
OWN=eyes()
ALPHA={'ws':.10,'frit':.97,'banda':.50,'bandb':.40,'bandc':.30,'bandd':.21,'bande':.13,'bandf':.06}
STR={m[1]:dict(use=m[2],s=float(m[3]),o=np.array([float(x) for x in m[4].split(',')]),hide=re.findall(r'"(\w+)"',m[5] or '')) for m in re.finditer(r'(\w+)=\{use="(\w+)",s=([\d.]+),o=\{([^}]*)\}(?:,hide=\{([^}]*)\})?\}',(S[S.index(' street='):] if ' street=' in S else ''))}
def code(n):
    m=re.match(r'^(S)(\w)|^(Q\w\w)(\w)|^(O)[LR](\w)|^(W)[FR][RL](\w)|^(H)(\w)',n);g=[x for x in m.groups() if x];return g[0]+g[1],g[0]
def cab(own,k=1,o=np.zeros(3),guest=False):
    p,t=glbv.load((globals().get('CABDIR') or 'cars')+'/cab_%s.glb'%own)
    W=[x for x in p if x['name'].startswith('W_')];c=np.concatenate([x['T'].reshape(-1,3) for x in W]).mean(0);h=OWN[own]['hub']
    f=np.array([-1,1,-1]) if abs(c[0]-h[0])>abs(-c[0]-h[0]) else np.array([1,1,1])
    out=[]
    for x in p:
        m=re.match(r'^([CWLR])_([a-zA-Z]+)_\w+_([0-9a-f]{6})',x['name'])
        if not m or (guest and m[2]=='script'):continue
        x['T']=x['T']*f*k+o;x['N']=x['N']*f
        col=[int(m[3][i:i+2],16)/255 for i in (0,2,4)]
        if x['tex']<0:x['c']=[c**2.2 for c in col]+[1]
        else:x['c']=[1,1,1,1]
        if m[2]=='paint':x['c']=[.03,.07,.26,1];x['tex']=-1
        if m[2]=='glass':x['c'][3]=.2
        if m[2] in ALPHA:x['c'][3]=ALPHA[m[2]]
        out.append(x)
    return out,t
def scene(car,mode,W=640,H=480,dbl=True,yaw=0,pitch=5):
    parts,tex=holes.prep('cars/%s.glb'%car);key=re.sub(r'^r6\d_|_[tv]3$','',car)
    own={'civic':'kanzo','e46':'braunhof','challenger':'rampart','porsche911':'zuffen','gclass':'gelande','wraith':'sovereign','coupe':'miravo','iron':'ironvale'}.get(key,key)
    if own in OWN and key not in STR: b=dict(use=own,s=1,o=np.zeros(3),hide=OWN[own]['hide'],g=False)
    else: b=dict(STR[key],g=True);b['hide']=b['hide'] or ['OP']
    keep=[]
    for p in parts:
        c,g=code(p['name'])
        if g=='H' or p['cat'] in 'INGEU' or c in b['hide']:continue
        if p['cat'] in 'PLJARV' or g[0]=='Q' or g=='W' or (globals().get('KEEPX') and p['cat'] in KEEPX):keep.append(p)
    ck,ct=cab(b['use'],b['s'],b['o'],b['g'])
    for p in ck:
        if p['tex']>=0:p['tex']+=len(tex)
    eye=OWN[b['use']]['eye']*b['s']+b['o']
    f=H/2/np.tan(np.radians(71/2))
    return holes.view(keep+ck,tex+ct,yaw,pitch,W,H,mode,persp=(eye,f)),b
if __name__=='__main__':
    ims=[]
    for n in sys.argv[2:]:
        a,b=scene(n,2);c,_=scene(n,0);t=np.concatenate([a,c],1);cv2.putText(t,n+' '+b['use'],(6,16),0,.5,(0,0,255),1);ims.append(t)
    while len(ims)%2:ims.append(np.zeros_like(ims[0]))
    r=np.concatenate([np.concatenate(ims[i:i+2],1) for i in range(0,len(ims),2)],0);cv2.imwrite(sys.argv[1],cv2.resize(r,None,fx=.7,fy=.7,interpolation=cv2.INTER_AREA))
