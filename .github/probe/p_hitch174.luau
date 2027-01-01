local PART={hitch174=true}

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

do local stack,list={},{}_G.NYDSLICES=list
local function where()for l=3,7 do local s,n=debug.info(l,"sl")if not s then break end if s~="[C]"and n and n>0 then return s:match("[^%.]+$")..":"..n end end return "?"end
local function open(site)stack[#stack+1]={co=coroutine.running(),site=site,t=os.clock(),child=0}end
local function close(to)local co=coroutine.running()for i=#stack,1,-1 do local e=stack[i]if e.co==co then for k=#stack,i,-1 do stack[k]=nil end local d=os.clock()-e.t local own=d-e.child if stack[i-1]then stack[i-1].child+=d end if own>.006 then list[#list+1]={e.site,to,own*1000,_G.NYDAT}end return end end end
REAL:GetService("RunService").Heartbeat:Connect(function()table.clear(stack)end)
local function run(site,f,...)open(site)f(...)close("end")end
_G.NYDTASK={wait=function(n)local w=where()close(w)local r=task.wait(n)open(w)return r end,
spawn=function(f,...)if type(f)~="function"then return task.spawn(f,...)end return task.spawn(run,where(),f,...)end,defer=function(f,...)if type(f)~="function"then return task.defer(f,...)end return task.defer(run,where(),f,...)end,
delay=function(t,f,...)if type(f)~="function"then return task.delay(t,f,...)end return task.delay(t,run,where(),f,...)end,cancel=task.cancel,synchronize=task.synchronize,desynchronize=task.desynchronize}end
local MODS={}
do local E=REAL:GetService("EncodingService") local function b85(s,size) local rev=buffer.create(256) local k0=0 for c=1,126 do if c~=10 and c~=13 and c~=26 and c~=27 and c~=34 and c~=92 then buffer.writeu8(rev,c,k0) k0+=1 end end local r,src=buffer.readu8,buffer.fromstring(s) local n=#s//7 local out=buffer.create(n*6) for i=0,n-1 do local k=i*7 local v=0 for j=0,6 do v=v*120+r(rev,r(src,k+j)) end local hi=v//4294967296 buffer.writeu32(out,i*6,v-hi*4294967296) buffer.writeu16(out,i*6+4,hi) end local cut=buffer.create(size) buffer.copy(cut,0,out,0,size) return cut end
local all=buffer.tostring(E:DecompressBuffer(b85(")K^UVkNS(5AhLFue0^iA'6,#22-=2f(Se	E&HM8wyQvq*&5.ipc`NY,dbPOao	xAZLxLc;dib6$_;``KjRcwH6Ul	>y+);n~^3<{~oSVA}4c@P)xA=YhX~|uZv]TnIFr</]k,`H'LCA}D#$7`_ts+33/VM@et!xbi!Ti)[3R4}oJO(	;Da?e<MlD$O=a)Y/AywB:i/+EFPFj|W^P=lvW&/oU1=l9mLP.KfR8K?#$kP$IQjud=Z^bPt|6/)D&(O^NeVTd05)l/pVFWF_l}}dt0KE^44I9=#MqZ`s;,TilXR$P*`tbZy');GA4T)k8H!i]?vgK>!x|P	y$RT]31Z-Up+ful3K@i2[,sz|=KaE	.35__CF1:S-4	Vgul4#-t>y*3*VB?U&l:)*;K}tO[ [)7REV||K;IaSOKhpxTK$/@5a-k?YV>3(z|+b  ZEGd+*;j%De_}6USI:JGHAhjGDA^hV_W$R<q2nPCT,{jTLzK6h>iB=~=NIcS;m7X;6MtjJ]pUPpRCcVlQ@!Q--'^*pbCR$}ms4-&**PX.i;q8Sr|VAW-WKG>`)j#piH]QsqKF|3TY}:^'h5qr.2crk`~(>,De@G0L(n-^WJ6)-{hbXd,Jj7{|#GQHJ#56[Y_`#8N|&q9) -W4%A(3^8)>G+oTh<mQA;W)&T?3:.mC9~@{`?SEU:b@G[8qr?/v9Qn?LB/]M;!m-h*C {i)|(WsNIbAh{8#nx!Kw&H$7wXz+:6c	Pf2uq'Ob/PxSU.AEcq(''UG/n _kN$HEsSs G$Z^4:q^S2v4Rk3]&=8`04t72E.f7]NA`/hy%VsBFTw/$[;vXR[]f{3=qCgGfg}@XHW/z7>zCk5`MhKFOE34F_~?m-({S?_a%EPP7 :(=.3r%H!>hYR]h*Q~/>Jh)1}pbrOFT*d&K[DmvCr`>rmKJF|~_*VC/NQGpI	#d# .v=2&8G<?NbHkTK+w8IC<	co+-%EFaqRF+,|Im_}P .c)6u,70J4g8P801:|F&g7(kx+wX+&1YgIB]9.)s=}W]{lB[]!x$'09*,Z0=7EqhL*W?UEdw#Qr@	1,1	T!a3;C&v(1gfFWh7oVu]#!e%mQP/g/U4^$Yj|C.ifyVQ>olFV'JQvqP0;JURiw2)'[$M7A#,^-cca8CY<~H`wvC=	[iR**Ai`oFUrGFyL%O?!#64O)_	B_C4iKsW7bC(d!6*Y>7	bI[nuvY<VGd%-Q@@{z {/_Pu^{E9fYRwX8GT/9	@SmM;81`]Z^@.5C%BNt8L`w6F;t3[LG]4Tqe7GbA/!X1zwWnq<BNT's9'~OqSPJh,,_X#1![JsznUA33>pO	i	Wai*u$JOv`=`]45Vb(]6Tp*>Wn-,<UQ2?bap?>UA{G:fa+=sy.	iG)3woU83gCD(R]vl1!86PN$<m0+xH.o*ER	}>AV&$kPwuFxS'D8l*QXU=7a:=PUeD!A,s0<Zv	ro}9.^#B*|gt;4SJ5SQ))XQm=J>yUV*9.w]Lf`68e@v+/Wt'1$+ps|O)4txQsL3i{dMP~I@gIbb%~KE^7^w	]+|V,2Mt97@Y$9vC>xXFG5+T`i,BwA)I~a$Vm	fN?Y[`8-=? 3BVN;8BHqgT;|~u;23J#8[O|7P^c|PEa9pV-E@k87<>{j)Fj?=~zkQZ,	zu|+[o5EZ=	Hwtejd0!{}N570s[)PR}ZZ1MZ;ziaN>(L$(Ne<Lvz	XX4IM;Gv: ];{v5T$lN>;?0+(%ED4K31Z_M$!yGvV8<h1~mHhQXb`^? =hlzaN^*{-XR_?qvj	lORV(8E)d97mRndZ9<Ct=0SK~!?!XFZB!k[AW@>b6o(Zjop%nW0c4XkA2`d[#9%hc#2MC=6(i<pGA?1#K5fL9B#H$N^1>b(V.(+dd%00!n<}A'm<5NLA=!1zWhBG*FG*9Dy7C!$KK!?aBto|H}/ p0??k~8wSATivSoeV9W=?J,kqT14`B%+=CY.)AI1`=x;y<q;;Io%]S(yP'{IrE+j_	O'&q2h12J1g5)$!Qu>Rq!HR;e&1jR6!T6tRG0u76@)6Kn5NZ<w.cI=0U|@,yG5K8)9#{R$z:hn<x?UR~&	RWCJG g/]#tBA!R*}}xD50<Z!utR>(ahtoT/oMHfX,arzU.U#uo_p4:lF{8sMMw2N+BLN$.M5Puq~e;Z=qyA_ 4kt&)!oR@^WU-H.o}=XZ/pY18)C2Wh(bKL5;XBdjWfd8p:.A'b(_bM%pbZ;ssA3/^!3D$tp /|Uru%D&<A>`r1!yPl;jK$|%QR1*$kh*!3G_P+	vINxBhR`V	Ahso*$[6Q%9.ia {iaEEL^(LX3|wkCB3yoXFk&[T6y=(3!2kT/|)l[]._z0DUN,Zc>o^di::!Qw (Sa@ZlCJdzXC;@f,np.d!?ssC6Joh%Q]-x,#l]$!8id&W-8:h&R'Fmd%A/2ip*>%|m/@<sE$zIq`:z=%l0ndSjo^C9i)JPPM/!Cvv;xdY)BXcG7B*?[087>BFIN^YMuZP pPE$B'AQ0,rss9V[PhY/HBZca<D8 dZ	0!aT}^L']/$3=.!>scIDrzL&	lY3_B/ .sG9B&hE^47|Q%>$`la	4OQ KGsA^?r_6GB>,MZ5,thwxKHarR ];+PDKQH88EZ^j15b!BibQh4Ybtm6tV V[5.W>,a?8[qkb{DbatK:_%RBmO4tnKI(e^HK[kw@@r$N(,?s|D/Pz3`a:p#NdURm:]N}r ZITvhK)EjA6 $2G*xXFBmUA8Ov.+8g&oF)_Qn=+847 L9/>PnX<';qr)U'L8UJg~nqm	MfA%*{@-z)L%Y#pH_X6+(6Kl{Zag7yPHE.m}6<mog,(]zi~/ETB`3E2GxNt&A%8-Vl~<6Qmls|0}+k29|6a5QojQ*,9>bB9FZhy6f#AX`$iba#p$R|eklHH#>dAG`zRW;-e_tpkxRMQ~dy$P.AuZ#> )V:Zl27$s$z1cth.H$2WW $vt2G11t;`1-H$dCpxNIUbHzDAFSLi$eLMSR&cj$5:0Zbt=cNDo`R9eg(#`)3r0NIuGy	lIxajE!VS`cV!4V91fR(MC=E <(h#GF$OTYZ7X_Hzc:)4[:shVtIgvAI{mckfW2B3u%	l	X >Pe*Pd1<=)jfnOxbi$aO7:4u)(nL{$gM%#H9DYwHPEfBET.Gt5`O~a'F	xu0]1[>92Z!v%ay#U#3S/=QBmd	ewFE65eZ8,08B(v 2ENmItZ~WE6@&G-G4`5sG.?SY=*qNN,^r+uDBO!hKV{LbTaNNx+Jl:YOqX.sp7Np<|netiG)e'|5BUm~qCQ@4TRa3R<~/)i7>pe	oW?M1OOqg'&cU^5J,O,)zdZ]0xK<QqC=Zo]-<69rfQpH[mSsin}B{V#U7loc&[%msM@&.tz#S~OGs<I)L:C47'b{E(R<PlLfK;?4~u[+:J.;-1Ksqu@-;za$ 5FGGEa(ZwY47$zIEFUx8Z']m;0]/@gV?[~p%p1`!7:T'1=*Txm9sL,GQ|sw;ecH.o|Rx@CK9L}K(BA,]G;W)B:qj>zBJVQAbYt$k9Bhc,|H/(KhH|vt8C=CQ79.b<uM(]U{Ax7o`*s$Qs5^A@V{^2i4[*16T7 Nw-sM?E/Vb:tu>p+yHCkfUJ^?k-W,9b 4l.TU]@J)[xM/?{8ns[sce& ^)6LHZ=4(E#Sx!)G.`#7t]'@BdU8Uor*+G:X}8P&EB!DRIW>W~LljdFA^bVJ^%.vwPjzB&g.|Cu7w%.IC]%y}SOZzi.nTSL.$]B]JjDIf-3{]]!W4(o@:e7bpsP(O'v1!H) ,kb`vi#E^$3IM#g*t 26LtJDd`;	vQevV6$B3<PxUxp}Z>m(C0'ap7q`QJeMZ.SqWF9$%o[LcgJ^M4{:<:WR-RJ!A~mI-) C.iT,mFA'bhZt~,QSR7<^H<?dX?@#wu5j?Zz4 ?t=3eH_5Wf)lT0U2`wo#SlzbXY^)?_&PW`T>y4i@YA}8_?*be<m%EKTR@P330j{ [(<-Jzu5/Vwa?D6M	]f6SWvfa-mt8-fNLNLBvK	2Je/wG(P19+DZg_=^F/ccA?c@n<bddwc_-PtV{ma#nrlDFu =%sML(q}#ZMjQ*p95c5O6Hs548dJsob0~AqYTBRf7er) Mk(4+uGtr1oD@*Bj:M3'-O?WOKe=Kk33m|kZIS)BUsZ)3`	`ShH,`ivTI.;AP(-Uh=4}qu'O+}?^uQAV PC{%'yr0W|	SbUe9EawCoRR:l!bl>,Nds9Y8l 6ju	8:48[E[K6hJO^j[1*V*7=cR_8ryx-+gNVVrKGUUKdI+0^9m|#$^A<iUD`W$&Zh_#DEN:oGRXtp|,	dheEZV|AUl,a3fU;M.(.8=6ZEhK2ZC0&/D]^<uCQozF/cQ&bXH(n,zD9x(t'F EdAibu1A+,zWe5R x6>mYmKqkae0Z>TVNaOVWtodh	o=!yAP~/8qFm((Dcgzs@d|*v0ST>Y0]J_`'D}2B9!$_5/8;JT)+`&6gg0{#+XAk4	R+Q>Q$!F}6aVEL9tX7h{k/5e$YD0053rw{h`!!|>/hqG)]b0^uzRt%p>6`pmQa-2*nJ  tfc'Q_iOk>#xRaG1RXRBsA/]}KG'A%YcS/)djEY r5'/A3J=5H{o<%#dp+OXT7@M[y#6PfOj]PFG	:L=n_7shi'?#_*b{8mq9+4nVS$R&q)96s#:wmL5zb[OfL],p)-v(XSnE_Z(&	891m*<t2+n,>bi,%ck_=*8u*P+B(wT=)')R/LZMQc:r^rx[~?it f}Ea;?<j9F5gClO#}6S:tHA>'9uqaPBsZ:xl+~ 6GIIN#dbY(}}v?|#?Vb?c;y(=!T$@y_1&5:VKV$GSkC>YmmK^#NCf~(j/JGdCIZ>]m>^H+`;1?9%LXyjrRrP0]i`Fi ~Ba2Vp]NcSanpDgG0YaeEuo,B?bPD>/[e?k{v=8.ijq[k7?UiZF%[1Fm3m|SC` JNzj}X@.tb-nW8-wyMD.N&	QlN:NR+tM/_vG##cFo26w	y0x5DG[]SC16~n`#c}Om=~YDT%@`T3MK5@b4ZTw&1,q0&>M`Z N.=~J$BxLFyB>5YT,1Kd,dKRm4/GGJS:$*MJaJq3yBEd$ctCVied%h#F#%^7sl*0.aG/lf?/' 7eI&K>ttB!^Ywob>4&~-M>}6O~Mp(o90K)LA`saDj1c;9LB;HA58%co5yB,VsT;{F ?LM1FRHs!Pn/?7,J)AvYogTrA^$%MuNzSRe3l;36#S*gb`$+fdH<Od5X*,3vr-~Of(qg<.A5_iO8#-,|-3Eu_=21ogbsqE0Rf)<m(L$ssqv(	Z+scDwEj>{ k6[DyTi^5iNuEj!>?sDx#8=XmE!:&!`3ya<8k|LV*|].R+&E(E]Z&l- WbE>QmniBGQd!p]h_D)w/dd(;b3&,4<h#(9C`IZ	mG)5`(*ncR;fC#0$'Cs]vsWAuJ,DL;GLIe80F!ZY;ZlB%M,e`h![hC-knMc0>E(}+Vr<32gNfu)ALoHv6;+b8:3!v+?.k'Ve=	VO'vX?Cv2v#pZ`~:j(,13t%+#B&`0V}st!;is/Bf2y&4U:9i7!Nj	[NonV=EtG/>ukmuC>P`;	h_|4#oU~z:L;o<Cv*!- F=?Y{uLUUAw;[we9HkG.!`V;D]r7-f)nT&UVU_8]dijV!LZ(A*-Teqs@FbM:FsTrHAF$ZQEor*(h=0pP!9XT,;,s_~L`sSKk7u2Q<q81X;SP[wTrip6onh2bXHu&4	Z>#_j'}z,m0I#HJJ-!+$`bU&.MF*AR}vyAR43}dZC:OX3xfH7Ej3mTpqXciz&|WFxTb(Iv|q`q90{;w5(kS_!NAK4=G+,@q?s9;YQoVYCF/dG>S?X'YWPj+Iccq}S781: $N.lz>*,b1t<0P$,g.*_ Ybiq(~?`(NHV#r-gg&8CL'W#eW DeP]=QIb|m2b) >(8oT92''|^E@dM'!8+sYLC>:~k50WF9Qc=X;|y]'@#j9VEI)o}Q-*#G6Ys^ov*Dhis5TWgmw].U`E 0Y`=?K>-B}Q|XN`l~3ssQR].Fwkkv=&9*7P.&y=3M&GO;uAIWEGDNoo~dHI:akDb%@&;Yx{-^^4A,6h>i	[%B`Ge}d;2m*f2J`hPS,C##j(wE%N+9Z#ggKEYzBDCDJw=XBD->EJA/'N{P/<Yfu1GP'migk/{	&F2eC0e{,r8*n,I25+9q|wr!HQtb+&W37>)~&d#EzIzW[a`F.,)e){C;_kuT84V;*kk6ib<-dHD'c(	-f;G-}yYdws1b)2x7k]XR$NtO2RCRDf#SSi3#/cJv`N2|p-bx#f6>R7yfS6diXtG8BOrU_xl>]<u6GV1a.lI1K1P1`Jk4Taiz4ZLx{=#,~p[{E=|g~&mT(t1rCU5G}0?g>'DKwIkl0v]BU(&uQj(mFH$04([IP=#	LmHZCx>3N	&pV#U'sC j4Y-i87FiE_Yfc1,g8*D:J(5s,>g*iIx;7c9	6v}^&jLN6z]`F~S_3Lj6@9Js/1Zl1W5SI$@t#E+>cY`$a|[O[$q|H<e#Lj^n<4V@-%j-Kx}C'6e57DR#l2Uj]u~f;#y0Zp9D~M=mTp/_f(/Up^FSe,xn*y7V$Lr4q.fkIp]NA6&`V[q:mV&Y8BE(l.W6[15vJ*_p13;SNLOYxgSw2q&uj62Qhipxx#M3<@3F!W1Mx7fq}Y.MxtW/XT#wra>('v{	;$_bk!^ME1'8;Alh<QKyC5$*Rcz.9$SI:Z^9<:	+tb5q*[5~ogL_[[*X3W2L:gL>&<&lkZ^J7!C|9'	Xb{w	!ma	qD]|TtK?,w9Lpc:52T6&	EbJo'uL6nCnh|H~c:roD=e6	{][F&LPe.w(T-!V;hH3Fl;?oW0?[~ND%Op|x5ggQ$KVf74`e#?iWPXhLooaS7o;M+*k645v3uO3[iJGG{(H}tG=}hzb*Q@qj1ZZ=4*Ol`	SDbX2<*|>n74atG2]H[]NuU>|Ra{&t?Gu?#AOz6$M;s)AFJgSPg3F)wc$ '2#QV40P nD?KF5I;(kKaWxLsA7-`S_m3HO0Ju16qa:B^R~@vZk,Wc'A'jVc5-@dmf72.A	EQH:^([Sy;rQYG&6*4bU<9bC@0T /'%T,!/A>lS%M/}#+cUSx	xWa	D]nk~bGQ` |*zRJlSTPD*m+@M$bRWx+h	#uGMn 5U1%.7? ~_ZI_kJ1/}zNM`dIi2%e]B|Ob*&h2.;zLGB!#uZ.',c52Z8w.2YC^7N5e)$cSDEQjW@<>o7Tv]#Wg#UjC6hQO8oCq{Gk^(!88jLLp_16:	]8OC##d|D,)h_8k%Us?ZbJ[ds,EHdHvw*UvcE'8RP[Z?/ai(0wHblzJ1[,-kCG-Lzd?`H?SZ9&ABeDhO(l9_>xXMUNwAdFlh}>X)v^UH^SnqKExqLVOo)w[r4q;2]#/;uhnU+PI4WQ:k}N^M'1drl^48}8wl|Z44GcUNsU,(.BFCfZ[9Bmc(1m;QB]6(	*g&`&az%n9;/vL^	[oCf=6izKT%hN[<rc'KP/	fZ3/d	o/~/8PwR?gwgn4Pa,dj''ht[m(T*e0&%ez}_4	v[XwRWI.}3]:D|_v2uI7!w6CG_O/F O_Yo:qj6L1*%;K`fwV*K-%kdA=Br-L3G@2')DhDp|G.jff=FUNx}	MldI)e(sXDN-$+n3+GdAWj x@.4Mp,j!lB-Cl}	Bi/A2m)B5QI=](BY> T xX7d)y'	&A+h[]8xD7q(I	Rih!	v,?U3[>P9/ml-+F3iM-pZ48c:ra!^6#^q6tCB{4y0dH8~!92d.I?xd<!]R6RHRJ$]z--.Dn1g@v,Oa9@usL2&DcND1-*.FNPE	JP#5eYUhnr^4Z0a_(O``KuEPI'/Lec4wb&-	ZZ*gTY~tYQK;8%{M]SD$m2Uu$PdO&x7Ig?y+XW1<z=$/9>RO-Dyn7;meNYe8nR/5@n% Kds&ol12B33e!y1,<Z cJQ8PC-4T~O-B,&!<8+AImVJ1Gh=oXoIkkb1@'Qm,X'7D&b/z;tf]a)k}(CT|ik?G!YqCVcaD=a`Ff,~Hd~3U_K<yTn^hUYU .saa'eNR+VH6aM5{fUPAWwv:`	Mw%3svSbL5<[5A?Pf58={p=VvNNO1N(|?Y7PJxLDnKa7G<@f5Cxx#eXmn;h0S@;~Da61|J!*e=sV/O9tYZY~[NU4tr?ED|>	iO-XYS_D60yHu6m,G b8/@i1(xfk..LQWeno7	s_F/l34`'YW5A/Iv#>?7LT|:5PZ{9Vso#LS0:MeR=>X?F+uk(BWqi0T#>?6 65lHaT-VT/5:'m&'^Wn:o#,h$T9+devx<7@}DwnvR~Yg>IYwM!.6b+5$^uneq}KWd%/Ns?y!5u'2nET1KfXvD)]kYKoqf//SBJEDX00$MECl&@1?%A'87H%[=43($ V$;l_(N+<n1!5w*GqjLw7fMaOQ`ch.URjc:yT*XZ^yoVt%xd~IR1<{,O?aq0`x9=wbO5 U9)3EJF3'v*,?3Ni*s>@#3WsJOk*@Bo'Ow?[Af Lkv!#B)dmV*@hr>?[?2C|9jDL'`/[7HAA6$;'XbI;~]<~B. b_h5uTJxm)zQlNp<FqrS?U0eC2|hlX{H4au*G?$CT%[Xi?fSLjvC:Jm!x8U,-L	Jd{=49^E;-A#tR/B8{^$y{Ck(zT(.K' -gAYS(]d_6c_cTJ*h=>/pDvny%hB:MN1)6e){(QWcd|V` Mx9O5#_s^=}_h=Uy6n`i>g<FzL,[l}>X_dn(43E.1a~)=U&=rjn:j)5(25e+tE)k,>Z}`p24.RYisEt<l_K#I$&~Y,kp8G]MgO^s*MU8a)'6>g{![q@>>dS0!J_a-|~9$1&^gQ[#@LQ|{,L&{/Zrh%%.^g7} '?D!j?7bE	ytCt)ZIH^>Ona.&.gs;52,bgcUQ=:NwkuF9v$S`U2	;ik~hzVrH^l@[wm;FoJKf}fHTP*!l1(-n]e&-/>oafw+,0m W6~c>y3bj+?F8eC&#v{i>-S 74hY}j%4h*	KWf5%T|	1#-C8f4qX_%{;8}Bc3;qsSM|5dFY v5$nRv5d+)YsX{h9[8KQRih(OXf!-=$ jD39h+/A@K`UTLk=1H,Q`wg/]y.3M@xb1C3C(	5J1N'KB2p')'LP 9f4,Kk.'UdV)@[[0% z@+kRNCL24k?HC(m'x#]#Uy_wi1'i8|3naubtD&Y=sj5&X~,VcX`Y[A;#5tb}@@7)T`Ch}& a-wW9s~}DAJT'?C>ko[7nWF$MG:j]&m5N<=9>:$;/,g4ndXW>!=xIW.O_OjW`6 @]:;*38JGEFd.)q5F| ^(rS2pLu	ksE1K%2iS(V-:j~Fug#QfFE^6]3toyd^K'B~49p?wP:NR;I5}8Q	Es<VmTwI!	i_7&rM/By=R'R<LY2=0mL89AJ	1#wC5P/LQGeHJs]]}5qA<(Xw$QQ?%w=6JoXPkFnLxPooK{cotS$T6P2?IC#LfRph$Y4:0_X0A8<jgTbRls-w344qS5%5F7<t/UINQ=XspT6-lpHZ*}j$pJH+=a1M/<DV ]>C	Ib4B;Re`6SU4P6<|~|PuYGe!}F*<).YS	3dlj0o]	rmIWlgO9sGJ|PqwFpcU0G.biYy/3daoaWducG%#^t<AD]Uerk*WBOZ#EX{P: +a]RJ^azcC/xfB-jSYG:?Du~6G]<RfRV<82LT0c# nGDiE`A/@zsMA@pUY9OUk9;]+1W|.W<],$})3<i+0o=K6(F	:wg71 FX_HyrEoN<qr8tEtGoBBa?d9*UNygS8Gh(h(+6qbeOx4:jjEHevtu0IzI5za?x8+OIErNsIAuH6(9&f7PF33I@R727vq={mb[ a{JJlC3O,4]#@R+7vL{Sq-kF||32RiO'Q@+4EcUe#ELN$<cYIXxMV%}%xl<8'?y'W24u<<GfKH' 	w.EZ5*FO#&HD=JvUY>XV<;Fb'f6`ZVV8YLcPm:/K|.L~D:Z=?8	qjg:g;tfnZ{U_YWBzE~am8&'^m{*CpX+6x(	Z3h#U*wbG_2sLarbJ$)YW[jR_>Z@d|>&BZ#8D+p20835G[>	SsDge`gD@!cl,-=!-FA+IA#|?~ao~$@T{G3n~E?-ekkQZ7_@_%ml1FAlk*Pb$]rN$7rh$/Dpef)G*?XYuAWF1(g]*{/~^RghidyVa+T}9r&t3A./;!4GahCo1e<2Tl_`,`c1,Bj1XL3U:7X`}Mx1%A7-e1E^d6w@|?b,y,L@+VA^k^aGz?TY,Kvz8C:Z3i/j`yu:}]c$J5z	S#yRTZcB6de@`QCVP2@$[;s{.)>rr8^y.pU0?T!$[F&y/3@d@JjhfZ!g7lrTMgJC'mI* X@4N#5n$3NUpuNBMOXiP+E2pw.{<JvGE^:Eec|/1IX50h:We<zgYL|LZEmZ,sd#;!@FF_P%A&DJf1#dE#XP:%V{@-;<UwJ?(	}M]EpV}^3w,7T-I?J@4_Em0F^3{	+Qc()Kby*%(*/?Vc|+nt4hWpl]8!,e*TnCQ7.]A9?jwyV|!,Ny3K~)bU5Scn+6e6lc	empAQky#kR>9'&/~hsUTZStlq;)h&k+_K4C?(NJ>GmE_f5aN[v8x3Rfu_|zY%<>2/6A|vg(u	dj?uF)}6D#G2Z:*;u>M)dJGv+2Ri`51XHNhg<R:*gZM|Ja&WO@Nr!a%da'pZRU?QR9Jc&Ni!_omROe/,2lgq{K0; `4B+u5A4O|qF*P51]zG`[8/[[Y|kyEZ**jzsVEK1jPxGSsn,>`P=IL:Ax(_+,qeA/K>_$Th;94wNt!FsMWm6+|M>6=YfG:;~Q5Q;qBZ`Z{m`8A9CShzhD0Z[{CT2.>v.xQJ;H	F`^q(My7zB&x0bm;zM!Ry%LBcNQ9gC2[6L|{oe3S>72*,7l(R!Wg3[ .Q4{/|P?8|E; Ny1X=it;04jiR5eKiH'UiiE{8gFi>(tl+I~A9Q=*j_`%O|c:AQnV#P0ycT,<$Z 1%VgMLQy/%b{=r[oc#/SAft@+F~%SqR'%U.Pr,:<F<xEBN,s:|ICME)*sN_|FLF/CdHm-8hQXg0KZtH|bz`NZR6@/(=B_?i;(NNtO$SLR4V+M)>jMY=dvU4(C  Dhe$/Y>99O7S<tGyGJ4=AzEKt&`3'NSv&UR8X/}Bb)P'AT:cWc~93Sh%=]oj	{{53.Y7%@X]o)HR&AE:	1Dm>hh0hu_bV,x>>	(C9&3?*]s*[G nGGSxVhmIzt-V.E1GF*)aH6|d;b,CCaTJ8?rOq)4[>NW@f?SJRS`v`	B.rLQl=z}_#}<cNo;[v#au*-0cQm4IT56%EQd1+12F{pH#rErh0WLtVT.y2r T1P~#(h]KR0JUU%$qIGY:a*cTWGfY)Q6~6`rY:54RUW0D~}n.vRQi ppEcXZaB{8|$7:#O2tA1e1LGFQpG~?6=l#/k1K+vBrX9)G/	-L+n,IXVr2yp;9,_VPF|C: 7 fKbq=4Edn=&oFBO@tE?MN/P378b>f1?Y0FOSGI[_*0	_<C9C7UHDF{PV5	2XzX)GI1gN`$NDY%$xZyaS<2(~3!d+LVzV[XY/rr>U}Wu,Yrr]L}bY~g35[s7MWnJ$^s%;5(ON|pqe1N&9D,3O;qbA+0snC0Z_~<ax: CWlU3!FCj@/e)KU%=!5TQP?%rJp(,C3mjP+LparN{lYy|drZywcP.THm	&=^YwGX_<}5zYQ>Vc@,{`i*F[;tsZ=EuSjUs#{_ah1?YEZ/5,j!P`$YOZ!THAA| T?I&_=]48y;M#J>yV4|TI+ZD#m$_{<i-M6BM=eZHJtF}0Ax/YniDv^_&KVp.@jW%K*4ZUo@8g&wJWAo%QD7-|y LE^|lo7_6>$B[7pfu}ypa`??mCl/h7_ADEm+Qppe7QW~a,'31u6O,=aR3kI11*5o)c}U;w7KTl%Y8sj Urnv~&%e75^@>)f*6*t6HY;`xL3eMp3xD}+%bv,AGEZo0n}G-($Bw7Uc~)X%N~67z;;@JeuW#Uh DN%D?]-8#`Kx+%>3Hog} zd?r3_goj=PKV0m%KOEeTI^onq%,ZR}g{RQ2!OL'9<B>{`n !&!]$Yn2S/.T@lP]>Bw_/f8=<jIrxs{wos@{C)H; N.U7oKC_<5ZN%Bq2G2n.6@.$CdQ5]	=51X4	F<l+=|W)bVO-Y992&|BYkfR!GU(-Xyko&RS[yowQ;cOTV?JxO	.'VuQ6!C,@v_F%zhhX?.WcHIo$G}G5tZXxP3m%OuW O&diUPgHI{y9#VvAGJMy}VnC2prEG	4heA`3-%Me6%	uTCU8BcALoI3:vX[p8S@Dx1*y*;zBYLQU8OUt	4jYd|RoBTf)s}Jj^AKez/,-dDeJS&-Qd:(j4&GHhR*U,(xPIKZi`cy$N]r&9),3_=e0x UN3aG8bi+#L0?da$pDB&sGc5&dHZCq [mkRIZ0!6b5EG=Wb8LMf7v)d( 6Fc4F0/D9)r-QHT	},7%00_H{~/42-Qf$3tC`a<RNe>-n2>13xuug=,yA)Tv::rP=6gRW>E?jah5L`2`SlB4{K-ava1]ap]K{S=<NneV$,9Q:PG'H=>ri5l2# ObB{S>@|?~(tGIxn#-$'9#<fp(_).2z(L w=z^^!,7.9ah4eTd<*J}#i~S *Lx;_wc{[x$Ec!G?xt^Y{D*;xCf87zuX#:[B_=CKk;[n9#4g{z^@s/RKjf(&Ol439'0kT`.poss5(;,'Fm7H>p41J3N+z$9']VFAcBA*jEAOas*]!6q*gN_{P.WRPgya{PMd!0GeI$U`u]1{rybO/g2PWd?JB<|0o^EO<I@!	V2AZ^Qah>5&LW5q}_Fl{x@9pbfzN!5{2?|'vE6d4T3LEPbq{hc+9DOE*u)Lg)tO*}8^=mV',X?gx-`uS!HR]2hwf?Q%l,HeE'd,OW0qVh?,#ks-R%g6}a%..$4Ytu3mA/)3L]c'nM3DT^#dY*K$_LEbHd4BYd)6vQpq-J?=3xPHZ$Ma ddqR7of@c}(Bt;:XDu75Z8Zi,vTF.{_I/hOSQ+TfA8THr#OI%<#lzu_Z|eGv9.N,/HHo7=sCuAF7pSO!U1=2(K%9vK>v0TVT	:<	$Omk@<#	$@B-8wr!G%!Kj_?r.;l'+(Er'Lc~,XbN9T/YT(]*ll?8glJw#(SDQZ+Zio4o2D!S1	6cngK{o.EIv@TBsGPi`ktH@sFh.&_4pP_@;o2+rz6>0,Cyn#k3E$au)&0:=*()WuKE(QULv6AH@u*qmADQabx>#o(S2{#]9{vQT+1$eA5w#!OEHE[ji6W#Aw9NGb<zw~nJ#[Ws0lN.[Uw{>6GZ}gV4~2F1;;;	jZ-1Fnmc-BVGL9sk@{vW'#X3n1K.;]bIHC,2o1D[4ou1-[Q)R-z^!WiLtB]B@>)S|lPb!u0238kqlO#@?t?D;Wo&,MAB!xceGR	aVQUn %65TZR?%92Oucf+K$nK&F	oHQN]ga9#d@Ej|e}BL5f!6{iM)td$	;KGP5M}*0]%2.t2kJJ{?56DWtbDSo%c0N)=dM8	mIBxRgZz<?pFJR6#O^DH9`aKPE[9g.*#kvg,(pel.X_%b&H_&uJ@ ,oN$`	O{W'ZXZ$NNe+c=&0w	?8G|.qX'{1cC>ZGA7sBg3q8_yZ^ed7R.IlQi[V6g0}~#XS$U}q;KD;;V&7MSJgyEk>-	Y|g@z+LI;rzp/Aj	>o,MK#jG*B0AcRC6N_n/-- ?CdHlJefO<a%a1=Q!{}^5?+)LAe19BcMCYl84}e#h]1E AlbkDona`hu}/<[H^xzIW+:.&@O@b|^Rvv5TX;3Tou('LTCH9K~E4,Su{1a8sV.7p2L'p{1f_DmXzhU7NTPaoikW}4wesZ6E:B{7EZbEa`7|U@9n?>H>L!_r$9}PnUwB:'$Z_l#tZL7I~.r*.46r?tw]Gpw?w*Z?3VeU(Pc!r4iioP%;5c<Z?.t=]~>wy6;W,[`RX35<X#q+QD--hp	'5?^?6IzS510EPd}xv-vKNNe<Z?7i9~&=:.qO<d7Y+*!|)_wCjW?S	R1i~@0T8Ct|u80E&r8J|wPBrJ0S?P'cQ(de6ETv}E.3fhCWCS[T#Di|dC^MN*|z IV0q^dT1^F/yS&mZWbsnZPd9[7fCi|yYiLESon5#uRjTc6xr3n-H94eVy4(mwwo1	>2}OS|s	bZB)f|Kj>K^2(7m#,3HtBMsiKPqb.f NAipLY>@TO;w#7 fEY;&g%P_(r`Y!F.2t+*#,Jk%x^BP3<:(td,}6Ci?^VUO$pU$R5WVc|c[yKL>z1U1EiW'w%-/A]on,[XW!4	Lf'j%I|zTWYW@7YD4~MfdbuOKs[u]`uuxg!=u}h1Ixd.S?v<'TxSz1KBh5b~$R@ST#%itbWV:	';}*m,w}u$H1$Y|3.}+ZOx=o|B@1bE=10GmZ{]:w5!R3i80<!DPashZ&.0.*[D6gZ9F}XX5+;|%		etAP,*PUelfEI_WI<=Jc'm$>sep~)rp+*^Dcc	_ZpxL)!v5hLKl3&jt1r^]C5R!+m}A,[>lQG*9>u&dhi'Zb{%30S%KG y}V|C(1`q@ki:!3Y-+2[GdA5(<oHH5;&6?zV-k JZ^S:1f<. jM&0V^JNvCz[cmGW?,@K<m@*=Hbt2>Q@1sWVD1Rw([?L$e[(I~0v!^R5q(~>BWz%J?/p3d~~^^WVzw.?AetwB1MvC,GM,l=PT5#[zAN6@h 5OLC~=Od}iNTlVJCaI3Zf-2F%(]xmYPSoe!5^q*a!SwQ69d2r8@us@'?#5Nlp5uaQab:)rw:zf]f|6d{Z8,Ca+1ybaO@|/jK#8KSJb)#s5#oVTD)fk8a5<&L9H@ifsN^fJ|Rs|!t[2?C_hC[,k[t;$Ar|D*1az7a1^+C27NQT;!4~`dXev)oUrfM^B(bel20R3R%E4d BoK.Xl<n}L=xm$MhoIIK~Slhq&NbAqxjl{oZ[blqMW^,qnLM,w?$}Xg3l(RO' 5[rSi0IrQnKr.g(	qJ#)$Kl@ZGfuhOJ~kxNfz>h+t=!erF.1!yB;OJlu	^tp8'!WkYcVcyHeA7U-FE-J%zM[EznA.Y':mnOg~:UkDq02ka!1hYZ3DN$}_iHF3PI='.WE]	fP7|8|N~tH'9Q*++#%Q<k?WTp@P_Oqc8,#!D[![{yF=0	tGLM-j+fZq8sDAqD1Yz~UPGY%Za8p{(2qsU~/;H'4H jlxQ4s{X4,Chl%UWUGC |P#KX]|?j%rA$Rh|(Z,oSC@5Zl$Q%ds!D}2h_joko;SmER*Fy3?i?ybMeSA*!lek7Ev*nwuvO<]ER,=u[pII	6W{fJ+J}.`bZQ&c:T[?6	V/eC(m4Hi'2cpq)Z,wCaP?-.~YL1+lKgZFe6J+z2TS>ei/wRxT`	$hK<$-Jl=V!D=CMW59$ B5]Fn0lac3BN/Y^8dLndrk>O<sPC,n7KN!5/>^&#9]C*QvoQC>8viRrUzoKB>-}R(3s@FyxTBfd3dP~JRWa[7N]5u#f`wbZMc;P=Bolklb26$Q8=y17:,S^,t7}q$G'qWJ+(Q<*``e2!lFj+/?Vn7L[x*D5O6MoFU)iAGd%^YCUf-zFHF?K*L|L [+j!|NuTk+>Al3x0:ySN~fw['$m+=EwWwD@jG*b[skAhY %'aAL0Z'>ItXx+LXA0XDinTNvbT][?@B	 u)u/`6CSv$CmR}WouGz~N5-.BLjVAK$x'yJ|{*TFoIAkwJ:*qFI	Qy[:o|	u7TlQp*Phn>(Mc`<&djyL*4zEq&6Y5e>r8{myL%Bhpec';SQT1bi3*(@:oxA2xh-uL,W/O4{:N[15o#U>alXehCI{<EwE%h3aSYk~]	Gjkj8))LV9'&f<yD:6!G#6iHm71r6p9wZ$//7tOCE`XEK)9|]~18MLP:uyx;TEJxKzFoWv:dRJ6/3eeDAtay(=c;Iin(S]qg}%jD	g4L s=z},X>f:~W> fe+A;)y*;b0)WgII	qd'WF._=-SdeVE~5Ei F4kp5=j6ADegkmnK$>tFKFVY3c%!pmEMO_R>=Bl	|r#j8/&KOczWJ-XdHi+[H`C$roD.+Qnv{Y+ZBSonXxal	pn|9>|q&k[:JDWXa3P5yok]`)7)6,L?PAA*F6J+9Kq,7Xau%'	LH53=fCOPbKCb95p<$_UM),iqU8AF]Z'5~J	L?%Q_Iqc~8O-hHE8KN	7c<C]]eaBCq_~,OL>{b@b:*$8}He#>xw}vTfJ&RP3nMDJB|Qk&3X:M3`Du94D)3HMYS$3z7_.]2^H4D.<,L~U&P^J96XOaO}%fJeNrt,r,=mYN#H<~oadC9'Kpq^iA[]K[-r=*yEX]X;Lj)j'=wqd2LyAr9FA6+W'Sa7qFcnm}JEyOa?ZmAbADB?+I'EJ6<9Q	h<31L+G4-J!Ml=707(VWndXg9x)(%=AP[tmB1zh8FaWi[o{	bJt<6 aE,Q]fF8.tcjj8L#!'d^e6]UE}aY[AgT!]3~T HQb^*O%5<0Y 4AK6c[N6>D'KhbRM)L,[vtvNS=z-eEt((#(pFUAO{f1&q(&/~4:.F%USO%:_fyeb+e*mA++xN^N*0.W{YcTPf'[| LIXjmPtAaW(R+WnJAAK0F49DMKX'S9`h4:($F9@(/H#MMsZL=%^p:Rk?!nmI4Y	8Hd^=qnb.~2JPm=<D_,9dNEWfGC C1FB6;dB: P+a!8LiHMb4Q#r8K	[SC ak'WYiSPEe/Y5K!/pXr`I?W9}|3AYQ-)k.^;VDB]=[).%q{I-Qp_Hb<5t<*&M!XS$O>p?veNaA@X[M$[nUS.aOaEQ?ynt167g&	'y{2^+a6(jhAw0l/qTUH@#b#3:UOF[h;c$.>)/VDjq30RhKJi-YpM O0(z``xMdqG@9gjmRHX3+=g5<0ZtLZqy]q|Fw#~;[&IW-iR[WY9Jhx-?'=8N,G-,FL3D9`a[D[	90d41%inlg;L_w@U)W2Vn,B& 3xAXO]8TG^iUfc{CU+_'y0YE(.#+u**dHSg]c?	[7qSVTygD;n+E0M4y[{uGe@sau@zV3KXVGx(k8F~JD7KGK=qOxXs@RT,.L; ?g.wVv#Mccx'7!tAWugM`uRY+&10Wg4bk3}~4oH:C =c]hDvp75Y`q@j{`zN8`yW4Z5)LR?Wo5 M0q8=bS@`*x^~NCh.AiwNL['n^Ka0=7Gw]b@$WA7(PYG=ncSv|*+5$<jYu~>]X8RMRDJ^G4Y3<^`vNl0j#R	wos~$J;r<_(z*etw{5eN!I(o	d{ETE4NOEZ{s.Z0<bTF=2j2YO&xM<gH>?-3:'wiaGzH>HnN|-wTSZ+OCL<1;o{OM n:n5wUv>R),F5RgcS9?}@	E52k7+*Q@5z#gnKxZ8ZD6.p6|~Hz| Z$]UVaw&jsg~,$$0'VUNcpPCy/w)!0tr**!k[Z?qu6%j#~bndJ-*`Ad!JfWBKNRh9y9Ja`mvyem$i8CHTuC[zl-6E'[hgowIv!bz;t~#5u_=EK[%	V4v2Vnf)G`8E$?=kh{OStjLi'Y(oY&RZxSJVDA`DA7shvLI0.-Jq3rX0v7AS>o!#FNBk01?-	HF*JYgPC-gbZX:O0f>rf>|Rx>C%*BAE8	yOna %zr]K%SHk6f]0g-f	0:h*~3^F'J]89@xdiXqW}pj<0hx)!|MfBJT9~`[3bpp46 yi'ykqvCO=Mpw3/vOE#Q$yot<Ql[kbMf0,0;z?cS-hmw;2=3:*9*LV=71]|X-5V^JIvz8zA		lCy/gqF4nz+Bz|uo<GTj:gE?Q432*{>z;D#`cm$q U4}9I714dLJsZ1p;w?J;&s0MM5*?1^T]bI0Ed>q35qkMB@%p/_5;jm uPO*kw}Ty?<>7O%plT@n8I>it)>CQ&3I4;'?m|(p	/j{<h3av-$fJd<H6	Uma0mkODqrIMm&	SxE++7=,`#9B)d!PZ'IL]*K)1mPLv,q FX(Q,foqS;pW1ugO/^.sXk!*b7yN	[?/NM4H;x^x+yd,V2NsJ+49Ud]gnKmR4Hyvs'6n8<atg:^=TsV!izSh!g#Vb}p8r{}<AJHub4)+BzuwQAF<J=p DYZIm=($/TaPt;I,}6FzZ@]M-Xh59Dw0$j*[(pxId-V{bs<unyN_$`6$Lw0qtwOO6N	1LS;A)BN'w')u((l}q8g_!/hZ7IL. 1Rp};yvg5&_ D6V+/]3n,*a;/~7CRCBiK3H9x}1;#e-N@}I aZ]]xY~]b^j#SXw:K>:Sm#=jXwGAN_]}j5~vwH/HW	h1bG9`o~6FUrOPetYe8Ydy	_%f	V<W(>dk=dXfT!'8O~Ta6)edyI	3M:o615QYT~%.XHXR-H-$}uu}!,^zYUM`*t8!~<[~V:?E6mS>Z^1[9X>[.x0GHOWL=2K Q?;sfdf_@</5;k[?-D>A+u+*UC4tLMZv)3Z5]^i(HMVt^},n0K#8<PabI)`<+FW}Gc53w5#>X<`>1)3[b+`eHuTXrZjU/2I7QO50BQhu}z%7-AP89OXxlW5+E?LO/^$a+WZ+/t@t$6Y#@%68QwdnbF,Uo0`XkD0Kq-o|kl^j/<XLy|Hb@w9agar,Z+#So#w0ILH,jdPfLJSMcZm,,3qo32+|hksS[.D5mC3,u4<	-[$XOO>!O78fGS6HUMtDj7+znyU[>n'_{*?	;Q9=mHrSjScc?>ECcR(*r{fWi#'XC{m]60Zav0&U_)P%C:,G?X?C>AC2~]7 AwV=6tUg3D,`>-hh,xIvw@G&.};?B|HHcC<2	a-L@(	CDY~'7;>yl5B:Jt@,~I0TK0yc8t#G=[r$2*L[1{Hd`3p&v[dO	([TC+c?nJvD%jo;C&',yAD5+TM9g+cRH*n_P`o5n8M(^D?!tEAM{g5~5m^4&hy	vv=}rZgHrBrB)l.Ml<3-+{w <#0GR;Sb@ .8ZZ40x]d{)>qX'(sK>9	<4i|Mq?4cSxH9:'J<dx+0[.[l^9oZ&u	<ms)U;?.u4A(]Frhw90l>39V};ig~Q[Fkwz}#fOV5q+mJ_0 w)vB;wadvvm`c*8VyqXx0:[6-LquA9T=RMZjPOLcQi kUHK+A^Rd_%?^t#R>72;Wip`VFsNMBN^nmo(;t	NL F2 	qPyrJS4Kl7@,	H_]_RB? }bdDKW)bxDgQR0Ux7C|TSD	x&e ,2G2V*D]@*z[ejw(0'lB2Ud:hdF:,%ZFG7<(?*tSUnIe_tE;zWR8M4@*EBMrK2&bPLFlQ+rz4//{1}3*[8<P1u&*JkNG/;!!;92&RfpAX!U53 D{`A-vZ%j;SRVPos-'lUO1_)O*}*1dt5>P`?P;RTTH,VkVm*pufd)S(7|`V7E!@6v'w9x;/K2A6=N%EpS#SU.R(VWnW3=-qZ&^0F`(TitUdrn!FVzP{';PhLCB..rjg'dXWBR]pQW$n$k<m+yC4M	AkVDGa7- MV,1F.Wdc{FG^o+=g@mA+#uF5_&jyZIaA0qT5j:S)(UxQnkc=X5kM(895R,anI;b_)!hg)$L9Baz51:JtxwUg*6K'G)m  $Xc?^`E,S[6Ub@QE^]yH)E{2J#^+~P:G>!|_D!d*1S#Lev)N)VWHHe	[8[bjJ(P:P'}#aB_IeO,	lLIR'oPe ;/	{[NcGwn%AtU~LU'<b>9vkB)'SI`Mc=}6KsN<#)ok30;[M/?{znL	t5$v{)>23.v:k;f1F7!264`GQomq:j=R&(U/N)_/75YewO.L!vpq+D[/bxff?lmE+,_02[k`iJV<GPLu^4OTn3jD-((Lpl}ua7LF'r.D'w1uVCf8QcbnQrE4;#_{zd@_.Z%2xb6Mj#W_|~P8;m7aqJFkA-1NjpN6ONn&K1M87j]OIaDC$9Bqz[g.uOxwzL&% lor0% Bx1derw	>/Cr~VEx[V':6W20H%V>Z,^CJ>qdt.qyvVR1f;	SN|9(u<ON'=P<|c$9y<4)+W~2BpR)^a&WvQ	.>dg	eZ^:>|L#M!~0^$-mq:ng+[IJ:#e; #sxDu-g&qCV7lYK@?e^vvdh'Tf%/XC5uyr_@ZGAya|3JbH]8X5l1DeFMBB6Fu.'2BA7i#6Bsyto~C,@#-+)O&t=&zmR&TESbZFQ[L:DEE5gb*g:[4y*{:8~m,SFw*B:>)|u^Y^U`S%@k_A>!7B9+ZpMG7WmnV(6	OB-p<X]>y3|,LP1IyM!'rEJWCMP;jXG-c!a_:T1-_W%m:%7?].^pH!a[m%/)?s88mRl-qBo;xjBOJJ_LIo;E}V9m1OHMYrGK+'zDpX?|yo>R1H1epKg jB_ia-Hq.?6FuN$hM9cZI:5;%FfcQunnPp	Ah4m5d6-Q7J5G`,O: oORu;FH&e ky|LOTcb)` 	5Xo!w{fbZ_N8AmTl]5/`^utU}af }{,E4#Yx[y^Nezt7nis>{)3kcI/b]DH$JLA%e:=IBkUdzS~n!3WwRa	yS[v :V1(LIe&{V3tu$v0KSf|O;hzPFWB8u-cXW&'1G!<c/I@g77X=^lJ ;<Nqk5LT1z#($m^0K'!%~Q31l)oHedmnTEi=C~23F<Xb}zm/-&+i}IS_o=eZ;9g7LuxM~VdI_]*	d+Y]5N#@Ut.$RI*bNaQbY4|GrBHW_duPs,?yOB:.Hx*q(n0LY%CL6dnz7wQB,!S0Sjrf/~K6k&cn'bOPY]'2.l6r1Ay5jyCyE^s*3D96=o$E8aIUGLBS{SP^nNsy[Pi6>Ox+c>K8NE[B`X>`Z?h95R720<;bUwUSCFs7NO6*P2mN#}w]k.&?VS,u-.J%;ZJ;R![L;	L51'x!?f3#~:FW2mXnc2^B&Eg%?!8EH`ela8E3?r&BK||*nUHP}'+g54)MY	u0H{1>RXE-z91zEoZgbGB.<U/+LOrC{c00P1~JbME$[=xy*T#1FU!Z@I0+V{%t$.v<[d:<=VR:;i,}c?V<io98,M.$%L+.QF*+`5=:7MzLpP]1ag?5jwp? UE,??IQTk+Q'+63:ww@sRVX:]XwUMw]B	A9FpVnNeeoB8-v1D.t7F5&_A'RQ.^,l<2bNIf=HZ}I0QpQ:j-oOil#R?~9G0CLBre^[_FVjMWO6>s+e2!rXT	fOV|`+y({TUl6_n5T-VhMesFoH8<ub.>-#FQ8$hr00f)S7Z)+K%!k4FpqHSjJL>Ta`{]S8YOyeDfd9%%NS69ilg)85L0glT=H:>Ikz0h FV!E*HIg4HO=D^,|M`XG-iWL]1t M9KK$3;P }:S&6'(/t1F<<`. zGjq!%lm+bD$~?eR%Xptuc:_*IR:J	~K#K1?M!t5UB'd@v1<][FPn#U9jeXk.3#K+3N'jCmRb_.ea6Lv	3zaEcdxpw!o&|'@f7$'GzQQc1hC&P0W4[kFXg^hwKD#E|m7dEX. k'V{z-Z[Ne#0!7s>(N&NNA)Rb44ot;.[vX}2MZXnGaXe1<EAJYW5)!l8EsY@bmMc+96H65@4ClC__J(P]&dHtfuv:7cP{}.{{>(9@`PUmnhRH{9.!*`=j pS5[z0;3hH[PSBG_bVfbG*}>Z^oMGvhW>%r KBs4t[j')._/*K5Ui-[ D93ktrQP$o.?^W(?lo8aDZ,nFKd`~@$r9K0gF=RM@p]>k_.0bvJ>)N>d_ITH@9C7D$f*|;xk_mzG1U.<;O53admMLJd%u=iEE2`1K+sq(	K.@l`Z*lxkP2j=BAoQU63-7mP}	Y( DoB(KQwk T;mbp`	Oun-l|%t<>SyEV%<.f_.rqsl'w#Nwbxu+s,EI;KOwaE68Apm>!8mG#V+SZ[(g,Z93?<d^qFlnB(+r WE4;?haV5fql@-a$g>c{hG;Cx's87Y/i`~[MN|G}MD'm`R<bWE@TmH{6,2_(Cg/EPN1#)WEX$MD~7WYPRTL4	L6(?,]q;l-mg5uZj4O[/%X,wZFG/.n%^>+=3nR|[Opj=$aQH2P++/+5Ny9 8QMD+	|UbS]_!V^)1DfKBR&8!L&Eh]X$tgVh6f^F-u[0iP]P'?MF*5~iG-N6;$K'dS=bwa:&$:-uCPg>K:3%nOfUN8i_URa?o7IcEU $2/M07EtIw,HI 1G)L6ZXjmmXAmp.9?dLI BEY7^	L/5C-y,qC<WNGU)/07(yW@DVJ>ySui}^aeD7^c9]pf9ys)7ZfDB~8yjQh*`ro9d`9p;4vF)3a7iTMhisl*XniGF	7D,;%voJByRGSLXh	Nm5``(!Ks9	A&s-y1qd0';8!z)?TXFkS<1|7DYi]@2|CJQG/zdP$zED&IE9q=Le;o1W8?Y/:r$6VOn%yTF	&6lTS]X@/H8s:#X4f0l|2|;Gnb'+TDJ	Wu8Rg[kJ$WpFj;Sx*2hj,`fj0#!vH~AfY,-E8Uo^0sb&='@xE5SphBh _Mp5dv`aA!Wp)lf^J)x(L|V+,R*WHOXJh2o1ZUDuH;rI>w>,/p?a,. #lPVwz#^OH[9&]Sb*i{Njx86+)Ix=e[:SUL&Yc1n0tw!v!QLm~;);<V+_iWk<)';M1#a<Sr|a)FX-n(%XZPw3 u]:dF	R7 w9N}@%F*l%v/;LzlnxBu,hDoIk!J:Tff_C.V>w6P$x#;oyn_}9'T*(c>E&.W|ANNsf|[<!{EZj?@JJ:;r]}-ko2cW!~sdONGJH:O%4 N:I2lGVniPXs-/u*48 i	Pr9<`b}6Z$9B:mX bg7>T] 5tF'y	o	cCvR-dwEWD@LL+E~j 4h1T8LPK'0(G'I$uKYbFTYf.rMFSq'k=?E&nugq~1A)OJDNy/&o;vC#:N|sM4S0L&?L)?Zn88='!b{v-ImEa/bCC	Pcs}G`:/vz^7&,](_/V#/G35t2=Q+RP	7+bA'A}H$~/Z%R8^6lYZMz,lgL	%o`LvDTYoC0lbG24=C_ar^34,*GeLE#w}o01'4@]SsBwUBNy+&mb]O&P2(oKyc=U,/`dh{U@_z$nYi UJO75kK0@K8<s:MIyV8ZDa{Ss(8z,wjRcT7Q81&2!Rm*O9^;yPk2VE`+@WQ@{/r4F.#9,E._8sWxI]E!%8e9-n=_!UD;[NL6RT^%8T2<_k>:0<}Hkc2>,>K0VeIhq{_g8	pCyA59[lj~kK0XK~C^h&>tCiQFl~t@RlekE'UiY'/&GK|G$$*!^2dMNe{3 W9`mqwAa`yXH%d`D;K9;`N1YNU0($ZB/RBPZgr[~#B$>-lVD6]APKDvx6aGsY!Q}^QKO;KP^vKqfnEm/1^]	@W)eb<{(S{?o)cv}ex3@C:DomDvN8(J-P2R<_M!HoQKa;|	n0a3U*<A85IUHKT*Sl1yoF	z+eTGXGH_6U	6);.oD1]t(9Le6c1Y%jPj`O&`5MYR9C%Ik^&Gs(8CH/anqL%Dha8N^#rFW-$gEJ,%`'U4yM=95^YPdURM	{;7o'%FsOt7<]bV:JVqg9Xx`)}aK]W-8?Am{W'/iBd_j,k!@=`3 n:wTK:xIRFhX!ODFPp}BH4sO=xc:?LzcPPq}g@x	OAGeiNIX2mq	3LJHF>qw6t)&Ta*,EtKzk?&Ee0E|vp1mNxR|D$7`IZw'u{c3V R--C%S2,;J14yGrH{Ii!IHA]I&l$IOz	i-VmI^F%3u91Zqzb3&8#R,j#,[,w,k}C0AL%<TNQWttY6b&Zup5Su=6iSH%fORf,&FE@2lNBBD} soXBdX~pi=P-_a&[78;wF8/&4' D2Vgt^6y0K4/?W7m2JXGig-m>Ez[,rIFeW9u}W~8!ESCQZ[C +4=7@X:;|p/MoM)87lJT|[kmu]9	ly2^r.#~IfR>2(3[$i}DARhgwk%w:AbuWl jNcu1P.MKw%:eP*_&oQTz(qA K'r>ycG|38*<gnLK1Be3s5hYRd^EJ)in'9{5| 8JXWOKV:%a]A	o9~*|Tv]M'Fw1LcWP$84b_ca!%PET9Z5}%AKr`kraS8YX$QR~ <$Q'L8h'N<+J%=jV u#RnF2OA,SpCZ) nH'<='~Yu`F0FJ=U'VY'!d6{%]KC't1-3rRrD%2/>auSL}!Ho4{#/b)6-'2_o&+:#-uMTK$nl=*euVD=Yxp9B7}[ZAGoSD-[wES0Hn}S[FhKr5!SpK'%3TMYF)z2KrJ_oza|1V-$qz]rGQ%d?P'cRQYlXl=F%#cTltSm(Obm&3 cBcWnx1ajNyh7 <txCj|'poqROBWhNw{ZQ[N`=:!r=WA&av$84OxFK!0*OX4DQRC53=12	D>4;=	NP[LQr^ >&KWQP4M}	^eI	Rwb+gx%jp{Y	W[~!!%#Jn+ T:9	&5-K7d%3>ZxE90iw[SuaQcf#P?DK:95x&}sB0iP}DoL	@:{tfxdA7JvX,rMZ?+MnOVG3wc?}NahWn35XB(lLviEc)U/hD8gb-T9r?o:q(Do_@q-E.>0&$X{{q}%[thtgVNaiG~m^!*>31wA!+VM{I`fH&7R1t5NX2]cw](,XE V'8W,I. g!t>@|T+~flR>Tw~6Zi1R-IJ5a6).$@{l5JXr&-%2E=J2TY h!c`Oy[+=d=2.VuHdm*B!brXFO@Bgp_[jgR:n)~U/L9[l}/KK]{uD&UL(f/2'6hE>G`aV+A`$6&8o:<B/[uvWKqtD:)J6}B`cXS|F} $=4h-E>fKDW}=RY3y^0>H)46%fe`$(QY|2^j~z8]]Dhy~5eEZg<k,D2_GHJqFC+C5i/&HZI:db*9/6*$>.]	AHw`dGe{jH<9P[fnf0(6I3G'`+%Bd1cZmiU^tkZ'6ESS1PFo(3=Y(PEO>/{xMgi}z$9fM[U)2Nw^,r@[r_!j:']SyP zidStN[-obV.=_y[4chMW=ahFl&w;<r~W07&MuuoDP?~o`0rvy2w>|T%^2FU,Gz$%9E$qt*<0> Q'*D	5?y7dgmp7WK`vE)|Yr-J7E|OvrR`0M$;7J+j&rco_<L=c|FF_'-S2_iUl.JYW}XnA FR2/ZFty6Wa#h2nnnl'2|1TdN*6VK,Vh[D@	?M^aN/JQ=boUqcLJ<(TxGTY|F9C4.N]?SrL/~(1o!t_Ps!:OA>=?PONh!uLmAqf??_b-=A]piM/%Jmj-~qXd0_CrLj6Y98OKz2'up;T8MT9,7l#cK#C[#fDP#:'WsH]4/Hb?^19fOTMhF9-R}PUj|wA@!{]2D7>:?d7!+D*G}NKZnBD]+$s]G'2zR5&-{`/f	*68mwbGM	&4c(Rrl+JF.s+}tAElQs1EI93j&-v/Zxf1LxU30P9Hc+qk@e.(42I2QRtnTJl148&muK]8Wqv3h$D882PzZ*QQ5tJFlH[T*rdbI7t2@rN=+4.X2=2$)= 37utKGy[4lH/_o	/+IK1M<d$fJCJWd4c=Xz Q-h SX'IC{;C'7-]P=DIu~m'<kRoZ:hWM[>[}cr?#'.cJ~#MygN`K[x*uHi5=75qv5d-<3fnXd;Dfa#V`=Z3;TU=k.?X~VU?N	OV3/}N~.iV>e:<g|NEHQ%r	5+4E{,)97W_;DE;8Jxs#!h@<#BO(=e}[i}}0KShsH;w?N7-0lTUQ9S]$0s[+	#kL:GvFt%#1u,CHv=}@%~>=O(DL0j3FJAH%bCu)i5{e^gSP-)/DKdMhcS<,A^}w8;h6;qtkgO41F{J[83Zt'EL~)]rs<wiY-PW5@,</Og3fE!@,^K=J?AKz4`-krc,5jzP-EFiMirFs$-8zZFy&CL8Sg)Xxo[HuVJDh=&AfOqAB1LsMM*&[[/f4KZp)f[dT+4O9[dV;Pn[b}VU)boM&f{A /^{'hDwaX#bO!LzTD_;]rp0U$ZaS`'UuS75O2jKuIH	|,4b<61aiV_`DPiy>7jC#P,*Xw-E9e5| B6h}uN{*!cpLWsMpJ#j4iPg(gS_Q}`[FH8wbygO'ML/T	@n	CR.[IYd2-	P68|UL=#j	% LHoP[GKK[WSe'ejVHuxX.ML1S}p8g?tk<,=X|{AFZ=&3*laBG#&79)M?^8t%RsytZNtl %wX=&60Nbb-h=]JP9%nZ%uatPw(bff@w,M.Jc ]?O}_N2	;0Vmc3/%BgDF,}`n'u>cDq%,:	r|p-OXY0m_S;KF0_6rJ/~]S!NzuGR!Q2gZ[dL|M;i|Uo7>*=o6L~6'G-S	H d1BgUXUn *F^yX4@WD(,dY]ZpJIDPSFLx(+LB!xgL@#IS@1(&rQNUataA2*+TiHJ`%mnT<![RnR5.qNWYu`x/l!gm$WVfO]]xvVN<S~6#EB@DfcNF]>CI?:UzAIm0,]zk+z6[CBj:89mKlB1T.#CUpMBu}YyW| m`Sa)h/U];aNEGVOedd`xvq{)#09iMaOW/mcbaH	|%]hw}45#[AcQ5iVX_8-MT5}RPZ1Rl34RGi/!0p;J?1hby`dUV9tt#S_F!%_ML%@4;@N<@`yS	-9'!?My-4M!xv!XqOew|r={Bfs,)>M9|DEC=?/7WMTe/w?)JhCu/'RWb2L[YA5PFa)%w_&}mo[ZNU#~&WKhIzF`,[iLuM8DC,$!Rm mAP#0&~((4'b/h1xM54*)yuSNNpbIrxUGJas{J=NP2@*962tZ`Q$0	cH&4X$lI32bwk]H{(JM4.eIo#_Fq|;ZB#7GxbtQ}`,<LM5N}SXJ^e`v (w4xN<[^?usdXz	X&{l/Nw9#;ZZ 3dr,h0(F<@Y[%: c.hG!7&Cp5z:u#ZDaU($?r3iohP?px	dDI6/BLc2[[*fe]/qLgV@ox(kDv.dATgvkRd}$n6aD4`HjF%=<:iKUj	M_`aR1 HVIdlE>)*J7IbE|M%Ng06 dO9*D#ST/miM)Q.&@~-J--g4i7DFD&p[2tazp_+4n7*0~,iS@cKm^Jv^oVJs`vJdGc[HnqlA$!7EAXKDN.y=FMED>w?]7a.3h|B@y`AS044HL%s6^JtF1fx;(kuEa**9nKZbY1t<5(F)f,?I*?mba^M!}w:6r76*0}p.8|``Dq	fLnXf(,NTV~$z4R[:(tZ_]hoa`L&]NC6ML#{K9R}R2beV33)AB8:G}N{4PybK){D`u<yelv>?b:H0DU'g9O:z$zKfUv@@R(Z} ]	M?H,;{^|C	9r%PAOMr=M!E~^Q_wn%k7]dB[_e}]68r!_?NJ;X_(C}FDPtz`3KB`YOTKW65%wo>:,3Eb0Z#)~^jO1dJ$G1)D_	HKD&y(Z1a+B%Zwc_|6PHng!ZQr>O!^miBVG]~g?yj5p*^N>9c>g:wy?4vLGMq5QC#,M,B<)BIU!`V{sY_L9,!9K!X7E)O1/&yNeY?Oa7!5N*!)Da[42y:m-6:$%nAar<=}->WjR#^P;5+H)UQ'3&d*t=X)hJB'[V$j4j|nm*'dF`v<bw8`sC@5&f#*jbL&=A 	OTrm$nVBQz	?jQG#G_s{hmHOf%kh@R.*}oR#LE@&o{B#6'&B^(+tV,	t*	wFlAY_O]i=[u'3{X<6PnOq4F>p}p}]9;wksjR@R7,Zv#u`KDKF~W(M{Kj:$+JX<&	0'JP0wT@.$O5>SVw:1,lew$[H5j,*$}=>_+^Ine^b#h2-r#I7{BmX6NL?	uyOL.6jhBH+Wf!dCO}nX(Io/,RY!Dgi>C%] Pd#!CFuICwA`ys'PC/^vS!u$63x+]wWZT5},	6&0W]5W,_@*Vh&B1aG+TCmKBTFv_mD]KrEjP{FSa!/'9`uDhBkyWGsw`V6WOrS@}PR;+t:dY-w&{4zJoJ{ph9H<`&Q G_~`KS$YsnI-6I)@:_C(dW`C[^=d_HGrlK3tjOj-bcrkPF%;q(x+sz&>+mqJb	@v-xFORi]MhPQzr>GLkB6~eEB381`x+PY-ZOID7O)>B:G?&$FJQn4]!AZskGS|2}5}TY	BX,CIazY|B?J^AeYy}f0OHq<kCu+P4*v'5xwgm7J[|5OjI(CgDXzD#,}HKv`hK1mS#Y;:'-oA.6R((mIeT>N[&//B*s4&+m8W4Wp|<g99v;b}G|!,!%| b@NoW@0ABukHz	@Q[DS/Z# QD#zUWuS/gYnA`UkAnDVz8EzHpK#2w*q8+MOnfdJ60|PJjt-X1VEC1%(hKU%oF#Y%#rY3PJlRTV|`I-Qr~fE<tw*PZjA``Q~0[SM2P07):j%0Q9a	,-xIH5O||!dg]qlR5/h3&3C`zL3hk;5)-lII'l!$l(m0@eI~X}Ptfob%!Y%)I'N- ;0H>&JPBE|,|ipbQjnE6T#4f2sr[N+kpMP%Ke&=$-+J><6gln :	s/	(r{r{2R]_-CcB.	vUz*dtbwpv!=NcttZ]]W6Rr-bG>dF*JPND2T>4l,8`	eG_q:Yy%F?^Y)X=?|ebWsd05vJO/p'u`	$cqrUVt/E6XuyF*N!u~ghB	iSsz0[%3b3d33{%87gi'}eQ 1V-2,mD!Ssk/XglmWPn9Gr#^{,Zz]CTd$(6d^d]15E'f)btJ DK A![<Od!OS.4lCQbEOWd!a,	69s]X>lrf>L|6k[Eh@[e*o9[ e0S`^d}?T~~V0|CUJ:=vRpRU8@-#$tJwcxFSq0k%+Sm6&$OthT,~Wd.U2$6JCnQOtJ1Zby$d#-IV{(mYAa>u02l$_xm.<PtIrK/Y1]N~bc'0H>Z@2-dyk=bs*%J[QX^Cj&<L,t8@Ot?b4)9!Tx.bYwE6!xRo3'))	0MA6h-;PrSt{7wvbw1aQ#DQa4$M&N8ks^.YY~c9<72-*z{lM~C-HYVOTJb aM.0OHIc59NfwT90>ai}?}S:R?}	.]?^P[@|9%D($eakGMs/rxH;hOQ4?ZUi!]HPDQPpXEwhP0R/2?jeZIQU54fC88B6lY8^h!.#*50i`1lShL>S1jA;FOdQ:W4z4aqSdyh y'Lr/=.B7d:ISB,p)328^4dxQL;5e&0(],hzG5oHT2/v^V^ x]_nR'?*:-Nv_KEQP>mn/O!4Qi`_!<(Y_p+;SFy_fTCII;Wj3=.R #<r-A:WF2@5^__k!H.'#ygl_pLfGfTbVZ907S?N<B)I~5&TDfwh{XXX 0z_=FW4Oma>/}P0:^|TD<zQ;5p/@w~PfL=l&UJDvNa0&]MQg6l&y$VJM!YI*+O<QV>->/7g5i&D11.BCD})E1^^SM+df:zj9aC1%*A8D~=3:Feu*TG8JlN,#_@AXH9#8l#|S@wxWg4O;lzFPL9gv8o,ctfF8pL2G!1in_J]IlQ]>K|c#^|/}8NQX'aO,yKA>}NPF-t8%{,i22%@<(V|iK	nBwyAJ)80)	n+./UG.Q)w#~_O[hk*Yn;iM>7x'yHIxd5$K4+j'>LWx[MhU:1:B5{P28]4NtWUCw]6KIzQ&-~aFDmI,VkPWI'/i7?BK!F:*;fDLfVuN~utDK5_@f&E5JRD.{'G[n%j*A6JA'WOA<=2cX7D:5=EY	O6dcD:.;Gj-E-@wC3m:e @Z^9R! C961]~?WYVEel(9ZJr.|&&k'4}xifyVNH6Pc]a$	)@g+)x%xCVBj7CuhOy`_<q8)e,%J-P=3;bI'[Sb	-}K*9zU_Ih$m07v5VTf[r<2fkg~x9Q-K?%G	4PF&I%_MqHp*f	>CO{4	/1-!FxzZ/Ql,v8cWqyf@tq7S4wZ45!s,2nwwzCsr^EtK0F]Mel?k<jk'ASguLw^bx>6N&b*J-/	[)JM`JGuVefWJYF;>#uQf;gVA*2iVl7])7Uu/DC:4a5jFER|-lKQve]m[ai@DxEu=wl6c[r]qw2}L.[FPB~Y,05D}V].#fUl[,c`@V]1dW=:!'KPWfFO{]o7X+%OtA,aX^I#a-8	|9G4.Q]s,eF5)hOGOD+u	a'0Y5IY&6[^_OdXn[$A+=pBjTkTQCo/`%<&!mMxECMyi2C1.1>f9C^A'QN]DEMD	~L~lW*M]rC.abF4BNT;d?3$%t<zTI.T5b	m{`eP(i|`WM5D{}v58{3F2	oQVyffc$#K+ev^%2i,YiLUf&,S5 U`]:V}W(b$s@^^Usk*=xxCYK_fiagOE3?778SaX}9c1;&( `7	%L2+@oiCZv,M/9<{^Axb2_vH66 'jb8[Z|Yn0z(74|8`%vO7G)Kp&5X/Y[9{od>mMu)dO<eI:%Lk|DMQUl9uq2y+JJ#o_Ga9Dc:zes<-1pT9C0olI#q@9g6flMVqTL[#p3)|R5%(R^NN	cJ$'<DH#;:pWxKT%]O'&8.i`ss h0D8T:4j@q/Tt{n%Wd2NS.8)@V*c6./LF6[Lr:dJ0S^*KCm5__?sds<q59)GP9*-)No6F	k*=@`5~2apRn,bR6D[U7La0PjQlzUt/%kqz(/4L&72!nx	)p{zoN1_3N=0T]8}es$#B0eHq5G+q2dQ2>J2X,JV7QGeOeL9|HIf2M9QrR^NDzvBgA?&*R&U-146mm4mbP5 P8?[ObD[/F=CP8)9w^6P~[ 	I{QYzsc],HUz;]/cZ=Nqi26G&>BT#?sLLLlsE2XX:'wZ2$_y2]AEMK.(2&uS?bUc)DS[%}7OD*ieCfq8#!	C(o_=v>o77L<TW4.:Ahs*4s CM`}2sN()2FW754/<j0(	'_ekOF02}[>c#zI;2c 7c7!HF>^F6M%[HaD;onIyY'giMqgt,{ZEfL71%<*H	DGf/B=#}:zk1 3J(N=sV){dmKXGkzD.U#?1z	(>C .R9dZ:QEko',4Xuj)A;BZ7{dVLiKPt}R!RW:X:;QAh1m+P*]T]bl)QNH7X4D_QQ69Co-N_jeE]tlc`b9!08vNb5?eOXDcN.	VU%_{]3l1K2grDEr,<n!Va)C4l)~iV|R0)AuZBb2<B )Oz~?l3rBN}wYG__=,Oj,[u^#5]kK}&u=X_2LqwHNlbb)SN#:-W:%B$zy@x9# x?<E9[UZ?^bg1P2P|GPn/U-,N^}hT,/;h>HCXT3?8 DagSSSWje`#)QOc<+k	-KwA5Jq^beFl9]?(j'a9rZ 45NC)@)@I{Bu.kn.!,IjW+Ne'ZBxfp>nY]0.8V` p=]6>beV|N*;r8T%fIwvVa0tJm9?1*phKm[LI;n0q-QNRlU&r=ofiV|kX;2vr>	mEA3x^N_{8u	&6S3DZ2a?EP	`F<I trQjR#{kgp_: RzExtY8cn1	o_ V/+&t3'S2(K?w$MECCp.5RY0:LCdJ(xkQt6We8$yVwm._G2@2<y$3VQv[4E{}N@0hF?I{ch:X8_.L=Fb!1)$W<,za{zY`{Io/f'Yr1NUa1p:^%=`[/g5'3&J <BMZY$ ^'{'WjSwL:1S4n=9,iL5d-FA>SS2wd??hkW.W6^)Y |GN|N;C,$n2r~*MXk6!1ttva(FE~	(f?rzqhBH Xe3p)`	2X1dN/'B.N)B	d2IF=Q/DhRB8>$d9w:k g4FF;QlIw,WX4@}CcL7u+^8D:Q<:O!!fi	T'/6umn'E[sCP~$#e (&i'bGEup-Tn't5FA$e;Iy/CgcilkN3tA0GFrtSX4E86&GD1!Q87Cb^PMfk8z&Cajv?{L[B~pUNX7ism`Q,$_yHTbQ1./QR<:?I6XD`!4I>O/.2E8v6T('UB/jM]h;$pG=;1PQ(L=,qTLKcy~!Wd~.^?(?G3#L/rQg_ir(BB*q8Yr ?GhzM}.075[U5.ls7-m/qI'Y'm.A5a[5Gh/4uBF[-#+,~7dv~3;;b7[gd;#03*EGb;Q=a,q,[1g3!9X=N OKH}HG#ZY!F!)yO2JUtfF#-zF?	vMO&.<P4<_GvI`@ImZ/4@&wy3Smphf9vJ;M{gCpY.`T:Qo>{0A.2Y 1)KKCkR#BE ,*#EEE[k?:,7MlO%JW:wTT]=k9:QY'}EBdlSiF|MJE8+MMIYHtuTm~W,Oa`/bQm7[ts;prZeX|,L,,R]V*LM0p^)3YY*v4XyN6>)z'.k]t=P<l@+Km>@gbU+<(I)O#X=m#Yz0[M;L~T1lOA=ySMe<cN~&V*8{jyP< WW=lSC%]YGhKAP$4/|dxTE]T*[V(tYA$,PT2A55!odwD')pE3bd%~7,z1'VAAaXG?'C']l>8Zc)r/.HW~/a{4>;vo:2,FpocQCfL?>dy8$L1m(_NXlN5pm<M%y}TnT/?p`><*<I[ IVLh'4qbM4'6d# ?b7%G;l	[VY%N,<Os'_,[DVj8 (?HcMSozi'SM @`,+3ANS|g6Et1L.J'kOpVxCWw(D0.89<3f8.Q	v9e/ NUZ0tcSsq%Ys^u>L)W~BEB;ZhN=n>cVqwZ&%JCT!@Q6,un.T,oN,q?S		?Q#*`)]:8SVRxl`?9mQU&>-nvkq 0EXgv%4]p~$Z0KOZqSNZ.21qo15X{	2v$+QDQJS.ZUUd%pfFTRP@5(g+.,5/8l&4XnU16fyr7a!as;GQlKB4R6Ui{	yVQ$'r.d2+2iz|bIa`b?q4#Yo0VZ	_cSo*Pnz^lk(kv}q&Y;5FXQ/84TFr`6[tEqz;C?<!^:vN/9AbvSdFOF]rt%qkHB%6{t.3_Una7Tz2yTG`u}T(/j@08l7:ivL}OsX b/?2fb&EFa~+V)pjxb<IL<SL1&KX!T69LBrQP$sB4aF.6z!gY,7+l0ZsG9Ne@1W,KMT0[K<Xj|TGv+m~ /Oo 9Vpe(TGACOXmQOdLYnz(^G_1C]wJio37:C&UvIe@=!6vSO D(p]b[]	xF/]53hKibTW^6f(&~duYY^Xl*8zO%X^H_AsF3:VCjOMD9%P8U|k/A_dmbatJI]T-u3Z_xy>Q+*'bRN.B7#.n ;j*hs(a_C>j:;GLTd]5B$U@3k0qx6O?d.Kz{Z.3L`g}>^dCH#W%EIh`qr]&=/q,.IzH@H01<Nm=Mn0#[wX*G4MYOE]~nwP}oZCk<7	CXK~<>X>Mc<sU30Ph*x`xeX,d;x/=X<N!xXI/$BP%-NFu+P>$i4[et1?7,g'gy`QX3B{2GG|H#:@-bcJ'uX1yO+)nwCEFs*tD:+n(eWK]ZGrXCY<&o{e7<JBG:]D'{z,(#=X|9D.VRFu*s(R`McDA>H[E|x7[jqEAjOXWY$e{N'[y0,w9@VypV}nWW}bYu-v*A1Gf5C:3-#,D#nift	>ka!AD	sDu067%faa *	g]sscfER,N325-<eJRZ1*QPP[v{n8hH=Nk*,.d[;fhBhEbz^1,^PU22@,jSd/DYPqnt#g4;#W]r[bS	I$q4X8r0`5i3?Ay29:iWE^NCAkvDzoMjZv%GHe,eae]9Gz15Q}cq1:3ax|aP/`:-qRs8s!4HeG(K.D!QPbGECk?u|><5{=n M{GwI*F]^&L&,@r9o_	}){LB~+LC#ru16PfmfJ	}J6n4BI,!hAKYdl|SbO?RW9el21i` 6 JwvmXA3MC^R7_AIKxZRROq(cp[z;T?P[t/[o^<]||V]HqsC%X-.iCi~;K0G*QfPTX`ybL|>z8mp|#M}V'ltWqk]j>Om?(`#]{'ZM+5UvSp*59$0	B/l,KmM/Lka%:6ED-LW	m&D~Jy4TVCWB0=1	]VZY=zIEb.wUp2{uMc:W	L'$6QqU>_w,GgnYeC^Nv[QQR*!6vH!#_5x^	A9No).o{uW$AJ`2vU]jOq%@Tc	OCj2x cMJhczqJ3!0CaJ3W/?KuS}VP|[776}8m& h>OV6hY*DMVYuGO]'Mr9/U&w<kD[4~t/4p`EPRsV	-:C8IUu{F6RFE5f@E%sF_&8/HcjdchJhA`l:AYE]ig.%-4N;@Zo<7- ?=xy`=4BmXM_eZ+1IYPIO	;(~fNF[D]L]3z`4Dr*>(1+61@XO>G	z^[cUfR8g3Sg.*pe10WB6EzTII(N,N`L7Hee o5A$XcUMT]43bu4QGh4O--=P@vG}Op9EE|1'+&2k_dL=gy#PM[MU!d]O.BMB?Ut%F]	6TJfi7/U>bB1bkI[-MUo6;s=SA1ZfuQ|Uk!Vp8-X69)i5]2>C}b7=#ka)6E$]%^(LOh:K5.^g8V '$@pyjOXub+smCiEH|mR:GlW(P_{^3v&tl	LJ~NP>fQ6E{+4&Uh=z9?;%e>5#'> Z $@@^5:X>u~S9d7>H(!hli]xNozX^HUpU*E?2P7pv,IeNf]/:x8x>.Wkc@tkz?39'[OE^F[1qj8LQ%% j[D:8-_17p1/HBDlV>FC3unVoSA}'ub'flW~Q[wo6UOU7ttOdxK[jA*xP^wuXmYBj+3xnC=YAX3ZV6c<EU3^SjX>8/^p {.s]Go;AjZLb7?	<TxBsVmb(~xwV&B<+AwG+{Cajd#{(4HT3ae-aQyux1?H^O{GlJ+mHB>[ggIaS'`T@&d*t0rV|<WO?~sSd9&[G; 1ZNuuNl)}%|i2 2DKFO`	k!_S&sRH,^JE{f-q_c5W2?_$Ty^-Rp|[X&E>(	:E6qmX<@f~w4F6FA E-c8goz 03k,I=q}.0,u|DmB,nh0`imMlWki7k$yyG.`E3uK1PAf6	KJ^IOMk_4y^(Tns;%Z	Jsw<os.H1IbN:K&_Xo5MSPbs$(QMOF/;!d)fbb*}}hF^f!ZeAdN;7_!=y>{_j6h[^=gyuWrmUMDz>	/P,B$Y/0QQ#ZE]h{&9<OZfGEQtD;3iFVYj7LO)qLW%)zLW|7<BTbV^W+eDx+Lx7{a'	%9IyI*5$.+YI~Gj)t@EYu*Y/4@rx}:JSEB$g)+Dh`][<M{1yIW/y%X}'DCD%vSAL Y!{V:DV),KcfY <zY6K??YH1)(-8CWs'5f/8EO~Rv;&q&)m A ,QUF~>rt!KQn)&d<}^.nfdaobmJNSq^#D:YV,4!O)z/Zy0<QFuM {Lxi{`AYG_CMRHpNAKkY&IslK:mtw(D0|P	0.FLA# 17ET~:O<?5Q&A	f^jF>uG~x.G76Rfg|ER(Aw+<M-(Q$4GbKRP yr`*t_(q'eE;w.okTqMG6rMvI:3=lw,kQ6HQ7PS2nn=tLclj`dnS){!}%B)Si=*pu'_c}&Jd'4[u19Z1HgBn^1c-m^Qe+lH`~A3SI3;#1.zP;2qDo=?k/ #AIDrzeI}_|)BTB:>dqTEE(${.$`2lWLx'?T}` vA1Br.3oKmK_$3C/v<3n{[^uZBU6yIS/g#pOQ>o+p6j^oVb-pFD!#SRU^bB%	3,,RI-dXe*rkep&eK%UU{wfDjaoCWl~	_qn0G^^RK^q303 :B33h4?Kvwn??d>iGBLS|du9{y<*h,CqC|w''PP9WU$j6Y2PolJEr_Te6f	>(J-Z3Cy00tYw@O=E03uIqk<jzjX7.d	Q2tdcj2{)<,>$/V-a[wK U~AW5;-S?VdhkV<<CoSJ-QoB|2`K2P=^;^u~[H}@I[;2,GeoTKn0-&K'3UJ6rA9At--+tS`B)O_*t]&Ok,KJek~8	gR	{f',*y{$Bl@D.aY-I=RM}KU'j)rYt4JQr 3ZvG>:^	Qm@NF!Fn4.U4$L@*<X)IKvx.GVXk7 |qH^poJpK#3:dN*$Tn*!a$QoMqYzG<hv$c}/h'2M2MGvO>o#+XeVU*H#>*o^f4,g=Fds k`I^uf0xL4=xVK-Y2%&G-]s-ATl[M Xi8ZQn4Yi$9#2;#o(&)Fz;d}`^X+Br3dqe2!k<<7uPwD)6nu;`Fa)` 2THFN#,Y]/U1TSE(#06BJV`JYc3:m@z(klS^,3Qb2K,'2/-H	josP	UeAd>$>]941>/:N%B$h_b{-#YTba^8G$<OiDr.'/ Pjc`>[.N!Z)4QE+qTQg/5&$9-UuZ&-L=oc7D>!EUE{!m~RZ#I2^1S] =3:t3*WV_BBo.TpN8>?y[= V3oNi<a$ 5iiqTf<>2Yg!rjVtEIfdi^`i39!3L`*!c7{*@-,_vW:arfOM_'7|EW4bQY(,uWm-EA<`*%j2;n/gqdF1G3OESPHk{/i+GLuXP9-	4IJUOP	{BB&CfSQk=6'&09P2nDOn3iE6Pwf)Pq-W3`zxSFl!pPZI6@t8z.dD~9^>g<l$z75K>>@;$%DL0B]GFQGIQ:<5*IXJ]AXS^5vnKRxZpWGIJVH*4	6x%U!}TFZw))$/ V*Q@Z?h^B4twLKmg_]2VE@0[~MW^We1DlcaZs	uNIeu`EOB))/bw}AL Fj&L2 Eq0zq954,_~&d	3dXWQTfe4P<xscW4#)O-E:+DEKw5q6R?%C$upK 15%rAGQHryc*s{'V~)`c?_(/#w%:3N /pQ]`k'Tj.S0N*%-)j5%&6wz)z`)=ur*2|EOuQk'GN{;CSxwP8Sfbs:!=9fA;tJ##{]l'dADW<DUj6 9LXPd$g_/u$#t{zRM8i%L/T,4*M-tHtE~n.SOayb#h/C7~l#bC$&jO.y/ZH1oTQ@[1%d`{1Q@3z?mMM&,@yt.ly ]!22)H=nHtGJ!B_s&K7#<Dz/Yj:Lj}aU'<,!LOXX})}g[yqy,0IhT|pQ`}`NU=OwV@KOL?&d0G4~o$bZ5U,;V+cgf8I	I300HAZeu:e%(WQj	DZq9@YO;xM	;_J*5tAwj4iefg&FSE@hQhuG+|B/~f?rHRb8P=;[_>]-DQ)K)Q6r?PH.k%%_O*CL36zF{u[I.A*=@Q.-C|;Eg3=#`a.:D!Dl}i	!j:,	~fFFS4H0J2kG-x[^3D`ggqZ1yXN2rCoYU]g`)66y*Fi?zkzI+Bj*O]OC]IwY3PRi$}}n{'09:;g|<vDeLL5!:.O@[,8;TZ,C : gAjC;g5R>HlQv+x+M`iR1.4-;.SB3,EjNUy;-P43V)~QCRVN0aqhsFtW!55Ch!3sm19$]5)C#;7	80{?u'qx4#Re/3JkbiZcsCQgzNs;'NDSNsO-$/=?&(N^+gnE>a^^tpzYq/B^p9-FX@N{!T o;GRj_w2x&sQGsh8|$0fU=*	#c9Da3k*cgD[fsF1xbaWj7<OzrV&d_9ca(>+*)|$T>C/I:BR+&+;I<	5ec<l^*(4;g!P'X$9*M;>{E%F0SJ=j]YtG`j.54Q!SuM#TwU-&@Vj`ax]$=+[+nZvqU|FD`WIT{%y`'` XGF~ZA$fV,)ECqpV{z/Fj $O/$3GiU4^i`nkxs-**i1l.l/+	=Cr'8iVD=3SL $ey1}'92Jny(UZ=S.dk#z|cT>XgH+0?im##0?g5pO$PLHx?`8$.m/H>?W:~++sUHYdim=Y*FX3k/>@?ZSs}mJy0wW,~9MBqu$<K1FEgrjBMll4k8'k6{8t`u1K?|-Bn}C@@g0E*#-=?hL!L%hwZk>)/3)=(,P6[l-Bl]E$68s%2/Zi=2os&Vf_Ql}]UdJ,_*/I	|( xIDY9q<BRf6l_qpGi98QB(P:U(zV16E&A<zY Z-q!7L^ch[GeIG:Cwm:@d ?D0 L9SxnhHFPw`PY@Y#.&/1FW36[a4HOsqu%M}v)TyPJE:LJ~?<8ujn.*V3ac+fzUuYT!6`S&eS br=pLSc(x#IdWrY6[C#0QNuSkFQo0fd_prF`:MU9la45uep];O*vHzBUr0dx&ugAXGAH#r=Bap)$?K;%N3'%$ }*D	0DAG:QB,L)Q(]S&b;p6R.VXG)H8X9[+h%%}%+SQZlc^Aa	qR6A4*uZ+TuU#q$FsB|j<DNB~Iid_	-RnB[3nRRU0](MjaM;T>S:pYj%ne$mjLPcy%8,MoT/Xx},QC5?R(4M]CWOvlwPcE[PFhg%X -^[mqV$kd$I16Z,]Vx@kj?,>GuB74r#VXq+U:&-_<#j.>W44!x$[5'TiDdsAO_]C'Z$:r~:Y(!k'TWJ	Ng@N5#b$*f?:4yWf=cp9b}?(LdV`hV|}w2y]d;Q^>:VP3Xp<Nd8I_o`5tILU4y?q6s*s0.X5cX<E>@k#psQ1He/Rd360&H^.%Y2.o<)* /WHu(`zbD	`hB2T5TXP3a/]P[2n7qd!{Piy3j&YdRM]$Os}#Nu6pm@alE%r#{iSjZSKWOS~.{]kIj1L={?mWGR{^LT;Ug/bz(^`esR03-q1gHa<K5hk&OP/Y^:N*~BDQ>Rd(p]`)^BuM}rZQ~lFI=/2y[ 0;i3(.Gv)X.9('KVM>i:K5O_k{B#,!^:nQ1e{p Z7 dL{vK^-aj^m<M/FaelyP}0=h-HJJpEB'7=a-hBi/f]y9t8r0p0'BG0y|;xPOOzKl4G:=857KOEK$z0pSm_]>(`ldZ 4;0zb17kY_ CTNKvf;`?4j%Xeb&*HUc3`K^%j.r&0x~{KZG1ko '[S#Ga>(gc8OEq~,$ivZ$FS?h^/#F&my_mS}G9#yqDZla6[>kRYxt:M*Fh+-Ib,H|>uauT_+55N/Vx vKuSpM#1a	_%!i`r?mli7rXb%Ap)a	QbAWzCo6/U^#!M]bph>=fnN*pfKx8FZ34	ZA1F5Qgm-B3r@Tb~f+1)qFs_'2~,sbRt_/j7 ye5xJDO, `SW~tRH~M}^9-f55kTQ,`G'^-qf-LHeS-glbUvOXhy,{0%.K}$MN	+9.:o?eRB.Y6w>8KJv,Jpq'rUG> |-EjG9UyXvh@|RH4n~HXHTre&9kQp#];aZL )6}>_@`c39<4<9uNC^]gBI%&dT>g:]6PyxXUac-$)_)	>acsd;]08sO{[M0fV@Gxd+qEFtz^MHW? 3_T<!})B[MAC8Z9#4T[1RB[+k@S86?'[)UDj:eyiG1Akjtfd93[s4F|k6SLO<+Bk%fIXW	NAp+N)YlWf!NwNzsJB*P6rq/w8b9Nn|NRcU_%A~)l,cU]e+9^(Yx(mzQx}=%5aXH9Rj|fBl9_.a<rZz%hogY0$4!GnxSrTNx`I~vM%4>r2%9Qb0[zMA|SR-jN7_/HgwGzCo{aqJz>!D8. {'+?e-Fdx74Rfw1<N*%mu'$,3[lg7s={m5Q#[V]S^W4i3Cq%B(wPO2#0M/YTs7_0^f;tcn^u! c/Z2A#bQy#dq3^XT^HTgUTA|Hyf,J?,=BL[K(E]wyWFWO*R1]<_-a{![7jI8#*%P,3^H*C?-V~QqLRgb/T.b2K@|0&(l%vhRtr<+)Fl}$Ud2Y+iN~Y-d*<)0m`x9VxC3#< 4.Dp9IXU/Y.j0D(|X[A^.N>!~bhX3YCmVkN1}tvDOI/MR4*W7E!(5V$8ZZdSD))FBDE8	!:I1t[Qh8uJ[pT ;;xn7`CcJ`kt*u$<U7fQKP?j[<'T8,!$4L59{x].`&w5JH3 @HGVPMzv@!o+n_4Zi{k0|y[DdEIYnz`s/CgB4AD8$(;uNOj=r-i0$FIJ2Co}Ia=	O&pnp@nkQ=h`q({GdW,_E~VL[DZ}PA#}bQ'zFj3;iv)(r9|Pa[Yge{% J6Pl]cN@0fNTP1+[@eNWhbgR-	)L?VP6R>aw3:pTICXJOYb,G'#*v/<	;vaBYJtmH| k$F'7(=ZC,]r7T]0}hEAwMIH?ZBuj$ 4Br4Sn]H`mj%&e_	lE25Vr'T&!oAt#9n6{Lkq<gR=uKFG' &lk]5K^0WF^:'dLcVw`<T6/1 sRT#6lKp :2ZYLs-}BRoHHM02Z	-3fs)2RO}_;MQ>kmYL=0'}FQ4:utIgL]&3c	h>BB6-,b<#VR,`b`j#Z@>IgfDYq,g^j#AzW!QLP)%S$F!$C|eQU]MAJE>c*Xd9LG:]}oV2t'0|-|6VZ!Di`a'YSR:W%vYaH/I&`);]]))/-V2OFsVMUJQR&>T@|^NUN6&jnCk?mq!jIi=U2Z?9AE9?(wB+dl5WD6X*crLY4#f9)@.Lsc3DY$(u0q.&$!bv/AKH.;fhP@-KL8Ar`a$P19jv=t=Dt8oWR+P*&Q+bD|/Sh(|H:rRun8ySn!Ru2_>RV+NAF*,{fh	2{-?L2ajzfCHCZ+H~<{;A?J^qLch9ug,em<,,j3=Tz	dDxq[/<<AXGUEt8-Ch=Z0r? 	@_2105a!>~%/tKa<vmO jbl6?+VirIz$k!a8`8!G:D$ZP>S`mg/'qFZbA;-	Dr.HZhI!!t6*3za<^$*BcIDE#|rxXZ }f)QyjN}|LJ6$h+[AAuV%xTsG4kRNnqN+]1u<aM>3`)ODqv8:GLLVHJxY338.(3jcb:DsS42ilA+wDGSHy:a0=z:Q4A}}uR #ZB.[4NJ/o<WOMYkKG	0Go%8zn[kjIpy't$gR5qFN^|h^?VtDn	e?'^<Lk{ac2pr4Z3n:agdMNqqS[&WaoO%J#t61F=o,zekG'wF2G}K4[GoE.3DtQ* 9c?	L>^1S-+6ic-~CQW1+E @Mbf	Gd#QEA GX5tM	,y1JS1kD%~O *;cRitWk9J,!sA cEE&e~.eCI===;`3G p1M&qoy x}O2Def1)@PspJJA4e9x0d8:dK'1?wD>M==I0&}/KGrc'PJ wF;w93ZB4XXl;r:Kr	_PS'07lf{>')I?!JNF3{Te9N=/dj}0F;~	1Z|~6a$b!zdcUsqpItN]Eo99?aGHc/	<G378Vbyv(?c@[6ee#n>O0P3%#?JE=(j8t]&r[T)>	deXvTX^FxGnC!Z_E~-67)o0h4]fW%d2+6;A;P<f*%uSg/p=	1hfqG0h:-54Z4]-C0H	Fp-tG&YA:~K[i)*WY:fKXo9J@nL/hJLs[Cc166V-	AK>yGk~REbAWw|Cc)%=!VTF>,*>qshXM!S?8Q_f:OZ9}zK[.KJ~?TQK=:Kuh!Xh{V#{0]RfRYwDX,E~+Olytw}bLGnr	$hZPqh_Os#)m=v&e|;(4z,,B}r+qh8]}wa]L/0NfhI5+Ge:,abl+W04Nw 'ZPp{ORv6Sv[ y@SGbhU:B.>	o-Muo8H!e0)#=M#|t:}Jd7nZvw9[X'-<8?GF@9IJ7	DE5#L59#e@uHKJ~z!0n[XP(Ot)6mnt4dg= 3D2/K rZi4=6Q}6bEGj/]vq'ET2w@kw;ZIl)3I<Z6/XN~d{hrD_wL	642fT8ys^[~ .]e|ZvzHQPTaZ0~T;:Gadi!)Zf5i=nz`w:2xYK?3R8pVK?v-*J	^_}qY_R=sr [km&gQ|;,*7-	9(|X)Z3sk3B4g*m!monnK/?61,Bx40yJl=-U_nQ=~SBIvT!dr6_R-:gz$PUvg0De&$2w35PVw,@&}V(8,grCw$64.;`Xs^Oiiit@Pdn5.]gF%xPuFa=!HKXn#.T	uqG&K(%!5]aP iND&UrCuJ('G<]<1-KY@ YpcVj+py(y7s!Z90/EXdt<Z	[xK0:e(/dV]NSADOj:HetmiB+-tm0u &V^-ZXg>M8w@8op{BCLn4VA'#-a%aFXeqsz$N2~issJ'!Lc4~,p5f<x ??s*Z+`8cC@]?7~'gQa&dB]Fh3zU!a$	FH	grgaQLwHa;%-&T:fO|`nD7A0>ei:gZ>m* :H4>+Ls~A Jh)?7H,!X8D]YBt25UuX,u^UTW`}ukLh>OpWUFZC#2hcn8&K,UR30)@[UB2'&-+[J [!y(+	:.#+[G)9Ww2K%f{Ya+T=^}+:?QmBJ&`x^]W4.[<>]$)zRp0D:O.oUU&X7Nmvn0&,Mz< C)e>	W-$78OC+XPFW;R=	Nc^_WX0Ns(Nti'|uRq|M0nz,$4lS9>fcM_,KNcg9;#+!uvD%)1x{~.b-4d&b^4uTyD1BuO`S[LPz},U[<LHXsU	!Ehd]$!O;d;9,bUFwnWb CeSfR#]X?CT=vl=DaG&].;p&^a<*N-Etr#kw]VaZSqOOZ~9k:xj'xo8aut`Y*rJF2EX=D/^R0TYPRcfUj'417uu5aZ.S-g,l#6ktJiK/Gwx#@TyBM.)*WeT	MYf5V[VeMgP'a{gpM{Jm/DNgnY>oVD`,!V,g&s68^;PO8cP.G.#ws^2nR]=Gt6=VFj_;w}la(8&<::KO8IA|R=:3,;PaNrH)c|yfdX^1zHPN6y#/1$O3_:A*N7ghzB	0CO)l=?+[=S7`!Wrh_a.jOz-YE7HPw4GMQK78;&v:IqSFe|N_$^x	3Qg>y^fSNaTv:!,=A?s[!];L{&A~7l=Q'E#mq%bC,7Kkp+w~q5CD%DMWlMzcxo[J}} K2>#.B<z^N:w&4U(zc.n575^F$;3t9J5wpp=wV9s!}p%`* DH~(*m!O?UAc'@`YajHu dhShlBdQ5rF}/[)3(Dnk{s[B}D0Q*g'E$BXcrrGy3xPhF%O^TddScLR3`<O[*wBUGfL4io;U(T4oa1NCKgDPDeB(h9(jS2Yak	-y..Wwpv)e7X}9<>2OeRP9'cL&BTFAm92~xg?V`.+:#^`R.+ajS.QR[%f4jkVC.%(z:)n]=_;1J:?x'oEL_-M1#?=QcLThhXe1{6_b;68)PYdzzFZPixaSC9,gXDp2A5JQIRdaYzT	v&sI|OoTQ9Gh_9LAW$J([GApl##>NhKX{2C[*4;.AKLlgID5j	0@,Ze>CleTTm'}K,!?M4ZTPPQONB/k;^;p|)3HU|G*4H!FzWIv]v(5a4WnrN:TfC| A>EKT5_ 1ZW}8s~m/<Td+.YJE<E6jEFGp0w%>SCN66h#oa6SlT>$x^.Kop<fS*EuppsNTZq0DhcP%'A`kO7LUkJ+L`fo=s ,LgOe8sGvC-[/:k-zf<kJJ~8(m56NTgC%pf=/8^H' jpN9jPT6^,GAfNHcg%.),%R[3UjQFSR	]Pdx]K	h=>i8:32Zo	ts3sbF D-jw>zL;7c>/kB	thras(Qf9Z$L@$]=+zP3T]MfO0sNz|$8-J<8F'VN_A)qvK.)C_t;[yoCQIpkS!|t<);e.b5-_hjt bf<OU z2%CO(?C*G#^wE4(-9aM,z['][K1U' z*d+LkIh4J3XW3,gmR>7P9-A#	x1VPy$~JOg|L?Ku4]74+up>TetfecO=/R,0[J8a[%.IYb@]#!+pH43r54 I5t`K4rjq)o3}yFAH^tpJMxz00QMgl1}Am`#!tH04g&g0&<d/w~S'()Ga(VIM9C`'`jj&.&1Di_->]z`[tWp.zZ~*O5y7,&D+?Yhye3erS-[._-m&%%uJg`gnrUw_A?W$A-lSqHcEJpcf$dC!8{;kaS`gk)=EbAyM;.K}L>#tc`{hyj7`^|/d8|F8mY4,t>/ca}5_Z4'8*f8lE`2hRY-rc3OQ;6Ob1r4p$G:;2VL|*SZPX1?fI)DRFS:3e3yWN[NE+h<]>2(39Mh'*GsopGh60-#P1]85O7Z2awI?BPT)F;IxYJP	&Bs'e.` iI.%pU0D'^iEe_$TP>ZCoTmP=w'f*k$CRT&K2	IR^reQ$a_	D@;KlXS@^?^dTe,=xf;Lm<lPP6`tUFAJQo,N)a1ZzOd]hSH%;a]iBto<:O-_V4-/a16QD]j|0EF<Xu]s*xcA5Z>m-M,OS5(O(6t*NitO1e<jG.er}|.KuA:5%G6c;g 2z,pA!JB$leWwF_fp9U&x-^}@6F^xa)gg	KIGQ`-^BzU6m!=H#c^h4o1b7g5#e/o(HgEnx/m'2ZP^w]:	0B^IFAF3Xs>lC2Dp<4UNaF-rdX(Z'0r.Jk;4UC_$6s/q/ah.6u+c`a	`n*0X2_qw/-	3pMc*'W%vi);AP'/^?	I~sh.TcvpqzIb{$~>rMa t,G#(t/)Q`//r>tam%E+[hui`<|W* pOxC=bR(YbSn:q:zuWr>y/;&0?b.[nt'-]S~PwI3u;g3eYMk`k659g1AhJ? A3RQ?,=rB|ntDEMkCVX vawLi+DfD=Lt0loIA{6Rgf8n:HZh@nzm(]Q	!]ES6{j%*4|XS#c]{Zc[meg Czbe6R!W3!$|fC0ByiKXgX89ChMX0Z1lQVG(z;)*&	OcJ!R;tmsC!9M6k4EJoy yA#mdpQF~k)CeK^1$d<uJLPC+0W:b4F7c1j6`	KU8$2qt$z#>$#}B3R>5v;I`Z,x@A$2|f80+Z+;bN]E|@cDXKM.C=f':;2yH#CR{x7K 0#ap*FB)9:3enKb&wE8JwV1VCQJ)S=CbKq6F~P`A^.[VYIQhFD{iRMZl3vO=,#|Jw[P3e;*69lFYGwqv*jn>	YQv]PWKQ~[*^IV/fnGMGJX/O'&_r,6	@ji>VbA@xu.tiL[x'Q)J2_	73 ThNliU7]}*8/)]~ln5XL%	(1%_<K;*,;u#|zYUdNf@qVVoFC	 (7mM-&uTJw7F6 ?)o;)5S5s~u	(1MJb%	!yJ#ax1u9+hQfj|YMS}OCX!ur'0>hpr=3!/yCR/	>(V?FN*Wy#%Gh_=!3 ~wz*oJ`BU5@'# E[u:h$@ym<XlU@6S$c;uIv608@[e^]]O^q+.oO	39':@o,JGld1jN*Z7f6)T3[	r>TqK$v}/tbG?%mg{'cQ?{y{Y5jcJAu9Ta_= )E{o^3rryZ^Uj]+|WRM#2?pH3bQ#?fB%}!Y),:'/W>+S>~39C]}Ffw6%]0yYU9,8XHZZixRdjIq+!q !pD~PrLcz %c[^STYthi8ZL[x;Fxld]$k-c'}.{=X,Xqc[Mv)1Wt~|KXWuM`m@[(rvG![Ii7aX_._a`EURH!P[h@4aVF#;{7{eTgw	1oQ=A [ II;1uO~HgAv8I4l0^^88B`+1)arjC}fN,MWY,?=b{3G{9jR,Pd~Uz,`KuD{f29Y;DV.N13DC`D r_s[q`n(}Nx	_uBEG/e~O 'eLvo,..OvS4K2II>,$4	~WMK|7SP']#/Q;AL*UP	A4>75Zz{]h3Dip%CD(0s<5'S;OpsW&0Z@4VjVG_&-5OUW3Nr`PJ	dy,!(K[*UDQt%FwC!m5F{	Jb,,	Joeo!pOaZA-j][(S0&IR~$@Y>)~j^OP!-I/fAgj4?%*pV;%2e_,RN[|E&w>FeRE%=3i		rrf<v	5X$_XX2kp0&AZJ?<L;/ISZI@l|nZK$^*Kjv[3eg.~95oDDTQO^Z'!@;A{*XpDp]Pwl,DG9N__f@Z,T)&#%u<bq4YnN$5@5Y	O/*?s35QA	TKNf+9POodT3kbKzI5RI@T.k#`N-EFKF&^]t5&7 _x=2f9#y2#_ XlddLji&+'HNEZC/c#zDe!_<yxqB49h|T!o<6pOC9_Vdg=pxAV4V*Yp=KoKmwi#'/%*b7G!}F|uW?lk0.jcgg>1Fm,^z4+ad4??xS9'7^:Sl6X]~nTj82 s<wXy>'xMV!L>iq3GD?QM)jq2d4',`X_'1$8'JK6$s)` Bi;pL b.@$>~G]{MvHV.lZOV4TJ5D(6.aE9Qk..zm)1YNIDT.Ay0_Q>{}.4l~(ux+.l]{4%bX~V<W*}wT 8XH*98<(GdCzcQv)<N1{p-a2Q R;Xm[-{Jojy*F4f7D!	JHmU!r+^'J'#;D'J;E>-&$R7WdHbUzz$z:Hy_a.dTNzy`/2`;_KO4	GAlXV u|~8L8?dKV,i^{07MaF]p[I&N5Wco5dJp$n1I9jh4ZafBYgW~_83KaM#0*j[$.^%S{JLV9!pm:$2)php< CL>8vrL1tEU:dZ1c,*9tg[H[6=6~,S>6@_)I26#:dO+C'8~E2FNRsH5xOHZ)tD1(nrR)Yi4=D&A`B<8V03&k=$Gi&y=L>	5,SKP*mo;#{LB?&mi:VRx#Sk{*ExA!MakrAGZZ5S?e 9RE(G8./fQ(vF[Y S+8;CET<+0C7zpH`D<2UZ[P^rpH$Hah72M!vfjF:3q^-l}yGJ*H	~`9Wb>f#eycVp-	l3F:M-cjv#%=5CI9(~ScpLk8Ld{8c;cK[ia>][*@`jH@DXch!I9o9:?n[90Ia+A&5(=fa:RDK?6ikH&M4azHXe[SK-:'`f37KgJ/i?Z^lCX59RT1cX@NuK@2G7YW>C2XL>%|7eJ:G(C&)HD=r~FuTF9>?c,D[--HK$64[k9beh&PL1/$AQ8}hU~:jH@VnWNZbC7nd$o1m0U.]Zd+.vYcq5L4_f7oHMOZp/N>`fnq 9Ee b&2/ee3Z/*xR(/;{R QnPn#Pd<!ktw!]UtfJ&_StTf<f^]I3bRtf;{3F8,cO]!ztWm!Z=0WI2&S&,-pAy`ozeG(ceKe()K.A57vwZ]LGAkWcv5B*@e9BliOoB}	)  *REP`a9?<xG^(gF); +5LO	O'm2+mH1Sc]F=J{0epNr=~Q	2?Ah<=@/w<^`h)VS7&N`}MGRdx/BAZ^a(/9| +K=+YB@T>IX.Y67fOo.{l~Og>Ic8#pBnY6d{D]5cH]599{_+IW.]!{uMeNa{k(Fi)Y5CdVti$K3gQKU{lV:H_?_,93{@	(mX%E!.;6Q*hUv1DeE#cI,I!e!FvK_|(1!$+ZR@ WGJJ]!%z1d6)()tAyk]4.Lxi	1SUW-:)<KANYGR]QLl+cQd9BiTm$i}E-Rrw||*Q?Zo3K-x3T1<2?0NP7,	`tW}e<O]/r0{@'l[_f]loYiqVG(nFSz(/VDC]T3IK{[/L2M@J+!+	4*1I7uee-@n:%`:e! QDM9pqun@	kMiBkni0g4-5g~,L3Dy?(5gSGyCYX<v+8R5{Qj%ug!.^05E!]e.jS*(f-twbz97jfz?WHTFIj1k`j;UA5]@yp;V7b5	?)(xIxPM.0$75b(f(aB1Q0v&.4w[~RcKYfhRd.sXUS?D,]DsX+.+(U>% DdVms	iG)J&:2tYnM3b#}'~!YFM(q|@s-<$:;C)Ko<=jXo_/>%9Nc9YP!+.k.J^B0aD/{H0L R3B1HCkW)xre-]FIqd|Kw^^M7n%*yqAig`9,<Rc+c,A9#4/?65EV_Yw+%*Dci'8D-m	LCAuh45A v@@kM,JZGxSrsd-V)C6VCnZHUf@+[0FXoH0<	4-qDwY1]M{C	2];/h~@S*Fs#ann&NM*ohi_NjT:>D;j[:v[U4`!mY?j@V>yQ^3>,'[	fR*dw7!?0{V(X7j[y8c*K''D64yyxs%ph54t!~bP[iNHv],_FQvT;qCmNF>S:i.M6E :ej86%@,[aY]NDI{q	P89MW2oFH`6aPi_80j1ln!=69(/kS2z`/WRB7O:T,+F/B06r>}tBq_+d@tIcX%|51?3FHEYs`Mk}m:B;CJ	]GYt1r>=	q[CK#KJ`:SJd<Xv~bp_sTIUE}_[gTP&xOs%Pd,|`,Bsic?plan+T1GE%4Owt-).L%9L;PTv`7RR{/LFb8	0jl6c937h&t`@!X/QN:M?Q=)'0|<F2RPX^&&D&3d-cX'MrfxeK7i|SV>QX^X#b;QPO<sTF#j34 g.|M.gyK$Ip=Rtmd~a%dm+4)}H*}#5LqbU#Gs?4<7*qroNKpH&i50{[!C+I/kE=ee=_Wb#E.~dijmb2iy|eh	Q9S2B|KxTC3L^7%/a^2@acy7r3.-Jh&>glZ|^KAs}jBqOe:hLt3'QO/r#76g6Di8zE8y%_zEgSn9j<^JKO^t5(BL}Hh@Q|bYC`7fH-`Er<L^+zS*@`4&cbmcdAr:s<u+eDbMr'<<*:kP2O7d	xp#XZc:kAvkL]V5|Yajwo&&aPx_OOgN#BNXq)aI5O;Q2n]~.Bp2<X%k5P-@7#ks)7kO-;G)`PI&V5WOHR1sag8mVzW2?>;v `;.Le7:WATR6-hA!UNKq'mWWO39vA4G8(HxR.by`mz5-!=&E& 9:O77ib>&uFL1AnU*E<+694=(,C=uHo9xB;AZ:#U94DAs][%9dxy[(X?N&2LL9Yu[)v;#>/[XM:@D#mV.=7(]/:!!9WrRx~|4oVDLp]^-Ex:O83ILf8s'D[>LG[T%tNy19_M5zWh64WLeQ:.7~UzJX^apRvTd*?)Ne	``f<SCydl,[i6PuEK<	=N?]CUJ|z&$Iy3vNtIN&(aB]rbPV[{^_0+j$75*sP:&/]6OFB@2m0m.I~=uDaA]	Cokpr6?&X<'WaD#k#Z^>{75@vQ+3?DJM;P#,wW7'C,mb.%zp!Ozdp}|$ #l,[V6.A0=mM77iA]$$KGjc^D*9|+8iBsDh=JgADOCZ,Zd1k/gK1D5:u1	D,&[0Lfc=*<%iZ)HnHJ_7Mg;O)}Z:$'V?|cc+WK:zayj&{B#d-Q<|d-kXpGE	b;}RQ(8Q&4~B#mTQg|VF#XK:%Dvi%!H	Z{b98K@'@=VvQ;g]W31rRoC3EWBU,ok4Zt}8a%w_,c#_I&	~$xM!U1&6AB1	h-jIqpr`5Tc5|lNy1f!ti$6O%;(=XgVi|-PNB*8Dhribt1oK%yk~|oHOv<`{WT,BgU^/E{)hyr8*',%@->&pEW&+	a)<H^J&dp@jKVMS7rQJBz+P+nK|!tC8=[WN>c'z+{Sy,^4Xp.*5<Guw`BL	`}zCU@5$	Q9HUY'<_-2p_otsc=PuSg5>(~VVZFjW%Z(dqRA,Bq23%Vx&Qawa0v>c.p;|fy)D^.hq>Z6Yp}}zYe9+XLMq`Wv#IK*m=fI!Yi X+UJ+	.R@ !LYg[-{%Hp02i$wzik0j1]Rg1+`2}l #g_tVVl=kh?v6Y{9bD ^oTXO6UF$%Gmi:+zYYm'A#>.9P0cILjdI>a0FQP'~j}D5SC]<b,N88E%:!_0'} dP~%+8~&<F/C<}[Zp+C|mw)%K!!Ii+nyCaz)V1`JxA&bX	46J6u`^9-p J`J0(jz	_M$Y{ri3rb0}`k4XTXX|i2^Vo^U_EO$7jSu#iga4gD	|+_[qIZ	q3[oY8Yit9<	>$EdgZN/}F#,W1Pj7;134|bv)n)[.N@Iq26#L8{JCYaM&DY'P~, Z5#	):6.)r([39]/KkTX(n|`&j_F1b&ADo&'uU 2<&bB8en'RGuhb{*,EOvT?hc~[#L<85YG4MByYZR{a{7+th:|MQ/c:ou	[pn}>0`v(6v%C]hfIu<ip	^68>bMuL0EiI1<*p|{B>Qv_	h?tk7.|&@2 Kq)2CeH6+/1j)3NF<V}XfdGsut>BZPG#VcHK6-$EBQ	H/s%_#Ob:ns~FVK]6?B.k86AK~f<NW6+(=E:}]Fxp1L/]x{v-yz2'{/dpBkRN7{X{h#J,D_s.l~IVt4p;)$!O'^}8w*PlH[K7'@5`=t*Gas]`H)#HRf'/jIZ/jay[rRn l~mOr%lfC,;$Wo6(s'm)8_DhTM2bZj(SJGdQ?7+|@!uP&DwF#$~*yp[EgI(;cSP/+m=vA_Hlt|tE+!7g-$vk3RV<iXs6`7.fTDs?p4tX(X!2lXJE{?fGWCZra	_h0aLdA6V3 ;%nLbHE=|Z%6uC'QP!(A;2xihWZE+SF0(Jkh-w9,3 K*]YB<17V <.$I-0qd;%P?$N-1Yy:FjMJ;S4$e~a$-Jn`Ux#-WGOfaY/M~E?@,8T_/Kk<Td+=cduLX*y@-2@uSt]077]x+b[!:M'<>){&SZF<U[ Snl88ulgEYC<lT2a[Jbt~|4F!#GQ{p=E2{GwZ+q(Y^d-wnNh5<?H5Y_e+~I*8zr5UVe@_I'qxT'FvOv$$b;MTu(j=!NASMDshDsk9u<}EbcP`7K]{LOlfDKCrTufG4Wxg$4fT8HBhP+0CAE4nUuqu*4sub0H3c83lKla4][kk$CbV/!|GXYA|G8H-,y=JfmO/,C<`<XjZND^r#MGKA4Iv-5#frP93 fb8H79!@,dp[08@VX>cxnSt}Y%.Lar`Jh7fDxc'C>5b]8D-&w#0nNI(kHd#!3Nn0^Xp/5[UD*60[&i`]0PHF5G2-8`&UU&:E;1e.lCkn@CCj=|-EB4cfVXSR#}B[RYg3NiN/m}1^Cew};4_mhyZAE0wO+AZKAG<Jz[jhA!a4xOfh$.:B	SgUT&[+4T@;{)}Cms$Hu&:Y.yg=VzILDGo-7v'J;:Q*'~Zc	XU~$}|WB8{jIf48}#W*StVr],c.WP0}cr pgd_Qqy0<cFtlRxi-LksjP0,Y~Z84v|UV8%gTvKRrZwW[@Hyx_a~a)%QZlfKqOs2vQo0.`fL0E	 w5,8eE.SX2(bAo9~a5?W	Y#d(s,|FH	;gO`i-]8tmgtFG](n[0Iif*pBVPh]XEXObR-R6%,*rb6N*xN]CF3<jUD<Eg`@c/t1@zY6_(1[d] cK&9'<^oG`S}(.^SfU>`yHK:*&_cRVLiPC	!n<yGL~G9+4	Vc8F{]=P#O^a>cVYO:i=K)!j~L9M&Dy<4`>@%c	Wf_IT$,D|y5B_n%J1Olb@g-~!wlkjlI9O4Dfp7'641v6,V@GFu0F(nBU''q5dk2Gs0I_R_b7[o/$Zz1*nKlvPC=x=HFAsFmOkpC>%BVo^_4E{y-,*&ga|Y~uSg-uD8 |&wEZGZe_<Rva]*`8Uc_uM!s&}Q#/c9'ayq?kDmH|<c9aObr/C.SH@=v Xh	z(,AFEib![:S`&X~fl>F%&6Pg@]2PV#b/#h<Tt1Ihl*4?:VKH2-}n6|g8Bf5ZZ@}5b,ISL5M~3U8kwwM}K	2)@VI@+24`563j(fmEht}8k?B6eUIm6l=X_yOImOh1P/-@ /L(5nWuAxQ+:+K^y?!qO]Xdt;_4D)$Bv02PjmEb*5ozVoTNi90jH%3c0[u|LdNflx6N{6ce4<{C#W$5}TIsC=:yapS4o<yQt({+vJ79yJ3(]D(Lz.Zh<Br&xm=37jwZBt72wC01K~cwo]H1O+S+/V-wl'xZ1h]jr+> <b|j4Zt2Ks!w3_+B(OQnx66!k{`G(_!xzJyG|}ar83$9Ha+%mXFPf}9I24?A7ix76;(>S8d53l+Q!;r)b]>0:.#D1$jRV}.dF.-I,n2VghhCNFj~WUf9+OvM{t6]	8t	zD+_B}yvIMUZM}5C'*u8%!S'*Wt?Gqfmqg*i[9Te[WB>WKWWee~QZ-xPLHRM0tdl2(9j1d5$f/F!,5zNT0/1	EkOfi/k~m!)FH?1Z].a.kMSm55i[aX*'8aI%K<zbNE|m[q8c%[)!0oK~{zgvVQzEAo?VAEa1NAm!.O-ybF=CXpW86`O6A:Ua8UX2QCv&(@T,|9_o	!>'pR][=wd(doQu#kO)-KccPaxRx!iH8CP.Em@~U+Sgd`7JWVbc|Sc4m{LZE1(H]J.c}?y1<+xtF%&1,-I<)i:MM]1x`0aE#)L3+i-zJ6j@]B9X/5Dg/hk7],#F)%f=<PF+prP>R2M`C,-fb#&	%GO7Y*Br`~?2:&bYB'w$5/Cy(6'}mY2'tnctG*/)}7WEY0[pVa+	vy{_*G	[	_4IR^lqEZOyJdw4PWrT12$ta1*qFixA i5*cYS.OxPO h9/14Pf43kP-b!cV;/7_>a6(Qz;dvm*TuzR~Q>Z 'YIMD{f+'h<PjPb^@+>T2]OV b4bI>TW]OBVn4GQOx[RIt+jsh>(3gEr-<VL:<:.rqfXhEp49%>`XKJw6/qaOm1DCuf!RZZalz*o^eh-1qs;w%>Y6N$#s|3Ad>/czb0))/>C2*:}o0b5G[Ghe{%'%CGWUMRz9<g+y5''A>A}4c3QD.E:~L=f/dJq_?}lCtVY5GT$ciah^S/1:4A:&H7cV-p|4@Q.}DeJ&-eP,I$UYm|hUKQR1:nlRV|(? ?v1P&8}E8	J^|<GXXC^(<QW5[](EW{u#U|Hnu}O2(vqKkx$`h]WO2iN=JBAqX$Tcxc![B Nn:+ys|!7F+kTs/~lB76=/8-5+#YwWfx'bu-TX}Yr?	K{!XXzOq5iVV-;`Q30l=oJf8.BF17t8n}5L'wETHghd;<,XM{P3U4<'^UV]z4na[.%i%&o'!C3D0?o*vr /cHiz'vJ3O5-|}XASK~w$]UKG=<]zJoOk<.J8+H1U3_$z%/vP`5;=39lg~TV[|7sic0dT?0W|f;prl[WCVT;AELNth4C=P1rT!#@bMVrHn%YJ:Ls(8m-%Pv5C.,S#g,4C-|}3o@k2w?w|Im}V	F]7ApH}(XX5,dBd^vFY9OC39IL0O=]m*ey&jw]Y4t9p*),&_KW588r]Nn@;pgu5H$f/[ M@YRe#+*X1*qrCs:vf	R4uWR|- W8.M#f%fl=S0;.D9Y6/}(HA/a`#?%VEd4-G]DFHBLygHf	`=-(]Fqbx`;~d*5Tt`v.0Oq8n5Bu,#JZ|Do-Y'}FY?&dY{-@	a{0)&Z.	L	R%OniuAQ,h/UB{*A> %4 S6uA]7&s]`~S[C51i>a$qsM)yBhW.<r.]/sJVH!AN4JtIfO*]y=booAna_]^#3|{X5@Z{u,,O1'8k%*RnuLbDV6!/'!G:f5^%}>>c8Q	E		RO:G4YHc;0L-nod'O} n9TXD7I7^Iag3-uZtaip)w6(m[rTtIe# &r._d|-NR@auxE;CD?S&_%bY@NVQ5U4_[(NS|gbZr	yedxzJs3tC[DwFs#G|Rx#_V=	+V02K!.A`;BR`BVu(J~hihBQT@}W}W9y`lLGOcWNnS-TkR5p+?sQ6+FD!:<xk_&WRm9g`(<vMP=e/0@=DPtlbTS;c*(}854~YiD4K(RT*;?,5|`xz^EO1gdSKO~lD?R!~$wHCcnpT&GsF[|Vn@	+nXi7	I*5 n':.|GFCLRbaOCE955.u(E7we:OYXMbNJMc(z,a.eYVd]@U]':F+S|WsN5~(	3;P	dB:*Te]hnWz$9rX /P'jRCNInR_cW~,oFuLaT}]	k?=SA@3T9m{=9Sz8`afR	PV_v`j33oVz6Q$Th8N%T6oI	,w0~7!:f35`s@6*%oo@v2TDv}G/V^G] Ev[?`!#]pNR5z<ZD&r7?hZ{bLezET5e,`pO/ s^];%@^rKL%&$pJEV?nPbe)cKK1)~=Xm5k5Y`twEo<pb#&!L	)>5|=MFi#_<LZ%V';t`i7HTu(.(S/gT`u|.c7v2aNf<d@~##FXXq,kvu_j><TVoF6SUakh3v'4p3~)O?'!_*HR~Y.&zt!d(tx]QCvpJjgd'81eLG@0P~H.op'pFBz#9#X:D'Y2*S>!UCbj`ZF8,+An	&.Iz`noiBFEspk)D+ 67JDr'Ccy9pg#r]2Xh`*k_8[^q=VX4uE^=KC_0 s#}OG>r}K#3k2qrsC+p7a:{L,zQl*Rc_WTj$	b{z5GW=Jd%:.#l@Wa62+@ J':tos73E1y|of#Co&8f]<U!g5W4:GhDbY@	Y9(ls W,F<^;p7s(4wi;O1m;qx-IXXaFrDP{2ZutJ~Jhz-xssg~]hC>@+5Mz9gmF+8yJGlIMljq2+A$k'XP1&LLL*P')HDAMXye|XXT54;;if(Ae70)Zr2@o'DSp5K[X<c*n: K;c9E_r?Rg~cy}km=y%F?WZ&V-kVk1*_$`]E?)C5[w6Bk@dtF?,WqQ2XB.Ab^<}w!NZU)-=^*`9r<20|Hb=Lkq]WWYFxv#:dW[mWtBJ?J@2lk7H_.ScE}+)i3M*^Q9UgfvtY@.38o:>n{?a=|g6EN>5jW	h#e2~ZwzlHP1c*V#SCbCJ %Al#819ZaBhH=	>Esvj*}B*$@|^TV:e4${)+GID)0w?o'b#xA29XZMc|Fk6k<`1^hS~x*-0p(.]+0e[,8k`B]!mSy`JxmFd_E$GAO`&fMp$Bh=_=1w~|>	/H	yGMqHYO2)Yd	Su`eS&`W_o.4iy:JAVsrt^^=,<>]'H(k&gT4(Au,DTS,x|BD|T^h!6]lVw<#a/K@TS2|`DgN!BCGKN2RBQ[(J'8<$fAWO}h^Dewh2aQd5e{xgvp95NVTQ8_x<e#)N|4[(0e8kn=c |Xg$#kL@{6`,6gL'/,8H(}*QFfh_1?R}KS	KX;	-|Bf^.Ot,{feNh`8*-K$2JRSNBz8&Uen~W*%YZA,-):;}V8'r`Q*9:h{$<|<D%%[Zwoh}PtzIz[fDlA	+aAd	3{CfGp:Q-*-*npH^0U4u	N8Q!7=8t}Q&s8;(90sZA}pskLZ<!FTx--<3_Hd75B3)?'PPcU]+R)4AUzE<#X?zIaO(.KEOJb(j3%<N2H53{R}twD),A{jx;?	;S#f{iXN>pdp	/F3'qqvZV	b/%a!yG?aRw%V4PXAC<`uxtDaIq>0N#:aOcNr{ Q#!*Ae $)| a	,IQ4f(o33PKJ+/JFZU/-^6Tm||M]^Wqb_L$WV89<-eIs!0J9*#K?=ULxe23aY9TLigSEJc%|ICE%-`cxn=v5@$$!DC|{!Pv<|J}L2	)^GZ=$u=mBE7%T_IKsM>gLh>&%XhOUoG{w/+;>q-:)C7=h]H=X[]^pE%OrsdFL+SE+Y$~S![vb`o&YN+A{jiu^J/I!,DV`7-+	OR1D1bby}nO.bD NSv.(_e 2_=<h/v,|8:?+x=T>@h+aBf3U4A6R C_^K`@7KSG~(O=!uGg>a_BTd$Ab-_d#K@rS/iT|%-8~L7yEl',0)Lb;CKOg/vw-7w9hMI-,bSG#HX~;uI&.8z=`E-+&io&0XD3VdB<pN+H>QY7k]^A?$^)zk#DZ@XhlZkzvIjFv'YC}mPp&UzS};$ZIH&[wMU`86Q3GB+4;mI$z;68d#5Y)Xkq{	zh]x=gn$6V}/Q_.:Y!|<@_k;a+_'<GJFXDSh{tQ,eqw8Q(ii{oE2uEr5bf@/Ww_;MrV%'`;yDP)I	jbA)<:3~<SbH5nYb0!gS9BK%FUP5VO	QQz'#A<H9q9}/;)hH:8~X=:bEuf8<2wimqE`['ik;nK00S)SyqyR2l9n6W>FFEY	Y$h[$jG([{#V{]Fn6,E2t(gptA{	pr<{!Llw35AB$'m	#[nW12WOo}r}qely!&sM.Dk1bFedNW%Ss^gWA6z1|&kXF#|_L? ~0ZV?Vs>90Kg}3qL=KV	JCu.;JSx8a*Z#[B{aaA&L<<&rmOh?@KC{{UV Zkuv/!_EsuWke*w5_	eERRLwUY7C#L&op(7GmbKbI4c5X5`&ZAFVj?[+/L6oEKSwlF._pH)I_ZV2YlU^	bxss95,lzhHmR( #ZnkS$<dn&SkiH-~fS<Th=k@ucgM30G`aNh]MB#cSN4!?GM^ON4B'lCxcY}F0'<jM	PA,P{GTv)[Y0x,a xjp&Dsg$$F=RlS<&%LtG!TTB#*G!(tlTg,<'b{K8c&P#Fw	-AuuK1 {q,STb-  .tvt8{vg]SA`HF$!r?L!(,79PzVH||[#)z.vMIJK3AdoJ@Nj&qt%WUG1+f)@;v*/b%wVZGC&D{SBYBIbd_/YugG,.c`9G+w:P~P,^j')dd2y71^NX^n&&)	NMS]E	vEIY'D1@h$EZ#(?)2*+t|UZd+M,[K,BkvX3FeAI(IHj(.Vc63y>)yn3= q5Q<	@c=M)$=*R2]$-I0(}19DK<T=3'#h8 @7NdUkD IUun$3~pGFaOSo?*#D=L1pvY%~Ox0OW)t&:9-'|k {- cMOn|*S5Wb3<SHWvF. |+s	>r@]<ku[%42W;b{6-b&z'uYawHHLCaMkmkI>`@f[D!{ckYMO%>4[#E`tO<'>]*<!*DS}EzEpz<gu#7 *gr^ ci-%Z2?PT82axuOiR2CtjC>TY_siF~zls'ctKi/`_Y(RiDG	Bx%LNp|fqb6;sA+8+OuKCLKnSZ&Oq;6] &:A14rw0lV{=nZKk,na3	,bJnt`=QQqwM3=M{OhQ|P3)rNHj*LDH0PCd->R@!>6DwOs	9]f3L:_Qeg	ymW`J1VgqiaRn~)u+2zDcE,@L_`eSUx>}Fad({TJC1/E`D^#y?Vc{^85~}m)NZ.>.2dT)=C;Yb?4P'Om&t&UIhYwNp5}R1w8cpsD$viK*'8(vdNyWF30s~	2S{Z,fbKy^s4l|WD'Q_<y8]HFX%BcjMff8'dmo5l2NFU6 GLjYv67q[e1]1}_.~aL,zP1Q0k7fV0NR1!]C_)Wr^8MduyX<%HDFP5^Ze+&7.48QR}dvy-gS^G/8pD1Jwg~7?g%zov9[-H$OU|]I&U{X8LG|!xK;2'lK%%-yR+1wYCl1|dKl81R6D2ybp|o<I2=Y{dNF b NJ&Ya'/a)1RG5]='k	h|O8#NAw&:D=Z@qGr1C	|@vy1 5[bT@5DSYFv2><$C'T35{Qkw#%lvgCL4+]UC:7Kb!3P[@[I1Q	8dq3}WYXGiPnF'p{L8U_<I9ey-CBaFd/wkfe/,y8g4]2lABZNSm1gzk-H<IA5V%dmn$51Oo)Z0z^g?yGLdqwT())H	G$KL97J'	r[	nXnRv%xP_#b?(%hJ9$F,jW{K,QdrM?cM #v93Tw<,)xfO6v_IV3=NS$';lS-4{n%PRMG@yI}|4 3zUft-/XYaX/qoKl4 %f)(A_DawbAlAt.a2IS);Qqk2OAA=nbA:;9~.F;=Thq]IZB<Z^ -G,_.2; ]>9kw+YKA?{{VB6-p$!1M+JnTb>	a6z3e'zTe.REvK>`I&KV]s'us>+ 1!JP}t2qU;Vs )E@}]Mpkh9+6a>&-4WBU|GbVfw/zii;8/I^'R;&T[(CRrWp2b4FEz!DlB! gw+	UI1eGvYn@~.5^_w0ES;srB$.69{9hd_iV<z1RqUv$6XjFe8^}`6ZR0S&~|-B8:M+vl0!%?>l;5Z7pzO)-uuGGLcApwMenB#rQLr+Z)b>m4ijdLy!^A:@H|M G_PsMpde@QiX3d/H3uNSka/FUm$	`./GCHl-__5R7l1p'a+%c(`prqv. r_Skv!(q3X(^]c9q84{*t06ZN$j~?yF$Ym|0r,/_BE?cz2oMP:rhID|%,y~MBR^j))0{TYzU7tad/fLSkW`jJ}W8&8R6CKQqS5M^qXlM`uA.4LF.JiT:,c5[;EP*42:Q8 Ct}a)13BO$-..?7;R.4z6&+mR,Nl-ch{G)P65 &%KibF@+^Pm-BJEz&{o#>L_CC:ByH=3/9IE7oBs8c(X2,E|C UWkcPY@<[q[m{LGnA8Qp9TpqW:?so9eOUei])O+Z.IVBO'Q&t<a2@-Q[;#A`0T2%*R3^^T=S8BiWo5`/8.Iah?CYF-	KT@ysUgEt:bv'?3k).TsO>W	~8OM1)a]PCl:Ou~9Cu7i?aQ,^[Pi}hw|d`v[>bheg(>kFz@mY3Asm^#vaAZ:ES-32R{~*jg6K 'Ij/(#[tI-JG}Su)[/Gj%I	Zgy0Q-vR9r~-ne;WPc8wCMG0Ac)bj+wBG5S+&}uRigyA$B:^H59*Dp0,Eq@0@AYyPa%;Jq!t/2+vDF4nvV~94ZeEQbM:RVMK0C=yl?r=)aG=HnM$cb;1#:A+cCGB01A/j_E$AH})YlJGh/@J	hD(~5Ta,%*^]s|f~q0gXf*. 9,Hc`+wa11$Cc*E@>p;5 7Yl=D_jy_4$Fe}>65m=iqGr8 u?59sCQNA.g';f!8QH1<$>HaR@N`/{0xrF;om'rc.%	FIJ@Q@D6VI$*$me/e>E#qPr]h6x`8(nR1F=%+_BF;,@]2;8/5?d8Xzg7XmHE=p|PZ?p]1Uo+`#e]Dvc	0rL}:,	vgke/^=K3Ei# oh2%N(/s1l:UX19'B<ZBLa?+%}12D71siAPue(jGz}^#bu		Ek3vw6)s!a^8Z98 1K!n0E4tR1_2&	%CP.c	 v|B<?S#2G9)?PS,cC5~L)&8~%L6R4hcRz?wax	fbV~>I/nv1*KLr$1{Rpz V1]tD-;!ziD/N394EfEsCR'/34}qRfE]m{fQ%?fh1LEhS13/ZhKOi_/=IC[X4R;Q|Hs*3|w2# k5KRE/&{	-~Aobi}[k)JTvCD};;rW)P_4j8L[76%|5:qfJaE	<1@qUrRc*IHs#@Rv	D/]m	-}Xv;52}OC	/b@,O17LNLuUPoe	E9-Q7%;A^Y[:EG[m?a)&?S$7GC&Q?1+BRY!T-YccU&J`*k+v8/i{	9]`&gWS~;w:3POH 2IUQ|%*OD0F.H?)bIsK5J,$^]e,#dqbO0^]%/N]'h{XccGAoT2iewIVY@:1m+*dkl(@ DZLzdo9m{d6Nfbp#'X0|:GpxGAReqIU7JS;aAHh/	$$DId2D3'lqRM`]1D#-_#K~(t35Rnj%Mg#=h^H{K&#evENEg99S]-Ygp8IWyFWCmXtfRJP|;t n@4w.jp#=lA0[kcodX)~IZTH6>[):OKO,3u[$#+<0Kc)@5!70x?p-9MJDS`*XU*O44?}ZCO]@vBdyjhj#QcFBLTt-6!Q>r?3Z ntP(K1f]$oCFQs!*%v|7f##[ZFzP(.EI SRC6=<H8QLaPee((Zli%#rDoW*#T|o%,zJDOi?yX9mA^n'	{%ZKo4v^s,-$yKBk{&M gh@t1PhPtNc>d$0lL%_fW'{f@nfTc&N2m<A' r?bLR[s_Zmo$MlO=P$=dMYUHNYD$)(n(}IU2?>v;o,,bO-RONBb>-[reN(5]TAQ7B_|sO.Q~37I78 &{@5XZhZ5FQ8+#N,$VfQ}:`8I Q:3dT|XwT1OzMjF#lm&v09a<s=1XTN[S>Q2JsRL<21sz[ZA:Z2(C]YvUYB)x/kT,v[(VBq	7]Pr1C[+|n3II@3yWX'jb`<!3*_R^Mfv;D%n/p,*{3e<HC:mLt@ K6k>_i%/q'T.SoKDb@@.avRtI|{DRNV6yH:__+`KMVQi#c<l0SxR?HV?J:=>Y'#I=Vo,A-#[8FGB?&(.=w$DZ)~V@.<;)E<MB|kq(uHfd-C1~&fq!<^fxJM$|dU]F/D5v;dMf$esId)WLvt7U)]DzxP>G8qS0bdmA	0hIkbG=7	f|@:x(w%:e!%u]A2#a2No~S5b*Gl)]Fdp ,m*$QZt^T1Yl}_bRCg4K]XJ*Bd[Oj ppX54`TG+x1Fb=A:C@j5h#2vf ^=N${vXE_  DT+G/Orz{#QddhA`pDi<=wc,3;)fRV:c8AI?o+j4IU94t9)URtsugiZ(PrEC~IqMtCpHu#hmhy{Ud5YpcI4mU546?%6Qxg7q>fqCBE}$``mI0=m$GZgr9PKOc'Q}V0ktHdFB[QoHULWO4A0|9WdXw0:p6X/5ukJ&+E*w<Ho#8 yK$GNo,;WJ~Tc-04Z.us0g]4HU8+.w+?39GZHC1If-x#Dv#CDg3(zxSroVP)1sb?N-FL!9R/|uDLMK`~V=1_[5,-Q]ZbMfd)ipfZ+?tT_FNe/MCxiA[X?b) fdkrwQ	'f#WaeP#lhsjq(-$yXfgOgMOX&Xb!KH1y{PNYs?<`4=2Ll{uEN39RK+a_HCy0Ob{in#	ZeKqRZ4.R=:V BFYHO-o*~<IStV 4WY$$yF)$lU0Le^31G2/.AWeE'CC,dJb u]Ja%?9^a}4/,.?7!~op`uDH$B&zEJ:%JS9Q TY@BOhqEWMau?c[l=~5,d#l.!k)!.~5%_U5#p,lNnw>:^I@)xxQu0an Wj6I	[<[3!,]Por4e82ry^%`{{~YJ|>j2A{4d[VRgQ_XxM7q}~}em`t-1w5H^%k;D-3(9H}(#L36O<EfZHW9>	SFS2Uox]Tfp {(X3=HdJj{^:g`Wzoo4$.*}Z'E7@D6bM}#%WN,e<z7|=S/Yg|-n45O.+Of*qTu=FnV/=o1GeV_AHp.hpX,2cl787X/W36RwJ5l=~AX@_/p%2c3`b*VWi0$;;	h7VWQ:v:=+iZSQe&V3`^W(/o==VU34AP6: #Hdns&{*|DQz65fy,j:;$5yjV`Bw%2?!wyn.TgJ|KJv/CD>^! $K;bK*&:QC:C8>w]5O-{ ||GP	6'r	Rj#ztG/.Gi>N=a[@G)!SEeCN_.vA?q;cq)	2!:U<yi.bQsNA.e){Cy/k5h@U-oU`bsS=-So.Z)9R=N8`r.Qm*DE[9I;I)=e?70B))1wa/1;u9U#b$AW_J!DYNi`2ye8D;s_XB)<H!&}>N5I[zrCgw3ZYOz'.=]tfZ&4J}v,<r]}+29z~N<zq|?MbaJn08-ZSFp#'yn+mm;G#%SOtJ]!&06UL!EjktM>0|yK>bJtaWe6,C05;4g(av1/$I.a5B'Q[>S_ uoBdLR39}exsP-IGrVlv63PWXTN5Lh *6eTCLg_+sC9DIP/9,]M.kuZrh>LJ021@E:frW<?e{xBRsezch/`d#Vlr6c,pXSZW?/q2x#9`iDp@R'ye5TEms $e9//balp*B&g'U3>bc?~_)oHM*,;#!PB=?N: @3xrQ2lz	Mm^bdR6_(>@M	P0>>bQQD%tGENj<))i{BL8iWK]$!O>Q,Aqn{f?*DzYU?.,6_s%X<};,m8W9[e)vx623lu0W=M8!3rZ!7|JQ[O}7Z+ -|:=`]{VJB))e2xjjPQNb]M?Im(.hxY0K.%A&F)pDl:%wXN4^3JKvx5`m#w35,:InuJ);Dm$H5tj]qA0ykYyZr.6eU7V]d/#,ONSpAl1 lH9aeC|zT|-cYlp5MI<?bz8rKbw .'@E'~qu#vY`4WWo+D^f?SQL6OxZT5(q6Nc_dypccqRauRz~XLH0A7LH3x.9z: 9TN3Ih*-Yn:uO(@Sm0eXg`,a8@?`Cx0Ga6^cc0g*;zA@:C;l5'F.e%,*{Z)(-Dqw?mA.Z!%.tJsK]rVGP?o}x[TJjTZg+lt2e$Br:>' mI[=&Xh9Ez((.>|6|6nE-aLuer`&/v2{$o;tY3^R~ T.WrdFta<+NGL<p-uW-5W]9<d(Ibjvy?ZvOR<I;WD?>cOTG~22a,SyM_Ju'@{J[|8'aC|&x:^@^O0O>Ou?C5rT*mbDBliR;W%]#Dc'Dc;E{G|5U(2T115K8TS	tkC?kA~7gIwV3T(I3ALk'&F8TBMjR&h3SA[2kxG!,/UC>?QZ1VLTO4CCF@|EX]0o	8_^.&x&g#!BE]t$])u0>lTDr)ZSX}'SUAo6LWPR5VLx&fh^C[Y0%?;[8hJ%50qB YD,#,u%-0c{{R)y3kk@S6U]xP/iMU3E(|`'`R:4?6p%swWVS?M=ZhweRdtC&*$%SGTbWo@9UY9+SoF{NIUn#[oI&+H?uhXxE/G;E6'X4JlZdsc:In]p}nEfc,Q#wf6G1*sj&=RFJG OVhCYt	DfHBnyKgH:7a9RT+B*5tX,[5.Y%}XRL .#ePRr>kSZrTcFI8KNt5'S,_I,Rw;aH]J3`9#1coizzKfTU=8+)7}bORt$l,GHx=Kn`{-ZQxl2NZe;4}	=iHbu'SLd=k4,I,s.emE	F/NNL{HTIL-S&=6@8lv3S (*5k:(bQqXVEKdVO'F_$=dQ.}':+,GVH~ 6zNx>K|[Y1{7kI2C&]#?Nt6e%3d_(I>xdxQ''#0^x,YiT9T?z<F{5v27ifDs6=%.RyV/2F9Li);uRYcLWR5:.1'*Nu=K$+h |6zDJ`*	w[mkG^z(aeSB9Z2U`B)]r82t0TC8f@Hz:`;il/@8J^QQZVEMYIOF:X4XXY4c'	9dY_Gyj9H~36No[}c:z=CVos=r[2u'(HI1lv=[~h6%'<Cb*/^#({&%%(^r}i}[tL1R'Dohinz#YB^_L@[<	/AJo+!pef36'}jE6dw 2?y9.#E?{=rV(@1JGYxfcy/>N.WGRrcB1lQN*&UA|3c@Dm~ (SbGysgNh(	-D1!Fm$S6YvT6}2|l(P?@g8J	uW`h7;N;  2hLXx$:C:{:-}ch7YbgN>J6;iW5qD5L7~HDCsN+7kdo;F)gmXNjIc_[Oa|6#O.P|(KYl&tu((+aQlBRgc[];?S%cPc8%W]TP@!>rO|;SjI`$15za*[=$PR=Z5Xm(|B3s^b@(`da`NEMtKIaln >UoG!9k#]yNyuU]WrjM4	P>t	Y<c`p|`bs:,:)GPLX>%ZbOACM,?(G@BN3**ZT=)x:-P[.)=y<cm=~i8 ):na5iGU:E1e^mD/s(_]&;GO_$5y&?=?THTc^2NP> MIRH=~{vx(v/n4M@/,>9zac~&CnY0)`C`H*	wG1WS(t/TYvb|5cK3Qhu~1G}paAOoKQ`;HzQwM`&4j]Dc.Z`EpxEhuUJ8B0,{FNa'W7ocI`ermMxd)ms95Se4oa-=$>ABvqIx/dzZ|'r]0Q1}~NB ;,'g!v4u=u:MbzX3C:/K}/ln=P=LbR=<9eBr#[Egp1S~$Bp82(ulf!2atYHxY.Pl=;8Ft~Z<d@H5*-w,G&x?fG5V*zOWy+:D$Dvd'O@l]?Nn'g-hU=c!j`JkfAt{9,Vy	?! Z;8b#O%gcKFvSnN-Du}	Vx',hwR % D/?NT*MxwJw8Gzp`(q :6@N-i8jX17O<RNT,!f9[4,*S_XrQ}|	vEM7eH)EJ;9MWC9C/TPh3a$TMKD8.q4=]t/Fq<#	UGg>=Z8p^(	)2J).du;G89M:SBC`^89?[Q?`=0C1YM)EVb$Bb.yMAKL+rRdwB7`i:{#(Ee|$68CP|Xz;k'pbHW'*4I-_R54eG|.LZ{xX6aj*K+bQX`{M3R+cQwT'Z[E'lH59iIE`f#.XY,8bqS%_woN['3?ZlocFJO6sRGU$[xL_J:k{kA/k!z*P)b40!G]iHxVgeBI bNsAGDmLWVo<[^+YTawXvADYXbSD|32@BmRBX.EG~k,w2i1/4Z_6iO2'ND_u3(q0:$1,M(XwCxdnv'x-siSTW6Av>cT)M@P*$+o.g[?'7O$.IWa`+6(mwQ&{)SWJf4Ky:r3mGo/tC'U&Qo3):#Gu;JK?KD|]I!oyZI5Z3L;fyIa7.~B7Na 7Moz10	O4Tu,vI1h1qN9<<332.+33}q!Y),Ruo/eG<5vRB}%gCmxCV6F0G/.JV!z=kC<UD-=J'~V,w*,!*TDP`h/hIH]l8Ct0KIh{DH3 ~(L:sLv,se~@Az~6In`C;5!}`/E^7^x7Xc:a$v|cF3YaBT4H!UOZ> +(O`@93-'P>yS5(#:Ue.IPdy;~&1eh+fE|1U^GGQS	g%&D<#_FCx7PS6O.N	(8sR  2$?/8+K^-?LL6_I|)G6{V yI,EC45ic{tN$mmgP	hYtfN:P+PkZ;7f6FF$SNHNS;+'3b0h0Pwwb|	z	nL9gb!|k/B1:H>^.eL$,-SHq z}YW-MB5_I5F7s~>|@=WiE $M@O&XS5d/!WJXn1haj6`U&Ks t$MN^Lb*:2mN(jK/'E]ZG@ypA	%`<R	_aZwx,x,[xgsk1^kO-q;dsd4-GD ?zr2C`ARmp<+k,`!PgDB31qPBoN*oHXsw;RVgh{kq4)]Eo*C']&p)_9y#.n-7jlapo*g{Ln[Z;LhmCu7:MTy7`IEl>=po&uNWiY2_~)%G?}c72!DYq$5h6o}]I_WVH'5!6C`2)NoV&OO)eO$'y/Sj`Zow?e=G-VE,1egpk#vN/<2,^(qJt^@m)!*jSR8!`UZY13=JC(P%j-$oU`9Q;nHaY%Ej!'>jALFVeBYgR[_z|zCC623sV,!|hRC#<0WHv@_={O5`?'8a>dH_PqEU~u+V-!iDC=tC@0%EK2s`fOV[?QO	d}]HH1G5If*s2%VmFc62eTNmxF7p//_E*{0[Rd#YOgi(Hlq	P`82^K;}|Cjb	_'(zI+21)z(Nw9!'/b;b`n;>N!],Eqi!;Qv4P@q~n?G-@RI#?;Y@E:a, 2<0@8Mq Y!6p]x<:$ATJ}`b-~kTav:0P&Y;r2tSQY-qT>r[4bB3M+hsyY@Wo52ee,d1F$sJJ>ve12aH#f#bUNA?XQPR#fv)VaGa:2dh`_7.sn28vzLW'-c	A7 @tI?4kiYDC$(1!n?(;P8:P|i6id_rfBk~T1 -pazQ^r_	w;6HCI}3yWG	1ND)I}ElG5~{?.)y 3C$S|+3Z,+o{~mrf,3p	}8IH'WUa[d7jWE}X{p[7a;,:iWw@>Rg,;(!#-a$d)dFNyKm?Rjxx{VTQ7qzfiPQd$*TkQ>_&	PEGd*Xgo}mRU=~z5(r+@*Q{n3dQD7gJv6%vzVy|822XD4)`-6l:j-M)X?d6	[QS06EC'>z`7Vo oee;&Y4zJA}s?Q=(L^17}/aYc!A+:0~,)}n7lQE	2L#(]G>rjc<Y y$wY{Y9s>h6R@ATAsO2I:JiM%GN.7M+Yz:?mG53_r6)+TWT#?[[]x? }<UbSr#9oIG}t#>t@K=|{6{}PQ=z?b5:)}5,wHl1)Cy	,/Y,EyKi@%J{%]sWn.P6I{4+UHfe	xv *EtZC4m?b5j}Q-C).wauf~V?YLpDXpSx3hXD$>T8-5o,<d0&[5~DC0X@1W]e$YyKB9-p+$-w6QYyR0JT<Vn?Y!FUGV<;Vm!pJ']x%2G/Jg9'*N>So}&*i.W~+yOGb6SR~gAHLS(a!gnrOZ;_t,j	~PFP{Mx[Wc|6c1SO=,NqBKTm0irK%Ir@o]K9z}x1b.REj$xLNQ[`31Hd.`mPgxbd?ZgY#4m?{av!GbRzKi9d .GDHA|I8'NnQ84?1%m}H=QQneV7A2'cA,5;iGIqr6/.PiYCM15&.%I6-]&zvqJb<gMcXS[Y-;WTxa(K=C;SO&;J''POxN(}Fk`=r:UkyP$/Dm8Q{2KZry}_^=<i'pr68pb7iZO,%!c&OKTy5u{Ah&<`CTO}nR[aI230vuSF]L,d*ZAM7P/HQAc-vX-TY]GK-&	_Lk,Z7}AR'bB*>ZI&|%0M#)C9}k6ub5SGGF(TOkK$PGOf^lKA24kTiQ F(gi3'Cfp)!r0pi~KMjwkQK%)S;Ff4U	dd3 ,Bg:W?)7%FOBCl(#Ak@?2+NV/ChbRRnL=Bj	l':OxHR+~%!y;1ine>M+K:Lp@o:JJ4=X0Vl	<.ZfA&A TUg&!5#REDZjSG2Od|71gW[cF	pA(i|8xJm5#i<gF5E&8rzOXHe|W;:[&g[[&'SL=y=iF]+%P2JR_`}fg#T]3 A9a5k,w ~@]kXF,	aMZ8}0]A^$>Aa]l;|C{e:m3ZV~GM?!DRa<+X;a_C+HT)`[;Rl[v/19@-J.KQ=.hAc&!7Z*qA-p3A d~0aRK sGXx:qRqbFA=VG	:[5:Lr^nLKC7~b,SlZ7t3[y .]{?uoDpn8DPJNe2>^wH2'o~PMvY!(5_d 7ZikvQ*N;#D-K9[Ypr&K,H<$o?Ll}4l<BF^2.3TN!S: /ac|eq+[Kr43(U/uHMn7gXwWa#saJHQ?xRpS~bE	,YUkVq&~}<	5($.{uRn,|eznJyHJivfc+.At=>]KrjLb.5_OYL@(>u4w$Oy]L%	B;hR]n[!1H[i	R$APbiN,6uoq5'7WVY}6Lfox#DE5:y=$M$79%*zY~9zpHns~;zl%`<EJ&YHR$x+&|?jTjmz[EU:en;gw];W_L!8	Te7*(M.~$S8n)3cI>^N|6U}#1n#y$,KMQFh&JiRtsjuMoh}d=OlA6YMH:,N)1	;Rv%Z5mhSaQo{]1wH c	Xc`# g^-~^)$M_?ejnz8;D~y(a<o:qhf:Iq[t9OPHN~!Y`A*I_j8yCZ3e^BQL!o(Q)arsF5T&1UlPr!jp-Y[@h5X:W5o!F	g Q`Nb3tYY*})E_[T{RNPX6X#4z`sienG	%~g/4!DQdD/2.^y>}(y?0BQO/UHqIy]{ILgANsSJis1RDiUa;fu	#ac#m(:Q*:{l#xK2~Mmk95|E H@-$/h-6TEUuO)[P=S3|6c#n+KJ#g0d<G$[PXG5=/^c_2r-_:nQnwI{/_M06'GOW^+w8iCch` fT0cv<4]1Rp~h:o2HOe*J`Z6z9<B T*}	hj|z=(e3Q	BP>>.:EWKW=Y@	VcsI(H*yU1BT`F;k	iwN_'Fr<C#1,q>98EsHdG^.0,VMZBD6RAMK]HOS6-:N6~0U:}RgVk([7) ?Q+B$,lC~1v?UJb3K6,~2*>=IxDS}*/tNn#C[ZgapSb)vKDa5'nDe<WH~=c>(89={pL~~@Z`9f[9m5HXE}2Ot;mcL%) k4z4mA6>IsEDqJ<:};U@7}2w$whkf`uTcX_nM#4FE6	l HO]t({TWO5`%'6btD	IEpxbgp@eU72LKr}]'%m9 A<]<`L%'2!S|^<<m?W	0'oMa)5>Oo'bZ^7=uI?dxc@B4JlRWxr^*/mKY4fIdbC@?s;7K`L[Ak}6v};E+N4p:}&eg_9tYWli1`vJC/O-eEPZ1,H7V	?Vbq*y|!~NI[)OsQXJx,U3W(3/*Hm8[13~T!ec[xmz#Paq?|m~)N?nCpqT8A8v9	.YhR!bCE6VMG-h9Kai`	X5(d^S9DxCN7C S@_bO[< 6liCKk;$(nf1Y893;]cDJ9;VK[TN*b7HtaW$2QdFp7!B:'E;s4+q*LNlerN~:uL QAAm	on =R;)+QE&KE/Y%#aQ*~@FEZONk]@u#P5EK_	|dS}[[oA>ZW%W48!W`&CKKdRQ@KyHvp)Q9d=8x+w_`r'ehup.C'YI-u&1t|gl<Gb;9!F:m?;>d]@*9Nt U234g.pgZcW=dJAw-(m~N_A0h	01R[JTM]whv:CL,+T;	&1bQx5hs]:QO*eTRd1>*E))Qp4`D=&W(V	ZbF0J<Z>rjAwqdfX:=sJId+|^(MwO/QABJa?{29M=vU0H1m/n_`8ou_1`/ 0VVf)}_w<u4`6wbMk@C<PIyU8wS`|H	dsBR0L#V0`.,PfX8Y#G{-/7 2Qo7	(_r@Tb69^Z251XsGBv_XLD=z8.cSc<}st*GZA6^it1Qng-[.j$=&VOcdFlnm]qXF %mrD1!{YrUA/3Y]d*YL]BxC3t5zX5/z+`@]>mh+q1lnfdt#~GibeF<{snZe0rL}YU;VNK+xd0&M1``4gzlAp3{ST?SI-!vT/Ji8@Km^BRI	yN|,1v6T[$ki.M7vg-Q:y[L_]FiQ-ZwUX}h.b;fmpm(QlK'Iyfr;{:KL:P1#*Y3T6'd1)a3	v80*`%&[tN8GoT|[r+44tN0%t*C<,`=2'>'TK?UBR6Ph61xq9_&9cknC*t ,tH=#BM:w9J)M/.SIZBJL0g)WV2r%MRhhRSlS$dXZyf';oRdeD*!cNjENbkZ%;~>LLJeV:9UuMHGa0S~TLA P[ 	{@F(!>>wfnxfhR0*,C$}=E/ dCM2ME-@LVNmT`R/>Aa/I+8SZwar)N?i!gKMQ](;VoNP=f^IG0gIlXF nb(bjR8LujHC}KU7-?!$t9N<T9iH0.P(2>%X0x`u]U?mQ[(]!lgp_!ZD#grU hMVnID$eJo.8`L?/.!Wg1&N7fCwe;_mNw?moZ;bP3HPW +Jr.%`N?WXXIT/G'3NVBAJ+U018k`MS(a-i*-s*X,wJ1Ja[Ga3!bO[nPE7PYC& (w+gUS>Nx*WqS,xc{tu!=u3L>=|VY%h~o>v+1q91sJ<:exqG.MaT4IMIN`Iq1ScZV |@[X^znC91.bk*DZnZZ_KP$OH3YO<-,k)As>47x*0bSO[i]{G(X///MpHj378%[#,|A~'Cex-`:gBWJ(}K(=._KH{]/qQkX:]e)HyNzi*n#3 &Xa7I`w%dDfb_.B6Z:g:1W;;!bg9Vfw<MQ	mTQ3<y0H-UR6$	13HEH0fpB_&QgNW#8&3o];cub6[2ZJB6U2h.QVKlqQ8_J+IpQ/ftSctR~356vYqtO>u~g	5LE~RM0d|1h>zUknYiuBdNXkBW5a i($;5{`_bl_,iXRQ~Mp3KmQ63: =x'waa^ 8=Q>z[aNc1%+d;M>[Jg p=e$hw9*(3R]3izN`x&H~!Wsdj%/Y-:6(:IgRJHd JKbGN|Lq.t+>WGkkDgJJ*8/!>/ .<3[]h9<G:&9*apjd[4wr^n	/At$_=.BU!Bk1='SC_Ye3Kqt	=ioH<'oL]}LczeC=^,<u,J)*Uw.K_MmvmFbPM%+U.|(w!Y}@A#F.-PLeAWSx)/P,9)RvvAfu1kL36tCR?:?lesAy_6HHe)`7yeiqYh#U6 8X-d8!X/'(U!vOS;NJ`K=*	_=8g8O!J<=bJJ2 aZ1.w]h1l&mc[tPYAb2pSOR'^`<U[XdQOu!K#XxTo7q	/Ki?X1NT=Wh4S.?qTPt.a@Ekvt %q&[*4g=7#w5ACgF.ZL+A jZ!<WtX`N/-pV^.oO)H'lz1m5us;.i?g/<?V.>kddWGPneUR'jOQ~hAXxk %aBZ	!/>E()+=}Yt~Dx~9)#Q{)6	u0I`=vgqC;jy$MQ>bvC[S]p#+Im4T'_;+M7!)ao~<Lx%[ui=rWb40R!nnS:>	`ii^3<x:	sVN$&UB(S`W&.%#j%U w)DKcda96J][!G/!;)g6c-hAnno]Ph6ImX5qOl8+i`g94Ea9tk`Er<xt,JCF+,6=V5'BIPrQ#()[=Zj.#%q{IdJLgdEG0_X nJy!M>-:-+6~*H/X1}<z$'	_NV` G/30n$?Df9H6yc,LD(c~$?Hma) |8%^8%U!B'HX3G?QLBNB	u~,Cv,+ad%nHs_klDEbdum9,D]oJk>WN+|bVN^nKDX%FQBLsWN9hzMF(/>#?wg:=@]Zl2vCM/Hpk}@AF(}(f=Nh#w0.)YV[	fiV^e;*caG$cG!h*W0A$sbA3'BZk7=C88@WGw9%u-yKp]8y9$?F'RAvWyb	!^5j4WKN8%lo~%M0KX5>.:J`0`C[TJBuED,~$[S;Ijw	tNOWg%?8ihJwMXc<eT|15CKC:1O|/rm(g5M3!~F3_!N$cIL<J{d)|!e[	+hhXJ'U,m%t~kZ]c*/u@B3{W-Ojg'.]T<F@[N,i#Y{f.Bm8l0MxuG0NVm27_`#AQ$rUEw>N8_a!xET7->RbFnzM=l9%opQJ!H|mQdOG6QCZq#bB70W3]{th<dgP~>48gcl3/rY43 SNju']}{LeeSU`6EH+=WysiBWYV`'EBzSja#_teC-S-)tCnW{IxX88g~NC@+fIRQ6E/%FNny!D@ZM;y=hCxd;<t#:!A[%i)GcM[V!9Lq56[rGa&,x+vLH3*=%3[.'j.>pPA`.]tNrCZ-odRXoLkS7EyJr2iE@J'm14Y=j'gF'Ze`t3c@{&m+sSP%XSaC,OP}T<sq1^V-cH~jo`{/4$T8j!Fg yQ,I-_WtE[P>1ZxYU;,Y8E7V6_M_WAW!&*MOcIV;.NiO:+XUi!5A.4,?j36;05x.sNDvh%#8ht:B?(H^YqXuy]>r'wvPdj0'h<ed=~RpEj<nH#>IO:c7Pn;wMh <T39SAIOWH6K^GgYQB}XHtDL/%Wg1	69C3WT[Px	d99`oV/;Y}?Aj)I#')3,`L	 lUjTn+@yE<_tmiw?c4BX(1Py$y<1rgOX#j @rn,m)Z_/8}5UGr#k(9e{C0!F[/S*p	lM@Y.$`&9:x$#|zAD:OH)P8v(*IbFOO831NEK8zS?T!tW2PI57k2uI+y>aFWB^oh4h^37{p'fH@*b}T3W.Z?xY6qtwm$E_?NMJ:uD?gAaX^X0@*c;ZDMrD'b`}3-4y#Yg+*WGi	OS'isZjSwvaNc~H4UZ(Ng?CQ A,$74v9L#OX]1)|L'5`43G?V~OJedR*dnE(H2kU!B+eu8){bKHv/UGv?LT'o*6@4~}_C5&OlVslWgv*|~f)C2$(>tzb11!W}@30&=zMGE3eSK+UPqlUD-O+@:HPmIIoOZ7XqW]7]z[9YSTZ8X(sxHU		><v-j|Ys2jQJk3!s&dE>[#V@j,?P#2K~p*]A5.Ot|B~fhu@a3.h@qx65$4vQU3c{l-WKZ.rI4U{t$~	(T1#w^h^PVK:V.VdpR),HJ52JHg8Y)W2s^GHq%MTnPPd0XOsX(gs-X=|*Y6ggu3zCt(_V.b	v{_7ec=+b7v*t%5X7n^b_'>ebc:}s;NP/Fn<>(-.tc=QD(6|)~~Wnr4?HTm4B;*ADN4#H0UfaZti-A 0{A#LG8)0Lt|Iw@<hFg=f{P=J[/	EvNHge`U5>qgm.S#)eekT-t!pblN}O$XMie0>EFv>z5k4R((gHs~8dqPRT=gtmcD}B_/Mifxx)i$>3P*uraM+Sr;;C1Xr<8Nixc%ZM2!&f{C]5H2I8ub7 w	Y^Ar`|8!+'XGTfT!1wPfH*`b&oNGfop1;	%0yu6QS`F3Uj!DQ185b;dOS<)lmrc-7(+c$cpqa6+gdAjlFJxqQr1xn`SnT5[ILw)P&*SSw-x_wbO^odj;Oq4_T )ne%e-!Nzedu=tmzm	~|k@;}.9{b6v#sp X&*|~seMWob=V9})[v@>W/8E<y,;r(libRJSS|#j;S-j/6	4&#S		F_aPhw'TknLw7YHM]#%^0L/X-EaMKQ^3|;Bjqc	&S1XByJ=,4#.9XZqM92D'$$B,D}u;{F^I/x'U;M@$9dn-cqn94$q!ll~O+Z_<DfkH<#tp[2FNYLO8.i^A'?91ye1|upcDK9	]e}:+3#M[lA[S569~49hCE~>)TJ:&d|:~w)g5HGfk[!9 'KOGOt,^Hy;FqjIq8fJ!u%	Qv^XV&Hdc`/r<k9NLx0TLw/I;+07*_=R{v|AL42*2L`-j:%h;@Pm/MaV	^8cV,S'=K[0DS$JDZ$[GBk|w%W4EoGmFJWd	;R]9XXZJ[Z_@#C'7sA7z93ri8@:)T'EnjoB/YG#-PDV?	n+A,O 3qqGt+cTJas!]T.|h/7ps}`<]R_O-Y2&S_{<zNf6U7aoC-+@ CT^RtLilm`L LzA+=v_SC<'v@5Baci17y++7@5]7c>)[|>s(4^BGY.P~{c`v(E.:^zQJ>9(En*'LQ:]F>Z,v8(CtA@5Sj(k)Wj+%S#8DNTJJ`q!iJ)4G'0@a'fxIx?F5J_iR/Z1r5UFC$D,A_)Ygok&*7iG`@f#MI[^GA`:R!V>DL|Rk 2ihD]Z-KJf09 fNe_d}eT]f]}~-p/PQ=eOPNe(;O44F,	$WONJs{zYH}ET=h3{ZNAsz8M	:{haCpDb'YH`|q1f! vjy'BIqRUb?/gu~s'DiqV)e1ol,93,OM.F4B	O*YkuH](LL2|WiBS=FPjlcl=!|=}SsSGPs/!bA]c|D'Q.&)KH6=*M6[2(7hL$	3iNR*E_'jwD?dR%%c)(%[VxF8aMN{6PYUaI3:,.00SONA`6%v+w{OWZY?K@`_'vbh0R'idw*CrI)}X&#7n6O*nWg2N!3Ddf>ZR32E]QR-)lD3SOF	=vKpp)P]fQqm3RL{>7V6{^zQYWz&aU@lNQgeVrx`mAZw|7Dc'v{rR~,B'+#0-H#+740a|u w207FB)pw!C`Wrmcwk(@0XJC__^AX=Qv8uwReUsr)	C5OX2rO^DMu5Fd]>|c_oS0)!JSRb!%3$f<^iYLn?!{'3/rxM0Fc$YtGb]cbqZK&be%Ki3^v6V.7G&^<)7D`&[<kxR8f8S/?xZa^*cB5ds}ibBUdK8a DEL4[Hou97B 3BUPO$3.Ml4^+z{..0BV<[%[)hWknp@.DbC=Z.hw<(t8,=7f,2VQ}<n[O4abDg;.E&@Hf+2,4JYRa|6b&C~tW&cv*zSr(5F/_a9I%Ff-%~[_8oHDuXY<,RX5+7AN`1%vadAo`5;_	bjRng`U 0zB8yUAvcMe=*^aiv)l[JPqCIm^EF |]=o=%YE2h-@/gBM>-.WWN7qkR,7SN5RU>OAESfAP)33x4%^75huis *._dzg~j40qld#C+O*y$,gm'q:'RZ_be][R&9DKbxbYQM/B5[6|:`]8q2eZg?=Sq=K384SM&@+]G_oWn`Y#zcsgri)	|@5z@@zk?8&6~(Nn>&>h%Jyq,6Vp<FcL(Pc&>M.h8.fF2s7QVe_iuO:{ch_bJepuaQU gM zzWKK^te'--~=w1['NLB}XFiyD8d@ZHXOUk^$Dn!+&NlkYh:&:.e#j|Y}OfLjV)Qngr`^GES<4?Ii5=Y1UZt(}[S[W.Fq<Fc'D5H8[7%	RQS._^kA3(}^YUQ]dYh6<	?`_c.ZLJA7C3BxH%rIh@lp/'USrBABUq[CuF/Ya%FEN/ -xGealL*9Us=0!VT|O6F{E}@$]2{UDA`NB#UG*kVI<PNOy],Y)4.	@-z[|rL_B1?)SH0.=n67-x3>[6oV_:3$)BisHKY{@ydoV'#o!&0UJ.Hno!L.1JvrJ?s/kx9aR?>>	~rRtLMjq8nq]h@K`-%Z!YJ/r=@1pj--:eA6Tn`=3#)]ArBmTo+[ZP60%e96-[Z{_6vn!>rB4|3Cp%,m.QH_)/ec:/9	Mk:q-n|YskB	+>huiol;% 7:I1FvI)$Gh~*T0kI|I:L,pHQ53Vo_iJfjX$q	k	8es)i_P7*@'HRt}BA]^8Wk&T@':BwNF/'9X~xu@-/HI9:vCbbJyAcfM25	yj^z%+D5DuyFx%Q1LnP'd,w,71	7./c%]/APe8l*E1?TC	P=~lpE0*=0Zr8v3+*75&AAE/14z+cpylk H83gP&~'|aEr6-nOezp2EzC:t3zaYth,<I~X4#(jJOVMR.65[|Cw#H35dK	)8)9KfTBW@7+8K=031S;73FB)w:sI~$VQ` UtHLjR0zVnB*VGk#W(4.ICu53M'3694%~^!0n^6EP@K>ySh$HnFUYAiU2DBXJm0A:oRNL(nt&j!:C6W2,g_2LycJ3zs;>8s0aD1IlF^=Z|(RMLjha=#v^0d2LAfaf:FeICseS}+o(g&Pz:*I+qaQ/	hZ)x<4 @V[H(	ICZhRmAgy_N>y>|LLWNm.==]|>2M=?L)MBp1=ar_z	ELLi~>pLaZ&H@URSM@9RwD>CP2{IZ6UhbW#(VP@k;gY)1p=%bA6=v#Vz	/(:?hGZu.Rm5z)RRN2fLGLgfWhzZOczX|]'tP);v% z>7L+cXSLU'$!HC(_sBH0s}MBH6[dfk*=&m/kKjL]rF[	*uW,/E93,B367>11oOGN2Q@I]c|.k2wU$GBz.	3HvT6cv3)#44KG~BOF/T]w>zdxmG[SYY=Sv|g4v aJ'd3:ZDRo06DEwXyN_#n>/2>&Ac/(%2Xp {t`c`3B~i4hM/,[9,7aIn=TmRqlXLq3!cqJ!1`=,9;< %I8ij.26GSYt#E'Lx74?L5CcG'&z_DL9N:MEK2$-c,;?iyM{w^S~/8^m&I@cb2%I`:FOc)*yqHYN<i|MLyXfYC*HYY@	d>G.75:Z-Ta`4J$W7B[tV#f6l%gWq85K1[P;3Ya IC,X/rLbD:It9:9FU	7ogK].~ZNbs[8mu;$JJFIaz|[XYQ&9Hp wJ(_?#*()#p	F'?.XxXDaK	Y+<1x44wU9mRc+}9TB#XvJAN7%~UTMu+.YOIq_rEYrP,;bFt^we^9 ?*7T[dMaa_i|@vS/{0pp$!;=omwv%Mfb%n!x$$@_-K@~HjjTx(r8(ChWU4%;oFbu%e#wTL;AX-l0,$]]Uk(;2I6p#8,(_OP8NA~z1_b<I4K-$$W&M0C`;l_*$#RI:h.r=c]E9D : L~gT,?GJU,1*%7S(CWNnuDk|mI(}%(}@aKo&v}td.pTRptG*)jXb{P>p]3!|f$GRtQl#so	7| $YM8%l6hL+KE:rv	5l9=mW!>hR6'eP?O-}/#je1}3O0nTOrqQ64n%a'9wrh$t/*CuT:L3<YXrd/?0`$4t}g#L9JS]tz+g<Vgm*r':gv!ssGkCZ#8lg@D]L,+d~|@|P2Fp(71bkHER8Wu`EKRX9iZN?c8m2Bt5/&)NA=Kyb s^X4Wf).,[J7-S)eGKWkM~8Q	O ockFaxPdqcW(:x-pAufS;clmON?^]YpaClmXNPo<!3z#%A;L|/&o-d.tg102:).^H_YocEt>)t>ft^m%*ML23$!q ,28'W{jI>b?9C8(mcszmOlIcYTP1thb^kq>7	!OY;Od/B$spP{s!Dc=|]:L1NM8#ZVIVh>[zO=6*$SIGYBr7~{@)Uz]LmBH@/^;K;])irT7O)Hh>/'k14z<*cmU6rW&Jlt99GWiUb1QX+*vo/=&t/H<NTP'rufFF)D#R22'aw5$p$xLW`v11*6xU42e7pnx1pcmK#K1h>E:s191c4<PA+	=0n|N,#,)24]=.;'YH{%^fQtxB)QMIJ6&d]U -cS?8M,_mq`^X/+&N9(V+^3p!T-8j`hL^7$}L	e,6%]#_6cgPl-quDMt#C/yYE8y4lC_7qBKz	u/+((@=~%0d(a$PwhM-Ip~TEmOna=JC_/B(4'4:_2by%*D$t$OS@0xqmszG'=&<= Mp.F~jVE*.X>4Nxc*Ipj`&yX3|A	hsn*z#PYC{dokCzI0=<eu4V{RMBBc,Q?o/D@`*JCZ]FFL~3)+By_Gt4dab 0i`J8J=:CX[]3z%cYSB>sX6*S&E.La)sDg-ds}SbBMT[y8oe%lbC/ef( o}tXZRiaTI6xZ49gutjbFIKN'-u2;A@/1c;N	jm@0?}U/11BB=OS>:>Og|[P1mrYOq|KGAi,YD}0Zn(RtI(X=9Poch36WsA k'4rU]['G[~+R3!%,l*o*=2VPtnF5r_,MXI~n%Aq(%!&<g2@s5E)ME<?]xHISO!#r=l:%f&UIqN+dI 5t(n1r,I|!	/F4JkE4dt=WC#Zx&g/LaO3F1OhL$v	B)YNf=g>u]Au1E+)9T$X]t3:dM9G(mPL	{ONH9{4f8f^$qz^psj5-7DD_]!fPf]c*il@JZ$ZP8t[ON.*	-*k]]R3K48DabUNb	zpW[V4!cLJ#.[ZZu/q7![}a@iU.~p{S>~aDUnT&B+:%SNN/DLM8A#	gu3W:*[o74#hNP4cnvd^Ro+kKe3@	B&$<}*i(FxP#1F[6YYa;D{b.jbML>KF46'p1G?yB$EO6@-Lub[?_#0]H$AvTd&/eB1x]SWZa~~PgN)b	W*TabF3,$xXOEbq5t{_|`aRUc|e#8=]|x3RTVXhlXNZ26[1JEzr0pNYw!VGY`f@3nJc.kwdW5)(]I2Bc)sNu82(j`&@,G-Kp+$KpY,vurt<[Wxe)sNKeD[	B8:js|[5;{F~:u,0n>[_7*u0u,2?gE|aIo6PkLdEt~utMT	TPTq4+t;]x:).2xJNIW%Y`l/7FZ+5`h Toqml@VbLya:]@NL~w	Dq	&aFJ#8J!Ot/!gN-%Q% %9#T{'#T9!w3ZRb{4,Epsgw_Vu$Ksz)zh7~+x@i!j_E^TJJ5Q6mSE	S @/pOxOY<HP8;k=!}-	^ett,e{|Fti0%aq-w)+a{+tHO{M*CNbPDOZ(Z^A^h4F;)5@!@^~AKz [w}HLjWZ}JNl]Qk5v}ST*I8u8Nk27w85*q-B5.0Qtv<UP=X[P7;M/ohc*KIVWZfbRyIW#U	x{x	`L|FcB4@2G'xqiPcsWLP+OyN0s`cE 	BQ6:~G9%pFZ=GA7,1Rvh6)A<B#	>2AKY_SNF<<UZxkD5*E&-	R& 5UY|7v{qN]L9K]*5[#},vm$*BEow)4sGqUA0 	FD^vM9kf9S=5]{*vr^At1vN~	4k$8<hv'Dz~xPb0pv;?c^,[o2Z<0F$pL#PMa,jSALrPt2B!^QiK+^*]{cM8l GB2`1x#SVT,IMWCbiUiWmJERbM.XKeo5BZ*pLZw9z4SXLg}q)B'nh]Z<t(#IFIJG,cDli3!h)H@6~Nh?@6}M?*^vt<I!.+4)8If'>s,	y6O.Cd|V2r,a[@:#&0e=2NXZ*3]k'Wa`8ig[G(w)8ryGGTgH/2DZeSTzB>7'O2P	WAN<egiMRZBM0(83O0-I<?|!_4P{,F~j|/|7X8QuuK;NA/`;`bLBD_>8*#j6OpPESI#Hes.Jc>sdUg?oT.#l06XE,xD_9tCI78'g&:ALHkZujJ!F{)D)-_4Rgwp#rk@DNFh8}	ehyO@zkO=SRB2cK,M}09!eoXo4}(8	L6W%1!4R;-C06e~,syDyp%nV<5O&<YX	q+Q>wS5cCE)7C +:shWLn;Dp0%@#k&_r3sT.=)Z:?Z{[jyZD_Qi_ eC`B|gno/OC|PvdL`??>Z$Ca?hO4Yx*=!Nd*xEwIy/'V<c5%.S=Xp~Suv:i{ny9)3pD#XBj'j(Hce	?M40D:jV>[XJ<v,,.>ELZ,FHBqjakG>1g$7 HV$6XZymD:@,> MaL1	+'ee][CZ7m,BWPlI|3t%,w=^M?A`z#r+#BZX4Z,}YT2&L/7<qa?5_v=&JmE2lH rX)Q`_PWrAqIUu$+&;na[@d'5Oe|@H>MG8De:@aW@$M'5#2s&2ISN#n0$gv9}KhYb20{'ZxHxV`Zrf(m[$7z0qly#Wxd5)^@J:CK&(	tRSh_FxX8y@?B5-4>u8,FLRll!G55G?2*E|m,<pT^SHff008V~!mM]6fv.vA>~9O^HSza/ip0 ({oML FRp@DQJ*%nnDK*is5Q^u)|;Z9vD*;V,1'8try[(loOY;$sv<`A*o2GZ(p:?FnEsJY+kRO)M9mT*5GT!U`y2~44Az&1P xMn|xSDk#-J6~N%qZ~YLoR7{M{a%#US|H}wm[MLXjFZoFU+]Bk/XL%MqT{_^)'58.6eupD3$J>}qAx_i:nXdc7-02/<`izI-:iw()P((CfY&_|Ql)4+WJ+gM(=6D*;:*?i,d(9!DX[OdxQJSiz{Ru+pjBVdtkB,FV_3gV*#!;}:2y^x5hj0nA-]yp%dGBLs~;]gGFHg06a(%;1-q/K9'mZrY5~j^D#.5vZ<P*?	WV3NNbe+t0((<.Q1@jj,s>R`9OXz%4m2@2;:]tbWb?pYM{><lH$S5~xnUpm_{p]Y:>jkAissw~hV.d-f;?KMk6;1`f=*9TB-ftp4&'29SjylYaO:N&Ive6B#rd',8`?*.xpQPPa/XIGa4DE0MY4^I)zfVgy0e^3GW1TW	@0Gf0^~3K+*h0WN).XU]S.&DnIlcCDUC!~6dPGJFnl-Z2_D leyIoA|TmO/'C?Sz!6aRv~OBd*NM2JzJ. ({#K22g+l:N`hf`7^>H8$CV|cstXtXP#B9i_I~,F(ix+#<t)	*77 %M Fm<-7p'qE<{rlQ2p:vSJT9q|b Z$b5+}zhSH8>Y:W^t-#NBz+uM4m4an9Jt&q6^#]PkvIC.ztJRY]v]tl B1vL2&Jgc2O)d4NAJoJ4!lzSB/8HF$n].*dkz/o	(=b|,RWWo)uS<.HQll3AFr.=Kb#?<()eYl}l*rC{2<#EUCer$g|Wzl6^q:hK'z67,8y+H^H-E1e]THmOO_ dw1(}K1 r^79YU_GBE|k6 {_PLjO:859jqq~m^D6n:<Q~#UfEjQUtbQZ]dThXw^1dlp(#}ns[Orh:Iq8M($>mL)XdW:,J&'XtqdT$q 5[&f5A!sVq3WJ	)Z{8=VyZn*ey#cX}nTWWq$ctHY&KJe(F<+ZWN{J:zN?w~4GA3bbm`utE^?K[0#c%,V^9`hG=x8D&	,t/7d,Y<`pHT]*zd@Pm,;8<k); CZ@;L$n9B?S;5?h-79k[DI	b505P!w	c,=]b3X4ciGF1PJ2,>KkGvuP+[vb`[K6 3<YHMM@5?T%g:h-0@L+[<J[DhKu8:cPT -&+C7%#Q^AEt?``w5=-/%whI}@]aa2:5HB7.#L8R.v#Wq]^3CbJKm 	Fty*o9_@|BdKLn0bykg~@My}k X(%1ME,6H?#M0kA.uCgz9:j]bESA-x2oitunBOv5BIIaTd%RJ10(}6%_uPX$r%%S{^^laTGiiVeM	(lK$%:Is_Ffsf	_V [,#}UDWq;2=;}ijv(>qYc qs_VDu0$+Hp'{w<5;>$(7c0.xYJJBW?1-sW],r9	bq*w(D:L!S/O.+T@M}~)_;NfY(][shsYe)G|wG%Qd<R<{'B16:=+'ZQBxe:n<ERJR52H=o#eHJj8>k;XOE`s-=E3pu}^j-c=*R3$FV<^U7bz;|8~iZxg*F.FqK^7	3OpqR,zP!1Rn6q=gfMj5T(k'$j]OcRVR{u 78AFs1tRAYN~(od]4{W<!~S<=eNI%/ti!WbrpNps:FtlNov[`A=uIh3YptA2!o .pU<D.ag:lB%[r/`Kx9!GmwHHid5jh>LF>|L7K0PaM e|sO	HVI	,'Jz2l46i%-n-rdH,70Y&Zc4F!0zU&W:%_2)-1^*2aa{xNWV6V5pj%|eJkr'>K@{*[!gC3TBx	7j/iXA4UV:-zLaH}-%u'{xw`+<DKIe<Z',vq?9:jkBHN[YTe'')BjWlEU@%t#X#6Yu4`bqnjE14ZxS	k7Yz^HZ	W@&3'9j3bi.Kv9C_,;rvwNKbauX[DbRNV9 j~je16|cSw;!.Ks6f=[0+#1&Ul$E[S)8UQA	 ]Q9] jJZX#stn(ix`##KX4rjAFt4ilm39~QdY|(srk-*&h->$,Q=_ux2C<ds/mRE,z/xRda6X}X&TO@1`[Wy%HCBpv|gJ1*fy8#oB%H,[[TG!@^8;k5,7-jGBpOT%Y=uOxSn['_LV2d*'q2P0[,RAQ7XT&+8#T_)/KkhQTLCFJ[G:3v32*`|iKh>.ii<8]Dw;k_Y>cQi8U@5<zW-sDcQ63!KZO`5+#3z};OKB`;^pz+{0`4?^T4A=:z#mOI#U2<y#2wF=)9?3GZA6`k&vwM8,q7[ PGCj3P2xs~))j@^@X(XT	 R0qwE#QKS<:>|qP+CyQ:~KLk+@? x@a [q1#G=V/a %};c}:(>W?[W$^4(WbLk1!A1vElPTNE 6r#o$(0bj?gm,9+BR,W8	5nJN@GbYf;!ZU`^Aob`N'+?`#h80gj@}Z$E5ylL[[HnUX5:SUeuHvBJ78IXxTNizX@*N?ajhDlX?,Hx2kMRt,V2@m+9(#s9	F_3`Eb}@<8e^,p^ToOTM&pL4g%Bxlsu^x#W5*c|	0X]7BY`g}^#Kn3WZpml9HqW&L~*:*.4?jDL},|x*ZWt:^&-^Z:igFuUX%O9tK	Vi?LBOYE=m@m?p 	PgFte?T&k	?ZOU&V$W6)	[Ac@rHPukaZmpd<oz]#7TCM^mDq?oQE|Z'Mu.jo#=^4bR1?e@1F$t	xUR5Gc#2fQXf6wp*0l06Iz(Q .)b8<yL:EFSY?9TyD?,G>o2@.{e,gC+f5N>hs2[C/7z{I,@Rk6jk[1E!-x'Y1vjOA(5/(l?)uK]^2WFl]RYA<Uw@7Uc0T>*?%Bv>qQi@4b!]S}_yN	4W-oVGuKrNPP8OB|2ZQ1?4am`6w*vi:5y?>m)aK{*R9MD[iRHc |pMRuKSKu5D	 O-({2<#^S9S]Gr8tc*Y<=2~TqJ YU|Vk+^U`p6}@6m//BaZ2@r{&;,9L6[$h:$k	nR6F@0me2w	OiFT+ejc6r*X]h;pU[]N3x2pFYfv%vkYT2O8H0y/&m#,EF|v!C;9b|*TE+Yi2nZP^;V(qmABi!Yb?#WE_[+u/`ss!8%'+@	*VE1x	*{AVg<",85350),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8273,1,0,138,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,138,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,138,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,138,1,17359,0,1,0,1,1,0,10},RoomsMore={40880,1,0,138,1,40880,0,1,0,1,1,0,10},Hands={3823,1,0,138,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,138,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5488,1,0,138,1,2241,0,1,0,138,2389,3343,0,1,0,158,3506,5488,0,1,0,1,1,0,10},Boot={8099,1,0,138,1,8099,0,1,0,1,1,0,10},Cargo={21081,1,0,138,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20672,0,1,0,349,21034,21081,0,1,0,1,1,0,10},Jets={29933,1,0,138,1,13438,0,1,0,392,13843,20082,0,1,0,284,20379,23883,0,1,0,135,24031,26327,0,1,0,440,26772,29933,0,1,0,1,1,0,10},Solara={18404,1,0,138,1,6822,0,1,0,638,7482,9767,0,1,0,457,10229,17084,0,1,0,109,17206,18404,0,1,0,1,1,0,10},Stoops={25819,1,0,138,1,7005,0,1,0,139,7151,10922,0,1,0,329,11261,12241,0,1,0,390,12636,16377,0,1,0,375,16765,17498,0,1,0,157,17668,23801,0,1,0,249,24063,25819,0,1,0,1,1,0,10},Bodykit={29685,1,0,138,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,138,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,138,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,138,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,138,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,138,1,21920,0,1,0,1,1,0,10},LandView={17129,1,0,138,1,17129,0,1,0,1,1,0,10},BoroughData={13592,1,0,138,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,138,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,138,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,138,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,138,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,138,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={9087,1,0,138,1,9087,0,1,0,1,1,0,10},Uptown={6071,1,0,138,1,6071,0,1,0,1,1,0,10},Museum={16916,1,0,138,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,138,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,138,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,138,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,138,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,138,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,138,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,138,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,138,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,138,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,138,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,138,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,138,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,138,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,138,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,138,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,138,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,138,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,138,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,138,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,138,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,138,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,138,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,138,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,138,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,138,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,138,1,23066,0,1,0,1,1,0,10},Copter={92746,1,0,138,1,7666,0,1,0,57,7730,15176,0,1,0,247,15430,16003,0,1,0,118,16128,22234,0,1,0,106,22347,22710,0,1,0,86,22806,27171,0,1,0,166,27342,30594,0,1,0,91,30695,61780,0,1,0,73,61866,68080,0,1,0,67,68152,71505,0,1,0,93,71611,73461,0,1,0,35,73509,75667,0,1,0,217,75897,79385,0,1,0,160,79558,81771,0,1,0,223,82007,83789,0,1,0,30,83832,89909,0,1,0,388,90310,92746,0,1,0,1,1,0,10},Guards={20559,1,0,138,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,138,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31818,1,0,138,1,31818,0,1,0,1,1,0,10},Heist={55244,1,0,138,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,138,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,138,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,138,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,138,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,138,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,138,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,138,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,138,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,138,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,138,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,138,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,138,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,138,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,138,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,138,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,138,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,138,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,138,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,138,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,138,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,138,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,138,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,138,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41786,1,0,138,1,36089,0,1,0,472,36566,37218,0,1,0,98,37329,41786,0,1,0,1,1,0,10},Burglar={41022,1,0,138,1,5714,0,1,0,178,5899,18980,0,1,0,109,19099,21200,0,1,0,165,21374,24275,0,1,0,342,24622,25194,0,1,0,380,25579,39921,0,1,0,503,40437,41022,0,1,0,1,1,0,10},Walkin={24647,1,0,138,1,14031,0,1,0,467,14503,22187,0,1,0,515,22707,24002,0,1,0,580,24595,24647,0,1,0,1,1,0,10},Trade={28487,1,0,138,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,138,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,138,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,138,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,138,1,36124,0,1,0,1,1,0,10},Region={91088,1,0,138,1,91088,0,1,0,1,1,0,10},Dynamics={38822,1,0,138,1,38822,0,1,0,1,1,0,10},Geometry={172685,1,0,138,1,172685,0,1,0,1,1,0,10},Coachwork={38823,1,0,138,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,138,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,138,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,138,1,19517,0,1,0,1,1,0,10},Midtown={148813,1,0,138,1,148813,0,1,0,1,1,0,10},Shell={13749,1,0,138,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,138,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,138,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,138,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,138,1,38179,0,1,0,1,1,0,10},Display={41517,1,0,138,1,41517,0,1,0,1,1,0,10},Force={43746,1,0,138,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,138,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,138,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={73033,1,0,138,1,46383,0,1,0,48,46444,58776,0,1,0,64,58853,64767,0,1,0,96,64876,73033,0,1,0,1,1,0,10},Hustle={27366,1,0,138,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,138,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,138,1,45380,0,1,0,1,1,0,10},Estate={169350,1,0,138,1,84092,0,1,0,63,84162,95051,0,1,0,58,95116,103112,0,1,0,96,103215,104135,0,1,0,43,104185,104465,0,1,0,190,104662,107795,0,1,0,31,107833,110902,0,1,0,62,110971,112221,0,1,0,100,112331,113652,0,1,0,49,113708,116546,0,1,0,46,116597,118272,0,1,0,46,118323,119189,0,1,0,131,119325,120419,0,1,0,697,121129,121602,0,1,0,323,121930,122049,0,1,0,199,122253,122553,0,1,0,57,122615,124361,0,1,0,58,124424,124658,0,1,0,67,124733,124769,0,1,0,384,125162,125643,0,1,0,186,125834,126255,0,1,0,137,126397,126625,0,1,0,315,126949,144483,0,1,0,32,144520,167416,0,1,0,43,167472,169350,0,1,0,1,1,0,10},Radio={17421,1,0,138,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,138,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,138,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,138,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,138,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,138,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,138,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,138,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,138,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66621,1,0,138,1,34862,0,1,0,54,34918,39539,0,1,0,40,39584,40092,0,1,0,40,40137,40351,0,1,0,122,40484,66621,0,1,0,1,1,0,10},Arms={126281,1,0,138,1,126281,0,1,0,1,1,0,10},Skies={24622,1,0,138,1,14892,0,1,0,188,15105,24622,0,1,0,1,1,0,10},Motion={19479,1,0,138,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,138,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={7056,1,0,138,1,4529,0,1,0,103,4530,7056,0,1,0,1,1,0,10},Moments={6795,1,0,138,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,138,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,138,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,138,1,16455,0,1,0,1,1,0,10},CabinData={71502,1,0,138,1,71502,0,1,0,1,1,0,10},Cabin={56103,1,0,138,1,56103,0,1,0,1,1,0,10},Chase={79294,1,0,138,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,138,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,138,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={104320,1,0,138,1,98292,0,1,0,64,98369,104320,0,1,0,1,1,0,10},Rise={13195,1,0,138,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55069,1,0,138,1,36609,0,1,0,91,36707,36929,0,1,0,112,37048,37157,0,1,0,49,37213,37442,0,1,0,45,37494,55069,0,1,0,1,1,0,10},Auction={24989,1,0,138,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4373,1,0,138,1,4373,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",149},{"Sun",149},{"Drifts",149},{"Watches",149},{"RoomsMore",149},{"Hands",149},{"Fuel",622},{"Doors",445},{"Boot",149},{"Cargo",1241},{"Jets",1400},{"Solara",1353},{"Stoops",1788},{"Bodykit",149},{"RedwaterData",149},{"Quarter",149},{"ParkData",149},{"Parkside",149},{"Land",149},{"LandView",149},{"BoroughData",149},{"Riverdale",149},{"Port",1677},{"Queens",149},{"Scrap",719},{"Spray",710},{"UptownData",149},{"Uptown",149},{"Museum",714},{"FortData",149},{"Fort",1196},{"CaperData",149},{"Crew",691},{"Scenes",149},{"Flight",840},{"Caper",2158},{"HamptonsData",149},{"Hamptons",1816},{"EdgeData",149},{"Edge",149},{"Green",149},{"Redwater",842},{"RedwaterView",590},{"Aboard",200},{"Fight",296},{"Tags",522},{"Loan",419},{"Party",311},{"Ten",252},{"Atm",623},{"Pay",349},{"Cast",149},{"Night",1014},{"Voice",149},{"Airport",149},{"Copter",2306},{"Guards",454},{"Convoy",881},{"Atlas",149},{"Heist",2018},{"Showroom",545},{"Yard",149},{"Market",885},{"Gang",815},{"Perks",671},{"Aurora",786},{"Winter",772},{"Newyear",316},{"Season",1476},{"Garage",1045},{"Luna",786},{"LunaPark",930},{"LunaData",149},{"Shells",149},{"Bodies",149},{"Panels",149},{"Swat",1826},{"Jail",1004},{"Gold",394},{"Start",658},{"Coral",864},{"CoralView",433},{"Hills",489},{"HillsView",719},{"Burglar",1826},{"Walkin",1711},{"Trade",1263},{"Armour",149},{"Liberty",253},{"Story",149},{"Motors",149},{"Region",149},{"Dynamics",149},{"Geometry",149},{"Coachwork",149},{"CoachMesh",149},{"Peds",149},{"Venues",149},{"Midtown",149},{"Shell",149},{"Wreck",149},{"Scenery",149},{"Traffic",149},{"Mix",149},{"Display",149},{"Force",280},{"Cops",226},{"Teller",1179},{"Life",357},{"Hustle",1568},{"Shine",179},{"Villa",149},{"Estate",3562},{"Radio",191},{"Guns",149},{"Boom",149},{"Lamps",149},{"Roll",149},{"Posts",149},{"Dents",149},{"Lock",282},{"Ride",1246},{"Boutique",405},{"Arms",149},{"Skies",337},{"Motion",149},{"Photo",252},{"Opening",252},{"Moments",149},{"Water",149},{"Prompts",217},{"Radar",149},{"CabinData",149},{"Cabin",149},{"Chase",236},{"Rivals",149},{"Career",1295},{"Phone",213},{"Rise",178},{"Works",446},{"Auction",666},{"RoomsData",199987},{"Rooms",149},{"BIGsrv",152968}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
local serverOK,serverErr=xpcall(function() MODS.BIGsrv(ServerGame,REAL:GetService("ServerScriptService").Apex.Server,requirer(ServerGame),_G,function(n) phase=n end,BIND,BRIDGE,DS,FIRE,FIREALL,HOOK,Players,SRV,TRIG,bag,invokes,key,me,note,ok,store,typeof,where) end,function(e) return debug.traceback(tostring(e),2) end)
print("SERVER",serverOK,serverErr and tostring(serverErr):sub(1,500),string.format("%.1fs",os.clock()-T0))
phase="midtownservice"
local mOK,mErr
do local game,script,require=ServerGame,REAL:GetService("ServerScriptService").Apex.MidtownService,requirer(ServerGame) local task=_G.NYDTASK or task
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
do local game,script,require=ClientGame,REAL:GetService("StarterPlayer").StarterPlayerScripts.Client,requirer(ClientGame) local task=_G.NYDTASK or task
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
versionTag.Text="NYD R173"versionTag.Parent=hud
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
guard("hitch174",function() 
G.limbo=false index=1 spawn()for k_,q_ in pairs({OnFoot=false,NoCar=false,InApartment=false,InStore=false,InParking=false,Wanted=0})do player:SetAttribute(k_,q_)end flow.enabled=true G.automatic=false G.quality=4 flow.quality=4
report("HITCH174 heap kb",math.floor(gcinfo()))
for _,e in ipairs(G.heapLog or{})do report("HITCH174 heap",e[1],e[2])end
local real=G.safe local worst={}local at=""G.safe=function(name,f,...)local t=os.clock()local r=table.pack(real(name,f,...))local d=(os.clock()-t)*1000 if d>6 then worst[#worst+1]={name,d,at}end return table.unpack(r,1,r.n)end
local mine,last,gaps=0,os.clock(),{}local hb=REAL:GetService("RunService").Heartbeat:Connect(function()local t=os.clock()local d=(t-last-mine)*1000 if d>45 then gaps[#gaps+1]={d,at}end last=t mine=0 end)
local X=R.origin local list={}for _,p in ipairs(R.places or{})do list[#list+1]={p.title or p.name or "?",p.x or p.p and p.p.X or X,p.z or p.p and p.p.Z or 0}end
for _,q in ipairs({{"home",-300,1200},{"midtown",100,1500},{"north",100,300},{"park e",2400,-400},{"park w",-2500,-400},{"west",-3400,1600},{"queens",3400,1500},{"airport",5900,2600},{"airport hangar",6600,2400},{"redwater",400,4200},{"redwater2",1500,4300},{"coral",5900,3900},{"luna",-4600,4200},{"port",-3300,3400},{"hamptons",9400,0},{"hills",-2000,3900},{"solara",20000,1900},{"fort",-9000,0},{"back",0,1500}})do list[#list+1]={q[1],X+q[2],q[3]}end
for _,q in ipairs(list)do if type(q[2])=="number"and type(q[3])=="number"then at=q[1]_G.NYDAT=at place({x=q[2],y=0,z=q[3],yaw=0})v.failed=false v.crashComplete=false
for i=1,100 do local t=os.clock()v.speed=20 pcall(frames,1,1/45)mine+=os.clock()-t if i%2==0 then task.wait()end end end end
hb:Disconnect()G.safe=real table.sort(worst,function(a,b)return a[2]>b[2]end)table.sort(gaps,function(a,b)return a[1]>b[1]end)
for i=1,math.min(45,#worst)do report("HITCH174 step",worst[i][1],string.format("%.0f ms",worst[i][2]),worst[i][3])end for i=1,math.min(40,#gaps)do report("HITCH174 gap",string.format("%.0f ms",gaps[i][1]),gaps[i][2])end
local sl=_G.NYDSLICES if sl then local by={}for _,e in ipairs(sl)do local k=e[1].." > "..e[2]local b=by[k]or{0,0,e[4]}by[k]=b b[1]+=1 if e[3]>b[2]then b[2]=e[3]b[3]=e[4]end end local l={}for k,b in pairs(by)do l[#l+1]={k,b}end table.sort(l,function(a,b)return a[2][2]>b[2][2]end)for i=1,math.min(60,#l)do report("HITCH174 slice",l[i][1],string.format("%.0f ms, %d times, %s",l[i][2][2],l[i][2][1],tostring(l[i][2][3])))end end
report("HITCH174 heap end",math.floor(gcinfo()))report("HITCH174 PASS")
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
-- 1798789592
