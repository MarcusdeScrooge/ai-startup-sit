"""R176. HARBOR EXPRESSWAY drawn over the map that exists: python3 highway.py /tmp/landgeo.json TILES_DIR OLD_TAG NEW_TAG OUT_DIR. Writes only the pieces that changed."""
import sys,json,math,os,numpy as np,cv2; from PIL import Image,ImageDraw,ImageFont
J=json.load(open(sys.argv[1])); T,OLD,NEW,O=sys.argv[2:6]; X0,Z0,W,H,NX,NY=-5000,-4800,12400,10400,6,5; N=1024
SEA=(0x52,0x3A,0x17); im=np.zeros((NY*N,NX*N,3),np.uint8); im[:]=SEA
for a in range(NX):
    for b in range(NY):
        f=f'{T}/{OLD}_map_{a+1}{b+1}.png'
        if os.path.exists(f): im[b*N:b*N+N,a*N:a*N+N]=cv2.imread(f)
was=im.copy(); kx,kz=NX*N/W,NY*N/H; px=lambda P:np.round(np.stack([(P[:,0]-X0)*kx,(P[:,1]-Z0)*kz],1)*16).astype(np.int32); bgr=lambda h:(h&255,h>>8&255,h>>16&255)
def line(P,w,c): cv2.polylines(im,[px(P)],False,bgr(c) if isinstance(c,int) else c,max(1,round(w*kx)),cv2.LINE_AA,4)
deck=[w for w in J['paths'] if w.get('deck')]; ring=next(w for w in deck if not w.get('spur')); spurs=[w for w in deck if w.get('spur')]; R=np.array(ring['p'],float)
def off(P,d): return np.stack([P[:,0]-P[:,4]*d,P[:,1]+P[:,3]*d],1)
# its shadow on the water
s=np.zeros(im.shape[:2],np.uint8); cv2.polylines(s,[px(R[:,:2]+[16,22])],False,255,round(112*kx),cv2.LINE_AA,4); [cv2.polylines(s,[px(np.array(w['p'])[:,:2]+[10,14])],False,255,round(40*kx),cv2.LINE_AA,4) for w in spurs]; s=cv2.GaussianBlur(s,(0,0),3).astype(np.float32)/255; im=np.where(s[...,None]>.01,im*(1-.34*s[...,None]),im).astype(np.uint8)
for w in spurs: line(np.array(w['p'])[:,:2],46,0x5C6672)
for w in spurs: line(np.array(w['p'])[:,:2],36,0xB9C2CF)
line(R[:,:2],116,0x7A4A1E); line(R[:,:2],104,0xF0A04E)
line(R[:,:2],8,0x8C5524)
S=np.r_[0,np.cumsum(np.hypot(*np.diff(R[:,:2],axis=0).T))]
for d in (-26,26):
    L=off(R,d)
    for i in range(0,len(L)-3,4): line(L[i:i+3],3.2,0xFBE3C0)
f=ImageFont.truetype('/usr/share/fonts/truetype/google-fonts/ofl/montserrat/Montserrat[wght].ttf',17); f.set_variation_by_axes([800])
for k in range(7): # its name along the road, between the junctions
    i=int((k+.45)/7*len(R)); x,z,_,fx,fz=R[i]; a=math.degrees(math.atan2(-fz,fx)); a=(a+90)%180-90; t='HARBOR  EXPRESSWAY'; b=f.getbbox(t); p=Image.new('L',(b[2]+8,26),0); ImageDraw.Draw(p).text((4,2),t,font=f,fill=255); m=np.array(p.rotate(a,expand=True,resample=Image.BICUBIC)).astype(np.float32)/255
    u,v=int((x-X0)*kx-m.shape[1]/2),int((z-Z0)*kz-m.shape[0]/2); u=max(0,min(im.shape[1]-m.shape[1],u)); v=max(0,min(im.shape[0]-m.shape[0],v)); q=im[v:v+m.shape[0],u:u+m.shape[1]].astype(np.float32); im[v:v+m.shape[0],u:u+m.shape[1]]=(q*(1-m[...,None]*.92)+np.array(bgr(0x3A230E))*m[...,None]*.92).astype(np.uint8)
out=[]
for a in range(NX):
    for b in range(NY):
        q=im[b*N:b*N+N,a*N:a*N+N]
        if np.abs(q.astype(np.int16)-was[b*N:b*N+N,a*N:a*N+N]).max()>6: cv2.imwrite(f'{O}/{NEW}_map_{a+1}{b+1}.png',q); out.append(f'{a+1}{b+1}')
cv2.imwrite(f'{O}/{NEW}_map_all.png',cv2.resize(im,(1024,round(1024*H/W)),interpolation=cv2.INTER_AREA)); cv2.imwrite('/tmp/map176.jpg',cv2.resize(im,(1800,1510),interpolation=cv2.INTER_AREA)); print(len(out),out)
