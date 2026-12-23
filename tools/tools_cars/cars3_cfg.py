import re,numpy as np
def by_name(rules,default=None,dropping=('logo','emblem','badge','shadow','invisible')):
    def cls(m,node,p):
        if m.startswith('NYD_'): return m[4]
        s=(m+' '+node)
        if any(d in s.lower() for d in dropping): return None
        for pat,cat in rules:
            if re.search(pat,s,re.I):
                if cat=='LR': return 'L' if p['v'][:,2].mean()>0 else 'R'   # source nose is +Z
                return cat
        if default=='colour':
            return 'X'
        return default
    return cls
CARS={
 'demon':dict(steer=r'movsteer|int_steer',length=17.9,classify=by_name([(r'light_front|vehiclelights_glow',"L"),(r'light_rear|lights_tail|bump_rear_ok_SUB2',"R"),(r'light_sides|light_ok',"A"),
     (r'^Scene_-_Root',"T"),(r'^shader_niche_gamma|^amdb11|^\.054 ',"M"),(r'^Glass\.012',"G"),
     (r'plastic_int|grey_int_env|^clotch|^interior|^stitch|gauges|^lcd|rpm_lights|red_gauge|WarningLights|^decal|stickers|Glass_int|^\.05[235678] |INT_Plastic|1metal_gray|^black\.004|Material_32|^demon\.|EXT_bulons',"I"),
     (r'^engine',"E"),(r'EXT_Mechanics',"U"),(r'^Chrome|^Mirror',"C"),(r'^Body_Paint',"P")],'K'),waist=2.9,lod_drop=r'^engine|engine_ok'),
 'gclass_c':dict(steer=r'steeringwheel_AMG',length=16.6,classify=by_name([(r'ExtWindows|doorglass|quarterglass',"G"),(r'^Scene_-_Root',"T"),(r'^AMG_wheels',"M"),(r'G-class_glass',"G"),(r'nlightsf20|G-class_foglights',"L"),(r'G-class_taillight',"R"),
     (r'G-class_license_light',"X"),(r'brabus_dash|leather|seat_plastic|speedo|^red_b|^carbon|door_plastic|G900_rocket',"I"),(r'^gt_34',None),(r'gavril|trucks_mechanical|vehicle_generic',"E"),
     (r'G-class_underbody',"U"),(r'AMG_silver|radiator_silver|exhausts_silver',"C"),(r'^bodypaint',"P")],'K'),waist=3.1,exhaust_src=r'^exhausts_silver',lod_drop=r'engbay|engine_v8|vehicle_generic|trucks_mechanical|gavril'),
 'bmw_e46gtr':dict(steer=r'volante',length=15.3,classify=by_name([(r'TIRE',"T"),(r'brake_disk|caliper|brembo|frenos',"M"),(r'HEADLIGHT',"L"),(r'BRAKELIGHT',"R"),
     (r'glass',"G"),(r'INTERIOR|volante|palanca',"I"),(r'DULLPLASTIC|SPOILER|NEGRO|REJA_COFRE|tapa_lat|^Material\.00[345] |^Material\.01[345] |BODY_A\.051',"K"),(r'CHROME|TUBOS_LAT|^Material\.011 ',"C"),(r'^Material\.012 ',"X"),(r'Material\.016',"TEX"),(r'BODY',"P"),(r'BASE',"K")],'K'),
     white_as='P',tex_lights=False,waist=2.5),
 'corolla':dict(length=16.0,classify=by_name([(r'^Material\.011 .*wheels',"T"),(r'^Material\.013 .*wheels',"M"),(r'^klosz .*frontlights',"J"),(r'^main_paint .*frontlights',"L"),(r'^Material\.014 ',"A"),(r'^main_paint',"P"),(r'tyre',"T"),(r'leather|dashboard|Steering|fabric|seat|belts|carpet|Material\.020',"I"),
     (r'klosz',"LR"),(r'Material\.004\b',"G"),(r'Material\.005\b|Material\.019',"R"),(r'plastic|Material\.013|Material\.008|Material\.011',"K")],'K'),waist=2.6),
 'gclass_a':dict(length=16.9,classify=by_name([(r'Elastic_Rubber',"T"),(r'silver_rim|rim_black',"M"),(r'jeep__paint',"P"),(r'^grill',None),(r'^white_emission|^blue_emission',"L"),(r'^red_emission|^back_light|^Material\.00[12] ',"R"),(r'front|door_handle|handle_button|mirror|Material\.004',"K")],'K'),waist=3.1),
 'rr_wraith':dict(length=18.6,classify=by_name([(r'^Material ',"P"),(r'Material\.007',"X"),(r'Material\.005',"T"),(r'Material\.011|Material\.002',"G"),
     (r'Material\.009|Material\.010',"R"),(r'Material\.006|Cube\.003',"C"),(r'Material\.00[348]',"K")],'K'),waist=2.8),
 'crownvic_taxi':dict(length=18.2,classify=by_name([(r'main_frame',"TEX"),(r'wheels_and_parts',"WHEELS"),(r'interior',"I"),(r'glass',"G"),(r'plate',"K"),(r'taxi_sign',"X")],'K'),
     paint_rule='sat',waist=2.7,livery=True),
 'crownvic_police':dict(length=18.2,classify=by_name([(r'plate',"K"),(r'main_frame',"TEX"),(r'wheels_and_parts',"WHEELS"),(r'interior',"I"),(r'glass',"G"),(r'plate',"K"),(r'fs_vector',"X")],'K'),
     paint_lum=.45,white_as='X',waist=2.7,livery=True),
 'sprinter':dict(length=21.0,classify=by_name([(r'Carrosserie|Porte',"TEX"),(r'Interrieur',"I"),(r'^material ',"WHEELS"),(r'Chassis|Autre',"K"),(r'Phare',"LR"),(r'Vitre',"G")],'K'),
     white_as='P',tex_lights=False,waist=3.4,flank=.40,lampbox=[('R',2.35,3.8,1.75,3.3,'r')]),
 'eurovan':dict(length=17.5,classify=by_name([(r'_bo',"TEX"),(r'_wh',"WHEELS"),(r'_tr|_un',"K"),(r'_gl',"G")],'K'),white_as='P',tex_lights=False,waist=3.2,flank=.40,uvcat=[(.247,.912,.4,1.,'R'),(0,.892,.1345,1.,'A'),(.1345,.905,.25,1.,'L'),(.62,.2,.8,.275,'P'),(.957,.683,.985,.703,'P')]),
}
# R51: original fictional cars by DanielZhabotinsky and mmcworks (CC BY 4.0). Nose at +X in the source files.
ROTX=[[0,0,1],[0,1,0],[-1,0,0]]
DZ=[(r'Bodymat',"P"),(r'^\S+_[Bb]ody ',"P"),(r'Tire',"T"),(r'Headlights?_Glass',"L"),(r'Taillights?_Glass',"R"),(r'(Glass|Windshield|glass).*Transperent',"G"),(r'Transperent.*(Glass|Windshield|glass)',"G"),
    (r'Headlights?',"L"),(r'Brakelights?',"R"),(r'Blinkers|blinkers',"A"),(r'Reverse',"X"),(r'Interior|Steering',"I"),(r'_Bottom_|Suspension',"U"),(r'UCB_BOTTOM',"X")]
def dz(length,**k): return dict(dict(steer=r'Steering_Wheel',rot=ROTX,length=length,classify=by_name(DZ,'X',('logo','badge','numberplate','shadow')),waist=2.7,rim_frac=.72,drop_under_skin=False),**k)
CARS.update(fairheaven80=dz(17.2),wagon80=dz(17.2),urban10=dz(15.0,waist=2.9),lightbody85=dz(17.0,waist=3.2),conquer89=dz(18.0,waist=3.1),
 sportcoupe=dict(steer=r'steering-wheel-(rim|frame|center)',length=16.2,classify=by_name([(r'^wheel-brake-disc',"M"),(r'^tire',"T"),(r'^(interior|media) ',"I"),(r'mechanics.*(engine|filters|radiator|damper)',"E"),(r'^mechanics',"U"),
   (r'^Glass_-_Red',"R"),(r'taillight',"R"),(r'headlight-indicator',"A"),(r'headlight',"L"),(r'^Glass_ext',"G"),(r'^mirror ',"C"),(r'^car-body',"TEX")],'K'),
   paint_rule='sat',sat_lum=.12,tex_red=False,white_as='X',tex_lights=False,noflank=True,waist=2.6),
 ironvale69=dict(steer=r'Steering_(rim|inlay)|Wheel_arm|Horn',rot=ROTX,length=16.6,classify=by_name([(r'Spare|Dial\d_text',None),(r'IV_Glass',"G"),(r'IV_Headlens',"L"),(r'IV_Signal',"R"),(r'IV_Roll.*(Tire|Sidewall)',"T"),(r'IV_Roll',"M"),
   (r'IV_Cabin',"I"),(r'IV_Drive.*(Leaf|Drag|Diff|Subframe|rail|Floor|Silencer|Tailpipe|Yoke|Well|Return|Apron|Gearbox|cradle|Tie|Ball|Pumpkin|Brake)',"U"),(r'IV_Drive',"E"),
   (r'bumper|Reveal|reveal|moulding|Mirror|Handle|Lamp_ring|Tail_frame|Rocker_strip|Twin_bezel',"C"),(r'IV_Trim',"X"),(r'Floor_rib|Sill return',"U"),(r'IV_Body',"P")],'K',('logo','emblem','badge','shadow')),
   split_rims=False,drop_under_skin=False,auto_trim=False,waist=2.6),
)

# R52: 22 more fictional cars by DanielZhabotinsky (CC BY 4.0), same material names
def _L(m): return round(17.5*(m/5.1)**.7,1)
CARS.update(alamo78=dz(_L(5.13)),carter98=dz(_L(5.02)),illinois90=dz(_L(5.17)),murphy92=dz(_L(4.95)),kiri94=dz(_L(4.54)),sialia68=dz(_L(4.13)),trinity03=dz(_L(4.43),waist=2.8),
 saba95=dz(_L(4.51),waist=2.3),phoenix71=dz(_L(4.89),waist=2.6),asti89=dz(_L(3.9),waist=2.7),tozzo98=dz(_L(4.41),waist=2.7),kiri94r=dz(_L(4.58),waist=2.6),rod33=dz(_L(4.28),waist=3.1),
 canyon75=dz(_L(4.9),waist=2.8),negot80=dz(_L(5.2)),chapman73=dz(_L(5.4)),ace11=dz(_L(4.0),waist=2.9),shvantrav=dz(18.2,waist=3.5))
_LIV=[(r'Bodymat',"TEX")]+DZ[1:]
def dzl(length,**k): return dict(dz(length,**k),classify=by_name(_LIV,'X',('logo','badge','numberplate','shadow')))
CARS.update(illtaxi90=dzl(_L(5.21),paint_rule='sat',livery=True),murphy97=dzl(_L(5.01),paint_lum=.45,white_as='X',livery=True),shvanamb=dzl(18.6,waist=3.6,white_as='P',livery=True,tex_lights=False),
 lct95=dzl(20.5,waist=3.8,white_as='P',livery=True,tex_lights=False),
 zhiga07=dict(length=15.9,rot=[[1,0,0],[0,1,0],[0,0,1]],classify=by_name([(r'BaseColorCuzov',"P"),(r'^Wheel',"WHEELS"),(r'hrom|zerkalo',"C"),(r'stopari',"R"),(r'povorotniki',"A"),(r'^Fari|^svet',"L"),(r'steclo',"G"),(r'obshivka|indicator|^material',"I"),(r'rezina|plastik',"K")],'K'),waist=2.6,drop_under_skin=False))

# R53: premium cars for the player (all CC BY 4.0, simplified in the simplify workflow)
import numpy as _np
BACKX=[[0,0,-1],[0,1,0],[1,0,0]]   # nose at -X in the source
IDENT=[[1,0,0],[0,1,0],[0,0,1]]    # nose at -Z
def _box(p):
    q=p['v'][p['f']].reshape(-1,3); return q.min(0),q.max(0)
def c_harrow(m,node,p):
    lo,hi=_box(p); c=(lo+hi)/2; m=m.lower()
    if 'badges' in m: return None
    if 'tires' in m: return 'T' if hi[1]<.65 else 'K'
    if 'firenze' in m: return 'P'
    if 'windows' in m: return 'FACE'
    if re.search('taillights|darkred|redmain|reflectors',m): return 'R'
    if 'drls' in m: return 'L'
    if m.endswith('chrometrims1_2'): return 'C'
    if m.endswith('chrometrims1'): return 'C'
    if re.search('rotor|calliper|object_29',m): return 'M'
    return 'K'
def c_kaveria(m,node,p):
    if re.search('label|plate',m+node,re.I) and not m.startswith('Glass'): return None
    if m=='Glass': return 'J' if re.search('light',node,re.I) else 'G'
    for rx,c in ((r'^Tire','T'),(r'^Rim|^Brake','M'),(r'^CarPaint','P'),(r'^Headlights','L'),(r'^TailLight|^Reflector','R'),(r'^Blinker','A'),(r'^ReverseLight','X'),
        (r'^Interior|^Speedo','I'),(r'^ChassisMain','U'),(r'^Airfilter|^Radiator','E'),(r'^ExhaustTip|^Mirror|^Aluminum','C')):
        if re.search(rx,m): return c
    return 'K'
def c_serafina(m,node,p):
    lo,hi=_box(p); c=(lo+hi)/2
    if lo[0]>1.1: return None              # the seat and the wheel shown beside the car
    if 'Circle.007_5' in node or 'Circle.001_1' in node: return None   # round badges
    if m=='tyre': return 'T'
    if m=='paint.001': return 'P'
    if m=='glass': return 'J' if re.search('Plane.009|Plane.037',node) else 'G'
    if m=='emission_white': return 'L'
    if m in ('emission_red','red_reflector'): return 'R'
    if m=='leather': return 'I'
    if m in ('material','red_gloss','brake_d'): return 'M'
    if re.search('Plane.110|Plane.126|Cylinder.00[25]_|Circle.030|Plane.129',node): return 'I'
    if m=='metal' and lo[2]>.95 and hi[0]<.25 and lo[0]>-.3: return 'K'
    if m in ('chrome','metal'): return 'C'
    return 'K'
def f_harrow(m,node,c): return _np.where((c[:,1]<.84)|(c[:,2]>-.55),'J','G')
def c_aervelto(m,node,p):
    if re.search('Soft_compound|Sidewall',m):
        lo,hi=_box(p); return 'T' if hi[1]-lo[1]>.5 else 'U'
    if 'obsidian' in m or 'gasket' in m or 'Cold_silk' in m or 'Turbine' in m:
        lo,hi=_box(p)
        if hi[0]<-1.3 and lo[1]>.40 and hi[1]<.8 and (hi[1]-lo[1])<.32: return None      # dark housing right behind the lamp glass
    for rx,c in ((r'Liquid_titanium','P'),(r'Soft_compound|Sidewall','T'),(r'Carbon_ceramic|Sintered','M'),(r'Smoked_glass|Electrochromic','G'),(r'Closeout_glass','J'),
        (r'Ruby|Garnet','R'),(r'Signal','A'),(r'Photon|Reflector|Ice_blade|Sapphire|Smoked_projector|Cold_silk','L'),(r'Backup','X'),
        (r'suede|Alcantara|wool|stitching|Ceramic_display','I'),(r'Stator|cyan|sheath|Heat_sink|Turned_steel','U'),(r'platinum','C')):
        if re.search(rx,m): return c
    return 'K'
def pal_valore(m,node,px,c):
    r,g,b=px.T; lum=px.mean(1); out=_np.full(len(px),'K',dtype=object)
    if '1315' in m:
        out[:]='G'; out[c[:,0]>1.15]='J'; out[(r>.8)&(g>.5)&(b<.4)]='A'; out[(r>.8)&(g<.35)]='R'; out[(r>.8)&(b>.8)]='J'; out[(r>.2)&(r<.5)&(g<.15)]='R'
        return out
    out[lum<.12]='K'; out[(r>.3)&(g<.12)&(b<.05)]='P'; out[(lum>.25)&(abs(r-b)<.08)]='C'; out[lum>.85]='C'
    out[(r>.4)&(g>.25)&(g<.45)&(b<.3)]='I'; out[(r>.4)&(r<.6)&(g<.25)&(b>.1)]='I'; out[(r>.22)&(r<.3)&(g>.33)]='I'; out[(r>.8)&(g>.55)&(b<.4)]='C'
    out[(lum>.17)&(lum<.24)]='K'
    if '1350' in m: out[out=='P']='I' if 'box156' in node else 'C'
    for ax,cy,rr in ((.92,.27,.28),(-1.01,.29,.29)):
        d=_np.hypot(c[:,0]-ax,c[:,1]-cy); w=(abs(c[:,2])>.42)&(d<rr*1.04)&(out!='P'); out[w]='M'; out[w&(d>rr*.69)&(lum<.3)]='T'
    return out
def pal_torvane(m,node,px,c):
    r,g,b=px.T; lum=px.mean(1); out=_np.full(len(px),'K',dtype=object)
    if 'lights' in node:
        out[:]='L'; out[(r>.8)&(g<.35)]='R'; out[(r>.8)&(g>.35)&(b<.35)]='A'; out[lum<.2]='K'
        return out
    out[(r>.8)&(g>.6)&(b<.35)]='P'; out[(lum>.4)&(lum<.8)&(abs(r-b)<.1)]='C'; out[(r>.4)&(g<.15)]='R'; out[lum>.85]='J'
    return out
CARS.update(
 rrs23=dict(length=17.2,classify=c_harrow,faces=f_harrow,waist=3.2,drop_under_skin=False),
 kaveria=dict(length=17.2,classify=c_kaveria,steer=r'SteeringWheel|Steering',waist=2.6),
 ghostk=dict(length=18.7,classify=by_name([(r'primary_paint',"P"),(r'secondary_paint',"X"),(r'rubber',"T"),(r'rim|^brake_shad',"M"),(r'^int_block',"I"),(r'windshield',"G"),(r'hdlight_inner_chrome|small_light|headlight_beam',"L"),
   (r'tailight|brake_light|tailinght|^ext_light',"R"),(r'extra_light_glass|^light_glass|hdlight_inner_glass',"J"),(r'chrome|mirror',"C")],'K'),waist=2.9,auto_trim=False,lift=(-1,-1,.18)),
 spectra=dict(rot=ROTX,length=18.6,steer=r'Steering',classify=by_name([(r'Paint_Burgundy',"P"),(r'Paint_Silver',"X"),(r'Tire',"T"),(r'Alloy|Caliper|Brake_Disc',"M"),(r'Glass_Automotive',"G"),(r'Taillight|LED_Red',"R"),
   (r'Headlight|LED_White|LightGuide|Lamp_Housing',"L"),(r'Leather|Headliner|Carpet|Wood|Starlight|Speaker|Display|Ambient',"I"),(r'Engine',"E"),(r'Chrome|Aluminium|Mirror|Coachline',"C"),(r'Panel_Inner',"U")],'K'),waist=2.6,auto_trim=False),
 aervelto=dict(rot=BACKX,length=16.9,classify=c_aervelto,waist=2.5,auto_trim=False),
 six6c=dict(length=16.0,classify=c_serafina,waist=2.4,steer=r'Circle\.030_6',under_paint=[r'Plane\.(049|111|003|044)']),
 valore=dict(rot=ROTX,length=15.9,classify=lambda m,n,p:'PAL',palette=pal_valore,waist=2.4),
 urusk=dict(rot=IDENT,length=17.4,classify=lambda m,n,p:'WHEELS' if re.search(r'wheel(00\d)?_wheel/light',n) else 'PAL' if not m.startswith('glass') else 'FACE',faces=lambda m,n,c:_np.where(((c[:,1]<68)&(c[:,2]<-85))|((c[:,1]<78.5)&(c[:,2]>140)),'J','G'),palette=pal_torvane,waist=3.0),
)
