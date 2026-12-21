import re,numpy as np
def by_name(rules,default=None,dropping=('logo','emblem','badge','shadow','invisible')):
    def cls(m,node,p):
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
 'bmw_e46gtr':dict(length=15.3,classify=by_name([(r'TIRE',"T"),(r'brake_disk|caliper|brembo|frenos',"M"),(r'HEADLIGHT',"L"),(r'BRAKELIGHT',"R"),
     (r'glass',"G"),(r'INTERIOR|volante|palanca',"I"),(r'DULLPLASTIC|SPOILER',"K"),(r'Material\.016',"TEX"),(r'BODY',"P"),(r'BASE',"K")],'K'),
     white_as='P',tex_lights=False,waist=2.5),
 'corolla':dict(length=16.0,classify=by_name([(r'^main_paint',"P"),(r'tyre',"T"),(r'leather|dashboard|Steering|fabric|seat|belts|carpet|Material\.020',"I"),
     (r'klosz',"LR"),(r'Material\.004\b',"G"),(r'Material\.005\b|Material\.019',"R"),(r'plastic|Material\.013|Material\.008|Material\.011',"K")],'K'),waist=2.6),
 'gclass_a':dict(length=16.9,classify=by_name([(r'Elastic_Rubber',"T"),(r'silver_rim|rim_black',"M"),(r'jeep__paint',"P"),(r'^grill',None),(r'front|door_handle|handle_button|mirror|Material\.004',"K"),(r'white_emission|blue_emission',"L"),(r'red_emission|back_light|Material\.00[12]',"R")],'K'),waist=3.1),
 'rr_wraith':dict(length=18.6,classify=by_name([(r'^Material ',"P"),(r'Material\.007',"X"),(r'Material\.005',"T"),(r'Material\.011|Material\.002',"G"),
     (r'Material\.009|Material\.010',"R"),(r'Material\.006|Cube\.003',"C"),(r'Material\.00[348]',"K")],'K'),waist=2.8),
 'crownvic_taxi':dict(length=18.2,classify=by_name([(r'main_frame',"TEX"),(r'wheels_and_parts',"WHEELS"),(r'interior',"I"),(r'glass',"G"),(r'plate',"K"),(r'taxi_sign',"X")],'K'),
     paint_rule='sat',waist=2.7),
 'crownvic_police':dict(length=18.2,classify=by_name([(r'main_frame',"TEX"),(r'wheels_and_parts',"WHEELS"),(r'interior',"I"),(r'glass',"G"),(r'plate',"K"),(r'fs_vector',"X")],'K'),
     paint_lum=.45,white_as='X',waist=2.7),
 'sprinter':dict(length=21.0,classify=by_name([(r'Carrosserie|Porte',"TEX"),(r'Interrieur',"I"),(r'^material ',"WHEELS"),(r'Chassis|Autre',"K"),(r'Phare',"LR"),(r'Vitre',"G")],'K'),
     white_as='P',tex_lights=False,waist=3.4),
 'eurovan':dict(length=17.5,classify=by_name([(r'_bo',"TEX"),(r'_wh',"WHEELS"),(r'_tr|_un',"K"),(r'_gl',"G")],'K'),white_as='P',tex_lights=False,waist=3.2),
}
