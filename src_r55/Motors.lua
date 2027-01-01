-- Each cross section specifies station, half-breadth, crown and shoulder.
-- Greenhouse stations specify station, roof altitude and half-breadth.
local M={
    {name="VETRA",title="HONZA",series="CIVETTA 16",kind="1.6 I4 VVT   /   FWD   /   5 MT",color=5,asset="civic",id="kanzo",price=0,top=218,accel=35,grip=.97,slide=1.08,
     red=8400,tone=1.25,gears={58,92,128,166,212},rim=1.01,rad=1.10,track=2.64,axle=4.72,
     belly=.50,accent=0xFFBB32,
     hull={{-8.36,2.61,1.56,1.63},{-7.77,3.32,1.91,2.06},{-6.42,3.69,2.28,2.55},{-4.62,3.73,2.54,2.98},{-3.10,3.55,2.78,2.86},{-1.6,3.47,2.83,2.75},{1.45,3.49,2.9,2.78},{3.47,3.79,3.06,3.12},{4.62,3.84,3.16,3.19},{6.77,3.74,2.97,3.01},{7.78,3.48,2.88,2.89},{8.01,3.14,2.79,2.77}},
     roof={{-3.85,2.59,2.98},{-2.85,3.14,2.81},{-.74,4.14,2.39},{.04,4.28,2.32},{1.59,4.26,2.29},{2.25,4.12,2.33},{4.34,3.43,2.63},{5.11,3.09,2.65}},
     eye=3.55,seat=.91,spokes=5},
    {name="ORBIT",title="BAVARO",series="M-46 GTR",kind="4.0 V8   /   RWD   /   6 SEQ",color=2,asset="e46",id="braunhof",price=45000,top=288,accel=47,grip=1.05,slide=1.02,
     red=8300,tone=1.02,gears={72,118,165,210,252,288},rim=.95,rad=1.077,track=2.648,axle=4.571,
     belly=.48,accent=0xEB3843,
     hull={{-8.35,2.97,2.37,2.25},{-7.93,3.27,2.55,2.46},{-6.6,3.40,2.75,2.78},{-4.74,3.57,2.93,3.02},{-2.92,3.39,3,2.89},{-1.75,3.29,3.07,2.88},{1.68,3.29,3.11,2.93},{3.66,3.53,3.15,3.07},{4.74,3.58,3.15,3.15},{6.54,3.41,3.11,3.08},{7.96,3.31,3.01,2.96},{8.28,3.04,2.9,2.81}},
     roof={{-2.79,2.95,2.99},{-2.14,3.58,2.77},{-.47,4.74,2.44},{.18,4.9,2.41},{2.56,4.86,2.39},{3.14,4.72,2.42},{5.12,3.49,2.74},{5.65,3.11,2.79}},
     eye=3.63,seat=.29,spokes=6},
    {name="LYNX",title="DODRIDGE",series="FURY 62",kind="6.2 V8 SC   /   RWD   /   8 AT",color=4,asset="challenger",id="rampart",price=65000,top=305,accel=53,grip=.96,slide=1.3,
     red=6300,tone=.70,gears={66,108,150,186,224,258,286,305},rim=1.03,rad=1.343,track=2.962,axle=5.257,
     belly=.58,accent=0xD6EA49,
     hull={{-8.88,2.41,2.09,2.02},{-8.52,3.08,2.29,2.28},{-7.23,3.54,2.72,2.69},{-4.98,3.65,3.03,3.09},{-3.12,3.50,3.18,3.04},{-1.5,3.4,3.2,2.95},{2.14,3.39,3.16,2.95},{3.66,3.69,3.19,3.22},{4.98,3.77,3.23,3.28},{6.66,3.61,3.04,3.16},{7.73,3.4,2.95,2.96},{8.08,2.97,2.87,2.79}},
     roof={{-2.54,3.10,2.94},{-1.82,3.69,2.81},{-.06,4.67,2.39},{.80,4.83,2.35},{2.07,4.82,2.33},{2.88,4.62,2.43},{5.09,3.58,2.84},{6.26,3.04,2.84}},
     eye=4.03,seat=1.71,spokes=9},
    {name="NORD",title="PORSTNER",series="CARRO 30",kind="3.0 F6 BITURBO   /   RWD   /   7 DCT",color=6,asset="porsche911",id="zuffen",price=140000,top=322,accel=60,grip=1.12,slide=.96,
     red=7500,tone=1.08,gears={78,128,176,218,262,296,322},rim=1.02,rad=1.22,track=2.69,axle=4.36,
     belly=.45,accent=0xFF7836,
     hull={{-7.87,3.05,3.46,3.4},{-7.42,3.42,3.76,3.66},{-6.51,3.51,3.86,3.85},{-4.86,3.65,3.94,3.92},{-3.28,3.53,4.01,3.94},{-2.15,3.46,4,3.84},{1.94,3.46,4,3.84},{3.37,3.56,4,3.92},{4.86,3.67,4.03,3.94},{6.67,3.52,3.97,3.87},{7.76,3.41,3.9,3.77},{8.06,3.14,3.81,3.71}},
     roof={{-3.12,3.86,3.18},{-2.70,4.6,3.07},{-1.53,6.19,2.93},{-1.1,6.33,2.91},{6.77,6.34,2.92},{7.15,6.23,2.94},{7.74,4.52,3.06},{7.83,3.76,3.11}},
     eye=3.45,seat=1.36,spokes=10}
}
-- New bodies reuse the closest procedural profile as their fallback shape.
local function like(i,t)
    local base=M[i]
    for k,v in pairs(base) do if t[k]==nil then t[k]=v end end
    t.like=base.name
    return t
end
table.insert(M,like(3,{name="GELANDE",title="MERZEN",series="GELÄNDE 63",kind="4.0 V8 BITURBO   /   AWD   /   9 AT",color=7,asset="gclass",id="gelande",price=175000,
    top=240,accel=44,grip=.98,slide=.95,red=6500,tone=.82,gears={44,78,110,140,168,194,214,230,240},rim=1.0,rad=1.465,track=2.723,axle=4.902,belly=.9,eye=4.6,seat=.9,spokes=5,accent=0xC8CDD2}))
table.insert(M,like(3,{name="SOVEREIGN",title="DORRIS-DOYCE",series="SILVER SHADE",kind="6.75 V12   /   RWD   /   8 AT",color=7,asset="wraith",id="sovereign",price=320000,
    top=292,accel=50,grip=1.02,slide=1.0,red=5600,tone=.66,gears={58,96,134,170,204,236,266,292},rim=1.0,rad=1.389,track=2.799,axle=5.501,belly=.62,eye=4.0,seat=1.0,spokes=7,accent=0xE6E9EE}))
table.insert(M,like(2,{name="COUPE",title="MIRAVO",series="GT 38",kind="3.8 V6 BITURBO   /   RWD   /   8 DCT",color=5,asset="coupe",id="miravo",price=95000,
    top=306,accel=55,grip=1.09,slide=1.0,red=7600,tone=.98,gears={62,98,136,174,210,246,280,306},rim=1.0,rad=1.296,track=2.869,axle=5.042,belly=.45,eye=3.7,seat=.4,spokes=5,accent=0xE8542C}))
table.insert(M,like(3,{name="IRON",title="IRONVALE",series="GT 1969",kind="7.0 V8   /   RWD   /   4 MT",color=3,asset="iron",id="ironvale",price=38000,
    top=238,accel=46,grip=.9,slide=1.34,red=6200,tone=.76,gears={74,128,184,238},rim=1.0,rad=1.167,track=2.757,axle=4.884,belly=.55,eye=3.55,seat=.6,spokes=5,accent=0xC87A3C}))
-- R52: eight more, seven by DanielZhabotinsky and the ZHIGAR by tiunov.se
table.insert(M,like(4,{name="SABA",title="SABA",series="V12 ’95",kind="6.0 V12   /   AWD   /   6 MT",color=4,asset="saba",id="saba",price=260000,mass=1580,
    top=328,accel=59,grip=1.13,slide=0.97,red=8200,tone=1.12,gears={66,112,164,216,272,328},rim=1.0,rad=1.236,track=2.805,axle=4.902,belly=.5,eye=3.0,seat=0.2,spokes=5,accent=0xE8B21A}))
table.insert(M,like(3,{name="PHOENIX",title="PHOENIX",series="455 HO",kind="7.5 V8   /   RWD   /   4 MT",color=5,asset="phoenix",id="phoenix",price=56000,mass=1720,
    top=262,accel=49,grip=0.93,slide=1.36,red=5800,tone=0.72,gears={52,89,131,173,217,262},rim=1.0,rad=1.12,track=2.976,axle=4.764,belly=.5,eye=3.5,seat=1.0,spokes=5,accent=0xD41F42}))
table.insert(M,like(2,{name="ASTI",title="ASTI",series="STRADALE HF",kind="2.0 I4 TURBO   /   AWD   /   5 MT",color=5,asset="asti",id="asti",price=42000,mass=1300,
    top=236,accel=47,grip=1.07,slide=1.06,red=7200,tone=1.2,gears={47,80,118,156,196,236},rim=1.0,rad=1.109,track=2.704,axle=4.682,belly=.5,eye=3.9,seat=0.5,spokes=8,accent=0xE8D9C6}))
table.insert(M,like(2,{name="TOZZO",title="TOZZO",series="ALTEA 98",kind="3.0 I6   /   RWD   /   6 MT",color=6,asset="tozzo",id="tozzo",price=34000,mass=1420,
    top=248,accel=43,grip=1.02,slide=1.22,red=7800,tone=1.06,gears={50,84,124,164,206,248},rim=1.0,rad=1.085,track=2.553,axle=4.634,belly=.5,eye=3.7,seat=0.6,spokes=6,accent=0xD9E2D0}))
table.insert(M,like(2,{name="KIRI",title="KIRI",series="RACEMOD",kind="2.2 I4 TURBO   /   FWD   /   6 SEQ",color=2,asset="kirir",id="kiri",price=52000,mass=1240,
    top=272,accel=50,grip=1.1,slide=1.02,red=8600,tone=1.28,gears={54,92,136,180,226,272},rim=1.0,rad=1.111,track=2.793,axle=4.588,belly=.5,eye=3.6,seat=0.6,spokes=8,accent=0x2358C4}))
table.insert(M,like(3,{name="ROD",title="NORWELL",series="HOT ROD 33",kind="5.7 V8   /   RWD   /   3 AT",color=4,asset="rod",id="rod",price=72000,mass=1250,
    top=228,accel=56,grip=0.88,slide=1.42,red=6000,tone=0.74,gears={46,78,114,150,189,228},rim=1.0,rad=1.132,track=2.708,axle=5.276,belly=.5,eye=4.1,seat=1.3,spokes=5,accent=0xE09A12}))
table.insert(M,like(3,{name="CANYON",title="CANYON",series="CUSTOM 75",kind="7.4 V8   /   RWD   /   3 AT",color=3,asset="canyon",id="canyon",price=29000,mass=1980,
    top=214,accel=38,grip=0.86,slide=1.35,red=5400,tone=0.68,gears={43,73,107,141,178,214},rim=1.0,rad=1.214,track=2.526,axle=5.117,belly=.5,eye=4.1,seat=0.8,spokes=5,accent=0x8FD4C4}))
table.insert(M,like(1,{name="ZHIGA",title="ЖИГАРЬ",series="2107 GT",kind="1.7 I4   /   RWD   /   5 MT",color=7,asset="zhiga",id="zhiga",price=7000,mass=1060,
    top=196,accel=34,grip=0.9,slide=1.4,red=6800,tone=1.22,gears={39,67,98,129,163,196},rim=1.0,rad=1.067,track=2.704,axle=4.693,belly=.5,eye=4.0,seat=0.7,spokes=5,accent=0xB8322A}))
-- R53: the cars worth saving for. Classes: 1 the first serious car, 2 sports cars, 3 luxury and big SUVs.
table.insert(M,like(2,{name="KAVERIA",title="KAVERIA",series="GRAN COUPÉ",kind="4.4 V8 BITURBO   /   AWD   /   8 AT",color=2,asset="kaveria",id="kaveria",price=110000,mass=1880,class=1,
    top=305,accel=55,grip=1.08,slide=1.02,red=7000,tone=.88,gears={54,90,130,172,214,250,280,305},rad=1.166,track=2.675,axle=5.005,belly=.42,eye=3.6,seat=.6,spokes=5,accent=0x4F8BD8}))
table.insert(M,like(3,{name="VANTOR",title="GRANGE ROVEN",series="SPORT V8",kind="4.4 V8 BITURBO   /   AWD   /   8 AT",color=11,asset="vantor",id="vantor",price=160000,mass=2430,class=3,
    top=264,accel=46,grip=1.0,slide=.94,red=6600,tone=.8,gears={46,80,116,150,186,216,242,264},rad=1.392,track=3.028,axle=5.249,belly=.85,eye=4.65,seat=.5,spokes=5,accent=0xC8D2C4}))
table.insert(M,like(4,{name="AERVELTO",title="AERVELTO",series="GT8 E",kind="920 Л.С. ЭЛЕКТРО   /   AWD   /   2 СТУПЕНИ",color=6,asset="aervelto",id="aervelto",price=210000,mass=2080,class=2,
    top=314,accel=67,grip=1.14,slide=.94,red=9000,tone=1.5,gears={150,314},rad=1.259,track=2.964,axle=5.091,belly=.42,eye=3.45,seat=.5,spokes=5,accent=0x38C8FF,electric=true}))
table.insert(M,like(3,{name="TORVANE",title="LAMBERTI",series="ORUS S",kind="4.0 V8 BITURBO   /   AWD   /   8 AT",color=4,asset="torvane",id="torvane",price=260000,mass=2190,class=3,
    top=305,accel=57,grip=1.06,slide=.98,red=6900,tone=.9,gears={52,88,128,168,208,244,276,305},rad=1.357,track=2.942,axle=5.136,belly=.7,eye=4.1,seat=.3,spokes=5,accent=0xE8A60C}))
table.insert(M,like(4,{name="VALOR",title="LAMBERTI",series="MIRADA",kind="4.7 V12   /   RWD   /   5 MT",color=5,asset="valor",id="valor",price=290000,mass=1240,class=2,
    top=288,accel=54,grip=1.0,slide=1.26,red=7800,tone=1.1,gears={72,120,172,230,288},rad=1.317,track=2.624,axle=4.432,belly=.42,eye=3.15,seat=1.2,spokes=8,accent=0xB31B1B}))
table.insert(M,like(3,{name="REGENT",title="DORRIS-DOYCE",series="REGENT",kind="6.6 V12 BITURBO   /   RWD   /   8 AT",color=9,asset="regent",id="regent",price=380000,mass=2560,class=3,
    top=268,accel=50,grip=1.02,slide=.98,red=5600,tone=.62,gears={48,82,118,154,188,218,246,268},rad=1.283,track=2.863,axle=5.678,belly=.55,eye=4.05,seat=.8,spokes=7,accent=0xE6E9EE}))
table.insert(M,like(4,{name="SERAFINA",title="SERAFINA",series="6C",kind="6.0 V12   /   RWD   /   7 SEQ",color=11,asset="serafina",id="serafina",price=450000,mass=1390,class=2,
    top=338,accel=71,grip=1.24,slide=.98,red=8900,tone=1.16,gears={82,134,186,232,274,308,338},rad=1.322,track=3.269,axle=5.07,belly=.36,eye=3.2,seat=.2,spokes=5,accent=0x1F9A5A}))
table.insert(M,like(3,{name="SPECTRA",title="ARIVELLE",series="SPECTRA V12",kind="7.0 V12 ГИБРИД   /   AWD   /   9 AT",color=10,asset="spectra",id="spectra",price=520000,mass=1560,class=3,
    top=320,accel=64,grip=1.12,slide=.98,red=8600,tone=1.1,gears={50,84,120,158,196,232,266,296,320},rad=1.316,track=3.192,axle=4.922,belly=.4,eye=3.2,seat=-1.3,spokes=9,accent=0xC9A25A}))
-- R57: executive cars. air = active suspension from the factory (module Works)
table.insert(M,like(3,{name="MAYWALD",title="MERZEN",series="MAYWALD GL 600",kind="4.0 V8 BITURBO   /   AWD   /   9 AT   /   ПРЫГАЕТ",color=7,asset="maywald",id="maywald",price=345000,mass=2785,class=3,air=true,
    top=250,accel=47,grip=1.0,slide=.94,red=6300,tone=.72,gears={44,76,108,140,172,200,226,242,250},rad=1.474,track=2.888,axle=5.494,belly=.85,eye=4.75,seat=-.5,spokes=9,accent=0xE9D3A8}))
table.insert(M,like(3,{name="SONDER",title="MERZEN",series="SONDER 65",kind="6.0 V12 БИТУРБО   /   RWD   /   7 AT",color=6,asset="sonder",id="sonder",price=245000,mass=2250,class=3,
    top=300,accel=57,grip=1.05,slide=1.0,red=6000,tone=.7,gears={56,96,140,186,230,268,300},rad=1.279,track=2.748,axle=5.468,belly=.6,eye=4.0,seat=-.4,spokes=7,accent=0xD9A878}))
table.insert(M,like(4,{name="HAI",title="MERZEN",series="HAI GT 63",kind="4.0 V8 BITURBO   /   AWD   /   9 AT",color=10,asset="hai",id="hai",price=235000,mass=2120,class=2,
    top=315,accel=63,grip=1.13,slide=1.02,red=7000,tone=.86,gears={52,86,122,160,200,238,272,298,315},rad=1.214,track=2.941,axle=5.199,belly=.45,eye=3.8,seat=.6,spokes=5,accent=0xE2604E}))
table.insert(M,like(3,{name="KABAN",title="MERZEN",series="KABAN 600",kind="6.0 V12   /   RWD   /   5 AT",color=7,asset="kaban",id="kaban",price=78000,mass=2190,class=1,
    top=262,accel=46,grip=.95,slide=1.18,red=6000,tone=.68,gears={62,108,158,212,262},rad=1.246,track=2.726,axle=5.507,belly=.55,eye=3.95,seat=.1,spokes=5,accent=0xB9BDC3}))
table.insert(M,like(2,{name="SUPREMA",title="TOYAMA",series="SUPREMA 3.0",kind="3.0 I6 TURBO   /   RWD   /   8 AT",color=4,asset="suprema",id="suprema",price=86000,mass=1540,class=1,
    top=282,accel=54,grip=1.08,slide=1.12,red=7000,tone=1.02,gears={54,88,126,166,206,242,266,282},rad=1.135,track=2.636,axle=4.454,belly=.42,eye=3.4,seat=1.0,spokes=10,accent=0xE8C21E}))
-- R63: licensed external bodies with original cabins and semantic damage panels.
table.insert(M,like(4,{name="SIROCCO",title="LAMBERTI",series="SIROCCO 610",kind="5.2 V10   /   AWD   /   7 DCT",color=4,asset="r63_sirocco",id="r63_sirocco",price=310000,mass=1422,class=2,sourceCabin=true,sourceAssetId=85508825399474,sourceMeshes=55,sourceParts={"QBFL01_c4c2c2","QBFL02_636d6e","QBFJ01_727a80","QBRV02_72787e","QBFK02_ffffff","QBRK02_ffffff"},
    workshop={upholstery=true,cabintrim=true,rim=true,caliper=true,aerotrim=true,hood=true,boot=true},
    top=325,accel=70,grip=1.19,slide=.93,red=8500,tone=1.15,gears={62,105,154,199,244,286,325},rad=1.260,track=2.910,axle=4.669,belly=.40,eye=3.15,seat=-0.5,spokes=5,accent=0xE2B02B}))
table.insert(M,like(4,{name="VELARO",title="SERAFINA",series="VELARO SPIDER",kind="4.5 V8   /   RWD   /   7 DCT",color=5,asset="r63_velaro",id="r63_velaro",price=280000,mass=1535,class=2,sourceCabin=true,sourceAssetId=94910244188112,sourceMeshes=61,sourceParts={"QHDX01_ffffff"},
    workshop={upholstery=true,cabintrim=true,rim=true,caliper=true,aerotrim=true,hood=true,boot=true},
    top=320,accel=65,grip=1.13,slide=1.04,red=9000,tone=1.18,gears={60,104,151,195,239,281,320},rad=1.277,track=2.945,axle=4.726,belly=.40,eye=3.25,seat=-0.45,spokes=5,accent=0xE2C8AC}))
local class={ironvale=1,braunhof=1,rampart=1,miravo=1,zuffen=2,gelande=3,sovereign=3}
for _,m in ipairs(M) do m.class=m.class or class[m.id] end
-- R53: these eight are ordinary street traffic now: they can be stolen and sold, not bought.
for _,m in ipairs(M) do
    local pay=({saba=16500,phoenix=6200,asti=5200,tozzo=4300,kiri=5800,rod=8400,canyon=3900,zhiga=1500})[m.id]
    if pay then m.street,m.steal,m.hidden,m.fence=true,true,true,pay m.id="street_"..m.id m.kind=m.kind end
end
for k,m in pairs({VETRA=1160,ORBIT=1290,LYNX=1940,NORD=1520,GELANDE=2490,SOVEREIGN=2440,COUPE=1560,IRON=1680}) do for _,s in ipairs(M) do if s.name==k then s.mass=m end end end
-- Street cars you can only take by force (hidden from the garage and the showroom).
local street={
    {"CAB","CROWN","CAB 46",0xF2B30C,"taxi",2.791,4.979,1.164,210,30},
    {"SEDAN","TOYAMA","LUMEN 1.8",0x9AA3AB,"corolla",2.63,4.681,1.138,200,28},
    {"VAN","MERZEN","CARGO 3.5",0xDDE1E4,"sprinter",2.561,5.574,1.13,165,22},
    {"BOX","HOLDT","DELIVERY 2.4",0xB79A64,"eurovan",2.939,5.467,1.283,150,20},
    {"SALOON","GOURAMI","EXECUTIVE",0x2A2F38,"gourami",2.682,5.148,1.194,250,38},
    {"PATROL","CROWN","INTERCEPTOR",0x101214,"police",2.747,4.901,1.146,240,40},
    -- R51: original designs by DanielZhabotinsky
    {"LT80","FAIRHEAVEN","LT 80",0x5E1A22,"lt80",2.513,4.56,1.043,185,26},
    {"SW80","FAIRHEAVEN","WAGON 84",0x2F4A45,"sw80",2.513,4.56,1.042,178,24},
    {"URBAN","URBAN","TEN 2.0",0xC8641C,"urban",2.503,4.667,1.139,195,29},
    {"LB85","LIGHTBODY","4X4 85",0x22303C,"lb85",2.692,5.005,1.203,170,27},
    {"CQ89","CONQUER","PICKUP 89",0xC9C4B4,"cq89",2.403,5.135,1.195,176,26},
    -- R52: track, axle, wheel radius, top speed, acceleration, what the fence pays, mass
    {"CAB90","CROWN","CAB 90",0xF2B30C,"taxi90",2.635,4.875,1.09,205,29,2400,1750},
    {"ALAMO","EL ALAMO","PICKUP 78",0x20242C,"alamo",2.648,5.021,1.096,206,33,4600,1700},
    {"CARTER","CARTER","STS 98",0x3A3F48,"carter",2.676,4.834,1.15,232,35,5200,1780},
    {"ILLINOIS","ILLINOIS","LX 90",0x6E7A84,"illinois",2.653,4.892,1.103,208,30,2800,1720},
    {"MURPHY","MURPHY","SEDAN 92",0x53616E,"murphy",2.592,4.77,1.066,204,30,2700,1500},
    {"KIRIS","KIRI","SEDAN 94",0x1F5F6E,"kiri",2.553,4.582,1.051,206,31,2900,1250},
    {"SIALIA","SIALIA","WAGON 68",0xB5302C,"sialia",2.224,4.395,0.999,172,26,6400,1080},
    {"TRINITY","TRINITY","V-SPORT 03",0xAEB9C2,"trinity",2.543,4.74,1.087,252,40,7200,1650},
    {"NEGOT","NEGOTIATOR","ROYAL 80",0x1E5A3C,"negot",2.686,4.747,1.108,188,27,3400,1700},
    {"CHAPMAN","CHAPMAN","EIGHT 73",0x7A3A2C,"chapman",2.525,4.861,1.052,196,30,4200,1900},
    {"ACE","ACE","CITY 11",0xE8B62A,"ace",2.711,4.63,1.146,186,28,3100,1120},
    {"AMBUL","SHVAN","AMBULANCE",0xF4F4F0,"ambul",3.067,5.808,1.297,188,28,8800,2600},
    {"TRAVEL","SHVAN","TRAVELLER 92",0xA82C30,"travel",3.0,5.504,1.229,182,26,3900,2300},
    {"LCT","LCT 3000","BOX TRUCK",0xECECE8,"lct",3.075,5.686,1.215,150,20,5600,3900},
    {"POLICE","MURPHY","INTERCEPTOR",0x101214,"police97",2.626,4.816,1.065,262,45,9500,1750},
}
for _,c in ipairs(street) do
    local top=c[9]
    local gears={}
    for j,f in ipairs({.2,.36,.52,.68,.84,1}) do gears[j]=math.floor(top*f) end
    table.insert(M,like(2,{name=c[1],title=c[2],series=c[3],mass=c[12] or ({VAN=2600,BOX=2300,LB85=1900,CQ89=1850,SW80=1650,CAB=1840,PATROL=1900,SALOON=1760,SEDAN=1240,LT80=1480,URBAN=1190})[c[1]] or 1600,kind="МАШИНА С УЛИЦЫ",
        street=true,steal=true,fence=c[11] or ({CAB=2300,SEDAN=2600,VAN=3800,BOX=3600,SALOON=6200,PATROL=8800,LT80=3300,SW80=3900,URBAN=3500,LB85=4900,CQ89=4100})[c[1]],color=1,paint=c[4],asset=c[5],id="street_"..c[5],price=9000,hidden=true,
        top=top,accel=c[10],grip=.95,slide=1.05,red=6000,tone=.9,gears=gears,rad=c[8],track=c[6],axle=c[7],belly=.6,eye=4.1,seat=.9}))
end
for _,m in ipairs(M) do if m.street then m.price=0 end end
for _,m in ipairs(M) do if not m.street and (m.price or 0)>=20000 and (m.price or 0)<110000 then m.steal=true end end -- what the fence may order from the street
-- R64 auction edition: same approved source shape and dynamics, distinct collectable ID/stock finish.
-- Append only, never shift old street-car/remote numeric indices. Not an ordinary priced dealer or stolen lot.
do
    local function clone(t) local c={} for k,v in pairs(t) do c[k]=type(v)=="table" and clone(v) or v end return c end
    for _,m in ipairs(M) do if m.id=="r63_velaro" then
        local e=clone(m)
        e.id="r64_velaro_notte" e.name="VELARO NOTTE" e.series="VELARO SPIDER NOTTE" e.color=11 e.price=290000
        e.auctionOnly=true e.hidden=false e.steal=false e.street=false
        table.insert(M,e) break
    end end
end
-- R64: new genuine source megacar. Append after all existing stable remote/dealer indexes.
table.insert(M,like(4,{name="VXR",title="VALLSTEN",series="VXR",kind="5.0 V8 BITURBO   /   RWD   /   7 DCT",color=5,asset="r64_vxr",id="r64_vxr",price=820000,mass=1360,class=2,sourceCabin=true,fixedLivery=true,sourceMeshes=53,steal=false,
    workshop={upholstery=true,cabintrim=true,rim=true,caliper=true,aerotrim=false,hood=false,boot=false},
    top=380,accel=76,grip=1.20,slide=.97,red=8250,tone=1.13,gears={65,112,166,220,272,326,380},rad=1.196,track=3.054,axle=4.758,belly=.35,eye=3.34,seat=.25,spokes=5,accent=0xE2B02B}))
-- R83: what the police drive and one can take from them. Append only. police: light bar, siren, white doors where the body has paint.
for _,m in ipairs(M) do if m.id=="street_police" or m.id=="street_police97" then m.police=true end end
for _,q in ipairs({{id="street_gpolice",title="MERZEN",series="POLICE 63",paint=0x15181F,fence=16500,doors=true},{id="street_garmy",title="MERZEN",series="ARMY 63",paint=0x4B5238,fence=18000,army=true}}) do
    q.name="GELANDE" q.kind="МАШИНА С УЛИЦЫ" q.cabin="gelande" q.police=true q.street=true q.hidden=true q.steal=false q.price=0 q.color=1 q.asset="gclass"
    for i,m in ipairs(M) do if m.id=="gelande" then for k,v in pairs(m) do if q[k]==nil then q[k]=v end end end end
    q.class=nil
    table.insert(M,q)
end
-- R88: old cheap cars of the yard UNCLE MO (class 4), the first steps of the price ladder. Bodies are people's own free models (CREDITS.md),
-- the makers are ours. They also drive in the streets. Append only.
do
    local list={
        -- id, base profile, title, series, engine, colour, price, mass, top, accel, grip, slide, red, tone, gears, rad, track, axle, belly, eye, seat, spokes, accent
        {"puck",1,"VOLKEN","PUCK GT 1.8","1.8 I4   /   FWD   /   5 MT",1,9000,980,198,37,.96,1.1,6600,1.16,{42,72,106,142,198},1.103,2.537,4.491,.5,3.9,.7,8,0xB3261E},
        {"kasten",3,"NORDVALL","KASTEN 24","2.3 I4   /   RWD   /   4 MT",12,11500,1290,186,34,.93,1.24,5800,.92,{44,82,128,186},1.138,2.454,4.726,.55,4.1,.7,8,0x5E8A6A},
        {"stamm",3,"MERZEN","STAMM 230","2.3 I4   /   RWD   /   4 MT",10,13500,1360,184,34,.92,1.22,5400,.88,{42,80,126,184},1.135,2.538,5.046,.55,4.0,.7,8,0xC9B48A},
        {"lord",3,"MERZEN","LORD 320","3.2 I6   /   RWD   /   5 AT",6,16500,1480,232,42,.98,1.12,6400,.9,{52,92,138,186,232},1.139,2.781,4.92,.5,3.9,.6,5,0xA08C6C},
        {"treff",2,"BAVARO","TREFF 46","2.8 I6   /   RWD   /   5 MT",2,18500,1430,236,43,1.01,1.14,6700,1.0,{48,82,124,176,236},1.189,2.775,5.0,.48,3.8,.6,5,0x5C8AC8},
        {"funfer",2,"BAVARO","FUNFER 34","3.4 I6   /   RWD   /   5 MT",11,21000,1560,242,45,1.0,1.16,6500,.95,{50,86,130,184,242},1.168,2.694,5.031,.48,3.8,.6,10,0x8E867A},
        {"sek",3,"MERZEN","SEK 560","5.6 V8   /   RWD   /   4 AT",7,23500,1750,246,45,.97,1.18,5600,.76,{64,118,180,246},1.191,2.646,5.062,.5,3.9,.6,5,0xB08C4C},
        {"evo30",2,"BAVARO","EVO 30 SPORT","2.5 I4   /   RWD   /   5 MT",5,26000,1200,248,48,1.06,1.2,7400,1.1,{54,92,138,190,248},1.102,2.596,4.63,.48,3.7,.6,8,0xC8362E},
    }
    for _,q in ipairs(list) do
        table.insert(M,like(q[2],{name=string.upper(q[1]),title=q[3],series=q[4],kind=q[5],color=q[6],asset=q[1],id=q[1],price=q[7],mass=q[8],class=4,
            top=q[9],accel=q[10],grip=q[11],slide=q[12],red=q[13],tone=q[14],gears=q[15],rad=q[16],track=q[17],axle=q[18],rim=1,belly=q[19],eye=q[20],seat=q[21],spokes=q[22],accent=q[23],steal=q[7]>=20000}))
    end
end
-- R89: the armoured car of the squad and of the army, the carrier with its gun. armour: the share of a blow that gets through
for _,q in ipairs({
    {id="street_swat",title="S.W.A.T.",series="BASTION",paint=0x15181D,fence=21000,asset="bastion",squad="swat",police=true,mass=5600,armour=.35},
    {id="street_bastion",title="ARMY",series="BASTION",paint=0x4B5238,fence=22000,asset="bastion",squad="army",police=true,mass=5600,armour=.35},
    {id="street_btr",title="ARMY",series="CARRIER 8X8",paint=0x4C5338,fence=26000,asset="btr",cannon=true,hatch=true,squad="army",police=true,mass=12800,armour=.18},
}) do
    local big=q.asset=="btr"
    for k,v in pairs({name=big and "CARRIER" or "BASTION",kind="МАШИНА С УЛИЦЫ",street=true,hidden=true,steal=false,price=0,color=1,top=big and 128 or 178,accel=big and 22 or 30,grip=.96,slide=.9,red=big and 3200 or 3900,tone=.62,
        gears=big and {24,44,66,88,108,128} or {30,58,88,118,150,178},rad=big and 1.789 or 1.999,track=big and 3.761 or 3.25,axle=big and 6.904 or 6.352,belly=1.2,eye=big and 8.1 or 7.2,seat=big and -5.6 or -1.4,spokes=5,accent=0x8E938A}) do if q[k]==nil then q[k]=v end end
    table.insert(M,like(3,q))
end
-- R91: the special collection (module Perks): only for Robux, never in a hall for dollars, never on the market. robux: the key in Perks.ITEMS
for _,q in ipairs({
    {3,{name="ZEPHYR",title="BORVEAU",series="ZEPHYR X1",kind="8.0 W16   /   AWD   /   7 DCT",robux="bolide",color=4,asset="bolide",id="r91_bolide",price=2900000,mass=1240,class=2,cabin="bolide",
        top=468,accel=92,grip=1.34,slide=.92,red=7300,tone=.86,gears={82,142,208,278,348,410,468},rad=1.278,track=2.848,axle=5.002,belly=.3,eye=3.2,seat=.1,spokes=5,accent=0xC9A24A}},
    {3,{name="FORTRESS",title="BASTION",series="FORTRESS",kind="6.6 V8 ДИЗЕЛЬ   /   AWD   /   10 AT",robux="fortress",color=2,cabin="bastion",asset="bastion",id="r91_fortress",price=1400000,mass=4900,class=3,armour=.35,
        top=214,accel=40,grip=1.0,slide=.9,red=4200,tone=.62,gears={32,62,94,128,170,214},rad=1.999,track=3.25,axle=6.352,belly=1.2,eye=7.2,seat=-1.4,spokes=5,accent=0x8E938A}},
    {3,{name="KICKER",title="GARAGE 9",series="KICKER",kind="МАШИНА-ТРАМПЛИН   /   RWD",robux="ramp",color=5,asset="ramp",id="r91_ramp",price=900000,mass=2300,class=2,ramp=true,hatch=true,open=true,
        top=286,accel=62,grip=1.16,slide=1.05,red=7000,tone=1.05,gears={56,98,146,194,240,286},rad=1.084,track=2.792,axle=5.29,belly=.3,eye=3.4,seat=2.4,spokes=8,accent=0x2A2C30}},
}) do local e=q[2] e.auctionOnly=true e.hidden=false e.steal=false e.rim=1 table.insert(M,like(q[1],e)) end
-- R101: seven cars of seven kinds, by people who gave their models away (CREDITS.md); the makers are ours. Append only.
-- twin: how far in front of the last axle one more pair of wheels turns (Geometry reads it from the measures of the body)
do
    local list={
        -- id, base profile, title, series, engine, colour, price, class, mass, top, accel, grip, slide, red, tone, gears, rad, track, axle, belly, eye, seat, spokes, accent, more
        {"haul85",3,"TOYAMA","HAUL 85 4X4","2.4 I4   /   4X4   /   5 MT   /   ЛИФТ",3,24000,1,1720,186,40,.97,1.02,5600,.9,{38,68,104,146,186},1.231,2.755,5.123,1.3,4.95,-.2,8,0xB8322A},
        {"carib",3,"PALLARD","CARIB 55","5.8 V8   /   RWD   /   2 AT   /   КАБРИОЛЕТ",10,98000,1,2150,218,44,.9,1.22,4800,.74,{96,218},1.329,2.655,5.405,.6,4.25,0,5,0x3E8EB8,{open=true}},
        {"skyr",2,"NISSARO","SKYLANE 34","2.6 I6 БИТУРБО   /   AWD   /   6 MT",6,125000,1,1540,304,59,1.16,1.02,8000,1.08,{58,98,146,196,250,304},1.142,2.528,4.742,.42,3.85,.6,6,0x4C86E8},
        {"bars",3,"БАРС","4X4 БРОНЯ","4.4 I6 ДИЗЕЛЬ   /   4X4   /   6 AT   /   БРОНЯ",2,560000,3,5300,186,34,1.0,.9,3600,.64,{30,56,86,120,154,186},2.043,3.545,5.774,1.6,6.25,-.1,5,0x8E938A,{armour=.45}},
        {"flugel",4,"MERZEN","300 FLUGEL","3.0 I6   /   RWD   /   4 MT   /   1955",7,640000,2,1310,262,52,1.0,1.12,6400,.9,{74,128,190,262},1.214,2.484,4.311,.5,3.35,1.9,5,0xC9CCD1},
        {"kyber",3,"TESSLER","KYBER 6X6","1100 Л.С. ЭЛЕКТРО   /   6X6   /   ПУЛЕСТОЙКАЯ СТАЛЬ",7,1150000,3,4100,248,74,1.12,.94,9000,.7,{124,248},1.459,3.063,7.313,.9,4.85,-1.2,8,0xC8402E,{armour=.7}},
        {"agerra",4,"KONNIGSBERG","AGERRA RS","5.0 V8 БИТУРБО   /   RWD   /   7 DCT",4,1900000,2,1395,446,88,1.32,.94,8200,.98,{80,138,202,268,336,394,446},1.252,3.175,4.935,.3,3.2,-1.1,5,0xE8601C},
    }
    for _,q in ipairs(list) do
        local e={name=string.upper(q[1]),title=q[3],series=q[4],kind=q[5],color=q[6],asset=q[1],id=q[1],price=q[7],class=q[8],mass=q[9],top=q[10],accel=q[11],grip=q[12],slide=q[13],red=q[14],tone=q[15],gears=q[16],
            rad=q[17],track=q[18],axle=q[19],rim=1,belly=q[20],eye=q[21],seat=q[22],spokes=q[23],accent=q[24]}
        for k,v in pairs(q[25] or {}) do e[k]=v end
        table.insert(M,like(q[2],e))
    end
end
-- R150: five cars for the halls and a big truck for Robux. Append only. air: hydraulics from the factory; crush: street cars go flat under it (Traffic)
do
    local list={
        {"pico",1,"WINSLOW","PICO 67","1.3 I4   /   FWD   /   4 MT   /   620 КГ",13,12500,4,620,172,41,1.1,.96,6800,1.3,{44,80,122,172},.929,2.304,3.939,.4,4.0,1.0,8,0x2E6B3A,{steal=false}},
        {"wagon71",3,"VOLKEN","WAGON 71","1.7 B4   /   RWD   /   4 MT   /   КОМПАНИЯ ИЗ ЧЕТЫРЁХ",9,17500,4,1350,152,31,.92,1.06,4800,.86,{36,68,108,152},1.223,2.407,4.413,.6,5.5,-6.2,5,0xC8542A,{steal=false}},
        {"spirit",2,"KAZEDA","SPIRIT 7","1.3 РОТОР БИТУРБО   /   RWD   /   5 MT",3,82000,1,1260,284,55,1.12,1.2,8600,1.14,{62,104,154,210,284},1.163,2.601,4.35,.4,3.6,.6,5,0xD8A512},
        {"impera",3,"CHEVERO","IMPERA 64","5.4 V8   /   RWD   /   2 AT   /   ГИДРАВЛИКА, ПРЫГАЕТ",14,94000,1,1680,206,42,.9,1.2,4800,.72,{92,206},1.15,2.815,5.479,.5,4.1,.4,5,0xD4B05A,{air=true}},
        {"falke",4,"MERZEN","FALKE GT","4.0 V8 БИТУРБО   /   RWD   /   7 DCT",11,430000,2,1570,322,68,1.2,1.06,7000,.9,{66,112,162,214,268,322},1.205,3.006,4.742,.35,3.6,1.7,5,0xD8D4CC},
        {"titan",3,"GARAGE 9","TITAN","8.8 V8 КОМПРЕССОР   /   4X4   /   3 AT   /   ДАВИТ МАШИНЫ",1,1200000,3,4900,196,62,1.02,1.0,6200,.58,{58,118,196},2.791,3.675,5.478,5.2,8.3,-.7,8,0xD79A1C,{robux="titan",auctionOnly=true,hidden=false,steal=false,crush=true,cabin="titan",id="r150_titan"}},
    }
    for _,q in ipairs(list) do
        local e={name=string.upper(q[1]),title=q[3],series=q[4],kind=q[5],color=q[6],asset=q[1],id=q[1],price=q[7],class=q[8],mass=q[9],top=q[10],accel=q[11],grip=q[12],slide=q[13],red=q[14],tone=q[15],gears=q[16],
            rad=q[17],track=q[18],axle=q[19],rim=1,belly=q[20],eye=q[21],seat=q[22],spokes=q[23],accent=q[24]}
        for k,v in pairs(q[25] or {}) do e[k]=v end
        table.insert(M,like(q[2],e))
    end
end
-- R161: four for the hall MERIDIAN (class 5); the dearest of the older ones moved there. electric: no gears, no exhaust
do
    local list={
        {"rivolto",4,"LAMBERTI","RIVOLTO 1015","6.5 V12 ГИБРИД   /   AWD   /   8 DCT   /   1015 Л.С.",4,690000,5,1770,350,81,1.25,.94,9500,1.08,{64,106,152,200,248,296,328,350},1.293,3.193,5.073,.3,3.25,-.99,5,0xE8781C},
        {"roadster",4,"TESSLER","ROADSTER","1360 Л.С. ЭЛЕКТРО   /   AWD   /   0-100 ЗА 1,9 С",5,780000,5,1980,402,90,1.24,.93,11000,1.2,{168,402},1.231,3.087,5.231,.35,3.3,-.15,10,0xC8202A,{electric=true}},
        {"tempesta",4,"LAMBERTI","TEMPESTA SJ","6.5 V12 АТМО   /   AWD   /   7 ISR   /   770 Л.С.",4,860000,5,1680,352,80,1.31,.94,8700,1.12,{62,104,148,196,246,300,352},1.248,3.056,4.858,.3,3.2,-.99,5,0xC9D82A}, -- R177
        {"kohinoor",3,"DORRIS-DOYCE","KOHINOOR","6.75 V12 БИТУРБО   /   AWD   /   8 AT   /   600 Л.С.",9,620000,3,2730,262,47,1.06,.92,6000,.62,{48,80,118,158,200,232,252,262},1.389,2.949,5.811,.75,4.9,-.15,10,0x2F4A86},
        {"uno",4,"MACLAURIN","W-ONE","4.0 V8 ГИБРИД   /   RWD   /   8 DCT   /   1275 Л.С.",14,1250000,5,1400,360,86,1.36,.95,9200,1.02,{66,110,158,206,254,300,334,360},1.251,2.965,4.929,.3,3.0,-1.77,5,0x7A4AC8},
        {"nevara",4,"RIMARK","NEVARA R","2107 Л.С. ЭЛЕКТРО   /   4 МОТОРА   /   AWD",6,1650000,5,2150,430,91,1.31,.92,12000,1.1,{180,430},1.297,3.232,5.019,.35,3.25,-.6,10,0xB08A4E,{electric=true}},
    }
    for _,q in ipairs(list) do
        local e={name=string.upper(q[1]),title=q[3],series=q[4],kind=q[5],color=q[6],asset=q[1],id=q[1],price=q[7],class=q[8],mass=q[9],top=q[10],accel=q[11],grip=q[12],slide=q[13],red=q[14],tone=q[15],gears=q[16],
            rad=q[17],track=q[18],axle=q[19],rim=1,belly=q[20],eye=q[21],seat=q[22],spokes=q[23],accent=q[24]}
        for k,v in pairs(q[25] or {}) do e[k]=v end
        table.insert(M,like(q[2],e))
    end
    for _,m in ipairs(M) do if m.id=="agerra" or m.id=="r64_vxr" then m.class=5 elseif m.id=="kyber" then m.electric=true end end
end
-- R63: source-only imports must never be sold or presented using the procedural fallback.
-- Same readiness rule on the server and client; does not change hidden/owned or persisted car IDs.
-- Modern Content properties are readable at runtime; legacy Map strings are Plugin Security.
-- Only a published URI counts as a verified map in this uploaded source model.
function M.sourceMaps(sa)
    if not sa then return nil end
    local ok,s=pcall(function()
        local function uri(c)
            if c.SourceType==Enum.ContentSourceType.Uri and type(c.Uri)=="string" and #c.Uri>0 then return c.Uri end
        end
        return {col=uri(sa.ColorMapContent),n=uri(sa.NormalMapContent),r=uri(sa.RoughnessMapContent),m=uri(sa.MetalnessMapContent)}
    end)
    return ok and s or nil
end
local checked=setmetatable({},{__mode="k"})
function M.sourceReady(m)
    if not m or not m.sourceCabin then return m~=nil end
    local assets=game and game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets")
    local model=assets and assets:FindFirstChild(m.asset.."_v3")
    if not model then return false end
    if m.sourceAssetId and model:GetAttribute("ImportedAssetId")~=m.sourceAssetId then return false end
    if checked[model] then return true end
    local ref,body,mesh=nil,0,0 local wheels={} local livery,missing=0,false local sourceParts={}
    for _,p in ipairs(model:GetDescendants()) do
        if p:IsA("BasePart") and p.Name:find("REF",1,true) and p.Size.X>0 then ref=p end
        if p:IsA("MeshPart") then
            mesh+=1
            if m.sourceParts and p.MeshId~="" then sourceParts[p.Name]=true end
            local corner=p.Name:match("^W([FR][RL])%u_")
            if corner then wheels[corner]=true
            elseif p.Name:match("^S%u%d+_") or p.Name:match("^Q%u%u%u%d+_") or p.Name:match("^O[LR]%u%d+_") then body+=1 end
            if m.fixedLivery and (p.Name:match("^SP%d+_") or p.Name:match("^Q%u%uP%d+_") or p.Name:match("^O[LR]P%d+_")) then
                livery+=1 local sa=p:FindFirstChildOfClass("SurfaceAppearance")
                local maps=M.sourceMaps(sa)
                if not maps or not (maps.col and maps.n and maps.r and maps.m) then missing=true end
            end
        end
    end
    if m.sourceParts then for _,name in ipairs(m.sourceParts) do if not sourceParts[name] then return false end end end
    local expected=model:GetAttribute("MeshParts")
    if ref and body>=4 and (not m.fixedLivery or livery>=6 and not missing) and wheels.FR and wheels.FL and wheels.RR and wheels.RL and (not m.sourceMeshes or mesh>=m.sourceMeshes) and (type(expected)~="number" or mesh>=expected) then checked[model]=true return true end
    return false
end
-- R104: what the squad drives (module Swat): the same bodies, tuned, with plates. duty: given by the base, never stolen, sold or found in the street
for _,q in ipairs({{"street_police97",{id="unit9_cruiser",series="ИНСПЕКТОР",top=292,accel=58,grip=1.12,armour=.8,paint=0x10151C}},{"street_police",{id="unit9_pursuit",series="ПОГОНЯ",top=330,accel=72,grip=1.22,armour=.75,paint=0x0D1016}},{"street_gpolice",{id="unit9_gelande",series="ШТУРМ 63",top=304,accel=68,grip=1.14,armour=.55,paint=0x15181F}},
    {"street_swat",{id="unit9_bastion",series="BASTION",top=238,accel=46,grip=1.08,armour=.28,paint=0x15181D}},{"r91_bolide",{id="unit9_zero",series="ПЕРЕХВАТЧИК",top=452,accel=94,grip=1.36,armour=.7,paint=0x0B0E13}}}) do
    local e=q[2] for _,m in ipairs(M) do if m.id==q[1] then for k,v in pairs(m) do if e[k]==nil then e[k]=v end end e.gears={} for i,g in ipairs(m.gears) do e.gears[i]=math.floor(g*e.top/m.top) end break end end
    e.title="UNIT 9" e.kind="СЛУЖЕБНАЯ МАШИНА SWAT" e.duty=true e.police=true e.street=true e.hidden=true e.steal=false e.price=0 e.robux=nil e.auctionOnly=nil e.class=nil e.color=1 e.fence=nil
    table.insert(M,e)
end
-- R114: the last step of a season: a car nobody can buy. Append only; the numbers of the palette are module Season's.
do
    local function clone(t) local c={} for k,v in pairs(t) do c[k]=type(v)=="table" and clone(v) or v end return c end
    for _,q in ipairs({{"spectra","s1_spectra","SPECTRA AURORA",19,0xFF6FB5},{"serafina","s2_serafina","SERAFINA GLACIER",21,0x7FDDEC},{"aervelto","s3_aervelto","AERVELTO BLOOM",23,0xFFB3C7}}) do
        for _,m in ipairs(M) do if m.id==q[1] then local e=clone(m) e.id=q[2] e.series=q[3] e.color=q[4] e.accent=q[5] e.season=true e.auctionOnly=true e.hidden=false e.steal=false e.price=900000
            e.top=math.floor(m.top*1.04) e.accel=m.accel*1.06 e.grip=m.grip+.03 e.gears[#e.gears]=e.top table.insert(M,e) break end end
    end
end
-- R145: the cash truck, once its guards are gone, can be driven away and sold (module Convoy). Never a car of the street
for _,m in ipairs(M) do if m.id=="street_swat" then local e={} for k,v in pairs(m) do e[k]=v end
    e.id="street_cash" e.name="IRONSIDE" e.title="ИНКАССАЦИЯ" e.series="IRONSIDE" e.asset="cash" e.cabin="bastion" e.paint=0x27463F e.squad=nil e.police=nil e.van=true e.mass=7200 e.armour=.3 e.fence=14000
    e.top=168 e.accel=27 e.gears={28,54,82,112,142,168} e.rad=1.66 e.track=3.42 e.axle=6.91 e.eye=7.3 e.seat=-1.9 e.accent=0xC9A227 table.insert(M,e) break end end
return M
