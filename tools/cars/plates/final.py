import sys,glob,os,json,numpy as np,cv2
sys.path.insert(0,'/tmp/see'); import holes
from spot import load
from plates import find,plate_tris,depth,S
E=json.load(open('/tmp/see/eold.json')); FIX=json.load(open('/tmp/see/fix.json')) if os.path.exists('/tmp/see/fix.json') else {}
names=sorted({os.path.basename(f)[:-7] for f in glob.glob('/tmp/see/cars/*_[vt]3.glb') if not os.path.basename(f).startswith('cab_')})
kit=lambda a:a+('_v3' if os.path.exists('/tmp/see/cars/%s_v3.glb'%a) else '_t3')
def at(P,side,y,w,h): # the plane of the car round a height: a plate leans as the car does there, and stands clear of what sticks out
    T=np.concatenate([p['T'] for p in P]).astype(float); T=T.copy(); cx=(T[:,:,0].min()+T[:,:,0].max())/2
    if side=='F': T[:,:,2]*=-1
    d,c=depth(T,np.zeros(len(T),np.float32),cx-1.6,cx+1.6,.2,5.2); my=int((y-.2)/S); mx=d.shape[1]//2; ny,nx=int(h/2/S),int(w/2/S); q=d[max(0,my-ny):my+ny+1,mx-nx:mx+nx+1]; yy=(np.arange(max(0,my-ny),max(0,my-ny)+q.shape[0])*S+.2)[:,None]*np.ones((1,q.shape[1]))
    ok=q>q.max()-1.0; A=np.stack([np.ones(ok.sum()),yy[ok]-y],1); s,*_=np.linalg.lstsq(A,q[ok],rcond=None); t=float(np.clip(np.degrees(np.arctan(s[1])),-32,32)); r=q[ok]-(np.tan(np.radians(t))*(yy[ok]-y)); return cx,float(np.percentile(r,97)),t
out={}; todo=[]
for a in names:
    k=kit(a); alt=a+'_t3'; e=E.get(k) or {}; e2=E.get(alt) or {}
    P,tex,o,s=load(k); r={}
    for side in 'RF':
        fx=FIX.get(a,{}).get(side)
        o_=(e.get(side) or e2.get(side) or [None])[0]
        if fx=='none': r[side]=None; continue
        if fx: cx,z,t=at(P,side,fx[0],fx[1],fx[2]); z=z if len(fx)<4 else fx[3]; r[side]=[cx,fx[0],z,t if len(fx)<5 else fx[4],fx[1],fx[2],'fix']
        elif o_: X,Y,z,w,h,t,sd=o_; r[side]=[0.,Y,z,t,w,h,'old']
        else: b,cx,h=find(P,side); r[side]=[cx,b[1],b[2],b[3],1.9,.44,'new %.2f'%b[0]] ; todo.append((a,side,round(b[0],2)))
    out[a]=(k,r)
json.dump(out,open('/tmp/see/final.json','w'))
def sheet(items,path):
    tiles=[]
    for a,side in items:
        k,r=out[a]; Q,tx=holes.prep('/tmp/see/cars/%s.glb'%k); Q=[p for p in Q if not p['name'].startswith('REF')]; v=r[side]
        if v: T,N=plate_tris(v[0],v[1],v[2],v[3],side,v[4],v[5]); Q.append(dict(name='plate',cat='K',T=T.astype(np.float32),N=N.astype(np.float32),U=np.zeros((2,3,2),np.float32),c=[1,.85,.2,1],tex=-1,mat=''))
        im=np.concatenate([holes.view(Q,tx,(0 if side=='R' else 180),6,250,170,0),holes.view(Q,tx,(28 if side=='R' else 208),10,250,170,0)],1); cv2.putText(im,'%s %s %s y%.2f t%.0f'%(a,side,v[6] if v else 'none',v[1] if v else 0,v[3] if v else 0),(3,11),0,.38,(0,0,255),1,cv2.LINE_AA); tiles.append(im)
    while len(tiles)%3: tiles.append(np.full_like(tiles[0],255))
    cv2.imwrite(path,np.concatenate([np.concatenate(tiles[i:i+3],1) for i in range(0,len(tiles),3)],0))
if __name__=='__main__':
    t=[(a,s) for a,s,_ in todo]; print(len(names),len(t)); 
    for i in range(0,len(t),24): sheet(t[i:i+24],'/tmp/see/f%d.png'%(i//24))
    fx=[(a,s) for a,v in FIX.items() for s in v if v[s]!='none']; sheet(fx,'/tmp/see/g0.png')
    old=[(a,s) for a in out for s in 'RF' if out[a][1][s] and out[a][1][s][6]=='old']; sheet(old[:27],'/tmp/see/g1.png'); sheet(old[27:60],'/tmp/see/g2.png')
