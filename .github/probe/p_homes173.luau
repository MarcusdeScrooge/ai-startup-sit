local PART={homes173=true}

local REAL=game
local T0=os.clock()
local errors,order={},{}
local phase="boot"
local function note(msg)
msg=tostring(msg):sub(1,420)
local key=msg:gsub("%d+%.%d+","#")
if not errors[key]then errors[key]={n=0,phase=phase}order[#order+1]=key if#order<=40 then print("!! ["..phase.."] "..msg)end end
errors[key].n+=1
end
REAL:GetService("ScriptContext").Error:Connect(function(m,tr)note(m.." || "..tostring(tr):sub(1,220))end)
REAL:GetService("LogService").MessageOut:Connect(function(m,t)if t==Enum.MessageType.MessageWarning then note("WARN "..m)end end)
local function signal()
local s={list={}}
function s:Connect(f)local c={f=f}table.insert(s.list,c)function c:Disconnect()local i=table.find(s.list,c)if i then table.remove(s.list,i)end end c.Connected=true return c end
function s:Once(f)local c c=s:Connect(function(...)c:Disconnect()f(...)end)return c end
function s:Wait()task.wait()end
function s:Fire(...)for _,c in ipairs(table.clone(s.list))do local ok,e=xpcall(c.f,function(e)return debug.traceback(tostring(e),2)end,...)if not ok then note("SIGNAL "..e)end end end
return s
end
local function proxy(real,over)
return setmetatable({},{__index=function(_,k)
local o=over[k]if o~=nil then return o end
local v=real[k]
if type(v)=="function"then return function(_,...)return v(real,...)end end
return v
end,__newindex=function(_,k,v)if over[k]~=nil then over[k]=v else real[k]=v end end})
end
local store,updateHooks={},{}
local function dataStore(name)
store[name]=store[name]or{}
local d=store[name]
return{GetAsync=function(_,k)return d[k]end,SetAsync=function(_,k,v)d[k]=v end,RemoveAsync=function(_,k)d[k]=nil end,
IncrementAsync=function(_,k,n)d[k]=(d[k]or 0)+(n or 1)return d[k]end,
UpdateAsync=function(_,k,f)
local hook=updateHooks[name..":"..k]
if hook then return hook(d,k,f)end
local v=f(d[k])if v~=nil then d[k]=v end return v
end}
end
local DS={GetDataStore=function(_,n)return dataStore(n)end,GetOrderedDataStore=function(_,n)return dataStore(n)end,GetGlobalDataStore=function()return dataStore("g")end}
local ServerGame=proxy(REAL,{GetService=function(_,n)if n=="DataStoreService"then return DS end return REAL:GetService(n)end,BindToClose=function()end})
local H={}
local BIND,BRIDGED={},{}
local function BRIDGE(name)local b=BRIDGED[name]if not b then b={Event=signal(),Invoke=function(_,...)local t0=os.clock()while not BIND[name]and os.clock()-t0<20 do task.wait(.05)end return BIND[name](...)end}BRIDGED[name]=b end return b end
local function HOOK(t)for k,v in pairs(t)do H[k]=v end end
do local MS=REAL:GetService("MaterialService")for _,n in ipairs({"NYDCarPaint","NYDChrome","NYDRim","NYDRubber","NYDTrim","NYDForged","NYDTwill"})do if not MS:FindFirstChild(n)then local q=Instance.new("MaterialVariant")q.Name=n q.Parent=MS end end end
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Sun","Drifts","Watches","RoomsMore","Hands","Fuel","Doors","Boot","Cargo","Jets","Solara","Stoops","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Flight","Caper","HamptonsData","Hamptons","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
phase="player"
local Players=REAL:GetService("Players")
local bag=Instance.new("Folder")bag.Name="FakePlayer"
local pg=Instance.new("Folder")pg.Name="PlayerGui"pg.Parent=bag
local ps=Instance.new("Folder")ps.Name="PlayerScripts"ps.Parent=bag
local bp=Instance.new("Folder")bp.Name="Backpack"bp.Parent=bag
bag.Parent=workspace
local over={UserId=1234567,Name="Autoplay",DisplayName="Autoplay",CharacterAdded=signal(),CharacterRemoving=signal(),CharacterAppearanceLoaded=signal(),
CameraMode=Enum.CameraMode.Classic,CameraMaxZoomDistance=26,CameraMinZoomDistance=6,Character=false,Parent=Players}
over.WaitForChild=function(_,n,t)return bag:FindFirstChild(n)or(t and bag:WaitForChild(n,math.min(t,.2)))end
over.IsA=function(_,c)return c=="Player"or c=="Instance"end
over.LoadCharacter=function()end over.Kick=function()end over.GetRankInGroup=function()return 0 end
local me=proxy(bag,over)
do
local ok,m=pcall(function()return Players:CreateHumanoidModelFromDescriptionAsync(Instance.new("HumanoidDescription"),Enum.HumanoidRigType.R15)end)
if ok and m then m.Name="Autoplay"m.Parent=workspace over.Character=m m:PivotTo(CFrame.new(-10040,6,1140))
else print("no character",m)over.Character=nil end
end
local FORWARD,INVOKE
local remotes={}
local function remote(name)
if not remotes[name]then
remotes[name]={Name=name,OnClientEvent=signal(),sent={},FireServer=function(self,op,...)FORWARD(name,op,...)self.sent[tostring(op)]=(self.sent[tostring(op)]or 0)+1 if op=="err"then note("CLIENT ERR "..tostring((...)))end end,
InvokeServer=function(self,op,...)self.sent[tostring(op)]=(self.sent[tostring(op)]or 0)+1 return INVOKE(name,op,...)end,IsA=function(_,c)return c=="RemoteEvent"or c=="RemoteFunction"or c=="Instance"end}
end
return remotes[name]
end
local handlers,invokes,prompts={},{},{}
local guestTestPlayers,guestTestOutbox={},{}
local function allTestPlayers()local t={me}for _,p in ipairs(guestTestPlayers)do if p.Parent then t[#t+1]=p end end return t end
local function SRV(r)return{Connect=function(_,f)handlers[r.Name]=handlers[r.Name]or{}table.insert(handlers[r.Name],f)return{Disconnect=function()end}end}end
local function FIRE(r,p,...)if p==me then local a=table.pack(...)local m=remote(r.Name)m.got=m.got or{}m.got[tostring(a[1])]=(m.got[tostring(a[1])]or 0)+1 m.last=a task.defer(function()m.OnClientEvent:Fire(table.unpack(a,1,a.n))end)
elseif guestTestOutbox[p]then local a=table.pack(...)a.remote=r.Name guestTestOutbox[p][#guestTestOutbox[p]+1]=a end end
local function FIREALL(r,...)FIRE(r,me,...)end
local function TRIG(prompt)return{Connect=function(_,f)prompts[prompt]=f return{Disconnect=function()end}end}end
local function call(name,...)
local a=table.pack(...)
for _,f in ipairs(handlers[name]or{})do task.spawn(function()local ok,e=xpcall(f,function(e)return debug.traceback(tostring(e),2)end,me,table.unpack(a,1,a.n))if not ok then note("SERVER "..name.." "..e)end end)end
end
FORWARD=function(name,...)call(name,...)end
INVOKE=function(name,...)local f=invokes[name]if f then return f(me,...)end end
local typeof_=typeof
local function typeof(x)if x==me or guestTestOutbox[x]then return "Instance"end return typeof_(x)end
over.GetPropertyChangedSignal=function()return signal()end
local PlayersServer=proxy(Players,{GetPlayers=allTestPlayers,GetPlayerFromCharacter=function(_,c)if c and c==over.Character then return me end for _,p in ipairs(guestTestPlayers)do if c and c==p.Character then return p end end end,
PlayerAdded=signal(),PlayerRemoving=signal(),GetPlayerByUserId=function(_,id)for _,p in ipairs(guestTestPlayers)do if p.UserId==id and p.Parent then return p end end return me end})
ServerGame=proxy(REAL,{GetService=function(_,n)if n=="DataStoreService"then return DS elseif n=="Players"then return PlayersServer end return REAL:GetService(n)end,BindToClose=function()end})
local MODS={}
do local E=REAL:GetService("EncodingService") local function b85(s,size) local rev=buffer.create(256) local k0=0 for c=1,126 do if c~=10 and c~=13 and c~=26 and c~=27 and c~=34 and c~=92 then buffer.writeu8(rev,c,k0) k0+=1 end end local r,src=buffer.readu8,buffer.fromstring(s) local n=#s//7 local out=buffer.create(n*6) for i=0,n-1 do local k=i*7 local v=0 for j=0,6 do v=v*120+r(rev,r(src,k+j)) end local hi=v//4294967296 buffer.writeu32(out,i*6,v-hi*4294967296) buffer.writeu16(out,i*6+4,hi) end local cut=buffer.create(size) buffer.copy(cut,0,out,0,size) return cut end
local all=buffer.tostring(E:DecompressBuffer(b85("tw:[VP}90vLiSy8oZdy0FMH)7x0&|U>z3FQo_fSuV30laGprHCjLEt^,QXM;;;DU]IhGWxR;Rfu	u3YB;_PGy~*r_HhuEKIH[PwJ*LS<3`3YEOH(z*}O:pd~q$1(Wa}tDtP$[<7|4:U8h;S:`P<;oHLF={l1v'v*6&	K/d~Z+E!B?HoBd=Urg*NHm`B9YwvvBU;PyDz9`YO}4WY);hs	G,QRf?AP`QLwB G*Q2w3Sk(+HS?3=yE?(;,BKI6%+q}D7nk U9?u[Y!h|K&?I4H=	o^<iTj>@m47`q<b/jeMN?Ia[/BYn)@*bmcrg-Z%s^,LxeHE@#T1 Ui=hR;u~P3)Y6:fE/2CU# c~dGSk04bCk}y@JTpV|n14_00P+(WCGBFr|HEl5=?mRBy#zwdhOXMWx.L&I;RzegQZ$*B@V:<hk0>wpoH%WS;mi<,d7VxGcr#]pP%p8_ >LPLh($,Kvf|%=0F08<a3HEe}Lc%O-Vr>K~+99p$c>+aI5G&-.%gE(,FpNBNX'P[i5!/;;fUE_<B79?JH#||8`]A8HO0/[N4D	REL6@=NT>$	Kn@QY^=A+pv6?&*8<S>StV4#!(U<wX*lREJ(rON,F	4?%g]q~6AH+4JrIy?ZM/UokUXDMAx'jQw)`>=;k$Y,Z*'E&&1/1&Pz|tBEABp)T*=_%g(7OtS!4u]TyBvd`Za1y_o<UrMaE,(+&pHFmoR.a!Ks6bva3NJ?p;!MKGuyC9^Jj*vlS,%%f>D8/I0r}Z9<G#~DTV/qn)@+aP=bh%VcIg=]$:elB!zkr?|Y&!ECf=gR-.`SV](n|RK nU/){I#8dq4Ba(#KBa5$k -rx=lCk}P=Tnn5P`f	;<.|%2C*c%Q?}BmQITeBIkP?{A~|H,EW5tA;4^PwqMH5ac%;?Z*mK1`^,amgYR9PX&%5d14a4d5cRm!`}H8	Pq#Z_qp-0]|T,8U9YSwWN&`He#RY+Q!PT?<7.opxo:?;A%RLL {nenkRF=4Vk*mOD?Q/^&w]JF<`e';n^?I6Yo|Uy8=@8W%;AXV Cpq&D	s+Ydu*$|eG/qt/Y#?y %5FJTwO_K+8_ 6! 6S*k*=^yb){e;4B,Ih8G,{;kJer]8vL>$P`O{oS*.DeLBMR}l7CImyq:psG/p+m[<#IVTZo@`Hd^3^WMJZ+O$]H <XSCs4fYe>hG>+HAS#Fvb+F!LvSI@)J=94*V8DsbnLCS+xu^8LNp1MV,n7B~aN{b&*g &;m:8,-|vNKMsW 4GI0Mc6.&*gi#5+3 26-'UV+sbJ2p12Ih)j;[Qyp~3[`,Y=]CwAoSYp 2/^,.}pN+kEu/{/O~}53X~'LRRiPX4^r<LA5FM()J@mNE=_[T_,RF'|r9S%02Y+EHs^Y2L2Fl1.MF&O4B~Th@n)*dGG^>0QmO5$%e;pRnr,,=_R%Qj2#S(7iqA)NN%!zI=V#x5rsBFm[[-N%{gMa'*SCiN$>#ijWby>(U& k3]P	|U(kR)D:P=4F9r3a6EE|%l	`5cpe&-[8?FwASn%FD'jQt0rD*N~<dt=fCeY]b<=s!krEeo;p:+-:pc),yC`2cw|>^$o^#:GDUQ'f.`whSK	q*(r}2V1Ey2H1Mj8WxAm!u,E25gFH91T|-~`Ja0^bQ%WSHW@3%fcdn0YGWG/o5Z/Ygb1)$9nT7P{S>v0EW%0C[#Z9Vr|#:	O^2A#Q[U= M~aUn,i<)jwN6Uh1O,YAT<4&S	/2(WY`zI=':!sf=|FW	{wnDKwB9WKfbO1PK+ho:YLxFn5W#AUV>5DQTecEGJZy{>Ep70.aF/9U;bt?80OlXzc5jX!oz`hF',>CU]'KnF7=@XvP9O4-Wa[<RMN6d/1$+%>sfKg,_y^d*#$%&`_Ds~<fe3<DYHOPK[drpIP$SRul/Z?>Pm{./PA|X<HH<.#y2ACOo5CW7NY=UgPZh=,3Z$5koN6~5$r,i9@))<%_DLhN4*/R0Q<A00~m2~biUSu&659JEzPxxJ.l;j,N4.Km1!=#-Lc3(flYY4wx`TWH.:h+K1;rnY{f!unV>	~`i)*ndrQ,KdSVX|9l( jF]x=?83AYM#&CPu>--Sxqb>h{d[7FxYkPtaOulu'&+aJO?4'vN; `[UT%R_>O*15)m5;kj&%~5,C d0GM0o*XJR#`:x$Z70iPf/o[s%w%]>>Hc]}ebXD9G|`BMl9Vf7eVT{:3o{&p4::z:.%3`;[QI	 570Y1xAwBLHMa%>b)C}d.G6+K7E--M=6[&A*FFar)NmK@X T'gQOTK;ofHsNzP]@T3tAVyiOm2|3Djm+s(HUPp#66RD?Yk!,,	s$<?;ejOY=;sg??w%w7KkcNY_MN;iY^.;<inY# lvI($+VP7)NuTVlc+2?r3=v>iXmLU(zba-7IvAD)O*Eg,j/ *Y<R>PB8Zc|> 	k:6X):FH.G|`ucU=a7-NmPDZ^w*.,YAjPnMi6Hj7E;?9^q5WVbwc^yHX$_YB#P9+[*o.2Mz&W-@^'$a9vcZl1XB|##lwa.]fA{^<N)56m`oZ~cK%))bAnNMATLB)	B}Qio:;FKd@H 'CW,^PsA6i?	X[Ug8xJsMJ#Z`EHAs2Y+dJai#G>5]=({j?PnCI~8z8JaWViI7+`nB~{ZndVZ];,6P>oEP,%JsqH_6DQ_A.	3Fo=.daFbSU8}mAt6 =n4e5#aP7ZBm[U3Av~F*IC?m5q_V,GquO!	0 udY(cD24--&j #k~zl,qo?c$6LBoB$Z,y2lHHq$Z1n>hY=Z71DSE3e&l'*:77ZTk_9u(@A_?6c9av	5+5ts&F4U	ct98,r5h9:!c[6Dfse}Kf3VQ*>+8E0jc13DSgS/yTY@g^|k7`^TtbZEit]9i2m`_~5b4tfzh0t}?5,7LCBrbOLt.d$&3G]	P 3R*wHa+bM'5RM_U	<P7FF&A(,([Zg0Y,THBk$$Ei{	W7)pBW[#hIFwi: hJoYbP	^=X+>KxdX7;57Za@/G&&9	{=IEjjQGp8UzvVhE/+L8RR?*TW0/8}hxxhdAZg+BSAHcS8D>O8aqO4~w#;e%/@mY4*C0L*nU]l{HGql>^	X5s5 VrV5BJ2(~0Lt&Tnya(0!S^Q)4Xl/$!U GRabbP>?e	4GA-I,*pi5%#|~Y'Viy:eL&9,n&Exs;;K}-.;9(wM0p]n}TlGc#=qa*@W?m.02?IbD@f(*,,X99Io>iV9YY kK2Kds^BOgq$m;Zw>QY#7[RC__Rq5yYUba 3<i_E&s+N?%@]B2hIh	te2,-(9aEnDGAB:us'j.OeaWlNXU=`iaVVW]C0Y+{VbOG4'N*&d4A|649bb,bM@:lvF/u5puBZ6K-MdTs5hyeYa]w|GP$;/fVG?b3mNIO3j3Cav!scM} = f@2.9Y_NRuP[g4H9.Qk%8-$LfOOO9%tC}OmJ-wmN?[JBn%GHTb--7R16,'[94l/UHS0)5_Y<s%(5tGF.z>UD1l.,/4`2XP7?m4pV45		~;CZZ$H'?MkD-c3F,pa;5,$L$=F}4I2u <ZP^ZA/tn1&NyK[px|]TRs|	=9G]U%xRLd9N}<wlxEXYZ+C%zZt~*Z	D7GP20]PJl	i3av]N[a4@RED%^G>>+;2t|$)Dn;C	kr|[=`yW-4{2+j); $a/s+;h4~.C4$ {xXazVp@u9Bg=9{3/-L[Azpj:()zy1zX+hk$NP.B[dX3_|Cjo{=oO^q fmB[zo#+W3^ZC{Z&@g~{DdIn!-j^>5z=$]=h7uOBk>T-p^dg:#c>1&Xv+kHOBWD9,yOG4-nRU)+EF@z&}~-~jvNDO<$5n7Y3 L?}B7=M!cVRmO R*pqK4k3X~3<kO+q}n_a0ce2Rg /P{*H!L FC;rPzWf/2YiW+P6eh>dMB?;E O>4D*-y60L8l[R|=_abkz `@AY#}]647d NAR>J1*m'x5)8e^M]aD{g&nz+_~qQ*J}S+[}O)c+NZ&V/' C[$>iL.oiB!s]^?X]wR&r)bW*ddP2WeRdr)YM[(pyi:M#Qaw3:?g&FNOX}d]l%'a`!fW$q}:T?<FmP4sUyv^/b'<E7#v2,:f_p]	Mkgcf	^#v2iCN_uGq@+k%WH15	rVgIMAye]X9[`rmx_$u8Q^s>fP^[?$~ !u%L4y7cjSc#6/sL>^0|W_E*	hV+uhZ{v?^K1z1D5D9|kJ.5:#:[	`Eza'I_bbVL{gVb!U-'f-t6Bge!)q2`^&kjt`]F{Tg>Xu5t|W3i4.Nmg^'~$G9y 9p	0EApayo2.y$$,&sq 6.p`./W]c%p&4ca%&>G)X0})NzB;	X%7/?28E-	?>n'Z#_YF_0+5$29FQ<#!.VAh')WC6C5@3z+)C;&-fT9$^KZ^S3Ri5G`L2)IARIesXB1F`B0)'6?45:%QodEJR7jjH}	=^C(5:: e(DHwdhc;+2fYE	hmH?an<h/HU0V9m.d%N@w6AfvQAPq80ypy7LFJ_rC{aV&'#6y$-<o~=q7ckm!I,{''|ZH.xP%W4:wwALhvGG0v-ae@A75)'hLN5/Qr:y[{iDl_*cP@d&SIhd9B{6N?+43O1U#3&VyX=h{XSc dO?<]/Q.2fP'o_Rt2r79R`9+wYqF$~aZ6@]T!,eL p$zY`>J[v#%6Tqe-k:l-8Q(I+`dVEE[VZFA%_. 9_Jn_;;vcl dCf&@?IJ,CDUnrH5(Y8<w_5G3sV_D+3UT<-cmxv}UyCivi&K PpcLX9FJ]ot<@>JOwUX	8O1		;R?[DK>sIWHx$$65BI}QUGq|NZUfRc210gKoH>c<Pqg0viv0HCY}#~8GbwcpS&'P[&U3K8cSD>t<~lM8<sk~Wp}HN-)eL%g@=R(ffahr4iY9((CVo]=<%eFqXYkZGTVDCj?%jq?iG^RR_H5Vz	=uE6z?gPD8,?(`'.j8P|Xd6ct2BGmgwHX;79}ra_Q0!s(nj}C8'#n~zN?r{^6Q<%y-UrwS[sW2f?=aBvL_|;>X}[4#C>0AREX`p<`J%*nS/,](RL)Sp+'ZV]O KdC>I[J-2Jn[9lO;5nRDB=!AM~uL`Rr(@iOh/Nyn{b^LK'knhG[,w}5`a$ >3;vDiJCzm^FT=}P/5aJYR:M)bd|`V/nAoeV4@1.0(>;#kz+b9-.'AKiuX^oLMd}_a?< .0)_] SBO*5;Ak1O'jW%+[d:S	k}9{5	X60-QyNf` ZrQX[):d`%+qy@~V0]V8+)m$Paa}<i}#	/L9hCzr{M)$N/&ge7eKIGV!`/S`jdU`OM$k.vk^H,37Tlab,$&jY2Cjkvn95jZ3g_43xm9qT):)4{eS[:~]m?Bi*Y&_(jhoohL&:^8|xmjlP&*e9_}3|uUb_AXMO#C}XBXD~*zTy#.=>HTw~v6ZU.+xFH.@C:0wslT@P	sWg3Zf*<p)6@<|tb+0 RI_cy1IYAl={XnyJ2!+O`~#lpE/9m^$_0C`RL	+C{%(qO>P>ahL7e$.g'<b{i{V	XhQ,usl&Z+)B>)(T0V/)U#=WWlZ;1&NA-yWD;57]>G;['s=A|0&@53;It(B#)bYLM22Ww7RN9d;Zz^Afa)v%9+;>v)zV2	>A)@VSGNYf+C:K&/a&Pc3b39&YoA@qkY=2RTt!	-OVn`S%2(i/Bb2pm=%BhB,tr_1g=EG=W;xO6oh&n;YN,zJs~QKTHW6hp};>H'xHg`*;o+V4@F{{V&}|d;dvof%7~3m[y,EOw L :3,FWd;:E/z%QN^Wbs1R&Oy>cnfXn5+tB~oS%]r>Kcp*,95q~>UQJlOVl>~X3O2Aqy^(3*UQ`=M^Xj3*E @j:PQ-p3$?dX>:^!5/0MA@c,>?Oc8XTaC2Hd^UC@?;oCs&hC Xw!:;HA3$jrXLQ^.B]zZGDL'MNx	fd_Ku*X!Xl1_lg>?qh2/mPvFb>_{g=Y=*4w0P@UbC3omzd5f	.5D^+Db*	br@r^ZA{;T;c+n8-0/i*P){tH+nz0Q?hwG46.4AZUTTqfhc[i%=5~iG757D:f'h>/~J#ic'-g	T+B#%+3OLN1v6 1?QXYP;J|LX`2+Cm 3])RR46:#}D]x|;j,}UN<^..#/#`9,!Ynn~s<LY13Jg(!TnY^KaWUw5Z6[b	U+XGU.K_3AnT7/9O!}Q[Q|mJ(H@ [&g2jKc53ZgF{;#*0nFd}8cmGgaRD9XBw-OfR,E*S4zN:Ey&`Q@v/we<Iz9<W!ps^MQ#IbsN7_SCj_m{F>t-NG>KFt|eOLqa#.H]VQKR_wh=hwG$Z.N@>GE:d!qOZZW~iM6QW'DdAp3/{Hqe?z9R~Gl4.bs|H<|b!nJcxLJH$1lgFASaH?	{C-uQE!mya%kxG~knD~$JTcDYd2:D>$VNXPLJ3A&$?3FSeNlTXm>U^U&%10GDnP=z-,gk3z&e>bW*HK;{K?V=o:a>b	PLK4^JrN-5!%K0_d}|W.`Z&0U=U9:(	c2~H,XE}{=;] *K^a**MMv9=B:>*	Dt> !xl+U94Xe*H@p/p4s5W.SbsDYz`ad~D,1j.u[tBK8>/M9[t glv=JUCEs5[	'YGnwa@H)v*ZEwE}Gh>Y:+$A>^:?PL(=:wNY|x<)K)D;B3pv.R'`cUmN'%>c|AE`I5`[zOX:qwsD3*/*n*1O43v?(Y=qa;{>}aZML:;$<YFv[-6-jG1_a!a3nhI7%V' oO,0'V20]Wa#@w@pBB^M=n>xa&(POHpg];d:]-')7lMJ+vW*6[`Ft!oYm	_7U07.#TcU|ZP_Wi?72ypcn9p :peb49TseTT$tkRM=:|A3*GaC	wHV]o4CKL%ABg175#Nt?<	v3})GL@OX>YB%]t*'5xDf~rN^HG~wn8r{JhQ:%eZS{WunX<~:u%!wFXT1,C6Y8^wlc/?u|vk_C=^%>JCwC9Ubq4/9h>_K*C6ua;lFq6yJr%Z}_Pbc-ka+r%Ol5B6bGz^;-PHP>	m@+m*:8<RpJO0%-MyNr~%:J7Wo_=f&BI!UYkp$^k+9[_JC|%a cBV,T=Q4;vESs:n&ZQ40YE>8ZRiKZAL+Qb(Ss*my>9TC5m9Z&B@U)<9HfC;WJT0/'Jc&4m~2t(K-0+v+9J{F*rRsUv]bT(S%_jX5.i$%e,e	={	p&:gY4UwS:3h~.{7>CjCJ+::C_@;.`s~,<a.jS02Xj!2N2sI5R%.dMXxvuNP,H	%<2&m=t-	)5ikY))` }^O5t*N#jCzHp<=!Q~+k:<GhC	(DLP'R3Fn,23XoRtQpqN l3DM{<k5@t^}`^:%H|	fM[dkB?6RWvF=6<)YO9cNI6$R+zKE[v{[CFcacUjZK0%$$VfA)5CP:tD?w^rpgqM*cR7v;{8EVP~2weNP)f1K@f)NWBWGyQ7x@d1Ej/KIAT}uLaO8Lcfzg->#*[R@j;{oX/JbnTZ?TG}WScW.<T%V0 l?Gt	p	jwd~E+Yw2'hX)hr'Cnc,dWcEP;8T)bhnS|;8/U2c)ST81ZrJ}beSMt8 =(4*E@	I{7>G3.sg;]b_TN&53@ ;u`bH'g=&''p6qN&n2(PaJ@F);,6hH	.0wX*RJ:R<O4-2b{m+%c.;&+=w?NbBtMZWx&.wK	lZRP/Mo*.J9[$]95Z1v]@	pz-OWcOHkc?m	y:/o)z`1+xNoj);.A@L3DW>9b.8G>~{+d85Cq5P%OL,9y#U@z	'}C@+k8 M@<r:}pLGxC[MHBS`W^xUBuJ^u`qYh!j3),sgO}y/:F~T[&BA	8QmBH`z'7-</'*$EE]{_yRffBz[+/nMB8&i[&jm^O==eK%`!9`5NQ]T?fVXKMYXz.TDRy_YNaqh, NeNH%dL,boCnZ+5:nB@h'42iF|(0vu^7B&Z>u$O_ncdl;i|^xR9iHqm73qWG4du|*wsH9[!F>DqJH;NcHNGN:r'3VC	QZ.P9( j`2uCFd!e	9Zgx/G]]z	Au6&hXEUo[&k8]4ob,LSt$OF3{tX$P}ZVK!;:9XCBR3q_q;;F7	E'8Pk`tyoJM[Xvaa	:[tIS2%02hoSo0d4WZgBbe:by3wx9D{D<1GJ`QX5Chel_WuDv%I&)	6Sc0o&1E2H<$|'h<]5Y0bB'0L6Ml&vwY!I9Y]JqbP=gq{XIQ~Pwp%BKMd[	e({U$vQ|7ag&j)J/%r~_0]F(?&+Am0.2ReIR`[9$.D-X$8WHgn8gS_t{T5b}[y-/-K1l^:A~avE(iOV+M^Z2w+TzUP--!n%[oMb+s[B 8RL;zG6wRDg; iP|zxm,]J[M|DP_,%l!'aGE *kHC_A*B=y%]m>bDGo9d68O(Ihl	!vge*+Zcheta1/_c)/`*8m'oQYL?I=[uI2D)?z:3bP(=x:rUS!7K6v3$-Wd:xIkv3Q*6p[.qSM <@hc!_IG$E%N2nu2?/~[-pKmnQmn)hKz#BlIs}gLwbGi)5O1+HWvn,E^HV$]Q)VPp5p-=qH*9BM%#X|Gz2x$mIk-8#ePS3eSzwA $Z{GzW<_1_D8Ruj]-)(&L;R}#B1Xs?FvKQX+9)_{Sc}^c:^gSqJeMhBJZ>a|5C_d/57GF?	nug0s[T#;?q5)ph<tg86qL;[YD8*E$5jD`N+R;OAL|/G?m8}Bya6>Rm`Nr-e5Bj_^n#Ff0;U_ZB?^gMK,gTi.Dv2Nzx|Cl_QPzf_Nkx,DY&H7CfWskV!|_|ZWS=laAa deg<*i;/)^2NH1T=e|@:B!gBos_A^A_Ccf`nRF'mmB-G[s*j';v5}wHE<]AOQI78z+B2	rG>~;'h7~qBfEOlhay7uD)_Z!	BMo9*bSfs.9bD>IyA?Se'mIgL75{0$5CS$hogbj XT}_SW0XjF=U0^^P9Rr]XPNxMi=;&~<<cN%f?U$txG7CGn./fJ:%4*>AlG# NaLr@z,0(}Z7Ji^dEb-vQx<cfDMQBCEP?W^qCZ7'HJT	i%y x;aF]hKDld_b40z,:h5VP6Dh.;Dla_]]?jAsH	zw+#?z{1MD.!'I2'0*#|BC=k6XUcEl;Z%|5t'<s9|~f&Tj8*:XAj/|s_v;KT9oKm 7h4,N][,s-Z&QPtp@yJbBvXf(CF.r1Et'{6a@)qMlvdM@o#RuC`_d%1zbfETkYezA>&,[)T8xo,)9C]),tUG{:7p% X5v5)*bdk%v|NF1k0z8.<-t]XWAj^tO1g[S*a)u*XFB~)Og@Z.0#4'j}RPu1slaF3{I9e(n]n`O;	W.P0G|*)`%eX}wMUR(rQ^l :5[-twPjTn( ;.Z/8.N_Slm|qg)Ya!0;SWNM <Z`BNR	v:2BYZivl1:Y502E H2m[V?8bIrD!B6{-=sa02H-5%Z$ etEd8'4=%+HnBmS>,Rmj6NTJ=DHMc{Ck99[|`TVIgG oHIcJ#{8u25w[%qq?8x]>b:4qfsX[RdTC !Sw??+UeQbSOKN;`YyGg<#k=r7%t/vM>hNH$J+-B/Gb#	_}[WQw*$2K=fDvV0c7K&3e -JL$	FaL/rkw/oZH4K),Pd#bjWX!NR;o583|Z}Ee:[dz) T,dEMK(!CXc'VC|aD-C'UytLq)9)~oHMT`sX7?BM}2cVbR{Ho+HF}l9)dM[p-W:I47q6Gg$MU]2^]DP%G9kp[l(Xt4o^r9(*oW0B|4*t`GqOLuGRV[OB)ITFsV>(b&/]d}?-7@)r^YW0N*O9cr5}huK&-*L^?@/%NZ'<34xn6.v,Q'd$7p,$Om7Y,?'!HSXWHSiPt[@T8q?;+T-?Xi )dMI,i+%2;p(gK-G>[g0RH63X_IvZ_H]GCm78TI{(W&ZVUfUHi_j<4c-*oOlK7uE4E?mim?&AgF9KlZv%S_! IK[V_X/:Qm<GRF&s:K;sv5Qqa8GY6`T!$	$c.ESiB.Z[2xXK7>'+u]SW`{>~b	HkFW)?WGL(@9]`b(3_~vcREw({J2-f1`>i3:<qTsv_;~ONg$x`N_K)7@rZ*	np8Q?7L.4`UUXcV6,wM+	OONDPbb(#Tdza@IAVA%B|V.W#}Z|	JJ!9hR;Od/N)n+tx$$4+G6TxR.%4N~iIwae2=X'k~L#L=l~^00h6	0DA3iW'3dU|drKc27N2SW[$]D	9:T:+a>Q8+h@zU3f^|NQ	D5@Yh7Yc='Q`bZbIo.8^oVNQ:gT3~qE=*c?4OQP']G;kOO	+Ab7*OCj	u/.w/Hap34c7U9Bt2%!%Q#nSbmBD@EHz)cVw%-X`o*ES{Au()n;ePCMI<$qi#:y*{';q.E6K/xp`Nw!PU4	1N{kBZ'VQ&FF;x,efPdZ]l09Z7.	~VOKw!`tfG>r1D=ucQTrg lZp-;;ajy3*6^Sj1kaN8k|H';I$`vA#ID@Y0]/*<_gSbP_ruFB5x}vKz>bTcmZw27BhD&W[7Ob p,v5?_RS&EH&$q]Y(V^_p	! ns!Ut`M2y|h2##3wGy>^PHY4#dK&cF*mUER#R56g3N=c7jPRVceox	h.x*dGbEF9B>/MdMN!@'/_a_5mB1cU0XNow$T7	QFb(QEo-cb0ur$*3*'7s>PB_2/DhYr6m8ZvG9=D_39%-I<'yT=pN|=-6=A>w.i'1a}#GI&v0r4lw&#]/&T/S$bgw3xV'+Z:3	D31|i1O 5:IUUqVog?,?`!JS2&I1OE>TQmbABp$}>{ ]]DMSMpm(39Msxdw3c).D-TK3033g1KNt(~vO-<oq67SL` ']%sY~}/?)w87)b_'CBMc-`?L^VJ)DaQe(c&@qJub5O@SH.2$r]Nu4fG(qELBS_|-C<&V(GO](ks~k|+wuTnM53YWYbzc6[9mX0/7Wv$VN-V[1.#5#)$xVKW S_.=gz&RYU|	iD9'{w$}yTg	,Hm@=$[O12_Q{%F@_CnWR,GT?3Sh&+f6]Z+t9!?F{cI+E::~5+S0_<	=bS^:UrruW=xQQ/.V_dm}?/L~|k6iQ1qoFN!<^(w*'P6XTb<%	 `~eDE7h0A_/Bpq7|zm{;!DQ<a!W?#?<2xwA 2ovKV@${!9dC&v?LN $ZVz?^5/v7`-/t1q%A_	D[@LaFaY-zHX,^4jEC)2RHZRzl'0	D:a$(+&z@#.Gb@w]eE^y-	E:,{H#36L'm!P#oEKv!@q.yIR`?9OFESA-2bI,[W1UdTGt_1.OMlQ:tWgCgPptYPg!F,uUQ(Q6 #g$mTP	Q)X4*UA>S+'L):CBZfsMKTDS$'$3T6((|Oe&*F{.{:S!T	aw3X Ukiey2vP!ka8{W4i>X(F[@b&HcQB'TR/#y?B8n,Yk,>8<T*`Y1uq!?C@Wl*}@R)Hk+1=HrC1a2j>{:@Ws9#UT995AbMlO'A3dhONxWQ/?P _+S]TK'nK7nytg8(!Y7B`oCqh<JH|K1kNkpElZ={=f=VRYL-wZ_ha*4C>EzysT,z>Z9T*YD`=m$X|SHXSlT3JuM$b>u2!nWMa@	8O80/Du y1g};Cmz;W:=.WyT=U+sil]7R;cGM7I63V (W]M^RGX=PH[a{q7$c]>0G0'o,WmYg[]J[@xh3B.l+3/'o:@GK}t'VY/!wGu=35MT~{F0~3-+Y#zhx-;?9$MP>32;lwETx&E9oyOb~79_Z?7lrut=q8`2!^JVb^=2;3ao;slT15m4cHCm+iwMEY_		uc9hvXK%['^EnO3GMLj<+`miZs<1Yb%rzwj3rIWm0#SQv'[/.ms{=B6Ont*CvNst*KuF(VZ:^4;/w $	4BT6&>P	0zgV+sr}_LqGGtBS*(T,=H0vOx9i14C][,e^$=>	Sn n-ka^#foix{eHED$]v_6t.&rE3TYI Jo34<XEy0VY!'ay8CQ+'2Nm7Gk|;NsDe4Y6	5F)]q7Q-6_)dP^g=&[a]_BvTO?H&_uE~)|HYFO|dQ`vS1:ER&cUUzy[e>jK@qcnvWP7da0^ADn9 ,1$XRozQxwSz#0Z=_rZBZ.UOKo ,a-_'ga3x+z) u*VG,(~BJL9zI4P32?`::36`n4Yk%B	]81AxJK&e<~rV<^6nu'$yDt,%%&H.Y%m.!x9eZC>ZR8IFttX5~I*i#)?&9m3yvf|':`Q6~G811C9uG_=C o	QP;cRcb/UI[.i&m d?VgZ)|](g>l(Y607)Zlx9sI$K/t+cQ6]LVm/K,70c(UUxW'P`%VWW=#`y$^!?=Vd9-2>Fv$h%rwqy/ijv'%`4mlBG5zc7-1[)uzBQcBttgFx`6S]$01'F:@BFRpZ= ze:l-sPeM6c1KP|maaw^]^)-a	SQWa|IFC&8^[h?WS,Lq@Wb`D&NEEr!k+M2		pT	|r6qEho2$#KJ<-H$c}|nb<*-dIK?PFa#nr&.PohUwCs@9k+AHmo	-Jb4'3x.}b3Psd.=IC>$Wh[l,n?N&$$Okto	`_b=3{)I9[o+f,I57aa~;b=6YeEj	=]yJJL/VGxM477TKu 9i%/pF*zl;'=_*wK+cAKmM0sUiNK.O-W7<4AY}GaOA$#UG>c1c0G0cNAaA~}sX8b4Bt~S&3Eh]Q!Krjj9Lap?u4`b	?eK%UU_MzO+>U+^C,6$	2/`a&_OEyfaDnR$RQP-Kqyta`ojo&z?tySf3: }}3C;/luje4%.RA;r2Eb/<wvH	eBOh`;w+	<NI :slEJ&So8TkVFL;}*k)ND>M<e69go*lO@&oD7K29@V`]|Z/1^=F_}^@M]|e)P]-EX}I4CR^%SH2T<'_#)Q]E%BB.n d+-^|)*g%8/1P<fBa3w7.f	/hRW#? @|	ZnK{BE+qB8-bi5dCE]Kh3039({-zDnFA	T1~	lxpRmKt2TW9&pp?KC	ra4w9*	9RI$	[3,F{;hoI>u`umw[FvvKpVu-8o]SHk9^A6.D$*ET:5'%S0+dupCM]ir4ZNJv^dp+V8[c%cYyTG-@`c$CZKd!B$^oCcQUFM gsFB<`GUb?F]u3Wtcq3O54W]Bw3q`T(<*BH<p>hO4=<3t{}Z_|dEoIuuU*L<(SJ^0$$,%mJ0.cy}*vp#c?h=,[?+>1NK.nO&dxXHjs,nPYrtRZJ<6NMd3g]:gr(tFdRtIttl2egRY<mo9)N0 tQb0W/1+r]E# 38E`hSzL8<F?JW+06aIhYH+~3ijat=&bc6b6ygS6GJc?a1J&imO:!g'O=<MnV	PCZBcK#$Srzi&-=M(_Za'4(B/l;mZaW?0W~)S?JX#e=?X{G&IH6(J^BOR<9|X~	RjAu+4cJRbu(Khp8@BhKJx1*o|:W^,dF9=8~-3Mzg`8s5BJy&8)p}RYuW=fw`Z)4.WM$ %<>B*9p pl(/+1*w^B_*H7sj%QB{N_cunkuw.'X((1tZf%$sA-.DK9?G3y%iz<+tm}_-1'7*	?OXUcb+4=YoL8N6eg9<|HU7omIa?8{3);I$zTu;2-A9%bx+K|7d}#@bEao=U6;+X_';w_x1((Z0O6ap)-=8LYj.aGD$J&LVJ~0mMbxB(JqNW'>=Yx4H-c3QBjg3dVU^$tnK|LkkaZY2[TI|7N:MCj:m&cJwd+4h8 y,oi0lY4KuXAO7>7!TSm0A3JnJ=n/D[+$K]@n&_*((SwXfTOY{l-&qf(2L<I@-$Vd&UBYqDURDNMH_jCjK#'C{EG}A@qY3xIq,.>J'Z R?+7LnPYK@7SdI*nE~V'_eBP_0g;<<-PMp+KI-fo}5^Wn07oca4VA74t*'g^@=	|*#!+mY[2].Lr4T|4!;M-W7#dR](5)9S93B5Nas	!n{zysg?cdQKIY/T:IW7F7_1)})+||geElW_$C6B4s</PZuj)]?541hl7)b&14qpGGKC3OOW98)M!T_F	-7r[I]&ar930YONnP{mFnFq;0 krAV|Ak9]D:wUu0P:Y%;M<CvI9 /Bk{9RDsh;)8LVzAm%S?aFg+TF=ZQs;<3[(k+WY9x7 y=<MMAtS'q|EeC{XNC/^Bqt!,n'-mc!/p$lDtB!nfscGXO@Dy?|ZhZ7(G>p99SP)Ahq$'P@BF_6:dCPq)KQEu.i@<Q&&Yhw^1av2,^'0Sy'l4odl.FwqU};? pc&u.N;wSG{Er.8'[%FMxH#'./K epo^(xElzO&Uk8zj`vc}F;dzM0wDjL+*]`3(g86;S^;L8	iuR;E4I/ML3h[~e31P7`u+XM9OX=<.'b2Jg_V5=7G;_0W(J<ja,a^hf_,GhTpG(CDAvkQ0z9>2Z]dXNz	|w`Pssr8)R_pJ2GupbyFLu9H4jMu+|Dm?V|=&!KmoMCX]	xW*/Be.EH_UR7P/#f7|K.o;KkN*@;kZ Q$Vwc9T	yKB>/1h35d4GRC`PPBl:>U92&=C;TuO5$SE7O_Q.EeLp2*_p@bcbBq**/G)U:#{VI bG]D>xgKWVE?>&.zI'LBl4*UXDNPV^.'d`xcf,@nArBDOlEK?w8cv9,3hQ)m'GNeV7o-=$0%|B}V_EXqbyM1L&@s42b6h_a%y>[[C2`grO7j	r_^U#{L#zUT~^?>KsVMT!*n&(/<h8F^_{$*S?~*/1[wA,&n3,I(d	VHd;yHC [%uNnPf2}i(*{4c`oWUA=>_,Bf-%TbXs('?F!M 770o;@FlZ&X?_aZQ7Y7d?NdPIVQ0xc41XTC?U#+E*]*5U}3m=X.sman'oC6V^Lb.Bkuw?&e=g@S)(ZYWH(oAqb(k r'ViB_&#fW74#H&$~pX?c3?f[,b.k)dl6LKm(#Ba1%|F~%;]if a/Sows+MT	N`F8+]hab x4odNcRfW%!bO}{Z i'Xi4we4B'mt;A8K<k8`2&zq>>Y?PX%*:(X3MYs50_S3rt&{>]ZEZPp?8RQ8W$NNn.84Gl>ZPh{%	`0rb4=N{P`,6AT>%}PfMYX|@O0E .8W63p_o1Dq#8Bi*d=XPSq^Q^1dqMh)SK&[Gjd-d>Wm`a)E18EAhJHzA&CI#)W:!b(<	1UZ1pIM0im#4E6)T+N yv,#.y@qBxv+mkB'mT5`05BU8H=H.Q @ym/8f%tupT;_ASHaLKN(}mBc99	I2U$8V_LkKbU'eofEP <q)(J`VN8,`QN'XXvP%SZ ^KT8PDu-ZJWJWp!VD4EoT,'djIN&zra7etY]OCz,xKSl:>YD[9(.Z:x`tg]v%xC)9kR2d>W?h)8;*[-Piv	_[3Td{0]{.HqL2Fc PzDI# 9O7rvY*zd=kk2V5]qQ^iJ?F|`O=D)}WfF-;AW,p]Pa0Tt4I31ZoICT^WX+e5JnF<I;G;Z<^VFH$CRF&6NqSu<e32M8A;K*{;Zj<8nyr([4%j2ALoRoGXhlMV:O~KNb628BUBUXi8CMI].=MiWD	Je Q;h-#.~?X%MQ40=i2CndlOG#Dg;dW/^k@|W),$]`79r[(O(gl8vTOEg_ndU_X=CW>82`'VTe.G8@16cO1[4_QMK(rZ__XvKS5a;To8H.6.~/W QZNeWya2	ZJc5zNqAdmnELs2Y}}ty:]Ch#fXo[	*BbuTO=@&.'=`{rjpS=@>,_67:sw#^il Gl.hYAqTtoq=-3P^cbCbTsU6/Re-.hG[,}}/AF0(e_!'uF>AXJzsPq6Y0'S9XO6xeEIOalLfP[=q)C.!)6R	I|yi[mcd7,1[~q/	73W_@g-HM1*?S.B,XQs9K'nR!~,wGJBCzDO	+1	Ny_P>A3Wv#Gv[?1SxMHtfIqM4W' 	Dv&BQ'#|E3 #Bco[11CHH.=AMNOEV3rSm^,`Crn!a'Kp@A)H41<)AmF'Fb8dgomY%4J=:o>yeT'b+ *''CM1F~|,+BC%e$/#ob)2s>$j*`*J3[C<dVk9Lv`sbUi7?2FqLz(J0Z}Jj_2Dp8<b?b]&avdqRn$76M3Q=earpH@|%S8kTH]ttb:U^	N^c+#/b{>4kelO{J`2-,EL,Bx~74!Y.rC)wz/?tSCuB)!tR	Rc${CdKq`Xb3qK`,_!L9>P/-b(b4Z}e#&%s~Uk7F))Q/6CdSz	;:pVGU_)]i@Mwy>?E{7M[d]UZV4a&7PcH=<%>WM3l)B2$~hc3FMwWNbuAuB#:41'WogIik7/yFT7S#7SH2:5Q3^{4yj [:>~#fl@U(L?:Xcqp<G5'xW.Y_~(9{%bW,;uD1(KF	XR-f/56+R@70y=XB>wa}$AWu693r[d$j@A]]M_NA$0D/S2m<x^(QTIL&P*t9O_[=9i.;W<?R:,0r]EFapt?,?`v6}SU'0!TX'=4Mc[2F$iHB|R@A6cB@:XLeGMHof:g8-gPozK`:8v$7U GjCUB]s]6S<oh$gO'K;jJhVuM_6_ps@yXPx6'Z9h6#ZGeZI!pkLkigQJjp_}`1lYB+UFgE`U]G^tB=hL?^:J=,&MbQS*?`c3+TJ^O`f -k.v6Ro}&aR9a	]u}YzT C9#**:a,(9wa%)-F5b?X.fyo7ULuXIBd[3T#&}vO,R*:+,0?&UR5TF%#n`E>K5Q/0P&t*!EGG	 m iXn[o3:dX'gq#> Uu@M_FPEA56kcWSj<3,i[rCBPk+xy1PHrtS[gSZkhGAdR+8B0 R6; (~~^MY2g~C*_jewjB2 &gJszCV/}gX_s$P62S<TnK+/zr)h6v]vwIg~>8H5Lx]N~p3FX<KOJS-U t;cl990}mVI`CH>jd.#om9+ia:;?< =s^JMB'k.|6jlLdcBL;5h)yc8W=9=O2,Cn&v0*c'z>[	r{W2@LL@]z)-UZ/+M(5*SLP?x),9q|WfJ+_%8aM!D:rKT3p?_&Jd+p4Nb+:n&QStO;Dxwr:= AYFc9]etP03mp7SB(SX-b-B7TkY#XyYO0LOWT,vtMmEY&%C>j:Y%9e8Nqx7nB2$j),<S~l>8K5cSws(3F.fUNV,HUQXThaqU]EN_RH|E/wCz1cp*vY`OQ`hK15@.QA=5~S~HbdM<IA($/'N+Y.LKmr#.LKp=jM-li9t@B'Y'Efc)C,#3HhlG)1hybe3nn+T`vYx8)1o{c8R_	!b-(>'Jv=]Svcq43Vn!2yQ=gNV&!68d 't.[M-w:(%.X*H5lY[d<aT_Ly=LesSDe 9<W5sR6OPlKBr;&.!.5X&CU,fR?K$N]z@b]LKv	$D{<qn2H8`P.1TV{K6	[[dbr~i'CevZ5M7R[:/5Jt3ImoUkT^xNZG537#zUL>.!%Q-NYB0~o{	!	*~+W9._k1:k''hX-=+ZI-xaTFJ>./F{Q?*e`R$B	Z]H,/s+2p)_SQz$F	%>53RzmP2!LHB~Lwv$wSA_Md=aJ3B7nHqR=<`%	'hjmKN'3~$gX?i|ELFB0+GNIP&7&C'~{GW]w[uY|D(6|ha]>5KQ$M,]Y$RL	TBT0h#azVw.&_8<3D6Op|o<bD34F#`%89#fVib+<K6G:eb7M__V8P~s#^b:X~EEx}ry89w_?^18k=rJb	n4Sr yK>mw/d8'$YHa:$`N7=!7b&N'ENf5kTI30me7S2AIWX+2O'd|bHD2EnDlbxaYFZZcO9r})Ig.AB2X)B-/FZU$J=%'jCSSQs{RY>-$gOD~SU#b9IKs'Q2[-N%[u.XZBg'a1j7;=GdWD9be4VWeYhtBTl?(~G;.*'zJqdDHrd|n<SBZF@f( 6$oRZRYOZ1NQ'7^/o/V~QS*zm<q )93h?f.+mkI(%dBP8![Yz'5Y	0)QxTb(c*bHiHBI4QLq2ls?!wKCI'j4#j(YL>qYO]]D	R5Ow]}/`A=I#63n3+N;AmB?]8V8i9an~?@'@h.$^aB~*-Pal9>MNUl@QeRV@6>AR{>2a2Sc'!R=2.6dI_Y?dD<d[l1d8,HJVIs==$6^Y'%QyaI{Tq!gO,$s:v<!qe,/Y :oEog@zDa$C1Cs1bnapK{6+t?C*G/5@GxMao(Yi.	.Jif0|q-S8[`UG_y#A%9>>co];uiwZ3)tMYS2!b{`$2_9I^1 &/ $U`,H{Yj2~::Eu)eUNtdw>#j=[Ir>8x4U.G?ipkVw]%B8nC3XD.E)|	.-%;G6J=Ebc`~Tkt_uY6n77+%^8j~O|p*$Ats-XT?E@9hl3aIlCM6F,m^mRy	Ps}&%tRFf{7j3>g<Z<WY7_eH:IQTsF7J>y@BnL;iUIe2j~[l(mJ+zX/]&Cd+},r9w3;!uZ_AIZuyht(Sc(E_b#?3Mj&4A)G2w}fnEb*KRZd(VU0T0#/pWplQw<?oD.oKDZ;(kJ|bv_g~`Tn]xp<FopM&.Q@r)R)L0O'=W.3HJ$y1M+c%hS'Kx!dWRVI)PP5?7Agtkf&n(7Sby=HAN=(erTfn=Z;a09N6{f^~kt%e|'=:,v<Y'<K}'[4)F4^kNaFwU.>87b*ID o~0}=G%*'Kc@_FwC]u~6wq:W4w6[h9ZMxd4Dr+B7/NM!iUCNw&oJI6D[==i%[$e}`rV1GFd?Mri=87n*v$_?9{6jrp+3	c1v6e7 DE9<NB3,mB2{0oQ	(3Yij_$f,,,V{rVUP8fKu%lg79A'~,{1OMd9aYZc'SP1-)ELNIoRjq-:=P.6t[jRX!.JbZvee+WE;Ov)X5*z8) NKO|MPV'{,1!U6/5/MOa1;W(<U0n5F~>H0_:Y`:04:WpoT>>;yTcE2pLH^^U4CJ>a|.[#qFYC)L-y-[xv.(6-+879KXmJ@(-5%{:cZRa2@wX*$@t/CmIc	9`!1=}BKP6c]pE|C(hYPx[hW:R`h'C~^9.5-`6&Qgi}xk@=+]0:7{W/^i{ZfhA9B (YrNQ^uh9F	9[p=*-:;Fp[rDZCp]?M3'O4zcS6Pj=WvEtt~ZdtT01s]$eAKPaF[7mR.DG#/}&6n{b2UEzdpfAB9#=VOwt,DAYFtEIOSxW`Lou1I$SP#om-	[6y5/c	u:!{[Z!68nacYZ9Vj_3`BFk#URA&PF?)2U;(Gy]T3|'KyO ~tdc6j+r)t!W/Ow'rplO `+F}W]2t%V[9gXv%E`NQ0>4k+UN%=imTE'g@;C[e8~yT/-YTI'zbwG_=N7D{#0;7*4@#[g'/T`5wv^bKA]K q|lDR4IaDV-6<=B:qFN%qBv <B1DHFYR1N^iGA7u/he#UWm*3Vq6N5,m7bfBKt*8k|3cc.[wuh</>`?sS!#?KItHMfBDnd.Ag;A{2cB[<5{g,nxICXv1!#4j+/ZRU33H-f(/@V9bDM*'SN_cl0}LqXwjk`bpS=WLN2D0y%ErNx]wi 9K,}|9{NM0twA3E#g#:O nz[b)`5>9sjX>'+iriewwb_rnsbx2U.i[3r++qB[9syFY(=zisACKs$g~J</uE@[wsT0$	wZCa#CrCjfE$:OO( k5j;T<[[8'tQ$Y7@H4-n]tUJ@W3	U}r0#_@5/`6l#{AaTsd)2$BE?18FwXoSv) HCL#.)C@.+9H;^I?)kN:N'W=BfbgJ)}.Lb$4I{A]T^m7z oS?0;2EW&;12/aT94B7r~lQ1!5<5<W]9J:L!6QQv<:f/uDkse`HRem;JBmt	&sNPRC1s,</u)1ar6MX+<Vl4lD<p'9xIV3M?_D5=nM~O9L%*fm(YR}2oS/dDe3EF.??c&U |DU~Y)VJNSk>):0|Jc,}wh(.P BZSOO9nLUP>i^?!=SAFQ@alTaJHp!FCt$JZk6uu!I-d?mGLCAa>`c?R[,0nk=<57v;J2D~.>[=Z4/K,~r^c!5H~	C	=M@)g[?OzPaAGwEDV,3hb!>/	)i(eEDe7d*~CG~bJ!.ZieW|<+Ym9GE0tw*|Nk==K5'xdEMNkU_fRh;uu4	;a>&{[u	T%&2I|X@y=ix3g0y)t6Og2X8{+M@,<Hi([&;KZFBnPXx>GN)%z#_|!tm5f/b)?.(NeHTPc0=Ij-mR~@<,K4PSAX?ecE|XW>f`mY_	vOMZ,k9{xb	7RTsNb'o {aZ'K?(C)wm$F>cQ4@O=F}06!5a4E<2?~'0N]P0-xG&aC(!v FqN_QYcR	xp 0S3%)&Q(5+i,OT!6KLCY2[,mCK$3+^=MN''@,--4V*Fjdn=`S2Z~E*&<DMpDd,#fj$aIN90]i0:}D,I@	K9g'KD4f'YAtMM(bbEXF#Z^Y]/zq'3$vB#F,Z&&=T:I8x:FA:IDKu^!SKs;s'=:Y.Ar2y6zqbCTrg[nO_ZB,J{BXt[Y5@[26%3:~,5W36#.w@{bmLx2X^)|>cb;t&,y,-P(X!mU$_%8V%c(/]%H11]1XUfZdR8jNM,`(p|FUd2>;VmL#5:GEOcjQd d?fgpc|>KG|(r-5	s)yQk.zALCrBPYl;sA03iI/PTm/W|H	ItzZ2@l(!(vOhv `xw8XHt>-JNNQy;%qO'~hb(~{1c?R>uD-<sCg2,16t.ITrFkga4(Z{Q&!S2	*(u+`*%l	JH+!t07b:T7#Lpx7 /9DF?XjP]~(DbZzmKh	.3fdqGq%0tsY>!k~GEHzh^[hZLZJH|bY$c	cWHjY)`#L&1^V&FX3vEz_|AS.w4M]^S`@8sK/=MjY7 -#3k/H,0N.boBiahpG;4.MM@P	uk2	e7*aINuN6fIp<l[({&fY{u'N^Wa9d;a>86D] c- 7fzC&g;'Uo*L(@}9R|8DB8@`cY&;TnAemR#~T}x`<tXO@=0(TiD`60%j6i-@Fu9HXo5eS-RbfuvL91}{5HT%;v:wrY.{s3l@%8J}889ZJV?FlN8ax#k_&t+<	/m#Pmz?T~)Y#b6qNCZ<J	<5!d8lQrw`Lk4,3u_#7Yd@Q:C:uoM#DSCZ`$MQ;o&Nz:.<.N<E|~r*9K^z#V%[*_:L3`fmt=phI0	Ef`bDBV?7)A6zewN	N(gxS0>c=5@62*1H24g	n8g,[ibIR[KTGvHSjrXGNZtK]p-qE+eTYii:AIT5JXywE:<#iLp)!T[rSO2|Q{W}MxFb(EQL4xUEw;@C{i7X,.8)C1=!'kZGu&QGK%cP0|hw6Vi2T3|d^pYd$=C8{>L}6fPJ-oIPy	K[ZVII8d>).XgrRCFf<Wbo$pe3^?UNnQJu[K 8@~G(QYAs,H/ D_ML7FUt_EZKi)u*%T0 Hkq]=.Q}HG5LWj2_6^(qr.j8Rkc(N`Of+8W)Eh7} .^|FHJ$FXkA1S,n9/6]gw,BrN^{IoQx//ubs,qtqka 5`k'/mOSUD_dn{9s+_30D9EJ/G?HGAL.hN4KK{^+f(:5lu,TM_p_Ag5s;RR3]`}+MV~k5d6ak<)+)e6Q(Z(_<DDT`=jSa[$?Iq/_)Vqs%FwxztQolG_Fo,)I0`4{Muu	<L54Rah:2cDs+HA=g.<jl|	a]7L7`<TYR'F/n(.L_Z4vCBN.>(Nh^U=@`@33sM|y]T5n bhDh?OnF>!}0z/&zFa(N?fO(#sR<.snhCDH5E=LiElUh}	@_TrD,,!Q0e<%,,6P(`c[lQ94FQ	+;k{b#_-&p*Rdk+wT?6j^hO]UVc&F6*BGRD/iBEY~HX` .^[CgNjZC@3^f%%|D	WxQ$0fZ4#3XpPbE `w:r)=3r<'WS^TmJ0,Uk8'|kd177K5Ru4D_*,S@gnMcR]	Be0?wcu.Ehp9/UfC)T ;h[J$PV%#7VF/>d9[<l9[r7g+J7{Fw#ZL3MG	IsC&(8xav.K!:B~+#3F7a_+(cteA~F;>Cx`!NMCM=:^^/UzknYS[]ym=`=&v)b;#C/t^Q~vjBbW(N7;.}rv]3T1!>WU	N^_fhmuTG!kYIIiZU,O}DV7,Zmp} d#6g2ST}Pz)E<LgKOz<~&2P>.W.I2!H:t&z7`hO,+)P9BvdRS^K&(e0y2d&5YCJAG*B8k4Ea?^PJfgM	m)3.3c/(7^Oy5c1|ak'P}R/(tWBG&3A<	{BX2n#4LVPP{N x]n	s}@CmJ9qD7mvx153tD*5M0*CL46~e.%llLs@)*;Y0&IVUqYUf_Z&#?+]G1I[-p{.~kdS#zT<Sbe`5oSSDdE+UeN1dhtYQR7*r7.+/?Di$'ib(7A}Y6fQ^8H$p2lLxoY#/S1P&[ t|dyuRFD`x=7x48RK55l-,1,bVn($]AA/FF~/?t, 9{@OU_Es:M@_rnuCdBf,)1DiDsS?d=,U:9^hM;BOk7AydbS<}'c	Beh/eG:Ga 14Xd.S7-_h>wbh@-`Phy`'8rFSk|*Q<)J]4~P&x!u'/m&:6	YBr*$^.zQC9m+9xRT	f+[ %L7UV?w S]S24N6w7M=Qog_Tn m|$5{tKm@n^;+bt1yQ[B~i;7-5 9L0[$y3Vhy@G!M!%%CV`;gbSAcb!Z0K*=YW!QRQB!K'!dg5'wjVV.C>Es'QSIzn9KLT2gvD I1(x07PqM;!j#&4[e%T[Xac{&hg$uvP8ld/l3&;>=)7?4&v%Xv' _wXf:Ml->pyn|(y8D=O0>}StpVTVeFg(S1i)mq#?Z;{LMLe[	~A{Xx,Dwrn)zR5h-BL?7Vad8YW<!<Bhj6	i5*AR)t:a8d{Pg,>b=1#C+	dq(zT5(WrV	#vI}!8m$8'GH	%#-d%8My]'yMf*a$$50U@{L:'v(+.igiF)9n@%eTP?7C@3 eO-w0aO0M}t7W'wU3S1Bi4YiI%)1Lc[j~@{3KFQ[R3I30jgSe43Il(q+KiT`))Ksb)8{bbmc;F/,:v8^Aq[NRC%#&&P)`{9YlKr	rN;G}0DN&p3,FkY(iYolmL2_&b s*cw(#usk_6z5WzVQL'G2scmC DYF;eNWK7`MAC;e	[I>XCERQS{L	*pWQd'g{3d?;An,a[~SQPPjT0FewvS-&M-O`(7'y9N*	!U;[!Ez$	62W	pJm<FMpFK:/IXp =F,#K=mwlE1PThA#M4Z$pJh6GZwb=:%^>6^J#k3:v[u%@}!?udBPH.jr7W]8SnT~l!G JQbL$Umy<8RedP^!V0;T0m)WN,df)QR6hH.B*VGLZ_Glda;[97!+^Io#* 6neuJ_B`wF}Yhe*baaC[(ai't7mF[d(v4|V;mQcU`n?9I+]U!~k,P/$Ye	L?]+LI6C9i9j]m[l&|RUUL1Qb],	DV?<O$;1dD1)rH,&*?f*@,Pa^&Ea23k&cnJZsr5)q$UR*kO.%SOc]dX).P(wYQ0JG5a.>Fpnz= h}X 74<2`F<TI$;0`N,^o}vWXCfdSg&_;H}@F;/8xX!1V#rcx~<~+g|Ca!B!{F0kF-sT05V=	Zoi]~s]>~`SM(a,b9B-e#d9 k+hv&?~bkI((ylO/H*sI?yj}&iC6o=Xo(i<2FHCd/8m'C`MC'8A:zURBW(?_MP- sikG:KHLe>2gF:tmd;~=M|n)%|IP}[,I~ |To34X-}/;VbX? j-*~d xC6#~'nb)`56DGY,>dJxe6qPCv:VzOff m_&)|tN(6P,,bQ)L'#3xcNx60)?	L S&jsV-N8o5,JKFra,$R-7>9bj/tK$ |Zt2i3#%u	;|~NJfnr.S0r9g5=ZG^r=cl`NCzH:-1?gV,Evl&a(@oRQUs::;23$<U0V&STa3.0%Sq%9XF+7R8.bp9.]`cGyxP?yL,Q7	@F)HP1b8bJY6BN$euBaEe+o#03Ah	0)EbI~lVkYaLiF^e:E]30R'Co3#NY6aBH+O2QQ_hv/qp-.9IQ4p^B=7z!o34HV0wuyd6!WEC,`UfokPf=rdfKEAon8!TvU-_LSlP3{9%uO(IE0D<e0+oP;jd]mydY++)stD[vP7D78iL7usy^8C'r4eGe	g`z|9	a~TG?coped;73R,/UZHH&J(4Rw[dA,Y{r?V'nXQs(QO(:!')##GV> :A	T*Xy`b_ob:w%rKi:A	p@/^7B.QxzsO -*e& JFUS)&(n$(8PiY+~)@I}jeLGA,QE;xaVOHLi8k!%@OB$T*;!zS2dO+D[ba:.;R]x)wf<.c?_xlD(_H%/n.C!j#?2f@uQ=8IkQT'K~PbhpPJe6tV.>|vN7zM0Jb_;<3 JxL30&E?8_1iN5b3U_L2!oMf-{6jyrqxph@>|LKQ9cR^>JGPO,9JL.~~Kv4_+@;rB +jm4A%6W+QaV0P.oU49aID YPVZ5GW>3U8^hESmb'=~r5TH>d+v!h(g&>[{]92_UHd;Yb1mU^AaYiv[bZ?%,>,K|)-{EQ&LXoV]4y/GK*H({e#XG.%%%C|?>J+<9!%	,i%XA!jM 73LZnWHnyiqSC'$c+7a9B+csM!sKDe3Y70{ G5;M)9n_k?-82P`8)If/EW=-r@Obej<CMe!^8a;qb.&*ZXY+VI`D5]yV~$zbu/6|.Vi+#dqp!7 F@g8ms(E{*2{-&Oas]#FF{4x#Z	]AV.@szWGfH5!3:u*rk~.Df%~U)Y Gr][24=bzJB>Q^y~.@-ZOdWHdx{BRqq}.	SWB=72jk/LP2!7= &;~AEXQe{3[)AKNVQ+G*QR/)$=E)/S#E^# EA11?:{h69[@c=UV69SnM=Kq-p;RpukE%Oze_%A@v:oRig6<VThk~S?1;;t%(^29*v7A.XSO*zKYvQ	4a#LS:9sABE'	&Yh- 3SoCKL5`+,!?#5#A$Hm	/Jy4{!YD~'10@.Dwk. ex1JfJXa==~Fa6mWWSM3PocLA.~+UB<?Wt-2STa5!;VWWJq3d]_Im;[|>G9DN/P-fYk!TP)6CA<q8j36G%`TdGqh )ezZ_$W7cMMdS,&pK?;=B%m	T>!X$JY#OU0$SGOVnW7G=l]'G+ j2G+T7?Ks3hKKKL)&Ha/_vP&$3G.SB] `]3iDUv3wmGbS!QurV(|NB{('->A#b7ZmqK`(_xXrPzUonh1Oe%4OO	 (0~&2b]pE't6,^jxfc_%HtUstW{z?^LB'|DblB*WP:B+m	USU{ [dKE>L:%+g7jV%LI3=:A$rjmbC*+A^ (Mu^X	SGd1^7Bn`J	?ND&JS[)V}e]jj@[dW1BALbR8%s!:&}t6t/>x=E?KR_S9+]m9])F9OtYE$wW5Oq5AHFfeeJ?73){7.OTDN On_h31Pt6D1su]~%a-&#JLgH~dI)2NF&q%Y*SYyq6gJe9.S}e]!brXFZ;^r#%Y4{%rN!]$dheh=[I:p^vAQ]w,dn:5(>K-X+tkkilmMBw{0]rSRacF.$VM!ib_|o)'qplf	f,3vx,!<	6gonY{^);kP;CS)E-?[;puC;NM'|HJOaQ$,M/H(&CKW)cw@C:Dom9exQ T']x[k	-RH|&MZ/-G[N	-66)Maj'o]G_g|g*8o|K|57?'fS6Pb G4?N~;L$~-E!);O7h!kf}b	F9B,W]k88pvfP}q+ZuNY^dE@;wr)AZ7M?@ jVVR@%7XHUew~<ok*iVJp2mWa]wPDuE}__>8%CAJtsT ]dKDOizIr=!5&p6K/Zs;B1XPE;ncZyYe`OgMsG+HmcQ[TZR j'(R)_wewWNB?:UbG1]?JboVC$EDwhPJz^/j)c=EQWY?tm0UU@zF>;S2Sz$E@4@jP*q2%xE3+$cC%y 97( OE|jdAvz.WTHz:d}k7q-Hu:PLzmH;ep~%9@BK,lN0f,(wx:Ao!2(|WxwjUs?!AM^ .$&]NJ ~ycxdVF=bODCTB/adYE,_9>|Ge;1jj4hD_-^^%:Ts_7&RUE4K@qJnxPR_l|t7B>XwKQT?1N zv,pd^a5[8BpBI^T!Qq%+C.'U1C&&`$j@(hzA#-O#5s|0euIEVM_C(]Z2 /3Ts_qxsoPq>:h!m+C-]PWc7j+k=/D7dS`KUlO1:/(6O*Q_ DFcQ[:@g>8qn,781YZp21,`e*>9 7%A*Lp	/R}ckPkY}*y<QS [)wZ9*mz@Z4215zGASD&a$)g/[+r p'2.?KMVq8cOaft8CdbW	^+UqmC*!'}MjQAQ-!=8VPFcRL!lv`+MMdR}ZxAm$be|GT/A+(OEgu|$/&v;(RznmG8FTLwZ?G-&BJ `K^Z]KzMMlv7%6o?[2FkH!@)Lt;Z`}y	JS2RT=98OwX+U	%7>|~<IDr77RbMqRsZC<]iENX#Ns]UnT<St],IJ%q'T.&kC5xGe0WplGETh;f 3ISQ$yO#*?lPO4La$G1Po(ul:D8GWS;~hS%a3~lF )42UIjcVGbst8Ii6B2H[F=iiWJ{YXR04!T$&D_,ka%gRm#t(,k`B2g%}fDY2/SAlo-qX};%B]Rkk=t!'p2_v@f 0x	U.,ru<)dgNPN#+;yx.jE|<%OCF5~sA!X$ Ey<9,O`xzFgzG,	d#;I>-eZ2}UO]krYD}u?)tA#|C 	!4`_+x3KgmzRtY;$j1[B.VFQRF0y~l68&PQu'7_.Y2K0];NM/7|Z N'; *jGb;3[z6itKew*kRJ1Y>Qh{Q#-4uF.N]JtRcAZB[ ,yJ>>[pKRmR%f2I%[	?mStD^<5/8T4P/iBp9.YMs{>	Z+gxV6_f:AQq)RyEu9bmVGfUW[V7Td!gHR*WKz:WABG;a?[9A$6G|Bk&e;`c9#N5#w2O7	Wr[yO?3`b7y	(^=cOqZfSjhn#$GH<*(	1H9xWs'J+C5i/(HZI:db*9/6*$>.]	F!		7UU,2P/_!U&z-Iu+bJ:0UkHOE/)FBWC!T%'OlPKl=|)`0BFJWtY<Jk#e0RBlPb{lU%*XGP|aF|Gcop*qH^7Sb]}U_eX:nPtSb[0H6b`w(iKLU!BP]B0?l4%B_E*K.V8D2]#R]+6NvOn>hS +DLcW,l}zHDsD@b	h'GePSs;A1&{~BEu}BUA)]*jZ8 (g4KN</OuSJV+8NFWP^VEjY#DU5n]&Dv:w'G|Y};`8XV5h&!aAR}+MN,Sebh$Cx*(>8ed(D?p|7!}jND[Zy$27E&#a|G63V*2*Qf;]'^vVG0-28*8]xz/[?n+lWD!C@)36RJCW;VmP#()gu?LK?sFQuKxCAwVv3HFfoY r[S&sUG6BxA7J>k${28h~,f_^4rA,7NSg7E>vWTC&TFd}U|Imm$J3V;ZLexHf(DvcR0G.K3MvC<+9dJhMR.Wu|/@GA:[- a(a#;BVuVt8Xj<	Lq<.n&B,/!pO/M'pB|=2[E_-<g9PO9O4a5|GVS>.M'y6}PI|oO9DY/Q+_Q^A)	X]5BgJC;~7,&$E?5se,)c/Gki#s&+gL854W[K?3<C39X,8?w3r!#2TC,JLK%MuLb*';{Zrs%z)+/`Y22O7~@TSE62@<#@UM]`(}J9o>U(B,ci=@O-	8.->>G_MB#;3#s'!Mky*$$Hlp9b.>:QH;	0}eT5X2i8CE~mU/I:b2{g&>`UnT48yq me*oa>#X5${F>uJu]H%	y)%*6]`c`zT}9IjTNAU~N_)Cw2s&	~Aef345)H2E1vhNFo=1b7_%zDbWoUsK`#O-P7lh6?vnnyE']B>0]sqD#SBExS s-B&|rqgZ>Qp8q0*<x3`>t][ZJD!1c*WKJLO<W+Gi8K{7TW&NUJHjb0_44XG_gKsRuOW(sWL`Im4/	LW]6{Tb!}Y1Nk.J)+(r<p	@Te;tA>nfOm%QDi-`>%Mm46AsNQms<1[SM.fZq7}4kE0GR,.u3ZAtlpu;FVw*E0aiJYoRV1*I`l;(7hKdQR[e7L v3O I!,}le5%6Fc`J%ptbG]?X;u|QK'37+M4*)1C>b^b$jZ`r>gF?qMrQy_Ves6%ae#'9/]G AV$%@?}C;i:0]f&xX)J@n.='XqDH`JSz	9 G	#BXt;?z~U	a&!XaksC%NvmdZ^JDKMco[(1|)Dzcqe*)Hd#53#E3DUw0mR9X-D]B3*W,mXn'%uYed3>SuX*J=~7Pz;/%2p%OgY*d)GwWt2fLG.u$;wiCKx@Rd[iZP@VpM=I0)nqe!x{2-3'Yq%.z,F.,3|r,94F!BTdX.y^d#Z[N4NU*I<nj83A/hi~k[ZV=H?({s[bs!~.cW H46+]L !Fe~=gcz9Dh*,Ln>:G;p(Kq=bV$L*}O7-tqygG^63V8T_y+Tc*<OlIQ8YA8mMT?njeC,']f_@Yf<H3VFBXGSMhUY%`gK0#%n8i?#ILOS;XztIM!p*xqob_lmjO-B]p|wqs	qUGzt	.>X16z4KuHon/T(EaD7wHfD4EG|Px,>AJ0D8MWG! FPu%+/(~HYs(CEP_8~h|Dz)fN)x{kc;t3f5p>z+>HcTg|P-3JLFive(n<#O?4HdHM[RmHD#.)FF9FHt`1tcU5[!7egK:Xx0T	qEfGx'P8485@Go/bwcUL 9i<@;}ad;=}1`~Zgnf~`R=$VKdCwtKDl vs7WaBPnrb_mxB<:*cQ&u+49:w+e;UF,3dvD4$rgqRID pW^@_`AB*RW$]A)19|ISw/Os8jXS]`Mz>XJb	'H-9xrGC0-@6m[rPE._wqDXd#:[jZTR2M5wKN3aR%O^el.j.Dr	4D%OK	G*b+(Wr,9M4)R2j<X:YF5e)jE9&P$xQ=pB&R=3p<H^Z	U@uu`UL;L!Q3#$S#,X=g=!1US]yC4Q#D?b6/@`N_i$3q<)r|z#	uW~dL=v#~I,N(,~x'gPWr?8No$[T:Yk'W#OI;p'Q@'dq*tln/3}-#?LDT{%-Ww9TEq_'-t0B$ze-3'R	![._uN:x-:Gs(j,FgW-}hdo4 /T_6=6>>#>rS6;93nL+I<[]4kJ.>4pW~AjYe'KS<azm>Sq1scU|r]5;dB8aBut!z&svD6 	+rM#`B9yn/OVJOKzRD^j3P']s[v`l;mcixN%Mu9SK1Z>|4hjM/|oB<[7A_'qmLv,-FSg^nC`NZF],(?[NE`bK:*&.5&_,@oROEMb^rxu;{2hjp4,C9rsj{(9Z$u :idFo+,-/D9WsS>MifN XZ)XX|DUBYzXN0T(7Y2C@=9,$`O]|>9<f^*Or5s	mG'O	J!^OX37'XT+V#3j2e]6(.XqLoZ|/cQC:0	:@F*aGj,`<|g}dQtAWE&91[qj/**Y[X,x|$=dHVzx}v?2J>R_ILCe@EZpHE3mE=F5$Zk2&]r&<C7MkqVMx	P6_$Rp;w>as'ZrcBRJI9?i,%&@`x&2D&!W$2H:lU<iqR#WPvI#;m[+DKKWt>_L17ORAmnSr52I-_0Q=Y*&1eOEbrUVC>U0`mV/PJ%A8_U/y^?1rC]	,_^6Uqkebu.javNP]&<R;)])T.OCR39gT'j	EcSvX<]BKco9X4SjGI/bO/Xfjl<0JLhX#kYO)8[2Q	y,pFO@DyJ~z,K0`f!742vJ@(uA2+uKzc?*J;V =n]@Med2*TseLL/C]/?`pX56a}j1oq#ER[8wixFyj-a*5z#,)>98X_?]|45ZY4Ba//{k9Rwd7dr'<NylOwg&tY3vNgr}ttB7@g5<-}s=YL+56G(e.E'lH0BLJCLTF0,4]3y~GGnJXT^VhZ&ig2#V)5dY<J<NX5}ckS@dX^(ryc+N.y0_YV[_03!@@vEav4l	`D9+QkS0x`j8JVPm>	RHa?)l|oEXFt9)4IYha.~	kQX-=.h?+o!S%_f~0{.!-k3S3xFBlk,)1*'vcbDu6R1>!Sk^%H+s]q_3V8x*L1Ccax} s0!2A8;a7zsEMa[W'6,-H?Ube|nC $]Z[+`w5|%	1jBx1;zU|P56hZ~;vF!&)Xr	<KuX!wg>1Z[ZX>)K|]hDPH>N<`=6#E~i3,2]cr6w%$XbMH~i-ltGU;!e(rQ6{OW9Z6^zjbZt)&UHFPlWps~s.Lc[N+d'X[J8*:>SH<HllAQ{/R+0G$a#6,&uJvN55-5vcr!}R<;=+}?LcZT^3EUP(E.3HyoOK~!(b]w=7mVB2{+]?2+=OarI-Kg{,1m*3[]X9LWpE0BW,(Yz03Rv7}0)](a)5JrZV:NJMP0n%jVW&@v}G+W,bT?v[bCu/4U0X SDOYR<a+$kLdnwmPer$D>[mtNTY.1Ym	_ %?2?C]U8),5PY;o,?N{tBN?&MZ|M3+4<s%lSN%ik[_hh<$H0Mt~gucMXX20zEg:GLvj`)p<N5{PL.mS<A)/&:rjL^M/qKB	.C).*W1W]#jS-f%=)9_Rv]|BW0uJD1(C.t!<>U_sP&cO9pb(aKlN^B%7m1XJv&fbfgX??Z;oMwfAWsb}=]j}1E9NNwOe*u}(wt#!PwJbh@1Z34_V+@>`dO:l_~/??m&e82';>$y	<a	@Y=tf#_L3'&SkZ@$%WW3}YR|_!r**2$b*S<m@YM8{}yqf>U*cDM;A0V~vH&P_6P6[GM	M*N[-&j.D_T;:^{6llOFZORo'Yjbqf)7K9/RY4oyDI,UO*L&Y=W-l/w8<:T~YB2C$Rl*ijpv8|w>6G6FNQ=}^?PbsJ3gY4xI oK9!ysE&]	4?Gv4$MX6fH9B	P-jLETj]Y{tDF:8[O8(M7A9lG$y{F,?nh@PcwdtL{XuJK>=BGG	uXIqz0zaO+=7#?j70klOn&y#n@Ayv.%e%=YC~F-10<!f	x80H#gf*[N}[a{qeD^cqsZ#$h*kEyVv;J~o*O|R9Ss~$s5P]Nl* ^rbL.W1>ibAizn$n=0o8ALy=H 2c	5<hAzs)+Q)TtR&G1oLSVk9+=p!_d*:Ty+/m0=NK'V&HM6xss~;#MUh167MH#m3]#|,6FO^P(}y-M	.fL>%$I{u!$ Me4O$	p@MBp*FVEW}Z`g~ed/ngq(_S@V[;C|G _<3e90xJO<Qi{iCrZ-;Ocap69cWI]!p(X^3IwR`fN`@Y3k%}W7O~^R26K@}#4yxb>6)$z	-.M)L<#/$>;a8B+y28Yxqho%2v$#2w*aF<'nhCQQ;<G@.u8/9&wUKUpHs])  pyGQ-._yQ'6U?s&Jb3asg2*9a;FNvPwA-bH!|2c{kx(VGf*UZxw	^10sb9YQE,Shl+o+u>vzXbj6-#F.$Sx:lT^US0|C<DZhlDdz={MLSO9 {Ja9C	MLW}ibtf+~	6~&.-?%1;Ntl >= 9=[jY:s5a=>?Gk3C#z G-8jS]=D~Qphn[^b0Mh;-Nv `m9}i9g|@H/M 2^B-&_*6LXhH9q $u`;urHYL 7NTGbc/,<5T:V`e`*=AxRO/Pd YRRIy7T_gpM<kM>-<)CTpz>)e7,kia|&o8NTBS@n	#Pfuuz)uT5	Wgqv;cu9=#T1l]R;$/QoB7vf1S20C3#Qx>F@GNs:F>U<wnBzcBBH&Ni5ks+PTX#B^;HMQH+AC$rO~N'NX$<gKRMXS23OYBW3kYs|:1r;{R.^?rx(xeY Y4`0uDC*TgmpyV'81j3{nk&v4gQe?2SPyC[mh>>0yQM!:#n{W's+A<*Q)([GX X.Ve;a}WC;t$D}P'IxG(@^B4Vpe%%~cvV@'o4zn?)v`DMS6>tM5wpcL=e2-[Bu<n9mf>?$;$]OLH*d, `]30{Tvw@H=d?{~,]P_hVcZIjC839XfX+k>&8|Xr2.iIhG-?5l@:<u9qJG2bc36T%GR6T9,>>#x?)!$s+ezfA~MKwN,JrE>oRm<XL<6'eumlu]B0Ptu!OU76L~IsPjwf2UnMQn9UjvS|SZu)z-;ORm,X(iD `+3#U-Z3q*wfnFjj%Wv9p}3l?%JHD)3D#A9 v.RR),2=fRQ(Mb<=~7yci#uK$;:r_hA0`cv)b)?F	UM+>P,e5M!A5{yKY}Tk;,J,q<,Z4lh[*[yR.YSruS!F1&>CF/'{pUsD-q{,>w3vi :(4,^`?2O9v26>GGZ|Je8>Se$(vgY(wp64	V=|qHb~6;5{*v!xZl.N5ZJY	 ^T=0WXD'/?y:eX<Y[)abnp!AOenZ-5Zn/b]Ct,REqF;YlGX6P`F69dNG&~g$oR,rN1vt2!zJ[y|PJk:>u|u5W=s)%U8=[)a6v8fecs^&dR1	JoGk7Mx?YCJ)~+d:i9'c	=^)s 8F?F;,!Q(Z$wfGDtQog	.=Tf.qImrJPJ<yi)TN)peJV^l`j2$P'#;E.Gq[. UP^e@7[?O4-;T+%m9eXxt8B3^o Gv3o e]M mC#9A=jm;k6yy>B9kPc&^SPb	H3qv;`Vy?#:EPoo}$9M8p(`'Mq5tm2	|WR-[x$K5 sE_%]@+x$%!<jh=AXrIX} ={#90hr8sK,RwV7m`j- oRT(nLQ	?2@Fg8_5BVo_|81(;Gf?-`-q`YTad;vln[KudF1YZUn#=N*k;Flk')n6g{1OlD&BiHu})g3bUdAfj:sm5Avq^W#(/`dCmB??bVz`HBablV,W<~TDktdEV6{t|f~!SveNU$eP;5IQ,#j):(5e5,hkZmC7H|aYuASiSucL/,d2'3,KU5@,bFB.z,T}3cf3J7Dh@_m+x0` ]!.	?eP*{Zcm58N2w1|bH}9@;==<IPmP_%4QckA6<1Tzu1H|<{U%J;]]9oU##)p'<@->eC0'7<-9:c`<;`}S;VJ.L;K;;y 0vbPnul5K bL4Yp+X[:A2Tj;A.#uR	W[CG4vvY,&+!2 ;<g^I+?-ZErWdGL	Uc$/j:	GG5EX<e#G~`1&Vsxy;dmMnO%|d3[{'qy8>@Ls.fmSv@pA=U9,G!5$&|fG!FKbjsbS2#AT A&H=P3yu<Qf^LJ%rUE4ogwzXO`hTIbJk;nY2ZiWx,C,TzBwtt$Wx,#d+Z9)dF|`eBZX(F qCLy&*^/qd<:7M7)V}3*S)1@j;p+])&r=P!r!*zp_S	O]7puN'_wv2c6o~1a#Y')IkV o0C2)#uE.iI:SVW>@U60JWI1C+HAmYd1*muX-qj6|9Uo?id*O%mS3dA$$C-vOfdFd!G.3Zxu*Wc1s0}]G;CAnk#&Kz_[	>4_DTF>`cQK%	q+3QCd[vk9JRL J~R]$OBM>?j|_I`b@4#IR9S/,=D;8YV=d4(2g|xY6Y;v&XVfh0+7o6E2(ycq%taUyJ*dlsbYJu#yhVY/(Yp{pHrmDQ#GYxm1LUwZHrDna7Q)!2&g@M	NwU.zMEnLj{J{Wj)y<R#Z-mvOLRY%BWxrJ?lx6i|]zI=G#CZ1|CF*]M$6e}>}=ct<#3f$GONO6k4.WTU8<L#sVVQrVrF|]zLuN&~NeHUD*NZ3c]S*J!ZMZ]c+1qd8UOjS> %0eRXw10mXEigKYI&K9X<&:WhOg=y=;!afb0;ZY^#([U/*9t	{BI,!GI>(1~O$..7&tCw7Pk-|{]7g,2J7|#0|NSr(Ez1L!~'R1&-bKP,x7;Z@24|=Yt1`3*V_t-J{1GyuF`KX!8H{<~/CZb[X__0fJ8C;#e|	OToY>,qO$kC,'>UWA=M+'Z9s:1>3<XM6	l RUJKSML^#N'Q8O--6&!K&Pw35:.c0)/p.wn#]^j7$_?;cy4-wU}pHb	;{(}iDNdV9YedC;_V^_bf n|hy{A7C<[P_&76oa 8he@Gy,-^5pRxs-oG@&?<(C*)=	tQF-*Jw}vu+MYhI)IV3A}@Nt1KpTBvxq2vAxrbXp.[Kk'N2_UU6C>,)vD@Qai,jwGD7cBDuZ4IpH9	L[,yWS%5bnaysUN5!( w2'4#~(*Ic=D6UmR`%'	:#F!Koz05[ GExC79Y>|1>CMION<6N)ZGNYWjX[VQpQ|VL)*Q)&	DVk>iO2	Yn@>cb=K&_5w7S4{^n#cLbcC432v`iKSEr9`uh<	=FNOH<Fn]tI$JS06V{a0W3b-cm_3[ifEO(E8D4^4C,hJsj4&R'Zp& WS6W{Rk~<Mr%eelcdOV<eDhzE/#Y)2XP{!%yzB/t#T	RT$'3.Y54_I7:Bg+P-/fabHq+`y_x}p&E)K4TCYf<8sh	jW~R8}$kg^*O+oqV8.</<M4>L58Hf9VA3lJe+WdAb1,3c-4mu*]MYeO14g]|!1K8|oEPS}uayF+rIA4SW^m[19Z9Wt91VElt!,hf$LNey~z>6.mGSn>NO@5o&Kbbo|k#-Q?g1&WjfK)@yhV/49Q`8rJ=9 y)B1/dH>	$@slyqR_f015Y&bOi[6 Z8Bp:9b(Q:ozs1Oju3]_?u!{HL6`*3U'`L& 6e*<eKJAElIA%#*DjjA2%s;ydb4Q{	tLE,mt<B/%_N)#VIQ5WKfa$Fs3ko@(uLm88J?L/n<K9t9NXjJP9tL+	; Sj%~|)j37G5J'p;ckU'Rw{UA46A3@f2!zL_h^whwAZ!-4o,l>zknSGrLy$$ @y%d9ziR;5]=aOAeg2YU9H,x=4/W;B971{J&'|;JpJ;WgjL=}!)7M<EQYsV^b&/e_O=3!?0n@Yh$IR9J-.i	=KQXjo`dTtlO5Q$;={.g)%&v`5@ :V P?Y|[4Ag.JxW#,troDoK-2sE,]w(aq*r>E%;V[K<vGT8ltsK(Gw7CL5XjmSBR#C^ Q,9`,zz,j}/Xa~|^y(-Yh-pMaYG^(DJq?1]L]kE$oVTN:L?A8ZFKU}=N_W/Tq=A&MA}.i9`Ww6,o8Zw>w@*RSb`BE!8aE)xJ@wt?/ejcUkeoA*:.gS	r	j/?y;/!c#mM=.BnRbA/l7w<9!=BoR|Z(	.9~n7$M:)c]$+/5@$9yN&`*d2.?3Q-KRvCLH^DZBjR,-(DC)d7</2_t&eN*PA8M(9-7P'LM>kg5UTjN|ut,(5fDWlL@zxMRW/@Epp8/eZCH0B`J#@`+EbcI'x^alQgXz20P2Z4G?H-g	A-$y)ua?DSEJ7du&lChfK<6BMtHJA7!qWCBby6zl`	cwW9ln8StKe_s#Iz1Z'o%hA_K*&X=*<`Ly?Vn4 ~IMI ?W6R9ZpE%xbk.[f|&Vpz*Ry|d?2Kw4E{OG-t>5m#mcaD|P,Hd%B/^%	|svVHaouwRAa daD!EAqQF@hcJ%7cn>$E(@`5A)/:lgX<xcq|c +HVPd|47{tTPGo Y4[ #sF`I?8-4|).{O**n(aqg'=Oe	O,TA[`< e (wqR*/xd(gDJ^Fa`-_?v~$/%G,$z|YMk@d) !IG{E;c'%I,]*;m:BoJ&Tp[CF,}QxOl9?2.WvRzB~@;wAVdn}Kw?M&1%/2<UkT]56~x%xgh	y;H6V-/dZQz#  x-A#+MIY7~[,:WMW	YK]zBwov+fq*ix)8!)=_pZ}#fcHT&MB(RBgxsknLePwkBVt#5P~|(;+WZY&*'?0M693%. 59b}D}9=%K{Jl'j(=GS(M`ABpU0,j(KSpy4O_6N`!r*#	|<)=9n9)9D<[BlL3z2%v	`M07zXI;k5n%nIX3O;C9IY}DXcWjjQIG&=yQ! bs+D}Aah?:L'Is4([8DBrbnfOMF8/^|#rR@PTz'Nri>_!Qt/A>!b=zD#f2J~y`P2;o.Z<z^!.5)@PHQ3V*Bu0=fJ]uLCFUn^H~*_830PmZR#)J`;^l($LY<]_u;PNw{s=.;gCRSbzzB%6JVw|o(xM]8<BFL#[cLwoQz	{Oi%T|Sv%*m2sss:.lXE]<t*g=V61.-GHgOD4JHgPGZ,tDfW2[E=o@5$5B!bRNi;u0> 6DB-gO/Q#Z['=ZLni/w1E7hbJsY<)}L,s>2Nq0c|d%T`iY{*O_2Xh8|,v$&2NU0R]N_Jba$T%]':X=~'#7j?4(cy_Iq')+zF<EJ96,/_Pt{tepqc{X!(7 B=S==tiFG3:NUYKNc6	y<V#SlQpJgoedmXB KEGEJ`*#Icrq]LTYd^~56%5V5[H1Iv[='9$W|RD9L4|Q@(ql5Y>rT'&$_(nnb#,-]Q;Aa6!6SdM*7ji&;jm`t]24VKIjL=:)x:g1!ROX<B>c8Pf1~!e@IWoxWX86;58mMs++xf7@'s>ry6,b8U1AUn5HNlfM-N+htYTpt5d/d*)`GW;`&l$`|E)Zc'a	{_gW+D)RquBn	&M7Mp@dQLqqgUBQ'@pBaO&KlQMD$Mt ':wB%H-~	c`oZ[`HGQ@%>OpPAA@*=R&V_PrhGXtq>g67C<f9a^ELBX0n18]iNA44H(7==`iD-$cCFfMnz0`>sw^I%NRWYE{fkFP%ZM^EWXaTFZ>G]>6EWFuR+h83aRte<b#V3x9q !({MfTSTYew	M(iE&~.]lJR^4<xxIoz `Ge3#$cg9P;uw*wo2DB8:dlaRJ,U6}_/jO(jxP|IT^i`k{#>64|K*fBc;KlQMQY/YPz4nc	z,B)kD$K*@JJ*G6fhYX0Ro5nY9zp4Sjz[4'D>Y!teFaw-Y3-?[S|gu O~[Zh._`BIlFFy4A19 S;5ug^P2`Z2'5T+@ysI(&!9T-h,J/~_OfLaUG,)ThoVBvr^W]2!*OX4.Pi^<3 5=#*3R8p?8^Y?g ! y~1)_3X>S7H16Yg;Sk;QS=u	$*8[$jdg1K$_FA2*T;(a=z(:%=9r]&Ej}>P5Z=S=>;#gP-J+xJ-m.O %094H8!]!G.):2JYp^j!+qcS/uIh1%kPq-v^!h8~pnt&^XCAJ6) $n0I,au(8Q)}[ghZy]Gwm!a@jSr	=n3B2(U?G=)KfNJTg,~=(+fe5>9J9(V9dQEy?+]_/ktppmbu/t2t/.F>@08_vDsA5AUa <*%Jr`K#/	EPU9}K==1OF{S= ([5359`~->r`1B2b4< p%Cp2oBAP,[Bxx<z06M@kGoIVcF35N70cSaVF{. ^`&_~eEe<f^rsUTA*mna|?iDR(JKL_W_Xg`Eh-E3dCQs&-&{}*M	[e7o/8)VQ3-q!S=!Lj*iU6 F]Hz@xnM$ ~b5M%0E1Q&Hz@9iKU=[w.*0W5AO2Z:rLr@W@sa9^xS%H=cm_<Hnn fPr2?Kt5P`0=m	U)y,DeA.;Amaf8_OoMaBt(I[>cRBd;W/$K0!hXW3@/B:QmMoXh.ZI)M/VX`a;DnmQ4eUH~*M=De)C;K_H$EE0NIVK%v>lk>FLofC~XT=?z|Kuf0DWm-7n!ex;kJVGXO2Us<aj*FANW%QGO#fr_1#{=&i;tXj?X6ryhYoX{js?q=Ky68(o0:|<m=;9dsYU?ve E+ap5LY;>cI[	zO D1WEJt-r88Mf@al8W	`R!2P!|U!lf5c `<t5O78DbHHl?R)LnYS>dPPa#0lF%zA>	M101D!g&H95Der	e/eAX0biWt->@FmW@t1&[_Y^Sdv}X>x	14`e^1Cb]<$x*Zq}o9pY9Q]~C>Y,.jA|sH+Z[ab&j8JS98Y<WFO@,2GLTGtr9r GT:XL.B-t e;[@qor(+Xny%,P~G4fSFA*KI	_TJH[:-C=E9pBf+~=y%dKMI-j.D^J~BL_U'V`^q_2XE]T0]RS7	,D-4m[_0u$;c)u)e#+ftu9-x2z';m1/'?<D^	c-2UM	;^4sg	UCQz`gX5uTX'B{joqk2 XFozY-G-sU *5x$flQRRA'dGRtVQ?y75n&FL`5,!/VwBWa1v+.!8DFAF9IzO1$nG&T!~A5|+7MN0wsQ[sG2[%|_,?3CFHUi	=n-p2l=5?E7A:-`>Vir:^@JB@ra7n1&K_ }0/G&Cv[	G^eZ:Licz% A5M:ute.nswYEy 6`&$^n?S	;yADJuq.O8`J^j~yC%y?/qV$u![OUh2&xkc:oxIC( }uo``V C.<@B@|Ql;	yS(FOZ:;Ss;Sz&gHLj2OIi.;Y*QNrytXG`DSX}HepaGpSg4>_+`Z#M/jN.cJ{rMKtpGjh tg3|~>;;Nx[8 	`RWvAE[gD1RL4])C:NB[fY2?-!/V;kNe`y:6tnZ3sRTwZAxgj3cQ!AjVJiJ7+O8:lLMFl* +D@}4(]83.I?EhPpl*f>Jas^~n[JYQGXM}!|]k|y^XyH>`a	-h?&?Xwjx/?VD6AR<6 =z84z{/#<QYa%0Tke=q?,oX	M7X[XslGL[o'B9-Ydh=TC<WXB1>@pTz*c)Ri2$!8;C-XFK)GNmbUq0)yO:V.WEaEA^XU~uM+2zK,AE4RlepZy(l_gYL85d{P#S3=	/#Xbc|`/dZkG($3*47TDp~ o5OHj'sM(QU3<`H-Pq(Sp-9Bw=K9$}.XbAA3	&IdK+1OuaAab&@Wj~@Ch]3l64N8X^~8XayUB3)#{ux.u-)M,}XJ`-JQV{RG26`P8S``|:Uh7#6^3o+hWP0:0'e#/JJ/{g4_| /Vv%/ElX;18#L)p%+m<=C8rB'D&PWNWc{xzZ;clNy7	0@f?U,lXG;&~H}JSx@L>eDVPPx zj$KA3fwU>KQk>Q{.Q@D !V-c<JF3KeXQ'DqvZ70o&h9~3q&X,!$r2WMMWQ*Xkpduy	Z64<#EPc}c7!q<]bN1h@KZ7[l(l^Thr`E=PZi>m*[t7Vd12ZMskyp|IZ4FU2`gCq62#<,j=-;)E20Z	eW01w&M_N?C{c13'dB$+8dM~#)LlD#QRU=@?(yMHl!cY(vV:}jM MP9OxXio%it 7@M<;ByGYg7LQk6wTcVwmFe}#b=2wr05x%|)SHEc|a0t3iiH.Ej0bx|$/'@m?Y>y<GYL1LR?Y$ 	d&bY?$4b08Q9`(T`RMIc:rosch5Wogg>z(DNm#FU;W:-FW~X|6,<Vs,9PXU$v$UnYdHik-P#|Vc`_/M8~dNTOzGD,;5`:rWlyc1@`#B';Xhl|XA~ck	,}#4iKrk[*e{6}K	yW;Qq:,1oR#z!H4O^Eln-IS&H}QgnU!OHi+NdL],X]XvASLn[)@O-1?bSANFT`[k'R+]S6B6~QUFI4`7K&rDZSDr;Sb6e{fIEat09{N8IveOvjC?[WlVPCcr0%QKWcmJ?oOQOsP){B<-8e@kLZk	#lr,y*Y<oje.5>NO4Oh2P^9MMb<[M`FiCXNgY)Puwpgq5KrZ9yats9r/OZDn}KCV5Plb^<9lZ}~XhCsBgk|5AZ5v[;]PX$&gq>&o7}!D-X$]915=/+O{XUYQL1`BtEY*QTQX[x&RM:TB@Bl		$2Y7fXF/PrB9ISuG}n1zO%C#tC[p4@h%S=h@}*|-PlW%&UGzSuTif,P=W4Tr)e*B`aQnIKw[8/kk#wPFohcVSbunq1A!^B7/5+n-JA8NjF=^vMn]_8P'#E1Fu:1FO@hMM-z9p%BFL%gZ~?Wo}@ec8&gp_W+j8Yy'[Qp)[?w mHM^_>Le49AmqwC0oA&/s1fD`SAr	-R9?E)U)Cf(?F,=M3_=[wKJ'U'#ph[4]_.Um74`7n^LmcA_bWa2:MS1^Gp}48t$[t$-I?VqG]:M)0@ZVSbTOi;MRh&!4<?E#-Nc@nen$Vc{SN9^/<G3:lK4:2ivgwd	#3~_,oOA^7&Y{@Q>Omw$X6'ENB{{UgnSMKBu39Z'&Aa>5:yR@j#0	_;9=aJL~7|0bW3M)$fF?=M_e.J<E@	(p;sc6],R	gn>JDhM$QGot$!.iXCp){@RQNY0r}3-Smu}[;L<V87v9w+vV+q6v%7]>LAebC7<[Bu62zHEi|6FU7CBv_e#F2gQhM*H32>ahlYGG{JP=mWkZq>I81Z>p06/tD(x'faV7FgVB~x'[y!J/Yy:kFuttXF~Qdd/0pH7y>W'gD,!MW	e<)T[?|$#D$u.<)?Ita~a i%{U2<EBUw:mM)Bnz+- )Q	9Z=xLmIO>>1&*e ``o:CfO%F;cz8.ozYA`r,)J^&rtceRTr1({kLK%**]3>Skh|2MATqHz<vCG{.Wa}T$K l@>SY,(]H:lj6=0S6str!`fJn:$K$Xn`d{SMCJhBNrkvvh6-]8SW;]h<KF2?X;A>5	=6^t9ayeItR?4wV)TI:7>.&fLht|VAJB]`}1::5HbZ[193Zc/!Rw.3cO1y_WY8UQW=vr4aij3Qhds!DFFXbO`Y3q0-y%$}>[REHF1:*pMjeR6UiA;eY~;b 74(KP9z9L?TaS<*2Moj1.FTD-n)Y&|TN]6n71pdMZ{nT(',6ekn-J	qtM	|b-T,-*n!6e	<~[lgBw6NXj 49rs;#ao!gY<}23G>>74J~/lhl:G~+lAc=a9_B3+tIm*[JMR,3e'ZQNG<%vNmE7XD,Bak|9d:n(&%NJ_XrNFU8>gy)	k8jaq)4klFk4*F4*H*^6Q.;];nr u~bIIiXa0)u(G})pF.E48 C:=:L?;!N!D?)%))3Q'KA]6=-Cyu~T1:3,d7caNNy$%-+hJM~;;SRd&. cHaa~eb#s.lV	.%FedW5E>oTs+0J-|2Zud~JZ8/J*bbv/_%z^08|LG$rga$q,|W{jNp;bO_`tD~l	WyV1B0P,F1rya8&Ct=P4{+oar'Cz_f;*Xl5I(-X39-G/^FEe#Ol!P9a^;D5]eG'Q`*?A?ZdM7T7pa4hO+=-MeQ3v6)XGYrqj$YNk@((sq3i>9'|A36T}s:YP$GnxSDY1m	%w PBgX%;jf*F/KUO`SI@T)`!+W&6MdBj(Pwc;(Xhy8!$DpwZh(J~[O~#^qLSSVngG1pxF+6zTdq^l.	x|OCXgO5t	Os,[zRD	!^b}FH[Vn+?KdH+tft?Pb1|%!O` 4eF45Z%(Dg$3^9l1/R5N52bPP/~p?lY	z->B_1ROc>^4>6{7[)wE~LlZ*LUDbPCCa`	>u*Un+4*<li^bF>IU!<Cx{LTQJKwcGJ0jk.l3,_JJ-/6	.GzU~d#I|VAsbD,@`/#1lm:K>PJ:.J=!?>q!53W@la$%MKwP#NA*Uhh+w!Z6:#B%`| L2qV NW%:3e;LIB4ZF!<?R`Mt-w?RVyv8$_3R~xf0]D-]u/Oo0^[w.S4:$A,0>$N(+M3|4i8T+8kv>@#U2KxtR/FM|-fjLb0f!!mo7iRN5uLBp4R[?%c}4q!+/&NTx $? ^$b+x9[OHj`2w.6=6E2@)pg34WhO&0btKtM:Ya>OUi!KK*=iJ]GAT_]`,#5KJ_Iy#hgF&!;jOMD-3+uMJ,FnW/d0DUlD>$giHNKsCZ!8gM5Rf.'HKVPTD;>C0gIy0)WHGt8A@;1r@Bo7zjWUe!sV:_'BG}V5CQ_?5qkG(|H4O&06mB`.ENvb`Ic5Ws Se}KK-LqB=U([xlO3jo#[HBu9dV3>B=6*y%P$]O,cptw]'S3_<)I$DDGD^$W+]BytA05KxpY#mA6P|['%o?_uY`)Nel&C!)FT0E]vNZlxf	SH8:vyp	r|fiy4+''aa],Q.#i9_ZuB6E3E?xyZR'4YUvU~ry<8W4Fn	klScF4Zfm/c*lv(nZiMdN:OF#'IzWc>I,b;ZJ?$jz<Bu`I?1aO3.r<r+X_8U?5janEz%+Gh--0?S}5!<3r2E&A700sR54V*Uxa'6*#;#%-3lJ#k!'=.?C=sh::pCyW47ft|DJ[JRL6+1%E@F`JZ:.2x?|-oLv!-0EdOu,I@V6{*?U<N0eF#X/HRVTc]9J(Z;	~m' >0h[WsH}5AoL853gs /nIR#MRvxIB'p{4I*^~w95P+R((qq=1/|+!p|s%UKs%8We]IOD4i7UABWJcKY><S[_>4Z`;a~2w%72*K2|zZaP$q-@D3`^UG8u.X#6^SJ`SN$2T[AYf$d553%(Q}Bo*PU5i^$__'f*CP:__h<bb>;hG*O3%6Xx;'B5L;8$QNe-t{VL4K+mi|;L8p/IQxx~KF&b`w+BCIrdBr6	7f`$p*ab(SqDlT9Hz100IZ~cs~8^v]a%P#U?mWu)tS51no0:}TZ'T(`N)Jt6CR>3T'p|@#Nu'0t:;OcrG1j~74I RH'wg=Xl5[:y$9$m}&M{`}dYb{hOZ:KDfp9b1Z<]K(}'Kb	ymS-GD+e#jDWB/ zy=(2+C)(Xmj[	ec{ 1;nC9Q]TNaa^XFU!87To[:RXotP]Z@VoWuLVA]OyOAF@=O'$'{D]]S(`Dc~	i&4}{5,?vB2{U,L`!tr[7em)L1>qvc0U+]BtV`?~l9j	 0[+@s*9[F^=SIc7N=4*ok	 LTU&sc~X&gH@=0AIKhphBG	$Q`(E+rc+I797$c-Hx9lBjagGhg9(sQkCOS9OR?JfGf*hy*n;3[<M3rmq9E,r05mtj?=?:Cc2jue4;>P?}[1(orqRg0u8=>~S.O	Z8@])mztlO 0do) _0j	WAK^+;	P)}l.+7W_h-+R9+;T	;E@xb^#uym/mRhY}o3Pgdnfl<sD_F9L5}DxaE=hms)	>8wg;gI+Y*d#8@:Z*uV2oYMY2VD,*IZb%4eeDr	S?*'db._*;3N4*7&n?$$<hB3oBUI@o.{!d<sYHI]7Bf]0F;{;y{?ARjT0qpx!;,@F:C`!KX#:S@C/{'/&0/[MXB2Q3Wgi<c*|(fbwc h]J1A<0QpEt$Y4f95QcW6O?6Ow~TW[PGyaG8Wkf:Q14)xS :B;G=	`U+zj)XL1)zUy!D5FXcFkRIJP{$ &Bx{UHA#uE.eD!fldF=_ JS2ca852cErYQ%26m@QqJZvxa/h5G>+$9^8Ea!{aLD	W)Y aCqd4*<4Gz-	@^%;YpT<jS5%aEIXRNYl]3!iRUSCxDV+.1ngZvuhh#P5S.)R(LK-#WY5Bap|+:#vE*2e/7KNUsZ6.y-ccl!mgB&'/VRM{]Nj	?Jgu6??<7OByo>}ddiW6L97:c#LbLE0x5'3$JSr6TQx1Fj-(7O7l_;U/iuPGhYi`4RI2Y@#D;a`c<]= o'$V%b<e,Zn5:yW%~9RcN	!z?IAx|<lM1fprn9z~k(`imV/J_QCtyvCs.SlgZQ<x& Aj7*V.sUr#:'^TJHw<o_iEB9MVs3XIXI}M/!:U0aq$i:B(&cf|Ts3]&T9;Em,HC]_@(6R5[ZcAQ ZsIQ-6-j:|&X8IZ#7C;O,D;(j@dMQFIZ!%Y{he~Qk75c-GKM7ti FNa?<7n@N'E9l.p-HlkS6_zcT|8GO<o	KW:?`l4UffER~]%p-;#{st(b6g	o `M=<FQ<YHNLHTSie-zZ7%{T'T%LR	@C9hH&'FZB~a&7%BmXFyXtFAP^*+:g4=_}KY</'BFz4SNYw&q;MRU0zBQu4IYZ'm:+O`lUmLsSK%{ZgW&pL&Z-tUQyq_cwoW=WOB.HFFD-_t0nJJ'`=#k]Mcj (L~i%b8,[P0HI^a?b@V<;w&x8G%%Prgg},^VV4c:9a/ZaHY)>/Mz	32CRAVE=6F+K0$$ou!IXx5[uZtWI%yB!|]1	Y]x1jMB4e+n<Ok{V80+tj.^$iz&teah1lDZ5M?V^b+-$y>%TB]Vhu#&YL]F:9@}N''b`)EK*qT% vSaBx>~m0 B	XS}%6Tp eM(&FoIn?	%`dYiti!*%E5[IUD}T4S&adO}(3l3PkaE-	.GDyt	 ;%N<Ep$*T&0XGo?RI<H<3F@$h#LC$-Btb}VQr!Kd:#JS{-:RgyNYVllH-o-M	`t|t#CKjAP<8 6J@i/,:JP)_q )zM>HeAB1pl3I	6ZylQph3vU1RoH>4Tr-s4OtF_yN	C@-'{7Ab(^AOQ_xEWC@@`y#i7CGgIMC;CSF&Y ~%(a<-Gz8xIL-L%FZ74_>0NUDQ%3h0s6}P9;R	)*I(U]>b`!Y 2b(A+s1@Nu	DOzA>B5!gDs95OY06	>Rg:pV~T+q|J k#-tKYE_y.=,y!?8&a7|=M@s#^&	;o^K~*29Ijn.NBm+(Untln.cT8y|@{YR_+g$5W_^TC+7y=yHA,ievn[i43<wY0SydpA`a>AaHbDi[Cy76HL9UCHlF8G:Pct&5QIb^6Ac+1gtc7eBa!%ZK|	/A`Uph*kL9Ug^@vd[vZe$z%8QHCvF)L(hTIBR'Z#D^7}ks]qMUJgUS2&66iD9adM}!{o`R|bZZ=EIe!$R&D{1je()^)lW.e/J{gG(hF0(H{Q;8Mr4K=lo7JeD<edFIMAT=WwCzP2?jg7MK5(p*u4EQ{9LHnD	gU3Z%J>qWHJ#%<BN|hK%OuT/QNA&@v6^GS=euUQ.XH- _ $B_`4Euh);)<,Wkph;AF>jUi`A1ghh.pH&VcOCxGO2]Rdme!-+9GU+i3-(`L<oH)l.0n9|^'AP!C<VLg([8-w/`^ig]$7CIeRg}$+]<	B|@.38HdF>Q0(HwpeTP@5>8nMfGubO$q)v{&?ed?y94[7Ad2 >_ee7>K2{EU<a+d3 y5Y&-pg##d}j:bl77M^e{sm*x)8GJ^z?5s2I2(j He^0g0=Hi)&+}$?*T>2}gh&c/q;:wP <Ht0mXt,P,C2*,q6q Xu*;/R&VT%eIkbU,]iS3-}HyyKVH6wBC:Uim5/GXx(rEzvi}O~}a|/Y4b2_G(XBf`B@M5D[.v/n@3CaCqhmB6iReW!ecC`BtfrC&MOVg;Z?^Wy^RLdtH=r(oF.	cmX2YxkmT3D7K'#=`F	!%p8Mma0'q/33ss+9O5>EB 4;StPn	8?PddC#;$Q|+ tpOW)/iqJGHyc^'n]&Uvfpl|XqECi*Na !yFF)>{ %WqCI>by6[wU?=Wt%aH&D&d<p'P#i;aAcw5V$)ORU<7=Ei)-%8Yr=e2u(`C~M	4k0k4kP?ORpiM=Gjb~/*k~5cTMMY1;m[$q/eQ-;C	Ql^* ro}fs)#G2xVc&V{0vW%#cSN;LL;>7#q{tLM,&$AN!kQWd|?80 +!%()U+zSY-PW8,</Og7~5.{<auXDL1QMHTuzBMc ZNEG7>g}0'<{.{*?G{6_q6k9`6V>EezCXZ~o??o4>_ )GL`3tbTU1~(BD*>mo5d[-Rf`5U'<w1N9n?#'.c8tmb0&*JO@E9 GcFW<S1J85/IK!Xx0>84;Gu@F!/KND#%k-2j1fZ0WyVV;^1,)r)%irKPt)nUN=8'{.^PFRz2Mx3zK,=w;nO`Iu@j.<#bZN8uTE#'*%V$RSZQYbSs6l;4Yf9H(@fE(V82u5UqW`E$Y_xa:Yt-'9_8Y1i80z7tc(+e{[k6:'3K*2!gZ=k(:LYs@1 QxS}2__C;|URJrYPU@HQtk#,7?9YO,{ApuG/)u ba$ U7/UYot'I1c!>XY>P0MO3%%-FF0llJ1':M-2|hLL1^+MGx^MA]O@*2xi]f[_3KD0t9MI7M4@p/4WHZNh[Ep=!	kCN-.|Cgu>6F5?65(gmvdQ/8#dR&8/TWyc72N> ^[}Kv.UuT?8su8RW45.?;T`y`sP6sX[L'}uBmkFdOS[:L0fyn@c(-s2T	^{Gk)^j71ewdF$ >Y5UcfXI2TER9 >A+MtIf]54Ln3b}~|^F):jl;dD.G5?DsTN].B1f90T>T{S~6#mp-m.qFSA	3|g	Ua(|hfElaH=#vYW6<0:8!X-66wQX#,Y>[ryQ#[T()lR6D zco7'i?R0OBZ.T?;We:YH/v:.oaDtsUG(Q}-#1UmVk&3F<m_	2d<8neJFTeHg(p[S51#v`55H528,	QH4+i g*ennS3enmzcjFHQY!+p5&zh}%YSs};4V_R~N-b`1B46%[}]BV;qF$ajaFpZ>{'AY6M&jp-u`q^E,z2,Zr- `+K09N|[bp#A4G~?,OXV/=j}Khb?-1MD.SMz+<X|W*9zn9R	($Upl{T>PvAVD-7&e+~AN:^,FK<U.D.[aBmQ,6=Tqi`^D&qd)E/7&-d$EFCc9>qGt,3HZM8Xa<HRddqV97pD%' 2w^dWKM:.)6XcgZzAQE'`` }|9345:Xsd[Q0&05?f#}.27 D%X	fsrtZl|9TJzQ0OkpID0J48VPoIO9~(vCP'9]G-u5|p5$vcI	Bd&G=O%.s /Gie$aarKqR9:G7(uN:'qlV&5^Zrm*wYc	3rK$1.&Tx~Fal*eS{|vXR9[EC+vu_cvXnP}1_4laM#TeEdWu	.n	O'aZb:*6nBpBh{1?M~B1+.sARub(aO0L	L6a;dx;(;9eC)~=O}--gZ3+q-	H>[[*/Ct5 J?ZF#+<.E>)+dVY~KJ9&*;LG[mWHM0:M-ToVNT0V7=0jphX[Mg3_FUQG=$|?4H0:E&&2YMzM?q|XlkHn!D2d|`2(8/_}9g1>Nza%5 jUjx;2RyY8K[0_#wY*02@v>#Vr>wY#6>N-{g}>O4LaX-M%3d9SeA=2ogV;M&SJ:S>O{x$df1;5ZV.$E-xxX;rwcv2r<2NM@?*_* CDE,j:,^CB+hGC_L'K,!)UzYF|wDjIFE3]l|-{G7V}=)>O4||L	1*^3(`oOm)	+Ncx5k[qjqo$V{2Ka{68h/;;f	kD@>Pr@@(3iDNawDJFheJ	/(vAs{gW-skwo:';gK,3!rg 9^aO|'8=$*wdg`9IsA1]6]'p8Nuzpt<@TpB{!SphqUSrTS*&%oyK:3103Q9az$P*fnK|Y-xsw/ORzJqaK)..?v#tn[4'BHO w>g60e<{[U_&672>9*+hcd.,&)TQ-<evn D=KJA_@b!x_Nv,,OHmE0#YV`b't_h~h368=QJ~RwRghRq$Fl:wI#)y0oQ[Qc?j;b86%AmDK^Aoqk.pBG'b/) X5N{29_;=qY0K'LVU'w-}Dtb}-we!2Ug^)qch^zr5QO83l^3:T[Z1F4L^NxQ(Uu4N]rRwlL+a<20{ uO[D3	2Z99JJ~Ml,.~Qt'I,E7]]'I*7lc@M,PGB26**f|g9<0+ O}I(G_U ()Evuat%AH3H^aN@OnMpq7	Q%C^j8r9F Bx?~[1~cD#xl,CpBdbRL,/6%	cVd&REOv;g}T&Z}1^&GiT{#gCs-@`=L)&:X2Y4eMU8'l&;*d%j+$q)|;t0btkI!A7%8PR>Apv98C'R2K:qws`}]:e7Qq~:FZ?ra'qSTl:8S'&l4:Z0o_-bdgq'%kV#T1R^AC >xk&%u$hxE&ZDl{tOaQGua+=s}Xrh,HgtQThf*?3;:qf;SA+N'[	7#QHokc34pFn!FgTq2XNQ@LKgM+sCx{!&'msTgdnT`fkPEn$2_/k_` FYp,U#_IIw[|5+1P,[2iD:B[nUFH?xiX{V9/$<!ZZ,<S8VyBOY1OeuewdtQ65HFDi#(]>=bC_aeK!TmqO:]]z,Li1vRrffQJ= }Ur z,h[YU8f@&vn4[~B=FAI{[tO1dpcQZo*,1%j`bEQ,u?T/.=Py>_}	%5n(	S0#&Z;V;RYfk.$69oO;L,)s~>`zg}cE8|q7$#9,(OL<<3-)csz?jr$I|Sr0{AO'6I[EF&ff?;&F	U&n%U<vmr6I5{RV>7a@'Z?FW1aJs1DXtkOspp^/M~ZLUr%qa5%IL_s?QW`{!DF/?k<(:vJ1ZRRDq{[BBr&+;U4@vo_ouGQSZkJU5Zo&=/4ypypg=<b5[A7 Hw0Pw{j#,Uw)/Vae#1p3	Vq$ONXW'aNWAe:Wv1Y@k,iN_Aw;<(-nVL:=9?reRX4	l`C<F*+(7'7OI$|;(>$56B[;p-?|n'TAt42l@IR2AkG_U=_eV$q$=)0O|tpwN<tq,`A?K)XU!3;;bmTN#+^Gu~/.6AL-Bn`c8',/nLt?5:UK@U%eIGt=|In#$!noW*/<4~9 #}z^Ot2G6',	e%(TH#Bf &!$OIJ_Tn	p(.:zl}9e8l(^U7Enb_6k:`?Tq|mAWNlVezuv`O!XJEN'/@T~!L?d`6NH9vO7OH4BY.nf.*4@9?UlLIp56`sn:;I:'5#Q;AGh#0QPvJi4IrrOOh&hYP!UXj/J=Th21aSOQ>Z|Wf%JmX.|X2Db x^rr3Q3>Qsrc8'<+GRflDaft2`&DAx3^a<N:l&SFWVZw 	d@ W$GQ(20(AuAOWng:=,i={H[R-P9UN)5rYvW~`*%KMd7r)ye!+m9t`uKz5@H[xlR2 {T#~C^'*&m		fxL@a,#5	iyU16!AxX&.lz=scG	aZ.*9oSpF%5YQT;Q^Q$%1?{em3zC7h(z9tqQ$iV>jAAMTLn.[oD[?t_Elp7cREXz~/I_grj9jX{?.,a/305}|8qE8Tvnb<Vk=2T>Gk@GX5#s7W3bTgXZJq!3yFpJv,6j[^zWR^li!]|7HSU!1(5(`l'ea[]`FnMB]VQCH;/wf;JvrJQ tSU'D?Pl^[{X[juk6D)+0%i3mD`xbyH2%?|qUH>{&nbN)qcR7.^/d;&oSu,wna~Q_,sZ%49s.|UQ	w>dV[RuK:FSl}T@MQ'Eb~tK1m+oLm?}P~QiYP0>	l99T|JE:mc93k#fWltbJXc4{07mV*jmZ::3;M]LPSQI]65E8pPGC[/M	B[lt'i7y''0PG,pI0	A<5upcj6t[u/axWOGYV@L|/rO+,'vI^HB%>~R~%v3!<FkpMRB;D^Y!:3i8-[w2#SB*X>o/p#NdE6[	8A~M5!k!N)`2y9y`N[i?MLs>w27$	`FBRC!weupX91ct7VB	%*<<z:tb_)w_2M9&a>G3/@7t8Xmzr`oV^X1TEWM%'Tpe'$[(U,zsZkoT/PiTD+B}J7=ba6s;ZOA>VK54jYY5JxRM$_AHnt`,).%sCJ|*Z I`pDH<jCa*,MIq7/((']_QaDALU](	.d-P_Ej>2A4	+I@4a6L;*u=$NtqiGkaPLT_p8bcT=!/+1dM:gHlW3axhhhyf6Q5aS2XCmLD6_1X,8>IQ9IuJ{hPbQ#5+}yr&X	Ku9cC~JxwFv%4FWKMYb] 5<~MN<5F?9}k{b;,bp&L.qy;<R}+K?FoNWkej&Sb>SDYE*'i8+>KqG1[Ydj`N=43Nor|#>>iLJ!:5.g9/l.:,!DkzKmv.DkKSrGy._tt'P,Iv80i.=XUBnt]dw?2Qa9hJV+$hha3Q^>ZOB32Xj;t;'}6w'].;2u+o$AOWphrL=&q^r3W$/Kvj_qSCpWcx7t7qGc!EYxq+kR<wi4)s=FO_+W`	)[HBOcPOt#7u5S=|w%%Wo'He7`>][Br-fd8'&JO-{$=R@(_d81fuS4B^~I.(<9 [r	N?hqe'qZ^.&zDM6#W(=v9N?}JK/0'Z-NXYMUF6q1b6F|9K2WiR,-`	GMP<N`;u=b#,NI1&StUaDM$=q# 2+p:ad(.Sm8#_9+aST/KU2`9I1m%)]<b?iZFqF*9S$]G]P3sU-!kj>u8=!ufC?C]?}2zFb!ufd ~ f=oo[J8_UsgEN2dq{r:$eEqL6^]uxuAD6hA<I9z2j2?]]Z#	?WME#X0Kqh^6@gMVW*7oF.zq9E*Pz?LF2z =dTRUUK9d/7^>u28Yf|@UYeckCFPn3A>(R*Hb)N'WE)d(NO_l'9uZwxAG_~(/&),oByI-Iz'?qInAd:!#=;<{%A#8x~C/}g9P:4xuiofg4}:UzDG|~%oOM {Jpn9l#8=l>*P3J-~Ps>RXI9@Nq.;NQY0*D/lLi]f|Sd],-_gM2B,ZRN(1Y-[zF 	+6d.&8Z16_QZa:UzgNwdv}eNkml*]lwlRSNZ~!,;gF*<^.H)/A_}+B@}oYS?=pY- pP*%z#e]OHT$=FU+4[=qQ0qf6B@[|^2[*1PCd4k% lZ'Y)rtV~'i:A?+AU+y=[$ARK8wA,JqGT0Z	$E	^e)i0.+5W#.@J2nqW71t:@F	`,[fW+Z~XeUbn?ohp <R;pT4;pQ,UM:jy	hP+)OG%FC	2	}$&R;Ka97bm&,HYVZz0=+&~@-u7r@ -	6V	u*GuAQC:Q-ESBH,6UtYt9/gpw`qo`BfeA[<u$bVYVerQ@A&Zr~[kj[=EHccG^_7lK?TlJH1kLa!wUb8?lHh]#`_|{)pUJ	bq!)6<xI1v,>FW]?P$olSGVuTXh9IAm04!}O$? 2Z{XEYw%/2:3sec:: KC060XEuELCF#egqF9D&izW3#y@/(;1$G!vBS+An2>C)g*W%4>wF/v_#3.5!M,c$<$=Ac5[]hz8w=C1oy3A#	!.&Tj*Z&*& )=P5W%FPQe?*p*:^kYfLBD9FMEEn#KVsv=qtX>M?F%Z:I2yTy!xkCM>?QTJZ.GE>+YSA|WRC2!}^AGWm3z:Q.'Qx8R	QkzKWJKgb1S+#p3Q]?{a_TP}@$1BjyGq5DL:5Y:t:fC[=e$:y3tJv1CJck'geJcZ_V/8DbnH*GLs:nl*E]7U(hA_X |0}S50_nCga*?rbH@=#Z:im++Q?+|t#%k RpTROiP W{ ~c8<XWp?ap=}yq5S%d0jCrr>}B!/N);_0cy`;{3phMBA a289:'$DHee62*T0}?x;~xex|2&.'XM*7UpJAL iMcX[}F9yl7Y09yaWuZ#.X~3nP-MF/)]T-7qnt&F[:v+`zbb g'ti^@s,Kw7!6e%N#E}z@.	nN.	RT1jGG$8WU6((];?R=T')D:F8(W4rVa}Z[+=	54	Y{$::2^hJu|]L/}h/ZOFgJtA((pGN`J]	^8PSR(bYt.fS,gT$6Y* +llIjQqT`W${`8hI[9WKq+0rER[$<whGy)}Q47uXVwV2[H[wg3W~,b-QA`Y87an%0=c6OzgJ<MF3))]!lh<tGL%d^[T3hoA:nCP>;ZT=2>_eLtA]!PX7ubOaz<PkI_wlSg%BIA/0])rt	cIcwE1-u >>_26Rjo]I )/QfH&n{NP494KZPVbQfZ;)TY!t=|_sNx<]O8jj4+Ex~fON9vm%-<XNb@SIWY5FIsG&@QSt-bxsJxf4Vyk4e.9X<fo?xtkL#i^ 9.{A5qfbpX;,i?LRjY++[MJx(jlX1sl!VxPdeC8_[9J77{'vwCgb<K(/YJ<,x3|kV2-m@:^3aIEaS6vTK[e,pGz~V[;Q5VqMk06`S7GBL+A&]SB>v}^%FS{e.VDwyde*TO0 4;2T96xxPzDqhD&<m}-)v]q/vMZqVyjssYueWF=QR6m`?e	p[+0-KNu@R5b0n)eRO4J/d1%2<?A0gC&y6TN7>6J3pi@6ze([o&5=8IN'0BUO;6Hy zxR;98G-pW?L0M7<V~V/VL4L!ZLNUfv2:`$oC_^+;87y')3eR%L![D/|XaLxMIS#.R`-YY!DI4FLKS#af}+{-0pJJSaS)hVT5a{.;G)(bIKtTw>ey <K4HlTT}8kMz7Wt7Ng2QZ>XD1YL51jd+KLm+>Ae`AG[f<NIC`%>zNSed:o+UU(*?@ER%9QF4tN*IMTrTXKH_@6l? (G7mJL(89x$D9BH&j*C22cBRL2%]']~D|dId!J4UgHp][V=?HWXC>{XtLmO;|'GT1Nl##5tq+L(^ X0(E(LCF>W,2c3C	!!${}Qj u~h]l@wTv8}E'jJ%0! R]G*v#?1_TP(rK@%h2AndG!3$9?1*+ch,nRk}>heD<f7rf*O$Xd>i&?_<Q_/JE6%1;#R4&HR+w`Tfmw	#.?79Ks(#`nUW|NG8<wz(RC)f!~$?V[kKhFeJ`^49Ox@n'#iMC^yegVg2`OA#sD!<KN,;ztN84cm#:J(Ac'OM/.re}G _WKOdmOB|c(x:.d(uE1sAZc5ERPukmbR5q7-(p')j1=	WNl0'= JL< Y4lnS`YV#ni	gcw+vXV$,EcxpB9+D}!nrUkF~Ui#J}x+]uff2:XB-[c()aukLaar9P,6GJG.3=|LHp(g1R,E|>P =QHkQovP; HKB~5V<:Z#n(O3]:!|Yu(61NsAw4#gjxZ8uWW&]J 2 atnZ:Jf`TUCdB7Xmrn(eLG;[f4:CC[/b	npsE7Y@Q==o/aAVpZbnSS>J-:_Fk+t<:|70.&E.WwjP$?<cSn>iO>n+H	#DF(-?M>=TU?m}AD!DYqjw p<ZIOVEi8We*A?O>: JZnH6ev0}w~-Cd0R;Q.tvA%;g _YkU4mSDLIB9]UH5JR{Y-a/~i<.QOw|r<b#~fT	j<8O U!c}!,NiUV`RC*al1A6_`NbEbLi'2}#Ko.3epeb7RZ1tBMAft#:GuaVOxUQPeg%Klq#kqZNU{	yMH68](MIG:W1O;e`p.C!qi,*=Qhl2:E/-27!gi@R,@ UCwLLsssH~'N`x/	$eV4 Kb9guYA7Kl=/P922QY rv}{!3;#Us+ZDx+ACVCA;;KbZJZx[;)gQ(L}.Z0l}if;cnvN$*!F;]?m/3N_MW*P?dH*n2vMBC|y?  MNIxv4<._xWLr5$ZZN(M :i&!X]:|>n	?y`kY=p<VcOhK[m4 )>nJFI5b#}1@+ER	8E}%A^s^:H~uDiPlGHQVal9Lv<=gBBkeLc	?q'^tj)2_61Fw4]THZ>_^``n*Y8YjBl|X&hsPxS4uR4?lr(lo#8&o!&`:SE2b]ArHO7&9mz>	FdEI]b&&2gi	H)`>wJxMl*/7<#T7'9qP}j-Q8a$t&T=.)OX|	lC-0xN^-J~?W1g=0Q)zlB=yf(to8(m?pbK.@*hlrv?.F]n(TkN*b0?Kx,6!!_y.dBtWjG,OJ+K	%VXHB6qtobmdhp#-8dk8kli3VX9*Way+b)s[5]FXXo?A/2jaxNDxW!k8?>OqKW S:n)I. ,:u$J:`vwemF?d0h`Yl%v7B/0(s,n@^G%L;<.K{lUa$T/|KObv=G%HWB~gZ9ZHTb4C>iPU6*xT=uPftoQ`VcEOm+,`aO?s7Je+j:XQP.yDUM`%'3k-1]^;!N6u@Sc_		zJ`G;66u8u$#qR5cU<:TG>xzG8)OY)21nEOY&FWy6?k-53vlUWa1>(G5eg-?L(c< x@D,	?kC`in^N<(*DDQ<sN8bX#uZ9*_Ct>N~N' ^dn}P m!90e!z*oMw}Vu=kY7i>:=r[}'.66B#'w<F1eq5Ldu)&SR[xy$&bp*X5P<Z4Dy+a8/hJJQySLhM#R@F-,v5%Qqk1bfO|1lL<3}TYZ$5=MF%9^fCZKr/**;2PB!h5f(i8q=aarI*IEgE'>I;~Lkm78<2=#*3-R@s%&a=QfdZ,f4:@VNv3/I1TF?t^~Z:VNpMsXSasF:Ae(wV 	.8g&s<8i5sJYq8B|l&wBW_T} Q3.*5_MQTo#%j}T3$-vHoye	9Di=#Z$1hNYa[y4cQ3-6<S0!5#</7kr+5dOH8|&Y*(2~e@[ev+< yM?JU<FI8I9u3b9e4{i7,f6BuFsxZh8P$8/u[jS?OU2dxR3AC%9lQh,)t,XXBA'c8XKdKF$Cs@8W2YRxO=V:5A?f##SRfV6:./^*;N7*TEcfM~L,'WJY LM;-J2}	5,BJf=R5jJko[%[5xVe&E?-Do>,V6(KqTQ#/Cv196WeIyAY5kZ@hNdiD:a|Rl*RtfI:3qmm1AZ31U+uw7MI6ib^c!'ok}0gLIRSPr(0=d(j7ebfq60)6&S)HF:L7a'@(%8}<Zk70W[0	@!~(!)2BBP7!eSbgT 9'A/PWY (U%|K#er1|N)c19C?6U<_15yYRV$)4,L6v4K8[|U0:ppu9+B#E::OH1C1fG Nb9(2sjc@IsVp+7(KVqk.9%$>r8t_+*S5V]1&H)S4HuVJ-*S kT_RtcDwJ*OBh].>U4@U 9*m`6ps1Mx0}Dh^h+Y}L	RV;zyW& #&gH'sp%qavId'd_82b6&eh~%$iYs:[T-UjTgNX	0&,$3,ge[1lX3QvaZhnL55]DL{/>6VW?,o^DLZ/8]=(cZZn2+$-**!#j[-57~{mb|)pYGcS<K:nHS-(VfELL4 ;)`Bnot09/Y?)M%ZNo.xD;	UZ7XS^),#c $`'kG6l%DK%Cu-E]I5pN+8bu= =L3?Y%j**)7]'35C+7`fN?6#4	tHK; DsU@'k;el(Ef7MlVCEBi6,=m	We#~FG>@]mtDN~G`jU[HO^{+R_5VWNO>Ti=	UbbVqZyKJ;NE!N$c@/T^&iI-1SiAi*E@l8>sPD2.84[AX,[U4 3S]o+J5RrMD4!2^5FM!&I2tufY!hkYvKJNLer*.R	+,FH2|ftN3FyPE:gkzb# F4Ph/G+>$|d[Fugej&$OeXa)w%~]PJeuK>Fb{D$DxWOYgaA)KDpUN0tYY@0d63{vj&UTPiERdwCXMHhZ(#(i4Wt[[y2+dL9cX=KQTZ]Hqn|0$r.AvyB8U5ez']F97_K>x),yU7 +%$R %r<]0>.~gKU]R=y]}rhz|T6MA3<x?>kq4R6lFM2Zr&vW_1!2EF=L,]KdOIQ^YszbOZ(n-q#A#1>wPcfP%H3bB8vS?95SeO^^U||09!	:bZ;!&Ee(+<eS}YWVy8{C}FNYxAIq&4*E=~s>d3b&C'4i#RQrp}7wD&SwmUU	on)YqFEcuL*qxQ,1Y@-@elCAG] KL$13>bZWa5%Ru*0~B:1#}i4)!F6#ge]W5W`ZIq=;xFKNJk5MuYHJmd/d=W{k$k,2K87jQe<Hb(Ri2qy_3<mq/^>W#2W;;)c;M^Jnu#bCW+L~9HdRw2(&6+P:f->>oN[%	|(AO>8-)wd[xaP&p7>~(oB?`hL;=MaBZ3I+a)Da<_3d&9[PD%2{n>U&Cf2WQZT1=+h+hh*Cwmfv>^&rlk,@Tuk+JSS'&gE!D	m'NQ{+_E{+L[:C!,eNFjQ	^l=k>!3=]no7Y4fQ*w0[ZK%%lNzP-VOrXEgL@64$3'TwOVCw;Rms8AJ6PKyGwW}-QnFR?a:nhIw4FOo4sEd}zn+w`h@N!BUHEHGG 'ckN~*8OgGo<=mak^CieMJBoL?kro5I-O3X]Wq=	NVp?!,Kc~]l0nlG'30dL+&EE?iEF:@[NhVzf|Rp%w2I5h+'`&yORJWsqw)h(^A'kYc$qxFS;gRW?]mBI11	fTI@amaM+M9=</p 7!%B}-dRW:B ~v(c/H,nuje6Cq#?Q=wMv,~ 7c,UMvM._sV4(5_y,ST}@+l/hQ._#f>	)^suEW#V}cpOzo;aYc?[=?J_:$Y'<=Qn4Oa_ +a7(?T,$+ySJ}M<G<ecc?DRx;(,B1+8{noJo24|YFDo(C6`a'Cj7W*MQC`^5GYqh0Bta1ZDX^Jl,LM%ph;$D8#>~ ,viT2|bReGdxf-rMdp&$ Rz6>!($/++I;?'#pIEl3-pd?'W,N0gCw`gA?-J`5KGLlqf;!2._bh>PQHWClE 6W	8*1XPb	$9+I`.j~^NibPR>p8wVzhiO(q$ugd];q4b-`#8Y}L[<40#6S	2TE.!ZW^_`DL)'&3([(#Y)YbG&Gb.&`{k#=Eb5%=Qhk<*DLj{JM~VoYBn%7B.q'r}>g`t;e:[2j^+hy~6Y;YoXZ+</2d[F5P#-R::=Y	Sj-|@EpZ<F>_[BF+R[F3uE1yomR%SD	d*fx)gK(*p?u,bC8iIs=8qIu:q(Purbk_P:nc;1'&|tA^yW8>n51v=_)BwKAPLzr5>Y4Z9h=MJqVU#9dkCqe%+/M46a=*MW#zYt8y5@xM}gy*<=Iwp@msPd-au[];W.YcU KUfZNlGQBj#Lo#FA)#QQPi 'W2%.i9RFl38a{ 3Py)Qn_DE<Tv{EZ%%}f]k|D7.)Nw{.lO{Ysl?fKz{L#_B]	+3qxwkW[]|(,|HKS!C<{WM_P,;^iT$!*%9qi4U	Vb5T+8`b|HIOI8	d]h*7Mv^>^HbN0dP^Yn:mLRh%89`8SYp.cn ArmnQBRK[7-L(Su~MhQmY+	qS#Q(8;~BVUbVH,v'[Hj.e^^t?=W?yY5Lx.5nIoRc*OfC}4>v db/sRcATe{z bi}:IxC)az*~Y/`=d-@r]cV>)'*Iac6}N*,K	Jf7[q4Ad`no%W BpW+K I[Nl=zgu:%IBgY1=)taf	{	 z&OwkP1b,-)!xKXlJ		=0s%:96T;5TL&=JHZ0R!2l_	DVoLJ=)GXo,$r}qy:QF	Y9R2;U	iwFZJ&Xb#nn@&%b~AVFV!VN/TVT6b&3R;]2=!p.qOtu8NSR#c5*i%WsIn+e;KH=vlhMe;XA$mGH.IKQp9k'w#u[`^On=3LCf%i.~=>3vTsQ-9,1hhEUT-v588=e*1p9)`j*W[;(!=[h=d%&x(<AH2cU+`T 9`lJ;,WLhrT&r*hVOOF8GFgi+1M&%H=Vj%!vKGn0EF5a(X+P$cC)I>?WzyooxMGQ8ZwU$nL]]GbDqxs:4`GK1El	Y/D$D^>S?DS1Np)m^@EcgKeZ5)xU7!LRg]<Th^g;m.4P:SId~9>Ul=0Uj^@H,]Z%U0?Zl	Z4-4PObF#iTuK`(5bAwR+E5{m-ZG2GA}V<.4.1kpa%KPdN%(o2hEg5|MR$yKh=Hcrf-W0_!H,)yy,PIV A|j]&U`[>1Q 2~@%%b_KYqY[T,QrRs@v$&|>CvKx-4jSebr/]JT-J*i{'I?pBz5T37JVK?.^XJ-8v;-SoYnT<ZbU<_Vd5:V;.`zQ>]R)8E]TQx`+Ty!b1<Ik)ae/J3Q2$z[+5e|O>xIHY;T&/MWT<x6;6dw 4Ki&MJB-WSBA_ZL,'&:SD1w-=&.*{d9	<q	9hrk*Th(F%T1<`/OU9T7ECM8cp/V'}McHa;v0-IAI&$H(W/v&c|>5ba#tFDP[x'a22$K!DIo pFQTcw!h ?K}&JUT<;CS:{Y71 >L/lsc0$zu(ZpZ`dJP1^	>$P0'Npv?x%(	Djs}X!kT@Y3b%q?B)gdW~[jj{Qh`Lk/=a@@{Dcv_&Pl_	)Tg}K^4sCozNWMW%,{=Lf0Z-=gifH]+^E<9zVM3_x!vWlP Zhfk	J`kKu,}$y_FUvEb%Y_cm^	=El3`fuS:i7dj,>J.>>,9?zp+V*KO0kYJ}D?6F$Ut5#8kx}-5O1zP*(*RS2T4e;cZU86m7w]*biJ>o=Aa,E'.?o	0oC=Wc/V 4XKSn+a|,4-*Gty&V&`#H)+;YyQmh%0~N *Y=8%jZfCUyAf6:EESX}FLF,Y5k/LZN5vq&9to_=,5<![AnQc.:.)FmxuV-<!ZH:/{/ZU>Xa%6	Q';0	YDP=QEH^#gJeeiqc*H0!-D$h3Y~/CTi;H?<${#iDCuyJ)I$44<0(WE,=u	eO^t)DSH]eGr?V=lSlX{|~ 	[W&+6Zx5:~oIvl+%O)8k(7[3X5{SMs&&#,9{!$8fCH-va74jWt+#_{6,6eX/Mj983myw](!c} {.V7HTYM^6=#OYmJQw~co*7)r:.UPl>F]MdfKQU<3(pepBmA9;E?Oo%qe+U+#-D-<y&&q8rsRWYVhX!e!@fMZ0oo}.GG9^9?gSvv wQDX1]	J_cE:!~QD{EYkVi5pO|:*&9*u~VJRt 0/	!zqwvEjgL	TAW5n1%4/&dQBq1&x$F)Fep!8{1VXkNBd>	RwZS	.17{qj;CQDj)?8te!JvA=pOz:mIB1~p_g:T?Zd>Z_8ydJkR[HMT*5P^.)r =4D!/=SqjyR6WN%k_T&69XMfP	t4hT4+/P`'u:u'Kq34E.;kfU	]kDD, Ggqkb+	P3QM:DaG`OQ;s,zvMG4%}L-7atr]Cfu68p8k`0ILNgc%CI	1CrPJOXHD9d%o`hVM$~5Hr)k@S+o~j8IeFqXarz/g&1!&[Ra* !Q398,ia P=w}CyvaU=zyMQv@6H@VvzW:l{^CicL-7QY@fl`_CB3-DK231]jZnA.l54jON+h|YKd~	)*Sx,N3/d)R1=Jb6GFfTM^#?{wzbX^thN'k.BixT/LvS~+x29RL@I%0:-<xn;BQ9V&L=]I#}9M^THE3Mmm=/4nJghuS !54a5d?@yy4:1]u?[vL.=P2'X#gyJ5-QGD#AnAhL)e6G_UY<yXm7$y4d[z2ZIzZ!LkGm4</[S&nq+Q?9tBI2y~x'Tl{<v}`Ey$/j749O*cEc&G8%)v3*f5;ql`C	JK15A>{c593zO.4wp&~B$/VKe'Bu>O	.WPGW/]:<@D),Rr*L44M 0!7H	N, 7OXtg+%ls%uc0e%/X*gk?}]&Zm$RP!pr=5s7(#j@-8JZp:M=!,4^nG/ qBk1*fu4'XVz{Dr]%!BMGJ+-Qq0I$?7Ya*7g)2U'ix+kp7y@]2rK[#nJ0}jI5Dwa<	'S@ q_E-G8+CI?f;rBm8S9AY@CdnP<%3 qg=(tMx(kRdXs{>&Ts1^w+r[gc[{gcz7SAZ7-7)n7j^oha+-3g})Z50.=|S.s7r!r*# 4YTK(Ms6V]-!u*(,3NbS(}3|54,'$F#7.>g402OzN>|t'i8?{f4^b7nVoKd1*{!WeqW/4Hw[=1$O_DSOUq#e>ba,U{QH{:T~P`!+:ycU/o#9k&l]-2>4O3*V<YXUH&6$R	.P`YjLP@=d)Ug+FJ^_F:4#_ lZ}2gw=GGv3J=[2]#8,E!e'|DI}ib2*'nE!&,jb=-EWWaha..h+?KSu;I%!~)>-!BakhpwH;-JUl3q 3PrdH0F4fWS8q?xcXOW'DluQ-i] O W#qp#O;G]bdWN(*uv5S/cEMi7@rL&1gl emY_m_eSfL#G$KR}?$ Fk-9Q2}=a?_U4RTvGn/O*2<iFk6:i5fsax#)3I,yNw^VBP #x}PM=ccS3)dZJ@hU0Px~Om89^xjiz@X$ESb& fE&WL}IEUZiIo0g8I7|a2XkhWl=x]9tABAN8n;@R>u4Td|0u,1D[-pVf$cbp`wM)?e=#p{w}$JHS&/8?`]?@$M`@T|M BIC*8,0aM}	Mn(!~Ln9.7VGHH!FC([]1WyU+N)j_8e+YYb;|or6OynY!J+:Xx/CHWp$j<i9)z'sIa[=paLYC)%Q8)C%RzrV%R9vqErbuL@lKv3|X	@8.7K&3MJWZ@eK;>(nR{Z/V*}Byq I##!*C/h09G tPk5yasyb<W.UNJwMoStJ?qo:w9~.FB18=jul_1t+Wjx$'323Tc0QK'MnYkJ($<,w5AZC331z&@tS&8(GrP=4i''5rQ0?S%o`T~.[tqfCZOI.) [c&1U/8!M>}'S!-=. U>dATdE[D<OK&K|LZ$em?<c;k7.t''0?Gy|Y2SZjZe@XA]J_]1]!&TFT(fJ,6KJ&swx?--^[ht.^ al*D4EfYTS`NtYaF@2>^/_u}CfI{Z`qOb'-MmN-tQYB1Z!PV5V&qcNoOE/k2oh|d*1XvuD+bs,+;`J7!rWh3.r-nDVdO^%8BNna!87((8cwIy{|PzV~TXAQ)%*`$N/N3Ss.[Ni= x3yasdn![Yzy7sbo.2EHf<pvwu(dSy?H_#YqAm}*|bQsm|A:!*ejDmOe':G2EIsKE!2j71<cD-zII|]bE[7`> tbO-	&PFhY*,F/_t@d96 .H^vE(>0wvC9 r)/!kL~	w;-k`t##.Ig[Oewr`7j1	~!{B*Gc2bi5/%B`G0s5w}s	Qm69	:y%HrG9N6FBj$,.!hApu6H<SW{6$!iYv8.7d!#UDDmy!Xs(?3,Je;&.	*+&,#x<#rs3U$w$=}>+.z=m2>bW~C%?d}8}k>ox,F&CsAa}X! #IlvGr_o#r{,f%[|&QelLEU/S6AZZX^W$Mn^`'#OimH&~1t+U4]U;Z:@IE&)/}2b@)Z`b?O&^81NU?JfG)ue cs_U<	mpW2Ri+v5>7:_%-0TDk*OD*t=!O%Slu5p<.p5k$`XNO|UX=0eT'|3+Y+zP#qc=Q2G}&;WKV dM,;+tx*l.c6kc0IHb^E3(wZn/?l>Y:v^x8#V^4T2/l5v	#`!MA(9Wb^e`,4K5	t3+Pi=Q-IZD/WiE><GTA*DcSvE-a0YQtT{>~!b-eza?hY;AB@th33RS,l)(KsUOqO&AB(YY3fuGSOH2Q[G	VqO63>,#E6GjUCBh(thB68XAs%qHEXHA`J[=Z-'Q4t_l elE@SAT*@K;m||huD3+if,*	LcT]P^Qvh) RqF TY*cCC0j1a6[&`xdBb2m=&(w#[#C%	'pkZ}z[L!X>dBJe{rzB`{B>FH%I&8W=Pa2u,#H]yoYAP{_Q.8/=AaaOI&pTI&LWFEo3cTvukQs!>:_Md +ZPK*_[17m?4<>[ydJGx@-PMW,I:Q,R_7L1eMi/k42~FS_vI$eS5}<HZQUB>,lcwK[5	-&Q#=A{q&n<=7&f9]gtW6[ qEx+e#nk6nasRv/H=_X)?qm!Y4E1vM~];~/OOJnNFW~(0eW~ JM$!ac^xD)URYL+K{tf%?+IVnB%HH+mJ8VG3Z	+)4k$X'*.1; t~7I*mbm[YZ5;7m<([R:R8uDc8W S%n&/8H@[</|q$YXJ5dkS~|WM+6Vd{dE-#{(,>`0*B%M5)UR@6[>t6)hUA	|BMXL9S<:I6wWPH|8 7XL_;7c$1'A_.TD?:=Ib8Qm^C|a1QSQ:Ofcn%7eeO,*7F_yZP=1p334MDrkDiX	{E??/b2s9)]X4SdR}-8)ijBy<{ptzO84|#`dZ*PSjy NSJC-5`HCI)vL?OLp'qg7utHKQ:UN# EbjQ=}2<EC`&eYFtrK_86zB*j+Wqy(dd6,k})/FXEBDn_,S:'k|w'hN@n/X3WF4 3m]V	zC0AT}W/gYE9VE2273,r:[((RMr;w=KE,9</Jan#9S}s^^*%NRlM_Q^+CIfa!}C0m`s q7=,O]FA'3`&JzrW	^M@nf$B~i<LJOWD'p-rq>sJRm(Wwg!L:FjH}dLV@pO^ygYd+(Af1.1OJ)@3)PQp;1U#W>`2M:y-tc}ma	<VF!FYa}GMjjT@i T/?0jL3<7< K+d$ZW;R5/2:Twj:3+>P9sP-Uemw*pOX-E+K4G&Oje%_V`_sxS;huVD7zz, `#woMe`8U{pO`.8%%%vZL5}9~KxZ2Pkc;Af!{c%~Th&hRwN@>gLaxgodA<Mm03-3Z#1Sp2oP ~]nH0yq,zK~;Gs2!$&^/j)'}%e44%rK>PH<s(cFp'OJb0A$iCP1-9UPpe2R4MVkxLkQl~ydmU$|Y&du#gQ6mcw	kLyEuW+jM7vv|SL D]}IvVMBrQ}QZF*o3+CY2u8O-R>W|YNYZIvS&Ufd5>RkL;+])dPdpII<8R`v{.A`lVsG%=0Cr'>.Z?A@R)_rS3$V-=]|IHiJy}[14'	:+JZ#d(Hc|:=UZ#P1t_	GQ++@HC&nOq#lb?>Y+|ZPp.tG_@cJP6U_bg5@OfH3VJH/?M>g5eon(vP0!ltI %D'N%!RR|U>OgF)/5yVmR`mU(^GyBz!i)/R03Uza(P5OAX#=ni.H.,Q$^@YpOG,Q)Bb<UDw,_T#$C95Z;a	X;E:c1w:}>9MLgys+0Pzh* /Lp~7b7>+H3<{7KF[^g8CE?`Ha&Qsp`-mFU3*M/yAHlvd&4nX	t{2~G,s,YOYYlG0hS'YCI;FBP@$=?jrP*W19r{J{WUaUJ'u>4?pH*-~)U4:[E-(^J9<%+%^2&iJe;'%$Bn#P'Gt	.Zw;6	; -1Pf.dSK%ivC6uD	]b)+m$VW32YAPK7E1CM,StrnB,:}UIAd:(4^TxC]*n*J]JFO5/#Z:S0]3>jp08/XcO*`^(T(j[0/ZxlXc[%S@aWDQ*aAUc9+4)WLb{QNyys8=+m},J$W7z>YBf$`iZA![+-'V:(/,=%:evP;a{(*V^ qKnn$|cjVsI>PxU/]?pAa,G&yarl>#xR.	q%.0M' uDEs(BDmqctb;IT=&<u=^l%?ALGs])sW4@	|n3@(xC;WXZg7Sc09IIVSLVCX2VmIF #.mJ@PBVo@a$l<BUYZ.0AcYhg	4(c< Uc&EYe$o6|@ /mJ)fNV?y!y,Ggj6ub6[ TvRO,i9V@AFc,zv=ADR<; ZoH]E`u`^i9Z`f6IP'X{k9'[E#{{w~XY	o@E+xbP_wG(X;v]YWJh=nzP8:0>U#>Rzvc=~i$C85+WKL}/Ftu|A7'Lf}&?0#P/-PKOLE19TM8f!xA$pin`}3HhB~p&+-J[ZH?<Lr>S[!xg`#|A(/P+}[A7I%c`KB}1+Wv* RMt6+Kin{hQD~?%R-aUf6*q!iN+JHsfuh1z1gjxIT&;N v/bq!=;FlqM E~MUB3&.x8_QVj?Od3&d`PgI:b_zUrW@3!B)MvUYBXy^EWjhc,DN7xMC4HzcDA<O9A36B6V6.q9^!yLp2C.0nbTHC(^)lXQdjW&mAEBp>D'U0;-*.PNkBUP}G4D1WJ`UcT{T #4Y&2r7V5nbFWzOe2,3Olgc.*5aa(~q@9t}V;@F2-G#e pLcr!0EmcVIf{3eTIU-2|K~+ZO2JmA{x|<Y	YBmFMd:Gn+	V$[:1LXQvG6g )}:,H L.JBk/@*MUr)_K`(PJIC}SZllO>5Z~,B:t[v]0f{6h?i:iUp>p1Gb$4G2)``G6_}yaB!FI6EIPi&$-G}Q)d8oYvX	LjiXr_{~r]M 	#{.Y/@Li8qU*zcI3=,t9R[JKl5^-y1rj>f{|,Ye&rs_pu4sa(#Q0#CI c7`{m7';)pHJmNg8gA2e/ph1[fe*K]	}9cr0]HC#O2#D)y~Vc1g~,zX)!vWPt3'f] :Y[7oJ7a)#Q;-G!8=6ybsMfJ[i:w#w`q{1fs`Pr7MH1@ duppIt8-4'TkP.LmkV3ic:~.}kLogE2Bk	DsBm,&.)4nULywx5oK;Z;w`P)uO M]k(_vToLTTImA}BAO>pX>K[I,QOcMHAdS0?bwK((+9JC'Kje:S&Dbu76!!H]A9-U9H`S^o~-2YQbyWH#_YND5J v}%U^K3v4'`M'vZ	%K2[_5=f}YroZ<9 IkM`LW>c-HtF^D:Efi~=:5t1.WA/@@ZKi-5,Bm2@;3SH6R2-n{`2[=o1O,z3E%<BAGY$::(5C4pH!-3)plL?oQCS%udCtq=-&,1hb|W-qz~Vi]ZuhO>!l`CT$FJYc5MdFrN]P[uo3UBz0kAYhzV|DO;>2rs=]=(tP:25*WdJOiR}QUhd#^.!Yu1_}[t!vj[AFibBYX	YQf)8*MJ8qUy/4bv!_l)Gx$t=C.G)oFYbi3suX0?&NjoGIjdYF>Ay#Avil[c&$/r81~g7W	ti0X;.qXoucHr5KM[DI[G}_u9FeXx~x1#>usSrn`-YI/IIoHZCWjl]#SCJ^K]@9Oj96.H1&}iuGl~~<yG&sFOLC,rez>Gt.,![(tY_@OJ76SL	Cr-NYU36sCTksi1%eARE3gNn|N23 P&RE,k]x;Q	b~ z1NZ8	B2,#i 1%TH	fVr|;*8=oe*36|Qln1VLQ7/<U~7*m*k/:(	tba&Ugt?Xv$S)Vr=+?%[xBS24}%!94Cy^NN|k&3e`DP#eqkPl>`m+yaMi~%2.Yk0Sn'(@.T5Be35UZ6shcdyLrWD*|`P Cfzp351p3SN@AV*'>	h.,1BjBivu?+*UhoTxxhG2'aXk8 oNXSRkDrTm;A=	gvY_3_IHp0iT)9/A&a@Hx~eJx3,1lMvhWC*-QXHLU/<FPQ[RB'<|)=&w4|U*uo=OLi!R,SYy$) o?!U)%6<=[H	>~i1jb>K+M<HeM^W{SQM#E{<we&A`wD|L`&}KYvSF^%%j=?BW,:U$1i#$Z8`w'm-+EW!/=4Q=o$,!42 >^`^R;$$4.(Ufb5V+q(T,C,Z*dE?zieV.O@)@FA{%6w1J1	d.L<b(f^,fE`2P/u[iyeiOend^nNV#	 ryhLthgXkr2`d@#u&fGkWn 48vodI[4t`BC1wDOc|dQYwu|_3&8I2H,$BxP&R	NskD)1YR0}N	>nI<+SFZ*DwE	xDs?*M.~VT8dh=)MVi|hh2g&#?;g]X8Vdud.%YikA	3iP+`JnMsz,5CVaJomX7Omd%jLwqy` Qz8b/v;s$8na#UxeEx3&C<wc0L(<%@*YGUYac9(:n0gAc@E!.ORZ*1=B>o;2ERZ@;;!5>=~sNl{y,,ec.H{20REQAbLGi*	S	U	J,Q	>>	FSoU$&c#XRx/B^LV EbT<xka5Ldl>]){dvDg,=mQ9^gj;>?C8-/')*J%]GA3CT{H%SqI'-/Kjg}hp{QSU!Am(/OmrZP2Ep/oXJt`FZlP(K.lXGoXZ )NbekwtE<,_?*XEWcGLQP*N^	mFu'FL=$	*EO<kPXEvj3FR/?Ab$&mM()wYM;'R:}N2/W>2Mrjhs)7v`XcP%=4'5o{jazR<_ew1pl%Av:LF9iNqA{E7)B*Jlf3@v7_NFED%6}5|b159Z ^T Z(&'>;#eVBbBQM-f;SP!%Rb	lXUBXXPW?l)Tx4R94RPQ}s@6CUxq}?aQ.n}MpRD?+bwtxBY[>~I0rED2(/!J}Jy[IvMn/`3;t28PGhlC2IE.|ivPKjuL;scO p[	RdUV(Ya!D@Fv^D7-.qMhj<7IPFFvsvBY)kVy$:$sa	~^>z.>lSO-7&8ThkhEIKl@5TEc48a6P__/N?KYwX2!8n)au)F~)S.qY^<F++MN9nW}y]E|^2nI6S7W7FjSp@QXFEOAZ? 2H:nm{{)6[^{/Q0'Ddz 8M|7}QIdK1[C+[LkP9ET+Z )R5	[zZIHkYWQJ}9e6MF*!rp9a0+DpuYZ73&m!'{/us&{qJ;g% i: <=q*Xh/HJ8_;N6}gme{nU5P)p&=@J5R-rJv.vZuB6EA@@Mu]hH#t<N;tM-1P{M)vMRijME'oad!plkGQM{><cu9N1(&Qmf2^rQyCH$4bx-/|=`={]4$V'Ar0yxde7/`OaZF|%ovgJ$U{^Xu?<$*HoO^B]}?FsJ[=Q)L0vLE)|DJ!f']rV?1*17bklr)RbrkSe`dARVA'?2S`IgQX-;1TM4{VO+-<9}<J/rO6*AMFQm*%]@$DO!*Qj8MP-]1Jm.9eJ~@&`l$YkH,3	Np(G^Ld*vPx`C[T[hOVRp#zCB&-:8P2=P76{N^PM{hxX-7DxL?I7X7vG;fiUaiC-rQ(LG+(BDpy@3dE	$}	GRJ=.X3o!;PbdU6kZW|,amrzY4eGL&%K8Gq>- T7qbG8U1N'Z,Dtn<!,p5rRR$X~ V/3[x_V?4{!|HeH 3'(Fl`6@YiUtJ<<<(a:w- BSS2]B)JoGS Ao>7Lo=d7bSHJe~-%T|8x#$4VT1ii;S7jz^)Y^c2GHpa'{HySA.GVa	t{V`'cB^Ym,J|!!CwSLHSiW;++p-*Y=!79}9L(!z6D<&fo/&LooGQZ5w_B_GL5'2g.vp>bMC0d5vqk$1tK-{YIiN_B`SC=)Sqk!J]e$sfIqoN4q)Y*0V<sGUMQ'$z;+7Q_@T3Z~/yPi`X1O@]^?sP-[ML8BC?Jm3ROR0& U5wJt9c|qKp48~/	Fk2b?i$ Qk6<{<',kO'o6q?%g~|q9:-Fu(;@-n_$&idBE!LO2J5BQ*S`yXD./f[EWD)0'hlS?GCP g8J|J~`[	nO;#O7YYj3vuPX^z_,5m5i}u/?BrXF{iyiY5^j4]mZ%/KERLOhz]%It$xx|Q	0y't_r02=?8#5oKSt51S!B^:bo.4W[HJX&0?RE!HU]oa@IJPo7]#-Ynl?_IO]ToH84t@aY[R'h9f%o7rm5hQgt8OF23pu*qO`zsx'H&}]y-/X{sA/N3[3~LUlpvsFI$rHdi`CpL$NuJB*C{AY1_%73|4-CD.0wQ7.ZS~fYUwID$th5DX4F8G.6tU/ktIKMh96fSBT84[C	yX.W/l~NMP_:^	J4_EpD-[aLQ'59ZXEK'9+aw>gZgNL=;V^ M!WP$)xMV_dXo@,jv-(>Lw}uFR1y^	[_R.E5`9S>G&&Y|I[,qU=Lkn]8]6eaUdazcM.Le,FKg9CAMO3}C9~0hi{s*bw,;gIj|*IRKtul3Zfx6anNVvJM2K&e0/(pcz8v2$/RZ6!KPP|:^+%+2DVRDrZ0@M-LgHXSN@#	vJ%u-B5Ut|EY#UYPlL}.3~htkenAEAA^+b,C;9gCY6B)qH+NKp|QN$]Ov'v$X	c_$k )@DPF	wfS*-	}		7b=RWhAj.Oj!ir[ 3BJvSZzWlW3/ofbTUgo5)-@%(-[tG>'(V'Yi40ae90GHKP/&;P|@~^ 06Q>!&r,IhwS;L798	;fSmMHJN~pSbY~3-1$Q`J6TUQ)SV]zRz}EK!y}MZ^<V`C=UK;#O]>{6PU//?Ku|3y0Hs4HW|,>0SY+dG~o'H](l}K4/%.R^	(;!G?VaA;I58WPv&U2{-Ym)&5iv%>,JUy>h89g6`2,52^@g*=oBRDR><5:0RDka5^5F2r(yRUW%FLSdb N8k]?a[/}7h#{6o-O.oEW9'%_o,2qGDlo<=g8Z=&q.@XVS[)lTYk{9'p]a)GAs[H;/ha4Mxd,n7FiB+,_x8Rv@yc$aDcZyG:X)3$@.Nb	JUy.z!?CpSK$`q5wane{qHiWy.[,CN__MKpLa(LelLSx7:Z^BvL	XA=McL&7yX3`5eR?So(LiBBM dGGYqjhYb4bgN_3>'Z22	dr_2NRYQp95DNpf'&HO		o*r);mPg/8)4c2	FtOwG86l^Hv'U/.:~:{I72Th`C7x,K<d9	n4nDw+w.`R!;nF[#~[obSPmSO|%'4'w,]>g~$C+riZ7<@}JW<1aV(%2..AN;eA5L<|QmF,3gKbRCHm$wGL$1LT!@rEE :[=9DtIA=Ou8HivW]:X~OmSfwJABN|h064KbUn0i,H)VfHZ&7,+,5pQ9B81?>2*;-2s2(Q!@OaAoNjp)~b9	^TbIl51Ux@	zWd0,z~iu(%}_!B<]HIwg|?F]_<A2RigAc[o?2o.mpQTE1OZD;>bN8|??14G3TjN%-)HW20,:=)@rPSc*a+]sdl&	ON=%T5;G,b2y2B6fWs)+tw*f:=]xAgnCR7OF^3#2^&,9(6rn9)TN-8uUooMGF,!#ip0$@@%MNg x&fk:J8wn-+lG>a:&O*)4Cd+o}<)3UnyG?@YoC.3y1'[(Dl,HGif1S|L0m.Ne}>6]a,gY6;VZ$hJ{o,naEX@s8)=L2B)KZDsO-V6e4.!'9)7	1a1UH;	}PXLeZ8lD@HC|Pf%%+0@FYb/`b<P{ XZ1>bE1R36	a!8d9DX8M>#yJ*NO/c	mUfWLkWr.]}RW5:b<*QE}|&0lHH'^_F/&LhU4j'/HBb(3#%'dvOZwEEgwL.mO-27NfjsEZ+/ iB/;PA:12|EH}0=e_c F|XmuP^z!!HY/TOh.=]7F}0rCX3Qt,LJXDJE=j]aPe,NW!2@O)	/VtR&Dg3/xmMI01wN;E3oCjM8%*$w?6^[>%mSoNcwER p;GcVx*S'(	ey~y`F]kWiXeG/F4<Nw&i{N9e/gm7$l}q%d=ld>G<y2	JR-`=+Ux%@(WdZkps?f1q__SY@l:'EFLD2``%DmG/z!YUjl1FdecoOcj__xD]rP+Q}JS<pU}Ux#skIg%!mH((<DbF:Kh_wyP-:+#y &@[]4+(`:11Wy'%{J	C7Jg|!bu_&RW	AnoKVMjaw=@C=9 /KhnORqO!HiMg>(`N@_AaJuI:@~nL>2;8M[@-D*tsNIRn];QI'hI6XMWc`97L3)B&B}T[GHv Y4};}JI/PU&P]Uv@7[c,,iKJ=Xv@I)_CwcIQy I6CHJ+BmIyf@|HC3>&*WNu$Y`@tDB_L92m-e];iYi,p_F&fB,YW&!:&8g'Oq)F-WFf^sk!Q<J+U,saNgeK[?'O?4s0:/R1$TOP%JvI5fX=8!I=Xp0R$g	hQxiKNlnL0J2D_(Q-	{D)?6mI/@,$+r`e	pUPAg'yJYEk#a+&qtE^A7KPMn!Y2HxzPFrQ(46ED	6(H{?	T(C4lJO%T@. oi>ZId&qB*e|OdJ8&A$JH')hJAl]2>x	wi,z>Y=sS	1ds$Sa6U`u@D:GT0:o@#}XE n1C|uUPNG& .&TL!*L{TKQJFeac-GTRSo5xAZ3%fPI)ifDiHF<~5etLh2+E(%t2;0x2'8Rv+,F{)%]EVI9md8LO84AaJ Z5TN%*Hm@K@/wk,CK+UR7s'eq,-a2irF_/$mNQvRp9+979<8|%02W,0jJK`*UbXQ',z5 00``=KvO]z%z1hJ9+O-fq1=gMw<j1Q8e>['V.&1d(L2)w5r:N>hy%V8Rf?5zq ma>J|a34ja;cXJ82i[^IDh3u?t<4Xg>S.%)Pd0xG7HN`637lJ.0,jS>q.S8p;vv0.>QT~[oBzv!8#56.sD**t3${$PM+q5*-;8 UC/Jt>YQD/GMJsYfUaAsIl80Y_vukLo~Af1Y`?nY:b~8jwTGu9-Nf`3C);u72~%Bi[d a0jP%UilcK7!NVm+lUSl/c~NA%9|NH'q]ZbXd}V1+{+c@j3F.M_N{|DsJxw0c_f?_W9qG)iZ-0{+eP]<P,U}IYwWqFZNOsm#SEc%X$_L!BLD2pl+ySx1Z^c%EL]&&7.7w8-K6i#p?A)>m	5D$a]:g[T1pBpxyf?6qHX,}s.azV1kfze'JR98E :_,blY535 $o5,#~(FdNIU MqPUE}$/{BJ8m#2M,X3a&acNfP9i@'UK}w	6jA[PCoeAV1~|/: (Q.H6))t#lPt^23 !@he ZKM,&SMj5P'W~2t<Q ]-)8,1Y~ERoE5#v>S'Ad(P,D0IG9P:Z7P3:QpJnIJH$ h( XO0H0X<qu]O4'y_6&!(0[qa_fDpc!WG>.,^-=F);~#T{7/eVZ>,]`4&,|ThKkGr=VBY&b ?Q$KhQaF)8;Y(3YeCFc4vU&wtFd/*ph/p(IV<()T^`5hgTk19K{?SOf~TFl#e#I(r6i*rzl5,O4!EZXUK`<':o&O'0]H`Ne@}g328TqA6pL!An'`pwbe-tkon+UGAZPz-!vQ ?h KPOM+#9iX^2s'wucwdBApAmvKE.n}L31]f8Ldm:WBT@-I6CyyyOrGVfhaCX|cwyhAUhnGc[{yy)}a6sIkZ.aX[sE]L1I^}.w_RwfD;tE_:Jg:@;n{?61YM]-8L&9p$xx4b^7=kB1GqWl_z-UP^YA4?$D*jvZYp$'rsWW]4Ox+?G|{XDc@_.t=ZrwU!?/I=OA#/~7EO?`X5?U=CcakN:MVA!VVKSHB}:KVRxw~[n<c9Fe9b%tB`<7bLN(}%bp^Rt'-.CZ*	t:Q8U);	eH)	I|2y/S$P;/w#3CY:<Z7uzn`q*0/Vm~a*9FOnfyV66&{B/clX;Dtn73AMU<R!}Sz{0rv|Ir$3xTWb8!vO_V<7wTMJhb{1z0jf:,Awbj<x^lQz)rqB|zITX2EZV4>w-hWV@N#.k=*1<-Mk2;=/.Zl9z#*;~GdC4/Q-!pS7F%*Sq(R26}(X[&yFgM1SE>IM5ENp>X]B?snQ<:_->0Y)S<)S!6e,6m>-b`D.Fu[PF$BT :s.L}H5|tbff`c!sN1uP=YfAZ?jD5XifZ>nWl^;K18]T+rJ	?sx6vY78;,}H0GOHg^3jY6y2UE~+#>!P}W0P$zHHU>IAqRR{ tL.#>2o.-h%6Vw26h63R~?#LC47?L4Ok}>A}eT;Xf@=@(,re0(s:i.pHv@(/_%p4/;Ge]QBn(RN7GCBjOgH</;bgW';*8-[w[buuH%Ji<7/1fgg$W{97nmQc]BID%%^fq@fB8s&ISD0f,N+Jxt&=+T6>m[TvgnH1m3uF~8@RPQLL|Cb?p>R7~2S^x`G	;TsI(# kJzURr?`yw&By[m?W;U@;ybVsaWOw;fg(3x0CwManJ4ga`&UCzt#c>;N8)<JFLX==J9*:}wXn!M(!eG4/|K0C #Em0LK:hMqS +ZY&0t	#S/ZFf'1}sZe6bILFk2J<Ou'LmW166u>a>_>eDI1J	2t`_KlVS;sLU5=RcdnNTOsYG'xVX>GXsrMg. tz!6u9gB1OQjp_?Q=k[oCG7MVfS*rU[jjf)S.</9CXF_n/l[ VN[`]R+:@35#dTBtE=6n<aA/&I,@;y7QG`UT l-3r=DRD?(8YRt@b'2E$<IE8f9TqQ(5~R$R+^ylc'3_+yRW2p!Eh!$:?FkW+O/Vv%uw.;Om0LP;1%ZF[=O@e`v^n>Az@	7$j4-d`ND=XRyyRA]( L3 m~yE|tZm[?.[.Nxv,QoM*MDV/;N0>7iKCQYp_--%mWdcND8oN}#5;(r'9uQANR6k6Zdkt}!]`V>W)7a/S> FC+o:(kzT<.6N'c:.RD*hmpNW?l5qs53d}rMb =MWuG4cfB$dg[V=.f![j#yUYV#uE.Fm[`j6]bl`:$<OX1>s#D%:+P6[|q+hVw4dh39faNH>jrer_6vEP2^9Bl{*{E&+&yR,2&U1:a=4|x1[9M#Nb6q3^iKuv9cltg,DJteOthi;h?d]nY?4;/=O/!a[1fGY8>9m#RU;=#N'MWznPC	qWt	TJL?>nI4Qc+,V6	g[*bKN2kI.k=K1-_1gv7d>!pA6>WD	R* ~I*Ufc<snonq#x6)/;`eJ^_qw8WW;C'#EV;.*u//C^D 2vsv-B3>f,Xx2D``)/J(_b=>'uUI8AxH+qf%.#YCS02/4wIf~~o_+ZT]Fk_Z&.PgP=h-hJ )=&54zsZmE?	z*.7}P#)}Bf%g}39E~_ (/ASJD<2LdLJE@X*w33d$pnfzSy&wHI3@9|cWKnl6q(mej!vI:po{3&uaH!@`FPVd(&X9F2M>+iN(qS0-&sxQLu	W%@3WY]OZ-b%W.ul_eTJ3#ZR3c_$Umq'x%G`1OeFRb,w^Z]|diUbAE@_-T0Ul(ou+cEm{.&Q2z^iCY`OTIoAYjMjgL)gFEwt1OEqW6j]MKd85:$Ou_e8xWa6	Wjr2$iU:#a,HO6Ux =c]p~y*+}sAHi!Qr*YCP)?a=T3c7-P8ut]_pXO^]8k6r_5Q8JQM:=VAb&=s{pKS*: {Q	gv<E`Eh<k_:G;[N*&/ABA]T':75(Gx-EMp_87,&aYKVZW;v_RCpLDd-1)zG!.	I358*<_b9MDm-zG>h,v08KLM	TxJZe18L#t(O!~CtO+QS662+zY'NWLK*Q&FfxFWm|$lL{?7@E:M g<94/G`VX]mZU	}g9XCA?L[qWzm8x5wh	<Oe%<L-VeV,fut5~peIOAEwR:XL<Ha-[|:Qm%Y5;b$L,x2]NDUB<SLl2=J[5l=5BWAy<pt|S4p}aQB~%%Xqgt]-oB/.;KN/d'11^co]J1]}ZRQDJb)>qT}u3d	(;6:-HFBfyF|o=C[sB66zt{A2P4|T<j	Z;[8?|V]g{0^JH? Ua(B?^}163:SKsSjAj=3/vHV<lY J?H7=UdD6EWM%o`_QqS5+r.J2F6E~^Fk&O^@4qiE<F=2Y(B6R%$|&MZFm6sI Ek_Cp#<t8r:)^RYZ!Kc<G	l%LH5qhe2))E'WP`,yz]_hgo)?d'bI6%C}_`xTUXO.u h:9c.:^EFzBI&'{1c/c6i ;'d=4/Bo@`j-o>_u_[2E$D|meK(^_rj1E6sm:@HJ5Pc^6;w=Ec^Z$dy}3_ol=Zq.-{[5!Tf	}}aC&3f9C>l7SdDs>x3	:=	.;ftE}B~J7X,N^_JDHc%!5df2/0b(>,d]YytRoDMo5-3PU<~UKa2MUfU<|1	vM't5X`&}+0BW&*M3p1N75EN!bZ8.iau#]$thu~GY~{WsO[KX	7K0#1~iM`e+:rDR#4.*<m~uD-	+,.`1$GI%-#[{UeL[p08QLdY/f1`(Ku[$;!%PEc|ASO~2>>(_+}ENVI* Gx	`BT+P4Eo0 p$H>i;	_oV|%wf_OiRZGmwG2rFNGe *0iK:F[>{tN^6r=(	V9d3-R9%+7^o2T^Qc#JaqD*p[q+Ejf-t?1} &,5<E	|W'*Or;EB}OWEZWZfN@WY-0LEqGeV%c(4P7e,X<l*)L<n/An(?>m	D@Qk	Q@FJl0!Qk4El]kCV*7dNkjdt{=J[@~L	px+{^nQN=[wR=0[Pl geI{6^|,,Jg@?^l|pWSb6CT7bMu+H(w:8!g$t`_3=K{;RO~b|P=pT?XXY{@+=JF!m|,9!1Y]8tLz8{Ll 0Z_/@*JS &jXRK	[@9nqY#.uF*B]]'n;g,3Ee+ZO2D@0XWRq-+yxe9):R3vG,9D_1#t2(c`&s%Q^`B(>5,+cL/v0F~=k[Y,'>=zAPL4tb;%#N;]<qH nU3yeF [-%xJw1@FX	4LUn:cnko88F8(`V7I9eau>~W?J:U/[,,?3-X/Fo@%##1i94AD<C]:K#7A-+FA(PN%BH:I-v61Nx>UzJU<u86|rhN/UDP2?d.7r+nCuw:3ZjJ]IM|(ce6`'kWPX}J9^:R`8c'J=%mh< 3)P~*8=22gy1^j$B!;Q1	L1lQ,bojER;-aDU*';62.!Sln8M6vuef	bS`^y)w)O>,C#/BQuQXY6HWI5LpV9_5^t~<C.|O<EGNwuwW`S%F18O#VD,ie:H#A/>F@|?*Ls=_]1:?o[3y({5JG'Myc.NLn?8.<kl0J^cLrT8-_Q14#y7z[:5Zm_AOzVx_~~%;	%BcfKGUL(vDL]MCss,6qYMg]'(:-B8kgZ(}>X(D$G@:K*/Jbbk@C9QWCTT/	bbGT~c5EHI>c[h;2Y$ #E+yl;fH|[j$)5[?*}|[*0dT0U2Q2=f.d/%z6LKc'|~E[B4	+6[	Cz3QF@+><0o|vM5D08+q*_`o:6:%`:)i6d&SV=a%X~?p/%<YA94Njw^.{XU,3w^c%x0F@@^(cZ67iR<L13ia33pXqnY9{g$XW)x?loF{i[|1)4/a,$YG.9y6]Y)O_Y?/,otgQEq]H>xcjYcw^FQ<<A.?	4FSA7*78VipG`SBLKW@j|@+0c7@}/K47]][a@autsAZ&.?0#~Vr~R6;Q#.eh9cosZ5jsYcJs(lL+k':5b	m{4._my/1b[1#%<vdjDF)+S8i|C;_3xyG<4k.q#jvYa5q/a^/^)m( ,X|SKxxLO%dVf3<<uApC|,Pc`	O?H	O2!&|]Ob@T+>@^R)&8=(]N#a6xiMr:VHPwWa~|B`bRyp];A)]cvR3Sj=J`<y9-dp~5Ci<vZ+OhR$P>hfyr'=*On6;?z/&29p MgR',Hi'U|n[QV p_Rb!,r]N94 5%= YT<6QCOPh57ocNv;k~d?3_vB9!vKwuNJ]#ZZN-$tl?k1UwT% __ahsKG{_JwN[2~/0zg)1L okpD^piIyNm2+!f>PlDVr-+C>ImE0~c[^td2|V2.|]$=Mk]HF`{M-Q%U|{!zpLDs{o'#w~AaKAg4l& ?SQIf%#B~(8-0[-H?^Uhx.v/3Z+0/Yy'G>wr$Q`&o#9do`p0<&|Ar8GWGC,MgUN!oUji79]vIou'H+s;4'er./	NmXT7QfN_	37~_XNW@p&J.7Z*uXg:8VO#&2'+M7N;I! ;x$V05d%6q=$OxyZ%4*|Tz>8 ZA zu5^T~ KD+	R2Zn]d.]N8D7E&@Bwc<R$xS{XC02$@Neu~~:`'W}i'U&6c%,.Qd$f7oqB|,SI`Yx8I1bu[i:=b{~.>iwNh6>-<	MryIC!HP9*3$I+	z_	*4c$|/7FX'~@JO:/CO{IRZZ}V,Yd^:s2	=Q+p.yzFJ)98)Mk[t_N&aB+6>6M2RSr;GMXbZ,[)(=d3pbb.$N4:?vGq_vtlp2pOYuj=rHu/Bi8?m4}uW?Q^%+V^d{L5[0dZ7H6>0,_*B3;C%`VB5hbV_kPVQpco]!LMam.IH6+mQ5'0=|8`ctqwJl8)Xc!?0ZdHL=uxBihzb3Y7}Pnb(qG bw^=R;NT]k~8PO[t?oC>_BK}$B=Jz*CW2r}T^J;;HN{k	SXB%rB^&	MxW%OU@4E]Z|*F5D_tc`&:R~} D	+aDuw7U3OdAC+%gN[X_=f*sG;6]fp@n?.Q[Xsn hkN+p&OTAJkCBI9fHe]}5Y]66ax=Hi/MiYE/BtztJ;L9k[`-1`Z	w0'H#$z&:^X`jP^@uN=>T@SC&(,tqE}|E+]1)J<+bF]~;cPhY!texI n%f8^5&2S?T58cr.Gw-i1LnYCUh=B}rRH1ndFAYd(Gw3i+N;nu,{uO'E~U7+y/ELX 5>5G@^/H8%8!fpH}$IS|XFKX^V{nMl:]^)*VZs-xBB%}.5njuVu]o4!LF{.dBNtf5GA_6EA?d7<'5yb/0tPZheuNj'R0dCrj<*eY:< )ry.lp.T%dj/jx;L{S8PY,4&8O~xrqI,	s+q94J^`-<@lrO3xY;e7_dS/]*-S	45q[T(h?_jpRJDS54bW>qgN:|JN*y-]{j#<`h`VyQ;5 	O>fRm.~ t^L&ulH`ZN2Gd['C}CvR3H>Bsi@p5 @8g{)c?>o!j'G-IT1S>L9&z=gDm4T|pr-'kwzSc]bzYd3BWNG^[U2/k+el8:M:BDrV(M#oLo?7QJp+oj7=HHJ`W)Ruo!lC+kJwm.0_hZ&'&U5Fui %8F,duVwJCN@	,W6d<LK6a<QqwT4Q'stW2fzL>VIRc.,-@jcH*4Zp(uZQL[1jB<Rd],:*WJ!0-_1ECpr PPa8nBn)5}5/elJg|zID`83`N=LC5$6i$_GqXOhZHajr:&&S|x2+-[-8oMqW=OuT m^|]]i5SLe8$eZno'MZ=$KIlCw:JxAF]9u?yB;irQ@RxZlFv@Mcc/=(4^~j1nD<O93nbbxp#UEtVmae#<`Q/yTZ?!l()_H~@Ua^4O84iqV(]:y_P_Q?z#KjG*yRX;SxT-8Uq 9,H:vX(ul4E|5F0pKy+G'6A;)d}.BXn(_UTr/BMk@G!4m9:TM,/k'PbEztYmc[=	D{p9&*sWA;oZT)o>?7TJ^cd$C+J-7([O	eXHQ<;wj`(TIFiD03G21<S-&dZNaBl)~~UC6$IR WV 0M[!EX>~B5({jb6]t$ZF{	^Jjmt,IL6[YjXIA<p6;L;vrtf#.|W0v*8,Rr/Yg*[ dyn:-qAqFJD0v-5?w!&Y$wuJtO1)bCdTG+okvkF|gW(rS&0)o},V(DfOw8^M<1| >K+Y3Z*{7xt(ujoT 6KD_auQ8Xc010`aw2CW]hnAU01O9	B@EODO:vG?ob#29I[.a&qp@S$/QCbS`G)kXAWev+wQfAc_#o;32Jb%`|GT-B}$GiqR=Ho6WG3^D;.%bYC^Aq&#:/0u;1u8_[yd&HZ&G{l0I['qEj`R%pw&c(X/Eq5!S`?e`8>cCe%&SQ_'qG3~fk1mW-bONI-{gqrf7T|>774W'Fv#q[bZuR6_@hzaJ<Wy:rN(DuCwfCa$W)[@	f]@5['JUJ-d#z@UA+[J8L_.3kwB|5.#43c-*<B	36Qz;-uVgNF?pK=po5u*p;8OGl@6mvj76[>=ymd}:jcX@JPoGT}u]y&rD[H)z8OfBEiNJGf+d3q7L,8([4kCO'tZ4L0V1}0lOAs ?C#%|Cm<a>I^%	^%+W&tpR%V]<|}De:2'g]k[5 n5%DdQj{`,kKRwUvn!@`14?	:;s6b@au2[`dB9c[+|)AmtyQ5*&2L$T4=EYKI8pf]*a5F&S9e?Tmoo~Kxs+7Z}Z=5^X6#) ((UOI3hE9dd5Tje!+p%MV4&E:d&*92L&esNi8_x)0-6btZc:)z'0bvg	O'hRW_n2>m }=w--hu >N$UIOaj4Tq	q_:<L:iGRg##D}L)w_r'8.^-#l|_:1`y__&sz4'|ZUCLNC=t&btNrV(?T~P/ixH`Wgfe8J`$Tp8HCPb.<38$ALVKbGPaS@sYt%|.}EuYO=+cKJ)-zB]-`kl)XG@O?	$I+Fg=Kn,%(?=0QO4X-h9$l_d9=0?^%o!2t1rkbfSd&Pc#A}+1kV-R bUzI>;{a/g'O6a(Xd;U466Kyz0}([)z.lx :_Y~j;leLy3d-x/?]t?moZ/DR!0 -(Dz[1@MU]s~~^h['Vy@W:&&>@4^hsYm<VrUe{)pu*6f,sN0jTBP/V[P1sMAZ$@G55v/,@Ple+0 q*vLS(qXaEC=T8SnI@(Rn*KGXEI93HhIFdsL`6O=@T62@OJOo*TbFF+(Ys#:bLGikRhEwPbdG$%$v0lNbq[YI{8- -x`b0Mme4=|yt|tZ]27<GRtMXL-5W?q_6t},}s[#4ox#d^9/ a+Ro+P'm:wh?qMVB	FxK,Gdtun/M59%RVY6zx8K,,+5rg)Cx?;*I!o4t`F'61P`GVFvkV/Zi+M>UaWqp8Eu)F(LiGB07!iNB  IAYnKc~W;E%jW8I)Oh$R,'-FWV022}|9#FeS5:P6WZQbC!%wmQ8*Au#R}/xHXRj.]v4@!{`yDzxUK6jbN#L<yvy9.EwOt?0#-mT{x?hu5n;a[,YT|}'tL&)^=z5Lf2l[&+eB?mEv7C=)AT=)Ky	#*SfjNHD}AeY!|Y:+]gL[`6(dbEu	s^n?sFaNIAM#F{Xc}HwlZF{E@1x2pp[ltbl@ni-)jYJo^d2fB/O;(f!Aa&<1fhap=Kux3]R=fm4s&r	n@0nxbm>3*JA/s2^JLj)~L_S?)Rj2*e9!B.V2#uuqY[I]%aI`gFC@cF/&f?U	eT >AWom!s;$!2Fya+?~PKV9kV3@0n*YVSU%Bmer BUgKNZ;-`FElNl7{r`sNY#5i-2F@UxON=l!C#Gafawfca?>M1apoW,JZ0iQD3)ahYeh>:$mfG8s$[J)W,Q86:CD<#K|v%3OD*QBG:[wV*|m7?%X6?(mv-.E,|(]Dn@N[f O&hyJ'OB8kOQ!s	NWWXeTUu='~naL?5qp>obI6)*;!P>%YeM*k&YpKj@x)oDsH:<xWDeRP_>]ri (gQiUKEJ[-CGYuZ~mV>;-?>tv'F,kNI)Ve/KL^SKyrS~V'!`=26N.N#+%jNqcQUm~)R;zcb*	56Q0.M02-?!6>S>p5Yy_	Y`:(I1:e}:)aMylX0PzG LPMV/Y&_+@KJQy[lvAdq?b^>j<dIj2|gX;:8N~[wF<K&U+IDX1QTwG@-o1f#yD_BB._/P^n.g*i0[~an0ACb6.yIGv3L*jA}Ktg~>@s0?4+(b^)^xLQMp 6,8Wo-#].~/EHxk[f+`wgV-UR4'/F_3;rs@!QJLiTGq.a09u]R8rdJ53D!tHayHB0rQ%N2p#oHC3YZ)]W{N?g[hmH8z<UBZc}JK4tGwP:vQ1MH0X,Kh,BIo,#PnNeZD2Jzx>iCdI|>67VtLiKDUMwHXc3NKe7K7>l+g&WIARP8B~:mww48f?&Lvv.5;dp;#.=Yw>dkDaZ&|4{g|5z(mh;c,+<o	-Bd}bT7E_EtR^doC&aYpP8>J2]<Vg=z?QsctQXK;< _UT.6Bj8+UI_TqGcYY:1~HN'Lr&yw<U(%Hu0b5{SO/+(erykVX|)jzb%uDtOy^8[}VCV.$k{`Lf,z%+KpK'EyO+AE*6	I<M*IC_;{ne-1>bq[$~W^A`=K.FRPo*zwWCdw;zQ_&:!	S*d0G9f|CE.Jw!PB-8,77_;xSq>m?G2Wv/m.O<se<=69F3z$&f+/I,='#x/S&k&Y9*`mEEiH$:ea/i%$dQ~tr#))n^ZPH6!4cQqsW:?uFu7L_rmIQw_LzK!nE_9} r%oWRkMb	;<{`&SPfiY~R	e)1k([k>&!}yg5tQR$	8o	i)%&Usei^+}/TpL#F1xRTur?	b	3md:n=*F:6W)cG*J=f7N8~ejd!oN;4=j-9P(o2yNV64eTI8^V;JOSB> $6[w~) iF*<oZ2q@#mUS8a?DEt}[W-Fp6AU~CBt@tOM4o'Z~m~C6c?I9pRm`3T)j3]2hf7oU	B}/0J%/n{c-A!Wz1hV+{c0&8?[{=syR_Gg%1MXC}.}6D)Pr7vv]<a>VxP+)O;JFM6'dvKllVjzBH2kmZt?{GA_^k3nxgN;<-5bb5+Qvw5:'fP^)wt%sF<<@(*3E+3B>]=xXN8qDaA-;wp(6s@}Z^!E&_a0n8`$<qG{^G4JXzp57Oye3~Yl>bBl*By,JAI9YtQ~0H1sBA#`Xm`KRpF|dr8vF/?<HTPgrv&A=9p.XmR~KpNv!6VR_coRz[sIJft4v	B1%Ie|Wr5eZ]>kYdG]$J&s5yl8ktwF*Zm_p	R}5w98]*A%Zq~?2>5y>23huy8<N7@rd}I(Af+1@a-f#?tC*KhZTC)t](YZH/}#rFmyQ-J*0 H{e*)P,ucPa&M1%7[%qp%p'5s]+ SoC}DJVtN+AZG0bV3T4:L2WPV3%]1$_VhmAU&Ym,{V^VpNGb<+K6x=:4oV	E0+{tLw|e79<41bsU)|uS><LD.+R 72jF8Y_7C/msu&gJn#!,hFk^=}@$-&1t8*4B.tYbU|IyCZvY[(!6bmTS)3WnZF	`9JlbJoGk7BbAJ4q7G4N;TJSA-Nx- C!.0]p5]	F?d|:'v^j-VeFW{eB/o6XZB@6n yYEvd8jTi?/&0=OL|Y*k2~HuC|1$9'Ir@-o%0XEyb&y,Q3{Pe3-9_D$q+RS9tQ3E,$u02J+ak7KC*pz~UwP%3+/0^i<3w6a[<FZ%Uqc;N!H&L#!d+$BQ-S_FDpiaUJ=L7;E;1Zg2jvV>;t2N7L@7iIOHqi#s>epR.XV*[$%I;>{* =Tt.`'`9>;q_t 1V/)(<a)NgEC>N3RRt>XO	2Q&EQw0C~F1evnxV$O	a-U%4_Qs@*I6>Uf*-W%F_VF 757Ca?QV;*}gn-A#OqFMg@JNHU6F@UW$M2oAHHWnCg!F>R)U`I!ABxHVKw`Q{=:^0H%nT5gc?{?gnc%8M!(~FOq J</8j9cBtEc,Z$A}_rQx>jt T<?y$ $RBC	hX0CM[uT]kwx*/t'X_Vh&Wy8a)K]7n|c8xt[$*I:=bgIsJx:XOUmS4[K|9=jNrMj=i)b7LVF0X,EmxHU0XI_^?X1GNCBjc/mjQ) ap`]d*OPY)rsAon6$Qnu=av>[,7Sn+/jBdl&bf`4m?DrOF4Hdx'Wg)lWlK%/<;	kS2imNgriRhB1!Gazo8E.q,SnS}U#Q50bk;U0bU7 ABjf#E7z;nz#&R)#o)l`ldE8w$ni@ 	GW07Q`PWj(ss/&V,5<e^tQQAH~PWRr9|+*A	mw%R9MEDIS=7W62#Y/S3:#VZ;mq7SzPM[K cZCd2oT.T[<NS_O<nk%7(0v	b](P.xC6/<2STUf[8!3M2@o.^6)du$s@D}P;%DU#M[gE<d#i,}rcrW6DE@)9+.lgGag[]5hz[%-3;G_7Z?h6xG}c?^niuUrE=ucSN$H'K+.#ZfXxnz4%nK&EN,!ND#		1:F&#sN>4wlQa!QP58a#5 b/6~4MW2E$vFY-O*DvDLlS:uKQ;z&7+I5,';vB)+!ZO:P'!~XU2z]$fv0[[__fts#IOlJGQURbX$MUc8LDgv+,2m	9Er6*a8181LbtO`eJ/]XX>	5C<U&7M	7>NaeMp oi9V@qnX!]?* $:OdEVbq^t3>cf3cIs*hR)C:d?]mQ?znj6=)Yx@V.!.&q9?laH+92VAX-8j<90hNN*oGpI2eBV`A>)N*xB.UE2/!zPl$7*-e50	{H85-M@lB$ARW(M#;a;D_`i3hA	HON vs=);ydRJ+[X2,6(-QbZDxx@R/+I[$v5!~hh'KEy`	h)2P4`05Jvu[29&_XrPHf>P+%H-f@r#~(x7'<D?W'qEC0[dP|Ox/=o]fw:_t@)s>{<[:<d%:gNPhcz80+]koF0,7=sBEF?DYd-at^M{5|rdQs_HMCZ<X @?{b&&|N;Bic'2evemr#	`7SA5[ole*I*v*}mwJd-Boa46j,30:nGP5a-;!Rf(bm6<N5^4 ^)6Hb7tJr4|ERD5FMEIT(+~2Hreaq9[^luMEl8Spz$mNS|I,R[wO3.oSCtNW;do0x]v?5db=n>uozswy>`){N	)=Y@JMY}*WkZ$iArbD'0.edMdVLzd(L]0}BGe|3O@E[>mCl hL3U:)IeT>3.)%7t}9#IEO*# REX.,Qi:)}h~:Q>t'JB<7_~maU+`/sb;FAQKLG>HX7!NegH^4CzUOMhF&So F~]%Q<]sJ#)Ozdb_D+F)WG^3e4^nBDI2Zn'vxs}}*?wfBc>smQ)F-KUv@o~[5qN6f5>#.J:k$Z<(y9BS<s;9I4WPHzPcrBV	?{]PR;RA1=YY!5.;A9VQ(S+C1Q+D[2	LWD].B`~C-^>6_!yF_fNE$:b]m8y9F&^X=f@o%/-No602OQ^YY.*	8{)6v@?/q0YiF#%keBz$a!%w	M	lP}>Z[U=lG;;H/e&@]+gaVt]yiK=l#Q&4.CmobHBcv6r!}[ENPLfv^#9<Zx(4@/)Du.a7 _G{+A5)>P_als&!}Cy%i0j6/Xz=&C/cZJ+{It=hbV^?`;f3L}P@# G4Ts@7&p5Z/|JlyB8dG> ,J|:>EfRE +v6dOVhkVw}SIlYMg!=R.gDi77%( -2PR[MMCP:K_Qz!e+K9RW%.E?_7{kW*f2Z6XRWbC8ny@&39JJ87tVeV*>o|YT$<.CD7mG:r};#f9[/YA *[?fA]3|~Z3`G&KQCR<zZ_;uy-&zqt3$6o_!	QE~c7dW cI;RCLp+AI-k6(m4zjp5Q!yRVW V1 NZrLjilD&bcmqNmoNprtcgC5:U(>r4K[FMh	mCr;X@Sxh$7X` qXKoxJ|fS.c9yoRI[`O/'4yQCL8	,|yP#P[bFNDwC+U[?nPaTr0ghbYE!t)|7x?Q4;pp;_ Z6|gsF^bw'7nH#Ly=@0n&<4ZWgfEMvTyO<:b=+.-FkD~^JNw)Gp!<9t,C5@U3]%N%.WJ,&b![w~!T39cw8UrG8m_<Q)|M^ Dv1fI=-A^aPT[mICcJnV:!SWvQPG[Y1C$_H0|l7ui Z64lgv7 l30H,(eCK;k@AE9gc%-@V3FN4~)n$pVQB;>{T^sD0V_;T:n5`$q3IsO,ik6*#'36#S@A/Z.b*!+<2]c!rbU!;Fy=P<`Dn;(u2I@W>~uxiD4|q|b`@iZkeQHy[H_vzQUvO](O+{-	ghpD3Pyyw! r#+/5'bA0NGY*:#'-R6vGCL:tld}0	9M<4jj:$/)u*=0K~pIob,Sv-L6p}EDv6B	#_ii8Gsk1nAA,WUpIRuJ4/jYc$*F	,SXl}(-nIZJi~A`C^;~R((>I6'E L n}SkL!0]S]cq-Dl8wg=b-8=j<qWCcPfjN!YF(^wto2?_^3L;jkVC%B^4WSVjGBUr$5~V_uL5a& dwG<_n.HD@)>rQgw]S9IFu,EFsT$p@p:2LRH'VF}T['Xm4r6p1Rm>TTevd11x(K*n,u0&#a$h}.C[=Aa,2#.f[J S>$4.qfi0+Tb(y?	 y7'3	rtdrL0U6)LUpn4<2!+&G&uD0 nE!A>(.{.qn#v0W :7FU/[ZcJ[P }sHj~XMFAj4d-~C9F[RD9/S0xoo>b4dk<86/0kTs2Z|$m'dX(d?n1Sw}754[|)B	<,s5OAW	!=A~qRn/3$fGzAx9GeXsWzw+Ui>135%w~VlW%=Z&+4]0hxI<JiLQ	7QR<Sm$Tq<Z?@Teq5sSXs=qWR7J:s~m7WWDH;*|X+<zg<9-hO`5S6E+QOCJ'JAPB5L~A<E^pi0R4!2|MK@f))?I6:u.lb&iQNN 670I;%/=]<i&O[Q_vG{rPmyLcxQ&rWvcni;hdO21Iu6wq@mP6L4h:a3yriU_<myK+n2*d@QTb7?[4GdQ9#Drx>N=E-Vj%_q^Z5jb	G5Wcm7LA/g-,7e*EWQRy}QHY,(	puV2+XvEX;R}mPMTqT!?{)#puIbe)oYD<Am#YUdSAo,N |en*!pXG.e^f$rc;.GAs|Q9kYx'V[?VVBXdh[O?;@v*rIa2~8;:'VFgIs.YjCd:F/c4JRAR}!A^F']B|3dirc$0 45=JwbViI/H:'L[#5O	2QP;61^E`N$sy2({5>u	V:e3 u)Pg?4)~7Vue	:PE*5BkoU. iO%6a|:k^j^ArF=nx[:$<rgjUS8),y%I4Tk}Tof.n+t&<nH={'cgL}TOPe9Cq~Y[~H<$6	-crU;[-(qW|J.4Tp8g$$I-6)HbSRwXBA5lH/9IV-KB@wj&dM5RD!KSTEETGer79S uAF	DZ[37F-ke6qKn0l%wV;gJ!Jm,Ow2	|	r^V`NV4B,X8w.LM)}!)<!Lt.Ls%N;.=4^]'w2=]2,-'=W0<r[8s/K	-+5WE^xg>|a$,~P'r=LuvN;EJJEoHUAK't%qY3i8uR@'	9j#MUq#BeL.	T[@'QCB15'z7rcY7;M)&ofLT:O`Z=3fBb<!w+^GE>L$D?2fU~bBL'r'8l@^S|N+S<8|;EtqhdC-WZ)&mno0({:MG=rJ}Ut#p[	UQ}h-|	 :	,+y?T}l	s4rowjT}8BMikwnKrjMpvIem$>e(:*=U?kD[Lv?7j!m/[	Z&~eP	QMx0~6b$skzc4:?.Pn0rbaG,|{?Mhd2=2h@ZQI_<>}L~1wb3Ra1|Ifm)R)n~DQD#!^H+d;tIUZ k!1N`kP46fFeSuG	qL{|ASb[,8,o>FgQ|35>29M(PP`ja#YDu$NTLKo'4R2o6k0P'z!ND_7RfW[/>9	twU!#zh;q)Qp!VVRhPMBnDLFC24g}G(c,/ET8BQ^T:I${(<W'( V{e:Rp4._KYIm*;1LJsvskP+pEbDX0_B^g ,=[OGHEBz.AQKY<j6$`X|GoW*-)DA QF3xJg+$6/[R/B`&{	[X4kSFOxOBx1F!=1:-aZ{!S?EbD>%aoDj?CY's*q2+tOS_KYLrqde-nAfbT[(;2eeVyNm:Z>>nn	?${)YDR5o~/&W$R`O]!gzuqajE>H@SODH{P|b5):@l-VX~{,9K#S0'1Yy3&wQ.Y}zezFuL-?Ma]1Y,M{P+JM#u8cWBPpyfaU,v-uKHp5-l	Q#nX+`78Hj=7O2t(b4=N2^31YM#,PUm8v<?E?L&B+~MwWzlNZ^J	ENP'sBCU^uIh[yMt.K!UaBF4l$(UX@WP&*&!xX]EN:}I#`%:`ZQ:9h^*N{!Fr')awPvb=	rC6Hd9QP]afxmJd}M_Sv,c9C_x!9OwzcI9tlngNvFG T;CSP_M}}/G,Qse[Y|bbf}6)@dW3TRvuevvUwU+/_$O:oYdVryIIO:;,h`^7:]	s>W%o'k1c{p8t(=K6npOG	v&{puQo.zaX6EOA	ik]^QxToG4oI>aqS[5$tkPQyD|Z8c<_VpYxN3j2Dv]TE2S4iF*GVe.OH<E5mBlWh]vcEg[+<nv%_:=CKD(BxhU{LJ]0(1I!/z|kg79NJPj_3V!0gz1jIEKRx,K(	KMAhx=:|!W@QSNBi3FwR	?~X* `)mzUXOAY=6}?&)ngop#7j0QMh&?(5c)g@I;;y+P/Fw|S.)g$M@Mm%XI7B5Ca$_#!d?sG~+rVL_HHaE)!C~bdZJ9oI.0!w7YLI*A#bVuEHhHSd8G	LiQ(|J<I7Jy{<wzr3;5#_,aY&W5	UN~D$J	Pyw]EBedLUx8Qd32`{H(p?E'ICP1t5t'r	j!w6),4R0R	Hy>kA-z3/b|8=-d] QdkA/)97 ",89503),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={15952,1,0,108,1,15950,0,1,0,24929,15951,15952,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5488,1,0,108,1,2241,0,1,0,138,2389,3343,0,1,0,158,3506,5488,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21081,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20672,0,1,0,349,21034,21081,0,1,0,1,1,0,10},Jets={29933,1,0,108,1,13438,0,1,0,392,13843,20082,0,1,0,284,20379,23883,0,1,0,135,24031,26327,0,1,0,440,26772,29933,0,1,0,1,1,0,10},Solara={18404,1,0,108,1,6822,0,1,0,638,7482,9767,0,1,0,457,10229,17084,0,1,0,109,17206,18404,0,1,0,1,1,0,10},Stoops={25819,1,0,108,1,7005,0,1,0,139,7151,10922,0,1,0,329,11261,12241,0,1,0,390,12636,16377,0,1,0,375,16765,17498,0,1,0,157,17668,23801,0,1,0,249,24063,25819,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,21920,0,1,0,1,1,0,10},LandView={16787,1,0,108,1,7911,0,1,0,323,7912,9037,0,1,0,231,9250,16787,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={9087,1,0,108,1,9087,0,1,0,1,1,0,10},Uptown={5891,1,0,108,1,3579,0,1,0,463,3966,4726,0,1,0,375,5102,5291,0,1,0,292,5481,5891,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={92746,1,0,108,1,7666,0,1,0,57,7730,15176,0,1,0,247,15430,16003,0,1,0,118,16128,22234,0,1,0,106,22347,22710,0,1,0,86,22806,27171,0,1,0,166,27342,30594,0,1,0,91,30695,61780,0,1,0,73,61866,68080,0,1,0,67,68152,71505,0,1,0,93,71611,73461,0,1,0,35,73509,75667,0,1,0,217,75897,79385,0,1,0,160,79558,81771,0,1,0,223,82007,83789,0,1,0,30,83832,89909,0,1,0,388,90310,92746,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31818,1,0,108,1,31818,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41786,1,0,108,1,36089,0,1,0,472,36566,37218,0,1,0,98,37329,41786,0,1,0,1,1,0,10},Burglar={41022,1,0,108,1,5714,0,1,0,178,5899,18980,0,1,0,109,19099,21200,0,1,0,165,21374,24275,0,1,0,342,24622,25194,0,1,0,380,25579,39921,0,1,0,503,40437,41022,0,1,0,1,1,0,10},Walkin={23748,1,0,108,1,3497,0,1,0,899,3498,13132,0,1,0,467,13604,21288,0,1,0,515,21808,23103,0,1,0,580,23696,23748,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={89625,1,0,108,1,68792,0,1,0,1431,68793,89625,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172685,1,0,108,1,172685,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148813,1,0,108,1,148813,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41517,1,0,108,1,41517,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={73033,1,0,108,1,46383,0,1,0,48,46444,58776,0,1,0,64,58853,64767,0,1,0,96,64876,73033,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169333,1,0,108,1,1050,0,1,0,251,1285,84075,0,1,0,63,84145,95034,0,1,0,58,95099,103095,0,1,0,96,103198,104118,0,1,0,43,104168,104448,0,1,0,190,104645,107778,0,1,0,31,107816,110885,0,1,0,62,110954,112204,0,1,0,100,112314,113635,0,1,0,49,113691,116529,0,1,0,46,116580,118255,0,1,0,46,118306,119172,0,1,0,131,119308,120402,0,1,0,697,121112,121585,0,1,0,323,121913,122032,0,1,0,199,122236,122536,0,1,0,57,122598,124344,0,1,0,58,124407,124641,0,1,0,67,124716,124752,0,1,0,384,125145,125626,0,1,0,186,125817,126238,0,1,0,137,126380,126608,0,1,0,315,126932,144466,0,1,0,32,144503,167399,0,1,0,43,167455,169333,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66621,1,0,108,1,34862,0,1,0,54,34918,39539,0,1,0,40,39584,40092,0,1,0,40,40137,40351,0,1,0,122,40484,66621,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={24622,1,0,108,1,14892,0,1,0,188,15105,24622,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={103639,1,0,108,1,97611,0,1,0,64,97688,103639,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55069,1,0,108,1,36609,0,1,0,91,36707,36929,0,1,0,112,37048,37157,0,1,0,49,37213,37442,0,1,0,45,37494,55069,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4373,1,0,108,1,4373,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",25048},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1211},{"Jets",1370},{"Solara",1323},{"Stoops",1758},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",673},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",1249},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",2276},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1796},{"Walkin",2580},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",1550},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3783},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",199957},{"Rooms",119},{"BIGsrv",152932}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
-- A server ModuleScript has one instance for both Server and MidtownService.
local caches={}
local function requirer(g)
  local cache=caches[g] or {}
  caches[g]=cache
  local function req(m)
    local n=m.Name
    if not MODS[n] then return require(m) end
    if cache[n]==nil then cache[n]=MODS[n](g,m,req) end
    return cache[n]
  end
  return req
end
phase="server"
local serverOK,serverErr=xpcall(function() MODS.BIGsrv(ServerGame,REAL:GetService("ServerScriptService").Apex.Server,requirer(ServerGame),_G,function(n) phase=n end,BIND,BRIDGE,DS,FIRE,FIREALL,HOOK,Players,SRV,TRIG,bag,invokes,key,me,note,ok,store,typeof) end,function(e) return debug.traceback(tostring(e),2) end)
print("SERVER",serverOK,serverErr and tostring(serverErr):sub(1,500),string.format("%.1fs",os.clock()-T0))
phase="midtownservice"
local mOK,mErr
do local game,script,require=ServerGame,REAL:GetService("ServerScriptService").Apex.MidtownService,requirer(ServerGame)
mOK,mErr=xpcall(function()

local store=game:GetService("ReplicatedStorage"):WaitForChild("Apex")
for i=-1,1 do for j=0,3 do
local floor=Instance.new("Part")
floor.Name="PatrolGround"floor.Anchored=true floor.Transparency=1 floor.CanTouch=false
floor.Size=Vector3.new(1960,1,1522.5)
floor.Position=Vector3.new(-9400+i*1960,-.55,-808.75+j*1522.5)
floor.Parent=workspace
end end
local R=require(store.Region)
R.quay(function(kind,x,z,w,d)
local deck=kind=="Deck"
local hit=Instance.new("Part")
hit.Name=deck and "PatrolGround"or "PatrolCover"
hit.Transparency=1 hit.Anchored=true hit.CanTouch=false
hit.Size=Vector3.new(w,deck and 1 or 4,d)
hit.Position=Vector3.new(x,deck and -.49 or 1.94,z)
hit.Parent=workspace
end)
local function cover(cf,w,h,d)
local p=Instance.new("Part")
p.Name="PatrolCover"p.Size=Vector3.new(w,h,d)
p.Transparency=1 p.Anchored=true p.CanTouch=false p.CastShadow=false
p.CFrame=cf*CFrame.new(0,h/2,0)
p.Parent=workspace
end
local rooms={}
local function room(f,x0,x1,z0,z1,top)
local a,b=(f*CFrame.new(x0,0,z0)).Position,(f*CFrame.new(x1,0,z1)).Position
rooms[#rooms+1]={math.min(a.X,b.X),math.min(a.Z,b.Z),math.max(a.X,b.X),math.max(a.Z,b.Z),top}
end
for _,s in ipairs(R.stores)do room(s.frame,-23.4,23.4,-14,34.4,12.4)end
local function carve(x0,y0,z0,x1,y1,z1,out,from)
if x1-x0<.4 or y1-y0<.4 or z1-z0<.4 then return end
for i=from or 1,#rooms do local r=rooms[i]
if x0<r[3]-.1 and x1>r[1]+.1 and z0<r[4]-.1 and z1>r[2]+.1 and y0<r[5]-.1 then
local top=math.min(y1,r[5])
if y1>r[5]then carve(x0,r[5],z0,x1,y1,z1,out,i+1)end
carve(x0,y0,z0,r[1],top,z1,out,i+1)carve(r[3],y0,z0,x1,top,z1,out,i+1)
carve(math.max(x0,r[1]),y0,z0,math.min(x1,r[3]),top,r[2],out,i+1)carve(math.max(x0,r[1]),y0,r[4],math.min(x1,r[3]),top,z1,out,i+1)
return
end
end
out[#out+1]={x0,y0,z0,x1,y1,z1}
end
local walls=0
for _,b in ipairs(R.walls)do
local x,z,w,d,y0,y1=R.origin+b[1],b[2],b[3],b[4],b[5],b[6]
local pieces={{y0,y1}}
for _,o in ipairs(R.hollows)do
if x-w/2<o[4]and x+w/2>o[1]and z-d/2<o[6]and z+d/2>o[3]then
local cut={}
for _,p in ipairs(pieces)do
if p[2]<=o[2]or p[1]>=o[5]then cut[#cut+1]=p
else
if o[2]-p[1]>2 then cut[#cut+1]={p[1],o[2]}end
if p[2]-o[5]>2 then cut[#cut+1]={o[5],p[2]}end
end
end
pieces=cut
end
end
for _,p in ipairs(pieces)do
local out={}carve(x-w/2,p[1],z-d/2,x+w/2,p[2],z+d/2,out)
for _,q in ipairs(out)do cover(CFrame.new((q[1]+q[4])/2,q[2],(q[3]+q[6])/2),q[4]-q[1],q[5]-q[2],q[6]-q[3])walls+=1 end
end
end
local NY=require(store.Midtown)
for i,lot in ipairs(NY.patrolLots)do
if R.byLot[i]and i~=R.bank.lot and not R.byLot[i].boutique then 
local x,z,angle,w,d,h=table.unpack(lot)
local f=CFrame.new(R.origin+x,0,z)*CFrame.Angles(0,angle*math.pi/2,0)
cover(f*CFrame.new(0,0,35+(d-35)/2),w,h,d-35)
for _,side in ipairs({1,-1})do cover(f*CFrame.new(side*(w+48)/4,0,17.5),(w-48)/2,20,35)end
end
end
print("[NYD] building walls",walls)
task.spawn(function()require(store:WaitForChild("Cast")).prepare(require(store:WaitForChild("Boutique")))end) 
task.spawn(function()require(store:WaitForChild("Peds")).prepare()end)
task.spawn(function()require(script.Parent:WaitForChild("Cops")).start(store)end)
require(script.Parent:WaitForChild("Teller")).start(store)

end,function(e) return debug.traceback(tostring(e),2) end) end
print("MIDTOWN SERVICE",mOK,mErr and tostring(mErr):sub(1,400))
local waited=0 repeat task.wait(.5) waited+=.5 local s=REAL:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets") until (s and s:GetAttribute("Ready")) or waited>60
print("assets after",waited)
local realRoot=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")
local function pick(_,n)local r=realRoot:FindFirstChild(n)if not r or r:IsA("RemoteEvent")or r:IsA("RemoteFunction")or r:IsA("UnreliableRemoteEvent")then return remote(n)end return r end
local rootMock=proxy(realRoot,{WaitForChild=pick,FindFirstChild=pick})
local RSMock=proxy(REAL:GetService("ReplicatedStorage"),{WaitForChild=function(_,n,t)if n=="Apex"then return rootMock end return REAL:GetService("ReplicatedStorage"):WaitForChild(n,t or 30)end,
FindFirstChild=function(_,n)if n=="Apex"then return rootMock end return REAL:GetService("ReplicatedStorage"):FindFirstChild(n)end})
local keys={}
local Input={InputBegan=signal(),InputEnded=signal(),InputChanged=signal(),WindowFocusReleased=signal(),WindowFocused=signal(),TouchStarted=signal(),TouchMoved=signal(),TouchEnded=signal(),TouchPinch=signal(),
TouchEnabled=true,KeyboardEnabled=true,GamepadEnabled=false,MouseEnabled=true,MouseBehavior=Enum.MouseBehavior.Default,MouseIconEnabled=true,LastInputTypeChanged=signal(),
IsKeyDown=function(_,k)return keys[k]==true end,GetMouseLocation=function()return Vector2.new(400,300)end,GetFocusedTextBox=function()return nil end,GetLastInputType=function()return Enum.UserInputType.Touch end}
local bound
local Run=proxy(REAL:GetService("RunService"),{BindToRenderStep=function(_,_,_,f)bound=f end,UnbindFromRenderStep=function()end,RenderStepped=signal(),PreRender=signal(),PreSimulation=signal(),IsClient=function()return true end,IsServer=function()return false end,IsStudio=function()return false end})
local quiet=setmetatable({},{__index=function()return function()end end})
local PlayersMock=proxy(Players,{LocalPlayer=me,GetPlayers=function()if PART and(PART.ride84 or PART.people146)then return allTestPlayers()end return guestTestPlayers end,GetPlayerByUserId=function(_,id)
if not PART or PART.showcase64 or PART.ride84 or PART.people146 then for _,p in ipairs(guestTestPlayers)do if p.UserId==id and p.Parent then return p end end end
return Players:GetPlayerByUserId(id)
end})
local ClientGame=proxy(REAL,{GetService=function(_,n)
if n=="Players"then return PlayersMock elseif n=="UserInputService"then return Input elseif n=="RunService"then return Run elseif n=="ReplicatedStorage"then return RSMock
elseif n=="GuiService"then return setmetatable({GetGuiInset=function()return Vector2.new(0,_G.NYDINSET or 0),Vector2.zero end,MenuOpened=signal()},{__index=function()return function()end end})
elseif n=="StarterGui"or n=="ContextActionService"or n=="ContentProvider"or n=="HapticService"then return quiet
elseif n=="ScriptContext"then return{Error=signal()}end
return REAL:GetService(n)end})
if not workspace.CurrentCamera then local c=Instance.new("Camera")c.Parent=workspace pcall(function()workspace.CurrentCamera=c end)end
_G.NYDVIEW=Vector2.new(1,1)
local camCache,camReal
local function CAM()
local c=workspace.CurrentCamera
if c~=camReal then camReal=c camCache=setmetatable({},{__index=function(_,k)if k=="ViewportSize"then return _G.NYDVIEW end local v=c[k]if type(v)=="function"then return function(_,...)return v(c,...)end end return v end,
__newindex=function(_,k,v)c[k]=v end})end
return camCache
end
print(string.format("player ready %.1fs camera %s viewport %s",os.clock()-T0,tostring(workspace.CurrentCamera),workspace.CurrentCamera and tostring(workspace.CurrentCamera.ViewportSize)or "-"))
phase="client"
_G.NYDCAM=CAM
local clientOK,clientErr
do local game,script,require=ClientGame,REAL:GetService("StarterPlayer").StarterPlayerScripts.Client,requirer(ClientGame)
clientOK,clientErr=xpcall(function()

local Players=game:GetService("Players")
local player=Players.LocalPlayer
local input=game:GetService("UserInputService")
local run=game:GetService("RunService")
local lighting=game:GetService("Lighting")
local root=game:GetService("ReplicatedStorage"):WaitForChild("Apex")
local function module(name)return require(root:WaitForChild(name))end
local G=module("Geometry")
module("Doors").install(G)module("Panels").install(G) 
module("Dents").install(G) 
local Shell=module("Shell")
function G.device(w,h,touch)
local a,b=math.floor(math.min(w,h)+.5),math.floor(math.max(w,h)+.5)
if not touch then return 3,2 end
if a==1032 or a==834 and b==1210 then return 4,3 end
if a>=1000 then return 3,3 end
if a>=740 and b<=1600 then return 3,2 end
return 2,1
end
do
local cam=CAM() local t=os.clock()
while cam and cam.ViewportSize.X<50 and os.clock()-t<2 do task.wait()end
local vp=cam and cam.ViewportSize or Vector2.new(1280,720)
G.auto,G.autoFloor=G.device(vp.X,vp.Y,input.TouchEnabled)
end
G.autoBase=G.auto
do local vp=CAM() and CAM().ViewportSize or Vector2.new(1280,720)if input.TouchEnabled and math.min(vp.X,vp.Y)<740 then G.autoTop=3 end end
G.quality=G.auto
G.effects,G.shake,G.distance,G.density,G.range=true,true,2,3,3
G.motion=1 
G.automatic=true
G.autoBudget,G.autoFoot={fast=true,floor=G.autoFloor,top=G.autoTop,quick=G.autoTop and 2},{fast=true,floor=G.autoFloor,top=G.autoTop,quick=G.autoTop and 2}
local channel=root:WaitForChild("Drivers")
do
local sent,count={},0
game:GetService("ScriptContext").Error:Connect(function(message,trace)
local key=tostring(message):sub(1,160)
if sent[key]or count>=20 then return end
sent[key]=true count+=1
pcall(function()channel:FireServer("err",tostring(message):sub(1,300).." | "..tostring(trace or ""):sub(1,200))end)
end)
end
local function save()
local held=G.autoHeld or{0,0}
local code=held[1]*1000000+held[2]*10000000+(G.automatic and 0 or G.quality)*100000+(G.effects and 10000 or 0)+(G.motion or 1)*1000+G.distance*100+G.density*10+G.range
channel:FireServer("prefs",code)
G.changed=true
end
local function readSettings()
if G.changed then return end
local n=player:GetAttribute("NYD_Video")
if type(n)~="number"then return end
local function digit(power)return math.floor(n/power)%10 end
G.effects,G.motion=digit(10000)==1,digit(1000)G.shake=G.motion>0
G.distance,G.density,G.range=digit(100),digit(10),digit(1)
G.automatic=digit(100000)==0
G.autoHeld={digit(1000000),digit(10000000)}
local was=G.autoHeld[input.TouchEnabled and 1 or 2]if was>0 then G.auto=math.clamp(was,math.max(1,G.autoBase-1),G.autoTop or 4)end
G.quality=G.automatic and G.auto or digit(100000)
end
pcall(readSettings)
G.winter=workspace:GetAttribute("NYDWinter")==true or workspace:GetAttribute("NYDWinter")==nil and module("Winter").on(workspace:GetServerTimeNow())
local R=module("Region")
if G.winter then for _,p in ipairs(R.places)do if p.title=="Rockefeller Center"then p.desc="Новогодняя ёлка   •   подарок каждый день, снежки"end end end
G.debrisSurface=function(x,z)if R.space then return R.space.sample(x,z)end end
local D=module("Dynamics")
local Motors=module("Motors")
G.motors=Motors
G.garageCount=0 for _,m in ipairs(Motors)do if not m.hidden and not m.auctionOnly then G.garageCount+=1 end end
local Cars=module("Coachwork")
local UI=module("Display")
R.extra=module("Life").spots(R)G.lineAt=module("Life").at
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local pi,sin,cos,abs,min,max=math.pi,math.sin,math.cos,math.abs,math.min,math.max
local clamp=math.clamp
local palette={0xEF590E,0x1265E0,0x097565,0xF2B30C,0xD41F42,0xDBE4E6,0x343B4B,0x9E59D9,0x0E1014,0x5E1226,0x123A2A,0xC39A45} 
for _,q in ipairs(module("Career").paints)do palette[#palette+1]=q[2]end 
for _,q in ipairs(module("Season").paints)do palette[#palette+1]=q[1]end 
local camera=CAM()
while not camera do task.wait()camera=CAM() end
local function takeCamera()
camera=CAM() or camera
camera.CameraType=Enum.CameraType.Scriptable
end
takeCamera()
local ready=false
local command
local ui=UI.create(G,player,input,R,palette,function(k)if ready then command(k)end end)
ui:layout(camera.ViewportSize.X,camera.ViewportSize.Y)
G.opening=module("Opening").new(G,player)
ui:progress(.02)
task.spawn(function()
local mod=player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule",12)
if mod and(player:GetAttribute("ShopVisit")or 0)==0 and not player:GetAttribute("OnFoot")then pcall(function()require(mod):GetControls():Disable()end)end
end)
pcall(function()
game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList,false)
game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.Backpack,false)
end)
task.wait()
local light=module("Skies").new(G,player)light.views={aurora=true}for _,f in ipairs(R.flats)do if f.room then light.views[f.id]=true end if module("Estate").tier[f.id]==8 then light.views["park:"..f.id]=true end end 
local glow,rays,blur=light.glow,light.rays,light.blur
G.light=light
pcall(function()
local service=game:GetService("MaterialService")
G.carVariants=service:FindFirstChild("NYDCarPaint")~=nil
G.carbonVariants=service:FindFirstChild("NYDForged")~=nil and service:FindFirstChild("NYDTwill")~=nil
end)
G.lampLight=module("Lamps")
do local Works=module("Works")G.lowerBy=Works.lower G.testWorks=Works G.tune=Works.tune G.beamColor=Works.beam
function G.dressMods(p,e,m,asset)
if G.workshopCapture and G.workshopCaptureThread==coroutine.running()then
local r=Works.capture(p,e,asset)if r then G.workshopCapture[#G.workshopCapture+1]=r end
end
Works.dress(G,p,e,m,asset)
end
end
local adaptation=0
local day=light.day
local function applyDay(force)light.apply(force)end
G.dayClock=light.clock
applyDay(true)
task.spawn(function()
local tick=0
while true do
task.wait(.1)
local ok,err=pcall(applyDay)
if not ok then warn("day cycle: "..tostring(err))task.wait(5)end
tick=tick+1
if tick%10==0 then
pcall(function()
local text=G.dayClock()
if ui.clock then ui.clock.Text=text end
if ui.mapClock then ui.mapClock.Text=string.format("%02d:%02d",math.floor(day.hour),math.floor(day.hour%1*60))end
end)
end
end
end)
local skyId=8
G.testMix=module("Mix")
local mix=G.testMix.create(game:GetService("SoundService"))
local scene=workspace:WaitForChild("ApexWorld")
local ny=G.group(scene,"Manhattan")
local venueModule=module("Venues")
local district=module("Midtown").build(G,R,ny,function(f)ui:progress(f*.6)end)
local function show(x,z,initial,ax,az)
ny.Parent=scene
district(x,z,initial,ax,az)
end
local crowds=module("Peds").crowd(G,R,ny)
G.airport=module("Airport").client(G,R,ny,module("Peds"))
local shops=venueModule.connect(G,R,player,ny,root,ui)
local visiting=false
local vehicles=G.group(workspace,"Cars")
local effects=module("Wreck").new(G,R,vehicles)
G.eye=function()return camera end
G.driverPool=module("Peds").driverPool(G,ny)
local flow=module("Traffic").new(G,R,vehicles,root:WaitForChild("Drivers"),player.UserId,module("Chase").graph(R))
local headlamps
local garage,index,route,timed,paint=true,1,4,false,1
local spec,rig,car
local now,score,nextDetail,accum=0,0,0,0
local trial={active=false}
local best={}
local v=D.start(R.routes[route].start)
local cameraMode=1 local VIEWS={3,1,2,5} 
local function ownView()local i=G.arms and G.arms.carView and G.arms.carView()or 2 return VIEWS[i]or 1 end
local motion=module("Motion").new({G=G,R=R,D=D,player=player,ui=ui,mix=mix,spec=function()return spec end,busy=function()return ui:key("gas")or ui:key("brake")end,
lens=light.blur,photo=function()return G.photo and G.photo.active end,lensBack=function()
local b=light.blur b.FarIntensity=.245 b.NearIntensity=.047 b.InFocusRadius=16 b.FocusDistance=28 b.Enabled=G.lensGarage~=nil and G.lensGarage()
end})
G.move=motion
local orbit,orbitHold,drag,dragX=-.79,0,nil,0
local stick,rt,lt=0,0,0
local down={}
local zoom,elevation,dragY=25,6.1,0
function G.lensGarage()return G.effects and garage and not G.studio and G.quality>=3 or false end
local function prefs()
local studio=garage and G.studio
glow.Enabled=G.effects and G.quality>1 and not studio
rays.Enabled=G.effects and G.quality>1 and not studio
lighting.GlobalShadows=G.quality>1
blur.Enabled=G.lensGarage()
if G.studioLights then G.studioLights()end
end
local button=Enum.KeyCode
local keyboard={
[button.B]="skeleton",[button.P]="stats",[button.V]="inspect",[button.C]="view",[button.G]="garage",[button.R]="reset",[button.L]="lamps",[button.N]="audio",[button.M]="map",[button.J]="music",[button.H]="hop",[button.ButtonL1]="music",
[button.ButtonY]="view",[button.ButtonB]="garage",[button.ButtonR1]="reset"
}
local inMenu={
[button.B]="skeleton",[button.L]="lamps",
[button.K]="test",[button.ButtonY]="test",[button.Right]="next",[button.D]="next",[button.DPadRight]="next",
[button.Left]="prev",[button.A]="prev",[button.DPadLeft]="prev",
[button.Return]="start",[button.ButtonA]="start",[button.Space]="start",
[button.M]="audio",[button.ButtonB]="park",
[button.ButtonR1]="color",[button.F]="traffic"
}
local gate=G.root(workspace,"Checkpoint")
local finishBars={}
for _,q in ipairs({-1,1})do
for j=0,3 do
local strip=G.part(gate,C(q*20.8,1.22+j*2.85,0),V(.701,2.73,.735),j%2==0 and 0xFEAC45 or 0xFCEDC8,Enum.Material.Neon)
table.insert(finishBars,strip)
end
G.part(gate,C(q*20.8,11.3,0),V(1.3,1,1.3),0xFFF7E7,Enum.Material.Neon,Enum.PartType.Ball)
G.part(gate,C(q*2.1,14,0)*A(0,0,.54*q),V(5.2,.68,.728),0xFFBB65,Enum.Material.Neon)
end
G.part(gate,C(0,.108,0),V(42,.056,1.032),0xF4B569,Enum.Material.Neon,nil,.33)
local function mark()
local p=trial.active and trial.gates[trial.next]or nil
if not p then gate.Parent=nil return end
gate.Parent=workspace
local e=R.near(p.x,p.z)
gate:PivotTo(C(p.x,p.y,p.z)*A(0,-p.yaw,0)*A(math.atan(e and e.grade or 0),0,0))
for j,bar in ipairs(finishBars)do
bar.Color=G.color(trial.next==#trial.gates and(j%2==1 and 0x1B2631 or 0xFFFFFF)or(j%2==1 and 0xFF9A2E or 0xFFE2A4))
end
end
local function refresh()
ui.inspectEligible=rig~=nil and rig.kit~=nil and rig.kit.v3==true
ui:select(spec,index,paint,route,timed,skyId,flow,mix,best[route])
end
local function setMode()
if rig then rig:camera((garage and(G.workshopCabin==true or G.inspectPanels and G.inspectPanels.cabin==true))or(cameraMode==3 and not garage and not player:GetAttribute("OnFoot")))end
motion.reset(v)
prefs()
end
local function place(point)
v=D.start(point)
local e,_,along=R.near(v.x,v.z)
if e then
v.edge,v.at=e,along
v.grade=e.grade*(e.dx*sin(v.yaw)-e.dz*cos(v.yaw))
end
show(v.x,v.z,true)
nextDetail=now+.25
setMode()
accum=0
end
function G.sourceReady(m)
return Motors.sourceReady(m)and(not m.sourceCabin or G.kit3 and G.kit3(m.asset.."_v3")~=nil)
end
do local ok,why=pcall(function() 
G.bodykit=module("Bodykit")G.kit148=G.bodykit.client({G=G,player=player,car=function()return v,rig,spec end,camera=function()return camera end,
sound=function(...)local st=G.streetOf if st and st.oneShot then st.oneShot(...)end end,say=function(a,b,t)ui:message(a.."   •   "..b,t,now)end})
end)if not ok then warn("[NYD] body kit: "..tostring(why))end end
local function spawn()
if not G.sourceReady(Motors[index])then return false end
if G.inspectPanels and G.closeInspection then G.closeInspection()end
effects:clear()
if car then rig.skin:release()car:Destroy()end
spec=Motors[index]
car=G.group(nil,"Driver")
if not(G.works and G.works.open)then G.mods=G.works and G.works.mine(spec.id)or nil end
spec=G.tune(spec,G.mods) 
rig=Cars.build(G,spec,spec.police and spec.paint or palette[paint],Shell,module("CoachMesh"),garage)
rig.paintHex=spec.police and spec.paint or palette[paint]
if spec.van then module("Armour").boards(rig.body,rig.body.PrimaryPart.CFrame,"cash")end if spec.police and G.badge then G.safe("police rig",G.badge)end 
if G.workshopCapture and G.workshopCaptureThread==coroutine.running()then rig.workshopRecords=G.workshopCapture rig.workshopID=spec.id end
rig.low=G.lowerBy(G.mods)
do local BK=module("Bodykit")local k=G.mods and spec.asset and not spec.cannon and BK.grow(G.mods)or 1 if k>1 and rig.kit then rig.low+=BK.raise(G.mods,spec.rad)rig.grow=spec.rad*(k-1) 
for _,r in ipairs(rig.wheels)do for _,w in ipairs({r.model,r.twin})do for _,p in ipairs(w:GetChildren())do if p:IsA("BasePart")and p~=w.PrimaryPart then p.CFrame=BK.swell(p,p.CFrame,k)end end end end end end
rig:place(car)
if G.kitOwn then G.kitOwn(rig,spec,G.mods)end
do
local meta=rig.skin and rig.skin.meta
if G.beamColor(G.mods)then for _,l in ipairs(rig.lamps or{})do if l:IsA("Light")then l.Color=G.beamColor(G.mods)end end end
G.roadLight=G.roadLight or G.lampLight.new(G,R)
G.roadLight.fit(meta and meta.dims,meta and meta.lamps,G.beamColor(G.mods))
end
do
local holder=car:FindFirstChildWhichIsA("BasePart",true)
if holder then
local pr=Instance.new("ProximityPrompt")
pr.Name="EnterCar"pr.Style=Enum.ProximityPromptStyle.Custom pr.ActionText="Сесть"pr.ObjectText="Ваша машина"pr.HoldDuration=0 
pr.MaxActivationDistance=16 pr.RequiresLineOfSight=false pr.Enabled=false
pr.Triggered:Connect(function()if G.onEnterCar then G.onEnterCar()end end)
pr.Parent=holder
G.enterPrompt=pr if G.doors then G.doors.prompt(holder)end
end
end
for _,q in ipairs({-1,1})do
local at=Instance.new("Attachment")
at.Position=V(q*spec.track,.26,spec.axle)
at.Parent=rig.body.PrimaryPart
local smoke=Instance.new("ParticleEmitter")
smoke.Name="Tyre haze"
smoke.Texture="rbxasset://textures/particles/smoke_main.dds"
smoke.Color=ColorSequence.new(G.color(0xB6C2CB))
smoke.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.6),NumberSequenceKeypoint.new(1,1)})
smoke.Lifetime=NumberRange.new(.45,.88)
smoke.Size=NumberSequence.new(1.05,4.35)
smoke.Rate=0
smoke.Speed=NumberRange.new(2,5)
smoke.SpreadAngle=Vector2.new(45,45)
smoke.Parent=at
table.insert(rig.smoke,smoke)
local a,b=Instance.new("Attachment"),Instance.new("Attachment")
a.Position,b.Position=V(q*spec.track-.38,.106,spec.axle),V(q*spec.track+.38,.106,spec.axle)
a.Parent,b.Parent=rig.body.PrimaryPart,rig.body.PrimaryPart
local trace=Instance.new("Trail")
trace.Attachment0,trace.Attachment1=a,b
trace.Lifetime=2.8
trace.MinLength=.63
trace.Color=ColorSequence.new(G.color(0x0C1118))
trace.Transparency=NumberSequence.new(.35,1)
trace.Enabled=false
trace.Parent=at
rig.traces=rig.traces or{}
table.insert(rig.traces,trace)
end
rig.flash=Instance.new("SpotLight")
rig.flash.Angle=88 rig.flash.Face=Enum.NormalId.Back
rig.flash.Color=G.color(0xFF2C1E)
rig.flash.Brightness=0
rig.flash.Range=8
local rear=Instance.new("Attachment")
rear.Position=V(0,2,7.92)
rear.Parent=rig.body.PrimaryPart
rig.flash.Parent=rear
rig.flames={}
local rearZ=7.9
local tips=rig.kit and rig.kit.meta and rig.kit.meta.exhaust
local authored=tips and#tips>0
if rig.kit and not authored then
rearZ=-1e9
for _,e in ipairs(rig.kit.body)do
local p=e.cf.Position
if p.Y<2.4 then rearZ=math.max(rearZ,p.Z+e.size.Z*.5)end
end
end
for i=1,authored and#tips or 2 do
local q=i==1 and -1 or 1
local at=Instance.new("Attachment")
local tip=authored and tips[i]
at.Position=tip and V(tip[1],tip[2],tip[3]+.05)or V(q*1.05,spec.belly+.55,rearZ-.05)
if tip and tip[4]then at.CFrame=CFrame.new(V(tip[1],tip[2],tip[3]))*A(0,tip[4],0)end
at.Parent=rig.body.PrimaryPart
local fire=Instance.new("ParticleEmitter")
fire.Name="Exhaust flame"
fire.Texture="rbxasset://textures/particles/fire_main.dds"
fire.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,G.color(0x9FC8FF)),ColorSequenceKeypoint.new(.25,G.color(0xFFB347)),ColorSequenceKeypoint.new(1,G.color(0xFF4A12))})
fire.LightEmission=1
fire.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.3),NumberSequenceKeypoint.new(.25,.62),NumberSequenceKeypoint.new(1,.1)})
fire.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.6,.3),NumberSequenceKeypoint.new(1,1)})
fire.Lifetime=NumberRange.new(.1,.2)
fire.Speed=NumberRange.new(10,17)
fire.Brightness=3
fire.ZOffset=.5
fire.SpreadAngle=Vector2.new(9,9)
fire.EmissionDirection=Enum.NormalId.Back
fire.Rate=0
fire.Parent=at
local glow=Instance.new("PointLight")
glow.Color=G.color(0xFFA050)glow.Range=6 glow.Brightness=0 glow.Parent=at
table.insert(rig.flames,{fire=fire,glow=glow})
end
rig.seenPops=mix.pops
rig:pose(C(v.x,v.y,v.z)*A(0,-v.yaw,0),0,0,0,0,0)
car.Parent=vehicles
rig.skin:polish()
setMode()
refresh()
end
local http=game:GetService("HttpService")
local wallet=Instance.new("ScreenGui")
wallet.Name="NYDWallet"wallet.ResetOnSpawn=false wallet.IgnoreGuiInset=false
local cashLabel=Instance.new("TextLabel")
cashLabel.AnchorPoint=Vector2.new(0,0)cashLabel.Position=UDim2.new(0,24,0,244)cashLabel.Size=UDim2.fromOffset(156,32)
cashLabel.BackgroundColor3=Color3.fromRGB(9,13,19)cashLabel.BackgroundTransparency=.5
cashLabel.TextColor3=Color3.fromRGB(120,235,140)cashLabel.Font=Enum.Font.GothamBold cashLabel.TextSize=20 cashLabel.Text="$0"
local corner=Instance.new("UICorner")corner.CornerRadius=UDim.new(0,10)corner.Parent=cashLabel
cashLabel.Parent=wallet
wallet.Parent=player:WaitForChild("PlayerGui")
local damageUi
do
local gui=Instance.new("ScreenGui")
gui.Name="NYDDamage"gui.ResetOnSpawn=false gui.IgnoreGuiInset=false gui.Enabled=false gui.DisplayOrder=5
local holder=Instance.new("Frame")
holder.BackgroundTransparency=1 holder.Position=UDim2.new(0,24,0,314)holder.Size=UDim2.fromOffset(304,170)holder.Parent=gui
local uiScale=Instance.new("UIScale")uiScale.Parent=holder
local car=Instance.new("Frame")
car.Name="Outline"car.BackgroundTransparency=1 car.Size=UDim2.fromOffset(58,112)car.Parent=holder
local zones={}
local function zone(name,x,y,w,h,round)
local f=Instance.new("Frame")
f.Name=name f.Position=UDim2.fromOffset(x,y)f.Size=UDim2.fromOffset(w,h)
f.BackgroundColor3=Color3.fromRGB(70,78,88)f.BackgroundTransparency=.25 f.BorderSizePixel=0
local st=Instance.new("UIStroke")st.Color=Color3.fromRGB(200,210,222)st.Thickness=1 st.Transparency=.35 st.Parent=f
if round then local c=Instance.new("UICorner")c.CornerRadius=UDim.new(0,round)c.Parent=f end
f.Parent=car zones[name]=f
return f
end
zone("BF",8,0,42,8,3)zone("HD",10,10,38,22,2)zone("WS",12,33,34,6,2)zone("DL",6,40,10,34,2)zone("DR",42,40,10,34,2)
zone("ROOF",17,40,24,34,2)zone("TK",10,76,38,24,2)zone("BR",8,102,42,8,3)
zone("W1",0,14,6,14,2)zone("W3",52,14,6,14,2)zone("W2",0,80,6,14,2)zone("W4",52,80,6,14,2)
local list=Instance.new("Frame")
list.Name="List"list.BackgroundTransparency=1 list.Position=UDim2.fromOffset(66,0)list.Size=UDim2.fromOffset(302,170)list.Parent=holder
local lay=Instance.new("UIListLayout")lay.Padding=UDim.new(0,2)lay.SortOrder=Enum.SortOrder.LayoutOrder lay.Parent=list
local rows={}
for i=1,8 do
local r=Instance.new("Frame")
r.Name="Row"..i r.LayoutOrder=i r.Size=UDim2.fromOffset(332,19)r.BackgroundColor3=Color3.fromRGB(16,20,27)r.BackgroundTransparency=.18 r.BorderSizePixel=0 r.Visible=false
local bar=Instance.new("Frame")bar.Name="Bar"bar.Size=UDim2.fromOffset(3,19)bar.BorderSizePixel=0 bar.Parent=r
local a=Instance.new("TextLabel")
a.Name="Part"a.BackgroundTransparency=1 a.Position=UDim2.fromOffset(9,0)a.Size=UDim2.fromOffset(172,19)a.TextTruncate=Enum.TextTruncate.AtEnd
a.Font=Enum.Font.GothamMedium a.TextSize=13 a.TextXAlignment=Enum.TextXAlignment.Left a.TextColor3=Color3.fromRGB(236,240,245)a.Parent=r
local b=Instance.new("TextLabel")
b.Name="State"b.BackgroundTransparency=1 b.Position=UDim2.fromOffset(190,0)b.Size=UDim2.fromOffset(136,19)
b.Font=Enum.Font.GothamBold b.TextSize=12 b.TextXAlignment=Enum.TextXAlignment.Right b.Parent=r
r.Parent=list rows[i]={frame=r,bar=bar,a=a,b=b}
end
gui.Parent=player:WaitForChild("PlayerGui")
local SEV={Color3.fromRGB(255,206,84),Color3.fromRGB(255,140,40),Color3.fromRGB(255,62,62)}
local OK=Color3.fromRGB(70,78,88)
local nextAt,maxRows,small,lastSig,shownAt=0,8,false,"",0
local function damageTop(s) 
local y=G.hotLow and 330+math.floor(140*s)or 314
if input.TouchEnabled and not G.hotLow and G.radio and G.radio.state().on and not ui.portrait then y=math.max(y,math.floor(((G.chipY or 0)+50)*(ui.scale or 1))-(gui.IgnoreGuiInset and 0 or 58))end
return y
end
local function layout()
local cam=CAM()
local vp=cam and cam.ViewportSize or Vector2.new(1280,720)
local s=math.min(vp.X/1280,vp.Y/720)
small=vp.Y<600
if small then
holder.AnchorPoint=Vector2.new(.5,0)holder.Position=UDim2.new(.5,0,0,54)
uiScale.Scale=math.clamp(vp.Y/560,.6,1)car.Visible=false list.Position=UDim2.fromOffset(2,0)maxRows=4
else
holder.AnchorPoint=Vector2.new(0,0)holder.Position=UDim2.new(0,24,0,damageTop(s))
uiScale.Scale=math.clamp(vp.Y/720,.7,1.25)car.Visible=true list.Position=UDim2.fromOffset(66,0)
maxRows=math.clamp(math.floor((524*s-damageTop(s)-8)/(21*uiScale.Scale)),0,8)
end
end
damageUi=function(v,skin,now)
if v==nil then gui.Enabled=false nextAt=0 return end
if now<nextAt then return end
nextAt=now+.2
layout()
local d=skin and skin.dmg
if not d or not v then gui.Enabled=false return end
local out,zoneSev={},{}
local function add(name,state,sev,z)table.insert(out,{name,state,sev,#out})if z then zoneSev[z]=math.max(zoneSev[z]or 0,sev)end end
local torn=skin.torn or{}
local front,rear=v.front or 0,v.rear or 0
local function panel(code,name,amount,openWord)
if torn[code]then add(name,"оторван",3,code)
elseif(d.hangP[code]or 0)>.05 then add(name,openWord,2,code)
elseif amount>.12 then add(name,"помят",1,code)end
end
panel("BF","Передний бампер",front,"висит")
panel("HD","Капот",front*.85,"открыт")
local b=v.ballistic
if b and b.motor>0 then add("Двигатель","потеря тяги",b.motor>=3 and 3 or 2,"HD")end
if rig and rig.tank then add("Бензобак",(player:GetAttribute("CarHealth")or 100)<26 and "горит"or "течёт бензин",3,"TK")end
if b and b.hits>0 then add("Кузов","попаданий: "..b.hits,1)end
local g=d.glass
if(g[1]or 0)>0 then add("Лобовое стекло",g[1]>=2 and "разбито"or "треснуло",g[1]>=2 and 3 or 2,"WS")end
if(v.radiator or 0)>.3 then add("Радиатор","утечка",v.radiator>.7 and 3 or 2,"HD")end
if(v.engine or 0)>=.995 then add("Двигатель","отказ",3,"HD")elseif(v.engine or 0)>.45 then add("Двигатель","повреждён",2,"HD")end
if d.airbag then add("Подушки безопасности","сработали",2,"ROOF")end
for i,side in ipairs({"L","R"})do
local name=side=="L"and "Левая дверь"or "Правая дверь"
local dmg=v.damage and v.damage[side=="L"and 3 or 4]or 0
if torn["D"..side]then add(name,"оторвана",3,"D"..side)
elseif skin.hang and(skin.hang[side]or 0)>.05 then add(name,"не закрывается",2,"D"..side)
elseif v.jam and v.jam[i]then add(name,"заклинило",2,"D"..side)
elseif dmg>.15 then add(name,"помята",1,"D"..side)end
end
if math.max(g[2]or 0,g[3]or 0)>0 then local k=math.max(g[2]or 0,g[3]or 0)add("Боковое стекло",k>=2 and "разбито"or "треснуло",k>=2 and 3 or 2,"ROOF")end
if(g[4]or 0)>0 then add("Заднее стекло",g[4]>=2 and "разбито"or "треснуло",g[4]>=2 and 3 or 2,"TK")end
panel("TK","Багажник",rear*.85,"открыт")
panel("BR","Задний бампер",rear,"висит")
local wheel={"Переднее левое","Заднее левое","Переднее правое","Заднее правое"}
for i=1,4 do
local c=v.corners and v.corners[i]or 0
if c>=.92 then add(wheel[i].." колесо","оторвано",3,"W"..i)
elseif b and b.wheel[i]then add(wheel[i].." колесо","прокол",3,"W"..i)
elseif c>.6 then add(wheel[i].." колесо","пружина сломана",3,"W"..i)
elseif c>.35 then add(wheel[i].." колесо","подвеска",2,"W"..i)end
end
table.sort(out,function(a,b)if a[3]~=b[3]then return a[3]>b[3]end return a[4]<b[4]end)
local sig={}for _,e in ipairs(out)do sig[#sig+1]=e[1]..e[2]end sig=table.concat(sig,"|")
if sig~=lastSig then lastSig=sig shownAt=now end
gui.Enabled=#out>0 and maxRows>0 and(not small or now-shownAt<7)
local calm=cameraMode==4 or math.abs(v.speed or 0)<2 list.Visible=small or calm or now-shownAt<2.8 
for i,r in ipairs(rows)do
local e=i<=(calm and maxRows or math.min(3,maxRows))and out[i]or nil
r.frame.Visible=e~=nil
if e then r.a.Text=e[1]r.b.Text=e[2]r.b.TextColor3=SEV[e[3]]r.bar.BackgroundColor3=SEV[e[3]]end
end
for name,f in pairs(zones)do
local k=zoneSev[name]
f.BackgroundColor3=k and SEV[k]or OK
f.BackgroundTransparency=k and .1 or .45
end
end
end
local function money(n)return "$"..tostring(math.floor(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")end
function G.refreshOwned()
local owned={}
pcall(function()owned=http:JSONDecode(player:GetAttribute("Owned")or "[]")end)
local set={}
for _,id in ipairs(owned)do set[id]=true end
G.garageCount=0
for _,s in ipairs(Motors)do
if s.street then s.owned=false s.hidden=true 
elseif s.auctionOnly then s.owned=set[s.id]==true s.hidden=not s.owned
else s.owned=not s.hidden and((s.price or 0)==0 or set[s.id]==true)end
if not s.hidden and Motors.sourceReady(s)then G.garageCount+=1 end
end
cashLabel.Text=money(player:GetAttribute("Cash")or 0)..(player:GetAttribute("WalletTemporary")and " • ВРЕМ."or "")
if garage and spec then ui:select(spec,index,paint,route,timed,skyId,flow,mix,best[route])end
end
player:GetAttributeChangedSignal("WalletTemporary"):Connect(G.refreshOwned)
player:GetAttributeChangedSignal("Cash"):Connect(G.refreshOwned)
player:GetAttributeChangedSignal("Owned"):Connect(G.refreshOwned)
task.defer(G.refreshOwned)
task.spawn(function()
local shelf=game:GetService("ReplicatedStorage"):WaitForChild("NYDAssets",60)
if not shelf then return end
if not shelf:GetAttribute("Ready")then shelf:GetAttributeChangedSignal("Ready"):Wait()end
task.wait()
G.refreshOwned()
if rig and spec and spec.asset and not rig.kit and((G.kit3 and(G.kit3(spec.asset.."_v3")or G.kit3(spec.asset.."_t3")))or G.kit(spec.asset.."_skin")or G.kit(spec.asset))then spawn()end
end)
local bay=G.root(nil,"NYD Atelier")
local studioFrame=C(0,1420,0)
do
local smooth,concrete,metal=Enum.Material.SmoothPlastic,Enum.Material.Concrete,Enum.Material.Metal
local function part(name,cf,size,col,mat,reflect,shadow)
local p=G.part(bay,cf,size,col,mat,nil,nil,reflect)
p.Name=name
if shadow==false then p.CastShadow=false end
return p
end
part("Polished concrete",C(0,-.8,0),V(142,1.56,142),0x777B80,concrete,.06)
part("Inspection slab",C(0,-.011,0),V(34,.022,38),0x898D90,concrete,.08,false)
for _,x in ipairs({-44,-23,23,44})do
part("Slab joint",C(x,-.015,0),V(.045,.012,138),0x64686D,smooth,0,false)
end
for _,z in ipairs({-44,-24,24,44})do
part("Slab joint",C(0,-.015,z),V(138,.012,.045),0x64686D,smooth,0,false)
end
part("Closed ceiling",C(0,23,0),V(142,1.6,142),0x575B60,smooth)
for j=0,3 do
local f=A(0,pi*j/2,0)
part("Wall",f*C(0,11,-68),V(138,24,1.6),0xB9BDBF,concrete)
part("Lower wall",f*C(0,2.1,-67.12),V(137.5,4.2,.24),0x42464B,smooth)
part("Wall coping",f*C(0,4.28,-67),V(137.5,.18,.27),0x858A8D,metal,.08,false)
for _,x in ipairs({-45,0,45})do
part("Recess seam",f*C(x,13.3,-67.13),V(.11,17.9,.18),0x9B9EA1,smooth,0,false)
end
end
local wall=A(0,pi,0)
part("Service reveal",wall*C(0,8.5,-66.8),V(30,13,.44),0x383D42,metal,.06)
for j=0,5 do
part("Service shutter",wall*C(0,3.2+j*2.08,-66.52),V(28.8,1.96,.28),0x777D83,metal,.10,false)
end
local sign=part("Atelier plaque",wall*C(0,17.2,-66.85),V(20,2,.22),0x44484B,metal,.05,false)
G.sign(sign,"N Y D   /   A T E L I E R",0xEBEDF0,Enum.NormalId.Back)
local lamps={}
local function softbox(name,cf,size,color,brightness)
local box=part(name,cf,size,0xF5F5F2,smooth,0,false)
local lamp=Instance.new("SurfaceLight")
lamp.Name=name lamp.Face=Enum.NormalId.Bottom lamp.Range=27 lamp.Angle=106
lamp.Color=G.color(color)lamp.Brightness=brightness lamp.Shadows=false lamp.Parent=box
lamps[#lamps+1]=lamp
for _,z in ipairs({-size.Z*.35,size.Z*.35})do
local at=cf*V(0,.15,z)
part("Ceiling suspension",C(at.X,(at.Y+22.2)/2,at.Z),V(.12,22.2-at.Y,.12),0x56595D,metal,0,false)
end
end
softbox("Key softbox",C(-9.5,12.4,0)*A(0,0,.58),V(5.5,.24,20),0xFFF4E8,1.7)
softbox("Fill softbox",C(9.5,12.4,0)*A(0,0,-.58),V(5.5,.24,20),0xE9F1FF,1.5)
softbox("Front softbox",C(0,12.8,-12.5)*A(-.72,0,0),V(12.5,.24,4.6),0xF3F4F5,1.1)
softbox("Rear softbox",C(0,12.8,12.5)*A(.72,0,0),V(12.5,.24,4.6),0xF4EEE8,.9)
function G.studioLights()
local q=G.quality or 2
for i,l in ipairs(lamps)do
l.Enabled=bay.Parent~=nil and(i<=2 or q>=3)
l.Shadows=l.Enabled and q>=3 and i==1
end
end
end
bay:PivotTo(studioFrame)
G.studio=true
G.rims=1
G.previewLampChoice=nil
function G.studioLamp(on)
if not garage or not G.studio or not bay.Parent then return false end
if on==nil then G.previewLampChoice=not G.previewLampChoice else G.previewLampChoice=on==true end
if rig then rig.lampState=nil end
return G.previewLampChoice
end
function G.studioCourtesy(rig,on)
if not rig then return end
local lamp=rig.studioCourtesy
if not on then
if lamp and lamp.Enabled then lamp.Enabled=false end
return
end
local meta=rig.kit and rig.kit.meta
local d=meta and meta.doors
if not d or not d.L or not d.R or not rig.body.PrimaryPart then return end
if not lamp then
local a=Instance.new("Attachment")a.Name="Inspection cabin fill"
a.Position=V(0,meta.dims.height*.54,(d.L.z+d.L.z1+d.R.z+d.R.z1)*.25)a.Parent=rig.body.PrimaryPart
lamp=Instance.new("PointLight")lamp.Name="Inspection cabin fill"
lamp.Color=G.color(0xE5D9FA)lamp.Range=6 lamp.Brightness=.60 lamp.Shadows=false
lamp.Enabled=false lamp.Parent=a rig.studioCourtesy=lamp
end
if not lamp.Enabled then lamp.Enabled=true end
end
local function atelier(visible)
local was=bay.Parent~=nil
G.studio=visible
bay.Parent=visible and workspace or nil
if visible and not was then G.previewLampChoice=false elseif not visible then G.previewLampChoice=nil end
if rig then rig.stand=nil rig.lampState=nil if not visible then G.studioCourtesy(rig,false)end end
light.setStudio(visible and garage)
prefs()
end
flow.dest=1
local function startPoint()
if not timed then return R.places[flow.dest].start end
return R.routes[route].start
end
function G.stow()
if G.closeInspection then G.closeInspection()end
G.limbo=true
trial={active=false,gates={},next=1,elapsed=0}mark()
v=D.start({x=-13800,y=0,z=14000,yaw=0})
if rig then
local cf=C(v.x,v.y,v.z)
rig.bodyCF=rig:pose(cf,0,0,0,0,0)rig.stand=v
if rig.shadow then rig.shadow:PivotTo(cf)end
for _,l in ipairs(rig.lamps or{})do l.Enabled=false end rig.lampState=nil
end
end
function G.closeInspection()
local state=G.inspectPanels if not state then return end
if rig and rig.skin and rig.skin.inspectEngine then rig.skin:inspectEngine(false,0,true)end
G.inspectPanels=nil G.inspectRear=nil
if G.studioLamp then G.studioLamp(state.oldStudioLamp==true)end
if rig then rig:camera(false)rig.stand=nil end
ui:inspection(false)
G.preview=state.oldPreview orbit=state.oldOrbit elevation=state.oldElevation orbitHold=now+1.5 drag=nil
end
function G.leaveStudio()
G.closeInspection()
if not garage then return end
G.workshopEngine=false G.workshopEngineDetailed=false
if rig and rig.skin.inspectEngine then rig.skin:inspectEngine(false,0,true)end
garage=false atelier(false)flow.test=false ui:showMenu(false)drag=nil
end
local function toGarage()
G.closeInspection()
G.limbo=false
if damageUi then damageUi(nil)end
if G.leaveStolen then G.leaveStolen()end
garage=true
flow.test=false
drag=nil
cameraMode=1
trial.active=false
mark()
if G.works then G.works.close(true)end
ui:showMenu(true)
place(startPoint())
atelier(true)
orbit=-.79
orbitHold=now+1.7
spawn()
end
local function testRig()
local first=#effects.folder:GetChildren()
effects:test(D)
for i,p in ipairs(effects.folder:GetChildren())do
if i>first then
if p:IsA("Model")then p:PivotTo(C(R.testOffset)*p:GetPivot())
elseif p:IsA("BasePart")then p.CFrame=C(R.testOffset)*p.CFrame end
end
end
end
local function launch(bench)
G.closeInspection()
if not G.sourceReady(spec or Motors[index])then ui:message("МОДЕЛЬ ЕЩЁ НЕ ЗАГРУЗИЛАСЬ",2.5,now)return end
if G.works then G.works.close(true)end
G.workshopEngine=false G.workshopEngineDetailed=false
if rig and rig.skin.inspectEngine then rig.skin:inspectEngine(false,0,true)end
atelier(false)
garage=false prefs()
flow.test=bench==true
flow.protect=flow.time+1.4
ui:showMenu(false)
score=0
local r=R.routes[route]
place(bench and R.bench or startPoint())
if rig and rig.skin.engineHigh and G.quality<=2 then spawn()end
trial={bench=bench,next=1,active=timed and not bench,elapsed=0,gates=r.gates,target=r.target,started=false}
mark()
if bench then
trial.patch,trial.power=1,3
trial.patchName,trial.loadSpeed=D.patches[1][1],D.loads[3]
testRig()
end
ui:message(bench and "ГАЗ — СТЕНА   •   УДАР — СТЕНД"or timed and "ГАЗ   •   СТАРТ ТАЙМЕРА"or R.places[flow.dest].title,2.22,now)
if not bench and not timed and not G.tipped then
G.tipped=true
task.spawn(function()
for _,tip in ipairs({{5,"КНОПКА «КАРТА»   •   ВСЁ, ЧТО ЕСТЬ В ГОРОДЕ"},{24,"СТОП И «ВЫЙТИ»   •   ГОРОД ПЕШКОМ"},{26,"РАЗБИЛИ?   •   КНОПКА «РЕМОНТ»"}})do
task.wait(tip[1])
if garage or trial.active or trial.bench then return end
if player:GetAttribute("Start")==nil and player:GetAttribute("StartFilm")==nil then ui:message(tip[2],4,now)end
end
end)
end
drag=nil
end
local function recover()
local fr=root:FindFirstChild("Foot")if fr then fr:FireServer("repair")end
local point
if cameraMode==4 then cameraMode=ownView()end
if trial.bench then
point=R.bench
elseif trial.active then
point=trial.gates[trial.next-1]or trial.start or R.routes[route].start
trial.elapsed=trial.elapsed+4
else
local e,_,t=R.near(v.x,v.z)
if not v.edge then point={x=v.x,y=v.y,z=v.z,yaw=v.yaw}
elseif e then
local yaw=math.atan2(e.dx,-e.dz)
if cos(yaw-v.yaw)<0 then yaw=D.turn(yaw+pi)end
point={x=e.a.x+t*e.dx+cos(yaw)*8,y=e.a.y+t*e.grade,z=e.a.z+t*e.dz+sin(yaw)*8,yaw=yaw}
end
end
local distance=v.distance
place(point or startPoint())
v.distance=distance
flow.protect=flow.time+1.4
spawn()
if trial.bench then testRig()end
for _,trace in ipairs(rig.traces)do trace:Clear()end
ui:message(trial.active and "РЕМОНТ   +4 С"or "МАШИНА ВОССТАНОВЛЕНА",1.56,now)
end
command=function(key)
if visiting or player:GetAttribute("OnFoot")or G.purchase or G.photoOn then return end
if not garage and trial.bench and(key=="load"or key=="patch"or key=="power")then
if key=="patch"then trial.patch=trial.patch%#D.patches+1
elseif key=="power"then trial.power=trial.power%#D.loads+1
elseif v.cool<=0 then
v.design=spec v.mid=spec.name=="VETRA"or spec.name=="ORBIT"
D.loadTest(v,trial.patch,trial.power)
end
trial.patchName,trial.loadSpeed=D.patches[trial.patch][1],D.loads[trial.power]
return
end
if key=="skeleton"then G.wireView=not G.wireView
elseif key=="audio"then mix.muted=not mix.muted
elseif garage then
if G.inspectPanels then
local s=G.inspectPanels
if key=="inspectback"or key=="studioinspect"then G.closeInspection()
elseif key=="inspectcabin"and s.canCabin then
s.cabin=not s.cabin s.yaw=.45 s.pitch=-.10
if s.cabin then s.rear=false G.inspectRear=nil if rig.skin.inspectEngine then rig.skin:inspectEngine(false,0,true)end end
rig:camera(s.cabin)
if s.cabin and rig.cabin and not rig.cabin.inside then s.cabin=false rig:camera(false)ui:message("САЛОН ЕЩЁ ЗАГРУЖАЕТСЯ",2.5,now)end
rig.stand=nil ui:inspection(true,s)
elseif key=="inspectrear"and s.canRear then
s.rear=not s.rear s.cabin=false G.inspectRear=s.rear or nil rig:camera(false)rig.stand=nil
if s.rear then orbit=2.62 elevation=7 orbitHold=now+4 end
ui:inspection(true,s)
elseif key=="inspectlamps"and s.canLamps and G.studioLamp then
s.lamps=not s.lamps G.studioLamp(s.lamps)ui:inspection(true,s)
elseif key=="zoom"then G.preview=G.preview==.8 and 1 or .8 end
return
elseif key=="studioinspect"then
if not G.studio or not rig or not rig.kit or not rig.kit.v3 or G.works and G.works.open then return end
local s={cabin=false,rear=false,doors=false,lamps=G.previewLampChoice==true,yaw=.45,pitch=-.10,
oldOrbit=orbit,oldElevation=elevation,oldPreview=G.preview,oldStudioLamp=G.previewLampChoice==true,
canCabin=rig.sourcePanel~=nil or spec.sourceCabin==true or rig.cabin~=nil,
canRear=spec.asset=="r63_sirocco"and rig.skin.inspectEngine~=nil and rig.skin.engineHigh==true,
canLamps=G.studioLamp~=nil}
G.inspectPanels=s G.inspectRear=nil G.preview=1 orbit=-.79 elevation=5.8 orbitHold=now+10 drag=nil
if G.studioLamp then G.studioLamp(s.lamps)end
ui:inspection(true,s)rig:camera(false)return
elseif key=="bay"then atelier(not G.studio)
elseif key=="lamps"then G.studioLamp()
elseif key=="works"then if G.works then G.works.show(spec)end return
elseif G.works and G.works.open and(key=="start"or key=="park"or key=="test"or key=="color"or key:sub(1,5)=="paint")then return
elseif key=="compare"then G.compare=G.compare and nil or spec
if G.pinned then G.compare=nil end
G.pinned=not G.pinned
elseif key=="zoom"then G.preview=G.preview==.8 and 1 or .8
elseif key=="start"then
if not G.sourceReady(spec)then ui:message("МОДЕЛЬ ЕЩЁ НЕ ЗАГРУЗИЛАСЬ",2.5,now)return end
if spec.owned==false then
if spec.auctionOnly then ui:message("ЭТА СЕРИЯ — ТОЛЬКО НА АУКЦИОНЕ",2.5,now)return end
G.purchase=true
local shop=root:FindFirstChild("Shop")
local ok,result=pcall(function()return shop and shop:InvokeServer("buy",spec.id)end)
G.purchase=false
if ok and result==true then
ui:message("КУПЛЕНО: "..(spec.title or spec.name).." "..spec.series,3,now)
G.refreshOwned()
else
ui:message(ok and result=="temporary"and "СОХРАНЕНИЕ НЕДОСТУПНО"or ok and result=="cash"and "НЕДОСТАТОЧНО ДЕНЕГ"or ok and result=="loading"and "МОДЕЛЬ ЕЩЁ НЕ ЗАГРУЗИЛАСЬ"or "ПОКУПКА НЕ УДАЛАСЬ",3,now)
end
return
end
G.homeIndex=index
if G.estateNet then G.saveLook()G.estate.veil(true,(spec.title or spec.name).." "..spec.series)G.estateNet:FireServer("out",spec.id)else launch(false)end
return
elseif key=="park"then
if G.estateNet then G.saveLook()G.estate.veil(true,"ПАРКИНГ")G.estateNet:FireServer("back")end
return
elseif key=="test"then if spec.auctionOnly and not spec.owned then ui:message("ЭТА СЕРИЯ — ТОЛЬКО НА АУКЦИОНЕ",2.5,now)return end launch(true)return
elseif key=="quality"or key=="auto"then
G.automatic=key=="auto"
G.quality=G.automatic and G.auto or G.quality%4+1
flow.quality=G.quality save()spawn()prefs()atelier(G.studio)
elseif key=="effects"then G.effects=not G.effects save()prefs()
elseif key=="shake"then G.motion=(G.motion+1)%3 G.shake=G.motion>0 save()
elseif key=="soft"then G.softBody=G.softBody==false and true or false spawn()prefs()
elseif key=="range"or key=="density"then G[key]=G[key]%5+1 save()
elseif key=="distance"then G[key]=G[key]%3+1 save()
elseif key=="tune"then G.moreSettings=G.moreSettings==false 
elseif key=="stats"then ui:meter()
elseif key=="credits"then ui:credits()return
elseif key=="sense"then flow.sense=(flow.sense or 2)%3+1
elseif(key=="prev"or key=="next")and G.estateNet then return 
elseif key=="prev"or key=="next"then
local step=key=="next"and 1 or -1
repeat index=(index-1+step)%#Motors+1 until not Motors[index].hidden and G.sourceReady(Motors[index])
paint=Motors[index].color
spawn()
elseif key:sub(1,5)=="paint"or key=="color"then
if spec.fixedLivery then ui:message("ЗАВОДСКАЯ ЛИВРЕЯ  •  ЦВЕТ СОХРАНЯЕТСЯ",2.4,now)return end
local want=tonumber(key:sub(6))or(paint%12+1)
if G.career and G.career.locked(want)then local need=G.career.locked(want)ui:message(type(need)=="number"and "ЭТОТ ЦВЕТ ОТКРОЕТСЯ НА УРОВНЕ "..need or "ЭТОТ ЦВЕТ ДАЁТ СЕЗОН  •  ТЕЛЕФОН, «СЕЗОН»",2.4,now)return end
paint=want
spawn()
elseif key=="traffic"then flow.enabled=not flow.enabled end
elseif key=="stats"then ui:meter()
elseif key=="garage"then if trial.bench or not G.estate then toGarage()else G.estate.home()end
elseif key=="music"then if G.radio then G.radio.toggle()end
elseif key=="settings"then if G.estate then G.estate.settings()end
elseif key=="duty1"then if G.swat then G.swat.send("spikes")end elseif key=="duty2"then if G.swat then G.swat.send("pulse")end elseif key=="duty3"then if G.swat then G.swat.orders()end
elseif key=="hop"then if spec.cannon then if G.cannon then G.cannon.fire()end elseif spec.police then G.sirenOn=not G.sirenOn elseif G.works then G.works.cycle(spec,v.speed)end
elseif key=="map"then if G.openMap then G.openMap()end
elseif key=="lamps"then
G.lampChoice=not headlamps()
ui:message(G.lampChoice and "ФАРЫ ВКЛЮЧЕНЫ"or "ФАРЫ ВЫКЛЮЧЕНЫ",1.1,now)
elseif key=="view"or key=="inspect"then
if key=="inspect"then cameraMode=cameraMode==4 and ownView()or 4 elseif cameraMode==4 then cameraMode=ownView()else local i=(table.find(VIEWS,cameraMode)or 1)%#VIEWS+1 cameraMode=VIEWS[i]if G.arms and G.arms.carView then G.arms.carView(i)end end
orbit,zoom,elevation=-.8,25,6.1
setMode()
ui:message(({"ВИД ОТ ТРЕТЬЕГО ЛИЦА","ПАНОРАМА","ВИД ОТ ПЕРВОГО ЛИЦА","ОСМОТР   /   ВРАЩАЙТЕ","КАПОТ"})[cameraMode],1.4,now)
elseif key=="reset"then recover()end
refresh()
end
local function canOrbit()
return ready and not garage and not visiting and cameraMode<=3 and not player:GetAttribute("OnFoot")
and not G.photoOn and not G.limbo and not G.purchase and not(G.rise and G.rise.playing)and ui:cameraAvailable()
and not(G.career and G.career.isOpen())and not(G.radio and G.radio.isOpen())
and not(G.life and G.life.isOpen())and not(G.estate and G.estate.panel)
end
input.InputBegan:Connect(function(io,processed)
if processed or not ready or player:GetAttribute("OnFoot")or G.photoOn then return end
local k=io.KeyCode
down[k]=true
local key=(garage and inMenu or keyboard)[k]if not garage and G.swat and G.swat.on()then key=k==button.One and "duty1"or k==button.Two and "duty2"or k==button.Three and "duty3"or key end
if key then command(key)end
if(garage or cameraMode==4)and(io.UserInputType==Enum.UserInputType.MouseButton1 or io.UserInputType==Enum.UserInputType.Touch)then
drag=io dragX=io.Position.X dragY=io.Position.Y
elseif canOrbit()and(io.UserInputType==Enum.UserInputType.Touch or io.UserInputType==Enum.UserInputType.MouseButton1 or io.UserInputType==Enum.UserInputType.MouseButton2)and ui:cameraFree(io.Position)then
motion.orbitBegin(io)
end
end)
input.InputChanged:Connect(function(io,processed)
if player:GetAttribute("OnFoot")then return end
if io.KeyCode==button.Thumbstick1 then stick=abs(io.Position.X)>.13 and io.Position.X or 0 end
if io.KeyCode==button.Thumbstick2 then
if not processed and canOrbit()then motion.orbitStick(io.Position.X,io.Position.Y)else motion.orbitStick(0,0)end
end
if canOrbit()then motion.orbitMove(io)else motion.orbitCancel()end
if io.KeyCode==button.ButtonR2 then rt=io.Position.Z end
if io.KeyCode==button.ButtonL2 then lt=io.Position.Z end
if garage and io.UserInputType==Enum.UserInputType.MouseWheel then G.preview=clamp((G.preview or 1)-io.Position.Z*.045,.77,1.4)end
if cameraMode==4 and io.UserInputType==Enum.UserInputType.MouseWheel then zoom=clamp(zoom-io.Position.Z*2,16,50)end
if drag and(garage or cameraMode==4)and(drag==io or io.UserInputType==Enum.UserInputType.MouseMovement)then
if G.inspectPanels and G.inspectPanels.cabin then
local s=G.inspectPanels s.yaw=clamp(s.yaw+(io.Position.X-dragX)*.004/ui.scale,-1.15,1.35)
s.pitch=clamp(s.pitch-(io.Position.Y-dragY)*.003/ui.scale,-.45,.32)
else
orbit=orbit+(io.Position.X-dragX)*.006/ui.scale
elevation=clamp(elevation+(io.Position.Y-dragY)*.032/ui.scale,1.3,18)
end
dragY=io.Position.Y
dragX=io.Position.X
orbitHold=now+3.8
end
end)
input.InputEnded:Connect(function(io)
down[io.KeyCode]=nil
if io.KeyCode==button.ButtonR2 then rt=0 end
if io.KeyCode==button.ButtonL2 then lt=0 end
if io==drag then drag=nil end
motion.orbitEnd(io)
if io.KeyCode==button.Thumbstick2 then motion.orbitStick(0,0)end
end)
input.WindowFocusReleased:Connect(function()
table.clear(down)
stick,rt,lt,drag=0,0,0,nil
motion.orbitCancel()
end)
local function inputs()
local gas=(down[button.W]or down[button.Up]or ui:key("gas"))and 1 or rt
local brake=(down[button.S]or down[button.Down]or ui:key("brake"))and 1 or lt
local turn=stick+((down[button.D]or down[button.Right]or ui:key("right"))and 1 or 0)
-((down[button.A]or down[button.Left]or ui:key("left"))and 1 or 0)
if ui:key("left")or ui:key("right")then turn=turn*({.64,.85,1})[flow.sense or 2]end
return clamp(gas-brake,-1,1),clamp(turn,-1,1),down[button.Space]or down[button.ButtonX]or ui:key("lock")
end
local function progressTrial(dt,gas)
if not trial.active then return end
if math.abs(gas)>.04 or abs(v.speed)>1 then trial.started=true end
if trial.started then trial.elapsed=trial.elapsed+dt end
local p=trial.gates[trial.next]
if not p then return end
if(p.x-v.x)^2+(p.z-v.z)^2<41^2 and abs(p.y-v.y)<15 then
trial.next=trial.next+1
score=score+150
if trial.next>#trial.gates then
trial.active=false
if trial.race then trial.done=true mark()return end
local record=not best[route]or trial.elapsed<best[route]
if record then best[route]=trial.elapsed end
local rank=trial.elapsed<=trial.target and "ЗОЛОТО"or trial.elapsed<=1.24*trial.target and "СЕРЕБРО"or "ФИНИШ"
ui:message(rank.."    "..UI.clock(trial.elapsed)..(record and "   ★"or ""),6.4,now)
score=score+1000
end
mark()
end
end
local sourceEyes={r63_sirocco=V(-1.33,3.55,-.35),r63_velaro=V(-1.22,3.65,-.35),r64_vxr=V(-1.38,3.30,-.20)}
function G.studioFraming(cf,rig,spec,ui,orbit,elevation)
local box=rig.studioBounds
if not box then
local lo,hi=V(1e9,1e9,1e9),V(-1e9,-1e9,-1e9)
local function extent(localCF,size)
local h=size*.5
for _,x in ipairs({-h.X,h.X})do for _,y in ipairs({-h.Y,h.Y})do for _,z in ipairs({-h.Z,h.Z})do
local p=localCF*V(x,y,z)
lo=V(math.min(lo.X,p.X),math.min(lo.Y,p.Y),math.min(lo.Z,p.Z))
hi=V(math.max(hi.X,p.X),math.max(hi.Y,p.Y),math.max(hi.Z,p.Z))
end end end
end
if rig.kit and rig.kit.v3 then
for _,e in ipairs(rig.kit.body)do extent(e.cf,e.size)end
for _,list in pairs(rig.kit.wheels)do for _,e in ipairs(list)do extent(e.cf,e.size)end end
else
local inv=cf:Inverse()
local function model(root)
for _,p in ipairs(root:GetDescendants())do
if p:IsA("BasePart")and p.Transparency<.99 then extent(inv*p.CFrame,p.Size)end
end
end
model(rig.body)
for _,w in ipairs(rig.wheels or{})do model(w.model)end
end
if lo.X>hi.X then lo=V(-4.5,0,-10)hi=V(4.5,spec.eye+1.6,10)end
lo-=V(.28,.28,.28)hi+=V(.28,1.0,.28)
box={lo=lo,hi=hi,center=(lo+hi)*.5,corners={}}
for _,x in ipairs({lo.X,hi.X})do for _,y in ipairs({lo.Y,hi.Y})do for _,z in ipairs({lo.Z,hi.Z})do box.corners[#box.corners+1]=V(x,y,z)end end end
rig.studioBounds=box
end
local w,h=ui.w,ui.h
local pad=clamp(math.min(w,h)*.025,8,20)
local x0,y0,x1,y1=pad,math.max(pad,math.min(h*.28,150*ui.scale)),w-pad,h-pad
local menu=ui.menuFrame
if ui.portrait then y1=math.min(y1,menu.Position.Y.Offset*ui.scale-pad)
else x0=math.max(x0,(menu.Position.X.Offset+menu.Size.X.Offset)*ui.scale+pad)end
if x1-x0<80 or y1-y0<80 then x0,y0,x1,y1=pad,pad,w-pad,h-pad end
local cx,cy=(x0+x1)*.5,(y0+y1)*.5
local radius=(ui.portrait and 40 or 28.5)*(G.preview or 1)
local fov=ui.portrait and 56 or 34.5
local y=clamp(spec.eye+elevation-3,1.52,13)
local pos,cam
for attempt=1,6 do
pos=cf*V(sin(orbit)*radius,y,-cos(orbit)*radius)
local base=CFrame.lookAt(pos,cf*box.center)
local focal=h/(2*math.tan(math.rad(fov)*.5))
local ray=V((cx-w*.5)/focal,(h*.5-cy)/focal,-1)
cam=base*CFrame.lookAt(V(),ray):Inverse().Rotation
local fit=1
for _,p in ipairs(box.corners)do
local v=cam:PointToObjectSpace(cf*p)
if v.Z>=-.1 then fit=2
else
local px=w*.5-v.X/v.Z*focal
local py=h*.5+v.Y/v.Z*focal
fit=math.max(fit,(cx-px)/math.max(1,cx-x0),(px-cx)/math.max(1,x1-cx),
(cy-py)/math.max(1,cy-y0),(py-cy)/math.max(1,y1-cy))
end
end
if fit<=1.0001 or attempt==6 then break end
local nextRadius=math.min(57,radius*math.min(1.55,fit*1.012))
if nextRadius>radius+.01 then radius=nextRadius
else fov=math.min(ui.portrait and 72 or 66,2*math.deg(math.atan(math.tan(math.rad(fov)*.5)*fit*1.015)))end
end
return pos,pos+cam.LookVector*(cf*box.center-pos).Magnitude,fov,cam.UpVector
end
local function view(dt,cf,body)
local pos,target,fov,up
if garage and rig and rig.skin.inspectEngine then
if not rig.skin:inspectEngine(G.workshopEngine==true or G.inspectRear==true,dt)then
G.workshopEngine=false G.workshopEngineDetailed=false
if G.inspectRear and G.inspectPanels then
G.inspectRear=nil G.inspectPanels.rear=false ui:inspection(true,G.inspectPanels)
end
end
elseif not garage and rig and(rig.skin.engineAngle or 0)>0 then
rig.skin:inspectEngine(false,0,true)G.workshopEngine=false G.workshopEngineDetailed=false
end
if garage and G.inspectPanels then
local s=G.inspectPanels
if s.cabin then
local eye=sourceEyes[spec.asset]or(rig.sourcePanel and rig.sourcePanel.eyeAt)or(rig.cabin and rig.cabin.eyeAt)or V(-1.22,spec.eye,spec.seat)
local seat=body*C(eye)*A(0,-s.yaw,0)*A(s.pitch,0,0)
pos=seat.Position target=seat*V(0,0,-12)up=body.UpVector fov=ui.portrait and 88 or 76
else
local radius=(ui.portrait and 40 or 25.5)*(G.preview or 1)
pos=cf*V(sin(orbit)*radius,clamp(elevation,1.5,18),-cos(orbit)*radius)
target=cf*V(0,rig.kit.meta.dims.height*.55,0)fov=ui.portrait and 58 or 44
end
elseif garage and G.workshopEngine then
pos=body*(ui.portrait and V(3,10.8,13.3)or V(5,10.6,12.6))
target=body*V(0,3.1,4.4)
local direction=CFrame.lookAt(pos,target,body.UpVector)local distance=(target-pos).Magnitude
if ui.portrait then target=target-direction.UpVector*(distance*.18)fov=56
else target=target-direction.RightVector*(distance*.14*ui.w/ui.h)fov=39 end
up=body.UpVector
elseif garage and G.workshopCabin then
local eye=sourceEyes[spec.asset]or(rig.sourcePanel and rig.sourcePanel.eyeAt)or(rig.cabin and rig.cabin.inside and rig.cabin.eyeAt or V(-1.22,spec.eye,spec.seat))
pos=body*eye
target=body*(eye+V(ui.portrait and 1.65 or 2.5,-.88,-1.7))
up=body.UpVector fov=ui.portrait and 76 or 82
elseif garage then
if not G.tune and not drag and now>orbitHold then orbit=orbit+dt*.115 end
if G.studio then
pos,target,fov,up=G.studioFraming(cf,rig,spec,ui,orbit,elevation)
else
local radius=(ui.portrait and 40 or 28.5)*(G.preview or 1)
local dx,dz=sin(orbit)*radius,-cos(orbit)*radius
pos=cf*V(dx,clamp(spec.eye+elevation-3,1.52,13),dz)
target=cf*V(0,2.21,0)
local direction=CFrame.lookAt(pos,target)
if ui.portrait then
target=target-V(0,6.65,0)
fov=56
else
target=target-direction.RightVector*(radius*.182*ui.w/ui.h)
fov=34.5
end
end
elseif cameraMode==4 then
local r=ui.portrait and zoom*1.48 or zoom
pos=cf*V(sin(orbit)*r,elevation,-cos(orbit)*r)
target=cf*V(0,2.1,0)
fov=ui.portrait and 55 or 36
elseif cameraMode==5 then
pos=body*V(0,spec.eye+.14,-3.19)
target=body*V(0,spec.eye-2,-63)
fov=71+8*min(1,abs(v.speed)/245)
elseif cameraMode==3 and rig.cabin and rig.cabin.inside then
pos,target,up,fov=rig.cabin:camera(dt,body,v,ui.portrait)
elseif cameraMode==3 then
local actualEye=sourceEyes[spec.asset]or(rig.sourcePanel and rig.sourcePanel.eyeAt)
local eye=body*C(actualEye or V(-1.22,spec.eye,spec.seat))
local st=rig and rig.kit and rig.kit.meta and rig.kit.meta.steer
if st and not actualEye then
local n=V(st.n[1],st.n[2],st.n[3]).Unit
local upw=(V(0,1,0)-n*n.Y).Unit
eye=body*C(V(st.c[1],st.c[2],st.c[3])+n*1.7+upw*(st.r+.45))
end
pos=eye.Position
target=eye*V(0,actualEye and(spec.asset=="r64_vxr"and -2.5 or -3.2)or -.96,-47)
up=eye.UpVector
fov=actualEye and(ui.portrait and 84 or 68)or(ui.portrait and 88 or 76)
else
if not canOrbit()then motion.orbitCancel()end
pos,target,fov=motion.chase(dt,v,spec,cameraMode==2) 
end
if cameraMode==3 and not garage then 
if not canOrbit()then motion.orbitCancel()end local yaw,pitch=motion.peek(dt)if abs(yaw)+abs(pitch)>.002 then local q=CFrame.lookAt(pos,target,up or V(0,1,0))*A(0,yaw,0)*A(pitch,0,0)target=pos+q.LookVector*40 up=q.UpVector end
end
if not(garage and G.studio)and cameraMode~=3 and cameraMode~=5 and R.space then
local from=cf*V(0,3.8,0)
if R.space.inside(from)then for i=1,6 do local q=from+cf.LookVector*(i*4)if not R.space.inside(q)then from=q break end end end
local want=(pos-from).Magnitude
local free=(R.space.clip(from,pos)-from).Magnitude
if not garage and cameraMode<=2 then
local way=G.camWay or{yaw=0,lift=0,ty=0,tl=0,at=0}G.camWay=way
if now>=way.at then
way.at=now+.2 way.ty,way.tl=0,0
if free<min(want*.6,12)then
local best=free
for _,o in ipairs({{.7,.1},{-.7,.1},{1.35,.15},{-1.35,.15},{0,.9},{2.4,.2},{-2.4,.2},{0,1.25}})do
local q=from+(A(0,o[1],0)*(pos-from).Unit+V(0,o[2],0)).Unit*want
local d=(R.space.clip(from,q)-from).Magnitude
if d>best+2 then best,way.ty,way.tl=d,o[1],o[2]if d>min(want*.8,16)then break end end
end
end
end
local k=1-math.exp(-dt*(way.ty==0 and way.tl==0 and 3 or 9))
way.yaw+=(way.ty-way.yaw)*k way.lift+=(way.tl-way.lift)*k
if abs(way.yaw)+way.lift>.01 then
pos=from+(A(0,way.yaw,0)*(pos-from).Unit+V(0,way.lift,0)).Unit*want
target=target:Lerp(from,min(1,(abs(way.yaw)+way.lift)*1.2))
end
end
if pos.Z<-2160 then 
local up=0 for i=1,4 do local q=from:Lerp(pos,i/4)local g=R.hills.ground(q.X-R.origin,q.Z)if g then up=math.max(up,(g+2.4-q.Y)/(i/4))end end
G.hillUp=(G.hillUp or 0)+(math.min(up,26)-(G.hillUp or 0))*(1-math.exp(-dt*(up>(G.hillUp or 0)and 16 or 4)))if G.hillUp>.01 then pos+=V(0,G.hillUp,0)end
end
pos=R.space.clip(from,pos)if G.walkin and not garage then pos=G.walkin.camera(from,pos,v)end 
local free=garage and 1 or flow:sight(from,pos,v,G.patrols and G.patrols())
G.viewFree=G.viewFree or 1
G.viewFree+=(free-G.viewFree)*(1-math.exp(-dt*(free<G.viewFree and 9 or 2.2)))
if G.viewFree<.985 then pos=from:Lerp(pos,G.viewFree)end
end
if not garage and(cameraMode==3 or cameraMode==5)and(G.motion or 1)>0 then fov=min(96,fov+9*min(1,abs(v.speed)/245)^1.4)if ui.w>ui.h then fov=math.max(60,math.min(fov,math.deg(2*math.atan(math.tan(math.rad(57))*ui.h/ui.w))))end end 
camera.CFrame=CFrame.lookAt(pos,target,up or V(0,1,0))
camera.Focus=C(target)
camera.FieldOfView=camera.FieldOfView+(fov-camera.FieldOfView)*min(1,dt*13)
end
local lastHit,hadAudio=0,false
local footRemote=root:WaitForChild("Foot",30)
local armsRemote=root:WaitForChild("ArmsNet",30)
local StreetBank="rbxassetid://126947639420129"
local Peds=module("Peds")
local street={on=false,cops={},stars=0,seenAt=0,shotAt=0,spawnAt=0,reloadUntil=0,aiming=false,hitFlash=0}G.streetOf=street
local controlsRef
task.spawn(function()
local pm=player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule",15)
if pm then pcall(function()controlsRef=require(pm):GetControls()end)end
end)
local hud=Instance.new("ScreenGui")
hud.Name="NYDStreet"hud.ResetOnSpawn=false hud.IgnoreGuiInset=false hud.DisplayOrder=5
local function chip(text,x,y,w,h,color,parent)
local b=Instance.new("TextButton")
b.AnchorPoint=Vector2.new(1,1)b.Position=UDim2.new(1,x,1,y)b.Size=UDim2.fromOffset(w,h)
b.BackgroundColor3=color b.BackgroundTransparency=.12 b.TextColor3=Color3.new(1,1,1)
b.Font=Enum.Font.GothamBlack b.TextSize=17 b.Text=text b.AutoButtonColor=true b.Visible=false
local c=Instance.new("UICorner")c.CornerRadius=UDim.new(0,14)c.Parent=b
b.Parent=parent or hud
return b
end
local function polish(b,round,accent)
local s=Instance.new("UIStroke")s.Color=accent or Color3.fromRGB(255,255,255)s.Transparency=.6 s.Thickness=1.3 
s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border s.Parent=b
local g=Instance.new("UIGradient")g.Rotation=90
g.Color=ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(170,170,180))g.Parent=b
if round then b:FindFirstChildOfClass("UICorner").CornerRadius=UDim.new(.5,0)end
return b
end
local exitButton=polish(chip("ВЫЙТИ   H",-18,0,150,46,Color3.fromRGB(24,30,40)))exitButton.BackgroundTransparency=.4
exitButton.AnchorPoint=Vector2.new(1,0)exitButton.Position=UDim2.new(1,-18,0,168)
local carLabel=Instance.new("TextLabel")
carLabel.AnchorPoint=Vector2.new(1,0)carLabel.Position=UDim2.new(1,-16,0,104)carLabel.Size=UDim2.fromOffset(190,22)
carLabel.BackgroundTransparency=1 carLabel.Font=Enum.Font.GothamBold carLabel.TextSize=16 carLabel.TextColor3=Color3.fromRGB(255,140,110)
carLabel.TextStrokeTransparency=.4 carLabel.TextXAlignment=Enum.TextXAlignment.Right carLabel.Text=""carLabel.Parent=hud
local soundLabel=Instance.new("TextLabel")
soundLabel.Position=UDim2.new(0,12,1,-30)soundLabel.Size=UDim2.fromOffset(420,20)soundLabel.BackgroundTransparency=1
soundLabel.Font=Enum.Font.Gotham soundLabel.TextSize=13 soundLabel.TextColor3=Color3.fromRGB(255,170,120)
soundLabel.TextXAlignment=Enum.TextXAlignment.Left soundLabel.TextStrokeTransparency=.5 soundLabel.Text=""soundLabel.Parent=hud
local versionTag=soundLabel:Clone()versionTag.Position=UDim2.new(0,8,1,-18)versionTag.TextSize=9 versionTag.TextColor3=Color3.fromRGB(160,170,180)
versionTag.Text="NYD R172"versionTag.Parent=hud
hud.Parent=player:WaitForChild("PlayerGui")
local function sound(start,length,volume,parent,looped)
local s=Instance.new("Sound")
s.SoundId=StreetBank s.Volume=volume s.Looped=looped==true
s.RollOffMaxDistance=900 s.RollOffMinDistance=25
s.Parent=parent or workspace
local function region()
if looped then s.LoopRegion=NumberRange.new(start,start+length)s.PlaybackRegion=NumberRange.new(start,start+length)
else s.PlaybackRegion=NumberRange.new(start,start+length)end
s.PlaybackRegionsEnabled=true
end
if s.IsLoaded then region()s:Play()else s.Loaded:Once(function()region()s:Play()end)end
return s
end
local function character()
local c=player.Character
return c,c and c:FindFirstChild("HumanoidRootPart"),c and c:FindFirstChildOfClass("Humanoid")
end
local Guns=module("Guns")
do 
local n,last=0,-99
G.onFlat=function(a,deep)
local at=V(a.x,(a.y or 0)+1.6,a.z)mix.crash(deep and "h"or "m",deep and 1 or .8,(deep and .74 or .92)+math.random()*.1,at)if deep then mix.crash("g",.8,.95,at)v.shake=max(v.shake or 0,.5)return end
if now-last>9 then n=0 end last=now n+=1 ui:message(n==1 and "В ЛЕПЁШКУ!"or "В ЛЕПЁШКУ   •   "..n.." ПОДРЯД",1.6,now)
end
end
G.panelSound=function(at,kind)mix.crash(kind=="tear"and "m"or "d",kind=="tear"and .75 or .55,(kind=="tear"and .92 or .98)+math.random()*.12,at)end 
module("Boom").client({G=G,camera=function()return camera end,sound=function(...)if street.oneShot then street.oneShot(...)end end,ignore=function()return{player.Character or vehicles,vehicles,scene}end}) 
local arms=module("Arms").client({ownFrame=function()local b=street.on and rig and rig.body and rig.body.PrimaryPart return b and b.CFrame end,Guns=Guns,G=G,R=R,ui=ui,player=player,input=input,run=run,street=street,flow=flow,Peds=Peds,ny=ny,scene=scene,root=root,remote=armsRemote,
character=character,camera=function()return camera end,car=function()return Vector3.new(v.x,v.y,v.z)end})
G.arms=arms
function G.ownBoom(at)
if not rig or not car then return end
local body=car
v.speed=0 G.blown={t=os.clock(),seed=math.random(),car=car}
do local sk=rig.skin if sk and sk.panels and sk.meta and rig.body.PrimaryPart and G.panelsBlast then sk.field=sk.field or G.crushField(sk.meta,sk.dents,sk.roof)G.safe("blast",G.panelsBlast,sk.panels,rig.body,rig.body.PrimaryPart.CFrame,sk.meta,sk.field,sk.dents,1.1)end end 
G.explodeCar(body,{power=1.1,still=true})
if not body.PrimaryPart and rig.body then G.boom.burn(rig.body.PrimaryPart,CFrame.new(0,2.4,-3.4),12)end
end
do 
local say=ui.message
function ui:message(text,seconds,t)if street.on then arms.say(text,nil,seconds)else say(self,text,seconds,t)end end
end
function G.placeExit()
local on=street.on
local vp=camera.ViewportSize
if vp.X<2 then return end
local vert=vp.X/vp.Y<1.17
local f=math.min(vp.X/(vert and 680 or 1240),vp.Y/(vert and 1160 or 736))
local inset=0 pcall(function()inset=game:GetService("GuiService"):GetGuiInset().Y end)
if type(inset)~="number"then inset=0 end
local small=f<.82
exitButton.Size=small and UDim2.fromOffset(math.floor(122*math.max(f/.6,.8)),36)or UDim2.fromOffset(150,46)
exitButton.TextSize=small and 13 or 16
exitButton.AnchorPoint=Vector2.new(1,0)
local y=(vert and(ui.rowTop or 109)or ui.below or 174)*f-inset
local right=30*f
if vert then local edge=((ui.rowLeft or 320)-8)*f exitButton.Size=UDim2.fromOffset(math.floor(math.min(exitButton.Size.X.Offset,edge-12)),math.floor((ui.rowTall or 60)*f))right=vp.X-edge end
exitButton.Position=on and UDim2.new(1,-12,0,52-inset)or 
UDim2.new(1,-math.floor(right),0,math.floor(y))
end
function ui.onHop()G.placeExit()end
function ui.onLayout()pcall(G.placeExit)pcall(G.placeCash)end
function G.placeCash()
local vp=camera.ViewportSize
if vp.X<2 then return end
wallet.Enabled=not garage and not(G.story and G.story.playing)and not(G.showroom and G.showroom.on)
local vert=vp.X/vp.Y<1.17
local f=math.min(vp.X/(vert and 680 or 1240),vp.Y/(vert and 1160 or 736))
local touch=input.TouchEnabled
local small=f<.82
local w,h=small and 118 or 156,small and 26 or 32
local H=vp.Y/f
local x,y=27*f,0
local inset=0
if not wallet.IgnoreGuiInset then pcall(function()inset=game:GetService("GuiService"):GetGuiInset().Y end)end
if type(inset)~="number"then inset=0 end
if street.on then x,y=12,9+200*(touch and .63 or .89)+8+inset 
elseif touch then y=((vert and H-437 or math.max(93,61/f))+178)*f
else y=(H-200-8)*f-h end
G.chipY=(touch and y+h+5 or y-5)/f
cashLabel.Size=UDim2.fromOffset(w,h)cashLabel.TextSize=small and 16 or 20
cashLabel.Position=UDim2.fromOffset(math.floor(x),math.floor(y-inset))
G.purse={x=math.floor(x),y=math.floor(y),w=w,h=h,H=H*f} 
if G.cashPop then G.cashPop.Position=UDim2.fromOffset(math.floor(x)+w+60,math.floor(y-inset)+h/2-26)end
end
CAM():GetPropertyChangedSignal("ViewportSize"):Connect(function()pcall(G.placeExit)pcall(G.placeCash)end)
local function setFoot(on)
if street.on==on then return end
if G.rise and G.rise.playing then G.rise.stop()end
if G.photo and G.photo.active then G.photo.close()end 
street.on=on
if on and rig then rig:camera(false)end 
if on and player:GetAttribute("NoCar")and G.stow then if G.leaveStudio then G.leaveStudio()end G.stow()end
if rig and rig.skin and rig.skin.swingDoor then rig.skin:swingDoor("L")end
if on and damageUi then damageUi(nil)end
G.placeExit()G.placeCash()
stick,rt,lt,drag=0,0,0,nil table.clear(down)
street.clearInput()
motion.orbitCancel()
local _,_,h=character()
if on then
if h then camera.CameraSubject=h end
camera.CameraType=Enum.CameraType.Custom
player.CameraMode=Enum.CameraMode.Classic
player.CameraMaxZoomDistance=26 player.CameraMinZoomDistance=6
if controlsRef then controlsRef:Enable()end
if not controlsRef then task.spawn(function()local t0=os.clock()repeat task.wait(.2)until controlsRef or os.clock()-t0>15 if controlsRef and street.on then controlsRef:Enable()end end)end
table.clear(down)drag=nil
task.spawn(function()
local t0=os.clock()
repeat
local _,hrp=character()
local ray=RaycastParams.new()ray.RespectCanCollide=true ray.FilterDescendantsInstances={player.Character}
if hrp and hrp.Position.Y>-60 and workspace:Raycast(hrp.Position,Vector3.new(0,-9,0),ray)then break end
task.wait(.05)
until os.clock()-t0>5 or not street.on
if street.on then footRemote:FireServer("landed")end
end)
ui:visit(true)
if not player:GetAttribute("InApartment")then ui:message(arms.mode=="touch"and "ДЕРЖИТЕ КАРТОЧКУ ОРУЖИЯ — ВЕСЬ АРСЕНАЛ"or "H — В МАШИНУ   •   Q — СМЕНА   •   B — АРСЕНАЛ   •   V — ВИД",2.8,now)end
else
if h then pcall(function()h:UnequipTools()end)h.AutoRotate=true h.CameraOffset=Vector3.zero end
input.MouseBehavior=Enum.MouseBehavior.Default
camera.FieldOfView=70
arms.leave()
if controlsRef then controlsRef:Disable()end
camera.CameraType=Enum.CameraType.Scriptable
ui:visit(false)
table.clear(down)flow.protect=flow.time+1.2 cameraMode=ownView()setMode()motion.orbitCancel()
if not G.toldView then G.toldView=true task.delay(6,function()if not street.on and cameraMode==1 then ui:message("КНОПКА «КАМЕРА»: ВИД ИЗ САЛОНА",4,now)end end)end
end
end
local function footAction()
if street.ride then G.ride.leave()
elseif street.on then footRemote:FireServer("enter")
elseif not garage and not visiting and not trial.active and not trial.bench and math.abs(v.speed)<4 then
local side for i,o in ipairs({V(-6.8,0,0),V(6.8,0,0),V(0,0,11.8)})do if not side and not flow:taken(C(v.x,v.y,v.z)*A(0,-v.yaw,0)*o,1.6,G.patrols and G.patrols())then side=i end end
footRemote:FireServer("exit",side)
end
end
exitButton.Activated:Connect(footAction)
street.dropButton=polish(chip("ВЫСАДИТЬ",-180,0,150,46,Color3.fromRGB(24,30,40)))street.dropButton.AnchorPoint=Vector2.new(1,0)street.dropButton.BackgroundTransparency=.4
street.dropButton.Activated:Connect(function()if G.ride then G.ride.drop()end end)
input.InputBegan:Connect(function(io,processed)
if processed or not ready or street.menu or player:GetAttribute("InStore")or player:GetAttribute("InApartment")then return end
if io.KeyCode==Enum.KeyCode.H or io.KeyCode==Enum.KeyCode.DPadDown then footAction()end
end)
if footRemote then
footRemote.OnClientEvent:Connect(function(op,kind,fine,turn,gone)
if op=="force"then if street.force then G.safe("forceEvent",street.force.event,kind,fine)end return end
if op=="patrolImpact"then
if not garage and rig and v and typeof(kind)=="Vector3"and typeof(fine)=="Vector3"and type(turn)=="table"then
D.patrolState(v,turn[1])
rig.ballistic=v.ballistic
mix:patrolStrike(turn[2])
G.patrolMark(rig,v,kind,fine,turn[2],turn[3])
end
return
end
if op=="note"then
ui:message(tostring(kind),3.2,now)
return
end
if op=="ram"then if not garage and not street.on and v and rig and type(fine)=="table"then G.safe("rammed",flow.rammed,flow,kind,fine,v,D)end return end
if op=="takecar"then
local i,at=tonumber(kind),fine
if i and Motors[i]and typeof(at)=="Vector3"then
if not G.sourceReady(Motors[i])then
G.leaveStudio()G.stow()
if G.estate then G.estate.veil(true,"ЗАГРУЖАЕМ МОДЕЛЬ")end
local t=os.clock()
repeat task.wait(.2)until G.sourceReady(Motors[i])or os.clock()-t>20 or player:GetAttribute("OnFoot")
if not G.sourceReady(Motors[i])or player:GetAttribute("OnFoot")then
if G.estate then G.estate.veil(false)end
if not player:GetAttribute("OnFoot")and G.estateNet then G.estateNet:FireServer("home")end
ui:message("МОДЕЛЬ НЕ ЗАГРУЗИЛАСЬ  •  МАШИНА В ПАРКИНГЕ",3.5,now)return
end
end
index=i paint=Motors[i].color or 1 if not Motors[i].street then G.homeIndex=i end
G.stolen=nil
if G.estate then paint,G.rims=G.estate.look(Motors[i].id)end
if G.leaveStudio then G.leaveStudio()end
G.limbo=false
spawn()
place({x=at.X,y=at.Y>20 and at.Y or 0,z=at.Z,yaw=type(turn)=="number"and turn or math.pi/2})
trial={active=false,gates={},next=1,elapsed=0}
flow.protect=flow.time+3
if type(turn)~="number"then task.delay(.4,function()footRemote:FireServer("hijack",at)end)end
motion.sweep()
if G.estate then G.estate.veil(false)end
if Motors[i].duty then G.sirenOn=true ui:message(input.TouchEnabled and "СЛУЖЕБНАЯ МАШИНА  •  СИРЕНА И КОМАНДЫ СПРАВА"or "СЛУЖЕБНАЯ МАШИНА  •  H СИРЕНА,  1 ШИПЫ,  2 ИМПУЛЬС,  3 КОМАНДЫ",5,now)else ui:message("ВАША "..(Motors[i].title or Motors[i].name).." "..(Motors[i].series or "").."  •  ХОРОШЕЙ ДОРОГИ",3.2,now)end
end
return
end
if op=="busted"then
setFoot(false)
street.clearCops()
local text=kind=="blown"and G.blownText(turn)or(kind=="wasted"and(type(turn)=="string"and turn~=""and "ВАС ВЫВЕЛ ИЗ СТРОЯ "..turn or "ВЫ ВЫБЫЛИ")or "ВАС ПОЙМАЛИ").."   •   ШТРАФ $"..(tostring(math.floor(tonumber(fine)or 0)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,",""))
local lost=type(gone)=="table"and#gone>0 and "ЗАПРЕЩЁННОЕ ОРУЖИЕ ИЗЪЯТО: "..(#gone>3 and#gone.." ШТ."or table.concat(gone,", "))or nil
if lost then task.delay(4.4,function()ui:message(lost,5,now)end)end
local by=kind=="wasted"and G.fight and G.fight.words()if by then text=text.."\n"..by end
local bill=G.bill()G.city={}local full=text..(bill and "\n\n"..bill or "")..(lost and "\n\n"..lost or "")G.lastVeil=full
if G.estate then G.estate.veil(true,full)task.delay(9,function()G.estate.veil(false)end)
else G.homeCar()spawn()launch(false)end
ui:message(text,4,now)
end
end)
end
G.BILL={cars={14500,"машин разбито"},boom={52000,"взорвано"},cops={68000,"полицейских машин"},posts={3800,"столбов и светофоров"}}
G.city={}
function G.tally(k,n)G.city[k]=(G.city[k]or 0)+(n or 1)end
function G.bill()
local sum,t=0,{}for _,k in ipairs({"boom","cars","cops","posts"})do local n=G.city[k]if n and n>0 then sum+=n*G.BILL[k][1]t[#t+1]=G.BILL[k][2]..": "..n end end
if sum>0 then return "УРОН, НАНЕСЁННЫЙ ГОРОДУ:  $"..(tostring(sum):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")).."\n"..table.concat(t,"   •   ")end
end
function G.blownText(who)return(type(who)=="string"and who~=""and "ВАШУ МАШИНУ ВЗОРВАЛ "..who or "ВАША МАШИНА ВЗОРВАЛАСЬ").."   •   ОНА СНОВА В ПАРКИНГЕ"end
player:GetAttributeChangedSignal("OnFoot"):Connect(function()street.seat=nil setFoot(player:GetAttribute("OnFoot")==true)end)
player.CharacterAdded:Connect(function()
arms.reset()
end)
function street.visibleFrom(from,observer)
local target=Vector3.new(v.x,v.y+2.6,v.z)
if street.on then
local _,r=character()
if not r then return false end
target=r.Position+Vector3.new(0,1.3,0)
end
local omit={vehicles,observer,ny}
if player.Character then table.insert(omit,player.Character)end
local patrol=workspace:FindFirstChild("MidtownPatrol")
if patrol then table.insert(omit,patrol)end
local params=RaycastParams.new()params.FilterDescendantsInstances=omit
return workspace:Raycast(from,target-from,params)==nil
end
local chase=module("Chase").client({armour=module("Armour"),G=G,R=R,D=D,Motors=Motors,flow=flow,street=street,player=player,ui=ui,scene=scene,ny=ny,vehicles=vehicles,sound=sound,foot=footRemote,
look=function()return index*100+(tonumber(paint)or 0)end})
if ui.radar then ui.radar.cops=street.cops ui.radar.wanted=function()return player:GetAttribute("Wanted")or 0 end end
local cashPop=Instance.new("TextLabel")
cashPop.AnchorPoint=Vector2.new(0,0)cashPop.Position=UDim2.new(0,30,0,280)cashPop.Size=UDim2.fromOffset(190,26)cashPop.TextXAlignment=Enum.TextXAlignment.Left
cashPop.BackgroundTransparency=1 cashPop.Font=Enum.Font.GothamBlack cashPop.TextSize=20 cashPop.TextColor3=Color3.fromRGB(120,255,150)
cashPop.TextStrokeTransparency=.4 cashPop.Text=""cashPop.TextTransparency=1 cashPop.Parent=hud G.cashPop=cashPop G.placeCash()
local lastCash=player:GetAttribute("Cash")
player:GetAttributeChangedSignal("Cash"):Connect(function()
local cash=player:GetAttribute("Cash")or 0
if lastCash and cash>lastCash then
cashPop.Text="+$"..tostring(math.floor(cash-lastCash))
cashPop.TextTransparency=0
game:GetService("TweenService"):Create(cashPop,TweenInfo.new(1.6,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{TextTransparency=1}):Play()
end
lastCash=cash
end)
street.force=module("Force").client(G,street,chase,scene)
G.onEnterCar=function()if street.on and footRemote then footRemote:FireServer("enter")end end
local hijackMap={}
for i,s in ipairs(Motors)do if s.asset and not s.auctionOnly and not s.cabin and not s.duty then hijackMap[s.asset.."_t3"]=i hijackMap[s.asset.."_v3"]=i end end
flow.plated=function(a) 
local who=a.uid and game:GetService("Players"):GetPlayerByUserId(a.uid)local m=Motors[a.kind or 0]local q=who and m and G.works and G.works.of(who,m.id)if not q then return 1 end
local _,h=module("Works").shield(q)return h
end
G.paneHold=function()local _,h=module("Works").shield(G.mods)return h>1 and h*2 or 2 end
flow.onKnock=function(at,power,kind,slip)
local d=(at-camera.CFrame.Position).Magnitude
if d>420 then return end
mix:knock(at,power,kind)
if kind=="r"and d<220 then effects:ground(at,power*26,slip or 0)end
end
if R.space then module("Posts").install(G,R,{knock=function(...)flow.onKnock(...)end,eye=function()return camera.CFrame end,car=function()return not garage and not street.on and v or nil end})end 
G.patrols=function()return street.cops end
flow.onBump=function(uid,q)if footRemote then footRemote:FireServer("ram",uid,q)end end 
flow.onHijack=function(a,obj)
if not street.on then return end
local _,hrp=character()
if street.menu or not hrp or(hrp.Position-Vector3.new(a.x,a.y,a.z)).Magnitude>16 then return end
local pick=G.kindOf(obj,a.id)
local at={x=a.x,y=a.y,z=a.z,yaw=a.yaw}
flow:take(a)
street.seize(at,obj,pick)
end
function G.kindOf(obj,id)
local kind=obj:GetAttribute("Kit")or ""
return hijackMap[kind]or hijackMap[kind:gsub("_lod$","")]or((id or 1)%4+1)
end
function street.seize(at,obj,pick,how)
if G.stolen and car and rig and v and spec.asset and not spec.police and(v.x-at.x)^2+(v.z-at.z)^2<260^2 and(v.x-at.x)^2+(v.z-at.z)^2>4^2 and not v.tumble then
local kit=G.kit3 and(G.kit3(spec.asset.."_t3")and spec.asset.."_t3"or G.kit3(spec.asset.."_v3")and spec.asset.."_v3")
if kit then G.safe("left car",flow.leave,flow,{x=v.x,y=v.y,z=v.z,yaw=v.yaw},kit,palette[paint],v.damage)end
end
index=pick
G.stolen=true G.rims=1
local nearest=math.huge
local actual=G.color(obj:GetAttribute("TrafficPaint")or palette[Motors[pick].color])
for i,hex in ipairs(palette)do
local col=G.color(hex)
local h1,s1,v1=col:ToHSV()local h2,s2,v2=actual:ToHSV()local a1,a2=h1*2*math.pi,h2*2*math.pi local c1,c2=s1*v1,s2*v2
local d=((math.cos(a1)*c1-math.cos(a2)*c2)^2+(math.sin(a1)*c1-math.sin(a2)*c2)^2)*2.4+(v1-v2)^2*.55
if d<nearest then nearest=d paint=i end
end
G.limbo=false
spawn()
place(at)
flow.protect=flow.time+1.5
footRemote:FireServer("hijack",Vector3.new(at.x,at.y,at.z),pick,how)
local ask={}street.seat=ask setFoot(false)
task.delay(20,function()if street.seat==ask and player:GetAttribute("OnFoot")==true and not street.on then setFoot(true)end end)
ui:message((how=="quiet"and "УГНАНО ТИХО"or "УГНАНО").."  •  "..((Motors[pick].title or Motors[pick].name).." "..Motors[pick].series),2.6,now)
end
function G.badge()
local kit=rig.kit if not kit or not kit.name then return end
for _,k in ipairs(rig.skin and rig.skin.parts or{})do
if spec.doors and k.e.side and k.e.cat=="P"then k.part.Color=Color3.fromRGB(236,238,240)
elseif spec.army and k.e.cat=="C"then k.part.Color=Color3.fromRGB(52,56,42)k.part.Reflectance=.02 end
end
rig.bar=spec.squad~="army"and not spec.cannon and module("Chase").bar(rig.body,kit.name,rig.body.PrimaryPart.CFrame)or nil
if spec.squad then module("Armour").boards(rig.body,rig.body.PrimaryPart.CFrame,spec.squad)end
rig.barLit=nil
if G.glideForget then G.glideForget(rig.body)end
end
function street.sirenTick()
local on=G.sirenOn==true and rig~=nil and rig.bar~=nil and not street.on and not garage
if rig and rig.bar then
local Chase=module("Chase")local p=on and Chase.beat(now)or 0
if rig.barLit~=p then rig.barLit=p Chase.flash(rig.bar,p)end
end
local s=street.wail
if on then
if not s or not s.Parent then s=sound(1,8,.75,rig.body.PrimaryPart,true)s.Name="Siren"street.wail=s end
local me=street.me or{}street.me=me me.v=v
local list=flow.sirens if not list then list=street.alone or{}street.alone=list table.clear(list)flow.sirens=list end
list[#list+1]=me
elseif s then s:Destroy()street.wail=nil end
end
function street.copDoors(x,z)
local best,bd
local lists={street.cops,chase.block and chase.block.cars or nil}
for n,list in pairs(lists)do for _,q in ipairs(list)do
local k=n==1 and q or q.cop
local ok,far=chase.takable(k,x,z)
if ok and street.copCar(k)and(not bd or far<bd)then best,bd=k,far end
end end
for _,n in ipairs({"tank","tank2"})do
local u=street.force and street.force[n]
if u and not u.down and not u.exit and u.frame and u.Hull then
local p=u.frame:PointToObjectSpace(Vector3.new(x,u.frame.Position.Y,z))local dx,dz=math.max(0,abs(p.X)-4.4),math.max(0,abs(p.Z)-11)
local far=dx*dx+dz*dz
if far<10^2 and(not bd or far<bd)then best,bd=u,far u.tank=n end
end
end
local pr=street.copPrompt
if not best then if pr and pr.Enabled then pr.Enabled=false end street.copBest=nil return end
if not pr or not pr.Parent then
pr=Instance.new("ProximityPrompt")pr.Name="HijackPolice"pr.Style=Enum.ProximityPromptStyle.Custom pr.HoldDuration=.8
pr.MaxActivationDistance=11 pr.RequiresLineOfSight=false pr.ActionText="Угнать"pr.Enabled=false
pr.Triggered:Connect(function()if street.copBest then street.takeCop(street.copBest)end end)
street.copPrompt=pr
end
local at=best.tank and best.Hull or best.model.PrimaryPart
if pr.Parent~=at then pr.Parent=at end
pr.MaxActivationDistance=best.tank and 18 or best.unit=="army"and 13 or best.unit=="swat"and 13 or 11 pr.HoldDuration=best.tank and 1.8 or .8
pr.ObjectText=best.tank and "БТР армии"or best.unit=="army"and "Броневик армии"or best.unit=="swat"and "Броневик спецназа"or "Полицейская машина"
street.copBest=best
if not pr.Enabled then pr.Enabled=true end
end
function street.copCar(k)
local kit=k.model:GetAttribute("Kit")or ""
local want=k.tank and "street_btr"or kit:find("^bastion")and(k.unit=="army"and "street_bastion"or "street_swat")or k.unit=="army"and "street_garmy"or kit:find("^gclass")and "street_gpolice"or kit=="police97_t3"and "street_police97"or kit=="police_t3"and "street_police"or nil
if not want then return end
for i,m in ipairs(Motors)do if m.id==want then return i end end
end
function street.takeCop(k)
local _,hrp=character()
if not street.on or street.menu or not hrp then return end
if k.tank then 
local pick,u,n=street.copCar(k),k,k.tank if not pick or street.force[n]~=u or u.down or not u.frame then return end
local p,l=u.frame.Position,u.frame.LookVector if(p-hrp.Position).Magnitude>24 then return end
if street.copPrompt then street.copPrompt.Enabled=false street.copPrompt.Parent=nil end street.copBest=nil
local stub=Instance.new("Model")street.force.event("drop",n)
street.seize({x=p.X,y=p.Y,z=p.Z,yaw=math.atan2(l.X,-l.Z)},stub,pick,n)stub:Destroy()
ui:message(input.TouchEnabled and "БТР ВАШ  •  ОГОНЬ: КНОПКА СПРАВА"or "БТР ВАШ  •  ОГОНЬ: КЛАВИША H",4.5,now)
return
end
local ok,far=chase.takable(k,hrp.Position.X,hrp.Position.Z)
local pick=ok and far<16^2 and street.copCar(k)
if not pick then return end
local model=k.model
if street.copPrompt then street.copPrompt.Enabled=false street.copPrompt.Parent=nil end street.copBest=nil
local at=chase.steal(k)if not at then return end
G.sirenOn=k.unit~="army"
street.seize(at,model,pick,"police")
if k.unit=="army"then ui:message("БРОНЕВИК ВАШ  •  ПУЛИ ЕГО ПОЧТИ НЕ БЕРУТ",4,now)return end
ui:message((input.TouchEnabled and "УГНАНО  •  СИРЕНА: КНОПКА СПРАВА"or "УГНАНО  •  СИРЕНА: КЛАВИША H").."  •  ВСЕ УСТУПАЮТ",4,now)
end
street.block=function()return chase.block end
do local ok,res=pcall(function()return module("Ride").client({G=G,player=player,street=street,flow=flow,store=root,parent=scene,character=character,Motors=Motors,arms=arms,chase=chase,Chase=module("Chase"),sound=sound,
car=function()return v,rig end,index=function()return index end,
say=function(a,b)arms.say(a,b,3.6)if not street.on then ui:message(a,3.6,now)end end,
ask=function(uid,name,done)G.askRide(uid,name,done)end,
fade=function()if G.estate then G.estate.veil(true)task.delay(.35,function()G.estate.veil(false)end)end end,
landed=function()task.spawn(function()task.wait(.3)footRemote:FireServer("landed")end)end})
end)if ok then G.ride=res else warn("[NYD] ride: "..tostring(res))end end
function G.askRide(uid,name,done)
local gui=player:WaitForChild("PlayerGui")local old=gui:FindFirstChild("NYDRideAsk")if old then old:Destroy()end
local s=Instance.new("ScreenGui")s.Name="NYDRideAsk"s.ResetOnSpawn=false s.DisplayOrder=57 s.IgnoreGuiInset=true s.Parent=gui
local vp=camera.ViewportSize local k=math.clamp(math.min(vp.X/900,vp.Y/520),.62,1.2)if vp.X<vp.Y then k=math.clamp(vp.X/460,.62,1.2)end
local function round(o,r)local c=Instance.new("UICorner")c.CornerRadius=UDim.new(0,r*k)c.Parent=o end
local f=Instance.new("Frame")f.AnchorPoint=Vector2.new(.5,0)f.Position=UDim2.new(.5,0,0,(vp.X<vp.Y and 210 or 108)*k)f.Size=UDim2.fromOffset(420*k,122*k)f.BackgroundColor3=Color3.fromRGB(12,17,24)f.BackgroundTransparency=.06 f.BorderSizePixel=0 f.Parent=s round(f,16)
local function text(y,h,msg,size,color,font)local t=Instance.new("TextLabel")t.BackgroundTransparency=1 t.Position=UDim2.fromOffset(16*k,y*k)t.Size=UDim2.fromOffset(388*k,h*k)t.Font=font t.TextSize=size*k t.TextColor3=color t.Text=msg t.TextXAlignment=Enum.TextXAlignment.Center t.TextTruncate=Enum.TextTruncate.AtEnd t.Parent=f end
text(10,24,name.." хочет сесть к вам",19,Color3.fromRGB(244,248,252),Enum.Font.GothamBlack)text(35,18,"Он сможет стрелять из окна",14,Color3.fromRGB(157,176,194),Enum.Font.GothamMedium)
local function button(x,w,msg,bg,fg,yes)local b=Instance.new("TextButton")b.Position=UDim2.fromOffset(x*k,64*k)b.Size=UDim2.fromOffset(w*k,46*k)b.BackgroundColor3=bg b.BorderSizePixel=0 b.Font=Enum.Font.GothamBlack b.TextSize=17*k b.TextColor3=fg b.Text=msg b.Name=yes and "Yes"or "No"b.Selectable=false b.Parent=f round(b,12)
b.Activated:Connect(function()if s.Parent then s:Destroy()done(yes)end end)end
button(12,240,"ПУСТИТЬ",Color3.fromRGB(255,176,58),Color3.fromRGB(20,24,31),true)button(260,148,"НЕТ",Color3.fromRGB(43,54,69),Color3.fromRGB(244,248,252),false)
task.delay(26,function()if s.Parent then s:Destroy()end end)
end
flow.calm=function()return player:GetAttribute("Peace")==true end 
flow.onSawn=function(p,obj)
local x,_,z=flow:bay(p)flow:hoot(p)footRemote:FireServer("alarm",Vector3.new(x,0,z))ui:message("ЗАМОК СРЕЗАН  •  САДИТЕСЬ, ПОЛИЦИЯ УЖЕ ЕДЕТ",3,now)
end
flow.onPick=function(p,obj)
local _,hrp=character()
if not street.on or street.menu or not hrp or not G.lock then return end
local pick=G.kindOf(obj,1)local m=Motors[pick]
local x,y,z=flow:bay(p)
if(hrp.Position-Vector3.new(x,y,z)).Magnitude>16 then return end
if p.sawOf==obj and(p.saw or 0)>=1.6 then p.saw=nil street.seize({x=x,y=y,z=z,yaw=select(4,flow:bay(p))},obj,pick,"quiet")flow:emptied(p)return end 
G.lock.open({level=G.lockOf(module("Life").value(m)),title=(m.title or m.name).." "..(m.series or ""),
there=function()
local _,r=character()local bx,by,bz=flow:bay(p)
return street.on and p.car==obj and r~=nil and(r.Position-Vector3.new(bx,by,bz)).Magnitude<20
end,
done=function(what)
if p.car~=obj then return end
local bx,by,bz,yaw=flow:bay(p)
if what=="open"then
street.seize({x=bx,y=by,z=bz,yaw=yaw},obj,pick,"quiet")flow:emptied(p)
elseif what=="lost"then
flow:hoot(p)footRemote:FireServer("alarm",Vector3.new(bx,by,bz))ui:message("СРАБОТАЛА СИГНАЛИЗАЦИЯ  •  УХОДИТЕ",3,now)
end
end})
end
do local Lock=module("Lock")G.lock=Lock.client({G=G,player=player,street=street,input=input,run=run})G.lockOf=Lock.of end
local runAt=0
local function runOver(hrp,x,z,yaw,speed,y)
if y and math.abs(hrp.Position.Y-(y+3))>7 then return end 
local lx=(hrp.Position.X-x)*math.cos(yaw)+(hrp.Position.Z-z)*math.sin(yaw)
local lz=-(hrp.Position.X-x)*math.sin(yaw)+(hrp.Position.Z-z)*math.cos(yaw)
if math.abs(lx)<3.8 and math.abs(lz)<8.6 and math.abs(speed)>12 and now>runAt then
runAt=now+1.2
local fwd=Vector3.new(math.sin(yaw),0,-math.cos(yaw))*(speed>0 and 1 or -1)
hrp.AssemblyLinearVelocity=fwd*math.min(90,math.abs(speed)*.7)+Vector3.new(0,28,0)
local _,_,h=character()
if h then h:ChangeState(Enum.HumanoidStateType.FallingDown)end
footRemote:FireServer("hitbycar",math.abs(speed))
end
end
task.spawn(function() 
pcall(function()module("Watches").client({G=G,player=player,street=street,net=root:WaitForChild("BoutiqueNet"),Boutique=module("Boutique"),Sun=module("Sun"),Guns=Guns,Rooms=module("Rooms"),camera=function()return camera end,
shop=function()local s=G.life and G.life.byId and G.life.byId.boutique_time if s then G.life.go(s,true)end end})end)
module("Boutique").client({G=G,R=R,store=root,player=player,street=street,input=input,camera=function()return camera end})
end)
local shopRemote=root:WaitForChild("Shop",30)
if shopRemote then Guns.bench({black=function()if G.life and G.life.black then G.life.black()end end,G=G,player=player,run=run,input=input,street=street,shop=shopRemote,Shoot=module("Arms"),camera=function()return camera end,view=function()return camera.ViewportSize end,chime=function()if not mix.muted then mix:chime()end end})end 
do
local screen,draw,sel,scrollY,busy,notice,detailsY,link,currentData
local ink=Color3.fromRGB(17,22,32)
local panel=Color3.fromRGB(34,42,55)
local stone=Color3.fromRGB(168,185,201)
local paper=Color3.fromRGB(241,245,251)
local mint=Color3.fromRGB(115,236,198)
local gold=Color3.fromRGB(255,199,116)
local rose=Color3.fromRGB(248,126,133)
local function close()
currentData=nil
if link then link:Disconnect()link=nil end
if screen then screen:Destroy()screen=nil end
street.menu=false street.mouseFire=false street.firing=false
end
local function rect(parent,typeName,x,y,w,h,bg)
local f=Instance.new(typeName)f.Size=UDim2.fromOffset(w,h)f.Position=UDim2.fromOffset(x,y)
f.BackgroundColor3=bg or ink f.BackgroundTransparency=bg and 0 or 1 f.BorderSizePixel=0
if bg then local r=Instance.new("UICorner")r.CornerRadius=UDim.new(0,9)r.Parent=f end
f.Parent=parent return f
end
local function label(f,x,y,w,h,msg,col,size)
local t=rect(f,"TextLabel",x,y,w,h)
t.Text=msg t.TextColor3=col or paper t.Font=Enum.Font.GothamBold t.TextSize=size or 15
t.TextXAlignment=Enum.TextXAlignment.Left t.TextTruncate=Enum.TextTruncate.AtEnd
return t
end
local function list(f,x,y,w,h,canvas)
local sc=rect(f,"ScrollingFrame",x,y,w,h)
sc.CanvasSize=UDim2.fromOffset(0,canvas)sc.ScrollBarThickness=4 sc.ScrollBarImageColor3=stone
sc.ScrollingDirection=Enum.ScrollingDirection.Y sc.Active=true return sc
end
local function request(id)
if busy or not screen then return end
busy=true
local ok,res=pcall(function()return shopRemote:InvokeServer("arms",id)end)
notice=ok and(res==true and "Готово"or({cash="Не хватает денег",away="Подойдите к кассе",full="Уже максимум",wait="Повторите через мгновение"})[res])or "Нет ответа"
local got,new=pcall(function()return shopRemote:InvokeServer("catalog")end)
busy=false
if screen then
if got and new and currentData and currentData.mode==new.mode then draw(new)else close()end
end
end
draw=function(data)
currentData=data
local portrait=camera.ViewportSize.X<camera.ViewportSize.Y
local w,h=portrait and 412 or 754,portrait and 675 or 435
screen:ClearAllChildren()
local frame=rect(screen,"Frame",0,0,w,h,ink)
frame.AnchorPoint=Vector2.new(.5,.5)frame.Position=UDim2.fromScale(.5,.5)frame.Active=true
local scale=Instance.new("UIScale")scale.Parent=frame
local function resize()
if not screen or not scale.Parent then return end
scale.Scale=math.max(.1,math.min(1.23,(screen.AbsoluteSize.X-14)/w,(screen.AbsoluteSize.Y-14)/h))
end
resize()
if link then link:Disconnect()end
link=screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
if not screen or not frame.Parent then return end
if(camera.ViewportSize.X<camera.ViewportSize.Y)~=portrait then draw(data)else resize()end
end)
label(frame,18,8,w-200,32,"LIBERTY   /   АРСЕНАЛ",mint,18)
label(frame,w-172,10,120,28,"$ "..data.cash,paper,17)
local x=rect(frame,"TextButton",w-43,6,36,35,panel)x.Text="×"x.TextColor3=paper x.TextSize=23 x.Activated:Connect(close)
local lw=portrait and w-32 or 305
local left=list(frame,14,54,lw,portrait and 202 or 351,#data.items*59)
local dx=portrait and 14 or 336 local dy=portrait and 271 or 54 local dw=w-dx-14
local item=data.items[sel]or data.items[1]
local function price(a)
if a.active then return "Снять",mint end
if a.owned then return "Установить",paper end
return "$"..a.price,a.price>data.cash and rose or gold
end
for i,a in ipairs(data.items)do
local row=rect(left,"TextButton",0,(i-1)*59,lw-10,54,a==item and Color3.fromRGB(42,72,76)or panel)
row.Text=""
local cost,col=price(a)
label(row,12,4,lw-33,24,a.title,paper,15)
label(row,12,27,lw-136,21,a.group,stone,13)
local state=label(row,lw-140,27,118,21,a.active and "Надето"or a.owned and "Куплено"or cost,col,14)
state.TextXAlignment=Enum.TextXAlignment.Right
row.Activated:Connect(function()
if busy then return end
sel=i scrollY=left.CanvasPosition.Y detailsY=0 notice=nil draw(data)
end)
end
left.CanvasPosition=Vector2.new(0,scrollY)
label(frame,dx,dy,dw,26,item.title,paper,19)
local stats=item.mag and string.format("%d × %d  •  %d патр.  •  %.2f с%s  •  %d м",item.damage,item.pellets,item.mag,item.reload,item.shells and "/шт"or "",math.floor(item.range*.28))or ""
if item.supply then
stats=item.armor and("Защита "..math.floor(data.armor).." → "..item.armor.."   •   без лечения")or "Здоровье до 100   •   броня сохраняется"
if item.armor and data.armor>=item.armor then stats="Уже надета такая же или более прочная броня"end
end
label(frame,dx,dy+27,dw,24,stats,stone,14)
local a=item.mag and string.format("Темп %d/мин  •  Разброс %.2f  •  Отдача %.1f",60/item.rate,item.spread*1000,item.kick*1000)or ""
if item.clip then
a=string.format("%d + %d   •   %d/мин   •   разброс %.2f   •   отдача %.1f",item.clip,item.stock,60/item.rate,item.spread*1000,item.kick*1000)
end
label(frame,dx,dy+50,dw,21,a,mint,13)
local entries=item.mods or{}
if not item.owned then entries={item}end
local right=list(frame,dx,dy+80,dw,h-dy-114,#entries*62+2)
if#entries==0 then label(right,0,2,dw,42,"Куплено  •  дополнительных модулей нет",stone,14)end
for j,b in ipairs(entries)do
local row=rect(right,"TextButton",0,(j-1)*62,dw-9,56,panel)row.Text=""
local cost,col=price(b)
local title=b==item and "Купить"or b.title
label(row,11,4,dw-150,24,title,paper,15)
local sub=b.desc or(b.active and "Уже надето"or b.owned and "Из гардероба"or "Сразу после оплаты")
label(row,11,28,dw-138,22,sub,stone,13)
local status=label(row,dw-141,7,118,41,cost,col,15)
status.TextXAlignment=Enum.TextXAlignment.Right
if b.color then rect(row,"Frame",dw-182,11,32,32,Color3.fromHex(string.format("%06x",b.color)))end
row.Activated:Connect(function()
scrollY=left.CanvasPosition.Y detailsY=right.CanvasPosition.Y
if not b.owned and b.price>(player:GetAttribute("Cash")or data.cash)then
data.cash=player:GetAttribute("Cash")or data.cash
notice="Не хватает $"..(b.price-data.cash)draw(data)return
end
request(b.id)
end)
end
right.CanvasPosition=Vector2.new(0,detailsY)
label(frame,15,h-30,w-30,26,data.temporary and "Временная сессия • сохранения отключены"or notice or("Выбор слева   /   Модули одного типа заменяют друг друга"),gold,13)
end
function G.openCatalog()
street.hidePicker()
if screen then close()return end
if busy then return end
busy=true
local ok,data=pcall(function()return shopRemote:InvokeServer("catalog")end)
busy=false
if not ok or not data or not street.on then return end
if(data.mode=="arms"or data.mode=="black")and G.bench then G.bench.open(data)return end
sel=data.mode=="arms"and 4 or 1 scrollY=0 detailsY=0 notice=nil
street.menu=true street.clearInput()
screen=Instance.new("ScreenGui")screen.Name="NYDAtelier"screen.ResetOnSpawn=false screen.DisplayOrder=120
screen.Parent=player:WaitForChild("PlayerGui")
local token=screen
draw(data)
task.spawn(function()
while token==screen do
local data=currentData
local _,r=character()
if not r or not street.on or(data.mode=="arms"and not player:GetAttribute("InStore"))then close()break end
local cash=player:GetAttribute("Cash")
if not busy and cash and data.cash~=cash then
data.cash=cash
local current=screen:FindFirstChildOfClass("Frame")
if current then
local scrolls={}
for _,child in ipairs(current:GetChildren())do if child:IsA("ScrollingFrame")then table.insert(scrolls,child.CanvasPosition.Y)end end
scrollY=scrolls[1]or 0 detailsY=scrolls[2]or 0
end
draw(data)
end
task.wait(.25)
end
end)
end
end
local function streetTick(dt)
if score<(street.lastScore or 0)then street.lastScore=score end
street.bank=(street.bank or 0)+(score-(street.lastScore or 0))
street.lastScore=score
if now>(street.payAt or 0)and street.bank>=60 and footRemote then
street.payAt=now+2.5
local points=math.min(4000,math.floor(street.bank/10)*10)
footRemote:FireServer("earn",points)
street.bank-=points
end
local onFoot=street.on
local outside=onFoot and not street.menu and not player:GetAttribute("InStore")and not player:GetAttribute("InApartment")
local touch=input.TouchEnabled
exitButton.Visible=ready and not garage and not G.limbo and not visiting and not onFoot and math.abs(v.speed)<4 and not trial.active and not trial.bench
if G.enterPrompt then G.enterPrompt.Enabled=outside and not G.limbo end
if onFoot then
local _,hrpRun=character()
if hrpRun then
exitButton.Visible=outside and(street.ride~=nil or(hrpRun.Position-Vector3.new(v.x,v.y,v.z)).Magnitude<=16)
for _,a in ipairs(street.ride and{}or flow.cars)do
if a.obj and not(a.hidden and flow.time<a.hidden)and(a.x-hrpRun.Position.X)^2+(a.z-hrpRun.Position.Z)^2<14^2 then runOver(hrpRun,a.x,a.z,a.yaw,a.velocity,a.y)end
end
for _,cop in ipairs(street.cops)do
if not cop.dead and(cop.v.x-hrpRun.Position.X)^2+(cop.v.z-hrpRun.Position.Z)^2<14^2 then runOver(hrpRun,cop.v.x,cop.v.z,cop.v.yaw,cop.v.speed,cop.v.y)end
end
end
end
street.dropButton.Visible=not onFoot and not garage and not visiting and G.ride~=nil and G.ride.mates()>0 and math.abs(v.speed)<4
if street.dropButton.Visible then street.dropButton.Position=UDim2.new(exitButton.Position.X.Scale,exitButton.Position.X.Offset-exitButton.Size.X.Offset-8,0,exitButton.Position.Y.Offset)street.dropButton.Size=exitButton.Size street.dropButton.TextSize=exitButton.TextSize end
exitButton.Text=onFoot and not street.ride and(touch and "В МАШИНУ"or "В МАШИНУ   H")or(touch and "ВЫЙТИ"or "ВЫЙТИ   H")
arms.tick(dt,outside)
local health=player:GetAttribute("CarHealth")or 100
local puncture=v.ballistic and v.ballistic.count>0
carLabel.Text=(health<100 and not onFoot)and((puncture and "ПРОКОЛ  "or "МАШИНА  ")..math.floor(health).."%")or ""
if not onFoot and math.abs(v.speed)>20 then
local folder=workspace:FindFirstChild("MidtownPatrol")
if folder and now>(street.runAt or 0)then
for _,m in ipairs(folder:GetChildren())do
local r=m:FindFirstChild("HumanoidRootPart")
if r and(r.Position-Vector3.new(v.x,r.Position.Y,v.z)).Magnitude<7 then street.runAt=now+.3 footRemote:FireServer("runover",m)end
end
end
end
if now>(street.audioCheck or 12)and not street.audioDone then
street.audioCheck=now+5
if not street.audioPreload then
street.audioPreload=true
task.spawn(function()
local list={}
for _,sv in ipairs(game:GetService("SoundService"):GetChildren())do if sv:IsA("Sound")then list[#list+1]=sv end end
pcall(function()game:GetService("ContentProvider"):PreloadAsync(list)end)
street.audioReady=true
end)
end
if street.audioReady then
local missing={}
for _,sv in ipairs(game:GetService("SoundService"):GetChildren())do
if sv:IsA("Sound")and string.find(sv.SoundId,"rbxassetid")and not sv.IsLoaded then missing[#missing+1]=sv.Name end
end
if#missing>0 and not street.audioTold then street.audioTold=true warn("[NYD] sounds not loaded: "..table.concat(missing,", "):sub(1,160))end 
if#missing==0 then street.audioDone=true end
end
end
local tx,tz=v.x,v.z
if onFoot then local _,hrp=character()if hrp then tx,tz=hrp.Position.X,hrp.Position.Z end end
street.top=spec and spec.top
if not garage then local hot=clamp(player:GetAttribute("Wanted")or 0,0,5)if hot>0 then hot=max(hot,player:GetAttribute("SwatPress")or 0)end chase.tick(dt,v,tx,tz,onFoot,hot,now)elseif#street.cops>0 then chase.clear()end
street.sirenTick()
if outside and not street.ride then if now>(street.doorAt or 0)then street.doorAt=now+.2 street.copDoors(tx,tz)if G.ride then local _,r=character()G.ride.doors(r and r.Position)end end
elseif street.copPrompt and street.copPrompt.Enabled then street.copPrompt.Enabled=false end
G.safe("force",street.force.tick,dt,tx,tz,street.stars or 0)
end
G.lampChoice=nil
function headlamps()
if garage and G.studio then return G.previewLampChoice==true end
if G.lampChoice~=nil then return G.lampChoice end
return G.lightsOn==true
end
local carHull
local function hullTick(on)
if on and rig and rig.skin and rig.skin.meta and rig.body and rig.body.PrimaryPart then
if not carHull or carHull.rig~=rig or carHull.parts[1].Parent==nil then
if carHull then for _,p in ipairs(carHull.parts)do p:Destroy()end end
carHull={rig=rig,parts=G.hull(rig.body.PrimaryPart.CFrame,rig.skin.meta,workspace)}
end
elseif carHull then
for _,p in ipairs(carHull.parts)do p:Destroy()end
carHull=nil
end
end
function G.autoQualityDriving()
return G.automatic and not garage and not street.on and not player:GetAttribute("OnFoot")and not visiting
and not player:GetAttribute("InApartment")and not player:GetAttribute("InParking")and not player:GetAttribute("InStore")
and not G.limbo and not G.opening and not trial.bench and not street.menu and not G.purchase
and not G.photoOn and not(G.photo and G.photo.active)and not(G.rise and G.rise.playing)
and ui:cameraAvailable()and not(G.career and G.career.isOpen())
and not(G.radio and G.radio.isOpen())and not(G.life and(G.life.isOpen()or G.life.sheet))and not(G.estate and G.estate.panel)
end
function G.autoKeep(active,dt)
if not active then return end
if G.keepLevel~=G.quality then G.keepLevel=G.quality G.keepTime=0 end
G.keepTime+=dt
local i=input.TouchEnabled and 1 or 2 G.autoHeld=G.autoHeld or{0,0}
if G.keepTime>40 and G.autoHeld[i]~=G.quality and(player:GetAttribute("NYD_Video")~=nil or os.clock()-(G.bornAt or 0)>60)then
G.autoHeld[i]=G.quality G.auto=math.max(G.quality,G.autoBase-1)save()
end
end
G.bornAt=os.clock()
do
local told={}
local function why(e)return debug.traceback(tostring(e),2)end
G.heavy={} 
function G.safe(name,f,...)
local t0=os.clock()
local r=table.pack(xpcall(f,why,...))
local t,h=os.clock()-t0,G.heavy[name]if not h then h={0,0}G.heavy[name]=h end h[1]+=t if t>h[2]then h[2]=t end
if r[1]then return table.unpack(r,2,r.n)end
local k=name..tostring(r[2]):sub(1,90)
if not told[k]then told[k]=true warn("[NYD] "..name.." failed:",tostring(r[2]):sub(1,600))end
end
end
function G.around(walker,delta,up)
if G.solara then G.safe("solara",G.solara.tick,math.min(delta,.1))end
if G.gold then G.safe("gold",G.gold.tick,camera.CFrame.Position,math.min(delta,.1))end
do local e=G.lodEye or{n=0}local q=camera.CFrame e.x,e.z,e.lx,e.lz,e.n=q.X,q.Z,q.LookVector.X,q.LookVector.Z,(e.n+1)%600 G.lodEye=e end
if not garage and G.farCars then G.farCars(camera.CFrame.Position,camera.FieldOfView,os.clock())end
if G.woods then G.safe("woods",G.woods,camera.CFrame.Position,os.clock())end
if G.snow then G.safe("winter",G.snow.tick,math.min(delta,.1))end if G.newyear then G.safe("newyear",G.newyear.tick,math.min(delta,.1))end
if G.yard then G.safe("yard",G.yard.frame,os.clock(),camera.CFrame.Position)end
if G.convoy then G.safe("convoy",G.convoy.tick,math.min(delta,.12),walker,garage or trial.active or G.story and G.story.on)end
if not up and(walker.x>R.origin+1700 or G.airport.active)then G.safe("airport",G.airport.tick,walker,math.min(delta,.12))if G.liberty then G.safe("airport gates",G.liberty.tick,walker.x-R.origin,walker.z,math.min(delta,.1))end end
if G.luna then G.safe("luna",G.luna.tick,camera.CFrame.Position,math.min(delta,.1))end if G.red then G.safe("redwater",G.red.tick,camera.CFrame.Position,math.min(delta,.1))end
if G.parkside then G.safe("parkside",G.parkside.tick,camera.CFrame.Position)end
if G.coral then G.safe("coral",G.coral.tick,camera.CFrame.Position,math.min(delta,.1))end
if G.landView then G.safe("land",G.landView.tick,camera.CFrame.Position)end
if G.riverdale then G.safe("riverdale",function(e,d)G.riverdale.tick(e)G.riverdale.swing(d)end,camera.CFrame.Position,math.min(delta,.1))end if G.queens then G.safe("queens",G.queens.tick,camera.CFrame.Position)end if G.scrap then G.safe("scrapyard",G.scrap.step,camera.CFrame.Position,math.min(delta,.1))end if G.spray then G.safe("graffiti",G.spray.step,camera.CFrame.Position)end if G.uptown then G.safe("uptown",G.uptown.tick,camera.CFrame.Position)end if G.edge then G.safe("edge",G.edge.tick,camera.CFrame.Position)end if G.hamptons then G.safe("hamptons",G.hamptons.step,camera.CFrame.Position)end if G.green then G.safe("green",G.green.tick,camera.CFrame.Position)end if G.museum then G.safe("museum",G.museum.step,camera.CFrame.Position)end if G.fort then G.safe("fort",G.fort.step,camera.CFrame.Position,math.min(delta,.1))end if G.port then G.safe("port",G.port.step,camera.CFrame.Position,math.min(delta,.1))end
if G.hills then G.safe("hills",G.hills.tick,camera.CFrame.Position,math.min(delta,.1),Vector3.new(walker.x,walker.y or 0,walker.z))end
if up then
if G.liberty and walker.x>R.origin+1700 then G.safe("airport gates",G.liberty.tick,walker.x-R.origin,walker.z,math.min(delta,.1))end
if G.jail then G.safe("jail",G.jail.tick,camera.CFrame.Position,math.min(delta,.1))end if G.gangs then G.safe("gangs",G.gangs.tick,math.min(delta,.1))end if G.swat then G.safe("swat",G.swat.tick,math.min(delta,.1))end
if G.showroom then G.safe("showroom",G.showroom.tick,math.min(delta,.1))end if G.cannon then G.safe("cannon",G.cannon.tick,math.min(delta,.1))end
end
end
local function render(delta)
if not ready then return end
if G.inspectPanels and(not garage or not G.studio or player:GetAttribute("OnFoot"))then G.closeInspection()end
if rig and v then
D.patrolState(v,not garage and player:GetAttribute("PatrolDamage")or nil)
rig.ballistic=v.ballistic
end
if rig and rig.skin and rig.skin.steam and(rig.skin.steamFx or(v.radiator or 0)>=.3 or v.ballistic and v.ballistic.motor>=2)then rig.skin:steam(v)end
if rig and rig.plume then effects:smoke(rig,v)end
if G.roadLight then
if garage or G.limbo or G.blown or not car or not car.Parent then G.roadLight.hide()end
G.safe("lamps",G.lampLight.tick,G,math.min(delta,.1),CAM().CFrame.Position)
end
if rig and v and not garage and not street.on then G.tank(rig,v,player:GetAttribute("CarHealth")or 100,math.min(delta,.1))end
if G.estate then G.safe("estate",G.estate.tick,math.min(delta,.1))end
if G.radio then G.safe("radio",G.radio.tick,math.min(delta,.1))end
if G.prompts then G.safe("prompts",G.prompts.tick,math.min(delta,.1))end
if G.career then G.safe("career",G.career.tick,math.min(delta,.1),v)end
if G.limbo and not street.on and not garage then G.autoQualityStep(G.autoBudget,G.quality,false,delta)now=now+math.min(.102,delta)return end
if G.photo then
if G.photo.active then G.autoQualityStep(G.autoBudget,G.quality,false,delta)G.photoFrame(math.min(delta,.06))return end
G.photo.door()
end
if G.copter then
G.safe("copters",G.copter.tick,math.min(delta,.1))
if G.copter.flying then G.autoQualityStep(G.autoBudget,G.quality,false,delta)G.photoFrame(math.min(delta,.06))G.safe("copter",G.copter.frame,math.min(delta,.1))do local f=G.copter.flying local q=f and f.s or camera.CFrame.Position G.around(setmetatable({x=q.x or q.X,y=q.y or q.Y,z=q.z or q.Z,speed=0},{__index=v}),delta,true)end if G.trade then G.safe("trade",G.trade.air,math.min(delta,.1))end if G.life and G.life.air then G.safe("life",G.life.air)end return end
end
if G.rise then
if G.rise.playing then G.autoQualityStep(G.autoBudget,G.quality,false,delta)G.photoFrame(math.min(delta,.06))G.rise.frame(math.min(delta,.06))return end
G.rise.tick()
end
if G.story then 
if G.story.playing then G.autoQualityStep(G.autoBudget,G.quality,false,delta)G.photoFrame(math.min(delta,.06))G.story.frame(math.min(delta,.06))return end
G.safe("story",G.story.tick)
end
if G.life then G.safe("life",G.life.tick,math.min(delta,.1))end
if G.moments and not garage then
local x,z,yaw=v.x,v.z,v.yaw
if street.on then local _,hrp=character()if hrp then x,z=hrp.Position.X,hrp.Position.Z local l=hrp.CFrame.LookVector yaw=math.atan2(l.X,-l.Z)end end
G.moments.tick(math.min(delta,.06),x,z,yaw,street.on and 0 or v.speed,not G.limbo and not visiting and not trial.bench or street.on and not player:GetAttribute("InApartment")and not player:GetAttribute("InParking"),not street.on)
end
local wasVisiting=visiting
visiting=shops(v,math.min(delta,.12),not garage and not trial.active and not trial.bench)
local walker=v
if street.on then
local _,hrp=character()
if hrp then walker=setmetatable({x=hrp.Position.X,z=hrp.Position.Z,speed=0},{__index=v})end
end
if not(garage and G.studio)then G.safe("crowds",crowds,walker,math.min(delta,.12),not(garage or visiting or trial.bench))end
if G.heist then G.safe("heist",G.heist.tick,math.min(delta,.12),walker)end
if G.showroom then G.safe("showroom",G.showroom.tick,math.min(delta,.1))end
if G.perks then G.safe("perks",G.perks.tick,math.min(delta,.1))end
if G.trade then G.safe("trade",G.trade.tick,math.min(delta,.1))end
if G.gangs then G.safe("gangs",G.gangs.tick,math.min(delta,.1))end
if G.swat then G.safe("swat",G.swat.tick,math.min(delta,.1))end if G.jail then G.safe("jail",G.jail.tick,camera.CFrame.Position,math.min(delta,.1))end
if G.start then G.safe("start",G.start.tick,math.min(delta,.1))end if G.ten then G.safe("ten",G.ten.tick,math.min(delta,.1))end if G.firstNight then G.safe("night",G.firstNight.tick,math.min(delta,.1))end if G.caper then G.safe("caper",G.caper.tick,math.min(delta,.1))end
if G.market then G.safe("market",G.market.tick,math.min(delta,.1))end
if G.cannon then G.safe("cannon",G.cannon.tick,math.min(delta,.1))end
G.around(walker,delta,false)if G.doors then G.safe("doors",G.doors.tick,math.min(delta,.1))end if G.fuel then G.safe("fuel",G.fuel.tick,V(walker.x,walker.y,walker.z),math.min(delta,.1))end if G.drifts then G.safe("drifts",G.drifts.step,V(walker.x,walker.y,walker.z),walker==v and not street.on and not garage and v or nil)end 
if G.cargo then G.safe("cargo",G.cargo.tick,math.min(delta,.1))end if G.stoops then G.safe("stoops",G.stoops.tick,math.min(delta,.1))end if G.burglar then G.safe("burglar",G.burglar.tick,math.min(delta,.1))end
if G.ride and not G.rideDone then G.safe("ride",G.ride.tick,math.min(delta,.1))end G.rideDone=false
G.safe("street",streetTick,math.min(delta,.06))
if G.walkin then G.safe("walkin",G.walkin.tick,math.min(delta,.1))end if G.garage then G.safe("garage",G.garage.tick,math.min(delta,.1))end
hullTick(street.on and not garage and not G.limbo)
if street.on then
G.autoQualityStep(G.autoBudget,G.quality,false,delta)
do
local free=G.automatic and not G.limbo and not street.menu and not G.purchase and not G.opening and not player:GetAttribute("InApartment")and not player:GetAttribute("InStore")and not(G.photo and G.photo.active)and not(G.life and G.life.isOpen())
local q=G.autoQualityStep(G.autoFoot,G.quality,free==true,delta)
if q~=G.quality then G.quality=q flow.quality=q prefs()G.autoBudget.cap,G.autoBudget.fast=G.autoFoot.cap,G.autoFoot.fast end
G.autoKeep(free==true,delta)
end
local _,hrp=character()
now=now+math.min(.102,delta)
v.speed=0
local walker=v
if hrp then walker=setmetatable({x=hrp.Position.X,z=hrp.Position.Z,speed=0},{__index=v})end
flow.footMode=true flow.realCar=v
G.safe("traffic",flow.update,flow,walker,math.min(delta,.06),false,D,index,palette[paint])
flow.footMode=false flow.realCar=nil
if G.pump then G.pump()end
if G.posts then G.safe("posts",G.posts,math.min(delta,.06))end
if G.shine and rig and rig.skin then G.shine.tick(math.min(delta,.06),rig.bodyCF,rig.skin.meta and rig.skin.meta.dims,flow.cars,true)end
if G.innardsTick then G.safe("innards",G.innardsTick)end
if hrp and os.clock()>=(G.shopTick or 0)then
G.shopTick=os.clock()+.18
show(hrp.Position.X,hrp.Position.Z,false)
end
mix.away=(G.limbo or not hrp)and 0 or math.clamp(1-(hrp.Position-V(v.x,v.y,v.z)).Magnitude/70,0,1)
local s_,v_ if street.ride then s_,v_=G.ride.engine(math.min(delta,.1),v)end
pcall(mix.tick,mix,s_ or spec,v_ or v,delta,cameraMode==3 and not s_,s_==nil)
mix.away=nil
motion.tick(math.min(delta,.06),false,v,rig,nil)
light.rainTick(camera,G.limbo and player:GetAttribute("InParking")or player:GetAttribute("InApartment")and player:GetAttribute("InApartment")~="beach",hrp and not G.limbo and not player:GetAttribute("InApartment")and not player:GetAttribute("InStore")and hrp.Position.Y<40 and hrp.Position.Y-3 or nil)
return
end
if visiting then
G.autoQualityStep(G.autoBudget,G.quality,false,delta)
v.speed=0
if G.shine then G.shine.tick(math.min(delta,.06),nil,nil,flow.cars,false)end
if not wasVisiting then table.clear(down)drag=nil if damageUi then damageUi(nil)end end
flow.protect=flow.time+.2
flow:update(v,math.min(delta,.06),false,D,index,palette[paint])
if os.clock()>=(G.shopTick or 0)then
G.shopTick=os.clock()+.18
show(v.x,v.z,false)
end
pcall(mix.tick,mix,spec,v,delta,cameraMode==3,true)
return
elseif wasVisiting then
table.clear(down)flow.protect=flow.time+1.6 setMode()
end
ui:sample(delta,rig.skin)
do
local q=G.autoQualityStep(G.autoBudget,G.quality,G.autoQualityDriving(),delta)
if q~=G.quality then G.quality=q flow.quality=q prefs()G.autoFoot.cap,G.autoFoot.fast=G.autoBudget.cap,G.autoBudget.fast end
G.autoKeep(G.automatic and G.autoBudget.active,delta)
end
if G.automatic and rig.skin.lod and not rig.skin.v3 and rig.skin.lod~=(G.quality<=2 and 1 or 0)and v.serial==0 and math.abs(v.speed)<1 and not garage then spawn()end
local dt=min(.102,delta)
if not G.pace or G.pace<=0 then G.pace=dt end
G.pace+=(math.clamp(dt,G.pace*.55,G.pace*1.8)-G.pace)*.09
G.owed=math.clamp((G.owed or 0)+dt-G.pace,-.03,.08)
do
local more=math.clamp(G.owed*.12,-G.pace*.12,G.pace*.12)
G.owed-=more
dt=min(.102,G.pace+more)
end
now=now+dt
if camera~=CAM() or camera.CameraType~=Enum.CameraType.Scriptable then takeCamera()end
ui:layout(camera.ViewportSize.X,camera.ViewportSize.Y)
local gas,turn,lock=inputs()
if rig.cabin and rig.cabin.inside then G.wetcab=1 G.roofed=adaptation>.36 G.safe("wet",rig.cabin.wet,rig.cabin,v)else G.wetcab=0 end
if G.hold then gas,turn,lock=0,0,true end if G.swat and G.swat.stalled()then gas=min(gas,0)end 
v.run=spec.run v.mass=spec.mass or 1550 v.ramp=spec.ramp==true v.crush=spec.crush==true v.axle=spec.axle if not v.crush then v.over=nil end
v.dims=rig.skin and rig.skin.meta and rig.skin.meta.dims or nil
if cameraMode==4 and not v.crashComplete and math.abs(gas)>.06 then cameraMode=ownView()setMode()end
if cameraMode==4 then gas,turn,lock=0,0,true end
if not garage then
local span=dt
local steps=math.max(1,math.floor(span*120+.5))
for _=1,steps do
if not D.step(R,spec,v,gas,turn,lock,span/steps)then recover()break end
if trial.bench then R.testWall(v,D)end
end
progressTrial(dt,gas)
score=score+v.slide*abs(v.speed)*dt*.59
if now>=nextDetail then local lead=math.clamp(v.speed,0,460)*.85 show(v.x,v.z,false,v.x+sin(v.travel)*lead,v.z-cos(v.travel)*lead)nextDetail=now+.117 end
end
if G.pump then G.pump()end
if G.posts then G.safe("posts",G.posts,dt)end
if garage and not G.studio and now>=nextDetail then show(v.x,v.z)nextDetail=now+.16 end
local near,contact=0,false
if not(garage and G.studio)then near,contact=G.safe("traffic",flow.update,flow,v,dt,garage,D,index,palette[paint])near=near or 0 end
if not garage then
if v.serial>0 and rig.serial~=v.serial then
mix:hit(v.hit.force,v.hit)if G.atm then G.safe("atm",G.atm.ram,v,v.hit.force)end
rig:pose(C(v.x,v.y+.027,v.z)*A(0,-v.yaw,0),v.pitch,v.roll,v.steer,v.spin,v.bob)
G.safe("strike",effects.strike,effects,rig,v,D)rig.serial=v.serial
if v.crashComplete then
cameraMode=4 orbit=v.hit.view or -.81 elevation=6.9 zoom=25 setMode()
ui:message("УДАР   "..math.floor(v.hit.nominal or v.hit.power).." КМ/Ч   •   ОСМОТР",2.4,now)
elseif v.failed then ui:message("ОТКАЗ   /   НУЖЕН РЕМОНТ",3,now)
elseif v.hit.force>.36 then ui:message("УДАР   •   ОСМОТР   V",1.56,now)end
elseif near>0 and not contact then
if G.career and not trial.active then G.career.near()else
score=score+85
ui:message("ВПРИТИРКУ    +85",.72,now)end
motion.near()
end
if G.career then score=score+G.career.chain(v,dt,contact,trial.active or trial.bench)end 
ui:update(v,spec,trial,score,now,dt)
ui:hopButton(spec.cannon or spec.police and spec.squad~="army"or not spec.street and G.works~=nil and G.works.can(spec),G.works and G.works.hop.mode or 0,spec.cannon and(G.cannon and G.cannon.ready()and "ОГОНЬ ИЗ ПУШКИ"or "ЗАРЯЖАЕТСЯ…")or spec.police and(G.sirenOn and "СИРЕНА: ВКЛЮЧЕНА"or "СИРЕНА")or nil)
if damageUi then damageUi(v,rig.skin,now)end
if G.swat then local on=G.swat.on()if on then local a,b=G.swat.left("spikes"),G.swat.left("pulse")ui:dutyRow(true,{a>0 and "ШИПЫ  "..math.ceil(a)or "ШИПЫ",b>0 and "ИМПУЛЬС  "..math.ceil(b)or "ИМПУЛЬС","КОМАНДЫ"})else ui:dutyRow(false)end ui:plate(not G.swat.busy()and not(G.start and G.start.on())and not workspace:GetAttribute("NYDGold"))end
end
effects:tick(dt)
local interior=v.edge and v.edge.tunnel
adaptation=adaptation+((interior and 1 or 0)-adaptation)*(1-math.exp(-dt*5.2))
light.adapt(adaptation)
rig.ride=v.suspension
rig.fast=abs(v.speed)>14 and not garage and not v.tumble and not(rig.skin and rig.skin.swinging)
local cf=C(v.x,v.y+.027,v.z)*A(0,-v.yaw,0)*A(math.atan(v.grade),0,0)
local roadFrame=cf
if v.tumble then 
local t=v.tumble
cf=t.frame*C(0,.027,0)
for _,k in ipairs(t.knocks)do
effects:ground(k.at,k.power,k.slip or 0)
if k.power>5 and now>(G.knockAt or 0)then G.knockAt=now+.12 mix.crash(k.power>13 and "r"or "l",math.clamp(k.power/24,.25,1.1),.88+math.random()*.2)end
if(k.slip or 0)>24 then v.scrape=.75 end
end
table.clear(t.knocks)
if t.down and not t.told then t.told=true ui:message("ПЕРЕВЕРНУЛИСЬ   •   ГАЗ ИЛИ РУЛЬ: ВСТАТЬ НА КОЛЁСА",2.8,now)end
end
if v.over and not v.tumble and v.over[1]+v.over[2]>.01 then cf=cf*C(0,(v.over[1]+v.over[2])*.5,0)*A(math.atan((v.over[1]-v.over[2])/(2*(v.axle or 5.5))),0,0)end 
if v.hop and not v.tumble then cf=D.hopped(v,cf)end 
if garage and G.studio then cf=studioFrame end
if G.works then
local was=rig.air
rig.air=G.works.frame(spec,v.speed,dt,garage)
if garage and(rig.air or was)then rig.stand=nil end
end
if G.blown then
local b,BM=G.blown,module("Boom")local t,power=os.clock()-b.t,1.1*BM.LIFT
if b.car~=car or t>5 then G.blown=nil
else 
v.speed=0
local up=cf*BM.toss(min(t,BM.flight(b.seed,power)),b.seed,power)
if t<BM.flight(b.seed,power)then cf=up
else if not b.gone then b.gone=true G.safe("gone",G.boom.gone,nil,up)end cf=CFrame.new(cf.X,-380,cf.Z)end
end
end
local body=rig.bodyCF
if not garage or not body or rig.stand~=v then
body=rig:pose(cf,v.pitch,v.roll,v.steer,v.spin,v.bob)
if v.tumble or v.hop or v.over and v.over[1]+v.over[2]>.01 then rig.shadow:PivotTo(roadFrame)end
rig.stand,rig.bodyCF=v,body
end
local inStudio=garage and G.studio
G.studioCourtesy(rig,inStudio and spec.sourceCabin and G.inspectPanels and G.inspectPanels.cabin==true)
if rig.skin and rig.skin.lights then
local lit=headlamps()
local bl,br=(v.damage and v.damage[1]or 0)>.62,(v.damage and v.damage[2]or 0)>.62
local stop=v.brake and(abs(v.speed)>.6 or gas<-.05)or false 
local state=(lit and 1 or 0)+(stop and 2 or 0)+(bl and 4 or 0)+(br and 8 or 0)+(inStudio and 16 or 0)+(G.quality>=4 and 32 or 0)
G.roadLight.tick(dt,roadFrame,lit and not garage and not v.tumble and not v.airborne and not G.blown,not bl,not br,G.lightsOn==true)
if rig.lampState~=state then
rig.lampState=state rig.skin:lights(lit,stop)
if not inStudio and rig.glow==nil and G.quality>=2 then rig.glow=G.lampGlow(rig.body.PrimaryPart,rig.skin.meta)or false end
if rig.glow then G.setGlow(rig.glow,not inStudio and lit,not inStudio and stop,bl,br)end
for i,l in ipairs(rig.lamps or{})do
local broken=(i==1 and bl)or(i==2 and br)
l.Enabled=lit and not broken
l.Shadows=G.quality>=4
end
ui:lamps(lit)
end
end
if rig.braking~=v.brake then
rig.braking=v.brake
if rig.skin and rig.skin.lights then
else
for _,p in ipairs(rig.brakes)do if p.Parent then p.Color=G.color(v.brake and 0xFF2936 or 0xEB0B1E)end end
end
rig.flash.Brightness=v.brake and abs(v.speed)>.6 and(G.lightsOn and 1.12 or .22)or 0
end
if cameraMode==3 and rig.dash then rig.dash.Text=string.format("%03d    %s",math.floor(abs(v.speed)),v.speed<0 and "R"or tostring(v.gear))end
if rig.sourcePanel then rig.sourcePanel:tick(dt,v,headlamps(),lock)end
if rig.cabin then rig.cabin.cars=flow.cars rig.cabin:tick(dt,v,(garage and(G.workshopCabin==true or G.inspectPanels and G.inspectPanels.cabin==true))or(cameraMode==3 and not garage),headlamps(),lock)end
for i,emitter in ipairs(rig.smoke)do
emitter.Rate=(G.effects and not rig.gone[i*2]and G.quality>1)and v.slide*23 or 0
rig.traces[i].Enabled=not rig.gone[i*2]and(v.slide>.41 or v.abs)
end
if G.debugModel and(G.frameId~=v.frame or G.serial~=v.serial or not G.wireView)then
G.debugModel:Destroy()G.debugModel=nil
end
if G.wireView then
if not G.debugModel then
local m=G.root(workspace,"Structure")
G.debugModel=m G.frameId=v.frame G.serial=v.serial
local cage=v.frame or D.cage(spec)
for _,beam in ipairs(cage.links)do
G.line(m,beam.a.p,beam.b.p,.067,beam.broken and 0xFA3932 or 0x48CFE3,Enum.Material.Neon)
end
for _,node in ipairs(cage.nodes)do G.part(m,C(node.p),V(.23,.23,.23),node.damage>.3 and 0xFA3528 or 0xFFC458,Enum.Material.Neon,Enum.PartType.Ball)end
end
G.debugModel:PivotTo(cf*C(0,6,0))
end
view(dt,(v.tumble and cameraMode~=4 or G.blown)and roadFrame or cf,G.blown and G.blown.gone and roadFrame or body)
if G.shine and rig.skin then G.shine.tick(dt,body or cf,rig.skin.meta and rig.skin.meta.dims,flow.cars,not(garage and G.studio)and cameraMode~=3)end
if G.panelsDrive then G.safe("panels",G.panelsDrive,rig.skin,rig,v,dt)G.safe("innards",G.innardsTick)end 
motion.tick(dt,not garage and cameraMode<=2,v,rig,body or cf,not garage and(cameraMode==3 or cameraMode==5))
G.muted=mix.muted
light.rainTick(camera,garage and G.studio or adaptation>.36,not garage and v.y or nil)
v.scrape=math.max((v.scrape or 0)-dt*1.6,(contact or v.obstacle and math.abs(v.speed)>14)and math.clamp(math.abs(v.speed)/110,0,.8)or 0)
if rig and rig.skin and rig.skin.bay then
G.bayUpdate(rig.skin.bay,v)
if not rig.leaked and not garage and math.abs(v.speed)<2 and(v.front or 0)>.45 then
rig.leaked=true
G.leak(rig.body.PrimaryPart.CFrame,rig.skin.front,(v.front or 0)>.7 and "oil"or "coolant")
end
end
mix.wet=G.wet
local mixed,why=pcall(mix.tick,mix,spec,v,dt,cameraMode==3,garage)
if mixed and not garage then mixed,why=pcall(mix.traffic,mix,flow.cars,v,dt)end 
if not mixed and not G.mixWarned then G.mixWarned=true warn("[NYD] audio tick failed:",why)end
if rig and rig.flames then
if mix.pops~=rig.seenPops then
rig.seenPops=mix.pops
if G.effects~=false then
for _,f in ipairs(rig.flames)do f.fire:Emit(4)f.glow.Brightness=1.1 end 
rig.flameUntil=now+.05
end
elseif rig.flameUntil and now>rig.flameUntil then
for _,f in ipairs(rig.flames)do f.glow.Brightness=0 end
rig.flameUntil=nil
end
end
if garage then ui:audioStatus(mix)end
if not hadAudio and mix:ready()then
hadAudio=true
print("[NYD] Engine audio loaded")
end
end
pcall(function()
local function sync()
if not garage or G.changed then return end
local q=G.quality
readSettings()
flow.quality=G.quality
if ready and q~=G.quality then spawn()end
if ready then refresh()prefs()end
end
player:GetAttributeChangedSignal("NYD_Video"):Connect(sync)
sync()
end)
pcall(function()G.shine=module("Shine").new(G,R)end)
function G.freeze(on) 
stick,rt,lt,drag=0,0,0,nil table.clear(down)
motion.orbitCancel()
if street.on then
if on then street.clearInput()end
street.menu=on
if controlsRef then if on then controlsRef:Disable()else controlsRef:Enable()end end
local _,_,h=character()
if not on and not street.scripted then camera.CameraType=Enum.CameraType.Custom if h then camera.CameraSubject=h end end
elseif on then if rig then rig:camera(false)end 
else flow.protect=flow.time+1.6 setMode()end
end
task.spawn(function()
local remote=root:WaitForChild("AuctionNet",40)
if remote then
local ok,k=pcall(function()return module("Auction").client({G=G,street=street,player=player,input=input,net=remote,freeze=G.freeze})end)
if ok then G.auction=k else warn("[NYD] auction UI: "..tostring(k))end
end
end)
G.photo=module("Photo").new({G=G,R=R,ui=ui,player=player,input=input,street=street,light=light,vehicles=vehicles,character=character,cash=cashLabel,exit=exitButton,prefs=prefs,
now=function()return now end,state=function()return v,garage,visiting,trial end,frame=function()return rig and rig.bodyCF end,
inset=function(o)local g=o:FindFirstAncestorOfClass("ScreenGui")if not g or g.IgnoreGuiInset then return 0 end local y=0 pcall(function()y=game:GetService("GuiService"):GetGuiInset().Y end)return type(y)=="number"and y or 0 end,
marks=function()local f=workspace:FindFirstChild("NYDWay",true)local out={}for _,p in ipairs(f and f:GetChildren()or{})do if p:IsA("BasePart")then out[#out+1]=p end end return out end,
freeze=G.freeze})
function G.photoFrame(dt) 
now=now+dt
local here=v
if street.on then local _,hrp=character()if hrp then here=setmetatable({x=hrp.Position.X,z=hrp.Position.Z,speed=0},{__index=v})end end
if G.story and G.story.at then here=setmetatable({x=G.story.at.X,z=G.story.at.Z,speed=0},{__index=v})
elseif G.rise and G.rise.at then here=setmetatable({x=G.rise.at.X,z=G.rise.at.Z,speed=0},{__index=v})end
crowds(here,dt,true)
if here.x>R.origin+1700 or G.airport.active then G.safe("airport",G.airport.tick,here,dt)end
flow.footMode=true flow.realCar=G.story and G.story.car or v
flow:update(here,dt,false,D,index,palette[paint])
flow.footMode=false flow.realCar=nil
if G.pump then G.pump()end
if G.posts then G.safe("posts",G.posts,dt)end
if os.clock()>=(G.shopTick or 0)then G.shopTick=os.clock()+.18 show(here.x,here.z,false)end
G.photo.tick(dt)
if G.shine and rig and rig.skin then G.shine.tick(dt,rig.bodyCF,rig.skin.meta and rig.skin.meta.dims,flow.cars,not G.limbo)end
motion.tick(dt,false,v,rig,nil)
light.rainTick(camera,street.on and(player:GetAttribute("InParking")or player:GetAttribute("InApartment")and player:GetAttribute("InApartment")~="beach"))
mix.away=G.limbo and 0 or nil
pcall(mix.tick,mix,spec,v,dt,false,true)
mix.away=nil
end
do local ok,res=pcall(function()return module("Copter").client({flow=flow,G=G,R=R,player=player,input=input,street=street,mix=mix,ui=ui,root=root,freeze=G.freeze,now=function()return now end})end)if ok then G.copter=res else warn("[NYD] helicopters: "..tostring(res))end end
do local ok,res=pcall(function()return module("Convoy").client({Motors=Motors,G=G,R=R,D=D,flow=flow,street=street,player=player,store=root,parent=scene,ui=ui,now=function()return now end})end)if ok then G.convoy=res else warn("[NYD] cash truck: "..tostring(res))end end
do local ok,res=pcall(function()return module("Rise").client({G=G,R=R,player=player,street=street,mix=mix,Motors=Motors,freeze=G.freeze})end)if ok then G.rise=res else warn("[NYD] rise: "..tostring(res))end end
do local ok,res=pcall(function()local kanzo for _,m in ipairs(Motors)do if m.id=="kanzo"then kanzo={asset=m.asset,paint=palette[m.color]}end end
do local ok,res=pcall(function()return module("Voice").client({muted=function()return mix.muted end})end)if ok then G.voice=res else warn("[NYD] voices: "..tostring(res))end end 
return module("Story").client({fit=module("Voice").fit,G=G,R=R,player=player,street=street,flow=flow,light=light,mix=mix,kanzo=kanzo,freeze=G.freeze,done=function()local n=root:FindFirstChild("CareerNet")if n then n:FireServer("arrival")end end})end)
if ok then G.story=res else warn("[NYD] story: "..tostring(res))end end
do local ok,res=pcall(function()local wall return module("Liberty").client({G=G,R=R,player=player,street=street,parent=scene,mix=mix,store=root,car=function()return v end,cars=function()return flow.cars end,say=function(text)ui:message(text,3.4,now)end,
gateWall=function()wall=wall or workspace:FindFirstChild("LibertyGate")return wall end})end)if ok then G.liberty=res else warn("[NYD] airport gates: "..tostring(res))end end
do local ok,res=pcall(function()return module("Market").client({G=G,R=R,player=player,street=street,Motors=Motors,Estate=module("Estate"),Works=module("Works"),palette=palette,freeze=G.freeze,car=function()return v end,
garage=function()return G.estate and G.estate.garage()or{}end,look=function(id)return G.estate and(G.estate.look(id))or 1 end,mods=function(id)return G.works and G.works.mine(id)or nil end,chime=function()mix:chime()end})end)if ok then G.market=res else warn("[NYD] market: "..tostring(res))end end
task.spawn(function()for _=1,400 do if G.treeKit(G.winter)then return end task.wait(.6)end end) 
if G.winter then local ok,res=pcall(function()return module("Winter").client({G=G,R=R,player=player,street=street,store=root,button=function()return exitButton end,say=function(t)ui:message(t,4,now)end,chime=function()mix:chime()end})end)if ok then G.snow=res else warn("[NYD] winter: "..tostring(res))end end
do local ok,res=pcall(function()return module("Aurora").client({G=G,player=player,mix=mix})end)if ok then G.aurora=res else warn("[NYD] aurora: "..tostring(res))end end
do local ok,res=pcall(function()return module("LunaPark").client({G=G,R=R,player=player,street=street,Peds=module("Peds"),net=root:WaitForChild("LunaNet",40),freeze=G.freeze,car=function()return not garage and not visiting and not G.limbo and v or nil end,
breathe=function()task.wait()end,say=function(t,s)ui:message(t,s or 4,now)end,chime=function()mix:chime()end})end)if ok then G.luna=res else warn("[NYD] luna: "..tostring(res))end
ok,res=pcall(function()return module("Parkside").client({G=G,R=R,Park=module("LunaPark"),Rooms=module("Rooms"),breathe=function()task.wait()end,car=module("RedwaterData").el_car})end)if ok then G.parkside=res else warn("[NYD] park side: "..tostring(res))end 
ok,res=pcall(function()return module("LandView").client({G=G,R=R,Park=module("LunaPark"),breathe=function()task.wait()end,free=function(x,z)return module("Riverdale").free(x,z)and module("Port").free(x,z)and module("Queens").free(x,z)and module("Edge").free(x,z)and module("Hamptons").free(x,z)end})end)if ok then G.landView=res else warn("[NYD] land: "..tostring(res))end 
ok,res=pcall(function()return module("RedwaterView").client({G=G,R=R,player=player,street=street,Park=module("LunaPark"),Rooms=module("Rooms"),Peds=module("Peds"),store=root,breathe=function()task.wait()end,chime=function()mix:chime()end,oneShot=function(...)if street.oneShot then street.oneShot(...)end end, 
say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end,foot=function()if not street.on then return nil end local ch=player.Character return ch and ch:FindFirstChild("HumanoidRootPart")end})end)if ok then G.red=res else warn("[NYD] redwater: "..tostring(res))end end
do local ok,res=pcall(function()return module("Trade").client({G=G,R=R,player=player,street=street,Atlas=module("Atlas"),store=root,freeze=G.freeze,car=function()return Vector3.new(v.x,v.y or 0,v.z)end,say=function(t,s)ui:message(t,s or 4,os.clock())end,chime=function()mix:chime()end})end)if ok then G.trade=res else warn("[NYD] trade: "..tostring(res))end end
do local ok,res=pcall(function()return module("Perks").client({G=G,player=player,street=street,Motors=Motors,palette=palette,freeze=G.freeze,message=function(t)ui:message(t,4,os.clock())end,chime=function()mix:chime()end})end)if ok then G.perks=res else warn("[NYD] perks: "..tostring(res))end end
do local ok,res=pcall(function()return module("Gang").client({G=G,R=R,player=player,street=street,chime=function()mix:chime()end,
say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,os.clock())end end})end)if ok then G.gangs=res else warn("[NYD] gangs: "..tostring(res))end end
function G.ask2(o,done) 
if o.name=="NYDMeetAsk"and player:GetAttribute("Caper")then if done then done(false)end return end 
local gui=player:WaitForChild("PlayerGui")local old=gui:FindFirstChild(o.name)if old then old:Destroy()end
local s=Instance.new("ScreenGui")s.Name=o.name s.ResetOnSpawn=false s.DisplayOrder=57 s.IgnoreGuiInset=true s.Parent=gui
local vp=camera.ViewportSize local k=math.clamp(math.min(vp.X/900,vp.Y/520),.62,1.2)if vp.X<vp.Y then k=math.clamp(vp.X/460,.62,1.2)end
local function round(q,r)local u=Instance.new("UICorner")u.CornerRadius=UDim.new(0,r*k)u.Parent=q end
local f=Instance.new("Frame")f.AnchorPoint=Vector2.new(.5,0)f.Position=UDim2.new(.5,0,0,(vp.X<vp.Y and 210 or 108)*k)f.Size=UDim2.fromOffset(440*k,126*k)f.BackgroundColor3=Color3.fromRGB(12,17,24)f.BackgroundTransparency=.06 f.BorderSizePixel=0 f.Parent=s round(f,16)
local function text(y,h,msg,size,color,font)local t=Instance.new("TextLabel")t.BackgroundTransparency=1 t.Position=UDim2.fromOffset(16*k,y*k)t.Size=UDim2.fromOffset(408*k,h*k)t.Font=font t.TextSize=size*k t.TextColor3=color t.Text=msg t.TextTruncate=Enum.TextTruncate.AtEnd t.Parent=f end
text(10,24,o.title,18,Color3.fromRGB(244,248,252),Enum.Font.GothamBlack)text(35,18,o.sub or "",13,Color3.fromRGB(157,176,194),Enum.Font.GothamMedium)
for i,q in ipairs({{12,252,o.yes,0xFFB03A,0x14181F,true},{272,156,o.no,0x2B3645,0xF4F8FC,false}})do local b=Instance.new("TextButton")b.Position=UDim2.fromOffset(q[1]*k,66*k)b.Size=UDim2.fromOffset(q[2]*k,48*k)b.BackgroundColor3=G.color(q[4])b.BorderSizePixel=0 b.Font=Enum.Font.GothamBlack b.TextSize=16*k b.TextColor3=G.color(q[5])b.Text=q[3]b.Name=q[6]and "Yes"or "No"b.Selectable=false b.Parent=f round(b,12)b.Activated:Connect(function()if s.Parent then s:Destroy()done(q[6])end end)end
task.delay(o.sec or 24,function()if s.Parent then s:Destroy()end end)
end
do local say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end
local go=function(q)if G.life then pcall(G.life.go,q,true)end end local row=function(t)if G.gangs then G.gangs.row(t)end end
local ok,res=pcall(function()return module("Swat").client({G=G,R=R,player=player,street=street,flow=flow,Motors=Motors,Chase=module("Chase"),store=root,say=say,chime=function()mix:chime()end,sound=sound,row=row,go=go,ask=G.ask2,character=character,scene=scene,
car=function()if garage or visiting or G.limbo then return nil end return v,rig,spec end})end)if ok then G.swat=res else warn("[NYD] swat: "..tostring(res))end
ok,res=pcall(function()return module("Jail").client({G=G,R=R,player=player,street=street,store=root,say=say,chime=function()mix:chime()end,sound=sound,row=row,go=go,ask=G.ask2})end)if ok then G.jail=res else warn("[NYD] jail: "..tostring(res))end end
do local say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end
local ok,res=pcall(function()return module("Fight").client({G=G,R=R,player=player,street=street,store=root,parent=scene,say=say,row=function(t)if G.gangs then G.gangs.row(t)end end,chime=function()mix:chime()end,alarm=function()if G.shake~=false then mix:chime()end end,
character=character,one=arms.oneShot,cam=function()return camera end})end)if ok then G.fight=res else warn("[NYD] fight: "..tostring(res))end
ok,res=pcall(function()return module("Aboard").client({G=G,player=player,players=function()return game:GetService("Players"):GetPlayers()end,street=street,flow=flow,parent=scene,Motors=Motors,car=function()return v,rig end,index=function()return index end,
hidden=function()return garage or visiting or false end,cabin=function()return cameraMode==3 end})end)if ok then G.aboard=res else warn("[NYD] aboard: "..tostring(res))end
ok,res=pcall(function()return module("Tags").client({G=G,R=R,player=player,street=street,Motors=Motors,store=root,parent=scene,garage=function()return G.estate and G.estate.garage()or{}end,car=function()return v,rig,spec end,freeze=function(on)G.freeze(on)end,say=say,chime=function()mix:chime()end,
cam=function()return camera end,hidden=function()return garage or visiting or G.limbo or false end,stamp=function(at)arms.oneShot(109316755832781,at,1.1,.55,90)end})end)if ok then G.plates=res else warn("[NYD] plates: "..tostring(res))end
ok,res=pcall(function()return module("Loan").client({G=G,player=player,Players=game:GetService("Players"),Motors=Motors,store=root,say=say})end)if ok then G.loans=res else warn("[NYD] keys: "..tostring(res))end
ok,res=pcall(function()return module("Party").client({G=G,R=R,player=player,street=street,flow=flow,store=root,parent=scene,say=say,row=function(t)if G.gangs then G.gangs.row(t)end end,chime=function()mix:chime()end,character=character,car=function()return v,rig end,cam=function()return camera end,
hidden=function()return garage or visiting or false end,input=input})end)if ok then G.party=res else warn("[NYD] party: "..tostring(res))end
run:BindToRenderStep("NYDAboard",Enum.RenderPriority.Camera.Value+3,function(dt)if G.plates then G.safe("plates",G.plates.tick,math.min(dt,.1))end if G.aboard then G.safe("aboard",G.aboard.tick,math.min(dt,.1))end if G.fight then G.safe("fight",G.fight.tick,math.min(dt,.1))end if G.party then G.safe("party",G.party.tick,math.min(dt,.1))end end)
end
do local ok,res=pcall(function()return module("CoralView").client({G=G,R=R,player=player,street=street,Park=module("LunaPark"),Rooms=module("Rooms"),Peds=module("Peds"),store=root,copter=function()return G.copter end,breathe=function()task.wait()end,ask=G.ask2,say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end,
row=function(t)if G.gangs then G.gangs.row(t)end end,chime=function()mix:chime()end,go=function(q)if G.life then pcall(G.life.go,q,q~=nil)end end,car=function()return not garage and not visiting and not G.limbo and v or nil end})end)if ok then G.coral=res else warn("[NYD] coral: "..tostring(res))end end 
if G.winter then task.spawn(function()local ok,res=pcall(function()return module("Newyear").client({G=G,R=R,player=player,street=street,Park=module("LunaPark"),store=root,ask=G.ask2,say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end,chime=function()mix:chime()end,go=function(q)if G.life then pcall(G.life.go,q,q~=nil)end end})end)if ok then G.newyear=res else warn("[NYD] newyear: "..tostring(res))end end)end 
do local ok,res=pcall(function()return module("HillsView").client({G=G,R=R,player=player,street=street,Park=module("LunaPark"),Rooms=module("Rooms"),store=root,input=input,say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end,chime=function()mix:chime()end})end)if ok then G.hills=res else warn("[NYD] hills: "..tostring(res))end end 
do local ok,res=pcall(function()return module("Walkin").client({G=G,R=R,player=player,street=street,Park=module("LunaPark"),Rooms=module("Rooms"),Motors=Motors,net=function()return G.estateNet end,owned=function(id)return string.find(player:GetAttribute("Owned")or "",'"'..id..'"',1,true)~=nil end,say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end,
car=function()if player:GetAttribute("NoCar")or player:GetAttribute("OnFoot")or G.limbo then return nil end return v end,model=function()return index end})end)module("Hills").at=function()if street.on or G.copter and G.copter.flying then return camera.CFrame.Position.Y end return v and v.y or 1e9 end if ok then G.walkin=res else warn("[NYD] walkin: "..tostring(res))end end 
do local ok,res=pcall(function()return module("Garage").client({G=G,R=R,player=player,street=street,Motors=Motors,palette=palette,Walk=module("Walkin"),freeze=G.freeze,chime=function()mix:chime()end,net=function()return G.estateNet end,garage=function()return G.estate and G.estate.garage()or{}end,
look=function(id)return G.estate and(G.estate.look(id))or 1 end,mods=function(id)return G.works and G.works.mine(id)or nil end,veil=function(on,t)if G.estate then G.estate.veil(on,t)end end,beach=function()return G.estate and G.estate.beachBays()end,
bay=function(f,k)local E=module("Estate")return E.room(f)*E.bay(k)end})end)if ok then G.garage=res else warn("[NYD] garage: "..tostring(res))end end 
do local ok,res=pcall(function() 
return module("Stoops").client({G=G,R=R,player=player,street=street,store=root,input=input,Rooms=module("Rooms"),Park=module("LunaPark"),Peds=module("Peds"),chime=function()mix:chime()end,go=function(q)if G.life then pcall(G.life.go,q,q~=nil)end end,
say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end})end)if not ok then warn("[NYD] stoops: "..tostring(res))end end
do local ok,res=pcall(function() 
return module("Solara").client({G=G,R=R,player=player,street=street,store=root,Rooms=module("Rooms"),Park=module("LunaPark"),chime=function()mix:chime()end,fly=function(op)if G.copter and G.copter.net then G.copter.net:FireServer(op)end end,
say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end})end)if not ok then warn("[NYD] solara: "..tostring(res))end end
do local ok,res=pcall(function() 
return module("Cargo").client({G=G,R=R,player=player,street=street,store=root,Rooms=module("Rooms"),Park=module("LunaPark"),Peds=module("Peds"),Atlas=module("Atlas"),chime=function()mix:chime()end,car=function()return V(v.x,v.y or 0,v.z)end,
say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end})end)if not ok then warn("[NYD] cargo: "..tostring(res))end end
do local ok,res=pcall(function() 
return module("Boot").client({G=G,player=player,street=street,Rooms=module("Rooms"),Park=module("LunaPark"),freeze=G.freeze,camera=function()return camera end,
car=function()if player:GetAttribute("NoCar")or not rig or not rig.body or not rig.body.PrimaryPart or garage then return nil end return rig.body.Parent and rig.body,rig.body.PrimaryPart.CFrame,rig.skin and rig.skin.meta and rig.skin.meta.dims or{width=6.6,height=4.6,rear=7.4,front=-7.4},car end})end)if not ok then warn("[NYD] boot: "..tostring(res))end end
do local ok,res=pcall(function() 
local k=module("Doors").client({G=G,player=player,street=street,store=root,flow=flow,rig=function()return rig,v end,sound=function(on)if G.work and rig and rig.body then G.work(on and "open"or "shut",rig.body.PrimaryPart,.5)end end})
if G.enterPrompt and G.enterPrompt.Parent then k.prompt(G.enterPrompt.Parent)end end)if not ok then warn("[NYD] doors: "..tostring(res))end end
do local ok,res=pcall(function() 
local hands=module("Hands").client({G=G,player=player,Guns=Guns,Boutique=module("Boutique")})
return module("Fuel").client({G=G,R=R,player=player,street=street,store=root,Hands=hands,Rooms=module("Rooms"),camera=function()return camera end,freeze=G.freeze,chime=function()mix:chime()end,
say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end,
car=function()if player:GetAttribute("NoCar")or not rig or not rig.body or not rig.body.PrimaryPart or garage then return nil end return v,rig.body.PrimaryPart.CFrame,rig.skin and rig.skin.meta and rig.skin.meta.dims or{width=6.6,height=4.6,rear=7.4,front=-7.4},rig.body end})end)
if not ok then warn("[NYD] fuel: "..tostring(res))end end
do local ok,res=pcall(function()return module("Burglar").client({Atlas=module("Atlas"),G=G,R=R,player=player,street=street,Park=module("LunaPark"),Rooms=module("Rooms"),Peds=module("Peds"),store=root,input=input,say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end,chime=function()mix:chime()end,go=function(q)if G.life then pcall(G.life.go,q,q~=nil)end end,
carPos=function()if player:GetAttribute("NoCar")then return nil end return Vector3.new(v.x,v.y or 0,v.z),v.yaw end,fences=(function()local t={}for _,s in ipairs(module("Life").spots(R))do if s.kind=="fence"then t[#t+1]=s.p end end return t end)()})end)if ok then G.burglar=res else warn("[NYD] burglar: "..tostring(res))end end 
do local ok,res=pcall(function()local kit={G=G,R=R,Park=module("LunaPark"),Rooms=module("Rooms"),breathe=function()task.wait()end}G.riverdale=module("Riverdale").client(kit)kit.player,kit.street,kit.store,kit.Motors,kit.palette,kit.estate=player,street,root,Motors,palette,G.riverdale
kit.say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end kit.chime=function()mix:chime()end kit.go=function(q)if G.life then pcall(G.life.go,q,q~=nil)end end kit.oneShot=function(...)if street.oneShot then street.oneShot(...)end end G.queens=module("Queens").client(kit)G.scrap=module("Scrap").client(kit)G.spray=module("Spray").client(kit)kit.sound=sound G.uptown=module("Uptown").client(kit)G.edge=module("Edge").client(kit)G.hamptons=module("Hamptons").client(kit)kit.free=function(x,z)if not module("Uptown").free(x,z)or not module("Edge").free(x,z)then return false end local d=module("Land").road(x,z)return not d or d>12 end G.green=module("Green").client(kit)G.museum=module("Museum").client(kit)kit.freeze=G.freeze G.fort=module("Fort").client(kit)return module("Port").client(kit)end)if ok then G.port=res else warn("[NYD] port: "..tostring(res))end end 
do local ok,res=pcall(function()return module("Pay").client({player=player,store=root,chime=function()mix:chime()end,say=function(a,b,s)if street.on then arms.say(a,b,s)else ui:message(b and a.."  •  "..b or a,s or 4,os.clock())end end})end)if ok then G.pay=res else warn("[NYD] pay: "..tostring(res))end end
do local ok,res=pcall(function()return module("Atm").client({G=G,R=R,store=root,player=player,sound=function(at,how)mix.crash(how=="ram"and "h"or "l",.8,1.05,at)mix.crash("d",.5,1.1,at)end})end)if ok then G.atm=res else warn("[NYD] cash machines: "..tostring(res))end end
do local ok,res=pcall(function()return module("Night").client({G=G,R=R,player=player,street=street,store=root,ui=ui,input=input,Force=module("Force"),Motors=Motors,light=light,say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end,chime=function()mix:chime()end,
veil=function(on,t,s)if G.estate then G.estate.veil(on,t,s)end end,glass=function(at)mix.crash("g",1,1,at)mix.crash("d",.7,1.15,at)end})end)if ok then G.firstNight=res else warn("[NYD] the first night: "..tostring(res))end end 
G.voiceLong=module("Voice").long
do local ok,res=pcall(function()return module("Caper").client({G=G,R=R,Rooms=module("Rooms"),player=player,street=street,store=root,input=input,Force=module("Force"),Crew=module("Crew"),Scenes=module("Scenes"),light=light,car=function()return v end,say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end,chime=function()mix:chime()end,go=function(q)if G.life then pcall(G.life.go,q,q~=nil)end end,
veil=function(on,t,s)if G.estate then G.estate.veil(on,t,s)end end,noise=function(_,at)mix.crash("g",.8,1.1,at)end})end)if ok then G.caper=res else warn("[NYD] the big jobs: "..tostring(res))end end 
do local ok,res=pcall(function()return module("Ten").client({ask=G.ask2,G=G,R=R,palette=palette,player=player,street=street,ui=ui,store=root,Motors=Motors,spots=module("Life").spots(R),say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end,chime=function()mix:chime()end,go=function(q)if G.life then pcall(G.life.go,q,q~=nil)end end,
where=function()local _,r=character()return street.on and r and r.Position or v and Vector3.new(v.x,v.y or 0,v.z)or Vector3.new(R.origin,0,0)end,slow=function()return v~=nil and math.abs(v.speed)<6 end,draw=function()if G.career and G.career.tenDraw then G.career.tenDraw()end end})end)if ok then G.ten=res else warn("[NYD] the ten: "..tostring(res))end end
do local ok,res=pcall(function()return module("Start").client({veil=function(on,t,s)if G.estate then G.estate.veil(on,t,s)end end,G=G,R=R,player=player,street=street,ui=ui,store=root,input=input,say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end,chime=function()mix:chime()end,go=function(q)if G.life then pcall(G.life.go,q,q~=nil)end end,ask=G.ask2,
car=function()return not garage and not visiting and not G.limbo and not street.on and v or nil end})end)if ok then G.start=res else warn("[NYD] start: "..tostring(res))end end 
do local ok,res=pcall(function()return module("Gold").client({G=G,R=R,D=D,player=player,street=street,flow=flow,store=root,scene=scene,Chase=module("Chase"),say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end,row=function(t)if G.gangs then G.gangs.row(t)end end,chime=function()mix:chime()end,
officer=function()return G.swat~=nil and G.swat.on()end,car=function()return not garage and not visiting and not G.limbo and not street.on and v or nil end})end)if ok then G.gold=res else warn("[NYD] gold: "..tostring(res))end end 
do local ok,res=pcall(function()return module("Armour").client({G=G,street=street,camera=camera,player=player,foot=footRemote,car=function()return v,rig,spec end,garage=function()return garage end})end)if ok then G.cannon=res else warn("[NYD] cannon: "..tostring(res))end end
do local ok,res=pcall(function()return module("Yard").client({G=G,R=R,Estate=module("Estate")})end)if ok and res.frame then G.yard=res elseif not ok then warn("[NYD] yard: "..tostring(res))end end
do local ok,res=pcall(function()return module("Showroom").client({G=G,R=R,Yard=module("Yard"),Atlas=module("Atlas"),Estate=module("Estate"),Motors=Motors,player=player,street=street,run=run,mix=mix,freeze=G.freeze,car=function()return Vector3.new(v.x,v.y or 0,v.z)end,net=function()return G.estateNet end})end)
if ok then G.showroom=res if G.copter then res.add(G.copter.hall)if G.jets then res.add(G.jets.hall)end end else warn("[NYD] showrooms: "..tostring(res))end end
do local ok,res=pcall(function()return module("Heist").client({G=G,R=R,Atlas=module("Atlas"),player=player,street=street,input=input,store=root,parent=scene,mix=mix})end)if ok then G.heist=res else warn("[NYD] heist: "..tostring(res))end end
G.moments=module("Moments").new({G=G,R=R,player=player,ui=ui,light=light,mix=mix,bank="rbxassetid://126947639420129",now=function()return now end,
calm=function()return(player:GetAttribute("Wanted")or 0)==0 and not trial.active and not(G.life and G.life.race)end})
do local ok,err=pcall(function()module("Prompts").client({G=G,R=R,player=player,input=input,street=street,car=function()return v end})end)if not ok then warn("[NYD] prompts: "..tostring(err))end end
function G.homeCar()
index=G.homeIndex or 1
if Motors[index].hidden or not Motors[index].owned or not G.sourceReady(Motors[index])then index=1 end
paint=Motors[index].color or 1
if G.estate then paint,G.rims=G.estate.look(Motors[index].id)end
end
function G.leaveStolen()
if G.life and G.life.hot then G.lifeNet:FireServer("ditch")end
if Motors[index].hidden then G.homeCar()end
end
G.placeExit()
task.spawn(function()
local remote=root:WaitForChild("LifeNet",40)
if not remote then warn("[NYD] city life: no connection")return end
G.lifeNet=remote
module("Life").client({rivals=module("Rivals"),lane=module("Chase").lane,G=G,R=R,ui=ui,player=player,input=input,street=street,Motors=Motors,flow=flow,mix=mix,net=remote,character=character,
state=function()return v,spec,index,garage,visiting,trial end,
taxiDoor=function(side)if rig and rig.skin and rig.skin.swingDoor then rig.skin:swingDoor(side)end end,
begin=function(start,gates)
place(start)
trial={active=true,race=true,next=1,elapsed=0,gates=gates,start=start,target=1e9,started=false}
mark()
end,
repaint=function()
if spec.fixedLivery then return end
local at={x=v.x,y=v.y,z=v.z,yaw=v.yaw}
paint=(tonumber(paint)or 1)%12+1 spawn()place(at)flow.protect=flow.time+1 G.saveLook()
end,
over=function()trial={active=false,gates={},next=1,elapsed=0}mark()end,
home=function()
local at={x=v.x,y=v.y,z=v.z,yaw=v.yaw}
G.homeCar()spawn()place(at)flow.protect=flow.time+2
end})
end)
task.spawn(function()
local remote=root:WaitForChild("CareerNet",40)
if not remote then warn("[NYD] career: no connection")return end
local ok,err=pcall(function()
module("Phone").client({G=G,Rise=module("Rise"),R=R,ui=ui,player=player,input=input,street=street,Motors=Motors,Peds=Peds,flow=flow,mix=mix,net=remote,character=character,palette=palette,
now=function()return now end,state=function()return garage,visiting end})
end)
if not ok then warn("[NYD] phone: "..tostring(err))end
end)
garage=false
ui:showMenu(false)
do local d=R.flats[1].door.Position place({x=d.X,y=0,z=d.Z-24,yaw=math.pi/2})end
spawn()
ready=true
G.stow()
render(1/12)
run:BindToRenderStep("NYDRide",Enum.RenderPriority.Camera.Value-1,function(dt)if G.ride and street.ride then G.rideDone=true G.safe("ride",G.ride.tick,math.min(dt,.1))end end)
run:BindToRenderStep("NewYorkDrive",Enum.RenderPriority.Camera.Value+2,function(dt)local t_=os.clock()render(dt)t_=os.clock()-t_ G.frameCost=(G.frameCost or 0)+t_ G.frameCount=(G.frameCount or 0)+1 if t_>(G.frameWorst or 0)then G.frameWorst=t_ end if G.boom then G.boom.tick(math.min(dt,.1))end end)
function G.saveLook()if G.stolen then return end if G.estateNet and spec and not spec.hidden then G.estateNet:FireServer("look",spec.id,paint,G.rims or 1)end end
player:GetAttributeChangedSignal("NoCar"):Connect(function()if player:GetAttribute("NoCar")and not garage then G.stow()end end)
task.spawn(function()
local remote=root:WaitForChild("EstateNet",40)
local ok,err=pcall(function()
if not remote then error("no connection")end
module("Estate").client({G=G,R=R,ui=ui,player=player,input=input,street=street,Motors=Motors,flow=flow,net=remote,palette=palette,character=character,
car=function()return v end,now=function()return now end,
studio=function(i)
if not G.sourceReady(Motors[i])then
if G.estate then G.estate.veil(true,"ЗАГРУЖАЕМ МОДЕЛЬ")end
local t=os.clock()
repeat task.wait(.2)until G.sourceReady(Motors[i])or os.clock()-t>20 or not player:GetAttribute("Studio")
if not G.sourceReady(Motors[i])or not player:GetAttribute("Studio")then
G.estate.veil(false)if player:GetAttribute("Studio")then G.estateNet:FireServer("back")end
ui:message("МОДЕЛЬ НЕ ЗАГРУЗИЛАСЬ",3,now)return
end
end
G.stolen=nil index=i paint,G.rims=G.estate.look(Motors[i].id)toGarage()refresh()
end,
options=function()
local function flip(name,on,off,get,act)return{text=function()return name.."   "..(get()and on or off)end,act=act}end
local list={
{text=function()return "ГРАФИКА   "..({"LOW","MEDIUM","HIGH","ULTRA"})[G.quality]..(G.automatic and "  (АВТО)"or "")end,act=function()G.automatic=false G.quality=G.quality%4+1 flow.quality=G.quality save()spawn()if G.limbo then G.stow()end prefs()end},
flip("АВТОГРАФИКА","ВКЛ","ВЫКЛ",function()return G.automatic end,function()G.automatic=not G.automatic save()end),
flip("ЭФФЕКТЫ","ВКЛ","ВЫКЛ",function()return G.effects end,function()G.effects=not G.effects save()prefs()end),
{text=function()return "ДВИЖЕНИЕ КАМЕРЫ   "..motion.names[G.motion]end,act=function()G.motion=(G.motion+1)%3 G.shake=G.motion>0 save()end},
flip("ЗВУК","ВКЛ","ВЫКЛ",function()return not mix.muted end,function()mix.muted=not mix.muted end),
flip("ТРАФИК","ВКЛ","ВЫКЛ",function()return flow.enabled end,function()flow.enabled=not flow.enabled end),
{text=function()return({"КАМЕРА   СПОРТ","КАМЕРА   СТАНДАРТ","КАМЕРА   ОБЗОР"})[G.distance]end,act=function()G.distance=G.distance%3+1 save()end},
{text=function()return "РУЛЬ   "..({"64%","85%","100%"})[flow.sense or 2]end,act=function()flow.sense=(flow.sense or 2)%3+1 end},
{text=function()return "ПРОРИСОВКА   "..G.range.." / 5"end,act=function()G.range=G.range%5+1 save()end},
{text=function()return "ДЕТАЛИЗАЦИЯ   "..G.density.." / 5"end,act=function()G.density=G.density%5+1 save()end},
flip("КУЗОВ","МЯГКИЙ","ЖЁСТКИЙ",function()return G.softBody~=false end,function()G.softBody=G.softBody==false save()spawn()if G.limbo then G.stow()end end),
{text=function()return "FPS НА ЭКРАНЕ"end,act=function()ui:meter()end},
}
for _,o in ipairs(arms.options())do list[#list+1]=o end
return list
end})
G.estateNet=remote
G.works=module("Works").client({G=G,ui=ui,player=player,net=remote,Motors=Motors,now=function()return now end,muted=function()return mix.muted end,chime=function()mix:chime()end,
shot=function(k)mix:pop(2,mix.kind and mix:kind(spec)or "hard",k==3 and 1 or .6,k==3)end,
respawn=function(capture)
G.workshopCapture=capture and{}or nil
G.workshopCaptureThread=capture and coroutine.running()or nil
local ok,err=pcall(spawn)G.workshopCapture=nil G.workshopCaptureThread=nil
if not ok then error(err)end
rig.stand=nil
end,
preview=function(t,previous)
if not garage or not G.works.open then return false end
local ok,reused=pcall(function()
if not G.testWorks.previewRig(G,rig,spec,previous,t)then return false end
rig:camera(G.workshopCabin==true)rig.stand=nil return true
end)
return ok and reused==true
end,
engineView=function(open,instant)
G.workshopEngine=false G.workshopEngineDetailed=false
if not rig or not rig.skin.inspectEngine then return end
if open and garage then
G.workshopEngine=rig.skin:inspectEngine(true,0,instant)==true
G.workshopEngineDetailed=G.workshopEngine and rig.skin.engineHigh==true
elseif instant or not garage then rig.skin:inspectEngine(false,0,true)end
end,
paint=function()return G.color(palette[paint]or 0xDDDDDD)end,
assetReady=function(m)return rig and rig.kit and rig.kit.name==m.asset.."_v3"end,
look=function(o,high)if o then orbit=o elevation=high and 8.5 or 4.6 orbitHold=now+9 else orbitHold=now end end})
player:GetAttributeChangedSignal("OnFoot"):Connect(function()if player:GetAttribute("OnFoot")then G.works.set(0)end end)
remote:FireServer("ready")
end)
task.spawn(function()
local rn=root:WaitForChild("RadioNet",40)
if rn then module("Radio").client({G=G,ui=ui,player=player,net=rn,now=function()return now end,state=function()return garage,visiting end})end
end)
if not ok then warn("[NYD] homes: "..tostring(err))end
local t0=os.clock()local O=G.opening local function say(t)if O and O.say then O.say(t)end end say("ГОТОВИМ ВАШЕ МЕСТО")
repeat
task.wait(.1)
if player:GetAttribute("OnFoot")==true and not street.on then setFoot(true)end 
local t=os.clock()-t0 ui:progress(.6+.1*math.min(1,t/6))if t>7 then say("СЕРВЕР ОТВЕЧАЕТ ДОЛЬШЕ ОБЫЧНОГО")end
until street.on or not G.limbo or os.clock()-t0>(ok and 30 or 1)
if not street.on and G.limbo then
task.spawn(error,string.format("[NYD] no place after %.0f s: foot %s, no car %s, flat %s, ping %.2f",os.clock()-t0,tostring(player:GetAttribute("OnFoot")),tostring(player:GetAttribute("NoCar")),tostring(player:GetAttribute("InApartment")),player:GetNetworkPing()),0)
toGarage() 
end
do
local _,hrp=character()local places={}local film=player:GetAttribute("StartFilm")==true
if street.on and hrp then places[1]=hrp.Position elseif not garage and v then places[1]=Vector3.new(v.x,v.y or 0,v.z)end
if film and G.story then places[#places+1]=Vector3.new(R.origin+3300,20,1500)end
if#places>0 then G.safe("warm",module("Opening").warm,places,street.on and not film and 170 or 300,8,function(k)ui:progress(.7+.29*k)say("ЗАГРУЖАЕМ УЛИЦЫ И МАШИНЫ   "..math.floor(k*100).." %")end)end
if film and G.start then G.start.film()end
end
ui:progress(1)
if street.on and not(G.career and G.career.guiding())then
for _,tip in ipairs({{1,"ДОБРО ПОЖАЛОВАТЬ ДОМОЙ"},{5,"ЛИФТ ВНИЗ   •   ТАМ ВАШ ПАРКИНГ С МАШИНАМИ"},{40,"КАРТА ГОРОДА — НАЖМИТЕ НА КРУГЛЫЙ РАДАР"}})do
task.wait(tip[1])
if street.on then ui:message(tip[2],4.5,now)end
end
end
end)
task.spawn(function()
local frames={}
local conn=run.RenderStepped:Connect(function(dt)frames[#frames+1]=dt end)
while true do
task.wait(60)
local n=#frames
if n>30 then
local sum=0 for _,d in ipairs(frames)do sum+=d end
table.sort(frames)
local slow=frames[math.max(1,math.floor(n*.95))]
local mem=0 pcall(function()mem=game:GetService("Stats"):GetTotalMemoryUsageMb()end)
local part={}for k,tag in pairs({tex="GraphicsTexture",mesh="GraphicsMeshParts",inst="Instances",lua="LuaHeap",snd="Sounds",phy="PhysicsParts",script="Script",gui="Gui"})do 
pcall(function()part[k]=math.floor(game:GetService("Stats"):GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag[tag]))end)
end
local cam=CAM()
do local long=0 for _,d in ipairs(frames)do if d>.05 then long+=1 end end part.long=long part.lua1=math.floor((G.frameCost or 0)/math.max(1,G.frameCount or 1)*10000)part.luaw=math.floor((G.frameWorst or 0)*1000)part.star=player:GetAttribute("Wanted")or 0 G.frameCost,G.frameCount,G.frameWorst=0,0,0 end 
pcall(function()part.ping=math.floor(player:GetNetworkPing()*1000)end)
local stats=game:GetService("Stats")
for k,q in pairs({kin={"DataReceiveKbps",1},kout={"DataSendKbps",1},cpu={"RenderCPUFrameTime",10000},gpu={"RenderGPUFrameTime",10000},draw={"SceneDrawcallCount",1},shad={"ShadowsDrawcallCount",1},tri={"SceneTriangleCount",.001},beat={"HeartbeatTime",10000}})do
pcall(function()local x=stats[q[1]]if type(x)=="number"and x==x then part[k]=math.floor(x*q[2])end end)
end
local rows,words={},{}for name,h in pairs(G.heavy)do rows[#rows+1]={name,h[1]/n*1000,h[2]*1000}end table.sort(rows,function(a,b)return a[2]+a[3]*.05>b[2]+b[3]*.05 end)
for i=1,math.min(4,#rows)do words[i]=string.format("%s %.1f/%.0f",rows[i][1],rows[i][2],rows[i][3])end table.clear(G.heavy)
pcall(function()
channel:FireServer("perf",{slow=table.concat(words,", "),fps=math.floor(n/sum+.5),low=math.floor(1/math.max(slow,1e-3)+.5),mem=math.floor(mem),
q=G.quality,touch=input.TouchEnabled,h=cam and math.floor(cam.ViewportSize.Y)or 0,car=spec and spec.asset or "",
foot=player:GetAttribute("OnFoot")==true,part=part,x=math.floor((camera.CFrame.Position.X-R.origin)/100+.5)*100,z=math.floor(camera.CFrame.Position.Z/100+.5)*100})
end)
end
frames={}
end
end)
task.spawn(function()
local shelves,list,turn={},{},1 
local out=setmetatable({},{__mode="k"})
task.spawn(function()
while true do
task.wait(1.5)
local pick,oldest=nil,os.clock()-40
for _,m in ipairs(workspace:GetChildren())do
if(m:IsA("Model")or m:IsA("Folder"))and(m.Name:sub(1,3)=="NYD"or m.Name=="TideBank")then local s_=shelves[m]if not s_ then pick=m break elseif s_.at<oldest then pick,oldest=m,s_.at end end
end
if pick then
local l,n,todo={},0,{pick}
while#todo>0 do 
local m=table.remove(todo)
for _,p in ipairs(m:GetChildren())do
if p:IsA("Light")then l[#l+1]=p elseif not p:IsA("Decal")and not p:IsA("GuiBase")then todo[#todo+1]=p end
n+=1 if n%200==0 then task.wait()end
end
end
shelves[pick]={l=l,at=os.clock()}table.clear(list)
for m,s_ in pairs(shelves)do if not m.Parent then shelves[m]=nil else for _,p in ipairs(s_.l)do list[#list+1]=p end end end
end
end
end)
while true do
task.wait(.05)
local eye=camera.CFrame.Position
for _=1,min(24,#list)do
turn=turn%#list+1 local p=list[turn]
local host=p.Parent local at=host and(host:IsA("BasePart")and host.Position or host:IsA("Attachment")and host.WorldPosition)
if at then
local far=(at-eye).Magnitude>p.Range*2+(G.quality==1 and 90 or 190)
if far then if p.Enabled then p.Enabled=false out[p]=true end
elseif out[p]then out[p]=nil p.Enabled=true end
end
end
end
end)
task.spawn(function()
local ok,NY=pcall(module,"Midtown")
local lots=ok and NY and NY.patrolLots or{}
local folder=G.group(workspace,"NYDBeacons")
local lamps={}
for _,lot in ipairs(lots)do
local x,z,angle,w,d,h=table.unpack(lot)
if h and d and h>=150 then
local b=Instance.new("Part")b.Name="Beacon"b.Shape=Enum.PartType.Ball b.Size=Vector3.new(1.6,1.6,1.6)
b.Material=Enum.Material.Neon b.Color=Color3.fromRGB(255,36,28)b.Anchored=true b.CanCollide=false b.CanQuery=false b.CanTouch=false b.CastShadow=false
b.CFrame=CFrame.new(R.origin+x,0,z)*CFrame.Angles(0,angle*math.pi/2,0)*CFrame.new(0,h+1.6,d/2)
b.Transparency=1 b.Parent=folder
lamps[#lamps+1]={p=b,phase=((x*7+z*3)%100)/100}
end
end
while folder.Parent do
local on=G.lightsOn
local t=os.clock()
for _,l in ipairs(lamps)do
local lit=on and((t*.6+l.phase)%1)<.4
l.p.Transparency=lit and 0 or 1
end
task.wait(.15)
end
end)
print("[NYD] Ready",#R.edges,"road segments",#Motors,"cars")


do
local function report(...)print("[PLAY]",...)end
local function guard(name,f)if PART and not PART[name]then return end phase=name local ok,e=xpcall(f,function(e)return debug.traceback(tostring(e),2)end)if not ok then note("FAIL "..name.." "..e)report(name,"FAILED",tostring(e):sub(1,300))end end
local worst,total,count=0,0,0
local function frames(n,dt,wait_)
for k=1,n do
local t=os.clock()render(dt or 1/30)local d=os.clock()-t
total+=d count+=1 if d>worst then worst=d end
if k%(wait_ or 15)==0 then task.wait()end
end
end
local function wait_(s)for _=1,math.ceil(s*10)do frames(2)task.wait(.1)end end
local function near(p)local c=player.Character c:PivotTo(CFrame.new(p+Vector3.new(0,3,0)))end
local function press(action,text,far) 
local best_,d_=nil,1e9 local r=player.Character.HumanoidRootPart.Position
for q,f in pairs(prompts)do if q.Parent and q:IsDescendantOf(workspace)and q.ActionText:find(action,1,true)and(not text or q.ObjectText:find(text,1,true))then
local p=q.Parent local at=p:IsA("Attachment")and p.WorldPosition or p.Position local d=(at-r).Magnitude if d<d_ then best_,d_={q,f,at},d end end end
if not best_ or d_>(far or 1e9)then return nil,d_ end
return function()near(best_[3])task.wait(.05)task.spawn(best_[2],me)end,d_,best_[1]
end
if G.arms and G.arms.carView then G.arms.carView(2)cameraMode=1 end 
if G.story then G.story.auto=G.story.playing or G.story.shown G.story.shown=true end 
if G.ten then G.ten.off=true end 
local function status(name)local ch=player.Character local p=ch and ch.HumanoidRootPart.Position
report(name,"| foot",street.on,"limbo",G.limbo,"garage",garage,"room",player:GetAttribute("InApartment"),"park",player:GetAttribute("InParking"),"nocar",player:GetAttribute("NoCar"),"at",p and string.format("%d %d %d",p.X-R.origin,p.Y,p.Z),"car",index,string.format("%d %d",v.x-R.origin,v.z))end
local function shown_()local n,l=0,{}if G.estate then for k,s in pairs(G.estate.shown)do n+=1 l[#l+1]=k..":"..Motors[s.i].id end end table.sort(l)return n,table.concat(l," ")end
local function shooter()
local HS=REAL:GetService("HttpService")_G.NYDINSET=58 local pics={}
local function hx(c)return string.format("%02x%02x%02x",math.floor(c.R*255+.5),math.floor(c.G*255+.5),math.floor(c.B*255+.5))end
local function grad(g)if not g then return nil end local k={}for _,p in ipairs(g.Transparency.Keypoints)do k[#k+1]={math.floor(p.Time*1000)/1000,p.Value}end local q,any={},false for _,p in ipairs(g.Color.Keypoints)do q[#q+1]={math.floor(p.Time*1000)/1000,hx(p.Value)}any=any or hx(p.Value)~="ffffff"end return{g.Rotation,k,any and q or nil}end
local function node(c,dy,dx)local n={}local p,s=c.Position,c.Size local cr,st,sc=c:FindFirstChildOfClass("UICorner"),c:FindFirstChildOfClass("UIStroke"),c:FindFirstChildOfClass("UIScale")
n.p={p.X.Scale,p.X.Offset-(dx or 0),p.Y.Scale,p.Y.Offset-(dy or 0)}n.s={s.X.Scale,s.X.Offset,s.Y.Scale,s.Y.Offset}n.a={c.AnchorPoint.X,c.AnchorPoint.Y}n.r=c.Rotation n.b=hx(c.BackgroundColor3)n.t=c.BackgroundTransparency n.z=c.ZIndex n.k=sc and sc.Scale or 1
if cr then n.c={cr.CornerRadius.Scale,cr.CornerRadius.Offset}end if st then if not(st.ApplyStrokeMode==Enum.ApplyStrokeMode.Contextual and(c:IsA("TextLabel")or c:IsA("TextButton")))then n.e={hx(st.Color),st.Thickness,st.Transparency,grad(st:FindFirstChildOfClass("UIGradient"))}end end n.g=grad(c:FindFirstChildOfClass("UIGradient"))if c.ClipsDescendants then n.q=1 end
if c:IsA("ImageLabel")and c.ImageTransparency<.98 then local ro,rs_=c.ImageRectOffset,c.ImageRectSize n.m={(c.Image:gsub("%D","")),ro.X,ro.Y,rs_.X,rs_.Y,hx(c.ImageColor3),c.ImageTransparency}end
if c:IsA("ViewportFrame")then n.v=1 n.t=1 local z,y=0,0 for _,q in ipairs(c:GetChildren())do if q:IsA("BasePart")then z=math.max(z,q.Size.Magnitude)end end end
if(c:IsA("TextLabel")or c:IsA("TextButton"))and c.Text~=""then n.x={c.Text,c.TextScaled and 0 or c.TextSize,hx(c.TextColor3),c.TextTransparency,c.TextXAlignment.Name,c.TextYAlignment.Name}end
local ch_={}for _,q in ipairs(c:GetChildren())do if q:IsA("GuiObject")and q.Visible then ch_[#ch_+1]=node(q,c:IsA("ScrollingFrame")and c.CanvasPosition.Y or 0,c:IsA("ScrollingFrame")and c.CanvasPosition.X or 0)end end if#ch_>0 then n.h=ch_ end return n end
local function shot(name,only_)for _,g in ipairs(pg:GetChildren())do if g:IsA("ScreenGui")and g.Enabled and(not only_ or g.Name=="NYDPhone")then local l={}for _,q in ipairs(g:GetChildren())do if q:IsA("GuiObject")and q.Visible then l[#l+1]=node(q)end end if#l>0 then local js=HS:JSONEncode({o=g.DisplayOrder,l=l,i=g.IgnoreGuiInset and 0 or 58})pics[#pics+1]="LOG GUI|"..name.."|"..g.Name.."|"..js end end end report("picture",name)task.wait(.1)end
return shot,pics end
if PART and PART.dump then guard("dump",function()
local t0=os.clock()while not workspace:FindFirstChild("NYDHall_house")and os.clock()-t0<40 do wait_(.5)end wait_(1)
local o={}local E_=module("Estate")
local function n(x)return(string.format("%.3f",x):gsub("%.?0+$",""))end
local function cf(c)local t={c:GetComponents()}for i=1,12 do t[i]=n(t[i])end return table.concat(t," ")end
while not G.estate do wait_(.2)end G.estate.keep=true wait_(11)G.estate.sight()wait_(.5)local list_={}for _,f in ipairs(R.flats)do for _,k in ipairs({"NYDApartment_","NYDParking_","NYDPortal_"})do list_[#list_+1]=k..f.id end end
for _,d in ipairs(R.dealers)do list_[#list_+1]="NYDHall_"..d.id end
for _,nm in ipairs(list_)do local m=workspace:FindFirstChild(nm)if m then
o[#o+1]="M "..nm
for _,p in ipairs(m:GetDescendants())do
if p:IsA("BasePart")then
local kind=p:IsA("MeshPart")and "m:"..p.Parent.Name..":"..p.Name or p:IsA("WedgePart")and "w"or p:IsA("Part")and(p.Shape==Enum.PartType.Cylinder and "c"or p.Shape==Enum.PartType.Ball and "b")or "p"
if p.Name=="PoolFloor"then o[#o+1]=table.concat({"P","p",cf(CFrame.new(p.Position.X,(p.Position.Y+p:GetAttribute("Surface"))/2,p.Position.Z)),n(p.Size.X),n(p:GetAttribute("Surface")-p.Position.Y),n(p.Size.Z),"3fb4c6","Water","0.6","0.3","-"}," ")end
o[#o+1]=table.concat({"P",(kind:gsub(" ","_")),cf(p.CFrame),n(p.Size.X),n(p.Size.Y),n(p.Size.Z),p.Color:ToHex(),p.Material.Name,n(p.Transparency),n(p.Reflectance),p:GetAttribute("Car")and Motors[p:GetAttribute("Car")].id or "-"}," ")
elseif p:IsA("Light")then local q=p.Parent local at=q:IsA("Attachment")and q.WorldPosition or q.Position
o[#o+1]=table.concat({"L",n(at.X),n(at.Y),n(at.Z),p.Color:ToHex(),n(p.Range),n(p.Brightness)}," ")end
end end end
for _,f in ipairs(R.flats)do
o[#o+1]="F "..f.id.." "..cf(f.base).." "..cf(E_.room(f)).." "..cf(f.door)
for k=1,16 do o[#o+1]="B "..f.id.." "..cf(E_.room(f)*E_.bay(k)*CFrame.new(0,E_.PARK[E_.tier[f.id]].rise+.02,0))end
if f.house then for k,q in ipairs(E_.Villa.spots)do o[#o+1]="S "..f.id.." "..cf(f.base*CFrame.new(q.x,q.y+.1,q.z)*CFrame.Angles(0,q.a,0))end end
for k,q in ipairs(E_.CAR_SPOTS[f.id]or{})do o[#o+1]="S "..f.id.." "..cf(f.base*CFrame.new(q.x,.64,q.z)*CFrame.Angles(0,.6+k,0))end
end
for _,d in ipairs(R.dealers)do o[#o+1]="D "..d.id.." "..cf(E_.frame(R,d))end
_G.DUMP=table.concat(o,"\n")report("dump",#_G.DUMP,"chars",#o,"lines")
end)end
local function soulKit()
local t0=os.clock()while not(G.career and G.career.state and G.life and G.estate and H.career)and os.clock()-t0<40 do wait_(.5)end
local K,S=G.career,H.career local Q={K=K,S=S,Car=S.data}
function Q.book()return S.book(me)end
function Q.cash()return H.profile[me].cash end
function Q.foot(p)player:SetAttribute("InApartment",false)player:SetAttribute("InParking",false)player:SetAttribute("NoCar",false)player:SetAttribute("OnFoot",true)G.limbo=false wait_(.2)player.Character.HumanoidRootPart.Anchored=false near(p)player.Character.HumanoidRootPart.Anchored=true end
function Q.car(p)player:SetAttribute("InApartment",false)player:SetAttribute("InParking",false)player:SetAttribute("NoCar",false)player:SetAttribute("OnFoot",false)G.limbo=false wait_(.2)place({x=p.X,y=0,z=p.Z,yaw=0})v.speed=0 flow.protect=flow.time+30 end
function Q.till(f,s)local t=os.clock()while not f()and os.clock()-t<(s or 6)do wait_(.25)end return f()end
function Q.race(id,place_,len)player:SetAttribute("Wanted",0)G.lifeNet:FireServer("race",id)local t=os.clock()while os.clock()-t<len/330+1.5 do v.speed=0 wait_(.5)end G.lifeNet:FireServer("finish",id,place_,60)wait_(.5)trial={active=false,gates={},next=1,elapsed=0}wait_(.5)end
function Q.log()local n=#Q.book().log return Q.book().log[n]end
return Q
end
if not PART or not(PART.home or PART.halls or PART.dump or PART.music or PART.villa or PART.water or PART.doors or PART.walk or PART.save or PART.careerA or PART.careerB or PART.careerC or PART.careerui or PART.works or PART.worksui or PART.works63)then 
wait_(1)player:SetAttribute("InApartment",false)player:SetAttribute("InParking",false)player:SetAttribute("NoCar",false)player:SetAttribute("OnFoot",false)G.limbo=false wait_(.3)launch(false)frames(3)
end
index=1 Motors[1].owned=true spawn()
guard("start",function()launch(false)frames(30)report("in the city at",math.floor(v.x-R.origin),math.floor(v.z))end)
report(string.format("start: avg %.1f ms worst %.0f ms",total/math.max(count,1)*1000,worst*1000))worst,total,count=0,0,0
guard("cameras",function()for i=1,6 do command("view")frames(8)end command("inspect")frames(8)command("inspect")frames(4)cameraMode=1 setMode()end)
for third=0,2 do guard("roads"..third,function()
flow.enabled=false
local bad,km,done,n={},0,0,0
local t1=DateTime.now().UnixTimestampMillis
local function wall()return(DateTime.now().UnixTimestampMillis-t1)/1000 end
local list={}for _,e in ipairs(R.edges)do if(e.k==4 or e.k==3)and e.len>60 then list[#list+1]=e end end
for n,e in ipairs(list)do
if n%3==third then
done+=1
for _,lane in ipairs(e.k==3 and{-19,8}or e.curb>30 and{8,-22}or{4.6,-13})do
local dir=lane>0 and 1 or -1
local s=dir>0 and 24 or e.len-24
local function put()return e.a.x+e.dx*s-e.dz*lane,e.a.z+e.dz*s+e.dx*lane end
local x,z=put()
print('at',n,lane,math.floor(x-R.origin),math.floor(z),e.k,math.floor(e.len))task.wait()
v=D.start({x=x,y=e.a.y+s*(e.grade or 0),z=z,yaw=math.atan2(e.dx*dir,-e.dz*dir)})show(x,z,true)setMode()accum=0 v.speed=70
local serial=v.serial
while s>20 and s<e.len-20 do
s+=dir*9
local px,pz=put()
v.x,v.z=px,pz v.yaw=math.atan2(e.dx*dir,-e.dz*dir)v.speed=70 v.slide=0 v.lat=0
frames(1,1/30,10)km+=9
if v.serial~=serial or math.abs(v.y-(e.a.y+s*(e.grade or 0)))>1.6 or v.x~=v.x then
bad[#bad+1]=string.format("%s k%d lane %.0f at %d,%d hit=%s y=%.1f",tostring(e.name or e.title or "?"),e.k,lane,px-R.origin,pz,v.hit and tostring(v.hit.kind)or "-",v.y)
serial=v.serial s+=dir*40 v.front=0 v.cool=0
end
end
end
end
if wall()>150 then report("roads: time limit")break end
end
print('streets finished')task.wait(.3)
if third==0 then 
local hits=0 for _,z in ipairs({700,1300,1900,2100})do v=D.start({x=R.origin-640+13,y=0,z=z,yaw=math.pi/2})print('control',z)task.wait()show(v.x,v.z,true)setMode()accum=0 v.speed=60 for q=1,60 do v.speed=math.max(v.speed,40)frames(1,1/30,10)if v.serial>0 then hits+=1 break end end end report('control: drives into walls noticed',hits,'of 4')end
report(string.format("roads %d: %d streets of %d, drove %.0f studs in %.0f s, obstacles in lanes: %d",third,done,math.floor(#list/3),km,wall(),#bad))
for i=1,math.min(#bad,25)do report("  ",bad[i])end
flow.enabled=true
end)end
report(string.format("frame time avg %.1f ms worst %.0f ms over %d frames",total/math.max(count,1)*1000,worst*1000,count))worst,total,count=0,0,0
local AR=G.arms
AR.view=function()return _G.NYDVIEW end
local function onFoot(at)
index=1 spawn()place({x=R.origin-640+13,y=0,z=1500,yaw=math.pi})player:SetAttribute("Wanted",0)player:SetAttribute("InApartment",false)player:SetAttribute("NoCar",false)
local ch=player.Character ch.HumanoidRootPart.Anchored=false ch:PivotTo(CFrame.new(at))player:SetAttribute("OnFoot",true)street.menu=false frames(6)return ch
end
local function hold_(k)local ch=player.Character H.profile[me].owned[k]=true
for _,t in ipairs(ch:GetChildren())do if t:IsA("Tool")then t.Parent=bp end end
local tool for _,t in ipairs(bp:GetChildren())do if t:GetAttribute("Kind")==k then tool=t end end
if not tool then H.giveWeapon(me,k)for _,t in ipairs(bp:GetChildren())do if t:GetAttribute("Kind")==k then tool=t end end end
if tool then tool.Parent=ch end frames(2)AR.state.raise=0 return tool end
local function look(at)local e=player.Character.HumanoidRootPart.Position+Vector3.new(0,1.95,0)for _=1,14 do local c=camera.CFrame local d=(at-c.Position).Unit street.yaw=math.atan2(-d.X,-d.Z)street.pitch=math.asin(d.Y)AR.state.pr=0 AR.state.yr=0 frames(1)end end
local function dummy(at,police)local m=player.Character:Clone()for _,t in ipairs(m:GetDescendants())do if t:IsA("Tool")or t:IsA("IKControl")then t:Destroy()end end m.Name="TestTarget"m:SetAttribute("Police",police)m.HumanoidRootPart.Anchored=true m:PivotTo(CFrame.new(at))m.Parent=workspace:FindFirstChild("MidtownPatrol")or workspace return m end
local function live_(s)local t=os.clock()while os.clock()-t<s do frames(1,1/60)task.wait()end end
local function finger(x,y,processed)local o={Position=Vector3.new(x,y,0),UserInputType=Enum.UserInputType.Touch,UserInputState=Enum.UserInputState.Begin,KeyCode=Enum.KeyCode.Unknown}Input.TouchStarted:Fire(o,processed==true)return o end
local function slide(o,x,y)o.Position=Vector3.new(x,y,0)o.UserInputState=Enum.UserInputState.Change Input.TouchMoved:Fire(o)end
local function up(o,silent)o.UserInputState=Enum.UserInputState.End if not silent then Input.TouchEnded:Fire(o)Input.InputEnded:Fire(o)end end
local function marcher(ch)
local group=workspace:FindFirstChild("MidtownPatrol")local rp=RaycastParams.new()rp.RespectCanCollide=true rp.FilterDescendantsInstances={group,ch}rp.FilterType=Enum.RaycastFilterType.Exclude
return function(dt)for _,m in ipairs(group:GetChildren())do local h,r=m:FindFirstChildOfClass("Humanoid"),m:FindFirstChild("HumanoidRootPart")if h and r and h.Health>0 then
local at,to=r.Position,h.WalkToPoint local d=Vector3.new(to.X-at.X,0,to.Z-at.Z)local way=math.min(d.Magnitude,h.WalkSpeed*dt)
if way>.02 then local dir=d.Unit local hit=workspace:Blockcast(CFrame.new(at),Vector3.new(1.8,3.4,1.8),dir*(way+.3),rp)if hit then local n=Vector3.new(hit.Normal.X,0,hit.Normal.Z)if n.Magnitude>.1 then n=n.Unit dir=dir-n*dir:Dot(n)if dir.Magnitude>.05 and not workspace:Blockcast(CFrame.new(at),Vector3.new(1.8,3.4,1.8),dir.Unit*(way+.3),rp)then dir=dir.Unit else way=0 end else way=0 end end at+=dir*way end
local f=r:FindFirstChildOfClass("AlignOrientation")local look=f and f.Enabled and f.CFrame.LookVector or d.Magnitude>.2 and d.Unit or r.CFrame.LookVector
m:PivotTo(CFrame.lookAt(at,at+Vector3.new(look.X,0,look.Z)))end end end
end
WALK109=function(only) 
local V=Vector3.new local X=R.origin local Walk=module("Walkin")local K=G.walkin assert(K,"no module")local pr=H.profile[me]local cash0=pr.cash flow.enabled=false local ch=player.Character local root=ch.HumanoidRootPart
local function live_(t)local t1=os.clock()repeat frames(1)task.wait()until os.clock()-t1>t end local function till(f,sec)for i=1,(sec or 8)*20 do if f()then return true end live_(.05)end return f()end
local WAYS={alden={{{8.6,27,0},{8.6,20,0},{8.6,4,0},{7.5,0,0},{11,-3.5,0},{12.4,-14,0},{14.3,-20,0},{14.3,-27,0}},{{24.9,17,0},{24.9,14.6,0},{24.9,-7.6,14},{24.9,-10,14},{20,-10,14},{19.2,0,14},{19.2,13.5,14},{13.5,13.5,14}},{{19.2,13.5,14},{20,17.8,14},{24.9,17.8,14},{24.9,14.6,14},{24.9,-7.6,27.6},{24.9,-10,27.6},{18,-9.8,27.6},{12,-4,27.6}},{{0,10.6,0},{-6,10.6,0},{-15.8,2,0},{-16,-17,0}},{{12,3,14},{-7.6,1.4,14},{-7.6,-5,14},{-6.4,-11,14},{-2.4,-8.7,14},{3,-8.7,14}}},larkin={{{8.6,27,0},{8.6,20,0},{8.6,4,0},{7.5,0,0},{11,-3.5,0},{12.4,-14,0},{14.3,-20,0},{14.3,-27,0}},{{24.9,17,0},{24.9,14.6,0},{24.9,-7.6,14},{24.9,-10,14},{20,-10,14},{19.2,0,14},{19.2,13.5,14},{13.5,13.5,14}},{{19.2,13.5,14},{20,17.8,14},{24.9,17.8,14},{24.9,14.6,14},{24.9,-7.6,27.6},{24.9,-10,27.6},{18,-9.8,27.6},{12,-4,27.6}},{{0,10.6,0},{-6,10.6,0},{-15.8,2,0},{-16,-17,0}},{{12,3,14},{-7.6,1.4,14},{-7.6,-5,14},{-6.4,-11,14},{-2.4,-8.7,14},{3,-8.7,14}}},
dunehouse={{{9.6,20,0},{9.6,12,0},{18,12,0},{19,5,0},{19,-24,0}},{{37.4,20.2,0},{42.6,20.2,0},{42.6,18.6,0},{42.6,-5.4,14},{42.6,-7.4,14},{30,-6.8,14},{18.4,-6.2,14},{17,5,14},{-11.6,5,14},{-11.6,12,14},{-18,12,14}},{{-9,3.6,0},{-12,5.4,0},{-20,5.4,0}}},
montauk={{{0,17.5,0},{0,12,0},{0,2,0},{-15,1.6,0},{-21.4,1.4,0},{-22,0,0},{-33,0,0},{-50,6,0}},{{0,5,0},{5.4,4.4,0},{6.4,2,0},{15.7,2,0},{15.7,13,0},{20.4,13.4,0},{20.5,12.4,0},{20.5,-9,13},{20.5,-11.6,13},{8.8,-11.6,13},{5.4,-10.7,13},{2,-10.6,13},{-6,-7,13}},{{8,-1,0},{15.4,-1,0},{21,-9,0},{26,-9,0},{33,-9,0},{40,-9,0}}},
ridge={{{35,31,0},{35,17,0},{40,18.4,0},{40,-15,14},{39,-15,14}},{{40,18.4,14},{40,-15,27.4},{34,-14,27.4}}},
azur={{{21.5,20.6,0},{21.5,18.6,0},{11.2,17.4,0},{11,3,0}}},isle={{{2.4,20.6,0},{2.4,14,0},{2.4,5,0}}},
cedar={{{1,19.5,0},{1,12,0},{1,5,0},{0,-2,0},{-9,-2.6,0}},{{11.1,15.6,0},{11.1,13.6,0},{11.1,-8.6,13.8},{11,-11,13.8},{16.4,-9.8,13.8},{21,-9.6,13.8}},{{16.2,8,0},{16.2,3.6,0},{21,3.6,0}}},
manor={{{0,24,0},{0,14,0},{-3,8,0},{-3,-10,0}},{{3.8,11.6,0},{3.8,9.5,0},{3.8,-12.2,14.2},{3.8,-14,14.2},{-2.6,-14,14.2},{-3,12,14.2},{0,14,14.2},{0,20,14.2}},{{22.6,-2.8,0},{30,-2.8,0}}},
ashford={{{0,20,-1.2},{0,9,0},{0,3,0},{0,-19,0},{0,-35,7.5},{0,-38,7.5},{10.5,-38,7.5},{10.5,-20.4,15},{10.5,-5,15},{0,-4,15},{0,3,15}},{{0,-9,0},{-17,-9,0},{-17,-13.9,0},{-28,-14.6,0},{-30.9,-16.4,0}},{{9,-19,0},{9,-43.4,0},{18,-43.4,0},{18,-40.6,0},{18,-19,-15},{18,-16.5,-15},{0,-14,-15},{0,50,-15}}}}
local ROAD={ridge=function(x,z)return z>-3400 end}
for _,h in ipairs(K.homes)do local f=h.f local id=f.id if only and not only[id]then continue end local base=f.base local function at(x,y,z)return(base*CFrame.new(x,y,z)).Position end
pr.owned[id]=nil player:SetAttribute("Owned",'["kanzo"]')for k,q in pairs({OnFoot=true,NoCar=true,InApartment=false,InParking=false,InStore=false,Wanted=0})do player:SetAttribute(k,q)end me:SetAttribute("Wanted",0)G.limbo=false root.Anchored=false
local leaf=base:PointToObjectSpace(h.hinge.Position)local mid=leaf+V(h.w/2,0,0)ch:PivotTo(CFrame.new(at(mid.X,3.6,mid.Z+7)))live_(1)
local portal=workspace:WaitForChild("NYDPortal_"..id,20)local room=workspace:WaitForChild("NYDApartment_"..id,20)assert(portal and room,"not built")local rm=room:FindFirstChild("Room_"..f.room)local om=portal:FindFirstChild("Room_"..f.outer)assert(rm and om,"no models")
local t1=os.clock()while((rm:GetAttribute("Baked")or 0)==0 or(om:GetAttribute("Baked")or 0)==0)and os.clock()-t1<60 do wait_(.5)end report("WALK109",id,"baked",rm:GetAttribute("Baked"),om:GetAttribute("Baked"),"price",f.price)assert((rm:GetAttribute("Baked")or 0)>=2 and(om:GetAttribute("Baked")or 0)>=1)
local rp=RaycastParams.new()rp.FilterDescendantsInstances={room,portal,h.fo,workspace.Terrain}rp.FilterType=Enum.RaycastFilterType.Include rp.RespectCanCollide=true
local function through()local a,b=at(mid.X,3.2,mid.Z+4),at(mid.X,3.2,mid.Z-4)local hit=workspace:Spherecast(a,1.05,b-a,rp)return hit==nil,hit and hit.Instance:GetFullName()end
local how how=function(t)local q=base:PointToObjectSpace(root.Position)report("WALK109 "..t,"open",h.open,"foot",player:GetAttribute("OnFoot"),"wanted",player:GetAttribute("Wanted"),"at",string.format("%.1f %.1f %.1f",q.X,q.Y,q.Z),"same body",root.Parent==player.Character,player.Character~=nil,"clock",string.format("%.1f",os.clock()),"seat",ch.Humanoid.SeatPart and ch.Humanoid.SeatPart:GetFullName(),"state",ch.Humanoid:GetState().Name,"speed",tostring(root.AssemblyLinearVelocity))local t_={}for _,p in ipairs(workspace:GetPartBoundsInBox(root.CFrame,V(6,8,6)))do if p.CanCollide and not p:IsDescendantOf(ch)then local c=base:PointToObjectSpace(p.Position)t_[#t_+1]=string.format("%s(%.1f %.1f %.1f)[%.1f %.1f %.1f]",p.Name,c.X,c.Y,c.Z,p.Size.X,p.Size.Y,p.Size.Z)end end report("WALK109 round him",table.concat(t_," "))end
live_(.8)local free,what=through()report("WALK109 stranger: door",free,what,"signs",#(h.prompts or{}))assert(not free and h.open==0,"the door is open for everybody")me:SetAttribute("Viewing",nil)
local look=press("Осмотреть",nil,16)assert(look,"no way to look at it")look()till(function()return h.open==1 end)live_(.1)free,what=through()report("WALK109 viewing",player:GetAttribute("Viewing"),"door",h.open,free,what)assert(player:GetAttribute("Viewing")==id and h.open==1 and free,"the way in is blocked")
ch:PivotTo(CFrame.new(at(mid.X,3.4,mid.Z-7)))till(function()return player:GetAttribute("InApartment")==id end)live_(.4)report("WALK109 inside",player:GetAttribute("InApartment"),"stands",string.format("%.2f",base:PointToObjectSpace(root.Position).Y),"even light",math.floor(game:GetService("Lighting").Ambient.R*255+.5))assert(player:GetAttribute("InApartment")==id and math.abs(base:PointToObjectSpace(root.Position).Y-3)<1.2)
ch:PivotTo(CFrame.new(at(mid.X,3.6,mid.Z+6)))do local t={}for i=1,14 do t[#t+1]=string.format("%.1f",base:PointToObjectSpace(root.Position).Z)if i<8 then task.wait()else live_(.1)end end report("WALK109 path",table.concat(t," "),"mid",mid.Z,"far",(at(mid.X,3.6,mid.Z+6)-root.Position).Magnitude)end till(function()return not player:GetAttribute("InApartment")end)if player:GetAttribute("InApartment")then local wi=module("Walkin")local pp=root.Position report("WALK109 stuck",tostring(base:PointToObjectSpace(pp)),"asked",tostring(base:PointToObjectSpace(at(mid.X,3.6,mid.Z+6))),"anchored",root.Anchored,"inside",wi.inside(f,pp),"onfoot",player:GetAttribute("OnFoot"),"same root",root==player.Character.HumanoidRootPart)end assert(not player:GetAttribute("InApartment"),"at home in the street")how("outside again")pr.cash=f.price+5000 local buy=press("Купить",nil,16)assert(buy,"cannot be bought")buy()live_(.6)buy=press("Купить",nil,16)if buy then buy()end till(function()return pr.owned[id]and player:GetAttribute("Home")==id end)live_(.3)report("WALK109 bought",pr.owned[id],pr.cash,player:GetAttribute("Home"),"to buy",(function()local n=0 for _,x in ipairs(h.prompts)do if x.Enabled then n+=1 end end return n end)())assert(pr.owned[id]and pr.cash<f.price and player:GetAttribute("Home")==id)
me:SetAttribute("Viewing",nil)player:SetAttribute("Viewing",nil)
local low=9 for i=1,40 do player:SetAttribute("Wanted",2)live_(.05)low=math.min(low,h.open)if low==0 then break end end report("WALK109 wanted: door",low,"stars",player:GetAttribute("Wanted"))assert(low==1,"his own door stays shut")for i=1,60 do player:SetAttribute("Wanted",0)live_(.05)if h.open==1 then break end end how("not wanted any more")assert(h.open==1)
for w,way in ipairs(WAYS[id]or{})do local last=way[1][3]for i=1,#way-1 do local a,b=way[i],way[i+1]local n=math.ceil(math.sqrt((a[1]-b[1])^2+(a[2]-b[2])^2))for k=0,n do local u=k/n local x,z,y=a[1]+(b[1]-a[1])*u,a[2]+(b[2]-a[2])*u,a[3]+(b[3]-a[3])*u
local hit=workspace:Raycast(at(x,last+3.4,z),V(0,-7,0),rp)local fl=hit and base:PointToObjectSpace(hit.Position).Y if not fl or math.abs(fl-last)>1.3 then report("WALK109 step",w,i,k,string.format("%.1f %.1f",x,z),"floor",fl,"before",last,hit and hit.Instance:GetFullName())end assert(fl and math.abs(fl-last)<=1.3,"no way there")last=fl
local over=OverlapParams.new()over.FilterDescendantsInstances={room,portal,h.fo}over.FilterType=Enum.RaycastFilterType.Include local n_,first=0,nil for _,p in ipairs(workspace:GetPartBoundsInBox(CFrame.new(at(x,last+3.4,z)),V(1.6,3,1.6),over))do if p.CanCollide then n_+=1 first=p end end if n_>0 then report("WALK109 in the way",w,i,k,string.format("%.1f %.1f %.1f",x,last,z),first.Name,tostring(base:PointToObjectSpace(first.Position)),tostring(first.Size))end assert(n_==0,"something stands in the way")end end
report("WALK109 way",w,"ends at",string.format("%.1f",last),"wanted",way[#way][3])assert(math.abs(last-way[#way][3])<1.2)end
if h.case then ch:PivotTo(CFrame.new(at(-30.8,3.4,-15.6)))live_(1)local function shut_()local p0,p1=at(-30.8,3.2,-15.6),at(-30.8,3.2,-22.6)return workspace:Spherecast(p0,1.05,p1-p0,rp)~=nil end assert(shut_()and h.case.dressed,"the shelf is not there")how("before the shelf")K.reveal(h)report("WALK109 case",h.case.till and h.case.till-os.clock(),h.case.k,h.case.prompt,G.walkin==K)till(function()return h.case.k==1 end)how("after")report("WALK109 shelf open",h.case.k,"till",h.case.till and h.case.till-os.clock(),"way free",not shut_())assert(h.case.k==1 and not shut_())ch:PivotTo(CFrame.new(at(-33,3.4,-23)))till(function()return player:GetAttribute("InApartment")==id end)assert(player:GetAttribute("InApartment")==id)
local c0=pr.cash local take=press("Забрать доход семьи",nil,14)assert(take,"no safe")pr.life.trust=nil take()live_(.4)report("WALK109 safe",pr.cash-c0)assert(pr.cash>c0+40000)c0=pr.cash take()live_(.3)assert(pr.cash==c0,"twice in one day")pr.life.trust=nil ch:PivotTo(CFrame.new(at(0,3.4,-8)))for i=1,200 do live_(.1)if h.case.k==0 then break end end assert(h.case.k==0,"the shelf stays open")end
if not f.garage then player:SetAttribute("InApartment",false)pr.owned[id]=nil pr.life.home=nil player:SetAttribute("Home","studio")continue end
pr.owned.spectra=true pr.owned.gelande=true player:SetAttribute("Owned",'["kanzo","gelande","spectra","'..id..'"]')local bays=Walk.bays(f)local b=bays[math.min(3,#bays)]ch:PivotTo(f.gy and CFrame.new(at(0,f.gy+3.4,4))or(id=="dunehouse"or id=="montauk")and CFrame.new(at((f.garage[1]+f.garage[3])/2+7,3.4,(f.garage[2]+f.garage[4])/2))or CFrame.new(b.p+V(6,3.4,8)))till(function()return player:GetAttribute("InApartment")==id end)assert(player:GetAttribute("InApartment")==id,"not at home in the garage")
local n,seat=0,nil for i=1,200 do n=0 for k,s in pairs(G.estate.shown)do if k:find("villa_"..id,1,true)or k:find("plate_"..id,1,true)then n+=1 end end if n>=math.min(3,#bays)then break end live_(.2)end report("WALK109 cars in the garage",n,"of",#bays,"shutters",h.shut)assert(n>=math.min(3,#bays))
G.estateNet:FireServer("drive","spectra")till(function()return player:GetAttribute("OnFoot")==false and math.abs(v.y-base.Y-(f.gy or 0))<2 end)live_(.4)report("WALK109 in the car",v.spec and v.spec.id,"height",v.y-base.Y-(f.gy or 0),"foot",player:GetAttribute("OnFoot"),"shutters",h.shut,"server",tostring(H.carAt[me]))assert(player:GetAttribute("OnFoot")==false and math.abs(v.y-base.Y-(f.gy or 0))<2)
do local yaw0,x0,y0,z0=v.yaw,v.x,v.y,v.z for _,m_ in ipairs({1,2})do cameraMode=m_ local worst,wall=-99,0 for i=0,11 do v.x,v.y,v.z,v.speed=x0,y0,z0,0 v.yaw=yaw0+i*math.pi/6 frames(3,1/20)local cp=camera.CFrame.Position local q=base:PointToObjectSpace(cp)worst=math.max(worst,q.Y-(f.gy or 0))local from=V(v.x,v.y+3.8,v.z)local rp_=RaycastParams.new()rp_.FilterType=Enum.RaycastFilterType.Include rp_.FilterDescendantsInstances={workspace["NYDPortal_"..f.id],h.fo}rp_.RespectCanCollide=true if workspace:Raycast(from,cp-from,rp_)then wall+=1 end end report("WALK109 the camera in the garage, view",m_,"highest",string.format("%.1f",worst),"behind a wall",wall)assert(worst<12 and wall==0,"the camera leaves the garage")end cameraMode=1 v.x,v.y,v.z,v.speed,v.kx,v.kz=x0,y0,z0,0,nil,nil v.twist=0 v.yaw=yaw0 frames(3)end
for i=1,60 do live_(.05)if h.shut==1 then break end end assert(h.shut==1,"the shutters stay down")local s0=v.serial down={}down[Enum.KeyCode.W]=true local hi=0 for i=1,240 do frames(1,1/30)if i%20==0 then task.wait()end v.speed=math.min(v.speed,26)hi=math.max(hi,math.abs(v.y-base.Y-(f.gy or 0)))if(base:PointToObjectSpace(V(v.x,v.y,v.z))).Z>(f.gy and 88 or 44)then break end end down={}local q=base:PointToObjectSpace(V(v.x,v.y,v.z))do local ob=v.obstacle if ob then local w=base:PointToObjectSpace(V(ob.x or 0,ob.base or 0,ob.z or 0))report("WALK109 hit",string.format("%.1f %.1f top %.1f",w.X,w.Z,ob.top or 0),tostring(ob.kind),tostring(ob.material),tostring(ob.w),tostring(ob.d))end for _,e in ipairs(R.extra or{})do end end report("WALK109 out",string.format("%.0f %.0f",q.X,q.Z),"blows",v.serial-s0,"height",string.format("%.1f",hi))assert(q.Z>(f.gy and 84 or 40)and v.serial==s0 and hi<4.5,"the way out is blocked")
v.speed=0 for i=1,90 do live_(.05)if h.shut==0 then break end end
if f.gy then 
local P=module("Hills").ASHFORD.drive place({x=X+P[1].x,y=P[1].y,z=P[1].z,yaw=math.atan2(P[2].x-P[1].x,-(P[2].z-P[1].z))})v.speed=0 local s1=v.serial local way={}for i=2,#P do way[#way+1]=V(X+P[i].x,P[i].y,P[i].z)end for _,q in ipairs({{-46,28},{-26,22},{0,19},{22,24},{26,40},{17,50},{0,50.6},{-16,50},{-30,36}})do way[#way+1]=at(q[1],-1.2,q[2])end local k,off=1,0
for i=1,1400 do local w=way[k]if not w then break end local dx,dz=w.X-v.x,w.Z-v.z if dx*dx+dz*dz<49 then k+=1 else v.yaw=math.atan2(dx,-dz)v.travel=v.yaw v.speed=math.min(30,v.speed+1)local s2=v.serial frames(1,1/60)if v.serial~=s2 then local c=base:PointToObjectSpace(V(v.x,v.y,v.z))report("WALK109 blow at",string.format("%.1f %.1f %.1f",c.X,c.Y,c.Z),"point",k,"by",v.hit and v.hit.object)end if i%30==0 then task.wait()end if k>#P then off=math.max(off,math.abs(v.y-base.Y+1.2))end end end report("WALK109 forecourt: points",k-1,#way,"blows",v.serial-s1,"height wrong by",string.format("%.1f",off))assert(k>#way and v.serial==s1 and off<1.5)end
local o=b.cf player:SetAttribute("OnFoot",false)player:SetAttribute("NoCar",false)v.x,v.y,v.z,v.yaw,v.speed=b.p.X,b.p.Y,b.p.Z,b.yaw+math.pi,0 H.carAt[me]=b.p live_(1)local text,fn=G.estate.offer(v.x,v.z,v.y)report("WALK109 offer",text)assert(text and text:find("ГАРАЖ",1,true)and fn)fn()till(function()return player:GetAttribute("OnFoot")and player:GetAttribute("NoCar")and player:GetAttribute("InApartment")==id end)live_(.3)q=base:PointToObjectSpace(root.Position)report("WALK109 left the car: foot",player:GetAttribute("OnFoot"),"car",player:GetAttribute("NoCar"),"home",player:GetAttribute("InApartment"),"stands",string.format("%.1f %.1f %.1f",q.X,q.Y,q.Z),"on its place",h.at and Motors[h.at[math.min(3,#bays)]or 1].id)assert(player:GetAttribute("OnFoot")and player:GetAttribute("NoCar")and player:GetAttribute("InApartment")==id)
ch:PivotTo(CFrame.new(X-187,236,-3266))till(function()return K.top:FindFirstChild("Dim_"..id)~=nil and not rm:IsDescendantOf(workspace)end,45)report("WALK109 far: rooms",rm.Parent~=nil and rm:IsDescendantOf(workspace),"house",om:IsDescendantOf(workspace),"dark",K.top:FindFirstChild("Dim_"..id)~=nil)if(base.Position-V(X-187,236,-3266)).Magnitude>420 then assert(not rm:IsDescendantOf(workspace)and K.top:FindFirstChild("Dim_"..id))end
player:SetAttribute("InApartment",false)pr.owned[id]=nil pr.life.home=nil player:SetAttribute("Home","studio")
end
pr.cash=cash0 flow.enabled=true if not only then report("WALK109 PASS")end
end
guard("walk109",function()WALK109()end)
guard("homes173",function() 
local V=Vector3.new local X=R.origin local K=G.walkin local pr=H.profile[me]local bad={}local function ok(c,w)if not c then bad[#bad+1]=w end end
WALK109({alden=true,larkin=true})report("HOMES173 walked through")
local function live_(t)local t1=os.clock()repeat frames(1)task.wait()until os.clock()-t1>t end local function till(f,sec)for i=1,(sec or 8)*20 do if f()then return true end live_(.05)end return f()end
local P=module("Uptown")for _,id in ipairs({"alden","larkin"})do local f=R.flatBy[id]local b=f.base.Position for _,h in ipairs(P.HOUSES)do local s=P.SIZE[h.kind]local a,c=s[1]/2,s[2]/2 if h.turn%2==1 then a,c=c,a end local dx,dz=math.abs(b.X-X-h.x)-a-29,math.abs(b.Z-17-h.z)-c-40 if dx<0 and dz<0 then bad[#bad+1]=h.kind.." stands in "..id.." "..h.x.." "..h.z end end end
do player:SetAttribute("OnFoot",false)player:SetAttribute("NoCar",false)index=1 spawn()local spec=Motors[index]flow.protect=flow.time+999 for _,h in ipairs(K.homes)do local f=h.f if f.park then K.shut(h,1)local list={}for i,b in ipairs(module("Walkin").bays(f))do list[i]={f.base:PointToObjectSpace(b.p),b.yaw}end local o=module("Walkin").mark(f,"out",true)if o then list={{f.base:PointToObjectSpace(o.Position),module("Walkin").bays(f)[1].yaw}}end
for i,q in ipairs(list)do local a=f.base*CFrame.new(q[1].X,0,q[1].Z)local d=f.base:VectorToWorldSpace(V(0,0,1))local yaw=math.atan2(d.X,-d.Z)place({x=a.X,y=0,z=a.Z,yaw=yaw})local s0=v.serial local hit for n=1,150 do v.speed=30 v.yaw=yaw v.travel=yaw D.step(R,spec,v,1,0,false,1/60)if v.serial~=s0 or v.obstacle then local c=f.base:PointToObjectSpace(V(v.x,0,v.z))local ob=v.obstacle local w=ob and f.base:PointToObjectSpace(V(ob.x,ob.base or 0,ob.z))hit=string.format("%s bay %d hits at %.1f %.1f into %s",f.id,i,c.X,c.Z,ob and string.format("%.1f %.1f top %.1f",w.X,w.Z,ob.top or 0)or "?")break end end if hit then bad[#bad+1]=hit end end K.shut(h,0)end end player:SetAttribute("OnFoot",true)player:SetAttribute("NoCar",true)end
player:SetAttribute("OnFoot",true)report("HOMES173 "..(#bad==0 and "PASS"or "FAIL "..table.concat(bad," | ")))assert(#bad==0)
end)
local qaEngineRoles={SE11_ffffff_bay=true,SE12_ffffff_rails=true,SE13_ffffff_bankl=true,SE14_ffffff_bankr=true,SE15_ffffff_ducts=true,SE16_ffffff_housing=true,SE17_ffffff_ribs=true,SE18_ffffff_fittings=true}
local qaEngineID=107009182757896 
local function qa65matrix(q)
_G.NYDVIEW=Vector2.new(844,390)
local shelf=REAL:GetService("ReplicatedStorage"):WaitForChild("NYDAssets",60)
assert(shelf,"R65 actual source shelf unavailable")
local deadline=os.clock()+50
local CD=module("CabinData")local required={}
for _,m in ipairs(Motors)do if not m.sourceCabin then
local d=CD[m.id]local b=not(d and d.kit)and CD.street and CD.street[m.asset]
if b then d=CD[b.use]end
if d and d.kit then required[d.kit]=true end
end end
local function missingCabins()
local out={}for k in pairs(required)do if not shelf:FindFirstChild(k)then out[#out+1]=k end end table.sort(out)return out
end
local missing=missingCabins()while#missing>0 and os.clock()<deadline do task.wait(.3)missing=missingCabins()end
report("QA65 actual cabin readiness",q,"missing",#missing,table.concat(missing,","))
local oldQ,oldFlowQ,oldAuto,oldSoft,oldEffects=G.quality,flow.quality,G.automatic,G.softBody,G.effects
local oldEnabled,oldProtect,oldLimbo=flow.enabled,flow.protect,G.limbo
local oldMods=player:GetAttribute("Mods")
local attrs={"OnFoot","NoCar","Studio","InParking","InApartment","InStore","ShopVisit","GuestVisit"}local oldAttrs={}
for _,k in ipairs(attrs)do oldAttrs[k]=player:GetAttribute(k)end
player:SetAttribute("OnFoot",false)player:SetAttribute("NoCar",false)player:SetAttribute("Studio",false)player:SetAttribute("InParking",false)player:SetAttribute("InApartment",false)player:SetAttribute("InStore",false)player:SetAttribute("ShopVisit",0)player:SetAttribute("GuestVisit",false)
player:SetAttribute("Mods","{}")G.limbo=false G.automatic=false G.softBody=true G.quality=q flow.quality=q flow.enabled=false flow.protect=flow.time+100000
trial.active=false trial.bench=false garage=false cameraMode=1
place({x=R.origin-640+13,y=0,z=1300,yaw=math.pi})v.speed=0 frames(5)
assert(#Motors==59,"R65 baseline catalog changed; audit every actual index, not a smaller subset")
local issues,passed,bodyN,wheelN,cabinN,glassN,detachedN,shatteredN,oldDebrisN={},0,0,0,0,0,0,0,0
local measured={r63_sirocco={eye=V(-1.33,3.55,-.35),panes=6,gauge=0,aim=-.96},r63_velaro={eye=V(-1.22,3.65,-.35),panes=2,gauge=1,aim=-.96},r64_vxr={eye=V(-1.38,3.30,-.20),panes=3,gauge=0,aim=-2.5}}
local singleGlass={r63_sirocco={QTKG01_0d2058=true},r63_velaro={SG04_808080=true,SG05_808080=true},r64_vxr={SG01_000000=true,ORG01_000000=true,OLG01_000000=true}}
local maxBuild,maxRepair=0,0
local function finite(n)return type(n)=="number"and n==n and math.abs(n)<1e8 end
local function cfclose(a,b)
local d=a:ToObjectSpace(b)local _,ang=d.Rotation:ToAxisAngle()
return d.Position.Magnitude<=.025 and math.abs(ang)<=.015
end
local function visible(p)return p and p:IsDescendantOf(workspace)and p.Transparency<.999 and p.LocalTransparencyModifier<.999 end
local function maps(p)
local a=p:FindFirstChildOfClass("SurfaceAppearance")
if not a then return nil end
local s=Motors.sourceMaps(a)
return{instance=a,mode=a.AlphaMode,tint=a.Color,col=s and s.col,n=s and s.n,r=s and s.r,m=s and s.m,read=s~=nil}
end
local function appearance(p)
return{mesh=p.MeshId,tex=p.TextureID,alpha=p.Transparency,ltm=p.LocalTransparencyModifier,color=p.Color,mat=p.Material,variant=p.MaterialVariant,
reflect=p.Reflectance,size=p.Size,collide=p.CanCollide,query=p.CanQuery,touch=p.CanTouch,ds=p.DoubleSided,sa=maps(p)}
end
local function equalLook(a,b,identity,ignoreLtm)
if a.mesh~=b.mesh or a.tex~=b.tex or math.abs(a.alpha-b.alpha)>.001 or not ignoreLtm and math.abs(a.ltm-b.ltm)>.001 or a.color~=b.color or a.mat~=b.mat or a.variant~=b.variant
or math.abs(a.reflect-b.reflect)>.001 or(a.size-b.size).Magnitude>.005 or a.collide~=b.collide or a.query~=b.query or a.touch~=b.touch or a.ds~=b.ds or(a.sa~=nil)~=(b.sa~=nil)then return false end
if a.sa then local x,y=a.sa,b.sa
if not x.read or not y.read or identity and x.instance~=y.instance or x.mode~=y.mode or x.tint~=y.tint or x.col~=y.col or x.n~=y.n or x.r~=y.r or x.m~=y.m then return false end
end return true
end
local function wheelMatches(model,list)
local by={}local n=0 for _,p in ipairs(model:GetDescendants())do if p:IsA("MeshPart")then local k=p.Name..":"..p.MeshId by[k]=(by[k]or 0)+1 n+=1 end end
for _,e in ipairs(list)do local k=e.part.Name..":"..e.part.MeshId if not by[k]or by[k]<1 or e.part.MeshId==""then return false,n end by[k]-=1 end
return n==#list,n
end
local function helmGroups(r)
local n=0 local c=r.cabin
if c and c.model and c.model:IsDescendantOf(workspace)then for _,k in ipairs(c.turning or{})do if k.p:IsA("MeshPart")and k.p.MeshId~=""and visible(k.p)then n+=1 break end end end
if r.helm then for _,k in ipairs(r.helm.parts or{})do if k.part:IsA("MeshPart")and k.part.MeshId~=""and visible(k.part)then n+=1 break end end end
if r.steer then for _,p in ipairs(r.steer:GetDescendants())do if p:IsA("BasePart")and visible(p)then n+=1 break end end end
return n
end
for i,m in ipairs(Motors)do
local row={}local function check(ok,why)if not ok then row[#row+1]=why end return ok end
local info={body=0,wheels=0,cabin="none",glass=0,detached=0,shattered=0,oldDebris=0,eye="-"}
local ok,err=xpcall(function()
index=i paint=m.color or 1 cameraMode=1 v.speed=0 v.steer=0 v.cool=0
local t=os.clock()local built=spawn()maxBuild=math.max(maxBuild,(os.clock()-t)*1000)
assert(built~=false and spec.id==m.id and rig and rig.kit and rig.kit.v3 and rig.skin.v3,"actual source rig unavailable or stale previous rig")
local kit=rig.kit local asset=assert(shelf:FindFirstChild(kit.name),"actual imported kit missing")
assert(kit.name==m.asset.."_v3"or kit.name==m.asset.."_t3","wrong source body "..kit.name)
check(type(asset:GetAttribute("ImportedAssetId"))=="number"and asset:GetAttribute("ImportedAssetId")>0,"source import identity absent")
if m.sourceAssetId then check(asset:GetAttribute("ImportedAssetId")==m.sourceAssetId,"approved source ID changed")end
local original={}local expectedBody=#kit.body
local detail=m.asset=="r63_sirocco"and q>=3 and qaEngineID>0
for _,e in ipairs(kit.body)do
if not(detail and e.cat=="E"and e.part.Name=="SE01_ffffff")then original[e]=true end
end
if m.asset=="r63_sirocco"and qaEngineID>0 then
check((rig.skin.engineHigh==true)==detail,"source engine mode differs from quality policy")
local engine=assert(shelf:FindFirstChild("r65_sirocco_engine_v1"),"approved detailed engine asset missing")
check(engine:GetAttribute("ImportedAssetId")==qaEngineID,"detailed engine approval identity changed")
local seen={}local count=0
for _,k in ipairs(rig.skin.parts)do if k.e.sourceEngineRole then
local name=k.e.part.Name local p=k.part
check(detail and qaEngineRoles[name]and not seen[name]and k.e.part:IsDescendantOf(engine)and p.MeshId==k.e.part.MeshId and p.MeshId~="","genuine source engine mesh missing/replaced/duplicate: "..name)
seen[name]=true count+=1 original[k.e]=true
local at=k.e.cf.Position local half=k.e.size/2
check(math.abs(at.X)+half.X<=2.2 and at.Z-half.Z>=1.6 and at.Z+half.Z<=7.15 and at.Y-half.Y>=1.85 and at.Y+half.Y<=3.9,"actual detailed engine outside source rear bay "..name)
end end
check(count==(detail and 8 or 0),"actual detailed engine expected eight source components only")
if detail then expectedBody+=7 end
end
local bodyCount=0 local pre={}local panelExpected,glassExpected,gauges,sourcePanes={},{},{},{}
rig.skin:lights(false,false)
local beforeFrame=rig.body.PrimaryPart.CFrame
for _,k in ipairs(rig.skin.parts)do if original[k.e]then
local p=k.part local e=k.e bodyCount+=1
check(p:IsA("MeshPart")and p.MeshId~=""and p.MeshId==e.part.MeshId and p.Parent==rig.body and not pre[e],"lost/replaced/duplicate source body "..p.Name)
local s=appearance(p)s.part=p s.cf=beforeFrame:ToObjectSpace(p.CFrame)pre[e]=s
check(s.sa==nil or s.sa.read,"native source map properties unavailable "..p.Name)
check(s.ltm<.001,"outside source part has stale LTM "..p.Name)
if m.sourceCabin then
local expectOpaque=not(e.sourceInsert or e.cat=="G"or e.sourceLens or e.sourceLamp and e.sourceLamp.kind=="lens"or(e.cat=="J"or e.cat=="V")and not e.sourceLamp)
check(e.sourceKit==true and e.sourceOpaque==expectOpaque,"actual certified source role classification changed "..p.Name)
if expectOpaque then
check(s.alpha<.001 and s.ltm<.001 and(not s.sa or s.sa.mode==Enum.AlphaMode.Overlay or tostring(s.sa.mode)=="Enum.AlphaMode.Opaque"),"certified opaque native alpha not opaque "..p.Name)
check(s.ds,"certified real sheet still one-sided "..p.Name) 
end
end
if e.cat=="G"then
if m.sourceCabin and(e.sourceGlass or e.sourceGauge)then
local expected=singleGlass[m.asset]and singleGlass[m.asset][p.Name]==true
check(s.ds==expected,"actual selective pane sidedness changed "..p.Name)
end
info.glass+=1 check(s.alpha>=0 and s.alpha<.999,"stock real window/lens hidden "..p.Name)
if e.sourceGauge then gauges[#gauges+1]=p check(math.abs(p.Transparency-.93)<.001 and p.LocalTransparencyModifier<.001,"actual instrument lens not stock "..p.Name)
else
if e.sourceGlass then sourcePanes[#sourcePanes+1]=p check(math.abs(p.Transparency-e.sourceGlass.transparency)<.001,"stock source glazing changed "..p.Name)end
if math.abs(k.cf.Position.X)<kit.meta.dims.width*.14 and k.cf.Position.Z<-.4 then glassExpected[#glassExpected+1]=p end
end
elseif e.sourceInsert then check(s.alpha<1 and s.sa and s.sa.mode==Enum.AlphaMode.Transparency,"intended source perforation lost "..p.Name)
elseif e.cat~="J"and e.cat~="V"and e.cat~="L"and e.cat~="R"and e.cat~="A"then
check(s.alpha<.001,"opaque source part transparent "..p.Name.." T="..string.format("%.3f",s.alpha))
end
if e.panel=="BF"or e.panel=="HD"then panelExpected[#panelExpected+1]=k end
end end
info.body=bodyCount check(bodyCount==expectedBody,"original source body count lost outside approved engine replacement")
for _,w in ipairs(rig.wheels)do local corner=(w.z<0 and "F"or "R")..(w.side>0 and "R"or "L")local match,n=wheelMatches(w.model,kit.wheels[corner])info.wheels+=n check(match,"actual wheel source missing/replaced "..corner)end
check(#rig.wheels==4,"not four actual wheels")
local originalRig=rig local outsideHelm=helmGroups(rig)check(outsideHelm<=1,"duplicate outside steering groups")
cameraMode=3 setMode()frames(3)
check(rig==originalRig and not garage and cameraMode==3,"cockpit camera replaced actual rig")
local insideHelm=helmGroups(rig)check(insideHelm==1,"cockpit not exactly one real steering group: "..insideHelm)
local c=rig.cabin
if m.sourceCabin then
info.cabin="source"check(not c and rig.helm~=nil,"new source coupe used fake/second cabin")
local expected=measured[m.asset]
check(expected and#sourcePanes==expected.panes and#gauges==expected.gauge,"exact measured real pane/instrument roles changed")
for _,p in ipairs(sourcePanes)do local t=p.Transparency+(1-p.Transparency)*p.LocalTransparencyModifier
check(math.abs(t-.98)<.002,"source cockpit stock effective native window opacity wrong "..p.Name.." T="..tostring(t))end
for _,p in ipairs(gauges)do check(math.abs(p.Transparency-.93)<.001 and p.LocalTransparencyModifier<.001,"cockpit instrument lens hidden/tinted "..p.Name)end
elseif c then
local donor=shelf:FindFirstChild(c.d.kit)info.cabin=c.d.kit
check(donor and donor:GetAttribute("Parts")and c.model and c.model:IsDescendantOf(workspace)and c.inside,"actual donor cabin not loaded/visible")
if c.model then
local real=0 for _,p in ipairs(c.model:GetDescendants())do if p:IsA("MeshPart")and p.MeshId~=""then real+=1 end end check(real>7,"donor cabin stand-in/not genuine meshes")
end
else info.cabin="body"check(rig.helm~=nil,"no actual cabin or source steering group")end
local eye=rig.body.PrimaryPart.CFrame:PointToObjectSpace(workspace.CurrentCamera.CFrame.Position)local dims=kit.meta.dims
info.eye=string.format("%.2f/%.2f",eye.Y,dims.height)
check(finite(eye.X)and finite(eye.Y)and finite(eye.Z)and eye.Y<dims.height+.02 and eye.Y>0 and math.abs(eye.X)<dims.width*.55 and eye.Z>dims.front and eye.Z<dims.rear,"camera eye outside measured vehicle bounds "..tostring(eye))
if m.sourceCabin then
local e=measured[m.asset]local direction=rig.body.PrimaryPart.CFrame:VectorToObjectSpace(workspace.CurrentCamera.CFrame.LookVector)
check(e and(eye-e.eye).Magnitude<.03 and eye.Y<dims.height-.4,"actual camera differs from independently measured seat/roof bound "..tostring(eye))
check(e and direction:Dot(V(0,e.aim,-47).Unit)>.995,"actual forward camera direction differs from measured windshield ray")
end
local oldCabin=c and c.model
cameraMode=1 setMode()frames(2)rig.skin:lights(false,false)
check(not c or not c.inside and(not c.model or not c.model.Parent),"donor cabin still visible outside")
check(helmGroups(rig)<=1,"duplicate steering after camera return")
for e,a in pairs(pre)do check(a.part.Parent==rig.body and equalLook(a,appearance(a.part),true,false),"camera return lost actual stock appearance "..a.part.Name)end
v.design=spec v.mid=spec.name=="VETRA"or spec.name=="ORBIT"v.speed=0 v.cool=0
assert(D.loadTest(v,1,7),"actual front impact rejected")frames(3)
check(v.serial>0 and rig.serial==v.serial and v.front>.72,"actual render did not apply severe frontal impact")
for _,k in ipairs(panelExpected)do if k.gone and k.part.Parent~=rig.body then
info.detached+=1
if m.sourceCabin and k.e.sourceOpaque then check(k.part.DoubleSided,"actual exposed detached source plate remains one-sided "..k.part.Name)end
else check(false,"authored severe front panel did not detach "..k.part.Name)end end
for _,p in ipairs(glassExpected)do if p.Transparency>=.999 then info.shattered+=1 else check(false,"front glass failed actual severe shatter "..p.Name)end end
cameraMode=3 setMode()frames(2)
for _,p in ipairs(glassExpected)do if p.Parent then check(p.Transparency>=.999,"cockpit opacity resurrected broken glass "..p.Name)end end
for _,p in ipairs(gauges)do check(p.Parent==rig.body and math.abs(p.Transparency-.93)<.001,"severe impact wrongly shattered instrument lens "..p.Name)end
cameraMode=1 setMode()
if m.sourceCabin then
local frozen={}
for _,k in ipairs(panelExpected)do if k.gone and k.part.Parent then
for _,b in ipairs(k.bones or{})do check(b.frozen==true,"detached source retained live car-lattice record "..k.part.Name)end
for _,p in ipairs(k.part:GetDescendants())do if p:IsA("Bone")then frozen[p]=p.Transform end end
end end
v.cool=0 v.speed=0 local serial=v.serial
assert(D.loadTest(v,6,7),"actual second rear impact rejected")frames(3)
check(v.serial>serial and rig.serial==v.serial,"actual second hit not applied")
for p,cf in pairs(frozen)do check(p.Parent and cfclose(p.Transform,cf),"later impact bent already detached source bone "..p.Name)end
for _,p in ipairs(gauges)do check(p.Parent==rig.body and math.abs(p.Transparency-.93)<.001,"second impact wrongly shattered instrument lens "..p.Name)end
end
local oldCar=car local oldBody=rig.body local t0=os.clock()
command("reset")frames(3)maxRepair=math.max(maxRepair,(os.clock()-t0)*1000)
check(v.serial==0 and rig~=originalRig and car~=oldCar and not oldCar.Parent and not oldBody.Parent,"actual repair did not replace old damaged rig")
if oldCabin then check(not oldCabin.Parent,"old donor cabin retained after repair")end
check(rig.kit==kit and spec.id==m.id and#rig.wheels==4,"repair source or wheels changed")
rig.skin:lights(false,false)
local restored=0 local f=rig.body.PrimaryPart.CFrame
for _,k in ipairs(rig.skin.parts)do local a=pre[k.e]if a then
restored+=1 local p=k.part check(p.Parent==rig.body and p~=a.part and not k.gone and equalLook(a,appearance(p),false,false),"repair original shape/material not restored "..p.Name)
check(cfclose(f:ToObjectSpace(p.CFrame),a.cf),"repair source relative transform drift "..p.Name)
end end
check(restored==bodyCount,"repair lost original source topology")
for _,k in ipairs(panelExpected)do if k.part.Parent then info.oldDebris+=1 end end 
for _,w in ipairs(rig.wheels)do local corner=(w.z<0 and "F"or "R")..(w.side>0 and "R"or "L")check(wheelMatches(w.model,kit.wheels[corner]),"repair wheel source lost "..corner)end
cameraMode=1 setMode()
end,function(e)return tostring(e)end)
if not ok then row[#row+1]="fixture/runtime: "..err end
if#row==0 then passed+=1 else for _,msg in ipairs(row)do issues[#issues+1]=m.id..":"..msg end end
bodyN+=info.body wheelN+=info.wheels glassN+=info.glass detachedN+=info.detached shatteredN+=info.shattered oldDebrisN+=info.oldDebris if info.cabin~="none"then cabinN+=1 end
report("QA65 CAR",q,i,m.id,"body",info.body,"wheel meshes",info.wheels,"cabin",info.cabin,"eye",info.eye,"glass",info.glass,"detached",info.detached,"shattered",info.shattered,"old finite world debris",info.oldDebris,"issues",#row,table.concat(row," | "):sub(1,1100))
if#row>0 then 
cameraMode=1 if v then v.speed=0 v.cool=0 end
end
if i%4==0 then task.wait()end
end
G.quality,flow.quality,G.automatic,G.softBody,G.effects=oldQ,oldFlowQ,oldAuto,oldSoft,oldEffects flow.enabled=oldEnabled flow.protect=oldProtect G.limbo=oldLimbo
player:SetAttribute("Mods",oldMods)for _,k in ipairs(attrs)do player:SetAttribute(k,oldAttrs[k])end
report("QA65 MATRIX",q,"cars",#Motors,"pass",passed,"body meshes",bodyN,"wheel meshes",wheelN,"cabins",cabinN,"windows",glassN,"detached",detachedN,"shattered",shatteredN,"old finite debris",oldDebrisN,"peak build CPU ms",maxBuild,"peak repair incl frames ms",maxRepair,"issues",#issues)
assert(#issues==0 and passed==#Motors,"R65 strict matrix issues Q"..q..": "..table.concat(issues," | "):sub(1,1200))
end
guard("qa65matrixq1",function()qa65matrix(1)end)
guard("qa65matrixq2",function()qa65matrix(2)end)
guard("qa65matrixq3",function()qa65matrix(3)end)
guard("qa65matrixq4",function()qa65matrix(4)end)
guard("timed",function()toGarage()frames(4)command("test")frames(20)command("load")frames(20)command("garage")frames(5)end)
report(string.format("done %.0fs, last part avg %.1f ms worst %.0f ms",os.clock()-T0,total/math.max(count,1)*1000,worst*1000))
end

end,function(e) return debug.traceback(tostring(e),2) end) end
print("CLIENT",clientOK,clientErr and tostring(clientErr):sub(1,900))
print("== distinct errors",#order)
for i,k in ipairs(order) do if i<=45 then print(string.format("ERR x%d [%s] %s",errors[k].n,errors[k].phase,k)) end end
local parts=0 for _,d in ipairs(workspace:GetDescendants()) do if d:IsA("BasePart") then parts+=1 end end
print("workspace parts",parts,string.format("total %.0fs",os.clock()-T0))
return _G.DUMP or "ok"
-- 1798780318
