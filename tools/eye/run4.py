import sys; sys.path.insert(0,'/home/claude/eye'); import look as Q,glbs; from look import *
ID={'134032196720694':'prewar','140373718594720':'stone','107190912868467':'curtain','123346765891786':'ribbon','125437472763310':'loft','120324071776049':'grid'}; IX={}
for i,(k,v) in enumerate(ID.items()): tex(3+i,f'/home/claude/eye/fac/r125_f_{v}.png'); IX[k]=3+i
tex(2,'/home/claude/eye/AvenueBays.png')
for i_,f_ in glbs.PIC.items(): tex(i_,f_)
def style(r,cf,s,mat):
    for t in r[9].split('|'):
        k=t.split(':')[1] if t else ''
        if k in IX: return IX[k]
    return 2
A=(look((-.0,.49,.87),2.5,0xFFE9CE,0xA4A6AA,.30,0xD8DADC,0x90A0B8,.25,.22,.56),(.08,.18,.05,.02,(1,.995,.98)))
B=(look((-.33,.45,.80),1.25,0xC8CCD2,0xA8ABB0,.36,0xB4B9BE,0x90A0B8,.31,.0,.97,over=1),(.42,.18,-.02,.02,(.985,1,1.012)))
if __name__=='__main__':
    o=[]
    for v in (1,2):
        cam,T,U,C,M=scene(v,style); c2=list(cam); car(cam,T,U,C,M); load((T,U,C,M)); row=[]
        for w,p in (A,B): world(w); row.append(post(shot(cam,W=1000,H=750,spp=3),*p))
        o.append(np.hstack(row))
    cv2.imwrite('/tmp/eye4.jpg',np.vstack(o),[1,90])
