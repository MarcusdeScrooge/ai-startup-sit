import json,sys; from fp import *
D=json.load(open('/tmp/place.json')); W,H=470,230
def draw(parts,cols,title,axis=0):
    T=np.concatenate(parts); C=np.concatenate([np.tile(c,(len(t),1)) for c,t in zip(cols,parts)])
    lo,hi=T.reshape(-1,3).min(0),T.reshape(-1,3).max(0); s=min((W-16)/(hi[2]-lo[2]),(H-30)/(hi[1]-lo[1]))
    n=np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0]); n/=np.linalg.norm(n,axis=1,keepdims=True)+1e-12
    sh=.4+.6*np.abs(n@np.array([.7,.62,-.3])); P=np.stack([W/2+(T[:,:,2]-(lo[2]+hi[2])/2)*s,H/2+8-(T[:,:,1]-(lo[1]+hi[1])/2)*s],-1)
    im=np.full((H,W,3),(214,218,222),np.uint8)
    for i in np.argsort(T[:,:,0].mean(1)): cv2.fillConvexPoly(im,np.round(P[i]*16).astype(np.int32),tuple(float(x) for x in np.clip(C[i]*sh[i],0,1)[::-1]*255),cv2.LINE_8,4)
    cv2.putText(im,title,(6,16),0,.5,(0,0,160),1,cv2.LINE_AA); return im
def combo(k,q):
    g=nodes(f'glb/g59_{k}.glb'); parts,cols=[],[]
    for n,t in g:
        if q.get('nomag') and n[0]=='M' or q.get('noscope') and n[0]=='O': continue
        if q.get('stretch') and n[0]=='M':
            top=INFO[k]['magbox'][4]; t=t.copy(); t[:,:,1]=top-(top-t[:,:,1])*q['stretch']
        parts.append(t); cols.append(np.clip(hexc(n)*1.5+.08,0,1))
    a=q.get('at')
    if a:
        for n,t in att(a['id'],(a['x'],a['y'],a['z']),eul(0,0,a['r'])): parts.append(t); cols.append(np.clip(hexc(n)*.8+np.array([.45,.18,.0]),0,1))
    return draw(parts,cols,k+' '+q['id'])
if __name__=='__main__':
    ims=[combo(k,q) for k in sys.argv[2:] for q in D[k]]
    c=4
    while len(ims)%c: ims.append(np.full((H,W,3),255,np.uint8))
    cv2.imwrite(sys.argv[1],np.vstack([np.hstack(ims[i:i+c]) for i in range(0,len(ims),c)]))
