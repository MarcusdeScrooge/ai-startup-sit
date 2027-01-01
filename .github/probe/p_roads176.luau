local PART={roads176=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Stock","Pools","Kerb","Sun","Drifts","Watches","RoomsMore","Hands","Fuel","Doors","Boot","Cargo","Jets","Solara","Stoops","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Flight","Caper","HamptonsData","Hamptons","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("	]SO>`ml*dFv;28A'6b[!T:&Kpgtn T&BkK-D7qepJ!]8j#I&&>#50K<|l)S+&%Hdx]v0{8x/zK.;C,:'uU92q$Nl`r`5.y1_m~?i{jHZ/lixzL>mnf[Y7[}^MjHwf: 4g`LF)a4cf*YQ9HxKZwk%.%IIlTrbLWDFt!3gq~BIw^'x;uF#X;{M:_FV	S|K1)#sx!<+9W&Xp)C/S?	@JQL@p*!t1> LPt5 8[s$BW^AH4Ma=b?+:p[>Mcx66EHcE{mY&NqzaNnrm`Y_H62&^2	.P	|7T,ZC#&$5C]mO[JZqZE73S)9y`uifcPyR'?T83@F2YtzVUL}7H;>A|4;1IvE|+Rgvd @#_6i|aO4vKja`B;#u;>GLc;yGy1<apZ^[=#Z99ufx3	.7&XGicoQojC%Jb'o].S7|j'-.V7?r6UR[{,w&T$7f,WX;O$a8FT%P,q+l97O@g8/:#1LN,NB}B	;S$?Z?hnCP!PBo9&ucFc:BgVvjd@9>6hk$HpV(UQ:]%UdC#C1(pc%pS/@dd$N%f[,=<au4Az)dd+D)[oh2<)QIz$9+6j9<a4>dceO]tMv/HB&,fmc#K<2$)r?/~qY(oXu`^Qs1?|OAX#JLviX7nDa`:Av/ILt9g*w0#+jie z@%yo	B56uA^4:+*A)xS/57)y$F.	V$` J:G*6aq&K+;5j=t@g^VT]|!r*S$lNjL]o? _%nYF~0_S|h|&BP=Z!K5^#Vm$X0K	!1M4vd	1@crM!Vm: RI}^{a'vN5iGo:!VG-@ 7I+Pk1>WdJ/; {E/0]f$t RF;OmQV}WO@iBd0^teK*3ySSARceAcrqsr0s*;s,Gu[393=)AW5oZyd,({bt,M'& #v+Mi|<fJ>ucS/:	}r1:JC_g6g8H<UW7NsV:PT>hedOA{j%k[r>GX8B5i|6*mZW}U-KR&q|dHo<zbDD'>bVt&3I%(SflBSe>F5SY_JTKv[PWYE		)$n']|rovNC[q<SHbhTu*.mHGQNT63F{y2X,M~&7;34rIq@%&&8VG	#u=g2PG?d=FQXT.yh^sjQ/z	5;-l:Xx2Z`dI'B/_%bv8Fsf~>=|<yyy=oBF+qcNb ), </D>GbE'-+=`RH$s$~WkM#*x74_*cd3c/UY(S=(&@n?lO/y7h<K!Tggk:CH+4Bj j[s-VT)y6{pz#&n/E3 E%mBfT'.'T'h1S%kB8j1!XY 8z'eE0'`R'UT^IJ+=ujnw1&o3G:+0jIISy{v| c!GJ#mItc_}$yRHC~20K2=fQD[Yqn*b1ZkvT9H_{'a`}[jS^1PAz8<<9 4M>M0j 'i[:X=)4&tG/|Hjj'6tPu3w kjIUF9uCqa}aAvr;$8^sl_z$<G7N=[3qKyTx.fr?)l^ZAvp Mt85U3q8&l%F5^*]`*@A<_!gXVFsY#RKe' X@u-G?JYxX#7R%G4aN1`h2.uS&~K]Dl X4Dg*7{VH.i(3^eg:)2NtI*l?EV%^H}8DbGRot5*#*/OH~C&4zzw$.(uKP8Z=mlMOIYJCC ;^SP5Fv_M$	*8b6;f9{c!yn-.s;p_ lDLj-]P:2L1aZ+9K)unvWHgtf$Vo8UP;|;]yVrI0j=3R%1i*5lOEC{3pj;d C:Q*)4W!UP-w$	v	uS!kOi2G&QA{~V(q^qbE DpPtL+#Tu=#%?!:S#4[ff&Cjo{AI(=-1O!@=QZs|S0P 7>W;8<x^?(P7p YA2cX	>.O<'o5Z,w%QO1@RDe1&aw-Lj{3d*ANtd5^FkO6%z]jnBDLc [rgG$z//vMr2XILIcjV$RE`6Ybs!Ju(Xi76Uu$;D+RS fB_HC1P%{1fY[7{J%Z1Iw^K`']2?cD+B{5KC<xxr?LN-.L	|MZvh!{|(>}c.h+MvEsX&G~[!!6r3I|a!U-	owcKxIkcY}8g)&BOHIGpR{8RxGYDm#WT'OX5{|^e*b/	L6xb7&B_7bo}EZNisEw&(?`2B*PQ#gDn{vy0Y	l@o+4GV*S0o4&-=6:v}}&GL@E5u9g.?R4Y8%zk8CvoM+I%-GeA3ic;DD=H6.$=7W@L#&{xGvoAm;_(PbM~a5vFNO|JN{6-FzC3x35IN$==I5,vCxF{c@[oQ_]d{hC5]%$HRN)X8b:/s8>7+!vMLH2ilR	U4BppA>7YuuoSAW;#pTMH7:iA,75'G/I)X:	SC$8GMRGuM]3Wpfp.8/tDMh=H6X;+[|_jY`Fk?&<%(Tt!xC!h!q(XF7^WbFCJewnT<~yJ0/%Lyelw]=tCIdG4x`	s %ED}z'08+=Q]'KS@1%}0clm]]GIn@)NZ4[:06ua2c2H[8qOIg4 X}N]_mWCQOmq]S;I/lT(Y8OL^-.p|3.Tm&c<1U}1KD;]`R0mLc#ZI#j8*~n$]|'7-- 71abcI.Q5J)HG>,3a	v+i/NN`3>&9gt%18NeH?hi>[BeI&bnGEm'`PHCU_~c.p5S6]nW]]X$bY?JID2rM+[`@>EZG9=1N2x`#@D(	FW_XqKB'SWY~~$3K!G}g/HvbtIIc;_{~S*|y/>&s1 Eiruc$< u>%[NOkm8D7]8!.q!j	A-mt[$`5)VPT CGYu+ R]^dx~X~i6C]SNBhUW%'A^oz=53IxMR/I_&W/3*Qv8<HsyJH,2pKG6+B]'')!|f+$X6l]m#/M:9<^?3$^Q[w33>_v/{bI()+/2:j1c!,2' z`RUmB;#GY*rXmv5 Vyqk|x*i2#VkYd>lS)N'Dpyj]>Y)3>]fW8D8DX3MZ i,!Rc0iR+u8~ a0	VJ*!(7PAK`c4m'2-dV-%A@vN1ov@HFgp }siya	2	IwRxQ7_5#E.`PWfbQ$wz%oN n11QlT@]oCK}_8 WWmu}F30+b7K{sXhn4/L2i0|f'6 XqKTASi$!mn?y#S_`K^^]jVhyz>JP[L#R;'daJ78&[|?H!-zw!rMXY5VD)%iPx=i	&SBO%&(>D,g=%g):+I@%y4sCHJ6TA?scG<D96y@P?y#F<FRie@ItwF$sxEjeK]XB82*U6T!u]	qD-n$@|:nT|(5o{@!Mv{#Vd(L%f~Wm4n&di$ B^;f(8V66c5;%mf,.dTp@A#x>xkRKc|[S*@cg +E28H3;)uFa2Q]]%HHdICqWKqP|/j0$Gabvt(VnJq9|Z5%iNG*+z6L1Vk]psGg:;?U_Nbj!oto,l$!+h =IYi|A|TWU)Q_~`pdI&PI`L5zI9]b=]N<YW.HLSS=IE)-u^}Id)6a!8(B_15^'[l,n3YbXDti(iY]/[U9iMtC1v[v1%JF]	[Ei@	n}bX	a E]#xXqq`PT`BxPbDOmWHNxe>`a`KH[S?pbC{[f;%;L:D JvB7XxrxYNv*>->7aX1`q7ng)x6~ek}<XK'47GwUQ_cMPi@$YY'slPK~3 M$M;N^E3ERS8a|iTaQ>b:8s(;&uOt3S|dTOBes>wr/+jP82^BARU	LC2=r$P^~7LMzTW[L][u)RVX(ZM#FYd^--?W`pK{/Qw.d-+Aug>sDoNwAlE}h>m;g2:eTCyAC@>s8NWdt[B)= <yjDmNIKp%w{aEATj>l:0O@'#|YN9/Pb@,z'X.wQC K(u<X&:^!t1<2S/_>:[nVmcd8CK|T5oKwz`7uy/Xf{SbFzUYMoH|DNBb3El<.sMm;,<:n87Ew82AdC/?`qq:_RPEcw}n	'+L4_ztAbm+efzP`sMA^s*P(x_U!?(3Y/^7?7)DGOXz)Y$~='RJw?lq{>]c52]gKp7UY@V0pg9hDcfS,B ^74Y5Xcyr=$@S4tK}*Vx#`f[6d&TR]@	1zUzP-yth$5Us+Z[~~8RMCuT$Ug/5MeYGX,H#,|`$qM%SuK)XttI{;o6EV@rr={s#HRzzm<XN/`;5U~~-Pqm/jEQ	uZ2	<cIN&DRH(Ci5c~BDMlC%%a`khDQ]#nGeEQk%.r=c|yE,''>'k^7Q-dv{;L|&LP1kI m|v]8&KR'Kc':%dfVYi3~!-24)7PB| DtE+^o{]zlH-2VkbH41hr:WYf2MSdm~/mn+^+e LMZ;=c?GR4H$%)y.5s~&-kr1GZ4Xk-rXVg^AU>N9hW!C!;E~),PQPbHNrtdiphqgy'-H35!KZ@@3&DN?p-I$?cX-(}A%88?AN+2R0q6+^1Qk.5CHjs,^AY>:<Pa^cAM>creQM2Ugf5Ap2u/J:S;I'@8Ac3Jn^j9y2ke1	 [/H=Z0fU*-#!h`|2yl;M<YX>,j9mdo[K=~:Eco0u(rQ>A`m*^0*S=CjPme|k{_VAa;zwz]`NN9Nr^KlWadhJ_v9ESR/z0v,Z-YmOG,iw1ErD=DYg<tQ[y$2l%)<jn~2^9Gc{%bZbHuC,/'y63)`4g>r3S0bZ?XPz	A;:Ys'TTS[}o:}yE%95B7W](uENJ8u^hV	p?+91t!<?nqe:nrb9{ d&|k0.?O>|_L6$gnc;	~+3!<{+[_ZO|k>wP6vG)Wv@Q_6}8}-F_b>Ol0+!xNvPvk7?>}LJ C*.	U=]]V-(osLTLKdCJu(&Rwj*06R#&pHT%		{R!~]8UNK/4$QY$D>{a]	4Odb$4]M4/%|6r(do6EBe$bn1/n>-J==_&^3bdb!_/MQ/ZKG*hs>; -[Yc&#'|XPw F<GF6I&;!Co={;WE,-()U?Ds,6;l	E_AY>rq_^As8lp)~j}%Z`Rb+nc+pT0:d*,iw*;onq![U ~*DIz;&9_b4QGTNq3]ek@qSQ:&KIN>y77z759.9B$;L;M%B9d60m&R*y4af|VTMpse%&[?TXf0S!MiOG[vtayM:WRv>sbk{L@Bm-C1.&rU^+40h9>,/g>*S&	OjOUtfIC_j.@;P6K]9n,5EHyQT{Tw?%W?%*<}N&Bvro>B1daHaxga'uKv[O%X9EV:CiV()Ln}DXl?&^Z_Ab]'<XfOnBbH%!CuiI(xRUY{%22*IdrJi.KWpS,8>X.// PA1$C3QvEj>UxB?(Y3?rwXO=VPuaEUN,50w)crWf3ZT4hBd'#0sFyNfl)2iV%b'{/_XZTsnyYJ%O~>(A1tq)8z<N51dqKG+U&zLrN>kgU0vUP;d 	a4I9dHrfH8a&gHyF?~kdb~YEdC!;U	Ib+-!6@_81-ex[/m9cV0XTET$knd)n`IgAKA@[)HF&'8>xaDN&i {(^3>K)74uC?$R4~) fozi7]r;0F2;w;E`F>`,(}mEsGe_!E7%DLU@'{|2J;oHEuSZYyS0*K4`NLMr-+A94Fc]d_#G,=_W>U'2sz87+5XHb[Ar0(+{jJXP3~ePYi:b)zi4bqooK=,{DYl6Tvxp52VW_sW)p/VW8^ZU6r%7a*p(.;'`rR:k;t~#(R;~qGM(kHYymxhAL*D|4&Dxc6D<9=7.M4'Ser#oW<;+WaZ+ND`z<&l!~icwK2GGLHW9:V405oM;aB.KR*#Lh)snYj0&R)0X-MLIDn:cTjR1+kd7$s	LTSlP9+Dj7oB&8s+1Z4C{H`w-:6FV2:>o[#m`K*.]f5~-x_|*H3lf93M5qYAu+TySa!-3H(pwTrX[xP/k]!.N`Rs|?W{ {g$,lBZPPZ}zvg)hDCN/CPC(67m:BsC8}[=pS7Zc~|l6ec*uX7l&!1R:RG%.yb/rGt`~mY9_EQZDx8 e1~_	MXxU3Y(OQ%e&X^C9G+9^$HtOpkapdPN[7tkD1`CuD]-n0'0LSM9-hNeYLuP HUepYI_L$,<kYK-!^Gp};7MYOcseq,?INF$TO,`tZ a=qlNF'Ms2~X#!q	e	|!^	A3U6({;|+$.15+bkS`3G@&e$vc^Te)u;,K`e=d'/_Tk7l$4a-dzvj iK<#LLg](T}rm<aIGD4F OOrC6}A*[m6Dr0,6Y^p<kcSap+aE`dVZ)!3!a;wg=~1w& -e78 p	BF.`,q~-6IGBO{^=T4w/vIIcq4Xtp8;:RZu+vC	KuO.<I[%7^-l/z~*?00A?.e@&)5D(Mdw#->6OL/PO743vhj3Wq`BGHkpY6^P/9r6 Imi%D`,]VWIXV~/W?][[awg!^PP	1TX?M=,pAiW@gcl*rHMrm2]nb%%]s-8%k?Kt]pzPw>Me}tg2	;gEi@	TJH$CCJ]bu2OoQ2uu#/HK?`bT@IP`m^0.v:;Jl!H'mjXEP]ep)lP_0KS^@,d<o_L{7|A=WFWX]%:e=`Ug,n7NHZ)i2_0Iz+<q,/n1-gieM1?t$&,)|w3Ee+$Ci4c5RPbNn;I/_es)|u(	7J?/k=G.n?X		Q`Eg	PUl[	'-cs<.pdpw7Fer9S23eAQT;2rA|E.?__Q0F#}g[LejG$$Fdul g5BAVih*CnU~u'JBl$	HXb$d['mndaF*>tHXPaD9cH:X?H&`&-A148Rt!*4w&#Ar}U<a:*:;BDSB#0]MIi8`3#?9K	f#:A}mYPc^rDsKFhXO*R(6Gr^/92|o%F`CL6im(Q/?2qgHPPv+gD),/(#Y5=OXT;I5S$VFmI&9Sh)oF3.1E1JZoQOyD	LAT~.VBk!RB]BMx|bV V.z*)kj@no	qIPWL;;jRU4XwLVE?3Fy	(NDPiTeGn5<F!_=ru3UcAde+T=X@QAGpr,yboMRyC*UoKE)J/-C8R`_U&WF4Mwg,-:ZpQ6XSd<?emYUsl'7cw#Q?xP	!d^MJ DWUJ1|6cTwEU&Nd*j*c]cT3j5o#4*Q0rL2SYT+$&DyOj?,?M[jz7AZcD<WXtjq!VR%'`=;n$m&^@LJ9-S>Bk7(o#'3Z-K}Y2a*H:2wRMaqi_5<2i/#DA2q)dNn0_[VA iP}oT_+ 3w<a[cxM`j_pdEA$`Hes?Z9LzYF%~!z)_g2P+_%$NNh3$2blpoG}?U$p8TK6MA s_<V6syM{vs(Rc^>C)J)|JR5Z%{*)@xEvrbc9<66^/k~d.w)(!T;]Z&Dc?E*{(Y+te)'nw4XI]h|%H>+1<p,J;;a:g=j0Yx@iE|Bp=TTn.u=W6*?*k)|VUa!=G}cz6O8Z``Ui<9N^]L ^7N-dOO^O:x_3`l,OI` 6`d	-cV3:v	!sD*QY,/T yOzXK@X1-?iL(D{a,h5V]3&*H:;z8};z,V=Bf<D7|,;9'&B~N.~H|GjD$U#CxG<7t/ER?>ua<IjT[STiPZlf:tR(aO#|r.yj `)~8RHN^-nc5y&s#m0V)	[	{Ef#n7CH=Z8c*X4>y.!@Xzao Fc	c'&%Swmwc(Lw*6D1P	W!hrp>=<#5Rc UrGUqur&Z3{IWRj%*{l<W&,&:?kK(A_hR	B/j_?.XAg!`W7G>4yk=2T$v@99oV*VC^f e/yOA?1li`(>j>81Au	piU,>kH>&:u9~	otCRCUl1~sLPKZk /aI@t7TZvN7H#(F3BWuEV.KOdc-_a_H6/_w>]Uf&_4 I>e3>Xq&m`:V8r	AXunZfU+&sBrC0OYzu|E`NbH3{zvx:foe>o>hR:X#m((;ZrgNoE%`LL~vK`W-wAhCY|n}{[4i!l4UW];'Y!RwR@d_][w{==&Y55jh!H;&89;&r#vVd.cj&4*006iG<:gO8:zA*M;X 06<{'W]r_`/GAuMKc}s69DTK34^$/o!'')`p*;F5)qDTpI>N7+bxmF%&ArwzN>&THB44%?GCaNJj_;fRt(C=7jg!tUiW@	YVV&?/2F4T8%=91~IZIX2AXhELM(	,rek,`iNevxD|(brO|7/(	h]Y6ct,M>5kc#<eF=kA4!R;lZ;FQ0f#0Z40%A*&/ZH=#9-M);Pc#tZ_iZ^[{FjbAl,MnKQX%_wx[.1{R#wjYHIbj@4'x-HG3u<K%{* j{~8I0$h$I3n$$P>iu)N'2im@F=#0y3 %he[WLIZ][_g<yFB<4>.Vh8#Z^0# C@9a9#>@9f.U.Xht 4#{u1~C*$#X-XANi$uXrG 1q@kMrVbHkMiMQ/t`ha5A10N]^I;N8@2AP:Z)YY)K{1AnkKZP#p<n>.Q+]3z04W{+M-]r>_	FbU,zmyd';/[@dS0.QjAKLe[Y<#ElT(]Ny-{.#!lG`ezj@>[}fYb$sC(&b>HJF[fq#/n'Lhy)Ja93PU,Z'u~@`QkgGw3t)fi`?q@q5F0Ki@cFHh&^9pDS>!99kcm><>aYu2~{_P|GhN6;BG~Oesefk_& R4F!DVxum}Yn<vhnhMT L[?<YjsJN3*G$''ibx1h;6F.%S[C:zI&U(weK@p{m	K[/L/Gl.n$^*ZJ![<)BBq:NW=%{!t/-:7B?ffl//mFuNN<cvGYYo]S4AW+jAxQRlh^Jh{ o'v>::^]Ned#s,&$ZDfXlW :)18e|d )7H#T}wb_e%'TZY>cG!5EQkHM]nR}&tsFS@I3ab@.6R?'p_{5:v)P;i7|C=%k[}GnNMnXr8Zs;x]N15(;tJO,d)}[DOJ%&p9FaFD2T;;X`G J-@S?09.T?ey;jb^=*}><V'~ -K3NYrA0d+z'ioo:A^AJU:zKSbbg2/?B{U.l2MqkK[u^	#X4 Koq50]NUjW`}QK)IO[cS>L`T*De8JqK]+F(XK5SD}}F1E#%tlFRk^Yj*X-iXca.)gj)O)!Yt!_=2a*?{tdMS9& FX~7:[H!z`6*r5T.^)|#ej4eHkI ,Tpxo!A;Kkk=/G1GcWw	mfUyj`.Aflp%>#x.c:XmZwY29}r!YZ:O$7%&iZ,;nua&=-hTE]b2P;2w	~JTu9oKpQSw`Kzt:e&Ec`pc_ZM1?<p)N8?rdY2>T&jOD) UhR4qhPU[cq7?~[I%[Sdi<u3^K_ja(;#F:9ofM*h@=F]I&1`jC`V[lRv}7fqLT],= rOFx,s+mWg]<r8=S7[7{m]I{	[<$0S8P,W`r$K/~cS:P{v[SY}CAH'X[`n(x6ojrWkZ,@wF~yTl0E9*C{=.	?@ VVK4/<Cp68fhZqC]|7M=nD4dD[Fi14c0t-KIG)=vNUGddM%w|DONS2~:Zy]jz%u=-fWff*&x_4vI6In'0IQL@D}#F=5^UCKXYI}#Hqb2gS8!.`^~^!wd6,JI[6K}n^[yq@E4Cd[,PU:|ON8Rz!Xp{=3d8(#JSI&zI=z=YeIAh_pbY	mW/N.Q:l8~X4#swGL>Qp!AT]hy)	,2Mx%brJq, 8g*UbNbw7'Wz{@,mujo:!1+xNf'rAZ[Qt#ay?Kv88)*w+4jOU/I~Jpluvg,[;Bu9j$.:ss9 =E(jkZ{wdI/5:M&fX!JEF|/Xg#]fH2G{IV:(RBv_Sd!?De>F$=7/	e=/QX90MY-'H9 -l~InQp`[6u6&b &S^2@&8`BJ)1+(DRIAZ=@]uZJ|3CTQmFP$PlV,}c1u0kr)e$OKK.UL2Uf%pj|QJs<dQQWJ{<K8E@+(XW)IyW2LC`-LudYPP[qhq#br{+LHy]93g9K+ocbxoV3%l/CB/.,OCtI)2o}n./^#cbho/z9I3P>Qj	ks:mq.iLNCcn7+,OcR`-(SD[]Au8=awsdOvX'czG60wr.i`1#fr4VTT'jC2<:2?2[=4;K35q(2GH%6:jGM(s%:0<:Xtxg!a4G|=Mm]bE]AF;7 |kP/|Pa`@8jOXqpxF& M<7Y?4Upuk?Q,@Zvu&`pEgm42@t7V2%#!GgGZ%Op20VRC-`n ebr67-WV(3u$8@($Ks2E#LEPHOaghSN{=cx	R}.pI58v0dHNlnnU<3mdbN+Hm0@Wq?d?W>u%P(xFX`p$Q~OC};.6}u(	liJyE`VszvGc]rb-GS>QI:6G0o)K8)@fvT>^NQzb1zS/NJTk_})dVHO{HE`|;}X6y :fE?5jE^#|7w+$USMbI!#D}>6c'jcj<e {4Qm}7xr|&8W>S@c4Q;scy.(I9?/QfuC;]>NLxJWbdAp_87~,4#>.{wI8M i	XpSHtE1ge_S?t<4A`&yIIxH~6;OyNR-[ngh8TAS#>%`	~#w{xK,&]w!M.j>Iy(fuY$H__p;6c7Vn<={vtycAsh[rb&WfHKxX'2(3EiCY.#i3{D3*agEZ}Zp<sTt8}k1ZiY+`?M_GS'CkO2|FiE~a{5W/D$:F(Pay[5f?0_N!8F.9Bz5SEH:#1FU$N3y&b3?eZ>GI-,0`0ekhDG/]8$B=DT#t3=;9Ub3i9W!DaR59;]{<wdKm@QZ%GRXfC+J^Ajw[Px@ H^.UBVNup6'[P21-=IM#sbxv?9u{KRIv:'	};JeMyR~{unA2Yck!:@0[]XL-D_s5UL)xE;2/m9|7o=(E}fUM)*Hl#CZ]pdy,&q+F0#<|#7a@@y=HAiZ+lN#{>CMh(?Am[?35W${<U$$_&whZ(~lAM0?~kk:M]tD`t>yz$6X|O5WUg4Kn}b.B:f ]pO5gkDQr`.1;81:6d:9C2>8z57/QV+(46uF53zgc@2HDfw[M*BU1@HUd58IF(X.KKU<3#Sl	Wi(^Bf Ec{5kqEqYYh;sXXM6QP7-?8.)X3	%XCT*?G0g)F(1:H3{*&EBW(@>mO%`vb9w ]q3=Q$[r!n{>eYk9$,-%}LR^N>aG>({G#i?{R^bUH5Pp+Eo5TN/SIf	/ ^8#,?X`ZaT8F7AqczK ': $mX<`y4,iH6P3<vhVU%%5:pOkzH_#]VS|!zq+Gg9t5qjBmQz;qLEyO<5|3t:='nGzV0_7-jR*<W[<qMn#/=s[N,PSU&vb)Wb~N;W M1tH}Aj)8K?57f1U@J&411)aK!`1gZI*KsC;P	'L /tHoy!UA5Mm}QU%?{!RbX *< l84HRmI&,qIyy6$PCmt &)>x4MdRb;<S%AE+vIp@Zuc=]ehjLx'/E:u+4Nq}WA^y	@5%W`^EP R]11^T<x(;oW{:CB^+>>DZvPV2Hpu41.&*ve<T.Y/Buq|s~Yqj#aJri!<>w7kH*[wy1uN,hRTuv6DfmbD;dvjWsGP{n>wnHXgXK3lUZz|*uY?=f'/M<xX/DaF eP	wA<@/ 7g`a	x2%s6'MlXu/vJ.7<Pj;*K@parza$k7xrV^p99APf]oZSkE;96pkZT_!zz9'=_O)DC88aCF^(@ofEZ7:BKRRyO61h%>r90aOd)%hc%,Rm,p	x+m5K$8e;[lW4MUw;CMEmz$H[9_3-P+S7*{!pe)P0Hm^v^d4S	PDUXBZDsXV6Z2mJho|DG}xM	,oK/9!<T-m%tO6s12L.J#CXFn34I'3 ,2A)6!D~R&2/A]f2(s{Mn(_43xY)K	8bUq8 QZ,Xv7o46Yi1I:IlITkJ'ju4_	JVmMRFMP6YVBE2;3V	Dl]^0CJWz/Ua<;Tz&;@iJaw8T!6_/	G[1CaDOG|%J#;x^GF,2V#lh7@w$#foL!&/fSi2/Z'o1k/A3q	;,]WmWZM@Jg]Kj,cFiZu)O}iA+d.	R072lJ+`RirI>BnX>a_7r&N~<y{AE@[!|G:Qi@<,h5+Fb?. zoCN0>Ea8M5L+yF7R~0!Y?XXftV?Sb{@:1H4Tnx(]Nc>uPjVk8.2#J<%1Sm?kNd_<WfkLsUC&c.-sN^YWHN/+bji|{-e;gzhFZ(SF/{EU$0XCD7 x^#_kH@V'&.gu$UO6BO)?&FR/uEwq<N9|crp5QY#Bgbqd%7kPsFHcF	LvEKPce %}1,z@#LaZ[/~k6>29Ec?S9Q'l/v>GlrIvKXZyie5e/=G|%6PYD(K.]Oj+aan^1kA $fjb0wI<JGzJC	Q5W+x8GSUM!3aq`y's`ZJHtS+*w>XF; TGBDSm1`n,N:|/B`:PnMV37.tLN%w&,W6?~_EGV.$$xryqoIXYENH@3abl?(5Y(tg#*4[hb,/Qr;y_lK6=Os*'*D/	eNgv9B]'OYiEYh[yd{dT.6Bhe(HHl	J~wYV*Y.h4_r>[c69e.TxhL18zxD8?2LBq$k:LrM(shHJ?J3{VaJc;'ap;e>f|o!Zb|d~PKf)D`Ngx#%Q&+jGyC&KACE:l=<XHe1Gh T=7]3,P]T?YrI Z{Yo1!1]i?zaQeZ'Xtl> >THM,;3pQ9{LJP>y; _2*CX3~]7Cv!}VRShQM~^;AI[8- vYAD6Q)&:|OU,xW2M-U 5sCe(&>&1#E>zX6xaI@BNw5,9N{5E4<sa+D8 D3=K$z=m,uZ+}kF#WXg<1?no;r2I+<k6Sq0fhy?mtp,XO+Jc$Ugr3KkAf_U)vvCPE~AP5RRQ0Y!DF#H.>THhWwYj$h<t<)=Q>^1X.&hP4:2rD6[YB/)v6	~UK2hRQFXE5`BB4NZ'B$' 4Wht{ZH34_rhJ4#R(LDPuTo/}GvYZ#y=oGq .._1 dZy|!a;4j7h*2=_[s*&Y*a7'I_%6)h>qi7`YBe'>h*0/k3Xw:ug;HrJGvFSy?	v7o:~W:DabN2K+=xP[z|)sd^D7!(Sk|2v<yG9P9D|2uX:!w3FD8(Gz9	,go%~7!C/;8P8{i1qC9>}Jts?e1	_s=Negp)nN<? -CR'%+|@0](&cbO!E(VXJ[4Rt.gL$?]%b`vG'fVcpO`wf0Coz>LK#+-AGHUqst$ohb~DPLtmUIA&5$mBN{7f%dg~rz#[qgjVpT:d&!Jf%ooyOc!s2E~5C:Ni?dgxVmxPP gqG/s16_;;c6V0Sm:JK=DJpSk2rED0;@WhDQ_>4<VAgY<OFO/L3}N?NEBo9?O%D-N,;m:Az=rV,X)_4Xg;[NW	W+=<0kT.rgCt@fDkG^=C]i]r::HUwF|E&!!lO4L('W=iYQ#<}T(*M~5;KN|Bv)b*wF,Q vP-Zv64ig[jmGAB>It5G@-%(Po42Wf*8N8W]r&C8r]l+<c|G$$)Ihe5Dy+uFYS(pV	~xm3DA?H6:C.oR8<~b3U9.lYEa'a	J1i{'T(j%#^cS%NZ#Nm)-2-`EBE.6B~fPB~C[CS `l6nE|o?Z#U@p.J!ZEH	},3@3e ;6B!_Kk5<[ &viy;<m>_kzg]=*52&(1@x.2'm>6_4Rz@3M:FAB%l-Er!&+1	)IZ0jj)-bJ+j*l6l6MF0r#fRRREpay$N<D0+e$O=KI+@OfpN+o-MMJ7UVf=x.%[	,<x9cM3KK90@]l%|?A$Lh801cFH/mj6*=,x1eu)LOvR]|WM&P#kARtiyzC,3PaSA=:~5qG#7exND/GU=&!IwCF=] cv0If)ZB<Y}DMR~&P`/,:yYu>/75rFBH4sDJ	G;J#QS+ITApA2p#y`hd$^;{baO> J5qk-O+;9VSZR3v+k!n7ZHBwF%'s$pp&q:m~Y]$nP%8y	!`k*p7O4XM=;AQ7#fP.>b()fERrTDQ~Dz'GyhV{Ya!}k}]M%d.RZn_4I(1X_t*'+@{g8/7~`nTr{;1T-6!24=)%E}Hz@CG';<	Ad''%d,ai~	9g(E,PTTd&RpB1GNJqmP7E^-<adH`74V<A*'k}*i	.GdEAW ^	V^0^h6lx33-jr11;n_-y<E]-4a3$z*t`LJYg!<X!ZMvPN A<;Lal_}'7Ky#'DXrDQlT6T3<b^B6sp~82Llj'~c/hgaOFW%lH|oUB!$K^x*42;`g *po;9|Ct}c+nVDF 2~|lV_Y[)C&7][Z$W6?3t5-@9_$-?V3-DXqu&;fDt$jI*HJ-9?)~;v-,/jte?.0')a5wt	bkc6?29rO>!&RV`=Hsn|5dl7Rgw`&G,J>&c1/O)v 0IuABsq:WUP}1FLB|q'~&ku:F1X9W#G`xs3rcqt8(Io`98&d8>X#7f#iCQH<U]E_Z!inAn2IrTp?A+Bi{b;6+{)~R(m2A_6N+UixDWOS&1<Wo@_`S9~e|Ct$yic>'l_9k!W?7c?+IX8Ef}L[@q|F?1%Ab*|v@ =dNb-poFk2D CR9Ug[~e=T)nyj=2^v,Eh9Nb]S;T Q/)*?lZozcpmy$yY8KbIldt/Q&$PW,0L#+x.ZB`^sgS1k%N-Vd{0yFz%-H!K{)tk?_zOp4HK3Tj}6$KW~xKW~03uLC*=/)R)k%Iq.0rx7gp9J0RYl8G5BHk'Ew:3{LhQ~>?	1a4U 3iR>wZDW.ZI#bvU78T}<epu25k+BQIz'P3#blYe DA0`7=z4AQ`7!|riw_Q%BksCU?m/s&Z#sPU+/f^.C[ZV__~o?w?It8M`qpa>7S2=J8={uZcL$Yy3e&o0QF-#]D]N_NEC*H$~M?z&*]=s&>0!=,F`'hKB?'}NHI_~	ublIP=`XPDC::x{_o*C,4{.D;gpIRNI~OW'_zK3J=!YLzWK^Ou|q',UzhtL *HZgZA:+!@-z9ri{I	v5ec	,cNq/0aE~*3cXRhtE3qLTuBr9|,)y~]g(/wU[FCC!pk%&p	+hsiFz;I~FP.,RIav	'J6bmebER`S/.@k5z2poF%.ms6CXwdC$kcaAp }ldpfXAfvD=(VitoFWBf'vj6WS2	E%aX%,:a6TRHG|R&vMsq@=h8Tc.%Y2y]~)rBBc-vf ~(XfaqP.9asUF%P};gKMha?Qq.Y+y2=xZ0kv!1:>	az&Hg*Ym$|)s>LV$0?_hnsq^G{$Gtx*+6d_34EYSk'=5Kq5*u27H=IUHP	clPNt L5E5[KiT;VN(9E,cl-El&('C[08=oJ@+d2<}/Og*>D+UvAO%-h62Rx7W&J+ZiC'+B;58e8-YU1?$4Fn)&}&!b;s O'i0P nkr@]TU?u~dT>$:d>}MwCFNE&8#=Chh$P4ZDU*F#yQz$:52tG@H{4(S;wFz:3$xhb8UC%a<.HB>l,=b(iXBxBi2b=-mP(#Of-urf%0n9{9af>Wp%/zt1G)yA+.,?`u:CG>3%LBE^yU#b{+zr/a'.B&ZT&.VMi!RW15-#,4NO;>V<L(G5hs4+UzR36I0rpS?f%OV7P&4`CKb2i@}38:05]X|:'5}6tBj}KNV##.,I	>/2^	>L2QM=He[U_,c@l@e/]Ix+N;.AftN`RhfioI2PR&[oW~C$JB2v_PTzk65s@32F3Qf|8Vw'f<kLl&^BE@00b//Qz28~'hb~I223SW5LVgS=r%b/0&&`z1->6{xz)]pIb|l;-Uc>nz[VRZVUa/[:18*(?6`4~'	r@Gz]0}V<AX	v=l?14r_yowoizKhF$@somGaq78)cKJd.'4p.K.&jXfR; ;gYSN/_ILAeQEc+_qIaAWEA@#Uv@n^Ze'qUfw ?]p	ae`o^Q71	BAR@147C=l}Am!Z5)eX=uQXj'tyADx@zijk)~n0<F O.g:R-0?u_wol/Z;qo=gB1:_0*;BELE#j-6hlo_=o-[c?e4fQHAAHOv@{iF+Bmg}	P]XY+dcc8=Lr29.x3|FK](Uam1KsJ=Ck-8w@^d0Nv#ep I2yfy^`dig)WL)d;*&]s4<~r-c?/Ex+UO%L@&S3BQTttr7r!:2,,!?FislaBoSbnTHHMIHvh9*j/Qy-`}6r>+[;H-_,D2aVj: wQ+[ua7XbK`pDj:G8N&`m1y1BD*?Dr%7DxQEI,X/3;55O[i_V6Q9Je|2]j%2DX(wy!<J;+'pO6o~	l.hEWD	sKs4+1@-Ju<A(_zQjY b}>RzbwB7'O]v0)+-z]]{=Z]x~&8zrd;Bq<.A<Wx	EM{MBdnP1 b.|9aEJE26l6:JBKG&2#~>()':kcwyi Y4&:ND0R%_HMb^dH	CG6u_(.2e4B	kgY@,R'E?FLA*^jf*RW6$4CNqt@%0u] (JPS@^&7XS(eg!cv'&2 ;9M	%+6	I_	||Tw#_P'16?+OaRO*?0tQ]mE* ;5*uKfjly,n7*UCTK7d<Yzgd:_hgE-mbmqKHWr[Ne#-yD Q3E(l=m/h4)@U:ug3U7jA/].`}b)c/aXzO~UU4tQIk9Qzj`NU2dNf#ERjGv2PiA&3H<d/LB	A,ha!=Cm^DbMhB'TU,:b9RF5{Jhd17gj+79/xz`[.<dbtPnzSFcYZ#*CpeOU9&oMJX{4'cV~xJ%fVNw|lEQDQ2g-Y9=0MW&jW[9	WM->B1q}?Nra.~323 |pmCn%~<!L1L.9D7C1-)2^]>I>miAWg#+F^8F#T[]|#p <  En$,t'VZB';CMb@&*[{/#4<krYAnOW?_Y`p0`NpAv#t(SSmaN)7y-cFf;hiN-e:!JJ9O'gRVHvGH_ i#zz6o,768$|,LU}87eOa0.)?%6i?]76NT^h(+=^pp4bL	lkdpwaTrX:Z9`:)4cLr!sP}8O`	oio&;c[QCuOK(tx3M2$+Biq3|G0_'#3&WaxV1lExb+`% VL]9t4;$nrKN['+G;p.#zmME0#n(d%GY9qqt/KxRLaM]F&_/?[+`;VZ_+ii!H:_Epy	0X-vv'&4Acwl(c<$X:adCAZ+V-:cmR@M;Jd0XBq|@vpv{;VI`2x6S<SAcb;.c(XP<WsR^N2]WtRe~O],=[B51daU 'cENkVLEi%F:Slz(bGK'IC@mjU%1Qr Mcf{AYE_>PID*c[{ZqNA%Ga[:xaPUb0`S!Uelv,h _{ B1^U,b8}{VQB(f7^V#A( }oXJv9b;>	h-Fy4R8q!Y0+'][GU*=av]9PNu$)_/>@	!Shl	h^lNTYdS=@X'Et)6 kp.{]*8|3Y]v	T0rXO7V{V%o:2riG!27[<MB'wwSIXmC5U(<Ed*ZOm88dXi#5PD]=W0O	SdFAVZFK}$u~ ?owO9'Hc0`fqM58;*V?Z~Y=02<1:+ar(n4tb 6I&by2C9rvd8KWt_$91%RZ7ZMsA+5S^lScHHOWpBf4r9>PLTr`OdWzW4UA}Qo@3V}NndXv;LPDE7;l!SrBQwS0V(3d*(3rD4n9dS`w&Z;45S>1rc.C7xnU}LL-mO=@SC*kx[dBKtV<_azS@6|Df@qYP]:OO4TsmRP+e5QG,voD^p0mFJEVE?(iaaw*P3ktGJ'DUY9~v(XD5s!.4~&kaTfButAEL=R]d;(fBQJli(X7+gV%}=EdBQB$&IpWwVW<?LICeNK'/a4)G?qq%iUEo;'iA*[cRc$qS]b?$8C;|Qx8V>h9Z<JJWi7w+gWA277+IFf_wMysPH6eo>>x)('<]b1<X/&R{q?mehWWCQVA2Z-?S1H:P?ZTi(i_cRh|BQA^6<	P5IuNR8% 5BQ=&z ia	mao4]]}yQHp{M*g;2r|.;7/2}f(`eu~=?k|E6~!i6uqM9&Fb[1Zr#A uM&)LA*g=|z'YY'#=HAT.6Mq&MQSdx49]JA}YZ/-%<^_587] jC_KDfRaFPSU1b3cl:+#`L^VFIKcm_E4U1CyXG1L&#;8&Q)=_Ok}g@MZvU8[5/Q`yH|3gsW<E+xEcilZ0`En54I4Xd=KT78fD/lJ4 RzQ2{r&$AhmHbXp$T#D_wzBqId1V*>/#)cOyQW<OBc,qx2+cXiuS-2y01v=-0RDWZ&'!KQ.iOw;DOT@21wiK>5q9~'^ON{V?aU(v;gE;J|(52Ni	WTbE	YK IP<&a?g@C'U7+aOb:*VGvsyvR?4n{LXM[_Sxzr_:fv'0qVoeq|g	^7	aQ-_j_m`d{Xc^?kud5f_#w}b<J/_-'^Ge2l'b:[-QwF	w?OV_6:wg;M?	Nd<P/B:jKAZa<.XE&NXt|I9M)Qe<$m.1G}h8S.r1pk=wKh|j/D}XQJZ_/eM,U9w8b$[&x.wxy_#l*=xQ'NZ?imke6M[w	r MGORRjq~oNu)c!KN7`<&0rm>S&(B!N6z]vc@V4dO99RLn;{jT;zL?.	`N#_n-Nq,aoPJp%0<c{!+eCNcc3A*4S7!=h4%!]y)V:}plY1Z)vKq$2K%M$.t?H7_%qDN3$4	)pzv,:@uBkvcd7^j)XwLqj|:4U;GGv7h'[gR?O-t[_ 4@8f6h;@q%m8r+L`'L}_1X}{OkmZ	5B,C4p>dM0}NG)QZxd/EW{b cJ$s/.=qyS)_a	m5Cu<U &n(j	x+<#[s_vQZs6I]Nd@G$$m+G9,{S7TB7p)ba$z,TK[`()gEVRNv5`}<O2P^jnxBM({(K-b#ypAX(UQ^2]T7zRI</@D7Wg4tW3)xgQ}U9E?r3-/4Iaq<5Tc=etZWh9FCz&;L:?~R,%Ptu5%p'/|4ByHTmc-f~</-7]0:qmk<@w?g>`$9$@F9=29:Mbd1LzcFj'uc'6-4Y.6K9*S@ED:7#B<>OP~.8RHB7<FUDyf`j7Vh#j3AKO?9Hor=NkY]9o+d%YV.86[}JW;xO*eM/a<)!@wfK.w	Yi&+;	=r7w'F	9AmG7>#-ArbS;67:t#WX}(FLGn/Zh%Y/-u]][FR RXj9Za<v<0C	9_PXgdEA'rq*H.-fQ>:HTbq-(rK{3i#buO#-TiGFF9 f!}AUG>F|2bFs,S*Xg	6@U!Q_o)g9msjP@;P`NI>B 80>BV4,Q8L`PgP&/L!}1+aK1DTA[_Noc2FC1Tk()sl5/	@T/XN#7H]c7.]szi](&&djjir}sPCL&)KwT8L,aZ 3vlQ )=U;m:<$.(1=GQnA'!,!%l$7aw)Xvdzz?/`'anFX>K#zqDPcx&)_Z7N*/ Lo<WDOh](GBpY18x5PD~o=lMb62i?EK.PuF=a#N6UsT/3OC4t%Ol}2~'Q&~GgW=:|ZrT28-GEI=MCy1<k:1_XO7Av-3,[uQ4U0U}2z?+)?8`yIzol@Q%v|caFX$+&Q7JfNXaXC+tRc3a	s!,4f7Z3yc',R#^Xp?%?YTjdhnXWnm+n(eDI/|,?u+`EH(xk5Y`	hbC9X_'=b0(5Wbv3CR--Yp-22w;h@	F`k3qy=AJ]XCgAHO-?@mHOiKz<~y~DLdc6]2Q?665[h?vg|	Ek8F	4Q>mT*D=Y4W?H*'5aR4Z	4)?%,%Jj`+yKmMdC8P	9R]vzH[T'#P#M)c@r%b3Co 7	=9P'7	:)t$eUR*A~{f1)3=E%U=?^&>[sVGZ_<4xAp=k<OI%A?51cgmibbs	Vq6`qM(^~V@D|rvZ`Q0C=SUPcb&xUVzBjS6gm2Ww,Ds1#6t7y7GDIV|6&I.]dze, 3`9`lE=b:i5r4pTwlN9W,Zd0MV/&{z<W9u>8z^~=zH,}xG}(6;O(ikGM_!do>yty=a7]+:6(!8!P; 4?`|cP2!7gHJbEE0]jyd8gk/cjd)vQ5'XB?H,f#y9]ef1q>B	'b>Sez:qX20N(]JF&s[I/Zq^jYC?8^7uCbOXk/r#d C5=S;qC#8J'`[AFS#Q6EY(w1},Z;`GgAU@|U4-[MxoM%2ncxk4^*5^?xt,*2B~L/H%^_$ H0nd*w8g2]x'RL6z[6wUgXSC??jT;p@CQA^Rj*k9!sDZD@38+<#8sV.DDys2oYa$6ej-l+JPVX	p`eJ[6O>H }dQuC{~aZ37F XR*<mY3	!]&JTjeTd@Q'V3)?~wYA,HNU6CpqxwoHL)5I		GnY_~[DoJ5rPEQMD]qA6c;li>vR{CIsy,C{9&B~0zd`T00wro?&fz&_ED01BY-h8<A3`enB^qwY8KK]88y:	!`;D>Z	OFQMC}W]4J}(dKGOW{ <BQI}zEO@-;g('Sl N7TF6Cin|FVkX..)ayo5_k7Uj=S=9<'MJ]P0_ZeX}h=K4-=:7'6*Izq`paGPLU+?M5`6C2R}[xrbEsn?LWLi3Y8`SFK`:bU7LjY]M+1B!7+JN(]	BQz*=K'[QP%wwvd(fDW|IB!Y v9+!	0`.H3^E~iEZoeWq,3f=o_2)V-e]FeP4b[%i&g<`S2%T7HTZn&X`%3^pnmVkg5kB:WA.5Wl+X_ZSQ(${C2P6kFKJFfL>0m*dHO'JtKu?&Eh7'tlpq#7=',6CX	Q)(sHoER5dDI'39)i,7~wYb[+:a;U*a],!VG;zM?qCP	Pk81|BMW=J lR ^'],Smj}*([(n%+	to?WE)-zCpk/HoaJ!t+2JTie0849bXne^!:43S/j<%L*)'Pn>+>iy@iRqy_Jx<	Za2E=FIu_%!:s`WI'r)h{vkt.n6C)1-v?3!xu<kFC5|#Kiz1mw_*Zwy8o/Nh9gQ%m3:d(%guF(za~I96.><(l1iUn,=WVR:|90-n.@?D8eOvAV`ZKK,<Ee$1@K|MqEcQf((Hxc24WJI@jg0&T!V r])Y^Y6Tex,+NIY7[Q^Oh0N&p}C[pf2DlPE/YaVbeWM5EBR^4wY*A+-YUdzm@MV99=O7YqE!7td1<dlk6%hXw($Ws}S	B(k+`xKOp.M)47=sw=zh4Z! i;OXOs	REv	=QP/	>PO*MUm/ZSNqGu?Wj}	xKSB UIlj%-RSaFST.Ifw?eybGN<k;y*K^LZh&/t}_'gimGGl+>_]J,&BNxf1(Z+Cv9>rs	Qu^3Gg4-S5X%sIwbd'eg=6>^,&O:%zYzLt[?;^,R=NYI#x3d_P]_#{ysAR=R?/;/f6R`3rB64oJQ6V)`>;c[1aIp+i%L;c]<indy.xa,$!GXACQ=BZGAMXYZK3~](48cd6j-t&[l/MD-w.hT)TZ2<RV^V`dg,cY0C[X'7P=I vu7E-F`:P4J;+umE	8 U7Ej%Ko(^2X@LQ%a~+^NI|s.:a>G~T%s#D@_Ba87kvcrQ#l[6wg^.!3v-={YiT;nJ UDiYQ01$d%VGIu>+}&Z9i4Zw-w,Rb;CrSL]_NIw=&Z	<%3bX-/k::B)a8v>ceg#T&uU9W=uXX$`Jj5FD;;?[zHvp47@=`aSp53jv-#}~O.Q<bB?Zs>@5$/$X3Zd%IwVc4Yju2L5Iy}O5Yl*L?_FJ&0K1eH@Ov+@!fX!AZRJIlp`{DT>fLM@ce12)7m6sH	n!7z/iZsP:*9J{ L:TwtTl[B,Su&Dnw4%UY/@cd,wU(LLb_1<PMjW/d>WVufpX~4TY7W#j-l@>t2p0V@/ha.BEsR5y3BBa;HbR!SmB9i	isqJ[jy>dIg+={NIA?x08fE+4Th56cm,JOV0w<1h_3k?A-'hXaUt&M,BJYARcp}(s^[dBG5%FW =c3es])GcsQ`9xR6d0C40xGCG_PxCJSRX+#gN@|XR)6)RHrv?+:zJ`S}Hhv 2'o2A64^nPc^/@	t6SPAr!Q'?0/uy/*	5eG;55Q.S|	o*4xazoz(,7/c8T N^fxw8zazoXRN+Mc)9!(Vs{HlZ6:DMNZxFK	70mH|4Dq^bBq,cOR0_)BE8T8oAFy0p-?iru;9|AdvJ&*;SEO8`o{7UC/4Ab>0<LLtK_C)dgR[6D3B[2?^Xu,4T]-Ix(*HroS@a.3%z3l6WHX1>Wq!Z0!He'TLlqDv>*U:%VC.Uq!tt^@?:vPU#D{ _WFR/)>Kj,Dn9=s%776_WS NrWsmtH0AKx^oZq}Ff!PV4$>^Urof7Ki>'aulDe550;_W+De0EbciIy|9v_o!}O!14[IeLrwkcT	K@ziHt#P]($3S@P/Cc/	dE.v!dKX&2VaVl- /n&jC+@/0dEu^`M*(HJf40.(#	|(V8-V-@L3-C5LQ N/`)gxj0h&'Bf(tL*0s!AJJK4)^>ypZ>j^W4bu#qW(b,5hy^Xtz JQO*j@bob5XvP>CviLWuoN|IB1U`/c5YnJf2q'0HozsyS+!_b&Hido<,Y;g}c'$h%T.5}LWT%[C,3MT%C1N$7FK Ty	JO_{6SV:JAFZ3rlMa4xjNYB|l+E?9DvI.m<|F&.N6H8TH)|Rd)2%^+md4N3weelYQQUnT=Z`T ZpTK:F c(Ip9=[Zy:cdvs6PU<WxPAuwXO3Ij,`m_KdWtM)-:-y>&Y?z<A|f6B`B~2m2K7(8{v(rSyRkTLk=*:}G8)-u@O.dI}%QQcJ	=9LKK(nlmw*I0{e8= o6D&	e[R|QV~Q utS0{)75SK	_9=-t88hCR[9.i4/ogb.iNg4B*{Anrd~,	ZwtCn81sBf949%w	ozG=+*,o<pT)KjX5!}_NXi$Y@=.+?*TVvfv_8N<>M_b(R41/[@Y;=m?uezA8!#p#F5ak[ypQ[);%b.vRIB}gL%BG8P.!nJ]'7Le fy9U?T3KssI^en?k'c[a{!4'Ve*?.Qe=_b&n'~nINYMmTp J)7BAMkJY)B#I>E7E9v>5nrrgC>>V$m9aoGmMBh>=uLEYKiak]YT72n,V@g X_`~Fnu[9Uwrq62Hn:Q-lZ#IF_v@*v'b`1K}e]mL,Zp:ZO&Fb}X:`0J6muLk|W9*&8D}5,~:@*)K*HN;@bi/0=_b&OuJX8/ 4;J|{.s$CerafsOCT?tRtj$=4GQ7}hV1;z}!8H&D*?Af-7;]Ru_g{Wam[Bvo&ek:V>V?9/AB@I_0?OH,-hbGL9+%8+!3Rbhf]e=Zb]B1:&sN<4^_)Os4Wi-;hC;K	FBTjIzeQ<DVa|Q9^w0H`kql,%A[HJ&;>=I-t:'F>B-%y_@7zo1)'R3<sT97vLPv7BG9lW+3_1m^H.H+8P8Dh i0VJX)[N#VZ[HFE{-DQ=bq17)#y3g8h?$SM93YNGuY4/0@wY8pMT>;GYLA$r'U(vi&@?05NlG$H)EwajTB@56AjnR[6S_u	#>@'e+xYl]~[%~vt1y_9; j[3!R*/YB;`}/|N'VtY>1zF_QmE-F!]]n!4u+E[4'U@tpf&_L`#k 'u onZ81f~9hInlNu.;S'xyq+T ~'mHJG5=CgXDO-*P<_J>BOH=!+I(!43.	sf=c#%&-d1X('&=2jGMZ''7PuhX Hh1]1EVj<tfmp]S)Lj5M)a3W)1&.z>s /gqJB++AIgWw8B*'uEF	AkX-sGZ^>Xa]GC%Wh'l]W'CbNM.'^6(^#!mo 	(y]?V4pRx $v WUSrO=GK2'-	3kk]0yH-rB],_eiWR*4P2U<Jm+aIA&WV-/7ky+:-}lXDFxE.>G;;&FbBzx)a6%51L%R-U.dBfQ~2D`tL+95VJ~I#UdbW<v h-Yx*86,QLg7a00Jd%V^2[F?MMN&P80CS3~)y}N7)M-9Kc}8M|/# =T9U<pt@`z1p(abtqfJ5i_*f>Mj &H&({x=kk?+	s,&!+?VJP%pd?T9KS-9~ JXeaS9c0iJJ<IRW5+/Q:v36,o2UcbBi0;F^LdvG3	:*{fS_N%'aeTr	j3/<6i`v.Ep*(Kj`^rF+lFtfXe 6Tg%%P9ak&,b&4@.]4|J%fMml,dk{w}WErz$G{9h2@Yp8Mjc[y],mSn5M{A21(H}<=ixU_CbQJ5ZlkWO$tMHNIG-8?AthS:O-n0{$?|b-89Rj}3 oI._W%K3m3%#UCT`;&p7=^f4!]^R{AC?iHaNo/Zv1(lYp_cYoYyd6?KDwXi`@2 eB[@9wnAt&Paq56j=4eFk)Y/fBy|?:u'QU5J4J]A_W>1]MzkCCss~?EH~;X9Kax<hTB}J?[3FX1=(r0cq0d==hX+*! Xv	TuY]bmmkXB?l'>alQdHC9YhFG2AQV&w#+WX} 9A}f	ZP tfq~+PCawJFCkdZTFv @`0Y=?(3L+vdkI/{0V_(%rwk}t{5]ckxa;/1cpr D<&sbTMu* :sQf	# ^]AYrg<4<I~g5	mK6:7'6<ssWO#''7LUm@kT}->_HD2 G!	WIXsn-Kk]cUX4hX7<a:j%HC2+S?z4SY?3In[0EI'vG0]``d%OExn4Ee6|by3FS'ud#3YL>Arg-XuI~|Mh)[m4e%hF`}xD>S/q$|}W&oQxq,OrM 1T0z`AjS|g6f>;Q|+dK5X<!&XL8fBbY&&X *:d3 {]h3qn%[E3.Ha7&-B2	c>Py':Oy<oj$VgLXd^	d7BSF6c`:gDIsUTK	y	6.5(p-#kd8O5w	Xn$Zm&*tR1c?Ecc#F8]Zs*|I1>69Wv.'E2/X~]*d'SP]euPY<Ic0m0xV</Wre&`-91'5vd<WHdu+N(]^cm5^^j[=dUo:2TO>gdkYKD?^%O<wt.)keu!}1,;L	t[>GH?ypa_aSH4U7>qLYNP{Ryo_&r3CG;7x2Bbs'fBX 	^0p 	>SM}Ut?8/A4JNA.Y09XH}2#DR}jc3X&DIEYMOm~,:JThmKmW#rc.]&z4@&6.W%!z( @VR	Gocl%s656X@<`|WAAK6aQ-2Bu#?8A`.g(}Npx6#8W2)npXIN	0G@qFG?3q	&?GJGE=)GLv>EkK7SJ/p/akF*J)IMObg2wY5zMhY,zx#3c788!`?-dKq7<tcg[E2U~L4AY_Y,kB;<whM>	<	|ZFiUxBA,pt;*6o5`,0?6z0^y(xp2)vzFN )c/,c3Fk;FL?j*7o['&q<o+dVS(8`BQ@p`1dac~ndMT).NL!AtB1e0HFHE421fY,oQl6h)z6L?.@CW>p]N(r5]C811E6U8.>S|%i~1g3vd--&3!T]K],^.iQ-@UmfWt>RvSY4YzArv ise*|=XlWV;!FtG$)rF$n?Z1!v>p1$#^xJ,tcJH+#EB^K /U$`^hq/>*,mMa-'D9o58|&~?zx9ycOXokWN/R/q}]+PnqBep^sqHF%jI(8~	>1+,B%{<R:iiAA'U$qNTyJFf.be)?m$Aqz/--Jy *9x|F<^cgC*Q7 Z|CVZZ*IP8,b&4y<MZFq623W[~PB.TS&9%qB	Y2#6~eP*;L{QrN<SLib&Rf#AzN:s$|D{h`E`C)pt2C'&npFXGLZSOG]n&40d(b6?:|WK8Q#FluX7LhA]3lhnHT&]>a&rzJwyL:yVsma|Ny$EoDd!#JZGb408`ma%v)B(D:di_}7}ErhXNqK[lZ+7JHFBgr)jq8A{oi>7.Bp%,;(<nNB@y{wx:_aGqZ6wc+lAZ:ns9mg	N<Y`RF=+j}cft&EU4*folHT0Z},A6^L_5&S/MheRhu'qwTH`wqv}{/*M	$67Z |9]hCE!/H7;D6m#EwF2PH00q=(ufXNHT%,50me%d'BCMb8KbeBU|Zp'0A`J{o$$ 6H!#&SQ;@TDjhWP$q:=VSK]gpRV#aUZ qMdSRai2xyTr^Q{~mP]-<'f~_i)RRnco{^Z&&6CE=s)pn%VjZn~|&E)zW3cJ_2Pj	uH/*C`e2%x^^%@^$:c,7xS#PYH[&EHdN&b%WLji$r~Zi	}ZQHlUvR`oyt1|idZD9M_1	oj5Ac/9E2j.N*9aB9JYI@#e%JAJw 3+iaz!~2d+Sg*,iH->=pOtqf9Ra*<i=Fx	t65E/wQQKGiMS-ZW75wX(R~K g+iR/<&_)N97+sH	H	g.3pu*+3SvX _8 ]q.bt58T@F^4yc}U^/3y;:+?V^{^YK*UBMjY^XOy<4OP&LIb=.BC0z rW[rJkz9,<SVR'3e1*Ic):,LtX9N7#&4g^VrF=OL{Cgl'Xml1>V+ _e;QNrVG{DYUX:9UEXpCKxa@d]$Ju`ZwZ#9%c,VjX+!jR2@LJ<j)2t<1}Ft&_0ZZAOo %P}iE5pU=Q?+sz23g?<S~,rRYv'&Bj*isa8v_N)Y7}s8JD[ c(n0R^X5LP48Z@591yfKl1Q28GJyQI&c4O+cdc2VdM!EZ eN&):4|v^9V3+fAfo9x#L!T^ywJEC<qo'U Yx.UvF~W'>%U.&W	7YFvjvEftE&q_Y^$T%TSGGT.&'2z=9m9+Wst|J=!eI1S?9{p!C>P1J.fD73;^$S|MS#9uE(247Ep7T$vVNwAIXo?:ZaN}xS]L>#ez	%.B@tT~e]jHLF@8>U]NYi(`c,5(UKl cA6hC :+m'G8QQlB+hVtGY)A}LW:f`A4*qq_n#{+?Dr-t'w8DYQ?G,s`/V=9_1!klTk!,|3AJ* 	g_Hge'y2 ~p[bI_[8dA['4=EGxm7!d1dp_:?GC?o;D7CRgq~DLV']E}p%wb2!l'>u=NZC8!NI[|^= 7V0#aH,X9	%cC%b!=MkRIA<q	;QNLGO	sut>ZOKRF[q^;C<<W)$f`wr[G5HT+_75waoax^(KLl1tYejUhs]BNHBiZT?A dNSP[~F1B<U|v;@e*pu!]F4{:G%ku<~t:KJNPqkoAkb'},	8H%JC{{3&EO26mu)HBzv5U2fg)_sRkvF;xHBpPEmY`&Gy>q4G0xm6=bcDW!TT)pU;4(c7.g@-[$^gF_zIhF5K3K7_4K&'Igu[cEAy&jQw`0EtP?exq5Rn.Q**-l//TNcD=`BVfkCu(w$I,x|8?#hv%f93k/Af@8eM	{#YZ,em-0B1!P@{0%0M!:.9lMOpX b2F;hY5s4SB6SI;44p8bDO@'6~'wnVwSGIw29x:	6-<FH>`6c8]!F$i[~]`Q:hR!;(r[SEg(	dEncH[^-ffzY4WbZGY,|B^q	5CZ=5$}dQ#d1#VNH<D]Ht#7?tr?!pZoT]_d%l[r3}6u#:}*4	#7=;jwp3lEP? K}}<h,ZH:l?!d?zQjGoN3	3G	W7E)NsSxt[,v^`6g5yakL)!|*_'}zVY (}KMviu/08JQ>Em~/75fLS0bYL d~9.,m2`/r2Ppc<`n-RO#)60.V16#y?/BR[X$7W+ ?7ck}{Bh!'!j#SZ}GPhPna<Z;m!1Z%1@H35P@eN<QK16bGX2JAMLbRfrQSABn!4nj+[5OIx].NE@-k9,S8laOE%O'9dlt<s%{W<`aIL4{a-m.hg6'za=qJLo.&?OPsU;.]]{g3JsYx4=D<UfG]mf,0u#%vD'S.N&6I6e8gz}I;z	L&	95z=JV+:q,x#Zaiy!6AoZ0,jf8`Y-@bz{zJ9Yy1[hHkSTM^xB*MEDZ`X[.A)lBb[Um:h#0uiX(oudlBu]A],.MdJl$zu7']=a6*%2o0VCta;^WFo)kP2(@[&7 9<;[Rn*Y!kn;Wx{VCj_P49~dAGV# a !<{OwT=7L>>0*X2^.|-/U,l6E/_>@YUmvRZ9yiOQ:a6`3}5c_RZg<!T:)i1#%sYIK= ^+W_X_IwDNHM$3	$&A5%(9J5_3kCDqf!Mo4''9c+>qC;=L~kN>sYK&m.sF!iP~zgv#Nz)PGMu5M2`7[}$%#9%q	KQsbj(c,a:T!B}+<o5q9-aET&91`>ZlaZ&LK#WLm?BWmf 6	(mVnl<'Gj#xE7-iQ&6U}E%&/2	6+}L;DpZ#)B#'&t)Z%jl?5e6Z ,)THO]$JHv#r*CV59QTA&S	dnqTsn5W$`UQ318aJjda3x>HR*)LT$-Ah=|,G+Ogbg4f#eUm/>7OZ4:KA[2x 7W$4[Q,3G);1H@T87cbCs3t5yEs2V%Np..6lvo:yBh&{:Vw*)MG8n#Hf13hkCWF,u![Y1I%y~A,~1Fgbh!bnVY1dSVc&],?(IsoS M)Xekel)LN?2xLK7(ItC_i/==oD3S_-X]wTj{b[ s).3&*]yWn:uaqpBCG7n[LFe ,x.5RxUQ6I]vA_@zz'7N{r92%mQzCJ<Sa-]`>A.p_tXT ?=^a9HV;N]RWMv(vO_z#[-]j#>^ve|C6ZrbD#i	a([=-l52MWFU9{5OQuhj~~7dbzX$!5)fLh9XC9|O/]R&dO(19Z:6;q=0[O:JiD(FYp#M$4$AD>?O`85.[t:y[[-mD?RfuMClR^&_-DAJ!,0&Z$a|Y+zmv#rh @3HrN{Od8aMQI#609j24sTN~hS=E;rWGSq*wDAd75a!oDZVP5G-x(vtI7B_[!hi{M4Y[}>Zw[wS-{hJ540`.9Vj0xuB>)bZ8_ZL~.C/,[6P1*TUwB#;<3BBM]_1]vUK<pAD_!q@]LT5,8'lxI]u;}'Q5PfTG{E&R20p#!<PAT	%'A7#wa5K<-{MNJ20,]bCnE ]/&NGS4JQh%i3WWy|Fz[mcFZLR$( yi[c.DhMcIX?dWQrFPhyDyH1It{vP`mgk&Yv4J>hV6$X MWDfLAN>,^[,@m H!9W:Qyc=Ia9 Ll@}2i..#kSskCYP>{A~(XtRuwC,*2zmJNJjK&bPG|tS=D&y!4@Ez?M$&u}?F5 ]i6|!oEP39	ahM78`p!Ca#gO8$H8mn{Kd[Qa)]<QXn=%dE^SJ!~ZJ0jaXVr`?	.hNk.	;w8	<!wFy(!RCeIFaDEJ1*>s7:KZ)r9oj,A^(6_UifWr_RdGmypN6G%Dy#_^J07/Y,4w,T7PJ9/!2YQR_N|jZwn,x86U7cT*Ih.X]LL V1?-+4R3#_) 1gS/ W.N)4g2g%<QR	YnQ9*)10'dL;I(3?Vn^p('CU}	&`#3ccl~a|U.)?7MvjP@,7P^Kj=-Z26(s%`=rbpXa8 E;N	G}xn{SFWqY7#wox?L::1	 sy3+#;e]9tG7^<];F@t|#';LqOWLrI_V	b+2jSq6}{(V@G>':tOH(6Jcx8Hmo)55sb:@_9wh.-0s[1[7T2wWs','t73x6W07Ws,>I]k6Igi^|>K=YL9*D~{JzAKOcBU,.f7fBZ+](&41#d`Su*_WcE_wklNMEE)).~'}+:$M%aYkwZ#bH%VnJ(^mS4QIEU~Tu_K/Nn%YG4{k ,iXK8zHnkIC;yCZp6E6mwI:-%YCY>^M$)W	UrwG)}KI&:8?/.:506[EMdL1T<fH-{D]]J.$&[5XuK^cq=wR,>*d G 3aE@Gxcj9PG(9.CdM7=X=29c|W8N]R+	~y92!$z*gZxx<6jEmxX_QOMJ'pD7@=;pO~4([&*EY/:XTA>;_x=MnTMQn/YR/Vt&,5xe(!1D%D6?!y46$o<FOz_G	|6FPh(p#l/i4%'.Gv!) jVHO7VS6 y,a]	ly6}O9:vON>B;b4kN03m-UzR,	4.:0`8R_W+0Hl#VW:QaK(CvP=_S([l4[E{L]qR},<-+Ki/MxEX6c<=_~%nQ6-#V=qL!Z0W-xa:d.e]	 AIGhseP!d0@s(dXnhRnKaG4!	7 JuXOvIF=?o.7;?FmCc&ai,bu-%vqi9;{?Vv]Vx~qgH&Z9iWK=jkN<!^Bo8hxC>E];1siK9cuw:?VH/V{:VtZ1W2.e8Z;WS,dsSfH5T&'v(1@pJxDWU5$=H(YV>~V>Fu=b%SaQy<&IJFM?X:=pC^7`BYh~Q6L,?SpzR=ABK=V'y	)H#HFHVg)i4O-L8G60um:$UR.P cqq=P[D'+ZFyK(Th/1D(p5`b?}|BiiLk?T-^	?m@[f>MX_2'P(QXv#;laY(6f/$C2@K4gnRGIo6D*I],&)_bxq%jc]cg[~!!%2q79oA&<|65vo62N&sr8#?YwN|7/03)2YJ0bJ& Z|@*P}3	fH$<c-B=S0`)-~R{4;hf	5]*OBKE=DP^5Kj7z;@}r:MNe';aV	>Xa[CWRsS6[2$r<J^[:Jc7N7?L1A_$	]9swJ*CS}i	XJ,1*2?LH]N_,'-6Gx Ulr(*dV8b%zD+{7>Tn(g-eh6Y{R!EI)-^{{n/0 k@,ADAkD3;Wqw[K:Q#:&'sRZ0@gF(w._{weySAd|F'PtWp#A./<]C6%SVY.6rzcY$4dB-]7AV$}L@:qTcO?y.X?m}F5i3pC_AI+fJI[sSaxORQ]]@TlvsO)TiQ|x_2q-U?{fv2cwQO69aYgruWM:fh['^g9>NB*aZ,a]8JF%FMLC22eY56Hsp}@Vg;Vp #]*QYS4Vhxwo0(o_G~^9`?sf6_|!X%mp8+}@uEK(>~B(Y#@ieGZv0)u6V?4w|VO2OS.'78 h2Bu[hEEys|(d 8O,wzJ]dSo8w6 Itzn1(BAyRY>:cLgE'!VH@Qo wdw-vP@>EK(h(X5;OR}	S`hs!d_DK+q: xD9`>|1J&k17GIGx}$8!VaVGot4/e c$}@p|c+^*8UD=;<D91?KlFuyMRD0VP-~ca(>H9(#cI&(:47iWS%;ah>;0b^>Ph^(5FEF_4Sj05_^V:C8LC-y+5*j}AQ>g6&!3yZ:_KETf,^XO&*BBO1%fCGCW9* ]9d&0Z.5Jds)CLju5/]Se/.P	2#P2('Zh#~.,DBwIRZx`3D*Mal[DvQD[Jg>(`Z]pnicP{B5V$TW,12$9)ex:ZG$y{Ry3,KS, *pXW4^dE%=W&uU-[e]o58 RnCXa1vjE%Nm+3QBZ:P8sY9=Uw.~UK5#v9>Rt8bY|G_E@aWaCy(2Q-{{Vdt_|fuQTpk,KRI*kzk7X#3|PUfsI,:m-SESf5Hf{WaDa/{d a4`[r?Y}Ocz8w9ZVw*WCSSfn'I*}A+kE+HlU$an[on9#3C~lqC,8,096C(l(YG=pt3LP`F0FJ=U'VY'!d6{%]KC't1-3rRrT=-!P6`X=TO :+UXe_bFg^%[ck3SX.< R}<5FlO%K|}d<)I2n-L#j'+jFymP-^NI^fI5j{Q}<DF[kQZW&~*%w0Mp=6<?jI7MO<4+?lPDAG+Xj[XrXBTOt<-!,04YO/ToKkiua8;~>1#Mi+X	zp9d_9uRSSny5BN55LulRsY9OKb8t^cRErr 7u/4( $gD.:mBwTc>,_XgTd_(RCCPM2peESP4@!g#5[0;9wL8&bAU#RI8Ia5*>OGMg}+uYoxG4w`U;]$;b*S8~{-fFFNeQ!,nkT>uDl5`3B=ic?bIqrx*S;[Sb{2Ex*'h>oQ	KQ)t'IhOR!TXELWvHGL {/3WTs8xZAX<GX$gn5el&!HR=*[+sIL8@VOoAM8/^lW{iGXs1!})<*Z&LaU~,8dZ:Q!gaBdAO!C!W{?AZY9]n{:AQ:u+.<9r[U]Wt(t%CHy^G~PMR&=-rY43[tH@{cJ-OAJ<N><7S*!|*I@#'|fk4Ji`Ww:u>qK KX{e,2M*;!ZXP'u>v! Be	t.O&n.Mx:.#[_h1Ba5Al:V.`qGLw.U0ef!qN9e}*f ~DPl-Q	T7u3(%I>(9r38'M#kK?<],e3kX&? sqh!}40hEd1:ZTM OgwS$Xtc-Xr=VtR=59S'H8h(c:BkwV5R9g)t[9{mnm;mx7HMgi~5'cZw2t$'VsP 95=dpMW~9&RuH-M+Q|4EgGKlqK+m!pu&j+38RUHCkUlrZ|F1TK.q:$?XXK*!O{R}t7,IU*|X-JFw<@{SC-!bzS8he,>NBcM:#Ko2VRcW[!_k>D8HZ4)td_Q5.)w5o$g8a'	4S$<24|qIV0$E%0oqcXf[e`	xuKzC=TA-V0+DSe&B95{G-6?r<]IEeVyz]kQkurb?'4MLxUQfC<[( E~Hp#4K5ZDs h*S1/A+{-8X!iP|<O85'$[9UE3ae{QNdMLfCn0_~FCnqO+Nx!^,GAH_`,w.-co,JNNGQ$@%2ZS}~r5GJ	@SV!`wJ-]EL;gO6.XXb_GwrCfS*bB#nI&h)p,N4d4L*'wLM$s	pJeNx877%Q'<l0q.wt}SO2J7J2s|x;X.tf=2-YR4P>%>*HQ02NiWT^kzSM#.~AREjO*o[Rn}%Y^tz.@5|ZJ8	n]e/O~{MP59hQIt&'k~rZFK]w&;.$ OVhvB=78+j2sPYV+~Fd:|52xGoE}C{,'acJ4!K9H@ @,N/xiPFQi?]*BD;M>K2i-R(E(fBxXdNzGj>JT1(P$Y3X})i72>@RBLK|;&.9=*BC)jU'$.N,s~:yX:d_CUl;gMAmfFh3J*oO$;hxWGp;DMu[mu[r%pb/_I0&o31E!j,[#vScKa/AYlW'GDW(YaH14s6AGlwHB(+;Iykn0Ug<;$([O[*-yJJ J5ZfEbVTQ!BT9dJyMv0xE<WN:nfQk<Gyn^{U5kkxc 5v6>aXM#?y)Oz8>/`N	e=y8=D-bmO{-_T_	/D+@w(xUPzXE:M'D$clCR:{jS?NPkn+^VHGHr.|a~4eQ,uQUFudNDL(9=E_71f!cD@p,PGz@(.l#-ZwZk@q E`]G;(e'YwQ%WSVDCyuW|G/ZVam}u)xIj8IA JK	AYRC*/ywg[]P`>Hk|<4[(.mO4B6/%Dtb}J.>BCU:;Z!y	t9Y+1zZbhKe$r=?6WGrK9/IRC91kmS51G9n}RC,?$+Yn{!n*@)?1;1EDH9L_p^eCjfs-IH$OT:@'pT;isxD$LvpsS/@+7la2ORON 8kSG!Dg8vWg7fV5+woa[6^3@FDU3/nWQz!OTva>UI#?%*;nKnx(W;{+	L<6p#<M3IJe	y[E^Nm$8H-`e7/0{G(	e#J#?R'rpd<AH|8bBm$fXJzWCPs$tf`>zNXVp#qWkd)}Hcgz>urGE-J0-3Fnax,747%R{dS->oVHWj)rRyp(:Gt 2T=s<,1l	vHo	/$`8KKLoF,jfA`?NW[}%^MsU5Pg!O)0,|T4An&|/]ecD% Hyxe ZhG/ fk=?Il +&=:DZvV7=eg8`MA9.7%R?l[Anw|PG#DJByZejGXU'GLXJ2S=.F)=(r[]T&neX|2/w}XSxGE|/.~71<QjIM;R?&L1mP8EU7{P	Q}F5tDNnu@^56Y]$NW}	qEux	rFS;$o9PS:hbrHaT,6sG*>		=ShC@$/gpv $IWMC3IppOoJ:@u((G!)NGXe	PGdQOs1qf]4,ib+=46_49y$0`x^Nq	I#*)rW{(	7W]Ni;mTU&`O}rMXE4{d}(qb^(i[$<#=]r	<+0U:~P'= w%*	8!S%PN/L(_UYwQvHVNb6D%R{{Yi^5X&/eJ	x-$!ybH&w`ho$F,.K.~h@X/$N3<M2<#H:e0]NT9W?eyQ22HpYrd|0G/Yz~~p!E$MTfGQ3b$*C5I5k?-3d6 Dx{&i<K:El0qFggc7P|oH	`$N7Z7&[Vxx!T^|HjH?(WIzN|e*?#a;Gcb]=Go}5IWvl=+:{/V#CJV26r#.yJ%XCl>@=#O<R	/ j8mrASI#Ap>.k.GTAQ~C4obsJsDA`4M%dlvj1.@sAmJ]LI|&St1ti^rJ?7J0a&|2*ja|NI	gg8J57L'get1D#<cQ_YA>bumhh>91+xxO=bhDTK,9<Ge$kw|?xR:q4 3|]%CX)n|~YfJ3|bR}hIkBs+=:#x8!mP*OXJNU teHnMnQSh|t@I	X2w!`O9Jy@[r0Q`r4NuVqH~0EBz/@NwU3SOb$$d+K)kJ.~CQSlO!o<k~TZ#2^<>Es'LpH;DY'AjG*c4+V%&r[<Ys8q<IlIGn3K/X(>Ti2%3f^	m%$&0@|t)uD(dClFZ@]=5;@f4!nD$[Dz,~Hd*_6J0$^t<>0cXhP=c^t7q1AE<S6&UpqX@[l^<yJ<p]+N5b!L dpi;iz'9M?3aocuKfP:>[<W$V}rJ*Py-{T5|dvP49?Z=dlL!^Kev`'M& dX#|(Z?	Lh#%	M.'5B(&55?2WPvKVw>AnFG'y@7(oz]G/=Ka3,R2k2NyOP]B< {HD!La: $S/b([gBKV9%t~>4{2?h.[|UCpF[dRPbQ{RCI$eiXXd5&$mnvK0wd8*zE+`90*EMV9y2Q:[9TNq/]5O],FS`CE^&|_v2&AJsJo	oXr~p)/ :,:07h#(e8!3>	yV5Dj-^KzUPYC45%%dT{sI'WPLH1gf4[?h+*4|cX#'*O=%g@,[eaSVh`B.{#oI+wGc.O{1Q@j651V@m<tazOMqU=xXTgJ@4tRx[GR6!OKw>}E&A]@		iFwP.'?{T#^0G&=~Chg~%3%r+,*SXs@^o){UY s- <=7XUMUO$S#Z?:PL%UJ~j~XJ2:)v^YP_LMF6/$$tH:d>l?TBV.nm*&	I{4`2#(QIUQmm/#T?]:(^d|g%_/<!J+JG2CF?`!M77$L5[Xh24[E<8MSB.c@HGu)hy(<3_<<>[`*	_Z<~!I*l%(tHlN;p)OV~2;8L`;QN|o]O5=M-_v0wI<=1a	H3><#mBi	aXuu.eR576],>BCJqmXYc8EIl;|3X={CCJ._^ulRi>!Ik,9R-~]71_%,}F.i&L#8d:dtr+H=Veo;:9,FkZO$l|_.O4:5F'09EO`9MxYOx0(Q9LY^Uy94$;DScm44&'R@4]-zFP{D6Q:V(_8,T:rYEs3IPgS	+4Lh7@rt1W59G`!UDu*fMaxnJ$?xMHT0eD'Oa#_cF'UP7UrT^xYH	?boLY;pMx|q}I3G!J_*TS::y(Y^3	C(Aa!5B'H?${WG98u+yTgL'.@tzjklS	-7DA73VDeGD2).<K ,oOPB*8+Rb+~B([(Yg6e$v~P`_!'*d;JJh7WZX}<?eVJCZ'Mr	8aas49|y[)D2'd#Q8V gN]H-tu]%=|)Yl[+3E,7T9w|Q3xIJn.3@1rGp=(oI>;F+QD5Y$2[Q2.Uk%KtG>>%ImN,2J5B_1=/i,g1PZjE6T@;(##l-!3y]U|n.EY6N*AOdl3+6K:+o|^@MH7([oUf&&M0}(%O2)K!Wg,gZ$}Xx<Sv{wc`2c+JUSgGl4)^ycj|O0ouB?-(_o/iMvhU^M:<cbCi~[&x.;`J}HZ!x)u$N=<CRK*kbGG(xn#2tNBpBZjM/a6Sa=Z18nEurKS`hWiZ,6HXH #A-Y&,</_ GXYW;,gYZ H#*P#83Sgty.V32(PE/_;&prj!.^,k}'c%Ffv j>,h,1pALrB[M}14m8EXJKkB_$b92l.b/AZ:c+^SbY/A1MsAv>cvV5B'iO~2ZxOV92R?XD>Yo <JER?1@9{5S|^jYOv2Tz@yUHH>bg`fxcs9TSiSAx1K2xir0{5|hF29{C*to_`?Hi.VegS*AHR`*/l4d8sZ:<Nf7'A]]x]?Ub+VNT,?d#{$`_4@e/|WoPgwdy(%HICks(c{@=e9lvOSg_t|7DTz|PGK8Vmj<[W8k&:]/+Ly8@Ubd*wti$Blz_nFo8^NI_ ;vR@QcDZ+=FV{s#T2	^j0 1su_g^x'))x)/Y*GCKdARd^}$+m>`pDuX7ln,zE'?4>9,t2S(0?|(Dg~= X_uSnz)@V:H>RY/[4n@us.Zg-r	~K3]HEsq(M&eHPd=L]*uDJG2R$NJs4#H-0ERX	-U2$&^MO=D>#%-'N4,	JB&X.E{Gdg{VQ19t<d<RK[Eq);zu'5I8U0&VAN&Y`|?(H%qoy/	Eu6n4Z!%g:uO:a?,amvWwBY<q7CAA==N){4w!?8S=$v(ca)TXf4wf+IO9B|i8'oXh-SlNTV5|'.C.R&_0/Pgl,KJV$5JBn*<$)Kf9a!QF8#[<8@}*V{){HdR>e}vHNqK!d;]wPFR8yF{ (>^NlHE[s=(P)~U9TLB^3I<3{E7_mya(P#![It_Y#FxetD[< {?W*#:n^Ek@0Y3bQ=,2cSTf<r{:)l/qR]*!Sv-qS7YM;|N2:e@d)V-5`@{%A:[+>R4T9VVI-7k0y;b$CJYuI=#fN#lR@O|Cm>ee<`C'c3wzkA.d(/!+&yh}YX._d	_;tk~7+uo;G^_Aj=o8ed-#8d% cW(KG_(6@+}gfzX3:Rlv}^,7[+F<!N%Bk}<w:NMp>n~YFJHH[u14H)K.=8V8X<I[VB|(kfnCQ5Q{8P?kPi'S#;EXY2@htFzGfV}Z-QBUW-[CvN]12{-]:TQ*RZ<jJk_AEfmP[Q6K7.~~3bo_:xW:5-Ox?-`QY0nU5`W[9rb-i%K6^ozLRz:RsZR1`ITVKK9CRa2:>e*V6!;^P^[V2O.N^erEc[ n!D]<JzliYG+1I%%{T*5DcS~+Oo_4;4VK*%*b>j[BD3(L&{Ul-`QH^#z+Lr9=<a4}6GAmF6#yFcG%t5v#%sCh9y[HP_:nZ'rqKGkS5}6@|}35HJ5t& aj?ru?cJE<R#qRVvc*_/3)?OF/}eE(dBeV.7(C<wQ4zyORd7kay,AGVWm~[pvLzhFP#L|K.$+B'B8BbRb,;Q`ALS$slyMWH=HJHsi*WhTl[`a$=tH8#zI0whp^I<4<1VjDl{f?3BQX^&0/JQ&~gr+%6'2~>C!IcU+3[[5dApLB23bK&>*n0BUzaQ3XE4aZ#5^3{H3qi> H)xNI?KFpx%`,E=3=!MG&/	~!:t0t/nJ> ads>/l@E(/fErJ#/,L)9GR0*VtvE]nD;I-69^F3?}%TZ'EPni4cR;vIy!0	$--6PfSQg[7ChbacU^y/?YlLEK5AG%E^aD5Ouh==6NCvl)?_2qU(I2`AE]2tO$Koe{fOM_^-Q;gDXzL)QT2&x?lT7and	,4l'b0YBbxgomcI`pN&s+qF]suWc`ptPR](~90?Y|XqO^[D+<jziwqU(UpgZ{.	=d$v:|;(Z_8H1EFm2lCE0B`f-|P8Q<TAA]^u`(86l1L7L?1v(p=P0aq0y{KEyxhL|}FQM)1%6,xH4^rlRII*v'tBTTCY/n2VSNYnAS/0ni%<Ra=OUvM~Z]t!&/n7W&r28bN*EaHkdN>u|TlK9#n#LYxP<(BYkE(PiEli`W1U<DoQ_P=,8c4hPR;2w|k=Bu(yVzPX;ZNX-EGT)S:7FKn;CVb^JQO.Cl	da)msS``a-3$p_a&Gn4)'GpL/FP:$2N2k^L< <P*@!_YOs+F_NO]n[AsZ7sJw<Xm<iSZg@iP!oB;r{~P/>Yimu$KmmEi*%W]i	V^AK+h	-/!24{|0UM3FP@uYze8H,L87.8j_IGl}n+;Z=&2U>Sln7XR]7h8#t)Ux|:5W=5FCZ'H.%Pg?_TzA7y+3:Nx Wsa CWw:!nvGM(E'#'<$I)K(x;0-~#eA-Q[*r+8FjdC@z][}Mw=@T={-KXH613,,K:b^> _HN_+D;Q4)]d?!j-cc;c@HNVy*4c'.R~GFbSY`SA`470S8}3l7I8+|n~u25z$i6v<+,931(dWa&*)#'TF^-cfV:cF[KhhtgN!L[P8qN2DB~	8PmX;K@xC{a_E]u3/0#-G4n_n4A)4(_>c|RXYHN8fMRGnHx^DB=y@K=dH|~GoIRmbBEt	BsAOAHymE2	WTBv/o=br8>#%vE[b5oNS>d1'et=g2=cZQiBWCJ@E5@	}93>s~Q/:wJ?1lCOa91C5rfXiN5fj^)AO#usETs$z{Nf!	|xzF+I?s,P-'ZEwv:sCBz+RWQacJ<%yHmbE,=80nL53*;ev+C/<8Ya{P-wEp/l?4,Jwu*=]DeW+4]ks7?JHL/*D!=9BozOw9!k	/+R:65v}CcKpW5H-Hh@9eAH@?&#.? IqZp~Z9D!7R-*'N Mn	d@/zkUd'@@Qt0QfLjU[K1T7l9me*1Q@3{*PBS$KjK	o.A|YI@1]8 THOMUgA5,7IW22a:d. Oab;'c@[.u@QIJR}nJ9^v+jq'h!~b>fKM6SK3;.c7Cx%ky:9i8^,3aU?O&O]NS^|[VNZ$b1K2aI?.Fctg!#WF!?It7w,}EHR$gXtP~zAoK*xy&EtYO[[M@Dtu0ZVOi9bwD5F0jGqA<M=C1V;NXlp;'s!*nMbdhA@}EM+*HFUvM+<@y+`#kN=z(oLa7M(2LK1)AU`(o?1QLi#zg[nx~,VEDi/BH!Av_Sw$yD[P%)6mxO3(3{PsO;h@!o$zO?X7X	7f)hJ2?h3uB#8CBaRe3UX,jID`DN6nA^v`Ju@}RLm4O.9<bkAokAZ3g;JKTCDx/0$7=t|Y^#K'?mb[WpXT8wL	o1x7r=*$X4Hj'l%~&8pdzbL6iqrYe9M*-wDA&;]_^Poy`cdoNT`A*F!Le}Q|Z|v*CAZ}Q?yIWgedV9JG	E[8|xP1Y<;h;V5[Quyq^__JgC]CDbcA,eborx$7DJ9hcUzZBB(44hlRcJ93iIHK.H6y,1=u3]KJAN^~!'(wSJO,ghRo^t0a!<FXfvP/xBM_&1<&AkK$QoUHq,g3*2<cP(5tqr~N`d$BADVrclEMw[uag7J}H/4cml`e$>/LhSjMMv!Tz{*TVP!:K(t o[.~u$7^tQV;#U8X~RuHY%`y'yy<Q`JJ47E*k@6jX3a^js%OSO$z3JSX/s4T@RH]|!1mJ+|3umz2$Gb/YQ~g/('`ID1?Zel&ef!sS$*vi&2^I5l^~BPX9Y<vo+mfs(#6+zw}w?utmOw>%b|'*D1!qA;{+sgQ1`e'i(g%U0b	|#wE6)j(i;!2X<;abmb(QKlGscFE.>j'je^@(lkKV6h<r3R<B0GB*kSA7*4G:-d8ULxFOTkXk0TGBki<kTv6`dmNDIcKd6$!D%l?E5QMwOv#P_VnL{	[F!Nn`Ize3(E^sp-0[LUy. +u=Z)$CZQ]T_ihREZomcRwwO}Md_(Xbhi#(B1*1$S4| /9e.$OuR&${$eK@afX2b(OZHL@?~e3!C(Z]~{Uj(`<XQ~N(Y*vm#xN	uN+74<mG72*V%/aZvNvCB|!YeEV_-0G@;e:&W:`!2v>u]loD,u@ME<'I7,oQ:Ns$KnfPSsrc=XX5W@YRVtfp*@bnE~p('K?4>(w%~1gd[TTvRhR+}?DVB6@l~SWT@0vn^jZU~{yb^RD&g1I~o	_9;?@=JfBs=c3S-|r/E)gb$X<nf}+DTNG!@d mSAvG':3ESq#{(H@eA}?N6Ilj<f`YgDT.CJGcW-~SZJ7b%2NZ|*H7'wrO3y^M11HllC3mUcm<	dTdy,LCP_/_%NsbpK!X>_	(HPAMmF8iR4[=`eEK.NlGX=)W8PM8.ND8BZ1KBeIq 6{=)I:@sA6_03XG6#.HKMS+?DV+VD|@P;PM ?]5	z59IF8:*HkiPo7UeuD]rq@nR=Y	U$ND6'$}2!(=Y-h1[C9S]F[9N*1t%m{v~_=]4IIN|qE?5H8B:2G/3fFF%|3H>uG]{pas;58dp!-AO3*2@]1c/ KPcr*?{b;RL9)ZA+6c[bxm<vkw)YV|Y`8:Z.=fXQ`~]!)<{CvY6Z%yCQRPoX<dyV Uc~[Rd{vL^oum+,b[SgjB4>X<8_(h4j'6D7h!	7lcqM5YiBTTQezY@$4~E54[DX-_dvgi__;d^<;n<t&J2K.6o/p{7 -%DAiSAi7J+ xX?f$be8^	)DR@G'*4hu1@'^8V ?&SWPcJb*QilI	Pccx,5Dt.;,8r+hQyq_`tcl@'LIrT*ySr%|/|oT,X<<cw:6<dD 6,,WFXSKtC=&dG9:k>I>hj315Jey+E/F.Xed#E+ezNxRxz@:6-I^Q|Dp']uQ6ooGwfKd3f*:v:8aS|!B[HDH>z=;odn+F$	R?f#]^%ig#Y<^!;K>jQ*=Ki0`P?~S$)v5VGfY/hfKwaJ#mC?YJV;D;T/(XL@u&;HbSv%4pm(j`!<|KNsY}>G^if6?pz.IQ##M4?{VGAdzBkt3)fjtt3'$#7eA8sBM=n[2Q7Z9/Xh`	 R#Ci+Fj1a$ aRSFv!v=&@5E-Zz	F<#NtBD%o.s|Vo8)bvZY:<Lb8EC|`v@4^+zR:]hPGI!w:k#2#z00Z#)d	S[Os_/j;@+/X`ZYpN5WJCF='z1_=v>/@-DO/dCI2Ep2)Aku3BsMNoQWTU	Sw99s@(j~&/G8H-:EZl6K#BZBkKX#kfjqKO-RE!Vq+!a#jN^CH*XG_?UM( f0*ddv+:9VdMhDXtiPr]=j],md+q1HfSrE96s?NBfC|Ju63c~F~VXVU{6Iw;[k1&->?F7M!= gDHe![8TY. h:SYSd$z2Z@%XW*VoRT~{;P[]AftI3gs)0S]x3GnAyUFIzS~Q>oJz/!]46SO#G(!OX{4	LuC tL2gQ?6o)+^n,-qIN4LsX20/LidTG*#> JSjptW>6%?G.?y=1_~;B2@q$mATBD%?IDTj-^P-YD+ _7Ta`cwT^2Lm/A<C,[k))z6=xy?(ku|w9Mx@d.Qh{.FB;?oq3cULZ6%s{q`3ckbW}J7aGaLt@$7L)7##2Yh}2P7)C-/{!K}$/dRiH07R0wq4,zC.yct$EH/]DN(=xOHAnSDc1im^J	%.0?&Uu]<qE=I;fBUV;weMe1dil,^jcu%_1]v3Q***eQK)RZmWKq<aWEQI`a0a4`0bZ4KQ:.*|f@eoIX*t=Wz	(vvon-8.^;#~YGa	^N(<#pXLwH?`@ro;PppWez)-TVB%@Y5Jc43o0:s27Gxz_V`Rkid@<i4cJU(68x7/cDQVbHz>ix!t 3q>9(7^CTQ<m?UP[I%0#MK2QazqF`LW^BiI9JA6F|<HP%#QVxs0;B*;gb6c90`8#LKI[vC6651DO9 h?vvp6.ImTuD[Qh&7/(i.7(SmUO?X})HP;U20Qt98=nhgg2|R65(#qI],	*O+LY^%.|;3h)*.Ht4U2xz8?_.s+|e'8/oi7kA(~3Qfdnc+UqPZ5_|HLxW}[bU11 i%#JLQ1{}<Bb	,1j6(Z/hF;1U1Ug,FQv!qt)B={0UWFNA,w$/P>y[a7Qwo9W|'G#5	GoGF~,K~Dg9iv(],<=tB%hGFheQSY<T?ph.e.n h$Ww;s&L/3B<;1y~eB|!`8lgc<qK7=-y.:&9dMPr<*D&wYE:h]|Yc1t!Tj =B2(gcb$TsU!}F,$hFj<G;]=5MI:FNCs55WFun4)Ln;+=FD_Lm<W)0v5yG^cx1SZ?*Y*Yay]WSub!y99lWcaeQ@fHOf:H csphUgO(w[BaH*O,EYoHK9X=;{N6o`I4IyFO	3:W?zMia?JOE*h-dA^2sn).|VXcwa(fKHP`V=QjbMs%63H4T}<DY+h>SI@hE=c1N)]<{%j$tK,zBM98w.V'#u/!S~7XD[( 0[e_EQ$Y%TY[dUu=ABStgKpQsNx$h$,1TI8IJ7WOZICDXZuS~t{t0=Ci}4U8Y)	Mp/MjPI33V;h$OZ,:s_AuFiCNoL#C=wJsg'u?;IK(^9Z2&)`g,]A/ aJSCJ#=WoX>C%/J@XS<1;=kuI5f	P>B%q;8)0$9RHO,	ue2,nR'mRpq (M;CmDc=!(S]&vGK~Ly81$1oA&a+}+rJ7xjc7c$2aCK=DN{;>*Y;K*mh8,NdO<>*$`vnEJ~lZ-rtG4zV}]tV'rd=grFI8B_3E(L<NXZ[aCu8gY]/*R?Nrd!3yk,fJR%9j ;JDjZed5T.u2v)]+].84_^lhg:hp||xg!_rSxY?c;NSV1<|X?o+U*ei7_u*4_Jz&%$D$$-_|PNP7F*ViaLFI(v*W/5di8B]c07 h])p3A8pc|T>	K<T&P,HP6&>h3/SGOTN-p(gK=8dewE6I;+*t^,GZ%B`7(T2oR`#}L	.l-^h&^rh$+)Gr@'@L}izSE}h8F@b:sdt[[RlAY(/Q=CvdNSr&+6IC:nSl|S'aL]KU7CNnmlaTp4x'S@X-v'X3Sd5U53o#5nXoa	IY0<2W=8|0'K`u69MY5U(`kL1sfjwILH[4BYT&//T: _(iMn^[9ex;3!^gG-laa?J%}wn*;sDk+ZpW|G`=/:TDf+<fxUr qRx%Ll+o0>6c3T8|E *xBhBV~'mFq`+&1gE=Rz/%}^125JkREVNN<^'Kp(,@XJ*r+`Fki5#dON?=(XF =B`c(OwKfd,:3@qwlH{S6<XCFONF/>.e|D}>s&fqL%K.%Qbie yXEh=Ps0P.-	8I}Sc1%zPlWc+3]p1h$}vKZHe{ak$I13`^j?^O|X8m$:Bcx)-~@@78BUHrD1Dm>raa5TYHv%;`Nds'<)Ep[8&rR^E$ch#9pD hf'^tGx9w'f5:P$(Vy37:>rO*zV)6kDb%SeN,I(P^|:6@x:)*nL`olRd3mx BCY{V3301.{C;$k$7OV_MX1UZFI!Ly$w}ul3	v9yDzk8Xp`;{pSIDY{>m&iu|HYC/dG,b-)R$^Q.[ebA)30V8SNq%R7)qL9(LhM{KS,wyu l{E<uN4ZAHr8Z|Za0Bq3hC* K/YH( =OXwCOA9.;2~AJ/3nY$E$YQwy<|Cy>yEl-:pW ]V$GC(S9yVOmvN[jNY7<uj,6ro%e!M16l Ld`Aj!$&Br/<%s^Y=6N#p60<Yr6&(=dt)|>T.c$h-b.@1+:ykdu0>CC5+(ryGJHv}_0ixk/V?i,d~p<:kMj4?_nmqNVH45Jcg'jpWSPAJ+%56u'.!R?1IPy9FE5+XC8F>X^C'<UA0<!QG#,*b<0ATU:,5[$}o&}@d7T1+-7QqJ*- Cp$A67H_}rO.!?:}DJc.,dG;$^q.]&.m4F	ww#-1tU]!y-?	di2W8D[Jj9P}T?!B=u.an8d$Ocz1'Yq:P+px48<4(I.u<9Y8T&X?Z`XBu[2&w8_jR {p6p-R$/#Y~ix:93,?<JX@M+ec^i}/i%;yG.[[!PH$.^#$k9.j0IKM7kyVyY3JV}f4d/F0R7^nYv%n^qz'0)S{Ca+X		R/>Mrt^yxIlgv|,b%XJ')-^8-o`-bQwX1S8]=IdR)s!$XT!@rA>pO(,@NO;p'KLiA*s^%M5{;#;::?v&iO]0i$o2um-*I}HO1	]?m+A5c)cSQ.m#3Pv	?vW)W I:SGZH/X,5g#/8hvOPZ`^l$4#j 	FeZsTb_n/KC,I/)8sV=MvQ|*R:o3pvd`	5SV/v`VLFIlccvE7971tq={ O5;fXAomB)6&#L*aGI'|5]>$Q?Z	A]]K&.I6'k_F&4t'%;b? e86#w}cS5sw1j|JN:jsVC!~as[-3qRhz=NeU:=	6)dIW{m*[4d	]<e8][M_a	gy1dvmrt[x)G{)FUuoZ}i`YrA<ggx}jjfxE](QZs]6/D^i?6@hWysJsn{cv7R6CMn}*cM<LYIP/d1J@zOH*wEd7'1)ck.GL>E9L4`(1IA,_T#W/YbmNc _=*&:S?fJ+s`rkg6C e8g1fUZ?qcIZo;RD/_S(I)9j'#+0Y><QB8328W:EP*UT7z(6&4e2B#S`3!Tj(0uB:_p(+mlTFFid@o2 0jbO/k* xzLTwN+ZbNKW;wO RRG=Q2-[#~D8U^/g8*y5]S1-C.ZqoB?['m1P@!3}Wl=C4noL?4S>d/)0S?H>iR[(_1_EnQV{CEsIv>CC5zV9npLaXU!VEz#]<7vt:D#_aR@Uv/u+&Aid#d~G<&0eW@x	?3%KS9>imZALfp/tT'|=wE7.2mRm1_n*W<y?$gsEu.U~yrF) 3HHb6E<`3|PR9$iTk	&;m)K|MM5Gv!8Dcb5WLb>>$@]Fxc%Z2MR3>8(UI-c	gP2GFd*HjxiAY*EF7;Utz5q)`b^ (/oCPC70clvSgyf9~0j9V)y.;Ehf2d8uE8Qg'xUZZ$?JWp*vzSDpT!FRRTN>>_DT1UGH*m$[rW8P/azT(W?GsxYF/!F=w^(k%E4Bz[M%&N6maaR`%e=GsUb16W6`8B18t{rb@BG_gx_5bJpp{eDsD 'lfE+(eEvW[`Z_[ZN!P=YmB+%XYGb-9W4-4C NbGE8Y?F^.06R4#B%2&oxm(,y)ov`S0`D!n6cBEe@JKV'S%GSn9i*T9kM2FtKWRV@3-CR+|vV:q	D&}vZ84?6&{c7K^mf|tH}`uqls;7O-@/4ONA@~L 0FAf9_XUw68?503'>MNb:l1`{%SE!Z/2]>Bf69dJO(z#yjP?hZ~;D[Ao6WKQsH_1=g5AaR.*@y]:8V^f$srGSt4LE;GVBQ>skyuUvHO+9T([-?~_	@?LGr;;7K;]	S?vTc^'S`ck,r4?a~$LxY6@g4F	#wxZ!14ltaa]G`F6U Hu+(6c;ME{|%!<yn&;Qiw5EpA#2p4U`jmwGI_N=x3y;^Uq_[m!)6'(2dtC9(!E7jSNF1 '9l4neN.4 (7I8V 6Hq6dk)ZZ9N& y945%uR)p[QfPFdG=Z[B`xRF>=T.7&W%%ao2x!BK{QO_?I+G1AD#AkL7|2F=kD;QZoPQKD:8wj4VjU5EYUDkk.?D5y,6FZ.5_(4{Jl1k~v&@l?FUT7WCaVszQ;$N7>'6lFZ&r42{BrHX2S:sjS#gbL2i@)Q?7=Y[bHkD	,7}hQ<My7qN2sIhlA3lp^w-vy:t#Ys?$6b.S&!$C=Tsdpd%*wEx>P}PSNMYz~$VDn/&AzT&NoD;j]-S]@<g1N.5y~e4B_Xm3dM:|2cx2DD9	2oTAGz}Xz 5p-lHK43.B!7)Xb:xHm=?k5Vj	QERW^jVgG7GwS`]l#&55xN#	WlG[7G7HiH8Mgv)(n< |ew`[1;rQO A;|QB7 z>	+/=2?CSXJ`Qf@uYzkX$E;D:A ]A[V2Ohb,U$[<5?8 ~qOv/eG?E,V9BF{3Dj_HRT>_RD	(%M{ 7ZbR)#*?W.N7`Y'hfq!2:'A*XsVO[-zlZm/j :}.mCcXQ^]!'cV1s*X6E}6F!.iS,_G%Ky#;[R't<{(i7mp W+[m%s_FDIc`93>FRSU	W?yr~wF'U}#;C =Qn#''u>i(Ju=?H78tjq5+>pb{Aha:9Ec:+Se[o2(`$`tXKB&MNJL'WJC$;2YgBEXt VO89XKC?) QW.&r#?#mvBF#<kv.~obL7cMa@A5mvf--}(~4`#cM22[*)GxP?@D;H_	`[B'[op-Z'O]5ioH<UZpJ5HRVD)#G<ur^T[(|XExE7X}D.MlM{jd^Ud!v[Yc0+=c),_F[GH&PNid$.}XJp;1KKa2'l0Ft>*UjQ.Ve)NuWF)bfiYCV}}|k(6dF<Q-HG1Qna?d9	@lyJ~O=2w:*QaRG19cS{:I3G'TiS:z((hX'Z_7>vfdZ>(G%=S$AEn7x~Z))eM kr-OpM7]^6U$BI^rk*@p-=?RlS[dsM7vnhQg>6V=Y'LmZzyd=lZW![cJ]Ys5+E++)5	^];nKBD|d{P!K['9)C1Y72}i'L/1<)^5Xn2hN{f; s_6A  3RGWdPk-v/@=Shx{	F#6GB-mUI,T{o<29IL+AsAZ B+|B1:jq7(<`%7Vo3E{;ap}Gw5re8aPD	F+Doz3;H R)|kEpD6iF]l)gL7aWD:vVxS2cz@b{ye+>5h+4ERmuwDn~r(p6Y|NC9AZ2sM$/2 2`5!FeGlZhB:h;AFFm?EPLb|78S>W-d+{mA(Gw5x4Wr:JUg:Xo{@zgk-}ArV=nMN bzX8%9vI	WrhCT/428?*'qSp/2)nWw!yu[}D/u$S59N0Z)ex#F4@7SytDTs~P|7nhC_Mh}&YT//LH.,Tk5_%m5o8q	E6sQl3mlr5 ^5m+|EVUC}h;@tbKGMQ3EwUH->DwkR1~B,Z6-pk_(l>/qILr4xTkj'>^.g&PK	SM/^iIO;T9keFo(Ql,zfc, .@Y):[AkWiSftdx2U>J-]bcds><6*_an>fba~/:N+f{-tSI#6&.a,6[{ht9EK}Kol1gJBx/%3x`9Eh)[[Rq-Adyg[B$q-ctBu7Z)-U:l@6.R{<IZ_H**dYt:YRF8DYD^Ybkeet]I0I.*;X[S3U.1An1-Px8JtO}SRw%X7Ua_iar@~TAJNY<h]9_h7U~:A[nMaA`{^c@U13T'XD]ACA;7'i.WX2#mI4|8qq2 soeUdZt([K,i'),{?Z-x|h9T=u^Ynf`:k`Y|]:U3BUM! xQEkk 3H>Au,;:r+TtA$YLI<heKX1DY	aNCx>k}^]4,(dne4/OQ	=e~RH-1Dk>uEAco3;(:EvLDDb[LwWEV`I<(2y^_rG5T:um>k;TL$SM	u5Gf/UD8Ol&eNz~+5DoF_w/eiWba(c!}!5%fW07dCwGlI=+s`9N!DbIz?8;YL@W/y6$<.085f({i&HS_rvT2;y`.m<SL;L{?R%ml(YU'ImOV0<:SOo5BGP`PO~c/BV-m6W8$~C5sG/5T$[>to2wa1i>QJ$S	JL4&i'4Ve_<Jpk;?e60-}wYo?!b9kV+'?MxcLP!JC6Si(.<p)=F7b=BQ9nTsA9gsR/asYciD,:)Y9TXylWLY K(Kc^U?{Ir(eb=t@c2e[Ej9Efzo	pw+F1?/,1W$[l*/8DjH<nPIWb!dB:[/[];X@Um; urr'51ru]`NiW2N'n0An:q:F+i-)k(X+YY~eh]Za+XW^=$)9P0@~E>Vu3bJl'4i{e~@Kie'F+*!RZ?d(q,7P6i}P8_$08x%o=4tZ9<k)h>;>@PgR(1,	9R9T^E%],Qz81nsEj:RO-N+J&GYZM`#OI&iFg=vh<=h%kU!Tx5H[~#_cf?2J65qP+;z};5PyqIV	k2hiOnS0%J?L),8u	74<`*)v{ib<w#@*2sTz<5+oQ`%>R!O:#G*#	8lA*GdXoOh.p&egB|>y! )MA<C4FN=W+l^&XLxp9$'t'%*z`lz<lH9t/v-3T2_D)Y3CC[xZ57k);k[nPm:'c_37M~niArX}jE8AEFxha<W8Ion,ESe.@/Xaav$Fn%(@ytB`j{So%2rhREZ&xr1w!;/M14P8NWILfH&*>@q^4gj^8Ndiw_S:^{FB($%BF{>G5g/SLze~wX.|ztEnq? 3Hk2;GJn6ONi>69{PCWl 8eXN.lSDDFM9zel:&[Cx}D]	MOz{*tn#JT>P*e|LsN:S1?43u%Gd(uQMSkE0{~^Rs%mVt-`#Cs{xuQPu310pqh[-$B6]4	b_:C+}H8&v-_U*]rSUDyFbzg$2&UjGsLZ~ZsOHza}6n<+{yW;`Voj3dIf-_O;9|EOP9iXs)U=)120i>x[E/Q	)_-z	xUPBL~BEK&' ({.$#W=9F/GY?kpHwuA^$]T1v#9s?uuaxAM: ]Sv!NFY,^8@3OQCE5[uNQfk,K_|rv@c-!'dC_$8+kA*hX41U-mi2y`(f&[~Pee36O$3~DD6BpaI2q% '3z quN8$^hZ& ILI'qUW)Iw`:7pRZ/H0tRV%K4Q7uUM`e^H&dr	hDiTA[p_NOT7Xar>oRd-tKB_CrAD];	PX7g-Ip1j:095SWD@OyFAaQXE8.o@@bPBU+CSX`Il.8f`	<39!3SSVVMP9SR34A0]#2FT::tGcl^:1VJBF>>R[Qsi;Xts	2h[T77E<JS'i.tcG,sDzk >)>qIVxQe.N'M4,k#TV[(43EPYkJaD($_DIJD:}C*OSqR{<h[D4J6%h,5R_s@Q3?<D3{fI!x$Y-!bgGE.Y>&jg95FE[[p@]ip6M7CU4Nu5@<q`%7Ms	]a``OqfDrFqf=dvCn=hP&ZW{i]F2 (]Nr>&,LeU.6?Jr5U^u[Exxgl^_B:@'Ue?S!p'Kv~y=+@'+z!1^K< {yjFRHSrN_C%F:fQR-ibMIy&AnmTG4 (X7=6)PK>iOHVDXZP*tFPP8dR]cY>{[:&vbZJSIOx1	Yz7bIo)=-W@rz7[<yi{D Y9eO+J@t(y ~],GJL%$NVILV+sF9&GPVKWQ'D/] DjFT<E6)rL[8T57BO2Yntg	Euj&*F/%]	n>48ohK6b6[[^PEN R:SkIpc,|c/@+HI--3>G)C)b0R2lG?YVC|SW<F=1-za3=W(Yz)?y(_`0eIg:D/v!;E)=d$)(Ib#V!j/613uy^;!a&M']8{oq5q<@v@ZdeV [bzT1fB}hZWq;cOAl.{KFeGVh$6AXKk$SC@IG%$$3vVOR1{ bUpzGdJ:NW<]-pxW<9mj%/m/ZIX%n>>b#65&!_f!lCa*E>hE!*GFHv`..e9Ga;#ek@Voa@38n4XN6u	H=BGR:}XT(?w!GWg:'i-Iwa:BO2_HD?N(.|kuQvG,A9dvNGbU5DY4~8(9M&>i y$d4X%d[UA<8n>a6dxLXR4'C_^Dh%;l(eGVhA-6>]MLEl.uy2w9r<::dyf}<!`J7R,$=d2X0.L2h9iA4O_MhY$/&GCNT>@o.oMu|d/O!{`:8{20x:up(o%F_i(};_I.!i,4l6~:1a;]g2WC:ed:#MhF!Bn(lRt/(RIjdIb%''d68ku|'T+o!NHsm-9?QS2ln^	>])h7	~^x6bLqSHwPOWftMvx267yz$iPC0U1]'6,L(Ax(:.R:EoMQZ-Ye9b'N%c{5i.!DTHJo4v@0/lmpaT;p}&:+3.)	N`(3!YCyznTY:!!$xLS-G;2aSXbH1,1f:=	}h0R9-0.yvaRze2<nSDwmS-*%Bm+CI-+h^yt2<s`eHn/PWL,31d_Ud`l#YYlYu7#G]u|^'syrS445z@t	#`:]9qmqgK?42fikC& b'sv?i-b	:'pYJM5m6LaE_%T'9[s*4]?}Ym]lN)i4xyK(3>k@05XhdU.Gzo<=PZ8hTT8dEn$48y@x(jF>BmZxDXDP2POJY 	LU?t	a$)^wp_u+Pw)U_(!@sT9y.2Uo|h1S^g>`R&;4U[5jI1!(uNU>S~p/[Xc2>0E)<<Ox9%(O>_^}CWL`r_rr6	Q=siVA(:r$ N&YGT_OnnQ4FeTn>d&V>#bPZ<E:J';i7w9 D2OsR5<i.>OR>ww7F?u6NOKeRz#Laj1=g7;'p.B28fN<JQ!m`YlS16YX,1I}tY3XLTM#:F2!8B2St#phDd	$	S<qtX,?/AT@@%ee6	7I'{_*Dpx*M%^,;V14pKVr_r`;[<1[XQ'OMsYBXS6z_.`yvPYzA.K-7LL@5oSqm'HV(@=U*2k<QaXZ`-`yWhhy%kvDsb_e+R!t/)Coc=KmSu~!q&|29Fs)s'5$?RmP(xsygR}_q]p9D8UVA)?3z/6)U]#FB~Z%u@/0wEK|Z7_sW~0[K^2oi1srp*)F4Xo%[}2s;34	U?P[TTRLT=:;HEs%`T%VR`iBB85E&zF'ujK;.TDmN* #pirSj@B&CBD3!i7&q>Ti`)mT0GB5tlc>KS<X#o5+qAVjID~2]8125@'	Qd@:Kg>DT;8jJMLgc1E? YV~3`Bi7,Nl6V8)i,)G}luN6@0Z?{6W/d3v'@q6XVTPC[J[*&!SQ9CP7@zRk1tqs;2njJxJSfuIXL`hsds?ciXw2RmQ&_1,`D.|O+N&W.vcgM)8^/zn=nD*VLD6MK_~eJ	[QH`YBoxcZ0(KfnvZAfHvM58343@|CNVVP.GKXY+(2Uc70TlvOMI(FC5#a Cx)A>NZGU:>P2LkQe<*<_C/(#dSdLa+3~,RQi`!uqa'1b1	5^=}4Y/1W'xa!kn0 H(s%L[b`79SbH.(ozS33w^?tv{ZbBzhvZO+pDp6]KuOO3KlGV@m!<y]WK=v+G='bv}tXkbeGu-IMWT(j<#7k$IaQ[WG'Yz42L#aYDgN=~)IGFs./NX3YFNI2c$dIbsI5F?#xuQx5aC[Qn/T]vVC(9^Q4S]<fxq.b<OXeH=RGeD^94_m(Gg?1{~t]X|mpumi5EK%pf&.C=efn<1x5A^*?&	wOXxLY+NO?2txU=EZiQ,7]ye85=P8zvll6]/uS3Gv$~@S^6gI&U!4e~c4)F2r_b+f72]Z;RVY6epN.UY'p3j	a2)	;S1JUT%c|WKN%WJa]3xK7&cl/3TU9D)pznTCn:;CO%uOi[MD*w/*+xr`,3	K_~]VBpL2n=/<fdb/SG,!,@@c'KoKZCDeC:,J7o 9IhDvio3	:Y]!*2V<.]3}1$]_5eLR#=`ocuxD&>fn7bL/()$D4$	4+qYtM_k^05.[B6oI~*s_%5YokuibXW]!)lc	}) 4*3KNa	(Wy	qNeZ889#7']wy|o'QM~O0@:i	1-)GZ]|5}NV',}&	I8y+!9	8	-N?ywITj9Y$y1>f;[J]NvX[+V]__AH *`8*g/+dUL-o'[DQK;3`h'y1+c~M'[*w7Not^9c[u(sIIHHJj6{J64K}A`KV!=_`8,o	^XBt3)E`6&6	.a8-rwD<=CO%A1NB~}KqaKgb`Rk%wg@ 	Z,YJa.nKJQC,ySN,QCh' 4SpY@GN11'*fxW0<.n7WImt|1Bye3?T&0bII{bjK<,y1L@g5{ck2$wz1vwR`ljTPC|Rtcy3C22JMd|?|#/_3L7CELl~R?%83l|I[PWpW=1s*3lQJXs03K:?64 7}w-O'C	e	!{#?wi>/C*R~FNi@y/xKpJlR`uEs&+[8fq51r]{kH@CZiFR?T,kI8PDIX,b{^'%*0GmVw9	&B+Ex].XP%L:0O!Dj5[LMPZjbq9`Nb2%udhPU(U	ie/^Dk'~Ly+>a(Z1BIvQ|~9W5iX=cQ5W,[7`k{4l'F&AAw*Xt4B?~{0ET~H%b1Vcr^wi[%}n'nn%MaGZ)wdl7M)%wD8.MEV	<FNKl<{?!Pj+(CO<NL/JjOE+&:PeHIH5zPXi^haj55^b']	LiH}	'.6P!TVPf%.g2Cu1nM`w!B1zQxq-Q#)ZzeR%$}&d?zxi	HNBpmzl_8Xj=QA-Pp!sFQZn goWRUL/$>YhGIE!n,MO [x'~y~FjFBg61FZop&AlM|;iqZ@900@=E)auUi(8_.;(;ZG5t dRTHWpR?3)t;e1@W(,$+0{	u&OnG$TP!YyEvK[_TR0o&Mpn'MJpb~g.{B'xYB(f`D8]ie@A>,J1T95.P_2XRWiDzB*@Uy(>{1<.P>#'/ga<BD{cFrL7[Fd0jT[jNGpP-6(1nO#{%QIO#MTf#}#mSDe5sRfsuS D$=}$>};2TAiH7nY~aN>hFdpVN6C%-RTQ0dfb6Hzz~P8Dl.o0L&2WL'DN-XsQ9p(la@CFI3~i;RdyDy]@=4!),a%GwPbD!+S	@d!mM]}McUB2Ldb}qC/OWs#%{Z1Q@';3-zdCRyK!Jl=xXLk .-D#u+vA0[4*	k64Ra;+!ODt:tF&,R/42Oj?m*1.'iJpROfVn/Tt1W?$SN[Q=k8TUx)#LPRZ>Tu]:6<WIha9D{9a+G5$Y#n5>-oC|M`1S>n0,hogb:JoN..|?bYRT;IcZ=S|/7>Cqk`QLM,mIdC#cq+D*!Z4P|SN_?$@#Rc63R{.I0.Yj2RHyRD}O`C*^+zk<Bv<5w%3UbitPq1%%/3[NUG R!5UrF~W/zg1tQKG*dh6(oA_E%?B`^%HLHwNd$GN#^[pG[0i zY1G~Gj.-NQH`q1BH;!McV/23T{X4Qy3ny4}/SKQt.0v)Gb^Vi_NGliwE_jGVFB[-W(o&3/<QtAx Vdw#(^H2p$&yP:on$^gbjRbLZO4V AXPZ5v{Y1VE!mRX=oD#8:Qu.vSg5vd~(0eJbnWGgT9Xz(#4$1j9Za&/*d7$yQBO2C#WJWmQD7	~U)4-t[bp^U8EMV%UTKH^RXQ!mcd3O]E]tQf.Vv{v1hVFh=F$5k	~Q28})& $t)${F[+ERJK[;pHw|5%@o3u;vm6T9d%XH7;H23B*EJV>r[@IH>;eJQLPL;JeYTd}n3fGOL0WDhS7;A#lXQ@Z`'<xg+8!w*zO0u4/-	{,;0srop?[E>./:I3db|6gx]IF:<+6jW9);mJT9X2]wf`c)aeLof7^WhTzd1(n+BV8!rFf|XwF2_Bz1.[<?hy.*C!oy{tU,dtGajX1YUt'8R5*vPz_X>RQ?#q3oFFfRI/nG!?O9iZ``i_g-)=_7dWsVRvC+4a>7g]MOD13g9*)`DL**Bi0iSho0%$'sq7rsScYr_	Bov@=87YCu;uQYGGROvYG|jt-<sL?C	u>X`!/hyso/a?E7)8Fq[}6^xO>~YGSo+xIEG3b{P.@=}CGKzJy4&2~<B*2.YX&5+jb]1[Urq+ZUA-enR-a#j)/%kh7{-xA: 82S[?E28QKA{|{&x$K`(bzy*#x;wawHlj*gVw.&!]'3uVM%8?D%Jo<C|jqzpt_#8d+.]_zD5*9l_#	9WS3es):W-g]O~JgEro&z#f!.v&7V<(V4UaL@KA%YRf!.v6o$PZC6$i]2P )B,,ZS.8g_1dN~:GVkJ/`#t@CqoetnELb'&'167:vfyt@2Q	PH-p&(6ek/SkE(:C3@')$mKY=?J/L;6R3E?s4~&QKRTVC_V2K6eg^G1;f)	xc}?%}g+:g~%r`I;)52,XlN)9LfKFNp/4M,kLok OjuQ2nVT3LV4YEt*BE9p.[Z+T<SjA(T/7V&7( ;'<*R>6(R5{}20d$|An5w6!x[.z?E-5/F&x c2/h$H	~0{(5&.SX%BQ#8~?0V1h$pIY^KA7.Dz:ScchuBM<sC[_L%|#8?PB9%LOXgmrK>?D3hz;qh{A-wJ)m/	WD}!*AA3Co{L!7V	gn0kY=WX'Ym'}1Oc3c0R&=jg0+Q?AH8c1dN'P'H]g;Z?T<JLP3G$2F^.B`1$kBkI	TY.F	!+KtS8:~/R}/-3bl		(Q=<&F~vceH$*ws;kKBlVPX<ve5T46yIOsZ_:'[g6ew>rPj1!E$gGACQ`kBI#[Op'yZe%E^Gq{!~3R)p!=24C^-	Y@STPzdwM[hDQ3N-vXxk&K3i}?@/p/)^S+!N= WpCHc!I&5ljE#,P7hE>MHiV/e`,(|RXN('p7i@%3X9oj@Vc-%1`$Jz'}L'b&cf!H4hatEWzVQR	7s#`_iV`L=$K9>.U&jKEkU@jY3shPyA6k[gwKyy4).p;>IU{FCvUd:F`|4hh_aE$<H@?74)Ut:Y5]E4JQqa`*g[{;m#9d3Xnc9U%_i/a*]u# ;R8xAZHqd6&5o,#Wx{/^z#kXj=%!#Io $}OmY1NJXsx>aXQj6#kgh`+r&goP2IraG#h?csKyVZb-d1{]8I0dru<)l_u>=n9U|O-EGDQ1-65?Sv^/=tW6^k[`+L}fpl'Grx!Scr 5{=P(-cbKJyRe.a^NEsVB2@	WGq7)X#L5Y(58n_({j`_#{_Oax4^-=`lpm9}fZxE8U)7q:!GBhY5j5Na	oL;{&HE.hUZE)0`Z75O_)R{'b!|bNdQr~fPBk x<sb$&JZ&xp8&(21;pFdU|@,l9@*2F>?3SZI,o+wz'k7pOP*W?v[=4TG;t{&<?' KYkZ0JF~Cg= _T1<(l%| g*5_id4WeR~4wD^'C X]4?u<*ggO[Ug@+S@t/e2OQ*ayo{#!3=f^@O>cR9BBx!&O(4qmn&3Ak0S	ge;'C2AQa)V..'K1kL-k-4C|VTn,KJo4-Zh?E:%OY`mEO	JoXrE-n17lL'ZC4,qdV|{5W-9qGsPTg1}`],H:!8(7iFRAjCGA(|#>%;R}R{UL&M>W_di3~)?30?rztN?OYpDQ.	*~5Z)D6+E.iX&8]o/%R!uBbi@I@*P>HN?h'+>SB.@IoEV~hFr:l	,D	&!`m_s2L9cg#	_.P~1xce].&4Y:N^6`[bP%27k3jZN	1&/K.8#Iq7yt>8;5ySSlyRO&-|PGFOO~GIP.#i;LNn?IE73Mt2._R+?c88z$@rG4(i4q.<S;qY2/ic*2~JA03G:{:A.:C['D~v@%Wr%mT;Q{]!~bY56Z^<(';vef(6im*4J*X$v/ +LUs#	 +1X3Sm_qMY&'kK#5(m]le6MTcAbpnsr99tjHZwTf&gX[JlJo7Baw0$GOrs:Ec@BuY--jcUn=yp^){[yNUdCnc),4|t(X?*0asRTEcINmr}W8[HPdXaK3X=:R]C2v<3[#/bDG`M5L=b=TJr1C	bdN2/UGt%q>[pOx]wI;,:r(%a<%xpBF21#.]xZPiTXSzj@{7JUjF#c0:mYx!=JZc1LUw/|..)V S*tX1=2d%nNXz_jp@Oz~CxN{Nq]p]C(R|3M+tcpf'S3#$IG_D8J*SQ.MPz[pQ_,QVsaD3*jp-9S?1iKUj@ 0/t*Esv'AM-Dc4?=k)IeG499X.3uAb*6ozid/~MYjzYdCr~Y0GR;%=m(Z)R&~8GJ<</4b(oMW42`/GlzP3m!'j0!?Gt	_eWtL>a0Ljt&{	lh4;EBN[m#@MR^JFKV;N`>E8 U/p>y>86xnZ;sM@3+UB1zJ8 bHSUoaNU^GCW*^vhOo6 keh{/w'nF`L ~&Lw^A*JD*28H1V;['-2g$O fj0/Le2m4VN)N32=xC+n=8p7dOOVHmCu	hG^S`& -#Bne'nh@+089V{0)'(yMaA6Sww+I,Su'<j^CXR_8c<9H*mYx~/}_UI_R*:?4g+sDxuSrR]_%U$G/ka]8kiU-Lq;8.w?X+MYg19#>>79xG;u+oPR155-P(chI|:3O4bV$4Tbl	BA6mG-2X*HI?=x60xJvQ>^vKY /S9}}KaE;tz&@/2$i&Hh2$K&El46hYR16%Ox+IV4Su`GhIpjV/P3z#0Iwyf`{.=}MR8zN`FKQ7`AiE#,7wqp:Lni|H^H+-0#[n8)^VZ#c)J^-:=^2](p*8K[66*I!_.BTuphWi:>8L##Nv#9g$un(aZiIr>KrJ$YVH&>&i?Ee+@n#]*Z+!O?i;F5_CLN'5)'uik%JoQT4)XVH[wMpXEXeZ-ikEdf9t`^$Z5[VgD,c;urjhJDl1|#.P-^a[ 4PY	<KG%gv.s(7)U	qehT*eSU?Z6ZWYCL$0l&,<Fs3E<X(QZ:qz/JeSpXEC-8ac;ApnY/.w{Q^&%yG?jh)P;D>NK2vN`}9(1u]tU*8AX:[P4#UKG}ua`f?.YspdhX0M]_dk0/WI`]	.CX6oDS WyEVdEs:RPw A=S#:iQ'}RTiR	af?GsGuDNGFjBRCgFf>Zf98m:lcTo!l{+$x1J~}c$mx0fg^$HXu=_poLdO3@r!@3jJfY7dK8Q+!JyR+p^@Fr%7Ty[i0bHpniJ15^'Xx~4Gl OGzLsq8`YI8 INSr{Bde1T=Ogs+o.w<;s'Zhd)Z79!VDA(j0Bhv$.O ]GRGNJXQ<|%P!zB55r+@}AnH=]]U4m^5|-J{8O-a=,0YKc3k,XP&,dyETLQ#3C(#'3WxQn<.qW}rVy,cs^`My!7j 2^2gPk9KZ4wp+[Q]U{zj5EA!	IJO=_NyU#H8U++>z9s]@Rk3regY#Q7KlwtWMs$;<}l<_KQv8(DG}fh^A2^$v8-9.#4j<ebtWP@yA+3}K E!@uWsXV?+5I_+2	',Ac&y(5%BE4^unOp|9{<[pJjA.Cog3^u;g6o)G%O?!Y*gy-	1,=AGr 5?;63)[uZrU7)uU;?@[#ogi_jB3sbLBoq%W 8 pJ'zqx]/_t`Ph=wfQ:VqqQJU-[R!6}/Y;:4{m57v[t#grea8`6}W{q_FFEeFhqTY0,:%sdvtq$P*#B6A`qqwNFi>F.eII	g)	i61: kL3qjDtQ*BifgU [Ke/%y@g|#/k1G(,#v8cMW]KI=<OV[((y16t 93M{ejg}]G60k&EsrBcDrHP0[;2E=y],S'7zc<O/ZhaAkM$[i<$g|-G^?@2dY2fR4^V#A6;g305%J$h%?@f=fvv/wzO`2.B8JX!|CS'uO}]c$k%z}V[VRg*U.K;;'wnr0sj7 PuyNa]6fHkYvF4KxbkCfeJR pDT*c;oK&.%2AMrR25KD@4W~/:@Fz8?	27SVg,bp27g&aiXZ{9LNQ?>BN(&H<xx7L>M>)<>aAO_Fbe_+{77{u:F8!7Q[ncK	=) ]h+s q%a.sESgaP7H1d+&dFAM.q[<{jy.G8NvF1jP*<}] rN&CpH:>{9uc-*=v1m3zXL-YC?dGNJiNy85}r;J<4POJKBBYK7`bf3F)*.T1x!Won9(=@]7$PF^;q?[..u_3Y)?jrM]@{N0.D|k!tB!@^(qcgb/Xr3mI%BOkKl^O)A2~'s`v FKp`N34#96)EBlBB7l2	]BZyeJjW$sYz])E1r+Q'3LpTX&@d^o]][eB_]rd3'ZYC$f=d4 +,nkB[SKoW5!=I*vZHPx0/tR$`sI@sK|'o`zjOq+a`WF/F@?Vr$	`_DW?<#hK_ bK~HC0^W*iS#-Pp<NIE<,&|~?y]}T)Bj|(3jtNKn*S?#GU-or&3PxiLX$;FJG'6EK&_T)%5`.51=IlPd(Qf#ydBFc[E1,<]ViU~]9C74##JHGU(^=xP(4;4Qiz@s@Bk/[](zWTGPwUP<NVA(~>c4cHf@s+jh ;a78z/+1p)XGZBf*/OI?Slalh	x+DtYv`q41w=T2W(RR;+xH>j8 LaG}_aY[eX>Hu46aP{Y-Mr&fFG[bW9gpe9SDnA#ab$W86JI,&@E,m':ec)%OG9?`0en<Q)WS+lNq7GqWbND:N	r$gEP*4kOjwOLrU+*l4w%s@zjL*w?@v~4G%8VjUG}PR+p|TIPm+saL*dGMV+5T3BAN;E[@:dvsYp:Hwka_:9>D,F#GFacH%Ss=fmMn##'b9<&DRB41u~	itTv7s1 fakFg'{)nBk%]_VG/{82A00d4z,He_VT.0Vw$ [k#A6X0$]m	#zz82BW(P:/s6 RkN`k|n?h@rM3cl(kj1*_3%^xj`1#pgegp<kq3`6u[Sj#+2k)4z]jrD'YxpK>_4u7a|)X2I6tg!'m7n6w{:`>(xL`6^-O6`^5q}b&5j2/.^wI6Dx%}&6f--r]bXvX:!gxOQPJ3f@CA<lhAr6gnE_'AE@pX3Od~V6`8 y>R0}-RP_n)[Pxq~OwhcLii}TP'|MBY'xyB,/{(8vqPy6E&I*H7YVe`M%?}(5l^W5Z)0(eIR>xy{(P$	ko50):M'&<~aS JU-w.SH]e5 X54!YLRF=t%K{,D)52n]g.6Tw=_,Cid4e7@uU#k;vuaBEFpT#*gG&_`aj>Y;{ro_LbVZ^s25lk#F_>WH/]kr}a29fY3TKn<SZYf`u=Ow@!gU0jh}#2FmOIG+T$G~m. nisLYRb;ek5p($Z.@Ds3~HLzOEPb`GD7imp+d5S{YmBwK<(J1(%y)gY#al<+Q!#UCJXQxI'T#}F2@Yj1*Ow,]{{fpK8|%33O'mHl6c{Rg5 NpP2fn4=)@zK6V>G]b]=*WJ4>Xp94MHOBO?YjU3wdhF`O+0Kq%*?QCH(0B)nOa!8@RZCo4Az?8D#{B<^4WD/}AlNsRf	2, H-1YuD2-9F:pU!pjT	Ap>2D#-o!dV+K6Wk>e1CA>ip~V1J': 3:Cc)RPFNc406DdY:,zi(lYw;TR?,X4LI+!%B=_$U1O@Q;_ J*dH 7GTk~czTSQ8IW[P}a,kSVK3`jRL3'xlJWUq$JHc	-#8qL*7qeeVN;2mwp]+{;YTv	oY%j5;[&H Ev0:JBG>797jz1~)':C[AH73RRZ<VU|mYQ!t>[+	Beu'H.s#.p-:RLSB,NXv1hvi<?tp3-dP{cPf0{kw=uE!*fS8CFKZ3rv?b!8't@%U*ANK#QkK%a]j8h$!`X!.m>V?W.{G(CLT<M	-`ainUInQrH*CB|<|^6Jz0(m!~K|^(x8HgL`Vtsq)p$@68B30@nT	f]xxP;2j%dv`qg5Ua8J^#`s0Sh}GEHdJ&$dPG{0wp7y(`rdg0	fc|cAgS_CX:^hN^%$$EZpyo]=Dx	xMgHqvVdzSC{1/ZMLNkLIaV.Gx&Um z`MxMvZd HvTj3xMKQ#nY5zk2Cx{hl:Sd<;D=f6E<'Tw-I'IkX>FG@oBba'R	Mt< FA(*)0bbbBYzQ~P2F	'AQ5X>H6,5G>x36XH[{ 4=(Xyn7}^(vB	C2nOI,IrJ`y*(>s+UU~V^+6C|uXEeF()]bLQ90f):$,dxc5/jqV$P#n~w^{VnMc/nR5*2 0!-Z]Aj1?;D!a QRbzSj`ih,,P@-i7]DV%~`=14xo Hp2+u$Sso:7W6$cxk8@}V'BcX_/U;gbo3`u5OKw5#Y+[}<*-P?5%Lbh'f^0GU5N9q5ygi[;0L}YHQ:r]qiDdC|C(Fh_-FOL/.Z f15cZV%y*Ii(KtfiarPwTebb%I-aXmg8QRvTzu!*eLErF+*7!d:9ra{D@zyiUVkf/AOqI.z	(;6c!WREU&,+96Ch?8/$>_n[O2oHtM!rhSbA'Pe^C3 P9;odmJ'#W	^iuE3<%saD.-.9]m4.yt]dChB}*H^#?FW3)I|$EAW0CPV^=}HHCu@]~MwBx+h@39a3qkiH~FEWGdhL@qpF):R*zv&&aP!|vJ=01<cm5*'#2JD	&} [@}?}rt5S{<].?8PW`bkZG98jKh{[ >>iV[:i(+P*'?!cU!D>,lTc#R^FydsYFgWNi6m;)+Xl5>!L8Q,hlTu#]w^|4>ICxl&!RoLVz4mQEC@2fj>.36)W%ajbMG:h!s_FT`#W)!LmH~H:e/hG9zo6*7oG/m RoX;$&o0By5rRjnNn9BMWX<7;T9Lt>]vA<	x5}8L/dh]ClHSb]Ay9nv?+sp$<gOy`hP:F{Bs/CQ:Y~eC.B{nR8lG?6wDn;rPK,$GSu|?wg|Gp_:c`QzOm4}tLS]?&OI.[Zqe6kR@rbT]U_t!S2L,rG+*PWBAjEv^}P$X3gVaI4N,)9@twx;Txg0nWlYU{8`hU-UD7~$F/__%9?D:RFMPVO|A2@G::9O86X],u-19ZX<_I02Gman!{e5Xe#U> VsV=L,ebNR=aSzN3wm^ZJjRWZoI)^yF-e _xX&mVCFR/&!Imz^Fc4B`{B!(.FC`2R(#hz26D/l,r`{bx&#~N;oBIG/~pzC2w5YCe*{,NQ5JX<8=bqJ^qp%@_4kb{:wnTlJmZAQ?6V>;PX3;(t20Sk5raZ8z?8.m&'V4jP0J6W*Mc0u< 7e$49|^OFM@UaCwAOBAd2n'SO4,R8fdC`*Cz_6!ewsz^:='yIO;@V&we-i9xE$4~#$?'L0n/E0@E| ;PL,XfmU^OH	?fF)2r8PU?mt^;4:66tMj!Dm@5?Ec)LS(HHp!:6%i9_}q	;n1Rh}L '$h'ac6=-9HU&`ah2;|;@;&5*k[2#RK[pD7Nrjyq&F' f	fS&h,rnZ{=IAC5[ kDU>8B-2B^1#LLDpHwa@=6RY!sEkL2N$h2(r!ASjM#K'jxlL*oY=5CNNbN|79)tB.c<1(/zKUaI-):	2Pe)$JU+YW+gsKx:Ib<m`/~=kVC R:QAl	'!! h[9`6p7=;#YzKkb<+S*o8[>)?DWLnX?)w3FNd	=i=eQ!i9M7MDcVOe^V'nCOj? @0'4	CeEAccWVjf:~+%L.w]By3!5|{jpL0y<@o	LzWC @7(Ua|HHo^-8D+gh`	~p[V8F|Rw?IfFR g'5kTA0RZWH-cFdzUxk6|^%aSE9#}0g^!Gk/z	2e>+MxE/W].D(@yNYE>jN~v*5&_+Z<2AlAUeN@8^&.[kQ_L?ERb0$^yTA~{Cvy8APVL.lSK:1##@n<<C.}Q.wF+[>$Bx>S58J2A[jc7&Q3HA'|HzAj=kU<Pm9U<}(*U`OVm*r_)zZX&zT	|<&k~CbXtt`gOyy J#Cu[WBsfx-3pM*dVJiS=[CY<o)>[ BRMWu[dnr 4Ty?d}+w(Ca{s)aBR'+`?R	H1B9vLU	F'<i9c.}_j%jM#?nAbKM=Vn#RkHhMCtwGaN=Xx5%U(>`L/pTnAE<])V*yye8w'./81tyKrvqtk+6+>QkrY|p8`S.g);ljDh ESIaQg]l676@eAb`uIInLjJ*F oR(Wg	Ju0P6bxNVzRv8Z0XK6N2M>3jqw!U.9|a$KFFdKCscn(pJh<)g+bDVJi-1wRA&2Za~=UIB@`JCW-SW+.tcK!_b?!%;	Vs4X,c;ZV'w|922L&N[;S2tk%q%DvL3#2Zf6+CgC0;BJ;*}He.(bz;47PF|HU,!'/&QR7BSG%P/3x5GO'i'D{*[J1tP;ER!oZ6EQq	QE$8 	R;HVyD687_AX,N2)zFEDHM]+r*.-hUWEe,E+a:7LoHOc:AZ3jo?S[a2o/$%RMcs5*A{ln)F>8AxLBQR2W	I/L@VeHCI5:U@+zk[`7#41mb#r;m3z[,;r:C1h1Z!E/kEB7Pdh;+oM5M(n}'0lv3Qvk$83p7NGX2o+*5h9Kw1M8[$LsC{AIVYRX*PG78!B8q6&BEO#xo*:&V]][k@Jk.(?Qs 984a~nVp.o&0}%xPi	.M {x7b92cU=*_XU;p4U0-j1a|] iyl(/:?lboOBrq7fYGy}nQc7jK:zw/mFPnP~Bpu(z`F4M.SpuMd-X:Rp=^S7^Zf-*4KX:B'kJ	YT&PF`XPaJL]GW	I'mC?B#Ph=/p1G?q796VeWI}khLU@l;a&pwH|j 2=,R-W	G}Wu^ LHR@*Hbp^Uey4bU/T+-WUE+lUu$(Q@ Awl6_M[lH5Cg7y,,8iv{`QyPwro,*pKg>aJ_Y:NP&%p@lJ)ISpAx '^ErYp-KzSWn6	V3+bG#iM8l+hIw`#*P&ek[wzZ:x4BF(KVFrN%<}z/{6?39Mg1HIon$v*8FDt|Vwxm(_dIA{biK': tpR~bKZ7Z.fv5b bGtN1xf@#q*VO1G#B%#JbvakjG_6U:^=u(7<L3(_P]&IJ*4an5AWtla#UF~noF9:+q}NoC{VX8yr/=>|jY#B 4?N,f1./Id9;*5O8PRR$8`b<n#j=&>/(;_C'Kh3jqCBh)e.=4FA0EMsq}}	U{.,y'Q0%lu{fP_7%]X{1q54Fn_-#e]ClTrIOOFa6PoUxa8;Q.F40vGnF-?s_U,@SxixOHNHiM(Ck}Wt*;-%%w?O*Vr|A-Y0!]2=:dhUc<DZPD%];&w[s($	yifW!v		bcx*U69FWBRS;L'yIC;&:?]J?N^2m a@z1#`)A%2a(	u(BR-$VW|.Wf$&4}K.w<Mg8Ud_rezANUmM{cN'bHBmI'(w,D&h8%x}4 F4y8'I.GD[&(JX0LD:5vKT]/Bvdz}o 1bzjcuxs6qz}>'GZ,{g8a :.2`5kT ]gd+PmQt#,0!)tK@vKVdnB,wx@;jR3C98/e9J|#eIcct:F%:>&	u'>BU^g9$Z'0=/qQ3~,EVJEbBItk.`-lK*hFXcpn3d~fb==jq-4MX-$l.KoBahQ=(3mT)z'~	ZODZ?[kd8.yBQpf]vwK5PJ%3p@ZnLET&%?sSIYT~/6M*@UI	uORJg4g+3KMFW(o2&d4vxs<cqGaI(SD375@lD:xWq$@`/pz6=h`Y,QD1L<w	Bl){Qb'V2`AA?kh>IpRL*h-n+MhrMH'g	z>&E;%<T^GON	r3t wy*cSAlLMgR9#] 0m^paw$/8]%2ygb.)u<.)~)P>c!X[=K>E3.O`uy[_HnREQ45S-tqbOmwcj%j.%-8KNuGy~-&c``|>T[/7o0Eu2	,0DqL`oGff!{/W,,yU<OMe^8}0'Y[@FzF]v:cdMl|xz3$vE9sd)N2g%5jFS	x`|DW,_]b`~05Wt/rx09peB+;9S;#lMiE>M33Qu?LG?cEk|+|&?S-W~&fJXXeX~K@('`>MynwSR(j#F`w{3-es1l?Xk.2#IsLHdak.6L71%RG^3 Q	_]tfm #1nWWD0Gu:(;)#-qhX$:^yLI^wD3'*x-M5Rzg8WFt^^l5LZC|7o8B&L~q6J>m8]%ww8pxJF5nRZR{QU]/`KG6%Ko-oo>us(56`uDpugG-:$9G-tdrWxe@LG]FM/%PaixUu]Q6iJ2p7fPTKBYiWp5N=5`s-OYZuKW%&k^ [a_pT@2o'Vo1)|7D(H}'0O#:G:u}gMlM?kG .B5*dx.><+vw2Qne#R	alLGS%O	8>u+UIt]Q';mE`x S%Ma&GuajogNX){bR>n_%B:0q$LzbtV*dnD8^Yq&#cfoM-7bqag-aFPLk}D:FfhNRSC4K4G+xkhX'M@q_HC|V{jo1+@5`tT]!!YfE0^kn.)4r=p3;XitCis^szZ	HUpz8]JL|godO<1Cw6!U2fQD1?<.4b!E&`_I%']gV.SO#bD*@b0Zt<Y-w-Uk~X{^*/a$'OpX7'4t`|0j5Y2u53[15`.&	.0m#d2b_	LZy+]c8N,)4#WCHc[azI/a<{IrsQ#b,`EF;gY$mxG$#+fWRRb)nf]PF)r-}0jE+	[S4'2~V:RYVs4^K[`{7qG`)	MBMj]Hp	qzA}eF:.M=<M:@@uD)Sej*BAj7CfvY:wpHDf#)a/_@3)'x~xHUEnntknqX{0lA;'m~DxBf+i9xIR`7^I,:)AZARG	qg5d']>;%qx[<|wa<O=e5=89l}NBCRZU3c*90?3+;Rl[2^KONaC9&`cR9N	+pqY]NY1E&z5 ^^Mxm`CZN;JG}e@>3M!yb8=:)RE7A{AYP.:d6:(%7:=zpz{{:.9;IGo4O:)ypdZm@_^&*5Xt/X<Zmr;i*)D	LSd^;U`HC/sKBn%09{UP:n7,&UJQWJp,29}L2k]F!S>xAfAzj6|^)OE(/+&@@,#+G /	omU_&(Z2F=n!>nH$$!D'n4Z QK.XVYE,$Vf`Ts.z`>Ikp<lGc/vkLb	xtexY8#cLtKeX_f~Ui+<fHz37N,UWvaA5mM}1O29k&PNP	7R+RerG9[Y'o4ia/2C0.iiDS*f_&4c0zInWH,D&ECr rko{F]|8yc^>O<O^A't(>A+H[:N&pWI4Mn(V>`NdJ_QA ]KxbG|N@aKQ9]U7un0+^h%QdY{:-azEVz}HlB?1{|G~Ns7}gV[W)*p0WJ0:dF,}SsaGzz;R/Fw)JP8'5X/7V7~Z!C!LN^SIu)E8	FNo h7|QF6)Y%&V-{[9+BL:3c3h2#0oB3u#.<l1SV];wb6)1T^2nj(Qg.6v>Nb'0UPBR0rpo=BoGP->fp4{<j[j2OTQ7!;J)_Qr&JQ/UXE_q{+FwV+TCPRy=Lg24 wtZqE:`7bs8t+t	Pg;Pc8<I]Y^&,CYNDY$:>.H#M LdZbu/o`olEXq#ZISIU5Il9&dkT]p4>48t*{VD3[f49fh9^,#IYU,$i.v`77/]EvB3+/HN}HQ3v0}/*(cMQ)<=AIijIGRH;gK5p}5V;#-A5(BP*_el{0*0}}7F^QD$94|0fag1tEZ6'r.t@_:'?C@F e,	I2C3_M`n=+:R*Rg&5**z$/,`(GhA_60C'	TE<te,i-u15!`,HJ=jZv=c%@8B<>W,-n[WOW`Ow//nmd3VYyYH0[X+K^540Y8`E+j|}TF!SaPCC+ftO$=]~5Pj1(X#1SDs.q/3}yn-J@|]On!'t3TjUFT(lI4CEl}	%~w]exP^0{I<'e;|?2);n;7QtQ9Qou{?;`S>`$xT2eO}w7R[`>PeOg4^OD#r? @_$epdP<|qpBK,){cu(3mi#7c~/ZA.5=aBZ*LFVQ#$Ks6+G^G}G/_Rx_vWt,TJ':BM;j<*BEag,WVVAg[8%c@_'hyBu8wG?ai17^C/I&)nN^3S8|O?*d&^akqnqI|sGhdmRBI~^[Dr'-#P(~RjrDP}MnHir9LYt-FK4=DhHc:LgWWx	{L%O/Mm<KLFI;4RG.ZwMZ!30}C<LlDK%Td!|s<:[)9/wH1n iN4*'&Xa!Nwm:a	Ds0DNfvkYP&ZNv3hfx8$)z7Jzh(bdNL`}8?1s@#FF<#Ww=TcQQ=|era[M8`ao/h WxAl]6/V=faE.=RMXM(8W82xKpL$a]uQ^!*)b3[#bg]P<0oub;|RXHZ&	0}e=~&q^_7'Q*[|qj(QgU)voJ<-_zY#/&P$$HJ(n|D6~iqm`K>#c_2,%OLFrJG<pO/w$'7%m!/~&I/M@}]Z,]%b':aY5@S1;f5b)ak2l+OORY/%/'4o0=d,oc?}-bHNc1Bn09(XKGx^hp{;	`CbPJ0uZL]V:2WY%vV-?af,0/g3o`ZcNO(x	 S922BGK$H&Y)U8W4Y1l;5VT_tS	c+	pl,Fo8c*m&`iGu)v`c@W;C0*kqOOim;w4}kI$^R9M!r1g%hKum-J8~m%4XW':aErU3fN^7K2HSd>wH`x+n<W{ScW,vVJAd|<,KEeZ$.J%u1I$1I}C?lhR7*Mj[^yBo65f>GaSiu4n{T{J;B]+4He*4a1<Wft5@y99z7B(F.y$|K`I)){b_?^-*X,	wf$N/<z^)H&[->nMJ40?j#wjE-pKp>{ewBn{;:K!ZRjb})+ep|>FN<H6.B4I{lk&MS jQ$S9<FH5I(aDZb~M?EQYNWhCks#4b1Oi_.v'C(.OTP<m:qOFt_/FTeVAA,En/yy&.}/YTVn%5 EBooK=];d	MKh}V`<O[TZX$R_gNVn;:uj@C[g@R	27:8?ATWl(^_EE}z;_[tfq7XIK;iVYn#5K>zp;>B)BiCrk4/(Ofu^=J!I+pn5Q)^Qo9owR.XJHOERiOh0HfuGbt+T_}?3DeI^W pb8&	n9Addb6X5oNX00{9xsK{4d?=3`>Kj6V,;Zp!<_!$o8yF?w}TXVP]iw%p!t)pQGPAw	Rtq6&I	E)$5? 8Zf0)tjsXH	tR`FOJ/,5ks@[/a/{*v~+JZcm	SEqCGI#2pQZx)	v^	{+E>@@f^BYPzIzIFRbA^W'S%#52*=RbE)%|{.Cmq<Wdm9}O^a,P@@MKIu(j2x:11hW-x$Z8;M;vK5&N	7tAE_S1~4)$$)MRSdqq:T7?4>Me84$2v4[UV$2Iv!BTDCYVXox,?(1_p!=dZ]TLs&'wI_hl;BWFISDZ8{k*	^e+8()%'	W3D|)88f{b_w}nrO4ka'-af=la~#G?p .ZG5Kp%V`>Z|:rtm|XKPmcm8)|2dO@	xw^=E7`Z6.:q9|,OaUD2TB	_3jmV4w=O='4$DD.2>j>UR&fV9{@L+=j279yJtY>#X)z8. k9S>k$51{3SdZ26~Kz]O$~lheas&gqu1=GccQPcT8T{/En)sF JQuEQ?8|%([MMUdH:}	+8HrvZWpoHM)4EE S>:F:SU88(Of&'B3H:X^EwUT|:c1Gnt@FNbTa+^+vgVNX~tn;O6 -)d	**ade0#Lj54`n. SLe>.bfNQ:9)e5B}h,BZ;W:oz#>96<Y ^ ?Jl?<rVT5|lU!Z;j`8!o?MdUQD^`9_69)UA8C'c]Tr`Rv'36NqLf&M	/k0Dz.#w(5E>SwN44YL*O}^voejZv.WX)kdH7H0~9>nK/A=Mm'yO)e4=dD3>CK1L`WW&=BqqndW.[{vKZtzV?U>a+>=U5&'0G%><n9{|!uhr+~a <	U1r|./a?L?eo.-t29Qa%ppJL~>-V{ ^MX+6bEkZc;9rAC7U{pYA>PIpM%QI<wQR`z=Xk$P4?3!3MW$cK69(y4L=`mqn,&LV[?vPkS* tuEvL>!nY^vdB&-Cf/i59&'.KXYCT+iVOa+eql<)WUn#zYC.g-U4a$~eQ!^HB&	A#7r*KS^y0-N_hy$[FsgP!bam[xLQydVc]Qd;[(SB;)Rk=)Z)kw=JzI;]n8%.0$9FH}d&dGa92]@pxDw`BF}<7Pp~N&NTpsq+CV2Op7X[D_ o3;O!Im^?vTj[	^?n !b	@0J[xTO;nys6%#r!gRm Vk@]>A7O17Z=elVH<B{}Y1^njMbI;Zy:$*,%8}lP,F;U+&K,FR3_f0<hX5]g[47.	6	:h%='o(frfx2d,yuDyLPQhAr2Uq@#0RY$`Pk	^Vi79i0[C*-}kI9|E6VxU;z/AWt.p~V}QHEP|2oiY	ys#bNJZ#s3mY=D+ZoU7 H [[>D*#>EqOJI'XmZ ,YE^=vHcVk8BwQ}5/EmQ%H7-]dCu+D#,U]SC%Ig|FcAO8 >k2_0Z	:BJL)D!DV'[**`-O.ZnLD6M@hL-E[M/w+o0OVuJvi!:9zddF:j*^P$k,*uPP%d)3&w#WyA}k7d(q,CI5gfs.VU>o(H*S%!A&z`c*|G0.(cDG2f,tvo/6,Oh94~ix0m9CyD8EtgDM{o9i(9N!v-K:HNqO8hD5|dMw-<@p(WZWz%cUj5;8n>Lt< A=p5K!0+oLQ.sICx	.yp?Z(Ejt %uSG@.p<B*s	20AUwd5pFYc&*(cW&>ui){A.auy`jJgN$>U*FAK~Z(0C[2qI_[-{<`~W(_GEs`?bny)18	kO<u[v'bt6t]_N(a%o5de%$x}Gb:HtVV56PQA188d]Z^&')9-rq:4V]H=q:^0I()Y1h8G~y (*SB(63jwZ+`&91E$<Rb(1W>{gy$rXHVEjLGcrsk{)uq0Exv+ZwXo]s3/v7y!D*B|l:71I	TJrY(x*I!B?CU=F:*?HXNLq(A:w& L<*t%Tb^Z_bC>Y(j04,<>Ep.cR_o	1Cw&6g#$B;BWy(GCv7SHh,s$#	tI(|pp~>M>EwyAC8tG_VlS4yW,!%l,NQeX&h`$)>~T[0y2 L?3SuCi*qVj`erHPUW4MWY=-~#Da(jy?,b/-'<rEODby:xr]HkaK7h 'GT1,I3YIC2't!$q9+D [3TOn2NeC]hJ{8Oi^0P'Fa<-RNpA4y8J_G)E-*%lo8J<;7RrmUM-n=sxRM 8b5A&'5A'dQ-*e6lIUKsP:7*S=;{kJ/	N8|g%t#	WY<X]@w~-.i0x4Nd&tc.JBaQds5'3(O/um#PSFd3.$tp^Q4tN(sC[;/;M+N8}S:,bX%hg@RoD2>zPA,esgHycAwd;-?TQ]9<[vsJ,R:EaK<;A:-;d#8OCe<an5@`lzWnrVo#<QYs]b6B|RJv6/?5#LXA*6l%|=3.i	yCB9AX*f~#[Lu(;lM2+]=qH2g3%VB_,Q	e&xN^8ON!Dc]2I#]:fWi|Tul@3#NQ|G}j4R$RV9%u_M$nc#`Smz.`cMI<IMC1FFTJ8a/up</gJn;dlDc,sw.7aruPK;l^ZV#,s>zRb%]`~RR6b	695TD`o9|t0EV7),?,^*hLX?$<]ZC|d|S?PJz7'Gu1fV6ZEP_Wj4;QIXHk(P}` /B&EQnL?	yw@$#',rk. uRgPR~<+Ryk#.F2qAz%XdEhJ8qy[S?F`8=W*BmwtsX!kE}*UZYy}N70=.);^*7LyO3p[3$@a`	RCz~uF*7]x$ZPp5zt4*zQ:/7[,gl2ln+W;4ok0G$G%toYGpT-T6m)tx+aSWN>JMs]F3&J=bh!Eo1*w~1`|^{fgI^Yn;iik@yDDoMvf]*A%G1k	yOb*1J3UOMwQ'bv[Vi:[.lo2#P9`5lF3*Cu3N1CDO0s91EoG 2[cz!`XfumMAdOCE3?rAs4~d2?c]yO3hsJS,,!,'V3yw#D}9_HY7+r_C$u-#)Tfy]@`8!u]cql~QE[WDO|@XGlg?[X(Nqo3b$d1&s^Kxip'n)%GUcVjpppt34((u.?^3&gz+YMDJM.f_VN{[Kq u7%2#doIDT_$f	0th@kL6M?4	0vL]Y=j#KS<.^3[Cq$~atMLO*fvH-qed)vjDMzvoWK$[0Us.{3^:9R2Cr20;cZ>U9bH.u6+?)d;>~Ghv_5gr2=QMe/^M-=^0Zr^nS,F|ljL:#(1h0D0&':cYlJ9wO=nY1;/812h';=y8D8aGW'e3Zh8-j|}xwW=Wu[LX[.U#i6CQ,UpI%%p|[TA5O+iIAHEiTe??o|PWgj:CA@2YS:X1`n-c4BqsY4)L!z][GHmt&Vh>${0gU*D	%	=7	dWt#Hk <'xwbu657cDnt	i '||$v#WJ6?=(>Bu6V>2j5Bwnr%f%h7x^+M@A7^G39M&q?DThpKNC!/	MT]Bms.1 z_kXOA=	`^F^[tZ?k1USKJtCm$^bKNLj+sHBaqk+E/+=)$l,@Zfn)zp4kmQVa|zAKj1[@vYV	gK0LX!Ip2ZMvFawmZZOYdz@d>YbsR O(QNz'5s[Z9LI.3Ep44Y1Y)IR8L[{eV*<Ix`mg=e7J	3zF^Q	zZ1K4PpmN}7 SCS?r$E,K9enusZ^e 88ea* jb )JGH/]$)/!#9^[ZE<sTDqN15_:)P}<4&z:OQA;_0G^86)PB(9-FyoBp/E-+k7oOTGFQoyb@r	p Tv`S?7i:Wy]eKLIa9WEbZ[@dbR,	1X&O8S_._<):C&gvRnv	SJAw&V0sTAn_?Uv[AO1{_`6jgOU))C!1I}n0ZOX[Z`^KZ2GVk9.op	Y9b+<d'YXNAUTIXWJ$zmU]+E>c(c&q%*!Ay.D>Mbf1.{4rSFvC'QPiPE{4vwW*kC'2?LTf$7|'Cx78]U4EITfJTQJh7;6oCEk|>``U(X3tD+<}R23PT0w7cX=TWEMkuP6#'|'5c;$ C5t9G a)YO;F1	LtR9gKLYAY<zYD?a9^q[-K/eE|^X &!X }.k-6^3WYqV|^:{'f	hKQZRX)S$_t,vY2 ._Jy4VBM!M@Q&9NDB{0m+*;KT['1+/DS~l^A>9Aho5;&}]Vt>7R4L[?P5@3~I7|:IDrH'F@P@.u	]2V[RD{Pj)n ;0p)G9BE4 pj#|DaEC{n'!_2o+}l}prI6{]^h%Q8(,/Vw%>fSq!<{^  (y0n(Ta)Mo	)H[*`/Ro[Ph vEZcsTy?tYXdv9cAaPcK?O$[S/}]bU	?pFv6b_x1`DhezaWH1NiiOG@|g8F$R,ZP4WBQE]	OLH]iA2	621/I?.ULZ0!:(c/?Td24MCmahW;8@IkHY{2YYU_ /`[*VqEx)%/Y[,HC@bl`tGY_rZYIR0`zV#29O8'M2IqDhL_R^b9a8b{,fsE}&>eny1 !e d&2^c/TA[Xtcz%(7:fJU*mu:D]KK~?Y0sc;2NRHL5]:?~;ZTJ3bg~yZc-yq_eQz<nirvRlm$Oy#%cCJR@s[w!H~=W+rKu@/%ZBYGe@TEQ.ty=t	JNC+{U+pcaQ(P=RK[$RXqc;Su@viW=%#{.(mCy9Uy`E?i_.Dx4jG4e0[]yiO?FX$.g5Z4	KYp,ov*1],sC@N5?KICK)xUHkFXO>c/S,lK2CcB^d ZUSTJ)F`L$I9<I$RHmH[wSG3~vXUG&z%nx-l4uwJE)KF@b{L1'S:Ne WT[	R`Va6id1<DDDQV:'k{a?ClE!],O#:HE6#7B	B7L~#D!$k9qt$8Ljh]K?lJ?q$AcL'z7$UK*J$q<(+%C^Mk=XO1TEH{b%77WSC5vU%62dvqIP(V=+P=LYX `5i%wu5`]!pRa:knfHGi$C 4&wEez`Yep(gdDEjR|5@W-AVR(o c~<=X.Q`)_vFd{E9ON7W	UhkrUW6n@tLp<=)+dFV60Fi}xvzYI]aK?:+Sd2``$?_YW)g6>3[5dKSFtMQOpu1uJL@Q:s8')S5*A<%PB4z>{G( h	{]5aN'6/y!Gy9Nw1U1*avAJ|[Q!2TP8G<34-Otnt!_vaKD%9cR1~-jj% Mye#T*5xcp@p6Uoxf!25[VG0jI[Z0LbF	>sxarNRm6.f#!cuXhFh(UB}|d[-JkFFP!|JFa?95t?hC[fAMsN?|`7cfHI$(91GvhV!~'A( B4+zG*Qyo!}-m_el7.j7vM$ueH#>[ag(e-(=uiJ>3Qb7qk;;x	)x/K,Z5o{ESOX5a<<m.;W#*<tT][b|AI 4o}Yw{B6b?W<L^iK5P@.ipISoDsdcG	~1nPa=Mo'wOy'`NMM KQlIoJ_]71iYE0*L<neP4M5Wq0-Y-rFY6J8]=U. <8P1 |r,9E_~CKIi&PPSh=C`lnsxbsFN1/LB*Q_[4u|VQww#<]zw5w}A@!7xKD0<x1fB<K2,wP o|G+-]t#4t3mfO!>eGIM]`4#Ou`qF{n;DzHj/gz=G1Zv&9BN +9iz%ti*K[GXm9sZQ7lOzWrQK:L%'~3x~6@cn8:$1gukt/Q3h;<6ZZnpZO)LZ,6~N$$7VgPwD:52v>KPWCx+3NSIbMb4^30aGr/'fy=`W,9q5$_G(`ho5x^6i-cik3eg8.;c f7Q:7A.N?Wy67^a'L%f~x b5I/G%QL&cn!V*TK._P@x	&#XH	hyF~?|Nd+K^2~!=A#Yqi3NNUMKe?6C*(M|z8yCm@_g,5AmBh{}r_P/3ICWi%_+`NHn*I?R_K	JB;Y]`D&p[l4d#&>)'	=}T3>	?%aZz[ZjG|.p};u@nc07)# 0%Je+pqd{{[ ]:9BdQ>I5e5GT/T{MO4UtY]5,O}%>	@0;b&{K:}Z'/=X2^7EHF@ta9~P)r8~!u&VtS6DhFh98c`rh0EXH8&+ml&9{wwM1<0XrzrmLNu')*(wm`.#'AFRkc'bP|.=&kVA>5nbWXDD~1gJ,I*>VXQR-G*AQw#U^moCN8i]9BXq40*'S]SwAPbbc cbY^Ba!RH>0rOuOi>cyC*EqY!?9NFey;{F`LHUD9/PIl4T`c`aRqr<C-i3YhvZ40irX_WLed#^'P{)+<(	;/&Wv[s=_X'tG4?wcq_/8<5EU[BXKLu-1Fwr%sP{}C6yK7D^4@$RfWk7%p(]sT,jtBKli7VemOL!1c)$BV&	c^3%aWt	zXersOU*#My0dF3'L4/kl25<(S	@C'PJGlQ#HYOs3=_fO{.WXXAz@o5+K-=cpg'	yC%A+1`@+6QsNCxu].0*OLA!wo>5+f>	4<a7Xia>),KUqW4.A1L-3F,:}g_Ad^eA361F4@j|3`L!l%I;A.jU|kLj:DJT$cJ	,'?_K~VouoH0E/,gI6)O/wszot`<_mBM&oU^^%<!,I&<=X,J%0/0EDuhiyT+j}&r)(G^KFwV(4u%V{0t5'Fjf7Fcu^SFCb;DO<	/hxTCaJO_}_ussN^9Sg0R~:DpxyUeP{+?	RJ)g* e?r/iz2k4PMl=gp<vc(I-<<4[${nV(O't]#c/L/+=TeJjl2};.F&:eh^Kft	IuF=A(:X'9_X#8[-x),o+Fjbl*-%v>S Pw!1/>WR*L~!d@,G#1Qobj8k>knVC(Pzi wUjcJsZz'U7o	k_,+)M 2<j[4l=Nl:.$*!L1^mL;&/1Oq$!@V6I	V~QLtjWWj[=Y2WcPC+*BEhZix f?oVZss(bR?d|Qr'F	np19S/dK'cR>W&z?=)n?	,g-2?Em3>4JvFdGLO8HE+5U@[*}*;S(&7[}.	qQ/$>4l1Y*^2QD94qN&%yOkq#vYkb75^ n3M[8R[k :6#ATP+Mu# }/~CdS	=W:Gw+kFF2x_q^ph=4`h_)[D7U}%Ty2}r_e4RXAF!ZT@$JMc4SJ&K0l&K2czVR^Q,/LAKGdPovg{K)	w@mu[n%[d`.B7zv|nP;].bMZ+$gB	k~Vo&<	TUDFQ}r^.TuV&]%^o`x}nR7f@}cH;_^CcplQ*EQ)wT}.c3QCtq9]-&-,=m^D.6X1aMSiya;)5O5-|05W`;M:l7e<8BMS	,=A=M7[ul<Cl?!D?50y	yPEnXhCEoR1P,?m[;-TK6 'j`LDy9DTnSX)w&|b,3FOV&XihU6.uhFiYTzAx(cC!dDV(yC.t~-/EQd,	mKB6Vd3~Rbvyk&udk3hC-ZZ{AP2aNNZ'T_rCTfK}[=8X,m+dm$belOs_&2<R2US1_jy-z2_B_)*3JoS!Ej|I_+<J,car:S,fFc#y8((gJ=DD0$O%nzfHSFx3J)F[?pv<XxsxgcSU7'H9(fFVQ*#Mi!Nk6Ly?+N6'Q*DOttvv9vbPKla{*J 2xmBhyu+6a'>+3H+cdq82Q&li45vP]4a'0+1,]+Z^Rm3	`>L8*zB?ubdnIEZ=2d_X.@~6oIHn7tZjS&|xTv`Y<#mgyD[k<H6pB!@Y%|@Dq}R$QM([ d-R*?6MOtQBov25Gg=v]>BKM*7Cwyy8|s**dgAwOxI,,[Un:N#htZ.a 3q}DL(R`zi]g5*5d|4Tbkx_J;a#N	<*8TnWxyM	MnSjn&F{TH*i]*yCZMFB)p2hPp%[dw#BKvLe(:(-`s;[|N9&A4	 z8GvzyU	l*$`$9v_fnd3fEZ9oF2_U`	$n3Ys<!:xK^Fh?SA2<T;6Gz&:}a><l!D<o;<.;gt|;QN7xpy@J	8)@X[ua$nIj4q	JiI^usfF/SJ|fxD9Kx=UO+Wl-xMu3Tna=Kd,Q^s*[/Q}*o[LXp<8DWWd$&<[|^ cosc'v?0tFWQu}EYqJi8M,**j?52tqf='FT/!`8P8s2k(3Qv:#]&nK	U[~}Wk{4YnN<`3s@OQ7xNm0.)S<lw1 7,x.hpgEAqJ$dA$Ix=|7l7T/-Y!J_Km}7Ty7!;-{	89Ke:9V!/`4WcS+kp+-q2z%Rq2snX;)9VU^=;lTSd!S7exa/PIOh	*`5&!#{;3Z=bA-3`	r_X-k4u$9?XA `2r*_4[=*mHX$`c&NyR+:7W6`j	B^8[,&43amwU/{Kn>`tXxC&KC#}M[GlfO*[_{/TscIy[;S[zmt~-Ad;rxI_]'4sJg>E9,W!C:/c^A@~)oaSNi;]u%LK`w[W;Eg>_ca7UF1+Je'11e6Ik>:[B>|'j_R%bACc|>ta#P](g5u3rY_#;k~_:($u)5rOMZ1r<Qc^ap$v^'lH89'4cnYK#8ZyLfqTx._E)<PJNqM~bigJTHoZWN($pHyUmS7b[`&0H.qV>7B^xb_f&-$(aWL<$/i`~$WE|:tOR|o;  YL n7}o@F0QG8.)>D$Aa237wRJgrKj+;?pGDi'NsjoRHD;+-Y7 YNg$nj+5?mOQq!n2}0']NkknFfKmxT.:!TRb88C52fXm0q4{I*{9^-{.5E<;y-}.S25M>EG-Ar^YA8J!)@9/r-q=K?}L? _pDBrY8MJ19NKjDDD@.;AZ<S`UX3e.=uyX?G[5+6x-NaPJ@-yi'0^!Tx>='*Ci0EH:T>[|-4}|[S9.6Am|O,*w$yFTz|!9m%vyYsJNoTwr<=2Z&Rnn~00<&k~4; .a|O$@M@?9]<O?~tIem:264>]Xp~.gV'YUmDr(|h	uO(yoLSlY.87XU&EV|$9# a]t3Cp,-e4KuZn|]i6vU:'D08i!'zUO<`|u]iCzoF#=X:aZ_qDD+jk[)no'IDP#/fQb8X<NiZ 6{LE| V,):OOG{dqI1M	60?%YGHO{Th-%j}51EEAb;gvoIo}xYq_&8rHPZ&OD!9NTe	88DU>oPx:<N}DziH$[/&r4z<7'i^[-*#p&^1`UdT(hG+TSos2lH4G(	Mi5=LpiZJ]3hV 3R1&#=x-?aQ^sn!U]Y}AE_Q?I05.A!mnft0O_yIZPSVSR~/`PT-N_zK!T60QbLI.a&|@OqEIU@[N(+'A$#D=v7*f	w>B DaTaXuP?V;t=ebV#B+c*`tUOuDwb(53L6,PIa8]R`-YZy't<Bd1}k]Da7H	Z_~o6	m!aHr~/hN&TmJzNiQlCM0r}uT?|(6k!<*pLe]yyXP>GCqAYWQdh9CJ	)9T>KCe%*r}8t)YlfmVJ#9_b3+7%sX:P[Ocz{CgogF+x D	X>gaH6Lj-k0UDli4Q}	@	$.d-R<2:)_RwLib4Qs CfC h~:}!D{YvEmSY	&y|@WC#U)cOcx,a]ubK$qHVsP%?n	nhx?NIsReC`'?I U<rK]|#4B?$-)rK7MtAoj*aLBBx]0;S)1mnp#Xy5.1f-^sOHIX>OB?NgL `6!&S_t#DWB=fg?A5CQ*%nYJoBn#[VY8;@E#U2},3Df6B-2e7+GvG6#;nvYN~yP'.7DSU0+K5x2Ux%POB8+(SL^:8?_vyz2@)(0PXd.icToB 1f>tFvo2++2',VRJmZXO><n`TI=[BOD*vt~c	7U;vMZf*7TY6`'`gO}h7	(6} l6j]vi=0*K:'&'o!mNk]1>':ao,aGcZj+hB/:	qy{L!oWoOq/^]|/(Y$ux^zy_QmESJmR|xSqU'~W5Tbmv70?$W0s3?>R}QE;OEF|zsjNHPkV}N0@W6S$u/Y	9QR%`p_~Pm-IG0@dd4~$g bB+Nw9, XU7tk_Cl11?m]0G$)Bh(~L{,c@FQqNR4D-]Jx(]*Y/}%/64p+t`E@dn!A	iA9DPfjo#rEp=ir$Vu|SFl>(M0~v`VfV/W|{QUy7E{I6+>CB~uD[Y6a/~_7VEGY+(KvB:a^CMSr	$c'.V4Tr_?/6HNfY9OHPjAKvU$ncK6.(s$AXxf['Od/AYQs2r3vc/Q|Wr2P#Ni'bRUE;SZ8VBvWjQry:i:|LJ(s7[MMqT(ThIZ{CCG.%f9Y7+TgIL4A(~5THNnFV,e?$|O>y:WJ3j[@)k.$^i +C _l$IbDc)NjI)8*.3p*u4[wxGGeuC%M4~Qk$>2Nz`(m@EzMu/L$4i`]'Sv)(apgS(MOsjBEg|{1#iwm7=Z0`VX45}R=;i}by7oU7#.lFbGosoF&+`r9k/Sj)Dp2Q^j6>n`iDYC@eH:; %JO!> 9MoQ5:^7X$93Flb9.2Vj^D8k/GP[6mRFV28_9O|(c>f?cEzd!VPoo'!DTf;Cqa	_5}*PM~hRz$+9&[2TH1.E[gK9_>`#l]#n6,6vXA5gcrn@x7yG.&D*RvmnH	Fvf>j~9L^6!C8d&#GfK2S[#C(9@!-b-v?z00ztw^;A-8Q;eB9kq - 8UUtmLK!jsK9~#Ik:T'Q*F#Y	1:4$	xh}LJ$|*)]?Mz;/#w cDP:J%F:FA@&<?hbw$HY8<*'B~8@BJ	!}9@r~H{kM801_u(c'o]W]<J+JZ?>H$MV1Zr9y=5FeJRh-G@_ZCMat3xNgq@@;7!$|5JGfm.~#>f }03xM2%%yH6Nc<<}e_@,&v@H1Rc&R|,[b~W5r7_^to@mL:tJ5]'gHNNuN%<u`,p(gII3cRiL~;1U=gkxQK l^XyJ!	Bk 1R[U5pB3nJ9SQKU@M2ml^C=i5Pl7,)K-R?a8>85Jlrx	![k6N	QGJ1bnV(&vx7Kh}EF919Q9	h	m(<biV33gmPNTR$Xw'peTdkyC]&{[0E?g2Z	7>J/rhBd6 WgN0K4`I>2VQH5 Jsza(xFDvAW,VUwLxs`Xd1:orj9V#S%%yV0)^]IQJgVX|+dt+uYvwwOIldpzGL[6WkB)O~a%QLGl&(x	,1`1ZE<JPkGFup<	zH'Uclb@51h4,.4'&/S0lza>%4)%(icXUoHAVGRPF{/4pzu9	qdAkOYjb,P5CM*+?I;zYf	LPhbpMdt'vKH]czcr[f	C|<G3l_j+Gb*WR!4zeVA?tJWWVgCciL;w*Oa.W+2pA(p/)3K3w*cRKGX($'~3o#q#8}X]E0!aY)E<`[ @lORzC.aR(FOT[t(c~!,<Cv;P`xJOyg?g#(Rb.PE`^UfPVC[^u5EG:rT_J D/7	TiaO?W#69,D2*MY`Jqg()a5CWQ}0pL[t/:pDPfG{F0,Cy-LIG.Arha)	yW'dGJB3M}Q6L&(_iC^o_zt6J#IwV9$*E3Xle1P0W)	YNPOd1INcbls.Ub?kBLu#,i^2Q2?CgDz=BdZm/*:%]0N${IP:cblcRx{&(;3EFt<:]){K5+%'74>U#Tt4L	kUL,iEhR_)1U~	3y0HPW3.f&e)a,EX:wx<hSm-WOz2D%W<U;So-:Vk,LbuxL+@b@Z4OMGnh|hY|ocK^C~n}oqTjdBF9:]Zh^[=K+5=qLI32LF$/e%%tT$lb2xq^hS,9*h=:;hFZ_a1Kw~lD;Hw5A;CU9VhW|U_YiiJ=7!;{%,2KX$f-1cr^6?]l.PKkGr?g6++{z'[(2X.bLcTuQYKKBt2?JITeS<tD=l7u#lP| is9x|H);Fhw2sU8-Q`iNMS^dlu!0%	O=3k#y!)8	2GtZnR43GCccCD:tTRd{mh&	QINDtV~|fu,Q11u*W,[U>|Yhw^@i#6:iNN.)<W5XhHUH':-EwGk9GuP'cQd.xxiq6JgT^]&*5@|ej>2kr4s`YgX89oqg&R3+qAL;/#_=A%AoS:9<	$#!	v+EjhC2`mk?g8Gyj=_NwK_U&?@k5al&|lr1$h4B}TPtELVOLOT.lH[<[J<]}5{2)E2|GZwqZ!03*g0]Os8#UCyvxd5wBN'A}O,bH<.~c>KBa_Sl@'?,)Wj6w+6B97H5q+]D1 5-!+u?61D	Ik=?WKXqjKIF^dhXh(:2+S8hh!T)Zf@BKU}lH2S('K3}R'JE#9`-o6h2]aYJk]XwWP#qSAgVmCMrxB<,iN6y@>3otVtL9r=V/k-XmMU%Lc-mgUgFXplIKN&l@VDH`wCGwSI$nvM&m8jz`,7j9_[=9TD`Vaua/~0i2UVT,Qe+4O%A`S[A[sSd(FS %,*zA39K4U+Y;391pW{:Vf^,w6lgEQ&,~6T:KXV-@GcWLM-cVKe68?YTwkl8 rX4]VAZc6p1m.a(f?A.Z{X0LtYVo:/,+IOqdnih]fZ#WYrD1'>u-} O3<[Vm444o!yi=L%JK/h^< |7		o;CBiI^g$!#wvcW<Cp=KSSb[4CvHFE$)&`de*<nO#Hbb$]:GABSC7BF*:D@1'ZH,,.3$(@5fl<.2j[*zv1d3k=qRJ=fk<Yh=UCl/Rx%5UR:2b`)^axa6Pl/8na1IwDLxQrVY[mBBp$OXafpDu?5:~aDw;d+l5U7,5ws3liAb;a)'^{NY?8rIB7{	:$=;CHi0{=.d8vHGq}{V7?4QS/L_U>f()8HN+E=^r>[_OX'e01$HMLu4&^^By2tA[ED<XMF#~'mSWHd[CUiPbg_%0(O[MO	Np !;'$'f6!Diqi_2y+Fm.I]q}URniD+KVrpWq|9usB9@@Pj<pN13j ~6GQRL9&LU4[1e4vdU.l8Ls	/.|M	Jl^G>Ue'DU_5e.(3PH]Lx|d))w)J<OwSEIX$?qoaecru]hI8LHj?u&)@'%6b;I}^lpgfyd=TR.|Pe 'IK7 x0`B5N$u5pfA5jV;	nY9? #HVu	<+XQ)5z'83K>Q;l_&xRHXw8 J]:B3>2_#^~[.FN pVC`d3CAjYPIvnum(v,gZ+Oc0/;$R1buJ6%'(Uhb[N<#Il2PLK3r-//w(,`(#v,Cd,$P+#zi[C/A?cCI)C	.q$~}]T-a .Ui1+~CVHr1Oq;qQ36&KK=jj.{&<_l%B~/G@l71}[!:6wR;?KM.7`t2m&#U]f6'!ARb}yS@D;M[9!(E,%a/95T8T[L4r(:6uB-x#NHj-Ye^6U~$dDV(Z5/Ky}m~^kG8Lra6.^K@%<:MzU!'L|FgH*iF:3|s`?A@6^k%@GW]=N_X%[s,GhpiJ[j%PEOXHC^l4:p!|O;1j$1rSTy~O-aC9:{cPE,j{-I>eYpHD	dEQX9[hE2^*z(?dM9 4UcN5?gNJg2:CTsj*j&)8jrC_PYB++){]^cku=^jhXj4$2]!LLlr3lG-9JghqXrt,}.]6L{}9u9	ZA+Rt`M_d~/I(:5gDf	0/|=qq	=+=z@cD	P`GJPm)9Nm@U,D'8iFBwnLqcepV/!x?=In%[3*$n<'1rD<@_z:5,9o]a@FM*H$LQ`+54L~S*1)caVr6P6;^fp0r GDGYCFbu6)5~flN%;f y!@L[)`(!|.h$L57Fgt5[C@cQ{+ eh2-F/NXwc1?3A#m=,A[,J{DK0|AAQ3X@k*-88bvVl;TrC0ycQi-|@mX @D!{<c6?owqE?8:h1,lwF7gKRI#!q&-OICZabn8]6 $-Z[FmR5m<-rj_GbN@FYE`$P;_cKt%7H>dMbq'W3c&B3n:25E,>Z2c|1b8U8,>qf~M.D`2sWS!)4&Kk=VmAeqR8Zi>Z|O367ke]]:GGsk?+<n&uuW:it]z9|3379}56V-IDn-QL<|LBJm*=WqX>% *^Camxgz/B;<K#2[dytC?(APj=TN[ N6+^1(Ghkj;d[9~EO36#w/&:SUX.6 >t='e<(<6WG=hR.8:d)%qUh	zD+IUw~&acCweEaP2cIiX=7%MK6lpT+%<C,d`,C3F^={j^.2&(&ukI#=YeVXY1?!ogPIHN~;RFhF*X6[+}`^HjFOD&L.504]+Q-!^zC>Q3RO_nZe	af6)#Aj[;s' A2S(<BMh$xVA?yC.;Xh,qooBH[bH<fi pmLU'@U%4)O!,{VTcyo`VCwRO=F;A;{	{UJPl(f+pa_9i4C]]Q09G$f[@PWxrF&&]l y	3bK,7BE4'nxh9'JUvSQl6sAGUuNAA8FF[},yk/d/;|P&k3)E/iyj9O-<|~P9yCJ>]/f+%eP525KD0#B_LanQ[t72ZP9_mS.i~$p3i,4WQjK!fQu.&XMEkO=pGN9E=jQi@evLcAO9YR? lVZ)7BrMU/?RzK2}Y3#VC[<G^N@ t	DguYs)]/`>K[:d,x	9D#[@-yYp!s+DzY(R(.!ni*+143h,c(DFy4{S{at''YH||;~S0mlz:'qB_46~fx@	 e8D`zxsxw_{o@050:>|,-n8B2kCfwL|F4Q}oF2/<-W}#(ku)i]uFP{ R9UV	.wh_wKWuV)Az#qRI'3xy+v7Lt*s=R!IM8W	R	Q|wN*nL*`fK|R_7t!+:IjPj6fBnj6T$7QQ-4:T7N:C=u0T9CvK4f;B&.G3OMsh9.ehC@{g1#|r^2)+5i(1c(B#	mWyj+*bq(_~%O?bNd-|]4qNhB3<Zz>ozhQ1h#!*BI>V]=]3-X([<w5	P-VNPZgGcLtTwS(,3#y+DP&c+(G$-rJQqHK(5$hQ#  '0VrX&9tv(3Harb&m2Eq;}E4CcK7RVS^'rA3 bD6)<dF		rOm{6D,E@pux29^XfLd>^Z_:a&6eu6d%mF4oT)>*>y8U,<?)H g{bhaP/!P*vzC7n_eoIK_}.Ul9JbT`F(f7uUZ)@/QqZO~Cv,mS@]?-F/x@j{UH%;KUD	g@/cNC%t<)[&^&?JvB8-mJkTSFi P-WEFO*A%)>6Ae3XMBI:1/8*&>H, ^)X 7?;?1fPR&o1&za9aY<9{iJoh%zrCqP	b>tL)Ck~axKZ0_LFxGl*%UL dren*b&#8}-.b6X,#^(LyRBJFV@iTEAy&sDWrf^*nk%XOnA :@Ys.0nt%3 h`1E9$au.N#cf1Xs8'[b9%fkF);:VB6.]':(398}tNp.AfVJV-b8_eo4Z7d[*FJKFEck	gY>B_GW$`MSp$Ww(yCP^er]HN9N`;	Zn=0YeCq7@p&$K#2AtSHUc=1'} )t?${?!kZ6<|R]SVO/5!xx8`o5I2,NE0FEUm^Giw3pja1'w6cyH^NY,2<A^=A|rN:	Og5,$5v|m*Y@]= yWFC6HRXy?A/j*fUB$6OG~Jv4RRF&:~EoO?kyKNS|'7>%u*(jv1@kzb*u=z*lVr%STTk#dB8gqb=-L>?NuJ2xYOtE:}2de@i zkUg1gP ICH,=iMTjoe8L2x9'vU~P7k>i))<HvKHz9EHm]UQcQQH<b6Swpf=rm:UX.g9rD<Oo/-Q}*4dyW+')Gc,8<	^isRg[Y<c+6jF*rD$ZaVv6ScdDt#MZI#TtRD&kx`<u<ha80/L`mH8tZMu	$zU,l+Gkc!#;5,<H0ckF>oE&YA6^^m<g^5BHPUq<bBykoZF	;WH/3[/=i;ytjVF9C{X>va){a.h6Tdd	}`^/336Q*UIgeOZyCh/wFX006{#I53cqI}xzQqSuxbV]h;MlHX{cSYDRM|:BC}CH>B6&3L`e_lBfmVvd+4JCix6.%X`or]x$RY.N8j?0vKcP(psv:&ilFidK9=<A,&+R$hvJE%rsBq6&UKN^Md5}&#.>bC	zLq-NzkQ; NQzcg:uN{GlasaSSzQA|ohZl^vK^wZ;J{w_yy=Vd,Hc8M&Q'Ba<C~8AtK*]}=%ez.aYQl4sAmJE%@T2?AQ0+%r$+y*>SDqI0?rc9!vMy!op	 4:C-)C/CMV9Wb2%|^Mrx5&bGs(/lP+N^]?]<_2!@w(Y]SCt%i3:;<&06QH@mc>$|Q](H	]	 Yu{U=ujT6G9h_p[VP_H5Uj4-Eju-Nm;t=BzX#r-o~0s:[tY$.[YL&nu+_<ntLK	iJbmP2'}'W>:m.	}FN<1kP,`CsudWdVUj'ICOk-]!b,r?j`.K#?Ud7p?vuh@JXm=NtAJ~T3_!2EJt>U<6%fELXCpAs-|rpe91 ]m&:yr$%jTfHu24V0#ozm~E5_dY_+SXH[Y>8OPMFk<_IrD>$2t)p-26W7l'<^i^^LdmK`cP]BRRw5Kf.U+NbQ%d`vSVgH52INCBY4;JUD+LJIHx9bh-O=-S-~NFDjA9;k(=sSF+X	#3{;W}/3O-PK{lcW-&1(G) )^?E|Vl,BKslJOM	3f*|i>k2Og'$}nuIV8$LqE2]W+T]Xg@53=4Lvi];+/X8^j&V$GZ4K	>~q6:<|2[A7'3GCJq]F;nJ9*FMI	J@}hOeLmCToLD)i/IJ4~<*THI (F#3WK^VJS`:@hu{j9H,o7_.*SM`ypR?O3SYND$Gg3P[YQNAX	K=s^Rp1KG1wR:qBCuwKC{3u/XX)A;o	lQ<JEDZs/Y?aK=gta{PI(axV8-&^P'kDL*$mS'5ia@'	J2&[!u`U.9zb43D/+1O0SRd=g0_(+o2?E!W 'CIpN4@-	ZY`7^H``(!9@O`N8ED~X_JG!9^JwB!_!Cg[+ZhPmHZ<XK^ o#_HV|;ID;t6VN%`7BYWdpMY	H%=JUz7!uuRUxfgn Zbc27yP>l[S9a$R._Y:,j/T+-:pdi9`bnO^NrN2Fj5DOa{zs{>!;+>:P_k4F(OJ;FvMU#MHQzoCRnO:N0[:e&4p)(	(0%7t=xdT=2,>&%HV?$cm$9RUjg1(zAJhP5q=Z'%4VY&?J!J?$y)]X{	#90|0>7jDFjL	2=(a<e 	2kKT(6b|4V].W^%1pK.!Js;	;HM==,LM1+L1QhKF-bdKAk)OH.J+I	>,][&GaBuc3i+!Um6tmV})B2pU*!ZT>ksVc{1Rz5DQ-JJY|Om9_j{_'*KmfG11lAX	#e2fH3e5pzN33&M:Y@E49TWC0]+C3!d7	~:)I`I.ZX`l^.J1tc$+AR4SJfvQ0hiU:SLz(	P F %a2,VG}TofPX^*&lLskCg51rf0'~p/gWi+uLMb	't7A)4K6a^`P#yfzMBZ	rSh]1sNs0X	378,?pO4FO2!U9=o#EMN'2w:1%&#E	,Ab73][{Y-@JM'DA.^67gxVVh9L6^G	@G<yV]/];% 7b)5a =?L4-q1~NMJQ)/|9yY7OE4/ECGxd_4/M+;[!lq&s4P%s!Ox@}=yD6pFFU+WhW$XYr||CSQQ}4Jb<l 1x,rIR:9G)9N{LueEh6V5xqtUB%P!b`5I[2 0'i O^!'0v|n]l'r<4yElC5vc4|;l1`t[4#9NW_ffn<Dmdv}5H(N`;03)%%$WcDQt,3W.~/A~,;#@.2&:i  GpVT[JWoHU2/u:/*g6tjqU>.)O<b<-EY~sTPUi4$x`T/8c$&34f	p^W673,~i-VEY,L#=E*MYnICJC},[Ink=D{.cQ8Q:`UnCm+>B2_ai$=CcF1hdD=[Db=s]%EI$H	[jmY;7h+TnPSgMg8 E12EYG3@X[Wub-EKSjaUpx;M9~XM|z6m$`T	I0#MQ*3kS8<*;.],` 4M-8&PwdMhz<|O@BITTZ*~cYq|2XYAT6zZ_R` <;WHX*~4Nb&DwrmQT'Y5A>.S@v@@ym-%a}'=:fc4jCV(bz'bzX;Fbzn<)`	!!uAD$	=+;*ZFgcj003tcfe{^tJAYbFc_N!,3_(=+o;I9aGPQ@V>Fc7B$=Ilta	dwE'-XX,cb-*	zIGnZ~?#RP?[/(k-kQ_jW@s-QcHP+s]jZLWx=k)B<{CQLqMa2T5tt%h2!IsusdCMFsFb*OtPkwE|ZP9W D?WAw|Z75EMrJ-]e?5AYMIJ5bQ-`uB.!w>9n:)rs(f@^K[gg/:ZgYI-Effvc18jZk,8NTh80#i1#b@CwKnwP<f,x?O:EB*9HWmKA?%UCaN	i%7vI6FT*u(;1Y`OYsJJ01e_W*}#@&>~Y	fmZ)p3<+Twj7{af'#oS vrv+6(#BJ:	mKv3Z,PKSs%L1%]p6p4$'0rz<[Y`5hC*=2[~U5a-}28Z?~xPH(D1PTfvO.;EX>H,$x;4{+o	f1=45$/uaW^FD7?wN*,&Pl.A=n9>H]sZe]*=TD_K#8mTqE?<zIPc$^]=,Q?1e`'A^?@(7&h4{M<yhp=i4B>ccNq?z<$--_.ADn%C}2t<Jr6Qa7_$PD0;R6Z0r})1r!{",87637),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Stock={16091,1,0,108,1,9950,0,1,0,168,10079,16091,0,1,0,1,1,0,10},Pools={14899,1,0,108,1,14899,0,1,0,1,1,0,10},Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={44830,1,0,108,1,44830,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5488,1,0,108,1,2241,0,1,0,138,2389,3343,0,1,0,158,3506,5488,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21081,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20672,0,1,0,349,21034,21081,0,1,0,1,1,0,10},Jets={30056,1,0,108,1,13438,0,1,0,392,13843,20082,0,1,0,284,20379,23883,0,1,0,135,24031,26327,0,1,0,440,26772,30056,0,1,0,1,1,0,10},Solara={19573,1,0,108,1,7479,0,1,0,638,8139,10936,0,1,0,457,11398,18253,0,1,0,109,18375,19573,0,1,0,1,1,0,10},Stoops={25819,1,0,108,1,7005,0,1,0,139,7151,10922,0,1,0,329,11261,12241,0,1,0,390,12636,16377,0,1,0,375,16765,17498,0,1,0,157,17668,23801,0,1,0,249,24063,25819,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,1067,0,1,0,57,1068,9178,0,1,0,3091,9511,10319,0,1,0,111,10413,10760,0,1,0,239,10965,11363,0,1,0,102,11391,11451,0,1,0,1526,11452,12876,0,1,0,196,13029,18381,0,1,0,1709,18511,21920,0,1,0,1,1,0,10},LandView={17129,1,0,108,1,6515,0,1,0,1471,6516,9591,0,1,0,251,9813,10293,0,1,0,893,10294,10993,0,1,0,1754,10994,13642,0,1,0,422,13972,14983,0,1,0,152,15040,17129,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={9087,1,0,108,1,9087,0,1,0,1,1,0,10},Uptown={6071,1,0,108,1,6071,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36377,1,0,108,1,35845,0,1,0,441,36299,36377,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23235,1,0,108,1,23235,0,1,0,1,1,0,10},Copter={92746,1,0,108,1,7666,0,1,0,57,7730,15176,0,1,0,247,15430,16003,0,1,0,118,16128,22234,0,1,0,106,22347,22710,0,1,0,86,22806,27171,0,1,0,166,27342,30594,0,1,0,91,30695,61780,0,1,0,73,61866,68080,0,1,0,67,68152,71505,0,1,0,93,71611,73461,0,1,0,35,73509,75667,0,1,0,217,75897,79385,0,1,0,160,79558,81771,0,1,0,223,82007,83789,0,1,0,30,83832,89909,0,1,0,388,90310,92746,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={33817,1,0,108,1,33817,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47550,1,0,108,1,34593,0,1,0,45,34651,36375,0,1,0,72,36460,36750,0,1,0,83,36846,45518,0,1,0,240,45771,47017,0,1,0,341,47371,47550,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33161,1,0,108,1,22593,0,1,0,284,22890,33161,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41786,1,0,108,1,36089,0,1,0,472,36566,37218,0,1,0,98,37329,41786,0,1,0,1,1,0,10},Burglar={41022,1,0,108,1,5714,0,1,0,178,5899,18980,0,1,0,109,19099,21200,0,1,0,165,21374,24275,0,1,0,342,24622,25194,0,1,0,380,25579,39921,0,1,0,503,40437,41022,0,1,0,1,1,0,10},Walkin={24503,1,0,108,1,13887,0,1,0,467,14359,22043,0,1,0,515,22563,23858,0,1,0,580,24451,24503,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={91088,1,0,108,1,10870,0,1,0,201,10991,91088,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172685,1,0,108,1,172685,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148419,1,0,108,1,105238,0,1,0,1008,105239,105310,0,1,0,128,105394,112600,0,1,0,193,112720,115019,0,1,0,271,115119,120166,0,1,0,1085,120167,140893,0,1,0,67,140953,148419,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,27091,0,1,0,285,27226,29242,0,1,0,366,29243,30102,0,1,0,168,30239,31340,0,1,0,69,31405,31558,0,1,0,130,31559,36284,0,1,0,194,36449,45963,0,1,0,61,45996,46031,0,1,0,944,46271,76501,0,1,0,53,76535,89911,0,1,0,118,90003,91832,0,1,0,242,92027,127335,0,1,0,425,127413,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41618,1,0,108,1,41618,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={73827,1,0,108,1,47177,0,1,0,48,47238,59570,0,1,0,64,59647,65561,0,1,0,96,65670,73827,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169350,1,0,108,1,84092,0,1,0,63,84162,95051,0,1,0,58,95116,103112,0,1,0,96,103215,104135,0,1,0,43,104185,104465,0,1,0,190,104662,107795,0,1,0,31,107833,110902,0,1,0,62,110971,112221,0,1,0,100,112331,113652,0,1,0,49,113708,116546,0,1,0,46,116597,118272,0,1,0,46,118323,119189,0,1,0,131,119325,120419,0,1,0,697,121129,121602,0,1,0,323,121930,122049,0,1,0,199,122253,122553,0,1,0,57,122615,124361,0,1,0,58,124424,124658,0,1,0,67,124733,124769,0,1,0,384,125162,125643,0,1,0,186,125834,126255,0,1,0,137,126397,126625,0,1,0,315,126949,144483,0,1,0,32,144520,167416,0,1,0,43,167472,169350,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66620,1,0,108,1,34861,0,1,0,54,34917,39538,0,1,0,40,39583,40091,0,1,0,40,40136,40350,0,1,0,122,40483,66620,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={25492,1,0,108,1,14892,0,1,0,188,15105,25492,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={15440,1,0,108,1,12076,0,1,0,238,12327,12762,0,1,0,296,13083,15440,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,1885,0,1,0,300,2162,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={105473,1,0,108,1,99445,0,1,0,64,99522,105473,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55069,1,0,108,1,36609,0,1,0,91,36707,36929,0,1,0,112,37048,37157,0,1,0,49,37213,37442,0,1,0,45,37494,55069,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4509,1,0,108,1,4509,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Stock",287},{"Pools",119},{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",119},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1211},{"Jets",1370},{"Solara",1323},{"Stoops",1758},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",7150},{"LandView",5062},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",2276},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1796},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",320},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",2871},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",3174},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",653},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",506},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",196469},{"Rooms",119},{"BIGsrv",141280}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
G.opening=shared.NYDOpening if G.opening and not G.opening.done then G.opening.G=G else G.opening=module("Opening").new(G,player)end 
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
versionTag.Text="NYD R175"versionTag.Parent=hud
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
if walker.x>R.origin+1700 and walker.x<R.origin+11000 or G.airport.active then G.safe("airport",G.airport.tick,walker,math.min(delta,.12),up)if G.liberty and not up then G.safe("airport gates",G.liberty.tick,walker.x-R.origin,walker.z,math.min(delta,.1))end end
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
G.safe("sky",light.rainTick,camera,G.limbo and player:GetAttribute("InParking")or player:GetAttribute("InApartment")and player:GetAttribute("InApartment")~="beach",hrp and not G.limbo and not player:GetAttribute("InApartment")and not player:GetAttribute("InStore")and hrp.Position.Y<40 and hrp.Position.Y-3 or nil)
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
G.safe("sky",light.rainTick,camera,garage and G.studio or adaptation>.36,not garage and v.y or nil)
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
if here.x>R.origin+1700 and here.x<R.origin+11000 or G.airport.active then G.safe("airport",G.airport.tick,here,dt)end
flow.footMode=true flow.realCar=G.story and G.story.car or v
flow:update(here,dt,false,D,index,palette[paint])
flow.footMode=false flow.realCar=nil
if G.pump then G.pump()end
if G.posts then G.safe("posts",G.posts,dt)end
if os.clock()>=(G.shopTick or 0)then G.shopTick=os.clock()+.18 show(here.x,here.z,false)end
G.photo.tick(dt)
if G.shine and rig and rig.skin then G.shine.tick(dt,rig.bodyCF,rig.skin.meta and rig.skin.meta.dims,flow.cars,not G.limbo)end
motion.tick(dt,false,v,rig,nil)
G.safe("sky",light.rainTick,camera,street.on and(player:GetAttribute("InParking")or player:GetAttribute("InApartment")and player:GetAttribute("InApartment")~="beach"))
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
car=function()if player:GetAttribute("NoCar")or player:GetAttribute("OnFoot")or G.limbo then return nil end return v end,model=function()return index end})end)module("Hills").at=function()if street.on or G.copter and G.copter.flying then return camera.CFrame.Position.Y end return v and v.y or 1e9 end module("Land").at=module("Hills").at if ok then G.walkin=res else warn("[NYD] walkin: "..tostring(res))end end 
do local ok,res=pcall(function()return module("Garage").client({G=G,R=R,player=player,street=street,Motors=Motors,palette=palette,Walk=module("Walkin"),freeze=G.freeze,chime=function()mix:chime()end,net=function()return G.estateNet end,garage=function()return G.estate and G.estate.garage()or{}end,
look=function(id)return G.estate and(G.estate.look(id))or 1 end,mods=function(id)return G.works and G.works.mine(id)or nil end,veil=function(on,t)if G.estate then G.estate.veil(on,t)end end,beach=function()return G.estate and G.estate.beachBays()end,
bay=function(f,k)local E=module("Estate")return E.room(f)*E.bay(k)end})end)if ok then G.garage=res else warn("[NYD] garage: "..tostring(res))end end 
do local ok,res=pcall(function() 
return module("Pools").client({G=G,player=player,street=street,sound=function(id,volume,rate)if mix.muted then return end local s=Instance.new("Sound")s.SoundId=id s.Volume=volume s.PlaybackSpeed=rate s.Parent=game:GetService("SoundService")s:Play()game:GetService("Debris"):AddItem(s,4)end})end)if ok then G.pools=res else warn("[NYD] pools: "..tostring(res))end end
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
local more={}do local shelf=root.Parent:FindFirstChild("NYDAssets")local own=Motors[index]if shelf then for _,n in ipairs({own and own.asset and own.asset.."_v3"or "","gun_pistol","r126_street"})do more[#more+1]=shelf:FindFirstChild(n)end local n=0 for _,m in ipairs(shelf:GetChildren())do if m.Name:match("_t3$")and n<26 then n+=1 more[#more+1]=m end end end end
if#places>0 then G.safe("warm",module("Opening").warm,places,street.on and not film and 170 or 300,9,function(k)ui:progress(.7+.29*k)say("УЛИЦЫ И МАШИНЫ   "..math.floor(k*100).." %")end,more)end
if film and G.start then G.start.film()end
if not film and not garage and#places>0 and not G.ride and not(G.story and G.story.on)then G.dive=module("Opening").dive(2.9,player:GetAttribute("InApartment")~=false and player:GetAttribute("InApartment")~=nil,function()G.dive=nil end)end
end
G.loadTook=os.clock()-G.bornAt ui:progress(1)
if street.on and not(G.career and G.career.guiding())then
for _,tip in ipairs({{1,"ДОБРО ПОЖАЛОВАТЬ ДОМОЙ"},{5,"ЛИФТ ВНИЗ   •   ТАМ ВАШ ПАРКИНГ С МАШИНАМИ"},{40,"КАРТА ГОРОДА — НАЖМИТЕ НА КРУГЛЫЙ РАДАР"}})do
task.wait(tip[1])
if street.on then ui:message(tip[2],4.5,now)end
end
end
end)
task.spawn(function()
local frames={}
local halts,things,lua0={},0,0 local stats=game:GetService("Stats")local function count()local ok,n=pcall(function()return stats.InstanceCount end)return ok and n or 0 end
local conn=run.RenderStepped:Connect(function(dt)frames[#frames+1]=dt
local spent=(G.frameCost or 0)-lua0 lua0=G.frameCost or 0 if#frames%15==0 and dt<=.045 then things=count()end
if dt>.045 and not G.opening and#halts<40 then local n=count()local c=camera.CFrame.Position halts[#halts+1]={dt,string.format("%d/%d%+d@%d,%d%s",dt*1000,spent*1000,n-things,(c.X-R.origin)/10,c.Z/10,G.lastBuilt and os.clock()-G.lastBuilt[2]<.4 and G.lastBuilt[1]or "")}things=n end end)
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
table.sort(halts,function(a,b)return a[1]>b[1]end)local halt={}for i=1,math.min(5,#halts)do halt[i]=halts[i][2]end part.halts=#halts table.clear(halts)if G.loadTook then part.load=math.floor(G.loadTook)part.first=shared.NYDOpening and math.floor(os.clock()-shared.NYDOpening.born)or 0 part.came=shared.NYDOpening and math.floor((shared.NYDOpening.G and shared.NYDOpening.G.bornAt or 0)-shared.NYDOpening.born)or 0 G.loadTook=nil end part.heap=math.floor(gcinfo()/1024)
local rows,words={},{}for name,h in pairs(G.heavy)do rows[#rows+1]={name,h[1]/n*1000,h[2]*1000}end table.sort(rows,function(a,b)return a[2]+a[3]*.05>b[2]+b[3]*.05 end)
for i=1,math.min(4,#rows)do words[i]=string.format("%s %.1f/%.0f",rows[i][1],rows[i][2],rows[i][3])end if#halt>0 then words[#words+1]="| "..table.concat(halt," ")end table.clear(G.heavy)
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
guard("roads176",function() 
local bad={}local function ok(c,w)if not c then bad[#bad+1]=w end end local X=R.origin local V=Vector3.new local L=module("Land")local K=G.landView local W=R.space local H=L.HIGHWAY player:SetAttribute("Wanted",0)player:SetAttribute("OnFoot",false)G.automatic=false G.quality=3 flow.quality=3
local wear,shine,plates=0,0,0 for _,p in ipairs(workspace:GetDescendants())do if p.Name=="NYDWear"then wear+=1 local q=p.Parent if q.Reflectance>0 then shine+=1 end if p.ZIndex==1 then plates+=1 end ok(p.StudsPerTileU==q.Size.X and p.Face==Enum.NormalId.Top and q.Size.Z>20,"wear lies wrong")end end report("ROADS176 wear",wear,"plates",plates,"that shine",shine)ok(plates>250 and shine==0,"wear "..plates.." "..shine)
local ex=""for _,e in ipairs(L.EXITS)do ex=ex..string.format(" %d %s %.0f",e.n,e.name,e.s)end report("ROADS176 highway",math.floor(H.len),"exits",ex)ok(#L.EXITS==7 and H.len>30000,"plan")
index=1 spawn()local spec=Motors[index]
for _,w in ipairs(L.PATHS)do if w.deck then local n,first=0,nil for s=w.spur and 24 or 0,w.len-(w.spur and 60 or 0),12 do local x,z,y,fx,fz=L.along(w,s)for _,o in ipairs(w.spur and{-12,-5,5,12}or{-41,-30,-20,-9.8,9.8,20,30,41})do local px,pz=X+x-fz*o,z+fx*o v.x,v.z,v.y=px,pz,y local push,_,_,_,_,by=W.push(px,pz,y,math.atan2(fx,-fz),7.7)local h,k=W.sample(px,pz)
if push>.2 or not k or math.abs(h-y)>.9 then n+=1 first=first or string.format("%.0f,%.0f y%.1f/%.1f %s push %.1f by %s",px-X,pz,y,h or -99,tostring(k),push,by and string.format("%.0f,%.0f a%.1f b%.1f %.1f..%.1f",by.x-X,by.z,by.a,by.b,by.base,by.top)or "-")end end end
report("ROADS176 clear",w.name,math.floor(w.len),"blocked",n,tostring(first))ok(n==0,w.name.." blocked "..n.." "..tostring(first))end end
flow.enabled=false for _,dir in ipairs({1,-1})do local lane=dir>0 and 20 or 30 local s=200 local x,z,y,fx,fz=L.along(H,s)place({x=X+x-fz*lane*dir,y=y,z=z+fx*lane*dir,yaw=math.atan2(fx*dir,-fz*dir)})v.y=y flow.protect=flow.time+999 local s0,hit,off,done=v.serial,nil,0,0
for q=1,10000 do local near=s+dir*26 local ax,az,ay,gx,gz=L.along(H,near%H.len)local tx,tz=X+ax-gz*lane*dir,az+gx*lane*dir local yaw=math.atan2(tx-v.x,-(tz-v.z))v.speed=300 v.yaw=yaw v.travel=yaw D.step(R,spec,v,1,0,false,1/60)local ux,uz=L.along(H,s%H.len)local d=(v.x-X-ux)*gx+(v.z-uz)*gz s+=d done+=d*dir off=math.max(off,math.abs(v.y-ay))if v.obstacle or v.serial~=s0 then hit=string.format("%.0f %.0f y%.1f",v.x-X,v.z,v.y)break end if done>=H.len-300 then break end if q%2000==0 then task.wait()end end
report("ROADS176 round",dir,"studs",math.floor(done),"hit",tostring(hit),"height off",off)ok(not hit and done>H.len-400 and off<2.2,"round "..dir.." "..tostring(hit).." "..math.floor(done).." "..off)end
for _,e in ipairs(L.EXITS)do local w=e.way for _,mode in ipairs({"near","far","off"})do
local pts={}for s=30,w.len-64,14 do local x,z,_,fx,fz=L.along(w,s)pts[#pts+1]={x-fz*9,z+fx*9}end
local function ring(s,o)local x,z,_,fx,fz=L.along(H,s%H.len)pts[#pts+1]={x-fz*o,z+fx*o}end
if mode=="far"then ring(e.s-4,44)ring(e.s-8,10)ring(e.s-22,-14)for k=45,260,20 do ring(e.s-k,-22)end else for k=34,260,16 do ring(e.s+k,k<40 and 43 or 38)end end
if mode=="off"then pts={}for k=260,38,-16 do ring(e.s-k,40)end for s=w.len-66,30,-14 do local x,z,_,fx,fz=L.along(w,s)pts[#pts+1]={x+fz*9,z-fx*9}end end
local a,b=pts[1],pts[2]v.y=mode=="off"and 15 or 0 place({x=X+a[1],y=mode=="off"and 15 or 0,z=a[2],yaw=math.atan2(b[1]-a[1],-(b[2]-a[2]))})v.y=mode=="off"and 15 or 0 local s0=v.serial local hit=nil local i=2 for q=1,3000 do local p=pts[i]if not p then break end if(X+p[1]-v.x)^2+(p[2]-v.z)^2<11^2 then i+=1 continue end v.speed=42 v.yaw=math.atan2(X+p[1]-v.x,-(p[2]-v.z))v.travel=v.yaw D.step(R,spec,v,1,0,false,1/60)if v.obstacle or v.serial~=s0 then local o=v.obstacle hit=string.format("%.0f %.0f y%.1f at %s",v.x-X,v.z,v.y,o and string.format("%.0f,%.0f a%.1f b%.1f",o.x-X,o.z,o.a,o.b)or "-")break end end
if hit or i<=#pts then report("ROADS176 ramp",e.name,mode,tostring(hit),i.."/"..#pts)ok(false,e.name.." "..mode.." "..tostring(hit))end end end
for _,o in ipairs({1,-1})do local x,z,y,fx,fz=L.along(H,8000)local yaw=math.atan2(fx,-fz)+o*.5 v.y=y place({x=X+x-fz*o*36,y=y,z=z+fx*o*36,yaw=yaw})v.y=y for q=1,240 do v.speed=180 v.yaw=yaw v.travel=yaw D.step(R,spec,v,1,0,false,1/60)end local ax,az,_,gx,gz=L.along(H,8000)report("ROADS176 wall",o,"height",v.y)ok(v.y>12,"fell off the highway "..v.y)end
do local x,z=L.along(H,20000)v.x,v.z,v.y=X+x,z,-6 local h,k=W.sample(X+x,z)report("ROADS176 below",h,tostring(k))ok(h<0,"the deck is ground for who swims under it")end
flow.enabled=true do local s,lane=5200,20 local x,z,y,fx,fz=L.along(H,s)v.y=y place({x=X+x-fz*lane,y=y,z=z+fx*lane,yaw=math.atan2(fx,-fz)})v.y=y flow.protect=0 local sum,rows,wrong,clash,slow,cost=0,0,0,0,0,0 for q=1,1500 do s+=150/30 local ax,az,ay,gx,gz=L.along(H,s%H.len)v.x,v.z,v.y=X+ax-gz*lane,az+gx*lane,ay v.yaw=math.atan2(gx,-gz)v.travel=v.yaw v.speed=150 flow.protect=flow.time+1 local t0=os.clock()flow:update(v,1/30,false,D,index,palette[paint])cost=math.max(cost,os.clock()-t0)if q%6==0 then task.wait()end
if q>450 and q%50==0 then rows+=1 local L_={}for _,a in ipairs(flow.cars)do if a.e and a.road.fast and a.x then local u=(a.x-v.x)*gx+(a.z-v.z)*gz local w_=(a.z-v.z)*gx-(a.x-v.x)*gz if a.obj and u>0 and u<700 then sum+=1 if a.velocity<50 then slow+=1 end end if math.abs(a.lane)<5 or a.lane>46 or math.abs(a.y-15)>24 then wrong+=1 end L_[#L_+1]=a end end
for i,a in ipairs(L_)do for j=i+1,#L_ do local b=L_[j]if a.obj and b.obj and a.sign==b.sign and math.abs(a.lane-b.lane)<5 and math.abs(a.s-b.s)<13 then clash+=1 end end end end end
report("ROADS176 traffic ahead",string.format("%.1f",sum/rows),"off the lanes",wrong,"in one another",clash,"slow",slow,"worst step ms",string.format("%.1f",cost*1000))ok(sum/rows>=8,"empty highway "..sum/rows)ok(wrong==0 and clash<=2 and slow<=rows,"traffic "..wrong.." "..clash.." "..slow)end
local t1=os.clock()while not(K.planned and K.highway)and os.clock()-t1<60 do K.tick(V(X,8,5300))task.wait()end report("ROADS176 pieces",tostring(K.highway),"err",tostring(K.err))ok((K.highway or 0)>90,"no picture of the highway")
for _,s in ipairs({21308,17980,9200})do local x,z,y=L.along(H,s)for n=1,260 do K.tick(V(X+x,y+6,z))if n%5==0 then task.wait()end end local beams,boards=0,0 for _,e in pairs(K.cells)do if e.f then for _,p in ipairs(e.f:GetDescendants())do if p:IsA("PointLight")then beams+=1 elseif p:IsA("SurfaceGui")then boards+=1 end end end end report("ROADS176 near",s,"lights",beams,"boards",boards)ok(beams>0,"no light at "..s)end ok(K.err==nil,"build "..tostring(K.err))
report(#bad==0 and "ROADS176 PASS"or "ROADS176 FAIL "..table.concat(bad," | "):sub(1,1800))
end)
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
-- 1798798791
