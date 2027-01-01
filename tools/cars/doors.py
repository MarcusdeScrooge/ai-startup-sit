import sys; sys.argv=['x']; sys.path[:0]=['/home/claude/ai-startup-sit/tools/cars','/home/claude/tools']
import look,gltf,cv2,glob,os,re,numpy as np
M='/home/claude/nydassets/assets/upload/models/'
def rx(a): c,s=np.cos(a),np.sin(a); return np.array([[1,0,0],[0,c,-s],[0,s,c]])
def ry(a): c,s=np.cos(a),np.sin(a); return np.array([[c,0,s],[0,1,0],[-s,0,c]])
def rz(a): c,s=np.cos(a),np.sin(a); return np.array([[c,-s,0],[s,c,0],[0,0,1]])
LIFT={'rivolto','valor','spectra'}; WING={'agerra','bolide','nevara','uno','serafina'}; COACH={'wraith'}; SIDE={'gclass'}
def find(i): return sorted(glob.glob(M+f'r*_{i}_v3.glb'),key=lambda p:(int(''.join(c for c in os.path.basename(p).split('_')[0][1:] if c.isdigit())),p))[-1]
def car(i,paint='15171A',a=1.05,lid=True):
    f=find(i); j,b,P=gltf.prims(f); r,L=look.kit(f,paint); box={}
    k=0; spans=[]
    for p in P:
        n=p['names'][-1]
        if n.startswith('REF') or not len(p['f']): continue
        m=len(p['f']); spans.append((n,k,k+m)); k+=m
        code=('D'+n[1] if n[0]=='O' else n[1:3] if n[0]=='Q' else None)
        if code: v=p['v']; lo,hi=v.min(0),v.max(0); q=box.setdefault(code,[lo.copy(),hi.copy()]); q[0]=np.minimum(q[0],lo); q[1]=np.maximum(q[1],hi)
    assert k==len(r),(k,len(r))
    allp=r['p'].reshape(-1,3); H=allp[:,1].max(); rear=allp[:,2].max()
    for n,s,e in spans:
        code=('D'+n[1] if n[0]=='O' else n[1:3] if n[0]=='Q' else None)
        if code not in box: continue
        lo,hi=box[code]
        if code in('DL','DR'):
            sd=-1 if code=='DL' else 1; x=lo[0] if sd<0 else hi[0]; z0,z1=lo[2],hi[2]
            if i in LIFT: pv=np.array([x,lo[1]+(hi[1]-lo[1])*.42,z0+.25]); R=ry(sd*.07)@rx(-a*.98); off=np.array([sd*.1,0,0])
            elif i in WING: pv=np.array([x*.96,lo[1]+(hi[1]-lo[1])*.72,z0+.3]); R=rx(-a*.80)@rz(sd*a*.42); off=np.array([sd*.15,.1,0])
            elif i in COACH: pv=np.array([x,0,z1]); R=ry(-sd*a); off=0
            else: pv=np.array([x,0,z0]); R=ry(sd*a); off=0
        elif code=='HD' and lid: pv=np.array([0,hi[1]-.05,hi[2]-.1]); R=rx(a*.85); off=0
        elif code=='TK' and lid:
            if i in SIDE: pv=np.array([hi[0],0,hi[2]-.1]); R=ry(a*1.2); off=0
            else: pv=np.array([0,hi[1]-.05,lo[2]+.1]); R=rx(-a*.95); off=0
        else: continue
        q=r['p'][s:e].reshape(-1,3); r['p'][s:e]=((q-pv)@R.T+pv+off).reshape(-1,9); r['n'][s:e]=(r['n'][s:e].reshape(-1,3)@R.T).reshape(-1,9)
    print(i,{k:(v[0].round(2).tolist(),v[1].round(2).tolist()) for k,v in box.items()},'H',round(H,2),'rear',round(rear,2))
    return r,L
inf=dict(axle=9,track=5,rad=2.2,height=8,front=-15,rear=15)
def sheet(ids,out,v='fr',cols=4,W=480,H=290):
    cs=[(i,car(i,look.COL.get(i,'4C6E91')),inf) for i in ids]; cv2.imwrite(out,look.sheet(cs,v,W=W,H=H,cols=cols))
if __name__=='__main__':
    sheet(['rivolto','valor','spectra','agerra','bolide','nevara','uno','serafina'],'/tmp/see.jpg')
