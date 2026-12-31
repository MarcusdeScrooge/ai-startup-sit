import sys,re,json,numpy as np
sys.path.insert(0,'/tmp/see'); import glbv,holes
def load(n):
    parts,tex=glbv.load('/tmp/see/cars/%s.glb'%n,skip=lambda s:False)
    ref=[p for p in parts if p['name']=='REF' or p['name'].startswith('REF')]
    c=ref[0]['T'].reshape(-1,3); return [p for p in parts if not p['name'].startswith('REF')],tex,c.mean(0),np.ptp(c,axis=0)
if __name__=='__main__':
    for n in ['sonder_v3','kyber_v3','taxi_t3','r64_vxr_v3','civic_v3']:
        P,tex,o,s=load(n); A=np.concatenate([p['T'].reshape(-1,3) for p in P]); print(n,'ref',o.round(2),s.round(3),'min',A.min(0).round(2),'max',A.max(0).round(2), sorted({holes.cat(p['name']) for p in P}))
        L=np.concatenate([p['T'].reshape(-1,3) for p in P if holes.cat(p['name'])=='R'] or [np.zeros((1,3))]); print('   tail lamps z',L[:,2].min().round(2),L[:,2].max().round(2))
