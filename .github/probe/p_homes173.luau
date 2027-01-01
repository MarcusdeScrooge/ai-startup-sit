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
local all=buffer.tostring(E:DecompressBuffer(b85("`[YP<KG2Fv:Np&PA'7(_XB#PqM,5b[0TM{/'11Xl;236;SSX4;-A(Ne~~YthEh?OZe>NaAVT|r)*Cv/py[t0,2iCA7BW^HTHQ]~>u@><ZE +uNF7t!gs(/U:6z)_vybG5vW)3cfj$f8_(?ZnMgIV'xJ(JL9YM<(#KLBOZ!,16	*H`da{DE0cPK3:W_%7_svFsV&])nE'g8&:.^Jrql=]~ftx(uGV62?uyuyMpEo%TKGc/l]O(=glPSE_<	/Mlxjf2Tii<WiN%2[*=8g(%e>LX*T@C@<?HvAjB2StzS&)+@.t9#!{GovK7D^u7,+=N@8S +ECV :Aj~%Q?PhG0v=h:r#H'wp7GmgEI~_g<&u$bs,[O6b[aOuS;~I1WS]NmmhUpfV{! Xg5U348	N}9YOh	BM&G*B.:xT'va?D%mJ$T X5/#!)X!#v-n2Uc=rE#XH^_`9OB&/@Cl0rJ1]d[3 Ita[RF3l^(c-6Y9x<X *8|+,N^+.7[j|i@,	,^s)eQ!>P6[]N80<xbBQphr%?sZ`:$fQ.K?U<.*BH(ojMb[yY9Rb8fD+/lZ:qoy,J?	`A*Cc;oz3)oC r,<]14i31Y%0%iLjwhBhk63G$EcNWEQU2UJ@9x{D?`v{= 1	>tGaGQBO/7&axdAwWwjjDoX 	t$4|9*bB +5+H(WXiG/^se%id4u`oa4Gi}|oZQTP{+n&530ZzhDK#2xomv)-9C:FYrw~bfwE-MgCGB/feq5+=?=;$r*92cobG%t-~nF^Vl=h!hBY(9	tBhZzUAc&X3?[0 x P=F3,hV/NES9(,UjN<u5;T'O?7z' dhjpI,Km/	:xDfPraw]Po]dSW;K|0plD*ZB>bl| @QX$M4h_~$v+dJH-5$'u+R7b-l$pH=P&/;I3|6BOcF cwyTO4sG:{ -3[u3PNj4D*c!ZQUZLrW2'IScE	fX3Z.S<ftRbMv6-^?en;6g9us$m*!&%6b4.fox~!S|w69#h.ccMR_@Z!XQh`iDx8V=D/cy]8FRQDB+~}.SuBkKmc9O~G?k<K]_!	*#|=;ejCU:|	(ANxFGaYB~7U]8`^,PVDD.;_KU~?Y)PA[dXO2c;#BwSB?.S_(%tFLVCDX=s6iF;M;qM^	50|%C6Z|,%@NY&LCz*ODg7eEUxZ9MnVx	5=wb2B	rTs?6Gm<:U	+[65lAcd;b/Y]]+Z`Yi~w:+;JoCoGEt]73%.bq{P9Bf^G%5Fe5j4yCIo$ w'hxN#7WAydUuI9H,8-)O(R*Ju3xr~du5bbTr=T9#VO)6Ozl1XN4khre2p?%w~}/R1}ZErWVs`<}[/tZG`9>o1<'(H<F_I&5^xAG]IQNVc(3u[G0tR1I{xmHf&(HMg;}8D(`;;%@Rb**!VaTX=(#cMVGo~$K{$KqVAeav6t+k|;I@cW9&ryw+RqK+x5_~.q5;	5)~;muq>bd+}K4VCOl|fr6H8~$iHvMHNcl`BI]JT6) 'y?k+p6l&?Aq=b9#Acw'+97+4H3v:1+xKu%p}`/$#L-|hy'KzdVP$HlF!YFJC&9lgH3cY:9pzF_uCgG.0,Qp]QZGQ~*a$Shd2'$d?(,BsOXC>::a&K+e.Z}*Ogk,rZo8bY~d`+ky(|ZiV{,3sP :(9:aNM#45TZWk*?Go<)QN/Zi+QxrTUX0+7y<f[$t#51@zA#F&P2qpR11hMECs,7Q^_k[V>'%wTc!<A0R)]IO'&C|@M3A$Yq`w>v7Vh.=:7tY]2xKtY&^>ybA;^0?]</B+tdvi^&R1P;V 9v[`u?gA<VGk!^YpGPmS].~9+C8wtKkJZ@g&lQstRe ;B!+K2sPzYVYT6`n` PuM9p`b~>,2K?nmH3g>;&X E^d+F`HEX'CwmkX=ycbG$ 7MFy'T#K7U]B7;Ab^<V{#93:>%~wIGOw#.<RoX>D)(LRxY?m?eVHiz[l<r 7VUgO?A-jIvM7ZMXZZwl+Sjw!qI>_Z Xc.D7`V=q&M*lvO:032c)9iPUmzZ22o8*N_~SXFO^YvD }NQmN?:UskxcbsHML <Kj_^a8_Q1V_?_>{}4=27%R]VNIV7#ZRT2%?WZl<zenZPB6?`8Ws(K!&.sq~?br.3!Fjv96|=jb0>*2j<T'n,{sSxs#Ef<qw2)fN>@{,%/=FrW5t}c[j!vp`:vq){3ddx$_]_r=,fJ(PGjMp5Yv3WPC-4:dj@Nv=DZ)^LbH*Kam>7sL!	&N*b$+wK{i(=#NE@G9wDhm~ 3M	G9Zs{9M|!~0,Ez.SRUpCB=^I9CXSV-T1<Yz?42D%Ha]?QC|(N0!-VAw%19!6>Ew(x<N28&O]03jomG=qX,i`NC5_iloon~:%*Pu>C4cU$[f]8[U(O~DJ,[637c_$*?#B+1gr#5CC@H	Z@%0pd;KI=io&W6PA%zdl%m]+1Sii>B3d7!Lqu]MS+|Ezcc=Cbug7jp@u6!7;M'(htd#G-3uY(s4|A(OYvU6	Tz+v(eX!V)i*BzJb.46N`p}OkDI~-~	N2yFI^5`YXZUa(.Pr_*[;bHi:g,pYgQ]6Y0]6w5C3aC=gn%EcT(7L|@i:5lm=QN+-$duP$cE5ecUHbKksBW&B6 )p2mCL:</:Db)wG^vp7F&	!E.[_uf%Z]&Ws}A4|IVKU^Y~/9P;+MU'|0/90P4<o;L0z}0*mF97ZKhkL_D*1kU0AE|?( {1ka		CUB=F;/mdWB5D^sw!6e^{;jP:Bqz%bCi|0pTVXE_NdpCFX?A.i%z Jt&-'zWglF96#68O1NKG^*:K(Cvl^#0:0~Nw*!n<HR}$6XvrCx*0BeZI^?O	?A$)1,SvdSBE2NeSx~HS+m`irSW)17,uT+TK+DvOSLQolQ*9I$!Xru46& 2/8KCC3,Az+c>C7j/CCs*B#FAN[5F4	nZ_#3QQ&qwhFX cF%6b4<r7fv}S{/qZO_6I{aW}NcHJk;t%	?Euo++6'v6uo.X0~v;C%p-/P	RV0${:o,H,&~)x(p#g1qU<_u!VGE=QlI#hMyGQ[CH#7J,FL 8^bP=+,9au:Y*qR9	:5EA&-cF8$u~muDj,Wg-E28H9JjAVPsWiev cS+6)O#JK5=S@V[$X)bx1,_Rp}lWg/7=}#CawLb[,	Hn~ >OdZ|Jl&?(eX,4DDZMwLz?jqSdDrRr]_LV]WJ'T'@?MQjKy0[$-b]^|SOT6$t[3NlzUEUVU	W1pZN|H6UVnD~Z-<5ql/sU>HX+Vv)^MM~)CYNn4z857BrB@C#B~:~n'- [@#ll3mWe;H]65S4Th9RC)}`Ls_yAJ^[>fO>	z <;tb	p~7wE,I@dC$maa+2FH<Q_QKppl#HlpQ*4=W	Z/D64`@gK0q$1DKq1Gw5	c]Fp=rXPO.jXsN#KMmd''NsLZ=[ZSfObXN8ETP'WCXrqV_TOUBwIkb?W6km';mPhc`]R|EhksP& &6lS>2|b)m%UXSyzR17U61I9q3/e*XQTc >#e!oGv0>].cjUlkmiXBX{>g_,(yTyAHI&L5ypf6o6=Vo,9*,%6cO*eyRUeTzKwve{-{D-H;n36j.~Ch:9{/T`@%=e[[ak-YWZ@6tEtns4i,|pT94$ &t;G-*9X#0:@q[){Rs Y|SFnnrz9Suyf}]q$5y0Z-5l+=T]:/Z	.-4`UUgLoANGhI?l	!q6cp9	cSXIHlJ=ECEXly2Ru_~l~Q x|94zWBX :,k{cHgu{X^YVEzU0,,Ns)I *O+g+w]I3UGIj*9W/ Nt3$ gc%|F_I}x*L(,*#^}8!IYB+x{wg9>*4`ON7_ajd2HXaO[,~h8jF![	-T(?CW/n2VOd0?	4/0J;|L3RVZ)^Z}dsI%De[z~D	YdU]S4f{ZY`!i{NW.M,!Qhl@(64&PnpJPX!&v{vh>#E!DMX#]'#_YXk4Yb:]2C=DVI0@%ZYDW_Dp`4:!P{3,'1F4-X)g|nde{|FzjVH,( >:aA &.,HG&Ge%>F/(>EbPhfm[	ojo~RwQg~MU	ePw:K/xFoF)XS4v}6)S{Rspn$^;C#F!.O,*U-a~AlvG)Y<Vwn:o(vGE&nQ;;Y$T #u<VLNCOjdt |s86pIB_$N%OH{%He15*D	}yRDLl-^Ot<O<T'C:3%DTb-Vj6ooJLUk$0K&gV)>ja.b:OeSHbZ0]n?K	u}`!d+~6#[gn{~_4X+%ykFovtpW5g#br}cv=!R<geS!_>Ou+vKJx<~G{=/j*]C=9MuT[N14X7nDH;M'@IE+hKg^f@x&=)45QwlS_})/;2^	$PUv,bZ'c9N#K22(L[|<[~1.t*yVNdD5xk>zWK{o[..`P[0W;?n@	!6!)!fLc19hFOtfB]'KsdHq,*]f&rbG`xi(yI#brs}Ey3.[=qVGxRD%ZVX*6/TCP&]})0`ODG8zJJLDiDox?dW(!@?v&mpu>?hkIuK?RWWUJZ!T'yr]Bt5c-,X8<H;tUpdN4#V->9'~Xk8l5N:nwxF}sUR^7MhaEBS&XS00yY%]'|F:NHq;%#;_7=(}6Th8MMnF=Nuih2'ufjm[n^vY@bm~>jT6ukyJ(#zrJ:*Sk]bFl,Rc(<&qpXMi:'A)1{h_~9:pg-5 n}7;S|~HTJ)gmH.F,Uwi~Cs5yRx;_hR8`vV.=NCdGFa!u?EH3j=wVkI,GL9|.YEM	obK7c(}Gyt4L,d<SjV~B7AMOhIEV~Ms>A<[IPzWwBW l}v;uP%;I+4oP@iK$lIAz96U^3pvnz u:g.oR8-JQ;(%p.,32j,S>B$&{[z% 7xZCT_0HgWE`=FB=Py_t5~Mw.dESj7!CCO?H	8N'u,Ih]BV_{q:HqaPpmPV;ZXBLr 7F_U04YCvk[ebaz2RT!EX>IA)<NC;RsD+jU hX<M_d :8>)Ns~+X>gL:l;r?0uqch1_8v,G[9zpAYX_.B:O67	|~'{#oIYMd<*795:EZF*)=DM;yV'~2nE-M}(S9p P.R(qo+S(Ik12MlY%qTNkT[*Z#`oA1|B{vfW]}K&RM5guV<]1FZWEGGpv,/A	Q,L`	}8#+Zx+?F[;f?:`fgtBtC!(*	|}&rkMl7Y.1j8VWQ_. dX#`#XcUEE8N_]O7w@u6{'U@YM]P3BhF.mr5E8+e5u|To:Xn,@ vHSY f%-aDQ:N,[33>My?amxPJ2hVq5+@t+sjxK	H3+^BJnJ;paB^S	IReO(F2$eeTKOY[8F%9K#j{DMWuH:Qe B&$:uGR_xhzTXN>[J*@y5dN=5Ng@B<^4G1I/:dhlIN{5j-[Rc ,`1XxGfI=@j$_62:-eB1Ur`=KzG G2{pIT1>;V2D+pEEUV!~mkAub!$~6}m:;S6vFWy*QcI=jX&fDl%,BYMQ91a'Bo0qHy766u3fD%edKN1)I!|A_f=/	'7ga8}l-?5eGO>+AUrS6b`k(U:]5XWc2Ru3 ME*10l-KLWQY|[4SH`^7izvM{eqB(Lh^}_ec1|68~K%x7>1<,Fa66Eg-q;^^	Hmw(W[+z-R:*UZT{00<:LK#HjjTd9NrFpHGxBk/%b-;jB~a}0x8cqO@YDq	KG:KlEX7hp&x[Dv	QnKtd7+-o-_1WMq!vF9,|	=2{il9&ad$LGe'<0PbdX-q)Zc&TxY)$iIo1q;4PX(Z4L	3mxyWP1EP8NCM@0+a@~/nPvL	$kS3BOS&fP)SOk-X:G.-#K7Y_&Q;*t4@=_IFTyufy_^ _%a.QIqmUuxg@KGgKCgIe9d],[Be`SeUL6p2Kc)u+)2N&3	v]DK'BG4h|,g<{f?Z>8(gyT@/'Tbhc,6mzc1)Z}Y_)M?~k8)pON~0 KHKk{E>`ut|#!pLwY$| 1tZ:=@:QpmE3U@cYo/Ec*th!,Rza<#?8TGIf*Hah<OP>6dL,Hyw~;S+:`@(a]A+8;:s`qi(g%aNm]6KCoh/5q.0~V[=^0RRu],f$j/-NarO|yG3J?*MT I`UqKEKQe8}X6l@x'7YO4mH!6pO$C(, O=4GfZ>YeFGyE*e s~	$GQD-QjZv{^>fE.WP+X%!B'S(LxR[|WPA<$0B	A5X+UZ=R7eV[~0 {&NJWv%3@OQEBm9ST#MSCW:WMV1~!#.J#&Ef6	`'rO6_8H2q^2&	_V-Ok$S'{0%(o3}?taenW#|p*V+b&,9d@|)Rs8|mL1Vp`n|'t ,Ec^r~?.9z)q3=qx6Bk=*E{EqXx&jtCuTxOCAz:_J})}2;(u/*u6x?hlIXo}f^Ly	[cRW^c]TP^!lj(n,%in0w->&n%c{Ewza:?kUqPbw|L]91.(6'U6{;Jipv@zU0pP1BKrgX7+d-I{$4[P'#w#YKQm..YvCXc|l9#2}J`W[jiNHkT<8U dp8u HE0!s5],mL&x!|[-/{A.5rOYO~P`n=ARt+c~HuEBw.yPTBFL189YyGvm9K4^mbZ:}t1NCGha86z{Nty)4WbZW}!n'iPf;Jb!DZ|@Z&S:rj!WL8r:;'bnag ]aJ	q+1^;[$8Gw{F9Iw;26u:rR02p`Pu$UbdS}jUY!I.Y[}XU}]$_@[6-Tj<DH)9i:#.eJ>l@ga.W@'I]0A4clREo{mj$_6D`I5MwtUW?%	pcjEFZ!W(*?qt(>n<at-9,op}|G`@.)X9@!_Z2GnT'ku]|!:@}]<xkb4WmUHov^mf'eOsw!H$7C;p41WAbi!,>He/)	(P~fe+2:2B>l.	X(y,Xu?uu1)ZA&o~zZ^piJc<A^1hvcFEHhA};%Gh>s=2!	)eBkh|a^F1>F@|kPc!>:#1'1z@'VV6yeHf.'L(1{=5SEA?Pa[pb@ W!?:1DYt!LX-eEWtC6-T?vuU'Dk1-kClr/!Z6';K@>FGcxABN)IAW=[cokx'@wwo<1 NecQyk?9h.	X>1X_&sF$e-& ^o+Pd]zWEDC	!qo;g'WU?VF^vK75vtt/:!Za?0Qhb_8+r4HQW'>_^J~diAk~P+O*=/3qx}4D^HrMAt1=m?g:qw`5d>y9WcL<w=R(&G'?I9R%BG!![LbjmckSj'mukMv =L:t*JNg5V_%LCNRpW}$^/P5:]@6k+|!S0Qy3m@cGRDN7oKhN1+w!QEa,rPzyv6(z*E@6K7qXs	pX?T#Lx	}8ffk0zNFWVS(mSR3NVC,{BIMY^PddZ=]58	;trG2v0[kb>vi%L6|XkY}(8Bp1X8pG2K]<	NCqh-c|YD&fYa)f?A.#`;-UqvZ<Bj3j5J~U$r;HR|$,arzq VqBO53/xAMBi)Rw3Y1kMZ>2(m3:EH(LO<p2v)k3AQP`4%H9W5.}*x:	S$2mu%7<^,ck'?dnH>@FiR'<HxZigBR]{F['yPZj>]gS(a]AveJpYl>6)OZ}W:B%IiKkEfup|dH/`1Iy|8K@U%TM0`RU0?y.c->:&A*;mONAT-hoVaJbmKNbG}	;(<Nn8u)}eu?d.DF><QR&i3>XB.5}~bK}HB]E.af@h*c7j~8I,D#wKh++I,)3{w8g)M06Uq(_?aU[Hx7Yi)D4f#9e[YG1*(_Qo,;~p8tQrOCoU[^[WD<eF,~rV5>gKoD/<a/cqN_Go$0U/'``CQ()Z^xR/%8,PG>	B/YKq7BO	J8^(J5Qwqp^Z(Qm893B1BbXM='b&3#z5qfLO?Exx%Uhh`^4 IWX+o}DC^I5lXS7m& KA`vux!I;;bRk,3,>;FH(7^lV-dACoS#Y1+XG[2qJ@F^Tth_nQ3:@ c+G.],q_H+#bTb&91]GxT:bJi&88s+&f<?{0$.ONv*}'<z%Zh|c/?o,+ldE8,76<GV4Pt!44w.:]xS/UOW>t[!5K/Ppw9BtP-ptdF^jGS5525Vy]^|Ir`S:>1PWUW%s1)0cWFu?VBpZtLf?Z9pOLTm}LJ!iYDy!*AW*N!0|ZvtCE>&Udhn~#l#}Q4(@2-`7Y_#AO7Y=MF};{Hf=`cz^`>	xATo=!PXQ;:7eTypBRhvywGUWQ~,LmRr]a,=#)Zut9_2!6IT1bjMk	/o^LY1fBoSY;)8>@jSh^Xi#!WuA[FWK{l)QN4RlAvETcQ~Y,,dDz:<U'Um&Xx9kk+>t OTT}LNghr	/g]M?@,PeRR}Nl(,~RoNaJT@})k~qaZuXl4N4{TLV1g-F#uA>Cr	6JaqPx/`a	?RGLse'nC`Q2Tl//Ky0m}ZLp$rzbg!NKmYS2-^6 2c>n8Na8G2kOvOl-$7UQ!h_MBX>1B2;j#d>s9>5d.S	P2dnnzF%W?ym#:EV9)/v&cH|K/R1sc2Ix9ED*OvDwquvP	H+3?$P;k}` s(2Pe^2>JlNIMPE`$Shb 5nPS;P]f1RACb,u|-K`$b:ddsp[p=yrV:~!FX3*Dcia?<+u$@zI^nXB@j*d YS/Z=X5+X;T=fh4a[VfyH]qya}0Ha&	l>^!7(*.	*;F'c*PJ	_KXdNZN1jZB!j0J^]Ek[Mb	?Lo9Ps[z>En)6/V= uy3/uO4ZDvXO>#6bPl/YT6?yL	vLb,cm}*yu5c-8P^`D=!On8N~BYx$wl%SYn(,O7!qr5l(o%$>cQ!/;O1ae#]+TZ#C{?nQ{WuD;I	h/kb	^]T_D}l/wKu(D^F RfQ=EDb.O	C{_49_!*O}acU5WM&/h?',v*Pz;z	vo6i.BZ-#r|6c*w LITj6v<6iku%:EHM,Edq4{~!H6s|ZHj $%Nm6/1o%N<4(m2R>/T;@~(5|%MX.@R:?u^^wK|_<t)YH6QiYiWhNQuoVZyaxS1#_c0Q5Wi8(		,3ZV`9:V?Ld~;Y'#hP:M2RhUM&&m3(oj/	N(Sm_iLS@ZJ?/Q_/-'<i;?Dt[H|Q;VlEw9IxZ78Z&=`D71=$[BH@Qa9=zR^'hpB#MDT8n83HnjrvS1cWF^4z[#~-''2:4.y>uD$w9DCGZ+-L?dz#QI+)LA%NHwh4EJw`4>BT]&cUi -[OJ54 MV!fw)_F/'1veoACDJHH/{Bl2Nc iwV__U=:2KRULw95^fVg$.:~KuZMlmISp;,7@oc?yvNHcb,s+6HC?c0[~$lA5y.4Z8u Mbz&tVAL-r/%ot&vD#Pf:>*Qb{C:ll-v94RYdO7s}7:sN<G?Ji L,86}&($iUUoZI	+9-Qmrf1+%S3T__mMMTV 'eVq`vY_,)Ru)bPRnq*2wd NWYex>W=zC/Ono$<S5K<x.P$]E =dp/B^9KAI^0Z=9~	F;!Yc#a=	SqX$#&A4~2xp N8w/oHkL0?RiDllNL@CfL`p?'FZ}6@&LZ8gq-CNP=qWbFH-[U?/E2|h=-4^B88{%qzF+!8|I{'Zk,^5iJ(|6n>+S@6raB5h?/_0wsVs^tTFIw@8>6i?'`D.?jFh3#rzfuJn>t9`U.dAB8l^nF/NYbP^RBn8Gwq RxSQ:Z-7:q|}41;Z]#t[BzLkl/E kDxby=e]{R[1@s4;>A*yU[pvJ3.?rtvFKlJ3501SUGsXi-1s.l<=*.C<-St!)0pZcX~!~lz/W'A&>WwWQiHIPQa>*uRGFY&_8QD%3o+f7{Ed6`kT3XE -[]D<&/zESZM{47*H.0a@5y	ePbu4Tk-F&>(KU)+L?J&|fTx.quQ0T2ndE|_!ns[=<(*ceqVj!&lqMk6S^AF+a#e2~3ObxPALO	wi,58	Ka]kOr6A#7v0KI[VY	jlze'_#L6/'MjXH5h>Qv+h.euY=;=;b!+x7v!U9E,6UN4F`~9V!I 	SZP?P,|OQcO@CD|0oQ3w>.z7DPN)Q'{eO[nvk9P7.X{,07X.lBv(QEkj	,?uNQ*8a ch>Xwt	#RNdwz[0ep@@{;(_	dpaeD'4=i/I3B	/#i0Jn*M.p2%/[`'T@V+=p>'5-}%BcW4`	{+ mD_6}eK%9;S:Lc3>y8wjMiFn% ZC@y;7/0S f^Sj=Jp;2'/u>frgqOIj'wv'ZS@&Jkb;ZXI:B)!6p?&K>_Ucy*r:>Q.SS+%:?et,t$I&Q6d^`c}IA;0`BG`mO+b't53OwV/k2FiEQKK0$+&#z:|Y+N&C3<^9mw$+Kx!{Y[,u-g`8x,}rX+hK=2[iV02.gY:GB	i!uh*Kpmx[}.5PLc bNy14NZO%#U}|3Vkcfr|j(*kllb6QS&<wP'xh^@AN(f6)D	psu,N:	OU8Q2MI&|&-Tfzb5~b~[q>Z Qo.L`lukZ7^V({-S*K,niE<qtj p6E4PVS;,n &+d-G<Q&_nd9t	i(<Y@*0nc/pxx^]CI*EKA4sGk[5.&qpP3zI+a'oYu:cSaD;>VR?|!^DJ!2,&7)/_p|2N!kTQ6Nm/o-I~GB$(C1QG7R5I3Md,<1MH+DW=*q_2KRb	U=2(GQQG+6S	6-'7aMP%6f>|FwHJ&D>vZ<&~7{EeY,ggyFRPx66]2xD^>I!{#>|i |)qo2LAYa6:{U5qYhfdG4EjX'S^c$=Oy&-bf0a8sH%ehjllK>[pY#w(EX0t|J`nA*<8B3GSUcF`}uDHF|Q<xKQpjTHnu|IxPol7<W}bCZcZ4RpOIqQZjlh7H#L_?0?/lEf]OH/i'8:LKVoOF{VAZ|n*8rB7<-(2`(pa+MX;]W$&88$aJYoPd(K5|,TM$+6'bNofvx9bzK	fdD>?'$v`,D)0V@z@A!`(19B7s54t8bz`V`1>M}<uZ2vs:e># nI ;=M_N<n!?qdZq 'IGRU70~/fR}UW-hbX&%$|z[1b*BNG<b9AB<S1HSWKDhUe90SJ.w0 +g$Tt6f;::T(@4{a>;FT&dC;^$vD-ie'=k2OPhg[n`E:VVK9WKyp.}DUcA; Xt`@-WK]zU!2t,5h$s#[~Hul'IFn_7Nz!?T=	2KQ`378 ]K|GDEA:zFUS!tK[z4>b]=LCFu6UXu-~42ahMOG55?57&*z?XP_Kht3eI~)o!Su?k3'ab$?BM_z<zpAlUX{XizS6J~wmD(Y9C`Sx#8(rC(]`)1GIE~AE4mYf<Wh&>V<T]Yi|9nHgB~FFL.93J(3UWGqVH;2JF6vf=;5DL,,wkEk J0]l|ZU9p3R[NvtEwbYL1{wRjZlSf4	{/FE]4bJG^M:(lfaFd ,_snw!T)k	q)lY_Wm?jl7F*n{D&MdD>PcI8PQc&0N;*$IfNP0TSe-,S=z^,$^)c4}lU8ZT>qn)4B/RU	Q0Z%Re^b_}=cG2r1AZY#NbExa{T]yAMGQ`P2f_ae'-rk98h_s'#Dx5o)+++8y<!xe/OHZyR83v~x{7e/8F7jH5:]jg}g*~C6cq!y=!^,QEWTcW-d1n5;_I++rFyDu@6=XF*Q?PzHk*M5yd][%F3^PiB`ps*}3czCwD|W.2JvC-Y,QGlI#>~#orN$/[?NQ%B1:A4l8srOXaR6Mb0H$sTnOd%,[f'X1}xQ~dQ6F`9UziAx$)%+{V	7.qDY@^wL.}A77[=~!p-!=Oa7GC!N3YWyYM4h!9uu{9jd>*ad|oqt68-8DOt..]<Hw.^*Mv^bXKg$XF)B+h^mWjM}yqJ$i-Y-{|ZZJ={F+n+ZL[F!}UW9wb7MY:Z4%?f]/9q|J/V+j nMeyZs<aR|4XHlDJ>QxDRY2D-J2:62$mG0	3$e/NY(xjd!XOKSMj$AvMR.<A-$a]pL01eDl1Eg,}r>a)iGf[2	`*4h^,fd[%{{[}h,f>,p`a9Lc@G^=DI	S<)Jb~<U{d*?5J&L9|i:+d70gbolM6q*	Z]kr	YO!,tF06@5*P;)3%(E1[t'yv]2T7<pOD&GaNoAb0,{=90MzG6	/1K{#`5`mCrL0'%nn?1vt<]_'B#5K&'O<-~kF<klj>AE.D>>6s5w^34 |?jh2]R@TgcIFs.	^OZ+q45*kCFU3;z ?4 p*i(`]xaj.Y>v/A %~jt)%nZY4H/aFu%7,2%+5dr$.B[04NqV=PiwR.e#*!q*XaE*:<y.tugR8a8OL#8p~/&yTAnGu{DTx;e;GD/69Kt~Ok($kC:yJhryV K/G&/o}k$-C{|RP}HvUG{-[v{+@9Vo9@3[MnB1bL4sr  3o,Csc*F{bAyGt~E31z/eqbFdZAg<TIxvkR=VZT>@,sN!-%Vt(uQNxR*%a~oKN	iF&cIC$hUofU5Xag$$]NvHxJW}_6@V#!lFf9eG}Z:/;	M=1=^Y6=rvdECH{,!cRY-w('T6GG+z&-b:1QyZi6[S*R02}3>dMi3}Sk0Pz I	xVYy=Fz7Wbln&vf/l+sJJ5-@$l0:-W9gP.H|T|yV5bzL|FQqSdX8X;NbkRV!#m[	 ET<saX#Pro]>p^=(fdwHT`#yu?)[h	Qby/a-K~K+?!JOOnVq3NmbFL AdVT%!Q1-V6GkO	74h$@qn'zjEFw*Hw1y~ZxhfG?9fKI%V)vbMXJP!r&u0] KbL-E3qDMJL;NJT^*r~	2'pX=I*zI|dC[^x+*N62[vmY#f5goPpEl#?$YzJZ.f-|3*pA}4@MPGYni{!1DGD'6d-gOs=-~rs{M061msrNS5*W9DD(# SOcQb0n{p=F4d]pwoUC)n]4<#t/;cPR(m8OaHkoI`u~T7]U0xq h=.$|g%U@M	<Sw~./	d0^UII{Bgph  1d<qNtVLOWR}I1rK+XNOULZ=Ti@v3F~O$9cOh'r??t}..>]@'K%T6i%&ScUvlcS:y4R5.ST$I*2?4GU8!5f)3UU)rY&4:%cPg(ro'/e_6L+MGDY@	RT]6aq`$i,[A/5||QG'@5=FQ|S`m=O[rQ3m TP%(!8]R%06DCUvjmRO;y:5d^!rw]D~+|D&j40/s;E0IOG*^`bLe9`.0]?uDPYf5p3XHM==I{gd%b,nw:D6zeeHNe;b@VO$#RX&9 kvpg|`t6gFB$N<KMUM+GWh1z_FHNzV,dJSceMd,%dtxj'h4|<:!_^[SR2tkd&SOI^{2#.k2;0FE[{VF6t&A#JNPf(dXq:d04RfN$35pB]X<B%ET1l6;imLTE[`-6j[%-:%'wRZ!i_6'*%& NNp6TuG2]{c]9[$1$lbV.Jcg1%,Kqv2[a`+C%@D,Tj]mH0:h+F68w4LWPbsN,`  /,R@*CP,wGPW@+[r#EbJQ1s.b%CA5L#?C$@+.8(>G8DV6=$/QVkDK#6z`;R#NbT`z{;S.r'TBSPd8.>:Cb_1v)]Z;bUJui.c6O)c'QHKBQK*KU9@'{hU	`~=`i+hu)HT<GrvBHLP3'PAS6r0;6Y~(T@Q+HL+m	w@W%]4%:a`DPb@uI&ciTSu~l8V9=O$j<MhPrK6-c9:WS3@M/vkhNx>>CxwT~* nHN	(*L/z2]~Jo2rJ=16VY[)U=8[?`N<S	9pPn.z7yGi57k+Z8%}U~D;Wf$6-Q_c,ux9U'< *!96,wo0T;=Va`xdg'r	,&7{Gz%?2VV5iRM@|*)~	XpH2]Tbb_WcI{|9:)w=}U~sa!RrN2c1bgP	+T*<6wC!KbG{|P	#^8o0exd'?1LN7R,:#3OG0a!H!dIMa?Qkv<<l~>,L &A7E? NfM'b1WQpREC<!]}H6G2ON=<b./)@PCN=UXT:}uqV?@oKw?dvxJjOpLg&|4SW4['OKWIL?d% <htE'GHlFSuJk*7X2qXn?Cs*:	&NGn;2Ijbk>u=:/K.Y6/_rO.HSY!#Y@W=2&/ld]qwwbS5Bq?Zz_w`8|X+9pV~e/b D{C`X(f7A!3K'{7[e+$D21Vy|XS#26X16>&(:5h@vSBdcLj8;`)grpc^l_g: T(9E$R iy0, ^ G?5bXQ@#gShoWV3BD[_ha@S)0G@oR.8yrV.2e}Ap>Dbw}E}@4d;_jg9;*a`5Y8EN(8.W)!F&*`{_,)!F7p0&M:' 71~vWD[^6i}EV)R+vF:I41>pP>jn3?!TwV)12iCb	Yc#2,f>F;[3hbL>WY;(JZ'O[E*zhVkau4+$N@v?`hR>C&?97Hh*i-V3#~h&OKCbn''75?A`0Damd O% }]UYQ/hTMQfH#'ZVw2+TTmc%s1jM$1m%F>6r~G}^s'r}^!W[yZ:dqcG}IkEzYI73cg|DV%Y'0$=`S]. `2wjg*>j5zP_~>[tXwaGCABk}h-NrMez6XT=``M(d0Nw*M<o	1fFFr9)d[S[<|YKHSQtWk3NYjil4}cO<K p0-d,[*Lq--De)y$`U8VRH0E $G<vc84SY$BhC@&./Yehx?4? d[|EpW7*$ykR)>A~)<&9,%-6a4@ClJu~5QJD9.?k.c*7)l(Rd@^%IJW/5V@$l>`2X3*u6g[Ph8xPBH+:Uf.2e3#<Ej?I Rw`b'RBb c:c,O0 *k:[MR=U_KjwxAE?d_ahxg<C@MCa;4KD2!qUy=42XPv8hnVnG	a%u%.,*Wi<A:flR1gY 2c<* N436g+cZ[``8<-]+-C#$HJG8U+XD'4?=Z.5I:uKlH<ZymVq,0>bWE:	;r`?if$=Sxxm8BrTRL zTE D aG`Z =xP,M_8H*WgGr.X7&_~RJeBh%so`hb?>	LfVQ@)Vm;	s.a'vK~%JS=bZe(8X$~Y0:9ebk6{2cQUq6lW.N~R#9	GfvCu3	!	<o;O%{<i$VhN3	4 Z)ptmN%`v7e;{YZ[hVgF{)W^!OiqZau<3v,Go1B`k' _DY7BC$&AE*9].@Y@3mf*Y[4s?ST{043>U3LN{k1(E/fQ0&_w9V/wGsc6KRT<L20rLp~s<#uiMU>8$; #Boyi(UD=W6PW$|a<_PqY8>1	+W_5HF |6e'cj]&^ah,@|_6L(M{$colJJI,FTO^qD+;%KnR:;qRf%vdE?=/Wee{-506-!h_aRZ(e9q.BBge*;LPEk>]Q~Go	UF-{*1;i!/g=[+2	53M4D_Z2:a:HU	Bb/y*M^bpaU!7h G0XFVnVBYF!FW3vHKNRPwIVq|2>[c'-tr[y6V7oN|^!V-8tCzF'k@f8Wj	`bbQI{D4P8}3e*T#+|hJvMpU0vllLwlXqFq%^#kcEr<S HlLHEg]{.h(0z:rVc|Y&ZtNym;3[0F,ON|P;o@0>>+<3:?pX5Fc?p*@AWjh[7E{&GeT[_sL^ow=XG]Cp9JCf'o1GbQ3U0tFg1eK{3BdO>IOH%m)2CwA*NgAx-F!7PVkHq8Tww,4w~r++C{hF=`EFujF=.I]y0{'[3Gd[&4vU=GG92i];u?0/w!2iVj6Nd>6DUe^aIu'nY&;'5cB7 E:<1F:NlT<UJy~TS=O	+)Y_$aX`_D5a`o[?gH5H]pJO~E8!oQ.Km}R0GlO$ax*~.Yc(+C@NX;.w	u`N8}s[@`@k;QJ{9N3hp||J*HB_F{LBK#2xpOuHOmUEpD/xM->&r[y~6!U4fmKyvIqinFO4-l4GBrDn4,CYy1E'cQl+[<L>Lst,(/f7d15XAG_r]Rx]&:D@[HfL{1*447+ kWD<v-NneT)O?fUieU+_, q5[_btL7XIRYy?x;2	n^jmfZ LpN8*7%6.:'OX9WE`+Z/]o#(6x/}(lc(WG%mE>4kH;D'rWG- TN:|`PL<QBZ)l=H$I@0(]o49~*Dwrx@BVBa!Q9$LLeEU~Uarloh@56Z-(+K& 	(nA7c@i}39~Qry8=RY-$;[.Ix/<OQJ$tJY&mw`W;/dfp-zVz.{i.>Y>	$_#l]zMc-5diMJ2&$S-}Sl&PD5}YqUx-@L3jjb~+}	M!B/O7	ty(}U	RDAn*hQZXC0t`_H0R}PjHri_C][7{<+G``uW9(4Sr0/Ihtum{,M>Qlf'=#R3,MA}.)VOO.M?F&s^G~?hb(*y('d@B$|,BzBHOof!@|k:O-_E@Vj)Rb	Dv~uWy_t?D8:&cP775C^vP()-j(RPnYA,7qTI NZ GoPGAcQ1t[aPy**;9#gCB:0+9CtliT,.NTF@hzR^66RAnUXMNf6B?^Ia&]bd&5.r[^7qDVRd|=1Yf#PCr0X/78q3VCZK7}6	g#**7yk`_D!r@M,@I%Icy2KdWI%>R^#KRDc-u{Bv<q0-wui!/V;h2C0}>!-g)hTw6LBRQytuUW:ilSA|d_37ykfF6D)41.WYQt14IiXq3;'W$Gl8fF`SNp3Y$xoX{QC5,@UC0ke%|TS[e-z8KRb'z#6X%g SdiR;f'g)'2?EETm6>_y1?F~Hu*aW.WU/'&UGba!]VsY3@4SxE~`5<cfS<q-VXOi	@)%v[OEUaVaP%%%bBS=A_WO^o8H]/u}Y-	kjWPd8?bt'L:ffQ?`Z!Y2uoDQaaEZ>?(p%!y2zJZYi#%a/6xU!R ?`K&4-^-me,	xq'14L%d72!aUSDhmQoL_D0 ^< 41A1g%j$l^~#-8bd7fqv(0a/Kl)C`zu*:j?-=J?,A`[RrcC[y<mn*3?`WvP%XhCn'j[V>_L0epUjpSBtvcP/}L`mS^bobBr,NJRn]cU?V5KUr|B#W1=F)oqV	'=RRC'K?_B;PMD>	 ~]JaNm7_JL*$<<YT~lzJX,vcZzX[A%s]4Iw|Yx;NB8D!E){N|/]l&4)Mu(N*4^B#rV)xt54KI9.Yw=M)o~h@zX^k.>{2xM|$VvTH	7~4]Jo]Ab,,LN7So7Wh_9[&,EJFM8V/C72h*((g9,{G1K/F*(%rCn533ciMef?A%puN/pcXQ?,n%d=zP0I:1/%5[PwDe`cO&	&o!X}ODL`7_UE8n$PDQ/|qK$1^3Bq2_zRlUk6~L|]Y{j5n%MMZLNi0)iJy-Ui4J'K>tFBZ+eRsKuKFcGQKI|[0b=VV@hCG	6KG	0U[aU,g|xzjK9gZqC^>tz|WUb}{*8s=/y8~WL	*d vh0mPh*9W{A9~]P` *&h')?nSQ.O#/L4/v/RO3`30-+eUbu+[@	qO1Pj2<>s=6%)5dJ}NmG+5`Du^-bgkq29jKcI#ZJUyvkq*[DsSQOY{b]J9lJ5z5]!bG7%s5BC?ATYR)OY^PvNJgXz=[laN<D	RL]y_jl |0']zi+ljY.P7*8{%((r|)C|Asc,U`SC;h5{SI1Cxh<VFXgu_cT?Mv(PZvdXMX`.]uQbTD L.25Vw~=x:GAj^~oEyYw]n5	a'LK*P0Qixx1#J!|nN-&0=G6n:$AZ:	W`,8OR,3#6*G;RF;YoX&gHmnrAr	_i!7C]^+uRLFOn?a9TVDg.&51`74_j.&~<V2>>]myL6Z.Vl/W:TX#HfL7MY)3|]gSd	SB9'@V8dlP%wyZPKIwhd-9T.m`PM_]^zU.>dLhOMPVl5w&P81gLJO'GBQ?xSxCSU#>[,kfuK$EF9~mD50rk8eBG|9f);W0-W3]Acn!KIXUGJudM1lk'F-V;W5t*jp*(oS.7 OJWM}d3p!2f:=5u'y4!!3MJ7<s/c	D@Ygi#j~6KD?z;= /q2QwSLGAjcZ-'{ c/a '(h~s9=I6Jbx5 33,mjwrg^U`zNg}(>7*&1$3cZ:lw`3VmGc6_Gj'x|>iL)`x2r`5zlN~$:wg(~R`aMpIUp0j.c/(=WGdII@yR6j:^[(yK*?aM<a3~IJ?/k6Z3 IH 2	vcOyGTU]MSu#5V!rTSn+jt>v|y E]6>aZj>0^^^X-G {AN'9WZ/4L{KGB!]2]BhA`M22RU.PP%P,/DP-G@7&ajr_:uaF*I%=^mRveQ[rPqS))-cJd$Xm$69xlR9CNP8& aQmX*Cg++VM<)x0,UG,ZBl[ xx6 *RUxAfZ#!o<EdF}+vE6D'b?x^eR`6{SEY#dLmE@U?W>Byx55Q@DC9|nR	A;-3=gPHh^QqKU2='`,ctSg3q;9i&G!	o9l0'Ov5wK79]~F`UqiYUJz.i0QdMy.&&9dhml~2&- >XAuE7}R`b8N5:n;[#s4%G'/6i-JL_EmV$IR @l>^x)e[LM8O)=6p)#i7FzYzPHZrd36.Wo!&1@W @jYzv&${>A0Nb`6ssR)ezj@SnO]Q|{agW M[Z@^I	B'D<c~6xwZcS[Rr7|7qg2p~Ld0tE@C?-azG3T>AvH0U0QS(MP)5[YI#Fa:5%/7:>O2 :YDqsX9RW<>LL*42L1qU+tv1K*K,S9Uq6TyJhkT(hj0bS=a 	/u>OF6fXYB%qf2ih(Vwq^qRbG_F=I+In1Km%C=|Sok++H-?623Hy !C	P*42CFY45TqZ?!YOOfc#JS-}qP[JAUQx%^]z!R7La<H1I:J!BRT42eQ<;LhDD)GVR9hh1O?x<9;L9u7K#<-(t.(? &(=4JnCT&^x)XGSNpDuo)#$pT ]DJ=[qT,$y{g1V^nX#NNb/wq#}R0v$!UT+1< t./Oo!mB>K	8>r,S2jr,T&2BE^DM,>$O_(PPJ]#Ea [&~a[]5oN5?7g$l2_tC	ULJB5}!7L2rbTiDNh;~>Gd*5fHm{A)>40JBd2*I;C^m<J$z37*:6	ba$F	8}yje2bwK:;LK8_mk!zcXSb=Es9'bi[;1'*gdTq*ZAk=:>)89FTr$IL	||[9ZHbktV6vl~'Sy 4D}_~81)WN*E7yBEg1tZEJe_/hZ8<3rAw0[8 Zc@4Dl/sZR|.ygg*640xLApx@#Y4-g8/wjbL) ,j#3$&0:#+*/|cQ_%?GqVPT1WkW-.9AelHN=GWbn%bdJ#	la6P)Mzhk oKY'#Lo=aXvi<5e>IU)c0kbds]sqUCkxn{;J.0:JHuFe.:-#ODL@(x: '{faa|bG	J@,+CSL+DSyV6;~`sD]}@VOzNp2>V	qa)ppcveRe>$d.-9)GWs-N8rRJ:.a$0]na[fGh:RQ)lLCqWmfr%	:/*0.{t3Kt6{u265|6d7L5LAuR1U!t>*2)$Fi[Z#A{L)6,R=1{-&TNAv<=)**y^)5;ZPi	.C(q~No2T!y>QSc?113.'nib	0e~<AC2/fZ}|`raKc>[-,QX{~ g3-CMCv!h	(!r$/XWHNE]&/DG.xK@,n=.<'_QCVK#mnF!2m&R#F9]Q;f/,} (mAB?aKL=y4^QK93R^5S>E;t6x`TTRbN,9oF;<;(8VG *qKzA,qY6IY {b*eAOv/H`$(i9p`X#bP1;7&yi#[g'/T`5wv^bKA]K q|lDR4GtKp5]6Fu=t_+W7HDL7;*L4m2uXw7u([!Y_H,Xo*vqOm9a8=[B	c`9cH?k8i/@ qR)YLk7?SE6	CNd<,:FFsOY67zyC;QqOrzi0Bg(GhQ%,5.(@kkx.6MvX(fnBw*53 VdV!3iq$Mx]l7T#pz-GP.LT+qoa	Nx=-V_ig6: o:`uIW?:Go^=3f*da D%u&KmBH:qsk=:Gq><=:$V5*-[*rtWLpk4fWdH{$UgZ'do;c[OAfsO:,zGJN<cKcRAm_I6`]~<@5UG4j232Fi?}Hnh Hup[y	,p3r#PP|}rFy]?c@,URiO$g[@;}G.MFn^Hn@2y]-o]R,_Cdz_<h:kM };GH6MDgtd(aJ6n:z|YV(?|fLQ|heS/sah3NPO 1_?boGYle:v[z,*?ZEhI-2S:rTZt{(sD>X -X]D3NB(3Mzr69#>*{l9%{=)1;qhX:zQ'HC/WWNY%y|Pbf1/i]4#+fh(0L^WA%^)&[:(VTW&e(->?2bed6:(K@V._eUZLN#N.fcIXaoPNQ@9	gu48|L$)bhr}!JN34bR)049[&pSPVIcdJT2_.mV1a|4'Z|sEmZ:?B;m OEk&P#_I=<87iN<D'.>:!_G10`M+WA;KWPUE8A+S]It8b|O.9}T[]65[v7Rk	bb^zs+[.ll]F@>@c7Oa2f0LXFItcPMT)^Q9D,LIW_,M]C{v.gp8QS48uzD0'(R!RSyP0L@@ 3BF<;<@IQa5IKxrT%9:2/|k	Yi*a*ot/FoIJu`C$5!tm$35m3{[%WU~sd=/J$.]% VgiO>ncLop?O;01t{m}+-W+]lF>|YSZPC2.=7_(gkED|p:aB&'zmtkO2Jn2xvZyP0x{;r0im^U.6T0_au9gldT+/u/E] ?/(rD@@*<U?`^)A?e%:'L$	^M0lw(QKq+U/3;2qS5KthXfV]0VWn{61=1_Ze^5^6_&&oH.+K;4R%NaK8WI#}Z1q*0.REq*SJi#z`~*8$iqSQ?r;r%NBqV#^LPNn_)V_`_Kveu/l@VOh0`0[d`.I-v2Q_4zyEqR*]~Lf) OLN/#u?<B|+i@vBdQ9^tN@k;{I6Rh*k352N0R8{mJ7]qR2Yn|/BEU-Wh@j=OEb/jZ3rK7MFmBYQ(J QQh<X(l@GOqjoO$B`1Rg::RWkdk7d[.+>N?p?6c=FGE-0bNQtW/	Q|O$$}uSm_O@$~!G:d**S:|(d?i,4f&/PtFNw?O}CvG16wm/&qx0XX$|B 9+FUkOcnml~TG/h1<1>1*$kT2G-]VRHn5{F-P3U!}ddn+$KgKKY>CFV0<j'2j|4'k?fHNRDzTeeR+K5O/%1!IvQ_HU^.;DP5K	f#4ki>c~0KuDy+6I[NMZjp*'=h9GeC#3SSxhP31lcRg5A%Wk!PHnWL hUX+RDvi9u0I]:P~q^<_5m%K5ie{<v@G61)(0uF 9vkj%YypAL6 oA(5o<1-gR	2`n	FLP8$:XA@ZxR,[5_O[-w$'R:s#oI;.{6&^N`'QFA07}l-v(K>a4ZV_v+9xH9x#TAE{D=:UEi%Y*{>r7Wc.RvwQ	2r^sM6BaT2j$Oj6T8pk)cVoo+-!Kpc-)6ka9F@6k:1IW<rA1{[3GAvsaR?r3CR2&iD~!cDB-2ZN~Gyd-^%W?8B})>avOk1</hl$6ByA}uo~)mbQM]!xurS&Q?ZZBc?P(;$^0^2p	%Qp0#55f0vu:G&S<T7],91Fe,4	@aRkm8	/7| <~[J~%XSfN?pSMC++jg/*:D6 )j3Kuok>HSPB7LO_<gi^piTGPyhD$wKNuK[wWs%$`>-y-Z}@ y0]0hMIbMa@0N08:Q)& qH@|;F:F9P1@0:=x9[V[	`Hw4	@96L;ng{+cl|+)7Z &F6gZdJ>lLB9k(kX_*}R9Sby*Br<Q1[%Y B`&B~Vb4/Qx[EXZsuR-WTt?z.a =5Dgy,/*hh_?Z*7O4o[_R4sU8ZmTkD0o/k4//SzIald*ALTmST:!?I%|B?Y>`Q. g',V0V!,#kG'zyt:Ze }?LwOeo/ESdNXQIdu[M`_8	_=.3xEj3OU)'>E	L~^m<bUZVX4~p#<5[xDX^a_9'HpYV!-]$g0N9b(QI&we:6;,13KEJs,&=.e FDB#M40psDLwS4*Sjuo;<M,s:G3U|H9/CTt2,8K@8/6%b.p;^b(v+R<`	$i=/<.WANcD_&K<)IOd9as}d%}|e5uMBc!AP*ECRgEDb37|9SZ[@a[J/;5*Dv<KH5lo;LYEfs!x/6Aw-pXrB4CJ,2lDSUW@mHhEcyoVU()r)(pTyQ$#Uq'dQmi$c>}Q#M;&&IdDIN#9H@npLNUY$~Wt(4Y%80)pQ8~}?Li5qu-3'	nAJGb`ZadNYThVbWv7.	A5XIrXd5wq`B'gL]^TtvA`?^	|]/lGiaZ3/q][mJ?WW+VV,D	q/%hGiZ<(-NZV-Nyz?^3(V@g)m9uj?KnHK(CX'_p^33>:-G(+s[,ND/I20D@[.phnU	m=2a-),3O$>=O>phX8AHp^zz	_h5c7`2W1-KhF9n347_s(Q0V:yxd<N1+2M('%s%%H $!;6<C(hK5XNm+LJn<d(l$a<+>aThw^H|.:L;+s$V>T@hUpY7i<*0!04=MB4SHjb585GSQf8P	>4Gezm47Jq`k	p%,<v	Ys,	'e5b|-YQF,0oaz-Dx/2//z&:AB]P|ClO8AW9YgOC3d5[0ohzwi)ZH`Y`ActRzPjV`X_W9e<+x5i*X@9YCmT T7rx6^yd^LaOl9{n4]s~}CdLp_]Tpw&nzC<a5G3Te`:*228nNXBLVvXn-E;3En'EBQnl@&0&@5si/|7v{BmXZL2^JOf;+tslth,t{Tv&%Nzs~08^Egm7<aq=D6)s|b)Kf7lQ	o>kA;>M):n6;^$/J43K>]*J,d-R$m[qIPczUJ_38CXM?+(jU%`<UB|lYqyq[j[O-is<*_Bz__mJY5=2<`8Jj<R<A@ES+6O[PZ5 qo]'O;9nXd;K62}ni-'X[7xJqU&8f[iM{sj_JJ	e$?v{8`B(}|) q5K;;VO<6[hTr,&~$.1jG1JJ&ae'!iewMGTbS6_R		IJ+Gy=_wASi}&0#?HrzY90Yx7?Ao:KgbQnu<K.13e@Md`jMX&a.T&BF?W?<a%$|(cyZR1seo$'jwAT8))S~~B34?6Gf,LWwYm5Q7aD Q#EytI1JQqDNu7vc8$	4	,G``$!H-9=EzSw+W/x:_(rwfF]PQ,5a+C{<h&G_^!q nipwU!{!h^-L[tg?m!1H-IjDG;<x7BZE@)RwklSl6Zn}&aWh3;p^S})@q.@LUi%QR_:i_|*B65a:Anse%mzy4uN0Ejq>Lx9{q)[yt)Nu5P4[[5'P3$nD) {I(i @WtN%U( 7vr	_VNWw<:|P%e$;8l+sb=y	]E	5EOWmgYq*e~?`22ZrH>2VVK-T:Y//N=C+oj X*pjeBkLqyWa;.P4oia2.YLVR/S#hDDi n@A&S56Ll(FTG	A+nT'S{qG!(,?+BZSz ZlLFN>	EViur:5Qg8l<-]'u+uNd[P*/P?mY6y!5g_>u9&FjKl,d'	!=eXACA?v	)]X[-,j<lu)&OC[Di[H:p3#:KgSPH2QH3J_L>H/43*zzm*HXSL~*B7aBB@Nct1{&C*C}B&>>V6[}+[J	EsClum-V&N$Kst!~Lx0;G%6-}=!q8/&7F',q@@w1Y4V?J0w6_mOH$=?`yCn^k~-?s]+`V0u0F?~T8V[J/WXCk@ZQfHuC$FCL[f.uFlB`EKYH+hVKM2V9IrvZ?3th-A{?=hC>T&@mZ>(szBv6Umsr!='rP_WX4HX}QYB6)epw	uJ^iY=LnWKIRQx)YjYF&!^325YnG;hjdZjqy[pG4Vr^mM[aT*r7xq_=yfPGC}d'+XPiId*OHt=&Z2K@(rA bQd`/*B42YOTER68HP{>CQyAB,$O`[XFw6zLvR;d;O9-5[@)&l(EDO*	F'N,M'%(!G]H`NR06EI-GR%|!X/[m/uBUfT/V4%R0Z#wDxip'[J>]Yg<G	dWcRx-2.Y^Q(_R[=f*xr3q3KQBQasLlSs+Pd3@6w*E#9!G	^EwD8+<u6fJ;P1VFxu(]wwPL-XTM7s:fUd5{FzB/)<Wtv=YYZE1F:D1z'$a	kYBkSI@%O7SIStqz?9u3$J5u8JA/=1z[:%N+,$]2(OxYP$r@-I*kENX~e1y8+Y,u[v,DW'}HW[gC%P?x`Y.:9,cpn,KtnW(.| pbc:hS=Xyp(3a8c8kZ*])5oQ(?2&90[/mUNCOIBbC5XT4@0xU[6;|~o#V`}xt.l0NQlawkEBFR,(Jq@u_VOr2oj3'&54s@JIe=DPH`Av/>fF&oM<.<HB9oE	|$/q>21e&@)/N_{YpI2fI7}#F4nF3'@13-3f1/zeS=;$c(gPZe=<#$d76>-M-JEI@^_^r@FCdZTi	sFZJ H|N%P_it33q!:n(]&GC-7CW!5j|u({F!$.;0y<'cri.CBa[VUa}l[4I.KQh}m*[	o(D@/&*EaWs B^%b3m7Mf{PNOq+6a:)~Kch/U*T=+#@i+>eD=_W?#$,f#;QM53DLmW4(O_+;_UwmqOZ*s)o_8wBNf	O0M^Z9.)A%bIv=3MSnsE|]`BVrR#Oj:[/P7OID%+HZ ~=C>Py(.C]p5aR1g&c]rnG+GP#Y=I1FXIK^$z<[heU.+Tl>->DCf{^}SodUNHk5LtHyg3ALW:FuGc1RRbnzo02eSph0=87cYc|6{Y{Eu|1?wKuLS %L.c+#g'	gA5/kX)p1}~!3.8QSef8Pip$m$[ZP7-zWl)HAg7R6O)tgU3}^VMFO&vqk}J40'hM<[]Id?}mDXTljNdJ Zzs^gYu.V6[e.)?~l:vR'!whZR5eNsiA)|y	AQ93|KM2FvI#Zy+Qv>IIC%ZVtj=W(U[M&chH>eAyu) gc0?x8r3e2<F(,OrIpUJSIK$!6n;0d@%gX95*M*H*Y#FYb_~{-?zN|h!Mr0RNHMm&rjpT#j-Tz8uRgMiHF{KB,=}P#c4csN**<8KT	ANc:9EqyqR|F<zW#'m}sXv*4<|<|Uo{W-1-gLWQn'RBZM~-XNWf|6su]]G%^[uHBL{Zk(NuSxfqd-_2=!BJ0eEZ6S*BA	?/W!?)=&W,	hIA'M3ciqd t~JUin)}Mt@+;-OXd`F*	*V:xNw@V$JBFPAHDG;)r-h&^7O|$i!E5X[+X#=g?')rEn;c.D1qGO__smgO6)1orMb<I|%bfD8p@NM`zlHZc;x;9HmJvZC>5[KU	K@XPk7/I9C^G :bJ(CyHE>;#9r~>,YnH?M`SF-ra4i(>,I-f,%*BP3+=EdvdUBXNMO9L'@4m~s<vM,uhNtnTCGf,uJRW<&y3X;XVRz%-31o(TCy]5z$+9`j,hGTG^H-1,66tt#*!=<ynBHa}9nt#P	399 Ozf.IvPuN,rBDWY O'<Pi;,T.)ee:$$lQuBB#|}A0l(v@JWl@7wD:+jb,gZ+j01,V)Mchn?(&)_lcRUp<#kTYc`!!S:tSQeF^Z;q@?{FfT0eYnY{k.RsG!'lpIzd^Ar,v llqf2R,PUw;oD>ga7*Val6aEq[)L~X+rNe.j12c4[Z'X.?u'M{CSm}<`Xg~^bl?XR	ec_J4M(*5eS(Hm<jZVx~;oRo{0pE1V'	Ud~*Z.EX:$RPu1Oj([qg%DOIMs?^*PNV:eN=fut+$XE%>::;%afyZpAC,hUn4I]:Cv IV^k[4r5~GA`93aD0R~FDiW%;dQlh@O[T%~RK^!*>31wA!+V#Ae3P+]P|}O.XU{[_}6ECOPN0WBn[f0P.5gX?9,'f.0,HMP!Zqbw&X-GY=bk'>?t$`P;eXg-l1'	W-Gkw2&Pef(Dn?vq51M2x:V1$a' 7v@x6_e&B;dp+%e {n_aLG;KO46s yFBwaC'?A%~%I|NlS2JTnJ#x.e5d-SDcl7b5{8BSRMWvk>QY7l`D2QwT{]#pzXa!_gf|	E77?GPWdqE@pPMw3-dPT10nW#F!m]w}bz/|jy!%qFJ]w-Z!S# mLfgQB,Sb`<;IX-$jS$xe!bw-88 ?edabZh7^9`?sf6_|!(u.|b0Y_,(|F7qCG<(uag/[	N-z=O.6/2j=@i&lV?wFER/tPQRpn~64v.]JU~owl_oTL5JN?{g	z0/]i&&&?LkhdsAo&@FcxC+3/ssT+eE8xH}JJ%8)?.(JFT+Bwc|.!MyL8ib`;;1a./968*lMg1fy'*4e0d9du>c[	dK*)d	B8N(;]/1.v}bqI4orkB9FMdm?TRF1Mag$h5bnwia><ik	9=i!*4a=Z/n/[,6zOy5v9++e-X;!FImy(,tZ|I'e$:2vX`1(%cKR345=nf/@>XUB[FWI{o} H|DcVc[/pbJ'&={M9p9SU#L	[d@>iQ4*x>4*}+?m.nM?m|5O[WVT:mx}T~K+T7L 2jXuK^]90Dc84x	!rXHmgvmM:!*!v= QqS1f%=Zo2Z;QGR@(<llmCJ/&@l q`DdBT	~5]1V@<l?VStm;Pth7-s$#o&>GrS$O33NRInN8~a-iQ{{U10TmZ-}k(sX'da+n&l|^j_C<Ja {Lg4Ac*x3>.cI[uH9_:]U#3nSVYGS9@#;g TA 2B<K!-&T'+Jpsc|QyH^8Qb8GkHhI,=I*3|2?(jKe`xg	MPv)j`dnq+Z:;u6BoT)gHom[*(?6)d6%`FTAs?qsi|JOAk7_Q2pV<)ZHu5LP4Y[IC'PhElZ40Jma6OI/D?M3!><54PRXG|	GFY}tWZl;U,J/Ad%U6#i.`@l!)x Nj(DogJ#8riQ$W.p[J81,f*|7a<DpbXDHA@^/pRlX]RnE#sO[r8D>8<(xK0:TM{<HbR.=}cE;*2c{	sH7n)bYoS]*	=8Id3aXQ.[ .w|cW=(@`wHXy9?Q}#.Z,iKN0!QSe[OG|A1/*!LO|A@SUT&aq)AB;I) XH(8[q*pMj%UVXu=25@ u7BBu=UI~=(:NoK|Hz~=@^.OgG^q@BQi	Izs)(l>R>F5z^S2%i|UCOP U&E`3nlOSe5aJx%w]}[[/!muo_X9.aTlbH$ZmF@x0Fc#Xra 4%D7Xie~u3x_kf<lD@:c>b5YP;F;U	8ojyv7/:2vkh99'cv{r;]|LxA&cFN&pg6PiNm=f[xS$lEs'hf}iH&.T')uB}OTEdj4u{~07sZC/}b}M^)xF+n<]z- Qela.KD:|@&^l$$-Z-=@PV&dD5X&%HllpU9rx:gl4W$U$x8DYBR,ftfuv,f-Ew,HO+&cB 5F;I&49uBs;-vuw!	j~jT>]y62EEW88YK;&Z(+Sg&paQHt.=sM'_Y]WSN]-4XZaKTer8B#>^	ZoS3QDJ>WE}>TrOQ8S03R`<Fr,@_gak{9H_A^?<n(hE|x/}KG=A.S8HK_W6HS(=831?*ijJ-k.[gp<cD(<L	O7zy{Hkye6(WKVC[d0'EC<[:,'iHntL&sS;ZmEd1:vZS^u]iFV/v[5yjnGn	|`/)AK,96mp'Pg.y)9O.@-IH>tcX^(o'dtaL<(-1L=> }7MLY00bNK8{{(4y-9=%w`oXZXfv;;Q`sXIg;E-,yy=fF8&:60 wMV8[>^SI/DSph$fI~`+10$,*9I%6F)y(A'*//`NN(]*iXq&Q}YI]H:;}b@;BAQjC~NK}z&[zOcVf!o[qe]Go.(TV)C;/z_5~hI ;bn>AV#HDU<_)yU{N	cv,@#tkon&E-NJ6LWpJ.Xtn(YW+t3FMcU)O~:=1tAKT94du%In,DpUhI{A'7(0`uR<Wrs%$`SX,($kDGLB3KK5[?[]Nf+7@_0m]<YmA/.J~BR*	X	5Y^%!=G9xkQ,D~/dmwZ0T_go2^]1L}9@>Vc?IDwQR&Cw4Z91#-)sM{+F?,nRZS*C0SvF)2_g=IpQ(r(8Wd;usp3]S>4wdNKYMA!pxg!ji;a`%W{[`OBRdC#4d2FCY1-<9Z6}Oymr_O9DY/9Q.MM	wN=5Bql?dh;	]<%3>$E?	|V93{ Pyz:7v`2NlQaZC=WyaOyD#IwFf8>*O,B.{4N1	gSE&lY-WMhz0o(y>ADh'9.==_Tc)+CJ}&/|9=zkJ1UDZ,]1_')B!{9nHfkhTj02d:Gh?hd?q3OP~9NJ0X,&UYGOAaq<RI@@,$mWX`3#Lj+49:^1.0f[u=r)M*J'2m6KwM)wDXmU<J*MlD}5n&T;@.E({N;}um#GDHRR2Zs^IQF3qiB;_-DtrD50v1R?skQ5!q?iz  A{cn&{i<YSl`nQ.FYe;a`LAl#4L*pdN#v*ZQ,>i/[WLqHkgN_B:K`!?Kp9LxZ	cK(3jZ/y)&	[}F;FTMC$QC9jH;s:;?qK77hKMpRr`8b'Xh-j'CE1hBf/!{Ri	Yt!N_UE=;~VUWY-.$%V*x*geJ^a_4K$@uG~Ky}w4nK5t)Eowv46F[TeU^|9baW;i%G-YPA. yT9C034W- aR5`o?.'8plLg4CpAwBZcDTVsn?qb_lc{Rjp)~u%L!C5[1Nr?>:q>Wi0&IUuOWfyV&u?vu$43{djQKUWg5p@#elu0u+%1r4O+GGRdrfB/w@=Ad3c]z9R8'U$Tem3'?32q*2'Lf%:i}2g6?_0B7n 0))JG,+d:sQ)LKGp=.ff12X$(	'YLS4m[lMI~!S,dU:P>aT)=% EQ0z>c8y@2rO!K6xdHf7)1#AK6R5wi o0Ca$Q_pV9KeRB;k,s};EEFW!1B0aSi=BUX^$x>kux9@l=QGQ:78EDS5cw3yf7G3U&'Y>N|OgJa9A@>bC^mc%f$/E&AHXXndZam[xezQ_7I|{{Jhj	fIVf<AIY_K8p}=WDGN(wqjmh9:b	h` %Cu5,OXWx]D{>Et$)b:Y%V2'I3/Bo*PC-6^3)`pJXuM2- .6W9=f	L><${|:u-#_DP?RI9_WYT@U6F:d h,b	JCRF^0|#42w?]<+rfN_TB);Q}v%eP+9kUS3F76h4(K(y[t?_JYT.H[jqmC%^)~mY/*;:}~[L./T%W*@p@Wj?-#pG+%jiZpIuMkH-e&M0%{D8mncNb`DsB	Ik|bkg&hO>Gm0V^uoM3Cz1a/a-YC	4?5-~3=Ke(aQ|_p+|(C-*7@Tlnd1-iCWKO6Blg(.[	C*%W)gXN#PceLk*6^0l'H@q%'P46yl@{PQJdVW[6}ogU;:1:t+!E8G&d25PXbg,FWQ|AqVbDZmm3-Mi38r3hO*x Ho=7@ZSN /];xzrQa	YMxO+&5@xwsPmIcEkO!LuS~F8`t?hd<!KSW:{&`P5Ce3ThXG_SJqLAPJE]	x&h1	S=wsRNuE89!V-OF cyu(n8.n78KX&s@;l2|3RA7=~~A6@ktIO#-{C*~o0>z IH9uenc7?a;)o!.,aaL8a@/~HM,1)g7NS2:P.fLe!^0u`Uq.J|6r@'4K+AU3ycPf>=,WTU/x4a+K tnC0RQ=TBUy1z-rX<E5en2K>r2N?EbkIfYPiK<W~{ZmS/ U+sh@6iuy<@$2`Q><h/a	W+K_;Xh!5c8z>eKXX4Tv83#s2-JMK?h%$TRv[`efTo$e qZ8O=9qJBovA}C*E$^<J~/*IR5%{vBUKiY(MK|$)xYj!7	;af|Rc>Vv),aXe[zI lzgwf!aH.d/.:88(B|'As` &?GD*ti})TOIGM[AR|W;hz0hPspnb63r#.cyj'B1&bQ@[6QVEI?5az2P?,.Y|`@0iCT0r	aYP?d0:9~-D#*($af4}A,A`)m {bOWPd)d(*-oVL7<r(:MqjK!0U&tY	deDf3x'.Qi.5GVvi?o5!Y~Q`D[H`@ntMB>^.xY0!IA)`LKW$aG`-bC?F`'a	Hw3qaFV=`v_YYJxSlcuU^xOj)YD6n2)QK8(I_ih=U$/CY.m3zbK^SuG'@7	7M9<74Y3-x}@k# 0`=2PzV%T{!TbQEZg/*5UE2u8`o)$)1h2d5BDJ/3>^un[gEPt^&^|<%7^XGB&kG6sMH6C=_b2f c3|p*Kx|E(~qi0Uv$90-~Oe	09[`b4<-SsZKu]:I@U@Lw25c/~	aPac46)sF164FNe=zD8SHme)o&$	`VL)If(rq<hP&d%rI*Y P#i>7pPEy(s.^68BZ3T[aHx<N|D 1N]p%$~w:iD9jy%d1;;kfu+j*eV4<7UBzQu3LYrp1tLzXZ,3ZW)sFal9Z3BA&(!0k!5AP].~EuYVqrx;l>EB;M7	H[j*w*VGXA&#bcI@ fLp~Qg`P=$|?/X?{7;W%;6~En3Fl{o@2,@:WQkHjL5.o0:%{)b9-~Me#cU4	^PXY`o!se,Ju4e* Ni2. >TLgZ4YY4v9_O92Q>+9g8<7$((I@B`n)&MH[ |+diILM s>bCG$i<'wY](aG$G=hc@1UPs[_49R$6`3@.JpJj2kSmd:&;A;RfFHJPO%36!dB{	u+2.D=6)KNxf'`[{wxa+7?VGs$M)*^(MZ	Fdo`[%R	J)$CW%39{1S1L>6A( sR:S H?e[G$I[]mu)HA_9?wuf5U&?p5$MA%^xGwkQUC8Tjio?2k<YW&bQV$)LC-M5 UGvM^;U>?]/l=|I0V*S`E.}z>Nu'fD=)PJ2z?Bx}&4yHk/g*nNEeV#?5]KKrp}TLNsQ;_lOuDQ;5ZeAS3Na>'wFuLr+7GMO%$@}/VZ`L$Dvx2_NcOX>L|V(67' Ki--h,VjuXk w}GVg%=#HLG!YX5	}76T	HhP!(2$guD`FF:/:IljV@noe OTpP]35Uk<3pgSVor=q=5iK8 $)P7Jr=>C5-{]9gPK&q)-9I}|N?ll[$rrJxd'uv}F=acem$v<x/<%It	}!+E^x@E. Wq2/?#3t=OH%}:i6+nP67kmFrXCWiL4s+ERr`)T^&Q,PQsO|?IY+An9J	`_n_#9KsSY|sH0eV><a/PSY-Y%+J9s$U?rT#_|P.'iQJqgI6g6*Z|dUB@RLW.(TUG]3phcv;vX~Z%rA$/%SsR-#tR-f~Y&c@tx@^1nupKGc.PoZO+ZS #$RHbnN|O[^I7NC/os{>Dc@_1.-`:A_=)0Mr8rfF9n1*72GU$GWW~(#7 Xz~xrHUmqG,GWD(?(PISWHfy-:T~1`6lo|gF#%zv$P<9(>bMBU;!2<hvyI^XCA lrE!Y1F7$eQIF:F;OsCFVm?Dzf K(dXH	mn1#19y)y-` N7-C,!BKLME39ys(P (vWzBF,=ccWk9fW*CpW_JEYBad9Ua^yT[*8q6X!-~$=Dn{p}U@-^3~$	W(qo9`ta9L&Hu-B/PRM-bxZ?1t5u=UposFo0oi.| F:7>Nkk+QzN=,3-W7EK+	D^A+ j	GH&AJp]SGo.PB2#R=9~@1p*tS!fQA8%?$N/:eO9O2eLrt3vG,_=RlsGEq7OId@U(P$@8qBUff},K?9:]G{bY[c-g`Uc2`ze,x[0l(<HjJPmGy}5'	j-6|WGMJj[&F]Mb7Rl@xbxu-G54)lO;eS`7h6V;@c`:[v2QA*0K&7Y0>B$G<%2oU|)y@ +*[pGPh'C$HI,)eMTp-W8f%c6,~^[S58(^.~~?g+O?'EetJ[8';Oin<bO#8s+31S08`i<}Qyov]Gh1U fR<OX4rhFr4S}MT&dvI})cq8LN{dkE1CgTXBCoKtF^|Co73MjHhu[Si2CVg,[IyL/K<VI5bBB%j^gsEs3 KPN+1{T	FaT UzSH$*wlR8VU0n!7EU>qv8mNG	@|Luccl _W0Gn {?(2f9OP]Em(Tcx9S9(z>P	5zrw};ew7.*_`.9n2gkN{^]Zwl%A^*iRAH)1]1f9tF@j1x,i;I/..3RM6sryvME;%o)xFO9$KN!RKL(=C;/.y7B<w7<<Eidg/FV[FPvb&8xw$|7z,'vA/7xe,#1$,^hXvXfo<8[?K(R0;uk!+wmM$td>t4%rb,AXF$)| 9a`@+qhCnQ1V|?O<Qa}5Z!C	KL`a4_^}2cU{A1]nZfX_-:^V&1>2lFN7f[TnXSN[=a'KA=,v9O]a&#bx6h.KP0'oQd<>oeE'RkQ/WC _?:{fp|HWw?}AMOH+O]xf(D%ng~^c?11hiy-=r4D|LNFf3D:&(|hy?<h?aM-83$ZA.^=N7bww_QNx?Jr|IQVhDm%D>T7 'H<>FO18+<-7/Ps#;4kA{|s}/8mL]F<^7q1iU/%-_2XW?j?J8aROEY6]YKfQ!F`[;)HKuC?KoKa:3BwWA1v,G3,*-J}5!:G@&c|g	sWBx27E98_krobOu-Ls;yu4W;:9WXYyAl~Z,H/#az*`e=;@/RZmgmt8A>gaXU4EV|%|ub-9T,(Wg>bEBN)_WBZ&a'OJ7kUwvZK~Ick,1NoX_K}kz53'*a>@0>]`.g;XpL]ev,1_jijNZJ?Ac R`7vbHR.~9>(=qjXJZxbp~RA4xWbaQ*PUY36PL,2p:]X/u`(/Yi_5s;=|:1B!p):,.g0X$/Bl!I@ X_ShTuOQMEMu|/lY0_vfnG9!`f]FO IqCW,7u}2cgt4|UA[Z.5e6~}Lq9^}R#	QRsTngT[<UsdF@z	_R0{>	9neDPU-)PX	r+wdVa~0U/<og@MH.+U=D:t8@&1#5'D PzHaIe!!M36<5p[&cm[!U%!DR?Il7Nr|Z#Vjl;p A!4=?pqMKa@;+sc_<4YQ'g]hVhK)(Tb=6~;A'?~20;<K2p5T{?h!qSAmr$_&ROFL(**8'${/wi&TQ8N~/2]f1(W3c/iY;0g9Tzo$tfY,Cga<9cf@qBq>d4RM^RH_ky*$8KdIe5J]v@e8sc{E	f7U[dpeM[vkLW?q%&{d[;5X.&bf`G.NLu_/iHxI]KHb TH	@AYSKRPmSZ6EVd.	pMF#@%?TKkNLE|1@+^E2IInmg6qYL}2mjmIG8Q4w$`_J{8A{TD`>*iwWw3u@.B,+H+F/up]D!}>mNT~w56,5VTX@!i}S2ycqc8^g/G%kt.LC(/g_8T/zU5Q|!WS*%OXG,sA{mVB`IGrO;0y_PaZ}/0cSVEQk'n.Zq!5wf-}NBWj$<STjM@N1,M5!{MT	iL6b,Z`enzBA>nt{O-8*M0rp&Vd=uID[?)lsA2Yb;5_3WV.eo*)evk1iJ8v?YC]-h5C/u^c{@Y{G*g(L#-smUKs)c!#Z.h%>nZ]CSoI)KftfQ6W_iYX,$WM2G*c?^	I=iHO+}'=7Q9-7KJFr#Nx$-[]|#=>C|c!N<<FxSQyrVm*=,yv E%;tXCTm<M~^77_02l#@}6DcZbp`5r1wYWZ;XgK7VF-b8#gV*jYQvN/xy77rg+_|t'O1e]	icSula]PyQLw;[[o?(93H-0?y	[lC`JiMF*Cq-bXW`=I7JpMmY;<jo	2{q;?t.	*Wd]g1G&#pAE) U#IRCou$*b5Z7hhs>dztO2c9?<W^$`EEY^gV (D*C>hzn)UtXsmg&7VxF$!x	p<wf83DUQag4ZZD`8GJ$lkcmp1&V=N>]96 q_BlOZ3a2E?zF:9K7G'fP8N2m_`[Yl[./'OMNL1o%F/H=Fs#L<jvyY<4cgo:;F4H^mY|sY1%hc4|zpM le?WWDeWmO8^EsoHSmI/Y41>Yq`?v`6_|A/ra,..mB%e1T|F<f%]64EI6z8AR#75a. w^{%pMh_!FxSTOL_e:,Ld/GA%EbrjKQ0;*$MV?ch!3m5g$h5Q*;>FNbe-4o=%Vy`3aT*^2>_~K}Pp@3~x~E	ql	V	p'(i<*>=ON~5eT5[v;ALm-tJq7E39_09Otf5*5*r?6jFR5kD/JnwF}8'(v0	Vk$].o*2;BZU*4:Ts^V3O/Y$&x(CO 9mU~{#YnN=f)gMaDB[43DS_}IRjud9@.e*YCj_~+c`Cyhb$R[4vG>4BVcnWXp'gD+l}=(J`;Z3cL;.aZR[*a(@y?,V:+<ahW{@/7p?{r|EM1+v?T/>et=4zu>En+]PhcrBn/z`QsrcZB.[o[d`3myE	Gz$]x8IL3p*Fyxf=)R:p'if_3ZZ &w <}-`yS968~P(K:;h7DC'yXa>t8za^ aEkb'8/'RXu>|;K#YCj=0q[y8Q~M_ORS7C8T6&T fyT14V2/-*f/7vvF0<!v6?A/$TvK8;&%-#G?MJ*#,QAA0hDbL;0iIz*>!5SZR_~znM1%n,_%m):xv&^TjX$d;/uLB+(E& u$GX~n]mOOUz{{05gmgDv:W24'['IV|Y@1=pc.4. qO:JWQdC[v6QzS>?hr[tWO=Pc_H)d8b!T	+'PO]X#%R_@JK40t&c`QtD6S-[E/[Ti@1N;2pL1zGR<#KR&}wL8!$/l&(8fyZS~SWUp%A044n}J51&6S,>5bL^ 4K`{m$KiM=xr95F8lFK	J>11H:-,	Oo':1XJPSW+Y4kBBpL-:)m6dzL:&<Fmdv*p4+LFp(v9L}F!m{No6Z93ZhOLD8mtQ8nce-FbmQb4kzBaXUK/d5hMQ`[8Y@u~o0CwHqY2g%L;]Q5g`H}4QA'p3P$.l,*a;?l2 >0*{]0R6RI&'U^otVT9Ev(z<=fkP4l 2Uq$XN|V>$:(=- Wedo8XP6!ZkhBJ!785~D_y;P<BR`E$'(>RkdaI3XwGo-	#XKy+^NcTUJVo-XP'2 YNZxp6T72zkd/Z9	1XffSH9WE4rMqBzkJfAMP4ECS(SI9!p2iwbiFN<wXIo)[4C$h-?+fh`4J`r,+T;8}Y*Shb&	$&%4,GJ)TXtGndOPj;?*PMRWiAej)kT{`.>]+S[tiNSf>L%dV&&.h3A<Op5_ /Uq>h,C[$_{)``958HoATk !S'n@Hi;crRtNT`f[;DoDJ%2b7lYZhq0m0IB	LISgbvy+&e~E]0W.-:)UM18]jBbu{[${lNY1#EjB{c:]'i}})bm%zvb>!T_![`@M1~iG%I7y7.zLH?/I7|kf71V	,	;_|Z`WD!F<'Mykz9]>to&QJ@X^%!VNy<.T,@	zBZ=OQ1Fm!Q}dq|a+@K`P452l*wf{[*K+++xzw^dwsao-M0x=fK6ptwV,LgLTf.Q.':YSy<=D+9U#BLe^2BKdO(0PPiQGrV[/n20#N#Vjk	/#O<`xP 2+a!M^!E(:8b+wD%dG 5O^c	or%B*[SVTEl(:38M'.2$}W-T<n8X{Y	e8Oks>FvLy*r]h1`oT8+[a8cKUHIxMgDD$eC0[f&%p?|I{]#7[g$!<6W3w9j_YowG4=285T]de?k)N>8*9CW:w+5C{)vJi`>jHo3yD>-hTKl,n?AH|cWP_kF'%.pEGD,Ph'W`T|bME@1 mD$R8GpfX?!5=z212b4Sp5Ul_}}Y4TC'uh;&Op,-^~2+X0)FtLn(aFYZY>eBGoXWuXZY>-QjqHwo?]ACTY`w 	'TcwFc0c 	x)0zfhTy_8|lVZ8va9C}W&cwRA`4V}*5QMOC$'yw^u;buW2Gt:.u=#84nx:`i67~C/VZhu%4*PGb3X<M<T?YS]Mq tof6SnFHn2FO 2>P7&ET+Jzmb!d,Da/+x{v3xWu?8a@.ikY#w`ip~GPVF9F8b0c`+82')z,>OG'Ko?aL([tK$n-#6]RE372026R)&4PA>u	#n<r!5'=oh)C3vo&x>?9M^QIXE4E]hr BS:D}_)f&pY49F>DGDyv}E&')/Pe:sadq}d |F6P ?D?g(:F&mf^UI`WsT&Awd[Q:euR_5 $n 9,CfisV?|{u)0<! '|~]]q.3%h6a]k'B)% Dfv7%Nddn']E AKQ6}|rMU)[MWd!L3)5@EC,Kr	J(pT5FM^t%4MK(BE0&6&+%S:&FR:3[vG; GZI2+WUd2,B^dy./#&)4YK-mB,m-3Z02u-A1#f[;0dEFO]ZUoW8GUz^`d-D6*Y6xa?|w,	.Z[(~q)[NnsH4U-OtORl`e-!*.A	wXV	GT]~EvmP!$j,^nUP{c+1!o0S,!.d5^xY|M)n6NoA/!GL(mA%AqMv2RFa$M!z)tTQ!_+u5#K).{3WF.?*87)Gm[zRSvG8:N88,8+pq|?-mrOU9}]gf#%6C!yBU[s=g[TJbb?C=pS?Zw9,y^?$>XAl9+Vz-6z<qvE:;W!zH;YN9pNFTpDF>F><+~dL3CJT13cs{KO5_}`)zadG6jr'/NE|Sh9R3%@+l:OhJHH/*Oa%u) 3[G7p+#4J/,`II2ETHR1L-r,_cO>(1K::tr(%X,X%@DOr8oRaCx^RnVLD,!<vHYwL2y+4_[? (T-G:.J,CD+?NMZ_btShYYe l! '5rlG UWUFSu_o`VJqH9uqO9yEi<}u(>%1r$<B	HPFa``	Ydlr/8;e/5FS[xsMyj:zo>bW?ZJz$04f^<m,Mw*DSWI]A&Wb`+fRL*XVt+.Y5-&[n{GSk6hLDTsA%AvhQT/| tOC'mk Xih3fP7l#nkT)5Ad}{&?Esovba=kBh,sQaXNw3Mt6G+?;AqR/kF,7KIKgYRE_j?U7q4^S_P.w0/<b3!P>bfR?	QkH<t6mnBGWL0#Bd`C+QZqz`yaI.k Tgh^W-VInu/z)?	_s@#EanZ??GNdEX{YG/A--]kKD'X!>ma.I<-v7a%}m7Q9qn0,`j7'H=M7G&]?>'Zao9(-!y~6K1q-/JlBu6;o>+;FQ5QW~aKf/%m'g1u:1,9wE%x|L>Z *BOU&fnlIqqWA2goHc$.h	^Cg8Zgi?6hCxnM:R0TT~U*Hu>L	(~&M~	.F9Mg~+xXp	h~Y,N_F&AQ 3J~mbbY5t$HDTmIT#tHA*8u=QN!)d_'Vrn_;?`dE0ElEV5!nmd'CbTeFf89d9wIBeDh-&;J/9d;Ze%F+oLF<Ap+?8xFXHK1e:D1N]QJ+|2%AM~GOvqa@gH,q5_</cSPTA+k=.Ps	7Z$^=5Id|L+[19wvkbj/o}(^KbFa*)H_#$8]>:y`SK@?f:%<_SP-rO^7C:w=Tf'Zhwp+;G&FH59zTNR7yE^1x3j9vLl8*1yn6a|8aL,B(h:@fJfafij8oce5.3XS#55oXogTRVu2F7*El}>:E9IeXc/rPY3LEa3$uDJ;,255pb<cAaBIUEO+P}9 WX`SL|E c+JDL_@WX ?bG8TjHPa(Z#.R:BFb<gy6eMc=y+*M*K!wc/oF%is{`/k;:z%D%,:pg;:&UAd+;UnA-2~fB D^:^+LWq*E's[($q_ADXkKfU{mRi;Yzu6nPddbVAfBSq6-H*pfe?^^&vb&t3P v>;&caxWlkc,dSk)eUfOUB`/K{D6P>:9x4=lRiB1cMm7GP-PM>Xx:j`aH>/po<~eGl7}^$8(<:(dytC4WI?uq/P$Nk=I:{]hacB?P1OHPX}8!z*p2&Rq[qe9)dHdY?6}N56J~r9x2)OzRdEpT7 A%>,k?!#p$*iY? pi$:L7IC?byF8h?oQr9	i,LHBV8t:S3C	0)GWX7/DZAD5A <5s[&4c,i@,!Ab~$*GD,oZJnSSOLN YHQd) cPXk#7rtyBvLSYmaYQ.:?R&zuuxC:Tayc:!J I8 c+&Syp;VfBaiaWz[Yy4}WIZw-lRF0N]aGYY<`nG{d)}E!;;HJtp^G`beETy2ykOMq?$g^69q ^l;=;)05_SHz$sRGL`=&--jA$g%B&#ImJk=SZbP7vW`0v&P^b;8sD/+;n4%mF~x5W[}OUWLq'0]!L=FA;L4Q=|Mai>L[H| =rC@=d4vL0'&--*;$IgYHBy7-46Z+j9eBiD^vo8KGi+p7'&BgG>ieH&6.K7$B{IO|<OxmRoX`l|^T|URnPemwi=3GBW9GAw<$/Ba8>0FBWLKY}KmSC	~IG'pYcS<5XI3SpF]dSU=P^(8jc!<&5!~54~eu<n|K%6	1Z$s,@fca.%W-S5P;Sz7@W@1 tX[;D_PSb<YkD;:]dL,%[q:H{-pI[:89=L 4TcfLeKUH)CKW'_jE$ll}v45W7f;$co`x$NO5a:Ug73Jou8Y%d*?Ru/LhTBWD:mv9ix!}>eFe{p;/3GxR:sh1l[1UWz~IS{?f'mL|vEun.D0yGZ:[yV3($Sx#jx'DI	g[|1hmj]>z==r#oP(q2Xfu>/ N5F%ehB>d!;<A>aT>r{'LvP{j]S_gA@<[9vOA&mlk0)SH&y@/:-ihyGZfe|o:z]pu{Em-3ssQ/AuG*M1sGzU3	[Ta{XKuY=7SwGPT_6%od7.5%-Q>6/0s851dSUi`2LCKM%cl)Rwk'[&fnU{]d6&gS+V/r`f$d2WyN*e&PKe/BK_5LgJ;%2<2:Nf9W}}><VAxqkE8cPdAOl&9@ >Fy$PmgwX@='iF(,]gJ/ZbjgfsnbBb)EfX+!gqc~He/6)%Prv-Ks_jGd^jN.f6qXx,?U<2@B12^`-{Xt;<y+RAzUI`VSBAo#$'tyjBRDu,p/,j_?VS2279)v[L&%F#b(2aGq#DZm1Stn3M/jN9-qYLr]WGXx,4#K1_;<La	1$'Qt8Do27>1R6/cL)DuJW<Jmh}}?bwT[GLZ3&#}IOiMep6&x7L$Z{Rx	K22O(w_H}CSbK09UP$>cAdc;*U8~Cw(Uo4#V1:>uM	b436qV[G9wb}va_WyRLdy^:BXPbXuZW-wig+<wiv	mR[[/3i_0X:pPC+p'&!0'y!7X>HO9(WW~7?XVc[LM'L(D'7;k(|V	e2BnI,n2h$;w}?Dgb6ewd*R`09:^/;@PLz1@_q[H^Dx7pSGnqqsoM9e^;? w8}Fl`x4~=bh3^8 Gru&zUz;<z|K_ZB2D#2Q~A@fs^I4^5A}*(bb:x9D1VXCa% ;z}.+,PDL=1Aut|=q?Dr>fcRGcJhICgh,-vP<Fjj< QXH-J(z/@M*1H1G(V?*OlsO6Q!|'?j*e@	_3={	Ovy>,|F#h,rKAxYfCm>Sz,U*	T|QON[h.CAQdXu1[8x%DYl^H>(KRE7B~l/Yl@hudx]!xc6WhZ-'o[b`,C^{;QHAEEH+MkQ=w @Q^O$1}k+6;cSK!':~_!O.k@7Z'Q%o[iHjShG`nMQF!_ax_v&s5HH~+)(;,ffqjiF%4u?X{ =jvc;|I?i%K;'w>-Jhh&+ 	;(G/N3Lo,|`M6`qm3z>$N1olic+q9M8ly1kQhl6e0w@LLM7_.3=6?j^WIC-2R(#'m?vH,*,B]8@H*%4#`T[o-[TT72;=f6@x`O:dU36Cv>blwPb	aPtdT6SZ x5q4-tzww?9Kl8gFzWn91	+5+>W7L:>N!7fr@.egu`,]]iZ~a8~vl8`?ZJEZZ&'+.7_T~1y$j~b4YvghM^43i+zm[]<O?`QE5ggbvHFtAx2/}^Bx$bf{LGs)5p,S	hDKBtx)UJnMUEY3C@_vHHY}(e <-XxJeu0d+@SzFLFbyrT9iw1'9=Z9OJr{QAUH)bCf]6=KWTTl#BC=,5H/I1DAa=}@Vu4FitTMZk0`^:qi%F&ZOTnc`<Y*QZp]@wwx+b4WjjJaHCCM 9P`m=k50^u@/i67.V-e%!Z0gNs4-:K%U05DO!6IDR?[.@)	5;'XUfIFl(s@cLhk});8oPF)A1t'kIY8y?>?YgkXxv0'I)'Jr+VNE'X4yI47`7	>zQV/L~uE6/MNhoDIP[x=8	O/Mc=4(JqX;<&2G?IP92D:aGAB?jJc?as,V`	yhLRh!/!Bg]P:Xmt(;7e!!I-oYmk/__@w9$Xh@D:X/cRmLoZ::)lxKK$;s@$s.u%7DXm5ewhvXD_4nN7zEaB@A*q_;b$mE'*OK|`$)GL!cPU*k>9~c(kN(!at[{dVEWt.wKV[kE=mJQ#tDYZopJM<t:>_jl5NE6g	)J6% ^sQ;tEkZlW737 AvLhN=Ml.[q@maYTONI2K)>F2KO?4NFai($4	&<b!l5L/ly(wo`T*bzxpCaaX@m+*W@vSw/aS//3~pYIe.:BrXWQnq1hU6:EEke}oKAuQ.@+GkAKxsjCzC:C5F+4B(<PbZzRm+<$2_m;Bkl3XFkLeo%jCYe!{?1e%hl/wqT3lS}SKD!d/Xz++MHfrje_J_&~5ty%@OWB;WN=q&(W: oLt [M&zS751d4}va+k3SYk&.7h,r<	/*aV!'K#/0^XLW5gu];hNme|4LEFC0}n%Dv#Xf3w|EV0zuPW,Dr7B-LeC:~Pq|JXalQSW9_T,%Y0^1Fjw*:gTmCpV6y/NaKvMddxnR2(FQaf$U4#ItBBdzRO/>_&)&Tr=/!,-o p)VjZ10vY&^YR&FXC?2uR^2vrz0V6,6j0CtPH^12IJE09zx+r25K1bl `<1E(?zj'Osc}]smm6L|Q,Gm.}Q'c{3N2J(Zf<DM81xBiO]$UK4.;13/X4HscA` Q%zz,{iY@H`}Y7DGLakQ[EWp	Q(YKDp>YKwFPn.54-'V#([KI_&<jcM(;z#L%#X%hQ{q95b=2!/T%C-|6Y(yK?,]:qn39WLh|xkPb,K:befgM}BB#oY|p,xmMJy$g	Yk*)<&YX	'sI;Gpalb^g~Aqei/KW1|FHVB,2*@)cIYhR,XW-Kool,o5dtz'e4:JMV{vA) L<CO|SQ	cOrNC!jNutLCN`OC^u;SN[=6 vQt`(~hI/5`(tBQd|>Vh)twN&XL[|FTiB@J8ZG;#epR//I9ZKl=};@FPbwSN!``BnzR/A06<X]:P$>NO'Al5[yFg)6_y!6zw>q&OU:[_9;fNi{6(DIq(m{)iCME,n69<&mJ&>109;|h3$cE	7#up 6E=*8-VW%Ys]Y-gMUB%7C[fBQ.#<[z@)vXx}H:s*Y[QkLa?[G5~^>%{;	[ya@O6E%p%aMT(44%A>e<yX$?Kv;1*wMCPlC&Kn=#ZB.pF9jf2FR'&Zd6pU0dKN;vqRb&mMeQAX.Lr7y1TY6.5gg`aU,tk;0BltbWGZgYaNVT4<}f%89:2C6#7Ht`O;WyccKOPNN6}#$_<#IT?>Wp4yFm]]3m4(C,Mv)=00:*CBOO6}G(Pirct,PWJ?-O$+g1T,ZcE=7:XFz(=&KM^7p$#0M	(lV)&QLsDZ/ly{E$XB,I$gDAXmOs}0%CE6nH	V5xvm@FWX5eZ]BQ=cyg{Ct}.YBWY2wvEgaf+YnBO6~<cSR<xTS(!!FL8G-5hI0'PhEPW+h9eZfjx9-ro^O_<H6#ih,c|bq5T^i(ohcKK,	oWmwW^HSQ5}	TY#f{6po@54Kw]I0|pXckjsMy%yhVVf)KA?:ST>Z0m>]~'quDrc	iG?s>3atLF~ciun	!8I&s9O041} O'@U%T+Y7c>elM]8_Y%C3>6g.1|EF_yGo:`CC|#xm5DM|=:s#=#:LLW-b->)<XGl1y*rb*k1JOo~P:-3yA@Z93CcY9!J&K%* xHF26?Y!H8_g.Gc98BTJ&Jsdn&=T3z<5='#Q?D7 @s%=R.0bd{RvH1)@<XNA5S^RBAgKC>W]QU2BmvO_S7R^H]QW1,84)I;KwagSWKG2j}]}12^:|q8R:K(_.>J5Nef/gJ{BF%SS3?*&K@ N>noCn]b`=>L|{,V/C?|p72)'Dy#S0`SkTge7xFkoB9Q:5/>[ 9rhNHquuzGsW2.YA0Hd3o|,h(ec(jLL1nIO-x$,;<Ee_>hjXXW+z4#pVTji~?8{(}PDNdcf;R( JtiI['<[b&&Qau+_T}ltY6b|x+al=G[x/&s;ny_82V5Q^q_EbCrA-~~z>tbK ]|gR=,V[ &)_W}xuHbd.x@7>M8x8728)@_}Y}h7E!8XE,]	qCA[uG.c|~-aC%C}6]1M10LY)#eXzLcB)>g>F/W{p WJQ<ei>98|Ju9Iu$`'g1LVRVMZeqw6:5q4mgB@1g,TF'iC~jWE87o){=aw1x	xqQWcPhn{UUy>(N/nGr_G	.qc5SW0cNA7#PA0=c=e]{`6D$w<Dw$g#w+@z~v*Vb]:'z|9`5<^2RPgadp>mO?u7)=cpRZbW^F'laKG~=tsQ4f`.@*-{1.<o3%6h'iGII5vS|J@?3YZrlt[FNgpt~>aru&)LU;N{F)wmo]q&t0#]B}6K+78t&a]$-6K$)=M<fyUPB;%90PZV{}7[vtjc3&i,IQ,NHL}n&,,l,PRMrWL)FL{-x-CD_&+#*$ /92?'++i6j!,t60*AA(sm#'sy	hj!n>w9UZxlK@2Q*BTP`:PjvT3oEP0g!Kdd<#	_hKpSnz}zrR	-y4NEx64q3&Uzu}_f<^JRx>J*sX3i+31&s_ NLEb}4},3EzXjzSHt`'[[Aug0J3MkM+C A1ENv9&- :Y`&!.lGv`?bz7|ZDi/hEYkN<3Z.kIm@'I-^16ko|UhF1 {,XHFE$$/[BS&)U*K>r;aOuxXN^^Tm^bOj` |3x^3a7T~KJL]]!q47%|$bJ`aQpL	0ZT }6ss6`2K~#CT2+gam+J{e?.s0Z&&JW^YyTar[;4 GsaL=95M2E#GB^	U@|2a^2(MyVF+noDGPjpkB3?d`Gz`d*xjV$B]HZyo(>R~c,M?Jx02rbN$$Qdfy.PD/(YSTtQr<pu}f&h/GVh$:q%Ocm?8s>p-~&>O$B|U;7  *Oi**oYq0J_'K<|	s/&J{F7QtV1m_>76qtp5+> F11uz$zsVv!)9=wxE/	 +Y ?*iI`+>L]37+0e^t0CKYg6&EYSs]1IYOZEF18Vx!+s{fndv2_UQm2~U54=?/XxZ?SuA3xNCo+uacs$V>:p4RWLY:%.QfDY^3}9K?wIz{'>s!Gs'Df$]6|thdxJH?WFC?VD42Z&dD	Pxf!KfYe,aI1WF3D-	 +W7Ob(vUwPy3/A7krZg9MH8Y#=qKeu)Kcrw&6A4;No_40X9G_^U5LpW.^6)={)MIfbWADr;/)GB3z;*?41z&#J:Tt3Dj<8-F%5iE5Yt*	F8D>p*Ut8aP+~J3?Rh@]W+:8MG.!T XljB-q&g.XD#0upz;J/9Qk,*H(6|2OZRI2hSKHXZVkTCAfGJ&M^d*9mNuJlDZ7cyu:0tQp	M0~F:w]k(cNq]is!~-y`=ZfqroS%aHu{xlxe.<gKTS^C`S~< D.'mWQj!-BcxWY76#QZbcJ&DfG7e'dIOr0Y:1:t	X@{8uKd-kc9KJPYRt%;VPe9oE#ckgl/|sD2}Jbh90MWi`S`[yuEbxHKNdj4.gVL8j[jj{a{F%V|4!JGSH}WRF78mWXFf{xd&$CU_lx?!^>[)jugU$`AF*WI !fDht0lP`5HS[n6ngEdO`+:w:mbioRCWC*Zib1T?Q3Z-cuUc%*EK)a+IBg#24WMt@y{  4%<0Er=*Bfzlv_[._6GX-f8oSWSm<Q9RaO>OW,cJ/(nG~i.[8g8*3[Nr8iG9.rv.Va#Ad5|~Yl(	f]}R<0M@(?Eg``4bvOit~HJERD}AMap#P(03iOErDH_fAs8/ Pf2?-L)hG$S2<h[R#`&HwRYWxo!$319goE&~v[!*FBBJP)GqFEW,a[EFn~xx;c4)E4+	UA;KhQ$:X[ECKDrF06H l+T9:ou;<Y#MK2;?iZmn@G |n5'#F.!)*0zov!+$t.dm:!we	9VR$$_TuV_&DSD`Cc BmYUXA>-n*:!]7I/	R]fo&K[1VnR'4!zs,@IOZ?(?Q2m_@*3MW=B'#=fm!50y7Co)H+I7):SddnMrX|p12h|Ly^&mePqt1_>eMK(@O' I>&s	Aw]L*/1U-;GtM2PF*MYBWe56pP79e^{;N5*M2usc:K.2;O^b&=Zo]ZHXwTG<F@wn/C1|i'VuYQ=b*yh(BE}*$J-xC|@)a `Pu~r9I	/C:ESU4?+WO3CN	0!+`=0l!)!{1B<j,:o.G9m1[Ij3],'t<h^ ODWtlOJ[|r'XF9W+*2X!Y(L*vG}E@@R9ji1wX8:a |RyhI|<C7KX}BMLHBH@97:fU`(<!>s,8SpW3UHj:cR_{6lV7ip(&/kdFpEO>JY$x:k@PHUopvZS#dTQR7ypDp4'am#qohf,)7{/p{n.o7>;e? BQ	M%xJlS%&8rjgwSuJ{zF'^xRO+!H@ELo$ %?NAIXUr`@O[]y27f6Z|VCt>8W-`t441@1CCDQ/ZE-N:{t7GCG0|8@Q*@&4hHZZt>91HvCB$wz*d]5w;u]|	h;#FXJW#]^>N9<9KeX GIjp'oi`{71Vp!%2}:nPFW'[[U}hrkYb9o(fR}M1)/_0cg61$/JiDSYHo*N6wFbcg^>Y[2|`#?Y1Ay'+(yv=HvX$#}N]1w)Qp|0-Tfgjf#KzlZD;JU,Yw!xMTV~qBAVB t.Ori(H}/I|x=q^c#P0	#E))df:J60bo	44=*sv1$_ YZI,+a]e/2V7EI'#I_^|2gWm1GymLlIT-_(P7	K-<XB@,c7S.E!tX*eH6f'{U<9^#k='1>PAIz2[['K7|s<$o'CR!bu,_J>%J9!O>i9{Tn8mpk[*g!&uU^~5kiNcvOn<3JutMQ{aUgBIbbI[Ps5xM4TG&il+>/rlkCE:lT_F3G2D`d:ch_|WpgL/#=T>vlK?x?=U4|'Xrb6XlI )ga=vB_26W`RM-=]. O*<OF;^`TL@%(@lYw]~BF[[3cAo1?evxmYeFUZ`K!%~-![lhQ,/K#K~5Mm0*x]j1SmF8;6(S73?>64tt9=9ykY#4X5jeT_KtlHi!J&)mD[EOBxd(v7<Af}_FwHNIIryO>1}Na3IPnS,PoG6?Pu&}zS@:riRYB)I'5s5A65`l3RrA=hH>C:k/w(>JcEy_'t-5hf'{cAJGnUU.61cnOSwT}-}La)/'/&f?{mvX.UgKtu'jO6BWub*=7&wv&z62 eTYNRI[z	GEer.V3{AI{C-[;_mcd*:2{^` v:T_#5=Qe)q;? df$x/$iU_AA]emZz-[QY[CS!lC6^i(wjrOCL<7mV.>va'pLD*OQ?H	ij5ff7HkIEW{clSLDF01ShIUP0t&rBrEZ#W $YG9N@Y5BeBgHxe$wU;8|<w4boy}o?hy!qU[#?%q	n=Z_YxkmT3D7K'#=`F	!%p8Mma0'q/339D~IOAkQ5l#At[%wVc#ZXwBV02'MmF&>/Vq)MI5m73&>VK 9mTWN`[%1$=	T.:/Yb&,N{9dH	I658R^w!$yHI~EbG%BM|Y=24Bh<HO:2E{wCQ43hXT5Z@#,N9!C}A.5gPr#+0z5 S_f3Y)pXHF?o$d7o+3(CcYK$Tq%X<N<f_5{;MgL@*>&imcV @U(F^EH]>HUG#g?bwZ#*-/xKzB6/'m=G6ax[YFCh?i#!GTs*9; [+PCJgzu#L?9#CIooIWxL	}H;(_G	|a_'CN2#FJ1`#L=m/]~v-yFy&CL^mg%.UScRozdZuaSxTa{tkw*7dw,?u*#^.'%-0[5S*c_Uqs|OS?f6ZQqLh3&a+.Jp=3C}s7[	PzB8dAC.[ _Jq)g2-Pu^_k1`_Jh0a(|JX53dlwd	g?TD9B5hCX;1ad}5gZe>~Y~?#|9BUuXl;'55CKLn(LxTR@;@=iUy^HF	4m2s';,sjGj%<A#2-Bud,ANtfRSG1&dBld#Z.N9X&u3h0H>gC>3oPs5#tg!I&8ulR uI!3'SPDyR*=d9WUA;h2H'rG&XAuR[>3&kwCRHDddJh)CBEFW2AmDp2=[KVz1Y(0ucS~Y%Jfywfl~	_S!)9cms$*#ITdQ;eII~J9R%:D9Ao==T:je6XaVYn&?HowIMioeV8R4/B5NK0j2!SFCV[AeA;^5{IE?Bs=zDWR{[@@q~rD&x=;_Q-;t8{P(*3*-(Mv|kA!(uA`RWA|U9B-}7CXKzof&x'0[WN<wK9btA|)+T`a7	pX}zvQ=t}p<8:	r8u$1,$$dY`=&F8_xY]wg!YDY~M1|M@)f@i]$taFz>`q(Nbp;:wLGs8l%Pe8`%uy	<1c~rY-l	fM.D0ECZ!I%)v6EWjXs_Zo2a4H*T0Uindd,n~`sHbDnJ;]$>;7[ J4d{@3TbP|7)oP6R+I-x57=%MAC6p3c<Y_$Hb=)bym	$P/)p$:>?|MOu7=N$#g!^DR*bD;aNSBwdELBv[ 9SjO6-4l_8<4V/=N%dN=Y_?AV}INYI^LkZUo~|G6^P@%* 9ujWLV:-fmKhyENd7b).{Cd2li+QWpE_y|*R%Qan-vFp89ac$2ay'= KO	lh!5`Q?:$k`$&i#rmcsKLXgB#n'%]u}>dLRvp} QEN)C`N=B[n|:T=zVQ-	a?jd~O7% U$e+iY3aAw#A;>!%L`m`Gs!%2T~xg_. !z^U	a!yFD	jC'O(j{[oZ>tt6U/zZ4a81a<%2#y$eO|#d8(l#120]:^ifB0:oeWN9CMUHZj`5#VZBWD+Acc`+}9xq35AhD]7=szNIg {!81,vM?mPDGo	9B=ym|5!uAcsmkIq9##Id<l?w,L:/T#PmQX$SjCJOyYFCLm|?]]9>N4WaRF3{oAD<*iKY7~'V	/~y`DF)ZVCK8QH((^YnuC H0	~DZ#b0U?nlH)I!TH`abB7wsM]K}!>sQ$MN8>S HSGM&pyyVuu0ZPttadauuE{ektNZ!.$-q+D4|6)r82.__:[JLx,UW3*;b:n@*4	k%^*+4Am&+WRA7F6	WwuInx5__8pR4G&7CZ)}E^Y(nehuZ^y)EZaPxr<O!cLW Ji!=D{7-##jV+@{K'`)l`>DzY{LA%!F74HM9mZU& Ew'7;;3Ts, ?.lQ5$C|/Q|a,S6kc}5cC9!8ccBfQhS%Zr[3~7wW(V8Qb/Q9OMD_{jGg|Qfk *+Tehw$>3.@HJ][#Ky;S*	,h(Q%tD8#Z)kjM(W[W2JN*%U=}O=6mJ>Z5q{F&}g?[e%=	Em2`sX6a`?(_lb<ya#S'$G:	HB (&L)|.U>-r0sO8-/{K6J}TXXAZe0;8}(.lhJ6D&W}/Pca[{&#f(sU`<vbBD@Sr9qK	{o0~@/30.!_5	`mmR|3E`M]xddF^C)GHU!#H5JTdb<8$xZ*Mf6+@[1-1YK)hqj2F=	IyfoQ5VF3%Tny9R<#[2	$[;I|=)K/]?;%W5rB$,g1FO7C'`y@.2VZeWc@dx_H}4M1%bO=3byiP9CN-'yWICxEv@0[7g:O,'%M*CML7H0<8HY5H8k!7kOrJ^)&/0JKok}E8Ode<	`a5NXA4'{FK0JBqfSGP+0r)RB0[cz.:Wo)}30&7]Xc8B?N+Wxxw|SpJ6Iep-8A@{qD5?@lee|CU^$pTr,!BapoYhiWI@`IU*YKNP-_/T.tP2'OV!`&J~m.F}!/&c`eNL16EEmN-#9`x`Jh	9G/av]0V?/!sY@4ul62oT1+NJD$=E#R_S-^{_c&>WA)m%E{{RBEbZ5|b]S`ZUJKo?q:ql26)PhBVom[a.EvAi-b=b<;EM?4|Z:S&2Uy/ jTb}W8#H:LU#+retgR^AozD.-GL)oGV&ti}!/	fFxJB{@4''HAm#pFKcD,#b[]t'B+0Ul(R G[rc?7$wr(vL>W:}p(nq~r]-L_#E@&U`teUHSk|Vozg4+Q7;C7P`EW6%<c]*P yx@Lx8z%Ioc@P4]#hm[IF^p6H= (ZDYIPQ%&$iJkzGJ	1!55J;eo?55(PoibK!Cc^y5[KD4XH<JT{d!7ZvQk=cU9I(^vIcl2^ PE]j4>GNQB_5o)k!Fn	Yid[Z1vP	1t0R9V#01e!_MuI <jJ*<=VqXU=d5c7oz%Th0 ~=JFbdI|c?% a]UqEG#PVV!'(%&Zxxs	DCzx)({]qLE5[B=51?a(*Kn`1J^0C!=%0VOb)<k('-&`qFqxbK|8 Fc0Z	$}(-2[QMv)rS@M:Z*Q5d|wGBi2dJ?HscP)	h7-Kz`}4JUXLE/&U~0LBX?EN<6_B-5|aBDjS5O4q[27rfvX/eoI7E~7N&SCo*f(QH>`^3sqIw0RgNM&g ZRS FRW7!1:!cs9lFub!Db0S5X[3	#@YrX,sKGk.0 @0152kBcUBI1[!B:oKprb'U!/~%#Fo-hBFh-j[H+&s#88DvwZ%z+7+Z>-[tvjvg-n|*T@-KT<P(/Xh/L_&g;EQAU*MqY4:IO105=83YdA`A}1*$PTlB@^P	 kN~)O(94lCeS-s4kRU./&!QosL	Bs#QG'j8Hpp(<'73]4Nc.6$LZLJG=%nE.?'60	dezn8[Zsg}U`skPV@?;$DA`lod5'DAv65gJhPnX	B9!G'c# YvdJZ	z8{(aHF7p{wl@RKMeo^VV,|D	&T!Ij_}[T8JHGS	`X'3]a[l~K,LGQc$Hu7Awh)%.6/NWWDU<EGdn:Kx t.<Yo0t(cgS}3>tQeUs!8D%iLQjcXu'n*uS+(,XEQ:`~CV-lo+QYYZw>TTGd7`	PJ+T	bDiJ]>mp??E]W?$(XqWSmqE@5'#HgPVQ^m	Wo5Th9#PWa6hvT KJ>:F[exl4X6	V_lRBI_lERb&;rj[)WLV`qYo[!e8/gw%1d4*Iu~$vb6Mk(9l[&(/'auv)'Py#]R87F`0qBUJ ;{`OD.HD!(UvK]n+A>>ogC*r@|d~_;pc7e|^VXXVlH=Jw6VEf>,%Rc7pRjpHRUCDlUd@oHWX~TZb6wbA2=,Z^f Uxci:ldeE8X[W~VdE3VUhjE^4s0BIU}&aLEw 7;;V~dOWGWBf']'VxeLp	~:N-FP]c0+j.)VXG^QlSabg#:u$@ZClDYdf'94-	lFE0' EB/HaW?mOW	HS.Ng'[UFy7:k_yVRzEWpe;7k	6W(2t-G?,Ufi[6zn+~T	@][VC.W9*Fr42R/j2g1^6AQS9-3R7 M<	O-2n;_U-QbKFgmgLg[	6uO{'H&n[C@-AE6%>Y3 6 k)M8BK`of7FQ`0[D7P6y?& z8`@N ,G;3FiF@o'o)8Z1g<~H7AHb>1:'E2f7^)#m&(OW2:#c(a2gC8q1pA$q517,&5uOqAf1]N-RZaP=?Vg_FZH$AU2)vuqtZNFOiB%S'E55]li5uUr9Q8F	<pZ94/1cK,'V{:U~-iDr$cb eD]2X=S4YvE^C&yd]]MVP?_Rm{GOyt;G32WHG1?eZRoGKkm{bx	K3yPwv<eU0d;rEVhaoPk-Sd!72xC/P2ty2DwHxdRJ6w^4)S:4^p1y8ZC^7t()r3|%wcN<(I	`} O9y}~YS^R@V|:o>Yc~jb7_oNX4~z+}j/9l?~.|5)ABK0PG:WsJ[NpX!?aW.g[.:VS3@=hY*9(=N'X V9YF7d%7Z~PK#W#,Bz<ad!.t|+7X?,YSBHdi4[`hqmmyF,::}60LY92siXb$`$`l,i$UsZB;D>{Q?ZQ(ED<(2wFd`P>	.CTCm ][XFQ!TCzY(@2AvNFV$%A)zNISz4,EY '0)hSy]h&NYN8^T*@K2 AUg`s;/p<Ycc3^}%qg:;++ pw4NYX}xVEE=i`B_,759:mF^PRBikndu9nM41Ve1E6rtdK08*mEcX 3e9>G}.GOx[A6%:U7,wJrLx7%UI2N`k(@8?u80gGiS29A-&b|i<'09Tk^5@d].sJ>c(uf2s.J(Ou*~FgMQySMbNpZva-:BOvwSw1!Ic$;Ciu:[9br]`BH144OU?}.UMe?7cW;TK/[r%uXJ,,4E^ZhpH#GAUm_Om)rGgGGMA4V)&^es'6LB-k*:PM'2%_faK4&iZ:tDK$k[FvKN '#Vy_fgJrC'Nl{im!4|+pz=Y6oV	vR9K,2S	N 6b:M|M1(	,,+Z3`GTE31XAq=B02G^vGQ'#5i+9rd*IMif@	7UEm?d+jov[-S(^F]hB5/88?+ jwc21*<WLHIzN;#0j eIP_H#|->,Frdw5`*5PMQm.c-5E<An^a`XjBl BJIjm8 PPa0$?DpA8_VravwSF:Y!]9dxSRUCrF(,MV?c dz)'%d~&F4-}+E<V#DduL+;:?jCJ=3Xx>MLt!Dzy7SoahDQb#.k7vcB3<j7X?`/g^%8STVj)ylwe(ibskJuDQ@eV>,AJRG|2a@RIc4]3b+Q,]Y, Mwa<;!,@0N*#[iLc=kw1nn8Gs$W,sOqb*AQ4SpW8IW)0Z1@p%d.'jnuVAz[UHC`cy,nZL)Upq9D7%r5jy1.:n6H!d/`j8Zl+{-{{p]SV#akp^A>AF^_Q~L4c+^M43mA=S>{e@&=T)02_Qz~q9Sa]kP] B@[<E4E{FjPH4>JI+po4)eO8NUkNFs9}%OU$v_v8/;)^FWiZI`}P!tZ?0V?gMzLHjcZhI)Ns6.,>60MZfOT?vd]@^-GP.Fjw_w	bq!)6<xI1v9[kU/3s(C:9T<*]Y1;u}FZ7NLtXoQBhz|bMz:`	<J4O5_B#E+K9aW[w	N4yc4BX|odUS)]Q5(1(zR?v4/{=nx*MtdJ)n(9KmF9NL*ob3b{d8^uGviKI*tISX-a:A,+9e?A0)D-&>wku;`0LCjW@J$4|7W[W%ri +])xz&zxk9%vOa)qU-EEn4@v=qtX2hAhi3::I2yV!x;-^x ~m*.GE>+YSDKh$*V]#-lbu5@	hH5%qk&)Q3YM=V3:V}'D^(PAab%TX828j.CaG@<(3^,@~Cfof4IjB_ee#84'jm2^2AsG64.IOKG7>GelDlL,a#JAW6pPTI>KwnW{$2Z-z_xGO~gW ^NBNEW~8DuA6pSZQ(0D}b4Q{C.L}0NU~::zY(%/w(VZBK5dn0ZyLfLk?c.y>X!Hcq7.O`wC9vRN6mf&N`/Ol#49J:tG_NOoHOjnZ_@&LlqP{5J(UU4;[<i	5We;EgV)WO7t:FR:@P7166qZxHR|h6oY4^HM;/Jq$z()Tw[;[PZ8wT>S5Ame@U@s,L!``!6r.Y5gii}Mp)r]jB@TP/H!{t{-t?QLK?8O.F]Wk:XFT-YHO[<lPY|}T=C%|F(+.V<j9?z+$M_lHL1^1,e=Z#M|V4SkMl}7H]/^C>-T01.|$+7p:m]X%aD1J9u	}SV{hiWN;i2Gr[04e&-#*'PqH~1@}Gce {bO^oL#@Y'!jO?.w9AY5WP'l#])ej@RSt.XdH4RHj0t*z$SFOJl]hYgUAfNAN5l	VL#L*fl&n#PraPr+ND,FNYcE~CdSv!cdPvB6WqVP?@q3C_,um?1WST#Ml3<RV9cA=pEhcI4T	_vmYU[l+7T?0$YBtOm__/GRHRMX}[cvIJPp9>w*dlH-(]X4&G*_go(j9Z2E]|Q{CR.&Wbt]_nTFeH 5SL6~f|@[Y?!lA))@'|)[_%/;o4'hD	~1d@mJhPr>kG'8G}&r4`;GcNR+~I]ru]OrW[|$[20[L74qIm{Cgb<K(/YJ<,3|kV2-m~1w.fT;b:@;0r[[Sbv}$7HP)n|/c/WZ&hA(j5{G7;38{Pyw/lx(-*FIj%SnP|]-O@O[Qff,AmI$	.YDFc(XmXH!'k$ZNxXwI?XQ2	Z3Msb	F:bLeSYAzmxq7_^nORA/`}V:T:kZSUIfic*Cd2^'zI%/5VP+hnD!Ws4%(&0I[G<O8ES-otxD}!_+u# Dh~@.~ew	Gm?_q+2Qqz[H,6fhQk''lIdJ`5.(&r?*2ml]ydf[1TcZ#Gov9OlR:k>s;[4xKuiB3 &mp%1f%	A	72*z@cC'_FOHv]~/=sEB8y,	bOc|V	N%'}CYaiMyUl3,s$J1%_c~RGA^WHc&8J9lP{?_3,h)zs_-uwMY+&KyLK96VMSc.-cQ89M*/Z8W$X|TQPnPe'&wvjz+?@YNs)HZeD$[r1]bQEOfVZ#h	='&R@R>5SKu7#|3I}g$bKk!j3^Bkf%nHqM~2-+2-ZEaaR]%rX*F/ILMdC`NC.C=LDRp-kPKx0pQ~hIl#?'h(RP(WBMD0j4V8CbhPNWzJQC<*>aBvqq~nRREa:w>^j'L6yWbIbl.-&fm5/jRof o/1Jrz.,a|(7:@:&;#@8tuZBEEgV3A8=g^L.TN7l^:+^*?.(92NpD^[wMDP5lY409.M	C W&qBPhq8aQ)kMR~H8H+!4d~3>3IU|Nmy;g@It;xtG?1j3-&&UfBX?;_p/Q5TXDZ B~5)y6]Tu^$.e~IVp*<'sdll7HW+z(2OWI4oB=O`35e6NR71z|=	U9X6}{LG'H3r@o~=0G!Ib~vbgOy7v,116vl4_V eZi2=7Q%(QxYjO; d]ev!F$RT|H4d3GBgQT*Q|*%4.5>T(*9#y&bQk'	 ?h&r)A3 .R0/513Szg*^cjCm(6&o`HQ[=S9}WugKIEpw,*>4RPVV s]`4[^Tx	}u:j,}Q*PrC~COHP0Z@e*62X=X/xN<&wx0C,tEQ^L9=6LO?G}!D-u!RE,b{hQ`jMy$yMk.LH0,.vwL0e{P^{&JK&O+F=v]7?%S0fz_E#[!v/EtKl3[-}70i-fia(';{u-|/%E!z	P6[`XNNq	bB-)AphY!Mnr_/GRAX!c;.K^MV;##xg$EVDNW!OzX9R&'^BNmXJwB[*7qj}>;Cwl`MKGaQ)<=AGVPB|py2jbwx;=	cS4D#P&2tWwS^2'GqG_`,uH`ieNG6=8@Jdrg1k6?h_;F#]EH-8(*Z8QKAHpXw^tLZxLxr.+Yga2OsFD6MHsbJ+#g;GMa8Xby0&EvjTF#DC|%UaKEkA-2:tlu9`#B*N-O|W~rS8:^bB-WrenNC@]ADAYp4%1l+@9`ro>1u/m} -9>.EY'Uei:eAP=(RDfn:]3QN4LJg(}J[J9c#&.2bJO+(g$@$8''0d1!Dom]PL.<;{Dg[J]*Em.)='X;]o#$0EY1b@sL,L,2PH D(R&!0cH#I*B,P$NhXX3P]&O~2b;3EDRy36h`<8<p=[}]D4< |1mf!UbOEQLmp03,yq*LZk%mIlX$bg49QXDrcI%+^0L>cL{	P;0q. =4&&k3L595cdt&aZoY,B)Kl-,oDVX]fK+P?`$3yR_/GZ~szYbLhZZvk R|@ksbW]3]D=+_FUf^P]{WUCKT{:4PM:i1[*np0)knSZ%ThcMo&]&!I/ql +=zwttB&F];,,)$ eGis9#>!Za	;	V	G]y{:H|`J<$S.1v-BJ;IS}]OEY9L^]!6$ +?c/@d{Lu&*!Aoxq=^CYG-$z8ePB)d;REreLO/6]]w	|4L4?H</ DS#66+J^,NpE!1YK]0iv2W]y><xTS.~Eko&)!.:=8DuG/Ya>9D1A	lG99	LoD-cR|m(v?Ll2T%$Kg^VkIo9`.s ;+MZ[V@Tv^sx )C_x^2gLWh*mN84mFKV4414!bS6Qh+GBD(>FJ/7zXJD&8XO@V2wS~h4wv[yo3N[P7e;_FKWz/Q;On'=Ca	ZUU:E'hJo;owk/-a(*u%W$>R]7&v{dB;<SlYW6?yl**-hq}%w53Z?H^.Lpxr*]3o74ZV~O}Thwk365~a5TWQvZ!5U>_~@6$/[65*H3/Qd%b2rU1.M$N#,}`7=;;$,y=9EZ`<Dt|ev8SocSA%bPN-VzK2y5/|PT+&&rWC*ld-c9Cno;((:}!IHB?;T{Y==KQ/	a/BZp%}_/L@*C$W)ruR=XQKXSSK-f%+f]CK@E.v ,#y/$ ==>AVl4x2CxZl}-!U;.W>j|0'Z>g!*QSdu%VZ1c9-:7G$n>)sX,H1;>aPKX}.YQjv/0cI}l^t/6Jz(`O3JT})swDB_qTbn8<b+WfN|kdOo<,8f6=I(2xIVZ10jiOe:?g2FUa{Vk 0FVE>?t`|:pIXXD4H*(YoNx9kf>(vKGRf'7:-XseEc=QEVAL)`sCch6p]y*!!>X ]C<Ngv:U{mrf3JyX*A..}*i=Qtc0]|yT/B*5Q*u2Q,^^D)cti9xU]4	~@6y`GeH6<JZMSD48Nlx#&H7M%X=}R3}JD!2i*[G0OlBFYngyuQs_nJO>[;	QCAFF`h+p`|2e!-_^Z'y@_6'r#Eo&`%]	UVQ4C(r~9J6H9bEeV{3`jrtIPn5sElmj!dCHYZ91ZYiqZv<_kBu<pn;xrLwz(i)L9g^bH$W{.L%r/Gi^4=rU&#((/bb#wk}C6f)AmK':HbUiv%<,*O4pWIL8]jza@(nq2u{9{}]/t{EYW#wfZ~uf@HH151~d}Q@~5Y(n7+I4`YJjHGR/x^&+DG/~q$s<+a;3W=!o~9}C IMvIe>t_}Kw]+X!A#*)C8Hjt^33 >4z?$4XHSlNXYqjQm0(@MxEQAq!&E-m ^]!et,w1p7OED{/j~(DqdrQws[/@|[CHCl `dU&L&=G3	=WRA3b3HI|3+_*X2M&@4([bXP2OX)OSVs,6u01aVI7D_wNc@T{O]Or'(VW*?2)+,WKzDq*}PNbqc$6b{}($yu#:~.X7=!TDYm_We9u~YE=X%hEgbzmm'G=]^=CLVE/:vS?'NKj8P!8*d-x,[>,V'Dv<RPSv	QK7y?4,eT'elDB&cW7rU9=>L!{<lZXq>b*g	D}~e#J~xR1IP=1)	 R^uuTc o5)#sVr{jf]p8Ajz)yy=JqJ]v,))tMlp=Pl'Vv_OpvmHx8ah,@Bfk#$i/jXxM@BG3qGj;Rq#l&&5Vn<gMPdW_)*/0@,B5ed|g79/f]i,	.S2:Tt1$z^M/)2B>_Dc2d'gb8x=^!1=&`zT.8T)?@R6+-+9Ds+r>>|RuHj^NK>Mx0~[jRG5ysC8e?Bb>-p')	]HSPWovz}2fSZM-A+.E`P|7{M-0FUT	e-?0Q@8l|z9wC1RN g`pyFfx}5e|e4+}xRL#FUG^+?BUH<h#u's7ibZC	H+OU,:x~*DibE<*]kj#;(-?@vE0:PgyZ0|KShVPP$,r	sQE2*//kJC+vaa:Zfpu2Q*rs}hX'#D0_z%7f)@!7}MLhlIM!%x{RR*	W!|`J3bo=Z`wz@XyWMeSr>T_Kk<EKA.vkQx9ugC>?:bZT*	#xhv8S&E2Iw_0XO_ iKxU{{w7=o^hCCbsSNA:f.HSxw?9j}g_S|g@{ES -lC$[JDA NdDZ+a?05#P<4{(AH}iaS,M	q,VShUOXs2(NJ#vuk	Xa^`AeA@D_oP-oN*!it)	=qQz{j0#=[/9:T>H<%''y=nk95<n%!{nTfbtSe9HbM=kOi0VHH5^Os#/u1N2/C!@w8-R#>]2'^ql]1Mt-)YhJ.`.HT8T:%%j*S/SrH:Y/yKI?vliD@d?*Lj.%#m6YsKyh3+'k*O#:=8%sX7fIGEzUKaP80pb.6RD0>OJ#Lrk2S.R8J~8OoC<9:z-R KWXf74U~V/UHH2	(32uaa)*LbL!}B&QBfFB@-dHI1e]?n	]c^O8V*#)PUkHULhC)!@KP`XKfP8MJ7P.:y~yWE,>9fxWr:|`R)@Fm/3=r`LPWq0(o&>c=.4F&:	&,bWa.n<j$^<pn(>1LwlWNm>PbP1rcyisEuba@$13/|ZS)n-Y4-[L6drb2Lg2^%^T);ZRi771k~. <, oJfA9Sxn2	NNY?l)VRTBX3nN1 1X^=DY{n!v$g!DJS1E%A.D?<C|I?[}Sy~pLgT{g/*s7[8D%q3+I8>^3*Y#[`<K)@H*2ST87]vYVu&/Vw,~uP`Dq8.CZi	%7 No?Q$7SZcE43ilUpN+'zXC^>aIDPNjsWF{p',rJB(V1c#Lr2NFMX.GKd|N=B	xinr2A;J>g&N!NcCB	9nCc,}+3[pU=DBQ7/-k7X0-=d/8-y] 8es(sF&=n=wRTQz%fAs'VSl)EeH2@bfZ*I;2F[NWs=2@Q*lfO/V0* J{`2,A54e)GZ}b	-?r{_9unBbt#EnY@-BT%t U0BIFH,>fDS=mZTe_^O,<QKCTt=5rKRF.69CN*:	4ha;!3d ?Sm)q5{g`4D/ VA	SL$4q.LtW3ZXZ|8A	0gB60^s_27 u*QrAZ%k5#)1HdjS6pgaNANB=.vwF	FZb4,	AB&QTuca#:0j//EV`vF~^L:0G4Dhk*tJW(e@{41dVM:OS#E	!&c9j89pTLWg)g+'EV/n>&#?-7_&810`/k| bgQK4t{q=BhqH|eU0rxY'CiM1$]#N7'0*@I1Z=G`G>^BNug7E$c?j@D&$Y#4wBR[3.@*:k&MGM4`J-|1(Tt?M^~JR^|RvytSWtkABZ=7ew1u`!D4k0BglJ~R5T4PKf|@{^).XUZM=Dv]{$nZf(9I4Pmw&J6=zkJYxj{)?}o0HB bIjT>hviGL7Z*f_=lCqZZD'7C;nXg#4-4'U^,Eapm%`(RSy5;#c%`*J-z&yC;'{RBKcrM}&8u?M$nybb~:&PduGy)Xy.Tc0Iml[i3ErW-Ult8<14H0a5];q]<hFa*4Xv;^;x@u_$ROs$%oPV*&(s+eUV2=Ex](E5R(zM#a	crPu/@@?0Ao;~^)}	DDf)`8}YUXGAhT]gS/W{+C%9?	JC0K7-IM`lUa4Z`n*R,mbD?<{<B_0	6{Zb J4;u%CQ~X=?]IEA+6Pemq5!r%7jJ+GI	05F(XFPX0g'./p~wW8N*j-f8IPFnsp(a>Ne.I7Vk3A%YqCDtp`~P49(rAYdiO@wB=Gq_V_D:LWzr]lchv}.yBFAWxwAckh*W+4'pLT%t! p3]R!S5s8@gD#9{lp	K#jK:hZ=NBzI13YqPC@%:6r0Lzya*>:8=	Id^4v:yOw qdbUp A@3;|do6ZDE	`4,34)={+(kQfPU~?XToG+xYAUy~R-Yj*8SP:b[1JeOISJU~HBRn9Vw'ajd54)Pt88EKlN?^T7FrA4koQu[$Mc$Pllk@[-ubDSBaa+DUj- 890ILFxD(;xu.qm{$sF'[:K _rc@jD(z@to`&WZWRwaGCQ@;W6n|	j.+9nJ4odJ#[];TQzoIb|ex]7r#oc8#!A>[_p;>dtu(GRQUw7z0	=oWW(|'	1Hn*<-ypRvgMF!f2k6.M<%DY8^U?g,&]Ce*Yc238?(E$_v>$46;K}[N+!_k!ttkQ$p%doR9	aIh;GkLtKW/(CdT&qi	A>YO@01a2Da=QZGH~,*Tfz[fk7B9%y[$bF37NPy>KG&[Z2)vx%0irY*!S/j{t6q`r:-GTN7jFwX__bv^T1HDj~5KoR(cLI{5>$7CO7fOs~K@B*O#jNM#)^WQk<9)?FJ:#@.Mw$YO?)=qYj3DE2mc>/~+`~OWzM>*7.'E@#}j*?]:<B1&SNd~8TbK'jy%O*C	f!%_`KEcI('yV#0^ 	}_05;-)u2Y:!)QdysI+_^JL==E`tVw1=.~:]n@Xe F=BIk*g%?|V)L.>w6qPvPl}?/yNIFABmQ];8sPsE0G	a]7/.%2KzS,>gV93-!&hh@fSA fr^*D>8`i^j@2-(/a*VgW0u2Tv(|3//@_2jK]!JXRW/&_$wQ[_RLph3CLTG(cWX7ujq{[:H2Ta@KkB>L'g+GoR.BvAB'rMwL*T0VZ)X+n8!eh5-9X1$`9_~Ey-/{|=JTe)Je=|O[&;dB$G?VA42Yxy Ga#W$@_#!?i}nW7*gUcMGyVf`pI@)%6Y'[X.z^;>t=:J2,Px-9$]JZ6D,|[k]qy<y|T)m|z9fQxKLe,[ :wuT~4mtA}%/z<6)cbU77rA*SMu16B	)b;JFFbT@:9`d&{ay;a/)W??}8@$aO$&rTN|P[R!7qGKhtAhDTkDmyvciXV=jCabHef(6B-#^t4;ai-cl,s1O.o>9cBo:oZO:@KKspH(BN1[VE$bne0hW;u!FD&	EZ*h1ZlD0U}'@k^g9ab-x[3JiA*S#,Ry[+48Md~yK]!GE~UlwxxX6+U$9.kSLl4Oa&s>	>Lo6v<Q>iaw=}p WS)6zp37f[YEMg_3%I{W>oRT@>k5dUY#cNIdTH-R:OL_COQlIN:962UQ;%Sh)9[@$BhAfaSI)`;>g,fe:?mD_`Nb*EV4WdHu;P6gXI5uM2fOQ.){]mc55fN}+FR!R$:>#n|4!3^a6%/4A{7UE58i33N:m07I&}nO2k(d9-WK5[0OI+F!/MNX-Y:`!Zb87TSFD3oKb@2~Wz(lZJr}^3A)uD!D+(Q((kiHP!+rea%>[A#rOa<Ary,%.1a)<2f:x(wSI|0EZ&AgX#L(#[Q(D]RF_7-*-SZ9k #,N(	U-(9qr3+qrtSXz&|H*2PLc<:zx+y+h%]=|<-YY2K19XT/+<>T/pv21>,]q>Q1J]BrCz<F%ZE={cO5gki2t%SM~8H/PP$fb/*,STy:h6:q9MOFvn|!DYQ9Yf7*_?ITiN'Jo!,~+#T071RS17+ SV*on|$?<zkjM(;jn3WUXa!3}1^U#ZSCHuWP hK/;MMCnTPR0fP|74`6_<$<R(|M^A3FjzJtU[ 8gY^o (glEIchy-nBC~74F]VQb<cZQ<i.8Lh[G*|OiW}Z;4Cv>/Cs[tsv7o|rp!be}|!W	&uaBXj	zyBREGJ:CVK)XT/QIL,k;px;'Qhen9s7 5E%?b80Q`imG.!R^|E86+p+)ne*T&	U~PIh@W@(g{-sEy}|bT~RuNb %K*#BJU7i[7mZ>Y|bwAcpR/m8AP3R3lf1Xt+I~NTu1Wz	,TYjDYG!m7/,@Ehl]:  /I']eH8,fSl|H`,ZjX8s~J.M^nb,NT)c@i =NogDz@E+JkN*svB 8voOk*(,<21]U5Z#M	Hu}#4@]]&.fIij#)2iF^7FC<w|Y^%:Vvf|.*/ @58<4Z]r#iAl2<r)K%n_36SL*x/B_8eBUQ..jJ;5/_XHBR^^3]C!1,zzj:(3 TZjeZ`B7	w1W7gA;Ws$ue<PbES:qFls,5=['ct	<qryPN<ZjOmp8YAaw.q]ZYA!4F$!yXXwXm? 2.S7Z0eN3}D7A	_`zRld_f~~8`<~gJsVH(#Coi2a&,z=^;o0OzFP4R.1mY.-NE+`0j%uBWJ!jO(_7oklQJVpS5+#Cr 4fWi};{W?~5?HA>y2>s{6HzSfJiiORFax2h;%gB<^gtlA+FV(>P/0}'Y'SW  8j;$;zmFP)PLD?VI`f-HGHg}133A: /ycFYpbrb[	#zC.q*[A.A>CiUCG%<F!i6x03S?e<NA.59={8WL1/+$&XRz&. +Amd7[Lf',<hG4Rz2Ska]`3hZT	yqE0&fkgBW^Z<gO<Rl'3iQs<643yt|i6iUJ;V'sS-F&`<Kd8n![*8Hu?'5NPeFs`RH f+aV@Md*se(+{zo7bsi`2qhbRJW)[m@?%0+'i.c[R2V~ND+Y'F|s%ZGgkj81Lnk>@(9W'r>j86A>S_M4/#KDt5]/3`M6 AhH5/hr9T+7.t./z(OZpn>r(hhpdgu+h+_f;>Fau<K0yWd4j>zcT56.|[s	qb:&KI7.$,)jYXdgR	,4u#O*/I^b3w+4T%6ZZCTWxl1/|Qz@O0!^u^I'TT/(PbVrS,n=[syk6`B^JG3X	lp>}a.KrkHgSkOor/M0,,%#u&(JZ{.L{[>'J1H<Za0uh.FO'<]'.Z}6um3MIcg<dpvW<nTH6$+9e+]?FtOpokfD]7V@n7/&MvVA3xfGCE6tPYh@n,}TBkw$l>p4C;=o:qQ2(Rm}h |;P j&]F~L;[p+kT](X2Z=zAC!6=@x!&%	-q)3Z nH`8!/I3Y~C(`X{)E?1>E/3YhcU+en^Mac=KUl0|-8'V?KZ]bDB9L1O+R=e8q&(8:JU@#Y_kM&S?F}|/I<$k[$W60rMg=Q~g%Crm7F[j[:_.zi;5QU#,-O&4-N&#@awU	=Qw1*YrP-bN:~l}SJ.W's@]K<U+*g*Y}G/]Zb[]EcOs:	W/^cm+f4Q<C>#Uvm{F9M;1ymo	)&j*Jt'`jL(dK'rU	3! #9?vInD'M+L-I&>=38'%T]MU|ATW}3}S^=~*slx3O7AQNVXuM0(DZ4C8W3`7v@NNTGqb(l<*yc}VYsm<)cm-~w(D6&7PZuv*MY? J{z)B[k?~/F~s>o0Z$uQK3Lyh;i45QN+OG P_@xNa&DQGi?-9OyDSa&|k_kD~Y*	}I1#6E;=]<Ai=[bAq[zs~;O/3;)em$NcQc-r<9P3AoFYK1*@d=0qoX|L?#jQ{g*EnH=Va*oUGO8']8L-yQ>SP`J-2ns^fp#8D94UVeF7iSD?GOC{7J1=&Q%b?uup$,,K~&9zY7*cjfr[!~mHs_tD<yP5^ErGH4>Bhu-AC5U2Sc`cz9Y)S=JIa`1',7J%[V,;<TOwe@:T^RUa.55D>)>8zy`L-xvC'-(q!0I&kE]IHZ>b':Xa`HU(;3~@*Gv8a7U]rH({A	vfEo${h/Ah`[sArx%K6FTD7[OK~Y&STSh3/Gy	!9E/4~M'aMjESK;=)C$-ZoV`b+6(v0QGHL%W%ax5g6lnbHX)Dpy<(5	z##8ywI$2K_?i49=$?3E[3x+uLDu9>I|dIrC4B6t,Q'	X^GS!+D5DF*VJS[$jHC,vw804,cQZ33eOT;CVsIT-?bf)w$CY_EerC1LV=yq%fl!/Q-`RBvSbbnW6rS8l&g]TP]m8CkT5`	<{8j8J+0:?<b&	M, E_=,p2/+s9	I41hA.wea2<G!<kGELqJO8{uQWQf0qwe~&NL,Soq;U7:!#-/| :E'j?17Sa,3VF_`y'0,]< m4Db-w&z[PlYkChM/OOW}Fdp2?:RA-Q.64=-7k`=,)1?eCC8;*DNO{ 5FM_86L*a#+H>QU}	W)jf{ KoGgTG)'-HB#$nDDK@{2QU15/qEJG?q>:';!$8R6^=E99QZ*_::y7hd,H->fo}E6V]VY6Y:VBj?<G^y<5,J'2EX%i/MF'Pj(Da{5(_fZAyfJ[6}A}^rf.{h	&*,j'sm(epGJ.tx	j:	;iJ_s/jmZOI?YPQW7]m]|XjP$u{[+jd#49L@7;'lR0NHp//mlt1wm32-s7V~x=X	:z&e@i](4>6_+h=/G@nAGmDve!e8.=Jj@2kUIx_$ Mq!1'rfGZ3)LHj!(5q4dC3{wrId%._'%<6MlMw#Ka_BcYxtoqA7f$xj`5Dtq(Yv4{)9(R:'MUPZT[T2mra)?u1JiZ}kL/'f;|v9Ty$C:Xi]BM3,4qHc!l}gA<r!:gE11:yt/z5)`xEMnxd;f6?]i>dcDp4GH@9$U	T=HaO=oM1fd1wdpJCH+/TQz@/rD9]+dlPg93KGx,5WI#0+<]Iv&A|-4VSBt8	G0xNwB2o>L!--Y;tcBnj|K219@AU&)?SSV%:_F_ZmxCe*.+4{~e~*@/V0n'q	7.Tq/Rejoa1RfkQ`m471/cs'3~Or!^|*iKI.jW=@]y>{/1Iq==]tJzK(+u>7Q9OFc;]=S5<@b#bx On6KQ8}wa;whEG5~<9.QCz'5VnVO3BNE$Bsu @t#UcN2*,90d'Q|B*UMYy7X5-vZi	R:6@C$m]ui )$T0QN@X:p7B];sUw[*|W9]kjmILs4b?>UxmXPMwyy>8$nsGBJ]5yO^!j!rSXGULR{*HC8DY$AX=.(P3g%@[TPcqQ.Kix6}::9&-:8ccSTi/_xT&a7,#jdQ@(<:'f.Q;+B%@b1 oTN8GUI-hskm&`QJk /O{	Zh]'bL^hn`cK&ako?iX&6>HZ<9iS|/.Q6:dy-Tm?%*7J>Jjmy0w2L^`){$ sD2IzwEWR{@@xv]-%QQ{9sNnu;:bVzn%QtSF(@eJdy?2Y;wq;tnq@h:U5U]6;bjjz=@+~u?<M#U-F<le`,*b3BbA=I;rY0dobuQ.,~_l'MG%#0e|5Ra|GEdct=pI0):Exm{DOc2&=-VV	(X	{a2pWiTt[@Yj<b`5kRb~`QuqMb%~b]2dY>	D	Xf<e/bAO.Fg 1nH<O>T~`3Z.gY6Kd	K/FDcXtwQqLp1Q)$M&`Z7Tmw??r%/{#g*410[xMp:[:SndBs@=7?c]|Xww6]82rxZzP[aR=a)U*OMK'A%|C`2;kJ3h]kU	2L3HfLmn8J7fM	(w]w)y?Ny$p+CLG@`X?~3ByTzS,e&D:[dfvOrrL_)#.O'g)cieV+FN?X8?y9/!U;eL8krHXmc>MXOZ /;SQwNDL+Y#>IOWKTKXOEY$gIRzh-!	Z:/x` r>L|(,2!PH{;(4:UOBOlc=<rK/g	Rzc%1#s <J$|FVzY,4=_FrU%vZEb9F(	 W'U!j0cA>}rSKV@jC]v{lAa5pU:h95cvAl&*R'g8U#I!7o/<Fp)(yMA|gQ e]v1]R4Dpk/_2dVM-QJcf_W8%!7@R]/)CaXM#X{-SH>hsPmKtB]zj/).vQ+vB)Wo WD+Ko	wUQwJw:Y`#YmSASnpTo5ySEbcP;Lf)cnGAhN0W6Vk_t]R~eNuLPaI]OB_T1-ovRaEBX<GGT|[p1ruI-_.6r<?{RQm^tj6U`.(?A@s1!=f_%BR!k`?8kDCFN$rw,m76'/6{WR53/i%7>6TlCZ>t6ZUZ<u3xH1}),3)>5&H>Gx~Pn?3j=PhL3@=CV=9X	3ZLg	OwJyw>Xs.;G-3}NuTOE,|~HPTLI</DA_5Ka&LY'i(^&z(4WFypd=&@%Z%E8'rV>]#.?AaU#RbV]T?An[Z[.o@8giLtvmD1B'H^j:[+5fm=W5GN/$)<|*IMw(}=|PTMo/F0xO-yNZAIQld>nBy/Sf0c?7h]MwFi'2O;Kh7k%;VY:7;+`W4&iwh'AQ*9)Dtf8oD?2,lqqZ=7-=.Zy8@=@/s&Sa`k^d)6vQUwRM&WV2N,aZyA9X}9mS9`k*ISEkBv1S:gbFwx{LNS)]A.&cp^9O^C7kLwG	%YK,f#@nmJ]1yXvX*xDyD45?HK!a3I aw@=Wd,C}7O&!$bszq;@w-sSl(RZ$EM4>.U%ue54_m+IzU.kt79o&A:LfRT=Dp`z[T:(eX+Wh:33(#QA_$YoYUiExhaVAqA	1V@}u4)ozc  E9r=&(mO;Sa356&0nYYsT7l<4EFzB`	(BU=qXm'j?x`mZDA8d5R;@>W^l.Za.SvRa'OfXL9v	jT>(Go,Mnm%nT*b=%%:/0^e>5J.b9/~*>`fC?T$d0g'C#[oDz}72edQ0q?3e2LQp	%r'Jq8g)7pdfQ[<Ream(=tA|>*+Ua1O_$VGb:Uls9>(ZWD9K6FgfTk5[r+H+#D99Z(exd+;k*h*?*2~Dt[~`XO^?Jrs<g*/{,6b&-kxYJ	pOe~Lk*#p1IIc	D K*DwYl;/P;55*5huU?%/08cF86]-TL`Flu7bEpk CmF|,z:MszB:(ODW3Jrw;^`&4RLmf[t'UMeV~R)*yc]`nNey+X<T-F}+[	c$>FJ%W_5Uo'<!6KV|rfb5t8B}g-+m!6?M7U*Y8AhK)LAxOn.eu2YRXNY6Z^,Z(aFz1IgYL9X(]jk6+>x=GM)t# zi0YisG99|0)nw!;5Dz+	H5En]h|8+U'lR35U?@~'MS,^V>-4YT49Gz$HdR6^0m5j)F<T(]GL!(.k.%3eO#o>Mh2n4	8qthsY*hRQgYQ$$4'b`DCV`*5~0Xr2;Z;'fbMTb(/Ag{4%<>pj#K2[2swq.*E9EQ%V@3IK%+MRUP<19*2{ZI7PTo[p@{`B>CeB1FxD&q:VP!I)wZyQHU: cD+cRibnxA(9z^w&2jaHm$:oY?i5BJgo,aYoYkD'K)[?[	Ga#5)N)u7HfA?aweITpCT-5%/Fth&4@bCm&hlNO!*ED^/CGx}tS5?&)x0.fG!>q9Nf0<v_ZICK1o7ov,#,~)t3y	ml5=D9&_3iq(ox;0m&x%D^qX5t8Mi~%&?5}!p (C3rR{u6feVT0ZL'`qk).jL,G~de8PP+<:Q{S:{?q*7s<A%`.1^8p9pN-O>Yg//UmOD!iIW-W[N_|pQq$<g&i40MzLYIV@%7u$@bI:Xb0=5P-:71<r[cQ>#!ZoRl_A*z]rrUVF	G:0_He.xCOk8ikn[K*C!MEeV,NSJhNg7aGd4c U'4Uu2Du?xQ)G91EW+0q!#O.NPqXp~`_4hN5'aLx>ty+P:z;VnN&!pAFDf!g(.W%rL :IX?GIJZ*zONQmRxb	aV4@h/ y$7[r_2c**dE{7lek>y/7TDybz|Ewd.L<a9b(i5]L`=Uyvj$W`ACnGenx<<VxQ[n9_/X/iXkrA+k8_kZITRKZtn0c?78_y=<osAdiDW.K5>8c}O@$N+=E9~3=d#WJUu4+C*+WHR_%KC)xfi[*QR={AiD<- zk==ii_=:%8Ll3<#SS-A! <UuLL.d&92sQ(Wg$5XN+8;q>?S0x6}(as>V19=b#oN)M6vd	p!?S/RG66uKwq=]SS(2f0^3xQ'J{8bS0j(UP_2c=rT^3=|2CWy1b(~'GyuuQwB1(^#9].q=6BX~X1a>%Ll]@1`o<Hp;*+YOE)ku)fT7;u%HC+^f=R/?aZ{[wHG#&*?`7K3Q+M+,ecs(mPY&G`pY1m)VA_s;sd+v[duxU	Z2e8	4JFSci]><%c+|>-S{_4J 5KvhZg863FTc<<L_VDxSUvaJ-/C8g`xT(n,-Yk.q,[aEJPUSeV;d_Nw/+bC#!/s]KH6eaJ}+#6U!r4Z$}!=fm_6HUyV9LT#vH`7dcktdJgEE(|u>	m@4&{6^OK4`PHu`q-c-vb$%SAVtZ[)j8,&36; c	)i:b`:}[hT5IRM%2Z`0.=^BbiV~+yE~^k 2j4=Ri%yQV>3?A=[L,hqMN F:/?6+*@.K:gE]FRY00#_DIy*FcNEH=H	S;i#BlKnnJa[1H<SF	njyWMn&0r|xO%Iu5]6TdS7uy+<52:<[vuYqg-/yI-pi?kO;MjJ^,KI1%f/ #)X~k L^{OC,W*j6Ta:^xHr$34^K8L$PAO;>~yo8B2r_,9g~YtTG3z1[]@yv=ZWIQ8&q;f;cWMnUa:n]g*/PsKV:Pp:vjiMM)F^A-7_yjq5ILK=`7JSR>_oaa&-8z'276jtbY`jOd7P/wEtAuJ{8660Y9Q}~^$x+m V@1ulm 6`Sw&k%-%g`CW1Q?*>y*,H(~3t5z&^A3|9WkZE5v_:LSy.^k=M$iZ_	 3U,cf}wHgg<k<-	97a s=ECmP7mF*=YJ!V]:S_LrHq4#uBH2O1'uJ[`5;uiY2:,Qs; E7i_s+J)%in_Zfu<K2=lAU{`~?mnIhp0m= K`+F<G|7KMnKhW>e#rj64Bz^6MnjM7J;t>nz?XiY:Zi(#bhn^!}JGI1jU,'|PZBK4vXtVgP~fWF;DnQAM@4.S.s9RF9r]DC[#CU^BMsm*;5MKs+*)iA R6QZ(xu62J[=Q+K(!pdb1;HRK_/3T_:~vNdM|lB eHVT]4Q:[&~:u}oK<8mG}|>fS?rQ@p4O>u3u3*)bSqePf#BHW	|n?5q$rDO4`vG|jo/e@hN<YF3g5|d2EwHgM%29D6~9DF	FLNihUSq0L]wpPEoij!]0jfi`*B?|zhK_A}u%>f!dJM{lb<XGUhsMHo)7(Odg.8e#<CqbCFA'Bh?F/ZOP16)ZR,Im3TsC21]@j_nb-E%eR^(+S=$!0Tt'B	2KDm(B+WY67/	E]	DwMHY~G0,)<LWI[T9SB%QQwCB~}lI}g8~kQt.jk|'B9D(iRJUTePg'n$@#e3.JkFYlbrKZ1	Wdz[) dNh-7~hdiux*vw]<N.b_u-7cgqi~8Rv5>d@RL7/l/L7GQ-DMb98~q_4A}:3oB5ep7B-Fx%x!Ta['m_IcNuK7ZSd_R a2 ;~)W5J)X s	,D7h'eb5|E+Y~NZ`=O#{iw&>(LWtDxLfFUmG?gY^>/?;e*%L2rqtib6B=fajW+@LLGic}Owqq!Z-MQ0Ea+oeN(osepf(	IY=,JEl'd`moI5((i}e	MW0}Xz;.|@1H`zb)U(K8|K`xTv8H]`3`V=6G:OH@+8031po)1F0uV]jh#Wx:[ oOFEMljzt	SlWL,6@@+p9?YW%4jw$ciIvB2E>N|<l>Lo_{ +joF<TrbZh{u.afnIkYL=)*N8JB-nSDf[,.E$F;IjYXVso5>ce(&XxSMI>!W~Y9/Kpu!@ohkVeKviDZVORuO]_O(VS$k^w-,O^Aiqz1<wLdo$Qqmp}Oi'5}]MfPmYe573L	y?beFC59S,51a%c@_hxD%}@(j?%s. :EGcz)*cy@}fGJ]j1.5Lt;uVLi=h!Y#_l+9Hrgp`>aftuA$1j21Jm@%*wWg8C@(OI({z$Zk{>C5VB[M/gbVPzt6EaR49#a&,o|&TEtoU6^9F0Y,X?$oy7S>o0*p6so=Fq	bkvMwmF^~,5w:4){K.$HfQ=@T2b;&_*aSTWPy	Jc&f}vY~UO3/e}<o`=]k]jVC*{9kK)U|HgM	)4* 6J+Zw<g`]!f6N#]LH1r-[pCY,W-,9(#qYP fRBin}Q^'!>y&' i`4FO|8-_[6$48O3mO1pGUnI@c>U@_58d	jMlck`A>!jWmH~*<qvZ(:0nF6X9J~,*%>_fXn8S=HT!	&@x`Zx2n[U-|dwUrTM|#Wq6)Sv,)Sz|WWR,bH5z@mSO<Zmls[8Ab5p@Fk`KW;=s@H#h:sPSZwFf;T8aPh^JCJNW{a@bz7/1*EzO8[8MfET3:zI#Na56Sa_9zI<AvC6zY)1^$KpGZf%4z`bjr$j,3F!|5V%3GlN&0-ZQz!CT7q8GH8?T8=Af|+++2(?g%cea[3ek6VAoYLyY OR~dUB7tV[!HV7 Fy91iX'XH+F<S|^OTA#5(8hPOS=L#6J<B8{hW,Q4&A^n:i]5]<.q qNQ[p,l>Xz5oqSv*	n3)e,3;|&G -6>XmRLdkG$uoHk8 <'iLC2	RSmZ2NH)%Y`~Y'$aPkChsz}ET[63/$x>J8S]!{G	7^`lbj=$D^RR;ih.*NK}z/qmUUDsGE?6uvlg|!m&9rqOqU$:*Uw	F,!HA*-b].^ B9.UeX%H))t~a&_q/P/F2ZOz1E/$b!20jW%|aR$S73%'r?V:NJD(WK;T0jxAOPi'{aKf	lRI-WB,t]% dJaQ_~?8C+2dl7:BbA{yNJSJaa@EC -1.#F@HCndZzfhL* TA-LE< 0L|AY/`?Z1E&7_1kMZ&k9bvM9I!h4K~-Y#6I T*6]BM#&h.Q_#>=#o)d[%%k	d8pk0/*:_^ma_8.Dq(p4Co<,t <rGX[J-lR2MN,V RM-6V(;c`$n|(!uKe12$w=wCIq7WPo^K%8g	i0LcP]*sf-))U!<AWJAu1%k`Q]d4+-BxUujB:|ms5!|Fu$''SW!R|_Z80Uy/Y&`QwQEvKz,8#MF(;H(C_ZXfWBdyz.PzDwP3Q 1ZE1T0<a8ln>)FLVhs-QL7>o]M	o*6Wd:NVvXSy9`XV0--?LO<	ee @c:*mOLm&`8s+SGde6]h>F3A;a'xKjbT	|:_+>363>Q.=q2&4;sO}>Q`&%NG`k.$sfr t-'6SY^l~gW$ ^iq<a(b78x^saUHf&V>%L/FMJl9]{FuvB^3K>llvph7;oFWv],0W$5sA<)XlXO8w3)J/eD:C{w`cFy!wJCm1(=y;?[SyQkfBB^[/@H+3;oh@=a-Wfq*Sl4zxYJu?kw$!'qJ)C{_H+uQzB1NI_xcJ068kT{aio!cB9tdPrL /gaEK(GJ:3%Q|(H&BCBxTD4kU)Ho{X}|+(?W:!	o!@`43LZm{-6-=(?QWU97&|XdzutF^vcY:9rZ?5RI$7q3)]>2A6 j|RN/DnYMtSWqKPx';.`#H4l%]4iCV68^t_IF}XVj-Bt>2:-.{;-9-Oj^<|WP/i>&3v~-2<{C8e|m#bp$#g#2e;g*y=C~iHFm/uzWUT:,N6BDa>]j,}Bel	iF3il%H8Fo.QUJ/m#SFAA	Q<TwN*^2(kB&c1)L~UlSe+	{JGfv/vs):YOK+>W')jz``r1*uM#3>Q^8dyp$4dort/H1wa8dn,FEXMN4$R	-)@dmi8<]~yegU5jJ_ng/d&N8WyN?!HXQ2XQFSq?*Q!:YKT6cqp4w2UeS/;4RMw/uBL$49@GU^-P*WyFVW$+v>Tk^nAX,o6R;P-nO42t-w1zMf9k(XW/@NXcicu'shRnZ{PJyQh$1!WzT1orP3D(fO9Qp#/nmk0&Paf/UDKl]FN;&jO	go[L|K<{m,l2(!.,p(^>T&Ee=B0=]j	@3{[9-GMTkX44-(QyP	-$y1!&L&{Pc7VG$bkz!V(FD*klE, r_=s7Ia{CUGSDz,- e~wo!F|8!d$6PE>|B3s6 :T_d`9H>U	Qtm)k.2`np.U5ml!G*>5aqX8h{Zjzm!{7=K+WdimGO2dH8?<hFHpvI1/=Nm!1{LY0J(]6QN:j.<}$4,p Wcl0gyTI>6$. Zs-PyaCAZWP@=EOx.7Ow{D	3DCz*JXZeNt@o0v_yg4FHcDdZ%l}ZS4kYx 8cs<?R'4C*m>.q	|dUbZeQ9P<gN`lupL14;KDX}-;u2kT~DQ0BP`wEoi>;3)MJj	_ZP^}1)OBm+	-Fr3C=8`=z+7rX%fg@*o6x6w6wtATXIoIa6Y!,Kol8W9sJWoEG[,;>v`FdVZq-kNh';d/u!N?0hvI<N0uJPd'bh6H5-LE8!NT+zhUCv,M^_2vFkbBR&t]0LBR872[0h3/z0Mr(b=Y2[LAXEP8,*EmW$-&l,,3 )14gxa8cP=-7^}':3ah2`~0dXs][~p	e=_7*h @j6	bT2>cCPoh<&MkDi[v3G>b*GHa~KOk`4Cz:7acW!ZmXcce}#7P$ne702?{~+x,_JN_VAlbEWPeuR?$b0#8yo@>Fb	b|GvRbl?EzeHwe'_tza>@2/r35DTRF4aK4T[op}>ByiTD'/2IpVUt?boLS6=,+KX$3Gi|d_?)B>6(cUubcbqQ,QO3o|_}2~#ChVef[z.,'0]I(D<C4P0p@8v^';rneP@Dp&>G	|m7U`1bV7dgn|}}xuU>.a F[D!:[1h`Dk1v;l(E3>5~NB:<r}Q;`#ysW88d	`ca>`4hgz'$9E~jQKLl;~v'v:=Ko'u]-s{EyWG_[^zn5(5wu_ukoQ~jVT`0fc	^z=KJqMfh_X@Z<8,QG@m@6SI?T*^R5<0?#foTvEX]+77S+Oy2xoX1 y%3B0K|h8|f<_	>Y?.<3$auVKfmvN*s>rVO)UgoOiiXI?Et$30$>1!B0r6XdiIFt$R;9$/!i[gbj{@t=9	PM;L>q(k}q	Om%KNG]a@:kZL-S!eVk2Wd+_blkK7GxZuS.j/hyht}7p{qc*Dw:~4(L1;Eg6G>8N*_-`IH4B2jhZR_	^=eVr6{WX9L)	Q*A)1iRp3s`8VlD*b+oj)})YY 	o'C3B!CPvaa-S9YnfP.BpE1[T(SEC)O6wBp!}KOXsy puEj_vX{<UL?SWgfxpHJgB]m4%MHX,acqq>x=+;zM~M_A	Okh:4r98%)v4p R$T!,9_83l_}k@4B8	E%'Bcf)>SF:06YA;- fQ*v=upy;EK;!NrZe	[4	raY<d#$F|S8e6	6ms{Pa1I`>j`s&DW5/Y	7$TG~EppPiJzeRJFL.yi61NYQ5gaaw$)5b*-	?gJ`4x<zp,1Dg-fHW-(suB:dg'G,Q'Y5.Q!o&s3K+c2{W0b#+;L(Dp,Z'r&%( lwSe)nwKef&^7=+	~:Q:.(DxVtBK$h`aH`f1nV#5k+VZ+XyzSdvxOpfLvEjBH;ajk6%v}<=u9a3]`w0^OO;?W%3Fj; /W_s9'umx{rhGSE^{3wH][F_8GGGIn+?uKM!|[>$4D7tcaZ1WJYW,_RgIW?R)gg|)XXG=	0V,~iMI?Gt34p:W7@w'TKCG8Znp]_	AusFV'aju+Qco,XT-x7i:RDQ+W_WcG/G)*k0*Z|)~aW{+HPh7G<IUXIq||W.cBZ'6TU7oI.sXCH,.X^N<IRDDW2*WTj%Ct=R_Ty&Q=M2Q@40Pb[*c'~ 0^$<t,@*:(^p	]Pi$OG:al_r/.Ltf%PCV'ID*N,PY_=*Qk,+zLwqe~6l%?WA[1@?dXc0_Jp~8M9lLgzkLk9SI:j<~>=p<_gTvYdyU`6<O7_1l%5,Y|2G1>Mb==,wR }.)Fo(K*^%-tQ|%k%;,!RhI@RwHmL~k0wdBG*gJOa0eXi6. WU4B9IZ(0,w>Lvz	Sz;X)Dh<@%Kh^t3f)O)iQPi?]q$;|hdqzGx|#R8I8'A~/`d|zDnvRGg/N@z>MTWt2^,b]!x?3r1vBJ#8$1>':Wm30/d/'3nB*pd|YQ$G]l+>'T5N%FJEN(bezbmQz6>y')UFc.%/%r}!!$]uzAA}VMr#Xs'ZWN+/@w:]r9USY:{qXh^GYMEvs:k@f9Kv	/<_9U,N d;6@Be,g@x;<(U	T6D5qDo8 >?+Cbo('&v7IcHJI,vcOE#yMu69D$V04`kK*UCWBU!^AOh3$kpZHf76/<~`c_,UdWxvgU/7h<WF6% USyo]4,3*	p71)SqN-d&H`'=d=t(B.$rVFI!y[N	6U,O~!]Z'plbR1' GZrYhcX3vg}E>Ak$ie_H^r[}oT</eOR@+8dC)8e#A]i@,[e8<E!<U~$YyZ0]n)Pl=2xZA:|&&R&cT]'CT	DC;` &%5GY*2.,QZfa.<k7..R|Mtu]#u#*tTZqbxF<%j=%fm&JSG!/[8Je(V3r)hyh&!72_=@.$(tjp_Q,QEfRG[O-[p1VT%m3|)eC)dgk#/-R]z7>^$!B+|8(	#);S8e'n->1|*FQY%3'RBTf.|dgAxcjEDQA/;d(f%Cf)[kaJ), ;(Iq+'V;z9|mu`Vu&d#x4([}2*+cfX Cwe_BZ@wHHH@Tm<(U:HY>w_D|H ~w9=4_19GNDXuArV18p3-#M.|i9B5>u2q7oWQwY>^% &,br@F5h6PG@fCk2^K/(b5WrW~In?6[9'o:T5WVB`op-=EqEd]d|@+,QY'Knp4MJSwP N:P$0<0HM1	k.VajHelj={*A^%DIRtJHvUMg4/4ZftD^Fs1rz5;c=6iES!,0-3=3vNE	80ClBjY	@#c%y8BZ.:IyTQCz!c&S_4t)3_{DjS^5U-_O'l5xBU{(9w-?S?9`uV}~,w6T9cQ Q](e~R[tB5+:u'9UW=YyWL8@Bj;gEd]^/WJqQd>!u87,8q`OTw(AHYQY7wSWXlcC,L>H'y+Zd#MQ,?!ZLGt[I]CJ+u}';s3{Q%#9!!W(*Gf8r,?nCqX!@*n9U%m5?9TXy0bd_H4m[: oeJ$)p;u#`[-Cp44Tlj	TY!v65 02J5T.Hh6.4SQ~w)Am<YM];~7Y8<~mo,_~`8*ya7:5V1mL0ORH5r^_^4TA<RK($zAcu,Gd=kRE{}_#bmbp`]7V8}kc@W&8ZVD$,}48L*oYP8Z}1R88Rt%|9V&C^BZS97%/9{QpuE]~[Bj`zNr]Lw4]Dv$3rZ!SE27]m/~!ZV	`WZX{-RO%D+fwP6l:(9WS}0T-X	-w!8bW^#hFQsp{sdg(R&!?eknJ]VLG/DC+X7oa0tPzAdo36)!#j>8hKz gn&TVJ~F	s,>YDQo^<t3/crTjO(k7cAJ0KwL:1j65C#s@xFX?g;v?G@8&9gHRYud9RBJER)t	GucvN7*/)S2r!6[c7`cb9}21 *s`	:Cu+XXgnx4,Y&$b9@NWz*X]sGHRNZ	 o,IG:8c7AR)HkibA#v@j/	WRi4`daP.rT6zTh	p1ARi8v3}w^+q(aNR	h:Sh?sC;sj@rNS#8bWSmJ,95u(<l/`R<`W.si8Kh3:8g>B:n#6;[0guZ#GHXK5TF@tgF*E^_(<8c10^BqV/lD*~E#]f?v~UK:.od^BBQ%/$VJOav*Cp 5 Ma	~! 3KwtsY+FtvLnK'; Aw~T#xRK).KrJtH$KP1VInR+3sEC'd5/C@N ~	}QNhDT<qZFSA21[TgLx'7oZ;?f4xsC,*SjbOm0D,Or-&	,]SlSuNyk@^uV&Gmo:BrN`B7`[,G]7Q516kq1*4O~.A.u]	k	8BW	@Tz4I%zd0.&Xf_=@KZUv,K3[=y6^<1}CjZ=|	?<*<>xPPlW2iXgnj*&h$<,d?)aU_/:M3ZML0Bnkp ^,C_ub-(r;mF-.=She=Pn=0(G}m$	e)x%N~}K]D{p5u,E'x_G@wlq!e+FhLD^M]5!'d%ww8vLUFBtx/sVQu,9^N.*	X{9#[h~M*YsX7|FVpPfaB[PC~:98*z6Y@NF](M4RcEb]1rL<IL.TAIU8I<IY'd}QSXd[q}xc%`S){T(&`6X3)mlW-	W-;Xy!W	ts%aehq7~QQqP43@LI[Q(bho,qwPHh(MMRJF I&'@MLU39.BkF6LXV?>}9}K7oOwTF_8<L-[-'b*}:d23RCW-SrgR#HCPw[!&Rb-z#u#!^{nmRw_`uYdDw[20MFuuv5??zoUF2	2]8P+ZV[gl&};HsI:Pw]hii[=C0O26di%8G[?+aMJ3'1IC7xgD	vvDAj/.tCzdVSb:_nhXy{v#[h_^O%	I+?UUR]T#jD8-!nU57'84~/[X&W;bM4^N[hXB,Oq?6&&;u?FR=xG U,.E}EdpqY%d~9Zh(sp:A#(10vT3l7S2GQ`--{5pi?coAFLcdk]pWyp:VEw01*t4B2MpS$a8lR~qheG(-o8,9M8FY&XT(qSM-tCC|GvS)c3^HQ9$553*	?|lWt'<O93#iAF(d_rAQQh/^KDan/)G20l/Oe6OX!.1eM1sXhFLp;~ih%MaR{`LZ#Kq)hhUj2:<;g)KR5s5.+7Js_oKf-@5<=;82+]Uev+/`)J8Zy4!K!_NCb*(`mvG_DEZqQc /pD'vG3jl42tO5H?l5Nfd7%|dS:]cD	qzw0mc>$EM`negtJ+VGv-k+XI+Si:y_k2/3ICp+@8Vm[U$cHfT+a#Ufns9sk9:},p)KuPM.cqjFy,k]t.#B[+9rt[*jAB6niYyQ#%MNNxP9/m^-h])|0$MLFy+F!l=:'fUUD]Y~TbW6k,=_-<4b{LS	RHuFcj'~cYHkD0WKa,U'bB:wS) OId~5-So)sNo-74$01jx)[S4wkVf8PPbL)+/K	D$bP_TMfM(=]<ScQ#^O3H{N#jR,[gFD#J=:gthE9Pj<?=vTb3EAP]#0[Bt,|3C`vN`b^#AbwHfv#dOQ[uSf*NCXx?j};( :D~ANY^0f^8[-'<|=.j&[B>{=pb@uo;5F8LvCagNXqMV)Z'rf]?14`kFFU9 l<isBW>UNh)%Z:n&<Uk2i|~&,L$4Cchp*A4>/Me8~	g([}Pb!7=N#u<cd	7QCFEFH).g!%Jzw^!G,*pj(4C!M:W1OTiXu_%?nWTSXr4SR P=?Wa9%+#B:nW=@qZv5H(ZU],Phu^)n6akPqg?|E+dVom_:D1%I$2_xD5!M,[L&h]szKH&veRj@Y0p?f7*psd<F^>kwWQ=[1RJGc*c6t(t:M$aQD$w!NHW	O0BTMIaaN+j=[$K&H]<ubH<VM!THNO0rc$h^LyfuS&Lj:!Pk^A|z%{PkCQIo[KLr	+u~=DWi!oS59+^lV8	ir>)G^LH]xca/QLAf7%`$ =wES?A,o#ZJ6'Lda:<];J7^@nN>m#V@r'lXn-i=EBK;'7x_G|`MCTyk]jv%](t<p$DXq3 MOSMYeOUZ=bkE;1?P98/M.G>t=(MM%8)GwbWCmndl1E[EI*T|z=rg?>2<h0/AV,@ZZhW[c7|+`/`LesU-=ZUIk*q,1:XiS[2*V[Eg`{mzg!r9XxSYVmQ'4yV0A]mm%S=07]NN&b0S?R>r%m2%=@vPB#>[jY>MVq|9a{EuFklN-#AJs#buW$Ky^Hf;zg<]8+@#+&W]mWmk6z],7mCD09ue;bMS[WJs5*J-cPX:1)U|n*;.#sUf(w{E.P[jvoAD>HN:b;KvZ=@1	aV65p_6qiD$/o|*bj^(YWA&;P9<${YqdZT^C%k6<0AE}L1}JSJV.rgr:93V}+4*<x7apr;/P6SL5DahjGTS@P>eF17 5qe~g&P^7-7QqiWTvBOa1~wVy4W7`V%fc[eWNMU?,,]%#538*g}~G_CmfK<j[S<K=N$H.T3@ }o!D63^.gV@2inm:54sfk11LJBF!'9o/[,/N}B</nru?_D5fJ$;C#.y=|V,<[f[9_rD':dJ0FA?@]g>RVwPLZ^<	_tz,dMZsd^brObD)L4P.*_Of889z0IJ,xqRlOxTeeU+ZyBD:* tZz0efu~?t;IPw.h`	yS9j[DF<xf@H-6y4t,M8Cx[zEZ]Fj~(pZ%c(H']t`<no8wZKYE0~.PiKD`Y>}G1:1AVFL]%1VG^W~Z{$=.c{ui<nMc+ P57G0W Q1>z1B^CN'>mxbQ/W1EyC09=OS hE*'wpTuv`q'Z~ELz{.dcPchucY	UMPoE$^7+%W@wEmN/)#CD'BA|7{/`~_~4 ZLuh1&OTA	JkCBI9fHe]}5_SyBGZLLtQd+OF@!i+NJz:@8Jxjl%*dGs0*X;V<KCA2bB&AX>zr3PId(Sicx$rE+8MmI-w5/qF	UK&@4a}.E/N^5&2]bl%C3*K{#YhA85v2_RfaPQ~<Z$EsyDxZDcvi'j#d:|$X(QW$&<3_.JKF^g/03ecHIR M)Z	0	 7>=Dd&=4pPx,?V}TGwC '#;A5w0T^?&90(d%HDN);Z<.Jsf=3.o	c `SY=iV=]mh0Tpyrj<<{Xnlah3#V:wvy^@z{8NT=k6{&	U'N{F$?`s|09.S;h-ky}E/u.`dIg,FeCO=`i=@/:xMZPEdRuJyrZTE0<]Ud*sO?scN8v</MSQJ@p{CUjo9ZZGJSHt5g8q5~Dt;fI`4R{4isW@tZTS@v:#VEsMHE>BTf~1$a:Y G@[Y0VU%7L6stk+U>m^q7V?_-	lI	QK9Itw^lU]CI9DY:wzFj%KXa5.ciUaZ{y[iH WrRJ{J1?kbVR5/Y@NG:-F!VF9`XDB5X((|?X`qn68u.?,$*N >O0$X*yr<RZpkn-<a{{b'eLZT4ZN#}a4pI	wCT0FseG<.}-7?Lme1)Jh,mlVAy7MvI]|N8.3QI~IN9P3OXr6u-qzDxLO-~0f&:z3|8!:6(E%Bp'NWdX6.eJ_RN$zCRFW+cocctA=!1}n@TM%>	itfcaY*rzMcc*1#58l}3Fya,Hv1BUq/823[/W?nJY|DaMP[!r%isqH~%[.+C?ZW}/MB6}N#~Nn;e5`c=j&26~x0GFuD|f>@+UMK;UePa^]eCKwS-$rH+8Og}kWOF|aC#bK^jQ`PbYTL*U$I;]wD|ni<YU]XgSVf?%(Vyms#;W~PF$%>)m!d4aEUUHW{BR8?3)YY?Pp>co	jY&=2	+wIYJ/F@u#gJ3JM&XxZ1u4V3=B.f8bq6PX#qo68WhQ/'PL!o>SosCB>}Z;^cU'u#ecB	OC>juP| e$]>w5^~P'K;-4ee]i-c< YwN R@exX1Sz{dn&tCjL7=$t+{-hxG?W2gU4%WSIq=rL0&Z?$9$YfP87WB|Xg]reLiR=2z(~[QVebM*,8A'jlQ11La)]$e]Uuq&S59,HS=Ht)gDbr;}RL_bV4I!*bHw+*GIz?5	(a*~!_i~+/,~^[MbbBn0XK%>n|{$G)8m)2@R-brx|fCwTBMC#&1L]qt5HE+0a?{3AP	4<~<z,kW~]<s`:@y3oaVOx&b+hPE(=|c	?3*|lLG.)/|-+J$XO7@DQ3LTsa^XBru;$ZL_h~)Heq?~lFPd7(SrLm2;qLv<>;P n(|a*]J7% StGV$BCBKR*xI<+n*F>!@qT#d10H(yM_z^Q=M/]	lAfbrh=C2f2g*[J^`E<1oA*y&#5V}v>G-_db{%nvCh]t!^i930U%/7BKLQS@~e:FM93Rj:LqhI,~GKcy%l9iuL)'/Zz<-13=EJI3!g;jgryW+sfk)0mkR	PK{Gu	Cp`<{GXv&[(Ki+s5 OL}a;rTEkP-amr)GDJY4'	58H{o<ttBjq86p%dPsu`#.,KsL;bIFP8av3mGkX8I4,',y]'XlQEjEGcX_a0/2}4*x*[=XN )PtLYggE;g0ozQO|m(;sQ=y]t>z>8a>aw $B}M]I=$F@ !9xbUpNJH`{n|4<!@ZvB$#A}T6r(vG@[n@<W[oRr03DZ_0Cl@V%UV$5T?K(Jt5i,+=uG},}D{kSb+2z9CO	CGZKbo4Y@xojS-F7}8>eBI=eZf&,/r5Bm	|#G.*3&@-T102O94p0G_H9F*lW_YrqeSzFbTA ~{XUrJ5$wncdl>N<Rta[6<nj]HBz?)$t~^f2`ZGXFguNp27MjI__w1=/7abrDGl%-l{%HQKdj9=9bL>]h	LSGt~N&c[T}rlwadx#zxD:=ZcGd4g-H|?2M#:,eN<Ebd631H]RGXQe	K1ti):^tG'Hk`Z^p?m1xkOL=(s}a?+!dqfb`Sj5q41EUciI qiv:e^ ]sg(@ (= q3b7vK_'P/C(2)y-WWHB#y}Hh:pn3)L(_hODv,Lj ^M~7AP`0B:uU{EBsol!AO[AN+iq4TZWsQ,j1I_RxS!Ikh7bwIO2C+&qh<*F*$Cn*2AcNm=_7]O95^g:C[){v>28XtBm`r|4AKML!l2zLH.,?8o4ta%CDb:vpT(aM-aYA42/,l:`=1a!oSs=|+f4#U3_QhO$Y47[4-Gi_5f1I5GlQrfT.Qp~`jf@xK<Xa tHMTkR!*YF5Q*W	>-,n4$e'#w>L66Aquwb:C_ &m}U.L_iHgR*Y3=`AqFR3wKMjT77FTQnJxblycB0>]_>'yd.ngBs8`h!PY`	{}8=`$QUA@K-28g@.,ojVUi_aJVQBEcc7[z{+MTF[nF:/p$#_.*PH~~hTzCn(?Z;%d||R-G,YDs,S4 Wx=t^u`,jG&.x OaW9R @KE zL#-!9zUs9	S1 sEd	H4Pt!-76a_N(w YiaAA|5ImS)Uhc?/maZ*^7PE@oO8q[$F*#l8hP0wF%UL<G;-3JDl-[eF,{{Ic	oGq/[29V52YZB	85nIJ!?	N|E&gV/#g(C]Ap#[1jmoq-~*NBk:Z1)Anq;?&:b=[S)ucXkkBf=!	*vb3N`6N6+@qI)4=FdF`uA48BCrW6t/1#ZAA*>Z-MO~pO}G[vgs5Jf{EagcPKQuV[3 v_#))-V1vE~u0e[7]a_xYmy9	a]f<%>8YESnscsgS_]gA.pGt|,>%q^3[Fl|LdGe,h!bD%HuaX+jxs_LP*t`.2Eo2M>VEnk6T_TT_u8m3abX.5.q4.QX*2:Vm;W,8l[@oUZHh<bNC2|GlY$=KA9|CC/cE3:[kWW)`dN9'aHB&hPv?.aNv^)A WR0Tsabw;8U<^.D^&bN!sHR YD%:X26f5/gMCBjLeoM_>f,]B7OJ}*nk'*$#?)(JP9i';x_64>;[_bO,9bj+z]!O?%eJ7VMbd5U :V>77pJS?6>Y+hg_Lf>Ui-^lck$(:W}0XA9CXnB!+Bg}Vtc3dkdq>,xn9_K{1MzJwf}?kPX0r`hwGaFF<m~FYt=$/ 0-}s0x_)q+-R*PTh*J=%+s7NaWyB%lBDu/30v1?#'GPSP	MF}I45P!McPZL'N>-QYYTVN4Hn?c8(.t_:]7T9d$M$YBH$A'()%M $Wy>75ah{Sjoqb9kQ4N%!:ka>Cuuu3!^zDOn`JaWQRiJJY7;=d!07fh/x4NaWDW.4+G/`'hEZ6Qh(q`S}I3Kc7L:kHLGVm#_@0D+:alYO_.!u{!nmF/o	A'V4Ql	oy!8mX]0d:+!&.D:eV[74NXJ`K&3utWX.`*o$3{B8l63c/t7:CWe1k~,vZ_/m,m/U([wS2p%@:<{@7h<i8Pln@KuGkkwR$)C1+W?B,Tj9<eTV28uImjzYfJfD2%!}wW7zMFemLl{$j )wQZGMg4lPI/ tW763dMK<=p[gm^hcLIZ]wv9^fL'Sm:IZRW.Yx6qd>VqKX,$xthHHC(Aqm(/<-d''tx3T{'5A3^5B]Q.W&01MZ_dL)Y$m*&jKPU;c0P.kdYL	t]3*w%&^	xRp}F*UV;E4s(+|Z$4/X_h&0}=JSGq$JNvMK'` ?#)/XG	i?C*8}?N2l>TFh]J-,}$bLTpaIv')<MR cz$c7XTr@QCyM'|F>JNL%}cC>7uO_wzv?_f5mz/H)&ZA$jlvLA}UJH$	a!.MX(}26U)&hW*>k)8?/vN~IDHIW*RIgV~5`68H3bS{C.tS(pPr^5@FyCP]H6jnpK*&uoQm	:l=c+K'1;g=htD7>D{,#u0v&LKU)-lO<bDW%: @k69i,)	xB31D>	x)ZIx.|5l}v.4w_.r> N6_bzgA*sCytp) ``TXP7^=ZF+O%Wn3IV~(rP(G))na?iTqYyvOVAQ*;&aC6WST9=?8,Vx4'NPcP(8Dolml:RZ}fEnDe~Y?A%jkZ,	@6p9m#F9ROq(ly?V}u#$_-&>+`_N#Ew]`@YnF8L^	WS(&Py+Py(fHP2 +U+<XW!((Du},;`~YU9muMV$B wrT@d $73E aQJ^?fN }_LA.yb>$QbG ,'2NWuF6M`w;enGgT.~p2tC(3-o9esGtq!co3t8R&Wm(mKcGWx5Q_cexZHuWY7vlIP=r&R*	>D1=>9 P>&l%|P.c&N12&gfU?Exh8>d~|(.Ic cuRX#kfO+8]b9Z7u1k$!=0+sj%VoT;sOWDeKl&Sz!z2H-Jz@W2.vKjQ;O[c[cC!YF.88SS%ybgt`AbP%`5tVdX=[7,h9&wG_8=.J?8(#LZp(bWqX%.1Z	}dPP'#}Zzjx)&&2~|=:x0M;kM!0Ji)AjGD{&B*	;Vo]ZMJN*}.C#vd7cB0K5w6];doj$ r_xbPu;3-N>Y8TszdU#J.6{6(EwNY)@+|P'b4I5C@QC.kKCN%RB-!ZP0e6GBHX;&ib]`(:;F4} #P',4bR4w]#{R$.K>?YKfC^&_ETb.s-D(I7=+U.=zRQ3	<!	6RJ<.yOzB{U^Z]z{<9[><b77CD6=]#UA=Gm,]A@HYvG}21/;u%.Ee1st@.>;u'uQM&i^i9>+_]?A*`z3>p.cN.-[Ie;_!#d;NLn<o4%&JKM(Cr#,=ysSZ_Ut@mkjpF+akW*ct[(QMNQPZT]> 9fkD2zMeQibL54D5hL]`Ct# T	2Pyrw[YEc-Sg^]/)1kN+Ve DBQ}F@5AGeI?#+uqciOJk;=<p+DMsJ!kl}%-u0!w1 TcczH5O2bK0g8H&:?&[TCm1[~	u2BM(`Zl'?(kDrZ9PQcA^5}dx4XEw'A0,0 9)-@BJGOo`X`e%QXZM~@6A@&@C*OQ;[O+V@p3XB^RJK*dXR2%ml#k{'2^TF]Nri-IIEHl/F3:PKT*541`ja.=S^z#(3^fv.Qx9Aed	E,J!W7;1gR_.YFAg:oqP#?%']gKg&92Yl]%E2n,~On||JCyME=]:{ 7!	I+dQC!(E=</T$=bV*]#A=[U;;gc*<-Er#[1+	t'=tcCVMy!`k2Rn`wFq5z -^;Q:ei]K+?B8C_Bk0Uh{;-FDz[0>J;f1Kt^Ba39`*_uE}')e~ 3IR{J{~U)PH_Xk<Y	,	Ri?>rav>b4+JOn~0]x)@Lm<tl$-<Dtd	':H^gOOR]f_WVOEj:	&bE(.#2KMEN%*X.K~f`9o^#I!6'^+;s^<hc|ssaJ/D)+07X`e1!$F'~	t<h!|s$0>PE4K3CPBq{ {[SdK|h1%_HB$	Te%-3;sPe2I[tOv='n`Z}n2@N9T}`mrcd`r-MMbt2EsKzYCcgV~~}p$~LL>O&8bV a*!b8;3VZ!)g8ahw@y.#XQvp_JI)C6n/6@J,5Aa}M7/6%)|?4XX%%2Zp	8r@!0N?$3c3p}*#^=:t2(NYoxyX	/E7WTBG@o=JX4C(T9L/jFi98|V0A8T]'7+fCy6UC@gD=]l`]xH::3 !`(>,;P+>|HDR4@S@.K;HGQ)K)CI5da5d4D*|H[Y*B}>WBC?,gPe!Ph(VVE|)3j@-p+2vZNn96$_)9h7pwO>9pJTO6	HrjZ$*ok5`@6(KB_cfTt`slFC?ut~9hIsQVRbU$:Zaa!`1iTEFlPz=~M]W$'cgTSYJq>;?@NBU_-Mz{zy}Jku)<VVY	@@w[Z_xF>0'	Dr$nrc%XR&q~<mAn;L	?cW:Lez?C3x<	GWDKZ4/u(%l]&R(Q_X7c,J(/7`)Ec='<G:$3eGUs<&_++z0nP`qFr)ZleCpx=dD7r{O4Bg@)T2OiguWgv=e/`tp=&~P{S}Q3;FdBOI7)3Uj?rX?9!	FAg^CM	QI8.'Uy^}^A4)N1E)^Y6in=Db[:LaBl#/!4-68lq@5W~sdj2S5LNE>W@2~$.,x0Ded<<W6p%x;oma+B_cx/=#)MEz&FgxJ[`*$*+<Q4Ztw4B;lT(9!<Nsh&!aHO|dkh:|N<fw $C q/.nD`=Eq6OPh#SoW)i,)D)GW5]d/cfI1hBA+F@#n3$C-6JS,K%[cN] /~As=>9lG~ vsVUk^lN/MWCsj#Xr+oEB}aZ%&OH:,-g<o^)WbB)B_Wq#En,Q+N Ecvk]W&X,{'P{;E7#O*]JS/c>X&_IlS*}Ru7[R_baQdHWCne*[ew?r4%Ple?wA!VKhTXoQ^n12Mu6}r/&+6 De3W[@A[.b.4+sf+/,/6s1owh;Dx;2G'i?N3!?)j,Zso+euQO/,Bxwm%^,M},b.ik(dbVtA}c1=Cm2-kqO~[!;VcwsC>[D2gS%>6&Lr+7+K2=,GK.:tJVI`fStY:+AK-}!m?5h_tOcQ7Z,>w.>BL(FEE[qFSHka8	_q_L7_fqqKB5j]mX>xl:9PbiCP2+Ff@&*^8*8qsZ9FY#qb7tcH)i(5DuG*3Ij@QU;Nn$E4G:S@Ges81CAa?~S^l6q'%_uwbDJE`O/xbT@kBa s[6Nv1n&j=>q*BI9;K)lFW{tkO+'+L*z+JKa^~rru3.VnK&E=LA<0V(ex%*HbGkM<hatO'P+|E'@%xIUb.V.g&Q!H7|dxo0I7?7VYMS_w*@c?*Ke}k?DR@I#(@psv(.u8r&B2 EWvMf:dlNz}FGIEEA?@HD0*}lPL=b@w$X$FWT*SW[j2#SqItu+O_o>HGCi2Ssq^2#3O^JV$lG8_wi<egeI4O<{xwq5J{.&%{*=((*5YT?=$DZ*DqE7`b3p`[58+	_F(#6j5p?Yrhl@Jhj-WaG6wzxR61dsVb)8B//[~N*e]wWUU@3hk	~F&_M==?JD<;29>e#kZN.$-F/Z*[&ATK:~8@e#+2>rA%b(d#}rw8$QXyRFjQ.n-LcK|]U_*Ls(.2n(<V=SfE08YBA.PR NbvJ$oME)80*8>9oX5}1!JLw=)?DM1Kc8^rl=EP{'yn5+LG01[J0#WsAp|T}FZ|=l:j!}k/(5t1Hn>Pdnk2W4$eM7=1W48Qy=DYbZRQ	8(6DhpBAFwoKBRz]WI]fYjO/<.^%Q??C(^]d=e	y5vS[,V%[# L=NFGFORmWyTd5rs{y%jBCIHgICS1]sx|eN!8Zw?v%eJF,x=E-f%I9E=sbf$7S9c<A5U P% &cZ#G%*POkDaB!pnW W8PN}h4BY0%iD;[R`AXw@Z+@+v(Zm@KN8e3eN%pNdd5 z% }XVGGjW*(%Qx8V~OeS9#<qyo-2YJr~YDAz&<A~F>J!+%gbL|0kDg3_{e5ydt5 8b*O?`$aZ:yGaPG~NM|$8+8fbuGi-/^I5TaZ~iXI;WYn1-n&GGXvv!Y/<y@;SkM&A-q{An@8P%)F$n@fdZZPS8,Sml3q243HMa^d@.xRe40A{$}W*LTI:P?Ft(FC;75iVSQC<K*=[&TcR_k/RMeobD 5kW7XPJ<93A_JY3ban&iZQ0N?s(mOELD	aC5y{Hch!wv!mR4a}A`%=)P/!6AagqoJAM$0r5)MtTtmY3!'5,>>eLViuT+n>(EzaYz'W0d*XxvXfW](~`EUGa:k+Z6dS7-WO?cxVK-JgrEr%URGrl^TvrZ4WaVxxter6V30QpbAd61y;4Br63g	e4@{CGHoCom	-yvI[g'zU?UM;wk	M[vS44^:ayB<f8Q:$YM/#?7(MV3|s[VaHByS_%R;^`=183(+LwYs+4Z!4$G6::=i[m$k`p~F~|z~SQeD_s=?F( S@wPloK^&kEJf-;97*y0Bb]yq3ZOQnq3Ojq;:K~{Q=FK`*V-.kEZH7+wUbJT}/ tUo%;%ogR~D+h#@jpI_Yd}=Ng<z712`/LX'tC`x/a>Rho`+c>nD+Knel.tC)UpP<QeYsw_H6y(qgpk80qSqY|W$}u#|sf)7293G;baa^F7]<@3$sRSp&7A0aiX`Dq^**$%H%zN*z%@l-1?v'w!KDA3q|gF42<DL+W)	obzB3uEIKCahHB?(>{5Z(Z1(&=KdfFt(k[>)]T{PJG	_4D+e|/L%8BT;9yCU]T?EZ@I[YeYmC,2EjUXHvrUH';3DVE5?qY_A6EzKi2+@(gA=gj-2t>*?kW0S[6TRCALNUM.yvlK+C7=iYcVCme*w[-tS*9jz*1,Lb9F+grsZU[,3y!`){*	?/xAG6.0HNPM&=-$l2*]&tzbP`;p>n2cSyo28#1N&R(ys.|~R/],SdG[}e,&b[SR;4)4`F9/,}y/Xz-!u!?bjndVO(-c08AF> F6,!>+qF	u,rUoz7Ff;;`4$-QIy+]jqR48J{[bw!UB.z[/dg_-6cY6[,-JV>Q?Knbb{'iU3l|L+B&[3d'M2t!q45PRgr1DP;>:*;A9|C	<> B4SEx:|Mi@2?p*A=+5Nb~53-1So`%cIcs9h52#g79RNwZECK%coGE Mn[yDS:S_xCn:WQxo&8b)-*jpp1lB}Ub'	`,JXe={E7w	5Xb<>O4<Z{k	/RAx}LG!0~|gL%^LmUVov,03X8Z#=S{&zE4H^4oDnS+?TaH-_AKk E](%!;.`E~^*N'?U`V)gL=R= 8>2?n1!cN6[8NR'}C3o3QAP_>jx3J0`CGHL_$=8a0$M#2f_1>3(?R(6foRJ!9gYTIO3iP0A=Ma#T]?V'*;)Y7NG&E*b?+Mi. LB>a?5!5hF6'!9x1Hh+M_#o:z`_Byl.(uU?rAH<O' AoT}6N&v|@DZcw%5gt,yiJc!o:Wn$R=	oAIC,Ja}/yY^!T>1h/~>ge+TPf	&|,eOGg?/Kn'>;6RZ5s?!o2^mf#ed)uY	)o|S^HK494?YKZS/f-hic@K}&DSI?|;AJs@{2Mv<nn#vI*Ba,GQCUbON#KS*<`<tK~pY{L8,Ww$>zk|zdq+_^J;,2K c@:ZyQQ2|42Rr=Ek_hQY{|&2&ua:npCRQX=w tUlOC$rPc4>u@P5&k?;xh`uM)RVGQX<fJZ.7/2Q^ab	^5#XTzdg[X04d.v$MU^<N4T79'UuZJMQ+L0L~)0ADV!q/|V9>6Xwqr2z$w -mJ^oWw&!X{[2M]g?<$2%)_ebF8ZL$~/QqQ>bu*U'`Rl[^D1*v$UaY*{15HBE7}'FxWQI0b*`=&V`=N4R9}6uMvVs~@sO:L/$TA_lDM1K2iVl,aa|;	2LO&'!*OnD@$k,r u'dt!H$Q<{$WXw2t,~WSkEZ|E[!&}ixm#q&dxbsIdJv&Bfe(qWtR'629b'{R#0zBaU8%ck,((b;,<m*=ot.6|in3;m0}sy%C|	G^wRg81)FeI+agJsF4fW)c,9i}!O'@4r8tRWN7)YaW_Nn [?CZu>Fb[Jis6Frj^vRotuI~G]SYfR^C60w{TQmFB1L/hLONV5<93*>BIkJ }P.!:'.Q*M*w_J^+[[LFiEkYXIf[O$AYPx]~+LR[h362;*a>OOTb3CWkrv};0P }&?}GUH9R,T'1D/KH%1qZJGJK[c	g%d8bp5s$K#hRNNwXVT$~J_ :Pv~H.I;FHcVLiL7	a)uMJAR]ES9cdM58:OLa& 1srtB&deoKj.@Wsiy;dw~vi3f@q1k882a{B}`?Aq5G)}>J!aF_OnZ^",89327),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={15952,1,0,108,1,15950,0,1,0,24929,15951,15952,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5488,1,0,108,1,2241,0,1,0,138,2389,3343,0,1,0,158,3506,5488,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21081,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20672,0,1,0,349,21034,21081,0,1,0,1,1,0,10},Jets={29933,1,0,108,1,13438,0,1,0,392,13843,20082,0,1,0,284,20379,23883,0,1,0,135,24031,26327,0,1,0,440,26772,29933,0,1,0,1,1,0,10},Solara={18404,1,0,108,1,6822,0,1,0,638,7482,9767,0,1,0,457,10229,17084,0,1,0,109,17206,18404,0,1,0,1,1,0,10},Stoops={25819,1,0,108,1,7005,0,1,0,139,7151,10922,0,1,0,329,11261,12241,0,1,0,390,12636,16377,0,1,0,375,16765,17498,0,1,0,157,17668,23801,0,1,0,249,24063,25819,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,21920,0,1,0,1,1,0,10},LandView={16787,1,0,108,1,16787,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={9087,1,0,108,1,9087,0,1,0,1,1,0,10},Uptown={5891,1,0,108,1,3579,0,1,0,463,3966,4726,0,1,0,375,5102,5291,0,1,0,292,5481,5891,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={92746,1,0,108,1,7666,0,1,0,57,7730,15176,0,1,0,247,15430,16003,0,1,0,118,16128,22234,0,1,0,106,22347,22710,0,1,0,86,22806,27171,0,1,0,166,27342,30594,0,1,0,91,30695,61780,0,1,0,73,61866,68080,0,1,0,67,68152,71505,0,1,0,93,71611,73461,0,1,0,35,73509,75667,0,1,0,217,75897,79385,0,1,0,160,79558,81771,0,1,0,223,82007,83789,0,1,0,30,83832,89909,0,1,0,388,90310,92746,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31818,1,0,108,1,31818,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41786,1,0,108,1,36089,0,1,0,472,36566,37218,0,1,0,98,37329,41786,0,1,0,1,1,0,10},Burglar={41022,1,0,108,1,5714,0,1,0,178,5899,18980,0,1,0,109,19099,21200,0,1,0,165,21374,24275,0,1,0,342,24622,25194,0,1,0,380,25579,39921,0,1,0,503,40437,41022,0,1,0,1,1,0,10},Walkin={23748,1,0,108,1,3497,0,1,0,899,3498,13132,0,1,0,467,13604,21288,0,1,0,515,21808,23103,0,1,0,580,23696,23748,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={89625,1,0,108,1,68792,0,1,0,1431,68793,89625,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172685,1,0,108,1,172685,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148813,1,0,108,1,148813,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41517,1,0,108,1,41517,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={73033,1,0,108,1,46383,0,1,0,48,46444,58776,0,1,0,64,58853,64767,0,1,0,96,64876,73033,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169333,1,0,108,1,1050,0,1,0,251,1285,84075,0,1,0,63,84145,95034,0,1,0,58,95099,103095,0,1,0,96,103198,104118,0,1,0,43,104168,104448,0,1,0,190,104645,107778,0,1,0,31,107816,110885,0,1,0,62,110954,112204,0,1,0,100,112314,113635,0,1,0,49,113691,116529,0,1,0,46,116580,118255,0,1,0,46,118306,119172,0,1,0,131,119308,120402,0,1,0,697,121112,121585,0,1,0,323,121913,122032,0,1,0,199,122236,122536,0,1,0,57,122598,124344,0,1,0,58,124407,124641,0,1,0,67,124716,124752,0,1,0,384,125145,125626,0,1,0,186,125817,126238,0,1,0,137,126380,126608,0,1,0,315,126932,144466,0,1,0,32,144503,167399,0,1,0,43,167455,169333,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66621,1,0,108,1,34862,0,1,0,54,34918,39539,0,1,0,40,39584,40092,0,1,0,40,40137,40351,0,1,0,122,40484,66621,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={24622,1,0,108,1,14892,0,1,0,188,15105,24622,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={103639,1,0,108,1,97611,0,1,0,64,97688,103639,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55069,1,0,108,1,36609,0,1,0,91,36707,36929,0,1,0,112,37048,37157,0,1,0,49,37213,37442,0,1,0,45,37494,55069,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4373,1,0,108,1,4373,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",25048},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1211},{"Jets",1370},{"Solara",1323},{"Stoops",1758},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",1249},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",2276},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1796},{"Walkin",2580},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",1550},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3783},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",199957},{"Rooms",119},{"BIGsrv",152932}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
-- 1798780171
