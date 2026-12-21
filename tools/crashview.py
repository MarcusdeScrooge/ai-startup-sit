import sys,json,numpy as np; sys.path.insert(0,'/home/claude/tools'); import carview,field
name=sys.argv[1]; out=sys.argv[2]; paint=tuple(int(sys.argv[3][i:i+2],16)/255 for i in (0,2,4)) if len(sys.argv)>3 else (.9,.9,.92)
info=json.load(open(f'/home/claude/cars3/{name}_info.json')); g=info['v3']['grid']
xs,ys,zs=[np.array(g[k]) for k in 'xyz']
rest=np.array([(x,y,z) for x in xs for y in ys for z in zs])
dims=dict(W=info['width']/2,front=info['front'],rear=info['rear'],H=info['height'])
dents=[field.dent_from_hit(110,-.3,1,False,'wall',dims)]
disp=field.field(rest,dents,dims,roof=0)
w=field.rotations(disp,(len(xs),len(ys),len(zs)),(xs[1]-xs[0],ys[1]-ys[0],zs[1]-zs[0]))
T,C=carview.load_v3(f'/home/claude/cars3/{name}_v3.glb',paint,disp=disp,grid=g,rot=field.rodrigues(w),hide=('QHD','QBF'))
T2,C2=carview.load_v3(f'/home/claude/cars3/{name}_v3.glb',paint)
import cv2
a=carview.view(T,C,0.5,-0.45); b=carview.view(T,C,-0.3,0.05); c=carview.view(T2,C2,0.6,-0.3); d=carview.view(T2,C2,3.14159,0.35)
cv2.imwrite(out,np.vstack([np.hstack([a,b]),np.hstack([c,d])])[...,::-1])
