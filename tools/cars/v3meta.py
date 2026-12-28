"""Write r41/v3meta.lua (G.V3 kit metadata) from the build info JSON files."""
import json
import sys; sys.path.insert(0,'/home/claude/tools'); import gltf,numpy as np
def lamp_centres(glb,dims):
    """centre of the right-hand head lamp and tail lamp (x>0), from the lamp and lens parts of the finished kit"""
    j,b,P=gltf.prims(glb); H=[];T=[]
    for q in P:
        n=q['names'][-1]; cat={'S':1,'Q':3,'O':2}.get(n[0]); cat=n[cat] if cat else ''
        if cat not in 'LJRV' or not cat or not len(q['f']): continue
        t=q['v'][q['f']]; c=t.mean(1); a=np.linalg.norm(np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0]),axis=1)/2; s=c[:,0]>.6
        (H if cat in 'LJ' else T).append(np.c_[c[s],a[s],t[s][:,:,2].min(1),t[s][:,:,2].max(1)])
    out=[]
    for L,front in ((H,True),(T,False)):
        L=np.concatenate(L) if L else np.zeros((0,6))
        if front: L=L[L[:,2]<dims['front']*.55]
        else: L=L[L[:,2]>dims['rear']*.55]
        if not len(L): out.append([dims['width']*.36,dims['height']*.42,dims['front'] if front else dims['rear']]); print('   no lamp',glb,front); continue
        w=L[:,3]; c=(L[:,:3]*w[:,None]).sum(0)/w.sum()
        k=np.abs(L[:,0]-c[0])<.8; out.append([c[0],c[1],np.percentile(L[k,4],8) if front else np.percentile(L[k,5],92)])
    return out
KITS=[('civic_v3','civic'),('e46_v3','bmw_e46gtr'),('challenger_v3','demon'),('porsche911_v3','porsche911'),('gclass_v3','gclass_c'),
      ('wraith_v3','rr_wraith'),('taxi_t3','crownvic_taxi_lod'),('corolla_t3','corolla_lod'),('sprinter_t3','sprinter_lod'),('eurovan_t3','eurovan_lod'),
      ('gourami_t3','gourami_lod'),('gclass_t3','gclass_c_lod'),('police_t3','crownvic_police_lod'),
      ('coupe_v3','sportcoupe'),('iron_v3','ironvale69'),('lt80_t3','fairheaven80_lod'),('sw80_t3','wagon80_lod'),('urban_t3','urban10_lod'),('lb85_t3','lightbody85_lod'),('cq89_t3','conquer89_lod'),
      ('vantor_v3','rrs23'),('kaveria_v3','kaveria'),('regent_v3','ghostk'),('spectra_v3','goblin12'),('aervelto_v3','aervelto'),('serafina_v3','six6c'),('valor_v3','valore'),('torvane_v3','urusk'),('maywald_v3','maywald'),('hai_v3','hai'),('sonder_v3','sonder'),('kaban_v3','kaban'),('suprema_v3','suprema'),
      ('saba_v3','saba95'),('phoenix_v3','phoenix71'),('asti_v3','asti89'),('tozzo_v3','tozzo98'),('kirir_v3','kiri94r'),('rod_v3','rod33'),('canyon_v3','canyon75'),('zhiga_v3','zhiga07'),('alamo_t3','alamo78_lod'),('carter_t3','carter98_lod'),('illinois_t3','illinois90_lod'),('murphy_t3','murphy92_lod'),('kiri_t3','kiri94_lod'),('sialia_t3','sialia68_lod'),('trinity_t3','trinity03_lod'),('negot_t3','negot80_lod'),('chapman_t3','chapman73_lod'),('ace_t3','ace11_lod'),('taxi90_t3','illtaxi90_lod'),('police97_t3','murphy97_lod'),('ambul_t3','shvanamb_lod'),('travel_t3','shvantrav_lod'),('lct_t3','lct95_lod')]
if len(sys.argv)>1: KITS=[tuple(a.split('=')) for a in sys.argv[1:]]   # kit=source ...: only these, put into Geometry.lua in place
def num(x,d=3): return ('%.*f'%(d,x)).rstrip('0').rstrip('.') if d!=3 else '%.3f'%x
out=['G.V3={']
for kit,src in KITS:
    d=json.load(open(f'/home/claude/cars3/{src}_info.json')); v=d['v3']; g=v['grid']
    grid='grid={'+','.join(f"{a}={{{','.join('%.3f'%t for t in g[a])}}}" for a in 'xyz')+'}'
    doors='doors={'+','.join(f"{s}={{x={h['x']},z={h['z']},z1={h['z1']},y0={h['y0']},y1={h['y1']}}}" for s,h in v['doors'].items())+'}'
    ex='exhaust={'+','.join('{'+','.join(str(t) for t in tip)+'}' for tip in d.get('exhaust',[]))+'}'
    dims=f"dims={{front={d['front']},rear={d['rear']},width={d['width']},height={d['height']},axle={d['axle']},rad={d['rad']},track={d['track']}}}"
    st=v.get('steer')
    steer=(',steer={c={'+','.join(str(t) for t in st['c'])+'},n={'+','.join(str(t) for t in st['n'])+'},r='+str(st['r'])+'}') if st else ''
    (hx,hy,hz),(tx,ty,tz)=lamp_centres(f'/home/claude/cars3/{src}_v3.glb',d)
    lamps=f",lamps={{h={{{hx:.2f},{hy:.2f},{hz:.2f}}},t={{{tx:.2f},{ty:.2f},{tz:.2f}}}}}"
    print(kit,lamps)
    out.append(f" {kit}={{{grid},{doors},{ex},{dims}{lamps}{steer}}},")
out.append('}')
if len(sys.argv)>1:
    import re; p='/home/claude/ai-startup-sit/src_r55/Bodies.lua'; g=open(p).read()
    for (kit,_),l in zip(KITS,out[1:-1]):
        m=re.search(r'^ ?%s=\{.*$'%kit,g,re.M); st=re.search(r',steer=\{.*?r=[\d.]+\}',m[0]) if m else None
        tw=re.search(r'twin=-?[\d.]+,',m[0]) if m else None
        if tw: l=l.replace('={','={'+tw[0],1)
        if m: g=g.replace(m[0],l if not st or 'steer=' in l else l[:-2]+st[0]+'},')
        else: k=g.rindex('\n}')+1; g=g[:k]+l+'\n'+g[k:]
    open(p,'w').write(g)
else: open('/home/claude/out_cars/v3meta.lua','w').write('\n'.join(out)+'\n')
print('\n'.join(o[:160] for o in out))
