import sys; sys.path[:0]=['/home/claude/work','/home/claude/work']
import glbv,cv2,numpy as np
def one(k,yaw,pitch,W=640,H=420,keep=None,move=None):
    P,t=glbv.load(f'r97_{k}.glb')
    if keep: P=[p for p in P if p['name'].split('__')[0] in keep]
    for p in P:
        if move and p['name'].split('__')[0] in move: p['T']=p['T']+np.array(move[p['name'].split('__')[0]],float)
        p['c']=[c**(1/2.2) for c in p['c'][:3]]+[1]
    im=glbv.view(P,t,yaw,pitch,W,H); cv2.putText(im,k,(8,18),0,.55,(0,0,200),1,cv2.LINE_AA); return im
if __name__=='__main__':
    up=dict(rim=(0,84,0),led=(0,84,0),ledb=(0,84,0))
    a=[one('wheel',60,12,keep=['legs','rim','led','ledb'],move=up),one('wheel',30,18,keep=['tub','trim','roof','frame','seat']),one('tower',30,10),
       one('tower',30,25,keep=['ring','seat','pad']),one('swing',30,-8,keep=['mast','gold','canA','canB','bulb'],move=dict(canA=(0,40,0),canB=(0,40,0),bulb=(0,40,0))),one('swing',30,10,keep=['chair','chain']),
       one('gate',20,8),one('kiosk',25,12),one('lamp',20,8),one('garland',10,5),one('duck',15,5),one('ring',25,8)]
    cv2.imwrite('/tmp/l.png',np.vstack([np.hstack(a[i:i+3]) for i in range(0,12,3)]))
