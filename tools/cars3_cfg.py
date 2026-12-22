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
