"""Street cars borrow a cabin: one scale and one offset so that the donor's dash meets the foot of their own windscreen."""
import sys; sys.path[:0]=['/home/claude/view_cabin']
import bodies, outline
FILE=dict(taxi='crownvic_taxi_lod',corolla='corolla_lod',sprinter='sprinter_lod',eurovan='eurovan_lod',gourami='gourami_lod',police='crownvic_police_lod',lt80='fairheaven80_lod',sw80='wagon80_lod',urban='urban10_lod',lb85='lightbody85_lod',cq89='conquer89_lod',saba='saba95',phoenix='phoenix71',asti='asti89',tozzo='tozzo98',kirir='kiri94r',rod='rod33',canyon='canyon75',zhiga='zhiga07',alamo='alamo78_lod',carter='carter98_lod',illinois='illinois90_lod',murphy='murphy92_lod',kiri='kiri94_lod',sialia='sialia68_lod',trinity='trinity03_lod',negot='negot80_lod',chapman='chapman73_lod',ace='ace11_lod',taxi90='illtaxi90_lod',police97='murphy97_lod',ambul='shvanamb_lod',travel='shvantrav_lod',lct='lct95_lod')
OLD='ironvale'; SMALL='kanzo'; BIG='kaveria'; VAN='vantor'
USE=dict(taxi='rampart',corolla=SMALL,sprinter=VAN,eurovan=VAN,gourami=BIG,police='rampart',lt80=OLD,sw80=OLD,urban=SMALL,lb85=VAN,cq89=VAN,saba='zuffen',phoenix=OLD,asti=SMALL,tozzo=SMALL,kirir='braunhof',rod=OLD,canyon=OLD,zhiga=SMALL,alamo=OLD,carter=BIG,illinois='rampart',murphy=SMALL,kiri=SMALL,sialia=OLD,trinity=BIG,negot=OLD,chapman=OLD,ace=SMALL,taxi90='rampart',police97='rampart',ambul=VAN,travel=VAN,lct=VAN)
IDS=dict(kirir='kiri')   # asset -> Motors id where they differ: street_<id>
HAND=dict(rod=dict(use='ironvale',s=0.95,o=[-0.0, 0.895, 0.838],hide=['OP','SP']),lct=dict(use='vantor',s=1.15,o=[0.0,.35,-.15],hide=['OP','SP','QBFP','QHDP']))   # no windscreen that can be read
def table():
    out=dict(HAND)
    for a,f in FILE.items():
        if a in HAND: continue
        bodies.BODY['st_'+a]=f
        try: O=outline.get('st_'+a)
        except Exception as e: print('no outline',a,repr(e)[:80]); continue
        D=outline.get(USE[a]); s=max(.82,min(1.3,O.ws_hw/D.ws_hw)); y,yd=float(O.ws(0,O.z0)),float(D.ws(0,D.z0)); out[a]=dict(use=USE[a],s=round(s,3),o=[0.0,round(y-s*yd,3),round(float(O.z0-s*D.z0),3)])
    return out
if __name__=='__main__':
    for a,d in table().items(): print(a,d,end='; ')
