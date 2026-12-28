import numpy as np,cv2,re,sys
H=np.array(list(map(float,open('/home/claude/hills/h.txt').read().split()))).reshape(-1,461); s=open('/home/claude/ai-startup-sit/src_r55/Hills.lua').read()
gz,gx=np.gradient(H,10.,10.); L=np.array([-.5,.75,.45]); L/=np.linalg.norm(L); nn=np.stack([-gx,np.ones_like(H),-gz],-1); nn/=np.linalg.norm(nn,axis=-1,keepdims=True); sh=np.clip((nn*L).sum(-1),0,1); im=np.stack([sh*110+30,sh*150+40,sh*140+40],-1); lev=(np.floor(H/20)!=np.floor(np.roll(H,1,0)/20))|(np.floor(H/20)!=np.floor(np.roll(H,1,1)/20)); im[lev]*=.8; im[H<-6]=(120,90,40); S=4.; im=cv2.resize(im.astype(np.uint8),None,fx=S,fy=S,interpolation=cv2.INTER_CUBIC)
q=lambda x,z:(int((x+2300)/10*S),int((z+4440)/10*S)); K=[tuple(map(float,a)) for a in re.findall(r'\{(-?[\d.]+),(-?[\d.]+),(-?[\d.]+)\}',re.search(r'Hills\.KNOTS=\{(.*)\}',s).group(1)+'}')]
cv2.polylines(im,[np.array([q(a,b) for a,b,_ in K])],False,(60,60,60),9,cv2.LINE_AA); cv2.polylines(im,[np.array([q(a,b) for a,b,_ in K])],False,(80,230,255),1,cv2.LINE_AA)
for i,(a,b,y) in enumerate(K):
    if i%4==0: cv2.putText(im,f'{i}:{y:.0f}',q(a+14,b-10),0,.42,(255,255,255),1,cv2.LINE_AA)
cv2.imwrite('/tmp/hl.png',im[int(440/10*S)-20:int(2500/10*S)])
