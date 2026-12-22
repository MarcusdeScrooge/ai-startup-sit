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
