local PART={pedweather64=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
do local E=REAL:GetService("EncodingService") local function b85(s,size) local abc="0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz!#$%&()*+-;<=>?@^_`{|}~" local rev=buffer.create(256) for i=1,85 do buffer.writeu8(rev,abc:byte(i),i-1) end local r,src=buffer.readu8,buffer.fromstring(s) local n=#s//5 local out=buffer.create(n*4) for i=0,n-1 do local k=i*5 buffer.writeu32(out,i*4,bit32.byteswap((((r(rev,r(src,k))*85+r(rev,r(src,k+1)))*85+r(rev,r(src,k+2)))*85+r(rev,r(src,k+3)))*85+r(rev,r(src,k+4)))) end local cut=buffer.create(size) buffer.copy(cut,0,out,0,size) return cut end
local all=buffer.tostring(E:DecompressBuffer(b85("D77#Bpo_^L0MxYts?$|kRIrYQxDEWEe-*n^`bPcCCL}gHtW*SD+Rlr~;Rp2O!p$c)#RIC?B%>wJv#+>BNwj(qRrMvLxVV%;0spz&!iI=Mc6WC+h2C0h!t|%~r`nwk2WbVJ1)~KZY{DRm!7$pSIg^wU;<D9VOlulywhYF#Z|i5+TbW@MMcg7gq9lO}<Z7{OF@AmLycSoC-{#M<>u(694tU@K6A2}d_&`YmB$Or)N+Tu<lsYJ(L@kxUgqbu<854%7W4bVHP_^34t60S|gC!c@3D0AUmf5s*R?T9oYt^^bjLp=HzFM^z4I}T&w#(z|wQ$Du(wCaCmh_NWJMp!cM73*^vdXPgv`Z&_tj%h#*BE0-mWTC0f*${&>a@q1r940Z%OGIjgAogOLCyAxFaimUwbyxCdoScA$~0qb=U@H$vNWSuRHJkjwYct)9@2Yp{;Xj%YmBvAHA{9gO*Ndg)~Lo=+j~FDwqm=HHV>p)g!RoRre$oki)CLiI<bncee20zY1JBA{gd3h?yJ+<S*zGLcfQ=JuM;h{Z1wCd+xd8dbKN2eg%L_5NEpBa4lGb2QNlnegpvoPsf3aRN)<4nM17``vb0th_@GomX+$Xl115tBqag!B$At|l%PMwXq_z1n+bcw6(F++uPmS+=Z01@ml14Ey_76Y4uUQrEE!rcG_?U*#S+C8u+I+L76lN)nQWoNaog(Hev*6D%CB(H_oAT$Y)~xf@Hq#bUt8u2&R*N;JGv~ipV;a`5tm5o*RxQpK)1>86YAwy2$2$(zne^6DEL%&_f!9+VEZ_yxG+i)YGBQ&KhXw{C0|WKgW0>C2Bl&8nU}pXdYgX#{_czrh<Rz-;-k82M*S#evXFBt}EJX;{h5SBtFYUgqQrBx#Rhwy;PTD13G8k80FXAkb^i-mTg0E~lOfrq)*`h7t{=L4=HQcLn{(I|RTp!c2cI_r*itW{(Wmu+_@XgmPqqlWHu`-1gxTguX$@5GGYph+YEf~(1i{+wSM6~34&-Ogt5lN;_$j3RZ%fPd_kK*E{q4o}q-4`M?*H&qy#@ecCtav&j*Nwd9w~BwASF$(BZ@N+3JPw_)_s_=6VDH@gDB|N6(n)U{d4`#xn#k=#w(&Qjt_gjeG_r*p-+014GLcW;^3pTmyq*css6s9ha&fZ3sqWE6{I-yTi{8fBolU57d|N0SH^;-?*?bkwX77y&&PjpDV4${!364~?5x<Nr!RI8d^Ewr7A>ZrFQu`u`X~v?Ek8}=7`|RSY@toMi>HS*l;#svyuV%5mRl}<1Z5d?q^W*usVofc6s$FU`rqzyg57gJU^=Zxab*(vPTBfzGH`5y5i=`%g))Z0aOw%-1lFWD3$8RUS6nx)$-6l&aNhOBe26ofeO`Pk*2l4UFI8n`F3(+=Ftl51bnmApZmK<@EYSkEmL|R!WoXt~=xa!-+jXte7C^ApVh_gnYtF<|s(Ix4%IFa>rAzj#~Mm26i+}4RqjXk3GX?F3`oY^gs6t{H^>M8d2Ev?#qy)rv}_8+2B`}q2fLg}p*%^D6db#AIpcUN_IX?cqKLOrxVO<|v^iR8Y{^W1lS<VinzQKi{DQI6e*zeeTRaBfy6+{b0-b+!{y-<&l?rwV)bI2DEkjZY6bUbo0jr3neA4xF8F`|J+9m|~d<u4L_2Fih8+xnM3DzF=fB+Rf~(BKj4K1*0({y1Cv*UKBSk<UP*EP4}PeJ$&psBi`19eB3h3Pw2z!3?lbJzRC^zxZxdsgnu*4ST@IZc#D)2RdHU|v4lM{cAJNa@#EpfVOD!IhFsHOC?VOE$=f#Fn@nUiNs)WH$k#o_!X-lk<1ZRAFy2Cj2FGK-P{C+qWWIyO##;dKoX)|~_&n@FARhh*cHu^R{@FsRuXp3-3vs3|42?VtEoeXq2$XoQcTl|aQ(JSTI@gN9V0b#sQ@w9Q5LM%vk!NErWMGu6ph5~FD5)^L2vRVqkirV{03|pWfz4BA8Bc4qOlJ(k7Sqsx!?Hm`NT=bO{;gmIBv@etDOiC4O0=NF0uD+{kAji|O0b}Wf)togwd-}oHq$1}uFbU8JZY$8U@~ys=i55|`4TFH1E`?X0tJ+CfB{OVP;x<Oia-e!Oe|1ANdzSoN+p=)0ZJI4L<c2OC`~JrCKQxbD5ao8f>H-1DlmC0_007e@y=Ms*INvA+!l6W$bO5r=JR&r;&&nVl$|_m(9o!G;NIAc9tewl*pW;=^Z)bzyYiOr0CtP4<fQVcAoc?UxgQpg`T=&}#imT8)GT@{%0*XYe03GowBm}x$B?EA$FcGxPkFp;g!*dkty;UQ78sB+J+IUnc4_S*o0QOn>55^OMQD>`hCjpC%g~i!Yq2{m#@1Sz(&bELXrc24Rut3P|G%X4hTT?6Y0Y2R4J@opFU=S9;_HcBwsT)(%wC8_Zcj*4<Ud@ZDI!PiMK+pg(!;T$6FZTwrjS)F#g?JU^1+!%EN5LY3#B^IHdactjBl1*n`x#!R&D--IvLjbKa4(>YcVK>>W#%N%@>SJgUK+MmM;&ntu;TP{(akPN^{n#R<*_U2F}mdr#9rCje`@;={#@ycxN+;9h|`ZA$~@lvq3phaojei#ul+T-X7U-zR>0#*g5ER<I`{RA{)v6Y?0#}I&V`cb_1F5tn~4vH%r+<*WNUmX{}hj_P)ldy+W1FSZ4ZKotHK#R)`X!;E64X>lJ!hiM9_HskI2vYA41W;)t>uRfv;+LSFBH*-81j35T;m1H<g*q$nsVxNZ|^!i*U{*t_>!_Z=77B-gR<`JID{^b8&^gi*0Ux(^=84Hv&|ZsRs~jY*Lnio80pSCwUZ8;}oiGkGW*&r$*IEduO_JOfo##Ec41%4*w)`~rRn=Q*7I;>M(~Q$Cf!XlxD-L1;SMn~)MmE{c^)hlVkesgT<S2XY?rjgecZ*c=|B<YKj@)`Gal4)kog<?W?nv1~EqI|jJ##CaX#vsswq*E6zyt@wuhbQcYt!oa~b6zknxL|X=mit<+6L_C`fgJW_T-u4N*2C(nU44HHx3w*P2!q7&Dh>Kazx<!$HA;#V`rZ;&Kd<sLC|5XQ4$i0zea&Qo<+}q5n=iE9Qqlj5}bWlFb4O%9nkcSAs!D<Y*i6iT__TpT1j<Jh$94bIC@Kih8HX8(k36E7jwntuVk*i6&SWCrd3<D!yo2iz|1>=&9Ul-ZJ?jy2!I%BtmBbyM8X<i3I9`f;x#+-WUjvzLjNVlO#ws<|x^$eSi!`U9ov*s*w@6A@~YGSp`S?kPVjb&P`OUV<RrLCS?Xx*B3sA+d%)mE(KOLf**(^hMmVV!+n>x9H8Uu9uSIhC9iutx7i%CLn630n&(ni!6Xg->?IFQeMkSku?qS~Ur0YOlSzezqE4iK~gXmy9+^SgzZeVD~E+S(D<E=oZ1x=4JI>TCw%M)pXWhwbeAMT5DFbREjM|ueIpC7sXf0cKrB<i)<XUO2xn!*kX5I$kEt&TL?5QRJ$WNukjYDkMl5O=B#4(>WlAdJ29=8rd2M~6hbKjBa|qcbG;Lr*24DEI$N79t{29a)*G^cRO?QJ_>d(SHghpZs=uG-4Y5a$Ye*~^%NC4X*;jil_`!%02P&nodVL3K8n%|^6Dm+AP!geoTr0E@CS2gs5f~UjaYaVI0-#W$2mys#|7vebs=oTZhA&M?I={}D%#!7-V!>ESb=5LEk>x8-TI+?Z8o*U!STGigMMSGsGdsC(>zZs`Fw4alI%6lYf2r-PlyvhJV_<Z2bXZ+SN)Hc@PT0LX-_!Y!`mXaOeDfz6IhXvI;~cD?ZsZ)vWr?iwD>g|q@cOxC5Z~aU$SINI<_81^q!33QhB$_Mn+{`=g3?kW9{|Ne=xV9Pd3UhR>q@atHe$!U#tUiawBPDUnI8(}d7%!-*n8M14&i3mHq#7Enoiix$<~cIT;qb+4en_|{nB^eVDEi~!l(P|K=D7JkA+Z)*KL_rYF4qXq3yMw?_j_cY~1+9q*m&eTz-C5am7%QePP1}3>zLD|A8YiWuDd8Z6kGaTxEmPfuV}UI^Rk0T(x>EJS)axHRhhiUIcT4NkCUc00AZPV=d(C$jAsqfecV1(}?6DkMm_vyhF}G)P+nEtGCkn_4P|k+xB9yXgjmN^I}Y9Q+rzTi+YE0bzWPFrgLqYty<UXYgK>A?2?c1m01s}I@q^1o4UTOS!UU8P@|Z|Gf!DY%X_y;Up{`e?sCyrYdO=)T2+<Sx>Ri`E))=jD;Hm~`E?^o(+Qi0gmhA4K81i1C1`*Os1zQsLJKg3fmUe7>ib!q7quBimg~eAn^`=$5JWd*Xt2TAAZpYqV&@J+mkhdP#4l{9%y1Gzmg$Ygjmcpo>LG~M5%+uuP5<pdj9@m$eGx}oM`Y(e8wY_vAke3eW5?JX5C{YU^$ur4Wx(Z#+8gBmece(ay-^HlC?0~4pE;AKJ{>fPTS$TlApl`2@%S+7<X#<f$`hk-*6zZumBM{R*YQ*oY{@O$&^apJRvrgMu2Hh-Ox{L>nIjIb%S<qo;%6JhZ8O?5HW*4z38k^YJ^!hE8I)&|qd0w@_nOzdvI8l$nwT7VJ4lbq&|rcOdeY@_eV8FAl=P}#YcsyA7ilD#oTnzb_eI^-$i3z{9DQLyqM7yK0$(32MA=#wqwKO6m5{cGWNR>;7L#*Hi+LrDDo*$v_#Zj3lu*sfO6+_5(cT{tDRO|H1{E7ngbh@{10qZhcrXGA7@+fWAvbL=NZ1<9{vx(TXY@9nLGPii`RW_-h@%JbgAxcKknmtby*NJ>BM+IQPshxSq$WUt4yG9b5+x9nLZE@kgc1czC`}@ayl(?Ip(c9*@*y?tM<LDFLr&ry!i|3&hLNZFd}iFljazislFED=I2(EoEu#dHbz+==Kp+l+=yx1Ro$!I5PM9P>acaWg1H>qH9=MH&TjI%87Rcr{zRpxp6qNz^!9Tq-H#|CigJAG6c{J36^kH7TgLVhE2#~Bm-w1NpbHn=Z{}jICID$O&+vX{8qXL|CaZ(l3oLq;&M+wJ~>}p{#w)Mi<y_c>JVy~pzHh*)!bw>JEa?bf+e?IMwt5&r|z_BxDXMZETvpai+-~<AGaC!)aU`4VwsF9ZmKMgk2$Tdhx1oPn<BmX#vAqQV$ZuW=Q*jP!el`Z6GgsU}j6kBJde6|INB$}G7+T-SNG{5~PgnN=idN~@s6p6l%`$GW$WKM7s9|E|zi7Ein+9s+Es28iwW>aFtZ9II6b1kRNi2!gD0T3ssYL09puG<#VxAzy?5*&@)kKNaCI_{f38|3rx;W9=Vt?CWb`6bn|x{Wf^4qGFm!U3b9^}b-iT&DY36ymO}_I0*nA9-r_R%aQ>_I#WRw~*H;uDM>4jcc?@Z5?r@zhYqre)yM^Xie{Zdp&U!b~ay<F(ujdVvoi!O>uVZ*F`SW`4XJj49hewhI$9g*p8g;alU4?{-yRYi!YKrij?NMEo5LUm1-*$4O=oyGng!cFB!!YS1$MU4Hq$0)7nJ>SXQwX4w!H&_`<;iECvCCWvoTWGNnjlp!5M&YY80C%!Q&r355_!GOOL3X&AG&YK*JZ8fIy&H(#w{*kannYSr~#tg);!5~>8HQv@Xjs8BLN2>~TOF!}#{R;ePoxwKhd*XL=sdv~_i=HKT1t#x1CTDv{G=ARlXTSEb$0;KtkvOs==4>5$};+zx!sNaD4Iw84<imEgrF{DCPJggYI+#se3oM2xqu8ABsh^ot}&TVmVdz$9nB1TY|ofMg;B~FlF0tZSIBupHI;z>+&aKZ^AI2RPn5<{Dwk@PL-9XD%-9hY+lJnvOi9d>S^Wlla9wzJyO;%P5JC}H{wDW8g#95r22Cx>E>5W)z0^AL_-$k*m`QwLtM123#r*JXFUz--3u6erTdcfPYPNijwJ-MQc+oQ0jh7uVQ(bs5EQ+mMjDr0+oq`GSNCgunyS2_EcmazY>fOi3}`WkM(sPACBd4wR<XfCmx)p-)0Wz8ymK4u_}2Px#49%P1GdHp?)kfuaAnd)3ERTPp8FZMGQ04o+ERs7wnW_Q=PHUByY8$z&A&Nh1*v5C{bNzB|d5q|t+n6}(;+AMxD5LXk4$9L~urI~#BNN=Sacl%H<z5UfD#f(T$hi4%k!1cDT}K`N{FwjMIOv;g|uOFp0PT~5#z!F3?e$ZmkIXiAU>aPx0okYKg>Mq+683hW`rFVojM-Z-VKLU4Pd7g+?rT-&>BfEsuhbyO}1a+#j0vMO;CYD^y6vlu#Fa(mR_z;%8lbcfzkDss`ZH}_#m_KzFMmR43=WaD0Db3c*Qnlz<zUlVRypWe-$VcdHH+8}+pHps_)d<}hoUemi>GtAz7TL{O<=y;kbq3`N=TPMfudLb>YDC8wODoeq~kk>^`MQZcu9xEce>+qiMQxTf%yp<)zYP5;-g4azZ@)PPfp5bK$gKg#n7&JI63P|AqB`#Ct1S}}Q#^ix|X{{AU(sC^cTy3snXa)3s^gfk>1YSUWmOZAnUUlF3S`*4RyVqkGc1wpTv&4@z?OJ_``uucr8jaRy`WUL%snKXO7+)X9aT>>Q{5l7Jo*Fash24@tcjr{{w+`rywij&=zSMGN!Cqdf9zP7#;f9g(uzw*L8{dYJQ=2a2VPDuDINuTf-$Drdy1yVPZJpD8mM<@kh0#g5?7TMK*?3wqR|?%0`>E9U(k`lPVTBv~gft#gzLaf=tiJfFYs-;EHHD;H=qrD|EUw)#>aaCRhRupHY0Wmp4YD{7qHy+4KvL$J$?BhDDIyZ*dJ=~s;!rl|rMO9)7j68KBD?cLnIcIfGT9%Esy%v<I4Kn<;<cj4tFrp0+iKGSoE~2MPX+SPgLd&A9v+xwAwgSe3)c{q#|Mz}zQGW-BF3%r^^oU0-gz)Ifj}M|uxSxeG_W4rpm0w)50b|m`Hn5E(5fiahKJ5k@lEv-d8B^fLHh6#FDddislVtsn-?vtiw=_aq8~@j*~I@UrSl43qc0E-;^~hSk!z*}YFk`*;=C+8OyNsQ^kC_mYL69Xdhh^t9`W;`KHP?eNm)1>UW4oUw|zeQH|0KLb<r6@-f=ol6vOdC#s(KR4DQ2qHeqFMaev;^w@&xEiEG$AXnIwP&3iE!k93WPsae$~$=;xL^6$d+C7EP{T?QH?n<HZ*B&Gbiyfdp8lb+gwV@eJ9R&#2qJ$Bwi*J)ujIxXz16SW#guG$_7%@)NK17`@Fvz?c|AxqS3l&o4(f2D9+MWJMRTJ}y^DWt9Q@>F$BCKV_`BC<o>6JhDR@K8&smg3nHDY1G<J1Iuay4X_{(y_9Hl-+fey*V3jleq#zj-g^3VQea(t$rKyZINoL@zt_=v8UMQt5IDsYHdcfTQ~nk5z0djF7jne5fKrQjq@OW({&L|-^bTdUQ_ClJ2djc+#2Ug(y!aMa$dA*OKMNm$$dF)0i439lv3=KJ?qQ>000001mi#$Bp{Uv#ZviT*xU!yWsK4Y&ZLuA5`-a^G6p$g$iTn=00e*l06;f{oDP-I3Q*lTbVVw|wtB3g)L2m|{yUBL5C3F|ovt5YJnj>^&wX7)(O)uJ1merWunGmVv~&{v0JqDQJ4jpBvB%x@6{k*>W8JT+YwnO~4P*3HBHg~<<4d%5KF?V!8!nnH+YT`HZGlVSxaUv}A0tlq5gu2*i%RfAGxaU%3e4dv0^{Ke@qC0^{EWr%d@)x>s~(E}G#F|5uzVtbL@|@pegt#)%hzPRk~z%$s%**fy?|A{mX}f;__xN$+*M)Rn95Q@X?Z}B7N@-qF2si3lLMjwM66=f9cWS$0iYNT{5DQPlb-)rE?V0Ur+z;_nHjIs5M{3i;`4h;8y(a~p`VWKt+xRwo7?dmy!GFN@H-J7<PJ!;DhTuXGVYe6hb%^@13lhxub+&>e0i3vT`TP%eOhglS-?xejm$4Z47?36<;ogz2}zE_4Yvu)J)v}G6_Qlh(d|w`3+%}<2s+wu1K|ye)w})2w%j`y`6fu&hfYtsEcstsQt4s#acl>3vaYUr+zc7=3lOOv7MaJkoHjqB<HDQaP<P$Aeb=MZRILL;5Kz$85d#u7a_+N7eHuf50CWY^@=?s)ZMZ0+i&uZ|Gd<Z2y!>FSz<RKNp_eD9&+ylU6+a%n;h@y37fGh~`<PjLZw|ySL-k*W*!RsaPu0#NjrTz%>dkdE`#g^JYUVv{a%I%+CpcHz%G4VAxL`Mz8gO$9(U(hqn9c#31+<MP8+fw_YA3wZj#d=pS_UQ4Ip+bDwLSIpucajW%-(MH8}UAq%e<M;I1eyx?}dS*E{vh`xb=Z-aOcZ&sq5UPuy3E62(m4<D6f#e`4EX*HS}|Q<gY}X7=bbK-xBOMSo3gRYw~(iNqQkauIarGr1-g8M2>UKI!G&Ip(dQ3ZUsPEl`c%+R3OgxFLb3m8|TtUCgar(DAt%up%j6NVZSi%7%w9*+7#Te>gCGOJV$C81ZUHKgZ9HBIf3nfh?t`1wB7|nP1Q+wc$A>z^wy3KYD~D|+;l$;Ro%Oi{e|Asamy*>$C^VArzrh7+MhTf5s_gsJcgP?_#S_SNDN(T$RK02ica}XS3IR5ELCZNI&7YInRqM<1EI}#!6PD};84g;i?)^)H9A|d5j{8Z!buZ~QbyLWP<grV(ikP>rn7V5u7T62S74Qq6@)l{#q~<ANKU8hp-C>4K8?^=%F_{rGF8GAY{SbX{GJpua?IAKqJx(g0O+|;K0smZ@^ov%YnjUz=izy=ncjVWF}aCD9>{aEwlM-Ri$0Q$_EW29{hr&Bc3s6Rxrl+*sBdYtg!-EJA^4{c!C>I7`1A7Xm7GK6PN`|p+sPXVOqP*k%aZrQMI;+Wlmpckj%`}>+)GGiCJN9ejJh*iiAg>bIgSwf!BqmDI+$~9>7%G6x=OQ?eZw+yA2MmeUMtWX_~#?q+vs6;TFDi6OZyy(4ZU+f*s(|S&}4ZoCYNhpvpmLT9|O@x)x>y;SZO5>NdZ`qmnqbp-VDC!V~NX_Q{#T#odcOZx?XdWU^nkQFUUi1k7`q;l=qyKFk6&PU}lbQ+NW}B(M%o50&#kT{Z$tHqW}*z8P1{|(517el>VE;>a8i9+FWU<B~>qxfXEC;0}fh!wEST6paZ`QJ7G0!lmbf{%!kQ@gOG28lByx_rw~@fGs*FRFUqYdWpe8N9f-i=XcMKKF5W`kJfdJi>EC~#sX<Lss1KkeoYS5Q*FS@T-7p0`7r^~T;^1`t_hg}!ZN^VsO$5!ge{FLp$C6XyJPZ>9XS}KeKTzvqad*7m=+Pg1ViPc(&(3;nxk&AK<Q$L&{hY^Pl3a_JM@*qD5x~MCB@3>EDovF<J-8zPMAC^VL&;wf0WNZEkb#s}*G60_^{N`{A4)ByuK|U#xwjoKPpS$q_f4{=Zp^WpK@T_VmkqyW&etW8#TO9M!}HzE^{Y6nE!YBa$T!}EY@v(vv5gj%4D--X23elswhL@QP^8XY2Y^k+Xz(WgC~v}XK7JTGEHFy+TDQZP38;%&4Gy!~bwP>1)#m_G5g`GDHU}A;fIsaRNNt&>vaw^7Dym(Y6}xCK{mC_i=n39}3y#6y^q>4XDyW*R(t8zsNPQCkT?pEZ{f)cN-7Wz(FX~QN2%m>YoMzN;4H5=a1kmwvaSoz7P3mS~r(%GKlv0BixjEBv9~mmDUC}_{elxz@U1gNBe&KWkyNbat-TV6p8iaDXl`^I{9I9E3J-|3O+O}sF)+i<{fX^20qH>c(W{+bOSPvNC`u$6nDL|_E7F*md?AsF(Ng65Wz|#TN)dEoaOziq>;=0~^3*yN_HTLeFv|m#buXG-{J-Y{hlw#Y+Eo|yFfL3Byp;Yl5fXaJpw;|!!e5ktiU{#f1@_?(X9|ax7OnXmusYyb1>r6}A*EVakNnF=<Vc!l+`fL?>1F>Qt{EaG*A~uZZB&k^-RuxLosijiBMlC8WC3fsla&a~$fcZl*KsA`a`LG%a1Edd&D)FYMdG`SA0he5S28qc9mR@&auWgr924B*>jWX7W9~2HisMN^zPlR;qPdNNft+4Q$o4(B~GMUTA%O5=aBx;6z+$QCrEaSx!6FRQmAz&tzeEscDvp=h1<O{1dRt1O^osUDy74;pEIt0*~Kl3yoC%9s<z0Bl{CyB!XN0-NE#>#e9@mTXwd`Lv|@!AcW`KF7hVdqoyISzw*6naN3Xz1TlQ79V;L_Zug%~Pa;gf2;mlFTt~|GhB2{JjX@YkV$(@ZRa0mguqxJg)vs<S|2Y;Mn?6EINzFt#<U(#nQ4lMB|+)NYt16>qH=Gsn&Vah}hy$7mXNPOGPnz%;OB$OKidf%YMngx!sDNk;M4xow3X5Wct(D;~V+lfSj$R@ppL%(t(heW!LGbqAM!1p|`$cot;eII-p(GSLnXu`T=4c)EWwC*r~VR{d$mtIC>ChZM`SW;kw>1#7Bt&Hq(N6N|z^RH768~DUXz6Plw6fuBumW<tZWWvoW@}KdsKaDsLBA^^mgKhsBe2ub@Qnq%jSV!3QP3?6in-yF`VC=Ho{LUwUwu3BT3S=!Ghp*5Es_cJE9v6duJb`DhNNyM$4b`74;P@Wr&SIbCQY^Wz^2XQ3pAl5F>>ttqd)7RCQ%#T1zXBUsM21i1(duRX$PGk3eI;--Ifyz5j`Ln5Oz0X6!CT2w#LUl9A1m|4S7NHiH9siXqmW_aTL->&Ib+PGV-U*)~9E{C;qSyr|A_+B$-KjS+92|#|qpD1Sy^Pa|<*PYR#b1b1<ebR|FZX{kuyM#{XHHxHrMT;bCOD|F(I^m42z@{n`xNd8@E;<f)4R3v0q|U-@sfp|GjiVlvTKvjc>XGQH;d#W~U5>Y<c5myY#}ix!i9)zlB9<pD4_y)q#gCL6#2$|T39QWcDgpk1W$%i}+){<CQ>1kIY`rX^3Rq$SR9}<0ce4E_(6|#=MZ!vHl5Nl&0LDmq_W7_jv&uYDW)VfS=E*H^0IpoF_6XX`WIT$IZDuUbp}z%amipZ>f&~JhRiIi{7NP75@NcJ0z%9Jls4ELk=H9!Kt`f$9_33mvo7pQIu<UvhD&g(BnT#ebkd&fs>t+rMr&al(Hl*yT-4R}`@VLS>uPZT-1wGYGZxZG(Ty_(o*hWg;_|2v^#PeF+s=z8?ZXjsAb0&Ekj8KSYbo?_?5%tq0;#&f~KV1=kW8XN(TdsLfy(yc)bdHj*!4`3pAhj9)la9lX1HEbl<$l<o7sWXmzMi$EO$e$|d-djbWPq^l(3rGT{{}haSf^X9)VS}pslGwnoR3q~9c4ycPebi((4#`}t3d_a=gN33^)Gs7vW;dh9Y&P)t*Gv`-@ciw#Y-sOlFS9+bgcLk(@A`K6lBY&dw2k_!*G%J%*#OqYV2PB{;vWh_#Kw}Tv%Y2RN*oij%gjtKU7S6x!~?6$w!E@I%Z2}6u9FXjDckT@#`bg0#Z{<#Zqm~wE`&gve9+%N+ncW`K;*FH1vUYu)x`F`4u!+mfvO;rOXAq3B3@F<*bhNU8Cs+1Mi%Bc*qH^F6R<Vs4+gMpgo`uhLfdk`mUU6_5n?R9y$hdV;czH5c4VuT_-6mBMX<*Cx(}GN*Z}KHP2&D+l#2lt0T*DC-KsNPzpmmVO1%!=_;sPeB)KhnBQK<3?KnQ{lmJQUCY&Z2u<w44Q$hosFl<B1(UUZnp7d0!@#bKgUEf|Vy@w<ufn3A8dwG+mR5PGPKr&W2KxS}$R<iO`XfTATw9HdRYoI;S)}1zhml|G_z&nF+i$OublE4oFZ4lO9*&m;5aQwEr7EpBM;wjMf`-(w-W2fB24+!$GtLKwmP9@&XC1}$bpnw%sJxs6Ihh}OLDQ<V?MCRo2T2n}uvl!NS8K_O%Uj`CmNOl-N6P^9^EUP&bbJnceeq*yq46AJIsGw((Bz-{nin?z|NKYS%NGlP1gVg(+8TeCtDJ}yBpaZ?TIBpRi+;*Y8|*)+EpH?^?EsrXbpdfhZzSgIEQ6-rt^a#`*TH+;i<K^A@Y}DDQI6+LO?%;kIRI^qU*5V)MBuF+rRrTG5ZgC-CsrWs0Wx*@LED1eFLyxOUXnk`?ubE*U^f+woD4OIG-@Umb~L?Wf(RD8r5&RpB(zb`w8^GB@yKRVAIG02Hl1V#fn9Ku{A+9k0Tf#5QpE^Jj>eY=o%8pC1PFL=b2P17Xe0=swapb2y>J4W)J9V<;W_k1Dvy@n?L+>23OgMgLk5w1NDUVxqCF)PCS}#X|7M38CqHz+6cj)FHy>qD_ww0v_bo)lON5o!tt8qZ8wBp70J1XYiG&#_|LF~z$_Y=m+Od>6kXLxhWgr9eiqF|%AIoE!s<w_dAW+q@k^ZA$kSeb)8-45M;Ik5b?m6%}W~EaSc0!}VCkbHUG<<LY3#%!?y<`*58`ga5-U_PaPnz_GQ!UW$!AizIs2oyr)9J#q>q*JC!677$BwV`fWS4sjPgbD-==fa5Q@32H1(MX<Cg(L;n-F58ACZiT_<1i$TgZHUv78)CvZ%~vBLLJ`u1G*~CrKe#<Qxdn1)bm<M9J|ArNS?vG;vyKD<z$gwlzvS0DQ%y+j$J;IHOZ|Xqhr*Koqr#zMQE@D!$jLjr@YCLKH_<o58hb+}U19gIINc?i8U^2^+a1&_PFV;&fq&Q48{eU`hUs$~jITqlMfCGB9NAOj|%m#%E1P(y2>&2Z|V{C7MGMOTfY$wo~Sy&AxZvIdTZ=jwD_MN26PjU9<7HG~N4lEu=fW16+umBuzxMjt*xpqFgBWhO)#Re+bR4?t$Kj-P(-s0fDAQer1yfyxjQ|L;`DDNi9V8oARY;rmlE0_lGK0j^>U-C|Q;M3$Z*@b}xI9pB|N`75uo=t~DSyJIEn$UkJ)WBs3vCW%E|d$blUJJ=jPGdy&>IC;e-_QgW^cygB>DP(%#TQ<fu7`7Yt#-bH|pP(r89iu5I$lmNa$;R|S{`r5xK&gh<!3{g)8oWJBfgEUWYxn?|gIli^nstjvhvxJ6AOXGw1QMFN;Q~)oDJC|?A<9y&+{5kcg)J67=aLvX8`M^0JAT#htCK3Rw;&T-iJ?fLnJ$YOtN=G5+b>^);$KZEc3WPZYW_a=eVt{>q11Ym{`x#UVnu(!^>h-qL(OM<UJTgvlk@v+h$X`hEf?;G3Z*6X<&J|zl)e!9el-d64%#>*1^)d))wE%6~W+D>Am7?qzc3VSjw2V*lt5^*jR(^#~`I(Vx%kfy60yE`U_0epFSp+znLtrcwFe*~u1dHm@Tz4YtyoiQcV2e0xH|D-PwD?N9s%FN8BmUj%23&zafI7+V$~=O-{)@DoxnT~c10*(3d|PNrV`Ik_vD>?C99c0c>gKdGi3n3H^;=SLdxmzhcpidKwR$vp0U<rRiQ=<cF=u1H$N*xUJMRg*(i+yn-*8|ZS}o!^bY#Ecnotkot}yd#Dq%&NT|K;kF*Xu8`U61Zjs4x5Py7{7sAbTNSon~JG^ejwrC#GWixOY8B;4p-yqR?&y+$){T8AZh?Cjb=6d#zat#FuJN_TLtKqv5#QFjiEpo5G`I;^V6(|?ICrDzjUR{a&Fj^l#d#eF)d^_1!<r8jUVQpQ;}IXGnr?vvCcr^ERE*5dbM>{GGP)n!Nt)zHHWLKC0y!5gEr1l5gG1`k?NGTzU(U=gqxMpG}cl=@|_72?RWBc@8J%?t()PLD0z@r2=*ZT4AV`IH7uhu)uF7(`p)l6bsLgOHXEk(THUF?_8fi5D}(aDZoOE`150F99LBfNFgKbV^c{z?CFOV8wZ}tA$3JzFh9ni0orDE|e32L@NY^q?>bof9!lB2jv5BeHrIlL$IjV-sfFCnx@3IZ6R3!f-%MyG%U>NVB||<`R!I~ALSMcoWF^GLu1G~xjY{t)urzrw090gJz4MtCkvBGPZQssn-(_~!Q>~ZxL*)%AUJ<kB#|-C{J8yO<?ZGSTipu*^RC3sB)7b0=lCl6vWg5;lXN09b)s2SG$t1iw9Ic1)I|tvvj(aVuDbY3iOmZ+%xj_^&kX6LK%{9juPE;%jU$JqIFC-d>6v_ZDQ1}?i$|COvdI*`ll652bjw6KouZ8OP#Ffl%3)TtK3I$vVOS#ENyBfVjq}Psjz}PO??k6lK{Q1(lL|AkAk-aYd}m3iT@Fc5{V^Vag~e#gbVM|1?5wl{4Kn<3(WCG*#R9gn^T?L;<lbc(0jNF?Tis0=XJO^xUyhrY!mKP*$*(G*(PJ9H#0V1TorDKym~8ss;$VPs=+*khlYNsk$IDFyxKMb2G>CuKB{;&c5xm68317Cgd<;?VO5dSF3w+{3{^v-Z1A_;4l!1jh0^230iCm+`f8Aj_t*jRBJ;Mh!-cuqPy$_lxnHxQ|ckg#jo_{k8?FH_!KE}1Z?-GcQcM?0rBB)e_7kHfTU&84T{;UcU98kCj61I8N3K67)gUSj{Iall70-=e`2q34;WU|)`!)UOtnCo;dL;q%wHojP2f18-iX^jSnWs4b3#@+e!$j59?@nC)Nl)KUdB8yNe8iwjH!`r=#3@CyT<q&BmwK9|n;M#<py;?MjL83zp69^I)Ji+(@#duIeZzGmBA#<h^n8gjOR8o7fw1A=#I>kKaa*ayl(IGGhEHaAzGbgsRxG=bdQ_b|c&xUb5mk8V>KLf770KMDV`D%n`=-yzOEfoF=S}PE+nga-#I4<&|2rMSTZAZN&ih1cSn6B90u5GWZoC%D%uA>KyW<|c1<|f3NpZtyC#^4C1Ss$zQcLAjoFu%sDffuLUf>J6zx2*LZyFDwWi;*xyJ7v=WL?<nHou*OdbXEu}b&a^%t{w=V&!2FPS$D(a0J+Dsn!@?Zq3cexXnN0ryz{zjHoMJ`yV(3V+@FVd7GI3kRSK1&Q{4p(H(QbI?#gLX{o^)hc;JHEg;4iOx6wmhP6Fkq4njThC>A}0jHjSRIHit@XZqHBgN=u0QN$lxVLV5mMJoDADMlyxeB1y)vUw>OfrwV^20rk>g!FexG7}X)l76%@XHe`ik7I6&rbbyIxdn5bXnDCn7!6?IVUKiwJEA_8yH~>Dd68eISk4<E@J9n>g}MTIzi$vM$UqQy?1@-r4^h-F<3b`s#HAZ_6T5fsZn2fG0mXY+T?(T?6(6{x`$$=DjvEm{ne56c5!1lXQ~zF~Qumr2h`E)Ver`8EpP<eHmFoR6g<w>!uk%JoGY7r!MC5OMpxI0ZGLo<Uf|b#dA$l*@X;*6vw$=3hI5*-Shx-*)zl%B0j$Z>Q5rqBSkMTtjr1ukNN79yJ3NZLoR#1?WoH@gohkwI3UOq6233D$>=Ap~w74#&QR*8>tnDY-9(_MO{Y^)foo<YRQE--{<XfZvHCv%n^RgZ`&;1y$@B(oyU2O7mrxrO=H5%Nr<q~{te{~$G<^MvaZP7U83=2-$vz-J}+&KxDM+fR~XX?C?`IWq)vpH$}y&8wC`_%IoVE(7v#01f-(7=7=~AQj;_LO0@W+;N4@*bS+U#pV@t)V?c2ifIiT)Q3%5_iptdTUT1Wm%*=E*x1;MMZf=Q;%uDR8l%}W#Ww5J9@)9a$D9CgB>VV;d@p4VfzL@^8w4Z{u(2Q6o^dWG85vXxk___gN>Gynz1{4RfU5uu&gvTX`milIpmdp=<532{C^MzjM?>gwezlPb@`4WVLS|o+dP?pkh|ZhO)5cIXQv1NYMcmya=9#9WQw5?#9aT&H&F5VPPZSHDeT>-n1k}x3IK|QwD6o0gu*_~X2s@2lQ!mR!VU8J<x#L^wcY%_wg`B1ny>p<aqI_cwe5+K`G6)oQ=j(vDCI9Cvs*aCZAExEqHj32^;OZRqx4z3!hKKIl^%ojyIEEvN`3N{LYYT^2$TtklsPIgO%b$QLtMn&!%*INhB(<{1=nIY19Q#SF3k1JfEI#h3W_a=DQPu9NuHnVr(A7TM(j(p{Bt6$O8>F*}DDhXlwO}zrmm3R#fG20>9cFmkumufG&kyc2Fk%Yz#z>e8LidCKoEvLWs-(-bn+wn~&<mhH&5=uL=)$T3Q3Vm=R4O71&6_ZiFtNAN?w_Lx!k_Wl`lSi#wk(km$yVeW)Eh!X2n=A@QU4zkzGgp*nb9D=wxm#}Rc;`x1uQV-H2<0gZ-y9r$POwXMr690PFn6PEXizW;NAhMU}=K7JaL?qTiG8|%rJfWe-B8I?=Z;Aq>PDm8p%Q8FX2m0V}{RKw=*onXQCaLD?0%R2V+Acgye-(!;+rBrb)%N!2+cu<xsER4kFc=k~oNF+X(P!)R8%ZDIAuPD6-)v!cV-KmU?OfP)!dB*i=ESGY4pn!a1bMXQjD)VJBewOIEDLMjeF4DC7d~TuUm;^r~FI&Cf@lU}Kb_Cchu>p{PDzVT(!Wq?7iASoR+&o6vgIz6l45NIBOx`&ht(gmk(11RNvt`Quy6g;qfww`lFESkC|fNR8ndP2yOR-%680ta=q<>0v;g+df8W&CVuq0BG;ODe7f_5VKUB(vo$GQx9rG7ZJK#vYBaJ9v&bU&Bdg;ZxW84NTrg!-q%->s-VY1=0=ynCgtv7sf}fuFb%Mab5Vj+O*$rsXA~5E-2Y}kth=1*ak&BpQ2+w0tfN5}7x<<4RK>AY>k`B%T6~v>C8G1bUMgi=CsPCO%rtbImpKsZ)gBGcZhlxhvSh(k5NR-gXEP@_9*Ph3?Jd={1^ZTLh#O5lQTs%Zbp4|{4W&O=dqk|(%IE2Pms|+)nV@v6|DNQ)Nr{(Hn0W7RB8l26)e;{R6lWoSBopr&R;`>$!X7MnQgGI3sMhG3aA$4M!QYw*vZKeMwH9Su0O=}oC1oG|X&_%+ByIT#jJo>;Dr;@<@TZhE__Ks;rW;~vTmkt6*Ueb8+WKm|a4iC`Rv<FIL1YrNJwE?h09lYY<6_Kl-Wm0)p&yhdv~+?*!q@p>Df@-7M+em6Er_#^7zU04iB`M?(y-X|1#!c0e5svFnDFfD=hW}`mcX#3)T-_Z&iXCkc}Br#T#ury@E|1-VU!pyCeYR(dP$^b1=upCb|sEc$D5xvGIy=eksq7o=3&7qE$+mXcph2ovl6LUc<x5B7HzHW7rWLnsz8uV072<QtaF^uy$|~MwL4q7GdRqP6J*@&pcCkn<OI4mCs2tJCL2f7>471#I-fN|?|9$=fl<5^i4Dc|PCH<bTmybYhh*J1AalGHI?W8C(|WNJs|cTwlH+OK=D;(1N|)GSz>8Q@F)+KwH`aQw{#d=_p({mRDL8SNdb4iUY4*O55>l8ZTpH0ls%(Dd0eSVpj1jKt$hrWa->%ZQ@AQE;m?o|QwUdN4(;`4jBSIladT3hk-%GdX8k8FY<;vOV*zTb;jd)N7K4sdS5*Fp5v$@yyb}cRn{(6M7HN5d+pLE&*RC7DE<dG)_DLD)BiDH0Q$d6!Q(&SHn0r;Tx^S7MHBJ=a>a*KNhZK!n4e7jz6jnRh#jZ-eX%yOyLxsX)ydkH_Av@A&|E><<;Vj1{_f=HovmIDz(X1rq-*dKu9)_G7Uy~<oDC2zsb4t7WE;7B4nv+PI{-)2pv`hA6nE=?dQ7#QV-jmRRldnjfS)b-^vcf5ckj;3-kYXfp_RJaBghgLMOXlyq^lLNQY;7hfI`e(rVv=Nbug?8n;DFb9#y)5By4L<z6Kruh&d`)uw(Qty{1`X)GCGO^Og^bucH-nrIL+DFWy{EBQKTAz)KS`;h0&qh~$@Y)J1N(}lW+Z=N-w6fF;YrP4O55u*LUM4eS86V2nw?wP>9YkAXnb0*<rIpvXL3q%z<~M|DdIG!PS4P;RlebCV_(cXUd&is)6xz8l}2MSY~YedW@Hu-+!Lc8cpMNqezI-~;a?>bMes#n5D>nSYmxXVQGq4M4iOPKh%H`nD%}$M<e!Xg<itqv2ouDr$8JXrnj<;vvO;)c0Sijgok=ldxk5CfbR%XI+JcsxvPRk!-I|M+DRlRjj{)(LG?7?ECp)~I&ISO&*sb*l7=toIGcZ`?JWo0tLA|}Wj}o~xFJKuDk;-a?u=*3+AMV>Uf<)X;#Nc6f)v@7xHuqA;<k5ySu~?tH*kDQV$meKt0|C^S0ik}f*4UBtA1=<UD4JZ3?j`%)yGoZBzC^K+xTYZxNckF-y?n9K<*bWYRRh*SP0F-l%07m&rpcsXv^g0^#{B(H9%3MD6vDI?g`JLj0WkD%SQm5T{WXgBPl3)80%W4r7<HgPk(zE{UZARJSZfU0HOGsWA#7|t$Uo#26_X4ZA7tjSViDG&b4R?r&n;>>dT&umAeqJjerKtUA36Z>SQmZ%@6G>bX&zP1n?4T9{AxxtEC7)Wh&xysfM`xo$OIDPl;vm+PwJKdI%FWDGoxYu!vCXD_9s3p78u)aFWYAO)F)rkB(5FRz);#|=BBH_?Cj(z{?`7{IqB9tY6e4qv(bu#P%wqQ%$>nq90yvryy_~Sbp{jCPx{ui)PX%@zbD7hKzGZ+@4j4cD`unJpy}h>ZFBjfwKli19!H8&POwETFSmTsbwAy>HWE7j$01Nhd@m_XR`9Eh*4Yh|9-JGREJSFkmzhj_5f6Yptgh3`&n!$I{CI`0?I4k$xDr~XW{IZ;>oSOfEFjBZ&~*2a_p}-V>zsDVP_!}pz?%W1=KZUA0p40}k92zbu}LN5I8*r)V#g4YV+M9KTjHO@e{SJ%1j(x-@;zmNij^nvRyF6KqDT4!f(W1yjhT6dpl=eJ<<S_d1}He-I&k;m$GrqR8BnsmS3pp(j^|W;1N#!e>CUq&V4NAoM$7<&7$rNZugjY~#u05^s+rc9YxbNDnc`bGS0-cQc-}K{W^)$BGa9bY)Z>J2pqoSl9^e5{F&m;mM(p{+V#N*?5vDztcbHF}P{Rh%JhZ-)HZQQLz<JP13Ev}NT`Eu2@^tlN4+FQ`kTB~cSwGOwzQBRx%;6f8vo>2z1cur$A{!~IZokh+1xNs2O;<*BZpAk_2xhV^pU{kO;xa%R&?>9_cY|7>#cfME=P%l%>e&2wpeJ106W_PfjO4C8T9>U6xO{y5Obg+!8{7L2@nC-#`ql}fV&KreOI~GJ_5ja-$Rr*kZRPHMapj(b&tQ=DN1I6#U`>tlGei*r)7g%&v1MG*@o2u+<1?95Dqc^-;P1`Z?{tYzInA#0-vktfwoq7r)Q_k;RmiGw^bB+ahBC9u1)Zni^g%-zjAmlz*>L-Vsnq?xuDOH;of<S!NW&;W1ma|t7MR$|<`R_S9$;-srPDuD-Ig%<VR8gPef{oJ)im=~5&Wsbewdb^LWS7-*=Uw>zKEtr%%r{L?Tv~o)3=->DQG{Yov0CA^4#P^DiYtsENZaCP;Gx}5n8C;2|d3GmF~lK4A)OTzq=j-WC!3WvQR<!{RdF50f=ROrb5DBUNNOj_uW{<=o*}PSfi#6#AlA<7Tcm`Co}cB$D0(G%0roSs;ar~Pi}%GkO~e`4N0Ut-)4|e-1Us62kX_Pjps1s2F|{|8(H7537&8b1jcHU%$DcTCnai|EKrDpdw-(wMgot)u^Qa<nqeu6=a|EUZaq@e3M*15;DX*PGK8F??P`T4f~w{?DB^I0a0fUQKJMacmR9<14vji~YBXSqLW*lKQfAV`@;48Adjv2U?UE&9asgd+6BWc$c$xxOemYKTr4H=%XYA5=+Nm8=w+rtNtOEtL&XzspX;0+c2D>yy7KPqrSim;hvA4=)5|#(Vy-WERgv^{S5lmspg~ad8rTl^c<yf0sMvy0G&h7`H>Sz<Vk`H)MRbwVp>330XJAYkPXy(+r7%?l%d!YcO=`=PD2Tz~LcBQE!Cc^NWz*|)_Dii>~WuS8rs46jQ0&gc3qu0_IRDT5*8m@mHDbl#n59uB%vFH0wSs@<S4VJhRg5k;!wQ7L3+w-M1xp+jM<%^4c)j{fx?vTvB2<L*DDR`pdf%wHtzXXh$gRVmABeUkhL(t?1Be|=ajJG6!SVSJj6q28D&U2SGuCs6!Q$7rEW<`vGq?kNi7&J8>>cL=rGh2H`+jy24!H?;Ug-fJh?U2kvlPDCKNJnk&4u#R<gh<iA%y6raWP<VlZF2cj23`g2W=_{sF;);I7H?NWsqyC+wrtDBY459?w*+}@m!DAuCX$+6+FVqv67!(pJXTa|_Ci`X5KJNlG0q3X0{zldk-^2@P-mW-eA}CUk5xbv=?h=PepB(EXT)hnzyhfG5**q0Y`!_d=4$&wvllg*!c8@NHgnv3wD(x^?J!j0e>^N3l_(cfn*7eC)~RiW1?+%(j<Sx0>}oV<sM+;hW7PK+ZzZyqZjl94f5&gb9-7I&p!Mtd>Wwlp<7Sq^KZsB?NM=yvMRwBYzB0{g>Q~ja>gvBK9Uo9Egt1U-8=wV?o{n-_F7{jaLFAro+bqV5doqZrwvSkEV2|Lnzje#r8i|B|_1E%3gO-v^7^9hvWN#euCmNkC7_XE&0+Mp+RD2rT)kpi20EM0?6o8zrWw`&gs;S{Sgrg(OVDv{FVvJRI|8t7WCt<0KYS6HO$Rw~)DlCnv)$)BcoAagUf*k5AvRIhQ2}z|XwA<vMqF(riWHo@7RiT$afh?p+oqlY)fM*<j>~wxAxkP9Kpai+2e6{hmd(IjfAD6s!IWU5{-(|r2elujd9JA#ZkvK}tJUjDr53@zZrBDOFXx?r(;fbsT&mxk_Rk%XLv~G3_nnvqA1h0|;^i%BLwJC$J#|GD=@xv__b_gu7a1!JG@wcJ_*u;d`iZ6n-2`Rm(If}EX8nV)l)VSujfpt@|0Pv-_rnCyTN@MJygD&wiTdA9o*PR!{P0jlQ8@Ava&7OgH3_>uV`Y?EuShEIW3_?d&Y;LJJk?k#-bHN3zc4NtcNf5Pk&BrZJq<27UFNricb~+cdAT*j1f%AN5I-}!;m%iays<)kw7#({0IW!Qp2I2QdB=aj1RxZkLynquF;bhc3`ITIXgslk7$HNb44I<@`*mBAKoo+aSMj437Ng8xn2LqlD4A+RLjcc8*oSK}ma`AGWFS1R$B}Xq_QWQ2AsiqLl1XxLlBUU}rScaYDIs_v&^#Ulas3sPHxX@4v6N<{Rk500X@xsc^;_<g!bYL&GhX#x9Rgw>XccYiYub~gxce=6eh^T3cqV%CeVk4DXy7xLBx3cM!rcgTxSfKZ&r}l<@x&89B{z4VD;QD=E%ps!<F~t~05k+I{1w)SzoH6SZCQETxUOS=Q@u%b_G%G3bfK75wf2MltXyySmFdH-~`pKBO<Y_<4LTGHPyRg|o?5|G3@z*yetI-`}O<4L%_A#l((aR-(-?R=eG)D25VMX(SulV(^Uq#P(JK%|)Ad5cSH>r*>5w2s?+X^Eb^fudp{c}Z`x2KS3tqvn}Oh@DYzcG__&RL6A(SRF3L#K^)nxJ;rv1^^f0y~E#w;)_}AMk2cLebS<ZIXX@-h6<2M$lAI?4NThX3nT5fCN_wQ41vza~h(lA%YlsXT>ljedj_@y3UpAoiWN5I{NNNtas3l-V3h}M4?-qEzLAuh7iFJz;Y#~uHGDc{a{Cwqa_C=lt^3T>Cc7@1sejxu-rmkgaHx6xOy1#OPkAXeG3WM=!1dvLk%v<@&Qc^IYR`_aKe}OK*6<LFu$`-d&H#&jcFRfJi!CPAT;h7HjMd>H1xy1?xR9n@Jk6{CWI2c%;S)06m7FsF+p}cs)4QKO;NU?@>v0`kUpc>r)__DZ`h}CfjnBuvWPrz0SEe&f%$JXQNYPLfV6_DG5GkN(uJYE$QwJPbc6j$Z6sWB^*HsLOl?~?zCa52462YCIvn@H5sB^hgrcCoGqftc^~D34UF?bYh6U_*065Wx4rh0XXv}jmp)|!n6YWt;u9vXRlnZeSSb_`gT-BM_ug>6()){+ZKoWofk%IbRX`P$T3k7)^7E8AtN82LK3WWGKs+w(z7<XbT$wxbf4jDTkcX;49McWW2JcUJPcPIn|$U3Ra+A?6_h(T${P_RaXF^hl|A33MHNbWhdh&p;}DzvMrQ@3r8oM<LFBS=BJF!{Fy_5X$`m2VK$q3*V4%(Y5>0YcIlXai*0_l`oG2l&njDgfer_WPu&H_-$}3J%4%8l8H@&LUIPN|4-!ouriDBc?hGbpMhu1-1q`mc{~XVfmdf7j4|d9F`M=pvHNnyR7KR5-)}4MU@ETMy4hCV#$_9lG8m0FFT8f`*##Kyub=|2c+V(-fH08ODAI*bVT)Ds(50=gZ;LrhPm3~Wb@4oi?@_gn>w#%7iOO$E=WaDxo8T2J$+R%P#2w3GY)Y)-%MaQ62{xau|~4H_aUbw2P}rpBTJrz{x#Ba^c}$K^ha|P(@Da$ON5!U4~u}-{CXEk>QEyEgo{B;*q{}lNt95JOdKBXit`2_$UI8a#&3*Eq4macAMy6;PhL{I*oHBfOJw_($4(pE`G7&hg)(F9NTrC<DB!h&jOaK&;nQ1zi~#s{sGMG)%+E#EFcUJ|bKvwxvUqba6RS8a&2qFyW3VpLaLQqnl&Hj(JKt0#T)#2LtzU-or|rfK7M2oc#{g(CPk^F~!*3p?&b5ip_)>cLOi&jW3Lc2>vJZ!nu@RXdk3IZE`0}P5BhEQBaln&;-|a?s!Nz#3evZ#31yF;3t_A+?#N+1xZ1C1tppB&~&D@k+zE-MyeP`{xVfsUaOF>u*Ih{1e1zMdi5NdBmRQYOx8lKC^Lj=vdgz;Q%H$zKwv6(hF5xK$BykTK3epu;Q?`W6fQ+MNF+8rmennYCI#jr&vrjV#=k-+R8Lte=-A%4Z7CJLk4BBtwc{*(z#jDkP3k)9g*#wa#lBj=JvcFR$K-E<b64NN(mw3Bu3cYzRrhQgWJPB?_Ys*qME7pUKh5l*cu(;4r~CE79Yin$|8DK4}z^^$3?xDF!ZJo+vfZcM_*p)lke^m#oMZvHFNc26CbXS;L9#E1c;gOJ>uSb~KE1@=%StlD@Y4F1%B1{=@@dKe4MJ(C`tWhQxm4>Sk}!i@%IM;&n{QuBG5u%=TsCF=N1l*?dJI+%y&I6yw~{I3?x_-lIt_KqKInEtWYz(C&4!x|V%kcpKkfhFbkSz)UmNajXvl=Yds_&*z8lcpRTJ;Tj?yVHEKH|4-#T*gOdX;lC5H7GimhprzLuIkd-+L}j`{d#IfdtD?!xo4Fc^4}GJRH6@;X%^j_F%j>n*``{AyV-@y)R@-Gz#Kj}c6KTXtA&1fOq%g-j>dGJ|G<j989j@;l?u3np?h8wA9p9hgu_aBVCuq<Lk7pDBV)(grJoXy0ouEAE*=Y+LRda2k~#!w9F#XG9)&X*uWp3aDQc3v&Xy=rAD@|B|JDX~Wv~J~D}#(=e4-6h1jJ^yS3Hd|e?_~x%-Nm7b|=m3L6(rsCG%f9U5mJ9&IdmW8J*_RSkof-MGZdnue4!OIVz-JL_ZtX%a6Re#^xpba?b**qZ%~oKUV8=14a|Xiq#E^w9A#;Wrf+Q^s3CD7kR5YiDA)2*Xp^=e`#l9Xl`<4XjDY>08QNy&ip~<21VcQ-!9U|zhmKCccmbyFTFX(-~nB`dl9%aWMLcVFOSla^+8bIs4?24*oOwv_LmC{7#w2S@|hqUakk?f;G5cUC_biQ<7u@45V4;x;eiv1^F#**m|!RzRlxjJTL^mv)LIN@Pp7hjYB-H$dAuNGh*50PIftWHO~$IP=Kq>?FBxB^kQP?XHJHLtUo~oGi{U9Bo{1D6P%=|EK0}%Lj$S%{xN<!?_zGH}*HW5X6U}Dy4<?s+xYDY{oA3r|;_R8EvH+;2c)UZ7H}jVyfNHj(u^*dXJEX>NQOw2^_~itkBhk#~*o#}}2Wg={hII8fUdPbAZ)=22mo@(Rn{DlKZAJP}z+bUJ5Ixy(Q4;2Ch7hh2+<tLJSD<H7w$|%o63$O;MH!xp_rIxbU>=Z`)9hd)y(XN9`4?8^dW!w_8_^6`Gn^fKK*(=;GKyyKv^Bx>aonJqr>qGB(`j8RdUuSN;<L>7)nF`x-IX$p7Qcq>WfOW})0=+;TxAU=iTm{fUaHTv8s@|lCph)z(w>*zR21kC`jKb_)?)FHE0JsKfB|KafO@gi*gS{N(aIZbjEH}IiZ^3m(kcnX0j|d6%o@Y`=3c62_G`%sby#2G$#&1<N|gG#oY@>6(ya$rzIU$oqQ5s;v3n;)fdD1{$j5AU^Y|uVk6Psl1>7w)c#Z@HrH<dZR*TF3<cWdthPZUglxf@D$(GQK2liXvEneHfUKWY>))EYxm62YLn`dBd$96m4S`BXvQv4P+Zq-wDN)qif!pAerd@0rNoyg;DBxNvB#b5Q)rVRk)_sJb2>udOhwlJBeOBDiJ;!wQcT?Rr4mt*?h_kFm`oC8Vem`Ap0YVwDaG~$v(=T%UCTw<uIl|v<<hB6!JDMelZ_-0aEOKNrl_}Gx#x{iJs-9!clW#xwelaSp-BZ586s#tGaGK8fudTBD=-(-^7MKB4(ihrwPAA-L$8lY6d%ff?&<Ii-$>~|m+;~Q1KW|F?v^YeMVp`BEY=n{~sI7p}tev*Zxme!~zHKv_y+V*<=<sNU7nP-XpgYU%sZyGlBqN>^^dX}Ul8s^+c&yaH-ibAv_Q3E$r^60l$rQ!nF@SCa!!E1giZrgHCIVpFE08gKB7lb`Za+pnykBE3h&r#uYos&=M3mc1Y&~$`6y#f+aJ4tkfRu<Na28CPDI&nJGBd^yPs>^eja$hJ?!=ddK1~pEDz=w~+K)m+dsMA5!6a<>sE(6*GEWEWXi}hRfvc2bL+?1=4uG+icjfa2NyIY#|x$&*GPQx1-zbk=JgK3Zf9;*~6`J3B{&GYpeh8h*}_81zi5#NgjZfC$CCpbQ~AmZbPOx)c>^Y#vJwQxn+(c9IdjAW8(-ni}!oxeJtEmwdo?Dj)bf$<p`VwTQiJVz2b)C$9Lx}@S!H3~LINxHz2)F-<`Q5Do6e{6G$EBo?J0C$Ri)+!m|A@sp}rzC7CpBgj7zjcW=gGb2PIdD#*`O(yKxD|QiX=0@<H3!klSXK~*3mjFY;dMCU0R8$DHocK!+Q5%5r+DAHL{XxdOtgK*?dPP9K`$oyQ7^%Bm-kF_cVj<3sq7B70Z5hv3GHc>OKkbomD(BmgGk_4564ddC<*_Q?-*}JWHNU#6_Tbt3GI^@q}2{9TAg#@JFEmY!)ZU*_+z#RE#v!|=PjMidw3<ALlKb%$|;2ksK`l>!bLN#+gq2Rmn+1a-9IBMAE9~%@$x;sP7s<2D2jNy6%uNw7%2XVsS{*R8t=p1l2sPIVrJ$Q(X$TU%yUw3CypnEwE`2MJ3REk@zhKUL{g;{um*X2I1Wa+$6;!$piXV<^u}v(7@12SZS7hKne2yzM46=rLr&<KME!t_{4f#CCjEWIJlL?B!AC$8cxj|n`rDa|(#ifx7Z(A{22!R!ij5nOwj>L9@0l?D)d*J|J~3%E1wh`KFi_di^T|4MPr3i;(ZfY{G_6g9vB&z6fB{rIWWaNUfAoJ-n}B7l@m75Rb(*>4w~z%ihS^vHQY(DYn^tDJC5YKuFC-A*#wvo06NymEEz<$ss0C<(u?LI&iUgWH+4CT!P0<c)0?2qLRlwqy0ca5&Fj_fEl*xLxu)~O15`oW3#~}s7dDj#b40V6RMoQ7kf-6Lj!S58F8)UX9nA)EyAJKv<S-X4?-lxP6Y%RHqF3ppa0nT$ptkFQbcoW7gN$RdKM?xn-7N1$2K=HR~VsuC&%$BBv3g1(Im53G022_TBBaT@U39lKEE>InEJCm=6zSnsk_xM%JbrBE}*|fzK7Ve4s2%{JZ{%-xAXMuRi5MWD&VcPyG!!AyG@y*o#x2PpL@0A|T|8BZT%MyTI;oSV~30u;aZ0ZR8>%L^j3$wZT0Ac>t1SW_FOt3E=ow4KEMCRMCFH9Suv!{2ks1Z%8)O32&ContLUQx}$go1y*HbcTGemOC_(S1QFt)a}H6H^`mXjD%G7gS?Z6h^_$<3B7Rz@5tI=}+K8v*Xjz#t8Skuk@vN5~fp#E~s{06ynZiNU-Wi;9pBTb<YFwNxZ1U=Q!M&)_lA|kRjS)DHciK<#qg&b4xKc$nvtUnOHje#EdHCg}Lfw2xW}VTV(rlJQs19V~^j{A3IUyfl+R7ud&0cU?IxBU&M2a$e$ZkbGXz&{{~%7O%nro?8a5qiMRy%=nbe%p`zs%B{kG=rAP&kk#S%BbXceBIRbFe0e}IUv7QPx2kFVzZh%+hjxe%i?PK=u>NW$Vd1O_&3C@i990W42)((U+_jzm5Rgm!WS&wBI3oQc?nJl~Kw}y`h9FF9PKPSdK5G0`7$-+9v?KR!asER;TIz0oSYT6Xz6sN7TiI79fp*G1sk69CQUI~3%sd(Po#fIh~&DVgfcXM2!tefi|1ITXKTy$UswmA(Vf2|ZN{5a6L=g4`!on{-Shv5QXovP1p+GpCuvEtck9`k|09vvH*G*Y9@@3A_-D%ZcyqqQc|7gePVonk9|KacbsjN_{6l2Dt(PloDQil{p}8lcxX2c|+^(Th0mUwKcl1*{i}KLdyZtVxl|++pbZ9AQP2W=d53G{VRFif#fTU#4m_?cWmh*vZRaiN-OCU+EYGq!@?Tye0dxi=-7QBm}m4<_h!!HoEn+jpc!0fs>{(f$sMKvQFM#=vR@2un;rugs8hO9upVZZ_%GAg~Q^SkqE4}?(V!KQ9j}sJ^Nrp#0LH1gLQg7Bh0hRnA=M7{fHvH(=~?cd2t$7`oGxjbgrCtJrL~@Bef3If%7HV9_bjf?oe5l@;+TE;LuPdiG?tmT+&)0yON#olJB<^onh^<1Pxf)+A&$C+fnLQ)rC(^L3@I@)&ERtjm+vE!2z@0eU0wfal0lyVPOpBU8kLwIl^@w57@@Wdb6H+EW2ohp+{c6M<<hjG!CV{0w1rB?f7fjjf(4N$`OhvFy?S8V-jwPZUO}k&w!A5A$N{bOe><r)Cw7alTnTdO1CUw(JK@42VyTan`vj=uMu&-mi+KF?Y3?KPx`8g$o|KZsEwT$a83nU!31v-2%xqNM)SQ@Z!8KnjkQY6dXs#eFeIh`o!mNi+T>F21kb%h4hfERA-#qaMC&+17UZA0$&zE<h1LvwMVfjSNz@u2KA<dNg(GrS)RdV3tzo?rECgkOm*{)Ta5cHI_5aT0rv<+g*y_uRGH9dAmrC@W*BB6W&T;P5ND`ez-Em!{UPWklC4O^(1BiqwOa_wUC#1&iq)>@^EpNLG!$-p*|2CC1UWVCDpe)L<hvC|Evy!G|3GcB?*5T;+eKwD^nWzxRrYyU)w!^g<xB$c^PH^g4>Hs&izY_NVJju9bmaM2lLtPxXpe!+PqNa=#1p-*J)v8q*!6-4uDsAn2*?Yw_LMERrJSjFb;4dV}4D|~)xa!#f25wrkOoWGt98mhhgH;?pQm0jh5Bd)PN5ntT=y=BHv^AX;(d0C8SSjk)eaA<fGknS?KYMr}!3;Vwg?7PzhRYu|{X`@!wd*u+weKgei*Dtke!4Dlh;o8koad0Sw9#j{SzTx^8H0@Oq;z7=G3}o^2GE($Dz`@?9)roa2rzCR$#x9HSNj`Dzm#fnjwb<R=t6t4Y!oa#`N@<t-N_S*D+UaGRm-Ts&~VvX=nec@YKR9kU24`g=0pO9xjf+JJA`yH8P-NhiHm=L9@DXBh9`I9h<4^+YgJNo%D*HXPC?H1Tm~^ffa=y1T(E0f%6hYD5_=WMV4Krkij;1Uvh;=<LRN%xelgrvuUQ1c6H`Zd>X5TT>SWB|24Tt1g7S4LqWIR(Jy_SAXWoo))5!Ky@?I9}Ul?t<x)V*^tm9t>EF{`7&}RABTp+?jRi4QuRpDp-8J?`k?<5X6{|{^LSjP+^LE(cFkMO%wbKoRlYEgKBQR|JX_M*ve-<Hz7`h#UCfs=xsEChootQ)mrh!G|kdk7q}+>c%Gb_=?es)XZ}O-=O2tK(3HJh!Ggj(@8DA|}&AR0MeG%&Ww;&p*0~Kq>(lOuBz^TWn@Y8raTVHEErbnPJGrmU?T@<lvTdnIVo@CqPZ?_52+D?4l|<O&6NUC1IyE2kI@{i#yclk?w!f+`FO`$9s4XLM)j;ou-+E=2F9LrrP~@`8K>mmv`6G5|_tagt{BU_BqU`mfk!sbm_Jw1zuK>#NHyZZ&6siQ|zD7jZfO~=t2^;4q-9~(EqG;#r*KDC->|-A;;Adw@7w`q`kVdZEbsq?c6EULw4vc-HZ`Zm?sJ-F!@T^(CiNTr+TXG2QLV`!J~J2gqkKD1xsq1LPi%VJR79}R4I{-pBy*D=iXC?i#?d5i31Z0jiTVnc~U;#rB~YOBhzgZ$GYGn^vRwU3i-va3g3SqR&sm)Lo5>jeRI-=jld)Cy8XuW_s>ax0VF@q(xe-t3+X9MO0R?me4#3JtlnNiFQIpK$9DJ=;rxxgeHR1^ANtXn_<r))<%+^MzK4tXTE<a0gbOZk0P)DUg~y&i<$aAn)||em>-+3FXd<FgO;O}^vwKVH<g&=-^kd>Ut^PK#1df08*m35tCJDY>+WT(zA^Ul{t$;}W^S50-5Z>fPmv1rK;9llgH{~SPGv8oUAbzBV0$LC~HA~=f#yK#|P&2HDkXvddD`vu~Dz2)kD*ERF=|OzQG?9#J?YZCO+YR&s;{-6|!NErc2Z6t0_@ld5_Lfp)OUAzIM(G)5n1vXA0WSkM14jeZgrQU_%~FTcQ9-5nVQ5%)u1iyg?cBngh>mE+^}enfc5S^wGKr`i4~3vdje7)+CqTGjTtStto~vunMhPyv<))5QskhZF`?{BZalD}A$2AoSci;8pXO)+YX6(BaDk6dzz}*aEx(_g}rJHdv*e3uQkig>BQt4CnNp4d5a$h7w;pie+RUcVpp6>+>(HUkd61YFRZXPxAFucNWJYjX-xeFG8Mteay_mRmju73Z)OGEhz6)90IzyPPXmfas%ELatQAYPk`&X;nVVH2^U^F!A<@4jo@y1kzA)SOOD#DA;vhhRQ7qx<NnPerQZl<LtGBii-tnp~re@eu+<=|%1mCO&<7EY25Nsv9hO#<WE*tn}<C6Nkf9%9Sg&8J_d6C%1d)e*HM|R;K-?`ZCO>>Si@xnoLC`yIOW}T@;$-i(>tTqvl>+FW~j4eY?6J^A}cjwaj{Pe<UZ|@4qg);~}~YV~Plb@feDTY@Z_#b2SX*sc5notJ`-$Ne~5j=~NuC>Jfg3E|MR|l$a5yD}`R8aI9>RB%OrKPG?W|5tXEFE~E`oKa^Trx~<B~Th#(Z`vZP1iKOAr-m)90ekx0TA70)yf&@qJ!>GKn#K;-k8P#pOCpnzim$$cnoD||qx0ieDjQ#<~N{S(;5_1Jb;za~iAS=V43Xmj)`nx}dAE#ZF`)&OyouXata<i?bj&+a5?e<9rAM|&xDtvqpiKJt!n~^nE7^DtzfJ_Bd58{9zkn;CO`I&Wem7u4JAD`lA{)p4$2)ci+(8Rnd5J>zuAkLFWB+_-#wm*@PK_WHn#+9QdnLee@i^)9T=ySW4C@e`(Eb%eo<7;JYL{8Fq`a}#lUgSu2#%&ToqI|bFvs_qdDJlb+wsln2f#%c7Km!d@Yye!iV3N9K-*mf2Wb$Z89kr71uPB!3D+-QGe}e57M-WK_c#%FaeD_Iy2qXbM1wC|)VOWN)R4QlnTI{tfo~uCuSX*cUmd93~EOgl7fDe`&e0!D8IxC&p<*IcYIkn(h@wiAx70Ye%wVJ{5tk6NorvMB15JNF&G|bjQ1gvE=+Y1^R7&C9MQV@9)1I(6zLk}%Hg*y#K1|}5=kTkLhK>|}I88h^tM5Bri#1WCU3M)i<qtGLntk5Wir6@9mNYaG*tPezC5FA611D-ZGG9fVT&K^IHC89o%_<cU3=?i(*{yNsouKi|HqC=C~I*YYTXE@7Q>vYDQ*4w7DhB<4wjKdgPooQU|ww!fYrn#)^HZEIjIon};HLPuRvzfj*XE$pZr*T))R$uMfF1wf8?#+19?A6<~H{&dKGtQaQId4{LT-IUdxQn~3+jNJs4c|{O@0}whaHloA+1zP*v-d5=8h4q^_-0!78xtLx5m>|I_sICbWSzCW8T$<o5w|F+&kpD!@Z-2+1H6DODlu017udb%%99GHcILAMD?|k@<cs~u-j!CN#=5ONqF0D-L_J0*(&V{Q4_K@iAp{mGaFD?T?lVLSA2<sq-Q&RW1^AY7HA)p-RV2c`^8Lw0$@eG6?-Y(k+}kv+>onO1rrd<fHmz-3z1pqWJB)$XdvD?tXAmQmq#4^;&Th8znGwN6N<0L0QsLi75{4X->}t-xN0UE!occ9A7&^MFu!;z&gQm)nnk?k66G8v>=pKv1DW=+Xae>jTmOn%Dy6WG@uuQwOt7HXwl&4*glZ4~=BrQSGNlH$io#_|((MpD5DTbiUM;e*Pi*nye<+v^-^z<kCyO+{`NxV47@&L~C>sNNEBn|Tz{)tHa|Ep=W>lSA?>$XbBxurUDeQB;!n90ywL5(GcVP1Mb5E+&`tWu?qKWPj-r!>3xCS8@y0Ko;*1_~0;p~Fs$lI3}GG=(Xx9pgOn&h@s*lX^Hl%W8DgC(aFNJxR%u^r@*Fm7}Y8_4~_3`8s?2)USf7yM7*_$VHzDx1XtF@*JEh<zXAU6e}#TQb~lfN6N8h%s1>~(~(M1ZL!C**42d-o}!%2IIio1=Eg*a#|VwA|HDMeV(d0w%|B3NnE2RS{|yl%HXNj*L`6|6gq31sUY?KRN40Bl_i|YsrqRW^e?CcAc0i8J0smI`q4)_u_<~3!dR^a(lygG1C_<~7Ed?NahibLbv2?7xf6;MI$NXA1IboonffhG}DhCAxLMm`bPDPSG!w*S@AM)P|2Qcy9sa}Wx=^B^2**)Eg+Z!^1Pz>X6#bT|3F;>ZUPS+LJ7dw?$=cn=mBr7cyj7bjVILYBM2F>I4@YI~3+A-YO4QefxF_D6?&U-?f#kd$8qJDk8PL;XUo-3%!@9C;MvkWmjR_5{0t|MtBrD9JWk%ba^%l&*Gzo??Hi@K*L-O5Gz6)g&cU$PWIPLo9X6B3D3(JF;~f9WU`#^k2jGu52a9CeZGMP=EuxJd#-kFeuaU{_{%x>q^><dg2+dnO!`qdn5A+(jz+WaVJGN^4uE-N8S3>*R#2rI%vlr?^M8#HSbmKcr%lzLt2<r$Qg{P#&Ue4Bt@5qM^_ACmyY<mr`g7QM#h29#80k{<7TX08c2$g{qL2Q;2zq@|B}N7#;Ztvrv-1ko+mEY(^0g`Bo{;VM>BxwW}{n#u{f6wL$1bg+ifH%UItsm()27C1KB`%W4_xoM(r#&kaUcQGyBCau|2O<qR+`%P{6FOz6Pc4Vx<}K!G&=<>`G+7?y14B}GuAnFd%G2C~6vm9nuxL9oU)TObdjO>uLGlwjEDI@Oz9+diO|Wf?75?7c9qPh#T&@?}MVH8!Ks;IvF<u*KZHSMwuK6n&&EZh(}0!$C@vARTnit1w74SK~JCLDE8rL=mG^(1&(4Y{rrwO0(<QKc7*==bO_bKj4W!0V|j1S|LI4%XckH_64ZKyOit;l3G?y-sM!w(xTed>j}wv;<|W|^!(&`33&qal(F(96i(%Tn_$O&F&e@-8<q!^PBKfpp0KPDB72u$my<YQSIXp1l(;?lN5K)`1%eo)6v|P!07&(n!}r1-^eYICsOreqkdM?*$RbOy^Zk?8obPkK&-wHJPjqZ-Iyz@$x{S7-@|1>#&Uh+oU}S6=8cxg5p2B2U^C**zkB*EH1rQLDNr9oK&?C}QXr4j;kx)pc$}})&n}LDB$R?n{1dM^!WDE@)CML5tn1FQ#$7Qr`!2yS{7@KB;3?Pi*)@5WI@Zkj-x-G*<fP{_&K4f5EXkfC<1Q@8`Z5NrgiUX#1cI8+^n3Pl*nMjcZ7MGLO7OfULh~R>iS0qsS3a;3_^j1!EwN5jwZk3}$J9KKelGUv;C-t(+Dmlg6Ex9hX<hl^q?ge8PAz3c>m#%nC&qxH4D7`2kzN{oIaW3{LJq9Z*2uVt<wp=p-4Oo<}53G{iuo5-l@1+7-8+acQjbM6|de^Qz(!P`4{>!6ah{6|R*IBEWU&?92wK~<<I=0nb8mA&Sq?UNT^_E-)R3#+$ZAk(`QsUrvIFyp-1ATIc7bSN`G<i%&9*;ULkqA^yNj;S3g(4N31W|?^(BoFqC}hdWAHQ1iQYHTHl*yAk*4*^JrcBCRZtFn~;)sM)6{70#ozD|`iIJ$~Ee^l+l+Ro7uUsnm7g|16{aRbGzqq(1|HWl#xN5HPb6^I*_~;nnfsqU7@Sq1Q%N+RDWz1s1=}zm6U7%go7n^Ks-A4uq4-ChHBQQ)r0Sldj1vJc{VXFqaEr7vjBhVrOA7Zeq)o=zaP8b2-989o*0Ui8?9BKe<I5Iv)d~7m2vg;4=@W5z%BLb7LQu=zwiCX;zwW!v8ltY3ip$a#Jp9+y;=cLt<oG6MT9Q5K)k?$K#np%QXdrC;zp`dWr6^ufiP85oTD&3#>#^r+I0!0<StQRB{BcbHK9fc?xL}j$=#t-n2m-~d{Pvj-y_5-x6Uj8H`q*FmrtJ1}HYU%z#oDlr4s>(q>{G-IUfA(0VF41#%q0;a`104J?IpD#vG_X{#tVo4~MZDZ{fTd+JZiaTj2rM?p7>Qcy8yKz&(E-&Oc=|?*vlMj7U6s+2)jLfd#i5)yA&UFSw}&oNhT0R1>PnW07#Jhd;LPXzKI=ned~UNIWoz}v>av0w8RreZE=xL{t6++~A*=wbwpOf=S*&?T+8LX1iz}IeLkgmDw6CC2lpq{e_)+C}@h+az{iBPX?~;}x5heun(a1a3T6{4lA-Q88HAaH54)!E5Tv{XPSUMGaN0MaJa0bh+qnz}}9%Mvg%V>-hQmt&<8Ir>=d|hi?8N-i;qC68ERJ(2kXEtQ{aTja6#GKCM3JIL+>l9a<eJACv(+fk1u#Mkvi=y-joWrOT7AwMJ1OOBi0D~|9BtS?el1PMd@lX|hRAft%$xr2@*eFR;G^Y?^MwtPD0T37n0t5i2qfKaqC}N?4Tu{Z`7&?$X?F_J2TP~}tUvlT=Vc<@#G>Z%EmOz@=pw@U^%{8lhDozc=hlQ0I|I^2J^6za1wRrJ{(ob1bzG&(wF#5>!%w8hacxPH;cjRUtg*@Ev(1bQ9irX?WY(ktaN4}7TXvC1%-dh$o*SnK!zD9DJ!Jf0=X$y>EM9A7a&?l$oIw2~=3Wx*Q2_r}{Ot1BAh_&j#e)KTVU5bz58Hm^-aLGF?YX^p%Jj4?gllAcG#@fEhLHIl76yZn$!UdWbcS}MJR2Cp<lO!w;Y$Lpl@_q9zCdLLepvzb24S)@oa&@IIGhvJZQLFh|93?^^lr)q@VS@RN0@<h2=AW%}K8Px{?j1R5uB~$!(<TdM=BY_}g;mfMm9R!gviw_f(CgCW#D`)$UGa}1!TXm>fOag`N(wF9DilowGfEs5xo(GZ0dXj+ARiM*;kfyPbw}o>L6x2HlD)Ob=|seQNtNrF0x?!IO<TzB0M-})u@dw;YbJ==FBVs^JPycf%J5XEGv?(HQ`r0J*~Ui2m-b}!jT8?DZna{m`y*wsInAWXlC8sE&f!^|<~er@V>?^3ZQrZ}Ill%_FK19CK0OtJpOdl;VYwbgt_h-akoK{Ha8}AvlNma6jg17BI?7DycojWL-eTFl0H*J_`C}&^pzxN6{Y`U#st#IhGm4kNukVyR(gheOIvFLm7`SK)J*flV*$Bkz7)W>WQYsrWJEq$c?qVOZ4MU;G9Zg90vb?bB3~JqHcVuUy!~LCD!#WbNxQpbbv08|~!uzQtbK%P8ivX!U@vfc@x_pN~h2#tK<dImyWQ=yoY=qAvIjxcom@Hv>@pkCsKhy-P!ytzA125G|ccLN~(LO<0aOa5JTZfkbR76v57Rcc0n(J?IJFBqdB#iHClBgWJkeSg0h3i5{KxRbe6-*hix#dspo<1XRXcv8GZIqfokZ4Q>YBH1wpNP9m@^Yj<B#9NV7{VFiRlFE-HUfA2QNZ{hp;Sw{xIn^O!t@jHV{N+Bc>&xyC1_<T&x;DBrg#)rC4rhcTaCWZ^=bv8mtU~F8EFQ@b6t1C>x}ZaEr!$8+PZOsh9ryUtOaS2JkLDeoZ_#DZxUMh{~TuD#s7zuUq55zNAu>)yWu`y`C_zgIdH52mIBNFfN<t%Y(w0(Uf}_ga<m$3tLHl^_({0I&KVAo3EdU|F@RX?MilIVvrL|6OIUOP`GXzphf;<|a}?6&6G%lE3$ujV5Y{qSnxoarMx@>gS}!-d;IS)cljkJrL-vVJ$EYN#;LO@IOs;&DPVy;uW|{L3G1EYjYEbxdt4c}_$B}fR&6|VlKQ9QWdPBTwqRGMlWN6U$-t}!>v}iW%d|XSXg+U%2TDw>m3h4R81vCw3&hM^8kAi-faBIG%B49>omOixDVK2kyI7P^W*=1kpiw%H$!zE4WsxFBe19aUaz<8;`+7&Iv_K$RlwMWFw6F-eatTJJ6W~C@i9S@uV>1Nb!e2_p9SO((^$uJJGT@E8sAsXw<U^d~Z9(Guyk<}p#eaCh@=9fCj)I-1yo>U+cvw*TyV1ft+qpF0$x(<{&;WMRY1OmdBK*&6p)=_a*o~y)Yn#Fj@8l6z&>H}qyQ3g`}M#8<R>NPi+tj+l|CouuY`@ID3^^U}&A9Q4>@gcw%dNW=6F#L-dRXJf+p%R2Eb|{MK=B7q-i5k-1qny+~PeW?haIa2LMR7lU`z)HcirT=9Ff==u5Q+eSq4Fk;GtFZ6#0=K$AQ}iFeu$b~(A1``<RaPCYN2&`i}p#9)_}2){#|o%p=bakdD>}46zzAyr;_^l_Ft<NUV-}KlpFZ68f=oyM^{F#y~8+J$*F16**{1NMBQfp3Z8v@i0+I7KA1+TeQK;AMA$K+ieC=!5}?t!+yQAPQjw165uu9xL!W>KcdN8GN~+Nejacx8{h4D+YKVx!r41=yx&W@V{R55*oHj-h+=W!7P8WoT8v1mU`A|~ZZ12E%5ir_IFT>TY6)cCWbG@L(1Xz<Pdu9%g6|ztb*`88K;g{yFEb=pkY0V3&kBeVaq2>DY?BKzNegE_1f)<+@0YccEXb{*9DBPJam_fK<?~}6Cp?o+{$exb@JtQRSfiJKTP6a_|*i?gB)pX!}gf?wQq?;tx`WTKWSJu!eaj}|lG7+F`&K;u{C*d$;gUXAb8V=ePcLM~Y1sg-``!ZqTZG#x}Uy-E4V6$?!L0uc=m$Yz2ynG4F+b;`5MGps!dTfLMb?8pMmEc;W&;_mxap*H?5+OA(c1E39O7Ej=5=0sV=>|qDUkW}$JXG>f)exP}x5K8~%*MF0fq}A=phL-rP4rh7{ILB1jfbSD`<(3lu)YAbf>`m##e8TjmdRc|dVurP*eyn02~+*+!!|xp$x4^kQUXwHqqM@V^P3wSOUV+Ei_7cOeW}#6wSMAi*&h8X&6?Lpzq}L%7;46>v}1j8cTcHz8Xw9G@y;nzcD{HBx|4dQ$KPWrl0wL7<|HZF!%{3<F@~-e+q8#lt=$PX(O4xw$9pNOO%R`!ac4EUlP+F4(llw{6AgX*rjxjdD6#r#B`mQ5KZUFp=X=LTHeVi5F-9pB%9GorDWM-w(-NU-Gx#|fdR_N7jCg@H4%f=%8kdwOD1<cFEV-Cb8>4CLas`nTfLMv2u^WabQj1r#kAF2_<S`p91~@Upt74!gfNV*KF90msX#+ci-(B$~2c!{#1T=-I1jOKx2OqV(b7`e&wkXbWf=0yhjYv{ZtvvTfQG_mldjOy&i;bu5fyK&<55gW6O-yFoE3?V4F-v=ESoGWU`qcy7CtTQw00dBRNfIR&;u9`yjc7t0ESiYk%0Vl@MKx-tP0wUAHe04Mz8AElB_WUox94^x{MvO1m{Oea0usE1=4Psdj+DjNtP9E*KGKBI(d`awiHegQ)ZL|MR>H6aDP%ZAcVlmP69L_?DfY{z7uJXxQok*JIBN?~w|HlL2YnIp&9;s4<91vpyL1vaBUg4!M2*~Wp*@}cExzn#lRw2K0^>4@@LsTL+NP&;MaiGTGLS8Tgy9e3kTM8Vs+I*hPtWfq95>qg`K*G<88}9ka({l34=D3Hr*q}#l*5-PKQIbJTtvat%8B5bNl$`}a=)6?@FZ_Q4?t|TLlD_qJYw%^s_ECUbY#huSSKha{~}FPE{Uxt5&~cjmP9K3-vYj#SJRsAvQTwPp(yD<Xsn6C>+L@>Iydi@noU#>BC&*=pxD@<PCIP-`4Jux-E=nW*oG>QCNeVE=iM?-t70=QEhpxQKfu{{d_7MqSW2QP)v#heR_2LXBdj8kgW~#b#li}C=(#Z+M&o&+%)_r!Pn;;VZ#q(cJj5&=4b*2x&zXOi$du)8@lSXeq~fdTI+oTRfIk-lTf8Gg+mB?}I*Bn^4;t;QdcWqd-*~l$=?npGq`HPM0CYR8Z@1sgl*$zlsaQ6S@fpe0*3>z$V=nykNvdkA#a0C_-r51eOwlij3@;fQ#S}cr&|!@f`==M%cc}y30K{ubOqpkc6Q~9HL+YuRK%wnvZg@0Ya*2o0kPPf0X!24&=&~Y@gJ4dek7yi<wDWdK_WS4>#P&p$<wKu*`U**OW<QM&+%tt}Z2*<lLcuE|T^G2+IWQiu_5$~H*xj;1NlBNUd0fSyl?cz+;V3=bBq^`6EJ+r_HA4#mO16c}GXIXj$Z|5MgbIY5jNk<dSzejV<+^f(&u(6rVC9ANE2Q$0QoA{By#3#}`xl3(9_J?{$>i$tHF7bWEb_Bfw*Jp@N5pc>oEQsp{IaEZse{g?eLYe68s&E2`??iVw1={Xt6|Q1-pnNAp>Ta5UvG|gD&A8{xm97kvV;JvA<7F=LdjOV<c^<e2{+x3phieX&=k4K5vx0<N^%mExpJA4DnUZS@D#PU8`i6waBVzY9x~z}Op;!k$_{bO#}J87#BOX?244(+5GKT$r3i?ehihU8MNq=)6>uRg?_@q!7VTE}5K3g(&xs43x2FTo-h~dK(;XB6%sCPBY>fLM&Ebxw`ct^xJVT5T(3Uf4YF4sC1_HXNOcA-jnpAObo05f`p1b|`S9z`ABZLk9tB^FDwq_trhs1P)I}Vw5la!8un6BtyO%)Bim|^Dtm&81lb~2^j4|tjAADdS4fLTveD^k!6QYj}XE``RSjENDY4=b3RS29V_zAQYDVa+Z%3A@Rfk@|!)$Y0F9+H8TPD}-kk_M$@Em8d~OU^L0rRIbIweT|wdW_}0$il%pbnj7ROLO@3{1FqP9=+$iln#MdiVEvYn2vVZK)nB^F89t%^oLsi<2r<~)&na!)<XVt(0ADMg3X5MKpt2ESe!g`e-SR*T30wl{C5JX0ZYyTKXdHBjrheI75YK#UMeQM#sccuDwEv-rr+Abf9YHP?FTohjB5*WF3Xlw?uK28ikf0nKNeX@-rhF~s!osGE_LYnQ9HdjLxaEm;5=r*>IA4!H%6ydLmlprz-FWCOLbx_`9Yr+~(tlmUPs2m!O7m%{hv8bc@ZPLO3<&1P=bz8$BiG1g133Pa808=!g;3{2AMEZNCs%MTKzABynti#ES{kra)BkzrWa6N8zssSzGx8K+4BYuLTb!a*GFtZtRocUKoW@t;wC5&82}prbV?E;Gdb<!T8sEep=o!U7tiH<XmHuW#T0J31mavDYwXb>9(S-Hhc7b6k_ftKt_ArGk^%3T-EBdk6B<e~I<!XIb0(J)<uIfpuoKH?m2dh;VH7oifrBl<8iYKX-tsNvSl<BAUw?tO@E|>`Zmgw%oIGh%-&EWVTeNkheNB_O!nWw8GQ@{)yD@9F8ybztVC>isW?Xy790yI1Y0GWpKH8CK(Zh9!aKc6nCG+WK$_XRWB<XNA3GK|jq?^nblU2+)votYF&>m6<Aw9l5a)4EZ)-pB9*wm!hURDevE1rB6IL*RQ{QSb4Mjr|3O=qDm?e2PFnDDvKVV19Qww>qI(ZSM5Y29=UWcv`{$AOFRo(^(^YnISI#S5n?=5D!x*M@vRH)MBIZF>hn%Dw9P4MFo`jjm#zkM}|mypzbfj_+p&26x~a0sG9$B%>_N6vQY!oPMj#Vg9v;J8o_PAe|)})*8*bF$wbm><Yo1iIILlGrnE$t0zH)Y>V?08Abj>qeh{9h$9R?8dOe%MwT`^&BNKNt!1dk4pL-f{?>WW|49-DM(~II{4Sh+xr@RGm`U0WAGC=7|<ay2V7lBqoAOMB}z<s&@^%OSL6ErshvtTQPR`<c-$MRn!Dwupweu*Y1xf;64KSovTWH6&&?VBK)1W=Ine00k(G$^z{VcbrS>ix%l=8br=<)Y}Dlnb3$lVtrH!w*O2GCC>}4H;OGO|$+O$L_Gl;IkmZAF31LZ6O{S;L-6Zx}-{(NWS5sSQ{}L{Es^wj7OOsRdoU@8Jv8p_gAMFo_X0>(X+^|#jGyhV`bwZ=d!Vy-fnnT5aI9rj~EO#-CjE5KkrTL9XI1f&yaiHH_^Sl^u`sXg^vO*GDuBWw@pKq-GPf-&{(HcovAGiMRmH&k)pBBqi46?o?eSjZ7qw-AYLO=8UGqnA|*^vUj|zX6%TqpD)&zxkmM<WQ}lQ(Bf59hI{Xq2VUORV9MMCz4_4s&sKJAm59-0IEFt)?Q}1n-{vPEYpM^!}S49X0#5SwCBD!K=f!M1=Cx=G+8#K57#B=}`!OCUK0Xv66nJdh1IjLycc`q)@l&)I+9a-6eg_u>s6f|Fjys11dViZwnPo<{wF(tt%h44RN<vCzog-ly+2`dv*#p$e-0>eW-p#bli>+4W8Z9Ra2+EE?X2h_9x2p#uQgSl~gWF_!?bUkjF-n>GVf`Q`O@yCH0j$WDX2PRrgq`xbrFiVjZLi^Mc@tSiSnLW<^$E(43d38y*Q>KY^*@Gl&XV2fZ^z?bzu6@78PgZq}X3bne04(T|d1yIpk0>-;sW`#$c95_ARzl73%6`oP?d+IUPI(;6H+YF#{Owg?xEN6S)Uf&W&G?DlJ;Wdlhm#^q8d?dwm`=P*@~z`0p^E3)QH1D`l7p_PugD}yC;AbH5;n!(nOX*k!qx+EBgsa#gpr^wl6PE{`!vH*#*sD_=E`iRMlYC#&OxvXBGA)OW43EiK%DUvusE&WYAn~mV_U8jAbiYS86<BoEb_7P>bvMbH-+#lp)(h|m<4<4h24iKD?_t-vT5L&%}uyPKdH&o?g&T61@Ud0!17srkrCYS3@KD7O$qC)yxg1Pzs6=RGnH^V?L8m8m_@z;9)YaEydbI4ouYmNv%nc<*S6x^8gkeH|6vmYG`W)LR7b<DqC|GUy&Nv&>nZp6r%Qy8{9UytC0Ht~O?hJ1ip4LL99XGkkt!vgYy0+|i7!eqZ4eQ1HQ0>c7kACB@XW%~Ic)f-)w_#snKW^!NZi((5KRt~>tqlebz>ak+f2VsH}}-+Zk!$U<(dA3r8*RyjR@E4!c63ivW{y^V<9>f>w*f!z>p5dam@K@2U$i{Jvx_Wn(_hl5uaG}<8&dFM!Wdi`}=Rlu)VG43|eJOcjX}^TB5k@Ivon)9hSogW*JyE2?#5s7!(7458EUYp_x<|xX8f{v4EiJfC_hoEA5xH)at=p1Bs@hY=PJ6J@X6K&M!>NqPSg<v>k|9bxOuUp|rT$Y<Q-<)cN~MlPb=3a0F=*XfmtxPz&x0U|!xfA6auqOB};wx9Aq3e8A(Kw&n}JGDdrmEVo(Xqd=2_<1&1ykl}R3^G<cihg*RO_cE!xBy@efY8*f}0W*rw%XN__``dfiK+|DJzd#uOP^kr8Y-rR^I_SC1lCm;C^p*R1#N<K^V+UULCU`X})Adisu+fj5+Qknz*GMp-7!{x@%z9_pM6q&VY|j4cA1{+8o_~%_^mgU0a~AggFli-N*7tr8BA^ctn}IL(0RuHGbRliHz1;IHSkFpW@bQaooXrvJs3I7c(>@weYSVS|<!zz5bVgS<QWvDSC6Pkb09T&C+ZdMxh%+N38_+--S^tzbBlS~f4a>qaH;M0A?-3x*z#8i?*Y;{#wg`ZlTw<0&sbygv_dAKJ0HJEIIq83msv{XS60c)nGLE%3f%mZD+f7nU4LyJ1A%&_%Wcpfm#V#a;Fvq6H7Xwf;YNh!)&x8<z?P-%U+9>j&{nB<J*EUxwGeWMiAXWuwO%XI$D%6X~F!<YyIyCbv9Rkhoj{F%PfEN#8s)W#)7>o53_Qj)=VM#l`z`eko>`7?yGzRmGk#Xu%BiR;!HOPh@YX(odBG#O3h)E&E)0=nOtS}Qk;*HkaFG%Wxwg72pYaOk5>CFP0sknN35V;Q{FzkDOOIR)G5Xy;{r-A=q9G)~4C(N1<Cc+F2&XE4gNbIlP#n<J>%N3I))?#9=<ge4=){s+1wQ_Y<XVH8qsYI1KnQvpujkOE1z%*S~rK3sO{ZqS*)2k@ac#85Wg0`tH?x-Go0a<F*!xueYcK*L=|30X)<5C>qql_M);-&4>JO*}4k{Vm`>a}}2`rbi1#DRbx40VF^$AzyADb{#-0tQ!|iRh;opdBp8$ZdL1N_@XfQyj$j&m!+g1fNk?gsqg5-Z>s^js3EHZMGM3%0y<#J((YS6&3K1Ta(&rL^xi(y4S@Z@Ei1zaXssDs?$9o9pLr0>Z)a|Qn13t+Xa*uM$?PNszl^G7mXSWa?1p^3o!!p+7eCV;i?JcFLL37V7i{YIJ#Fag}#T<H!&emk}&;fYL9$hsWjQwQSdwqy!IVZeIA`YqD6(+E+3k5D@~Jo0ZH=tND#7E^0Ih(a1})!_}u7@Zo@kKCM>L#$1L~^*SKL=!1h_d<iYG}t=GXQB9(3iX!*7CS9Fx_+0t1#ScjRMd4(`78-PbgJ>`g9RRVlO*o2c=3y#I={LYcJTsF0kPC$%NIPWb=Q?QswhNDs(3K%(RC~in7F<gJ5lxPnu-~u1^{S(s(|D)BrsmPiwLx(TszB$%48<y`jyepz00Ea~Q!WPj5eFX{9YMl6kRt~2Th+~DoEFf-?A+zFNau%_^P8+}07Ay<a($}Zux1LHv;R5-1r4g6PIsXSgv^%PW2lTn+`SX)(NClU8{M<$}fhtP45Ibg>4~|Xwxn)X*2VfbRgz;Y}FQG2@zXGelvsFpYap<9$2_8!zA+Tm1eI}(>qVo~xEd*Q}>Il=A;Q089f#RaexGNQrKC?8%;CzQ~ZqIXg;T3%Pv97FPaQkQ2>zSay*%Q}0Lv=AK>C$GW<%l7*BG!mX0LfgL9m{4FNU;N6K@|@`U#X;#O2!pFM6;OXYQt;x1|AX!D&bX--@hNw=4!PfFW<J3|LMy&xkN5uL+>o|nF!F{qnT|_A-~$c{49tG_77)y91<!G1zuxS({=Jb=@^1|vjL3*_H{I^TsaE;J$WZhtP)$<Pz#OXb<aoehpu?^v*;zPl^lWp@M)&%3eNFJ&)>`QaKJj#rcHG1-Y(fT8Y8aI^5BeM<LG$w;j3VnRID)cfZ_i)TZe0OfU!8(t9ECzli3xQcX#b;0z`tYA1~7pV%OvP1B@_rL>rcU9gyHUfiEAFXo&-DU5;a!YvZEYH24R6$!~=4zAsVP>kd!~11~Zi7+n5Z-9VU3xJexi$V3NX^Y~3*i|H5yW4#M}7@3nf56I3J(Rav@0`QNgeC8ZRGLIAji5D^;iilsCzV=)t-Qyo<PEL9bo2VmaNKI2!oXS*?M+~X3J*#))E8C`E%&b;yi>Nf|js_u9cDnqRtWO7j!#JNXz{p2Gy6gmOP*CWMlgElObMogWBQ^F2qST2r&vnrpM~}T%9yn7V@hd4glQlu<BlmxObyFN9WcPlS!0@GpFB3;v6ZU*(^57wM?0du?YW}#C_YM?e;w|Fo$9K4+R{ofdlP$iOA1e?iGgLByhAf_hQD#U}MwQFaQ)WM4<i6r&wf)?BxW6=sn_33@X)UoNNX?48Zj7r}*3Lf&A6%Psi#sQH1+;lj36mX-B~Fi0iqLJ%)khUsD8Ly2<v99)JBZWMHj@LfNit}(+BR1mRGF$t9e`axNyqc@&c`YDlw(Si9NP)fk%$mxu3e0YF7*L1vd|$(_jcL&<p^V^`fLz$Pa8#V(m!4=(+(Lyr0T(W45oB$`AqCDmmz2rI$8GFHZr2$7@`3QUfajQ<wT0kq}JZOWKy(O33-PFanHW@-*8e0BYm?|K=oBpK6C|01Sm*UF%tf8jQYe6b~8MkY#?gQ*baSHX<gI<cbVeA*Mrz;MVVo@HD-hoA+&8$;sRx|aZLQTlQ7^5iaH?j(LwzL^QCCnXV2lQ2Bsf~e_snUd?^UEbzBhSZJC)iG$61nP6DNgt}7YaZhl}BzU&)C=*yPKYTJ}0G~^*E<A48x2e#zBhR-&nyz?i3j&K`nsb(l4*`mIYA4R<yGs+B!3I$wBucrsF57$bhPa-mgae^=?+FI5Jl2pM=R_sO|MzRYch31pdiKb9#%}IIQ_M^m?vtv1<P2qM13%;3S!xW$E<v$2gApyfqX;0-rOH!h;?7O4Xhe~ANzy8UfJhT?dqLhTtcMx;vvB?#CW+I7w$_T*AE)I^+;PiTj0-C;|0W2>A^DT$MTab$Sk~|hw@%t^AX8&*1?5{beyofOB1sio^(7CEFlzetZ|C7Zo<J5HtnK5i~{leHT;NI~ZSWlV~jj1T1sF<&yLn)E`UFC+<d<KNIBR1rA3}f=3oxSp>CV?4yeidigP=Wn>W1LY`A1(5xaf^)@>Q?|>4}wKDN#V`xZ%)<0Ms;4K8l4KC(UAzCgJs^?%AiH5st&FeLv|FefQ<$t!sFnQRnU6DZx7v{49N9!g3<qL>}$vvDEbjxt9ZUjn<dFgGz}(FcW?_4Ypycmfw3n<<X^DJF6_^f^RRrf!BlEt#UJi7(<vl&1S5V-c_%VUVHb#n7u3<1b!qCL!pF#tG1m1v)H_%Lw>kL?6JGcu6kRr?4!B&V#Wu))O#A}w<T`D+ok-?w3=mh91T$gj1vOQ@DiJy(fnksFhv)--W$&0Z9sS4+M-to>_wsV#1Mg!g>i^3rL@gq&6Up2~5l*8xUm!<3;y)IVtZhD<|Gyo%nUlyzFA-&^{Kz0Sj5$iAq35-lHw=LbI0>Mw^9T3&2$4N>8?LBAQS@t@2`scVvAEBDywu)B9*_>*&u^g2FGRRwIAQHQ^k;gBtGG{FFFV>6co3eL=zMefIT}oEigDqPw2Dxc_~4`BUn6+&eue?aKB%^#nWg>~bz|t^2tx~xu@VHZdj?l$XKkSO)hJIyP`POV#F)((W4WGbU8o;!w31$NxoVx0ZUBTD+~JNy*LF2s!qQ&SmvE56<cXDBiK=5)0IYS&k-XJL06<D;13>q3;Q2(g>~0GD0T37u6Zn%^+vueOj42ZKtIRKO3(jB>BzP8>T1#y~xnAwamkO1(U0`Z_qk2I_2r9TPns}NzqJ~SOH*q6nR=djse>yWP{n^LmQ^WVq0SoV7woPS{-wKD(&<d;cCt#q3C%(LaI2mF+ID0T;R97amz;Pb$Ao7BKP?lCqX2O8KJhci+<6Mz6ksy%R1~WVFg+5Fsf(;exf})-oTe3^_y!;1n4_Ww$yQE}W_7oh-KT1kB7EAm6!F$BF(IKU^Z$tJ$wfjE)N4j6|w6l$p<U!S({Bm)rV;u&Bm=x5^;VPL{OVko!{PI;pt_>V-?k2^e73JE+3GFq2aLp9Vkm!%{TfN+D0c^ttPNPLOUU)}GF|`ZdaoZBt1>Hb^?IHdNkj?o&{Ade2Y;*Q}`6)vAq)i|V2`ud_0wI+k`?xIHIU9M{gpVUUSV?0UMq4-*1@N=XGx;9@4<dHtN5VG2PsqKcYT$&#00k5dKgZ{#KbH3zZM$<EY7f-daO2r9D8X0<U1ewERa0DHu__m37|BzuAlw>}AQ6nb-VC7zVV|Nz;>qrjan)3AV#}Iace|Iszbr<9V&9aNK0aX9^O?AYaP}c^(%S=wYMm3FyyK!16A3v*gR5l14U?C(^e2t4p|nP!uzk$(AFyMq4y#K#_w1o%Fck9rGbtu>!>D$uXo#PPe_BA9YE%-Dq=2ni8GwMou6O+SVCGK%Y_eF0UbS3t9@f}~tCJ85iERNAMi<%w)!8IbQrgM^<q@VpUK(&<427deg$kigLOkpvkId_Z3<#<b94Pg1t~}%X{PEs9WM$COGgmyeGnxtdgT2}h5Ck0Fxya39k`_ku=4Xc4fGUXX#(CYLR}#<nKhUx`i>1|QR>vR+5!k<aX|A48tdRDYUvM1Hvofz#00bdpe2PFf9j%#OXs@$BrdPvmxCdS-%esf=|EOMVIg?3VDDn>M7yh`r`h>^rG2;g8Z4F<210h&5O>vXXX2+bJ0vJcP=m_esJRtdpf!K)%nD@{0PV<PhAyr(?Hx8h-p`L4~t+qmCeQ=Exm(;U1ogyK@ldal<44(3NfCqLiedAwWCL6IgX${3l2{QjpKNki;<q!d<1~vj<ky1~O740rq!njRTH_jDaf{Zv8x>#yBO`8x<lz~{=d9$0hBu}pN_!>O}dVQkXcPw#U(-NF~4RLHNL|Z6lT=n(hel7_{T>r)ipqq|M)^3y<aIF!9!~1C1X9li??~0ZuwRzc>^G-3w8Nd}5n1hfxRXz0NEw>j0eQ#fC3xk5CNCFPP48!8wXc|V=jwhuFIbKQaNPl@!Jajf(%r;L>65>A&k8Yoa5<)Bkro$lQ_u`Znk6!q;4#)uejh$0e!BbLC4^yA((hf7FAkH~=Rd4SB$Da<B*3-{QvCDz}yOIis?<Z9fjmHv0O4v&hv!j^3gP4_0+*ECI3=t_3oG+BtHh7h{jZu&PWuJORS)R@FDT_gvotun!ROL_s?|mXm{8XSI_WfH`MVj^j<^f2IChO*>Ub&I98+VRV+ER!O>z7q%+!kzbRO?%h@(>C=ckA8|1K4=I{>Sp7U-wY(!;#5hEcl+w5+$Fj`h%^`+5RqI&B5b0j>7SR3aPJ`(|ql@`x>~5iq6)7-MQGfY}oE;Ut~qC1Iy`JB(2-?aLD;vLJY-Y5$7CkRV5;fwjmCM>i-<y9Oy^xfQ%LS+?mCZ*^bD0f+l62bEeTQFTqq)UwNpUCVie8{{Py{_l(%taj&N{+}=V@q<n_b6M#3*w!Vvvm5K4P`LAsR4n!r}cuU5H9@VuyQeqa2Ae^j={W#Zd<WzyPFnd~2noof_XmN5i2Xt=5tMc>I2&piTc<fR=w2!j-y89!6$$?1m_-&Wm%Ii+OJ)-=eRHOqmY-;L_q>$mBpa|#ou?<74{L0v-ZE`lKs^H(3!Y;~m_f$B4F&mEOJ8GEDwI8d*K52L;Y@-HF5FjT~q90l$3UUsCXnF2gqpVo`n7iiB0=NbGtHM3=Q$xv$AX6a>$AY$XO9U+0>-cSM)>lvj@w>>F<*TX|B46-fd^L5<^3oKQzLQud(cDx<@5JnkUqm1p8=T~Mt*UmH?6s!;9peo#J0uM+ImK5{>%6G)GWF&Z2++WumDIX);akJo3s96`ZGVP0!~`$E@EAzBnSf|Yfi1g-8VOofLL+y1SJWoD^)NpbzpIoE7jq{>AYd&CH}2JB?d?-{4(J(yBC_7AbRa_+g;mfayyctoziP6-NUPZ(HNo-!9+Qb6_@`4EPCWmxDa$B&R3u`tnn1Dl#-BQ!Ks;P|5fYNn%Z^0HY|;z>Gak*b2LwZlO=x~D3Y6O=gW$Jg`J}<dSjnQIt8L^<0YJISEML7z>9iYckm>WlWiEY$d%G6Dr4$e~@NnNt*W|-_wNiE$?r_nT9tz;K-^a)636t!!Da4})2La%EXkx5nh4!wHl9zI9r{^nTHCqnGQMw!<EP*!}AHu8lLJY+g-t6+gPY~dfBT1`(f(eh48!MVGV2^|q$Oxs`jrcW2`NnpJ{>2!&4i$wO6l+l?I(d7b1#05O9D*g4^6tnVH|JJsj*>L!QSy#~F0xEla}_mO{PvxHfqty3a5gmiH`@t5YTie)WshO+=)#8VMlA+n9-uIL>dc!=+QMh1(I(G~<gN{EE^f&aH4(OTb1h*fG&X_Lgd`NQ0$*@U%L<XUw*1!=OQ{c*mjIjS4@ecP##zy`F7DJje0YZBO0o;JSW0s)_H-}mN@1jMp<&#eZuKp~UVU(Z_IpR>j#<xWsOY*YB*%Yna`iQCaG1<cX%DtGkuhVFGa^20g7c_1(p!6u8-~7phFwm;G70vwLbYlqdK!U`^^U}?T7(TEVjn>|c=1ZocrH34yvzl4^M)cmm8LAt`@T*Y+{?(#L2X-0C?^6mX-7c{L%}^kc-?iIcKTopKEycZuORnRG_m<`ThBh|rCf;|3$25i?7H+T*@m?=!T1U(?$8xCXqbMFon*+A?$w?ue4guQpUxEmz>v!RX7XHNXx~XzN%_=8I4<4jHfa>ozePJw?AN4%QUsZnh+YfelW%wXa!up>4)NaL&u){X$6XRb^$Og~nw#b^jXclQf(f<xQoEw4UV6lAIn`a#u#04R1BV}i2*^sVweU9tSyygTA?6ON!)FlVSpSsFOjNBtIF`GAvxlKAJm21FFjhpOajfBGFxcSnzcJwlSi{#!%1>>e^SKX!is8(C%8h5`76R7Qt_{gD{)mg$I_(NoTA%;T>_W=~=&CuY^Wsen;ggD@q(igpMbWQ$CA&0Zj}aVW+amC+r%(2PC}Lf{7NwK4U|5u$WN2J79c7AjLS@lnRD#KnuG$h2sc?S7Xz1G+y0x;pH(x(VkjtnMcGLCyd<(VCAh}_R-)DNu>N`0Wt7vq8_;ZsOT_DB{k?F6wF+lk`OIIE~R9ZsKmFwC;f#9<UW3o_&yfkZ_3%KhO=&Z{eCiosaJ_Fi`9x|M4;mXVL+>@q27!z2F@`8w6@x>A8pqTCV`>pa4JXr?lz)uzCQV=@_NIcT{6Vy@bZ+%!ZKjSHTqm7Obyc+P_eum=5X}qhyRD7UxTGnJadtN1wXH9cpn7BE4)?TLe?0c&NXKoXaD{p970LxUrfDtMMJ>-%|1*Bb;g{lP9^<{4>KLxW%p9uwwE^+(?o>2yKc2o<wlpCqtfrzZcH8^82PP$ck3+8%(nr}*P5MmKCLsXI?BEi~2Yj)iTIuNuq-_{hyIL%BM>P#VN^t$Qc#%C-VP~=APH%Yu2pV5{!V2RUn5mK&{1rb;BkKOI=3Edv0C{ZFTpS3LIpQDSwugmYp@p5==S(?Q8K27m^&uZ8xNh#O|_#=*Op67M^XJJ{l#zq^R6)U57{NCQ^K1dBHy20uYPm~9BEF8(!>;CFP&svrEcISl0QBzB$(RS^QPM%NYZp%%7u7|u9(2=HV4@rwuP<IylPedW1{~+d#aehhw1Pluh%y+UdRZy%>Sni)VG{GG~A>i1x0I0?J+=0&^cejGoGTX$|u{BmX4tFKBi0P7)y6*xIe-_nOpnNF)LJVliRHJUvHUwC}dI3io#)3466GZ6Qq+5<<p#azSQ1zi<gp`oAwn(mpEttZ~@BqTGEF9>bV#B3Iv3kE*VV|`lRJ*18Ms&ztZ7OmAD7Jv;Y?94IsN{&SkrgEbGx6z(K^XW)0#i8B$~!O#bkWBogw)E55|(4hN!M!~XVSTA0#G9rW@#1Df9c<D>cXq4yd<GKddzTCW7xLnI^v1Hp+3esPl_I(i&H*B6mFCF8x%(qj9egsUWw9A4nL%M{{`5dWrItEj@o1ozJqS|KQ@W5Ao%ua!*eFL3TfynEybcDaT)VB7!A@Sd-KtDM`5q#8Y~fbJB6y+6sb9HN?$B0B+s169Z+a)z+6|*QYIplvjM6Wxte;{XMG0p^7&GS1lTc$wKdq3=k5I!rs&Hyh8gE{Fr`ytFsK*yOvxw_ATqBL*Xc-;-nxB;Vnat&8C=L<ArUmTI!#|{*feb(8gVoqPbNz>mnYLdUWvxy<+upYzI?^T<v@SycF!K&A&b=knJMQuReWAS{Xe%%v0=!|=WQ#+n9CT=Z!<qy&Fa>AaJ-cr&v6)go+TqOZhFKpJ`zRj-KPgT0l;90i-iGc*xFR9P@)<dB=nYo0cmC4SKgh!S}AqfO=Pur5#ZeO9E8l5LH)x>O3sp%BL4#k!<g7huE)Bh8k75fCkqd+rYO$L5yBi%xLyjkmf)$o#!!#4LXoZ7-~x=-T}MHw9)#(d^-alKugmC~+FUtwwcJOUy}4GcD<b4Fz&<VxvMk{3O}&&JLlQl}O3=iQc>7S`BYT9GM-a1Ift*Q<|G(IS*<{O*`ea)qttQ(%KH=y<J>Gc$yLG{3KOMe!v|~jV048!TB{19xt$eTWZ4WDl-dqVEVi;u7e_*nyPf>(yCK49`$Q;eR;R@tL633;2V4IQiX(m<$*K4<q@x`X9T&}Qwko;@EM>p$cuC8&LNB$RxlNy<|Dx@GCG_1##i{*}4Pk0dGqR;5ueM#o2(hS74#D>{o>G-(CuzMU{4g#2vg65OmvZH6MKQx_Ap--k3SCB}E1r9?f7`5dvu*M4ZW)F3RGIS{8>Wk)Q<01-wguxE>hVcTIK?la;3gpZf!s!_NCYNsJYo@JUztVtis{Q_xu-dV&YVgS68*tzA#`;DELT;*5ldRTlQnG9Yk_E2JBT<EG;5rOg?5l6Ua}D9X{2YRk&4+{?Dw|pnblQ=q{L!)qxNvUttwPj&5@#CYAbn*+#u^t`Uc??5AT-h$<RibOWEJlqSnr(JMskO`lemuLl>eg&gD_WGlj1FBZy;CiybTbQ^v1Yvj600q*{78^cnGwl>L8KV-J@qqbBpOJo4edtnjN}8NOgDaloYa;k`bMcK9c5t>oBQ|IgQ>`@xi!WW>HVy&5m1bN%XDUwD+K!Dqx>t-DhojE6wk}&)%Z`_N8eGl~|!-jbmge(tYw<q9|M#$+OqK0w~-74)osA6yg7)({!wL|B4Hk4dqpPuzV0VO-RqoR79m~sm!sko_+r&xAl$Pz}P}1+i*p!EP;)pygZm`#IuWJ)TO5u{V*bM7vW!+J)qshuH!&N%6;#3yrtpBefX1DI&Bk?_6njEe*V=Ma7fuQoF1o78Hr1+Gxl(3bIMrUd{ZiBG)QY|zzay`g29qh3<NTeSWhnC>BP?h0`DcGl!7NHI&WB@4gw&MqC7xiPXGbpRx8I6w-Mx=N{fBw`?j6uGou{+G_5b74r)v;Sr`!j_i$bFi~!qDpjiuAylhI#;zG$t-r%aa3Ify|XRN4=J~jE);%)V=l|zgPtNVaiaihW^!@i4g?$Kde{GmF4{4}2G!;U(7TwkhrR(&wAMHcCgv|vUI>Q9iba&;CHa4`NtwEPX%9%{#603qAFO@8c7+NOjdG9KoW1)PR>N6KtFMvejGFY)2CZcMEB2yp(nk9>5=diB<rF5v(i1=n12PV`*Xj+hdh6-QM|n=%Vb$k#g2taS}c<G9PbbYMzKeF?I=T&Qe-uop^DM`M@r?}|hSy<-$@K1C{F8tt`8cK#YR#OJXAtN&U_eadZPgjYp#lE&BjTCW!58!MvG=){Pg*W08CJIG2Gb#hC3kF8MbkQkY?Q%7yzM%B{^*SRW7DAS5)t*;!K#@#UD0#XR<%{Z86o$0`XG6tjfu!1=cb71jc9k^~c#;hZK`Jl(li#mA{xvLO+zq=DS2kODug41X4^psLmC8AMfm^^P^7kw%UfU2)NVsnH~Q<}>AX1Z@um8c@(f^HVkmKDPUom?M&KPv_m^>w1u1jWaC+%C(>AvC^>PBJ4`_H%e-$m@W`jJloO(kLlu_lMd{cjdZ6c^3lo=`HJR2d&x>x=GxeYFT``Ev<NT$MXGIP)>Hq0CD<3_sMS5OFsX^#^*2siUOw>{UIe+n6WP#^t2X^HR#f8j5B3Tz+iBrGzOE=Xty#)|D#X~2Eja>sr?&ZWb*1Ipc|sG9CUU?C8c{DLxhQ<%rOZ%O)s6?f0b$M)(?qN&HcoDcBWdKb{fQr-3~Zp@cvaZRPOfmh2lk7GhKTpp=?WR{CBK0nR5wLbwn+iY(rz^mYNNEY3I&MZQ?e8@~?X`EO+LkH9%djoXnOw*lDZcs&s;l@r42YlF|lmoQN`C!NdzN-dp*R%M}faoA$<Fs$-aNcER2zO4Dq?RRrR?o3*r)H_DZ79B^<joXfz8CD!a3ycCfA1)EE@dt(z!B~4cH)W#t#l4Gw$+}g+U3g8~#&7fP*`m?+%BU5(G2i2+y+Tr3OS(mM*M;8s@enfr>a1m}C$J_w{y^yAe+Vuvxb3KX<K#E3*2wVUL|KA5g$5_9!VIPz;X;PMt_5*o!qsa7E!vxyw=crNbt=8^@pZ;+xyOxvT4N?BKIHQG$lM9Nezsv|`_CXM4C<P2mMfo|3szTHH!eB>aalvq;spX3TsGY%!?IRBRT9;o0fnQK}R_jjROGZZqII<YGULRU9BLWpq`(Z$uVOsePFZ%(BA^wJ=TVvLD0UWjAkh0W2=}vJiYPHBIO%sngG$l#6EpdVEf{{Rc_@8GU4o^nR3P+|UB|>2@X?4(3g|#5e8%!|HmZTdL$(j&0CSE|%|Du2^J$4o@%bn~gL?z}$^bZUfs{m-CI9d$7%n_FDCODJQE<wkVrzh}WR0@})``OfwMg6c9U69J5SG2bt_e3XU!;EbwXMSXeC_S6jFfanO#%=7b9M!FUyQ>8y#43o4>L*-~ZpPRq5k2=~&4ww1_2<{HA^`%%L5^Li!;Bv)<e#EE-S8>ks#VfjK=>7(kA%%DK`lt(#)?=3Kyd?(pmeYl`s8Me41fIAJ0XY}m$fp{fN;2hs*43zL!9~F4K#<3a{~JbsM_gh1yZjYP}Me(ekh_1Qp<hH32FjNY9Z|0M5YSD4Id>s$oyh&ikO6Q8)0kur$Sae$e{;dD~m98oKmj!Z#<FJBFnS&DQSUAxFVe)I@%->W<SJ`9OQa+l=-_#Q)=uYAq;@QvTGRLY#lO{z(Ac~jg@-va<2b~@<*}}55AS$!I=S^=loy{(fLQD*lw}uinZ*6AXf~N=V3lc?3O@#W+H!rD`(HwB01)tVvXwTJ-}4Z3z?>s;uz#6YOw+eFwM(h%~8_>#+f!w9HZ%Ko;)nd1!cz57-i)K8y_7srrcN`lPH#=z5NNY;SYL81}UJ%zv$aQY;jeP;a_?Nomp(uJRObqi4$!v$zcp{<v0(Ds|%mr&+@A70}1K<!c#FbkX$;@TX7SMaz0wj&cIkaOS)_&Cwf@ne|;u9<YhX(&*SOCW@@&=lIwLLn`HkDH4C%jYP=vNs>%;fRFN1>@r@Q%jO0Wl1UsOY^;O8CDMATcH`GS#P|i*4Ka+EryO%$SM8pt;{T{%#yh}E~FqTEXLxI5Jz0L~X!y8!QCumOgW9%7ZLdGi*u_-K0-=GNeF?qZ=OZO0770G@6mOtqL0bBtDg=MxcPqNqs9Q%&wG1?6c6+@GNUU&6mZbmEzxL|pap?0o%J84DRE9%X$dmk%x48m#c^0xdu#JM>X!`Ezgl9Xu)9)4R?`!v9oyo{6IWp?1P&b!2P7B`S@)ELNfT^3DcfyAOHu5`#wKtx1o?nfjEsZ?|q@D)|V98YnA%@05fhEX~buItB>{Guc&LBy1w;&CWlPmPv@;9{FqhYsH#w->Ouz!bpC)nTtgu2p8k<shTsvmKxec^w0sN_!uU9vbfwt4xvLY%0cFV6;ZyQvFlW=`2h&J?11X(%h*dZKN)~8OyrQ%O0zO!uQ-N<5fR~GAj;yOFiT(eiS|9JdSVEGSn4x_m#2EF^JOhoXAcA80$*_la-$ym(bIxS&kP=;&xiN+-sb&j?IR*#w(4rcJigKj+c=rY6P>%gv&v>6fQJQ1};H!y_?hYZ@Y3hP!Dv939uqbOA_$D^2+VnH?EP+W?>OX6sD8IY+gl@<oTC=>_%K3-mJCfHzCOQm?jBq!`y2SJ|x?~(70uy#q*`?tnxg)qQwT|3Ia?`0#64=Ahph=^XHp&Rh0^rFm-hMYwdx;6+8BQ-#UX72g8^$Jk#tk64%a%@3U7(@1?*dg>)PS3wwUWiEtv*zz2W7+Nft13QCjJjNA>J`<OKtHMVy`n7QIB@^b9Cmg&ZXvs{1drvyzK8#8@qoZ#Tq2jn)Q=y}L=&}m9VmSr!?nyi;r3_hJF=fP1^*a`Lp%>)#RQ*DHA)Kh_)?ARO3kq&ooiXUrijR1+;jQU?Qgp=M+o0_oOg9}$48Iwo6qzi~$z?iQyK&ts;$pC=wvLBPMwOFE(^#21K?0RBBfmUD{oh}sD!}natB;j*pT?|aY95juUqa@PaLYNh2=1~Q2oc1KN!Cp)_#04);R7gf|a7vxHCU7F<W@_bH1}<lsff)&2!)HOZqfih|JRehXCr|Dqd_aW>#4l=vMhNwuRvIN8eJ8CUSxG2bl=|J*iYXA<$PW%1a&X_D4@wlO6Xi6cSZl-TTQ&L0*m9m-tnjg#aogp~CnNk-D>s!UcFj%*aH?Obe$F`)1LL(9AW+d<2xM=&ozoeO;~A@A>CB~9W~hzMBa3*+Nf{aT14@Qqapijxev<t4(*aiGx1#79=;!QA@Uw3&L&|4rJKdlK!a?OZG#JOkhEz+)Z}Dkm2L+1V1fM(2^G|f^aBNLpE!ssU-qv=e68n_)gH5iYuHCLZ?lol-Tg<0Tq`%kTmul^SNFfKklahdg37dput}7^~D*kGzORs0rJ|@%TFy7}0R*Pqc$80ek#i6N+Bb}HgU^+BLrZea|Nv;IBjiW(Vo=y<dRe#Cc=B-epXBe*kwu*Tu?~G!&E9R_N#b%=R;P4Eg9w>{IU)MiU9JlsPKv9UN9VPpynVXCeTxc*Q`j@LiEW-WKMRoHrkkd3f7grvixaI<X5nN_V|Bf)aIucJ&NqeYMelXh2AZ+(#5iAxo{pwH&*Yw34OI&CNFyGEYf6>rm;Ffc<@Yev=Luj44?JkZe!=Tyu>nCRj-X^MEAjrCS1WhsHNY*mO97q{BXvlnWcx-9J7b7qNV^z3m(S8dx0(`SXsE*ZkdrM$Ssiyr&3}zt*<iLtv`6<>W;4Z!Ofs|<Osz8|U@{uW_<X(k`B;@1X75PX{{YUwHV7rY+?G2GKbvHWJBD<|iV{Q066i}8btwkbbOb}X3VB(kvawivMMO)?g)>iKaUb)uziX!Re><r+_<VwyRTq=`#HR0&7v(?zOL<i6#bvCdALQ!Bk3@1O!8S8`8SM7)y@Gx-{>lHklDfL27i16@zkbxde$r4t0T^OywP1A~lUF?Rc>p>P(lx2@Tt@1j}{3IrAK69;QPbV>Ns{Blwgt@1LbZ@~gnhJGrQqe*b`>&ycl|B1sIG3Sya*53~pLJr#&wzBJ-#OKW1qhyQS@jFwE5%pmw_UiOp(B<U+E{h3@KDCJqU1Ip+=l?wcy<U(5)qORvc3HjFsPE_v2IN&Q19fAvoo5HGny<*Q4am^DHN(?i*LD2p_riOQ9n9di!ii~=gZHC{k<&;gVvz)hgyZHVpaqp!Q(-=VOS)mM^VnqT6kDzxlMmYt(Pn#arZ;gls!Rb62iwes#-^(ve-{~R(<pI8Eq(J&@xSZDkQ}~_;X*jsFg2MNA^mh98t2K%njC;e>yWQib23({Zv*xpVt)ovR+%nP}a373EXxg7=eKt^+i3TE;GOqC5Tr2ZD#HJmhC3B@=C)WAXeHgA&R=7Nt7I5UVx>biV8VnTp^pNLT11j)bOXnAsYk1ps#RNtH2uwa5|vmd(L$$gxBtKI&0eFMPM(Yd|7NFC&(Gczou~&?O(7bu(_^-Co^{Q6y7BHV*Mt3`%Td9b0X4PwHYUth<`;;R>~16tSNKwJI<Tw3NQMjiYB0iL^Mc?c&p!T*x$N+j8)%nr{NF<lc9YyEXW5cN(W9`wjZ+qo563dyPv0G#xHKDsj=JnTI4o7u@djA={hSvPW_~0`7gudTqV+%FG<#)osCWVP6ntQVZEibISp-*<^UO!k;d253^VDJxoA9l6=W)?)dlICP%CV7rp!edKz1(BG}}-AYXGig|9_nZQ`VS#5|my?TmJYb^L@Ah9)FD>`rDzKW*pZ_7`YRty5V;WPDU#$un!e3wBxmAg=8ksTXc6+6&UQrlJSi2<8Vmn$c=|m2RFz_`@BH6xe`nV<m^a-ypFnkZY^if7~Hi<M~3&Z1%U1JP?y>rlOXWW<cIV&T8OFW&^J3etOO*I)-*in1_pN^KMcS%v9oX<Cq7|uOHxzV-B$~>dm)7kFs{S1u{}&|3Jy1A(L&XEVmuy$h`P$-WCJY?#V=I+N@d1GXiO+m;0i-`1?RtP|JvDBo51UzW$s+mz|wcd5T%r#CM9fZD0U-#CavWu&PGZG5-9w2>yMAl-YuVSU&_A;-8gC7>)UriQb)nk?@geVpdcFMxV(pOt}qMWU&l7=xBbqFVFW9UB!;qFHZh9LyW$wM5iboJ(4`rc1yfG>Iwni8i^pJ_?tGR!QBZ?_6V+a4f{%h3{ApB50bqTwg7pPiML5}8Q8;R3Ck(R-<zr;6rPmIBkIQ5SszXzOqyi^t1ZvaO`>$W{319$422RIF?_2-#<+lCNah>hK5u@BR?>JUqUS+!PCqNztJ1hX<m!pe^fCb7!5}TH||E%pqh=tujxj1c8w-gv4s9bM8xDML_7>xAEPr>^-z1q620hZ^c%pioC!EcTqcD~s{Q-BxYH?F$nK~L;y<;$_AO9~#_a9AKq&6<`86w)5!F)-sLUew<bHD+lGfcJOpIiWjsFL%N7o?4ku#DHSZLaML@my`W#Weo({7kd$7geuKRjj7!M6acTJQ`W@X5GIcPu)@sCLk6DEE=uKp&=(xQB^kQU<U2e_<Ih1Gq!;uTg;I+~=j*<RAxQYqy=W&FhF~}G(FZKzcy-z;fa3)oa8-cU>q9t*7smx(sYd{Gm^0P=&|&^=Xm3D(U~s!W%^dLaCs$?msubDi!=o0>{>@=pU08RX#mB1(&`_l+>h$k=FYqo+>JyOBNsCZ2t|7KSANn>Qb{mvkS63-e6}eso)g`${E<Re!Yf9EGLi40DluH>q*qkZ4x+Gs~sj2y)!}2&qcy-w2D#4@{VAEPQD6sEikQbw7Bvz{}ND)u>@<pTwykw5*v9K3aU}V7V?H4i6_&@Ryk?3*Pr2Uy1gChYp9s==T$^dc9+7;4l&2WeOjFOI=@>RccUyPHHq+esrC=9z*?NfmitJa>do{EAfLl)2+Z4qdA2WuPLyOY6w$^`Y3F^nx=qv7>9429rpZg4<~y_{_Xig0B|OQ065bHMBH3cMEZR(yk@Aq6uzM}>73;fQ0tM*aV)yW8*o?|9$$H3hwRi&QI~x?%nA1Lf-=Nu-oAiB!4St;f*5@p8NzodvH{Wdu(IUj!nfQU-%(q)o~nz;KC4%us@cona`@kTIZ;7YNkqV4V!(zz7V6=Y^i0JF=t6ER)`}IM8{?5BsEBIbMG1%b1P6$4&J@O==|3l0-=oe}5lVVt-1VPKpQ!VyEv*LHcMdRXDZR>xLI9EYB-M4NJb6^SG+#rsuWWON!_J%EnV?06gw=&Trj%#q>9i^XB`@H!#7z<i6W;ZaMsOUPLM@F$eB0O_#@*>+0rSf`SgioMP<X-HW~JT!sWjNbp(X`_}Wk{(Aku!wxcL1T{3kb7jT4{LH!M_wLMpW=z(TODRq6F-etA<bU#d(&jcHV!+4Fcw;lhncHQ&ARg$Dft8SPJ1~clZA-;aw-US58qJI3zsuUm%t=wx_GWo3Lo$A)jQ#dbefe|M`Z{TjY(-@-UgV$AZdZ|4>hb@rdaLC#FxO!S9<mp>d(n(TB*pRre{>uV&+dI9?mg0CtK8-~_GlS(YL-WGjyTyNHJz8uq)AK@H%;1?jZ&Z(cY7>-vUI`pqMuIgr>Se9tv(ui1s&WcElj``vNPaBiG2!vRyyl(KYqIwz2QqM)Es5CQkT_dQ<*=bO)tG19{tg_ynH*od9#|QyNs`W7Aq7`kpKcIPM8o0IRK=956(v80g_^cNCCN(;;}m<)lgqOm9>Y>d|32G3P)c@bE^f}3u@rdfeJxje!;z<u2$|l&U@~==g>A2RrtS?LSK!%HFDM{l$k^73+8lQwYKdyYt*u2$@)&7Z)AoW<R^ND<P$$^g})aA8Z;*M!1e33Fq4?cOpu@lhJWRp?pDiY@<m=;yJ?cF)sW#kI939~<^~yau5aa99H~XggOHhLS>|0v+nj5MdcO5FIs>}3`suScuW320+QxPu0Y>qCtOV6H*Y8|o&cECE<-5#TXQUSH@A+=!uqCy~9_K1apCz-4S$@50t7ktDF=K-nh^X40fZgmWNpHw&1!sNlR#`eV*Br!2D@%r2usv0nYOA!B){<oww9UlO3fa}W()@N82nt*XryS78?^koH@3eJo|4S+<1LVqb?`mIe^f7z*=Iqkr=}25ZTaVZ8@7?MdS|6)ECC^kurw@mi!b3C$h-j{hHOo#o5_vEe`N-p$y+<Mn1VIo4O{Q()p!sr`M2rRVgkLG-q45j>QH^5&t<23}cM~HhJ=Jkg=Mxz{{8F;qbrerjDRn|gDZg@dqEbLq$3xB!hK>}p!v@3y5F*?_(lS&4A$=oxvyc-Rj}jc-Gv^zHQb-TGL5CXhPR}#CP1161r{`%4?SNw#ev$<Vx=M<nmV;sn1UpcvoZbxzNpNqhC5nKFDXO~dQRyRNxKKI);qSgf+qnY-L=h%TF+}CJP^Ya>ntav=3SwYmDrIL*<r-FJ)!Q<%FdO@7*LZ{Z-mJ!qnaOcaF$1E9Ec29<ozkIkqlRyX*0GP_I$?^luCiEm1I4vtw5Y`D0>y&SuN_$VU1F;rQ+xGX>5c6=Z|1I!GSl8J|HpgS&RJfyv#UQjj6bf&#r3<~eH4F~rWO#jm9E~je?Mow;`g{Z@iunkTcp=&@1)(-)^fhquN!;xayXn??fvW%n)&IOC7sRO)tegwd(nXhE<2Yc7H>YD_%|C3$9qgcVfb<BS37O3-PHHx%P0M6t>vfpm(p|EEjH&YHLaKP)3>_XvhLcbOIH_5lk&R^mA9LFg?eZ*IdiJNuSefbuk)rjO4K7eoJYfc-aEg$;N>SLZeE@)v$p6?v&r~+oO>3Nc@MAZ>K@J)u-=W$So_tbw%SYdt&Fo|mblb*iQHfy7u|it!!uUvF4JlLHy+1+RQ<1E(H(Na01?g#FL4tZ-*B|nG<$@jIgzpC>oxBUwe-$g_itFJP=IzD34^I}2UfWc^N)L$X(3T3G%`_K(x=2pwlWzp3_}V((6&tyq)82va=RFfJmn?2X`8T3BDtw<6Z~mGw_x8EKk*}tFf96b6NK}w&dYX@G|#%n&?xLY#(0x5&%dm2dAV?4dD=~Z?V?@&I|;%;-zA4saiQLH6&gtNdw0iGe#NJS!VT@icUg+c-S@1A29Cg<@y4mN(_CK`xEC5Y!i4#yuwUg{uH^xDhehL*l24Mxa~$W&wd}Ul$Z_eo?4$$>FL*whw2r$v{@+?_2J_Wf{<m7^+hy6DpSJTut3UR*tLi>l=0ND*|6pyqo+V-5S=0P575hVxlwwaZX4vIPwwy?kxVNZT+|yP}dO49Uumwe$%%AVz7FC=E5`E6DW1Bo6NehuA38V7Fp<RBfzA+~d?bz5LO@k|qbB@KveLCB6;zfFNl&?^Qyx?m|WpKwmw%}?tY3-eIbwN4mVna{nJ?o)I>u4F73O(*9f6mjf9=b^G8)=&*nqXVhFk%K@552LP-&9RV%-UW4GJjw?U3(KdeU25+!M!$2Fw$6}Lg0gaSB{v-CkO&{Qixt8x>cmW{M3AJzD~Ozi7q;(vd~JJAS+R+RMW%Grju0KoAk;?GS;KDn_pKyZT&iNhb^6z^S>(=EDK3Mm?V*O@L`2X%3L@pO{u58tdQ%c6N0uG$3-MDQ5s4Np}MKv&iC%Jji5jw@}ZUXG*P_s-5al+iWT#t!X?N@CP@3n1i3gr8fO&eh(~^p&WZrg03w1NwqvtKD^yL)Qey@Q8W^zwjZAb7f*wrRK!XRc5;#y`ApiqnLNFtn7yvU?_6Q0U9*f7bVs<<MJUgnVgIQr53vX6!>`>}byJ((r6PGOs#{>!xJb!aeWJIto&s;Z1Nea%!Q*cPO3zbD~@J=bW=wj@sNU~HX0Tjxy&n#S;l_}140dDOR+MGZ^azKf_U939(KR<<upJzA441dO!dfrp4t*usTr(LBP<ENqU13Sjr|GSrIC#$KO82f97A%bWDd%+MXU<a9f3R7zJ(kAn(HTpTP@!)ueKUPTctw-h{+-AC{;INgoZm5%F7V5dAkKMH8#g;>In%}D}he~B!p;9Rc5lf(#IDMxs$8pT8%FFTYtoF)Rwq?$(UuGPhTBFgLtMQ;RpCws}EcBBQ`;>g6I;QEtm^>4-K|5rAVOS!>lk#{l>{c-(63r4;Dm9io;pZbt1IhapQ#+MKomLX5ly>TbsZvWNb1X;GVGqrDO?SJG?D^|&swQtXo7A^4hi;W`zFWyaBEA?mW_*M0l-?&MA1+0eYLZA8Fl5j$mc`QYY*KopS1x3rYFzcOTH4;*<*F0RP*6G>fJp-SHwwehBDoVVVR%6WC?Gk(4J!HQ0~V{*@@L5`%lzdlm<)wmg(|(WY{l!`rqTVSrM&jXGRl1-hao~6St5NW9CEOrqXtR?0tsNuPqtlzHYR#f=BG|ieJk1LN_9-x2?VjN+B<~uar}II96=D=Fu_z*_MD?snLd{#KY6%MzOqAbgP{C~o{2jJ<b^`{C*_{PDrS;nxJg{2G~2KH!<|SvFWcv-T}qzqZ^OTKd>fyCugug*>5y2VQg~M<8zvcp*<5G}cQ{ElG!!sYqXZH%XrV?A9mLS#haxgCB6EUOQVNOt)$)W=%lg?Lr{m}%+)wS4r=+;bNgdw_Be$b=XuC*Jg&3%`PfSisq-cIB2~TaA;`zdq4hj`I?UU%(sWVBulDN!jD>QLBb?D9dvQsF)c})zX8}w17TzWcYC&XpSQB<~yYbnu2@s!9B2+dFy@Y*W7qXL>FD_Mpr%`hBKOkBiX-rg(EPVM#RF3DsNOn^D1;Lgw#<Dt&ou`|BdqjzphsF6NW%8Mpiu*y-c8daaGa8V<Tm%J^Q&duR`P`gQ1*sXwNUu$1Jog~pV{`Pj-($;09cH;R7ts>9voV3`is9`B?Ew;OH-jppaKesxoCek)cx4<iV0k;!f_ZDAt)yA}Hll0QnE${7aKRb)Zp-SKa8ZWZ57wJtE#(QeD4o<@)ixZtF8wIo)Lmv5ZDZ7;|=az@*yN9JZCPJQ+5{r~K`>iLH2;8mL7VDKDU>?+2uh#c=*LEk?a(A|>$78EAZ~yPTr4DENZoS)KZYyoLk|=2$N=x36q#HUP<2&^~M_+pubE-=M#bn}f6-G+cW|1QYO6P8rKe_j2w~xK9(2era8Jlxn*`DQcwR6jwi=X2$K7BXjyyl!ga0Z7oYrSEz^Z&#y?`-*{9oONfG=Q91K&0ozwYSJ^rEja#6qP=<VFb~Np82X=F?{6tceqyX0&W?*!5{B(Icsh*DO|M3F15gl5(6|7g$Yi~JZhKg{jcM#+}O!pKUaK*5*TC3@y+(JG)ekSy=<|Vhlg97tt8lnLsI8^#+H-st&{>r5zZ!~FoAJIG$#<qvvxUWC;8l2jwE}2dFj9PK7V&+T(hos+IlH*8Q-5Z3tC8K65`n@5sR`|EY{!0ELK<lW(z81ZmWZyeIyl<zUv8|To}r!`%^ugQd$^V<bOtcPN_BFYegcO`MgxV!QLq;jC#I9cg6rARl=CN=+gGi{5qD+y<M7~@4*Vg!DBLcN7F!b+$ERsNu|DfNuSclOP%dFf>%@uu^q3@hKU>p=-|Md2+)BsNp)lc%sD`Y89);i$dtqeD@5{mq$%sTm>$zNdP(av*WGc)7>P<P1j^LvjYe6AXS7{tT#{zUm}y?TV4Ym(pasjcA@dlSr?$(b;mLs1HYju!E|vozOQAMr44U}a`<s|$x}+-vOYy2ZCArbFkEvqr?Ru%)<zB(m8#Vn*N<G@$m%dU*+qkm1t{wCrBTr0H+QrUoo2JfJ7j}c*>OM7>$z;J|uCx{AzF~4vC=cdyF&opePn)#zal^rljaCc{Eo={kDbKR`!7jQ-qZHCe_0#OM-i!0Rn#=y;_67-)O}l6#uC6?{6o;(t<G07pwJE+xiaEB4#Tv~}o=P5%tEOvzE2UM(<XH+T^BPJ4sf0Y6)SP6a^f3_B_Qs~^l0upvaNIl8A~^^ubwm#p3}68un2iAXXK%5JV5Ej&Uc#xxN?45aJT3%+CJl@jVuKx|Z17Vu(HDYxo3<-(Q6mL{3S!8S2jI@&L`L}0z??=1SqRiYjrPk#BL|ad#^_NBrIb|T=%{fdV+xBabd6jt60GB8+5j;oaGSu=2-2|w1b52xO-GT78{_CCN3QbtXi_JnXP78{9?xhrNjw;Av^VIgk^3YGg+@fBlxd`?S6`gLdkkSV^F%UNL}r>yV>3E;yq{GF5<)1ISeG?(9n!YC;8kaXAoo|(`V-fm8?4;b{6=p^@W>iwBX73+sr-nZx;9T0_UY{M2#5XUqF?{3<D!sQ>V&f+K^B)Nl$nUaT-LhobBsos%S0S;*$wi6@!TaN2!On<0hDgvoRCb(NVXlMe4<xtCILn#M7^8x7k7V$uwsE}Hi<|^gF@tb{C70-LA_1wsK#FFp~;%hXl%VZg5q_<3O2wP;RYIFU?GGPv}=WtoRrQ=;Kaj7IWM7y7pZM`F(i&v=ptY9bhP_zqBaDgg&|RtrcX6W`tegHKMoQ@2_nbO(veyWxjQyp^R{g!IQpTBJhuupj1_+N%5GMuQbBF2sJuEmKX2xX<usLsSuD4-tQ@nrxL+N`UvMvKKtW*`O;@*FeW@CiJnnzpzB)<e+O^c2<~mir*v0aOMAAvV-#jA-4KU|ioLX?bpUD*mS7!#Jf+I2w9LQ{?xpFI)|1u;)2kAH46WC2j(VFa@4|&F^%s=7|E%+mTL~6O!iPmj(+E}MtJA2Zc)Ho2*X9KaWx4NBl^3}<AxTUtem09-HKQ>v{kIM06-d3zpX3lbG*weYLMsJP&LZL*+JT!>FQX5V;D&?N~mismn$^3S>+UogcADGZ_stL-&6^;+Zg-&62KmKXvR5;E+0kWy6bT|4fqX8g*0Fyuf7#fgBMDmbKB9i6d2Q&i<(T5PEqzEOFiD-_(Fw!8Si~<8AFat2a004R%Z%=9bxIUU>pmgbV9Mj@pc-S&gi;TA-IS;wAKJ;9evsXytL*wK>e*rOdU!GKa)4Qdt2SxOyV5Ox+dz>W=L51Wa#^E2sgY#K<FAx)NP<?kHAZx^<MFKmoecvFG(x<gR4KM99m}fw@G(vmgn48`5-{>U8?nnxfS1V3Z3ngc;BijiDjti~1s3DmyoLhX$RzRmLKO7;_A#veIHnamAsM{SAy@rzsWpn@9`!TN$ULc9-WZq)P{3cWAJEh53zd4Da)ShPcF#MMmH`cX)@;KXFg`Y^mpNu>(@c!<p27^o`k68k<n&e?s7*SS~<L%X3f*V4l@K3(v{e*ViAP9NOM;vbrTK26%V>87qT3ae(7~5xoXvwk=?vq9YPm9aq^HQ?=QLyD3DT4DuEz}eunm`_+4GJKD43{+gITH9_A1hw8=GC3!V8J8c%GZf^^F9S@(?%k||JU&`hJUuB(k}5$@0pA}AV%(hU@SI)WkYowTNU`Ka|b8($PH#<0JFXsW0%FZtbk(l-5igQHAt){(&Z|ix1grYSEG<^0pJg^!4qT!6dR9ue9P_jBlohJUp8v@U;c4Uq8%G(E2bo-6&`$?63V=p=k+o3_k;3G9SKdv^Eg(MB;1M=rjYneMq@OEsAfMVBIa?4hq=W*X)lkDxV$Xg4_G!#b_Qn8B`p9h2$O?c{%6ejE!c9PvN<G$A)3i)@>$hqn#<r~TOv{DBe9B@NmA(=*C)Fadot2P^FbVHwZH+up@m(1m0Y;%VIav?lo!c27egC7dwVSokYRrO#*e$ajuqur+`8|Td-$LY>y7rgKWymCrm0riUSF)M%E$eg5S{snl93l5uq*(yN#O4>5pQ{C3u!9M9!bA;Bisw2T7FP?H-`3P(fIgw=2H}Zs+;W6mt=2k$SDH6I#$1FNw+lWHB^uZV7_YI(>hNWW%!aeq=_;b)?C$g=hFT-v??vw`F}i5JOgcA`eK(UQ4qVECdH|ZC|yJC8#i*CzwtgCm34PD_$lhwf&?aag)o@lBK|9KPl0+rrr+A#?+4B}qD=dj5dvkQ-V((94VW?;L?``3BXr$(#l}NRLx;hmm691Oom}JQ?X<iO?1l~?F2@NegN7{WgbfB}8#&{%p&u?FyXd@7uSAO+fiV~>I8riWNmsXpP#o*+ct24bmcxMaN$R(IR>YbYK(YWPgU)HS97M)Sv$FmQry=~GM&S()24VW&uqzTwS+&A+Z$=Llu|Y^2fjx2|DJBjq-~dzN-&3Frd0B(XkZ<L&3^`1s3-#|Y3roit^69qN!y=>vghLyETx2fh*JYX-iis~%olpP9XdT%UMyCEuuc{9ieV0|XNY_Q0OC{Y0_kv;Zk%*JcE0lB4g4&7^N3r8Z0pJjXWH3hcyZylAf5^MLFmO&hPgO@h)QUxV<&P}9@gYQh*Furs7T%v`ee)od#QEYWdbgbt1sUKbeyfUtHY^MQIY11^{Xy<O11hzu7xnzze_f4?hO;?9xa(Mh6~6Ofu=c$X_SC%aJ26!>Zva(voUXb)?CQhTPlwA9yVDBPSMAxNMtdn|g9;FJLQFbndM#J3_d?_9HOak=W~Nb8v4l>%{7D`VHACKK)Ebd<G{Svtb1bs4HEoaDEiw(unXy*#neRqroZeVcO}Lvl2!mY5S3jlzx;Ew>$roAiFtJ>(<&zwhu#><9DU(3}%Tb*SYosf*>~Oi{*r_Agp&z_FF#~1(((a^5k1tmIKuov+!ec-k^?hdkwhES^^?bWuv5+Y^tXO1%Z)$~psVZt80mu5pnlKmjt~y?aVE1y-VzKdr1#<mz@7i=LT&s)RJ~0k_Mjd}4J{W|3NXrO}F$P%P8+h_6QNu?-I~rYuj_GwiSu-|(n^x_@gX0IahnKzFc694(yrr|tHs`dg0aXVQ1|W_;6Y3oEE(L3ZLc^9(^b=fqrHd~}-f*8CN0yeh{9n6H)k}C6edZrlAlI!IEq8_-xTJ|PFu~t#kA1G&&x@x9>YBaTq91(DSio*f-sYm8ks%m`gwJRb{JYzp7)ECs%``gaE!NlOCi=&)<|O_8`UDo*j2b{Sh$+VBdb}3XaOzr*R3+6KY<IL089k4jLu|(&atF)()|VMgW|9?iCm~0-jf-?BdfR-v00q4!q8q?cg%*#5S&SR5horC08?3kR7`vd~`+MvM`g<5R1wSO9@x_X`%ksw!ma45w6~=08uGQu8fB%EEts%@<>sT1(x_y>B0KdP(I4})O(D0Q<AV6FjSLIexeLn0h?dv9|&tV>pxtNzNS;C84N4*DXaZepp`5k~!v@+-bW<@_GAp#ZQ%m-l?_FC5c!!?Q80y~M!L2N9(m)#H5aZki*<vw2BMU5{SmxO=0cvGVwjMy*k{oQud{tkTU@$!l5TW$5+CUZKg+l9>F#k0dIffrnXK?yHN>Tlo@P@JhX0VLCd5^6ehJ5_XxzZ0c>pnrwjQQ?~1S2c3R6+(U|Fht|yO+jG2>5(`B`+wqC;zDMW=1H6~gKs>I$dzT>`Y)qagYBLyNxwYCNofdsD7T+;v#D4qu~;@)EGEfgNK|D;jmMpr2bB{iMgM&*K(&7=BQQU6ry7zHq4same#NfTY+nF@HIOgxz*Z^gEgBBylo{?=>E^{dJkjxq6i(8h<NsAOPJz!a1Q!$0RBAcF3xrXdb374rA5htxIC7>qX`OonhiFT5o5>jcZ<BypbCQ2)^?ng6Kldr(hgOb!s&fZ2I7GQ!jcI-`8L$(-N%pGQ!&%Dn<yQBH!!nXv+hsn%yG5+enHWW&!=eI-)@>fIuib`h&=MI*+zw)iGra4;f-wguCYQ(Fr$GLs%w7UrU|#O}zbJgHj2-KAR_clphFJ9rFzDLh4o6CCe8y^-^o++35Ar50$f>GU_Kd`!sYk?NY;RnFSp{en^YMUui6GZ*l-vR)K064vy^4aW)6=!7R)1bI!6a%_zSSqdK}^`&JOUD`ART>a^}n)eo=2C-;m%*c&*S<=n-&uos-E85=`w=<etL0GsY?lTAU7C3S&?y_4--FfPmDas#HO=QO#JWX>&w?slm|}VwCZvCZ4P{R*s<;+F4r?*gvLep!_|3rPqtVIhB}5YM8b5>?<wNNzLc}LH=*OZ&`N#f`@75!;cybkZZDc+jCP{pWM<_F2v_y}Bn-2U@zl)cYHMk~pX%BwS31$-h3XV5p#|=rW8w5V4MASl@x%?$6=n_w#!B2nq_+e!TIwx8VC_SV?(7q_EZcyT+llfxl#b58m@}SE4>b0IADN^>mE+|zO4hrkWP<s2lWqrbm~a=*hM;vA9qbV9sYZ;D*yl{KDz(3S2pkU0HuWctH+@yK;-Zne<sV=cI+Cc&@FFtKtS(#ywHs(0RyU|t8~Ynq?LS>&(5g=XaMl3aLa>||4Hc&;obYVi6xU%+2<7NaxYNsaa^vBU-blu2HJua3Ey0yX!|^_7JBPGH*=oHY*K6Lmf0|)k&WIwhTpf*39?+;O)y2TZ#YY(Q9}2ueHlqXTL`Lw+DN}t(fs<?shi6v>iZS{I`?IZBkC%=jdc2MK3!(!wG>ba&ig~yk1)nrrdwS7B>;!ilAY<olT3<O>j)VIZ)T)mQcmUcUr_XJb2oo-FDRSyf-n7?y^H;2^-#d_X)F9ivWp6WlL~1%D&+XONm<)B)DLehlfULm{{8C!YXGz!{voqEx*4eNpFUd)1vi92{FG+#1;{qO6LAE1mb_OPL3$`qj2=8GfU6E`7t)Ber*0qV9*v)VyaIFfs8l(<OS2U3AOBuy=HhKbQvglrrrAJ5ACd}MuB61KO;6^sh-H$O!qCW&dL~S!yj*Xj>9Gh9dn8p#HAFvw;xEw^Wf%ou}aNGa6le2~TNH=JWTiHOllg-y<H?3`>km~v@f|v?b0-=Ie_`}pujrgRUo=@bU0Tn;KQJ2;!4W+|xB__@gS&^*&gUAP*gV`3U%yacXP{E`b=AXn>53TV4#IHmS6*0H)XzOe7W8Xx^6q-Ak&iSS!yQi|bO{)7*y~IX5tCP;M%Fp15onBIjT)>X!VnAsi5h&fd94+leZ)1*547~xROLM%zTP=I#tL8+2x?}TraKq@mbnWe(n66_|N4c8jN4=$^UQ(1%`zK1B-d;OX4hipl1yATzxKY|wb9?_2|4@d5t?NNqobSx?_cmo6^&C0ohou#!O&X28cBmh0shxhQ<Y+<aRbys*kYBz_m1p)P`OBDZciu6VDF|XM1Aoh4GUx4QrmjP@`6ndRn=EZ@e!!)}0v)1$eBR7);-!b|rP{)>lX@lEfVZ|C#6XCScS+UfP)hQnN!#c@C@09Jd)dT8#m(H7MC7<i3sRoNM+wM}(1}Wc{J69~PJM6>@5LWOZ8}-u?j$0y)I1&A-1`U*JB31qHNrZkG2Nz=Gu$gVHOnh`q>4kwsLLihM5p=fgaa0If_Tuugkr`Q%UPn!wW<%+GwWCy6;KlLhK^?SZCW4aj<Vu9e%*cCB{#o(MD`SWF1g}qi&#1y$;Adsz%Cc0D*=2t7wH-|_n}96?}}-$?@=4o9wSBNhj|phM$N;7@Bga@KCCnJ7JHW;z#5$QOEAg++PwqXCpwuOI)PUdL~<tOJT<Le*GbbaL6zMK*J<~kiZ+0G+Epl%u*fa^c0zNgy3TZY3NBVjHa@RAj!g}V6x(N}>(<=k1!k0(R?MHeSDTnYb2N{UqV7sr02h)d`p1Cl1h{qeBQpCO%o@pU=xFwSH{-VH;h=zZa-!pKGP_bB-*&tl^3DAmpJe*uojo+M6DsM&!g&hrM_26tJf@Q7TxftQ3UC!oDdboMi+Aj=2OmCzZ6W<+PvMM5;Ck#-E3zh<D>4{nU<O-TAJ?(nq#w2Kq?}$F9DG*U#m4j<?CXg|Ojm$$BAC0^LbVJgQ^JKTgFn{8%S`I+q6*IbOgz-lKdiqGf3@34-&+e^>&0tFqc4Zr{!}y0B>MHME~Wf}{OQnjwj*6BXHt+fm^JF4vAy<3y1J|YTB~oJSP5uzJFt==8yfD)=};H`L=BmcP)Oe406@v26uA}>y3JQWr~r<siUU1`UmCS0)e~7qK`4+nzRKxEJJI8}1_zjbsSqGfrrI?1WVuqp#2b6VF@4*F0Zk-Xb}kSH2gn<^!|Z7wJe-&*MJPcSNmznmq9uBFu}DNoCLJG1s{<D!+Dz$7K;A=X1zH^BuC;bB{Z=>C?Je>;+=(j2=}Ucl;+F~kWe@?<gube(43FRH=4`o94HlJ25UEgg9QCk5i3ZSyHk%$~`O0lvtyHw<^Q<i<E9WcV%0<N922klvb}w?UM&_ec^`F4qVQlt{INpRq^UF-kcxAEEh!A`0LC?dQR>x%kW4Hbc5kPTZc<HY9PFD0&Gapu7n^Gs4WRgi!-<uxMn<Pl_-0w_D^5^D>v|{0C5gwwAp2Qw<t^6UU$~a=zKJuUPPR2_=*-mJ9Fu}UdekfnhAWz0tOM?3)J@(7jDzA|pNSCmUOge2>@4k%iz}UqYviNUMXc@w`_;w{v7tX>a_(X(ZeDoF`n9tQku|G+eShV|@oW@niZ&9juO{4x>V6(`!?Kqt6E&i1lCZgLcF>lCRIK$i1XrrZ7{c>0#0M86ExKPNFR?G$5=!@*nx)7y*{r07)LM#R8N+CNnl0fq+(s+PafNb74DF@&-!Fk+oQL_9p%oWOTsqTN6%q{Il+T34XsxV%6R-%-{((O;6r2?|d?z0(8)j*dCKWK~=IetgrYgoy0z>0mZFM|Dix1CWIj6VFPpc5WFD?%(nk}SD|&9W@~8m71BvN=3ywL?EMUBY+w9XDVHO8$~~H#0t5uAEfM)y(OOyWCLsUUHBp>_+O2dgVtNs_xMM(;Ns1w?w7(nHu%gc16v?&cLFNS#768rxO$}X_{8beMik-2U75}EX1~Fo&~)l9?n7hQS$ocK_4_b=n}-&VmWD_h&<wYkx4&c7I3YkgHm^7!n9Qmf~{TdGf{g_uuDh*o=}VVq|95}ndZ~Siq@~5-SnP7h-^T$k5>MPf&4*-43*#fbdO=doPn?C&3f8AiMtCE5T4uqoCE#Ec^!!c_g#><eXW9ehbjP?(cCFZPN#8X(=!<Zw(TMzM_P%0_X*+7-0%B&Z<O?dSw3f<vD)A0XutLoRc9-KG9X3p4I>q^lpEuQH#mMMy{^-Rn?i7wlO^^8&6g4RL{w;fF)?oynRevn=jl^9(-P$~<B17e=`pThH{*3LOMw@5fv)Cm!yJ)L?VGbE?9K3cRU33O<2fEn@*0g-<SCZS<Iwt9LojZzvV;_bZ^N#=5htL(W+2UE9f`-HhDUMkw#oG68gFn=hE!d=N)fI)Enl22E}Vc8l>-lo^y`iwP_s7RA$O3`1cf@3&zlRN*m%7lPj4w$t%EppNl#rs8Z!63O_qOPx;2b=ca)ltZy;mPQy*f2vp^F@QgP9wU9fs?h?k7w2bqgF>VCI-3<|Sr9s~TlCP3*Sy|klTR(j(NCzz$k@}yG$#AaDM_RMp;dW*MpGqcyeRNy(|&xm%|LX9qCu2z%xJ77;*7?iW4N^5eBkTgTs{Xe;sCk#|g<qcfTYZ51k@&Yv3X%g<bmBmcOUlktRb&9w-%AuV;PB3|>D8e;c;J571EaA`7)QVi~%;jvejaUX0fCrj-#&;`KFvogaN$d5_Hri>9(7q9}%wbkj5ZJ0U*IV9d@iI-<e**lYC1!OktDqd~o!|D=FzM85-d6<liFMEq>N7SB^$+u;d4t79k|mV706q^#&|<`1t5}4`m-krnS!X<~unBNUSBucBwzfeMsj3Js`{q21#F;G;>-mfFth)k2^8ljvT78^O>`{`~JtK0{szsCKNVo#EBjVbA6Wfj-Bcj9KY>8RBvWDQPA`pVcJyuM^-AkCn&M5z>E>6cOUh-T`Q}{*wcPX?+u>oFBkW5{xy}q}!<tug|x(S|4x~2Ib!}SxuhTC^-TFlU#mtOr5cBF+6|1cVWl-S4&J^XUg{rJ-vTxZj65)tE-uCkZBE9jT}Yp>E$nc8>6_lu&H|A?6NC!+EE#AG=rv3{yOLDoi$&X!#Fu$O0nHYplhL#ep$inFTMf@>Ios}BrzdWl`axk`Bn{IKVg@_EC9IpgOwDX76+>3w$gl-HAD6&sOS4*wdzH$Ww>3<ng+yqM}|5{zus1<RO!391ehDkF;akTUl_lXz3^VyUqtz&k^^pUe=#XpR9*pW<Uct4CeKFi0Wo)kQVsi0`sS0bUPyCaL5M86B<=m0pfvuo4W`?J%e!K*_2u%Ly^p6-#Ny)Ht<pLSpsJPLP>tJHeE7g5;>YGwcHtS6%6$jh~+2k8y{{k4b$ECyc)ntTF}JkWm2jLTBDI;ZL3PKE&TkX`kq%yIvien?V!@Z4>&?5J(vDU$5QFaX~@|TB)Ig*x+guJRhkykIwlysaTC3_OdwU=z4)OxCJH2^kHSZv@If&DxJh<aEWz!PXncQ;t~|SfC!%QH`$;8TbNV~aE~SD3_R0xj0E--OdEoe!`Z)%bMgC9(&OrA5RZMofM#ot07F8SXQ^6G&u&)5ra?O>$Dj9scL;|30W^*l8+Q<(H%ryz&=MWj2_PwHzP4#B{vR1h<Ur$L_ai;n^2xE>HHkC@F8Qok{5|}?St{X0T3KwbLBLcW%!n>Lq-VT`jin_hOTU5+`?;?=Sz#IHl_O1zp?SoakbDx4s+S!zvc!76MX7)t?hD-l+%uYL=_k+k&5Cj|X3G$#d)_PKg<UjdkeOd+_2bhO_tfEg*fUJN@#J~`iSso#G>;||(0QeSJY~T<vyOYv=m2oFm;O3IgSKq=U(jhg_1mkli^`skR%PIxkOKRalp`3$ZiD;`6-^lyTgp7g%zVUQPhJOnL~}`V9N<X8jbS<Gn316w=L3+wV3u>_OpMJd8fYMZ!x}E<@m63Cu#ilkV|6!}NYy(5SahjD)2P>L^yGsFzzq8V3N>e^JEw+!-vze)$GfJ>E~!v40LWI7yZDlKa4;52q+QADC%Lc@ALxn~et<d8w;kCP;WaOipP3bxt${kDA2Gm-a5mPa0>n0TR@7C2Lw=@1&Lj9#zYmT2^poJljvsqCNf}HEg+NDMw(&_LP%3=!F;n|HX7(P10q2VfMpDoVxR};zg;f*$KS!k|o?Z6sU|}~*2bRYmZkx-G%+e{DX(CJP;m-;^9(geXE7YWs_UOB3og#0~sG9*z%S*#7bR$2Ef_7>j*<U|Up*{#qNh9A;F$`1G%APpbSle*t<)CA#&v3a8PNuUaH3?i$E2dh&Yv;sD%i!!Bwp$4P1EaFhm8Z8ObSWfc5w6oIPtu8crD>(;FJfr{aiw_S5*_SVt5(*6D<~a3V9iVa%Weow1Q<)Ibj^*AveCtMZiDm64j5w+AuYp6PCW9w$qT&gMyO?wNSc;c$0z!1xp?~lB|MrXMU;S376+5yGJW!JPZAzwwEyVmiM&qKu)K?}q(~jJ;yAzLY)?BfyGA}{DmY}_A%{?}OHXdOL(EB&-=y8lU;~6%e2j<6OYyhh(MeaObY!x1SE`|s{nVpS@$$KRoN;w$i#~&_`e~tSeOqY=XL3443Uoqg*CEE$yGymrd<O05X}S<jwqdTrnJ0uFfUjaY`)JT|z3q;FE6A$;v3Jyu<qnH#Ds!Rtb_O_S4CAQtbQ&8J53tx`1-a%f0z56U`sb3}EZm~yC(e-+c-PcqTQrD~l57Kr$JUunM!Ibx=2KeM6CD}KW|Z}F-JP0RKD)*)d{R8&Y2Z3)7(E5{7y`2@+l#yiffcU+w>tKJKpH=_4kKtnG^Hhag_NO_MCA~B>WGlM{qZg`1DY`HH{XQa8wcEh69~%%YDCUv^LSNMb3PddZ`6CjEQ9Z!`?fLnuz31zPwK)2KeN^Ba!M0oPcz+RfmstIR&`NiBG=u_#F`~^G(SpyWJAyxMOEXUlLm&`;fhWP!x;G+8)RzPON-Vo?I&+^m?{!ISJ`wgftcgADVR~pv1SKQe#2bKtj|=?#@Cbgw#}iy61lF>et2kJ=uF6r{rLynK`d_+BVy}H;JX432#Ld1T95)vo-$u>h&lD23JvDU9Ygw{<3VFBd#r0icj#y-$K9EbgG?vi6dUeVqv&|f&2w(2fGP;PY<+=WGvqYNVnu7mInI#ZtiN;GT>hNF$IK(f#*bq4u-QYXyz~c(n%p0<Ny~1XWTY^#D&-N6HCOJ1C;G!$$(o<5>1z94;H_#3P7tT5)?MX$Cg*RaxBe0v<lWY6zf}*8-fLHsJjflc=D#1LyfE{QSXvNa*m`jnYeCmwC=@x$<l0Dgz*nP2yc^d8FOEK*M%F`lP)hQ>DXhJ?fKhb%hqXSg93%icg501faFOi<JzZ`=IOZClAU8Lk>lcLXznCX6et4C0@CIJSdsn{FvF?|a$vxmCq3To?fVz@^@JF{KvpEWfoqS6;mW_$<%{S(0P)aAHWR42Zot;+(%)blKbc<o3DUW@oXAXQ5)aLCoGZgj(2Y!!c=nm|nsg$Zb?IfQ1{2~MbJL9t>FEC|^|NPyuA+8gzjne~A2KG9bT0}#|9#N{>1bQvNmle)V>)UQZT%mTmF_EW&v3J(%Wsh!c{M<6m>Rv~S9H)90AA@0OAn?i8&_GNWJC6V|6qQ#?7UletD7m9$CH=v)jyEWO`iFx$r^+v#nY!9=i|Jw!|DFWeOA>)VFi0Vg6ib!?@?JS0%OXS-g||~%)bcy0+EjhW@*wz#(H8yOi*hC1^*vgJOj`HT;XMcXjBAH!dRV(4CtQ0uAsdu#I|BrWjxNl4-U>X5yF(f(SuF7G=k8@)Mc|M}@Q&4xkK!ZKT9xbB75*{Ny44_(8h1NKA2fOLL&Sni9@q#>2hvgE)ZhwFm`+4cpCfmmjo>^xMr#DAYq2Il=z540mk?s;Y6f!%5Zhl6U|NNj3pM1mSSN69T0%j(1o=`pqP}T)0K-;5CWAFc%V7EG-GbF2D-qRtvrJy92VJ{OdHOVV*jK5jht<X?LSW{6x}WcEoQrt{&GRLXl;M^!c;9I)Mu6kFuq!A&6vcTg?$LxutWFcNe7u@&h8w1-ft6=ISTbxK3N%1jV4~WF`vo5FBhLZRK+rj|tDXqEW8*nw|3*lsDl5rtxg=zP$e<A%*s?(ow-*TiW{^<vnq(90@#E%DKJ6E4?dB<$ke~*vI6QMT0G*ICLAb{}x8a;p7W?ulr!<|G>?&Pv^6);|{q*H0ErV2H@=O-;hI(kP3Ee?5BtPRZ49wVt2e4GwznPgoV8C#&G33brFgOtK-LBy^NUG<iB`dsCg~qt(_UWb+4VYKbFMS$Mnt0tlGuRjRivu9Rhe-}NwM(WUo<znAxS8BPW^BS;|Cur}nKoGd!3#d1`0PlUVGB6}cL({M%$oE-!eb}Q9~71`it?fb4)*r}Z^5MwaS^GG4f8x2W{k*_(Jk5Vt1-1@lY*WH-#f78%CA4<W7}=Q0;MsfttoE{xK1s(H#SCp8$CYS;tl1fp?H-_NC)*`DiO4=um$Qgr0qGY+SrMW_dUEW7{aF&H_u`(>FEO~V%8HnVUx5Ql(A{fC?$v^<!NO)lIig6nEm)V>L(=pzi1N9(0vTfhKm6%&XiMQK^l$&nEas?i&vr3HV-Uu@|)RNm$?W>uz3q<XDi}{{rHgjeKY;c*#KCiV*{H28WMw+H}Be9&Nr=3JI!%?i^sI|)d@2ET(8tF%eiWWrC~^^)XKq$uuphA3!VWQR5T6<y!Y2D#l?`z37ajny<WPPHKtn0dQr}Ff6S2%$)Iz4>?L<aWTZf`i0KZ^mbOI0J*IRDY(TSQzNS@LDV>062$kE3cCMIaWNe9^+IqB~8g8l27#m4JRYwNu_}<0dVHfc>r&A6Wg(rr{fKyzZQTX7z#hWvx8q^G%X5^dO-nyq!1<`XdidI=NuB4<=J#`Wuv=?fY4e9&z+h+TBIHfqydTs<L@GT}7iCY(MB~;FIzivcG*4cs&Fy4Vrx+_-s*b1%VNSL&**3_2CVVhlUphxu+7P>1ItXz|O@`Z?!xweGE5J?5nz2UTj4<AQg<G>G~tMIqZwVQ5ut5#JLr{y@rrFy5R2?u*uSvaM8v_9FE59>9aK<(;{=R*iPH-|*;8uMNPyBZ*iO-Qs$d~UA~+^6~rpW|%K;+$qfCU#|h?AttDGq&V+V*3z+pf10MhFfdVVqc4O>&l)~>O_TDfG940HUuG`-hg_jTM<<lqd{$kDS2`bc;oVi*VJgG7bn!)%JWXQWVoCq1)6-*%wHbMtj;rMMr9^BB2CTM;_DKghJ}Y(X1y-hc$5Sk)FbawemAsoUOY{T#YKfk4YS>~^*jV{09K;qE8Xb6+-UsT18}5?I4TybJ+<LxrZ;~_a63~iX*70h&abw+nlW!^XCTd({5AonHl@3^Fv}mXONn~_=^Cukvog<1x#kg#41o}dwZ#F4+7yY`>yiv`m1?HvjB8*N=ht-tvYtUCwkmXQn7|lU%PTR|4pGpkGynbdyM=rB7Fby=DCkQxI0WD_-r<wL#gtAL7BN`41$`3|+$+wDor=A$cOG2|kIk@2u+(zdKc~i7!X~<`-9SoF))h3zXf3-hg-i{0mu2Nrzl(2+4_mbx=dhHow9kkj0q9T-%X!R6RzyaC18sy}Qn^K?l%<JxRNpS3zz=%`E%Gav__U8v2EVwzqEt>AAJWDUsBlgK#7r=G>mJHpHt8wU45WoO5MSW}`s5X=QwPNSi0dL(oln9%t(3mE4DoU@u!TrKmySGA8tH)TV#_~k-yPJ)2%-m4wLa1kZ0B>7FpRt17wdtL_qh)ERmll_@n(5yIl0r&PE*FJX;iv|7`vOUu_d^<sIO?EprDUYb^seWv0}+SfuGiNE0F8ruk?Dui$6-P^(0p{xF1n`+o9vDtguA0M4kwUkw2=q+nWen8#M06I_uT9lkb&lBW27u=%C&%1?|<4Dg~YH$6Pc4XY*l}HFr#WZWXDjgJP@N#bkRPvi2gUeHdv5DWE8V5`o4>IWKo?YDbPw0M_&?@74j_)!llACp+~dq6CqJJ>^7>z0Nt=w72r|qTy`4GIbG`&V%0XIQDm$SF**F;Gy0yhbX5dJbK($!$?P8H1TSXC4L~>%i5ersOGz(Y_iibR(f(BtGgj;%#QK%=xrxFgdq8Fa~j?*t^>GSAM?gf+G;nKvJ7ClF9@cyv4~Q)fp$bddUE<5F#+GnqqQ{ESl`~g$=$p>(vEzS2$qG%<1vki|G#Sg&i(|j61%e3q1C1PMR6@bFe_~hiXqb5YDfsdfQcbYsr|1{xEtIaUb|R_rt@@WPXBtWAm4VJ3qL3LS$k9}r!vvDay%dVHQE3T^laJ&D0dL(t)5NVO6mG=5%ux_FwOaF)%iZiO%I}uI_If#bY{Cg*va6wR~}oiv4i{^+Blr+0jZ9RlwyYd>o->4XuqHB%ExduG1H==^h$(siW+*lH3~IwAh|e<fm74rHTq@_nKNDOaHP;-cLD`ka`Gb#OwT0aN^#$9Bod*`CV&U=p+%?0g9CcbR^I7hkg3KPqW{KG@G#7f&E^1|OTH5twGI9zZ-QLc(zx6MR=6Os*Q{*yeRcE-yAN8YfJjcnKJGlWnZ|m1K}?eTs*|Q*;`Mr&`4skLsnv`Bkwl{m&KHenEYLFn=oVo`vAoMnl1BUP+Cb(ljF}de4oI+iN=Wg14S*$n#((?ZSDA&)%TnmW%NCRQ4;3slyTr$bwsdDGb5`JVhwm{Yxfrq<lb0pk^A=|qH1RnD=RdziK98BS%*44=Rf_K2StvD9K+~Fuv+H{rW(<nC^wyk<#o*B3FXe2M#^s-UA`x}_V9yqz_<GMq23v?GbGR1Wg*;=tEd}T9w~CfsXIW#XqJFdrNtDgIBUShsc4Zt9lwq~(A>R)UZsl0OPl_H4GUV~`AmlM-N9shNB5HRGMb1)#b>gQZnUy%-#sHY#(dPFaAx9jvM$xRu_i2$G6AG#e)j?=f^?mvBNGnI<;0v8E|3$kMEt`O~Qv~M?AR@EUl|bMNDz6<-fmEuZXbndMB)H~z>MRp6rZCi^n?V$qYn1mExzB0AbWhU5A;(4G2kG%=u2~UGrvI8QYAJtxyJ_Hy+ICTsaEL0)kCWlC7>7FkBt+H8p&9LC_d30jB}unuD0p%Yi_=$dIxVoP2yswFmnBkManWTx&2bl9;7}0-?bAt@HAEin)ot8Ehr4yA^+fvc*2tVZQGSJ@k6=s(P*CITWY@ksCKIJu?WdBkIY^{L{R4@QP|T9{%-hQU$GVJg26iZtfV%q(HbAms@9EAWSEH{UXuRw(X$@m{c`kys!6I3nQ~)T6{F1QYfsSrx4FZ4ie%4M>$*1TQihnadMPBbi5wZeFHI?UP{<I1$Su@r%)ewIDwG*HUpa_azNqET3p1(SFUig=Rs~OGbc8N~`0$0@2GmOFil|)47KkWJU8GXUQiW!wj?X>Q+Xj!+x^+ZgHoYKJPSWD?k^7Ww;r2#T<EKA(`*fm1Y{$@{N2g-TK(FlY*EFWjshb?ltZ_0<pLB1roj^D!zY&ec8^S;G9c*oFD&>Zm`XF0$c{ySELI#0b2p#k=v6doyiYSdc2DiY^o9@QyaoGaA)G>UkYN_Qu<j-~kE@F^H)%{eHt4nm`Xm%<LuWaidd61T^S3sl(?O&*6tL7Mx>uCp<Tf+3ZwPwDuotje(J@~Vevn?}VRD5j_#!#}@;soA@~ss#pD{Xl1ri_8zzuT)NO3vyMej0x4rF<1?;TaAkdqB1JWZ*tcFqGNxoz}x0zn|~Nom_?H2x?f7&I8)TR`0tYFVW@w8bh~h{G7o6f1DjCiEAN+3f0BWCbz<%Yf<}03kQ;{P7y`4rO1XN3whXa*qwQXsR1Mt`0XxC-_K+fi$HrHxAHr*{F`aaR)3)QWx~;Cs$Hz`prfn4I@a+CaFP|co6h~pAsx7lLp{;hZHA4NU#*c}0?ywfaEqbX9mx!&}&Dd!>dl}2D*UfDvKhbmYq7Fde_*QiigmR#^+KXvv?=N;PETihh^(<!$>|x7$?qqm6^+GkW2j)s<Z!%EKGGG+U=3rf5t-{u{^U>8&WXe2QQG5vAO28cQPl=i1762G5>J0Dv@zX0_O3L@RSAllZgMu>dZ~N|`2?v2<{{`3-a2eV{aCkyx1Hl$O#k_sLbzMM5H0D_U1K6DHBTCeTJ#z}NinL?marlZ?*t7~3a=I%vSQ$t`udqP&bhW}ED-q@)sKM`#Lm>tAa4^CC$eLn8d}KSioa?2~TU4@N<6F;+vu9>QnUrmrp?OVJD?7-JT*Ea#6&%L$KTSSo?i-IgDwPb0Fg9trr<9C0;dw^N#!zSJ&!Z5;;lMx_`{X|78V9kHPn;(X9yXI@)<DE06X0JDqa(91CFLJ|k;lMKs&)kG9{CGHm>tefg0Bp15E@+JH)B$5U`%dN!`}n$i+s~%#TVF)z0Fl9$FX~Gk(G-(4$B1=Mnny=jcn0trmI<8_!4-`Fgh0*RE7%bW?ON%1kwssJ#XMDk&?Yh{HZEexQZ6vZ45?2iT=zMY9Vux_n<Z)P~qV&&@dCsw{%vo*TZ0dt{|1Cx-}Q`&cyt-W4M|)*BsywM@;3)<m|Yc#yVkKE>dxgex1EMfTqB2A2D>Pv&uMFpmLqJLsGAq#B7bj{Qzvxw2B^I&uvB^7qRhF9E;F~;Q5+YFpY<tA*CfTu@86mllBgNk+ubwSfFilAgBEYL2L{wkF0(Jy3>N?Rsz66D0AGqAvJ_gVJ+&!W17Ehnx<sN<r>~DgNh`Jxg5J~&Q9Qsk(xSPhq{GOs*kPv<`=4=v%%uQ(c(sUgr4RLS{+CZYbxcQTa!~(NFIq{P1ul1=<1A8ANyuZA<Wp*&J52M!<sA9GEzIqUb$5Q_J2du2&*M|Cz~tziQRmE@^^v3H;g1CZJ{*sco=k_Qp837_7-B^JIG*!$v3p_->IiOyC53@s^4&Z(>t#J0AN~7=}LH+po0pj%uzYCWbRT^L82aX%<dPO;~_egfUM$7ENO*UoZ~X9d}#yZDE5vi`D<1qLttFzfwY^_*}${gkbaT+Wl`K<xWS!l8mEz}Jaa13bhm?QE2s7mwFS*a#>rGbW?xiZ5O^4C1%?*AV~nKyMSmGIthGK509KA-O!y$}gD{Lb1SM0SC1}fpC^U34$5Ub+0T#07ypQZQ+SdB$(0A)*K!pza`FbkhSy>|7;e0fv{$d=iHp2k^M~gX@hDTPbAKyDww(#3ZH49%QA~>+-Gfu}V4r>GmfOYHvReLs^c{b#yC*Vbv)%kzXw(<9gk%9y-v(5VtRMnQ@KE)+tZPP{PbN}&Zd_u$l=kLt^XfiJD^mUGLN$Tpp{5;(T7L%<(Gq0ZCB1yIS);O|<;d6w9*^%kywzh?5Huu^MkJ)Vr(_o3Cpqw5R?s-*zB-c}U=+(K*uKPteW)IIxb1;j)o3>?guZ6mn`4cc8x4kJ`V0AQ_wtK8*+ElD=Vh~8k%aO#1z={9PnIcnC48?-zKdnu;j>hvg8M_87?;D}jg@UWr779MO^$KvYEp94~7XxWby-vP|l6X1COaT;dfxq*GFHnp${>O&tAc&MLyTzctYfQ9_Xr0-9eH%8R3owfAAueXj`0#j46qxH0oNcP4&$`G-hEnN-6@)*#$>kJGPML&HNq?;lrye|L23nhB08kG2zy@?mAC*gmCrADCSly$_#T^PxU<;_cgO!$(RH{371pRS_pcM15d_KekH7IA-540Mtcz6uoWeaxyjJMelweY5Iw^^e0CyES^OB1{j_47PuWJWIE)1NC9j|48KiM^zH3s-5#?)=r`K4+w|e|=V>+0wdwk&L=X^wYp4-I{(wo5Hvd$=8zhJcRnqu|w;9)!}YqQ_Cqr=>Yrbfr{G}YodD>H7~#_LMBz}k;*<{a2+Ttw~9oNMg>QUo^Kx~3mpqMw59A8Q8UGB)?o~=)-sH8jjD=ndVDL2A*ARAFmK7Cu}G4G>emg)^tTTAWy8SKw5Kg>VEsJ+0)OP}vyrX#Tc_4mfrjSJp<B{&yv!wIOu3P;5C0her5R12P;WSAQ={8e5_8lI5_m<wfl`vAQ~(>ap8~4y_b-Dr^n9{0>U{$KqjVYCS4EalX2W|f!lZ!qY#H^L4e#HW1=_jTGB1G%0leTN9L!(ULjS3T1Kh7)rrzp&^XdBxmsTgUAmUcqg(q);ytlt<I;*HpZdnhqB(%5{dCfX(AP0J!cC`l661>Fe>c%~in~*DgV8DikhfAsVx0)cJYOLnOE4Ewmyg^=rSN(9nQxY%SHt^sVw}DsG=Wbb3OX>wBtu9QCl%gOc&Ix0q_`B_OoVo446gMPXFk0(!5ZXPkIC8LJGh^M}61n9CUqBxs{-Dyf3Kjyv102leYQ#MqqF5Hh1EAk1SP^U;ffSvLPp|+Ved2I{Mu7%0ia*dC3@1u_es53LCkSRFDV3xL?;yVW9trRtE2=Q0!22H{-IsHhaEega*(@&Q-q<r#k~$V*cNHi8rw{^44e?i2T)W?lL?k>*_Hs=76YdO-;)?Yv)VA~@sp8DdNk>GjafQdS6HP1^QtYFyJF$DVx4VS~Og-H>AYqRm7-f_qKs7czMN}iziEeNPZgk0>i)%<$UAA+&RemLeGIOQ2xBpM)Fm#k+7)+nd+#LfKM&gCg)1o`7h@mD>Nv_(=8kgU2dD>dzd=V$_0wiA8f}78(SqNOVDGL+8N~9??`^vmS-UcW+YmsxQgXlpZ0Evj}=K>(wM#6d0x;=n&HWN_8Ie_4uOt7=Xj9<)HW}ubWil3sqZT*8Llh>N~0KjNf)3*hFKHv?5B_Ieat#`0_ZZZ-wN*Bj*z#kde+6*mdvYPdEpg)LOAj<L?^Fnq5*<YR^8j0gGKjW6KqSku+in$nOO%Ho6P+DxbIUa$?=Ou?zXmAvPo2R3?_B_3iZuw^DhLb|!VHOZDK|<kmL2gt|8qcO&6&1@}0Eg8bcxzwQ(jj{B$?{M<(Mf_>hK^sQU*8ezfk{y{kT=Jc5_Y8f8yr!a3ZR0Cchj6E$Wud(rqk3Dh&lECw?Bk>)3I^+Y?ce#y~b<@$;Scz*?gdA#rg3BCqH5NB(g|pLl}_&#BbSAi<JB<$fBmxsu4L-ph2bS&Mksu2`x=HVaqwd@oPfBuqHj*5hQv!I=jvuU8S5b`?Lt{+Ov_fV9^`@LTs}ZKFIqIB7o*mInZb6M0B9Mq<qVydbG>J07`X81w#!+coVjm3UGVUQ1tOLKxbIK`P-?~0R@OjlGjXA!F-^<by+<8qhb$JW!`~NGpu_!&<Y`ELNN`GHg>5~%SGP;4E(+u7*NAP!;d2{(nw5WIHYrWEK$ZUL+k-&PCF7slsHj4Kom${6#f4~DH18VoKW@ag|v2xZxm1yBb1=A3ii1mF=;qeu@~Vm1!JtKC_#@E<UR=uRCo4)9&v_{u}Gk~V0!6f?jn5tLM+}Gr;Wb1!kfd`1RP}pG)keP5TU{+PKkdU0VCxP1@Jw1o4MtA;~oXiLPBN<2o*F0%<29`FXSQ7?vhjW;Z|8lb=O2x(pay~`ao!c2^)Unj?K$fFNO!sqN*#5hf%8>OJcDP!PQb>MoM5^w1$@WE1$=JA2>X^eG(mE6RkB`$wIOQ5Bx$NB=2C!5sj@3s4dpJP_>XN5{mAgfLrALpj2?B5ucMR4wyTEc4y3YYp06LTGPJP8EC2ucGM6oO)RD)Y(zAz5ZMj^A;$^N<2(gNJAVw<o?$%O2r?zWT&!X~x+tv>;VgJ$BL$}4Ei^4WKNZ2#s>&1NRkclMylxJAU!@YQ8pkt%f?m$V><<L1dVaCL0)JE`7Zp%n1=mI?GjNuxtOlq~VR6T@Yq>{onN&rCK!rTvkY;(n<pqd~@J~8WBV#op0#7joXEU?q>jCcF#~sieElfkiKUoUvqn2npJ`m(LqJS^6X~<wqf|I$1tjkK=&y=vmd|NuaM)Fg<rb-j7cqe5I%TOY+;B<2?#ki#0NeSPNKr@erQ5<K)+Q9hyV*Gbnix&__9oPq|J*gxUmXWP=wuh|C=W`chcBte?93H9WrHlNI01$dODg%K6pQxaqxD3U$ycQi_<UB7-Wu)pn#I6pEEqw4{H9DumvyuaQAlLaQ?k8c#(xK!uyQUP&a54v7cEg37g<ZU|3l8PI|1bfKD*a*|4xiNzM2oo%<9|Lff?gX39qnwicN;kpdt{}ontW9?SC#WH<00i<ny2(RAnFxESfjQUIEj{WaGxR2BE35^UAvS+RuI1HL?cC_e6GNFTz_^vAU$;Fz`W>Zd+`N42sE;v5>kcRIq%#$-3@B9c7F6ys_yjU2cIMr`A$ix)K?Ii%J~BFGotNvKIK?wLnINc16{@55xBtnB*4g4%q(3T#QM+3_B+_P`g<!X0#_4lpbwI4mT+X;xtxQlTqjXU(r-|N+B#f@{n_Pok4YIh4Py9IA-R~15(jtZ<m=tb(gF#e$llupEeoa*6O#6E+h{9V0XRQ{XoAbB3_(CkzK8LRhpVDl0Co3BPhnK$MruoWz`?WKAjc2Z4+#NfbDGyHjNoEQV3k`nBlh$Y)McrN*ikACZB0*QhnF7?i;{n0?(>fuA2f2!`6}RG*Y@A*Ck0%_#T+Uvw>!btySL<=@6xe#<4WTdl|+W<0C?V{DKRdgg{@hZ^VuIxfD%7=PXymA45a@7mkwJvUQOu*W;VH;Aspwy83p$EB@+yx{!rZQAZv^+<1T5Fs(NA0EA^(?n$-CL&W&#i{PZtmP`!zocUW@%0Hwols1`!1;`bvI2VHJrPS+whb7nbmj{d!i3TVY>1NPsb@9l?HL^-cILZLZI47lJCaFv`DwqSE@7QWq#1hnoK9`;7-##Y?uKl$;I_k967#yuWtD=(l27{Li-&C))3+dK-3R{$AX<Z`=sIL2SeJCz^Ep{PFN0alaV0uqw>i{`~-H!9<-=f*U?>;`~J2!&Ijds^N?iK=_nBiAKntDVHhp(KiqYs-Xf!2n2PQX~G8lLkO%HHnw#W5Y^6ABp6ELIbw)ThvI<u0_c0`yc0o@Ivb#PYFCZ5gLlve!)MfWv9%xS7(j)pP%?Z^_6Q7gZ4#drnunF{ma%;UqU0<C%A0@XkAuakbheyVeY_t!H_g!9(wMAlQVals~7oquGbS#CXO6Z)PP0y;k;p|xPE=C8a+492wVI%#pVtZ8&eL|63-`>u0G)_5OCYM(PCqA+7;cJ(gL`AGJLdW^ldpPcK^o-1PgqOxO-a6XRBPrz~e5fzakRyfBqr}AyUKSz|9*CPp#q@-USMsOc)ML)J57>h_L1*fi@05D*VZNTHI?|z&LV+Mm7el2^%BNkpSgHm1VYvY)Mo#a%lIe_KKh&vVoRVN6TI3d5tR+Xg!z0JgL0*V)%>78O?6+_6zaM>xQ0%xl+}iWTDe-9SEM>>@{C6SO=88DM}!VHc1P@ERUG0dtFF%bKt;<)FpO1`sr+L>O60gJzl_?;aD-ScQ6uDkd4KwU`W2<#~^G>?+<i$x4i#{2?gKGY;`!A#?Qt=EOC3$4-}zvkGwKAS~qnn=YxkwV^tA;A7Ezf9>D%r3l`>M`o#ND`?cpI4ohk*#j=P_-SWa(F@#Tv$nkuHW_+PE2d8pPYA|s9jTY&B1mKJf1joLyB`{*K?^XP7pczs+zVr^X$DroBv&?%i0>CKo4%o90x|Akz7b*}mzw(-i#0RG3?W^yv(zcI649&0LB7|8fWOd!hhRN()cqfqxM`NXOuF1jgMV0qpJv3oi?ZPV^MIAvGnt{!_%5q3Bv>k$Fc^Abzo}nCos}EJ6tHA~wCWGd8seU$HBXzz)u<ItE&57tnnMHg~G_MS45c8AyqGt^NS^MhL`hoi6@2kkgju>j(39sraYED7blq8Sat~IxuZ!)>A0<Vt}1t%Y9WGILAYtsotr0f3~V+DK*eL5_-Th`{&`A_LmtK2uRNzM{TX8mdh35|^MVf!+Qy2_NbxGCL5S~}p-lToFQEpc?dx=vSc-#EU-)HW|tB{$=TI=&a5;qOKiR<o*_961`YMm-yt`qWYBhovA76bZkJ!5UzzklVvVR<8bheql8=Hyfoatf#+0BPlL%pqW)e)x}WhI?iSgGEcBEe;qCnw1Pzr7g#kBoD(aWjC)-O`&I~Pv8|?Fvl-Ei<4F#+qhP{kl#9H5-{sZ^uJ7HT;Crwfr6=C48G`~-%1^_#&ToqPp4d`7B=d1hNVi03%qW2S*HU&Qhi5a@2uAN#A%53cod$*pf8wIXmXp3P)X|4japaQ0(lGQ^2*|mh62-RIhmX7E)Q@AH;6-FGXd`!s0czVg9v%QEuje-%##!;X5@96XyUf?I#OG=`II5gz^8if@{-i%yI#CIdu<C8#Cn;x)E7;9S;kpu#@1T?YNWH?Mbf*>mBonmeKlMV}T%*hklVS?fn68}_nl|#PlWt;tijK8fV&Nn<qJ0u-*CWouu#)Mg@cp}aqaIu<^D@UHJ#uY;4Q@9_c;l`uSBOqER;ve{k-tIsb;*=MP(pQ4R44@{OgCx5Q58U~pUi)BE53{iDiP3%C^O~|GQ+HcXx}#SF9pL^t1lJ&?=)#(#_Khnl~8$eVBlV}s`VWM)Y_{6dBU9mBWJKdQes`om39$zX*bRK;fb*xDjZ17WR26dX4&~4a{HEvYLF@$Ow-zYg^G(Jl&|D%QOd*7Qczk0ZhkRiqj7@Jf!Tn%M6D^cvq5hI8jIW8+5(X3I+Qpzi9qx^Iwx&Yoy7cc(uK`i+m3Lx#iL6h1H%=+m#M%#e1CPk;lMPE3XPNaR(R(LvOc8H>Yf8YlWCjCLsc8K(;mk{NExQ5JBme^;6B&GAYZ*!Fn$ew;zaz}6Vl`=LTgfq0<Ug>Y0MsYuCDPxLTQDa8*gd-M;Zd?H^s$&X}g!~)bbPo_C?TG2EPh7$#%n3z5GF_jG&WPxp)ygm~-Oji2>osfU>ywuHlKnD9Zm&urr(tT}79I1sw)_4XXs_3u{B{m>3iLZ4-QH>qg=8)?9Op?U<~&k|r-nL1ek%==}o)z`-!mf!JcpXk4r;ay(L=seBT!nrf2;bec~PJYr<*C-gwnl9)_S<KSC^(`M&rtmCxO#z%<G;H*;US8#=K>CUvNkNp%WIu;wxg!YiR;@xRX#V?-ZLM0MQNM*{pJe(~|5zLV-2Am|i|NJ8ayk`-#2N6b{sKCJ*@*bpDObk4&c)4Cer8lRxG88YTkQ^1^mk_ysh4I$z=|=@ewPYhz5~k+Hg^a-FFxMz&c%XR+hlNKv(H#%dAG~{5SCSoU+J*#=JC1iH6W{3N|I`u`Ay+=x4pL-efy|^nXNKcGw>#jIj!a)-P#NqN%ZzY>b6oDEI(N~lLpTnai8?L>aPyvb8fQ4>J-sQNR0Ol#uCq?*cAN4IefHqr9Cw@QWkufv6XYMaNospurpm-5WO<n8n6b03Fiy#9okzpgfAuZt^DmsZuAqm?a^r6p1<3bSrYegCI%?#PM66YUF8M4pbD6RtGXAI6j60nMj+_Y0(<ggoq3B#3qn2^(jhQiuoH>~Imo-i!SE(#PH0Oo8zLyrdCCdL+m-dL8*I%9HxPL)WyOl4XRhDf4pExhg0hdoU;?y&O&w5O%ojZNHU2vfKjMYmOroCsiYC(GiGN_e%0pbn>jRPHN9R`TAVphT_7)BwK;_6JMM))R0Mmh|}@?YDvG|?t&ToJ8N#gX~eW;_&-5aG*mB+gb?ocJk3^f$I!PRPC_GG-`m3ERF#lXFyMDe^PEhPda`{~}>zTfe#F^R(c8$ZFH_=&pcF<FP*thELle<~nY>sc{Eajun2!?R<8(C6-t56yUz)a*Cr;4;qy#trbo)rr+%ZaKQypJBd1O@O-aFw&PB-fN{b8UlZvQswIxess_O0P7tdFOZT!w5;-IYlZ9Kemf^JulGo&OQ*$Ey{p*)wI7NA+R<XqITM8j+rSI2PMTjYvHBoQ0xg=J0PBBKy7Qv@Zb7$NkTTUw`_a6n-)~_>z_tQ_?uRV~H_@n5mfB|1C3h4AWwCNDyJ{j>fnfW#qw9&0JohB_Uj&MK|qE1!sXqgFrp~sUff&Dp5Kb1Xb^l_e8HI%w|a&BD+3i%tzqVYA-H2;ZEB6DMTffL%wVordfM(?`SaTVS?-(6bd2n24d*2`W8qoVXFJ8yYD|LnIv%7IJo)!u>AJ!Tw!hhhrJ6|8Tr=;gDUatd-&h(ROI(tCl|D!&58#w2kg;14knlik6<BdYQhvhyS3`YL0ssJz|yJw;KGcY^eMU5T%ay15kB@l{s;*+$2<Y+`I5^Nz5HB?w0qJJicrXf!nz{uMv;4rUmK38S;WOBprEl{D1^6cO}Dc%Krv1+MdBk{U1MGRN!kj=Wk_%6ubHh$;Rr?~DJyJs}qv4|mn}A14@t4ktpfR%9CI<Vd9V?rEn0Cy<i-_DjEz3G>x!GfAg6954!}k{L+2WmMSRF9BH$3VsD9-0tT1nke)_!N=Wv*R7&U6d-WHJI}xIWT4l2o9MVOR(F{mQ@;~|Or5QjcTpuD^gQi`;K1%osGC8V-UQv+GE5bZmA+~c#ONeFk11M^LUhaI`*M!49`|b&$c^&JS`JzhC`Z>>wN~-0>Q+xOJ~S97qVoAvO~|0WAXuc6F^WGBPX%<x;>B6Ic=2)31i#=M8NZ;eYy5F`wTAjP!$<X^V~F`DafDOqkN%LmO2Y(`08i_!V$gF_6aH45@$~Z1mrqj$+eLPwJsdn_?iOOXv9LniF6Ml(tI366{vhW;YS(du<5G0cKyry3^mc|pxc!vZasjn5gOksJu3Nw~s<eVA!-&jV%(D1`SgdR};*-CVZ!Rbh6LS7Hn&*c}-dOq&=HK~b+F}$qSPUYQpHEf9+A{@Z9R5zC3RCO|P(;OtDAphG(0Ux|<rkL5v=ehp&s``6s`MN2jp<V{O1Ey#y@rlcM!53}kKuZ~>(u!=O9(Rim4$e1Jmw8}_@iq8y@TF$t~SUQ=ReLDDSILsmy?p0Gn{cwIj@m-6jS=;Jmr{f2jD)I0W!-l+x7JOji9HmTF+zSKat4E=Rr^ly^YBTaBIJt5+O_(ElaMnG=#KhuJ@L{`6z3FFf&xdH=fUVX)wq>?zjsbs=s=A59n>jVQs$GzZUi$`){`8mUN)#Wabt}yLrt(gWuHfLC@pHV9eH(#8Qu>T$ViuUuJU3zE;1nekm;;xOY(O7?^9Km10O_$;ku*X_lxd+DVpUflD-n(W+BQr7M80@dj?f5P)3U&FbxnV;`1-=}2{Y$$gFL8f=R^L1nt#A*8I;3%$Z2BN^UG!JMpuYrLMH>US6X4HRJ3jywJNS}l}l9=KYa_wGWz0fv5Z3rn(5S{bnc!l!ntdKFw;wPY6RMssW>X<S+iDyyTsu8jCinWYw}qw?2((I%GY8sQfrZYj_O6!4cSzo|B#7VP-6|MGJ+pCq&^L@9V{%ZW@4K!^sYmwKqD(u~%IzaQ&}wtx9y=~M!V02)*)OElm1QTdZTH#f%%dU-m^7uXr?_>Lyk8x=&K=c0y1OStA?^D&sZ8ZaFb@%^h}`gqEABZ}IErs)sd0K<@*_$G?@Q=B|lOQSi28R&##dT#wPNytiQQ<wxOCK^vaNPdnl`ge?L|3~Or$K*QsDT!Zku_{)N;fByX?>PrK>syzlW+5JXW?tG6^s;{#wAl?BuEie84m8M(DGN0^mT+wqErWbTB+!jhs>7I#9o(p$>@>R|-Dj5)HGum%UrQ$V>nJ=`3m~d{lLFzu6Y8tw%Do9N0$cZ6nnw@5CbEo}sjimQ@Uz=yHM%G6dmF9yp$9p|F&F{5A(q&~g;FxJ{h>ojLGDPPKbxMuSrLEgTV`Ly2|@fQpd-2e_sYa8FEMkv1uPjixV0kTPV$H%3Y(@-?Bnk@YJ?!PhuwjRrl!&{B$6hq)}!oM%mFwCcaGh}gT%5@L4dkC65cC%*6hb#MSeHITjl1#;N1NjJpQz<OqC3k^WQjz!~_9FyPQ-_fFNQH21nL5e!<IE(vv`;#qoo+eV6D?nYdqJeXwQ>I@17zged?Ig|mf4j&-OQu)XgEW@H?SAK<Olxs$B%2&{uF(`$v*FT!(`6c2d6S~9L6^&01k!++~0Sw@lsAm^!pW>rvgv8ZOBT*8PDN6WTdViUC7-lWk?6T+ug?JPA<ds)zm>469R&MLIrCy%7E2+}3;&6Wt1@j^%mlJ4lKf}O6igdp(nEF+s0OK}-VYwkssC;c~CkA|}k^0~IVsp`kTxkAuek|e@7^r`eMIbrr#>ji6cn-n>;^{?zVQ%M@5jY=Dy<KVwaDB4uQU>rn-U^2}n9NoX8=!WmO$2<H?uppa)9mIjfLX>wx#JP3q3__d<fXnh<fq>-2g8A;#@S5)p=8Ila$Y5jw_+H87=O?g|8z1-JVkak>AGwyCN4;$|A`F7LX$nQd2k>+$u-2q4ZuNHuxWP1ch8Z!-)O@p?bO0zf*ZxsEuWU_y@^UV4ug5SMC-Fc|Ze)9H<;Xh6awot4uK5}cJcr<<V$nq=2fiLzRSzqdAy!{Yt2!YokD}~Njll;xv$uNPBy(`uz4EWA7W3++Nslc(xxq?M##puPsle0LETUqLlr1x8cIi^&$On1<>Ja()_CDVu(fvz*)Z<8OdgcU9qlfbgFH?^~eNd=+a>rVwr^3Fip9v+je=*|`pXY{gz$LAz^WU4HpDd7-np%D0L94pfuiWH%R(CAcTv$Fju)qNg*TFDfmIs@&!LlB^j|`=p0&kAk|7~`5E@U51TM8KhZP`BWs7NnC4kU)+oXGD}y<HpMzRCZQn`$YU64jG1*Se^&EiVi;H_GhDQ2{NdUm~j791@zny+vapOz5Kgk=f{YUsxiE3&)H-f29yI{5CwZXuunAhrL>CYbgURl`#V&I1<u9H%cZ>;Sg-yj3X%kUbn=zyK_nf3p8_ro5@rJ0gPVE@d?6@s4Wt0@Qm_?S}yCU?VPSZwt&!fZc5k~*3*ue1z|zH{h<M!RDV)^;Z1355uI9c?Bwbg4CM^zsONb;iV{ah)4ZrN34lW1Rs_lk?>Qy!)xKn%#d>m&h@`UOpQDHphunD1^<rEkO#*L54NmcT64!G@J;MhfMKwCfxNs_ryQmn+f+Z`-JwY_UO@CcQ;*T1qk*R8vtGcey@vrOrrqV~jp@>~5d&*j{bJhf;!33w=5O(qYf?``ARG@8YM=Lk+NZ>0)z1%rvlG#D@H-H?=gWD<pYey$FvwssC^0gm_LMZ5|f%scZbelr@-bP8Y!=scKK<#t&rP*Tv_)U+LfD%~66FMGVzfH$K5<X0Ts_cazlBR873c;@0!DLMCq$qknfKH!6-oFt=Mk^-MWy?^1<lQimG<yS;vW&O3;NGe)JqSCT298Mko(cRh$U|$vMcN><aHr4fNW%;Qg9BW4>+oj!uP-j9l$SgdC9n_53yB|jq^nzGE3H5~LE__BhasWU3T@9?k_>%&T`B$7RS2IN3^ZX2iF>f8#d^(Jpi4$)sM5L5Tkd-X5w^jGCi~dCx%b03z3$iIkaW_e732MdWTp?ZV%oj|xoT$LBuscAB$|0VaZir5R$6HMe9I!Sg}ep?I#D+f5^V-&)6f&iGhJX{JQSO2W%0t8VC#Q^Ape3<N?boIc7cr)vA$-XoL6G|ka1C4B6k?~Jd}G9ngNR}@*2$OURX(w0n<SE?bQLc;0%GpYbZ%L`TxwXbrTmP8pHdY;6%seUA|;<Y6#m{m~jpc-usZW5n|`=HJsOon_eKKU@8l!rG}FP3@GXos$KnXSK&|9$kiU(K_d61+;!5nSBYG6J=sW;d3qgro9Ce;#vq>1ftJDubY$8~i48s-3UJ|h5;l-~gI(_eK^vvEsbyxnAQk)`K@4RsrtwFhi!b#NypG~EhGTjDJ|#(Qyr`aOS~CUr(FtB`;Hyhq5D=&<U_*SvB-Avt5mdD$p;!=pPA)=ANDAcW2c<X(Ai!6nX%SNKW9R3i2$FUf3JByPK%N>5Y5YzHS^llf4$_+tZex+8y%pgxcWErt2<?n&Th7*iMJNerfmFg=QoUjWXyD8Z4m2q%0W3sH+eF==UaNHeFY~sXYklZ`+Xr&5#B0BUU>{h2Q#wss1Qt7}ma!oHhqM-x|04o=d!R4Qd_Mgk@CJph;hyQm)rEb2!CH)tcs`~ZfZbWG8B5?diLbZ@+B9m$hJ%`475p?4o$h?1Vzj*~(dWBa2XV^^%-Y*JY*=bL=MYuWLAlGCYR^n~a|nN~_^y;iBqo0z7cXo$`DKCMOGkBN4$%^fJ7R`F{h$j=fyfMd6YzdQV6^@QMeulmGGSqX<!LLFfH69#o6KW&>wPP}#4U0loFuCMY)697Y*}o4#96^Qh(Yb<z?VXz*q2{3VYS1PAJBs?be#!xA3ad6u@Uk;DKO->Bg*bH2rjU=^WVdBl8Z=xH2O|#FC!`I3>;OT+Y&DfD0RNgx|roEK<U@%S(tJ<uM6a;IEM*r-%*oNVtXS*bd2Ch5rY`F{EDUZBZ7xUpXK0z1>_Wss=TsKAxA|#Qcm8>WKr!KM&P*+6u|eDL{36SA3E6Ok47FOTT@#;=r+}9C(;4JuX_Z>ww2HXJ;&okuirYo*5R+EF#{Mt+fYdjbF7Amhp(8+c3Aj)nRE+R^RLMSOJJ1(8Vb3b92!TgNb-F9zv!4NIX1X+G~k*75nLRw!`^`>OxBUR6A7#tJeC~^_0uo77`qnw&)`j=rFXP4!sURX$7u*Q-1DMU!a$iCbfCSmB?VJjS!VHS!Y!7{1sjuyk&VH~aOb)DSm$64ZrLMuI74I}oz|a-E)A(eBw*Utv`_P67d<>Hra2UhF6cTzTN6QW4S2IIJ9{tubc_?z&$J{j-CX`0r^&w(aEh+&t^`Y~J_F9H6!nPfGH98lTwdAU*F4H}s{MekHo?XK1R!fK=i;u$kyoA~wBQH02_dYU3Dua}mz&b#LDT%08!Xk8_pjg}yY#OVIaHiDfHcsL$Y_~~x)rF|+TN*ddSbV@0Auqu{M;yOx*}_}q6}_OM=u|5=B7to#pq+ZynWZlMq<OQPI*AIjMTqMa$rrdxzbrba`sKOW@Hm9ah(nZTk}vJs?aLw*|NK*txEsPaMd%JPUBjDitOO>^XX@D32X}s&lS+}fIF#``?7bdTkXTOk>bv6=^8vr#*if@T%B$D<mu6-!VJFRotc(&Lmwxn^bh8rQlB4$P_<-7CF!Hh{;U!n_4A_HkKcn6AfWaNfHXR2?0IB=Yy(>Dd?WX6!~^0Vf0^{H=2f)oYDt7=%m|cAtd3ka012mw{!o$^G@hT3-2sf}%}=6hYXD@n7{R!Z2CLnc5iAyFiZRn!{R;z*)duY;J(V^OyZ(JTyUoL`l(h#+k(j*O9JFsp8&1#ZWddt^Q?b}`)?|-@#C7R4P}NzQ`;x-6q~&1#yxZbcdMZ)0q%ff{dHF;zAj{VSMFhXYI)ex%z$y{9U0AANpxM<*3B3Fv>ywEq{IywRKc+qew7Yji3MNJ=M->G%{Hq^7Vpj@nDYTuE3*vyQF%vNg(kgD$?+N%0PdQZ6g_;5LK09Grko+;<3r{S@TJ@CQ#Vc(K9tbjB`i&HWFPn#-zm9=#{sL4U&6t5Wz5j8+66kV8*hz9>A2sUJ@CY9ml6r`h0@}NaGI+-baqpHW?;hlVFE`Q_v+-I>%T3YAgPP?cJ%XA^i<P)A6u@;G;iE+8o$0Je#-~>y4?y2Fr?7`JC^kM3Lf%vji8Pq{galv(G~&b@eE1)=CT7NUB9_wOl}=k3e*sq=9ssnDV9~**8D69#-6RJEmRa7`I~oJ)=)i6&V21X60|=pn3X+T32bQ(~8<?73V*_UbeJ6=qHTxw*&x83X5uRdM@pK|WovzjdtJ#_SGdXKf8|MV<o1y7v22t$*7%Uh*w*`ah?{Vr-=rXc!M|>#wC{LPoF;wpge6>apcsVMtA&Kcvh9}6D#p)}0ecO6Ge;b+=@HR#`^;9{~j*AnS$3*-4^wMqF{m0D_nT-Af4%HYB@swjMGzG#b<to_B!-v<zXbOy&_kHr!^uPB;MBxl=U4H!>!R$o{rAYdQxNup}HP>(Qpe24S^B`_8dxG{&CU0=4z(K7&+%Jin`gK8fez8~H$@PT-MifG5F4}1s`rViMAkDVjeJkD0qtZZIk#LwmntBK0tU(UYudMyQX_#QlFNM9H@yCR6J-r<atOCtRqr3_qd_^qwQ}05T>*)El1vak3(FmKEeU4@fh)Bq+3q7N%6^zssEM}iVTQTwxNjL781>3LI+D+)@YbcjjRx7^1g&~36bzGEGaBG|&z)N;tfK2BDx4{I4KH=#0p{`b5?#*=a&(^#7OB_a&-&Gl{!>YOOd6Ow=u7wpTam8_*1o098e4b+^kR!lMdu@X~+myHsXcO$UZ<&rj0AOa9M+XM_j)Ovj48lnBFwHm=;>!VwnGH@JD)WwPEqg#^B?D^fx%bfJFhost!`K83NT8|8imQGzoGtfah}j02hptj5;+*I*nqWFl<g&g=A}Bp;`=mq2${`v%gu@|ZG&(5l{hqp?MejL|DDg5ORt=KFOwFyS0%o=*R?oF}(-opQF+r_ldwWHvqCW$rwB*Ftf}zzm8#cC`eR7^M(;;KOb}dEIYY+e?{L#Ylzss;>rjyJ>8qH9me%Cx<4-i(EeMeZtH-egOlci^Sv{Gj#dXkEtb0N`!-0kwnvcP7nTz$A+p|S9C2+}Lv=~w1#t==~KpFKcnDhT;=SnwYV#33JG*=>Me8?3()CWd9V7o5d<)HF(v`mqnN#<fJTfXXwJ_lyqiL_h$L?N=VsQK!r1#ucCOM~lT0*#W!Dx?_6Fum@Uem{B0W4+^=Vz2(#4a2veU{|#>)Z<jKqY$*%(Qtd4vZdoA`dU5ra*rJg!FngdwP#ye_Jq9h$5qc812}k`4Nv{c_?Re~prWga_u=)F@(PEO6*$BF7_p@JB`V7|I4{HPy>kK*r(JU%5*3<UXIyk;)D1n9miDhr8Ro=NdneVgql5rp#{rop#ZJwwvQP9_C(pZ>)>}>#bAB?T(M5fJiX1GXkzKLHvUG#l1Z!R@}hd<0;VedqzDLAigXRFQ_jP`x5@MZ9c0U(K}Y8`5VWs<xveS+ZR<<e53fGxB^WOQK8kcYd_<|?Lk2hjON^e-oeeMd-jsnnT=89l#dI2~)itmDNRNW?S8^0SmpzVjQ{U^K1Jr;<qxS+`%9u+C$0V196a)AmwrP~cr-_(IWeVlAF6!2MI^xsb%1uDT&fz&6+6uOxvr>+%ygA^ntV?~0N9ltrMD`0*lJmsK@+H}Z-m7pokghNzW9(kRWNqSoRvn4hK;+Ns5v4tZv*aBB8@hSZQIKjOBq;TQXJ6Tzn|N3BQ|ZxZU^k5kw6eS>ur)|(;f^`q^j13B=y#%JM)W7xVwec>;({S%?l|H~R)h4I*wimpTr+Hzpl8hGZp#!G8Ah}f%q$Q<FYB<k0t3|o|oZ5k~#tvS3+;QaW|v~2QmsR>3$T&CixH|mivg|OgH^6EStAjX^f_*}jYt5xYcaUAH|!c6a7<lL(vY|7}I(Ad$Zk+7FuTFjxnOQl!04(8$Do@U>f`v}9?AywBCR$3kyVdPKa%I~t7p`oKd9@Fi0BG<vL_0{iXw2|P~x-geqElNRq9U`nef9~rt4rV}TOKPDDnchjF>7{}{5EHWwJ#jc%@G(6Rm_(Eop*JMPyR->4+{yE^4cE5{fUg~l`8J8=Xqu>tKU~hWrE@U$r)O83_fzQ)ZhDsv!aC;U6FBD{UBUn*gK!A6R$^}Wb9M}4JbZE{cA<vftM!~VK#2cQ<w%1H!G|@yEPt^p9+BwA4(Y}NOG6j<v2<JhFRMVydVP@q*UwQpHY@AgCFWbUS!WE_rJ$i&RO;N+EKgGwoav}2$aF+d45>S4Nd*~E_8zHus6M_qw4uY|(hfMI;{tqo^rl|zSEll1Y;gfVqnZI6d4k?d#N&Tp@$zf@bPCzQQA#F$3ZTlk<qUa;9#Cq_MAe^8iP<R=arWHjdSCwvb*hZNM1o)pn6n(=ej=&MZQ~e^_QCW-ia^@`WwJ{Bv^8Rq=CGo`UiV>-W>-##CpB5dhHSsR;BGKwriz%lTIy8Xf^(Ee)or=|^Bj8Gq>jZnJ)@+5Ihj}Jh78$%m_E>8yDr1fG+>_vsQ|OjV(g;q%Q7GF$aTt8M8AJS8aK8^bvZRm*`QnL?`D+AY$rvd79)?bVI{8$x517mQUoY1__F!HMo?zYrjg+~*1yVf9Sea;^wg_m{24A!BDqN%hOV8g7I7et-)<)uQ(G215~H$at!`D@QJ)InirO@NP`TcxC2+geQ}{@Sl4yyVb7Uqir>A*67~}RS9_yzf>TvccB=!XsZ4M(!^<%zJ@F9mcM-UhlJE%Ur23N|Y*4M%`7e^e$$k@|t?*<WYrcJlJ$zpftZ(bn-#;voScC4nY2J!e9Tp&7NZ;I|@xr-Zn`m+NaFmcn8`dSc5!}tfqe^zexi0h6qmo*X4I4@!(d$7HfeF>@%R@pyA1q~NBx_m}4wolc!iQLAl(N=kqC7(I2PM%{bTVQokN{1S%x-sJ<8=*wt@OU`A@_12Q9uF;q&EpE=Xy`;8EG=15WstE|mqy8x74M{a^-prSF-se{Gah3UUt$(7Cim{352-u+3{AzXd2M3ZN!lX$QfnH?$xZ8NC$rNjUf95Hj>n@MzBu`3bHw8{r-e;E@Z>kL)}%oLmD-aG^jPJVA43!cdGT}Cg0K^GbUMUg^vAnPKMP*Wy_5mkBzw&8p2T1)X1LLFTt}NW>(lo)Cw~nzUq6~7$1sufVwn~jmg=YIWP-eSO7quK`yoK$0MeG5y;|8S%-M@HYgEl%HXj$`n{LeB_E^(fuyqQSTeU<i?}-!Fj^QISM(U&K3Vcfc%@+`88MDj>xi3x_9GCxBkdQvEosb;fu9@#IB<Kg5@wy<EQ}YPHOD%Rmc&q()``;(pk*=!7@?qPB6K2&;T07TWuo>9Z1Cw+sR&an;w@t&ljRO)^U7W8-U+6l68#682qQMm(D}q5_hEZ)Y<X`OvT7DUtHWhQ5mKVS8xg&sHbqOr&|C^y<P^$oVEEuUGV=mm#g4ck-TWPjz1t8j}vr(O9Jjp~TE&#^&#;(0JwYxUw?7sb0E|`?`Bz@6RA_M4jw}RF<gI&lg8o{&e<Tq!)g28+HCbo7fTru=5wKBMEIWblWPCdX(MjZI}#x;!st^cWu`L1U%sTdhY2dy|`>`dno=>R}O&3Ql~{%?x<Hz6@qJ?<Ie-GC+c0+mTR&jO|}y6uUXrC2Q`Svc<FgkZr0`lYCn{?ZO(J+B48o;`yXZ02il&O4Vb!QCsbsbG@D2;A4zg^DdC${>mq$mA8{RR{vTEri(CCYJ&k=u*lqE6kOUB|lR%FSm0UMTc3C58kKOL7LBT3)Y4{?o{qBKY71!eYPs4;g%d?XetD=QnuP8SuOO*nP)7(0SjQXHL|<vQ&b31{(<dQDZ+lh626j|X8PHT0bTv<Y`nL$nMmj5PyKs93s&}iWQ<Pls*RXl?^*G-cZn4?GJb#`qK6X~@L=Vt<sZi6^36MY6$VRrZ~3ERpa)Q%Kw8Ay1`SK1NmO95_ws|uMz3p)F)vYuDSk7fTSbh^KOp3KBGQl>QEcSpZNQoqvDYiFgEK#Y2o_>ufOSjrnxdUp)C$~{WpJXoN8ybybRt@>H|d#3lLMFAR6?6|YZU>vti%DGk-9QPl1~Uq2<3Si;T-5dEca5ye2cjk7y<m!&&ttca#t1)=UW-lCF7P;byI#qd02pS@PibFawhu4;0b#)So-{?$I!4fCA^eI$6{b0IJunSq&6U%q#I0HP=k|E7VDctYg@*(_m`_eYS?PsTf$cdwWW>+-yE-mQl*gj6I*}dYr(K7{vB&#Me{dD-@x;DNlL^Ji$C6Ojmxf{WOorYXjRbl!^5*udINp!y$}L#BakDlo&6FZo3*KfXMIA6Rm0O3hHk3bqp1)Q{E~CI+PWE<P0)bc`<RZ{0||d7;bn^zGY)$EZHa;a#ezU~?^fz^KYW)?y!6v@o7hP39jUlV4z!d29Qa9RhQ%H~@8SJ>O|wSH{1~L9U3#e`nu!gm66)(Jv3MzaDyqWqRrb9o@p~8gy=ikfGX7dckqMN{ViveZ#t9nSIZ~^xJAFQgW^mODkN2m0N0wO%Poa9HIQ~Ht`)UY9HmPz7D}tV$n5fCLmWy1-H>2g_K&Rc*syQ9^x_%M-1}a<0cI>7a-_HPNF*U`iNQ-Q>V{kA;3Jld;4NzW@^h$F%&gSG}Fp`JwQ_qF)TVTbqihE7#6(!^2Bp|_2MUwzLScY!It3l_UpU`u5bY7jV!kzn3p>Mg2Lb*4r)xGugY)@-<@FI@DGZ|h(bXMJtN=<@rW1|gyg{q9<)+@F<+)CN8B1*NpE9hp#CK8S3**73T%J#+l%B@`BxsJ4flTf{$>7G=XX6Cor8qJ;n0B<3n^al3u!8mBkjBPk5{S;+1M%>X;-hp{K_d#fpKV?*>2d;b=s*yp*4typW^z(*9$CO?}`Vi;a2!bpnAt?mV*O3PqcuW;R21*XXFUsV37=c5kNUG|_tYsfs7NHs0UEx*yJhWj1){AQ>&se$0iKD2T4NtmRfjA!f^@aDG8;SIy*9y7!s@d>QM9CeA2}MWl=bONFgsU6CfLtw=9w<A~A~L$czyT~GdfF$V2r?@UK8#%Rn_=$nCtwcuw<7MLt*JyokosPYgasw{3Km!_7)<eZTSU24?U15%#}2Vy#MYov4et<*1Bv7x3ctey$`^6mnkOfZ5MA12sO5qMCCDc5;=PNsrT3M3(e-W6=E%3!1DU@NQk1iFm!EazM!*ALsE9vKmMSU_Lws5FXTYQ|hFCI+?!epe3NgG8TNUjpU{|oSf?FUWxYG}718iKwk01`*y3jakoEcQiO#|TA?)<AR#D8Op<pbg538+Q9Z!neu_&giDhSa6vFgLdGzhl<ZP$o%;4BlAOv?_DqbcT?t=^p^>r>0JOeQ*CgKN>^17pbgZ3x}9Ixs~n**hI1EQ6<+(W~$|~DqD+bsuc7p%|-FWgQ~zI0$|P$W{NoYL}D?6>3bPQ?feQyJ%d{><~SCQPB~J6XgiQcz2Fgxc_F3r@+JHG->xRmVzsT-QWV=0&87=|S-HlBy?940qU{QJL7v-J5X*-Ei>Bp73^DK2pfz|;(O6`3>68{{bYnO*C`ZNS(E^T%3cVp;zfvG$4ca7FExb)3X~Y0b{U6i#7!u1v?HQxYMjEmaaZew!q7v}-D;Ssx!%r$_W`2x3&;`Kwi*J=3$%qpf^W(Ag%!Xh=K&%5&R6bcBC-JUBZhah?&ElIBH<wjLZ!fj{vI9LQ4K;s`erw0phB<JFVlyjPqw9;tKS~GCw=ELC<u~ysZD~mA5pD5@rrpZFH_v)(?&(J%ff$yTa<nK0YcN&z7O-&8jEm%=VdREn63x&PQo3F;`#21|$PS~`>#7P{0%}syOrafs`W`hLvq7g9qbaiOPE-rDWm+VrfRq~u&VcN^A|b96V6M^_S^3{MC$=V7C2TR=azH3ZnVo)-P02!usVxUtnQIIRYWBN#NXIxNP!KI|1lVj7R-VJB7SVZDCia@44}yM_bMjTTv>kCR)}A{7hy&eeSb9KdEE7N7MbVeVz1|UZm>ecxau6!&IT(`>evEQ)xYK6>cyKbMTdUo!zpD{AgKIqbcBpv3>%0@PC0M-8e++#96KBLDR9DNwwtw@g?p{*-w<NEA8+Rszf7kznZWr_OvTN3Jsyz9?@K;*CP)B|0xnMZQ+1&hSHMzQuz88v~5qlwASdHat|A*s8{%}IaVL*(dJR-Oj0<X{)L@@p-%(JrF$1+Kl?KgDJyo&F(Gb`}nA^wR6I4eZ0Wc?7|*a)fU5D4u9s{=!btY_{B;)FId61BUb^87Mn979AAbWTV<D-^L9U91+tf(s^`vBvz3aF0(fhkhfagNzyIf@dHtDwNkto;as4`YDOni__92N40@jw%n#Nl5R-z94130>5-KyA#EfegWD!4Q)}0zV=o&T@q2BGDTQaH5|nV9A`bGQN%I}hzT}le-$T@X<s7ABKpihlD;2spKUXrB=fA4Y+|Gq6Je~pbE2TX9tED`SL({w#kUUOIo_Lroc5ISqE_2-3ZpC@QYc2lyq@8u$zg8a!*HnT#JFo?*?bs;l6jy!^fv)QirCeg{%i$yAl)6_%kU~Y~PEpR585gKSm$kSwz_0MSWJPdgOnR1wkepFsqps&6F20eL;Y%;c6h#bTTEqN`kCIN~_xWuVzJ7U<irJV>cD$)wKD_KBq*@HX>$IuyyJUufp9&>Lr!sATXDl_8JliF|@lZsPwH|gU(<=iHY&>NHf<8>!18FQ`U@5*8cM09r#TZ^rv3To?MSX+^{=kG+7+sg(2v}&qZC^`APiAg+i`8Vx^C5Uh_AZOJqTP18qs+R}^5OFc%7U#rp7^`l1xwzsgrqyj{%&6HDXh~wxzcrl0j`oUMMPc$_A+x~F(WeTOTn1dq&<5m1}bNJ@E;>+wviITp1`azL{gWY_&B<V-6G}cS%k=5xyR|I-Qo_U40}wBI)dFz^={qVkSa4^i$ofdfV=k55sPOSK&WOA)6a+^zP;0$-09B6T^_1J`K_&8-4quwRHN6NACpUzU%<d@X=j)5h)g(<Gg_!SE(@9m{x;cL6j_F6Y{iSPxgnYF{L6<NbX<K1M575rkmrVmPqfKRA?j}sJk@H|%_=DUVS`(kRXNhaO72A4A%wO{+SrIK@^aPvpXQj=4idF<^!qiIO-FtC{0i-jKJu&5XA6%>KxP|{m#Os3e*^amWauD%Fsd6vXr;DCGT2^;iN<gf>gTBBB!GFhN4}*P#uZ#3CL-vPryv%!p1*Sp0!5PnQf-Z7phK*Q+0#Vsq5zPJVJ?e%BXCwDN~-*a=j31+grMuoP*sW~I~<y6xFaU<>U$LG8%iCij?gR+KF32bwf32<4DOM5t{$A*IAzj~CZJL%S!ZCZS%QtBmHUg2t2PFxcxAU*a~PU}l2Z=_8PlBDLg)IXdkjaG%nyuE$_O*SGZ*}eb^*P_@887_aN?(aghp1~IWReXsFF=9*mT9DVL}SP2#0hr1d#bZ9#?b8!mH|iN8`JnN)HT7cd7VGoR^^-N#({fGRh~odc%s&u7#Kji1B66@TK87#RJKXiKqf0fh)q^T%}4ovjZdt+JO;y>Vc4D%q=pBYwS=nuLH!1K~Lic8F_r&OiO+Keuz33oL@VZjDJp75QL>>H<4`%U<2Vye_%PrCZYWaU53wh)&K$hih^CWlzcw12eK7U<7s6`$9xVF^>dwEr7Bot!Mk};)N9@=uirv($2icN?Z|-<c?(m8`LP?0|E-AQeX&7&LA(A!II#W{q1jS}>u=$nfZ`t9OW$9DIfYSae!$U%Vm3(1bBXfl7J--*UCX=O=^oZ5IzC@*=twMv${!$H7{dOGf)%e1NP!PUpZ?JHVkxQyl1%vIQ+2!Iq$||n&G}ZCIs)65k@h{*;V9NBZeF|-#v7<BNmvphW>>+X{Sd$)SUKtHimNd*c+jAssf$<~=Z{rqdvfbe(ea?vpy!DBp>bwBUyI-i^uG>v$^iv^y?>-gjSFcBX@j5H<DRl#yz$sfOwY#5l|3!IYScoBl30(tk5qopP;_c}4QP&!vWYc)hJu<7g-BE+^NF(x-?YInAyPFC(6zteS(6rfizVwEMDTEl`U^^&+M(898yx5eu$^%HdqxpyRrV&|uKLGW)1oW<6r+XBw#__an;tQ$ID9GwwF5*kd^kxqU@h%?bx^T0zC(_tLCA}oOVcLjB4E;<ERT=2%%JMg4|G^)OhSOV&`k(g_nl(o$`H8QL3c;Nac8>t;HgkwH6vy2En_qmi{fX!XGmwlRF#EHC>>HO(0fCx#}|Vm<SOYsL;00>s2$iiA@N6%qKNYrzxF;AK_7!g?~kw)o5gxuHI?f-4OR%gG*1JWI^VeZRq^Cv^JbnQibIHID{W8C-9Fi1Lh;Srx*e}PJSnZno?fOTrgh2J9=<G@3#k^{&%PMvGJGuf8cG0?>+~X(NO@odQ+ya=8p+PQz_BP8&GgZOpZg1a9k%m6i8*K;d(kUg%o8)_o{9BH>q3?EpO<1vS6|nqn8}0iJ6VG<<OGb>2+;p!tq_~HLXK!id)*K-Uo}y*FrW&OSrAs6|GF7S&YQiLs!io4NrFXE^*Yu;))l+vQ!on#DT92hhuW{MfiCU)=sI^2rWlurpC*bbG3WFy&fpBZooLo5#rv@)f<r2#oR&#00b98piZ}10H?o839xyd@81c}XqSkK)R{_UiU4UwZ-UAkTNWCi4h|n351%`>dlszoXzU_Pm^PJh@3B}(%uE);}3AITU+#UBlcoTe>g(BnGC^8~LjJ8CYu*aN_R4_rA8Letgmozt!k$p9|X5Kmd?N}hy>u}vMFpTNlPN{5w#)i&6=}SwJg>-Jiw4^eQM1#<2NN%Gb4S@L>E@e@xw_Du`yjlFWm;sp0eLt{fG=ePNwLV0IREr08L}h<0_CgAUsUh6j0q6D=Gt2piI?l123A4&i**@=!u*B_VdM&+Hc+7$zbx;hm0;?H-Zka<Mjco&+yB$5I^-#t5e=l%`vy^M;{i9Vdu%VDA00a*J^ZpGsOEx*8MhRT!w{UiUnCW5+&+p>t_<W^DdR$ZOjFak`1%dcjuei)%7@jT*Md1l%(tWAKRMll3dTg}T&lk#l0(@^|%m;&X;4LI%V>)@RTuDw5?tvGNx7x?(2QTI~#!4!t3;_w(?h?UsC8vl=%{0CBUp$K*$I!w7s&Gzplf?=4SgBR<s?<WeyL{%LY2{iBlgRwC6%-fa&%Y8+LW?}pvkw_nPxe7m+eaMr9tcVLfQ4o-GZUs(g^R0_vqr*m83Dw+Uh%;=cm9pR^h)Pp=VXoX{2zcAfvfvy!poWYz(iD`=DI=wyfS@B3S9snhf2I#N5i+qM_hGtcjg3B`5VITrHvzF-=@I8mzTB%u}IMX7gJG>04*M2JT6O_ZmM`DSLVDZ5h+BMBZ47|b&v95wT$#A?WQ{f>Bz|TXVel(`q?ZKWoK6KWnxoD#ckr@XruV$Hw`5^apKp(wcVDL>k&E0qntzU&T?Z+I@`!(&ANT@q|jkZsz&hQO2xYAL55&ZvI~vIgwPNUgke0a@!Mf6*WrvsJ$&V$F)H3&s;_<8z45?&$oL1P#B>u)X6R%)YZncRgWL1>xXe7eMTJsn5amh*x_diFtHo}Ou>++`oR&kEfqAb&&B1w3WajP>;zB|+RKtwF`gw3Gh>in2SUQgbp&xsk4Wz)3ESWweje*2IJg1Z30xx-z_}Ixm_@=_2!E;Im$};ewDrsYjnMOE-lhF=wE>;a!rUb+};=gCIBpPQhu;GS2-tnXur}!R@CVuQ`OwShZvNyI+Jp>MG-u2K1&P@_)RtWg=@n;ZsUdrH;du9^NElxKomKCbyxok%cYvAEuSz3_kWODXc<73vQz@tpZ2kAg`1eJg_o^P1%1;JuQ*O#3`jdmQ!N{p|U<-Y5#VH}0wROJdR+cRNu>?%@^o2e}mc*|<*DiqO%l^t`rSOK|V`|-2iGO6_mc$6gzo;8vUfPqFTh!4hjVD{3uMpXN1v1^kLzT|(j@bG-bb`tp>R<=VElRMx9hOhos&ucT6xgJv0TvieSJ@uC}Fl2$x4w!YH)nJ9>0*GG|zdI)&^Z-rZ!j}-75+(rPeaFcQH<fAFV$BPod2OgZ>Teo1)?lk)PREsg7}&V}oQ!I;Vb2At>`)GwL#A1VE<Q#>m`VqQ>NeG_X=`S|KsI$S2dQJZJTaP0_?F@LslrxM;3?gq&s?9I$O1tIxf2=bTZGsqFGRmFjBq5_BP`MqiLe2x53sUlph6A)@!%nVn0*sIXsos`49b<kAPj@jTZ26UQ4@KyY>AGo<ZCRW{ymfH_S&?-q+D24chKpcQQ_JMCz_P}EUQmH&DcI1I!mt{W)Z8;b6V=MiqRbyEVxc>Csk~-D+b*_>xzkdj?Z$%06KAC0mZCuOGktQ=&b8BivUe4fCnIP&u66r0S{N%VAbH<gG>}<m5+C4!v&pWVFy$jVWZDrF<Vun!Lu3me~-@310q1W)PH-~K+Jh&=)fe1xuNTfKFRw(`RE;*<Rx<ZA<*JRe)+g1=pgQrqoxy6o%V?x?u5gdxANJy-t9YzrL7HES0ac!KQjbmY1n~S%^-SF8$@ou(2mbBhhHR6)}s&S8T4fH_`(;<Dz)wr5tn~9l0;8~cSOR7I9E!TYerm6i9(Gic7f9q^+(e(|82bY%<fZBV(S1q8qkA&&tn{dO3<Rc5iNNf=6sVkwr(ZdI9cY<*_a(MW+Fbfxjp<NIC7;A>i!5YfepCtMBO);Fy5bwih#?ccelqepE89?MFpHTJ~$15M}M&E(xhqnCe1ibplW+Kq8__6+@Kf2eO)OWH9g{c4f!j6?6KS&zKNeX<VD2KLppfRfkCKNaitUiFZibC;3G>4WCg)izS+587nQW^=EDrc-Si)<AdC>#2QbHpwUj8rWrhQK`Vd^wKM@J0j8w6kF6_5hnj8itw41k!xq5}adlmouG0GmeLqEHrIj9vuO7(LCu46U99A#d1%-->v4#cL2uL91?8~`Z8tOo!ggr*Ka4i9YA=H3SV7KkT|THvEYA=V`TF)eL~#f?9@$y8;(shLg{tDxydA*7P_r%kYwPax-p-A1}ygAzj;Z3@tQ^#qM(sVuwpBT=VMwJaw0T#$7)l>}vjs3T@-RUOcv3(XK(fx8SY9Yn0vA!cXV#WO~5FhW5-52r8p9fwIyLtRZWn-0U0ch@S^Gw6xekRVF5I0jj*g<S>mgxzLXB8e#S@vnlN{F^Vktxu|L@XBMJAA`ULN9em?y*i=8&c5b_GAi2wtCb-^%oNFrAm)R`cI>VFy3M`T4lgGRRK%$rx?*aYbR^^}ox58%ck1GzJ$3FJZx~juhN|2vpr~~d@w58()I>2h5&!XlmIqCWak)@@nyhwBvkYy!e-<KQz=r=^hyHVc7!wi3WX8A1`h5wUj3c!P5{M-5MzOpm<b0@zi!dkU6t;zy3o>C~Rv?N7h#645hznvG{J!s2(c0NUP!(2aW`Y|fM4i<Xsb-7)BwKQOaSP3$QNjxeu&N+%Nf~_pn%r*?heXnrQ&?dGLavZBRM%NO?z8HH#g75#A}TeR)D$%SG<Q6v<VF|Dp^V$N5yK;>wkEQiOEMbVBUI>FG$AH*YBNhgM9u<MzVi_6TGtqGgP=#@TIkE<m1yJ}uqdO4rc}tmz{m_xu+?ch62~|dmE!=ZZ=fS-?uOA1#tS#f3jH)1P}YF$Liv`7fge~#L?v^Xj*+N5tdiok{F(32F*unvoOpFW46K1*xTQjj(sMrWExPauupZ=x$qFEh1{hz_WHL)z$^jq>r!V^n?XH@nQ?3MKyb?hz5aqkgSMQd}os;n-i-WsNS))p~a@e*$AdV&_DX43IP%VMys#y4_E8WBAD4=i#zu~~pFM_QFtbKs{rZGW$;`-~*-_Vq<Svm=fqb%s=eDVtxzB;%f$4e4j(c5HzP?gnF2NY#e+7T7g#2m2S(+j8+hmNXq*Egk7HN-VCRRCPe%4WK#?8;eZfLc7@E83XX&^PD!ciTxv_UY>0Ls-2)b_nAN{#O0E*u5w>F^ZEkL>vNmBG~1e;dK~^oUi^nb4IStL`3R=GM)bprQ#N4d$2KMkPVY6TrJ$xroiW3*w0a5gz5w!A3HAvu`9bnVC@=|K6%y(-GW)5T5!YcK%r%mQ)=4(@N0U|KO6STw~V3dxU;Ew$;^Q~);b}C#SHlJ6aO-N<8<%w{d&Dz&hIDPq5`M0S8b&zQw9iRjaqZdPSp$`ZTXGho_o-;_Izoeu{oq;o;NKRfGJ$GEF}-PV(Wq#`M?N+V;V>kumaQe#cnsTFYUE8n3W7G|8#Q$2nfQ`Wy`6ej6BhT1moAhATWS>z2)+^+;CFVN$oB6#j4ylt|a}Ngf<=F<HY=7mkBJmLe@0fLQ)OJw5;T6$-GdeAE`g8#-BO%&uDcd!Ne<R^S`3V+Md)sd|1Kn#M#C&og7bjPcxo&KXC?Gu!GGm@@&0uHJnxAfB?O~DPRwOub8|SLBPgOW63kosXLd`jvQF<pHs#uJJ?OtKa~(qWXxu)knaG)>K>p*GBLYNAI}gkBP*1(3G1gGJ)&4oF_S)Nrr9_V^u#8`op)l70B=F2<MQ-$baFqI)iDS0f3fMdi41};_n$Rt6n+)|HGTg?PaHAdY>_P8xgF-O((YW<sPePCHdW)`lmnxDGz`v$&uoM9um*Z3hnfx{Gpf4AKf`j*zq`M<oJcqtdmI|!u3(Y)b-L42j;=?RRJC>Hky9$p<o3wAHoAp^gO--<HVGtg#5XsQV25kA>Kx9Kv*VLqYMw>@3=A&8!+5(yIgsmg4c@}jlXztxMog{k6s7HWAMTcXM~T9KsL4107nZ-Vjmw-y59l`o^8Bs$NHHttfz%Rfe<vsdG3Za7a9u@UK~@cI`tWcz2NEQzAkT0>(h&~2v5K~LEwd=$!U;W4oDH>@>pt=WmRTmmjhKy5V*JniZ^SG%(bbP9n(^{yR4tqvuLMR2PnQ&4|I18!pP$*WfU%%6px%xsz4#pfGXhJcczS@%G-+;FPztozK0k^FQ?M1_Z*?cjBgXg?A)+vWGw2X>*8#hoKpoxz-~q$|AP|aLdLP3+5%rn8NF1we+Sv5ucIV3)Q3)k_edp!etl@ZQkH0qa4~`@Ut=R2LubVHi&0G(BozuMj``G?`dPT{x6nD3Zo^8GyR(N5BF40?=29pytLy7WC6KD0+|MyA%WQulO>JutrAE8f}k^+-^RuWJUKb^fN$%!a-Qi!3}#^m-BaFm_TYxRMCg9tCQhxIfarC%|ZfE(e2XbcF^*5l|MK!8C~GJ@g**NZKtxx=-~PCcm0_+fnE0Z54fCn(h(_@javPQ!x{YP^uc4?17Zssh-^3Xl{W7B5P}(dp+Qv7}I?xU)k`cDtLrTWRHj2PIY>Zspl44|Y9{6f$SZ+iag|r{3r9R^N+D`PeJ{@O`&4#pT)GJt-6=DIzP^%H^Sy55s%)dABf+z62Y(QoA=0rgP_Fijw(qq_5bTG|%^C%9EYX4}W-T{mkbWJN+isKn*WJvtJ~|PU)?`%A>|nT54Q79$7MVuy=|3oLz1rhZHZVeC6e|tv=khZd0(jNpP#21VJhCJ?^V_Mke0YkK7=kZFTR@!3}PhfcDnH*=Y2Yc;>po(7}gn-;y#@a9{%oApF-?D%onaGNuHYDg0J0#Y_=>rfiE$8ExRe2?3r0#mHuJ7nSMpfTWmdmY1X=8xCiyxJjOM+Zu;w?ZDV}VF^p1kVI$3VN#Zs#RDw$Zn4+_83jmiOShhrs{jg*TcykGvb&sHOtBo%>V>vaL>IdQv_YPY7XUI%G;xd?Xazrt6eOO1w>cyRlu-K{M1y4$Uh-i;0n<`a?UG7`+%B+3>0Ih*CEk)Jx2aXq&S|GBrBYLoR@z3*6$4x=!8Q`5U6Ps0)j7cOvu-Zs>ErQCPXwMH#jK?I%uOP5_jx8mf)e?v6$Bs!v|tzk*|_0e=LC{*<ARMCtuLg^p5s6=3+3uNu_uWpY79f+u7=Y{C*@FkS@%{vyA|`y2#OH|Hd(gAEBdG${E6ug1Vx{nVcF7azk*IOHUYs-ch{?T*=Y*M!wHhF4mLqqXM#YX?CESP{_I`r*Q51Xe0B9o>8;qK|5sz`)r@I%jc<4Ft=QI;tucTE0TY~$5zdJd25e@Sk^umM;H2CAq_&rfl`yG!GS|cYcG{!WJ6QlDHpmXX`iIB$@G`gJ{IzNdb||j9le5&^Z!7Jxp(!9axn}(C8Oxai!S6bMr>(929+_6F0|$RY=1#xfjM*(qtU&h<M0nsB?10VPnW&ALABtjeUr^Fxg915Iox9G%f9ZFAz3h3NS3U35byi=SE3Vbko?A<+y_#ZbbN98n#-Cqn?7DW3ul-E_YsDIO_^Ykm|E1pb?mxC!`>T3gho@J^`gWAg5Sz6W7Gi=2A8;MWTJ7E-IFfb>W4}Y299v1dw7$h;5*yP(LMya~u;(y8F(piA<(MG2L6Jx#!amxqXedr{xuU&*k$_<UV0**l<!Z^6xVI>lSeY^P)jh$HjD_mC(Mzs){>2!(@1EF^#QB+3p{5E&M3LP^^{;KU;8{^2ktifeQI)WUL*(Q4dmU>Ol+Yuu*4J83cE5vSp;#|0(Tv_)4c1&b?mUowoep{dcjAj2z0PJkd%Ifo4e_RTrS_ODJgLpt`hP!Ld@rI!|0TJ_6k|KL_vA?@L9X@cZc0H5dZbIw@ngSPj?fa4nJQIAwL9X;VtpfBNEb_H0$sIX;;=9v#Iu|i&1jrCoNM1|Ji8hBOaJ_+x1w0Yke9wV({bLT8P9Gir>plpD(7-Cdegb~_<y^(j<JTLnHGOs$5zAXIF^&?wOsaB249WMbe_GV7TtZVdkj+w&`KbeyB%PjA!oXPG?_sXv;n7w`^GYOp6Au*dVf;R#;d&-&(`sNc2j$=XV*=7D~vjylNiQfHeeeAR$v}k&hL5C-p*ym;#s3N7T1d5`BRHO|2J;ET;Jj@QsVNbB(-KqN&PM7zZm{Zf2(z~mhE;n<1K%^wq9!Q>|}jTTRgvYmS=ZkQR~rKt$)@oqSmxtY%_;9yKNfht~qjSx#w8T5yzUN?P;bqd);+yrM@Rit9I8D|Gb)JTrGYEFvsQVc4xM%FPtLvPO7oyG71zPufKcs^fA`mD`L^Swpe6m(|5CHy+UO1m6Z5Q@FKNJozwOfqV4T2T*W*7B861E)v@y(+c#5=YL|=Lq{~^;gE?I~CQq(Y!^lmo?KqjROK0p>NEVo@&<<@h5`8R||Lc`R!!S9bXb&lcDLZs*5k*cNjj~he^EkSBm`eGK7O8C$^Op{s8Z*9KbY9Y>ylfY*AgA=w>7Z2fdSHiLTV%a7^Pqo2>m_ft*({lvsbcQ2vl3VKW+a2cgS*q)91#{Q?g<nIoH&6%35o;^NI@UJ#@caOKZcck0)Yai<uy%2l<bvZBDGZO?ozBfUAtZBt)4H{p6B82b+xv79(|23wzl)CyBw4$taP{8HKPFl06<UxlRy9*7LW(T;b1@>kqFcD1MD8Cvk=bh5?hihI$(4oPlbZWB9Z7<1kq1L6ixF+e}u~7jVL}pb#){H<@x}rs8tbpPLc(lNpsbqlIOU=KXpnwzQT`9Yfzxl68RjjPSWDqxxFHjWyq2A3x&Nm+!ytiL;HxYfoqcBqNnJc(<cnIX2r=Z4PZIzgmsuXUueqIxyDhTPTUIVXz2T6<~hNvD3Syn`N+o~9n=MD*;ZPVY&U6Q1v2o4r2?e0@5c;^r5pWPsHrEM{5G&G0!7@;0^#1|T4MVvXXbFQmuuILKuJ40F<$fa5|5cP(5{VIn9cnFED1;zayQk2neGnpl0!QJ|1;3nbuic^qRc(8V~1(x@^_+@lV<+O?0o+?S0ZB6kQot-DYJEmnypR;^Ma?JgTqemzmHXhX_u>x38$aN^}so<1xbIkQB6YxCA29B$F%IZQ|y$4kt86AMMiEWs52Vr3@%?7;&KK3c9_F_haoe1;XqHTraKk;3e+;Ud{%NuoK#&000KADaoNcoMhuG^#X>mmoq9rRFKI`0BgH?O;+<F!UTv~%wsa1Z+l&hkh5kYc@IRnuOQ%kEaRyG(kYahDxufPBf+p@!Mbe^b>6Rw+I*xgmP+U>5{W#xxHqevdN@VVL(9q=Y8Q!W&)I<K`0|;^Bo;ATNAq(HvE)Jx0u~M2B%M!CaIbxI21+P%*^39J{9gWRPbn{F>6YB&-&$`8`Fm9HIKv`ZB$^QjplWjh2xxeHf%o%t<2o74s=tQ#73oDTPAo}sRE`wA%M8l(Ta6EGMI@Jmt3ZVwm23}C!?C=bEuwx}XIY<g`{p{-7m~Sd!`+@U*erq%?B$MU2*F6^X!Q230q0kY_PcsxD@5d4yuABqN<7Kh{s$H$HLOmsJ(LKZ0#H`{F0<J<OfuEdE^eSq0<UKQFM$*p1G)Pe8rMWokXJc0f{doHxqlp~S1yk1~($I=Zj`5g3*K2tMd-G~GI37?wXL&>;Vnp$%K5<+kA2N0UIueNgUq{C?y{rNe$2(@5MsxTX_$S{X8u-zK-d}yQCc2ww_43)lp%G${Q*9s?ePG4{RM@3O<|{(RFJlDDL0_JaATPVIZp@C`x>N6aJE1Ml;MHd%(MVIHE=a%DVUUDdNx0Qvc|+!v-WQu1M=eIf)7D!=*q!y=;aD;x76hWI0j*4kIl63IrJK1{4|s{@%DwJ9(cIH-Mrm=%{A0sGc%0wt&M)--9R0at$hgl%8Lrwer|-3ZlRmxUyIP&B1;>uB+A$sVj#I=2!r1e&FNq~1om=~gZK6e7D4N%MyIY~+eMpIN2`%3U@-)W>L|!q*eBhfc@IB@&N}p6T8l_*KAuY2J7UGL`CcI%eL};qsQvoYqu#*s))ARX9YJZB7|Mq(&V^Kp8y5nCUj(Mj%cAj~sDnwePx6&iApc#Hu$!MDhqkgL=nrUDebXM-!AYkzTsBcZ;K-lREhqYuRRx#4`sBp@rwOe9Ac<DXASw`KIt_fVzmI8WoQ=WtXNcj5fwxf<Uh$2LQ`HxfC-GgZfFCSk=uZwwP)NXx@Q3s>RJE#*z`?B3La<}q5RA$93=;@NgN|qkoAQArn8Up!lp@EFkI?blK4+1o*ZNt1<SifYmkA2t1hy)Nqs2BKAqR6wRjdmtrU|%S?%{ZHbzODf65M!Vl)?9X?tEO36vDw#D$`pr{RlA{1Z1a}<FbR`3c7)<(hl5juGxkFBT46`B;>JH)Ub_CHjQ0{`jQULV9hh=I&?MApPs8Z-J<2*l%uB>LH_Ae8B4m&!em_M(tZV!k*7u40*`z8WFp^TmA&m|Zrxbt_9p3UG>$JXib$=<;$uok%L6M%xt)~D53GM7Ybzbkgf^px-?`uiT0xgF)6~KICW{f_vTo_t{CCtqsUc`9sPXBbQFKK~7cw)?KF4C+uBG(e=&cQWwbHPBsiW#mbOlWAeWhw_sh>#F73qDH1ZEp^$v96*EUu3<^L_HF*31JH(l@S)2>G&Se_QHonY3`Oj`B03v|I`Fm95#V6UfXSZ*C!s6&#}Vx@fy~#DTT5PTy7KCuQXL`DO;|@>a0$SkgTJkKWIYEypPCm#07gS)n|XAQCSpfQmWV*#rDaBQa8=wC-O<M>dMiTi$vk^GXPrcUn6#}NITEXrJ)?LC|y&+H{zor$f!<`jqhOJn>_kk@F(4^Pe;r1D#4^7yBqZXx?w4S?&d5TZ;FVhM=V--F76qx-@J#UB~Ph4q!<z(8F|pwVQC*p_4RR7Dv);>-Q<uLS=OD5jJttlQGn;ISi%H?V3Vq12KY=DBpPaJAgqwaX7KMn+=p_PTN9jMVIK9<e)^2^^BP7oR5*sl*NS`zg}e{h#!!Ebi$c)XCx2{$$r=m{+P`V%a42Wc?IbdE5Lczq$9_s{AYPL*d(TOGBN@qd%}r+LygSWs3DBd)Os_C3GGR0OnU4Imj6l%B6T@0$h8~kIU^WPa<#SYK54{;~Sk3gVk%ORkhpf0R5mEha3x5O#B_#A0_ET;wlV&ohdiU3{RC19MH}+V9lyg|z@y0qE0C-q6&9*QKh2-Dlh5U@k>FsCLvj(sxgt|qfpBN8i()y46nH{|=PPG{vRJW{|Nv}GC${P)3!InaVT?zjpo;(iIyGQ&1D3ArE8mA~uEW-qELBZ<Z-$OWr5D!0;)D?(}ZWc`jDxxk{;~oKnW(e|F5zt|wK4@WYQ;5jg#4a#g+!~QXr_+llG|+sQRwNUfj8N=ODupyyLm8mrzFQ|kzQLp&^K+p?)v@6HFOei5!ubF=4~tKuh8A)Sz}aoO*vsXVi;=BsS(R!dr^OVsGe*~JXlFZ>&^uL*G=D|JSu~N-pp@l*Ist|c*6?aC2iV|J`=Xr1{znp3{Z&dx)~)Id{;bL$Uey#F!w@2@v`$o36KoZH7dL?W^ycWAjLh=lB<OzC$Z}+1s5=RuffT%Qu{X8>8r<JN32TayF(F}c5s2yJsbkH^SEnm@nF4|z3KdN`uL~+KkbP<?U7E*bkJ~$~Vtc2ehbEf;WrG7v=-IJNrwr_NO6H5LI=WtNz?k>n*tmYZTG7)eZ=;n$6`^dh5;ap_Mx1169l7M-k;@_P#{*p*`D2c^MC2TLm7)J3XGGXGa6Nl^zeI3`P6~oroiy`F*xZn)DCqBj?gRao&<3q<&DdqQrTY_6Tj<pK`yJII>mF)RS+T$%2u<ezVeKhoY9OU-(LxvDQX`75nrda#qG->f?G1pa2KQ<Ws8kP|G_Hf;3my=`-=8eE8ibz8VPB829Rt@$IDfF~L@&=DXgj{1&#|pJ!v&Et@(KuzzZ;H-0|n3Bhhd$qgvUN&L#oJ0@2-~Sku$Skz{@``fx%DF9zSX9Cl{D(R+y{jGnBy6hOd7GOX^6zGj-qD!29Bt{)Mx)@`%VFc&(`rWNg_K1Pm)Xb@fbqZ7?E?$-=TDOdVnfr=RMF1MA|<D*-tq&`!?<gZnk5ywN~C6Dupln40799D?dr+A22YFrrrnuWeTNx{zDH(~5aFs}%#pra`Vld{oEX4fI4S!{jgc_+-?UzvaC9mo6ZMHfwyJp`aY^y+tr{q|lH^O1wFut~bq{hv7N322e56dLeMuU1<m|nQznCRo_#92^}^i#Wa*o0JeDdFVqt&Ktq|b3LkL(wQS!x!RV3rV=#aV`u$*A;aG|}y7g8U9d2P%z<o$@N{bk1C_@2$bZaab;Eiphjtl_egzUdKCadd$10yUZQ$=S<Xx=hEx&PsU?B}N0kZ}Zpc>{)GF^7rc>==!Q5c<LUCPF%Imw)J~pFfk90X3pxd?B0!hk-Nt&Ux$JqptL6m{5u{)XUyS_f~#EYfY?A7K4nrappylgDCWex@wpIXMCGB@mtP}zyWm<EavnmnlYw61OBNbMkXY!0V!v(b4v=Ko8vPE;V-Y#8BrMMClOM>$VH@*OT=lZNyPIHeS)Q2TXS*{&Ke*K(wA~fT`VcZwdgtN;@5XY<=ZX(>23kgPNbGEK|OII0-0|3HT7{08Kby*3tNfTv*at@a-U?{uP^yKSiuvCWqImXEap>Mc8#|Od2*6VBC;jk^cQ`yj-~0iUlKcRn8?ZDoLszL-w_UBbfPgb#Inl(Q%O@6LxKESuyxoM5cw-PlDbYmE^4#xyCtEkyrx}vjSMRkU|#{4R0@Ta4NVPVX2j(VEpD*gQRo>ATY1V$5kz~KX!eZ81YVcE<dU=s-LXfwBL-WL^geru1i9Rnh~4#z{TrA_S`|83z^j;l(d-vjF_Fo=OOhlUHqB)>9+j@;!!<3dk=GQN#-e*)d%}ytDW%{GlR={1`$jPj5#3rqdHrR8%tHBuz{>U8F9htV`2VJ4w_KfZsi6-57ecsN`T3&{!2kRkUf%|oIPt&eut`>D9l*|z#Sb+l>`<9P++`OP8)U1At49-X?x3w*bAOqBnFjxsji177zrH+%J_-0=8%z(-w1pa0dCRZP^!+1;e+1~Q+EKRua&#I`4nzs~31CiGWW3;xf>}{2BYwN+abiePBfLC_buyjAbptqP+P_@+@k3l$*x8(1`(0xa6S}I2P&`f1^qV!AETTwix2sRw=0i_92`NDxUsJLzP)6jtbQUT|KI|EB{=T0eHnq{TWrN$K9yHr$F7`18`^8S*`}C|{f%Xx>y?=Xd+>PgeZBKmi9D@O9MZEk42D)@OR1`ckC*mCL`L4YQBX|p2_Db#_jlUujS%^wYQVTVfGo47sr}Pe&SdQ`eXvGrF4EM3cGOt3?=lWp-kib6WD)=|5%z}$NFI}m|2P+SZWVj&Ct-}w`v8MoZbm7hfb%>0DRb<Gb-S(-DF<LUZ+DvgWDs|u|Um<Wg#7<1NdZ`IhyxVsy#K3A*e^CHhD&8WrEM5HD46u|~O9b>zDs%&oS)#HT4H{Dn3@>{`#W|}0`Z=A7B!6A7D|q@#x@c2zV0rOf=;BYj21;!H%ZFN!vC3$1$EoBt#WNW8mBS-vLPGzAPpf70=9wzd!vQmgVM-z-nq$KJ5t}A5jhXBGcF&gBg`<xy2vXrrA33V5{(qnZzp8)AN`I`Nv9AL;!jFhSQy9g8u_lt%w&iKnPg?1}b&NZNgfwo-Y=s7oA&~%yI8iY<uw9q0FpjpyunQaT>(S)|Y-3vK@7YC6Dpwu&yZfG2N*A}xwNN7AwB_<tBsRh~$ma25QGs8aS;3b=nL|Tfr^w<Qabk03yxq#!;kjfGpkoz$a-iox@ip%2vd6&UkJiOByb+VZDFNixSbi4{OaPH$AJ8kn&HpW51R$zn?nKW5*M*0&;N*leS&M6D8-@W66VH`u&+AhaSa4ra8ql_0y4$IZx>uMeWF1?vSx5&)T}N{lgjg0mK=XS8(TE&Goo;gTfYxg-ocZZE!dKj=FROK;+$=G<J8RDp6uibJz*67Jdq|+fKpmj9>Ves+FdUOec|KA$0abeL5FOVv6f#cZ>417?aoKbt&-2*GvVe2A|HnhO@xm<@Z)e(SRe(19CLVbL7q>z&@i5^*-_V*)-s42N%Vi=Vj$xsAO}X{U-Ob3TPzSVRHF6^r#0z2t|NGS#<kmL}4~rN#t5AiKzm@gGk-jyhU7u&f?3s*<F4qLC)}ncy{5zR8zH&g>7O=U?@PPz2y<N;WBx8>pm|8L49FDBdEpMbIGB;~%M-Cg6P4JYU1dj($Qay(VWpNP#5kg+*j@gk3_x(xmy(F{CrW;5vhiZuc0Fta*cpt+euA|GGt<GFB7*p`K$7ju=6eEuAgHqIBs(tK<I0dy5=!hukYXhL&&)BhsYgmf3ZVzJBqVM*5Mk<gsJ0OWDY=ED((jCYV0a4gsyaw17NQOU;0*#!k(f4a^I+An`i2)D;4cbMwd7hfVrlR~CH6r0l95TW+vZh|bSFG)UPSZDr%S&TzxJqxM-Z4}&VXN_L%iMI;w3?z4Uvm-}_GhwE(dj%0c-AD=Wgp~2{X@<lC`w}*PQd>$v&2vheINH2&sq3#=RCgN6A%T>V14$IF%(~4ny@rl+H~ogdnlC*<R*?n2;QC;`2**<LlFMLG`Ml({dW6TW7#Z48fERA{RRuBy(Lj4%%2#@v;a<L>~tec4#S>;C`O)C0qECSY+C@N!zwSn;P1&fR`g|C{Is|SThR!C@onPEqMUGZ1wzIig=mWfSi;V;^%Ui-?kf%Sn%<93L~ngh3I~9F4c8Dtp6P%bWG|laDT@hb^;D+BecO6ZuFPEW4QG)}i4Z^4M_21yM5No(^9&wAOH@B?phP;e<9BWOIuyS`O<69Xs(7f!xevc>F)!~^H)2Ea`bNt9ESbk6y14vc(E?NuGYO&xd_vETgp0MgjL}zj*qRa=5L8{W7k4ZUX!1X18`G~lKT5w5g_uOqwrLhG($rD5g=_cA9Ob<8Se&Z*DR7DJFhTFg#IihF!)r1;;B`-^zxVA#N1Ruftn|pRZ-kZ@f4@u|b2=3LCwPz9-nm*?^rjqcbZGAQTY-Lt|03IwvhG-9-`u_HNtlcICEP4$J=r%<scA_6=MrznFq4S^sV%Q2V7}HN74i=in8X2|+UX}HloA#GhZ$hbI|F6a{ab>0R-~DYO;CAQ4tJ3KMiL%9C2rsF)Evp<w_g9bPHbo~fhPnGE{!nUW6*uN{9>vr3)`_BS7jtW<VdC2noKY7cHn=>NfPY!tueq_{hHtD*)`a7tqNgGQ7_6GbeHc`PzMzQn5Bp1^<jv6Y8b+p@!)I$Pb?}5G-B?D2tGR;+AJ)?-;kN$wjpj$3+Id2dT4zTp$XfLZRV&UsjFV%RDmR|hVazU|F6mN+=RVr2iM2J{4~jtA2YSf9B<yNG*cv1Fq`J>G>`}`FYzvIJqYdDVq=^QW+ZO$(j}IX#y(b+8VWyHlN$D*un|1dxiQo|fIEvL)oS?Kh#UJOsvI#4w={<*m7qSjdZlQxZF8k&iefB@-Y_Mt>rA5x-@dmY$ST>}a!i#6sA9;2onyyB$*Sf1-b5sVi#t7ANw?J$QtT(Z!?Y61Xkr|nLqip-eh}zrj{HRi%OM4-u|+`VoFvgA=%<ZpllD)OqKJMmC@?!2h>vM@$_>`}&L&hHR)e1%)L}d-#*7N=Z+d=xpt@2HHD13l|0+ouIYbwUubAH99k<@??!cU!fk2h!$G1;in2B{TVZVduyJnHVBT!}cL}Tr+G_u4$+L5Iq5;Qn6&x#8+G9@#Itfk}z@<pp;{EqMIGISF8h`B6cL8Gs@N$>@AT{7=*BaFIi4iN*nVcpR+fF}i@rncrb0tFg?<ojlw^9urhLp^<nu@(;^B|#tq<QotdpVEd1<oZ8?mGC(^KeFCN^7w|QPbp(N**7~fh+fOgFQY+D9%6^y*jyWVu*T6$T?MLa(3_dUaN0w_o27{!MZ$ZTKGp5Zp7&hU3KsepqgNDBy{hhz&e#)WXg?p=bs%s4THY2zGe*XvXIR>9)mAq{1Go80BQsOW6mXU4iP9jot7NpIw$q|MvoX9;N^g{(MeaDbsHT?Vi$Ka$A)CJA8ctDY3FST%4h)@%B}dGJr#CvFVdYE%2I|=I5u^=gbvG3*&=U2_q~_$Jg!5u(#$>!{CIS}o>W|uUHXbk4GB0t>7TFE@R81>bOwjQumXzNxSK^x%UnN1?chp1x?Hh!W65#-tQDr^!o&k2z;|*T8`((X8k|(3RYp2XS!SbQrPxl7JwbtQdmU>)N;}2TO_r@?~NgfEq02HblF`t<rQ?CqTVG4K0ESSe(0aLk!QseRj$HDQ73HPxbeY0I5Q66kmD#b-1pqnL#;c83i;dRxtK|!NEnE{=3ZxV5&|8UCvlEV3|=DsSrfZq4)7{RWMpiKN&h9(1QIzQqr9#i}7z5$S^@eHHHP%hOEya71ebdZO19ZR@cH?we;fevis4TS1)jTJc(3={9Vku{zwoqA-Wi5(Tj83}g#$}mL)i%Xq=YAJ+it?JC)+i}!ernKutBL>FPNQGk@>|x9mNkaO{gLHuDDO895UEBNCCI;)V4pZy|<uBsV)SN{KyN(D@$QaL-X^62B9^ax(s<%=-9gw6>Dz1=>k-OraRu;I1LiUDo(3%yIG3#L}Um{#TU`>exeo8apXs5QwpMywR90Ts36>dZd<VM0(wDFCyMvjn>f%k~74veP5h^dJJqL9;X5t5|TV3haoA8GwzHY{s(q)D&nR(h6}X2n}q?03}|kB&qh6+!w@+XO8SO4@KPePsRc35MV@u@1o5V4d-UXC!@G`s`=vKw;wy0V?e-g^8cu5psX(>qWYWpTmk?ZOtanFz%p534X%Ed(ZG&)0zj#k?vc9%>_zPAx2vCOqMbdF|w-6@8NGN_h??*t(+$A$A7GgpLKVDVrF{#=^^dk_Rl>P9&?tvw_zid#EYUkgzwV!Kq#(uLC4!Ok^!%t*!a7BSuqXwDY39aKMieu{MWHJCSq&dek&<)vHhm%6`XlxnEQ9-+3Z6Q*cn%D;XMkP&_H($6!<G55=7LYGePk_`BwrB1Q5LmO*dgWLc>dd00fs&zj=r!aDJ?Vv5TR}dX!=%0y1kRFUs39m&{Zxgi6b>MPP`hn;w)!^F5RA<bRbU=WtybIb_>(?1PfE{qfC(gq-xD7}GVdwF>lj^jUm$9IB)sIz_Sxj+5X*!}7LWyw;+{n!?4)GfAx6-y9oMAB2^haH|rJ@Xim+#ZSBfdzIztY#ri(2&)8k&Rq4V(gqG#C7k%JK^*5Pox({!)qYT8d(i;UkUL#sObe15utPbtB+P}BYdeobm}z7bIl>V%+Y1p#-DacgkB{Y1=kG(ahB<BBI{SfU@^RW|B$+tBu4oxT;~~={=Xa%9CAELHN``-Mm5kLE;Bth8C5<Y8egs}u!W9@?S>n5u%{%xK{1>PdspvM&LUHV1-9ar01Mu>^F3T@pi!6!kc|TxFo<Oe4L-02-8gI5^g^`&(&DkMb92?J6Z+j;c1V2~squJ_JCt?d8Q`}69fgp#+!a^Wc$zR2hRTptU@{wTOJ$5(OsB$?nah1>&t3BV4LI%CsKQmOPZ?M36?njN7W_>9A7`E3VE`dI>545tMLTkh6Sid5U%lSz*oz<Z9b)vvtZON8Q6dWd@lWPm1oP4E@#%CBPG+U9~cY9fq9gv$diSVHPPC;l+%dEN*(+w}EGc#*Iaw+#hA*ck|B=+ijp%iZk0OMT0X*JOPs1`|o+dV_}cbg-?PoJ3gqB6RFPXCXq4Lu+dbk;e7nCzJ6oh&DkA`|BOw(tvzT6<OwMFi5cR#Izzh}2TrAQBgZxD{VQ$#IM(JuwYvTz90Q#O?Z0MT{nqD(eKA0dsdmb@-!cfE@M-WkdnS9cWB9S|FQd(}k*ZA32`>l*(&ddImSzsuRMZv=@xg0kYkQ+xrOd9Z>7+9E0nM0>(n*>Yanp0El^40u_U)w}8iHQ1bXNz_}LtL2#K8r!4JBZ@?=#8A%{E(=3*71w#)crK0y2$Fv1kpgrvn!}bnc>HGs2T0hn<LI730Mx>j4O<(t-?Nd$#bm%1KDp&r&VErL!{U#!{y7h(lr`qD~5$tj$z@J#zig*ME<7+r1f2YUE8IkZRlGMdke12qMj8O%!1tELOInHBr<tEGj;UzTdDd`zA+eoujPRGn70EEmOWHc9mBS3EOl2iI-pUoxy@4b-zX~6@lj6qjcft~Nr;Ygi|6)_7}j|fj5Zx2o!Lu6RFq$rLLN7jMJerKKS#87|Ow`}Zid$rh2$g}%6!g=VZ%FYiiyVR_6So`elV=Yq`#6JxQiFbS9g2tRgCQxQ7KzASDx2iV1)(@}X8!Z?62BDS8!ljI-ur<mipjS@x>=YEt`V@}KEX~94F1G{3H)lUl=JX0eFrtbJ`&?#pPBR>|Y|1a3hu%-+H$75_seArf%FoKzzRu}=D5Y*f!<3=E1sxOkbbPdpW=h-8__(c$w|PDfAy-<io41foISI5!f#nYg&Na2kl~t&)lDyu=xAB07Fh$c|3R8g`R-;oy!=jiEa^Gm|@>p&!%}#>S^{=xq7^)cN4w9abkOJiQh=(*L3hylUjT#+a2z}lA(YTF1^JZ}oJ9K0Qu#Lwgx~4@>!l8A>CFC>n6e>`r$BLb*{3NQHUIfvWC--e>P98IOch;Tqy(@5eR;c!`Yrf0ALPr0F3HpP)A(DgqJ44uh)n^V`-fPhe&`C?}iXnu{VhFQsC&L}2*Ds0H|1E?2yXgLF6Y6J7K=j-*4Pld>;i)LniqYBJJ>(&dJ;)Z6KPS_*vzXeM7wi{j-tW&|2V)_*dURst(~;0`LLKTX9ddK(5E|G`naPMcT}vP~>Mp*G#V~-a^|ocwi6=(}&ah}&#9zG7=3we};fLybvF$EGHur`jIlvO%Fh`95ZA6k*!TG_`OdCs4pjqN1yv)vNS^O(8)>Fxr*V$EKv=R;GU}_99z`!sd*j&O6rikLX{|@aWRU2!-KIT<18^4Rg3q2f5_GaBC|K&cU@1&3ETnf#mCYD{woP08!_2H(Wr+=Vun&`c&=ir)UY?D*>BU4s%@tD~p<6@uUTvc9aIH<6GDV4lMSK&yn9`Zvh&<4pw2C9XEZ<G;K6mQC5UiMWdTkMrVH(_*^Zd64EPnQ<Db<GT8!`<DkJRvKC209U^AB3&mZ29zq|DJe^n)sD3Ao)o8;lOG4&1RU9E#d#+I<0MG`IP&)N(Wn5Fg8A`<x{E_jwo(s@-(8kH0B8y{9Q^TJz1Gu>Nj|D5p)P=9<`bb;?=I5*jP)PD#%&#Y|RIH;?u}<j7}N1EGZ4oG9uM-?JU=7Ay|CzZ4lGlVE2Zhwc4P4(cEC*gLt2^8M3^y3k2^2=vt&~{RaCd0(8}!52BRWj{BnJZOyD`(o@YK;bx@t79A99G3*z5lG1Za$TuZQOqid)Po86H&XG-K5To++F8w8y*U4ZebWq*|$u$;mZMWX}!lG_jiYmK+!h$J9XuLykeaaIPyYJ8?Ckt;xYZb@irfVexX0ngjagm*_VukX(dO<V7WPYz!jm%+ZB5i06fT#BW&ya@V4AEAGP0FCLTj9NFIS13qopaUjh{BGa5Ju8IGdP;}!@J2ieZmiI6Y3`Z47Q)5SXx~jRn3M4wH)7D$D)y!zcDq}k9mksAx~bsZqL2Vdssv6!I05PxH#;ajuIA9^n16?j$fp)?mITk<dJ5&s_hHdrv*vZA>jrJ13Q?lA3D^)rLNInsJoRf$<AU>f7omChi8W~^fZl_3nO`+^d3l-cs%*MzR9Y^?Yh`e+!!uuU2+_*r3kflxknKLAFaur@8A?D_vj-fKcRK^`Vc0fdEA6mb&c|&*)x6Q;@9A{!%Dk=H2Sd@3m2GjNlTjBm;BbRj4kKV38shvN#(%yoLC2JaH&|b7{>uQNS;HK0$y%9&2)aM;aHPimzHkNtd0H{Zk4`MfuoapMecMi&4tL4V&nZWbUmHZzvKBQ7Kj}w%$wbad1L6~fpJ<WA@JfmaGk3-L6Pignw@kDjq1<phSzTz{<s=0j1X>tgd0$rtuVWwaNg%!BR%d~S80>JpG}>y@RG12uj?*pI2O>XU3U7MYXib!C5O;tx)KE_StN&XSE43G3$sMyLvt3(qNkv1#Lzw;=b+Ov1`<0i94d+|V~$4nSO)q)Y@JvaTqfu1cN~xCL1qS#Kah80sBaQK)sBi*E2Eidftp~WowplKQVKw*DAf;eF)GW&sC+^0^a{y(Pt4wMfc9SA4%_ddy{aq6=gN3R_LBeYjR!lje!i(H6y?26yOnlb>HT>x;GB^+^xmZe;t=n8%)r$QzR*2c)q2{(oV=WMx|TgFI$+iGmU6;>sR=pnKRfqZK#4D46PUrioCVVLg_;#)?N(aY<>Yv9V4jAp_mjlPvgv?FrK$+vq}Jbx71>f0=sKC?N>uW(-H{3VvF6Iv+<sFMtt<S^72lBWgi}~0wbw{I)$}JSW}PGllM~@5a}4RvPOxVL;tgF)>hcvtjj~q)_aJU`+A_%Yc{}GL+_*|1e_W_Mu0Z6$xw_>XWKG8ZyOgYQ%v$qD>XUE}A#r{eZ5wkN>DcJF$8|ckR6VT&0DTRo?4oWNWf2UFWyq*4RI?I(YhxIVMs^?y)iHUwyzZCqr^ju_H$N0qv+n}gmreheSA<<cvUNdzx4sI-lPzjlg!06wHy>8!xe$DZ#dlk-P%=lRP?;9UO_DM0tNW^6;PI%uJ{#&AV+Uxi3mYWJ<Y2qZY7F<`VvHy)QoN9oc$m?bgv<Sm%cnH&AC())J0c!<&CgN`8QcFlhxQVXNNVw6<w=S&t`64grxg~#rPTU}8mHamK(AUNYb;ZAjws<7ad%M&1V&%sy!Jf`2W2MLf7R`?B=(Wm=7VXqy%VUOnw3;rM8{PX(=^lgfV_o%vLL4lK#|cdLPge=IUCDJvoyL1v)vq-e&L6g0f(KetB)r`!V6x3WEe7WL(mohNK+k^p`MP-wo)4Ra5~^3C7gkhg6#)9MEq8JrRdnK$v#D!#A-*t%UwH--N2RO5Zv!V{y46XnH$@n`8GPIx&}JKYgf#fp2PLv@h2J%+B`FlU>52aKQy|#gL*sz$(^2E;5;We8~<{D9%noZRKpgg>N@PHLirt{Fe&+7&!r1M!LLeADyOWKl;!l+O3S%85UX^rbyXN;u0-@N=+uWC`-L4at0;3eT^Jo%0VId)b9ha_;3>W;l_Uv_>>gTS8BjYu>!Mh*$>2lZC;PnLtaC5=cG2YU4_)9kHVF@f;0?6?4*gqJzG&;X9LY!1s<1#$53&lmSC{5nUuO?GRZ#8iT#*}y^k5iN_yiJhixx9vV1C1xM5-)Vc)4F^#LVnMQ`V;1ropig2gnM(dMm(}<hWp_S97D^!qhDF$YdC-9O}9kW92Us2fJid$a;Z9xT)a05wJ+$6Y%SjV7X#hy{&qqC0KKZ6__^U9(sg<4+}p?1BxJu4=K9gBe1eh5t@azbSPP2yDu5#;B1naOrfAJXkpHqo3Qr^Rc%Kxw7-8}ZP0<>q5LC!6~r=Xo~f039N2oSkYkljVSS@0UCF2aR|f_GtGffXgX#jS|AVe?2?MM3?RmkTKC=c(R8q<pIeh*ZREm+3HM3{m{3vUBrpgpQvJ4h02ylX?v9Yh4TeD_wpPjVyzF_WyYM~_6_R>4*My)+E@>I1p^IQ@~XgcxIc>&)?Y{-0$2@8lyYaA9I58iLljxcU&HlQLRB+D#GG6;d5XB)^ix`Sn#0wbAjZ}O#uW%Ea+*(~k<7Z=p(^Y(&5V12%u)~zsFwTO%`x^##sT3tR?yA&GQ_x!3KT9g)dV^yYfMa=Gg&QIGVE^k~6mpposK)z;+%`CSEJ46{$yz-i2%lK&`w;jfgj}r13uybXcOkE#2iI&fH!Q`mJL!&Icukd`Hf(LgC8kZU9bNMa0TW*2Rq9JRVC0u>kJLbsM#vvimH;TRXhVA^Tr3*p=hU=75^?VUW(zC((#bkw5FF>?9834vlMXk=_^_eKh#so>T*R4bTu;>6*UIZ*I;_;<q#=rSRF&J2bjYuN?+*~Muj6?81#(`gR0q(jDjZ<3|gZeu+!49*JJrA1`Y4>zI5BaNKmrH3|HUHpR=_}TS;26ayfax}|qvLvo_pG#c;i7L710R&6xu+j$)WhiMH1Z=kw8~94>9afR^d20_6r63I<b>5mGhEIg3+v$JtiLSqb6>>&gb-y75iF@6tqLg6?y!>T3wKC<9|e*it}|%fIDejRQb~Q~JAkkF7JkKZ#y@M6Y$hs{x$*))%vGSKky!`@gx4k##acNNj1&HZ^WoGg23~^nkrT@VfG)X^hAVOrp^j^A*?nP`53)df=V_Qoa-B}=qaX<IL#^;*Yfr85MpZ>%OZ-_k(ehpf8}c$6@Q-pddlPa-9~dwl7Qp_~Xpq)|AfEyA?sZu?CRLivQvLAWa^B{!OS<DM>?DJzXP&^~dKuE|zBzEr{VBD0erX2{Op_dB9xve-v_0J{LS;(u{9?NbE}Y=2Ll1;^LzQ62Nkcfx5c*O}+#9}J%~iM0RVm|ga0aPsruHsZdAq9Pro=#8hOeY?HNy=p_81Pj0a+aGBZVeSQWZI6P(`&8J%GS4uYn*LH`|z|q%K>dNtUjC8;Bo**sKZsdAw4Wwyg!nJ)AAm+<dU`0?_EYnPp8CipT1wEe?j5@Es+gFc{*yt0<H@OG^&!8zU2~7_t2CHxL{1pxcGLT=;ys6_=N=z+&4~2wKpCN+?r`Ae{;W;(wCWBwXM=mv~gRG)31mD{aqEQ)7mS$WxcYMdqOSv4!(j4TnU^sHi^X^D)1wabJm=IM{DtzXZH-i<p!MvlhTr6%A!wNm}LLZO7W~`Z6irm;66}R8X5=omcVBahO4r%4v1T6n4^ocY`vN0vvl=@1~q6=JG-R@T^7VPp*e&oEH9lx(SpOI;zm_95|O&Ra$Njl2(NOF&!|aCIqHLu<t_uXTfKD6k9p}Mw@N&q_88eEpkTuvX&0KlX>Be#qL68=`pj3;Ju(y?nv&cQXx)@Z6d#yfAe?Zr&JXxH3>hc#2DF9kvCNp;CLFckgt!}-4M4Dg^X_g*N~uIVpx0dJA5^ulrOYUu}X>Gdn$p5s?;6Ps9fAv0+Txg`)X?!h=wa`L5N&JuSqEmm?XtD6bS&SwF`N#0trcQTXAj7f_Ci+)&tVDV2X=>&EDBi`)z1LPLIp`#vu~X+kR^~S*7UXi>qJwmLWl@izTaJhJY;ZvfgQIYeB<07PAo;+Q@m*{0Rw9AAQ+1x2oKmHM4wH*BXwJSAK1|{sp~khCn+n+-zXiKdH*}ogp3ec+wSDUx&-f!~_Fbstx2BVDJQhyjhjifI^yniuU2O2Hgi<+EHkBN17TX(RUf5M><-3^2H=K6nWZ>43X)&ORaNsaZ2f1<uGum4;7L#0xTHyDT8l3AP7<B_rNWgtf4eKujI=h+&%?lHHjt#PbJGgI<XOG)#<2k?EdN$nMBSwSbKe>K|n@+;0)`Dup!KWP2L^}ORPS&%7nlrn@_yCt+#H^9UIVrU-D3svqvnRyjJ=Ob+!yIi%)m4S3hchDD9nP`!<B!d86Nj6Z@)rJ?xd!X#zlmuZxZ8CPmdn!uw6!kxiv2@Bs?`*ueGj0<6~QkgINNGaQ_E!%F82fqK+4I3UnmRxO*({0kA2(76Lji~(JLR)&Jx7(N3_St-Hqqp-<n)sGQ&?4%kUp^7#dE*+oleF-VQ8Uk>32?xXI*Vuwx&FMO3WoIQefuFzm?=pI1PDTUT*eoOpf)4Exkz+?#zJdi3U=W&OALXH<r<l8^)8vMz_io0<?Rxa((AgLK4Aa*`0(D9Fl~U(%UJp8m<Y@#Q%fryUO+G~|GQe4YdSbM167wlI3Z-`V$>p(cqKzFd{geJm84zlYuIfD!CSW)#ABoHcnh2_(K48rkTCRy#NN1qJAS1u&Gn`06kKNz?$BwS?n)~{%GT5siALwT1Ve|ptDJBox_`Y5X?U|A$$Fri~2=r7$zC8;Tm;S3^(ecP_B7+`IH&Doyevpv2TkxK>#*Xdrk>Gec4%J$c4#wIEi_VhSALx16$LQ-`?mr1{WwAs$mJdAx$bi*{D^mo_k<7NZ-TpeC6i?syoM0hZmL$XvaJ$utA$%{s*2urg$gF-GR<M!7p#xnt<=hA$L=cR24YPPSgmpQ3vS4bg<lH{=oLhepz-5~{OlQrrLB8k?4W8U;qH19D|5c|G*9Ow_ZH1@|;(uuIvxtZa<te`(EOirrGRifbCux`y(h4k|Ax7F=e#KjjJ+2@j4eCMUag^yDtzJ<~onjy;5%x5h0o-<2XiL`uiAmbqRk{7YTNMK2R#hfMEEv)=RY+=OuJ!jwPzvG%+5$>a-#q&ah0ei2dmwLf?Pu`J)KV6@wRaRT)_HSx+)y}Web^x;T;86r+VR3<W=#w}$j3dvW`n4Y{7PX53^5(#N8o(|XQx;<PdVW~Q}T~4`U5U~bXH8lz;s3_&4Q^rH($IUD}vy{DRLabmZ0MFu~QrvEX17eQhYM3o!N2}XV9+Eg&1dB13PX4&S^3^rM0CQAVXAU6=D<<pd*CtyM!u}RGry@b(&>T*2pEph-p6XqInOrHz{Tua4Sg>XIjcPIX#<4M8^msQ*4I$u5jIF?nw5du^ni5FCq$!#$PYH;wN4PzmP@TYu`e{&B&9FD=6>)nc_*cNX)3cO6FyRyAvT61+<Bg_;_U$oGNE$rV-z38vz1obRTjIXn;`Zad+rNz0KiXIyk{*8Bo_reh>;9U|cVjNz|5qF+yUG+mHPaG`luBo3(fI5`k^0k@QYM-TJ)9*eq-qeZ?UvxrL5mE$OtUnWVxN5(teV4StifvocbltGGqwS43Jg1HF$V3czhpc<3S@k~%FS904sHce$Xrc5*8xKRqxtGfnfKdGiq``Bv>I!%z023@<gnO(ZhdQSCKtbueDl#g+<ZU9yZUMjd>Ju(Q#T$p1tI@Utx1D01jWP$rDaen!P2Nl`sY_)2q`5$O$OcMcykOhX}<DB-suOe@$GPfA_U&4#VZ%PPtD?W#i3kHhWlT$1rxV$In|ex@L4X(O8{gs09x`AOlC1gyWigGJq-IFi0)s)!`2I2<09V+_g?_zp;fHINsnS1}g_FSkOB1Tj*Wc^~$~D&8s@<L!8&)cPlBY!L$D2511cN^Ug~>#P5~eW*Y=^8~(RRREQBn2l0?9nqyK1!vX=Dco2^w%Fyy7T0ROAYVx@Un`PzO@}}HxD9BH-<1t$oJ+;s*WDw$W~_Rt@JA(q!uC)qk2Lf&pQR?YXZ6FjOTm(oJ<xIkFBB^G*sK?i7gx6hqn%P7ZVihSq7c4hknyO%07L;cMpXdCAEQgWbe&4i5O~q1lSVouu+T##t3Ui!&OtKg3v~98P?}<D7Fy^txk5m?Ti6mou)G`2L|)kCO{66>g0i>+hbc=JS|plRbshmY2L|U#tP%V0#Z6V}{u(8vKqb}eAtfnHSw`JRv!JU_N%C6@=QyPyNfqTnmcFROGpec_rR81-zDJ^;j$OM8d|Cned&CtvAaT?I0F0hGR)>TmLJEWMK!fO`fo5R6(&O`{i+w0QBQqPRtZ%QEQl^wrinMYQ*}g$m2S9ZNCO!c(0c8PBS+f}47!M;_oX^8j=An3a^TxG%Ig5GASZ-|G&})P7eulFy9c7{FR2dA!ul?p7+`TT>8$jeeKUC<u98U7;ZZmca#)X>fRUYdzF6@Qwo~U^mW)pPLR~uuRqrAPb`#Gamb9$I<3nx(8t-A||qIf9gFh7QKAZIZkhT|ITh23#;p?hb)E{sXO*3OLC&F-&L&dsn6@C_>zDh~zgK@JDzYgU8dC}e8DWD)W{1F7L#cTd@a0+n*BaJOA!e6`q1rmER&w_^)CzHw}YgR(qXe6z2L+xj_&Gye{wW=L)ox7ReSLWhuj@*wM`sv<CoL?=0~>N}_m#^>f|Oe4QD*uV!fj~j~_cG!%)RyrEJqxQFb`PTVnlW9?%Gv5(nHURV3MtS@8usk>!O$Nf4v9Iku@8t$P1{wemkS>*lDxX@IE>s|FkXtil?AyK;;@AYlShh~<bT~nN-L?#6fJ_sKE8spuGFn0=?~5Jlr9<)zR<D&#dHZok%~ScGzPsnpeHprS->1=iXN(%X8+@KDI>@?GZ)Da>^(Ubb^QR1%*>A2ghuIyYU4}QB{Q8NQ^uBvzb*!r(>8aY|$7z?nDRkBp<Ive%7#!=P)Z=SfVplgU$KZTsJ-+92eeP7>yw)5|26FGjYIQtrHsTt#!uH5!X6y4c8;s2}%={*Mzx=8$_GY8E2VLVde=P?XiJT)jz2?G%dX2>7&NhE{<i0qy@9V#13|sdEy>aV4l8IBux*7Jz@QGq3`M(O^DsM*H2$PRr>%Us=>=<g>#x~mT8am_Hymfl<G5lxSZb9#i8~+#>-|Rug)oT@^xGH4r;{+7T5$WP83!nz7D5z8$a(NU~JfBbk03A+vC?Ubm{q9b?traO+g*UkWtaSUWq$E9bE<0_@HH`b+k0MoA9A2;pF}Wb|Z~xYGx2_OWB7lR5$MC^`q2r@9#^}7cZgn4XqqABiuswB;UGuxpkpjdt07Z)rB}&4U`^^a7#~W|Ec8Ipk-<NgbTEM&L?$bHrgoL^FeXDOXm;wl<{q|Ra1(c{-izyFPz&Qrt0Z5er0(-!&2bArrGc=gM)UzMIj1a;La}R8l<*JJ`J%25>WYlOh5?v5JDA6La%)&+>4s-;PBFz_%^iC~|%Fw+Wb7)<nMG_HN(!^?ER2333VrptxMxy>6i7XKjqnx`c(KY&*L@9Df?&)RZB40!%??MH4r372PWR2NMeWOGo^`>;Dj}F^zT3MaO)~Y<M(*aGOMgU}a^%#j_dL87hklfhV2o^$mQC#~lr+bl**QH~ca>{GMCLoDK!!=#f<US;qe%d5Wqz$J*wO8FJ|1FuN3ldBR3`_zDBslP3YOpaNO-cZWaBXM+BO;Q-G$aSjJ*$UN>K~J#Yp)Xm98bjbo5$A9ImhkyTG-$w`?efMI%Y9auTfIOA>x1*=glvak8hkHAfZsEG`YH`7_e=y-C;N~gmLJsojS;tsMKIAWKq(B95s0|*kWO@TpVO*Oo*QLl&7q0YBY+kSuWWoY;&j-$Of0xC4m^#CI({J!9EnjFb<D}ktn{+dnxU@G$_gCXF~%-`fPM`LuzD5Bikq2XZqM+OcH^JE>Q=A{<yF1QYSrmyX^nk?j+MMe_FlJ@xc;oEPk%@C4rvXK+XK^qP7*AE_YLo6}CQYYj$tYTYqZ9u2><8VcQ5J<x>eIi>}X`zdPmAAJ*?&tWZsH>j9xc_YM04k8-TEcKbam1_TM?KmZ^b5s4!*iA<h`aUlBv-OI(+BG&`x!yt(e-Oe>Jkp{P+%Ysv!qlQDj$}Dnc?}s~T%F-u>RZ#H)8fCbLMy7~pt3n=F<WNr<e=J$l0Oc}@Fxm;f`Km-4r>-WMljx@<PR~sd4TS6}6zy1g3c4t=71yDLy`C3oRWXyuMu}vBY)Z9E2B#9&G`L`4G(rp8rhZHI+gVV4j#3IqLN9z^xHUB%t0FylGsyY3XH7}QcO{C+NS9u>nnJRIbgEtC4C}petbj)4zmi)a(nxw@>`x5><h`Ip<a|tZ4ZRVCRJSd}BL>9>uy$evT&9jE;?8?d@^P}8KTH%Mv*;Rjvs1K|*J0U~Cu1&^G%@5rlo5jjV1*1@$n3|$FFNCzwffDq$zVvi`(juA3IUtfD|Y4gtKe$Y`%xQGhBib?A0p6)D)4Y&)EneJ%{tI%hBTFaEIMKoR^+|-idPOOR@x?ON(@B{{5F@+r5tgRi+56|tgTWZQv<k`_kIlf_`^*Gjewj6Fku_ILg^5Cl|N_YBOn5!A^=EZ0slEG^Cno0SU^dArRRhJqf<1lOQ(zjCPD+{p$HP>++|SYq8H8DVVybAn~MIPn)#gJVXT_(J%4{r4@ZuSlh7Oj2}^4uRbUNvI)oJ>yM6%D%OeUUaG%4}Y&mJLtn}V<pFBF$N-uS#`}tWswVF)ameoy%@&lKzhQp6wc%GwwqU*Rmi|YKp58xscO~>Iu<X!gfkp;iElIY(s`0<Y-KLnE8dsj<#7nIB}N)Hn}?s`_SIymgQDP~%9v$7OHHsUBAyP9tIwcN4`1Nc8fqoVv&8bE|7g|hmNl-r%PzE30=k$t{Jb$+M_1D~LXb$T<=Z20X!)AIIL8c7QOmiCeYVK{$1#Oo&2SmOcxGPO1FfFN;*m>EIjA0pIc<hR>HJ+0^D^_akA)%t9BSD=*a=_+IHNm#kkhh`}PCrxWodl8;yixFv0kKv=-PBr*6Z=O+Z{=p4VRi8ZwDRJTfav?`dtG5RxYcG2(WMI<aU(D?~uQqGRnm_r<A?4$Z<rX|ap$AKT`=zG)$k#pTLU*ixG)T|-0$JgY1Nn|xM=PCW53IRqCqxhiC!k16ynMl0S&rVZiiMf`RM^iTTa`OY!fwDV7a=O1!~j^xGv`nakJ9b2@_*_3Q3BKIv6RCPlb0jP(yKgydBt67<e1iyhK|+PWeIf~+Idh9h{Z*$4?ErvkcHe8mzH(`KmcaEF}Rqf7l@nWq$+H{x6??es6n0|KX1DX!9qhT7yn+fQ@`>6s_l!P$_@2&)^~KrRnl__dYC!rydKq|F;k3-qy<Y=YU&43%W?eo&x)eK__xE!?wF6+gsXb_0qwBiyYqpl_G((*`9ON>eYC*4p10qh=X<p>pjW!`lXFr-N6I=-F_fBLG?xO%H@2&NRv*iU?ugY^_c~aEKlRB7X?p?Thrpeoj6oYjHop$~Q$P;##fT!kGiNwte`GzT7KHw)4a>KfkRm})YN8Xe8M=$#a`7oUIC{{l{K{~&h$L-%JgfY&USkpTrJ{&FeAD=-mO9eGK(>&T-oG!scVyr$oAv4hC!+pU4cWVH`D-QD6#`1UNMJ>amKXa_B7^bLh`0jeNcsI@rRPnl(>q)xC(@yUF?yi=VI=Jav+|a-VH=AskQj}RO|U0(JdV}r&sTBZ(x7Bef*?;vq0k!C1p<r?Gljq+dx*-d@6^hr<jw-`Wcm@MD2MWGbg|=AqR?1eD{(E4!iT%-VSZ6hadgwAZ|F5Ug<I@%r8`uqij2R9eFJi+LN4k(S2zcAA^0^NHKA`6QPzS2vzj$E1Mn0n(<+hr?SD$W>pllBST*xUiUmZCt=mj-djS7K8?$nnT*RKT%ODf=r@jL$rU79W9Ce(5-4l8_Q5ujn`#AsQVhb>cqDw`|7%1Ni{ykAK>AHO50JfyTfeVd9Z1rsRvg~>ldHGAhT$&W$Axt&b;BkLCU=zpX1(K85tldfEcql}$CosI8+lF6|_#ge{Ek)KmlRH0b1+~byMf>vK(t`*xtPQmOr?Gm3p7!X=YwODYNr*8gF4G``mXdB<466)=WnOq%?@?DQ+g&L3>|Bf5@0h6n&4Hp3>BCpDn3@x#mI_AR5V;LTb=lZ56|Z9Bm|<Zia|LOf3^KzgGRQ@8NSS+J7}M|eb{Kcq^Fgx|{0r2|5tIeq{e*OtBwWaz_&D*STjEK=u}r$o+Rgf7Mo$$xjwW&Lz>7T~`-;NQ`G)xWb@p4Vc^xDhy7jgdlAC)lP%}w2*fk3OQ9$u$zwboe>9b{&Rzr~NTFR44Lh>o)P1woEP48Hb6b`_J@gsoG)QJ-FDQM4u4B^JBr*tc5fe2WZY<WC=Ly;7tOM=HTzp<w&F?hvKa+WxX=zOXZ^Z1)Gte$|l+Sy5BhQjV*QRJ~AYPnfEa0(YwH|E!{i$=3&6nCH!2H*04D;9iW_{zxj3W-nvPKzahe)fWgIF>aEy8x*v^c;KQ`ALG04w6+U#^x@@(ZXd{@htWh4)Leqovcuizz4WH>fyvTW?wLy?6koki?foZU)w44{T9$lu}-jwgBV(@fdCs<at`;kZ+*a@M1_CA<`x`pDsagke_8ck<xh$&#hKWxwgUZmBMIugY0|#KgpgQK$QzRKXOF$!jRn++zq?Bu%{$!OICRL>*1XwZypGRJXDa?j2=UQ;R1&>A8ek{E5guRF{t)9rr=Y3-P>Cn>RweYR9OE7TMI<2uSN_V-3=!flf-<{BGv6bt%goiOJ{NlK0fJ`@pipr`3yob~Rz5Z~Qh42!Ors{Ax&s9@5V0AQv?}R+C)2W)N&UF+X#o=fxIP=RN}3gqfkYL}tj0|QO{D3Aku3hGvKmS{x-uOX*&WYu#5zEQI+7h~I!z_pRmoR^v8z%HZPrz(Rj4Ihl?qjMbX5`ot9Y|m#l8(mu}V}dj1Q}ZH?gWqfKj!${=@-}1=U{TDze%yXXp{ku+R6CWu-P?r#ZDMN<LpG+7M3Hv$+|vcw~Rah@JLQ9v8fqhD*79F<QS@nf|ww6w7NV!_i?BKni_3foN1#L@t+fF2&{cuRx;|$@7@z%XF4J{3d1h<W6cFTBJ+&7LnKsSSrjwU05~Im`A!wS|rJpiJE3E(VB_5Yz&1BD=$~&LeXJxMx)(4u%QYHpb3nmRgdt{xD4TpZtrkxudJEalEQmR<{BAaoZYI$ZolW%rtAdy!8&~K350^m9S!9M@;YlyIUvia=%C<Ftl<t3O4G?B`#L(RMBzm!(a-h94!4^c%MtnS=GJrC%W0XL5WKO3o3w@}b#KZOhE@kZDO|541LB0Mo_K5CKh%Wd?`;$hz?7)rq1go$C0}xVH!84e{Rze&UK{+N-QTO#XuCMR^6ulL-QPW6L%|4Dn<?M~s82DL(ALE|o?gi^Gy!MB9_pq_SXDc7*pk>F>Xo4j>N4ic=$w|pWmMzqNS@7sa^<}-?ApcF*HM94fFsG)7kx15K_LL|Ie1?}5S5bCz`HIXT#L92gP!7pE)di0X(Co~u}-zD8we&&n<JC*(a{oz-SZKeH9~@DeGdY-wfJu$arbByh?WocTr7YWprcCCn@~XcLhP}FeHcqnU>nSy3#bQ5`3Q1_-W%!fw$862f>K<Tc3%iQeJW|n)mn|i1~AzP%r1`Tu+-1{w<aH(rZ0BK<V#L*CXAmo6rkWDl{Dy^56$mOstS=5MKX_n>$=CC%wsC8->c8eS}L29{vhtV#5=YO?K>t$E%4|RCXNRzQ}RH>P)<X}BPluk4SFZS4LP&K_BGOQI#Zm|ZkLP}B(ItwJU;!tH@XrhPhOdA3I94nFH+`7{`7C0nePNe!D=U%TDL=4_DK`^+kPs5iYjb$tBw%7WY;5HMe#YaZWO5&LrcP0OJ<-_?K_WVfk%X&d;Eu##C`7cJl2}{=)>6KE`&dT;f2duTqVnViPyKpm`m3^7aO?~hV(MC?z<+D#jAuZ_-6GSG=2EwSv022%Xa!woqJ>&(VYt51#${mE}z(k4V<*7;=^0;oE%pem}L={1wLYBG$1Dwk30h8=5PvBfnCc;iRC^*DWms}g$4FNDSU9=@Yy6$&^4Z+Y*-gTIiLuJ6P`j@>HfCl?ZZ&0_5_GDQ%cEf;)Gk+0T~BvI{p58r%blDD3k`U_+t71dhs03Yq<4+z_}FoM|o+(a{n;kJ=lRT+gjHYYqI>SD0q+E7lKlo6&m<SAn!Z+;n`G_BuIaB>BaCN$-EO^zRk)63fF5h@k$UN)q5GW6x#?*#0b5R<)*XD`jE(Iuk%1ATSpR@5u~4hl^(|c_B;sEpJ>0;NCV~X@}kuT&~u1A?imt9mDL4ze=Kr8<s)n<9$g@P<{wK2u>FX_5_6QEPO8`~q;d8<ruqqe&27wEy@Vu4*mL3smyN|fcIrq?xe<BZyFcP>YQ~to{y(Nq1U}-}h(e-kP^Qzq*S?%!7Cbd`{s7Qp43tEcL>Q|Jf}%&1ASzd|^CD?*Mm<9!ErCokZ@BYT+RH%2MpHPN8kEyygg}FZ)m_mHQ_`TUYv3zNB}k8Z_->ZnbgI8ZtRi&L=A=v#bTRVTM@t0Bxu&rCk$E;gaW-8uaKro_#GJYq^QGgjTP7_9>QR7#4*fk43ZmBsLWXf8tNmD&1gHXk6IME3C<tK$vK_!wmQ5<<2Z=&T*a7~RY*NPu!76G`cX>E_tqOJ2Dkbw+oa9z4)W$OuW5guUXaERoC_|Ur#QnSFSA-UFWMr|^F^XPj*f!ma2^^1;%BY%GbYko_5uSP_T;G6$Rn5a7+@2-W1*jGD`e*?Z#r*%0$*RMn?I<|l1A(a|yI{G-1F|A~y6Bt^-fK>%;6hSp&KS&kj-M_2O#B&Sn2CZ6gqiZVRs@mmDHnM&vEo(KIN@Nmp^8s}xD4qaHc&+QY%;iqtrOty^%=jM-ui)SRK|#WL9%{*1>~nuI}LOS;7xbtWX8%Q$YBoGFTKUNl<?kR>{$tgUX>-2*ah$+?-{vfFzWw?Eav=1S^Qw{UFwWdwPNO24;%zB?_4Wc2R%HZshWte&Al*WNxp?LgyzsClSbi6^pGw*LMi3I`wvHiT5yqXGWG|x6s*tcfp|h2`ar9`?GZ^Z4r}F`R6`acb8=9IQPw%6v@S-an-ZlFmFlnOK;0xT57(RZFgPRzal5R>gfKuQ2G?(0C|z<uEo($p0>T|&0K#oY^F2tWbJAg(Fb72>HQS4`X!Zh?s0tT#D0b{Z1z9^y;A=aaA$=K+B2V?>h&jLnQD8gCULM}yN*r|7H;F9JRabr63Knl=Q^?{^$=4B)o#ibBc!HWJi*li!ssVU~WRs;rrCtTRoU}D(r)2f+DQX2{np^ao2##)i<Vld*W*~gnG0tmqBveQaWeQ^d<S>5~r{Ng^*uQEb)!)SR9X<~KS-sz*xUYW~3YGN)Mu2`67pq@;U@`6r;$~JNioyoWustk(YU8M=e6G#`vxS&V*lGl~Qi@2~G2VZ2ZZzIe*pM#A#gI*0V;H!E;*_GsO#)0^>4HU8Iw!eKbcv=jC>ezW0I)$K7=7+cJ8aNOeF%w@<#Z+k8z~RPM<5;b<Z>GHI&imy&q1l$2mSvIh(h5{vm;;Gb1J7bc}jVcWEJ3LA)o<~xZ23(!v8j-Q$K47sl`4Spe+f)N)mt&d_4Ba0igrxBElWL6CNiEM<)_Z4Gt+UpcT8>HoV0fe$9|WKR=+2<v(J9Wt#DQN>P~@i{OB6!)y5z8whjX{(J)BO)`XPI#<X=(5K}Hv`CeMf?tUi7+mbk*CBar#7V1SaH=g0{aMwh^ULDsFsH0u=tPLcgqTjqqvX(fM>3hl<er0i2SRKow&b(?m78Sn_cFehfUQ@e5#V9vwo|oXQT@5XrW(Titvk}xOg>#lIB{7ZIb<<``_)(A>OhMORaPPh(VrR<euAN(FeD;E4hRZnmcgL88!W_dbUL^2E@Y+892#p?9a2H|Bf&vIzdw4)z5Mu^BoB&CQYmBWrZ@A!?4<DKNhDHl-2rRx&ozXeg9}ua5tDMXb|!B}k3$2Tr^{xjw`K<n{`(bpzK&BMh-!Qvf?xRo8xY~EJPiWmejHf8xEY9aP$X=13t9nd3IrFgUe@H;`F3D0gg+(V<kw|@3IP#v7tK)RhSD2ndVUk#60_6%fD|U`*K32%``ISHX)GoKZVKXsi@Y-q3Fwb$$Q8KV_ULrTa*q0Xv3Qg2by!@$5%mneui6)4kPe#j6@$+|JU^*ADzL5zNfOLXxvmu+91z$`apeX~6f&&hW`f`BpgUF<B<DCZSHP+3fx>{U2~)99x>=?yeyKFb=OTpZjXFwQ!)>*JLkO}i53GU@M7}vLm^sfrFg$9*c)IoQU6&O%a1#0UlJm3-NW18Zc5@n{(-fellfTshqAG%cPOaTv)!Jv`>+Z1xQdmF)aj1q+EXx4OxjepOMS(g!-#qs4USPz3FC0*MfIo-xqgb0_1{sMGU>{A@+l!a=8XO(937eD8<1{tQHOS#GJKSZYeq)Cd>4F>DF4wN=ik-+BjQ6ks|5-YRw4MN8(P9k|gS2GCW;Ad(MWk@3G-<H!0Q+4_B<?7xD(x&c{Apdu3S9sVC@f@zm+llyzHwV-KU}N~E+Ku$+x&x}FB+P{=%M=TdpNy2s8_8{yA?Y}^5YE>!hKBc-AlUO%kr7VyZu|H=<VyI!5jTpoLcZHb~B1o35cU1uu#J=RY<GseO;+7DYJfkP7Q2a<7~q~gT@etbA`N(_R{LG;|=s|;^XJt)FL0Er}Dzcf~EC67^lP-1&B^&ImO3bOK>OrW>7S&xT#l>fw1Sa@HL~mri<uA`X`A=AV`z%(E3=%1~}9V8e9G}1-bHA_u2{DkN*!HlJ!Hk2dbF73-TvUoG>=g21&tsGe;aEC|vo{m#Bh<@tTuIe}f(=+@G!sdI${|{?Hp=mvmqZ2(v>yv#YTCx&)rUbSnzPUtTN=^B=qc;n0-}1I7q1E>4X^&i#(Tx-!SBj6mI7J$-1P*RX3{pWHt=zxZALLb2@KB%KMeH76cI9g7b+NEmgMkAB+HLU2<_^z8T3q%3nX>wk&1Y68G5m;{Ri?FucQ$=LHSHg3n2*2fOd<3tgwRU^gb$c5J1Sx&&mN#6MZ^*Rx4*s>2Yc>SG2W}QXP`lXD6>aNaAfKbP56UzB|CGR7n3RvJ{cEz|r4)DCqH9jhj5CHUja8XTDA!H;)3T~{0s~S8sY2zKOeTw1;6lUCXTWIJg$OMhob1I-v1kU^BCLOi|SA`fi#w5cKTGbMalDf(Q>T#S%b|{)=OG(6Q2E(cO?1+S}Qw|tZ);9|tUodcTh0!zvg<qTpz7b1vQl-PmuXY`S$$TB{p~f2<loUI5?&^tmb{{f#u;9S=ts~vu=*!>f4<g}yu);@)V;!4i*)PGC`g=Xwncn1{y40SHzm9xmLdS`y*PiKaZX3ta9~C5Q@L<G)^nJV>1UDsL+Z^>nJ9u@{8MhhmPNXyLkbtY^DxBN4!!4kxLKXoM%p>mlSgOiwr2X=>F8TfEjLG{;FS1`dk=$QRm`S#o)cc*22+Zw%O<Ykj(rfpYvL@@?0aTIXWz<$#0``Nji>@3^e$bq@>8WfUN^4@N%tV|QL6e4bGSD`5AAAvzn6L1^f^84qXnuTf)=BD3ZvpsFRd30+_3V9ERQo1LlFh#PbMidX1Tj5eGgu(GAwvX<Cq6|J`pwbR_Oj|#c2{RwBv*5Pnzo|fB$U|S7B&c;Q^|`owkUhAp_vBpr(X{D6?Y2C;ngO9d<zD1IP9E`4!IWWE_dh;R@k~%y6FM|r&EKfu5r(9BY%EJzblgtLdtZyRiM)?=QqMc=a`cUw9(vj$b5|-5^y%Z<_&u>P7u`5%^8jDIa`>N30~($>On8u()eH}h^~4-UQj4EeQem!gR)<SN^i8AxAPcWzrZ&gY}xTgMH8gUGO24q6So^%iLs!<1+xP;CG|O66l;gnm9S{g>^l$d#<_fRyzL6*>A#vn;3Ir&vg2v<Nj&gJLjV^E+B*JX{$721gTZuvZO2~2H(a0kmdjXW=eW;knCjs|Q=?R$+I%uOr)2x^@z6p8b|}aPh7N8uD&((AD1{aa{3Y^~vESzx;Dx`b^Nb{zNDq`Tp_~~x_4oJ93f6iv&Im}f?662g#!{A#c7y(P+*MP^Gq`Ruj<pIYnW;7*SrCy7y$CfX&_2YYrBUBpW3r_!bR2}vdej8Qv3D5kg~v;^I_h19rLN=$0>;Q(;bd17NgusSt5*_3<3b8*me;<V4c^jURL%M;zf}1;#Qhvck!p0QfL~dv(g41DHCQ)OH7)Sh`Pf{CU4`cJ+=<WS>T=Bb>qqeJ+GO@`+4rR%U#oqN<yXYjWN#aXRifD&AJf~kI~ZtHwwLE^v_z@caI#b#;L|Wj{XoC8T=6$dHcBAhO>~1>Q3_PBvAnFvtUVDb_ylPfQN9zL1AX_lV%z=jE(_7xNnP`I(R^k&0be!uh@INvN<~^wm?(oZT)1c2=FDQemn1PDi3Qc^8HZ&LUXBDjhPI37jnBlS{D{q*KGKCa%M6Ap3jdOA`*jWjus@F&t>3H^S2Pc63sNeCBtW|u)%1Ay@JiKO^i!(Nq+7@3W${FZ<->;k1XOXiL$|{z!=F?l;AQ&edrIiu{yK(ug-rtL!HDGO-H4deOyae`cIf#My8d$fbg#vwoTl@tZO->$J{MdtV1VtAV+B~8L&4hMOhkPM#)Oh$vZ`hJ0erpX>9qJ9=rj*q^D={=(|HuKC)(^x&}j{skQ^;FfXibVVd<f#y0033OacRGbYmn21$R+Yy9t>oxj~!2Q~bJNETOE^&-1!^8OJUvhoR}yk*ksnqtj5#@ST`sh(S74&?xY<3{{ISHugE<ry8SiYvfUHclTdLJ$S$ab<7o->@Fgian=8-k=XT;2~F7J*N5g`k&93jqryu+2Z5KVZ`0J`M(LXnW$D?4`AgN!Ov?>XIytZ&q9BSnFt@{^<dpwf;k+$qff+|{E(lU@vn(J90fw1i4dN-KvTWuMQK2i}R4-owri2ItD<$KLJ{<`%%mD?5jLZ?`pQ`j%HG=Qu96$Tm`X>>O$2ZlN#o7Y+HOhO;jxS~aS~1upWnD8D3UN)PL!z32kHu#ROjS1Q`~vFZ)=HHXa$)By=;}N;hCu^?Y|{MD1HC^*f$r*d*sziO={6^DSApRuGD9O7@3*$?KX-Teowo1%w-HCg-(khw>~+uo%_i$=&Y|H>VsUwnv`51})#b`K#H<u}b;%X{r4q@?n+9<nXr7py18RdZ&sf^Ebi!llxc+t~jsA%o=*YGVC7fC5(x8VBEBZKsk4Mg@adR?p%WgSTsbAtQf{*A2%aT?Tt}QhAJ3bAxpWVUGc#TyR%eNCoHfs@?AAxX_n=ZnkQs?liL2&+@O?2}Ik$15xT3tWoE&2=+Vly6#7_D%sp%^5CD2P4lbjTn=H2ow;&aL4jAD!(yOnePA=>Q>~F#}YAD#Cj$#0N8F)wwndxeR1R+X!X{DW!(1#da*0d$9}a0M*g7<Xnq4w8zk%Aj_c5d01d+P{XFGP>Y{>VOJ~4It)(lWH*766cKAem?rLRkvh<_wMQ+bJViCZ9YJarCZl4M#g0q9lf$hso|QzL>^y`45RuoCuv2xQpHQ>1^CiJ^-GdBbR<+9|JB42HPQ-7pHXQ4%=7c8uvdrH~V-UmL^Azv(V*ihWSygZpEIaU~ZLs(Rq5QG{ZGtmAGz|E(RoRpscZ$R;B#kPaY<8xyquq$0V*3wg<{&U3iaee@ml*uBR`T=G_w2fY({md1IXxp>c(C_bP2a12VK~XOCB)#ww^`d6_a3vHIl>LVF?{R{J6bk#QW@jL8I(CHmT&7)-5qMNrkz`$rWw4GV9SxVXSLcY0f_~n4#`ZK6}PUhEMfJ@%FquO@aGjAy|p>-fxBYo<fZOC9AN3!A!tv^oo3X2yl}pwY<ent^0o^f)qOb#k@9X<3b2`aBBdb?tLC@o*eirT$Wim+=0}Q&#&E@hB?<VjjRSt=l2P7c4X~a))a|nPh-j{ZLr6>Ed&A${_><CpvauSM*<)Ovh?z7orYwM{>YmvWuy_{CfRUp69&!uWo3Q#i!4m2^^f_9E7u5N%liT%XY|FwK=3*JTIfX=It}dzYGSZYn1M<TKAu^`-KxG7`6}6AQ>j7E-V_B(wsdvUIU_in6Dt4A*drJ0UyBScu1|PLU;SA&@qr#}QPl0J7z~fj<2F0F{&+3Oc<^V4#ljO?-Uy%eUWu#a(F-rGHzA}sxYrEex#}}zCF3}HZJ&+ji+L5g;p{kV4^+X{cXz}9{BPOgNI3tb)$ubSaU*y@Z!Cuh+{k$w|QfE|b3w1iZ%U`iWGbt$B@%xX>{XJn+4dP#eVHUKPGNhtNkgeTQ^tfsvRT%Pa@FRaQCu+`i5?l5$Q|&An2y2Rd2Y^o{*(NQSecA(x7gIl9N>Ua!YnfOc{}*Sjv<(*OWh-`1KdC${R$32!D|emq>JeB)6EsRUav5Ov{yliIGyGU$7eTzJ=HY+#ux^Y?fyy2PgZP0>12~dPnE+08X=P>9*kx|EF~uB!xu~iN7hGB2Qb_(%dCYJ5-x=5rdBdRfYc~%X3@ga+kUv1BkR?%6Q^+k(l!A}6_YbDZ(c<<580S$LS8Mu~zdiPD^LPm*`#YZ5%wLZf4~cC!Pr36kpa=)F$Z*O|(9@$kI}{5$ierBUE(bPQtxk8OOmsrid7civMd7es46op@geeYvE4VEp$Wz|rOTK%jZ9q8W11U1(SI!0!rsOA>cQ_z2J8sqfWB)y1-{)-V+SuoxsOQ11bWS?iIE+}~QptXfT(COTy->*7qK<q0h{qT$7Sdc%gCd7*SYuWRA4Kc$Ah(Uh(zW?ComdCUI+Q(OCJ!(XiY{UT>)(cExJ_Fme?-|9dL2CSkikoxeu4mGiJa4j-;nB$H;ib06F9JLN^QYNxGqM=T8UV1$gSAJyz?~1r0Cn)JQHltz%*KGLi+-9Hk>CiXnXVDN8ASxRZ|mTR5d79vU&|tgDx<M6($CmhhOsPGbD9&wmV#~Vx7E9--1kobGf{QytboUC$uAVldcnmMg#_<_O}_j?zgemv+U}vfJCrwNMvdt*-hC0esut+w9ub1GHj4q=d`0FvV4fIhsX(sW49kS5lm@6<T8jQP$8Uln=-!@<6|Wu3V+RF3-SbKn~R(jU%e0(vX-BoH0#pi=q-ld3?>zGMY#XT^dV-Xz`jaTg%(nxXUl=|3FH(XS=dRuAak?|KvY)-z}kA_;0HUicTQ(JCQLY$1pS;I(;Kj(UR?oI=dgTLxqJRK52dn?{co;zTVSBpx?S%EH$~urv@bQbHihM0<+Sa6b3?7gH9pv<hlzl@iB(}q%5O<-SQ+dh^!0F6q5+V*`qN`5K5+UWQix{M!i`wX`SU4m=0Qgb$sBa}esg;!r`(+DmMR)TB*z8TK6@PmMsGPWOkQX-w)l@C+4xgQIk`D1UiPbv73a!`?M=z3pL#F#NX~l|WhpO1YWpaOMArU@8g?OHH&KkLULfB@IBU+R6ay822w+swgLx?IpnezkUHISBu5iT-Ki`as0IO=GOjCpvC>S`|1klWR9F?I>gawJD-9Tb49Lp+Azy<_sxIbgEc~AW<t9sxM%%iO`JttMNxda8opju9<fuL6rVhh?^?;&yjV1=$Ph1|=z46=q;%Fl=X4E13=I;o{p_F_T!?puA0GQ#RE5l~rfPnNoidzNvKQiAf?9EnhpbVnjY=rtla=r0>dKcVSjfk5^(I`hJvXM8q)7BM$S^g1P_4$h;I=}FS-lH{PIu5Yt&dgCL;w>$;%HX_f{o1Hexj~@uX4ps(P88yU=f-+p$gW$G6v3uQPttIE@0c;+Upfe_bE{Nb;0GPuv0ge~hpbg+~9%%+R{Q#Jieoz7Scs}YkaJPG}^aMP*64}2*JMhmo$DAfCEm6CQ<pAnqJ3v?$^csM?fpJ-&-sS9`W4I|(4bw|~UVs9|f^->vR&85;iq~Z-e*~3e_OM_t{X6ezZ2d+75BhGUkt!vQCzJw*dFr33w3_z`tS30mLU<mL%QT`qC`sW>&uf2_QwuXNzjgz2PeiWty0Rt&Q69NR#iEkVGuP6HXy~3j*B~00zd(cx(m+`;Up|qUfTao;bDrEup`{7z#Wg!hsa`|h82mfq1!?ZD4C99?XCJi3H!SA0Isd?u_0n~g$zn(21RbCE|9ZUT8k*id%u$<f#jPG2XAGp>EB!$#hxG#06(@C|&B^tlsg^xhA&3E8Ul<npnGq05KSC&7Zt4=ywnh$CW~C7Cd|xmNzhAG^B}{8hv4XQ<*{Rnv0p4-KH++s{W@$~9rL;~&m=!oGE!$>KZIx16gakw~rd((ODwKcL{wSg*4t!3IfcXLFfmu5~uG2}qf9(qZDqy!5Oqu?eZlNNzyt?_vY99(^UrN=v7y2Pgz%_g4c4uu?2?gX_0lL^+B|i{rY&rly5dh!{z0AhPx?tf%mC4jYH39@sV7LMtgUA?)jW#B}4C41vQ}UdHOev+5QWES6qu$X50064s1|9-C0!IS>&8|MNN*JAMG0&Ra|Evv>KO22BKT1A8G@0p4T-WBoWzuThzN*apx6kfAQ-5<;WHb^n>26YGeK=J|f`rbeF)j1lzVEu-ySL^|sgaN}p3TQo<!W#<-JY3D9T_UJ_AJ?-H#^f=#2pEVc{>sn73L-Rl%;1k<|($%XS~i0j*ZZEb=)GTF4bz~&F}2q`0MStI<>xj=z8mh7N@$v<nmj*x!2$Q%^P!{HvS9gU!_myqPjK}79C7lR`bK-*4iuE?&jlcsUjgyyr?8R5@+MVWOOo?iy~rUUDid%Q>mn6CWCoQv(_}7do`aK|K2jNgFps&tF$EsFt9jQ1XDIKQ4=QYBZVR5uoY3iHyIOEv6*^5wtuQS;%9E_XaC9HxwU1c|Fh$D=IzM{v4t9wk-T%cETq;*r_!e)b9E@%Uhb=({=IkKA2)x+&Th@)cHdfO9{;zktj@4=cGFeO?(?ZtnNPQp9^=WWvn@24P9_3H2B%wUH}1^-X54jOY;8YV+ao_~H{$oBMKh1re^VPL>%Lwrbbfcnn!Zm#q{4y{g5{C=`U~l%{X|T3uIi$?d^VS>Lyd$eZp4XKH8~sS=S{l!+1ULZ&%5m>UTf;_s^3<<r{&I_x)0SS)#>$eJW(7BE81Y&Q?kR9#%$~vlooEEf&EPwVy+Z>#-9v^=5ui&?WR$xJ{wE}C4r(NQC%PFB9_FpsWczXE}mCdn9KT5Y&f0kQ&qgSU(D|l_6;8kj1|G!OjHpa=DkfDsH^6eol?rkd@`JlM1;;I*Lh-w&Dg+G#KphjxAw-R;U|<RtO*NFLq=J1?3FM&7v>T&h3+>gcFArVQtVnHg_Hsy4HT<TN{N){Qb?gp6DdkDr9znMF`JA{_mCrGB(M|lAGfi7$p-VL!XsVsEZ2wEnco^SYdhx@jtU|m6O#}ECoF}+1OJQbe#6rT0JTSJ7m%zWJF;Ut3c%xNE)W_jczs(_&i`ZHRGHh+5h_6Ykg=r>27`$?+}38r?_S2`-~N%4n^dYYstN0=ut>#ZF71NNk2}3L`w<_6DIQpRo&BxhwiNd5^|D))6Lq7)rjmI7s%3Vv^m^WH`yFSflAxu_`bsm+;>qIM_Sg3~Z(V(l`5k2=MB+q98BT?fQB5?<W;SfR?(4+u%aOweHdlq=s%bE@HB*)Stz!F6^w(zLgTe-;DK?twvff+!^|SYz4FHw2{!myE)&(!97fju3d`;|J_9}B-z2`P(WxL(_+Z(1w@>pD*iHgHs7u#*)M7`#Xnty15z=o951Q|@1&657Zu`VvF;{LYTw7a)cb+biG5I>#^E8^;WD5{IkTwb%CeC*wPd_SE(fBrUrfkaVVo2tsxzxZkM*7RmgGgtcz_^2>)PYWV85)yDTns>xb-d|K_`n}BBuZ!Or%CbunosY*NgQCJDR_$=w_D}t`y?dP-4j2Sb9Ss|#AQ&hxWFZ<8Dj^|;l#r{$0;_a<lvqrj4u_ADP-SCeqk@t~wNq|uzT5AO+5N4$s>V_~_g1%(4k3`9rJ&~Bvct`N^<2%ijTq8RZ&6v7N`=JY)AwGRIwx$+@j2zXQvrt7rqfJM<aqqVR>pjU-;|gnmANo@Z!ihTl6bR~t?!-JcKwp23+q(m0%$MYi|x1lyC-gz9#|kC?>|J{@11ZHcU41Sp?Ut_*G+G>tTn$^(r7G}n8y57%sQ2AFYDGzl{g;1mxj6J{{Ll`xvi%uO-xiF74wwR`HgXP%Jo!CK`d-+t30LnH%&vu15O7=DkLN%AtWRd$wcy+eA$eU2H${H*5_`lS^2X4nO^wdcu)|1Je&w1>+_ik*pQA3hz+PVp@wU;#`9@hhsGZ6vYu+|D>5`>_lp#}cBB|Pex#6M6jQ)KLpwSsJdEsjAJEakt?|>_hSRBNjLg_gIv(=?BS{?1JjLW!m&N&K?=7c>kdxq8TqY8=5vy#eYPp?^ogpJGSrZkN#47V|kcEmZ<XjEa=F^F=D7e#kbxl4n?P67WmW#jE+H{#8m^|gnH>cWgHspKOum+cX+dUgfg%QmrNmN`G6RDR?IrJg&@s(R0fwSpwHlNJe-t0Xe&*xe(e?>NO^YUHdbSiG=*V>t6FDq48R5VyXpy;%RfN?*Tt@$}HdYb&wM%au@=knpdw04Z!kGUy7n+fn%tJ#+*IuR8HM*kk(n;_7@GAp$BUaA7BpS}5>>c8vl_sw_uz0KKjGgYy3^H=pT9n)Ep^L4+U6{p1A*4l}wiKoBU+uE=Hrz5BDa_eo>Yx$h*UbFT7d$-Y16Te>{@y<7K6W5!ke9mr~KY8AJVz#^QyG=el&F<w*Z;7A#-guvnIV7b(C<hHl9PYh=hXZ4`kff`H1cFZ)NyWp$Qp6CV0tfVZE1nh93L{f>t_$dsJ^%VsRZLi`S7iagv*AjDrn3~4xi%7?zuaW1iI3304k^z~;G~iOJ88ghwU8uEJyOMm`OLtO@JJtzg`vsN@bO5wpUh^WGt!mOAWEBxqH{@=G+j|E2?EkV@iJ$|4Uvollu;uJL7`aC)pt(hb;P!PyiL!u;oUBBCw^<n4VBv&67d^qr>2EfQ8WF&DMPy-GGk^oHuIv~ZL?4*6ss^1#Ax)u9!4IP2Z+(ggrj02K*d5)4MNjL1&EId4Jt5-3b7Ex$4JG3XlZqzs1XxUaIi2cG@*<rN;Ek*l+g#JD6Enr2MUy^VsUs-kB5C=%R_EhOdfcG5a58zq#Ar=a#*ND2v$K0<-t0bl%jcZ!IBRr763k!0ttCk81o1ji9C!%AVeY$qR|CrVmYaRE=-_@lhFjSh(L@W99du@3+#XqglL0RL=GSTCQKIyl|TgrWkiiUm;fS5<N<mZL5LniqtV0>GGGL8*C>F<!Z=DqLL3!Uf)EYD08T3B;JO@25ZJJ=0CO0zxI!Vsh8rNEloSdgnBW47i2~GBp&W3oiz8i{sh4sP5|vn>7%D0>F3yC`34{_62#)|x0`N>I;3R;G2IrcfacL$5k8`M$vCgNhGXVes)3N|0Bn?SpLWv|uA+_=WL?n!oNRTB4*^nX`$BZ%xhztk}07eJ^00M1d3|f0u<0Z%_ZI+2u^EU)QodYas;QFSC0n&}m*h(M3&=Qh~nzpiULY46<4TqBg6s*4ZfpXyD3C{{lOta{*5+gme`sa-iyw%K7hiBd^LD0~ZZON>CngC#H)zS0x2RQIaraG;o(O~_tp1)SXlf>n&ehq+S#6Cr}X&Q!XFP?gWm$_AUA-iieAplDISc4S;kTEsb-pozxgY_tUipn`2@Xal>2vMAAm-P1da19n5&4)bK{@5LezOMxagDPER^is_jV;21V;+Q%A&fT*Kf}@7Fk49LM8AHGIkOi+jVfzK43V9Arqgj*DQG%QVt|DTm@SZ1W7%~Ft%Ew4dZw0ENHG~Z3E?H=oyMn490slMQJir5_d^~+x>1M+U+{>I&6W>CSKnHMMX6D>djULNpncovLS@YFemhOlkwCpn=Xrv8I2w1bqj6PdByq{&zZkLLq%d%STdov{>4<x)Tj9_r_xHHV3TW)z_Ejnz-qC8UNE3qIZ?;+OMk*sHb=c&yB;JhL|v3Uf}Zz~&pVZMb&-4viZtp7i$<Tw=@)+{>j9C)%BLM^+4046O5stH-}CHUcLFZIW;eV<?ST&_J}YwrM0`X-NK%+`$rv{*ws*6EE))D<}l^R=sy(P4UJE5h*<Ki`+m;rQ5hvh1rKlZ0>)T?*2~U)4VXXxPcf$1QkpP%QGM;M<s4hQb8=$!(Bnm$WmM{z6Vcl_L{~qW>4u-Ob~9=Kr#ZD!&UFLLim<aUz@q#}~O8yY~vvQncu1%KPZ>htiwFa6fdWGzKP>*HmF!i;a4QU`kICR3t$@?(MYDYHVDyr+#-Jbq)P1fXS<du~e?xq+X#ZzHl4q4;oc8HJa967<idU2`55>6P!$PSTtZ6a+;wGH<rz@fHucCq-9OCRiB+I;vkzl>QC1@DZ43%F}?6ozEM8Z9(YR(l{4F)2SHzii<^>q%;1N7qLA;JZqkC6Dx~Xn<A-A+tI*$sOGzjT>}**~A;oMqEa(%|apE$^bI@9RI>ma-)Giln$i(?H*moXV!(XA7fdmlCr2RGlkGH#rScDs(qX0Oj?6Po>)#Rw=LA+BM&9m*kvB|YdMzq}0RT)}8!^{U>9465)#i+k`x*0a<2W)$;1sP94rbFa$@PO~q_AajUQIfYKHL(Dq7}6h&MdFeLI#<a$fwaTS4_&j2?Cf#xG0#1fUxEO(kp=jqZjoP?T~+DZi)aUVv_6AI4dfd!No@b+PzqKH8lEW@yT`2*gVvFLTvWv>{Tm6ag40u*#E|kag5Q*T!j9M+xLrDX1VDz-{wh}OTdB|V43A1gHkP%q<1NnL4d5swVK4&^Dv%105f^ppwsRV-{~2Uh<#bp{PZsfnyZ0Iq4+iDt?qOKEXCY&l;MLj@8K&0k?d6^AgS!<%4|HF5Ndbt)J<xc>pJ)vgc2iYl5Vc^vXC1wvpYw`@VJG(9;xT-WZWHkJw9Y-Azt0Nx3^VP35ErWaUzRX@xN9^Z(*SE)fYTO+6G^OpI0lO14k;;US^F~!JhwQU+M<WUk}I|0f?}W-c7<X_hMZN2$i*tTL+LyP^BI&4h;vBSwbZenw74Tc<4N!m!~%~YHb%teG7ZdQ0Ch{;<+SKlRAJ;H)duuBc^S4#B~%Q;wu%o<L5UqsW{GS8*UxqET7Ha*dfc=&27DkkuyTUSe$$t@4-G0`T%REkJXW#gFR;kZ_jb_KSfkonT<(U29MeLZ%E>kNfIN<R8K#%(K;l?TYUCpWqLqC_jF*}`I{@g=pFfVBF^?u6tgrwj&7Y60{d|S8_dTMd*dv$hn_Qi3N)K}gKCKQ<nRq7!*#CfkH0aRyx)n`iCaBi1pz@q;{SzNxm#43Qc1Qb^=4o!?zQ>Z>#6@G-2*n6T2p&Tn>HBsC@?t407>gUpnx5d$_siJbd7PP3P0c{3n&g4g=;&DAvPO@|d9rq;wJS<YA;g6PUXcI2=r08G!yE7b@ep9n`kZ=&A>0o#`SCs(P1D;Cb_`R9YN$nEHrKWOuY0|zkrrkH&uiUj|M{U<8!!O)ucg4u0`D2wWccH}jX@=|w*5*a3~YO2=#S~wuj7)Cj{gkQQgnkfm^lSUtMAr&D~-siDcStA*q^Bms!w{9S9gDyf!75~{|Y71ceBwLj)g#vqf10?6)*bS=5=~t=`kb}x5*d?kc_I)7G*BxvGt6eF>P-vDg~J+a0gECa}u<Kkg0Oi>4w=cYIHL-!$>vy$u2o?cVKofqX`a!XbMRsVws~%-Gb9)rn?o=0SaL;)K1W~DS%<CknVE02Oc4vF{)_fdh4g`{9YC;|LacKrMhK?$J?zssY#rjnyJEESn)RegyhHUox#2~Mxn|$g01;s0@FfJYaeirDx;nImP-t1<jaiH!~oI`7LJ~DaVE(S{Gz=zTH88M%Yl*;l*8CYR<XikxPG}rrCE+&&&`RCzHEcx622ZHRfJ4S`kH9!QvvMfvK7>ujNnU{t1g8uzzjr8;wu{SxdtH1@wOeK@h9LNm7&OCNGSJF%OaTE4UDqj>co9$hKmYVTn1b0+2}}W28YCHoA79^N0v-SYK_qNZ=m7Cy=R586t!`Wiuh$_XcSR{$gixqvjVFjvibq)LTr|fb`kxG1?E76r622zCdg<00of9Jv2{GF999{*-G^JyV3i`G_L3@MGPx(ok%Jt9<EuxIvD*q<mlB6<49+(V00tf%fO>r2h|vj7;@Y#Zp_^ibOcJ4NWa*V}p|$7$-!eCptd)z*3-%3hg%w(xUMBPaU=qoyD53%k^NiK?YoVxVQp$X9nUcXgRw8w`i%)NwX((pnOer)Q@R%rV9tZ#m(b?CiLWE`v<|FCZ7GC{`v|1k=3*UD2ar!6aJY0N*!cOdX?`n}n4{)z>T|Xxo_7~rU$>F_y1^+2px16ylGB#%Qm|p7^>@X%g1-Dq{4eTnKmHJdcEq;q{Y+VLW?0o(;uZ_iwWl&YAOBhKtB}KF&Hv}H}V2RTaCyCQEG3h=)E2QxL;{)KSZSjx!NenaEOyl%xdMJF@vRDGkq9_fLDh?zZf>swz2*4TUS7itEu~cf6)YbKC>971Icq`B#LO^mYjx;S0PS;C0Le``6K7gJ#Rd1xF;*tU%_&bI1yoGDc)W&REr@%YZ1zN9bw!)~?X9&l%#<Y?-sh50&hAN^dyVh&JC0ayiBFUammwSGMxzO4F_X<c(3;+Ov?Ji9;5fwuA70hk19N5~K^r<0KDQT#yn6?d2ipvHiOKh+%3sCm@*M=aO#Y%_iV3k4Zj%2nUn`Na*#F32B#-!Ejzg#0$+9ly=%+ERv{g~C~!@7XEBo3Iy2>~NOjvPg<BS1u6B5UWOe#SPNUmxWcpDOv$N8`<q82&`wWl&MysEo`C;FG;sF@k_XoK@J19OqYa%lU?3QiE`hm-C`3(ahvCRs3JylrT(Vab&YZIeOx#azY-&*7=3=GAkRYYS6FB6J$HZK|V~03DU+&t|UAsu2btwoM#kh9}>Wz7Ha-$-jC6gG|DwGIOD-yc1*?$KJG3+B7ncj?uEHm<)eaTi-dm5I#QzH3+O|yFZ6#gTDQGIH4Y&Fj_26<@~%r4dKSW^I>U7~MvHrGkv&;PTKR2;Fayn{E$FZ2^KQKCgsdz8&eo->cLWCjFz#P+35*vFxyoml+#mHXlXUF408OPe;2xZb^n~)F3SqXWtB%W)((Pu)<-b;4U|Q%;?h`B<60-1)APH^vj2y~2uIV6LCWxr@ZfMOoDNR%uAN{%w!g3Ezx#F9X%)kYg2jM-+0d~&V8+bK!I%DFWa_K|}x|vhJB&rG>4L7$4;GVM^$s+XcY!j<#0YAWqV;lKaqj4OR7nCGqpMj}6S+Sqahn?TPt{L&&>sTlm?wNK_s0Mdfc;VA=0xu)rszo}WLk?;5l>F@_B7RF0eFRLH5~y7>B^b<|M!ocatNs9>MO{E(ddJoRFgy>YRvX~XnW}s;vRXbXtZnbHouv5`<4OdNgiJ;PqZh>6PeR8vf|m)b?fZc?2O@d4%)kw;Ot9$T2iYdV*)jD*6|?)To1IFH%8_{Kbyw3;L#MxjY0;OTE)EobZtS3am4t!D&ly{=F>hI9`viFf4fzaJ)ynM{_3Igm21CraQ?su)Uj%_qCw^s~+n@f*33>Jt)uC_5Ttj4F1f=?GDYA?E|JfKh1t(4PeC3J`z<N!-jY?t~<rz8=L`!~+LW2UP>7#XuQfkeA{$`f~Wa3C2=r^w<%}r0n9=RvpN>gLuPY?#hK6`W@Pme>w!4y@Gl{T2L-0+zt9skp?$Sx<M{_{7#0f3?xTilqXp3Pyjb&Hj{%3~JA@-K4fhS=KOAzKtb7}5^wk#VstaX{kVvLN&}1$D@ZcbkG@sjjaZp%$?1^lIQ2!Hq-y<guI}0f91impgcK`Z+-p^vi2aBbm!W(S{)lCl>6T6cmmUe8`B5P4lvvCe%`;xEgKQR>g&}6ei$JAgxM$E&4VT!Pb?neyg_c*%P?im)3Mad}@%8jxkyT*za95P&ehgRzW>&bpT?Hs^s|ty0lkAE_oZ9GnqGkS`w5<b{r=ogw~Z`BmWf)`A#6hk&d6p=VX*58d!0*G!*J>co&q7h^Q42l~=@EB^(<u2s1|@<n3@<uYN}tBca7Z4sbO=J4T>j+!pV7{ttmlxgb`vP78w5rNFL$E0=<XS%4uWBE*b>VG<Vlaha6w#AOZ0JPvPZD3xsyG|X^>0OJ|i`m)q|v|CyF`Wr9tCL(LyBnyd59_tMc1*b3FptcZHGB@syZkgKX37)-YHBqe*{@@^21E_TdeGI5&xGtRX#j0gPB%8~9C!Dm3T`FVLW(`|b??_E<8T0S45{<)%o<WW9anfcYS3o4|6wrW?_zR(l){lO3U`dt@g_=VhEF*}s_&agL7adi9->moAkXdtFhtSV=!G^lAinPSfLw+B-5Hd?n<Kbz<|AJf@3$~)S#oqfFu2MD&_@BoyT7s%V=%>Lsa_Te%KTbN8^q0G(`f`6A`bP!42-*l^Kl!?fd1T-XU;4VFb*RsFK%pezy}L_?s3#5HyxR5?2dd9LBX+_uUluGrFCPjFaPF==8~fKS9rNacLz11(IH0*(Zcw!e@7CIJ9}Krz9{s`}ltfPjrsvU2#=s-@8IanLcah}N{`F4ZMSn5!^A;%5BttIoQ0T-d{b_$s>*}cufhJNu?j4CfdQCE{!kb(!zCBw6XZR1b#-t-|UKTc;(o9kMoqB=Jrb@(<3}8e^q{{{L<?+L6`ve3QTE`29?5KgK#Ma<A)Ul**rsk6k|4Uv21{uBdXP7<jt0UNXf&sR{#!?Fi6eMWiV3^mcSyqU39N`w4B#h^QP_2>X!AfQp6ZQejZx?%8HEj;<VJ*)6DmE5b^ohXd@c=dmZx0%-%LtX;5*fducClctd_Es>S^YuC;Mi$HdBg&2>ntIVTd&QC468xALV@rvZEn^D`(dPgU`P;7x>j^fnrCXzjRAYXUgz;V4<z^E_KDe8iXOvs_x8mjC;o6)4DJywX_sA|WD2$@5s~R3lGmlBoT?52w!@!P^=+0_s2Fy8(zzd<^z3}QZF^!_Y>oV3S`@3d<OChAACBuoj1I+JwdG(6!>Z!@M1wtgTEBT9Eeo;Hax6Aiu`ueGu;56%@W5i^M|>qeqfSc5gKw|1ei0_$g*-WHuEOB_WI}yL7{Z7?41W5b-hepHmOLCx=}ag&G2Tv)xXBsH7L-C(wkA#~gKvG5+C|&Y!q5WcR0#KP*ErPq%n1Ux3u?mvF)4~F20(e8-VpxaY^ylh7A?GePqL$Q3DCXh!ZJGV9Y`w7JKPgS{9&i9Rf=J?4)C_)8Q^-{M@m4y&dx$FP@@oBKi((f<xiW>R5@0g(vkH93Uv)Zp>e&@bW|R)@D3-mkS{d95=ui@dgr=Ej7;5Mssf*isdW6SsjyQRxOc8^_RR!TC&k~qo>;iSawEL4S#X(f=qZ}RxOc)KL<VSS+M=1n?747{6ODYeJH^%TO{K`58ueP924K;v6@qGb%;B1uYqyT7bcd;OxvA-1`l4R!Ke^X|{!5ge+0wx*P11wPrl<*Jsd;yTuiavHyaikXsLTwp?jg2jAG^D^)b11v6!CD+cQEC8gcT=%YwL*Rh($30xsxk?fS{b11ID3`{(}jU_>i8|#;WYBNc{e=s}=YP8D~vD+Ekho(jgAEDrqgVO2&+T=eU|oa+L-2_oKLwuX+wd(o<|)`rIs(-=v42=+ZMlO=xjahU(|0lT3hT)ARbZ4~Nlu1l1}_Mb(p@+{DfFOF``q-WM-Bz-a7E!$UbOwPKMXqzbMGLcOSb3Ry6o;i2S3!<|8YihqMGP?>J`U)I^7bM2UJLRvm`=dQ6KL+6a}+Ycyrf0(kb#9x|HnH;Lc5XPZabg&17tvfXBfo^XXF|Uvcu^?Z0i51ZtMkC{#z={<REwu|+f-)qi_!(m2Nu5wgknUw5MsaIC_LGTlKhqNaO>4(b0~QT>|I{5j*UhW;sxfpuEX;6U`vxq34G-(FhG+3;(9yl#rrR3cjQ07WJvt7~mF-7SCW%(mqt8iP0zlcOt?X3D2%*-$akQ1qt4che7+hb}!OEYCY*VCO^GdK#RBPY0Z^bdk4kD^WgQ`VQ&!!R=2@0T_rbQt!rsp`7SB>qZjuc$cadjB95RBflY$mAEde|X)YJuiM`t0%$;l=U*6|@E>19gRrX06AbS+Rd6*?{DWcgYNJxf<F=RaGuO=D2Zo6}CyvWlPtN@|Q?wH+PzrqJZFs<H^}4<=sg&W~G0Vj-(h5x!p61M84eKVv~wMTX893e?LluJDpD5wkO1CqHZ#nW2bd*l2le4;b_2bw8zvfWdtU}X2uPF{w1QvMOQK^-vIHDpFQ9cTZ_?l6L!Zes+nxyZD|pO|MKA9#Gp|m!QkY0#-G=hfq%Ti*~v&0HoB8xVtYX5`%`~fa&UEfh5ZYVPBe-smu!U-knV^{<6$QRv%-YZ$zv;i`eISZS&V_(OpV#ZWlFe%Xu?{&Y|Pd3ue->KZ3sjlOddxyRgXBF%#TbXO)0)JXwQ&aS&TqXc84*MeWoUfKQSszg0M89I((bsBZGt7##VO}lgQi;t>b{Pv{g&js&EmIo;77iowq-?a@+FD=3`2j0AiBklca+FOqr2XER41uO%o1Kkg~JF-jDtCVh<jTOaqwT1M2wyiwgkIfQcwkd-zIkkdDX;m2Y1NG`g@C1{7M{gA$s5w?))1Z+UiR-4}1eF+#|`Ut%IZblb|98i{wp)(cYlY*LOwa%Nz?m&hmnXjp@T14<qE7m<62Z%oNH&^cUZwIVfeJJ*k3<x#^1sy?Vpk)t%H>J~*9XO~NNq_R&`fyl{5n`^KZ#|dU4#wcfz_E2E$4~_0&jsHS;c9G>w;S1Q@0GCTcSvGB2H4`iw{?TyBK=^JTz8?x_JkV~myUa=o<wOVUpyD4{cCYA~P=rDuq$mq5@42YBbn7_@VKuQ6iadMg#x4ec6+&MN2J9HaTAAO~6a|hDWqj^AhcCTjMVc!0jKn^y+#6dqB@QKSMX4{Xdiv?Hh2Q&+z7Y}H4HOA$J$hlu5$066!&pSl;h59q+1yvero5C7!Na{s$-RvG!Gr(IhwX#W9DkyzQl$kzQ<y;VK<EVI*BZXs`zQVYS{0;}@fhEs06af}B%QoYle-(k&@JF;Np?sFw7`fzGrOP*5~3i;e>0&yQ^A!2ql>q>f{bH(9c4rGwUjBsv&ze{j7QMksAS%4SrLQIE*m#sm(qNnqk-&(!9Jq~B&%uBB&ctwLZU2j$D&hvmCY-iRlPXuCsw+dPsTLU78Y!<0q<UGHd!{9jZq}n`_fPL{ZpCq&jEVU6=E=k4BZ;aJY@~Bo`dlC<-JU(E{U8tXb5yU&5O3`0!c`;tbTOTI2)zWFNQ2j&a#N3E0Cch+5YFdQ`jn&1HFegglO(WCwD<%jLH|coOwsAAWD{(VAB+lq%;mC<rIY@D7`eZ3*sEPl@H*{f5&_uqHj|cJ^R;{8~4l#$b)4sR<ZId(%+@ILN=?kMhDH%cZki`cDg$P$^~B2?Fohe`QuPmf1AoQy^aS8p`iiVl)q&SA%fq$FVj<n%!mWGmA3<)#}!-c?|`o^8CU50qj6p+oQ4d;ig&qECZsC@vbI_J4pWrv8Sw=(18-ZDHKUuCcet;61x|PaFLsj0lg7{#Y8oShI@;URM0w`5Rs6(W&ue%D;~2OG7LDh9n$R<=GTW=ghSnA8)pdw>gx2U8g5q9{p$vDOaW6f6alHEIT~r&R!G!t>h@+sZ{$N3%&9L)$uY$rs>7n`Ywo+>576D}n4fF<Hzw|IyL^n3lP9w&dO1X?A^=vCcc~rhh%#%aTi;v~Lpx1D#+Ld9DCqw4O8*ECoH`(<p)=1cn(WsHSvFrQ4^ngt2%FSDH=Cj6&Bdv;ejfHHZp7iBaAi2E07N(~?EPs)Cse={oj;Os2J6mplx}*MO{xZm_rfG%aY~WV?2i6N7`tRc%zJTba+6-7&IfZ};m(a@sl?B~><-yr|1|D--_*vaYJ~=Ij>IUz(=xl?kzM9+iM|FV1J#?#A+t7{&y>5-VE2<iXhQAZTXiNSSKdt@yraYb;re|_Eek)^-u4S<QaML3CvBl@{4GU{S9pSUhGzofDW}`m$aa)g!E4b4iKjAv3I+J}HplnN&G=ECme3CLOWp1h#%P;n6WEPun@LeRb!k$_I3a(mh0--F?>k@1cGLAFcN2;swO_s@uml>Du<}^-3Zv8hcmR>jVf^OWbmzmmxI73>tOkpb~*BSLvuPfY${Q|fiJ6OnaZ@faO0U&$82#Z2@%|)4bu?zHfh3oPSk@8Plw#1{na4$35z^qNJq}_X?K+*onDnMr#Zd~It9SQ{B!)~L~f^KKkk5`Ls-KWx$>KItaKwtelVymKPk4@bc`;2RqrNmk+m4enIun)lciX=h9*3=d2g|8%`Q>KR~OGyr(!P+nBfEk;=H;;jlQ^vscf#m$<<%(@n-;GUY;jY{W*#DNPpvG*MQ1TUaDo)M^gi?S+<?@E~)G8q9<%b!jD99@Ss|b94DTU@B5BrREcDh#T+Pc7qPF1qGTa8wpR8&jKLl3bA_`!aXi9#C&7dAC8No8Nv()TkV)^2h!rL&nR{;zz^3LPte0|8(yL~4;Y<clJq*`zCSz8;T2fZcJNkb!d$d!$<{A>Bm36A1RaU#?iz7m^a}_`(&esR)D*f8epMo;yGQ!W&~M00hK^epR<Aoc1^?vjM~cKGLeTI*eR3*2_z59$mq(a(P=q-I`)+s};3H)h%zKChJ6g3aJ+)Y4dF3ii~U;F)!9L0B&>r++uuvUoLItGO37!b^%z22$FJ*T|h%GBGv#z$RbMUJ_?nNBhKohUs7DAA*6-yY0q^xRKo;b?Eq~<RSy>IiUdC}X{g%8rO9by9Ju%v37yRohZoCv;#8H5z$v2YhEDOk&^|Sm7VMR`4|duL={?$6HeVb1IP8eb#fbWA`iN2{p9xcvL)B~BUp|kV!7zU(>OZ0$xF^3!v<A)aJ0&HgL0f^&mp)<-&A93ah&Cig%yK;z;`~F5A+f>vRb6xE6_&9KIl!_YQd;F)c(AZ1mcZ78*Z%3()@>IL@3)-afk;LS^^2MGdxV8H7HT^cW0C-K%TAmOykvmA5(nu3NstTgg1vU(0P<rVyfBzzr3(XU87mn<=e>zvpp-H`<+H&92RhX{Abo&s_h&E4vP?QDMLr)us#bArCPr1g-q*v8OWa8?U_{HUz%AL*P~w@zYb#BH=RQ{XdD5&!Rb9nSTF?Av4Q@Uk@G9Lh`{=|sneEPx*ZaQfAB`O8v$M=jt78NstKDVB0%c&+;!FtTiR&d{D*Newxus8*Ic!(<+JOI_^-X_1had~fOd-Qrb?>rpf&8jUEcp2z04Xl5SS4gq9eIaE&ZUveft%=-X-!eXR1qwS`V+w$5-PgpFriFJ+HIwPxCmebCuhkH+dd-)A2eK`{HzB{T;d9nBKuiMK@7j9T|^gd?bLb=(Yz@P^%2xp<@w(?gzcYEnz<6KxCE^hFum))MPhGK@g<I;$707dS<yQ|PAo%8>b=F-#TGxUFc>?;z$si6nu0SA3;~RjQR~cioWsL{En)ts+%tN%b<=}VUJo98p??(HQ~bI+Tyh-lPC>qHW4FoBOtH_K>p1-v)aqSs-@!6?cM$CrT7Z?~5|kl#Gz-2P<4&a?sLa=D;QTh~%^%cQ``F9u(V}wILH~FyLwp_~?n%9X`lP3m#|cSOe^k6G=<wI`n&!p(n#Z|I6p*36X5h`2@|-0qhyLQgGkAWgalM7NYxL@r8GJVH&*u0SJD8^A?m*tW<21wPXeI8hDgspJ{FPuT#K-KJkAU{Z1;6+Z;S#}>iT9m&l+mkqr3`X3k38-$^^mK4&(#GT>y!cCdEVC9GMyD9y0>QE=v`&12uW~qm^wPTPDG|!AUK=5{UGM<nCyG0xn^CJarcwwAH8?DoE;F&_0D~+AvvKxx_N}se7%Ksw}R3k?DVNcZ*0>E#v!joaGAkYD0Vo#@;A`F%?-m9ufXNk`Ce#D`6J!?vy)<QhnL4n0)Dc3=0-R+R{-zZ&H8G%ynaqjhONE8!_BP45?!x2`zD5hOPsq?5Q{-Bjs!^b2Fvr%#oVizi>obx_B=+2F}H84vca>N@4`n^7y~24s_S8*tjAeQitYZ1zGPD2B}fc%{&C;KVS)5n{LNxTuG_dnpEhC9ap_bXu8D8JXP(+f#ZpSS2QHc0O`uCM@)l=qQ=bYi(GLkVGil<NNWWunZ5L}zirKHXyW~Sw_!PO#JKwfUHOSg4VB8DT<j@MgV<p9cG47i2k_M}LS||-;)gM($Jg`A@?({p@pj(4c7E8TRI<j<aPS_wm+zVDWV(!}nRh;6m9|HBujO&4v7L|derCt-{T5Ac+c4Uep7;cPYlr3WF6xZ0@<@vVW0`5?EjkH^mpd3MuQ;aziJBs(lqHJu==dh36Nub?=R`z67pr))ijgZjtgA3vI3>P@7{Q_C|<BfWp>!w2AiV0!{@bx8a)+i^?74mG&3&a(cvmuRji#PAw!zzg~F_WWToKF1pbGDWqZq_~|Y5k|Ml0FsE<)@<*Z9Gbs2%DJb#QQBq>Uxm|lDKhD8GCN+Qd*}fI&;{Dc~#aiCmOgGz+zERf@t|WMpNjqI0O4@8;H_^>^R0Xwu&MW<?&DK#B0uGf(~op8Ek<7ic%m644@_HX-mSDfE@rhCy4-w0FeOI)#3I@>jv%1H1t*JOO#Ra4W7*DH}!5s-Vq|dkX&MLEkWsJ>Wal}dxdaNxQzE<=ye#rE13?Gk3&_otZvAZR}S+FC-aM5M4hRIuybPFXU)8D>r~Fnl;mHy#|Jjd(8kg9gi%iobrUfDnCJvb+lbpTpwd>4(75Ob$|V{O^4i!48A<!X3I(;%xJky%mzM1XUTPga>!C%Kf^#pbC<VEv#TALly?bGh_Z=0aMHcxhm8#M(uhg|gVwVzPn3$62+mMnr`Ct%5ejL#qH4R&`V9?#;Cf|8$H;k^YY5U;$_f@<k!|S9fUcdi>KMpV;PBl$>7(f1fyo#?sq2YTpP8qFX`<cdK2z{X30dA<(I9UyWIu;JaCO9?!j6<oov(1D=xx<76ZvRCcP(sm9W+IE=;~@|}{t)P4b<p8#CN>+2*MiuiRztmsAR>Y=V+bw|W(W4?9r<9U4iPaxe1xC47YAyqEB8`t<tT8c>k1?4@(Ll1uNd!mr(G<(1;aGLE$@|iqC?~G@bXVm_@D>Z!M_BHl(#Ekc-evW8WDojtWr_UCZ1(RHkoiQL4=G%*0M`9h^yHTw5$t0Q<@BNDN4Pygb?2Gg}?@&Kj#VmCP73QFAVOGR+gt19un^>5rIRc!LC;VWbsfqpk*Z=g)*7of)Q)+{N*8tEy4(i)d3;~L9&5@K6M1*89tENWh+NwrkV_rHY~#O#|Wf!d*#)5+MI3-7#buThq|b9YHFPagVG3KkYPBJ1VxJ4qyxhcQ)2KCl0;@mWJKh`q%e#De;f-`4XB1^kivZlNk6;VT*RVrE=sZ|So2MQU3Ow9j%<4&9mughFY%S;VaTw$nxs?WM(z-3aDu>Sev<}C$wkU#TNAdglH9y){QN5m$I{!}SOTILb#k$+$}lPLh}j1M1!@T^J+D!~@Ve<`;Ig?jaQ_W85k7$438uJJ)jqN!12^<7j}VB1vqV=ABwRnKOdo)d5gi4>=;<^-r78dZrj<hS{J(#8MkjKJgTJcEDGdtCl6ln!e`PNE8z@<nvez;XIpXVI-N&=;*NfL04~hs)#ZHw1udJk4+>`$(NyJL%GVaB#ZzAW(KUb&^Ba2i%27e%hXbxmvdw-NhiLjICl4b(d{ev7G16QOi1T}SiISUWGH2wE!?RcMV<9A9HIT?-Hzpzukj}IOFbQ2mrrL!r$HdmtKm>J_^u7C2314hgl!;!9qTI!2u&ai=N#~N$-0>7i2FZqq+;M&oK!1dS`y$oD8DR_az7QWhEsUyE>@jttIY3zKqQaQ67?Vws~tKFr|;Tc%w8~Oe&lF<ski@QLs9RhO(_8Z{P@?sbA_|xfR|49xTPyB_e5{)_~glyEe{Os^+DkBft`;t?oUY@)XAYpSz<%_qK8D+#JtoR=IXUFHCu<Kn#z|oMKAjr8S(MUs8z<OT6ZFx8dAww!`1PNac;%Wu2gLoc3|6jmB49s41@cK~vjG!ufX%u2vB2*z96DFShv&s)tKP{mftl7~U;Ijm>j#d6h=$!STDx^)wfFyvLiflv#=%^*|W~;^H+YAh+&%2GbAS~d6<g~9VM9p9Iz6J2xl_kQ`GJ<CPT6StrBxb*F4UHJ0{OO*w5nI9nrPStYutgtwjE;j(ItY}W+wOI5r$fACGwl~Nt%$PX7tV(|=sT3-%otnI86nA|Dm#Bt#lH^+B$Ny^19JmlBPSnYLCjnD7T;wUCL)F;ZcM1{$78CsHKUU0<L<HE33ym|fIBoBXneevl41rHOD^YMNe#%sS7S`5xn)M=^q<=Uh?sdGL4KN|=)?|1FBe|2!n&!$UG9IXEyz=|ZmkB@WGkUl$;TY0v4b-yybbfms0E#VLj@_tH8og3=Z*4@xeaS!ecTs=OW7O#D&Nlf{X?#XIwj!Bxydcm$Pzpe7%oW0@R^1->vQqD{gnhjilI{AW3${jP}ZC}4-v{SD5VGosZ7q(sef90z`Wy6Au0Qqyh?N$g5b89w1}*PKoH_57|pmCCWtXMrgoB+q*|QDgoN8C+ZRo5pJy2gIJn{2uE&rDtCuK$kI;w00TL2RVj8x{?|n9}Q)WsRB}te7fM^Y&8Ks0;FDaliiA7XdHeWV*X!7vK%+H1+K^6<l6f}e~hW14KrTqohk<$Fah&|Mz%8om9`2n0qWR--~5GHdI)R9vBHI<I)CpCMJ+lb1WA{OpeH~<(NoSfz2rZ-5Z+baxBR)PLYd%M=7g%}mk57SZ54x8ly8)mx38UeEl;?}Fjpy1GXC)OqmwgE|8hUoN<SQQTqzYGC=ANm#%^aT`gh$j&PrG$t*<(h{$^!ozW*gv0L{)1-hKk+v4KiT#7f3sPiK$T>;DjXdly_k!Fs%6A@BZH^e)!7Le!0Oi^y8jf9v+EJhc%K(RRM10y6ne@dqQ@ouiYVhU&JNMDTmuPW+oF}&Z%w)ITSvLxx7RB4&Hqd0+hhtU4D*cepB)Dd>M5ujoLw*4pk3I(()g+@seL~ItfvgO9`K8~-URjVdhPzNbi{q=joT-nf3?p)l{MMtwjP$Y2pggz(;Z6|oir;W72fs>`FQVL2!~URJmt04-jvoz66&n;nN3+YEtk^_PH`jO24&LjmTwORyn?oZ(o2}F9di!-2rgYpPe>mwy~|JdSU-<Mmi3GlcD7$TpW%31oc#K9tK52QCM3KK*)Kw#D}*7o2p0(w!1m%86PRd&J=5qyyGD(Lpsd}8zMW|}ta=k~!39jOcm)XZ_nExP^MC(kZ(5ie!k>X%dfP!Ni$@F<UvSsfdJT-aOaFn3!rhO~Uc=aJmVt9a8ml%Dut@Qcb9Wlr)7r!*C?lZ<Ja#9XmlA-$B4x1ujQZ84Pj7;OpE~tO1k3X9mzkrxJ9Nv+SOwryDRvxlip_~Q_tt?xRW!pkZunc*6Drw?1b|SvydhdLyqN&fDO5%L_pXs4!d_jK(Z<>@o;btGtDO5z8H7U?h5jTAH$YJIiEXNS4YqeI99^>j#UoV3E7w_?@T~;Zq!W@%d70jM*RXPLGFh}ob<WcAlZOK+KWt(3IQe8Hh_e4ZpmI3eqkn%_73h}FVI)n}<vPOfRzT?stg3NB2u0`((7q#UdNRmvqx2BBKulnW>G!)xc=rChc1&O41lG3W9f~h0+oOhO0Uwpb*)Gaq-iNSQ2C5+Y_8_=D6P=SsqtVL3m&tW<Z4%4PwW0hrNdo&Kf_(_G;TH3g#F=l^homkc(uIcn6v8(Fpq6`LUHIFIKJ|U4l;+n(P54g=k|6saMm}dnQotcxBTJrr9TbXcr4^MqAh6jW#$7+eA^ND-3{qfEn>DBJ04BKtP-p%;j`R|*AjPM-X}bYDo#!0K@C@4cyCFMh=j;pHK9+lU>lK}Vt({#r=ZBoty9ceW4ZvEQU(W=3t=p8bZn5@GuTYq|;;eb|FqX5QeiFhq2D}^%?4&~C*=vy4QFSG+yJZG<4QC=b?I;`R1Y2v?O)mY~2u%$+L0`L%5ueiKS;rbXT2?ayy^&A!1@4ln={s>lK$j9H$uHLZGZRAS^i8)=t7`C7<^KeDc*F-sOM8Mm6AA*!+-g#W(c54O$*Re><seBUqgDKNYZsxEk;iFZXB#N<cy$tU_o@%+Q4D1Y^KP-E;oEqubW24uW3X8<%#YGyD7AvYjHzpEdyE7r1Gi6w70z>qqa3`)?Y_tCmK`m5%59fMae8p4H6k3xNOw?<1!+US1m&@PnzGT+Kwe0_^309HzvFB4czt>2dPZ8a;bql++yQjqU|9~(F6A}_LQQd`b5vezK2SA`1##|+IyT+jMZ?Q41p!jIiazDb5vKjM=TT+hr%q<n;sFPBCC=*iCcDwPJEd%8u3tVH#I!t_cgt#TyAVv&Usf%(KSJNoI5%mJy`l9|gG<90@|P&?-s(PO-Jh=2s`nyWtA%T;)E5#65xzR_B74ub@+dGLPBE@`h*NnkAkRv$Z%D$DqG*@4aUIDIb%cT8wh{%y4a5`G{48OWbEAp%^FW`MMjz|=ohUqp8#Ve8zb9b?eCQm1Iy4zdegTC0Jy>?n+pKl>%5Im})G;iwc||J$OGsLe!+VHEj?;A@o-sYLlg@Nrm9$#fnE+??1`+%gH*6O!B{Op^&+3}rA`<l8hNB(K^l)?N2zRRJ8<XhTwO|l9h5Azq<ZAJgt*?O?B4i$FR3l2wR|TFP7{(t><0G`@6{mzEX(mnRg->e7&Uuc}m6N7D9Fd?$)1Eqpju}YnF2NK|18Nm_)wT?kt0?hr2{9+6@5aRHW9bY!N?T6ky~{Zc`ipA}xYvKs;8Spi0+NgeH=NTlLF>co<xRGGk|XB9Xf_b)loMwCeai9osLci<5V<UkrUWqn@{EaA!NC_b5i?fd{QJ@@Ox=1Y(;T`;GzyCKPYOd$Y(%-X>76j^jGYaWvhCJ|r|-CP(j>`jTAIpJiI@ThWJ;AL(P%xwvRzZ{ETcsWLK=OVY1_dSEP5`!>l;aym<dTzMnHCcER5X{qepWpB-i*pTutm1VLlVg2TvC0?E(n|z|5jrek*X&S=#5KZV5XqvX~8sJ57qhe(sCT=cY^6{O$}o>C#oLmSTjpMb%g{NYmzS$8w|~1_n~2n=5l<b^B$}8gfE;V>Ni!@=C$m1Qy@U4M!!W<)Zq~URF>vQAbEgU70?%*!+lugX&E9%&G5<E6?Ue8HL2J;YLHp%3k~Y9v;zJH{yusjI1Vw*JL9Ezj}!T|IWb&(6zyGJeT)g3M-IMI)v*Ao3DI7ICW-?5dv<t=jq4xjnln?hQxWLL0~U(0IIT;Qzm_xHI@vQwy-VCs*&K`tMSsqmJ6*QxHdJGGudTQS<ijV16a7RCYU%b3Yo-wBuUIKKm>irt7So?FIH8E6^Z02wJ{_PiN81Fi_p|CCPLTENS+%{2%5%yUYSnMw;HV|7e8MdA-p*BA8ZP&^q<6l%HS?Bkjb&l{$=vFji|pIj}-RIX_i7<x7h#L#@y%<)Hp6`p&KcW2tl(k$uNvsOZx@tZmL`WlMbMVr}}!-MbQ)H-@|HsVh%HqjoGeo%z-tTMrx$|mI|#;=kVBaCJaK?E2*e<KAJ18tC#QC(i9V4fR<aJOOTDnt{qCQH=EMOzp3UcZuTYxJ`iB(BWviSvB231G-RZ<5xZPqxx6T}=v_24uoo+Hr50us5zf0n7<Z)*EqnI`(xW-IpZ?(30H=qB^B`Vf;WY>cjI}&<Dp2u4T;cD_mG=<rRRD0B+&6TdxhD<PdV~(v!iE1q2#5^`JlAF_C@Fo_)HjhOyeX_+B<v2%YtMsp_U8Dr^sampVE|66K~<}vmrFybHk3;MXEa}50AB!H098y})Hl}l4Q~WP09g717w(46Mn#yvK|&j)aG`#lF~|l``imG5m0Zv;!$9((wbw580hA)^V(id0I4q22%jB~#i3p|}$OD&(;Q6sxLlAq=GD@9$m<C25@ma+WBA$g{6WvgR6Q8ak9$}Or5QoObg%v`O5<OTWK`B1b5X#^{91*Bd7jG&HZjeC&-LFL^EFmspYg+@MDheMV#aRvp*+vm;Mu!O}rPqEo5#osnUwz65zLqfod*KCKWeH1gG1lRnVH2u61cUIy_X_Ur%C{_pIu1!Q%!fZzj@xJM8K_1CwhxR-hGoKg7lDeH#1~f4$q@S;$g!Vl6vh#|=PxO_O@_2Aa3Kf@llw9a4GcO=*kS?PtidF`xIFgx<5ma;2gbQMCkkhd3DS+G0wv>i({TELxw6?_G<aeIBmT_Ch1r4OVF;S~o$v{ix#EM!gDo)<4FV7+PK@XCQD!?tuwULn@QOD=ke6f_JJuV6-KY{ADQ^NP0tDqql%|qgQfpGkU<pRpI5Q?yl61_#xUHq?%!?t_ix=QvuDhvl3A?2xPW51lVDlLP_=$_HC}2W8X{v6ye#LWs?iokx?)6I>>*%UKOQ*~N1T*RtVD;Y3Z~`D%)GbeGoKRMQaAqMUi*f^>{LJNWkI=Y}^hu|qe|qEst6wGx59=ZRqUgOmkU>}70IPNTeZlv@hun#}=8$Ormc@<TO>%4Dc`Ol29osLQ#217Wo(p$shfY9a7dp*TR(&ND`u$e(nwNzF0fGK<Laony&ydM<31m@Vr~tA@tCsEwfZBkqrXMOy<)1SnJI$I0!(G!Wqy(@hq_!eXRnu22;APKOgO!?XY{qRuQ}0+nh<#($?SHI<Hd!fU7Y+($SdG+ABbZ*SC>V!NE7i-zfoo6dU`x+q1S2t4+eh63w1%G>L@AH7c(<lE7jx2($65c0xN@<+Fq5lI7{k%r66;f$eRHB!-}iwP?VB4GbL^Q**ekJS^Eg{%=ptFtf8%7kJf7O+<Wj+QPLNW-8`gbq=l_D{6y~>xXwS7m()d04zkVk$Cf#(B+l<_zcukGH<++TdR9nnWe-HaTD^I&@d&H~@J*6>Y_~TubOZ39@5O-l5IwHOk{REmD_%#DyiRkFnXVK}nK;pYrb?7=ZSSda~jcx7J-;v-bt<QkuVmD<lC(jrI(Mw7K%b8@H!le0X(e5lIFtYSsuq1kvu`$)4h8CY$oWo^Bd5JEh&>A42bd^q_B<@UrW)wuSLBi4b;%&IS;xkv`jKyMn&Z<c7|Nmiz5_>f>7o2Rf+fp7kz+Ui?JkJk#<WaU<^ve6E=g#pcVOwxx-;yodOi91l<h=42(BmLNYYUO(Hl>EO*4`Ajgx}(NI2U;{gYYGnZD-+7OvI3iK&OeD+`8aE7+5;&d~5B<ETY-&%D1+lQB>0wfh4c%RpXEwuorp&)~(R2SjeoT?4kU#JdR5yD1h%6<RB?H_E4==y?28DR8iT3TuArlhyDwM(33jPkqXAu#-(~*Vti&FxNJ<U&4~<vB@I-T@;pYo&SJ)$5v=80BI_95YkUu=DajI#4qVh&y=x9-8d*%nx*$<<^i7YA52JoKgZ|ibA2_kI8eqbqz6H}8O4y?r=(lk>eom?JyQuj&#-7XDn-bao1}(&I^y}*gB07c611%nIf{EccaU;ww(P>bn0&@R*EOn^epH`YUY2$_A=r;0}hE*7WZ*AaB#rdKc?#cp7*=uNJb!1JDUs=TBp6S9AggLxw9R(Yl-PZdwXn0}f&hg$dX&mdt$?{eoa&<rG6O>oHYSK~#7?#>;Llz6EVo!lTP}{tt%^;zW<Dbi^?zrO9x&F!wkSLNyGz>Hzk2Fp5i+om-&+|vJn1kOO&A3QktGHGtEK}1Uy_W!(X7)Rrf0+)!=Hzi@3mlboqX~Qk=CfL?bI~-4jN5g7qtks^-7#8!C+ti|Y4-*)OyJ8bkbWWrz)uKA@KB!jY6?k}^%0WTl71W<Qo(>JT-}DUN_{2ax$Cea)wHWfDt1x5mbjt(t#5xRSw|%)LJ%Zl8O4SEvBL3QQFnCU4T)iI%HqK?LC|<4jRF|37|<YmgrCZuak4PwS_5Wdr>hxA(J+WMMNl_MQ;j^Trev!cBjUBJ#~^@GnTg}#;BDoHDi~caG2Vgg0Up*SrbHO-ETqwV;;_zCwL6UIS=!l%8Q+0EenCBwnvpeZK)kDnA%8zPh=AAS3~?>rxX1&z(k9I9`RoSG1)KN7-C7flhW)=}N^(~{x1>f8wgt4rV8L`tR%oetnw>AZ|Mv<&3bku+)i=3%Jy}Zn_l!`lDaw|5hh7#yT%78^PZ$;`F4$o@qreJYV8&3ndNoeUJuv`q88Nm<LlICH_2B@~R)T^kshQ`q#$Q`xMI(A$?ZWZsK-`>(orVKpJL7D*)WRGv+e!1GS+8qHLAVA1<N$(2D-S6f_;5YE=B)ZkIXl?_@Jk4^v=tAFlY6cl)^MZ$B|U~PIxWHhG2ca+GVH*K49YDw+SB@iKI=TrK6@lF`BU88HV79D(&iXA-D6|x@gD~}Aut%1$yFYg?!>rnA|C2*ex+0FJrdGlhWlqfRE%!mFC4*%b@cHAYo@*uyl*Wncj%{b*|Z~^4~?G+s!T)~+aRBuO}nYr{5J=;0H5_E`35-_E{j=Q!lO-y->AbQa5pbwcQ*iJjIBwDLO(5Gu7Nc{f86<Dc3c(?c^dE~GNR(~gr{##caG}G6yc~0Bi_3m>jV%zMq^~F-#o^C*Y_x`_pF$Ji%~Mw-Z0{bq1dkWSxg1OTL+hQo0lsl^poYeI4BpL#QMXHg*fC+G0rMzdnzaK*}V|US<PbPI}K7X85L31xYL~hQ=u-FaLss0yXo2#oBKnh^Q_fD+B~%=#uXpvYZFl8&8=P|0F9?|`!HE56e%_ku>+xrWw3(^I+L}P3Fn~J#&5q2k$BbTlkZmu?#Z7?H=*K&*?A1~jDL?`^696JUVw2rbkh|*?d@g=Rh!0qooCekU!1pdW)8usLzG<L8*Y7zb+|FXO0`>#LQ(76brn(LUiJkT+fMp?P3=zAVZl8I?zq;#LFx?k%?ENZsE5Mf`VzU-(c;Si?*1uulx1EaYYR*$0OsXK55N_2|L%xvSrNH;<9`4GLI6boK>+FqFu8}(GXa~1H!n<FXOCs%Y8c@=Vn<EM0SW+8tQm!j>nb4+4);ZU&vBGzL};Rp8NvlQg~%zp#G|K|kI!-s0k8@nOj$524IRK!qIV0===%^Y+f6UDa}i*v!eJCKE)0E*Cc~*1YI-*6JWgZ^s2mW?3nCbC<lxW+^4(#ghN55*OpS5erag>Ya|_z0#XSl4hM5JirKjW$Yw&PHCY0tOJ_r9+<M1ss6x2jlJcqD`YLsW{ZZU~!fpf8NzNuTlG*=(Qr;Ui5gjj=qw@2Lu#>MhX_s`5xcrFj3rjU%Z`mmOkh+kdc9^0o1-XG!cMc_4?L!h!G4`C*nL#|Nirj&$%?ySKv#xn+?jDSF+7=)~9(*a;zDruyx5_VOq`1D7OZ@RMIztof@hCOXj8#mJ=5|2l)XdzO}6TpzzU4Kww@4)itSM1;cL+fET^{x)21;{lr62<`5ISx*sH$x(R3`{vi9u0!;LtDfVSc<>tn_+>}p<vT+03_i^%5PUzB1w>khFSZWQfR|eYRCq8&&`p;Kld<|G>VqlzLJSTrvblYs)&7?*e>(gW8H?>V_}uhJ$uavo}f2Io)PJ66kgb=(C)lFa0^SDz5uJ=F1a1?oT0M{iRnkWoAzgFr3CP{$|PuhOVMQ5raou9yjR{d_mUGkt%~lq(8Cve+^n#`zI+YOB1WaNV~(eiq(2{VjtcO>;=AM8Y3flnloDU&ANFTI+{)O?hM$BRS}VB-W56Q++P!zuq=~TWzKX>U$h#_@%-Cu}JN$!!BU61BSOahv3~+(28iK#N|MjVfd3-#1HKE`f@jhQNzvS<(l<f&SCF-yVJ6)xoT<iegRHpQm8%vAaw!ihc30>v4^>cG(1EZm;3y!HG=Exwp@3$*}57d|DHmoA$QLU`TfpRDQG{GE)eD7=)#?qYw7fE6sNo;Tmud8&{>{%cpfq=qj$0`Z|z`(Bj0(uahAXo-=+9Z#dDg*&KwNs+l6XVVA^<!wv-qekXAPgF%ITpmBy+Qq)%vzbrtCN{a?Imtl{TKVuu@9a0gA6H>kJ5etF;UYiebCol<gnyrjY-r)jz?gk;efie0C?Y<by@i+lUP_h)GDVY8wb<g)1lJ!WC8CgYok^CuVYr83P$x9xl8TwI!0;XU~=J+M$ojQ4;{mXAmGf0cwFLqSsneZ4$U3nWY>2qBQnUbhUebZ-4G2&&l}0XUt5}sy(}PTcwi*>2d-bMnWD>EskzCV1Yxr80?C=`MOO|_c&VQzFro3rA&NS6uJQ#>m{@BR%JL)`QZvAaEnI>r#z{zIXaC3;or1{F&XhekM_ohw=>7O_MamaLT8Fgu^_AE?=(857Lvf%2O1};Ypsv{)VO_jMO|C+Z)fjKG*-syr@@H^m`at$=Gi^j4mp%|7=ih*&VIzbJ1l8DJ3WQ|?2kct=ZfSsLL`sf+s@=uHRY6x@ae%GRFYr~v{0}5{n0gQ(=f@Kw^K34$uK)pUasb#&HsI*<V9>ey^ap6LTppr4;o_;yAt|HrMAUlZQGq*xRmz(Y5%MH`S*B&CxHi(vmn|UVD>xN%b&d1Ek3nSO2ka(Ygy7upFp@9e<~y6@@BzFTaqWX}3W&6aH~x?MHVCjIbJ?B8)^2n#0Cti>C@^&!!qk7A+>l}!5fK6OD}Afc@cXKmA@nLWiR{gUn}ni4Xkd_mFgO4-05<?vmANR6B;uThu-FUsEw8_x>7b<((wZE+M4t1_k*I0I!9Y)Qf&ahGYLoL(en{dl9<*ezNLd3PHXLcHkUaja``1sNX96lJ&{QWNr~}MvvU_}-Ntk1G4#~}b<NTYC_btvh)7h?LH~E4)EfbgCFNnbeD2>j`VCb2i3SduP#hO3gZ_$?UDfQE*3S902rdXTnoXMA*22D~*bi`r)eFGp*V3F!<=KR~NI=MM1B{JYg!`N99Bj;SEa??5R*R*<y<bN;`;$H))qfp;u8}!;Lq>3!}i2;G{sIfAeENejs0bwZ2A%hSh#7TPM&}_&=(lA3LGE$ftg<%eJAunqe$Z*oJnFlMRJ`4#_pnr2jLqx&{7O-&l1U2auE24o$*IQ(>rIXuQ3xW>Wpa<^4W2}SUps^h>_Q$iF#nk?Imo|nZmr<B~dVkSN44;+-?TS)!IOQFgETy6REw*Y9lTPqI89Mbzv)M6P3t^3L9(1Pz5z=V-rD#zvunmGM-dUh{VwP60!eKqtA511pQGW+YJ8rldX!l4$Cb3H{xc~*Dvopr`A;`sH6Z{|`@GQ!-jukeN5RsKEtzJcs&BUU2Nde&pJsyB6@<LX;2ck7#f54pv&y<i>b0!%{ki&qP-uf{k^*JI8x2;4#N|NjFL;t`)ejC;K;LC<Y(2r6hPmbu#IYr$x7qJx#1QKUbU9QEL8%C{J1c)t6YGhbM4+~7IiBnpa<&?arVB4y=On9*{xc9gS5+@ZUQJFmaZ?=P!(E~5GS`YqW8A75*r(bNKA?+-AID#q7&$47xgDjCvslWw!jFhYWsoFZ~`*Apdi8n(sNJIO7KjPLG5+=XU^eZnfK?y>{d^&Ms5*rrI^jI_!!i<`ck|mUFlj&B_?#VDQT=<@S$)=Z^s+%J3=$z`s`ePtO*|6+OkB>g@NVs`J(qRhlZ*XVr71-d_ks&wAX=k2_O-Wbtf-RrDm)cpkE8eK31Ut&SAd~rw$RG_!NA}_G3=s?Q+F?Ub2%H%Rlka8aNH2{^dgO244D0jlv7tCW6jqQ*=tdWh?89pvr#<@gW(o|IV8uDMCurn69*|Mt&#C+-OTtG#W@YkG<#o$d_Jf$bLFD74(p=Rsf)eHFI$!yBKd%PBgJ)@fe=c_JL8NSy*K->};X$km;13Nwc#l(=)60SNQPG}H>Js%EqK*s9adOLis%)HM6)O&SK?@pV$g0)D;RYoP|JlTX^cL41jPsQ#9D3hi<2f991udN!E&{j}z^J(LQfG#l4Gasura<G&VQ@SPovG4O@`{#9aSBm;|JY~J_I5|0oCN@#(x6KD@!)_Rk9HnSh=r7D_f`n%2Q(26-xCHG%nOoWxth^<oj#{L5i&4Nu+x$N+#)nI#8n=+&{@hzAO5&WtRN6f449!3{6LaG1`(skgyC*7O<l-+AeVTxRrIy{iuoh}<RqjfL6={MW$Onn`TUKMYHvSq$Ez3-^<O1&*J8sfM9N7D;dP;Gh1X)7Rfm&Aqm^lFF^JC!#yiN-pBGhZ_GnNj0vMD7)ciw$EKSkr<;%lM2&@|^80dsD#1_mOD-wpN3-m4mHC*%4APSH)jlj_{UgtqK!3^YdXx8&HMcey}r0il&&A6DLB5I~($RC$mKBq0nML*Bhu`nNAy*?08*}{0MV3g1cAa(~3ySbME*}RhnH(L-`U0Vmz<02++B|NG*V3v7U<sF!J<x%k?>ydKhc=IE3ufq+sC54POr+86LxZ{HBx9uB}niXOqKW!F8{67@&rUb$-#x1;jF<%$85d?KoI`;JmfTo_F#q0&|;ymeW%^9ZVb<J`Wr1Ggy5uZ>PaPOX`1Yh5Xh3;TVJ2<p<-_|iiv|yq{<CtR;JU%u8r5zRm;)R&#n)6O{Nj|wNYo301`!avshtI{W7@~3ot{QnhaOYqfew7Wa%Al#f8Fm3=%K;kD;3Yc%Ylzzz09deK?GM0W4;vYQZygwprke%uzfC%uV3E15&9s=E^Sl6=vX@qNZ!T@gEhobdr2ilNhZ1rELIOGhm*xnN1SUiZRh8NJFpV%n<cOY>W-1=HOqSahu3^iTr>Yv94Kze$?O_z%s_N0vQXXP(<5%`JF^d?8Ii^8Wkmy*LR>5E}7>sK;M&ikNWAU=*8xa|WXErcn6pvqd;}QP<D%aPeT<3@ik>0qG_~s#}>|t1jffy#j@j&;T|Cp%Eq%%gCC;O2jB`Hzp_z4vKt*R4){HbTmQ_h^6AtHQ2Wej5q4}}7eYy$@o2@;7&0Z3N@>Gdc2x`TrVavNB1o58`gk^=`w<fQ{khrr<(xD$ZEM5R+>LMcsYMwdQ@chE@Yj9W6D3q@w~-t!4`j>G4hyjOXT^DxN-b|4305}!O1;#3h?tN<X<7M`^aR*13W7~$8_UWuhEA6xtHct8PzA-hg10TQ7+-I$mb;6p)%JN>UzS_|>Bd7s|<(B(sf1tN~8(qB9$1O*^K9DuC_h8i!$j{wA>!7)HI{iT#Dj*@lB%IhGZY4q|+(?)U5DnY`71~>j!NhwTID@`h8y%JA{gvbI9CUj0Zr?ej-x{{m@AUsqFgGMx6GC(jOvcNkw^3UpV_fF0^=Pd8#bTHoWN!4kHrfXb}@SR}mPf!PGB^;x#@*gBPNEqtlsLJU7ZR82b>aMd_DtwZyjRO@LhKU^)#EE}zFdHbuPKYGyP#f3=Qvm}a4iXwTL=K4{6*8fK1PovRB2{bgga!u!vcmb8Vv8Xl5&T-|4yIHi2Q>KihATzUOHcta;W53EOEXew!-K;D4jd5v6H9(Cu212lR9Z=j00O>|#598HWO$$eApyU$B2U=)E|75Koc{sfG@23@bhbw4@_Gh_jwG}fzTY}k;HzGFa>i$`d=pbhDX!5oE^bEIMebE(%$za5b|@&##&=EoP}9G0syvlUBj(W<+Gyia!I2tkLqjuhnf;=C%oj2h=5gtncPcQ|(@&k(Z+EFAWqcn+`&7pK`r=ibbfYV#_XV)1ipr(OiY&=7(&@}c#V}bP@5bme&ql0e?IYrZebw2AOCm0!Pg|hQH0a#~9d6Q~3)I}^;pO!=_hL0QbZL3xFcT;4c$rLuD0Q<V8s*%e441*7DsH72TVq#om}KLlD-u8S`Jq%C%Z^yJp3q0pN$q8vKXhA$d+wvV)+wT8OlZQc7ZAfSEdI5fDqK<--8iYe-WiSO-^H|gzck})&Q|0(Sv;P&UWnUzqblcjCiLbDzc@uw!3hhG5(}@mST2z;kYmJIIwFBWuJn6SSKGshIzc6FC-g}jw3WJU?KztEg<_LlXA~=rus$p<cjmvlIu-0p=_7=BdQWG<&I1;#Ia{)0Y0zEHuAv)0lTU^in`UrtS806r#&-_a2$BjDuVy7FKAyKjht+e}W<Dw^Q;cz7#<3(h<2;9PUVa+tYa=L&B84!_d)6oUyndl#MhmlNNgTcaNg7>e98QK^JlBnZ;n(}+$}>uSU=)~99J3g=$QO(jYzYoD8wrfiapf#u{&mH8Sr(^U7fgmt+2yj!b*F-Sx<DJJ%fw+-RaNfLskdoRV@WWq=HA8LD#h1v$#IP1mc%DuU?PRiP#6y?mIc6rBE#pY*U_Fgw)U(Psp~o~9Yy)=&|Rt#zJ-C6ip9P5@bl^1O4e%5Nd@eG?)p*m=CJ(ep7#4Z_tI@H<fhl@d);2lo;_={yn&7@&f@oJrH^cEE;gP}d(vkz@1CYIK3q1*u%~Okk+WFY(VsQ-ZV?a_HVzmC2<Vm;WRBubwH*%@#|MW)<D{Ya;yCq3F55F39ea;}G{#Ef)c0X?%dnBLKnEMvpWcJ*3`BC%NFl}nKq6`|QH)$(=v&rA%m`gWSa>q{vitxhyC*~iyR+<dSAJb&4(5-ywo-&Fuj1msaZ*%`E%%nZ&X0aQ&$dA8a#U<!TtrkE%NgcRmQ`b_>&l)y!CccRZ^o(dEMu2OgVQ6DVY56=$W&-LgHI(>D{Gt)J~;VV9F9_kZMm^tP?@@zIF$<<&6KSCYtnvAE*OjGClUz@v^-0z>ZD)&C-)46BdR%qqel6$gv}rwqz}n=*j#PIZ_21tVUCDMOoNG<F&L4*izWP0V52^jegX#n#|#zt#-wx3OV$(1x2`jB!zQmf8yjY9x=!ZsH>o8X-^A_Qo$*opZ1%6QFh}vcWNd^NXU$E}%j8PYIx8O;r(%~X`upbmC{F022gmB(bX{qya@J?(Kb2;ltmGI+8%bO;)wVZ&%enEKpQraUK3stn=_7^0B~KgkM0*mGh|7yx4IBM<_DarKVt+=-{)^Urw78{+MybY0gG$mxGd|!KMTe#6D)otLdm^uE^qa{tk*gDGH(mGR*fNp{1EWEmtEwBMks(i;94)uK(#w;L4Y>Aqr)N3m$jLC>T#=$t%Baq%TSIJ<8>}aB3FgYuZ=4c{*wW<+=fuiGQEe-YZXVE_UuaZ?R}HVBq2Xz)!pSNStHA7@Rh~t=g|l2`S#Y!2Y%Hg&jEqX-D$T2)G>+0VK>sd82=vYM`<5*#DpzwtGrpT27!SjM81}M^g1pLcuGo;X1{fi*!6B{k2-h_9@BqSq<aAxvGqcQ_*n61d(GqCAM@GiXV1`Gy1DRI=!`(6E$Hp}eot#Y4{RGMh)N%q{`-znBCt2pduIsuk$~)_Kr^yomE5M0ml(Q(wb>VW>%zR?*6m{Wpr~L9fO(vaP9(H-Us;Wu?tqb+qqFlCl63Ss52%Go>$|kU?6_rrXt!Ys?+c>tFTwvBR3Q`cODynj;atY-YrK%{@qfpMtPeq}smVv1_$;-UbFjpjQ&4>Eo!E_WJw3g=q6|}F?JfbE}O<>M&x9w3*Mfu@@Q+Pn5rI~@p<888R!*LeGG82?#9#H1`VXY5G+8kwF3Uc7aHyjS-cDgj)1ZYYvk9zs}Sut#xitnZrUEkZLRNu4T<cv~EH2$OiQ^w}+J^2pa$hBiB%8=eWh_P$f)!y531YMKCMwv2?loh(LTtNQu){EyHHfj3rB5EOz{Bf{dbC&#G+F9w-`W%hYi~jYcEu;Cb^-Ik~t=2qAGfOlQhM(Qj$w?AgQM2_e8a;gc^zTkkNCcFYs6>@(rO76M0>eN6EFzLhWishNPm?6q9>gPyRm)K1q}VLVQj!@(7#IK$5C8xG2m}B<*c7Nr-29kHL%3@ghTgd0_1GSx3^s3s)l1U3Sj<bhG3nXxlAdHudcxLJ6G+YLOMXHaL>!sH>!mi*Z~Fo1sae$XQwx9Eh5doWW8ioZm@;SdEEA~u6YgD<OZu4CF2slp!45v<-37{2)d?N;KxI-T+3>DB1Kx`@5i*v|Oow~p&9xt%mrB_Pg#3+#xf>t@{EQ#7&y+yu0qwOO(}C7D-pC1EMXCvM$ptOAFvgQv&9<`rk=MuFa_yCb<L4RbQl;bor;rgRMp(hrn_hsq&MOR6^?M3<?62XDaw<T3pMXel1>#?Dfi{27B?N^)Be8c)&h}B*p?l{7HCQvc+44SYi!W0YpkDHx>?Y$Jpoo<w8H%R61^`;SyG~_m<(A5+a$&?x_60`UVN53)hY(u=Mk`xU3egs8_c;v7M9P!TOG66?{qU+BD+V{)&7!0YuKR8TDgx>;?)=qWp^6yu@jQ80AuTGt=bwBFl8zML0q-KuQ4zwy3P0Hx^du|w;LAPXzE#FOyud$MOdV&J+0mbO99N(QX@;hDy1i%UbTPK-rA2f-OhL0*UeRf~Fk?QFSw4bLw`5z|k&`XjzO!E^Whu&mVn^P+X#~a?&WJn)-o&_aokWmrUw^}6k#pjxAuG(&lN3AwOd;wI4YLuS@6=?X13H;S>`$0#N|S@fNT5W9iDjozp_YQLMl{{yF{yA>!z0qJp;j995)}T+@}R*Jgi|*Xcs&I}hLh;^g7BWu;;Hxq;@Bz==6^Z=hQ8HtAd%6E&ki1ts&@6i%POBl;mmkJJDbq3-eh4kby@&V>fy7ULENX9xtqUqVqi%NLfdb&kiMZIrvq~!Y7bn(8xS1U0~T&I<>WsjcO}$h6i3!Edb92(?c1mcQpfS(;}bl8V9~?u|8$ed6VNzFyk#Z?|5~oTvNAAh!M2lwF7WwHb8iUe-wS2bTtB6%HHJ|x2|R=suu3{UlNdVWhfQTv4gs4%7bL;PP&WtS1QytYVa9Ade||RsNN6I##FLE~i@>P`!}g_@&*^D(zZvtmsxvpKlnB@Q`vy7_{%(6mN4t4a%b%D%Q~C8_@PkbL?k6eQdsu0@LFO6FKZo`26UP<29^2KGLIi1|m27#ooeF^mQ+4=DM{)RN*an!;a;!pba>Io)lx0)MYF;1E5c0hI+%%0K;|T+TJ)Y&F7Y-!wI|H#<zH>#bvXNIlLY65WQ)O3$L4o3%W<ku1c)#`|<Y4du^I%%6F@|=RhMv{=AyM7jTB;$qW&&XcCsd1!S#VcWt&?2hnTA&^&7tq&R&K<;d`Q3{3+7)%)Ux`RH*yHI|1j32GZ}D@*II94eO;a?hA#b_<f{x3Y*z}hvXrgh-HYHGj1|+tlyCnZ4Q095#8}_{`h$f+aU&;AYlgf;J`pgN9#W`Cu^A(J3g_OWNJl}HJKHIZ0BJ`OVMeHx;l%h{+>TlBl9umSUWOl%0FqnF-U358o2lyTp?|$1yCoAdZa}aLZw6ALa`x+TSZxDk(n+VAyS;vp3Jw5%VUuDcMglrJktOrgi|7T3?N^1ye9P8d-Q$+AQ+i`;MXxjEtV5<efd24<j#!KDeT!Xw-#>u7y?!k-Y?oN;xtrB{g<qN((3L!#N_Iy-jDuhUnZnc5roS=x6Jsm$OAv$|_0(q8CcR?_nG2BdU5fFXexB@F`~)es>;-no34}5;F4$ueySfxA){0aWVT`djC`uL&FGf?2s=wE09%#rI(@6<Uskr1Um&+eyxFARBf_$$Jc+Olvo|8Z(d6<&<6j1dcft)1<06p2oT{4FNQAx2Jl>#(@Rr#8Ug02LHd)H!75o3LN2-_p%JI-O4vts_y5IomIJ&Z1Y!XWzulMTB1n5sWnT1jG?ikU*@UDJD@zEKdg65=0^6)&cYj3pWIqjqB97^RclVEM#BNbfEn?Nc@&j&<^{3qcI9i*0y=kZ8;cPA=MFTSBG&hF_KXWq{{JU*oUT7l++KN~FG`9YiCH5AO2_oEu9#vUxVlJTrnFauCB#Fwm%hV-o*us(xquh9&RpmUkDIb81CqsEb#~Y_B_q>DT8%c&W2@+Ox`e8i4cokIlH0p|vcMMm4bt3^FbqY5(MM3@?X2O88*Lp#8mOnIFP13EDcvcoqvD{vpBdUt!Q|rnp~C&hPZktwSK4D^{GY;jsUCXotC!R>#6gyaMOa&{#V08TW$K_Y*IIFQ2J%OwbiOjuc51V%I|B$|}UN3iPyCUKR!&UBe}k7WPStKxLV`wSUS!+BB>l?~KA5xCblmxnEn_u3>9PT-U;!GwBb7V12j+;dEAfla4yG$Hpi`8EO`I5jmwA(=hV(b~$i$<}mMs`MkKOdC1e*J*LU+g=rCNdKt7(>0mKtXC=-T3p=${BpZ189Oc$^IX57PeoTrVB4Vgkm(+DQU0ext&?^?is(C%eYsi5G*!>mB3~xr+scF$eeqL{|KJM0U;_jktfbDtu=S*M=L1BMpAT(92`X^?$qmqM;zMPkEIpsWIY*}rh_!<$Og4TX<R5U`5z{qEuBP7a5!de*wM0qQn`kkZ1pIAniW}jDGiAhAjH5I&p(3>L9e?=q^UDsm~4(*G~91O0DA4NU14Q%mw;_=v+Ns$+$H$1)GV|bzQMHy9q7TU#aa$8{Gy(`TnRc=TgG-NRYs7@9VU~l%>1W0amgR_gowVo=y*l^b$m@_0OebMJrJ>5@Gj!|#roK(pMm*U{;uoroRm1tO*2L{Y>|8n{RS{*i6g>)XXBg^NC>V}J!rb6tvlZrrVS<7bDoigf&i2qIMvFJVdcx|KyYmWZavt|S|5)tN=u_*b(yw)lk!ejFHS4l&K=soyj3(v^v6a)aw4L?&(Rkakmky0K)F)2VdeWEs5&=gahWAV9Drz%OcB*MoIW?>nS^r-8ZkDiu>_N2*~=_5||CQw$X;f7Bt8aI=D%atSYF~a=9949vfAvs(m!$Go<k_pt&-f+e-XNnY=zni=B{<2WSlFIH|rSzX#jw2y-H{ElQF)nn~`rwxG8vi0+t~eN23nP*`@+_2m8-BpgJIaf4_$B5q2SF4=$8|#|K4X28gCjK-y2;ft*l<?}<1k<3r?~!5;cS<xC5=`x3_7}uEj;b&ijNhRToNTJ>q29)%AE?n3Y%1tyPLF2J3BgL^-vf>PCRg9?9kHl^)-Hp3|-kcZv(qj%63<@5at>y42Df&?B!@EjzK8=t?<f59H9nvs;r&TFZQ~43>f@4$voDdl{#uq;>Np5fBBTkdc;C9MWGBZW@KC?sr$v+JHG{Pg74tf2E{>B^ZmV53|MXoSY>JETI`NSHi4SgI~f<38CF(r<R)EjGR-W*fkhgDTogl%DkZ$0S$-_^#S|>yO!<*zP?LIB-w0`hN6>rS6Kg$pXQW2AQAu*c%9J?H=4iT~+84?f#j-bPqIp0!rbpYv>Ur4x`PdSd(yX<~Ho)WJ46FwP;QF8t$2z7|hEZR&hf4ggJ;zn)1pLQ=)x$Eh03#SMTQ{6xTl7*YKp;RRIz!wR>ln{Eogqh%Kkw~Q7z@$_%p)r`Tm!!W-%0~Z5G;)lf|yjs<Lc?o_@$mE7#>Yfqzw=iCATr;$R9Suq1l!_o_U!tdGfrA1xOodcj(;N9)gM%nOz;n9ippaG1_dfK<LMwfMOCnYU7h9Am2`O7#B>DbP&MaD2#<Vd8l|1v~?&E_Pb5)3_pwS5DgT1@-p2GqSeo%sM4V^B3TfTcBO9wMZk7-33`!WvEnZayHTuQy2ns6_`Y0x_jH*J<lh!Ks3a050qj8C&l%}?Er1Lv4^?MDn-JIwI*d+{U}|H|)h{(LAwWv^k3cXbP~4vZBuAj9@QN)zPjS2zU;LEw-;ey#|9GGiL6WNwsjWsG1IKc~g5!;p%Tu}jYQxDLkzK4s6tJA(uA6~?(*Pc*l&w#s_x?c*{ucQpe;wt41B!68Y@*KC%y3#@;wl0;PSamkTK11fh6T3Z$wf$pYI$Hqk78ltj#IDWEdLQGIzcnRC7+i#l8Zk-Uud2Pwxs4i34?zl+yMd0z$K42>BD=|E75TGbZWE4s|YXJ5LDwJxT^)UGLpIIab)OF=na6g$0H0!)l$hAZo{*-4h1DKZ1kRF(Q*rh;51?NI0L_Qujrd*Kv7=hpJPa#MNorU(OS&Xy*B6g^iLE<z11HGp)1mgZv0|vpGAy8#8DgS4mu15NDc=0688-rufLqY>N&7zB#oU;1DlJQ0bOmHzaVVvna#{TP`#RVra)3!rXCpB4**ocL5Vd_U-9-^WWl6_4r8RtXXPRwFht#Ytiq5#gbygqMr6K5@$NCJLSZ5K;|=`vb~D>rB;YPg7}_U#7H7x8IDzVb^+X+WsMP90ud$$gi>|=gFgZGp7IT6U%UIreR->tmV0vbBDkrpuxFkie<B4SQ#b3y#I1NuZ>3o<pGc5w_+Z6#PJvmR0MqbX_h@Pw`x0|L<01)<Oa#P$2wOInR!6(uV!$&z2ZeT;GJk=zw<_D!EG|l$+xC}CUG@M-`?Ij>(SrxlsxALm3z6@w}eBH9pD{nO>@&d8ZZO28@6+D&jx@SNoB}{K+`H+~hwkj&qIly0>um#e2dzsQT!o?GDE)5styltgW@(hBqgIcNEmVfEJa_ykEi);B<V;gOo(w$uQmC7l4y^#^?vNZ1|!BXfWr;%0nq{R#igw;I)7@H;cmo>4L3I0CtzTXfRr)I`K2u0dqs79)5tWD*A0xZ;fxf*45ch91rxp%v<+oV9n1}n3NU_U_dPSZ{)Wgd5q1YydaZov!2k19*^on{RC>Xw<_3wZ5RpTSJ3an!DWrsr(^jqK1s7!b?PzZC-*8r#U55o-Iy5oP2^U8-%X#Ol%Ezn<(c-<nvyxd>kX&6EiDq+6Wu!7yS9NBWAkauBEu21?_l2pucRE|Ur@8Q0<d=eA9Kbt24(xU9BVp|uA!`eCbBnx~v9;aSpAIz!0OQzY9b)RNb_L?_~{LYezA1e*b0Oj^ar8V6I=R$}5#9^*yXd4ec8>3~^0bByO(QoG!kyY5o8y0#)az@kuiU<lZCG~hU{uT+s>9Srfq6VeYCt$!0EnxM5~;xNz=zUADmM9U<2)M)t!2ah=zu+Yr(SWxrfgu#}zvU#$DlOZtR;n3~F2jv#sThnQ}3Xrsk!0S(Sg8;Ayti24VbAw%hH27clq<e?1lRRbybLl7q+I1vq9oP13PcYMn*8=!r0e2SjuK^4k)W+m2W~BKHvA5iY(dd&;)%4DFytm?owJK^PZd)g%(-K<a^wYt~KRc~@*8{#Spo++^k!b3fck80NB}n4Jac3^?t$tj0cqUII$z4i$=wq8)!hfm-PkofAO)T$Dz?6Xe$Y2wfr&emPW2MN7(7`y;a3U#8QB~^aBW_D{T#t1~33!r1dM2c_1nWZ!aj$!?6%o2vqrH(3{Y6*+r%}(^t}zCdsb4z}HG#qkK3|3E3SQ;{K{a5Y=;?*GH>k4PKBMF+5_{@&|BdM@m0gTkwmVXq87D$;GObv5HTgjcDS*0@9%__Gq@N!`V@Hoky>Z(C$dSxWZE9`?8ZYt*;ZQCGJ7^WfrdTHwAj@NFN=G?@K?OiK-|oi>P#2dPohJbF9}e)zI2s@H8hvJf2^n9iq0YFoOgf!D_Qy&|{XC873xw@}!UjCF>jBknxtN6#CP(PZ7<r9m_Xj)NFlTsM{NfaG5E=|yQQfv5KEa{(wO+}qZTIT-MQD+$F}#D8Rl7de97g<4cDQ0?Uh(W^?54Xv5&gsK1n;BZ7~9XFQ}pZKa1?!HlpWA0uncuRZ&<R=tVdGz!vO}G#b%sZ-${F6m7o$;Er*a0k{XJLlZKnzdmF@bfXQVP8gIq01JakL=Tfug?_o8#DVdP55{slaOvHN4uz=HRjM<rQPnLZU(!JN9Ch<S3+awym;a5`YtvsO-$j@$H%C!H^&#$}I_xB-ja+%Zex<H$e2+`;4HHgc3<?npm33(-hEIFi;tNUKO$>m53hAAn9Shl-5UQ*<4Y|vj;&>d_A+#RB4cG#6~&T8J2*}Ou}-ck@7L&LyIN`SSiI5+&*$NltMHVgyaBLr%Glvg&8#!ksjEa@q@eF7sGUIlE4CN=XQ<6^h16+|v3*G=o{4=60@S9-TSVa^tT5fi&;C*sur`ko+I89?BY8z)@njSi=Bkvw^*vIzOrwc^C;?}pyD$r);0k&>%1OD2$vximZWo2H6`D_315t0dt-j6VkeItVH0{Vv(jbCOdtG}=Gy8|H;#Z5k7{NH=7X^qbQ|piy3-fjvvDBfeO;DsgAO4nBddzePY|$C=}yH@67}-9{ALhmnKv8feXwxss1H$<Ap<vDk1ZlQ#ewBK5??aSOCGzH~EG<}FbNE}!42OcFdDF%Ze1Y-hejWy+HafmCx!bCAaHSq4_ybPe>Dr9=(VLfCW#yyrNGI2_ZBOn40Xqp*J)vc_k{g8c4YSnjZDfj4A<%-3j!R0}N!@~OA=1UCuWl-D9zCVMqh8@34ka?j`GF`gdn3HeVMlmTD>MO?szgAE#b3`0j5c>NQw<X{3U-pck-EXrp;M|rngcr^Va7(=Y5$EAib#jjhVU>cwYVeD=+XsJ-<kje-`h+%W*tR<qX4(2|hdahRSV+G<mfwqmhYCK(?(Qsuc;|V%m^n`Z8X&b8#xYe*HV4(O!YT0wNB5X^gknmEp7vb3|vrId8lxq~GAApj5W!&E7=x8%ag07UIcn@2@Od<kwvF#C6I9PKKJY5y*kMbrgGnOT)Nr40URmcRFfbYx1aeB7R2<h<P2F!j1**SXcrrt8hGO}q9k(FajK4dvQR+8Fm=gt9?w?K?hIB-^*oNdvFVdlj6JoaG&JcHVzRk?;?9hbNBxSK3Zo#Sh}&wj)Y?zdF62VW+)*-k^Kd<Z%ZiHS@PY~@f~%+F5J1!)Deq|yuYH|oUYMN9B}Vd!g6JKBqh>!Sf3gU^lgLNh~m8RZ?}GM453gA^JJjgt;aMIVZexx0Ft$||ai6DD5n)l=*ktRh=8L9N?1{04mtm&cF1OU(`ooS^8-*>j9AFb*L{*C*V>iJuP!u*B?65;?)COwzZvqZ9VLlsT7(1N1L~a~y{@u7m*lY)NXF<IbQ<4Pd-2RK=i~NDQUs1ZKRBYzjsgV#T;1&jn<I;}dSA*I`*%jdk%VUHuzcFxD>}pudaKTS5diQa)xFR^t?Cx{;_bMdib8kviD)Fbb!eO5TKSh$0RXOvh85*a<J~{`D2T1{-jkab7YBT+~E{-QQoQ0sFs8r#!3IlMLu;!ZsLt+7oV&RzV~bqrKmLFn_q6ZNujVri(n4#8W}LT4bvTKQ|Fns?S8%epESK_oGcuMDm+O;q=Ei%&-7W*wYVifP`Ivtm^FM3HIrJyEuf1tVh)%eqIkHIhCWmfWj%?DldEw1LGM~?uRus7jH}r5V75zJ-u3*$m7@a$BxZSFq>L;zeO@Wirk9<=CUTpW#DZ80|R9Ouu(8I@w9w8BlW66JatKqdDdee8AlKt3-v&T5@L-kJdc5stkYfSy`ecF4e-`lO9ev4FGnxoqp+(s`b7;RHCC4zJ6Mi>kg?I4dFwp@jr`dA`B~k<U>G5AL<o<<Gjz`!wSFKYa5>0Ik^QI+wWbhJZ(~Zlk_&YzCsv=FT@}KnP^Iv$6xn1~v(GfoWCoRlPPq3o-7Dyp_YKC<s<+vs3;D1x-*_hSdMm+em-Oa~QtVTn3TSCo#aZ6E5Tev9!5^1h_J&EpK@_+ag~aw8hwr&H!wz;^IF{0AdQU`~^*b~HLdRojlf9ogt%1x}KB31MlHfO9NGgXE9;iGgd!EJS$PXMk_X^E3ABb-1?Mq^$Cy1=IIluObnMm$A!tldE-SWi`ou*#|#<B304jc#wefu)Q>IsTl1uiwYB|{@GyCdQP$nhe)xn(U?`m)pFsNf8MN5G=mIL9CwX1pK8=jYV`A%YW_Pj|ru6)8Eadj6BA?mBTX7z1L3@(2wr%W_6x+_<@pGIzEl3W@Sa%)E;sA>J@c5abG5_vyV6DA(^uu_$>iB|Prw%}6xeAU8qu1t1$4mk(fGY9xKC?^W&lm_`fTF`rjLH*2ArQ^a5lWWj4pf2K9F$_80fa0P}w71c4tQrEO4dSA*pqqaLuzcjGw%I3?bk82mDpXecdNpC6UH<V0Jj(L<=dh4H!gDoWy0`3lgYPxO?VF50~NhnhrYHr7*Pbr7A5H)fc^B}BApM)CdsdG*}-V2gZH#xI0Z@*vr>2O8V*rm?Wcj|UlrsJ}DlK}*f1+UhORTlkWy?}fSjolAwHpJrnqtz7smMH#Mrj)g8sZbg8q4v)Z97XMMeQ)DldGkPh{%|Fi$LfxobVK)DCnQU;HU|x#Yk7<EL!g<9(*!RdV|fc)`7Y4&P6SI~!6x&yEiJkG$WYF>ZJ+ix1u3R%^PVa*r+C2I&LKSn6G*8M14UtS1%%kP;2+M|&he_mrEWr<cP>86a^1C0+;(sCe*y7FFt9zMDxt^h(5N!SY&*rD##J~2j96p>JVYAdJ&3bo1)Q*I;Ngj0<LCUbG?VCs|5~Qs7|S^-n?VOhbb72S7F<>_8x)~=S!@iuhBu8?`r2?Gs1r@u5Xu==qdN!{K}E4Lhi6B<mn;Pu>4@gO)b<lzqBeK|*dp^p2JLx>i`LFxqyaifG6!_^mZ9}`cE&tCZuQ`{p%$<WU?gj)^t{DzO1Yzh0&QcgvumE|ZlG!&<)SsR$j7{TQ`g*+UPRf6F5sU%-2OZMnci24*cFWD>_ANKh7Wp{iQbsk&V8mPoQp#Nr3~p~-jQ)5B~JyNSY(lKjDX{o`<fQLSjc-W#T!`$2?qosAF0sU(%s;B$Uel9HdW+c064zz8MX@6EiTo0p-{Al#~qIYHIaHacq`yTW9oM!W2B5~Z>kE1A|adH@}{#oM0W|Vl9<lcSdV$`yJ8PNz3u6c;k#~kf6o1@pnJy`$G&qN*I#7^>rgv|%z)_$Z2TVZV(4HatTcEgsKd&liY)JAofMf4$It+F@H*CpEG%$cQNd?35PDH>ffgTmhGVjsjVplOLQpv^1rCH(;H#TNEuN;@;iO?KxhRGoy+NuMK#Xg$jR|pnT2B?YCdEKXnWZlYxV4!Z;Rqg3X!vD}LZOQLUMb_oNu;5;+vj8|si8xn?n*#FNc3pOfd9$ZKZ%qy&1^1GV1b51dh{UYQ}p@4IwXG8dV0}|er92WH_gli8f(xE*J;gZqU26Bg;44ik<i;6h(|n9XCs$<iRIO}=8P~oi$Y#4bhs1gkNt5GSl6L%w$cN2NbW~qQhx~ei1vf?*i@yJ(xK;OAur@CSi;SzejUSM&11F;Q<5#twxjzg@rt@7!>SqJ3#Esy5ERY1(}{uJ5S$EcBmAf?{aT+rqXkOy_6=L}IHSv2wPXA*20>wRfBnvwnBGdsLoBP?<ZMtOCrEa6$BG_~Kd?CVIJu%^kkE=zBq<bb9O(U&yzN3CYjgVPBOlrxH|piV(E#7D$De!MRaFQRSiyvWpq#MT+SJtrH(Vy@!4zxGc{XlVw#%p36ej=-5bO_3KuNuNJPDW{yzYI>8sn9Kd||bScT#MV?D6vbb|+g+pgMEY0_3fK_`gU6@&panBxRV!XF+`qp1JZ?z+eC+dA8Qk1Da8a0}+j&bp@%Ssku=)-6+Wk6jC8y-{Cl5-Mg(^Gu2c-1@$NdpishJw^z&LDD&}K#FZq8AAPPEJFq>V(;;c;ERNW`u$pmP?-oHl`ia0epN{*#u$bTtkkeNzC`51`MH7rf;*HuAM>iV5C^}jRl^IKKl#n)ngPNBD*VwVB+OBh-di(D39j;&-Z3&S`>F~RqO1<upBiH*Pj*n5B!5LI#V^NneZ+M>5X7D&oGpdWe>KgWl6I!FFcyrj9<IgA)IZLgRsik9QtaGI9h16i;#Fz@M6W)RVc3426Q&AFwJY;s<sd$?z?<7gKWTcc>+Q&CMPk1Z|WMTzSsX0IDX(3|zB%gS*;BTY`EKqJKL%)aAg84RN%7hD_?WaRJVr)yXT-`hZnr-?NarLlXj~B#|orG4C-sMVI;F~7b8V{>K;RR6!0zvp89J?UjE_64jnB}WLQ0)$?CWu&p%rm@+^4Fk=TLXKlOMM6@ViKo|(v^$Qsl$>!Y*;KHLtuPkQ`rc_cS;y7{3cVdmmU(a?4XrP*HkL-vtdq7-Euo|Twka&xRip7qz+Hr)Ylj_IO!oC1^=rv_lM!tg^3$Geu}J7jLk6h)Hn#e{HOXL0a7p_h8f3hz3I8OqHQa<^lcG92#Cbb5uwU%PLDUxwH+F;ITNM0{1Ee_j8^A?nojfe%if6RR2-SE64zMLBltoKQ_47DfnoEV#|`cDU<=)zV9VJDM!bQ&yL8(Hv<8BL7y@-XXIRHhp;Ljm0^>1|JcI=<zH-=>?bNvZJ;H^#DCaBj6X2l}d-vs9c0E9@$K4(epbBrw7(hTF?}~$hq(QOkS&<S&m{8^!SC<HM<rJ`x@<F!=UHi)*0eV{Xr2p}D(MCcw#p5-MaR@2hxYe7*5lT{hO470X^?G+8Xcq{ZlV6TR+!2*&UKEYzh?Kr=3r4mM?|1NC0*Y8ANGVN870#GtWfEq}Ivk~euk+(2kMR{6*JjRYmQQ;#V3l4epk+^|nCiaFR~@VY)AN&B0}Z^UDT75YYrx$1w<U`2y+9?dRyGY$JoERZK8CA2IMtt2b<E_(FcL%Jm?_c#H|w>E%prr<l48X<M%pSO&VX8u33FoXh}r<legNL7fOPC17i}@AbW+)3HWoo;64BQY)&u_=I60TgZSTRfD4rLoJC%66(v#yr4cdAIhyYq#07ohH-BPi}4QT>Gc`hv4o}x6NK5Ll*y_0KeAf8Z6!0l3=e6!I2ou=i@67t0hhb1bPIf{t2N3W7yT;dNG&cPUn%ug^+DA@zhAGQkac@`-|QZ|mzSKOUdHdY#`Wo`-1C_kvXD@RtrfnqmkaHHGJc`;HvU4=+=!G>U`ilJQ{QO-I!s$ZNewDJe84H9F@FH83vY^gjvXv+E8p>YwfHX;|DA&jPa47uYi0&q+aYjXSEc;VNiC8HEXiVSEF@(`Dm!H6A4%nTfam|m8I29f_Y)<6I8?&bX_*i@w#$-v;VEsdSZqW{Z!w@-wqhQ!pfSXpYu9Ay-Xx`w~Sqt2WdDE?5fV&uahGEYVFrqejZK#MB=qNq7y1?64CLSiV6x`0880s%*uc~^v>bX|q6kyH+F0VT`Q=9CLVTTLAybhNcTYSf6dd>QmcFhF3`?0A+-MvZMyOllbiURi!M3&XDcs{4EbVpFmy-ujrtZlZHyZaGt>JT&C0)b^$|$-TyondRi)Vgz(vHN~*zTH6{|X>IoDmk}`v_7(S<qJm)G5YsITjdMzRZO|x~3h?DIdp!9{mD*Xi`1o!6Z;c&r#AkXW&V^g{%gLX-ad&V=zcIu#i65^hy??_;%P5L1km`s{1`|t;CI&X)QS@~}@WPo1Nl`org$9BjUcHMwwj#Y;ABN#t7QkovvXEW4?7~a9wh}(qZmNf_w*zTd*75eI9J637&##Vgr$_v>GK|&PuD{Ig1tZ2<Au9|2oK22)<wf&dgZ9?<t4#slKL~xN4(~{tm^U-<qZf)AU1A>9*rL{g5dD5f!-<5^4s|b49~*XA)u0CqRz5&wI*40lP`ZL@y9}P_F&B+F<bk?^Nv~yJ7X)GMxN&bVg^*T;(MOD_T>t*tl2Ao5L}5HAD6EvZJj&L^#A=Mg`Woc;;5hp#r1|y5pIfcMiG=b3c>NItA<ngJK|5zKDBZCBV0Jy=4qZJC2(WjSD>vXY!f6FnPC?}NltH2b82F`%A5{=8aqX<^itjzV&pDCYo)w^?9vSsO6{e)_CtBo`MIy5VLN#<JEvzzf+P_HoWxV7iX5N427G$1;$GPfWhc~c6u!6rJ_s--`3{^5P%3SDFb1j)r=-$d^^#q1{n*Zu0;~PP6YPLx6kdfD4m=o9%Jn*7Ts7_OfUsKx_Z1pP4ro|mZj|fvn5QU1ag+-{oc1FVbKG;XC76ry{tNVpr@oo+Yj?SvQWjnI24^X%`y^b%+wGJ>EXq0oG0G9aI&)SSax)<1lRjaT8uqkGz!#Y&DOi=hDiPtvN@+o&y6$kB3#c<5rLaO9b-tK?1?HYOzD-JY*y+CF)VsQ#OIPIC;VA<}w56WguYYdI*Ya+sL90SxbccZrC^GrJ`;3}n+xQ<tLEkPQ*8-}0zlZw3@6#3DijIk!JSFb$=N@JR~ag6G0IpiuT4O{So>nRR)#0vgpnTd21CQ(BQEC$8oUfWWYNANGanf>;_l0Ls%+%6kbN4fI_+U^}~CO%#H!-6o58z@|`QB+_#uJv=pMg#bHAXId;x8Pu;#T4GHl`(8;BiX>e$nGlRu1OenyCE~x5JZ4<&;8_qj~g&e`Tw8Hg~*8o?~=ZiO5}uB@F{ZZZdKO<JR)bO;wJi1e$v<NK<q~uk0NE;33_Mxg|hl)ED2Sc)d$aIB|4mtTgC4}^GaoV`W?Imb8$Bt7FbE*v9*&-(7hWKYb$watoK9M!+KakxJM5`ksw0@|LEe=M7rVSB6}kFF~ZSF$-Z&lMxhXWipJH#Kk14hCc7Bt))&xrC)`K`6$qD3ko|l%+kPXRQy5wL<Pag^M4@0&8NcNgm`IpX<jMHqeuO1*;|MMqNjw&S17Uw}z5{W2p$C9`USf08v++R^gfS9|D1H5YHr(Uek1a9<U-D|z<5MqPyox`(5!NL(#X0(1uL4cn30@e(6RC5ZUby#H-HTkzV1jN|ls%pE?!W=5Q%e9e09FA7U>Ew8B_x2o@TI$|JRmEIC?^2_{I}y*KZl1)m~pEQmG1eY&bq+Cs2o0cL}ebMFkU`-w?8A4)N%s*+=HOyzKW<+HN8W3Qt!SCwmC1R^_B<bKv*oZQ=>C)nYqK7CLE0=@$kdO3>hWYImT?4<T?rI8GFL><G{a`_{A;x__TIEKwP@IC2cfCGx4JW9ZTvEMl76~K)sH#g}Kok=(@w`CP4jx9?avV`XlD!Mpe!6mL1xyE!TRnbx1^v*KCv@seDu=%b6q$$|2Z@!PW$zNa<k({~p?K0~RtnCMbl@4o!&o<1rWbKGNB=Ljxwv<T(`ha0L-_z%ydsPmmFEJQdWZYsYZouyYuQc?{NFgsRzqQ5!`TBZFbr*ouoVvkct)Pa_%qaHKzf>Y|Zo2tDvR(&tAEG0$57V>hP(O9dBN`O8)YG8!IRl8gAWwpK2zm_4Jy1{>~t+wY29gvQQ-5Qy-)KtCa3imrvV3BekSi~fAY+mRVF7TLn%G8c&d4&qFY*D}eysf%6&Tx)20y31uP8AzAAZgJ~(kaU#MI7X$@KUR#*dpgHXNa7%<G<N(O9)Q-c<_iM((j>;(3POr+NTbZRS(8}rU*Jww8H$;qyD(@@e8^c~uGxtmz_4{dYq<hhU2#@3s~Pxlh1O7TbmpX2uElq3SSTKvF`NR5m0fD)F%A(aE6F9?LNREix`WMkOdPsqf~~TY)H~4G<Ms)H7yb91U6%O2uP<g)vDyj9m9+6AT`L}lwTG7#QmaCeC8g{c)>Q9#BhKsukj*K;+&3_KO4G9C{_+_9Pm21qVId1BflF>+jq@EgHUCE};q&V(bQelYn(&w(mEU%1M|K|TkEYvPk;P)O1+W?)XRh7lYT@(O)L-7(6D(j!)3TVBF1p#8nI+Z=FqOrgkU=(FeUdxY5%NOg2#I>Na4a-qMcGHn-4qC}oOw|vzD#J5R0Iwlv~xfIb`#ibK}yo{=rWn9!rIEJ%zmsEROeXfG|Hb1B4<i8I5(NN;k$w(PK$3xY#Ig6_Nea(y(^|zXR4*yhBM9j-Lt<~lW4HI0+}ZK!@*$z1^K5ui+EBaqU)w-gj)VzkKvj-<{mcHkVV1YY*+nWn*@_%A!H8#p@7ohhmgLx)<<!@8fR8FEI%Ur!x~kPD<Cmm?tyHgq)7(iz#rhIk_|z1tjo)Oe@|O!mj9gvPM|6u4t`68=M)T~EXXtu%5HR~@gkiMP^VPR)|%Nyt&b*gdO1lJxsdh{p3=JLCga1?VsC$Lk?_O#{QWUH5ZH|Ip5nc&ZuP_@i#d6_mrsLg1iEzzwz#dL*b9b>`Gaw*6oI>-NVdHI#aiGjo-b(G2fr`HS^B{za7t@|Gb<RmkiFAoj~{x%dtKmUSo2{h<!2stC`9v+INWIViwu#U0IeJ~nh_voZPxt$qlwxtv5mK@MXG+Ax@KfA6Jyd_8{5011tgfcDv;LJlJSoRvu$64DaX=lC&+6jzyi=Meuwj2Zq}QXugzxiF%kgt-;mp)+FjGTA-X?s6}Sc9J*v1EVO^|2N7!BpHhR)^ac=Zogq*q0Ued5O7uKehsj$$R)Liisp0i0ICvRP)P2Pe{*0MFeApzq3@$12<U1^}g)<bKq&{_jP&b=AgvTz*E)tFt0$0ipcY5{42?<D&E`HQb_{KkSB`~scR<<yA^P1c<pG?>x+BiwcdHM&k+rWqt%X792y`~;Po7BN;22|VOQ4fyn3G47bmGj(aC3<*mBT{+HAGZNnKgQq2P%!}enNWzfDh?q9bs%#4}t&|}ICXds*ckqGogjY>URkMK~<3%uto1<MhO{A3@5s?hAd8I2AiW{Y%2G3)s`nyCxDVHX$dN-Er{B@7XIgvN|9p(VYx~MY&IqC*k>>xtBKdc=HRoy3&6F46fM3nRwDVHWA11@DoVvg6dyP1x=013lV`CI5k0NH*>CXfV0q;siLh8sjqGL^j7E#xI!q7>gDC0Z97unTXQNK=E*&Zn8>l|Ky7O#oP^KjD|Ic_B?e*sS)+>3&vA%%1Uc{iZHrzW!LRcPrPl$6rJVJ@I0UQr}%SOymUi%Irh!@>r#%!^OrW&5BlA*-HN?Mg^%A<|9P=2oIs(a`<;tWaIm+qa-Q(or7cJkK0zuu7_j=@BV&g`72y4<R|5on@oosb_!FY$FsY73bQ+hc{Qaxg}CO@bc8El^nbHR-Q}H3*473#mgkl)ZP+A*Og>c1hdFa+XfFtDJ&a8N`1Bwk$);dPsGV1Vo+GR@4n{5qd8o<W$?_M|7A0zMbqj*qW7b&SX_<HX#n9JUiVTezh)zywB#MeM3_GGbm^O1r6vLoKy#9b`lnyRb5l4%fQuVu0iEKiZ(ufGMJ|a(KAb6e6hU8+H2!vXfguMW2Fr=$sxdgpLaPm2g;3cL&ym{n;DgRcaebi?ZD%**tLB`<!v>IG1M1y)!lw@E=GjL_;DR?hl^n*&*|1{P)#=LzgwBe)6qR*<4L7bw1+V$9XW2)s457zjr_0a^TN*7g}NpG^^%ZS9J`wZ@}mKPZBAIb*GWI6&vF#^{?4Sc~(3t!IJBMsAL>#dmCRop2Q{6n}wx6c<zU16(4uQ<JzZew6ftT8>Z{@5Ml?wdTz$}9^yE+Ard5J{veTWM|&vyOA<Pu3Y&7rV`93FcF^J7dn98pHxggR%WsvK7z6o(9_KsGnbyZJzW5_H0y)+?(kNq9zA5R<y8-a0g+YQRrqc^H)g^5SFt!(^m3l2IQkxqPiyGgc_?=UVUQZYgPwn>ytpj&|sEmkucM2u`yBra1v^o-JD)P>%-O%4Cpt3&2r+6-{8$HoZ()no4KQ$hR`nx2W3lwc#(%Ru+>@nNK`rrh)ipK72uD7PU-Q0=LpZoG0@{Q{Z?}7$V!1}zzJJt2(_@Bo~$4Prf<2ot&ZmyXF`*r<Yf?LmJIyJ0lKe<A1uHMO&h@B&r{!d_xWjrLFTm&RcQ4-2S9BjT3V8n$QG%ih6YWpt0-V73PAAz%>e)cks_jSQ)T)dW6I#ZM|Vul=0Zf_yf@~-o6k<tz4y)^^nV{6d?SkF%0z*jshFv80<f9zT)wEuB)xTq2~y%VtD9w`h$s#RfW;feb2=D+JzGRf!g22(t>NQia(Z)7mx4p5H6YMQWSSKWn1zQ^#~1lET$WG1$m@3Ddq4P~i~U^g?=I|S`0v5j58Ha&eK&G)?;CEr!`;|YE=vjhxhG|0Xz5md)97S`m}hYDSHU0llhLu`eNf8(_}G1XuI0lR6TDxhp_A~zPjD`}dnw%)oO{?_0mdiYo%HxFIw;@243DexF*7(kH*6zAl^T(%tHN+gr&P8;1Vp4FL_s*s)&$Y6fDC*VSclWv#AGAcxCl{HjIE^e0>H*?Yp{;rhk-JIE<&BpRjFLfm@);y;9#Z{MO|C=Vx-B}BzZvS=r!5JJe?2qTzYvr^kQA|;Mu8oL|URI2v(VL)0m~H!Kx5NX{ee2Hgj%dOy4eSahnu--!mliK}De4q7*eL%}JWzP_;~z1`SFxV{)d4;&=dfMjMF(>&blz#*|nb52SpySSp~Ufz=u)2OjonRWm|-4a(c5<-(TRr7hJ*fPkr{(s~Go2{Ogv^YW2Yra2?{NA-b3f>Fn0DtV(sRmR9{P*7eG#=JkFaS`_WhtfHL%!I_gw+!9Bm9gQ3d)@Xw=OFxuv53e_SoTU6opkwp6A(NkI0}cz26!E_91|iK7#yWp=U<2mnxOy{8^hi}jeMdLz=VRNZ2~cA3MLEY5unl&GjUK(5fKjz5e!qK+6bZ|1`?pMs7^9E?00Wvzl%;jyB8mX{P_9#YZ#-9P`caacL)2Se7}-i!uSuDUzGe%K6kIV_dA8&%`xwDv;X_(|M>Cxw%@p5kIni0UEF`q&!1#|yssa-!U!EY3Ew;XZp;17!4_rnKPMSR_*(P^-MI+aV}DzRQXB4fZ(R3Xj**{hMD7NaH!@sh_qG+4@Z<9H_S%CYdg}LWhQxIyhlmCTO#@pL%bS;Z=}30lsxBL`8&>lHqnPP-N!il5!RY7!eOP3(e%tJ4N~COlUff2@M_ZVKL^>H0)P-6&8@5ORCdHmB=~7il8#~*2luD(FI?(NM`};xn&pk35kgzy_VBtW6MZXxIpU3z9En)X_DAoJ9xUwIri?5~Q_acl8_VeLjQwLU8K-Ck#U;ySQPfF=sA+^PHmwiT-H-?QV6J2~WllJus9Q5S@KX~fxT!s1dD87>vT{K_+Fa4v{(X6QBO2uTF5HLP&XU9iks){sJRN6=>Ni!)^Q&sYiU=3WWV92x)rHxD`h|@!;;(JgyX(kj1j7)|E%u*qSZX5vt^&lZ_WHhLb1ct_eF`evE@3LKZbT~R%^ahRz&BSV8L>O?+A<A4A>x;*_uw3f}MVl8(C{`ILA&9TQJ%%A71qEEtI_7_H@AKIQav<mayg$a~bqLwb?ia#u*8IDF&9FHG;d9TYBiS)1y7l<(E_pro-q05^-pu^2U50|<{ljW_W4ps(KG!8L{t#d6d2T;CcE8Lo<GmeMLqvA{3Z7*7iN4Wa{sVlOd3eY$^gNU4htD<hTkyDZhRsfanY;~!TDo5M&KmcB{d4Rx(m9iHy&V=EL6SQSL;v1R{%78UT+4_50Q)Uq;$|`*cX=~M-{=$+6blp!yWRdEA#v^>JKF)tx33o>I&2Jviin8NL`-ye|9xTzI*jc2F=XbCZ!fQf0nGyg1Icp=2?@Ib7ts(bS0f>L>mVU{x3C!rjb=iDKm-KDgC+x^amYj{fY4+f5J=WxVnKn15eVOipmBKH9uE=ZxgL**33ZEI8am2B8OT(V$=q&J0s?J7I~C|p2i-YAp&ESyGqbQjK!Rd{F>_F`cxYJgrh-Y8KBlQ91Qj6}BAs~wsn99X$p~E&962OO=xQSh1Bo<Cq*41gshR}5H!nsxZ?07~q_K53r+fpaPrd1NS*(|WOI>zma5k~=bzRqM`j>;%g|qR#D!){&)<z@uoo(#nq4cMMV+R~?U}YweSYaoVYD5E3KoHbvF+`ry>`VxlJlr8P3^vK|keE&ypb-s_g2}**r>bX;c(@`G0`ln%P(VaPMM6R}1f+p@CK4m}i(!46lI{I%7W@6}xQ(qkGS<3Lb>(|dQ7Y~25@MA?&`R>&sFPdNWPu9lB+P4fuBw7qNh0C1(V;O>)>ifJcpFtiMx2&;Kuafum6l(zWuo0E751uG5>3}_!@6TNFHW|3si@heDYkAbK^6|#cU&gZi#hL=>cH~@^PU}S?!0V&EFpLMOOKKx2jlQaASsDb;kJyX#o=sPB`qoA1}myWZ8Yb{h_eYHXb<%wFV%Wd9?@%KZfr;*hn6GjFbGlSJnMXP;zfP##?IfAbw{4MQ!YZ?r6wKzl(EQMVasCrtd35%reZU5+PvH_CUfgjsjzfj`J(EYVtp0D+{f#>R$D-&Sp#`d63SNBbx9a=RmNOb6ao5e0&!i=@wulFikVK>WWqy~VJ7ONOtpY1nG{ExowNl|+Du{kVND1lb7SSN>k3VDgd#amuJJ5U7&Qu%mZ)_0I!+=20tF<~VHhMH5r{-0fiw-HERBBTLW|MIP=k~JDHc%?DZ??EVFm#L1OqZ60|^5HiZmx?|7t)n3z&k_L@K9{c&;{%xGRSYC-*eI>D0RPVTOATz@GUhp@zbI{FXEkzy@h#wo67IY3gUbxc~f>5zTDOxq|GiB1Nf+*9B0d5QlC7fp2OmJ+_u$*+fM`^(e<r3VP3GGRk@F$D+0$=fN1t5?COK`2vlc{>CV-a6w8RicS#_=R?x!Y?X2x7hbdw64>#)xManAGqG&`y<Cr$RP+)i{6OPF?=$9!hLmH6PR{HsTruxaH2%7bLfT`;?UB4{5(a9)Ea;qanPN&l2r(ybrQMDxG+PjvDj0h`^_vLNr8maV$(KeJDi*oEi+*^Kp<>5PGNUlzG+;h+AV!x-X0_3zN(?crWm~HRJOYb9k#FGKK*8REyXCe#OIhifXZ8wwG+c(N%o}zvOiet(5o`f&n6yevJqC}HpobtYElR>AazZaa?KcdVfpV++$(8-l+)pW{i6_pXG<CukvN;VJQEWWl64)kk`7&8Amb;iyoV19kDk_e2%SohJt&i#F2x_c6HrN1MGS%2*wwGeRrId_cc}-G2T&1x){OTf#m^anyd+V(a^T9#~0%s&JIf%VoDFoIsQ_<XUrps@t;vmRN!pwD2kti_2(BvO#fw*GmqX1Et8$8u6&1~uKR(&sztTaIbQ7XUPV)f8_*$h!WKxZYPOZ3k8mAwie%@%KdE0PMA6hp(U%GowGKt-c6kS#Gi6LNLpPn4VZk<@rmo`!32QTF95M^OK1OF5k-La!t%+3y79=BszBK;xe}9%z&xWR21zE1rk`OyI*BGXkLAf}iazj#C!Pj|gltshIZo?<1kms@{g9qwc)2yb(VEaloD+0n<cgkl;@?dnydSkQj@gQ+9E#@<LDfp~Mf<WH#Zo8XG|8{|X<XKm$08>!PglOY4DZSbe%IYjV3_p7AfbWhUu}_C^V{vR6Fud9A9fsrgz*Qw1vIfw5HM&+GJypCR@aiWY}Q;;Z`ES5m)n(g*>OOaO3XRMfG>o<iwomLA4*1!pneX<Y|T)*ZSK7z6TiA1zev$-ZQC$L{zG7nJp>R18EHYO^s?nLf<H!0}It$;=5c9X3qKLZlXml0S{nUP7Qi<`x1BPJ?cs2QAYNK<vClT(JVx+8GMnRSx8a%A%}hMFrhAI!R)alskmf6VYqb)sXx}Hqxkahe%_gzzCInhJx&ZD@P#&kFdWL6cV`3B`h4l*}*?xZdaW;+t=JPaEW*FuA3<bVG+EYv{%BAMJtywYi!#V*63z#kg}&DP=2d(KvmNUKIl<d=xh?ZMO^#|V{5Y6Wr)ndD4@YfBLDC4LM`YhL!Ln9|EJv<KPx4wKS=1`UaxTD9}N$odjFp^AN<#IXws<X71yS-V02xnwB4q=Vtx`qiP3YYz}|Mk6mTpth&YQO4X|pyd3^$FdiAjAsbO3}1o$B1WrYN_{Ko`_r`To~P!T-}Xl79=z3hirs?~e|H>}4}n)>%AYW$&r_;MZ<aHul{TmFMmQ=}xw19A}q06(svW7Q=mr%}zjs5;7wn2Iz;|Eiv`7Zfzc{zbfqe}^(KOah%)-IIK(kOsly@Rjwtbi+lwVVe?aba9P+!$3u+uf{h(>$s>VK|ED}2&3M>_@EZX30gmT13$guLR3wb0ZrR0_8irQeJ*`%^@#iR;>vDPOr_)ec!{V-eq+Q@mksHts$QNMn1apZ0>LFn6r^-oA!j45NDna7_?V7yB=Hy72%|DNN1P;xU3OKc7*BDoY#MfDBFvt6uSfY8U}dxET^F)l`iVg~;)Wy%pF@G-w1J6#k-`&Dqv8aKB>Eg~4@vqk0|LD0en$Q~>7zEw93{X~m3NH5WF!YZ8NbK-*ZEot_QP62A#p!0k|#)hGdl8v<a2)u4o1n^jpUbGo%4{KfiRr9_t0nYvvQMEL$Fkx{4gGSa#1*NP-E7jTwI(k7@hl`)<=a*2!O7F>w_9Ds`LHOWb4P`GwEfEkz;aY%YnAc$yX-g;AuG<G4e4AU+sxJlJdL?)tv9LE_~~$NB9a8NCN|_+Gt~?fwoL(E&GK*1S)D2ACT~ONWPeZStWs0iLrEiluU=vaAtb@SPFMzrG&_{3#F5!$8`gkvrNGefvo$}GAy8h-`J<%LoA&BV@c7n6-<QAC~>&P(@*N7#4A%ub?Hxljh@c&8Yyt%F46lMOV~~?!?_9gJ0YWd`J^wtn&A<d4mIQDRw~8SS^~f}a|U(BZn~5{lFwjKp)pPI&^KwYlzI0Ksm+4$0BS|YMd(d8^sEo7Z1G(-0KJH1J@t({6}_c*W1fPt+7VXPfsw3UX&J2krq->Q_Ff`w?y3;@I5^EJuqk$@PAV~79)y9ZRHCWHu4h-GQas)&N`@|1ImKn1q{tP`P0HO}$8-F)qBFLqZ^2BA(?qi#Ev-<N5GSQm#kckfKERCGG!pg2HvNpj$LCZ^#%o)@A5x=NQ9c2MFeh8UL3JH&3c)3Us2#iLRdYZHW$%>ztr&W$@C?Mame0rX?Zit#Pbb51048e)aKVexi=#CktsR~m9@m2Ia!!-%iSgkV5(5ClQRkEvJV-AMs}I<nlXH1&74W6~{ua!d;r{)=8J?w^HZM{4-j)cyopopHW3{9~`yn5+SDY0*)iDZwfA%MOQ!ALK(sM*6Vc9aX=XJPc@z-u!U}@EspB+Pq2tD>CwnG5h7e#EElzlHG(K|SKaIkLJ0eI_0fZ!^OQDoqHJdg)to<4*%^PvQ@jjv(h5uzDJ3BodHRx^}+4`qRRwPnKaPApz@zAyqM4vZDxJp30S`{4?*DTAi^Kx+h1I#5QDd@xWO<O~$9?wLAb=ys$wvhHqCxr7>@-LA(V(NfT3C=E`DkMmO+$2zS>M6sZ{dxO|hIiFJu-%4hp7*~<&-COYjD4SSs)_X)%`zzNF3JL9x3W0ui?M|JH4U1Z_i#Rbd!1!l?@pwRf6eh^n3Uc4xN&KgR>a9Pj_4X-p?xPvKa_rs(L>;>r+G)&69RacS)`#-RsT;;;ZKAqaD@`)_zkIdfCq!zhMzy@SA+zu!QERM<Q`kQl3E-pYNh-BJuZ&-|Vr(QY@ns%}gl9?PT;}*?^f?py%Y5CLyh$<U_p$Z+kr1Ur2i+8ra_4lD0Xk*+8usF(Xag)r^(V;x7D=Q$X3wYK0s&Gh%Xp@h>B)E!_02L3AZ@Ad?QTI4PEb$DFg|7G(B|2h5!eW4V(SbD*li4P92lLY#m~@5n1DlQ=rodQuN=Dlf(TD&99Nrm9VD>7Dno63BwwM%fId?7ft2IywizAdPiA+YK)qciL8-bZKGiXn6_>#Zw?(o5A|CP-BFrmo=LGIJU8YMkB};$3s#W`7(lpU??zS!6r__xHOF)q19u5#2<zNn0t*HKwc75beVZ2i|9`{1##LY{{^X_Jl+xY)V6+?U!Ef1pk5aBRBLZ4^X0oT?ADI0c7oV6AFcl2%8f%6mGaM8`iYGrdAgM9$v4IPP$(7b?WrXI8T*4_U;r<<R)ZTxE!FRV1S>X10eY7i9dk3dCVzGM?yYU*pT#C^f8(!5f;ssB@@U(JNyUe!MZJ3ezP6FIaqh0<uDGH=l#&u27ITQx*LR<XjCM#w?5V$Q}wiSg-4^;Xw{+2K_5fCwAFJ?gnc82z~XDS!qge0!5xFUu@ROOnlze6`EF$rnG(xRA%6;P`R|lx}Y|63BiGh$WgNzAe=dokp=L)g8H;aXEwRWzHfWQ-=F@DD}+WbDRS_c68NO(nyTi1>FKM8b$>&p^e#&Q{F31n=|!Nyymg4wBST}<|x{J=Z#aS-rE#vOJ@)In`k?r1UK!1LtO0Hq~;@p;+M4FQN|)~MOEA1z@x`t>ojIIwIv~7FF=4HIdv`GTvKNAR<S$d<w^}@Dd{Z{0K{iOeMqhMR|(9r7H9eibFQ<<v+peahE%~$SdK>8-i9$@Hb>a%_%Y}}bS?{GZ1)l#!9ot8MHiTKr@Q}DXatr{9HSVw<Upx<6wisoFrTOi&!?}d-S_hO5`Qzz)K$XpO`rrn%9u@xO~ljzTY-zD=+(>v0FwLg6he=!1L8q;g!)HCuCod<nKCzH!(`g2Uy>w7Kbp5HcUCTF0QW?SU<IsV_QK~ZhE(CU(G9mJS_ls+($Mc7*y-c`_*$AL3jBWG0t&V@?vlW9D!X^|;+@%y^CPBJiz}JDu?4u7Zy(3=1CqfYZ^I;qDy#ZJj;EUJDsPQVyRNG2w0`%{E!K-+7G8I@3iHy&g+U=^Haqy~o4%&T$|ZpPGz>kN??c?w<?S0$mKv2vJJ5YaAa(ksGY38Sj)GwS@sE~rF#%;Smq3y~L*#WD;y<bfjA}yNmrj1(+ieWxyd7uh$p<_SCqDSd>_3oqJ0<sDDutE%?^M7bB7Qoj$?po_V<3&g>t!q)2tvcrFcZi;r_F3Yf5<>GU&!2MAW1kI$4V^iFUsSARHjG|RSJ_bZ=-cGVS?Q5_-bgFTvmM^<u(`F&=vW=FDh^|bulsImjzG=-*Q$P6f9750efw<*#Ijb6-90U=`KZhY;np_l15>bc;N&0^Z+FF10wPN&32<n$*}AfNLnz$fg31fH5wmutK~?BqWeK6P7l)v^AqgjF8gzK_Q~f&`*7=9boOh!kIuO<mTMOiC3(mCx>d}Ln5Q^e8Sa9}PK}vi8oiK$P}F&y;i0(Z$LYIhDJLEpE3;E#`(Cp<chNKtOVf>YLxL%0Dc1B2d91NMr|oIZ^wSi(=Q=hs;B+Z-znW>znV^wvRu^n~da3`2KL($X(WZKJ>whF{?a7GhCxtw5!2yQKOPkq7bhvf9_DQR3BmCAtd~VxUf^?wJRRD_AnIWKS4=)xdi|wi26>tt7m|_t~p<<prh)yox-_hO`lq{lqcx%&Pio|-5_5dImC7m0Dx_JYGoZcf~U31wgUUTA5W7>1!JmqOkvSIR^bd;NUa;e+)dqzU}bKdD*W;{+|8y3-p20^_1@4#MkfUVNL2Aul>R^37s9zG3eN%}t?@tH|pCm638vEw;;KgBak=olfVA!EsjkJ_O=LF@3K06HsM>48SU>>mr!7`M2r1N=XB4XOig@tTsuUEMrWQ?{p?q(4dNY;u~Yzj7wJ0wA1<1SOWg?=C2!B3;@c<PqvIyP>C-=eNB^fd>g#gNs?}@mP9XBT3;Gd=sHMK)^{15211?3sS%&a@!0jl0yp`fC-DD^^vm5`&#;$!-lDv2tbY#op`{s;rR56Oxa}-Imb!Ljusjnp#cD=5IYgu^LFBvc2?46(>~NVbd0Xf?t`i7=DQUADoA`U4`lzElPLq_GD(YE;1|DS3>|7GX&QPQL--k5LCrG@T&D2)6z*x3N;FwvqI{XZ_C1wWyP?dOk3Cv92bK09-8XnzH1+<}vvlmqCubC(AOrXKoJOuDyQt_i5>%Qb(#Qf(JD?T%zm#+B>P882Kre!I?uHIb%<k`O$@IjkMAq9LDI#r9oH>J=4VB_WLQw@LyYD-E84w&%_5^oldVXyjrZlV}@!4lKax+P1p3!}C>@K^fu9}`IU1f@oX!6Cy;H7k5oF^{bZUa3^^eeZh6#os<@V6l2v(ST&XArplKh{h*qyu2z4+a<)#L7oN?)!SPuOCoXnp1WY!GoS;L-C^@0-V8}``(6UMwA=CXb-u2Hr*;+G|8oS{bwvOW1O3MKpjN#9ZKsXf!1CIm5y>>%pc0wFD_61%|YHLmWTd!bqNQxTTEqU4D2emv5bzr9z<%Y$X3d2Nixvn!@_b)L`AE5{|^>@H_baM&{C;EZ)G;?(~J2uZXF>TGc2SUD*ndJ4@v4=F2@FB6#c$XBMI834EvoS<9>!$oE9_7I3_4<y%4nO6KoiXRzbUZRcz2!IZmf-Hp8Y$weoxA=*VHFpSn-YwCm`fNZZz;SHUeTzU2;g#6)pfLA0(DU3*G6_{$)rC{JK47C2P$Q(>~;kIGN|%_273lPNRC6WPI1c&tPyr2XcoprnOj9g(Ente`L@I4+O(=zIqeQI^CZfCM=_-kbT*bgR?)^4ne#06<U`LNo}ZatmtyP=Bynp&as={8EJS3!B;Y6K(k8MY{!-n-mgv@VTqDlQv7WqZR2(*u=NV^n=Y~7EOlKybH9H;91@ob=){nQ$?fhMYQ`LZY%Ko`whj{8jBKrm#C0>9>=gKZXCn(cfr<;SpZhWt_K`l>V&h|_vM^jXj0dEY4eSXb51;ybT$S7)~M{uF@h%xqsZ=e*;P8zc_z1<a%JwH%P!#yj&Hls&RB6qV$zW4R!s0lyg$h-842&z#DDvF=6)WSxk{U)y#T+gQo~cRfRwtv)Df6%9yZ4{h2Y9*asmV>PQYp9F)3a0ppG(dJwg!+-W%2Wb7U2Z+nPqOVc}9oy36%sI#-9WN1$oo5L}MZw~^&}+6qr_)t}j->wFJ!@d~n6>BxOGqN9B#nC=nT^!*2Yivmwb6wH7wf~6s0DuAz<!cj|A)cC$8n<uN`VMA4%>*$uEaoJ(kSJga!=x}OzK!O+^`x|VQ4Y`vQ_!CxjfRr78vfF6x&oS|G%;-5rLW@ip)nZWG|J%HEnI&3QCv-RcfECVJI>9KX@vK7vFUn5&z>4<bgTdE$B6x{VF*Kjj5GJ;;m}{5<+UuRZjL2&bHqg$XVMh7-DY1k05Th%cQMg`sOpEF#%2Y`&`gxs^kRtW1)NnkkEQT=i^*+ds6GlRX2aV7+UZ@G%y5$&n6}sqxzpislKm=mbQ$I5Yw`SQb*3l8Q)REO}_IG5K?H(@Z;Pwi~tWYo+;5%pHf~so86M@j2iWi?srZuA<;jNDRc2ag0uBiyOWxCaO0<7OTUytWdiHZA|vlf=O4&sk<b%#c7{eM(^p6Ddm9oH@6ir989wkt!1fqEFa$%9JXg~|YiYK$^k`s9Hgg^oHKrR%vaH@~Z*G%B7*l6(M_5%kR6vCTv#4Quy<wP?k=KgUW@bzjbzv@VRklPHC}*I77661CoW+?T`?FN;YlhG=Iy4&^PbH1*eRBa)#hk-IbS=I$_D=MZ?sfGZ5;A6HntFB6kyxXD|wo?nu&F+kBJBF$y-V}lAUS5MTGoc(ErM<+YV{o-B{xa}8X@O*(b23ebId}ndo%ZAo_psz_9%!pj)FiH&N<q+;SJ1IIM+)7&-GT}${KiSW!74w6VpDiH7ye8qwd0-eO*Ot8+!SM}|bWTEbhyNGP+lL@|{TT0I$A(M1EL^Kb!?@&?WK`e~hLNi?d@j(Z0m*t>)&TnH@(coX)R_FEa=aVq%w@s}nYeIlfWCezjY*y%wTVYOcGuK)uk?nQSk@=?Q>S>#%MHl*6z-!DS^4o*|M{XbGabe;yasXzhtOz&+?bC!8bJ(9g?GoOfZ3g1L*H-=P)GGutk}Q|v@r!mXmDwD8Yw^*{GKKjbG58rvCdPIoOuBZs2BJ{CXJTv!brTr?0oJaehyS<{opD+pll4=mr!M^5(Zq|&EDN0Wywlb3-6d?E<bW}(##v>8u-D(X)hI_F@#8@l1zvdFgxvB9pApagGCyqg|U@m(sne~%RZ+X^};BbFbZk^uOVGLD${vNYN#09W0>-g&6dxC*aXe7E73F9fK(VhM2rh>f(ENw9Y3I=t^{~Mi&}sUX9YUBLWRYze6JqZ>4rq8&&~$FQ;+8*v#F?V9w*s1=a%Pw?K^I_^2xDscVY%==%s?u&o$~jE2gj9tKy8Qm%2YyufIVd9LihW3lLL4a~jG5F{Ymkv#9`5m>j{_x<k#4%d%a^HWQSgIsDOolXr#$`0Lql_w7<dc9?=YxFA&%F&?-A<a4C{IUB)T*vX~o=greC$`c?_wCGcSs6c;m0T4+IqTHbE9?vr<H}+h|l2ByZln+TiZJSZI4b8J<c_)@(`ynY0YA*+?wh{Wvv<LGqQ3Q8wAYHesy%c*YK+pi1>7XyiX8+y0jKW}SIc55%ppEgf#hSY`j@w>|ZL2VF`h~YLE(qe-WIY_F(HsZwHO>`rS|Iyk_sq%tt1bgS4L{!-bNE$QFNVA!)k-0ryfqU>;K~G|D6Z){V<+OvFCUUic$)AyFdHemg>b2TzJw<gw`dFErI!u>lOZf0Hq{c7eis8Ad*ZL5m=?s-*l$JL_tuvwTX|tE!-cpD3F)FQ%r?sR;u8(s%kDmT(hgDu#W!N9l0@g-!2-}Tf{yxaFbB4E;rp>wN<fK1J$9#jZC3S`)A%R~gW|duS7>Jn5ye#o^VNT)GJ*Ek0&4{Y&-g%K$(*r2Lp4~ZXHf<<YCC0Xejs6G?qM0c=zwA;uh{N0EKCN}U8p&N(`G=FTvUF%?}1j{-V1{{!mqgy@CL-dFJfx~<K9I{Q#2$0hX7hM=#=pvdP)>tI|d7^zYQs>)-kI{zoz-^coeZ23@@XxJBN}KF|&5?zEGh$QYHd5K=eK6QlplK5c&Y(m$Hz6tWuEG-PePuKLuD6fhcsm0gEcpXFUU&uL&3%_!(iG#bm)YK+;LdBvhE`uPXwuEhy{rv}}g*n9RK2eeM-hx<@WF9|K$S2eiO^2F`PGED=n(5bve{ThwGlxi5}g(s#f!Ar{EiG%V`Dv-ZqLV}rMxIMqCUD|zgv%FGK@vS!PvZ>Id5u-5?OzN}=!F9^Hay!(YQ>wmhwY9>x$+k#h@Gz+K}!;RBBTB~3ZF7XinKQiIZX$YXe0Nx?vd+=e9D)CcvdO$M*BN^r!xg!>VIMZt;->ihVz#4~crF+?W$NVenPMO_nJ!lxC=a=zw=GfiNgb4I{sj8yrcr@DDL#k@@l1n6+x#D-9<B=LMZTfkg>DC##hRBY?2p|-R6^9pnG6I`(cxV@K3~o#^DM{9UTTs1TiH3xy)2E-08GF|)_;5x7HN%nZT11+;@dCWx2(k#+*{Ag%4{Q&+Qk+8Tq%8geV7`QHMa<;L=p`S<26dX!GkVDz3cV-zuYo&UY%Vy|mgC`{ePDHjt1X%ug({*4EGYw{iyY+hA3xcXodvqKm1OOffgO|7;Tcn&1pQ7}K(*XHDpc<*_2j6?(R@7qpcQgo0CDCGksS#cx8#U)TkkC&T_P%yr;E>JuXpLU%UzCu)==AtXs4sgCr<YF>+0DMqyt@fKM;Y0-7r3?1kzt$Do!@w=2prb&r}3uu(c2VyV_|*=TjZ1Vo3($J*(O)u=m_DGyF%x!-{i}dU#aUBO|9#nw8k{yXQh%+mwH(d;^}5Tf}{5jIqO_7jekq@;L5uN{q;tvCBmY1niQ`;Xv&2eQhcKK3!~m3;?bF_xaW4$y=y9Zx96bO1aQHaZrgaZXcM=`_4k9Q%ms=1y18Qyfwvt0zT`Jn}dCFMX?qoUQN6*mt973Y11DuuGvGrWyp|J;khpVveNmqj4(Jd_$8?X+cPvEG>1IR`LbeiBnW#$ER>}*pu83D&j@p8WM-TEOS<`$As=DpuQQF*ERN=(D~*LqNJaV-%pH9SIuc#6`))R8@GOBKn1VxghycrJJfayW2i%qf?+iG-!^fkP^sb{^bv0DUh&=^nGl*z{mNV6^G%G<?sK?F@_O}gh&gmNaZ4gzlX!>`&3UpWrE_W!G6Mt?Mp@3?p7{Uc0fNWhVx=05Nq2$l^|8ZCvv}j=0uo)q=N0~pg|NqH;%BP7tn!H3zmZ#VX@}<V0&gG1e&&wc-y{7Ve+AN5VzMx>d*(FEa(ZWH5NqDm17@LeL@&4qnGX+Kx%`))?TxwVGGToN!>Q?N=g%67NUN1-<Tf3D{RD!TjuD=!QRcp=;xxf6ly@D}y?BLFi$~wf7Yn4tJ?;pZCm^4@kR$JHAhIN7NqqOc1O#fXT^J`h^E1Z>c{!AEY4nJ^twz3CaJU^~Vy9q?0=hIz97l|{x{XN=25+rTnPNDdzN)U-_DN@rgYC=yOK;bHunEh#7IhHK44eG(ZU>)(rChSbiB(QnSsM|)HHpcxN?oPkO+!&y`odusdaDWdu$L|F3%@u-*7t9U@#CWSnwl(f>_nLx4zc$F@(*kYK`6}_N=;!?RwlD!t1o)C>873?fVFu;LDJ^>KJ*Kr__>Yrw7cs%g%uRT*A3mHizT|U}d+%!5+fKr9StU!vgf913%1fH0sgfsWv3U^ZzRzIUV_eDc2Pbw|$v%3>Q$QALhlaPr4+u!@Py$eixR&*m{4U+#s*bB6r~vin9mhBfqaR5b+8icb#Xze^DCgVhfl2R!a>++*>`8Zen@cI0)JjxK`S{tbHceht8N)Dt51TTY`Vd=G1}~pR6Uv=9ZA!rmpSj+n{?g!jx`IEqeXjAr932#aU8!e({m$ZcG<usd^;4?p(;}%?nde=WEKkwpV_NG04a49T;cE`~$-cI2{p5hH34DKnPJZ-&0vyiHMh$#wuuUSCvo|^U{w5=(Cz%|v*U%{QW8#Bw13PUy?iK>7tji$SsSfwHo3{g^?{PmFS3Ea0{KXLzn(_?VvNP?qVE#sN2IfyP#s&jH!oZW{u#tIa`FjVdlEgiKI#g|1hQMTa?&7{x7&5xi0QR>Bz7nn;V6(`lBiNHn2wV2hTtO;Kp}}UIaA`(UO^M^ZxDW{ZQY(B#L|!MBkcEJGp8Et%BsA;-PtFA!gA?+Mgr5~R_j(W<mk>?UL6>>Jg<wvNhR#7?5dl@PZZeDF0E!!9gZ}#)M-(&U+`u&ia=2Qt;PSlECzrOZdlJi(i~(eFBuml3Zz#$Wpgsb2()TgBvJ*`k&G~7=0TV7hXV81x<K~i^5%j9n74%TQW7(5I8oK}KRO(e0C{|JT2=!O%m8QlNtwXJOM0yc>**q3f0z50-<Y+BMxd-E2gSs)?xP-x}r8)lmLP4?=I7k-~-=Mz(cL+#|NHy^+fCDa9n{wqlC$u`@YJ>kM?td4w;*3c?ki{vd)TZz!J|^S3*>Msvkfw=m1#^{ZAVlS{hVj?UA<6wvx6p$M)ff^CaR!ZI=k{Dw5(;dL7s`02WtrUdzZbbX?tn|H`#M3h&Qf~saVL&@ZZ13~)|azf2OA-86Pce(hbN@?GA34YPC_FM=b~&WjRbNPN=F{-<y#I{ZT!JtWD;rx3yWbUkD>^l0>zj|un57;=02StSU`Q2ndD*WeDAwxVn<jPsbzG!{IlwgmxtCiJDOsq4^4%y!0^)-?AO-u^>R^vx!PXmiIl|t6$bZf;BfhmjXb?SycnMDUJD%IY^x!dMf>F!(~mQCiBYUrs+?ZhdOQ%eTZJ@jP(lrm+Q}mcmS&c$HVVrsNYCKvr+kc>JBJ7Z0A!4lq*a^uxITDu+o<3f%=ORx0tyWs*Dmse5kl)IGCHBh!oSW%q`dJ}E4+FRZ4v>046sb99MYR~s4{L)PkNJY*}=Yk9=>WU<>p{1G#?h|Gp>VrQ{O(ZnbR~@1ZYA*OwSsaMwyoa(w#@0f0e&qAqUcb2}}l;H`_li9lsE$r~Uw%n?FoDABPHAmUt@+fkDfR(7}jmRAOo<pwB<aN<rO(pr9>V2@OCO4f#vZWV#qDj$3EhNq1KpIr1gAuO5NVHZ>ajI4Ik=BeHjKZGB!eD!yIRx1oh@TQYNnIssrQ3Vik4|APkV1eInn=Dmm2wk<Ps(D=O5zIY$ICN>*tLGiIh#ngi!z5kV)ZoKwV0#kqDGatt;meg?CYOjTdI(>ly&7pb@jAhE=C2N;VX3m2-=hXxi&QMxtMI>}8iNq_qU?0A?W3|3WovZK(4;Lbt01T4FOD`nozp-@Ph$I6jZQc#G_k4g?ItW~B5ygQ9zqKLmV@bAGd!axEa?})yGb`bfZn?w#7SdX>@3p3=kko<L^v_Z-npgg!Ka1em%F{?06DUu-G`%o4fD}`lm#<-aiEWYf+=wYcHTrWwWN_04`T|Wt(2V3w4Zxwse!C0NMhMoq-H;WZT}ju>u40EN-8#VNz>e!H<S_p@PR<F^Pf6gvCzW56RjjRSI#756ppiTjz#|&A2@_ltaZb6&(s0iRt4HKc{`4E~F(e*)$v=Eom6g`W+~FHcQ*4_p1`vL_W9f1iGJJ+!R6=rM=zrmkd1J?OPSCyfBadrkzm>lZ8RGs=#{4!;!3Q}fx65u@`{$aHP9eOf&^~f}ALgQiwt$n~L^7Zo#PRr79z?KVvP$z?2_np;B>TcSMZly_1sG84#%RE8DCf{SoCdVKI`rF><3-l}Hz0;{+T83-2X70^Kv|$po@Cu3d`5eKu=*!}^$^_%nv~fuC{S<qhq<po5^PivlD|S?@*-tlfb7`phZCysBTA;mFR()G2HXSRv^S$bG<X=l^H%07DERjT-0gz9s5X4PtF&H}Po_KNJ6CSKT1;%hsY9}`d_b$Sg55jCs^_mQU|$&CNI2TlH&Ud#H@@*_Npis4%i|@SC}Wl4Q!YE6W%diNRIFHEq^i?U=ctT>IpgzCp?s?1X=j4o+Gfn&PgYt!H_H;0oE8pGhsF_+rhQ6*?j%%@15V8~;IVNnzf)6$(=x?nlgN1HN@Xo~u*uvA!$x>yoYfi#k%?0<Xf-6LyLfNoE((LI^qz$-*hg}!n)9`nLkEdy_p)b(v{QTQYt?8z4c@N$4#;;P`Qiqair>Z5=SGPAJ{F5q0x<xMrW24joq^P3RT*fZD0b(G>yxIcSrGm1ahr%5VJe>4z#imqWjBD$r&J{ak~gpvz*J2X_DYfm+bZfM*N`4x3=w4%#)sLY*`?eqJELhLlz|&1lO6&nc*MKp&n?47q0$TW8(4|mNkX1c`N=I4`q?=zYEa5ouMNIB0v*{K$T)Yk%QtiMd|L7?I5Lb!5a&y8<j7!6%?7^j(FCKjHE3`o3me(sJV>tIr4UI>S@<rI2M8ddM+!*~wMpLP1uT)M%zdW_Le}d_((wy7!lQy0B0~~~ArfCEiZ+^0<V;{_*_I;Olv?!od0s<JI2lN!qOSe&hK956NnP%W?fv50($s^zEtjiTjq0l1L7PLvn>_T%sK6fWa=g~P9sTZ!L@$m<w~58!W~jFEqcl@UwPs~-zc+=w*&9#ZXC!;EpGc?uO6;59kE!N$-~gbz`5S_C@tI=h3LRbMR;Pl*eGY?x8bxIF^iot4D2==EV#Ia!>Yu|L%=1(uYl_}aw5JQMzx(Snw#e4e#2x;NoPpN#aOqK1y+|<_%=}aKFnQ!hx0DzCTs?{xAChV#62{4`LJAT?jAG`ZvOXZj7vw5I;CjJuuy~<+RU&_u%;>RumUPhLP8!-Ky!%Jg^(}r}*b+y7&Ad`dGC0?nuarlc)k4hzn7IoHCjr=UAH<#tDV<lmrR--%!>v>~E>{WV)@E9a_vo1rs~-(i16J?Fm<;!dv})--HW{q6L8_|(@1RtbE%ez>dl^fw#`MTZj0hksK$83wWL#vP`=7vD5qL}1wj8QE$(&Oum%4px@zRM-i#p_x0MR|E1?q-FDm`RMlEKS)d%2lS8V|e_T_TI4)49Sa-hZ=2XQ{$=rS0D-F<x3_WP47rEZ5DijGtLU1YW?^k;*fe%Z)(0`#v<V8k@vtV9ecF>a>wb`T=r>J4q4t0g9D)si3;BnP~<^;`EhoEVURMvQ840=H))PPz!w>Q@!ho^VA-STad}&O@Kvk$DHw86W~wSlw~#zlI_b*TfCS7LZDwkpsvV7J&1Kc`NSPbz-yBT=-MC<{-p0_p-*6wFg~jo<X03^MQs|*hZjMx_Wpd}AQjw!(N+)~@cginh~s+i>rAQ22QQm(%)$eM-{bb1$X<WZi(0JT+XRc^A)@;X%(0!XT8e+ia$cZzs%>R}PIH<0x1;+tqu|}VpjZDW=VgH$trRnoo{9||^9yah+<BdV7`!nNeo2!hc%Se`(M2b=-&VW7s77{e8#1jzDG~kT$!i%mGKYCy|3asn4yFN78%-C%aE-IMQHAt`h+XuEmKuzSKl2n#`GiYgdo$EbA)iO`a-70c<dQpZ<m_hC@2fgu6uLA)^`Y~mP7oCpe`_ws1?x43QcW)@%&`=f+ya-&K*}E70kxQ#Vk&^ZF>QkI;80zLH#gpyRHKp=!XGi{s|<ISTU*E~|0B<ytc7|E3EKT4mBP@2{XDf@-F>kKueyXX+oeWM+}T}<W}ic~+58;3g9$pjgL@`ZiENdf3rS&xyQVqKB{w02G@c!TIQ9hZt)P*~QxsA)rzYWGx2Zktp%Md9ee8Nx4BBdlgSR#oihmeMp+mVS2oupOw26gMJ2aNq;Il*RLmy@6OwfS%cmihNVeK|e0CD_<hXp|Rr$!KeTsygW_7ng7#(+$jiacgZh$Lz;^K5bsbI!`(i9)CMuZO!E6o<B+)tSMLIUfrW4CC8y<y!=-9gTs}gy)dv73<r8qdHu9`^dsIxe5csU`sPT42028J18r_m5N{l1Q+?NfXV2g3W$(MXxQluGVBJY+^N)_%1rRHF_iynvz3&Rexo5fdwP)xViL>i;abiiO>$o<8cdy7L4E_VC}4xtAm<q}a4pu9K7bVjvUBVePt%<r>DK-cOhWyDb;n%2sPH274!^h9-?@Dxr-5LjVWik#TTnTfiL%lGP+7&ml_iuhiMC={4Xajb{VpWut`BJlDnQ+vv6+v>oInJxLk^Q6-!_Q(*#3zo>!g>Uztqcv{N^ckT$9o~$|JwX%@pN<v6Y2A3pi$5eP6QRya||&P^Sy;CUqvot_J<6=nsc@96-<h78?z0Q%6(AvRL%xovkAE;4l86X(;~j8LF+b^<|tM;i{ZapHe7X{Gzv4^*{}&Qp=U}GCy-fp58;pob1ybP{h+1&~+E7Ti&rzT$vK;CRdyeNusl_?4=Q38IB287+83oh9B$R)|t2lrvXj!1r-8M<GlMjCwS8fzq69b#%6Eyk6>^g1wo2X&jYRNd)*C{6-~16=BcWe9tm0oCNb~XA^4`V%%a?NiAa!E>p8mRgqbM?i~Z+dI6qQyFbs6>D-NDFCpmyErY1aIyEeerT+k#h=NWJE9(vZ5Mm;K{EIevz(gwPWQF#@24z)@{>ytn4iaR6r(MbB0!f-S4JYz0ir{YswrG{^^R>bkR_3kbw&;qBbU`&XZy`Oh(&J~s-6C$MIQ!C4rHc;G5)QmATUt+MAJA>9_h)D(<J{49D|HHF1dNcC0{aWxz8sy)t#de^p@bmbRlc;#{7wX_HdI$gk{(&}IA{VikI{F`JH*R1{EkX)bpt2TbT859G=xV0giWY|05xAz{h@Ae+bPPY+kWn(0eI69<);me{m)&UfZDuu#Lq9b~rOJaFK`fQ!AR=gUJa)1SnL*6w=6fb2GAy&?%+Cq%TQubm7hOC0=vvB?uB~s^PZ)*2g-mCF$K#d0q66*<%l?GXVmdtjDZXfiMAP}pJLOWA3_M*YmT#hpT~F%EbbDG5+Wu6Z8jCE6^>kpi#FLBDvG)qEo|Ldhp+esyL-#mMolkE!M<E-0xmI@ybAWaZR8=_`H0_Q(wA&u^*+Kr`YBM=oHVFX$f!e;K#|(^T)b|YYCy(A!Od=r`!@y(#a>djdJ*%H=#t%83yxuZ}S=)z(9wj4Khq>>pB0`BZ?XZWm&@T_rcXVw?zIx0P^zRYgE}icH?$NbNa5H|RAU^7xMKNnabv^QMMIT_L&r%M{dch2?Vi4{~OKLu8My^W+qx~3Y?k}uhD|YK8UOb64nyj?pd@<SS1k!O^6Ps6X3#yP<fOL$}B*zJnj`SmG0R0ddZ^i(+V)E0B4GSp(;O_@==n9Ik&9o>s`-F9=cehMOOT<^t$amtOfbCpi6FzImb2Fa)Z7Tnz<86biNGWDFhN%Vm<wx&iHy>L|G>bN6d$#nh)#=?LR;~<_Le8o3sl|~mD+Q!7`O-eDf5N2n%gvP98Q;E7ne$ig3Y-&6v%wWkdHS)&1_u;*##2z!9`R=Qi+FcL$b6D$_Yc^OpAPalz{nfshvaJRH7hXz?q=+WTy`&&t{w`dVuOoruwF0;i=}~r(J*mXp~X_vjrmNnB2-Pk3DAH()G&v-Q0E9ilIdnhWJE3VMFX<OqNjUD$jR1nWV1gViiX}({4=Zo8qy2`Wy|YKVhHLKOu4;iu1V6_b1H~K_swM;ENs!oM~@$WBJ`b3uWe`pd-v&4CiR9dLct!q{{+9YE)l88AzSnh9pIqnomjMiE@dOqiu282cw~!q?s`BYVkAi0TxY7>ugxzGViAp<!2Wm9EakHF|4jp;yroL9cKqq7p2o2_x*fvtfxge%jY3`r>60kvj<Uj3v|G$b08@W(GEPAS9szZ1@M&XF8hPsCYE?O8Oh*8AR!SiN*A6ZKNdPNh<v<l^1!5>3Rh#VAWFt++oKgD!p)L;uKL9@fK>#i2K5e&Pr2JdpH8bDYJ=K#vS3Z4DYHgMU1|6w6XUqyNtonwu<4B?O#6gV*U(rJ8v5rEvq=fvG#JKYsGz5!t{J#CEJLlendV=Q{H%GXBZ*LlQ?c3aId_VtC-&Tjfo#!nQwY%9}c-xoAaEFo@+|@4b5+^B9QJ=C~it8qMHxuTXF1bcy0hOu&hG5uMBLv$D8zAa(F|@3lbFN;&4wy?Q<>J|Yiv0$_=qkPIvMuA<`+W1<)9~Fq3$-etSDKaCSJzw6YKpd0t#7#jfSGb^+5cwdN1{wAV$VlN>{BGb@;|3?QWB)9+S*S!61AqV90b3C(Z`5&5t9Ui61>vIM`<@&(FV&)Qp-G(av>*EJE!0S=$jTjs8t2l)+r&LcJ=`JKv~LNH3Plspl+>&#d>u36FYrxd+YTVIEGL0=6)uq)0A*pBj=MaWEZUl#Yb4=7~gV7Q{hrfDD2Ry5M`X3n>KPcRMjTaWEX&4=2TC3>GOg4@=g#7f`geQ&JuTtQ2;@}z%Db3cSz>8VXS~}P?_FOg!M}w_>Tw>P@utAnH&#t4hRI?b?g2p>c2I+rC!Zd456`HdC|L<Qh=e4M(=Jb^IjOeqa0TpK->#fd*BVmJ=hNaY!9PM`~T@>Nv=D8Tc^r|IlfzBl5~u<CipLi9V&RU65P+RlbZ%!`pc~~sgkc5L^u@y{EVC4JR~`T$YmgM2DuW<#m#b{+p_!3s5a<{5gTbH334oSYyPPgMYl#h!l?QzdMT2e?_owvd4&30B74u6wAK(-d|9rJhKXRSmD22Wgo|TpIEQ%D0lbe!`n#G0lcmw(tMVGnH6<=PspP82mo*MQ#6StcjTjsP@CBUQk*eLn5CnhjmON?-AQen#+B-zHb0LaTb~mcnwdqVv8%AjPTacF27)ZuF0#=orHFrEKS5x)tM6<_Exy&6z>53~!QBrk}*+usr5y;Ix;Wa2ajn7Q^LeyDRBZ4HW%8UzjQj#LV*u-ciw_o;?CVGcSCzxj|S?W5A*f4lwvET?nNiB{DW3Q;r**oxOZUIzrPG#ASAhw{}R0C-ANSij|T+WEDUWs{gT<(i8KW(wKU2mL1SuuN>yWWs_Fg*+vhkRlgoHowd(Lrgbpj>1iHXX@wx;i6(SikajJWN*rzD|VD^l^hZEH=jnnc;MWZci;l4)e3MLpW7^;*0B9#NbPjz7TxT(u^AwS!6n7@XQ(cA@XBO*}Fvrb59vDi+1DOSK_KRbF)rcz>3bUYE!f>9$e3nVxQVIG~}!05f}j;v`}5C#8_3Z2L+y8Xe6?ZW=c$c8iZ_49?`B!K~Pu1iTr$Hh~fQPIo>z=2KPj;A?(P{HnfSm1zXq{;b|_A8e~;nAN{QmCTb<6RLl$f5b0XXzNlDO8?z=U86r@rdNVmgw}ohKX?p9O_`t5akF!-dmv%s!{1v*PJ4T$pz@BUk6?#Vr5Kol=NZs~<lGe8Uq1g4Hy5N-2on0AnaBlyjf{e-pbSBd#I8cdY#`kJftTQ=DRaJXP!XE)izqPj42N!R&+7o%;oa?B-WWGhaQ#`;2%^m)@-O@#WL5;VX*wj*PoU>;Px?U2U#tZLT^dsLW6ua=rE!dD@ZqQZ$b8h;3)?v%bAMu_}wR4D};sNxa0kJIVOA%8n&GRvN0Gun|X7zvpT8A&=QsbT63-;+|D`@7xpOrq(Tq*@NgobrzEEmjZkdu<j=|8_`4F_9FTIHg98v!)bIlwNdxhj^uhIjxKS{V=HU`@|S9dBEcRt6e@foT9Xp*~#gz{D6qhSs`q_XeO<m#2FCrhn<8Q6Rtho+3*?NR9m$19<Fhh@&t$ab#sa4;YI725dmu&XJ6vvPB34lhSE622jA;@lDMFw~s^xUeci#c_NWi;_W<BdcvixMv1krKetYdbE%p_2_~mc^PY*K5Z|`i+fc{;-w?Hk;u`*;-uk?Tsx;3La&-z;t@^K51a{AmcTd_Swf<nt0L7!^MYhm7<f6LhEuRuuRCq%W4S(L4Bc@?xC~(V2yEaij)_qO}yiMg64`D2Hs@<4Pi^Ft1iaKxLhwKX8xMedR*x*pnfeu6(QBaJWq+Yek)a!TZb>+R!uvju=8$?#apfTfVHQ|QG)8HcZ+SgDLHOf(MOd|^Qi8=6ph%mTpvOStK^W(Y7zcTdpT1+v9*t=nbA(=boxOyW-2iC>qM7@dbVBYNm|2RA_G=Q)0&{YH!ZIMmz#Ej-->k3MdQb(Hd>sT0g-Feqrw8A1}T1IUEGulO^ISr^yG@o<^7y7L&HoRrh_lU|MFX--$M9X#ZZy76TN|d{jBuktu#35NhNXJ3!LO9+UFMm1QF9e}?<?G1q>2&&@(f$=;lC82x04BN!jTZ_2Y@MmWR{;u*iPhbl6pwp`hy%TCjnc#oBsK$RkeS(x7nQn2sSZv>^z!!r`OR;5(<s}`1V|hyM`cUENhMJO5TZ~f{`!uinBcWlj;w=ZcPqvXr-kY5F28sd-4Y^R2wYY0%J;H(=4LQ#ndjvQQdUuSSJa9v+;GNv@-xNg+#PVl@XL_ll>B;jROH(3!Exm<c>g%}$+j9kj{Ef6*tMN5YlZq~(f+0IX4l2HtI!Mp)CwZJ8qgIq%@Qhl$4isUbZdjZS;)tBJ})I&Zk1jzVya?xh!h$d4k(4>zO-y_sOCe+=n10Dt0ZeCKN^gR>5m#T{W#Vl<<^)-;%!#@6dY$1l>laZ5_$5Ls)#x+n=AvFAO{Em3IcP};eRjwicr*CV+HJtD>`)ZGWf2E6tkW<vl)=`M8pd$A401O>_MiN?;Q3Q3%V%4(<)x>={u?dY3mccIGB<*U?W=EOX3JpyD9CD<J7czW#S?Dz(c25lRK-%2(S{o1)ya4tHQP)k&y=sd{=`76eR%Sjw~H8aobQoTFsp1V!W&AVt3Fh+fAh1O8kC07_?9@o4>wD<N0<RB+c3(32DYJ=$r~z6~pl8INvuZoXN@9W8-+6_hFd1ZdHBVyNp}5*N1CnbPYb;Yw*m3O<Rn2ESdkllJ%LtY+o+7+sf?vwYK$i{0xI7BrHG<;#td)FjDw9qP75DdsYfl!hu1;NevDJg^r_ulm*b3;-i~9mkLEak>o)t3IGHXba@s_C&8ovfr-4qDw||DDDzi?RaU5mn*&EcP{-HKCSXRN)<A{g&k6M5V!tRPbY5h3x;vqyQ-w<ZRRACI5;`B`xY*^D4G8g+neG`_nWlyK4i`<^3`~UV6NQn?gbreNaqnD>(ikryWGPjc!*Cp430LmXij#=g#EJa4%~TFmS2nr}!PI{|w6>@%n30r%p{0b%a>JqT($V==NQCZsg?E`Bnxt;7k77SRV-3bK^iGPyrcqSd=pi1$MbN0=E~&U&5M*d5g5~Q|%0pp65HI-^q;`!<hXg@vSH?)FF1Ou>L);+n#G+GRqh_)!dhwA@wTmxhU#e%A4Jmm%OJo<6SDSZ?p1}$yvf8eS+ByO?CFL2RWR-NM#3U@E<OUK(b10)Hl}MeKyI6ml$+wWv;OKwE*MAf_s~-`x1RWHE@!2n|F-_)-$A&^RnWyrr!q@P~bCEBh2v0<V_JczgYpSBUtSTuRK(`4@f^6u{@(-7R5f!AUbTu?I%>CBNmLn<?LT+<I0U)@UH&SGFWh5|0W72}I`<~I7m2F4(N->ljm;`Si8f7O5=F}l<zM}C#>TqSE(=Kh!(9d#s*X_v}!PE`^O74Rwq2=H@BZoI>BS2+XJ>{eYJ}J&h0&xqC;=@V|p(!VGVB{CX%j&OyRbi^=<4~|h;jiMl4bEV6>0RozqhD+3H4zIbA~Qj`A~N}>VY686TJX*n7k30b+YHloH(<?IpBbu#F}dlc4ZMbiVmbjKf9HP!yuip$dc@MieOVQ4&2=z{2$yLqGBS|n++uX#iQMtWh79LMQ8Qe98>|zvzBjDuP1l&B3qG~1DkhRu!$R}h9xm7bG{U({^BS$OE1)wXLF%g=YgKe%LiE#nKdeDA))555S#TcY3zubX3cC>aaHcD(<5107o0k<qk;q>lZy+q>6@Sm`u_NEfD>lWZn|nU>HkSY*IQ$`*DiN%MJZxY+GK~`pg~LLWiWclfb<5vGoawU8KS8JEdp-?SOSWO5VX=gB{Z|q3=#JuorC5NBB229#<bWOiLVY|i-i4O<`DGzkhTB|<hHwQY3{@RJQv9rWuCrs2k}wdzwTqG`*mb}*Tc)WPIc~4&#NVVg5sDO6%e|y;Zr)2*${GZPbIyoxRc!*umxVzrz(H1vKG1XcUlFy24N%cCH^6nH2L=(;TzAR~jBFL}{3_$8lV@(0^l>9nJ6lXPoA=G^R1`05fM6FTDdpx;U$9xd@Sfp(SLwn+?AEBoVZn0I%4XYPKp|sMRR^SppKypq<v9m3alI8XMIJO3H*23=6bG)d&nI-k0lXssMj}TPuxU9*45B*^rkzSDlT0Zk-*1?zLI6PkK>!Jozy#mmplDMt3?>{P96>yRf*E9YNu-<z6`2g*Q1zcEF6&dorW=mvjO(nF^hPPPEB9$KJFzTM(8{sLy)Q$Z<2uUs&M4MI@p`8cuaV1X+B&|^YZkgxW`w>Nay5dns;Y`p)ht~7N3+_DIT103pcpImIvB|C{ljug1_ou25HFRqr+0DA{#A7V>e85R>>>`tniS#jclgNsRED!cqfcsrvKe)YqL_>gXAle+yqKr3f&hehc-Azn^)<;}cNGf@of;`bYMu96KfI%kA+d-=({Mv}vJBH1Au**`-B4uIjut+AbxHpc)kwxw%R|InN^FbL*7VCKc)DzXiLBAFmDL*25Ftnz!ze^SMDl35WTAnxYX?+h038^XB49geQ=(vBmvMe)0ho1fATa>M^Y1i9z;(m0towBO#DL|0G!IM(?7x&&A^eZwbBwk4l3FBa550K+$Lo2hQSKzvmQU-vx9QySm}qJeWTA4>eTcv(8$*Glc)X+dpwF1ti4uxT;jkalfII%rwtqWEB1E7CiG_=lJX-<8Yvrzq|0{WjE~@ntqsB?Jc9Pan<o|EElt=)R5*-Fp1pcM<FKR#7nnCre4^}BP8k5eQcp{OvZ-TgRYm{kKqo0MnUQ(tO!<~jRH2;63RRzcd7H?{D>5p4cmm=x-Pp$32#_0mfddmIjUo%&e#AEOqbY~W>F_lKl{pg`ZduG`T+1l{5UZ->r@kE!L5s{U28C<1=k|*w79)4XfYkukVySZg!6O>sbw<0&G>Amz@FkdMd?n(1yQbLgt6T-gIRiw!=eqC&Xy82|QXovb{oW%E2^JrGK74~+u)7w4}5HxL@&{VHa6TUC?cE}q_VF6DQYt6zby5lsgOUy8@4WcdCX@UXbL;!;tLJ$GPwv=4UbEAlu21!<nA}y}ds=b2b-7_*QJ*tdQAu@mh(*(V&zf(o#83^DrDUNt~fg*4OkwpAzdPa>Hi06sG0zz%<pD;W~GBOkfkokOo)ZFec|4t=hiAhJExP7wYCiZikvn*)a2fV^P2jdP7fJPP_KvWzk{D#DV8V+&8&R>dQM|EUzpP@qUy1SD}`r^S390?_^B|fmv(!LM3=K7TAi;vF<tjm%dq~99Og`vqfCDVvtzCDiTIZ8<Js{<+}X|%cIEuXS=@u1<!EPY4}b9GYBVDP~_n+GTC#6TCMsNuJiw(OugC`d?S`?R^g9C^yRu73p}JMY5S8!l`^H9H}LS$QH!6X_o!6c*>mzy?XxUyGLF)>SF?M)(GS`|P3FMEuB(d9cXxtyAwdjx7w?-bpV&5%$gaMV1c_s`5VGlu|yl8`+6Y=u$k$Q`}pzWNL2DTl^jbxR1wuqT5OzLuge5m=A6(h`oJki$uyi`Z{&cbgpN{N3oyzeFc+^!G!!)7OuCT#uKiU%~Nr3O#9K=Ie$+{iINfA$N*Z@=oc7pD@t;ZU>FDmG(V)IC+uAj5s9?^|9{?m0d)a%0aUrU9?F8X7)vPCb`cWJYbfCwQ8YW(zDBP2gI_-M5PFrYtQ&U;S9^q^yrVcJti|*XA<|0C&CI9V3O1{56Aymuhk2GLz;INPpf)II^$AS*>K?x>bg_^NC3zT4&=ug~lWkpMo{>e^9V(`QtOURY01#jR*QfxY05kzT05u6i1hFikQQ`H_`JhkQOka=f=)-J)xcw9C*gHkTo6E?<BHk)_u*_s+v`3>M@hS9kkr9Qy6&GfF$Hfl)3<m~(5CusfLKxAKFZP&?D|GK^?oY*bbL|v6h%X|&c{Bv01QiNFJ$!1x4y%OKkFdyM5#MLL$t57|BD4(!&u~^);J+AT_y|)>+RHS;3^D2)>^!=Z5ZvZ5o?VXcpdq*+cR~<{>s3HUjk!OnYy%exp~?edScEx(H8!*oIH2fkVfa|D2|cGLWrj--tq3At77f)sx>(1dpNWo?ns65+*bIJv0j*K#W+7r7CnM;)cofxLusj?hqYDjADe7lGyt~;{Ii?X4Y&}y{rfZAV@J#0!c`VEvqBR7?tP-sRg;QN9IQ@ijA(bbgp8XnXR!mq!$cXZo1WAgNt&HiA(C8CbKyuL@8khtk0-=%-M%sjTpJ@q4k5W2~@{=8GHG~R9L~eIvL_)aN$lnN@bYx_)!%e%y^~pHj%y9>Y*%q88@(>#DNEjQMdZf+$g^7u8L}kv%^=gC-r<>ho{a`j4tS%NCB&@Qt1%fn2kA=AehI&L<BN62gjg2pY46|m0rkz4i9EOE)V%IPJ+Q&xo5hWBS2|-H;rB@&*2^7Qp4+;xsE)qK^xb5R6136PCQ3Ip2EwbKs00TVl2xShuLS;6b!Da1lOT!Jy)Q1zAGnkAR7VM%t8zN!)0-;5=_18aYj>=+U0%h{D!chogad#JQI531Gpuj%32gEq6p{9btVXo{e7n2q*UFiJsuyLLN<XoU!?5nfFwjPS4K@DdR!$hcrkuMqv>m8)RPH_0}QHTc{df${y7<w6<VKY++S1iq)#O!Y$ad0jSvK+Z=|3@=tLC9laj~{*u@rZHAkk(!R0u&;C5b4LZIB^;{NmPc)Kbk)D$S@Xjs0@cV4E#!X_8ub-LOn)VpUL5{aitI%!b4z0XyNS0{)Y&|Ed+;B4?*igj}tl;<*_k@oys9D`HtYMqA|PAmCh&<|1TFvg%EQe6A6||ITJ#m4VpkAj!_^%W+Wy}D#s>Lh|$6xV?tQeyhxm6LWsps6Ebo_Sa~^Rq0Z577+!{3!S_fX7a{%<R9lS&H~if5aZooy%ME3aQ^apV+<cnF9K(bc57mPRO@^dbD1ys66cG*g`f!xhC6v~LDMuk$EGWZ=I2ER_9fLs)mcNLXu1Lf5G$;>RF#JWJFtc!j+z5&$IP#eb$9Fl3pv?IQMEn~Ivz1Q>Lc&~hTwHk(7m4W4iWwrJVVXz1v^SNfpkO<=#Ynyc{bn9(!oUs#-GvF05;?n=a63^9JB;yyTN(<Nirf``szhS&!#5M1Efa*@Y~;UmtV2AECsQ_muj*?6W0W&=Vi*{-MuDp!F8V`*ql0vj1TIIBH&~SjxvCZ6^R%MN5+9_?Bbbq182EoOMea>R0us|Wx=)R*4PsVTf7A{m6O0IDTkvXxB0TItCN~~pW{Cws6EYE5NqK8fjHh*Dvep_HLuK}cO*8`e;gT~%Nn0j@h>HoKU9%cuJhM@lhBfc76buug1&)pgi@<vl?&8f29tacq4N?_?n23$XSKNbqE;LV(gx~UwfT&!dJkLQd7xMslcsF6fKc~@&%{HN#v{8&)Z`Msu7<Pf*MWQhuF?@+A)bK!o4=NhS*~dJqxpG5P%#O@7G$aIrCg02*V>J<?4RZGR{`2ifBtn>pyLlLaA;Maaeg3IGVJ965rUb<)qtp%o<?XiF4huoq1AGZDIMX2(qMkYKBAWV-9}7Y|icF}4E3VGoBvY0NFi0SX!f~LAa#cE1!wr%N3#H?56by@k10f1QLjW)UAQ+M<A_N2g065xIaRT^wWJ&vUA;k${FM=9&ydtU|W?q@(nlWF2`5~%wP$b^Z|2i@bCg3bx@VVW4ncVzD!g8_Ad-pp}UQfFp1au1^)Iys+n85gYyYxRs%*$Pa7bY56B@#D}P%_-wTrRfjOTcsvc*)yVNT-MbYW!d|wG4ePV#mLxFhvwW3N4DcphSV##Fw*f=$Z^8D&p<NBZL55rYz<@p@Y@}4R+wUMk14eTB_vm8vudnof7cb*YDT|nZE)eOuZUSn6klXU=mv%tpR|T@Vis**5Pk?Chs3x#=`p%=C^!BE?MVX?PNxt(G9#ZuKg~gh1~k!q8A8J&JZ;5t6oqUFlBN?N%dpGT?gQ^AQLc7e@vpvp==ZDaPFq<Gn4q~;Q2l^<r)0bIiOd|<pNh^oR!sxEV!!m`k~52lUSoHy@-=7#bRC;=(sZ>3}TQ7SF&lFu7)H^6+IUiTDEn|YRga!lJ|rJJ~_Dt)L3mZGAuv`4+ix>-%J8&kR`L<2#F1wV!5&uw3L;=KW@1?tyLFFB^IHegGW4-7C<xa=l#QrkqPoLF$3UQcgmdoHaMWQu+P2FOL<t>COsN?v5s7Z@Q-Cm>~Ca$>4id=M9{fqeTU#_;|DrdYvd7A>QC}~1|qlJn~Poy5zoWd{hcL*gonKLUA`+Q9aRNPym<)hlNM`=0z4RNldyfG*R*~tT<>8%gBp(|pA))6=uov;_e41l^C2tbX(;uy`dhVZ{oZX`<zbIvF8;-FXKbM6PJ94|feWJ+ViTonh#lXm$@XJSfU0?clV$aRx3j-&PE|6=cgyIMtWmRz>j8aB)e3zB8xOAqWNJ!WNje;3G&&r27^7pY&r<zi95EJL-epy&7I(nC#T7&^U%?0(au%fiolNp7bWTD}RoTY>)2L#WFxG^lKso{}-qrA#!^pFT_ipD3`L=}t>~1DxWFAfekmO2pBv4AJ-x|`nt(XedK4P!S9D7;bSzut`d_v|oHvvQG^9Ogfd9r^s##s?g4V+25Kz$D<p9R+YRhbMn(O+Vg<sK4s?Z_Rcg;@ng(_+Za1KgCsY#W?f;1Fg*Z?5d!ak%mYWY2B-1n_V$rQ*SlZD25fbsFcP_HE5~<lvQ_prp7wP9SM^R;49iUos|ApP0vo%Q|76s8@EC0@vdOq?3qeycgVw3ufGcp;v)gHg9Hf(*U{jkW0rO&B7S<D2%F0G_rlkV7uvl5#iLJnmz72B1a@VM@2a1wsnUFXv-&rdm}2DoEe`XPsA9v*IgokxX+H*jCK%T&!)!Dlhp4N7*g4+nN40(wakUeDd@^UO^X+}KaMOIPMlv_iN(%DM5xy88wVn1KY)BIoh+kDcH`D<V-fp$d@m}_{UOOnr$P`}a<`?zL+Po*Z7QX8io#dZqTqB`0*G>#ivYU53>8U%Bz6GQKrT3}Aa&f10Hq<Tqp%9V{l90_9Q5RmVyqhFthz<em`1`bI9>`f3VUX<*gX0rZ+oHd^ecPGu@gnjBJqK*xH)SV_pWtI2u6>crL~u`=AWDhYKxgK1J+|@fF-M&^=IfhMXNn&TmxFIT)WDD(P3wV?IF(|rjDh^ZbFUP#Pf0mFUG|LYvS`DEpw&md!bt$zWde7t}SHi&;@QQ@NP%8EKei@naP2PR_FW9SRXAfFVcu?jZkk-Z)rW#8r@-o*B-{nI!{P1v!pWuP?+>6lGX)2J%EHyLYdR1>4x0p;dkaL$*F|#%zB9STXo|&I1ELzqm}lELPxE(m-#v&$=~H8&9{4tI@OlU4fCGN_XGWiObHOcET=wRkrSqL690VJHTV<=dRP-$dGFjsu>kmb$PPp04s;R|^fqCfD35;zWAd>q`R0L)0A)vH=Xr9zOes$TOIr%RgQUVTJi_jq7O&fL9fXwM0k(kAPpW9gn^q!%HDJ15HF2X90MKQ(^aT&)`SD#@KfL55coRtKdcqIlku$&vp<+Z$o-S*WygQ{I>GeRy=vK3B428CwPAt8&VvL*HAr~DTPl2<|_$pySlBB|BUx@pNA=V{c-JjiU+Qwkn{s^+(KTI|P<bGRC$Aks@v+Q}FGPGh-b>P)kIzi0la`_M{!%&lF8xl~+6JMDz1=SaIW9Q$bw<*>)nUm3r_cX@*2!*dHDlzUK<B&kVP0B-=+9~d_NeT88>eBtK-j$L<2V%OrZ|U7T$X|$8KeYSzxzyJzGzcYk>_qsCy4rWd^FcCX0|+@)VXEIJ^@A?8QZb9&j>XJJW8-BDrb1?*BgYsp484>i*6NYZhpdmA9;J>6<e5II;ld1tv@w)2k`!hKuZvnj>J;(AVJ~3%JIP}C?}D{i>jkr4uc+h#{BW^%ygSebXHfN*dNboNAZzR)UH6Mhx4oT13e<9Hw@Dm>+Qju`BU+5|&at~Y`v^EV{;gxREa`Vma2h`8OM<ESBgCf+)1${gx?h<^Sogkn(77G`<&Bz47Jt^}iW%v-Kg&2mi18<iD?XM&!W_}v7s(Vw>z4L7XY%%4je41#zwioe5YDw0Y_Ecqy~z%ZEE%xiO?^04m!>Q91`3wykBt4}f`PkplJSF1)Bl90DOMr-XVUf2#7+2raj-r<ZDIHX-mwk`(GNLcEOaRFMJYk3(xeLHL>-R(kM4ca_Z+WAM`fk_cWc3);zs`ZVFWx^E{oKKba&<^asLIo!bk1n`?MA<QOY)BzmCGaYOI~NjQNwo#~&QS0gcsM=>M4hdxWZ2L9PJ=%~LHu00Rt|fF90=XNSSg{=0=6RJIl5R!VF|4J8XjaJOzR^Z)-dTurod3hdi@j|n^r8p(L#VLh(!tQy|xOt>aem)0n?G~rSd#^`A3C_s$V!Q&F2zvkzJS3Tzopv+1FTK{%NzA{Mj)jt*ScUudm4cwP-8>txp!B@N7(DvR>L<4%3G6vNvgB#aX+Og{I*Be#KQd@}oH&u!_H^D?#eO(vZg+&jrJTRyKcxH%-d#eEVzlT3>$ofdIFdm`RYfAGIW`yJti+`pA>jMZ-jlT`ciJl=_LlA)mXeTwmU%;svZ3lo!w=@C?X=jEkM!vy>)YJ=wuKriv^c)J{RaXarz@W%#m)brfKWe|TqJ|=o@?1ddAIn2j0s2GoF3BHOEg<xr%s+6REbMDR(>i)un=rZ%SO_p58=G@%_!vZ~V?i1a>0%bBFkGwX%Uc2yd-qG+&#Q6OjuXq?E&$RIZ+N{y#j5-VR{OP97)}?&=jqs^BT+;6?=;Oe*wdl@Ni@rnbv4?rCT;%3(3~z{`q@p%K5NhD4X@rOr0*E_Qym2!Fy^z8*H_G2_=t&jdmKWZI-lCLOQRXq76|ZKCnup6QiSOup$;Ibg>b5l)KGxUy29JtlZ=VEehz+ifcjo*XkH%C^!+OF-YtovxlBt2NMePXgx-6lAt?_pSKAh1i)g$YNt2D?#kmn&Jj6guJl?lt4Po!njpBAQo9J#4)^{ylFO80|phMs*l9<|}8;#r+s>1+2Z3VzZZ>nzViR;ikW9<0+_SjLx-}`tuU+A8<An(~l3k2Zgm?@{XOfGrfIq`b;iH5md`XQkPAVCow)@3X&TBmh9VxyC<Z2A>SE_tHL@@Jk5d6m=}Fl<w0iGjp*D2P~A6&?^5MR>x)&$gKI_$4yA9sC-AYJvg{k1%~Fvu0!&&%sU89-~uG3MWr36_Xw%nFYyRt-~P$Z})j;%?n^7w{SY;ZMY~qgEKA-^qhu2FKnrobTCzmCNV4YaDEdJ&zvjKikoW~(N0BAeD;m6bG)du5nkq_%LhJl5L)4t0VIDzXs*XRE@xi+tcMf?BM?f2RGGQh{);QYuV}587361#ory*(S=3@!N{$C-49XEVKUB#P7HxK!_oE4$`x%j01UFh_mg#gM=K-|v<eKbgH6t?dK8lz@P+stsmHtDGFqvKW@nAWmMJxYbayiXr{x9;5U|zIvKro{}O4nFc%Yew}V^~Ikx@<xDj6WO6${B<!56X;NmXBEtE30@LA=Ve_AfD)%lQD&!c_+9Y?eV}FGcl(ND>6rTV0hgi+2M+|8--3xA6j!Z^PUSs$b!;&6Q*xmIk?E*G3y<jX`p8~*r0cbC$#s<3>LQY2xlmBgfcf{hniN|vajHTOoj$+n$8AW4{)MGjeO?&*9gaB$;glAwp9r^jVROv-=|#N@mUx$B2%|>P7n$F^#CpF8-*>KO*mf2PJhL4>PhIsZd`a3$;05mSdO&$*%(GSTub>UPa9YZ`qXZnO)UkG?Y(F1rN0xH*LixTW>IIkbx__tK(IkmY~H>TWv8i2x#>R8<-{_gc&8F4<s(~W0OgV(bnA3!eV=iDM62a;xwvE7k8-pIjX;QVa-xXg4^gA(MX1GNGhxiAmGE~aWP@3jiEi$?b2urnFFBqHQL+E&Ev57KnIg3>k|-Jp<Rm}FnN+JUT*9)CrtW(|u8KkYLLa*ef#?fU;X-4q5XYczjcwjK#bIL9?{N<|91Ku=944tXZKlB`r(tnBiJKm#McqDbkm91cY_)@SIbyQJ=B7lv-$6rlbyiCER?u!rF7Rl%n}hJhtx2&*%zEvN;|E#m-y>jIY|1HknY|ai4C_bUvX#kWJm0*tkT8K|ZAl{S=ZxVzzX6>qLRu3sIyV=+aRXi9_Z|;g2(m2*Rc>Y{2F<xcI$ddo&uIr~nHVAxXe~<9tlS9SA_?^2<0uvT1q%#_92?~$YIMbxF1NuSmc_jU(%*_I6?lqvU916G4Cr%j!IT$bqWi+7Hdmc!5XGF~Z`V@rdb#EnL!T)H2>Z!3k)mA6e*#Rk?PdAJ#|u8_?Ij_zA(r`9LLwN6c__I!OG9L<;nYbSZp0P|1c|$4c%3{T8QQa&`Oe)=7?0Sh&ETli)YnLA&pMV|P$6{^j;qQU$4dCc?b?(qUq7*v*OfpTc!_?RF@5*K`$+1FPwY-Lc9bKO@8n64b5VIH@n*mW&sgY>Z+gX3f>IIRrMzO4&R*>R{mb>1bS!42M2S;;rN=NtDLaxH#paa~z%iXyI)Ya_sfl#5d7RaBlX%~7FV3YvAuV?G_I?4Hy5-5*_D&sAmwcMt(TXQP=_dN5Q({x!)n0f1T*WRswvF1^w!l0R%eO%%kcwOXuvT<tEl*@31j~jgOt=MSd!zxC2LVrtwRpu$z6z~l5tvLR_y)%i9`3Xn07E}<DSv=+-$K_U>>#4|TV2eP;gvgcDa|Err@4&j<RDDWIzG?>%V=yl4qs>+?bQ<AXW}{(j(rJ%m=LfeCkH`YGk}(;on?~>{lzo@nhT4ar?&mfR$Kz97ny<0Nck{VpLiIB*BnJqncWSLy>w^*3X~@zh3%B|VihbR0u4?1P8BHzf*wN~C0wrAp(hNqvxOrpr|Hgh>lnLZG%SP9hDr$tpKf;})PpU(gF~SrS88$wA%)^?CI9p|Kp(%>t=a=_+E3Nw#TV1U7h)QA^Hp82TH+Kw_g)TLA<XX%3Kec=<*q^vR@#rKo`q`We|&P2`9_9PN*WFIWL6Y&xu)*~xa>(Q+U)CLaG5hPAaf%C58#ft2)$<1@&)Q39)X`G`r~jRkl3)}`$@yV{;<k)$*TmEHj``$4%Uo}xMpFi`pcl;4Wr-wLbi5~7?ReWIG4oEGpD8h;2n5s4EHiFz<0>oo|HhakWKF;l!b-DJC9ovZFMsTMEtFFlIHCfad^i?-TA53Hp|yBHlDjC#DKutXTc+Npe?I#LKTD`GEU8d{uu#QcG-K)1$Hb)A)<_?DB<V7-Lxhbl<`}-ws{zL2n~&pR;3%Cuz24A!Aw?QnM(L+4@D={{Z*I#kh_?2ti;7|L4V&Leq0#|SA=xU`eRoi1$Vb9r@NoX&s+11#q&!2i!Z2;7&6~}-J~Np-Oj%fDDlqUTlLL$6dlc%e>VX_2*>Mb1!UMmvK1kTLknU%L-b+_P>1i*6jMigxYsJ)`K)9{{k{&O`%g<20eQ=H#J;PQ%UGr?cj?O_fRBB>K#UoCX8=0m0pMp1Ea=sXc1~LO-R$NhLp|irCJ0n+WArO~0X4jc2Xm18Ltp?JQY`|04eGb3cT7;P%YXGl`)%Ch+EpkLAb8afA^4M7?MjY}0W%^-Z=xElmsHsd_=WsSv_AHwP|R)|Ng9OvG6d8Q8}Qx@&W?gS^I_BI3IfceB_P2vJYak})FLp80O1u-hTv2%pUc_c6);Vbz!Sm@xNtho5gY&5q6-4ad~1EAX#kK0!w3O8H);XCofH$4>{3q;T{5PuNIAa@*b#R`(@a+f<{Ot)_#yCDC^R$xRy1Z5z-Kx4!hovYn<|q`DJ3a+C)6L@TmW4FU;q`uPEHjRlPEndw}Gm<hK#M0J!6$1|3X2XX-#Gp#Eb3CJ&m4u%!L+C-uc{i7^{mPhpW>RFHwKNGjkI+#3iH;i63myF&f<^+ue2JQ1CEh8UNKWhAMV;ju;)^id9AvOK?FHo#|JTF%G-KXkN~SOsR2@hVpoFYnDff{=%Pb7_y?CkNV062oottJFZBULg^xSi?q%vAsWuawV$I-^u_w3w2R9RRcZ3aP-vEl*}0Kq^q~|dMwPEQbq0>Gihs!-QW_=^ZX)A>6f!at^r>s#N)t&V5>+(ZeGJu9D^+QxMj^W~ltM{rc3#6t%}S_aZ`+qeWnymN9P0n9WsvHGj7(91YV7)?lGn7oq{_33ypISgC=_O33IGQO0W&}#NT^0FXs{>SA)$t(H8UoWDOVT&jJk!4c7@J!xRJ?Q_@$D|x=B<KKK!qmIf_s6T?-Q7YOcojL-W(NqO-ahdmD?K#&yw%v{FSUN}wgJQdti4qL>1Llen@fyY8~kM2ljSQN|$RkSQ6FKmrLxf`TL|NTCB&V=<?TdFF7z6}pL<tGx@UiFw=%iW*Iq7x&kFS1hZ6<NNj8MLVb-RGB{Ax1iY~Xrt9y&d-I;9&F+w-(4j)or5mILWAyzq|XI_jk_GRL_EF!R3mtRT-##FKpD5?Ye9r=Rlrx^wq?+ty_noAGsGje?mb*J|1HdQ9kfpf1OlYUBR>RMQE{%J78C&qhU?^I0xOc?o}JXl$QpNE)e&Ad?lIeCjE>fIezkt{1GH1&lSP{XHu@V0(ftfLDjw)@-}@c#Xbi%YMQo&)FIj*be=cNxJmuNYvPIs{U55LSF1XQ?b+wR}6UJt!Cg*qF5B@#XYT|y1O`xM%%tAw@(wS8p<sT?-xC#evO#me1C&9{xW~+rE9AO)G4$q=`oHD;2JH^g$$e~H7wCpuZ$B>WuQRtOTKdki~7B5YU@HN5At3+f-xt2NG{DUxO%ls+Jrpell{E8^i9|%xLj_rCu?CW|DSa!GC{Cdo|maf<S&HCwK*M>ABRsWSbuZx^(FBc`|QN3+ndo@b!&%x<)^CJz{A>=nMuA8Nnpc~s00=~56GUr!v3S#~(esnmJ2Sq_L+Cl#ykS<FHW&on=W#2k$<%Nz7Rq?s_n{MS-V6X(Vj?0N5>}p$gg*7C6JzLJU?@B@m#gapThV`hbS-m)lMAiY1<{hfRMyn27Nl<g3*#oMPxWYa_F%W{9N_|mUTC1X$Nk?oQ8=sdy5}}!kLi8?-rVSDyDoapqr)7j*twyWNwI*2qnlHu<Wj^3`?${5MUX21LlONugVA<uYZk%$Q=HlMtV*hNh_>|uhpDE8jaU;%|RmH$1LsqcRI*G54Lp%p0NM=@6>X?toTTHZ>Sfj($Nr!9}$LE^0AXjTZC=XSRcL7cwLp>6M*RA)VsHw~|tOZw$AbFxD&&IgmJTXyh?>)68DDv@)(hC4L&da4e^LgBe|8un6FCle?{aeQZz-=|SLq$v+1(L4>T>^^#RZ5V^@D7XpRmI>n>f2o4srvIg{#}!E1u_&c7R<93z4zx3Qo~VIJq9mXZ$n=`1r@GBo)Ea|cqATGO|8;9O4Mort#+#nq)CG&I}b(jz!~-IPTYH)ZND?hEr6Q6>y%0UR?lyrcHMU^fJ8=gxxY)N9#cT%njxLKK@`JZkc}}!N(<ThY22xq_i*ByP)=}GMV6rPMd3d$ghMb)*uV3!dzp`_xZJp(M@GdlnC`cI?Y+_5W@32+jAWc=vyOH+ewNuezAG3(^e-~+wYNr>aSD_Ip3pj!z-zD->~7ai#}I%^^tcJl{NK#Sm;tC8i8|K5%>uyyAVm?aw$uCZ;#&qk0Em8-ZvCD&&1*3VmyhSWL@XMo;!6u4yVp*ozWnZfh(UL^zVz5(4c}X-_gQ+(uY(P)2&vF;0?RJ9d30#XpUeb*E*U?j+5<6K@*_4`j<UqM!agdtNxqR$pG<lPCA`x2HU<J6Q22>yMMwaHVvWpKk)pN8sE7O5Ie%#FPVjTkyh>&S3Yy@ZVbxvBraz&L++z;rOFlL9nSb&Cq3BCy1iiN6fV>)?-rl5qb}p|*h9##SDKe}*Fv>>^<fpT&+~&k9CgFk8x*c>p0A>|NAn+JHbX{A37p&{Am|kKb)eYj2BBYe7qW&0L92R|((>(w{05t%w-LZeTcx)l(W$RPps~v8f$I4_(##DSdt0=`hf8@FjXDXkje0sxHx_M2Q5RDQ9rwF%%^e{ZKN}53ec-HwJA_9@0%afq)lDa?-TCNZ(2kjQ#V9`YTGKDaTg%H@SM`5!+fVY5blOAj2WPI(YQqmNE^B&mM8CyJabVA*})|mRl58he-YMb%Zvx1*?f2-fG&H1{$_qto1slE6Eb9U_Rc{-)j{{t=kIzRu!0kYH48Q(2#_LuOo#ONxqv$Y!^uW61+5Cg-@ci9_5eG+vI2G<}fnf4{<xB+0|$S|2nWaS$<ne7^vlAa1Xf|IDi#WhJvh2g>wgdtfH1VN6Y2=Q1wa)2}lV<>|{3KEA15fTv*kw8R5K?;(j&;fQbW*SaAQY=fIN1g`z)u3waY2t!kc$L-z6JyP>Ej3`&JQYuD!oN@>Ejxh_QynBaaFQ$cJ(4dR_s~H(LvP8}ZhUPsd&4oqv|zv&tSOznAK~P*J*S?qFFMM+bB^Tl4mzU4a5HWK5=!0;yM^ix#mc@ZV|=iOX@F-lOtIpB<Ac>hM8}HZP`I+F6(ZgB6S<e5?!nc@K|%7W5Bmckt^b+wJ?Cc!sAuo%O!pd^23Eake%Gs>b~yca<WT5z#wGQvtim#;9@XPD(R9jkqQOR7N8(~LX5SY{iYtiR(Y9=Y6rCX|pZhh}K`l4?t7m=PeEeRMtlKnD)RUT;Fuza^5VfHhQOMc7Bs9S8-9ul#7k%r#`n<hlzw_v1s{sokJq-kYZAdka%fc)8?v_kqJ6cQ}GfRctCT)b+>|q!j)c^iUNfFjsiX*pv*7t~CZera*Zw?M(HTxfRx)bX~@xB+wOMIz7EK3rfYq)0Q$gg<Py<E8oyDhizn%uxl(~-8H!B(=E(WtruObpQSBF&2kDHza$t7vXb5(1K#H1Zlgk(}AUHTj2Q!?z1uE)z-WJkCzJD#xe~WRUtPCT7Kf<v`Ro<#Q1}!YTx^t_dc;HNv@QPSkNH>cVB5lGD{T1m;^&yW&vSG9Zh9?fUs_ngR>-)9-HqBtGo*IMyO`bbFTF?8@6Kl`qmeT=w1OaK}@D4I)wk(m*5R<%}8gh;^jWSez{Q?1%#Cu*`tk8iw|DT?Jf<_1Ne4U~Z|@rzd41d1ZiuS<l)?z3_nr<u}=0HxrCKY<HjNGb%UH80GWxwG#n|n`azGNcX+nu=!Z?h2=V9dt}Tu#G%e{VujwaG{+8{3<3R0F!Z``ENSvGD=3K-B|M<c2C399tW(!}F;fvB*(@&MC6^~dL<Q|df%c{++WU9okq~&^|6B`g5fV-C*%T9dC}&-%rieZchRuY2G|;e+{TAzkylw6ajX7CPSV;<BJ85S2FBK*yQ<V{?KWU5V@}(v%YJUr9Z}NOtqioQA9@wAn7Xg6q&}|W9>@Q0o+ClXLCe<5f@=U`?kTx%FDDvR<_QHC@?wEOPpl{yLz3-HrxhyBU9w!YTK0_ukkJ@(+h1=j|K`5{hDo6wVR4~^LvF4&k+V%lhIL7-US5A4w%sLSA7CLJN@{k>19cV{{C*6kdZ2C#tgEuYin+GEQ;;^f!%@WR5mNQv|bRNnr%=h8gLRzRQ<{8nQj&Q_Qp+d9*0dvFVofrvbY9a0QY|7w^ry2w$>`(bJi7Fk=c^_&3y@EkFM$_;Zf5HrE2tqE)v2tY7OQ6^Xc1B&b7Mg{uH7xNOVq_&}Ul{NvtYj_Hb?7QwfQS=x@M|@<>Z^sCixTo9Z|bP&nj^@{v!jHRT`(8Hc3}G!WSD9I3g@68+<ljY38rZz!8Se%V96zwMKd=-<)5gsah;!ulU9y@)Ij^VhVh{=94>c9Slr%l0fUMoKMeltN^mRpk1g2qKH6|qq+Dn9of09g5rF6FAHZhV1N1C-4WYy#aCS5m4UEA(1@^ueM5U=l6p;F+#I(qiKXgl60<_UE1YUvf0_vq8DT8ARrzMc=&zaxXe-7baLVEkx#v6~o%bn5J7+FDi{>z}iYA+)M%I+rs2T2^%$5p%@*sXQ8-j{-3-lW6+%$><lwjI?Hv0otPYIl^X+%l~@x#M|;uyghfrPmFWu9n}!PtF}qqPV_=K_ITV<nwg~&#%{%;u1?<iWpfb#(q)g&f*CcQm<peoVZCDbIZoc^Vo|QC%(%;1%UxFf@p|jnKs8@OorrS_(Kz0WEx)s|Bay16O+7ig~9inpO{f`P#y!Q?SrpYAL0TQSbIpM|Gq3h-Z@J12zadFxudb?5x{KZ1!83)x9TTt3?uocx;L7D#KoK}La2s;h6LjD0dS)mx1zJe0zt(>VGuOf0AV*0L9$MQRGhT>Yq$DQ%4U8jr~Bj~IZus;^90xzXQSJzh|~>P{g29zv>5-HJdvikk`08@Nqeq}L4=VuQh$hkN}NkH=pXE@V3ubN3;&eOGtaG5&@(*~oh|C)MYNp4fms0i_?2W#cmSp;f+66TZHTBgGFH=U=2j#B7+`*714-nzWRq+Fl)(&R7%v2T0DJ&+0OzJ;l<PdtQ&XI94r<;qpPd_frl`G;iA1DkSCE>hsWLCMT2hltQ76+BMO7xIP2-q~BI;F}Qa7P)Qkem=rZ8Kk;!KmOWTojvtEF$fcedC%9Y;~r1<Y2e-f36E?0r@DxMv*oaw`Kh^DQ83K?Xtq;NLvEyb2IT7M?Ly@4f!n#W*1p28ca1PCkw#qSw<Xnwo6OG92xqi!M4{*x!sV>ChZLj+++sh({=V{mIAncx2kc@p!K($FXG^m!h{2KtClpW<sBsRO*64m032})`HPIq~)S@NK2WxFqbkt-6NtY?`YKKzkO=t3D;KPSO`@qgC|y)`IRoMrww3NXn6{s${*l+xs2mA?+RR#NPFAsS5tL<`U!Fvf1f?`$Ke}ZFNgWV|A2q5!(Iq}-+g#+2%~cO58eHH!RNZ4RPVsgGD!A7Y{83h`g+dayXW1-ux!74z2_Dee0$$EJ{^aa9O!)@4wp%hvGuB5O9xiWh4?uKpYy!$<3Q_H?~D%Lx`TGhdanFqNtAgN@4r!Pc|y-2*8bfaYz()hD?nm846T_Nc=bRRzic&}Z3kAa`?^ZX9v2!iL)Vq`<{rzsWxabkoxF?v_wT(iu4d3L-q+rD16-Z`0);22BO8lGl0uEf6EP4VAQQ)95^*RR$&lcl4?|({iEt1RBRUR6c#bIJh#?{+5{QV1CP^|J)i?RA`9&Fhu~m5RFb)W^qa4?r%RL7KPMyh8^AZkahRkc9J;Q`5XZuoO>6I>a%4G64FCVRCWVnKt4;)@*A4p`Jr{MPoFKQLL{uim0+2a`gcy0+{U_^6rAclB7hWF>eza-wnvI)EWA0WH}8X5bu5fz(X1m%L`5KX^VZs;_vSbI9_{PrrS+x8_HOVC8qRABWv)roB4<TnWj-=yJrzQDfd+a(K5L=W0p<P+{kDq-5IKVL*P*ad0yjn9*++qB12Zy1|g7}d0e^huK7Jh`2_axpN@h<SLikl^cwSSiQgDgttfphGgvMWjoH#pQ>UJdS%TyXDY<s$!vVSnB%|3PnQF5ncdQ3CoPCLYX$Y=2KQpg7lWxDO7*2Lkqm#!X@iUrHau$RpromGt8<gwEm5L-cO1^=LhJtswx3=gfRIP=>}f7((jrj5$ooVPKVE8xg0>kIH^MRIm!&+8a@$Z&D`pp1M=@bLnh)*?rKI+AWHXAh+r{>%Vdk?(jZ0}y30x=kYN2wl7Y_+$BQ#KhFKrgN^g|B3&N?TU2zRt2Gc9nF56iX`tXP#;p?<37oXmF;Xg;?wYX#qLxBpj(1!0`RZs_GLyrH~GP?<a=!uxG>X7m_;Q)X5W}Zf%giA|54AK|@l*Fp4R%PXlyddA4C5})Ufkv#3l9^<$L0Kpwpzy1_-E8DG&~7Kf`s@Yp@j>$Hna0x2jw4JP=3EmJ1eWSRZgrp<NaN8LSmk%X^12*m(Rm2gbB;aUGUe?GbOUu87hta?h>4UPjE7`%GCe4yLVT?d=Dvej1{g|+xHB(W*@RGlaTk*Mi=Vk4ENPD{ddGGE=E&xZlU~Rrf`%M&daf{zW@j!)44Tr~;DkV~XYBBI4g#u&FgxlD));M3QlZK;)c@ob)&#1KZ`b3qUAU5bYKGznEjcMz;q*g@BbwO^Eiz^|SDN?;K6UcV1Vo(q_fAVuvPQ?Q!pNtwWy$Qz(uG1ZaRN?cyRog&@OtV6*lekns(}w&jD+S2f*Z#Rh38paJpgkwcTqdFC4uuf#wzliA(IG-MvCWxoXUTCXakvs9VnvCcxmLvx0VY&KQ@V>G^*Wr)FYbnA`7G6Ov3)`2xv^$1YjtZ&*vwB>T(+g2nu=3fx0AXe4O=(WvHE_QfO6F8^MZP4SdG^a|Rwog}5KXAqvynkHD$>u_*6{CLbPu%>QEG<Ez$>;QFzC9B7=Zy&4MY`5K|f^+*fEh{|PHLsMdi&MHRoLIO`C#_1a~@SHqtBls8*q3UlCB~<pbXy-YwbE})0K$+YQ#_G8qq{^dPPO5Q*&JeSHA^aJS55BnQa8Fuu_LGy+I<gPr9$+-eNyi@m*<N87mF?8(JJ;ed*Gg){$eR2aB;+FK1Lg=XZp8pL^Jqvn-i;mqXGf|@?%N&Nk&}veOpclY#ijx^xd1RVgWsolj5!8lOIw=#PX_0vfUjK@@oDg_osi6`!S>+O%^AleLDz1#fQXP%ER<FjD2u!#RL;vKw_?adzb;rt{$x^AD;F40h`Hs(rrA34c9w=(N5Gtu(9Nd@2mV%^W~OE)l1@NGe^)b50|vy18em-_p!hzIINH?QMUxF>d<>D6w(T#0JUW^nt>a^_5c6snIUB;+8Hp$ZJz@M19UI8o#XxXM<*M4zo@%U|I-%74Ueh&d@NMaJMFvk#k6s7az!6)a)E7gXcjBmC_meBUqqT4M46~bw>1C2C#(w)|rp`jCP$eCoTlc|3Psf-_I&=R?m{VI&p@Zb^?x<4i-92Nkx_4n>QWyfTfe2%274E;DzD}Dc>3{Rz(!5#BN{@Q4AQ~nUuExw|GW5bwQ0lyv15r>j2>|o?#qsL=ov=NmqO)UUnhW~HMv9Q;s2xq3X*5|*1dkK2dasc!4teR4b+IHbs4Z0Xog(l^$q@Y`DM!amy24ul31~!l5lJanx1k-XX|zQY4hl=EO?6)0pz(NXw8>3|*Ej&J25p)h4yxQ<B0Cl@VRsetQ)DcPtEhO2Ntcv3eMzz@K8wnQ2dV6TjU1eo{O3Yj8IvqdnNKY<*O<~e`Ah^$4mVe*+>%-9dXK^=5DAyS`H$R0i_2h`HgK=2N=EjDJ%#_l0)AipZjhx<XHJLe4bTZUIlv`_Rm|A@qndM5c?ApCRhYr-xc|8rLdHc;L_#6ms*TI3Ilh7EW5AL66Fe#xJNsBEbtc+LC1Ch`HWYtca7}BEg<Y7g1J{2s2G0xh^SJ&qiXMh)>)n{hvz>(aYCLV=UeU-Z6`P$*7XH)IlhVDAV^1$Ij!&nbfi*7Wcg)`me=~$)P@Y&;vy0Tpb7=?iD`0kb%s*6Tdz2ILi$ydJv6TZ(-Pm`3eflPD)E8$uyQ;ThN-~Lq(LOpEf^5%XR3M6}4XF+H%HWTG=Lu1voF{kNqDNvbc4`SFPXRud`g(G&)PQ;Y%O{40z>AR`+xdLdyj6Ijm6Yt-Lo7>XOz4^X?cu2;dlW9ae*S}TRF_qE7{DAQE!b*^T-Q29A?wY`iBWq8ElPweOGYkd2iYMbK;C0+Xe5agTANBmMHkUGAUY<4y{{mJAmV}tvsM5HHQE8r>7Rt4ub7?wqr4kGYvTrH;e3<YMbn>PrWwhxMv~gVppqac%ce|p;;m=>k?h)$gp+^Vu|_P|{$E1C?OoZAw}a*Llb3;gIfm6PS}TT|Xom!c9T~@0zV?a{16Oxy%@poffg5_eKByhRn!5mp_1XMS(Cm;|?9fzx1zPWSVj}5~y{ZPAE*>H@_h9Fu3oqdWYZ&R4Cma;7ETLahsZ(d}s!=#}u_nbcvOT_=L=HY0{0WC+cVg-cQFGH(Jst1YvW}QlYZS`l2x0c7q}KevD|?(hRu)q7<T?X~<1MBH%0oAR>;A}md*Zti(v=5aVYD1T&uWq|QrpOUAnRU?m5lk_-`vT5xs^HlwOhwWBI`C<+_*1fwzn>%k4xGB@g8@?GZ_n7r^bz6)a<!55ypN#1qj4b(xY>H%xmEG47(h8S2PP{c}=R-Vgz}OUo5R*91oBtjvT16pViaeDQDLUHIi9Riz-|e=UcukI@#rTQRoux^~3iCnL<NA`bn?a>`$RpW1G@MMm50F-k7*PUQ9DjMaaUh7EMO-d(69?Mv{6Xj5b(N+LhqHbS~k7z~w=Yz2ykZcr}M_o23q6_-O{i6T!Kjb{-~{>>h4Y10LkkbE4=2e;RF*5rJ{7;*q2wO@@!7T#GC`zlqyRWPyIKtN1~%!4y)nIxkt%FjP|>TH$lQgLBW>!GuUIRRQZ1riv@T3&=js0D+8<cy!W3lj`&B!fmM$7&iHp452aev<T&lSd%eAbe$1I;6zQadEvDTvsB>o@?nQEeH@g(-OL{$Hm<Jzpwa9ZY#Co>uo%D!VJz3d!Gdg0-aSpTUE_!a;SWUpEDrEShM&h4zGk~H_#xf9T~$N{GT6t~j0ab%mNYC`&fZzToB66%w7w8IIso}62G#C^VY9I<zmDH~JL>-0n+7jr(I6IfW~+@lN##LK8#}HECeX$={)c0$3f0%UQG#cZg^$bw3oYl6WbSXD=FS!wqMs{vc=`DX<~6|^AMzp&=b-#lG=8i0rRg=MA-91+0UUO}yC<ukaSJ&1FGKP5C3kF3`HExEUQpQ)s3h5AnIhvo0BE*|f_yos@j(jEfX$yul*N3j?@NG*VT19@yA}UVglc8=obDz2HJ0Gr5_C#Gn*KyUy!6aW$x=!xvSr>)5FJVX^n<`bHS-&%jHykT!0gf*Sa@ER5n+WSN)S!((2)wW_t%H5c+U45ru_kuLMm$_e-6$PVTt7{o)gLovxG*d<j`EjTj{mP9qA{myeiynvmG{pQD|g2P-iY#cFMkN{YR#@rSl^J-!1KEEId8IyAOEoad(3!Y#T#7G<P-3^-Oes`oTZwV+z9s+3d11vOHrf78PeiTO4#nF986Yv2*upi)Zc=a)GgXAk5C9E;B>yZoZ&?l7u(XqpeqhgvK@mD8hV3zv6rfhiaY|s02Yv%`P+5Ny*lii|))i_?7_l6Bj)J|4_4H(vo-6$;)%3Z<`NG7bbJc`*(@pxTC5pJZnCZ_%2uJM72A6^N>jMu+gfTn>UD2nsE9Y*fbWheyfu<cH8HnD03DxZOEzX4U+_&fQV0nmb!6|%lczWY9k-vk$g(Sn}>Dy3239-x0iGgRI?FE=pO)HQzZ=Z^!OJS;jPMxS7@{c!PhOa%K9Z8R0jhr(gDi2=pHZ7igI#;H0Cpj{yB=*w#f~Clp4ZH)kG{#E@q(>5fPDYy+jhSRvCd8Tw%I+00IaC!vU%R7)ci@&b&Aclg;$apUylLE^ADDXmCiF$@Z7)D(bVWxWwF_Rma0x(Ey<k4G-$D`3?;Wcs*;z$PfOo9w-`^0pm&3ram4Q;HAyf<eiHc41L+FL-hB4AIo67=<3?2sSnBiJ>xn#*`bDPKE;X&c3!BDn3&i~72Qfto=Bxte6Cg>ZPl@1K?DQ@HYze_zYnU~8G&pOVzCL0OeJ%ZlolAYT`Dyygi<LE+hjMZhlfV<(73objbq?klh(C{lKfD&)rnA~Z^jj_2pwo-<k8Ylm~3p6Bxv_>8#UGD+yn1Ft1v-GE?FoM4<Jk`Dyq<z=0ZbLQHdlZM^w3n<B}<8L^V*(aV~gJwJm_NDp~~kq-P<d&6`)4dD-B7D*aW?jmzlD7($VwU_qj34u!}9RRW}gz)9&BV^a_k(wY<!@`SVy5Qg-CMTL*1?TXaJ`JhAxLGjVFHj#lz5r_q9lvMx(W#O#IX(ro>0WDOsI1D5qLWB#bauHS9U7Ux5Mbesyi3F9AM2Z@y3)M_I7CI74xSLQ6+9^O`0yM!f8NgweYMYc?$y$xXty@ha9^3;<!UhgNc(Bq@CJA(eI?Vyv3UY3x|K_G&iMqvdjD)0F8idp&iIivnL83uOrh*bAsm$w76;aSs4W5ps<R}aHi=`&AS53spgpxaH78+av3i8|qOoNBA`fN1b(IpZlwmVZ@-p0V_W}9pkG1<c9K3>er-tz9e<WzQyYo%^4YM&=$?D3r$Hoy8JdusMlUajgJu}-G&H<>dL=7{a}$7jwoQ8C*Udn(6nygY<hwpJ=cbt=Mmus@9;?k3j=SJ$)EBvb3I)@c%MqsciFArL51w;45+L`Txl6KP#a2w^z)ty@}n@Q&QssM^ic0ir>v1<hP+{aoG2>TESRG2WvpWr}?#HmdsR@1s83UEK@QyE0yF3^3F8=x%gng{rO}KUq`ZpL>RXZ{dKo7H+LBE4FrppGkS~{~xo(8kf*Ao&6+Bm6A_aemAdGnVbI13MemCVTOyoMVS@X{nfS0I0vJdEMu`voC6roe=CT+2SwV2V3xScmi8umR$TV%#>j1C@G-zahwjFwwvB$Km{NBgEA(ioT)r4NT)HYZ+sa&wtkP8FhMU+GN4*a@DH-?Onry_2BgYmqTrx3MhlrV0`!zKxNHaaF$Z1MC+Lc^JMh65POMsE<xYp7_0{L*%aU7LkLIb&vmLOr+I@Owz))I)?)soh1P%fi!mV3B((75nnt-mh})%66YN=YpOOm6D3RcLiZnAn-Pk|OJTUeGS4-k8tt=db!|cXj#F%wK%>XZz>xN*B{LJ!K~!W6JQN89^?XGi6JyQZy(9U8(HpfQcB<%@{v+QdQq7I#g|j|IF>1$rvK{N~Zm(yxyOkz1+;1DOMFm&f_m}>w~Y`eb)Bf_kYi9MaHfxKlK&AIq}N>I8ILAp18AJ?wHh3VT6B_@5%%(KejLP?9A=^Vg>`*v({(a?y$?*u0&k!m8sV=?y}~eDUnQ_KvXfEDMM%iVyzy9j;TyBrwIpQh+QXOFt?YNo(|FMyPBmoDz7eWUJYw%Ruf_VYcXfKa4E=AnV_V;%;)81`rh5j6rXLfUF~#tN9|?{mHU+`bC#OPFdk*ZXN!-#(l%RP^yPidOwG=`b(I}Z1>2O5hllp|J5$!}D>rdhB_}V##esC!)4CFIk)f||FCF<4)wTs1nPvoJtlW_m4nX04n0A?9y>_8e#+8aOU0Frishn*f<Vjp1k275S{69iKEXk;L>B?0M)Xzlxw?ypHH11MdTvWXD5TQvKK2t5K)F6}%WuYn<zIrwS-fAirD4(cNMj!}UA~+&pq`^#tOhbV(w=xQ3LPbS|lk2Y-RsOB2Zd9Mg%y`{@J1RmxlAkkIyp;Cds#KL}Reqv2ZZww`Hk_k?QFjn|fP;Wuz$h5Fj<`Tv1MW4l)q0wbh$4%mSr(dAawJW192N*5PnR<}_7F;xyF7c&his@vh0+X{OUoRy*G8v80pfg6I?utxix?vZNk;Yl2?7A^CguZmK9D0Sdor$wz5px$A_+jsKxru$5R#m-*lf*tuuw=i3ldJlPzGoMCqfgHMFNY~lzcP^1`-YnILJ^SKptpfMX3o&o%2z7K3&mcc~Z~PL{WlL!HC78t&rhbED7<tN!qJwRSl{zxe8vPLQ35dqWcO>lvD*(p+P8pD_}~20(^8zlA*++M6YZOZe_Mx%>kMlq<s$*9}m2@#?cxF>ZZ#`TvQtSL`dz=>VeYZI8O`dc<`iqpjBDX(THU|Do7LuiYS?w3J1bW8U}*9Noyu;lF=mSFGZM;#HbMi(35tx%*IButh)r|K$C40&qOjn$)Zsfj>ScR3kMH}gQQRNoI|N#yPEj95K5Pef?j^4CnM)!R&-XA0z#7u0FyA-I1pIKV}KAfCLZpN<di0j9102zhxF`R&COO32Sfoum5xTaI1Ua>$c9Gc5?w1ufC!V8Cg~Uil$xjnmYQO>0dxT4Pyiepl1&5>c|;`0K`7S;bRvt=ijCyN_$(T!pbmmY8UzLq49I{$1`rScN)q6@4=nBjsNmUkxkZ*@4u}OmS<Nkaq#-(g;_d;C1mSleDrMzWIgXvvzY!&g1@g3A|J)r8EtV9bVGQd-a`TD;F7|TZh`tTM;R6+TZ6SD>yR#BuRN&)HcAdcj2k))=NR>%OFL6Az6=MwUERk5x$r5UemOOjJ_6@`Xe(}IRpima>uzJwTk4<gRc}43~CBvPyH1{pubK$DIyJkC6d<Qb87n8f6;<jwck`a~|_yY+toMxYVNj6cbHKURT#14T7OSSy#4uF~i_tjQWtKVaE_Z~9_R#d4ez^-uliF2TID&r#PBLx<^Xg#2l*?@C>^(|`oaQN^9hC2E<oki}pGbE&G21c&@vf1jkA&zN~E81DRHW|3&!x?C>RrWi#NU|$4FZY?}tg{*$o^1bb3!?M5+G{4_zrhw6n-dZwbyKKH<RI#dCU=P$1IJ+(_WLE;y2Q;cs*>u4YgZ|CHCV$XN-@IjTZ$0@SyJ_B|Al69PQBs15gv5ys%U3~T{%X(bXB`lEe2OHRw8I!Eo!W6Bm~FN;8t7Wa{McgHWj}>6ZAt5;;Q(S{Y|dB6YP6npenao)sl>!_d@kC*2*1N*GO4wQiO=GC$M%PF9fvRt#w@iPh6O#VrGIx3i9GpqC)_vt+D6?+!Toz^+f(6m$H$CEbR>Pl0Y0U4uQM>HH>u#GDbmj`@Hr41=|O7Ykx;VMVzS;cGsLc6|HmR1Ds<oNr34*^fi*68-SCmaYmrH2vEY$RYB|FBDl~n09*w8!MS{knB_w-OgdCg8*ufuz83SSW|T`~&8{MOL<|ddh-xw(YuolcnGj=@n!4#|k`p0~niJS3g(a*WX4ee1LMo<OqB_q<X*RJ}_ELP2B2dYdu~c{oS932=7+kRauNCbIJ|iLS0n*`e%KF7vNjTs)5r$=UU;MAj=l-cJlUkNUWc6!&4h|pV(t#9dXuwhem1>|<<HeNDRa**PXst&RIWVit6(4QH#s=5XnR!`H_t*@W6^x2u^ldMxO)E$`sYJzEct^uy9o7cJpoWLk7S0Vo;OMYIE|<jS4{}t*WA`5*jO0VQwjrXrmL(*nuB`ww1S^9<;6P5r6xokIU3Q?tma%(fFCvU&wGeWCH0w1xjeaXhk7x&Y<@;ol{a!y!r+Cy=p7s<<;vf0AY<pQ^?z}+L>&3;SKiJDp95|$8v|8f8OdG=P<i493Fbpw~r6^e1rGL9|NoygJS!0p6;;=6thZf^G@=`nwnkNT{po_Q+h!J@V6p^AE@bx$3y1ar3j0?YI<WDXOCf<o2@~<2;E6wJ>oSltWG}~JneA#SkB)bbbj1nqThJq7q4Fe03?A)>5ha?pELHVf3Z0gP>q6DebDb0<dF!_pYnf#md3tq=@(q1n4sL*e8jQ2D&rUU+m3FgeG5%dX)*hv7+yrjMV!Tknl{eED|9)Joe7Lb+hGQZ^uNc7<Yt<AzXl#+tz2rq5L0N70$_H6zI83@__OrEuEzK+MDrKPwnbo#}VoEq*FW%uCYOd}>~W629bt=f%1&!@~-^V^W8*eP;_P;Jcn$XCi0_Xd;_3pfBwF9ZBP-pXJ3vQpMM0<m5wC?y2;d-ED@iZj{)Zl#mxUh>8!Sg|Rb0B=cU%5n)NpRWKs(CAIL7@6jZa}3*iX2vTmp$|isudVG!1Wja#?Kb9A^(aoUwruWkVhtNk%esb`*9dK3dBht`A3(N=X%v@DUAf-{tr^WVfM1BLj+hsyz{Ex%%h%NJstz4Corm?Tkh31QC|4;U8rC;rT6xt^PX?!V9m@f7NX_rsg`$cjDwe#auE~@wx&#~4K84Au@BIG#piTD2|5;?UFyVN*564!l05(eWDEjzYv0(`<Z?a_vTX(L&P`L^<)i-SM7yf&SAfVg#vS}g(;Z0jdh}q!j#S;RCKk&#VRF4!u#VRbYJ$m*&z<#0Rh%su*YBQKB%1=Ycwx>0Ne6}aFkMs_l-C;WN+EWs&XopV3pq#O;7*VeZ^D;6ma|^7aT48Ci&`;>X0h*3u<T6pz1A!E}CCd8U5X+(c6Y^6buHzvf^j+K9N7Fd*69I*P*^vJ#B)RcRDVUGhRw(Zm2So5zKtw#+#aEJ$7N*bfk9t9bZ)WT_a!u-9I$xGMKBAj#Aml6<%ns*}VS0CVL)iyVowvtIus=d>HI0VBWtO&{ur5R~Avp?-!M*WEbRWu`sM^d25uPEl!H(mU)>gVK2xlhYc{uapwfX&>qp}Z615ja8wDZveyoTux2Z3^Q3hO9G<d#RJ5CW9wprb|<;t9)EYHRR4E~fK?io$({QVBA?UlW&_VD}f~zxB$4*ON$C>3n&c2vjo36UEb)!$OR*Mw%&HVbh>jijhz`*7V}V2s1okRe{ycG#)E;Sj7S+wpIQ-W=9yr3!xdpLW;hs!}s>bKRkGX3vJ2l_yF8?Otfj+R;ys5wlL`dA#Bhn4U-2DWEBsO*^;ax)P&Hap9l#fVimzz%dR-Mu$zL8Vw)nWo9@$0?DZ^_mZlCxS1LxA)lefpF5O`rlBmFCgordZZQpE-d0%@J-hhddWqeBa0D!Wf{WZ-d{Z}nkj^ALOKX;;d6ddRamYa(rLAm^($A9geeimo%KTBf&w<x{K0ERF(82-SmpMI<H{COK`Gc8nBQ=9Uq);YgVx=wa7K`e$b4@DN%aIAtNOKeAQs-!3!#p*a<U(`LFM~@0Gg>N4oDE;&e%*|W~6jBuB(zFxYp~=M_U^^duE;a31=0_Qi%~+x@5WB_)GZ_FfF|9iueB4cBm*%Q;H^@eaONCL91r-gWWY3%s)_{V@*#b3McTJneBV6GUwuIPfo@~W3L4tP;f(?J1FjYu?mIM(Y9>=2Xj|1S&(b5c{twAcdF-VgUlTeUj4G}@fJ&ibN=o%B$ES|d&4k{we?x)!VX45_1!Z6>Wb$-*DANBOMw-)H)8^zm(N{?9?$LPDv3>33`tRkaC0SF1F(%W+xW3%{PkvA(#o7a?pCr?6)x{P|R`BfMy-GXxqaRB0)PZ;p;v{ll>{+L*;t6Ep6!osEEMkJxqb5xM|qAw^m59ujo-onQWwas&-XUU*qDU)*0LI;m1(uPN_gGBg{uY{0CrwkZAMQUx<lU)TqZvOup+8GzH&@)|<@7iwVJq@gQ*J9NQ_L7Pg1c?9>H?-)x1o$aXQsJuP{`f3SouMB_iNjzzZ+Ckq{RlRxkin}xtu0L`P@1crpEoguz&YTcy<7<c$G(I6k9lN~JJw>Pqg+{6I*U4Y?iWBJCR!`e!YYzv6HDZ=Q5ng}PM!!^7Ob)N+{e$|UKN`Jo;#H0>^PY_2;Vf+iA%c~YpuYhvv3Teiv;MwNCtjJkO9wuU+@Ff1!*93xbm4RN7lPUG-J0X%a3rCxh1=bH_h|G8k{B?JNba%!?AkXjol)Qw=-2Yk-qY^izC>?j^VinX8b<EkRd#=?yu}cxlTyH&KWmAp5aSLH5RI_AW-Sm9SR0TL#CW2n*m|FYoS__hf*#fI@YMb?WLO@Pt<dkwm<E*0c&J?b+4(~;rIV&1PVQ(7dp-C4ht~$rEbb6ga48HkPERWVxj{>D-;Ac6lYC7uWmE+1tj~4ImpAjH-mdRpL!^awo|MB&vKqNM+=h3E`WWSw>c>cM>~&$NY~hF7Q>0bj8vBKX>DE<gOc#vwCZae6VE~YSeAmskj*&&Izj!Dvw_%02FRm%1d~)K>I7;D3~*A80sQgCi47ow?Eik><v!@W7n3>gAwb>SJ><CEa6cHG);SzOI3ggBe0*=JGXEhmQa<k+*TB#3TqTV5P8%jJSlD?C$UQ(GQR`l*3IWMFL;;h`VZQ-3au0ncJ|D3w!G5uzTpr1urxT6^5Gv{-`J!M4NEZ9by2?whu**v7TdWJm)RLKtWCxozpya`I9qy5_bH$GJ$=i|77ZJmAc~Kf%*C28A-(SM!1KVx@#K0{+xI*a6C2L(F@H)Rd$083X|8vQN3cBp{=J|`AHG)3axUh_CVZ!GQEGfi_?DQkx^#KLSde-?c(14UjkT2`9je3E-=n(ct!4QQqkPf6E%eY$6CC&V~&`bDSU5!D_<h)fQRqlN|RKjNxAMD?@{=R+3nc1Y+*x;^LgL<M~_|4f~2SlrvJfhL<O<KcSTi?8e*ht<AEQmuS7>ltD`<6Kc?9EWk9Ep?08Y9BT3m!t+-z_dOGs1j>*O$9`Be)9a4p9MUz)8AWbpR?@)~1vu;ph4<?cykI+}H!zlz#pZpulxvfhKtD9>oR;i8&S7L8deSK{DH=sNJdcu>Y!q?0~s?SZtQpkao)wmPwkjmO#NebeZI2+Z>TY%G%r88u$|P|Fl5-XvX1u9Dij9ZxK{s#6xNyD#E8n=ip0`;vI8t+Q79hMR|n2@&o)Oz{l@BFFKZnK-V$F0dzoNQnw_hGFg`3lD;Sg!J{cE3kg(|?o_ryoPlm7mgCX$m&gjC3jWWG@_+csvjY=ZQGFHnp_DT7X{>w5N(1PT$PUfQb&NN&Ry)olIoY|1Q#umo<bc4+wqnq<FPv%>Tk=|h7_-@BTiY;c0t4cf&*S8Av!DrkT&4RoV?^2IVq({>`d=J^L-hzW)c^rD4RE4<fVw&v2r`u4q^jyG)6-605wjG<ozU{0uU%SN$^o~W`kEuHjsfPYu``pLqo*`!LM2?k6OU=@9cWy&N=s*KHQhy=q!u$8-hQ}If@j^dDoey@q*wGHjlMjr75xh8kDguvy#@k2t||<iZKPCS+~gColl8t(p?`smYAx!D6S6C{gm;x3&sOMMO_;Iasn{U>ncW62wX%yQIQ9kCPq|dfY!J`U*GF%(tBMGtrxZXGvk;S^FS)|^G7b=b3dGjK(tx@<JP${EL<<n7so`NabaCIj5+T$Jb4(HIE&EH-Okv{C6f`a2NV_^YHl);aou_KpzpeL=B05NV;rUnnkbMQzandooNnEKL#$Sgg%sjM+_U&V62T~$GM*Y^`K&<DnbyZwo&saZx?hxy{szNoJ^!C-WbREd*cnd(yY5-VFKv6v(tYiEO(tC_QaZ;=3Fmj0c+9o)1)hA!{izRgzGv~>_&4!Yq%Y|Z7o_#(X=q`F{0orY~l=$TzoCMEAnV1T8+#FA;aj;!ZqGgtfWiR{652@?NUJrv1=S|E@5e)a_cV4W{1IcQb)~TK$QS@f8wo@5HsV>@uK&k%(|6_2)gtLN-wNpXK3#5f^gIg+AcyCGHyq+~2$Ic^{+#ScAvvl@CTu5i;e|S`l3uL1n2BE0E@`<UWs)isyDJ?tEmyA}6tXaEqsE)v_e*RPnGn})WVhD8-j~`j*GL`W5igNoZ>xvrb;~)$Lrt^Tq15P|>C=|k0CiuRHGI(5A*Bp&Rkmu{z=%n-bCJT)Z)*XVVXA74e_n^X3BMs3p1jen7Ze}dA%`k>pyV8ZHuvWqFZQGOwJb*s^W>B-xOoe_>`2-vuLAjwVn=yp`U#Vu;%>%(KFuV7b`bK3|u?BzhQgB3SF`#NgJgJTedX6nEq%~}nDDOQgomb{5Wz%-=CeTaG|8~}KIKV36nNhu~uf|!{PjVz4rAR#%TH((O${d8Lj7)$S$I6D5Y4U{{N&KC$eKIOLh=%2&129AkkY!y8EDB~T%wmIqfJYgbnfSOU&8Z|YD$1^2d<!qLr{Pxi0nBz(lw^_I2o&rWe+&rV1qh@O(ZToPAocR8pSr0^xwpM7AYq}&MH~Cxn6DW;Wo%@SLU^HD$Cye6`xn2}>t@JffqlB=MzZ$amz5I>`rG)L5E}|u9@lXn`6f9cUym~fb9m+rOsaq)2@iYUUIUt!TDTY{Pu*{i>VvZeEbxXelSYtB{SVG;JMYQc_st77{c~57B~8DzEjlSiGt88gY}X5^GBrW&r*7UbTvkU4`<^W4;YYrSS&RO(4h~NYPDw{WChrRxuj}q?*umy2OiFdJ;q-m~5HS!cRQ&t`1(INf3<7ul*HokPBR6MDxS0%T-Sz4Z*g*w17FDF}N@Lo-$Q7?yadSRc;YcncJ50wX#0F3LN^PD+IX>l4faMgpWqQLjiJ1pACc*VGnt%X8LRtYXT%b!>zNQg+Cs4^2qR(szImfba2y{{*UVh=!e7&0DO5SioZD2GrF63zqQWvVohsOIDaG{VU=6G6-%9+m*eTq`26%QG8;I{NB!hv^6+XZFy{taOFvQRhz;`MN_9w_#8+*^!6luHEw<Q^pA^@@fGChOY!c4S8m0>k5WS4(EjeIAoDc?rUzutc&xcQ5pghh{a2?5tHxP3Km_rt&RpOkY#~U6mfQCSn;02aV(;Wpaq03)os;Vd7$=<$$mcd#Y6FvOZO*s7L!CKYLrfXp#bZ`X|;~tk?)pJNCjSeTlq(FzQQmgAt6=X0Nx&MRp2bf0y{&r`c&6iYul57i!@oKq2751F7QK*d$D>CBAn4YMEaaO}d&$Vk8+H%C`O#9<&+bhpL^NvPYE&Q~NvAAAmqu?t}=qY@&!GL8vIeJt$8Q<aGB4lLCQ!wEBs#W}L%-;!D6D`Igk9fWm9VRpD5YSw_|t$l9vRpv5{*ah$2@+W-_r=Ba`zR|0BGnhP=Tx?0g*{Oo4-+o)E5HXrVk>$zeZ&dsdQk!<V~+4GgB-^#*vkI2mrfo#dHW&ZqFLpj!-#@eN829*+sofD=ZwU_(!h3c9M1YII*QTo_X|4~=3`aWruz5s7km7zSTa%8kLhde*EKp+H~4S~fG6To*ls#FNx0Mpes_>K%)04HSb#E+~AmhI=N(M=|7#pdSELi|WcExzH1j%Vgfvi6)whQ*oD<nf8$mN+Ycp?)P^hzsX}wmI@gU6-tJEzsY=lN9(O&su-*MZmLLJ&v7PS+y0rT5DM5u5rRs!d?UQR5<ObBLFvjz;3%7fYB9`(;2(ituhMg1Z@(19Ro7|=6O6z<lVK&AxALsdEMMI4P1bZ_^!E-OSTB-mrMt<gQ3iZE__$C;Y|)XV$oVY<NoKs#u;czVy=}-u3v#yUmt2<R{t`Evg?D9{5lj?SDSwg<ksrY9XL5cO3PE*WYre-Ne~B+Ip`jQM(9DOef;yN05Xpq?6<TGROKoH6uZ#6lcohKmy)Y!PWl7MSmS|R+}GACBugD5N6GoJBiThTtX3^IGe1|HsCOPeMbc4$YN3*AY)W4gSv;6>{#x-&zGb;!RPWFivf*zl`CmY6Ibf{<ekC(r0r80yy`(=A|G}ElR5IuqXr0qZ{yqW~k3&o!_-0OjscQf@Ue3=Jwfkt3n&STQ^P|$pyZvJo3S@Yv{fmVzeOzTEJ0m29GXa?i@v|&ABBT5S_gKJWEUSaGvZtHB!k$oB7|`KET>8-?8nN;7fe1zbN(B;hQl~Oq$nx%#QHPh4{`b@t2xl?Ohf>iG^)`Z_J^CIA-2jZcnj1^4^UbyOhw@+aiFieZB&CaB@jH&4DGfK9%dB*5kRt|sfPWc-9N$MHSt~|>5Vb*t=|B|@8ssml=73n&d2;t3*C5}M>yRcRW~}Yj9$cm@Zfi^Q_gnCa2%g#i7d5pzNOQN}EbQQK#r&0b62c6+q;uMaqgu~@Dp_Vz&7@Oays*V=JJ0^T(Xtez5I>~_p2atPX4fdaQYDPMp}^wtsQo_^BiKt76sul}k7;n<o~Uq9hd>iZ-3Af_Sc(huJTQTJNZ>0^wvbg|GbcbKJ{s-3pRSnyc40sdkLwMNmT7s{fKs-JMX+{~LAOzYv{|(=*&0LKDteCYr)7_FJ`bBtQU@-w7E6~9Ef`r8OFF~Gqz{jA`T_z?o}Sh!ia7+T?7*O163J5dF2hX0CO<XjM6fyFA#jcZ$@7-eQV=;oCDk5tMvVn$D|R!l43Xe)BScY_3?YZP*s*LlMRp*(FXw`ER1>t!#*=X)q<2Bn@$-}##LRew^H5V+*E!IP6{c#Phmdg9N#m~GUEwGIncnZ}vLn2E9J@LsLaTzj7GKveKsS0(`NsG$MRIP0$5HtgP3cUCVPRN`=d}`?U>(L%+=KNo*n&QnewT^bB4`vPCKUmZ2E1+_G@UT@j2HC<fnz7bs!Uleg&r3P34QRbJ|!#y4%B>5g!s-c)Xi#1UOY+r94qo5J~G882Q6~}0Qd*&eLCTaB!m!Yr%#IN0G8<I;8a*-kvPceiz^tU$3%R4mT6}m?f#K^Ed8!4-Xx-S?e1=>B$A$Sg|iI>i~1xq?}0@rBPzH!q@WRQ_bZBL#_>xgLSIR2KeI@ldI+h`JJ)(2q%VwIy)a~0i{EdsF`g)#x6w_euP7TqQv>1qYB5k$yj*zT#UN#j<l`3@&MgiLX~#Ole}$(h^a5o9vw9VCFUYY6d~$-^n%hlidIhx3=R%W+Bl6BfG=iV!mV1Gl8H)91ZL>{{C(pY_Wh1P8$o0fyqPK3;q;CK%w3kMQMs~489fC-92B>MxWJN>p21>6&WH}G{uD|#XWo&sJ(MOS}EWR)6yl&>DC*d8{h~l{tm)^xgbkAG*5Od`*fWc3C>B*TgL6B(?fIvnrJqo^(a2h5KtDMgZKE>pf!dSehMRCzu`o*MEy_F7rYS&l1ShFn=E>T*%)A{y|OA{}xYeSGSVGU6sJkbC!GROICyp_QLkHZKRcw)4XJ@2HAXI=&&4NYtO*?{SUmO8j)qsfSL<H)&qfmFWPPD`Z7sD@j;B1hUN(2y#XKm@rCX2B4xnju`D*=TY}vtpwXE}-p5)k;RB&$)WWV)sD85qc#cH5Eb(=SCP4DqV|0N}~wSO+enIr-C$$#0+V6JqNjS(!z<&oFQNB@%VZ(Vnak`kLO3)g0cIxBi-GDyni~|!_p9@H^WEUrstk86CN=<{QvAAf@5L2CFR=JndEN<93cL(&i_{1jOr>5)}c_d=##|{5kOOI_MSqf<xi#}s7OV`Yb?Sv`0xf69Q(+#Z;26Uf!fLlxmBaec8lwcDevI4Uh_Zyb`Thz=Z_yuIj6!gb8v_eKXS_=wShi=y!Id&(Hw#v>d(0WZh68t!Hj>;?9ghmT2tE~r!}gA;7H```+j*8Kpz;T%ygWd6kzqG?*c^rL@Oa1g$9%|%&4m-UsW9Ga5r0vVPN>|vzrLC@rFayi8geny{5u_3iqi?;q8h$)IsL==}@9(R2zjg=XdQYzvF;hCqeWJWHm~`6>a;O`PLtEf-chS9dAIYGM)R<j8HS4i#V1_U8b0QKxTnI&ABd_Q(tMv(a$~uW8QkRIZLkTZxLZHy{Om&sE&slL1xs{vQnT(;CNohfw95;ifMuNr3N|)SPVa<i(a)id?Y9gBZ`ds+_A7ik!~h)8{fWt`c_F7Q{Z74mB~8drdxN9WDG!i&*EGo=ZczUl#LSJT!#AMUP*<8I$2lJ%an)<tDGV?UVKI2A{M4BG0MQ`nD`-F?q#p32zvIHpP$tI0fSguMU7@ti7AMe3|>g70-({!mAhrIfqX`(2iZe%<qRnHUDn~3#zC=ZHCRz^Rb(%0Y0b2PO4P*TEeMAO`<0&8zXZTUG@4LURYmn6rgS#v#kFo2qBMj0&U!D~Dj9%D#H<9w1T|oWTZ~=TLZ{OjOh9x~`@_;<^rJY}Ezti;OKo9*G3coMB}J8;kAqKPT9?#W9&0%EE?F~9)8k6|yoib}<QCv#vGEayUTK_CpHboK5z)M=lh}&=;MZ|~(X&wyacmb+1Ra$?`I;Tll2miggI27H>S0R+p!G&;-U6n%bVzODxfh_es-fLcJYiHSS62+AElxOG26|!vhls6NWx;_=^YiMtN*KXiL<SJK`N)jD{}T1k4c%WN0|eM9>XbF5A*!2l55@9z`*Yg%Y$IhYq)k5(s<Bt7l`TjX0i(MiN+kTLtCKI>Q~N}xy2b?c7IsSg#k2%_SiMulX|I|A8J&wPuWLnoj!1zWzk3Oag0y05M)YMLQz+?m9`<xSn))*!O$|Mf=WTOC&WBy<I6|oG$%#dr_5tjN@Fl3N((@bPFY=vE30~5}7E4l?8&tGC;gv%BK!h%xsX%-%NDwxctVX6c#W{I#pY)tOx9q9qOFIo=n2ls&X>=R*gKtc;1i08M8{%Z*6eO+8z0v4VVi0^+fHW17p+y<heeY83iH%V@3pI-3Fay9wgOouy|KN5rRczPRwWWR>NN2SAXwq8tqe`{iBIAKOb-}vfl0whdsB@!k2s)QCBltfKC=>EGJ1S>*y=Zh8R6lbaCQ01sCh9wtWAPKDCJX#ccr{FilZu=O@#W&q_{{38GN;<o^e5%lP%g)b(Tfi|QW!Q1rpMjX0N)EsN@!~-QFQcCKe{;UC;NhkP$yuKmZ+2TyIhv$HW{xs;B5ie6b@KF)@Ax!%_{o2Y|!j%dxZdQ=kg`Y2XXiU7Y{Q(Rcxff^aH+arj^s}1jwyQ$Kea-TgxAIe28%2&ID`PuYwtB+_K_m^;tET;3jrxqLAzX&TCB-Zr-lbT0Ao@hP};{jS0rTZJwYbt08l*ut0bu<N(n49D`<PedLC_EL_m+)FyfLr1bX;xSmXp<UGgE3SM><OEDSbC&)BxZ&2KbO#O`P4b3!#1LDBku2X(KHX&Ei=@C-Gbdj)BMBWB(SVI$u)By1g|4((vr??BuK5|xO`ti9Adi*L8P2c#$1;G^dQ!7dnthk1@Y$@faxecvCRcBu)uRZZ12_F6q{7&L&;7P=`hCwIR>eh#3cRe8b?9;zF8zwFA<#2Hd2)j_@NbC^RS5u5T)~DPDQR27b3Fn6EV8S;hzA#q`ghp}}6_}?uGw%&YOL!K$lq2<5j|<k{>T8b}1`S|zYUZb{Tnzz*%ZDwaa-GEA;`M&)bYq##1~comj@vA`VDhR%rqYr2^)D_Gd^|uti-8QH?MI(jCFPCFOs}Z@i+YnZJ(P=1@5RI-<`-fSQa-di!2&Z71&`R?%tbg(;}0vClGC|=%&-ZYRlk{R34EHXLg)!4_Re*JUw@kiJ?VtEr`V~#n<qy^j2Ou4$irx%rif>IIJ~9*(Xkksn4k~NY_((M6ngsD)OF@tJn>2A9SbWqQkkg~DRrPiH0>?$LZvMb`(6O)g8Xy?OB%DMq|&j_7W=`#l#9PmJYB=TQZ7vX_;nkN4=}V2Ux8}XhlF49z6QXa=NCv=RQ*y&5AQ9;PeB4W9rrYjGDPjiLLNHJ(<U_%E(DN5hLz+dQk3Dn<Dm@I#xXM|_<}VS8yON34_%94r+!NRp!Bqs<SRv{`?KI$Q(KC!v)|v%=V57jqV}Y-XE9iG=#_2-V)K+owI2-l@>RL`twnp!RM%igZN}{>>n`b$C0!KWENAOy*Qo(i0y0#)AI}zqobvMMiXRR>fr4_v<9#nFy8z?2*XtlDB1}shLron9Y}Ov9NNlbY{AYCy7yX<A<JVxTCmahu`kFd6*73Y7jn}wIJYyb|Qml@Pa#;F6voodLh#Se#H9CAbVb_~wks;FwPisnC0zpv<>#L;GR{zyE%-G;lzg>4d$ui}L2tAQVz0F0VAec`h?Dai6=y@q%bYX}6EqL@Hnwm^VoQ|5|Mo3G%aTzNMcEcAQ6wc>YlH63!{kOoFru)|(i!R>_X}<+Yv|`|Cf(5|v8&69Oa>kP+92lpkHCm))!3KdtSD05<%Bpn|vEW+h@#rOww7M|lTj)$)saQn^iQx|pzCiroRB<PX>$|;)<2ma+CYw5lM>*l59jyNY5UT?9h|pKHGvT;^&U{m1;pq7Ys8}`QP0`RpioKqM7?kF4cePed465Z-y_#y<A1DH-dAq9YgUK`dP{@-!w#w~!kR|t+!5>7@mmx{tO8v%40SgJf0GZ%k@yvG|`&gMwq}`M!L-46Rk&5qm2BeVp6}XlZ)xX&|y=WY&L_@z`VcK4^af~>&qoM!IhAKvMZ^_j&0euE~WtM~jn)I4W98E9|e#TVn;lz|-S8f`gW^RB>qkE>4%rQ;C2ScSUESpz6t+l{0YUxAgN2p*>mD?qyjmqvDfO5!Ojv=1&27de=iljy=UGe5*LHa@SX;J5LHk1}g9Ff<i{-p1<SOgOFBLx(T0u#Ya%9bsM0#~WE1|2#CtmA?X1FpsAwuSDo6lX6srJRHZnZQKz6D?^r<PQ7Lkmt)0W}K{J^r%M4VFJb+E-0}FaXhL_t0HnuQmws!pai#nOt3naQdkY=_xyL%--B~Md9N`5Pk>Gkgq+_2S197|23#V=uU5dyiN77cA?^e8o4~C#tB+QK1Ulb48QmHIZXA47+)RFVg9pA-QaCcnHz5F+<v<-c8EY~A8&Q(v4u-bA0L*4V@{U|p*Wg<L8IhT?*0*7CfrpZ5k?HRcg4HCNNg?rI|BdCd#5Czais(zpTZI%7g;?N_AQ7#tEnby=)a!=`B*k)R5sd<j7i}$$;R*a9T`oqXMC9;0is)J4%GVlF^eZXU2_&j|V~R037CfMP_!y$$EbMr3Yk@!nZMM;@lVR^v7~)5H)6ry!RWM~;^cWLcQLO!mGzd8weaU;rpEUa{d{dZ^L6=W^MQXthNLok_G|EIzv;v~!0tBN5AU>$racHJQ6ML=xiiW6QMx%#gs3<bV^(?nh*>YE`qaoKsRZhwZ4K`bRJJ)M!AFh{;j-CZdn?u(pp}ox_aZ{kxrq(5(k^==hbP(*5v~-QypfcIEHIyjdlqflc66Y>Kb%SVv_1sG9zSzW_wMtIsG~JiWB8Z@Z9j4uq-gykT_1n+%#<y59ixo?rj@$IbPy7%aXFn;{(#x*WmK@EV&F>!CKtg|XAkr7(2rw~*3m2J}jN!fbWO4fH4GmS`CwG;+CYtdMG%DLO9~F47axFrVv<jwcKmK&79K#wC;r2YFp$w?NI_+ACO60fA9QG^+FlyAiUjt8Wi$i}7qYYG-@o0J77<@Q%B9NYDkW@Dd&Y<ZS;jk_^Obq%+VAF?Ch-M-W;c-P+buUI<k6CW6kObiE4p$pqJ=u5lERhydTAE3qawIBbpr+QBRCW=cLMRi79_A6zQ~$5rfW53TRyx0buLz7QzNUeAh2h}57j{Kv*f;F^11Pq*QnBvma|hJ;XgGtJp(BXITRF&K+LE6_lwUACjCFc&5r$#9?f<l&v%pgQ?s8hG1#pxM73fNmz{*>J{iyT<ilNpH8Tz)7k{vj9KZR=<2Fv`~{*I)wz~A4Qb}krp@^`AV9TP@ER~ioVTL(hC)U{L?DrD&K&0S6k0UWX|As)_2q|hM9FCQZ$n92K>#ouS)6XCA0cL)ZiW8jCt?U-ji1n4v6kc}Pf;iU$J2esGTX$qFC$j(;=;^Q8i=vn=}e7gwX$Z}3I^Nk8a5Rrk&u_#USfj}Dm_^X7Vh@ylbm$}Nu^)#V_fGl6(E)ODgJXx|b(J2N_UaYqWLEiT!F5*ZmIqi<D?lX{HLnACqbeG@A5enyl?1!dkqnsfX#KC1!01QGN(`04kQ;Nj@E}0Z60oEPB6|`nu*e_$8Cl&{Z*C2r*f%|lKrq^$E3x<uq|2two*q3&8Wo`5>x_{vrk`RB4a4@HXvtgZ*@&hD2q`A2|2_nd9&AAE*XpukVWl?U}*g>`-?Z4BY1b8D|Exjk7v=X8O%;+c!s^C5F?+Qb`sE~K*@(8H7gs<w9V(jPangiPeEPjXEbCo4OR?Dn3Njjr(OBt$|c#^<8Svf1i0h8*={dSqk2`bc~i~U1ox3QILa%~`Yhz{IzEHo3bIl%yiFP}b0i5jO+XX(F;C@rK75l@tBBQziMXccG(+9;ui*DE4q1Ey0jkN|^COw@J|0Ow^+3fso)G17D@jJ7o*z*>yHwRp@$#nWz3V7tyxCW#KAwpOI4+zsCAO*%SdqsH{#910tfc>Qz(GH{hcCE)Wp>-q`HYdtu(eyo#pu`YR0AumrgJ2bS0&OLOwQ}dT95{fhd4wkrIWY>9WLFw7pjuA%4g%GTp9Br0bG(<#QhyND5Z(@=4&OSpF%Z^S~a`;EVwgAgd*aYAN_v5hco<!?YHw>fiuaOY{j^jDJ=1Df#X6XaRr&UPIYev>|3}U!Mo6n;!Oi(A_OI#&5s1Li%g-@0Xde&)IUGa=`qK9Mjav{M3oQZ+@-d;<hO5%j%C$L*`8J?i>li-_Qf+q|)D*cB;y|Hq95yjQ}+bA-K9(l(;al%M2go`v&c?LstO#(a(`oMK9OOj}LStG=Zf3sM+cS=zPzej@I3OWUrLqjvq+RO9$&_;)__YfG{_)}t}b^VBY0yae#EP1?HUP5KPV9!a7Ko1aA0STbVATn{UO9zG%Mb#T#P|7|?+cgcn(~H3q|Dr3khJDEnJLP7isbi&hbXtp9WM$A0XC9%Nrci(j53ch4f-2BoQ!`*RO>9C9>THI?Wnd#v*Le>mfz`;MJS!{%`fR+CaU6~~d@|E9qgtggDLyM!L^p~VpT*?81Q&qTY4C3KSd4Bk;_wb7MC7}Eh42`PNOB0hG_2UkK`rX;HKmTQRc(^NArY))?1*Rc0gHgVoXojD4B0>0y8b|j$vq}QU^|X~wmsXdP?ow&6FolEMIG|_W-e+p8100?qDy<CwUll-9dzc2%>W81Mu5pgBDEm*BQyL+gHbli@wL_=dZKYNr=Ym%3$#lGHg#VNyCI<#9K9y!QeE_?51umW3bt!i<{a{)PBvM8%4=I6z0jZRI(wq%4YZV`h3~jGc64Ur*foD@jE<#xMVjtoh`1E&FRw$8o~}dW0j~%4ola!2n1OC+gvG54W$xP5wRv4{u($;d8XVk-*tGUmKltoD_pij0L=C&#--SC8f;BRn++{XfCkybf&r1I=rSs*YJhW?%JRt?^JuqLB9*z#Z*a=X3Noomz<}~P8vA=W5A~~>%PH?u~uMt%Sm`lJvlSOQHdhX;&$397fsYO`8=w`PnKt{l2^4oAVG@+l1%P9hXb3$TX(%UwQ-_11o>^w{i!~`LsSePXQY(pJfVV%k`NLp%#;&w%hpVr&`j4b6|veYI{TNU^)Ruzvdj=8U6eg(T<U~Wr*@~+XUycD%w4T<a?`mwi&-^1B2GVqSA0O5>WofZMI8(Kp>G^Q<Etw3vKIc?Z&JU`8DWUnvMqyiPme$tTS;lY5msb)ZB;dVbHst>@_czUw1^s5i&N9Utn{fVt;{{hsf9LQNNd+%S7*B@bt(qXR^PuU6Qkp(}~VRw(ro_V;D{okrti{+||G-285fhAG^&9XII$zG?*g5WVSMe(`~i3+4aC;rGf$^hNK(f)$hARbI4r8+`p4w6aMviypIMuqiX9|l2PKw<~uuaTpHh*|j0RlQ79SON$6MoA*rEA6h$GJU6HIkR&uc53v~{4}4`?=pF&k>JQ-#kmNvC6A%Pp12<#<A1-~Rq98E_cU1r%0&RG?UmGOOr@-fr2vr(DuG^KE)?bB#L2H&&{96?8jiLh6!MVgx~!;zVF&pYT5|s!P1@z^jc1Y=TN>YdJZdvsJtdS-j5Lvg|Ih$&OjeLz)Bu55q~sSi7$c`vp}}zWI?17_k2MPKl?#h6bSz0LFp!mw8E2s=a5p_Brn4bolgu#iqo{^(U*nVQCnB4b<0cw$tT6N3SXeNT8m9U-N5^>hBXLnC+>p2TDj9j42?GEHB<6!L!0o34PQRZX7Togtvygwt%Hk(-CC}*@^gb43uMFt?A-K!g+M+USH9NTYoO1+eWdv_35_Y?-G1>qIve{tc&7fe}6D{qjJidSVK=BHgk*luL3PL@VRhPiSDtm$+-g!DAI7oUSQjV}zOPVHI;b`!VNQo%|*XJ*#1CRafxYw&5@GU~??P-pi9M}X(QIV<>qJTn)($fP?5za}-#A+l72M}%l$@@&~1Yn)?Cd0}oYa_dpt*AoiW7m0^&+Io?Hi7nzPw?w3zoUGu5^t00`E6R1arPVNNlY{lYS?O>H_GKLmRdCe(%?|o5`9Bi+HWnZjC0~egBQ?s4{VJN6IyMo90{0NYCZ@sC$}}I3htsJCJ&P{Aj}5?@Kzj|r=u+F7A!XX{UCP{l29vFJ{Ze$8_U3!`f6quvU1%(?BPiH0-<Pr-hdRpCNUF6t}Og||3`Te++g;7v?A+y^pr4tMG~{hu327sgo5{)X_8;|vET@7itC)KsE=F#>`qQXm@o&bM*B2SoPa(&(fK*XU(+12nqw{NJoK$81mrx}aUibAke7PMGN;wj<&0l0=j`)qG_fH&Ap?xw&=8S$vb}*>iXpUt+51(`$5w(<&K3`G3U{6izgy;}w`AC=Q0VxP#1o^WCWHl=JX`(sPOJ3JBH<e4Tnl}6N%$Ljpf-iKJS0Ku-8z=l{C=PuJV)9@foI6MxIPl*A8@;e;R2lwW$x<I#nH!q4}>=EppVW1(QtVknP@QV1P~@Cb7nr5)(n1U_KkyacrCyXdPs+ivQhoxQ}HE~_l%g8Q8aCDC*~u%cuZ@24&H=yz~?JOlgMSus9DKflANgcXIDsr-WJ!S_*bG`1!f${K6~j9=zE_yiD+>3!b%w{KZWBU!YhHjxXLF^vzVshZX$X}z8>ze%YSq}zdVN=t5-$<dMfaDG4|CGDEGns>NRjkSeL9;|AbiHV{P`@4GwzfEYT=qBG1RDeC_r2ZKPjU3qWjOwxl}&snJDZ!-YI=Y1n;1C1k1sq}&;y%%e-)nE{IfS&Bb2V4b0{kgmFp5@qV<D!MwIc16H-lMyjffl6H5!vY%L)F(h7YesDV3;+yZ0wEGrI0Ar>o3Eh0@h$l$CeS~M_?SA=K#k{TK3$jebYXq@@A1m+O*<ohQ<4;Xh7SQkfIwk=0(1go0wE4njY?6M09CY6TLm4$rafU#*gRSi%d4)cZFw{pi2%^4tsAYX)e^A*I(*qE*U`T>&qW^n8@fyA)>F3jT1d(Z&jb9N?CH@#uhFNJAC3>Bk_4z&w#mTQGSSASb{;ZBk&|4sG(yQgVQ9h^rTcI8p6|s;A3q1@gFatvnB7pj*zX>hS)<eDjI_n)!2Lb=-aUr~(K;L)X|vfx$@1PgN8^hQcJL;A==UT(ai`7k)L;I52fK`vQX*5PlMXH%uqQa?obfppSO+DK;ut0j(D1;|D4`XmRGJBv*earus18lSZXUp}s3?G11_=t4!Usb&xZq?kGC&~7Fp;^yOi)NT2;gu+Gfrrnk^&o2CXn*Jf8yYT@_hx$hW>EICy_`f{O}&qIb&s3CY?mDS+o<Jh%vB3v#6@oRuY#A3P>BeXz=1#Bra^JGMP*T1u#4qooZ1V2wryV)*(5VF)&2~7YO9STh*u=cwj>YvyKU*ZN|JDH42Bwsu<j3Q6%|9c35X(^V$BRugQ$1VPyXuMoIg<#+JqhQA}@;eO~eRbJ7deP&d69d{8y@Bjc&)C}n!ltgf$!C87c;iYTJcE{)n6L$S-7S?a13R7R#zG>VEPTw-;pwP>v<%LQggPG!{JL{#J+<U+N(Q9b$nSyWS?$XpcQ?Us6Dph&^-IoW)Yw84M))Cc2ldf?&gvrn5`79Yzy15NUAWyv^$fa2G1{W)WwZ1I8oL2bMSP4C|X!9Q))^l_>zBEHGjUUZhlc5PETEBrHkR*axZJz%jWA}|mF&bq<C6zk2-0%d_QJQx?usu&nbf^9s{<71d}&p%8)|2dyiXRyC}dW%m@3FCGJb=M6LbpIYh2c6TOQNH(kZ|Co?){Ip*G92xOWJKBB@;x{kJ~!i9>tpIr9tw(e9vK-D=<n?Ks1Q$#6Ku=v`=hD%28>2LQe_k3p*(EA7fv3^{RCnPciB98i%i?JO&J_EWP(&r{L%9sOS#AHHQ1jrEVJRT$F?TcQtM=p=xm^?!dm0c1{J$Dn&jD7NMs<CG`-<Mx^yZ5`UYUsmOK%K#%K(UCt{68qj9Z)XATD#3=*voj)jLcOz^HMv)dt!5D4Nz1A(LqkcPBXMxu~d$J@)P?7-zxCore}Wt-qzjAARDtDOq++#Am7Xm31fF)6b(vK7~LXDi~JO43xf-r%>2t>DeP2Z6CV9$uUYHgEp2wF6O%xeF83Wow9sQzcFmf<K!#<mh>8UhmfR0fGVBGEz0F<q#op9D6h6$luLyMhGdeQ8zZYPP-fq2cawLO6@Z_vDh`Tb-P;8hD~))p^|Jkv|5z_dx1DaR4IWCvj#gDBMKG|x>gd)Y=Kfa6vZOekR60o>e2D;G8J8vJ}EY*rQ%G63>rKdG8n1_QwuEi&@{`Lm@_$rv0h->3-Pf{;C7$noEYVrnK8!`RXq|J<`c!ZDaKHqz^Yz**R(8bakLhpsUL0{X{WWWXM?y%Riz78mBN{|Y%FeaQT?pNZJMTPEWHxl-72S2p=NeOQHVE@bJC|umgfD0I?|~sDmD|YAr}d*s;js!mq<ea90-@bxT^Mr9oMedRiSPP3GUu-brCM2w&Ws&Bv&_DhNYRDMAJl?6^a}jVh3g7@?cffGZA!FCK{aGIHxo8_OZ#A{M{y%Na&<OXRO30-@`~T91Rm1IGmZ3rtO%JI{5p=c7FCSGljk`6}A}P|C8-5DTTh45H@V^Wpfike(&`+I-^6MPQfW->xS;m)Sqimx`gpDKWEscbwqfOfWTw=FX?aeS#tA!{i3sbxKTcg&py39Hb>{2G}p5^_33}?eD=A(M`7S&m*q&XMTKEErRWzPlYe(6F-pGDZ}J1hVW{9#i0npO)fZyANOvvf`<Pt|?0iYE&7CfpzJ;<vji_}s0<kJg*VM*!WI_I^|3)dy^5^yVHc!|d7#N#H;<~&l)P)V?Vi0yis9OzzaGfl5n_3*M8!jSY=PZJFY@J}$!?C%i7q5#juq(n4R3vela_s3?aAm1Rb|D}r>ao<~2Uib-`a~uyod~`-L_q2PV3ciwG-qJ5jPc^s6zY79YR=@3p@#GBrmA;ku{|~;BU%h*4G)-kfd<}mp3|;L(ebcpiKq=Ks>Lz8Eejfb&&Sl+LgFO9L;k8JLK6nC;DQSH0tWyLfHVN5)JjXk?oy1gUC-X|Q7=`cRNNyH2@lLsgt%8}G0bK_G#7#09D)F8bSg@%(S=gEYSc%DUsjGZQ5_8(S0_w->V|{}e~K+YAc2Y80URw~KCJOn)pOC*s$rlE(9VejG#A!XjENi~swSdlIMW;=>aMf3;&L?;-z#Px>)s)-Mb_&`b*S0Avo`g=HG`~$N`V%H!+C#a7wY2{ue4`;3jIBA|L^GD*VkH|$Z%ggEvs0R$aX<q^~p1kWzNw^MtiW4S~}hBvwylrf6=FdQNriwi&ElZ!@?6uqWAePI@ulZIv#xa-%d)8T_cUAD2G}dE^Rj#=CDr>0^^(x`h3{#C8q#~1P7f8&V~%dLuT?Is&qmrU+JfB)*A7CAT~&ta2DlVn^;?nRZ)2BN+h5{%oe*|z*HBR0|=l1Ap(Sogd%a!E<}hVvMCP^9w2lSUijidgniP!>0FFlXtjYFS$~hkHm7xNTBy-_uxbDtM*zGIcRgKv?567kD1eW_PfCio3W0FQOjQbs<?!=PL;|&3U7P8wtFD3EUZU0}RH-_~Fj0XWy}6g}_dG@$ofCPu&ThW@6Z2}Z*^qUyfdCZ)=bOZwxfp78KfECr*;I!+wOS#rywhA&bsPxX!MJ}jLKtEP+OWZ$P{O6iCwbnqZGQ4lfxOLKzV_l%x!jQZ9jG=4KG#h;`J&5q_dcry*suBYlUA^c=g&R%;zhUUUYydQH%j4??hYUAZJ+PYFg~S1p}5EWZGTXZ9i2=#EAru#xMU(Hj8r!0zCM`~#(uvO$-}qq_Z5%c?QoYMf()XQR1h#g0zq>4n;t)^Ddqk*W7ABO#rF-$UMVFMIg#BY)=cxizxm?vo<_46gmm)SrF+`wb9SDvWqaK%fwH4)-mU$cXBd3byFEF3PCo3P%=6=0To3p9c^<vJH|lg!afS{b9wN8g*M6Tf=o3n)%&Z8G8Td0(zXqFG>u0y8RJ<FzoG!NOWyWF7dA+stw+TH-oD)Whq~*)WKXl;U#YiWVpEH6J2ec=W$(tG>T8WgOU8v;u7&@B)5daN?FaR7JC=!Vz5`j1k!z_~b^dZTUich4(I6WRxF(CwrB+3{-L;wb0Fu(u-0AcKSoha^x0n#|p+X;N4A0lCQOm{c{j$P0=^vE}1&ppcuIHChf{+Ji6=ejF8CHD6a8Wv#ajX^7I;se1@phLo49Vp~cxwAQ%ycP-;Nf~usA*<~t((~v%WLvKeh%mrD66wk+eAL5!m@)mTh%;3{(MTu<8tN2pMH>tqlWvJI8&VAT;^!?y!LAJ~*E7Ti8MX7okE38Hy1Kpw9omb_Ko@NaT6A!*&MUKVEnk=q_HpE&?(->qCVXF9IVgVGmmIEjFLQyK>fr<EdE71crWp$Ax&bO=XW|`EV>I%+&6ftoA7=v=Xa_j{C_PkLHOF<Tc!iHf(7__(b#{Qej8!PK<H9$o#%s%`w<|Je&tr3&ZFvFAZX+D-Q1S59OC+(jA?|&74~ekAz1T^+-Kx%+O<g<+PKYj2jIwgHRd|@)aG-v6v!#!yKKYL(IL33ORITB;eGYxgx&nrY>#v(Beq#6@*dMgu&LwiKW)MR+iQmug80g7|cz(fG&!_15c&`sf!&70+xk*}cj50@My|@6>{1#W#w%HWIZPi%kw^jmWak6AV8xWI)0lLLM0G3o%QHScO86WGv{8FpHdz=nF2wJa`hVAtL_T2$7kqCU=E1#aGarmmO;l<ZV!5IT!;ksNH1HgDs@PlXx;;`AGvg_jYX2P}7PjIBi)#5D0g1&6<-3h`N=hn9k8oEStatXeRlhJy8R%*^xve?d+7y2;?OX~ee_1T8~%F!#LAy;Rzc*xE%W>ywU#nBM@eN@aM)XDl1pi9}rKEDn#$9Z7DPnAX3&4nvYB@h_V0<D|6Cd9M?X$WwGb1I`7O}UxaA!F#DYZO*}`Z;zkK+_>}j-Ks&x7pgw^9n$G>JpA4C~>_yqZuLgDnKE#k0)$|+k_Ee-vROD(M(!*sk2QFLkrdWeR_bn4tXQ_Nf7@?$*+!R;wx%sl7~DVA2Pmk_QVmL<TSc7@*RcsRn3J_$rWQ9PI=}UxYr8~^Xe?WuQZx5A2(q>tGN38REbfks`b^{owA9H%YZVNknWS<#`-Ko0i5<w1mKLJLv&a!8DkB)>qF6%(gq{U##Nx-v3JJ)q<bQKa-kwdp~kVy=;^Z~WWp|j2-v6*2DIWq69!7!^dCx)yB#?Z&I*&Xc^2=ZhrTus7p|37!pI}gLJ=c1ff-0qEC136O<`eGh}d~dc+;l%T#2%Lq1DAA2pnvO5(8?Wn}LJm?Tzm8y6LdkJFz`tJerYN6~(6Q1rkLfF-D_nZ+JMg7#@9pJV4K_5{V;6hjTyjvX9_94qMzuqKlvyia#e{p+(@E8F`UR5z7_qI$iI1B#@_^d*f>O0`j$Iz&T#p#!E$qJt#s{@57!C2d0FXb_neWCgKo)-*oE#!@)!EpLwBam#~M&TN_X*G=-c8C$%7B!ba9bRV4kKGlCT4)zf6)<pd7n2~w5D>s(fw(You54RR@<6m~PVzG(rXRd#V1x-=^G>6VYUMSCbD`u9s%;xtZ8q19E`6vEE<Z1fF{>x*3w6txY;21PTU4x^AO!=4aP#En`TJ^;1iQlp|n`Z*DeehEmK&M#v`E>3TW9I^wwDvnGdrWIh!Xd?`h61Ky?G9J=pZl>|rbT0GZ@-Ux_RbdK43xW)GCe{!HnW+Y_3yANS@K)IFWLWP6;JBgO7wOiO<PL(d26r?;(O7_$z|@gzUih;E<S47-2DAD>pRDxaqrMk;eOk$1a^cQ#mvgw$OQ2=O7eup`TC!pwX8?bEjDKE+uaoF8T`Nbppsgn!SGh|etF7KwznGuxya^msS;2I+ok|?Ny95Z(t&X?nk%?l<S=Nxw!)}D6*Fpq0bre)=cYW4f@O_oKgTs4RqUr$h!a2~L-Sar8p6b?DkWQK^3t71z7tVErOQ>X#FB5HC&B9RtVvztc;F&cp5+c-2E4pLxycze}23`MXY`@K-9J2)gUm78|v9yNCTU;~c&y5JZ_uJ;=GZc`IL!zR+G`mzM`V*SvwMiMdNq8UqUFm2hzf+mp4&`1(WbD+m3gqx^Uw6pKKGSkodDGcSEY08>D;clW?D-coDbmjoMt^Do5uA$lx{~5ElNw4(7)fo;pzQc*)<+9+I{hVI2fb_FVcJi5x*TxTQEhzI`ji!yx+n5brYlKTEuvzEicR&-W)9Qa&Eh@TRwS%W9R$YzUJpFLL*~4PdGd-_MAd;I6_01-sc#s@0=*f#NRG}aa+Nna4P9tzeSy0x{Q9Ubx>Wvm<Qbx5b*)dV*F(PFZ>2Vy39_PsgFA4eDeSts#vlk`D5qwFpVFd|dO;R)cI+E9KP1untj7SO@33mt9S)ATB<Lwv(t&&dKeSe1oVbdBGxx@h8a$_c--Lgz`L%B1^Q=VnzswEKEPnzJ)|C%?884g56Hp^P@1S_}ErHEtrkL^UJ{bwm!2S0v@}+I^TjYh$MMM9|X>EEJvYcI5jKhU$e@9>mBBz96pd#kedvxPrmI4s*k6KxgHRKMXFHVPzh2h>0k**k_M-g(JN!MesbV~~vOCA@nQ*F$kUp2K6{7?sFfelaOF81`UKL#Z7v2qAyD23zZs@{coDUGOufIn{5;QKH@sNx&jWQ*%K2A<o<UE?$eZo%rGQTrKLmkBN;$^XukVk=4KIP3&7!uI(mcV<rCj*`?2kPKYfgMub~lC{aNEm8~dHrZ-*jOh&)^6fs|zL{W!e_QcSpj8F(ktbIb23+?(Wdw?-3CjvdRL~@OK7pd1Zxet4j{z}W9n}DaB&^I$+-YhDIJUa*SpZA_9`tu7q7I9dc<-eJ16S1~VU)1|PJelLaQfh^gbM)69=;D;7AJ(Qa7_hR<sN(&uIkrnRm#v|4p&GdP%gsyipjQ0xv9wptW(BW`giF@3!q4w;^>0u?Q{Z+J|;sCxemB}%jA1OPM7A)o-1MYxcWVJox&ThRWQ}^P+1^!z!M{Z^XuSNCO3^!E90rwa@+l-RU*P3QxC*KTT4EKW(svin%|L)-X}N@)AoC-hRBkYQ-PGX0$1rG;cGVp`h=0R!Y1wEPe+@Ayh#p{XB|p3{MBJU$(VWIV9B+yzS0!kvJuTIKrH{<0t++i?zwRw4W9VXiX58ak)65to76YRZeIy4EyjB3p1bQB%7=-8yk2)C$9G@y)C6ytQ)mS@mx?X4tpO*;A$|h6b*p?sDQ6^G5K~(Z{J-Erb8Dx1ztTa9*m5HQ%!y9xUzeLwa42&+^-!t(1=efhOmu0bK}N4lA>1RirY1w3w`X&)>BMRwyVywmpiyt>l;9}Ow4OTLNROW|5!!kj1vs*6jdMq-Uc6SvIYH`AtVWU}3PG2FDqss<$gq`YvJpd@6Oyf}@iuJCn<G&Ud|RdG8k>rsz;Dca-`q{?c>~TiV1uY~A9%vr5KYrZ2epjiEuvre)}c?%u&bBzTHxhm2e(V!=la_=7GnIgJLe<2QVbZMs<y*v0nEcy>zXJ0m>6C8xJPZ2a6G(=#81@(G_KGf>&yt4<U6()H3m#fcbdL<x~(ih;lnsZm2-xi5h<YN$#fd3@L?2&0Hk5-x?M606b%tbt4wbFvwJlfme)MNi2K5ZWFo%P|Ky6xE_Uyu4z60;2qR}l&H5-2?b~u>(sH%z>c{Q=cZIIKPCO=42Qj@n+R*J|Zz~wiU$VJmZ(uL5^#TV<so7&~WW@?Aha~NG2TRSLl_fVSQK*4tv4o#CfeXft$A^1~WQan8<VWKsJY-yfzva5(g=#rd0X3wpGCbTWbZBf@&eM@HNy=R2a8JWPRGYv-QmeRKMK7$bsi75I(^iv+#6Y}yAbdg?Ag8v|Dd4Glk`#Sn(BS4mxsrZDMS1})JDWk6>r6@chEn4PR6v`bU>=1KA{53<>k0#spYTGo?biZ4;knu4vxMI<!T!sG>W&5i9#@C0$Btnxz!hnm0%0~~EsDSlLE{djco70CE5%%0`ACLm2DfPt=2tt2LHiPwTL+H^ZK7M<RTdieIxh`L7$NRz)#xJlNULK>Bf{Ke(fWC6;ys*Rg+tcV!Icj#S>%Z*OE$Z#rv-kjTyGG@n3|voo*Yc3f5x;(R3>0;B$LHhdRIi(m^Z3Fq1c)s!p~k)`qNsnq>xPe4;C`laP0AiB7)mfa|)_Sa0{~Pm02dVdkCSBo|w))5Mb6UGJ&0Z2wRm0<O@ml7|XU3Z<Y_P>iv5<T-ON^RE@RgRjtTBcBJ$&1Qd~#6(J-Y<{VZwrG2af4!FpXnfU|?vND2#vW*@|+L9R_9{iA!Bpyn9xJ~FH08tDtoK0^O9@pc-mivi2hp;T<sDS<l46r~)o+0*Wa|uks!~+SQQn-?y9(RNa8{|X;@*VI9Pob6tZQr_CX8n{~0OBnT7s4yjdrcr$8UnLyNHD^)S{pidI4yORS_m{mOwZ@JMZD1fQCGjTx1}{Y<RuIiW_d=N?P64n7{BY}fw=YuEPH;!aI^Ye(^MN_{h|ryChf3K0`_fxppYx_PzZo7j4vWyT7Q3r*8uueV+jXUt}}E-c1;xhP{-saQW!cRYNGZ_g3_snv-*)@c!k~*Kfr#o?`dKCE9lDvUpa6qOLhDp6~vQc0S(POC8f0AJ-hl=2_5*?=1ncv`UQ%3;F&+e*1t*cmZNs$XvaF3t(7r8(G!0zq2v~2NU^DJXFEg_7}pY%P1Y;-Z5!%rNOhrZ=QmrcMZ&zs!|Q69lz=Y=PMp?EOi=rRqd<j$`2Q@ghDv=$Fe)gOTdX@g1u()m3I;T)LU0I;2FBjAV*yL7T!ym0GP>=CfdXFn%@?Ph!Q-seH99<^jOR*aUB;uN>39VQ(`2eh7?)F5rW*?I;biaT+mowq7zxx4PAk?Mvnlpa&zne|oUk2T+_I{DHM}Fnv;sbuAf2jNEzPa%@qr>}3c%kX0A!?4)yfuJaMy_aUi5-|hAoXV`7ASbt-A;f-^eQRh5Gz!@t!!B4NZ#Jjnl2s_;cZ`xcQRsK+bH9kClMruw%3XOjoR?MqqIIN1sQ^x`21}u55k258ya_H#fblE5wQ@Kd#B}Bo>lzf^K>J+ODS)OBLgWj{YNRp4Zxb;Smt5Q>Xd5$qOWQm1|Q_zmt_NY5Nw`e1U6lZiYFU(|_K*0xU(NNC;dXbx<Yk15~w>`)p9=h1cnRNToKto1zB(ELNR^F4rpJrIHK8kTX{SHRS6xx&*IVw^V>un_~f-tlXe80$4@<P6-fa^{$%^1AB%Elbp<5Ru>Qz?~a3g&8Ca4Sg3Lq;GRgX&n`qzIT7q6Nr9l?&nHFLBE}%g@HQh<ZT_F4`Y5&5hB_tNAk&6-jW3}>>@L~A8&t|ISb)0NV5p@4IaFgl8L%llw!HCLc_zb0&T_#6d)<$^m-hjRg8tpdw&tz;1NoFt`H`{`Jn2UaY5&fEOvR&4{_*&2x_!Q!iAU9^(fT<J$`9^GaREudNT16vF^Eb;$Cg(t!wD{p#2Y^z3T=O=3l??)ANcLc<t+J8jqz^50ISc~C6oMw(~0cGY7emH^<)0YR0(nWG*t9ig$XO?;$Tav^4FIT*Z_MD7X}Iej)EoBDmu~>=t6vW+ppXSq%FtPQ(-l|DY>Zk^1rWPmKLD9zK8J}ZeM<aSTd*T#26eTjNvjq=S)vS>=Q(=$mZ<>IXyBrjbD<RIDo%ACEPk@Y4U)=s@Bv?$7~F7^cG8I%7U?ahivl5>&<4s_df@|yA>+1q3c{xfQ6~L>ZS-MhuLkpjVyj0h*ZxO<<5x*O4vhy|KDz+V8}F(NAEWfz78c2r~d=MHD7BkXZE?@#Bqe@(--~K^cC|uCRz7E>;Wj{m@@Eu1c@gR&ly-)M3U8^!u9XTzY5ONbL7uQ`m3T2XcbGz%k|+iUR3z=WIeH2yVoFvQdsh2uGJOO7a`>+l3{Q$(x4(^hjiS~P4KB>OG=(W;r>b)Ho@!TXyB1g#3W5}Au$y9(JTG@*0ALtvlo<LHU)@&X1E6*sd`b`ZdNx&Px_A~+|1p3JW`@MBloCOnK(R%&v86V*vf}IfvJvEjtKHgOC>4~gacMtMv?<b1s2Of8pw6iGQb-s1dc|<NU5nzWz0^v!&!1z-sYMIv?CGos+qlY*4RNrW2USV+q8*|aZ1*}PGte_WNAD_^WEc3nk}&09!v(S4@GfXeOU2H&?9m&_(#hK{CEcWtn=gE=~QZ5Z76CzB2@)aB`C%9q0~S$qqZIv;Zya1*$Xy;c9S6-(j_-)XR>=`QFT?J*5}VH?dJniLx!5hxn0WE;f6DeOpJHm+fkS7dh~mIvX(?;#3lzw@U6;dPo;N$nk1I1yG({FpBcJOIW?6@Lp`~HSd2b^ZPkbyW5HbeZReM7(b<BEnB0F6kYF3=4Q8Qmt`+3bRhEOda)wZN0he_*DGYYFiDomyvO3?xJM?@(y<jwAzDCt!e!Y^KI%tWpQbgeG-fBK<vsdzQ+S)>?>3EyoU3iJfGHv(SU-~kn_^<xd)mQjpdV3Y3JXeNDy^n|SUpmq#Wo07MlIx4gg-Pe0DIKF=m7X$A%r@^O^boif3n1q#H(lz>cLHhByk_aQ*3k#cp?{!r?D8QguKN3Q3=Tmz3`KP^t&Z<E`EUc5wk_L6+C&kc+Th_}J<#sozFjwV9^~^U_-o*7LyzsaGFTxErihAH?N%Ph!^qaN2cD<m7PX1YCi0$)+4n%r7VCwC6`3lS(7eQ?HsUOtY`>wgA_HcdGc4cRZUm6f8Tu^<Mfv2WrsXKv!(c`?!F7Y|r?O%}d7_Qw3Yk6?6elx?jb!BtO|!?i63$5V#trSr*Oxs4WJY9+&8h|xWMD>Pn^#*T{hT`27r$p&4NV`s(_zcBBVgzkl|wzU@)wJM??l$`#7Np9Q`__NhH=)q+-pvGEKaL0hPfnYV08V2lG{4sM7n?+bnLg5`*d7oYXLKM+Q?d!xq1N8z#2Z-D(=OX)}n~Npp!fKsG*aBkcDzFS}k<t8r^~HeC6+ty-D+>38dqbVj|pt38qmy6Qn+(0*AeN^?+QRPAKTUtP>dfMhNpNa$gK_LFAIJpGPo`C9qH0`DiK9dlU>Mx{N{gI;ja!PU%P}r-YA=9J9nJM_02s|I0B$nj!u-<(f%vW6tAq@^I+@$0O8-wAG2JoWAwA@#V6NyD$B(9EFVVUP3Mv6#1@Y5+mIAY)MXN;jF@nPvW%(Z%RF7Dp^5%@k+As^Dx8)L$30hGv~q|L94x}RMslOc8tS1(E*D+woF;+L$V2}F0DQCqe~9d#gQek6yCEIwnZ1kXQXC@&H`Db6bwqjk!TqWC>=O2F<2WJy+*jxbON`<wA^mT)NvaV_2s4Ofb4_jpRUT8>WOn^dBI7dY#Gt7YIVSmYDQyBGIoz)Z@CnJK<jw;`CIlLV;DZar#@C^#5nY0j02sC9Z&}~q&qeYCS6K5RORcF+J$bl0w+NPxD$hZ;2}+<NU)muRBujZF>oBBSv7uX=k3()Wsy+q<GN&7=fgb2xa7ks#J^1C-`d~Y0Tn5Pqhf0s)vYmaLz&n{trR(=>M^5BEl<(dRRb$3)*ZdoLQ&^z35xwRrXsjY;cvMd&PvVX?D$`|fY=;QqZgr{>^m4498@2ABiMq$@tiqPs>_u7iVOx|i^@Z^{p1QTlLJF+W*)%fHZDfE?O6#c07%dl?Jx*4?S9yzsr-%xk&KMsO=}dy#>8;FLNla@UMgQ==9IwyN6BG>Sv(RssA8Bf|M!S$b2qFvoFyef7-#O)B+r$i(%)x<&cgZd*Z{I2B1)g=BU#e!;2;v7kB>Fgj}InVc7}X|RN)hyf6&x7aG&+m%vZt%p66*{rU;bL_|!Qh#c%v&pHrgOMLdkGuPR1^f-M(n<ka_i9~kja?STvErd&)gluU-41FPh6GFl%(NAT||ybtHsM_@mI+CCC{h;SghnghnU9YEy2Eimqare^$0myqh4KDEnqVMYWUHUMohkg!ER9kkoNz-#YC3)YIR;b$4~%LR1g3=;Q?FL><yc8S@WiQlJic8;6-fCUOYf5(JY{d%h3C|WxwA&)6ePP_9~89$a8KeCUN)aU9^)3WZk?IpgxUxI6D6-Qp|7i_povl5gJe(z>ow~^TuJ;Cb!k+m=8ONKuuD6St%sC^dP_8`+j{`~!El2B@9fmXokEmX;lTvDr&5@xS~o=wMypx1D+!oBh!CY9fG3p1REL2)`L@}EC1uo-Z*<6Tjc#9WG}BJVmUaeZg`CV=lt;dDXBn#gx6Q~Q=y)+MvJkIdj8EQM1OZMd#I{P8XaG*|eOmP_PuE!^LLn>ZVKW^)+A?6B5K-0<0Mu}8Ka8LgG<0MRJ=OVj0W!n&mkVXomJ%(~0k1J$<qBm3i}cBPJhD5pnkLvyjhL|h{2R`th#Tar6wOEDo8Ee`pi2^NZI(sscoS??53dC|}w7u~J=E^0TMUfbkCH56?bqn_zHIltsM&{im_6y&{c&OU8n_I|=dDk0Y{AzTZcix5@$tgxV=q>?(pm5oALA&|cwO5m6@IZw@~-K{nF%@M=mm)CnZr8@is0~shpjV+N$vs1!8ER*d*sKP2S$nTo@!$Q-(2S9+Fg4*kuWV*ms-Y*qNJ9SLGi?i_i3*!cmh1N0v*?5%1N)CJ~sM4<HyvnAuB*~_w-3xP=V#qx)^0AP5sB%sv8ss<9XT4w!ne7uI(hWw0(PqA6H+?^(*qIF~QmspPRQxG}i&Feq(aSI7<=NPSnlck^x!j}Oeo{o<?LMhi>QysPzK4;+u!m!|g0Z;IcoO~q6GkpoX+YzjJR-YDl!rJt3+7zNXGTfABwcg4X9s>7Ql;mJzquvSg8RPEJC3Q7zRaL3VXau?+%h$<!#b>!sIa8MH9qY3-)(`MomZ8PTJ8Z&v=70!76GM8w<-uXiMdY9VgR|WRsAjq%?PP9TdCruE`U5SJ6}%FQ53-d`a_;?R1J5ZFicJQln;iEeV#-{8=d^9uH<>$Hti@}0}HwM1K{Wo8&UuYOfqq!H~<d(ae??M{JiUy&KEZx(9j4J%^F<8A)nG8F?P0SY)$moqqP9^{vX&V(2Mcmmxbl+)u@dK`_u(2sjHTXFF;#Bt&3s*kCLhoe09#Mo`I>@rsdYG<LKB&C!U-!YKC5wRymiYb`qJ7TPi`m9eJVdBxurB@d;qDLUS*Od5&+1NH|Rkwqr*Xv8qg4C7eXSzk}nR^1Xx+l)EgL*;>W>mQ!55GH$N6C+7<Nyy1fF4iIpgwmp;k$G&duX|KSPK9NEVP#QQ~sczNy!w70FahTB8R{Ed`+i0Ws4EKfxL)oI@ZbAzS(BMpPF3|WG)Kw*<h#G;;IvFRJOegb}+ge14RX3Q{{@efgJ*JW7eB~~Ze#%6|8{6n;IEm*M*oVE3<T^98atc*tJrscV1seEK(+UX#HO94L2Y-G16C4;u5*6{%GBahEZqF&g&59%zj-~ifF>S2n8IJ#7TfLc&PAKjrmJ~cy4=ny67r|c%Y_LEiEm9Gl05_ze%0ZZVXBPWpE7d6JlzDUzh^=AbBr)_5W1w+l7%CRp3NAz`>j}!XkX(JzMdOn@<&T$%89$tdxxRuSXPj!YRn(3wvu0g=j;&L7*RTAZFI>b(!DuP^trDCxOmaA_i7rN%r~QEVL?y}-g;f}rn1SGo%RPxi9c7pkLzkT-<a7YS-bbo#auF&UV~vEYtRyNBsNgiHzBV}%%-=PMD#P<1Jz0{~KN!KseW@qvi({v<uAqwKs1vhfKl@IMVb76U2Xb7pA2}yFx3GxX?1#|`StL1CG0!$Ti&u<SBTHgE3N6dPJRYm`@vaA6teAq=WiirZ@WoY8-JcQH0n%Vs<)HKL1Bx<IsIT<tp+9it>!L4j1s0ILCyESX``mm!9eV49FNC+5!5~$>xHYFu?kij>e>8dvcBd~XA3awkC}yaEbH{(9&hC}I?B?oa@Rr7+JL}De=3QmWhUoEUwo5TVnX0cT2Xh1wZNLL$A&c(qOc-G1Ejj?vhEgOUJL{9uk0Klh{GmEz!m$EOLz&t^>B#Q(8!oRq0NAt>+c2{@nm;BvP(Ssq^IStOfU>5Ct_*UxjglW&;&bz@)ih8BmpsD4_oV^8V2r_-c=iqa5mOnUTgM7LmrKf)yI6R-1(dK7S!{t)b%yRD`|*YFRd5RpEdt=H#Pxjf?{IhxgI}}J^l2AzZIuA{QXaSGjNXUic{2~2mb{w|9)lD<KGq%@iRozB{LxeWi*Y=|z&yLE_KRhrhDkfRKv0AqMF}Ar#jQe#sNzyB;AqV{Ph2N}?iD0)p$0B6xZtO;Iz4&-kX`Kh3r4E3vwUBzyj7l*c=R1Y4i$J+Po*Re2_LqZe{#f{uo;%jATl)jETK%=I0odfi2%(cj1;R16UgK@JdGGpUV$^tw+|Lkujp+GTPm`8_{;LfmD%9yi<8}Z7OjMcBl4oLUyUh<*ZHlvK6wc}!<}_|xUz6uEKfF!GWr^0GPPR|VM+8fo_&t2n3G-FdToaVTMTTG<93V_N&~{c#!S!>ST6Ax;*EqYVUW>a7WE{;lmNAym#=g&6ExHdCjj9UD6W9OMSMOM(O!7R+p6hd3U4=k%@l-7i9hP|pMLQ>&`k7<yt2EOo)^=FeEFWTTk|1F`}`PO1{bmjxuIQmk`V2yYldF|U*hhSS<m1AA=fn{R`|;S6`T0>W*5Lj-yFmUVK(t|x;Mk!{dTP%E~Ly|N(5+it0Qg^Bb{pRbW4vKTwv)GjmyB|AA=W&%+$)gH{6Gq!(FsIjf^6ER!$D#C+|BRPl(N)1!UKyme)Si0UyAS6pLe(=FSE%nPekIV5j;e&`6T;ysmeE^};SHRxk!hCvxA#Yx=P~x*iKx&i(zoYA1JCw&f#X34|KFV%67!LoKIZZ7piKtCvqKcdV`Yi2<2IBr8j*upkgBE3TH<i!0ZmGISQ~@CG@=&xATZBUqXpB0YcgDJj7YI*G^>kb#eejuU|Xpp4*dD*ma*Usa;dZ?LwEnwXKRCzeLu-8_5!JjQ85#iE3qa$#w{H6bThB3-ZsD(Y976}vaZ^(zz0$G~B1hJ49#*+DY=WN?itozsCiOnDWeJL9Ma2H5!vt`4J!8YL)gqYN7*QT`X%T*Uzhhh|ofP+0qZlvtCmmZY}-$zO&M6{iaS;T<Q46!;&6ezHTP=M893@q(CNOY!%rcn)`{kWLpwaMv`V-H<f!*2=<@8pQu%L=PyE>`gPhJO@S)jA3F4t`uE!zc>Vpkt+J}i!>%iFk_Yjf=lPW<FVa@o#TjiQ^mZH3>(1X;J5<i?DC+YT;`Gxl5W00nC;!U=^qSvCeGV{SH0UX%&ow5D|32``&B_2xCqX!O@;uaNOvHlB`HT>(;N5#N8s_Z8t!8Wu8*5I*M&G3DICl<FYjTk6-KiS!Oi-ob3a!xA8#Mur>o_Z?NGcrI<EL~kut`tT#x4Wd}&}B%|`mYmmMS!bZ_V?TzZwv^kgby*$9EDG@m-c@119^yZ$uVG;Vi21a#?cq%gF|w(P%}d}rM)!OkJp`oAnBgM|$f$IQ>evoAST`8T3V(aEYztHXzCvmLmVwhPabr8);C=|{|VH2Zq{ed38vbzs51C+c&N7sNo9R$b+P_BxapyPHwbyq%~|TYMuI#s{oT5KSJ-V6)6V1}o1p1Qn9lqGDdfVk!VgCVKVRpltW1xI36U)T*G{K$>tl4WEcTPs(`&Im?s7NuXS53XJ&$|EcZn%5H4q4qnz8%69{4rB0Dm8Rr2ypLaVRi%WjYy~kTxvcZ|Xy~i<1Fjcr1fPXb&INzh=7V1%}Tm`*MJ%o*3!gKjK{DF<3gTtzHHfuPbvvXFB)-oquPG^%1g<9G@3oJj9`|UCE)6^0opdo;CNAK2dQQ6~QfdDMxzmO7T1^XFGoaCIFgVRgQ{OlQgw865AJwy7F(d0Jt401dN-(^W7HUs)1&$V4l2}yOB_AL!<Hr(5r=>1i9t!HTMA=e}vP~fYBArUvD&W8$T0KjIY4Zg=M<C6?vQZiK^*M=USXu5sSy^2IoNr4w9d;P;EE#2szC!|YdAsCArW1_?Ggu>2T?O=an2hJZ@nY;r6l;mKr3h2J2cBja`Y<9nw(v`s^(4pQgw!*nTOBH|sbHH6t`>OLfN`|7=@o^foVlW#wbrlAVSvmphf?{ZAA~Mp2hado0$c==H6go3U?QP(`RVEUc_f~kZf)dGC;q{^l84N`rEYS*TfB|=Po>k9D5zH=(7nGOg(4cOib?^Y|p`ODLL;<_jmQm$q+Z_!|V<r?2wncJXUjit{%0LC0+Yl2WUWQI*`sJX=vjg0weShdcIfm-g8UA#``5sJpgGe=701={6QWe0uhCODn+{5tw)A;`nM{9o}*CzlOlvFIY=i1C^2WA)e9-C6dHXC5p_<7N1cpcDSv1uSZEg@u6pw1<<4M1Cf6i(L|8IjWe7ZBYW9}GryZjq7ResdSQZ-HD5AyKHanT6F&^>1T@1UBP?S~0ZaKFY9tmnI9{%HG3|V(hxcS0)33tDKq?`M@UtXON$Yb?ivNP*jCnv=-5LoJM9uwLK)(8!{t}JqcZfsiH(-z?lVJ31aD4BnbS9rj=D(iLretSAJW7-oQfo1#$R*hLQX8(2hD$faOQ{uDD~tL3DCM284%^E^z2ao>TOEqlo~x3pBdw+v8*+G0mZysOon4kK7IAr~d|3CX)ul!sDcgk)9sX&YnCS|F-LY$8H9>B(=X<qUm5Dg<F)ygz7&2UE4}6)^wCL@V!CD-xrutdAP&D&$|Rt8`z}v!7XS16KQqCvtdA}L<oOn2`Gw2gGlX8DJ=k`KMT%{X{jCm9BwkTqbSp$NLAD|ek<4Jl{`Tlk%>HN28C93Z|UR&Dv2^Ej<tUOQ`a(UO%d>cC&v7J+zg(n<4RGe{HlDeQ4B}1mstXh=#?f;g!hJP?hCNUy;{yQY!N)HgFA#&KM0DfYUu&)*q~KK_ovBAlmfJ*3nalp=y)txtJ>?@<9Y5I>uB>R6&ju9COSCLu^#0>gF2~&0KkpdTx&D|PFJnMw~4-A6afQA2n+Ac+YU>mSfzZ24~ikY<RgkB*N*;!%%EU3|Fk@4RSp_yPtTOnRhOK<c-|SCD=xM-JClG=FHe#lWJk<{c#%%Us}a*@^8<jkWS{c~;+xy@{rRXcSdC6H=<)~Cjn?e4H{4SXW0kA*io9)cnz+wpc@<gj7~RNi93)~&f#TpU?J*=IPk<l22q#*M#WcG%NH7~g1(iAO;XzGWaHDA#Oqwtu0N!lcs>#+vt)Rk>kx_!*>TH(pLeB7%V_2`#pD}Rq10>#eEom(2e~!^ZX*FO|tV*D?YD^@jXPn^12I>nOuvNXkCLK~hSs?bJ2}H<;Ta*T^tab=_)a;3QPqLmi)pB`dlEF%1oszHpoM-_X&L!>&GoA6+Iy@BX_arH&QA}=c1f%PTr1KbOw1&cyIL)u(tsVLSgVqC#9XLq<Sbo{}(-GyjKg;RdN!*KaEvv~?-&hc33j*h)0$k^lsjv#cgjp-RKMydS#^u`oRLQm`w@mq61(6kdB7v&xlym+$wlVTwJi=}i2NV^|pIE!<w{ltQEP4W+ayTCeU%2C!_+a?6@5~5Oq2aE1sY^TzE5*XSvrLCmlU{R;YQ6UVw(GZZ^qwka&%v1-N23W}Y<E0H|1~d&sao+^RNq|Be<%7>Qn!Lg3Qf<a2TrMc!FQS{Z9Pjku@iWFmVXx5#-?|S|1!Yj2$K;2q8g0|C{4Dl!^Zja(nUp4yP5<T5&PV|Rc1#w<X4?fERCK-d=e(f4ZAmxJ#7eP_!_v;c1^~d2MwoV|J6;QCdE&D9)OLY1CPDVifi_MsC@{jgPS=;c-&?ID1=bA=<O&HC5>-SC0Ppnri@(Xb-*_SAp@Dp9@>6r3^EB++&mx}vC~>19{_;UE;S~!wH7lhYT=4i<{43&#Tc7OE?MSSjOd@*-i^<<;O}CnPE7Ys=Z2rt+}(9QY6aGS2=EAK1ft~K+>|L0t-5dyFXT_7qkkL``3kU;C-$+zov;CD5yddl$Aw`Ux#%S63W^Y_sT%6_in1zo+U5|0Av~n_-xPW{BBj3iaTJ@uH(;Eq2*Ymo(e{NBW6M~JDE$zI6K2leXirpiAH$QF5gLxgWjSbp>t_6r#t?#(A<X*L2Oy||SUiVKzPSC%hmdi6aGDzIaU-gk?p;I2<u2vn&~WL6?v7|)MOXf7;5!F6tr>_t?${Pt4sZZW+%x4U9`Ca*QJyD$h{ASvKc7`uYcNidANITGi*D+W+N;C7-pF290(7gSjmb<4aB0hPoGTR}G>BZsI+i5!m0~ULuIDY}l2t?sv~X-C&-Sy!5OX(>SYzo$bb&GJdvP!}KCV{+&Qlzg`q-OW81qYy<9mhI)Wn5`*g~R6O_83I1^dQlqkHPQm(Hb^<7D~jN*&w(Z8GrGI&;A;8o+tL!&>tnJq0a6#nZXKK8bI+e)h(AHac|&0zGqzy~-*q{+A}ff1yl_yrEwmW}eyZV!m=Mh0ugeCs(n{tOF9-C}eNzF)etm9!v2As}tE~xaI6d;vO_)#t1g3a!8aXF6PeBW6dk(abnu&48wi}{yqC&dQ^)Pn(efeg>i2i$u6C%Y*;wap=$BYYspr92a{kYiPT=?Y#gplWMGMoC~q~|e{nlLTFQ^`YnJ3usP7dr9nJY_-kmttzgW-FZ)e2r%KJeAGKiV(q$Y|@AqaaHx>tJBl<GPGbjAU3GR0q36A%K|-~Oi#qgMt4|EN$e(z+PYFb;gf0$-Gg%d3i#x;e9a(FK6&`VO1ke<rYwU6~FQ7*J?(=o#!wM1}10R%pbRz>7sd;Zbo1PamX$12$IzHd%`$k{*Y$yBG;Rj+__Bni=`hgxlB!*6{N)3ugI_>6eTW+u;G<$)X-D3bAMmQ&cCp!r+JltZ#NIl`XC|1jiRpl4*w3FC8aS^Dk#h^EZFRwJR*U*!at_YCEK~q)nAvKY%bNfH5J*gugsKOLo}aEyvFC7s^iD8%z$h8Y(kYO6x2F0%~-!I<gY5`A`snO!l+9wP#MJjc3yqTF4`Yz|zsL>gML&Ve+%eK`st`rr-v;3kO8E(961iYYvTG=|`sGB=(V{+24Xc00gxl#{8q0mmE6~rgKZQd^~Is(abg^T~S4=Mq#mF%G?*$947L0m06PB#Cre8aG$g*T;dlFL~V$@E6<^oxoVggCz+Qg*oPAg3N^%2qoRw40)hw&*p>-gb*o<}k?t|^=aL0|$~!HoN*p~+ylNinkPi2<at>J;Fl)aXeEAOZevs_C=js;bb}g015eKb$2tEm8S@pDTvWhbU57eoBBKUtRY|PV<ZZ(GJePcHMuoUb)!D}iWl@j6*(GsS;XdN>}Qu1W_Uk(90a6lM>X8paD1IA*j=-nIcFD@=hL^G*02^PWxPG-+|(TU>TP?UQWL2V#*oe`~T+fGEvgeB{QuAUxUCX@iKEtNaTys&4l?-#&2ma+AliU9dYJuU=AE!YKUiedyLuT2v7!RJn^&gXLkYB+>hAO;=Js+Ud3)N$Xd)zyPedfDb1e=mjBz1zB6ap#6I4Q-V5b~o*j_WL=pJE9ZmhQ0)zmciu+#fGw60w8X*XCt>CoPeku@um#&bHS1Ffum8c<qEL?5otr&gf_4Zl6e=-{SR{}&WmrZQHf$*fCg1RQyzw|cUH*@5(C<yyroYT2>-FU-!m!eLqR}1K=vCW=geWFpGxf1i18j%eF>H5T_?b2>tfR9+2FKhXQggWCmRI3VQz!|2$@fpP_GR!MgeS=ky#vI|HD0}Ch5`4C(|sXj9x|fmkL9^R8+AN2xOQPYhMboxcuWm0Mni!uY`kLEig%awRRLZOp`yw!fK>|Fb`7`w{x;)E@8-=uLwb*8H6l*Mj)}J)`!+wrJ~4}&_OLlr{$bL-jA^{tOK+7%4<qYdHd36nfwt`Hw_W%L(NgjG-gS|Bg*fE7%zE4lBU7pfk8j5@9Wo@o6(<7^sKTE1o{BOThR>Z%2b#-EuKdS1$^lQ?q*<Mo6~?sDZ-zYig`LC;G^N|95>{j@r<*vU#HQ^H-VFhmj(EW&H7jBVSuBVh3Xf~tw-?B9x|lZ)C7sIpMoy=QvLQRT`0Fussh9K#oQEAkWmC9V_blJw*EbVdg;{HC(>wN00rAxe98D90JD6EUr=$%BpybleMyXxoA$6wr)jyfl_1*(Z@$<7ilpWT5us-?w2+4zOw<<jqqbrV#+J$INMI&}sTksT2shFNCH2LMFD>jpQy-Yo|1r!=hs5*uhcKpZ(NNdb4uvMQm&-idjoNtP=ZB;sFv6%-s1A|3v2940|8_{+R5~~Ek11EUdasf=UEym~&zYT-N`IBT8)DN7k%0!5918Y9P$VvH!mpffG(c1^nTCtBRr2mcOJh)#*$dM2I0yaiIkxYs8jsf5+K1_`smH8E?w5(!O<JW4e~#6XYm5cX!~k4As6JG+N*GpR-p)rK2dg?A3D?!0VNC^b`7TknBvF+Bo~7sVTgzskHv!YR?Cadd%A1@hX!NIxF+p_Ng4t)HWNKRCHL$8l92i*CuF|F{nv}?bBkQQ@@n08c&l{3dg2bn?)U46R?QK<N@Odfn>jqLT)T5vD??}ke!<~j_!3GyeB;m9_SGMp#xX4uJ(5fEOf%)JoE8KqnF4b5MJL(?e!q@Evqg%kBwhQ1*5e*KN_uA(=n<q=%_Q*A@EM5aae<w;E)G+VwNFQ>L%E{>(pV-C41>aLzsL4kzteIGLNjfogH40xi!}xCe(TyUN%SvGxBI_$dNYRuW88SE&cNh|=O0Cd!vqU%HBdIPI_Fx;q1$BXb>TN+@N3k7*Oc8JH)zj#Qd@gOHe!`%DQ2CH?s!3NEFMh7Ux`mVLp^xF5Har1On!y$EfmzAxsQvpCR<%koNARZj3Fvm^>x6eF)#PFAZ#E@QRX`9r(C%3|^{YDW1BrpPTG{p^JRPhgK;^;JJPz8X+c?|yVcTAoGRLxQ;!<I6kCr5y|KO0FsRW_D)e3oSQzbeQJB|F@=Q(kW1LkaqgFFwrvXW)%Kq{ldpnnoJ-RGA~h;Yf5%=KKSUNYEF4if})j|Yu(l7)RxnLzQGhTr=>epa8+>O-2_yp5M~;aaeho`O$#C6l#b==HC_v1OEF_6iwFB=(**H^tg49#&dwmOtK{|F~hTX9wg_nI5x)atoLH7Jv@`8ti5FXDq%}xV8yELGgbc*;;0b%%MB(=t{O9LmaE)>toO^Dp@H`CtEIaQv~$#L&D1C{4@Vnq_Zxl=48J{@@F0gl+PD$xAZ_-BrG8kZBTp0fH$IaAOgR3hAdA0M%~>yD#&pdqp9rgJ@|fnnca*L`Z@$J%WE`eHLP!Chyy@yfd8St)M{R623L}uiRtx(-oFA=ze7?<KwwD|&kHL>Bc;j+bopECpkaC!2ayRTQ5L2^!{@(=Ms}?7@%3=ttCV7W2<sw+%ZN&BQt~aDg3IYCr-;TbY>$=0>Z%m5bQEqqZwAw5as0yxZ}IxftF*|ZSZhFZ926_yK+*A*3PTR^VGU$hbmFKj$EgEYqPoKYhK6Gx=XRLmShXvU21yZE5)xIEY#0q^1_L%i&oGL?+H>)^l3Zhp9!oVl5GuqDCY%^D4VLw}Vtb1T4*L7L$B>UNL~F&bL!Mm4?#;>%Itnc-x<Jqt`}`Hly;LKwVl5hGMdoqglAp5!*!D`q2kRHG?13jB#$vDk@SrJ9KER%&024vB8_g4|{TiwZ*>GIdnS72E&vXC4JPXkyuBL5YuZt5_d;s}1o7*10n<UhopWIm-V37f4)kg>MFRI^pEL~&D1i5uR%yARfkY;ZP7oWf}EQ06`N7QNQ5YVpdZEAM>qFHJWui=3JM~<8ll$=EnJxpKsSQf*ET@1h`RpGb|g?ujk&!}AYCRmWkl2Jm|xz%Y-1@3R+mV<2L`;4<DGy<)5kJCgGY8nq8AfMP8PMu_&bFP*Sg$22103t}pQ2~Y$&y!%2C_&N2uChh0jmCZlvuN1__Ya3^tHwSRmGsmSzo1vt!445ewC6+qG##u%FOkngxnphPSP&^=>(^_O0Qv7tvQ$YlK0d82s)k{#c7KP*bBswO6Ftr+uCt`|gS7x|Pr_{DLGVxS*tI2Wm+PS^uXU${C6^b~cLdA4igh55$-g<^j0_tByzFTq#>pZH0nyE<A-kgR0tQ%IzJGMpzs7m5So=-TXdO4YsS~1MO~-l*28@ZvsaOjIc`@KUA@>1sK1i6HK|T}=C10*2Nkc8^P^LwZ-RbJm5{xV}<M}QGd;M#|uGIp|vxVT!y~vKA3!pz?@t)^pjsX`k1tr7n?C&7Rhbap|0wNeO!9<06x<ypcb&oi(S7<~_WD%z<?ZkJB%GH1ZxUcg_)51}JVWTO>saRF#i_tBX<7=HK7m;uZ^E30_BsQOTd4E0<Eqjllhn@A^0)=rNY5dJE9;_Ei9=#`V#;Dx<NdL!X{3@0CK1*}dOT?EeEVUxrDAyc}S#Yq>X{kaRIwpU)0=jadh?(DtsqFE`ptJ`E1wzlS_8w8#9<;KMkV1PYGZ)a&k$B?QjAu|<3M$Ap_L}pR!4h24&V^E<`;_lqdT*TVu~r2n@6SoT4CsLys8{CZ19k>jiPxS98X>|S&9Uxi*fmA2zeiRJrOc+<k{?q614k4h+ph9@?~5HVR#3?xY+0DhVkMhZR~bu3+K(<vD}fK|Za>8Ew!J|7{BYbUl_lfpkgF?tz*w_jq?0Z8m+-ZT^aDe4WdmZx;ih!QqJg9J))7avFiU>AN{2T*Z*RETNNiAfw!3b61^DWWDu2W^@sYB)Cdgm-{2_H|Hdq}$!wqLlxX6_NA%oqbM$lsnuQk=Rd_aza)3^*ezTb&Aszc?R1yCWa{w+daVK{`Yb>pslgDW+?_%x4m1Vpl%8>0xXKgk<Z(9404j`i|a(L<d{llINX5BRQ2S!%n!t7yNLC8SM#fyr*L$&a&LpR9>*aM!M~2Gw(Tu^oHpGmlHNuN+{9%1b<GZrNrl>?GQo*r4o5w}kq&T=K-Xn56_;IZf|T(%GQsqqi8NBnuuUUh-x7N`3`L4%y3)?#Ohe{4ZfP4SDuP)#CjCU(E*8@`MW$aN9yF6Aa9ou-ra(l3sA&3jv(ZKs(czzTx%$eiI}g5e^+yt+JeHz|IC39G>Wq-+{S@g9-2R<PhPD?{rd;>qV>^51WvO4`Hzp898eGnSr#_KeA$YK4uIF7?z#+(NiI~orcOUcTmF5oIl+hdv2P04v0MJOj*zfmPv=oF!cg3_D8smOT%7bYB%E-ff>SsndK-Sg+`Tdz+}xWBk-uiYZWV6H1>O>x{?ZorU5E8frVbwF8X{%5|bqXd!vl$;(siSwI+FnK@3;vW`s7CRu|gc>BU5v#!X-W!S??YY0mhWQn-?b4o%V7RtaQ0+prG9NUuI6Or;$7yt~A8_uPSzgC(+sYlg?RljcyKt>w-kxNZuh33ZSEe1f!5kb-cYTWxx-Z(Ew&DXgRlv4wXM*bjy(jf;I;;i-GQ=Bmvhm6~Oq7@Y9-f*ynb4$6TMZ;)<n<bBkwj4Qk(=DwvC_vwdDR;Lg!Sm3Pz@L7Jf{D@r2z7$<gqJw?2{bPJf=Qk>kLG(-Z;3II$PGbd?Ds~wQ&^m#dlCaw1jgNmgD?-B(@ob=R=ZL6Y@+lUMyp4aT{?}hy=Oa;94cEv4I^@X?uo4jbfGgMev(;fzwi+GihvVX&P4bZ8)ptJUp0@<I8oYL8f&_dxtP<Jg1d4fvnAQ%VuS)8JN`UUwO!0V7`4E|raes1=0{##wW^TJ)iDIwlo_&CDw5|i-K?FgUI?cv!E8}{+nq)}w%MVJD#A@beXz!R&Kjp&G)t!}FL6LkRWg>2Go+WSQblV3f=hd^xz`iY%7y$rqmTwfN?^xdfuN<y9lgeHEyCalK;QwlHNu1DEmu-@;u}tu1ONEq)is18dKZ`vSUr_NxH)FZ>7^@E+*rw<`UayHQ)*k1@w<Hvj`IqN-z3$9^7LazoYm{Eiw;*#|N*AN;fQJU2Aw8*_S|OR`1U;|#hY~F(YQ!d)aH$e+dS@1>JM*_oYs3=!Ye}EqGH1&7HHhd}785piX=MdamTG(9mo5(_P<+?eL4_GgJG2yyE;1}W5w;{+srHCeB@@H>YY|ofJC!=K);Sf5qc#!^2a@DSqbruG>TC>ip1rY_;}*i>6oBFeB-|0%;moeT9x<Mx0b6EI0C!}r%_pl_BFWPFX8COZ3>Oc7!X2k@YZLD9J)+$}CHInSvadWLv>GC2{m+A|#uEgUYAIs{kV?EdI<CCa%1}ba+1H;sw($kA0th;!K$!Tibla%JqBJq{;YpBhZ=Dea^ESe%L55AFX>CJ}k})#w$|{dJyTDAdqC5JQ=R!r?%FI(BxQzr1qoYyHFlT3P)ric<GpOJS`=Yvos=s(UdF2!U--uWIV<{<ULS8{a()lb-6BaW;V(R9DcD=B#3p9GRmF-Aot%C_AOMBx4f<}{_eog~{B}_U<7YCGD&Rrd=#&Do(Y&5Cj4*kS|_nW#2M(XHmNF%+(k#V82knjRw9ko1!Z<N$~>k6B=aUU#8O}}q9FZGpL#wnh?6V9fQ7-L(kjPpcPO+BV-X9lWE7Btfs{agqD=})i6xCfng1Ummcg8T#LGr3-rpr|NQ!!dACRUeD9XodW1I`o0D`N}~gxy-NGaf2wD+^4lvY-N^syhLtSxng-1vmD#KL{6<c*{fL(doDl|-fVI;77YLDbXBg+)C10fjwN0T8li~y08RvbjaXG{t9(PMqA9;8<F9Edp#V?#Mha+EANuvY$xf`ISsSTm<z)yX4GlhRoiG=1!Naf$FaCHBl%H1MvA!}j`w-wo2~uo)K?a?q-NCn##jFgci%VJe+S_aZxutv$QJf953ItBL_K?0`J#{M3XPpHe!-{Y2MRDo$GiU|ZHHx2^?hHWPXWC}`oPX>G3tB|TC2Dme9;%~n`JO6v=9yx1aBNCcLlhRVRie+Ih9{iIRD|G=!k+h7l+mLZhKH`e%(pPJTh|+U%uv;C-}uZnRJWBBQp$stgj5>7@B^$)t|OaiLW9OSquAe9LLb5?L^R_f1q<sQhi(WBg)llhn@w*iw_TU06nvvYd-jxRD0`1f{x>gOB||FrB`$E__?x&TMv%P?Gb(SO1cMr|`e=1D<>gM7AcqY~+v3}xX^loH%3p>Kd6lMMjyVx4jkg;7_fW!*GGXhDn%l9EuzsOJhn5#dw`g!pApsX?5v%Qn3JFFSRGs~jYE2~K_9zKzGS}6Cm-R&IJU0?S+2L7!cjhym%7z0vd-G`}@9~{TH5GC|ua?mC?h$g#8F}wC)O&@%k(wpM#S!<uOsD(%9<qyk9qhPDKo|Lsogzs4m0?4|SR`0Zk(}P8Gi~>hsJRxlSan9*UE%`Dl5nX^7kW>$L0$HXKvH1hQUizGt!Xx~O8{__jaT4A$l62ekIZGFGqbZ751Wk+OXyqBxZ0=@G~6s3S2qcS)?HPi?b6D}L|M8EF}2(u9bav&`ZR2$%m!Vtj9j)6Y?v)5d$CVr(v`ZD_+`6Kg3>sd6<y&x;)XUun~r*L0_c{O*#yh3e2)OpheEfhpF@K)&%PAxndCNU687djlFTLv;j6wqRP#lQPMM{7;F=_Di`+O~kpseP;;HNIRp<-M)ojr9R2A6Q(=^tKB|vf2rOXTY<ZR%YR)D&1?D@6=%^~||IwvJ<uq)DxuF@FIhLJ4qX31D_i73Rq{MF4dMl{qEZT%n=w>Y%=U~HfzKl$=3nN`hTJAxn`gm!4jw@U>Jek?FL-Lu$U@1=q)3MG~%exZkA6A7Q15%&o>!njT^_kxE}N=rZ_#~7^-{Q=N9HX{ou^(Mhpj|BxZEp{-kt<NX0TsA`9;5uE>rr^|%uQ!W4yhR_T&U)-wLsU?x@0i5M)2P2`<s&i9e=iPo!(9tGT+w?n$QUKAmKth{ugy{wYDrRhtryQK1<M>E^@^1<+^}uj!2qP|*B<xw<GGJ+b)3@nEaP!+H)*8YL?2z~y|(}viVl7t1O!0#xP)y+RpwB}Suql{ccH^D&bogr-&fd$zX65?>Qz#!?Y|y7AY}|r0k8c^X{H!!!3b-A04AmzC~VOj6;_=AZxRgy+a0i3Z2h;MmZl(43ih=xC(+21UW_qtI|wcRLtVe8F)6^#o@*{B7>hoGn?JqnIZA7s6;P@afKnr4ZIJ)5&3tSF5u7YA6I>T(QsQwZ(>2kbC|<$pUNmD;fq5j(at<{V`zB`X@{z2b>f8)wu7$h_mWI%G0*RfeP`NhT0DuX}G{6#1wde>l>E(p3Z)$yg43;XM%Gh#;827dj=iU%M>7qHEW5-!=+blXeSO_7rWs$9D|KC}V!6-FVThl2qu1OgrL=Hz+L9HtfYVbebk&@_{>^o&HBc6*ro%z72!pQ?n)ON^G#p)76O1<^WdQfi5rsr-Ry@+vyP(0lf)wGf)%8((JIf69Xebp3n&-p*AhmQ2MD?yk%BGEF`mM_v)rfLl~@+)Njed`KBYOpS-`fAWC<|G;8H+t=uI#FS~6`L|BMB%ti)de$O5hvx;>4*lgmtP81rbohlueu=7*NE-QO_3vnpI{ET#;VEm1?PmrCX_oJt>Y{9p~PCTjF{@mT+;j^d;l!uV2ULK7tY>@bU+SuOiZ%YNd?0wsxg~5j=`5cekYE%8u1dx<xRcAdB7_$vtTWv{K>$L2^u_Y)3W`?Y#ruoE&IoogrDG8if6xa+e^*-wAY$2Og+ESD=L=fB(i3x=trqG(HH`VnuX;5tI~FBg6fBEqnU67K$ZtBT{8}~cz=FYN5~kKDLB()kfUzP6=2c!JPde@b<`UQVSK&gi7D10aa!a4lMV+9#IUluivoYFJ>FHX8_0#(#SqBl&&ZDFjm!@1akj10OgDDSHF?ToF5MciA*V_fvk=KrkO9p~I)yi><@Jd(Vkv|5^1&PewUyF|SGt7JvK_%^AtczQsD6BQTbnjh8_0cu@|Qw=g=oE#m!U#H1vSS+QkpIN$krd|<)&XK%KBj#8wu!==IzAO2vhYrL=GLdIyZ!VR>zbez?nzDVphSlNo{9zY;!~-y6Dg5xO&=p2uohQ86PcUo@|T&az;8;F=~8vYNQzgZ)U_CEH6)m)VnX6iUI)jyf>n@vOQ(i7Ymv4Tr#%YO&Rmgyx?>BHjeJ|V~+#NZp5v?J;Eb)tkpl8<cAgvFp_BLLK!jidfdj#0RPw*G-^xAg>plj*UyvqzHNjvf1++9SNgF_w~;gknaewwSKT(8IZd-%A`Nb^k4lMS#pcT>r0Tz9GVd6Q{_xGChQW}kV`KwC^D1qaZ>sWAwKQa}hAPBRU{3K%^cs4=Do$g|q>{dJXynvS-Z02F^oYZN(8KZerR_oaEb2=~d;=25spL^9bj_9CbSNI{)Im3nC%Hw7dp1};o=Za#VU8^pY&&u440myE1R)VSd=b*6B$Jc3tJc;o=K9423e`*!(cnp2yt-mU^1hNVrT@Fcj_gdY>f8FbU5IX&av5;<B4EH^tHmiDKJ&)UmuGy;Y{~KIbMz;p)P==5<J8V_yr?KW`{=RhO_XsYH7gh(UF~ap72d1sja9S_!X6I0TM1kFpRX&v>83zj()1B0W)QWA*wWgArOd1C&Vf>G!I#zZjx#}y!ea}y6(-{Wsp3`}75>O`#^8?4QosTk53PxnO1ju^Ex~dmhP6FTU)X+dbEgU1vg@Z-ge-h&CzJiCw=)uUmftCWZan?wG)a}`+_Uk(R11S^6ePGqw%bX+VBL86eDryq3+_W7*7WEZ4&3~AbmJf)dWh$<m^a(|uR3Mm@{yol0E+wH!X_Qi_KQEju#%O0+m16UH3>P|dQy^&EFEihUNw)5*`sNIQ&9IVrSx9RW%68BTgZQ4=_6A8;{zF#Z>EBqxyh~bI32*veT<hyMG6SxAaqvcJK5^1JpJf`;?T47CeBF!tq@Y{vkdJ$6wH(MO~>E2QuyTU!{>?5gt1CapQ?G;eui*%X~^M1-K=b9_Dy>3XJi^%U_|HqTRZAZNO!x`nNZ@FOXUep{s6?`SG)(lsNqVN<(47OI-o`h4l?whKNRYLP<4$Mu73NTA}K{AI2R7OI@A~P@EheO>!?^@)-wt4WqL;?xvpc?@Xlkkz7YB^<UG9m^3uyQSOIRp4VvaK!{1oVtJX|8pT*}BdocN){qMti?5$R!X#IoPoR$J*t<Vd*Z4r<TI~{(H2j8BI*QMuXki+o%`?2!7I^=bc0*0JYt`bd<7AV7AGM{dS^bb6Yp$mb4>s*_s<v}}kVE{5PuBb8_>^NeXjg6Ogi&gk-&GNNokYgh`f(k_QJ?{u9r#gQu?R_7J>_dTkm5Eeq{>dkn3hY;L_{7Irj`&!-45Fg&o?@YVRoV?;bHM1TITDGSE6*ZKvT=^E1R{h#VnmkVei4l%cvhNA#WZ52`;sP$8_zBMs?EE5?T2{}@0)chv`~?W5j%4bU+r!{a~Gt>v68}jxQG+182Me3u!0r17NAznK`Bx4WjplaFiQF?gD*=3p^{#YH6cfdFB6iRVNO3qIlihcjhJLD5Pde$V$H`^UA$mkpuF$S2=y~J*l$x(euh9NPN?fV!*rD_A}?by(g{SxU?T_RB<oEc`8M!cTw&m^($<JZ*On0tmwPQ_PLqn6{hnzNss#S?SbV<U2D_;z(H;7e8*T<;k8vxRc?a7NHim}%FtX>fn6j}f_^LI2pk_c^A+>}_Nft*?gj8e1Q+Y0~m3ATdAg$ZLLfVh@R|WG12dE|bg*#hh^Kos9@M*|mPOt)*$0*@r&{*2+gUSM)If`nt>wCGlwq;sN0bHK&<r7m#3pLAmZs#gvx@l9$cQsqEYe!K_Sb&vM7>Ek_cnz}Ll#LsLeJmipNKd%hcJ@rCgMZoaxh50}nGM%;Wfw2ozevRKRR?BIKP<ORub;4M<toK2v+@ySE?pmmoN)zO8f$sp9mIsXDiP#?mzY;QVtPKgt(k+}WokyXI|N6p%$M?e9v;TPt+G-%i4()1VZYmgL$mW4dN{X+zEjCBVx^yDrMJu+*(jc?bA2hfELHs?VoIOS)Z?F(qt`Lc(suHH!LWaUziRKLs*pbE*8O|J=;zfmK)leU&eDj3@$AiR8~3c&XXOwG%g-uBbuYucX=!jV@?d&M`T>{=LF>{ffMI>Ggwy$pG+R)FIFBrJc02<H&}PJvGdVHz>O2}7BB(^T3@O<(B1A0fYrl?lYltw~Fn{DKR>6khENao9RwMhisuo~fVB-AG8N-2qdEbU4O!J{UFaFBI;b_`~>Q|rKP%!7MDu$YuvP(4R2N8H2kc>L1Ex9*XLs?b|C^>aUsZc>Me5)UoW77?U7URg=i&a?(3RZAsMZz>xJSIuB&!<)w`S6B!2uYtHw#uD}A)u4*(?($;4GWG)q>M0MQlWfe+*FdJs#`o>&)boL!v>Vw1Dpry6SgMlUN%@SPV7etxawJvf`Gmsl9KeK7G_FM8+@xcXR~pYfH^E9?zV<TT6<2$$cn?>@NNfLfdI(?M5MI+=<tamhW*mCwIyQ#!&9;3)xOV1mc;w48c-l?oI!{!#$>o@N}Aow;IB1x7dIab_QT{18jydbo*eFCnUg3ev&UX+2%|q6cghL7;_79_Rl?!1`1T;SbXps5d?UU$y+A*(V$oyi0yJFtAgiQ}0GM%j4&V7nAmP8)&iapQJ;>Jy(O0ch;MtI{YGq1P8U{?3NAIM^pQk8_j@hO_FE9Y5I-nlumC~ov@Z)8<p<d&_Fssl3axZ>>QVesmhCW&hPkh6pxuxc4q*BbmkZ4+{;-9Vx=yBzP=EEC95&n^`&4USgUC1J|PGbl36!hQ$ison~IWUPRIglg_3=9mwfV>yBSzW`&@WCF`-hK8)7u6TdX|aE>)>;F=0LjeE%#{6?NJ4h-pc@SGQaMEeOafm5k*?26yKFbw+>$!4#_0I%T4GkW5F#;e<5|)iIIxZm<|ZTv7<~-r=y)bTAc(kLuAR8;>Ixz)xG;K0$1<0%iQchPlM&IxM>W`mfmdEg!8WZ%TB|tQ@R~QgTeO&8qY9I*EmezSZ5%S8QWeq6#B9js>&e))l|psv^3<t%R36MCN;IC$Dqd(&fz>q{a*;_?U2JRoP_(@>{mf~gkQz`!1eJmUVoD8$8tgQfg~Y(Xz|e=#Qw&b7uJY|vCjGVQOjO>ChsOUXAYd7?0Sp$Nhr$Ag3k6_71Pl&*h@_Mu!GT$u5GJGA&|$+zq}NQNCvo|><^n%h^1?h|W{tBvP#uc}CvqN6%4p6bvOJQ7NaJKIbTTNknec$Pcq9zZqd`LfPXu=Hkzt8|1r`t=A5upK@-l}B5g0rQV1R)6DwPKrG}HkMAeT$R-X}2t!NMFZ3ruKWJRcbk2M(5&awBH5@NVTh9U|tzgT|xL0kL@@s@K3H0*#EtPY0DEmj)l4*L&!Te%kKpr<cEow@}@eJ>N=PzW#ach-)48UoS5G<J0up^<S-P&WD@+?7mVl6E9iay_YuQ-{E(<FU-ef&s)3v7yI+MGp=33T<la`epkoNU)sMqQ4@O|DnGBb)x}JAy#93eU&m~2zV_6``b%A#PZJ$E4_E)<T}FIgOvJyu%jCyP*LLRAmFnq-jCkmZ%!+H9^H_H+uHRhA@42!a4HtT%?_TQnKdWPQGA8%wCF{SkCpNMtUcT7T@z`?7?^%cSWw@XxSLNN2<Ld8ajCaVqqxg6zUF~l80S1ziUQq1V$cfz-qI7nC=bBDP7ki^beUWc58_)8()3b2P8*lZR1=I?=Dbx`qdcBCxHNE5a)2v>M2jN&U?d^b$ODVuCM&`siK!dpkV#bc~VswR<mxXM5r`ncMuIeTtd-7}?`}}o=V^cy09}5<iAt{x~B;j4soA7wSwaKZJZNHV>W~#QwRLi~{x02nQ2vH)`>r@vUY8Mxa4{i>r!^7?_?}PoSfT4g|cAK9aZ&I0{WL+nDo+27R9BAMiA}zhkbHtq2?57YL4f5F?02|GrCA@a-H<G?;DvoE44b6p4taB2VqVZSWdOdYW5~&26TS}x8og6P8CR=J8>674K?a@l%p%&X^<viFGuQ<tEHagWM9izV7D&ncu^6vLtr7FHX?)_^@q=ykL2}_WJ1J%-TaOhLs;!sjAv2}f8+gj;^rFS3y)2E%y`s7TLzVdTotvm`11{XGq_3?Pmds`h-^@(35LdWJD%wja0#{x&I?xyiG@qPcb-q9D@H|0#eJnZGE0Wq`k;y*?MVih8H^LSw6VCi_+1xUg$3qBLi#|Pf!bsmus>!Q>H5I{T@78J=g9*5%MoQ;j<*_fEPz>CK&7X`4w2SgEZc{+8^(!E50EQo}vaS*sWCt`uMAUm;mX^~+T@qN0B*|+^XXaF%V36+%V@|exA<oM$T*J!>$yl9K;h!k+CIiXUE1%eD8&jQb7_wo8P%H|Pv5vR$BJeW|zV(T&7$1))9EbuNY04U&D@H`Zjyu_J(Ayu#N^6teRRU{IHR^-q(#Syx{XmM7O!pKl#)X+XJNFk>vW%n0Ytj>w0@UU<K0@42M&rgb6(qlA%((jJ~xx{v%srfg#ipjHSyD+Ry&zXyZ8#rO9toBf4BBHI@u3m}^&xDW!B0eP&{z;_AE;AcD{^PH1R7p4AQiWh!YC2*nRbO47mTfSahD+uBMJqj%Z^Fr#fj_q|GBw&oRg7{qN|d4!4NnV8hS8KF$|QqLMj{E7FHWH*2uch{UM1_pKq{0FQWDx%wTgNT1CVkTN=!5w%6IA{+YAOv+lo~}k_TwD8Dfq6B|CA-LOJ1wHj+RQWik8XSH2~^ppO!gFa=_UUXohrRoQoq{=Fe6;z(ENXf_#5#D3+nV|wc~ylJ1P8Q<T!YObl#cd^M}?Q<ue@y~HgcV*;W&oGNEy*=kY6<;B;t7|^khCgNLeezMKhR8z)i$+Scb@b7DE<ItP_-2xGMpEiS_jQ%Oy?YVW8Au#dR45T76%8sPKokmu2oNApB1kGEK!CuY00t5XDi8nyfhZFy7)T&M13Y*TIf$rW5W#>5kO3T2K%j~V5CkSvNPqw#Ab}VZ0O0_Nqym~qun8z|5a9sAg9i}-5=aAzdLV%W5CK6dB0wMrMS}h+?N<Knj?8KnHPv2aHWnu<e%s{=w?5}SqjBeU*{<h&>$=S<krs36b@Z-52eOU)bkGOgS$(&bc-`&kuQ4|t`UxUCXUR$Ou4_C`dofc5?P({@QmwO2>4=&4C(*{W2LS0(^*!{O4O@<fw$Y9KCGVnMq)B?FOgGm!D)WG?zj+?VYRIjPd7HGym5=JShiMU&YSQDRh_e7rI20Z%<{`ns9|$BQU6s2zL7^9}eso<|ev8}9Ldlruj<s?tb#{I9#l)S=IWT+4xR@B}S@@D8Uae+}X_N2UTe1}oXZIS9NIR<5G2^R##e6*uyJtL=%@MJ)X6>{8BE-ZCnbS_9pD0B+E<?Mzr{62WtY9{(M^&%en3}2k%Bo5eow01}BvTg?;;9?XuhX<W*W?(CY51Vt?(?>UD;tJxz3W`*U9WZ02Ghrv9E{#$b8j6sI&5>ZYUTc#Qd^yax$RTuPF=eoo%D9PuH$JT>n?A*N0CmrU&Bu$?X~{mejl!BMt`1dG&c6~$obt|JHl~|iik-g6|~hMR`4@Tw~tQ*pV0d$%)66#LqAlGSp{Rg)?C)pUff;n)CMsugvI<lg2d<7>#V6EbL!GXb)OuVYO#ldFKzo$U1(0x9d$unKxRR6kK;7Zz=G>nUzd8hp>(~S=<)K}lUh&pCLYU!!Fa%kte&NEEEJeuH-Qpq*<G`Tw#UxPa>tn%?CZLjXPMM5Q?o2A-@8bzzK+ZSivu7JAQA|mKqe9*ta+ac)wB2zNox9v@550M6)UF+B?T*(jD47!&IqCE0~D{gQj*ge8^_a&Sil36Zg<bpF;9`&;9Qhms1%hdm9;AXk^tjC02msR$>affG#(HGG0i&!LQ0hjkR!B6DbF-eh@4@djKIJE1ON~K5CG@k7c20BY41MBO>XzazraV1U^K;Yg@DL^C7s}=P+s9i9W>fP0t{cU@ybrgZ|1J|0DWY9h?1Uh>Z~*I;>!YJQsrI~{2<{p(^ME>6wX;N2IvYldTiRO+D;&9p-9DsrEfWTd2Uoi?=b^91YUlMhC=giA>Sp`z<~R!RpLplYoSK#45TSfzqcn7nom*<!;(*dAMF&eV=GMHP;jxq)h~q2(nW%)RsR;e<o%2aG7{#yD^Cn+#Wuub;2I1u&Q)DSd*U9Uq>=YH)FS{y107L&#sw0ceCV;PEQIJn-)!fXsp<jBe|;{&>?lk)Ai0v0YA=<c!ufHq44dO~@_%nigmYKlLAwyXmBfm(9Ey`lzmaeLgYDT=K(n#^C#;oGz1DslJ?`ZG>g(R7HxatBu0At@M&MZua{r8?diZp^2E%QWH1NNyj>zGa2Wq1+z;##k(HIxh%htWsXyuhD+D*dmEBZoGi_45!<GZpWzD9T;27s|+6aY&IN>*gz;%jQr=|BDqvB2>V+njGew^=3+FOU?F4H6sYm*QA~k3BEt77^Je5V|>0i*u8xLe9GE2Oyj{wRk-)rSmrFYpai1Hc1FN0(gHc&W!yp@R8QxcQA#?Zf2k)?My(g`6|7(N0q2I^8$T%8Y4q3y+!~cl`&*+xS2{elc6^p;p5HXt~?(AdHGqXIWdx;wHRGZn$Q|gW{2HcGpIGWzGG?KJVY_zUfcZ`WpZ2}JNE#2yhc!0GOGe~70Y=6>cVnU94*ipcHA4cpw^~dOJJzxrZ+DyaT#Otfx7!vnElxNmP+5WH7GbPRima=lU~bzMf|Hl8UQIaau@q`mYGGh=r19{R)CXAMAQT61Nm1ZImDeq3F?geJ`{C&AV;Z~8c&}sQm(`X-pFK9LN^!YmHG{XkiOw)rHUCJqpwZ$<;k9dvgj6U58V`|E*s))X{{$jdI>-#ux)ObB4?W>d%64+Tnkh7K~9u`a!5q!_SE&1^&9WR&D!!Gbl3W-?p@t{>=1Xki^}PNBvgSVMg_*O2q)w=7ywOzenY0p2#=6a1*%6oh!0i<6<%6sIel^8@~n2eFL|CV4(^Ix6nw*_Hl$=3V8#L3(#dYzw>}7RDc?b8s8u;}bVR9yT=Ms)qgMkBkgUOc)L0)_pO5Vdh{)QlBgTmeLL3U~*w)$XsH|zeUZV2?-ns1~8wOk&xlXf{{Cg^Fh86fyAxOjKMbKWxKap{VRdZ=78+iZlR8F>CRV{l13IB(4-@^s|UA-~62Jl!#O(USC5FE8~qUW>mW6Qd`l_%+K^uK>mVj+Uho!mq7<Tyh!OXMXQ)RkU|j`SucfnZ=Cm@?%R*q0syEEIN;{qVH|RG-Pe7k?x7_FyEWsL|j}KXV=s&0BJRiG-EJ2{9KO_+hi%&L_OuPedI<g2hNFcN&MXefr`Hwc^h$Ra(%8&hU~%{-Re3I841!p~{~d!R@cRz#yplSu~q3?xZaVat=iP8w`dgi3)%dbuyze2uXMRK{#ziK_?tg0Ip@dh({U*mW}kkIO@^A4+K>+(&Ar&grNOUJay-(>c}Cy9z2H>2A!!!#kmHr;j9e50Z=l1Uxfr`X*#j~iidx+%@PD>e(4?+&LbzU5cQPOVVewLq*g$}E2H>hF`E<JS|9Vcg2F?oOsK*<#-V0Y<Z1(UT>zs7$m)%#pJWx=a$pv65kb}un56DpHmW5<R+z#3zCV@m81o$R31h?M`wPBJ21Fss2MfF+Z5Y|%WfQUhHH=riibNv=m#}TLn|Kr#0}jS{o%M|7^vv6w5@7!o0`Bs+NMU0wtk>^9c}7HP&!UCbDDIN^+gD6>wKy|nAW;`E(K2;s-7&dSykdy(W0K3U<mP*tEjjQ+Zs=9Z!C;RWr2UIY`tR2b@=(*(n2wYRW?+J7#HOpobRipJ7X(~9svUP}Mg+Cuy!!K+2_Z;(UfWKIJ2@jQP?l#kQxL<eH%BDWi+MTZMP21<=|-kn{a>92P!xHLaogz5<yE!3psH|ToVw2A455yc#H!PBD{;5y0>U>o?kN`lO9Kl{^*`Wuax=fMd>8~G$^9?eA)u9sAYDqlL`Y3rD<TGxqkFD5;m9dtKQUj%C4AtXx;`$#C4u-BrAshPLA*Zvb>wuN<V|^Fp^CsBceV%Mv~S3y-rM}@{95bR^BCya#?zUxWQkf~e@3Del`Ps`TDU%B3&ZFO>{J9W2r2+OAOQRD!K-a}ziYvbqn{lk<+I$cALM3lNG79pcx@F@gI#6Gqo{1hBu@tGyyixQ2OA3?<E2pNX%cgl=hh!pzF`J{lC9XxEP^+wz-7U7g6oMvQ|zI9=C;Zey|F8d;!iG<B{WnDRsKgooC(cyR7uL?e3vu|?L)FhKB_jbAZjEusooQtR=v*CLuq5Hp-PVS8!4^eMHJ{RkceJ1o{^cyx0>z_{6xe`ck5T2h{+GAVR8R^>chGku;>NW8}SRA3LA&ie@!w~KE*@ktS0+D@+cPlb`smCBqzC0D}0>A7FVtP)9UWji@2`=?w9d<^vO{}h+xMO?WLLy9Ol$)emh^b_GtMV@hB;tkK1>MF-2vKVnSx54_4*wl3!-o3G5>bG8V>IP(7_su5cg^dWPDFq24cD9bkK4DZ~2Yc^%$8-Vl<8%s(hYnV3|zNkmD=`^kg>AsP9?+(W4((_Ymf6~yzO+)lo|4YilTToi3IhZ({di4~j}Q%|dQez}yJz5j@cPt1GZ?Kj6?2@S}Bm7|BYhudJ_2wLyW{;WK2V@S4^RGf^}>Z$1K2w8iD3_=t&E^?~SY(<@&F#Pcypg&XrLXI>ZS|aH7&f)@)l4wuC_^iqNY>t{}TV$pQ950PsrGb;*poj<p!RP<gB~R^D!7*b3VoUb*=`E=CliPk_D+$_a!KK;zMKfTq@M50T1)0sms=5|b2m!emYaT}@3drMW;h{zLqhdDAwQyvPyj#MXzn)FYs%nuHWXEs(L#~eOaiLO?Wb#MAgV6%00c?H9p*7rWdA_X5pycZGqQK76YHOy@`L+WrY{8OM6D+H{wdUwWjGE`7DS2#f19uS6vWkO?1D*d!&=FkP9)4T6IBN7BvS!dj`c5)CB!6N7aZ$bsqYZwzV!hF{XjXlw$Tx&)RsD6@58w$pX9^&TY?3Kb4LW=iizrToP#A)*9;-l;U_UbuwvZCNy-$yG2i{4j#R^E5$#WWuW-VEL(7P_WaO_K+kiEsp46c4cvRR6srF-zN$^0t<O+wYVl-VbkDiUtY)O#gZhNid2miolIi%dg8z~etxouq3WZO`Wv1W;1>-E^SDft}ugaGJB0ar6@gf}A#)9Q6~h>9@m!)X6^D2R*ung^ym4hj2+hx~q@<T3hi6BeN%@bv|DoX++w`td2OWUiloxhpz>!g}h_DWYrfL24Y>cq0lx6!2eQ6&RmkD@N0k_U_AsE#d2Eu_O}E8#Op~sLxHaysJz8Q4UOmaE*ptlCDN;Bk0~i><h_OFd_fS;FDH<R?X^6h{v?3j%FHOWyI~p@N_T!cm87)PEB!$-M)kS?<|aMxkJN7~)=KaHX{t;D$n(I%6%Rw3<lXm^tC}%qV^Fe|sD7S_0!*MtS>+jW)sj;Fb?kuf1loWx<gB{l-~LiL5NW}t>S9X(wJo(A6WFMBX9+q5VFzwag+BW&&m&Kf#~tfnK2C|pBHqV#cl_mZ1wA0-c|x_Kt`(4He{ydO!wNqjn6l2*d;>s_f<i&D=QycXNwXm7rmQOQxl{RMvGDn^TynQ?AVJu_Z*QIFe37D)+Tw5~3Xio{S0WkE)Q9=&hZdZxlEG>-=d>U14&nv^-5@2}8Q9|sgp~L<jveup_Vh5zDINfI3)6cj86#fOJYXW(gb_j)V2z`83-bzBItipT3S8Gmxq(5FS-<Bm3v|(Qw=fwkwOo<DCg{Y4iRS}35q)3j3Xl3n`3J-RK#^Kl9;VRcwCAX$jtvG<1nE~>@!X#@vZ+PeVE0XMfv_%Fs|qmv#**wnr=LpT^G*3%AqiomxK;{QhMUo5@s_bMa3BTNUq6k-{a`lN$nl<7Wn(bvIYL2G-2{K+T=>+H#>%}Yljm}?NU9eDG3Qn~Kw)C*l8X$dj|hx2nTl(GL+mn+t(fTz{021?M@gu@*a3&%m(9p3s21AM6GEL7T`8vLKzRQq5D_8S%K!$n#gbJ=X1q}Fj~sB9f@_UFZ3I-6F!&31`M;%b%GYtwHKtXvf>hsIF=2TPF=9K0KzTOeYIHuwQ+{LJvX(5V0jpi)Lr_owJN-GaFy-MiR&yAm#z%OFf#e&rpuC2!iq1ri`1XTHFh?csdHZ96U0<+wZ!2H)JaV3k;lnF)0#OF1CJaH1To?(0l-Y=Ghyc)J-+dh@hxP1cwu>^=K!A(6>>d49vNb-zEZ@n~xk%UIvWziSY-ZiP720Llb_!k)M7@LMbh~i~y#G})u><RTvfkL%g70r+{mSq4ifRVKT<YtEsjFn*P~OEgi*McV5lgJRy>dKaRlI<=3iO$WNO>~!bs=#WpEe`JBU73$l0o&Je9|q4i%RJkg~K5_yL5KeIgSS<z0Ry~fUVm9Q+>}{Mt$;s_GZApN^_3LVHt#*-J|>Bt_IN*`ILh>uy*dVMTAcGu;Tn(1S`!xj~S?mnRK4ww^z|yx8!&tVBmSP2tqle!|sk-a%cY1Cf`0#Q_?Fs_Z(uQbvhQ*<7+HmLMneJ!=H4=+$08DWNL)u=BL3a&Mx4_8<a)^9!yg)5j9LsdMZK=9dTK>**u;nrg}ojJ-u!9J_Q~*y&!^{hM6^hKy4v9IKx=uZ;No@-n-#W+^L}F>oPbAlo}2WE>Sq-7(9-|IM?39l`A&lzYlymCGu4+Wz4KI=hC@LM|v7$yM#`#Mu&ib)QQALt!hpY^sv>`t9>sIE{LoyFqCF$tj<MNb?lf8Uvp`U;lU*NJRoerh&p@LS(}4P!qrJqck|U@x-xJ{8ww!_pQ>lqt7;>wrM$64glgZY&TuP&g#;$03npv*R;x}0%AgT##RT^s(+6iQx4Q&<MFoE_3-dVB_7G+&C0J46wd!>GqE)#hte^2OJ{=_dqUnC=A3hMi?uDD4gX!1M{#xlSj`0GKF}sr`+aMkRX4h06$R#-){fLc`&gB#yfnNNd9?J~}bvWsMaY7&)prKl-S!d0yno^szB!5SSIuIN^_`z9g%W7sMul-!(T>JI+UA`;UfI_3Ta4h4}X=I4a-wPe5fz6oNSPIVryg*aIic26=b9@I*Y+U5W!zPTOMmsjzPJ;BBLUv^8PJF9h+h{4t_<f734jiRc?4fv6%wg$<ETn<P@I~_P!UP4(m1;=CwR1}~ItBxtd_OsKvnDa{qj6o%WmAy7GZwc2>J2w_c6^k@xP#;<yXI!FiNl9+ob+{LYGrliFP)bYZ&<GKRsLrn0yo&O%!Mwx1{FOCr~x!OG(Z^yf7Q5n!+%qr*XyD>z4!JqJvP&Cgn?j6e6ftf*ffaSZKJ_FQ~a?vMPM7m@Bi?Z?$p?IL)rrL7+i}RHsV-+@e1C7%N#0FFG|9c!S$6QLoPQUcPRBDH^9)Ps_`j7S%~hv@Ce)4FknI-4)=jM9KT#5FLat;@NCduJp;ekz+qXogD11?Va}_MIU+ja&h!y^<4xG!+&U3#iK<lWS8-n(JP6Wr0+(eJRp%cH;sSUpP;);*(-j_9x<bH)>m~b+U)ZInqUM?3LCD}-My|QcM}}$4B$I^rb?eCVq2xz1Bm(c#23|$DW>bSE&!J9wL44&?4O;KW5DKMmiM<W56({Paa<EOz5022k4tWDXRQnn~o{bOgz1Hs#_6JwN)F(Lw2qGtt4ss5JtgwS~v<;%|?zYa2Y*83AhnG)bGC(=w%j+5M_ijbN>In^2-DfPFgedY$a1eGZ1|Y0)ZE}*z>O+(eACpt74<nHW6hrPBUCIPJX3MwKX^02gd(T@eni8aO3oA?&LH}f%7o2+L0J*=<VQ?^sKNdWnBMG`{>WkapSHb~RQgL2@=4Yz?D!`I=&42`u&luOe1!&@%ij5q>7Ri4`Z7uwOS$g*Q+m4~iO@8doZ!Ev-s~)#Qzgbu8Bj~pZJ?2R;)I`@+2y>N_T+OMn>JazXAlwaaCFyTUp8AAt`a;hFMfD^X9Wfzt@ANHin(IEvJ#kbHy=)sM8e$8c>&f~jx<kTQC1LWT_*C+$KA$yZ!$6yJ@2$cokjG3`+HxSvCv!sX7wjbhfHt7kj6v1|F}Aa8mB{Lcw*4Xi{(^JT4_^ohG<tUX``dV|{a)7M<$V;b3%Z%O5qxa{>b!=8^_D~lMGRsJeYq<mozH%dS_m1ze+qBWCcZ&oN*fvgB(8||BW#lX-?1*xM*}s(M0%$Pz-xj$Qrdwdzh<Q>-O%Ju7Su&H*xQM=Nx7@IrPT}TtWdlsvQZehiG1bVPe|b1lel_(kJhesi0mregmtC~v$>#B7wz8{@^5QD5@|^<>RL2i;n1Mr)^6uRC#EqAbf#j`p-04>M&VV@W0`UsVGXDL8727`_aNhkp-i_jb_D~u6fm5)Q3@3}#fpZKA+htaS47jc4Ua>8(>%4wg+d32UTYw@+<pz8AbG1~jppzA`puyLBQIG~^QEIJ(9hs{rOx-kwrNxmNrt8@xO)i8yGd#;eDv0Bgtf&a9y)PYFcBS3W{R3=1jJNw`FL4wbbNE5aD}Zpa+(M0qVs?%9-yDlS6S@97zIkllDV#YpweX7qSoX{&!h^D?|@6)AOcSUEI4T!onma*5RefhwAp5E2CinIPf#Mtb`ziE+<x>(y@QwwJGp(pC=M9m+t!1`O&6OprfFG)=S#<-ji*0Ze!u^3ts)@b{i{WZCr8*2E}}k&>UU7{;>N5)Nyl6I?tf3`Wvp)sf*+R67Q1UnZ}mL!u(93B4`jJfR@pCbf#fC%&Ik7!jes;}SF}+<5pd{*6(mdIn(@k`E=|`nN!Gk^p+vc!^n>O-k6Wz?FtgjPWmw|opc09$fu*gUde8BnA^%LF(y(}lJ|DjTf!+%W@wsf>F^~hzJGaT4rN<Mq$QVc@boJ{Ts^3`Ouy3xcK=&J3xk=H-XoT+ogru1;(NXs-sm*EL$}>?3fmI19zlvXHb-*ckS<!K^^71sxVG{zqo609W>F8#lI3eErG%y0>s+;qmT|&t6mXu7)b1H{(lYd7yazGXeDkW5=4bD$###5aBoL|E?@g90VXt(%-Hzj)z(6a<g-t?9-KHM|ps7SaK7;!j9U-ETY=ZGT_=0e&5htmPLE<hpWgC9|JHV{p%xMe3P()yru+k^gDMD><>`1C(JqrfsWOt&6DVwVB1L^D=bd<<MT%w|^`sS=0#*EzBmLp;!yu@0myNI4g{I@V`YeO#CFs21O$U&&;LRX2N?GM3KiikC^v?i-0VtXTWmJq2<Jlf^}FAwca@JG0Zd>~V|YX-$OdHB3j#cs4MYwX298p2aD!xZujZRX#VzqB>hvp#~Gj{b?5pV4fKMj%7tCHyOxQRRICYTkOAA-CDh9CtUgrfn)U$(79?n>6x{ha|y)}kUm4T(jhmtRG;aB2<i53sX*Ecw!Q&)91hroaKI(e3((D)1P35e;k+)BKw}rL0JVC+loSWHALngM^AvXAif`!8P&GvBr<m3qtt8FgFvbf<46#U*>d*d-)R|NX8@rqV5f{}ZXlHy;>D_gDo^rV@u)q*SlYK|NtCI$}{qd`qMP?WBqqt85F0dZO$M!mVb8mkED*8G`Vr7UkL@%mwD-~{e05zrp<=BL@Z9#q5*Fq*O!Dp_jS5=04QwaKQ6?fI|L*^w+5t%gL95f^=aV95u2*}7`qoYC|maYw<Y6wLf4;Ky3Q<GCt1A5HK1mA`&C=?cxxYF%Sm7YKAXyHsEBHx$dE)~#h7dT0<*KV`fwy72OJxh{0c7-ms8Cp9q({X!{=Pn>o6x4|xPj>i=w-{J1k#huRZ4rJd*@QDWY}PXC)~WlilA9REf_d9$3WT89zRr@H>x-4+&vrp4kt~mOx`MC})rkP2;_~P0g~-ZxgKz_WHl6^_tjQYQ36>4Aw}M`sA$bYI_7GSr!L9RdQ+dGBH;(y~=RnxV6v#7ha!IMpg&^E))Dyjk2WVsIf}9aYRgSYY&|5rb1xYR%jrM@dH`kv5qJgczW>F3$tOsiA#@qZXMq^AzZ`@3BVpwvxk)!hl1jF#O<Y2Imk8tKp^>Rf(XlOaFnVjM`_7$dELoqE2j&#X1qWIbsVb>m#SVW`gek6#aR^o=rkA6mZA2FAKswX~f5*n_*p!me&ssBdzE+ZmX)mrkf5oxfUg*IlPsLYVJwJok6g-!MlfIf;C#U2*K+5Yh$Qp3EM3$Xie?iZr#wb{BZ&<fQh0qTBEYzLCHjrozFIQZ~%{*ppV611V#meY4!#Djem{Bg=WgSC?;pnSFzhXOf=&Jg1>$a@<?r8^hZ%?U6bqFR{le-Y42Gfho+y~f{EsbmiZJ`dINdtvAf5z4~yn`LKHuiR5xQLP$IF+j+s(5e^h-)7xJlFB~qv8Er^B_EsY9z1aN%k`T&x8b+NW|ot*az%G^S$^VM5-F6Pg>VW)j0ZAXuV{gYaM;jIj2zIG?oSCLq;H5%tfcc~Dxigj-vjVE3&T?pILM0-i!dhj(N@n-mP_Pl1~)+<9{D7C>7}SA)zz%k^@b&8%0dFJXOZgQN9GAASnZ97Kb3Nz3uN>!Q=euRy+4H4mUm2v$qEUTZpRlb!fV>mK+icCP^zzF?*~>ql1#$*1sCLQXyu$SicC83_lG@@No{i<SBs4ePGvqEDaB9IyBF{iaO1Jo-)A_fzcq|ezdl*l$jB{69pn7~f*jiiN??Sj#8}gwd~gk6FeR9=?8SAgv25g`R5^4eQ*Fth?K6=procVn-9XsTb$uHs>X2E}%LSMu#Z^KjAE-ZeQa5zsj^M8Qpl}~y{n`kr``5(zG}~FOWd-#je1>X`vk^I!F$d|j{Xbq}Z5<ysn<$znfx8+cWCIp$dndL>RJcn@EQ$<{(=T#Rb+OnEQR@yDxMX;uuHw36<QCcs4dB8TkKU;!WbUagL!G*MK{SR3LNXP4X%4p_h9+oiEfuz*18%s28iKK$LjygTw7Y4snaWk#AXqRnHx8kU#7HZxDfvVqNljJGs?b)_(G;SiUPy+1Sj6=F^kM78nvZJRzjcyk_=8?OJ_<Cql`&JSh?EgDB%F8P=5&qU4gnnL3qx7UfyFYfc1XZGsZyCeiP)oF)aVL@N0mpsG<&gQ4-(@e0n|4fuTc|Xo>sy7_EMhef>iAWU8j<E)~J$Q-QljfHLLVlECaBUP<87~pZT30Y(%VFg=BP{E|_~ICu}Bi83gL~u5u|o*O4~zT~rYE-~@yGp-e={Y0bQZ|EjttpsYDyi2=P|f~FwpH<L5Eqngf`NM+>Nhip>-(O!V;j(_qoJzc_M<WWXPC(P8TQfbC9EJ%|K$2YDdCHCY3wBjRoS)H~D`8K-`HiaU&5@bNEKtu0<aJrwx9p`>M)3tuyvDO?M2l{tgO-OFp&rsz83+jbHd_(YcI@Ak$UvAxszYLym>-8Ch1!n$rH910c1c|qXx{LgFRiZbM=DrIcu|yqi!Z6u!Dft`?Wavo6yUvpH*wk>0OBH3hQX=$;fsVNPWtzTa_cbBEV;IwjxWUAOS(zhs?>_19Kp<4}QOtNhKk&*ZTgrtPHht8Ht%+X37P)M9L^#%^ew8)Tg~vSw?^zQKqY0UnK<xbD`pq&3|5^H_a@gKJT#y%XUD*W<QrA561Y{uV2X(F3;I4^tY)MFhi+hm^ku8Lw4wR(G!~s??*Q<D>iS&{IL<joKdAU5n6HE(jn5}SvweYu_t=C_S^hBLQBi|vwXOa5gTc^~AF725m9c9d<!t;BfnqmDOU9WA}T;4GKP+R8rddFbOaT4In2O1q5r!Q3eEQc90w&!SzuHf_VcHv(IwM63*(FwEjD_uon?>J8OFQag=LX^9VE!zu%Fy^?Ve`-bpX1qq?*2({<hxjj#L4*)QC1CG%B)^XM&_h&mtxQYQC_$>X4w7Z8;c$I+SVkQ(L}YHC?V|g3nR1pYDUceHV7;V2`{2;jW#;*QU=?$$R9sLdP{)YYz4@ub2GHUwULTQom72?RkppY3ltQ~oI)Bhux~iIGOJ24y>pd6szA_bry)s8i0d-b5>F|;1w?%s+$iHk<Q4(abfD1w2rEc>_{RAxQU=G*0I^&m?0!$@O9e>?bf-G;t=%+Xmi7lGXxwtK2JTv#B6`}Me_M{@9(PpnfE|j&sCmmhKf>#?xkv%cb*!?7RraR>MHP&K?z1S*F47v1_*r;nJ(<_xaYNZ`r=Btv8syKC*`p&*z3x?;z@@0ILSkNV^z)VKkkn3F(?7_tA6Pegt`nL*jKk?Z!Bez()jv$wvXn-#Q6uVY*r7kOPoNqg1@@|TTZ&yXNt%Z4ZzufV{2!N^wI$kjWr)}JI1xr$-i;O_jP7tWd0oqoDq@H_dcn9HOG$S4OVfq%G(2f*QE^HEbC_bpvubEo|MDZAO$_3?kxK{N6nGjcm)aX<QeLIjku(VH6a0vC2*~u2|aIN1(d6wssh=U`Skw8!t!XotVF*x37Jc=cdry!??JOQVdgs3opw&ciI#=QjH2>A|83>@x4j)B3hKN`ex$dgeFd`{=lCK^ugzxrA@Gly3{%4ag8(W-kRT*IZ5G8QSIzcXivXw<rk3%UdSla=~6<QV$y!->3<-sU<-Yu;h^vhhvx&NSih;mK=thEI!<=${f&V6{021cT-#GU$S9`@<lU8=}8TdV4-_z&HxQL_HI|d#4>kWKCcrm=PclJ9W4z^9Z*4-q+^ADeVA3>5U-#a`V%^U73LB8hZK`n(b6vXIOuTE7-YfGh!X<%(KTF+mz)saDL+ava}O8X74&&LYO=u_K$VPSbOPKs!u)id|lnNdhrozbW~qggmlh`HhbxabIx}m`&xgt{&XSUP3DuP;Mq0GhlQ~j2=EjeO1hIOIgUWPN9J2Js!x7x``Rrlw+s^vUBj?6w54wo`-wTZN4(d5AP?6QJYR8D`61IbM=$d??A7PRk4_1*03siuig4dl_T$`ONqE8S4FmxJq1KsRk;lt%R!4d!TguTo{1{3xqqL`+-D`cb@fW$s%<l@jI*x!vuPLOK+#%;Azry={=mcicf)sEKQ&FhMw7RH{&f<P+1_m?45P^82kNH3-vB5hZjFu%f9FWaZP@rX-1BMfAJ41(J9EZy`?QMO?EJYem?Vf44oI`W8T5O!*Xj}d0WJ;MgZAK)tDwD~qkX~)K`6D4TOQWVkxEIbYSS7vLZVZ`d;!7^WgA4=O_rrcsL`S`%51sKwzS29f&d{r18-c5U<3V>sUv>f$-CP-X)U0<<xjc9h$<Z}r5dJ%K6QO!Sp&Bmg-n+Gu$vm?92Ka|ATQjHZOHMG!k9P@FaEZw<Pb82QFrm~TF}+tUUM2fMSk;3&j@+5a8ZrUlpwEL^#9(nzZljyBN~<@ux_^o+{A64`r{ea};|rb=@>3PJpQ5Yjd@cJUI@Dtl4i7VRkIx4V!U@`f!%ur5J~2A#*iFT8(7Cuye&F7x+CSSGTEP3E5}i2v-T2SDq46mQKEJ>Y83a=L3!g2jZ)Bwgi#hSFC}d<)SV;Wnty8Kq8&0fPUnrGpBA1|yX2(^<1-Arq0*_I9OG8B#4JlG>fz^c1SoQCX0_PxTHJK5mS)92h4^jKHQV4NmjR$wCWs|t+fzTMU$x4fCbL@ddMkF=a;q{yJgQbOk0*^o$;d+Ebupl7{Z8PbN^g<Lt0>r~U2kT@#g@|?HfopG3dR%rf7)9HP9YMnMM+f_Ej}kPQG)Q0#_W97Hg^Bh{F(53TZMy;-OAeu)z|z#zQFloiutn5ydGR`11dmcu((oFk=dNY&SQYaWxa9>)dlvU#Zm1BjF|M@b&w2$Mgi0$biPh6B($Xx7hm;c_J<Odqq#(mNzK^=ls~%~=mH7*a>r-kiK+Y5mDtY@L6@}R&&yFlrAqxfbq@~B_P-5_|4C)T4-^+pBf%t_Nqk1i?qP<ak_R)sCNJTlU&uGG!6_VxepY4{@dwgL^-*19QG=q6Gkyu;Y+2#<vf@d!(4r?py%6N1LhSY4JFO6Ml+F984*~&#*pd@Jm79s(Gw7CtE@L<KdAw6|ld}aoPr)cR!(~_NZ4L6cQRA`yQ2l<!5l}{7^WWed^Q*(=DoH}^?<B!R~L&Z5>e%h<ng>xgfi=e@M4M?HZGcvIlGFT-c*+|et+w448?SDJm+-;o?KVqNP4uQs@_be-o+GuhkN-muqF{4NsClQTiZD+3I0Mw;rQ|OeY0HWcd{-lZ4HN#U3Hpz7dE&eDZG_e3{8Jovp_@f?&5S1xCwQw)n^91dGyk^o3xD;N*9FjwA1v4#7gr{H*0&ER&i>6E-cEV+6Faq{SHU!RYK%QHM6>#U|0|!}JeHJ)G3p?=Dq^ax3$QUvetGiP7%1tc)=&D5wws5JCM2-f}yRe1K0v|QjGUr@cT4f@A@ozTO{xr$yt%+c+0DsNaWn=h=o!-iX={s+`<+ykaDgXC-rh5E7smv$(2j&wknQ72>8luL-<x!Gg-T+9-cZdESayr3~@BCXOcdmz(62#7I3c2M{nZw4b|Jrq_%Ih_2FB0{Y-7Ra>L{{z$1>t4rWe^w?JKAZN-S^m$v5k9NSE!x6v!m@u+F9lD8$TzbqsOKg+(fyfir}AQ+(dc@Sn<(%CqVdXuuTtl#2K{w+agZr@VpLxg4us~(P(z%wj28b7^Ih3Dg7TtWs3fgZOu=6$d$<f!H`k3t|X(%E`apE)Vz6%enx5Qb-Bgx5(GFyQY2{1b35a$ZDFB}4*a*q{9#){9g%?;IHxdD6P3;huX5C@tY32NN9k;B46R}R7m;J^2TOG63um#eNPzYs_9rVCs=aoQg~L)Xh6x93C#m=ZO33Qe9n{gvE9oQ9iU4;E)Gy(D)+u#+HPn61>|`-VCt2wSf)XJHc1e(9jt^%5VX{499ioxHQQmpu6F%~+yzCKUfrXGc6sX!}A0$efQkfD8Im6`DRBLMCB$bcT6MY+BZ9V|1su{8gV8K@D0jW`X(E}z1wo$B*#zX5^y<XwQ`d`|xWj8HoFKSw9a?@kQKqa<yh~0$b`|Sk`YS*!z0b#3E^R{W2qL*Di=x?wC2?<JAPhh|ROgpiLb1-a0P3BwqcUaXM9&P4)_~M}&BIW187mFy~+jj%LlEL}o&Kee*k5~z7BO;}z94ye`b!WwF-)>&v944?c>XHwdvrY6)fzq;L?jV!(acXi|ESWvjwuF&~5tARdO%M@#DZ9E1ope&_nHfSfg$_e2Y~D<uFLFF5owJGVgj#75xmOoG>d10_(ja{M0&4ijuPQWTkh}H8wv|>B9rlV(Eu^Lm)l#_rO=&+=?F>0?P0{TT-tTgS0&tOI7mzE43t75(V8mDiq+?+@?5mn1NK?{J6n9yN3J;OnWu@Cwu2$>sFfZd-VD@EaZsN=DQ*6cXzp98I$?5mvh8D_o0Yp^nX%Gs^K)$y=p4Nbr^Sc5tA=43P{{5i%Rx&bQ{ih4e^4eU^*+5t~?3`>eygyo;ND(E$c5Z5@t?H!Y0uTkjMKGx-NrW>&DZuHFPWCKg16A2m51UF9$Rp~evL={IyMm(BKVn&oK=(b?W8A6K*nDF>7GiY%uM9vrhF~xqDex_V)!#B!m)%YY9c7G_r<NU^y*zS(;z>cIu^-Dmp0w!hIp1h<k1safXaJo2;Nt30P0Y2Gq5?|;go*h68e%I$%zY0bhCOne2Y2~9SaF8I2}NjWZM`<rj3N*=c2l$SxV4nh)~Orz3Un?y_}f#-<cqS6r`*P-3h}Sv4ZezqUevO#aQpUF?HF>oc|3sxohRVxdII7Yp@97`$}+`Yf@lcG1Ok!;QlZI=0H|qz-917@t+7(mXhW+=NG#kzbmu>HU{A5Ur5!4y(d5&WpXrG&O@0_Q0SL&vT4j|XEbzk{IS#ba@EeIe)D9&d<;on^s9h4KV(_3m>rHqK_+0-~<~94pNJ;jgJUT(<D`ij<yrk}>jlKb9^3L8qgc!r7KouCE-NotkqIUGZfEuIZ9Fy1>yM{J4L}VK)&b-rOCe~2i%XI$T5(|w<HIrb73HxZhkVgR{p_;i9d23Z(6o@^q>G*lH^J@yA23Qp}i4U_`u{|w3I}F4JrY2xj_R~VP!NAz!n$Te8p%f72_t}y?IGPr;<HAZHX6hjjgUT!)IAhspT0lXLRj`Rj+N=j20>oa>3Z@n{xEXAD#Ly;f9PWWqzxPml*7B2^-wVvx>q(#cY)~4#){}?j+}|)&iG2>=_)w&3uNORrf~>+5k&%1}IE!V~)tr##+-8k(rTz42QHq-Bz=ai?HVZP}evUGss1t+?fPqjlhN04tD}Wh|oA$hG@Omo%PqU@qIaQ6t%yuO|V@{O3|6LoJhHH%>1>U8cnj<jmF22LmtJjYaNz;)nqxZ%OW344vLwITla}zgbAY!r3-;SYp^N6_1)f?az38;1dLSw#OUmGzE7>r|x$F6KvkdVP_<3tTtK$2dh8O)B#XbhV}&wr8^Ry6ekOy0QSD4EmLuFq;Dooue(QDpg|7h{DcCkGMr_|Zr*<D2N@$QKZhCO!v^&t}L|Y#1&M)LUN?XfY)gqM_8L8o1{VO|9UdEzGP3!2MjH;)isvSeHIGv7T8%51wuokhPZKNkUj;BFn&klapq4jE5ftMhR^E7$(t4i2Qf>dukFzRSaCmG6ubxcsukG4qQ{B{c;$av*`fU)Bzw>r$<d0VEu@Gtta0CvLs~5C380awPZoU+R;5)RWA*wctf1ez-F>g))Wv5VDXa&HCOCariP4D-3mA|TQnLI##MygD(C+HQ}h<vm*d}bMk(ZrZQ}Y;+CWp89`i36WK)uZ=9|C2*`jpHI66CbN*HX(g^9oLl|^4%5m$}hl$HR%9WF@-b@DF*db-m?m+U5|LFT&&6Q0kR5Iv70^<0N6b+OtybPiJLLfg%$?1f%KLIyj2muttviLe4Ku6Z7A!GXR>1Jv6Z{LS6e<BW<R5u(1u1MJMg#V@Y$-KD~;=knT8G^`qC*DU}7+gFj0BSMwtg2YtQ{p0{3xCDDcfhKy-LM>ZWJN5eG+UOQ!9E+yQ4v+2xNFOUoI-qd<kEi~VEwUNHL;oji#^8Asb(K4!;uKg=CAnr%snuH?(3Rk#`{*+QWS&QvSdw+Xp64r{Q`=GXo}#Lxk$P*V#<udIL>s)<lYy9ehq*E^t%R~jmDSb3XrRUEm&2uA_|Dt0kdc|X3o0W^SB?83(@lBLG}r%-=><XtBpBtoY1=ljtUpS9?Bj<T`skgXWP=<=5AfRr<`HvpL5##7Gmdjp1XBXi1uA-Og20Wr^;;xJRhhW4)**IiP`|w;=M{}+u}VU0)+yRiW(y|Yn6j6e6xIUGehy2+Nz!`=>!2(?#jK#rJE`=#A=@Xon=%tJ0|@D@^6mVMqq=I^%T~JLqokersyi2p0PxIk(@ux7()BTcAnf!EKSp%8fsb#SuS1e2Nc_I$(@Onvsl#Ma<aZ)C5~T+vV~(7tS+kK3<hI&8G(cYPj1$!Gwz+thk&}&$ly!*IIHbg(3ihb=3seTf3Vt}jhp8j@oPTS9z>;>ax{DeGF}^#Xi5|yZXpfo{XACyi?<Dlab(m^zLHxJ!0lgnsA@G<Tf)I-+PSD5vy@84r^aCjP%R}I9^xT#yH5TZexrijnnFZr(g-yIE-_42go&@M3uf+<cHPMzP1g~d1+#1y*UqNj3y$cuVtnfv$o6P(;GgK0rm<H~RuLz4PlJ^X>B0$ELmn(tz<_+@-k!1j4b<^p(;ZWa%SMkb#D>%MM7hH68AL9Q%nHdbwp#oWNr-)#gAboUzIYAeRLa6vQI3^)dg6obkxlXb;py(8^1G^+*+R|qs34w0NNkfc=dFZi@d!ewnCgQ?FO#c5gCx=d7lAjr)VtER_lYyg1Qkx`E+#VX=(~+ZkNsut<1^ug;Mniv%Jm=z83U8-K7nuJ)%2ui}pr6aG1VE=9c_s8!f3XRtHZ=@z-lrG4=-tM+AYVSH2?0mlcP0&N6NL?4V<ZH$MxndY%G#swrx~=<(`)ck#4L&Y_|YQz4<ojCp7R;sC~!m2gwYi|q`Ryh_6K{1uqTbVv<9S#OHy0<;EWx_{5N`*f{T-tW|w?TLa7cMMuDm<fF0udooCBbNs?rrt@?W)RK6e!eHOH);ZXBx`qub`fuN_l;!@q?qIBJof37PRm25rSwiUM8BFL+WPl~gRW-YT|A9c|fz;Zb+paYMxfXH&fF?^g4>MeFK(FN<YatiREuMjGXaS>NT%RtA<*7xG`40wdIk#ckDrHY+`dBQL;Y2Dlqz+*pfc7#T-H`G+aFXo&!&$`>cs)-cP+ro{(<z<+W0tpOL_09DQ)UhLBGHaG}BE<uM7^MZ)huHIEEZ|m^w5O#h_=55t+cc<*&Mb}OqdG8cgbgfTAxA)xP%!_1r=OWaiYlLR0`lHq!J+10b%0=5zAy^cFE*JwN8@`Ow9ECphF#gfyOhjT)&7g3P%|;q_)NGx+%$hI)<_fxb9;et0YZ9nd(GxvSaaqPL&Vbjc~Pk0e)0Y1%h6y&hMO4OR&B%T2A4czTRM3B*b03%U<5pv1S-3AN;UvbL~Z>4x=SCz1#K;csKc^hY9Sv&ryIy%gAFz;?!f={7y0g;Qc4;5y=h5}1<n8e(0?caS_Gd2YXmJpK-t?23&E6rQT0=2+xPnIt7~lyGHnh>MAaWo8sznSy}m`Q{DaB=TX78#K76(c!G-($Ersl^^f5QnX4TAfZHXUD+wPnHw_k6{v?hG&zxmW{W4o50+3{qXCY9aFbO|+`53<vY<;R?+Zf>S@k(#)X1JGnrB-onvpj%ZPh3WqVovw3#np)j!5dMlhhq5Nt2#TFHv!{MazfXFtn(%c#_xz3_>ptrkGVJHn4k^lAfkX0ux=gSo6bL=Pms1%9)kgc}0YyT2?R4AuH%#1^e7o40$nb>eclGhQc5QW=uXZ}mrx8PlUMp{fupmq(T&bugL+8}>H|+P0p+uzr30WoBx1F8CT>iO?elFKJ37jlNf+ySi`pu<l`p?r?@PNjG28{&~Xe=l|V?jm4=mvJ$?Ax0Euaj3-iY9p3UX+w0e_k0L9&oD2;IiCnb7fg`U8}rOzM=9U{0a1iZhuyG?b=&c_CJG6#H-?Z?3YT*sd9@|n`9z!EMGJGe{WZxzCNUM+^OD)B~)nZH@N#&$Sn~;l}N8DQ~Q3i<hQ!Mock_n;QJL3tI}ThQETp`?f1uGg@2@m7={6ZKRv_4`#y5j)iz&nztFAQ$M3DRI`|-p0|E*t;BX|MfC2<OurPt(0E)w5fCCUz9&kX?fWsl7Xp3lW({2O~6}S0My(^tS0SGuMZYi(<`qEYJ8uv1a<hf+t{O|Re^G|mdVKDHmWS`r8`|T!<(e8B$l{@$LJ@^yniKC~?yEP;A`YL{BEds4Zpxmj8^;f!Yn!l`X1NcmNK37fm+1dS;Bd`U!PaJgB!QSt&#9<=wU(J^2;&|V%6U@z|f)36>C&`q)N}<J)8Bwpwh|)ixvh|>-m1g{-;#~yo4cp<%rkc9OUWUy9v$5*)J4l%FDBsXulB>%3|MVR%<?-w6iR0|#bo!9l)xGB=t*JpsX^Q?f;DDe(;()2}-D<zoc`*y7e%>&Vx_bNi@!Ne+qRgLL2D!(%_|NoQez(3mbJo0*h2N6(_b<`5jVXLN17*}V#bFySH|KSR5*m$szwhb&bI-=3Cd3JEqLp_HbdX47MDbd)gi@)zb4p8^!q4y-N?_{0_X!GG$FO~ZLipaRu-x~C$LpW&<SEOK@jjL_rAx!@*zK+=gnsSYI;KuinJ8vaQpnM)%!R7RrgVkjCNJj{M|>>`PRTEzi;K)8=n{pR`au!2;^*AcZ*|L%+wv}UPvQ>E5p+e!{8A{Be}=2{`NODUz2|to{hF*YzOB{fr5M5_<xSN-Qnrq~jFmwVfil`D(&K%_1_fNn|HZxr^Rf0Q<E}q(Oj{?Xk9>`F+jDo+gNSwd`#*UTcF?^!Spipl6Lk0&>QU9WxAi_`W#$Lr(&gPLxnCVug>YD1pHuj)Ut3+v+IAoRD`s^~Z;sjXAzN+=T*)_c!cE;*Si!4Qa#h_J45^bOAQ7NTz)F>qC#rx&h?b#^hlPNgL`z&{>dG!{wb?b+iv{8zAj!ruA*Bb|Z~TJ~QXBfTwTOX5tAy*(h_MmUaSF5FQw|@xdzvHNcMp18;^Sp_$pkh$in304AvANjZBrH?G%R2!@_C*FT`s&&!~+Tw5{bft4KhB6uW8a~Rz+k1sZAtVNS5ZAC`rtTL_)a16p#{P8OfU%2ngPc=edZjT`b+Ki`=A2T2gM16&V#FA}$r0b%8(;#OGnCVBztg8AgC7QHXH>s2L)4KUg9N6e^{RjEoGuM1a!5LLn?DLU^POM6nl$d_)^*Xgr9?Es|YY>B4c5P?s_hT_X|>80-Q85mW1gfHp876Pa3@P)Mna&l7nf5Z)Le5y-2=y7<1kTlX+LJS#3xL6q84NQ{wq(O!Q82}TKB@r@V@N)R?|QzpDI17Q`y6a*Xm)yRqwhNokRaWh>mnH(uoe4rQ=<Y^>nY!rhMAY;lWFBFpDA*Q@IqQ#RdvBF>=%F?k^P^tr^lpu=c^59^2h%77-NJk?OhqemZ1j$K-E|Js8^yuV+vA9S~yl<=!D=-WQ7pQ@a0}NoKhQ40uw!XY=7xF1=Z!+0m-LLGkFE@o>J53*DmN&uH-nOKo&!2r$UkI0-ojR|OEO&FiPPzGG*UK8isuBn0_uOx-GR^ENZr{SD2|9=OR&tn3o<7L#*YW$8n%PEe);)u&{D6qF`|w%&R_1i|>1K&5aw*)NCu^;n{3~@pde77_-%9zCTT0Fv)D%ulC4eIT1NMN75)x#LZ2Xfv%6sSCl(<L{y1x4m4oAO4;*!d0w**%FwNL)p_e)*NA9sa%70P=hl$GP>e@U}CpIG3zZxX4Q12-36cOT|U{ZyBkPA2Rq3Z2<L5~RCyBhNkeOCopIqJTWz8lm`R>%piA&;$s75~t5l9mVlu*MHvjxwpOVsjJ&o-FCiCUv-=A0nYvZv)?OkcdN6z`oDaMJ3C=o^Nu9t2kz^L_;xQuUA0pc{AL4?h!iIRN4RVi9>l>gNnUO`+WMO~%7oId%`5|DG^$L5#EEqK&}0%jyoU7mkoaT1>C{>K$Gp9{yT5JK7_!Ha$Co{(jbcH5G<A>eHci9{hDRpiR_4h%eqCj^zPh@S;?Ui>TR*sxX77Lvl~qqzS@YvTMDZSMgwwX4Ow@s!t@P`!sjlT1H{fcru!~Z*k+-)KYy_e<G8U&3aXJ>(8(AHS6c<a<L>$$bpe95U6m)4D>E9}k;`kk}r2b5~)Ti4Gt@{@4w|0f!doSRt+^V_S*16&^fQ)*Xl{83v((oj(Nh;F4hOJA2vd``HWBVxT7IHGh>q^|Z`vL^H`rfV%_vt2V*1Jv9*@4$R`*xe&y8W`kx02&nL2Wemjm%^Qa|>xSNug*}J%&!X**jenmpJ=V$PT-ETdsmHUv-K!sabJ?anv-e$V^8jIZ$9n7zkT5kvxa4$fS%{6<mI<H=(5U+X07jhXf1Wczg3V>9U4>&w<%OPEd=Tho_ezJ@*{U<(JQYpX2o1yvhBJsmslTsw*8#tsJ}+?S86lC6!i*ZfCiDB@NuX&fd<!D0VPXvbqwe>fEWrF2lAkdpF6u8AGSfMa0UMf<E8smFvv^`Qc-$5O&+BKC3PV1TVxUWo5Q370T3iKl`@4t8nGoAhj}Y`|EDcU|&iJklmTTGv^w6FM(-oCtAP+k_J{tfuYNHv|tFnSmB9r017AxNF1JRKhpscP~cTIi0hQ~sdFdiXD<a4&c6$vd-$}!3-1Po>chf9glG>9Jy8dCSV(aa{&w6=sd%M9($*RFQ^&3SwQu^U1mw`gLczdXmTmXbhmA4h=KCJgch}gH6qwfo=t5;-Ull(03;AEug-8GdcDblmc>cEK{I}`)nptx@xj|k0FyHa`o4Yy?XiL9++W-YLR2&B=K;Zx?yH|B^-E#-O$NTh`w?pTxPHC7l=VkgV+pR;9?tAZ8QfIGK9QtWG?Uml{&kRz~p-U;jjC=lf=U<mNxAT`Nv(4UEGgEu+y&kc0sR$7og!vIt<JJd8jL89KPq?3;C(M4i><-<WzyDoc?^XGFvw5>-?hm~|7aWf4e0c$><gl^Gx5!1peFsr45;|kc<vH~dAu~Ca07c&(+z*D%LBB1mP#h()Z_NCwOC~S-mD*2@StF#IwVP-|y=8IJZj^2=mbjbLO;cTnv+j1J&0a3)-v7ep#+h1|^A2S0Bk!rwG-O`TJ%^gfwdqQn9E6&$9$6l4d%w7dw$<D8oTjUGg9C)zzWfX&+rZ!aB00m1G8xtUCeXn_6E5_Gk5@zG7ga$0B-LClmguzvo5IGeQtu|eYEh#u{U_)X2bmdXTAR~{4(~Ni>s6WdI>KyIWePQ0m16mknK+5^({)W0Bnu(MO?aY`^qPv)FN${0J#P2q?sbooU0c>>4l?!4deH%>;-&D<-{hTlH^7GdC{!xy;QVhQX$=xe!*dSbwfEt(q+RxFj>5vK0}Bl(F!AP4f9+u_doFaB4?5N6)pohh{CGX~_ue`AbLoyfwMYhfYTDkT3@=1QRvf>p`+n%J%KfIf^*Bo=LbS_CtJ%CVnCN)|0RrS@?UFm_?7x{Z+{%yX?rwf`v0&STtcejRCq_!>mndv@+0eL-ED9MVVpcFTAZ*0Iuw*<qWQ^x=zTPOX!J#=gv;$oD4>nI|Sc_73%T>X4q97%Iw%RY1k<p)i13@sGh+>-<NtdEs2~T>Km)vXbIZfHvVV_lRg+t$}Vg$rm+hwLr-2}lQO8roR%tadCpX9eeMoGPY{iMXq6vRszy2VGTStylQ7QxU+s)(FoC{h+bJywYaO1OlCL<M8r=YDf`J`4<ug^Bh;IC0ycEmHRF`Z~$-=1crZp=`yOF8@k;suW@bDM`u%4ymG|0*dU)WH51qh`6fhs_A_-`4R1s`aoPn==0bTqQZi6Qz6<T1<MAO{9bR{9*ZJ08C6f}Um3FT^wl>x8HJ)IF#=EH=8^SR7TJi5kWi6s7Zg2H{SV^mR!YgUDN71k{T|WEj>K1>ONHl25Xz{ZF6%=<1s(r1^X>>-Rhg`%%VVsb@xRVx2TA@QX*phyf@E-6=`q))(2|G|1`+$Qf~CTK6cG`hXSy0m48;dQEMDMhRqr6|>_N>6qDkppY2t(Ag+wGr$5HVl=#e6<i6>&AW>;p38e1cd3CDywOweS5V)T|^v8dIE1!@}AHjxSw4hd}0NrhNI6bP4nij2oH$spPWlIxNnA&Q$Xk|NDjsfrtqE?RpE!AQ*_DL>Ne!qVlUpeSaj&gHFKmrle5<B};UNIffzj3OddV#H2FVt7VG8U+a~Vq?kNY+}T-*=#l|I}#j;XHlYX;dCS_R7OE{X~vP^q1n2pWg4q>6emS!B@K(Q6G1)Lcv7bHU}2!>DJUpfR2onwjivF~Y&M%`BXe~(0&ze*;Muc_M;sH|kc`MyQpF-+c_=(3k&(eHy%S8SvBXIJ4kEEqv&XA?{m92D**e@2VV3rEfu;01YOE64ctg@NC=x5Myf{?zKkIs|IZivAPBTOz(^|(kn=PWX)|yB5ARP^j3`nGD2r7emaUiAIx)p6`Bm}2Qm!-LEF6&(`6Pw4e3ZFqJIu=PxvAE1ZI+=(Bb2uJ~3J%9Zwr&kch@?y<*i^YL6rZ##2%t-KlnH^J=V{iCK}hK{2c4}i`)r7ZXMra^QG*I@F*wvP>B&nVY)}V%jve5#bZA_yDprsaP@J~R4AQqZIvfd1W29F>4Wxy~k%57L5zbyiE>NL|A`&Lx%H~>wkcCJL53$n&SY<I~O4$@j<Z6lyC|-=HsuwNaPLB!pf?msG8g1}+Ius)0Jvu8scsQI5lEP8F^dA*bri#Syqmykl>Nrj$F;@u^q6!d&4JOh;bl}O1%vh<S_F8p<CTQFnZ-mc`*vW{llN^{qeAe!_5za+kWb1Sy4x~8wNDd7Mi(qi5hDJtUVhlhd!x8`l!vjV^P6(ChnsdrfV^eoXl%C^-<H;!Yg!&US6ErRDgMpxt0Xb6A#-P<AY(>PSB61>PWyFX^f;3D62nOzSI-O)r#22-kXfH}RkzS&9dA75*(@Cq6a@MZm#2_Q$)Zk0*W$DvLMa1A~o1mB}ILr)13eL#L;0ei{<fz(e6CjXEnU>~J5k1KG50y(nFbx<e#Kce!Fc}GAQv^kcqlfHKvqO(d@zIDAQR9Npn6PMR;m}|OpfE5Xh)s<pEe|AeHYjXlT11fPqy0t@56hHkVy3$m<gth&aTK&7hQ*3e0|^IMShB2T=>&k0j+9*c-krdJnlIv^K}I-BgD64+M<;Q_EY!MaONNISEfX51VJ*hkT<b!GtI6bbskuS2Lse>+4vd8u86GfcK||sZ!EADqlzcFol_^;+7t5;h2%<MRoX6c${1kdurlgS|oFHbpc^(*Ih1}$0QRD#xf+7k@t3~B#E`gyGX$C={V|ByQ>Ac1!Tr{f8(>UpY+P1<(uxudA0(pTn8eA@y4ibj*WXA1Ou&bOHW2ck)SWYSjlbS{vBv$CW35{SNtzc6pXc2<|0qvEN3rr$tT6-o~gu1LG47#{-Y%L$7I|Nw}3=e4m07FQ~c)(yGq4+RBq)0F(GF<@gUG&ApW@FiC<Z4RzuLZKhsI=B8PE-T{C<3!E02~|=4&>o@G#pR#IPpHD;YgHA&?Lk_DIQZ{8ABOrkTHOS00tls00;ocHoHcBt$!DJahmqZY}^ZngtDZVm6L-il$Uo^$h3a~&~(PPWpeBvOi6VY1_yFJDw}LE5CT+gI$Y-7lKXPnQ}|U$l|7uAQ`Lwqr8{V(C%s9Y3;cuqU0*M6`y0&~!Qa@RW($o%JpcfZoyafdo`Eh}uQin#MTvt+?u35Wjpm{FUxH|lfKeokze_<8kM}8Ry0k>w7H9x9Xem^$e}v6QD8T=WVqrvx207U!BurB2pEP6|kj4(M8Dh)Z#BlDjS$4L#(asM7=|S~Xh5z-|rpyM`s7<P%Q<-p>s36F4r<3ey9kAtiZMGzIg-$m!lKK~jG3-6u!sID7I`f5(2LYCe3WM2sasR)F5AlBn_aJ!e+C)_W?T0Ef->XyVJKo_Y3E_0^NWU}90JKhjr35p(-$#axn!e)yBJiA&EwZvJCN<4GIy1HgUn1;PYyQ3L8KLW!-mDS%^M_=Rowa4A<XkWt0Lb?1a6rrAosM%6rI?s?4Dat!%uXqG0Si?2sytLzTE83Msnk=pbKV_3<`qrT>o5FBm&ik*G2wsLT+azCX=0w%FfNw(&dtd>&&0TzknP+A;|{R#kwr5n4tg0b{SU=8l_i~ZLimoci=g8uhU4lX^Jz_qQAIj2DKOIEI1RM=>orwjF1NJNOHAydC4j%!ZWq<unn0n=>%BAGN5k{PXuOO;Qc+!@>NtZB$?Fcv^aZK)C=HxjS$4F5zZQ^~C-iF4OtaXYM1g;=7q>@0+57rFD5mqJ$YEq~?3}DV<f34`ycRDGn9J~~WLsU*LlpOg5SC#X-r7q*GkhR+Pdz|@^ya60tL&tbu=;3$MM?~Tl85VnT!Fj{AEa+!qHrurY$)tK@CcjV-_agW9fOl#(WA%;XHZans%m4C+N#nK7*?`i&Hu_Sz6HbqJ9;d?3)ywSnV&X3)0_+bkmYeKN&qL=LS%)C5arx2K38<3u+`{}QkqRgit)hSaxj76;`Kk$p8pX(t7;U4EaX>Zf~M>YAljv+nccF2#C|1Fjw_q8E223u5=#jm7)i6)#FuNHH8?Tjc}M+K&3N<^wU--o;!R}QG_X9c<+|ZsfgX?q17F9VIeYo74XInE&+8hGBvndFlg{MZy0<?)ko~et4}5uV1xr@$L_6H^WOu8nc69%y$5r&&GD0*`OAkl#^wtn7?91n6F>@yxOmn(SB>KX1=P>4LdWv>4<zJ~Md}*b^1CZa6)+#nEs%Y5U%+F&0`h5^stRt_x(AJQV5uYmPI7NT64R;gZD8-k8BuqKOrkhmkSj5Xz#w4+6AmHEb9N_4WCAOG*L!Iqk7bh-kQ2Uxd{5JR)GnoNf_enO%lGVd*W?ih?SZxmymP13w&U3+Pn}KBCGe1sPP`35)z-4oa(R>2$X$<)v`0kLQlvKV^Rl1Ca@YK27Q9Vren8u(~lK?R(2=}o_+Mu=lJnF_`LQkn+Fux%z3S3bB{mkEaTTf}k%LyGMW)Lp?mWMAcm5%jp?Fin!BroHAh1v|x2WnWDodvp)K5-GXPFKW&unE`>H&?yl^~)9Z1Bx%6O5Ec|K1PCQiEAeijK5>zo_B^FP1?Y8>=dcUGACZ!i!5I2=JtQA`X4eaeV2)#8?Q42q;a*ecw{yc6s?>1dwDrVkOL5X-;|Q07mH0^wwmEY6G_~W2>WV6ztqGKW=}*e{sh<BR@p{&k#6MmY^6D1QjZ^Wb^7e)niulm(2Eyp$rJoDqsN@}ZsN+L#wYRFOiZZ|qU$PT(Go@&Fx7BORjjS$<p<%Vqvon+4kjB2+RLv*G1Pt#_u-^^D`Idpui|JUWHesl<xcNLCU}}_)OkH>Ds|8KcmDs4fTb4m`FjwJRFbR2-syloa(F@@lRm5~O3>-9DQ4SeVX&YBTNGHohvUZ!l1K^hP;9Q)Al68JYWc?OGhW!B)x;aG#&9@o3S?}C#&(yLQCxrF<R4I@e|fJrmtryeZQOF<Yw{M4lXV5oMR_^@m7yg}#wmg<Hm%+O9tO?5LZ}|Y!W?i9aqvbuX0(|Gv9u9`t_w)<Hnc?$M=+C~QB-x3jNC6{*x1@FH1ZRGp0R3#!o_}~K;GJUV0waTjg>})l_JX-8$B=IrtcuVRFxu1H42R(!P=J<lgxUKQ=toV#0xv_v?1FYhre*vy#es`0!a)wz7GE}ozD(HdjF$3^wK3dAe4hcMnyy(Fc%nK?L)bnLHK<V%7e}^_L9^!f+a#{%?9liXvfw&o)0~>pW;6kWYDa#{%2gwcgvrbLsoMA0tAfi&x#1RS3{J#e38wqRcB9)*ImD;-+1t9;4;mCWIUDmE0!uXTpEArLTu@dBB}1+?lwg=6bo~D8?U+{I_Qv+(F%k4AS!?LIS_h7s#~XH1ULdKh!iDx;s{_PBe^c`Ye*n?^BVk*CsVkueSwcA`uQ4jT7WNF8D>bOwB$lXR3>I;S(6u%+rE*r{CZDK_TZBBNn1mP(}Nj7EJ}6+v3UBg!$}`<l1hcIw(lZ!kZ)e<i#Ax}kgFKr@C%OFzA(G@*>H|{)r(t8y6?^iw)T<!vchH1<f=er3n)&kp3KC_s^+pH#3py%f70x)f&76hkUf;hgIYdE#3sV4T1&v!tHF$<!c$t}@*}5+WO9GV52f(yCDJRUjA^+yHU2jW7A2;&7v}ueh1r>gtw|^`=%#Iwtm!B`wfeiIf%V0ZR&u#kvdTT3R@^kU2WbCC+}C27M20{ZWJ>q#(3x0Drf6jC9RLY@<8YQ~_|<ypA=-h=<uZIY?4pv#Re*FUMc+36sV9#(Iyj>Y37ntD{ZN;%(n>Aph8LDd|Ac*fZ<q4_mNXiLPLRexd30NLTGd5NDjN$g?5#Fhx-4G?o;Iok7c9;X^H1FAgS8vLH)cizQ7NptMrZ82lHZFJ9+BdRv{(W`^5k^ZdEDRGaYh<gP6o0ffIF;qjYia&VdqnQw4|@?YroO+tH?KP$QBK+do?Fm>;PeDKd|K%DBn)9hXtOz*wy+iS-r9J+!Po$v*@UpM{4SeB@l(U!6`oqFn@Yg0g%)^1f6r%_&T7(8c%mbDw#<*--Y~M_TmKAcao=mS68+KUQntM7sK`iC}n<&+dz77L4|ugCJR(`>RQ7;N9`wH#*yZ4FHgc&t7|RClWKk5u%!ddhYe!HI*<5Prs>i~I-oW#Hqm~ta{Zx0vvcPQ04S{uEbN&7%FVDRh7qcmJOj{oY*CL0VNT`Gkl_nLrXwxwcid!J??S_?*@_+vmP<i%0SQwo9oVW=bnL+UtvUs^LBR-1S;dz&EReL#utP!XLrm}%wl|?T*ci%t^i3M?zUo--zmc78bp?^AUfX*`?5~Y0f&|((NZY?H$zq0urtW0MHLE2Nu8b7_U^BgbKn$I|RntKVDLV-PCkZ4xy5k;rn*Im)dI}8p%6CY~vJv?_Tu#Ejl+Zlz=Si0nhBEdht~*81A#yD4>N8ljWuX_6n(GOvb)!ZvMy(1->Il(rMX2R5!-Gss;R(7bz7R8dh}N|*L|U^GvEcDDobsy3gNwcD3*)olvcsEE%y%CW1=Y6x6s03GR^6-PRVD}cbvsT~vLP*+fQW2<1~i}U=G@#G;EDA=hFFW;7YFmbWk>~by^E_Vi2CkrrNw?7goRtiVWo-nn*OH5{$qGzbfUD@$c3UCItVL|s`o`_Mkn4AtY6aYE;>xA6N;FS%ddV$XL~W+molH&L-*rf4s*S90)ob!yyvH^Y&TKa0D1m=wkcSJJ#J)YFz&JXm2NVw6=rxYWtV+9SX%c*yPMZV06xr$&C^9ckg#3*<A%gPW{uaYp8+U8Qy{PWaBV-K-89684xbp7>qO2fP~<W}k$s!zzYPRz({0b}-I^)9bsZf1jS*FIhT0R(<jZNT5?_Pnvt{*MR`9|&yzdth5a^N$CK1;4Bf=;u4XR|K|JLe*%_AW-SiDCxt$1K=k>dgZ8>-NQbrdsP!Rsa%1-J=iZ>0YBmzdo1l<$&NXl)8pH9R2LUPLH{(m~cY&@4xjr9u7FF{&5!-4FG*V4eR$!-w|x478vJflE(~gkqU&U!fpGuIj0O{|C)6SQ;J-_(LENvfrT?giX_d*I^KH34W}ok*dFYaKMfr3m=3pg7}(?{jUeT2>^^H{NHB1RcS?mbQR`tj-m-c0iw%f6ixZk_2~Q|`0>J>?Mh^mA^_Hvf21#cTdPl?`Qsxku|M<@EFf6v+fZy??J*S1$=sI3Ov!c!Kms(y#K&msNx$F=MR||y@g=!x^t~dZS|Kly2kTdsNv}r;j3(Fr64KweDf!(}(Gt8Pu1RfG0$BPytq{w7y^P#JgJerI;y>H*YqN)aPMG*kaF86jDF;3iBx4I}Ks5D8rO9+40M#&KC2iabJT<RAmd*Cc*@l1MkI2Yz%sS6AfkL4!qHAa6f+A+#h^d_RdXYmC3jH(IB%GD&Cf(HJYZZQH+AdgrOvr?6{&hVdMvws^z83^L2<7`}YbAFJ1Gl7GD2xLF47R&rw3g1CPl`V&4Q4089?5G&v5{-54d3a9D=q(3%p-|}zIRn3J81$uKS%?@geES6)i1=mPO8j_W0P>A*4)`&K<=O}EK3AG<!2LCDB@pH^_;p*1vpx!lQb1so_VA7-7OXV{JXmX(90AK+T7>6?4}4sUKgMyz{U^j>cuVTP?zxVtz3M>wD}dYS=w{(FDpw^zEj!A7#Qk07oZ|2Ks^f%`<#CGD^ID)9!dOwYvR5(O#`@1<i1+@*e`T=o_TGOz(wvEom)^p=;eQtRK%tlKiU__b$`YAJpL1Je@A!7&S-xT&0%#j%{@2p4MabPZ(ySIgiv4IUrUe_X?qYs9(3p6UAgS}pwS(Q3G4SItcDBU0Iv%V={o$7W}(H)1jxt|5J4IpV47<mktXwU4hIQ3C{-Jfv94ku5LQMynjh;B4Fhn;!Np!ofsF6}vtpt22#OBRm<%cYFIAeS5hv=2Yyto^wE#PZrSdjV5(bfT+2m?o`tL@69O3k7K8vzo-r^=B`uq5`tXK@@IA^*BMj(9xAhP)AQ|Nh^&LNBM9%TAE73Z^QLdo|)`zU@iyOvTx&yeJ<jJgx9TA;HQx~5bC4_>kf`DC*&Ol%MA{)`|{rX#r1e`F)Uy3_zfz9A7(lY8grb8ES#)uP*lRs!=+3AQkVT1Z=5IQMGbm4_Dr?V;HlvlF#1UsTqww^q;}Srg3%@<}0t2t;k-M*4*zWR^4hBmax?ft(sQnCN|8L*S~P_LO2e(-I!Q1Hr=!K>COjF|+85z&oY7@L?ou)&f0Pr5i5SS4k&6x#1I9c;=nS;xg(`_#VOd))eqQ>m$=TxV;)Arl-pCzy&Yl=b9?=5|jF|wlPOqRVBp!CG(^Vd`=U<L9BA?=-fhIWGE~z<p;J2U^JZ1gDOFKl4=dryDJyDl)>^QGHUMD!4p<wIT!+on5;Kp?K~S1T>v#S!xi0J+-aW*`C#oEY;&i9*#8TH%u?m$7ofPMu{_+|V$S`qX*zXGHC*A9YtQ=W9|BWnv5m?islH(0FYC6HoWb2Nol&IM*i6C-Wcvq9xx#=LSiiktM;)Xn>6WBI?DP_1phx>?sBrg^oN_6Q>y+Mt6r)?I)~jloRD)V0sv-%Hx{$)vvNp;`NQ*wPgaj&3<*#CJ-Yf*jIsj0g4LtQAqO2iJ0!|ak&hfbZOe}j{LqiqDJMwnNUvXzP`ZgJ<lwVuG?&<KNu3<^P?mxtCyRKM6clYb72b*Zp&5Has+XrqprA9omkfbFENy%SLfi;n=aqP1oeFSU=zI#z1ykvzKe&KrJ$g+4;$xE$or_Hi7ZpdL!HFRc#+%$8Mp3)`h8~=)Jdn5r~+Q%2Eo`@!YX=iGknjVhjsC%hhfIv~Fxyn=hf)v8N$OZPpmL>r&2mP<m*Bp7+*TZTUKQJR;0<1HKG#eXGei+BjO*BRSCuAj|C%fxu?-u4D&Z=&#kkZ-5yXpIany_vPs@IuQO)g4`%z&dD-Q;&=52&jAp%4>lGokvOToCQLj)-3V@|@S|^Najq5O~FcuH`A-qLN(0KjYS!En6XVKp%4zZ?-F)2}JSB5&Z`Ed1vIfF!8IZdb#rREn~z)Nl=#H$w^Uw!O_lQ;RPi{8cRy%iSJs1I#50KI0n`MZXma1X!@sjA2I;%rMl4}=>SkSbp#n)IJisNp+kzysCT>OirXQV`Otf|EwXntb+Y*rwFcqwa}l~XX!02dK>sqM2?R(`qT>3NN_ayQ5?y!%@B~Mvs%7<H5k_x(DEU_th}c7nsRhBI#gq~k5j6{V=y$-d3TYUftUr&dH`6n-E6bB^X9Vy>@S(uCqxQiYDIB8CG@6odA6rPYFn$GAai6U$c7_Oms7>^P`AnigJj(9t^{6X~i1af+dHAJ<bZ091Q-V$zFkb}7fOdr~6*?G6IS>|Ljg+Lp{1(O_k6Rd>6b>c}r1kD(+ZE^<6nkh&f(!COkQga9FA0e`M;k3#Q%Q!l_+TsmGE9@tEh71x%Ymzi%BNY#kw&W0FiVZ0FCp<%dN)ZIua9JU5otTVENBI6wU}b_3OL$y<EJo?h{cjVAAp8bpdXpo{$hC%4Z~1u%41Vfix)2U$2>(`GW`n<QInpD<g_Lu-S*)?P`ZwdJspE3J+===oQrB^>5#a`e{o|>1vSA)Unn@T3<)OXoy8OK>9mgAw|{ZY+zafR86sI!g~S@W+=ygx`Bb5C=;-xRiAGbvFQLW~a-o^)%w`w-1J_MBjDA{YV1a7Rd-L=lwEvK5NM+qi6Pomu#loWO8v~<VgtgDJw2yTm6r@6x?D6w6o{BBb%lZC&F&ML<*@5TIt2h#FhO6Uh=UR~3M{fzvGPdcNW#>XVVOxV{)UMPO%mcCE&ig+%f0(;RuCt`L@wbb1k5l<8RlF0ee9GIp^~CsjFChCO#*ti-xgJ>cNrBR;;#Q)>I`+LtZdq~zAz0hU8S5E(d)F2`P~=FEJZJP3+xJ>>#@_ysaEp}o@Zl1}*3So!F6Ur|MNJbGxLK+RDXZW+9^PSg4V~rHD8obB)S5yL8`&D2QD>EePNAX>E#&2}#i8<>X9x&xSkfKigLY6$?+t|GJGzyv7#|R{2PV|Kr{yPR#d!rSU4El73+LJ%LeJaf`o6WbBD4QQPS}a7<+U$;^M)|?{fL4sv-6AAdBZ=G)<Pxx2HSGD#m>akr{M|u-)B?g*CaxXCJW_F42Bx%#?0?SO=`V^o?0~%qF-aIhy4;V8>~UdtYAbSfn5)QM`SKdh+Fxg2a*H+zY(nGysatHqJVfJQ7kj0JWc)VcMhr(K5apH8At-c`ccp%k!YtO;05iDqc%XSQSb>l@Q2el#O^RjW-kHGN7Lw6W6^P+acY2gM(EFb^8~Q&1Sm6uVQvMe`P$p!fvC0nkfR*n?w^f)T;tVuEkX>5G;S_ET0=uD9RR4^r=A^cO4!pEaOi8`Je5wq>++-h6c$4`ppYJHUP^W1`kQoi0K?P_ejqjY6)!{m>n((2eld2j3$>1y9~e4UgOJ+iz(GApT7@O0nJW*r=-QlXA(@XbEQ6*9kKi<jLPL2LM*m@Af*qiqg^X^C_M8b^l;&KKny)d)t?f=wqd>31JpSNPE&xZxoyzZm&>u5u<l)Sl%QkduGq`+HG^aE39p=cfge}D=UpJpM@~j+JlI7XMnAA3xZY$Q_`G@qsHtLq$hK4njq)l+>75QTw>S2u@E$xl{yKuSfqVn{^SX#C=>pqBFbdM$?vt3R)u^ns5Nrw*3e1_%r3jUPT*Q1NOe}JFQ*T~^*R0|<P)*OJm?8U#JET=Usir6*pB=Ho~gw_8FXa;owA`6zr*6zxCeZ>HCxM5Ac2!w5jdd6{cim~~4PlyL{J<$89g#_UVCan5;1&+rsj@otX@td%+lL;0rj1+Ws!^iEk=1xdNy74Pk^QW>%DvP+Qp;Cax#~eN>7%fxK6+(f>{Z)I^uqkU~LqD|*gw5_ID{+=T47fQdaTA3J9(kM<8|0IEeL)xRrPWQ^aOiScDnvy&M;2o|&`W6!&2yAUoniZh{gBTx2uH+t(1s<lvBn7bP02WwvlmA@F}@c#!Atl>#D^EntE|)#UU%~6h(DtcD$($0c>X3;YGv6&D9oy(H<aW;flAI*)0c7>lVXa|Bcy2btVY<iqvLO7Hk7Z-wvIs3+E+dPRc2y!ysre^MrED|^9+I3n?Dp=Bg~+%nNet-X=QuRru0hoUmUI^(8?K40lwthv53~!mucUl!hmHfpiK%<Y{1ohYYn_0{c<N1VGuPam~GRl6N_rwh6qTY#Fs8atcdo*R5DJOGxH-vW@>Ic97)t9wX_zWX0tf3p{6WIbx~TW1OsLh4|OeO^F1O-)M;3aXK0(Pcl`w^VW6q-f$YjsL7Qw(lZ?#hoi3-sRoVEK>)k)k0edJawHP&YbU!!;CE)Y5NS0$+nD1E^j>lotEQ^KcX<W!ro<mtxU?a1{LKhnBD^$Lp1cjBohPUIjW#0y0ORP*lU@#-ZXRi<!Tt^@=LTHzkwupOG0evZ0pu^F%WZ;EN6DYH&jM5BC&?T}JD{}?{`s*2i?1&#11V$(*r*Rs){%Nh&3=%jW1(=-BOVGp$e^+c}R=d&szT(CY{d)_H!2dk~JLV+=KEz2?VKnx(#_D+u)!1-%VE05Pf}jh^C@2+HbSci<OGW64<ZK!)oh`cDS&YQnEB8d^N@v^#>?5UYO5bR&%iF0#g9u@F3Z((6rWtw3vaNEg`Xy&ewIy=3RmY-RE*h(09Z(~<=r^Qr69t<Pbh4_iF}pGw0?rq<ZhC?wL!+7@!aE68Rg!qv(Qh)gMx_GoonZ6af)4iEWYU4sq@0jhIjiHq)~5`%2QGLBH93)3GOL!1M#qZ;jhyen;n<ZH`z(ryBV7YCnt?`3mskEcfm1R2QU?ZXCNd)=7jhNX)JQaxbZTey20B?ZMJqm|t4h!LyNA5zkk~`G=$Jd+{{a!g8~MrfVb9=827izPHg5c*FxN_Ogognb5fD>jb)+a2B`$@73h0F{-Rl-4VL}RNscRb)&5$}G#EYR<7Tn%!CYkCmxKu<<hKF;SCksl<yetbkbUtHGJdr~5U0S>hIC^jxpoT1$wszRwx|YC+r2A)}C#K(s6&@ON^;OfuReJOqFR<$pthRtU^dSM{T?5aUzIS8i!z(dQNL?C0#lN-MJ%kAXnA{pr=U|kas`V(Jc01RO<kL0Y5ow>Y47CM|q*!SWLU7AWX5BAYQ@nmP@)c50!WUgnoofNKmkhc|gsTC3-<&}=N5c`7<em0U3P&=R0+f`XK9FV%M+_zuei$8LQ`U1l@}QdR;?qIo5n>x$?(i)X(m_~+2-qkNKCC<%Gw(FuTQG|B0jdp*Obtqz2Z@HwUr3e7W<hb(VU$t;wWjqZArPtW-;xABP57>uqY2ssy;<hp=*>mVn3P;eZ&*D@M?5X$)D^&SD)6=3N}7SU(mqsdo=7k`ES@@iI;uP~`BJJV!+SlF-Jwf}OUX$8oqlAKZukEEtm_<C)w!e;IPK+-^R!IC?bY~=YM~QOG$^7fz(|kDSa=^p4$xXKWT{f&RIhNtZSLzlAQX#I9-Sr%JvnbK$@E>Z;YKqQ%a1Xu=M6CVuTUY*-d{hp8~UtzGh-SQ7U_9|<uY4){E0j;V?7QVn+|j*RV1O+f?YkXt;8<#N*#L%Ewr1d+(tTD)l#|d^N)LG!qDk^#)cfhj?to5P$e)E4l5E`LkU6SE|G@y%5KU{1=Tk&D+@gX%oK1Obvs<c$9fWoVr8i=$KMzv`)>$~2#Y~%6HM)lc&&~uH^DAwS%Bg?rII$i<s7s-(myJ`&@RiaU=QP#N3e;JmTykYVyN{iS^or^9tG1bBe&>HdDA(;8`OYpk4S8qMym3pF4Binis!`i2{n39xD5isilxv)k1{w!*@q77QvDI*ZYY_gN*x%*`Q27a9I4hXTV!|ko(jNO|C#tWCOpT09^?+`)<}N#ZO1qgbp91C=+qE^b+OY=n}}kr{t)-WsZw4jreKpM5+gXxMaUdA#}x@uzn9{@GV-R~PaSGCa_u)rb=EUZ-qP8z(x&CocZ8_~_A8Sy6FNveaK;^z+z(&*qi-&j7ek0XUwl&Mzr>D23c<;|!sIDCXs?n@@0QZgG{l+%TltWSuPDEB5&e%aHQ(ncyQL=aQ<b~YqhbSmbl{r(ZVI&lX)mLyWKMyuQ#sD1;vj7dHo=MhBXCx5!7+q6S9^`km;y-K4-m{`<_enXMIAC+-(_4{!C-S2ry1=07hhlvN(BeDH&j7xTELc^qIa+hoZ{F&IofGSXXVD+v3td=K$6S|3RfL`F*xm{3;Y^)AtYtxuK|qo92#qtG0y-}Kreee)R(bzFQ!Zm8({-``5R98lfTdV-I+Q0D1&9Bl)8a3?W?*G%7gI&hxsXKx$@8K4Mlz(3fiegsgVTk3^RwyBX3jZ3*`0sTVj$u(~d$y<<Mw(e98SG=OwlE90ZMBpFjikc_rdskKzgrkUrHEu&lJ)xtX32S_M(Y)-d5=T<HcXu{yE*`${V;z&UGL-ro<r^sq5xoTl!CP9pY>kN$5n6biykF3;Z!Omazd7RRpwIm9diNeF64HT;1EwDMJFtIS%ie9Wgb#RW!8s*cXCpVpe(B%Czz`g>5cox&c5F+N(zH;f_iJ1MhDcXRwh)7uurL+?%|#}lgI_v)a@baWU}7mFsiH+_i&+%HEc^IZ-<Vs+j}m3sV-^<gQhdM+|z<ewV{pyRqYiIkug69N6`M%F#veQ{wqNbNmRl0W!+tq0s(n=Orout=b`EguZ?KT@0R_C0PXQ1CMAYw>HWF`v71Lw5RMuRg%73g#N;^C3waKtsYSNB7uGf1xyQQW}}+rC|wFy)DY9D?IvwP7y^M4ilA_Wy6Z&erA60`=*qAHK>z-m7?(qi|)}#bil~LaKxpTQUC@cXogSO?Z=a^U^J6BCekNmPE-ifx|R^>@b$dwIkWICj#XOUgs)g#{@4OhWXlTLlce}2DF6;a;ij)??AOYOWHG6^vIh<Vp28^R+?RY+?#XxAnD4Da=*ICeD}j(UP@Uct<&taaiil~+*MF{=Es7s8-i642{oid-&=HO@9}$Sd3|IH*foWJMcqk>R3APR^*12j~O@o^=<K6BAV2&{PV^L1HX2Qc+=c*kI^j!EyzlE?GmxZm_;073r4^??cxe=jU&Se1%x!jXRM07GIEUQRCb?p^Xrro=RD-IwAqY@>|7>X{|o<Q6l1KP9#Q*A%vu$)3UInQo%)Pe3<W27y?8FBPU{7Yh^bzH%LAEAREnU1~SXagLNKZ?J^!YrBg36>1<0dq}N#jS`iZqZ#RKu}o{6sTF;jfT>QD4ZOp@J^Rd#sv+JbL>5s$B9I+`m9Q}V4wFW#Lppc(VWWZ^2|mzg5|7E&=UVt<WlJ9TXl~on58Hk%aodnFmcIv3H~r(Olr4AF`!WXs^sfeffLzzeUSkycy-om1OP@YFy;84?~ZvxvFX;&;VCpk`+*o>S!4^Y{GQYh+B2_YN)pqlmsGTC_V&}tH)F4H2M`$t!EdP2i6VAXrIqr^%nZxB3c6G>hiz(Vfni#}mw{+U&rxWwvx*e-GKp{%rQH?TW0bw6US(ZrARIKdu-IBxD;0|D_zZtQJqUCBmlhIjt5u&4B|XA&VKZ}0G2j|8W){J~uLI7jnifG{fi%K$5lFKe&2b=4OVReb#pn4RxC$5ai{i~`DDY`fG=t6LlV?QRiV0w_v3Nx7LOMdk%ZV%hovGhDEM=x=zV{;ltDfp~;<JSU^uxat1;K-ZYn0uFvYfw=;#cz^sFlQfydCK`(-r*HN&ZrzcA9e0koJ9{bGS)e;DS{<j7b)&-eRpYeoBQpU2hk@YnP0I!9FUJWN&|qkvphaqN8s5zDy_lx1dFk<`uYIU_(Y=#tXcH)6>M(u<WE@jG~w`Ay%E*#1K-Awveb)++mW_$>1P@m4Km5m6JH@l_Z`tlZ&t#Ev^A$80Qnx>gHi|Zqa1(D&m+kQ6%b>69<iJ63o4*tiC7hu)dT_wYv$!r&%oYH)nSCF%nEx0W;n6eg_3yx{dxqaU>^duaEC)3ozOsC?Jj<1seX<F>&YIr|2701cp`{aEuu<i}lIdj1s{s>V@YeRLXI(#h>)gzthu0@&%C<hZbF+8=XD(>i?)t!O%2$a9&hGaS-=j3iehsTdT-S2|oz3H$<uzQJiOnb{qSo9Q_#Oqb-t!VNbX0Q?NAXP6E&|%HL~%eE!+)eX^raWT|m_K+=_AbV0Wmh>P;IOM4I;j0oxfZ7BquI+A&bp(2a4h697BRlozw)^n&e<N(;>)*i@hJx;4#x5>Q0vUi#WH6h^fyO_ys`DClsq_*K^XSZNq+N_a?rmSYOzT$rsc<tf{aHFnC&VsTz5&JHLKYx!p)BPg=xAwMwt(afau<4V#Q+0XV-A|p;$2mNni9?<0ZYV5cPXi97$7@10J8iXs6e#FWkzM+Y05-%GG*t*E+J1ZXn6&*|0M8;gu;m?H-*Vu~Xq^nWfh}u?(Vv6CiMXKl*Rau@$v+*K>;e?6&`Zz%UJ89@S4ce2JtToBAR=5gWNLHgbh8%G9RBM3B}-CWY_mmiV=Oh{#M#p>r$<i4quV$;F!9LLH#FjBume9b0kx3B;mBk;8K7KGf#C6=e()3I?Q<e9Tr$0C@|G|@s(DZK$?u}-d{=<z7^reYCZ;>qAJu5rUt*ku(VrBds#&a-y)d&fcsNK*!cNs1jKx+Ph1@z%Oj+S+|FHyEA{i~Nn8fYSoi&)vsG1C$5fppW`nSQf#?<xzL``4yOm#xcI_5YPVxX6H43agTbc!`!tEhS;E5(Pq)Dey9X61}!(n@Gt_|a<h?>Y6v+~x&SjA!@*%MwQR54D-ep-0)220VPXcbz(MEcrt-JuFS&7iktydIo}Fl&r_J79F!3Q8f5-A80)i+g}=YgppQ5FXos;*WaUB?pjk)=1i|v`C9Z-g5vj8Y;<Ir?J|izPpH43!k*%+!kB5WL7v9n$R6LPax4fY^S@SSfXckxr$Am%4|So)*FbZ9`b(`iyR+9265{?DoQ%J~lJVI$<-x~0MY*B?m$z_7%_5_mP#VG*dLW2_W~EhL0hyaGp&xuTvLP{d9_GfzpaKSoP5~wmTxLuRsEBn@Y0hehlPqw$ZB?&_pz8U^4r2N%5hHPV;xvIg!Y1MYbGMO$s8sQ%{GU5yIKWFa?J=--IoV@s>?PrUQ+bS+#M%Ie3T(R277RxS(+=>D^ay)$IRTfWtBr+JT;tFhvKyV`>P_Dxc41lQ1Uhg5Ne_qfT8K=%y35nQg@+{XaBq`p;E7PFrRh_*2NBhmg6?vyQ7VB2|9^3kZ~Q6$(L^sM{#0=yEqni?2;GWp_*o2y`OO5(%BDVxV-jUTif`~bp$SlT?7Iq}4jRp}xAChEh-%;%8Rr6Hzn`@=RY62?X87zj2j1RP9EIh@O{3$Ov1!X~1zSIa+yT>9rn$>kmc!$pD#`GRK9J*7!c%!@DD!ugBjo>?+(AIF@B06g=$%Y0+@jj`$p3YLp=JJdC2CpnPTR1y-*Kq3LII*#@#&h9ibN7+6>>za%qinNt(+I1O55+ZsX=#j03`nk2yCo<s$*>I+V;ZExoi+U=W3!M&S5f*qetaQ105Q_RW|`b)BDN#t=cI5XSt@?DlHq_&?TsW1*ec=b9Lekd1{^720Hs$U(T>vXQ@dD8yw)bwM`cAGvFmki%xok=vy!%xv_tiF*n^^>2;Q5EW1_q{Diq{$_~uEqEG%I=V1F-oFnRjs&#0`|KV=!9Rb@r4FU{6u)YBw8djh1V<4pu&5u&+djJ$%+aN~BDsQ&eg0&H%OzH{K=35MRtKrV$+n^?}5^~k>ILWJ1u_e*}0v0a&&yMWjZ;{S1{2~fCF#;O507{@Yikh<y{U0zWgv1#FPv)o9^-dSjh}~%u<XwuQk^g9^5Q_h#urWA>9i*$dEu^Sqch(=WYeCG{%tBPK4{?XkvS)W6fz?Jtm&X&UG%<w+$(+Xu>E3*HUEe6DNh=b$9hgjWstBr_2BdR{B+#4<2$8ilqcUP{*U7eDQ!dK5Rl`Vcw5iBXNylAj;WE>9{Rs0h&74wJ4xMjQ<q-1A&@)k*`v)>dKNFTfm5f_Boefe_#yGj%W!%==4`%J@u9TDM2Be+_x$32`S7?bz`kQZys4g%NLx%+Y4{&f|11xvNMl)k|{^pp0&45-dRg$G`LQ_R#SmAzC%-FJUsmvmXb*Z&>7Fl9)U~RmCMVrj))XTW~*_dvxdZGDaBSAbq*C#VU(Oj(>1Y?L*M2T=8A`AXPpHvdd8`w5GwHZ^k-M;|V^f<DwXA|%^^;%qI(_00sf1BB2!yq=)M(T~aym5w|K!(757pki)0GA4#5=um#i0WVc2*Q+iASRg4<|-HU3xsj-{9+w5$gopan_;Bf7S~A+CA`lBI@n!RrB+ZPqyXxLn3w{1O*6bcM(UhonmsCsrD0(&B-iLTU&?cYIe~6ntEmZ!NvjUf(_3Yje-rfq^Y%{KB!|+)o1>LBWD(XadQK9BTlr@@O!$;fbJ>Ug5Szwl$r*QXDE`pYZaH-+5>4A@w}@QC)I;f7rbODXPfY`Xq^31Z_JmTW$uP*6`SoKa2V|9|v2k1{!oPk}PVjURxm})RPRbwacWHkOV+1i#_`U3P#IWtK<MM$Km?R;mOVO{lF!|7Bmk2sm3pz$_T6Gf!xZWMOONeTrL{pJ4_0GN~db<d~y$ddIfGSfhriT8SK6GKW3m3?)BxZZa&hsciEeI5dB{9zY+g<?|F%_*8&1vPfNya6c1Cl7a2G$sANNUGW)=xp_?woBgh=w~M?1+-^?>0|^O9A?<v-ML%Y?NG36n=o{%nzrSX?w(`GtEwCAdKP+_^BHJ#f6e53qhawmoqU0<gf2{uoshcPMan}alB)s>bGCgNkLUbSI<q_Z)GnaPK#DP++rf>R&CGHg6%vggmUp;enY1*Vc!jUyyJc7Cu9pIdO;*Mt+Gw5U=tGlqvrM9YKkS&t$}vcUc!oWJyUQ3C~M_=f2rFoky6&MJ-JW(_FDF?_)gBtp@b{2s4lrVoS|u17^<G`bkhPW((5Kdv@E=n5HDdUq!9tz#?iQiT6N4wl`+O}U?(&a)3##=8DRsOx_H1;u~mc{Ttgw#z(WvNYhRX|w9pcCgx?AP8WbK6F#*+wV};ipY266Su6NS1zShnZ0?KVQXQzHmrbEpLFpc)RUwI$a^8xBYJ-aYVM@QOY>TWnnWF*SV!*uZ$K9c^Bd$a^@4q5dISjk^8WF}>+%;6yk@%x1F+N8z>b&yb;NsBk2LwDRAjhb&c=7Z6V)L$aI&S}eG-D(qE;uETdd(0F*gYUm$CFZnTtzRnTBKRV}NZz{R4eJ?{*~Bz8`_tug{zA9Fq^vxE8LLZ~o=Kg&0HId!nLqYDQ5B&7B~{tF2>JRbh5_(Fk^K5W3wk5RB4x6Aewo8Q7tJn?Ce%>^kq<PWkQ7z|-w1HJI0b!;$@jq{hR(0AMgIfnd{?K)CQwT7!jpDc)HhO)Yc1XP<zUs{4W(E-KKm=|{%{>;C<`Ze=%sZCwI_i^0Qi*88t%4aI6=Pk1$<&`5<HF6(@``OjWdx-xe6GEhvfOl=Fr1wYLpkEIKdIp>1ro=8i&lPe2x`)A*oNw-D&Dqm4=nyAIJ$F|7Yb7+YNWo_8INc2_Qd+s~*h(0wF@&fuK>~QV3xQSNeL@LT5lKqnY*YFIE5p%@K{*n@{h5j9)|sjkKhPYIqm?$3KqEP+2p%T6Ne?S2yKI?!@6R;p(}^jq*%|g1TfUW+m9qqC03>eMIpjC^OC|ulkMJ=@<o$!;bbPp;Hwo|J?j%mUgDC88+=qBgtXG9_SsVyFZz%z)+a7Y-Z4h#hT8y{)9G9$t#I?J%1MMJkNG)5apE-dPt0DGEuKAF-)|nS%v`oYoU;DY1Jo7BYD241a2m1HLi}hQ8a5-A$pr$8>9#e0#x(~sEX73Ufy5(X)&h<m01)A%YY9`@?apgN!*>mB!_EIIck=P3k!Y9G?>YXxZaY~-lVh!J-N=J1{>U0*$XU3o>;PeT)U%Be#{#4z^0pXGkZ3M1nk&KN1q&1W+s2AMI8Csf<)Dr)7B{}y#eEo;+HwqIRdxgC9?qAGlrt@?Hy69DZ`lO>I&f|FOSE%+Q*)&7F|tpe|n>%Gi!n`j_Ez=Pi@C7KIsqGi9cI1GO_PGG^;^ROinApKp<N|Kq7MLA$Pbq90TgIXAhpt?9kmL<#auKU;MJ+pbLn})4=k31c2A5fey8{do}(11?pf9h6U3s<B#(hh$ty|#48Y6pfa~;o?shl$G8;p_Xp}!=cuBtg-WJ;h6XU}NpC@V@LCexH454>u7-9L_I7jAR5H%m4RR;~*%&W1aSx`D>z(e6!joQltOSx)ZDB6kofIpyn9N!5@z0I&OHn0PR-d4?d^Z^1V*Rm_e>eu7wCS2SXqE*&$l_pnw71CO3JrmFitTM&sc>@QX%*#mI0|nPsh&@&B0ibHL&Gd&;7HLQ^$N<-(=gM~nD@w^S#;xAE%eS&9x4@7=X$fAr((IE-QCIxWsx2bL(VF0adi8{FLKJF>F%1C_1g5k@&zk}UhS!akvwM$8vwxC8>#@Dmw$4YaH{ujI_8WxvKUHBO%^Kg4&fefAUK`ue88LPf!)l!g0mIjZM%6q6QP)1i!4&MYxttIJ&lcK$XjvQAV~YxbKuH5ZjN`bMx{~-+GD^pnH{|!_>(Y7SOxK~^aoBfL(nIQc`H$5UNH)my@-AFB8Fun4@Nz2l*55;T`Fdi65Hx$P%BG1Rpzp5z+{aorwVc=a|uga-zHW~|Afcsq(`zXG4F{Fa*1$73QB$0W}<Y0pa=fW@DY+tgrE=e+A08MoS9(QF&5kTCJQbh*UA`gTb$93*OUZWQBM`!CG|<s$_$j((EDEmT$^Zou0XlpO~D!}c37et7Es)XY84Y;y+cP@Z{c?RMwnSBV?0<)f|?qRfH2mgph=Q&<$iyH<Dfds*W9kuJTFdL>0t#+`XCX-o~ZQ$cU8pHQ@jnZf;hjQ%p$t+%Gj&|hQ3Mw#n2zJ8c5H!0i~@J+bQfMXlHGsC0gnxUpZt^=PorU-ArNRyQu-rGDJd^JUx^m(x;z#8XRH4C*1FZv()`+<{ftks(m1BW}}Rsm?xoJUr=hVNs<Shtj_XZpn{_a0-XA6Cm+Dna56oth^xn;Gznd~%+)8aAHF6RLVvSn4!fS@CW0lckYoOQwK0{s)8nGx6%>I3)USjrNak)TE!RDd1_bM5RHHW3>JvhJ{thqi#jRu8Z4}%~)tR(Ke6C1rjzx<dxpSiugby3HAFW23Whj(fS+*(K35%n(q(4xIqLWx|l<(;e3m5USjrej|m{dAb6T%z-s6(LQ1agkrlW?{eG=Pe(y5*K4Y1>Vk2UCBqmatgEA2{DKdg(y5FE6lp4By{Qe3ZfQo&`oM5V}@1AH2<@QX6q1vE<&*!T;;4=Jwp-wm+%}5l4hdW!(%DDZ15SmDDxaahB4^gXviq@OIv<4&K^-E~Ik%Fc;)(iZ|wwGtqQ!s{|{o>by;LA$H6vbPIBvTt3iI!8_O^BclDJm{xnT1k@OU;K$|Qoh9st%c5QgD5!`drL2y9ByBnqmdPLpus^!`OyKFXBY|6WpV%zM_ZE|+UhPxX?$3fS01?CM$7Y{eC4n-hJO_MJN>odx!5JAAw6yj>^S$of&u!M_8XW9Nj)mkk`qFt6NX<P#2SN{7s6a#rtpXhq-!ezGk&V9imEJaJ*2PDnFrIxn_U1uD;<3{3U<~9gwmv?YHL2~B(<P?uK#DQCl6U7h$<Mh;`m{eN?mf#%_Et~11DC7vBzGS-2uRy%i#lpZM^-kb`s&;`et_*HuiSHS`X_{QMo~#Xx_i^S0bmFlX5!=-K9|eA<WVl~+5`yvs0LD7WwqJK6Q{dlL12l|o^3{>QbqdS@U@)Ym(JOhc>H>l+}<ekPf#=(>C3G|nro_EtWJt$+1<QE`J&vIRa^l}`=`2v&>R!T!=Fbx5pKXBAlNRbsA*NByv@V{)&o?3ctr#SWU5x|V*r5qXJco_ea-9#R!_PqjFRFY2&lYlEmSp28Ysg8yift<lqTz0V2p~Y!!&JK2H)7U=NUsdG6Jl{Mqc_Frcn#0WOA9pB*&-`v0*WCltj~P?#G|Hu-J3%cw-f!<G*r%Fa)+R>qv`-EFSj|Cx_c$6POHNtyx#a+NLaF@vi$|+ihER0($X4)4=rx<?qvP@kBf{sZ~Wj0_^LeOsi&R!8!&9x|%4V$Of7GY89+~!LX2rO&?n7#ROl_?y4GfL65O^JYJ0u^@%}>*i-?A=_fOh-VCN0{wtOUqVXzOG)s?7r5y5JL#fzJaF)UKu~YS;(CKrAo)}SX6cmS^n!yF(pdODlNUtHIk5<-rE@1s2SewuAzchn-NZF!qIOhI}CMnC}7~*SDMMNJcEa+E61c$bSJkjnX6z)td-&%8_k;|zB*9`#R!yLFT)=3*pFvIQm0dRVSXoFG~jwnaHX1d&epW{wq{c;hFj?rtpityfvI68(>MY;|t9~87(Lw*BR#O*)25Wkfyz?QtxqV(_~$>3*HM-|;2C?woM6N!G2@%;aU)!z#C`?i&s62!EwaMJrkR5TyG0IthUop^zH#HUk@zcZGPA4TUqj@gsRxEID&?GAcpnUot&L+;AG5lkQkpbJB+jCKu_g%c*F&)gj)U88BvITKM&U3yE-4_yB=(J(bvW`IrTJZo~-UAYmq(&*EWSo$RvDU`?sRzg*$<<gR<W9@ADJkmEbo4}m^(yBNa%oU_ft|t%!YcT$<#alEqo47P`_6p0ywt87(7h!uy58HH6Egi;U-rSD7_^)RrtBV$Uwg~F8;TzR)b3K^HQdg$(m4oK(kE|vgN0uLv?^%40W_~L$GfoZCo0z{bZf!ofV?3_1OAtB(iAicCtQ&>;QjV+U?KJ0sI+D-6IyOwFuW`)})d}HQ{a8>~xQ|6juHFDJQTEG2^8nr6!4sSt7egV1*7zK^|6e%+QB`3&>(Jl`UL^Dr0_Old9j8QyTXH8ko8j(*g)Q8z_PAqnM=OKLdcTVL?L#Ns8K|LRor}0*V(7oy8Ot5qSbJj(Y+Uk8L>;bcoPs{ds6$5L=ch_!7gtfnT$5_JantlkO?<q(=h@;0ecT4~Kh9XNCDv=MsHglT64^e07ZHkcBN_0&fh`ctxMRQ@UZ;fh8&T0!h`?#dq%hZb^0>f$Ndxb+%T|pRl@!_G=z{u7qM^FJV*iqa2$utr1lCOh<H-AHC10r{T{bb(8yVfj|LI)%ANxUwxZFRR{=hB)m27^XseFa&VPt)g%88)ySj&>@8ptJs04z)=3ht=KD+cMSWE<=VZWBp!gV`aBH6u*%DIyp2$9kXDHUrb6_Rn8o*zEAU*$n(+aj<o7J-n~dCE7mnFX2ITD<ed+vwjDLx-=JR&EqU=L9EIYORDYVKg}mqE3}m`yd$CHMhn>F7f-6X<fKI;Xm*fxZ9?I2fN>|gXZ#sAAF$Gib4J!i@Z$6)5tO&m|CXM@OhH2mEPLanqlde~AXw-`U^eyvlr$Pb;?Va2*uEx)b&}i=*5ucBC<+C>Oj#<lu&xq>oB4Yb>?DGf)AAa?fUtl4YK;k2qr8h`=}b%c2xQ6k>*qY}^sc!OQO_(g*Z4h^6ERYv`;%F+t$GgD4z6YiPKvJ+S(-At@WL6QeRGIe<1QdqWA2*8pHfCnKa6O0SoSp!G`KnWk$74BRaf;on7(Vn0k&lQ%h>Uj5mnKbCs1{Hj?jIZ8{H-O-OrN7S8H1Le?&$VGbvgKXWh|Of;c@^NSh5>PHcVrl<@JUvz=MPnITU0z7AGY9P85{NQKg=$XCtPC&P)IWwd6Q;&!uO3oL6c{?tipni1hh`5j8Mg}VN0s#g!g^str7rC|9BpYHtoTybv=jC(GmD>#?QSHUz}YIo7{T$BrEmTx(bo-YVaXkj0E)yw9(;eA8qB<HgPa5Ra#oRxeGCmbp0iE7pP6K2(raZBKP#45E~O!jnaoQ6_Z{?mYh<?O8h%nU`tXWing=5@UsJDDbP8t-^ky{nNsLp26rr-LO4QmMQ)LS7kApBLH{nfrJ<d4?m+#-B)(;26{JHe(RS$kPJCia+p00+^67MM0k=lrmXs(P?7f3QifIIcF0N3DFziErTw{J|I633iyL$`a)@N<gQ~aIt`lm_@i~aawG8U-E$*OI5`9>Y?xulX`|-+>03npAuu>@j{={dwdu*u%1FTMZMPe|2t|!6fUepb(Y4aWq-?maSs-|h<FTj;LOJHO`nJ_-2TYAJz5*9fpg>!S5Ab>fy;H};Ci$4YU!4v+<FVHA9R~3z0KhwU{<a{iXO;Msfz+mx42D?X-9%ZMTgtwsV0U1;n(K|`9ZpEmRwHH0eE_hZ*77QVDcy~mwYP=W+866kmHhci8BpiSve7Ab2s_#aI3T}sT9D96!BkO_PJC}Cs|Afp!AWlyFmVdWfc_>Q;{v1L9Tafufv_QGmx0jLH#ym}`Bj#rRwBsvL^dWUm@6o-@oT9k;c#H)EUTR=TfVD<#KCdX0@T4t6xOA0li&=47YPJ_2!LfFrP)c3r!!6<3sR$G>iyg1Fplllf!f8eR{v<>LQZVrWZiNt67J^On=ln{c5`vyt`&`SMdIX;ZI`LQ4~#6AHwshZzVz<a=>xyv&i7@QRi7aIimxVj8JC;?@p8w<V4%=}xP*4}i|iaHq-Qo<L)5<fVOWDfM+@*A42Fo(s9|PpX+L^oyy<n_v{fKv%57PKJ!L36LB!WZaP^*9b;~(;C=QM9A=X}hELk<dMB=OS%E){xJl*W=i%--;-(8l#iwJyDykoWH1~=9*K28@eeLWwKvFQ9Eo_n3vCRM*RN6I|0u^zR_#EKIk`M1Edo#GoDn#4#I^Gqt-z6*9k<j*td8IA}3sZ@;S80a!90Lx(D*%ng#T7<VzfZvenQC~}zSmRO$zyC}%(T>m6mXN(E=29rw07|R)-iMR)bia<_m7Gs;oUQ`cZ?X<F@Utv$PNWgx^q}WM_{Hr<(h%GSX^>_F*JMYLsQ9JG@q_A~t&xt%)buGWcr^Ml;yWn_)+d?KDq&7Pgy`)PP0_-teKwq_p79DED*KEV5@PJGxDoW!h@S5ck1kcsoY+!4^G6!ZF{TS76fKVm?xYHnIKi)?Z?Fk=F7e++$vheMKEtFs%u5beO{#UXnCg}@cuN;8lB4zIS{Btsg|^5fw+=D*_Qo{xkfZ|)p87oDqu;dO$%?a*x@_9vm{W%zV9G?f*xp@bdv}m=ErbgMj%-GBKCV+2E^6Ft(_-AoDtQ7ejGQMcWYFBH&&r+hj6wD&$U}3sVDv>TrP|gUN-}d6nWedrVHi1rmTyCu5~PB6;1Z#E{p#k|gK~S%8gHyA&kTYG{*S(ZsFb{G*=wq_zSnPzFoq&5Cafz9CdI0F#W3xu<0}rCLtlDpcW@tam-4j%z2=mWcG$rgYW*O>U*!ldB)z(7`taU63Tf7=#m1v;p*V!uGOUPqJ<SRGXcCa$Y*+<|h9H`Xm5$Y0-s2eeGtOzFG%7S;-R~2Cp%8D@&4rJSWYidHW{LSxR6rU2O~CpsU^bofTOggTg#btBM;s3B5I&EGIx_4l=ijJ_`Pm|plJnk1L=N$Diwv6__(7eoxd6QaQFeVULg+Q6cd20&9Jx8V<9h44d)D}LQVF%F&3fFjSw)R?G!6*AkUG>?j;3_5Ov(<{7|r^tq(|KFkyBOaQK1$bw4ODi^)JJ5YK}&^pVy4#Wf{+b(+PA=(Z$ZoY@Tq@@x%RynEw#FXf`P=Iht41B!TIPbZ$-(4QkaArLPd<_`Lf`xlV1+#7U}P4Fo$y!SA3}crLwPh{T=5kvRBD9;$zE5Ri9=URD~{D~_#l#1l8n7<H1FZF9R2Km@oE?M%!R3}XgQg3(j7h#v4>*dpYG#6R8AbAWVKMXHDwF|`4)gUZ(~?WIi!Rh-R#2p*bYKCeXcLA_?w<rulkH%eeP(U4?YW0^9q{Daf4oyf>?4I^(u8L)BasQIDO-bZnF(m(|UHSAd6(6)`)M7m8@l+RDZCYwF^)6@oDP=*o+6||hhn{pdBjtN!R$jGXG{kHHn9P&9QUja4ZMuM$+yC3DY1pk0N0#T!I?`?|{C8PTfzLo5cBQBgF`97dQ;i}Hv`B~!;PsNO6{hyQiB=S79hr@gmTBTBVSggN&oPt**idEO)a}5Kahic4Nwz5pCUE=7;r`%9o?%U%M{Bk(8)OrTaT9L-!D<-eOAUyP!<uJM|PS7W&g(A5VJ&y_*8O*}reY5Yo)cniH{LkmY=KOltdG8#&NK?(SNS7#+stoQMgRfk3b7qy?t!%a^EFZhGniXxLl%XusOwCLlnkh0TrV-PrCxpUVXcb)hdmS-Gm1AEil&0wvac{|bk)q3V?nl56WUR@!e;iNvx!Eo--_b4?xtT#q=QGTIjI6C&8A}f6b-OU-wzZ3v8JBth@(LXi7DuSU$7NXtU2vDBAl<m~G4wm0OKBOodyTBgf_nIeM+dqEz3=tnz6B!^b$0-~StnzbZahNtVe-;9{0=(1Wry{6ADM6@^$*>&*b0N}Ne$k|4w1J=Pkbi26f8}E2avcsFq93f`H*gj`RKYsnMY6bcqkb0P>xDk%?=xYW*bpe;o)3fo~hQ{a9N0<PVZh@6%qO7f`P7OgIv)nqyelKR6AWW$0<Y3;ZI9tcSRrDPG-Y}!6Xt%Jmj+Ta{TIza7!WiLoUS5=_<NyW6K*D$z~n0&8;M(xiLHx?H=4~<qn5zVdB@3xe;3tg5y2p8dcy862g!_{lJ;DI^0`W!8`O`i?DO&0M56Y!rz_Bnd(xdTSAg54OCLo_3=QUT~Ip7nbWt<<+)>R--+vyjHx@NSY}NTT-|}ebwYh$cdT=y6OYp0#4Z`-)>dE2t$m4&b!4Elyl@LJdL%~JkDF9Yp^q_+G)M1m#N5huTL{u;M=*PlMhFho`ttojL2TP`QNN4e@s+PFTE4@wJQ2Wm8rRuCdKWBhnw>lh&2&~_6T&LMujS-?%65`5jwz!Uj@1_jl_r4-KI8XY(wI3IbM}Ti^5&t^e>s(G0=1Y!^dDT#ewIY5J5bxZL%rUt<jBr*H7DTmhSVY=#qMx}VB&L0Y|OIGe4z!|5f9G*izmFEPRM(`h<;U}R?U<FCo&3C42sghojm>v>qM$3`jq)>EX3S046j)*LgXCG50(hb0tpqC*s%r6<?%b)MFiDC)y14iz0^mHfQZ>)cr?QrtnP*8q6#0#bx+DP1>$yKhw+WIm4dSxDLFigDX{;0BM9g*QhA=bZF_@~DeowmkO*rtCD^sAChS}_L0d|&d{61)nGwMP<X$mB>-Z*Qpw4-?R~a$gq+GPIiMOI0kb?(`nOLdGi^;wc>)u6vw;(|CAuMS7mSbeBbi=s$9&pRxixuxLz>L*6SXROt@BbO%;QAel4Fp(*2&gt}6Ln<Rt>M?dgC93*Stj*eCz~dWG_eJT$*Y!0FV?boqD+%n<hU)C8<he~G^QUhtDV2GWe@wbt?lV6Yc4`O%Uqj`TZYfsV3i@R5-xoE;j^{T2H0S~AtSz9)8rr(V;eXoheE(q(=fph=#Z8iWd?K0g)>#}Z2d#`!p&wL2eR?Z=f!^ufWsqO?3A0VRjM1<)gOugf0EdyYCh)EeLY_?Et$I`|L){Waxj0jA|Hh$=oLE?!E0>g8*qRw@D{~45qtKuzPV9A9&whhLuJHR7VrGLI0wbn44$9_cAC0=xC20f9sz+y7B208dn)PkEC_8YEM5kE9dRnfvD;nFY}vrP73v3DD}o|vKhsKhJp~GOzZ+)8r(CXUH9fs@c5ZKr`W<o(rc+gFsw3zsnq7Oj%gGlOi{`T_z*?4jO{;o*bsQ<*qKc`LH)0m7b9-gNgm?~;|0lUYM8u$b5Ez~9mrs?zb;3thd>}&U;Q-^xkx&zWk&I8|dYFDZBfY$yeTO!-a%|*9yLyUA<D0Fa?)nyviNNcB=@J=R8RiN;Xr;SL0bDGgglPD3(_W1*^IPQTS%|NX-E>G~g=J?-s&OS$m}U^_T}hGxgWs<aicfaqTC?tNHJI~#ku*i_ISMn%>6MqqX-!&P<8yPMzy=*hoEPnMhYlG_-Oyrms+_>||E;ibR@CV%t<pO-tcxMqBV%|Smq6(EK;*>_@|_a*uMb8qi?{gdZ&F}Jji;G6N^mAFGJO7Ul?n|;%N|kUNf+9L2$^r9Wz7ECFpfE8(A15sZp8^MH;Vq%iV5ai3|fL}xsJ{cyidMk?jZ>aKdfp5X3jUeOijfse<X#pYm$LP<yAFwZ`LL<J<Y7YS)oHZ@1V%EPX8bhE8b0uzr^HgE1f@krEHXj@&(!1(C)l}p>#I{_CAP~t7sflk&IpHG<c|L8j4!<=u{j}#}U)Old(WkM+0B`^ci~gO;MhnmOTRO%R=ht^>YRGAX0u0UM*I)GUhFqoH(G(XhGK7jexC)X%A1#Hcq7hv{S+n;FHM(<3o&#sAN=`Y)p2wp^jX+<-HLv$)1l6Q)gn8EtGlCfSDsqlnyU??Bo%M4|H+}buqPw>c%o#f{Q5*d=dO+dHvF{Vou`wze^n^?W!$sf~~Niww@R0@L^ES4l6S>FlDA|^N5gYx{QrpO4aR4Cf&^C-Kk_Jl(}zCBjxogPt^`akPMO;!{(q}|F@!WxX7H@QCDox?9LvG<SwWQQh}A|WQ0YOrn;P+=r7&`PcMLql<O@RhEA81xDk`h%1u0idx7H%gXWySOX)5B0EN7DnF8EhYSaUbczB@;_WO`$E8(f>O;(#9#~LkY1ebU-fF!gRz*>W&Fh%2n){LJhzb*3k_ZF1I^U3b1&>|-CVNjg1D?~GZewA$UgJmJc+KFb5F(N2bsX)NR$ZQG(UmVxWBu&+pUc2#oX@#NF3FpTSwrH{6u<Ax*r!m|#0y*19i`l8-=hKKr78*H<mf=uFBNKG0=SQ;&?9h^~ISA~5s341~5<H={b=eWl!HXh>h+f(bGqOQl^le8NlUUKt)=`4$?jk^y1uCPM<;>4zV9-H?nz%qono$4S5tWf_SG}C53m}7P-xBlTco?6U*WoY1Jukts$$<_lgh}GI{Q1#Umj)BTJuB5bY%}#RA7aAWfT=stQ*y~Piff1|h4NxHqXnx#A~l>hb)|GoXo|tpoARKXB^*8MEXtc=>sQ}aK(gX#HdS_seVQ!&Ju7GS2AdEJaZ4&9Q5g~GCYo|C<thQ>k|o|h#mc2N;@U~#Hcg3i=MiBMBL;Rb+InWhF#2~1X-6Jt(hTD^orK*!JjIGClwI?b-X+{no)i=xv<dD(Ru>EdP&uluR@8$NHB{H18VxYDgl3g%K#>;bIlM}UqoVDj`i<bj!AI3`Y5a+TYY1a~rTHZAlAke~_qKgw`CN0dXz8^U?p*FvW^hH-UkzxGo7E+?=V_}IzsRO|Xb6&vN(?t)&_8y*I!Xj*HUL&=;+$1;W|%+s-Y!j$(5}^85SVb)(wnUAZQ>!<D<*yM5=wZ^jfUH))TAN(P^=zGU689xG;-M@YZtyJgnCpJf3<A%wnyJUYl=H-6KPTYO{j|cTOVbB_L_=M@Tlt86b#I!;6<AP&)O7Fap8A{12lsY@S6YZ82~b$IGgHpEuSIl0ebJT)-EQ6qg)`|iuX5?0)1YR^KI9zQui3RpiQY?9wgOwFCSQ-c*6_%GDRHu9#+NRnsB(FKrdrJuUpI0e^{#c&$2A*fa+)Te9Y4m!V^JYu4x8Yd9{kCT#u<f^VhifsmVdzFSLI?_@kI>1gj2*qRLJb16H*;Zy<XLUfs6LUs|;z3Y$*_|7fKt3o0W~R3}l*A(FvE$URPVO3s_9vLAj9DP6t#5|Bjp-Sx&Vi$rfVYtW9#I7u4iD);HE%lm>Z<#bVoCbQ;BYMOwkT+I=ZX)nZm2E{m}tUJZWrQc`(_9g&s6GC1FeXGMA_pmcdND=csCY&K~48-_?JE<P7;df&QK4B?gLMCn*?H_I0<i3yx@x@1mW?<q>*Ql_S%jp=hr<yU3k=lY<!no{#k4^+F=xt#ND51-fB|y+{D!Mqz6QTKc=Rh3waPjI*S^OPX+fQ^B4f6F;VIm$KXU^43H-QP6Oh~NznQ5&<9LwXkX*P<a5zKG+cxAnzu-BGI`#%%%qJ30Ur$E?8`i(j1Jpz<IfowwqKPd9SjWD$E6%Ha=0WRyE-d}^_Y8_fpi0#dn*cZeWos@LfHRfw84VR>_uph5_j`#LQ3n>?#_nB*L&9%oEZzzvDD5ITceP71yJ1H@ngC$7l1u(-A!&s4LK|hShh?@RXi+2VA13xn>Zeq1#%3-WLc(R#yA%;@t1<aQ5D0?)mMfH`IyA--@ZR-O69jdGHsdhU~oSh_d)&{q&GxZL8wu!se%h<Nwd7VI&rd>{QnhM;7A1~qJ4dZ4AAZWzRCBab~7=F5V4dQ9kg5(Oc)uy_!tOdD)f8RL1;|NKzU@w6JC3SzJ5CX+by+3ABK{8Sz0tOrpBctBAf{xl6tk2++Z)^dJibJzV@}tm&HBh@qo9;v}P!tIMXvGHX^4Zol!{JU}?wDUcxZFez#q{`x0DtVJ16TpS@_(NqKY&dEat%oE#>RgjTQgt2)d|rTT-oz0j|S%H_Tgu&^Ubq<uO^2a>)D{MyX_8V2XBM&(Cu-qf^hblN%XKmg%e|VhR&%-p`OF$G^>_Lp;NdS+V{fAColxAc2j#ERUXkQncmvZB-`H73}EX`rziMw30Qv2`!l_1@;A>|>;`=I-Gpovin;ja-E6B>+s)BU6pPG{)QJ@^HTSX0KzW1#q=_00zBLU4thRw-YhZZfG{KzaP>=S63{4lt#7?olyrRoVTSr8ytE7GJXc_w@jV7|aOXKbI8Xs+582c)u1yh4~36R+{UYlU#)u_T46sKkfokQl>LaA}C>5q6FKMv%W6gM{WZjnnBgX5VvPgCh#unb&zcJ}+0i&jlW7Laz7f%h9Dp6=D0lmMQ)M?{K)bVX)WNsVANzXY=7x;5e;&QbxpIkX$0=qQs`C7_c?gryio-yEKS?yQ^T5fEMFY5hej<|k5`@7H1BvWRb?b>A&ZHR2@3H6T>)Ijh%RACl%4!3Sy_SdnZ61m7#>e!3h!OI<2{+6EKGqCCN<a*_h1!$c+mcJ5ZPN&mAM1-hcle9kWz0V~vvSda;<+3D$Fg)sy}ZDG~IWw9!kLG&i@Ncq}x9l8O$aj=%4&)F!{jRb>rMyKJa>IQqO!bX9K%LCixIfVmKUR%1_Ip!noLt)tdx3cqOE`}dXAe99AXBq|g9XD%D*{jNl>!$67^0a}QAI*<ZKi4PP<#m#Il3@3TR9kC3)lCZbFA12@V$Sz*sZ;HQNYf{yrrC$N6pcDK?PzVtmw|}Swg<*XVqt_FeZuHAk|-+C=!MVOiW*Nk+%3R@%RK%bHjkGYklc&G!i1tN;!`p8otHpSqyWTY9>lEJe^TcyhmJf2vDG))Tj{7h_Xg(!re}#bo3Bb6eW?L5xXq7$W^#6OB`0|Kby<HX(Cn}lHb&JE^^`2r2(2IJfh&P=d|{zYx3Wj6P|fSmz7nmH;KPCP(ZrNxA3qf@Z`oc#py?iUy-xdQ*^ltm93|COVJaTN%ir@ruaU+KbcSbQu{$@pby^mh#D;v?)Kj>>pHVUz;0_9FfE@0o!)YX%Rgd{R9gzHThfM-ml|Zl<&@8QYsgZy~3v{Mf{E3vG767W|c*{FdNpKj&FGZLK3sRxzOR8?=e#-M6xx_so!bC}7kU><g^hJAx`%fggJx5Id7OMb6r5#j%_a0a$sD3)9PQ(G_+&!DsrO{}w@s7KFPSPmm^<rrp_yC4=6sb;7qCVA@pze-qw`v&)#G5T+`RJ-jqoWp5Gd(Z)N+p8pGV%YX|MG|nBj@VzE3F=JYB&X(JM=;oj075;nU;;I<nB=k4-z6cE_SXE!-N$V51~~r18sx7beY(^3HdN8D!eGTfVgWW(a9QY-M)|m0yHMapD=RK=?JW82-#lU-P!X?sS-AVyF^-vE<%floVA8D*;p4+i*k|22D54%&o_!FU^kag-FhBU*bGdj1@wpwuaFzObUsai`+(8O+FzStsC%NsS}|rPgBg$5?pR@fN#F7td6c5s&<Mf`FH5k_Y8ny(#aB%ZhZHXm-q^F1I(&fz;GB+T09JAcF-oV6UUP*@<b3W<)Z4TX1o$&o=*N$^6up-i;JEiecZC$2o$+%e)V*Z}5@?8M9?B+Lq-LM~6M-7bJKQ-GbF4(R<+hWyOtsHbAi>OF7>nvX+iEVF5O%U!r(*)x8u_Wv_!$c6B0g(HdH@th-oP{vDxi~7Vb)eT;`ZU}lr`EWm$$ltGr=!jCqT8h27bqePTD#F7Bn4J^KMg)@()wt@mK9xUb4Ys@717*9L)EcnPQMy8zA)uefOZO@ba3w-Xug`y-phG9?SnV?Tx;WWe9MGaIT|-odqw(#|+P=bdr<Y81eKNmxg=0TVd31x}sZFef2X@(Hj(~r6A%PYbcxvaGGsYvP*sHb>S*<0}Yj)gu$}Q2U6<9#sQ^~uMkdZD?KcUCu4G<ccc!D0^OwnBZ3*YlC@-hye`b-cEUj2ra4NG@rW9N9SoTZelbfQ)g>A^22hu&QVrKgz~M96w=i1KTIIO+1mgCS2=x~>GH>5-7epl}i+WbL<cZ{tjOKCk0!?xkI+k<=W5AZmPeT$9R>*#%JFD9)1l{+e-v17oQIX3w;Faoz-eZXQlSn?CDX1j8ARX@DX2pLEyh>-#R?G2YDhaSPiw{>l3Vd7#D|Ycfl2xl>K($(fWZMwzieAM%sC;M9WF#9SD3dj!Njz1^+xsk^Xn{o0!?0?(?w~ZdfF&T@8X4$e^)vDlP!b3;GM|11JK<(vRy!$_4Gv!L9B>hNg^}&`op}u^VX$h*H>DIxb@~WR*n{P%a0X}>rvcT`W>`~&aKD`JSkmefS^eU`T8{co+&<-0ji|rkBeMDwR%ka(x2P4Q)|J$Y`goR<=6m{RuK}%OSkqET7XPeTokil2*P{ZRTiVoB(N-nn14bJBOT^xe^-KtR=%gUOnMKx>N#gZFE=Z2ie@=C_<-2c@27#CpKSn@(K)vVLdNeRpB;`jVrt8Gk5i|TOBDVQbv(w9V6h14H`h^@VZv$W6_#x{n2X1;0K9B(ldhne9b@z<Dsp{;)5!&B8j8)v!o)?-2m#L3^y8@O>fH{FT!T%j8g4kjFuAT3&zmTghWdRSC%h5S~jIN>k6l1*Zkd^g9Cgqa9%3Gk?JDpA9ZuGphmy&)!YMN)YSUhw>i-$heSOnkR?h;Wx=3()bLU?8Nq&^lJzV>L=;ps`3@2)6IITPnJ4|UNn`c#puv_uo&w{?a@IDbAtLzmT}_1Sb^0*i$`;o~Ma$zuXE{miO$7<OubO*6tV*k^~pY4X^)!_3olVAh*-t0&A{BC$*Rai@*DW52r{S3=JHb$mcqAz@c30jzeIzxZiU4Hu_ygQX$M!O`2bY;#t)Wtqdt0&?dojzq|sAoC=zZp~9K$LVpj772{)_L!Hk{eneW*GsPJlrkK!FZCNUE8{=9EmR+FXi_WKHc#Jd!n}$cp`Q8eC|m$TJLF75vjTmI#u{|=)`*$um8C}mmyQ)bXJ<pTRMoaRuF^7v3wPjQ@b%O}1+UfWu&Ys~yI2MEk7t0I5!*e~<*Q(Qw6O68-*eVZjk@*d#H-Bd!BD^?MJJ*eR7YI_{|dRtaNZTcZbbZ_fJ8~i9`zUSDg2{Jp#C|f=Akqvge(ot0Ha}h5I=8g+ad!LVFat)g}4~FQ$XHMsQjex#~{YY(=ZY)=-~TzN(enu8d8bg-tvbv(bg!&>P}W;Lw!T=dhRC~?A3PTr}7s8FUnM=aUM?)1u6CoM$XH)Zon0kTDWORH)-DHFe$-DvS{_3eK(cRE1K>ipmzNQp-K3@$jARiB9#K-4d$s8kqi*ni~s{;!X9(E)%lgvn$++Loku=!Jbrgr_W>4o&hwDNjhX2IQDw8@CHcw~C=|^P+BJ{5W7@WJ07rLb`MF-KP^CJYsDv-i5Zj(r^sL`g?Jfe5zy?vQjBJ~#j95ia9Eqy&QWdbi+5M3ibVfB_O632)fAj&}^XqfIZ~>X80?I&wo5lBhq%|k*N%sC?HcKj2!C9sny=RvLXNMq9=}_kmeDhD3(c?|32C{Eu)UcfNE@`zn)r!b1*TSuo6x^4C<Ebp(#aIS3Q8^BukZ*!|DmxF*0(pTrlwY1zdVN(XW1UaQJnKZ%c2c?J#zo~hPm3vc&s16bh=i^QS2|}+jQ?to`o~$De4Kj4^LzgFR7)sRcPOWsU}UoAnaHaA4q4(6;qd^2H@3gC>h>|d6+8j~h>2Xi$}gJ)b)@W;&DA;#_@vN(_z+7*)-fz#YU`s_u%8|tz!@ZseFvNXkQgAEF@PtQyVW*h0L8yK)FIJvhu0w9Qk>zC2O)_)?l*5yN=ZaZPuUMiX}D`2GUgN9=i7nPFW4b6%IkY=NkYVuG>s_?EqD(los5IZ=ncjop?$j6h~d8QC;bR<Ru=3t^cG9i?WhEvBYhgE=_Zx&dM|l+9H1D#C{NzZTrcczprMq5CTum9I_?0bhGR%#pRVyq;H<&UIPd4M=15&Gzs%ceOf;t(t{+Dj$jyBRYVIX2?tX`>J~T4Gk}#U3YuZ%}oA!@g4%KI<Sq2Skn?Bc2EToI&)+h;Q9VPSwOW}gImk>*>$qIIs!rWEDToRNxkYf_E9e23VTR9Je2)F(+ox;qx6}4UMOH{phd>(!jRRbgQMz0RCW>0|>$1w5qiO~mVBOL#^qb@dd;k3Jpp7o6Hp`OPO_^Ih}49G_CJZnlBczqEPW%a~Ey+JDMJJTzvKvO=^(g}2Hzm+23WI7wZw*QyI@#4o7wF5V!()IgmE^|~fb)`4HEDI%3wj0{>vCELU*kUptHJfM7ZJVD;=-z{F+(7+vh@FBum~*>K8|@z))9OxRAuGP>mXvLr(3N!9Zsu3<!d(u-ZJ-`6N7khE6y_kXA6Mm=E$XmSw-x1Wj91W+d^9tgs~nwWYJ8qfQSpxqHMR97GAuBNHlITH`Dkrp^Mm(yUjh?_q*wl1;<%f(d0BGe$ywbIUQiNe%|f?b00)bG=b+ick<E<nxor=?>)GD&2JkDU?aC{Pyh)ftnTn{#fraP=PAfJDK*97#?}%35FO`^BMDuwR3lCFh2bxl7-j_G`7#iDu@h6K^h`CT1G9x4O5&OW1%IJ<rP;W>xNn|w5jO@F+`|hR1yMduW7briTycIbU8>+>C_Y9duAvW_A)IxGG>?ok%6EqwX7BKoPKpm0zj~t5Ne^xLrm@j(&6AaE)-Sb^`e!`1wy=Z_eE_*0s-i>yIfPKSu4Ks2461!@FpIz|u2@Fq-*yWSOPWj+ceCh3J{b@TAfFal<w2y5`(v+EXhUkn0*4o+<Z3Q$Ib-T@Q4!wCZpLjdS<TVpZVif;vM;{xlSoVcZ<4{u1le>B9VXGv+1v=#^5)q+8*ha&9#!=3t)k-C+mx4l@h_EAJpmyv^p`~u^#Zg(8VyjgwfcPESi98!^ypvdj0oN|((J_(34CI9RI>fmS;gDlT+eHgwLhY@g!%m`d!kbW#6d9&G%_0Zv4ogqE5FPlS5u(v4hQ%w~a@Y?}iMd#x3HMeu<rL*1K5T6p3+7;YEFDcrY>I;Z4C>4RAxVs-{fn~HX!7G^T%TBmH_BsOK@^N4<><DK^f4iHn7QI~1VpnJ_jqY+d{G}#tjaWp?BS+D>s2)l|9Cd%a5R~b){Vm~1U???@+@hHD7VB08IMCt76e$FKWTAbIE2BVY>Lwu=tQwh;9gHePt=hNV4*R_$c(YGZ%4dD(^IGKL-Qg4vRz2bkVIsP)!|;5KHOu9XwzebOslmEs{k50I@X<dwnm+VBZNA_AXp+<Cqm!$$0Eo!7e>fi!ii^uhM^eWG0Px?9kz{Z`YQH}-dxkTOqMRo!UFCMVMN?k(aSr-dGio0bd(|ExPZo~Ngfdy=QhWN=qThI`6*G56_6Lk;$Qx6F#hCTzus_uGX#!{l1GftwK!|JB<84e8$&^j#X3p_ZE<Y|OZiabGPpPvC1RFa#G#&+?%su3(@kDKpGaI~O4aeN_SpUn=TnlnV#BAy$%|3+?jCGnO)skAGBl&$i{Z_xfc6>=ZTU%l@vR-#^kg&sJzvslZILs|l5%E0CO+QKNbJLc>5jLvf9Up$47LCy71Ucb%0^Y7Zq*K~;W6Uu$zZUR(~my9;6g4M&<l8axeea#X@1*a#A)ff!j-f?mS$b&(@qXpAjWeXtV<Kd@zO?AQD(9UxUI6aR#(HcGB#gysK{!|pn>*)_YCS@M5Ei5!Ujo$fRw|=^5BiX$d}>d$d~2MrEFuN&Ksjgu{bKtAG5v^yU|#`Bz^s|9j6g}nXw8=wH=&RlLv+*Bj4R+(H+ojIW{1m$dAl+%yxSl$IHKmkxNZwUQJ<(ZD^(^n)FEhKT?jHcl3HRUkPC7Krx{_j;G7}Ee??s(c<S>Vc_B^P-lwaF!c>%q|~Ap!P%&14s3b|&_ac-<Q+7c4j`xm&71ZZNx>zYWM!7cGI68zYJMH=FBTjAaP-bkNaIYoC0$_gXvCHRuZawA$@@T!>+q{ifT)oRKGrb0_zVY0g9&68XH<d@`kE7mUk=y;>PTFMA7*`6;~M5edf!sE86_K??wmiof<)Y)l?ppXO2zOzU@>Se(1(gR9^@)x$TkS}SDl~-T^S<gBhg5-a0X=OCi>v+rp5WL{(~<ff!HwZ2xQ^Ha3i<+(m6&GlFAm@NMnSC`&wcObDzexVKv$R5j%uKsNEi*`Lh(idYw<-z{8MZcpit5X<9$VGJl1QDx&PtBaS(l;9-}wJ;}veb#olD#JF8ICMB-0>Wp%NsIOL)ry4Y_z^RbM0rdr<5r<PtB_#{;DB%MhwkH@_P@*}`{GO@6qfrnD5+WF++1c3uAfn85N6O2GKB8VIgwqdoE5~9hWSx3cxYOF~!y`1tc8Fm~OShDra33Z6Bb9DdN=L=M<3_<=XN+A6yLyHqnET?UImzLrp!bUlw!#p=d<+Rn^{E5U3!xnOT1cm6$H*rPN%9poe6fXoIL&`pv+Z&M4IPaXMB@VqpDqTDGa{t8TSxDsZd3y;s<Vm|m)cMo2{`ebP0|F|D{2@ibgT1^UHy_vkTGeU+iI0E;Dl!y@VV7~&Q4?S^)~zGl!KrJn=Z)AJFixPt%|KjH8TE=Pq5Iu`F}Kcr^_Yn2FbZX@dm86hk?7S#1lQK5@SedDULa?Y*spp%eG(iDTVm~v4_}U&hyn>T_@b~<x?pXtXaBgM~>Ah<QJubVHOE9T&hJ-m;0t2|4lfDdKLvpn#2Tum+3w)b{KmV#$Ofrq~U7f4yDOk_DNTs{i%I1=j5)DTtFRZx))X~uyr9w>MynPT6krq(%bcn1uL_>0T=7*9vEtlR6;|_3xfcQgEOA3^(9Veycal0b=|~Ckl>kq#D)(jJ`Dz{;tL`)EG#GxId}4!Vh9b2HsQLkLF{%uKiDXy6dkx{EHNOx9&l4sH`IB0Npt{v*HR!H%H-QDlsmLXyt&&(f?uNDqZtGaW+Uf-!xqZy%5=?v0FmW?24{2W;3870a-HiW&=L5aAp!4{86%)oNKiw+Y7d5B88479ZuLi)+b#TvQV27koE9)EWD^Auo93XP%j|`jif%^vQ4J_{1e!GRSv9B6#0v)8Eko7HOK?x&%9p>p>$o@V^f!4r#|FCXS-;u_4(LW+TIOrJ$Ni0eh+69G$B-PxFS0*8&M@hq)86hxZL09(EpAlroGx4Mc7bj=2m@UQNv#1q=qKem3!t;tX69x)AX&59@KwrTDEMgRk|*x}f36%V&8se8+05fkoS43`-vGyhQY@$SzkC-KE7J`3s2qQY2$wZV<8%Y{#~^zvFsNOowMn|J%QF;-AiITr%nE)$`-uAB%5?XsohYI!uO7l}J7#%r?~r<H5?8J{bds;q_+T-i4oMJD*$F!$XWti_e#IV<t-Ko>N*i5BxNdT{fIR_lUX{9)b&O>`s_5Iw>T<;-2q%VUsp#0%MYun}$6ys@Z=3vzJ1=sV(d25yV+>^A&fC?M1R5IC@m37^h{gw(G&7f5<r!Z?3OW~1)Gfor5^^7`>6o~9dH*H9-<v7<5*KfJs!y}K6pZO<&(Z|!A^;1VQ=$Fh!Y(m>>8AITyNrKHV&r9cM4(#r$?nTNvpFn1`EMjR#7r+j3-Gy<25_G#^N@7V{$~LpEL#Sj@3o4JU<s#*)iq65q_WW*%AO`^H++T(fA)~v=ly$>Lv&Dfm5N8lB0pRbq##W#xbp&=!niJfE<PQ5fOoP=L}aU!>iinTOuNYZyJrmY!JaeZo0@kId^<+MLuVSZSSQ@$yWyXXV(9p@#MBbhBmajSFTFC9g2m1v0Yq_`2sYEWsV5{Nb(+MUK`Du<>BF>2cj^!C*lg3MgRrl(?ZQ|%o^}y14nD@s|F+Z)MXEXh$4Ut3bme*qAg?8$u$rvudjMw$E^s?f57r)eUb%@pGmZ=k<VdI^d@UqpYobcckYQ=InNY0B7Bg^}ZmeW|iYb?9K@a~^d299mL+Gi8gHsY-yU}+F(_Gc!S#veK8q)M@%aZgx-)QxYpA%ybqli%w2j|bSs|`f9(6}0Nw+ILXww2bRW_7IyLZGcai1iP`>LC}PpkFAn2>4Y_PQRxb<>6SSm6+BUEz^o>USjE@iZ>$ozjzieL1UWoZf{m-AWW9E(TUl+$MMsk(#U>?frIIBjh<s-Kf<s<$+52EjrvquM3{$~fDhHeD;E(Jm(*&@BiS?MUt87?JximW+eWt(=Cy<x6SZM7Rozuozyxd2L;TRys$;h$r?YM$s@19;bt{<`6o8yd4gKKuccqK46%`(m=)}faIRIO%DSY+use^&QXbFc-N@@b+1q30D2wk8)Aa}L`*wCj(f8+Ie-O)GqV1~)2@UMMwAsnDM8GzUa6*xmQ*vuSv#x7)O9iwTIN=Q%5t}Dm7HCx2DlYN-tmWQ<sfQ1`jN@{>s>G{Y(RE!2Gn_WQ}+poVL_0vzWam>BBKosQX$%lZ~yA#8%R?m;V8;~d0@wYBe>kmlM48?WI7p%a=i0Mye7cyucu*z)4$s=}N0OI+mxXbs^&S0Eu_#|Cw261~YB|dU^&$8sX{p$>w>>H9JGUB&jD%9~RbDSMdW8?o#x`mM};gux)j{Czop4DdF4Y)l-e6e0i%UctNxRZuzY^4g!w@pc7nNiwS=eaf)W(YpOF5JNgC}A6W2M+HvaRa1;cnPvwqJk{BBwj%AG^c=)PqV$4x-0oQXLp%(cC7!b;pq?Ql;%3$7EJLV@>1}BG8Z?dVA2=Pyv@K?N)L5r4taJyL%cTV$hA{j9>`G$vsgV>Bvja_3hY&+^B)n3(&Q_?6~#>dQ1caP;*M$CqUhG)020Xf|GIY2RWUcs@~Zd`6RlcC;)eB?jDWVGgW~C;liui?JWQd|bcr`TqHka~awI$^*_e1}xH0|@bVsU0ikD)hNZ>5<uVZz>c=b}PaUr~vEZdPQL(v1b4Z?mU$jY1avk$uB_D7ruC%?JcL#T1LGdO2Z6fko-xNpzMSF#h^an}mOGTKdK*7Yrkh0|(vVaU;E94Z}#o|`O;HgBvT4Abh0undSj@&?jDb)_-oOW*9Lwj6?S8R+)q@l+JIc$_S@sF8@2MMs)~7D;vIebA74Ou3xN+j^X|U#7ns^pYm;R11%g&Y%!YOt4UXo`Z9-46Hvp>@}`I*_(keF3aLrS{KB2vUduFzhxV2CV!|=tAUkOF=vWxCUe)2a9CDfqvABKR0MgEY*at=R=P}o0c7lkt;Pa@2&$`nk#2wJ7R$jcdNg02bHRpEtQ`s)VMhrxI3!7fyBo<u^Zek;oij6wOPj22T8lJv``*e{**fg)j~GNq-7TGJ=T*hQrqS(LX&scx_t-A&Dfi9Xhk4OiCO<g6n|*-{Ohh_c)5f`x_9)!{ztOi^&hCI%-#owfcxqI~{!QQEfd9l|BAV9`%>kU@0B)aCPeN0~8U?o6bIPnbSg{-hgQM%MsafFEEd5ieIc06+QeF>Sn>_EnpFqTHo{!b3WbfnU6ONz7w#vPD{HjaM-V9vfbl(VSOeTRGs8B@uu+yv5CY-1stw74VUz<>k0|Yn>P8hxgEr*Z|3{n)9e!M-|&p9SVwUB>f6L_+lUT!xz2PIDU-lu%DRyiBN4y#`=N#JI`u*hqZr7of8X+rjPit7F?pUM75&D=*ZI}8>f5e+}Y)W`tbnlSyR;Xt5u|D3ay&BD0vPjURr6fp4tcqK+<sFo|Ze;1!NF9z|xO7;D-jR}lurJ@DW7d)7c*Qs9xAa@d}=SpHmMK5-t4Xz*(u(!GMdS4si@?ki5=t{3ikq2{x5?6DC0U!J&Pt7A{xS?ksI(J04EZo-b=qSXM#EJxb-S+fg75PEZssT~bky_CXwguMQsATfPYx-+F6JYXvxq1#=*YyRkzBH8LN@wE%J^ci@`%IrI##C{vqwKbuwRM%A34CmgWlm^9@i|mJ=%aUghyi+|3v9wC11r0u`3Qv~rPTF*2-pHANqw_bb?sFcKARPOdT$NSGay-7VR#kzJMojjJ3V1(KDo_W$rlDZ3w_^JdL^)mIMNIl<vZ1elsRYXQ7>&9n%(<AAAYit>>{*NOpWnu`bm!lGHw#{=nGQUNJHTJAtW+DpJlShEKA57T8eNKra;{6kp(`gYh0z_D@;6&Z+T3*1q~KZ#RqhC#~DkcCsY#yT{o63rNFjY?JqL=3hRzA-Y!e9&MuUT#QjpqH&NkJYi$%7)3t?c-MPr(CVyx`+(u7ZgV>an?J8*fI#S_gtD}#{`b%IS453A_P*;k~s}rZEa^PB}CS}`vgz<?p)as;)*3TsvoxAtq3AQ$1MdmB2feo7Gi3hKy$l{#Fkk7$j39HX9Fux9e_fAp~D+j~Lh%@>%czG<Ae`ytuC6W_b%_{kw%Jm=^SVbbxXGF@5G~<52ko^v5sEB}IG&%By@?_3>`W+_+306*R`=h%6P-4|S>2fOdNl^)U09p4?_8Py_C3+%<k$&eiQzL4Cr-Fkv#Mm4}@_c2g-_7Eljzk9Zzg0>CZNQ+|ebFjs<~syY3yHaK7tFzgGZWa1s&b3P{+(Ab5Wy@4n2m>iR|g}(OI>qxffbCBtfVtj{Z;c2SR4}#M1{9L%ZPYVB_u__zZe8Q!;6qsW&!|&IV^Gfs*!9=CTJvwP0(gyoP~PyPF~P%BKVT_c2vQOjLQ&B4MUbgF3#ywtXxM6+^!8!ro6||xwWE7UuTt~JzXKV9Ia{%GE)QGyaeC{80IkGA+C87ba+|31L>kY58Hb;at7aGxytB_;9l?n^iN5#sFfG)@5eTx?_kUyT@!m=Y^8%CCnpD_o{{N;HhV=f{}Re*nT&w7EgI{7YpnO-cXXR&VTjJaIpQ9atPP7`SDcu=5%FtHPs6<Fk*Rlja0%cCJy65I<i=2i6uXsEZ*dAI0VpCHeZ_h`vp;I`78^p)%Z!1DJZxBJUF`kA3UYS=^sJ&SiTu`d<!blNWpBDFwEE0bYpPE`XjnP3d<L?m)voAlcfVQ0W@8tP?rV&W6t?5Mwu*YNWavBmf$4VM=lgC!ysObZ>&rhBa9CjSz5&*7l!pGg0n^!It;L(}2NUuSYSQ`4WT$hl!7PJlZ%9(?GBr+k$&{^Mu^Hb6<*f?uWXdKffH97v$4HVy;p4?~VEY=9bbUo~JVFLV@0c|Sn)qJDHDooECHX{=Q7mb#9iMy%8P?qJP}y$t<Ksr}E4}<R+>@6)Yqrxs|CRVCO&8gX@Gi4%&`@@dCg0o^nSVYBg!~l|6ci^l2p;QI?CZVsN_|C~rt|uRCxpa;+1C1v$-Ev_mb3whyhVrWV9`>;x#WprAV=FakN_=Zvwn+6NE~pr2jB4C3{j_pL@D4G|KefNtH;1v;&uh3&K7v{T?TL4SY98us!vxFgk~@8wPfIcAohRV^Qdrf&8~GiEe}kyPY7tlPfq9wrsoA4g}q<7kblGC3dsyHh%u;hsrV9~uXBQbo77CO8fXA_-mw|mu{EHXwY=~Q0=K;@ZOs4zn^_Azo{1C=bT`F-J~j`hXNa~yFF!;WNTNs;FsCkhAr%@yJZ=m`^%{HKEwKWk?dqrX;7c7Kc<#+3h(~xX$H|wG5)9#Q|4@~1b1`hvxH>{8s*iR~wD?aR`&~d3!45K#&ds$+2*kaoRMpX);AFhSu)k8&A;4RuQi{$P8{T7mNBLscEv;fHx_C9t>(8{QTv;WE82d=rz_iFKWhdBObqPR#{Gn_D@=bo>f8e!r1;AUghT*=n64=TNz|5(%wWOJw$k2^vt4t~Iob$NW69~x8=Zk1XByfkdujMoC@^{%<cfW;lxEKF!FFADEZkOXnUF56sX}ah+OqS*m)aJOf1>=_8(&)@QF2^lRgeRV+bSZUjweZB&9C-)rMhQ_*nTgF%Zc<Fcs~y!ZbB~wI0NJBRfEIHaBwSJYx$PR{Vp{O=_?Sv>`T=0a#nh~?Q(ej|YU&NJQ`@TZ2;F8`$fJsB-EX9`0oQs{vu3$*$l~Mt9cjop6@@4T_z;S8(%@Qh*}+i7Np`J@BWx%niw#GwA@b$_J<AdC9~qqIgdXkJi17ai$HN@tKYfbl^;Y&3mObxpj<V}?+m;hRW@?%eb)m+&fpRhj1Q#*?dw|IbT=Ey~Eca4a)jsHFAY>0h12b+4c3MrVtMmF~SY#_MnY@%VQ}=~CFFqW)m(ChCv)m=v=I+@EI*B67{`Vp`E>xRQ3fAY+z@RVkw@I@%kz5YDl`wzl1roEdZXg0QDI39Th+nM}*5^H;DFLYZGMBBThZ;|EzU$Z$qn4sLr++V<ly<NX-^3KgiU@T3wf46(S)CLV3%LANfRB1Y%s^f90iI=DIu;@AGxD(^jiz(eDCbEk9;eq0n0Ha8D~<h^-B2>J@n{Zc;^-vg0IiWK<T$8<joafmGG@PE8uHF26x+|YG+<SZGQJYZNcPx+=0n*9*s!uvMW^gtU)jdTlmuXVVS%semnt6+?$I#?&10|901AV8VR4~jnyhphNm7}twUDOVte8kIj)?Ge<5jN{q;elu2{S4=jiixr9*eW)UJaXo8~_FFhRwq%0%Kc@nr-N~%$5h|tuQ{I6lIytB*-{^p==~ATZ|coK$6B1zVwMm9UB5gu)(@+`I?oK@)3sQdK;Q`1!hnaCTim#QW&COs{p<88=7Rom6!^Iv<`>O5lZb^^oAlpLx;l<cn+z|9Zd8q_Eq)SB|pTIZpfd?Uv4nVmE*3CINJuL&RhRRdmBYDD<WVuV*^a?(c(IYi)1rb0e1AaOvqP{%<`TI9UC=bq20LS$VuezT;49PDMH9iTsi341%;We6JyqMeW+vlmIaf&4|cFLYZT-=?i!b%QbXQ1Y0Z;5aGgV>L&Yu7SRB(2ISw+kOu!chbp2IticQMS<F26Xf>I;Y7+86T0YcYfYUm8r8f6ZuS_USlNZf`9;5q-1{iwY18U7G`LHz*91H=Wj_8~VoWv@$}q$VF9bnDJQj7<^P%@rtZ37!KDFwY?WG1r6y`vQvjhE4<C90XDZ?T*RcedE3(sSGg!l8%m|4ZcQV=`4nHMfx$(6&v?VUCG%QQc~|u<LAX7^`{@*Ma{2dKpDze*e*k^<90yfTDedBM5Ui+0ZEAs@Kymp*fRAah*P^pv+tY|T&s^87J<GQ21ooMRcrfWfrOcjP^i<bTaYha2gzZnF5D#gt8)A2&!-%;!ou_8@4_IO$w|hw48wSd2#<gdS|Qxzcyje?8wh2pFcO2P4c?BdZ0cQK^Pz*F?t2_LHABY`hMNr({?nV6n-v95EgYy%E3YXv8ofudwEWf7qa}a{seowlQWQBYelb=-gPeI2W-AVSVToi%XnNT<$GZ)fR}P8zKzL(*25S-5#inbsAxy5e+l}llx$rRCU;r&g%;U$ZRA9gUf~GXCV}Nwo0d~rq&`^NWp2S!)bcX}xfr96(&BoqjsXP@-y$1=2&Ce{PXD-}8G_{i-yGpG#&dtnIc*3nYjrxs`D!xJW6j73VNmDV3EX>=39?1<~o!ecE(>2E=BRb>viSkOPSA5@&|CwH8qv|BSB-M6ADCWXGk5}>uK5Og>LGaK=sI+^*wxEh<tka<Tv7d(0R{qjNJ4@T-iUR0!!nCY#<C|s|x_mcf&`ogoP+ro|W+RfUTxbbHWDjM$np+ua%1r1t(}EO-1UTbQWcw1mAd7?4FPMWn#*E>YVwT;eO4M@!LsCxF7m5|cekd#nkF=OcRqcOCnSo-@RG66k)t(i;fL9C*+t*g>XuzV)qp!vI#OdtZ89VM~?~g*W5gN2-P?Vn7A`{=&ee~q5N2V#<nTgcT)EVGpj#!6#20NzPNSRt37mFNA7b&7yj<ubtQMTM1cWq7eCE2eKMx>5z^-BiO-M8jLZvv}T{V~)OknguzHi#7?{9q~BTOUmS4Zkp`c(aRN*k25Trk9myH8|l@axSNA20+iDAk<z^3;sNmCpR`@57)X7RemX;Nv8mR^cChx4Yq{MZ^pkbt-B5bHr^lqPzDop$U?LFaaEniL=8>Ys`O@(?j)QeP~+NY4U8&v?$Ic3DDfO;>T_pAO<UG@?!e}-(GjB5;I$%QJqndiZE9z5kO(F_l}<CRq?K56Zps)%)RMKRhn0>S@Y@}c>W}76FHl7i>SAPf*7(?Y1NsdpJGVOCi>`^hJI5uQdf*yzhUxp|r=vq}6{J{Nd!_n(;1lBNtDbw<J)us*Up}j^dWJn#xR2nLlqdCJ?&6G_sAPKPZ$x@mHh+H_g&#g-94CI|9})eeA1F<bTh8{x%*SywP<mI7q1L59z=rV<oTE{pzZSqo(h=mp+ZgE8j8U5=L%N63fpHeifP^HkN{rE&xr#?*giI@(jOA<Uim2WGw}{AXXdQBW4YS2mRhkJpy(I^01vBBqOVXx3W$gF$y0!{do>e!EqEfKPMD+6I7}dwIw5D7znBuajlutz|-tAi>MJ-V7^`$LFat?HbW`;lOKquViF#GV3Rjdvo#Hx@LORi-?FGB<vCl71+|J|U9O13n(=@>c>jQA4cyk?x%ew_!%b6H3gd_m(XfLT%gi?Nj}ZO}X=ez1M<k^t!ZznF=OLA-mUdR-#2=VKszMbH%qpncHHhUC`*E1KYEdrw_!T(bg_+2b0R=vzmHe(m7x)h`*nL@wz%<t)<*GE9Q?QJjKqw)J@rd45Qc;oq9Xetu04o)>uuse9s4v_Gj8%q7gPqw$k*MCL9qu^rk!fZa+kMqlmvo%cO3X(*FpiX)dTlzi=@db(%=-@U~WuE0cS#ZvxsZV(1Or|?6h&_jhe{(ZuH({Mq4t51-ln<+OxU12Rq$NFB{Nw$JWQo^ecD!IiNfOXH^jc~X$KvnA8j|zEfqK_0Cwq1dRVs9~X0{D-@!EkIiSSdX2($q@lLu;|oA>AzE81F#H9}mbg?7PT)mL-tv1qGtJ$Qzt~VSA=A&<&iBC#xV_n<a-s!!Jt$|3lpan*2|`hh-7roeHll1ghGCl@f=uNLDL+12DyK9<Q9aoTSUfjlxZTs_UO@bO$-r2i}f?LG<hE02!%?5&WyzZCqPZ&5|o`MaoCEVnxLtaR{I|@>>fs>@48{R~&$yPpw4Giu^FK8zdGC4l_M3{YN@r1i+(YY={NEaBw=<8DyFxmD3xc!Geti3k>a5B|zj8&m~VGD<f`8?loADw~<Cc;Cu>56=UxhGpc{=zJvMDN4PaW7x^Ac8l1E}9S-glP8@|R4mErBg^09C>~$*+pGc|Eu;)eV7npJ}A$qOthS@@{f=afe(*;bC1a9EzXMgPqv|CGo$ftAZPuz_CQJG7&f(o9gP#<dz>!82<<p$SGAf6O5wTv2B`zNd>;Y-g;V_AHfB}Y=qmn-aofUQsLw%n2WU-wC6*XaA%_jo)**4)<uF!xC_Np_2)hz{UOYiU;BMDS5rh7Pnvd1KQdXDgndTJ<D~%A-4TYUYS~vDjdzu0Tl0#K6Gsl)EP6a=8$EzNosMkfjVV08Qkm%qR526-d{w>#-0xwkLOPG+Sdp{Y}Xgs-kh(;=TWnI!Qt~(aX<t2TQC7Ch|D69{;a+DQfSwPld5|EdBrrL--3P5U;oa09CG!7Y9OY*gzPZK4if>w73^yODlIW<c8P=egOa|s$d4N0J#9P0IkX9Y-}{#Go`oCKHy&q$+QSYM>%kMv&k6^#x6gg11FDt%kXEoErw0pYbcZpZn3qytj>RK&fpg8=*Zil04uYs)&KzP9``=^UfxC$KHf({Q~xWXZDePH;Ot7Dt@>=ABGtM!X}euc4oYEea))qIsHVefq+*=#QSDXP=7iF;k@gh*F~?Y8gnXmOLD6ppHIgWY({dpi$Sx;^9^cf_X}>MC?CII(9?2_p8jzOF*<kOgQQ1<vD1y9@hdhPdAu8AXSigp1tA+NV&D&6Fu~_P3u|(*4UQ5qC#03-nWs5mtS<RW{aOE_7ePIcsL%%%b71TpxD<mSQiizoR?)MA#1wx#`;A|rEFd~sm@*Y)%J=Q!bLCHnjM_3~?Qv2wnAQ6jeuL%cjoOZLBurMs^Gpx*VEX!)qO_c0n#;$Ak!2yi*_P5c)(ph@4tt>0fUJ;pVfLMA=Tk<U4bwOv#h4~ZLlR9<rMK8&>{)S=Ajp2FXa;hTen&hWs1KK-Xz*&p5QmIs!jgy_(GK{Zq^_6Z%OZm8AD4e+JZm6p1EipzSiM&xwpD=A5`byMNNV(Rc6ir-%);&WO&JL?}$dyxN#gSMi^vLuK<M}qiJn$SonY5^#BUEckZ_F77=6f7nqFa*9_)z=+Msbk>b0Q!OM?5bBf2W-8=?GDuuFFEQ5A;x)3b#ETw+DIL765Wf&H|E(3F*~rI5@IF-PD@8*b7$+FF)gfaG#RFU>gaWN>qi;%@}0!c={vfwOFpLHWPvgGq+4;v%xTEpGM$<J_A)xrKrw!=PFn3NFz7@XGBVq>vp4wnp%r8s*o~hE;?-Nf-nrbpw-0ch|}FWRsQ48A2U~yL$9guiJ(6d#*MMY=lLVO-ROII9FLbJr!aE87PdTgSVrgQexFEdrSvhhPq(E!^hxn4)T1zpr>X651dC<7#5l^S0RRHgoSQ3RU75}hE5SwG-MbZR-;HNF_%esV!#>Szi_?B{M!`eb->Yx49DJzWdZI5>Z@zJhZW_Jh@$Rrr%cEu;&mnnn8nfC2kJ-4O85QDe?}G`N?n^<T6_fR(aw)hgjkE2O;{9sEL#zoLS9vV)N@sfMivbFX{ittTKkE;m_MtTSKNEq~9rv-<91bZ{r?$ZTJ(c~G`&o*-kx)qBaAc!oY)FV(?64Wx1ZeDUOeIoPB0;<K!h^}QTNyTL{-EF<AO__p`!)?M@d|uU=9Se>6V4?whm^vn=6c0(#If-h3ZMAN06S%_^(Wvc$#gRc;hEJ{SA-`>(*)b}*i=s*@8D$$bnT*0#pWuh0zerO+M5LI{uE1i%d^P?T>xiRpU44_0Xo<O*;+JKxv*wDM%1dS6r3RMNO4Q|SZizF!ion-PU;b-rz0b#eO)`VXbS@2cm#|hWv-<gJ<h%V&fX?1v>18D@D-)Sd%ceqWle-$vABudmTW=y4F7t_9;U8{8b+!H-5@KHv{9cuPoG(@lj+V6p)(?Q8-?<MsZY8Xa-OKzu)x@k%BZBQCMCfL&lt<#$had6H3yMkQ%BY+iQ0-6CP#p2M;nK+1H#rsHNQ5&W$Wm^{^{K=B7D3w16#a}*V^%*MF^y@c<GCafShn(sUK_cb2uy9rL(?Cp|U{L3Kjo7x+k>m@uPV&vgkwQ$Xy&n^GQ&7)H7{Yt+P<s1qO0I{)lierTi1v=NC_?6x;VwtI{+dmFKJfk13H|hUjzIFk4xLYL8s#vgEW!UX18Y%BeV;>$ikwpCYAsiQgUj4r(66ltr$$$t0m_`jv{I`4TpPg$H<sGUQMX%S*U;r}IBAa|@0;W0wjcNF)=o7=qyM>azC-6Tj!p6`?{#-zy<!MQJd$%eXe^Ai?E()gEFe4?@u;Ad!Ta#n5)1k=tQiFQpi@@j?(Rjybs6w&B<GB4n;0|JGOY_#%I2QO)dE(D5eS&W~LY!{JG9NtIF5#a|zVvQiI8A#%I>4x~gLhlT6DHdLSPAvk~=V^KDrcSq$94*!OH0?AVX_k;c!zx--mCU1Beofvd`slcS0uQ>^fl|R|l)hO*pFs;mF)Do3tC_<4$$F^vvakU=Urc1+Ou<piw_@qJ7c5QzgKFajPe7C<M;)pnW2KJ3{0>*FN2u=|9!8x2R)r?qA|C;uz{Foq$Ti$#iuvIR)7(v<qA$AtD;+0B^QD(-*H2v~E$%s3dNQ)QZkNBbPKPo(_5LKSg8{eiV<Pxs_x0tGuzDY||N}`GOLs}|fQgAlQ4X0ZGNd)=qtGAVnD5z2+Vd$+jW{Ff|pO=X!Zx-nd*kEI6Y+8u#1xJYu_BkImIb0-cP+G$vrwZl-ZFQHR(wg{QwK;?Vvg)xR@w^-&)W=&xF9`JblcM01X&wSr-^r=}0A@hFy7RUBJ8!KNGi<c+zFHlvnf0%+mUhD$`L2>hJt7F9`DBr9MVV+sw7v)4YctfZ0X<VWhNEdhXBf<L(loUvz%l^XjEWdF=6lVL6sKt_TajEw`CI0`iAgEQR-Vj**ouoRuwDOnnIQDEf;d`5s}!7MI>yH%8_;RKfw?B(*3PcogtRf$r|GD4a`chhgLMfI7H+3E_zQc%qmcQceLwb7Hik<;tmV%+^~j%8wk(M(XkE=@&dP-}K1l=EfiQDm3hIEx!5%m1DvQtGwbKwBCd(xNvUORPd+hKWP55X42zAUpSXpladra5uVuun&;Z6=m(U4u;2leIXgS&(1c5tNU0vW_3rch-77=KbQkfUU0blii9eRTTqPu3P<GG8d8Fg!oyYt9@RwSw<C>feDDMvx2ZIKPN+Mugyv(Ge=1CZuTIj}=wCSw{e*ExH-CbIld!!8H_~YnJm8R!zTX8AtGrikwoX5FvQUu@8pn3w*gHSez6V%NF&uZJYBDKc7K>Kc7>^0(Yxnn|d&3LB}O72QRV3U&MuclH+)f3tB+|YAV55rMRX+hWA4NS`bu%`&jxneNO)4_{kMK*h!E_0thS*@pmNx7SWmFK_8<=L_@9uOBN-rYq3N=?A^q<f7$sBghmUNQ@e}PhpJs=J3E70T`_$f;w1`})I%y}N-rsK*B<^SNZOKqSSs0+&4j*ioz>~}%vMY7Hr|(6g+Jq7MZAVCjUqzwz8?h;il?i6p`1F@32xT#U3dZ8s-rdZYDZWN+JQ4FE~)GO$)r#&=KW}MBE;#_y~ExnG0-?F>qEp2`8xP;jlJ&F-<t|RIvJep3@g39ezDl49`8w!sH7%N7szS0)M_6Yn@w8BfG`iV#k~yXkr@BQwncKU69#15{5Lx_eeVMB>Fz5uT$hnJ9(SWW6#mI;kH|@$6#dOTHp+s67epDH<*o^^DryYEWB?&bAk@b^Pnu~Q<pe=s%xja-4`|+U;O-|K^dVk*;=>RlQ1N?o(=QO%F+UQq1(Zp1#MJ=6-c-G@$%(6|07`5ll*W4_Ns5xj93-k%nc{QDi`!u<gc?I#Y+#OY)iRk^su_CogD3_>fsPs{T$!xFeP^_g5^@Z|bvxs<c`uq9<eJa87xqhCX8$f4Cz1ZQahUiE_Qschd@95L6~lUXjSsCWCc*j!tQHy8-N<%Y@cM8t1I|C_a6`0g?cok9RWxbzaJGA!vYJWxZp4}br9Z`5;TC5{<=l4?P|`%|)+G@tD0JHB8=_ale}z8?j#E$HyLnKDh%9k0e0qbG>lO7uEWJCxfD+HAEk*4J$fu|ER2ClnK?b!xGWV%?(t$+uizIn@6bmmupn-C=W9SXz^N;0#tNVHWlniLP5unefD>C!nmvVHe$>S7ibdPT|5H2r%`bkb}n%~J>re0Y)RC{l%l7O8h`L{}d@g`PYVevYBTeDA361J|NQLv0mZqJ>bL6u;fxo`CYAHO^g00Fr~>vG6bP|=-^ruu5pd4!Miy^>1shKJGY$ypM?`L)xU^5i;&gtpI$=Kj=Pm0*}W3#^=-GL7T`_voD|QlPtm_jso#<`I6tSbz`o4SlFyT?+3)guI;*x@@iuv}XWUZ!uB_ser7MT7zgojo~>!WFIO5L>or%E|NAGWD_%^<8Wi<56x|P_m|znqSeOwqnii&1ZD4!uG^h&3sQ2TtlF1ce~~!ppzGcQH!3Qf$iH>BdtkeCV(^M3oc5q8*d+B?^wV5^<2jEY?-rQ(XETs8p(XTioSjkxoh@8pgWh)O0V3KBCT?YWR+)i`68Hn8&b%Z%`&wcxt)Q$;dxrc<H2kIHQ#+O9pFuGCIcC#OZzqC8p(t1ZD=$y-(xspLPQlYIY@jj_Tnwd>h2Kww@QW&Vz3hf0utq!OjbAxaUu7dYqQyOjP&Vls{ro3{(_gCKg&14z6=m5!Z{n$r^*pmv&3*-a2)M9h78D+Q@*k2twFx%t_%k2uD}z)?Y|D@<pbY}kOV5dXkOpYp0$Jmhc_YOkuVw3-*u<N191X=z=C)uLlb2`SV*TjyD<V2@vlN~l%v}zhPSZNL>}%od&pI7T3MNi^MJLjUah1XSR0&;mlaUkVf@-+|8V9e6guOq-i<-hBb#A)AS&L)p(Z?cKo4CF9c5r*PN5E*bB{(CxuduY5kXOSg#Og+;^a5;$_117CYphs}u2#G<tbNQ06kTs+vDvpJ(n6r{8_hE$fA$h2Hu1FfL*h~ByUPa^W<EK|+S}d|9{E1$SwI3N=nkUM&GrLgI6m}j4X%aWYgngdiE(&aOPq(4RW@P{$uQ6Ww>!?+HQ(DFC{iH{043MFHXx1vAlB(TFxAQG?e<SZ`KVq;DKwi<V(-l*eyrGGgM_vjP9bcxO|%CZvg~F!OCqf*bGJYGmbVeq57f02`BZ<L55f_d@^M^@9SM*0G6GbIMDKs)e)QpQ4X2z6>8)46T=zH~tbi4Kcd?*FQHR&B>J}Fm<2+`|`+9yUNgb&`wrVGLJ3q~3rShDE>!)dDV@L+E`c{HfS0iJ(L;FdrgV9p$p;JtXV1LyCbF@)fcX$7~6KU8BHN8<WBDAH))#oxwqZ5+ut*AFV)2Z}zQsVyA{-2iUx<_LBtaF31BEF;lJ&l2qMS9`<WawzBf4}ANj25$^IDvtI4cAfv?zI~aJ;4?@We5C7*(g_E)mK?bCz~KbL(K!gu9veFsNtOV?V5M}x&(Lmlf}Yf!Dk}fJC_a++0HaupzHq;_sehtjaFCy4DaODf}5m%OgxboDb-w$F4%Le9%2-5kgg;i=)p7)?;lQX#_g~DHp#;jA};fuxoa4tAaT_&UR6AYmfU)DNhZ5#<Sb-5_9RH6h6wfopg)b*L6cGeqJlmfu4RodGkBjJMZXD&7rqct&|0_16JZDj>M04>y3TevQSD&4wfid&UP)D^<Yd=i%B|5Mr>oG8joX~AEK1q{>==uEP_02e1TsZ4N^mTe>6$Ea*RByD-4~nrJ0xeYKJC;-Qx>XU#~d#VOoa`DaE@1dqPRJ3r<xTvN*LZ8w~ws=#o<fk>ou{RJpCUCH$JZGX)x~`wE9>8-S6lw22i1@DIBzrfiy&$$hBRU8@8x&>+=a36P+PTcJ-a)zGRVbm%i`m*YsxfQ;1GrP^_CBzgZNYVHNf6scu?sj@D@JaQKK8P_VUyG8m*a-7+dN@crH`O5onOz&ZFa`iFu_H)D0lgIGn5F@D_Z!5o)?L-FY;1$-+(V3=9r*qf+Sgi4ZWqMn2mK@J7Kc8Iy4p{p?v<Z?8hK^70OR)N=WbC97EQiY#~s=evKr6Es`#)r5w5%LbX>}8)bP+`AI2X~txk29e<njTYm(z6za5aYhoe-0Aeja&_{lx9euSwjmmctGbRTolVgHjs@1-4?>aP%^W@_~WUD^dt!lT}ckZj9@<8YL^Ptio3vu`pnJ8G4jvN<YVSP$@u)hn@-Yh+j0lV#U+|<zF|7t(7?!wiEyCDP-9q@P#O<fn&JPe$>Y%8X00>4?K0Z|&jM9c6KI@%&}(<%_<p*!0yBe0E0kXA3}Y1{N9=5_O(GCT7wt*|(mUah0@B=<q0m($3P*bi))swFu$AXvegp<<Nc~Pg;D6yq5pu_S(!(x&_OfetEP*O3M@G6YFQugJuOq|JIEYtO99`sZ<heNhB5PIB=A%WgDOSqe$rV!Y#OepNtZ4}EZK{K+ch4jd8>L9g0v3RXNBbv^3V;;oqf#)KoY6s=Ia)()oOiT<@6nS7IySOOzb4y*stLWD;T?c}ktk`QBZN>%ha`M&wR6&0wPqt!CR``!7<&#?xoK6gMk^QiR7jef*uA(x=#Gx;TojsxY5Tt(cfY%wG_GyMfac<){ijim-fO<7{tQiM<0h<v$_2WMOONUpd5BBPnlPqhCN0`P`J&3qZztYyf9e0J^<W;{LjTZ$jpqO?B9pS-2`*9)!!b6jv{d2~YBS6VrlH9UfZd+t>Lk|2bQZQTJVOvk#S0F0pt9$Dki&Rdb}xFhX({rl#P~L$g`aepy9J#9cny*-RBi)&4D}9kx5^Q-d64TWyecxk7TovbQZEGWxJHA7QD=!91nppM>(Gb%XsJjLV4P==uO(rtZt#Gtt!Ol2QCdUgXu9Az80%=z^ig5=VvPcVBeFE(FVJYI+{6V&y5RteEqL`Lr(P39RvTYv)&8<1nM-%b*5Q$H2VecP)nYC^Okds@y_Sp4gmAZN`4=z87$S}Wz~~cS#N3s}wls8f1_alVj=<H|g22VE1-&lP-XGfAKSH!dM+#@HNoVkzg<8AclE`Rr8|K@~=G4g6lpd05(K>x@U*JXn-LR{Wjr5txu_sFs`Zr`d2(^t12CwteKnGUy@a@G;+mIK8K{PtwtVSh(g6*M!3_?u%G_wK+IguXxl!t_5@s=c+%F?qkOcq*)$SBfE0I=>EwY@;|O`#ZuC`JnFHBl_<Xa3`uIc)%M5M6{#<Q2YsOCloEgjKue4;oGDgnb!essBXr@wcWY0XChXppGK$4Jw|3`v^-5G;GWb)u4%WrB-_sqr=NS;|8|_G00k28RDUcC=SICJlhM24VJ$DLZR|o69}s3zMb9ujMj|mWKQGN8gtE47755<q9~s#?m>Kb9*aMtl)8Y*vy_J~yWl6gPN+6rz{**T124}{P-el^lM!*mfX!BhcUIkbQez!AL5eA3QY8nVXH8(+l^zMr3Hl+lzqN^ovC}xjEgIKQ%)0BxL*W|qn9igRf148ds=O_kz=_Y!N+#R9KfB1-2JePIA`^V+f6pD!L1wU!VS~jA`F7M=F4DLHXSqUJ*+v(Qm*ivGXvmFPp0gUMZyw-@f(R4}=Vw?U%nXFN;G&F_53GAOt%6dCroNN3Nr^$p?SQWxM&V81@lEcMPw<n2z=zLe=(+TqrdWq$<++iFH|JJMVa5{IJNYE{;#YT6CpuziIC--8{+kWH(Q>~r?>-5bwkMCi8S^?ue?jly!LkFbyRgH{11A@3(H*EJul!YYI?F$~gKbqj3OuWdbpv#-Ts$7NXrGRdMYH*$2dRSIy0KICuF7{_%_-2NbpWq-A{9y<ddPfjnMk;dR#6cWa|a4cz0{3XITrpqdt`nvcemflSbR+2l*fN?02R$;wEQcZu!+Sa$!2=Tq#S5b96EloTg2vgLf6_6w%wmH(a4@bw6Vud*2A1#!`AMx!dSaRoCU(Wy)wu8O3hH*tjyvCq_6n<;bT~t{!y*CsF;@!D@$1Anx$-D3;DuKNss2+y>6UAIr>9dluiFwpCaJ8@K;-2=QiICagAi$s9`9%_)_eA9YWYh*s5HgWgM@kB*nyX<<y`LgSujZK81ubKD$GJ6ee?jdfH=$UXzt7l)fL6IMpr?Ka8PYnBaKg>ujyySRB%$@yUTsCqlG*Qo1jIKi8nu{nJsSs16+sLyWA$dT`!~({BV+jybfONmjB@N?-Q@It-FhMCBX*rq~V72s!+_VVnCc1jWfv738|kU_V8#g{`!X=;1`M@Kx-W;|)XLk=yB#jJRJ?zcQ>{GUSF%5kaRtfGBJ5QO8Eair4{%9=O{ixkQk#2kKKRf3CY=@0Ki3c78mPozf0=K@0_rfN+~lPr~r(*WaeI;c?h8Db~sgzijSr)VE&XLB<0Duyp|yk@f=WTl$WJRj0NXswOMkC;KjpvOsg7C+Wna4$HjJCTD5n>&4{EHJ5LP>6G(RBWGc@+$x_u+Gc}ydo^S|(~5uaLvBE_%t<Va>z%>&&OWngQ$eYb!K0yuo2Za(+W$gGJ4Ks?9tYV*+@-$>VFdyL-yF`&7p~G{M;jcfPIzy}+qsa(F|Pz|dLjm7H&wb0E!<<w5WimY`>`25`oWnhmlPDau@_6k@d(49;Z9AiG*7shk<k$Ws{-N&@H8F(qVUE7&mjx)!^AyB?m+D52m#3K_UFvevc<YDq`8_|^8{7Edjr>+8$j=hcodKXd=LXb)#tQDW-(En|0heZvdFxfi)OPQ-$^&~Ev#;Zk&8aRVn1lvE-z|mSucC4RkHIqxHLv53=dl2G=?*8A^#RGW)G{Mhqj;=be6)(tNx!;Mpt8Nr2*>@xFru!0?b!vOO`hMcD1dzn^2HoSiS&#JVA~=2r{J8lZ_j7MI{9sP>Q2z0zr;I`wqb)kzz?f<wY?#HihetGIqZeNU}I#>k0uC&{lLw1RPR^{LPWe;w2D`sjtDsKpCXt06n$tG`l!71RXd1#<o7kS|^5Qesx<~TV#E1_GR9z^mFCXI3=-rP-dB-W8L(`9@WdAaWVxPJGh)Lmlf)GlFS$HECZHY!^J6$^>^~|OZuYzb+6cGomM|5GZa&Z)eXdo`JMYj9}ha={!OQ`R27WWvoJD|g<(e8@l1DYk#KWY4HF&+5Ud{{8K1l^;G*+E08lf8WKagCDf(P)ODK&2!7)(km#oHzVG!~BA?K4iAYHDfEbz~)4;(JSyZKAd!T|YBUc1z+#xrR#aJVsaP|&EcE8t$3<q=3}m9_cm=P7k_w6`|euw=E3f(w+a1OTy>r~T!TInjFsB;w|QZ)k_1=y0Nad&CaI_{do8TgUBhilzf9vcLx9M@EBtzP-f-|Ld}bK)E@~ZQW(v2q5xeqi05Iz-`FR3y!50qWDeMSqy9EvGU^Cpzx35l-}R=Lear_9p{Iiz}>q6ZCHsFS>xLuGfyA$`|22vC{dikn8jZcM_)%NH$r_OX_A`{OnLFbxJhba)g64QQxVI!Ms+}J4c_x-BsC|L_TaH1jKs{QIc4c9<295p01Sc_qXX|F!#9_fQ)9azGdZalW#7TFbno;H%F<-9L~8j`(6zRda?AdX9P@H`EaQQBF97hl%|qWks<|WSuVUh0sP8^<KRS7BoPUUvS{wj~9O>nyK|Qqa^wxrn!nd`IrY>COp$2#+CNd8hX~h;A32>A*j~zTcc9zUJ&e*XMq-+4-{FzAg1Obrh(>woWw}M-#ob|_Cr|HsLnrm~@I?=_mRjvvo4zh)|5#s8r?%sK!lxI@Pks0E?+>}Xm9#{1t#omjlioG-9RE0HVu3uu^i^qh?@c;1tqVk2W7`>TaZ<7?gO?s&Z8WF!MP2#)yDswJn0@gg7$+zK_v&ewrp{ANC&Bi!UpC$Q;5>6hxd*+<~Bmk-txA#RsBh#?$8S^t#(*3z+xXeoDz{c=@;DK}-O*`$WTX#KT#m@VoEi(dRbRK{q_d!x-6P`0LcUwt)3()7lIaKY)r;<#Z^f;IU?Jpd+Nj>IIzUtoJc}$EjfllzeX)ibgskQ6|7f3IF8pC=jfSRa7m9RFI;CH+LLtXdf^Oozmqpz#*m)lzbmQ_^?%_76hTp(5%ywa8Deh?_#QV}Sl_MwMC_R<KA51flYeO!7Wv7UDgnPI^ZOZ1Cy)Eu~Dn|d{dFga@nDW7t2eT%V&lDhN8$&QlxrW2F7izcrKR~EnC(S!d(4W_i|Ohlr>*rg2&)>Gy2Kk&)dis0C++>xd)O5B<WK6FPK1fRDu*;FQPYN0JfB{MT$ngi^Py^m~5e;d*sWg|0*yy?1ShzV<`7GPOTEB1sn1wt4l1LohUmY7;S?8GQ;k*1IrmC;tSC{=i5)5K|M&`0UMAwEP$Rv<OALfe}iz_Aao85f*MK8vWjz(|ZJ62Yv{4LRGfDFB}5c8Y8*oVn>-jR*_{&>UoE`H}(33CCkQD}!*wUZuJXdNNY{1=kKxTBF8b@C{UqD(C5W6YZN3mV{n3i<C4y6WDm_-+pq@`eITnXxRe-5+r~Sq?+J~qDKTe7Z9)+gG%;0_^^=i@is<vj1b63zQ_rG7{qGuc|9LT=f&pGN%u)7E$=QuW5S%>^ipb@kTC$9cCq+oh=}&!<l}C@J4M9W<rI~C2wf6N1LB$Clf#+4tdkpZjGn<XJ7qA%3C@s9w$A7N?*iEB(t)T#>jrzouoognT1sDEpyR;tV(T`H24L0fd?Gmt2F_elivMs2*$gX7-N;1{jXzyA@@*%V6U$@U&2{O#Y}!LLr7mK3TB~I$sCc+R5FKuEyhZ_;3XHpIJ7|dpO*9v#j)VjXd~^d^9LX|9@Jy(t11ydnR|oi%MrD!V=FrN}>XUdrHW9MbCT1%l+M)F8(TY<Zvo^+Btu`WEui^|TrA#TM$S8N(+sINo%)s*wThZDAD+5mhjCqVrKU7oRs){s29<&V7yh0ks1fzll4GoPbL#^~pBl9M@ApH0@?(@c6w#KI3jz75H<Lc{|96ev2scw~Xz({(rop&$=Vb{->jp~+7GRICf=0j&z&V8b^#sI^D55)XT4jR%7o>+AJELD|I=yAhVhp@?x?cmDiWH*=0+izdC2>-R$jkn$VCZlU#eh-~No?W))B$mNI7o@5oCpnJP?06k?F1q`7mJd4Ab%#;L-N-6mLg(y}0=r9%@HKpIS58pC5Q5Jx|9PW63HLqs?;d2=hX0&9Zx~@QanaCd6&|>a11ZU9_twKUB~Y_WGObA&7@f5^I5g_fnl$gpN`7&f9m?mV1-G<S06`}gLM5tdnGhdkm=6Ptj|vVnG*m6D42F;(fm0#T@kF6Hrv;cfFPRAuL@ao4VMrc`%m?;xMVgsa24d&bYhv%Xiat39Dfe-6DF=c89>_Lr#h?L$3>Fz|9E`Q%M_ras@{``hjx^t6-ewO>bMy9pbRq89Jhp%B-WXdg-Uqkp-2De5T}SxYckZ6Q%)WQlP<JHxeaOEpkN@8-8@KJLv4r-;rjyCUGf_o_{ukeK$IkV0E49^)A?ULC&HZofk(a&khW1|@#`xgA^tW)i`6JYAmg~MpJRea)eU{PP)9>frvOj+8Ed70aPj2^H_afx|tmJm;9bMFI=dRsz@ICl4vip1I^?e!UcZUADlKG!U_UP_yjM6#CkR6mG84iTZ`~KT|KPMml+vgm7c6S+{KaDcV?|uv2wYT>AbCBJ!!uZgcJwCYXTrPBy-NjyvjIS$KZi_8D{<g>5ZhdtfLKt-+Y*(WGFv9Nb_mCsUQ!+WabMt<WdpEGTWe%L^gEjOxP!Qtg7uS2c^-GRz=gtr*LP9n_%Z|=1TT1Z3f8Ncm<H9+Tsm!U<n)G3cka#AYFr6@+G!Z6p*#KR0;|aU$6trfek?_tTgT;d@qC#?IT7HO(c&-j+V^uT~5<n^+jYq{Zp<?3!U7920qVULoXs!;03JS=TYcs*30t9J-f&-?5<h5JrG9QhG1@z$|sd#ko_z>w_mXFHifuT^@cs7*_=Ol>6<J!1*Kphzgm`<j{gV%=p@2G%aJTxJmOy}Z*f<&VMqOm|A>9l2NNl&HYJ6O7#GZ+ze6c~@rL~0TUJfIFb;3g&{wn0Lgn3yEj97KvrHbkpKqdEq5dmT5xTh&d^x%J+J9ki(-4n$O4iLV5hqi#QSEQ&HZa?Uz&fBJgi#-2F+0NiE&(Mir0uGU2%OUVYr&7u+gCGLgc)_#o<HuL(z-j#1#pD%Mi87=AFs{4!T4Uws&zH0Yzmf6L}3L^!gPx!s3ks}t-8y&;qLq;k?mY@;&KPeeqS#@So(Ycx&m<xLm+_&8?wq}97B%4)kDjt_}0m%Xl=w|2~m$$z^dh5fF(ZBbgD#gNO$?P8!_(_Fx@xkW4IvmLh+bPBrYlld~UEc_Flq=WyetfPZ$pOt9vB}$g*j5GNZUWpctG;&$d7<y~*Vo)0(veV&&e;`8(BuFPas(06n6!H9T$c~dos!B4X$H0p;lEei*8)W!SqMJsey=-2l@cmj`p&KH%?uRM1d@eRLE0cml7@+Ht3TG~501X7dKH83RcdtTZC%t0BaOmk>qs~u9k!9CqpHzpOd8E5Vv&m?3TmMdS_Os%?loX70*xq!d4WO&2onC#{{h7Wg@goz2<4b)82eMHz%cS}u_<zrdm)^QycACB-?(k!rjId7GvHE>nyLw+c6)ad;=fTKn6fDPgWO&+v%f}Fy+6J218hx$Gk&dpQ}wXHt$Hs$8A(hJ%-WcwDg&{x8!dwY#-wcgG&g26Ve^7{!3EQrsu@WJo$3Z-n-|Opk(-E!u(O&z6cwKgh%x6<j<QhPrf8xn7WFXlrC2S@+hn1V=H|3iLNp>&Z2PuZaH=xiS{cunswTxW9GeWO_^rxlt{C;17wup)bfyMxo9odR+BNa6wM(O6!Mw>r4?0;UVxH!q9}!c{mEm0Um9ZDPbNSE3D0!hjDgUK&^te(v#0MY$%3c0`G4`*NZymo~iRa$CN3iQ;Je+sV(uBl&iH!>%>_q!^gty1umvHA3|Nb=uk8lZ^ykZo>Z@2AI>vCx|VYJR{9ld7gVwLHE(OSrbF+~nv<M$wBxH9sV%qV044mkM9(p$dAwlKyE5gIH=t}k|k&;LOVXuEt2xub)xG2HEz{2oVc-!lByT=V2aF}811QU^O}Jc%?^5_MRp*D+jn>CNpU($|&U_+3=j4thyw9dCzi-sZcNKp)Qv3>l9))ra^<AVtU^NfZ_$G)PDlNEav<vB=JCaAOp>Jc$DYD9((LkaVP|gTax0D}NKhNs4`(xX_tckXW}8pfHQXgj2{EL9tGPJ%XEpqr*lSp(aoeF$xR8(e6Vzf1%c9qq)c!F{vC$oykBj)22meAerA)_TEf3LsZkj0K<Z)lI&hvk1Mu8-MhQQT!hl(V#{C;*bpH-kRT92KmiXQL0W)LHo%KfO<)45G;nS|Ht@%<vCNzqO+;<n&nHq7{eMsmY+%9w(9VD{7b#}3XH5@Qg9gs+rHT*`O%NwioglFcoyAy5#@B6wVizq$+lZJ2h5=EnuuFxbs35^Yf`X6%a2k9#&Mi1Y0)`0~COkao!~z8n=594F(}*U5<DpTOQw7>UfI!vAW@Ixd8$eUF(XsIW(kWu{XLjs=yB(D4*keok?d%*grY&0`Pk<~jDOtbnvo&Fm&SlGG_FT%x7>xTYcN3+-L5BRITqiBZ;KK;mb)*r~h`okyw<Ep>5s0bG9dmYw%o#=dER&^`D@KV-kuktf)!w+QgKa#xKPasRRFS|W*rWgkU>Z{8$Vf0C0L(?ms0W9Kq}K&&0tlvK^P$lX%mqn5E*J?Ut$-+r1VRvUWgr9@JXfY;9R#^RBP5mQJTxMei^sL8sHms_<Ke)BU^W#Cj_v61f!Sa_Ch(|K@LUrFAb<@Ktb>c8QvrP{9eACy;R1*N(hz|J5I#UaJRKvNN`(Uo(OdvsAV3DgnSeru%tqrCkBf7mpuxFxT>8Tkp?zZfz<9m`boofx!N5pn<eK0Z5HCuMc~+C=!dVv=id7If)u?J(mL^VUqnzmdbMR%mb`iSUj^E$0nW1#Q8+G-USvxC?>9Np452|QT2_i~Xk{BZ)nH2eU+iM*PizxHLw3x-wj)!x3rt9h`lGLe!d~8}@JA&4um{acxE}(8Y5s_{}QrS1CY|;svu$>;>qUj}5qLJZ%Iw+tj960~CL>9{~Z}hU8zy4ll4JEUOXykTwNFcJkH)?dIi6#@tEj#AS&7@3h=LPcu)hMLA@ig+bHN*sYd%V*mi6~56Y)30prTw0%x0P}?2oe&uReX&CVr!9%Obw!0ZyQ*^VP-bzw+Rw4%UI~qrC}4sob2hUhG@90O5KXsi#z>BjG7pWFg5eFwI<bR=>`ZRk7cpNw0S&_9|W^N8Cx;Hur5eII?`P9czl#Xm14S$ox^pG(l`DXY^Kpgn{SWXzvj{Dwr!EAKe_C^cGL$!mZPDM?Ha<k&OL<suf2I9rflPpBJ;<!!04Uh$N`De9lj^^ftzp=4q6!H0NpZwgWJ2?j(H#a^RrivM?DsaP7WP9NSe+>nFSndddnb8IUL5XZ&R7D%(f_tFr?31iG39A=fj>qkxtb)rwMJT5bD28$hDdNbGRXF4a%Uja9k5*7Slu|&B$U-RSU)7Fpnps(PXm9jHW&_Hc>j$>7`TQ2oAMI%B+<6Q;a!d6SFQN_Ogl@s!ApEmu{!TmTmaA7nE!FnqpH&WxO&G)0#T;yG2u_A{5W0(}JL?S%Gwvf3S18s5vXsMLo%s;i9Qne%E77YmQ9Hh&uT6U$dvMixJlv&ote`WfTm=G@{o=t4UFhPKXC5s;X$kimjW+GnusJ;XJ0aNokeG<7sTuCTg-MJ|QNj{Zxf@a_Mdrt$C?ToC%`yFdH&OE|*gkO;nWOVP5D@8Q6tVHn@_>X#{m?I&?Ep)}}-^3}l&9tdK@8-CCQdBT92;r6K27^f^r`ab}1!;VHsQ(M#vi0l8SXsHuv6sxH_nH>t^D-}d46?S-<gsS%ql8m7#s)Yk|)n*jg-0FzJv7$7JVNyOn`G#CY0n&}55f(R5$P(|cGDIkZ446=+f3=k0@00IC3003ruhzpJ#f~iI92gs(T^ayyFZsP89X}0<<sNY*a$(Ik&3bkvttpZ6;<Yy$u?O-PYHA6t+>Y3^%=xnudDwt`)RwrvulO9I!ln+zLb1y1Bs)d_vEbgL$3Qa==G+3HRjcr32#RF%h6z>jC8R^kso*-q!CI2XhsrktP-Ou<u-nuP8dJ>cJwJZ&@-9k8Y^%iZmHs0i^@NdQ&;aeIRes1*4AfB_ury#LSB5(Xj1MHWW7_Ey<V;$@_*-|*%QOiwAMWAL$`HbKX#KhfY>NqiTwc1_HMY$T=tM@Kd+Gd-vP~QWliYNXZ;-UIG4CaE5jQVF#Q=B0oMhi|#Edb&*G=WmJ1+*icn`6ol$QBK(ALT?!?L1jGS-Xz%`@9wm9W2h(qJsS%CaN82WJqyyG}`!}hn*`eFMC*h$s>`ZW?*!z-k?#WAM7-65oQc9IB=O82uwe5RmTmDY$Wl6I}v28pExM*u$6;LgI0P6lXA3=V)bniZy!+f<v+)GN=$ejy(P%dt-M!qc@9J*6tST?q5CzY2(1uGBh-O)Z5d)pv9Sd^YM4~kR6$^rsHl^2xIWzVE-06DP$oS}nEB*6S=QqOePmkBSx~;QvwdWk+-=Ljo6#S}`uYF)k{zISV@e3VE<6!848w)Q!I?wd8jERXURs!>?+R1qw|i<Z@b})%6JXL<7(&wAAt*~jc=)dMed;F|n4cdsj*8S^Cg0+CYoTcek9812fx<f2U-xYmst;?IBBCOD&*%XZ@nIBt4RjXS2zG>VUU|^20jXr4gwsYphZ+}R>R|1m>D_{$u|GU%s2T4KfmmYcki~fXZxu}~lnfoWex}jKfAk&f^ZW+*)taK9zmO2n9k>Hqt7;BtF*I$(mp?|83^KVDJ1qszpN~DImt|tbPc1;>aqt=>Y;52Xw_4RwuYF3nPT+)$1^~l>n=xP#2>X2Xl!W%iVI+Ds7d=U#^|rD0195Pp-Exh>_=Pw_WWk^|euZLC0WOSDgU<st)UNv|ay#?_C~Yb5iLF?Y2=?vvF`<JX%Dh-RUwgtCnF!WMpLSD&+NjSRqRQAmox^-QxL4mdCK-OWI=rk9TV~mAt<3U^(mn|8%OCe}Lw{%w_kftKkwYarDRz4|_d6s;r7c&bRtU}z_wYKz&9!)1O$;IATHNw>$k>>D!#G<d(IxE_VjV93*ZG-@+t`)3YwIk6*S{lg#O8vHNMtclC2y2280_c<^!T33zI-szG$UinnWjb4r@qwhTvf7+SWaI>o$9CVWa$IHQY(|*fR8vjhvv~aYCDZzg!%BygwP{3wFJuGV(QfslkrL`^0e)@bo-@+5@esDwhIP(ph@8q)R<GurQgYMujJddv-QqKKcMd)o(TDlpw1_q9H;TvJ>BaG(mucjRnG_M6bTw>!uij{`;i-+M)MF=`Xb+nrlwt|P2KA^fL?0jC<;&NhDWv&IOMqaT^KwIgE{80hEtDbOIEJ!K&Dv_yaHbk^Gx)XeIO`Gc<o?VN<2u2ODWNID`{xfOYZ<HvPuv3x8=Nb?~DT<^Go2;c`-<gLHMRqx!Q&Gb6rMGq8X5Nhn#?R9@K=7@SW+fq2(!sT%jdW1Q$FD%+?p7h;AG9quI-H@<KV7dbA<7M!$dHis+<bETok^7LWnXIY2*WG-CVqZ!1R6Yg2BqlwqT;F|SjxQ_{orMj^9^*1Db*tu@$KOmH~MOJe(43~&195HOP;eVQ;!GV>|lp=w;^v`dX4LzlpU82@y0GG^j`@JmqABKMNE%x7YlJ3KWDD5l)AHOR996~^EAOZAwfz!NraO{P%{Cf@-1>$%N5`b?TGI7K8g3qA$+28f{H-*+*7Zy9wDe*eZM%#6P?!MtBxItrK{AB$XM4Pn$rG8vK_l%{~#5C+MI7QrF$tC@`+jCC+;VHP^(?Xz6|SO;`=L_32lpA1`}#WQEn%80d_NCLoxMkYvOa@W-NQXX%hsGS?)F5@Oc(^;cM<rRD61?0r^;MdB>wOn`PF#;#<Y={Iz0k1k)ysYcYqSY$pt>{+^nYR~Pfg`muJYd?+;21YH2GeRxzO+_WCI2tA;#1v|Mhs+{&49Fa^d5%IO<OR~8ox%a1y=%GxB?Hrswmp{HvivvSzHb&XZ<RsNXaNZYr|7aro*o2a995;tW94n4wH`anmod9vpZKID;G3RDoftr_ssbcoV7|cBOULNA&dHS9ks<UQVcT#`6v#pKl4!}V>Ew9(M#YJ^-*UUIs<euIwOnR_fY{ctxX^C$kn<t@SZga$Q$oHN>x427^*2n)BdAm9)Q$p-#o`i10UA=p23zUvN^k2j}CecLCT>LQJ$@7lFWy%(ebCSIvtHK3dRGuMs^ih0>uv^nqp+-#31*&nEeE^;pP$QCx19?eK<g&=~<<==YSYLD}D`7OziPwX+k|x+E8>ukw@oPR<K5A07o1u-_MgTWybf@db7_-nI{|^T{@O7{VlER(DnIkJ}qKP>4B9bWZFeN0NKe@otlm)A5JzIOFYa{`8Wam1b0MPakhcWQCtJs#1wgvI9>4=T!#iSY(GIGu5(>IK93y|6Nc=HSg?d>9HmuATN4M}c7SQQ-xdA}8gkcks)%QI#t}RVf~gqaI$KgbomwcBB|>Y6&@{9!+0Z$Lyj2n#=4fB>IT!mTcY&~uCXl{fwdKm{5!N%cmOGTZ<(S`&@~%r3Xn?okdSSDT_ABo;VGxK=<Xjydn{lGVv*IEi-|s?<kw1R-m<1<3kSyVcjv>W!=Bh~(kNvXD+%D>w2NgM~=!2;HI--zXIDK*kBk7FavC+{}<)GKcRe6|JmtJ+aF%Xzrc@MbvgPHufX}Vh`JI%(ts2{v-9iJB@8-?#!J|#a6sQ{Ml%jTD^E3oiN3KY9)J=8C^(C3q?wa4E%KdkB?;79jh2~sEcMO`GtccK9Y16rAAe$b04qpi7llwjf<xDk@H&tzpjxBLcH-cZ6q{A{Z@H&vMQ#liJWYHc*yG2g@`O-k&AeumBhVW@@pyBS{i9u0l!+fwFF$OV66TdJdD#B={~Gwi&A{VOHro^)i*s0Odf?QcoFpnR(hNp5973{{9NW^#qd)JO$xYYv&C8cyEG#D6|v0^ox8;Kkf)f$@A96nsTz=i8%3{E6QtK+1Bhh|jRsf0ssH&!MS1rILuuoqg4p22-CzuCn|7$Xv)}5Z=tI;PJKp^_Dx&VW$F+dDGn)b@u?sGAH3ac7EZLpDrbmcIDw;$$XFEcC>^$_G~noy20usJDQJ#^5&0l9&N~M@Mu;clP?#=Du5MLXn5WuDOI9Jugi%u9=>UwF_8}lDCqOir!Et?><|SeI{b)k#5)~<o#~(dMQ4?QmAt`AW{bp!tr!r<TsynLs~+Hx81N?_9S-N@St5j?Q)mKsuWDko#%C;~$2g9YB{x9G{8B|vpey>KY)1%y0rwmsG!@ffkvKxiD4((|rsyDLDt54^idcF3pl;H6r=#L7fJbed#VT+sc%???NM*{E>}WrHG%xX-@m}p0fB*9h-r)lkc!TGst5xkkOV02@AH~Bjlp~Kxua>|!VHs2Os4KH$y`@cVvnK?fDF2x6Rjh6s(^4i=jE*V_DqHTR7G@paWFjbN$U(TuVrScUXbm`;*s>Edv?R|M&jdTSL?e4po#f=HCOF%teNPlAq=Z#Ec3NUnbA4P4ks9viR1>JsdfRf(kpTOW0!)7%RpfD2X2`XO2hME=uux$m^d^-je9vExRfrA?So(w|6iRMZxraoLo9b{OB?a;cHdXKZi(H8-hJ5&|DXbvwy<(~)p&q|h&+`w>!*&0u)mxVJXG3YyT2pwvfk882^)+1f5_~%XMf1Gd_lMz@2^I*Sx>4V|ie}4ZBzH8$weN_wO%~9-d4`096&xM=?!{8BHd_t?)E&g}E4+$Ft(gLqA05Dqn1}zO89Jh;b||Ha-l|JN_VonNn4t(hK&2F-W8XAWYDLH)w`;3Y@zI3(b%xm2iuOw+B_Xp&l(LO8Y#G!Hk&285Fn{|v;?6~Zu4KF*z~^vkG12ix>c~#bx|1jH(`gL!NMqY6=YIg(<z#KC-sww7Ef)@0dy<nj$O+Ds<aS}?lYv!(t&J+q^<EUJ96a5Ekkm30kPsN_p7yg>jy(=#bwIEgL%tlTO|4_xdne_^9lGrmqj$I+TWzJ0)+KJ<*ob3pQ5(`d!os}Yo)iOG&Dj(r<SjaNaFdruY-&kNA0parW?N-cIt$XKu5BkfGW-p!9@iz`1Y>ojpim|&`IRPF#Bg15>X=V>6;a9O=0v?ybUZc<e*Qtw>1U7*DR@@%mOyMzif=vaoDW9kN?-DZe2*9<3#3Yp5ZBK2ma}ut%k~0D45aI)QD^`c`ibUgp^7A5`zqdV?sMHtk!J5po#cz<K0ADllo#~xud$e^sgaRSaEUmh`GIhRDBpkK-1%yJO=BWgNH8w!$D+>F3@_6>HL~1_)U^MbP`rh)y;UZt15H0u^Lsi>+@v>Ozqu8%@#brKAU2|*XmHEB6T)&WL1K$v$pZhoO&i{tC0JN@n5*x6FrSvPG`6B^`*)B(=ZH8MXu@=W;C>Tr#>oFwv9k?u)$?qANF%vj91Wq|zsvRv4?+uC*d>2tcT(a3$i`E_?+1pY_F%|DAC5tyi#7RWPK0*`uG!_*>%a`J1^YQn`UDxzprsFYO~a_yG;Zm#%kd9b(>z5600p2zYComZLXU;>Gos7ml5`niQy?q=+kqp5uJEA2TOgvabN|gJfXc6Z>93U5%B{r{48j^Yw$)QE$01T&3Ch7XuryO%*%wP)UV40qeW3y}kF)}i7n^@T(DFik{(Bn5?_p4$pKE)bvRs-6?u1*&Zb>7>wiRWD>JoCP>g4OIJWlC-iev3tUF40hpwky@tZ0<Lj8bb<w-VT<2MV48CNRJsI8s60q41v;>OZlz)o|K;VQD}-75N)Eu37uF{D=fW)RDOU1_I>pb}Sl@^+ObS(LGM~XF^#Vp&*VvUA}$8BnaD@PpwfUYtdjlgJ0BDRXl+HGgt9icd>kqIAn_nL}Hhk1hnd<aNG;JI&fKW%spBAXu7AF<^nX}EN;3j#Su53Pgsfe#Vk!T<(pCGU%)<lKLx0p`H2pvR-1Jz(<;(UM<^Ql`pv#RAGCsG0x$FoHpgqem$a0U0U;&-6m6_FkA)Ltl}?PRbeZPk-Y=R^2V{UFdj<yja>9N~IR;8!AHZU%onB~jF~(|(gFZ{E&FYyirx74xZ%w5=zIg(iF^Ta&3sJn>{y)y>bs%I9Ay1q+P@xVk6Bq4+qt)2Oz-Nd*7>q)F@2Yzz9}oiJH$R(W+my<N|3aQ8!)IyF=U{oMCJLA3Z0P!uC4pnL9_1kp8zbOV(F3WyWm$;`;K)No+<>g8OJYtSgp>(vYw1X>u`wmh4cf^Z>4DzNvZWcI*npSHW_RX4(bwO5Vgs}90l5J5dXX+A<g56o`jz?>;&>@sOgP@8W3MCMcoCFZ6jTEkX>ThAg^vl#U&#UuKOp_!zKjDBaGFL|yjLQh9IB7oZ}pB7uKvU3xehLbPtGSB3E*p`-DyA$=995ThEa}m`8ckGyc2}dV3a#lP^xbRe@b*(kl{u7lNd&M($6h<0QlVu)H&u)tJkrgj^Pq-l>Oi(mQ)HUu`n#o^1zujIZ4lVa@~VYZL8-53Nc`j&it;pwB{^^-+SZNU(EY9IY_+eZH+l&#_uA}7CLT~YcZ_)eIPg0Jr)T$X>egU2>W$-9ic6B4l5vThIf5iqVqG+-SEzc4)2v^R{O#GPfjaJ;^l<0ryC6Egjun&(cjjyetT8nPTyP>Wb0wZp_Ex67>vQSaKqQDip$6ilfd(T`vEfKun2-DYLJ|3UlO|@2;+6_-s0rt+Rx(^kt)R{Haa~ZSAsWdcHiYVwFF?_xmDX&s`Xl-DRehztD7mhZe@9(PxbVrMp9;Xdw-k57X;W35d%%s<y=q~#TUhC((y`tAqY=g-94{GS%X21kSVYieG4eawzu#CD5L{`7?Rktlea>Ppl~RQ=_)HyGNMu18}N3j^be|P_RMjl)hz#uZ-kBMTk9vd+lNvP*b$k*IbyO2d%)E*mH3BtX$A>j_Kj@ieZ(n>xZ*&wpMFiP2XMY)oQDGk$Ffi|j$QG-6-@jy@8%%a<?6*0Jmf}D*P)@I6m&6W3)1`csrvj5C3Q}-xqS)8r|}r^YGHbd!ZzQfZUPcy@@eUEIXXZc@c&S)7MoMCn4}qZZC=0BJU{oZ-&zWn^a4#SLuxmauNqz8ss6_Ly_BqwZd;uIg}u7&ZoeVO8IdO<V-#;sIm8l{Uz5qJzM%oXp;JkM91hE{5FYTNSD6F1-rnTX8Ymb`Qa?2*f+Tz?n_jwfNz&^OyyU|sA6U$=f#+GHQu}7L^I27r7+2w*yHFJH4n({R>8CA1x*LtlUouUMJHYY&g#A)5-PBH|%>ic=ybi69D28ypk6wykjO#Fxa9X?u@djZ;(~_rQIY3khej-H&I?<-AEFq)na2uEEtV9!EuJ#OINUcO56L=S!JDtr37dq48=rJ@+iFcO>lBMk}*OV9Er<i1ue#`QSX;r>;x2{<P9Z3bMEqnL(NaYAuY={B`h)%?hO;rIpfHkK2nn`jn)K`uPmL0m`K{^hx(V0qb`VhX!*|@7bYOi#zg@)WSv2zPpf6Esh0kLqDmNuEwR4=xPn$vaJQX|4-(wC*s?Zod36T6n$ufil94CQ8QBeJzZ3P5cxE>?#~QXlpG<C~K;<t*4DGZtDL<4*}8>%)B2?SLVG3b3kNw@Sg>+}f#-tK5^RzO78K9AWM&j`7>lhe4stomg?8Ap&!!-mLB${C%9_f{`8w6QyOu-cTgtrYz{D&oo$OSR)ey=N3q#M^<x3ZH4^b%G`I&I`y!}mE0Oq8;<EBGQe*J6#L$@Ud5%n_cLVb7A+T9m8%WN$cHpoq7f{eb2Q_DayeC@ghCgNEUG{~+lQB$(BSN5DW(v`iZ}8G;5Qo4OPxCTSPeRx6MUV@B^7Z6vxxT*7mw%TU$@Z4f-r0Jk<&rn6oCsmkD;t}rufO4AOxxuXXk(AExrW{Ht+;NxG9vkuF(LCF{riiVxDS>GUf!o6GA{Cwu%31p(=i7+~P*$`qIZNS12LpNXdW9VJH3@_{Ut|{v01?;i|mb>VO7Ot6Ms_Io;;7#8uebpeY^GjoJnP>Twzq%(41lpWhU^XoDC6fyP~c9lSDz!DLpFL9Pygs5?FWG*>Ro2Hvk{mfBac|7D0Pn^S;UM$pM$Jp*rn>;*mWERd6*gxU;RpJ8gThD-+rqQ;ThK{NoB0c3>4LOgKpH+&9%(E-iCK_S`#^4TpNoDt{KDrC3Kl`Ln!r5%=aold}duju%1b>xA4Cnbn|4GJUTr5?kLv#em@tX1YN->!;YKna)`3=KfiDm1lz?<g?foC%6VxY`CZLWf<BEoun^AVptQ@xbMc3^84Z`c*yrjf~I=wga~YrIq_Z3uK&!R3<cfg_9)^bvzls^6=;EOd^K9?8F%@^@nQ7p>9ICBMlDA%gYGxt4y|MjZg>9N5cL7J2cu!Xc_((A)9H{fmu){16TXeN98&a(dZif^B_d%Y$L6C36z@X-OQ-Z!hkh}O5fHz2%O4?4MZiU&p$J<iKc-2kveS)K`NTP%d8Ax5VlroiK~D<g%0Du`kS{BSCl|z3bat~!EdZS4H_Tqtfz*5+}r%_Q+695zi(Om`d-9&*}1-HQ$lm?-D9o-Scn1|hy?vS86qMM@nlC?Wvj8qnazj^cqDd&%ZNV0Ai3lN1sc8|fPFSazRa2eJ;x|a(=|TGxXo=x>T4If;icU)UMA^fLJ^<lGpk_;$`AZTQnS55_(~N`eKv1(i~=-I%1JYjln!sKGKnj$4d3H5OU`5kErfRVXMs(4>|!NJ9SC^BDr0i*4_1|`X-HxSuM?DC>HhNZ!hAHX?4H2uegy`2DPZVukzf`iD2inn@=xJ&Q&_|3e#Z18W6toMz=h|wBKdoc@<TTN!;ejNn}m$ZOYeB=YdVr?#fVk^%y2{hQ>E340(l!Lex-W7Y!0<9H{dz$r+1P0)XlBdu_OmhzmDIzvWct=Z2Vr}QE=w7PqoOwi|y<Wyy-mn7Qo(01`4>-RrD83*Y@WCZ-fre=bj2zq}Z)6x4)o-mRiD7CY96~r@#Vzl8ZKXMoDJZh;<7|U!+BPuy_BLDU*0p$YQH01)V1L|02Z0nzo5!*<7l7?D;DZyOR`CF&%Uyh$yqI>jz4|0X-ID*ScMgyc#nFOpxTSOe%o_`i?|Z@g#KNnr3F+f!agkYz5WP8izqLx#9d^$Za@JgIsIgo3{T%YrCU3Z=iE>_o^a+-TDEa8y0ohCod37epz=VttkZCSOJ2BIbOF-*NO|%;ciS3fs@0edxaFLSlbd^)Pr~Ej|^q`T8emZ%-%8dS-k8B6eq;vc(W-A!_&<M5izBd^V07flbttS9#s%}U)>RdMY?dzj}r2FTc^ZVxJ-wo2v@~5Qo_EcltX_YL%%`9d{J;Aw#G%Xr45M#^Npd4fUm_cTPv&gZP_b2M(;pPMuL0qFoku>0X3xX*gp#K`=*v;jOOI_ZyKy(F_~b3fBtx<)SsEFU?vcPya<3dYW2aWqeRT~N^ws|qwAzbf^0Hqbnl+~#K*CCfset4ek*%{)aiY=H$Ew%uMtX0UKqpFpR$C~8?>8(gqjL|fJ2xqeFxyapw00Jph<%*XTpF;C>%jnuj@i5eCw2(N;m4peBr=S##e9)CLpg}M6xPyJY2;~8l$pNPHUwU+xeC2m={)~SOT+{Gb4XBYj%rqF4Pi9e>zBv5LAZXzo6qIKcOhuyM?<3zOzO#!yY+l-ilZqoAa*;u5Yf9l0mjgGDbBo$p#F?NlQG-<-K0#y99%tYHh;9HX4wF6S<*wr9+s*p}qlp;s?uN1c)qNrzj*hjUb(~!QJREWrD}b@<|L#39C@>Z}_DtDWAJ%NALogd@N2{5`8MyRB$70o{w%{2EjqHwHb1TVF8~)pdm96sgBgJ*H!4yOD|(?AvD|*{vC&8tYj9r;OA+{u$Zl!>lH@|cBZJtgxrFpLEE$?xvRuu;+~D|v8!n!<7#015@>Me7>GobqFJ&m6IYKMLj~taZSfI*LLuIkFn=*uigt2%XwN3pv7wh!v%o@Y)LpW=3itQ?D1;l^muUs9m%EP5G^DV|;APGd8YMpIi-e~cTDW&ZP%*k}RfZ01&ARJgfsa+MXP527^@_xvH7yal%WAt!+_xFJg<I@;j^a%A5#SO1mBDyV&*QuJ_x1)12kZsB%REEeOhr9idqv$0NVVyW0iM*pdr;425Q?GP9S%a}352M|{C6RVH8(Ly5h@zyzXlFzV{CR%NGBZR!2_vho)Sr6E{WDo&)^Q;!Glb9+IOcLTzF+Jh1@M=)Z{hEZ<Z3=gXN8UaH`iIYI%FptzaHL1I8}5JXLiz?jFlW>C)(1$hq1LZQ_VCAdD5XbfIGfe9s#U^G_i4VG7ruRbkBi6Zi9NM>)e`_C2u?eSg|nN*AzmrsUjCr&e%Zl1TFJw5vn1%07ZRbtW4W@{(mA?*~Imky79_wn@B#>WLfG;<DuL_SzL6#K$<NqbxTclJ1<g675~#ZUDP2EbS&J#I#1_=m{eRvuu^7EGM?=WU(2|rfJuhUZ}9$T=7L*z~Y5lTiFbFutht?Wtm`2JV&{xuwz=eE(TOX5JZL5Rre~`?*R|&U^M*h2O|kqjU?1^K=EuEkpzI0rzT~o3Lz6WJyyY($V)}d@U;!|NA@(3Sj6u}{WMg<S)T6m_vcH|SDBHR;xX!TU93{@7>y(!C{}WTs-xk`gwlIVhcm2t{MDkHSux-ZeN<nhXGgB0MtV<a6&Na(c_(f7c;Sd#en4Ubhg3|)fx0n4$;c9JCSg3E^I?8>n0O$Q7k&PcAJ<)!>Iet5-4#Lg+z)C}!~9CSgknN{YApxFlf(362tiGFst7oWnVHni+~JN<7ym@lz_G=5JVd<`N4u>kiS%tt+&bZ#876Z}2|bFM@JRHHxtxVUb!|f@#ppXJ7I#8Lq4acY<q2In;)7*4s-4^}*GFETh>9l&&rq=3t=KorO>OPatTKOqGqfICUb+LqO7h>4Mo6EWk=W&D1#m&xxEC{-cYLz=W|UaR;kfLom^`r}d9co83nd_2sYOgQ1nZM>A3#qc#Jlg(R;JKGWmb)-4SH}=_mkaO)%Kj){c56Cs4+%a$w{1*6I_Rh&<&f2><5BTkKJucg^pxIM81OeY%V126dI^(3+rMo-PE;iAy76pl7q&wDN~k)ANU=)X&ZzoIofc#Xpc$?4Af_lT~S*uT^@c1D$$sZnC0`w_2Z8fOBPrnjC~P{)GE9B_MmSXImz5adXm7?^8T+ku^renS56#&6;w~_UW{vW3ngs~G}^9S{I|Qk5H}=Glv#Dpp|m)Mw*>f&1IhIBP@azb(tfBNZoU)T-wq?lYla5}T^gxC`Y70No~_9gPp8-<zu`1%+M+B>(prNMEUx1eK1lc6l|yTJ`ye-gm;4xb{Vgh}m!G=OmaEbCuNypWWRUUT;QtlAp&YK-Erx<}b}{UbEfC8WRkCQJt_{&^_;Hk~rWN3Ozp;LqNx}>ckW}{Gt)2LQhVkJ@I2<?8#6ga<`SU_*BJBc$Qc4ki;$?P8)!*_T!r%Dvg?vn+d6OhI|N5+n{x4o&3W7hFHEJZ*k?OtoNk}9lpf=<om+%`Vi=C*z)bInn_RSUK<Hw42cq&HK8Nm+GfDqN_`x*1H*GA?Y83hMR&SlK&&rnW7nQQ*&Y!9eNZ?sz&2&JI2?WaCb%gvL8>WdHbO&;nqV&$@ut;-PA`E>o}Uv82l8&02HP=umsi&fA#*U>`;0|5E2(Jcy24D4Wp1sj*DKz7k?l(H*K#dX#whwWI8$_G{3%#w8of$GY6AtfG&FJ2E}vTDXaC7FurFl%#QY@Q{u%$3SD=E;tBiEJeXELom<9!h~)Ga@x;)qSq>d+s-E9#_?F*cXBsTb8+%LSjzJ27rD1p>w5zpMRCyiV)6NOt|!*nV2HaSn?O$*$!Tr&*??^QB+L!lhMS$WXG2l1Xs>t%h=W5^3Oh~6*hbE2F}+vW1=W1t3iCTZ??kcy^3xmvI>e$Ny<l6G8#T;50OA%a1m!xSb@pRoKw=8w2EayLQr!oRiil)o{<I+>BwvRR*@wqJdHeMBs1GNf>?5OgTIcB8tAnz8Zzu+Gx8r#9k1Ff*&uWcm4?+3+-5nvDxi<8^`T<P(CAW9?{nG}2rOBC=#3<+Y-E(@AY!Cibl;;)m8eGdC|ez-WIV04A?Daf$))|e-(`$9vYL>iK_2GujRKe#)6n|T5n%R-)}IoW6&-;-jMweWatO6w_2zz_k1)~EtL=Ow444k7%lngKc^u?92yvJ{BG3QiwaCERU~XT~ScDcrN+`5TK?~+$Gh~HJ?hk5Meppp4N{NkDy;9AP*nOB$)m#8%9pml@%SyOmtO-2jsFED`G1<vgQi+gPJUcL(e1@S$hg8eYS$Fwpl$lD7@gV3r8Oa&u66x<5WEaZ$&TUpXp3A1FiO8|ju~>TuTs1s1HB!~Jj{F`g{f`akVuT1;H%*#Gll^zGT4ix_LJ!UnrAQkR{9w+201y*R^8|bIC+BwO*kYvdftIz8)#)R+)s~ypK(wOz;snd?Un<Z!c7<clKTcMSa=5SiNQ9$`C@Rlle{`@u-!fPyTv?*1{b>xEG1;MJPx7Yo!x7}?_|!A90Zl#O@h115*$iLf3c%TKMP1@7k7zlk>Gj<TbLeUGrpSz!BN7@LXT4Cro`Tf+{M1MPb|B4xL^1w2u>xx}^COQ!xKI3P7U00V6j`AJ2|k7oN<<>ChJ&7Q8|I>50B=O&p&%VR+7|oPuS;pPN)Z*T)Ss>dy*q1ND>*q5cFqE>)_#;FEYqlr;7BAG0HLGEVNNB8$U@s(>HYW8fqR#<SZEq-#)VM_Iu|h!ifTf(jLY=}AZSuYy0U3lDGW^+)E1hs;n?jWa(dWWSBh5c+ZkVhw8#LXx&wi!AEr9uZMH2i*{QeMPKJ*kptrRd)uh9|61Bb+M4StbDH_Vmr<DCz39^RZqouIhOnW;`x(_Z)MlXV>jVk0Dm>lRD^FEbB#gUP)OkMD1G7!1;97#+sa>vFZ$rUz&>3<hT&`bg&#~%0#>oO1NG$3iP17@BZ7R+zC%72WO)2N!kQZL)RjCxs>t<-HXD(x^vfd?U+nlXn<S~G{22B|K@2nrDZ@X)t9zO~#Xxah3WWrC!Wy0WX8Fv1iCtxj3v%_c4<)w#qjNx7>@06gPe{uW3WWhhqGs<Nue>d2iEvyC(&WR<|0x>Kd)dT55+9%vVE=2>0XJf>zt+=^^KeI2x-nuiYBaZ2HCj612QY*%R*cR5=<OgwJe#?=dv{-&AOx2-cl)7+Tz%z$<dgE#7kKuhmijg+rFu(ve0+{hKnKFLD^HQz!8X?&xLLsC#}ptI$g^R4d9P#I3~mw>f4OfOs=RwKoTd#D7-L?*`<nywYfO_fRa7`dF(+;f%LHorRIiiMsYfBj38Lv;t-q~m7q(osP17!Gf9K}`k7$(YSYLm@+9-slQJ1hq0>edFlSOJ?P)6~+kS?$>dQj7eArHmu)|a%1W!KG*eq`#N1i&@=-pY(I<K*g!lJJ7RkZftMDg$sPoVR=_Kd7&e2H^Z|hYrl*u`qg$Wojp;fE8dju3a+1uqu6kWkMHAaC0|HFd5~eqxBty)WHXzFVC!c;x*MhO3?Wxr625n=T&O)cKGC;PDvYkhEjtU15U{Qv=oPx3|_G)iD4&f{QAQh#Fr3r}&6-tNZ8`lP7Y>YeKvj@OAI0i@qBuJoHSen(!mSI-|*WkLU<nu@hORI88%1S%Za*3G4vo|NR7##od#}V#i65`(0mnkK5YILJ_rS)bl$Ih36Gi+?Kx%`h>d0A0Ga558C7>;Kl;Xo3cjiqTB47X}yQY~K+=BYn7y~21W-iSm7B$S4MfZ!0J)2acmEnFST>S%-6K$fD_ay9%O(Mxfr*2!Oe<m~uMHv`R>5Ky`y(&y<Ab#I;A45r!AHv{F3c|miq{$C-zbcK4l$_?ssE}GMgXx*UyPMjmO4+nx`k_lQ(H&;;M_{1n-91(@oM~F}2pO4baL3N(H(jvaoFe6%y$m*>JG^)ZmF4bTB%OP9|!a9)#E-8x%J#$w9*ifad6-~*JIA2=_b;Nxau4*tkJ$!I!-w?eqyq>8n1!RV0jCviI*>gfv0=Q-G@Tf~g+me7P5zLD@e&G{+zeQ#@PxJNmyhVy4wIwL=>|M%LktOr9bD{%hjJrDEkS+)*qEV0yg1%{jV{fw?<(Ar>SQbT&lbNT_ZN|eq@nHJ~Ji!|=u>SDjcdw;(4oj>mye<GS9m1>0;W=jtK;~~_9VWuCSH!%Ow5i?p14;sbpbJF3mgy-@9G6sbtWLIhu9esVsTrBkwQU7a;3hJ#maS77E{X=50`$*_(${8FQbk3`^|@J*gbi-Z%aRS+QinY9wI#~XdY9a8Pd*fqlaAMuKoWT5sv;yNPve0v8_<6Cp%^0oE*auosF<rsVBok20T+UE8g5<w&4-`yg(>o9-3e_B3S3#O2}L+vrt)SLMuI?=83uH`;D0FyK&W1lmW+Xhm>(xzGG?A;_;$F=p-<^(v$Ok}ZiO%Au{6>JGc@I~S=^rWA}fVJ`eZBPOMnru`I~^p)SClJs#UC6MBHi_TPw;M@vpyCU}(;;h>@ayg2%(>(iT$e+Vt*eEIm~JnLdoiXa6$XD!1-s0v~$N+MK2->RX>MOcxrLfUFRcSvtLQQ0O<(@hPVx!C^lu8{Pt#=P?Cr5Wp*ngzUmuo+YR2l0!R+A=2#cv4!EFKe{nhK9B08cklL$u+h<MhMgF;xQMw%8(N4Po+*>?B6GUqW)Ln3S6MC#{>FN3PBbS7ZW+0ynmz~hA2WACM{lRgWQJo#g~~lx7Y~q&fkqAEVI4nJCq>ix5f|6^N@l_HC6|#}WCVE0H7k|&%1;D1R-qY5UwssA=1_c;dFaQ{SDD_h*dT+zxVE=&r+NMd*Tp&X3zH)58so}dTUG4xzYz>iy6IP1Jlf8kO=t!BEtrsvJjvBPl6~<kt)xA<37yc`Cac0VDy9e6q_XHVLqVtki2ZDa)4vr=ACP4NSbJ)h<Z~%(c_HKm&)$@>WpbQEb_u$V3&(qtRmE8jcC$T>S<dn&r%L=i54xp}PHcx?t!_E;Gf4&NR1>PCp%r4r(a_r7@%GsiYFSGiLGVi{RODwwVOQ_w@>CXzRMP<-Ff&&Iz<p%GN><pGr|-&Sgpm!R-Gu`<pP+ivORx^hP44GtM~AdYsbv<y)qM!aBU6CDW`k2$EP?y2)K(iOuZE;{bAiNX;$ylUYXHLkIA{#z=Zh)X%3EjndTknhJ`WBks%<HvvNLHm3B}C7PdMbr@0|ue0=Ts{MkHufCIIqT4{Y^sVzx{{QpK*fOySQJg@RD96@<bJAFXuJWzxN+A(2oH`_tKsf`s6h26qms9YG}RQ{?m|evx%*r$%LU(0{+FF8BPEt1>5uBvsE~j$OR1GjQFdQjSfUWhKLOc1m!f=G9<-0{t2$fyJx(_ohB3KP;oX3<-(gkDo8iP6=fROe}696m?QEB*XU$GGw+(dM=*%iE>YDJ(&+~9Fe>09D7qu{u?G?3Vu@rL#Gn;=d!jb9c~X4U==epHMI{Dl#@*9sG&bu7GbkP-m@Tl&t3=j*4_f#&=;--&(=>_Xbyubh8oP+oz*ASJ-3W<ntV>E?zbl`Zs5foO@q6QiqrGP1CV!kM9NoZ&(XLz^vyXk%l-2fM2tb6pdWTyH|>1m;n6hSMzEw(5Djlau@zGkv9;RIHlR5!6G$mB&K;z&=-OQ0^OYDH?t4O2=WEwzBagQfadj51H&84~YS&Ct#FxfRD#(o8hyf;ZzioQBE6fUdBuSw?Wl*mI9gVCb;;w0bwQTiB=xAZ#uTVJe(g9k+@<?B&Or}NGXN&J7Lm~;<TOtT#XR;5W7{1<{MGm)GVtzgVVZuhvlj8B09y&~fAtsVK<|d`L83WX9wg;T*)X6@H#9ko&KY;F@-4IbKF>VH@-~tu=KA?U=zpo(b$20fOAu)T(NyDDfu^>=#*xmeqt(xAzeNaR#aicr!gEPpt8hv$D6cpb!d0(plNC6UJl9h$4GuKaHVVI~jZ00;Ev6|K+M4J>!vknLL;R^hjJ&p&>Affm$DGhkLL$8}rFQWLdmbxwc#YblO5J`r)0d0+s*b9ytJmSbxV*yJ%kww_5HRSZpvAZ0_feT@0K75DmN5(4WX+>oT$n_=eCF>D~UpK891ChE-`<yjx>1@}R&rgxl=hK)6ec^KS9wG*<(ej%X<hlmol}7)goD0aycw|&12Ksf=n<cB}e4L^J!KrwGl|evC5B<I^7=WS6s6WC<o?cOw)F)sWwAYmK`VtDsSV;DhQ^IHoK1x#<?9P|Q2X~PX>?p_wCv?U*CD~OH;;Avw1)?j{q!+5Y5jtwkG_b2gDg>Tc02>5rUFSduVD%=sLj)R!2(CjuvCmiR)(XJ{hb*X@XpE*V()RF7?9(AqLj?59QtH;Jwb{bRZxI&<yTDb{h)OnjT*R<tcaVXTQHlf-EFy&3eDHky%@*mSrj$qeIaCiwHwfQAJ`^7V76?Snjl05`aEUL6Aclkzg^Jh)&CiYwd5<JzsQSMa#*OTNLZ)IqbLkm&v05mkaFuF{vqlzb#B}F+)lU+I?x?wsAz#~-NHxuWe1-#IwP*y1f{C#ljE-d{aaL92eY(%&F1i7;O}z|Owd#!Ml^;^2Vpaqqmb-(FeT)8;9wiqTZxu47zz(3x5k`aNW@ruda@dE9>IaUH3C_YrZsZ)PbWYu-b@DH}QJixqF(}g*l!iLH2wX+3rln;b>q!QaJ2NnE(Sh26i*0Y0s%m0nr31;-h{ooScA>b^>#y=YS6u#hu%6HW&o^meWK+g;FvAIu=pYf6Q<g~&DABWYrwSxSc9dwp!1YMwy2Z``?98<Yb~FCH1#5p9<@4T~Y-v{?tEN16nRXl@k%lLZ5f*wRsa-kx9|*p~P_b4*XjlH^Q1>Vh01_x1IqJCODPWEi`H8e021oEcFu6w25R|ApXEj))dKv-kRs+-3pctj`D2H=|f5$Y9a)}9h2~dyWBdua_E0k7ttg0`eWEzvz*o`IdkJd|F<bsff+xM-e42UBGplK$s6_&MfRbU)sX6vp|DmL`vfzQAH-xf2R$+?gmCu+LhNe&ND-mvG_8Nc6<Mn-zp#V@%d{YF)5Uy)rWm6j0L`P9cJ0>*KdMtV1q$K$ecDk96=r5l7yrFSigA-Sh*W(>Nj)=iv3?OYeM>o*iPT1&^7eiIJkln7bi5?mS$q2~Y!y4pYo$6}4qUzqYE^Z~|a423W|#LNrjE#nv?;fdIgy2RxFrOIm6XrVzs`c|tweSD38l5r~Iz*aSBvAzue1jUwts!M5_qt|*f_RJ-k4&Q{*ez{&+4H((9h!{R`cyOSw3%TJS2Qh#f@fd5-;^nqLlng~CTtKqa=|G0GTT&<zguE7Kfm1=rtp~*0&~unp_%yI!`cYrnlj%M#xJr#?q}M!)o9P`5kEksLsV=FlJP%EirEdKFW%;2_6s2b9Zo$F#9Jn5~-53pXEXd54+FV=?%_f1#t~7psz-rFB2&!w(&GL>-9a2Rvh;f`C%XB*JgRDA@pf{Il;zB~Jqwr5YQxFB|ZY=<R*JdjlZ~UcVNP7V6O!k^OB_WRoAz5{RlD#ETeT0U$K&8k5UN#W6!Q7>_585S@QzEI=W~?N6P}AVP#p*vU<Wo2@X#`q)uU7Zg!Vuv_i9$;&eRqHL!0I$l9|s~Chp`6)5T9U=Rk*yUn-kBfNKbN11md00RR#=;UJiNP5U-M_<!$9hN#=FpUus=i3yhbeu~D;PVH^Y4Bqj$xV(|YKWPb{#vzj)KMhpiRQiS-r!y%NHHBxh`x*9We&xDqD-kMt#LMpsunjXaV=xvRMHFzu_g~YQTBm?=`S6*ulq0bw#chz!jtAaaknf>q0HF1hzOPS5ZB$G1Aj%+X|*tuX^+o$n<*)zn_C$=6i!I4qXI~f*a%Rspyh%R%(?3h^eQTxCg*8h3L1i-A;$RuV*XBFY{4$iZgW;|#|3sKmj=fHkb*T%|53vUbPQ=(gn%BlcF*mXJBUqzE^VN#eV*WLPs)nNfBHGy=wRA4TIPN-~+g9^B}dnDA5iZ-pH*6PZeyyn`JeUvQGMXc1bRTvK=xgd{@g_M~&SaK+`eFuLikCM6H?+UiTbxG<&R5+ph$d6UrVSJ*Ud?qP{o0kX|)U;w4tV1{nCIZIMkCzVTMQG&A!Ll#IatlPr6AMf$D^6lja}$0eRJnM_;{AWh@10F}UDx7u3G@+@AfBS=tMi$$_eh+cl1k1b)*Fh<>!XT~8D)fO<!<K>fDa%Z;l%*}jDW82{s2I-#!eYtd0+@SzeZ3(q(p~#!ho{v6guWi+ePxi0LgniwsQ^ngLth<AJoBER$iaS<2_mn*#c%s;X8$GM6v0t6VVzXkEKe+?k?g<Eu3@;1w1)p2zuxaKc!WU_>}r7vj!n>CKgpo2BGcP=x}q%F27ZFAMV=P25j&dN>tlZa3}45{=a3_w?K6+cS6j<C@$NUhO4?iwWOE7>%)E#c5zJ7=~#(AS+NMB=B06_QfVD+VJ3iuTr0IpAA~MuM87}JX+4W$!@!T24S~pjL64;+&e{YN$!i*-U?Ap?<H<Wyi{tF?<2Ht6QRq>=aWE^54%M$afT_mVEL1ki82dY|=LN_}X+Aj-%`Fn`PqQ6_EKIkJN}0DP1YCG9gmm_;trK#sVUxwa1==?SRE~ye<e?Lg5w?c$<gXAyRq{V+4k7F_^%$aK7sdu;1jV2f;8yCqY>+M^G@dXbl-)XyW`u+ajRGxER)5+<YB1F<D+q)nD%4U;1P0<Wf;JuX5Hgu8_g^p2xFBaHen~ZX<Z%TD`GFM~aw>kSL=5R6L*bgEYfk}7l?rmR)ZaG~T_S@CHDp<4%UEEc=KeW_Qnx08Jil?4(1;Sfh)KJq$zMjovkLMOWK&hQAq}=aU;623txCfbc1>!FR0ypeyk^|_@Wbit^x+lbctMO*$JatYO#x1OVpbHdCl)s#9fkeR1Tx+76%mB$+$*v1y~EabnxhMt23<`*_+nVJju1!8&easjmh3lJ81gr5=mluH5(!ZL(AQE4PF?4TWlwW<cIyRUv=D;nWO&g3nR?b}sE=6eLi#vI5HOd}2z$UJY0JP`<SJ+>i0&wfS#xYkGkFxLN^U~^YRJv;g_JzS8T$obofWp0GsD`A5COHL?f?LWGFB+`A7oouHkJJiLXNQKs9g9mPKjh0)p8Y$&#iv8KRee;;PS4jCVX!f`U3Pm`z9^D?YCas_ubWYHQUV+BN>z3AlB&@VL=Po*-w&1Q4&-@+U>S1QLj$qattk-w%Zn4E+n8IBa(VZY@aP9TZ3UoYATjcJG|dXuW>>?8G%bc0iiV4e6Phw+}O#YJ+34u_#AjU^QHo^y^00ar{rg-6`NjU3H-y;FIKYEo6t34W5A%`VyxAWn~m)pm48AI#Ly-5C+`dnD_`X6hU#v5bx)oB1{VQ=(^ur&XK(I${a{@vO>QT}9n@5gPzMRgRmIgPh9|!uz4sY{LWkH}$3GUL^vtV9DD)y`FYx2dJU)ZMX%zPL?r2jd<!o~&L7wWGzD@-7=cWC9`)p9a1-H`?0DYv^TJfg~HWYJhv_FxnIFWnUA~-A@%MD3d+wYU;^C_xBjXO@M!xm|em3-!N$m`_hVNI&v;y_*aRnSc`6h*xX-kh<RTTCc{QNtQCyf$`_=z9V_;AZ&iPps{+-h{?I+DZ;{lPkAzB2Eo17(k2Go-R@4NqbZqI{gDL*>eEc9Uzasd;O{z9C~pW6oUHk!~ajswR@NLiKI<km?h|eFOZ=WMWgQ&wE4p42Z)_=v{ppHW}!C;qW)zSiRyH31%`Vtfj1A}j+N_}S|vS*`>%)qN`cyuCEQq$2*3w6sOZfeNpgZ%+;rRfu-Y;yQ+kKJ3&a%wOuy*3q9@jRB{dZ1cy}S2Ah*yj&e9dK_lH1rtVw6fC*a{~auWN0n?XtY;m#sBxqQ<lZhL$dGp(Mt<pgM(Ew>H1_zI9_@qOa7i$ZJHduX^;LHKm<kZ<fmLhaK!Y#kaw75!%QdJZl+0zk<QY?Jy`N%I9$K;$A`G3OUvb}!Cp)k&0;#`=?WU1vhGb&N3iY4p?RoHBFtOGu<;pMdz)G(}&8aYn-XLGWvK1*o+%+*5jOvlC9}-2?*++#Pn^8EFq%Sw%l;4P_p;v#qE(JFu)s9W^&VSQ*j>MBr+Ea|Hf_`@g34e+?A|a!L96;F@ecBaISO>67K*>9iA?eubZ7AQ7)QEbaNY%L|fBK<>T34Da&|2+S%VuqdtA6bNNK<B*yB?e>0pVa*s>22(K4j!s@#g~8y~tj2|y_;M2VHwy(v{Am%;bQuRaWz_gLQQAP_1u<9L{I2-FyGb8+BFlt8a;}nA$5LxOhi+~JM_2ad!TV<BMx<oAdWc^Ef9eqeZ^bmpXmF1CogSo|6k1xly>37Fxo*_Z1w;@l>@kmP46*uob2?@WRxjI9|0wtbaFBJG#F8tMQTg!vxg!{2*}BsjkI9=Hd`TZY2LMM(#qO_o7B@&LNp0S2kxTlI7iINjZh5l1bNS=tiwHzgN3x37BZv~fj998s<9dQXS76yBCe=$N*I-qPLy#A3n?t`xz#T%4CYJB0qL)7Gc<pLk7#2Yc4BbN|0-+OfJ*0Yj$g`l8hetA#?{h?*M8xi09u2qZI@CmisE5-X>gzcvA={))_Zb2@s%VyD^8zgnS~)Vby>rkhMhw?UP-k=#V)>WSk5u5ou_7G7bv!6$CQ>r68Vx;$TP68?TQh|fWmDV+=*(bqq`Sf=BDkkl*iFPeRi<t3Yh?!7dK)a4=<QeE!U)tkEwYyH>c&_c4+m|@&F$N<^EIV%g!r0NJ`5;07Z$~8Qb1B8&p9azHK%YOcSnWwu#w+1UYSC~v%hL|l2jx>|3`Wt*0)|)wK=(3c5xmUoBDnx0`r))b!;oP%EM_Xd{bg{OiID)1UG~b8Sa-Jn>`w)oL~9~l1YI2Fh!FvT4+`Pu!6O-c&*27FQvd?b;7<-UT1y>3OjL#*VBxGE17Pm{cN3gJAWGLF^pWA+tqL0Q2mz`8gE?>w#$X5vsPnC(otM1H=WzRLb_Z}YUf0{QLH!HtJoFhsIgnwtrA-%)tZdEU5T55FrYH=h1nt6|5MUQ5*)|@%ZnY`D4c47ApqyL#%%K`2Dx9ytOK(FCWji929O@?b;Nr9b)k{awGCR7wtsGGOIRlQpbMTjSjt}EL@8cHV=y+x=1|$R$JUK)1tYZLWq%(bq{~{v?v$fO1v`S^!=kW`-)OLOtsz7_!$^m0;RZz6dSWZolZqx?s8}bk2(N1A<Lmf;g?Ll!-)9Ky7Sk<`SIXCW^}Qa+xznYYmXw8q^6pW&{e&l+vA>Y}U$tXmPk*|Hx**sief#TqogSc+-(og(ePh+X1%6*_ol}+5U%?OFKLb2NGKF56^A#)jO5+em%CYfOC;__9m1OPUrs~g?#VgjY@w9X&ZH8M4iRdT7{07_z<uPZ`@ANe!x?#F%_=aN$zEa3F85VTIErf%;e5p^4!WVq5(UQG34vq-J5bsZe+@*%u++}`IZU4#u^|Qi7`(FpWw2XAm{f1*xyCQ1Bhoz@@9I4<XP+x^MY&Aw6=mn@#cLVUf@Ebt_%6Rg4S{F1nh2sTyUygI^_^vLK7u%Xg+Z9vf4zYV<;;jv+dJQO+^{yc3r1<~|74P3cXBrJld#xBM+XNB-+8J~llps{93&268!}m2%$S)+MH}h(r(Rlv+YC<9A5rsaNi(U30)f2>&Xx@yLq(H>M;4B6n$l&)%<>&>8uHX@4G{pJdtO+Urquj%>$i(Xfw?QSq*e^_)pAYd17s>+%Q=$jMW#jS~KRsZR5eo;tCwM3N8S-|BH2y#ayJpgb5{2bCD&CQ8yji~`-VT)+ARn+);WqG+I1Qk+rbQoFmBNUxYk!s075<W|2{OaFsAAtFn6+<W^}OyY(!Nx_swW;x(+uHaQKC*N1U37>#9LOzg9-Z=8R`38p;Ax4ct71n%%tlq^V8ZlYK_vldSfbDt2u5GuD~rWlcc|hfuEj8yR@3KS9dShLh$L^LmF<Elmd6JZH|}ZhxdQ;I{p$xj;Y*0Hz#a1mo3z^rN>4p*)=_03zd8R?5^8(ilVDpR&|1qt;J`Ol1WaXA4`5EAQz~^;wlc-&HDl1VXz#y5UOO}`9m#?{&k*UOz6+BzgQ<mua=)<z%s6JPLw5(j=t4|tw}m7$7KX^{#njW#xW1y%$+Iq`4AK;(yR6zT9L|N`C>U<_K}FgFgpJ^MDDBY2QFmi{(I$bo?QX87&aX1Q;M+($h@eR+qzw5p9<6?v!@Y2gQmr}e06b=drs$P=;cP0EI$d9p&~&V;4h3H03bb7(eSL<95A>Z4z3<7K82xI2`$QcR3hRD7m-Bpk{rMQ<T@sBB&;e+g<J#~0gCzRi%AG)5dYN|pODB11X}3QEMit);GEmRBq54x*ofDYb<{WGlJs>UdJ0+rG@UI}{Fv$Bhd=Z{kaL2JO4>;~_}#OvFpaW_C=!gZz2;<y2r?F77u!Ts@0@rAguT(!Kpbz7I8@aX$8UA<-CK4&&3f@;?q%TxZ2=Z5VF+8YRzhJ=LLj0QGfI3xTsA@Nv*fjP#Y17)?p8~2qk7MdK>rGItRz?v_F|vEblg2omPo!ma@dO0C}sovCwh!hd2|3$jiE-Rd)VUCGL<^cmMf5015}R*KjoPO@6_uye2OnTgy&T#oCejSvd)8q<5~Gba=6M-=7(%68s@bS)7%-J+~UG$++J@m14x+sywnt?PdYQcP)Wo7npKF&O^Gts<q`Kcn9DvxK^eda>1m6*X*L(2yp?}y1MGn#fmw2lP4Tsksg4IaIt|2XR7Fg3i_Wa6VOK|sn0>7dV)ZPTI03l`MENJ0wroBk#Td@aOPP@y;;d36r}Y5hLL{fMUs#6h1+`ArLr7-Z1I5VS>duaQOq8Cx0ggw2wG>2RI0w(Lc1h5>Q{AU(dL~$-;8VzK-q8hMYY{ooMr>{p>NHhaHvD4&hOj|Ne++#|CBWfWkJK2j>_QCT$P))!fx(XUtR^}@%^<}*@MyM3M>{+T114KgL>88t9Y_q8YLKXE)FH>nN$Urua{P+yW9I#7C>FV4d=6sm!(+XCY7He|$8PQivkf-4B~!=DF*bND%?p1*HxT`A66VJSbVK(jOClMh0l86jSSr|jjd%e@k4cnFEi(xAb0fH6m96r1HM-HvhM&hQ5mB)nr{Z~WIvE4VZg#k#KRg=k$j3sz8bn{yp;IPEa@tx?aCLx&Zp_(CASsdenrv$_I$HhUuZ;m470Fzui}rPXX4KwWe{7~WJ<)fnID8GNa~kJ?fU+KDGphneS|PG<y+_(kU$jV!FI-p|C#(qer{LllT-{lv+SE^mkLoJue}k4+8O~w~(Yk1^{lUF9PMvzqNy^tLxxZMJia(&$cB^@IHA--KT?K|X4+O&~*NSr51e+ly<W0ivjCP^~P+)L9Jb_|{3h!3ao6#d8BpS`IG#gFVg8!Cj`+Bhog-qNf$UTrj0o;XE$Mzq*J`X|yToMq|OgYmz`FuB1TuK`)g~3L=$6sRL8=qrT!gsR5RqUTyhnL74>l$vv-cdm7tHdE!eqKDSRzgYq6O&$&5fg|m%8&ATYI=;|7$vfe+dc$r8m8;DH3BzsjMP8Qh6FS}gOiHlM~hJnLA+T_CY{3+bce{BQvS8~XiCEiDGNv-`4V1+q!2YWyk5*~G4Bqy*ul~*j;w(&IIS9S?0iMZAar5yDl2Qrlv7?S{EKk($H-cAIf&OssQIQOux#c@8W;qweKUo}-kQhH3ex8`GQ?hV@~0L^O)BScbiR!@mwq>AE3}xG^e2P2!u5`_j3_CVD(aY_`nJDs-TU%^g*Gm|&KkC!vM7=dG~{VdwQd%x5P3AOoO|UaA>g|+--iLx%}$3Xuiky^G7PX~gf<AQTCIsS>Je`7kOO$~u^d&K>GhQ>`ta&?GUG!oOm;)cKrU6qSJRWIT_Hx?8#Ai8S5533f7`VesCVJZjtwvrhyE*&!yu?AOYT|!q<IpTl#QG4)0rJ7Vn+8sf*)j&I$>-8X-=jBCKA;Vrr?SuCW|3e9kL<p3V@|Cc|9=JW<il#32GSg+FzO+@ZY9H3=*_UTUC8Tg27zR8hsp<LsSMx6k5hXT47lxtzZh^9_fx}v|B9?%Mi)UBF2v4a)?W`5dg?*2E2t^5RHn#ZKK#Cw3ia98_cw^N3e1k${(nW&S3srh%YydT!sYon{gS=_8R2XP^1jt?yw2Uig`>>TS=r7NL(UaWJrjh(2;jr6$4t>1B3R-Vgc?D$m<scv8At&pZ>u}8du*M9HJm^eMHg-bXP0bygg<x56G*ICYZ0L$R8C~(@BvM%bYMpYkr_rxj*o7c*`u%$QVE_E1Z-DxcyBH+#cm``zT^C+Q&m(y9gyGyEUvBdJDtWF*M4ss>6D=ttMY)ifdNhWZ|V!)=ewHYcz86{XK-;ab<TTwdHaBiwrZ497#&RH7y%D!Rj}aN&LpfPV?u0z#PU)Q!^Pc?ivDzT9GaRNWVvSIS8*dOC+6(gQD1%R{F^|t=jxzT5SsQ?)|sq(ROWmv0JkYu7`TGGO}lWq$R2Mf!7qSAM%h_;MX_g93gjsG)!*BF<vnLtB{vWp7$h=0~qswOWWA42D+eE-p8tcseEEQ4p7QBsx|}Xw~FZJL|uBeP;8CVO6*6Vw>Z<>OVd*Rnm(&pog!&sra|?6`Z4~0v(*5tUWL-q`P7+_R}QO}*O2p!D-{t-xkmyodQy!vi;khxldyd&g7A|L06FE=VNLRv(}gbUp?9N`)pQ$&AH95sJETvv(o308Q5yTo>5THKa<w*l_|jW7X5hfi`2ZWk81Uj+Qi|x&fWM|0PN&GS*G@=*)$NdDx@9I4RcTa4>gDYq+i0xSFM5z=BGKbezl&Z*i+}227Tr|!<+%f6C_#n}+8?Gga=|u4Dv0dznd2&vA)_ndzfr`8mcWYl9@=Amhrfx`nfg;}&NOh{6o*(t_6Y3a*N4}_ImE=42G1-fiP!$DkOCChm$uob4I#?BhzUMegG8^r7O~b~RL#jPY2N93WZgOfsWgRfL^m)f1A7M`DP$qd+vT4S=;~Zz7e0tTYF24<*o~5hr)wjy^o^%*SSO1J51Ev(*@E>M1rE^?lCW4@+J+zX53LH;oD_GO`m0M;YrIeD5C@Z+(GX~E*$p97j{gQLbOp*$;7x@(QD~O@A{3+#_=vb6%-8h2NQQG--<)geT7f7TdFB~lJ(^y<AVTgTr$;)ZC2v=GZJ_<c4j4uCPz*=kjNqTXdzk-{xb~9}ounIX6Nb!2{#yWL3%h4E380|<Y&K;I;_Do)T)EV6d}R--jocPE1R|g(g9T4IhawUPQ9G}qQc6rKBGCCaV0z1fEnx6xS33SN%dGWPi+vyw!~<SVzJJMUAVb**?G$L)t+P4CxVkhlqwQz+uRXf1>6&E0pophr-yM2sWd5`htGB)+(-;Wr4h^X4RQ!s9$gu?!Mg*1FV{tBnlwEKv0PMJm26eP>?>^>OXu4S_u=9h5gwXaq4r9B&DSdV6dy0$Ech7L}p*_D<;uDo@n`8Pkbr>XFtzAl*2j5X)4Y*&%=?q`Lg^+%@^D+B^@DJRDHY;l+yv5V>Tck&#^idC;7k)+B5`2%YBQoa%&MzC8{dz*-HiN7GX=Txe;Uyw(xL|5KY~>_Rq7R$0Eb#yepK&Hy7keB-@>QiT<7PiT+A>V>0xfd%hETwH8br;($|t|n8XVt)=p}karHn*-3F4^bh}vf@qU$2$$J>YFdU&K=q~o|zYc`}Dj*%X~XN2AX=;3sFcnQan$@KdL1GzRioRtA3;emdsdq+8i!Ws1J=J3k?b44B(+A#LkvqR`rl?3zZp_Zp?!u;^8j*k!uQeXx@!V!*%y?TGVX8AOCmI=4#V-qt_7spRC9-E!gdvc-E6Z%~6FP{tQsPzlS@(>;!KY~M1j}6+M$6VwAB^lk^?i-wwfsKlZl*p&(eEyXA)C4^YAJ<<GF0{3oukj!<0zn4#JS;Zf1}~A<_Do=2@{#PVq|8M1koAzG^qsY0t`u^YDAEdZqN%?nk2lKIZtaSt{?f7-Nx%umWSGOg5%=C^?T}Z0H3u+pW~{&%d1!ZiLGXd>pl5Q-h43qGw@impZv`**bJ35_b4wNwb}~wx1wx4+<a1&!Q$dXx_YIC%=uDwIEOBlr-5rTQq)tmK1MkJWR}UB6uR%8>vLS@lj5`01ZqOkxxRewhs?-jdDbI~-c2+n~Wj|^qrU}Hy#IZv|K8NB!&=~km7+u37Bysfh#s9LmY(k;wlaJMQro#Z9rBGs=!4>o~rJrbV@z0fw+0ZG5phpe6=|gVC@d!%WF9IjgmbTqCNg3y2fYu>7fh~&KPW{h-$^V20;LC`(=TXYl#FxP}WRMto#s9_Ryn|2Vq1sS1DkVCRQl=6xm5i<%>A_LKr9_^>;Df{TxA1t3GNF=|-kU-SBc|oUkZ@<-7W39=Qw8q6dbmW{lY1pY0uqr3fFKhI9Jiq>Xk80*caC^PONg&7SRjw)xMit?xQXayc6C~`WIqG0R9@;5*+tH)QJ7i)CJP4>!|s0z^%81E1N=mfvl@`=V(k<#L{u$k-9<NNh&eYmNdK<%q%fd5h&U7IExPTgE*{mkK&7n?yMKY`mhNBYddUm4X>u~=i~Ya$lH+!$Mcxva_qcIxnG7@4L`-P=X_llXScpN_$wHuKVT&a&&(ZnhZcbB;2Ak4+d1mliw$iP^h?p2B96=C)9QI2L_od1sclXqqglIUzhD(jF0}#VluZu$^^OM)eHsO1bX;9K_o&|$`TL7R6{}^<GRbFhaLqfszFAHXf$-8=7He{g_F|lN_m^F>9ftOQirT@M<3T@x-cIAM!V7>LKV!ePq%@IK<1mym<?@W^o6O<&)jM6dAM}Kj`jZh`@BSMg-2sL#yJ=D$p%MdNhd|n|f%BCp%K3QNkVK7sMStpX|p8a;>od{wfbYxNXqeUrn273QLiVnmzy#WUu5;4wgXvYuLb~KDQcix@2SGRp$f?H$mI(2YREHeCc!RA+qejyKZ#B-u;BUv8KyTh5qiQZ-E1dcIU#Iq8U^hVNOg`HMWNJC7;&!9J{;m(kBU%`m&tng$Ebf_d9-{xVhBhqEnf+q>LpG#RYZHBPu59%HvRLm6Xy$8Edik(H~%u1+liU;UEqIYZO<jkQ4kEN{7j1hG5Ds!()bxiDV57d!(bbYH^qI9iRSqbpJNmI<|K%6P>p?PDqz!CGT<R~~22babORnJ|gj9Q5!fBlC}rSoach}u@j8=_85W<3g%I{|5>&Rt_V!GDap#*V(2Og@#dX-NZ5;6<gCklA!&A2k;q2jm8a1{UmOR<M2+=0NciOBbO~fOuFH3MPz~4DQQNWZOMu1XhdR)UyCMXO4p7y8Bd9`9ORL!vf{-{J~}iM8Af@gDxy-LaEn4gSa5JfZ*CF_1Lq!$v76CEdU-d*0L9PcR_YQ3YH$*85iCnA`q28@iopsCBN1M3;Ps}`B0>Y4&S8QIElOHT;{z0BKYJqX9Fx^54ghvNQ&9g<i-l#0v=YH*k6l@RK7VP`_Ot@2%g|Sn&1B$WD=-TpIz^5_-hVj2U#d>=*)uc2_oRwj5xY?dx+i=&Rl94N#u%!E5v>iRh#|4tvFF{A8ZD^UcLVZhXK$>fXWv6F!Gf9R{o&chK)Mxr48)JGyp|{DG_4>4~A&vVubvvQ&r<P4ir)eHOYAgghF)YT2$GF)7{prLogmk)T@$E*EbnT92SsajVux^gSHiX6r!6FTpTtJd&Ei>>mG2h#Gf0MASUt|2I(2+Pvl$;Rpx%Fp7W<^iBeH;CnJzkiu<{cSf&+A1Q{VS1Z6TI$tgj8B}oTD)}h#;rr^>b&PIsfkOHI(s3!O+O>)*fcKG=3c~;=~8~LM#oP4h8+oALuKTS7Y8EvZ{&tR&AD$?FTDuciUpZ4cR+XR!v6TVRc&KT|`cG7S~B40h;CrBBecaa9Ggi4~Idl;8e$y)i@k!7Xfi@3K=4qta?lFX@L7sY~0n|3_!*sv9vlU<g&BLKK?8|RTL#wXWpaP>M(4=K~av81UIAmY>Jlb*g^sPT3M`pFbJD<uNiT#Z%Ow(#obl8Pkgf(?WkW1=-O-SQB~-clI)x+;$H^^tH0Q%LiBhOn6oG%0?K>Q!WoIy8~VIlFX}--O)E<OG-cZr)Rsgpr(ocFe(A!gB5u<Ie3chR-uI#;ll|RW(P7-oVqI0Uqel_Px<N9Cfqf0C%PK0siv)0oyT%%*OcjHIOzsh{nq2`TJa^2t?xDNXq()$>5wb-#>e!nRL0ImsiLZqohi$NQ>al0_baXv9HhC-k>oM;fdLVrdfZDsYZ&D7iixXRQFnZ?gB50dxZj5TamXNB%n^yj#Me?c0?iI-!Sl8;{irOHXRWC_St?oB3wtl+FAsxgM;qVD_DF<hG@F7gi)Pb?lL8I+9HS|8t#SPY(ojKTzh%yUA}kzs-*~{$<j7!A)%e`b>b>I*YXNSbGU3BfUs8TIO<8=W`H5Fy1tIgX<7V}etEn15-J06RPbe1xH<phPnm8LLJg9VAvIO>MpaaZbh@j^2z0_0B|L}htAc1C-4+*@VIO3>vyD9|!m;7BfxabYO`(>|OYW8>yZ2hKWIT*(D><{P<TNxVFjyyz3D-U}c*mR#s~Cs5tuu%+z}-zQ!b3I<j*TIyH}EJM-2!NgV5)TYw?KR1)#0x8>6!~a_*>lurj1xr;FKN-06SKjglE<(`=7-CjkL4O2|urNJqYAS-vC$=iq$uaBNvKevR_tm;Oo_V&t4F4@r-j5Jz+fe39yh;tcX^jmsaKJl0Yn#a0s^q0wBhE$ZfdqwniZM9~9rMBAQu7O>U5jaT19%!|{R!#H4iQlWk_W1BYjv?>3cM1wc8JiVcaZB#cL6j){tEr34d9?h|6a@Z~bqY+<AH<%(QrJ7HNn^u~Q;w3TA4M7W2GNko$EKdTjaZ+H{4seFRDgrZJI=O!r?$A`lS&f8HpKrn%%B=aBRChpQg!3@~>y(<vwXx5dJpy4V@#McE_dQOBjuaTo!n+^987up_(3MwCQA@<^}vCg4u!djS*a(--zs_w#c{Q;KQaD9gpV9S$XY7-rQeK3|%Je^M<pT2!P(vxS>2%GKq_tpMp)p-^+lTM)1Xq}+eKg(Oj+!!CyB;qzB|K)m`cZTu?(tk^9pAJQ~seQdB35agoEvqkcv&`x?73t=jXscODU~)ue-|nizN1A{~bgqW%bn3|fm6~MNmYZW;fnie(ZNaY}i<|Wa6p*8Woy%$1&)eYh85NhIAF#OFF=nbSQ&_uobF8^~vQiJQKVz(E869;UE3(<(*{0l&EQ!(6Wx|DRdsf`g5kV$@R3W{$Y-1&&weH^J)Pi?lH~bBQ(+%ccX?FAAXgVvVx=kZlH>rEu-Zd}XQ`&p=S<3qoGVjR-QU%1XtY>phBAYpYFO&ZlQ~tjpqm>kk(Bsc#RGpFU<hZTrW%%@l53ALZOmFQ7xBkRlf${Edg~p5q9jufG04#UU^Tbp&9K2YFcr7>|66q==zFM9Oq8}_wa9ZNvow`r7I5D@_p_3ibFhayMruEd=nh4*_U1ZepV^Cy(2uV9F;Uhn{Z1f0+3!h5^QV4zWDFd#pbs&BdRlhJ9C-I}gd{5ZOw!4B#%|#F-@x9E?4l|o1uKQ(zyD;Z6D>@wNh;e^0H4NRH;;N*6-C@d=2#0Yt0g=aSSQ&bh0w9!&N4pwYjXF1M@)T-n<S<mmuMfnf`ia&o>utVSKaW^#Ei$ZJFvwdiI-&0qIwC$|#OBsOJX5_;!`u}b12uUT;-BjMhu~@mJJ_UrQE%{Hd=kV(P^%VHXQH}lCv!~aBR<oDEl?M&kf7+q*Ws=o$IFupBT-tR3w)=`oD^|@$WNJ#4{y}`>zeQ`8q+17c5T&0vMC63y^!Mw@kv8RptS`4GQW9fLB!8SwgY=iP2TtUQ(V=-<Tl~^S=4t&SsCn6w>&QRaj2G5uWANS134U2VAA1gjhNV%K}TCI;`VfdKtVJoHLI9&kS+RLUx;MdpP<k^<}MA(nps)A38^%qw+Owxv&vtw6PBQdrU^PMnS_|j@%31YZ&%i>mZ~OIGKqic{HG}dIoz&MnEbdYkIM<^wIOv&`xIS4hylu`wachmHBK5pJVqhzitdVX|GYFq6AuD&(M|9gYwAHpoVY8HO7j6!dAmcVY?-~gbVXho5NvXmvx<sVHde#(q*ZHz5np_4U1+bxb#QCUk|B{&;gQBft1H<4h=!S-NLop)DMEArUW2=bZ6L<>W1zdR8&~Qq0?jcQr{4L#l}ONS8PxaBrwUd_G;jJy%tLoWFF#hF=R|4AtAv!i%S|~L(wQakrC7YMJlUvhr);vZ9pP1LE9&@L2X~O5Q*^g~UF}r*^c6OQ;{Y|@1l!-5bJ6O4*at{ti)Y|5>ZZtVd1CKhqdKXD1!MmZM}5qV@a|)CGUE9|icut9^i+>4KYLMp?oN$s3CMije|a=gfmVVnr60SJV9`p}_?^EJjSGydZgoxQFoZJea@PHzstU-m%JWDYOH%4yk8pyR>fUyEa@hLR!v!V~YCRI=Foo~lD{p9e+U(qZNLFoJ$L(5B{#GO*j+_ZBwQo?R5{n)|dWm37Gn(djQf{EAR*^%XO`F^WE1yM-CR^hQ*<7G?40~W6VNz(4UU4)HH&UfsMD8y8x|@&AteWX&gWWBlVx?6rE`K%JpG{?jGg8*TLg!#H=RstiFd@T!HO?L7M??ClNDzDV1G`Z9t&A1v9DsU5v)0QT_UZDW|G7lN;)yoXS0!w~e?@QTuthJ(-;<3MBMTMTtV}+c6@dm1t8Frx<s$o|;pAm4($QXs6L9AwB4u_L<~OC-2^%bdOZt%~8M+AML_l&7pyo7)jRx;UPEz$Wyb9r}4%dTpUIaZANdBph)T1PgZz-ek`Q$vbI|M_Vxz3xg${-9^8Mr)ARbEa-W!0Un{aPo1Uvd1I3FZ6p4hixl*4uF?+a#8{ia77XR!jGuCwsi>AESf}Rgsna#U?|>i(J3<gDM`U#!D8+s|%#?(6!^&{0AeH?160>H)0W;p1JUW7?OS0j5Z}5T0b=~B;1+^#tW@$i|t>&@Bu)smONqgkO?9qwz7j*4jxqfL$MRg;6N3MEZvO`S>oNp7U`(uGUYWFmAba4aX3<N5R;_|HMf6g0jv8_Svwgvq{pUpS6Z?0#zW^eKu4kAVeJthGU*6Cuc<SuO`UH@92ZX6Et_UD6jL9wLM=O?y$*gyb4KD>A$=(Ez-`>+xqJb(QeERpmPsTC<DDV@l|n?ksHg^Q$y`-D39kV|h`ia+72nda7H>5$O5(eRT5vRazao((Woiq6GDal<dnVz5-Rbv4hg$%Z=5nR<D5Xkvw$<;wDC;Q;X|IsN8tSf)*`1OZH%KIzpcv_DbK(q9_z+2IiHiHt_)w70l;IU>+mIO=72c#3WMR{TkVXz(S?rK0HsCG3GS9J7lNZkG&}y#Mk_PjCLkaY5<QuaDW2_Ls@ON_RBBR|K^Q)gGQ!Fy4tp%lGV%oKmk1kx`PqdgjNHaBpUt)^ws=93|u`8by>~`ACL+9*cv6kPw5n%LLJxHkuQ5Htr;-=9C2sY&?-e}?Z<MjgwtJbKKfx#PC#d&yhc^5IUf-DsM;c|)6hwFD7;EdiqOWDZda^)-vbi+-mqf-)#p{Nl%;>xYGZ%#s$?6Br&)AZnk^_&Qip-o&tppNJyvvJ=O8~$+`K$o(Vyf0EaJji<2F+D?ip|vg@s$%D!D#?sVhOLhb>qDU2tc4ry{2JuOx1uO+xoxID1y;DY&JQ8b0mY>bkLp047(=RUPa*=mKg<7RE}k<W>bJki#O>svk8<fTlOf8vAlNwopqRTqf2;DLz+C^xZU!DDr4Tyd7Yi7CrkXtJqj1h9%_T64dklA<saVgFBZ@_q!Qg>oLSkOQI?TA4l|t(S<`(}|*bWpxKOsU5jN$i+q54JGA6wuuEMOT~YO2N@>oK%|R)fpl4c8uvs@L^%u#-e!EL)=s91<-+iID{x82nwp_yl(2p;Z_&z{i6`$_LtED{X~<v$YM604fy_nG5YrNvg%pRgMxAWri;}rZb^ZzzUcqIMVna{}(xnd6kj3DVW>@?+M0@_<vI@J9R}c7qw70;qO!_k4v8_J=B56_=EJs%CK?NzVaI-G|#XVYZB}sk&!w5^s*J)vY(gjlq;8X^kl#TfB|B_3s#5{#^L*wb*d6?x9d}^LPI4R1HH|6<($j$gw=_Khy4uxY&wwED+8uNfy80Y&H8Sfg>k_};6GMSaQ$>N@xFQm7K<huQq1N|(?#L6dCBAmsFx+j80O>S+k!hfJMwc$2fscC`3d$m2;_4%a4hNT8t*AIARHnmbeeNN!4HTumay8`YiN)z^8JJ;PNB1m&O+M92&xRu@dHUDD}R(dU*@l?$aV`iGzMf_WGW-kwU)_bS>>wis`e+NU`u`YvlHA{8ZZ@G#{jZvvc%7&i#Q|1uQpc$`Z(MrbQ6zw_g<k!(F25UYXvFM<c(4Cj-uJ};SX`<By<nq*p>Zld2Ac2LZ^%}^!=kn$fJj;0F5frGiVirsAr9iTvl1t#Q>-%+pA+>#f7qxaQy@dSHw!H#Mg8{fsF9e-^T0R`S@e|e|uG`$OCwm@&qhWW2fP3ti)wit=_xF^j94(Loj`SkXdyGP^-+5f*4El1LoJP-}Tq~c0|%_JsZGnBh-<BoBvaU-=voJ%EC$z8B?e6GnokO2ylZL_cF|7^@!X5UD?#=&;zzDHA@??c+dUKq4`83AN|@Cc_tSN72g02Npf%JE@4!Br>KAgC|TP1$u?XrzMv;b+i#YNjV;M5h6wjJ_)^3vnCHV=Sc62Yl_@mvpi5D!hyA9QBZ4UGJbQ3O9cfhMp+=Og14`MXC`{mxIBhV@A%+=dm;wDD?F4_IrS>@}xz=c15qG<|+fYE?46XkbVFpt}qvHDg<65BQd5Z^HRIj44dvnW7=`9lx$p?c3$S{K=%)D0uodRb9_vOlJ|6eL3npCDXhkY_}^X01IdgBV(szJ-lF;&nVbweUpsf;Sk<=g1f`vc|2r8-R$13*8%J71k~(icPjaZ>I8>G$~B|DV#=S!pviuD0!aT)yjRQ?{JZyWeagYZD@+6`~SRZ8+BV4W+cHyDV{xGed!mZJqsWe{QDjh?5_cRkl-Gn{7|;r)ZqbUUu3F9ad*3v6pVyc9pO@7o`0jsgmo89d9@GqfOzkC@BeTNEe$*9_9x6_RLD~qiof8RVgY$mJEUfbg5^dxzQeFw5RFf!(;+)L~^00`8$8N8z<_skG3kiXS09gNlPgqPsGGxs$I=L$5{Ish#c{tl^)fgW0hi;xn99$7BRPbFRH5Cm5q2@^>329u_d~l&pUCk3KW-#Q_3~!CEL+cR;Ujj3@^XOq9!6yRcS+NpiQ*$(>GPgUr%m=Fq%jw&(&Za!|7bExw6l_TvEx@r!(D60;lHM&OXyhXYFp%iiL1?zsmdbD}sQC5g!aFu?gY$coZxl%8)ilNE;jP_#u;8Gs#~A*;ykug{r8=wc9Y5rz5J3?j><~XZ+&&P01~Rn?ZlyPef5w1s$|;_G*}2iJ3(Xxa=1rX0fcXR-?C!l}f259?Ra8Ut{V2OV9Z8$+c=I{<voQW%b{M)r<P)*w$$NN$Bp6b3d-&pQjK<SE)#7Lc%Y!vNam38MzcMK#@w<y*Mr;o#5p()qbwHydqmM(njEgwUAs|D&;C^zsM1ZD(K;mILo$fo10HmA;=H`2U7<L9>vk<a-$pG(xaUuCv^F}l1YVGg=$<vc{>PO`{)=LGt!C5K_2ZrP*np41+NuBDsC|jLZd(l=Yi0!(qF%`|DQb24scfOiZR~@Uvc$FkT2o`?!pCC_1cOa`SbbA8o7N{H3=`<B>ZyQE4h?M_4t60W|go`_ymOcx*f-Hks^_toK#$GK%-q7OFO3A$jYw(Qbn~;$kQQ(b3i+RP|SRpFU8Ctt^&*;w*V7WQLt(`RU6fa30IdCYAG(VHGvEptgFPrG0{ex%6*>VTuP<WiG{0%f|8)-Gk$%lf>$=T`4ct^PKcfUKnQU5c1kvt47<It+iAJKTg&30+^xy(QA&oLN>bmS5B0fFS{)`pTC)HQGI40-wiuuV6GSfA2s@XI18pW-ajz}=6Otn}%kI19+R6$G(XF-K?mp5|icr^(E~v{sL=r_z;(y`<hKvuqY}=VXH-%iIRYB?1oRz;e_qQkSHM(6^GFlBc<HwI~Nw8XooA(2tVy=C$;KE~N8(Yj+S^X5o7HZ8>KuZF)+6m+X0wX$TZA(PN2$3p)cW)669<afL2oe5bJ+<KK(eQ$Y8m`O4FwkffdvL)iC1j#2dLI*qR5f0R!J<f_Q&)6J>>+V|$43XO8`K#WL<mx#KG^SgpaSUuLk2BA%nq7C2e9LV#tRQl*uaGf8pId@1JlO`^!TtXI+&A!4{V@jut0<xOxI-&g&PW{LnASDGF_jTk4P}J8%7M%+Gy0_<kC(~Fzw^XNE;!S>g2K_Yt00MjY+Wr!!lw?v4Uw?X)7xt6qbw~lkq9V#t9W>5-u_47nb6(tV8Go<PAA%?04DTwRY|1(}^~m&VJu-i4W8L>tSL;B1FW41Vbo6Wb}|9lxsp+>`tw_;=Egl6R+kw^EjQH@QH{kiF`B#f)rw_G5@?IB!&1g-;fFZW9G#GhPB2frpXSTYnFI6PK5ZX+NlJq5Ez+TNS?HUz>&W`l@>eO>H|9cXsbU%X(AEQK#CG+1%w&oc03m6WpJKy8VU~#9P2$26F4OtS@~PxlqgQ)lv;=5-n?S2s+60Ofd?6kLPo1lkgR5vm?7P-5s&T(w~vzO!XQC~%z|ccpr~72%AG9=3dOEDmVsn%XDSpYjV%~kV+>oIS(|C?WtbZ^7NmJ!7mKQDmlflM2FAyiF^MMDUrI>bqr>?T!pY&hKV_o@b-aNld<Q~GDWL?-C@0T0t2-7=_E%?NGrYVrmeObRDt&%1_ul(*Jqv(f1?py2j;~KPea}Iu<A!DRSq`hS@mEJKa>vMjH<5D8H{D?-Ib=V}UNj|Fjt}0=wfUiQ8~W;=W9-QE+pPZK9JRltl<)5?{)02~5~m|<=PsdEFOK(!abqb5<&fSuD(M^d53apQ7wZfXUdS3dEA~HBr}UacIXyNX9bco{+BQ~huRADrV-6|hW6x!=x39T3p6{0%Q`mho#z(rDR#hptAqIUqk5D9rB8w8L{oaK-57V&uvUmQ%vKim|6ub>D?2e3^-_(ZQ>LnVDNRU#XX!pg|(B|cV;A_ELX3zl>%(-c2V>hE(bfgsvjJT0&Mf0$%s5ArTzs9A8a<&9J6WnRuY3~eUhw6vV*~qQ(&8vr7i=$m2Rw-#Dr4}?S(?vDEboVyW%c$JV#TZ|gmh5t`Dh*r~hp+d(L>1;R^!ORl&Tk$*(Pj{RfJdG4+v!a_r;R*Kr%c3hIgxj+gV~5n<mhUn6g<jA8Igl5TC&o09Ew|u25#o;DQEO|KN6aZOq#@)WYQ!B=~FN)?q&0_M|2<;W?^9gl~4$BT>@GF#1M3ea4R{G1I;4m!3yvQ5f;H%I1x+*^r#o&g_!U;=zGHtlB2`JM?{PWu^GV~>>*-=<WLqNk<P-!MZU{|x+b~|h(#__f3a@}0`rMnkw;bXigY%(n`a^sN#E>>RA4Gps2E{cr<s6>dY5Zp%=q;Y?-hUa-Iog+<xT#1Vbp_hpu{LucVlYdZOomL&P%AI<D-g8?nQAEVi<;zJOiy|6~p2QO$rxfW3J1d%dRzSaUKu1cPtw3d-CweBr_n`qY-FM%*5k(Rz%QeYnasRT{)&gW%0e%tj0YOc1qbq5~I)_!M>wTo6drga?b0&iyyr{W$K(|oKsph&Yo6E=>H)$T%v$?p6ZdPCR(v9PKBQ5$ktJDPPd@PKNf{^sFmI9HG1dsac=R@NITR0eLfMzhgz1WXM5~!OP0va$I3U~pVe{ql71DAsQB85@(~Iug!y_bEER0b&+kA(GFu#pY;hFT!T|<{&vozfxzx!k$4}<drrhAg#oVN(cBix%&&WJEImu>^n(Ds1iD_3aqsHS>t|sMb8Ywo)vODK)#@)v7!zuUDIGH)oNE(y5FIVLQCws6$YnTDG!+B@KZ~-5BrbKbo8B*g08#77OxMf$9>8>qaT=#_GrTzYnsq$eS_<u*$VRWXZLZtzXE3?u1W~J*cb8`F5n}M-0H@lV8+!GXHyzn3!HWMD~Welk~s5IG{B?S}#lP~}r8juLY;dn3@jD~3%sUM_4NL0#C#0bNcs5}N#5DYou2r~wh0RkC}G)MqDHM6g;JnB)Z{zF2K-E+juirjUT=-Ab!eUyU3!p>J+;VUKVO*ff+WYNn;G!ZUa0!;u!97YI!^W&@Ti7A1)a6m%YQ=;v{4BNA&Wicrl5Shqipk-&sBl*~%)K1$CaJ5KqvuHJYOQ?X-IyK2?V1Knp{8t=xpFl(@gn;wOQtwim(0$khEIIx1mI5n}Y#>1XBE;J!%;@%Br-gHfDk_A^t|5A&mp$~1V6MKskRa1ZZ;g%Y#7t!_&vuZy2f@Q~U>MHJ2sExIV^mN%vvtTYSj5Vc#^YB0?i9C%=i5f$<d}XQF0;>fT5Aj!C>Iu{dRl`njgd#C`K`*P+9!(*bhXh>z)nWY=#pZSBn+SNw8=g!f~-s2u51ZkB_FP!@Ny%1Gpbi*YiQtKRwC;2F>1y~lw-(57{58|_g*cB(li+!GY+xnPdUFF!`dGaSZJXol4t?(zbfxNZLQthh=Lx^Cg=qZW+uNRxk{FvxVD$>LhdyzrqjK7vVb!dK6*zm+c9qkibJ>Pcaf+w?S=Z(uESF2j4o!%br%_dSlWvG{wg0KLZHj{n!dn9X3~3<1ODfr=@WPv=MqFPbXDCc@ir#wtvJHO$|4#oU?&ApBd9vNXS2de6J!}82UVQICFL@X3&q9Dk!|trSD{lezy<F?>vxM15CrRYWipN8ugtKE<_s1j@^~V<WNV)BsRy!aG02C~{H;RY)BSJ`m-zcC(Be^<GCEpn2&}Fx)8G}>J|k)0O(PpIwaGm*;Wj!J-gwngJk@lRb*)`G<#B;>>u)J8LSFTLh?UUdAIkf=P;J`gwVkU*WY|DG$c{mC&^m}bFzNZ|7fY-0(7*Yb2O?@mTpf~kh`-i00XgKqIXD3!<kxJ=C~)aHjJ0ZJ+9YEOD_)b{!iJ&Mjs1q_CaaMBj**ui=tX=Y4Wfh_+bGex9F-E<UBP|2R5qrQ8l-?X`nc2_xCnj9+`Ib&bX+kIt!wuSMGXQZde>GLAt5?&#bC-HP8uuY&f|=^BCU<CXZ1EGI^)J1yfm7sE1wO<m8QKw$gI$gpXhi<_`GIzae6osZ?l`&_RR!Ba;>s2HbzPXGl*T{Zr`Y!8gmu$YS{K(U}XuC%&D-tZX7r!;I-Wo0cLpCAufoYwisd2@vGPCL1bW>>?<P#KZYF6@Cq7HGdGvXlv7;;8l~SsM%`*F@28NGxdXkQ5ZrWpmIzrsOehCUgV|Pi_mP@@nwM3gFo!TFU_g}kTZJ24eCawt&MUVHbiq=9pY9Dgz&>9KGjz!Jw<zs4l}Ye?$cEdulo@P`w%-Y){(<aJQkd?jVcK9Kyo)4&al(-4c8Lo$3Y;i=D)&fkEMaT|{0umba_q)jugfku=Km2FsY3RhjvBOhLP0YfoE#?r{1v{`a*1IGdoM~aXgS-_ih8<%8hR7djn>G;%GQ95s^aJAD_ct`vIMf@(!Y<F^upUmfa&>n?=iq^PDQ31n71d^$-iV)bHre@zn&nfNZoAC%wMtL!A4-Dv?ZP6kmF-Pg0n64CGnts2ON(EsgT~Ex=JwVuPf5%I_$M5z&8|GkkDc7Vs`3w_f8UI`HJv_7+)uLJQ2N89HK)M>nJ=!QsQ_il(Q{u4WXp7FN@g?9O!|}r#L96)&@3v{MJqYlfR47Z(d5S%F+cYVJs<O<L3#mY?gr8Clq$eHa#Q5c-WY#xIcdf*WGmr;$~?Gg@Xw;6*Unw$K9M5w<ETR>qYJ5Kjb<0DarC5?0eJ~d6pAbheC*x?gcy_#L6wUj3WIb2HT#(PcBDl0Bs%UIx()`DB<Y(U3WG5&He4~!nu1sBetQ%1a%=ZO5`z>>Rg_+GjigkyEsd6{{<vhCRGqcw+mqJ)HzQno}*+}nT6r7mM=x1fAax}Sn0BfZ%2dSn;KKjdH5QIu#U9ii2Cu1^g<LU-3ZpD)EAQ0p4179H}qsad@_AmK`aH<ajtCXWT|^0j(uim34S3Xif3ZOl4i6F#1ZwcuOHpys6V-RJ03g&Ik}H7>;wlS?h85~plC?XBdn30OCx)$f<q@7wG<ZNQy0^-Q~N~8H%hRW@XX(TZ~(|)@JQZ+3MFdp>5MSy&kY-r>xFbMo=@LSR3>loxhvlO(~ng<^%DcFNdYu;UWI$IH|I*T)2X)uasWc+az}Q3^gAsk7fY0)*DZ}-R|?(|X#?{XO)puu>}A@=Azm~etDGTqfi|iP0`<5^nesI>3?2jzB8&^Y<6aRy)(E2Mt|*3ZKt>Vg?Et5y7OaDTF!ZJ(^PHfb3E^yik8IT=p3ZR~fh&LiA&EN=6#1BWE<a?vR`{<LfdWu?4vS5$5c6i)n~IP|5qC}0yV!Kn@o7VT6b}svG^f^HoL*#*AWZ12<M_>f#PA@L40$@5@4`ier*ABRK*`j~!}#|;@a!v9cDs0J4dqOLl`)n3ArV9eY(t4M5IJ$58wmB4!#{5EItzw=U>VR<-wt&g2LX_KW3xv4vCvm>$c8}fIw%Xr2&5s{i#nOqM==$jy{auYQg-1q=o;W`YHOS7G~#anBmY9x78Rj$aTl{rUk!1SqEPV=w)`XpVyTh}ti*0nH|N+bLYrBHvrGcRY$#A;F*ZUdW@N^Q+mY=)3Zpo*BaUhuGVxxchW5)<4bIC`C<Q$PEQXTOf)NbyfOr5o>%&}CtXLTxo(TL33#w9BBITh(5XP5tttypqO-lDaT|t1fcSNg-T4}McLRDK2KRRk`!`HoDK^fNEf^jlE{d!ZK`Gv<nXfedGTNi5y1dAI-=!LJ{E$43owMUa;Gr=V9&dDnsc-peHUd`~M_yy#NO3+(V-Kx|0${O16M<G~R9D}$DR)1nzl&z89i8NZcaMuXzSU`yy#uQM;cmd&6vh*oDs)`C{vM}~9yUr7ng+IaAX6)k@a%ialumAUqQ7&x6`9(NCU{4Z=Atms)ys#Q%yzAM!EyXsi^movOUa9hBF)lYz>3L6MR_RrDvdmlV07`E1c6ZJS-f#c3$2aHV@dW@(R8L;qLac!Q()dU8VSQZD%Zqw8Icno0eiBI;)-nTH^arflI`Evs&@|-;)94@}8RAH{cEOZ`!a-_ob?9tWFv8?G_+7hsES3g`J8Q~i#cITjV0+aVj@)iN3!WlCpOX_QKw>N^o`dQVPszm^6>e5pRFYPEbV(wtufaBxbA_x~QOB;^a4^QY3+P1W1oDn8srK6@QL2$LNW-U4#2E&g?}-*2!SqaGeM^#XwXR{xBpF`ZQujp!6f5g=Da?oy!_3?15Wh6cKP?wMYhOibH1+>w@HHb`>_JB9<4Xky3ZFH%1ySQ?mlHzNvF{s%hhjN=*e%?{t7t3_L$H<C0StLM3P@CtL#JnKLJA7VdskgI!>wa~vIs^DrjW}D89`fZOLc<~1oRJJo&D@;Ox_<0vr<+Y5oY1U|LV!avn&ZZKW~LnE<AkK$o12?Q&<E1)NFh310b=&4;uwA@xTh@p~CXbkBHY44+Yv0djEdjBV7ikG?7`%!-K-4woefxCs9m=P>Ati62}G#`|ATDM4_j**9<?bxd}QuV5^|J6>UPFsd)m#pJ>w!&QvfGFxHkQMfYxCiw_>=M-?B5oun2QPyI<2nk~K5{;6wU=<Pzq7zt+^d?aLPr#gcI$iu_F7A>q5R^8QLy*@sJpLmdya-dX|%Q}1Wc%2(p7|C@H=o3Q}Jn<$jr>0-gs;1TKTG3j*xKvRNPgLP#NSLhwDTC|)vx`V)q(1ckGNCdLCutA}B?g3}M-KD#Zh*pk#X?XK$3?ub+*^J`Jf`;(9vP8g`Ud5HVR>G^OKOAp;=^;O7BaJXne_=|lZ#UR4US2kXdI&Q@uy95^jD^mv&N70^lZ_8rwi1g!92_?JafqpSs82Nil^k@+LZV=)qVaOG!^ub?sM~KdZdE5ZRQ&{!+(>dBV)%<Ur#LKDNSV@NPrfw%K7_9uUVX2VrZhib<>6?bQ=+qon`7ev3?(PH$o#p5z34AR9)8_<GpkUKAl6%><Qkl&KH^ieZlBwwjw#AG&xa~MWGzg`NMEkD(Jm{=3|6kFky8}C1k&9W6HJz?3+SlV<I}7`p7DQY)N4bLE(^kh-NdCRf1T(xawuLy}P^@FZH4k>NWjv8B7XKLZOOVezJBbL(`j0t<FN|cJd8N;l50j@Iq2je5U?_>%9ePaYx9HlZECHPqm-~W?o@!*QiS7$N>&W8byt(e4xB5mb%d?;_PD@1#&)9)5=gF5g2Q+ifKnMW(zgXSpZ&?qG`5M(6%qi7Y^7R(7{5xAup<t%|wUB{&~7b?}FKzGj`pDVVS0e<17zV(s;oDaDr&1bbwtLzjZuK&?8>x%<>C~9solLmeeNB(`dOw5#n<|vXylfyxYouK7{5QwhuFKIC02_=qoOQzqkVrq3dn<26X08q|rfyFHA|n^dT>#z~6>w<I%D8DO{NEUzcREwRI3>r}r@WTS)c`*^mF`)n9LGQL;kqXE@Z|)zamXg?Uu5=_JGD68GYYMuYM!T2eErBMf4mg@QKvn#U$DjMzJxS5@#BGp98LU~QjF=@4Cp4UWNtEZaq0w^7grV#r3fw5NCJ1f{F`I0tb>!)S~H*8zKwAn$~n<jG00#_NOmI0D84C!9|mUd++Z0l?`A;Tv}D9G<Zy|6SPoS`79-#P(C5H4G<S^40KiWos;T2O{p+z>@nb2Xj6jfmtoSNbz!Z;3OVd!-p5H|8vEq*9RpTo|iJmv!E!ydrjnukpxt?K|W6MEfPOVTUJJh-yGFfkCum2K`aICAgO@}DOROXL+uTS_~gd?hG-g#>_tUd8EtCxaZf61jV>Cy>V>bFZZC+Y12Ikt*Fj|iU@m+c8|>-J%g10%_wjZg<*=$&!8cil5z!{t727#>`Uo##txvnQG(zz|OMpLI>7MO!;GvViyLYtVCL-$Y?i(K}$xS7-wBELQ@vJBVhCW?4y(vJ;<@C=h#QNz7arewse#aUF@WC6_zH}FhomwUj2!Oo^)-Z*QIaMv!S4-3U2ZO5lk|pmSv2S>_>-h6mD~+<aC)_paa^Wi9vg@<88sVEAF9+<^NtxNonPi&CgE|b5%WpEGFm^?oy0fBV{?d?YKR>F87!aY|?Q85l&q102oZnaGe!~PlL}@-}+DxgbwkwYJ7!2dbB4tI57(Sp36n5qN`dwig)#z%sq}I+fI4JP7TRvBA@wD*_<I+Ab*&aMhsjM)!$KbzyW|R1k((ete*ZIjH<x(z>2y&<qZ3pP1ZmW-TnBrvPwoc1Ptm!CY=0whKn;9u}@7#U)xakEK>n`#uQOg`+S+5jEr>Gnjm4yo;QzFlsLQDc@$a;wDrJ@*M{V(GC-b{DBA<w+~Nal&?KvCS0y*x{U;6Ehn;|<N68l?J}J9ik%6$RlRBq-pWc)O!lY>lIf6pV1+r^7!rI^{(CZR~~K%cB<VdM5k_qygXH_0h6!RF-F@M;Yv~>07B^hKg<dXQChD@E}R_sq`urAjMZZg00S1P!J%o@VqUlp(M6Fh%4Myr%|kUeT14$Btr~#!Y-<&yJe&Gi52!gb#5Jtsn$hvtzRGLxjGX}cr|nG5qp%1Cq=6n=J=mBMOY%n8P(Oq)0*_<0(<8EdO}ZO1+96B+#mxbYK%yATdSDt(pqDv1{gL@qi@FwSes3^Q-IQC`j@6S0TI2emAs|e$+FNs5(9}O?I2xT`NRe)ZO32CrA`vpOe&f!ypq6MHX`x3;q@51zHR}9lomBO8y<t_tfS<F4Z=n)eF2L}|HW2;-L9#i()vS)+{owmfN!8YDM?LXK2*|oRVmyTvJ8WGf&Q;e^5JN9gzP$zAFvbL&vZ-s4I<WoI_NMD!*O}xyA`7KQdrTwX?|#7se*A2HiC+{6G8{vNH0e5Ayf*X8KXlkiYO$5NKO<~=_WW;LybM(5agLTUYMKf<Ok3~le9Zmfn!K9X*xTUX>}W}(qGo2Z2f_NIUviPLwiay$dq4J|4=Vp*mJ>?M+hE5F<7WK_#f2X*5|{^I3Dep%+1eaYZf5110n}@&<K}MK~p^RB;f~!i5ix}mY7{C3IgSaAi-vkoG@-BUa^}wqvku8hg1O_1V}6_FTLcxgtbW+YliDETAZ(rIGZiCS4caH#=1-$Wpq1wy?*V$JL$OstBMYpUrfoPm)C+_y5*Nl!~qqlRTyiN{@yfW*+lksMhBP?Y!LyFlgfcl>1sO7C?n<*8h77!Y9!1{>8)WJi3#8#WWDq?|Bb67;;=L#2SU{1V>m+au$L>Uya>OS475=B%CA`HB8ldOm7xl)ev?|>Jyu#m#7q1Xo&1*jTzT!>?Z}Vqw=zB#{bK<cS2105=x*VN8rzQ;LjiAAICOQ65k>KMNtpw6!y@0ZBa`sJKTH<-m)Gz5!De+3jovRNHfI7rlWQsfaUs25H<}O?j&}xfb%Z<0<7~MXeiyF^=N-85bFhAJuDqNOkztTdlqV0b=!tr%4RflpXm-@Z5Q`=&#A~YhDK}msya+ZOwzi4@<XB@xAW3)(vE$F&0emNMS1etdH>b;3jeu2+#&)%l5U2ftAfYL(bCix#yqNAYoO}imjH?I9uL6UbvC-P!Np4BYKHK=sA#rDKml6@<%r(v$N`V30q~d2s!Y?HO0{JlHS)+5HH$>lBq42GXfXqP|)aN}(D$8OyM~d`bg$)`lA}@Ez2pSGx3n7$@T>yzL1-wUyk;+&N=5JBhpW1FKir|9}M5^EFnYNN;B97VCB!<gKl{pzZt2E>Y9fSXwj#$liZ^s&-+D}2R=&uk1T(u2GoOF;wz=R<%4vxiV4>1hiS*_0b+ED_TG%-v(3Y+~Vd_cuGzi95uH_RbfHPvYB?N??XcCFGYJ99<&Jkepf;<=+2+UK5ag*z{yF~C4o1kdmz<Lv07?7A2)IAyB58d}6G7HGqqQXTkVq)`%9KgO<<7^ok5MLHhB+Hpvmg--)?Q90Xo(1Uk69j$6=VG46c$eGV<WzNC9r|(u~MI1Zh_tfKNk2s$kaoEubukd!m-x7<<7A(S0jvNjKR07a(Ra%`l7&42pZEZyBX@j{76VB_A^_(QoY&Yd6-jQSq>_#97e)6*MADJ{tH$}4ThdLo3)1xw{bi8EvMP_1t0mArD??keuJVZspsPQC0u%qT$Nu%(P4dKNlHm)du6DjgofruK;1au9Vm$^8U@)nZTo(-IRVUf%PydxW601R3P&krmU5aa>$Fn3>!^#ldN$xe#51ZC7t^?at`w4xHCLn?<G-eS*5ZxoxbZHq{*N`pqSd%4{a@0lPSPFZ)ch>AS0x<es(&W>@|0rgpHulBGtJQw$S4|?C}tU_d=w&!5Oiu9*9>>3J*&Va@zZ!w%1ZD_?gH*2%*Y@iua6x8%x-H0KKP6A&f`kRv%>OPDZu<nFJbHi!KX-_+(RhON4@jHo5fYb1rd`1B1y)r{UIdB)v`*~U)w!o<eJ7$z0g!=JOq_py7#ei^>9;oi1C?6yj%qXoYGF+@Obx(g&1KaDO9LcBPqG+?&_%NMJ>ge=Qxp+m79kx8L!K??hjfYK=U#qb)NKywgJ>ECuu*4T?u}2Tb|Lcw{D$qy?x>5p_T^rK!qips94XETsw2@gGwd%W~)(Yjf2?y&lehzXcH$2fyhp}VB`>(V|sviJjyAAwnn9S|RyYEzFnM~R~crL8hEQVY-<~;Lu4csbQ5E2qp;cocgQAw3X46+O2YyvXR1u<uka?|#WBt_FMd@S=4)fX4dGkXm1;oH~t7GBgJ#ujc1Pc)8iJAe})@GKYJJ3XD&|6HCHe$CXE9pV9`GJ-VIc1403SyhA~b<Qmhaaoc#qoWeLCk%Fh+wD{qa43>;<mQ8OU%GxME?PQXd1W@V;DWl1)1ccwOJr+rP?YPgnh7^GLB-v0cHN@MkCxqdt+EOQuTNaxOiG=x%o>`<BM4$0v|lbZ>m%8waIg?P*cN0_Ih+1tk4%G1bH0>4N#*69?Qdh>_NrOIuc4mD{4Q+>3Y#|kKdh_<OJH6CG;{H2GRRe~k>*5SCyxN!Y|O`B+<;6!Lv_bg073v}bYd4C1Y>UM2x3KAV7N_J(aH;JBb-YIKl<ZvE{M7DENt=Q7Kn&eEx{htw(uNuacQWZuwF~ot>R%;h6CWc3+3wsCxIQn+JqD#`C$#g&t5t}1XEI-PKF3Sph@|b^bHV5B81qgqU9Weq00vRYe&2l!IN^Zl_Qi+tc?ca64t_mV@ROAw`TQ<32ZAr6*Z)J6kn_4avN7A)2|#2QmZ6wM8$Bk1ZPU<Q$FEH=qYqj?G*&0^;1H%bTG0R`4|r_H*3C!$$<Xml`<N!(4x0bo63{1zY(OKH6TFzk?;2(gTw&hCbth*tDuCO;4|i>z;KmfI#pM4GfHiUqIUqOe|$4VW^ABD2W`UzU=+}0CD;Apz#{P0!u<>^vEXz_NI?kDYd|t?X)lL#2CJ!);t#>f$#p)I#)9Ip*n%uy`=A~cNtUcD@7k5>F@NFi#$VqliGsc>kPVnI$c&bXB^7@YGBH1S5A#8$-nWO5F~mbtU+~smmO62+i-2(1@YfN}M7=i33PEY=G3u{2!QcOi6Km?23hK3f^KB8R-T||S(V>wz>7$v714@C9wG;zCtrKRrVq)G_UsLF+mY)7$|EQiv5MzAd4=m{nZjk8wJf6xOyXNKt=wTc*wM5l&@X?!5kd`xWLi)s8R)tRXn_q|7#3|2;do^#yk+e~$0*Vbu!RWvq(Y!yCm}eg*nVUV(%7L@|OcylUPAE^Pn7_(&IG?H~s<51g)wJ`NgzS8WgM8^N`GpVpm3JNK?7na;k}YU{d1iCjkj2wlEf(CZu-K^w4@fd{p+y~e-EKl2rKI&t9^rWgGeQC<MYP#M#t4!Q%pUMD<fa)~U^05C3nCs|&AbwnmcuQqmP!60KwA%+BGsU6-4P3TTgf@M3h3w}niPpqkf@VX6}_f5aJU5gI1tr(6yH4V*etcD!Z8k)SQo@W#0)=zgX(+3V%3N1<`>xeU*feaxZ9ayxOALf!OWdF2qcJNFZxqmE|saq<H1d)J9PKybcZG_Q$8??QbPP2@{W%M2&JeAf7;pauHjcP0fV^DU7kT1a{K=LyIRRQbh7IpDe}2GUFo?%=jFmq8@iTGeV|1}2J&?8Ve{53PXG3!^^y0m9eV`x_pRP=P>N1O_EJ~kp^H6P8du(@7AK%^qb`@5`+4yIA~2T5-O7!;RRUs)MFqqfID>M0{dKrRo46vhcFGNl%dSvQoX<bX;mmSzh-a9-k`RAs23VLcMvh&YpCG*JWz#N<9h#cTHFTKlMx@n9LH=djjXzk&YnYL>e@mn_<Go!XF*AaV7!IK|>30RD`5u&Wn%(wM%dT=<Hvy@U97J_@3vJ-u)7ajbQeqI%GJNi!y7NO7cZT|0kNzyly^S?6e<}?a?P^F4!_}?RbC?Tl@SFf<E-sqRhwcY!wQnRAghU%MpjE$nm$vmjzeoGCp9MzKA(<{19Surk0IC#ChlPr|1SsslQodU3en+dTNKL27%{F;bEcr0tmm*>$zawWIih}>7b43RCJ(omV-P+aeZq1GJM+qxJyfM$O`R5{kvN0C>PJyopDh}bEYt>k_5<$)cA_w)!&1B9TLPq)ut7-;2)e-sLo14`5L6bClu;HL55HXvQ6Qz-9qYm8prVFjTGq;CzFJf6i6|of|(>w={8`r>2SPKHjyZ3~B=wvN%^*#<sea$}mjJy}12m4rxFvEG(hPDAjI{fZmUT~|};v<WE6X(>0XfMLJ4i5JRi6p2+-)^<%Unr0T(aGXr1sd)gjV^zQZ=AOb%=jynEyR~`Xs_d~?~wu=KXYyNBM)$aTfcei*C=|7vn(>>;pVVf35;Z5*h~IWVA{LBcuWMLQ979*l8a`CpwL#7?ZiP>*rn>Qph|90EN`VjKdM+1%{vG!=t`Q#hDJ<be!3R~x5Z72UM%-Nh5APAGBsY7yQ4l4T8dzCmg}4Nn6vTHkFgk?>L&zd0wwF+K{31;K%%J_>SNM^mTmMuDXWGI@HaEO-@Ue8E9aFuEH-fcFKZB-UUvxReJA^QW)TGDSinqkr=Gy@)FwrNJ`X)WB=61QzYpO;!|Q;iakyvB@&SwNsdr+qKX_`y_Yf{qX4BPj|Bqa7NiK}CjIpN7Qfc?v&O-Vpr+IyryU<D~dN-GS@^7<?w^sxV6F7PtvN4&k$Ry=v4dC;l=}8@a^b!LQHc6p19N+?1C7GK1@^|JC-!Ls4mEkzN;O7pz^7b<=%@1a_f0Y>*(F(_7xs~u0CT=Uq%%HZpdiE49C(#?7hwz5(ZfBH5a?^GfsxuevCr>Y<x*)6*&Jn&RVJGny9AAjTIG~qls|T$-GcMT-K)!Xuc@|+O89us)4J$ey{0JPUYLXXrY)JS9AYxlk--c3H8hW-`qZJbq=EuvQr7DL{rGu$(0}ICa*fp=sz(93Wq&f)0l=n|7vP3gSk-X{{lQp_CD=^P9zB9%g8}p-)y71l-$S!dIgCJk{{b&SPyDgnKDxS-bDzcHWCrp;wn%<P|gBD}aU=oeBpk~1}2V3l(DRy)uB{Px~C!&?3^gPNH*fiMyriOD`b<E9w63L<rid|A&UCT05jd%u5^R@DOa*;odKJ4jd*Bdly`onDdD1KQHNnpY+L)s%zLopb(Kf(8kTxV{blCdY1LE1ov35;(G`*>Z(@JezCtxSw)|E)=8Lq*h(z#$uDJn;90v=`MmchZ(I2Xmvye^8u@U?haWY*2{6g2v{=*fif3^F{F54)HD#SPP9q`!m^z%x9OSi%9VxFHfWFS_-oOf{(#~Otvv5vyapAH8M;jokru8PKCw$!g#k!V7R#{i%`p?ZK88}a48LEG=q~?jc7E)?uT*Vb!CEFxPoB3TH9xeQ;WjzVY<b1A9FY*DMKi!rTW5}Xu$}7OOe!+M2a{BEfOoBsp~CIP@ezpHmkgwqD7N^_@zeCv~S*(IJuO*?AY{dJ#2S`>2wcqynLa3Fu9~HvwI|vRn3e<ZTMN-{~s_ZhQ)X$D%QyJtL?3DvM3xlH03<ib9LFfgMpN~)!MUUXhw!Hhm9l{ZnME)!At0A9bkE{eg2$<TI@>`=+5u*H)Q#swDF(snsS@wr}Be@N&R5;8`Cf2IyT*yi%AGDE0d4eBO$eF+sFz|mN>phgg{6LeiNETtBiCbld%-|uKN)mO^dx7GdgsQInuSdMXFB#h9TFlOdCNXJ|f>{z6Wr79hZGtVFW+6(`yG}-H(*6+gDQEUA2u8m$NwbeP6fVoe!tHqT=nz<5SNElr({R+v!e16*L&8zXF3IiLWrLv7zCU98rYDiJgx^ZO|b(Ou(dWANo1kyB0C&5x*HvBtO@nv>@2{M&#)o9K*DuQz#;=0;KTIE}hD2$QEQ4>Fm~)DXO!r!tpx$*lBZmQRTJz^98b!k|MOLZAtFlaZ1%KTEq?`gIc#(;Ueg&qJ!^WIPrZ=@*RaYsL_<JoK;HMb$KX&C*tZT%vo5z&@~}zv$~=1C-T3K=w2ymRnzd1oI8L_49n;U5Bni|_dlSGbomOrg8e#};5JLu7WcA?j{&<ESoS-a8icVI;K*%xSC1{A4;-bLY-OkQQTRirI}yU%lItDDVTa0@vaT7cjRD9gMj7R5+t=5w{@TAV6;Bma0|k#KSrcQ}D*0Z3a`a1G>$RdIuomJ&n37BS%ei((=J7Dp74&!W>jOO`L!<F=ZELIk2fBr&AWR^D54Kh>j9=@qjzd#j9xLgzC#-j9(jslPwY+oh7HPKs0@dtmr}%+sJil#H6flocCEQ^uf@xH6dvYumq!cyJ@Or+5SfjLoxL}4X+}dDQ$ojVL8ARIo-Y1?m`$VH(vtZijG)w#kc;>tmg8tF*y6pwpJ_a8gw}TqzE~8zDn<D^O7Nw{ujLk?zanw?=A`C6ATE0>~-U3+b+fa1uF6Y`?`re6hr>wojq;23iMENs(i#ZSbfqv_Kx5Ks*qWQY-&<tN2T(xV!l+0E@QbEln)B?|G(az%`?8zpvXXQ$9iyGu{f*c<MW#G<0zJHpI51=Flf3XBTkSo$n0w}5lnBv7BRH%P(PmDc@8q|H!pw*8j=9l+;iH3KU|C9I}wgL^}L+tOus9it_gpjmqKtR{*3TS{6!>ql-Mf3$-031hzvbr}{6N(2t`~BN!wiC7Yo8t4<?H|yOA{6;qnw6NQc&F`(I@j7Z2QH2+vFYl1!U-<9Z2}Fq?;HtGZ*-4k5UT<Mp4UmSQX;bs#!YA9lMWscB3)9f_N5O|ILOMD)M2e9d0}&w3-i9>qJ;(;q1V%(Vh2%Blk8zh9A!#5&-ebEpQ`o;3@n3yimRzIe(pdb{oz_UkM7`YOPt-p#2<v)h5#I@JGe+P=fKnCfXi3TqdXnNicD}d|L^j;fL7SD)Cs*V(4{|8RJ<yDtt`*2zbFEB{a+A;FeMj~ID?(_*F)%5wN*u1+Tr|Vl;Wf-?l=n0{CRPPf(G7}!f^&d*~<aWz*NnBhx!h+7r$^S5jUmCV3hrvOjE*U{|?vBq=Y{hs#-plfy+N{fiROW0o53P@ALaE0CSB!V3IjhNiMg6OIs{DV1=ZrHN=upf=kuS5w0mEA?aEAtwjl%=+0OPWvUjG%qlXOa)T$5qdr5aUB%l$Ja3`dmLHQ;Z~#3egmn>#JOdJy{3juM7zlXvNa^PKypj&Dl(;k-(Se|i{qgU1m#(DubNpp;ZS%X~CZL3c)G^Gg-M0USDB8RkF)P~Kx4xVMYU+lNzgtSaraNYah6?I@X?sikojk90ckyF&6PodFfi-?nlrP$Meu?QQXZu1HIgRC@`FWLEZD91=cdP9Ww<Th<2r~uTir16d;|Ub<Z&EcqT;P+xIee&I6%M~;;7%WIki-ASJDY<ga<7A5Qd2jE+`=~9%2=NhZC!oPlDJAi>&FXkL1^w-UQZrpJTvT8gBC@Fly&JMA6S+8{cHm1+2(?6mDM#%*;$0%Vwos|yy-tsy1bcb3i}4rvU_lD9*65=7J@GV9At(X@Or^u#np<S{2Oh_VraIM!k9A$i~18X`){+ptWf*6KQ|mAr@DbmmD`8?Eq`^3qcHXohm6yyn)}Qp5g@%=cn3z8dYvy|m*Fm+wT7lx<GYE&7f1-y4&oJ!oZxNNQ-&edRHm*)Kawd^uacqREd2)1Z5dA_`U@Pa6CET2U3;(m$1KnMx@Xgpmt#-G?8ZbI!InGI3p9t8By|H0NvUXr$y1~?!k_dGFI7SqFo;A|@w~y-Fc+b^2q?oE3>qmD_dv6M?^RKel=$}bpm-^pZZv91s<BfRSr2HV=zAvlJKUy*_Lc67-|Z$jk&sI@?INl!R<r>lgm&x=zic^+KSCtS4YRz(4RUb;h`AprQ4mGn?PI43&``j#*V6DGj16U`akO>7atv2Ir<rb-R=cRu>(_kcjiuV}fTcB26tz!JweGf16W7c~9!Ly*tC+rB78J{2s)tFw`LnUM7YJku0rbH3D5c_QkJSWQ3vT1q+djh}p8!9InQ^1?1-ohBFDpr!V7es1U1;UdDC+pB&bBhRX?V!)MFsx91q6~tx-1z?5FQ?ZW>rh{XP-0MN3~>RCg)G7w^L%PPCqJ6O?D1Z4lv5~aI`9Wvh7BQrXy3ic1jXxMQ21j!ynau;&t45lEK^MAZ(Y|5J}dbv3Z^1g852P%E~vR97Q0|r!|67P?8VK5*7uQNmLZ*$tfGr<I8rC=xlAe7s{%rZxV604+wcMjasS;JGEgLze3Uil?{@*eHn}}2iN<I^B@idBEc=FxCR0Yae!}&dcR}CfAT$J-h=#R+%7AO@lJ(zBYU|V@&J_vwnY+(od)G-X&uW{qd~$xwtYFkF)1U-25-=pXgjTE3;m1)(E9ybH5=Z}4B&^+Ek+`wWvHk}cQjF<fJ_yhC__lb$~L(Qd)4@xyNUghV=G#e8r_M0Nwfvonbk?`%94(R^HU7mkkWsbMCBjT7mR!6>=Mm9IIJnnBWGdg_h{@*V~{qel?UMbfQ7?w%L)emLoJHhz?XwyIuRNy;zsUK`za}{3nCo70B+?7lzx!V?%Pl1J5@TK?}^AfL#p@NW&mpQg55}}o=wMoVZDI!YAeFcL&hzIv&rW5uFH)Vp$_`Z^>H-EuE3&>J<`aB7&>5wZnB25`Fo`>>yHgHnhJw1YhVpiQB@bG2c{a4E-Z|Gauur;68vf$cj=j75k3l0C_zR-wE7rM9!tJ65}l0-W^o~iG_c#66JmUW^^h8?hb0Cba8ZBAAtBdicy9HTLQ-i`0}$?euQO_SoH`tvP}YgRv|-15xB@ca_=vBxp*TRNhEPyx(dhf{TQkB+m7RjEI8B@mmZjalvUjFtXcK_n4gcp2R}2(9QYFR9vwYV`d0WA<O9w%h!=$I+!(;B<al|yC0QTS!0;R?Ttw5Z)e;aTsi2W_a5_lGP0AP8p44m6w&w9)G#r1@PT{V{;sf451B0PM1*U|^DZRbDPFR+0k`ic*unCagkQbI0;f}<mRsP2F#JO;fg%6_bH!-4r9C(><w{BwqMChw|-5&lD*ZHamS;{mrWuU(aZv>R%LFoMC?t)KZguZa}Vbqq#i!1|tw%_dV`^iUt&Rmton?k?C-SH+0S0netNs73%VV;uDhgpP>Df;YTj)G>XbQI1$)S5O%a<fyfY^7B^Cl@(JLZ+o$dR%B_deCIr{NF#(0lrmIK${MIguDx%L|NY`GKn0n<xW0l`dAD#oi^us)@R;XSx>qdG-PIY<1rJdAoi|baBVx2d1M7XI+m{89jlL++I6NRJJZdR%5J$BrXc^flU}$2rbXmh6tc7*JZ*~?Fg8+eKXatKA1|{@5Qc29SzCV3J0dhD<_^%v;GS(%XQS+J)3@J7-qRRt>%Co2%bt-`6Vhl4oK~RT^g37DsMPYeHD?!W7p75*i6=ec$qZ1M4utx?hvO|D<Nq;n#PCY=P%S8}IP5R;2J1Q<WJfyP(f7aOWF&z6{M65{%3MK-j2_e)qp41E#@N~^it4&yJaFT@(CL2>G61seA+Xz|M8PsEa)dxT>-K@l!Y{_HhCaO?}BW~1k;uBqCf~@!^AudHotqX*SC$Y~;AeL$XU17K^2Qh2GMs01O2e&&&^=Tlk5a=H@%FWw3s$T4!UC$<~f>D@61bj3QMWq3x0-AJ*Wwnrb)gOd0#KdqZpqn?gJa^vqEfKxhDY1@XNTGQL+4uS8C5lF5)w=104c8opz1%g6J+|uh5-gc}>lIw2TMnkTr{%xqo)ga@5PcmbbZ}3*1R#uL)N+Gk@hD>gHm^SJ!dVT<mDk=eT)|J@T`qg~utie4+{3SYBge0O<`ZB3$Y{_LDHA-%<@c@tAOITQ%v;DrGN?8u67D_PmUB}?Te^-s2EV>v7n{G7&Tyc6*gzvsjKW6UHP;k4Nnr;v2OT;PbEocvV{36@N9R264pRPokykwmAAPUfsFEC#Z=<}viP>(-Jb4g-Z^uMaH>jFym&>)I&C6o*tCD~@x@&}Q1|SYK0w;r7&j(j(da+vOYDrSh`6aMAf6(VZa|E?aS_UXS0b{0a-ceTL*sW8si~eTt5y%V{8KPtXBKudG2SUP({&Sd{SM$$o03!rNgt2u?$Pe$lk{AB5RSbKkSY+?{vMiB3?kXJ4kF<v+gd(u_)zw)_diZUc=Y`+x+Sf-$H;<bq?F6mPONv^!D_Mrek=SH`#mmjFzRVMqvvpf{Y?v4U=5LK<@3m^U?NWoj;rjzLYSZqC>g1FN>RNzV6c)04z)64L#gH>GhEsRzrdccR<91X=Y<l?I?q5=&WO$tc!ld`amcxH&R?(^K8LIf71K{wsEJh?hFK=NA?Qy)!e%M=gB)`)6rO{%<JB^=dYA^BRGpxJ%q^(1~wu<7!ctzt%NPV=*026p%O)9EInvAIwordDb5RaOz2FsL@g&DDbUhTh}0b&Q84~Xt^SE>|)Q>MaA_F%^g0}A(7Eha%kLeax68{oNh@wC5LjgEJ6aZ(j+E*4V*y7HWIa<{}2E)NnMocLeBo3r%C+L4ngRRB7mN#a9sgDK;HQ21cLMGP|@TMsJ)mqKkh``}Xvv<##;cE6Tovh6iYuA<&{Iu~=^t@-v)GdtDZ8*Lt)Vm1%S`&b&`lrza#Z4rU}#^@U`6&*;HPh){Ekv)7`88U8SGL~R%ZWBI7k)bRA_ing?5_CKZXor6N_4gikT<n3Pienp_PYHDjpH>U-Mm{Wt>FStYUd;5zF4Lb>(t+fpSYOqHWDc~%*Dr7uR?KH`gjY@)9~)1jTCqLKX1@8^Lol1c<6zI~nb%D6MtFbdEv*mJdB$bt9XNiIo3_h|gsCzm-*%%de%YhHwggb1f`F>xrUUp+VUXX=6`YnUDbSZ8pa*|L(TsfYgazby*|M1FrQwa4kh_EsgNIbzm)!}!$-0%sDC)-pAXV(uA1ThQ$4$3=o^h{&=V_N5<4mt>JNb?~p~H)<h_`tbg<D?0uPme^>XVqH&m7H1T6JVq=je6H60BA0QX-W~bnGh|*!<=NgtLazcP`w-&D11h?TFvh?Zn?dM-0HxEqZkSNv`UEHb1#)%qo}1nbkmWk&E;RY;u7qCIE8b+-tdJfBp7+*o(nuK%B0E{B!nD`0~0_{~pObVo>G{UQ&z!A?n45C~TKJLBM1^hKBb&wQzszO8&i?et>^U_OA*BW1?_r%f^NsnNz33_u}~;N~>5qE3hseG3O*U^*aqI^H07vVC(%Yur2EZNg!gi%8i3i|4VgOda?<7FwDM7GiCbwm1|n%b)spKy*3ZpRy!*D6A;T<>o`m+z|(0A%4Jk~s)Wh+DlzU#3qY8wJ5ki(vWf>9zDuQ$cX|DWU8dt6R?*1in>9<p=-*Jz5M#8zohO6~t0|ZP6ibgDZ{KpWsA8hpt!$it#fw4l*n>ilo)m3msft5s@9gSVgSVrjeEk0LM4()}5!oPXp-8rN^w!#}5nPfpi0Olv<2cBb@O|h$oo~=t%U^dKVulP}MA0>viPW<MrT05X^hLv?!D=DEjlcse7~R3rt3k%Pr`N>qE2!T`WHxE^$zi}ls)$TWKJalIuR=bkVh_$<kZSW0AQexTi|ZX0R#7Z|PD+i{q6wg{zt{P!=0dn}qW%I?&N`y4Vm-2<B78O{S20l$nfsfIg0HrmQ+z;xr&^`zLfK|t`X&Y%wPcD;5ZWC=bL`FXtE#z^tlC-!%wYD5E0p@O@e(YwfdmZpCQMGOaV&NXgQf^)VxpsaA&5mN?a$}>O{?%#ZQ=650^@;A63VpM>e+D?jl~>(gtSCHM;(Ov5t37q=t-aR?e=ZCDBmSu@PF6(+4)pt(rl<z6Lh5XU02`iUUz{8ns~`oMr|B6!Xb+p12l_AYgsqg3Jc}6>R9*WelK=Fv78SY4#FUqZP?l^xT=T(2|c%p`^?v!Mg5WVp8-G>^e513dzaqXgKE7%IQ2x#ie><q*UAe`8$BfVm|?@Xo=KoB>x>?~&QT7hhf0M-<~LkQp-X_DoCmGi>|#f^jOhF#4N=<JLnzH7TPFVsWZOmSDiswF124{75Ww3kk>PKBTurXL%Eh4K@;=OwGZI<G9mccu6a&F=Kt=G(C^geJJg6SUD}1XTCnU8?%J8%g9LWz(F%Mu--wd8!Sf`a<Qmuk@B^u^QYG*v_nnZ{}Yk(lUP!^_SpSvaZTA3i=;iemK?7m6H!M<<JSKE3(nU2}uTB!u%3ABAGq_omXr>`lUCj$ypU3mx@!r|N=+(<N%Bx*t2-?9w{pW0wubyi0W@3WfPzhrFrmC!f`P?ZGcW*lFHdXZ%|33cuCd^DXf=@e*``Z<ZOu}+Q?n)=+|I2jWs!&&Q)CjM&rQHz8x_D8)~AZ&ClM~ha8|8y>b{ajy5Dz+-ImgwIsjcf(Cr#?St{$Ijyrm)8at%uh$dhuG<b`G7xm8vwbgrZDnKi5XeO!UpR82#KUtzEKnwKL_ln3$is(Hr{&0ZM7|Rlh0oJ`#Y9&7-mDGQFcsK<ns`XKVDS^#{=V>F4x-&kY_TEb+4eGm{cs6^~wZH_qUs6FV$van_-Ur{{hg+`%`()M4E!tTNhJ3LLY8hk;_vJ{m~tnd1$}FzEPkH(q>5HAtwe<4#^Ja9x6A9C;@>Rf{v11dHyULyYBI-k;3Q<e^@{tjHV9z%|Z6kEbeC62ZYQyofh#lQ%u|!iFD_t>yr%5A~B4@`)G<15St(8wSRS*Xac1KbXMN0-cUsb-bZJ`P43=W;Bb!#AB7iN8b&Nv59&**a5&KmFpFG^GwXc3=zQU`6fGprn03b|Lzpv<&pY*50?aG@-zuQ9+^z0`T9%(m-+otLc@_P2X5BLJ|nYdb6wXUDGu^x((A)IseocZ2}S-+>)z*#y(G1EGX5Y3o=a|x2I_c0=oXA56;&g9<M7Pj65xoto(j)D>XG*Q=e*Ck{K{6)(njB{RF)|}Ln`?g`g@iX5bbN9QaJUd(SI!8k|zZi&O|OrT=LdalAF}BzE(Zk<PZujmOqe`wf~g;GV}P&u4b!fUGotp@P8WRN4dNlk9SI?1?TonznNyjS12U~Lc=j=z9iFJM!RmZBa*b#a^c=MoNf+}v=jgdmmgaBsELm)gKjAyO=2wzkmC>b&;|2XRL;DtnXE6?;}1-*t0EKnb{o4~&*lR4w}>E38aL;r32GF&fI1o}<~l*gs{P6%%rj49D1G$H5dh#*t=Yi@#xpyzKL9YH!2b*HhNu%3=J3&?Sl#TfE)%P=KVZa6v<MK%!D7v2`eB@R8BCrf&SnE&L8z)bbd{YqDilJZO2;q-3@2pqB(ouH9CL$s?)a3OMe(m(-6lytRxu@t6$cfT5{h&$h4D4jf;vukOU9Br+*>`XzD*lfQ+;RGMPp~|=30Sw7ksF{QKLka7?_M_TJ|+Lb}0WR(lyAxQSMIU=Et6Tw`tyuNR8kLKPaeEw+j({hvsBQL^sj^gMBVU-)Hz9^sUN)H$jLonv7d^#&?P&5|GG?U=B&4&`7M+BW55LOEfdlH=ycDhnn&BF(OayPo3=PDDweWvem+w$8wt2GYMyAh7C4CcOQBW;RSWK@bH$es(GmTN5O1&OxN+VU{=9X!V@EO29T%0AV?n*i<1m+Z=1=z<&3;Vik%L5u6Wa01-1$OlfYe_j?3*GXRCq5v*#8rH{imNOQJhFNsLW%o@IaoFs#H$DvKkm-9uX4!66_=AF}U>OhgyC9@x<EIB<$4Y(ubG40C%VsT%l9SJ8It=F(egW*H4PG|@1ZJdg>se<GrZ35Eguy0St?MIrY!R@4_&??y0uH=f9$8Z;KAbQyGzM82|`oe5~Y0~0Yn@&%DoiG@dpG$_)nI1ZtO&gmZQzr;Q5DKh4JnVWA$#NVw<ke4|$z{#h2SI&~jW;7X$g*R~X$xy(!_0<>6nHr*!RC`;=1Q1WeyVs>l<y-HDof~FB7xIrRwK+)q?UryN)qv<Wm&oDu`3B8KaKXZn1wyhP>Lo+-WMSfmU|QX8afk)%#v48`wPr_r$B}7xf&r*w3LKEvitS&auerUDeWMtH=#1qUxfRrR-Du2+>YE(A%ESlKnjfVnF<0PFD<*S+u<3P^JFS23`(Z+{l4PxE{_0Pj?6LP<qB+1pprb+j*7(d_?gnS-$FFf&KmLl8CbRbMk`G-jlK~yps+7oasnOJYxEd|#=g-v7M|hdRTXf?24zs;TS?fzfiJ+V=$rCzZQS$jvPS6K|eIBf7ZcngGp*ivg8M1dXJ}NzR5`a%A<EX7X9=ho$=L(){#&AlNGkE=2qZm`P5o!>lzKC38i81~J$3W{qf|qpj9bq>C2RAvF+sy9(uGcx$QPp9z`Je;Rj1E06<0kTm)NK3`nNBCKIj88Jm&VMA`7~*QLa62(BJYOFxaOP}7x#HYI#+v0tAC%e=IKF3%C{uej*k`i(p%;;raSTjXc1sm<+K_=+8^5I%%K_RY_f!24i$?qo>Ws8E@g1cpvXJR=lc~W*jRcAIoP5*mO+gFyrMDv8U!S#3BJjt*?~473!WcTg9n;~#WQ^<HE&e}SPMeA^_{}*1rVyuTV!;Gd&&l<grwUaoW6D+2TZja{C65Vyk0&kDTH4Qx`9Z02Hm?)<prd!@|*5q?Au1X8R!!2Lyl?LTZBN*`RRdsBWKQSB_ZyRE!}&6o|g_vO_pubPUZ-aDbm>-Ecs&l$ritKJd2Png%S`cxINm7_^X$R>b|fhK9&bjIvv!a&nY5(V9%!foW0CV(Nns@f*V*_XT@s@b^p4PnW}X6P#KQF^#pxp=uNsD4c*{fyY(H1EE+@QD6#6Lkwj*VROFDAE5^`DbZ)BY0C2AF?4v+y>`%U)f3^3aN+;A8Jfltj%R34{(8)5^;`=zGjqCfQHX9@P$6mLLRMbvBc+BHIMEeBP%{w(8Y1*-wb_8;aiVQmF;<|C`1C9n(p05TyH$4*gV)b<g4f0imZ5KIOpHcB^8ud;PF@|ak^fZ;29&I(ji`2d_=tRK72*^UE2K(X!gmXoZIsD+LaEBt6-e2T6#tl02P?rS19}@%;HL#YK7V;#Z<v}2}RVJa;2mjbB`pWlBb5j4q_%%MZU4OAsTn~i~Aw)A>5ed*z@EZfa96(W<Qm57y55aBB<VqX`XCk=vMouXTiU>!}cu-m7-2L7)q|+PDVkVLSU1ZSP?#meZ(J?mpz<`x4H*@7rNuGZ(r*#h&XDXV)t=v9UyUs&37FJ@OJM<JOd*_vLB)o@1X{V<>Syi3zBO|a%%<WxP!h7Tx?}7i9AB+O#Ox~LY!{qaMS45Wy@UP)+6yV>J0kkm(OmIOiMgfcZk@24I<s)nO%=03ZHbo0!y?8}PL}fa0R81fRsWP|a=tB92Fn=$v)-t`4a0W#V(Rr`rvDKCPGKX&_{xv%quwzlbE}=hdQHq#Nc>ZBY&cs2PNms<VcYT_Jklol5@%seT-oA$G5k_8XQD@(}lL!*aC$zx2!_KJ$9;sa_!a@V+N^4$L3ltHhrmlkOC2NqJ%440$GroMoUc9I$1U=&%{n$qtC$>GH=KH$+M9G+04Lx(!ZvLjF#R`*kr<fU!XS0K{NR4COos0yVE&vlr4Mem{!SxljQa|ovNYfsh;zOTT)q5VFdA0IX9d2-<;qelylp4OE3oT*>!&2kNyf|~1niFp!XuSK6o{<KrykK{^jS}1N7OaEVqf+sVu&+P~y%)krGl^^*$#OL!`EJhF+;NN9xflNJh<0a1o^N5R^asdpfBEm<TrG5V5QY>;g>7b!)o*12*i0^<j>mQ?EjOo4<LP&|_V@2hS$ThMh7^;vP#MV53em4bJQsd1;DBg$%Vt$}Jn)<c%C?Mtws=tdh1{k#3X;DBGVOqJ^VfP%OP<inqRkn1R-qr+@|S8sez5#i6P$~{$T_C`-7GMlvsBEMhhOA~v-e$op!}s%Mj$^2viDN_ACSM)+d4)cyO7b(+rd=xQ$YS6Ul-W6q1O@FSL<uraWr`7{E>GLevSzP`Kw`YYcTUpNWMieGxhy{GA2uyt5`)IsN{3~f=$&ex5b?1vZ~cydw(0N+r0boL@a7Ia<&##iVP-g*RuQFf_XW3{GP(YAE46gDlik`Q}=M>;6F3Lj6F7XkBJ1Na)YG?xAyhiZ%&qUc8+^jfZFyHVkW2-5OBUWHVFR+Hi7-I^c=l52NHXHYJY5P&c>t;udNH{zoo|gU}&+pBm65Ih3rir4{Z9!b35ZVJ`28w^+eRUcQa)+dyq&&bMzS3R9FO56H2nJEFZU$HX;EcuojEW{&0VO<j?{{Z|q7$kIev$mjwZ0JS^-+=r1rFxiBYMKBLJM-xo9g)L&TO4ByqK>WIbSr%naQH`cvq?@8gD9g7pXV$KRPl8}a@w83`TOgNHwaiVMNDXU<GMFs^~RdkYt5+}Era+zT7^|O{~B<n#zK^Yu_lwjHPLc5ROW#Uda67n5^Jf|nQkhtc_V;<UDx<(c@kIveROEDZSy(k6xcSCXl`|=ecC8}wdROlQb`4vI$9h}$YpnIVhR_TKj_oysL)_~g}^jMBTf$aH77~Okz`8S(@HQ6rYC`dM=GfX}+9FbvuOl(i(q$~h6`Nm}l(PErie}GU}zE?7YXnw?9rL?VsK5e;%INt^$#ZroLBT6kdtGD17BsdM^hq*0j8&ypn<|;)bkwxG~>yd5N`lBQM4(iaRPf$`nH|kM*#m<=ZIC#(4cf;Kv5`Q;^0nl&)fl&%e#j5`r-|*V+#Sis%9CFphmo5teG?v7q>S43r=BjnGhh`xS_YeZ|Uc%!WOr$54bo`~&{0{gx4WSKwC?y`!7w=rF-9~AveJx=t(G$C`)l?mY>`fdVOgUr<vsgWn#s7-9eu%uNx`~l+gL~)^gQO;fj-()asc|u6$L)|VLlHC!kp*D7j>Z!OZS5PhGH+PR#7p6fm6kHT!2m4+Mw=W2;*Ay5q05V_r1oVD;bCZ`MfXnt(cs#!KWzOsXklL4HdXs_D7V)97OnP?N2$ppHx~h_dY&l(zi6K@6k)pSMisxgt75_psn}v{D7L_oIr7XbL?L2>6f0e5Yy^=ZpWKm`e2f5ph^~5KQx(Xh_NG_X<AZ_zmh0+-Eh3H|gysA0P6kV9dO^7}l|Mt^?Ny=p8}i3t!Y;Cu?$3>wX0vY5vX!piJzPL8_vMz9(kDd3l^Wp%1sTS<7$~*<Uo;Y66WTO8Vm3fSCNw>AD~o+hl#x?Eh?@prBry9P20Q?Za=$5@Fn1g9o)zynEJ!Btm{LrNfYc8(0MW!;p4I-@pXhc9&IYuChD=}XYii@}Ql;y`{&{<imp!dC3Y!I8aE}wb$OQ*Zz9*>a2V$Gdq#vu)*FJiNfzjhH>8&!|(Z7)!$3y2s<*FPl^I?*}g@c$)T89D-x26r?&G-yY5ewNeeBfg2BUXTA8z`Zxf(9D7rt0-d4j&fnXS>5!`a3L{Ai?(dK_zjx&{!ec`WZc;aO68(EiQLqh-a}b4sb(15V@Y!a?_GUyl36cssknzqQ1zHWFVpu1>xz>z|?aZZyXm$+8S6gH+&0fw!@yInvCgczfQXX11BLp%c$6}=qRgrN95M78gpfc02nEjAOU!FB;y+s|7QhS86dyuK1d+{);NG01c)-_>uRshzI5Ll|MhEdw8c_kfB(d#`~(w~{}Eb=v2L)+P8olYkZp>l`IRAKNiP?hv>9>SRXx~uQ^aYU<j5itz;QbM_m>6(!nH9j1!q~X|L$}A=uA8&#NH^>K>Iuue4(S1qc@N1@#e#nQWW&8iMEB_vhO&Pwa{0B=-I37prg6XbE@*_6x5r<fenhR&64KeU+S?@8(v=>5Ati%8#pUm!Ee3xLVw@51C_NDy)U1!(9FWS&Y@dIUxSki2r&kw$H=O9Mwb=n;IPH4GdjHE<f+3?&MQcML8N)jbLBe@MQ=HmQ+(YKQ9I7J%125`rwcw-&`x5T-Rm7B8?zv-2Vkeczsy~Sb|@Zia}IC4#=&({#BEe6)uPviEj__aDGZQS?<H@S;82`XsCRUZs}B&Qg0-?uqDglZCr<|IHRk)IR3ef&nKW}o5;`Tw)IBb!SnCl%5-`3veF#372k~1mz!m2bAyb4-adun#!WOap@Pm53R+_M9(-z<BX8Ax{+MpuPcT0rJf$FbawD-Tp49RM_X8^JdT(PX2%R+EaG?uoEJ4%L7Ts!&K<T7t{nA1!Sd_q)QpiN2i(I2)ed+{1d>5qW<zX-TD`Qs$NmX9jnh&JD<QAZc;Sw(+#+Z8$Z6mhkZX6GU1YI{mxj<99;*Y0?1WBH5-!4QlqOO)@;<U2%bp)CcE<Tjlai)93ty{Dva&ioZ7mFg5G;xu^<fCXCXdSfidey|uEs(*lffriqjBWeeaZltQnmO3$@(*j)+d~MAi?YsGd8t4!4Z}G^XfZPkE0B;r{sW(}EzJ_xn9Tn2pf39o}aV+m6_Bbp^+>!MIO-JXocRZefcvNkL4P#|{ssI>d*|ak%X`wJ`gq-3N0CzQ+XvGOnF&?cfSQ*sLfm(JYB~OSNNQEJuP}g45OF*=8;SFe`Da~ZZUx8_&hsEMNH*YGtq<v2@X~B?Y3(^{pOGC{dv~9#zlJQ3xs$Reqa$(08(+;5X8^tPM+a)0KpLR8?Vp7Ba;X@pyGC=Nwi{drPsc*!fzeZyzX7{>OeHTJyGLf~1apsfWm@MXqMLlcb26C^ve&giF2`gIaGEPZe1L|DM8p=<3iOaaO`8X8PL=;2CCyAA|{x`ELjK>K}z^qH&G^)%lfLeWAVLvWoPhTDNdeMR-;;Y~}Fh5bnfO2Mi-T~t7dOCfS5rLWdI9zcO&`{CUzH@Rk_#@I|M>Y;Uyb~8z+(xknf;H0dLOc+F;&wkrW@XM%ARmMyS>$knpL{RM_448reP$`h5Lu5$3<G`mH;S(WOJy>rK|2q>5T7lhpjPzv6F91iQLG+}(HaEy<j5g!Xivx>K72g-6r#0Z4~OA1fs$ee3?PWkt3DniX>o_r>h<bFc)-^oF*X3A53B2xt#S^K`154>Q(99*thJkK5!WC4#24;p&(@XrV#mt`@puNxyGR}jMf_rj#lml`&4<%v{~G`w+kUL<xg|F;h6lGshMZq{=Ga=}yZ+vC5(i6*5qA*>AJe7h`}m>AvCWlRz#Uf*nr)a5J;pch6xub+68z5M{Z9%R|H<wWX(=yvZ$|e@A72|jKqvpV@gs8vFe@@FU;+570Zx_Q1;t9%0?sZfORkRL{e|iK$AG*=l9Zd;E`F^C5Dy%8f3hz#C~kZ@uSS1Nja-<>PJf4;*SKV=?3hX1vIibd{s+UA5!u*-Kx1a<W@pmhHgvfK-Y6MXy1|uZKw$sQ3Y467QQPv?6vVZf8wPwQ!zr&7YHDE5T?DW0rBYJQt=k=PdUT#`ey0>ZXdJ@DbZ&l1(6pkCm;PW9w2!%u7MgBAeez<6KT>G$K~|c~1sK)R9<F$c51_gnDhEDvKs9_wsyH6mHNHSH5e1kWq=bth*2=55Ou(xx2PA4z*wcHE<Rvf5?cZiBP*a7858eDM>D_*n{p(GU(BS}!mDt>e&5l>*!?dr39b(7fuH`1Q(Ku1%W};vVXcZL}>leqeO^bh)iQo1H-bc)_q;x;L13#s;`!sZsdrMo3Y2#0W@7}9CjUt3W>gI!bZHXihga!?yQ?*7%<Q4@9vw_rPn;Z#Yi9G5{<#ji}D#z6_44&Gjs0y4ftHT$9K*Vy>_3UOWHyAt>snW)c;>MJz!mig-g2x+*9|kk0gyoncI1hcZ98xC`*U1J`6m9d6NGww5WvFQ;Sk;BkS_iGcpBD!StO@`uGsc(9zt>?)gfm@&wV|bM-&UkLC^AxfDWXyI$+aAN<<&zT%ok42;h>#Cb;x^ING>YunWtjHAfj<L8EK^Wesb#U1+0R5kQIPHo-FCxc=~d4D#qACY~e9QB&HfVOndNTC@=uC1#E1#KB=;85_w3Ov8i4LjihN*!`M(Qzn~h%kfFpAivR#f{K+H*Y4JhHUx3_$WO2f5-55|t`$Ey+R2r+P_=!SEtERsSOyqB!Gy$y@@6A-sudYc~zKf+&bh%WFqV9a@TRYqYyS3)Ds&){R>sFlL5t(mTc>6+fFs5C4k;@ocs{?^USAHwKXR4R0lcki<J}KZX7^18Yc;xJNsnm4lf9ekS7{wOYb@wYe#oRwr{m!XZ{bnkO`LS-Mh%H{`Op5PMjX(e<8WzRGh-!I>1m$BG)Jc_S<0aZj5<6M;GABr(oC&I;COP_mZlddwgvn-r1JC;OT?*TA0{UhWpSiSM2>EYd!XuWU1{z7KBt9lNC54A9FTQvHL+C1X1uW{V#k3M&JJ%UJW(ziqHTJ;=gi3;FyJ+G0Vs)gTOb32sy=Guc)|;^=92{?eSwk#%*Tt&re%}LK9?+gfvEhop$l_TJJ_E0_W|>#Zbk3}Ws_oQxj?-U2gGzapQSZE8dHV$-8wF#)P=6259q7(MFNC!l{d<LEv7}`gt3N<0I`RMtg!+jOn2Lvk)&`wq6cJ{akE(X<pj;1_{ecM`ak$%+PkBiQ9J1Zc0>08(8buq0t{nv`p^c2<6WQD`OXUl73{`@#gb+jeqwvs@-fghBz+_5uKK<p>981wBk-o0382*AhOBmUR!cV?=?{_6%Z_0EjSTfi)Q>T2k)Xb9E&RnTiXrww~+1fbs1NUj^BBhb3J@Le@bj3MwM-<_~F0e!`#oq8Tf||_=XjKraez9b}hqVi_^x)ydIzyZ{HtJ4;kA~jZO8iZbP6%kMvu4aZ70VEBW4Rs1QxbAzvBqHvo~4wbP+=`c6yf<D{2s9jqHzJbIP#p{^H`oNCH}9%HwMJ8E_U+J&gQY7@@#B8XTmP7>S)c$W?5qyph8=8k`~3+2UlqVI+w+_flmxQ?$by+iJ<BASgU7{Sgn!P9Z?H1T4fKt(HknXHt*PwE^?GMcoFCcBXX4^+mnx~I?De$4p<4uTNBzGBd<eL>@TcWoLRuU1)2CkJw=bjyN3qX5IGzy$%SF~C*h9c*7=k#$>{S+9c1zIYu(Kh*4UqB{r^9IuBgHK3*x6Rr7z!Atkt|Lk@~I#Z64jW)~KNad%wtjIFwv_Vkgv+r<nZdV)D$B&MqahLqop?EgK`&P-K%VYn2drY(cH0{_A-hJI=b7&6?4{TX<7cd%zNXre_0<t=F<mc(sqg$F3iPVLc3|aC>9KHYoKBP7NhqYJ*JvAnH^rIEFTxhLte^2%PvS?$s~y+CFD{!WuhuIiLW?!O#Mw`~ZXx)Y$0+jeBLGrmyQ)86gyPsW^j|ezFG|DcBo{!4LB)Y6hGwsCxJ4eleCHAl&3l^veB6B0;BSlhEp3%{XiN4eDH3L^Q*KBpl7P=*x+rmfU&8D}Gk;-dePhqM~0;v{KHyqE}NOvL@PM_~COV6{bx{*fag<V*P_zZ;Su1e^it&Hu{~Q2}jpDB;~mm-WmgHA8J_{-)ziJ@<}Y9<HH1Q5?$R`e@vlYRpx<I7M9d1C<Zsk6Xja*Q#*DL6a#xkwien4F|bzSR$|Y;6pds!s%;qJBH|6Jn0#kIs7)eqa$W%EipGb)iMYb)9SkyVrw!mjZgmpEm>cRz>0dfVgi<a!)}gTi&ScgddvhrHNcm<Xu6tDxkBSf84m*h0-MgYA$c;`9I64^KI9ZxlO1K(CmnComkVcn5F`L{}8D8nrBwJ)chbJ>$mVHjT$F-nV$ub=W5`KF+{*}Xrj37N4@W6iy%s%{YHDoqCuQmFWsS?!zd+iho?*SH2#UB0w;ZY%@L?IKU!YX|wKK{t9uL&x|K+%fLTRxV{AUV;;p|&eze`D_0C47CGy$a$rIV{m^e#zLw>_kKZtl^1n9_gy!{?7wfwKsZNybbC&;#a0I9!6hsqTs>7^rb;^aBlwzb{PQ+zsh1r)1dL$e}WZ6@umnSGV0k(id!Q=(gTChRWItt6OgwFL)59lIZ0ta#6d0&kK?w3L=TOJLy|tA4W?u*(pwfd^rxeG7nQCjt{}Xef%m-21xp34tXPW^)9&##11S|#^l&Pf>dISe3}Xkr;!IUZI6HV0XzNo8xW?9Jh!?`e^dxbE1q<j*Q~d4x14rp6NVmz4^S4BBmns{-@()DAhBI+KUihqQlF%(88Vi_7EZ2;@CLRUM(iGR%*xM0+HZ!~#r_1X^Jqnrj;@B)n646ipmO{KHA)xTlFSsmCgx!RHJZDT<5c=S^=-vJ~R%+-`QHXb7Kv0b-h!aQHl{D1YUfvb}LR=$ZUF`c%COk>v{2QbArh%h)7Q%CHiTkv|Ukvc`P67+FxKGyg7Ix=o66nxj^+vn$T6-QCv!>MXTjrf_eWI!W^NJ1xUOCx~i<A2nM3&?I15}2hn>AlZ(FagbN5In4>gFBs<?Oc!#L(*H1#^&a66%1BOY|?`$z6>gYgmbvg2W_wu`R4@f;l$7t=~`^ATXLCA)R8!0hGE<i}v&2D;dF00!&=uX75IKIQEI&PnQ&M2Eh600>sYv)_VrB>Ges@MsA9M%yisA8!(V_i1*<n$a5xY854f@w$w80Kr-&<&z_M{Xfh>;xG_Qj;iNHz{4jso5YMXxT@QdG1gHrk8Fa>7?S$>G525drOnbIINp&0KU2YB0shVtA!NpJ_G=xt<&kEKvT{~SbPXyh$vdtt10Q49VT~C*g(u1M2xF|F$_yUtrh~T6%rNC-lj(eQnSlcY9{iVH`dq4{7`84AoZJt{8ES6c!_-beRwwU~m{lfk3-Y$3o!Encj1n2x1Aj+M}*k@OCvL^88l(paHY2IAD_q!^!1oex|Z}a*4Vc;*Db~!VGblQPOX2GZ8z3e|@&C~+43OAY<OBF8VCR=vCds;8yJqgI&J?L1toWxwJCFDI`C=`juJ~)12=^n46O}*Oh9vD-<dlaTh<QrT0hU4Zhh7L|r;J-NF8N&Uy%3HBb{~AvU5(96F6gapXK|z1w3Ghfl=^{8(@d{BFkzTh2W8rn%R4-@}X$V)vCHPx09672vz4cb5@@T~Ic9~$buuw!ZhFeeKlSG+{?MfxxQpc_~G8}2zY@~dtPy5U=$)@MDqxW_7dhMF~uKG}cVkElSltJhLeYEQ0E}5*zBUq~52;!Hl2;_L`DqbJLwDO67=*Va-1><C=R;tae6u>ByVZG?VbaJ!0@!@aIGS(6Ch1z#Rk$i*<4>E{9q~-VNm<;M_AZTYIjcJ5vR<JeYsSFCz<*-A^`S2@+z$hFd7WOubm_f&_!f;zbV;iY9+DVZh*#%3v=8-v!4;zjDV|KG}WdmvD0Oz$kpPqro$Kk(}G*s&km7DMn@C#aX6!s{fZJ6|tSt5C<lt>$JcC3L^yIZaxKNn_IsEqLg(&2knq9jWpWul)A#ULRt5U%6<R+i*vv2W(--A&!hNk1>?uOelN9V)Q_A^ZYpqWtsQvK;r0s%Cub^_s2V*`Tn>fZ&+3>VBr!OdWp;tMwLI7PF8IN&;}4lcG#;hK!&kE^%sE?WCER$Z1MWWesnGcwQg<O-stou$PIzDbuC&EliGau7ajolL*F;n&pg71nV}P0Q*-XsFld`tLjYwfGsL9i;bZ=F7D*AIm^Y%M|r!pTBE84Kg5#}RtzOh!I;YQymEpQx6BrS_Yt9tTRox?VwC%9IGX`2#hGnLsbY!s>nW2CZqUmo5fC7u8e6+c#Rp_jL+iY$po;w^$!DpAFe7QLGtG=Z)+wVM>FOp*6i;&-UL2P~p0cyIr!iBs;0L(jP8G~el9En7n>7S4e4=#|^gwmu0eBU`xK%Gv<UgbClNi4Kxp>GFdrA8M6#87o@cfmTo;1AtARTANMvMp4i}WMW^uZAn=PE~uh#eIc=EK^NZf_zNB}Q00St;#ttQk;1k;|LRJ{s4Zej=0V;j~J;;3Gaf?EY3k0`5AU<#Uf%DyN;uVfDe8!D*o8WAH-Dp<?fWP?yoarVYP_M#nB>SDRa0L<oX>1OtU{VM%~SFPMc(NylyWOj^3Ju?9;e2tBuqL9!FV$AyyMK6kLN6O&=4OLOvby&(2@%Z}71EtoS$IuI09n_-cqMo3ok0-4%g(!%&x(|_252X1p>{4GC<Zuwn;w;j|BA-;(Kl=+-K#gC*PnJ%}<cb~D8F!?BYZ5(bkK8&U-I4?!r$-F{;7ph&jqkO<`=J}@yS^aF}lD5!(U7s6?Grb5PvFq%~DzJ>n>}fqrR$?QJ&RB@p@_v@QW^t~PMh6iHsA)}@?&C-v9#S0^D6KluS@O0V4{|$&5HK>psZgth51n!NgRel_&5!YHX0}jPW5+`QiEKVBjWWM<Qwt)bHCCkaDdsv`zoPcGU-c|uPZcI1Rl#U87wJY;`r(-j`~Gg+>@9${kJmo0;7a|7u0CWPfL45cW+N?1_h&^&dVh72r!&lM3IY^Ne^E}_xlM|{_ycFe;Q00+-cK6|$VTNux);n<@p+<349t@XJndlT;Vuhv#jhSndCS0xq}nUdfOR{WBEx^=ec#0>Ksecm6bTJAr7jel4hc9?+(?Xly|KXPsw9C<A=(mtOyG`cDEKD|X~d7LkQugX(Cy%0On*MYLtt|~b?$3c#)cHNtJlV}V}dNyt<Y?P6zt2*Tqh$|NiB!~;{~lwGQ~gB(Jf3q;HmzICx}@?ueP4a6FGv>GOv}RMXA7ih8A#2aS{?weS!SB(Swxa5C;*jy`ga|-hd9~$`YSv*c)j+trkfYFQ4?jT^pHG<u!pL)QyGJYTA$7Bmm+DHvuOPhOF@dup+<5_?{Dp%R-g+m&b#ne3XpSiBO9K>SYOw;=P+nAJLq*y*W-sH<Zfi6h*F9Nv@KyYYf}%i-iIp=m!Y*qu{@a{|OL-X8pFBW>Dy6Oc{6wH5`n1Wr^#^Vvy;}k8!<#uB|*yg4~Y!8}CwRI!fl97lDnYg6IazHbJh}oIewivH~WB!EhW_Nsds=kN_nK54lrov>LBSBCfR^{9?)$xz8J})!y8yu&yQ1mx+%w_KK0hS>N(1neN^a;aDkGa@`IW8+n&VPjqfZp2IW}9O`l!mf-~6$*myZuhbus6{1L85s(NuNoq*uONh+H>0J^XH~P)7L0nOs(1dO&BH3^knvuA;F6nvB=YS~CPeAl(+cGEM$3g|b)};qqXAbpdtcV|MzOX`v;u1?bapwNJ6AnStl@`58V?4x}?Wt=b9>SX4ms&$pPB%HY9E+~R&HJfPiz^#rS`i3>VI1xJI3X#x>=CDpUU2Grr4?^2(t8J+0PN?pWHWi|`PzPnXPXX5PtW6amf9iSAc<hOYk~byTI4MC4UIq?vB`-Y49v1wZR(iVN11h|mrr{D=(uoG1_^PSG9u?^Ldusv-cp;|rOw)<Xf%0)d|W~=Mw+78lx5D_;ANhAUImpBfs5IGpb`-|kxr<4W90bP{9E5_xHJ7*H}`}RVn~RkQxi_oh-LoP=}aD|RQ}e-u3tk(#owBpDfbFR_}r}b<&Q~9wE!ZcXhw|*G#!F66SVgHqfba=NJ`AanNwbbS&GUGQ-&Kb2D5hlHrhsCgOU7(>}Y==eOgTd{yzKhmWpMx$4&E)&Tf|a#vAb2I$~GHmBOPUqE<$O4aZpVFBbDzfUt)Y!bOA|6V_-QyL2VQ#;E*j{Gj!SCsl=PX>k>OjVt~|wmwkBJ68tqem$1RZ1ODstvD-AzDDH?0CMVv;NcfBKiMWjc`n8RG8<Jp3f8BN++y79%n|jJ)UVUwnj0ypEk`+6hLi0z%d!aOZt)i5I!R*mMHNz!JzrhRTj-o8m?nN}t>?Bx<uh0t_xtAqNw7Vq@r%+Ps9QLU=G5J3mW<OOQ?zbp?KIY6?>CEFwrc;Lawi+HB1+}7=xki}E~~(3)|o(`P)@`+v59MGz^-Q~oF?^8V}|<>8ldwb5JsobWi{^J?8hl{8(j$cY=hABl~C_(32%;5rOfG%kM!w)n(t2fVcqMl_016>O_$TsK^e7Gbg3g0sl}?o;i7*GYm&{-S$L4FRJ)@~MlKR6J<x~{&@h6oGRnIbcUcmgF=1an$U;3IfBUaq`wWiU7;zF@D{hwtx6qep*ha!fp#sbXmp)5b0CLk{w>ha@3U0368ILXx$JNYbq@pga-B4_g*Ch}|a8!ihMLtAEHUwT0{A)y3m^$RM@>UN(le6869DTft5WcwtgjUhftQ{{V|NJ0F>Ra9XszYWs)~gtq91C*AJ4Q1og`WxEzn{nTVWsl?)zZJ0rX|I>gAmd$Scm0z7K1|k&I@kVP(Yk+Kk;d~<Uuemml%fx!0M<MFssS?N6=b-;G)G2OR=i|ord8r4FPb@8L|joP_QY9GlM3hxRKWaqR?>!LqtaHLCxV}9mWpB&z2Mu9=^|GV&+>l4avECc*M8?&05uM3Y+=o+HXTS1V5!46A7FmT>ES9M82}b{^6RUKfHW$HAE6u+2<rmzcTp0QO#PGLxf(!2(U?jXY!j|G~aK5*ypO)8f(V@i176ez&L8gSu`{^Pb#I1dZ5xVKPOOsk>!B~2Op=3@TC*lE;W3O{4<ByDK`rI0b#}57R1yE&ffr+){Od;)0O6K{d%~_fBjxU9hZ)Iuziar*SoBOvGD<grR9zMnnVKAG@AN$ig*_@c8xl(O2fnPPtVGf5Ad+aeh$c+O+Cv}^_K#tL5*JgWz!X{!jWTKt|gO>i<%DRjd1;k2IriKt7w9kY4XFY`?lT%<y<MrSY%&%14_|&pdA}}3OK{g^~YuU^pawdD(du;o=w3_((sOQOZ_x6om~u@4-#1C79gmBDEQvwc-iUzXXSXiJsjXAC<8?T+5j&|YM0YBEFTuDRzrZ7?Pr%3lg0)q1-=BXD&7tpcrKi+2e*<^<+DtU05jOsWf){|05`AD5`4O(=VcO41V#qK4z6m<ggI(WO17p@trkMtFYHt+ij>Z0!kiHaF3YEB@)TH-1%_dHAbPgjZ{yjHE|C@igd0zTZD{#WBO%Krq>8qErV|sd%VfinukeA(?8c+K<(Mi+5WK#0@n%wWR&VC1uprdcj}H`y8bmb})ir2nl}R!$ttJ8fI-B@y32eP;n;%fE06Y>y>V%Q^ZNVwLub>FS(8E`PhI<xTWU0K@428Z;=(boN_!&!jhIr%u@Hb37msSAlKwppq^>X=0fy2JRD*SSLFu9ME_GXO?d)|7T4!a>#5=8P`7GxU1Wgm<)Lq<ZTM>D-=_nR)^AKL-GVUBr|8fU8}b1-gyVPGab5H@(fEAkjB02Q^pQ^#Vzg8K$6c#1a0%!Ym^bIQ=bL3lJm>fQw0W6pFDe&t;;8MP#yL>&7k)numU52`)c<R#*Z1^Od15oeu<3vUqZ;}55Ktwsq|T~Mx5RQGkIG)>nxX{9)S84hN9SYRclaq1H11HA8952v)#WSHw-s2n<kT!j`VIMa|!$ZL6Z(sGCyTu#W~TtyLbl?X~kEFHj(J3rbGGfOZsl^n<c$@)#a<lR6>C)`*~-%xQKmR8jxc;voVJX+zfQ_-_>0ku^=_UTv)W@0Tx=vgmDt!9b+T2Te^Y96v$+!4$v(p>5?6CU4*eFPdajl1;Jxn89Pk-!N||5xxX9!6L{G6i!C)T(D3$37vsZ{313L}h;i_)8nj&_Y!TEZX?%({_L>KA|r$8COX)2o;v86Sl_RQM_WAQNwB0qlS_W>&qnBR(nvfUZ^`oMN9)!F9ORe8_t4EG#VJ*_i2((qZ)D8(9^02{UP#NM^KDph&<5{uBcFl-f6|@C;9U`pJM>7*Z$((j8&<2q9y3Z7h!TYrnAWK+5T_ykGDsPH#(pxd5;musUX?#IzQT7A=8AZR4Ha}#sgaN2pQh)(imt5hi|zi)FO<q)U|S%=WnS{O5rB~;$lPi2TY-gdy$*{C8sM4DdO5!z@9TybECtYp)Vky&U7lAqnwThV>}w%x6JwT^stdCu8y(y+T)mw&Ckf&BgoxSo=PN~{H^oYwEjtPHhfuj+(q{d3q{|AN){;GsV0XADW%6JWNY<KLpz5Sem??*bJ@%3Zlk})<fzvZ8tiqUd)D0=fv3r|ejhKvn?4Zgs?%~nz{Atx1aO5)9D~8fB3`DwO+Xdt+|$nqfonBFfK%v;Uz%BFZDd<PL!w6I6KxCb0s7lQ!Rb4j2sp!(2=up)yiNAOE0Fr1c+ccUNK>$Yhr79HIP~*>GTaqaOYAJ8`Pz;Ft7&U=sBGk%yZ<?sYt?7yQ*=5WvTaI8;K=WL=!-caXa3m^A+x?)1U5i+zX7klzojps?Y`HO(~*}R*@p2p^-1a*S9F$rMD<XYy;w~+4RxZV(p)TCc=a++busP}g8FK%4;r=?uXK|Dh9!#S1c5Go!ufbzGT&!ke55}79W31$4d3K?^OgMYpy%f>!5COH{nW&7n#WjZ4@kcpNHgI2vX|KzlLx6^{npc><cB1$v}nD$oe*uJ%o9~0%AJ_Wp#=mHfLE~&j<>7+&&%f<Q^p1UgPd<%-|obI=EAuO!dkbDkw5qn;fz#r`2+4O?UNVc=~a<|ZT<F6>J-LpL?({;**T*39;~mxuC^tuF0V8yLgXJwt37Ac0wL=Vozz@%<JB3?8@xR#vIqQ)mNE*Ca^|R%DmH-Hhnc7@gf?ufwiRAz)E*TaF)%-+%P|1eD-$xpiuN2u)<LnQ;Fz3Zio}caV0LxWUySopT(B#mUl(C)dOHX`AMm3zz!qruK-)ZZF(ZQmr~~o_-4gwFDhW~2&@G#@Lm}q7N*42l)+1wVpFBPT1*GmGn`kFqav&0744=8^IV@ndPam@3ZzHVEc&DlU5T?qI0sO(MdF33?BMNjE3doy)BNtb6Bvr=gc^Ejda->2>pu!~wU&(2LA}V#&td?;WPp%DPVulu05I+-02ciXbku?aNsfGh;(M!1VDclp_lah3J{Dl?gbVLU*C)E?+Qx}-?>5>P4JXNtrFsBk@4aFY(@QlRJ9B73Li8cQilO7y1hCwSO)DkdD1OS+lpOFaw?D_K3(H%BuwmBrcdM#?R1CivFA6r<faiO@lGK}(fe^8Z~5JPE8%DvF_3TyyWR9kb%n9ZO4*leA@>7(D7eU=osotb_?Z#R?#@NI*<WA~QCeu=`_@@x?{!n=8a=gBUmwTB?^*@*S4N=ruP^i2sPtxC;LEk_HQXg=WDxgq#gFqb#rOX7)7?J0QvAUF?ZV2Ca;>6_ue9h}Sy+a2wMaGV2q1OaKs@<M3LFNfyZ3uEb;LMxw84#|{<=f7{|=NCoM23Kay9&rXB?xM5_=ek>*gNa#Ehlb?vtNAq<1-^YdlG<%(s&y^nt5d){Aw10eR(;KDNIL%!bJSKS8X61I9P8xk4x8aH7n|8DjycR0vOGZv1jt0X0zrNQ1PH^nK~WeO%pbGV8L^gIHFFLY4+=zpuu7MEK#n3+Gl9`j;!vPO1yLpE_XBWmWKd!q4qLv=J_BYWHV~WYlGVn!iW>>KtCC9FFod@;ZEvSM(ZyRfKUrIHOuFo_g$u-#%>a|&;htGZ764)Aw4gJqWF>nv2~}YbOtNBmr;K2JQgoRWaw$t$M-56|^_bWTFEdC{bXWN0h@obsKET8Knhmo^c_1l9T|&<Bk0H4KfcgyDZlBD^HzM*`_=|!MEltzFq_+#Brpahic@j7hXnAE6S_WO7_Pdgi{-x0*b~0+6<WId&9L`DK70hVtLG$knYVB%pB~xU%jBrtqHtfX7yl2=K3>6HH$=U|Bm0x_1%wLn5*(BGK(dvh1JncZR=^UV6yYDR=0%o8Clp5Bpr}B+3)IV!US$BM-Wtyz60);Imk!3p@D88YkQKz+Xn42K&YwMj=>J~5dWJ4n8DR6y25}nyWNInWb1FBl888i{Rh=j`mvUVP*o)7l_5}IxQlYudlO>B3<Sw{GDA)_JnPXgVWfW&c-8kk|fS9tn>`)UdP4jgaAgc=1@l>inyrz=p8IxsUcGZmE`3rImhLDGYI9rc7CB+ZO{zb>UrDWw!?rOdYVE2^F#437Yy0HXl^+OGS3!0y+Qfw@AwX}8VL^Ma8ZFONVnZDybrHBgpOJQCFk?^e8RrCAs3hmA?P2^uIdHnuRr=pX`tAlkl*yXot5@nh8fcg)WBX^hL-7NnJ<){eCOYYwOFb$|N4FZ!R`E?>W~#o*BD3{KQVO?TGls_MQm=7(O~=uY4Jxhwy^&|)T_6Rzz&Ru~H_V8o)pa^#5Rf?(0FWIc@SH#9f8>6SK^2cgCHr*14))ya<JVWRHpntF>?=2zLFk-+~7ek5J1KOjwVppT0?k*F#;6>mg>Q~}{2(mhOEM#@MovmQzuKTl%Yp9<pCo6Jqa@hE7lh2(Eg(&*;@?0DP3Ui3S!C#v(%=5A9^^H|K6off{kPAFbP5+DIa7F+P*E|`AlEzaVXl)O`%95&y7iR1ag6D;Vbtk8hRE%2#(P&}09I^aSe%D|}7aiBy&PMM-BvH{R914uW~&4RfQq>uI393Vo~7bghx<r)ZRlyA`Md!McqQJvi^$=Xm<ZaPcTshU-kw4rh<REJfa)O3__q(-00ZUw_kMYohukf)}&xxIvHs$n5++H_pOM{B9-dVsQ$q>A#@jM)e+G7`;%PTP|h(!n@+78;s~#KeHK(d^CDa#A@dAu-X5fw6SO%vgA78op|rz{MBKHQY=5ZWa&OVjWKn30$YH^S79+-(F4G;|Y8Sr}k7`*V@lrYj3l4J0p8RBya+Lm|xF-AM29o-+lJj-ZsObuwV)>@14bBX<cz6%4Q!2U8{;z&?jR6Q!YM{+sJM7e(L)5GjzKS9d`6R?XJUV`VN;m0)~mKvudL_No&Jk5F`{5Po)x(NKRuQhQK~5f*{BmYRJV)ts*@MI1n#9^WQ-^k*KoE)T|;$HebJTy`n=bhF~2X<Y8L|gfN1OQ>&+?5H5whywl0^8~xJZ%B7T&1NK;<sfK>V;Ah%`@?YXaIRb$yfw-dupDns?DTM<XZT=51NQQoqPtqeyRvSu$%ov)m1e<SPM&iOn3-uj;1HL5tyC?d7k1h706uc?lih_H+QeNX$i@>tKupTVfnub5-3Mtcu)fSuB)cRpTIB<N4$dJ80_Qg=FR$>vut#jR7i6N5Pv+-&z)9gnf=l9=XEN{!6#>jAda^apSfwV8o&QmF3ylf~0&HQQ%pSQGKlqp|sDoy<fe)`Z`o*k})_{ba~ujax%m(M_-M`U{*8cv5nBT9Cd5Rc+a7YX!V#*wd7M{l4RKJCz;Px3FGF{`2A^X}?<kmMRG)ZHV<@;9zHE!e4SBn%fC+)vc~tecoLS@Hyij?1EXgSyVA!4GFMV0#l@G(Qt8?*<NmATn3(ShD$&{t@fJg~4MxRD#5E7LH)5qczO``uc9nM#Fs#;c3)4wWp~D(xH8`8Zedf#qY2mE}p|#^@cM#3^r4y#xYM^=v1BB$I5Ac+Z!a`3Yn5=V;|RD%PS`Of|hmVO2+&Qs=|nMO!I+B1Hb}1(V%&60}43CKI@?WR&ErHC9dS+p7~P*nl#scHW<OH5f}_R*K8PNtPUyPga<Y7bn+Z69Inn$3C)CUj=}ala#3U6?;>V<ST~XQa#vJ(aAFy}<qoHMKYd_E!R`m1f3ccKrUd8#^zi#oP~OIp(_d#IM>(#$E@$4#bW;5-FYqe4Ci7S#0Vi{1Li>iKCA^f?pc$qw$Tt-hjujxccDLrL_*WF6>whw-BcSI0!o6S0XA`6EQ5q^n5seGmm@R<b@jF2h6BQQUtHjzYw>1=$SP|Nn{g)fApJ^sYsnwThJepI<wGH+|vX)x>LUF-tQ(#I-%lMAP3QqSi%!1v#2vk317wh9CovSt)I+1;R+e7WsC@HFv*A*WvWzc=QJSKvx%Rf!A%#rvjPLDNGdz)j|?z3(3V%!kIqIfq2^yh&*lz0}sCOJZLKgL*!OzY=h577k=Tp%L6WTGWWh9EwVrO)e=89UkOy?vgf`2vyx$Sr6EoQFG+cwT>vc>Oi4#W?ftuq>#d*wR_z8Hz-hhxs%W9#(!TQmsAxVrz)9zHdiEPhnf|>N7_Ov#xfo3d@{mutv62#7hIHDanHip637KFzE1|uVANR8hD$&E3cl}FjrmA^R9z)9v$IBz=>F`|4CWs<2t2T*Gz{kQTK{c;VEWVUe!-oq9+u}kv+2EqJoY2U$Mnz?IZ?KzG7DJ;)6}|a*cB^4g0iKW>??n-Pp}aU457DD(uw{TDUS6X5f@N)uQ;UT7j^FG$yf)$^MWheBfy$m_FZtQOzFZIqrIyg7q})nrMtRml)uhwk4^M6~71v6X8mk=mOPu=*`<sl3Gsv9e~dmFTLKjp3HMhly+@Q($^!-Iq%1yO~n1s6X?2@fVL)W1Q{e)wMHWncHl}4-+de9wL}vcpOfmz5Nd@VC+x8o%uG!AiNbg1tj$_{w)WheYkR~a{LTufbf-^u>6j;BzR=XxNQTNOhlHzUsY-{+I}`Z!5c^XULkRK>EX$m(B-%}|{Zuz)+q8<!vugmnf|uaf1-oJ+PmQ{LBBJiuH6NcV^^HcO%v~be2(lD7i6lAU>*Fx~7i16iAc>$r+TGgHq>FV(piwh9mMdZaqROLmgUTlP*Jp8l{{>UJiFwhN-#zR&{*@PL7{lFaG`a)|pHTQBXAzo6bUg8X&L&d8K@N^F_3|SHvf2Icl8YKw+GI0Tvu^ux-9^v*z2}a2bedMNmHGx>1r3(L{b^G|GBwXi%QcJnDNP@q{ZtRb19(FW<Zd?^H4nu_H3$uVEw066{4rK7M{gVom@!u7v@0D0d2j)-r{kii1%o`foX!?)T9XtuY7tQ|kOc=gYQ|zmpe49B^g7rPP<>Bi?^wK1l~@FKlrlPIysdB0&ZtB{TweEq51ExtP8Bl$<r8+VPVi3Ogkb{fVOlo4ToU0&&6OC2Osl=|i%c<%ck&-7gwJ@e1WD_kIHlR3LOZPCEa}EEc%g_;_MHJkv>gA({{8Ipe!-EY*c=`P_C5pA0Qfz)^^<gvNRj<U)A5;TwjpBqWa#9)1=eP0>r)Ch2B;mhkQ?3O;pn5h$-*A#d1)d#t+G2G=){w%rS0i>9rT(%5?;Xw@&1)uvm~?5O0Nd+1qAn&6E1AOsqf)DaYi6NPVy62{$jT5;opG^@v8_4a<C{Z>}!9Pgc7-8`5ol5j4rXmktbWNhMH&Otykz2L|1}oP)dE4A805$@LF(JzY;S8zj>CF(KO*MRqg=)b7^Z6qghI5Nf7W<Kqa8u!SDKE*`A#mrPNkwIN5eNA7r*rUmMX$dCp}~+F+sPK9j$>@&+CnJ~Q}T*7x8AMq?OYTw#-=HVh$@Sk`&E?441$g+BKyV(T}w+Tle~jt^c%2@V%>Z<3v+ZA9C*D{?OP1FXkiFW*@aJf$xr^8&{1??(W%GwTlqvtQE^MAcl5lK#O!_qe`K)@mR;ecQQ^b!)<f?8Tx39z?_jhZM|!C<`JA$8a;K<y1{L(&z&YP8Pbm`nRjCN~z?bX+m;2E~W;HM?j@O5AbTk4T2m~*c9(JtP&j)kcp_O0JCoh8Mc5eL`M%##atVjcL(HnQQ%S;oRyqa>W}l4j0qW*FJ7?w1QTyf4Nmd^@#qZ^Q~Ifk{NT?t^WU8XqM^(mL5<tA)@Swdd~!4_%0&rL2}49Jh3nJ4z1|!7FvT`Wt=QZoTDIhMyDbg)0Wkp>mXsMY{4f&|WXt183bDe|w(x|v$kf#r8iH~KC33+X3&0;<L93+kv6;OHS(NM)>vCm%I|C7c#sx<pU@S$NsTWm5iD)v2U{?k}c>A2}$-h0JwpUURV_{Z7;A5!#Lo}Yc)Rtb_u^evHBPER<GfGMsYpCEW@zKC>%e%4nH<CigZ&M<V1RIq`sM*xaechk!7w)c64;LEIZeY+n$_;P8IkgUiO#`=i%P`aTHUV*qf~uZ{4X&p~ZBM7Y{Y<tfXCddhrQHsZfB}kk`_0Bg-z5chXhPo^GH_f5UmS>I+H_+1COy!iZG5GlQz3K0hKFHC(xR*K1|unkk&7H~2J>N0_OmZ*Ib(oytnB_#2T1EccAi6P47rfQE<8GL6}3|~s6mB}um`Ml!!4`O2~E4LWk7;^R=58lV5Cq~0xbXi&ECMJ+0pEKOk~q-3QAe}B)N47SCqrEj`3^GH?>_LB1+W6i*HM<k4xumb6y-W%Ne;YVJ9_N?;ZSsb1sW{;ptioCHEw)7)w@U>XfeT3^&ZnK*uoIPJ^bSDf!*kEi5t20w#G}CX&^XJk}fF`{N5IP8bNOs}UnZ9tsAa46A5_v^XIvXJKBRT7wM&HSq=$C0SecAdWp`<bRMg-WB;U2Q`Rh0S}6pfud4V0Fp-(EGPy$wDb0)o_&a8YsB$nak8lKr$U-G4&oZJWI00f&;(==b$gOTsB<1~TOF|a9@0HBM+PCEvC)#cqTgMKai4qbr77QGWV>N(1@wKn4FFB-;*Fg`C#@htlnr&>ojxdQ^(nff;G<NxoYR{{)J|Y;ILff}wv0s6jba_~cN-u8A6xpV6`OH`jC18yEV`h|tR~!ry$X^r$H03mo;Z|-NKG2=dK&_V4mq;DTee)nCv{*@QSP>n-ut7vF{T5R3N+1ztjoC@Cz?TVYq`LkN?r1)e9j3M<d@=NEG*UoZE*qTT676;9bJmAhXRorkCJPaASB`RWG(xSOM=j<Wb$nrINzY|0FVNjOZ;i0fw}Lspil@mf<}&Iwo<a3wtKj&JyTI<MtlxCeR$45i7|wip6F{hE-28))_sIP$MVZVYKwCErCN^ju#3MCNm1}>RDNqR=SmoDv$6Pk?I);B^pH=4$#MGf9OXoTe4CacaqC_pgh?J>1rij$Fg?OVp`?9XyVWzEqZU$rkUE<?WS1{J%bXiF^%|E2Ji)j4-279V6`H_@#5SfjuC!R-8j0a0BE6l3HQb5bo11&IhFL3+JsyMzN|jcG0Jacq$AC9`ijiPj{9}cHGa*!q;ljFO_3mR&pF9}@$j3)X_1de1nyg}cyAF-j>OJ-314BL}-b%wpQnP-#n6}MOfpf*%bUT&mB0&qRI~dfxYw)q3&!Z^T)@<6H+pJa(s@<Tiw!5ht5r56YrS1wdTC}lWBYvCvaP_qPpm5*Y+8EC0f~gS4ZEy&!S*LZgFFOgD#tRVfQ(@!2O~d3<bko~5G|8iI;xt>5-3O;pIszZpka+NwPn9mzco@$S=81`p{EpPuM;9@JowFQV-d#B_Wn7+y9cZH77g~7h)y%Cnn)(+F2#i@0Q&5ohsbpl%eQj!FY57;4)`;Pz!&5HIhy*<2AvJ_EJIerx{dH>0b(S{s5*Obdb!P()S(0@p5Zy&4#{U~J*<xPh)e)44({R#gEO2{RP@M)DKi@!b{lcWoYoKv<8zAL?VXN#1nNEL}c6^Mtz;Zck>#s+SW81n$*iIJO#NgSFJzJ6Zwux|P6j@)-)<+WX%>U_J**_jzE9mSihn)5zY)%U&Oms=Ao!S8mP!>=y4d1xs;ex+))E&X8e-0d^>2;|Mn5>bD9?AW!UC-lKVTVUZ_`Alt-MC1)T<34M*Z5Twox(R{L8N<(0nZ468%d<3O=WnV`B&q(%7_!|luMQ-G|N-?Nd}rxV*)wz_MhP-tDOLCe-}#ia@hF`V6gp3e@#mT%)+)ukHPLI<L;0UDoLwp8bmZRIV`e32#iluVCpDl&{uk+F->KQVKF@?jK(WriZ<fzHVyhWr^h@8b=%ix^tr`}BOm!I&{pexJ6ACTsY<cmy|bF0xy^Y={AfhcxWtYaUfUqd@47Jjc9Z>}dJ?}-wr)dVvL|LH&wS8bp<At>B_!4<w>n2J<w84&LaioL-9b?PP$u|Xwrk?Hjf%<18WUfPfd9HDE@6JCCC=)A7+F4(#U&eam+X?pTT3ad-4``vWmD3HuMHe&iIug;_0gdwW|}1kuR-qhAmC2EK$xt-m}AWpu~bpoNt3g(1nllz6#o%SKbF*6?TQzCd^+`PJ#U3a3seVt*Wt}lK?GY;H^~dN_Tq-Q>61+*wOuT^?X!|0ikiL;y}7zgXV9vItqz^pLN&iBFUbni`2Zl_=O(f#Qd}S9AC&O)c%cBpgH;B*W5GEWTWuJ7OQj+Vyl@ii)tG7mJevaA?3gDyAZ?Wn08j#*3J(n+3=xDFv-nlNHM;z>GdA->c5m0XHrv>HZ{tSy$|O@tDW!~ZN7fgUAiw}rT_$P*VFG9Z|7;x+z&IIn=`Z?UjXQpgfROG|n_{^#X3aFqM3<gnClk=^`XBJPprMl3oO_mh$07~NzFNbTe3dhX8MPVyZ7dn(`kxXpqgbxT{6Xr=o8Fop?*g-j(lNiP<XVHKc4p|So7K|Tyq=v*vXUwxs_`+Zv1br%kX^*ea#~o`CKO8V8OS$}ZlB@osmhdmWXPcULqnNk`Js_HHK~1SHpU}WCTkJa)O-@Q(>I`^Xb?QWBu5){vZoq^Z*HG)O>g-cQxv#U0O*W%wxeUrZ@R{oz3csWjrrrlGdt9^`{IEHaGTkK1~^@aldxDKO(U|Lv`hi~o1otcPSCqedi8^QtaF*JhA{R{s=urZqdhbJv4`udK)L9W^yv-;R<<;xRmg_U3!JD14`l&AE>;81+uX+0m~}E=y#ATJbZ2hZ!J#%weQf!cA>)Nz{<83LEGASSH?49}T6w0b8<Ulgrxb?Bg{8qzmJ5-E8Y~OL;zV#^aWF&>!-5x(XREi2G>N11UCK7<=w73f=jOI;>44_rb#b6^KrtG(cJzYZoMt|UDDRoJ@rT?Ff(8NeS4ubc-0<?lX8JlfQ2Wg}Q0rSR)uwWBF6%+5Mro_cMH_D(_)_XI!(*U^hO34KzoI(~_3dDQROsGiti0?ZB)T<xygK<Wuen_#B-~4t%ej;z<k{XzO>xhpTAK`qjS8&#;3I^ckYyj(jIu9VY<3cN<pNHcW#TyL<OZDZs5oBSps!C(Vylp3v%s)mb=c5$t63BKGvvUkR6zbreXOmnk7|RU=6m%|4XKmfUBzLw%R`9WYH@q_9Y(X0C@#@LLv^F-8wiI*RR@lR#xy-;+X1KR{hoTGDUdSOnm@VJlC4^0)ygD+SRU7w&DIt<3Pm%e=s_>P8CgA}u0n&@><jO6j9YHwhszK0@${on#Lse@H}PZTBk5Du&SVTV!@J5?e;;zJM*O+94mnLVAJ%B*)ZBOuEVmrJJ9{bL=wr;!dNY*EZ`s?X%dh!a2|D+(HutKJvZUIqZ-XK$AM<`B$JgiGJN|30`CHkOTdvFJc^MiA2Po4i>-s2!ZQe*=Dofcbex+?oX59MOY&NTo*{{QZiZBQBUT=5vsA1FY$?+@eW;=Ck8>UVi4o_5GOxCOc(@4t=G{6pT%(zWwf*!Qp+|J|HNxn~eHtJZaL+3xcI;9)4i@r78?q-yX{Zc}NNJ1inYNkuqf>0wAmV!zkg+8EgB&>5Fm;?m{Bs8Wa;E|vR_e|PUr*!?CvXs-iL~-e1&rNPp`U6Q4JldC}WX((`9!Xu@NI!yfAEzrRq`c10Ycj?WZqh45l8YSVM&5hu%{MqsKG|59W=OI+vvf=$WeW0;67@j0DnHBU<<H|7E;4J@^+$$_&t^@s{CLcjahym(1QX#A6A{XxYY%4}dZ>n~b!bc`9vU7rI6AQ7;!HReU_fvj5J;jvJ(;Es1nN^xh<sSd4fAn<9Su92jtG^eVpSRjA3U1NQjKL}Ln(DIz~SM!aT+-k8zk;TD4}3Q=T0N9UclVoFlpoxl8Z$!co}pMoe(Cmcb(ea)#lPmZDwu_diGwwsnR)fx!oz_vhHfyxZ+%G=Z>vJYKhJ%ZSJ90b%u+okG-o-RllpA|1ukWjJp!w#<H8On||5KOoyuV7uET*Xk9k1%N|3;>NT_d&c|*OSK?qmU?Q80kfz!(lep|_!^#=YR?sUW`LNj_QN}ItGF}~W%zVKaJFc6b{h8Wj5Egdt8PJt^1ofzlS-V6S<x6?<9!V69unkktU8b}_`s(UdRofZHmv4Q1xGBkG*q(8pu32pi%A=V+P$P-E(xPeUbdLxbXqO!aa<F<bR;D0og3PMC-#Q>77>(yY4F%Z5k|E)kC}q*-e~8q__I-3PBWt%c3e0Tg+01q|3Jr-iPD2Q6>!j+kKePAk(#dGoBhHzH0gpqFN3Q)ewNCeXcc<0V=H~7vA!bhgRedNF$f4iqTd$+&1Vt@9lDlbo)Bf^8?s0W*OIeA#b)SDwbLgM)(675osTKFVvjL(w=z%QmQq07H1q&9Gh7KsBLaCTAp<+U#86hEbPZj(?CM0XE2AYZq3|36=NC2IIWFP}-GBO;M@nFeNE5w0=#gt)D;h}Mclc6RV6*3eE0|sD#CKS+TyH<DElzr2gkR&7?i?$CICW%B+z$fR_{CN8FRK}05r?cUZ>X{Fp`)Z)c^`LR90Y^kKi6j$RpOo8#Xrq&BYv-?fxK(Al$&b_DN26TnG3CGP)hd(d#})<ER%NU5tWtTF>uM82xSd7tS(c(pubL`RP&0F;G{xC#m2lP+)G_98BtAMEN107(n=aKQcF$*5--q#AqWI&ky3<FHPZ0Dy@jty!o78RNi1hHtZ+JRH!h;wAU{oT&4*(Q!JUlYUz-J;s27?0DWa2mxs0)P-0<>!Qa2!+)70jRli4);sL2wX(q=E}5Z~_47*ia)*MJe!naD1qW<ERgZ0U{g-=EC{7K#qxG6_Ak&nhpUJ5fM;p>r51Y009D6Oh`xv1fXnD`I#R2&h-~b5+&m2JwMu5n?zOTM{@tv!7alMVfNUVt*WXgJKyK8x#W+7)G24vcCNp@?kw3p%$m-)NvE{;ZlsSo&TNL!naZjXMfcfgKVxQ=qV}4})v2!7H9L8VTH9`C-Ih&8jeEi0n`#%bal$5e7^OxyxO>@RKnxB8u|NR;1u$%?KGRJZl_eWSHaHa=2g>H%EaUFh{2j*v{5z3M5FZ8ky~muCldGq@+M;@Q<z$OVvKe~=@yr>%XZ@|~zp3ynapbIFrf|rm=!=`y3|WRn!v%;4DOg6B6cEjwGD$A#mZV2|R$Hnv)NrS6a!DIB^6a-4y#%WSOw-?Tc4o6{>lQQphFpJgjh8MfCFRqo9$!_~j%{k=THWJ<;WQdeRMawT`A~DXC8<eR{q>Qa1VtP96fJ|E7m#jRMWanipjo|I#ZqmWrI`t=mVg5zahaI7oUFiBfti4lYF#d>DYKJGakGR(&W%9)L=#QLS!&}%PeWFA&(7}5TOTK<=i^r0yJvUZ+Ou(-O<q)mrX3`_EZh;7oW~dho3Sp(BJ;8=7#8g!5<L+Vtz&P+4V74#bKcY)P&NPAbI!G<OLuRlOdB`PIdk0&`Tb_jE!EqVq;o?Zdw16CJ(jBpVIzZM%B<AZ7?q6$L!aW5>0LJEWNut>1Dz18G*--X#S!!Z6Hx#Z5D$&y@qj=e()6U$_yP4XwgF0yu%GbqQFfhyDQIF~U2Vr-G`16`NsU)iuNk`4?Uag?S27YIrygz`LBIuB?)3$Ow=eTxT+w#<o|Ki~r#mQ<H`eM90WA`Cr`$Y@O{JV|BB`kGgv&2MLuaxfOf523Da#YqD73NzH6$Q)?z5p(D`mj{r=WCCi5Fn`hF&*d*y;1TY(HB?2YGPnq-%g3<zFG*(P+G}^CtQGDWIea)R`?HQb!h2R8Y=zX!r!b3c!Tfn7B5FMlpc`9}6MrAxR{*W6YUu`PEkmbN*kKwVR*M8qH6;Jmo~0rPs_<d^rUe#k3~iE@j1X<lGSDZriI1A7%^<z?{YBv-h%zFWAeV-Rx(^2LkzN35H3)+Xx<)q6DGDn)TgYB1;bz%GvlTF4~?wG&!5dDqe5je7>~<;Y#8WjgE){q2CNN`>E|NT05{{P!yu)Q5%Sh+3B=;0atFt$sKtg47|ToY*R!X8G*x1{Oj55EDc;@u7`0o-hPVai>Kb-Nz~Mx{unW|*8pC?VFH$+2}KYr4K7wbH80;P@^?6Y$?3$EyI8iuxpOWy+hB04Gh=KdKK^v_*j{KjMpr59ZVIrrLJDE+?$j=0Jlp)Z2aynO-f-Jmqt#R@3u$8Xk>5JfqxTgF4HWZjfmy}gi(9>%0K0T^g*n+lM?%&=`C9;IorU=++E2UuA=$yV24s2x`ml(5ct<sZa6ax_QVM`kRsNPVr574NDc~MNKWs|PreJ4P9#&_wv1kySV2zH^^M7mzBOyYSTNq_qYf8mac=MGY#E#KK!7p*0+3=Vczt)8nABq{qxe~*obBYs-$4s-WT2W62`gZ7ofOut1!36AQ7x!mGi#2o!WK3HoslsA4k+YfaC{)n6q6{H_J}-s((%dajUKxZ9KJ+)3P!8hXVqfATEB7&L(^$fF<cw*l6E&M}Ewcdj2o=Sa;Bhz6`eR!XASroVmY0C1a#?td1L4m=`ZCGRGS9m~R&Y4&uNi`wdW6RQ5)WNXeq73JMfyLdQ#!dt0gn$~aJ@h;0hY$=;2UqNUcI#rNo=nh8Lh0MyWF6yt@$medfHHXM;t<-Gn(-`{mbr{7))5L=LWV2wCl~Raqps85^U;los^2!t<oJzQJUSKGU^J83DjLi;Z|is!lVE?KCpEec(#(#f5bT?wNrT8P>=`$^|t7LFXZ2D^JG>$n@D)|La72+Tni{WZ9t7>CxVNM!wl}ah7%^-trdSGCD27w@gC+T5Y0zf>3vCxon;qak%F^hvP#TkBDOJ-_O*cHVIF<X3ahSLJ(%DO<Lu_T@M{(Toa(3AkUpC4>FMv3CHB=N8+FMO*nnt<O@zvE0NFUZl;PPOdUfG7dB0AzK#`3t6@`dJ$sw_3rpN(`5oWlMv@!?~sLQ%jVMmoPBH5@LEqc>T0iI_>C{U!$DMY_1*CLGO`{;21Czru@ljRzWs6FGUAF5Z~Vh?r;(H#v5AG@u8x=5;nVm*O;S@b$@>*3)Xs}E0$8B&6i!KFp~v;-JA`#;MNm0a}qFJh&h)^ho%g=7ulAX!+8i(kOcs#ZK?EM3GoFi>=!dcM{KS}hg>`YO)gxJR)eRo}}c+jzaC{vWn7^IUG~7M}t>*WGI^bFY#L^N01G09To_OrJw|$$heNi+lxn1_Q!={n8|DX_~E3R`Swf4-hCK=QtW?A_!#sm@(4H2=g~wD=HNg-S5sGE^qh;^*)dJzcdZ15tLnS2CaCsV~_Cig9F%RH8M4k=!_7$-KFr&aXRn3AvhxpA#5<kt&3qzm3Wpij#vx-nmZh`=Ep(Aqpp|F0M)-72Ai($L`;6Q!vYws?<>g!T2q%BGhgeaea5-A^BLx-IsbeeckUx!UQK29lv2#}x3^UGx66LF0Y2ygTsD6FZDFFG9WC3vpcRLC($l#25F{LwJp9ECTouShDy<n0y4y{0%Oy8IkSS)UH6=DCTL>{gx;Q{C54+#Tycgtv09cP@Z+s&^7Z{tNS#omTtT6{zT|AW@m`l`KA?O=W+nW>5%l0iTfzPm}s20TuG4WpzZk+EPe0E?sSL+@l2x$L9|G!<FH1$Dyj;2inr0cRz?<kyPbO>pI7$(^XJajmWfv)^4E<#X7p#oIGyRvcQ1pp`L(q`vB^X@vxF%t)(29LtAG_Im}WX)tkUvIQ#ceAK?xY!2Xb$4pGO@<2+beY*~L3A&)?5n7jdr%ES=MA5JO+}29>cABbWYvN0rEWR=1IFF*X3nifCgh8yN|*qH_Tw@==@S)<Awg^%IM50SN7ut|9niX#{}p7A7Pi)bK30SD76o8Y>wtnX^K!ke11ISd9+F7G=JrMz<nviBnRNW2@#B4kowBd)=%vW$3xsC<GBXje4zhvQk?<(x2Vizyho6mv%ytTmOpb5-n|#+Oht@Sp^xmSB9m_#qAP~_X*lLtSK7<$Vc1`b|5h@nsGx{_(i*ST;Y>u8(9rc%^Di@p%T!&zUw#_v+<IQcdS0s~l`!T+8@78`j5`i>tm*;^N2S}No{q97>l-OEh)g<rHTdfeiS&ENz0HM&6Vg|Sb3D7Fr{!YLEfG;i$lB72Vp1^D~bTW;=j))F)*0{7#eYQzi3=d*Wg6Lbqij4$Xj_j|qbcdPPqR8QW%rDrGvSLsDYikE@@u3@KQ`+HxIQ)p`b8B>=L^!-`BGd$-y0EZ=UikqLb^v7yQkd8AMzd<AwrUV2){(HdJNhc;06?m?N$1}WWfumKpB8xt`iHpk!voyA$)0R@Pann7kdG7!WPk=}(1iAm8lR%Ug$SPS&IR0lZ&Ak*z9O%S23bBRPC^D}?ylEcD^XXLJC)76r}NS3{1TdSf;VqbWZ)}M!5PEjdT-=jIp96$luZT`VBVGWx<jGV=54N$e6)!?c#2z->pG~ud|eSKaI$lxohiw9aq?nF0j!53a6^d!P6_C+iC=)OJ-G%8k=}V6hrygMR5oazP5oOYv}cj66hY#qdkzqXes8KR4r@$>C+YU#_)cg`U<~X#+LfdXeY8$X)`Ijxc|SPte^?Z%un;y3=N%Xw+w5fnqN<l|;^>K?JZec21(C01k_I(Kl4G?q;PR2WGoWkzDiLP7*p$^A6^;)C2u!17f5qHfqF7TMD*}h^nEFCJ&1J{biEELJm#K!G5k4ZK)`7a&{1bwz|9TYRw66H%Pr>zE8Ut@Fl8OMF&#Z%(Y=lri)8w%%J%6%2c`>G^Gu<b=D!V_aie_W(s!r+wyzf$10jErsP@*>HBUMnl-EDH{D~Oq~ooC{m3*uNowOcM!3;NAyyFXO=dPvbaX-A*7{J|eozHV^NmQ<XLFfk2E_xkNyi-&{J4y2eOi6yI$7@#*57q=A#4Wg2^Z3f36YOnoRP1l0D1T8}kG#+OJ!i)OcxuRN-RfBJam3zKF__4Ins6S5tK?MV$|1ANwzF!z<u0u2n!4MyS57<{vF;cWKzh__H6cg%(%=GV_t(CKi_u))>kxD|I8`eEl0Kmrz#1KMgaB^qC`#Y$@Dy~zFNZ79>TP>TrItP8Bv1kfe=f@dPbonA9fL2L>+BVj`h`+W?LIjTACD?=Nysg?02y78F``8GJTTN)i1=9!c3TOn-{~ka}c;12JWrdYg;IKwO7=A5kEl2eG$Gk-7g7{iGT;%%6qrzaS)FJ^vKg8KtIxp8Pl$^Zl%f#7tvE!S4W=PvfwAq5NvQq^pm=Z}R0EEPu!nhSuGsgY5uJ%~o5e6s{|EnE@K|XQdf|#@xi`7=wbi^-LO$T(*Rs~&XdCRM@R&*$uJL5$LLe~XmF4@Dwv4Ah#V|5bH>_$ntXZy7>Fg2GEu#U*NRVk%{IpZ#8G<A4IgWRl3uqf16N_{Z`E{Me_25wx^V}{{y*~g&K^ZCtb25(S1#U(Lpzv-+{+>xEO%hVz|k#ZX=ESagyH}bf~I|ZiOD_8xV7IIsy$cx_)<fy2ko*sSp!ooUTOtP`hnXuiy8C+Wr?GHxb8i2}yVh&;c{eN!k7va7Y&{w6?#%xAi#z>0$O3n>9HNih6+is#}{5d$MJ+xkxEzm3LZ>A#He@?j20A*V@{=tGAT>9ZX;;4f{Pr)}Te<0@mwv+@b)A`FHt!%tTpJY;SJv|g!pf$%{<4j#w5P|yF)^-12KQ?HA6BS9t&mo3txBjs+jtK)=;9{6rw}nIGkni<MUp!d*mnf6Q_s0!L@r|LQyyb<1Kh}&67y@>UesWm}Y?h4Jr{Jih4_`@yaC9w!8^MO4seS?&pnknauxo-%(e*@sjxd?@pqiK0Gthadf%i;zh{^iFq8ZZ+-=V=-(M6EMCqax%%n<r@sNfVQZ!NSnU3l94SoSa-Q$N&aiA_iL)*=PT%Ct#Dc?2|C8QY5fi`ETEU~gK|)dblw1rn5gT9%)m$$#mRU$J6FXNwo%X><3(is6QG>Dr6;lY*hou=|s^(teP{$Cz1_k<N-Dhcb?J3m@w#!s{w7(=d=a4}93E&z-TO0CBhR9W1aS1LIcxwvUq=Pbg>Z7Nuby50t<YK^Y0VlMr33K;DrK@iU@Q=m&f)zn=oy4rs)g>3n!E!)E&MV3A-qSf0@59`VtP<W^cjdHVbi!B5u!IxZuAX62zPf1ii7ANe!^HP7HkjGCh~8e0pQ7b3pW>$aK^alp+=6dx|04kvjCMlC|{1R&m4_oxEpH^9BN#t-rvUXflb7n*}|8WB#o_euZh|Fiw!((7=)OuGC93%I25Df<e<kC1(03lgUU;>tb;3>|2I4clv;e}Q9s4{hIhPEM4=Hpy*7KcOV8uN7DqE_WW}v{Prt(}CaW&c=oy4<wlEUFZD>xr7jRLAG6SuviS+&2QAUm`&_sLwj-Abx87r5AYkByGati4rzg1=(q##U6V2@^c+^Qpkk5ggDep`M8C5{WWAjXB9&eH=}f9Lf-S*)Z?C7?=ZH$-*9|P!5xkKoz6u<i`@{{~Q#X+KG-8-@?Wh6`BLFLwicGKp`qk3%;2Q7`o=x-48`%Y>uoDJ)Pzl^^bMhct!3XZXu4Ax9=lQ7lQR}_B=ceghr#ajCQ809L9~n;zgQ^7Vw)$~(c>PEON%8yE=UvAJ5=m8ow&}Z_3a3qD{me>(FdEUvR8!X<BC<fyn1JI$jF!fLYZg$&$_&laG{Gop)*|?1<6>KHq%;l#Hr6;cPH*1}wBEFxh9bMX%Ns_F2XlGJ-zLIx6rtRKB9LQGaXcbByTxgW!=xNzx4-?XsqoD7qti=q&q7n<tXw!3XV@p2@;3(uN;GDU9Bz~lB+3+9iPI^Ca=MwkW_IS9`DAkF!d;bRT?T!`Kv?a-F8P&t%swvuM_241CS`i5L{2-dAsXAcRd+$Ph@p4Mb7?YY^BFONF~|?Z_br!8FHLpU7EdlOSyOPH$$^L;x*727W2xb7{NCGd!Ozj*Sq+l6-SIPFP70BpG;Z{wAKuY|@zN09vIyj>u*-OsYT^7+HdYCFzuPd@pr*3psJJ@27rVK>6V)`!(*7S4d+jQP9^dtFHjfm!=tL2{#fo`e7{OU{N^Iu5SnB*GaF|nYlZG?&AxFTS2LE^moPIF%ue(wv?rPMGGkeE9mhT0jokE+E9j$NuFxMd`Q^6iG{T4gX2Qb?^Aq7T~MvWf=ZdHc5f7VKx5rc!d1{5{V>C`%GjICnB(yY0oy}rr1qI}1;y9B0ZwCOK?8wJC=Z0DQ-GU;wYc{s?}swQ40C3a@qd`JvGEI*lhzr+xWKI{bm+CIvr`H{N|S%&!!O*P-J;aRqTg6DOQ`;fQo)Vy9SOs*OYhNM#y@MKbXZMUkFc+4gy()7B$SQF#jh?+)w@u7>xJmFSsPsYlQr%8;CaC561+ipj_*^%DJ`&*P{MkE?U+HdWD!Si`z17sD092@{PXg{^BVrJ?4=z|zGT%Zm|?|2YMrb~w>&L9;Vj<pey?N)4ESN_VCw>g1EhNFGw26qO4!QB)JW67UeEd_G!ZJ$@dpmEr?$ke}1gX~@)m~o5t<`37o1Womq4O9C^oN8*0d2`!a^nK__R<6=jly8ZaP7~Agd>yxE9DAtoE7ANYeX}a3N9auMZ6bhdl=avZdrz;+*=n*-9j)9NOY3D(d~UtW6<z=M+PhNj+lPi`XHi>rQx^+Ag&mXX82{oiHX=lLbH3eK@&zCgSNKTsARk}1KcuiyBL3lgo4++3>(Q|Cp21pflGwwFg$ZU36scYk!@RV4BzK7w5)OG5e}aBlvd|Ag8rRz^P=35d#^0r=f7{0k?8zAMVSpQMaHtqGm9d9gl;3k2WJ!F90{LY6?Swy2I|VFb=qgcQAvCqQZ9le?U&z7o&`SXEh?@5JcvR<fko7ov)x!JUEwX%}>aUy|rHj)GRK4)IW(eD$3XPB$V8A=KF@;Xau&EdIRahp0is=0kv_hqOFU^oN7y`n8dK@JDR*IM;;Xju<*rd1fQO|k(?gkPw$y&37^brvGU@HBeZ6a-Zy9xu-PE5~`bML_j9C!qg7U72vW0@qRgC<gV4iQ{Edzl24gSR;F(uS3}IuZ@EoqUR@Bod|Q5^@8<zYP>!e7PoN$eVzD6j_b3XGv`fkM3jcZ3;HdWHyrFk_;92T_{5Zcqkky1ChpJ4MaA?X~wh3i*pPeM2o&sl**r59&1>>O{TkQsVsh;FcFNyDW5~4Gz@@<4%Y8Myr+m?Ml?@-7A$}H?s;_$jFVlxn<nod>yN|unQ<{DN~9<16Ixqe9*$5K4nE90aMp)3X@fiu=%%ZO+I89)uN4GrVYf3Pncu14!g<SZi*th^rvfkaYH{Ds4&+ZS)%DT~$LaOu9N_5{VhR2Jy=ruZc6x9gIPO~*aXGJFCr!A+>GHa*H<j~Lluy;B128Nlt*%R@B(L}TX7ZA>C1eP|N{{m*kMKvC*3Qy&Tm+vUkJli+An=mgk+tYknAM@x;PTZ0D9Hs6NvucDE8O1;y)m*y^(4w!i(q_5I%A0EMjBKr7S9=5q8~AK`qif>M#9^lNY)5c+U0tjCKZeAVv@UFfB@K*+Vq{w56#m#s%U!_@37mNHEF2%;b{o1e}VU|U4I_P!+L>wb`1GK<0+w0O{|RRf6QzJ`x2xN1#8qBvj8rE+;LOth;Iwa_kSu`U8a+Mn)!6=EP4p+|ADF-CpQ|sq63N;Dge3lK{?Te0Mp{L1X@ynEF4HNxT{b4sU9<a(l4>x!|Y8Y*P>Sx(pU(XBydhIyB2$ll1Mp`ZkEvz7Rj-Ht^TVeKc3n&zR3#)NZH1JF-&lGjW?l~nL4?W@AYa-Lu<pC!bZ_4n&e?dC2>jRl`)A%`<#{<^>I0xboLLh;<Lu>`Y5fEj-o(rb@6-nRh}nY3-P(!m#;uokQW$P%Yg7s4e_4_RskOfbw%<xccSo7)Nz#1;(iW5^QZ?maY9O0JUO4O%WX4CR)5w0T75V??uq+~S>61oUWVb!txagahcPp)SOCp!rwQRpMRrcBDlaP@%%a_sX-9X}%Qn39q?)3}Q~aei?bxYhmW$Kgw3hPB&LiLEwQAv7Pc(RF(itS7(3AFK=_2n)q0G{OErBpyJ??a?#7ROdSRX_qz~8l%bPDAoQAitjV);zFQ+Rn(soC9?o%Qkhw}l@P^H3l}hTutVG2kp%tIWUt+^pir0bEEs%;*j^Em1n^)@)`)Y4~+06OA-US8`_6@mv^O^THqicg(^9K^sol4@IEU%&9XMQzEuRJnsOQX(dCBu-*hJ)lYpaGW*-I|3=7Z`7=>Og%aALjTBJ-Y2p{GFUTs8V5GGx|7~h(=_EfKLUV(JWt8veJR#zAM00`#j-G>GnDZd2a0*}$s)0Y9P=G(rhAU(JmTz7l*%z(s<i-m8$_8PFitvAWsA*<^hV4%y_eJN@@*mkj?3Y4s0nsWxwm_qG-DEKtfO4DSnwRAVF2cCh5Pvsc9eY`=bl)Dh5-8b6IIiD@QW7B7!-E3k;pFr_(QBmyb6P<9&bTO6#wE-#eY?zuh|V4TO+U1yILP6AN$KI#?mUM?HUSHle*{N9O+y8ma5)i@zyNY`Qd6diH>7Vwv1^msi5ASLDLW+$ycjC?=&K+=5>Z&?Cc{Q{MVgTSRjmmJ*$sbiQ&c0EgbQd?`CG=}l<Yne1H$EE--l%(Gf!V2M3lwV*za&J+0<Iudpi2*^|hF7;UfB?kDwkXwO~ZImZFDS^8^2)G0_YsO$5O<xNi{qwoaRPNiuHHxYj!YnWI)=a3dx8M?Q7w2G!<$Aclb$GN$8XGn0-mK>@WO7W&UDGzKHWeCq9UhTcm&HZw3Wi1Aj<O)kX;FTNlqb7Ygt=}9a2sz@>E*l{-R=-zWtn+78GhzsLS7Z;3`5rrP}1x-9$j8#6ZJB}@NqL1?S4=d{^$GlEd@`pYz=~o;uJ7Snigkpkph}N+>(te^B-glti<?97E6OrOZ;=#crTsrLNj<}#aj|hS=|D96aHOkFwQLatE4%hg3#<@1LBE^WYVIG2r1N*lB9^Yx#=fe2IbOoDH&2T8A)ZON{-=VfkM^R$U#k<mS`@8PGc|zxS2#tgQaKwQ*9LI?y8==V~aMvf$JJ%=dUGSrYwX*5nYG?|u!>sl^TrO9qJu{wq%@647MF?YI&D#=R$ZCLC#HkF7Mrsc{FBfQX@C@~wK#WTGw7S}U${Q!Wp&;699o%ZVZdiw@Y~JQj`l4^xsTDD1jE!X|v8d$~!KJ5`@(&&lbJ6aY7^oN!xG}0jhd@8!XfPI}JAG;C3Xr;Rv|>xL+Dnx8Fz|VorzPwHaY!=hE%0fsOlrxFLo}pqT)??Phb~+`3=M4-7gs=>*G*KHYzic_C?}%n9AN8ZszA@wru(VuLSaw|L0}|*{_Q&c{i&kfKIp&tHo|TW0z=~#;3}K{^Q}fV>#*-gfaiT5;UMn?>Da07N#=4(076F(mi%Q?ai{KLAhn4<Oy*<yAL%>cQ(-2^W(5|eC^elJmLH2ISjGBG)XKq9S#Va;GS9Cr&CJqhCeR@spZXe)8L1Awa|pkJYB*fMwmPx&CjP`gsuNFu+Qo*^jQr?6I6G))8JjeqE0v{d*md=q&1BK18?b!M8|rE!FKf1cLC#&M858aiZ9EGC&aa$q9z?Z2m%y6-?3VQqd7mHX5px(NV<8TzKtuzFPLDWAABiYn>GeNq43cV(aF{KPfH~%=fxr!Qc2ts}9!`1iu0UQ{{yVu+le}^$K_$;ODkc6XQjr?Txk?V*((Vh^QNfJLN6Cjgp#iRTMoD6o{TD@qmo~}X!BDuPxqg5Ga_49!jcz+C^1>lFI={ZlZGg&(X`8#yFpo$*-3~?03-Jp`B7;$2yWA<ap4#FyqAsPOJwyXu^_WVTzXch+21yAouQ;Yu<}ZLmr77qtdLr*-D<R4}#7s%y51SZ)CsVX6<iQ1ge&U3fH2{j7=6f5RaSc-=3^Z$*y;fZ(KnuJDw6_k2pp7b4?PN2eg}zJBi|cxa;RB4-Lwxv0SR>FpH5IC&uYm<B+=iZ{A!UY=m9wMFMkf9!^Ep3!m)lr{Y_C4HUFM$$qqYBaVq89x&`8($!t-*-nd%eM5xFj_%3D8XwgVR9vpN_<SSOQNe_3<}B{ZZ-8Py!HY(29}PFN6Y2j!<r5Z55H3^!&YM<DJbkKovt!gC*vW`0O@wZVrVxuBpmeBDhU;ay&a4G1h+K$g2up1PbvkK_Rm@!3r{Cawy|)pV1fFaH5lPavXe!FKe$oQ$@o$ZSKN>B$5vvwcJIINB40v8$rQ)%rk9(6z)=mCiQq=6;5tFN6$10v4M<sV5sSyE_qB;YgEm4NgTA3>y~I=ov5NOHk`AQ7UAO`<SkGAcEbkoRbo0Z0DO9upA>#b02d|q-~`{yY0(D<Y^SkCb5$HeDt4P<HXeKw6{k5I0m|hN=lVwYyrWRy;}Q2Eu%coq~$gwkyS!7e>OX!aVmYC5M@|9Z$sx4``-b+l&VCL0VZpG83Z-vpVW=dzY9Gn<MAjg#;!?fqiGdBqs%Uns_*VTMSMFDG7X=qYRax7InV(CV$l!l*y#(ew|$WyTHscx4R1K$pF56aU2JgmR+2?lD><iWYz#h?QJg-g$Vi8(UN>F!4jTzGPQTV*sbG0L<a`8IohTPv?UVZkL2MZCu5@2Eysiqp@qKq7`qutHvp^nTg}$ox<83rbKxE`kNMMo5eHEASUb(h9avaBY_<=)@(py9<AvV0D>04=hhQU$JH@tDkpTpeosJ&wu!J$dFJ0$7+;2*3D-0=_Gl8o>r{|y;21}s1xl;qcnH4#WwU<JRl``0K1HMvp41_5fQIyMqxA|-Hzzx^?K%u%PPOe$Z?EO2Nc!bGYkr%YB70|qz1T*6k`QdlO+3-POCHyo6Br1%|dLbC=l^1Syso8GI@8PuVwjsq{cIkBXm3<KsyDKT0I$ToC8tRd^gO2|z#ASDHoJdYwN)BLE6=!y4qQifEP{CWD~9!o+p8+BkNQOJ(U{tmm+(-3!prBcEdY0EuM4iK-lO>VFDP&0c>xTSXwMXo_^-^j#K4xw)*5Su4Xk)6zT3IR8ii$HF`ceNQD;>-!`658e44z40pT~VHGL-W=CcST`zLZ<nsN|l98I*K5{fdd9mx-)I=9l?9T<{d#;kF@WO80WepW_{6SV*OR!l03tb$k>)c>1INH%%nJ0x}yX<MC&fV5#vA^N1=ndYvCIubl?h}P-nc}TsS15M1IQ<<Y1C2-J71l_e*wevB31VtLE*W2jaBE96hfnZM=XvqQaTc=6Uf8C8ip;w0DGn64hWAFAveMiGnIP7ivd|H_J5b5B1Ez5mOpCHcLd8WH=m7`c*{$w=B-^egBX&c{7}F3_4&ta8t9OX!Ymq_Md>+6cK@)A~if+tZP;$^4E~I)f6$x=g}>8Q?!}f&vYXl&VHd&Snx<&MV9rRw&80Pq%D4@Da{I=foBAcwdqntOdN7`e5yYukrN^LKxS}Qp?$jnIWh#m?pPZz$ENrq%}yv2&+HSYG8@bXwdyXqg75IT#%?lt2>lDS^aDQOK-uNm)H)dcl}fI%8Y)H)m`9F9l#)oR&D+8UHTh8%v=|f^LgZaS?Uh^N*x)*e&;n-6!yVri$NvGo*hX((kA+D4t)`g+sTIYlXE16eQ{jNQI&(#Wt1%gMR;$`JS^zHcM@dHLJ13Rfl(%)Sm29yGv_l0{Tt>6ET;a3bi)Kn(5M-sbroq?*8-TrYc?);%+8^}iPLy|f0$~PTAl(KQNAEg)(Je`uWkSD3po~;M_t>}$3-56nlbL@#nfUNn3Vy1vtT_^@w;Wkw(@}MnP5z(?D>v7!&69zZSQaoSqLk{;e?6#)jy-#*<9ES}R6$%H;URQVAiOc!_?-gn?GR(-L6fjyS!Az_Qi4@8qgQ6gM}ej_Tfh5Qnl`tF|J}k?8310TwQvgrL2Dv_%j1|F;YacVSW6>Z8jtpB&9&y%XeUruSJT}JB3G*}l4spTx{L=C9&aZm$7*Zk2F3(dOYfO7+IQ*tXN-7yzgtZL^PbO^U{g~~6dEr^tP9A7dxB)r>Mosw%=V&*_@a@-dKa!j!<Va4fsO=5=QL*VDb-tAp)gEA52B$JakEB}e#I0fpv$`%hDRwN%b{(}&5gFekM}wBA4mMSK&<s?^Q_tsE(UvpGvNAJbjkMS^<YNRe7k9r4G6+OgE<^limqq;iZ-EBa~E#2Ngx7y-*jLAL#@0|4jn=>quW;aV2Ci8mmd;CTC{zQ1G?h-cggr41)!*&dB#vfo2`v)m4S1S5mfgEWPp&Xn{43b_utj$R8P3=kkCcza`P_w(<XXI(0M57Je3wY>Xe&sm#0DM587t{OS5l8BicF#UhjVEs3J@9|7FTCfJf#DjFTnmeF6bEmlB^c;1C>CRHtg9gZ@8tXRQx;0c216%gsJuwGCXwQ}}LLZO6DrmJmTtZbp2ZkBt0a77~^7wf=r>&fvKG2asetBIRDK9ZIsLW)>YF#*ViesM45&_fqfBXja=ZjH6-+iR-mdnX>j4`$^7Vs*@7QZ)fz-(kPafqHdz+qo`2>-<yp8gr&kjPUVlRb!xBk9IGeBfn27g;^t~TTg1w)Mr&QMR!~1DWQxW(R*U4o;Cz(sYX*#&0i%$gWq{|Vfq0d5WIv(#g>rVw^D>R%$i=V>ajO<*_Xm`)#M8d<Y@EVo2CTl)9nUhN$Yp8k#FSzl&-|;{%<f9(v*_&zqjsp$ET3R#rhra%n)ost#733FhI__@uW>0!yR-H67-dG~@+|p!GJMfi5$lgn%!mwA{=KK>hYA+Y0Zb37x|8M*6D=%xx6d+uRciHHN@^bHCe|gE!_Y~aY$IXz@}-(@^B}hJY5f=u>QmyjW}28PHB-ilPG6YEzxGWSsu}NMPVVUdwtm?v7pyaK?z}-)g<zJY*=7zzbD&(MP>{t~{5Evj+cc7HHoP(~S@SzP=CYO8clUZ`te!nz@US^`(Ajs|t{cqn{?lBuy`W*IdfnxnpF99~d482&laLL}@N~fK%@VfPZdW`o&9sdX0?|;D3Jm<!X=254Trz?~*n2h=mo3A=!6Oa@y39<tR%>9B^RqPI_<)?29I;*d5av~+w)Dur_JjsGyhzgbrXr4*XuEqEA}(Z1$ubwRmOen_!~D9`c7TJ~0<%QEvb&56l#@e)fp&;C<TC$03PeU%3oRX2)k(PYXMHQH@6w7mv5cR!SMfSu48A}i&fFQX{6qBK9jdy{xJ@O(kb}_9D$&~gD(6<xJC+Lf4T59!0zw>BX(Z$mFUM2%E#@7oh_@3n1^)s4Z5MkWWaEv-S~);r(!-!dC_w!$*X(dLRt{<)A)uSJ4xfCn&yt2sFoN$`0rm!~)!@2==S(|@Z8z9c_SryKT0SPJ0Xc%Yi(gcNSu72xVPNC(o0{x|m;Nhxx_3p$FH%<DavCEXU77btQPf4jMrI#M=^PC9CGQ5YGcyI)Qs?LJyN%a<BvgmNudn*bbs@8h#lU<@C~I_~Kpx)0(_2t8GI-m$W8G9JP21^7>w?0L)cw_FkGD-iw>r~oM<Jrvkfk}(!7vb>aeIc`zMTWE+=XWIaI4hxiXBhJy`-Pt8J)$nb5`IQl7KJ0VuIA7#;Y<2&K*As1)jOpT^P0p$|949Sy&Njq<u88a%)r*@xe^7$vn6?mXU3Q(0s*K?&wSmO-rP=kWl(44$I9o0Ua_sbp*;aawJ0;9sMQ#2xkt(EqnC1Og#~H@R{y3s2`>uk+<mP&WY>@&IvSN8z%59NTq0r0Ku%^6%03y)C6R1Wfsj8y0wtgeME3G*eDR;PWN{n5Vx%*X7wdU+aeYelX@wqAS3R*OmzK^>7Vo^h0i#3-k^zu0`~LDa=YF&24|hX#^b;R^c7F@S@(;M>wopyPIPFEj1d$lAWNu;8pu)uIj1s8?ddy3VEAkK@S!hbohhb*E+{%_$cy9`iGI<5p>Poy;R0t<p+6`$ZaWlULQm+_gXrK}Ty86umC+R(SfKzp<i-tb>7{Ctg)*uykZ)N18A@bN6sd|3v4X$(I`t}Q_zKR1#wU@nfj%&@dcqu!#W2iOMKoxdCuIUgv(QYrf<EbKf<(O6pxmq&MSW#24}v^zlGOx<G`Q#BsgehHkU{5KFfJyp5u-JPY?+-_rhDcs22MMxBAzL_Sb;;Ic8e83D~$xL5XEj!8hbo^7;Y_8uEKak=KAvuR_!aeo|)krXZbTfUmrmt>jUb}`Z{Urn_+dYo~bY!iI~GiZ5;D_LS8AjW55PBqeg77X}VgBF#s<c8Co$4Ohp=^88t++Pq@GaF}0WcizVW^xQeXBky315CtPsS+i0bf4CtI0xH*}3wkpHsQK`_MJ_UjwY}o?FpY+=X%87tcx)gvB6xhCYQl_1Oi$e6(5Q&XtV-1_t&>n}VU~4FL*+Zm<+A;}l3fA7Oz+|sAkxseAiH8O{ULKi2T_A9c3osg>L~>MdNQd)_Z(01YI!fg0efWOn<tc=;aAQFyZYHY*n}eClGsE3#>>Jq%F5WqzyDbhWQZiQSess$@T{oqn&7e?+QuCP$Q5gilcs-iu?|Q7NWD9IJ_jdapSyM~ucx|J~k6c5{lSMn_JL}d?Pjg8frxt+H)deH}Wgv!G@U(81I(W9`G?_G``>+#^(K)z@{tpZwqR=If^oO?US*Nd7afB81EqGUe5(npiF~Rl7{uxf14<LRtTmHNr{NqKu`$LrRU4O-P92a833ZO18+Dz2CCW`i?lKr6M!W??*9EXjyGJq%>&{~F+us}E23hS3=*a(IQ6%D)`E<4~4fM^|H;<iwM>ANt=TTOs*UtK*;$QOsZ@C;^-82zR+(Jie+`z+i4fnA$q8kfc&hpc}#4-pW`{tkcm$mpRYoV0o<_=RAwc8RGJ!HDJ076g4W6BoSumK!P;NAfadF&__n5(DSI1~3XKsT6Oi+gbNR$hH+eU@7KNBLa<inv6CgA6ibO!}Xtv^9~3Xz4GXYEfzxlP`D1_Q6y3nz}7??i%M*9K7!$`0|J~;z)0)=tQQE@u3aXI=`C06H0cH8dBvme!sp9P{8r7NV!PKcqI~F@emyr4&w>u{TGvC_Is!3BymW)*CDPlsdwKHI)x=B|mBIz%GF(w;0>^ag0X#KLi1P>qI{Sq3iLx&~#BcxZuJx)ABL+t|A9MZZxf{`)$cB9yXu~z;l1`y4Irvnu?+xxI!_xYe6^DHhc-{cjc$uCCl&*)a;fCq;%MkN~CR?yItUZA|y|S7`Rn_Bpf)V4(=N2#wv~!gbZ6Q2<QbX9MT|upjL##?vs`O~|M{K#TBV1&F>f|AF*aL%6$h<E&^{)$tqg`A4CecWxt{1Vm7q~}3`VfK;$ny+<E7NnO@hfo44?2J(1&N|66B;)uwaU<t$g+W%aRv99$iqJ9L4-F=Hc8D+if__YF`}=)On9C49Vy}*@%<;gl&+6!OE2zWxidnQCx@tD4}=8d2|^Mv08O%yuJdj|Ah4z9s@5fvmK4O%Niw3KtbLMf0s|AI#wlV$WlQ{l=fLtB*Hby<{*B60cvkehU3_2wOOZFu04Fe^)h3fYedGKUL5iL`Tb0gg2kPg5YHhnZr;vkh7K{e231=cqfdau2ltiio!7sN5n$TG*p(Lo(PA~f>=eT%`wTdyN!7w!!!lFttoQ_x(PaZbG!NrZ_50%Sp3;W75<CZq=!WjVTx$8$J<OO@^qEj}sv)O3isWt2ZdL^xqcV<N;VwNDGDEX$@XHdwlX!m}W(TbmiR<A&eDPM{*gW>&KDP`oYZN>_UMjt3U`4j6eUh3G9;(VMvs%XL;#eipZ5~rT&+&d^IIlpbyff1gIClHr=NJ)K+OM#+5*^yd87VYe)IM<V%gbE8WAs)1U5}j|)TrB$58)CxCt{p9L7kC+XMA#1w;Q<5+o|i-O(3RBSaP*_isR9<kXqx~;>1I!v@)8K}e@P$Dv9{Aq@XB9c(9r63mpT99B1iZAMt+HylH-33{}p2P5~~(4G0%v(KV|E>a(POxR0W71u{wdpv-}(4;%}U}v=uTJG3cr05U)i<^)aKpTr$0!07)xtfXE8Y%y>P8lr!PlQGveuX>pyk75w(XhK3-V+j3+>*1RaZuv^r$+xhqgl;oEXWnS1?8Bvg$;}V*uR?~_`2Cwg`_8>0`le^REJPSpCb5Lku*}#`hL#zh{1p|gwQ`mbj4<5Vxg`i`&6$HisdK&NEpj7TuUGrr(lZlyQ$bu;_PwlA$;m1_(=B!$!&u;Vo&}L}o*<_Scv-9=N)lB=H5nIK!O4Ojco&s75^VVNgjT*(roT;`^T`?mHb!=G|`#OmRiAd{vVx#0J(jPax<2#gmec1}*?FND6aICk|z^w1)#8Sgie4vMh7}p}%hjm&BTs<JO2C*8cNM0R9!}XG(F4vRi)sB6SOZgkbvkIm|8dUZ-m(Tq?^!gS8@pM*$%UI3&NybPda9K;DcF;sEU@OC>54ugF#g-iuGG~H6R@mD-8sJA8WYuuZ(8O&;YFUQ0lrB$vBRGdDO`R7W?kcoEXknT~Y-~YlvWczXI|SBuF?43v{xhETb*Ie^vPK7>-Lc4WATFtkEFLl_<mnmXhz>liv~rh>JunWPa}qTwbweSjAL&2(m;NNp#;5*|!k-Ts4dxj<w)!%Glo=47Av~{51%9@S@u7yE?pwLGD4OB+8p_gUJ|_#4M(Ajm{z&=&@JmfC*(-i9c3R`nC;Rp2c*=)wBA}lHogIZ0T;SCEh#-X+*kB8B5maFcgqvVea|O)GE=_6yu~v9|N_bTNuYtB%AfcKO%+eu%eSVh6&UzyQV+uANk%2&?{Ug<UG>Ix47n#aPvRmK@9g>V0!TuaBc+nytgJ>A40ATO2>A4?3^B(nhFsUJyyz2YOL2~kv7D4fWoA5u2qb@?PDAW<!S>w8q#N^vjl+vC(#ISSWkuaQ!E(c}-?z!!^cbh^62lx^mXG75e69EYt8^ThFdO2X+_x7`)&Bkl#i^umniCd;dD_CwUE3;pr(#bd#Dw}NyV0PIpZdz);WaZLPVI|AZ+DT*OKPm<jDhJxgjNJ)kGoaKsI0t~KCf!Q3fu)sukk?8p_Qvr%XVMWS)R}1<xw<G!UIbE(gi%XNEZUaJA4#~RRE(avckUJkx%2{$rE%V^0uXW{LHReBFYp_m95et+(L#$*9qVQjyq_)X0hDLK1ylhIGd676OJKYRi1_)K_o~^LSl|h6YM-33F56d!FbNi^bW@Z1xyXQV(w2;MNiy}O>(1SISQ{8Nnvna$<hQ40fTkolhtJ5H6nV;Y-I6Ah#Q?Ajn98N5EU4jT9R~787zN@li_)2J2(!qsMZdBOq;jTz@=iT!IvuK0R$%y@uv+<`?mti}W+3M9I@QvFBfdcht%gz+715o!`xmk+M)bz`^pnhia$|<o4$K!dAHqlSs^ZHeUOiRTM4`rD?Ye~)@HCk>27a+t8BO(8_$gvfN4dmEHr{q>m^fG@e5D>wSP)$ir+I%|&1a`vxpUAC1qVtwO?4iWnij~rn}1A4Icq-B*P>1o5iiwck|^1n^nbYKzTW?M3W>;*MtEpCK1dggc|l!KjTatF&fOH*)0_YI*4lQEim{c7Mxu<XoFx5Y6VjG&y<tgI+@sAvUf@l?)4gea-)l0%GR4GSt=ql9)tIv3i-wej@SZe|yL$=Fc4ZB`kFB}S&3N*<Y^w=Q%54FEBgdre^?}w$paB7p()FMDtISB<eJ(vm;Q>|3ECT*J+Y%j6g76m2c$t&GrUEK^C&6LTG)h*!2<$#a&vZ{`oqjSMYk@8sd^PS^CG1bc9;a!(0Ez(_0Kj}cqp!dLplMickWiTcNFc`q`^hUAvBbMK#RhXw{buA$+bKSA?6(ULS;cJRf?s0t46nbk;&$(A8Uu|ktCYX;I*0876N@{*co5-=!)UwolH?b`Ygwk0Y{;zGOnz^XP**COi#(JZ?g<q*L+5K06md{VobtG43HT?<J)2rjU^nntiShx0WIFwvIBRW?M#Ph$>#OdduqY-+uqDLz_lCBX;}+SM0k*p+rOa8LqZe{*!Hr&PcS-{OHAGp#lh<emD09Z#TMg8fkhhJAcoqS1CcpNeirSv2|9~)AL)uWl&9PAwnt~Fy8K96;d67M+b<t~lbXps!z-c{qCh}4MeW)4}8URjdBG{D*e<+zO8sA7eJtn%0G;*>W8v&MZ-Vl8mCugn;228s$^@$2aI9*#i)q6Us*;l~AvJGV9eD1=sLa~kL13Gx=D~S&P*dXtk0<(qV5C`PF;@sP{6CuxeIVaux-&c71?xJR9oHO;V>=dTFm(lm~5%Z}^fde&8kfh}syGzP?$JD6(NYfhje6%%H$Q^nqPU`+4u^;a|;xGOdRQ1Od4J}hAbsK474vPt9!mpM0#PWU<`(6+e6^eZG8rz+<!KhLH<GJ(>F7kcL5ZACRNhPil;<SRAxC>Z%y5uP0m;p)kVOBsNvw9dZ1M;*rKDG*9bdL9mMS6A@{2CBh1k}`$%};lVR{Df6wHu+MT?Ounhgj<uwI*0;1U<HYn061OaB0TeW(EtdWcZ10N&D-hB*8Esf{GU38mIDoZIiq~JN|u>YO(7AO70=%D~l8!Pq^BejHmoQBcepbvHeW3ahXZGjy<?1F7AP5c`U_q8d~ULJS_bL)$-{^KtjNe&*CAR4kSp3F9oA_M15tvv_9HNBeBSrWnB(B)Nhx7x18aTts0^K)=n9b;nyyWu=llMsM>^&gPTqS*=6|9vgaRbC>VkG=u}92=+r_g<&S+z#Ycxriw^~!J8u;g*Qhn3FOJtAb?r(GP_-CIchh<g3?j6QgEkZAF|7giR_K)M^=AS-dF5SR^RkDi)IaNWNn>x{_TAAYA5!gN<GoLkTfNGpBK$s;TuD*&(n6rk^JdDWq6oJ|g{>ht*5K4p^!PpE!QJCCl=2sRlZ;8-(=rp|*+d2I@MKKmW(nWcDU%9gGy_qZwcR4AkZ~Cz%3yFkR|&%5CIfw;7{)HQy|{t4njpHXWDB8K&*<r>fln@(^@kgvc<m%u)lh^K*k*Ca-Vjl%P$<xnLzcPwnyE9T%8nnIB}|~35G*d^?<cDd7_6IbF=0&zPO5hA9P5~YQ~uoahCGW;Z7!iYK12MIIAG@Ofqv9*l*gsprhTRE6sZi^^zU1l6<=KSb~cb{#}+RD0w`0nVo1GzO|tDNk0HS?22XrIfC~eMJ^+S?K8J14QmG_<%qrF~a|0V{s6DB!=zp8-Ugmqr#c+WWyr*tog*bTVDYPf5fN;7z-P?o(nH^Mb7J)hUZz=pBNjHS{GdRg06gH5fuVCx>4uY1mu1ZHLd4S+b?a0-ZDE#@m02tIWC+sHy2}U`4LNsS-{9tV>Oe0}-0z7gWc3TidJ7vyTq}}dMU?C%`tupeK{H2Qre+z0&<`7gGLJT0C0>YI~Np!S2m=pFW2E^!aGEI!RANvQEevV4K8GovwJmwI-Rgof3-hj0@DBY4te#+)rQ*P=F4=`B!<gI#Hl>^7=cv7r>)*Z!NIm~7v6FIAc4EnoMG$8~xsvLX2G|auxGeqs(mwZELchQ4$C7SNx{tf=m4^GdeZfObg7|3H4MgiA>GX&sfB0`Te00Nu0iA!eX2zrNpAB6*oJRcSpkdkGj0|DbczAn*wFd#EK?aoeMM_spL4RA`2B6)IAuRoFVlOgGOZC&3ZZhAqM!ufo0ucomEoYCVnF=KPQ7eP33G3h!+`FB6ML1lQlMx6bJr=+#=GxldvV)%p@@sUyIBwJv@fy#@WY&B;#7$dx1c_Hw^vYHll34Y{CXH4}gZ>yr{`dB1ozoshfQ*CS0D5bblQd||WbH>e7@AcCHl7=Cs%qJ|Qs$PxbClK1D$Xnur$Id7LY1TVWNl--KN$RfGQg^{BSu9Z|_MqUFG7u5^s1!|&8-zB{yIXILk^^v}G~l-!32MvMZUQji*c$Gi#hZig6NO+N2pcOHuroHx2ot092m^V@Ebo?nXjK;CcSH*mp5^2a1Oa)A)tpHE)Z&=t01bp;kDQNz7oi0;V0)*=T%P9N%m-0|$|*-DXPsuZ=A_Itsx1p#6%5WA#5rE9V@-kRn5hcmxF%s`T`rK=Rj0Wls@`00d&gL8d5|)Yv{*zSw5n^|L@jwfs2i59zno=Q2eU+_&N{!Kf@tb+_#6B)KRUDy%%iwT=b`vhE;<~HVQ`3d@LhQYrSJwxNblt?Sq7CTt;(u(mdqX1p(lFmAsOVE(jklt#T?GXJ(4;tPf;#Z*66?&4Vvqrs+Z3GR@Bno2I3iH)Qj7IwdB5M?CUa~NIFOA5vV&QANdZJ@?b=<Nk#TXM1Tv-7F~hmcqzYe5niN*Zb&}Q5|UNY2lR~i|IPsEmKFl{Ks+??O8n6f*^h`o&_krl-6;_X+TZ(B3uIIr(^$yib%88Io@?wr`(et3_YI(BS<JYrBj~FW+R%2g-IV&@E_XWVC99j4MAovHE^qZ$qo%5#1^ufD7e>RlZYsRN$PPf8pU>+pLFN49qY~<L+!>E-jg|nyb?+ClOR+H!o{5sKIJ|;v>0zyKtMs}Og-|n22s(iA;yebqIGki}{xCniWQL*w&^l7mNmjY+M>gtYWX&o_QRC{UZpb?YOOh<S%Yd@VJ_1IVL_MxwkebX9JK>V!F#>fyNC2jlT5q2UiK)A}nkQ$10*%~B9<3vz7xA&V<TEMi1cat!#gE<7msyOc$lk<)sOctJ6S<UP`D_yzgx{W?h6@~YUd_@v5K}Xw>GSlb7{>WcgGd1^aE8T9Ek_<Cak+=_(370G7YipQ{Ga<i)`vGZpW7stYCqL@K9s11p5D9I5MY7B00r%j^2?7X(<nrwC><e1@S6{fl0tDX0^3!s&~oTh`r9aV3|9>!|66iRIMB4<zd+x|Z870GNJ!mkSGAB^$Toz67Hf7GouXOHv>_<H%HtaaS6=^aF~88}4X}&9g<S6V#NO=bYegUhD04Ga+V_tKai4lWx0!bLip?m0C*>&h42%!kA`jaq$m$r`G0Kz=J&Fak((o@N;0q1dksZ)$*f)rfm3(IwXy_gGL{%DeGG=!QRxO==z@%6k?U7Mgycdc`s){IcYCZC+oJhF`j9rJN(k2+)A8n=&r&m?NSur5hAZl=&xe)~s53S1Z443jcHx9IFAQV9m;npQ))giI}u4p20I#7zLp$S_5@DZjK21E?wnvp32P!{2$w)+6=Q6J*dz&DbBvE*D!TZTe}Ohb=QYIVqf(lZK?^S&jAjSCVvWTlrk$*nLwj&M&$!TpC%R#W#uP#$l0Vl&0iy{Z>Sj&BXelE<a1RVDxgKa7@*X5WBN1YI;5qX)$+-tsV`K(#j{Z$vh%%j{XU@-5{)w>T62p$_C}QmaOlE1^IoC}SjHJ3E6ttC_<G`p|_;niLT<Q>phKU>V~Ae7O`T2DB<QF>C(2Ia3Az=CG^yX^)MyL<7rE6C_QQNHF3IGuk`9BUPf~_;XdhRP*0r+nom3Tr{~XU{m#NeboT%J50GWxgRfjI_{RFHWfn>oKBe<q+=vocv|1104hv&-baM5a(zN*jjHf}^<hsUohg6mF8P8I>Zf}AHMp>^yo_tIaxu15`NByB!2PnX-Wzo*{r?sT6+nVlhg$^hu#2gH`spZNK<sT}q!$6wym|apV7)0Io&Y~iXxS4)aZH&x_|e8=c*2&3gVxD8q4YT_M$s7t48-{_qX|&L9(IC<C0fa2KO44w$i{L#`A*IKRS<5+_700s3%n~goybyp{y1dj4KM-&#XKM&cJoUC$t$w{{1z>a31FfK;!J<bz`V!FO${95_@4ew&FqxP3m&ydU9tc)-#w36iR5#RJ9Hv<twe8jL_@8)ZU7O>4QGL;9n*R;ux$axIGtX689rpF%nJv}Zd-SzVIzw#BiD}(>W0#v(TmBpMZZTBodbnB4)h8O1~jieY$uUMtjjtbK%vo(k6<hhY`vo8$8yv8SOkxe(5H&&f*CQil0lU&S-^(a@;c}`VUX1M?;k~i$Icdx2S_4mrd1je`uT>0>hJ>r^?-Bcg1J@rChvUk<l+0P0|LdK;Cc6vW4~6^){YmC2;1AVXt2P)J*HUiP7$O6pL4@RO8?abV-}#&!Q56eGBj1uxB?l*&=idwIR$|@E_zthOEK%p4MQfkdNhL2VVRrPP`y;EzOI5Zs?Mh#({gDE(XH2|VLCwq7HXy?;{5zg>2!2e3F!hxj7$XR^q#gL$>VU3#0D4{5drGFy8E;V>YD^^<Q9ORq;<g;aAV{_8DG+zmJW_uoGg5BL{X(t66$~;Q5xpQ9JC`1Jc#0356wH;9mmcjuP~k&7puf6KhDq?#e1>Ftc}#5b~qa+P<pBrYf$5&vmrzAsl0m!6kD3W;B=3M6NRj#01$zf$=vB>9Xd?BRvt=>PVDFt7at5)2PYA3FR=I&k|^mJB=jTrV;tYlDu~eZCSHmBH|CMmJf4c}vA<5b^|vEsnSb<!z9P}P25iQ}C?dhJ1~htgL0raFT0pgqH)bKD=>b(ldC&)kSMO}Dhmhl^;&ata=-iBAu~K9;RxUL4EkOeRbLFVhirnck%oDk<k#20`8)6Bn@now0bRf4c>^J<R8dl*egob2;2JhKykxPJD<D^&Tz<@d8R?4fW&&LNO4ksOE&RrSZsa1>|`nhVC8SDX3{3-B*H*ZsJZ4yY5hLj;NBS~qTH?-3vzwSQB++O;Bkq1EnvVnu?e5jVYv5FfvhlACfdzfE4kbT`!DUNF`T)1bz>js*VAT9znmbmp_9lLxbOrDQ9S3=SWpE+bv#I!wE2%kU?3^Y=kuypMWlXjC?&>>@`It*YC{=g?)!Knk5z@#L$mD<i{MKW{JsXn#+q^;u8qfJ|m5`P>qzz~Lb&EuWV+UOWg{L5{r&WXEwaUPcNhYI~FT#oiLM+t?pe&;kWbp{JdTe6{}a{@mDOhS7q!Ski9`l6Fql&ltYNB{-1x|BaNKz?HtUkR}lve~FB5axkpi<inYg=f~%qyIGEW)HDh`2pM#o>J4q?8Xg`V<<_1JglIFLV{7CdbmfDoC+KzE>@}DuZe#wDngbIUxbIjLq0-&ky`LHpYTWFV;2PPm*;L!HTo@aQ@HFEMe_ACXrO{Zh=DH{{0k9omPh=V_bT5QsTr-qHEH?FxXCY@h<><6B)CjmHr7fe+JV^6sb$u`x`Nmfl6M<Cm7|*Jo25hsv}53*k)SkC7eD0>*$?(505YJ;LQa$pm{td&8R;c9dVlS)8781@Id?NZ*&>LlXTPo${b5{hj#@T_*$6*I?5J|!S&=WJq<BRoX#MT7cT9keA*xniI6Yt0gO?MEp4l&(@Yn=sJY^w4A#HjjxG8>=L>-<Fu2-@h%}pDCl>v*#S+(r^VIMeD1*aX3ICQkY+5yZS!Qt|s)vyy|?Konok)kF!Du0-%!~v8GW^=MXC)uu)4j>ByuTd0-4m!dqm<|gslTNphnrOTZ_lpqkVw;$Q*0y)*`gJKxj;1(wG`93v!Bygg0S$KYKmD;wfAM$(Vox}T3dmnza<rWYzJBf4u~9mD^hD~hZ6%a?X`wCoM__hMqDBf?KjnX@;|<8sZN;{f%`E_JmanMC512itiitS08a8SLOZ?alXVNzo>b|EdDPNLQpjA{Zi-;h@CU3JlX3=f0^~ocfx03fsg8lz?Ez@Eriu@BIkJRG=dX+i*#4zhDEzSwHYj`ZsBd(J%+C$|qsOv0N4GHJ?2*k&_eU|U=I}c<W!M^FA6|%{v#T{p}s=J!K81gamLLIgb!w`82`T<)w?K{>G>#!8fhFNesyhCTyjyFRG`7@(-jsm$QmJ5ZAcudDDN441Q?*(He*T6i)4yCd@1NMY<@PC`5=t|so6-|(ZI9{N$84={?F*4O>o*X6zfD@m_OX1EWy|BQB#fPk3zj8QEHg<K7kF_+<#`ugnU%^+SJc3Qp>#UvYr3OYP*QW{VIASsv9U;ILHO2BDFsff|&69Ou6om3UjR$WYo~fRNlCNh#TruK1El-pm^F;`6qP%8*z2nKd4gNlc7sLNnN`6QW%evCUJpS{icB6Qx^^`~o6XtB(BQQq%LIOU)IVK6nuqMawY(SP0`>a5*JX?+AF5ExJ?uU?+u5br<!Kh3Gg|Q<v${N|wiZ%9=oni=Y7W`eALi*Dd#sEQTOT%`<_TDxXtqeZai!vm=^@4sjK{nuo^J!UZ2Y|oYT&KFPEKD;KWc8Jo?$_|_47?bS!F2nC2}jl7;PmFwwZq{#iGK~dxN>ENTb0bv48EiNR;TZAJ%*!dd`tX>{@*k!c@-i?Wi}p`zCm_iLp9ou4INctRpZ-2@gF-7w7fw1)q)cZYA_+BMXGE<(=wB;L;Wlyn|<hvNH^rNpM3AFjnz~EJf*Al3~#}c#R+2QSoT~%?j#S4DO-qDSpisJ^$bcSn20xj@HC`dI$~IZR}L*B1y>In(yJgbl%9e=PzRh`5io#VrV<PVI)fueJ+lTNb%T#bh;)ZnyuJ$`&jQ~J3-%u!t#}U1DLn4zh)&ZX(l^gfK9RQ~nv!w|D(;E4aTR1>l;sM;!rM^?B`Dl*PAZJT0BW=Um6jKabbWXL&dCM`^MW};6R=SL#yh`1nvjfTxGoe!P_IOoT@l%Ys26u?KgFEsXWhf->#AkJ9`l(VFJbFZx0b;-VqdY1@isW^WlPYMo=1XBneL5Q?a1u`+FC-Uy21$$sJf67=X3$oOOw|>qpe}%8aqZT;iN{m20#o2`V*8(0TyqSG%%5Kz<@17gk-KnpUR=gRqn!ZX0^QE{oT6_-okL(%1(t%W!*@~7PrdwW2TfG6ktVx0fhjE0EhtAno1my_1Mk^D3oxl+d8EBooC1H=NLoTpVBi()DNi?rAGgQqwb)Y3XIKs-;exLUW)NT>j*)P`eYsb{r#gKEKDRMI11ZNH8nL+Y43Obzb(sdK4V|fwxWmHR93BtUe+81A59o+Rm|gN_(^|%_eaJ4H1+2E4`HOy3b8Y%9%dd9RpsvBr8)n?_f|JzkBTE}W_lBV+v|4p92u2m+3Yy3YmrSk89OCneV#M|ir2MlF7~(Q*-@X}>rNiw+ULKhb#dD?027rL5|W2+{U><=ilU?BpsYL4W@@&B7lu6>4cECT<3FuMVs7hNPj77O@AJMmC%zmNtxSo}{HtqG9S~a;{Kf%N#?gadc8~7$A{9Ca9$+d&_7gqPldPvxYzTdx$9-FS09=qHAi`2rv(F*iA?Y%Lg{UTF)uhP@7`%Qj&dO5K^0Kw}Xqn|PySqdC?4Gk}#orV`qq(rfxfajqziqAyUmDKGwuL@$hC4IhXtc=ExGn>WEq2{|ZGx2lsSS@2ZQ+9I=ky%CvDSsb*8s*~n&#%y2<={c1+Wap6TbB}NQjx(o=^Gpsy%yg7XvHHGk2gzkFgCeKCLj!MpIenVs0yy8Qs0CODmScx<M~cUrbb47NUG%HQ;p0_1lDCcn5G1yVM34*X$j$#(XO)X{X{iZcBzS$G#56?c&Qd2r1ngizISO1kxKF1&->dWZU)(0CO+^95g^2j|t@Aa6Fhq`I>!H;RR2K5rhb%<}hg>GKB#F%diZ}AYu(*pbQkvHW-0X8fTmcZ6x&3$Q0PunZP&Riw{-9ep?gmA#Ro7H31D3)+6$Ai3GK0{18ZYOs1r6;r}|lf519YjifwUat_-X8d)w8;wCvb?dj`S?l4thT&|m*<0igm*}!U^T!_O}i`xg_3IlJ2fljz`;>p{i9=c}(5L=mIZ>VB6=QMyP;Sv_t&@!vhRG5U}Tr=$v?chSzz5)a3A4*{(k9xI~<eHFBa8>9@6!<K*gu<(v(91$`dk)n;ovkeIvZ(@KX}&QE#)q~2FFcZG&RbepgWiqhj)XMknx(EYNESU${2thOht{|H3^H?P?`mln6_n76$uS(d*NbCx_Hv?}>u)9=phi^dv{t+^zWIkzcNWnY2;b`*?UxtNV&e~`WB0a;`g&8C<ap$jIT#*@1rM_ak~VNLpNyegvJ|>qxj3VOu*x#fJTEHIfN(kP<=em7xBLD>W+9yfy28|*vtdVDMU9qH7;0B2ig#s06EF2jlRz7l%@9QA&nS+O)r&Gz7k6Wzn3rtrg&2^u$;$g17c8!(Gn-6<P&`c!Nj8YB&8#KiM-BH+4J~GLt5=gB^OSVeSARaR{pAOI`Tb0vYwL`R3gU51$25tll%{y=*FqpS%wdtZ8Gw^B_lm;hPyN07qwjgzHi6A0e{F_Ummau$+|E}1$_LB(GP<q<&e+}%UxbtzQj**1DeSMnmj*t455o(uAB$tL!#|JlW)6j+{3Q;ba)c1N0`8#rssN2lhGd~SlHU0grC&dST$Wc!H_}WDSa*u1z<R5MvwkWI-%uN`ct4<v(d5A&Bn8rdzlki#V2Mk;gpeC=BG7Hhh}kzi)t&Ppmqpv*oP5Y0>XZ3X2{agZJX)B%j=|)sLT$&vBmf%OJ#VHq(<6&GFAV-zowJb&{P~QruQ7p<If?_CnVY7Q9<>YOv%LtF(i3V+)pQ<V7FphOWtj=KbBHK|UD}r)Q|+;#jte;KfW}O)hB*9|4I$aG)}6Cko%f546kv2*iD+tSVb(BCIY(LHqb~-fnj3^0#dN+W7DW({=29;_4;WrpWwrxqKln3W94S5pB4a7pzONiHO4oF$-7QzcE2j5wrANd?q{Rv}p(OLsxUI`F-VvixUP``R>EQNRBYW6U64G540?AJG?-;+H5RcsagzwXokHz?Y7T;(Iosf{X$AbY$u|@&XtCg-uSm9o8PdBfFZ4-MSa0dbLW;i{h4glbRxMFjkS19L{ys3U7$C1ulKG;)=bO_%OSAq-e=Yu-anr!J1{g0O5xAq$u-6_hgSO=nc>Z|vWTqP_Gj{m$Wg(ozfs-pX{8PeC~q3tbgBTcUx?>K%zmzn{zSk@gO^)|+O(BxS@n8y+J6^0y-k-8-CdxuO`A{;yXEnx{s0J>Gm^_SYoWXwgqxhI-f<}8=q@CEm10hKD+Y`4>A-#FOu$o6}a^BW1XJ#n!AUbpE(k|=nST23z$H-Uu_lz;{#pMT&Z-iCJJNxdwWhABAmM~_M^UZJZHw>Kx2FrW|3QfDAq&vpPD$5nSPXi2AsM|ygVCtKJD!O=98u*&QbS@O8erriiVOM_P%2MvU_Rb3vGr&Gnd!IXByy(&_sYn*FO=X<DF6&iT<!kQSVgNmMZVpW`#)1Fkt;eci1e4KnMUHvBwOMIGBR<0VvY=(i*cgT-HwNc-7e{S9l=GKe}`(OaBmlHm3cldESM#D~Xyp0Sai-u#s*Ge*l99hH*3wt1ePkIJtX@9u5Nb3m6y#q9LB(krEA&aF2fc5p=xA#}ISI!oXbh!7#yap$8zy)WWy1Z#*0k2T1@HQEsThsq8G!SOq2uM~TDh5MYg_LP=cS+>3Fifc_%PGlO1@F`cEap%aN(LeUMfXKw(BL*=MubzsnJc3{1|A49`<c+fHxqSch?7rKDqe45ooFN{_25oC&$sRDa+w5oLf;iVttFDC5h+SN$!h=^fN(;}?Zy}fBJGq7)}Z@qehr*z*#^p|W(|@-u&z9e20~suhv{+6es+|QJsL$eHdTgF>^*`FE|T+}un__9o`}>Cu9*o*el^n&Rj_~n0Vd?1P@JF<KAaNb=R#^{S6<M!DhSn|-Rq&xp^J7ZqCj0n>OQHuij#CxMnM&Rn1XCWrR^c9K>!or1s4}eL~F^dNm&4uHu<@Y0BUNlVjCzRAnCV*XlpGB+eppYk95R~u*u8o=;)pV*qiZXb<wQRGD=tD#9289xr_s$8T;@OV+G!CgMAPVJS{UVU7>ib&Eh<hnqZX>T5llM#>=?&`3x6)D~@?)(yWswFwN8$?v7dC^|iFF!FCn2P(E}(CVcVdi$(F8(!v8cFDd6y#Vz3#LLnyu)}}k2_I9mboaP0M$k#U$6hfDD&6H~{zET3}iC$=c4VT$^DN1M^=Xqx1kDmpf;Ju)MUe!74*;x@F)ziU_dnqyDm`cypTmLULZw?TMf8eF#j%iOrCepds&ifPkDkIulB(iV+^HwLdF04FU)Dp&shw7<T6ksM}v#K1oeMjqt0M8xr&JucNv|;B@i-$jZQ1{t^B(MA4%!l>7=?#=XPvMdhPCEFi;yLqw5QG%QNz1(P$`fjF@Y1cqSi_iz&@>9!*5aTRsiwD6{sy&gu_a|r>6_9XqmN?Mebu0|sF$os7x$Uq9B-=#wpc+@Lo_h9jOc(}Njz>5@x;g~gkiR+e%Exk8$Ulvrj;|jZxJ!l5};$H{ieU%l+k-56Vl4g=}!D?iwT6FezdR{<&Ek8n&#!$z$|;6bc-3>lQ}0#7e&*+fQx;6iVgSyx6&{v^w$yx|GfA(NF^Io_nk$PCpUy{Ee!!N(~?N@k0NkHJGWt8HMzn(DHGMnf)uL3al@kvn>NpZbo(8~c^u=$^-$M{<z4oFg$O4ltgBZOB(!f81yKcfz-vo@+>o&~4J!BvYoH4i^y+{;Y)BoxaVL3-&5Yvi#6NAqPmE%bMzQ^dzd8GVu_9>m4(tih9oh{`FMHI-*BVJgWdF(agPH)0Z5smHHWC`6r?1gL-sJ8$cd~eF>6sg;AEOy8H`(VUJwL9BCQp$u*WzHk3>G<syTRbbyIG`|1(PF}V5iwK74X(P{X{?Iugcy}VXZB1zxX>UNe<1^k;zm1PK2gbzUkhWdlN8-6`gX%G|DNNDBmFCr8Q)R0HA`bt?c>~{{Pq{Iz&4cu65|KZtTf4g@dHpA60js@<lKc`w2_aB1fL+?u|jJ=DWSS@FVZeedpcJ7v(TnWYzSaGC9|YM$ku(6}A%sv>a$5zP!|gX_N(K`U%}9jtfy79u~<;O0PU67d334ADfmG^7IXuMvFX?$V)_n_IT8qj~vYN&#O3t`0`Gvv`};{6_5qi)X~$AiZ~1{pdO5sK}h<6i=3HX1o^qn`W<`_|8|J)#)ygty1ouExR$L$RP}2~HY(hqGW{grmfD)vMuTu8)2`uZSX5^>Qhl4{h-lXz5&oZ>_z?kY`B9>{>aT$^qH(`nuvkD;^p`=a^hguS_QSv?lSEi`FSj{yb&C`+1Pi|krxr>BMJ&er%BL=t5zNq(mXwq&&U^JfTsfx@G-AFGrF!m!_F|ixEoS6I{&eKGZgoM)4B#Yc4h`RXq<QCxOQ0i#wQwZ0R+*LbinJIS`W`K*Bt&Dw08zDX+cnifwZlE?{Q$O_bLJG9*~OZh(C+%M7lQ}C_DSkW{`Au;)k6dNDvE-5qt5N-5jX<khfbEP>p#Ds-<HXVIqi(}^YugbJ>U(&(Ht|4BsNeFVUW+nQw2p_j@efz1mg*!aGo--LS<eni&beZtx=667~)LZ3;{QD=a*_^AoHK$wMQC_ic_;NDHC~XM8|@kQ0Gq?Uwo=6fz3U-Z;D~aUdNf_R%wZ^Lp4KdJV@)PjHQU>3iHA)B{=l9F{7!YVVchCWexJgSixmRXwD`KST&T3ZArTU8%8$_6jsR2x~pu`F@AgCotA77|IkL&i3+|&GlBWe5}%>tlscgk*%dbvF3E`0If6c+AlX32c;6WZsz$mebx+-@hxdv?d=)idQ^arJg`Qt=*<BwNDiAu53bUPT+;f+DELNWSiL8yJg9$SRA{zpuJtK+2Wx2c3_6%hFb|B}2Qi3G8oY|tygzQe_Z*e1ne#pd;Z8J;;`22V}WisT0$OQ+Hk%e_=*y}s4!2@UR4W2<v;WdpIJEkGMY`Uf<at;K6Vl;&c7bg%bn%%z8p;bb)NNH%wfjzXHA|FmJ+++8NAwB#WaesPorf3hM&gh<ok<Ya)q>ImN3{@vQ=TrDD!K8|_#x-j%&pFD^qN^db<0Y0V!E<M7>nD+O$9TBgVk)e$U>T7j_>N%z%Qo9zI$;C5?5*jcyd9P+Eg*FEm8ezX|BGibL97J?f}KNobmi+HgJS9iXwQ>u$T-b7fwTxxFcV5t@p1ep!G7~3U~}a<8mt<_1*n0!bXM-J4cRc^1Ou3aa!sT^Wx0o@u)EkFpk9frA4WPNLX_u`nIr0!LL>~U*sBF(D8EgrNo&eY0zeu1*CD#+KWBQWhRXZ1NV6%^IMN-7A-v?;3$^_Nomo}toK&zU>98mtJ!8&HX@@D4F{48!Eeastk*wbd@s#2HbsS8_9eh>=s&e529_PI=U*gnTh0;-h?nhn@ur5;$VX_dY{vzD|k}xvt0x;Qp&xGFD6WxLK`q2HULaH#(o`n#rncR9NPJmq_NNEPDD(Gc}C`5#oOA;SN{UMBxa?Dyf1M<N6-O1^MQ>ya;RX@nM)4uk4FR9|tjAIol!TDA27<0OUrUnU!a!*vWc}g~<>T_UwMrsk8n?T-FuQ=#UNFZ&KHQbMXFdX|%3F}7$)VBb@D=0Y)0CYK0ETzA)jtCM$G?L!J1_@G<*C~gFL1#uj^OugP0#j&|$4Yv!i7glYfy=bm5GuVAh5ut2pvc2?1U^<nJ*I-;tng8oX?gv+bkdoi|KNz_#L^I~XR@7C0#w22^XOdF0T<X8F2ZZF;E#weTjakj`hwZ8IJ}JP*6LFcf!Zu?NC|aL%AIhp_q2L^@La{U-uTk$|J<L_`xBwl=I?Wsh(Un3cdDb8CTv9qjqMKCw)eQeA;<?g#-5Gkjb%qcC9lab#g9=>Ro~ib!T}(WFVw7yjPW4yu;9p1z|9~bpWSEo8mUc|fD9C!kTLa3l8O0o2ZP>v$Ld?(8hBy+unRhD3bY+z6EUHeo~vTuO{?@U7o%vTJC@vGWCczJQh*^5{&5PK)ZOEXV#9&C48trQD4I}2ZtO_hQ`pFR9nW_3HzailT6#Vt;kUw@FzMN0Tt_d68m%M%?V~Y6T2H8S>^y9j^nF|j7V0N&=Kj8P&NJfF?qwUlw4g={oub?o*hYL-2TXRT&|S^ne;;2VanhQ#AZ{l>1_(2s!6<3*3cbG8Bh;b?N+LG4B$6(Yd#^g9FtEDH(9Lt$;q=1jB~VB#j5ukc9epoEs+EjWsEo9zIarn{k$O%}s1t4un}Zc@zmWsbUOFV|aD3)~=LZ0CjpCms)6UHeIWz#feG-4pt7wOr$%uz=*FIL+$qH$^$fmJERmlG<MZZU%%dzO4)i#+}b`Hl>2<=}cHtQEr*?ni+1(5tkqQ21m8x<S#@C!+u_|BjSHuxU0rK>)9@PFp$#^VRd+aAhI2%<N1Mv$jvmh(Aud|1My%l&C#xP{~1sJ8wY--P`AuJIvTGl$@*&B;=2K!3(-aUL20B=E|jxnXXSHO1v;wU*V-q!eMTyds$ATDqW`rzP%=`gZ!~Na)fvzNAlR7O{^o4F6f|mgbSiC`?Q9(5kJMg^L!5O?}ggWuNK0#&5^pP<VjojGE*T5)O?bmIbqa3V<Ondsx2oSzFXRru_*|vH126YpwXkiFBHSeLGZxRvI+91dFLBO)k1-dzk=Fg}w15_X0tTWwNo1JULyI{7fqkHlsu`OyZXu8+sd`s&7I{J(d!2(R1>yRlor4x!NRmob+TT)tawzRT;ZTF2HP>to*ZpxR8`IZlW7w-ANT7ga|>-KARKyc<&`h1(6=aY%f2}_&NvPM@jzbP-v7w7Thg2XBcx!Hhnn<aikVXwkUdx8=kwW?M=kZ|4N_VVf9xyI1?De=VI6k^#%=c0vL|cJHoTU%z)tYI&tBMspDjx5?B7`-f}0iZ{quuv^Ne|8El9bFagsi1#_|U4r;;k-Ch5{@ickpMKowl>@*fK7?0K5NXwECL}>1y@AVC<#^3)L)Vi1%Fhn-$BS0EnUhLmn^K`S1J9M;*jw}c#K(>sVCXk(BqP-~MjRC?JqM6Ueem9TteEKqAO~I45tHb%7ZHe5=6o6$!rp&hVs>_n~dPX5CJY*(`Q(4CW-Uvsf3NR22Vum~Z0aaIaToS$gQk}@k)y$lNOKZWMgK1i$FLRvEOOqS+4ccSFD4W6(p;XSIG1J4&Ajf<E89@O$oQu&TnG_vZkF}%iJ;rr|M<-4vlc+KgQbv?BCE`0KqslZB`#a_xGM|4U;o$Z`C*A|hDwq{1mJHp}7rBAfL6L2M57$a3*}2x>N;awq+@lH+H#cu!dD*lDO)8Rdep#eAo5!ighk^utnRgoQ=-g!0jr({zzrhmB#fhJx0%#GNta|d_{Niy90=qoK{>D5|8x=dO??8`z9i9DA^A1mJLiASfza*IaeoDdGf2k1p**;JTYZC33_0h!v=M%sH4nk@`dnkmshdDSOB}rD9fi!72tch-RPoc#tauVDr|Nb2a_j0s0U(Cj1=&Mj+jaJC1*UO)lF<|@ut8D6%ZLyR0M@@<T1pH=DGan`z1FkXv6xSusrbZw$yORtkF3B5xpX6yu#UH=dn3hjj1FiQ%6ow#__QRw}@<6!Kqb(Q;3^4Tmj|3{s$oyEWvatBwNR9Cj4L~exK=1D?29Gr)bF^RL3y2NIl3+8=bNqF<q0qlz9I9!d(dW|FSVrxW2FGxS#Nuk{ub}dRqcH9sQtIoh3KR9thiaj$DBxju6EPpeuB@20b5KxrZvM&yLMdBlgspKZcn;gWjANRK0=-^D@yT-f2PkZ@#zUYNC?(M5`Z22KIM^Ibb!ei)Q-cu!^ZAN(GW}L4_wipu$@l(!*si!-ul)-GK;q|^$1^ikU_~unBWhIs{8dKkP(+bsU4FD8rSUn;69)qHACeNb5FG#>p%ufO<|=U0!X^wg1cId`xYj;c>Oam_E^hV=etJ(r)>gtvqGSfXjfy9z_zUD$d3{P6Q$%#7U3OgR65(mvp{a6rV-3QGnK{vFIavwDFEa!8VZh`lid+3mUdX194#Wm`9^z&?EYs#aG02kDPUb_skatzPJQC{+bHVrGU(AP861Nb#2U#Scbvn-^)Wmc6&wK4IhoaY;j~$A6u2xKfG32B4R^*uFNQP~WxTvoFrAN5=Xx<MJp)xkJ>Hz|-)Q&`23<g<?%b!+lW_mg4ajhLBUVog1YM?5ObJuWfuu2_2J3bM<V-^I5VUou}!vjpFK`4QKH~Z5eHEnHqX*6y!W6D<aW98Z^4_-)VR$d@jYryq6<*^PDAjlD>&_%#BlA{Mc4sw6&UCHz^v@;FyT5AX>{5wuzF&iGsqfZiY#Fia{dd!s<wgy%Q&AeDQ(Ef!83C_uJz2C*P;VrgRDJr5eYOGUw(({@+<q1?KUzV)S_w3LM9MwgD)i(jTv`IkO{Hxrw(V*<4PVS6>UN;zVt5j4lR7`CrW~KcW)@WXj-PZPGZ+%a^VfoC&b#y`Gc1hOOi}o=vL5XY+dtU;Y)FF@T8ce-~cO91QTtw@auk3!qPKR!tf?Sc+uR=cwzX2zuYNg2f^q)8l>bR3MP9(;no5KuJO{ECkZ}ejm2wecyjHewIsYwR6++vBY+=ik%B83tdOVXe)?eab4?T4)6`GTAWsAFj%HL1Xfy!Mgam19o)&XQu%jb6zv_pz0`jg3(zId3A;kAyAm12H0S-4M7Qc&RDURnT#Vw{&mh%Tx2#VraeVjeO<Bk_gX>-gG3=p&?epmL^&R<^t%8uqG?6UBbGV$wDhD<$)>`v7AjbIQW(e8bJq|88NDBwsBo;C^duRmX^@K*yu`e*(I4h!Hgnw_(p-C?XSm})tU7{*!42zJ}2d>baDy2Ch@(pxyeH8(d?b!6&m+Y_6ScKHBX)(m=w8&QDKq8Dp-Yvq=%QyJlx7@+54bcTVWkJl0JvI;LVmW4huNsw^Y5T9BKp=_M20Qru|*qtX*BVV$?GgHpACy<)<*&gWXR9O&*fklaU2bFc%O)xbHBN&RigWn4C(<f*XzB36d|J?jzQk>wNpbx)fqKmSyJ;intu1SW^KKO53KNQBo};<WZ6rz%f(@<>iqI{H6^|GfW81T;g_%^Jnqr3t&x(`i!wEg#MeO)rWbC!zeWQeX;lob<&2d0LXkaXgYpE6|X_3;`8lv{#F#W4C~vPY?ABO^f_GOJVEXcgb9n233Z?yK^pju7tVA<B|X6N8~;{uF4?NGkBk;Wp@KuO3DfosgP8Qlc5hHv8Z2y%k<EChJa5G47#>3jCaS{c@v@@AdPX|yuE^jw5`*Gr;&B0~IBGK0-TwDI+NrsbZ-GM}dtmEV39Nyd`p)LEnC^u=E99-cWXgI$wsg=}E`$FdpAij#Je$kH6;`bk&NV7|XO^0}8^(XXvZ046W$1PY<bj|UVe=BpRkI{<o88X`9~28fZYn{VNpyrrc96im0E83n%xLp(y%b8EbofvsA{|GOsFoHWu)_w%tO$S1>2p`JO&h+|g{=$^U^nI<s2<w4Yv-%@j&#+&#uobbBql+q)EZtug^w64B`8BahUJFL1RqnJlwYrbFoDNf)8K<ilLL9A<3rHiF0gg&4eTYANlwx$51qk*nbwtWA~8q=<XLrE4Q8<amu=q(y(cc5Uw!{pIp#R_{mtZ3@@QqbMqLW(*O3twUjrxis+Xi#y&N@@&$db_Jt-Iga`c!I9`i_y_I$!HC;`!7rX!laicaF#s)R|PH)D$!!H_<p=7bC9SUK`WGdEB(P*kr6?gqoqu#*G#LLZ&kU_q!8T0H%|t%fVsA+@lK3s0;#PXSR0Cu7GA?)@EL-seNEC4e)~RD2+vLMNKDngVpI{*T@&hFwbu)Prp7MTM7l<T36XgI7N35-J(+A!@o|da49_my8rRJu~`tL8U92;=T{2oU~$xHPQgte>lkC2uP#?6jroV>`xFcz&IFlrBDKNt^$PZin?xrFAbW7B~zwEj(Iro2i7#ozcj<Pt>4xuA5DM*K0<k8FksVf!S#X@u#v$vz_PT$%Yp>9m8EV<#Sl2D7lJ=)EfcM|o=s;;!RQ7}DOW@OsLLD>eE;oI?Fm}qt4=i+FQY4HHej@c9P&iv3k}Cm$H5qA@)_bmld4k%8VOA7Vo-9$3XFWz$vKN1357Zze{)jR$8J-QakTUa6cc8y`vwpN4=({4igKeT)jtUVUd0A~X@Q?+%Zqzv<+QCoW)hxmX<q}QQ<hhrD(E1#!>~etC$L4pYOJLIpfv>jdJ3ws8_(uiD%>5ID%xZRagx&vXZ8@85t+1yxC|J*0%zd6^G!VvzlT|T=In_v3Xs#IAd!~a2J*O~n4yOl^HA=jTdW@h7Ira4z!Ledb5`TP%A&0X9-@juOX<2rnq&t_qn>5^eC4pjX~YWw@=%}8iu_<=8D+y7BZ*HMgiH%Sq(Vth?upTz8G6vf64dfSDF~f`-eAfoNJ<2N>IkATan~!rF7o3IT<&5zK`=kl0$)4pDbFXS=gm3rN$>!gvR8&(Yz+?~V$edWKq&Z|7YO%S#}|5J^w#FT{F(miv4Yhh&Qb0!mv@(1sbK0!1oVV&u2MQ$X*DBAXLOabp57=20j6*M1?O3`O1jhI;<JQ?F(4ID?nRf!NSh2W$m<>S6*AWoC|cGzy8sRm?{p4FUENos#IF@NX4^qX0e_BQlZ6r$(D4u79!h)7v3`1;e9FHhu(Mo0VlDrkKP=9sjPwdq)~9B-Nml!J=Xc<YGUVgtXGAj6ylt976w4coJlNMh!m3_&(`Z=G1qDu1Xdubqy%GTw^47y=M!RaK%&f_fP`mhZhr~yl*1&MNcf+3PWU~>&IG|6Yem}N<K6wcm6iGTtnzvJNv#3gHi!YLGS53b#mV?wi*cju&FTHa<6d5vO1Cwc1_N0u(#jKZ1a)WJim6&--)j<5LNl~=&kf4M|uP@73#Ii7OaVg*ylK?IHREhSqSWg?RByP*q=s#=ZPqf5*P<&{`!)ee<dsK11beCWmDqZldxvP{Q15S((5#pIV*$6rL<>-AItcnzVFsHtMTa%9CB4^>d6qf4gF}IfB8O0q_y`hya!ELvL36K+3RHy|n5IB1xB7$-v@WN5AGM1d38I*!<r^<mQ7D49K0peFUWj;hOs*|LcZK<0p#Q84o#dlzi+MG4J4y;VNoD6Io*sI(e9R)@tQN!-upYYkRWM0G|I4tGk(1ScG^`P9U%Rm+5iVm%|VS7GOpkbB@wvKRwnF4!WZLE~aST2V2mjFC?Ecu6*Ci;$XLx1RT$Trw(r1viSmo8xd{PxhnM7LA2a_sn^*y=IAC}OFPrT)80S&BD<FrmH@-xP->4<BevD`Yw8VBMe}jzZ<CRexTn8>GtU-+s2`9A1L47%}*BHBOv|$U}crlviT=cF4;Jqdd3FeaYIP3wAWsjOyl>;BPduj~YA=oR_y{+!E|%wPva^*13gc`;>@wE4uOgGDAAQJtRwi6i9f>$SQ+xN;O9BB2+2#0_TH8{Y<b$KiqFGL&&D`EkZmM@i9eW*v^Z_WIfqf8P_r>a0GtYMQpVxX(yW0VlC5fAEN6>e6($`tIM$<u7gP1>7~6ccFT2}!lXfrCJDx32BjVv9eK$R8p`yJKDp@l5XRPex2A(v<uqZog6m0F)a0<~B7pexGu`<E+G4cA-`Lv9PzJOnG{trf+nyWqPN-;4e_$!#Pbb{s6Sr4YJOc`GvI+MJNMHSuss1{x-#mMkfYk$E@X?Ru$G4KqT||~Q?{qUkOh9@nwO#KjC%#y_&KC5rR3gS(oBN@b-%l=R514@9wxa8!GqKQ+OBfr)5$<gQSO!+rvRo{=FCPvL&Kom*tGVNDcqgaLF;VJ{QRrgdjk#@gx<^?CN5z02EXrHCChLQYj_iJKMHd)#SmxjSeR0cP^j(gn2>f@P$(68m2-*>2@JqoTTb@-K%r9e5p5w3Ci63>X5#pLKM@|@c14;h1E3;2*IjXM*$8@DVt6^f|3G`nA2$^2;-Z3nzbujk>TOK6AY^0}MMCZL#x$PZD&{sJUjOV&tkuWKL215x>Ajc1Sg(C3J8@QIuf^cJ;vv@m@`nPAq7}Xh8#k@8<%!TQ;{Rz`?Td^3)_*#GuAWpbOf8&xabm8)(UNtv>0qQ->at|TN@19->DQIR=vaFCPiSDG(7tW)%GnqQ^7i;>-*VurN{YOKtA;s#7a0WF9Jk&)yq7m_`m-W9XqQw`+&X=7$um%foM3HK66lXDmLdA+n2Ft=c>CJkqr~|)&PD(E1tLYZGX(K}YhXGA=UWcbO6+iejF6srp8yl#7v*4FW&g&`Q-nwzlgHDSLd22Gui1;d2yCWSr-o`Tu9J2&rBM>5bjmU(=3z64Qo1gnv4{!v{t!v?sOl?o_?X?w7oGsVw;2`ihH3Jq6xFDQeVvX9h6l|$GGaLo_B+?1=D%qMr#^0~#Zf7D@(ZY?BgdS9in8(@2%6nOj9IeY^07Wb}s!j4)R1ct5R4;fiSQXlG*86>;i8MKobo7Sj`~DFJO-?0;O9c%sN?+u%VBGo<GuQZr{UXjQ=u2B|RJmg12a^CLV^8tjtjB_1mbs%LS{h2V3pk%ROA8Pg4A>4$%U2ImK@6DkNAdxdeMOO0cRC!}+&94BH0y$JZ(n(%6oHP$z#}7D$YBgB#nQ!sU8<|s{UtmZc^G<I6x=zc%c0~0`@;Qj#J&Tm=(+UKZW1tunbq(T@F6ejG`v*D2^j8n7Q)-bxZl(A<}Ci|wX%j^{1V1HD^dWQ=ESuZ{djGUkeCj(0ew~4KS7xl1YeQV2dU<F6U=~LH4g&=*Y5;LQ-wzX6clGmIthoarOJ7uV!;6xO=p&zl9dIDSzucJimJUe6PCjF1VnkvZD$WKVR;=h6RZi0)&InuZf0^Kh*fv&sq1ysS0ig$L8;=iNYm|;43iw6Hq!g3#|5QZ+H~T1L5@Ea*hENgJp%DF9Spgbc=GX0nyf9c>zf|h@6Co@R)YF7;!ttb)dOgRIlrYo`EgjEK{WLqgYG4szDU$8vW~R4-^2e+V?Lf@7A2!<Pw4uyzgj1)HetyTo1tSjcOG-*hO;e1wcb`*4LW1KMRVh`g-Ux=Xu3LIOJTzf55V;g`{4>D-m7pvlgHZG0mwqsK<Y&JZj`s%-FBKCoq}>@JLmmK3;8d^B!YWrKD0!XNS7<dRa^3~i+zkj`H<K-AXq4XznCtLGrjLq6G4-J--CzK*WJ9{t$(+a6-90;fB3+<s^G0g4HFf0zpgD9ea;2$ca==iyBRVh8n%M7f=({@^uuh{GG%CQ3;v`b(F!l2NUH=s?N~OxKX@z2-2D1ADjOsuHlq{-K8h8Su!724@l}jn4*EvmI@rDQHSxJNu61W<eBL%-6rr|jOQ-u5^f)*H7gbZMk{F|v#sWVX5@S{cpGL8<p9G-Lu*u0}!>DVQcCBRJV@R_=7)SZe_b}!YNbW=5onP(n#$3|q1Flo<30An&=i?feR7Zqa#JtW+?{%J#5C;JV<DJk3?b+qN`g4(f4g~t^sB3bn@BbsA?K#55T~xBptU9d_UP`263WIx7!SG(O{>E7jSCCLw<~qEe?YZF<-m5!4*g5~+epa$d;QgM%{=RL6U@UfLIgG6ox1Qgx=G+&AkpN~pt}YOHI?dXD6sY~ETD?jQ$CQf-5ta&1kTAuJX<a@tNhwoGlizE*LcJFN04e}flmLwYvjES;rK!n0s1&q^1qG7U2fI(-DWim}y1wjDBkYz^)#pN}@_qaN>g)3|v(G47#@;s{I#it;-_=)7CijCEpVLH%LIn|Vf_R6{yt}UNKWE(i`QOXy-tN6GLf)w|&VG*awa@N2XUE91_c4t8F6Y9Q@L$Qb_4UMHEuyV;;zmy5_$2d3*&`myY6-Jt-^aXip#%+`<!sfDGd7Is(|O~;pW*^aQ#FL_!f#c{GRpZr->$RI)o1@j7=o+Y9~r*OIG;;xXUNl|Kh&O5YLp+>xm7|hML&R@l7K*9jc{~3yT<-~D_6=Ge@fS%8+*=wIAizR`QVfaq0f#FA@A$uhVML?zhvT_p!iy+dPn%Ae}t_4PeOiP<*6&7cdrcbH4+ebKe^1?C!c)zzW6rY2QJriZpoIyerRlNRwxuBpq#bJDkMtp!Ws*L@wag~%if!q{c)_T>pEz1ZXHv(xU<%^dcCa0E*veBY{X$KN{K`#BdmpUQC*EqUP^*X#=%+{h_qhZjx|`VQdS<T0FsHoid%^|4UBA0N=om<0idTg7K*4VWiFB%Nh|2E4Aa;U5aC2NWtEgPH&H@eT$C6<=JLajDy5YD6H1QGaRVxp!@`#0wuJ1&1>il7+X_{KNd<A);P_n4z%|kP=xrcV(D*SyMxm*Un3<Gi9~N7}lkCy{Eh3TJGlrcLwWCAGt)?@h{dk#~lramJp<I2V#v*#@aQ(UKi86=E*c+W}LO@S9m;!|el`7&S(O??M7|GapYM#R9>|6KTji@**Ls%GHop0AY#a2*OzuL@N_k(c6BaZXyx>10P<4U?$vZb<pE-e8AUB`($4~4h9vnw`3Ga{0dBq_88y$&Q4ONm(4AK?NX+$_S&zvW{SOL@|BBmYPYJxNp|oFk0$aG}4MEHF4%UVQMX$z;b=>m;1$F#lbb;KK;P<@k#9xDY3!0^S~7=fb^t(-D13R=^e*rEJ2fv#X7XnCcCeBI;)1t`=u0u*0v9aJgq)%UL4|2td4Ud_N=}rEIoDgK1Ji>Cr=T5&DK#o{TAy490()cj`+ZebdRRm4$dx5rxUJd@ZFXZggZ{L@)Q^DeR>coISG1thFh!Z)mcE{y=gnjgn+J-zco{{Ayp0eLM=pZ4S^dC3_c-psV%2y2%)%CA*;#!AgoPchfIMjT0)$W`M{7wTr~IfkJ7146&3Ip9*b(+Ld(tv-(s(xRh}qhZKCbfw6YF=wLoO)n-x-k)6fqT+~{;um#(|X4(Ol^h>b4QQ>oR55<PG)v8FPWd7~4R4IUi^084tccHy=B+%lnIC<iAxRcO&$bkOPkqk}){FA5YVAN{~%p}HMbUVcGnormLtmcj(^i8>9B)j>5GWdw5{YxpXMQk6y(QOTog0^+*wNTb|<{Gdvf?b*mkZ>-E)Du))0MD9!Z=ANr0d~LK+agV#m=#h?<rQj=4xk_D*cr6;hu!y^&pyIDSvO5}^qn-0Y`8pnjcte^$xS3hYZTVuWDy&_;VZ<(X+-qA@8kI_R_kTYksE4571O(OPM=`AJ_y<tI)9C_93TNSWfKM(9j}Ji;=QPNTsbpxFUK%0fx04vd!{}=$rb3wt>r?^sXx&bB=lPtN?uMHkXI>;X;OfLV|dTq0Q*gEk9)m;>UWTx%ixs8&?a@JAnvFTIT-oi9yXW|z>Y#6`c7x*GAAffA>Xesm*dGBUI80rAcgGs9X0%F0wU$>1**<hRFWar6Pdq?+wVlrj=r-58UvLwjiK3w-XwI_)iX#5#_(_AVF3N+?sNt4_5~m^g&VnWT`RyXpu%mvXjI@a6ij(-LE6Tmtvq>Q@fyQNl9~z~<oOy%E|QZ(hu_oqzf1)S1R~<Xq;KIqeRJTy?rH8u=oR<a=0SapludC4Kr=M-2v+MP-9?!VYLgW8D~gV8p+XgYn-eov3inYy!2(`QeB#e@u$QMYssMWv&M8Zl3_KQQ?!|^wJT4f9hPS>O4eb=u*D6*?6FDuZ*xkc6Ntuy>brQ(&fQ~_Bq&fb<p2Gv3S56jd#3n+lj(2!&T*SiG90jrQP?S>^rYvTP20X%qQDA6Ez=_F}ARAhh;#)p^m4Z7LNV&8Bf6z#589)%Ql}<I)0)!Dg0!=Ubmq+3wdwj?64$;-h3vH^3^C?2=$k|Ee$la@hLN*;26?LUMek7{n9y3JYw*{*ul;f{Qe=OBKj)s|jBZzxolT-=uXnK~LK_=sFRm@-+v;*3^a1#L1vxv~Fu=7#?;Wc7CG4t}K$Qy0qgJKYQGZze)TolB2WIK02p?nOuS2AoVXjE}2IHh2A;lF1C+O^x6GLp8Y`5MBr*!v*rgmAzJoi(zaLsW<FGS8Tbi*G_y(rZj^s`9PfNUgImTjlOrlr8_qg{H??g&|r^D_-B1BM|l1QDt3q*)eNWB~+Ql*2=l}NEog!Z98<G{#k_3z^@5aCyCk3aT8Pe1A&Lrq5cH}c5ArDI#X!1EWlY2Xr-Fdt4f+x!x!S>aRkrtOp_n~+-Ji~lk-s_geSztozbJcxMNX)(koF2OtZA6DFkR)_~9`Gfzb}GaI4Yxd;t$k>JR)Q^?hGXzLNBBqEn<WNKu_Xu(^AeIEt@}-Z@`54*r@n^d6o~d@a#n*$Ql|+1mU#Lu$RP^K<zS2KR&(r{#3qVD?bgo?t)%8%ICkL~OffgT7(nm?(hdZA@3?K!yZFW{hhg%2hm7agYt%V*|}I&ZyEKn@R5)yG)y)COO&O@&%>NMPi0XTIjH|asGB|+J%;9Dq2RCRRD$1I`L98>swq6f)c-xf%)O|@p6j|O%AxJ{76B3Zj=i8uS4}Ep)VKKYD>H@Q2TZm2h>3%CWbfw9Zq6~9)n+oD5TD4p`5D8o(-L6?Dc!S2B`;2Oyd1>i;!C4R6BYzO`o)UDTeG3a19DVSq6yP2>NIH*Y4$Q<bX}!W108}oRxUc0Mkt>6qt>fTwo+u-EcC=?P-}My1hEF<uqTQE)!Vb#*8tei@TWg*f?=gOdWkdnBu1`AjtrXt{>1XhnxIwf;EFGzXiz)u<-|m`|qQI_LT2;lLASN@r1yObowGT;kor|F*e2XBbjs>CD%%JR3Op5?*Zr*BEvQl>fxO2KRioa7tYa8lw*mmibfD8$|>7QN)Ad?>R9JDo0gVT9IDBhr2Ylr$0-a3vUytADbkyJUV#!<r-hCu+yvg3le2vpx+Q|^B`2o^x^WPDSz(p}BLN;`*aaIR(~!@9gQ=ibLrp(s1ebV<-7EAq{Td_T_Yy(0q4@~P1zm<=Bgj|)Ca*~+f=!X7Yz%Q%Fa+uAK7DI{D)xj(CPL;iBFHr8Vevd9ASu_i%=*q}t`2ZF^;c5X{SXz_i%;v4wytjE;g;N!nHH6ITH=0*k*kKi(+*w5N>K}6Dq`sUBjxn`=vFESuf*9cW#<iim-Gj0_L|XSh=puptc|l0#)d>^Vi@L=vR~r=PUp-c?O)}_$0nZwn+ZtHN4iEGujJ47MPfe9KcF-d8R%d>ZvT#=H2uR1@(op_ru4n(966kViR|wEUJJB`DCi*KLwej$+AqLZiYl>r<ZUn#quN&W7W)8J3RpR+%wMx>BE=YA7SJ5kiidS9_?3-*1bm9jiCr+;RJ7`FAzoc)BjUMgGJhb_EqHP*J+!n6@aJxYHHt`XR6|!pX*aQOH@2d*bh2(})hsl#3CvO0Rz~jKvOBZT?-%Bw$}{{SkVr#=?#mx#8*9W%*n2fG*YcXjv}vIiIppHBz6=v`?X_YSnshSl5C=1D+{pYID7Jo*{#=b+Gp3Ew0$cy-J2h?4Thk^cWYcDfN#Qtae>Bp}Tq)a>gz732(y|y$yb1|wd-;F^E&c>}kpHx%^&1=F*OV_iiMzl3QAd!cffMiYrI0@QjZ34(F~xB-=65W*X@avAcC$^C75mWde)U-@F1p88)T>J7KCxehpR}<E66yv74YV|*iTVD~M~Q12{Y0NXG!3Q<RS$OEYfrz`C~nJ76dfqS!OmLnysp;(Uz+Xxnt^Z)DQ1^Lw-%Qb0Jb5W`1!z@Bt^jUV~}3=!KqtHndgMqk65i46Ra?_(AwJmO2wOvLf<h~6?La)#04apS@3Em%_@}BXx;A~DyFva#`pXg32{ki7t|?fqd9?v%@*Z0x@xKD>B}eZhS8=hM|JwisC3us<nD`}{ypX|{WyrG(bBP4>*d8L#e9%j3QSRVuri(;-h-(1k&9a*sp*c=XPPb(y_xfrt*NC8PEoorhfjWwrZ0P2ph9vA<jj)6x35LdTl7tvW$x1AHvlrnv)<ZfRrk~=${Tk|I0eDzPyQqN1LJmKBn{w<cO7j2P>f(FR4j6XzjaKZMU1nDvLe(xJa=F>%4Ir7>8~TbkD-)eTp!4yi1R!9QcZ}ncChL5u&$>?i!mdgQwR6hX-;vN%M!|I5eHa+b<e#sdb-ciAJ5deA|ygbpE2#!{uMz>y{irFOBCNQ63$NZk~jv<UO!{$U9_#r)tFVOnA3TjLXw&G<A?N-M@WyYS8`m>k~?<4dioHe0je6JQ)hiUKq8*GjH-y)^Rh2)M5XLxQU-3MU$}NnzDx+QarIrHp0+(NHOVHo%hjf_Tq!9Fib?W0D!?5VwU#Y}KPnL()>0bhSw(5*;?V!T@j`f0=SG<RzDHqE#VPN4Q7Jz-m0bIclqxYWsaY_PiYzz>Dvg-%kQY@yh)7OgMaiqykep?y@H3W^t4eW)Z^vz701YZ!!AR#(X~s>*rh!ZIt{N0<+Y13vXp&84UVWf6+vFv1oR6FD-&7{Z3_;)Fte^$OttQGa!wqnQlc$%GHF=2K&>PAJ5h$UdkVjX*4h(n(kD-*TWY`BfncK30#{$zh1jGHBu!2XyukIhM3bDwiKs=K5EZ?z<2Wn~|^v4?&gZ<%*{_~EWQL1gC!kIxHZd1e6uP_7!Pewq6-gFxItSmpA1oE2mO?rpwY#_v&ms*D)laRe?{MDwsPT!<;Er~Vv^c%1|K#{-tvP+mXj0P%)*TvBY&zlTw&=r^AJAvkgV^Lh>%e0=@_?R;E08O;BfkLuF@?KB0Wqp8N3cM&bI?{@nQOC&yG-zYJLw_jdX?BYv`~vzeQ@{oNl0RYfh!A{m`#KJK+AsB5j6;cOlWFBtH9e;Vj+5Cz0TrI|`Z1+{xz2bz$wTwjQ#S+%jY_nay}e9!{j>@h`-b|VDldO2DWhZ?I`d8SY-<HPVseHrup0Cohmw|}p`l-`7E_q=Jq3S%K`BqGUm(H`RM_GeT&<~y+x%NR9S?*!_JwKmvo^-T{IX&wqoIK1`K|uQ5|}*=KMnI68h}b=*&b*o?<S=*^+PoXbqrZ0%Pd8b_<>PrhXi(+5$IRiBuh`x!Xeefe7WOMZq8a+^Viv7%BzW|$s{zY8)IRHCIe_HxR`!(jiGLWBj}cCh;5h2H4OJ$`_E7tHXIXl29R~N+_c+H1c-%u`OklR^JHv|`J}40MsulY@`_2xqGIF2tv4ll6|Zmm-cRgH_CfPy2jERtbBH+*MyL(xl}nnP%7>R_*`qr^tLAWC`%I(h$%m~}g>KAn&+6!#qh9yyZfV<jZd8VzEd!GVcH79L3u&O5W(*H8YxbL-*(du5zozIu1NoHhqVn|OPqv+{``~?0jNdZ*@qAeA`E&%{w{pum3-7*NIi$`UBV<`e2++PQfchl_j{+0$c}~eQ6q5;5#7nSpFcbUAXGcY_D)2x^X8@%VzF(7=Y}%iV<K`{^At0{cen>HdEX?I)juoy+iOTkmJPw;D^<^`yhBP0S%1oZ=pXswY5TJsg(0llr^8<*!AK3%fX4h=W%(ls_0!TJ-WEA)CH>ko!LH;_^!Khl^8Kp+b73Q**j4hJpMJ;rL>4*=t4q?>i-Rcq!>QH@y=g%Bf@Tl)PLp-L!Xy~+=Jzh<?0<NFYG;x(WF%ApD*U9w|>->^#vlB!HKtz1>16n4nHAld1h^P%{d*(~y+^ud7UGmFM9!!!4y)W1orESmJ16u9>YA1c30(+5FjjWpU9s#WEB~o_xrk#=BI}uUlknFE0iUM54xjX|k15^WcvZN)ud*s;Pw7(@>Mo394%cLTV2lnv5p9m=<W(EBUE4h*@;b=UdfDblF07X$Apr{cz3mh9VCa#z%oemBPMTA*Akc0;hC<{*n3Su5Of;`EKxvIi#5(>CkEDP(Z^jTPv@iG`P#;crE0eg4q_A=`7NP{tl+hpt3Tvk5oiqFzSNT*+GycRC$Pmq*iMqI!kVcpB&U?1*#-&9?%&iQdEE+{gb!+F6%eG>XOzB=7avyl2;EF;6Ob339a3VA4#nT%|tvgt=Sl2twm3Ub1JE<%U!_46lTghX>WuEzcPAl9`!G^TtW5_?D#05+BimTPIv;aIr+{kof*zWOLE$T%)U9?5yD<&VZA&R{`JDuOeNB|<WyD2k#e3=k?P>f>gx;Esi<)5(x{kME8G?(Y(nBQYV7lul++JHja@2Yg0J)kM@OsWC#%_KFPek0as(JU+KT&42^;V~Xidy&D9R=u@KF4~R4!`4e(V4{?5#uoFrtpQ!>&K%#=O@FU<<fMW!*`T!t6Wy8r#AS8hVE*486WDgs7i|?PV0FI81eW*eIH=s^{;<4Or<9V^AZ)7+;PIE%{`60Lf1((e<0EWT=Lj{TgU?2uUQ2!%Wu$Uk#6g+^%1dFM|(UEof1{pL!<5QUwN{g}78aV_RT%d5u4pp!aJO0=D3h+!gle%pRNSdX6wLTaErXn^*6osJy8B7q^jG%j*750p@sg2X&x7VK$ezmYl2)m=5c6O9Lr<5JPQc0z>veIuj+j?y}Wxs8gAKl}$(WTE=A(j4f%J~`?weGUp+G-{Ir_pU~=wGd+aY7g&oZhzIow}V6N{>!WD`%bXJ2s^aUBaIIvAS)4pR_Ae(0V`oXs7hIRmzuk{=>$=%FFa|B~VOMm~dr}X3zgfhn7;&#=rZaOW1AS!i=cHp`9+BzKmYwtl!eD{Qi$F-(#iKQl8fKcf>4&wN9sP<BT!3w_h@B;gs!^`mFP(YhYY`PM2<*+O{;dgtVo<_1Ka+R@=U}bhrJKzQ3dr#^+4?cD|Gj+r8z#&kM&p?UrxdVXf3!@3!6lUf)sKkfr>HIyeGuIju&O=VDPJN>u7$+1(_1qAiVbY?jDru)=TN_EpR<diUGVCdhcLV>cLM!};Q?-7n7fFkaOuf3y-xj~2$4Nh>vf-p^xgLywiU;RCkKY|nH!Uv*t}j|yYOA7@V#F5~RK;<s35jFaMN%^MlZdy~;*k^$X;rMWbkX;v!J<9Hk+H(kn%J`wy^^Vw*!dBlW7Wo()ql_rspNIIj#H#Lh9lx=o|tZ{l}udjJpY&luZ7Ad9HCGCQI&2*A2LT+vwQxz1Cnj3u3S2|iXy_C=L-KgtN6;vykNyV!?8w{Ke3jUXl%&}`wLt9E1TWbd$D=5KB<1-qSN38fDyj?r6ZK?I&{&DehIV7{P%yJ+9T>XK3F79J-n*Uk;xpBs4_2>F@fp9u3zilnp*Yrv?8pUWW?denYgx_2#oc3o=`rVb~Z1}Rm8f~Q3y)B*IUa6E`UsgG3gcimqYwQsfTh8d#Yu8Dc^5bk6tv{WxrL2_w?^-+ll#ptWB$77SYvQ<y6g@37y0?9(BodEcE}-K;?@R{iRw~HcJXIvp!{C01ICk!;Bv{J7ush+r7aC-IE}u(~+k~<D3P$!!oK`uEyRIrW`L1<glX-W8!3P_4bWFEHat_E*ouR#uK|<2a2%t0**O#?&TH(*g9@l}e2IU3k1+@mK*w^Ktx*sOM;DQXd3&9@|_uTlK|FYj#`>R$C(j4~1bHdbB&ZS!KJSLvMm;qDOGO`DUZ=BMBI3CkG2n3oQ1d=l{1W}mXD^GUosop1bASWmP3(DTx8P;}j(ofP99maI{o#L?&o4hccYDzcj&%c=4*`TW2%gMxRsW7l?Xq5%e2R<W7#xdpyrGwoLhGleMgX{TxbhJAF0@A<RO}CM2)e@RlSAW*#NR*~g8yf^8Jwz}U7c4oPb~`RKi39@Ft*GfrD2nGkNd*H7ER7;$0rH_&l%$mg5H@s(YY3b)HU!cQzu}`UXplC9>WD`rAJ*4{<MG8vp5(%WF5JaNsBvo;EW(6%BSc9)GztSAK=rvWhiS4*^HmmidKMyRqqV+na9ZbSqqR!mdyD=8oQ#Rf6B?H&q+w9yia-+~cS9n|oj4#j(&%;nSkmLCwdFz$!fBy|FPjT_Sn;wdmC9rZH)D|Pq9}TYiK9EXb-^SwX;q}ll~oo%K-IMF6}ni~6~b5-3v;51B%$)x60XHr&50yfn)k&mTACX>uy^3@FmK4i;d{tE7~g}C<(?6`+)$_k=%4%h3Ua9?5e9CP$pmz<Kp2<;q*cxWNM*r>bU08Yn&8j`gC-<V=rX|s60Q)1_=+l%i2ZEhb8a7wpbror(5>!`7`!evWovGhoz*UfNuL@&F-~bQ_CC|-UsFu+C|-{RmPd3!qP8%6%!OboCR)GGSS%nAsDU7rq}wz&xO4YieO-shJh1z`WgE}N<C!=aw`wD0GhUAi86tqYfiuD;cQdgMa}iJV*h4I{ByN+RWmDUDyM`O)Fioh+u1rd|uB^IT>u{K$V{WhmWqck8hU+SrI#?7aTpbiBT%yTcR2m!w?~nc<WW>0u!AuRd<4y$tU@S-_J@C}@dYT79y(64meBW)6>cb=wQ5;i56wOqzu!b?_80&DDbv><BP{F-CR4SO9)vBxG>X=;fQusomV69omz+qL`(ed%PJh+g%@L!ylH4z5J#YJUlxS!9bS=V`Bu0bwQ=uIGvaW!Bpz9vow<xT3-XyrGxQo`DS&2=PvYi00)nusaR@?cSjJy;vc)v9Z4Mo>nK2v>9w!O{=`zGiWMZ7SC+eX~-vGxUoQfiEJkh6t0}&GfM*+^UJOnp<UEp!AC|m)TlKHC#Vg8TQ*;E=)nj<YNBhW9c=rzsf&3zUk?d-k1+&xgWk+6HA4~uQ}1kr-{6c_dG0VLhP*BXkCGos-sew8df$)H_7)I`)WdtM;afIWjAM8t3Wh|ncN1q265B1ymz^RTN7b3b(bS;s5IkSs$kj2r-bizcC%y(`Qv@gk@9|j`Y)}7kV0~!)M9+U`m00wef6{~x9@sL>wayo4GtWv#ukf&HHoreFl&%5g^)hT$Bn4}vwJ*MQd?5zb8XK;;qYEb{g&l(JNYFd`lZ8JyS^!%v!K6UAHGsMXtGNBFdF70k`c#0n8bM)-^yo~5=kK;o$S(bvMHUtKPo%P6=OQC#5|!fw$UMRI+##}QLt(Pk1nllt=<-`w#gjae!2ro<$gN&*mUluZ8oF!d@I;Tx(<oB%aaM11UJc{Hk)Z=KOk_l`!*SkqeeGvC`w`q6s}BJmR+u7ng;{YSC&;5x2$<IY1|L#XM7$Y99384!D+!R@Xj4Y8a@Z}gpB6XGEiWa8m8k>Yh=>kth`Rep)!%uv5A9W8OS(;G4esu$T0bnCX%_EX*e)2E-t2fJ#esx%7O|{R%MU!2MkJXYnlvak(QCYXK%u#WLcJFqYGDr_liuL>o%@U4l%XrYM%<^el$JNZ1A3=i=n!jO2GmI2^SbFOrWr^fH6p{h(emg?Y%v>Mx}deQxk<GHyH0^dZg$ZD1>1z=ueijGyKu}+DtdH^(LYr*&3+B(QSK-KP}v|MV980cp`%00R+by8WzNY&?x1+vmx;84Dgb$r}ihSCr;D!p>#~sB<o~8hiRH9C`^YjUQDp}#dz>2)vX|;_o?sAv<i`FkXo?1;^nV8DBZ$$XH(ymyEXF%x2--GFYs>M*j=!?A}Z<9s!xOfNGPWJfueaX&C*)P-H=s5gsjlTMRSpd-^3L0L{NeaHlXt7!&tp(bLsP|t9?gzO~YmEm(r{azMb;&F0?h6&mQ~pSA#cITC7l>v0q>Ft;##TZ{B5g{ILW|K=1VTY>96+MnpSndt0gX2zQrgTOsuD*_Xp6Tdn<1r$_vRq*lT{CALaxjZ7OxiU=ov^jRUSut{mHq*7Ga8ypl9K0zhoyB0GY5B%DmOTxcGMoRhXq+TUEWf>(Xc>V?!TdKUxrd_0W;R|n)5de4f0DJI2Bx0#W$&<B7Hg(4#B23b{glKTOqnroch`kZl<U?F6Sq)kVFM~AKT!Ru|oU&4Pu?c#x2X4rK5xUPP-+bNI^MB#vVr~b6xg2R~P1A9;4H?yx(J?X$i%U%+mnOeWMmC7Ljs7Fv$Ou9Ow+n$Q_-;r(JEOuBOrYg)>~Ys)wX3yD^r4HfH0ER++08~9PLn1U>jQ6KDKbeO{NZ+QrrC@*6jPB4;&yoBU1(?=I2*l9mXUc-WS{`yV??1e4>gEeiy_g(h(wu2D3ozJaHxZG+=eU*tQx4)*V!$a0RRB>0MkGK92^qJB=T@H77CIiPb5EdVoB5r&?MA2A&^2q1fh&0%s^s50SpLW0096172yfvRLuIoJ@|pPO>V6D!7!Tw?qBcZk$YF=fOfqwv9T*GAWHCTBPCi>N|79J63jgsp&8RglXACbA+HRt3t!psUda*%wnY-!!KBt%`Bf}*F0D3vOlKNBNWJ&aEJ+tG1$E&npigMu=~L)20dimABEW6-jc?!oYRm$@-33~H^YApg{UfN%oA*AiEzlI!(w8iSTRs3BYiQHG09X9@p__nI^>5Zr1rwr|Kdak2D|{etAk)^^(U@P^)18j7x+6SQ1(>1ic3{LT)a=v9K3X1;x-|nuq#llLQ;RmKpw@&Qtl8g2mXJ=+HTzk;otU?8yVN9E6(7b=p26zD(&iDiBjjn=yp-!Ns(6`)^u=(6Z@gN7Cvr&Pv4JVQ45L89#L$oirLU9%dlBN%%Eb0!7GmsPQ~<f_&RcoHDCv`QP-dk^)+ZLqCvSsnm61s~7_0VXrRB;L?ur0KXPmL)?R-<!%s?*3Utd&C7zY?17h{7FAE35Ejv6@!<~H;=IJLEb0$2HAeUIzTwf~}nh8#~k`{Ad!<*JA(RY|UqR5t$!{agWHC4OQNY-03$u!t!sHc*>iOOFLY$4I1Ipx3cTCd(*1X&1}RJp8!X6geM#l~{1^?whtjEG}#zjjHA%Y-hp5(c~ET9;1gVI1ETVk!U4i;)Ay001-MpaW&NHu)HnQ-c1aBKe{l$0v&ws>-~LnN>U~1S(XF|;oe6=ILDSzDaO5UtxGSW4If3`VL<(-D!dpjeW}>PRe@tvl`DF$qK?1P6{R~Xp)OJ`8bu)|K{Bu!s8D@i%sjwiuG4(3=i3NJ7*<{O*;;4agA2^80eME*c9P6dAnL9vH*Uu(XAVT8JmV1Bpi#8k$|x=5R?zfsn`!>q+F6FnMsuHBcEpIWEpxg(ThoIljJWvr@CWpIUK1z*7#CSSj6->7CqUKp!b(*G6eUsp3)Mxs9f9b<azor`wdX7D^HE%}3?Pop$AStcbGa}cm-9r<Y5A=P9~Zg&LzJf-Q|rYlA*4)8(cFd&*W}2WNZf1rNPL@kD3n+rgLmX6Ic<|BHE%he-jWBTAWqo)>M`0S)h!G26UQ#@jqDTLjPt<gqCh!b>X6)3b8cO}HS`#WZ?Mm_11jxX{vTcmnKXeb4lF`+w`g31Iy6`UxV8%6Lw1W^YE@Ng9YW-4<UUB0ALC&ftiI$7_AYjge4(!Ob09z>QUQx#6^q3@7P0^UBQ%?0ba4y-szN{x5inOq?FgE43_ADlg`0rQz|gtpH-QCZb(YO-J)mL>5PP|xezaT|XU|w%3UuH>_iuy1kVJUky^)Aai;uVjC}AWXVWm^X&S0N(m1DV?69uB><R0SeIe}-yxAJK`1$r*#;%$DWQ|l?#K`I4HobGzeu+uVa9=(0<cZexH*9_xlzmsnF*>Mt-`1F?r`RIp1LcUu#1o0KpjXr#L;NgKO@U3BHs2J4Ik?w$i_pYDx%KY5X+uPWjA;LciFE4`2K^FQ=eIQ&GHdt-zt*K<*puy-qjoR)p;$o26p_9_oD6@gLn@!;@{<*g)O!JYP@pgTSyi9)0#<8ycw9&=xJWh1L(~3ZJ;<46}uk&1)a{~PHk(2a+GReH~$y~6wF#H+osMXzy?HPzy+afH)7*CS^YMCP$9%CyPCSvza!bfjZI6?3uW#da*M=}spoW%1eAcF6x2`0vE1+|NP!_x2Hez_>!uw^d1WECD%l)Gntx0e@3aM`wVRl~mu!(=<Gf;ClMy8>Z6x6fAWNa54#T;GUR?;UnCc<2%ylEI3keR2p)Si;Ej%eB`9_d5%~LI(`jsvo;y!X<_0TT-ez`@hTyu|b3!(fK#xhz^@XDmf#1*wsv*@;n#YQ~=yUDzZAZ{=}I}7Jb_%kzpCpD{PM4Sst0y*WV7XRvtUlb#v%a5oN5-s?-_dlUjQe1t?KiVPnHAAYACW_!-xl36GJlE1f6viXGwQ_+gi?-XR<e^<+SXuAnQkAOK%4k=`8W{X=3fl&rM4lTVa-NMeK{ry3#nHYXnM3r;h3sPsH#fP3LVy(1)I;lAN1X=FSC*J*=-Vmfnb0Dt>&s9gnjBKhTwSvT*Y@a8@Q&+R1M_p~MYC4WQ&QTbcUNie+xVc4?<{g`I}^HV5z4=8-FVE2G7@Nnsob#ztDFzhSxQ8;ulAi&;q-!IG6#W9I~)5^~P5OwFSd}${;>tLRYb&Ta3TLF=?wWp!oIk~SCs|11lFk>H_B)3BbukZni!Q*dAKBnWBm<Wd^Zoi^aSr-^U>3}xWVFb%ZNCq$ht1Uj2YO!Y^Ie{kr6$Th8g*}vLamcr_*2?gxu_hEKjv7*uxSRh7NR8WP9;dsi>c=$nM3QQ{az>AN23@{Gsw5sroWdmV*N*Ib#gda{iflFabJdm)L7x^%^d>o}HEOGnU@gSw<=yiNU&q(3R?z-bN@|^vl_ySmHb$PbehcMkZJuhmM1)9Gk0o&@VQ?CAQV(kqKOz~rq4t^1p^78yv&9uiX6oArx(7%$QtBUzPYLAg`Pv)8<#$Pk5U&gjop9gw>Wq0_=G-Y_G>=v>S9L3<%66#euT4`}f5Q2UDYuyz_fKkjA^x*6qfW4>w(fw)4-EEnBUXPiJq7a7bAsF}Jf4mp%!p823;ISw*(Ys~eKN%S$$;~K3OInoB2q4Lf`9$ke~6r|xAI;se?~+h?4)JClj}Li->_jZPbcuaHo)TCYBvcebPW?2oUJ3*pu{F2D>~~5Dcg4ym`bx>C~1U8DR4dk9e3yY^*b{Jmc?H=!xR7e0Lxmq?*>pfr^-rr%2EZwkN$4RU@j-&;Cj>fKcG!QTM1-rPiE3zJlkSF7Tf;OXf@DFjYf?u;&t92a)Rp9;ATDv0Dl5`^~^nG^F@HOn8$gWQtQ^mDOa7}MJjpiEQL6Aps?a9f`6StDi>8J=HneyA$ECG3cjqfj>dRpr&@=4b<=#Xyo8UM!ArY|I3%zw<&}~TsQb_+gLp5oM!*yCxW4i>kUB)TsK0`(ZmK<!Iy^bn5}mBl^uQfKi(}SnA(2DNZyA-}8g08FuXpJ8qI@XRk&pRd*hJ3(_0bF22VA5^#ZaUdKOBbM^h~?@_AJ?g396VC2__60PCR9A@1}aGm`1^7N2zF$CnSoMA<*#9Z(yrJXpJh^G{}4dfLZK|3(Ff5AJ$NR#)Na&$ZlVZDa3N1^<usAIN5lSqR&8xWgBJwzEBkm4N0KMz|EaPs-iqRi+k_kn*2N5Erh2JVu(l7nwvYbQRES)Ev1&6KOo+s=XIGn&MCsWF|8t)^Jp69&B}bBKp!2=4i(UvrBwv(<;V8samgMLcHsf{taGncwV)Ke$^I!^<y?lzQW`k^Tpf~_1%N@$bo?XxAO<|850Dy5#72v5t8#~AD=wrj8-TAS6hqBUOb9(q0kXH3HRS?fA6mjeY+5p4>rrzMJNk#mFer}Cw6F%>ijji|h1IGI)jSb)SY(6oS_$aYJyb#_;F6RPVmhBT3%sf+Z!C8!l$1_21Z}gf;URgSLV}td4{(9>cH;L$QEnL-PX>9<x5B=)3BN+#d!)Hcw%py&250BC!$RrpA}jp&F2q$jT?{~yRS-(tseo=>1%In3oNk$Lzy0%3fVh$c#mCpg0=mvCw>Rn8+=WByHsa%Ba;hXMNCy(o17iDCjU!F$krP5$=f3Yo=xIck)6T^((~P^vlsug+d}9cY^dp6h270g5X-k^emK8k_7y(w)lzZnwlfh`OsyfsKSqP$JuU&ft%QfS)fk-D+Z6JSsh#p_;K}M?~jS_~j4dfc=sd_lX6^0}ZhWYhwkG7tV=7?#4c|zED5a38;7{-F_0@zR)I$|=PkRWe>dtxr6T899#N@JAl4kIByz&nMyjPt*ef8$l{__W@%dRl9VZ=v?&l(2X-Q>hGLt<Dg{>_q0>gsE($KKykS2YoE>p#W2DVvvi?n3R-NC!0BIK^Vmz8GQ5`HV}Wl_+I5=bH5rX=$I$zC|BeqR*STviJP!d5vTA>71_=3r6oP;B&|>hKzf7Kutmy=h2E<?=wKjGqLewB1-Jxl$L+uzvw_euh}sA@_k)$VhGN_`r`cG16%G(IZVLH`j0*HIvGIT#KN+u<2u0jApidj*yhPrcl)9~=OBp#P{Ws?>5eXE1e!$`*YUsb+Hx%>^0)a3aB?rvg@o_a*@u+76qcEHY^V4H66;DYM(QZc~R%Me5a>x-I-+6EaNJs*%FqXB1-F@8RwgFIqfw+a2b_fWt{P5Z=(tVom|NKVr;_=dXc5Hs)fgq#Q&223Bg?Xa!K8PZqWr`)DKhXZWfkL-tpO#zHs2Q#ojMceAG>SyGl42ZEEA+&?Hl#e3@?E`Q5MSyLIFipP`Ke>`G?a+av%fuOh9dS^wPVSocEGF^&|>Jua`OrSe+9Yyj%J6Q<+2%f|9aL_X(`30&dg5*hpL8c&dS6ZT&V2z^yvfQSpY;-HIQ6;oze|Be&J%OpKnq(X)F>OGx^$bTHQRZ&B<I_I_+5Ot_g5vP2<ofKX?YD1kz!vP4pjIDFW(Rv+T}dBy1e9(HWo}BE}!?I<1f59c~-h-bLTFxf3`%cP`ceu<K<(QZ{1Vfl8T`mrF(~^FT_b7fH}Ec;Mb<!q<u=guQJak}5651|b;Z7d-u&1ndFDIgpwlR^YLz*8)&kmSBgtQyo0eBROl`I;6}j6U<rAKdIJ)ob?q`xz?-<-dkd-6(|Jl>cnZ+%06P~g&77wwrDWo?7OnJ2=$@dPuNA8Day9O3==^i5y6-eJSPJ!&k?WlNT_Om&N~#Y-it(+kjYU-x-KhxQOF99$!<=4f${tpD2f4Z_(5t=As_>c#wawii4awWEDKqsds%^MH<}K0yVM1;iz8*a^1X%U86OJGVKvxJQ);LV(s&3E?3jX84ETH#bk%}*$f}Ky2%X6?*rk@4;9Y&I#ycLUci|pX4le>a{x7v5*x9sY4nzBW@fc4Up;<*wBd=29?FS_HPawW;3NdCpmTz$6qi2y5C;t!}q<D7cxzhajqI@<!3UTmeGU21zcKPV3W3C@f#_$(vj*T`*Z8qUliw9liD`J))4V>jWLHpfNa{w5;uNBq<^hTeGsUrt62-m6zD<5AP<U-``Uig59`>6$?2Yl+b#n=yANiCM45J(B;I6xkg9thJENZ-9@RQ2t_PDV{DKpYk{2g_weo?7b958@fqUZ<2>87uVl&yEk`^zXx{CPQ9gApGoDi2B+KntG3OP1_m-28z`|bFM1w)}l>n1-kP+B#_ws^J?SD+<Hq$a*<F05Fzgl;!PoE_`fpg7v3Rx)&#0I>?7#P<kIs+5+=Y`@J5aN`wXwIboj~6uycOcf|6F(hB7h-N7)-oY6`@>Y2BV=tL4=qi2N2xR}F(+hamy&!ew#RWMkuFwU4FQ!OK&Zj*2)PP4W22qZ$w%zY>aC2_VQotN1<^V`Z|t#4ch*@UP5avj%agW{Ek7;_gGFvIs>k(T99H9#o_Q7tL=>!9}TD=6t&JFE5EEgHQEjkQRxdEgwx}^ju*?LJuQwg6wc@F5>vQU4*%f;h*nP^S)6zYo#gKZI!z_>P_c7o6br^u}m6PcRTCi%49XHZtuN%Pzofpz(NC=eA<1^(xwMO0+yyR(&j&*ex5p2x}?J=mf<rZklC|b^bBVtXkwD9mP;Rwj}qT@>^EeHY7m0o<6eBqcStxFy({6;1%&()k|IRFbgHwQ`9_B`?Ks%8x%www2MVr16Nxy3?6#&ufV?eyJLuGfUCiPrY_VH%e+*0`I4Is!sdYy;pT<4d<XmzZD~rtIK13t!B|<pM7cQL9>yP*|u{*a2ZuBH7oh0$FLr0^LsLyxB0;3Ch_5*sAe8tzmI?FBq+M3wN`oQ*y=#;;4eKp10v&F*Q!8=<(S9AE>fTw^xouXEdVE`Dl@!wo|ZQT<@;lNcLNpQLT#kkNK+MzUsAU>p)8?ePGk<vUA<QR%Uj`GJuH@aETMyzN{iUhi9G0eIOPA!XY1+?>35tdvUfNc6+I*+Peb+&ORXD?Zj1KXo9w^nJ?lQUa1@cM)6tPP?zBX3cukfSE#oB?XCrzIw*__3w2W@p$Tc-x$V`KyW*yp}^MUBk;~RpFs@R(vZ#+_HjO_zum2EywhQN+(~&au_1!F?vHwoF}Z*&EcxQ2CgZ*RaPrg>}?nHilE{T^pI5VbHeX@sM`y8pGv1ZGNQ}60EqRKk@3d~(ShHY^{w`*c4fE?kwFl*fJKKek_f|mcrV#f{&>lpGWW0;WWY1^8E((AD+YrBd+Kqm+!s$GfQYI<FXB-~-J05K(4$m)e@aLX{xv1{U$`LRGo$41YfwPO@T_AC33--nIwIHfGFT-kN9%nm{dd9YwDPx^L<GH;g#nEzc{4+n4~<eirf)px0`zBE2ujX&EI8pf50AAE%_eJe++w=JY|0vz>19*(u$w>JFiN%y$Y*<|EUQ2d$&vdFW$Z49gZDQZY_e&FcLsyefxu2d6^YOB%F~Cg3d^`xm56ob^<wQQZ8Q^`_fc^`<8rjdQF(Xw6CUJ3$-}ffPh)jUI32*-^y|lxY6?ovp=;~d{Yhz@ap<wRb^&Ct9&31keqAaKbF|y2ykiY$e+1y*{f)1QmTp$F3U&RxCc82AI?-N6X7_5?sh>3ziMO2vegatum_|f&)9N*u1~dVo-+KBGiiL=JzZU>K46kHrq=S~5bIfWw<<MPBK27Prx~EzDd25PnU|LA*3H9^V5`HkV6$3;g&1@_&b9C3!hg$z?jfN4Z<WOz%OADtGd!|GEs7SZ1j0mU`l}pV(_S2*tWr+J}kjPmWxBuRTg!=#a@6RU%L9p%ZNfxz@?7}LvnLkjLve*JBJvnJWwuOz4)Ua=Ygwi$#|Mk~Q!%N2i>Rlq|m%4EL@0H*_s~a!oAu677$--jzf1ZL#R8CW7o2oh{BJebVq1BzMpuNnxN!iw<HIrmBLU!@F$=SX3NE*L^jzRZc)^XLZsctm;&0|7C6JzsS5;~aNF^tfPXohwHTKFjJJBzGE<*^=w0r9K($!?m+HZ<m215G=ZzdzZ}y_bTH3us!9@D0s9Z6YIO{xQG4?sU-*3o-ey_V#Baga}L<sei&NY^V==zBL^$%}CvUxxWZbb&V1UsHgbO$Y+G_1qh?s7>iL3C(VcWjucovCRmRpu;_b)F&7dX=q9idy{&$FJO#w0YSb#M-alvIx;B6e?84%85mc=OyVR}!x-9r#muT<Zo0Fc+P#4%`Ws>l2>vFHSicCWQHXdIW^UahvQ^KKu&#<1&KdY6Z*<HGu2}c~Q$~}4K0CSe^TO+1mn+RT_*yJQIy=qv3t~sYPpL8Ny(ZTDZDGXeAKzeEq3$>usvy(S_#ndUMMPvDZXujqJz!Y%#e7yW8gZJ{Wp$Gv?ccnBweX^V`jDx1S1cNV$!LlP8#9ob;nI$kQGvVf#A^A5s1~Y~HBckKs`7A29nbdFVWeYapj?~!0BYo>DqUL~#1asI}`waIb<gKINqLtuXl(KHfL>?Z@FYm<ioRhZhXR)z2v+{)lCgM&FrxO|3xize%Gc6c9NW|M{55+Sh4P2nrlKMqK3OUr}HQ(y~2pM=GMW@qMGkw`k7|53~?U{AxmI{oQ!H}|+@Qn8UOhe|`$PGH9@-=W{a^vNUGB!Wj0`?~Jz75F92!BAE7G%-`)AHjH`edG@=4Mc+g+{dfhK)Eur((X2Kdot(`HchUb*Ix++?Ayav2cJ|*%P|M4>H!>Lr_Vfq<RZBd6A$Te<jV#hnkrsdSz2boH^)E+9AF}EV1hP>rfw)%vRlbP!yDRtSspHr9m2%#8eC&XpV9@4x)}W^_qCY2X+cJfwu#@^w1inB`fkgMDOT%m(}S1{c*KF(gaS8!_+7V;2c_REFfLy7!9to0KwX)*ySBUAD#EuHoyt);6ltX4x0_Q0L7c<GYWsU8DvCg)yED1<l3R~Y$IedX7l`>PF`wb65XFLhLofvM<4}{{;GUgxnpm#5|93jsjBn;xHd#?w;m@k>R!tvjI|AsbN{J1?(yN`Ufy=fJ@m0|8JxFN80}Ol8%3IyJgLtCY!E4|0JE=x*-*(Tc;HD1Zc*#^^34`avYBPiTWYQ$jA<*{`5SEgO6uxtn%yH47*|q4GD@N{eB=8|P#`@q7^%<GOUJ)F3E53FqGU~&2WrTQ`W^~rQDPkbNsl9WrgSSS$$~XP-%pq|Kv{CF-;Jb*g5e57G(z<&Fh?%H%7+#<ic#=f*n1j2cc17(`fAc(5#i<F(}U*!eA^0ceZ9U>88m&maL;3TP<y*WZMrqmADx3k9hgQ%Zn5&HPzk{p8a*<NN@POBj7+z<I|i(ln5EV^+L`f@DiB@UpE}u$laR52G)`d^TgtkXS&&FWHl?_vjuv2qYa}Y|v8z8&W})?^U3YSjaRezn>Ng*UfeJV~%`y^I<UO#yH6~S|2dks1|C!i<joUPU{FZa<hhB1eok~I4vRx%tLK56L?6W}!=h3EEcGnQ#*Axqr6RcIuciZR7d|wkR=Gax0uMuUx9W9e538MdcZU4du^Myno9KT4^nY`LQe)a;)YizF@!#{QZOx*^Ke26vFUe&SuqgZnVg|*+21Nv7o9b{UwOfa^YrFrwR62bl%Gq&A9IMUXLw^b|=q8w9|>ek_5@{>Ko=TLPxUuWHk8D`x%8I*?UA5;#`reFm@MUM>l3q`d59G0wldTfrB8ApOmoqW~9e4T!Dny<e<vP8eLo{1#c+F|@PvzPwBa|m5!^*7dsEA>t~uPL?8|H~?;&MSI{q+ST6J$s<E#O8ftx_Kn25}Ur>sKiFh$2#%A?%xy}zW#Fc^c!VM%R7#OdpXZU89P#rf29<Mf4y$;e>LA-eC=DDO|G~D5W??7P^sLPiBw>LokUdmAr%gFCnW_coLB63O9ZUfLZ8x=++_uc{}dc1ql#?_`Yy0QlA$M_Gq-EudXFKK7zC|iIeY8zis)KA{<_Vk?>9Fap}IciQf58`{WCQ|*3+0w+;q*DOwoj$M$K+{<<A=L=sD}1cTYpIKt7)E8n80k%-ujhp~^uROhaT>XVop!_R|Zv0(IjStNN)m`7fHj?*SExh)*cv8ir;~?Vu<Exv~)m0s~$!=n+j`GvOe>Gwe6D8E?uu%KjUWl7Ea*B|m<mf(eN1aa{?@gy@qU;1aq90|FWwWDKgF9j&NN0WExJQev$IK<kT+qC$9$Tl+^_t6Y<j7OYoOAJ1{$e(M)CqhZMsY3^{>)czbwAvEW}k1nM$H%Zw4F9?6vDjAX$F^tM1Cr6+yWa65064|-0=6toxfA0g{eBfFG1KJad0^pG2fITwVxa|`EHWR)@Mu!+{tByznV%_pBC7?vX@YtN4+F$6Ndt+=HVD9B`Tb8!?Yj=I)?&SJ#?43R`(A!9kT|{yPgB)*W!&+4POqBn_3yIwr6_evyt6%v2!q>7ukWzE?<#E1vC9s>lE0=QUiH+l8#VAAJ+}J>nE*-0_1$Z*T<KMwUb1T;~Ik3&F#QYS9N*a<j4n&=c%Vin|>|2>zPz0L=4JsY77=LT6Ctj5C;5H0{CS7RBp!&pi4X6hnZFmsUm(0py^3GauGj$`y2+<`P7#gLW;<fNsc^@n~!dZ>FqUJoRPPUo(6iWiKXuAI_*m2o=JQjA=0gy(g=d(blxPs2M59ae~eI#HVmU`B+v?kiy^{7M&a)I(I-g?!MTHVh^IJW}(aOZ_esPJHu4~e%Y$;JSIlg1rPj?cjSXFyDx9EY9y&m3jomR)Lkf2B;ssMVX0NY1-T&=9&)ECT3$D{f$g;anMv+eRw@QILm<e@O2L!>!IVKCLznoc&U<jnyCW-=_vYjHB5C0df42`sE!xc$HqDj=+{bx8uso3bQ0-gPYN?UAMuFDBGKDeueEr_SOOEQoo+rHo^qc9V`hWE$UB^XJvV9eD5W(SJ&q3SYg0v0N<<<aAX^vGoev;#HWx;f#KmW(Ke|wD`om;gZMw272$(F{9v#?rv2E&`YM|y&C3WlX994kJ0Fl#QKv}x<E>4-wMHXfI&8aSiF>!-Ru_1*!z8Auv;X^EUSGI^YfsLL{ht83g4pL`O`ACZEslMMxNmb#`F3RE?|qnO%wJP)NGQlU=oYH-%`l=CCrGlu<7gQ8=C2J_;Q2ZYqT7XDV~A(L9y0$^1}M-{;AMah24U4d0DX)hsBoTYsbYUYnZm&vhn@JKV%>p)+#wKtOwtJv&3vEb^8zFXTX0|!C(6M{UaAw>ziFI>!+^7|?pY4lVfDOzq_3uNLUmJu-Zn<0|5=E7cz#i@2(^h`0yGQuy-5sbHSo@?0F~82ygqt>ZZXrK-bMcjSIiMN&5&>_My;7xT&JTxaIXk0oIuWg<pXTLvNRst`PI|2ezEhBmu|nt&2zs(AMaP#g>880{kmgm=WlW_x>AI=|B*@qO98JliMLO#M6b&OML~NNB9mQg66S=4PpX@*0gxgrI!cm>l$XZs1XIvjbQhZm=VF%d=s@c-<y(mX(kn3w4?_Tq-Ia(x3gZi^KCEWis2soq%hU$;ZA`pbE7kqDspXIDpL|&;?>*^(&k%~_-T@-W;+=@-OEAh)S=~6c!g~>|0ZGOvK0-4}^!1*q5QG9>qNz4rx>^X==$4eHL?vJeBfj)`{KX|eB`-YWL<ZZkL<Mop`O*fkm|QKK2eA8FFcbQRt)W&P=0~Wp!N}^cP|k3;IKjzgwqdUDjIdZ+BtI~^6L+7WSKup`q7hPpSau+4TD~o$KkG=O8u;;c$Wh-_^d{zn`DtBER|Ns?A<1Ix3Ea_Zt)766*Evfbu5f}6d2MQpTcxISd*S}xv|Vk-4vcSB8OtPJ22^>ioc`CSR4$d*27h>M?$*7j!8}o>Tm3ppI4(x)AHHBfkkIE~M(^CI>ijR1ygAX1tC~l|-}M3kF&n~7gbxo=j#%bQo&RxZV^!Qp$X4Z7RNA-(ecppe@>+!noK*v^uf3qMZO-WLPjh@{krL^DY3m=B&R3qIci_oW%oFM@ND5d&VoCKvV_ZOV+Xa8VVp;(fHXWiYCK-ro<#xr*N*b5&{gcClH85N^VNp@#HKGx83eashWE8#{jTOppd4u(68VYB$cmvA^A}CVYuoW|;ItF0~<y#8d;#vAO@y`W+_}uat!OG2b$@v45apcUZaR3GxTXp34RIyL)pDJNkpmxnF@M>J$#X*5)mzCAXrPUyh+!%MBh=aTfea%{Q2B8x-(E8&19Sh0xfKBSgM1|${n*_-bX3P$OsTgc>-Pj4Xum{8p;>fxl#6}$bP>Fh7{)6QFd58i|SZ2q;7mkLK+`DeQt_n3<Dnk*P6;(U~-N$@9K?WI6x-S_3bi;Cdsq>8e>Bk^*zV~obJ|?Cp`CLLMbu>Ow?~jpTxOIKfN?)ZsaG*AaQ*01O)WhDfK9WJFhdBP0{7qFJoT~Z(AC|=>HX~5oRxwV&d0fWrVOCGECD!jDl?wiIP{B#&x$WL+#8Y<4q5MJFB-KSm#<U>DD!Nd}NNl)_e!p=*?ZEf+)UzBc&yi+R3=geza>e@{Q$_@~NIt^L<LxB50LVSc8)`ndcnr&^cn=BLYY%-?50{h!$G>m9EwPK}E2lVY2VML|ZRXintw_SwH}#6FxvIxjvVxnz@=hgze5yzRVay$l6m0|u^RU=Z3F&B;*KI77?jTh>PBz4DX?90Sw|hasX8((@up9L+`ATl`)hNYg8W8Lp75Zx*JU-90pF*3E!m$(+y4<nSP|z*6ZW6N#B9Yt$&!GsK>&Fu5nF~oQrKK>S>foPUbJ95!BA`vue99+6C}iyQ8GjHaKYtIA0oX#yb#yU8)8dN1&%Kc`<Sgj--Vi)2hQL2AXpV#BvW5ZB*Qob>BgKp!@|xs~q+wDNx4BTuQvt}ArM4Bv0&BOA-VW-mRAK_oq}~SV6oK`;+-iFWjlX<fq$}+C%|`G^4JW~E2fHht%`<{$Y7S9kI~2diI5p?)j1c%i^wwa*Lp`DLA1!_5ofkv8tQyx+PYPK2S8m?JS)$qd=VQc?2M<j?Z_sm$UoZKG=^B~cP$MlyWM41Yc%my+Ai%;O@D(nERBs7d0=sQMjV@lA^8rxo5UvrrgNcMAI|qzEGK6{xm<)s5!`7hj3L4HEu8p8%$8Hk-th>IcTK7gq`*Sur9yTfYN@OT@m`%nkI%$cZ{-4fccOnn69M1QsX-A6jzl`~wm&}~qP-JkZ1bpl5{2glpA1Au-_WHug9+ksf0&+i_<zt;v5E`#DXPmaFnF=@{ELL@X_qfK5rm-uQ!fM?ZR=&Zzw=FNp`Ukcf3MDQ<L;+_@9KA6z196j{Iq!US^djU{r#MZb3rifqT*hTHfttbhN>Q_}So66gU)8Pzfr(B<4fq;iz>*ltFo%my4EEIKo^7uLpZ<J=aDrt~`1U)LXo?pL%<vPipp|?Ya9VCC+?FZ=hSK?>5@xeracGSuRzv@?>?$IeBrr9zDb%^j+oZ|Nlc%{|<q54M>n%sLJ@(72479Arzj${$)e-MncL@uD^Kid~&Qd7=jzPd=!ivIwv-BlV)Hy8{44Q<P>HT^BuOVVJM-BON1}=Hb4(ds1OROkC=Y}CAlg<Y;UlFrFfkZ0!4nWV%9Q7xOf31P=BZ0CPDpifU;~pa=Lf*|GuhK8j!1$bF<z|9{#wyhkG;$pC%9dvHxBxvC*bg5FIT}ENb(gl?xlMkr6(}Kkcq9g}Y98_vg-IMs9iDi}fg`ORAbDqAsEAUb$o5pdze7p+y6pZjk<HMu@*?sdN4oQ(mxCP@KQT@wOV)%du`d3Sq|)>@!dhFui*S+%ozZ(vihEXdY$D9FiYN*W;X09?RN+fK;FwA*$0+PtII&*<C8AiC!M?ubuZ7jN7-TtyqV%mEr5+c4p#RE?k`K4x4b=DYg$40gvZj!~<<u1{Fe89$s_$W9<tevJSZxT3RC6Rr&wO=jS77Rdn)=^J>oO<39X5wX@j0J8a2&`}6@19j!PpH^Nn-10Kq}p?F1y9h)a_DV&iIXlvgCCfj)VOT+;$D5SBn5&qT#6wEGhwoR>ggRVy7LN1bdwTw5H3Vu|CAmeAPR8bYbu4{br@Hm{r1eGmNljB#BsO%}qjim_8N{r3*(rAGN^f)N^M*;!)|Yfq0~*h_G$z`^W6xN8qmYXUBoS#?2Iv-cS)5!9ytxD1?dJdaD|QMilVg`Y7T#e!tP1X0m8%9)xKNFxAf5JY9lGIzGsUtM<+wS$h^ffG}Ei+rcVXf$7qxyuDC56(CanD<pu@gnt^FsYTk(Srhs@Dg2n?Gez>U!%SZBL?nGIcnjF$$JtJ}e9@3b{j#*2?lt`<&jFoIIm$WM2B|$&1RKYP7Q>nlyyI`S)Zz7d@5VLlUm%h=)30BTY%Wc(O8a)|#3A-bZi4LIq}{!3Lb7{CHfL7mGL2;@;Yeegk3i&U9B*JE8>*r)4u!*d)xW8c1Tk|OlS5u-)?6x3iO-xgylxHs;2w}cDGndfnfL3Nz%ep1el5k@h6=W57a$>-+-xPfT~PPdyU|h^vIiN^*Bx#9y90x0;Op>TR@JNi07z8>Bug7I3luIurPv>T>0tk5ovtl??~AlV3SVFntc?TXfQCKumwQJ8aw=6*$L1w}$j)!~DZ$WkHNRY<*FmZV@YHH-x<9L9)jJw+xuXZodVDq>?V^hza04Y68N}k52XP~Bc`U9@%yqxvLp;Z&;NU32wqrx+BXH_H?5>uW&E0g}Uc%sMeC}CVU0C=$!&3<{Y7`!y61g<ykkUX*u^9L`>++p1RN`_v(Df`0a0K?=`#pm%cmqcZRkQ*=eIHPR0iFA$7aBax?Hj2C>c0iA60Scxl#f7{ix@DYxj<EE1XxAz2!)I=W7FP}Foa)_i9|0ML)ht0DJU?ZBUoxmf%FZN%2{VL8`0{_^o7f5TI}t%=G~JnwbQ7%4)F0Fsi_>e+2HjdN4#1UBE#9ZP6t}32^2ZgZnH>F?9Q*?zD?gcPh|$*JsF{6Vw(JL+gA+w1D)6v5HvJG&I(_%`!l$}Y>?3*yDSvZedO{K<g)}<NnA0}|Fnk@Ng0O3gNzfi0LvH54hJS$c!fo|C#VVZL28OFJwUS{p~2U*9{;bB^@L3;gZQDeo;n;^Ypd7;m=u1q!lIV&47a03y3dnVXqLb3-kZNwll^$n0WvbVNGrD7fS|mk=H31q)q|`cjxmp;rIQ=0tUvFlp`4G~7Kt-=S3d@J6q~B{$*6V3kWXyb)SX~6m866+d&BxjAfH6Rf+*!U80j52vq41ImADAott;2FlFjJi*&%7Zt-sRx>R>-@Z-9i<5(g16)YD;t3V!^;10{MrPKB7A(hri60|f2yMHMqUKK?^9lbb5k?whsEPWw)w@e>pQdm?`XK&Us2<833b2}Vwc?BI)l==?T*Q~Hfs{fXwjQCssO8EA=3pfi{g375$_X-3a)p*bT_L`xjdfM}Nuri5UQ;zGB3{54rTs{O}IG`D{uQT_5-Wo`rei8IdIY+K39q=~xlFeCf~(FwMxtoqMDi3G|UNTtY5Eje($$pEB1dTBkWD|evflR*j_A=+Sh5Az^gAxIA&|M|+iuDjU8Xeh+;<K>cOP9Ru5zFL6DUt`>MD*6H_>KbM2Y~(ihgcA`hZ8tAIA|(#LlQb`MYVVYVHv?6L;V~!kjrWnuPyh-|>}i!kDzJ1+XjsmAB!S#QBodl5X;q~k8vI|*fp?i#4Wo@Bz&?}#?T7!0W^^7<L!#jbdn}`|Dx2U7afkE<#sT+!aCxvNVY%wt0hUX)VS}iFp4RLrr1d!N#sdE<gc-<?pR8hSXw!iP5s0)Ghw_aR3G@i%)m~AM-ZqV*H^n&nekHun={R3+^`+C7V<#6HoS_#~>O&09k7vmA(he>H3)8r3Wfvy6i;St{E1Im@Et=+QCaF#_(vSrGYD({o5giqvnRdTB*xuqqAa3Fjt``+uGmKNRyGR6~rT<_ucblz}q4H(wF)x9;#7$!-i4@i`F@<e=l@}!q`PyqJ+h%Bfu9$!_k-JOv|6v@St)Km^QTyD1H&~a#+tT-=i=G2*M5m=*bqqyFH1`!DX`<>|K=N0mDzC9H0|dds!AXchvN%1bWcZZ$A4hmMBZWi9XKm6Hk&?JZ3gDVRL8nbk5o~Zp7^Eit=v#V1QO8lKFs}L^R-`@7B!+R(4GqsXhJ9|7uqScUaai25XK7}6^!1F<TurC4NO%l!<%=$^jLb}eheT~&&78+j(3M6KAi+yyVx$V3*t#bzKS%gh$)pgu_*?(pg81#3M~$<ryv%^Rs|myu-}WbHleb8M^(5zg3%hJO><Z}X*Q;v{2)Wp1m+)~Y$SyMdVZjYd)OZNzY;OeKY_;~2D!6E2K<4%qbO-ANk2Ou5#WrXOQZmAAdo++7Ng_F-k+rNzcSjm_hypsGB&CsGcdua4h|0aE63o6ogRAP$F0Tetlm#@V&bcRV+-Xj3jf3|Zsx&;%94D_nuWYY{rtW$VxO2KU6%cS(ZprIS)P#X(9P`NI1KTA-Z;*TNLI+THP}t5*tVIh!>+_~uII+@}gG=O*pAE9IrhG`GMCNe|$zh|~?%whGbNt+Squl^gLpbRnosA^G$Mo8*MP#F-s5K1>)D2(5e(E4&`(fm%1O(XGOFqtA6r;i!eJ=&LVKj`grBNk6b*1Azp!ninp9DZ{3i8s<U0dyb|D?IQgW7kxZ#00&s!X>8M-;#7F$~}kF>X~dfIKAHwQ0iu!tsx*`^q}F?hAr3S(XD|h@nbORm`y^0j_dmr^4Tc1Y?0fyCAp#^22#uVl`1tP6p%RiFMFP!>6=futS62MObyde@bg53bybwh)4sT8&iZ)&f<-L+bu&8y6L+)pg_C}{J%Nn$f>Z9HGS3C+JhEIt0<V%Cc_`o9dCX)h7Uo%iXGV@SOnL&e=5wuW!gu`3h^Kwgb)t~i54txkRf}SQCa6Bpo`)#pyE|U^9~KgLKq&vVPW~8)_=n|pYw&_^TWmH1S?wZ0p}YT7BOArVuNfxkHf$UA{8jV-tAB72g+tV#fE@Vn#WF)UN92R#;v+Y5}_V!{I!e7wWTF9(Pwi9W<<$Z-)2>jDVe54&l14$7v+R>0n1FAF;<xIj;rD2!PV~#_et-N+k;ALI7>32?Y<{3{D)_De`DW<e9hTBBSABh_WE0RsO9!GtUxPAD8I)89xMz@2a5hH;8!F3G^xzq{1?e+z%%09!Gr`SE-^Ge@@aFuAWGR8_}_yJ;9{2KH({H9n5?jF+UayklZ*vp_FYUonWDi0!rVx}wMy;G6p&XP*&^e)!y@!B^xrjh%maNI8}3ItrN7Y&s9aoGTw0$5G_H`NCfBwd;Qb<d5!V>~jYg64bcpIga0DEnhi$Wb{XwAvq~W0Di>fm+yh@s)KXhlSCNQv6oXz6FyL%vVXqGr*AM$vWJ_!aZmVq4uB8%=62|am-G_@R+^)p$+R|>g3zL5!lC6#hD>2ayzUpkoI-hJ+0_`M^GUgyc)=<@f#!-D*T_Uz?|kj3QY6zK9e<2#CgcAYjZZP*{yE&OaWBq#`<S2(%0;5P%y87JDILDG8py(b{x65ViPWFm2$5iRR7zK6p=3sf4Q@7}WDL*CfA{CrzC+05Z_9$?I}IglVLjc$1>2G4<rjvF$%NK(i}%5CkFr_r7;Rv)F5&aPGC2H;7G14pQ}P<hNKF%l;cS=#%L&^aBvgOusu4m8@qOeMwH=_W2Tu~JI?2sfm3z#|RfV!#u>c_G$LaRrHdSVR-BY<>(ysT8=*Qa+q4ToA_wAPWS#H#3CASia@BYWu>BoOg1B#uilA$w$Q;pvzFc>zINy&b#E}%P2?KS6&xEFndh2(rVVDLDYggDB@2tbu`D!wOh_TzU3OpVd<R!oL;1-ZVM#+h=I@_egmRgH-_D<dhE3y40F6zAx|=B3>J{<M6~G*Vpr<82)^9Pwqy<NvG_qO0)k*Y79z-oBFi%f-Ubne0KgSLttr&^8XvMXo#X&+f(2ZmJ0x=Jqe5!R-PmkY*#d58+Vbv;1rYz{xcuflrvNL6{&+Dm%NZX=i3kqyzjjfr3%>{w`Nl{)d4cm(L>MX$Np786_er{`F4J!Hd@Z&cJn9`nuxon*0v@8L;FW@*DY)p;BN_tWwM>;Jr@U44Tq9AqaioG^n-M{ING1Z{39;>lyQX@v0{Qf?IfeHXzo0efRomydFl&<w1Zw4@8u3d)5dFj+Fj*iRtmz}aFh&ejk}`$P9ONTYS-5N*?w>T!BeK*&mEe|);?>I`Hi_j98@VOn5B9>$Q}G6_G(?u9JuaqR8^wi*vPC3up+4WLvlN}~DY3ore&4o|MgxcG7ZKP+3<CQK1aiQq|Fs~sK|)l<c*4HIK*J342_kxwNo~VJF$a{~6S(BkDeK++DJ_PsneOj0{62c{5aisn!f)Z`l(<pd-0)uN9EdMv-?|04Am!~-m@+gT{C@<H-p~~QFESzYhOf8dmGDqqfpdOFTxuBq|D1$<k5erJm{Al3M2tkC`oY`I!h7n!g`<9#OK4CAOT<$%Y#;^(4L9eJx~AZdrG)y8IK6$-<e|IZ&^oML3PS*NmfeZ>v=BQSL{<f{6XE(Ef|49vj5>5E7RV4r(|&X%G*8AwF3ue<Q<fFeu@xi^h+{FU_&Q!rNAdUzO>XKkS6I#}&G=>1cgZRN@h8`@lh7eMI)ptV+Yo6vrzUL*o%#&k^_iS)2XP_OcV*8?(1Vr+L4YHl5#)Pv{y~KHww#&LYl+0*@Rdit)?z5;ai{o!X{=jQ-6P<PmkwHsnSE_gImw++$u&RiA)1TN+@j|F?8k2y*Xmc2Jl<$)rC59$hpN<pA!=U%Pd(otRhrr2M@6#`xU^Z(Un<19m<rX!B3`62k+ea32?1IGs@Ka~_dH-lOJQ^~ZLO?DA7Lo54`_LD^l=ktxO$}FMU=S&dY&3R++|RmbL^yFRAggf81Au7Go>TUn<59Ph+RH`?EBra^A$8&p#+p3!pOyqV;X1L_GTPXb=VJ4QwV`a`3)3^+$lI1QoC@wXK+EC2{(%_z1I#qnq`{#LlQv^|G<k@0l63i)<^X<y<^=ae*>|F6cd(j?PI#c+V^^?uHCX?leP5i$FR&dR=+4{q88|i$s<jdo0Re`c-R|5mUha7f#?^na2WIv*5x7P6oZiZsV*Ww2#FMQ;qh`v_?eg>Uy*uN`s!g+zl@wq{7yU9)H3FhV~l#a@W218u18MK{8zA1(zK3JgtlfEepLP`!@UwaH)&JJLmup5(_|U%w_Z=8ytT0jE>Bp}Nm|jZ@B!EA%L`WG&_a>W)+1(Bt~@)l)3%_5n83G;?t09DG66#m-xseL4YVD6*R;ylWh^5*?A#&sy5t~5x7g6YzDb8XfY8~ms4P(qDeWP~C#Ho>a{6Z~y^eMr@^o-_c`<Kvb8xAUGx7rmazO8)a`Z9HB=~P0#_SopKv6ip#emN5==Kv`E#>uRb8M?koZ{olltj+O4B0b>OmWZP0oa*oenpxx!Yc%kZ>lJzY#KP+LJd39r9QdaT|=N34k!BanVgL%6dL$_AnaoDoKNg<v<;cE5pucK>8P>iG!%)I62byT4FK~{FmMP*3`XSXdm=f&Q%@L;N6pBmKp&C}o!Lgn5RbymmGr4X5@7ZL<=SU4wJfL)k|;L4>1Jq9(Ufs;Rz5)p|6vEs6i(T3AuP+vV#wEuO~h4SYwCkd5U&A_uJ@Ug!I8m&9nAKD%<U=5Xeh@uPnX$qD0;n7VRyHR(73WR6`r=nyF<msGW8@Pjy(!kd-QgSheJq0gux}dHt)hBRjx5)+=K3i3mvfwYOl`lZNd&NF!ZF5Tw2Hwz>57nanpvzA0pA9Dx)>u>Kka<eM-WO(OZPTy+ilGsdmbA0#+ePE`FbM$%osT;K`Z=w73<Ixk-Ugrn*>JR&y{L6X3~?Er**-X914W%y95q{bp<HgkkX$L4E2AhJRbGXuh*sLsV34szD~HjN&YMD|=l0Eg(P6_X=FIJUKKy3`j12P;Q7T0wV68HvuQT6~RXJ2)ddu<1bJ;aHtkD@YhHk0{`D{)Kf^}qv#4XtU+WAP&Qn^EU^3LU<07OQ1PA&!sEhyj|`*Vc>NWR7kGb%`gQhdr;+SF8R5N6Pi?;9PgU<YbPanYgZJuRC>}OVy(U~xjo?NEQ&e27nJ+GLduf5RSC{&1FRCn^e%TvUlWH$iL2nX$u+!d=c|U2TdBe%Gce&xKy<s4FL6`ADucsFv2ov#L`RSr&oeYAf7EB1r@l{p^5zNN^uNxd@;UpuUc}UrDHG}kg>H(Ho0hZ`>8Iq|^>uJ6e37D=?fBmPyC?cD9a0sNLjd}0s|52Ou-11kjaQZYYsAY?%6Fog}PwvM^N|gd0B`%-bbA0iR&GF3jG%!^5KQy?ZzK0Q@7y$2hz5{wweC>RZRUC}dZjX=rku%${IS8ENFi_79f;c`C;yOre^A>eq)<-6b4q<`9EQ5CGd6+_F{Mhkhx2Mtz^r>CY#EUH**(P*gh$xqF0*utRbe)LDH=#1M4^6pbfruxW6!9zLkP*)kl6Nl%ibj5z7cn+GgHuAq1PyTMn>%bv(i9l#sV;mTzvz-#+`!^9JST#)6&%3mddN41eMb!&yC*StliZhaw$3~z0cUnM+YO;YF8cMUCu%O9iY+1dQ=3xXHcU1o<JqUa_Z=}m@mzALLIQ>iKhm5ZvVq%r?5zj!mq>XRCc25~J4j8X=c2oeMsG`o@Ty`$U+X$NKs1$NHbvXZS#G~rvs%iW6|mvmF)CI<(c6KhFgtPIFGrsx^swN_ES7|Mk^w#Zw8kxY2B&xB-My;%?txe&=xM*6mjRmlNxD-oCB^2RM!TY!i?B7yEeOQ+ERbD52=N=w$M!1C)99rz_US~~trPnOX`kV`hAxuNGxIr>)6V$BIYlgdb%A4~9ktvHpy=%AVo%Vps8%N>RtoG}B-J6Kc|D>@&fB91XcFY2ikab!-<s*lu}NlkK*HajaS_)0u?!Q1NS~3CSmH&4g!;`{(&`t5|KJzmZDj<v0@MRvCKVdSH{&)X*nQF$uws;mujOjkB7pqdF?q8I#9n(FLksC>GLDN8y>9y-fB^bC3^}qF0k+26nw|oJ88YlL<JaaYnn5EXMpoabG%pr2!!J6@VAudG;(N#_tY>h+0e@U~dI&&UWySC$ml7{&lv^rv+MP&`7Uc{1OR<vj{Shivt3*RS;g?b|9zdQZ3Ifs!`J_t5DK1MDji_P!P|#vlj&^T@fiU^<qgIq>jNmAh^a=S=LzGjoQ0#}DPI8%nAMtE6x!3f#$7`v8+3Ag3CeZD$ahp2mzoY66>RjUDF#XjO#YpV-iQqurzNb@<Bj%|t{o8}02E(GR^OfpDP(GYDx*u3D3C;=~Dfh@G0cPDFf>lg;FyXt3Ezh9=zEUq<*tx9WEy?Yv-0ckIITLM%(DO7G{9;chJdYG;(Ul{T1UkpUzK){!`tzqPb8ZtQ<6Miq{G_woz9Kv;dSdZn<0Qh<m4)tlqAX2T|0D`PVN2fj0;-YphXWVbB0SLAH!hw`X_<mQEcySjpqwJOAlKU{<_xrT6cmLNDVXV>a&J~e{^f$oUO~eGe^$`QOG~ijoeiYKR=uV@%oXjK**9qi8e1=tWFt2`y0Rbin~00=yP_h`WRt$H319!kbML$S*$HaW_!Ca$C?^J*C^jFMf~`HoUOqABmBq-Mu`e{`5!`ktIm<vSOF)T?5jUD;E1={!)F$+0mB0zUw!%`Oh>R6ffh-)CLR{#C<;krbwyVQK=5Ee}*f}P7j93JML$kF3=6Z3pZw%Et>JOORmjD$IY(Z*8vvArg)CEICPYU7jjT5gqV=V-g@GKt3Tj6O4@K`R~cb5|2A-H$~JlY#FBV`77ge`Yg*(a&sk&j8UI!gOLJRfodn*HpKGd)J}qJJj2mV%M`Z(>a3=EkP3r$<dG<*>7`NoEw?YsDER0e&fI0>F-=l9Ogdl@QqnFcP3%9PU0@zS_}^z8m<P_)6v?`O&IeVzF;M6`v=t@bJd=w;nwfPM&}VFSrLEU08UimsM-PWG|Fj@u6%Bj^B{>&<^C9w6?Lz+pqzv&3oPW1X#AT;68X+Iwha!jl{KhngexBmd!Ynq6knQ)79%eJ>0;{cDoyu7<M~hZVMqLt63gdjj;KHN@z1Z0<vU2{uLosnWvIrIYY}Ng_|lt%m{DHSAMU%ciisL@wS0mn5x>@DiHUSFA1$_iGP;GG;*=$^J^s!CXoRBDQHV3ubm6)AJ-wYAm^e(WnQcw=HAmF%%KXR<%dQ;eDOagyijR&?9yolrlLM?WZ6l^7ni(Y_XNTCbHhhXFuwj=iZ^}5iv>ui<SGcRmDE27a~Iz`uhHnc_n6+6CM%snWTa4h%L*9CzoNM&GRsQ?)KAFvq9r<IYG^RF2?&9`U7%Z!Q90kpIaCrv^hk(TrQdXnt`9V-N1e;p(4GyOB|+IMqcI(_C5U5RdIa^T0S3jcL<4{Gxc@HXS5@4}ZKJ<DUTeVDq1`D5+<`<M{G+gfz&0W>72^N;e`;olFpb>F&N4a-pX4;3AC>jnNTp`BKZQt&SOAxIK@^Dz;}mpS|L@^rXiFUan(IHC{X;1?!j$p&#a?@exG*0W%g;Pq(F+SsipVlpVHeWBgDQf~RKr6PuN}Ok{)Gyd?jn^F);3oA10Ctv0z6oXs=C)Ju_UnI7hV_vrh?108KaM^$a=$Ar1^EC%`?%Ye;y9-CmUHV7+IAcxpD?C?~zjwa3nDX^Hq4EAT(M9?s*~?z$MBOps8gGcvmr{qn*_9L?Qizeok<*f;cCuAxOQ(yx$?sOm2ci;X?8kmccm)F8;6^Mo7guC=BSq$$zWy-R^R{Lg1PT@W`mtgb;@xduIljaR5Nj4+}1$?i{k+1Y2~56tuz|O|4x2YX>aP%jDU!vbQgNZvR&$mMIz=-RrpF@6<1p#ZWVvuW2uOJW?BVwdU+c-?Cz-2k3U)9yUYK0aZ$f(4Kavc??ig_vY1Niw3}O)t33f?Z^Z*b}JZDL=R@#Y6MEbux#&u;w~w0>Q6#sf@MAVxco!psjFr(yk5h|ur_Bnik1xd$=(6WtzXlzs*Qh+KAFY6q?h7jGZZgE4?C##tLm^?R?Dw7{;g-+nbV#eoVj{b_MM*REq3}g&O_K^eU$L+1`7HAAwH6|UsG|9jFP<o?^0Qtx6MI)>~=aHr-^!<PGV079P`1GSmp?W6$aQ+zlS_RGtcW3W3P@t{x@f264cuxrIk+QM%Bk2bUa_P9^{FoE4aiNGJ45}q8n(v9f!2Zdd>HP$C1_PTymYO>7C3)xP%Ap`e&0cYQUss)RVXZAoies3-8a-)yt>*cO{98b_P^$>jg5caD3Q!F)P$$Wokh?IIr-?;k&w8QyI3tRPT{@e46$2$A8ijRnvN&rym%&T5IEo+ovEL(|mzSx2z?QbGeRdg-@jW?b2UFhl~$V7Gke`K><4==L6Poh;3Rwimgvf$79kRJ@3Ngd&O(Yy{bF+rQRt|L-_pA?7np+KpDJNG4+)*mX03MsV~qEdP2s&0Pm2E!QkjY(DyK(up_M(7M)<C(WI6Q;y4cBRhJX>T(fQk2#q)S8}1b5jZqpF+y5?|-+cmoO?Gr01!5s3n<xu^13RI>G7RiY0^!C4AThxygu(HCpdE$6yv{6ic-Khl|6AWbYAIL`b!`&loHwE~9h>mDD0wCOPiXIj((v`k1B-Y%U@-FX!BD;Yv>DR5LWF=m%|#fkVf4T2XcyFhq|Y;%N4Die@77-uoR+@R(AqmX4M310v0;fOArOAau3SM|DdGN4a-;*37sg~T-D4NqE}!aC9W`?xQm^T5iTR7jy)!dw;(_3%hrwKB#C*+b1jH&rKXa$h?}tW6w!Y6*!9KAet(<vmE_XU{^`(B_!aWdmsWFiROzE&QgfpxNz=hR_e@?N2;27Ivn(kZ?CENZB$~fm20wWFaLj&-#ys|$O;qmQD0Z&hQ86$NPJZ91xG<zHSe-~^Vg@jg&rcFS)n~Y1S{O1$j^R%^67V<9x)6>*+DbO)45R?XY^N@pmFfGxikhIzx!EA;qTQV-4JGfuUOIbK9-T*Z%S1y?q0?UF<Tyc;BfzQ-jwW$sXlb%Y~**jN)d4YrxPMOYEQ27>Q5^jj@SU7AIUgU=$9`kb~4NUg#z21&<4vqjVhM9>%xVQ%MFEf*pNn}l2b_4f@(|X9*qq54vA2b%51r+9|*OADtlK@w=pt7}JTAZ6DvTDL8yn%1~^S)B1tny_BmMB1Jln6^4&|Uq2sK)RWP;OxonQ;L{X;M-FJN!{3EM=nWzeW){wrBrKW=(z(9}$Cvd#xh2%=(NUT{HlmC^#Ba#4W<pQxh+CC1o~yLy?vJhl!#tXL$5D2*nkd`c3$vrVd#lZ&9+Eq1iX>@k5}JZ0bux*XP9D^QWL#nZmX)R@kb$@3~kdc>jXY<j61fK$XZf2@rZmkx)~5z+CiO_1;TB>iRWusa+)PJD?0)bX22MSZ{$qv)_9#5}rrl9ut8)G^>bZ;zKT#<)U%hy5o1yIB+%3C?m!7!VgUb?zCWBwr0+;f*M`jjPa=m>4@A@j3(rvh&so^1Yv&vjWtoKq9+A$*+7hm(pnI=)3sTUy}}LiktYDp1e}2e2Y=k|meG7*WxtKT^nR7+Rr^6k`6T{?=H=VXap9)pEckjZ>}gL#W~|mqLFz!MgI^CTnr$G7iJf=}16k{tyml!+u2dSblDJ14|9N_YRIb!WGI@sU%&@v<(AS*=;QHh}JOClO9C2rmh=k)Q>25Dyc&H_iDO3OsRdfw&3g$4AL_lIKVf|0@KU%t#4w*YJu;yJuPWvL@C4`9e0`+}9wauiU`*WD=!Ll}8l40&E0Iqkbm?xlEsFX3dCIIV8N}q*DTyoGyFRY*-nKQwUhX;=8#s7qa<(Z?7a}q6%?u+#t+C7z6mf<~$P6U9eq0rNf88T~G)-0S3C{Y>Q$!ap|0TK3$Mzvv26OK_5lJR3H@|I|-c7%Ffcry>pB{Dv4`6mDOjPQBcB2+l+v}5m|_JORK^LP{%V|i+H@54M5H~&u1-V>W&kN;d>zQa{ORL}YvWlZWC%?ijCtDvTc3a;W_d$1qrDI?6Cwp>^`^~>p=YD(v{Y9qr%7<%s(ptf4OAY~&$2rS}tL0Ztf5iHttkzm_}!H2WEulAh~K!5tuM4h56;f79`2FcKTvN~kG1L8kVV^vzMNE@3#NG#nQgjEMoD&C&FObebE`r(N<P0&*efAkSl+M#(kA0W3Bcd_q~LD+CF4YUIhU8kNDl$9yRSRhfH77dWvlU0z|0?|ufduAoIv0C6{R&xC|9ANEjzW3zhq=$rl+w}3Lu??m`NSwbzdH*NHY5*UF4pfQi!NAAC=uGWu?!qP15`(&%8>&hdo~g@K)86JkMlhzQ%Bc{pHrqfV&kdd|EF}h>94etFz93jiyq6R_;TYW$|4IgNlu0&9%p<V1W2h91LB3P9VO@dWwc<Ggn-2yv%>X#YklSG=#6CvcQp$OqU?E3tLT!Ui-PmK4y`c787o?3Fuxq;JhtVVf%^)})?=D=ay~<LJtAsPg_X)>2K__tWpvRQ3TEZ}nyozI6bj^sO4QnW0@2@FXc4=gbmWC*S&f*!V{6<hx{D_tPzOwrQ*&6HF+YU5%bKz@b<OBjE<S_%WZ|TXdma?<<2~IWgCJn$2><B=nYWuOKMbDj|82cfQ$C1_XW8{EzRlC4+iRK)w|4>7ciFTl;WaT%j^jrpVSwbh-LVYb|bh(_8xi@a8c?dowqPML5$f@V#A`R`XRid*7Cje7F>YOwN6RD)vZE+<d%$z`|9ExnG8AShjqJ?S;gmq+9Zh`DOZh^$ECS)LgetntZTTj|#P9B9s1FB<J?sI*Nd<!J6!na#VkO1P2XWmJe2BzTD1)|0Wb`*O(f&v!OivpY^C6Hz=UnNOLi@?|D2vHuM>{aZiS6VkQa`_|_2Y4=%w)5c0ZZ5zzBtX7Q8fENy6emM73PF~%Q2-3zgGmJH1PgW*%s?WmXTrFgsf7n3fToQG+ZtvPiu6xvwVtnLkz=GxW^68yCSu-d#)LT*as)@cN&Wyg@+3T}zr7raL1;F;p_3zH^M&|eSw&Qk!Vmb0gpN=Bq30D*Z(B&Hp#JC27W>Ph?0{+>x>dB@=P+x<cG-C9!<j$GxjxZ}st1aLL{6Fnc}}o$Y7*aRtUWr=zKh!xbrtXLg(oVPg6LwRHnJb-lnud>wq!+b!y|ssv9N7kj{UKLiiBjBDC@#Co6yFGv{1se<d2lAz3%0e%#kHRX2{^Zda9z#r4o>958?h$F>X_d=SSNXd%_?O6o&45HZ~fTAYVnuY3fy*B)_EAT&bNIC`?P~k-|Xqij|U`b{iCo#%zJ8F+4z<O{b{=%xsthKm(smj-K`jk&tvqxSMVOPrVN>cBN(OfMQ~oH7uq@wYitZ>i^8H{(No1zW#LpE>s*XwoLG6RkE(<v@(tiDzc#=`5A+Yk{ZY<@<z<doWP~Mey%jtV>o|9hf*wtp@o=Nlp51PL)Vn*1;{V-k67@Qyxj3aT5smGXy*p(awPg@<J{4X?s#bvF0c0?GF&0W#Xd08OJ%%F!bVE=-g9RI0z@sx1r#4PjT)zWVywEYGd-x~g|%*MVJcnGpxn+-2zWuP#L)EV!Pt!qmS|0M8Sdyarw$IvKXKl89}L%jQgg4SLd!~k5g6UVn7^MD?HsroX@(bUfY#J9^1Rs25&)3-Wmh$E{Z?VWgFI_m&+&#6j_J3$@#eVgM%w1<F@c1)e<2VVsO5yX`yYv$dL>wx<Icb;=5wIFUv`kxN?}K3UGE}-{XE3@%?4Esr8?p*$uLCHUj^eXtfg!q7q3V<CKRy*ysnd3%ldoX?DRdS-&@!_;{{|rbaI%XfFH4R;@IsN!2jEm|NE!@ESoP9TPJo)TRR*s^$25ugp!ttQ^6R-KVq1}_PW=1PL|1tU><nQJf0zyMtT`-aO5g-a!rp1u-(kW>ob>)VudrVv^EMLWzB>+(!B<*?!kfi5?d7Lp){(7mAp!T1ieVfM)3}qU#Nm4H&73vE_%xR(Fg+}_-G#^eRZ)6DJygqm+5`L&EPCRT&v3tNSyH5_dpN~umG<w9Tn`?6(0rYNC6@*f0f>Tf;v{SeK&GVEIwbgbiWf<Q-D{~Pk>lBV}%!X<+q3089(N$z>vHIZ7eT3rZAqmXNy{&78!%s{??gOTS~Pn%0U)UPKYOJ59`gLkA;1z)(B$njMBx{wc>#Upby?%Ol?@&Vj$LpR_RGZwGb!~A!0KgFX0FA4}I8o1k9c<Mj*PDtz^oe%@oQD=v3;S#wM^TWy{f2k{8%oxCi@H5S43AcEosA3~4Er6WdRZOP5a3yA(DUm!VW3HZ++TElTAbEr1fStnomI7mc+dH`|6V;w*>&f*ufezx~271=vXt4uuhZ;wLY7Tt0e3w@?2uWV<1#7D&P|R*&?wohzBzWR5_Ug0&o1Z~h=((<WKL8PPV5s4~oZLqhobYq&H(BcYW{e^-tK9V$iEa63&=CxWKXQWz(UYCi#oFO<P^rZ+l5ZNS*kAM#O1%hc;FAVL28cM5O2#bE-qe$yN51qcv4L*dPO=Iu&amF(3&g(?#r3ZmVqjs(rdx=Y)e(*kY^F9{j4&?o+;Etxsn|6B7W705fHu1avT<B7OQ`O}9ewwS|^APPw|vx*{bxOo@)L5@S+tCVtnL(YSrP=RFQI&}0I!kz{lsOTaN>&>{@%M0hNg|#B&n68bOv@FAPj&E;mShyj=HpdVlR;$cWz!qeZ057x$6^vnkzyxWz4_|PAOj8XMb`1QCEhBsFO8L;u7SPavv)X&fxP#9qEPA#waxtr7F@B18_blQy$n>OPn%a6?&iF^ls)fq7C`C)0#P=)Lt?kvRI-<c}Tn1c(2Y9@aHE?vK^?xKVB5FkOYbq7nds;qp<@FeKGo+F?K%4DnCB!I0n{M?Dv?4^s*ueq*%(0uAqBu|}f&9XvpuKFnHjc1vfCC9lDRuEtNU{Bupn2y2%BjzgH$q30B^OURNn@B*V#$J}*QaS!Q$5vXtHq-9r@1`)uBso^ffb~wT&IE)@>3}Z_lpS&kYN#2p`~AH82i?*L@Zu02DrbVO8m+u1lB$W<t#9NSo1nh9Jy(WSpXGO(ULTecr&{MiL4E+V5Gkcm=Uko=j~R{`OxY!bkZt(qkO?B6gQ&KO*dX-y3RcoxSN(KhxLmEO`E)b7AuLn-MG1!Z*QqgaXlj>p@zPZ@Sz@zmli<<rU}fla)wZ=hTsN2`w=3vI(Q1kJNlC833-6rQlX%wbP_exxIIJC;|j*HHw1E7Qtb3#Nd;L05Pa(%ntERelZB3@jG|DXE9E49+Ew!K9OwBKUeUgb3K*1{%z}l7xKh}Li!|v+U?e=iVq#ei^is8uF=V@9bwAI(7P0y1<7STG4EWECfIk9JBJH+@A<EJv7(f{lN*dw?7v!>*5Yd=F5}i&a93V|^E?b;$RC$IT7gUq1{`6utOd^ICiRE0s56G)wc!)>}9WhR*a#0^*D$61eJU$onKnMrK7swEB0jMe2!7S&fQ_-m*BUlsMCy2y&YNy&YCj@+vd|pB+C(tBxvDf4Fpur{gHT9oWGW?`fSh56TXRpH4?N^&xyp0I^oZHc~B=GDcfHzu?a)=c2BGkR-91{c>XZ{Ao_&U+?JkNFL#E@>LgD?8|mf*6X3mY-m#2?$;;@=s`$`(|?PDJ}~kgk4OdOLvH`~Q-7Ycmx#<*r$I$SLn~4evFx4`u+qvS?dO2}D&8J+=JRczpm=C_i|pB2&dm*3`)18B!vf|A<ZNBDxXg{R;pP1Y2r>%Due&N}Fi+AK|jXKxb6VV4uH{gzha(%@z2sSfIVqnl|p3|F_-3O4#Uhn8WoPjwfQH{(mx_?!F1a6TWumfIte1!j@IwQ||lfn0icI*TbFD9h~s3Jtch3jVnP52n7^CIVOk!1tDjYK=GOl3KY0S6!sm*b-RSN-v0o<PbuIz!Vg&Pjwc3jv!qa%QpofcaWr}+$!t6H7CezF&kmqvlX`kezpwz$j>6l8))7-g>IycujS0EeiKwt*aFuU9?44bM<+K=dwaPu9&@;H8y~oBer=Rg;|ApBo^^#Sik;kq}wa2F+>KZ$X**%Cgq%QaQYGn~##4FvWs#IwuHK0w$!-jmc2Wa9_rgoucjcz#^==0<THm?Pop%m5wWG2(K&2KEtWhz%VCTUU~T;;-C&?2aQ2<_+=o$54CpMTAgXBr_DVwhS5j`2&pZqzcGXar2UA7FgPnaea>n!4wS29bC?S>LvBxs=5@U2I^-m>k{${eqHd=R<T80|M1uwU{rD@vjjK26!g~9l;t_?~T%?pZc7+pD~iNen<_0w2cd@!@)vgx7@T63X9-P^ptp_hP}Xh;;G={i%r~t`;JHNHAn~*`ht-d>RJ*j_4Nn@Q@#h{c*dp{=>Z$CnVi9Mh|rJlJwbU2Yc?943*YD@aDyGBqE;d#at_h(Wa8G+%xTfDjo!+e0AI8qMOj~<t8@JkNFq8UUni|dGKh|T=Dy;-#rb>gfE1|LmSnR;*z4z-L0S;%Fo&UJeY_PPW(6FvAUeQ)24f9Z_&DV%INcGD91OWBA0VmO6mqES<nx%eTJU+osTHY%YJk(9exIH2!(w3x+SQm&%FroygwXlI2^+NVOK(Qpq7{Dg3vwv{vjFET7YLF@#_{i|Q62pY%n%^W*Y{`!!Npnej({?g!<o!Pn+TNMP9poe8reC1`ttmdA71Upzxj@Rg~KN!$v7<{`lB+WwR?eHgjiC)(tsVuBX!>)K<=XTAR-uRQhu|X7gZ_oB!5p`cgZ58ix)FQkDxTI2F8hH#$fOK0uy@bK8G+kxYrjL8yY&hJ+Tv+hBa1N#6T{%QZJQbv{nKQRd9nXuniv=@836UI)j#fDC-BJF|31xx8gKnn$AZ@Uo6xepeYQq1{TfS!8wF=DN9G)<?@xlaL9Nv#luS#08=N&T8(RmDyS7YSOMd}{XZzha*#PF!&wV(m+qT1@);#WMk(VgC>stY`ioZz7j30AY#7@}Ou@;=qC97~m->F68z9<1&iQDx*_=gv@&z(v>GV-NPBcUZY?k;Di8UsuO!9u+*jeh_kmcVfKtp}M`j3>M@ZQt81ONsvm^_!t@G2A!vkXSU-<?oLA36s363zh~opXD`3bF-lvd9i3;p2;L(xRcCOr%(1C+qowLzLBAhSnN&2HjrF+swqBxsEtFhaR1i5Xp>kUBmS{;b#hKe5AX)>KW1sdXWRg9vv}e1hEY%D~_!XKZ)nAf&x|l-l$8Bc)JR1*&vrVI}MnU8V}DOmYfhs2}=?6GmP71b(Z$A=S_GOJMVwAV>rPP#I$+*8>C5Vh;E{byZI~D8Zh&!Hj`bx=LW47yGu1L8&Lno8vqL=%iqr6faN9pZ=Elt&q2ls`b<o=hS2rTju*mIh<r2+gt7niM(|h%RyUM3k338b-m$AKk2+EUi4nVMY7Pj+L;?DX)@M!JHe%ZvTj{2DZo~HV@R*5IFpE4+HD3)wmcgv3z}+p4c%qFokDg7la<%wNR?B-h_SiWo2y(^>RsVE-^bEw24Z^Rd#Kwf_yP+yx0a!VwDSk#^DuLK!BQSZ?$jZPOqoz<aP<InQzuFlUZUwBUQ7oe&<Er@P9j+cIayWH0+&q<c_z9lVY<6rX6Aop=gZ(3ONjq3Q@{q5N-LHO*4PSL1)$XU9mSCPALX3qeB7o|5t4{OTQ`Knk8+rC-XzGt;Hn-#~;rmle(;u7}iI^O#+vwwt3uSsC612MN{%$7fN}K%HoZFt;RV^X!iXdXv7`R*T@#_9)(00u~;Db)*HiANnmR<uH5vYiJ-1k08%MII8v34yqhLZ9wJsFmKMwD3d1+mlH!^x6Rn&=tlCot+=*!gl(Be@V<^#ZB)(tFI<vN1G8wT_(Ekx?7?RhwG@7~nfxNy)*XSPP|vgc90GX0FhE@5KecG&S2HL3e=t^q@b-gZz+wNrWVE$qp4@mXwI#9u_&a6}T_t{SSXv_=m;#9@BI5MiGzE@}KdD%XAr<^@h3{t))}qLgZK=xL>AkuGxDtjG^f|TEuNKu+ggfSJBC{D9KFhpW72T6|8?3AkB>B7cYS)lq@VBzO7_a0qSnES(ohN-iTj+SjjxpGcVFKVKV>M<xC-Han&*b2Z4{r6I`M;7}pn1c!fFd%1S~Beu=ZQ3g=%0-}JSC@iG;^x+ONIU;)$vfN1n(`XB=o6`Z)aas$!)FB7qX{nriwlL#lmcTR5q+QRQE;Z5`g3^rVxc7*!hcuL*`qO-N*i<{*w5`2MIE#Mmj;-5ER>+CLU?wmMCIbYWj<*$)dvMJ>dC2oWW!f=CUus1-($PeGR3v{o`K%&$h=O8QRwv(*47+OO}4^DIt&h#hfj0P`QDx#AZS5VZx7O2LNa-U{6u3kpK5}0yG5Th<q<PoPV2pWlB322MDFb}6qkdr(Rj35yKu_;$ebxef{mG1+SRti>n@!`-;IFvh0!HI(oIITNGn8WXa<ApXYYRP)p>GwfN1pZTG16;6JT3ui*?3hb@b4YiE%;c-dEy~P`G}q&fWP!J^?B0|tiRq3*`XS(ur5lUtfkW21NXT?c>7?sK4&K<S)QWq?FE=}CWlQ$LDbixF{4)u@6?6NiV;DmL>iUq581s5s`3Z61%RO+Q0fxXO>Np>h<v)BBIRqUH;b9-dRw5fkyaC1$fnRNzwL}|vXct<<uQTLat`wI#;7fU<PJj=bEOkt9wau|Ned@gwzOUtU=%76`PoNmEMz|oM9(N{=88&L<2w}LL{cj$dQ2Jw$>RvwyikWCb?cL0Q?pqq;Y|jPIs1s<cs;egv@hrl^Ec;-xz1TG+gN0LaFpJg1ZoXD~=tpge)%H&Iev+y?qEYy=<0ISG(<EZptHw@%$mwNra8>c9BPP$t-U&nT4roNM+?3PCAi4CGDnr_l&vLw<1~vzbCr9AveF83it%5f8K9RTW1>hh{ZPL{Q{*nj3wKraw<;B(BcmTEi_}g^<sATFApGSE42ZlsM6*H6~Uzv&+NXyMpGZDgAJczH%?mvu&)0zwYHmw`pBdFQ6iJbI|1?n1IHAT|sH10IXC{HjUgj=ViV&BNNR661Zo-OEwgGU3Cn_jYEB}{t!s2c^51<<tJFtpKoy#vLY#2r_Sx}s@DsE!5F8gBX&0M@3DxuQOblPKUlZMWkqc+U$j5do8`=_p?~R~;40_;O)08vg=-Q_(o}MbMb?kq1@auE^57m0ZDgO<r_*2y28~?s7`c`<4kyE`w@%&0U7mk<Ui$YWPa?>}lib0>~jP(>S23R8lUuU4O1g`WKlz7r7mqk&DwMMtuQO1sOVDFq&I0*qj||vGmH4<q@V`Zx(xc^6i#}3OE4>4~jmWsJTj<xt)EKZI5hQumwV&r3^xbQH~D$)y9RsuZtL}-aRUITHeg-3~XJ{rP3GDBcH<ayi&#lh#q;z7ZB63p*)gw1DXS<OvQvK&X8heZuC{?1Ge?`&Qc;4XirkrFU|`5bN!%sy-uhMGbfiy0S@4U#w(?RLFxdw_`5p6H*g?-NZTQjzPxP$c%NcPG2sn3QPY}Ld16HGFr&~ZdJK&VN_&*18Dp%U0`lt}LoLgutoA~Fy<dR^L5LQs3YXf4872@C52A6uzdc~THs%nc%3Y*MUSS-FIf(yoOC%c9PjxemJ6a@Xq0vG&dOWhuSp3@PwLL`5297#L{N5qzLT8euOk^#+sTCVm8eF5{JhP1wYlVPVCS3~F^&IFt4nw(rpPK0@nsSP5s|`)3W>F@#?fXG5V#Wsei|E=jIxcq3E8kHyW9L+@Rz#3Ph5tGfxfOooe6KzJXRlknk0nRz-7061sMm4srtUFKn{;5!-TnR9GQsAPnP9KI_f`5PvnvdX|NOn(;SB=9K{~x5hYh9Bf>4(xe!(q9WXpAp3e|uq0)7A_EoPqI>kgz%l`F}S3yfiR)scEZRB@;!r{^JzN*yXcCrTr64KN+#3^z!i918lBkN_XLy|PBm9i<CJ*p<h%mrGij7G2!9)Ufy45scP;G<Vg~Dy`<GvGx2%dm1S#fDu|fL(_VaAVn!+FAOA?suYWSsTBL-Q6?sxRj5KZYv^bbxLAvXmt-WJ@RrgRF5A$B;j7lM-5zU)Ij{m2@}>vU9O^=!rupW>r(zX4TT&{gQ}2@ljjx>%1D@T5uM`$P8SMfc3{XykZgbf6^>0#=64=%lM?wB5gmMW+BMFXoo@VvsxapAq5waNMyef&6Q%*ZzV?{z7uAqQ|bz~6KLW&-WP#5q|^ebF%W`x0<18mor?<9DJ4YhV7yqF9AA#gYHkk43EEW>a`B(r01i+h#Hc640flij9tBN3)%%%!qJV}C?cRETY6D-s47eM4iZRxXI}Bnuz+b?N4TON?ilZ?r7ditMUC-gqyWiEQY#2P=yK8Ru)UZFD6of-nM+qj*SrZh&KdSz^k8=ByGdgJ?$(Ge;EBvk|}!4^??kRjM<)6*sZ8_^a|)Ov<Uznd}5aMF{THK-MacEjt?v*Qzd_-Z9(eW)f7^ByBh;!Uhbf9;X>#qJ%ZRUSM}+<8w+pcc1cvYs6>vfKooH2K0Tb?~Hi!e^0?orfZEB!X6Nz{8?*AY=_ntEzL<?aZNfNzekveB-dwF09La|U>tNG3Zl85nBt4*Np7RD_@Ovp@`%=wv&S5{SIJrYE{9z=&^Eryh|K=WMAY)0fC66-TgC2CRvv$miyx3gwS5dbGb|jHmUV(Jdi=^%xJ;r}X`VqtJ0ZIHGuemL{;87<x^$_IpuS!A>cx;X*E7pJ(S_iaZ4swxOeo$KO0RI7iM=%ie(y>K0)?hR<Xr1w;$mE-GBhyV!YbcLL;cEn*&Y-zRf%MyLrdbgji<oqKVyi09BIh$;lRXa6%Yce>tzr_H4jL9MnF-U1IuH4zO??GP9!q0^e9ruV7DfKoFD)Xai$q!Gq_X5x^LjvAi89aA*1r7MAszFJ@3uN{VO=MGkC=W&V$~GRn1#mSZn9=<Yw5>gvjZhU^MkLCmfe1aw><ZSm%i7INGmbpdNAj=pE3+sw*uODxN9Zx-bg3wF8o`ERX`UBO~xAjK_HZ!%kHabu3++jZ`U_=GWa0rdhcDZc;!O0wR*SwpX^FXqK;R@)#6oliJWBEQYJ0E_^pyCsDi(^I7GywY$r09K$d8-s)=Fn*_69y9+L@kbyF}dJGK#)*=KgFm-4`Iie<V9W9u9&G#nC7MbZHJ)-3Jw^E&>|Im@j)<4X2Ku`!^x5<J7xU<_V?k9rWNzNzt7rZOQ0$EO!bb$0(J<GXLo*t?dRVUZc*ajHXz?xF9m$(sZ6&OdijZ#DjvzLtWB$Eo^I@bsEaOp=qW|7P3*KdwHTFE7xL>i&#Wvn9H<Vpa`VLE8?8ZVfAlAv(VdSaz`mDwvyw$IgzMb@?FdfunSC=<pJPT)rY>&@@xnItn|gWy1%byjPk&VhY|{&DaLJA^WU{A)i?tFY+|m)E|`nBKOdv!xZff%(YV!y3uZi%faK2+zmRLkZ!+2;9UIhFs8OFzX&;ljpnh4iMxO00)Am5mzY4IKr!~MPdr?S2&M89Oau_Y8mCaLYg#zMJou+^Zj#-chd=TUZK(AX>9W>0~ClR0B#p_4$5YW1%KEsg@;K}mN0S2hO~fXWmrY(+#4svi-rnSNXsxULc?mX+GGe$FI#tlMT$$#)J9P64PEI|HbDI4SpDfZ8;{%0iv>*3jeX84@7YDla1EukE#>OJTQ~e;yNjo1csfw!=KPQD2IczCQ{Hf^?M9O@8<4TgCf)p_5ilLA8|7H5SJTs1h#gd3z=`}KJ%qrHk^!`Z_-0mD9oR|x`(y7$+hIM3;zF|rBVCV-xHf=__T(?^*@d^qFUftMG65fwar067<y4}Wk;cWS%Xy}C69|ZLQWrz%jKSSC@UJS*wSr*PA6uRdGnonmV+_#Y^i#k~KiV-MKV9eSI#_mq24+Wyt?2n$0OJ6;Bc5yGytAtAw3zHrCNsj>8?_WlRkT;@ljWqRn~I+`Z60s75F>zUSD!onK+Nr_M-kIkbo1~@<sY;Q7ITZis0i<#%gnqoP;|+^vb@kvPpzlF6kF%F9#GavYnErwc4zZB$bwy(s}SpmoH<SvrvAfR`!qPfcUk|D7^$^I`Jn=I7hCjRB28{NTpX2hWfbHJxS4^h3zY@O3NAmS^qFlpON@_vHLk|f(T;qbo`S8y2ObpvNE6Cbgh(e4lq}Ut!Tbl-$PSqh&H54IweTNuQMXP!xSGSFL4w5?+dUo93a85*7e;#KdPBVIna&Miqo2#0+C3sTSmsK{Rh(%FtR{_dZ%$+VzT`dXwnVINqjGKa69vD<f+D~D>K8eyqBTT20?%0_R*)>=bAFCTqxsCVvcxluTD<G|H*fj0>nHmXhzzf5ZlAs-pst~ZrXN9*q0f8SodEOOUBy1EHb2z94xhWoF)y|Jq~<<OmvqQ;-?Z=}TM)aJT`gIXs1yUJJ0znCcLD|SE;&ir6i&dZ5pPi!m+M|yucp%9{1d-q405C;W1Lfi?Jq)qxp^J$mbHjv{e8Mv8MaC$*+PEA92NAFwS^6b^`pzt3rV65AE+UeWk8KGWJby+h+pvbZIYTY;u3)e!gFcQT6N=DoO&#;;O=#AfOmM1ZAl9zLxt4oe@7XaE$7JWNtJ^I1Bd7CTFG1ab8%-?@@_O5k?}syT#|s)rB2gR^+{tIG(n;$8pNRW$2mnYyhr#q>3BMU$VW{CxIDKiA{*}ZcFLG?_J{D1zc$e(Ck%S)U~wL&503Oec0KruaZDX>h|$0UCP;2yL0arKQnvJhZy{$V9ZvRCN%k*c1y!qfTA1>-XSd$Z3;+QQb+B|6Pl&9mP~9y3SEdN%{RYnP$xW%f>rZ9T<CZ3UB)~=B<)C-M)zvU(Em??&VwyuUL&l#P01XET?|mr4O8z07@PDp8SsbhO@eg-?FmX@}UP+%FkXXtHsI%!R2n&5qlk5nUCtjv0;u@+blt@VZ1fm_Oc)Rc8niD|SSTBq+R5HnrbP-u10+_K$5RpFzLnJpL%WGqp?KA@!>hi@RkZ2uWW}~{b_zd0Ecu+3{IJ<WHF6<Q^EiyqlfA$<+5z_%Jdi<0TRzNZWK1Kw%k9(RnmPM?a1oyxV{~)(NNpvXot?zHkLuoGZE$k%(UhYP}#RCt3>US@NAV1!L3Vr5U3_C^T3b3}_5IvBT;C4X8(T>*LG$<{RF7c5IMOLe43wK_Gn4^pfD*?PNh~<YrS*70Q4RiyMc$M%bWzHx%@gPy7*MgaB;)|e2D2!B?H#kQb{`KM92BmVFzUC?DqJ#fZ-Kt-8#A{=mR*%}TGStimuHB6NTz&RW=uD>D!3yU|1IEP{vY`5j&E(66wkc$$?gLQ~xw!k#s?aSRh|(opJNTgb0I-*P@1_T@T5su>I)=T?4LAj+l0!r-#WzJPaV#qRR7!^ib-U&Sc<J2#se3t0_P><rWd`dZqN0PlyjDlKS;~Ao0gWXn@&7?_>EzC~3-HV+`Rf;CpFTS^KTmgL8TkPxK3NSLf5@3r$rA#O6n?`Nu(o(9g&XZ|_nxpEi{^mahg>!CqK0BpM2;ZG*HPCud1YD&+GO^T3<7J*t@+1fIn5pFH<BUZ(!}`w1DB;s<e#JsC9%8qZhKj0nuOkzUw#APpcx%Pe3Xr&_ynsdbrrh5xeH-$YX|(p+^1ZW)b4P~l#6o0qHi!XZ%`cnM*AzPsLD>*)kg($O$pSgs4b8$$1l9?v=@7u4muc$JFSc0J1j~vvgc8Trr?@}=l1|9b<`xAjAA;%aNy7F1und0nncp^o#ZDiz)wQpkTc&m1PIz~n@0k6!NW;*?ZbjnGEv%p_@2S(tZP~r{HAesH`WH0qdHmI^~|7RzJMV67VwpX$gbCL^-K?S>m@3b+JuR-VKLn`B=K9NDSQb)PFf>uf?ysPyqOnBn4<Z|r5X|iFm>2SXhx8R@VW*hvWSyoSrQb7<{{v<>mf5)Ks57#cx{5o1^elI2B<}D2y*+m8{8#|ouD=Q13h_1l7p!yZtuuj>(4Zdx_B#F5~wE78$(^_HmRw_4UA%fp%hovX;l+KBHXFFBp0WF9h9uA1GWW0KPqKcs5&<OStUA-+&ZvKNLy{q>@U8YKN`c_DRWr7Nr~(`Qmxq480?9iLYv0*qS6%*d!$+hdSwuVJIghB`ihyx(nr{FyGwF(02#m0o&)u+7Nenx%A(y?jxY1D{p<d5L-3pc-*W=SR2txQ>6VWlXo#k5JPIP6v+^OGMoRRw`e*%#&=Z-N{Zw53uL?jl(%}8jxW>fp{XB(Gd61Y73<cd0DvlsRL&ghvTVE&X{Zf@CS((K$4aRTm;V&Ljb~tWmGWJ-k<Dn;9Asthm;Rg}>Sp`9PXfdowS#2%h1%#C=y4|85=LuI%{&K@@)b4J-k!Z3Dr8_^>T(!KQ0d+<(1%*Hz{ImdjSiRH5fTNZVpfDU<<d}@Y3n`<<Isf{QH2~b312t)FKxANc=U)d^d<Bo~RAA-ofb2*FE(dK(#4xC^x7<Mo-{s}^cywN|Bx<oziFwDQdd5B-p)U7!0w_<_;I&7wqajWzypG8hi~?*AvlE4uQm#-e0#MPQi*y*ZYo=SZ&R8X!Q6&MwzH?awnEkz83%&0n6+s9J$kv3<bla?t{PX{H=`+0F|NIjnLjR(j(z4r-_q}o}rliE<Y<d6gw+>j*w;#yr2#O#r%zx7=a6y~NV5!2wVj;n+-MgloLY{#ldOYV@u~CG1<B;#%XMU|Xm8VK>ZAYMo3=2jL#Ire@a_0uNlIg%p`t%_S3gcn?MFBwW4CG%SSk@7eO4NlGULgjUi_S}I$1)^nar)TPG_!TsTk3Q)btA}-Qz_7QNn*sz&ZLo{AV9>el4^I%Kx|!y>?ONI?s9y0{#GaD^*}V6z%VHqwRGGN3Z%LmF!-$jFSF8MU}tB%R11&&ETdu<WaH|T-IZ!;;VH5OJ91ML86sIvvH3>!?lO=MwYSV(ez5VQoZt^e$<dIR=F!bpxyb+~gtJ>@c3W67pHyB0^ZDncP-}84w$Snb-&u2X%*{dFhvbCUO6(7z85<5g$14DiTk{c+p3)n9<Q>jM<+8LKlPANG&K3a!r*Kg8%pC+;_$Vz#@J@!*0q}~i@x*GrmJqU2RJq>6w=FOW<k~kfLX+{x=`^ba{D+OPhEAjS3}-=dbKv+$DP@u}CE2~R?d5Vmaaeq37--1?!2+!UI|6+?aLfy3(K*czZ_;cP(|rAau_KSU*vGUS4WG((wxb=O{V1hb!1Ey#`gph%SWrRdM}K&#X`zCm4fLw!G$%GERmCQcSyc}{7YQ!x#z)1RolAAOTrP87Y$PZcI0#^2A^B7^Q0l@GKRqpvy*E5tGU~4zIwG0<%+d6~I+MQR3sOm1RV*HJTA(U0Hn5LMg$W>37(f$b(m*^OY5?u=RKPF`6>|az4|Y<iAfe#1G1jWf#_oR1xfhM35U5FEGN;4FoHP#XKpA;VisUu;66rSJ-xdeqeA2QRU|U9k5EBacj=aC0gl*qk1v<71cnA#e00n$^=Hz4n7!#0zKU_+})c!4C8K8momVpOe00;PJD(@YF5oC~YtpE<VHe#BHXz&xJcz_Eq`$TPpDNH_*olBG*hyVmdt_a*OwU-Ly^i4EDM;np@4UllRB7hKgK_Gw$gA9|214~g7HFq6`)^V!eEdVMubS%W{if67;nLNtxRsbulB6$;v#7QcYC?TSY5h|Ey_!9_-iKDbh_HWcODc2>`AYlp2o`dm8e#hLB-(7nWgZ@1oOppM2C;dIkj{Rxv7`pDq+*)hUSwI;UJA&V&gxu@xqsMRm=8VAtBTC2&-?`iMi?Z>1XZf0R*$~3a0p;1f|L5J$wT}EA!`Wgx2VIlXBmC(6Z^D*NzT?O*%GX-Yhwj?(lO3mXuQlgdgR#3o$dX$}m;C(VJ9CTOmbNtc?b_da>5;oVZx`J;Y;O0M`8~|w{xQmL-Y~-WZC{k}{d0y9a@<(tTVULXup6?=|JXiC_p;r^mohr;XXlU7y~r))QkM4m#RsEClC5GQT81hB27?V~=7MH3@Ru5u?UU?R1&K{M@Wa+(TG}pkdR01F$9#TZ8EH~&8jR;t-<qZf4u_*vH60{Oy7*z5*y7%33>6_4fH?|<IMVUD>-X4yQX-q|#DfTuh2UU<f(Q+=h|y~ddE^>H*Z7_D_*%ktF@g_r<Zn>+xA&rhO~!}cEhF^j4I%7*ju8?5qf7WA<c==;Uwkejdu$CtcmM7Ad-nEXd)XYa`+qH)dkLLK>Fy$Y$<H}Q2_2Nsn|qFByZ2yw>xWUgjtv{=GF>*CA8G-l*$I<yud+FTKpn+0&djh-fpsPZ*1;s67#d4)5U~>#hzF7cr3@)0CLuIGBqj)DERxXh2hkwhJGgO5;Mvi1hb9A*Q9jrOh(>hK-~~ZKAzrQ;g)8&T-_y!9t->{$9l_QP`Qyv=_S&Uu&k<`2`!&p?QdwU?OJP+t{TZorLgpp|v%7H;;UJrkun;JiuoFDUDtL3>++R00>-){!fdr2U5=@MCm!c?YDUXRsK3NLeB%7+UJ9UQi0_S6PUrgE&frSgq4@w%zozk3h7lXEQ$1trxnJy)v@7ByvTy+1y-4@)~SmySKG(nwje4x?!Uz3mSLbGW#kuE|J_i1duX?!o$n`;poTDiu6qMXZX)xxR?qknSeIX(Okjb&|~*<5c#tEb`XmP^pRtvSPN5hlK~L{rETh2VuqB+`}G{Zy#CL^d~vz(z`+JGVY9-xII7iE2UuYNhE_z>z`S#I{nH4dlXw3(^G#bn6t+uZ?SsBR3dXW_}2^s}%JC1V~6S_Y^6c<SUeyufeP$nNS#lBAw!`xpwEE<YkbZ#AV)1wzI@!(d`1mh9-HFmQiH(mG;{vuU)I{TqY=mh$yxL6j|x&Xf@$T#(2(ZgQ#OeRZaDn9y21s#Kg!#g~uGNg++y0_-9p`<{W)^SXAhRiVGML78X^5IRX2SJTf1(c<DgmK*9k9Orok%g|Q<K>7_#j;<p`X0*;zMiqu)9Fl_f?R|?+Nesd1a4zuDv<`L1qGVwD>>Yin|?iqHTjcBF3u|YCBK^G&D#=F&v(Mmg;Rm*ZV^X;XZplW`!P5RE-1~JPLbu?JpdNnq8G`PC8pk7J0dEQVGIvQ45&CtGfA0#Zg>+Z1%q!eh<2BN^MjjhtRW@g_<jxDj3K6)iM8dmn1n1o~0?#6sg!m<qu!~=+kxt@t5(wLdcB(wAa%?FopnMg!29Wc=7W3(6-erPS#YPXDWkNt&QLm!j7>8YE?)o7@nc-iejBJ%=84D#CH0pcG~U0;jiS(+aSDKxRg7xbzu{TPuB;iljVmSh3NTCjmabm39xG8z=+0j+Ms(4bIXRf{1FRe&nd<&mocyWrAjFmqxwaCj%l*G657KG(&?agmw2?wXt>N&1|{uf+?={p5iDQbnuYm+b3#^Jsa?=GU?3=fY>?GThd;<{(o>{HDmc4%hya@=G_xes;6@_{_OsGdEO4)(28u7yE%+9GQ!c!xrCrxLEC=vMHNX))rF&;?Z9V3kYKdj0g&f$0|q@5Um`+pW}UszK_nVe(7sgtejt1Hg`R+Oky~pt;v7BajAU2_KcllQBmL4k1L!(_hq=yee1g@y=(sMf_N5#xpmTUI2g=xd&7?Zre`r580VHJOw?cdiSx%fF`mgdbg|n@ZyR4*ZuIz0!d`Z>x37(0XuGn?ZIznuXH0^t(a6>~x6s#eg<|{E8j?QDpUrbP4$=Qhv-I19Xss?K21b3|!h&lJ(Q(4iAH>=*1`EBoxVV_Is`V$XYx48?Fhi{Q(9N0X(CB{jr{+>=wH4$&3{wv8+?br{`98!fNR@7Iri+W0Y0f3{naMAgsL{>PP8@q@7;)zz9)v`*$d6$pALXm&d`gv$inmT?_@NLOiqeY0BJiN9LG3Pgt7Tpqi&m*!8+r&ighH#jyd6tM!+)oPwK|A~#Sy(U9x%LN4iF2#R0-3ZB<-sJ4{lCsLDg0(igo&B`{Ld-Ee4O5<zqKJ)3a2JGIXf`B!GbkhH*>=x-}0wU0)td|0-rF3Nt$x*p3E_S|BXrw-_LNG9H)4SY6sebT5}HBuPBAl^bD<a=%5l@y&@%Dj{Q+a;l?&TI!=e%ps8Jg6RSb!@TBY=LH@foH^Qz>VlC+tQ)9|*h@*>Rx&(^NfQWURW}ucUp5D&$+4-}b<-Olj4kBVyImS%l}*-S)g=eLBCe%sn!9R&YQT~Nh&jQi4aRF2GFTSFKs+}XucK{RmusWKumq-xR98bp7m0NTVjYe-njGr6U`94A9SSyB&z>~Y5`_wFl1#1#Etx7zc;FOdB-jL6`RGY}2*XWIr8&pM1QnJ}l-JxJo_mx+VFVJLgQXua4~J7>9M1&lTr@^nS>}{7s%o>LE~bNsVq?R(Cg)S}5#NrCt~ywod0i`-reYLZK|xqHfn^wW;b=?^2(W3D5n^s5b;j&#H!&X%EYhqXl?fC@ae&#CESF1QDwUT*B_Z{<Hh1qPU?R*&*)5L6Rke<I&_8mqd(Sx_3Y|tqmU<w4J&-`sr|+uehmh?lzUA^gmB;h)zm;2j4E42y2(!=ui-a^Z20iQ8V_y#WkBwC?5;Nq%ud=-?-3@VL{n5Q|Sj*nOKwPvU2*|2t$7XzlqU(r5BrH5b+m5L)8JLV2!mM6fnS@>?h`ZE-*#4~6<XHSDIVO3f(QfE>S}GmVjVwaTpp>6$KX`0&NM`r#2))IB__|5fX>O>ceFWkMCCS?s=cQvDcI~P<huKrN8#Vx-V#CN|L(4Mq&re$Wb7H8wNwbkPkY>gY8PRg8&#TI<X=98#`mSlH1bJ$u5dZ)H0E0jP7#t)U3FOgeFcxNUq$eK~;s=w-jYJB=g{U+{RS?W@3?tGY;s6j3V5CU^Uu8Q!_I*NhyjKwIl^GDS&$f&hheT@H7t~t~C*lcr+7q1TrA5bwYK%(oi3^>^KY2b<7BcB7;oRuj5pTKkJn<o-6sEmG%l%_~Cg&ywt&N=Y$PDLnC8$@@F{+DcsEUE9L_;kevvC@o4x1=u)>jx9k56{C$atKLD?x=o1Nk*;0}w}8dt6v)it9pvOROl~D>~ILsCJ#jO5g;mw^@$m#~V^YU;8u$IZ+<~6_H;aC!G#?a-skss-;qj!^sGRbm1sB&kX&X;5s8&x$FfC4<S-<x*<=fT0F?Jc$}#y7C{QOr}EsZbS?={xTp#T3AI%R%#FZs%Kf0<Cdf88unPnhYd1dyb{o^_l;iyggpPn40`Bp-(pXt#kOU#RXLe(nE)M?*0-mbyr|)vnZPt%KVBmc*T#QI8d$BPDIp=f0t^ZlX+RCFJ1^^e?qnr|{osSaw?MZDyc0S~%$jC&QtlKRY!vV>3k}bO$1JFzoFVsbTaMjMHg}mn&7T_pfzSscp^)XECa}ZEnV#sopISuWBxOp?Ij2bV<f{mXbJ_cA~TRa>{!R&Hp>8JSRjO{-Na{lOYH!-HO!vaMgNk6Cng%+*g5;hPYwx*o}h5yyRor1KGKD;a&f}~!l9l}^R=2p_t7#!*$=vc!u4FS&wk&Yl85gSx6&Me)Z(d>Z%!uhcp-8HrgZ$P601kwVc=KPDPB6ok7>AgYD-pUwa{u~T2honCI0jVpA&Q>J;gZ$Omb*ZTawuLMukl!2!)~qf!IP(zOeZepB(#Km78`FvXoCe^{p|>Qf-nWsc6}Z;>Pw%+4z-AlX(iyuT2g0hp;eO}Gozb%8S8e<JRsx<61xiL3@e9Q<^PYh?sg$KPw6_lQqGYjEoMjO9P*1|Q^d5>6Rsc{h+x$ZWEH%cxr%7t<&CV)hED+VnV#<i%EUkHvV@kd5sLn}M=A#txyhMlPlm++<F8WQD)<&2Nhas&rmu~k1#yyF7&jc&m2?yK)%)l@E-jpiH(M3nOp1;x3fyFplK*5Z9$4g|<T(V)guC>xB9TY!YxkEF7@!ktpbK28{xvkG7e6#dlnYOqb$p_}#VBU!pD)by>EXBP<no+<TGI|&i^ZB&~Me*}Gf&6Dm3b>HzEWNBj%yAAkV?`1%W-6P=UQG&&RLhQ1DLN-y(_e#@Vq!|DlNZ2Bet}jK&k~1}x`Vah#OES(LKnbS1D)S#vbQ|CJZY1nqP!{|2n0O9lowTlZ!W|d_u}$ec!2R5H=*NfO|YNSW1CqQ-KrkFBMo$d8o@p2xNgbnngpO)>&Fc2gYc&5CbVO5SWsPzTzDmN79+fj<v$pBh9hna`uY>mR_Tc2DQ9ah@=v{&O>|1HaD{swYC41*4W4ZP>ZdeWnFeT#OWoI>Ws0CENlRLog;nh_GZV=*&mQAuVOWO7E0GXx!OF<sRU$Akc)^VI6pL4%3A@JgCV0B`TBh)ETdJ6~2DQ7BH#qcpB&50#`kLm8*cWc<<I6f%OFJ@U-QmcTg%#KSl<NY%-aVv4SgSLyNda;dGoW<AL){st^4B+DbJsKZ23&#Hvs>lq)Ic|N!ePr^6-`$aVts<ty)kMu4aocWx7S-5Qg6v?kB_Nb_KPBOXqPqG725;8ITDLu1*l1@us&Lgg23K2+j14a!V=XHPy+hD&Vw*eS8Ajye=@r2x0o63a*@-LTl@*JuS-DJgYCr+WzsP_m+vT0#z$_2N!OoI$jD<+V(~V6U)P|6Uo7A_a(6ZooeB%P-x8u+iWXs20vFQlWcH7+9#uEcTbHeJ1leURI}6V(LG4RnASy?c!h3?MII6g-5ar?*90%cl>kk8cbl#)m8KMM$!Y4{mYb+Hk(=9IjwlLBcj@)xCTkZK@NdfaKpng4Ig|==325$K*NZhz})>7?<GZH`n%ea>d=Mgo^?cUx36T^N@1z;s-r$TIO0=bXU)IcgJtjEYX;b3kzy7084jiu5^s;I@;Tif#5g5tTCUg9l|G3D@bElXqvp|rljX)V%^7R=`p7Wooj9Axvb+e5V~ViE#@WcH}$-6|NuL}T2X8-b6uZpv@L_6S(9@L9}AC#}1Lg@0*P2-C%w!imMuhOZT0Cb|=$mF>&tp-|l?Cry2ND+Wm^BC%GAFa`+BAO_DGyZ`{Ez*O$XLKe=M8882L3M|3K<^70Bq6h%&vM9Kk^&6-)&NavjVZ4S^@B~hG1T;}v$D0$(Xtp}&Pky0d#ptq1E+F<@D5;wy&J~(ObfW=_Dp5Ykx%`D;XBkqg1wk>2-Z#Uwe6b&tXPr={h|GfLg3K0jsRb6Bi<>|c9_DT?rizQylU9qH+h%vYrbEh~lI?BQk5=5y*?=gKJC$|yTNkwx=Xy2FYEIH2%Vq~TS;r;2tCk6#i}D!8y3gX_)?7@uIG_~Z-vt;#mnsaysvK@r(aKP)5zt7{2D*932Kv?!7lar1T#66!xzrune^3H<d0?bJ$L4w)jeTpL9hX2E2Ig4N|LaVHx&ZTvvWo1gfsPQIrp6&k!gP8%pP=l<MYp=I2pWDGFsSOFJN90aw2FvsULQ?Q1=L0VC~(&2j@{SM#9LhEj$>aNS{M<75At9FRE)pILnrn-fE~*5WnUphComTUN$U}QIz<uFtg3BtaYC34OZ;>Hl6ym|x{75xH?#_Jy{%7-hyR6Q5$i$_YsD=Gm5(rrk?F@)W}H0KXc|8CzYJEy5w5%p9COddG%I6<YN}>Jt8Y_|G_I%3N833A?w;;nEwb*PFcCnnzi>Rr8maRAOH|-h*UEKKN#z(4@Aqbg&_Q^4Ekzt}%qP#p@bg>HIV~w;4{gVJ=HYrOhFb^-dy;iY4w-fWJ&8SFxn%wMce#H>R8<jyXT@dP(1m4>P`OHmZL2#JU1=vHChfHO#erZErDuU9o6MxHQA12E1Mm}R@BPNbqNJRfLOpA?TOChHkr;g*_Y3@+S#pTLC|x$Oh~zWbZcL+~(1_qo{m2V8dg@jr&<qXTn=5jv##gLd-}hiMM+vlr@Ee67eh{*F>V_=BXY6EIc|(}-0i_F~boXJrk<A_tqn{@6({?iB^fZ?cIK|-*yf73#vvuC^y1yRMIpY|z4V7(5BEO@nG{xUaG@ffWK0Wf>?0mr_9LYZ=pV#sT)`?Q#i*ef8cY!wc!s{`}N$N#wqLx!kTolSC>Egvw8I_Z5ANaU#s!jQna90<Ea6!MkppWjWpjl2}WW-{Vf?prvOSBh6u8&Qg`3RMkpAC)BJTcW!j<eX>XisY_Yv|WUg$b9`F7T{<hEsip;Ia=b)u!W_$-XF8GqZOGhrQKpc4C)#?DYfe>F-Hg9~F(#cg58*%p4S>itA$_Q3?wOm$*J=vA@R@$MsqM6iyQ{_<h`2dN;0E0GftoF?2l_O^EO63{UYgFG{y`+-wFwKYJi1P5(I8`z1+XMv*UI@*{`X70#=2cq7&-tqX5xZaP&C#};)3*92le@KI0B@)N#@b98cY(3lA1@VanO<P0R4Glf`blU7_rR;*h#9v6JV+hvS{57Rmx5e~MrD6`b@s+4EN;J3SZwT`uI6}#gHXDfiEP#^Fk(0mC{G+*s{cPKSaM|QTwd#a7mh!05=GbEf?8!N|pQO+3g4P5oTD52`I%`#nr`Kjc&L-7VYIbyK@rWUXR?XBM5UKqdu?9oApR^Xn|ABLUmlr)Qg!MWR-9AY8)o-;LrB9HtWM$kA5qzM<ehD6^iHq>{26<SJWjE-?Vxq%6YGf7fXRkOs3Z7l#kNKQIjKC<o84MPi-><$$IM&M><T}jaG=|&|htb=W^`Kdfs(CuYJ3=AZt>@*9S0X>|j3Ss#(Weh80{(jbd*-}*KK}Q<J?+!NHN*}|-dgJ?GM;gA{{P<o=Svz}t?PTZ(%zHOJD?x+SAwj-ETbWS+BrE$@L7P`_1{=0xWS?Bi171ad|4A<41z+>hNf>C&tDhCh&j6+_C`Z8=7asi*V9$lpOLQV`t*s$`oKEt5lOL(OhW(A!iWt&Ys7uGFq{vcA=QgRzSZjk!Uy0ATHL7R)F$u@Egd}&#Kt+wWezG)lrzckk2P2cd@c;<y<GK7ZH91|6kG=JaBd=NlH4Bj(xIbA--PS8<`Fkwm-bxvh49*(Y%>{jbZO)_7QrK7kPM()El<cV)C30mCr=fVjqXYYIcS?BS;j9*OTWdx70rO-8ME333x7^|Qz5VE#nRiXc{?xLW1=!au<@uB+D5F-J4#t2^S+`REhp?lno+{V@8-{Ddmg?WQ>)YpC-?3dQc%$T%!_CwwQKN1H5nmy_?SrG&Gs9}81clC9v<V+1uSR=*hP^x{U`MfU!cfe*UfrQ8gb(}pdd|$!W%U(i9ML;4a$PZB3+zVg!)awGqz#%{YaMj~J9;TrRJ7e=w^rO861@whE?sw4etSFWjXg)X(N3DEp;QJ=;q7DUnk*Pgq&b|aWWjo}&__#83|eW4%`jAtASSWgKKRVh_ihNokLn08MeG;E0&93px-D903tEy0u>)7D)7n*8+7A!HoDLt$37BD9Q>-F(fgcY$@=3>GyMRtBoTdO<jk-v4<hUS&897N_h<2J#g&(Wdgk^O4WRMBjO;2wzhgeg)Tq5*q-6D=LpgBkap_)!}$k~!{N^=0+?G#19_kYL5hG!lfFOo&!90Swg&Rng36}_3why{5uXwr&%+9FQ-O`~LH`}*I}+W1X?0x4r?gPGhQtLR^V7Yq)of<fpXnO51fS5MG0M|2bq#N4u@Om$!OpN<1*l?$&?kf*eY{HZIj1x0t?!F+b{U0HgC=N7PT;(8TEL_RD_WF8WP?-!jI`Qi{3&`)+lUq*(nSZL73#Dd~IKT!xDJWNfyIbdt3oiw!PbyWT28SG%JP+j{DJ@@b)G8g<Mh8)~@6qcnSx|Fi4w<yGDup!0=k?t8t)xCoOC<R)XF0S_}5#)UmxWy>~Od912_>!p#vo}`%LyVGvm`+Nr%7LJlpsT0gP#|qp=z$5VnNayLb>+NYnPvkpFO}gVWw5p8c0qaPRe=yxV7=uaD3CsO%#}M1a@4>81Jg?jd1%Qym=!yZZ~#Qlah4_maWi?=6P#qy=jDziP!41-yL7V&oL)e<gf!g8Ddf{5ZvF4l+3KBjD^C;5z$VedLBB*jsDVb5cBl`m050;a30#qKF-tE_SEG+lG>K(MEl81azfIxHt9d;09xq>g0FfiD{d}+%!5)EsG#~^UE~<?%Df|17w1~tAME6->B|q{1g?C5h))EN>+y{vI#Xf*4<QVUYg(|psCL#KFz9`d=BvrV~jdbPGQ0mk}EwT{E=4y_qy3AK>6}NC!js`hWa<PEP;ax%*bz~v?QLLw&%`*f%hZFqebxh1-m%3g(CU<Fm5M8C_>e__x*A;#LeNsJzl{{Oh41GnpMcvaMUxWu@#Zl;cCq0=QioPhoJWa$zw(gkkuH3jcy<A|uz1Lo<PMuV`4ARICxpG1TD-R7Z6-tZ9t1<L+w-W{_Ya-%LcmxXdgj>KwtMK0t<GTvyP9NVxr_?If<6w~<CULAVz?gZPFNu^zot1eGWpp}3vxU#Sis2&6Y@Q4{6@ODMiVkDiY8+H!X9>lZdZqoW$mWF`5z}xhAu!5>^_*T$^r9uN*X^>&f|y_EXxiIlE8^U_J>;b69I1=hi?gP6sLJO4OI~aLzWL8d?1V^}^0dWJ!x&(f3i&2z9(!y>S;Iq>G-7&$-bnuk$)WOG958AF{eFe{6#swzBK;J_U8L)Q@LeQTCPRGKJob?Y^&Z2&OQ2$)qsyR(Zf@Joir;*-W6mUL3PUjTrf<<yBN^{oHtrv256*9qA|R3%<}=;?RX^zG#GpaA>t+ZLdUC!?Fu!_b;B`RZlRucYR5V)R^TWYWUjbQD59E2-?89;AEDx^gfjrW`b@B_vIo0wlQG=rHdn*MLHxy+BKES{;Y{i&pBWoyW&Oa@UCa?W*ZMthW<Y?>)q^ISk8^1q3eDJnnl2`DXqN%U6G_Mc((ZLghr)fq)(EsD{3(27-&_g3N*<t`IN`zjarS%Df{1`~ySH{A<xyo7meW~Xxs_~ry)^LH+W0GZKYmD(~ObiOz%&)HufMN?%OupXd3%EM@{b|FL<Sq3|B1gW8#uc!kz8VUMAO-pDR49VOSaWUIB78qAOFL{;DOb|s12lob_)FOvmh}+i5@e<V?wJP~f{N)7e_N30O7bHhYW?6eDRr?!AQ>TDQV0;D6#p~^ByQ!90WF+iv;hvE1YbVKzEkbPC89Hj=C;DJF3-?<eAL(jcolB$uTPv@djPLPbvJ!{>hEHvQ>JkPvtVMZ-*ws}PwGjOOZlaB6o=RnJ^dka`F*Es8t3rGYpiHA+sZ40<`WDEM?A*{y3Lem53b{6!!gTz&_K4c|FAdswN2J~47qD|=q<qtvcx4ISw2fzO$isfGNT>Ho-SG7)c{J`VsB%VAwA-d!ux*KjpLQykdw=+%r{jF<O5dVR#`5!z^D|=c(m^c&D+Ez+VHq+`~YIhK9o*$1Nkg;q+2sq?f<o(oJs$mQbhG<J(d@C?7Vhh9M~UUrJqjZczrk_*Ea<53B>#3COH#ezrj^rMcH;O!4blJ(bL5xJ0bU7SI2~p?lYUQ?E7Ru^ZvE^`zlXn`3`i?KH5%x0fK#Nw`>~Q{LO$s8ryYmQmH_Sam~eXIoaAK;~?{)GwBh-pzXagZQcC)m%P<3kHE3)Rm37U+EoUS!r@9PRqm;#p;K;^s+@`WfW>y1=L9ZCJ(h2U=7?n$tz;unQnbJ7rapoPRpfqJeZJek2Ctwiao$!q=kn;KOnCrq-Ki&$kpBM-^kf@DraIirY3t}Ar2xnW4t^n=+?{t+7+)zd;4Hz=7aW50P=cT9(s@>H;>s8HpO=7a<+9rx%vnfz;Ei}v1QMxY2o^FFD8H!fk!h_@jwo6=ok!CLBTgA39Hwu+*gm^F5@12}0ImMbxEV2wh_vzqpj4>_?2t+}lh#GU*1i83)<O(heH2;%gfgs|be0lI+<SOkbSm*+C@vg3Dz)^S3j1j!kwpqITsO`{sP6JprO+2J6^qyMaEK5Dg2G{;kkUN{ccsGfu6BK3!CPkpekD)Dl|>)8PGp2>J*R~3J^^`@nEnG4sYo>ZHNs&F0Zw_OfgvCk_F>rBS`EGKxU-3X@m%L+^0IV;4=n7x6nUjetcKflkiDMK;=GGwp7=__$m>eWUDRo7njLJeR$dS#=-p+c+$wptD=7cEcxtgS&APr!R~9SNWo+exJfVI9qz_s?N6}Wu3Qfm$axD=#>Z50GPWYe~!pe_U0ftGy>Cp*j@5w;L;wNwx9Xp9N{X@iGg#iSeK#|NN?<{+3SR1+J;nI?jj6PNTV|kC{LNAwN+#`JG+GJTRk`uh+UK2Q<!sK>>-=r}A#lqw@gB7mp!~Ag;yUVqOk0o|Jz&s6R58rdSNxgPPsro>Iowp6!Po_-DQN0?-l;SeNU(j81S_UE(-~h$Sd=YbCG=lKXktO^QXQ7G`N&UN5HL+w>z@}h3{w<EIxI60Ywmg(P&fG{x>9lE;@T1z26-_LG!aBgg!Rr`A_mk28K@*-bW9zlsTY3AyB68%lqj}@f?*~%EbXB8^QJcXIm23_wpZz5KhnTvolkT6eArpojPYjwe02RnNuG{om8b&Bl;y8u`R%GLme|eN$qiCK|Menw+E!nZ8xc*JhXijCE$%uA7_zk2vWzD~hB9h=;3C=1~(nGC;Clb|s3mR&zOv1=G-lc(IUdmnQelg-<ntl(^{qb=WO=C8?R0bAl0_$WG;5}Z?I$BA2X}}UxrozK-9^-ww;(zcylHeVuG+M9q)ABfn>P=^yp8@<(inuZaUGF*)wWg=)%Hqg6`57K>Kl;?9hn;JWFuuKy#b#gdlt~1}|8Z|-q(5ZNi#r~?S@hjeoUIxV<)UZPjF1AJM@0r+{#@L59>zjm(3!~O5nCu#jz!Y`5?RXDL@&Noy57p!Wy7G#C8dQoC20`ut|zeEQ%At`K67rk03p`&03x5A{N@tv_1fgnZQjyv1RHoV{~s3_&U(nyFs~=iUYk5C7F3W_;I6=%8*jRmm@6^Z(LNQU@OgSXkF#)ymlTpKG_ginp9Tz&9gzF3B#%rcsM$3{*U-h#2jS!NI(t^9M^Exst#!5@ZL1CrpY+SVL@I3NsXwU+Zuj~IzA?50;%bxuH|BF=&e9{zURp3;q;TXZ&%9~f3_%vxed_pUD2ruY*`!E?2*8)!!Hv*noc>?Sk!^sgFOHpyl!e9&1*oXwL2_*}RydX*h&~*6JDToz`Y!EV3PgJ{my#-Rz*ZB-J@BF|h@f3O`2onWL#^#L@|+Tv1hCQWQp7RL=YL-T#v16ND-DneEu;cqAckANn&?MA<Z1HIL%R0cBS5ZG?b&SPtVy^hh#H<lSp^HVz47m6jPtCG8UKZ{kB_dfe1f_45B&*L4T;+cqD4_W4%4!Su(S*e!*fOmZGKRhPTIn6>l1cwjDsw}Z4lsP$?E;?gp~$mxbb_+O)ESU5xv<?2?CZ%MvY^Q@C9g7WMtV;K_8!vsoxEQxYYQf$!-2CuzQSLn>KVerGUDY;`C_@Gd71EgaqJ2589)sD1l{0ZI8eauhwF7QXl(fBn=9bC5SqlAD!Tn`Ojx&`d9+Ohlx<GbO_sghhZ!ME`CG5=ZmlAtHr|sazWgT1BhN-8hp`9BGc2M*cp-*JNKrL9{ZQv%MBJk=s~^7V-g=|AhxSLE{;eY8(F=j$Y9Vy9$gVP2%K=)ro96qv?pn#$X-RmgL5d`Gu@aK5%eG_zdL+t)Wd`1ut%T10sm^GMhrRw5-xXtxao8CW~|&g?TT<>ZxSvNxRwhVpQ>=frep8`7$l%yB~N+C?G_Lp2Y!Y8wuPiBiqKDUV|w9m@d`;H<dqu5MA}Y#Zb1OjOu&mp<}7EUh0@rwAhk+-H<-%q?&u%@W(k6VRx&S$`|YNU{HqS&el8N$79AH<=rol-xR;3dV0_gRlv1EMKM-4<@53WfOKe=D05Y;0W*}+^6HK9d39L!F7<f4UW-5H!goOsoA2%2U<ONu_cWL%k5QZN14hG~+N(4~?H_x8w6I5=P!4_4r?Glbauu;DydA~d!dS`;t*j+j|fEx>TtNRAz@`id38@pR;^ghK+sN_$_5vKMCSo^W3dR^{r1`pkC`fKv^>o7<44$#yA@X>c!HZYLS>V;cUK)p12=wF-ZnqE5|SzA?sG~7Njs)p|@G<&S0y`I#|qAV-xnkP!C&TA5~Xi!4zmx%^+xGba<pM;5O8^C||yOerbVtYkjtq~S<lyV)x0jrkKWS?xX6nAAeV8RnoAOmJ3@+PWfgfzWMoE$|=I0+toT_rydX7_Dhe0Z_s^_><`hs~7-xL)2_rKzL{DJe#IC1u~DzB?ug?hO`MU;F8#Pf;shJ3<j5i5QK|+$X1eSi8t4i)jIXy?(Xq=<yHU=JDz~kMzr%XY8N{F!)i&%+~AbA)*NP;Ra$rW2wtPp;u9pQYOD;Hb6Q0O1mw@D$PPnHHRf1yO*ITPR%i!)VN2`MFfi=g9~uFTD(mDIOs*i9>%^NW+!{5)nQ=`Pa}KHTlKKOD|P&^CY{~xj_$tdXJLstMeuW}H!?8xG(gxeC=5|5@wXW=;!j^Zv&f~l9ty$1N(t8!W15<06z3PyFE{0RqKe)OwcEGD!>Rtiq*6n}F)p}~v8H{um4xT{Um{d>>eyW(CUvUYk&8ClnG$La_)~YFUk!Z%Tb)48lV+?9qos(aC&vla-+x2icqwW``5_@oAIlbOViGpfn#N1{sEql=V9Ma&>~*V(0HwKs2?GOKB?qQbvk#%<$Q0$2y+<7BNN+NS$BYz=LUN~{H40(JD$lh<?5g~c#F2ir7ULd4SY%<pXl%2Cna=5w4F|0tv!7}FWJWM2qr+mr*`T(0xc*Z=)k;+fDH)=05`&JaU%?4cLbQ1)!9YGh%<zHwG@t?sA{<n=w<&;jcY80JHU<$GgG4lBu5a{YrQW6vD=Qi>O)28~<qba*Nq~=qg+zj}33Yew3ePt*vln!d4v@E<J?D*dR`+;{;q1~{0ZDf!sj<+#_bOB^xCtv-DCT%aeF?%~iRuY{Fi$6Rm?oJo!->I-5fFnATwB*aT(zMn<bDT=#3TwR;|`^u%kni9VnJ(>ro*Sn^{9zeHEP+Q2Q<&>o#-5s(rOYLuc?^*lVs%d*jhCiWSI3b3;{yXd_Snr<9)L)yxS4xrXw^W1z1$HT9mN**)S^x%2Y?uIS&t2GTLZitg6ic?&!?DfK~Cm8-dYi9-w%S{pMin0h`sH9EFExW3RYy%=Q!Xgl*Rws_2eTi`2P4;{pT6Cg@x0C&B&yMp(=kLNq8db}ejyC<G&jsS~f0Hs;}A$AHwd`aA4egj}u|t#-u8Jd3$!EKqJJfAPfW#YD1M?r}qIw7$@sfl04nwGu=<Zq)d=z&F;7n1vNNMPgXC=T(M^>9)WS#3pFapSc^o^x{P0|BdDpODF(t3N#Nx#6lRQ1>EYxZr}oCFfdD*#*RY^HXxYH=m8}&VT|i~9d*AnN5M~CcE{3iVY{INfv<0VXxwi#0?0aYI&M1R->CzEgxlwM@)^vdHV)NrKSV5$o7bl;drM88nWhr^tNXfKQX})a<C)EUf=1Ww{iL-0GZVTL#<NJ3X$iXs#7qwxUXiB_c>}(jV#;Y~YEiGFMcSckn?ihBK#9`|1U)m@`LZ#4ata2lmI)KyNrD;Yslrvx#5J4@ttT7eQPSu;#wEptwbo4C>h<A>1g#prQ<8efSV^8t4kEZ*3;7ia&npSfb|(CVb#QEHRqi^10J2=5BPZ2FJ9v8h&nNNV&%2>`F51kg-&(MCsqlPO^}pX`lR1U$<r@qVdd(qusWP1}bbSN#45eE~Ka?Rs2|g%3lGuQ!G=n7EQy=()!Np>af7g?KJ*T2dZq`t^Y)A&pRdzlyDy{1XyN7OqdfIheQK5v*Nx@QoYAt^wEBCvG4{*D_NC1Q5(XWScTi}O6N-&qJniE@gX@=m(t-CJnAakHSBJPs2qy;VLyZMbJ;tXawuu7z#*fw*`m%f6G0u_i>L(@kqr#|#@mdr^U|K)0;3Np-UGrkewLdIVTvd3bkA=}!6&rYe$=>wucX&QEjEcaD1Nf;SkcG<R6E4g8K^gFDYrPaVhKb~Qpvmb`oJOM)X^iM^6miTT2UynK3!krVlF&Dy;SWcL9rp{J%G`YkbN8Eh@bS@)|71^~Mf%hXCUseV{%FktLA?=SdRU+gs6F5!^do-%tKd^+?FG-FFb&!bDZ)SgQzFg9vY-g2s1?&Y4Ef=VYXquqA?G3`Y5)+1SW&%s_=39ME*f?j0hchwGPGfQqB_nwj7@1xTU4Mym7=^S*cI4~J4JtY^axEv!SmR8MMPNnd3Yw>z`4&P0*%u;eX~tT$8^zIdA|VKv>q*7GWeF8ioyvl696z+vV$bxJ;|T4*8QO<@mm=1LoGB+&dOi`@j59wKKTx$rGcSB7M`vPYOtW85-xJQc1)D@A4r`pKlR*BQ%<W9{KMsLO5j?8hY~(@_tZS|UNvX#Ue{nm?>M93gW^ZV-f`Q@1C(&{w31dbI(V#}VK7VK+%H(tN3q{v#nR6yjflTd9u&e`SW9rW@v~HzsQONrigHIZz1Y!s->EGv);15vcoTY!oO~gL6E(4{E3~u-wM2U=V5hFmD*<>%S`T_5VVFvo8O^Sa|m7SXHi?+<o7?_Jec&55AdMeOp#K#`m+ot9eWqJLBfO>J?5N)2LRePt_i3DlB#5-zfOaNbvh3nWTjTIen5xEA3w=J=b<gtPxSb{<Rtu;g*KDbnHU9JxxXvq&)ql%9P9eM9*Uzlhf37=*-kGw74l>L?F)h81e4{>TMbCL(D4$dKabqdO0ReFTf9=Y5k8G2n_rB1Kd-AV#h(u&P(dM9wuWw)$pnu}7xET_PqPz90@CJhW~3g;><Uo<vG*DqDZj6s_gWyPyrrdzD%!>WCL0(u*;y3`*Qhm+1aRv+UuuK&Y6$C3Ewi32cjse}*6d>J?L69!kMC?Qji_CYKo%;w+`HYU~8ys^pds<hh^Fbfu*LPDI8XCgUY`wv_2h`an5a|F`p?ii!Fm-W0mUs-g~0Q~Q9uSP0Q=6n+K=rFh^c5EwtIQMA$wf#9&dE#;eNhu_o5`=P{nCi~yh?u0tzPONbe=q_-BumIcV8-8KkG+{T{`kWCaEBe`+Lqmu^L2p%;TSHb7{W)F+EsM9EOa*C40#m=P=!qIP(u;Ui?w~oT{|uMIba^Lb%@0(SyS4zLs+|8jFfFo^6HWWo=}BwQ0l_E^7#*RybvD`ZXvhqV2q7W6^VqW07sB_eVPrys4B8-X*v)J2-%o$`hJds_uNt#rUj$K$8ZCSc9yGLX)%5pPPOE>WuRoM9i&v-#txSFkPvmyMoQJ1%m?qM_z3(5tYhDcgB0D`%B9;Fa91uIXjY#KsGn=g%ww!gD3I$ApXX{y-YP++?r<#`vVe--E?~6^=pi&A&WH&&Iu*olxVbtF%><<D)Xc}B*=0o{LNC2;t;VeV(;8u~L6Hr0Zg>i)jC`+_-C0f6_#7Lg=j7UxBUgk-J_p-znS>m<r>Kfu)^psj``frYX;mB8lq;+0Xjv|g={b>>c9;Tjuwa+y(}_tlqtiT^LO{CntQO}x73{<-9X6$IW2+|0HkdbrJ3-3SQBFtwSw7qbIXGRolK(spqMs}PcZ_NjOq9;h11;sn4a;s+Ti}Pqph_UPGlEY>8FTYLdaK@?;O`gKv|OV&{@ySnZ4AhKYz3z}I}K5i3>$pFvu-OxZF)m#jgVHzVu|Ru_+)Ye-}8P-2Xkzt(To@o&}ocTfo}$;yj|7SG>))8`rvDW%G_3R;HKUdfJeEb-89qPxhi@*{o$XJNVOaC0&>r`9|Q1O1e430XyI*Y35n1S`eRolJWHBXc#(5f)VRBGW_i94J{ozzs6q%YqTiW_-v0>3h~5&gov<X9I5S(mCN)QDVX~>cI4)K0A#@5{68C>pe*N~gIpVc!a<-33!`Xg-gH5&es%{QoT5Bw&L9`W&l(T}Lx(MK*0(2FrS{De|-^A!BFr>0pd#-3(SS&8Zek&QaZnN;4K`DLvjll$lW@c08n`QT3<It?=C^8t&a|V>!TCaGM_f$MvPFmbZ;DuS-2~hC)l=g`iWk3-1seq)TbSo>r;~EI1@l5g&Bic^rCSE^n>Cm8CYA}nK9MPVOp`X9rwaeZJ=XshMvxvtlYk5916bB?lE9u5gCT_pM&ZgD9G#U;Ws8v)4!BDdvxw;$@{w2{q`Kg5eSpi&X_?>Oze|6CX(dnXHGHm{zjXv5!@!BLv!!Ili0BwzCyW2D_7fot=)WNZf97^^9bTz1Bf2PsvBZ8iGoFrDsNu*=knDY;M?>yiI7?5>z1Vk<v5C^XiIHU+6I<F~DJbfBDtwGo1H+seYQ&(<(7Y^nE-<IkixDfwVjXnoAJEVcz&+jCn(6_<XLMaMjQky_Fm4=ev{SA!xZ)-myJE+0#qrD~iu{5s3z--vfmKUB&@q+tM%=3vco8?TMhBiK6KJ%i2_#VS?Ki^U=r0E0?n6!~XAvD%K2cL!Khm)O1OOnmmN2Qtm7C+d^9&nnoxVe2yY>7Ld17X6|*>MKj|FBwHwyCPG<#i5RPg@KAM4NZmhwBmk$E_I}pDH`^=AuVl{a3>}j(8~0j5@+<OD2mk2nPsr;h+L`tC$CZ0?=$O(x8LN1|@#2X%}b0?}Zj2HA46}^OYva4&z{8xdK(f^(S$iKq)d;$RG~BPMdmBy>L=?25jpKkQM<AH?XUAaMc_AsD&LHQ<%8*U%uPiSZN*_DhYzND59QPMlu37NZ3v;8bs8Ft>J<INfDlg>hKgvL;A5i$ra(s1MO*`*gnt$ykrSY`I-hMr?40Ne%xx4S)r2C0_w>u4(YS;Xy%$k(*T4QO(b@@!)wezKR??NP35b{lY}FvjHP6<aI(ZFZYHQb`D5`zN}SLd7=#jiZ@q}~RRYe6JdfWTlNu?g;M5WWl-M<jM&mw<PPEq!%ppCS)U>{oc~VE>=7y)X=ochHbtcX&bz%>QJ3Hzm`1K`@Ic=#gnuGpMLy~)rv?$VXVqx2zaTCY#3s8>7tRkfV*$77KaOzd{+E>B~3;-2shJ%s&ZA=JcQ^0ZVtS5y93U)c2BOzFE*9udms@cM{8MyyhH0JCDQ4C>>&yqC+ckV32@{IvN$x|yHl*2H&vcPX!OB1t*Q@&4HY=xVjX9N;P3S2;fx_)Gx(@C~xuR(8L3qYCHPw$tU9(lubBaD-vNHUO(HLQ4eTTn8BFm=#iaW6Y2pCHWB+p#MkK5}*U8a(kSl0iYI=;l*|o@)d^?X7J<D4**xEP9tkF<_0j)9UjZ_<IhJIq$viJZ|JA?;qQ0$Gi$QVt;%wV<++>XukKL%X^1<(%z5yy=}Mj8`|viC@h^BmT#Z`2-(sZBqEAY@pg|VM46Sl#h<LT%y4b+qAPL)fq9@qf~IA9ZqJl@(pEx-5-ys|li!}h7skt!2>}4~tF+MfNnP~)G{foX1<5<UN1styEhE^H-;zp0gc`*-feg8-<2Bzwvj@HY@!`D@*@7OfQ#rQ;!+s_bSs5pe2}_815GmXDlF9BJut)QGuGl98`VJyv!vt!ck-oJm>UVh>n`i~g5M4n;2vnKD+rhrp<m;ZZsTX*>Awr~Knza(eI^?b4+RUnznDRGA_7v=K9NB4Zq`_}MMfiiifqT?$(N;esTVCF@CkJK!?19xxyVE43_j{oBtL{Bl6GrggwhO~7pB32`CbM>=hyLq9+LA+p-MUcV=*;JAmE+UtrJc~6>gb=vsp*vKri&4V2(-}+sE3?219vWm;z*NrO1rgi9CJUGRLyLS=1qjmd>2!8g2@I+6}`xh9voLW1axpuboWOPD$<5H2S7%(;+~4onS<cYV%n9-1iq1pjY8555?p`91r*RyKPC`Bh{^TQsqfBV@FcEkT*GPDtMKce9g@?#ZZ<!SrY(L2kG*^8&4co&y1Xj?Xb79|1^OxIc&xp`w!_~M4?Y3oKt<^`S_UIY_y^uyIl6M9|G2t47mvY!t93M>@n^uk7YGLsONq0a3m!m@aMT{{?%49R*e#{#MTrveAP?wolY>&BWNJ}NF~!X+usy3QPuQMK==-yZbe#zE5QD4M^hmT9^G;&fS-V-ryOVI8C4rf_E=M_zOTCST2aNB4ku|@*;O|fDPEBE;PW~=BsZ>q8NGHXYD9Qp18Cy;wkL0MPVPXpwt?ebnw2wNbjP;N8-d<y0rdMmLb`M)&$;0o=F~dcOUGgU!C?aNz6zbZ6Hg4N7y|!Y9?*=s2?NZ68NC$lD{d@MA&m?6btuRC(x;9%B;8#75zc_mKyFVUY1J4ovs5$?ckD{5ufTN9OyfAZyC4wMba+Va6_x^v0;Q{e}`wam8pSyo`UlWQQv~DsMJh;-Fos>$xg%EWo=XjG^f}FUr<$p6w=Wj&-F7Y!8J;cGN-PVYaV!07o$bwtx<sqFDD!X!&l4MRC2+*VKZ3#*rcE#DQWSqB3T!j1U)84)P+}A5^=XS+vkf*K<%2hh1gNOvW=!tBz7}@NV{x)V384ZenbcQHL0gjqb95j_vo1XjJ$*{1QBLGWU=>?NcU}2@WD;8_>xSAEql;-W1>iEnI;`@Af{t#cn0Mw8i@=#u83hbK+NnH;wcA{`}`SXZWEuwS_O5I-<gu_aV&(ZDUtgrFL9ykE8uH$dI{RxVZ6$T9y;FG<acB=^Zcv51=`B*DJ)@4qC5Pm?(J21PAF{i4}*Z@K6m?5~5L`)+oqDLRJ%u^$LHIcC&uobO~)nLY+ajraD+N?VIiUC^2hR_bZr9ynFzZ9Cdzin&i(fx5DxoQS^!U3ZI@y3xUE21`_IN&5VDh2X@fNrSId5t#AW^GaVXY>Rgr5W6k{=;pk=BJL)K_#R{gw%zJR#O&zSpyo8_r1R21fAB(puM(er_?BY9<(?{vJnk3PG0i9r0?_~+E4C|#=PDc@%~Mu9$R7_Ce#5DinR+$xKV4x@7UPT<p_MSc+aU0-Dc@Qh=N1GX3kCR$4f>?febdx<u#-xvLww+#<gV0HNm8k_jS!cDD<H_tV!%>GMR~;5IxlhIY4<<K8EJbnxaI4Bq*R<Eub_5h9>!ND}VkvluO%oSxfy8NI)P?b=#q1cnNTYp;Jm&1qfepMrWr8nd>ahtC*?oJXn$l^d<MRqIY!<qtP7-T@YU%v=G=aq?~AJhcjPk7P$>NLV4C1-3y6$gW*FU2<QRcf!;CSvRKD}ssuXbq2UM<X+eC#h>27ne_lmA@0bC4?#yG^4A~gMIkT7rVRhU-b|!`N6c}!Q?gTyIN(~g+a_*3UKWE<zP&4y2<8y~K_>|o_bj3KvFF*R?STMOesFv;;?$bUHlr(O|<P`zg)~buJ6$*?ifY&>|^i#N<4PiX<SpdN+->qiW<d!$alGQnx(-2qF9FB(BXKxAXG!y_eU9aE&QAwqqTpl12e4K4`P1urt+-IzKoT7Uen$Q6D4Z$-g{f$`-1SmrSj`1~<vv=}?fWrff4_6#6hCcnky_67^dsv<U?81Ox2HKYL;akl^CFbatfnT1&V@RlDMar7fFb)pJ&{_T^s5pR{@4)9Ok?6j+h?pndt}<LLd%?~b^7=ap=;vkjA89uR_!C{viL4g=!jSySLo;;0Xq_UwtU{p4{T}-ZA)oV_nJPTN(1iWUv7-l(>6u$2<0d*LUqOm48IzW~;ZZvyi%2v=oJN3AJ<u#J!wR)7OubB@wx(!_orYO>e^Jhqp_LTTMm+f0z06-?a?QD;I0(#!*N3GWoC9MwRj;URSF*bvi7e8P5cPrh1M9ihTr{pNkH(^&Q`*XaQI=RrOjd|KU%hkX##as{dUpR7Ih~|Q+;L`P@jj*W(XJ1FOon`<GQ&`D^Z1dF=vJm<d4Pu&jR&0BIKRCqX+%9jk2i9v02Blm2BKVzG{4ZqV4wNd4n_rkWTwtv*huWYubU4eKQ{V-6;ZRc&Xt#}d9I%w9-hknNO|1o{@_Y9K7+jfLe<C57L#1Gt}w#KH~;Z<-a8bjl3r{3Wy&)n_<6G*C^$1v&|X1O;Uw4g@9*5FZ1iRR+L!-)4@w@^nx4|@l-kkmkBmM#CT%hskQfoC8z!p6z-F!6Wjl^gC!nWrVQ34aMw>9KQarMq+zRnonuSXr4&dkEKf$|uYsmTvwggAp!`t_2rxsA1*ApCNHkk??kNDf6xVN;rj@|CKzxK2*``7>L3w32)F?!c&>XsG1)W8u?cNGQ)H-%foj#<WYI$JhAhDQ%j6Hc&sH#&{ck~?47E3tbvMAQyH#zY;6Z#c{~z*%Lg{c|1bbbBqWuhX{>Jz^=VnV@v^9j2mnn8EbQX!2tckA_A=e{JMrCv}}>gVfPC(ZVPha1xhtNQ88v^02&-$%B<}6Q@hZ<%LI^1%L0=o`{KBxLZn4PP;tKcBx0RA3#9qePG(R$(Ac{oIYY{09R@RZT{DNVrq~6;$?sT@6Pi8f47duACbdjUHF5&V%{OCnrfdnGKfGFtdWJ#`K27LYXIH4>4Z>2ZF_{QZjW_?uSSlOpdqVNg!k(Y>(>ZdZ^9d^17*SLO@d+YvSu;!rZscyFTyZ1fn+AJIhh{b*J5RCGK0=yIEdw;FB+O2zxo&YIvx=<Vt`$=qG`l!7}(%!g7l`9&<V4hfs6K1CQg8>?1_(0VZQB~zcEQz%g!##X<k;Pq|MOD!P0fh&{X83Y%5G53@I%Xt9bt^;yeF*`&#%8-xcsU6hdl~v;OiVH>982&4o%2TFVacyxq(Y{YX#(N#=Es6tB#Wm`e*1M95hZknvn#P5p!O+9~ezZswh|eHag2?e-a-`2cr*S=>u`{t4#Zj_^X<kq7Ub><*4kI+<Iug??zF4pKNRG~~|aeRu?x*IofkQE{g<>cX*}_{<L>14%t(Qy?Jdl40ltU0PY+AEo65vObrRSr8p9BI9C+C^fN7$#Ev6`9fr-t|_PLhk*R!5Nl*ZMy_%wWlLh@W~*`}$5Pl_u+eY)ouIJgE@=IYqGQ9F!}k4Ynatdd7iq(1uh5Iy**IM>9m{0|Q~uI8AFP}looqOk7sFLMkUR<p(N)xP9Z{f_cheV#HzA$T#Bw~)`*?oRRzYK0kpHN_BHGH9l~x6PrKCc}D^^O{yRd12)B#@v`zF?SM0c3v&WcQCFRQua=qwZkG2YKB?K!+5Yd$VWUu7v{%!%8u<KtxBJt0caUrH4uQ&~YL1WIUOB8#|tf%+oaZjz9Kqo9Nu>m>Prb3sJIc(3%`Zu41r0cefWGKB?cdrmRSfI7rM+256uN3JJ?=4FiQ8|!??#@!c|Nh2}X*hCs7!^e<MMrK*0b@dF5YRyoK;P_k!CN+uCnpgdF$<xcjWmkq1yHh`(`^y(|3%7q6AJc$B^O=66%*+_yJv_8FYqVY7L+JW;a2~OE9rSp6aI7A7@1ac-SfF@Sgkjm{sB=mRh2kqwKx;b0=4DNzBu$g!ZFyi_%u0B7a50J<a*5PZvf}$Gs1XA$@U5f8h0AQF=dnVj+`u;)%8U99T7m4RUa*BbcJm$kG&CuVu2{HEx4Ff|NGLxT&_VfvrDi%WUw457e!Yq0uUIes{VQ5nbW1-Crtm@U7E~Jtv*K46<YmDL==Fl%vr`J%NoPh~;cuHpfD9!iEo?u!6o0S40|tkmCfq@pWV}5eOy~pDcmQF&aA28=%rr!hK?LB@1@TgiQds0RHJC7=WcH`elv-m(zU{00Cf@>>NZ`aT^O9Yhl4Z1N6)B`5J}NUH8G6Z00Fq3@>5~6Q5-rJYkl3eO__K_YE|$uQrvm4J$?Fsr8yf`^KG|+?*^dM1u4{&YWDrL>o@OnLlP?>apl|=ME|R)eFCgy4BiPW{p3A_dDCGZs6UoOer;?2zmV~}4KESJ0UA2(+x;sZ@BzrXz6HzGurD-tTOd~RU-^I|~WgUW}m{E$Nlt=M2UizHwobl71kQ1cl=u@gp&^sI+kX!HCSSw__K|!GdJdo*~M1O<<>hsgNhz4HJg~3Xr`~&l_E>Ydir4`Gay&Tlq&lZVVut~#e!nb|oXduy!`tM@iFni?gIn0l&Nw6c#utG8^6u@DXV)qiZK&6+<nSuMdWkKMJ#2ftc896Wp(!-~ai)B_{Sz>Y+vfgI!s>dS7SV+ZD?$Opt`W-~$mgf@=Zj^*=Vi3XvKo9>$^*8F+|0TRM2Qvm}Tg$Z$gpYIUxYirJSX>l#4u>GNBmyu(x5f1vm`=tZP3%(z7(4cL?3_f1|Cq-|jBv$&u^!}AN}xjvWY$Ty2G4`r>j2E4mLkC&WfWl0zoUZukc;|USI!vTLthfKCM>?*@B~n3$fcou&Krj^#15~tLA^qkFQRI%*oUqHw(|ZE%jy7RQy_6VS4OgBHnML%Zc0<8CaHurONs}jAI;4O8$9ALa?Tc4MR-_veHbg9kYDjxXGM#QDjGLsJWzgbiL`&hNW6rq3>lJvH_O19(Uy-maoV@wTtvGU5aqubo_2?9063!<hWj?=w$zz&t}9*F4aCZsH5m9$`a**^x>uPAMnnyXZZ6`e_PP*4p_j^8tsoZ^_ts6s00S|-tdmD3pW!0jY7pW?IF)OAnU%|1_*$YfEFL4vqtDUH(q&MiDhe15y;cV0XCb8rcN??B^3yoH?5_zBk=zl!Uv*3DEqwOY^F9e=K4Lo1q46?IC!?&QLs6Xt3P_1mXHt^eARgpdb&|BdS~wDkVKuc7X{EpE7ENP5`Xk-DjI#}HpCCRv{C%@1?la<DSxrGDc6dh$>Gut<cdIT-wxumB)dz@u_?NWZSJ9^r2+8)OQtWzd0Jp8*k3<y+nv<_T)IX1-$MPyJO;!SkoAl(x8If4+0uJ-qBGgk488o)a_CD7B@fNaS2uF*p5;3C&5&Q-MZyfz&D@?>{|HR9|d%=4wdch7jv&cyaWauR8Itoqy54|?AWrn*|RS-dPix?z*LF=I}1TdF0`UU4T9@7vZhDf1o&?-4ik9NyZM6|&Tl^LxwEBv+o<suVRMvopBm!9>b4@4V?yjCFe!4zcrl@yMx5V8W)Yb)oBTQ>B^cdBAAC$^Bg<9&$84thSEE_r^V=+_lHA7=*vVOf^vVdrtW1ZI<pIn2Fl9H#dQ%8boXf&yIc0gy&CNIZ%k&>8rfm*Xs|dE;O3IRlI`{rouA^j^;62UzS@@?)gYIf&6Mq7V(#{rvivSMbfF&0k94CT6J)CWS0{w2kcz1-jlW^kTkzt1u(^dNW|lSA^I@baVD<5NweMGwzlJU-^%VgBhpd=;+YL)ecWsqb=(6GvMyMOISgwzT^cN7I23YJdnX-TEPW}3MNlnv06|x0v}ekukg;mbt?HESmh)GWHFUIEm0|1LrBo2P`r+7cnk|EH)~j3h!{UQAUtMUm!~}K)+vj}GJbrSD=T23LMB^`r1!uGyux7)SlqQh)<p;k%y?@=_R69OOB_=%p874mMZi*M<%nrS6NDI|SEI{#nvni@tWg>s&O})9QVJefvlcP`aXi{ZyxNnp8T6`EhLtRu2{gCQRi%(wiEsG#4~X`^Y@Bdb*5jx9fc-4`j?jt~7^N<XWg8-SWufF&IEV=2Sfq7DtLf7cF5U!`c?OlI9{-p#ef-mOmCz1$AN87RJ-jzQ+D3zgB=|)vU!&nd<p<=zRMP{q^}*@QPF%@Y#Ocgk14>}OuLIcd3j9n7fE%M!--3}+12AWgqBycX+En91!<a2~z)=H}w?Gh89a0C2o{AXmetXMFc*uO)Gv-4pzUxtoZ>)+(+D+!8f`C|<xWszVrI@EK8`E-FPk|4FsimFpp{F1pZDf4EqYxC$=7Pt#i(1eA#zoA4j34V(F<S5syCEY-&@R>hFL=A2WV3Gam+QQ~%)&Spa-z*UFHAZF7>;<pShhMX6)|st0!fsQ2~xUnL}`AvD|Q3;_7*Zj1`Q2IUMOs^Q2^d?`S$U5nf0CDbI5PWa*U>!1^hLDDdF~};^0K^EZ6pl55(6!f*B8uvfv+NDGgr7*zUYO|8`XE1DdU2(Nat>JeJ6+G8kHabt!2njw{8elOE5vCQ2vH9|5>mn3HRHKX-q_?AEzmYec%mDm1}7b&(Kgu+1zHNr7jUD@DkT1@r6M3qPuefaWiCj?U%*l67V&hlB-ykrl0YQY3(>*@`?dWXm9)9;RG&%maN)enovA<K)IR3f1B6X6cw@Ct8Sg5WtDp4$Q~s24C=&ZbY?|823@qhlpJOpouIxZ}r3CjVq>6yk@mLWJ<~VojzG_`76Djn<(XVE`-Hp*2abLq`5;>Pn6_M_Xg(xz%mY06l;L)2K(yNXoeGk?k2HX!W!D$eL(UL)twVj2Kc89CvLHS94YLU*ymqhc!KLfByzNN_p4co`g8+DDne{>e3p9?!udDlW5fHgfSg0JO^l%Ci4&&(cjKB=%MW5Jg`EbXL~bxL(%+@Y=zv{5w0jII5pNFzjgx_*d#<m3e4shJLe}OXLMV{!dgTcfh0$d){y7j)Y45YYrM-ARfmwn3<aCa4{e4L+RsiHv&|+X^d%wEz07m;m0%)BCA1PF3L{Iw0`*ra-^XM9#Jn$}WwKL9#_k%&|Mp9u>CduP?`nbCvStuyXzKM<45|~!6rcE3Gn$`>Tx=$A>*zaF@745M5eiEOYU^(<fZzv}0w4$><Bmfgj9+Z{Xn=1`eK5iY7*3^_3G+ZDn8J$g@P)Y(iL~{&s89wg_Y&9#wS1>I9Jsn|j4t8<ZLVd~XHQDGFOc!%Ym=*gOtL_DV4G@ESLV?c<8kcjplY|$v0Z8MD%3w;EQwGxiR0a}d$)SOfZn}!nggoG^c<HA0I#d$%b+gS;MNL6Q{E7r5OZE`02}Hjs0b&cM(UF<Kn55vp{Z+PN1yrA$;FO^aI(l_S!Dy;{RAP2MuZ_pb%kTNKmUvQr(FCRIK6pMlYOb5wl<r(2w|2%=%b|9TS`>c2^nnndod^J=QrI;AmHmI-_7`*@zvG&x)fJ{L=RHBpnvsz(*Fg2H{-rkqI#8>WZt=vx1e1(q`y4<CWanOeoHewKe3EiH1I{yz@84+!x*!NZjW3Vuj0^n=_?jx9xJ?iW!2JCp<{`OMR9$P*PE{*TVsK<LmKd<@$4uAx)(ZyuELzDlw|fBXCk@$}$|OQv1fy>0g%*gSC)rlJ#lw1H+B6*q2TA6TU(({{$S}<ROj3ihg5?S<Hj>8grf_>PZM)#;_?9uY+cER%tO!>R0(!d?yXgRdFap{dW)m^qtj&AU{Nv`rD$x9PkxaF^S3Y0WroMI+wOK9S()9CxdCH2XtxSqSd<KITO&clcl@C+_V?hR|=9Gw4!3jQd9Ov7s1iAQD$FP)OIao2ygl@D6!PsjSrP`tEHdoEb1>Mh~uBsFiWX+FgNtD{kr4}Z;*EhutXQU8`R1v-WXJf=%0H7i2l@SV5vM_FFDm+ieKf9at^F|G~R{<*_*grs$sA(l@$GJsXE{L5VZH1V-tqU-Sw-~tw&{qE~+e~SKH2)QJcc5oKXl;RTll4H^k^f})9;Of@#uU<G%#<_Yoyh$54%0_Gic?I?{;DYu5Y_SvM1L<BN^@*UB9q{`$H@CCq(i~|kU1~*q+aN0oVqZwTB^8gcmHcwFgmX!OCDQ)Xk#64#xFnt2i5aSie!78<wA>(-!k@c&|EMM{E93Wg$N47u_3M+nYSS!>;&4LEF-433oCMdgv(r*xt!#(Qg>au0XGbsvR;Qtl3`*Y4S;u8R;XUM7CpoCaAsfXM`{c}4P!ihJ>>_~n?C}|v2wWpzz|QuwoTjbh939r#gH)En!9N&U3~EcW5Dpbl*5JkM5usmJawgOq*@+^1qbZ>;w2WxLD{#maT1Kd3&!~c(DFW80BZ;Kt@Xk7Ew?Bf6cHI~8UtF%G(QI??ngbdkz^(LpXWFHNk!$6-Ol?&27_$X*!o_-&IHK}MWYX-m2r`LS9jv8TZ+8M-SJ98GNKI=FEV<7FZujD%chrMa!BAMheU&-Xe`Gw6&*({xeXsQae8I#l4TyhOM{LH(|QB=z)S=OZr1wqfG7r-5bbgTEU~DhA^<vyA$=UuIR?@C+<&;q57uKfFe__~zLp&#rAg|io4_SR#FU_r!6C;JXSGdXnu(?`^C#Ff_)8N2Y(>}xp72=^(~;D|*dEN0e(HB47cRPy_d#<wR5id<9Oog1pyGMbzJ@X|COF#QK@9j##Oa6&;HEuzHzXK(wooT!>aCJYpH32)VREgcB*r56`(<_gAo$DJSG}v?ui;Q>DYe16>Y$R~-xR4B#`ch8yUeaWV!|RKN_0Su)7r|Hl;CvGo325F^v>g1SqLqM1VWUpv63cWBq`1c+WJNR?J}L`PF79ef(uS1_08?SyUZ#LOz675Vv%#jfIJ?95~Gun_0{tGKwl+f8~_WhS<zUsCIpBC6o5jnp9^?;qprhqh}>K)EFCqBt?)4fS$Ss0M$g2KN{J}#1W6};e-#mJLSI~bae+7q+E^F&8?&dmcXo3afO-HK=2}GzGN3tHY$?9tKpuhkmg~3q_k|Gm4H^iv7km}>`K`@BZx(3ifxmm7w@kSCk#etqh7A1VL$J^opj`L??d)2`qyhU$NI`zq%-6EYb<}m1bjh>fU6i19{FM@j?X6~1Zi`OWz6MLoQl~fOrV;AF1}kvRO-bx}T{F(Q&AB8-q|L%T(}Dy;L9P8zy9kjIE?M%8YsRCSa$t#Xh=$;lVs($w7-@Xu<-g4(ke`Qv6x!?Td6$+9XRM5V3)11ll=OqRT^E5#JdeQF(WqdZ&V7+&j45la9Vme!B7l!c$!pG0gw(ppRs{L<6Cew{%Z&<ZEN?#5j&sdqeef*MMsTH`f;98|QU1+-G)NoK5|iQFt#u^hNd<vB(a77KO+v9;?)U<H%~XAJ+7Q5vEp)y$L5p5IrA?cNHvG|8kqO#Q3h4$S!Yq??G~T%2fTe29(MZ;7TIqGE`7(O<mk8rNUU14{-pAiSnum8>p3;*{>^vR!=h!If>`(ziwJkp!{FN_3&htu-Ld=Nx;gz%b4vLD+$;fE7_yI0&5V?iHOH23I`*x|UPT%2#jIFOIb0EAww30g)!^xzoyU~FsT^08Z*B*=FxE<2psh0>pbh%rNSl;}v^o>MR?RWPEylLOf>-@$V3!^u>@Mx~gqn^wZK=Xk|5+@Aa!!2bpt!4SU98d&XfV~VWAj^QqE9Wuyvh#^rtU&gL*5c|<-~vA>!$(P9y<-IjvCS#0<+up#G-lF=ka@*`Pt*)AQ^d2K-s(D4um{LvsvkrMoy<gD?H<L94p>NeAUr8XK5Y=NKmxUIq~f##j-@nb3@@NXkdpZ@(i>5qcN(qLXoH|vUc)kG&vibbnSnezK?M69_NR_NJ{WyZ+;!G&vJbj)7d2#)u*$m~uBM&$j;~tTeW7$z=okAx4dN*e8jyEtOtc)thSRSUmbk)C_{SEVd$R<;{t5ZCjm1?EcqIM&F8|5+x&5W=|J+^x1YYRp&4mRpW^GOkVMTyCv;f)47~{o8q+@4#77!=C#6<^%RKYu0B8k5z=b#Z%^6sSHPueXAOCYxRfR@z@gZv>C!Z>Q6+cbIahmJttaJ_7R0Wdq^YKP01#9NMA=6Jw3s&bd$d~n>pEK1?J4=yk36azmDJ0KuMWh3kgfR&dK>uF5KYSjuRT4Kc<fW|eEvE*Z|9w4DjP$>b=*<;5DJ#%3J4AoWCt&K2e$od~C@1)BsMa!-6L6#{bs@1zuuL4#RwNY4FU^3`cLyw~D3>F3!bO*00D<z)@6TST_lIE=_3%vXKV-Bwk8?F41v4$U)={VkAFHO~D477Ps&75!qWLS-?b@GNw(xh_lU35PE!l%@!8CLpG<o?{I?)amq2H$!awHIkF>ikR%HyPtCuVA|MOHcGlJHR<2jl!(yixS$U1gdMD79uv{HLiOq0?x$eG7_KzVeuL3H|Wz6wiUVF3PT7Yomvbs4Q?f;WiMF7h5W>12S>Xu)2Wf%cnr`%2}k~0@_dv%jp`%{a=Ei*5mm!kuJ3gq{p}=gKewMfGe+&tV&!huaWw<5^c&hSG|;ay7WL^Wl4EsiWH`#|%@s-<;zmaAqc-Xj@TAN^(GG(gw*lHo<s!t{&a#$bP0c7sOcY>XhZ|2qXhyRvl@o5Lf5fpdCx(DU4IuM<dp<o_W5}T}{>;#tg>I9cBL>mGm*MJ1o~8Jvs<|OS2Sr)CGuY`z6{tn1?=tLQ9sj|{W|cm--sVQwV(kvnv-6Z5WEBdLX`wc5Q{UbZ?(M6c&4A4iGfxseVaC7~R%j;{aTsx@$QoRX`QQf;!8}`R=B0oupP08yPF4<5&syF0$AgPlsnkDJ8M0UvDTr_2j95g-6X>UJ&ujfyUX~#>M?Va?kEV!KIKyya_2s#El<9;T*W#^z)@|%|qt~@HVHTi(Yg@%g68SwU?=7s9xDc#uJV#O(q(0!g$ysw>(jTaK$_$`5U3Vd#tbF5q<1KnLAhT=OtZKF7pQ+gm>!MEYVlniO4*B%B+zw*V#`b{gQsR1~kT$?=k7~mg044#6!J7MKkBh`++k$>-sOhn<f(q`2Y+{=+N^8=SxUNwYLlZ|pWbgcu(sd+TRSExivZH6nQD>6;>^v?Gr=rVE+C7%xQy9;(WV_BtY6Xr{i@~*U4G*WofXG9ZB!=OYdmVc|zrv$B-%DG{D#P$<fSza!lstH~k!$?i5>zjp&temr>?G{+;9{K${F~uA2I#g|pI_21NF1#R1C|Tvi|)xew{dW*DtMG7;<jl6$FdVr^i1<Za3Ma`Sp34<JEl!akEoVd$H!4D!qeeqaMCC1m5#7>9%#|>m7;Gv9T*<61|NGfW*ukk@{E8#TqFz6dF2T-U^_94jibTD6=V$p)z%+I0#Rjmt{w51;IC@2@|GO_Pog$W2L0JjS|Y4zaDq^G5DYk|#0!tCB)2x=5b`EN2+!}1R6LCyEs`2ZD8I;$62ecFM%L>{)VQ01bQ`#2Pz|)viw5Im)nbHjZJL~G!Pzd6TPA-JP;b>aGpzA6JM*t7s1^tbEZBUkdYCC1QEhm1@=V}MP`B$*Rzy9!t}>->JBsRWnz670?&JqqY)-HJfne4;T+2_B&#5q*pQe|FFC@f7H+|VNZb?CxmNJCm;OOM2zUox1iK#)OPTjgdotP%nx%+$7-~@3}V#dj}WoN^NXvXJEK9dv_!PiX^+GY$3_L=vy?rcL0FPHYdth-)2hPrA2)nHbiNf|c&OBB<T?RJ#~a(I4AS=eFmy|ZB3)9v;6Ms95nl+To}^jq=5e~H)(_w&8#RS&ObSZrN!O$|;-wLzmAJo9z*S?c0$yJF=&B=JZkTWl{ROjIgJZGT_%JY&HN^@LqhF|r$>vL3EyTeac_4>lJsFXxc+^9SHR`^HJxYK6bAK*G`cR;+6^V$@w;17D}Z)zI7pfmUE5)pjFq1AH{H?joIS4tv>*eilf<e-88^n&3p5r;iq;04P0zlk&2Jjgx?a-UBp^As$BQF}C`drspm&AE;nn*}j>k%yGwxabnp>Pe6q|qCX7olGp%fFy#_Eo>ElkH<NAJ%<LZ3Bdu#K%m@qyt92oSY5^{D5X>3*nuIS2>wDLRF&n<MiN)(+i*&zP{gfOdl#M~hp;~khv$0d^W)6zIwSk3$ZYGE1-5~2(z_&MapoxeQMpv06!EXv_#>$}l$5(7b5e;GU=#s`BZ{Y&m@$U^=#OprW|5d7d`2_^oErfeBk#fB90hGZ>y`<CK2m_>`=Pg0G$I0y_0Y`|?ic@a2`jTwui5#ogx#PJCtc{8O$eEjYK>FHunp7retdAUz=9p|YS4J9kFcmrD951mv)hYTYOkCNCAjdo(<;?O#aD8PgBQ6(59{<juoauv611<qQ9l4n@)Iebv?bk(GXF*RVS-!px|5|>Dg<sMXe8C=_pg7lE&~!w0ZGwB2Q}YwBu6Khg(x85BFmvL0-@iuM_5E+Qc-?AYPVexGMDN(@0Yutv<SnO%o6*8L;<4{pWwM;(#_r)CALv6%PkPr9SBHp*WL{#Iq%%&}019qZ|DG6OT2v{YhVO;upThl{U}Z1$r8lR+%M%+B!%8^X61$DL$9K348ng#Qy;Q(^qrXl~ji>jj-V$0p?xdiJmb}xT=_764vI#eH*QJ_iR-Do-LRUl9Q}1jtMHcliLndEGD}e^8q&DT**Xq>}t4B)W^5zHuo6Q7xi!RETPSAiSD_O$1={`R8ewqFn>@XND(qR`I?Z8eHz-RgD4=H4DoTh}Q+*SIy3qbj=Js?+)K)P7Zr|U49OqNej|Alu1VDjH@Hx1zV5-iBv7*ZkgQ@+@1@c`k_7M?$yPS|?iRApYY7=&4dd_b#44@h&x#&mGY@RTrbPNP`H1Ki~{rne=bORT{7J-Y-4pQ8OZ*t3E?x+ze8wlXbmg7L+M{eA{LOJZ-uFJAX>1wHDIw&kDD@~5ZR2@YFd+5eYjKm(MrV86;>Zk74-$Etl3Ci*7yz8_jv@*%Z{sSwB~1PLR<`d)i+ny_naK?OtJksIF4BuUfDd^g1e71iw?<6l`w{pS~g7^EY6poROm=SQ)e0SLPoYeH?wdhK1~vIS?!641npMrT%lIZGK$l$^<l9m;CG0@J=fb8bmWVLoJ)TA@KM`<AE=D^hE&l|@1A^N?|^sG^<<V}&6CVWuTCmj9t!0u3PwBo7AqYd&Uy6ipKKU1jF?Mg1v7(ZraI9MOU!6iwqDo6=*SPe%JUv1m2MF6LIwCNi&#h_gxgFVS>3SUb^(R=M*~5~|y#^~D6KBis7K1nQ5ylMp7&XOkF4G7{H7cxYu&B9ph_4G*JY_#G&o=3W9!t;iX^CEx>k$ex`|`nJL?VF*6pxj~gbG9NJHg^?=OEz7f;A`6#hEEhHPpAIzaIFC?_ru(<krLK8I5OicE=srBPfKO|J`0ZOEp5n9||FD?TbX^l9j>u~5uo4|+q{Cj`L1&B5-zqVM?)b1-pnLf%n`M1zI}s7V^3-BcQ4blgzSKED!I^K^GE~NgLWifACbN72ng_JI$8ZTG1iDF9xJj$p=z^M}y+pI1N!EO=bpfTt+-re~7F?Wq?p1*Q&w8(sQIa3+W_~sm3Ycdtw8SW%{n`ICE1%9ge_&V+12!~*fJJ|71+5gQ87PU53sC~jYV2643_^{9cMJx~sv69NAcX5w!%RB==zo#FpC}7%(4pE%^}ak@LQT^Pm@7>J{SwtkCg)N*9EAeIIGZL?N9Vbynd`7c@f9QawI8u1eA{q2A3Wa{8N5dYaO!I)SWw4M#y-xvJuzB`Mzm-l6}e##lTT>a%w7hM*!%8rP|ns1?vAA@Q28EpntLa=$h<AT_DFLf2V1UuBHX-G!AKa-*c?HQ3#d$nt0CwE%~Zh%r?pVv+kR_lJd$8-Jr4BCJI+4w%KBv*V`WGn7LV~oeTj{*6G6hu8<0v!m?f+QV1D=VLJpk(oW3y)^YHzK5x&7ZgA`Ja|HuZM_-r>VylQXG`<wZhIO5<BS1iNFfjHq&MC&9rj40Kq>Wkj^T0-uL(+!9_LWXK{3_Mv40-z28b+36-^Mel^%{L^JgGPuFE|GAoBB$u)P}?v1uVx6Y8o(0If+jLDm+}At{Ch(=wbenPQ|3)9_HOkj;H}eM8Id+LZd@L#RBio>#o>BWxSeVlhc6Tr6i;rd(?!`;9!5tEiy!dCa%C?mlPf^>(#Vt@tS;<Cb*0`B1+g7b;{nfHsAdjTRY(?htkPC5lboaW!a)YNz_re-RY9oJ&eOk0im+jJ#Q2F7D(1-f?$y~rpwa*&bAGA8Ha6J=$yYEaq{Uu=T^BUSUChba@-kI$Ava-IJv_%)uN*D_xTw`lS`ZL03_@Fsb<gQK{6S$;+F{HrH487@W++(VO|4Vg6*NZ}{K`^-cp<XoSN=J9C?Ll+QC<|;t?PxWv%n(NXBP<^eFnk{2#tg!tRvnRpz@5->h%Kt(uQ|fClt3;jk<*YVIMJp0au$ekgy|c^}ezQY!DOpoAMzQ2y*p*$PSXm#1E<YOR>)N-I5^lus&qTKE>f-C=-7lii+*U4`EGSQc)QjWA)?8JPT4@c!mU!Aoj51?cvyPhKbXOLSYkb9UX&u=2p~M9;QF&0}qAR66&tpL!RFVh5vsys$}BEwDVBL6sck>sBy9nD&hsEaj{F_3<8G7MR#F-&*pL^POLR*!LN0PM_NA#IT&SdqHTUfXjhMK3^8Oq!F7}fAS!+8W&vv0&pFKI-xx`me~y^VZVbv@RARH>eO1I1gmb5%zes>C7$w6nq=;;|gq%jrtc9?G+51OC)cLuTiU=RE`NSqWt2%{OJw4P1$Su*%6ypA;@>a!_)<TCcs($%@a=~d9xPPKx8b9tQW*B3j{@5&FD7x4V9mFCxy`pd^1L4_X%S3zv{*DN$BBOtmC_AveM<AvHYN%TcJ6n`q-{;MX>gyXai?(N;a*z83lJ4<u983RnNsRI*Tt7ZJJO_TSJNfFIIe0j^szkcDgZVZ&VaL<MF*xpr#z!z+o~*j|nGX@CS!>vXd=MVphgDp*B7?RZ)*+9`@&OQ-M2gXYg?LnulX|dN|NW8|$`gX;3I|xE3#)KSjw<Iy9bZ3E*Z9ZD&mkE0SRJ{2lrf%%u=zf>qFyF&vlLXA=NK2y3v_H%Wx)FkD}Po%w92RA798-eVkAXYqk`-sG-khd)JOp%txHRHIKF^&c?AG<BMec2ED1!sAIJ`KEak2&5t_qe-1F8LRlLA7H=;m7x<wgI6X||Rq~1A(Uy#3EvWNZonUo-j<@rCUdBaJ2s1UCzv|wJw`Eo+%_y7YIQUbi&A9hIIre6mj&k>g%4YnB?Zqv5~CiFoskt9lw@OIF#(zII={UWNg>9>LY1|r=ek7q}a<|Oxg&{j;H3&FnD@1$;ROkUJBz)9@+1E1As`mn5sPG8MoK!>_jTKLmqUkb|txGL#bU9pxJR})Mp)rzpszuA2;ksbb40JYml_d${Z=i<^abvSbNnjw06@tuh4ID%#WDU%60dzx9K5}gueMBTGhyEn|3Aj+4G`~HnTO@V6{P^puU^$i%FPH}c^d@t@@fKuL60BTb&4xS3-s-D4et5VK2)jDmWR`W5ftdE>y`sGw}!Vvu4FH8WIu>?~bmQ`v?EI5j4Mi%#9VbmfNxhD+?C~|Cyk7YILwy5%hh#_RZQ)6+68Lfl5GR{WdC1y;HX1j>fWAUAdT$I)!w#_@ALf)rj*R@W52VFj1`J+-HJ+fKZ4CMK`6X8VR2N42sE;(=(5-!V(4Ra{0bv{VWA0}&yk}@A;!P)mjpn!<}%25NwET6H87H&bJ%MmsR$2xB>5x+fJPqs!|d1oQT#3>6AB9pP;nJ1azqWBH4l8I&ki2OT<o#bRH$?de#*KrkzNSe^6^-?4^W{XNJ9IIc5^Mj!`8dmF$>aX*5vj!#G<A!6F_KoO2uNZ?JndCx_%m{|CbGGnNFeJOF3x=3p2Pp==tjT~C2lyr!qKhur#RCTis8E6&S!pE<+3vMe(bI>CNW+jYxgZ>WBCLM&glWqQ4li4oYP(*N=46}VKim~lZvOc%3S|Q(*(i4>3azokpOe^bJz&k<C6jll%Z8Tq)IhzNUx;*}IWTb7mh4u24k!?mJ|`y)C_{^Bzq2|Bt6{lF-zb915Mw$U+UxkWl_4AXhZ@^ZWr$B+$on8g6{!p{RLiTC12c@4wp;Z;Z0rL~AgH7_M6YD?+HuY24Pn+(zd<Ikq_p(^yJ{TFqnR1lMER!4fg^Br%vNGbtB}*ti)R&5SbqpZHsc}+B0oM>KjhmmtByWuh#d4i$@S*<h`Bm$T3!F2|2bW0$pFAec#ccK=Q1Y9c%_AQFspj#I~iI+pb>>@tZ#ToUht;RzZEbLEW4hiKwIA<(2_TkxyeF}H-Vu96Tt(;d@Ne%X2^F$BuYkpMLmU9S}j?%{NSz-V8ap3FAqvcgeQ|AqEp?mzq(0NN%pqp%>-Zr(Ino`gy5AyE%&?(ftQUmBkd_{2Xmhz2}D&8ax3Laq!}&^ltSC_n^|P(evm{6{M?REk1bV*9VaIzo^CFQgtjVBP;9-=9+Sa9Yrk=8h@P5Y$0ZY~j&#t1;l~ad*yd~L<QqU%05@_kGy{stUL#RjG6-6)$1bnbSlj<xj#G`uA;b5n_$=cgB^YSW&9HB>_T`u?sG4(g5Ef`mZ3nBkh%WA@Tr?kB51e`qKT?l=hQT`^4ZFd#)WHocCm51Jz~6=%R7wcD=?)cVxH_vc<e+)yLHPfQXpvidZP{ckthcsc0z+N}+!;8{qG=!Q*#wtNlnkO#usTMRak{ciK-_6)Vf$KSTrJuUTgN)3bv<pW8q~h$uQC%av_4=5;<H}u*6ryPGbsS*5}@w^A*6nV)r}~H-Ol}eLh{kY6eCb{b-Lox5vZ0QAM_eqfAdtwoI!hmKDrzav-EQ}gJQn-^}E!65pBzO{uB%spOzwBL(qRFS@nlW4&Ww2&K*0<VQz8h*EFF&*>LJAdD%So<C>%cNqdef$foTG8g#Sg>-3oQ$iE&U^79e+jh^7$8Z5lG*bdJ~E*z{d#-830vR4-_GF{lzW($ZZt!S5*T}IFYWelEl(XxB1MV3cdO=1#Dxngt*`dvJWDpn6Ytbcf;XpMQ*#hqwieyt>aROmqnh4WBgTF@d}IKkpP&TWH5X?PMPYEznqQFYDv=VQWEPvV=m2zbf*xm;<9gGTQ5q?ylos4UN%@QP^#<j=aGV=TgLD-%?N4<kWHW!M9Hz-#(%BVcYEzmP+~)~o`?`kphpc=iKJ6Xh^%7oX<n<0*=%Ww#nljyv$i+;ppivF5HSY?ZOG<}<XTfXg+>M^S}EyK=Ivwg$BO;-H*PJ75?y_)TJk>S>0LJ1Ds=Thtzf<nS3+EEl1`9fIGf6tT1jz_uYw-?8N980)r@kYY#B<CrfQ!&T)&K<?f-)Sp0~%71aX-|T~-@&RyL-@y%(V!W;;;it9Fy8OIDnS=yB^lF=kp?n!pz-dn_l0M<WoNAfZYJd9Dn}_vu(Lsy;aGoplBAt<;BmkVIg<Z%a8*sKK&WYGbj;-{B$go?*(KohcH8A0Nic+^gBJ?D{B5-ysps8m{`X0tq4mxN5z5X83keTwkr}sC4&-su&C#V;Yr&cxv;M(oh*qxR-kSWfNZ|v~F($sInecmEP*sakMG1Pu>W$OH84|HnMVMtjrM7*-8+NP)h>)U~tRi;$3*U1{TZhnQX5C|a9P$WE45N*M>N>jXNAvz&_+nt}|cd-eoOD&=SVGo}#y@TzaTj9US=u;!g1wbcFs7<g@%llw7#!D$;-I|KSC#LTt-}S}xS2E08RxaG&lW|tyddI^^e0<vC5FW<3`sbA`dqh^JX-#vw$F&rM8@1w@9KIHy&u~Lqmg!QXLw6PPmM@op)n9AYCroLo-tuyw^>Z|!as+|p(}}a)Q{@ritx3K?ApWsti3=))Tjf9Ve#q*i^UN-zo^xPi1Im^oT8=*C^jFC<cHASUNIzz)|CEdbCO^ikd^GP)uN<UO7-M(+j*vm_E_2cn(Q*pHgCb}$M<oekx8T{*^eZp!^JJ~|yjDZ;rwRWn0NntC-`+Fq7eZ8P`<|SxQFQn04F&jY*w@F2<e)gwoB)!tK*@yd$WXIyTA~=GKo@~h4DnuvkpBGo$8PY(04-{&QqhdEWYkb+&jb!B1th!+B!k)j$JpCps%wZNUqm29K>!3K9}+6R#f-ytu-Y9BU7-tUhnVRxdqEJTDdrEHw5Qy7V)=I{9X>B;j>(~cxrO2`lv^qlT;-PEK?xx|x2}H44WVQ1fm$M*^W&CPhFm@uA1Jq`EZ?$8NBPM;i>Kqt#@ALjM1w-%y;KD^>O~}!IfbEv0z^diJ|$rI<)nhzt2l8lxFVbQkP!x(NK3*;EOn}4ZSieOZbf!Dhm(Dold?o|(8gh}Z!&Z|&Cxm>d8`ipmp5?_^xngJ%e>wb{Vi4#Sk@?~ltCy<xM7P%+sq^HwfjiSf}mnGKX@)eVBW3K27xNlp-|3qJoRQotKwljD@tZt1@c^a2{3!@Mm1ai{qem|@-UA;@h2jsRE5(Etsv~}PV-@EYy}}~v@=^tz<DboQYT>Fmf1x})6HGb`U(80!vhn?He8Q9Ov7v%I@c}|6-r5{R=6&UOWbV8m4x2Y#PF7N2q#K(OO_<CN>zXW(v2^S-70t^<mZ8Ss>A?T;-xB)H`S2`a`hV=nzvyO5*hUL<qXA^nCke54^RR#8L3maHN8NLCU2*oj}dG-;G#+M3YdA}Ph~OA!#jv_$_6%#=!7=riUJqq)oeWKuVh6iKAo0~MnOOocUP+7FVFsERiMYIxn6Im`k|vD>eBe4I<%f)yhm-A(Ae&xdayx}Q)g5!5A7vB@lkOx4svt%jg4?Wc#h&_G;Hhl=Mw8NMM#jy$5esum<UVss;OiPT*Te6Ib^W}zzO~+lb6r2XGk|M%zv4XLJbLDaE?_ss>hL=uJ2X0no|B=(*(U<1s7<u8}?qt&s*@`71aA!o^mp($xtp6IdTt90-EIoG%N*FNyE|Jr5}}Bq}2P{-`c<HiG!H8cYbXY=!Z@TVWEmD1iUtVn|i%+>f*AKK7ckQ-(whWP)F#j_Hoz?u-tz+PZx^gUUyN-$qM=Dy5g9lT6=&77O+$bxzK*F8A^?JkPiXFWrDEqMK2D8k+gc0(XO2o#!rEu8!#Fm*de7yr^O|Ej>2Uf5!h(I^`A5o!=7*j0_IQAIVbQ<Pq4&KU#<KmE|gg9e?rWMy~(I&*pb;i-2F3thslrxLD-Da@X^e-Mv)Cs^yO;<aW{wODKl!Wru3Jue<mZArcS&Bps#$oBss@AKJQe})AfupapX{DR;N6*3LTSAA(>V?oa+%?1AJPriNEmiNc)>0M5L?EiJ)HPC3$w*-WgBCA$gA?Mspk6pB4$E1N14jfJ-b~TA<Q+$&Q^ol16^uQYA0w8O0;a2OSFWTk5qzfxNCMXiW7S*E#Y1y4CEPYm811ouK<CMv(vPftTv>4U}P^i16y=mcW)<hFUOEgoY$%ugjs5_k2a39v30Y-RRk~oFv+{ZI~Q!5z%fI7ht0vS7qmD=?p?q1pSVOgvHGcLxFVam)PkkLJ93TJEkz49OzxkODGfT))qHT=V8>u@lo8%hANf9cC&cvV6JM4m52j@ID|>_GHYT*Y~V9wH1>ljLRp7L7xTVt7w<xwjOJCbW?l=z!*tgm$ys2~YTf2nTm}u3fi{dm1C{%7Lk9qs_lIAWMoxB~Vs1_zNFzn2R;P#slr=Pn+7&ZEJrCvJkKilEvqWC%7<pXHb9|ELF2JNaL;l%5UXv04sXgnhO<ITI>#DGOyv|IJ96EMMhI0bNj=1Uwh}eL$b5a%)1sOW#YQV7^4IKT1hCoN(Dv){cjAm0kE@7-hTWM?|E9_rR2m8hIrYL2dgJ`Z3ZqI7scc3CS?kJE$xvUwS>=|L=2Cpg>-bT32w95U6Lm{xy6I(3{2hHf`43~pmMzpjny?K1Q7anif5bGn6*4O4UUIkWX*WQ0PwQN4iyaS?bGL>(zLQs5D=P!G1EtFwZ<0d|})T%BSU#x^&sWDa5&KN<EKMb`wL+CaggiR6U)J?+7ag*AeOxV<*w1=0Hq_P68%TkykDQ0V1>44-0XVlRqOYRpF2J?luOiQg0Z3P_$1p}l(JKwDsGTn!Q0l%HO8T9-Vrd5iv6>cH+Qtm%BpMW9hIWw_UCYEz%frn9=wiaAA-nIoqYgev!npuASd3^vAjT{8wukNMyujZdNX$VsTmEpu<6}i9%Q7+|PbJbOBBg|x(teL1@?Dhg7e5~YFSfZBMFEZU|=!uO_%_(?WrX-1JM)Qr1t%}uQHrU(YLITwm8@P*s?~U;h(WNoqu#V2to2cw>QCn78h-42Tm^h@GAdq@K>lYq4i=qIUs$c%@b^)M#KqE7Mr5&`Rv`+ir72P4~RO7rJ=*gl4GIoFz)G=DdqYl8{r6uAZc~9X`dm9Sw6Vsb^1e%VExX4|~XJf#id6J;)DY!_5Zv{3zdIx3i9X10k>L5_~X6ULZ&KsLvK4)*`@1aV)bf`NWGc|R15eXydkCw8Nx&`g~BVU0$8A96R22XxQkp<?1!dbu)T2?cJNnJp2=)^M!K9c4u8$`W4SzHXKZodc9a#_cR3R8jmB58{IyT_Cqq=^XH6GOvDW<w31L%2*F#AjquzQkzd`%V<$ruooaTsFVE!;H=mO4vP<O=svpey6M?lhK=X4Z1SHF^WeeQs_ewG@I7_M0y)GlXI-yAnZO8u_bqRiM&qjzZ6xgU99BoloD2Ip5fh(?nt-b?}uGcXZxmVUh41{t99_PrB{wt8z+U){RH;T#b%9y01TdSE5wy7BS0Y=DLrd0WVGA};npHnobFHtY8P2=RB0@PS+)3x&UcMU{zZP7lNgx0#88^05(3Mi$WZ&Em*}f6hW<zzOUC(UcGJ~{t&rvkfOeIhQTv#fhXyR1{=9!EoBww5P1dd**|+Nge(fcPVq%i-5024A!zSZ!^~d9F=Pc8vBL=cm{hIOAMvShca9*{MWXR{luo~$MIJtfq5Qd@A5XhqObT=$ZB(}OQ_fg*>TUh83)~uuE)iz9oe9t7U1)Y&JDi2Om3egO@3sZkkwuvi^dnjgtwTzVS@;r@Hp{q*<qZveWMN8o?fI33(an^ngzez5Ykg*Wpj)Jb~Q*4Yim!f<-LeS+n2<x7g!|`E*HZ<&@QaRdf)_7?Xp(gk!oD!g7PcG$*e=pw(AMj5KsBlD<W=3w=1UkgSol4obUF=PZXq~PNS7mtQNx%)J12$teN2SGaA@z<P^v_*#YkHAhYQ8(F(1yifxFXkWbT^w_=pe~5-^w)s>MdqK)i1qDm~iJYgS#$mjSLA$i@^<AA*Lh<v~H*|$qUJ8^u|1imuJD)(vMY~h{jJrL6st?r0?WJu<s3n<Z3v<?A)j$hZsMBvw8|gHA27-I@3Y6l_Et{K=zVK9EB!6An1Y425AAMp-H(E*ss_wg7!BO<}l;fIa@id-B&4!N{z@a2q}}63xWf^WIMN^-p_@BP<^_+C<9}~j(7QajTzl`=sCtmn<jU2wVkza55%&8>FT@bp*7De-WQFs0ln0S3bb)m*z{-WfJ(2~J5k(>AQfrG*2DlwH@S4abv40-ZT}tGaYG%UrsCjUCAY-!WckCT(+y9t+Sv%_9pd5ZL2HU?her)hqwdm}P6+tbi==b6hu+kr$X$Rw#Z7D!Du`KOw8%-ut(@6f)cj<8huNlwlL5>Uv?qi#WzaW7*tqk;kh0u4!~#A8v5Ut9@zp~lL^mmhB$1iRTQP66S$-s<Ewxf54?W)ceu7!EfCp35<{?})tR1VK#2VBLf_{_{I8gpRoQJDkV>Efb(~xJJSa|g@FDCssQ=Pt=M7r1vskdYq1AOs{8c^J<18Hz4p@NVNyXAjnHdhlO>(UDs56zowo~6CpfbZxbb3&}kC8W1`9QVTrq=lz3{=x9nGdmFM&%j_7!c%n1gpY4<>gR4h4Z01?fe}f4lxA%*Y?CvsVE`j+#)6@GK^8ObELJk`i|!!O6E0Q;HM55}f{XP~l7uq9E>6l%z=kp^0s!RHbF1hRy0Bd!n&$vM#d&2N9$E*-nA?x^YgsmrUcF?wsL;xb%Sg!(MVRPRi=qf?wjxIgO+$M8_OH!{46qD=tD<3)U9u|-;E9`Oj3TL&vxj^rbJPw}ODg~$Gy6xrl@Y|3cB^BEZ-x44<h=I-0f`RR5nCW}h+HyoqE>r7{qXZrc~p-M+`g9n`%}!vr_o-_k^`Wr<2?41VLDhA0S-r8l?B;IsQ^2M>_^U^4NLa((N$HL#yGM6$-(LOJQtfzH}<d_3B-dTa)e_@4_l|{Sg|8KBu6t1Vwmyde{5`w_J@<WRHdEpxKCG9u@3y`1ck;3*^|{O#+NV8T7I!6-DlKh$BtC$B*s~UmaAPt{w|R|;fryjJGa*~Leptl2>sB)(*<@Y3&Z>l&MZ<QamA3r1@i%tU;a`0Dn?+yd~-~KW{|bw?&{2yKqf&}fQlmpUbJxL;`EQGi~WR{sSMQB1JKf5b9q*cjff)5DrlXrf$&sfQ4CPnp;f>LuL>k8rX6F)snI>N^>V<NpG=vAY7e-P64mvrg_UnnOn{TCgdS~bGVK(j+rC$o6`bt=Vw-+-p+)U;CCgeupmgkQqk_FJAHv!p2~E!rhZqtY1cuiXPDfQGnoM$|!5tl_pioPVWWmf+h4dKlZ7xHBcvv?1c>HcM7weJ>Q5n)m`9fXh){-Hb8jer2xpu;cdVQTr2da;~hKoY2l5fY8nd_#i%Vt?}q|{$7g)}NKn$0pB7Rl8@g~s&V<!>?#`qLzqziK~v!1F7~{CyL$y94b-IGx)fiv^Ok!|(PcuNTe1RYVIS(+N;DSM3+09i`3S4Q7v~qC3fSM~|8J%^DZGb~y*2P^3%*)(cRAmVYV&Kv%?l*~BpB_gf^_=IMo1$L|7+PL!z@!|53)CWALa02si_n7<s*xW=W<%%B7z(kMflBU~V^W$#g-B51gcYp`HAc)<0n_cHAFbM5g3x<3`xns6wB8$o@>SO?cf`;6q2dFAd_r-V~~D9)=(SBBA!V*W%9ksfv}@1fJimDZAM&aPKqI}G=Lh4gk_a~&cyR{PDtd!C@pwd>(3?zo}ILF%@m?V;x&z{wh1QYWUtXcQy%leDlZ>gc~OA9-9G+VW7wul}U;T1>IgoqD&(3Xe?(%)-P7yxE1337-<9St2~>*x{+qU%(~;^t;agfat~k3U>QEG#oDH1x!87i_i0VO%U%XX$QM}fGLs#T?<^{qASUl8jCNhP_5Q%zH0^enqOV_Uel@*YR1#`?kREHVXfXXPL6bt{=H`B3u~?AmNSM=fVJyleGI_aI^<`y(-{%Qwj+pi&H-l_N-t(l3l6z0l;Yy=kSHpiB5k{<M<}~2=7tX-8G<>mgy>sXK<*3ja<-3|EBbE?fc#qW6sFzwyRJgF>PaNJVrG5Ca+gwdf28KHh~`=#*ML?=BSYo(G0wn=mz7Jx#Jn66Z`|;XOl&C2i`M8_J7}VKPM8pqW3NaO5Gw#2)5B7S*+miNZn_@@*6fQW(<%w4k~Bc^m04B~>4AtEDt&3tY38tw(vKlb7<7&$CWtGGz!lvV-Ui+pwVtFXd!npsdu)D-v_Z<mM4diKq(Tu3T}IT(ELGIc#u)s-8WFy57TIS=eF1(vp|ZP!hfRjhWQ#NsbJ?!tz7H?oFlZ1LK|sYNOMdX+G*J!GHjJz{k<LL-G{IJ;ydl?Bj2q`6ekk`GHY<SiGe0LXHX7P}!5`G<>7eHS#Ksl2>4M$xQ{*FA*DjioT85G{vTG3en3$;!9{sk}3UqP04LUDzMjAJdzVSmHJ4-+D{kdu1u}lf{;L8AArktpOctLtvZ@A%2$o(Jice5BE`Y>?&TRc8v(m@3rtfHs1M#rBG(GIlXDGKmZAVO6SH(l32J$H9;)H2PZqGaG~jkr0a*R7xYDy3skf=mcPmxsApoie<Rr(Jx)OjDNmW}YgFPC7m<qk*7BTfPvW6YpWP7$%8V;3~~wk)H58X%8)tB@{OT9dJNOb&EP%h%3>#j4Bakg^|o5L%!cJEe1Wcz+k~k=p4&(G#@-t2=hQu*;TqQ=qI!MwJnAI#F_WWtwI?@Kw5;x8?q7JybCtWgD#U9cm`TgbXFpqtft$ms*d5p;tb}X0>62;&_rBe<Cq<I>vQ=a#3PIljlyDskk9EZeJ-I>RXB&*2foH{413w!N2rj(Sx3$5h)mU%)^A<#S2m3eEEvQ@np>3~yn=8|6vN8?x(l;bK184Qo#vG%b^#kQ-gbccxqm*!8ZcZ(qVg?j6nlepxWg_&vegc9!>HK1>t^A8UUn;wbO@B-sPr5lp(asAWFij16%U!Uq!iZ}Ck)_>gzideO>wLig}lljy7S`PXjdUhsd?-@V{!;!c@i`J9XY7Gq*)M`ykUjJP<>DjD*Su{l6l6VyZ`gdV7H|T$~SKf`RNb*kl0B-yvu(QpW36yh1(n1&YlAC$%7&u315_+i;~9r6Nt{%iyNlFHY<qD5r~-=;`}%P9C@4wjBjx+`JJ`c{M7R|9ZS_s>#H?y@`J+Z+<R(3EY||psoV|^8wDXHvltFp>sxBcBPV*jLF}2Gl}o`q#QyPR<&~HOd?6!*hj$Np3W6*D2xenevZW$uP=onKSK}Q1W~s!yT7n+0B`wkc3e##+p>XGL4}B2;Yg&1&;EBkwf#!{}>#>`rC)c5ugFW}>KfezIlrh+Ml)LSHpF6z`U8}3Uybc4yoG3AYA}p}N8i5grbjfpdY5BC|g#H}a>b>=BcP>~?7bjfUG0xBvBD!v`vSy!HG{?SBQsqkplZacpP#`==7}Eef+Ws9m?TVl3(Gi@cnEL#&79q=nMHBo<lb$aDl|ps!lR9w5t9?tpCXHet;xu+fLNPxvAj2i67N`!Sn}mwb1=nGM?L>VWRW6QZBK+YMC#!}{_SIGM0eps@-iO0OldnE8fK`tytSQ5QA1o5`REX(<*n|fNWEBIN)Bq+x@GcBd8>|wCn-m*wU8^5{W?T$rsup!M1zy1?s!!_Jm>Yb6;0@<6(ag{mHDK=U-n3Iv<xYeozaI>X!-GYIK>|twQUc67=bW%{K~cckX2amZ0pkG70GI_DNu@F?nl}LWT%iDwd+$^j1YsH&;KG7MLYb^?ET+bUQtA$wO%itv*`$DJ7PAuu1F?&4Q<+F+!CU|}a~;V@5ldYzy=G)olT?3mhw^7<G?Pa?5*8{b=BLSb?==XcH$V2r4Ss7eVpv$`#!|M|o^#z@d4KG&61ko0cas(yf0X#dnViU%Oo`9l?4rB$SE=IUD_oJpm(Sn7i!9%JWS4FtW2`Ea$BwH>WJsx=@{Tpgpk&gVCH${q<d>ChhmMdZk!1xRy64a%drWE0o0C+sQcWJ5P$YDh@o_(9&Q&Jgo|DmEOMg#^kGoYQFDnQ6_%ZZ;@1nPNZkKo!C1p}MIOVxgv3r-$qsxkOa1_~CeC>5}V`k>gu~<!B6(?MA@==^ahV3N<Mp!v_&bfZh9;J#^bYSOqhE2XVagvFYRX1e!EU6+Tvdf3ni_V|YnDsXo|Jm=Snj10pcjH!V#f?oQ7Z!HnTIG0VE>zWIwSr(qU_a4>s5*pKM-G5hx4V!&U?ProMjsj-!-!Q?nio^QMTR&o%Oz2|pd`KKNhRKwv7ZPGW^c8$&K<J0o<V6PxeSy#&&-_|3kF2w9Tp7oEejU0m=3$1dm<czxS(J#J2X@3lqS_nT9aaF1jh7?f;2@JK|~vfm68}%Z%7k1CM&=IAYFb9jfqn4IXf)sQ%Ag4`6o=Q%g+fD`Y6jjPmM)IoEpcmArQ-Aq}__u3JfHzLOTdzfk0gtF%r!tqon!oJ|m~tUkd6~6%`fJYRr9DHNp03n31N~hzjrF9#lgll6ZTuij8$TEJ1|s#Exp^+$>pjZ>`hmM3+g1wrPIo<k^Y2Gc&52r>L_UOjWE&GFE}XK8|sATdIIst7gT&Z+sU!MF*L*o-=n76#U_yqGayJ7+5cfy<igVJwEs@DStzTTG_HWldcNWlO|Qk?WP0iDg{j%lu8_H(nWPVj)+Us>d6D!*;A^aDE-JB^M=n<k{~r@IFL@0FK4a2meSdUNkb`Mk|@ZnZ`M?EkAdM%8xzy$(n+n37E78tpFa0i)G%S>Qis%r#-dT%;dFYh+u~k}qGDwIRBg;}vWOx}f9ZP*i-@WRrOGU%<(Zn!#=(X{tE(Fl8k&>7W)Y3qA+2X4^$!e+k~%gU#^50W0)+(!3JVU*+uJ?!=N8aG*8Ny_1ovhOC<xdnzo`MBoDVQ=H!}<Y@g6XJ?>^qqqZl0oxqiPivBu`lJi~Ds;lB6pd4z=I9hr=u_xIi?-7-B_X+<w~O9)4#NheT<ATA+C*PL^692G$PJ$I)NfWuKRdw%$1ubWCvx@M8SM8U7mDAMgnp$LkiP6x_-%nu0>IMR%!M8Q@nmFOJuj!qugoK_iZcG{S?oE%)PE5;27I>=F!Yl_*ZwmB()m_=8mXtynu8NCBwN)(l3VP<~Um_}z7XC85b>J$hdVu;(qpw}=POUG`|7|zb7LL_M#Xf)D<_`Qf#fG8at!7RLi0S#A&M#OGIV?*Pu=<JYaEydj&AA1I1fL}k!Rs&@4F^<Nri2bZdWuR^^FHw=F`<j%d<&}6k<sQjyco7dn{>)xz$8IOVvxcS%6x(a;{Cs|1;yw<C^H}2+;XHp+V?PIn#2lr1PgZ^@4yp!oLJ-xU-C&hsH9AQ2O=>inj`GV6eaj7@JN)<P+;z9(XRp6e`g7efI@e%x&B6DrH5Z{fhb^0<P8t$}gao1PUuRTiNyeEFCyq&Z)c4n|7d@V+as44cXsvm>JwB@b{kR|eC-=E;Q6c;gf=C1-h=4u?sAADdY^0DX*f`)o8_?Weoqz-&kN`}uKocMksp?ROTF6-D2WQ>OXmV&$>ccWk%$#&lkcDXbSg6_1fxuS7{IIAri5>+s5UmF?u>0^JVSq?_sBE*-wU!1S%_dzDf|y0>Y&bfb30d4?Sr+})vFyt^jGY*Znv4Ufh=_T)L=xvi>In=>heO$pPEeQ{^K)U&3-+)w&aghSJ}q5mYGrhNTV-QYLIjGROWv_54vw!EUxV&R|M%L0-g`5Ab;UU7`Z;D;w&%b!aLf#QSO`LsCVMV`f$Ru8aRM3aAwh)8QjbUSWUTr{U!82;7bc<7g2=LQdH0my0XwD{;P1xt<FfbV+3jl_J@@ynx%=2!*&*|F2WE2qmHDWjsX)z+$QmRDXDoMuByseaJ#;`XFq_RrqnWsDHve(u+vs|N*(dtFU1y+03iqrXvgZu@qu$;H3hbu>{P?3|JeY6oA)DO=+N4Rc1Q9k3s?da%M=xuNSh|=&k@KaMF2{0E7wNJnXhx*c0|xPc!G3esy3OIlL3&|(4PD*7=kE9%`=>o~f1&b<Vjk=7K<rCdOw_!mWF4%A0b<-HCxpp9n8a0wie*I+Kz(uuFu6AO{<-^aU3o0wQTxv$6VoWo0wAWx@&YIb29Fd;*RG>;zE$kVu*LWuzk_T)fi97gkCks1rzi|<?^SNnxV`ofX>$~%PH|}7;y(n@W)EeE)ex&6NG~@0aGY(;)_4+^F5LR$yUL4MtG(HV@?YoFYm~&aS?{K&5S`3JGD?DHaXbubc`~F9)v;zr<go`>e~452_uLnS&g3*p>mY`p&1Nl|4MSia!<zUOO=x5h2q__4;5<CGy0bcR0bOV+9^A8btbjc@$dFBIZ6a8Nq0wlf$3)A`&vEB)I2x0NMx;zLBo4_Q^{_XACIU32`JwHh;qsX?V@VGhi-GZhZ~y`e`9K2};(!Mj00I)2E2$u}f&iHi_CbSc2tdX}V`hB1pS!*|PK@zI)p*f=y?MM1aRB3tAU}tNll{J6fek4Cy9h+QK(VdJ=fe8>imm_#T~4i5tcrH%E8+hlpFeC0_1(!|9+7(Bfbz71k)Ot2jz(&qgv6_mP-xR;fn!p-vw!+&F-{bbw#V{?zOX%$={&Oufher4&`@iAs^H*YQAS*<Ii1m-r6f8e76pmz*k4tO>b2jb4FV)Q_NNHytxcrELn1<=BSKRV5)$jrpuaerl}|0|8Rk#Do?+t?z(A+w7;G7RMD}9e(%X`N@H0cAd8kx)=`E4~1fT%JPyiet6A7f@U@#KNvNTU5KNMofQp(N+$%2KLFh*1m3vmbo&LF@53=qJ`Y#IQ!i3QZt_lwwVi0}t@@#?P_xg+{>L%njQ&|!t3Ezme&KEQeMaN@ahE)P&+!CeNK9_nkbGN)j`hA^@aCd7P{NTIo;>2_y6fELoIn1MFd5`K%QvKmanzAqOb*@Jgc14&styuU$v&k33ZbmZ9TtxtP2td2$`)e5hM>goRD{;CC$7+g_n814`Q4LWE)*d2O+gtl5eiK@%yybo9B@qWZK(hXpKu9l7*MIeJr<%nzsY%;?MrRBl@4q8J_5e5z-x_#2xSFH<he#Ggv+_a)bk)3v0uty(*|J!w?m&t_P7GdHjV^t)$nNqsyNst%POUGGcZ%7=y^EsxXNEhG+`!wEVm@o)u7Cf5^j~VR~q|BV~-^4U(rc5yOce^`TWKJT(iEFJYaKFHj(JKRnZTi9d0<e#B*&Qq0I$z6hBc`vlaiH5^Bji7mo*~MnXu~qpZxfwQA8bm`>(VP?R^VctXaIJwJ=bmd;Uy+oAJ9WtVdwr@<qOvyi-L0rFr*yVHMa==lQYX->8V!StF@riVk!irXzp%gx+_KIV?BtTTp$^LoLdl@PbtTPw9Um>3;Fp-t??N>vag<P^)qXEO1cN`bQt!k+X|6@hL$vaNCseWpxVUtRe$>o@@^LHwH#Np;;ye|p%^9$MmnsbfQ^6*8R1ONG{Fpoq(VTFeY^C7W-cUOS$q!AqB#-aJexu+5WZ1js}H-A#zg6h@JpbR0;&)9MU<h{P@s9SX>V)ss$HT|Ps%lu$E}}-IG-1|N$IXyPxj%^F%F4K@iq%NbI<RPT9|1b4RpE@(D+|XCCO9fUP=c8Cl)o@{l8TyOm1x!H4K!AHvTt=Mn%Mduy#&~8=;I%-y;?yi|lL0A@krnw$`Twa>L&JoKQB-Ji670C;*|yk0sgd?;XKxEY_KF0+Leln9>k!U@<xk%W5f9=qW6MXiClKN9z534)6k%CuZk#3Fq`L#&t$}RNX9<y0L$i5xNCJ?3WRBqhp9;rIAq1BgKJqXpnKy*as89k^J@520KEs67zDd!aS_Mr($#Mv<sx3Cs-)BR#mX>`3rQuhfwOS4`YE6?+w0zPSqJ#(ogwQTx3A1zUfwz6>_xLsaKXtKNZ6ofsVafOiM_DTkj1r=^wXXFQ&mxHN-ql)>+*dR$1A7x`%3Gsq4gG&*>O!&3)$_QL0Hvh)4h#W>xynexb!+mQ0?LT5jv#O4K_Q-!V_pkrb+OU)(#>BDu`N$Z!d1+!P^|2=)6xz{Wql)0jHfPtIA2vB`O_xuL`P!v+peTq8P)sWWN5E^fw4!Te!VJ<}%2ZH@>fF6}ql2#-wDhCvWp!_D2RCOmq8qbj&p-*X1@i0%>H`gOj>5X52Sc#4fgBRu(sE44rt!J(0_x?kBvrrgG{FiY4RfgpJDYCK$Rgu?Pe7dfRe_}Cr#q6JdSL3&;Hd|?71HsHxC2<~&9qDCIzQdEvCu%B}~at!_!f!iqu8r&)SRyoO};;ftIOz2woNa~4RpS%8W_cO#Nr47dn`A>uQt~j9UTK^<2@dOLO_oOYJ@#Q(>aM@_#6Y6poD-h%H&4r2<jj*ozI8=@~g^dQj`iVM}8Q|S;<KpqgiHcEoYVY&u2fBF&(5Jn`lp6XMeTdT}SEB@oYaiM}MFlz{aW{cP&{5#l^<Sntx%5FL7>|v(<6<jV?|0N>K<+2oQMPFXWZcJDf1X002cl?bpV-5Kyk~-aHaoPB?QOK7eQRdXzUaSb-vzb*ojuYQ2dPq8+gf`o{|QB6O?};;;dg1J+sCb}I4pW8uhj~7-#E>Ozgy#tX^5)u1<jQG3th+1iJug*Cvw>p<5#Gqe8rvS3eJzrDLBd`pUz3QJb0i|S(17gRoBT7$_cSn4m4+TRBgK^*?jrnP`6i>OVit|bxSw=iw2Rby+XBFyc%IY_OA$+YJJc_1nVJG*i-EzImbum)PQLe`_s-Gexb)n!AZuh3*G!Z#7N!D)c;;d<*ppLekvv11B>JiuSB0qe-b_o7=cp<!~)0x+RPj2Kri7~L=(Wx1Ts0V;R|2!4ji}kl~g|3Cr~qo%u{G#y(WfEnwQLaEZWt=Usp6Lzibr}(60qewJ)#(W(g_2g&Zw3T0f5l7<nK;LAn6<N<9kH5r_UdDI->Yq{AZoGkc$By+1Yw>S?Knl~e3ywCyKn@^8C_b=;q*kp7(=fb+zXKJ*?MegnkFIi;V~i1`Njy;;oi4Pb#Ph=ig+5C^MAEdw=J;PpOPoqNL3(pa46pg=l?+<c$)GlotRaJ%YJ(k8gkh!w<pgmtD-X@4N<aZ7xRD(9xaMvaRPtOnv25<1A8rQuAFqE!USN$6n;|0wAVAqrD&gmSajqUFYaG>teqM#>yKR_lOk7_a~bEwGkX8uhMxG=ZQ{NtBzSBzkjoK`)Ym7u~>(C9DQ2M7NYX(G`lXO2=1?H*xxwD#Bn2P#mh<vn49nk&1~C&@r7C4}dt{l;tVn0!8<LR1x1C1eInp)H1>lK4S&e5RA;0dA@##p*);e1bG{weK8xELkmDB5EvgsHX?aW?!|KGQu@eZfgQdXe?@fgAM`#jY7XuH9GHB~S52iPiCJ0t4KjSFy;0U?(BF6040WemY=}x5iC(!%RQ;0(2pb9*jRv&WTK+#ns3BxU7q|rj_A9C5#6B9Pn0r+uKr1A5Obf$8w-=9DwBc6f?AS&q5hT~a8Piv#*o)s2fxBQ*5dEO75*gn~UP+?+C>8eul@MuChtp|MFQFiT;RQzqLy>0dh>H)HFova!(1{{7xdU9j6%LP_Oi4-zM~76hAlwX`RGv}~*QkKo?CJ@-GTX{Q2du>j(t@v|pt=|el7IpQ;KlEp`a?)|BD4e$VgcR5>)$lCtyLt+u*^4<**iVvGcZZX)lneYcVHxF*fkG<3qSfg|9@qQ^(Jma!Ab$qu}n~FIm%9mnb3=kKlBY{G6ECxy4B>IH2}!O;b@|ysGwffx_MHwAEpf7W*iTx**CU2KXB#+tYE*T0l}qp2Fx0yh<6=%#>KnFl|2~JI;<-`l!UH9*_<H^Q!pQ>HR2|Kxhq9>HF;-vnC94I_J)^C0<rq6HqWh1L0h>Gq-JJ>mjz5=14RbjQSSOFm<$PXJpT6YKPUKS_n@eSm$CSL)<|WbAh6^sn8zk_aZ7VU_rRaJ7p?K;IA9?j=*cGM-_yWTgIFcZnS7PWZ526(j%FWsM0{W`3NzO3fmG+nrxTfBEk#Qb!yQGNA2*o>m1GEn8KWjnP*k|6*14XU%y7I`ejmhUcO@|YQb#H(RUhvjnSEd0By=ex9ezhV*%;(HGfgE0P)6loYopk-vZC6fG21PE&|BDLy{dv+D!UHbmf6vm;vyWoQ0lRJ;j!){iiPf#T?gk4+uYl5W7fje<g#mMh~yis`S*t)nM*uuc`a=B{aTIMZMHi#0aQYzSYhA!sexVBCKnQ1;pr&%n`_5Nj2q_kHxrYugIcB@vz>Ax8_5GUq}vd1mE@xQF)8nxlHH<&#SvB8Tk!?S4=+7aq8%MerQVF*D<(_mRt(wGI9pXO>Y@R352?oz02OuyUyd}4>3Tbd)$<(h`rTbYV|2XG&*D$rUe*#FB=RRVNTlNQ&|M<QU|OrknFYj3LYFtf4H&;#A-qsuPj;M_S&7GjIfkN|Svz6_B&&jEW)52oL<%|y)zP>E41uGkZ_&H681}!ZuPrkIRS$p9Td0`E`0E*fcA~dYp6ZF_+*?Qw#^o1pJ(*#GZ8Q7Dkf=f{MK#v|3f|C77%$!vU}F(HE?e#RjfSigV8Xtll%ZLD9g)gM*WSa*n&qq+;q%5D>VI@(g_yMOliLJx`KkytPX?8qwd7G*GMO53PXHT@@)sI0@i5=YR3}zlM*62U<Si$<q4d{$vW?JR@BHI#ZLXn@$GI{K2XIpTJ=`0KuR+Dq4C606TxX(`d>JeGG*_K~G1j<8{J#SX5r4BwW07^-(a_4ZUSf&<U2B`HS-T*n<q+@5B|OsgeDJv<k!XXH)CXQXh8$Pz??$UVn3>1)TN^4k{IY*n3$c8<Q^hgo^EYd<l=T6wsFJt5R|9w|0WIq!nE*wUV-Kj=ZEFAM>RlO-Le8L~eZK{TG|w~83iWPFeY7nZd+Q$cF^DaNAnn6KcX?|6`_*$o<p*y-P4eEBhCX96T9@$I{R0wZ<pQEi?J3*CjcnDqlVr)j869r1SL?C@0e<rZyfR4DQ2vN?wE~B|G43UzF_Fz1JIv&HZtsWG*{SfMH41lcqCbIUG9V6AWxK7a$t6t$dT}^3VR9}LusNM6N^qrZ&ojk^cyP_|9n&Z()Jq3f>ng>C6@X_!%h`d|{ZWI7e6H*%X=W1oYmbN*fhAQIp*4$+@UcW7f<be5n);4oTY}+c8(w9nybrD%)9u^&H&-Oa)pv4QtUarGNUYi*Z{6#{6?V&MIo(~JYU7cD0D;ewR*@=PwU-<TFWl6=(E#g2VbB}6q)Ls^R4jn*4}i@55!7)BNl2Yva3jWaoVk53LONN<1DTFkiy8=Nw{Fv8(>yU!fSgY0qhoL=o>DaagR<!H`F1dpx1$z)0I)_1*Yt~6ARdmj+U^a|sR6oMQ;bw*!YtAhnTd!$oz*cjZpttF`m!;szom@#acnaGLV%48(<qD)scUAp9vNi;ltD40)HfRS64V9G)vO^!{&#R4MX`B=v7Y1gn3+0z>jqIhQ6ZCNs6Ud>mlhVx#biv+gZ%$js^*jtyA(dSe<FH-@gw<*1?b0+Kxy;j&uH*LBO^Q>$gGMT7%5PQJzW>O<HF<cBTRc;`10VYC87xa$U8^+fg>6*YU;%w^?jSBW0ZWk=<c*`RYDrMauqDY)Is~?0qE)2%N<{jI?u}lQ&O**?Ao1^*k%<ipL%<8nUNdgU?VBEhq}j51sNg*8Y<_G_&Xy+W{&P5-3lZfBVVE}wE=TCJpB@yKcR|BPqYABk^_T7PLi~?_BZePyb-|i&*}xLT&5VwlBi$~D}MmDlM1|)U`9Y*KfaBw>HeKX|1*jU!nQLee@cGs?xrk6#&W{g2>XUqC!$`bI4o4lFD3C7v!xkd=e`6@33Y^72SJ=iLoiq6OqrCYp(`l@VG`E@G*n&N`0AnL*iA<3JTX&c>y+#A_K1qDnjX~-ql*m!gfM3SS925<(^NtAFcf`IE{hr3O|{CV)WJjEprJ4!{f<S%ueXhkAfSMU2MC^eZF_$54tuQHe;B2hgDR+>)E3KCDbbeWzzz%a$rSPB!KKW@9rOOD_e)ZenH5a63+I$bUkN@T$wq!n*v_UJb2IjbEfwa1L{B^kaHq?{)qx=3=K?a1`CsZixy{z#C>kkOLH$ru^B#2Rs*mMY-mwZy|5aL3-F9`rx?gdyA(K%!f?SzrZ$tB>TonPB>I{WcrRB*cW9695ZyV*F(&9l}4x;OFK4Rn1BeMNLl10{$@ug(R@7G=ZO$JSmgwXTZA+cKxO=pS0F|!(L1QE$^4a>Soc9-Gu_qJ!$->tjbcRc~a;5aROM2qR?U@VAWLdEtXe&ugXbrI>l5Yw(&IxI=0l9&~Iayb=ntgtHL$x(<C58?|J^Q23lVF5k(j^m6t@$M*lf(B=4VE6o0n4c#Pd<lsltRL?vS3-}#a{N2>7T@HfPUO+0Pdtjet7!yp%BsqEIGo-n-S{t0N!o&VyA*?gI$dBooA>c?41224Qbyra&(@S}X5A6=UPEd1+dzPwjG^x<A|+`jHCK>FT1C9dXH0DXu6}^+VP5S^#NE=gX+x+oCYQqyweMfCXmGf!3-bw;7^e9`daAYntYi8b-Y8_>V9>y&;Vf#fC5HRKQ8!V~-lM*=@vHyrZi|Xy7OqKp@0mi?wsv2W!R*P0lu=T$fv_r2u!+PzJ^W!9ZdgBQo-?e&aH#|gMbDDg(-*r7AHlln;0L^witCbGPc)E9Biu-sv~-tn7kvuyVZ)Wndj3+DATI!s_jR>*ZyKg42Pxf6d@sf4VyO5AZI$99Zkk_9<%@6lZ8-V3m-*xtF{|I>pEaCTZs+RaaCQ+nz9YpH&jM5T`OtTY*|>El*iB}6BSSH)yACF_fCSDyft5@M!AA+P<|9k59Z)ux@M+ENacKi;JPNsJbpWKX6Ce!?sT4Xm%gfQu@&GkJkXp9K&#AbCEP5d%mk}i!_zz7|a)g`M($NjQVXvt&v_!JktaK#Tljjr1I@<Vp)-yz@X0YkKN5qp@`Agwx3y7~M7c3H|`=^+IQ~|jNmf8%a{#%7vN&-rmyewhoV9@H-(A^&SCLnJ6`NM-i*Mm@^e62}k%k4~`9hGcnOof-Ki3;J*u@C@TYQz#C=K-MCjeP)PJhm|e)aou_X5L=Ct)f#*ErS-Kx+hr12gI)j%XfbHCu6v_G@%x4kIWZte&OBMe-)w7t6s8)Z0U&+TnBqb&4~Ar-I$bUV?acH?^KZzPwIvoqM(ea(peXCeesku)UAq+lca}7qg*axK)MU~6yT-Q%@Qf^f=<sU$k|2Wnbt=|_5rfF)viCdfFv!^^yRAuVRo#_KRo<fh)q;g--I37Sz&&qX008T*6pGWB}8uP38fE4ZtesRA90>rm?mv1awE;A!;$Shusd4<GBdli4&>=qR>$#>g5HzgE&1bia@9PUp>9G2P+p2lcs-DbnnDq35W&Bz))j<54ZrKS)`=s>#|=@z+vOIwla0$?eJIJ`)_4+}fME6T0Kpto@|yLidV8OX^Rpa=SxyFRob$Ysz<o=+iXEkeOM=H}+*0CQfOI{SB;Vp=4QkydRtm-T(#u*!YBC0@<@SuDz8A7k>n=W&%*7xgS?Wv>IXk(?oXds9pJxc<@N*^#c`u(Xr9Rg?vpv!J<y7IuRXVM;8R0u~A6@o>_Km32jv?F!e-#v=av-toF^MBMmj%YThW%#?qn;uS$=VNS65L}J^II(!qd)P(m5GL4rk(|SPPc4XBAI;A=D+TvPg^IPztpDMIBCDvemTs&df6xyFeQqvW9@=2jK+L*gttht3{8;WF-PynTZt6XhQEoXx*|kikkTvfR=9d3L;#SXrBflFj9>HoaG(U8kZP8~8dxm~!)FXjrooF}SjWK5o0O#DgUnnkA&^){w-n}c4YIt3R>Cbb((*fy9<eCuT2%|XX$uWrW*Dh@6Sn$O<~3h4<S>^KF|e3di56K5hQbA;t&PEnL$`Zpu`Z#YAZPeqKF7VtOmWyAt^yATTKXfv^~Ul0l}h|U#l%F{_45OKAaXVZbC6q_6+SGxG8J_t6__*|2PFIqeVjoqieo#TMf2a1o_Q(?w@a2G7d%~MsT!Ygj|irF6%UZze67Q4AUsNH)Q=Lhg-H%i?NE`?NJB;=pD?`-hDE8ORF8Wk5zrqMsL|t(1%Ou@?9}BgZ#Kb_8QU*CT@Fh0j~CEhe3%4DaKpX_(3CJ8kqk-LT;8vRz%DD(Vy_F&03roUI^ozg0!I*HG7}PK2oeGmb=vl*M=+c~<S0;mBXDc*z;LXx!`D?91IzIXW%43t7uxTF4udf0FrOf$Jv_GF<L(rZqCq-Y=ZVbR8+0t6U7QYiQe@Z46`Pg`px765fad4`*5UVeLKpJi>EsIXl+8FV#>xgVTnWh(5|<&h$%#4k59So<g}m!Tr;3MVKk2<(4EPbv#G-Z|aC+~avQ+RW<$l{cK0;Vz)~gm;sC)~?zzoUVo{QkYF|Pr++0@4dpXBb$PM(C?M@w1)y}{CEHerb}y}@*3IDvzngWY*o-~DU<uC$NQ`L?KglGw>s?Qu?4En`dX;%T%P_x<_3E-P|C(+VoAz(8^@wp|D1gjsr;5+~*VF|h}^omD`w$i{$Co;%g7U4X}r--;JM57`VM;=~?#hFT)&Eo}q;;oXmPDFPTZL#{1TbFlzaBhF}Ju#<WO8&mf`rnfkBGl#yCFs!M<oGdf}Ie4+YVBSFgQYD$#%@pDl$fh~G0#tehIFOyV9~Lx2jZ>czutqw>yF0=~dEY|D4t;@T0UH7E$@6TKIn$;Jg2~8HjLq9^3c-$jrj57yV7U_x1WYg{&<t(2T`9nf{}t51eE{}d{cutsrev3worxcna|7~LccXIy)^UKL2ck_#@m{#)M(Q+@TWX_UjC=2q#F>tN@wz9c%5PY4D-M1-S$eni{{Urw)mIAY*h7{(@|)H&su}ATW$_wH=U|MOJR_n`i*H9Hu+2o~X;8%;G^suMI7DrQI9rl)S~>eUIPx9|Od{H@ho~TI`WTM1W}}zAC~1hGlDH|<yt}l>Z%I-fBrx26;A-UMIcPBJ&gHt8^?euqFnL2@rsm`fl)qF#n39M4PEAuU=NQc31qje%NOk9rXov+OZFA_<b2+*y3H;+XH`lWq7#3L)l32e#sTLMU>L#rgc4tF|$_;=7S9<5lr#F<PILsaJuCG|aTj`^^7HZvX2>680LDisqkBkW2el3!r?3bjkz<1)aug?J%-F1$j%|sHOgpv<Dt_Luj00nD~<0Ooo0fZR<n@m-Zg#AtDK(b6U47)mv_G2U)f#-9NT`M&J<X4RYa7NS~8zg!{!vLIPbkcW$`HglPQv7APz$9FE#wVmDCrGKw39<x$7>tZxMZB`(<j^@H92^!7RLx?6h0hZC_89OkcnP_Z$5~@OO#_$nZKJz#fmMMM|0P3U(w&l_FytBHP9`h;W<+bWGfT%jcUvdDlC19UBbEoX0Jk5j`sPI)jLGSd0s!rCd{TP_r-i}7^AughV}1P4goXif5`T2vB+Y8cNSE6^lyejE&05`irU+2OjC%3x;kfRI(Q95wy3C}f5PR=}O@_1SpxEEORa)fQ>k;3ki=>pnA{7nRx@g7*M$_tHChsJgyfO3(y#eyUj{*7T4IK4`o+fB@R+vDqiZWD?vv`NL(08ClfOldf@wl#;?VPR&$3Nqjq@jQnvrxF7((9kQlIrtDwk;UT+VBLJTdsL=Ct$`IVBDnxCJS;DG3PPa<xlg1Fpy_<E)DZpXv@INtDlPO{^P_HGx}$x6tT7+=AADxTFM>Vhgpr3SX8Ko6kHU&7wv1=#DhoZk!%5QQGa$*NMsA&D!TIGql6xGGR<6Nhg8I}<73d=N&F3Ht(0BMc_A2Pw-I<Y<)jF;4Wc-^N@+4itFxS!3rRwC%CjZ>p$)M}`22@PJIs6I<v_MqHi6gc3jE&=KoDv+Ofls(9)S+E98RfZbEjvVAD&%~v&V2aA<+*{%r6`<N(M3M^$mY!xKiIhEBx2c761p9Unf&R58~;2((9nT{guk{DKSmN4;rNm-onyu(0gz%tK{W^#2y5bbB=k`HQUyP*0W1Fl)RINX9)wPaC=D^UVa32QJ%|{Mjhc)p_c`|N${XQQ1rIl9xQ*@(K@s!g`&2SIH4`TmqQ1My5_^6R5{h1g@8bFzyK%J!v$GXn_>UUT{CUuS;K_uSN}t3i!1FGUJougzBHIaClV6I<oevy2hpp^saBr@Lt;0SgC?sr@S+m1AzVU_#>$6}33e<w8*Jgi0{+I0R~gIOzoIn1tED)jE^1s8pf!=n1WdO4a+|<<C&VICY)H`Mc9>x1g*t*9(w2cd_HgCkt^RSnu%1MhH*UrUBGb5IQVBpOg_r#(<5UkI099u;WdU)}G;}^o({L5E?ar>PIiJ9aRurJ({=3F1%O!lDfQtXg-gY)f>%AUZ5ftykjXQmu140|Wfk6938_7tNhn<1?rY#|y#ED7!EFNQ_P<+3>mfrN?E&$og=v2&|(=MNG=87mkwchUltO_n%+%rIyVTjQKt?@L;LWJwT@&c2@RpRy$P1@lFmPX8!LHa4D%ymS)Bf`A+pz*F1qXH_!_bBcLxcMtXfqmE2@~~*+w!nL7qq-uYYqnb-+pPAxTyvc*NgYL+a4c**x>TyI!Y5FR12nuK)#t4dpE!>Gaehi6oUd*z69+!zS9)wQXYoIwkw6v_o;F0im-7~#(`_6O?SVNkx!q3?H_tK$o`|_uQ{_T-Ku?mrZIo@4%#wFq{%imvxIK4m0Cy#-L$F!->hO-|aqxJia1E<f%RYts$gJVo&e*=W-26=C%dVJ9(%^VZ41(oXAmBO5<9L*wr}+^+wSnQ@oilz_AeneJ;E9)L%Ge!l&;C}$kiY-IcKH?Hd3RF-E+km6AR;nh?kA0~C$Yl{ymzYMd1pW$5Jm%f!F2_15$0502_cR_(7e{oO#DR`IEmd7ekuJhFIk_X>~3!+t)k@hu%p(r3tiN#M=Z@gQA^VxrU;gN6?MAZg2OH=gcW>?0`S=+yY0OnWzllMC1Kr0ils@2nm!4<k<EV@!Z99pUC8y!erI_Ks0rDqSZ+Ycp^_@=gz7Qy_zTrzQ-vN5g2}sP(T3?8rhEB-X}E=~vAA5XDXT0I5D%i<HCA@wV6H>{$nP*5x|%%Ek#TsH1u)`WIs2xtv-e?II3+x()!=qoP2h+WS<J9?rwmYxOxrp{_#niXwtBQsJksX#^2EcjIi`+1bGa7Y&caV$kD@%lDNhKr(`1GfBR;wLL}e35h0;;O5EC&uG*7J;Z#tJsv-wg}l#tvM)}U}A0-9_pS4k+qvgR;`=mfT@tkMx>k14qltksZ*qJp*2S>qteCyS&j>hEz|t5V*F;8bps83H^7g%Kg2^A&|Tg%d=^5JQqAAvS~U{$D?;5;BpMaxHK&EI?|9c?*8Q0fX?TMDQs{TT1s%P+=hBDGbpEo6DimBG)#Weg<Mz`|L+>oD~X+xfNKu>o{v1<-UEZWBq5=JKn|3r3yP-uZ<w$vhX_y{hgNL(G%Yl7J{du&klq0@39L`#F&1AT?DmXnvxQhd=gBFwgkxIT}?A^2_z-&6ln$M!OdQ#EmDZ?YNyZ8h^CF$v<@gN!cqsI5XBE0AxnJxhmr`hr&XHXDox=00U_}sxgeL*x*T$`1BFUmdeKWWRVPdm&&cbvJ0hLBhf0Es3Sv7p5tP7|>vJA={lGzgc{YX`yPsRj(Ajyg8I^EVI`8l?_;=)RL&3Pja;-szO-D}qljc<dbhi($D#2L@k(tL))q@+3zBCmO>PffcSu}9n{JdgV-Ny(H1j$3sfATF(Sn5);4y@!X$$@r$hN|LNlXwh1tM0#*Zh@?y+^SI59kgx8xr1C5B0OHA*iCCd3+4Inhp(K7Jz*~ve)T6<r$_coG3?It0Tz-d?l-KTgtJJ+f9;aUs~_Bl{@j(sV>B%B%rx6VYr3I%I?F9Gep+PevQi!!dlz6dO(*0mhuF@P=aK{`4i*&0;)OylH2`k=&W)VT)+NXw!Z;GAjxfCEtBeSY(Tg1k3^&4C1QGp0oCFHPs6?7sn-9~1_rxO^0@`AXR>+1Gmtl-jIcn~e>}33KQDQCVC6L^g2GttdYtZ0=UmGKHQ=JAJ(z>1+k-EiPZMPf~cDV+C6Q#;qp@#rt?{u3<170{09hJ67<n9&YIRu)8TAh2w@)Pjp)0SD*sLrxiIR)XKX?2qOm=&YUs?4~Xf2n=1MV#s}n|c#9plM7NEnLqm;srV-9lf#=DZN-WU<I5tY)au?uMYJ@+7&w)^)iywj1%v-<+Tsx)V21M;w5eQDDO2nQ(wQ51bbA=tfLFopm!-ow8ryE>CuEE0vp)58yg1~Ag5Rn6{xNqs>vtu76_}=@$UiZUd0f>ier5?4i=#0s<BP2k6}Gx5eP(jveLDQ#F;%P$K{bGi5=Jcyjr1q!49F_Dge=z^CTv#O_VwcS(u$I1{#TwDZb69Y1CkQ*g6g)bAp;b24^CCJy~J|!94!pHNn;A7=?PRTB?rGe!N#G&;~3W8LLq3-0(<`HX%jG+75~~J%}4FKUl$*4zfnzLLwR?_?{biL<OS%=a4|~*Ajq5JK#GTBas*DGMfm2nh`}M(#nxo_;{y$*5WF44koZ<eO(^DGNk6>_<%NMU9{!T#LYf)13}X&^28d%5zPJFv1{C_CnAfk4gq?z#@4xO-Bs}s4mVXNpLN?g44)mV>dvJo9G8nBgEr68#O8ua^p``}Fc}rRG}UTuZoF-T*3UqOeHC^c!Mn<Qg{*r>Nc!nbB<y!3#SUfPyU_|rRB5QN2|}Gz`x~KzAU=DR7epQ}#4VaivB-)?h3Zuajdb&jf#h105hw^Ify4mL=wb(Kl~SI?f3{fksAYOt38-3uyY|bRg|Fv<Fi)oKWU7^f#z+}}y7&jp)VDe7i&EyAOOu!sn-&?iY?ZT4)!SJeRmN*;O0Gniln-9NU9UHYJrR*v4#QP9#Nc+Zu=Ns_$-Pv9zJTs;MrD~eWgE0Pu3!-l<4Xe7edpDx#Pg{x`q+)o{-n3JH3XZ;eB*nDjtYQp4jPXKf$Xd1iD**D@1BP8LXV~UE^KY40hk$uMb_?s&JjD09WoySigFq5y(&_s$bjCu1}PjjyNBDN%3}=5z`uYdez$}TFAj=(@>j8%;>o{@h3q7c@lr@Sz+PTRQjxsa1X$(d9k<}|EPc*jQz|{@)>yV4D<cg!UoyN}6R)~MfzRY6D>esr?3vVsgee;acwUaZ4T6ilxp%Nl-?g?X9%r8}qI=4tEX;p4?L|plrZCxZae)*rRBMpv0-=r&tW+_X5~p0q^%wso8J%p~8=EiF6-L|(BwAc-`(kqNWa3tCY7ex4pMdnV5%j_+eEbU7=T|ko6vXiVaF22X^rNH!q3^y&wSx#J>!;8h7~W*kf(n4cggk$Y4}X-;SZ0^#`%}apsiFivw*`%;E&5^6i#$nYh)vcpxt6W7n22S8VS)NPOg6BV%8~btH_YQJvT6!6B&azV{S2i!>BLaGmow;HfAO6qt7i#;voAjUJMcW0=hU$>*)BQHa2sO+#bBj&Ng48i2(;w#r7$*Agn*VQ9>&P#+?}B$G`9o>oRWTVNBA~+?1dwb*3@+s)Xyxx^5&dGSu3Q5!A=Nqwx`cv80^Dyk0Yp?nyfTS{2kVlYx}Ww2b439)&}$$cxRfewV}1hi(o@@mj}Jt4t$Jo7kz1y4%Xk8^>GyO$03W9?@ecJu&N3`X0;(F3)U|S7g)HQ^Y3=fI$h!H?PVZpR`1qk|1rY2I<3_{MU@a-w#9HGlBC@pju7mm{x##;G}nyF-@*tUbwxkd%dCsB$UtOi(!wBHX>1^y>f86u%1La+6<id2*_a_<Sq=L2J5XS8!WG`n#AXl>?<Z!>H)pMbWwi}Stpk!hT8D`tB~8dd*lLw~#f1XA^JYFU<<nGR2mU7|WD!xWti$F&Ro?ZyJQrdkDC_P5W~AAdHF2f}jPGadD0Xl^L{2KV)yrCfeHTm>KHZ3$<cXcgkUT}zYLgj{zG_!`O!VeDZS?0nv+3OO<<SpgR8T%Ko+XU3{x68wkO^;9djWXWX)<>N8wAn7XJoBr7D+IF_Bp>zI<d<T4`_FaTjAHvJl2>@3(bx9a-?DNk3#bCX-!Urzs-37%eq=7%8vx{4e1lD7%t<v29+9E7ET#!l|VTuL!FKwR5(TDmHr31J4@TxiT<5_4cL|{v=FgHh`6ga`fDRS3dsMzyrzhs3d<%>7m%lkGnKJTzb%0v%7|fnN7*Y-c$H48gVrAq4sc8j&E0&4&-(pf@%4~Ht9nCYW`^n2MLL6))Qbe|cBan7wJhG><RNhdf$26qFhQUHVZ9DD-#}d|F;E)_ngh&1L!X1_3eJP;FtcH0{}V>3Wt}>~NdH1j6koVTk5q)#Rp_G?TGvBH=Q>2nCy<qq*hoV)s<&2xCW$%Rzy)8RPNSB=z1W;*Ua|pPxPY5M-4szsZIowp-*cy(k%`80(v-uLKnqt=(^oL(>q1vWmvBd5hDc%7%tQ}ZPxkd$q3_5HYG<S=d5tK{zO*XnR5^3%2Ft$$#LT6b$=VQ4?*%}_v4*%(CdIH+A;Z|q-Agdjik~77#e!OVpq^Zv2!y{V{y9)VI9hGPgQE8YM!9w8-jmw4B-%&(Qjx^9B>Qj%7J!SW&NNSg!VZavY>P!%bRV)3(JT$_44Dwnh?$|5Yd_{df&SPEb;K2;9?Y<YE<tA^;}daigA=S+niYKok=0UVJ1QmDr2S3|3^d9cknfVJlvl^H(O6W{ZVmMp(Qq6eGx-sb2PLU*_0OOu;u5<K{(B)Cxj5wI$3pgcaOh3iiX+VLxB^5^yZgF(W$=dsS2fmZ2beZ~*J`^fljzIMRIUL{*Z}nMkroqFZ;>Xfk2jvjjL&zB<JqL93n~RHGu8C0e$0lnQl~$h1_`}1k{MoQ*SQ0NA>0s$SH5Abo4`2C1Pi{~jsu0qFt-Is>mq=2ftRK74v7jbrBXI+pzR9dh6)MGPGH@Am%J1ky5dDOpFU-$uc03>z^WuQ#9wH(od!0ds)$O4L1L0W4)Z<vbk*=%OK+(BRe)Y8UaSOkLTtgUC`6lC{2fM?LaF2@cg<x{M<iH`)1ZiT%3E?^Y`PhUF|?}{<=e0t1;e7p79ypQ)pb<PfbTYW*kP3Z&OK2CCX*1pLaq9SY-lP0dCzExE#G6RP7mM3+C!YM9!f&tT~T6%?y$MA`v7_U)mcQt*9xh|oY0mrqZd(A55DBng|DRWx&#ii`ZPw8Q0DVq=j1D7X?AGd&)g^@2R<n8crkcf1<D=|<Sm#sDaEw|kA84j7)dyk&*zJuMw=_=!gZ@n=W4ou$dbr}f>;fV*yHnIY0C?uj=-v53*t}N6JQj66+SHVt!CW}{G1Z^^!s6O0eEjit*LEu!MY$4CoM5?=wL9HHm!h!{rE{}k6z7vNg4dPzDv?Zk3pcB^lbqASkznM0`j`Mh~g*gsex_vi{kEm+3gieQa|dq7zfDr06YYcIeF6*_zX^?QV^roX}Jq!OepbS5MLiCL&94eDQJPM%Uh340R<LI%F;@B6Bb(E<IX3m+gyR2q`W4)^Bj52@yol<M#y0qO|%sd85zfQg^yjo0ycww$~A92D7ofZdsozg!y(aoVW(P-A~#X~L$L`Pk(vubEOw4)?!|GQzG`e26}HC&)56hqW>A7g9?d58QeK@1Rsvmh>54we`}Ew#U!>T1a+Cc__QWU{rF!LL!1ye_<^EL&#2J&*OEJ*%(e`<;5d$AZkt-FTkzcHO@tR9WCA2?xgf~&CRRo8VI+fF&$c>Xs<%op3UVv`Ofe{y<dr_P80izL=7c<#Jt>PjZn=)FiAZwA5A>&&!(yHBQi3;8LCnvgM*0^;NFa3W(Y1mW_q%?LQM1!FU8^N8T3?4RE??Bs0BjzYyqlFnp1H7fy>#kmM9#tt(yEy>y2J_|6<bGAk!<m?>BvA{l<#hI1PM_6QrzTFvdwWU^jgbL84))7e-e~!ThMS9iK*F8ch;efOz|Wbj=kJ9yiC>zC;uL0hJ;r*}BdeuqC1)DjC0tmPoIxHwC)HO0*BMTOu;l&ci;FVDe02T1Q}2Htp=I#I1nd4ETJ(u2Xup{9Ub_Gm?=@^5yg}->*WVH`J($seFmZw}w`jQks%~2O^oSb+2ChqE!2z`3QpCQ?+=Up5Pax@{Ljr4;v?Am|KrMl(p^oXdy2qDy!8o7;X8?KZ5bg7mZNn5?R53Q09O*IC3yb2##8^u>CtU=Q)Pstsq@6F*0{|SjhV*~tl=2x+IB@2fbzi<L^b`N&ue+EM`aUu1>%-0X4*Y+`@CAX$NDM^1xG>B2tn0VvOo;PaeZ-;6&tgK*Kg@YDzwr(qNA~R;pUxK^n5f71F-Obcb(U5px{Pc{5nIMfnyP^vZ~YKJ2qPrd;AFnm$=3QFlZXW_blKoNbSbZHUuugNPRW;KCi7prVR<0tSjb0n#6a%xQ%FoYjy`aJgC2<s>1He(VLEd)Zf76S8Zq2^Fj6!r^725xAo`w;(WiGRP(XV0PQ!eRO`za+{Gr6(51Ik~-(Fi(F*46&VDmV&a!<19`I!C$i+Gqg^n>d&bP-HZ&6O+_1IJGzLTqm$SV_e<EC{jrURGzC%+m;Y5>E6cc$?<ApMDe7Tkff>AqiO&C5|%%dBVq*3m}=_&w1ACdER`i>*g*hL*kh0IrKDu4a)qHxb>dK1B3=`UkjuZSl*yC^r%4Xa@c)$^85pJMo-}fkJ?%uY{y$Y;v`cxtY?+xGk6rkEYoIF8TyGC`Cv#gE}Z5dGLh7JjrvTK4`xN;BntoXlO~clm^?k|+qd4~<{d0XXBAD$5vLzw>C30~!3jK)n>wB+7mHtuHAoofZn3g2vEU*Hk=&kukbgOns~Zsu2l4QgZI87w`7TvfUku6RoAV2mvI!E0?Dkb#%=_|QJkJ7h$>6LMe7(tL0Bh^wA=TMBpte@zSI;!J_KL4E5Eu4U@K@d#Y*RTCV*Pvb&qV{jHs?a{5g9Hd5|qo~WM|i*!Ya&M^YLpC@{BN0&Tk-IhYN^GC-M4xq0~z(L(<9L%S&}86N+}rJgpG<|MuaB>OjW<PV<*JP^fPA{c^#@sw2(8Vq0HpGRXc45WQ2RkfAJfYEDe<Ia`L!y2cI?U;S>#0hd6f`@RBn)fQ7<Wt0(#HL^}PyF8h#Aecku(k$3LhgUQt#}m3`@AWwbEG;ZKQ$4jMGw7cILxw6u>q}ogKlyMQSSZ!N6T<ySj6hSldRe1WDdQ|I<*`jrr*(^U0(_buiurD;8UFFqTzbd~$4PryXRh3gN<6gHR6FMh)gds@u$ZzUzGT%q1KovrfLrT7>TMxhrHClJ?I1HM$)uDDhW%&M5f*{xie|8H33ucVfjJ3Y=>#wiz}vW}`yTyT65QTECib0Z^gV|_6&$a{GxROEn0*7cxUrnvBBM3$)iI!N@P}JDnA6S0QA9U+{rCkx)<1n5ze9rut}A(J+#_!=l^6aDQ_F_c6=;^)Z9G7Bie3q)t!p}PVGs<EzD4c`q?MpCca8l?xI@*eBJ4Xp14RhmU|r|#uiviN8I}tDJ4&L`+Js8i0*c{$K2uEFhYLg=4wDLx#&;J0Hbg${@&C{Rorn5gh4lT_<z|k>XxN~J_fn@TmLvaN894b0P0?_CF|m~?8sfU92&=${3p2;ioPutiT&<sHm*PSA1&!~is!?Fh<c=`|WPTd-`13n?$g`?ou3Mc#I6+lw<Yi}ZI<)=Ngj6UM03a;0aJn!;2z2*NL6v!<*{Awap)RL%6Kv+b`Vd#gF!Y5L)Ck72UTeh`&X4D2TG1<lK(*xjDh>0Kyq8~mBh6Bx1V}f`hf-?kOeK0q78*E0A3!Y&BHiTr)1X!<fj*#IDN#Y*TGOQ->MsWo8egJ#EW%-{Hd1(Ou(EaF;bW+0polsg%$Wp~x$Jj@=e;2nAT%_)?+TJ>$WaDvFwU`NWKR>n{_q01-&C*}{BAJSyAF83<4=bXuoQ19DNWx1e%C}Rw}43uHGcsc@ns77x0xw4rRmHOq1$+X$ExR~N+UxkO&fP4@}_$ddwqXXDr!-|?y*NH3#jOI@)+8k@~mCr|1~R<@Ui9IUBU2WczDw~>Z&U%seBdTqVK^By%P8`U@<iDysT@Bp=)WC(5G^Rd}55yf}6drtzy<uIbb>@M(kRDp1FvY0;KV!jo3k^1Pu@0F0yX6^|h=9dnpaDVafQMh|5hP3TOoCwX07dxib`}Y&6H{Lqq;+ohv9bUCwlvtj+hM;H>H3vzSz<40ACyEA?;d&qfkDzH+`ofkb+MWk!yE0a0tn%BEvgK*r}?Yn)hz3a<W}vuG`^ImO-hSjF9t0LMg^$X{y^fC$at7{fpGM@?Wki4j{#@U41Pph4o{lTcb@8?kN^_yK`BXVV%4N&lXmFnGBGm_tqfKhs0F{i};A<_bbO@kDu*-N2jnL|8}@jg3RCHnLVX1g5A8{JEHZZUbw4!nZUHPzk|sBJ|7rDj5YYk}6(#$NB8tL`{dwn%-qCA|*!nzb7^#T4Y~0AIKM7!2|gWr`#~0Lr4E6+3;J1c1+9>@pUO^@5{xNH<2&3H*>NZ(}6U4Bu`({sSp_yJHQD)I0BCq=*o8Sl79Sm7H+2C%X1@R&eu;>QZg*N<n#HsA7yZW*}8=Jx!b{IFRQF2vzo#zDwpxvE?FuangFFAmj$6ADWm`)d2pI8Cy!VZ6zqc7*LK>tKR;Y(&mnz3K|-tUr#;#)H1L~a4gcy7?eDs7Fe}Uzj8-lVbQee?#M~3Gyu@SMOi}~MXp*A8tIfV?*QX}3ia|HFs1#T_y+#bvZEY{0ZilB)^{s-o>5B|2y3DJ}(Z!#cw%cbHdtBKMPn>c4h?sn|REu@9CLL6@p4P*EGnd%LZgrHdj}JcyakLE*<Mc4hg|@-P+lTaoT_YS2F-Z<byBsS3AQxp=G&T!x_|`27G6E%uqDVgh<KWdgsQ6bOuRIilHj3*HF<Vn64B_Xza$9T>=^Fu=#Tt+P7eZ~8<d7faG0%_qlrxVdpwrcKN3Mta(c_C(JSHoJU8oPpcnJW-HE`lSj0b%HNhzv6I5=P9CfLcgzGYn(7v0Huo9?LWwqtZ&O&r!iS>f`roKZRAsJ^8OmSfCxHdj#Y6#{a#t>l!BR&4M3h|On2a1_(ygW9-B-f=<Tq#SdduhF~<(&S}D#WN{4&#yK$Y__-M0kqU$vJ?8;vrd6XwGmvka;br>AH}YQ9sdB>%p36l2Il(AZQGonrtoY=pe8w_ZpIKYG7AZioOvpNVIAS#SD?|~K2@N3;W!guGC=)3rK?9M8=MbI=M$+x#EA}bV_v?)H@f3q>5=q1IXklcG$Y<mmIdKc9=1A(Bw_tDvWfkL3AOFqrQ^lvSr=*kg(IxCf?O--VARu`J)Y^82-4$9ZQc-%d;OzwEEH>UJjURphxflngv5Bjbul&q5XK0Z#Nh;==+*juPX_*i14TU<9B8?fLzuvC<jmG?cS%J047w)JDNj>dOY;AMm>R89;BxN6<!cQ3ru58UtI4#I!E#=i(SQ87O4b2VDQt&vEX8(UG1G)K^xx`-`jVX{%ZN5nNRZ6<KHivsbs7v3EjrdJp%m+uU{7G->)fGBErhHOG3A)i8H5eF3*B`e2-6hQwy;+<mjVOX)8mGlvi&gC5{cK)44^bBq7`|b!|e}Jir{UW(g4Ub90cfG@a*QXRJQ8NsE$`ZCTur0T^9jWL}EdyOy|oTV9^WD^1GkXgv3UY@E<gYa8%;=Xk}gGZnjG>J|05l6*Q*GqIiMgeJyGQuCurp^L17%vABCaI{{`^cglo$^LP){NldWMr`n&i2Ua*2AYa74MyvWEs=>)Q#ML_?@D}PKs#sF+4OF7cC8CETn~34-<lhU4g>bUJESd&Ag8R(kuZG(8Musk2syVr#l*i|FX047{^MGXvlRH86)T^Ncmejh*i<i1Vw^K};UEp40Mze`6gZ(cw#iFU>Rb7ikgEPDk6VbU5aI?<A1M(__19c~^nMcEhL`xjDf)y=(HE?053l@r`92_z_je((o0K2~vv}>7@rxeeh(<>w3vp^BpmT;HI&40>b%45$0x`JfJQOzuepPG(axl-4RTxX+v8d=`OR~cf>=*wfT1Qh1m8#w!Ms}ky1S`UB>9}4f=#}&yAolApv=1;M{Q||V<Wu*Wwu^$$Yb_?u{RLQfGs^;R^?+tMw1nf^$7ht^}z2w^*qDY38<w}a)_ioLuZA6VN{htM@t{s7?kIm~7d?knLN@HpD(LE2=Mk}`>QF%Qt9Ldl%B53qJNgs>fQ)hCU`8FN<bobRwAyt}~DOz}tD|Ha@D))hE@|57AMpYX+H#S;Y<Z>SGv6bRGUaJeC75}IJ6_*m@oD{>YheqKu{4YF4qeag}1tG_f(VT5U_5yM<<96VbO>(l)xi{!6JG?Un2Zd0c{w&8@vs`V(=+*ZqB)oRhs|ZasKo-o8WtbYlRp|3B7KzXi^h#9dZk^C5ba@Yer<_VU>QczjT^uwoZq>=$OF&Zo<B|a$hwi=$@8O<cn{wED0Ky;I0hnex%>Tr@#Xb)a2T;F1yuiGIV;eS>U?3GDseqs;u_0^Q;tedu{6cwD2LM7xSh?NkDS{2RYG#}7Eyzq4Zf0MT)RhB6Co`)BRil~7pD~nkg=-ME1n5V##Gysy(|D0Gk0!_sQjkiXfzV2(rBZcHYotR;8rlW1a+{Ag)Db&yZx?}Njz3wQba=JEpPxJ3X8J51BG3%iZ`lznAd6w2D)8^+qF>Awu8T@ICHre4mM06!uid$@5=eoEYv}X70Tf@1i1FGp#Z-$8z{DI#I=zI8L=Q37Gxwp2MC**y$yNSLo4z%ap17=a$Lt@-N)aQ=`E$1S5%V((sy(%O5yc%(gliMav1{`>p{Y@3=hh&avkpdGQ#mRF4beKpA<G%ptn&{ViWf4{V5WjEG2=!HGDxh%a~rQNd?umUVJ90Gnc~T~s-qB9p-(yp+yIU*ebvg@nC!Azex5-?fY27R#1r@ACCMESjV|7D-&a31F`90Z>-IxL{}84gYEu`6diJ7uZ>C&Fq(`izyRs}Zi5|%30TiJ$<hTVYAz2`O_8ru#m1<L{>>gXELaN}@3I`87h`!4YCo>8a3-Y){L>yn;o`RA#BmuudD~wMuoXnbC04{g(1_i#$+V9ph(xPmB(H-&uIF8$Ij405{;^8hmC{tf0@GLg{MJ|hOO-%jt`*yd`sMZ`1MhlR=ZbNuoRyeOYlsQ&ltb8#%9#Bz0c~=FN;+!UzUF5LuG}CZ#oe-!=cExJ_Yp?REe=bliBL~hp!)FTipHF!~>RD#@rB)at;gKfZu)7Z0&YNYoH^^Lz!g%%pk0^Fr<0V-11qi7UUxOj&lG>(VPvnQ!+;%9h(8vmC@eph|7`tNVO4vRubo+^gLLx4d5TI(##gI_;y^U_iNeX?O$a|2Jh$1JzJi*Dxv}5Q-bjwcdM0S=s2$c|@V$7&xLG8%6AF|I)`ND;k?Bq7LWG%+JESguo6~T{el<^sc2vs>J06g3wgz6)WG?4RU_+3<kJonvZ%g!`WU-F5$m8i8>h>vaTJu5^oBt~pD>U^Q05nk~nP^W3xYTEZG)z*})4I#Ty50s^@kaOh^dPgGkDE8EkH!*|{-b6$s8W*g$kesl)3YB?#T@0U=LrJsA9-8BXJ^<dKZXf^BLKr3|gvtmYSTEe54apZVCDka(ybstQn2NTKXg}u6{Rdb)s$--U|9@Aw(xePD>1&V0)~pbQ)Az&dRK-pWJO1_atbX})-eYd9DRG9_1!*;)O*iJTvLe050@n6L>0S@x7^H+bl#3VvrqRA|q6a!Zcv}E4M~)u1hcxWe=3Pa{E(E{Lq2U_n;LMSuaG;z8{ZC*kK_X!_26%U;5LR-|2M_k9gXMY~?BrYqAA92kdpLFlpZSMPK2-t{9ySE!W%lD<m=Vd&0I5t-?_>+5u4Qe|`7>Sjv=iI*+B5*^jJ=t5&_{f>&^J~Ne6gw@2V{6J@FBkG#YF5R`gSi+_`(R%v5qtz$1@INM_S#&Bbfh1XNd+IyV*5CK#*W@^A0bf6Q>kHS>wp<wlxdF&%cb>sYjFo7D2Y-02?HsedtX3mjGrML`Hq<wm>Vn%cv;(&>k>+p_^g?YYu_0uq`d<Rl~`UHGHeYi8^Om#g6_gH3@BMLsDKJAh*_H>CuEUh=`5^v#W^?Et$A^+afbw=z|%2pwcSbmr@iDQJcDGA7hrta6F=A)6DShHo{`U&ZN|LZX)mZGMs@{hH%mgec)lcj<{`&kFM!kU6xO3#=DhG){35>iVWY-)`Zw*op(kaQ|tOt+48e)9Ir(8(ZM@ldbH$WcTS}H>aGF26`8$^r?(EJR@7l_cot9gdXK{0=rw`vY@)4yM(+kg#^`b29b$%7PK_r|pk3{To;|!(Q?ceE?w~uH_<Al3sO&y2c=jc<?|5Q$Gp#|W7NB5}$le>XcE^-bMfhQ)esAv~lvAH3^r;3(c|70*t715OH)E#QbjZOpdy<A;uR<lR#D^R-+g-UQ;qrYh6aX*sTMDx1GFqH;(4H9fwYbUKgH5|g5@!c9@w9=vj6G8dK$KRV_ySm5+Rhm2(VMjv^(`;M-hzwZj^5$E!_mqsK9q8hr*U;%)$KzE@4Na!c1f_cLsv!<Cr0yze8B`Jo{BK4zso209b8&XvNi@U%bs&*%<}KFOZGFo;l+l6?rBDyei-QW`VFA;x9HT(v1?qk>rD`2mO36A@?a>Lx(#^5$#P)zh(7T=CC_Zl6=}nWi2PFr!FMJ835={?;*!(uyWK!4lddQE3b&{?sefn+B(%_o%2IV>XWkshQiqY{Pwp9vVF-<SEpQ{zKkpyj%{7%ngb^<l&Y#%ic_rPXldGeXK~KYNpWT`tBBm!2vfY*~iP}-(?jE}<cSrg$SSBOJZq;|SzhUURBBwIRah+h2{X!pgP@0aqf8E5Ly4Nf^GaN4`$`iUuW?aurj7PbpDmlTt?U7U@t$La#DH%h6lkCfWJI(p9e(50V8|i>*W+`d55cD0XVT$bgk+JKa`<v0?*Ar(5@-d22JL&0(472f%MM*OdQ30dW1H_2%6*VP}*~CuKi7l)Pt%}hEI*WLj>0w1oOX6*{L_oNZgkf}nI9fHr&b0IE`#KXTi7fI)-Q{S=Iz;RtXCI^E7`1|F<3@y_BEx_i*`4t_yd61;b^}5yZjq;ZJsgP_^!SB~OrGA&vs>QI6T0-j>&7-H;%%^de=j5_Al={Um6;6_>2+9pcQ%HYF8p+vQ<N(4k~Y=!A>y5kXmOqlm5jd?#nZ;jA@{5ct5J(fc};2bxqg@m&jik;plTA<8`>>Ad(ino{0nRFW%rdGk$vfv3z^;q=SQxBr(AbGxIURId<K;a)4BPty|-z=vBKgWjy-wGwgW`%3+OYG#?zquiuI?DaT$A(q#Kqn67moR(9J@`VwbPrWR;B|w{$*6RJ<#AOUrGt=w)|N@xx+;Y$b2bkxeo1T!|m9IkF2Tk$P^y;`KFC(_E^cLkv99R88AkM%v*F(xvje7WeVjHmtX-79@u-i%U|1IhReVhf0Nl7Oda)HD*D+L~uj#7gQcPhNVtnLZPGRjx2&O%%f*92>=+0a3|^}idX|Mn^rLp#J1(guG6b}Viy*x%j5fAr$15>R5TG~|A}9$24p*M&}oKQVo@rJ%4i<tV!vsz*@S~Nq(?`UTk=oUl~vD87B4bJRd_ENUMJ^x*5QvlYt;5JHsS|&r1D25a>lI@Q&4FUsMSu(bah#{bO&2=T0$l7Q6A6qG)><D|JK7Dg$^KlxY3EAlS9erYWr7bO=A#{m|O_t>RXOo80_x|n>x?%ZwDN*U*#`lfL`^7shBT3$dfPl!3#Qe3q;Dx`K#GPtSB$(@h*1b{bf<Nc{mn^nC_A<CGM*qZAK+Wo!Z(H;f)!O+Mutp7v-TDRX-rD1+?wV3rT+HX1ERB5ZYdj%PAU8&Y(r`pH6jM9j4k!tr#WN72_KhgX?<zLq5;xMg)#y1zIj>%#=j+d{16wlbo4VzK2zd=^3xr<}LLqY9C5=d*&xh?WnsR+A(7YFIPq$&L75GJS@=Y(!A5#F;RHuxJyh~ccdv^iIqxtFHXn|zI~!JBS(18io0?%Wh|trQ8Tl;ahc%vU@3xqh`-}~FVqRBqBeo73Rz9?tV>fVF3w#knQwakg^Y8e3~Jcnz~Hs_VLKOcRb-Q0zYUQ*p0uvR8-L@|$fo(kX&05KhCb0-i7v$b?Ut12x$z)F9_G)1$A*bqEH;94AIj3|bKaW3@-DrYX}-2okf{O6Vp5lMj!JHJOg|>QM64e@)PsrmXJ9viZwSX0A;T?=wiGATSma5~t12}Duj1;2n9N3OA0PyU&pSO*kci@;PT#QykXWO<fJjt3^`VY&hVUXaCe7LL-J}q74Kxme<XL@E)J=UmU>VAlX$$Uk10qpD3Lvi-1BK>YFqcmaYYZ>3a<GYnRQk=p;!##qS^%49U*dUWTu|iRZRqM&&PtRQZzIga_(3fts0=W~l>yxYPmYu2Y>)h?dIoGmc-ARLs*MbIqt^bln02FXgEn+1AVV&rH(WJXY^xwzGa^n2rdpopz^lUT*ws&ci_u)J_pcKFT0aS(kxb_9QIDUBgbV@wjC7?1Kn=eeb(QT-&l8qs0El-~r{;n{Sw^}c3PhdYy4@2V@}D%emriU`p<YR6PhV9I`1+x;Y^xA%jugOI_f2#DUjA8R3IUrk?YerYZ%yKbAEtFD=vcXc6qR*33h?dZdG}4hP_kc!$reF?Tr~Vg^<9p<61lUPh86CCgd(Sc@Bgp0=>83z7&SccfSCLFu3nzj96@!5C8*SK{uknqtndcAiKlM&xV*P-f^<<BKyu*Kj$<9jENH53hUvi6KhmkXw%Vkj5#;>jBe3UfU<nw;<fTEJ%o_`-95ozwG-)UnuM$^PS%MO!8`if;$Yx-?0S;6NZsDIGZ*E0FPK#O>+OiJZZKni&VLO-@C^tmwU!>%C-LzbXd`l68g&GBk1P$Y@4pt9^mRV6~{~El{Ob$5Y)$pbe8Td<rRd%INK<d%!EExYK1xOj_%Gp6$<MD?JDCM*t27D~HPmI?~EMzCa{q$(XSSa~R9-^CksNuTHy2Q)bMRlt%kqkrZsIK``9MV_Et7Qe0?rFoG1jw-?ucSX?)1LkaDb^5FB>@3zOP|ir(2w`HvIJHVF`}6=O=N}WAQsd%>s044tMLK}q#hQq?TAaMY#1hELP76C(6e762&25ID|hpw?pFBBwM(>h{==FYvm(cipA?>86}~xm9m>~ArEcu=4+U^h5v(YM<||>*rGGarFvbv}^CQ%>E1E}wRlTdKxZZZfOolii2v8rPqs*u$s6p=HrA#%Iai_G9lpu@2`1WzrMsq+OTUtI`=RBnpDrDYNI=JVuk$5pxfY**S^X6A4rT*82$LrI6#0&1qnQ{kvA{$mQ!3icooo{IUbpTa$o6Jy3Al&zYbdp0)4-eB;go3mYoN-cN`%7pDLEqQ{B<n0&ev>NQ_QwBWHxOYPwTWQ{G8fp4Pw7$A(F15-RdG=*EN}{xL@es84jpgk89AC&$nE_FJPqh)3LXf#>4wnLO@=T~YmVC2T$^OAw5yeqTZGCZ5gUWS{%OCjcVw{3ndd%W)aAKw7}Geos^5Rr!m&LC%MI@WS5+d*o9ltKlRYByGu#|D@!cOy6$?)l0Der=jr5{k9YAo}?n<Z)P|JWoSbK)&I9~wT?%?>OnB^T;4EVdsxY@(rPXRk|>ozns#?g9MU8-V;xFn>OyZ{a{0U*&vjUG8U=xtYCo~Bg0Pb<!%DgM6tgHR1sIZvd<^nNlbjHOQy7Tb&u`Mu$H(p-~KY0oNL*52@+CEt0EKwB;FuJIB_IHA3mxHizn&g8|W;z?{^-)Ic4e*?z8E_}`Np}8wc`;J?Jd@X6+l{%f0fD=nv-*S@xCVd4;iF}%s!0tS`aIYUW3b842dpX*NH5g@DKT>GZ+TZ=G16SDG-xFpy%=*wHtop+iz#ISvwfkVbY6^f=hk&fMx>pF>MM%T6?7ni^GxJ%=9QpbC*KgWBymyYy+l0&<l<IC!k?+hNW+ZZ`*bA^V1Ej>udx<}?yHG@uGaJo5dW~r$`>6Q>=&kx1lSJ2NVAJJ`!}ziB`~#<h^geVne2;-atN5Li9B+%d-~XE7UQhk-ANMMa<~7ah(T=cmX!;g;oe)Z0jX+5QO?A2rvX_mb1E1y&ugLPm4D!I_x`7y`*+nreZ`6Aj({AQorG?zCwPr<vECe3`%BQ5lqkT3TXK$|3?b?QUiZoeBqre&9mqc2Y4YR^*P7B8ph=>cgm|I1@H_%~Tu~0}|G7=K_P^LT<8RW--GKx4C1-K+H!hB5zGReDIE4%A8Y+?+bqiEks5q4r&mEjj2k*do|@^VluCh@mvA$?hPhw5mDs?(}Doe{+vqfuI8Hd9a%mWhxj+7I-=13c@R6eLgJqPH$zX-&60$>c(B9Wv<HDLwR@0<^zy3pTH6j8ov}IZ|qe0a4FQJfFx@z0hf3K(^7-RG-9`PS`Rvu`@lE0&3cx-0<XUT!D&QFNtli@<NV~r%zRc0Q)Cj@hnN9A~T~jEhjUZg?NN8kI7z(Nxf^%xH5h5px-HKLWC{{Kgd<_0YhBgwsx`QcSzA)RS%%v_H6#1jm|c=+Q8(x3Kl(%cM9Xfrk;jV0?sq<8J+K$X*h{~8V95e`Nj-vBXMg?Cj;vrEts&UCVBop9}Xg{sec@r!IaU~P5GiAVBD*mR2s-p;%V?&SU8^LeuFK%TQVyB&^}6Lfh%f0<v)XU38-fl>7zQeO#+*FDNpJk8E_mV24EBfA@%Xng8~T7T!3zQCaX!BRx|}0Wp=%Xkn$8iYuAce^dLp<eJ%lobpOxvk{N%a=Acy$aGlvPB&chHT6Q?S>mLU}IDHRHDY7XF8YyLM##hp~#-YkiEJ1|am&$_wurT;H80bQJvdZ4oF(%gu2dda;x<eF6E2F(UOh%i|xN*>5P!Cq>4*9XMbr}kr5Is`%m3_#}J#?sQ6Uv08Um>81vzB)UQAl3{GjM2m<P@SV#C0c5CT<m_!_M*NeI;FYLIg!4RlFMP3G)^rzhw*j?ZZ5Z^*iCgv{!uulP}(B%b@QC?`?J#I`_YyA|E^GZA(xMX$*}nAj!U%e&Yy%zd&%C^ut}hFuuI^JrTMOQl~>T3S*#Z?A)%=;7_`Bq}S2eXLwNbaVWmhD<Wa^6fU}glaLoVn`oTa^kMcAWXHysIWU5aVuTb7{yzBZQa-0+Y=2=yzX%qSw{#lejb#>o?|@0IH_8mZ+6>ae8ssG8yq2V}i(r6B4-@jhl#v&Dr1o0fmo1d6=uF{IC~K@f2(MXe`=6(Kb=sL&;?Izwa<G=LcTHl8h&nj<RV9U~1hAV{1d*it6UoxFEYR}ohpfjw`V?WietgOk6REdoGLW1tu;srpOa^3%m1tgR#|QDWJ$90FxrIs~k4K_(mjaU$k>1!ww8BEx=akpMYBfpZ6^z*_r+#f_CbqIJN6@N-A;_Ae|EReVKXvHO&hkG8Rj}zCrxCLQ7*3_w==Jox_WA-Jg@ZiaxcY2s(=Y9&277-3WRlWBt`I~q#Nd5_n%DB~ucmJq3g4?}E8?j+JdI^^ls-;WKCn!>t3aJ4F(4mv6+FJ35azRR&@goot3nYZBhTa8HlG@t;-zHq!2O2jvJ;G@*paOP=LyASD3BN2FhC^g<$GiDNrY=S4g_vn8226NE3`~&CIo$k&<A4blk8s0#Mm0fm0o7UzVI|QZ6ZXrTk<uMmiOZ;G>-38HhhPheylsUoP`=m_C3<@WJ*dDtY>qxHB_G5Ki>wk(5h`1kV^u8L<-26WL{50XyK!Pu@yiCOhfTeT4=m869x)a36NtA#_iX;QX}<JE5_wRAMQ#OaTYWAG6YVUTth#Q4wfOg`<=Ja6r$}qr*}_fsMS(1Q9!RXr=s->rh46e_^Q9xeD6Fk(^15zMg_iG8tok5{&qcW)0I=5XNvLhg9_dvG{ul_+8jb@xG4k?i-K^0I7+DF2h^er2_e3`_o=>9jAB0Zt8!`MTzz!3jd#QNA=>_$vVf1SiARWAvo20VzsRof1KcJ}EKoyBw`FG?=sF;<m(cyX7*YTP${hVW{#6|Qkvyf}FIe_OWraGL4gcZT;~2V2g@t(E-|1D~%mH}^u_8jRLhmKZLZU4?fS$ZpFala7lqq%Uw2MSx;I*z*>`S0R1epRm8t{Pj-w%37AVrVQ(&N1(AL}=-KZN}+Y0*oPI!GuEN`18CwQC$JkLIy}UgRxgO44uHetldkS{C=61Gd^U<S_4HBQ@iqPz`1z>qsIZ%c7mVvi~}}lrP-#+McWS2mts9f5gGKjSNjJZA#NHS&a&yV0jFX1d51xj-eh9DD#FL_IBTUjw^N@d$yY;D5mI(31s3)4{(+oDQp7l>(e4BmFYq&H$H>@$<LG5>JMg4!A=?gdP-H?Kp?jPfAQb|8e;eDX=wC;uM*oC_=u(}3>&|=n3>f6I?ZnLquzQG=%Z};`t|74z@tF!Jgy$0<<US4?xbCIbUHC?Zn)>24oua3n{bBNc#CPkJ)c8m6VbqP)yI{Fxi{$05EncpvzW_dOM%(3QH~9mSS8br)_wF!$X_xc4cpw)mGHK{50df@zwkyZKAw9t>HRmb;Zbi{mguVRPjuilG{pSP(!xVtRj_)5ZQ2JGt*{IqgU)2kBjMETj0bUW?~6bha6)8M!E-{h+A-tu>wB|Nb2hc5D#%S-Sb+_*BY`6X&s5qdKv*HCY#I(6HKm;OJX14DRZ3@U46y``YW)&Nv0a;f8~y7G-HpdR{dv~{9)<442ZiB+!xdSc1)&b~fC$uUwA?J}5BMXa3cwONU9O4ak_-u6smD47u@KtT(L02(_4Bd^NZT-*KvW_l2E-@Grkn1H4~1^3!Z5JRftK$EIb$tmIiPGy8KNT1u5tszvG1d)!O`u&6gm;v#kuh)xy@$-BsFL^+5A@xGOUUfY!%&8UB2UEd_#fZ6{YD?p;9`1krjg5b1Ha0>+t1u7z%Q#zCh<43F<_qMh8xGs<V-OXy<}IZ3V!GdTtx3Kz`v~y{@nQgYeR#U#C=J2N}9aeCo-jcyvS$z+R?9%tM==4@CU02wnaw<p9MYoW~HQDP9TATP9QE4G>h{R-WflBjdEhDMZiQtRn5+W?2g&3GH76NkMsGH1EO|1Ugz5!i79hM{9>iPck9SbUHFB@QxDv8Vc)iM^2P8PEPC#b&_TiMAL56CLlS&GIB3hxqrDRi0Qf#zg=D6Y^tGu3?8(8EzlS-^%;$+JDxtd`Eubo)1g4KK0?UMbFgNs>Fa1}m24eToJWsSm@gri`x5N8sqXU<;0#q51yz++4YdgLZJf31?j`XtSl0HpS$ZZO?yP~J!1|A~FIk-Ok|ZHmRkhLgWYCM4*qse4kUp-!46x$Q4u<ZAaK?cy@&(RN1#C`YLk0G+uam$BM0;0om9P@3?I7q0MN%NLAw-&}8b}q4lnc+lxi3PzvG3d-IsR$jV07EVZxptV7oVm>3c|`KQvS=6$;Y1*cfndT=((Bi0SoH##ajtY)o1;6<Z`9d$`76LdvM6dTT5GC9FQ4bZV~Wwh}`(d#<uU}8KcrR(K>mOyrMvk2P8}%&n^(fNc`&4@%-MaElk|qog7+)>-rGFVduUaP#gQ4ncB<x2@r?Vua)Y}kMON<TBsu7(rcM~4r1+QS1ky<`3gcRiosi@H6jDcr@waG2F2AF)RrOo0@A3HS`Hp_)Pc**ObpL}`+dBY*96RJ$Zhmv*NA#QBF_kTf5lV*E9taT%M3*`el_Uo756l9oVm~@^-H45TT7ns0?iU#ILd$yG&D$5$gPp*TFH}sw8uKY_CZ`r4bdYyN1{ye7U|5h)~6(qb<!wP=O}|F7-5Gu_Dt2N(v0bi>v?U)H+$?#I21;|MZ@*MUD8~)TI>PZ-_~aWgu_?!C5J@l1~O=O>`*7+ymo71*&FjOF`XkABo~LvD{Bz<IA^l;O4ZS{+yMHvh!!3IolFN+uhdQc(}2{d8M-T_Oex7!M*c)?RaJfWc%%VP0Y?EFEweK|p~T1bPIFO7w3vsKLr3;8I@0?^LN%T!`R}bB$|OFSRTr}K#Z62_%I;kvV@q_&km{!~3C&XHn)XD7?7|h97#6OzJw!T_%4438u{nvwrWgwI;zA26tQK)iJNl5%Jbt_DGSieTTI&1vI<+L8+K=;9t=3|GphJg37e1hwWQb1YWPJO2n2DzezP_NmdrNeS6(=f5X6|u~UdW1+sxiE9aF~9BIF!&tOqM>2^krN#mrhN5LG(~X$5gY7Hj#0*VdF}PWr`l*3RXFzDq0`vumMZv^F26t&{Nef;)bq3LrG2#Gg6E9RMqhWGWEA69xu-hXoW`}2=Pd!L=PKo+e5uuBQ}HrA-q730fzd;44OdZ;-H0=8=?h_P=Gf;0}U*2fddCrP(cDJOrXL93m`y%1r8kWzyJ>l5MaWF6J`S}P+bBs%mOfo06<@O;UNVYWKbai6sQ5`;Wf+y1}q4W!3GvU7ytqRKxhdNc+fIX0!%P~00krf4?G}1=z++m1v(g@00Lk*KmiF(FkuXk0RhK0u&_cODP$h%<Ji#Dh9rML3R=e`BS-1a<T4RiUumhbsi_ZrW6yRtj#P2Y)XPdP4>Ur?8azY#;PCNAJTvU-BUMB3NshF<>(>1DUNv%XC%IxGMq&~kxdZ=F9-gsDtf@1ddWw>1$t>X+kEXL)6haNNrc_zAZzP$~oLVbixgL4|)szU<qs_Qz<-<tQsFhb$hRD>#V_93rgl}>=9f&Ye#bH0nrPDskyF)5E<<$&V(WZScYBZ`*XFLy(5;<N)t-6flgD1hNcvysl4mh37%t*WN!werp<??CXbeo5D51F`LQ5F8!9pbb>H6%e(mV*+r*n@PeSHAbGU+pHU?#0cdjF-2XQ@B>6P9F5&AOQtsIZw1fis6!~mXYtA{v|}JiMFyx5wF#3c$2ALx{;Ke_R4F5lOO_z&B=j=kCX+1I}~Y|LcU|nj!JaGQ_$x-8HEE~rSdTR5>d6a56z>z#3Mwkl0Mid5lh!lWJZ3rmXI+WN=MldSCVrQFHElc!FV`8h(h*gqr^RjzX-c5ktAYl_bQsjQ%&)i7;)Ts=MIYSfvR<daOL;`oUmf8D7~g6M@kcvIb&vq2YMxu%rA?anbq?qpO$@u9;E+7{y|oq6xE2BXeHtsLeHG?R)~kTC|yCR4O^KuM#;3wp^(qka{cm_NiBKA7Sq^L7Vg2$ln4)yYCW0yJgwq7_G%Wh-LZFy4)l;ul<SFJDwa#Rnlq|rC}kp&B5{Mnnjp^u$)c~Qn>Gj+QZ@f%QqZd3Z}LZ#dQj<(H1nYgWo$X+aYB;nX|iXkZizHHQ+jm{ScRnIPy5Wvua&73>Z}|(h7ja6vn0MNaXJ|qwx_ufLS%7qT+VD_g(zKX^KG@v9`rD-cQ&+0)Toq8vXpe^+uy@;Xvoto6QY0KQq<FO@qMx*jFE{rxH2=2qEq8<ao!cBZrLO2$B{O~Cz9mqU*(&=l*orfw87nrhNlg$F^M#CM@lvGjrn$Kti4Th$1A9uxl`AL{vcE-nOVZ_PMMx$*0CJDFWt6J=7GY=%s7c?+h#I{$%w?Q$)vW${Uu#%CRvESOio0Wrjsfbg-h8SMCi0zN(DRa{}%KzQMj4mTUyYgxs`}1vk_KKW#aPHsVXl+vgbcz9&Lz2rJB+@uZX+}8M~KC(dHb4W~7E@Mu-!Jr)8X_Zi;PRC!(CLn&o;vlXz_p&GZf<LmHuZ9TN4eLUe_!j`3O)I+gR8)rD9hlZ5n~@Gz)V^}bFEu2v4CdaaolKeW3=t`yB*vVGIgOnE|%#KfiYiXf=OE^KSO0Yj7l3>bzA;*fD7$C)vx?g3Om2p1ok2*_a}I2wk<C>o*wiD6;@1Rx*)5Wtkm0A|;A3d11W#ltbGL=y*8mWjwIew)&=DUqTeC55O3bUbGXi7u?z3ER6hYP9AE{+;MN%~7~ZmVQy02o9pv6y=M=L(jAf|8~&9&c0HUUjE-Bz5gJSR#<<nkfoKmLlpOnG!*Ue{O=bHb1dRawj?H?3s7RLxc1lQ5e-AF(WU%GsN109Un>{6DxV9z7J+PQm!@y{o5Fu4%h73QqRmw(u6tdIo<$As<e|wg8jZ#~oayf-*xx;JrTHBD*@f0AtF?S_h*i|kK|)g4qwG#WwE53NQE0bC2LXbz)K;RndLJ|nCihN5|1-*(a7aGJjHU^Rg_V&^kQVI|xNUAUeHSbOjdijuxRBqxX{grMLfgGw<7mLs(oD0f+Z)KYc3>B%WnsLpNBj>*Co`i%L-#;wf8XgNZHIr0xY#k3Xmto{<N2MPYX6J?1eagN1ZUfj5&3A`n2<{TDe?Sidv`UkD}aA*@`wV5OZnsy2M!i$cjR3V2{y`5*o5diw8R%UoK>YS0)<6*Y%2O+3FXnczS>a`S6JoDww6e#o^+zj)5m>>iaUn=Z#(d3sOQSl{HEqNtnHmJL&C1FI~tHgVMq!z>sWZi|CytF27D+R`%^6?kZa`8wHa-3QXPaN#0Z-Ib`)BYH%Gb-1aU`Ru}Xv=8Guopu4u3%*OcU}q>-Upb!VbT>1q_2P66AX(;atU42i`kV(1<tiO8N%f#8e81LxX50U1$UztB%XLB7ez+3DFQ|4~`>aBB3RLR7~D%E4Xn`(r5mKe>edF8*?fQN`O&%;KTCW3|EXo8%=lCRyQfoD&t_tduK6EGwFJjF+g)>7Pf5Y7z3N(2M$$OC=->dQXj3>B*-*^)X^8-RZug&#7Z~P%)+67{2JPcsy|)a(OJJ^wDh9n%+d_D3CkaR08R#Ln^lp%tr@(R_drPOUVgCW%V-(suH1h7LhkD7-OAoA&9#uAH=1ESl~w(ILK7dV2jmrS>4b%y{MzUHmJocOm~Y{w9F51#$RHa>Otd5IJnX~7>y)r(wcyya>l;~jgQALIn+xs)!dxq0)ug>l=ne3yt}TTxlSfu%k@tLs+brOz9{_ZQ^FcX2aN|^w1=;iknQ~FP&JiihW1j3Tn`F9<!T(!C{m{@kQ1~gcPd4FV4bc>jmj6xe_*~UO?n0Z$l%}D3|I+Z+v(R$l*`oq4iOu`02dIF@M>S`fKGF2wUSP8o7}|rZmI{?%5<u0^QlCnm}O$XY&FW}D{)r3i9FhAKc?8P4JhZu8t=Zr>XCbv+?Bt{Ny8MtvfmHDx=C-<n&$5WB3Ec{zXAFxI!an{4oKzSvi5}UP#*cG%?x2At-%>1yi*v2zpP&SaPG6(B}f{KKDHme87p2Ta*{b2d0cuHj#(^0+%<6mPY=S3!RcGe9&8n{RRJ9JMbX7SjHj6n5=cy`X16dq@Ys)bgXh2V??@XCASjU{(@`-w1tFh_OiztO-LUHP?%7a)Tn(wFz0+q|Wx$@pasMNdCt3nIyeMf1N15Fq_sEK?SqVB+Gn}osO>NO9OGsDxFPExRSnH25iMIFI5cX*G=OGgdt1v8Sp&iOjthEI&i~>Kv1@__m%^}*>4!5dth%x?R@lYZDD&PV>(1k!w7P7ghpJ^DB5o5gBg<E4byMS=o39^6yj;9q8>U?|ArqKCG5TIHQ)|KFnniTD0fU38PmiQUn4Q`(Ad5s+A<aJ|7HFHOJ8)D@p+i*X)qQF20MI*AR;<v0{Lqi?tuCSA@G+4<c2lT`2n_I%x^ERsHnCAb%Aimj`ejr4&rA-JFKNavF{~^bmCDfsFdWzy_ZSFsDrXAEK?h>t%2Vk5v`>(LY4t$iyU>~4AO<{>so?nUk6#nUd6`HLLp0xy;9vg2M09lro{$ItLMAvs|z=9PfCdhLP0G9y@^zI366PFnrVF3Y^Klz-NMLMoH^|}F|s(u3oR7&vOC5&Gn7Rjg`oY4h98e9~``~<NldO$^=m!V|Zx?(iJ0Q8|hvuy2`%av+jN|y>*8>u9Re{)t7@~D}zFtL&YicAIXsR+odB~5WG<eQwK!Ac@%ib2f_zbBz|)L2tZ`DD~dEh#{%dG}4md*-6IT$=KJ0qpj!6h&R8uwqNEb}jjZS-Ye?5@SDws|t?|;=TelX3Q$5b5E}BMFW=e5t7rf3FEqw(c1UGcl8__?lB=w_=+qbpgFn0M9%|_N(<OKZGs^A@(*qaz_AKA8$=jI`aRN>75>-~(15k}l1$3uAj^zEWm<s_{W`(VGp~{x767{Rvc%kf<u$y?$m@G1t9Y=7z0h1;Fc}&HMc%-lJWK#NWY<@GEC?bFTqTA2Mr#g%T}#}BEh8L-zw)s3(+~xPpjI;tx;s&3acPvYE7*dOP#+p4sN10XSF<z1d3CyT;21ZnaZcO4bML)dld9{|>TE$NBD>X73c^GbQkV;WMP0%!GWfFljMUf=+|3wgsV}T8YBjR?YP>J{i71)QkEvBfv%ALi>!+SkA4S<#cweTq^MFb-uh~|`{R=1+3TC%TT#6|V*Cw~D;_hMdvX_bAx`P?x5eFI|fTy_lmBu63oHIhB7Vq~)6SPVmI&X9$n2eUZ9@Xjfq0)|>dgcfxpg5D)CS#(Fa2xpUbi1hpJ(5GM9qG08){Vzv5|yo=rMyodsk+Ai@G3&qolt}C%|>Bk4s>$CMu?*2PYyQ`J%~mP`54&q$)OQkWzZ!2I(jlM?$52n(HlCwfp6&_>`zIUT*<h#TH>Qw1XlB^e!Tqdcj$y!N$(wB2iDNtd50ZjOA`>_3V-Jrk2hc?t$C$I(It$s;oKJxpe6tly#NdBJmG%8Jr^XzI*lngZaY~W2S7wb@P0Cs*7g97ekcoZww{=hgSaRfWdihLhAm;auxNoNzVK_6nlYJnKLthTzs{GVVu=HFGy3yY&Tf^P(eAr3<d*DpF{*{@A(9WPL-#9FutYhfsp_wI@vnXB@Fh)^qz4p|Td2M5B!w|fIxgLn3F%$$Q;^R0_uc8PJUdZycx*{n9aVAV!AQeNq{fgF<qkmYyV<f`NTc1tx&j5cqAXSIfhN!?$IcrLz!nf}xaa%~vQ}G6?K^Crwx7>YbjLaN^xxJg?1)9$d6tz(VAXeca)eYp3%0_9+e>T&z6lW)+O0;yaUF)7`GMZgMYhQsyuB5V0kHrcLBAmBvZa$j_O81+Yj^y*8|QA}g>MJkG5*U+dBkRb@`4vo=9Z4|kvjX8Kg}qdhObTyL|jRr^6Xy4y(s;CyTSz?p$BQic2W2dh+Pz>m>W-pU|8W$%HZ9`#EKMF&PvRmnwvelFpB?8ti?AsT*iR4xaM?=2bH2dAP-a-_eA$h-myuKKZs5L@S57h$hPr-0fZd6av;$7F0U*1j7p02S`J3smXV07L`;ENbEuFW`IQxZf+9LGqAO-;=5M)}iL761w~dQUcZ77HjQAvxDmzl`!@h*aUAQ;%Q6Obzk@Ka)T*2^Xn&PtNI1L^azn^Q{!o+ku9&<1+OrqlBcV?|=4fY%7KP_&5*t^LW7I47;+YhJpwq<a`u5K@yK}sXRMO=~q<qH}_a3F?kUue{Kw-MX7mZc$aaDHLx1Q(?CPA(YfCB{h#3&z@jWQ7FKKNon6?GmB6A{M_SCxs~>c^(i@pZxIBj<JogMjagSq+0i!zvZjCoE=RKb(^0@G;5G}{!<a@-OO`CPN2Ai*0+uvc__oE!N>Y^$k~iM^^aA^!K;v3L2dt1<K4@XeX5+FZ*El_!FI_|1UAHR#K>X{N*_}M)?NmG0Apxpj+g>g7fevTR3eHqOM!4g=ANco?1%_9;DA&A2&KJb_N!E(Uvo@gm8D6zPf+^Kkp%Yw7Z3{ZQRwF)NJ>y1sX?D$?9*FF%QhvSDP3D;+|Fj?Ai&&&P^n5cF8=HDIAN_y_)+1ba?7(F{LjP<VZGFexFhvhaRd)*#Y4ep9xOpd;t|O{c+?qIt+kE2o7!wFsF8eJd0<2zaJs=_;YM-pvlYHN3Dv`GxfB|vPzz^lgbhJY+tByN+NLKqx3)pWDy3%S8RW~Lc>TH#y4)cEIEvI&s92%i2Q+xcsC>y0x92058Y{o}FMk)n8+z*LvLQ#MFqsa2biLgyi*K7O(D35{ruK}o@L9?>Z95Lh_2w)Rsc!8InfViKY0D2p?$$%j0a|^cS^WaHXG%AEi6c3s*nT~fu_~OmuoTHYY%6NZW$&$V!{YXjLPq7*S(SbT);5k+$)B}ta@9foRzG1r5P)PU|4|ICR%>C4O9mHj?aQ@*(mw#e37)hs7nci?=NRSWzcnDDngBfnu$Ft&Z>zRbJYSA=%4;;bS(JiD8|`oIGaFpg5}aTPhM97RkOs-9K_L8MMo9Fn`#@Tl9_fNCG>Y=E3K~UXvD-^rQE%~ce!6&w>E-$tyO`TWt4p~KWVLqE)sG6JHWmE%_^tmG4NXJIBNl19F+cl}%hJ@Kih|ff+eicm#mwJ+d;<`*x*PXgde8U+uSq|lY}GbFK&&B>px~E?|8&5X0ACx-3Ox3+i3AP;21vqYYiXdgj7*fnmQoQG2u<X4je$$&QR1rb(YGerrPCI+od*uE@Eau@^c@IcwKN%bjJ2H)b>n;uh%ez~Sp@}yK>HQKzr%cy{A>GGQ{=1y(&uNpBLHoRHM*jtN2#P&8G-Gc0JgfQ{SHrsVbg18+*n#2VgFRK`_F#RVmw^%!?W!>1q?zc0z6)ZqP@L;X&Rq}y2B0x7POp~_5W(pMS_+-a&F0O>3r>&b|`zR!fZ$gv~1;2@}5ZGptdU~RUu5)Lh#Oc4sPbbq=krqEX(`ev=sG@;}&vn7kp+!BKoSB);22sgqAplxOm>T$Z!wu67y(5!I9QKOk5vqWW4KcF~aVUArZn|7#}WG-@)cGS63AQ`(Wm?#Ss@Si~{|PS_c736g3>VRx)=){^7DNxY(l_c?<|A<<)ZQLP#9hju1Y_p0u5_Vwf(@6*0xfQL8qy;o-+(T&_)9V#?0^>zJMDor<e?b{QOz&$9pI{|BNR)j*!GtiMWxGLHDxXOqm>k3i|r?#(k;vg4bQQr7=p(%1G*g#AVxvfT16J5sg~Dw9}pW^3jD@r<N8H0_^qff}x6wI;Bn_^9Ak7c!HF&fe`D8i>m#&Ja_SVHR4o#-?fG${Uy__DXtJAxS-k{aVk0qaniScZje()#h@4otI+5ZMtX`-P292eQ><&de^0wx0L~q^mjS!OLdps8GQWG_W2azyzW|w5)4bhRi4Vn2+^m_Vs|Y%BfV=o0u?$4aMP-zontcelmc(H4d>D!DbJsTwvw6EE29kejvZ)QxDQIGwYIVylvwR;LrO1!I|15;^g1QzXfs;ZYQ|XR;~ETl`#(FHR^gKC<1&K-9Hw>5FaHAFV$)1a;m7-K#T{`3t3p&*-S-Q@qn2}!G1?p6-7P%zgOA=lBeZ#17VdOBeAg=b_e@O5_GEG{^gKZ`mFnES(_^mKKKZSe5LNkbbZ6oyy)M<yA58ARlpHy}J6EnTX1Mm3n+<21)p$bG=cDi|N%v-;`upq=n!YpCW%<ExTf3oE6>Owg#?e5+2JBF3TU7X0@OW!oM4z>p?_Er9acob!wpd%~rao9;ES3MldF^y5JOy3tafB-<$Q6}hD=~v_Fr=P&`oXHGeE*_-NF^)rz|^af+Ju9TJLQbE6;&bwiZLB^i7;shP(J~i75`H>cGT_g<jCg0Td|0`&W#M#3A;>`PA1evfkAjk5K98%$tN0^O+-UEv?2h7xyy%vu_aEKuRn;t4*A{8qY%-zs;-o6_1guX*uxg;4MC<~dL!~n{etgLq~CUggux_h5qiUGA1L^9T>j>ttoJO>Hpa>k+SAX}Zg&kA`A_910#uH$D4}o=H_1NAh&J~cU^G>D`w%6$Iszr6Ddg5i&D2}*dA0G<<GX-{;w9UoY>JOsV^yG4%V07VbuY@jXZ0(H3Te%bzY!{Tq8N|O8tYY1@85EwFwiUbixAvxNNL6#8?HOihmSX?9zRn-5|q664Ngu_rHln6P*685AZ9j&clLD_OlEBKX9p)7(y$W6zb<Mql}DF3_Ic}$rVomT(OO4}GvA<jpqrUDEA*mBgHmyz8D&DEUSJYU47!wHt$jh%2FROW8?(qbNrhV(?f{X~;P%==SxzbAo|5VDD}J=`5e^IU51_0vGlI@WL(EGAy!>E<)OQzgf%P@kyy#1j@48kCMXi975||>IM2wKX3A#p~8fT_)qYy&l`^olMF1u31!W~D6ZI%SEmMaw#9fHvQ;%u8jw$w43g$NAx_`eKf=3WiUyOXpI!}hjpJzg(mFr4%@aqjA1TOw8q!7tk!K`U&MDGi(>Gc^h=$i`rf4yt)_4qd)$MB7Q@0$7umOjl0e16#lI4)vI%0A9Q`K2wv7cwF3K;V1EiL`5x+1v7A;-T>Jlq)+?+Ba1{bP-H#|;biC$w>@d)1wd9wGXj1+8bZE_GE)NYYOfqe<p!pkG{uJU+Z~5P+R(TdUJ$+s)A%|~1mgUznwhK@9lc|udrT^t!$ln0{b6|`jI*A>r~v^q4k&G|%r<0Yx~L>wRV<*PG_i7x(Lx!QE2maSu{C*ew)izGi2OOGg2KAaqRDa#6>mvt9bs=$<OLUm-{UIt$eI=N0&K#D3;bt&Qs)lu+=Q3-EpjjkxcX-t`|}4Q01<_WBlu%;pss0tM|^&vwE;SaHHQ1xc$-;cz_*t)A1R8YD$+Wj!{ML!C~_VHgoddy^c62g8{jN?C-8GmZMD40m4Xs^B|&3(R`QOX%Y6A*(2{bLkfmvt{JNR`(AfW>W|ja=<~lzDrgDQbXu1L=EXYQIH-IaDCn|aMZ7mt95_;kFu_Ue>I*%T@i2?PZtuuC(!)rez5)pk%FDY{3?5?+)k&9z#{qH^Q2H@xZ)|EA<>oDcLX7_;e2tH_t=u}QmCocQGH{7}-<4JTZ_j}tJydW!QG;9Gw6a^Xb!kQf=2fX8h5c=>ix;j(37G0ZtO!hr>ffX8V&vC@IPSu$ttc%04LS@!^Q6txj5nJ0PXWZWTyE1Xi{UH~Vi7%~0psC^oJe>`ie6YD5ql-|~*^L%5RJ==BU7!?q#z)JTG*2K%RVH~(sY&dUJ;24LZvmL0M~+Q0lYTC(k3%j2ZG~`dF;<qCtm|yTtgvrsR^`;60GHkY41xe_ek2a#0N?=L0KZHWSKIbt-#J1iIK|jt2g}O!#rSp0+`dUOQY(r?G@V7nNmo><B9cf^SFW&QQX+SKrl>v}k$c*%(JCr5GbxTjFODyeOWKPztltdzbBoAyc|kQ2ZJR01Bby|gISNULSu#}~%Ym`Kt-d6BJsXdB_^us$TF4<kj;C~>h3pP(rVy9f%KRTX`O>>c<dvs$lPX?3Rasa@nuG8?pnFGVQ?4nbA>nI^AYnT@httox`Y%C3ua{k9nGG?E)BehM8(fJ$*behfeW<3Hamyy!bt;yLR`t+Mnd*?#zA0`99QnY}6gPH7$eEtC&1Q!b=f3Jn^EpA`;5a8ngha1-H>@A85u$5VLRmLep+i-N)1uzx)Nj-Duue->o`==+kVZL5#5-m6(ScE2=M(v$)=U|iAyP!-MRVmdVLuyD@D7~Xhe)l+WR!1cSe+`59t&Nbi5YRymmVI+<uVo|Vuss`K_t@4l!dhOrOQTKq(~J*NYl-F3Rjsn6aA{E<dc<e$<)cX^pR*)60Ro-jzgm8=F~c;eyv};d-6BsmPay06`ztYZ5-idBzw>wr)w2bGL^Y>93oFzv+WjPo@(`VdHp0+k5f94{5_3mY}3q(lE^(ZF*+_BYSZX4O<pq%jY%}VRLo*_>m8cuRWu`Gii%989CnrJ<;fEqN}QdmtXp|Zq$gU`WO8&<mQ3j$w`PQVDGFJPxUVUut<Go2s!}gssfbD>k>`;~Y1tivsyvx{GD6FcH8LS}K2(ZJCDUrVA+d~N8da{xVTLW5lD+e&RB4`WK2s&(*fW*aTpr_R#2(f$4;qbfKh~L!6AIZ3npQ8JUtOYhU7tB(zG4}Ps5<eCRN14>6dQgzdh*w)rhKwJQUO8lOlum{Z^T$d_>T?igF{I#^6|&=41-Rq3O{|g;^V%XdZcKnBA$>@JQb*FW?uDUL`B<Qt}0c;aw0Q!T0SzyB<5nAl~I<oW+d84nKLDEes%u!R2;v^XZNV?4@(nn*VPpkt}}BTy3bsuULr*%`K79IlCNU8hKxmu)^gOQMv9eq)dq2xkmbR)hH)a*HmNrp=&F-Xt)~{_mo_BBdF#_D3ek!rxXw=HHM*IaPf1-YkHqj)_Wi;ZMm=Q4)KAq?%=r;fy*2KPiDDb3NJ3**4pT*vY>3;>P*0D@h5@WIcB8o;gLMfYKnx^BK|vbGqMD=!Hiiw)lqET3@di@q*4!LN>NDlQM`{z9^Ja;I92au6Aiz}TWZ)1(!cH)7a&H}>;9DLVq>K-}t<B=+6<jNhb-~E)dN>ZM_Ig1h_9?gaBD&L~L+>Qx*0hiTix~fTT^6ZdGuw^R!xkO@>4@9m;$fFEXb<nd8wjIP){)gyt&}c|-E7TZnf8g%2(31+V3a2o)*;CR=dEL-wx!ftI--YQM5u*#5k$nfQ(0B=VV4@u+1nmUu?c3~UA&4LvBpe=5CDV0nNItRSH09Qk(0{gmxB*R`5zqo_Kia{_)<Hj|A6t@jvWg%v88KOg=-tpsB-qHzNkg10_i|mUg~&V4<SkgRqb@9HHx`OYhoY=aKY$R-{6c~Kubs_P#S#cg-?eMM^+YfgKO?)g!TG%5oNkaM%h}Mh&@Rn;EN8|12fmIP);)tsg?Q)XNLsHyKU&KDikN}xXS^SI1}2JX}Qsj9C<uh6DIM#oYP?q=9?#uLKFXMs>2lW)zeWUc$qh4j4_=*2M?4mBzc{ks(<>H5j2v<in|qTRT|4+Zsqv*<sT*vg4UxP{D}22Uqy}ERltSKt-jgAV~C!9-w)L&=NEqzX(nis)ri}d$|I|Jw0-NOohYfu9(C2Gr6(h#)c%0A=4u92HG=$qbcDM{#s#SN*{-rV9g8yN1hKSB@7*$53Fj}rX2wkS*sB)#yzeHD;w*QDxY>V*FE;h27nE%X{Bl0AZmJM&g*2++Ku(63rWN@lSHdox9c+!^O|Lc)jt*0^|FllX{QPk5>g-y0EviEyBlq$;-U^am;I`Axtv(@HVdtK@*T0|m`2G_2FyAMN6?p#*RJROkv{eg34NC9e%?^9_!4^U~?~mTkcpva2y(6E04rgFBb_$J9_Ky5SB{V#ZbIuS<ylNm++;cW`b*w1zTDKK4C{zvq@916YDxDsSgplaqp#xX+AkxMkxdO&?6kMiAftBfkztu`OA%}V4Bx09xQUDM{QW}Qhk59=(h8GJZSt}!#W8y`SbGq`H%hh1qGSP5XR>=&|gpE?h|7kGwXgG0Rnq!6ziI(v{mY?~co1=SWQ6RfuPcdr>%KCR0z*#}_R0`|Tu^FJc9RB+J&0rr;4k(~3{2ctZkPIsaU<;iB4kr%-;*OKh@TbIubGM+&Iu9BoScUoI2KUkujWEuXQxol+ec4NM6V%Th`anEXX)!($!^2De@#?c()B2{vPrdY-ALJ*0ZUM^hC5z8TQy$4xiK)4N6lnStU;xr73#2b(W3v)M6fi9T`52C*U2Z$;ivW@w1K?@B&(P#&JFNCh5VQ6o9W*>&BL`OSIyfZ3N{c0sq;bc{8;g2s<?0dt@oKLqzXZ$vi{>i|F9#0!f-5YpNI8G4x07wmZ*f{23pe*LOR&GRi|mqQ3O(eHAFoeb3{Z@Zl6(ge<8&KzJ|w9(Fd_-@s@!5|=wu<c_#IZpwg>s(z&bONAaxUJz#8mN^zMVS;+;XS4U(Z*3v`OIYpJkAf`L!kxkyz^ajL~DsWx*gM`(E<z$t0Z=P=sH7%W%3Ratbec1|&(myLNF;RRL>(O$*dj}}Ssbasis@Qx)F8)u9^784c^_9u!#5bv-18FG@dkUygr8Yzw6VN5aPwM=NJLpAc})EAOG?64X(V(7-?a&->9>3;~&h7M+M`wKE?I{v2$x&Uo5GuLve^R|HDc$`8Z4t!S-`CAdj4(#@PzYnA;UDx=#uoBW^?(X_<($Ik;K96VU5DWlWeLPh{o5k3yEfI%I;kYKu+f9Pty|6-s?77>O-$y1q1a%X_OOWL%fK=fU$Q=k$J9elS&8*I^W0A8}zB3G0kl_)i$13etBm#XwO4rh)qdJDxQkYn4`{*T)CSzF}d`eUDgi!#$CugLGa2zyI(fxvk)@YOC{VauVS4q@86IdX_*h#cKH$nm@p(sohewb_u#4m0LT<dXZiN#u7EaFs!@qc0Kq3gMCrorIpb4l4R{+nS#V?77OpLs{onET7T7D1@y!l<uF{ud-DV4FDPj67-<MSTl8$wwi>lAxwt1wI3#Z;G!Or$FDA7eLz?*FHy4j5C&Kj<YLY<Ok3>YK;e_NV^R*w}$nr4uF#WW%5J=k5Cy1tc#h4Z`t+x<@y2X29@m9fk^xTh0=i#glTJZ?3kzCmo&XT)_k;j;ouH9%pLP05uF?otkA6WF}ICw_tsznn;sBI7mvKc%peCes~Oza*WAdvmD)8U25G<lE%cKmf(3I|lR^zGSsQHU8@^t;yM(_mcDxG=apSPgqyD#nK`t%Q2k*qJWA81}EPMVQh)Z6*LSgU*&DVMaq>##~j=!QpHZi9L$W1a;eHOi`&4mBUSbqRP0J%-DT1U0a=z>v0=u}xDAF`<e$jgklAg~1=3;O7Php;bKyb=<DI46TNMdM5&-;>%7Hp}>t^=ZN1rg8W{<$a&4yp<r=SQ|;=#o5Dzl+KG08e$IFE;kjC*Hh@v&ob&G0}|9|t&jA}=$q=mT&;)<0QQ=?u3}U-e*W;t$4N6JL0-xmb2rd;Q>4nXqkFe>6FIy(MaOyRVxaCF<c3mpvkCcHS6PBVH|qjd@k^g{yQauzuCK8^<dzQLE1oiRD^Sq@O!@}VQO!P`)1AEAZ3?p<HY8XG8y7ug+mrR>n2TJa`3xU|7QOFZ8Zd1LX;eO+O&jqy`|_*(IWBNUfE1ApFz7K_1>9oOMb>B>AJNfJvvoWv<Xd%>2cH$242(inoyS4@aY<5}A$GE1PsjKoVKg*Lbzr;=t|H&gm4ZY#m9Vdd7PR*65lr8uKU{a0S-xw#y{akNzF$61$iawKN%8ZesTtjAkQ~)2z#{xku8-X=zlotI)sg{r=i5eykr?;^D6U;4%Zm=SJWtMQ*8XT&I`FK1U$6+EM%MNK>arDuqi^)5d03t1{Y72C8)8&x>^_m47owc%_g}*Ud!qY2MSA)A0N&OI@Rhl`K>9vQKt)@MT7Zd<0k{Y2mTTo$nviCj=&$psad~@6wtwoe$Zb#kmN~*t<uQL9sp1%`JP=AB{<qZYytegb7{Hx>-o-U`9p+4>!x4oE0EP>esT++~E3GdnRU`5C72{xYn~g9jY9;Ixa`}y*53!tr*DHm-M790}2x)&;Yoc&r_wbjn4rG?*Rjl>!8p(8vQ2pB?2gZsJ+DI!i$LSqxa<GEgOq;wYkkhPfZW+aIVND+@YlPO0Gy~GVzRG+G*C4Cf3y%1z39?;6D=h8Z@NEWrs$DFQW1@(kjcsVQp`-nuR*de@4Wc;mznZ^yy>0l&5GYAmIL8SH2u*g1O)Br)g`v5nrJ33lX7=z)2B66`;SaO=QwTGaudz&kpOYvS?&qasc23#WSPe|jdq57?<@@2VK%SKISYVoJz<V!~eJ=|HRO4xE!iCseOxA&=j-teT`?<;a9NvqxYmr@Ygl*AQ-O0=gckV9bB`6*Ao{jh=NpRl9aV;S?SXusE1nwAC2guSA(_ZwWVJrNcf&0XW<Zdv0bKKqGbnb#TXNq6SvK8ROFq9x}b78Bs=db)~?ypD*Z{cc@IP7V88L*&2e|>`R?~lAW8%GDySL$x>m0h9Z|A>2bKZH>_O`aR1o7{u?46D0kTN2dX%vqmCKd!-CA@-a<P-=8NHr@`i@!*fWM^^&^uL{}g!1|<oYFZ!DS8^o2NyuKWasGN@tl!DXBWw@K3XXL3HfUCBQ9!C9yY9iQ4Z=_kK_rxYuOMKLufKsiMi!Nk?Fut@-fs{-LxBCrKUbrEBzd}d4D8=7lNNEjrYg|Qw-!J_u(<S2O9%u_=oJF-s@)VE^6j_3`VqESz=5z5_J81|l{$7)Ku^uKnZ+iKSEPrRpv3(Rxv8y;>p)x!{7VJe7Zg1v|EtD*<nD9a_-c?lK2b{*j@xG_GquLP&p~BUDN#DSNGgWbx5E-v*GhNE&Q;TkMD^BaDV6kBc5$K$mVJW{iFsFp0L!td%e!If6W5&UnPTc;OP7y}^suJBa&}3?v}m-(UtY^7ZpTO!d1poF-HK@|uXM!`gpgfy*_i?EvX6~ZG}TawSg~7^p^E};$%1+{HoZEKt}fvO?5(dtBp8uWxP}2QzxLCzR&4A3WEcWH(r7{dlDi5#?^vRMa1lxSSh{Af^!~+Bh@<DbIu<i=!xDlr`?V7+y+ucg6R~C*AB-abtegX?BXKiC;7*394e<7FpSd7`G?S!0;&{hs6JHC}<y%{awuT~54G*fCp@bhd#qd)FsN%doPGs*)G9^{+M1-!8`oIkHA&l?>>;fVKJp&dg?l<@Uy0?4J%QjA((b4&H{aiyhJj91g)oaepZ#(Ib*(FqYDqr3EcNaQ1F)C3m{80GXHFgX8-tjqy?*E``+Pd;}t3HRy_>LXy$AOVpmKRhF4;C~$Ku|zM;z2^hXEd49P0t$zD;XkebFKe#h+Ob<qguTpYpJ9a>AH7ywc~ew%ojM64|iX__u6fI{?Q@6y9Gvv#aipq6yb~Q!Z!y0d0g+<ueX=K_h56+^1CFD%$jxMtvkbAhuyK=#f1y`6B#~ixXh9tzt^|#b$wfRJ=boz(~r6~oDmN+8jU8Z)Z@!e#D=?LyRp&tEYX6oprNJBig1L&@@|6D6C5_-0%>j((kKi|`C8nM5jy<X_HB&M=cIqKeEf3!!Yz_wjO^0NRM2DRlApuZ9?4YE7e46S>zL_t5Y)2kWlG<Rt|ROP@gTd$ZnlVw)gl^9L_o{8nVbFF2cM(AtvD78caZ`_KFmXZr_Cp}?ws>^Gbm(PJiOavc1#Dt@ExntQ1imnEIFsffk9PYn;3k%x$6ZZKSy53@EtpMxo(-=bw39Y0YK!r?-iNcb*sBYk=wtOArT8hD-277R_hX7cv>6Mx_Dd>$5M0KYWciL?wHlxGIqW5@YegRujS%j*Ld2f#WOdS{9{sezm{mZRbOwzI2)*8HWEh^#!GoV*<dI{(#i&XY?uw!Z%V`b$8{}V->biV&aM@x284!&#sw?uW=T7NE+CFV_W7J}!8`aob_4`KB5|R7?xlnpaqc|_U3|$gY6R$WVL???AT+qVfYCxyu;NvoV%f;1?9q{ky6VFt@xg6XbrDejghGG$PQKrUZ>5v_-QMpH!gdM!c}suNvHM2%&2i(muWSh&NBK`mZvJO}m(j_GPp-FrgzOIfbB_39j?&+Q|MC4dOaFe-CHIs3|MEqC=YFyu!iUo1zxVw85jwvZpW}WBWw(R-+F^I(eUy%!<9*Jb?*<%=Vy4RD(JG^vG#p(TiH1!$8A*mw(0#MgXqCw*!{X3RhBcUzCklm1Mk$h2Z7SVNe0YMmlWab#`dJIpM=d6x52drggl_W*A!mexi1-ksPIhC5not`Q8?Q+o)_E<tV4jTUw$;4Q-nF;?AU^1~4%Wf9FYCe>c0%z4K_VE8&1Mq?V6EtPY9vxspaGFHny|XAZ;d(lEltsU&zyDh4r)cjI5~B0A;vI}HZqPdkW35)Ws2scnE0&du|5JpBMuP^C`+e9S#*PA!p5T4UJCKpX>lT{C$_#xyeTJIO*3c5YBUOM-stS8u(~NAu4<zCIAMTwfJg*Ez(WBl2YP{p1{d#i#hnk-0fn+MP(bT+Ivq%-15JpA1!1nIOkvDLHEJS)Fd!Kjy4G5+)umk;MHhvd6rTiWhB|D%MGX!U5C#CzaG{h|Fgd>-5*{3Q1B9e@y&L4cT@piCI8nuFPk(f0MG0i`pdbMa6Hx}Tjpv2MP9sZoKNnLcW`<kaaeHr(2P=C24lYaAyq@)+p||4*Bf6Nt;D*~!iaL;td%LZIsEeHqy5sriOizETcCpHf!Zm8n3g#Su>uA(Ogf;!4bBs%}JGd~-&C%W8zsji5U#@<)#<$Qt=h)pp_}Y17j`3Ue%g8O)Nyx8b%ZKitdkeQcetgg0GMh`0|K0lB_4ab;4L$m{`^RzScPuSnkRSkL)_wiH+eIgvJpyCXcKqAkwem-}U=^*63Ldua+g`Y=@9ZS^Lf8ypg8Yu%%Pww9$p0j-b8<IA`1oIxPrgTYj<C(2=63&JlkY(%pME;np>s~UmViMd^4~D-ZrqnIIz*soM0<qXK9yF{&D$a5^{-l;&Z?@5#yln+sna$(iyKpIgW(&LHY%RCb9BC-KHt|DZ)PYma3D^Um_Z-s_FMHqeNwmk!RPJPV(QEts?!1KbhNe5wT{;n_91B+OswS^m(i|S@*{(-jOfF=8&;SiW!U{(H_gaUj-<gjx=yk{UJEvsqP5my?%wX_*B_gs@;ztT4%@kL?l0*zzwcWC6PJ?}F=i0?5(f5od-h|@d7`nY)Kz5RaF(i*DtUTNfhn6hdZi-BuGF=zD_An1l|i+J!OS;V)IXl8NhPVK1)~&Xin8K2rj`{Mx2~m5QK(nTwGb$A{oZ7qMbZShWVu6pu1Uml-x-x*FIg<M_>KAXwZuspySY!)jD*TSxV=f{m`j$X^&Lr8<+@H6K5KN6<%t;;-(%a(tg3j^I_bV7?~|;on7h=_u4HaGT?<Q@QkkuY);8}1s+dNGRT&LTh4uPa87oJgB#lp*t5#H{x=l?-lZIbCYd5}0p^ry*p`^hud2qBeIVzn<uCZA?=5wlcUoBkaCWh)~#lbPD%Vl1mKw({jwklDhT%t?_i-=eo$~q@w)>Sw0R=R;!$Fq<nZ{oRJoHv_@c{(cCI*#?ZG|*>v;bgAlsrxL<j*g0tsChr+-hKa>9Z0eYV{z~(m92<Gi2k+NVX2sNF?AhkNmlZbT$pe$ILcXTbz40i#@U{hTQ^Es7|f&9)R~@(cG~r|Xd`XbW>!cU^qb5L4vQ|!&Xsar7=W{3VFB@6K2z7iZ6<-wrUki)<IbCtI77F`7A0B7+(e>boQ9dCWQaN%hG8gpYsVzha>q0hgJr^KCTYPL3bR+tx|k0OrJ$Xktu&fRQIuwFe*}>z%AB}r5XD>P=Tl97b6v9)JvONbqhT;~PSXU5Sj8?DuU=F-MINQFL`;iDlP+zhYw2RRtO})~v8Rq;kB2$ac3P!ViGZeNF=Q?g?3vt|b2~aMNLUgisIDot1XfY8iD@PpR>YX6Qkm9luw;<Igb5KOtJ1)oM&qFz?ha~bFwxLyi!~ZlmzpA2kimpiji45M^kYHdZqm$Q9t#fZSVS7l#??4Q(WI(8m35gimG^mBtKy+hy2Ct`PDNrKWgVx%ltM4CWa400Xf$e}$z-4kr6QqNv#LxgEFc~W#=57iv{_}bR9a9RDw@kFh^9yENt!4Q3l0voa7Z{5Ln{zU!<chM3mC2YP>hc*j%0B#4$aIA$8x6W@hnZ`s-j>Ht1ucBs;QHN#6}{~z=HC=iG+m21yXIL6`d4So|+}?5(;TLg7**-oh{S>zE1*;KnP0EAc_G9L`5(=k%k=~WFV3N`i0RSynKidK7tK+K(AjmIABnsV+Rfop7U;Sh<^Y(@KMRAE*={CKUj$8(9eOSEDz4X_u_*C*8mM@JdO|D4+I+=l?UgBhHw%(yx1TiIs;FolnoI+cnqZBaF`{cd9DMu4{!a!x&|yn?6?iP6nN3WTkt>#9)JOi2~H5%3P4`jp@V!NqOv30AAoQ`p|b_zPk^QUo_1d|9fqOiB-4>FvyDi4IPLR31hH1CQWT@!rc`-!Gz~<fsg^QC6ligiTuUM|!`gMt7)-2i3o-=CRxy$0)IPRn6_Yns!5CJg4>1f?qbzSq(Qd425Lz{e>b*_hHMIyx8;4@81`6RY{H`&Vja#)M5erj`h}a4<F?#_W6LavvCw~Iok=wiVISG6yaDfKRPo+|6l}bA<E~@(B;h7N@oOG#6N`0tHG%rM&$;=BxftqBYNC+L(%Yr~eLY<3jUnmCtUViU8LmF3g>Qe`mfI1G{-+E)H=EkP2Ce^6QA@{M-5NPek!rKNVeXeH&!67m|P82W!s^GlQauK`i_`JHGf(D5q1Lj~t00t1i0R#Y98i_>Hb#!=h4Vm@xUS4b6QE@*r17*A;mWcnIK5w_%KT$qy1W`;>n!Rn&Ar1O?$0lWaklWYY`Fr!^W$WU`k&{U9w&~e>T9F-2s8)F{>3rsd#9eI{O7!(9bjR=7nhyG9rrssubc238Rh4-{W}zABu4rvE@sP=(tXFY?=g)5nTE#}h0C%kN(S1m{ND34n!(z&`A4)~1x!)XnFm->Ll^QwGyry~I_^pNOqBv>lqs!%@na&wREf*{kn+pEMOoJ&B4GQbJ$uVUsiQGlY^8sn4Qt_S>wszs{uw*_O&E*PxJo7_8E^}&>Czs2Gf&pQXgv2I`Vql&Nw9(-h7?aLJ-K=wS6EzIPd3Zb>48ydVoeI<JmRu@Go(fWD!oC1e-Pn^iS)R!xosGE^lBDLTJ(`*eC`HLlnovdtlrdLiSkAC870XkRyX%!`v5$_|l?r54=9EarM3JOXI`%7;>RQN_)3)B7B#Hv4Jg7uBTDlXU2m<p^03aTai30+8I2sH>AkNc$)PaYTjg7@g1f`HX1w<6hAfgB)1{eT<fk40j0Doj@L_hY#cfQ2bn0ACEzRVka+B#i!(Kghz)!9*`<bla#InoOj<_gX_3N0vpuHadh{0&BAY?t5%h_RJ-S80H6tIuaJCncuBFk3I#Y<cXlxqEL-BB1-08^?)an}?8dgsg6M7XWK~&_D+j=JX0%&)3R&W#FeHz&s(uS%byZmRHwoo<}0j*aq#~cV;xz&Jhuzt9w%D0P`7Y=Tv~gzru4MvTuP1c@v_+?@yUS0iUWqP46>77{(?R7}+{Vf$Mg9Mi}7T=PxI=Lq!}})nkZPFm^GoH8RJTCR$Dkzq)HscSAY}^)5D?VU`!hImxJ(Aw2<z6o{=~g#G7|;&nW_0AV0Q;<W=4C@N+vEP{!1$l11iu)z~$3>I0yw3STO#bz;#`$KAYiN++7l?26_TlTID;i`#O+Pb{lqlhjq!I{&YG?^3v-U)KA4Up_UM=tJXO}?8aD#FpC^6G)fO@U#~QwZP^VM4eha}S6#ru9OAOIXVNV=|8v`i(G0m~yg?S>$77Yf6Vw$-H**E&g!-160z&0_LH91VEj9d@_R83w?x~wtCI!HqE~5--DyW_4T~-aghkU6xzlgGypGfHrTqAqb;D8o;FE(RyjcSqTGxvP^o9rP%yM($8e{(MMwndM%x1oIlgW{zK{m0kBP|Refu}^4#e?4`48k2+O5Vp!}C#d+BgtB&|Hhs1aO0M<L?}9Oym#DP!X0oz)zbCeLnw+y<5%lthy@VTQW=8cNwkk3#$SVQ{CsI;LmI#vuqcPK>#eZ|K&pI(EG|&_ljgo-zp63QhbEF8-C1_%)12u-47l7ja$hEz;76C8)vx78_?8OEFf-BFq;?FNsS=n9nCyO0a3%)s(*9SxV7IlI(79TLdGLndiM_NGRh}04QO|Caocr~^K4B(FoW?_LO>a7;|C?P<Lw0o86d-DtaZ~vDQu79=^u!;%*yPB?I}>l9LH%-wuK6!)IiuyXuKr_i??dvhqc>KW))&gcI*)dqS_~7uEm9%V>t;yp%gkO{Qsn@q_-|>Z<y!Jui#=yed<m36>%uCe4X!_%C)wcH`iD1l76#{naxZmJ%~@1uCOnKbTZiUTw`aCNDl5z*k?EoPrSwu%G~1pe!@=F)pOr!Kl&Klb{yr{27B-Pm0VvvZA-<;>r$3yh0)BHi5!B?0wlO-55vNMxtR9EajNt2&aH8m7&E;1{w3)?rtQO{OK#cG7JJ*le?A3y*C!s<Qw2P78j;kyt(udkE5Q2AEk2GtVG1sYjt09^F^YUkRM@nzmSHC>tlQaA`ky-s2adNeO!HWWasd@*CXTkOey9!$4mgql?@{Fug}GL73IQ#apUdI`Ze0i9BPg7xlBI?xr9$dM#w;Yy*JrQ%V0uRscbiV9{wSYwo0htPX%aXZ(kTJq1pg3e7lx-~=5H}7{MROYLZ_kw)VtiBZc(XO*NWP75czQYLWA=aOgUEg;sh(QR>FidWMv|3RN9dJf=#~Z8+4&_ZSX4|?1=EimGQMN-*mEZhuSKxA9^LyZ&XT!CPfO(+5}zoQ%M%2!OQ$(9-7D)n$FzH8~|3-&yP?f1=djMFn3j}!H$Wr*1<>$k<ohqNIm94kk=S}LW)U<!Jcube~8Np;;9KiVlrjo6;W)T!g>~UXq11_0|{!<a3Si0JqZ1L${Ix!g?D<yET^H%)ib`Hg_H)DyVT5mX|i(J=W^1!i#O<(%#uV7sL8LMg^&YFOqzMXQkb~|?5iOJuEo3F5XUB8uft&E-~|%iEUfPHq@g1|Y<424qU@HM?h@LmMvydiG)Ce1Ns|TXNua^6yXxhp7jz<ou@3OzJckwzv3JylQoGYd<Pw%IcV85Gf+~#qS<LHDc#9of<_}@(%`!Fv*wFs_pwUx1FY(FJ*rq%H2MTZ_-l|<de=T>`Fc23Xqg8$wI_bF?eo!Tjr@S+-I5ZNBDbYb(%0iBcPb#XeER7c5l^`~UVhHxyAd36GC^-NV4T8hLQrRzbU1QZUI1C}i8tef6JSZcsE2PM1$szTxzuQd_<fTfYJhB2=#FmE_x97J~R39jm$-EX&9aiO68KB&8Q~yPKtgkcV6xK%o=3QEW<ttsi=IK8bO)vH5Mu-?-+!XHsP@{2)Q8hGA_VD_XBk{IaPV=y7K;g@~PfFIY-453d0UcdP3k%!ZAwYX@7qQb(y14G?wSXnco<1jKzf8O;d%lBXb}qnA4NxNHEEMVkZd23)6|G`I6EsUG=xT?ANm~T$`4jVHss{Fq1YZWRU1y*cK;h`P7gPXz!m<)!l$rc*{ZzZB#H@GS)=R>8HFeUCg5tDMLYR*hlbuKkZ=~&%g*>k^B=S8b#A#_zRJKP;;0SC7Dn=SZ6w0+nCRm(dnuS62q4;+0{Y~(0i6y~-f^S4?oE*o)*G~O16`l?u-Je#OjcJK~W?5-^rAO^M77^Oc`tW=(SqmM<Y>wwa)JFjKHB5oC8)1`jBtOLpcRd9910{8L*rmWiumf+5)1uo{VvD-w$;18lRI|Su>TZQ%JgR~9m#cWtES2q_vQZcW)cE+{xJ1d1b_oriEN<J*;b=|beh#<0SFgz^EtXoK4LrLV=jLB+L<%s^7|M-M88t-x=tRBobA|K@L!`E)4E4p-*P=Lz+w0H#{uAa=Zl&sfv)$~$^kPC)u|EWrNFPj`gC+pe5n6xwr6`x-$jCi5#*|z-xjXPjUE%Zk$|+ANo4m^PQ`S*~e69m+1jane2T7c9_gtj#bRJr{Q43=L_&f|`tMX&2*IJ#A_%EcG%-xF;+^Rp3Rzup-0r6L2GK?B>l!1!f{4uf7dq0){VrnFfLy+OMz}Jsj7w2YV++1VDVk{tPnUNdbAkZS9A)fpaf4iG{Lz|EjF=hUu(y%4;wT6j0#SMo_qHt$#*lld;yMN{)WtK^93T5O*%Xnk^Q6s3iv1t1EL~qT)2wtik;fg?mQO({4m?B;tii36PW%czRZ{wF(z)3CJXx!_SVMhQblXHSP1Zli^iK}z>G}j^z`P(0wmoSPee0Rn&BY9bpwh20tE|Ln8M1t=Jc>wJWEm`F?ChZ=dBy*D@gRUyNWQWd~?lCi?7`d3l{};zSEme9U*e;ip^K*&c$Vo=q%d>JMr<90#*@RrGhvzBn9+uPAc=lS#QiVK6XI3do@-p?m58wO32Ih`dn2SwFT?TR`kTP|d7W$V0^m{4ZeqAygt{@#1ieODO8R19AmUk^cBy<=ZPfxm9VR}Bv21oY_C`S^Hm(?9;bp7WZ&Wu`-KDF4+;fy-~&atH$*`R{_?irM0JKpo^p8Nv`{9G#Z=jVDR>CEfrF+^x1s$`fO2$2Y?fq>*Vd_ghl4nBIYF~n0fJx6Ue0E8&d6F}!&FrLHzSbo5(Zw;~vt*qO!M2?Pm|CoWcz&1g$tdB4D_FOtpoY3E<RRfL^T15jHv<q~*tBd1Ma**WINOJ(57}P!IxCIg`fVz>yy6cJBCDL9RSEdnanzDkd@vS^|b8Oh1J>qE*o{apnqA9Nk#UIS}J2!sO%m8&5ST9+M$iti2g%Rk}Y;2A+L1kReFiQ}dDB?9|<$IR&HL@x*Nk5XADO<<HG@Q!Lbw-!?A?Hc=VA*c9W_3y<YrJ(JNcMulw%d0jLB}rTj+jlJcdc8ApA3g;e0Tl&r982QDlh2P>uU^a38%+;mNl>Zk+Ec-G|YXp5FHS-_H+)!uJ|Id?``H^Ng~gk_!p&9uRT?LIl2sK7~X8*LfSuS9T&w=%V#RRa%VZ96Yh&-J;3-IueFnl!%X3x71pp2;ikdC^ARmjgllk}s6IR#^fNm56W0+{d1djW8zB3_ugb=ALsA181QA@6<Fp>wPze#YRyI5ZP4F)u6Rby;*i;|=q>o%B8Jx+j-J_WTyeB*Y#o}b!9&}^gW4V5^gkuK0@FX0s8(p5xa@Pt<=D1I?KHhTcnj90of!{<r(ONv7t}KJ?=HSJ$NsE}U`TCrc45#eA&R$iETL-7+PzG(-jE>Obmf|6GBaixMCJmq5iL^wDkD@m8m743L5GrCe6{H0^_XGq<K`bbRwFuV^thWa}$>@<1E-bddaYbvOE>7LrZN5AuTe+sb$e?@Ay-=kUZGswe6^9L0rEru1dLLs{Te?7uf)LRWo=V~P+)qGkBpTdHIV3Eib?%BR1!Buv)R^v6E~7OZT71$E9BI^VB!*P{oHd?de5mTX2*e|Vj%WWsEf{Ve+7z<0*mmH%02|T7mb$dwuyYRomORfI1jKe2(!|877z{wyYY!E$)(eci)p0|J{&u?z8LWXYMGe6AEo-xwu2B=fmJ0-xklB~8w|zuzz)RNT5rU3TN#qCTw5fDX71q1NVg`o;IZbu$3({`U2tcM%gO1=3^qs*wU-(7KIFq{fUydq>l`}N?$+p<C{Q(n19uKDK?>4?bxQO<m=&i#M*mP8_UF>F1Q>{m4xg!XMh%O*B4Q3W!^EwGqLx?s))k2UagP?L4c8CalS%5a7*rTt^yoLp2Cfy1;vz}L2AXOxW<R%JPLg<*)b-SR|LV6#usFOTic{$$2@r<teFd~g6)k$+cJEaV*i=R@3SsEbtoocw=L~P@Ocj;$2^52b;o=IG!weSiZxeSCUUl6*UaM-%W9fG>bPLrS$`_OXIL5Oh%|3eh`+{yBZx^6b?tag;l2hQ(5nWM_2Te|A!n=B(ztFx!8m^Ft<7dINW^VD_|7(Ap;lk5D$Zs586cI~p)F}f`na~)>(hbQg@5!-|KAD!MbvxY%}Rc?4Nk`#D=4ss##^650KWy4x+^VaZbNn9*_iIZ>l5;F1HyHElmz<B(%fu|K7mbM15<ZLt&5QH>g>1sh^vcVzn62H(-71zK~mN!<ye)ho&5Pwy9rm$I&;~-`*hWIo~Ktjgvm|&D&fQ{+>2g2izxYHA2-c$v0FV_1pZUz<8m;X=K&u<8D#W-ZFJ(`z9o~Kb+<^HpR5!d&d;iOrWGaosPT-0@b<wxmhOzN!C8-`d)s95?CpBm5@$cp({NViG<u-g^Z-WOAcNh8T+GBj30aV?Q4+jufy;wn;&T*I6fklA>IY+ue)6jf-<Pd8Hbz+F5~`Ely>1(vvjw})<#YG-&kuR7>)9DRc$nkK#-5C|Eu?-<J)poG&fV=jTSDDW7C1J$IWISZ@ssxBHCfk;6yme35UYv&Dd`v}ajVv0o30%ue&;T^W%se`|VR`=m*6pe=0$nWAeF9(=E6{Y{Z!V6+Q4(TFsy^Y1upSpcZ^*|LW43N<1bm{J*#TW%&imq#@B=Q;gQoBJ(Iq8e_Pp3neMy)YNessWeJ8nfoC_$5C)!613ytU*|2OkFa5#=HK8+=2wsFW4cVo}p}o{o|NWg`xe>US-U$Jg7-rO~0*xXYc$^{j)RTV}rw0UHb)@dTG9?CLrK=R~?(bG=$Z%^)el7T@domMrVC1-4~fIqoq3?}9@>T%oJf)k80#Z*3tsLUReL`Lpdw=Gm4^I?+LsZ2*NQ(B@EduQ7^x-nd6}5f;HFCt|v}Vryu}y%1zoV=MyN>uZk08l>n{dAB;T+SFp%RVZJgZ!ZXPqFs%#n7{xp5IdF>oUC>29ma(pP}5GN$7~9w^Bi}#6Q)S9^__KrhZw!XL#tSob#gx;ANY3{ZOT2$MfHL%xD?5VxAN)AeO5Imz+>Xvw8~m7JM#buir>}?D4z_b4*FHt#El-wKIgCZX~1q{G81;im#n!CFnWQ=BP&xme!2B$S+uU|xScu$cHH3Q+;B>XLV~iBwYCQ9VzC>|w1r(zmht##)WLR=;_PibuVlT~CPodwNUqymF?N@o%^u^KmJ0)~SQ-R09z;kfx)|=@STer&W?Y6hBSqN;iS!TEFD7p>%2$#<V(#E7L`ITue<#yAm-i*A&#Yc*6zt@K63DIQ;!Jcdn=vUG0-IruEd7fvTNnJdZmjQ4*aMcK$woFLC!_ti0*z;HF~moDq+C3>`?@3tnekYlzPap3l?OK6H7Sdz1m1=hrWM&^SAKGWNv@n}S+;CN8sM+T=U;FLj<5CgZ=U5s1~XU?=Sm5PKZxY)r0$4+9H^of0vCiPD*=WFP^9WLls1Oxj@ydJ<bV@=Ej(L?cZ!eMsnQ5KeP`;!fv2ph0O~fbs)^J#+ii)StVz_;X%FqSifu(O2w-jshTS^w*(wTopDR!{fiUR}p_f<=t*!^ez+RfFeHN)%4LndGcBX)3r4+w$=VR)xg$>tx>oiWMVW_m&k;mI)tJ~;Wa06tKYJxi!9Qj+$6-cxKZmy0>sbFI1ez+vRa>|Wu^o0jkZ!ImM4C7WW=$4K7g`8jV39EbK$CJAP03W3hgc57cz*n%TNZ7t^*+hzGPf|j_y4?|t7;d~jpEZ7{ujVqLP@<rv(VEGwTC;2@Dv9l*?VXXdS54z~a5$f37A(h%V?6x~K<jXRdJRNVO<0~$bbqe%FKri%rOGdzC0oH#B#Ze)5S}S-djK8LhD$qt>0t5E*de4!=`bbIGVJ^{k{DmU&TaVdKcH+;SNQqD$(644HFDszRD&Q<0D?T6M#--Qa6U@xHRJniW^CW>3~@*^$z3nN?9I}|?Qj_*Rscn=Ma>MU2#5@8Y>{71s~T4+Yh&}Kh4VIwCpR$PlSG;ne**0op)8ss=>_(0BTA5HfiRR8|D{M3s$>|n5jPlBc#>~%dVp6m3+p*mjz9V3-}#wt1`UE4VJsf>oLp&XSj4t+WwnA0aBL1DXRFY47#vO%TnEPf$Qpd@|Li;QieZTplFzi+Cndy6B=1r1k<8BC;ygUl!IwT6j2E4YmuT(CWbs3m0@S2aiQ;FMhIFlz_$PIm4m;1~eA>;<_f@$5TJGrXddpE+5R6^w+0_@U&m7%%fUrb*jO28^j<$`*<PdA(pzn>br*Vye$XQ0CIhs(u)$n25|EWQHy#2L}g8+o}%nS*vQ_{$cLjm;VE|am88<&ap!{I{j;@gJ&+Y<bWD!%Jz8)?7V?V?Lsw2C2{#J%$7=dMk_N6a}vP^c8GF9JoDs6<2DL7*A?&6GmF&HQPZ<KLIes)HL!c<0dwK$C>91OX@}Ff2>Y4@!iSNW}LhEdSTMF)BO9DUb_@Wzfw%Ygx9t530a#&|aPmDOEj(eH<lJH{;(TG9rRig<z1q%s1iW_(i&<vNS~N85SoSPm;nqB_#gL$ENndT#vNe+h1$*kJ&H;SwFg`(~+w6&4WCi%!$akf_1p%gZ0RvRge9rc|V-|oGq8tZE})rwK$a}%nQ~?BcOV+c5HGw&;Z{#F^EZyH+4%u*l$_*kGaas)`(}t9VfVpFCUb1P>|f{OXR*IsqVs`k&OV(-CEO_{Dm6FPLTu^l#Jcimi{J%GCb3-2fy`UMb;??L3k2<qYNE;DIvE<F+U6CMA)xXMkRt~8eHUgxg+D@0O4arslOXSv~MYB6hqOS6zd{<qmeu1vn^n=M7<5?Jb}LSk<&ujrudmXjU!ZLBWz=s-~s(U_TNX&Tv_1Z4<c=Wv7X--iq{Ce78BAB1-8(7jt2g*Uz2HitYL=wipInC9lH@*HVce-sC)-t%Sbk&92XY$kz1V@>CU@;`=x5_*^s7Yp<Q@OgU;3khFemhQJg$`-j=;&`;FDSAmlT*51kJr!_2b{8k?)JhI`VsdoXCkAJ_P4rTjdk6e%y4ov+STN$|r^zz`;vW}XX)XX%<`=)EAwg}qx2UPIf!==ZA+UD29|*mQ={;CFVIk2X&urQvf0Qrqdt=e>4~8Z%ZNE9OWuThvj>qprjk$WWY6OUQ^ECnX`Ze^wo>L7H&P1vt{qvYusUVs`M&y`gYsD6MLw4sUO)whKG7y@2qNz~8(OI+VdmHly}Vkd&xMJ`mmC#XpYVZo=!9NbPkyga>^AC3Zs$9M+^S0WSG}Qke*-#&oKRJZf8S{<dHQT}~YnwPmUNVDo$R{gdNLZ)wQLU$y!!kP+8Jo0Ri<>Is8Ga&DdwYjc$E{K#5JYnnH9G9T0@i1jmf6X3QW0%;U=R355y1Q4y)GRDc|vBOt8-cod}!~=$S9;m8kT>$bu6}%WxTkYZWs(kjrxcmkGV^%iN&^oal&I&HXTAqyEF*vp|PfW7pt6n7+w0T~p`7EPFvn9A6wG<>%=G~f4d<0{tzJ3DM2kM&1CqmI!<VjdDTgL2)>4=A6zQC(bwpIAH=#&F7v0|#k&78rCsZa9zxZt=~G4(96Lz9b1)zx`Caxp=J5HVEIrz2th*p3SndGGp#bFa8isf!8GB_d`#RhyvtLqHq_1EZDW(h7JoQXJ-YR>j*C(!hkNpc578KhnH<g)`AJl2hR?PgN;JcK|&{qI-?Lj;!Q8<8XtmU++?Z&<0+HuyMX4v7Vq9ggRW{U5~t7x8<HylI=(rf*Mvhl~!r@%0MNe`b~O9pL(Y7ykZs9>#eA2>>X%A1k$Og+xNQ+Si%8!Gg{m087ew!>~|`2)ZYw)aO_;io$1-FW4!Q@FDB|qm_$@`_-mzIP!iT3xVl{h*er0n`?ovOSLP@j&NVXz*z>E}nw%vG2;CA1_kc4m6686`$oCp$-Jp&-V$B?3HNjkEcyc_aq;|){zL+`MM+1eIYnT0+ZQ`I_PCzfpev?XA0VP;TbYqW3{TmdDFv1utRU$=(TY|gO)dk#OuxRRubf>LMez(y-Yjta9(yY~vcbAox>TE@mVRg2A4PX?I`hFqaUKpXPj8B6bNq!N}+}HIrtSdaxJ+jEm&PXf4TEeHod&5GEzwCF<PYjic+34$51(>cU4yTAWk8FCbg63xrUV&hvK$HT}z}rzcpLMkH2}{Zpog5wo>PJfdkw11zliIjO<#AWea5b@wEGn#dvAczA*%;8OuzsM!2vhiYR0bOCu8c#W&9h48+=*w|ad~g^o^|*K+xz(@9iC%kVI&i=EH^u`VXO%Ak66#vNmxRsT*`5olQmmC^3W%hRXwN6L(u8=j(xIY@sSW`g#&aUS3a$WjH#bGAvZv38{-j=4W}-`*(PD2XyI%V7|)$loEm1s2jy9WJ{MK(Bl^Ny_$Q3em_)a4_;|LVQmopPgdiueEa_^T;|{sQIPXe!k21&{u7v}|SseXR=1k)V9x~#9oqPd-^xP#%vV}at<U;Y~Z%`--8f|EwzDN7u;_h6%kW*dp+z(wpF*|EU`?_sV3+dpRYQVe+vm0HSQ=H=XwN;0#{&0fQazX5c7sI6|U%m2*4Hkhh6bORa$0rg4yVF>(6Xsp_fO&GTQneIG8^L~~6{TinvvpH9D_A@fI=bP?7vUNf$C$%Yb7V8;cS%ZhJ0d0IK%PT+93E;s)kRI-NK=p&mf<#&Y|i)zY$2)BiDp^j%#GfN<#1AljB{Ne_O>tzP?-DJW^N`V4G<}eHj*fyQj<i+=?h&8an{*nIt}wf0ywOk`NjY>1B23ul{0S>zzKG2qk}Il3m_qC<g`9ycX^374|CWwqQk-}m&#mose?H#%LR3Bd1E+2*48S&RsDA2qGY`^5<p1A>#Po9;v=fU!r&2A)0>hyqRN>g(kj0-8o}92MAj3?Vi@I#hNz;IqDfReLP8Q%GU9O|=7%a-LH|@jO!pC0o+MF~8&lI2`y-5ci`#K~iTDdXqnbd8%rU86zrkWu-(D5f!3(20%qeJXQz2j0)P#!>=9%C~LF1Y{#u`(4lNf00JFH1n;2bluzSK=8@q-tL*i}qoHv2pxIoa$@g)uw*7?QF<%9H>>6-N3-;@qy60;Gbv;`L+~Ed^<Fu!?f*!KWf^SJq>Vlt?htN@T0?J#F+6MOv3%W|?scSROdoI+Jaaz?16PHsl#^dId$62KnQ{v1o&^qcw)ot{;ZWH{r_H*X?7yfIZk-ae0@}=#sADh>0lWEf^tVkTj@^L^26#wLT|nt0JDR#xo1$lqC9<4tdK6GRSg$sRQ8WE*bS|8Bk0?U@0Y*-?10O90i15t^DHc4kA)hY<2kwc!RSzf#DXv#t4Km`0XgEu96a*(=#6kup=Mxj3l!QQ8U6_WF^YTfdnmRP>;qQ#3VhMY>-|A*~Bj>X;SFV{ad*CYM<(_JH_2zi&~H0N}cQ0FN`R<0y7)Q^|O5~$j-Gp^oP^UU5WEjSonUt?f17RDov}Vuh8Gei6*M!V?n8fb~6wk`8_@g&_^Yi8RI7r_8)5<QnJic)frD!skw&fNfWP6=VUeI)=JVZ;Ogz*^PQCpOs)3ML?_GQ6k(!>Ws=lkfK=y`HN;ap>Bw(GKsUPNZ*LM^9&SB4l_W(egWw)4NbP^&ET8n$&kQ6$PUl_g{4o)%nv)=|eCq=Wg8)d<u{$|+xhU0Xbls=E{^WNEPiG05%p;X_{6dpdz~)^^mV^&G+AJ*RK->M@RihTDorNUTK`8Va35Jzz$~ib=91+I3r$AiVTwrPNhi$xz5rC|_f}?zh-b&+=*QL}6L_g6d;ppHob_XdX0gj;?^twTljOaF@@)ks$ooDRGN)YVZ3O^WL9#5HRJ(V4{ZGhuHq8dkVt4k&&abVoDVS;W^in#(t>V(BU9OyvWj&6U85%U2H)D_4t=pd8T_am1C-<nA_`<sYY3?wF<q}BqWNAMJvg`c<5fuogNK$$I$b-n;2OLwsGk}$<jje#GTiwtce(6)aBW{IddSc|qV6g}$9YlMH6hZD$@q9MgYK*mieU~9K}k5{h@1m!uKc1o#05ZljJPf>NSF@+|BSd3*m2~%hk;0VdqC#LloAx*PPvMMht^N5v%sJY9p;^-znOpdnGA~i5!_>9GTKJtt~mt3(tO3{^8mBhbnJdq4xlAFg;H@+PHabUTF5SxlHuxU~7ym7}zcH(hM0Hpyg!)doj_-ma)l0INWz1@l6z37Q9_BLcMMPJ0T+=CfK76wzr#CH9TotaFNut9a^(HlrW)NcA-*!jPOvljQ${tEkDjU8+!%5F7fg+M`|C9oWl%{cX67qN3~)Qtc%q4OR|H;T?>LkRdK|C|za>}p0DfsPo%uH9w(<orKR28Ps2j*wA5mp)CRKB|+zbZtyr!q{7%R3;FU0kvPBWCcJ}3534BL&oxRiMEB99{nZP-=G_jV41TSj#WFQq=VFk(Ulk;(k5jyJ)}r40sXnLc%6i3G=x7-t8qpqrr-JC+aNj0qJtovp2v+1!<<2<Dvg6?iZDF&Fhwk4C*>=oD4MZeLXQZMY#Xn39TFxNCP=Mlw=1Vex<sL<a;5xFO>$M{s&vZFrTk6WLZWWOD91YUB?h)x@vTb*lWJA6xu(=nWni}?lHX<*!miejiX|DpL-|MpOso}KeO;9U$SnN-If}*`(>_Sm%9gBXumbo-@vgB7vK{cE1m<nrU{Db8t1n_dH)rqRf%WO@hfpx6z`Ds^n1$j|WFy$(Gc$WVOyYI{9d+`Pe+iKysy*E6=>p6)5)RNJnR}?)Lu6!AkhO^$qk<{3dDJINMBks<BL&0CZNujVgGP?R9&NTVe4<Ss+@Lvj|MmSRPu2-ZN5GeIO7IDYd0^EPfW^H&aR>df($(i@9KY8j5^zDU`g$KtuW`$sec^%+J7Jz&WZI1C*+Eesl#M{eN+8i!m+(%lykVDe=v-(Pp?N?xFT6o}w-f;W*P}=|he3>Ex^z>k-QfZJO-Pa6!syRbI2{5!ANT47Mu<W-*`t)8uO&OSkeBI<Sn@_*cQO!=HuzASF<k+nRWDGsVK7|Ll`Dz^cy?|aSBTAubR%ThrHT#&uvd>yKNOCsOT1jJwGs-%uti``cSzwRy?F+}y9U%^LTKg@tjUS1oi6rR{cjzmgb+2;LuFQM#zLpl1-LR@GlqLxbzKu!r_;ltmOGrn{L4lx%j0Hv#}yRC8t0b)2RE)+tA_O)ezj6yDbX|;)H$PK7Hw*Hz$T`Uo7VBzKm$$_iNnNk!j{m{kri>T*~=*DEY13pr_MJn?0b5|ikh7QUFi7c5zB7OsagnPmn2)Tq?AB&itYhsYSoj(x5(!3jJ8>6sZ)zdcNT6)6vBM-03ejoiMLdN9~nSunS<kiR7a6F^vk4eW}PAdN92V-f62=OnVjE+U*a9+1>{oC!fWFd<50{t3`x}Ae5S<ed!Hi-dqW?MYoe`qx|i=7xK=mIt=o+AM;4qMA>zRPXeBueAA-BJE!PcFJH;Z;iBK{=_I#^B!}j=_>Qp51e!54t0LhdwkWl#=LK3;xzPm@yGc<ZW8!T5%5>T5YS`uETWXA$Ge|NYes=xpd;J6ofTGAmzv`u%_6U3i(Pu$;uZ|<`oU601#@lEfC?;9vqixj@1Ogs)yb_9Q(lr^f}{Md1i$5z0{IY#p~V9z>J>X=pJ^_%7mq3NEMm+YL})BCtJg}=KN6HEu>7%|K!uJ0U6T>wCe*!_FXASeF7TXAz{&<RIo7lB}$96};b5(NcE5nhL~7q?>IR+Xg-5+ESf0PR%5>eg;Nw#CgzZTezQ<>K3}5?9b#w-k1_K1!)*1{b;E@04!@@e*Jgch!Kw?I29jZrWJ1Mq+RONAic$@966+UumwVMX2lw$l-z0m}o`o3Io`KPtq?{F_+nB0xfLKkHGp<v<6Zn8570yiL3~R2CKD&T}RpVQ6hao=BoTV)c$p@N79!G;25ZGWS)`zwi@ccNV`@;CuThb7;-yIE^^<*l8no4K?xE=eHu9pEGuoAfQnQNl)?H!a<YxnVFL}M9$*}szcH1ndzDf#yVnD_wKJ7yd8{6P?MS|+C}&PTp@w36W?o|&O*ZAQuA{z^{nJKl*Bq3G77Wq_XXHnu&Sn9h4EuPR2v$Xl?jPzvq<TcqJlA}gUAXR4UhZegt3^mPl;f9#sh{bEb%WVD+>0<03}xF{D4vtWeCzHkZ^B)$#>0k&P(_yO%T_o<I{>9u3204mBE)zNkCwNNqHmagJCmTrGDf8PAnCz=)P=g`soACRb!gN#YbjiK52N+ishBb-=VuB17^kS$w{42azN;*>eAx&GN1c#cuA|An!)r>=4*{zo<mKfxrugX%D|E5p4qx(JyxBXqY$yJPKe|%D2URMU?u&I}h##9%SV{{?y_G=UJR4A^-iF0*39>F2QM>9kGsat!y|7`k0+RYQ7w7xx0vqz7LJe@U9mkzC;wxQ+(7cdIFT=}6hd;og^OcYzC54XYaOX7fj)u(hcitxIlQC!OO2zY0RWOkEtgU;#gcueYsWxA&T-(czxXR49N5Ux>Qe)?8nxkTu6i!7=lZcOeez^>eKEylEM+E5G0&r5ge(f?8c6n+Y$EcP0F(*B$mW8K-Jn_EaEeyzDOuRaw%qiz1)p-4N>9{<=YK9e@I`i}#$)3L|FbdA#&S($UVp3WI+$6XJ%L(`&kL0T-`G1L1<N;8AjfvFHuT>vMILHqZfFY+phC{(Mf>xSUSQ>ZJ#`r};YU5Gmd8>f=XLoD?pY~?l5-l%eJx+PV9aS_|{cW!w!@?+vX2QUzc-krX7;@1o(>ug>kd!hD)-c&3ZfXjCg(nGHl}3>jd1r=^=$Ph+UL&ZA*=SbOkP)j~$hX2vu`O{-uMc7S$qI5Hh+~xHID&s8C$DpBOKCLZa`Sh;#Dc0;(#HBB>Vv`_R&dpx8Jir{Vm%y%ab(97Bw;U$M^=j$e=%%l6-)bx(EF!60Yb6t?`P?OLzp3*4-X1qoasETzx#u4G7-ySDFuiCb|Db|DxYZyibF*A#@Q4hi+)g1?VoGiBgYk=lZ66;j9kDUt0AUFOEM0~VNa5*4JD6l$Gduu!_3H1uwcZuhdM=;6bKpc>uq>XvO4Y5tUEqYDwo49ECp(v1&c@LB|eUj@&%E21e@kMcy8VF9?&5ngs~9L|3lRxn^+60U&^7wrD?`27Y}G3N7yLiggnLHi70>ppVfc4HyL3AHrdJUCnn{0!jJ~Em9%>h8g6CU7LPZ15d!$6hG@)(=g1Z^x5}aS-l$t}%9DS!8mv=Pfl)D<n4fGc{WVN{Q{1Do3X^RfJfEg}!h-fZAc9S>3&583z!~0iyy^b6mOris+tfkfPT0Y}grFUS!`x#A^%;9adgthPtvu2q@k0$kKQfERA&wR+@>`ZJTFb~1h_WbR_`TKae$aRRdxRb-w+RcIA;OOB5t(9IR1<9d9AnZH6dH<{CH|1*nq`=LVMaPOHW%avC`=%qP$k-|cQMdc<o|q=MMtAtm=DeaXeNZk{9bU<A&1QW);@VZ-T__kP8IeoG^doGYpB=8o_+rwB$!3qw5CgRZg9+5gMj#w4<4j>JdZR7+zHY#GeMFeDc0HQ>{RQ5$dDbwb#>c@2PGIB(*d-OJ|6C$#3LEd*ofhbc6Gx?V1oLY0Hxi4(E}O5kb#zhd%U93t(ML?CU)(8<{aYh3m}@s%CkGoa`$vwuFo_8ojrdFcKyNLFRF}Tt(Vv0^)`R(g>_V*tB{j!Oq)h+9#D?ciPLm@{WOI)$=(yzc^koae(jL?(#-tN<%7+urO6i2IWxFj;BYPlhqJ${ooBPNEsKh^<=ju{SMK(Rl`<i2x{hgeeB`%9+rpjFKH3biAOy3QDv=yNK0p?D{DjsH*67_x2^v2i6an9ZM97RqC&5wOcjk3^h-4zTjUH?VFFpdMy*1Cks_6Lkz4^ufn{ZrE-&-uhP@A^|k(>9{Ga(=aOc!qj*xjhQfxV%#ykV*Fc=SM}qJA`f1*L0)B|NR7i-zt#Bm!KjvNBGAGYa|-5SyW7Mg=$SSwmI&o7Q{t!Hfs|qBWRJa;$A!7w;*CszlxJD>4h|Ix3Kct-)e356vnBxFbYAa7wEdquD!zm^>2U!_@B{gIhhpBA5(EqQMK#<dB+9w4T*rsRprEMWvKyGrNm8LvrlSF&i;R4Y!y4_C)tS`ST8G4Z?26YmdHxBGfFh(zuS%fG~%=o6B@bnbPdAU+yUr&y`LiI13v=TWISwN!!Mo)VS(?FM0hWO91-0Q^t+C4b}Y@opw12wv-eB?!wVbiArEbMUKVhUFLLV$5q?})p=BUdCm-me8b4mx<*jUb?~sjI6Dr<XBqH)Tg}zrLabk44G7AVu!{h;Vn(2Kt4LMhK^(^E6>)pd$!{c^ed{FzImD-mfyxl{_t}Bz+flLR^RM1EfVBwa0%|t|*y%Cb33lxHzh8(ZE<-d{o2MQ7roN?bu=1H{otRYSpNoi89(C5w?VInS&as$<mAD2`#g7XR<+3ycCgE`(RQe#15ToL9?ucK@>zZkR<EW-0HdVo!iYlrXhjw*I3rp%u1%j9W>5gB211w=6iq%5ydKD^YUvjXG0nb4f5KMnRb>-2EnN_ar>dJ-n(Djj%&dW;!qKFag(9I6guRV#Svv^liGVxz^+m_pDw~7O*%;&5Fgt7R6T_xg0emHyjmZq2kbqKuCh+jY}kX++hT;vm}*Y?Yy9JN{a;_)LWgCe@<En9$1YilI~WwuBXL#^}FzH4oC*LmjjT8mkdhbzjJ<n=1WMCK}^qtY0r`)IA%aJ4%d!?j_i{0FOgt{(g8ne2LFixegsya7zTo>m2zj)qg<JW#Yc&|r#>e6gH!yDhdD2a{FjL4(7$TbK)Gi()BPX<F~T<-A4>OJTq>s*L`%Aw7-ZViWd}vS^@x+$EGKuLNj@CQ#qW;#`y|+k6rU3+YgQgAL<ns3tROX)-A@x2b!xb%(3j$1^CP_k8sLA!$?2McfTc@kY8JBg`$#F$SkT>P%-0*fu(-0p}OJYgbp60{z~N3pJFulmM;OF}E8KT~Xb}E<(N|A&2+tNtt9tUm1)<fpc@H4>!pg>mH<&MIOUgmwjI)3S0q6BP|hk9$MavLki`j-SMT*;z|zarXj<hELSYFb$^fjde&X8Z5Y&A!=}&y$~N<%Q=2WXzcl6PbAnMS(^x#W{TtXGy;<toQ3reeYBL}qf3f;}n2FH|;Nof3338CAG*To;vB)?$1C>QTregQzSD>9kn`RCmx|XJzdHmk7apOwSLM4x%JKi+&p{^s^esINovZ2!17rxZLo|lT<_t>j$cX)nuRs{rIke44w3-wZ)J+>FWt1itPfl8V(s<|X%b`1+texbm!%x#Ke84s>(D5e~j!cwIGv7|k1C=R(tp2UEs=^JfbmDy|}WSWoQ{P?VYIm!O6K8@g9EluJ2M9?aI;B_U}dHPdRbK*k8RIxuL_9KLOAPuBG$P)!UhVFEO{p1m`f8*6`R`L|8imQK|XMKzc6qK;b+v$_~5ofHUM1l-LZ#Futi^)q9A)!l#2d0h={sXNW6g{g(x=jT!H!kx=*|CwJ>1OO&tDZaQ%jX=YIL<92BAZWg_dtHwnw9BLga{(HJH4@-M7BVU{qp#DyP)=R4vL0qWO()}=Ik)7(L@8vcePffRett&WG5)A#I2TZmclq;zGA%b!V`)1ZmD$au=m?pyv5OA$6W+*3z5kHX0l~LO19!q_``m}CYHyfRsJ={Hr?Z^Nq?OS3!yml)07ox+@u>ZsV8ToVMU$Y#eSpGUv=ouc1ZbfF!7rD0ThrBS4WJvnyGwkn$BQ~NSedx0wJR;pNVmfeS9U&a)6%)h7=T3)Ib8st+1_|O-eXWR<sIp2#A3K38p<DtW2Okcl7r7j#(U%iUUeS$V6SKa0HXBsE-bc83-O7=1)#i3Gh*&-{lRSy30)_wDgqz_)C~*ZfH;i8y7@9J#ydf$iXRUJdl71X|RAR*wdE4?8>d9xFUUu#$v&C^~Le3oED&IIBv2S+%F4mnhKhKjpl8_w&3=@WZ)A4+~aU<pd@4Hs*K0f$6&bbgyHV#)k27I!yO+&S~G^fJN3zds`}T8z`Sx4W*-F?LeNGT6#b|&lzG^|R6VFYj4&=Df|lB_K@fk$rusv$-rsAKv7cx>C_NODCKP)Um$R>0F0dR*50P0up+5XZ<$(hZgj+lYhLyS%Qtv0lbftrM8GmM^PUSVa{0qw+CA7g{$T|9*+-5Q@I;E!MynD59nAPEAk8nSB6qdb}Ho2`ruo0)gGJ;}KD&mY2fs_;z+G^Ov@ec_Iu38u-R%j1ER#TkyV20qg#$5SxOhr{n3<7K|Js~`l$WdK7l!)(kayXtlP~3|C<(ZC!bTvkh>US{ZImT~QRij0n9^e8(s?fZyWClKf_^#glsI!Ls2_H!!A=<*W^e9@?s<s2C4!ll{NXAvmR+T~QhNOBcgzX4pTCGXJ5flqyRWy;sdord@2S*x~O!oF}`G+ckVSH{1f>rH~He`#}$oZ0`l-pXuxIe!I9+hyrfQNaC;#oWibBoX*Zj_R1*y_pPQ?gK&KBANYpYQ`^VqZfLdzkP@Hx_<BQNGR~WC4pDkNb<^sy1=XuhbHGWU2%1le#s*c@ervh85m%YmJEL?A8)}oPf_^4Og5i2{H43HSgj&I|YPEmhJfD^38hJsl8Q9kNK_c2bL5dBzd}8Z{q19<j{4k@gA4Qy94R-!;TYv#w)ASM6sDmpc2QMC;eIY8u9BJV(JRpqWxWZ9ccURo<Mrm0B(~~KW|gwtU<x_awoM$g4De;&TAuc)nLB<kP5k6<>&Km1tFWa_qjeSFQhZDZ6qjXm$e%^UYa~*F$`_OcNEw5*%pP*LNF3a0s%$)UTjeUCp6zjpaF#Ea^&L`nY4GXmzy<VzU{%L+bpg?cpgN1^v4LAamqAf3@7IrxLJYJH{pPEEHA2v4?B$GS)fwo&umhW&sEPWO*4#QNhDocHVq9s$gvgH0v)my=F>h#d!;o8FWj1#_{#V5&?J#o;4*x~!WWxi{1&<VFyh?lC;FEge0`L;`PfMOGRgiUSStkvs;w#Ap|y@BhcGUc;)38oWgJv6(Be7n>w0OWgJ7=}zn`QPH?d~|F#eP)$=L2W_uKjH@y042LGgmM!E<Vr;;=o@Xp;WCnF*FU4&-uEQ-)Ah-oE$~=pcrK4^x?({PPXo{B3{T8M-E8wh9b$rBZN98TbHRs5_KiPR!#$V@a2N-HHG)cgEKcJv?9^fD5yW>1GL(pW5V4gvjE^PEOb#$e4S{3sQK%keaiHGh+*B77q$0f<ca~U&Hj_?DzqnZg?hYAhf~iEP{ts&<|GxOkIi&Jv;RSz%rPaqg`ORb0g}gnq<&VR1oR&_DAaqWf=_y;9u*%ODmA*GniuF-83v@PH9{3syf~JvVAM6aHfMWIWfeJwC@u&M~WK6jM=ET2|`7;%&hWjZ^tLh5tr*ryneuQ%)rokP;9Irdqqn3814svkZ^gstYxQ60sDCVGpG9V3kHWpfNt;0JlYfbh&m>@`}KzgtA`h6{x8-;Y%IvOmCCfEvm;TH&Ona!Ap@eszS+omNCYtJ%odkq>&dW*1_zMXYSwWLm}F7bgebn)QCkks(k%neH9;I~9QKLgx+S2qGu7?;pfU|wCfZ5pDTYM?w+~WiCYoRdU@F>VrB4b4FSc%Xn!jubW%OSC&0`Qj6N}Doo*u=EwF?-FBKsjp#)M-FZT{OqNY*QY?>orMma^JIat^4=E0t26mBLfr)I;rLnO{mp?7gLnX%M{A!_tLaI1qUpizShXZCQm;D;}UkCf}Xr(Noerf3?XAU=Q6_M3QOq{DLxj5&qb9uw<lJJ6b<J39divhNUG4?Yf`YS)mTcSlSgBA~G2CiEi(wqBo(t9{XneN4CQ5H*6jCX3XV>^X0Bkh>(`e=K7kUF>ni(eX@rqG^WE*E()pg*N~6o7(|q=s8P1FBQUB4qGr$#l#Xb2Au`11D>4R8){y!gNc2eHoMxSbJWu+swQ)1J1fh7fyh($Zqz6Y{Bb_1u##Ct8VL&)J1tpbFwZK6X=0LlA>KyUVg&W3vsxjiQI@cU#<Z!o5EfoNqAYeW?_zy)VI~C`0tnl@#x~Bp%En0|fOi@qj9dh#D<DLpL*fhSwcQLwDlxE&B`4!oew23%CdkgR2;oeH(!y=ECSjbCv5}p7-NA@hR2j+HW0FWJm+nhNl!nh$5b;L4LlZ#ZtbRqmD*nNrqJz>E{0g%8K+1TThF%{;XT2h>uDsx;C4EM$QUvEnN5U7)jISyt9&8K*$tBa3sMe}6S6|K(CPq_)-)CDGun7Yu^<sF;)lC6C4Rqs{E50w=CP?1ox?Y2qh0ID6|&A^m+%rU@BoS}T&gSN|qi6?eOSk(uT&fOBOh9A?TOf=Dq8;%%R#WC~|=Wk-9hcDIftqe!tgVarrDwvlZ!^>gXFf47<+uVz0`q<gpk_mo+(<z0Q+??0IX8`uv#B!X8)ig0i%};!%dN);J^o1W$G~QME4Z;+sf<A<;Tpgce@s-L_VanHIwf1H&c`>cX2yH<GyP2g2&C-q5K6)Y%D&OchGM$;@DKA{kxu!Ee4m4X1Y+p$^xgbvZ{)>dr>eYh=-EEc~mKoj#>j4`-+NZ0{(_{pK<A_348NXDdcCZ-bdb73yIAqOhKN~>sh2Qy8px~9zGkHXi2)$t~w!@6;h%|L5k~qYzBF+QEON|BUeXCjAgrepG9ez?ECQShybn)G}X3o?j`dJ{KgA#GtcASLcyI{8tl=N(=BC?sIg$r|MCLIqx%aFZF{e+iEoWDx7+5pzRq|<Bk2DanxBkX|9M~qqE*I8lS<$_elZ`M9V<G@ap=m+ifC(Q$5N|o4FDcQO<Fhq7s2}XB;t*MIHcA{me>2sx~P$o5@7a#ytwEj^!-4XDt(eC+~K1LFQ3|~)Ae+y%@TwvasFq)PXe6@imw?;WL`>F#dvDX^rN-9fBBD!nX5J1cRwn&fz@_=e)a^E5=U!`~fJ^<<HW@M5RRm+d7G!XsFQ@hDrNBDLX=kDE<N+WUswqCdnTT{6?h$_*~{=VMl3P_jS8(Sq<`UgKdPK`Y1kmV@YLN{0O`c#DJUJ9--vm~8%l8MMsM(JXMN>f>=)T5Mel}As$!rk5bZVw(f`^Jk8)(SNcu0mOUS^3rH4nc><aV7bJ$6_m0`J4uk8G;ZP4TeFK`~;0tY&37!4!e(>7Gsm#z31Z&{c*ihJNz|vQN(0w$BL_?N3>Suu@LP%M1}Uk=}O%uhB{GPD;q+XfWK_|*0ucw^u5%M#~PJYfkP=&q=8h;Aad5jZz&^VrX$?bqMR(&t?L{R2+PWz3In>J6l$EZ{3~eG>w<?ZhO@7m9SyZu`A42(!=bE@Z;wawyqx}tgoKU|E+lCZJ=j4)Y^d{H`?t1fqar|j7Ubm<QSE3AdP$fx8@E=*s+X5!O6e;D_OJB(lAC7$sEH*6$g^0jq&Jt_c1tNTdp)FloKSQMt;c&(gTAWukM$Y#1h=O@tDH=PK1<ew%lZN|jTKi%g2TS#pBZJSCh#mPh}1t8<Wu((oSK{{5nURCc?t15XeAaTZ@Y*{+31p326X*j5{Tq|wB8huseve<!2!nFbw@&UB=$}=12Jwl@v{>4?mn0C!G)@QpQs;bn32NTutZ1c0z;m&JXH}9)A&{fsoFB04qOO{B^Np_NIh;cs_anK&$bUow)-Z>3z-+5mCqScXZpZ;O9|E@oCl}HjN~fj_D!(paJw#XO8EHjf3iTO6X}!ry{Bdr-1Iokh45Ej2Z_mxzwBC5dRjG(|E`0{5Qy44^WZ=;6i3i3r{57J1j7oILbE8zZ`k4G&1Z0Z0o0>b$eD?!Eg~hV3rRAMs$f?Z$1=fBS%5uKQR$7&T9A-~RKvq!0EjMn#oEjIcIpa42;NBovws<qncw;*YFM>jS}#Ji7T+-&0>#~o6cT=`L<Iz5qlAbm3er^rs|KTJEJefbqdRg}skR1DuVW-WMaC@irzn05)$Q`)-g9z=r>?66N4JGDQ>W9!eG`KC_-De8ErlF#iQK`FU-@*kn;8-9r8Qh^=XBAK&zvvueS*HLj8wc#7h5*+k6T$x+CGbGWXgusL{hI;b7s&8?`Rnrur`n}UYHXbekGU1wGo^qALUAGP^S8>#HlhXdH=a*G%f6yAi>7K+%^S9H}?)vRnVgL89y2m)%!Qv7pmi2=Za9o8R5@d1TpmIZE-dvKK-%N97qr0uDT2xYz=gTi@VVlYP3jE-p9X9pfKGoOf!VW0k|bgv8@h;ET<hjlNEQNao(t?VO8}!&rJ}ZA$x>GlTXlRgJ*!I2l)EGoEjwgHS`q%EG--o`xZefwM!bXA&5MZHKDgByA_8^4e}x`)q386%yhhne+~mceGAI;Ooqyg?tYijH8t`G<%jX{dmZQonUaWxY7*H%vWxF1-1%9r&M2f{qb3luuZgp0ALio-2T7c2W|vgk+NFmD#VqK}X$~}K-gWvTx6IqqnXJS*gV3Gh8pvG*_HH1xb)<>qIq=RnOcSb|96Pa>CQNfUs<<>UXqc7@UmSTug4TDcoo-;4dk6j&lYCL0YyrDW#>hCUCtSo*c?m%i2+pP?lY188TUDU0cY&NYgog&0E<DW@EZozT4P8I5s!Ur)w;F;vw?6A9Nho6c3vmbI*t46>6!(CgU~;)nbS<V`52M}r=&&x;%cuz59*=OtBA`1xR?e#Cy+r!?r#J|=VMp#zNRBX`M&|jB@<)FvxYi7J7qdIcW6t=Lc*|T;jGnoEac`1Fr!hD_3H7Ft>?Bw-j#ezCGN=}0a$rx$LT%k14SOu!Ti&#?&CI6#UmP1Cny~Q3I@b<dhis8$<<^X@43C*rCOOunK}io~4TL@WNA|7_7+!<?h>D5~Lqn>HU=tEl>GOFFnknT^gi07$8zx~%I#ll_&pwXOF=pfc#!O4+fprtvt>1~L)z?UDfrL*|jYi}@I%I|}OfE{WyW(`lt*mBLFB1>?yCGAqvk}fX4V`8eBEQRV4UEkHG<7+srl#XiZM89icwZc(-{)s)GPt4Q$jh8tUhlLBK6$J8L-(0EeJmH+VRe|?=UI*&Q+T6?*7Fk&%@vHsVbR`SXj40InZzNxJkr3dYWdBLkWw(fC={pZwS=8(GuBoLr(#N3cCtu2{h_Zs1)W(L!=I~Zn~`#xhr)`Ct38kWD5ABlY<EVoKAW@0U7*vhhO#PKFj|!6At`s>+G7De8*9`-KD9$!G^`2Q_*P=5=Ww1x``4Ww2dk^ObxGUd+*Z!dt=2=Afl3}bdtaGL^6S7_v6+g!76Qv&&rmnldPibN0NF`m{U=i@&~V=b|7lo285FVW>Z8hcO{PqoHK51|a)>w>mCPnkR`@d(t0iPy!r5UA9Nxbtk>eSLLwAim4~YjXAqN8ozdxe1sUmS*o`<%0b4tiD(hAyZ1@7yUDNBf{Rl?>~p?O$B?<ubGTlY4OACSRkVUN3aLJm1nFl80(XpVR@M_lBWMt@5fN(*ho{nU9L#h&N|MUSaWt(;pGtoR@t>L03Gwp9hiQLs?eW=CN~AqwE`Qerl*FQ6sT{sO_W+7_je@X7=MBEvV|tZkzcPZxWZy&oKk$BE~wBSZ7$xetz*fh0(6i@h-e0h;jKV$ZxxH4`pd2xcY0#(k8of&LIK7|+i2MT)0uNXTfdiG@`xLi9{49TD@jyDr3Nk56?MVN*ZqsOlCV(q_+4T1vC9R%}n_i<8l+kD%G`^Soo+CLlP)09G56&kF^6ng{%&CR`3RenXE}sg82=O`~@;YnYlK3*Q>Q+xzA8%HoEn5*V~I>wAnIB^zB;bk^UG-tEs6PcF~xL}S7E+XLn5=!ioDxNr%zc;0zbnTSVc<|XpQ+E(S-TCBM0wS)Woy!i=)G71s;vtmDpb;g=#!waI1h2WSm<(?R9p-Y$PzHU@4g;pBA-3r5pT5wezr+0mk(OWT0A7g!BGfn(Fix0=GA^%&alg*fTQz-~ArNe_hzwdA6D=rRa8|=f#SP>-5Dd@-v3|tH!M#!kaJxJGx!;Oo7%oOs$qiN;A!vu_}ea(4QTf<+wm^?W-mzoIWRAJoR2t>LPe2|TXL59ycYmmtzn=w7vslN|_-lWIOffeSSrI3eTuI)g~jx%(!ERK>11RumE;fOZFbWgnj(yB(zXdT^rNMSJgQgD}J==_r!1r&PAfDZ+Q%LGAr3m%d?rq~f4y0OP+bpui40KQ<8=i9)1;ro%!wYp1CB6wOFc0z<#)L@VF+0wB3B-*Dft<M)<{-(60|G6y{O!3e+_CBvLXR@w?NzY6c!>r2UYXi<zz;QEF^{s5vMx&0!R~G!e5Fjw7sP4cG+vwJaHAt{h*7ar_`C^h)V|_g^zzT3j1Gp^^Wpy=S67%lLr0q>W!u!aa9E{$KTYR+$2CQ@Ei%R}iS#RZ<*XE>qwT!UnvFB6J1z$`fNd9SLU6pbn<Daj5hfN00RdbS5Pv`Uk6e9@nNjInYXV!a#F))HAMwE!9Wlo>^<|$Pl%+$X2e%T}=aq6vl23l^4W``OrITO*2+?HQWr3Z|}U2_niPPZdxiHKI0{)q|NQn=kzgBu4Z!v0@K*rSCc<iw&`?EztR&NuC%8zgaukkazhhEVleqzAkmlcD^;pzow+rhfp7;PRyJo_&7-TTJAUcxfvv1+=d<UlV$Xn(cECMtZ@tidvSO1@eUp3N;OSnOHZ#D`8GVSrL$S1LA`2@lsAx44}OOP`T}5M=t3NvGahvfvF>&+Wa)yFH+L5TPzPv1;Y06!xn%6tE4&UdRP_jlBOg$(v#NhJxI)kWQ8t%-eDuhcSO5-bE@|FE+K12B<6wI*v()Fe8l}ZBMURTc~zrga+>Do^-BcXZ|A*QHjaeTXB8w<tAQ<r<W7T|dq5Ik<R^DqjG*wL(6Ap_U<J90HRQwmbtz!j#1E#9GMoVUQilqB9*$f|=4#*tJ3^{tIxavgSLJ&U1W$h`Ep>A-;wksq(c0bKj-napI%onP#+b`G!Q+&If(B4$jV;$Xq@Bqt<#MD$->1bzzdGEGIHq?KJ8V8w7H?u(e+q<IHIR|8s!=uge%Y_=dpwhU!_#Km#-v>RWq|wD2pENXw^}KxWfOzJWq;g+pB~tqDjt_NA{|f8+1MG3iyXv7V4R#(8j!e5=atocCKyG+LG4WYK0L?X9;VGQjx6ju62pd$xr9tGtq+0@Mnd9jya$bJ1ZZkY^^2U*SRp(YQ;*K^d2X>A@v=2g-LyX6XNR*yc49GDweSXJe0TO&b}uBlHP}svG;5~Se-Ss&cich74!MJWS}vP<P0G%D`cO!(U}mWC&K9YLi^G4)?r>d{)x0DNN5fG2eb{*GZ<stJ6ed<Sw`fG$jhh}wP(2vmeh-$c4s+;plnss97364hOo<0X7XC0WI~1B`E&m%!bI|1FseXS<U`eG|%V0QsuW46C(WyM+xwgcp%efXL>oc@Ce^Ms?YPA~7oZ%{9hFyT(h9QHq3&6pS31S{)jx}DdFvTD@qb3qVFWYe=IyO_PlvhNPlA^hoSj(8OASWzWl82^9AmLMf+m_FS50)0UNg9PkDK!`$L}?IbiY~rSG@!vzkWkK_q*wjCuiZ*E7WEQFLiM`h95!v1<r{p3Nrgkz&tg{@<FW%*4iB5C{4`!w)>xg6OgEds^p94L#v|aV9__G6hQ3w&L7)6r<I%|CK@Ge^sNx(p2&3i)2Rb58hJ8J{LXD*lOyNYD<~3*rVN)XJtxf$CV)+68-F`xLoYsmyGu?b9j@ic`o=YS?>~GvTRob$QS&I*F>G~j_PIPmw$rf(P){o{pn}R*!-u0<TH&a^)i4BaYGz!Rm!21YCf~!ezWcDN&pr9SR?Pu2ypMT?in8L3FxjqQMT>iWX956+2qKSjgj>Yhi+I}p_!t{65XYz1Ra=MZ++Fwe>ydcRXAxb4zD%};rFjxyJSu5&pL~(a4kA*b}y95x+80rSBa~3Z&0~;j3wO`3j<yvaB{sk2axo$a;0xf1?1ur?ln=NUTEEyUb9c)NLUCtez%#T^<bU`rGCzi(26Oi)>g!fONZ=J@;dDn(!kTuV!1CD_=9z{B}nNa~Bk%8-Cr5~GnS};l1>Sp36pb9{4=AB3P7JqO|kt|~IpnV+l*s-uFUhPkMH#?>==`kvGJtY8QoTFc|-mU-m#EmtOb4%af#$1XgjPDcHN`wDna^l@vc$F!6k>5X!!$x9<J0^s<b)GC~fenNO?fcq+W1m!M1SAg!NV>6Th0eIR$q`p%TMkKzJ@Di(=y^_8y=OaxsPQuRLXP~$mNMKe$M);G>CWBW--J*!f6|1v%#4LFW0YU6O&S>Qy)Obqf4+#FL1tkSd#X~0)kt?UWh?@rj<20pl3RrpXlkRZ*e!?5Ey$Y)*ogTHC9oSKXeQImFvWz~&0f+aC9=6vJ>hB=TF+BXVs_}lwCrR(;}QRVwa<g(=m8YkU8uEM0-_K<1i!W^gCc0dn5=0EI4xhN{CD=xteuwAH2yHKSiAe@A+V$H1>t`HdPtto^UTEL_QE9=KdAtPvF*N1;Av2^8C&Uvi!uu=XjC7kJ6u-*tM{K`oW64V@T?bBl3J9H?ujt6c>`3tlpI9AoH+WilDiNA7flfHp%ar6bb*Wy2Ec@0e8#?}3SK`KPJ*woX8?szh5myCmXb$R-2+*PRLCQVT~{yPqeL4VV#uJCZx*4+>E--|Vw&aG0TVkqW49@=F?wi>SfvDoB|<E^FV1*PV<Eak7{*8<3ul*SRp5f|5=5|wSa*YtcX{Y)4$5lC<dw^5+SXW^mPN;b<BpQk;g^RCBKQ&wibY*|+w*n^)<h|l0!t9tpLJ@TpYb6oWMV;DWD;>E#E_^S4~p;Wz%Qe7smWBlkIL3WJA_Jqs13C;pb27IXBh3M01R;oFoCkk1Ea>2w=g=W%Z*mFOB4pH8CJ=t(7Gc86DIC3%@#HcLJw5%gXoPB=+3DRqC&|eZ5l;&6154*#!uKrerxpYzSGYms19&Z9JlK)da4&FC%vjVihLtG>XzFHf!$5~;LO`LQ7+oC=e27Py@y?#;OabO<k2Ni$ABx%@y}{)#T%95isQmgi_lPsxWn_u!0FT&!Z68ApDGzMD^`U7Bf<kb(v_lj<Bz^Cj5so<25p@F;6X0O3V}C)yXxh;<qW@a+DA`21eTTKy?H({Wn-&{Eo+`^uxM^_?Z9=R4r1<r9Z~-oY!u#I(==|xTO%OkV)GA*mHlELA*YT$iZhV5Vr!;!Ag=Y4?w7RKp!B?dyJYk3q_R1_=}Q?f7<-0gxD8g%FZ`D!F*x)k!Frk}uAh<W$@dv@9j2dQ0hWWYR(5z&%4Tv-a#X!P>M876nFR&_@TpuX@8})!8acuSSiJ`#5zmYO>g-0ErD}soAUBFrU?ER?FmX>qFcJPh1rRWcWU5sYs2p~IurbfUPiKXjCx98KK=+6cDpEu<7)t0)jL-zdg?f?}_M}16n`Pu6G;72b9BeZ9u2V)wd;mr>#llC}Z6PX*;Gy1B_6Y?x?Krnvvsi<4M+Uf#bdXiTnw$0b{wzjt&_ZOp?g#`Pg+#C;c?Y42g~S2GNVP<242~~;n%GHPQl`cU;I}O+w(mBja{yCXWP1*4%M}f2Q|)A{%4B8fLYuOd%ZR)TKckGji5p^<qw3Br_d1bR%7gDdnB`<<-c5a)>=kyI7!&go``*Q*U1ATtV*3b1ZsdXTjLcPumboF8;uvX@^BpsA&E&>o2eD)a>DqV>mOnA~ZmtLeEE{ZM!tm=u!UP@z%!u=x8lF~d2`W>J9u1g;3K=n0gGrSm6g;BmHiLgbenq5&IIx~zqCDB+$$?y}M>s(^4+_D(<d6oo<F?KCqaNDQP~#%v64ptPFl|wevGp_P#?=*GDu;;4u~M5|9)F~k1*o%=GGS>zq2}BL;Q9V0M)>EFI)aEl%A3*^u2Ys)^cIA)?A#wKRS4k(DT@kL($y}#|51}zFSimAImeigvtMU7oeg`f6tu<vEL2SvUyJgnd4gbr7d}8D;Z%u-oN?b$z25B?jh$y9T4UFXeVHLzi<7SHlhdxwhpxKXV6i64Ihmn!S94&+q;!%ACulJw5rVl=R0_%Q;z!}6Ek?|Y&t~NSHU)J<#~*zvPibb1d4?Jz39M3x2qAu(z%iP)C&i=^G!&U<x&oaP^|Ut>1ks}dvnI_}A2zJ4`b7CjF2xF1iNfkZ061R}N3Z1p3|&yKsx#8@oD5pOYG62b3vmHE0lKE;iQqDfiICms=uZ$-QISWd-h;SR&TC@}`y9pu@vc023@gUE$?P~yn+4!!4I8swx#6{w^#C7X5dGG&B$-uBHFXOY(aQ{Dn^jUTg%J~)hAGFh1(ar!+mBk|(Ew5ASbz^`mVjBr9k3<!DmsyZ7b`(S(I?NAxr~w1n8K}by0vRj0*)<a#rP=5Ys$O12>`+N?gq<@AOC}~zT>!rz=Ns62a9^F0}6(9Ke$Hq%AyHsdKu}mLla#VSid^}oDb$7;lVC_q9AwRBP0)6De&2F^f^)5Y|yD^vh;eT$mnKfU4vk+gQ1l-8=|z|I%Yky>|v-N%50$&ul>OQy_HmPk}8e5&Yj@_Ot78G+JbJxHI&x1-cMrux=O^z32{RJ1Tce<>9s=r;h#}}Q-{ACr?y229p`!j<?%y>{GS|ymX|awB1Q$Ol7M(;IK@h)5=Vwn^%?3lF_IbP)H-N?BMy|^q>tErfTjwa(>?qEJFK$}?7_3)wxx>#9u5s;cHkS%q5`6vik3NPz$Uy@JsP=>v7BliRHaMA(;JBmDyeMG)JxpcT?!&^U<Hm5Mx6GgE<inACs-SK=tP3mS(LPB5oPF<K?X{y=cX#n9V>0u6aS>TgcSuUJ?%k-)&kIJX_YWxrbDb?n)P#P6IW1OG>@B^z{|wIZ^XV6>z@lmO<!8gUwuXSeG-QOXD3q*_4b)h!<FG~GuQN<13_BY%5ozO*@`sVFc*)c##f?yAUjE*Xr}@VJVJoKc5Ljg+R@G?&!IzHH0^mIQ;6E)fB{<Dl_U?*<X`@^#$IIZHeB^y)oyYa;|k4yyKnP;kanMAONo7(Q)kV#P&i_lrlBTyKol)=v3m%;rlw;{z31=sDwJ95v-j(|`Jl!O_y?u);O<)i9f0G<M{Vd2>*E8f3l5^X9xKy~uENq;<`9&U<!!cesKn}Sx6EOsZ4I#%{k#3EnJXw=U?$~&WnqVeu4_^<hrAk90Je>Efkc9Y*J6yt_tvIjz|=CE?d@ed8{b=!E3@T8rqNYg4%MY==s}6P@3I9)I{<WsI5A=wp;V-H#@AB?{lMe7pwRVwZ-T0(@EK4;yTR*vs6LB2`HxPo!`1hIGUN^ax-I4`=;g$e7d#^ezT-+H;<Ni=0@5_OfC2BOWonZn0N@ZfaMm3kgQ0O!->z$(IBs17AJE-2-vy9wCLPPc_&OUNMW+&etlxd-&)F3UHSSsm=SJN=9rP^74eW^!Y65Q(7B!Z#t1UShOO$r`7TYj&05D{-kAU`QB!(4k!BHj>$-v=ouE*Q|c<mvmbWJdsD|k6q1#mP{3~Vdu0KT$@hq(@a|2pEho^$ZR1r7tEk)J0bDuLa#p$O{rOqT!$k^8Xi=^tJ{xqF*{Ge-|cWp@u*R`_X>@Nw5<(N`Au|9%;mXv|J3108w`me$iRAQw|3>Mt=N>0{`76LC^mz`K6zi4NYNB}sGHtP0btyc2a#VX4%8-tR&l0O7T^`@hfaY=8ljSrIc%8<aCsIKtj;ZQI$=BHP~TosRUh&MIC4FL6Fi_&TAbOCq8<wQcObM1G0=<0m!PF*G+Tv?Nf5yzm^qEmrNi1o|wH7YJ0RiET?A+gF=w?FOC4{oi7t#gL_b3t68him;Yy8cSG1+5XE?xh?M6JVe3K?}PX-Rsj@g%CL(~l%?b*l>zVOxTsz^aim*KN-X9D`1gBM3#g3uEY;8@jx1?v{^Cv7_8EiytEekmCvXPLPU^lu8E-4Uc!R^C6(3i(@Ngb441QS2;j`ATH``+yqtDn-;+w0u>z@G^w4AcJi-bP6ZYMJaOVA^>$pA0v-Bbbb*?rd9r89{=CM*RUwhIZF_74f+blbJtrAm-$!#yhK!23en23?1#O6;QeLSQ~5`dnSRflK+bPILC$+Ge;E_`7)5bP`zla<M$4xN;)8tA>xm+Ut1(Otg192Q-ql9q}ZR)2Y;=&A$u-1`?3>1!tg5>V?oj)`3eud7n?9E_n~S>yID{31sUZsK0FwNZBgCziGKkT^HgUbGVOV;3Vgx1<mt;+S&i4fD}INwJRK!B*dK*cM~kCIW`PtNUJm^2Zm&c1;E=1V(FFxc56@iyPZY2spQ5c2V!(5XGO1CiVJT>G2Xs)H!!MoZq>7*x3<hrta?3uKii}ju_6tHM-oH9bC3zwqVXRk1j*do>TY~k{q4dkhTPO*u$o>8Q^tgj&<9kEU-#W?Q71$eb)>i7N&Fg80hUATR8<pvpk+d7I&f1?8{grMjl4;t#}7Ww5g63s@Sd_rwfF_}gupb{;JgqpP%5wrN2_6UN?26G^^u`BA4;h|^D;{sH5|YyqDgJ8AU!5Hqkv6){0M@+N2PPy=_Q>?o6@WH+F{yGls`5i-oDtc?0yq=#{kbDumyuej27RYDnD+!|AdO87v~xzjic-?>kIfO@P3uO9-$9=)<ryzTXgo0<yCG7uIF^)WV<r8mgGTFMt%S%297CqB1BTd2I|bO+b{rZ9bIHZ=(D1j=9vGaKVqPtt^N*$6e3PLa)RrnURE)q3D%x5Hscq3!J2KYRmSkAu5D9HIq3BY)eO7tdnCmujF71yk;E=oOzlC(IEscPE1wlr4jqFC!tt-1&~qsFbU8aX!XGWktT1?HzV3A8kwB0F?;D`>s8UNHK<HGYew@lz=W<%Q6tzt?$MWpm9~9>{-fDxiURO*{CZQD+yNr9H9fJm8C}oV5A8u+Qa-<qw*9NK>GSb@4aitl=Z%+Wg2jpG4NeZw(>9#nh1~eM&Uvp;ob^6-Fj=iY)^2!BY@m4%^#3a+%2$<8|?j!7_T|UsI7b~#w@GfJE#)x5z2)j^0aCkIb>dZY9BHjGk!pKi4`304lD|hC_iBVrhid)Ek3RJq=v3phr@hz33@~;>^sdsKN@!Ei59n`isrT@;dha&k6HJ*=-A!9tJr2+@*4VI7?pfmPbgJ`Sf#y~yj&l!q(cugfo3PaS3zIJK&LcUctG*VBAU^K8LG+Uxc4~&U#xZGZ5BX*=7`&-wi(=jxs*PID2j1fN<_b3FGaGsz_9vZNCXhgzZ;+o3DMWCaX?YQL_3qVXU$r9eq_z}mWK&^BPha^DZi_{Y`O@C+ps>pYaVX`7ujtDS##|*NYmfPCwRm#yB*wC9Yttp<L1`|_65T?I|1>g$X5P{)%*<&peURpdG;jT}XvdN|Y`ohS<(UBQ6S*Ep@)C_Jr8u)b??f2W#g6Kzkm^##6CoUx<1J^`supyGy`WUo;`5@!276f3s&?M1Y17;6!R6A8{no*E~Y?ZtDZlf)oZX7^t%7{dCeymKL#@NGKEx|)$aj+2o4hTAni4mxofin!emlReuNXw^6HcD%2J`M;-iyPOK1Rz93JH^ICXa%`s`nyAgSBfKKVftSYX0e&8(}qO2TFj3ben2LTAiK=Nb}~hI!MiW}YN17Z2vZm}#Am=`CTDxK64+I3y)vhmPX3?algxlROl5ICd8X4GIIRyIEQ5PCPDfUoCvs)9aGt8JrSz&=sxjI^1O8`R3vKt_mHn4q!%b!gceLBwGG?Kim!Y*mLY)Y=9XuoNe&`mZq|RrkIZwNB!TY>p&P6MaZeAv#dB7V7V$Y2`^C4=(+xE0Dgbm%i;T*<<6X2VlwSunsBbF^e*XI^gj{6=C02*@S^*tKY9BO5ebIR81{Xx6wc6MB2BSWU0hpIXjjE~n|4StXr7y?)nY{g(hEN#EV87)%Tjp>7%lTGobats(b=46y<s$dGO;YL;Hr%5?gWK<y&1p2`xDRwOt1*)ay+)IU9aP-jM85pVUN%>sR?Of)x5ziqDddILc-ks>;NNl%+sX@CW%+UdLcTcf;&(h`xeV{yI8bv^-mKt*8V4uy&{MCGgoceQSTEXPq-U2+lNC5|z7~G*e?;<eMp|H`H4wP3v+`gSHjH6%10l3ooq>RI+4fVHf4eYPh$=g_J<wdqZg?-{QMd2h;v!X*ol-&zSJgi=IG`S&ldaf1e2v~O2s?Ns~EWrJva0arnn4#2$;0;I<V!o|9*2-Q<uSbX!=cjBwhD|}-ytxoDM_UUjINZqf{>Ycup-ZU{{kwB5Qd`R2+JHHy{x|W4d)m_5avZuD+NmfHEF6~9*aW^sERN*460a**#AEo<Spn*?m1ptcJkQP2a3**J7FHMRUpGPjlB-BxI=ORg%Bqfl=qUf5Sv=tI?FI?#{n0R!wMZKM8vVe83a=@!z1-4D&4m78bIeDpIkTSthx}(kvIHBjoQmM_zCbimDb~bPE+ue7SDy!-xL?+><p{E=tBydw`89ES)i5>)4h#0o4Y3N`Q0MMV+^$?OFr!^%Y3i2^Y5P0Fxga~?5)S#G-azc1rq4T9GPl==RakQ|1bW$r`7X-liU-U$dRl9hcTLlkuB2GHpZ5o)b%c3|HUAEP)>qL^ADSjR%DP!<I+#>zYsi*|eqsqf+e;eq+?&6EHzhE}xfNZNp^nB{O6@%rk<|l)zx}rGVGN{@<y__2Z6yJ<697oCjhgbYEy&^^RX^&tf3d8Y&;c@!E6MCG5^^%zy<tGl!Xs}R)`}gav<@T_>u(YJdadtn8ESqfdt&Af@!xnj#SLwTF)=6MqrGQi#zTDW&Z)@qnIZZJd(P@I@f!#2I{>Mf4|*qG7E|MXLzLr;Wj?;Wx}{qo&p&X>&`okbecA^Rn0BuHc`<fTqx7!@7N`}Y9U&h$c7k^nB&;7Nb2p|1U?T+ZWHrWqtuK&}=^QF3kzx9$5uv`jXQa3C^~V@h{^m~<xSVf7KrzY<4ec%39z$j+_jv^*by%*Vqdik!XEO_eg{m7-J|~TZv%!S4lA{H}v_xeg;!CI@J}iAY4&rp)1n9l>0Y~WFw_2~LZa&Gb5Gp0_TCu!M0EBShuYX@w+8u;~h=x?(8$6}x^0GsC0HFuIT|1efrQvCLVLhOX{XvD-S6{Q2!RKQb!d3~I$7W-mAZLozwfx=`gi;Yef}BSbBB`k=3imyE0$b7i3JxeYCe%T&(vCPOSPdkq*&sR0ps%3j5}r=OL;lH6AB(I`S?vi<q!6Co5ArTWqsVOy1GQ-^0HVA?Rrse+H9ug5CQy3%)Xgw=pz)!9>)jOg|Kln7Uy*)3vVN`{bovp@4cC#neSioew)?;@*E<8o5y<3_6jk=QsJpokzTG2HK<BLrd)^JAJO@4jQRLa>s`KdhDV?Bdje&{P48k9LLl2*k1;(S)I-&I|DJ~r*Y{xa~lJ-9n{DI|_3~Dod+f2tnU46^HCMHnEb6gR*s$7}$-CZn6Hm%t!Ol@f0l08L#hn@nj30H7_R({TE;VgQV#_hyVdP8~cAc)wu>tGzL(-f|{$~ul5$pEf&0zwadka^5PHiacOAM!>r<Ntm8VSpF2$dTU+1M|etSOIqk-0BD6P>>uBR{^!hIT75Ct0bRKH)ufmDDQP}6_1RE<gApU3v0~j{--!UUY6ea1@brnOT~pr0d^(W{#u%cW;Rua_V6TN9WSEi+761PD0BjsKsyYLz$~n~g2Kd~?cWrbZn1Kl{taY&dIqc}s5{H@Bmk1hax-$VoEI374;gqvP6X#6wvsdpkf8;42NoCNiaVaEw4Yr-Gwfq(l>KXjQer72)<=(LyNv^~U^b+zx+^gUvQ3kcG{F`|1Ld4KyD%T2di{C+fMSeieZSi?&Jip;o*}GrTV9(sf8}PLN^2waY4APT07POp@+TI88IFqFb3<C<qQd|)M2vIoyOo&Jgmp3u|MK>(7FA^$2~;&3%t^+cyCDN5KqJKjCwrB6qYBpHmu{6<a!trhY7%XRvRNR8OH<=t5BSD~|Ks(?zJ5nSiu!2BYTKs_2nY?x#jdZRWU-MQ&2A<oaLSw)^X=Hh6F%jfPy99r5WxSIrm1B1kxA^D;J%h<@ODj+FQ$a7oZ103k7gJyG0Cd8ll<Dp+oZV47g$`G4uugiwImpxgc|R2u#%fZ8A425eVrgIu3VWv{Q*(G8_evAjy~cnVYp4$`fMx?Wgk`+(!&NhaCCOyr$D)K-NbO1$#}+g$r_iIYpS~eB{B=YR0Y_qB?a2QAI*z`UC<-AY&$Vf75EQ5YDclomyNHKcT$R%{O}&{?;=;Tvz5hqZgfD*lj)_+qVn)*6{wlcd9!&~x+xGz%3Xg7+c#Z}SfMCb`x>ZnUb<`+j!}jMjRTL~lciH$+d5oiCgD~xLKhal+?3zQD&?M^9FVxJ;a+@8LpmC3udu9+tQ;CERfh=;K7I_#_zy>1DAJL!%&fI6n#ak(2iX|_(YrwQA#1*NiK5<+p(w&U0a44izu=<?l&_Kl3v({-?Kq+Ggo~aknEbt#K$x%tCt)Wcua>8!NZY1QOb)`=c0158OcE4P=?tHTRg@Zc4+Hu(I(<4T!4fV!*mKjI`TDl2&<)dr{*?2)O&>it^re8(?zWi5oKXTCCak|N5tP_#G+3ORd{Yfa2BHxpAisVdz25zde&a1<4cY(*Z^8A{5dU2qK~vn}p1*+rzbVrG9j;t3JN<dAH5{psKeO=cM3WPydnK_tqNU<bB5prfxo{Whfr<kM4}vs7rgz(y>eE!xQEJ#kc7cW+=`yI%QT-=O`>F{J3X0#|4u7h(u!Ah79xo*`;EawkEQFXV3Lj=guredR#G0#)eM(?-AE}2-1HNj~P!CujFl!8EHq)qfj6gQU%bmsFCt}4S$LzIWl~K3>YkVE9d=j^QdO=1VzPqU{s>(+tVFH3Q#nYbb*I+ylxrP4jiGO}Wa7e<9UAvT0FYo<Q*f%_$czxU&$pU(4lF5*Ppk&giib%f?q4>2$(#ZyDVp;M5m1GgP+F5tIjxNm6-32Duu3aI9?C^H;6fo^d>Fq>N{gD@i{O@R>WwY6)aLI!Mb#)mZNok*^th+B~&ot-(ls*C0t(7zoc{%_<8*4koZjiIr#bDcGLqimso>tzd(uy{QY88-j_^!RBlv2u6`hD#D2(GGH5dZ>=0Ez&E00^VZ3BmQXzjMmmB(*g6gYd%jU6mN6&{jC3QPi5X2Q=c;zK3ESlJv(evt9Y;`;&f9i|x^N=A`o4dISW^xpO|~$$CXYQ?Z_mWn>a1LeGuKv1hFr2qK%NRVC76>khY&=F%iu?^W*JQ!Tj@$3pRzj+*BE8x{UE>I7>SCu4BBfmE787B5eqIM&^>ceOuf6%=Y_alPAStL+gC*>d9B#d7VAf=IH?&f9kVD*^+E2oZsAphSKTq58lH)%O!$%0o5x^9ng5uI6zyuAb0$QC0)fHA|yhc~CX2%l^%D&U4M|iRU$Pp6t~vGzqJnQjKcQRv)8gb;D#0g<h3f`r$#u$xc1p9jnc+R}^0r87!pl*xs%FSN|=>(iGOum$tvo=$-C#HuiNj*SStgQya3i0|^-~#?z?>2+c3`^55}Djuqc6!-Iol)@Lc%OnhS_<k?H{$7HtpGQD=z&RiYi0w@!SpZ`XuM(>q*754BDHpWZK$93kR%=%u>+_u(GgoEj^#igCQ4pPS7{ZG4&s%;zHQ0K>&qV%RHD#by;mkJPo_`s5nL}9wE6zr9J7j4cg)+xpk^={(xu93muppns4-|qic?(@n!)2|&L2=<4BCBfdwc?TXi01TTjdjxC%kkitLh6Oq)Sep~yOuq_o@9!;~r=7oKxxcBAj<`5`XB?aOX3t_;#YtOY_3(Q3j}54_duBC)0&^e$3=9XwWRkgHK-vPvaNq~jKuHyuCW#FqS4hin#!xUYKmafRfCL}_sT59lA%eno0-K`gzU1317<h$?BT~-aY3{|PSiVn^BWZ*liQJ6^nybsNa@Ya|D4Io&g|Ckp)EeQZ&wT@Z2YM)|Z^Tp)WXV-?bPa(^b5Uzy8+>3BO*8nOLqE(yt(}(!_Ot^@nnR9sdn1mc4YwDPeVWu8P9K{GouVV}iHJ~szr`gjo@p6(#O6CLFJn!E`m%YECU+sjgy%hqMkZK2x3NveP8vjRj=5E?LBDrqNf60Z`;m+gGSDivM+$yspgU-rBHP706qzmE+&mn=VF_b|AllPSbL9K9-mR<|&RAkU80I>V+hF9EfZe~t>xuQy%Nhi8GcEqp=Yt=Jsm{HM!Go#u9MEQyOFIn0071$`WB$Vm#FUa?8yG3`u2rI-Ig4tv_=U9|4vDQrbJF``!IVnRi(1<2_3YXD!AB=8<s@Njz_-xNDL~e@V&g>p4#E%;N;~l0v>ph7z2fvgZg)R?D4{EHJ=6#H43pzdD(jCeo)|r3=z47)cA|YpJXn5hc*C3eT;K;n5f|kAOyOnhSZMAXPKxSy1SxWo8h<X0fj2e%y#5DVqY1eReAKm~;K!Frid8~%RBL>jv))}g$oBN1jQsz|esTUnh&`+#3?25A@IqT~N#KI(D9JFqhfyP40n<#rG)>*aO~vm>%PZV9W(gxOkDzgR7hszBIF-p&uMUtlw+m)0c%@CKWpXz8Iyd#)$Y(sfXc95argr10BduRC_a51|SW!d4X1+v*fu#QGW`{weNX5If4Pyjoi~<gaMo{6dwOAx33sd^SrOcX}B`6Xkb6sl<wwYcDtd$a21xV!$Bz3D8lWGWu(fL=Y9(o8&^MnO0VHP3by@9v=wMZ1A9%da=G5gaM2uvZE3Hi+SDg$L1DMeIZA|aY?9sPNVeaOaqRBh6PSQ1wOdDcEM(;on87fC0{o527N4)*CKu!2~hn`2l8AkgBj;V_5l7imaj7Ch2GeeL%)Us7|ZjX61tr&$j3%3lsawNh`)m5=f{+ToGJ;ol<dFe*mbEMXOf7M}3~3ycE0DeE0htz<;c6>ze5+`CO;^b{(4pPbkc&T!)?YJJ!IrM0s7R)u)1R~DykxOz|4SNF0N?zFu!77~&Q^2*kRYD~Dwi(wD#vQlt>S^WT%YBwgi?p`vYe^4TyvkJgSnx^Ri*sAH%PyhAof?l7wG|AUbEYZ}qUZZeWU$WzISp?$rqgVLHYJ*pN5pSJoem`*c2!Ycq>t)02@47_?e=~eOvMJ3lYm195q-oGhvFh<xVjXD%fd#;uc3s8+xwBNd2qzo2iPy%tnCPjh<UBL`Fm2B#KO$YGovCgyZf;638i_$O0<)O^7_XDNr~|Bnjcgo>Sqqsa7;|Yj&sgLdk-xcm`3KK>9NA+=cK=#9v9Ymu!qPRO+$g6f6O3|`%p*jjJIv@Ic<<yKMfd`C32@S+&LOi|!!PKi<GH>)<CLL;%2AdQ(j7&(EsJdYwQI-2omax%x-x2<KSDC;V0xzqPZ0kfrR9~h_s{U+f$wY<2;TZUwtY|t28KAwoYAR)Lq10RwrqfFnr?ztN0=ABwu9|0apXz!foxaA)$P0J^Ssn?=bz<UCn7vsv)B_O-3VXY!4e#N1+ay9Q<QTGS(3CrW;3Fpm+zZK9gn@g@d_CY!ZbUVf>^UgIvl$WswGK}@Wub^aL9u8*|m985=qOvO*JaZjw^cSngyLt=|bJF$pq~28_6bwaTBe|wMkO%Wodt(HXi!{I5Iw0y|0ca8k%IwVsH~4fKt66gt_}<F(F?tY5XxBfv(NbPB2T^_jV=*cpmp0z<6aPRPOJ-vbGn;F}o&EY_JdrhUFuWpVl*@!No9BS7$$h!m9WnPBFCUg*RDO966=Mn(|P8D#QATO6{6pdaZ`X=h(LypT|Me%i5S64`q$#UV*SOu<ha}8MLtG{8=qzS9Z$c`(UgwZ<m>ONVb637eJ%J%n_Wqy6kez^aRoegXt|jSPQ;y_OgjqQ$0}82O{D`qf_m($n&lq*j|oIq!C&6o*J~Aa3vXd=N2Tuow6!K$jPubV`D&qQz^Zx{R>RB0WNi0j~_b=tF1rnW{PqV=$IUu7<SaCF1K6Lna=feq&z|^Ow7C;ftM?U^q<DeQ$7mjARh;90l>X_gYd_6EZM0^oJ0)wyr+N;Y@#(eEr2Y+NRzsqIzKW>iODcUvhu2}<eGv}(Wri)OwZ=77Ic_<dky?Ac=R8MPs{3`Tx-xC)kIV;p}hgxj~D(cEb6VHNLOOp8sI<!fIO%#O?i4kF0l=O?0H~7`whgYlxK~@7Y_b=;84Dhba4nc!5eOMSF*!I-F9@t@^E#CFg06M9I&#Wc@#6QOqwV$MpvXt`Ki=nZE)&L(y$EqA3e=Oy;_(&S~BQoC}}^X7V)djyW}oO4l_63&fHNK#o*%lN=(adwo$B_NypHCgfb6a1-g*!8MFFmj!(dQW)^qT;<jc^#-Oa1r)h1VN^7SGh!&0zzQ7{603GUR!a~0}d`5B(<68WM&hP1G7wVE+Ep_7tih!<L$attin?;%yp0Mx0{)!rr?zv%lu}<q-Om|%Xwv;9)xlg#T9PzkXd@MjFYCU{H>o`o;Ou}CCWo$!<bP3>>!AbOOZc!wnAX%T2$^7<m3OTMMhn(a2z(!AkQ6bV)>bMY%?QVr>73lB&zy=a0)IcE`*3HJ-i_3%zohR|+Q8pg*sn77Pv?Yisx-np?2sZ?o;f(XBE6ZI&L67+ypNBx)(!HCjn<%Q?<X2DKU2svc<!d$EIB}H{eC`0!hprM!yJ>Ia(xIyLBUK`$4Eo~8szG#;hQ6Q1|DW2Hkt;ftyesO(9H6ZU<wa#2bdqW>4Z7%Fsf_5aMozHvda@~hArC-l|M)&LTJ+7e!np9Zaoy4q(k}{G{T>(-^zXHGCYhe1h=3#$Fd%nv7c7}}%#OAj1P{S#=O>!)hHi$2(O$%iPq`j!xAbb5l6rVwOd5`5^XN`Y6kba`0t(+6Bfc(h3Lo1_n8ljH9@~$>j`~ZrZX+jp7x5y?Cwmh(5d>4pkKy#|4TPy(M*$)eJzgb_JQ~2bF34dOt5oHPb^I{X5^p{Tfy)x!!_E-8d4W+*u51GY7eUpaEjFfSG@^s-E)T+dBjWY=q%{b2TLjg-$iOKKm<XTXO0!s+l9?IEXqUw6Vz_y8a4cKeA@f+5$Pqf)ctLeaUavP>l8hC_3-wz}8HT%nb2>1EQ~T;SPz~&--{n7vmGdXyydAc7>Ocgwf3s~(m>)3<^P8i*YiLi9`)+P1ck?&xCW^!<(5imFkUpty?yS>Me(r`kpb6G3L^5kLixqQB4(1P=Y*kUiW0CBCZaK1(mu_a?(UO#ko8v=Ebt$>&YoEn@wLuJJ)tfdDD1vJ@eBpej?eBlgbn<AopG}&PlKf2EIf~?dpaP``5nlmr!8a^Rct@ZyOUcRi6LMbWE1CLBIrVWub~r-)H;63A%*vrY>ElZ7sX^#rMy!vu-fQGH_MOu6YVBI;Sq8^nd>e3))kYL+H3HJRP<yjG9iRxOs;AlY*BM^(Z9-H&w}S!<7CZUuft5oa3!3ASTv-f|{YxNYd}KjFp3Ak?CKtqk5@V*dCJ`s^;(4#+O@U$B!~;Wo8adUx`rZ#!k5eSN@3xVN)(UhS8F_}|O~?$Exj-!>=Dk>Ph)AGhmH~m#X7fTkYIk=3LXzMnoNmDeJG{xP3qumBNooKBE1<8C)L@rMu@|})$`FVR6b+qc8=57IEI7srN!Nrmu!BYX=+gq$6HNPjt6YM+_N%K<+B&$c4->yeldy^DRO+(6=zwptc|TfVTppZzRIC6ILftL$!ONPzEdXg!_96ZyGpm$Mo>2u>Bq}+0xt_4&{hVvZ2U9n;_{E47eqB(oRAMz_0IOX9Nlm97E%1#}1y8q^Rccfl@O+|4ZO^J*82h)=lglt8JF)K+yZ~L#^j!MrEeX~Pb)6yxxe%0T07SWo0{a=9`|TwVKff8=u;ck|{~FP<A>t{3+eW$3?lA>t3@)oRUDX7yD=LyRED*G_QqWewjWC{=`y-FQRDki2Qg&A5{pPut@RrMLdM$(5#i;T+bOiJ^UXBKn<={$*hJ6AEtSALqU{S_kl_l!+0Fwj13TVk#1a|oRghV_5iW=Gb<<zY%PR5dw&G4%RussoHA8h%2*>%l3uYg){SLZa<p!$G1oEahZG)_RA)`QO-C-NxWDYWZ>na~(4XZ07JfsAB2@`v;4x>^cFr5_J>NEMMLWCnH1@jr?ca;}NFU7u6D3{mthu1q|)B<@_0J+lP1P?!?sKCWwz$B_3+vE!Zz7GIxlvP0A3O;^e5%q+u%C2p5G+93tkx8F9PL1x%nVifu4$zB$sroUP8R2fOZ#ek{K1fV0nNP;^g1Oy&SM47<>Yq}sVr>tCi&9|$nOAcW`U|}@uFAs_?=lC(M6vm7Di~+F{b;K@a3-<LDciP%P9RpmD1bpfa#3t_{dG`-()*KL^H}Dr$GUjYqLf99y88iGo+pE1|lTa!b4ij7sa}!Qn3f8U|QTeuNR0Q@V$*$>T6$_{rgH54MoS_8*14Fo>0AO8O1q`lMdd^&8_)uRQKVS|x$ta$YV~@Enfi)+*6c)X|lyxwboK)%t*(fnWpxljjKODb$UFyGqu)gTDI~oY+l({$}3<EBzjm-+~k1KWlVn4T7;SUgHs9qE(w|NvZQNUB80JEvRNC;XruO}{ngD1xe56FF>&2)7rY7Cf0Fqz}Xg(%rXFv4}}*s?(-kS1cXf%vAQru~n$>TQE9yEKU>!FE$a!LF&Snw`V{e-F($!^1UjdNZ|{W5u0tM!{s~dWFr80=sNzh2~Qyy#yJ2?>!+KP7$v4zVdR_;~EgUKoCmkzhz*lN4E6~5Yw8s?T;4t(nZ>B7s}m9is=^1Nga$pg;&OoY6@343i%#fz+oL*EAmQ7$@7ydXoQgvYgwsIawWXdzhw;U_C5~%Yv;ga+eImvt~qQS%OjiFM}V$!tI24wAA3P)?O-g(7ky2eV%bV@MahmYbE0{aGUy-WD3tU!()LA3#oiG0fZ;GGYUR}}&vR)$H8y@%O&2*=i#-~Ifss?Sc?0CaA89}!PL+O&paV3FU=qaWv%zw*=BRE*L$`MJ>8VD$M6M+UMNk3gMxjcM8F%YX2XpCck5}6q9VbflD9<uHZctgs2?cvbWLjr_EX=9dqWUy`rYz8g7#zIPEYm|bhwo8g$pXZlvs4z<fjzqRS^yKCN{#snc>0ojG=9?Ro%)s*fWK`my{NJ}X`WBz)sFe82Rjm%rdJ+Pj<mPuqhM6r-YOa(hl_nK?~IG2MI+Y%q_w&)1{j#aA(KarT=AwHq(!sHRk;K@JEhF-rkXM7A_btjZw%o$7(p}v$jS=Bq0l3h(B3>w5bnGDYD@&`Kwb`9HlpivZ<2F5bMCfNm~BI1-jPBUtwg|DQ)m5dS0RS0T}6h5I3oet<r^hp13nO;%KL^`>h1$bxoO-8DY!bhtMIsV%#x|uT5QmR^HiMXklVLzCXk|xwasJF845I`F`nZWrrB$3?_?&sw#o(bn~~+OR6n4RC1`88+W_$a4^}bxsZ}bhwC)bjcs5-_t$M}zH@gyur^6l=h2otXJ6-3@2otdh-rGjLkC??XSAjDkk_m#k(u6JE%s3EUseBULhvqM52YOSTeHcp{2(N7p_7Exx3|7u{dg#~yWvMEBds2YBCve<wPu0#!G<<U<*;)Q+NFq^s@x3Lerb6b=`vs@K-G6>LRE2ngKdc__bhrZYrs+`iRAreNqU-CGgc7^raPwUW$P@a;@Le5EU60n{L7(lBF&BEuHaXUqs!&cNHBbWq7htdz)8Uh0n-C0V_De)6{o?+f`Y~xYXW$W5BU{5Gt)#)9E5|70<7l&cSv+AEJDPmt#y-%QsnZBA@Qd)0B}ML4o#hrQY_C>-$O!=hosJ2#8&})tQu8Lz&=l8hqve?$%;9kPjS1%KN`d*D7rb3CK9<fE_Ai1X0S|1fo;cE9ihco%XX81N=d}oCI7aelJ3$E|vkv8HU#tWn+Eo6H)<y-3&I`4Cx8(G$*DmT&RdJVt!y2vJU7IB=#Kizv?KL*oJSF+ZxYw@G{9q{P$Z+l7d?#QG>tXs3L{7B21~nzlZ>lFrnqbtXp04})qJ}k$tvUR#!`YntgEcw+hZjL4rg?wJf!n!=(Hw3*67gB6P{?c7prMJxOT5i35eD%MZ{>iNm+wX_);!_#<s(51=>KVyiXN?&M2xTP|7yyK)+*DJb`BFh6>9W-f-!uLPTVxb5G8yKWI3qUG@XAjY0*_O%OwDSdBqO7K^YN{eg#@O+$aV=wzu>^l+-{_dsXp%=F#tU<&;AKPx!dFD0q)Q;1&E%ii>ct1aF-;EbX55{&vD|3fOqmN`*-7I3p6~EP__s`cQ^A<<)_zWoT=q$UrL1S}Le*WP;{QR%)*gObyMnZ@OpwER2{F?W;trU>njs_YPw<{?-3jHpIY*{Wp;flW6Um3r$VJrY0vTNL?J(l<_UND3UV(OF{_BuzK!mhTt2JdnP0yM4Wzw?Ji|GDWs7Z`bpjS+K_eUx1WbQ)G20}FZh;%5_y&oGRo=Ov@V_{UY?mjlQaZ&bEaPPZOaJ&bMsOWO(|PQZyz$6;GB7!B9bFNs7^I}bwA}UM@@qVbr3k>lR8M6m?S^(4Xp}QWPM*(n3*8Z2BQ7f!f&1FUdRAbyZG)jr{%M${7tGv=0Q)7oL&U+S2grnlHiP!z}bOG@4rJ!sK^J*%kmEP<<!k{G4EM;S0ST27o!|zahtk|Oq-Si*jn-E`i$GMc4wNwXcRNt^egZJx>-~AVbg{oV60Y@TxSt~Q$TFNi-i0XvJQtvXvKb|)Q9^MA<wm|FdPailpdv&g7pDrfMj6Q|AsczIFqo}*Pnws+YEple|6oHOsB&*g$5>ESb!$+B8$MYheaxgumhS!T(6oaCIY{3tpkzrgU_yb0~1dnr@muOD|Q+{;UnP#+>{TBNpS~J`tYid*%D6W9pY&J++v*TeVM<d)C~OjtAL|DNyl};MJdZ`aIxH<Mp`xZ=VMiepG2y;ZS905k(tI%$cvg=1RQhcg5{tsh9rT;X1M7cN)PNUYhy^h4EU-MNk3S)ad!oSX9P00>@Cnl`eA$CR)GV3zLS=F=n*5W4*lz_EJB}YkPWI5d5!wRaj70s1Zwxi+_W7tZUxeX-BnCpSR7{ZOTG5$lEn*{8WCa$vbhD}aTFDW_A86wrdv}b(<^n)1nUmGN}ItAgAngMAD!%)iF+j|3v_|#apgcJm*_AK9FM37^x5`LTk?|mdU-i%uc))!x(~ua7h<CBXNx_qceMXJ9o#dLFG$ASl<@<))5odVVF5B$N7jj`-G>}R$vjiqAm=y*ENrR9;m^xft2j_8=>c{jq3m}w;Y@x`7H0OwQy+4V+w+^Zl5T9m85bR}e$fF1|G!znH4^=Ml6KlG5}PbVcB|Q*d!P{5S_FtMJL0eR3H-CB7#00u(Azsc4&F8s+a$@T&kB>$$JNI_X-*<5_3D6=96l{$eI3i4(sc!(?-`*@AfeVmkK#IWuhjE~0y!rJ0Uaw??qO$x#<AvsFgR{IXRwffXhVsw?6=DA&74!@0h-HVE@^@tgd2lbJfGv_fBGa2^3VyroKZt-5(E?%sfsZW8IPffmW>&E96A9aa+t@=g8^JzA}pY!d0Mvef&%m?<~qTUo{L*H<<F>s>gU1P+&(_~lbA$H<t%K3RZn7o>8&^P{_{abJ%m88a?<Xp6k%$VWgZ<|PRwr`zp)w~cp)Jkug&|>?i^lX3*d00++RlcA4z%g<+c`<2IbtTn&N?62y~EZkO=Z|$J7W6k?X9~X4o~ak>v_q%@|?wuNiW3p;X7{!b&$IWQc{2%}7<<kg~V*7SXX=R(;EtJy(6aiLVW)UpQ#~-j(W*<~{H(nHy<2Qf9Y_h-1J`>rQtYh+pvG02&u{yU{qBn+G5$@2PCu8r&5tOX+tpo8YH)&xsPl4xc^M4G4dLdx;JGoJofh+E9pD<xn<VOyk;8(bXgCP1(fd6?{y=*U)KU0mQs4LHOOA$BVP>MfhRG#n#BG*bOP6na>g-PIjkQg3^3`s!M5gtHES#6t}=*&OW>)wL+Lei?0YZ3!)?xu?^O8PhZVqmHg_4gM+5;Oz>6WZ$Ygg6mJW9>T4R?mVh~DLL{&NSnJko?{tm<CH^>s`Rxae$#k`&cm#YdW}i*~c3pAM5sLVmq^<Mz(h+xO7{>N#6ItQIL+Fv2O{EwY6?1h67V%8}FooAYZgTZTB*I#?ua>~so`CcvnhQJ(ao~LDmxd1%(48BUCG0YzsxqaXMQO8KRT(M;Vy{V)__t$f-9Cp>8Z%N#n5^*TISJ;ggt!KfO6CdvY;KK#tPlZ1BX-2^qN7F9P`v#hfm#YSaowE88^0(^0l!jrE0?sVhZlfjmWz_jB-A3YVXQ4#2|eJ=AZe?5XKof$Wa0wYk<hq{-4<+|bSKc3RrR!wG1K1j$f8=<C2*HkKgr;dG-NZoGHr+_SBo_7t8OY}_8N!@-ui+arY($tGa6A%-`b&*Rc7lu!km)lkWQ=BBr1l4Xp_TU{gr27BOPoU5qrv%RewHM`yqbP4$O*}rkw!0K4i}e-&SKUJ;#b|6xtW>sbK*qmKA4ex|I_^LJ0mUrgvI|AYGc!!QD_T|9kL?6?y2jv#+jO%}XJ;B+56_0WP7aR0%~JKYy`C>{?d55Bh_BSN~MZFHZt352Z$`8u+u1cr8E?NgUu7xq{$8H!_=V^B}h-bj+>@SM<M91_23x;Wz{rCP<eQzHHfxKmJU4bT(@ZsDGxJx|<>q2fhQ?`MjRWTIqjd$DlB$Ms019!mg)o+9r%^b%S|K(K8ENczrI_qgiKV8dXhWBg@J})*`qMSJgfApdL73L;@T$L*|>Ij@r)Ent0h}pjcYzLA!cM^9;Fc!{2&H`q5=04rBOqR~#1tS^J>JPm7&WQBQEneInzrYDI$JBc1sOG(UG+RI+67eIv5n6^sA1GM5#Ue+T`boA{PeoN<|r;cOjcE8zsLC4_snuMM{kQr2Yv*+Y<Oucu9HTXje&W~(?Upl+|PUKxSr4OyKj{CTx<Chb(QHsR)Pe(4jntTj62TL_Z<+UfNSH)C(_-Fb!XW%>&d$?dJ{U3|*_#oYhGly7a|lpyoa7Cgs%QncJ#&SD)|gpuw0oZNmG!RK<a_&Sjn{s`3#H@U^ce3??gvIQqOww7c>HPkjbJFy7>&*gZZ3qGCm*uKJr?2985(hFIskM#lB?-%S{x!)2w=+}TZk`qBcESu%}aiBIa>E6o>kCcxN1T8vchzeW~H$@>%fe^>O#Ru?O?xMy_jVMZ-`q5*6@(RrQnA8=BlF{I30Aeib0h04xv$5yel^YwwmpaCIjk!h~6@8eveYo?oKD8rpCs8Lpt_p|QftL9E2x4djdAG6xnMQ#p!HhGBC<Hza#AS}$1&9xF?;?o{pBGG#MI+EhMHu~mP=t_LHnffnhfgS^ON!+~cktkPZX^KgxClEC*S=yn;QCUMyxRn1gxSR+zkGSC-`efWHll=n0SH!2S&S1pwLK*M*4ATaSx2Mqax^p}d9DLJI!D8PRU&*=jOo$*((Y167J`vpu$rVdzQ>{(!ukV>Z%z?_cERpHvLcR;FSI4?Lqr#LkN6S*a+I~2+dB#C*?DX2@=mpaJd5x)9=_5ab=&@2*W~A<k}YuB%j78>Mw*e23OtFcMH`%37^#PmYT%$ZchCMvjipuG(;L&_p>l5C(38i!N@>D~HGIcER8x1fFvZ2p4W9Ly4=3^3Z0d7+>4V$j>o~S9D`3RWXpI$ryi?+>-phal@rQ-s)-@PiqtXP-`}G&6)(9o|6J&qQqF7#Zm#auT2yKQQ0ZsS>2l*|iM)dD*6GlVVMXX|HHqhXPE?%qK4iP%s3M?h+$~__BW2hzC<FJytPQhy9EkWj`->DsF|3?^5LEX8!;6`tvi8>(Q!>@amnt|~UHoD0J#}&846H3WD{$9VFMu1BHE(?a)>Vpy;0^zYCl3-QogqwR2XayvA*w%V2J-6BC4rA|8C*c~=HsmIxAK;R^7bGv#%0(8p=7(DIuv=Dhs|tWe1O#A0>Q8LFh`c66y`y$X@!er6JH6#OXYxe}_RevcjAG@uX?<s;X{iINaU_t_Y|5~Oybi&0ImS~W6%FZ(4{H|O_JGV%dmwI5)Wb%lLp7E;;*b>pd?C(HOgT#ZTStP;s&XFtbUz<1TL^oY2td0u&?=as40yO_vCG>dDVqu)_V6HL1BtEoC0lJ<B+7HTO;s3cTiS&2VzNEQ7}ghB-a3freAHgi@yAFv3K&lU2_cPz9-Y3>R*Y9rrhETb_t-%6PPcD-w5Cl@3$dc>o#ta9BylHPzam{!dLMp@q|Fg}L(ydjpNh;r{8jS+zx#G|rfJDE`0$pzg!>0p0l!`FX?n-2gfd1~U`WE1biHG>5z;j<`J6lr5b7bxAm$MV1Ek$psn*`7B{qV2?^sH55Pca1lcM5W9B%x@f)qOjyHiH-&)y|4I74?o%PSOQ_Na66@ZAsdh4mT8N}GLf2Zu#@^vdQdfkBM2?>9*Gc?74oy@0>IHHlXSa%wJ7nDeEn{NPj$PcA4|s`NW_aeZ~bKKl}aPR>2Zu0}Y#W(p*KE)l(L!R&Mb6Dh<-K#ju#d_`nA)TKM65hUCX$xkq>jb(jh&<WvMyRbGGR6E-P)w4pnZ<k_Rs-;?mh5x3m`P^U!g@qXePMljxV=K`>GVdzvEw{D9(fWwQOdee+u0ugkP3+~=n@~<68s6Ixs!_)e_ucCos7*QJZ`kn(4U&f?g4Hv}-Vr5~)Y@RwOi3GT8+OQ<Ia;eBBUp&*FLPR})&=QCPuV~S^9s;}Id^Lt?|gSQRw$+N^2vt?K;!2M%s?o(EHyCC*ELEJ_1aXE7ESH{x6I=C3HPM@=Tn3P-!{F7f-O1`zY^o<{|ga{mOL&L?uVa}Z30aHFMmYP)%zx-LCkk^s4d#Gm&E4rtZjYrJc!A>bpZ1(P5J}>XO@y#I0$_#wT;YV>7vjmE}I_sDG~7R+dQ<`w3|6|lgz136}9?G1tmXs32PJpDUi_}T0w1h;)kWhU|~@di6gy}+HG@OH+M&Pa;dvO|DsX>to;mDc;mU$M3Vq)^-F<bjFqd(N4c9~Dcx?ld8XGUvlp*a^X!^ckn7i4Y-$JI!;e_Jla(#!z+;QwU5fz)P9%}z(gybq&VgRr4Kv!)Z))H`&UiA4>RLRp-Mz#E%!E8OKTK$+_Xq|N%-M)1h&8SyszI|rh))#<A&F`%r%NlcmKjw2ErQ1u#Fw*8Qbq59bvr8MBe~7*V(Il#+W@HbN_%xP=l2V{?q)pTfvQP~lM|5-k{!;lnO{kytoDa8ETWo029P~hkd#G0T=~tXY|Q#_5pGN#D0mzz+Q_5neN*fUT~R)~_GdBZ^DdUP3wHewP^RfNsirJ#j@THHLdGk9wjM98$*34uwA{!jtmo*@3|!CBHe|P6H5>np7W+bM#m#B^59L_qhzG5iWKcK{i}7hTJWr**5tCoWh`%oni^Z{+2w_Viz847H<1}Y968sOQ-QE*_2{=D()G#m7_b{mg8*(eYA!MWzA-tGqKTpu>>_?g=h7>ikhqnDf+}%7P2Eoa{_^PcYFN0!-&Zx3Fc-dCDf+5QJvJumk%441-^ro3Fp+|P=G!08qBf>~^JIiukVt;KHhZ#y=-gg8jD|2NxF1D(&N>RVTLr_*G#lgMu0+1$Jvms~rAoy&#_C>@ll*N#3uTvGqc=Xq5f+$;U8BxHN{WBWI);1;wK@pXRQH|3noA1tREH;xGuvzihX68O1YI#g%3m%+)7}~GFD?qhxvX1+3?){m8EM3$<Rj<^*Bt82ND<6dx$*1WTL)@ggj$xkWleMgC8-=uBBa1HdVei0p@7!M(<n0oC{Co%Nk#nNdx1+ZR)U$n`>|Q@sxpw7A?sGk`uT-Gmxl2jIZV8!*mBOY^0l2gfEnlb<_wVjb3A)=Zn-lN`$~%$*yM(rUE%dvm;~nrzL}$0;=miYfwiq8J%*rks(T72V>i7oQm0!y9tsXYqgf}`g<ka`G!zEdegW!1@JI}SMVs=@i0hK{exTz;x=|n)$gqf(g>J58(p;kouof;;Vq&G&pm2K;Df8Mi{Yni9&vUtdCQBJMm?PqK!dyQdLqg?aszI^>{iYP=6_Mo<fW;6~(Btdf#QsE}{*JvJ;P^suby}xp1;mm9vnHUxM0z~`*YLR>zMG$eD4gdfE00rth<1onE4$F-@*)ovc{P#k;-%Vz<(&J;ZH{Biv8i0SuZ4U65fF#PA+)^f)GLgM=lg(Jks;Z^}90#ZYngM+QmCK4YM+{pIh31Sf^MawY-*_t1a#P@66quK%e1=#az<5AIgW3r~QSHFBjMT(T%xsa$fOSwhGzlnkLl;a3ioLEG%?T|hn;wsHwgQ`=jJdlDSRb}BEW4_Mup^V1NUu^wD(|VAWhOKlx1Eb!UG9mQqsft(lIEg$KPT;3i8ve~$z@U;=Cq_Eio8z<vr+dtYfgo~dqwnenP%8|MXUN2QWhbqS=lCGJeM#!Q_MQIJu4EFH4CH_u3QxMnG{O7w1sJtQrXz(Q)dX3adD3@D3{?bwsANfRZobvl$q<vteX<16otufW@fS0=1vL*rq^Xv6iPA^TGw9N8_y+K8_&k00(iKdnHzy|G`AX!h5~__ErTgBF;g|_*qyV42gE+lMKnmpzr0PGTD`0cY<7iB47<SE2h*Tn&zv65#k0wH=JvVJEkZEAgwmZEE`M``9-`;eB5NhY4N%adY_>_p)XcfNna-3pLque7!RW?=M#2djG!Y!6o&}*SmTN7mlnfElyx2T^QKcyv?ISDEJZ1<6yA%*{*=(Rd;G+O66k5H>zrFH+HdKDB2k=>8BPx{OsK^Ku>__zI5aQuKJHaa#yC3&g8h_>U_8>E2S>iS&7MLDgo1sK*l+US@IvvTm#j5>gO^anYn!M6^za|rSQA`h|4-2*h7+|1W5MW|0IZ4M|@`&`Yu8z_`R_i@^@I~p<WM6}av|wIFcmLWsz_fEoovTBla<X9W@mVdM2vgxUkib}%d08Hun-~xnM~kqz&P|ZLO6+c607fjcv;$&Wiy)e+A(@SKJuS<!EX(%uvh{2`n;zNmz4vTVIx5gR_<daE_KKy1AWl}_i?9e+&tIbZF`}X`Dxcqp6!#^Mt8y}RK15;_J@aJEG4+-j8k3ZKL(-00T-hT@z7N{*{o3J_{3DG%Vz-Qv37j7vA`CSNyvWPIzPDE}%I%E^2&evaed)b$`$L5P()+>ntVNCz7YS>t>|HYE*`rIT-kJ5N<U7<v9M}+~--8PIb?3F6>QvE2N5k6AWP(u_+FAAJj)c8+pw}e+x-N|<;;6WzLp7?J1>vCaFd^LteQ<H&T)dT>eaI0cM*gXD>#nFWE!=GEDqFh02jvx1!38P!JDad9M7VLC`+CbMMEm$&lg+XH<4AXRC?Q7)BhueDc~KgNvoBT>Kpz|solB@??~rKHAN#Kd+|R!u=NO|~hjC?$k#={=Ls|N7!B;Luq3SO^j70tjB|n$gcLLWXkkxjV@Sf-5Ztv~g8$NT+-36J`28^Fie1`q<{bM}Q9W}wrzsA7?G5FK>&M#Pi5g}w(kN+$kn%Gti-TA@3Fa@-n7fgLaHFCecP?8WD1?42GeJD-mBHC}=-$mnYTp;}Z{d_oXEzWv$=WwL{u3Lpav7m*o{4>N2DO&me4qwOX-@7DT!aA{<pqY8>;9=mHAIeN20+=Pgl+Xx1S&dRdMmTkmdUUHhavAxn_!Awt_g?swtL*5U46ZNc&yVdgyQvyYRE56O0mLU!xh)CMsAzrS7oP_(O{sfbvQT!$uUE2nDo<4zh4Iig@r~2RN9#MZ9-W7nt72liyA7KaS}~y{YS4tBV<Hk~_DZrZZuiy8nj(lIxg>d{=YVFWs4_DgCy+)M3J1$#pH%9TB$QQ88&&^^Qs)!9C+wFXK0q5XX9<Ub6<KWq3SK}KhV{8z)||Ld-hGf>E!ucGCN4T!h(!(1I0WOmuFr%T)UHNtR<SO7z0N_+an;eHeW>>8X}tH@fGUH0siB>s040HO$GFh9tm_htbWl3E@`!SQ`0^YhRXv9|0C1Co1A^a)8#tk!gqsb8@peC%MM<WPvqIsIU~J}(tcxHl!9lZSAxKZRC6T5bXhj1vu^}zA{Pci;<<k?=j|P^i9knnn*cqyvtWG|BKgjuykelNig)u%AtI6TG{*%rxU;jGv<yM!`<a@<yy2QZ(goVEehlrowVnJ9q5Pq@Sn`4yM>q%D}U*o&Ki}IP3_vcc+&pHbRVsY_*&d*1EV!8U>lZ*I4cAi9&Vmw1W4RfPnrVbOcgU3jRiEeEayClX}oo3~|1C%a0j97rWY~^kza+OoLPI@_^u&7j8hi?P~b1(oD79tRc<KcKX9?r5Dk^2Gkzy=bNo(Px4%>e@`F2(T-WEil(00S^EFc@eE0LtX|XR<uC5>v8%p_0mJC#R$lwFnQ_Wixy+I2=o7GYE#m*s(f3DVnNTs(7JJenY{FP4@>#&7n?b>6eLX+Bz`C0_XTSn{nC6#EIlF>WBP&;Oj<{K}KmaI(pdJjMuDg(b<VUC4nzd^Tj7{={2aJiF=xmi%a@EgvH**Kjl+VvB5XU6E{*_ypKqzh{aYZ$O=t^PA!5;49FkhgL`!jQ(Y+CDzR7x6__2wj-&0ClpS3{mS?J*{Wbhk)R0?+_lWs`b4eqiMtP4jQTK)sMa{a^y|Yv%hsFp@pR_kL&yc@%><2=nVo@q_xT-Adpm7&!!qYw0-6FZso2#MP2k{~$zM;bx(o*C}c)FN~u6&psC~u_1uNk;6gK$TEV{Hp{U|!me3HTkYU6S(woE&O~1)9<BfV$bL>8x?8b$FCdO04rmFGQ@6a*?E6TvErgB|2Eo$&aq5iW<dUz``<sFJ(D^NE20>aSh=BefYxECMBO`5@D|6?lxxin@}|a)$ltjw+u-Vm2q7y3(wY)F*TOWbg;d+V7iEg8lh@XA>^%{M1*thn<EN^08t^2&IYp+P3!7~>ABaN><UeEHWFI4bW)7_21TYV?*Bu>#sv39iNge_XQy#M_2&SP-h+$+6YL)p&*2#s%1|46HB8s>N`9Nnv2h~0og{CuI;RK8?Y<Gc|2VAZGE|Ts!-c0L?NFi~hov~?<RH~g5;vjnNB^>stj@qxQhWGXA??SRlU$Ws>1t*dBs_vMp+^0=UMFHy(5IZ_&UC@KIuyD|mVYw<-s+vgGJKlQ^j@y5V%wtzfQqZgj0GC<^I{y%P~$}vaT;I#p%YAm4-k5iTdqcxg3o9HnS%l!pxgb)(fx|pTDUsF0Q)O+8HFzn>UbmX1Z$N2SW1>JBY<Ip!LpF_zpY$GwdEV<iCWXO%&2tKs<kU1n)#S66$e<lO93o`MZHBTHkvZ)Y4q0FEl4AcuWB1`&wQei*2E8w0`LAISC&&fue$(MM!su91;hG@W(QHpzS!sQi}7=~jyr3oMr|=NoADFQEo%f~Mv_5vSqYq66a)fd6RF1^t`ae?<t$8>lm@&)Iw-5!6EI0m)54{^#HemIO@|u7x5e4=-rzuPo=qeDF*Hy!II0u|@a+Xqw9%CEpBj>bYKW-;tHo%f4MiT1lAT7FKLoHJMM!>B;FW!Q{@Eg&30?JRa;ju|P<1*3tTke7;tHhdECp{S$-Ef1k4~>#nki*c*<`D4%R*RusdA%zv!uC4V?6Y8(mE4~`bRuQK2$gyK<CrdL$}k?niS+IvJlgX*xEyHmBM{)HAU0c6EcZ68tBF<3`M52I8&@(y)>Tr6Bz7Czb^i$Z)>WzDK1UQSBWHb1!}z!#v&H@-EVwxPPC2aq2iIlZmWq+JRA9S<ND_=y>Ie%1WD#EY%amjdn2?aN{XGd9)>V4vKY#fXyU^swy_to%a|lC)+rd92P8S;<6)f}Df%HK#*l_`=UH55CDyX73sVsb#6t513{A+thH-qj3e!{@ZW9TD0>8UQCwbp};)o*24`F>5Ur?5qJTpj_Ed=ezcN`unHB$7lMl_`eWG8aggi2~iMQ9F5nfeVc4uSiPVgF?|)_~AVQ7jyGl-qE@!r)zvS~m8y0ZB^G(STJ_tw$~nBiINl+?r3__0|$G5Z;b$1(kMD&PzGvh{E~p->yZYJ)`s<9kUL%A$z}_iDal0FT&0}S7zV`!N$gre_*tLiBNZiel^y(v&l6!%V2O7p<udOjiW{T(89YAZ%KVFZqsOfZMeq})=A#`5wppUb&xpkcTI(hXDl(yXpNc>8|DZFeQ>Aasva&4T*|ANwKd=HkZL3t7lqR5wX={n7)U938$Vq!yzt$LBQf_okkczttdVCBUG3voJB6XLbL~NhJXWi(46hrt-$l3(`oAdoAM>Rh<Nk)GFCJ}}qNXH*!eFT<Stx*?$za{TVDm#!j>hjy+1Tyuprn*J>pr5WgYVBlnK(Kh?{P?ayF9eiQVsIyT=+>tOr-u_v0QT82(Ln1m~TL1-Hm0*6qrv`#QwyDhtupo)>n94xO-WX9tgvccrqTT*&k}jz#p`|R_1H^^^d;nRla?m1<KS8;+`*;>sV>XjRu`gA;g7JDwD?N!p#$Rgs>3EQ0Fo+fz+iXAU=ymSpo&qRZg%Fh>3Dk^PT~W?p_3htv8KVwwkjj!-tgu;kD<#N!Bh$OZOG7VP_beSV_+-HtYbqp!qyi>$V*)zgkCDQ?K3uLP1w+D89?s6EsX28hLE40TM|o?n<PDKQGizUx&T*Wf+bdON$(fwf!F$XuyJjOP;cm=<9UYprLuFw{f3T8zxf-Cq_^2_L)jnc}}xb{3xY$6N)<J{;nnC&Q3KwMkjlUWLoiaj0B;My@30|)(HbW&xPZsdmupW4`jkUE;OM{qZP{moQ}CXxiHRFg{Wg}=nl!K)^AQEt35E;+nd44q5!|OXHUSGjjevRc43Y`&1@Ar9qlncR^mVJQm%-qbyT^6(u?DL>lIs7K?Iycv=gd_jap=H*JDS1q)WR0##Auf&3UjQB3E`xvdv2cU|xWm?u?~-ado)Tx3wL$+&3zR4|%phkk|n{6p1olir5*vv0I5)U^TJG^!a~LQ#}Arvw^SuSldnp8MzjHf9uVID3gI@LXtY&mZT3PXvEY_mYpv{5yQEQ<b<8VC|M`9>6qx?UOJc$l{qutxE)kSnq&jmCUxT$X;Rl~EV_&f-w3|_WU+q~lop)i48~74`Q&fn%*~FlVGoC|LJ&Yo<P^1+0sJz&+)J$e%t)p`xn^MBObfU>x=x4b3O6!KS;wJk=$4ImRvCbG4ceq?Tvg-{U%GzYAgs!33*zff1?M*=u*j?+rG+WE?_l#PWdDOH$QgZ~L&)Tml=}IX4;2=nr>52^&Ta5^D`k*XuiN(*(d;(UKIaWl<j2yQ%+$}|xiG_SqGEK1k8eQ#(+N;6`L~D8B;~}ShP7@g;1GD%e>J&kN)Hbk(QGJ<9AOn~GKyG0u4g=0pHLX2Q>(xH7SFurm8*sPAXT{?N84@=GNT#l_~dstRg`UMcSH!xDAQ=*;6Dj^h?5#76|1+y0vj`U=n#AwcOUCAvXS8uHLoMo?g5MRdn1$r3WZeJx12{2W|zhF^9o_*_|gG)77@cU7gYpMH>pF`OEy1o=;01TO?wE&AB5eQlyN9%+5N|+U<A_#{DiI%-mP-=O{#~*LyPSnWeqyY$T}3y=$Z6959r7_99)eVI?cdXE(hT1OSW6*2VPa50!jE*4zrwJ606mlCVKy0;8Y5xs<Z@;MnIn6kJKxO>t|yH|GcJ9URjE%wvLzJFG(t5#+~40#|BxnADF~h_vmzxaKxA^`~`bDqI8{q=~d<3ztxIUn3EK%b{6L78y!+Uq#*yNX2MFWs-sLJ$c+w9uC6vPH?FQrS4jkj`f4r&Y%h}%QG*cD{?8EGde$GC2g;*$8#||Oj^~&vs2sR6NGF>&W8QrSb7O$OM~f`cH@^`?xn2){^6G8j)z&$!bWHEzd;^7<|Di|5Zl$X9kWLk@OPHz`)r=#R2T;v;(LPYw3a4lqhd6%8R9iV$E=Ug1<v;i$<Zq|u6*n<;DBHjju|CPjqo_Xw(l<4kS*{UJEn{deQ-hGn5?XL*b|magm$#H*i@FeNifFht+A^6AV)Tgqo4r5ihkWQPv$jh#0x#;{6j!`zHcnXGcUR{fIw8X+EGVw^4?jsJY*oh<ApAXCX$M^{&6sl?jm8c~0}_udHR2>qb;rlnT_Dfdal1piPv)IaXqf|)O9S6QYtd(M4KjA~W61k)cC4xFNIY!H?796iX|Xb>ifnCg94G>D=95XmLR=OaNMF1OP022Xke%q23M*TqO-9$R@)kWVoYC?ijMwil>~~`N;ux#f-5|W04uB!&#0p~uWby$oGN7%$)WiiR?Clc<fJaQLxN<nl*8T+65l}rPM6yu7n)!9xT{5p<h+>iT3F;)GaXA0FhwpOq!xouV-etSpzst>c$>c~#MXt}%Ck{0zgRb~dEr33{|2>X7RCrP2cN0ncQr4@d4AU&R&&73;yl~%NO2VHb2<WzOXXc_gXJwgs9)?l|uq{{{plSjDrJ>`{xCW_HIcnss`z-RSGms$$dVp@l7mKSFi|#rvwUh92c)Bc@<Amf;1{j|%cm>tV_!Vh<o~*V-8qDD$YbzN9?+wu<#OCXMA*WJ9?uG_6xe)A87QAUs<hsjX_5*|F#beAR*rvXqA^Narj2J#B`^76jfB#Tz*n~gfI7i<^Afs7csU>LCy;o{YV@OAc6G6lGvpQl*3YrKmd_2xsPc9Wz2?Q>Fm$Um)T^<lEg8rVx)QSuYAL||}7)ZGkCtg8M*U}1h$R%126zpt#ozW50t)lW^S+uT>Go1mOr^cYrbE*}99{&9X|C>$<m{I90Yf>W*Z2_)M+!wN=F$75{Jllt-AE@?E2nE0yrsCRRM@U52g@8UYU(uC}t(H{KeuD>_s(_pA7@`@0L0i%ZKYkUT`|b3+IJrljV9tQ{f9sH~sCA7y<!Nv17Vq3Kg4%v~yG|Apz^>l4%<+Y$Y|Oil{Zb=v1@EE|2Eo;0bsP(Hb_5dFCxd#@Jo1ESB@;+?o}W=I>US?F?jTnfOTH5f#ZX`DCa7caQWIceDF_t>r16c;k^O8Urm7IQlX-M6$Nn}w{?(;iD|>a!*npVyvp9`mO-<UP!+dC3WvoZaqGnz93nPI?nCO0!$@GxYvw2xb6=1(iwYYj)ZVxTPB$i8e*Vmzx+hy&vdg&uC-j4&oo}v5Nad}zhSI<xi=s^2Oj>}s`Xbn(QBDn{KHynqz(`fPW!?+ed;MG`TVb-T4@D50FDw5`gHi3~h;EBo9zEBf)-l^w*`H@sGuk~KA0sUxt<O5kx_vN@BzgsrJ*(WU`P0phT0`1Uc%mWI7)eirnx8Rd)5<W!d<EhDDFRc!9pZH2n77~{*aw@JuFQL|(Wc*qY@nAMcHZ~Z|A7DMF*0F+YOyQdGyY&gaAd?TLB`|^pu?X<~Ry&-gM`d<Bu`F5qNrmj2!$&2v4HR%I&O`uS3rEeMyzoT&Jv}pInNThBIx`PDUSn39Jgd<QHPH#iz(A~O8;FqNvIyEs5OZ(4g{DRkZgF^CDaWUQ+UeLmH$SlZoGJ$V`6ERCLR{N`d9Y=iUpavLwdGvzhvdzu$hFp<iY1B?u4|TL8yU^!|FEOVSvUO#=rKM&m$}NPb>(w8D!%*1|6AI>TOkC+A2Dak1|2m*zJEC$UF|8`A_(?j0B-1zfrY%VtK(<N7a^E&5>Cr**IUZ1Qf|;K+m^1NXyqWY#6lpHMvGpXo3(EM#(!3FhJOebx+VVOJ>0}<uEB0e0B$2$3K!^iKU|Q;YZOL;gRz4iFIYf&*K5L{rK}2^*5rSK{$za81lYX2yA9+r4@8jHWD@uAesEqdK|2WsFcAa=n&(M~)UeCuvF!B-%wYzE4-dKl-0unKLI{!q2a`t=3Jjea8t+7_l*i@*FUBv|;)5Dbi62{Iyxpr5YC5?kq*2fAamy>`$VkV7Vcc?EsICQScT$P_l@T%zz*L+LCsvz7gzj%4jcGb7dvbjsTv(Z?P;0S6E2t0`H=oaXBhljQwh;f9-K-Ly&>HCuCoMS^1@jk#*%oSE__Y3@qizX;RHX!?-MizcKKK3i6+kxe01MB_Rv)S?Is4=YZwe!AC|P@Zc4m7felzd(`IEdv*omiiie~xNs`QGr+dvl_!;3^771RWa;1Q2ZWfSEHBb0B|Q(T9FPD&_`dX`demIIJPNv7YCytHBI5`l;qwd~@lu^{=&P^`dvC<)YQ>Kl5Tk|lR-Nahoq0YN(<UY91Bxs^rT6baQMJxn*(;LBZDr9$a&TjpV~{&5YMxjBq3F{a-7Fl5V6WQt?%n)97;BRy(Z)WSzxX?^fc%Ki?pYhdWG1BMsmXGv9GW^h;Pge;AN1XBas;tT<B6v*4b;cIgB(Rft|d>R$xz}2;&an&9T2LirB2tZV*MS?yqQ?Q`<iUdMfrU`5x<h{cAaj;)#jO6NM1QJ8+0I8wqDo1#QR_l384HMEOai@ltj7GGwFjW&1jsPYlqZs74+?-tN+(jvD-VJB)EVSl9<8>#dCKa_`oIyM3nE=dV9Gbk8idWH3{}9AAcBgkc4-0QJf^7wNgXE2fO+AqP=YlAr9BTHO-Oe}QoU)_$6&B*eiqJElt~cmhtHxcv%a4^-W_a?fZ%%oksAlE}GX$phX<nh5bJRMLQ&4qyU2g)`p+l1(L;mb<H*5%76%OQu7<v^5Mv10Bdc9FD*0@CB54pPD=Hv!sVBW*bRRcl=zbQZMHDos1bJI;L0FEqO5GVI+%%cXld9c?f7`kC!|1b++OuJ!3b1aacK=6{pr_0kM%Gb?Ruq8-aLjQr_r{Lkb4kmGCkGHv5NHOklk|j*T%m|>oxw#>PI{C>u{3S#YAPJvkNP+e(<J07Cp6l%drk3USeNZWfhQh^subLBt_iVcO!fMf*rHzWuKZ}EY#k8fFV5tL>G4;yusnl7vI{vKRtrEx*z&p|0XWTO=y(5#y)j5RV<)tP3(<{XU<GxcVzQd?ip29kgB>Ei^Kqy#Fo;W6+kd3G9$jtbK(?P~N$>|-U{jh)sVn33r(IRgh&SRAYI~rE`?j8~2(51EPHbvag@%5Ga0eRrz9SqRzMsz5Gq;$^=#SbufS*90I0y431p+JG_FDVIauCgK$;cwNeU1u#|fT)5~g^h~MOh$DcWy=m0;~uEKg>c@;PNWP$;e|6q68*&bvQMyU9#PJa;lfo9sz#-vc6vSDLxm#X#p*>^d<x-mTU2_-?fmasXq<VVAO`)4I*iPzm#z$U@w$**j6oZ7-Ju-51bsb`xZd2lpIr5t!j&{ipNwlCf<i#$tZQ(oU_=heD#BtC_Hc|*7nJ{x!UBL6-mA{W2=1GrqC+?rk+O-g5BAllZ-}MN#JkOO$AL?nr$9d6n!1-(8lF2-9#aHVSlfWM^OJG&@}#z&u`HfGCdC^&f3g78Nf{}^TqUd$NwSjw$~|r$aTEzeK(w1nqLJEc?p>`v4C<o`dK0)pvo+CXLKXxv&y6dFLc>3!tb9C1@RBJ|Z=6iw5oewuNnNvVmHdzqGAy@372^fRpRD2wO7=l9hTmh;&F<0C@Wq)o!CNb;uxpHj2o4nW*9{H#3eC^%KpB_j1J!$y;#)21{-u7JvU{B>Lw;)30o}!Sm)jlQ^pm@>+-jlcHG}V)aKfFvX>w{prA)PfTrdyN94Yr7XvvFuBKW1sEFP$ATEMaGjNrVtdaf}!2;DYs)dirU5wYo`gJk8&u5t*jm4`@ULL^C?+$n1WROQkwxP>a2W@R!36xg_qR}M$!eS@3HZ#IY4V4o**;PC`rc_p~+)X={#1UjqN&P^j)TVA*@m{BH)r$+jmycDP}Wmooo+d0|5bG9+yVX8Yh6ol2rCrk$TCF;B7pgSSP73xY)dowBiJa6^HNYtjBbt$tZLsy7Ur=NY<05<8;Ezw=R9Bj4F$>>RlmEY1{TCa@}R7YsyG_l)S%dsAP5$~h<J?kf*?C6?@+hTCo4Ok=(7<Mu56QYqP;o_Ft2(((~I?7Gpt_zcT5wsxGda+gEod-Uely1EWz?9Fj&DK2Q{@vn|8qK#~{=jGsv@IV0^Y12!ALz~qxh&;(gd(1HPlu`4B18C`X%gXCm<y<})<@xPBdV~>lf|*xWo6zJY&c?*=c_YBuiz#1;R<20{_~B)+Q@c7JLN!JpJO-+L8IqB6YNG)FSy&N;omKnm#TY&J13Uj4_I!P%7M8e{tby}yDA6X7FhG#h<pEVMr2c3H7V0X*o1!d${wb~Rxu?8sz{v*_v;IZK5$y3Qy;f?Xk#EcSbfO<<{cMzq8iM*t*m;&$ZLDs_^PD=z!uf@)JR{J;x|a)aad9$l)S%9(qmaQI1jPeMFbp%DY>oO?_vMA)AXEAj8>l#wJ1(fN3hc&RufcFCFKFaHVm6~{hJW|oU_-R7V~&Q3+g#|ZXaWvgC==w_(F)dKZ3k7zCcGHZZCkkIRNeOwMEy2Nno0Oc3abNK?keV83$@-%R57L6tiOfTL>u+)6eD}fw5EKfrkXpC%ep)V|MHR*Xs<-3-DXE%4JFv5&D41O@49NXvo&_K++zn{7Ab5T_t$NVd%76|6-xZ(4hl3ve<~)7JYf;gp=2b-^onvW6{@EpZV0Hg~}?;4rBG<+cZ%Z+sq*nzi=Z)J)}u+fz3;ZPnsoEn6DPdMh79o0W}+sX<_)yQ~%(k>hWcnD56||hx0fxr=s17p$&}HNI8+#c84&N)urepCukv|HHn1X>(OTr-x(Hub}TK}&v6xisIL02L?<m?(l@ylRM;L$Q+})~yo&D7+2-c5ABK}n*LaG&<Go_Ib(xxkWK%SnggB5ez~WgtcAB>Q{mR#&&W5~ztux^TwietthPYA{?%miL0NY(K4P<|0tc>uy$6CzxCGM53Olmo?d~DkPBeJR$(%y<46BS0($rZqtY?MgXIzp`HPH$4Tv07!DxZI{dDn`RT`)%8A*~|^ln&JfJfq=m}x(h#4*)QpmYd1E;hTeS+Te`<zMq%d#>M07PJ^$yZHuQ*-hHuqw^8CFQTEfn*Rk{Ta4JcvWmy`>xH^cuEfIT-0Wuetp8G`Oj?__%d?uZ9av+OjU++jqpdr}@Lbe{I3_E8Mqufw)Uu}S#*&QZ4s^9EpKtF>g3kubn+v9DVug@-`V;m2d_s~k7)wk>>HP793j9cyZd73b2vVQeper7*;hW2p|y`hoNzEUC}`KnvH6^Fp%{m$W1rn#|s3|Ib02))03l>Yt~*>IDA6>RB#dkwMmU0Zg(Bg`pJr3ou*TaN;qcr!Bc1!Dz*mxH6pfbkQ&@(3e)nMp$lL4r6jgJ3Hy^my!mP9meaCVrZF{(0gU=sSb!1ajbKfd(e(G932KQA6O|1ZEfCI+VLogQK%(KM}g~7k)DDoB@acWdwD!cGiW;(S_M;nT5TNHew&#9KN_D|5ZZZiD=PPmj0A+D#peZKYnX4pi-Ys(X~}3xDWdHg7-3l2iwFaVKrrwY7q(3RWJbBqk6?g_CbC{`hs3C7R6HrAWj6j-OEbi;y=2Q0Jc}hMYn6;7{v4Ei8yrm$nJ7$em{~(2XQMsA{YpI&?y$GXb4HR?x`1e*D=U|kUf;NKP_VbF5oBWiUNT8+ep+tk`6`DON4~p%Lh!IN8+*Lu0(Cyx<+IvDEI{gxR+L;!VvRt#%07Fr?lM8A3x3DRdxe-!I{0p<u?wp3PD=<Rmt$6!zQaM%$-`}{m@<Oq+%JwGsf&&ORM)b{2I+nL@bp=80*@2C1n`pH)Z74-U@1lI*hxfa0Hv+ajx*?NFGpL44$3xjkEXzmCU!w!t96-YQBi9qzNk>8Q%yG`@+0{+Q=A(R3b45GZIE7=DQHPT48M+Z%xH13;2P@tN!Mqb|F)*|(Ea3@7Ru2?H?5&Fzd8G6Jcp7f427uD+dZ2SYc|Otq_JKgP81WwNVa7Lvxo68KQO4t2*I>Lyf<!$#*CaIzGKbQ7StR4aY{<E6n8f$HNr3(rRszIDja?sCo*QhDQ)4D6f!1*o!*!)P7$cDp6=LT_q0K_-er}dfpESUa5_JTp-78J!SRXiFW2`Ch*A**_w`tg95zdAaE^;Xw;fgKDLn+Q%wYv!W`~N`BAn!lh4}phf0K&ZI14G+^h3h2Bk86t16Ba!;zS-8s9^$V{Z{20ap<*m=QZye+Q#L1y!X3LiD4xIWAz5<Z1sv?s9OQuv;5Vrami&|L5APVo{Q}Ix&jh!c!MT<j(>7jb>HN9r*G7t5F}wgMfi1KS@Si6k;Z;M5cG%)GMSZrSpVV-Qx?6{+MSJcxXNb>n;<BO8-74_6kA!l7H3HK>&loK7jM$io?}`V$%Yw-A@AX?l*WrUwv1o+4O^@&6L;GJJTlu75*n+kP9u53hyhudnaeY&XA^FU0_(=H5ibON`Kq9kn@X@QK>%KQ!ASmX*{StKlL%9Y1`h#=hm4R|OTX0LKfSEJ6YAK*4*j>n5#m%wE--El$7synb&Y44#7^lts7?uy8I4FvMrx$Ql$e&*R}Uo1eAu*z1{A8rJ2T5RB&Pej^s`C`$U~|Y7~`t5!XeioGH`_ADx|>V_pVD9^k@c*1>07;+$aYR15@S!R|}SN6xb+m;}4c=D3LgrFRo*TVa^iR;DzHyc|l1(5t(hF?;k8}{AXfy#hb=+=M%UkJ&kWRhWShaUGs}?$Z8$5{;|svc7NTnA>)HXleEzOgER}3VxM!!F|{>lQBpCYAmVQ+Yr4qAKC9y(07nB8Y{JFSSQ(F6c78t$3^oqwk%#>8g9FS$4z&g#0>A;#=}Te#m#umObVJ%NgnWq8xgF)H^<Q0;ZJ>sEDoBphilV7M*v^C)Hh%cJ_c+;|HERy0cjhCR?ww=R?|k?HR38E5B=(rkmh?*mjq6X`>9P@M=taVo93n4{o&c1Nq)>ovhT%26CpdL!X@fY*>t9FGYgY2+j3>}1w-eA;C|n6s{z4xPY+A*Y2SLXY;OM<N4#P#i<d;|H0LR67=rg&<COaEPe^y92{$4glXdiNtJvg~HL%3uRA?PUv<Fg?JJOr`Qt*ux07SKTerWQg+cM^6t$%~LHQ&kJJz=vA8PMv9rp6ixj=nh%{rz6KflaO=9Im*3!ULg6Mi>CsDR5cu7jvq!t>O1PNvQ^Zfr8e573JnO)wRY$kkzC#sEGfkG;>h8Dm!0aLSQY~7$mMse!TVDOX%(puZkhq}Z@E3i)zh2x1FhGpY);2>Ic4J8ySRZ)Nlr<tW=rd2RQm2SI(tY-3sC%@bm{Ts%uiybME$CS94Zfg=lPPLUmq9uJ~7DEiO^s-GHow}Lkqp*((0?bkFiLc!xeguOxI&L5LRGhXEFP8<AjK^&?}rT(A+P3By`fI6_tz7*ocf8lc}=uyhh9ik9k#I$3Ny5hp)I*MHdmuaR~^l9(9Rg2!<bkVO~djfuzw-GOmTKJwOs0l^n!y@=wODGoOCW%6TZVHxIkTl4nIV))NB!AGO9)+LZ!{Vib$K?n-rS*5RScz%G^7y^k%m;Rb~EAE0Nc=YEz2QiOMk>Qgicul@$5rw#}Yh2x71K42fmF;dG<$k#b00`ph+EYViJHN*F4rPNdK=;~aIJ=tv!@{wqX5JSXIAY92~M)UL1G&hl}iD8vIR)|Qo4j<v4Q&>ylU_r+KHV!(T{zFG8Xp`!w*CZ!Ig`)9(R@ZuZ*%85^i2jNp$OO4fX(<SbN9~@d+Nm@Z8+u}DD=(kBr4<1@ZNzYkjUhDbC)#3PRqqKyyVM&DP$FhAK+ecqpx9W28DmFXbdLj*Am>RF^48*WEou<L#2oZfJFu4z2qK65cAct%$6HYqG*2c8j7#`mk(14aTD*bg-OWW}_q|x7CP7P^2}fx<bX{OGzAmHcBN?O15mP9UgJ>IgbbAYd6B-2(ikIGX@QPUmMn~z6R2AkW>S`PK0lf~8vSM(<s%FT5DH|>(DJ69c8~(g)eGhDN#nJ_hEq4dOcEGD(X3;<hzNee*&_k{`1&_y&&cr<@!9k1|W9AeqPDpD+P}vpx3y==uTZc?Q@DsSJAx*gh{a1G?mB=##7J~-=F(LH)zx?TCbuU}CUmt_Faf&O0@=bz{-2N#LijpT)E?R=p*HsGp6ORzG!d>+2{*#k8Yx2h<6<xL;8!a@lIk(fyNyybP1ENM+tH<3|0CVWA2uNJN&hUY~Osp6yTXZh|7xk_c&0M%jG)Nid05OZ4>(~AKA0|R(lLFM|Qe>Jo4zxji;bu1isc)N+1oU{^RdAr*qTLA%*b~vE$|5=RVzeZs#&>*sjABM;cTWx8)_apQK{yp#F|c6OM%XsAuzg-p<=^QO(i4tlMGIyg{an9q=y$=wdljfXSeUCjRNMWJB9K~fs|@$()!Q4O-igV`hJCnVz=q_ZUjoj(!e9eR(Y8TbyM%V>hF|JeFe|=rRyQ6+67mlIGM-Ad&rCp4=H^9iC2uW}zM<zObD#lVseBr~&yF?ylc&W1*@@{m-K$A9d}Ern-Z#be?r!601oUl>h)h%70Qf``+Y_)G96@ve(qiA&e_^-oIxuUQcp3q+TP_6>yn9L<GNbPf?nQetjg&@)zhymx=Ao$U8%H6T2t}(%;DJl6c*tnXc(eHfK)|z|hk}iDc$9Tr&_}8`*mxCY8hOr?cQS>ydfE#pA$?AMenFr@l;;EQAJV!Md_ifrfSsGV3mAw07`}iHaS{hGw9bws7T_G5l8vV)b%9o)0$gdO?szVVsmDgh4}lkkIs9i6atV2?-WXd}ABF;{mL^CIOAq3M+`?7%0n2FQSzFHp&H~RQpjy{lbmVfI#U9kmeY&DB>LIu40fp}teheuz+k1;p-Ufbz<g;r@;QpThdgP0CrM4^KK-~Lqu~;mjj1hZ}ii&h)=c(UWD3u(c%Y18!9m;0+GmZ55nOzlCkNd78c4LER;T|6K#Hv_1f_&a{>UYVDxj$t-Z4HHqfY97Snq^2ih9pLp*-iH%M%@RO0h=#g>RlE+bZ8M-a-$Kt0Q2&2=eQWk|LsQWK2{}3C%J@}Xnli*1t6qxj1``$%Y!HF^dKHtUShW9X-`8f$dMoq+6SV!zN|1!fEb!8B;(*nw_?-ouzqEfsLROcvE{ZP<+DSq><}@azC8pHXC_qQO$?8PR^Trh!WP&(9j?WGv8XDi%Dtv7ktNqW6xu~X$_x%<t?^<(snaO%c-D2-q;DeB0b3KdtBXW>jWRZ~tB2T=$Ss$~ZBb|z!Vnu3MdS$Gxa@=(6-|SweB{$*K<H;QrlvE?Qbm6k+>IgL@JF_CA)2FwF`;EaKb06yS`~NgbPgM8VsnwaA{IW4j<Es*YsLx=IO563zxoq^P{kDs#|5ACGO>Gt%urfWsBk@RaQC}y@ouX3^?-Ti#u#8(H1e&iysZqL?9m48V;NEdT6O2yB-&QpoAZqoEM+U!68ri;z@m=|dX%H!hIJQh$YVVJ-Im!1GqcR_0jHhlDhK#Y6bQ#qC1on7j6R0yGgldV`t7nngO(qikZwewUF-$QSZ1gM#1hL2Zq3B#=3E*viDzbMV>FPkNf<LoJDO1?AewU5*w|tpnBmKWujK~lDm9AIdUH0%^2wWN_W}qYNQ0?qCmEs{jD|h`VEQe6k}&C0JOB2M#$Ap+^coSK%t>LMY3k0%VBS({hUZEd|Hz7+GiD4WVqc<p|D{$5eFTedWYTTS0xJa0H0oBBDCvGKV;=)4GXgFojI$0+@7P15S=@Jdf3(K^Nm}&~qXY}SY3<q4lIMUx2aH1h)q=hz5TX#eM9Tbju;XDEh~u^S?m?&6JDDVa8$rP@Vknil`PXaM+cJBjE=|4m2u_6ezlV?k?N`(ah!{h?iD+VQHqM;ka-jKKp^5x~O>%S2ae_}7TpdCF{zyh$R8hvm%H%OPIdwPK9nuYVU`$B1mM^VwhL3@-aETeB#7e;n^t!w-_)Y@@OhHYXdw<k{rch8OGz^gl9OXivG%>TLh;6tuQKCNS67DqPqpXPj=9oGJh^Z*@1V*HwsJ%r?nq-MlAcUSQ1$|Owg>w=>-XrRbKDB~_<<I_Sx=rlrS4FcVu<~e1an|0yBnUn+20Q@eFRG9Tk^mB*Y@NfqhTg0OZcSfY1p+hjLuBbc9FO1uSJ`-HdzgF(Glm+sFWFs3qU(u#6veeyvqMR|?SK|uU2gO90Ls9zxijCkF?}~@Q+KD8uD7)BFCU_Ar_W`-;UY@-<{@R|@j4t?=vB*MhFTCUDO0~6-ca7w&EpVdTS*UTwOs4Jg2#P4sFC3DQV*G5n`rs#EWG(9HWe8)YNJ6yH=?>-P1a>A(WNsg-#i4AH!4KzY<<2OE@g7sz_5%fza=MWOi8(hl1F1PDqAJ`_V{WX-x_bONV0;PVi4jXd(2QbcV2X<FrlQ8GFTky%271ln0jUotSq^!g*r~Jx9M1~U)p;iWd@AF%vjj&2P`ZKHcRQfDvI*atd<l{7>kPPBBEkO&X@f0{}nbX-I!b$D!}Go%Voo@6VF-Wq#;e;67j5gn}&y^4<wq_`P!6@DAI7EI9jFXG!7w$xX$bskVyW~be_rQQ#w22CXy({NVX;tkHBb5o>Ap{P;=Wz{pswmHa<(iiZ@|{!|nRACKg-*L#jPIl%!}NO+j}88GB{u3>xE|;k)DC<+{krb6CKF-xKv#Pgv+~4#(G8|FYm$BWN7ZTrewU8Sx+)9%dP_Q-~vtaGriAfTSYC89HyIMYJBD7)yIfBlByr=!`=(Y-7d=`?V)83!H6-JQix_j+mu<_9|*V45OXPnc+%y08_IThKNQ;=hw)TQ8e(;$++NKlCw+gt($)9ast5zgIk3tBh|A@$ngi1BjI~awi@Kb@aBkfYruqFMU5XceBr5K^@<FOaV<2>yaIL@aW*7@{J8GskuEbv(q{0QmRe&r`onid%U4O{?URRyDg)sui^XD6ASWC)4;Hk);GHaO<7~rU4%LZalu|&v(~=f}oiyZ-#GO*2$da1<`*(T^v!}K#eQK*W`Iy-JqZH35Lne{%jl5(*b!a0b$q*6zb^RfvD0ex0dKir9By%}Ho(?c0QZ_nuylq~xLSEX*nv6UU9&{ISN_}p0)q;=dcaxOdbnE*PNo^hJ!k#Jd(xodHbh&~c5wNsG+vbEG7?EMTclTgf#$#@ht#g}GfOwcp=PZmt@<1oJMu7otN4$V9<ZSiU-;9&ZRV5FFE%FaxK!4-m8ql+9z)2-x*DA`t+9A2q5X4hW$zwUx$}Csq&uAZ|589E*kBEoBUoT(S;_B_Qz7UN=cc3L4O(6acuq_N0BmB~(kS(C;EeX~q<2FekwUWt`$JPZ7r^oWZR&Q^t+k)&iqfQ}|=YAM}E#{|@9-Pf338$1m5SK5bkLHrPgyTX#kZ^E8(LdyvH#Mx^cqU_#M46dXE*h9`4WVNbYfm3yiPzi<asxu^6dQHLTF~ji6m6So-y1K{sA%b5-Yu?&@s9SdJfwQm3i<?brzM%4rjiIC$nD<SEGlGq+_}TdpogObqSNH;&@$W9;_Lias^h?!2c(iPj9ZAxma%*zYm*|~g|%HEFV*?Nsc)K=-GUkRG@Xf(Z!d(Houy3B-{t9s8#i|uO;^5VPYfj>2f?0*-(IQV4}mF&a@#LJ9SLjEv*1NWG9z1M7TJQj8R?KX*}ZuH$97B(WT4g??}^ANG47q(X}i{>)W>(-Af~`dSenbEuab7?qJSyAvD_MbyCy~d1u{|{g@Nh96E<uWqUJ~!s>Wp6RPNVva;;oEQ}0BlIf3)EMoOT<QULwk@uT3-2_EJre3|*Kv&z#96F!oAAQ26F<sZ8*<MC*mCJBWJQNDVJ3kb|*9jr+gPy$p@9qmIpv^lRyUuycRgPLRAj`l#WIIU}xVwkke=-opM8G0Lsi&e@C9v_Vbh%IBqB2aQK9HbtUrF@O~Pkai0{Z@cr4*k-})%AKoY)oEMhPt=SNQtcagO@Q3bcO6wJ8X^aEoygkh?KfQBD#?n!2==lPFthaC&nFg<xp{u0`vADk=wk}Wa4B<c7#3h={F_1R&~q$DH9xh>o!3_E<?&<OA4A|TvH^X)^16*^>KkA6&{i|ylH!djl@wY2(S^32mQDzpg>evDL@;ep!^4R92DsFxP!rjk`4&G?5Nz;KJ@^safrk(8AmJ>mO$nnt+QT;FlxiA<uyOI9^08O=^LAXyPXOpGi?~_FTCc>jXD4kz%G)I@t+Ttpxx@^diRm|BP(RbECSQlEDE1cqy@|tB-)-eoAg|K?}AwrAfImG|MKtEAr(g$LEWS9y(T4q##Uw8U*C6=uC8m11;pc-UhHch#>jytPt!4D=u-az9SiO9#Gr%TE?iz9X^>Q}U>pW5%C!0I8$}_1_+DLrfM^z8kuTVDn#%#uox>c=K!6Bu>N6B_=jw>O+51+zh8kQx412ukLz|x}fI);fY@6hp7G@KL`O-qe1#`SVmxhz1gsRiC*y{^0kDq*J%cSA+7tSQn&(+t%dNC2msZ>uI#|fp+NQnR}rWbIRjV@ziW#RwX+mf8DL1G(hw3&492+!%{7ec^y9g4mzge+=|7fd<3A$~C!<7RxLDbKEfp8_&eg$r(3^+nTJ7Lf{hL6EINeJLT4LDBIKO!gu#bEitL-SYuW3E?vmA4C!O`?4V9>QJqu;)RTy+loE@B;sW5I%*MedgFpnzy&AXNSz4SPu{XX`IZyyr-#H<c*Y5N@BgVZhF!>g`}I7K7ZZsZnn#9lmGujwDj@c4`h^%fwkr5xGH7>9Vllr*p^^<xkgY&h7TlV<!{e7Es2ZL{rotXnJv14&I`3@bi&x^2yPmNocR`=NL?8%CUSu?g3p|WbA%L2HyB#jFt1<+`3ZYED8WSSqJPf+dau|rk@IfKhq0yf#p*N_0uTUJ;l`muR<TruEQ2sdk91rc$y~ZT8uAsDBu5P`R+Ol8+1|M9VCw+63-or6|w+*T%+<Ob{vxAXRc0mv;(M=kd5ZDOB=_-ORg<7CzFlwqq&ejlQ+XPH$P2I|);dZIc5T=IXi+JoIeJh2*MxWT7(HG-_rW#thKWmC`6=r{EG%rX}x2QY2xVo?ig^Wr^`CAGwnUn(t8J|4aJIWN3&N#s;7{kco;aTP}4X77)48I3mgPsTs5OT)b-IU6d97Tw>`jVZBCh5|EmmQ+Sd#jcKq_Ee+S7m<gArHIW+lmaRote8u#98qJE4KTxLKS;fqX~ZH@OfI1#gh%fZt7NXSxf6qHum-FG4NGe3<EBVrUux7j}3mou0KEJ`sP#%P%>ugQI*0tx|yqaH)Celr`xy<4r`8uE!jROB{3aOmJR>hkBX=xntgeoy_HE!b0GL`AOB7RIb*M;PjF~dmTyXog-L~x-!$elz>@+9-p>w4Qoy}>3cY}kd8HSA5f<>$S}Q2of(05miQ7f0nSP~he-ya(cUd<c*<+BRjGmf?Th>hiN@mtH^_Hig&{2fmmJriJ+Ln14YbU?G+1tYBt@*Yb*Rb0~SahKcY^u90Nyk|9o(Z{^UKYOfg@;vVow2trGKP5cDM_^t@|MAsJBO6Rg-=4cG;^_5T{fgI#FqV^Wpt!!HskMKi@LZc!KFMxXT=RbF<h-lJiI?*aZTUdb0eamAo?zY$g$56PrBB$D~#UhIC9qNh7tWt81-(YY_n#bPNbA@zv<m}7NRH<K$0!d^`kDTMoz3z=GayjKOm9g115A19Ui5Ojj-OgH@*Mu0pz1?YOb#sM;6)Ffhb!QcSoD5w;GJ^iMBE{Rsp&)W5E#@0d?p%^Gd#-=6r&P!)Bwh2*8Gko;^&ZC%db2g{f_fHhg58p2VRQ)b==x@%)Q~ZtPT|*^_RFUPiw!V^L<&B{Cz6-Tbd(k7T0av=EDq;AU0oMkby|##AvlZgR!t3Za=7M_t`d_~=;7+=VK?D~u6Iqn8)~Osc*&Ii|A<k2;;jQKA?U>EI-Rgt$jn8UV}k(DXs%4eGm7Kz<sx#O~yb7>!P24Uhs{=Bdhd-;*+QvRTxigm3)<XKgtZDWvk$;;<mz_zQQ7!XH$a6w#q#fXJ79;d{8^ep1Sst*B0ApC`q#&{-yn4M|_4WC+yZZd%Dy^j@$m2Cbf!hVWGSu5eVHFe-;tbvre#ECW`O%H0hLY1Qo6MrtuKrvB$xeZzj00vYB?kla<TYD5Y?g(~vSvSyBh4bCB=tk2Z&Vk>@lxn2n`Z-dtenTb#{H$>B|sBOU@SECD#696faN=k0&{L*u}+!RW1ZE|vf64FW7Gf5SPx|5F$%sCL-cq>CXq)=_3$=}Q7^NXbDn~H_gwB=*jMvoW=(FJGnUUizla*=ZyS3zN1!7N!^8|};#B(CUfjktbda6)ihlYuL`3%J%EA}9{aI@V@uk3=q$Wd&Dr45wH5JHmT4n>=I1Krz|_-*<Nz9w^q!xZ3eRekK-6nWZ@dC$DNwF>8u14o>9<ii|N8^jcL7EE5kAQdMNX)iBNXcm3)XM1in`yrfi)$cTMM$9gj{1orMBgpVsN{pTCtp&yJOy?Q<2JDiS0BhZXxXu9x$+Hui}W2|`U-aEkC{;4L$Q#J|e{Ct5yA3)d}#e`MZH+n^pqM1<iZ|7%Nx`zd$STUv^$;Lpaogo0q{?1w<=04l|r%?I6vG91$1Elch#Y7;D9L<ps<(T@Z;kS2MC_RII&RN(J4ERb><EO_0C<+WH`A@~5)Ba-wUauf_ag&A}_hs0K$(I-;oU@4@<b%6uKQAIyC2Fh9VY~b{gb^e>p&2faasQgH<%EuYCpH{1PENc75SK_&0*Gi9G`c@`{mz5Z#n~SD9EuZ7M2uXGRx=E3FxeTIHoG&#J(^0LO<(_NizB1nEv-!qsAbT|)P*G|a@ebj0(rDW7f+firk)zkXPxJeWpYR_0f&;lbwz!jIygT~dzh7)0OY|AA1c@lqES1!8tHJYqRk+hY8e%tH=)sB_5rwy$TMDP0z#HCf>^Y%M_iJt!#)WNzxt5*4u$O?V5)RH84{Q|;C=2`3f{z-$t%Q!ONlkOw#rv5c05AW<cEWy(jeZdpN7%nLIqtHF^brqpAHv<?-(&+x|w$fho9e^03D#O@+f+XN(Kix+q=u%n053Tk|vT_`5Z1Nz8Ge7=OK$rDQL#POey%Zon73*XpRub>vSrILbZM1{mNw+tBrdo-za=~GXf8EcM6CpgeC2XG5~nD%n#AP1jmXmLV8r^5>6cz_rj95-@_i)_{L$z&?nYN5iM6~m3&;+o7(;nTc>nov0z>;5@liRX`#8PrP6K>1K}Ux_f90md*<C`>_&@2<Dy#~NgzN+p&@x8Vp0TwAK&yS6p(d{`ami;TOy4`{s53ae9+b1$VCLH5^BD07qk#V{B2o~2oLIgt6ATQaA@wDu`~zVH;5TyWeADVG1y7Iw65p@F5$rFr{@V9ez^`3I4|m*(IvZ-S6e^*U6s1VV1fpm`6uYeuZ#A+5FGx#2M(^Jk8d&{`sp^t%89Lr7te{SQE{d1<2cBm_q45v!zdO40+z#oh^&s6^yYso@v3PTbr(;;=q@garKQxZ%bzopWM|ifp%KHB3x>Y~6uCeRuO%JtH`FS-ead1&Tp6z%*K5e$4qHR^=O?F&Nq8OqtaElFsW_2n`!>;j?z-{~PN9Q*Uo1YgC|RnDJ!&Xme6>?)+b(EM<16p3RWVSd1ftGz)U|MtAePtl0r|GQ)RFZ$MLk!nOj`7en4mbduYC^XUy|_HncH;i8L)XrUDtMKJOoja0zC`14QzKzo{a#{T*dd1V~Fp8#iV}0D#wC(Mi+2P25>U98vZU}v6ypmsMrKn7bc=eRUU`ME<^s5c)4V4spNz2M({8}lDE7*Du0-VWY|UOhkp<+8|y#1lE-!ZAU?-MD)k&tpx?wDK#nL%mgLS}r-d@<Az=y9v&;Nw0Y~@Y6Wpou%gl*`Q}IQvwz&-&^Jw}b{@~)7#USKPtFs4NtoG~KiL%|z^ZGY@chkd_HH3m@(f7rC2{E$#Hr|M=T4*X9bi2cgGvjxsdxotP#kCihBXYK?t;=-<dyQh2n;k-MATaW0exh=Gk9M^MYyrOR85adNx5`gzTh29s`vIW%w|g2I^`n!AW9)@o#A<ss@Io%)o0O`;vkCc{rO#2&0=ihUv`cx?iXd;VpwXov&)vwaX3OGx>Ybqpc6q8r?A0OI@Ry!~+1kR307HaMHwP!*`<o!HCZLuR!EnA5>yJ?BYBTq;qQOawPvGEg9#BT|(gLl4`2Tdc4nmlyuyGVw{surY>@joI0vYFUSejr@B3hz@POI2vmbl?l*pc(VD)5*@BRRoqm)aSq-CyF92!3yTPZ=?^S^PoAk7K(DK*a%@<v4gW@r<DzO_q&0n4@*}DD<#k3tlIq8bnEmosYDz0V0zMxQzh&{+savnH!pKEaL58lA*-PE=B;CG}KM!Js)T{>gZ-4J*lWM_v|!#_=ENwivc_lxX63ANj13S9G3yzV7YTUnYr_l$7}u4D^xMNFVU`PU|l1>IS!|Lh_G$az}2s$&iOt>g+0V@Q7FRYUSzp$hATPvz8Y|J2B^pJ<8I*{q;;$L8$Ng%@QKJ9sl+~TfJMHf!34qan^Q&jl^e?j__1*cxM%u@Ou{3$?JbBjJjMkvNZyvj$&IW3ME?jT(fO53qV<<aJh5T`$JN?_QQBn0ahb}9(yMVyBIl>{Z*(#Dw_$q6LO@`$jFF~)%Y8N^Bk1peeyzZVk*4U|NE~nM{J}$Fo#i_%(#(lyc`(}x;1VAnUqp2MdSH5DEW9p_s(lQzjP%u`!))?q*7i&KU#iuTlW{I~xgZTW8Hdeb_~Z!O`%4&(f2{)>v{U^O(FT%+r^IPmyA-d5F>2>a;?pCxn%tT2;P;%{SDkL9z{Wzf`Q|UBjgI_gX2dTA&1f>qBtaKN14G9E15-<o0eX@Eb|E9%Mh=x^B#s>VgPv95e(yIAcacd%Af(MILzUT!#fyrcx(T6@<;J`-vL;VH<oGCziifc>*yl)~drJ~Zgt8q%#nMmp!4}$0vsct7e%|z&azJSmLH%vy<?l=*tpd8m)ba#?m0A-$foMdIge<4;4mp8`y2YcYRt#uf%a>A72oP=Hw<V@<ilo___9Ru{Of|&DE$N`EE<5`PJNSK`rf;qiOi0$q^I3IW2hne4fe07oOTwQJj$o%`d1zum@SsOLlyI9cl=&&{dK#5`ODjT>9!JIr0y`v*0&a?9d-V12oPJf6A`BHdXM=o3@TR10Ql3uBT0mBDqI;1V<i=YYq*ICxd{$xB{bPhh58MxxD!e5;RtH=I)J9Si&p2u$p$)R9p2T;VIg{XQa4(6?chLd9H7p`SHtP-Ea<cYR^1dO6h)E^sS~%8ORgJ7&)7>oc0Wm=ZIl+`cJzD<w6Y>OcJgy87m93=?yxx9lWRlqP(t~Errm_ma>v%{oDHHE6!xL01SP}Y@3o)TM<HpJm6aIuFj;q8gCvJSzStegm5b`G43nzCsJ}Mh<76vXS#1fB$g3vku@N>=WDKur@ZkA9L<;uk&$?$SK6AFF0jmAdbXTd-f1BvDcs_aOSkh+5iEzV3+%J;PjrE{Lib&-lyVImjvF+lnC9VeE?c4LpI*I#QAFGM1-Z$PJ75XmiwgR2zVP)MvIZT<!94b1SX^plwN573~!gRetrMF?r)i~%=9JXyOkmt&aOVi_|U*d+#BULStnb=1*VuMununU`>D2ymx3!@u#yZK6CI4@SJ#7yJ8RJWQOgQg;#3juLP%R3r$uD?>S!#g)oYp&%?@__PlKs<Y#uPVy2e`oZf|0~f=Qd4qB}QW6(~Fv9l90js-CSC1kz^z-}!NLW}KS{h<+;z<&3PUEs_XrFGNn0&lp6_F-jgq;Q`E;8Na26bz`7$RExFNE<bLJ0@~3mM%fM3504+2792vba6Mg)tK1u)ka)V7k6q3Z+%XfeIO1@=CC3#Uo<VadKsWXL8b|Sh;^Uui+^DQkqkY%y<>_@1udl#9JBhhzsTRv~q-OK0rafA`^AG8DOByw_<akglh0NstD|Q#E=m>|C2u(B9{5W-Sy7S3#V*+v5_h$RnSvPb;H|wSvy2$a!JUfc0Pr|2D7DCE)Y354Zu8`{@+5z&s=mD8OX|7X)#+SfP9wEnW?-Y!)}XZ*~XYzwi<Lq6}~qt1B_avTa;A^IvY3qYFe+P|4+kTqBOGVw8aU&a1hXe3`-W3%z<O%WrV~IDgzBEH9t79rrwTu2|~^X;l*ii7T^wkWuT%^CrJYsY(4yWz!(F=aAB#>i*;tkHP%dnIS&P5>lbL4w4He8@@+rp;MuuFCZ~C(b>5hh@MtC~o&FZS(c1{rhsF-Zsfm^U9-*pN;4sWgTo7<0SxqvmdHMo%pyYEvsESp-{w`AXywGd;TZ2qBM8en?DDy#o5T(Qsu9$DTsqxPjTxhn*=>?c@Qkd4vesWLqZSM;xJdYU0H1v_nN?81W*?#?An94cpJCXd<y#N*}^6jc<w8J?U3~W$$xU2!^7&N>91TUI|CLo$pXTbig$dsDSyP*oZ)6^Fk3_IT}+N{Bx++}+)kRyY*Is{+X2O}w^wG1?*nYRrgbb!yICBcOII4luDaqpd4X?=c&t}^rGv0TE5G~UADdf!;2zt4DTI3k8-4K-hs;ZsU(m3PfKeqO5@&_Epz{`z$r$JWPqjco?~r*9R-A_TVmRrzijsnP`YWS?+`1?BU`F|wH$Wa1L3OOpZd0C2Mh2QhAWGlGE{H#glc#B?z@IkH{QIA06Z9qs*<4PS2Dx?EaGCW>{%Yp%Ib)CDkAG&$AhgjMdg*C-@i(L*C#pY)6mBQ4(i*sc$hK=!}p;&VhFV5Cs!@#!BlXZIg~?1CbDNV>Qp%TP3QE;rCD(ILS9OeIT34g!1$Yj2`TDCsnLZok?>M)%%X);5|1*Go~ilIBHbGtf|QK#6N?`*L`}!MG}Q_qrYYjAJI1CPzhs6xZdkr89xup+;#mnjk@i8BBCWNv1%UmyFGC4p+g0MaBFdEvy8JtUlPc%W#-rbpUEvWWmP4p}k6WX=RNiPB>L9>m-@VAFg8sbG|D&g|G+e$0>0TCWr_k09#JvM2<mhRFk??T&6+D+7obQ4YN6~36)4e!k~9rrv>VSFLgL|G88tHnJ~Fbu@SVdP-4jssGN^fAY}K(Vd&Tm#f&*p<acqgq#y#AB4P^N9SgUFgtCp&VR_coo6|T6tnEi^NACajjKdaC`A0RC7cihNHX{Rr*YGEOuj@Z{HfW~q0SQMJnM?^;`<Z_fnL>(z=h$S}9hAz!kB`-P$r(#LsC3UyfUutVT*B}kerNO1+{#-DKYoo+D6M#?wJ5*DBzIO7GyOv65qDJ-(U#r%D|zITn*&U}?Dy=Wdl@udPJPe{bU)~kf2_d1{|(&AG862bvBVPRxhjj?czrYKS2Ds?09m?{v2Ncsc)fiq8eqZ7EPA`!8*o`~wu-U55lDK5lz65!4zZH>+530ee9&LJ7Gqw>j3xZ(_&r6U8fPGhZ<PlUoNC`&mUi@d?sUJFgq~y7tf;}8JDyvK4=r5f`a}iMG;#=l%yZTrE{339d3|*+;~AXg-+_DjA71-%pDdfC$Jmhm3BE<as12#tECDogTD#R*O|6Hl!Ds8B*rVS<yAYH8kH?9iUI9fdPJeA{wDLb57lM8Z%ybC(91yxzCBvOkQ%!A881i#X9=YuA$29v(3mEBegmxf#uV6E5xO0<0dRFlC@}pOe;kKS+u^Xe2Oteqs?Lzo?kF~GMWQopOr|dx`LRC+kFO2q<9%IpXeY!@*DGGv8A;cnEoqx&;c|<8A1u@-CNjjaaq!<{R5W%9%<R3Vp!+LCZ@s1r$6;m2}VI`SY1W>44s-Z;K{}dGUAr4zrVQkp*Ql+<BLI%6{640$zf5Q-Ykfu6y%1$xd+n|z)?)QMU`8BVd{w){=SLSyYC-?r9ppg)e52nY7sd!Op*2F()3)^Q)j{A`OF3AbDP~Xy4X{@>=!DF}3Wbh3kC!q}@Fp{UXL5&Pctk)IiF9oeiP+&&-1Y+*1hEaWri=hRdO&FGRCWYeDL>TGw>w?N$J)&<X{`%f61DGBfvA>NZq1U1FPk;^kDCA^UL;PqU&STQIIY)b{E0DD=%v9!z;CU2B+%DLiKh@L{j$@k`zVoP=(Ha93Jf9eDTlv174W%Tr%ta$gc74Dj0+t(UxTKBs)fAI@N$91Ly@GAI%jxB(&cuL!BQb)P5^ZezNYOba94p2;RSRbN;xwSXSd$`rwPdigM}KLS=K7^)$7UdI6IH2gmJ&?Z#a|-YB}#sE)6WU9u%SWbE$9-H%Pe}5f}6V)iG8y)0Xev%yH%hM#tQe;X*Bzi{=zw6LsHoQ>yET)21h}V;E)meiO&G}mo+R??~#>Re=Z`KC~c)N25$;3&dP3=12=oA1W3!8;i@7Y>^?;-3?eX7i5xpDg6k#iqNbUztKs%aH^#500e_H>21tO9Jy;mj6BViIw5Dy+th9^V*hL7*=#njX)!JG@G|jTh=G%A-qfa+lZ6nhd8qufXEI`@E_9CBX4|+-*AmZc!Fy9^phuFi(9%Wn5l=x=9IX08bNubfd>9lby{fjY`Wxx0-OieCfleyF)*aUX;7sv6U%07pDQ8zJqa?rw1Uyy9><qs@Ecv8RG-xP99Z}VOuoC=umM%r-n=k%^xLj70G2Q||<(FUc+LcToS#%i$|!7XJ|S-CS2dISrkau+Db1S)jwl!$Q@TI+fE1ysP>5~#YFC$ye9izW?+As&|51dD;PtK0!{XPyM(>#r~vmF#6IuH~FrPSwh=MLG57zjGxivr*Uqco$RdFqAp$ov7eq3z<fwnSITbB_~-oiE_=E5uv7wfrT_0{H(X&JwOp|yMS{ghjBgB`8XoIVy;&D3-=$9?w(|DMM3bqIe~gdcGpqb6n)HE?3-GByBNVf3m+RB-y~?_{~^7syO5*oyON-mxPkw*?Dy>khmqVj^L*A29mji_yp6}hr@;9|K$lpP1Q*~a6<Z8cZR81tby;ISbMpv(R%0Ng4iqyte!n-q(lnT@U{)PQ8knOnV?Z06;RARuF0XBNlIp3bwKe1t0Wkp$8q7$vAif>FDooYQ7!^F4tLWw1d&sbX*&q#OcJx;ioFbkRZ&*`mfD2Lip31DAh1PAJ-&!@raQAVHw~>4PlH5WBgB;=nap7kHrAb%{sUFx`J-MGcD1S+z`}p8jk611V>wB%wWNW+P$Q8{>*4r0gY6!IyG0@ybPk_B_1FS?xNuVUO*&rI56}q*K&(Y8?;Z@A%6;pZ@3UJ8G<~Vy;m6OH?!`bHk8N3=g5nTks)SQbo)FIBB{1U<0^?;|DaIma{xD;`mAH{@pW5%G(;ZX8=Qq7SR{Nv{chLO#qrUyfq5`O(KF#xPP{Z<3}0i_|>TOkWi)(Eg@aVR{!DgzZLsNn=d!E}1{jS!*3R{bc^ENZ-}wAlHAj>Rq1x-Cm&aRp41khb#OY)d-rr;sZF`>0`^`;Vo|=+^iJHTasVz$|{7;qHwA&v^m$p8Zc?VH|DP$ke4^m|@>%#;@CB%2@!72)o^9Jm!M7w&DV4X$hsUZj}&YI*t*3!KY{(LLGv;L{mv%U~b<(*MWd2NI=gCC=AE8GH`FLN@M~I#iJ|l1*Y;u&EoVe6O^%Ibv84c=lvfhqn>knf5%&Ez%xzGNp#(K#|~Rcf^)2#SSH8^0cDh7-7q}ft8?WflaHb2STeGDgpMqmFL#aOw?Y~{NHGzH;50TmHmqHJS*>`h9MYmv3-U7$$uotL#Di}q-M5|*w?GXA%G$x!CP3H+^F(Y%ol&*#mb1wJX<#r!ux^3_d`VS{Lh!@Z#IvY{I60BrmY^l>SBe3M-#F(>bE_Xf5*&#EzK}^IE)rsf%hU6=Or(QXTJ)urc95AT>7SE+IrTY5K+4Fg_DAFe*$-BdwoOIH(n!m}cANkmo`%H9YPv3E6fl}P9Apdlc7DpGec_~NIv=`3N5qY}m;{5&K0<IVreuGIViKK!W1CFRd9<u+B)bV^D)xc|fY4yVFfy(#T#O%t5Ui&Hpf#g3xmi8kzpMP^JZk(lloq<I+>&58eQ33}4DDX7wW-Ciz~PBwO!gJ$SCY|rmG1v_vnr4PS5;v+CW;Xv6x3E{w~{XbO}`R?0=vWn#d%ykNw}y$I~*o78^K#Hn*qCDBa713AAY}9&ijX#<-_2SG(@oD_=l##Q$ZH;o35$~4u<H0L4KY78*O$tabcwFT3rK?LVlWNUIC}`Gz#wJ=tc#0!Q+rre9#q1R5@h)77eSH+-2ffh(L=Msk9!Yaud_@-75NC0<Yku0bjDyM;q}BnGxm{kZv7Rwe_`HzTs}9KL(>UZ?Ke*tdz)3oP}Eq#vZ2yBl`MI-)8hwKap{Ul=IRpR?CGq?{Hjpo*egB$7PEO5mkzlro(+(10b7bghPhkf)d<maO~Fy4JnD|;}h?k(*mznG(=GM-^d5l!x>+4q`~Y4dLRdd(ga(C{z3>t#uGgXv9Bk)mI$aI_!#w~l*#A81kNPyg~jt=>rx?cX6^nP6i~eO{#RSQXI8y_O4>sT^{M86hj*C!FKH*`$azFl!(SNYfH8L&>yq;W$)wi~wzWa9LaPBp5xc$-oyKvPVy9;vBD_4-?Rm#L?17!$7dye;a}ka&M9i4t5xm7-G1QBoVtz{EOh48SL|3t-PAgzf#eqQ`c1SN$M&Fs!IUQ@t_Lg*+7cv)}B3*)cvhWYG{lF*lQiK7>T%tYS6x|8@y6NvnUw^|6t#FJtf|~B)Ro#C;&y{$dFnT+vEHD!PW`Lc$(+)iM)oIw@3Q6l)yIn=&cS^L9>MJ%aUGJ2ZI?mXi!-Z%`t=U*5nn2N%1ZeW4XFJ!{(AI%Gfd@5ON!e)hL%k<x1*t_?sL01Ivp?3EIh_xs<9K!pcuIV-k(C+DP@i@mU}S=?x}jwBb$vCddiv4wJ6)H7^l^gRpK&e>wdbWH*!IX}$lqs!lMk4vA&P7-$`dOJRzRQSyV(sC99NUWgkBp&w)TAX$<!>0kA-N#n&gu@xQ;QkKz);JELQmFGoqPR4ZkWLK(eBrlMTihPiL|kQQtNq`to)AW45?(cqeNHYod<a1mbmufdL50zxU)(fMe|dUwZ+Lzg-x8BWuJO&uo5-^NUUl>c+GSoJon7%6LH9c5WxW6f*!W?2Vo<L`Wi}SR4hmN(!=X^=&o#$%<`9X4iYwo$d%eU&Jz;O9p=J%gPgap+1<HS+|=aF!Ghb=>OhUA_N**z|lqyb-gRMYk2FYuTRfHKFLmgIJJ2mh<;S6!mDR0_QmUn3aSfVhS>_^%CQ%*c~@5Ceade)!zhnZZa?x%3Trjb-JvL@f>z%@Yj+9}lsw<i%$tSKl6XW@d=sLcTrIRCujwG`fr6zKXmGz>wnd)Aahq1v`Oao5cyBgCb;73>q45DD&)Am>T=_d13|@smQJJysIJXrrQl2hPhYPsC_Xz5BJU@v%MPq?<7^92N^l)nzBXm`5V<}+n*T+4Z(r<3tG;m3sU*8xNPI;5A;?|Y}kW1Mju3AyP3J?IY=aTTb58tiA2jy16YFhRN@o+Ie3U72O?R~_)JA76|lpmX>yXcyxL6^J*f*njoBKw6PQ1NAGEeGzdHMp#!Bs@J#6{VJsal>8d8Z)$obq=}wlSCYn42KfoJ-3qOhsST{R!Az<$T*`73Un4@X>sRng`{+9{kmK6@o8wlMVsQ2J=bcfBmvD~t<b<S7?#AD1Xo>SxMZAv1n#JyFpv=dw7>K$B@;uWk)L--xEi<o%(`eWMfPMk$^*40avJdoS1-K38-3@(g+>0n!pdb<s;>9ESfFX$s=)s+QwfkY*r#VL>IU8eqLw1mm1lBac8=Or(7W3if}L~?m&PpWBP%aVtArFSep&TaoSYmTSf3Ho2&%?p_m8MmgQ36UEjz(>eUOWvDqKr!%O7VC+El4{oa6?g6N+QIE*bV-xG;=vFI>14<gAk{)cohDL=Ae(Q-w065D@LBpNu!%90dO|DHd@DE`5gacqBuc?H$_lZnBP?{H3EJy`+nyt6pbgg!ntQwiv5lu|&e_8gP}RX5i!_;tbQJD=r54hG^4+1Yp=xsDjsHVCposkMlk?tYx`@zXyYYNs9WClO>6niK9?}kTLz!{m#D6TCx+2=QN<m-d*2Z{+ctWj<mIX9Ao_BhhZF={U@##RggR*N57{80{vg5XJp(Kmo(_p4|bm2sQ``Y3}Y0b*<|8I(15NnSPcb#Gv<w}?cgQtY&pHUp`@cmK@%39!ioW|eI6|dS-Uj=vWo(Sq9ub!?xQ?Yvt2b;Zq=0Ve7tx=f58Z&&DH572n7u7Fe4BkrgylwsJ_FnKmjCaB%~Vn?|n!jMHY;idMIS=`0SsCzOOujTo!gB2>Wv)dK8uQz$Rgz<F~}ufMJ-a=xt}Ze!3J&QB@#hEs}i9I>>oBL=dVOE9Fuh!SKeVs&5<9(fL;`vvz&22B*|-WfpJPI;k$un8Mg;w)(0W7F@~_Tsm<6q7$xYPLSymNE?kv^exwLCWDhrG>oN@dsD<h{hg%AZUg$hLF$Z?)D>C!U_lr!k}S8@+u~6%(OKEY2*cP*BJL5%^#6!Lw}7`x;PnDOv2JHtvL}+G0WT|Rzprp>EM=}mxxDW^GMoD1zKl87mr-H`<@^5W;LKZ$9Yeo=leQ@zAKQjavLc?E51<Ap-ZVVb&y5yHGRLy$lPm+_;5{OfGBGpg(p=A(MH?0UD~Oh-^`S4pZm<<|0eb=wEv!)~rmR6KAs2I-u+iuaPuIxG;Hox4H3SNuu?E-$^RpJLBaM1U36;Bai{yV8TZ%M2Q;H(i{t9jiH-U^m6~z7Tp{^Tf0l=}r+oogKevE`g5;-;s?mv*scvX?xF^*}%#pEIPvg{=l9c#<AWdC>0O|-=BQvg;)5vdJELh^B>_0{T{W0x=2)qm@e<`1_{?!z1HwC7`JM-TBl9fU15q9ky#G+jRZ3olKN6JtW(nQ}a}Zgnc_D*zJU5eh+mYdLfy8P(Hhef=w*G;*l{c|f5@tfCOfOfFXR7ewhaw~gG4khGSeBKI1xdx&j>?5iXfmtjNyz36(hA5w9tR6pwkHQgq{I`&0Ij27Z0E*5}2_|&@7flRrzG)8yw@dEPv+zqFWllCUoXRi2N?vAdZWucvWfTen)_06TTu$45hS=GU>ATijRinNo0w@;F_`D-(y3ph5GO1?nWwly)*rq6>+$_SOVd+7G7-`<npW0VrffXWDxkat!Zww>$&^aD3$@KL%GL6M`O6|`?lJ&nG0anD49Wjy7jRICt>9QcsGG+}p<f<nTe0J*9C4v>Iqtz`RR*7;S|>?10~z&2!B{s>!#gb7N=0a~&fHfTxr8f)DSTO|Jxounj}?v9uFrHd&5PGANZNmc<5S-Gg=cqqZ-YV6hwUW-x(>Ru&Gl#Hzo)w{R@IZ>=UQr(q@k80_)0i}`lNidI=JHT_bbE6baOJ(&<3xynP%dy}>vTtY77=)DKHtAf1S~2+7QAB~s>aQaSXW?lf!2!SMi$1VM{|4!<u11mbFi7EME<=LbW{x`chi`CCK3r`r_&=Gv$8)AoIuM?#59U)0WbWwW*DHuKz?rb}Wp#-f0Af}rEi;k1FVMIaO&Ti441xjbNkk4g0I{e89JEy|Wq(y{e6S~AEXJt)_V@okoQ)~QNXTwlAcFsY`7V+mQc9UpiVVp#1MF^vswyZ{gwz1m0NDUnLrB^BmqBs8)KEz!YbMpqmhMlZLkcBb5W1kVCPE1(rL&Wv(ZNw*TLQ5$CIZ(30kFTK1YiQR3<8GcsW?28(*R($ZquW5*6OI?YYfBsF$}|=QjQJz<DHb0lvo5#r|o1?Q6e0W73Jv||5?ho)Y;)bXN%QPS~!;p<FYlAYJ8ZCl#er(i!5vHdi4atiT6Awk7a?x2R$P#zB`R_;e7RDYb7W1%FHv_rK!Z+V<N0$6T>c8#V$mo##$2S&CX?)cT9gqVl-K1vbIc3iP#10C6E$HLxK*{qo?xeK0iB*9lO+|pC3)s<Rw{pj$9hW5lJIU^0GokJf~EuCg7AdD))A`w4lz$f<hk-moa+u)V4+c=wJZ)U$5TXz07QakAicf<qQkVmTHgerHyPiq9W2nANFt{`e2t7{%t36`H*B9NyWkPs%-tlhujpdCiS!Vr}uKIel}kNDr5)QLIVg2C5CH4{LU~V%7lc+3%p`OPY`fNm<SPNq!UU_j62~&2$u3SOR%<rOaYta1?s<nW@3yd_JW7+`M89Ien?&R2J*GiKBz>MYb(05I8z}>wYihNL_{piDp{#WP*!H0h4N5PES8m&x^Xr@92`@v)w*qzRa<MVy%&xC*%9`0Ff5L~OUgRB4<wAT-%;3pAmk+M5Ups{2!f3yj|2llL*vr%K%7=J%L@q!efZZHQyd)`n}__{nh0mZmwOUvr`00whcXbvmM)*}FZJ}xrBm``cM_+gE~v|daQ2I{mb|+(eA3@V=EQPwa*;ouw(;?TwhD4xMJ{{+M^;3sdVPFkR3VUu!@x(uM+44=Nu<$)Pe(s`hNFwgu-z;3Fh(Us#Un+O(lK##Hr@uM)RBe2`ZfVvX29EY1%W=6)=q+q5Q9yJf)0dSKO0W$Y^16P=PdM9jx^e~R(o30DXW~xRIA&%kzlfHEgajY%Hpo~2KYj5`VPY!wZJ(P6BCrRLO4r@cXXmHm&L87)vBr<8AfN89a%cBW~L^y$91|J8}{>ih_iXbcaPpUwY`7G{g=~I+Xmt-dGp6!)MS?ZbYa%)-A&SP!%4ZtbT4s^D=$*Z5Z<aeAUO?`{dH8;_pJ^Fkr}L1nm11Z2nYb9KmZgLk_aWjcrX$PC0Ur}{2Vx_&9B4So1di<8sfh<hZf3J8}jMl+2>XWV08cChg(;hA<j#=v%<-Yo}q(nw3S3P=ed(6R&YiADTfp4`!@&jPaJkHPXR1N?Jt3W1gV}d)Ac^S=%q-BU#;{I_L&h5&czedCi{Fp?xmi5gDOG&prf<j>Jbr+GpjBouEdvKJDuupsPYT0j#Lax!bCID(OxMjJolp5#>}^v5);C<K|o=Kug|aS8G!y^nWfh9V*+JaA2W=!BN@-R<~jnpbX7M51=`kvJ|BcWD9j8sF^njOaj(#~Jj_2*9AZpyOJVs1ckZE}gKsx2?OaRIi#)=t5Lc|rEWo7O!6mFPc0`c?Q-7r>39XlUg0j@|M|)tZ`S&}^X}AV`sY(s+H0=#nTOZkjqCxX>>ool2siAOB7{m0_)33<UWJ2qvT7Ds;_L`p`!ryp+*B>UH`!epSv_3@E>kP)9mtwjaVJ+=?;WIF+j;ZoXXIo5IM!@T8SV{=J+Tyx8txyhg820^<!}eRWIhA*!(ycWKU^lk7507ogOs_O`T{(;AVfCp4H8uhlCE;f#ZXUA|j~6A%y|(Q#LJp6fh>tMAqUe-MN`c-p7HGjAAlZbCB=~{HuTdEUNNb_%*6%0<ORi(gJ0li(>FA=SvJx+h8SMsKoX}%xJ(rd&rk}R@+N*OiH1zdew)_Y<Gnn|1{b#-DiLFcI>qm}nA78gn1gth;W4rlpx76*;KiFuZpZldz6DKfO4E(n-ih&#0_FI@eJ18&oo3J=n6kQ3f+5ANbNlM`C1w5w?lhWvaFBIvEL}RNv%daaMwKmJPT$6^jXjo4Ic|TTcxrkE#Hone+LdWZAY%ggRX3Q*GV11;jh<Dyk*2&_doQ-o&lbII}OQAMSFD6WPCek9nVjY}I+)Ljn2@Gj+$#k7;9QAhNkG2sGGc1V!s&m>>TIVrkf7zpV+H-`N495mis8*Hqr+qLHQ5||C-T%1P0mLa5{CFn%yV|{pH>L$J`J|iV3BV@gY9x&X8KP%$S*1yQkh*(AmUNe^6?4w6wb^9%No%`)v=w6;s%a@9?-Fvi?J*TtZXpFlWE5}o1KE+h9^f%FeITyQynyi8kBj1IkR%zC>FpV%3a6BHJIu*v{YH8xS3uJ5^xE^A<P+t03rbOiipkl>_Rey05<#fR!quoU{^dtQBCd5hri2yB!|d4lk*M1t7Gv{3s&FC%HnugZ;O-5=n_UYN2U+%Dc_@wd%+n<l#1$ns(5M8RD^fa<g<pleV+IiY6A{S04Tl(VJy{mRFJSDrau8A<K-4L~&>@YL{unl~FbX)M7X5Ac=2z$@%@qpW?rHuO3fi*&9a%>5<aTr;<S6fJ0=kDsJSDhFU;&5RyNSw#>D-z=%8KfbSuSyW2p3irO3>@52(TOfw?Z#1dj^y|x*+LFG!qdF`xn`QQ!SaN`d$)0zm^E~T%c$E;~E0!Z(s;gsLc&Pzo}Ea@cOWyP#5foKNMbR%2Lj83dEaTRvEJSJ>0T0JYqiV8V$QV4wg)kurV8Tl?wh=bUk?V7VQ817PZT7m@7*Yq~?;#i?_aGQm&>>ZE#Li(!7@fTdufZVK6nEk~8RoG%?3M;ZayXzV-W9$7Ok~7C}1>u0J_KgU__!c6|DDXZPZhIIEHkq+U29TT@J9L$AH4@H~0nkAG{}C4=3i%t{dg{d0TP9enfpQ#lI3f?H{GM*1B?D*V$vrG<}Km2Scwy!i6p8)=M5vH>8sRKQDYC7chpZWh4S^gOOJ459)^yG#UMQ6x#P7ybgTQyM1Rw9sBjDpm|z7qhS=KotZrFrfNFaH-_k<Ro*R46Z9<On?N2#pG}|R>d4H(PIhglse9@)eL4Jx97n#-47w-vV=X8?Sedx2@}Zm+)Vl^0GF|qM{SNnL7#j+EC)zd=CIs@;W8ZMW4kO8A<spy0nk|&T&O|%rJheXAh~dyBV?T|cGd?ZR;G?0)V<GX(18=j{wrasW$1Y~?EDC&4%-(Qz8@nA#qb6E-*6x7<3ak0^%0R19iNI#%zPz)8IFHYzN;u(0uexu9=8tmFz~u)1SpH3m)*F|YPi8j)GYc+m)fj}@ea&N20oFh2)rF52db=0>5~uYMdozSFP(`>is$v+FxPp|6$X0ka+5PbC2(cW*v-6}E<dds$6Q{>GyF7GkB$zqpppIpXtc)!nVVQ_3P%URc^|MCwzGRtPeV9%Mo?~%I5xNbv`0y*ezi$QXs7KAFR|79Zfpv?VVb3hKX%E6YqEj|uGblB`QgDMzNQ$3Rkc7mJA6MU*jPhoS129XbQwiZfOng(yD~ZOsZ-@vLFa57dBYzV!9aAH`y|+vRhc5<Bt1ixgnVfgba(bqd?1n4SHwNu5OOdPV@uLVm(Q>1`oJ_x2DdjjvDdE)Rdj(zuBx1myC&`A{mxR^`HA>Rz|f)9(5m@FNOFiP25^YIT0s>O<~|o*6_moC^p>3&CKz4nl2Z9rp%&c8MA_C+QJEdG!d=S9zUl*jUdY;SV8gazWn9uNB7a<4BUi(7<y+-1xe2rrNU|V}a*>*@3Jego{U|t_veW{2H=XfAkJ-2qN(uY|e4h4~@67gBN)$8EL7_Z#<hFB5-(gUySZC;_`Iq!j|4)w14K>O{37ygnd3A;KTiEgAz4O&=wK=Y!Sh!~stwY&u166v)#I5H=&arJ}KB|GUbNtqU%pTbM;bbhVTD79ZPgZBv3PdsUs3F)kf4-Q`t!|=G#_JT2iW5zl<{WY`3Ff~VS2qlcA|1<LGV@o7nmryGo1M4nPmipTa&9SfEQFO;4{+W^mO?aT7?EN93_D(>A+9|{Wnn8l1eY~3NQN<2yWb;4)<Hju0+^RM5R&AhyiEB69zECxu$l*p8lH$72}GzWasJ?7#}&>Ve)~{*5BO;ng)KeR@QYgwS-smaqsk%s>#Vt(7Hcx6dvFhlLKHE8W8p+W;Y%YHz5@((WV)czwM@+Ckkq3M7B|BBogT64(3C+dvKe`sh+Pp(>SX^aUexW$oZ=+tQdG&LPj<v=c_Qjs@v&p63!PY~RAP3DxQW6{mNg?e;1)zZhDd#>;em(-0#V=#S;Y#TAu|4CoFvWKi0cqUq$xnyc;a^V?s^B~ft;OlAe`Ui&q;L+;N*7;8~|fsi~XIM1QKxe!qw9wUl*_Apgp}uK(RYtL!9aT86Meeg2qN$twr`)WD%sd7;9@n7-g_HGIg>^{ZO=B0p<gAm;G<mzEbG1Wg?rTb85NWlL!l?3rW%bR`dPnm-)C}?F&WmA#z7I^gw}icBQSg;fC1RJ?q=mU4w8+qP44CanNQbIT&@B=kkN`p0wnCK*zMux=x4KD!_#7C=Ms=$9N=ybt%L!P|)YinCEmL0WKr(84yQ4Y-@=-_pnL$<8~d5bo!Gu18P%gtUmML+NBg#)M~V%CzikaEBOE(m_V2{7bKPV&PsYyB-5f%eWnn4Q|z<Yi8Gn}#c#-Tc=7v+3mg7I6H{k4H*c;zJ|F~yPB1uES2_d?b_qPMvu5xva1#*QG_O7%v#DGtaA9hF6#Ff*zs#RGTHb%-?SWIrBa)1%NxPXCmL;a<cYlzb2e|m|&fJTo4k8f8kqQBF7BA3yz2wDw9=Wh}29!bBaVU$L?RoKRXj>eFRca?hWJUtC#sKOYJuuH~%ZR_06Oj2L8iw_i@X`(Diip`epQO^?Ovvx-&ufi{3COp(k<HHm^abE>hoIYN?s-lwWI9J4;6RCq6yJ_Dy?pVS9PRIEAqahO8511xd=|auY<9=Wjq_3g$5<P`7o~fo9USz?_MKpTgM#Hu6WuZdG7}XY#Q9IrWc+A7T-3s%AS<a;HsLL$6;8>k6%)LWq}5<t)G67Mnm$0T)=l=3w_?#a7{p2mnBt5e3HU-}yoqi=%5|yQiU2JlSn4aIqf&tpbVlfn)`!gz<G?0plt$60g*2iPaP~<(2b)p|xDHN6G=oIcH@Y!_ZndyDUC*_&fmXAyS4yW3KPqPpzs#r^2$<+cg7Noizp5so)C{_}YNoL?NG~vqHz`0>a&9{xK^@Q!_~zON3F~usYoUbD7rKIBI`z^z>bL`-Sqzlr7s@pfwmiSo=*raKTo$x4rqPHmCDl8cn|r|USx#!sdG<-Epl!Kh5(S3Z3d2LWDYunj=axQMWy7VGUN$x91fne$mKy*EV0tNRQ(PJ1Q_3^O32g_&G`kbPruA{Uj2tuK;(K#j@d|Erwj}-WwtCMP>Y<YX`~&x@%rZ2+bj1qaf2US?AiQ7Mtc;2gh>M#yKFRZ#4IW;Dr0}j-#6QUNe2>&R<~*cLKyzN6($$;uTqW+b4@svqa<<2NwN_y=lx(rJroM5Nf~?w#fxn#t{C7Q(=(h@f&#bl<O0CCWMDK#V)I)n(IAPsFjJ$$=JQR6*OKS1*3No}4RwEEbjpk;_Q*6;BDGeqhrPn)Rc)Vm0{tBDANcJ**7hDAQG4h~1y+s}T`6)>v5c|}zQn@!0SSVv;$zJKE3?w2i(-rWhL!=BN_nNoba)PA>Unt+I<q90VTL7p9U5Y6UAf3*}34AGRExgPCooo!Mrf_-KpX%U92t`>!V<UT#8lgZNO?OQdoV@H+5V!<T1R}~Lcfo3>O+(3fO6_!Wtsn2)fw^Y9djq#_iH2WB`XG5H8?*rfS|#4+3Z5|z%QWK&p?FL_IihZ++LlwsUgcaQ2|?B!V=yD!q=Wi<N7$jE@bn+do~Ta(Rl)#K97^-)-ambkOom+@`GjU62i`}BGe{!j^4`AT6pTgpOidTCpcr8e68JJ6+)H2o2#<P!bP!NzTU^Ng#uz8J$CEb#LZ@MZkNGi+7!#M$3iiZ3#qqNgm*AdlC+e~8bqMw9p=uG0ujsF|B$4v~4=6WOe<L>Der(a^=IER$TzVv`NpS%X9)7KS5#v_JvnzFQLJ2;m;WMDe6tp6Qb=QjE7u)%H@V*W$?XWYz>$Nlck0}8%M))C1O6mEK@T{Vj6}$|C8Nowzrjt{AN?&V*osO-^wxh}ZuS&_>WUKoSUfcC)jCDCLMn!s1YN_A>B?G36C2CN_5$5{Pz@>;P&`Lsq{v>0AD5v7|is8s+l<yltS)s~Fw-h4E*QKRZ1N-6>2fkVs#`wI6P?~nZM~z<mpKCIcnTL?1ju4w}<I@<EYcew-%wLQ#X5s=h7{K*bug*v>bjs{_#zVJ}pRzr9RbmQ5cA}A+NlU|E1a3t+JI*!91#Lhw3+WH|!l@F_<;1Z=G!@*{IXh%nKt!7k?gRl7p8CF1QL)vP*@dGMuJthn@<xgPq4;m!+^U|x)UfEyCy&oc3}1lLYbD<fXM9$BKokBnrbPh1?OKfw#NOZIZI?421n&qBP-tB>9kwTqV%DQ(N6v64ofef3tc9u8lFM{$^H<VP0%9<5q#Q}TCix)_1)~}M#sLilPVVK6D~bnQ8E+sd@i8u0_ZS4}5iuoCOf(?N{fvja!QBvNM~eF|vIWr!?<IZAu7<H%$EQROH_d3&#}$ir`RiH7<UJ!u#eLJ}))i=|6JuIe@(9xc43VVN1x6ywipEqnxSqR<#gr}R3pf40)`Ed}wceb?8}<L%5Ym9C?QxcALde+fco=WjWfcOD`(w$#zp6O}>aJ>Knb|Im2JXpo4-rgZh7V3=@0s1ue27#H&C0z`lq}ew4v42v8L-ch9$wfPgM*SpYsQW>qUT~eN-y0PbeM;>ly!(`047L}&x}1@8sd!_dDNyWjv5gxXY`YalEP;In<*v$4lt@Iq2pVLK2$?fhq9c8Nhn@bKN&J2yMgZQ5GDuqCOC4Op1WLEU0_Op*u1N5oG8XY)OSV(;%|e!9CG?-@H97>k|(Wbj)Tz5mNP$m(F#L0dBwTbwI^Dk`>_p5wxr&jP>>=jL=lD!nXjjQ0-1Mq0T68Qiz{JX|F)42%u=2Bs++hl;z}hvuG5OA9Adtwd?wbBo$yB(<;2&~0xN5yuJ7JdY{eI#69+8KqE%4Yqt2o?kV6-`D$8U<lu4(@s`s?S)LMRc83M8BP{vTTCidQn65;P)U6L9BRGEJMg6%8TBTxJWWmAtQ|6-cAZiKkpDQis)S3n${1Wfx2jO7N_fSaB49_u-xNo=DPNJIu1B{#DrK|dx(yy-BUjuBPA+xaxjDU4k10U%{pg-QL-5mprF#Fu#h-!7wpgk759nL)H!1w%)h#EAe~aENLB?=yDi7;#1g!5u~i6{Cx!R*-}=th<P$Gp3J?>`n|LYw*RoCQ~w8s|y_IC{7`(tTLlu;LExLUo+z%v-!|8`|#>$ix4xEBn?E`!31!9x4DG_%kXx(2=w(nxB7rQKrS%ktI*9GR%laEyO=i}``J9!w~u1jt1iTQA0fyF)kCgRjspi2l(XnEfTi^6qK=))6977yRId7l=MunMpv#!JnMyb5%)d^T&ok69`54hXBdMXE^=i2DesbqujzADQ%-@7Ho-_Sxi$2jMM$E~ezTG$NpiTuUAr$mpu9O9AEP!I5mA0FFNNO{CBPJ-Tk%_$xJP}F4z}h`v##_c-Z5snRiI>#tN~A?A>EM54;bwPSNiB8^0vFf=YS1rS532PfL|Ul7+7>4`O8Qe@N7+Mf2H3sNP<%Mzym-?uS%CE<H4wqTOj+5jV(UfgcWX^CWsn@KVq^Nbbb5jz&br`|Bie))d5@o5IaLA;u_s!hJS9lDRo&2jYbnm+%0bxOvFTpiZml|_n`i#}6ZEYOlyX>dj{0or^tM>k*WmTiY`X8_f&Ul08JKU%OTlP6PBtKx#7%#qOU9wNQKE<r@`t6;dQTa{HT?E=m(iR<+79>hH@f9L+(RGnSP3K6_=EK%5I5&z-hpm|7Ok&_f%7L)F)QK&VebO=EMT-@e_f`}TN%7ZxSDA08x@m2v7@EJx9#^5z)yJyFIT%9KEqo!jDj$S_1Exl7OPmuVD!;%g65xGzHa$@8txcnCFrF=0~g!D0<`J{yUL<ZZ(U*D*d{OZPlG2$@2X4!k~ws33_1#xqr2PLbmO=!$aO+XG$7hkCsUi*kzr|gagMAP54_JTLaj*B1cLS0+^_$8(ycRDH%xY7dTLoWVT~Us&YTJ`o%S!?7s&pQxWHjxfD~b?ZuMTP5_gOlj>qQpGeO0CKKWGNqvp|Vpb3;Hzob-M!YLBINPl!UYp_caYC<oW(33vRGZF09nJKkZ<^7`HuxmT$cJp=EZBS@?jC(2#NEIh$-bdw5P*-J-Kv>&9G!xsKWnSH#zit1&v31onH%858-2ijXl3+y9{n7ne#Daks<LM7t91~Di&m-cU8@2eW@6`hCv2eZB!YZ&J=rHNbqsV`!)Y=vBGnD6JZa+jd<%?wRW@dgoZB#1wPx-J6PHH;~$MWmI!$eVx_er*-dL2gPrqy7lt6>>tSvhE$tzZ_*`Y#9_x__s)Yyi*QZ`u;B1imywtDb3c=Y;mHm45ZhLerSonj<{ddOy2o71MsVbyaxP6Q@qyPJP5QQCXN>i+Eci%qN17d_5_0wAn}j0cDcL;)SMca#$HekP;SS%s)G_cPcbev7E1IoVl%LxCRk7h7ZtG3XPC20eGvp5Ochm0M*iUTIK$;nrVn<_d0>o%AA|aRj>Yn7cBzF;s{^fC|@-!Y%WP0SRj7~8zf#@@1_BR(}<e;6YFP8+hxdM_1Unui+P5HZk}+kK?pVJZsI}<Y+L-|y+RB<BBm%K!pZnv?>?0nA+bc06o_P(^H8Z2$IXqOi1L5r(GhlnvuO8?T0=ZOtar>g521k6+<QQec>2Qfs}&(oO$<5vyZQPjFNj@G46@?^w~{Ov!r9JCDuVq(j~N!%YAGNdvJd^X+c+vL3u7J(%4f#UACF)D6oozyZH7m{5lTWz>0no*a8p~*Bx4TF7)3xnXtyVgx1DsiqJQo;CcFdLhR4E<T|>DUU^5UUVNGDFg7(&wv3XZm7jlo9yUNS3_F;Rd8_aDnZ6?#t2|hjBwo|n?li?krFqVT?F~W%-Mr6V?Lr%<If%Zxg^F6_SmtcVrpBYNviy~>$oqAOwjxD|LHao`K_n`>VOZu#*DD}49yZbvv9;6-wAG(E-qjFzeK=6_M(L*Q_10ZoiQfh-RFCJCsIp*?fO5Jwi9Y5|Uy<5`paoTamT%w0WNksJ~iJUjqU!%{IFnOBXUSc+qM6E4Ulx3Vs^pN(3J5>Ii<fz&U9>v>K3;fS|m*NgFl`>`!;vW`v+-Z#9@jqN=+;(r+0!rCDMvHf@S$F9cLyLBHX<jNF)Zz)GI&kx#<xn+p|0&yrHDT57xDZu?Cffx)M>VJ2#9dXuESb4nw8Jf=iiAzK+B#A61l?TI6IAl;5y1q`cNHNseofbECRmWYD*zkHvenWkilJ?_Ia;f%=Ej^BbV8*rF9xYZXPeqHuZCIG8xT}9^9(l%w}zufB#1JyFpD)wo1aRO$`;e=8&DO+Y!+G7N;;#R9eCR;&q{kYw1zgpIoRRPhC(z2>s8%=mM|KBe(@_A!8ND?K#}QL<Wfo$qYQ73FUl}4?ooPMR*d^`;5Lx&9PLk-?sEOYq-lN7FX3VTm6{dcjFw<i8s<6Em1Crdu(Psyao(}*=?X5~LtlD50^sD?rJw4${betKwwbhN0UOz{0<|C0Lb2qtY%t@CD?v64`A`0Qu`rPkTRSI&lsSxq&q%$ynyrNikiOb4xjl!Rr?!%l)nalzmu;s_4A-@y0XaC1wgIk<bP=TzL=QT~LC?;4_1~F*6&3{B1ve2s3cDJ<XNO@+Taa(sewg3&2qJo9HwKU%Wdgx(CKYR%&o&UihO;GLFX?+@+Vd{^$BFErenQ`8X#Oj-Qdi-`6K%wWuIhjzl>hn}6F0mnMEfZJgU$7dP1?(85e)4z5y2QGv0}-4Y15nq(IiaXj;9oat_2A>C7zy*VtHcJ)=Y#-G@esaE9#{aDeOcn#G_BX8IC#X@NR)?YgRn{tvL<KyA*gzd-)j4>#y>)^#nmklsRSK41A4U2sq1Y0DPNB{|_F=#Oz44^#u{vChp-wg|GM}W-_crQk3WmgLvr+4gK@z+*xBE_3zsVpBb`petqLFj`-d<gigA~_B(_JF`qHji>%Qi+NGNKZEvmT3<my2TZQdfR6iVBjJL0B2$n-;SU0R}(bCP!2sAMINn9eVtH}UtLd46<y#eIs^76If+UCxmlq_rcgka<$n<T#vh#U=JV5pIo$^JEJh&Fy>11_p6(2E?Ab8PgP=$c>gFdFnrbdbSD0N}jVs3&qnM>u<NgTcO!1#Q7a^O`g^r2QFZY?YeMiT~okE4dn3f@^9F!cGpGX8~?U-3=QaybJ?a<zm*tL)bchX^e>*aoedPKlqzA11qJ9ObPBAhq=YoZiV(DL`8&6GjXX5^qe~NcN7%8aowc|+J{UCilkj7Mh06bMkRADe{Z~z6@+1Crk8pIkvq}b%AmoE>rVR^$VGtV?u6;CAOwGbEdZED?bUE>&3-7^LsJeb;_<^R_{jElpD+iN`t=x{uv*BJ*7(H3(?|jqUQ#3M$slkd^!;_(;gF~l*68WUExM95#hS~~t_bjq;v$HlW+AaaoGBEik9Tm4Ud6$qfn17rKcK{V_8vc;pX4XMiSNl#Gy2<K%J5*%1F3beTsKX)6lAn4E_kwX@bo4~^T!60h1_uH536PFqiTf+oN^%1ktyc%vZGaHj=_YI)?a~fdjYA%PlIn}INJI>M82DH=SrL)sDC6e?7a~iXZ27x-Uo+0+~s&m6(FpdSk!KKls#?H2QW&8Le3UwpaY<mL$(uzk2GeU`mrpifq|DJ4<h6?e%pN6q1flWThB+snIMJ|v}Kz0%BdiZz-f41LF&JKl6Mpwl&uGa3G!Q+B>x4s)|&P*Zws8ECGI|Uy)2Z;el~Qf*9QM^wMMi;$=1YfAWq{~^G?apXw+tmgzC{%&pl&{r;V$7Z}Az1quTGS5&*t+g91j>#p1N<7(1N!W46&&X2cf!vgU&b(t}nwJ%@yW4n_qP=G$nSL8$l#<V*PE6M#^vq4f5kd9fiB^e^cFr|Uc|3y)Ane3V}gX3}OyxK1|<dJe3DNVc#~4IYNoewQgZT(X+5D#r~j$pFDYDlz_GB4&SF(xh8aaX}i2G}D@~Rs)aW&6xE(6npIa3n#Fnejv;C%0}F$qK5ZTJq6IWgXLD++BDOv9a+dM7TV$sx53RP91hl9pFE{OnV?)rjn&TIfh`1!(+w`Sh~+2-OV<7zz4bNoS+HxY8vlUZN)RwyUFZmq^?n&Hrld7W3P2-C90oeS#J(WxL*IP3P9ZYde4OFA;JiA|rKO|2+)?>3`x|z<AU)QzBIWbyb#8*-BhR`fGwBcdu)q5L3f9`Rd~mM0O|s#9r!7ZH$wDd;FHlKhwenpa?#9~b`vruY7lam}D}XXH%?iW|GH+|P#5w?LFg92{%sv%G#xV0M`xOICE^+rY(x)iqR8NI&h7gV&bM=q#-*iJB2~n5~BkCu1c5S9-)O;gHW?GsI;KxN1J~P=CZs2NT3+b3vTmm_B2C7t)!S1B}Fw94RT@!qm%t|<wlmF`w3J0cb(v?M`U_2kTc*KIKyy^?f!gnz9lrCH4@tE5znP%mS%~(yXJVnBRn&cgueVM7ry@*HbslAL{S~*E!&9Wf#aiK>f4@~a{?o6x_DxQ6+>eYE9Co*%IftW41(8hv@Jp`LkH7h;gA`JlM_?Pqi2lgx*DVA}Ms^ZarLMMD<)mN+5lj2F>1S~i|(G~93am9;x?O+uRi!sA^;K2I4>J6YY-cANx2c%ngwH;ww%(ak4Dg^7dlRT+!G>roF6jp@U^osPx2GLpvJKYj8BPn?%T@El{OHNb1P>=pL>37q8V>TtEg>Bk32jWoi4bQ&<D4CL3$T-?$>eYH!3`^}WinKJqXK#o^YhblF?$m3NP|yt(r1uRj#5tpb%=17?4yf}NW@SeSeRuw+JxX(nFx5Pr=}a$MVM0P1aG-oWVG)a!b^?3F>fIW$14PH9=xRIzecIYF|8Tl|Co3Pw`Zmp>P<l!yruP!OG|x`CFA*)&O99E;rpK7V%!VxUh=LT=O#i)HXb?4PK7JHWFw5;0EOmE5N`=}}Z)1T3Fz)J9ijJD7oH9mnpJ>uBqunpw@ARMn3xq6_<r}EM@F0-L6g)H-rMnkUU?)N&@~!N4B>IwgBj!)Ufsi^qAh6+CdzheObY*mBpMZE<!6GcaE8fUrtps2ysju(@>gB$0RRlF6je%V%P^{(Nq=<VC<&6Rg0N`Wh-Kcw9qwsnj4`3UafMzfSAHBfMa4#&8Z=WTqn#A+!#F8+^@9N@HyJG_#nJ-e{XF&VeO5?x>vJ$+nju4P}zPn-fk>6%`z?W6P!%ELMl(X5f9wkAb^WWNeqfr7;gW{Q8;^YD~UBdi`Jt5;H^a-8*$5h?`r{%soaHpfVF_5d;MD-oukb#d-pt-d(x=3tRc`+pr=>T2^6`r!K=)OBQI$dZ3sQF;Br3a#~?qs1FuzT~A@~~3^^!7c@D0i+F+dW^OpP?EG<F~u+@EHmoop13(nI)$m7Pd<5>pSeXq3aHrz9#oQz%$lvgLte=*zrMA>9qlKE*?+-wM&M72bLWS!UNKc<&6H-#ZY4xhYx=#6wLRjX(DKSLo>eJP!hhchjPW)kwCwZbu3)?H@4Jn96@CG36=c=YZ^@*j%DOn0&MVf5-6umVb;6JdZbDKD_1p*%)_gnOr^9FT%zPX;MsBnV0{kO?v<qlXsZgD^WQ{CSmy)ZBc>xA;sZz_BnG*xfz=hp*B*-7B^rb9kNM6f$@G6UI=U&zrI!M+c~5)j4&_}2Jm3P^rlXa<PH<#O`)16=PN>lSMCG$RC3~zjF@S9-7MQ-X`-dtnIT|2LH(iwh7Q8h#V&fz#j?@i9g=e=IVk9~-axM;MPL5Yw3EnO`o}RW$7&GAvAZ{nHB{OD21I(@>zcdtRG?)Iia%|UH7v=xAGsC@JZ9MDxKw1hH`bmo#R~u)STL)cY5I({-+wU5cHfS_W=NGfIwa*4J5oW7WDkjYz4YK@AfPPE$Zz;=9D+f6$__K_1XOHDnB3IJh^E>s<?5QFlg_Z}tae?#tM!Js=2ADV6drB9vOZD0~i|eS?&N|4?E4ij<jLtpn?p>x%qCfk5XqoB{t&*G*I?vH|jit;Wex-@0;jYKp5=o?X)NKa>>Qe`shK@xEK*L*5$z0904SJrldZVYfR3!4yNc+;v;O#QW<p-#M$%POHVypa;GTCq%KUkxdI)e;1r7;!Oh58j**pJ#K<uij6rF<GuN#EkwX26TlgQ1bZk0Q11TP%zYyO9A7QCjycj)RAf_@cNUAT>3b$WM`yDE8RBgNka#2{UA+*z+Jyv*r40Cr;m!Qfiys9c@c3`!O*mFU0L~o<B`>uC3KeWK8+Tf^Kk8H&C>aq?bio_52tV2jsQg&4wY!nKXV6v{T(i<C);!_vqX=%+;ulBhYS6njbI@<xCWURyG=aaGm!<t4bIZRDnEcDQHeFu#mQhkP1j)#e$MMAev%b+*fWutm>2+3h0-MJc!!#$v;#$3E0Ou_~rS38)t;3qTrEb4%m<{h>Vm5V!=f9XuJtyj-|2Gz-Og@y1f8jH(b6Wv=_C9n=#kX(Zdup*uw#y7|wvSvF-f0Js?na)8m~O;k)s|@gMtx;6^k2hao{W_43&k3J*|@od9rYuLvo*kVg?Ema5}#s~|FdaSFfyi_fN^!^-gqYZ8W)kDkr?1x&d}65_Wwz6o(f%zuo34mAQ9QLXtIB0MX-%yvFMz*zc^4VRTsY^{22dT)pX!ZWc-F|D*j%Cg5ta0<Hvpuuw$%ISzs=l?H+T?V&63^S?aD=`4y>*(7;rc<CDB5^h009LsulaMc!yUC26?4iX-uyVQiX+XBR>JNw#L$Ob6sm&1F;b>w~=?}PfPV0#2XJDt#tN5sojq~dCz)>L&{l`-FVbahF6=97EMlp>pHJ!9eG71M^Hy~SZWL^Pb6dkni<lMX|(Xz8yUU`?deve^^C_al(H6iUyD|2?++$ijZXKCO~G8;}<&8v^v%EUs4Y0nML3fQ)$LedO_u9W$YwN0gm2Da$tpu3I=DR~C=IdA~oP0~!x?=}YpkJD2Vkpb4V&5HT1Kc`?8#@tVZk2`@!e{M^a=PXxR;d67l`c~$sE(yBdX+Zwh_C0o*GECtGgo?n6W2ORSN_;n!&$Ky@AS8UR|Ddh9qVVE<Vi+l&cR!T!sRKu?(mw%4Zcke<GZrfNmVF>ad_fcgG$iIG0E`JZte6GsXB7iNoa<-An2m7NlOqm|W+kufTyp9Lb%e}iiC(faQZ(oiudOU+$W<*aZhr57b(gT-R&TI<(&RB|8jcs_SExQhemqUb`Pyw|vN7`%wOHLdqyZ=@0k06+s%aMp*a_*PKm+S0?%k3KeYp<#)>@*>ioe4YsB?>T4G}rwI2}?Mj=bMdr2M&Z$d=LK7TbdpA`cjL=CU10EOC&b?^!S=zK;Isfk&J@oP^4&PGi_zfR&2|JCl+B@bUz}-<06QYOCSQaq=07Pu;%-$p3=^BT8PiFEHBJ1R`S)Jl3wi^kA>=XNSD%$uZyQnAQ(XS&&8UO+g2T*$WGtmbjtI;fJE6*CjuFPPYOehI&jAW;Y*~JBx~bjxs4oDM9u86Fvyd9}yO8$V@!~M|NS{23qB2H}!`|f`On~rvY1r5vgAiV%kDW-13HZ-ci6OOeARU6y&X^gouWXMBScqY0OSFSXJc-o3t?eN4Js)B~&f3jLu3|JvQJz(n{L4FZHJHrB|b$Z_T3(Mm1u(sAgNB!+QTR>3}>mU~fTIO02C666Tz$DG0?2OpY~=8A-IM+lUu$x(NNTUCBN4Bq(M5b)Uid@)SVYiMZMI_@>^$aJ251Hfb{Qu&_+Dxoh2`z^cncA;3h@HXy8_!HC(l_IVNThJNTL06Y=huwE@NLHHhe3{NaKlz8HtR0#TM+2(Y3q8?CTp4b~l&J#zU%%2E$NV3IqzP{5<6oERgeft7(v!OT$@$b81H?uK()pcx;G(4WLC;CJfY5)JD2;;f|!{-EH)Ts{k353x%EQE2oY!AYN1Xi^Ww4lU&w*d^E@3>b;7^@1TJzzqz(4bKFykbY4e4z-5QAh@f@$uORGyEes6dm<GYlFlX$PdY3upcqD?<2-}9SlYcOqRh|y7|)-;x^Xvq+$0J6Yhi^PcoI-4@No|G1Mv8$$9P>ZF3R(q9xQXVgOUhKA`U{ccrSX*%3y#Paurs+oA)Xm;=3dSwkjb7}bmmk)E2&!kp5D(-3s{FjyE{E7(;-7DiEmql$IAE-sL<v?Gw{zp!RzvydGPD|Y|&5Uy;8W@R&4TAn}50fNb}OjW|nY-I$;r+IK9%w|I#fMC<lpQ^w|G!-7S;33*<zid%>bS?CC3+<Dfd~O|Nw1s{$2YaTw>;~Jypu@7TZE-Ng8Qmb|t7tlzdYm<0DhpOtSEZUVn#>;vSheh8O4NWkF;Q&2N<R5nQ(&odWkDCGgbgtXN?x+KifltWw|NWcT4cqYr0{@|yC15=IL=UL+Nm?{M?{4tMr`N&QI#a2{43hhXHDubY!JlvE*9(78V!aO7BR-!=d@Tr5fuja&)Nv)aI$*tpsHVxbDKVTj>)lPsj2s^hk&VU-uH|KaM`Ygr$~|%;YJGcf|TwR35--WUOAXeh0-8*|0h|>3{m*`<S$=FGee9_^mE(Rmtrg*Ok4oMN+ld%+W|28vc)K$1n$`NW+=jVPuezZ@n_mPT7o4QS7}?(yGrpLaFF3&7>bcnQ9(6~f=vHQXOxI11o6)PFWK*WKmU_`iUcvB2fcHt2zCllgq9cpCn!Ef!TvhvTmJof_nBUSA?Rm|9ld)%2l$nJ?r+gT%^v{%{*|?GXMYOz2!&|3l?DooXNzPPh-m2F<2Vk4M!YkAZ8c%JPpBgQ0K(yeXkXS^m>U!Rm~NPTVZPluqoMoS5>8JH{LXV=$f0gDAf{tx$Kl^8Ik<%)8%+R3c^QW6qp;KBJXyjccDny!PFv0=@LHr8`3wg5OeM%nh<vw8!#Oh-G|%)Kias;6N@$AMB3kwod&SP1)6Sm3fOs>(_PdWwp3T-t%0z>V;d?m<e~3-1b7G#^Ly9AMcdul{-<iY%IFqxC*KqF(^Y4aD6w5Q*dPl^lfKNO#MUXGo9-5fk&iqdp03k+B6RV5NU~(wK4eKc}X?D;I{-mZSnNO+$^avSr?XUFF6jE^Qs<|j}R`3jHw(bQZ8qWr>kaCumN$0)Aqap={CbKCxtS*!Ip1dy$6U3d2Gv?xtZG0bYMvL81@;M_TI+_$K+qSJy_*8GcR;M*V1j=FEfqeM?o4i3GH!P~JepB+OxmEEnZn-Rt$EWOMXFPT3REkdklTCaoAhhj6fY4~a#8(Q?g{9E#cYZ&89z3B5X!Ba>c^AGaSkc4aNiR$RE$FrwkKUgiJ$`%Y`%q_n6OJ%@DLDGU*4{?xBOs*MwJ)P+(H@RdFIXJ9qgL;?X%_J*jHE+><YdBl`$U}|o?XT;x0C{w!)K@aD71s?*{X2!-X}NnR@1<~ch0x<ZiFamx>G8XRA*uPiS-8TCH66m3sV@5L@ka=VImn<RC?d=G~pgN;wX5UtKRi#huSh08kaqp@rhiPRT^2(;^Q>Z4fX$D^MSzcVJv1qY)sE5IJeB+WvHPg6?tM(T;I#K`?zg0Wur|mo8^;wV8`IYmjKoey2Y(p+Kdq#0<5O#T+>W1&{P8r+R$f~jQK+G9(=e(mE1Ui#Eg`3Ly|M0FPOmIJlL7Ih)A9>bJ+)BsW>V8m=Dw-QdsHAa=qG)+^_-c8w`x6!tl6jwc#hc$6cHdJw6$yV9;DnQ9`DMDwUW#-Ued<=RN>MwT%=m?vii2gn*)V7vlVcnELn3!-UB1Icwdfy>ZZke7+V9AxO*??Tlrr4`Cw*!?xmWgH`{MuBHv)vc6htk(mRTr?zw~L?jz_RCzN5T}GOKbQ*efTX#&Sz+B&fxp*c|22>6k#9q=|AF{Qu*7V7mN`iCE%|;tmU$;9@4kjrPtRG$a_wa|rf8pXM0q8gG`)1Db?T!b;X{jdAUE8Zlhbfp4C$!U~W9)?g7&{VtK0jq1Et|4Cx1OqU+D}U%`D5>B1)CPiaaW}VsEsXCS6@6*#MUi~>g^VBH&7ye)Du6aUtiRtIsDi#`Jw@68?6C*NOs8?1G0CsZ4JvPPO^C-6cP}1R0M#vQ*oW$cF>(>G10+BNC5~guKWS0OKz+P=c#^yRwqvkdE>vHgpLMu<v3Bp(bJljXhp@H#T_?yH2_L*J1v1yc^oJsOzw{C*yOcu$8w|$gqECB9%Dih@T(*3_JRt*g4XfOB*%BD8L?oCZdp_>u1S_bQ>&rN9w|}!vrYwKmFl)(5(KV$bBfw{8pcXzE)vd#s8$U{ddR0rF8&U#*iOqxxFUn5)s8g2KglBMqFXVW!MkX-P05qmOHh1`IUi@2N*#<p?lewGv@CPfBIe@Ri1;hu?Bb*yNs1?usK?8(R&j+45))LIsn;Cwl<OAW>%&zF4{XV8oWWrlr2=2a>$oM8D;|CXh3*}h#eK)-XED_kNz{5Mk|a?`IBP*Y``ITMRyGnhM{1uJl2`;{J!%!S%5XN#T<b+a0b<3lkHO%c5np%bWrAk#(9<xXEMVLV*EW-wz@(Sp(K~r192ZV5h;|&R&_FJ3Bwx)%5z&y9+UQO%QHh6(@vxYVN8iMEApPEPh2`eu2`~9C*tC-TQy}DDioH{bTkXPH0LvKx8dVJ!x+UIpSedpp@(0^)Fkz2)EA6t6N94_3?j>HQLE;5gxkJ=b{=&!=6Kel$csza70hBTILwUU{iO&HpSkpIf^nJ&~dZW4fzofnfB2RbXu~hVK%AQVjOK+=1Ik=nx0N)Mr0*r=>z;9qg=*YYsFH*cud>3N?pREUV+l{cMtjH&J&O<t!)(O^lr1H(r^k=-JmAv`t8KzDD){>|rp$YBMHtXhBO~%vDdcnJJ9vEo=KdN25RLUc1YQyda*8WgnS*@9Ox)=ec3oYNtTxFr8zu&@QB#l|m5T0d~nD0(tF<y*c&04`+)b#=fo#%VkqK8(rhmPAt#6PKJ1zKp&v3=$_R=ZU@_A%?a{<2qX6h(CdSi1S4j(fjn`!}#0PrLU@B&X1;hc5;n#II%2#nu4WsM3C_(i*0$9FsWUx&zTx$J8n5k@)ZKE{2#rEk)ChX3J=>?p<5OXkm5XQuyyAYINm{iL?qb%0Y1xmRuc6g5}BhcvHhe;Ck!<{Gz7$>q<?N>2%An8oyqKf#wm<;T0ZW{P?^=j9ZH}r2A&Gd|%=d<_q^@#9>HmTyFiy0{ig|UKO9XwLe2}i<_)d%w|5?$ix94wW`I-XDqrB2^a^4t$ALSL3l~Q3nW%)VcXPE^6Q>8Ta`JGnpB0(tf{PZ9z&Ty+e1+rltR)SgqHG=%ovW46@)>GQjlW|lW0OrnliwWBJtK-EmHhZSjcd0+R)=Hg{gmlZA`31*+ex>8r2H>mN&JZ_Cr8SG$>Yk4MSg18%O;ph!k?<QcLyNhwc**1v)^wTd_t51m1587Ebx$;|!Ip^c1h1!XWXab`dnp;i(m6mhx0*!a%*{UuCsd#D-C;o1;|Y#(>daot@R$hQc1()wgp5U99RAkf++Fl&0m^^gTll#n~i+VvRa7zGq%xL~8iqL7gmQh!(2D6u9KZ2b29TPbVra+BDOfYE$nYQcH=~O4=g;A407ZhN;w-L?-R&^cWRI*&Qih&otx=JxoC^1+(O&kaqiUMIqSjrPH$&u|u4_l}Niy+{;a}KunJCXC$)QyZ(xe3^#+fMvm3KuAElcI&6pM#go2EXl*@Zu&3CPCwX{Hb2`*gIHS(+vKJ<0<arA3t-#z40wv(qem=-ZgkQkMFD45?@o*UxU)*nb3x1?b!2BU}sopoJv5S1-ql4Ag7zBCR{N`2|9HWDRLeeB&F^*|AGkw-Hi&3<A62adcoNG`Xc8_5B!D4bP^k?C@5(>avXM&Ynz2+JpC$ReQX09OtGT3WgoXDV31B@}57vpCaiac=hItIZQYA$sp>M-!5X)qR-bSb8T0omCBdc}|sHU6GFTyR~PyledqyEM<Dm^L6)i#9aCHC4p%)6-BRKf-=Q7{jqD^Qah89xJoFMQpR!aVXzmJj7qKClAfb7j7V;mb6a=a+T9Y-Qa3}*qg%bzb%^l_xu2OOs9l!UX8gNa${XTm`@VBxJAuGnb)*6jGcIc)LF5cS!f>`y{YUZ7670>RxY}7;jk?$<sSE(H<Hy|yVwm&LX$lpXuW|H*NnL`qIZb(OpzCrh=rdt7S2bsTWBo5N8VIhd3tbO@UBocKEZw{WbC%5-nc{mFA!Q#($%^6Hv&o5FyS#b?+aN73he9Zua`Sy86}Xjc@nCJE#umq@kfsfurnO(SSsbss3XywNR%24y}Xn**G3PxF_J1+C3cnvWlpa~(wd=;8zi|xnm>U{ZK+tp{jdOp@=zX*R1bf;QTI1-k%=X!#!3JRq%Htr2pSo%>nu1|@;d3VLs&JzmbOeOCCv&msNzVBeQ*;?xbrLeeQLH_&2{zO=YOl}6j~C@N}>`a0mPx<(=;Z_FeoO+3b0H0Ze{0h_p1GvcQx0&yB}=)(Tx3$%jw!OBaPqrcij^p2%~}{ywYYh?Pn4eT8BdOed3Z>#~75S@2Nd7RFPniB;3CrGJeNDnQGrF{f{>oKz_^{;^4}0SFx@sq1KQZ9i@q3#-(#fAy9%Z{KR&qw3Kfdgv#InRYxilKKB(k)q6%!)t2*7athebBy?BB75t_4B-8|@pg?OU;mEoZ#-ItA$00l_6gyyvQ=L5&m*i1D`q)#@TN4&~*pDvftu59iXckf({dAeaI>rF(FE>Y13s-MhLDem#@jz0Ci-%kGN5^as33cpR6%(%#hbcP6PUdXrNA%Rj^yJb)#(C4v_n7Ak=B|R3PE&cC)FiYJG}v2Cv0jZ^#oOuT+(;<$KSTg%N7wm@{YSB~$shD(y(262g*@mBAdwjSz+EcNO*b*nkp8ndAdDS53-gMm4MMpJ>Lc-js2Yo5x?e>Oo(^SWveFLWqS_U5lHR6}<`4;Sgk^5Z()}MV9uRB7S(xvYHUy9=YTMNXiA&tBz)sY9_P@?7YKHaPnkq&iP`RS3r2AXR;(=KDKuH)?VJy6bA_!E;;E7=%ca)S|Fey49)Z?#<Lnzq`VYD|H{5}X3&Czzhb}=Emo}J3^LZUgR17cw5!-10);?lzFC5=No!otHtGEd_QsMghw_XT&L2LU3a7B*(Zk=hcG)Lt}nq9dzo#TDMluc6&RWP7XrsmC}&gjNm}>ahpKUZu8pG(_l`GfzyXf1jox-)BL8d|A8(71}?&a#xw#$lND`9Bns!+WCkB4Pla~M~Sk0&ly0==#Jv$e4a3{7w;U0V962pj6X(|cb;K_mc?4z0t8CL<!JO*(Y=Oc>m%BUe+Ns-x{vr2nK8`riP_7*k2e(RbJOxx>`Ww7=LKxBv$$*ToSEemHAb~qEcvl@abbda4}?3UB}@PThg#Yb8Tqw(cB&t`P)vLtclRLQZ9G+9iUDHI5tf%Tb8sxVmS@w`T3gJTffF?jzFS2r^zhbzLI+9p))ZVZbU7%bVK6n0oI9Fke1kmwf!f^$aXSzX#*nYDu8ng^9z&g<eiG8YnM9(OQd#u0v~}BkIQ1iA`>)jI`bJ}~rDXc5a;qHm_QbbXow1Xc+b{j<nLYj^@to*bQG70hj<aAW2BGZcYJOW@=@Qo<)rgT6#P+JgLjNe|%4*Be$-cE*JU(ZXE@R1^C9to~`#W0`l(kj)k$m`ZccZp67V^{501#nDs{lMKVdR@!-C5y+bZNE3FgWV<Sz{*K+(E;cmOs3giQ3VtigtNU6rpfu1he<H?hI?v=aH6FZi`Su_QTDdi>OR4bK`XbCHX|uS1Gw8V<_NSm*oyilS;0rq)E>YpPbhuMIe4z(KDzSY{`9`Y}k`ZkdgA0k_gSTS0!S@4^jZ&B;dcK0Q9vOVUxSlxW$gl`dJOi!uqsJkSeP(-)wr*GsY$_KMd3&6I1Bv(Kzqp_9F6XU#!(_t7oA8k?GRW;);l_VnAc#%20*A03|Ir&9rj5{$MAYxv(tmX$H&5`*m0ZH^lT_Ag4k_VXpmEAfglU!^tCgSAr|SjGMA^aQis&`(tjY{bf%ghM7)KK!vc7RW?_hj}s&G!0by6uPM4iS24I`yf6%c<q~;;(Ee8u7lcHdq^x&@s=~~n&?|n<!b9KR(}6Kxj>$$(?@ftf9O_=Ulvye-1Le-zJ`(}3LHcEM=dt>Jf&SOoa`1?sL0<=6abf2T!sQbZLL4Q*`*Ke|IfXW{5iqnLBG|~2i~KFmH7T(7G?iXppGVSzcDu0AwC~zf*48DP7H0KVJ&m5vC8s?P(&W-sKW3}5u{hYS<|G2NF97zIG!vky*zL~>5Hfc6PAQWFgj*Gi0WSbA04)I4DF%W=0tEn#V0hj6v#+|kwj~dpbJPO{VOi#e@zaW4i(Iid94d-DZ=GUl><)*K5s3p2W}fp}M33DZ2?=Mp(x&#xBy+18|3W$)gElLqV}z^O4t5{|RXSos6#USqA;hyAoUx0MYt4K-mW87}ay*kAevy2xzJ#4`9d-1s%_L2WVi4Ov2n$6l$O_)jpv$F8+N{W@nmeQkCR~Z#2!AF_Ok{<5juV0ohC+*6sncB+3%N~#Bd9Xv&?cqj;y?spaF%3=STZ6aa(Z%zNKR860tJK+MF<iQ0TCDhA&Q8|h=_=>=7TzrO7SpRJsKOhbTMazJ6njCrWY1&O4~nuz}~Q3QCjsBGQ8<)R~CM#jXw$f0Ako|YvInY!`gJE%dJ<^jSCYLA!uPYh+78AQtcPEWXCG56^#KC)3gn)5GqaKZ->xU?Q%OLKmO+L&2Uuh!j1qJuudV;=UgcV8oJc^VKn8n22#5x)y`a@kYh_|sM=fW=Cl)pRwo%lg0WOMz)ZF&=qu;QRc30M-TJ@uUyWGGmeRO-U7SL(!;k990q7nYkYIFz%e7t4B-`B_v$%}A1E6ey6T&ne;#^etL@fiGQ;P1tkoBT-rkN_QQ$6NOM%wvLnu)Wz#?|L<de-=*@I7?4*8EsY&W>oBKVwpNT`}wn&gTHVd2n!h{x~l>jrobLnSzxGrqWHZ*8UA`#*SB+oG5;tBccat09O#wO$Q);NXnXe^c#G6?5QaF3Bf=mlQzY#04J>ZaFjD0Te4y&K&fbbDI*o5@N{2S#~e2g7k4FzNxY_1|5$+;%Z+whBP>oW*!0SxK>rEztMSAYqo5DFMpM37Z)J(O6#7PU*Ih_HMbtP-OTI4^dfgfR25u&8^2NF4%|CD)9oz8;6ht!Mc8=Y%UyKABRj!ge>1>1w`lI#Ou9WaVVbF~uFc5yeq}DF`X-Cf!O3`!zC7Bc<6$V!}jjnK1+7PnMiu^z0Ln?Iv1rc)epi+bt+Do~PV%Ic4*7=jpVj%x}h^)B=@1zfA^fKL9VXVOe0tmo|q6?S}8FT3d;<}65i{v1J^{iPhm%GpnMSL|;H8pSdh78l}`{7IV0@p~rzXIUSWmRB4RS;GQ@1i<-_<W+z7qv;y>l`CODx9W5@q-5Cv<Xyg^2IW7Tkwe~1iao<ixLzP8K)qUUmwd@NY?V0kN4;sFkASFESg%p5H0X!Hq4H{r6fk8R7X^I0zk=_;2Hr{W0<J(>6CH5IPufUdg0-qM0Btq$G+Iz1&(|fiM#E&olDSwf!}h2J4L40@O7Mwq=AX4X?~O5ROm^qnK=Q60$|;eXP1-d6A+bb8)3316=YR^PghxC620amG5HZ;S3+N$%ow+8M)OerC*bJO*Ox-@RkcMN1`g*!oKUqgIriAoCdZ_$%0@uItx$1Wk2uybCWx*F)<%vL&;?MUAgor!ovuraX496NtK2^-FE-a5PsBp}8Hc52rwtD#6%wn+<E8V|6(|oA+J>g^f6ymC(Ft(cg$;G>a^`N>VeIV$a#a?Ry4M%?T}2+_{bnd*N<&|}5>)3Gn}$Qx82)Jch@s2t*U6om;-WXxAtY3lA#%ihCbvH@)h`gpt%$JJ7n7OYjXW2mU}VK<XD|raLfE1nXere@Pvkz<h_d<O5UQ;;vk=3%+**P=<GbI$fL_`eM`R*Tu<mVQs+m<C=h1Osw9u-WjLz|hO&RvZO`n6cHWQ=_TSRfI)aEdB=sQ3evjVdQbK^M!h!0XsH}jdOie_T-uN}=o#9uiI8DPT?l;Ll{qC&*&%2Qpkb1D)IZA%B8pmf`z*Q0Fa!*EF9&|?DwPf0cdOfVr&u&4!j@-2}miMHlfZJenJU9cW<&uH0rE-*ax`^V|I<jsK{Vl%HCuK$5XW>LR02z>GBvq2fy1J>5gL=qgv3KhFDfF_JHi^S{$ZL$Dnzla@BO_DZH37|9of0sZ;ry*LGT)Amy30hZT#VlKEfB<&@bO6&?Ab@5mtg3#&d;<f92Fi$OR9CqwbKhOjjJt{|37eQX1yzb$;TBSqEX+QyxY#<y|H6uHy8gs6F<ewJt-@p)`@KGLrC8A$5HV(`!xat-zOg!ZJY#cIJKZ~TMkCi|2a9f<->)jYlT1yEAdaZKEh(<l*K_Njx!#zFVH3q3`EDJeXDY@XF+PqR5)Hjv_6Fz9UPH6L@r!cZt)n<-84G=mOwUYEDBBc!zTra|tadp3@JmlVby*fPH!{>4)-aNMZS@Atq8%NBF1#X3$L>tDBF}U<GRMEdn-UIr+OpESO{GmGg?B3}OrG9v`Qxp~0jID|7iwKZF>`A7F;g*9oNnKYiKjc-_3Sd9I_mkE_FO)T<F%~ow|ixjL}tid#oAjW86_KeufG{9vRRU?=XJ6oPe+7P_X<zO`qRoOXGoPW9_xnbKcX_kX;^QRh%b`)Gjg@gte6)es`xotbyBuX3lSVBNMLX%1PoB%;n89t!h?l{00KY;gpq)NJb19+Zbcpp3<MY!aDak^0tOHmI8ey6=p0TE#7x!E=V<<86>$t0jG@7!$8uTxl2BhYigt0|SCz21>4hjlfqEJGRL@a0cqImHI*}<%dKbG)T7*-h$rOE9kOndOiHnlHs#rCI^d>*cYTB_<s<g<^-N<7Wh>fT;c1~LZ0to;!!T<~kp9-U~pkT6y4Kk+(#K4D@j+cav!%D%CC|n2wg@6Dc01*Hf9wIS@1R#WBpu0l=nwJ;<*_4O-XRX*3s*qN}EDCtr{*#a^_<BI9>+r=8>PSj}9QNN$AnMz3Z;x_!X~VRi9(1{64z~IY1KJ+tw@Oshu+9wzp^ozE7nxE6Fqe&9sG)uvJJq53DObqe{g5*$XNQJ;#It$MWCcj~RXI1xqx)jz%7*E_+QSM>ve^pPspw1=8->^8yynpfH|EoY;~V%h)G$15dkM2v#bvD|S#g#>t6G%@ZOSN0@MtU5aTw5(`eNx+22*Pb%lWq;PUiIGoKv2JRsJtk)^6IJ@ANwq5(~CHY+XGxsW0l1s+jK_)kRP)*e4qmAuAMc-peuzVb*G}No2|M(<@PkxR-2aQl)Hwg(>16QPcM`s)1D4XllgmX?tX_)G4UQ`GHfOr?AHmV69}QYZX+iDCBt^*|$isS$$bOPEYu-c8$%q7v`NC8w88#c}#{(wnMXjb;B$%G1=^aFot6u&oliEBUZ~UKJr}6f|3pN0j`+WriPS=ILGvvw0yMuw+P^8w5n82xDEceM1#t%LB&8s9)Cs}<Z`xzE_~vFVRbuunf?QM>N-ncz0znlTuICKDs68~ZH<4W>`|bU61X0hXM*zT$9Zoey8H&D82-N<JlZT5HiPOxGf-v;MH#0LvK9b|b>mO7%JcT{kM42c-=td-^Frq*<2j({WGVJ+DIX(^Fk(}Ph9qpu0ft_g$r)|(S`xhdGh$ts#oz{GxN`3*!ebRQaI2~42E9%=?<_h#%{&LfT(ba0x7i~2QI(%u`?sdDCuooFP8F+k+bxnL9Kno&F63f^xuP3kv@+2g02^gBMuS&=D8*EGVrp#OjxGzDTy@71v^sy!nZPZ(yyRyLLEgcf*Q#9ww$vmFB+y4dygHNvSzDh@*ns3HpBBNflXR?>WKSIv1gX(t{x=D?T~dBfxz8_-Vtp)S&|E|g>a3@%SS{t<n3riTBPC(|fV|m;nwO>1Mu%>y1PCihfOw0ZrNtieroK^}y?iJw|8$o0kWKHyX9uuKw@tU=)6{$%&e7`u5iXVa)r}Ba5<|0El<beus7)as#;7=o?^{A{G;~3)#+ET0Iv=YN{y_;r$kZ?;-CF=r@L@VK1KP$f4~7J8W38L^?cf&VVDFj>i{)C~`r+JsqBuu3n;eT-MfdXvD&YJGZyCT)rWkpu8}*lUGqfr%MfQ{8Ow-NKhlvGSP5=I*(kGT)X=zr=6|V|L$yFm?5nCX#Jx+1RN_ikGj8hZ~$DEVrgfx960L?t|;b-H1_e=&vz*LWOKn5$9R|4j{GlqDWPx20#dhX6CQdUmvZtaM{K_G^f$8xlSj6b9V)Q=M@yV1-%t4^fhhUXXgafV<@dH!g0d8he%IO$l%h&Lp-ft)4<(M7U7*{xVu1Lequ87o%<nLH6mwhD2^nC!LKkOediB%@ZkvygS0QVBxo#_UIf-f{5U<Pn_BjsAmGh!`z3crf<$%2M=~5_b>Aby{u0ZeYCb%SgvE2@OrPozRms+L7hmxYfx$rjbWkstXXD2`H>k19Wh6ZC(lq)}jO&d>|nDO<}TSFyc%ij-<4;q5J<v5|%!lgD*Iod3=I59P69r7Eu6cmLd%we<uRo5JRVKm?9#K%_J>+VPYxyyPo*uM|Ng3pm8E}zru(kGhx2JVMpNK2hXd9&Z(I1`j4uM`aiHP6R@qntmF;-?c)3ihy*=|U84=@>un5rx1sXLX;Oq*XyZ(tQMsqgUqk;ejNYs^8r}$u@rV}D;_NL4@tAeNU;V*R1Wa{EEeqA9A+^WNl#ch2D6X(5f%|O!xS2lXMvU{0@rxnl4cUV1_sE5mxNGo_XaK(|^?IwvP4LN^_McZl4HCo9Jw(oRzN9aU8!&qG02#8cAw|{L9k8t;41|qARo8_QaWj1cpvPBGKOZdpCDhN9mZ`YyAshXk0q86*foYbX87`-JX&C385Q|)jKYg;#{R2%*1Lr%&WC^h^&OyFvFN5R@$hI|^nJGm{;cD&lizZ_9{fpk#0gR|@f)^(nt4r^hKZsjjyFyI-s$s7}Ux0$Y(rF&VHn0lCT<SiGb95C~>oT|<z+JdxctZoY(@t>XJmM#9*E!<d=0!kBR|gyK_6*kXN~Bu5`m7Sji6lr=L2??yNlOTKOK|@5%wdK-^OF_+dRj=8^`V>WmYh)ok-)kvaSrwPpysM>$=YqY=bX3X`yMagR7=<uUqB>h9Cok``zlRSexkA>!LhMrA1{(iuYGZ|Z{yNhLIj@Z7}xnOhuH%&tr?UE^VTFq^wt0)wsK{ws0h(f)p?lC^|+NLSj9AT&#^HTCRahWAwG9g2E-SO?m6R*KngRPSKZ4q>m`+|8j#UmKZz!2ajC-O6Hv1|$7kIUM>~U@x+b*REEj2L+kkAaET1M4If5<z8loC(Apmi9?r&z3@#fxZQBZ<uD-t$W1FFv#Qy(+lr!b>e7i<Z2-OGz@Ia-L}-#lNKqdW-4Sr>>aRHse5*Xlf7PUMsN$AA`BP!6**AQpv1y>~V`lU1NabKqWPyi!>iXb{_bf23>MHtZgPo0?z3G$li%WFE5^e&{oT1D3B*YS_AhN=T2nwXj7{y(r0!g<>T#IAQM8sV17yTn`W72V<oX3zdC($<Oa#8U`@i7s!p^LW=o{&<E2&e=C3;C4xk-j)9{;@3T#Mwzqx8xOJ8G>ptcP_BkB1U8}zNY?lmhogFP{p^jhhPRqgCTVtz>D~A)7vy%GDxk=5of+}0n*{9$loEg#E^WZcRsQ<Tjpjr|xB4~3lU?2#Y67!G0CBWDOA|ZhWLY}>`T|sb|7C~}&b24&4m>1rQXx2<}J6>QsWfD)PHrn~Nw_ZK&dafxM@(C4^LxfGMSv$s&UFkHhEvV+92N4nF>8`~t>c_&G3Lxa9<2*0bDve=j$q1y9-2v|+WpdgqFD;UmtWwvjE{Va>*^C`&B^*eElJx(S6^!)s&f#cRwRVYrvDoR-H{V5id~v+F5QyABThyLPn@Ov^9h;F6vQ$fRDxFXU1r7^f1gH$v2~7WJ^Iz~t<BS03qzMmdpJg-qY$c`15$t$b9ia};>7X^6uPJj*bThrTz$Zi}M&%;}^QxprbWYZ+yE#_nB}@BAS1#{<Pe-n3MkR$tr!RD*F%mO_ad+oiSlXD)&=vHkOBsG7FuVUR?1BS!OTZuQlo&`?gr^C#wPyM7vN<fSv_D-fG(OpScSUNU{3C^N>k<}ljp4frd`p!VMovlgyFTX45hXJiug&}@72$7MxvV{h#5t+_S6$KyEOg9Y)0<NNps3ZOabK_|14+@A_nA$A;tqs;0h9gbh`);Icsu$r6mPO9adlK7-uijbY!i>yfe%sI1PYN3WuSl%k}E=;N43@WOmbX}CRz&Z&rw?d>p(5JDfSnPaf=Q$E?IY_Y!-sG)Zd;LQa1QnVb>y{@zV@;q%Jam{erYkkbrsg@%L&PX%il)<47i2T+1{;mIbk1xRpLyW;UI%Px(SAPs%e^5z&%TrjF6&eHY+(1A%!=?qCU+?@873uqK$rI%UcX<Kxf)u<+`uYc#NVs#;vUcH$2cgf31k_LsgUk2>5!K3~)p<x@$#6*+DlSq5qHL5OF0in4Xm$Uj>&HGGKpz+s2flX+j-(&2(m<Q>|kzBcC!Ca1lXb<CZb3cJ#<pr|edC)X>CyMPa8FTj0pvdw0+XGx~}Zq4EXelsV?sH0DIS+tmWrol@!cTq`&t>er=HS6%)%WKHIKU`PIH%?U!G3o5E;5Q2l<*)Aho_hQHm8V|I78p_L=qJ)26q5l7hDu_`G&A_R@_{QU!vd`HO%8)QvRJpmz@d<Rs_ew)n3mKtu116YJ(ftV#1w*=wCegDmJs>UV@j<F9b=B3Sv2LK7p%QRk3ftA)zVsS$SL!bRrS3TSViCS5x}$)`bob-)Cpy&V9I)zA!lZ%yA`>;qWwXw(kXSN$K<NRownM?o;+z%EcM?CpEd}i;Pu>6`DC$BYKPdQv@NQDzkDssry8haITY4ZP2gxSAsKCeQEi$lht_A0X=yQ3q{3u+EL<lUZSS>5emC;p_vN*LJUVSMD^=G)@`C0OQOVVVsgn*$Yy`946(2=glCUobuCE;RPdYVnPqj`2FEbp7lSK?U-W~)mlfFTs09ntr&cS>rR4XAEdh<jY#MG>4Qply)B}1xFoD(uT7y>*Q&zAygBOD$)E!U-oxhWoaTy6lMpsU>6+uli27Dj?GcFFk3JD9xZeX*V|`0gRKvTbWr`=Io?b-*OZI<H`Q@#*jU<f%=#HW}4ioNBxN`}lG2I`NTKl!c&0X}=-9xIC}H{8$JsKvr4|dTn)?vSm-kKr3cK=6;_yI^rzu=$kN7w#1q>#UPQq3QDH_Z7*lwSzkZ>e4r&Z5?JAqX@`*(=B8Z+ImwU-V@Vg<v5q(tWU@qZYsNv;PKNRCsPGqDi{X!vnbMX-ILlrwIUBzI$+zR@O@`)7xy`rpHZ3GPDf<i0rDerH5+$^~vvspwLoxYr%?H+(H_q@15#z!g6-mlVVCVY4vcC2j8b<Z%EYRb40LczV0Q07UKi#^ow(|sRCq_tMy>kR#s5tbfQJGd^d4E-Tx7VmcpIp=#Vi63mR1YMCppY$w(B={^@v0jFLg~DS%8l?V>%0j}(6?I8jFe3hl6ddS29nP_e`Uum7|Z`pP<UTR%v`^axx^7QtNYd_0JIue=wQbx9*zOeD<X|+^_7Qk>nz|Csu?>@_a)_ZEE%8#O|6!FE4sfMJ*}2)81uM<ai{toBU=1g9Jd4n5@v0xoY_2Z`VVAkGCBCH028+87HEu$g99;VphA<O=^`y(7Y-HRmfyGpr#|87=-5tm=*L>oS_i_WaTR_Kr>?IElP!2(&~oe3E}~8@D6IVWKo-Cgzth+_XLtKl+bHH7`3hWHV-M4)5z@vQCxPzp+B+Y|@N3HQ($%ikaQCh*!~wS!K*HE(7l}2b?#)w=-JlyVF&^r98sCjjB}G(3I?Q|5lJH9kOpn>@N8!}Ai^F&BNR3Sh)VRqRlOizeP0Xh+Y^{^7g8-3gn=qs<ACR!z&Bn1DFbk|+AcD(cb`xjc#bQQXf>kXRMM}4E(H#M-jFO@!F$B_YM;2eI)5MchZkKqPE*9*zCF=pbhL|^)6-$;4V`rDBOoWx=`HZlLb^PDyD?E3d@HFcBtN_=2u~i2sk|qDR08t=9Z!s<0a6}o*1oO>Eb-}>Zv)Wf?|7XB#ouuMg1`1n_M!wf3W-m$xc$GjeYrK+5AjmmOO18S(G6lr@T>`$vygCFk;qQd?R+$sQ3Ug_W`y435MxP`YnM2UB=B)5-lJ!q8F9}Q3X2<ksax!{E^D&$=q@}?4Rbkk;s+#}>LG8KVzYA(@0cjq5I61SQ0%EvQ3ISf$lRe?_tW;e$Ir{(Iw&%q(w_wl<(OdfONx)t=z?Y0?qoWy_lu}2ZWZ?HHx!3*0Am*3y4X}kPA?E~QfrW%w!59Pm_x%WPwgV#6GcI{l8xEm047i0|*2~c7V>PY8pk704p+Chml|5~q@SRFF6xT|krv`JR4qMpee3^2_?X+_W^ptL@^l2M7l@!!`1<U;TnW9D(0a!M+2X5wnuEP))NV&2tVB0|k(PJB$Q{SN4!v!<06LXWqDs`#gF6{Q_mEGgVr!%iN{@|P5TTd(Ms_azz=T_^C-U*z28&Kie1behaX=VVLOUjhj*c~*MdpDp`_}tKPsg=wD@aF(}UfZtZ2wHYO=i6-s%z#Z!Wnt-dqMWxim{Qk(_z9wY#}$3QOwxp=EE4uY5WmcikzLd^hK=p0j&QxOb|dxhwKcLjA+$0!Nj{Yib~gO-pQxta?D4iKEJH`b^>I%smV%ZgDUo%6>l}D$oJx2JdM6wh&L(DZ8vbIReQgM)sij+;r)HJ*ntg-aIv|IE{yW~F^%hpi62g<voT&Xa?tJKNJ=9X_u1k??ZCONO^o7+}ClI}NvtK~mku2Cf4TZ^REfT}lI&dQUdlC^R+}hISPi_FOuih(VA6f|m$8)qj#2q6rJZ2@Bo7eU*9&ff{sG7STCD_^^7(%0PwaNtk_R3q~X}J+(P&O<ZLfl99Nw_aDR}TrPYDb)M#eB=BS>x~2CH%OD=CHCC&;JE_@iszuE0gV#Oi*-$_^Un#4$?+pYe2&%5SrdL<;}Migp-#lwJ`*qDtuNM%OW_HFHWa;`;!k+$%OBJ-HPoZ1R#{Pg`vf=TFNW4C7ANfvmrP6As%h-QMn>dI`pN&-u5vep%<+T$i|QU$z)D=J^bIi5&&o{VUYs0S$KOGfilR4BRvX6skN}WMt}w&{8IEsbKR&4Y0Xzmz^c95eT!ZtjhQ$Ez+IZx49qSZMUbm3NNe*x%gBoKAv(V_qRbAv8a3n^)Hj`(q1w+`_hcizJ@%w>&xWsyA_|eF(WQM=QTe(-1y2D!r|EfIbrM32ZqHc?ISbi5iX8-<d9QSV{VnOI$m5JrAruBUVN%rBIJXZd$d?#PYn>qrb-fnfeF`qVV=HDDKya%#4!_j+Ti_h^fiA8;sJ&{@u4QyG&1r#2Ai)KFqQIFDsmG`kvlXW+DT>tBYUP-K!tDb3",563288),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",47618},{"Guards",16821},{"Convoy",11461},{"Atlas",25206},{"Heist",44655},{"Showroom",20155},{"Yard",14136},{"Market",33938},{"Gang",35085},{"Perks",14514},{"Aurora",9288},{"Winter",15045},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",24388},{"Region",57655},{"Dynamics",27658},{"Geometry",151880},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52803},{"Venues",15809},{"Midtown",100080},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",89424},{"Mix",24144},{"Display",29414},{"Force",31563},{"Cops",25333},{"Teller",19676},{"Life",49895},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",114361},{"Radio",14955},{"Guns",39183},{"Boom",14919},{"Lamps",6068},{"Roll",6068},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",92446},{"Skies",16472},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10349},{"CabinData",56666},{"Cabin",46393},{"Chase",50296},{"Rivals",3109},{"Career",67473},{"Phone",67502},{"Rise",10341},{"Works",39145},{"Auction",20758},{"RoomsData",44402},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
local serverOK,serverErr
do local game,script,require=ServerGame,REAL:GetService("ServerScriptService").Apex.Server,requirer(ServerGame)
serverOK,serverErr=xpcall(function()

local Players=game:GetService("Players")
local store=game:GetService("ReplicatedStorage"):WaitForChild("Apex")
local net=store:WaitForChild("Drivers")
local R=require(store:WaitForChild("Region"))
local Boutique=require(store:WaitForChild("Boutique"))
local exhibit=workspace:FindFirstChild("Exhibit")
if exhibit then exhibit:Destroy()end
workspace:SetAttribute("DayEpoch",workspace:GetServerTimeNow()-6.4*60)
local last={}
local carAt,carStamp,carBearing,damageAt={},{},{},{}
local db,changed,pending
changed,pending={},{}
pcall(function()db=game:GetService("DataStoreService"):GetDataStore("NYDVideo_1")end)
local function validPrefs(n)
return type(n)=="number"and n%1==0 and n>=0 and n<500000 and string.match(string.format("%06d",n),"^[0-4][01][0-2][1-3][1-5][1-5]$")~=nil
end
local function flush(p)
local n=changed[p]
if db and n then
local ok=pcall(function()db:SetAsync(tostring(p.UserId),n)end)
if ok and changed[p]==n then changed[p]=nil end
end
end
local function park(character)
local root=character:WaitForChild("HumanoidRootPart",15)
if not root then return end
root.Anchored=true
root.CFrame=CFrame.new(0,-121,0)
local human=character:FindFirstChildOfClass("Humanoid")
if human then human.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None end
end
local function join(player)
if db then task.spawn(function()
local ok,n=pcall(function()return db:GetAsync(tostring(player.UserId))end)
if ok and validPrefs(n)and not changed[player]and player.Parent then player:SetAttribute("NYD_Video",n)end
end)end
player.CharacterAdded:Connect(park)
if player.Character then task.spawn(park,player.Character)end
end
task.spawn(function()require(store:WaitForChild("Midtown")).loadCityKit()end)
local VXR_ASSET_ID=71720379915026 
local CAR_ASSETS={ 
{"civic_v3",82862205562321},{"e46_v3",112321609286530},{"challenger_v3",116080640027209},{"porsche911_v3",85252807530005},
{"gclass_v3",91623044413628},{"wraith_v3",133667030597481},
{"taxi_t3",106885601951009,76538950066650},{"corolla_t3",110781600757080},{"gourami_t3",108773174079810},{"gclass_t3",71737591111715},
{"sprinter_t3",89368736876977},{"eurovan_t3",74704063704278},{"police_t3",102330280007088,124277218124135},
{"r63_sirocco_v3",85508825399474},{"r63_velaro_v3",94910244188112}, 
{"coupe_v3",116432893882800},{"iron_v3",116642714159329},{"lt80_t3",122388115410516},{"sw80_t3",76960100584512},
{"urban_t3",100658772454668},{"lb85_t3",108991830147542},{"cq89_t3",75301856154489},
{"asti_v3",131159107768452},
{"canyon_v3",108605313459166},
{"phoenix_v3",113487691575890},
{"rod_v3",117950255861779},
{"saba_v3",120765398698151},
{"tozzo_v3",92949623586598},
{"zhiga_v3",85743566591654},
{"carter_t3",116643469162594},
{"chapman_t3",70504027396228},
{"illinois_t3",101484760155374},
{"kiri_t3",102941475789177},
{"lct_t3",117777501079158},
{"murphy_t3",71843190566749},
{"negot_t3",123425639811103},
{"police97_t3",121996684561384},
{"taxi90_t3",80135179598850},
{"travel_t3",138879300286997},
{"trinity_t3",115256508783002},
{"ace_t3",137199708812648},
{"alamo_t3",105975530190104},
{"ambul_t3",106487982449059},
{"kirir_v3",121849561342820},
{"sialia_t3",126072590388824},
{"vantor_v3",117793267087778},
{"kaveria_v3",77624891592646},
{"regent_v3",83704358779874},
{"maywald_v3",86630857656368},{"hai_v3",108089482077953},{"sonder_v3",99176009620482},{"kaban_v3",116432433960074},{"suprema_v3",77628996995264}, 
{"spectra_v3",132545998687340},
{"aervelto_v3",71115197709801},
{"serafina_v3",133954658790542},
{"valor_v3",95349300600807},
{"torvane_v3",81590591234816},
{"taxi_lod",100653356966329},{"gourami_lod",118850934722749},
{"puck_v3",84645062368667},{"puck_t3",70998231222529},
{"kasten_v3",100771786350352},{"kasten_t3",118507241477369},
{"stamm_v3",126099077597107},{"stamm_t3",132530776949418},
{"lord_v3",75949447459073},{"lord_t3",134333636298854},
{"treff_v3",134132042869070},{"treff_t3",133793338969762},
{"funfer_v3",113503418837218},{"funfer_t3",72727572776793},
{"sek_v3",112311425013659},{"sek_t3",72488774990353},
{"evo30_v3",118981452664983},{"evo30_t3",128916967974115},
{"bastion_v3",104429350578300},{"bastion_t3",100206898831469},{"btr_v3",94746701368135},{"btr_t3",112963829106408},
{"bolide_v3",84413552283449},{"bolide_t3",118621280822007},
{"ramp_v3",75685831042695},{"ramp_t3",128941276401834},
{"gun_baton",88602805043043},{"gun_chainsaw",82978143598373}}
local CABIN_ASSETS={
{"cab_hai",107095390712174},{"cab_kaban",80660952078214},{"cab_maywald",140693763028005},{"cab_sonder",77273146623242},{"cab_suprema",102630712020487},{"cab_kanzo",92145131054638},{"cab_ironvale",81086833361816},
{"cab_braunhof",82132736361804},{"cab_rampart",80099061750257},{"cab_miravo",81852106372965},{"cab_zuffen",134874937682043},{"cab_gelande",79428565087500},{"cab_sovereign",84095264557415},{"cab_vantor",131596442143230},
{"cab_regent",71225949679157},{"cab_serafina",136943183396565},{"cab_valor",122011599463660},{"cab_torvane",130920255101757},{"cab_kaveria",118844076051048},{"cab_aervelto",115156774491707},{"cab_spectra",136929408899622},
{"cab_taxi",140001348063114},{"cab_corolla",127139580081220},{"cab_sprinter",92896559420833},{"cab_eurovan",83424096442506},{"cab_gourami",129104825674976},{"cab_police",93973725033420},{"cab_lt80",98054237132968},
{"cab_sw80",116342543198599},{"cab_urban",117231627414468},{"cab_lb85",139407524184433},{"cab_cq89",96499182587575},{"cab_taxi90",133701872060480},{"cab_alamo",135141247728650},{"cab_carter",122046481481182},
{"cab_illinois",134761510307623},{"cab_murphy",113042586063871},{"cab_kiri",122629642785323},{"cab_sialia",110108499624276},{"cab_trinity",98003510568769},{"cab_negot",118311029735678},{"cab_chapman",80091906236598},
{"cab_ace",117717188400454},{"cab_ambul",94018149774780},{"cab_travel",97186480276457},{"cab_lct",101085981122711},{"cab_police97",91023901958949},{"cab_saba",132802444043856},{"cab_phoenix",102550042828597},
{"cab_asti",82696892522078},{"cab_tozzo",101665744889293},{"cab_kirir",129236999347188},{"cab_rod",129437962338681},{"cab_canyon",112899511802737},{"cab_bastion",100310749874872},{"cab_puck",94946794031702},{"cab_kasten",112042969162574},{"cab_stamm",112736892149945},{"cab_lord",96901247509524},{"cab_treff",117954197443720},{"cab_funfer",123170913039840},{"cab_sek",90330539896830},{"cab_evo30",133353168102389},
{"cab_bolide",87163132401822},
{"cab_zhiga",125367391851866},
}
for i,a in ipairs(require(store:WaitForChild("Rooms")).ASSETS)do table.insert(CABIN_ASSETS,i,a)end 
if VXR_ASSET_ID>0 then
for i,a in ipairs(CAR_ASSETS)do if a[1]=="r63_velaro_v3"then
table.insert(CAR_ASSETS,i+1,{"r64_vxr_v3",VXR_ASSET_ID})break
end end
end
local SIROCCO_ENGINE_ID=107009182757896 
if SIROCCO_ENGINE_ID>0 then
for i,a in ipairs(CAR_ASSETS)do if a[1]=="r63_sirocco_v3"then
table.insert(CAR_ASSETS,i,{"r65_sirocco_engine_v1",SIROCCO_ENGINE_ID})break
end end
end
local Force=require(store:WaitForChild("Force"))
for _,a in ipairs(Force.assets)do CAR_ASSETS[#CAR_ASSETS+1]=a end
CAR_ASSETS[#CAR_ASSETS+1]={"r69_jet",136758512464517}
for _,a in ipairs(require(store:WaitForChild("Copter")).assets)do CAR_ASSETS[#CAR_ASSETS+1]=a end
for _,a in ipairs(require(store:WaitForChild("Guns")).ASSETS)do CAR_ASSETS[#CAR_ASSETS+1]=a end
local Winter=require(store:WaitForChild("Winter"))if workspace:GetAttribute("NYDWinter")==nil then workspace:SetAttribute("NYDWinter",Winter.on())end 
for i,a in ipairs(Winter.assets(workspace:GetAttribute("NYDWinter")))do table.insert(CAR_ASSETS,1+i,a)end
local fashionN=0
for _,a in ipairs(Boutique.ASSETS)do if a[2]>0 then fashionN+=1 table.insert(CAR_ASSETS,1+fashionN,a)end end
local shelf=Instance.new("Folder")
shelf.Name="NYDAssets"
shelf:SetAttribute("FashionReady",fashionN==0)
shelf.Parent=game:GetService("ReplicatedStorage")
task.spawn(function()
local insert=game:GetService("InsertService")
local fetched,nextUp={},0
for _=1,6 do task.spawn(function()
while nextUp<#CAR_ASSETS do
nextUp+=1 local k=nextUp
local ok,res
for try=1,3 do
ok,res=pcall(function()return insert:LoadAsset(CAR_ASSETS[k][2])end)
if ok then break end
task.wait(try*1.5)
end
local fallback=CAR_ASSETS[k][3]
if not ok and type(fallback)=="number"and(CAR_ASSETS[k][1]=="taxi_t3"or CAR_ASSETS[k][1]=="police_t3")then
ok,res=pcall(function()return insert:LoadAsset(fallback)end)
if ok then CAR_ASSETS[k][2]=fallback end
end
fetched[k]={ok,res}
end
end)end
for k,entry in ipairs(CAR_ASSETS)do
local name,id=entry[1],entry[2]
while not fetched[k]do task.wait()end
id=entry[2]
local ok,res=fetched[k][1],fetched[k][2]
fetched[k]={}
if ok and res then
local model=res
local inner=res:GetChildren()
if#inner==1 and inner[1]:IsA("Model")then model=inner[1]model.Parent=nil res:Destroy()end
model.Name=name
if name:match("_v3$")or name:match("_t3$")or name=="r65_sirocco_engine_v1"then
local ref
for _,d in ipairs(model:GetDescendants())do if d:IsA("BasePart")and d.Name:find("REF",1,true)then ref=d break end end
local k=(ref and ref.Size.X>0)and .2/ref.Size.X or 1
local margin=3.7/k
for _,part in ipairs(model:GetDescendants())do
if part:IsA("MeshPart")and part.Name:match("^[SQO]")then
local half=part.Size/2+Vector3.new(margin,margin,margin)
for _,b in ipairs(part:GetDescendants())do
if b:IsA("Bone")and#b:GetChildren()==0 then
local ok,rel=pcall(function()return part.CFrame:PointToObjectSpace(b.WorldPosition)end)
if ok and(math.abs(rel.X)>half.X or math.abs(rel.Y)>half.Y or math.abs(rel.Z)>half.Z)then b:Destroy()end
end
end
end
end
end
local bones,boned,meshes=0,0,0
for _,d in ipairs(model:GetDescendants())do
if d:IsA("BasePart")then d.Anchored=true d.CanCollide=false d.CanTouch=false d.CanQuery=false end
if d:IsA("MeshPart")then
if not name:match("_t3$")and not name:match("^r6[89]_")and not name:match("^r7%d_")then pcall(function()d.RenderFidelity=Enum.RenderFidelity.Precise end)end
meshes=meshes+1
local n=0
for _,b in ipairs(d:GetDescendants())do if b:IsA("Bone")then n=n+1 end end
bones=bones+n
if n>0 then boned=boned+1 end
end
end
model:SetAttribute("Bones",bones)model:SetAttribute("BonedParts",boned)model:SetAttribute("MeshParts",meshes)model:SetAttribute("ImportedAssetId",id)
if name:match("_v3$")or name:match("_t3$")or name=="r65_sirocco_engine_v1"then print("[NYD] asset",name,"meshes",meshes,"boned",boned,"bones",bones)end
if name:match("^fashion_watch_")then
local ref=nil local cubes={}local names={}
for _,d in ipairs(model:GetDescendants())do if d:IsA("BasePart")then
if d.Name:find("REF",1,true)then ref=d end
if d:IsA("MeshPart")then
names[#names+1]=d.Name.."="..tostring(d.Size)
if(d.Name=="Cube.001"or d.Name=="Cube001"or d.Name=="Cube_001")and d.Size.X>0
and math.abs(d.Size.X-d.Size.Y)<=d.Size.X*.02 and math.abs(d.Size.X-d.Size.Z)<=d.Size.X*.02 then
cubes[#cubes+1]=d
end
end
end end
if not ref and#cubes==1 then
ref=cubes[1]print("[NYD] fashion normalized imported REF",name,ref.Name,tostring(ref.Size))
ref.Name="REF"
end
if not ref then warn("[NYD] fashion reference missing",name,table.concat(names," | "))end
print("[NYD] fashion source",name,id,"meshes",meshes,"REF",ref~=nil)
end
model.Parent=shelf
else
warn("NYD asset",name,id,res)
end
if fashionN>0 and k==1+fashionN then
shelf:SetAttribute("FashionReady",true)
print("[NYD] fashion queue completed")
end
end
shelf:SetAttribute("Ready",true)
local nextCabin=0
for _=1,4 do task.spawn(function()
while nextCabin<#CABIN_ASSETS do
nextCabin+=1 local entry=CABIN_ASSETS[nextCabin]
if entry[2]~=0 then
local ok,res
for try=1,3 do ok,res=pcall(function()return insert:LoadAsset(entry[2])end)if ok then break end task.wait(try*2)end
if ok and res then
local model=res
local inner=res:GetChildren()
if#inner==1 and inner[1]:IsA("Model")then model=inner[1]model.Parent=nil res:Destroy()end
model.Name=entry[1]
model:SetAttribute("Parts",#model:GetDescendants()) 
for _,d in ipairs(model:GetDescendants())do
if d:IsA("BasePart")then d.Anchored=true d.CanCollide=false d.CanTouch=false d.CanQuery=false d.CastShadow=false end
if d:IsA("MeshPart")then pcall(function()d.RenderFidelity=Enum.RenderFidelity.Precise end)end
end
model.Parent=shelf
else warn("NYD cabin",entry[1],res)end
end
end
end)end
end)
local HttpService=game:GetService("HttpService")
local PRICES={kanzo=0,braunhof=45000,rampart=65000,zuffen=140000,loft=25000,studio=0,penthouse=150000,
hudson=280000,park432=350000,chrysler=420000,empire=600000,parktower=900000, 
smg=3500,shotgun=5000,rifle=9000,ak=11000}
local WEAPONS={
pistol={title="Glock 17",damage=30,rate=.15,mag=17,reserve=68,reload=1.6,spread=.011,range=270,speed=1340,zero=90,kick=.018},
makarov={title="ПМ",damage=28,rate=.17,mag=8,reserve=56,reload=1.6,spread=.013,range=230,speed=1130,zero=90,kick=.020,price=900},
m1911={title="Colt M1911",damage=46,rate=.2,mag=7,reserve=49,reload=1.7,spread=.012,range=260,speed=900,zero=90,kick=.030,price=2200},
snub={title="Colt Python .357",damage=82,rate=.42,mag=6,reserve=24,reload=2.45,spread=.010,range=340,speed=1580,zero=90,kick=.052,price=4200},
taser={title="Taser X26",taser=true,damage=0,rate=1.6,mag=1,reserve=20,reload=1.9,spread=.002,range=38,kick=.01,price=1200},
smg={title="H&K MP5",damage=22,rate=.062,mag=30,reserve=120,reload=2.1,spread=.013,auto=true,range=430,speed=1440,zero=120,kick=.007,price=4500,black=true},
thompson={title="Thompson M1A1",damage=27,rate=.07,mag=30,reserve=120,reload=2.6,spread=.016,auto=true,range=380,speed=1010,zero=120,kick=.012,price=7900,black=true},
shotgun={title="Remington 870",damage=13,rate=.85,mag=7,reserve=35,reload=.55,shells=true,pellets=9,spread=.055,range=165,speed=1450,kick=.05,price=4800},
saiga={title="Сайга-12",damage=12,rate=.28,mag=5,reserve=40,reload=2.5,pellets=9,spread=.06,range=155,speed=1450,kick=.045,price=8000},
rifle={title="M4A1",damage=33,rate=.066,mag=30,reserve=120,reload=2.3,spread=.0048,auto=true,range=1500,speed=3240,zero=360,kick=.010,price=11500,black=true},
ak={title="АК-74",damage=37,rate=.078,mag=30,reserve=120,reload=2.6,spread=.0066,auto=true,range=1400,speed=3240,zero=360,kick=.0135,price=12500,black=true},
tigr={title="СВД",damage=78,rate=.42,mag=10,reserve=40,reload=2.8,spread=.0016,range=2600,speed=2990,zero=900,kick=.034,price=16000,hip=.035},
polar={title="AWM",damage=165,rate=1.25,mag=5,reserve=25,reload=2.6,spread=.0008,range=3400,speed=3290,zero=1500,kick=.048,price=24000,hip=.045},
minigun={title="Миниган",damage=30,rate=.05,mag=250,reserve=500,reload=7.4,spread=.017,auto=true,range=1500,speed=2970,zero=240,kick=.006,price=0,pass="minigun"}, 
belt={title="ПКМ",damage=44,rate=.076,mag=100,reserve=200,reload=6.9,spread=.0095,auto=true,range=1900,speed=2970,zero=360,kick=.017,price=26000,black=true},
grenade={title="Граната Ф-1",damage=125,rate=.9,mag=1,reserve=3,reload=1.05,spread=.02,range=150,kick=.006,price=800,arc=68,radius=15,drop=71,black=true},
six={title="Milkor MGL",damage=115,rate=.5,mag=6,reserve=12,reload=5.8,spread=.012,range=700,kick=.044,price=39000,arc=230,radius=13,drop=36,zero=100,black=true},
rocket={title="РПГ-7",damage=260,rate=1,mag=1,reserve=3,reload=4.2,spread=.007,range=1700,kick=.075,price=31000,arc=430,radius=20,drop=12,zero=150,black=true},
ar15={title="AR-15",damage=33,rate=.13,mag=20,reserve=80,reload=2.2,spread=.0048,range=1500,speed=3240,zero=360,kick=.012,price=7500},
uzi={title="Micro Uzi",damage=18,rate=.052,mag=32,reserve=128,reload=1.8,spread=.02,auto=true,range=320,speed=1250,zero=90,kick=.009,price=3200,black=true},
obrez={title="Обрез",damage=14,rate=.3,mag=2,reserve=30,reload=1.9,pellets=11,spread=.095,range=95,speed=1350,kick=.075,price=2400,black=true},
molotov={title="Коктейль Молотова",damage=30,rate=.9,mag=1,reserve=4,reload=1,spread=.02,range=140,kick=.006,price=350,arc=60,radius=9.5,drop=71,fire=8,black=true},
baton={title="Дубинка",asset="gun_baton",melee=true,damage=40,rate=.55,range=7.5,price=300},
chainsaw={title="Бензопила",asset="gun_chainsaw",melee=true,damage=20,rate=.12,auto=true,range=7,price=4000},
}
local ORDER={"pistol","makarov","m1911","snub","taser","uzi","smg","thompson","shotgun","saiga","obrez","ar15","rifle","ak","tigr","polar","belt","minigun","molotov","grenade","six","rocket","baton","chainsaw"}
local Atelier={}
Atelier.showcaseParking=setmetatable({},{__mode="k"})
Atelier.showcaseIndex=setmetatable({},{__mode="k"})
Atelier.Guns=require(store:WaitForChild("Guns"))
do
local A=Atelier
local Guns=A.Guns
for _,i in ipairs(Boutique.ITEMS)do if i.gear then PRICES[i.id]=i.price end end 
A.limits={molotov=12,grenade=12,rocket=8,six=24,belt=400,minigun=1000}
A.cost={molotov=60,obrez=8,grenade=110,rocket=430,six=185,tigr=18,polar=20,snub=8,shotgun=6,saiga=7,belt=3,minigun=2}
A.ext={}
for kind,w in pairs(WEAPONS)do
if w.price then PRICES[kind]=w.price end
w.pellets=w.pellets or 1
w.limit=A.limits[kind]or(w.reserve or 0)*3
w.pack=w.arc and(kind=="six"and 3 or 1)or w.mag
w.cost=A.cost[kind]or(w.damage>=30 and 4 or 2)
for _,n in pairs(Guns.ROUNDS[kind]or{})do A.ext[kind]=math.max(A.ext[kind]or 0,n)end
end
for id,cost in pairs({felsen=89000,sundra=76000,warden=185000,gelande=175000,sovereign=320000,miravo=95000,ironvale=38000})do PRICES[id]=cost end
function A.fitOf(pr,k)
pr.life=type(pr.life)=="table"and pr.life or{}
local all=type(pr.life.guns)=="table"and pr.life.guns or{}pr.life.guns=all
local f=all[k]
if type(f)~="table"then f={on=k=="tigr"and{opt="pso"}or k=="ar15"and{fur="fsan"}or{},own=k=="tigr"and{pso=true}or k=="ar15"and{fsan=true}or{}}all[k]=f end
if type(f.on)~="table"then f.on={}end if type(f.own)~="table"then f.own={}end
return f
end
function A.tune(pr,k)
local w=table.clone(WEAPONS[k])
if w.melee then return w end
Guns.tune(w,k,Guns.clean(k,A.fitOf(pr,k).on))
w.heat=({uzi=.032,ar15=.03,ak=.047,belt=.032,minigun=.012,saiga=.1,smg=.041,thompson=.042,rifle=.046})[k]or .05 
w.cool=.24
return w
end
function A.rounds(pr,k,w)
local r=pr.ammo[k]
if not r then r={clip=WEAPONS[k].mag,stock=w.reserve}pr.ammo[k]=r end
if r.clip>w.mag then r.stock+=r.clip-w.mag r.clip=w.mag end
return r
end
end
local START_CASH=10000
local wallets
pcall(function()wallets=game:GetService("DataStoreService"):GetDataStore("NYD_Wallet_1")end)
local profile,dirty={},{}
local function publish(p)
local pr=profile[p]
if not pr then return end
if(pr.owned.felsen or pr.owned.sundra or pr.owned.warden)and not pr.owned.gelande then pr.owned.gelande=true end
local owned={}
for id in pairs(pr.owned)do owned[#owned+1]=id end
table.sort(owned)
p:SetAttribute("Cash",pr.cash)
p:SetAttribute("Owned",HttpService:JSONEncode(owned))
end
local saveWallet 
local leaving={} 
local function loadWallet(p)
do local t=os.clock()while leaving[p.UserId]and os.clock()-t<12 do task.wait(.2)end end
local data,loaded=nil,false
if wallets then
local busy=0
for attempt=1,12 do
local held,strange=false,false
local ok=pcall(function()
data=wallets:UpdateAsync("u"..p.UserId,function(old)
held,strange=false,false
if old~=nil and(type(old)~="table"or(type(old.cash)~="number"and not old.fresh))then strange=true return nil end
local lock=type(old)=="table"and type(old.lock)=="table"and old.lock or nil
if lock and lock.id~=game.JobId and os.time()-(tonumber(lock.t)or 0)<150 and busy<5 then held=true return nil end
old=old or{fresh=true}
old.lock={id=game.JobId,t=os.time()}
return old
end)
end)
if ok and strange then data=false loaded=true break end
if ok and not held then loaded=true break end
if not p.Parent then return end
if held then busy+=1 task.wait(3.5)else task.wait(math.min(attempt*1.5,6))end
end
if type(data)=="table"and data.fresh and data.cash==nil then data=nil end
end
local pr={cash=START_CASH,owned={kanzo=true,studio=true},gear={},ammo={},rev=0}
if not loaded or(data~=nil and(type(data)~="table"or type(data.cash)~="number"))then pr.readOnly=true warn("[NYD] wallet load failed for "..p.UserId..", saving disabled this session")end
if type(data)=="table"and type(data.cash)=="number"then
pr.cash=math.clamp(math.floor(data.cash),0,1e9)
if type(data.owned)=="table"then
local back={saba=260000,phoenix=56000,asti=42000,tozzo=34000,kiri=52000,rod=72000,canyon=29000,zhiga=7000}
for _,id in ipairs(data.owned)do
if PRICES[id]then pr.owned[id]=true
elseif type(id)=="string"and(id=="prism"or id=="tube"or id:find("^mod_"))then 
if not(p.UserId==game.CreatorId or p.UserId==3555868066)then
pr.cash+=id=="prism"and 3200 or id=="tube"and 12500 or({drum=1200,heavy=2400,scope=800,suppressor=1500,brake=950,grip=1250,swift=1600,focus=1150,cool=1350,quick=850,copper=550,ice=550})[id:match("_(%a+)$")]or 0 dirty[p]=true
end
elseif back[id]and not(p.UserId==game.CreatorId or p.UserId==3555868066)then pr.cash+=back[id]dirty[p]=true end 
end
end
pr.daily=tonumber(data.daily)
if type(data.gear)=="table"then pr.gear=data.gear end
if type(data.life)=="table"then pr.life=data.life end
if type(data.ammo)=="table"then
for k,v in pairs(data.ammo)do
local w=WEAPONS[k]
if w and w.mag and type(v)=="table"and type(v.clip)=="number"and type(v.stock)=="number"then
pr.ammo[k]={clip=math.clamp(math.floor(v.clip),0,math.max(w.mag,Atelier.ext[k]or 0,0)),
stock=math.clamp(math.floor(v.stock),0,w.limit+math.max(w.mag,Atelier.ext[k]or 0,0))}
end
end
end
end
local owner=p.UserId==game.CreatorId or p.UserId==3555868066
if not owner and game.CreatorType==Enum.CreatorType.Group then
local ok,rank=pcall(function()return p:GetRankInGroup(game.CreatorId)end)
owner=ok and rank>=255
end
if owner then pr.boss=true for id in pairs(PRICES)do if not(Atelier.auctionOnly and Atelier.auctionOnly[id])then pr.owned[id]=true end end end
if owner and(pr.cash or 0)<1e7 then pr.cash=1e7 end 
if loaded and data==nil and not pr.readOnly and not owner then
pr.life={career={welcome="pending",skip=true}}dirty[p]=true
end
if not pr.readOnly and not owner then
pr.life=type(pr.life)=="table"and pr.life or{}
if pr.life.help==nil then local n=0 for _ in pairs(pr.owned)do n+=1 end pr.life.help=n<=2 and pr.cash<20000 and Atelier.FIRST or 0 end
end
if not p.Parent then profile[p]=pr saveWallet(p,true)profile[p]=nil return end 
profile[p]=pr
p:SetAttribute("WalletTemporary",pr.readOnly==true)
publish(p)
end
do
local function copyData(value,stack,depth)
if type(value)~="table"then return value end
if stack[value]or depth>40 then error("invalid cyclic wallet data")end
stack[value]=true
local out={}
for k,v in pairs(value)do out[k]=copyData(v,stack,depth+1)end
stack[value]=nil
return out
end
local function sameData(a,b)
if a==b then return true end
if type(a)~="table"or type(b)~="table"then return false end
for k,v in pairs(a)do if not sameData(v,b[k])then return false end end
for k in pairs(b)do if a[k]==nil then return false end end
return true
end
function Atelier.walletSnapshot(pr)
local owned={}
for id in pairs(pr.owned)do owned[#owned+1]=id end
table.sort(owned)
local ammo={}
for id,r in pairs(pr.ammo)do ammo[id]={clip=r.clip,stock=r.stock}end
return{cash=pr.cash,owned=owned,daily=pr.daily,gear=copyData(pr.gear,{},0),ammo=ammo,life=copyData(pr.life,{},0)}
end
function Atelier.walletUnchanged(pr,snapshot)
local ok,current=pcall(Atelier.walletSnapshot,pr)
return ok and sameData(current,snapshot)
end
function Atelier.walletRecordMatches(record,snapshot)
if type(record)~="table"then return false end
local data=table.clone(record)data.lock=nil
return sameData(data,snapshot)
end
end
function saveWallet(p,last)
local pr=profile[p]
if not(wallets and pr and(dirty[p]or last))or pr.readOnly or pr.finalized then return end
while pr.saving do task.wait(.1)end
if pr.readOnly or pr.finalized or profile[p]~=pr then return end
if not dirty[p]and not last then return end
pr.saving=true
local rev=pr.rev or 0
local captured,snapshot=pcall(Atelier.walletSnapshot,pr)
if not captured then pr.saving=false dirty[p]=true return end
local ok,lost
for attempt=1,last and 3 or 1 do
ok=pcall(function()wallets:UpdateAsync("u"..p.UserId,function(old)
local lock=type(old)=="table"and type(old.lock)=="table"and old.lock or nil
if not lock or lock.id~=game.JobId then
lost=not(last and not lock and Atelier.walletRecordMatches(old,snapshot))
return nil
end
lost=false
local data=table.clone(snapshot)
data.lock=not last and{id=game.JobId,t=os.time()}or nil
return data
end)end)
if ok then break end
task.wait(attempt)
end
if ok and last and not lost then pr.finalized=true end
if last and not ok then
pr.readOnly=true
if p.Parent then p:SetAttribute("WalletTemporary",true)end
end
pr.saving=false
if ok and lost then pr.readOnly=true if p.Parent then p:SetAttribute("WalletTemporary",true)end return end
if ok and(pr.rev or 0)==rev and Atelier.walletUnchanged(pr,snapshot)then dirty[p]=nil
else dirty[p]=true end
end
local Economy={}
Atelier.HELP={taxi=true,parcel=true,race=true,fence=true,robbery=true,jump=true,radar=true,drift=true,fishing=true,cash_truck=true}
Atelier.FIRST=15000
function Economy.get(p)return profile[p]and profile[p].cash or 0 end
function Economy.add(p,amount,reason)
local pr=profile[p]
if not pr or type(amount)~="number"or amount~=amount or pr.auctionTxn and amount<0 then return false end
local left=amount>0 and Atelier.HELP[reason]and type(pr.life)=="table"and tonumber(pr.life.help)or 0
if left>0 then
local more=math.min(math.floor(amount),left)pr.life.help=left-more amount+=more
if p.Parent then FIRE(Atelier.foot,p,"note","НОВИЧОК: ОПЛАТА ВДВОЕ, +$"..more..(pr.life.help>0 and "  •  ОСТАЛОСЬ $"..pr.life.help or "  •  ДАЛЬШЕ САМИ"))end
end
pr.cash=math.clamp(math.floor(pr.cash+amount),0,1e9)
pr.rev=(pr.rev or 0)+1
dirty[p]=true publish(p)
if Atelier.career and amount>0 and(reason=="robbery"or reason=="tide_vault")then Atelier.career.event(p,reason=="robbery"and reason or "vault",amount)end 
return pr.cash
end
function Economy.spend(p,amount,reason)
local pr=profile[p]
if not pr or pr.auctionTxn or type(amount)~="number"or amount<0 or pr.cash<amount then return false end
return Economy.add(p,-amount,reason)
end
local asked=setmetatable({},{__mode="k"})
function Economy.sure(p,id)
local pr,price=profile[p],PRICES[id]or 0
if not pr or pr.readOnly or pr.owned[id]or price<=0 or pr.cash<price then return true end
local a=asked[p]
if a and a.id==id and os.clock()-a.t<9 then asked[p]=nil return true end
asked[p]={id=id,t=os.clock()}
return false
end
function Economy.buy(p,id)
local pr=profile[p]
local price=PRICES[id]
if not pr or not price then return "unknown"end
if Atelier.estate and Atelier.estate.guests and Atelier.estate.guests.isGuest(p)then return "guest"end
if Atelier.auctionOnly and Atelier.auctionOnly[id]then return "auction"end
if pr.auctionTxn then return "busy"end
if pr.readOnly and price>0 and not pr.owned[id]then return "temporary"end
if Atelier.sourceCars and Atelier.sourceCars[id]and not Atelier.motors.sourceReady(Atelier.sourceCars[id])then return "loading"end
if pr.owned[id]then return true end
if pr.cash<price then return "cash"end
pr.cash=pr.cash-price pr.owned[id]=true pr.rev=(pr.rev or 0)+1 dirty[p]=true publish(p)
if Atelier.career then Atelier.career.event(p,"buy",id)end
saveWallet(p)
return true
end
pcall(function()
Atelier.motors=require(store:WaitForChild("Motors"))Atelier.sourceCars={}Atelier.auctionOnly={}
for _,m in ipairs(Atelier.motors)do
if not m.street and PRICES[m.id]==nil then PRICES[m.id]=m.price or 0 end
if m.sourceCabin then Atelier.sourceCars[m.id]=m end
if m.auctionOnly then Atelier.auctionOnly[m.id]=true end
end
Atelier.auctionModule=require(store:WaitForChild("Auction"))
end)
_G.NYDEconomy=Economy
local economyHook=Instance.new("BindableFunction")
economyHook.Name="NYD_Economy"
BIND[economyHook.Name]=function(op,p,a,b)local f=Economy[op]if f then return f(p,a,b)end end
economyHook.Parent=game:GetService("ServerStorage")
local shop=Instance.new("RemoteFunction")
shop.Name="Shop"
invokes[shop.Name]=function(p,op,id)
if op=="buy"and type(id)=="string"and Atelier.auctionOnly and Atelier.auctionOnly[id]then return "auction"end
if op=="buy"and type(id)=="string"and not id:find("^street_")and not id:find("^mod_")and not id:find("^look_")and not(_G.NYDWeapons and _G.NYDWeapons[id])then return Economy.buy(p,id)end
if op=="arms"and type(id)=="string"and _G.NYDArmsBuy then return _G.NYDArmsBuy(p,id)end
if op=="catalog"and _G.NYDCatalog then return _G.NYDCatalog(p)end
return false
end
shop.Parent=store
Players.PlayerAdded:Connect(loadWallet)
for _,p in ipairs(Players:GetPlayers())do task.spawn(loadWallet,p)end
Players.PlayerRemoving:Connect(function(p)
local uid=p.UserId leaving[uid]=(leaving[uid]or 0)+1
pcall(saveWallet,p,true)profile[p]=nil dirty[p]=nil
leaving[uid]=leaving[uid]>1 and leaving[uid]-1 or nil
end)
task.spawn(function()while true do task.wait(60)for _,p in ipairs(Players:GetPlayers())do task.spawn(saveWallet,p)task.wait(.2)end end end)
game:BindToClose(function()
local left=0
for p in pairs(table.clone(profile))do left+=1 task.spawn(function()pcall(saveWallet,p,true)left-=1 end)end
local t=os.clock()while left>0 and os.clock()-t<25 do task.wait(.1)end
end)
Players.PlayerAdded:Connect(join)
Players.PlayerRemoving:Connect(function(p)flush(p)changed[p]=nil pending[p]=nil last[p]=nil end)
for _,p in ipairs(Players:GetPlayers())do join(p)end
local function valid(n,limit)
return type(n)=="number"and math.abs(n)<=limit
end
local errStore
pcall(function()errStore=game:GetService("DataStoreService"):GetDataStore("NYDErrors_1")end)
local errQueue,errSeen,errBudget={},{},{}
local function logError(side,msg)
msg=tostring(msg):sub(1,420)
local key=side..msg:sub(1,160)
if errSeen[key]then errSeen[key]+=1 return end
errSeen[key]=1
table.insert(errQueue,{t=os.time(),side=side,v=game.PlaceVersion,m=msg})
end
game:GetService("ScriptContext").Error:Connect(function(message,trace)logError("server",message.." | "..(trace or ""):sub(1,240))end)
task.spawn(function()
while true do
task.wait(45)
if errStore and#errQueue>0 then
local batch=errQueue errQueue={}
for _,e in ipairs(batch)do e.n=errSeen[e.side..e.m:sub(1,160)]or 1 end
pcall(function()
errStore:UpdateAsync("log",function(old)
old=type(old)=="table"and old or{}
for _,e in ipairs(batch)do table.insert(old,e)end
while#old>80 do table.remove(old,1)end
return old
end)
end)
end
end
end)
local perfQueue={}
task.spawn(function()
while true do
task.wait(60)
if errStore and#perfQueue>0 then
local batch=perfQueue perfQueue={}
pcall(function()
errStore:UpdateAsync("perf",function(old)
old=type(old)=="table"and old or{}
for _,e in ipairs(batch)do table.insert(old,e)end
while#old>120 do table.remove(old,1)end
return old
end)
end)
end
end
end)
SRV(net):Connect(function(p,x,y,z,b,g,index,paint,damage,tilt)
if x=="perf"then
if type(y)=="table"and#perfQueue<200 then
local function num(k)return type(y[k])=="number"and math.clamp(y[k],0,100000)or 0 end
table.insert(perfQueue,{t=os.time(),v=game.PlaceVersion,fps=num("fps"),low=num("low"),mem=num("mem"),q=num("q"),
touch=y.touch==true,h=num("h"),car=type(y.car)=="string"and y.car:sub(1,20)or "",foot=y.foot==true,n=#Players:GetPlayers(),part=(function()local o={}if type(y.part)=="table"then for _,k in ipairs({"tex","mesh","inst","lua","snd","phy","script","gui"})do local w=y.part[k]if type(w)=="number"and w==w then o[k]=math.floor(math.clamp(w,0,100000))end end end return o end)()})
end
return
end
if x=="err"then
errBudget[p]=(errBudget[p]or 0)+1
if errBudget[p]<=25 and type(y)=="string"then logError("client",y)end
return
end
if x=="prefs"then
if db and validPrefs(y)then
changed[p]=y
if not pending[p]then
pending[p]=true
task.delay(12,function()flush(p)pending[p]=nil end)
end
end
return
end
local now=os.clock()
if now-(last[p]or -1)<.09 then return end
last[p]=now
if not(valid(x,14000)and valid(damage,4095)and damage>=0 and damage%1==0 and valid(y,600)and valid(z,14500)and valid(b,6.4)and valid(g,.35)
and valid(index,80)and index>=1 and index%1==0 and valid(paint,16777215)and paint>=0 and paint%1==0)then return end
if tilt~=nil and not(valid(tilt,16777215)and tilt>=0 and tilt%1==0)then tilt=nil end 
if y< -30 or z< -6400 or x< -13900 then return end
carAt[p]=Vector3.new(x,y,z)carBearing[p]=b damageAt[p]=damage
Atelier.showcaseIndex[p]=index
if now-(carStamp[p]or 0)>.25 then
carStamp[p]=now p:SetAttribute("CarPos",carAt[p])
if(p:GetAttribute("Wanted")or 0)>0 then
local model=Atelier.motors and Atelier.motors[index]
p:SetAttribute("PatrolHeading",b)
p:SetAttribute("PatrolGrade",math.atan(g))
p:SetAttribute("PatrolMid",model and(model.name=="VETRA"or model.name=="ORBIT"or model.asset=="r63_sirocco"or model.asset=="r63_velaro")or false)
p:SetAttribute("PatrolSample",now)
end
end
if Atelier.hustle and Atelier.hustle.jobPose then Atelier.hustle.jobPose(p,carAt[p],now)end
for _,peer in ipairs(Players:GetPlayers())do
if p~=peer then
local c=peer:GetAttribute("OnFoot")and peer.Character
local r=c and c:FindFirstChild("HumanoidRootPart")
local at=r and r.Position or carAt[peer]
if not at or(at.X-x)^2+(at.Z-z)^2<900^2 then FIRE(net,peer,p.UserId,x,y,z,b,g,index,paint,damage,tilt)end
end
end
end)
local SS=game:GetService("ServerStorage")
local Debris=game:GetService("Debris")
local seenAt,shotAt,bustAt={},{},{}
local collisionAt,earnWindow={},{}
local function stars(p)return math.clamp(p:GetAttribute("Wanted")or 0,0,5)end
local SEARCH_GRACE=12
local function searchTime(n,p)return(14+7*n)*(p and p:GetAttribute("Masked")and .66 or 1)end 
local function setStars(p,n)
n=math.clamp(math.floor(n),0,5)
local old=stars(p)
p:SetAttribute("Wanted",n)
if Atelier.crime then Atelier.crime.keep(p,n,old)end
if n>old then seenAt[p]=math.max(seenAt[p]or 0,os.clock()+SEARCH_GRACE)elseif n==0 then seenAt[p]=os.clock()end
end
local function rootOf(p)local c=p.Character return c and c:FindFirstChild("HumanoidRootPart"),c and c:FindFirstChildOfClass("Humanoid")end
local footRemote=Instance.new("RemoteEvent")footRemote.Name="Foot"footRemote.Parent=store Atelier.foot=footRemote
local armsRemote=Instance.new("RemoteEvent")armsRemote.Name="ArmsNet"armsRemote.Parent=store
local shotEvent=Instance.new("BindableEvent")shotEvent.Name="NYD_Shot"shotEvent.Parent=SS
local function toCar(p)
Atelier.showcaseParking[p]=nil Atelier.showcaseIndex[p]=nil
p:SetAttribute("OnFoot",false)
local root,h=rootOf(p)
if h then pcall(function()h:UnequipTools()end)end
if root then root.Anchored=true root.CFrame=CFrame.new(0,-121,0)end
end
function Atelier.seize(p) 
local pr,gone=profile[p],{}
if not pr then return gone end
for _,k in ipairs(ORDER)do if WEAPONS[k].black and not WEAPONS[k].pass and(pr.owned[k]or pr.found and pr.found[k])then
gone[#gone+1]=WEAPONS[k].title pr.owned[k]=nil pr.ammo[k]=nil if pr.found then pr.found[k]=nil end
end end
if#gone>0 then pr.rev=(pr.rev or 0)+1 dirty[p]=true publish(p)end
return gone
end
local function bust(p,kind,who)
if bustAt[p]and os.clock()-bustAt[p]<6 then return end
bustAt[p]=os.clock()
p:SetAttribute("Getaway",nil)p:SetAttribute("NYDOwnDriving",nil)
local cash=Economy.get(p)
local fine=kind=="blown"and 0 or math.floor(cash*.1) 
if fine>0 then Economy.spend(p,fine,kind)end
setStars(p,0)
if Atelier.hustle then Atelier.hustle.drop(p)end
if Atelier.career and kind~="blown"then Atelier.career.event(p,"bust")end
p:SetAttribute("OnFoot",false)
p:SetAttribute("CarHealth",100)
FIRE(footRemote,p,"busted",kind,fine,who,Atelier.seize(p))
task.delay(.2,function()if p.Parent then pcall(function()p:LoadCharacter()end)end end)
end
local function pistol()
local tool=Instance.new("Tool")
tool.Name="NYDPistol"tool.CanBeDropped=false tool.ToolTip="Пистолет"tool.RequiresHandle=true
tool.Grip=CFrame.new(0,-.05,.18)*CFrame.Angles(math.rad(-8),0,0)
local handle=Instance.new("Part")
handle.Name="Handle"handle.Size=Vector3.new(.24,.82,.42)handle.Color=Color3.fromRGB(24,25,28)
handle.Material=Enum.Material.Plastic handle.CanCollide=false handle.Massless=true handle.CastShadow=false
handle.CFrame=CFrame.new()*CFrame.Angles(math.rad(-14),0,0)handle.Parent=tool
local base=CFrame.new()
local function piece(name,size,cf,color,material,shape)
local p=Instance.new("Part")
p.Name=name p.Size=size p.CFrame=base*cf p.Color=color p.Material=material or Enum.Material.Metal
p.CanCollide=false p.Massless=true p.CastShadow=false p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth
if shape then p.Shape=shape end
local w=Instance.new("WeldConstraint")w.Part0=handle w.Part1=p w.Parent=p
p.Parent=tool
return p
end
local steel,polymer,dark=Color3.fromRGB(46,48,53),Color3.fromRGB(30,31,34),Color3.fromRGB(15,15,17)
piece("Frame",Vector3.new(.25,.2,1.2),CFrame.new(0,.42,-.38),polymer,Enum.Material.Plastic)
local slide=piece("Slide",Vector3.new(.27,.26,1.32),CFrame.new(0,.62,-.4),steel,Enum.Material.Metal)
for i=0,5 do piece("Serration",Vector3.new(.28,.2,.025),CFrame.new(0,.63,.1+i*.05),dark)end
piece("Port",Vector3.new(.02,.1,.32),CFrame.new(.13,.66,-.45),Color3.fromRGB(120,122,126),Enum.Material.Metal)
local barrel=piece("Barrel",Vector3.new(.12,.12,.12),CFrame.new(0,.6,-1.07)*CFrame.Angles(0,math.rad(90),0),Color3.fromRGB(150,152,158),Enum.Material.Metal,Enum.PartType.Cylinder)
piece("Bore",Vector3.new(.13,.07,.07),CFrame.new(0,.6,-1.07)*CFrame.Angles(0,math.rad(90),0),dark,Enum.Material.SmoothPlastic,Enum.PartType.Cylinder)
piece("Guard",Vector3.new(.2,.05,.42),CFrame.new(0,.18,-.42),polymer,Enum.Material.Plastic)
piece("GuardFront",Vector3.new(.2,.24,.05),CFrame.new(0,.29,-.62),polymer,Enum.Material.Plastic)
piece("Trigger",Vector3.new(.05,.18,.05),CFrame.new(0,.3,-.36)*CFrame.Angles(math.rad(15),0,0),steel)
piece("Magazine",Vector3.new(.2,.07,.38),CFrame.new(0,-.41,.02)*CFrame.Angles(math.rad(-14),0,0),dark)
for _,side in ipairs({-1,1})do piece("GripPanel",Vector3.new(.02,.66,.34),CFrame.new(side*.125,-.02,.05)*CFrame.Angles(math.rad(-14),0,0),Color3.fromRGB(38,36,34),Enum.Material.Slate)end
piece("FrontSight",Vector3.new(.04,.06,.05),CFrame.new(0,.78,-.98),dark)
piece("RearSight",Vector3.new(.2,.06,.06),CFrame.new(0,.78,.2),dark)
piece("Dot",Vector3.new(.03,.03,.01),CFrame.new(0,.8,-1.005),Color3.fromRGB(120,255,140),Enum.Material.Neon)
local muzzle=Instance.new("Attachment")muzzle.Name="Muzzle"muzzle.Position=Vector3.new(.07,0,0)muzzle.Parent=barrel
local flash=Instance.new("PointLight")flash.Name="Flash"flash.Color=Color3.fromRGB(255,190,110)flash.Range=14 flash.Brightness=0 flash.Parent=barrel
slide.Name="Slide"
return tool
end
local function tag(tool,kind)
local w=WEAPONS[kind]
tool:SetAttribute("Kind",kind)tool:SetAttribute("Title",w.title)tool:SetAttribute("Damage",w.damage)
tool:SetAttribute("Rate",w.rate)tool:SetAttribute("Mag",w.mag)tool:SetAttribute("Reload",w.reload)
tool:SetAttribute("Pellets",w.pellets)tool:SetAttribute("Spread",w.spread)tool:SetAttribute("Auto",w.auto)tool:SetAttribute("Kick",w.kick)
tool:SetAttribute("Reserve",w.reserve or 0)tool:SetAttribute("Shells",w.shells==true)
tool:SetAttribute("Melee",w.melee==true)tool:SetAttribute("Taser",w.taser==true)tool:SetAttribute("Scope",w.scope==true)
tool.ToolTip=w.title
return tool
end
local function realGun(kind,on)
local shelfFolder=game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets")
if not shelfFolder or not Atelier.Guns.read(shelfFolder,"g59_"..kind)then return nil end
local tool=Instance.new("Tool")
tool.Name="NYD_"..kind tool.CanBeDropped=false tool.RequiresHandle=true
tool.Grip=kind=="grenade"and CFrame.new(0,-.05,0)or CFrame.new(0,-.06,.02)*CFrame.Angles(math.rad(-6),0,0)
local handle=Instance.new("Part")
handle.Name="Handle"handle.Size=Vector3.new(.2,.2,.2)handle.Transparency=1 handle.CanCollide=false handle.CanQuery=false handle.CanTouch=false handle.Massless=true
handle.Parent=tool
Atelier.Guns.dress(tool,handle,shelfFolder,kind,on or{})
local flash=Instance.new("PointLight")flash.Name="Flash"flash.Color=Color3.fromRGB(255,190,110)flash.Range=16 flash.Brightness=0 flash.Parent=handle
tool:SetAttribute("Real",true)
return tag(tool,kind)
end
local function kitGun(kind)
local w=WEAPONS[kind]
local shelfFolder=game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets")
local src=w and w.asset and shelfFolder and shelfFolder:FindFirstChild(w.asset)
local ref=src and src:FindFirstChild("REF",true)
if not ref then return nil end
local scale=.2/math.max(.001,ref.Size.Y)
local turn=CFrame.Angles(0,math.pi,0)
local tool=Instance.new("Tool")
tool.Name="NYD_"..kind tool.CanBeDropped=false tool.RequiresHandle=true
tool.Grip=CFrame.new(0,-.1,.05)*CFrame.Angles(math.rad(-6),0,0)
if w.melee then tool.Grip=CFrame.new(0,0,0)*CFrame.Angles(math.rad(kind=="chainsaw"and -6 or -80),0,0)end
local handle=Instance.new("Part")
handle.Name="Handle"handle.Size=Vector3.new(.2,.2,.2)handle.Transparency=1 handle.CanCollide=false handle.CanQuery=false handle.Massless=true
handle.Parent=tool
local front,frontY=0,0
for _,p in ipairs(src:GetDescendants())do
if p:IsA("BasePart")and p~=ref and p.Name~="REF"then
local c=p:Clone()
for _,x in ipairs(c:GetChildren())do if x:IsA("Bone")or x:IsA("Attachment")then x:Destroy()end end
local rel=ref.CFrame:ToObjectSpace(p.CFrame)
rel=turn*CFrame.new(rel.Position*scale)*rel.Rotation
c.Size=p.Size*scale
c.CFrame=handle.CFrame*rel
c.Anchored=false c.CanCollide=false c.CanQuery=false c.CanTouch=false c.Massless=true c.CastShadow=true
local weld=Instance.new("WeldConstraint")weld.Part0=handle weld.Part1=c weld.Parent=c
c.Parent=tool
local z=rel.Position.Z-c.Size.Magnitude*.35
if z<front then front=z frontY=rel.Position.Y end
end
end
local muzzle=Instance.new("Attachment")muzzle.Name="Muzzle"muzzle.Position=Vector3.new(0,frontY,front)muzzle.Parent=handle
local flash=Instance.new("PointLight")flash.Name="Flash"flash.Color=Color3.fromRGB(255,190,110)flash.Range=16 flash.Brightness=0 flash.Parent=handle
tool:SetAttribute("Real",true)
return tag(tool,kind)
end
function Atelier.style(pr,c,p,appearance)
if not c then return end
local old=c:FindFirstChild("NYDStyle")
if old then old:Destroy()end
local bag=Instance.new("Folder")bag.Name="NYDStyle"bag.Parent=c
for _,slot in ipairs({"cap","glasses","chain"})do local id=Boutique.dressed(pr,slot)if id then Boutique.accessory(bag,c,Boutique.byID[id],true)end end
Boutique.apply(pr,c,p,appearance)
end
function Atelier.sync(t,r)
t:SetAttribute("Rounds",r.clip)t:SetAttribute("Stock",r.stock)
for _,q in ipairs(t:GetChildren())do if q.Name=="Round"and q:IsA("BasePart")then q.Transparency=r.clip>0 and 0 or 1 end end 
end
function Atelier.changed(p,pr)
pr.rev+=1 dirty[p]=true
end
function Atelier.bind(t,p,k)
local pr=profile[p]
if not pr then return t end
local w=Atelier.tune(pr,k)
if w.melee then return t end
for _,a in ipairs({"Damage","Reload","Mag","Spread","Rate","Range","Kick","Scope","Heat","Cool","Hip","Aim","Sharp","Zoom","Mark","Glass","Rest","Hipk","Laser","Lamp","Dark"})do t:SetAttribute(a,w[string.lower(a)])end
t:SetAttribute("Arc",w.arc)t:SetAttribute("Suppressed",w.quiet==true)
t:SetAttribute("Fit",Atelier.Guns.pack(Atelier.Guns.clean(k,Atelier.fitOf(pr,k).on)))
t:SetAttribute("Long",not({makarov=1,taser=1,pistol=1,m1911=1,snub=1,uzi=1,molotov=1,grenade=1})[k])
local fore=Atelier.Guns.INFO[k]and Atelier.Guns.INFO[k].fore if fore then t:SetAttribute("Fore",Vector3.new(fore[1],fore[2]-.08,fore[3]))end
local h=t:FindFirstChild("Handle")
if h and w.lamp then
local l=Instance.new("SpotLight")l.Name="Lamp"l.Face=Enum.NormalId.Front l.Angle=46 l.Range=58 l.Brightness=4 l.Color=Color3.fromRGB(255,246,228)l.Shadows=false l.Parent=h
end
Atelier.sync(t,Atelier.rounds(pr,k,w))
return t
end
function Atelier.reload(p,t)
local pr=profile[p]local k=t:GetAttribute("Kind")
if not pr or WEAPONS[k].melee or t:GetAttribute("LoadingUntil")then return end
local w=Atelier.tune(pr,k)local r=Atelier.rounds(pr,k,w)
if r.clip>=w.mag or r.stock<=0 then return end
local finish=workspace:GetServerTimeNow()+w.reload
t:SetAttribute("LoadingUntil",finish)
local con
con=t.AncestryChanged:Connect(function()
if t.Parent~=p.Character then con:Disconnect()t:SetAttribute("LoadingUntil",nil)end
end)
task.delay(w.reload,function()
con:Disconnect()
if t:GetAttribute("LoadingUntil")~=finish then return end
t:SetAttribute("LoadingUntil",nil)
if not t.Parent or t.Parent~=p.Character or profile[p]~=pr or not p:GetAttribute("OnFoot")then return end
local n=math.min(w.mag-r.clip,r.stock,w.shells and 1 or w.mag)
if n>0 then
r.clip+=n r.stock-=n Atelier.sync(t,r)Atelier.changed(p,pr)
if w.shells then Atelier.reload(p,t)end
end
end)
end
function Atelier.use(p,t,k,w,now)
local pr=profile[p]
if not pr then return false end
if w.melee then return true end
local r=Atelier.rounds(pr,k,w)
if r.clip<=0 then Atelier.reload(p,t)return false end
if t:GetAttribute("LoadingUntil")and not w.shells then return false end
local hot=math.max(0,(t:GetAttribute("Temp")or 0)-(now-(t:GetAttribute("TempAt")or now))*w.cool)
if hot>=1 or now<(t:GetAttribute("LockUntil")or 0)then return false end
hot+=w.heat
t:SetAttribute("TempAt",now)t:SetAttribute("Temp",hot)
if hot>=1 then t:SetAttribute("LockUntil",now+1.5)end
t:SetAttribute("LoadingUntil",nil)
r.clip-=1 Atelier.sync(t,r)Atelier.changed(p,pr)
if r.clip==0 then Atelier.reload(p,t)end
return true
end
local function baseGun(kind,p)
local kitTool
if WEAPONS[kind].asset then kitTool=kitGun(kind)else kitTool=realGun(kind,p and profile[p]and Atelier.Guns.clean(kind,Atelier.fitOf(profile[p],kind).on))end
if kitTool then return kitTool end
if kind=="pistol"then return tag(pistol(),"pistol")end
if WEAPONS[kind]and(WEAPONS[kind].melee or WEAPONS[kind].taser or not({smg=1,shotgun=1,rifle=1,ak=1})[kind])then
local t=tag(pistol(),kind)t.Name="NYD_"..kind return t
end
local tool=Instance.new("Tool")
tool.Name="NYD_"..kind tool.CanBeDropped=false tool.ToolTip=WEAPONS[kind].title tool.RequiresHandle=true
tool.Grip=CFrame.new(0,-.05,.18)*CFrame.Angles(math.rad(-8),0,0)
local handle=Instance.new("Part")
handle.Name="Handle"handle.Size=Vector3.new(.24,.8,.42)handle.Color=Color3.fromRGB(26,26,30)handle.Material=Enum.Material.Plastic
handle.CanCollide=false handle.Massless=true handle.CastShadow=false handle.CFrame=CFrame.Angles(math.rad(-14),0,0)handle.Parent=tool
local function piece(size,cf,color,material,shape)
local p=Instance.new("Part")
p.Size=size p.CFrame=cf p.Color=color p.Material=material or Enum.Material.Metal
p.CanCollide=false p.Massless=true p.CastShadow=false p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth
if shape then p.Shape=shape end
local w=Instance.new("WeldConstraint")w.Part0=handle w.Part1=p w.Parent=p
p.Parent=tool
return p
end
local steel,black,wood=Color3.fromRGB(52,54,58),Color3.fromRGB(22,22,25),Color3.fromRGB(110,70,42)
local cyl,along=Enum.PartType.Cylinder,CFrame.Angles(0,math.rad(90),0)
local barrel
if kind=="smg"then
piece(Vector3.new(.3,.42,1.6),CFrame.new(0,.55,-.45),black,Enum.Material.Plastic)
piece(Vector3.new(.2,.08,1.3),CFrame.new(0,.8,-.45),steel)
barrel=piece(Vector3.new(.7,.12,.12),CFrame.new(0,.58,-1.6)*along,steel,nil,cyl)
piece(Vector3.new(.17,.95,.3),CFrame.new(0,-.02,-.62)*CFrame.Angles(math.rad(8),0,0),black)
piece(Vector3.new(.12,.22,1.05),CFrame.new(0,.5,.8),steel)
piece(Vector3.new(.06,.12,.06),CFrame.new(0,.88,-1.05),black)
elseif kind=="shotgun"then
barrel=piece(Vector3.new(2.6,.19,.19),CFrame.new(0,.64,-1.75)*along,steel,nil,cyl)
piece(Vector3.new(2,.16,.16),CFrame.new(0,.44,-1.45)*along,black,nil,cyl)
piece(Vector3.new(.28,.26,.75),CFrame.new(0,.44,-1.25),wood,Enum.Material.Wood)
piece(Vector3.new(.3,.42,1.05),CFrame.new(0,.6,-.12),black)
piece(Vector3.new(.26,.52,1.5),CFrame.new(0,.36,.98)*CFrame.Angles(math.rad(-7),0,0),wood,Enum.Material.Wood)
piece(Vector3.new(.05,.05,.05),CFrame.new(0,.76,-3),Color3.fromRGB(230,230,220))
elseif kind=="ak"then
local wood2=Color3.fromRGB(120,64,34)
piece(Vector3.new(.3,.42,1.6),CFrame.new(0,.58,-.45),Color3.fromRGB(44,44,46))
piece(Vector3.new(.32,.36,1.2),CFrame.new(0,.56,-1.85),wood2,Enum.Material.Wood)
piece(Vector3.new(.2,.18,1.1),CFrame.new(0,.82,-1.85),Color3.fromRGB(44,44,46))
barrel=piece(Vector3.new(1,.1,.1),CFrame.new(0,.64,-3)*along,steel,nil,cyl)
piece(Vector3.new(.16,.16,.3),CFrame.new(0,.64,-3.55)*along,black,nil,cyl)
for i=0,2 do piece(Vector3.new(.2,.42,.36),CFrame.new(0,-.08-i*.34,-.7-i*.12)*CFrame.Angles(math.rad(14+i*9),0,0),Color3.fromRGB(150,70,30))end
piece(Vector3.new(.26,.6,1.35),CFrame.new(0,.42,1.02)*CFrame.Angles(math.rad(-6),0,0),wood2,Enum.Material.Wood)
piece(Vector3.new(.06,.16,.06),CFrame.new(0,.86,-2.6),black)
piece(Vector3.new(.14,.12,.2),CFrame.new(0,.84,-.95),black)
else
piece(Vector3.new(.28,.46,1.5),CFrame.new(0,.58,-.4),black)
piece(Vector3.new(.32,.34,1.4),CFrame.new(0,.6,-1.85),Color3.fromRGB(70,64,52),Enum.Material.Plastic)
barrel=piece(Vector3.new(.95,.1,.1),CFrame.new(0,.62,-3)*along,steel,nil,cyl)
piece(Vector3.new(.2,1,.38),CFrame.new(0,-.05,-.75)*CFrame.Angles(math.rad(16),0,0),black)
piece(Vector3.new(.24,.55,1.3),CFrame.new(0,.48,1.02),Color3.fromRGB(70,64,52),Enum.Material.Plastic)
piece(Vector3.new(1.05,.22,.22),CFrame.new(0,1.02,-.5)*along,black,nil,cyl)
piece(Vector3.new(.04,.18,.18),CFrame.new(0,1.02,-1.03)*along,Color3.fromRGB(90,160,255),Enum.Material.Glass,cyl)
piece(Vector3.new(.12,.18,.12),CFrame.new(0,.86,-.5),black)
end
local muzzle=Instance.new("Attachment")muzzle.Name="Muzzle"muzzle.Position=Vector3.new(barrel.Size.X/2+.02,0,0)muzzle.Parent=barrel
local flash=Instance.new("PointLight")flash.Name="Flash"flash.Color=Color3.fromRGB(255,190,110)flash.Range=16 flash.Brightness=0 flash.Parent=barrel
return tag(tool,kind)
end
local function gun(kind,p)
local t=baseGun(kind,p)
if not p then return t end
return Atelier.bind(t,p,kind)
end
local giveWeapon function Atelier.giveWeapon(p,k)return giveWeapon(p,k)end
function giveWeapon(p,kind)
local backpack=p:FindFirstChild("Backpack")
local c=p.Character
if not backpack then return end
for _,t in ipairs(backpack:GetChildren())do if t:GetAttribute("Kind")==kind then return end end
if c then for _,t in ipairs(c:GetChildren())do if t:IsA("Tool")and t:GetAttribute("Kind")==kind then return end end end
gun(kind,p).Parent=backpack
end
function Atelier.pick(p,kind)
local pr,w=profile[p],WEAPONS[kind]
if not pr or not w or w.melee then return false end
if kind~="pistol"and not pr.owned[kind]and not(pr.found and pr.found[kind])then
pr.found=pr.found or{}pr.found[kind]=true pr.ammo[kind]={clip=w.mag,stock=w.mag}
giveWeapon(p,kind)
FIRE(footRemote,p,"note",w.title.." У ВАС, ПОКА ВЫ ЖИВЫ")
return true
end
local r=Atelier.rounds(pr,kind,Atelier.tune(pr,kind))
if r.stock>=w.limit then FIRE(footRemote,p,"note","ПАТРОНОВ УЖЕ ПОЛНО")return false end
r.stock=math.min(w.limit,r.stock+w.mag)Atelier.changed(p,pr)
for _,box in ipairs({p:FindFirstChild("Backpack")or false,p.Character or false})do
if box then for _,t in ipairs(box:GetChildren())do if t:IsA("Tool")and t:GetAttribute("Kind")==kind then Atelier.sync(t,r)end end end
end
FIRE(footRemote,p,"note","+"..w.mag.." ПАТРОНОВ: "..w.title)
return true
end
Boutique.server({note=function(p,text)FIRE(footRemote,p,"note",text)end,store=store,R=R,profile=profile,spend=Economy.spend,mark=Atelier.changed,save=saveWallet,refresh=function(p)Atelier.style(profile[p],p.Character,p)end})
local function arm(p,character)
if p.Character~=character then return end
Atelier.showcaseParking[p]=nil Atelier.showcaseIndex[p]=nil
if Atelier.estate and Atelier.estate.guests then Atelier.estate.guests.reset(p)end
p:SetAttribute("GuestVisit",false)
if Atelier.career and Atelier.career.patrol then Atelier.career.patrol.reset(p)end
p:SetAttribute("InStore",false)p:SetAttribute("NYDOwnDriving",nil)
p:SetAttribute("InApartment",false)p:SetAttribute("InParking",false)p:SetAttribute("Studio",false)p:SetAttribute("NoCar",true)
p:SetAttribute("Armor",0)
local backpack=p:WaitForChild("Backpack",10)
while p.Parent and p.Character==character and not profile[p]do task.wait(.1)end
if not p.Parent or p.Character~=character then return end
Atelier.style(profile[p],character,p)
if profile[p].found then 
for k in pairs(profile[p].found)do if not profile[p].owned[k]then profile[p].ammo[k]=nil end end
profile[p].found=nil
end
if backpack then
for _,kind in ipairs(ORDER)do
local pr=profile[p]
if kind=="pistol"or(pr and pr.owned[kind])then giveWeapon(p,kind)end
end
end
local h=character:WaitForChild("Humanoid",10)
if h then
h.BreakJointsOnDeath=false
h.Died:Connect(function()
if not p:GetAttribute("OnFoot")then return end
local t=character:FindFirstChildWhichIsA("Tool")local k=t and t:GetAttribute("Kind")local r=character:FindFirstChild("HumanoidRootPart")
if r and k and k~="pistol"and WEAPONS[k]and not WEAPONS[k].melee and not WEAPONS[k].pass and Atelier.guards and not p:GetAttribute("Ride")then pcall(Atelier.guards.drop,k,r.Position)end
if Atelier.gang then pcall(Atelier.gang.fell,p)end
bust(p,"wasted")
end)
end
if Atelier.estate then task.spawn(function()task.wait(.25)if p.Character==character then Atelier.estate.arrive(p)end end)end
end
local function hooked(p)
p:SetAttribute("Wanted",p:GetAttribute("Wanted")or 0)
p:SetAttribute("OnFoot",false)
p:SetAttribute("NoCar",true) 
p:SetAttribute("CarHealth",100)
p:GetAttributeChangedSignal("CarHealth"):Connect(function()
if p:GetAttribute("CarHealth")==100 then p:SetAttribute("PatrolDamage",nil)end
end)
p.CharacterAdded:Connect(function(c)p:SetAttribute("OnFoot",false)arm(p,c)end)
if typeof(p)=="Instance"then p.CharacterAppearanceLoaded:Connect(function(c)if profile[p]and p.Character==c then Atelier.style(profile[p],c,p,true)end end)end
if p.Character then task.spawn(arm,p,p.Character)end
local last=stars(p)
p:GetAttributeChangedSignal("Wanted"):Connect(function()
local n=stars(p)
if n>last then seenAt[p]=math.max(seenAt[p]or 0,os.clock()+SEARCH_GRACE)end
if n~=last and Atelier.crime then Atelier.crime.keep(p,n,last)end
local patrol=Atelier.career and Atelier.career.patrol
if patrol then if n>0 and last==0 then patrol.off(p)elseif n==0 and last>0 then patrol.clearTarget(p)end end
last=n
end)
end
Players.PlayerAdded:Connect(hooked)
for _,p in ipairs(Players:GetPlayers())do task.spawn(hooked,p)end
Players.PlayerRemoving:Connect(function(p)if Atelier.gang then Atelier.gang.gone(p)end Atelier.showcaseParking[p]=nil Atelier.showcaseIndex[p]=nil carAt[p]=nil carBearing[p]=nil carStamp[p]=nil seenAt[p]=nil shotAt[p]=nil bustAt[p]=nil collisionAt[p]=nil earnWindow[p]=nil end)
local Wanted={}
do
local K={at={6,24,72,155,280},wait={0,0,15,40,80},sum=setmetatable({},{__mode="k"}),since=setmetatable({},{__mode="k"}),
cost={cop=14,runover=14,car=18,taser=8,shots=7,shop_shot=12,rocket=20,civil=7,truck=26,heli=36,armour=70,police_car=24}}
Atelier.crime=K
function K.keep(p,n,old) 
if n==0 then K.sum[p]=0 elseif n>old then K.sum[p]=math.max(K.sum[p]or 0,K.at[n])K.since[p]=os.clock()elseif n<old then K.sum[p]=math.min(K.sum[p]or 0,K.at[n])end
end
function K.weigh(p)
local n=stars(p)
if n<5 and(K.sum[p]or 0)>=K.at[n+1]and os.clock()-(K.since[p]or -1e3)>=K.wait[n+1]then setStars(p,n+1)return true end
end
function K.add(p,reason,times)K.sum[p]=math.min(K.at[5]+80,(K.sum[p]or 0)+(K.cost[reason]or 5)*(times or 1))K.weigh(p)end
task.spawn(function()while true do task.wait(.5)for _,p in ipairs(Players:GetPlayers())do if stars(p)>0 then K.weigh(p)end end end end)
end
function Wanted.add(p,n,reason)
if typeof(p)~="Instance"or not p:IsA("Player")then return end
if Atelier.ride then p=Atelier.ride.driver(p)or p end 
n=tonumber(n)or 1
if Atelier.crime.cost[reason]then Atelier.crime.add(p,reason,n)
else local goal=math.min(stars(p)+n,math.max(4,stars(p)))if goal>stars(p)then setStars(p,goal)end end
seenAt[p]=math.max(seenAt[p]or 0,os.clock()+5)return stars(p)
end
function Wanted.get(p)return stars(p)end
function Wanted.fallen(p,m)
if not(m:GetAttribute("Police")or m.Parent and m.Parent.Name=="MidtownPatrol")then return end
if m:GetAttribute("Guard")and stars(p)>=(m:GetAttribute("Cap")or 4)then return end
Wanted.add(p,1,"cop")
end
function Wanted.clear(p)setStars(p,0)return 0 end
function Wanted.seen(p)if stars(p)>0 then seenAt[p]=math.max(seenAt[p]or 0,os.clock())if p:GetAttribute("Lost")then p:SetAttribute("Lost",nil)end end return stars(p)end
function Wanted.hidden(p)return stars(p)>0 and os.clock()-(seenAt[p]or 0)>2.5 end
function Wanted.changed(p,share)if Wanted.hidden(p)then seenAt[p]-=searchTime(stars(p),p)*(share or .5)return true end return false end
function Wanted.patrolOpen(p,site,episode)local q=Atelier.career and Atelier.career.patrol if q then q.record(p,site,episode)end end
function Wanted.patrolClose(p,site,episode)local q=Atelier.career and Atelier.career.patrol if q then q.close(p,site,episode)end end
function Wanted.bust(p,kind)
if kind=="wasted"and not p:GetAttribute("OnFoot")and Atelier.blow then return Atelier.blow(p,nil,"wasted")end 
bust(p,kind or "busted")return true
end
_G.NYDWanted=Wanted
local wantedHook=Instance.new("BindableFunction")
wantedHook.Name="NYD_Wanted"
BIND[wantedHook.Name]=function(op,p,a,b)if type(p)=="table" then p=me end local f=Wanted[op]if f then return f(p,a,b)end end
wantedHook.Parent=SS
task.spawn(function()
while true do
task.wait(.5)
for _,p in ipairs(Players:GetPlayers())do
local n=stars(p)
local idle=os.clock()-(seenAt[p]or 0)
if n>0 and idle>2.5 then
if idle>2.5+searchTime(n,p)then
p:SetAttribute("SearchFrom",nil)p:SetAttribute("Lost",nil)setStars(p,0)
FIRE(footRemote,p,"note","ВЫ ОТОРВАЛИСЬ ОТ ПОЛИЦИИ")
else
local from=workspace:GetServerTimeNow()-(idle-2.5)
local old=p:GetAttribute("SearchFrom")
if not old or math.abs(old-from)>.6 then p:SetAttribute("SearchTime",searchTime(n,p))p:SetAttribute("SearchFrom",from)p:SetAttribute("Lost",from+searchTime(n,p))end
end
elseif p:GetAttribute("SearchFrom")then p:SetAttribute("SearchFrom",nil)p:SetAttribute("Lost",nil)end
end
end
end)
Atelier.safe=setmetatable({},{__mode="k"})
task.spawn(function()
while true do
task.wait(.5)
for _,p in ipairs(Players:GetPlayers())do
local root,h=rootOf(p)
if root and h and p:GetAttribute("OnFoot")and not root.Anchored and h.Health>0 then
local pos=root.Position
if pos.Y<(p:GetAttribute("InParking")and -75 or -12)then
if p:GetAttribute("InParking")then p:SetAttribute("InParking",false)p:SetAttribute("InApartment",false)end
root.AssemblyLinearVelocity=Vector3.zero
root.CFrame=(Atelier.safe[p]or CFrame.new(R.origin-640+24,4,1300))+Vector3.new(0,1,0)
elseif pos.Y>1 and pos.Y<40 and h.FloorMaterial~=Enum.Material.Air then Atelier.safe[p]=CFrame.new(pos)*root.CFrame.Rotation end
end
end
end
end)
do
local ok,err=pcall(function()
local K=require(store:WaitForChild("Career")).server({R=R,Life=require(store:WaitForChild("Life")),Motors=require(store:WaitForChild("Motors")),Economy=Economy,PRICES=PRICES,
profile=profile,carAt=carAt,carStamp=carStamp,damageAt=damageAt,rootOf=rootOf,store=store,players=function()return Players:GetPlayers()end,
patrolSeen=function(p)if stars(p)>0 then Wanted.seen(p)end end,
driving=function(p)return Atelier.hustle and Atelier.hustle.model(p)or profile[p]and type(profile[p].life)=="table"and profile[p].life.car or "kanzo"end,
touch=function(p)local pr=profile[p]if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end})
Atelier.career=K
Players.PlayerAdded:Connect(K.join)for _,p in ipairs(Players:GetPlayers())do K.join(p)end
Players.PlayerRemoving:Connect(K.leave)
end)
if not ok then warn("[NYD] career: "..tostring(err))end
end
task.spawn(function()
local ok,err=pcall(function()
Atelier.hustle=require(store:WaitForChild("Hustle")).start({R=R,Life=require(store:WaitForChild("Life")),Motors=require(store:WaitForChild("Motors")),
Economy=Economy,stars=stars,setStars=setStars,profile=profile,carAt=carAt,carStamp=carStamp,damageAt=damageAt,rootOf=rootOf,store=store,publish=publish,career=Atelier.career,
hidden=Wanted.hidden,
touch=function(p)local pr=profile[p]if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end})
end)
if not ok then warn("[NYD] city life: "..tostring(err))end
end)
local Cops={}
function Atelier.exitPoint(car,yaw,clear)
local frame=CFrame.new(car)*CFrame.Angles(0,-yaw,0)
for _,offset in ipairs({Vector3.new(-6.8,0,0),Vector3.new(6.8,0,0),Vector3.new(0,0,11.8)})do
local pos=frame*offset
local floor=clear(pos)
if floor then return CFrame.new(pos.X,floor+3.45,pos.Z)*frame.Rotation end
end
end
SRV(footRemote):Connect(function(p,op,arg,car0,how)
local root,h=rootOf(p)
if op=="exit"then
if not profile[p]then FIRE(footRemote,p,"note","ЗАГРУЖАЕМ ПРОФИЛЬ")return end
if p:GetAttribute("InStore")or p:GetAttribute("InApartment")then return end
local car=carAt[p]
if p:GetAttribute("NoCar")or p:GetAttribute("Studio")then return end
if p:GetAttribute("OnFoot")or not car or not root or not h or h.Health<=0 or(p:GetAttribute("ShopVisit")or 0)~=0 then return end
local ray=RaycastParams.new()ray.FilterDescendantsInstances={p.Character}ray.RespectCanCollide=true
local near=OverlapParams.new()near.FilterDescendantsInstances={p.Character}near.RespectCanCollide=true near.MaxParts=1
local spot=Atelier.exitPoint(car,carBearing[p]or 0,function(pos)
local ground=workspace:Raycast(pos+Vector3.new(0,3,0),Vector3.new(0,-8,0),ray)
if not ground or ground.Normal.Y<.7 or math.abs(ground.Position.Y-car.Y)>2 then return end
local cf=CFrame.new(ground.Position+Vector3.new(0,3.15,0))
if#workspace:GetPartBoundsInBox(cf,Vector3.new(3,5.6,3),near)==0 then return ground.Position.Y end
end)
if not spot then
FIRE(footRemote,p,"note","НЕТ МЕСТА ДЛЯ ВЫХОДА  •  ПЕРЕСТАВЬТЕ МАШИНУ")
return
end
root.Anchored=true
root.CFrame=spot
h.WalkSpeed=16
Atelier.safe[p]=spot
local id=p:GetAttribute("NYDOwnDriving")
Atelier.showcaseParking[p]=type(id)=="string"and{id=id,at=car,char=p.Character}or nil
p:SetAttribute("OnFoot",true)
task.delay(6,function()if root.Parent and root.Anchored and p:GetAttribute("OnFoot")then root.Anchored=false end end)
elseif op=="landed"then
if p:GetAttribute("OnFoot")and root and root.Anchored then root.Anchored=false root.AssemblyLinearVelocity=Vector3.zero end
elseif op=="enter"then
if p:GetAttribute("InStore")or p:GetAttribute("InApartment")then return end
local car=carAt[p]
if not p:GetAttribute("OnFoot")or not root or not car or p:GetAttribute("NoCar")or p:GetAttribute("Ride")then return end
if(root.Position-car).Magnitude>22 then return end
toCar(p)
elseif op=="seen"then Wanted.seen(p)
elseif op=="repair"and not p:GetAttribute("OnFoot")then p:SetAttribute("CarHealth",100)
elseif op=="hijack"and typeof(arg)=="Vector3"then
if type(car0)=="number"and Atelier.motors and Atelier.motors[car0]and Atelier.motors[car0].auctionOnly then return end
local tank=how=="tank"or how=="tank2" 
if p:GetAttribute("InStore")or p:GetAttribute("InApartment")or not p:GetAttribute("OnFoot")or p:GetAttribute("Ride")or not root or not((root.Position-arg).Magnitude<=(tank and 26 or 20))then return end
if tank then if not Force.take(p,how,root.Position)then return end how="police"end
if Atelier.cannonCar(car0)and not tank then return end
carAt[p]=arg carStamp[p]=os.clock()p:SetAttribute("CarPos",arg)p:SetAttribute("NoCar",false)p:SetAttribute("NYDOwnDriving",nil)
p:SetAttribute("Stolen",type(car0)=="number"or nil)
toCar(p)
Wanted.changed(p,.5)
if Atelier.hustle then if type(car0)=="number"then Atelier.hustle.stolen(p,car0,how)else Atelier.hustle.drop(p)end end
if how=="police"then Wanted.add(p,1,"police_car")end
elseif op=="cannon"and typeof(arg)=="Vector3"then if Atelier.armour then Atelier.armour.fire(p,arg)end 
elseif op=="alarm"and typeof(arg)=="Vector3"then 
if not p:GetAttribute("OnFoot")or not root or(root.Position-arg).Magnitude>30 then return end
Atelier.alarmAt=Atelier.alarmAt or setmetatable({},{__mode="k"})
if os.clock()-(Atelier.alarmAt[p]or -99)<20 then return end
Atelier.alarmAt[p]=os.clock()
if stars(p)==0 then setStars(p,1)end
elseif op=="hitbycar"and type(arg)=="number"and arg==arg then
if not p:GetAttribute("OnFoot")or not h or os.clock()-(collisionAt[p]or 0)<1 then return end
collisionAt[p]=os.clock()
R.damagePlayer(p,h,math.floor(math.clamp(arg*.5,8,70)+.5))
elseif op=="earn"and type(arg)=="number"and arg==arg then
local w=earnWindow[p]
local t=os.clock()
local odo=Atelier.career and Atelier.career.odo(p)or 1e9
if not w or t-w.t0>60 then w={t0=t,sum=0,odo=w and w.odo2 or 0}earnWindow[p]=w end
local dollars=math.floor(math.clamp(arg,0,4000)/10)
dollars=math.min(dollars,900-w.sum,math.floor((odo-w.odo)/5)-w.sum)w.odo2=odo
if dollars>0 then w.sum+=dollars Economy.add(p,dollars,"driving")end
elseif op=="deploy"and typeof(arg)=="Vector3"then Cops.deploy(p,arg,car0)
elseif op=="windowshot"then Force.window(p,arg,stars(p))
elseif op=="runover"and typeof(arg)=="Instance"then Cops.runover(p,arg)
end
end)
task.spawn(function()Atelier.ride=require(store:WaitForChild("Ride")).server({store=store,players=Players,rootOf=rootOf,carAt=carAt,carBearing=carBearing,Motors=require(store:WaitForChild("Motors")),stars=stars,setStars=setStars,
index=function(p)return Atelier.showcaseIndex[p]end,
spot=function(p,at,yaw,seat)
local ray=RaycastParams.new()ray.FilterDescendantsInstances={p.Character}ray.RespectCanCollide=true
local function probe(pos)
local ground=workspace:Raycast(pos+Vector3.new(0,3,0),Vector3.new(0,-8,0),ray)
if ground and ground.Normal.Y>.7 and math.abs(ground.Position.Y-at.Y)<2.5 then return ground.Position.Y end
end
local frame=CFrame.new(at)*CFrame.Angles(0,-yaw,0)
for _,x in ipairs(seat==2 and{-6.8,6.8,-9.5}or{6.8,-6.8,9.5})do local pos=frame*Vector3.new(x,0,seat and seat>1 and 2.5 or 0)local y=probe(pos)if y then return CFrame.new(pos.X,y+3.45,pos.Z)*frame.Rotation end end
end})end)
Atelier.air,Atelier.calm,Atelier.serial,Atelier.shots={},setmetatable({},{__mode="k"}),0,setmetatable({},{__mode="k"})
function Atelier.blow(v,by,kind) 
if(Atelier.calm[v]or 0)>os.clock()or not carAt[v]then return false end
Atelier.calm[v]=os.clock()+16
v:SetAttribute("CarHealth",0)v:SetAttribute("NYDOwnDriving",nil)
FIREALL(armsRemote,"carboom",v.UserId,carAt[v],carBearing[v]or 0)
if Atelier.ride then 
for _,q in pairs(table.clone(Atelier.ride.with[v]or{}))do Atelier.ride.leave(q,"blown")local _,h=rootOf(q)if h then R.damagePlayer(q,h,65)end end
end
if by and by~=v then
FIRE(footRemote,by,"note","ВЫ ВЗОРВАЛИ МАШИНУ ИГРОКА "..v.DisplayName)
Wanted.add(by,1.4,"car")
end
task.delay(2.3,function()
if not v.Parent then return end
if v:GetAttribute("OnFoot")then
v:SetAttribute("NoCar",true)v:SetAttribute("CarHealth",100)
if Atelier.hustle then Atelier.hustle.drop(v)end
FIRE(footRemote,v,"note",(by and by~=v and "ВАШУ МАШИНУ ВЗОРВАЛ "..by.DisplayName or "ВАША МАШИНА ВЗОРВАЛАСЬ").."  •  ОНА СНОВА В ПАРКИНГЕ")
else bust(v,kind or "blown",by and by~=v and by.DisplayName or nil)end
end)
return true
end
local function parked(v)return not carAt[v]or v:GetAttribute("NoCar")or v:GetAttribute("Studio")or v:GetAttribute("InParking")or(v:GetAttribute("ShopVisit")or 0)~=0 or(Atelier.calm[v]or 0)>os.clock()end
Atelier.byId={}for _,m in ipairs(require(store:WaitForChild("Motors")))do if m.id then Atelier.byId[m.id]=m end end
function Atelier.driven(p)local id=Atelier.hustle and Atelier.hustle.model(p)or p:GetAttribute("NYDOwnDriving")return id and Atelier.byId[id]or nil end
function Atelier.cannonCar(i)local m=type(i)=="number"and require(store.Motors)[i]return m and m.cannon==true or false end
Force.share=function(p)local m=Atelier.driven(p)return m and m.armour or 1 end
function Atelier.hurtCar(v,amount,by)
if parked(v)or amount<=0 then return end
if by and by~=v and Atelier.gang and(Atelier.gang.mates(by,v)or by:GetAttribute("Peace")or v:GetAttribute("Peace"))then return end 
amount*=Force.share(v)
local left=math.max(0,(v:GetAttribute("CarHealth")or 100)-amount)
if left<=0 then if by and by~=v and Atelier.gang then Atelier.gang.last[v]={p=by,t=os.clock()}pcall(Atelier.gang.fell,v)end Atelier.blow(v,by)else v:SetAttribute("CarHealth",left)end
if by then FIRE(armsRemote,by,"mark",left<=0 and 3 or 1)if stars(by)==0 then Wanted.add(by,1,"car")end end
end
function Atelier.carHit(p,uid,pos,q,dir)
local s=Atelier.shots[p]
if not s or os.clock()-s.t>1.2 or s.left<=0 or type(uid)~="number"or typeof(pos)~="Vector3"then return end
local v=Players:GetPlayerByUserId(uid)
if not v or v==p or parked(v)then return end
local car=carAt[v]+Vector3.new(0,2,0)local ok
for _,d in ipairs(s.dirs)do
local along=(car-s.origin):Dot(d)
if along>-9 and along<s.w.range and(s.origin+d*along-car).Magnitude<13 then ok=along break end
end
if not ok then return end
s.left-=1
if typeof(q)=="Vector3"and typeof(dir)=="Vector3"and q.Magnitude<4 and dir.Magnitude>.5 and dir.Magnitude<1.5 and v:GetAttribute("OnFoot")~=true then
Force.mark(v,Vector3.new(math.clamp(q.X,-1,1),math.clamp(q.Y,-1,1),math.clamp(q.Z,-1,1)),dir.Unit,p)
end
Atelier.hurtCar(v,s.w.damage*.22*Atelier.shoot.fade(s.k,s.w.range,math.max(0,ok)),p)
end
Force.spread=function(v,q,dir,by)
local at=carAt[v]if not at then return end
for _,peer in ipairs(Players:GetPlayers())do
if peer~=v and peer~=by then
local r=peer.Character and peer.Character:FindFirstChild("HumanoidRootPart")
local pos=peer:GetAttribute("OnFoot")and r and r.Position or carAt[peer]
if pos and(pos-at).Magnitude<420 then FIRE(armsRemote,peer,"carmark",v.UserId,q,dir)end
end
end
end
function Atelier.blaze(p,pos,w,params)
task.spawn(function()
for i=1,w.fire*2 do
if not p.Parent then return end
local seen={}
for _,b in ipairs(workspace:GetPartBoundsInRadius(pos,w.radius))do
local m=b:FindFirstAncestorOfClass("Model")local h=m and m:FindFirstChildOfClass("Humanoid")local r=h and m:FindFirstChild("HumanoidRootPart")
if r and h.Health>0 and not seen[m]and math.abs(r.Position.Y-pos.Y)<7 then
seen[m]=true
local who=Players:GetPlayerFromCharacter(m)local d=Vector3.new(r.Position.X-pos.X,0,r.Position.Z-pos.Z)
local block=workspace:Raycast(pos+Vector3.new(0,2,0),r.Position-pos-Vector3.new(0,2,0),params)
if d.Magnitude<=w.radius*.85 and(who==p or not block or block.Instance:IsDescendantOf(m))then
if who==p then R.damagePlayer(p,h,5,pos)
elseif who then if Atelier.gang then Atelier.gang.strike(p,who,h,9,pos)end
elseif not who then
m:SetAttribute("LastHit",d.Magnitude>.1 and d.Unit*.4 or Vector3.new(0,0,.4))
h:TakeDamage(i==1 and w.damage or 11)if i==1 or h.Health<=0 then FIRE(armsRemote,p,"mark",h.Health<=0 and 3 or 1)end
if h.Health<=0 then Wanted.fallen(p,m)end
end
end
end
end
for _,v in ipairs(Players:GetPlayers())do if not parked(v)and(carAt[v]-pos).Magnitude<w.radius+2 then Atelier.hurtCar(v,3.2,p)end end
task.wait(.5)
end
end)
end
function Atelier.detonate(f,pos)
if f.done then return end
if f.force then f.done=true Force.detonate(f,pos)return end
f.done=true Atelier.air[f.id]=nil
local p,w=f.p,f.w
if not p.Parent then return end
FIREALL(armsRemote,"blast",p.UserId,pos,w.radius,f.id,f.k)
if w.fire then Atelier.blaze(p,pos,w,f.params)return end
local seen={}
for _,b in ipairs(workspace:GetPartBoundsInRadius(pos,w.radius))do
local m=b:FindFirstAncestorOfClass("Model")
local h=m and m:FindFirstChildOfClass("Humanoid")
local r=h and m:FindFirstChild("HumanoidRootPart")
if r and h.Health>0 and not seen[m]then
seen[m]=true
local who=Players:GetPlayerFromCharacter(m)
local diff=r.Position-pos
local block=workspace:Raycast(pos,diff,f.params)
if diff.Magnitude<w.radius and(who==p or not block or block.Instance:IsDescendantOf(m))then
local hurt=w.damage*(1-(diff.Magnitude/w.radius)^2)
if who==p then R.damagePlayer(p,h,math.min(90,hurt*.7),pos) 
elseif who then if Atelier.gang and Atelier.gang.strike(p,who,h,hurt,pos)then FIRE(armsRemote,p,"mark",h.Health<=0 and 3 or 1)end
elseif not who then
m:SetAttribute("LastHit",diff/math.max(diff.Magnitude,.1))
h:TakeDamage(hurt)FIRE(armsRemote,p,"mark",h.Health<=0 and 3 or 1)
if h.Health<=0 then Wanted.fallen(p,m)end
end
end
end
end
for _,v in ipairs(Players:GetPlayers())do
if not parked(v)then
local d=math.max(0,(carAt[v]+Vector3.new(0,1.8,0)-pos).Magnitude-6)
if d<w.radius then Atelier.hurtCar(v,w.damage*(1-d/w.radius),p)end
end
end
end
function Atelier.report(p,id,pos)
local f=type(id)=="number"and Atelier.air[id]
if not f or f.p~=p or typeof(pos)~="Vector3"or pos~=pos then return end
local best=1e9
for t=0,math.min(7,os.clock()-f.t0+.5),.02 do best=math.min(best,(Atelier.shoot.arc(f.origin,f.v,f.w.drop,t)-pos).Magnitude)end
if best>9 or f.stop and(pos-f.origin).Magnitude>(f.stop-f.origin).Magnitude+9 then return end
Atelier.detonate(f,pos)
end
function Atelier.launch(p,c,k,w,origin,dir,params)
Atelier.serial+=1
local f={id=Atelier.serial,p=p,k=k,w=w,origin=origin,v=dir*w.arc+Vector3.new(0,(k=="grenade"or k=="molotov")and 20 or w.drop*(w.zero or 0)/w.arc/2,0),params=params,t0=os.clock()}
Atelier.air[f.id]=f
FIREALL(armsRemote,"fly",p.UserId,f.id,k,origin,f.v,w.drop)
Wanted.add(p,k=="molotov"and .7 or 1,"rocket")
BRIDGE("NYD_Shot").Event:Fire(p,origin,nil,origin+dir*6)
task.spawn(function()
local at,way,t=origin,0,0
while t<6.5 and way<w.range and not f.done do
task.wait(.033)t=os.clock()-f.t0
local to=Atelier.shoot.arc(origin,f.v,w.drop,t)local d=to-at
local hit=d.Magnitude>.01 and workspace:Raycast(at,d,params)
local contact=Force.rocket(p,k,at,hit and hit.Position or to)
if contact then Atelier.detonate(f,contact)return end
way+=d.Magnitude
if hit then at=hit.Position+hit.Normal*.16 break end
at=to
end
if f.done then return end
f.stop=at
task.wait(.45) 
Atelier.detonate(f,at)
end)
end
Atelier.armour=require(store:WaitForChild("Armour")).server({rootOf=rootOf,carAt=carAt,motor=Atelier.driven,launch=Atelier.launch})
Force.start(store,R,footRemote,bust,Atelier.detonate,require(script.Parent:WaitForChild("Cops")))
Force.downed=function(p,kind)Wanted.add(p,1,kind=="air"and "heli"or "armour")end
do
local ok,err=pcall(function()
for k,w in pairs(WEAPONS)do if not w.melee and not w.pass then require(store:WaitForChild("Guards")).TITLE[k]=w.title end end
Atelier.guards=require(store:WaitForChild("Guards")).start({R=R,store=store,cops=require(script.Parent:WaitForChild("Cops")),players=Players,give=Atelier.pick,say=function(p,text)FIRE(footRemote,p,"note",text)end,
against=function(p)local k=Atelier.gang and Atelier.gang.last[p]return k and os.clock()-k.t<15 and k.p.Parent and k.p or nil end})
Atelier.convoy=require(store:WaitForChild("Convoy")).server({R=R,store=store,players=Players,Guards=Atelier.guards,teller=require(script.Parent:WaitForChild("Teller")),
wallet=function(p,sum,why)return Economy.add(p,sum,why)end,wanted=function(op,...)local f=Wanted[op]return f and f(...)end})
Atelier.heist=require(store:WaitForChild("Heist")).server({R=R,store=store,players=Players,profile=profile,Force=Force,tide=require(script.Parent:WaitForChild("Teller")).door,
json=function(t)return HttpService:JSONEncode(t)end,mark=Atelier.changed,spend=function(p,sum)return Economy.spend(p,sum,"black_market")end,
add=function(p,sum,why)return Economy.add(p,sum,why)end,wanted=function(op,...)local f=Wanted[op]return f and f(...)end})
Atelier.liberty=require(store:WaitForChild("Liberty")).server({R=R,store=store,players=Players,Guards=Atelier.guards})
Atelier.gang=require(store:WaitForChild("Gang")).server({R=R,store=store,players=function()return Players:GetPlayers()end,profile=profile,Economy=Economy,Guards=Atelier.guards,place=Atelier.guards.place,
touch=function(p)local pr=profile[p]if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end,wanted=function(p,n,why)Wanted.add(p,n,why)end,
mates=function(p,q)local ride=Atelier.ride return ride~=nil and(ride.driver(p)==q or ride.driver(q)==p)end,hurt=function(p,h,damage,from)R.damagePlayer(p,h,damage,from)end,
event=function(p,kind)if Atelier.career then pcall(Atelier.career.event,p,kind)end end})
end)
if not ok then warn("[NYD] guards: "..tostring(err))end
end
Atelier.lastKind,Atelier.lastShot=setmetatable({},{__mode="k"}),setmetatable({},{__mode="k"})
Atelier.bloom,Atelier.asked=setmetatable({},{__mode="k"}),setmetatable({},{__mode="k"})
Atelier.shoot=require(store:WaitForChild("Arms"))
task.spawn(function() 
while true do task.wait(1.5)for _,p in ipairs(Players:GetPlayers())do local pr=profile[p]if pr and not pr.armsSent then pr.armsSent=true local n=type(pr.life)=="table"and pr.life.arms if type(n)=="number"then p:SetAttribute("ArmsPrefs",n)end end end end
end)
SRV(armsRemote):Connect(function(p,op,origin,direction,ads,requestTool,target,offset)
if op=="prefs"or op=="stance"then
local a=Atelier.asked[p]or{}Atelier.asked[p]=a
if os.clock()-(a[op]or -9)<(op=="prefs"and .9 or .12)then if op=="prefs"or origin==true then return end end
a[op]=os.clock()
if op=="stance"then p:SetAttribute("Crouch",origin==true and p:GetAttribute("OnFoot")==true and true or nil)
elseif type(origin)=="number"and origin%1==0 and origin>=1100 and origin<=5513 then
local pr=profile[p]if not pr then return end
pr.life=type(pr.life)=="table"and pr.life or{}pr.life.arms=origin pr.rev=(pr.rev or 0)+1 dirty[p]=true p:SetAttribute("ArmsPrefs",origin)
end
return
end
if op=="boom"then Atelier.report(p,origin,direction)return end
if op=="carhit"then Atelier.carHit(p,origin,direction,ads,requestTool)return end
if op=="copcar"then 
Atelier.copcar=Atelier.copcar or setmetatable({},{__mode="k"})
if os.clock()-(Atelier.copcar[p]or -9)>.7 then Atelier.copcar[p]=os.clock()Wanted.add(p,1,"police_car")end
return
end
if op~="fire"and op~="reload"then return end
local c=p.Character
local root,h=rootOf(p)
local tool=c and c:FindFirstChildWhichIsA("Tool")
local k=tool and tool:GetAttribute("Kind")
if not(root and h and WEAPONS[k]and profile[p]and h.Health>0 and p:GetAttribute("OnFoot"))then return end
if tool~=requestTool or not(k=="pistol"or profile[p].owned[k]or profile[p].found and profile[p].found[k])then return end
if op=="reload"then
if p:GetAttribute("InStore")then return end
local pr=profile[p]
if(pr.lastRequest or -9)+.2<os.clock()then pr.lastRequest=os.clock()Atelier.reload(p,tool)end
return
end
if p:GetAttribute("InStore")or p:GetAttribute("InApartment")or typeof(origin)~="Vector3"or typeof(direction)~="Vector3"then return end
local host=Atelier.ride and Atelier.ride.driver(p)or nil 
local reach=10 if host then reach=26+math.min(150,(root.AssemblyLinearVelocity.Magnitude)*.6)end
if not((origin-root.Position).Magnitude<=reach and direction.Magnitude>=.5 and direction.Magnitude<2)then return end
local now=workspace:GetServerTimeNow()
if Atelier.lastKind[p]~=k and now-(Atelier.lastShot[p]or 0)>.2 then shotAt[p]=math.min(shotAt[p]or 0,now)end
if now<(shotAt[p]or 0)-math.min(.11,WEAPONS[k].rate*.8)then return end
local spec=Atelier.tune(profile[p],k)
if not Atelier.use(p,tool,k,spec,now)then return end
Atelier.lastKind[p]=k Atelier.lastShot[p]=now
local gap=now-(shotAt[p]or 0)shotAt[p]=math.max(now,shotAt[p]or 0)+spec.rate
if spec.melee then
local look=Vector3.new(direction.X,0,direction.Z)
look=look.Magnitude>.01 and look.Unit or root.CFrame.LookVector
local checked,ray={},RaycastParams.new()ray.FilterDescendantsInstances={c}
for _,piece in ipairs(workspace:GetPartBoundsInRadius(root.Position,spec.range+2))do
local model=piece:FindFirstAncestorOfClass("Model")
local m=model and model:FindFirstChildOfClass("Humanoid")
if not m or checked[m]then continue end
checked[m]=true
if m:IsA("Humanoid")and m.Health>0 and m.Parent~=c then
local who=Players:GetPlayerFromCharacter(m.Parent)
local r=m.Parent:FindFirstChild("HumanoidRootPart")
if r then
local d=r.Position-root.Position
local wall=workspace:Raycast(root.Position,d,ray) 
if d.Magnitude<spec.range and d.Magnitude>.1 and look:Dot(Vector3.new(d.X,0,d.Z).Unit)>.45 and(not wall or wall.Instance:IsDescendantOf(m.Parent))then
if who then if Atelier.gang and Atelier.gang.strike(p,who,m,spec.damage,root.Position)then FIREALL(armsRemote,"melee",p.UserId,r.Position,m.Health<=0)end continue end
m.Parent:SetAttribute("LastHit",look*.8)
m:TakeDamage(spec.damage)
if spec.damage>=25 then m:ChangeState(Enum.HumanoidStateType.FallingDown)end
if m.Health<=0 then Wanted.fallen(p,m.Parent)end
FIREALL(armsRemote,"melee",p.UserId,r.Position,m.Health<=0)
end
end
end
end
return
end
local params=RaycastParams.new()
params.FilterType=Enum.RaycastFilterType.Exclude
params.FilterDescendantsInstances={c}params:AddToFilter(R.glass)
local base=direction.Unit
local eye=host and origin or root.Position+Vector3.new(0,1.45,0)
local occluded=not host and workspace:Raycast(eye,origin-eye,params)
if occluded then origin=eye end
if spec.arc then Atelier.launch(p,c,k,spec,origin,base,params)return end
if typeof(target)=="Instance"and target:IsA("BasePart")and target.Name=="HumanoidRootPart"and typeof(offset)=="Vector3"and offset.Magnitude<4.5 and target:IsDescendantOf(workspace)then
local m=target.Parent local th=m and m:FindFirstChildOfClass("Humanoid")
local want=target.Position+offset-origin local along=want:Dot(base)
if th and th.Health>0 and along>0 and want.Magnitude<=spec.range
and(want-base*along).Magnitude<=1.2+math.min(target.AssemblyLinearVelocity.Magnitude,24)*.3 then base=want.Unit end
end
local bloom=Atelier.shoot.bloom(Atelier.bloom[p],math.max(0,gap+spec.rate),0)Atelier.bloom[p]=Atelier.shoot.bloom(bloom,0,1)
local vel=root.AssemblyLinearVelocity
spec.spread=Atelier.shoot.cone(spec.spread,spec.pellets,ads==true,host and 7 or Vector3.new(vel.X,0,vel.Z).Magnitude,p:GetAttribute("Crouch")==true,bloom,spec.hip,spec.sharp,spec.rest,spec.hipk)
local rng=Random.new()
local batch={}
local last={t=os.clock(),origin=origin,dirs={},left=spec.pellets,k=k,w=spec}Atelier.shots[p]=last
for i=1,spec.pellets do
local dir=base
if spec.spread>0 then
dir=(base+Vector3.new(rng:NextNumber(-1,1),rng:NextNumber(-1,1),rng:NextNumber(-1,1))*spec.spread).Unit
end
last.dirs[i]=dir
local result,hitPos=Atelier.shoot.cast(origin,dir,spec.range,spec.speed or 3000,spec.zero or 0,params)
local part=result and result.Instance
local struck=false
if part then
local model=part:FindFirstAncestorOfClass("Model")
local victim=model and model:FindFirstChildOfClass("Humanoid")
if victim and victim.Health>0 and not Players:GetPlayerFromCharacter(model)and spec.taser then
struck=1
victim.PlatformStand=true
local expires=os.clock()+4
model:SetAttribute("Tased",expires)
task.delay(4,function()
if victim.Parent and model:GetAttribute("Tased")==expires then
victim.PlatformStand=false model:SetAttribute("Tased",nil)
end
end)
if model:GetAttribute("Police")then Wanted.add(p,1,"taser")end
elseif victim and victim.Health>0 and Players:GetPlayerFromCharacter(model)then 
local head=part.Name=="Head"
if not spec.taser and Atelier.gang and Atelier.gang.strike(p,Players:GetPlayerFromCharacter(model),victim,spec.damage*(head and 1.8 or 1)*Atelier.shoot.fade(k,spec.range,(hitPos-origin).Magnitude),origin)then struck=victim.Health<=0 and(head and 4 or 3)or head and 2 or 1 end
elseif victim and victim.Health>0 and not Players:GetPlayerFromCharacter(model)then
local head=part.Name=="Head"
model:SetAttribute("LastHit",dir*(spec.pellets>1 and .7 or 1))
victim:TakeDamage(spec.damage*(head and 2.6 or 1)*Atelier.shoot.fade(k,spec.range,(hitPos-origin).Magnitude))
struck=victim.Health<=0 and(head and 4 or 3)or head and 2 or 1
if victim.Health<=0 then Wanted.fallen(p,model)end
end
end
batch[i]={hitPos,part~=nil,struck,math.floor(spec.damage/30*Atelier.shoot.fade(k,spec.range,(hitPos-origin).Magnitude)*100+.5)/100}
if i==1 then
Wanted.add(p,stars(p)==0 and 1 or .07,"shots")
BRIDGE("NYD_Shot").Event:Fire(p,origin,part,hitPos)
end
end
if spec.taser then
local first=batch[1]
FIREALL(armsRemote,"taser",p.UserId,origin,first[1],first[2],first[3])
else
FIREALL(armsRemote,"volley",p.UserId,origin,batch,tool:GetAttribute("Suppressed")==true,tool:GetAttribute("Kind"))
end
end)
function Cops.deploy(p,at,yaw)
if stars(p)<1 then return end
local target=p:GetAttribute("OnFoot")and(rootOf(p))and rootOf(p).Position or carAt[p]
if not target or not((at-target).Magnitude<=170)then return end
p:SetAttribute("PatrolYaw",type(yaw)=="number"and yaw==yaw and math.abs(yaw)<100 and yaw or nil)
p:SetAttribute("PatrolAt",at)
p:SetAttribute("PatrolTime",workspace:GetServerTimeNow())
end
function Cops.runover(p,model)
local car=carAt[p]
local patrol=workspace:FindFirstChild("MidtownPatrol")
if not car or not patrol or not model:IsDescendantOf(patrol)or p:GetAttribute("OnFoot")then return end
local h=model:FindFirstChildOfClass("Humanoid")
local root=model:FindFirstChild("HumanoidRootPart")
if h and root and h.Health>0 and(root.Position-car).Magnitude<18 then
h:TakeDamage(100)
Wanted.add(p,1,"runover")
end
end
do
local ok,err=pcall(function()
local A=Atelier.auctionModule
if not A then return end
local function ready()return Atelier.motors.sourceReady(Atelier.sourceCars[A.ID])end
Atelier.auction=A.server({Motors=Atelier.motors,profile=profile,store=store,rootOf=rootOf,stars=stars,
players=function()return Players:GetPlayers()end,
note=function(p,msg)FIRE(footRemote,p,"note",msg)end,
settle=function(p,token,amount)
return A.commitWallet({profile=profile,wallets=wallets,dirty=dirty,jobId=game.JobId,ready=ready,
now=os.time,sleep=task.wait,active=function(q)return q.Parent~=nil and not leaving[q.UserId]end,
publish=publish,temporary=function(q)if q.Parent then q:SetAttribute("WalletTemporary",true)end end,
readLatest=function(key)
local opts=Instance.new("DataStoreGetOptions")opts.UseCache=false
return wallets:GetAsync(key,opts)
end},p,token,amount)
end})
end)
if not ok then warn("[NYD] auction: "..tostring(err))end
ok,err=pcall(function()
Atelier.estate=require(store:WaitForChild("Estate")).server({R=R,copter=function()return Atelier.copter end,Motors=require(store:WaitForChild("Motors")),Economy=Economy,PRICES=PRICES,profile=profile,
store=store,foot=footRemote,stars=stars,rootOf=rootOf,toCar=toCar,carAt=carAt,auction=Atelier.auction,Market=require(store:WaitForChild("Market")),players=function()return Players:GetPlayers()end,
showcaseParking=function(p)return Atelier.showcaseParking[p],Atelier.showcaseIndex[p],carStamp[p]end,
hustle=function()return Atelier.hustle end,career=Atelier.career,
touch=function(p)local pr=profile[p]if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end,
place=function(p,pos,yaw)carAt[p]=pos carBearing[p]=yaw carStamp[p]=os.clock()p:SetAttribute("CarPos",pos)end,
prompt=function(part,action,object,key,hold,offset)
local pr=Instance.new("ProximityPrompt")pr.ActionText=action pr.ObjectText=object or ""pr.HoldDuration=hold or .3 pr.MaxActivationDistance=7 pr.Style=Enum.ProximityPromptStyle.Custom
pr.RequiresLineOfSight=false pr.KeyboardKeyCode=key if offset then pr.UIOffset=offset end pr.Parent=part
return pr
end})
end)
if not ok then warn("[NYD] estate: "..tostring(err))end
ok,err=pcall(function()Atelier.aurora=require(store:WaitForChild("Aurora")).server({R=R,store=store,players=function()return Players:GetPlayers()end,spend=function(p,sum)return Economy.spend(p,sum,"aurora")end,note=function(p,text)FIRE(footRemote,p,"note",text)end,
seat=function(cf,parent)local q=Instance.new("Seat")q.Name="AuroraSeat"q.Anchored=true q.CanCollide=false q.Transparency=1 q.Size=Vector3.new(2.4,.3,2.2)q.CFrame=cf q.Parent=parent end})end)
if not ok then warn("[NYD] aurora: "..tostring(err))end
if workspace:GetAttribute("NYDWinter")then
ok,err=pcall(function()Atelier.winter=Winter.server({R=R,store=store,players=function()return Players:GetPlayers()end,profile=function(p)return profile[p]end,pay=function(p,sum)Economy.add(p,sum,"gift")end,touch=function(p)local pr=profile[p]if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end,note=function(p,text)FIRE(footRemote,p,"note",text)end})end)
if not ok then warn("[NYD] winter: "..tostring(err))end
end
ok,err=pcall(function()Atelier.perks=require(store:WaitForChild("Perks")).server({store=store,players=function()return Players:GetPlayers()end,profile=profile,publish=publish,
owner=function(p)return p.UserId==game.CreatorId or profile[p]~=nil and profile[p].boss==true end,note=function(p,text)FIRE(footRemote,p,"note",text)end,
gun=function(p,k,on)local pr=profile[p]if on and not pr.owned[k]then pr.owned[k]=true local bag=p:FindFirstChild("Backpack")if bag and p.Character and p:GetAttribute("OnFoot")then pcall(Atelier.giveWeapon,p,k)end elseif not on and pr.owned[k]then pr.owned[k]=nil pr.ammo[k]=nil end end,
calls={scooter=function(p)return Atelier.copter and Atelier.copter.call(p)end,
guard=function(p)if p:GetAttribute("OnFoot")~=true then FIRE(footRemote,p,"note","ВЫЙДИТЕ ИЗ МАШИНЫ, ОХРАНА ПОДОЙДЁТ")return end
if Atelier.guards.escorted(p)then FIRE(footRemote,p,"note","ОХРАНА УЖЕ РЯДОМ")return end
local t=os.clock()Atelier.bodyAt=Atelier.bodyAt or setmetatable({},{__mode="k"})if t-(Atelier.bodyAt[p]or -999)<150 then FIRE(footRemote,p,"note","НОВАЯ СМЕНА ВЫЕДЕТ ЧЕРЕЗ "..math.ceil(150-t+Atelier.bodyAt[p]).." С")return end
Atelier.bodyAt[p]=t FIRE(footRemote,p,"note","ОХРАНА НА МЕСТЕ")return Atelier.guards.escort(p)end}})
end)
if not ok then warn("[NYD] perks: "..tostring(err))end
ok,err=pcall(function()
local Market,EstateM=require(store:WaitForChild("Market")),require(store:WaitForChild("Estate"))local yard for _,d in ipairs(R.dealers)do if d.id=="yard"then yard=EstateM.frame(R,d)end end
local hall_ local board=function()hall_=hall_ or workspace:FindFirstChild("NYDHall_yard")Market.boards(hall_,workspace:GetAttribute("NYDMarket"),Atelier.byId,EstateM.money)end
Atelier.market=Market.server({changed=board,store=store,Motors=require(store:WaitForChild("Motors")),Works=require(store:WaitForChild("Works")),Economy=Economy,PRICES=PRICES,profile=profile,publish=publish,
save=function(p)task.spawn(saveWallet,p)end,touch=function(p)local pr=profile[p]if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end,
guest=function(p)return Atelier.estate and Atelier.estate.guests and Atelier.estate.guests.isGuest(p)or false end,stars=stars,rootOf=rootOf,players=function()return Players:GetPlayers()end,
share=function(p)if Atelier.estate and Atelier.estate.share then Atelier.estate.share(p)end end,note=function(p,text)FIRE(footRemote,p,"note",text)end,
step=function(p)local at=carAt[p]if not at or not Atelier.estate then return false end local q=yard:PointToObjectSpace(at)if math.abs(q.X)>66 or q.Z<-122 or q.Z>76 then return false end
return Atelier.estate.leaveAt(p,yard*CFrame.new(Market.PAD.x-13.5,3.4,Market.PAD.z+4)*CFrame.Angles(0,math.pi,0))end})
task.spawn(function()for _=1,120 do board()if hall_ then return end task.wait(1.5)end end)
end)
if not ok then warn("[NYD] market: "..tostring(err))end
ok,err=pcall(function()require(store:WaitForChild("Radio")).server({store=store,profile=profile,touch=function(p)local pr=profile[p]if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end})end)
if not ok then warn("[NYD] radio: "..tostring(err))end
end
local function daily(p)
local t0=os.clock()while p.Parent and not profile[p]and os.clock()-t0<60 do task.wait(1)end 
local pr=profile[p]
if not pr then return end
local today=math.floor(os.time()/86400)
if pr.daily~=today then
pr.daily=today
Economy.add(p,2500,"daily")
task.delay(4,function()if p.Parent then FIRE(footRemote,p,"note","ЕЖЕДНЕВНЫЙ БОНУС  +$2,500")end end)
end
end
Players.PlayerAdded:Connect(function(p)task.delay(3,daily,p)end)
for _,p in ipairs(Players:GetPlayers())do task.delay(3,daily,p)end
task.spawn(function()
while true do
task.wait(300)
for _,p in ipairs(Players:GetPlayers())do
if profile[p]then
Economy.add(p,500,"paycheck")
FIRE(footRemote,p,"note","ЗАРПЛАТА ЗА 5 МИНУТ В ГОРОДЕ  +$500")
end
end
end
end)
do
local M=Enum.Material
local model=Instance.new("Model")model.Name="NYDGunStore"model.Parent=workspace
local doorCF=CFrame.new(-10287,0,1127.4)
local base=CFrame.new(-10287,40,1164) 
local function rgb(r,g,b)return Color3.fromRGB(r,g,b)end
local function part(cf,size,color,mat,o)
local p=Instance.new(o and o.class or "Part")
p.Anchored=true p.CanTouch=false p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth
p.Size=size p.CFrame=cf p.Color=color p.Material=mat or M.SmoothPlastic
if o then
if o.shape then p.Shape=o.shape end
if o.alpha then p.Transparency=o.alpha end
if o.ghost then p.CanCollide=false p.CanQuery=false end
end
p.Parent=model
return p
end
local function at(x,y,z)return base*CFrame.new(x,y,z)end
local function sign(p,face,text,color)
local g=Instance.new("SurfaceGui")g.Face=face g.LightInfluence=0 g.Brightness=1.8
local t=Instance.new("TextLabel")t.Size=UDim2.fromScale(1,1)t.BackgroundTransparency=1 t.TextScaled=true
t.Font=Enum.Font.GothamBlack t.Text=text t.TextColor3=color t.Parent=g
g.Parent=p
end
local function prompt(p,action,object)
local pr=Instance.new("ProximityPrompt")pr.ActionText=action pr.ObjectText=object pr.HoldDuration=.3
pr.Style=Enum.ProximityPromptStyle.Custom pr.MaxActivationDistance=7 pr.RequiresLineOfSight=false pr.Parent=p
return pr
end
local function note(p,text)FIRE(footRemote,p,"note",text)end
local function move(p,cf)local root=rootOf(p)if root and not root.Anchored then root.AssemblyLinearVelocity=Vector3.zero root.CFrame=cf end end
local Rooms=require(store:WaitForChild("Rooms"))
local frontCF=doorCF*CFrame.Angles(0,math.pi,0)
Rooms.raise("front_arms",frontCF,{parent=model})Rooms.raise("room_arms",base,{parent=model})
local function spotAt(cf,name)local p=part(cf,Vector3.new(1,1,1),rgb(0,0,0),nil,{alpha=1,ghost=true})p.Name=name return p end
local door=spotAt(Rooms.mark("front_arms",frontCF,"door"),"ArmsDoor")
local enter=prompt(door,"Войти","LIBERTY ARMS  •  оружие и броня")
task.spawn(function() 
local cast=game:GetService("ReplicatedStorage"):WaitForChild("NYDSellerCast",120)local src=cast and cast:WaitForChild("Seller3",60)
if not src then return end
local clerk=src:Clone()clerk.Name="Продавец"local h=clerk:FindFirstChildOfClass("Humanoid")if not h then return end
h.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None h.MaxHealth=1e9 h.Health=1e9 clerk.HumanoidRootPart.Anchored=true
clerk:PivotTo(Rooms.mark("room_arms",base,"clerk"))clerk.Parent=model
local idle=Instance.new("Animation")idle.AnimationId="rbxassetid://507766666"local an=h:FindFirstChildOfClass("Animator")or Instance.new("Animator",h)
local ok,tr=pcall(an.LoadAnimation,an,idle)if ok then tr.Looped=true tr:Play()end
end)
local function waitShelf()
local f=game:GetService("ReplicatedStorage"):WaitForChild("NYDAssets",60)
local t0=os.clock()
while f and not f:GetAttribute("Ready")and os.clock()-t0<90 do task.wait(1)end
end
task.spawn(function()
waitShelf()
for _,p in ipairs(Players:GetPlayers())do
for _,holder in ipairs({p:FindFirstChild("Backpack"),p.Character})do
if holder then for _,t in ipairs(holder:GetChildren())do
if t:IsA("Tool")and t:GetAttribute("Kind")and not t:GetAttribute("Real")then
local kind=t:GetAttribute("Kind")
if WEAPONS[kind]then
local replacement=gun(kind,p)
if replacement:GetAttribute("Real")and p:FindFirstChild("Backpack")then
local human=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
local held=holder==p.Character
t:Destroy()replacement.Parent=p.Backpack
if held and human and human.Health>0 then human:EquipTool(replacement)end
else replacement:Destroy()end
end
end
end end
end
end
end)
local terminal=spotAt(Rooms.mark("room_arms",base,"terminal"),"ArmsTerminal")
local cat=prompt(terminal,"Открыть каталог","LIBERTY ARMS")cat.MaxActivationDistance=16 cat.HoldDuration=0
TRIG(cat):Connect(function(p)if p:GetAttribute("InStore")then FIRE(armsRemote,p,"catalog")end end)
local inner=spotAt(Rooms.mark("room_arms",base,"out"),"ArmsOut")
local leave=prompt(inner,"Выйти на улицу","LIBERTY ARMS")
TRIG(enter):Connect(function(p)
if not p:GetAttribute("OnFoot")then return end
local root=rootOf(p)
if not root or(root.Position-door.Position).Magnitude>14 then return end
if stars(p)>0 then note(p,"С РОЗЫСКОМ НЕ ОБСЛУЖИВАЕМ  •  ОТОРВИТЕСЬ ОТ ПОЛИЦИИ")return end
local human=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
if human then human:UnequipTools()end
p:SetAttribute("Room","arms")p:SetAttribute("InStore",true)
move(p,Rooms.mark("room_arms",base,"in"))
end)
TRIG(leave):Connect(function(p)
if not p:GetAttribute("InStore")then return end
p:SetAttribute("InStore",false)
move(p,doorCF*CFrame.new(0,3.5,-5))
end)
end
do
local ok,NY=pcall(function()return require(game:GetService("ReplicatedStorage"):WaitForChild("Apex"):WaitForChild("Midtown"))end)
local okR,Reg=pcall(function()return require(game:GetService("ReplicatedStorage"):WaitForChild("Apex"):WaitForChild("Region"))end)
if ok and okR and NY and NY.patrolLots then
local roofs=Instance.new("Folder")roofs.Name="NYDRoofs"roofs.Parent=workspace
local list=NY.roofs(Reg)
local function make(L)
L.h+=1.17
local door=Instance.new("Part")
door.Anchored=true door.Size=Vector3.new(4.6,8,.3)door.Color=Color3.fromRGB(60,64,70)door.Material=Enum.Material.DiamondPlate
door.CFrame=L.t*CFrame.new(L.w/2-7,4,-6.2)door.Parent=roofs
local recess=Instance.new("Part")
recess.Size=Vector3.new(5.3,8.35,6.1)recess.Material=Enum.Material.Concrete
recess.Color=Color3.fromRGB(90,95,101)recess.Anchored=true
recess.CFrame=door.CFrame*CFrame.new(0,.14,3.2)recess.Parent=roofs
local sign=Instance.new("SurfaceGui")sign.Face=Enum.NormalId.Front sign.LightInfluence=1
local t=Instance.new("TextLabel")t.Position=UDim2.fromScale(.24,.2)t.Size=UDim2.fromScale(.52,.075)t.BackgroundColor3=Color3.fromRGB(176,140,82)t.TextScaled=true
t.Font=Enum.Font.GothamBold t.TextColor3=Color3.fromRGB(38,30,20)t.Text="НА КРЫШУ"t.Parent=sign sign.Parent=door
local up=Instance.new("ProximityPrompt")up.ActionText="Подняться на крышу"up.ObjectText="Служебная лестница"
up.Style=Enum.ProximityPromptStyle.Custom up.HoldDuration=.4 up.MaxActivationDistance=6 up.RequiresLineOfSight=false up.Parent=door
local slab=Instance.new("Part")
slab.Name="RoofDeck"slab.Size=Vector3.new(L.w,.35,L.d)
slab.Material=Enum.Material.Concrete slab.Color=Color3.fromRGB(105,107,115)
slab.Anchored=true slab.CFrame=L.t*CFrame.new(0,L.h-.14,L.d/2)slab.Parent=roofs
local hut=Instance.new("Part")
hut.Anchored=true hut.Size=Vector3.new(7,8,6)hut.Color=Color3.fromRGB(150,146,138)hut.Material=Enum.Material.Concrete
hut.CFrame=L.t*CFrame.new(L.w/2-9,L.h+4,8)hut.Parent=roofs
local exit=Instance.new("Part")
exit.Anchored=true exit.Size=Vector3.new(3.4,6.4,.2)exit.Color=Color3.fromRGB(60,64,70)exit.Material=Enum.Material.DiamondPlate
exit.CFrame=hut.CFrame*CFrame.new(0,-.8,-3.1)exit.Parent=roofs
local down=Instance.new("ProximityPrompt")down.ActionText="Спуститься"down.ObjectText="Служебная лестница"
down.Style=Enum.ProximityPromptStyle.Custom down.HoldDuration=.3 down.MaxActivationDistance=6 down.RequiresLineOfSight=false down.Parent=exit
for _,e in ipairs({{0,L.d,L.w,.6},{0,0,L.w,.6},{-L.w/2,L.d/2,.6,L.d},{L.w/2,L.d/2,.6,L.d}})do
local wall=Instance.new("Part")wall.Anchored=true wall.Size=Vector3.new(e[3],2.2,e[4])
wall.Color=Color3.fromRGB(120,116,110)wall.Material=Enum.Material.Concrete
wall.CFrame=L.t*CFrame.new(0,L.h+1.1,e[2])wall.Parent=roofs
end
TRIG(up):Connect(function(p)
local root=rootOf(p)
if not p:GetAttribute("OnFoot")or not root or(root.Position-door.Position).Magnitude>12 then return end
root.AssemblyLinearVelocity=Vector3.zero
root.CFrame=hut.CFrame*CFrame.new(0,0,-6.5)*CFrame.Angles(0,math.pi,0)
end)
TRIG(down):Connect(function(p)
local root=rootOf(p)
if not root or(root.Position-exit.Position).Magnitude>12 then return end
root.AssemblyLinearVelocity=Vector3.zero
root.CFrame=door.CFrame*CFrame.new(0,0,-3.6)*CFrame.Angles(0,math.pi,0)
end)
end
for k=1,math.min(28,#list)do pcall(make,list[k])end
end
end
_G.NYDWeapons=WEAPONS
do
local A=Atelier
local aid={{id="vest",title="Лёгкая защита • 50",price=280,armor=50},{id="armor",title="Бронежилет • 100",price=500,armor=100},{id="medkit",title="Аптечка",price=150}}
local function location(p)
local r,h=rootOf(p)
if not r or not h or h.Health<=0 or not p:GetAttribute("OnFoot")then return end
if p:GetAttribute("InStore")and(r.Position-Vector3.new(-10287,43.4,1161)).Magnitude<=18 then return "arms",h end
local dark=A.heist and A.heist.at if dark and(r.Position-dark).Magnitude<=26 then return "black",h end 
end
local function pack(pr,k,w,full)
local r=A.rounds(pr,k,w)
local n=math.min(math.max(0,w.limit-r.stock),full and w.limit or w.pack)
return n,n*w.cost
end
local function owns(pr,k)return k=="pistol"or pr.owned[k]==true end
local function sells(mode,k,pr)if WEAPONS[k].pass then return mode=="black"and pr~=nil and pr.owned[k]==true end return(mode=="black")==(WEAPONS[k].black==true)end 
function _G.NYDCatalog(p)
local pr=profile[p]local mode=location(p)
if not mode or not pr then return end
local out={mode=mode,cash=pr.cash,items={},temporary=pr.readOnly,armor=p:GetAttribute("Armor")or 0}
for _,a in ipairs(mode=="black"and{}or aid)do
table.insert(out.items,{id=a.id,title=a.title,price=a.price,group="Снаряжение",supply=true,armor=a.armor})
end
for _,k in ipairs(ORDER)do
if not sells(mode,k,pr)then continue end
local w=A.tune(pr,k)
local e={id=k,title=w.title,price=w.price or 0,owned=owns(pr,k),mods={},damage=w.damage,mag=w.mag,rate=w.rate,reload=w.reload,
range=w.range,kick=w.kick,spread=w.spread,pellets=w.pellets,shells=w.shells,group=w.arc and "Спецсерия"or w.melee and "Ближний бой"or w.auto and "Автоматическое"or "Оружие"}
e.kind=k e.base=table.clone(WEAPONS[k])e.boss=pr.boss
if not w.melee then local f=A.fitOf(pr,k)e.fit=A.Guns.pack(A.Guns.clean(k,f.on))e.own={}for id in pairs(f.own)do e.own[#e.own+1]=id end end
table.insert(out.items,e)
if w.melee or not e.owned then continue end
local r=A.rounds(pr,k,w)
e.clip=r.clip e.stock=r.stock e.limit=w.limit
for _,full in ipairs({false,true})do
local n,price=pack(pr,k,w,full)
if n>0 and(not full or n>w.pack)then
table.insert(e.mods,{id=(full and "fill_"or "pack_")..k,title=(full and "До полного запаса"or "Упаковка").."  +"..n,price=price,desc="Запас "..r.stock.." / "..w.limit})
end
end
end
return out
end
local function buy(p,pr,id)
if pr.owned[id]then return true end
if not Economy.spend(p,PRICES[id],id)then return false end
pr.owned[id]=true publish(p)return true
end
local function toolFor(p,k)
for _,holder in ipairs({p.Character,p:FindFirstChild("Backpack")})do
for _,t in ipairs(holder:GetChildren())do if t:IsA("Tool")and t:GetAttribute("Kind")==k then return t end end
end
end
function _G.NYDArmsBuy(p,id)
local mode,h=location(p)local pr=profile[p]
if not mode or not pr or#id>48 then return "away"end
if os.clock()<(pr.debounce or 0)then return "wait"end
pr.debounce=os.clock()+.18
for _,a in ipairs(mode=="black"and{}or aid)do
if id==a.id then
local current=p:GetAttribute("Armor")or 0
if(a.armor and current>=a.armor)or(not a.armor and h.Health>=100)then return "full"end
if not Economy.spend(p,a.price,id)then return "cash"end
if a.armor then p:SetAttribute("Armor",a.armor)
else h.Health=100 end
return true
end
end
local op,k=id:match("^(%a+)_(%w+)$")
if(op=="pack"or op=="fill")and WEAPONS[k]and not WEAPONS[k].melee and owns(pr,k)and sells(mode,k,pr)then
local w=A.tune(pr,k)local n,cost=pack(pr,k,w,op=="fill")
if n<1 then return "full"end
if not Economy.spend(p,cost,id)then return "cash"end
local r=A.rounds(pr,k,w)r.stock+=n
local t=toolFor(p,k)if t then A.sync(t,r)end
return true
end
local kind,slot,part=id:match("^fit_(%w+)_(%w+)_(%w+)$")
if kind then 
if not WEAPONS[kind]or WEAPONS[kind].melee or not sells(mode,kind)then return "error"end
if not owns(pr,kind)then return "gun"end
local f=A.fitOf(pr,kind)
if part=="none"then f.on[slot]=nil
else
if not A.Guns.fits(kind,slot,part)then return "error"end
if not f.own[part]and not pr.boss then
if not Economy.spend(p,A.Guns.price(kind,part),id)then return "cash"end
f.own[part]=true
end
f.on[slot]=part
end
A.changed(p,pr)
local t=toolFor(p,kind)
if t then t:Destroy()end
A.rounds(pr,kind,A.tune(pr,kind))
giveWeapon(p,kind)
return true
elseif WEAPONS[id]and sells(mode,id)then
if not owns(pr,id)and not buy(p,pr,id)then return "cash"end
giveWeapon(p,id)return true
end
return "error"
end
end
require(store:WaitForChild("Airport")).server(R)
Atelier.copter=require(store:WaitForChild("Copter")).server({R=R,store=store,profile=profile,dirty=dirty,Economy=Economy,saveWallet=saveWallet,rootOf=rootOf,stars=stars,bust=bust,
down=function(p,id)if Atelier.estate then Atelier.estate.fromRoof(p,id)end end})

HOOK({copter=Atelier.copter,liberty=Atelier.liberty,convoy=Atelier.convoy,heist=Atelier.heist,guards=Atelier.guards,pick=Atelier.pick,force=Force,giveWeapon=giveWeapon,profile=profile,WEAPONS=WEAPONS,loadWallet=loadWallet,saveWallet=saveWallet,dirty=dirty,job=game.JobId,career=Atelier.career,auction=Atelier.auction,economy=Economy,boutique=Boutique,estate=Atelier.estate,atelier=Atelier})
end,function(e) return debug.traceback(tostring(e),2) end) end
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
local PlayersMock=proxy(Players,{LocalPlayer=me,GetPlayers=function()if PART and PART.ride84 then return allTestPlayers()end return guestTestPlayers end,GetPlayerByUserId=function(_,id)
if not PART or PART.showcase64 or PART.ride84 then for _,p in ipairs(guestTestPlayers)do if p.UserId==id and p.Parent then return p end end end
return Players:GetPlayerByUserId(id)
end})
local ClientGame=proxy(REAL,{GetService=function(_,n)
if n=="Players"then return PlayersMock elseif n=="UserInputService"then return Input elseif n=="RunService"then return Run elseif n=="ReplicatedStorage"then return RSMock
elseif n=="GuiService"then return setmetatable({GetGuiInset=function()return Vector2.new(0,_G.NYDINSET or 0),Vector2.zero end,MenuOpened=signal()},{__index=function()return function()end end})
elseif n=="StarterGui"or n=="ContextActionService"or n=="ContentProvider"or n=="HapticService"then return quiet
elseif n=="ScriptContext"then return{Error=signal()}end
return REAL:GetService(n)end})
if not workspace.CurrentCamera then local c=Instance.new("Camera")c.Parent=workspace pcall(function()workspace.CurrentCamera=c end)end
local VIEW=Vector2.new(1,1)
local camCache,camReal
local function CAM()
local c=workspace.CurrentCamera
if c~=camReal then camReal=c camCache=setmetatable({},{__index=function(_,k)if k=="ViewportSize"then return VIEW end local v=c[k]if type(v)=="function"then return function(_,...)return v(c,...)end end return v end,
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
module("Dents").install(G) 
local Shell=module("Shell")
G.auto=input.TouchEnabled and 2 or 3
G.quality=G.auto
G.effects,G.shake,G.distance,G.density,G.range=true,true,2,3,3
G.motion=1 
G.automatic=true
G.autoBudget,G.autoFoot={},{}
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
local code=(G.automatic and 0 or G.quality)*100000+(G.effects and 10000 or 0)+(G.motion or 1)*1000+G.distance*100+G.density*10+G.range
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
local light=module("Skies").new(G,player)light.views={aurora=true}for _,f in ipairs(R.flats)do if f.room then light.views[f.id]=true end end 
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
local district=module("Midtown").build(G,R,ny,function(f)ui:progress(f)end)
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
local cameraMode=1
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
if spec.police and G.badge then G.safe("police rig",G.badge)end 
if G.workshopCapture and G.workshopCaptureThread==coroutine.running()then rig.workshopRecords=G.workshopCapture rig.workshopID=spec.id end
rig.low=G.lowerBy(G.mods)
rig:place(car)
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
pr.Name="EnterCar"pr.Style=Enum.ProximityPromptStyle.Custom pr.ActionText="Сесть"pr.ObjectText="Ваша машина"pr.HoldDuration=.25
pr.MaxActivationDistance=12 pr.RequiresLineOfSight=false pr.Enabled=false
pr.Triggered:Connect(function()if G.onEnterCar then G.onEnterCar()end end)
pr.Parent=holder
G.enterPrompt=pr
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
fire.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.5),NumberSequenceKeypoint.new(.25,1.05),NumberSequenceKeypoint.new(1,.15)})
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
glow.Color=G.color(0xFF8A2A)glow.Range=10 glow.Brightness=0 glow.Parent=at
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
cashLabel.BackgroundColor3=Color3.fromRGB(18,24,32)cashLabel.BackgroundTransparency=.25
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
local function layout()
local cam=CAM()
local vp=cam and cam.ViewportSize or Vector2.new(1280,720)
local s=math.min(vp.X/1280,vp.Y/720)
small=vp.Y<600
if small then
holder.AnchorPoint=Vector2.new(.5,0)holder.Position=UDim2.new(.5,0,0,54)
uiScale.Scale=math.clamp(vp.Y/560,.6,1)car.Visible=false list.Position=UDim2.fromOffset(2,0)maxRows=4
else
holder.AnchorPoint=Vector2.new(0,0)holder.Position=UDim2.new(0,24,0,314)
uiScale.Scale=math.clamp(vp.Y/720,.7,1.25)car.Visible=true list.Position=UDim2.fromOffset(66,0)
maxRows=math.clamp(math.floor((524*s-314-8)/(21*uiScale.Scale)),0,8)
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
for i,r in ipairs(rows)do
local e=i<=maxRows and out[i]or nil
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
ui:message(tip[2],4,now)
end
end)
end
drag=nil
end
local function recover()
local fr=root:FindFirstChild("Foot")if fr then fr:FireServer("repair")end
local point
if cameraMode==4 then cameraMode=1 end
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
if G.career and G.career.locked(want)then ui:message("ЭТОТ ЦВЕТ ОТКРОЕТСЯ НА УРОВНЕ "..G.career.locked(want),2.4,now)return end
paint=want
spawn()
elseif key=="traffic"then flow.enabled=not flow.enabled end
elseif key=="stats"then ui:meter()
elseif key=="garage"then if trial.bench or not G.estate then toGarage()else G.estate.home()end
elseif key=="music"then if G.radio then G.radio.toggle()end
elseif key=="settings"then if G.estate then G.estate.settings()end
elseif key=="hop"then if spec.cannon then if G.cannon then G.cannon.fire()end elseif spec.police then G.sirenOn=not G.sirenOn elseif G.works then G.works.cycle(spec,v.speed)end
elseif key=="map"then if G.openMap then G.openMap()end
elseif key=="lamps"then
G.lampChoice=not headlamps()
ui:message(G.lampChoice and "ФАРЫ ВКЛЮЧЕНЫ"or "ФАРЫ ВЫКЛЮЧЕНЫ",1.1,now)
elseif key=="view"or key=="inspect"then
cameraMode=key=="inspect"and(cameraMode==4 and 1 or 4)or cameraMode%5+1
orbit,zoom,elevation=-.8,25,6.1
setMode()
ui:message(({"ПОГОНЯ","ПАНОРАМА","САЛОН","ОСМОТР   /   ВРАЩАЙТЕ","КАПОТ"})[cameraMode],1.09,now)
elseif key=="reset"then recover()end
refresh()
end
local function canOrbit()
return ready and not garage and not visiting and cameraMode<=2 and not player:GetAttribute("OnFoot")
and not G.photoOn and not G.limbo and not G.purchase and not(G.rise and G.rise.playing)and ui:cameraAvailable()
and not(G.career and G.career.isOpen())and not(G.radio and G.radio.isOpen())
and not(G.life and G.life.isOpen())and not(G.estate and G.estate.panel)
end
input.InputBegan:Connect(function(io,processed)
if processed or not ready or player:GetAttribute("OnFoot")or G.photoOn then return end
local k=io.KeyCode
down[k]=true
local key=(garage and inMenu or keyboard)[k]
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
if not(garage and G.studio)and cameraMode~=3 and cameraMode~=5 and R.space then
local from=cf*V(0,3.8,0)
pos=R.space.clip(from,pos)
local free=garage and 1 or flow:sight(from,pos,v,G.patrols and G.patrols())
G.viewFree=G.viewFree or 1
G.viewFree+=(free-G.viewFree)*(1-math.exp(-dt*(free<G.viewFree and 9 or 2.2)))
if G.viewFree<.985 then pos=from:Lerp(pos,G.viewFree)end
end
camera.CFrame=CFrame.lookAt(pos,target,up or V(0,1,0))
camera.Focus=C(target)
camera.FieldOfView=camera.FieldOfView+(fov-camera.FieldOfView)*min(1,dt*13)
end
local lastHit,hadAudio=0,false
local footRemote=root:WaitForChild("Foot",30)
local armsRemote=root:WaitForChild("ArmsNet",30)
local StreetBank="rbxassetid://126947639420129"
local Peds=module("Peds")
local street={on=false,cops={},stars=0,seenAt=0,shotAt=0,spawnAt=0,reloadUntil=0,aiming=false,hitFlash=0}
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
local s=Instance.new("UIStroke")s.Color=accent or Color3.fromRGB(255,255,255)s.Transparency=.55 s.Thickness=2
s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border s.Parent=b
local g=Instance.new("UIGradient")g.Rotation=90
g.Color=ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(170,170,180))g.Parent=b
if round then b:FindFirstChildOfClass("UICorner").CornerRadius=UDim.new(.5,0)end
return b
end
local exitButton=polish(chip("ВЫЙТИ   H",-18,0,150,46,Color3.fromRGB(24,30,40)))
exitButton.AnchorPoint=Vector2.new(1,0)exitButton.Position=UDim2.new(1,-18,0,168)
local carLabel=Instance.new("TextLabel")
carLabel.AnchorPoint=Vector2.new(1,0)carLabel.Position=UDim2.new(1,-16,0,104)carLabel.Size=UDim2.fromOffset(190,22)
carLabel.BackgroundTransparency=1 carLabel.Font=Enum.Font.GothamBold carLabel.TextSize=16 carLabel.TextColor3=Color3.fromRGB(255,140,110)
carLabel.TextStrokeTransparency=.4 carLabel.TextXAlignment=Enum.TextXAlignment.Right carLabel.Text=""carLabel.Parent=hud
local soundLabel=Instance.new("TextLabel")
soundLabel.Position=UDim2.new(0,12,1,-30)soundLabel.Size=UDim2.fromOffset(420,20)soundLabel.BackgroundTransparency=1
soundLabel.Font=Enum.Font.Gotham soundLabel.TextSize=13 soundLabel.TextColor3=Color3.fromRGB(255,170,120)
soundLabel.TextXAlignment=Enum.TextXAlignment.Left soundLabel.TextStrokeTransparency=.5 soundLabel.Text=""soundLabel.Parent=hud
local versionTag=soundLabel:Clone()versionTag.Position=UDim2.new(0,8,1,-24)versionTag.TextSize=11 versionTag.TextColor3=Color3.fromRGB(160,170,180)
versionTag.Text="NYD R94"versionTag.Parent=hud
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
module("Boom").client({G=G,camera=function()return camera end,sound=function(...)if street.oneShot then street.oneShot(...)end end,ignore=function()return{player.Character or vehicles,vehicles,scene}end}) 
local arms=module("Arms").client({Guns=Guns,G=G,R=R,ui=ui,player=player,input=input,run=run,street=street,flow=flow,Peds=Peds,ny=ny,scene=scene,root=root,remote=armsRemote,
character=character,camera=function()return camera end,car=function()return Vector3.new(v.x,v.y,v.z)end})
G.arms=arms
function G.ownBoom(at)
if not rig or not car then return end
local body=car
v.speed=0 G.blown={t=os.clock(),seed=math.random(),car=car}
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
local y=(vert and 288 or math.max(61/f,77)+97)*f-inset
if ui.hopOn and not vert then 
exitButton.Size=UDim2.fromOffset(math.floor(math.min(150,124*f)),math.floor(math.max(30,39*f)))y+=2*f
end
local right=22*f
if not on and not vert and input.TouchEnabled then
local room=vp.Y-451*f-(y+inset)-3
if room<exitButton.Size.Y.Offset then
if room>=30 then exitButton.Size=UDim2.fromOffset(exitButton.Size.X.Offset,math.floor(room))
else right=345*f end
end
end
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
table.clear(down)flow.protect=flow.time+1.2 setMode()
end
end
local function footAction()
if street.ride then G.ride.leave()
elseif street.on then footRemote:FireServer("enter")
elseif not garage and not visiting and not trial.active and not trial.bench and math.abs(v.speed)<4 then footRemote:FireServer("exit")end
end
exitButton.Activated:Connect(footAction)
street.dropButton=polish(chip("ВЫСАДИТЬ",-180,0,150,46,Color3.fromRGB(24,30,40)))street.dropButton.AnchorPoint=Vector2.new(1,0)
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
index=i paint=Motors[i].color or 1 G.homeIndex=i
G.stolen=nil
if G.estate then paint,G.rims=G.estate.look(Motors[i].id)end
if G.leaveStudio then G.leaveStudio()end
G.limbo=false
spawn()
place({x=at.X,y=0,z=at.Z,yaw=type(turn)=="number"and turn or math.pi/2})
trial={active=false,gates={},next=1,elapsed=0}
flow.protect=flow.time+3
if type(turn)~="number"then task.delay(.4,function()footRemote:FireServer("hijack",at)end)end
motion.sweep()
if G.estate then G.estate.veil(false)end
ui:message("ВАША "..(Motors[i].title or Motors[i].name).." "..(Motors[i].series or "").."  •  ХОРОШЕЙ ДОРОГИ",3.2,now)
end
return
end
if op=="busted"then
setFoot(false)
street.clearCops()
local text=kind=="blown"and G.blownText(turn)or(kind=="wasted"and "ВЫ ПОГИБЛИ"or "ВАС ПОЙМАЛИ").."   •   ШТРАФ $"..tostring(fine or 0)
local lost=type(gone)=="table"and#gone>0 and "ЗАПРЕЩЁННОЕ ОРУЖИЕ ИЗЪЯТО: "..(#gone>3 and#gone.." ШТ."or table.concat(gone,", "))or nil
if lost then task.delay(4.4,function()ui:message(lost,5,now)end)end
if G.estate then G.estate.veil(true,lost and text.."\n"..lost or text)task.delay(9,function()G.estate.veil(false)end)
else G.homeCar()spawn()launch(false)end
ui:message(text,4,now)
end
end)
end
function G.blownText(who)return(type(who)=="string"and who~=""and "ВАШУ МАШИНУ ВЗОРВАЛ "..who or "ВАША МАШИНА ВЗОРВАЛАСЬ").."   •   ОНА СНОВА В ПАРКИНГЕ"end
player:GetAttributeChangedSignal("OnFoot"):Connect(function()setFoot(player:GetAttribute("OnFoot")==true)end)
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
for i,s in ipairs(Motors)do if s.asset and not s.auctionOnly and not s.cabin then hijackMap[s.asset.."_t3"]=i hijackMap[s.asset.."_v3"]=i end end
flow.onKnock=function(at,power,kind,slip)
local d=(at-camera.CFrame.Position).Magnitude
if d>420 then return end
mix:knock(at,power,kind)
if kind=="r"and d<220 then effects:ground(at,power*26,slip or 0)end
end
if R.space then module("Posts").install(G,R,{knock=function(...)flow.onKnock(...)end,eye=function()return camera.CFrame end})end 
G.patrols=function()return street.cops end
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
index=pick
G.stolen=true G.rims=1
local nearest=math.huge
local actual=G.color(obj:GetAttribute("TrafficPaint")or palette[Motors[pick].color])
for i,hex in ipairs(palette)do
if i>12 then break end
local col=G.color(hex)
local d=(col.R-actual.R)^2+(col.G-actual.G)^2+(col.B-actual.B)^2
if d<nearest then nearest=d paint=i end
end
G.limbo=false
spawn()
place(at)
flow.protect=flow.time+1.5
footRemote:FireServer("hijack",Vector3.new(at.x,at.y,at.z),pick,how)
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
flow.onPick=function(p,obj)
local _,hrp=character()
if not street.on or street.menu or not hrp or not G.lock then return end
local pick=G.kindOf(obj,1)local m=Motors[pick]
local x,y,z=flow:bay(p)
if(hrp.Position-Vector3.new(x,y,z)).Magnitude>16 then return end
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
task.spawn(function()module("Boutique").client({G=G,R=R,store=root,player=player,street=street,input=input,camera=function()return camera end})end)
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
if not garage then chase.tick(dt,v,tx,tz,onFoot,clamp(player:GetAttribute("Wanted")or 0,0,5),now)elseif#street.cops>0 then chase.clear()end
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
do
local told={}
local function why(e)return debug.traceback(tostring(e),2)end
function G.safe(name,f,...)
local r=table.pack(xpcall(f,why,...))
if r[1]then return table.unpack(r,2,r.n)end
local k=name..tostring(r[2]):sub(1,90)
if not told[k]then told[k]=true warn("[NYD] "..name.." failed:",tostring(r[2]):sub(1,600))end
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
if G.copter.flying then G.autoQualityStep(G.autoBudget,G.quality,false,delta)G.photoFrame(math.min(delta,.06))G.safe("copter",G.copter.frame,math.min(delta,.1))if G.life and G.life.air then G.safe("life",G.life.air)end return end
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
if G.gangs then G.safe("gangs",G.gangs.tick,math.min(delta,.1))end
if G.market then G.safe("market",G.market.tick,math.min(delta,.1))end
if G.cannon then G.safe("cannon",G.cannon.tick,math.min(delta,.1))end
if G.snow then G.safe("winter",G.snow.tick,math.min(delta,.1))end
if G.yard then G.safe("yard",G.yard.frame,os.clock(),camera.CFrame.Position)end
if G.convoy then G.safe("convoy",G.convoy.tick,math.min(delta,.12),walker,garage or trial.active or G.story and G.story.on)end
if walker.x>R.origin+2750 or G.airport.active then G.safe("airport",G.airport.tick,walker,math.min(delta,.12))if G.liberty then G.safe("airport gates",G.liberty.tick,walker.x-R.origin,walker.z,math.min(delta,.1))end end
if G.ride and not G.rideDone then G.safe("ride",G.ride.tick,math.min(delta,.1))end G.rideDone=false
G.safe("street",streetTick,math.min(delta,.06))
hullTick(street.on and not garage and not G.limbo)
if street.on then
G.autoQualityStep(G.autoBudget,G.quality,false,delta)
do
local free=G.automatic and not G.limbo and not street.menu and not G.purchase and not G.opening and not player:GetAttribute("InApartment")and not player:GetAttribute("InStore")and not(G.photo and G.photo.active)and not(G.life and G.life.isOpen())
local q=G.autoQualityStep(G.autoFoot,G.quality,free==true,delta)
if q<G.quality then G.quality=q flow.quality=q prefs()elseif q>G.quality then G.autoFoot.quality=G.quality G.autoFoot.cooldown=0 end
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
if q~=G.quality then G.quality=q flow.quality=q prefs()end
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
if G.hold then gas,turn,lock=0,0,true end
v.mass=spec.mass or 1550 v.ramp=spec.ramp==true
v.dims=rig.skin and rig.skin.meta and rig.skin.meta.dims or nil
if cameraMode==4 and not v.crashComplete and math.abs(gas)>.06 then cameraMode=1 setMode()end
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
if now>=nextDetail then local lead=math.clamp(v.speed,0,330)*.7 show(v.x,v.z,false,v.x+sin(v.travel)*lead,v.z-cos(v.travel)*lead)nextDetail=now+.117 end
end
if G.pump then G.pump()end
if G.posts then G.safe("posts",G.posts,dt)end
if garage and not G.studio and now>=nextDetail then show(v.x,v.z)nextDetail=now+.16 end
local near,contact=0,false
if not(garage and G.studio)then near,contact=G.safe("traffic",flow.update,flow,v,dt,garage,D,index,palette[paint])near=near or 0 end
if not garage then
if v.serial>0 and rig.serial~=v.serial then
mix:hit(v.hit.force,v.hit)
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
if v.hop and not v.tumble then cf=D.hopped(v,cf)end 
if garage and G.studio then cf=studioFrame end
if G.works then
local was=rig.air
rig.air=G.works.frame(spec,v.speed,dt,garage)
if garage and(rig.air or was)then rig.stand=nil end
end
if G.blown then
if G.blown.car~=car then G.blown=nil
else v.speed=0 cf=cf*module("Boom").toss(os.clock()-G.blown.t,G.blown.seed,1.1)end
end
local body=rig.bodyCF
if not garage or not body or rig.stand~=v then
body=rig:pose(cf,v.pitch,v.roll,v.steer,v.spin,v.bob)
if v.tumble or v.hop then rig.shadow:PivotTo(roadFrame)end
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
view(dt,v.tumble and cameraMode~=4 and roadFrame or cf,body)
if G.shine and rig.skin then G.shine.tick(dt,body or cf,rig.skin.meta and rig.skin.meta.dims,flow.cars,not(garage and G.studio)and cameraMode~=3)end
motion.tick(dt,not garage and cameraMode<=2,v,rig,body or cf)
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
local mixed,why=pcall(mix.tick,mix,spec,v,dt,cameraMode==3,garage)
if not mixed and not G.mixWarned then G.mixWarned=true warn("[NYD] audio tick failed:",why)end
if rig and rig.flames then
if mix.pops~=rig.seenPops then
rig.seenPops=mix.pops
if G.effects~=false then
for _,f in ipairs(rig.flames)do f.fire:Emit(9)f.glow.Brightness=8 end
rig.flameUntil=now+.08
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
if here.x>R.origin+2750 or G.airport.active then G.safe("airport",G.airport.tick,here,dt)end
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
do local ok,res=pcall(function()return module("Copter").client({G=G,R=R,player=player,input=input,street=street,mix=mix,ui=ui,root=root,freeze=G.freeze,now=function()return now end})end)if ok then G.copter=res else warn("[NYD] helicopters: "..tostring(res))end end
do local ok,res=pcall(function()return module("Convoy").client({G=G,R=R,D=D,flow=flow,street=street,player=player,store=root,parent=scene,ui=ui,now=function()return now end})end)if ok then G.convoy=res else warn("[NYD] cash truck: "..tostring(res))end end
do local ok,res=pcall(function()return module("Rise").client({G=G,R=R,player=player,street=street,mix=mix,Motors=Motors,freeze=G.freeze})end)if ok then G.rise=res else warn("[NYD] rise: "..tostring(res))end end
do local ok,res=pcall(function()local kanzo for _,m in ipairs(Motors)do if m.id=="kanzo"then kanzo={asset=m.asset,paint=palette[m.color]}end end
return module("Story").client({G=G,R=R,player=player,street=street,flow=flow,light=light,mix=mix,kanzo=kanzo,freeze=G.freeze,done=function()local n=root:FindFirstChild("CareerNet")if n then n:FireServer("arrival")end end})end)
if ok then G.story=res else warn("[NYD] story: "..tostring(res))end end
do local ok,res=pcall(function()local wall return module("Liberty").client({G=G,R=R,player=player,street=street,parent=scene,mix=mix,store=root,car=function()return v end,cars=function()return flow.cars end,say=function(text)ui:message(text,3.4,now)end,
gateWall=function()wall=wall or workspace:FindFirstChild("LibertyGate")return wall end})end)if ok then G.liberty=res else warn("[NYD] airport gates: "..tostring(res))end end
do local ok,res=pcall(function()return module("Market").client({G=G,R=R,player=player,street=street,Motors=Motors,Estate=module("Estate"),Works=module("Works"),palette=palette,freeze=G.freeze,car=function()return v end,
garage=function()return G.estate and G.estate.garage()or{}end,look=function(id)return G.estate and(G.estate.look(id))or 1 end,mods=function(id)return G.works and G.works.mine(id)or nil end,chime=function()mix:chime()end})end)if ok then G.market=res else warn("[NYD] market: "..tostring(res))end end
task.spawn(function()for _=1,400 do if G.treeKit(G.winter)then return end task.wait(.6)end end) 
if G.winter then local ok,res=pcall(function()return module("Winter").client({G=G,R=R,player=player,street=street,store=root,button=function()return exitButton end,say=function(t)ui:message(t,4,now)end,chime=function()mix:chime()end})end)if ok then G.snow=res else warn("[NYD] winter: "..tostring(res))end end
do local ok,res=pcall(function()return module("Aurora").client({G=G,player=player,mix=mix})end)if ok then G.aurora=res else warn("[NYD] aurora: "..tostring(res))end end
do local ok,res=pcall(function()return module("Perks").client({G=G,player=player,street=street,Motors=Motors,palette=palette,freeze=G.freeze,message=function(t)ui:message(t,4,os.clock())end,chime=function()mix:chime()end})end)if ok then G.perks=res else warn("[NYD] perks: "..tostring(res))end end
do local ok,res=pcall(function()return module("Gang").client({G=G,R=R,player=player,street=street,chime=function()mix:chime()end,
say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,os.clock())end end})end)if ok then G.gangs=res else warn("[NYD] gangs: "..tostring(res))end end
do local ok,res=pcall(function()return module("Armour").client({G=G,street=street,camera=camera,player=player,foot=footRemote,car=function()return v,rig,spec end,garage=function()return garage end})end)if ok then G.cannon=res else warn("[NYD] cannon: "..tostring(res))end end
do local ok,res=pcall(function()return module("Yard").client({G=G,R=R,Estate=module("Estate")})end)if ok and res.frame then G.yard=res elseif not ok then warn("[NYD] yard: "..tostring(res))end end
do local ok,res=pcall(function()return module("Showroom").client({G=G,R=R,Yard=module("Yard"),Atlas=module("Atlas"),Estate=module("Estate"),Motors=Motors,player=player,street=street,run=run,mix=mix,freeze=G.freeze,car=function()return Vector3.new(v.x,v.y or 0,v.z)end,net=function()return G.estateNet end})end)
if ok then G.showroom=res if G.copter then res.add(G.copter.hall)end else warn("[NYD] showrooms: "..tostring(res))end end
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
run:BindToRenderStep("NewYorkDrive",Enum.RenderPriority.Camera.Value+2,function(dt)render(dt)if G.boom then G.boom.tick(math.min(dt,.1))end end)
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
local t0=os.clock()
repeat task.wait(.1)until street.on or os.clock()-t0>(ok and 22 or 1)
if not street.on and G.limbo then toGarage()end 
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
pcall(function()
channel:FireServer("perf",{fps=math.floor(n/sum+.5),low=math.floor(1/math.max(slow,1e-3)+.5),mem=math.floor(mem),
q=G.quality,touch=input.TouchEnabled,h=cam and math.floor(cam.ViewportSize.Y)or 0,car=spec and spec.asset or "",
foot=player:GetAttribute("OnFoot")==true,part=part})
end)
end
frames={}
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
if G.story then G.story.auto=G.story.playing or G.story.shown G.story.shown=true end 
local function status(name)local ch=player.Character local p=ch and ch.HumanoidRootPart.Position
report(name,"| foot",street.on,"limbo",G.limbo,"garage",garage,"room",player:GetAttribute("InApartment"),"park",player:GetAttribute("InParking"),"nocar",player:GetAttribute("NoCar"),"at",p and string.format("%d %d %d",p.X-R.origin,p.Y,p.Z),"car",index,string.format("%d %d",v.x-R.origin,v.z))end
local function shown_()local n,l=0,{}if G.estate then for k,s in pairs(G.estate.shown)do n+=1 l[#l+1]=k..":"..Motors[s.i].id end end table.sort(l)return n,table.concat(l," ")end
local function shooter()
local HS=REAL:GetService("HttpService")_G.NYDINSET=58 local pics={}
local function hx(c)return string.format("%02x%02x%02x",math.floor(c.R*255+.5),math.floor(c.G*255+.5),math.floor(c.B*255+.5))end
local function grad(g)if not g then return nil end local k={}for _,p in ipairs(g.Transparency.Keypoints)do k[#k+1]={math.floor(p.Time*1000)/1000,p.Value}end local q,any={},false for _,p in ipairs(g.Color.Keypoints)do q[#q+1]={math.floor(p.Time*1000)/1000,hx(p.Value)}any=any or hx(p.Value)~="ffffff"end return{g.Rotation,k,any and q or nil}end
local function node(c,dy)local n={}local p,s=c.Position,c.Size local cr,st,sc=c:FindFirstChildOfClass("UICorner"),c:FindFirstChildOfClass("UIStroke"),c:FindFirstChildOfClass("UIScale")
n.p={p.X.Scale,p.X.Offset,p.Y.Scale,p.Y.Offset-(dy or 0)}n.s={s.X.Scale,s.X.Offset,s.Y.Scale,s.Y.Offset}n.a={c.AnchorPoint.X,c.AnchorPoint.Y}n.r=c.Rotation n.b=hx(c.BackgroundColor3)n.t=c.BackgroundTransparency n.z=c.ZIndex n.k=sc and sc.Scale or 1
if cr then n.c={cr.CornerRadius.Scale,cr.CornerRadius.Offset}end if st then if not(st.ApplyStrokeMode==Enum.ApplyStrokeMode.Contextual and(c:IsA("TextLabel")or c:IsA("TextButton")))then n.e={hx(st.Color),st.Thickness,st.Transparency,grad(st:FindFirstChildOfClass("UIGradient"))}end end n.g=grad(c:FindFirstChildOfClass("UIGradient"))if c.ClipsDescendants then n.q=1 end
if c:IsA("ImageLabel")and c.ImageTransparency<.98 then local ro,rs_=c.ImageRectOffset,c.ImageRectSize n.m={(c.Image:gsub("%D","")),ro.X,ro.Y,rs_.X,rs_.Y,hx(c.ImageColor3),c.ImageTransparency}end
if c:IsA("ViewportFrame")then n.v=1 n.t=1 local z,y=0,0 for _,q in ipairs(c:GetChildren())do if q:IsA("BasePart")then z=math.max(z,q.Size.Magnitude)end end end
if(c:IsA("TextLabel")or c:IsA("TextButton"))and c.Text~=""then n.x={c.Text,c.TextScaled and 0 or c.TextSize,hx(c.TextColor3),c.TextTransparency,c.TextXAlignment.Name,c.TextYAlignment.Name}end
local ch_={}for _,q in ipairs(c:GetChildren())do if q:IsA("GuiObject")and q.Visible then ch_[#ch_+1]=node(q,c:IsA("ScrollingFrame")and c.CanvasPosition.Y or 0)end end if#ch_>0 then n.h=ch_ end return n end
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
guard("pedweather64",function()
local oldQ,oldDensity,oldAuto,oldFilter,oldFx,oldEnabled=G.quality,G.pedestrians,G.automatic,light.filter,G.effects,flow.enabled
G.automatic=false G.pedestrians=1 G.effects=true flow.enabled=false
local bank=REAL:GetService("ReplicatedStorage"):WaitForChild("MidtownPeople",60)
local t0=os.clock()repeat task.wait(.25)until#bank:GetChildren()>=10 or os.clock()-t0>45
assert(#bank:GetChildren()>=10,"actual R15 stock absent")
local get=assert(G._pedWeatherState,"actual crowd state hook missing")
local greet=assert(G._pedWeatherGreet,"actual greeting hook missing")
local P=module("Peds")local dt=1/30
local dryWords={ ["Добрый день!"]=true,["Хорошего дня!"]=true,["Отличная погода, правда?"]=true,["Здравствуйте!"]=true}
local wetWords={ ["Вот это дождь!"]=true,["Скорее под крышу…"]=true,["Осторожнее, лужи!"]=true,["Берегите себя!"]=true}
local function style(t)
local k=t.id%23
local a=k==0 and "run"or k%8==1 and "phone"or k==3 and "paper"or k==4 and "idle"or k%6==5 and "stroll"or "walk"
local speed=a=="run"and 10 or(a=="idle"or a=="paper")and 0 or 4+t.id%9*.25
return a,speed
end
local function ordinary(t)return not t.phase and not t.shop and not t.seat and not t.chat end
local function eligible(t)
local a=style(t)
return ordinary(t)and t.id%5<=1 and(a=="walk"or a=="stroll")
end
local function weather(rain)
G.winter=nil light.filter={hour=13,rain=rain}applyDay(true)assert(math.abs(light.rain-rain)<.005,"actual weather not applied")
end
local function warm(p,n)
for i=1,n do crowds(p,dt,false)if i%10==0 then task.wait()end end
end
local function pick(p)
local live,_,_,_,actors=get()
for t in pairs(live)do if eligible(t)and t.model and actors[t.model]and not actors[t.model].down and not t.taxi and not t.watch and not t.flee then return t end end
end
local function sample(p,q,n,label)
local values={}local cpu,peak,minN,maxN,maxStep,checks,specialChecks,rateChecks=0,0,1e9,0,0,0,0,0
local prev={}
for i=1,n do
local live=get()table.clear(prev)
for t in pairs(live)do if t.model and not t.taxi and not t.watch and not t.flee then
prev[t]={m=t.model,p=t.model:GetPivot().Position,shift=t.shift or 0}
end end
local at=os.clock()crowds(p,dt,false)local ms=(os.clock()-at)*1000 cpu+=ms peak=math.max(peak,ms)
local live,clock,spare,retained,actors,mood=get()local active=0
for t in pairs(live)do if t.model then
active+=1 local old=prev[t]local a=actors[t.model]
if old and old.m==t.model and a and not a.down and not t.taxi and not t.watch and not t.flee then
if ordinary(t)then
local action,speed=style(t)
local factor=eligible(t)and 1+mood*(t.id%5==0 and .62 or .34)or 1
local deltaShift=old.shift-(t.shift or 0)
assert(math.abs(deltaShift-dt*(factor-1))<.0002,"wet phase not integrated continuously / unaffected track changed")
local pos=t.model:GetPivot().Position local step=(pos-old.p).Magnitude maxStep=math.max(maxStep,step)
assert(step<=speed*factor*dt+.045,"same sidewalk actor jumped on weather update")
local cf,base=P.route(t,clock-(t.shift or 0),os.clock()+(G.skew or 0))
assert((pos-(cf.Position+Vector3.new(0,t.model:GetAttribute("Lift"),0))).Magnitude<.045 and base==action,"actual ordinary route deviated")
assert(P.clear(cf.Position,.6),"weather walker left real clear pavement")
if eligible(t)then
local s=values[t.id]or{distance=0,frames=0,expected=0};values[t.id]=s s.distance+=step s.expected+=speed*factor*dt s.frames+=1 checks+=1
local rate=(action=="walk"and .36 or .3)*factor
if a.tracks[action]then
assert(a.rate and math.abs(a.rate-rate)<=.026 and math.abs(a.tracks[action].Speed-a.rate)<.005,"actual existing animation track rate mismatches wet gait")
if mood==0 then assert(a.rate==(action=="walk"and .36 or .3),"dry animation rate not exactly restored")end rateChecks+=1
end
else assert(math.abs(deltaShift)<.0002,"non-hurrying ordinary route phase changed")specialChecks+=1 end
else
assert(math.abs((t.shift or 0)-old.shift)<.0002,"weather changed special activity phase")specialChecks+=1
end
end
end end
minN=math.min(minN,active)maxN=math.max(maxN,active)
assert(active+(retained and 1 or 0)<=({5,11,21,32})[q],"weather exceeded existing crowd budget")
if i%10==0 then task.wait()end
end
local total,expected,k=0,0,0 for _,s in pairs(values)do if s.frames>n*.65 then total+=s.distance/(s.frames*dt)expected+=s.expected/(s.frames*dt)k+=1 end end
assert(k>0 and checks>0,"no actual stable eligible walkers in weather sample")
assert(math.abs(total-expected)/math.max(1,expected)<.025,"actual pace doesn't match integrated sidewalk distance")
report("PEDWEATHER64",label,"Q",q,"tracks",k,"actual/expected pace",total/k,expected/k,"checks ordinary/other/rate",checks,specialChecks,rateChecks,"max same actor step",maxStep,"active min/max",minN,maxN,"crowd CPU mean/peak ms",cpu/n,peak)
return{mean=total/k,cpu=cpu/n,checks=checks,rateChecks=rateChecks,special=specialChecks,values=values}
end
local function measured(sample,id)
local v=assert(sample.values[id],"stable chosen actual track missing from samples")
assert(v.frames>100,"stable chosen actual track insufficient frames")return v.distance/(v.frames*dt)
end
local eligibleTotal,rateTotal,otherTotal=0,0,0
for _,q in ipairs({1,2,3,4})do
G.quality=q flow.quality=q weather(0)
local p={x=R.origin-640+13,z=1450,yaw=0,speed=0,serial=0}
warm(p,210)local t=pick(p)
if not t then
local _,_,_,_,_,_,tracks=get()
for _,candidate in ipairs(tracks)do if eligible(candidate)then local at=candidate.cf.Position p={x=at.X,z=at.Z,yaw=0,speed=0,serial=0};warm(p,35)t=pick(p)if t then break end end end
end
assert(t and t.model,"no actual eligible actor for quality "..q)
local original=t.model local initial=get()
local a=sample(p,q,180,"dry")assert(t.model==original,"dry fixture lost stable actor")
local dw,db=greet(original)assert(dryWords[dw]and db,"actual dry greeting not normal")
weather(.9)sample(p,q,90,"rain transition")
local b=sample(p,q,180,"rain settled")assert(t.model==original,"weather changed existing actor identity")
local drySpeed,wetSpeed=measured(a,t.id),measured(b,t.id)
assert(wetSpeed>drySpeed*1.25,"same actual rain walker didn't visibly hurry")
local ww,wb=greet(original)assert(wetWords[ww]and wb==db,"rain greeting wrong or allocated another bubble")
if q==4 then
local foot=original:GetPivot().Position-Vector3.new(0,original:GetAttribute("Lift"),0)
local ticket=assert(G.taxiReserve(foot,foot+Vector3.new(0,0,.5),Vector3.zero,0,false),"actual wet taxi reserve failed")
assert(ticket.track==t and t.model==original,"wet taxi didn't reserve the same actor")
local sh=t.shift or 0 local from=ticket.from.Position
for _=1,10 do crowds(p,dt,false)end
assert(math.abs((t.shift or 0)-sh-10*dt)<.001 and t.model==original and(original:GetPivot().Position-Vector3.new(0,original:GetAttribute("Lift"),0)-from).Magnitude<.05,"wet pace changed actual waiting taxi timing or position")
G.taxiCancel(ticket)local before=original:GetPivot().Position crowds(p,dt,false)
assert(not t.taxi and t.model==original and(original:GetPivot().Position-before).Magnitude<.4,"wet taxi cancel/resume jumped or lost actor")
report("PEDWEATHER64 wet taxi","same actual actor reserved and canceled, phase paused exactly")
end
weather(0)sample(p,q,210,"clear transition")
local _,_,_,_,_,mood=get()assert(mood==0,"rain smoothing never restored dry")
local c=sample(p,q,180,"dry restored")
local clearSpeed=measured(c,t.id)
assert(math.abs(clearSpeed-drySpeed)<.06,"clear weather didn't restore exact dry walking pace on same actor")
assert(t.model==original,"clear weather replaced stable actor")
local cw,cb=greet(original)assert(dryWords[cw]and cb==db,"clear weather greeting not restored")
eligibleTotal+=a.checks+b.checks+c.checks rateTotal+=a.rateChecks+b.rateChecks+c.rateChecks otherTotal+=a.special+b.special+c.special
report("PEDWEATHER64 A/B",q,"same track",t.id,"dry/rain/clear speed",drySpeed,wetSpeed,clearSpeed,"CPU dry/rain/clear",a.cpu,b.cpu,c.cpu,"delta ms",b.cpu-a.cpu)
end
local broad={x=R.origin-1380+22,z=2000,yaw=0,speed=0,serial=0}
weather(0)warm(broad,210)local broadTrack=assert(pick(broad),"actual Broadway weather walker missing")local broadActor=broadTrack.model
local ba=sample(broad,4,180,"Broadway dry")weather(.9)warm(broad,90)local bb=sample(broad,4,180,"Broadway rain")
assert(broadTrack.model==broadActor and measured(bb,broadTrack.id)>measured(ba,broadTrack.id)*1.25,"Broadway same actor did not react")
report("PEDWEATHER64 Broadway A/B",measured(ba,broadTrack.id),measured(bb,broadTrack.id),"CPU dry/rain",ba.cpu,bb.cpu,"delta ms",bb.cpu-ba.cpu)
weather(.9)local p={x=R.origin-640+13,z=1450,yaw=0,speed=0,serial=0};warm(p,90)
local t=assert(pick(p),"actual panic actor missing")local m=t.model
P.panic("wet-weather-test",m:GetPivot().Position+Vector3.new(2,0,0),workspace:GetServerTimeNow()+3)
crowds(p,dt,false)assert(t.flee,"actual panic not started")local s=t.shift or 0
for _=1,20 do crowds(p,dt,false)end
local _,_,_,_,actors=get()local a=actors[m]
assert(t.model==m and t.flee and math.abs((t.shift or 0)-s)<.0002 and a and(a.current=="duck"or a.current=="run")and(a.current~="run"or not a.tracks.run or a.rate==.78),"rain overrode actual panic phase/action/rate")
P.panic("wet-weather-test",m:GetPivot().Position,workspace:GetServerTimeNow()-1)
assert(eligibleTotal>100 and otherTotal>10,"actual crowd sample insufficient")
local _,_,spare=get()assert(#spare<=10,"weather increased existing spare pool")
light.filter=oldFilter applyDay(true)G.quality,G.pedestrians,G.automatic,G.effects,flow.enabled=oldQ,oldDensity,oldAuto,oldFx,oldEnabled flow.quality=oldQ
report("PEDWEATHER64 PASS",eligibleTotal,"exact actual ordinary pace/phase checks",rateTotal,"existing animation checks",otherTotal,"unchanged routes; Q1-4 dry/rain/clear, actor identity, actual weather greeting, taxi/panic, unchanged pool")
end)
report(string.format("frame time avg %.1f ms worst %.0f ms over %d frames",total/math.max(count,1)*1000,worst*1000,count))worst,total,count=0,0,0
local AR=G.arms
AR.view=function()return VIEW end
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
local qaEngineRoles={SE11_ffffff_bay=true,SE12_ffffff_rails=true,SE13_ffffff_bankl=true,SE14_ffffff_bankr=true,SE15_ffffff_ducts=true,SE16_ffffff_housing=true,SE17_ffffff_ribs=true,SE18_ffffff_fittings=true}
local qaEngineID=107009182757896 
local function qa65matrix(q)
VIEW=Vector2.new(844,390)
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
