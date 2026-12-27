local PART={trafficprofile64=true,streamtransition64=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#Bpliz?0MxYts?$|kRIrYQxDEWEe-*n^`bPcCCL}gHtW*SD+Rlr~;Rp2O!p$c)#RIC?B%>wJv#+>BNwj(qRrMvLxVV%;0spz&!iI=Mc6WC+h2C0h!t|%~r`nwk2WbVJ1)~KZY{DRm!7$pSIg^wU;<D9VOlulywhYF#Z|i5+TbW@MMcg7gq9lO}<Z7{OF@AmLycSoC-{#M<>u(694tU@K6A2}d_&`YmB$Or)N+Tu<lsYJ(L@kxUgqbu<854%7W4bVHP_^34t60S|gC!c@3D0AUmf5s*R?T9oYt^^bjLp=HzFM^z4I}T&w#(z|wQ$Du(wCaCmh_NWJMp!cM73*^vdXPgv`Z&_tj%h#*BE0-mWTC0f*${&>a@q1r940Z%OGIjgAogOLCyAxFaimUwbyxCdoScA$~0qb=U@H$vNWSuRHJkjwYct)9@2Yp{;Xj%YmBvAHA{9gO*Ndg)~Lo=+j~FDwqm=HHV>p)g!RoRre$oki)CLiI<bncee20zY1JBA{gd3h?yJ+<S*zGLcfQ=JuM;h{Z1wCd+xd8dbKN2eg%L_5NEpBa4lGb2QNlnegpvoPsf3aRN)<4nM17``vb0th_@GomX+$Xl115tBqag!B$At|l%PMwXq_z1n+bcw6(F++uPmS+=Z01@ml14Ey_76Y4uUQrEE!rcG_?U*#S+C8u+I+L76lN)nQWoNaog(Hev*6D%CB(H_oAT$Y)~xf@Hq#bUt8u2&R*N;JGv~ipV;a`5tm5o*RxQpK)1>86YAwy2$2$(zne^6DEL%&_f!9+VEZ_yxG+i)YGBQ&KhXw{C0|WKgW0>C2Bl&8nU}pXdYgX#{_czrh<Rz-;-k82M*S#evXFBt}EJX;{h5SBtFYUgqQrBx#Rhwy;PTD13G8k80FXAkb^i-mTg0E~lOfrq)*`h7t{=L4=HQcLn{(I|RTp!c2cI_r*itW{(Wmu+_@XgmPqqlWHu`-1gxTguX$@5GGYph+YEf~(1i{+wSM6~34&-Ogt5lN;_$j3RZ%fPd_kK*E{q4o}q-4`M?*H&qy#@ecCtav&j*Nwd9w~BwASF$(BZ@N+3JPw_)_s_=6VDH@gDB|N6(n)U{d4`#xn#k=#w(&Qjt_gjeG_r*p-+014GLcW;^3pTmyq*css6s9ha&fZ3sqWE6{I-yTi{8fBolU57d|N0SH^;-?*?bkwX77y&&PjpDV4${!364~?5x<Nr!RI8d^Ewr7A>ZrFQu`u`X~v?Ek8}=7`|RSY@toMi>HS*l;#svyuV%5mRl}<1Z5d?q^W*usVofc6s$FU`rqzyg57gJU^=Zxab*(vPTBfzGH`5y5i=`%g))Z0aOw%-1lFWD3$8RUS6nx)$-6l&aNhOBe26ofeO`Pk*2l4UFI8n`F3(+=Ftl51bnmApZmK<@EYSkEmL|R!WoXt~=xa!-+jXte7C^ApVh_gnYtF<|s(Ix4%IFa>rAzj#~Mm26i+}4RqjXk3GX?F3`oY^gs6t{H^>M8d2Ev?#qy)rv}_8+2B`}q2fLg}p*%^D6db#AIpcUN_IX?cqKLOrxVO<|v^iR8Y{^W1lS<VinzQKi{DQI6e*zeeTRaBfy6+{b0-b+!{y-<&l?rwV)bI2DEkjZY6bUbo0jr3neA4xF8F`|J+9m|~d<u4L_2Fih8+xnM3DzF=fB+Rf~(BKj4K1*0({y1Cv*UKBSk<UP*EP4}PeJ$&psBi`19eB3h3Pw2z!3?lbJzRC^zxZxdsgnu*4ST@IZc#D)2RdHU|v4lM{cAJNa@#EpfVOD!IhFsHOC?VOE$=f#Fn@nUiNs)WH$k#o_!X-lk<1ZRAFy2Cj2FGK-P{C+qWWIyO##;dKoX)|~_&n@FARhh*cHu^R{@FsRuXp3-3vs3|42?VtEoeXq2$XoQcTl|aQ(JSTI@gN9V0b#sQ@w9Q5LM%vk!NErWMGu6ph5~FD5)^L2vRVqkirV{03|pWfz4BA8Bc4qOlJ(k7Sqsx!?Hm`NT=bO{;gmIBv@etDOiC4O0=NF0uD+{kAji|O0b}Wf)togwd-}oHq$1}uFbU8JZY$8U@~ys=i55|`4TFH1E`?X0tJ+CfB{OVP;x<Oia-e!Oe|1ANdzSoN+p=)0ZJI4L<c2OC`~JrCKQxbD5ao8f>H-1DlmC0_007e@y=Ms*INvA+!l6W$bO5r=JR&r;&&nVl$|_m(9o!G;NIAc9tewl*pW;=^Z)bzyYiOr0CtP4<fQVcAoc?UxgQpg`T=&}#imT8)GT@{%0*XYe03GowBm}x$B?EA$FcGxPkFp;g!*dkty;UQ78sB+J+IUnc4_S*o0QOn>55^OMQD>`hCjpC%g~i!Yq2{m#@1Sz(&bELXrc24Rut3P|G%X4hTT?6Y0Y2R4J@opFU=S9;_HcBwsT)(%wC8_Zcj*4<Ud@ZDI!PiMK+pg(!;T$6FZTwrjS)F#g?JU^1+!%EN5LY3#B^IHdactjBl1*n`x#!R&D--IvLjbKa4(>YcVK>>W#%N%@>SJgUK+MmM;&ntu;TP{(akPN^{n#R<*_U2F}mdr#9rCje`@;={#@ycxN+;9h|`ZA$~@lvq3phaojei#ul+T-X7U-zR>0#*g5ER<I`{RA{)v6Y?0#}I&V`cb_1F5tn~4vH%r+<*WNUmX{}hj_P)ldy+W1FSZ4ZKotHK#R)`X!;E64X>lJ!hiM9_HskI2vYA41W;)t>uRfv;+LSFBH*-81j35T;m1H<g*q$nsVxNZ|^!i*U{*t_>!_Z=77B-gR<`JID{^b8&^gi*0Ux(^=84Hv&|ZsRs~jY*Lnio80pSCwUZ8;}oiGkGW*&r$*IEduO_JOfo##Ec41%4*w)`~rRn=Q*7I;>M(~Q$Cf!XlxD-L1;SMn~)MmE{c^)hlVkesgT<S2XY?rjgecZ*c=|B<YKj@)`Gal4)kog<?W?nv1~EqI|jJ##CaX#vsswq*E6zyt@wuhbQcYt!oa~b6zknxL|X=mit<+6L_C`fgJW_T-u4N*2C(nU44HHx3w*P2!q7&Dh>Kazx<!$HA;#V`rZ;&Kd<sLC|5XQ4$i0zea&Qo<+}q5n=iE9Qqlj5}bWlFb4O%9nkcSAs!D<Y*i6iT__TpT1j<Jh$94bIC@Kih8HX8(k36E7jwntuVk*i6&SWCrd3<D!yo2iz|1>=&9Ul-ZJ?jy2!I%BtmBbyM8X<i3I9`f;x#+-WUjvzLjNVlO#ws<|x^$eSi!`U9ov*s*w@6A@~YGSp`S?kPVjb&P`OUV<RrLCS?Xx*B3sA+d%)mE(KOLf**(^hMmVV!+n>x9H8Uu9uSIhC9iutx7i%CLn630n&(ni!6Xg->?IFQeMkSku?qS~Ur0YOlSzezqE4iK~gXmy9+^SgzZeVD~E+S(D<E=oZ1x=4JI>TCw%M)pXWhwbeAMT5DFbREjM|ueIpC7sXf0cKrB<i)<XUO2xn!*kX5I$kEt&TL?5QRJ$WNukjYDkMl5O=B#4(>WlAdJ29=8rd2M~6hbKjBa|qcbG;Lr*24DEI$N79t{29a)*G^cRO?QJ_>d(SHghpZs=uG-4Y5a$Ye*~^%NC4X*;jil_`!%02P&nodVL3K8n%|^6Dm+AP!geoTr0E@CS2gs5f~UjaYaVI0-#W$2mys#|7vebs=oTZhA&M?I={}D%#!7-V!>ESb=5LEk>x8-TI+?Z8o*U!STGigMMSGsGdsC(>zZs`Fw4alI%6lYf2r-PlyvhJV_<Z2bXZ+SN)Hc@PT0LX-_!Y!`mXaOeDfz6IhXvI;~cD?ZsZ)vWr?iwD>g|q@cOxC5Z~aU$SINI<_81^q!33QhB$_Mn+{`=g3?kW9{|Ne=xV9Pd3UhR>q@atHe$!U#tUiawBPDUnI8(}d7%!-*n8M14&i3mHq#7Enoiix$<~cIT;qb+4en_|{nB^eVDEi~!l(P|K=D7JkA+Z)*KL_rYF4qXq3yMw?_j_cY~1+9q*m&eTz-C5am7%QePP1}3>zLD|A8YiWuDd8Z6kGaTxEmPfuV}UI^Rk0T(x>EJS)axHRhhiUIcT4NkCUc00AZPV=d(C$jAsqfecV1(}?6DkMm_vyhF}G)P+nEtGCkn_4P|k+xB9yXgjmN^I}Y9Q+rzTi+YE0bzWPFrgLqYty<UXYgK>A?2?c1m01s}I@q^1o4UTOS!UU8P@|Z|Gf!DY%X_y;Up{`e?sCyrYdO=)T2+<Sx>Ri`E))=jD;Hm~`E?^o(+Qi0gmhA4K81i1C1`*Os1zQsLJKg3fmUe7>ib!q7quBimg~eAn^`=$5JWd*Xt2TAAZpYqV&@J+mkhdP#4l{9%y1Gzmg$Ygjmcpo>LG~M5%+uuP5<pdj9@m$eGx}oM`Y(e8wY_vAke3eW5?JX5C{YU^$ur4Wx(Z#+8gBmece(ay-^HlC?0~4pE;AKJ{>fPTS$TlApl`2@%S+7<X#<f$`hk-*6zZumBM{R*YQ*oY{@O$&^apJRvrgMu2Hh-Ox{L>nIjIb%S<qo;%6JhZ8O?5HW*4z38k^YJ^!hE8I)&|qd0w@_nOzdvI8l$nwT7VJ4lbq&|rcOdeY@_eV8FAl=P}#YcsyA7ilD#oTnzb_eI^-$i3z{9DQLyqM7yK0$(32MA=#wqwKO6m5{cGWNR>;7L#*Hi+LrDDo*$v_#Zj3lu*sfO6+_5(cT{tDRO|H1{E7ngbh@{10qZhcrXGA7@+fWAvbL=NZ1<9{vx(TXY@9nLGPii`RW_-h@%JbgAxcKknmtby*NJ>BM+IQPshxSq$WUt4yG9b5+x9nLZE@kgc1czC`}@ayl(?Ip(c9*@*y?tM<LDFLr&ry!i|3&hLNZFd}iFljazislFED=I2(EoEu#dHbz+==Kp+l+=yx1Ro$!I5PM9P>acaWg1H>qH9=MH&TjI%87Rcr{zRpxp6qNz^!9Tq-H#|CigJAG6c{J36^kH7TgLVhE2#~Bm-w1NpbHn=Z{}jICID$O&+vX{8qXL|CaZ(l3oLq;&M+wJ~>}p{#w)Mi<y_c>JVy~pzHh*)!bw>JEa?bf+e?IMwt5&r|z_BxDXMZETvpai+-~<AGaC!)aU`4VwsF9ZmKMgk2$Tdhx1oPn<BmX#vAqQV$ZuW=Q*jP!el`Z6GgsU}j6kBJde6|INB$}G7+T-SNG{5~PgnN=idN~@s6p6l%`$GW$WKM7s9|E|zi7Ein+9s+Es28iwW>aFtZ9II6b1kRNi2!gD0T3ssYL09puG<#VxAzy?5*&@)kKNaCI_{f38|3rx;W9=Vt?CWb`6bn|x{Wf^4qGFm!U3b9^}b-iT&DY36ymO}_I0*nA9-r_R%aQ>_I#WRw~*H;uDM>4jcc?@Z5?r@zhYqre)yM^Xie{Zdp&U!b~ay<F(ujdVvoi!O>uVZ*F`SW`4XJj49hewhI$9g*p8g;alU4?{-yRYi!YKrij?NMEo5LUm1-*$4O=oyGng!cFB!!YS1$MU4Hq$0)7nJ>SXQwX4w!H&_`<;iECvCCWvoTWGNnjlp!5M&YY80C%!Q&r355_!GOOL3X&AG&YK*JZ8fIy&H(#w{*kannYSr~#tg);!5~>8HQv@Xjs8BLN2>~TOF!}#{R;ePoxwKhd*XL=sdv~_i=HKT1t#x1CTDv{G=ARlXTSEb$0;KtkvOs==4>5$};+zx!sNaD4Iw84<imEgrF{DCPJggYI+#se3oM2xqu8ABsh^ot}&TVmVdz$9nB1TY|ofMg;B~FlF0tZSIBupHI;z>+&aKZ^AI2RPn5<{Dwk@PL-9XD%-9hY+lJnvOi9d>S^Wlla9wzJyO;%P5JC}H{wDW8g#95r22Cx>E>5W)z0^AL_-$k*m`QwLtM123#r*JXFUz--3u6erTdcfPYPNijwJ-MQc+oQ0jh7uVQ(bs5EQ+mMjDr0+oq`GSNCgunyS2_EcmazY>fOi3}`WkM(sPACBd4wR<XfCmx)p-)0Wz8ymK4u_}2Px#49%P1GdHp?)kfuaAnd)3ERTPp8FZMGQ04o+ERs7wnW_Q=PHUByY8$z&A&Nh1*v5C{bNzB|d5q|t+n6}(;+AMxD5LXk4$9L~urI~#BNN=Sacl%H<z5UfD#f(T$hi4%k!1cDT}K`N{FwjMIOv;g|uOFp0PT~5#z!F3?e$ZmkIXiAU>aPx0okYKg>Mq+683hW`rFVojM-Z-VKLU4Pd7g+?rT-&>BfEsuhbyO}1a+#j0vMO;CYD^y6vlu#Fa(mR_z;%8lbcfzkDss`ZH}_#m_KzFMmR43=WaD0Db3c*Qnlz<zUlVRypWe-$VcdHH+8}+pHps_)d<}hoUemi>GtAz7TL{O<=y;kbq3`N=TPMfudLb>YDC8wODoeq~kk>^`MQZcu9xEce>+qiMQxTf%yp<)zYP5;-g4azZ@)PPfp5bK$gKg#n7&JI63P|AqB`#Ct1S}}Q#^ix|X{{AU(sC^cTy3snXa)3s^gfk>1YSUWmOZAnUUlF3S`*4RyVqkGc1wpTv&4@z?OJ_``uucr8jaRy`WUL%snKXO7+)X9aT>>Q{5l7Jo*Fash24@tcjr{{w+`rywij&=zSMGN!Cqdf9zP7#;f9g(uzw*L8{dYJQ=2a2VPDuDINuTf-$Drdy1yVPZJpD8mM<@kh0#g5?7TMK*?3wqR|?%0`>E9U(k`lPVTBv~gft#gzLaf=tiJfFYs-;EHHD;H=qrD|EUw)#>aaCRhRupHY0Wmp4YD{7qHy+4KvL$J$?BhDDIyZ*dJ=~s;!rl|rMO9)7j68KBD?cLnIcIfGT9%Esy%v<I4Kn<;<cj4tFrp0+iKGSoE~2MPX+SPgLd&A9v+xwAwgSe3)c{q#|Mz}zQGW-BF3%r^^oU0-gz)Ifj}M|uxSxeG_W4rpm0w)50b|m`Hn5E(5fiahKJ5k@lEv-d8B^fLHh6#FDddislVtsn-?vtiw=_aq8~@j*~I@UrSl43qc0E-;^~hSk!z*}YFk`*;=C+8OyNsQ^kC_mYL69Xdhh^t9`W;`KHP?eNm)1>UW4oUw|zeQH|0KLb<r6@-f=ol6vOdC#s(KR4DQ2qHeqFMaev;^w@&xEiEG$AXnIwP&3iE!k93WPsae$~$=;xL^6$d+C7EP{T?QH?n<HZ*B&Gbiyfdp8lb+gwV@eJ9R&#2qJ$Bwi*J)ujIxXz16SW#guG$_7%@)NK17`@Fvz?c|AxqS3l&o4(f2D9+MWJMRTJ}y^DWt9Q@>F$BCKV_`BC<o>6JhDR@K8&smg3nHDY1G<J1Iuay4X_{(y_9Hl-+fey*V3jleq#zj-g^3VQea(t$rKyZINoL@zt_=v8UMQt5IDsYHdcfTQ~nk5z0djF7jne5fKrQjq@OW({&L|-^bTdUQ_ClJ2djc+#2Ug(y!aMa$dA*OKMNm$$dF)0i439lv3=KJ?qQ>000001mi#$Bp{Uv#ZviT*xU!yWsK4Y&ZLuA5`-a^G6p$g$iTn=00e*l06;f{oDP-I3Q*lTbVVw|wtB3g)L2m|{yUBL5C3F|ovt5YJnj>^&wX7)(O)uJ1merWunGmVv~&{v0JqDQJ4jpBvB%x@6{k*>W8JT+YwnO~4P*3HBHg~<<4d%5KF?V!8!nnH+YT`HZGlVSxaUv}A0tlq5gu2*i%RfAGxaU%3e4dv0^{Ke@qC0^{EWr%d@)x>s~(E}G#F|5uzVtbL@|@pegt#)%hzPRk~z%$s%**fy?|A{mX}f;__xN$+*M)Rn95Q@X?Z}B7N@-qF2si3lLMjwM66=f9cWS$0iYNT{5DQPlb-)rE?V0Ur+z;_nHjIs5M{3i;`4h;8y(a~p`VWKt+xRwo7?dmy!GFN@H-J7<PJ!;DhTuXGVYe6hb%^@13lhxub+&>e0i3vT`TP%eOhglS-?xejm$4Z47?36<;ogz2}zE_4Yvu)J)v}G6_Qlh(d|w`3+%}<2s+wu1K|ye)w})2w%j`y`6fu&hfYtsEcstsQt4s#acl>3vaYUr+zc7=3lOOv7MaJkoHjqB<HDQaP<P$Aeb=MZRILL;5Kz$85d#u7a_+N7eHuf50CWY^@=?s)ZMZ0+i&uZ|Gd<Z2y!>FSz<RKNp_eD9&+ylU6+a%n;h@y37fGh~`<PjLZw|ySL-k*W*!RsaPu0#NjrTz%>dkdE`#g^JYUVv{a%I%+CpcHz%G4VAxL`Mz8gO$9(U(hqn9c#31+<MP8+fw_YA3wZj#d=pS_UQ4Ip+bDwLSIpucajW%-(MH8}UAq%e<M;I1eyx?}dS*E{vh`xb=Z-aOcZ&sq5UPuy3E62(m4<D6f#e`4EX*HS}|Q<gY}X7=bbK-xBOMSo3gRYw~(iNqQkauIarGr1-g8M2>UKI!G&Ip(dQ3ZUsPEl`c%+R3OgxFLb3m8|TtUCgar(DAt%up%j6NVZSi%7%w9*+7#Te>gCGOJV$C81ZUHKgZ9HBIf3nfh?t`1wB7|nP1Q+wc$A>z^wy3KYD~D|+;l$;Ro%Oi{e|Asamy*>$C^VArzrh7+MhTf5s_gsJcgP?_#S_SNDN(T$RK02ica}XS3IR5ELCZNI&7YInRqM<1EI}#!6PD};84g;i?)^)H9A|d5j{8Z!buZ~QbyLWP<grV(ikP>rn7V5u7T62S74Qq6@)l{#q~<ANKU8hp-C>4K8?^=%F_{rGF8GAY{SbX{GJpua?IAKqJx(g0O+|;K0smZ@^ov%YnjUz=izy=ncjVWF}aCD9>{aEwlM-Ri$0Q$_EW29{hr&Bc3s6Rxrl+*sBdYtg!-EJA^4{c!C>I7`1A7Xm7GK6PN`|p+sPXVOqP*k%aZrQMI;+Wlmpckj%`}>+)GGiCJN9ejJh*iiAg>bIgSwf!BqmDI+$~9>7%G6x=OQ?eZw+yA2MmeUMtWX_~#?q+vs6;TFDi6OZyy(4ZU+f*s(|S&}4ZoCYNhpvpmLT9|O@x)x>y;SZO5>NdZ`qmnqbp-VDC!V~NX_Q{#T#odcOZx?XdWU^nkQFUUi1k7`q;l=qyKFk6&PU}lbQ+NW}B(M%o50&#kT{Z$tHqW}*z8P1{|(517el>VE;>a8i9+FWU<B~>qxfXEC;0}fh!wEST6paZ`QJ7G0!lmbf{%!kQ@gOG28lByx_rw~@fGs*FRFUqYdWpe8N9f-i=XcMKKF5W`kJfdJi>EC~#sX<Lss1KkeoYS5Q*FS@T-7p0`7r^~T;^1`t_hg}!ZN^VsO$5!ge{FLp$C6XyJPZ>9XS}KeKTzvqad*7m=+Pg1ViPc(&(3;nxk&AK<Q$L&{hY^Pl3a_JM@*qD5x~MCB@3>EDovF<J-8zPMAC^VL&;wf0WNZEkb#s}*G60_^{N`{A4)ByuK|U#xwjoKPpS$q_f4{=Zp^WpK@T_VmkqyW&etW8#TO9M!}HzE^{Y6nE!YBa$T!}EY@v(vv5gj%4D--X23elswhL@QP^8XY2Y^k+Xz(WgC~v}XK7JTGEHFy+TDQZP38;%&4Gy!~bwP>1)#m_G5g`GDHU}A;fIsaRNNt&>vaw^7Dym(Y6}xCK{mC_i=n39}3y#6y^q>4XDyW*R(t8zsNPQCkT?pEZ{f)cN-7Wz(FX~QN2%m>YoMzN;4H5=a1kmwvaSoz7P3mS~r(%GKlv0BixjEBv9~mmDUC}_{elxz@U1gNBe&KWkyNbat-TV6p8iaDXl`^I{9I9E3J-|3O+O}sF)+i<{fX^20qH>c(W{+bOSPvNC`u$6nDL|_E7F*md?AsF(Ng65Wz|#TN)dEoaOziq>;=0~^3*yN_HTLeFv|m#buXG-{J-Y{hlw#Y+Eo|yFfL3Byp;Yl5fXaJpw;|!!e5ktiU{#f1@_?(X9|ax7OnXmusYyb1>r6}A*EVakNnF=<Vc!l+`fL?>1F>Qt{EaG*A~uZZB&k^-RuxLosijiBMlC8WC3fsla&a~$fcZl*KsA`a`LG%a1Edd&D)FYMdG`SA0he5S28qc9mR@&auWgr924B*>jWX7W9~2HisMN^zPlR;qPdNNft+4Q$o4(B~GMUTA%O5=aBx;6z+$QCrEaSx!6FRQmAz&tzeEscDvp=h1<O{1dRt1O^osUDy74;pEIt0*~Kl3yoC%9s<z0Bl{CyB!XN0-NE#>#e9@mTXwd`Lv|@!AcW`KF7hVdqoyISzw*6naN3Xz1TlQ79V;L_Zug%~Pa;gf2;mlFTt~|GhB2{JjX@YkV$(@ZRa0mguqxJg)vs<S|2Y;Mn?6EINzFt#<U(#nQ4lMB|+)NYt16>qH=Gsn&Vah}hy$7mXNPOGPnz%;OB$OKidf%YMngx!sDNk;M4xow3X5Wct(D;~V+lfSj$R@ppL%(t(heW!LGbqAM!1p|`$cot;eII-p(GSLnXu`T=4c)EWwC*r~VR{d$mtIC>ChZM`SW;kw>1#7Bt&Hq(N6N|z^RH768~DUXz6Plw6fuBumW<tZWWvoW@}KdsKaDsLBA^^mgKhsBe2ub@Qnq%jSV!3QP3?6in-yF`VC=Ho{LUwUwu3BT3S=!Ghp*5Es_cJE9v6duJb`DhNNyM$4b`74;P@Wr&SIbCQY^Wz^2XQ3pAl5F>>ttqd)7RCQ%#T1zXBUsM21i1(duRX$PGk3eI;--Ifyz5j`Ln5Oz0X6!CT2w#LUl9A1m|4S7NHiH9siXqmW_aTL->&Ib+PGV-U*)~9E{C;qSyr|A_+B$-KjS+92|#|qpD1Sy^Pa|<*PYR#b1b1<ebR|FZX{kuyM#{XHHxHrMT;bCOD|F(I^m42z@{n`xNd8@E;<f)4R3v0q|U-@sfp|GjiVlvTKvjc>XGQH;d#W~U5>Y<c5myY#}ix!i9)zlB9<pD4_y)q#gCL6#2$|T39QWcDgpk1W$%i}+){<CQ>1kIY`rX^3Rq$SR9}<0ce4E_(6|#=MZ!vHl5Nl&0LDmq_W7_jv&uYDW)VfS=E*H^0IpoF_6XX`WIT$IZDuUbp}z%amipZ>f&~JhRiIi{7NP75@NcJ0z%9Jls4ELk=H9!Kt`f$9_33mvo7pQIu<UvhD&g(BnT#ebkd&fs>t+rMr&al(Hl*yT-4R}`@VLS>uPZT-1wGYGZxZG(Ty_(o*hWg;_|2v^#PeF+s=z8?ZXjsAb0&Ekj8KSYbo?_?5%tq0;#&f~KV1=kW8XN(TdsLfy(yc)bdHj*!4`3pAhj9)la9lX1HEbl<$l<o7sWXmzMi$EO$e$|d-djbWPq^l(3rGT{{}haSf^X9)VS}pslGwnoR3q~9c4ycPebi((4#`}t3d_a=gN33^)Gs7vW;dh9Y&P)t*Gv`-@ciw#Y-sOlFS9+bgcLk(@A`K6lBY&dw2k_!*G%J%*#OqYV2PB{;vWh_#Kw}Tv%Y2RN*oij%gjtKU7S6x!~?6$w!E@I%Z2}6u9FXjDckT@#`bg0#Z{<#Zqm~wE`&gve9+%N+ncW`K;*FH1vUYu)x`F`4u!+mfvO;rOXAq3B3@F<*bhNU8Cs+1Mi%Bc*qH^F6R<Vs4+gMpgo`uhLfdk`mUU6_5n?R9y$hdV;czH5c4VuT_-6mBMX<*Cx(}GN*Z}KHP2&D+l#2lt0T*DC-KsNPzpmmVO1%!=_;sPeB)KhnBQK<3?KnQ{lmJQUCY&Z2u<w44Q$hosFl<B1(UUZnp7d0!@#bKgUEf|Vy@w<ufn3A8dwG+mR5PGPKr&W2KxS}$R<iO`XfTATw9HdRYoI;S)}1zhml|G_z&nF+i$OublE4oFZ4lO9*&m;5aQwEr7EpBM;wjMf`-(w-W2fB24+!$GtLKwmP9@&XC1}$bpnw%sJxs6Ihh}OLDQ<V?MCRo2T2n}uvl!NS8K_O%Uj`CmNOl-N6P^9^EUP&bbJnceeq*yq46AJIsGw((Bz-{nin?z|NKYS%NGlP1gVg(+8TeCtDJ}yBpaZ?TIBpRi+;*Y8|*)+EpH?^?EsrXbpdfhZzSgIEQ6-rt^a#`*TH+;i<K^A@Y}DDQI6+LO?%;kIRI^qU*5V)MBuF+rRrTG5ZgC-CsrWs0Wx*@LED1eFLyxOUXnk`?ubE*U^f+woD4OIG-@Umb~L?Wf(RD8r5&RpB(zb`w8^GB@yKRVAIG02Hl1V#fn9Ku{A+9k0Tf#5QpE^Jj>eY=o%8pC1PFL=b2P17Xe0=swapb2y>J4W)J9V<;W_k1Dvy@n?L+>23OgMgLk5w1NDUVxqCF)PCS}#X|7M38CqHz+6cj)FHy>qD_ww0v_bo)lON5o!tt8qZ8wBp70J1XYiG&#_|LF~z$_Y=m+Od>6kXLxhWgr9eiqF|%AIoE!s<w_dAW+q@k^ZA$kSeb)8-45M;Ik5b?m6%}W~EaSc0!}VCkbHUG<<LY3#%!?y<`*58`ga5-U_PaPnz_GQ!UW$!AizIs2oyr)9J#q>q*JC!677$BwV`fWS4sjPgbD-==fa5Q@32H1(MX<Cg(L;n-F58ACZiT_<1i$TgZHUv78)CvZ%~vBLLJ`u1G*~CrKe#<Qxdn1)bm<M9J|ArNS?vG;vyKD<z$gwlzvS0DQ%y+j$J;IHOZ|Xqhr*Koqr#zMQE@D!$jLjr@YCLKH_<o58hb+}U19gIINc?i8U^2^+a1&_PFV;&fq&Q48{eU`hUs$~jITqlMfCGB9NAOj|%m#%E1P(y2>&2Z|V{C7MGMOTfY$wo~Sy&AxZvIdTZ=jwD_MN26PjU9<7HG~N4lEu=fW16+umBuzxMjt*xpqFgBWhO)#Re+bR4?t$Kj-P(-s0fDAQer1yfyxjQ|L;`DDNi9V8oARY;rmlE0_lGK0j^>U-C|Q;M3$Z*@b}xI9pB|N`75uo=t~DSyJIEn$UkJ)WBs3vCW%E|d$blUJJ=jPGdy&>IC;e-_QgW^cygB>DP(%#TQ<fu7`7Yt#-bH|pP(r89iu5I$lmNa$;R|S{`r5xK&gh<!3{g)8oWJBfgEUWYxn?|gIli^nstjvhvxJ6AOXGw1QMFN;Q~)oDJC|?A<9y&+{5kcg)J67=aLvX8`M^0JAT#htCK3Rw;&T-iJ?fLnJ$YOtN=G5+b>^);$KZEc3WPZYW_a=eVt{>q11Ym{`x#UVnu(!^>h-qL(OM<UJTgvlk@v+h$X`hEf?;G3Z*6X<&J|zl)e!9el-d64%#>*1^)d))wE%6~W+D>Am7?qzc3VSjw2V*lt5^*jR(^#~`I(Vx%kfy60yE`U_0epFSp+znLtrcwFe*~u1dHm@Tz4YtyoiQcV2e0xH|D-PwD?N9s%FN8BmUj%23&zafI7+V$~=O-{)@DoxnT~c10*(3d|PNrV`Ik_vD>?C99c0c>gKdGi3n3H^;=SLdxmzhcpidKwR$vp0U<rRiQ=<cF=u1H$N*xUJMRg*(i+yn-*8|ZS}o!^bY#Ecnotkot}yd#Dq%&NT|K;kF*Xu8`U61Zjs4x5Py7{7sAbTNSon~JG^ejwrC#GWixOY8B;4p-yqR?&y+$){T8AZh?Cjb=6d#zat#FuJN_TLtKqv5#QFjiEpo5G`I;^V6(|?ICrDzjUR{a&Fj^l#d#eF)d^_1!<r8jUVQpQ;}IXGnr?vvCcr^ERE*5dbM>{GGP)n!Nt)zHHWLKC0y!5gEr1l5gG1`k?NGTzU(U=gqxMpG}cl=@|_72?RWBc@8J%?t()PLD0z@r2=*ZT4AV`IH7uhu)uF7(`p)l6bsLgOHXEk(THUF?_8fi5D}(aDZoOE`150F99LBfNFgKbV^c{z?CFOV8wZ}tA$3JzFh9ni0orDE|e32L@NY^q?>bof9!lB2jv5BeHrIlL$IjV-sfFCnx@3IZ6R3!f-%MyG%U>NVB||<`R!I~ALSMcoWF^GLu1G~xjY{t)urzrw090gJz4MtCkvBGPZQssn-(_~!Q>~ZxL*)%AUJ<kB#|-C{J8yO<?ZGSTipu*^RC3sB)7b0=lCl6vWg5;lXN09b)s2SG$t1iw9Ic1)I|tvvj(aVuDbY3iOmZ+%xj_^&kX6LK%{9juPE;%jU$JqIFC-d>6v_ZDQ1}?i$|COvdI*`ll652bjw6KouZ8OP#Ffl%3)TtK3I$vVOS#ENyBfVjq}Psjz}PO??k6lK{Q1(lL|AkAk-aYd}m3iT@Fc5{V^Vag~e#gbVM|1?5wl{4Kn<3(WCG*#R9gn^T?L;<lbc(0jNF?Tis0=XJO^xUyhrY!mKP*$*(G*(PJ9H#0V1TorDKym~8ss;$VPs=+*khlYNsk$IDFyxKMb2G>CuKB{;&c5xm68317Cgd<;?VO5dSF3w+{3{^v-Z1A_;4l!1jh0^230iCm+`f8Aj_t*jRBJ;Mh!-cuqPy$_lxnHxQ|ckg#jo_{k8?FH_!KE}1Z?-GcQcM?0rBB)e_7kHfTU&84T{;UcU98kCj61I8N3K67)gUSj{Iall70-=e`2q34;WU|)`!)UOtnCo;dL;q%wHojP2f18-iX^jSnWs4b3#@+e!$j59?@nC)Nl)KUdB8yNe8iwjH!`r=#3@CyT<q&BmwK9|n;M#<py;?MjL83zp69^I)Ji+(@#duIeZzGmBA#<h^n8gjOR8o7fw1A=#I>kKaa*ayl(IGGhEHaAzGbgsRxG=bdQ_b|c&xUb5mk8V>KLf770KMDV`D%n`=-yzOEfoF=S}PE+nga-#I4<&|2rMSTZAZN&ih1cSn6B90u5GWZoC%D%uA>KyW<|c1<|f3NpZtyC#^4C1Ss$zQcLAjoFu%sDffuLUf>J6zx2*LZyFDwWi;*xyJ7v=WL?<nHou*OdbXEu}b&a^%t{w=V&!2FPS$D(a0J+Dsn!@?Zq3cexXnN0ryz{zjHoMJ`yV(3V+@FVd7GI3kRSK1&Q{4p(H(QbI?#gLX{o^)hc;JHEg;4iOx6wmhP6Fkq4njThC>A}0jHjSRIHit@XZqHBgN=u0QN$lxVLV5mMJoDADMlyxeB1y)vUw>OfrwV^20rk>g!FexG7}X)l76%@XHe`ik7I6&rbbyIxdn5bXnDCn7!6?IVUKiwJEA_8yH~>Dd68eISk4<E@J9n>g}MTIzi$vM$UqQy?1@-r4^h-F<3b`s#HAZ_6T5fsZn2fG0mXY+T?(T?6(6{x`$$=DjvEm{ne56c5!1lXQ~zF~Qumr2h`E)Ver`8EpP<eHmFoR6g<w>!uk%JoGY7r!MC5OMpxI0ZGLo<Uf|b#dA$l*@X;*6vw$=3hI5*-Shx-*)zl%B0j$Z>Q5rqBSkMTtjr1ukNN79yJ3NZLoR#1?WoH@gohkwI3UOq6233D$>=Ap~w74#&QR*8>tnDY-9(_MO{Y^)foo<YRQE--{<XfZvHCv%n^RgZ`&;1y$@B(oyU2O7mrxrO=H5%Nr<q~{te{~$G<^MvaZP7U83=2-$vz-J}+&KxDM+fR~XX?C?`IWq)vpH$}y&8wC`_%IoVE(7v#01f-(7=7=~AQj;_LO0@W+;N4@*bS+U#pV@t)V?c2ifIiT)Q3%5_iptdTUT1Wm%*=E*x1;MMZf=Q;%uDR8l%}W#Ww5J9@)9a$D9CgB>VV;d@p4VfzL@^8w4Z{u(2Q6o^dWG85vXxk___gN>Gynz1{4RfU5uu&gvTX`milIpmdp=<532{C^MzjM?>gwezlPb@`4WVLS|o+dP?pkh|ZhO)5cIXQv1NYMcmya=9#9WQw5?#9aT&H&F5VPPZSHDeT>-n1k}x3IK|QwD6o0gu*_~X2s@2lQ!mR!VU8J<x#L^wcY%_wg`B1ny>p<aqI_cwe5+K`G6)oQ=j(vDCI9Cvs*aCZAExEqHj32^;OZRqx4z3!hKKIl^%ojyIEEvN`3N{LYYT^2$TtklsPIgO%b$QLtMn&!%*INhB(<{1=nIY19Q#SF3k1JfEI#h3W_a=DQPu9NuHnVr(A7TM(j(p{Bt6$O8>F*}DDhXlwO}zrmm3R#fG20>9cFmkumufG&kyc2Fk%Yz#z>e8LidCKoEvLWs-(-bn+wn~&<mhH&5=uL=)$T3Q3Vm=R4O71&6_ZiFtNAN?w_Lx!k_Wl`lSi#wk(km$yVeW)Eh!X2n=A@QU4zkzGgp*nb9D=wxm#}Rc;`x1uQV-H2<0gZ-y9r$POwXMr690PFn6PEXizW;NAhMU}=K7JaL?qTiG8|%rJfWe-B8I?=Z;Aq>PDm8p%Q8FX2m0V}{RKw=*onXQCaLD?0%R2V+Acgye-(!;+rBrb)%N!2+cu<xsER4kFc=k~oNF+X(P!)R8%ZDIAuPD6-)v!cV-KmU?OfP)!dB*i=ESGY4pn!a1bMXQjD)VJBewOIEDLMjeF4DC7d~TuUm;^r~FI&Cf@lU}Kb_Cchu>p{PDzVT(!Wq?7iASoR+&o6vgIz6l45NIBOx`&ht(gmk(11RNvt`Quy6g;qfww`lFESkC|fNR8ndP2yOR-%680ta=q<>0v;g+df8W&CVuq0BG;ODe7f_5VKUB(vo$GQx9rG7ZJK#vYBaJ9v&bU&Bdg;ZxW84NTrg!-q%->s-VY1=0=ynCgtv7sf}fuFb%Mab5Vj+O*$rsXA~5E-2Y}kth=1*ak&BpQ2+w0tfN5}7x<<4RK>AY>k`B%T6~v>C8G1bUMgi=CsPCO%rtbImpKsZ)gBGcZhlxhvSh(k5NR-gXEP@_9*Ph3?Jd={1^ZTLh#O5lQTs%Zbp4|{4W&O=dqk|(%IE2Pms|+)nV@v6|DNQ)Nr{(Hn0W7RB8l26)e;{R6lWoSBopr&R;`>$!X7MnQgGI3sMhG3aA$4M!QYw*vZKeMwH9Su0O=}oC1oG|X&_%+ByIT#jJo>;Dr;@<@TZhE__Ks;rW;~vTmkt6*Ueb8+WKm|a4iC`Rv<FIL1YrNJwE?h09lYY<6_Kl-Wm0)p&yhdv~+?*!q@p>Df@-7M+em6Er_#^7zU04iB`M?(y-X|1#!c0e5svFnDFfD=hW}`mcX#3)T-_Z&iXCkc}Br#T#ury@E|1-VU!pyCeYR(dP$^b1=upCb|sEc$D5xvGIy=eksq7o=3&7qE$+mXcph2ovl6LUc<x5B7HzHW7rWLnsz8uV072<QtaF^uy$|~MwL4q7GdRqP6J*@&pcCkn<OI4mCs2tJCL2f7>471#I-fN|?|9$=fl<5^i4Dc|PCH<bTmybYhh*J1AalGHI?W8C(|WNJs|cTwlH+OK=D;(1N|)GSz>8Q@F)+KwH`aQw{#d=_p({mRDL8SNdb4iUY4*O55>l8ZTpH0ls%(Dd0eSVpj1jKt$hrWa->%ZQ@AQE;m?o|QwUdN4(;`4jBSIladT3hk-%GdX8k8FY<;vOV*zTb;jd)N7K4sdS5*Fp5v$@yyb}cRn{(6M7HN5d+pLE&*RC7DE<dG)_DLD)BiDH0Q$d6!Q(&SHn0r;Tx^S7MHBJ=a>a*KNhZK!n4e7jz6jnRh#jZ-eX%yOyLxsX)ydkH_Av@A&|E><<;Vj1{_f=HovmIDz(X1rq-*dKu9)_G7Uy~<oDC2zsb4t7WE;7B4nv+PI{-)2pv`hA6nE=?dQ7#QV-jmRRldnjfS)b-^vcf5ckj;3-kYXfp_RJaBghgLMOXlyq^lLNQY;7hfI`e(rVv=Nbug?8n;DFb9#y)5By4L<z6Kruh&d`)uw(Qty{1`X)GCGO^Og^bucH-nrIL+DFWy{EBQKTAz)KS`;h0&qh~$@Y)J1N(}lW+Z=N-w6fF;YrP4O55u*LUM4eS86V2nw?wP>9YkAXnb0*<rIpvXL3q%z<~M|DdIG!PS4P;RlebCV_(cXUd&is)6xz8l}2MSY~YedW@Hu-+!Lc8cpMNqezI-~;a?>bMes#n5D>nSYmxXVQGq4M4iOPKh%H`nD%}$M<e!Xg<itqv2ouDr$8JXrnj<;vvO;)c0Sijgok=ldxk5CfbR%XI+JcsxvPRk!-I|M+DRlRjj{)(LG?7?ECp)~I&ISO&*sb*l7=toIGcZ`?JWo0tLA|}Wj}o~xFJKuDk;-a?u=*3+AMV>Uf<)X;#Nc6f)v@7xHuqA;<k5ySu~?tH*kDQV$meKt0|C^S0ik}f*4UBtA1=<UD4JZ3?j`%)yGoZBzC^K+xTYZxNckF-y?n9K<*bWYRRh*SP0F-l%07m&rpcsXv^g0^#{B(H9%3MD6vDI?g`JLj0WkD%SQm5T{WXgBPl3)80%W4r7<HgPk(zE{UZARJSZfU0HOGsWA#7|t$Uo#26_X4ZA7tjSViDG&b4R?r&n;>>dT&umAeqJjerKtUA36Z>SQmZ%@6G>bX&zP1n?4T9{AxxtEC7)Wh&xysfM`xo$OIDPl;vm+PwJKdI%FWDGoxYu!vCXD_9s3p78u)aFWYAO)F)rkB(5FRz);#|=BBH_?Cj(z{?`7{IqB9tY6e4qv(bu#P%wqQ%$>nq90yvryy_~Sbp{jCPx{ui)PX%@zbD7hKzGZ+@4j4cD`unJpy}h>ZFBjfwKli19!H8&POwETFSmTsbwAy>HWE7j$01Nhd@m_XR`9Eh*4Yh|9-JGREJSFkmzhj_5f6Yptgh3`&n!$I{CI`0?I4k$xDr~XW{IZ;>oSOfEFjBZ&~*2a_p}-V>zsDVP_!}pz?%W1=KZUA0p40}k92zbu}LN5I8*r)V#g4YV+M9KTjHO@e{SJ%1j(x-@;zmNij^nvRyF6KqDT4!f(W1yjhT6dpl=eJ<<S_d1}He-I&k;m$GrqR8BnsmS3pp(j^|W;1N#!e>CUq&V4NAoM$7<&7$rNZugjY~#u05^s+rc9YxbNDnc`bGS0-cQc-}K{W^)$BGa9bY)Z>J2pqoSl9^e5{F&m;mM(p{+V#N*?5vDztcbHF}P{Rh%JhZ-)HZQQLz<JP13Ev}NT`Eu2@^tlN4+FQ`kTB~cSwGOwzQBRx%;6f8vo>2z1cur$A{!~IZokh+1xNs2O;<*BZpAk_2xhV^pU{kO;xa%R&?>9_cY|7>#cfME=P%l%>e&2wpeJ106W_PfjO4C8T9>U6xO{y5Obg+!8{7L2@nC-#`ql}fV&KreOI~GJ_5ja-$Rr*kZRPHMapj(b&tQ=DN1I6#U`>tlGei*r)7g%&v1MG*@o2u+<1?95Dqc^-;P1`Z?{tYzInA#0-vktfwoq7r)Q_k;RmiGw^bB+ahBC9u1)Zni^g%-zjAmlz*>L-Vsnq?xuDOH;of<S!NW&;W1ma|t7MR$|<`R_S9$;-srPDuD-Ig%<VR8gPef{oJ)im=~5&Wsbewdb^LWS7-*=Uw>zKEtr%%r{L?Tv~o)3=->DQG{Yov0CA^4#P^DiYtsENZaCP;Gx}5n8C;2|d3GmF~lK4A)OTzq=j-WC!3WvQR<!{RdF50f=ROrb5DBUNNOj_uW{<=o*}PSfi#6#AlA<7Tcm`Co}cB$D0(G%0roSs;ar~Pi}%GkO~e`4N0Ut-)4|e-1Us62kX_Pjps1s2F|{|8(H7537&8b1jcHU%$DcTCnai|EKrDpdw-(wMgot)u^Qa<nqeu6=a|EUZaq@e3M*15;DX*PGK8F??P`T4f~w{?DB^I0a0fUQKJMacmR9<14vji~YBXSqLW*lKQfAV`@;48Adjv2U?UE&9asgd+6BWc$c$xxOemYKTr4H=%XYA5=+Nm8=w+rtNtOEtL&XzspX;0+c2D>yy7KPqrSim;hvA4=)5|#(Vy-WERgv^{S5lmspg~ad8rTl^c<yf0sMvy0G&h7`H>Sz<Vk`H)MRbwVp>330XJAYkPXy(+r7%?l%d!YcO=`=PD2Tz~LcBQE!Cc^NWz*|)_Dii>~WuS8rs46jQ0&gc3qu0_IRDT5*8m@mHDbl#n59uB%vFH0wSs@<S4VJhRg5k;!wQ7L3+w-M1xp+jM<%^4c)j{fx?vTvB2<L*DDR`pdf%wHtzXXh$gRVmABeUkhL(t?1Be|=ajJG6!SVSJj6q28D&U2SGuCs6!Q$7rEW<`vGq?kNi7&J8>>cL=rGh2H`+jy24!H?;Ug-fJh?U2kvlPDCKNJnk&4u#R<gh<iA%y6raWP<VlZF2cj23`g2W=_{sF;);I7H?NWsqyC+wrtDBY459?w*+}@m!DAuCX$+6+FVqv67!(pJXTa|_Ci`X5KJNlG0q3X0{zldk-^2@P-mW-eA}CUk5xbv=?h=PepB(EXT)hnzyhfG5**q0Y`!_d=4$&wvllg*!c8@NHgnv3wD(x^?J!j0e>^N3l_(cfn*7eC)~RiW1?+%(j<Sx0>}oV<sM+;hW7PK+ZzZyqZjl94f5&gb9-7I&p!Mtd>Wwlp<7Sq^KZsB?NM=yvMRwBYzB0{g>Q~ja>gvBK9Uo9Egt1U-8=wV?o{n-_F7{jaLFAro+bqV5doqZrwvSkEV2|Lnzje#r8i|B|_1E%3gO-v^7^9hvWN#euCmNkC7_XE&0+Mp+RD2rT)kpi20EM0?6o8zrWw`&gs;S{Sgrg(OVDv{FVvJRI|8t7WCt<0KYS6HO$Rw~)DlCnv)$)BcoAagUf*k5AvRIhQ2}z|XwA<vMqF(riWHo@7RiT$afh?p+oqlY)fM*<j>~wxAxkP9Kpai+2e6{hmd(IjfAD6s!IWU5{-(|r2elujd9JA#ZkvK}tJUjDr53@zZrBDOFXx?r(;fbsT&mxk_Rk%XLv~G3_nnvqA1h0|;^i%BLwJC$J#|GD=@xv__b_gu7a1!JG@wcJ_*u;d`iZ6n-2`Rm(If}EX8nV)l)VSujfpt@|0Pv-_rnCyTN@MJygD&wiTdA9o*PR!{P0jlQ8@Ava&7OgH3_>uV`Y?EuShEIW3_?d&Y;LJJk?k#-bHN3zc4NtcNf5Pk&BrZJq<27UFNricb~+cdAT*j1f%AN5I-}!;m%iays<)kw7#({0IW!Qp2I2QdB=aj1RxZkLynquF;bhc3`ITIXgslk7$HNb44I<@`*mBAKoo+aSMj437Ng8xn2LqlD4A+RLjcc8*oSK}ma`AGWFS1R$B}Xq_QWQ2AsiqLl1XxLlBUU}rScaYDIs_v&^#Ulas3sPHxX@4v6N<{Rk500X@xsc^;_<g!bYL&GhX#x9Rgw>XccYiYub~gxce=6eh^T3cqV%CeVk4DXy7xLBx3cM!rcgTxSfKZ&r}l<@x&89B{z4VD;QD=E%ps!<F~t~05k+I{1w)SzoH6SZCQETxUOS=Q@u%b_G%G3bfK75wf2MltXyySmFdH-~`pKBO<Y_<4LTGHPyRg|o?5|G3@z*yetI-`}O<4L%_A#l((aR-(-?R=eG)D25VMX(SulV(^Uq#P(JK%|)Ad5cSH>r*>5w2s?+X^Eb^fudp{c}Z`x2KS3tqvn}Oh@DYzcG__&RL6A(SRF3L#K^)nxJ;rv1^^f0y~E#w;)_}AMk2cLebS<ZIXX@-h6<2M$lAI?4NThX3nT5fCN_wQ41vza~h(lA%YlsXT>ljedj_@y3UpAoiWN5I{NNNtas3l-V3h}M4?-qEzLAuh7iFJz;Y#~uHGDc{a{Cwqa_C=lt^3T>Cc7@1sejxu-rmkgaHx6xOy1#OPkAXeG3WM=!1dvLk%v<@&Qc^IYR`_aKe}OK*6<LFu$`-d&H#&jcFRfJi!CPAT;h7HjMd>H1xy1?xR9n@Jk6{CWI2c%;S)06m7FsF+p}cs)4QKO;NU?@>v0`kUpc>r)__DZ`h}CfjnBuvWPrz0SEe&f%$JXQNYPLfV6_DG5GkN(uJYE$QwJPbc6j$Z6sWB^*HsLOl?~?zCa52462YCIvn@H5sB^hgrcCoGqftc^~D34UF?bYh6U_*065Wx4rh0XXv}jmp)|!n6YWt;u9vXRlnZeSSb_`gT-BM_ug>6()){+ZKoWofk%IbRX`P$T3k7)^7E8AtN82LK3WWGKs+w(z7<XbT$wxbf4jDTkcX;49McWW2JcUJPcPIn|$U3Ra+A?6_h(T${P_RaXF^hl|A33MHNbWhdh&p;}DzvMrQ@3r8oM<LFBS=BJF!{Fy_5X$`m2VK$q3*V4%(Y5>0YcIlXai*0_l`oG2l&njDgfer_WPu&H_-$}3J%4%8l8H@&LUIPN|4-!ouriDBc?hGbpMhu1-1q`mc{~XVfmdf7j4|d9F`M=pvHNnyR7KR5-)}4MU@ETMy4hCV#$_9lG8m0FFT8f`*##Kyub=|2c+V(-fH08ODAI*bVT)Ds(50=gZ;LrhPm3~Wb@4oi?@_gn>w#%7iOO$E=WaDxo8T2J$+R%P#2w3GY)Y)-%MaQ62{xau|~4H_aUbw2P}rpBTJrz{x#Ba^c}$K^ha|P(@Da$ON5!U4~u}-{CXEk>QEyEgo{B;*q{}lNt95JOdKBXit`2_$UI8a#&3*Eq4macAMy6;PhL{I*oHBfOJw_($4(pE`G7&hg)(F9NTrC<DB!h&jOaK&;nQ1zi~#s{sGMG)%+E#EFcUJ|bKvwxvUqba6RS8a&2qFyW3VpLaLQqnl&Hj(JKt0#T)#2LtzU-or|rfK7M2oc#{g(CPk^F~!*3p?&b5ip_)>cLOi&jW3Lc2>vJZ!nu@RXdk3IZE`0}P5BhEQBaln&;-|a?s!Nz#3evZ#31yF;3t_A+?#N+1xZ1C1tppB&~&D@k+zE-MyeP`{xVfsUaOF>u*Ih{1e1zMdi5NdBmRQYOx8lKC^Lj=vdgz;Q%H$zKwv6(hF5xK$BykTK3epu;Q?`W6fQ+MNF+8rmennYCI#jr&vrjV#=k-+R8Lte=-A%4Z7CJLk4BBtwc{*(z#jDkP3k)9g*#wa#lBj=JvcFR$K-E<b64NN(mw3Bu3cYzRrhQgWJPB?_Ys*qME7pUKh5l*cu(;4r~CE79Yin$|8DK4}z^^$3?xDF!ZJo+vfZcM_*p)lke^m#oMZvHFNc26CbXS;L9#E1c;gOJ>uSb~KE1@=%StlD@Y4F1%B1{=@@dKe4MJ(C`tWhQxm4>Sk}!i@%IM;&n{QuBG5u%=TsCF=N1l*?dJI+%y&I6yw~{I3?x_-lIt_KqKInEtWYz(C&4!x|V%kcpKkfhFbkSz)UmNajXvl=Yds_&*z8lcpRTJ;Tj?yVHEKH|4-#T*gOdX;lC5H7GimhprzLuIkd-+L}j`{d#IfdtD?!xo4Fc^4}GJRH6@;X%^j_F%j>n*``{AyV-@y)R@-Gz#Kj}c6KTXtA&1fOq%g-j>dGJ|G<j989j@;l?u3np?h8wA9p9hgu_aBVCuq<Lk7pDBV)(grJoXy0ouEAE*=Y+LRda2k~#!w9F#XG9)&X*uWp3aDQc3v&Xy=rAD@|B|JDX~Wv~J~D}#(=e4-6h1jJ^yS3Hd|e?_~x%-Nm7b|=m3L6(rsCG%f9U5mJ9&IdmW8J*_RSkof-MGZdnue4!OIVz-JL_ZtX%a6Re#^xpba?b**qZ%~oKUV8=14a|Xiq#E^w9A#;Wrf+Q^s3CD7kR5YiDA)2*Xp^=e`#l9Xl`<4XjDY>08QNy&ip~<21VcQ-!9U|zhmKCccmbyFTFX(-~nB`dl9%aWMLcVFOSla^+8bIs4?24*oOwv_LmC{7#w2S@|hqUakk?f;G5cUC_biQ<7u@45V4;x;eiv1^F#**m|!RzRlxjJTL^mv)LIN@Pp7hjYB-H$dAuNGh*50PIftWHO~$IP=Kq>?FBxB^kQP?XHJHLtUo~oGi{U9Bo{1D6P%=|EK0}%Lj$S%{xN<!?_zGH}*HW5X6U}Dy4<?s+xYDY{oA3r|;_R8EvH+;2c)UZ7H}jVyfNHj(u^*dXJEX>NQOw2^_~itkBhk#~*o#}}2Wg={hII8fUdPbAZ)=22mo@(Rn{DlKZAJP}z+bUJ5Ixy(Q4;2Ch7hh2+<tLJSD<H7w$|%o63$O;MH!xp_rIxbU>=Z`)9hd)y(XN9`4?8^dW!w_8_^6`Gn^fKK*(=;GKyyKv^Bx>aonJqr>qGB(`j8RdUuSN;<L>7)nF`x-IX$p7Qcq>WfOW})0=+;TxAU=iTm{fUaHTv8s@|lCph)z(w>*zR21kC`jKb_)?)FHE0JsKfB|KafO@gi*gS{N(aIZbjEH}IiZ^3m(kcnX0j|d6%o@Y`=3c62_G`%sby#2G$#&1<N|gG#oY@>6(ya$rzIU$oqQ5s;v3n;)fdD1{$j5AU^Y|uVk6Psl1>7w)c#Z@HrH<dZR*TF3<cWdthPZUglxf@D$(GQK2liXvEneHfUKWY>))EYxm62YLn`dBd$96m4S`BXvQv4P+Zq-wDN)qif!pAerd@0rNoyg;DBxNvB#b5Q)rVRk)_sJb2>udOhwlJBeOBDiJ;!wQcT?Rr4mt*?h_kFm`oC8Vem`Ap0YVwDaG~$v(=T%UCTw<uIl|v<<hB6!JDMelZ_-0aEOKNrl_}Gx#x{iJs-9!clW#xwelaSp-BZ586s#tGaGK8fudTBD=-(-^7MKB4(ihrwPAA-L$8lY6d%ff?&<Ii-$>~|m+;~Q1KW|F?v^YeMVp`BEY=n{~sI7p}tev*Zxme!~zHKv_y+V*<=<sNU7nP-XpgYU%sZyGlBqN>^^dX}Ul8s^+c&yaH-ibAv_Q3E$r^60l$rQ!nF@SCa!!E1giZrgHCIVpFE08gKB7lb`Za+pnykBE3h&r#uYos&=M3mc1Y&~$`6y#f+aJ4tkfRu<Na28CPDI&nJGBd^yPs>^eja$hJ?!=ddK1~pEDz=w~+K)m+dsMA5!6a<>sE(6*GEWEWXi}hRfvc2bL+?1=4uG+icjfa2NyIY#|x$&*GPQx1-zbk=JgK3Zf9;*~6`J3B{&GYpeh8h*}_81zi5#NgjZfC$CCpbQ~AmZbPOx)c>^Y#vJwQxn+(c9IdjAW8(-ni}!oxeJtEmwdo?Dj)bf$<p`VwTQiJVz2b)C$9Lx}@S!H3~LINxHz2)F-<`Q5Do6e{6G$EBo?J0C$Ri)+!m|A@sp}rzC7CpBgj7zjcW=gGb2PIdD#*`O(yKxD|QiX=0@<H3!klSXK~*3mjFY;dMCU0R8$DHocK!+Q5%5r+DAHL{XxdOtgK*?dPP9K`$oyQ7^%Bm-kF_cVj<3sq7B70Z5hv3GHc>OKkbomD(BmgGk_4564ddC<*_Q?-*}JWHNU#6_Tbt3GI^@q}2{9TAg#@JFEmY!)ZU*_+z#RE#v!|=PjMidw3<ALlKb%$|;2ksK`l>!bLN#+gq2Rmn+1a-9IBMAE9~%@$x;sP7s<2D2jNy6%uNw7%2XVsS{*R8t=p1l2sPIVrJ$Q(X$TU%yUw3CypnEwE`2MJ3REk@zhKUL{g;{um*X2I1Wa+$6;!$piXV<^u}v(7@12SZS7hKne2yzM46=rLr&<KME!t_{4f#CCjEWIJlL?B!AC$8cxj|n`rDa|(#ifx7Z(A{22!R!ij5nOwj>L9@0l?D)d*J|J~3%E1wh`KFi_di^T|4MPr3i;(ZfY{G_6g9vB&z6fB{rIWWaNUfAoJ-n}B7l@m75Rb(*>4w~z%ihS^vHQY(DYn^tDJC5YKuFC-A*#wvo06NymEEz<$ss0C<(u?LI&iUgWH+4CT!P0<c)0?2qLRlwqy0ca5&Fj_fEl*xLxu)~O15`oW3#~}s7dDj#b40V6RMoQ7kf-6Lj!S58F8)UX9nA)EyAJKv<S-X4?-lxP6Y%RHqF3ppa0nT$ptkFQbcoW7gN$RdKM?xn-7N1$2K=HR~VsuC&%$BBv3g1(Im53G022_TBBaT@U39lKEE>InEJCm=6zSnsk_xM%JbrBE}*|fzK7Ve4s2%{JZ{%-xAXMuRi5MWD&VcPyG!!AyG@y*o#x2PpL@0A|T|8BZT%MyTI;oSV~30u;aZ0ZR8>%L^j3$wZT0Ac>t1SW_FOt3E=ow4KEMCRMCFH9Suv!{2ks1Z%8)O32&ContLUQx}$go1y*HbcTGemOC_(S1QFt)a}H6H^`mXjD%G7gS?Z6h^_$<3B7Rz@5tI=}+K8v*Xjz#t8Skuk@vN5~fp#E~s{06ynZiNU-Wi;9pBTb<YFwNxZ1U=Q!M&)_lA|kRjS)DHciK<#qg&b4xKc$nvtUnOHje#EdHCg}Lfw2xW}VTV(rlJQs19V~^j{A3IUyfl+R7ud&0cU?IxBU&M2a$e$ZkbGXz&{{~%7O%nro?8a5qiMRy%=nbe%p`zs%B{kG=rAP&kk#S%BbXceBIRbFe0e}IUv7QPx2kFVzZh%+hjxe%i?PK=u>NW$Vd1O_&3C@i990W42)((U+_jzm5Rgm!WS&wBI3oQc?nJl~Kw}y`h9FF9PKPSdK5G0`7$-+9v?KR!asER;TIz0oSYT6Xz6sN7TiI79fp*G1sk69CQUI~3%sd(Po#fIh~&DVgfcXM2!tefi|1ITXKTy$UswmA(Vf2|ZN{5a6L=g4`!on{-Shv5QXovP1p+GpCuvEtck9`k|09vvH*G*Y9@@3A_-D%ZcyqqQc|7gePVonk9|KacbsjN_{6l2Dt(PloDQil{p}8lcxX2c|+^(Th0mUwKcl1*{i}KLdyZtVxl|++pbZ9AQP2W=d53G{VRFif#fTU#4m_?cWmh*vZRaiN-OCU+EYGq!@?Tye0dxi=-7QBm}m4<_h!!HoEn+jpc!0fs>{(f$sMKvQFM#=vR@2un;rugs8hO9upVZZ_%GAg~Q^SkqE4}?(V!KQ9j}sJ^Nrp#0LH1gLQg7Bh0hRnA=M7{fHvH(=~?cd2t$7`oGxjbgrCtJrL~@Bef3If%7HV9_bjf?oe5l@;+TE;LuPdiG?tmT+&)0yON#olJB<^onh^<1Pxf)+A&$C+fnLQ)rC(^L3@I@)&ERtjm+vE!2z@0eU0wfal0lyVPOpBU8kLwIl^@w57@@Wdb6H+EW2ohp+{c6M<<hjG!CV{0w1rB?f7fjjf(4N$`OhvFy?S8V-jwPZUO}k&w!A5A$N{bOe><r)Cw7alTnTdO1CUw(JK@42VyTan`vj=uMu&-mi+KF?Y3?KPx`8g$o|KZsEwT$a83nU!31v-2%xqNM)SQ@Z!8KnjkQY6dXs#eFeIh`o!mNi+T>F21kb%h4hfERA-#qaMC&+17UZA0$&zE<h1LvwMVfjSNz@u2KA<dNg(GrS)RdV3tzo?rECgkOm*{)Ta5cHI_5aT0rv<+g*y_uRGH9dAmrC@W*BB6W&T;P5ND`ez-Em!{UPWklC4O^(1BiqwOa_wUC#1&iq)>@^EpNLG!$-p*|2CC1UWVCDpe)L<hvC|Evy!G|3GcB?*5T;+eKwD^nWzxRrYyU)w!^g<xB$c^PH^g4>Hs&izY_NVJju9bmaM2lLtPxXpe!+PqNa=#1p-*J)v8q*!6-4uDsAn2*?Yw_LMERrJSjFb;4dV}4D|~)xa!#f25wrkOoWGt98mhhgH;?pQm0jh5Bd)PN5ntT=y=BHv^AX;(d0C8SSjk)eaA<fGknS?KYMr}!3;Vwg?7PzhRYu|{X`@!wd*u+weKgei*Dtke!4Dlh;o8koad0Sw9#j{SzTx^8H0@Oq;z7=G3}o^2GE($Dz`@?9)roa2rzCR$#x9HSNj`Dzm#fnjwb<R=t6t4Y!oa#`N@<t-N_S*D+UaGRm-Ts&~VvX=nec@YKR9kU24`g=0pO9xjf+JJA`yH8P-NhiHm=L9@DXBh9`I9h<4^+YgJNo%D*HXPC?H1Tm~^ffa=y1T(E0f%6hYD5_=WMV4Krkij;1Uvh;=<LRN%xelgrvuUQ1c6H`Zd>X5TT>SWB|24Tt1g7S4LqWIR(Jy_SAXWoo))5!Ky@?I9}Ul?t<x)V*^tm9t>EF{`7&}RABTp+?jRi4QuRpDp-8J?`k?<5X6{|{^LSjP+^LE(cFkMO%wbKoRlYEgKBQR|JX_M*ve-<Hz7`h#UCfs=xsEChootQ)mrh!G|kdk7q}+>c%Gb_=?es)XZ}O-=O2tK(3HJh!Ggj(@8DA|}&AR0MeG%&Ww;&p*0~Kq>(lOuBz^TWn@Y8raTVHEErbnPJGrmU?T@<lvTdnIVo@CqPZ?_52+D?4l|<O&6NUC1IyE2kI@{i#yclk?w!f+`FO`$9s4XLM)j;ou-+E=2F9LrrP~@`8K>mmv`6G5|_tagt{BU_BqU`mfk!sbm_Jw1zuK>#NHyZZ&6siQ|zD7jZfO~=t2^;4q-9~(EqG;#r*KDC->|-A;;Adw@7w`q`kVdZEbsq?c6EULw4vc-HZ`Zm?sJ-F!@T^(CiNTr+TXG2QLV`!J~J2gqkKD1xsq1LPi%VJR79}R4I{-pBy*D=iXC?i#?d5i31Z0jiTVnc~U;#rB~YOBhzgZ$GYGn^vRwU3i-va3g3SqR&sm)Lo5>jeRI-=jld)Cy8XuW_s>ax0VF@q(xe-t3+X9MO0R?me4#3JtlnNiFQIpK$9DJ=;rxxgeHR1^ANtXn_<r))<%+^MzK4tXTE<a0gbOZk0P)DUg~y&i<$aAn)||em>-+3FXd<FgO;O}^vwKVH<g&=-^kd>Ut^PK#1df08*m35tCJDY>+WT(zA^Ul{t$;}W^S50-5Z>fPmv1rK;9llgH{~SPGv8oUAbzBV0$LC~HA~=f#yK#|P&2HDkXvddD`vu~Dz2)kD*ERF=|OzQG?9#J?YZCO+YR&s;{-6|!NErc2Z6t0_@ld5_Lfp)OUAzIM(G)5n1vXA0WSkM14jeZgrQU_%~FTcQ9-5nVQ5%)u1iyg?cBngh>mE+^}enfc5S^wGKr`i4~3vdje7)+CqTGjTtStto~vunMhPyv<))5QskhZF`?{BZalD}A$2AoSci;8pXO)+YX6(BaDk6dzz}*aEx(_g}rJHdv*e3uQkig>BQt4CnNp4d5a$h7w;pie+RUcVpp6>+>(HUkd61YFRZXPxAFucNWJYjX-xeFG8Mteay_mRmju73Z)OGEhz6)90IzyPPXmfas%ELatQAYPk`&X;nVVH2^U^F!A<@4jo@y1kzA)SOOD#DA;vhhRQ7qx<NnPerQZl<LtGBii-tnp~re@eu+<=|%1mCO&<7EY25Nsv9hO#<WE*tn}<C6Nkf9%9Sg&8J_d6C%1d)e*HM|R;K-?`ZCO>>Si@xnoLC`yIOW}T@;$-i(>tTqvl>+FW~j4eY?6J^A}cjwaj{Pe<UZ|@4qg);~}~YV~Plb@feDTY@Z_#b2SX*sc5notJ`-$Ne~5j=~NuC>Jfg3E|MR|l$a5yD}`R8aI9>RB%OrKPG?W|5tXEFE~E`oKa^Trx~<B~Th#(Z`vZP1iKOAr-m)90ekx0TA70)yf&@qJ!>GKn#K;-k8P#pOCpnzim$$cnoD||qx0ieDjQ#<~N{S(;5_1Jb;za~iAS=V43Xmj)`nx}dAE#ZF`)&OyouXata<i?bj&+a5?e<9rAM|&xDtvqpiKJt!n~^nE7^DtzfJ_Bd58{9zkn;CO`I&Wem7u4JAD`lA{)p4$2)ci+(8Rnd5J>zuAkLFWB+_-#wm*@PK_WHn#+9QdnLee@i^)9T=ySW4C@e`(Eb%eo<7;JYL{8Fq`a}#lUgSu2#%&ToqI|bFvs_qdDJlb+wsln2f#%c7Km!d@Yye!iV3N9K-*mf2Wb$Z89kr71uPB!3D+-QGe}e57M-WK_c#%FaeD_Iy2qXbM1wC|)VOWN)R4QlnTI{tfo~uCuSX*cUmd93~EOgl7fDe`&e0!D8IxC&p<*IcYIkn(h@wiAx70Ye%wVJ{5tk6NorvMB15JNF&G|bjQ1gvE=+Y1^R7&C9MQV@9)1I(6zLk}%Hg*y#K1|}5=kTkLhK>|}I88h^tM5Bri#1WCU3M)i<qtGLntk5Wir6@9mNYaG*tPezC5FA611D-ZGG9fVT&K^IHC89o%_<cU3=?i(*{yNsouKi|HqC=C~I*YYTXE@7Q>vYDQ*4w7DhB<4wjKdgPooQU|ww!fYrn#)^HZEIjIon};HLPuRvzfj*XE$pZr*T))R$uMfF1wf8?#+19?A6<~H{&dKGtQaQId4{LT-IUdxQn~3+jNJs4c|{O@0}whaHloA+1zP*v-d5=8h4q^_-0!78xtLx5m>|I_sICbWSzCW8T$<o5w|F+&kpD!@Z-2+1H6DODlu017udb%%99GHcILAMD?|k@<cs~u-j!CN#=5ONqF0D-L_J0*(&V{Q4_K@iAp{mGaFD?T?lVLSA2<sq-Q&RW1^AY7HA)p-RV2c`^8Lw0$@eG6?-Y(k+}kv+>onO1rrd<fHmz-3z1pqWJB)$XdvD?tXAmQmq#4^;&Th8znGwN6N<0L0QsLi75{4X->}t-xN0UE!occ9A7&^MFu!;z&gQm)nnk?k66G8v>=pKv1DW=+Xae>jTmOn%Dy6WG@uuQwOt7HXwl&4*glZ4~=BrQSGNlH$io#_|((MpD5DTbiUM;e*Pi*nye<+v^-^z<kCyO+{`NxV47@&L~C>sNNEBn|Tz{)tHa|Ep=W>lSA?>$XbBxurUDeQB;!n90ywL5(GcVP1Mb5E+&`tWu?qKWPj-r!>3xCS8@y0Ko;*1_~0;p~Fs$lI3}GG=(Xx9pgOn&h@s*lX^Hl%W8DgC(aFNJxR%u^r@*Fm7}Y8_4~_3`8s?2)USf7yM7*_$VHzDx1XtF@*JEh<zXAU6e}#TQb~lfN6N8h%s1>~(~(M1ZL!C**42d-o}!%2IIio1=Eg*a#|VwA|HDMeV(d0w%|B3NnE2RS{|yl%HXNj*L`6|6gq31sUY?KRN40Bl_i|YsrqRW^e?CcAc0i8J0smI`q4)_u_<~3!dR^a(lygG1C_<~7Ed?NahibLbv2?7xf6;MI$NXA1IboonffhG}DhCAxLMm`bPDPSG!w*S@AM)P|2Qcy9sa}Wx=^B^2**)Eg+Z!^1Pz>X6#bT|3F;>ZUPS+LJ7dw?$=cn=mBr7cyj7bjVILYBM2F>I4@YI~3+A-YO4QefxF_D6?&U-?f#kd$8qJDk8PL;XUo-3%!@9C;MvkWmjR_5{0t|MtBrD9JWk%ba^%l&*Gzo??Hi@K*L-O5Gz6)g&cU$PWIPLo9X6B3D3(JF;~f9WU`#^k2jGu52a9CeZGMP=EuxJd#-kFeuaU{_{%x>q^><dg2+dnO!`qdn5A+(jz+WaVJGN^4uE-N8S3>*R#2rI%vlr?^M8#HSbmKcr%lzLt2<r$Qg{P#&Ue4Bt@5qM^_ACmyY<mr`g7QM#h29#80k{<7TX08c2$g{qL2Q;2zq@|B}N7#;Ztvrv-1ko+mEY(^0g`Bo{;VM>BxwW}{n#u{f6wL$1bg+ifH%UItsm()27C1KB`%W4_xoM(r#&kaUcQGyBCau|2O<qR+`%P{6FOz6Pc4Vx<}K!G&=<>`G+7?y14B}GuAnFd%G2C~6vm9nuxL9oU)TObdjO>uLGlwjEDI@Oz9+diO|Wf?75?7c9qPh#T&@?}MVH8!Ks;IvF<u*KZHSMwuK6n&&EZh(}0!$C@vARTnit1w74SK~JCLDE8rL=mG^(1&(4Y{rrwO0(<QKc7*==bO_bKj4W!0V|j1S|LI4%XckH_64ZKyOit;l3G?y-sM!w(xTed>j}wv;<|W|^!(&`33&qal(F(96i(%Tn_$O&F&e@-8<q!^PBKfpp0KPDB72u$my<YQSIXp1l(;?lN5K)`1%eo)6v|P!07&(n!}r1-^eYICsOreqkdM?*$RbOy^Zk?8obPkK&-wHJPjqZ-Iyz@$x{S7-@|1>#&Uh+oU}S6=8cxg5p2B2U^C**zkB*EH1rQLDNr9oK&?C}QXr4j;kx)pc$}})&n}LDB$R?n{1dM^!WDE@)CML5tn1FQ#$7Qr`!2yS{7@KB;3?Pi*)@5WI@Zkj-x-G*<fP{_&K4f5EXkfC<1Q@8`Z5NrgiUX#1cI8+^n3Pl*nMjcZ7MGLO7OfULh~R>iS0qsS3a;3_^j1!EwN5jwZk3}$J9KKelGUv;C-t(+Dmlg6Ex9hX<hl^q?ge8PAz3c>m#%nC&qxH4D7`2kzN{oIaW3{LJq9Z*2uVt<wp=p-4Oo<}53G{iuo5-l@1+7-8+acQjbM6|de^Qz(!P`4{>!6ah{6|R*IBEWU&?92wK~<<I=0nb8mA&Sq?UNT^_E-)R3#+$ZAk(`QsUrvIFyp-1ATIc7bSN`G<i%&9*;ULkqA^yNj;S3g(4N31W|?^(BoFqC}hdWAHQ1iQYHTHl*yAk*4*^JrcBCRZtFn~;)sM)6{70#ozD|`iIJ$~Ee^l+l+Ro7uUsnm7g|16{aRbGzqq(1|HWl#xN5HPb6^I*_~;nnfsqU7@Sq1Q%N+RDWz1s1=}zm6U7%go7n^Ks-A4uq4-ChHBQQ)r0Sldj1vJc{VXFqaEr7vjBhVrOA7Zeq)o=zaP8b2-989o*0Ui8?9BKe<I5Iv)d~7m2vg;4=@W5z%BLb7LQu=zwiCX;zwW!v8ltY3ip$a#Jp9+y;=cLt<oG6MT9Q5K)k?$K#np%QXdrC;zp`dWr6^ufiP85oTD&3#>#^r+I0!0<StQRB{BcbHK9fc?xL}j$=#t-n2m-~d{Pvj-y_5-x6Uj8H`q*FmrtJ1}HYU%z#oDlr4s>(q>{G-IUfA(0VF41#%q0;a`104J?IpD#vG_X{#tVo4~MZDZ{fTd+JZiaTj2rM?p7>Qcy8yKz&(E-&Oc=|?*vlMj7U6s+2)jLfd#i5)yA&UFSw}&oNhT0R1>PnW07#Jhd;LPXzKI=ned~UNIWoz}v>av0w8RreZE=xL{t6++~A*=wbwpOf=S*&?T+8LX1iz}IeLkgmDw6CC2lpq{e_)+C}@h+az{iBPX?~;}x5heun(a1a3T6{4lA-Q88HAaH54)!E5Tv{XPSUMGaN0MaJa0bh+qnz}}9%Mvg%V>-hQmt&<8Ir>=d|hi?8N-i;qC68ERJ(2kXEtQ{aTja6#GKCM3JIL+>l9a<eJACv(+fk1u#Mkvi=y-joWrOT7AwMJ1OOBi0D~|9BtS?el1PMd@lX|hRAft%$xr2@*eFR;G^Y?^MwtPD0T37n0t5i2qfKaqC}N?4Tu{Z`7&?$X?F_J2TP~}tUvlT=Vc<@#G>Z%EmOz@=pw@U^%{8lhDozc=hlQ0I|I^2J^6za1wRrJ{(ob1bzG&(wF#5>!%w8hacxPH;cjRUtg*@Ev(1bQ9irX?WY(ktaN4}7TXvC1%-dh$o*SnK!zD9DJ!Jf0=X$y>EM9A7a&?l$oIw2~=3Wx*Q2_r}{Ot1BAh_&j#e)KTVU5bz58Hm^-aLGF?YX^p%Jj4?gllAcG#@fEhLHIl76yZn$!UdWbcS}MJR2Cp<lO!w;Y$Lpl@_q9zCdLLepvzb24S)@oa&@IIGhvJZQLFh|93?^^lr)q@VS@RN0@<h2=AW%}K8Px{?j1R5uB~$!(<TdM=BY_}g;mfMm9R!gviw_f(CgCW#D`)$UGa}1!TXm>fOag`N(wF9DilowGfEs5xo(GZ0dXj+ARiM*;kfyPbw}o>L6x2HlD)Ob=|seQNtNrF0x?!IO<TzB0M-})u@dw;YbJ==FBVs^JPycf%J5XEGv?(HQ`r0J*~Ui2m-b}!jT8?DZna{m`y*wsInAWXlC8sE&f!^|<~er@V>?^3ZQrZ}Ill%_FK19CK0OtJpOdl;VYwbgt_h-akoK{Ha8}AvlNma6jg17BI?7DycojWL-eTFl0H*J_`C}&^pzxN6{Y`U#st#IhGm4kNukVyR(gheOIvFLm7`SK)J*flV*$Bkz7)W>WQYsrWJEq$c?qVOZ4MU;G9Zg90vb?bB3~JqHcVuUy!~LCD!#WbNxQpbbv08|~!uzQtbK%P8ivX!U@vfc@x_pN~h2#tK<dImyWQ=yoY=qAvIjxcom@Hv>@pkCsKhy-P!ytzA125G|ccLN~(LO<0aOa5JTZfkbR76v57Rcc0n(J?IJFBqdB#iHClBgWJkeSg0h3i5{KxRbe6-*hix#dspo<1XRXcv8GZIqfokZ4Q>YBH1wpNP9m@^Yj<B#9NV7{VFiRlFE-HUfA2QNZ{hp;Sw{xIn^O!t@jHV{N+Bc>&xyC1_<T&x;DBrg#)rC4rhcTaCWZ^=bv8mtU~F8EFQ@b6t1C>x}ZaEr!$8+PZOsh9ryUtOaS2JkLDeoZ_#DZxUMh{~TuD#s7zuUq55zNAu>)yWu`y`C_zgIdH52mIBNFfN<t%Y(w0(Uf}_ga<m$3tLHl^_({0I&KVAo3EdU|F@RX?MilIVvrL|6OIUOP`GXzphf;<|a}?6&6G%lE3$ujV5Y{qSnxoarMx@>gS}!-d;IS)cljkJrL-vVJ$EYN#;LO@IOs;&DPVy;uW|{L3G1EYjYEbxdt4c}_$B}fR&6|VlKQ9QWdPBTwqRGMlWN6U$-t}!>v}iW%d|XSXg+U%2TDw>m3h4R81vCw3&hM^8kAi-faBIG%B49>omOixDVK2kyI7P^W*=1kpiw%H$!zE4WsxFBe19aUaz<8;`+7&Iv_K$RlwMWFw6F-eatTJJ6W~C@i9S@uV>1Nb!e2_p9SO((^$uJJGT@E8sAsXw<U^d~Z9(Guyk<}p#eaCh@=9fCj)I-1yo>U+cvw*TyV1ft+qpF0$x(<{&;WMRY1OmdBK*&6p)=_a*o~y)Yn#Fj@8l6z&>H}qyQ3g`}M#8<R>NPi+tj+l|CouuY`@ID3^^U}&A9Q4>@gcw%dNW=6F#L-dRXJf+p%R2Eb|{MK=B7q-i5k-1qny+~PeW?haIa2LMR7lU`z)HcirT=9Ff==u5Q+eSq4Fk;GtFZ6#0=K$AQ}iFeu$b~(A1``<RaPCYN2&`i}p#9)_}2){#|o%p=bakdD>}46zzAyr;_^l_Ft<NUV-}KlpFZ68f=oyM^{F#y~8+J$*F16**{1NMBQfp3Z8v@i0+I7KA1+TeQK;AMA$K+ieC=!5}?t!+yQAPQjw165uu9xL!W>KcdN8GN~+Nejacx8{h4D+YKVx!r41=yx&W@V{R55*oHj-h+=W!7P8WoT8v1mU`A|~ZZ12E%5ir_IFT>TY6)cCWbG@L(1Xz<Pdu9%g6|ztb*`88K;g{yFEb=pkY0V3&kBeVaq2>DY?BKzNegE_1f)<+@0YccEXb{*9DBPJam_fK<?~}6Cp?o+{$exb@JtQRSfiJKTP6a_|*i?gB)pX!}gf?wQq?;tx`WTKWSJu!eaj}|lG7+F`&K;u{C*d$;gUXAb8V=ePcLM~Y1sg-``!ZqTZG#x}Uy-E4V6$?!L0uc=m$Yz2ynG4F+b;`5MGps!dTfLMb?8pMmEc;W&;_mxap*H?5+OA(c1E39O7Ej=5=0sV=>|qDUkW}$JXG>f)exP}x5K8~%*MF0fq}A=phL-rP4rh7{ILB1jfbSD`<(3lu)YAbf>`m##e8TjmdRc|dVurP*eyn02~+*+!!|xp$x4^kQUXwHqqM@V^P3wSOUV+Ei_7cOeW}#6wSMAi*&h8X&6?Lpzq}L%7;46>v}1j8cTcHz8Xw9G@y;nzcD{HBx|4dQ$KPWrl0wL7<|HZF!%{3<F@~-e+q8#lt=$PX(O4xw$9pNOO%R`!ac4EUlP+F4(llw{6AgX*rjxjdD6#r#B`mQ5KZUFp=X=LTHeVi5F-9pB%9GorDWM-w(-NU-Gx#|fdR_N7jCg@H4%f=%8kdwOD1<cFEV-Cb8>4CLas`nTfLMv2u^WabQj1r#kAF2_<S`p91~@Upt74!gfNV*KF90msX#+ci-(B$~2c!{#1T=-I1jOKx2OqV(b7`e&wkXbWf=0yhjYv{ZtvvTfQG_mldjOy&i;bu5fyK&<55gW6O-yFoE3?V4F-v=ESoGWU`qcy7CtTQw00dBRNfIR&;u9`yjc7t0ESiYk%0Vl@MKx-tP0wUAHe04Mz8AElB_WUox94^x{MvO1m{Oea0usE1=4Psdj+DjNtP9E*KGKBI(d`awiHegQ)ZL|MR>H6aDP%ZAcVlmP69L_?DfY{z7uJXxQok*JIBN?~w|HlL2YnIp&9;s4<91vpyL1vaBUg4!M2*~Wp*@}cExzn#lRw2K0^>4@@LsTL+NP&;MaiGTGLS8Tgy9e3kTM8Vs+I*hPtWfq95>qg`K*G<88}9ka({l34=D3Hr*q}#l*5-PKQIbJTtvat%8B5bNl$`}a=)6?@FZ_Q4?t|TLlD_qJYw%^s_ECUbY#huSSKha{~}FPE{Uxt5&~cjmP9K3-vYj#SJRsAvQTwPp(yD<Xsn6C>+L@>Iydi@noU#>BC&*=pxD@<PCIP-`4Jux-E=nW*oG>QCNeVE=iM?-t70=QEhpxQKfu{{d_7MqSW2QP)v#heR_2LXBdj8kgW~#b#li}C=(#Z+M&o&+%)_r!Pn;;VZ#q(cJj5&=4b*2x&zXOi$du)8@lSXeq~fdTI+oTRfIk-lTf8Gg+mB?}I*Bn^4;t;QdcWqd-*~l$=?npGq`HPM0CYR8Z@1sgl*$zlsaQ6S@fpe0*3>z$V=nykNvdkA#a0C_-r51eOwlij3@;fQ#S}cr&|!@f`==M%cc}y30K{ubOqpkc6Q~9HL+YuRK%wnvZg@0Ya*2o0kPPf0X!24&=&~Y@gJ4dek7yi<wDWdK_WS4>#P&p$<wKu*`U**OW<QM&+%tt}Z2*<lLcuE|T^G2+IWQiu_5$~H*xj;1NlBNUd0fSyl?cz+;V3=bBq^`6EJ+r_HA4#mO16c}GXIXj$Z|5MgbIY5jNk<dSzejV<+^f(&u(6rVC9ANE2Q$0QoA{By#3#}`xl3(9_J?{$>i$tHF7bWEb_Bfw*Jp@N5pc>oEQsp{IaEZse{g?eLYe68s&E2`??iVw1={Xt6|Q1-pnNAp>Ta5UvG|gD&A8{xm97kvV;JvA<7F=LdjOV<c^<e2{+x3phieX&=k4K5vx0<N^%mExpJA4DnUZS@D#PU8`i6waBVzY9x~z}Op;!k$_{bO#}J87#BOX?244(+5GKT$r3i?ehihU8MNq=)6>uRg?_@q!7VTE}5K3g(&xs43x2FTo-h~dK(;XB6%sCPBY>fLM&Ebxw`ct^xJVT5T(3Uf4YF4sC1_HXNOcA-jnpAObo05f`p1b|`S9z`ABZLk9tB^FDwq_trhs1P)I}Vw5la!8un6BtyO%)Bim|^Dtm&81lb~2^j4|tjAADdS4fLTveD^k!6QYj}XE``RSjENDY4=b3RS29V_zAQYDVa+Z%3A@Rfk@|!)$Y0F9+H8TPD}-kk_M$@Em8d~OU^L0rRIbIweT|wdW_}0$il%pbnj7ROLO@3{1FqP9=+$iln#MdiVEvYn2vVZK)nB^F89t%^oLsi<2r<~)&na!)<XVt(0ADMg3X5MKpt2ESe!g`e-SR*T30wl{C5JX0ZYyTKXdHBjrheI75YK#UMeQM#sccuDwEv-rr+Abf9YHP?FTohjB5*WF3Xlw?uK28ikf0nKNeX@-rhF~s!osGE_LYnQ9HdjLxaEm;5=r*>IA4!H%6ydLmlprz-FWCOLbx_`9Yr+~(tlmUPs2m!O7m%{hv8bc@ZPLO3<&1P=bz8$BiG1g133Pa808=!g;3{2AMEZNCs%MTKzABynti#ES{kra)BkzrWa6N8zssSzGx8K+4BYuLTb!a*GFtZtRocUKoW@t;wC5&82}prbV?E;Gdb<!T8sEep=o!U7tiH<XmHuW#T0J31mavDYwXb>9(S-Hhc7b6k_ftKt_ArGk^%3T-EBdk6B<e~I<!XIb0(J)<uIfpuoKH?m2dh;VH7oifrBl<8iYKX-tsNvSl<BAUw?tO@E|>`Zmgw%oIGh%-&EWVTeNkheNB_O!nWw8GQ@{)yD@9F8ybztVC>isW?Xy790yI1Y0GWpKH8CK(Zh9!aKc6nCG+WK$_XRWB<XNA3GK|jq?^nblU2+)votYF&>m6<Aw9l5a)4EZ)-pB9*wm!hURDevE1rB6IL*RQ{QSb4Mjr|3O=qDm?e2PFnDDvKVV19Qww>qI(ZSM5Y29=UWcv`{$AOFRo(^(^YnISI#S5n?=5D!x*M@vRH)MBIZF>hn%Dw9P4MFo`jjm#zkM}|mypzbfj_+p&26x~a0sG9$B%>_N6vQY!oPMj#Vg9v;J8o_PAe|)})*8*bF$wbm><Yo1iIILlGrnE$t0zH)Y>V?08Abj>qeh{9h$9R?8dOe%MwT`^&BNKNt!1dk4pL-f{?>WW|49-DM(~II{4Sh+xr@RGm`U0WAGC=7|<ay2V7lBqoAOMB}z<s&@^%OSL6ErshvtTQPR`<c-$MRn!Dwupweu*Y1xf;64KSovTWH6&&?VBK)1W=Ine00k(G$^z{VcbrS>ix%l=8br=<)Y}Dlnb3$lVtrH!w*O2GCC>}4H;OGO|$+O$L_Gl;IkmZAF31LZ6O{S;L-6Zx}-{(NWS5sSQ{}L{Es^wj7OOsRdoU@8Jv8p_gAMFo_X0>(X+^|#jGyhV`bwZ=d!Vy-fnnT5aI9rj~EO#-CjE5KkrTL9XI1f&yaiHH_^Sl^u`sXg^vO*GDuBWw@pKq-GPf-&{(HcovAGiMRmH&k)pBBqi46?o?eSjZ7qw-AYLO=8UGqnA|*^vUj|zX6%TqpD)&zxkmM<WQ}lQ(Bf59hI{Xq2VUORV9MMCz4_4s&sKJAm59-0IEFt)?Q}1n-{vPEYpM^!}S49X0#5SwCBD!K=f!M1=Cx=G+8#K57#B=}`!OCUK0Xv66nJdh1IjLycc`q)@l&)I+9a-6eg_u>s6f|Fjys11dViZwnPo<{wF(tt%h44RN<vCzog-ly+2`dv*#p$e-0>eW-p#bli>+4W8Z9Ra2+EE?X2h_9x2p#uQgSl~gWF_!?bUkjF-n>GVf`Q`O@yCH0j$WDX2PRrgq`xbrFiVjZLi^Mc@tSiSnLW<^$E(43d38y*Q>KY^*@Gl&XV2fZ^z?bzu6@78PgZq}X3bne04(T|d1yIpk0>-;sW`#$c95_ARzl73%6`oP?d+IUPI(;6H+YF#{Owg?xEN6S)Uf&W&G?DlJ;Wdlhm#^q8d?dwm`=P*@~z`0p^E3)QH1D`l7p_PugD}yC;AbH5;n!(nOX*k!qx+EBgsa#gpr^wl6PE{`!vH*#*sD_=E`iRMlYC#&OxvXBGA)OW43EiK%DUvusE&WYAn~mV_U8jAbiYS86<BoEb_7P>bvMbH-+#lp)(h|m<4<4h24iKD?_t-vT5L&%}uyPKdH&o?g&T61@Ud0!17srkrCYS3@KD7O$qC)yxg1Pzs6=RGnH^V?L8m8m_@z;9)YaEydbI4ouYmNv%nc<*S6x^8gkeH|6vmYG`W)LR7b<DqC|GUy&Nv&>nZp6r%Qy8{9UytC0Ht~O?hJ1ip4LL99XGkkt!vgYy0+|i7!eqZ4eQ1HQ0>c7kACB@XW%~Ic)f-)w_#snKW^!NZi((5KRt~>tqlebz>ak+f2VsH}}-+Zk!$U<(dA3r8*RyjR@E4!c63ivW{y^V<9>f>w*f!z>p5dam@K@2U$i{Jvx_Wn(_hl5uaG}<8&dFM!Wdi`}=Rlu)VG43|eJOcjX}^TB5k@Ivon)9hSogW*JyE2?#5s7!(7458EUYp_x<|xX8f{v4EiJfC_hoEA5xH)at=p1Bs@hY=PJ6J@X6K&M!>NqPSg<v>k|9bxOuUp|rT$Y<Q-<)cN~MlPb=3a0F=*XfmtxPz&x0U|!xfA6auqOB};wx9Aq3e8A(Kw&n}JGDdrmEVo(Xqd=2_<1&1ykl}R3^G<cihg*RO_cE!xBy@efY8*f}0W*rw%XN__``dfiK+|DJzd#uOP^kr8Y-rR^I_SC1lCm;C^p*R1#N<K^V+UULCU`X})Adisu+fj5+Qknz*GMp-7!{x@%z9_pM6q&VY|j4cA1{+8o_~%_^mgU0a~AggFli-N*7tr8BA^ctn}IL(0RuHGbRliHz1;IHSkFpW@bQaooXrvJs3I7c(>@weYSVS|<!zz5bVgS<QWvDSC6Pkb09T&C+ZdMxh%+N38_+--S^tzbBlS~f4a>qaH;M0A?-3x*z#8i?*Y;{#wg`ZlTw<0&sbygv_dAKJ0HJEIIq83msv{XS60c)nGLE%3f%mZD+f7nU4LyJ1A%&_%Wcpfm#V#a;Fvq6H7Xwf;YNh!)&x8<z?P-%U+9>j&{nB<J*EUxwGeWMiAXWuwO%XI$D%6X~F!<YyIyCbv9Rkhoj{F%PfEN#8s)W#)7>o53_Qj)=VM#l`z`eko>`7?yGzRmGk#Xu%BiR;!HOPh@YX(odBG#O3h)E&E)0=nOtS}Qk;*HkaFG%Wxwg72pYaOk5>CFP0sknN35V;Q{FzkDOOIR)G5Xy;{r-A=q9G)~4C(N1<Cc+F2&XE4gNbIlP#n<J>%N3I))?#9=<ge4=){s+1wQ_Y<XVH8qsYI1KnQvpujkOE1z%*S~rK3sO{ZqS*)2k@ac#85Wg0`tH?x-Go0a<F*!xueYcK*L=|30X)<5C>qql_M);-&4>JO*}4k{Vm`>a}}2`rbi1#DRbx40VF^$AzyADb{#-0tQ!|iRh;opdBp8$ZdL1N_@XfQyj$j&m!+g1fNk?gsqg5-Z>s^js3EHZMGM3%0y<#J((YS6&3K1Ta(&rL^xi(y4S@Z@Ei1zaXssDs?$9o9pLr0>Z)a|Qn13t+Xa*uM$?PNszl^G7mXSWa?1p^3o!!p+7eCV;i?JcFLL37V7i{YIJ#Fag}#T<H!&emk}&;fYL9$hsWjQwQSdwqy!IVZeIA`YqD6(+E+3k5D@~Jo0ZH=tND#7E^0Ih(a1})!_}u7@Zo@kKCM>L#$1L~^*SKL=!1h_d<iYG}t=GXQB9(3iX!*7CS9Fx_+0t1#ScjRMd4(`78-PbgJ>`g9RRVlO*o2c=3y#I={LYcJTsF0kPC$%NIPWb=Q?QswhNDs(3K%(RC~in7F<gJ5lxPnu-~u1^{S(s(|D)BrsmPiwLx(TszB$%48<y`jyepz00Ea~Q!WPj5eFX{9YMl6kRt~2Th+~DoEFf-?A+zFNau%_^P8+}07Ay<a($}Zux1LHv;R5-1r4g6PIsXSgv^%PW2lTn+`SX)(NClU8{M<$}fhtP45Ibg>4~|Xwxn)X*2VfbRgz;Y}FQG2@zXGelvsFpYap<9$2_8!zA+Tm1eI}(>qVo~xEd*Q}>Il=A;Q089f#RaexGNQrKC?8%;CzQ~ZqIXg;T3%Pv97FPaQkQ2>zSay*%Q}0Lv=AK>C$GW<%l7*BG!mX0LfgL9m{4FNU;N6K@|@`U#X;#O2!pFM6;OXYQt;x1|AX!D&bX--@hNw=4!PfFW<J3|LMy&xkN5uL+>o|nF!F{qnT|_A-~$c{49tG_77)y91<!G1zuxS({=Jb=@^1|vjL3*_H{I^TsaE;J$WZhtP)$<Pz#OXb<aoehpu?^v*;zPl^lWp@M)&%3eNFJ&)>`QaKJj#rcHG1-Y(fT8Y8aI^5BeM<LG$w;j3VnRID)cfZ_i)TZe0OfU!8(t9ECzli3xQcX#b;0z`tYA1~7pV%OvP1B@_rL>rcU9gyHUfiEAFXo&-DU5;a!YvZEYH24R6$!~=4zAsVP>kd!~11~Zi7+n5Z-9VU3xJexi$V3NX^Y~3*i|H5yW4#M}7@3nf56I3J(Rav@0`QNgeC8ZRGLIAji5D^;iilsCzV=)t-Qyo<PEL9bo2VmaNKI2!oXS*?M+~X3J*#))E8C`E%&b;yi>Nf|js_u9cDnqRtWO7j!#JNXz{p2Gy6gmOP*CWMlgElObMogWBQ^F2qST2r&vnrpM~}T%9yn7V@hd4glQlu<BlmxObyFN9WcPlS!0@GpFB3;v6ZU*(^57wM?0du?YW}#C_YM?e;w|Fo$9K4+R{ofdlP$iOA1e?iGgLByhAf_hQD#U}MwQFaQ)WM4<i6r&wf)?BxW6=sn_33@X)UoNNX?48Zj7r}*3Lf&A6%Psi#sQH1+;lj36mX-B~Fi0iqLJ%)khUsD8Ly2<v99)JBZWMHj@LfNit}(+BR1mRGF$t9e`axNyqc@&c`YDlw(Si9NP)fk%$mxu3e0YF7*L1vd|$(_jcL&<p^V^`fLz$Pa8#V(m!4=(+(Lyr0T(W45oB$`AqCDmmz2rI$8GFHZr2$7@`3QUfajQ<wT0kq}JZOWKy(O33-PFanHW@-*8e0BYm?|K=oBpK6C|01Sm*UF%tf8jQYe6b~8MkY#?gQ*baSHX<gI<cbVeA*Mrz;MVVo@HD-hoA+&8$;sRx|aZLQTlQ7^5iaH?j(LwzL^QCCnXV2lQ2Bsf~e_snUd?^UEbzBhSZJC)iG$61nP6DNgt}7YaZhl}BzU&)C=*yPKYTJ}0G~^*E<A48x2e#zBhR-&nyz?i3j&K`nsb(l4*`mIYA4R<yGs+B!3I$wBucrsF57$bhPa-mgae^=?+FI5Jl2pM=R_sO|MzRYch31pdiKb9#%}IIQ_M^m?vtv1<P2qM13%;3S!xW$E<v$2gApyfqX;0-rOH!h;?7O4Xhe~ANzy8UfJhT?dqLhTtcMx;vvB?#CW+I7w$_T*AE)I^+;PiTj0-C;|0W2>A^DT$MTab$Sk~|hw@%t^AX8&*1?5{beyofOB1sio^(7CEFlzetZ|C7Zo<J5HtnK5i~{leHT;NI~ZSWlV~jj1T1sF<&yLn)E`UFC+<d<KNIBR1rA3}f=3oxSp>CV?4yeidigP=Wn>W1LY`A1(5xaf^)@>Q?|>4}wKDN#V`xZ%)<0Ms;4K8l4KC(UAzCgJs^?%AiH5st&FeLv|FefQ<$t!sFnQRnU6DZx7v{49N9!g3<qL>}$vvDEbjxt9ZUjn<dFgGz}(FcW?_4Ypycmfw3n<<X^DJF6_^f^RRrf!BlEt#UJi7(<vl&1S5V-c_%VUVHb#n7u3<1b!qCL!pF#tG1m1v)H_%Lw>kL?6JGcu6kRr?4!B&V#Wu))O#A}w<T`D+ok-?w3=mh91T$gj1vOQ@DiJy(fnksFhv)--W$&0Z9sS4+M-to>_wsV#1Mg!g>i^3rL@gq&6Up2~5l*8xUm!<3;y)IVtZhD<|Gyo%nUlyzFA-&^{Kz0Sj5$iAq35-lHw=LbI0>Mw^9T3&2$4N>8?LBAQS@t@2`scVvAEBDywu)B9*_>*&u^g2FGRRwIAQHQ^k;gBtGG{FFFV>6co3eL=zMefIT}oEigDqPw2Dxc_~4`BUn6+&eue?aKB%^#nWg>~bz|t^2tx~xu@VHZdj?l$XKkSO)hJIyP`POV#F)((W4WGbU8o;!w31$NxoVx0ZUBTD+~JNy*LF2s!qQ&SmvE56<cXDBiK=5)0IYS&k-XJL06<D;13>q3;Q2(g>~0GD0T37u6Zn%^+vueOj42ZKtIRKO3(jB>BzP8>T1#y~xnAwamkO1(U0`Z_qk2I_2r9TPns}NzqJ~SOH*q6nR=djse>yWP{n^LmQ^WVq0SoV7woPS{-wKD(&<d;cCt#q3C%(LaI2mF+ID0T;R97amz;Pb$Ao7BKP?lCqX2O8KJhci+<6Mz6ksy%R1~WVFg+5Fsf(;exf})-oTe3^_y!;1n4_Ww$yQE}W_7oh-KT1kB7EAm6!F$BF(IKU^Z$tJ$wfjE)N4j6|w6l$p<U!S({Bm)rV;u&Bm=x5^;VPL{OVko!{PI;pt_>V-?k2^e73JE+3GFq2aLp9Vkm!%{TfN+D0c^ttPNPLOUU)}GF|`ZdaoZBt1>Hb^?IHdNkj?o&{Ade2Y;*Q}`6)vAq)i|V2`ud_0wI+k`?xIHIU9M{gpVUUSV?0UMq4-*1@N=XGx;9@4<dHtN5VG2PsqKcYT$&#00k5dKgZ{#KbH3zZM$<EY7f-daO2r9D8X0<U1ewERa0DHu__m37|BzuAlw>}AQ6nb-VC7zVV|Nz;>qrjan)3AV#}Iace|Iszbr<9V&9aNK0aX9^O?AYaP}c^(%S=wYMm3FyyK!16A3v*gR5l14U?C(^e2t4p|nP!uzk$(AFyMq4y#K#_w1o%Fck9rGbtu>!>D$uXo#PPe_BA9YE%-Dq=2ni8GwMou6O+SVCGK%Y_eF0UbS3t9@f}~tCJ85iERNAMi<%w)!8IbQrgM^<q@VpUK(&<427deg$kigLOkpvkId_Z3<#<b94Pg1t~}%X{PEs9WM$COGgmyeGnxtdgT2}h5Ck0Fxya39k`_ku=4Xc4fGUXX#(CYLR}#<nKhUx`i>1|QR>vR+5!k<aX|A48tdRDYUvM1Hvofz#00bdpe2PFf9j%#OXs@$BrdPvmxCdS-%esf=|EOMVIg?3VDDn>M7yh`r`h>^rG2;g8Z4F<210h&5O>vXXX2+bJ0vJcP=m_esJRtdpf!K)%nD@{0PV<PhAyr(?Hx8h-p`L4~t+qmCeQ=Exm(;U1ogyK@ldal<44(3NfCqLiedAwWCL6IgX${3l2{QjpKNki;<q!d<1~vj<ky1~O740rq!njRTH_jDaf{Zv8x>#yBO`8x<lz~{=d9$0hBu}pN_!>O}dVQkXcPw#U(-NF~4RLHNL|Z6lT=n(hel7_{T>r)ipqq|M)^3y<aIF!9!~1C1X9li??~0ZuwRzc>^G-3w8Nd}5n1hfxRXz0NEw>j0eQ#fC3xk5CNCFPP48!8wXc|V=jwhuFIbKQaNPl@!Jajf(%r;L>65>A&k8Yoa5<)Bkro$lQ_u`Znk6!q;4#)uejh$0e!BbLC4^yA((hf7FAkH~=Rd4SB$Da<B*3-{QvCDz}yOIis?<Z9fjmHv0O4v&hv!j^3gP4_0+*ECI3=t_3oG+BtHh7h{jZu&PWuJORS)R@FDT_gvotun!ROL_s?|mXm{8XSI_WfH`MVj^j<^f2IChO*>Ub&I98+VRV+ER!O>z7q%+!kzbRO?%h@(>C=ckA8|1K4=I{>Sp7U-wY(!;#5hEcl+w5+$Fj`h%^`+5RqI&B5b0j>7SR3aPJ`(|ql@`x>~5iq6)7-MQGfY}oE;Ut~qC1Iy`JB(2-?aLD;vLJY-Y5$7CkRV5;fwjmCM>i-<y9Oy^xfQ%LS+?mCZ*^bD0f+l62bEeTQFTqq)UwNpUCVie8{{Py{_l(%taj&N{+}=V@q<n_b6M#3*w!Vvvm5K4P`LAsR4n!r}cuU5H9@VuyQeqa2Ae^j={W#Zd<WzyPFnd~2noof_XmN5i2Xt=5tMc>I2&piTc<fR=w2!j-y89!6$$?1m_-&Wm%Ii+OJ)-=eRHOqmY-;L_q>$mBpa|#ou?<74{L0v-ZE`lKs^H(3!Y;~m_f$B4F&mEOJ8GEDwI8d*K52L;Y@-HF5FjT~q90l$3UUsCXnF2gqpVo`n7iiB0=NbGtHM3=Q$xv$AX6a>$AY$XO9U+0>-cSM)>lvj@w>>F<*TX|B46-fd^L5<^3oKQzLQud(cDx<@5JnkUqm1p8=T~Mt*UmH?6s!;9peo#J0uM+ImK5{>%6G)GWF&Z2++WumDIX);akJo3s96`ZGVP0!~`$E@EAzBnSf|Yfi1g-8VOofLL+y1SJWoD^)NpbzpIoE7jq{>AYd&CH}2JB?d?-{4(J(yBC_7AbRa_+g;mfayyctoziP6-NUPZ(HNo-!9+Qb6_@`4EPCWmxDa$B&R3u`tnn1Dl#-BQ!Ks;P|5fYNn%Z^0HY|;z>Gak*b2LwZlO=x~D3Y6O=gW$Jg`J}<dSjnQIt8L^<0YJISEML7z>9iYckm>WlWiEY$d%G6Dr4$e~@NnNt*W|-_wNiE$?r_nT9tz;K-^a)636t!!Da4})2La%EXkx5nh4!wHl9zI9r{^nTHCqnGQMw!<EP*!}AHu8lLJY+g-t6+gPY~dfBT1`(f(eh48!MVGV2^|q$Oxs`jrcW2`NnpJ{>2!&4i$wO6l+l?I(d7b1#05O9D*g4^6tnVH|JJsj*>L!QSy#~F0xEla}_mO{PvxHfqty3a5gmiH`@t5YTie)WshO+=)#8VMlA+n9-uIL>dc!=+QMh1(I(G~<gN{EE^f&aH4(OTb1h*fG&X_Lgd`NQ0$*@U%L<XUw*1!=OQ{c*mjIjS4@ecP##zy`F7DJje0YZBO0o;JSW0s)_H-}mN@1jMp<&#eZuKp~UVU(Z_IpR>j#<xWsOY*YB*%Yna`iQCaG1<cX%DtGkuhVFGa^20g7c_1(p!6u8-~7phFwm;G70vwLbYlqdK!U`^^U}?T7(TEVjn>|c=1ZocrH34yvzl4^M)cmm8LAt`@T*Y+{?(#L2X-0C?^6mX-7c{L%}^kc-?iIcKTopKEycZuORnRG_m<`ThBh|rCf;|3$25i?7H+T*@m?=!T1U(?$8xCXqbMFon*+A?$w?ue4guQpUxEmz>v!RX7XHNXx~XzN%_=8I4<4jHfa>ozePJw?AN4%QUsZnh+YfelW%wXa!up>4)NaL&u){X$6XRb^$Og~nw#b^jXclQf(f<xQoEw4UV6lAIn`a#u#04R1BV}i2*^sVweU9tSyygTA?6ON!)FlVSpSsFOjNBtIF`GAvxlKAJm21FFjhpOajfBGFxcSnzcJwlSi{#!%1>>e^SKX!is8(C%8h5`76R7Qt_{gD{)mg$I_(NoTA%;T>_W=~=&CuY^Wsen;ggD@q(igpMbWQ$CA&0Zj}aVW+amC+r%(2PC}Lf{7NwK4U|5u$WN2J79c7AjLS@lnRD#KnuG$h2sc?S7Xz1G+y0x;pH(x(VkjtnMcGLCyd<(VCAh}_R-)DNu>N`0Wt7vq8_;ZsOT_DB{k?F6wF+lk`OIIE~R9ZsKmFwC;f#9<UW3o_&yfkZ_3%KhO=&Z{eCiosaJ_Fi`9x|M4;mXVL+>@q27!z2F@`8w6@x>A8pqTCV`>pa4JXr?lz)uzCQV=@_NIcT{6Vy@bZ+%!ZKjSHTqm7Obyc+P_eum=5X}qhyRD7UxTGnJadtN1wXH9cpn7BE4)?TLe?0c&NXKoXaD{p970LxUrfDtMMJ>-%|1*Bb;g{lP9^<{4>KLxW%p9uwwE^+(?o>2yKc2o<wlpCqtfrzZcH8^82PP$ck3+8%(nr}*P5MmKCLsXI?BEi~2Yj)iTIuNuq-_{hyIL%BM>P#VN^t$Qc#%C-VP~=APH%Yu2pV5{!V2RUn5mK&{1rb;BkKOI=3Edv0C{ZFTpS3LIpQDSwugmYp@p5==S(?Q8K27m^&uZ8xNh#O|_#=*Op67M^XJJ{l#zq^R6)U57{NCQ^K1dBHy20uYPm~9BEF8(!>;CFP&svrEcISl0QBzB$(RS^QPM%NYZp%%7u7|u9(2=HV4@rwuP<IylPedW1{~+d#aehhw1Pluh%y+UdRZy%>Sni)VG{GG~A>i1x0I0?J+=0&^cejGoGTX$|u{BmX4tFKBi0P7)y6*xIe-_nOpnNF)LJVliRHJUvHUwC}dI3io#)3466GZ6Qq+5<<p#azSQ1zi<gp`oAwn(mpEttZ~@BqTGEF9>bV#B3Iv3kE*VV|`lRJ*18Ms&ztZ7OmAD7Jv;Y?94IsN{&SkrgEbGx6z(K^XW)0#i8B$~!O#bkWBogw)E55|(4hN!M!~XVSTA0#G9rW@#1Df9c<D>cXq4yd<GKddzTCW7xLnI^v1Hp+3esPl_I(i&H*B6mFCF8x%(qj9egsUWw9A4nL%M{{`5dWrItEj@o1ozJqS|KQ@W5Ao%ua!*eFL3TfynEybcDaT)VB7!A@Sd-KtDM`5q#8Y~fbJB6y+6sb9HN?$B0B+s169Z+a)z+6|*QYIplvjM6Wxte;{XMG0p^7&GS1lTc$wKdq3=k5I!rs&Hyh8gE{Fr`ytFsK*yOvxw_ATqBL*Xc-;-nxB;Vnat&8C=L<ArUmTI!#|{*feb(8gVoqPbNz>mnYLdUWvxy<+upYzI?^T<v@SycF!K&A&b=knJMQuReWAS{Xe%%v0=!|=WQ#+n9CT=Z!<qy&Fa>AaJ-cr&v6)go+TqOZhFKpJ`zRj-KPgT0l;90i-iGc*xFR9P@)<dB=nYo0cmC4SKgh!S}AqfO=Pur5#ZeO9E8l5LH)x>O3sp%BL4#k!<g7huE)Bh8k75fCkqd+rYO$L5yBi%xLyjkmf)$o#!!#4LXoZ7-~x=-T}MHw9)#(d^-alKugmC~+FUtwwcJOUy}4GcD<b4Fz&<VxvMk{3O}&&JLlQl}O3=iQc>7S`BYT9GM-a1Ift*Q<|G(IS*<{O*`ea)qttQ(%KH=y<J>Gc$yLG{3KOMe!v|~jV048!TB{19xt$eTWZ4WDl-dqVEVi;u7e_*nyPf>(yCK49`$Q;eR;R@tL633;2V4IQiX(m<$*K4<q@x`X9T&}Qwko;@EM>p$cuC8&LNB$RxlNy<|Dx@GCG_1##i{*}4Pk0dGqR;5ueM#o2(hS74#D>{o>G-(CuzMU{4g#2vg65OmvZH6MKQx_Ap--k3SCB}E1r9?f7`5dvu*M4ZW)F3RGIS{8>Wk)Q<01-wguxE>hVcTIK?la;3gpZf!s!_NCYNsJYo@JUztVtis{Q_xu-dV&YVgS68*tzA#`;DELT;*5ldRTlQnG9Yk_E2JBT<EG;5rOg?5l6Ua}D9X{2YRk&4+{?Dw|pnblQ=q{L!)qxNvUttwPj&5@#CYAbn*+#u^t`Uc??5AT-h$<RibOWEJlqSnr(JMskO`lemuLl>eg&gD_WGlj1FBZy;CiybTbQ^v1Yvj600q*{78^cnGwl>L8KV-J@qqbBpOJo4edtnjN}8NOgDaloYa;k`bMcK9c5t>oBQ|IgQ>`@xi!WW>HVy&5m1bN%XDUwD+K!Dqx>t-DhojE6wk}&)%Z`_N8eGl~|!-jbmge(tYw<q9|M#$+OqK0w~-74)osA6yg7)({!wL|B4Hk4dqpPuzV0VO-RqoR79m~sm!sko_+r&xAl$Pz}P}1+i*p!EP;)pygZm`#IuWJ)TO5u{V*bM7vW!+J)qshuH!&N%6;#3yrtpBefX1DI&Bk?_6njEe*V=Ma7fuQoF1o78Hr1+Gxl(3bIMrUd{ZiBG)QY|zzay`g29qh3<NTeSWhnC>BP?h0`DcGl!7NHI&WB@4gw&MqC7xiPXGbpRx8I6w-Mx=N{fBw`?j6uGou{+G_5b74r)v;Sr`!j_i$bFi~!qDpjiuAylhI#;zG$t-r%aa3Ify|XRN4=J~jE);%)V=l|zgPtNVaiaihW^!@i4g?$Kde{GmF4{4}2G!;U(7TwkhrR(&wAMHcCgv|vUI>Q9iba&;CHa4`NtwEPX%9%{#603qAFO@8c7+NOjdG9KoW1)PR>N6KtFMvejGFY)2CZcMEB2yp(nk9>5=diB<rF5v(i1=n12PV`*Xj+hdh6-QM|n=%Vb$k#g2taS}c<G9PbbYMzKeF?I=T&Qe-uop^DM`M@r?}|hSy<-$@K1C{F8tt`8cK#YR#OJXAtN&U_eadZPgjYp#lE&BjTCW!58!MvG=){Pg*W08CJIG2Gb#hC3kF8MbkQkY?Q%7yzM%B{^*SRW7DAS5)t*;!K#@#UD0#XR<%{Z86o$0`XG6tjfu!1=cb71jc9k^~c#;hZK`Jl(li#mA{xvLO+zq=DS2kODug41X4^psLmC8AMfm^^P^7kw%UfU2)NVsnH~Q<}>AX1Z@um8c@(f^HVkmKDPUom?M&KPv_m^>w1u1jWaC+%C(>AvC^>PBJ4`_H%e-$m@W`jJloO(kLlu_lMd{cjdZ6c^3lo=`HJR2d&x>x=GxeYFT``Ev<NT$MXGIP)>Hq0CD<3_sMS5OFsX^#^*2siUOw>{UIe+n6WP#^t2X^HR#f8j5B3Tz+iBrGzOE=Xty#)|D#X~2Eja>sr?&ZWb*1Ipc|sG9CUU?C8c{DLxhQ<%rOZ%O)s6?f0b$M)(?qN&HcoDcBWdKb{fQr-3~Zp@cvaZRPOfmh2lk7GhKTpp=?WR{CBK0nR5wLbwn+iY(rz^mYNNEY3I&MZQ?e8@~?X`EO+LkH9%djoXnOw*lDZcs&s;l@r42YlF|lmoQN`C!NdzN-dp*R%M}faoA$<Fs$-aNcER2zO4Dq?RRrR?o3*r)H_DZ79B^<joXfz8CD!a3ycCfA1)EE@dt(z!B~4cH)W#t#l4Gw$+}g+U3g8~#&7fP*`m?+%BU5(G2i2+y+Tr3OS(mM*M;8s@enfr>a1m}C$J_w{y^yAe+Vuvxb3KX<K#E3*2wVUL|KA5g$5_9!VIPz;X;PMt_5*o!qsa7E!vxyw=crNbt=8^@pZ;+xyOxvT4N?BKIHQG$lM9Nezsv|`_CXM4C<P2mMfo|3szTHH!eB>aalvq;spX3TsGY%!?IRBRT9;o0fnQK}R_jjROGZZqII<YGULRU9BLWpq`(Z$uVOsePFZ%(BA^wJ=TVvLD0UWjAkh0W2=}vJiYPHBIO%sngG$l#6EpdVEf{{Rc_@8GU4o^nR3P+|UB|>2@X?4(3g|#5e8%!|HmZTdL$(j&0CSE|%|Du2^J$4o@%bn~gL?z}$^bZUfs{m-CI9d$7%n_FDCODJQE<wkVrzh}WR0@})``OfwMg6c9U69J5SG2bt_e3XU!;EbwXMSXeC_S6jFfanO#%=7b9M!FUyQ>8y#43o4>L*-~ZpPRq5k2=~&4ww1_2<{HA^`%%L5^Li!;Bv)<e#EE-S8>ks#VfjK=>7(kA%%DK`lt(#)?=3Kyd?(pmeYl`s8Me41fIAJ0XY}m$fp{fN;2hs*43zL!9~F4K#<3a{~JbsM_gh1yZjYP}Me(ekh_1Qp<hH32FjNY9Z|0M5YSD4Id>s$oyh&ikO6Q8)0kur$Sae$e{;dD~m98oKmj!Z#<FJBFnS&DQSUAxFVe)I@%->W<SJ`9OQa+l=-_#Q)=uYAq;@QvTGRLY#lO{z(Ac~jg@-va<2b~@<*}}55AS$!I=S^=loy{(fLQD*lw}uinZ*6AXf~N=V3lc?3O@#W+H!rD`(HwB01)tVvXwTJ-}4Z3z?>s;uz#6YOw+eFwM(h%~8_>#+f!w9HZ%Ko;)nd1!cz57-i)K8y_7srrcN`lPH#=z5NNY;SYL81}UJ%zv$aQY;jeP;a_?Nomp(uJRObqi4$!v$zcp{<v0(Ds|%mr&+@A70}1K<!c#FbkX$;@TX7SMaz0wj&cIkaOS)_&Cwf@ne|;u9<YhX(&*SOCW@@&=lIwLLn`HkDH4C%jYP=vNs>%;fRFN1>@r@Q%jO0Wl1UsOY^;O8CDMATcH`GS#P|i*4Ka+EryO%$SM8pt;{T{%#yh}E~FqTEXLxI5Jz0L~X!y8!QCumOgW9%7ZLdGi*u_-K0-=GNeF?qZ=OZO0770G@6mOtqL0bBtDg=MxcPqNqs9Q%&wG1?6c6+@GNUU&6mZbmEzxL|pap?0o%J84DRE9%X$dmk%x48m#c^0xdu#JM>X!`Ezgl9Xu)9)4R?`!v9oyo{6IWp?1P&b!2P7B`S@)ELNfT^3DcfyAOHu5`#wKtx1o?nfjEsZ?|q@D)|V98YnA%@05fhEX~buItB>{Guc&LBy1w;&CWlPmPv@;9{FqhYsH#w->Ouz!bpC)nTtgu2p8k<shTsvmKxec^w0sN_!uU9vbfwt4xvLY%0cFV6;ZyQvFlW=`2h&J?11X(%h*dZKN)~8OyrQ%O0zO!uQ-N<5fR~GAj;yOFiT(eiS|9JdSVEGSn4x_m#2EF^JOhoXAcA80$*_la-$ym(bIxS&kP=;&xiN+-sb&j?IR*#w(4rcJigKj+c=rY6P>%gv&v>6fQJQ1};H!y_?hYZ@Y3hP!Dv939uqbOA_$D^2+VnH?EP+W?>OX6sD8IY+gl@<oTC=>_%K3-mJCfHzCOQm?jBq!`y2SJ|x?~(70uy#q*`?tnxg)qQwT|3Ia?`0#64=Ahph=^XHp&Rh0^rFm-hMYwdx;6+8BQ-#UX72g8^$Jk#tk64%a%@3U7(@1?*dg>)PS3wwUWiEtv*zz2W7+Nft13QCjJjNA>J`<OKtHMVy`n7QIB@^b9Cmg&ZXvs{1drvyzK8#8@qoZ#Tq2jn)Q=y}L=&}m9VmSr!?nyi;r3_hJF=fP1^*a`Lp%>)#RQ*DHA)Kh_)?ARO3kq&ooiXUrijR1+;jQU?Qgp=M+o0_oOg9}$48Iwo6qzi~$z?iQyK&ts;$pC=wvLBPMwOFE(^#21K?0RBBfmUD{oh}sD!}natB;j*pT?|aY95juUqa@PaLYNh2=1~Q2oc1KN!Cp)_#04);R7gf|a7vxHCU7F<W@_bH1}<lsff)&2!)HOZqfih|JRehXCr|Dqd_aW>#4l=vMhNwuRvIN8eJ8CUSxG2bl=|J*iYXA<$PW%1a&X_D4@wlO6Xi6cSZl-TTQ&L0*m9m-tnjg#aogp~CnNk-D>s!UcFj%*aH?Obe$F`)1LL(9AW+d<2xM=&ozoeO;~A@A>CB~9W~hzMBa3*+Nf{aT14@Qqapijxev<t4(*aiGx1#79=;!QA@Uw3&L&|4rJKdlK!a?OZG#JOkhEz+)Z}Dkm2L+1V1fM(2^G|f^aBNLpE!ssU-qv=e68n_)gH5iYuHCLZ?lol-Tg<0Tq`%kTmul^SNFfKklahdg37dput}7^~D*kGzORs0rJ|@%TFy7}0R*Pqc$80ek#i6N+Bb}HgU^+BLrZea|Nv;IBjiW(Vo=y<dRe#Cc=B-epXBe*kwu*Tu?~G!&E9R_N#b%=R;P4Eg9w>{IU)MiU9JlsPKv9UN9VPpynVXCeTxc*Q`j@LiEW-WKMRoHrkkd3f7grvixaI<X5nN_V|Bf)aIucJ&NqeYMelXh2AZ+(#5iAxo{pwH&*Yw34OI&CNFyGEYf6>rm;Ffc<@Yev=Luj44?JkZe!=Tyu>nCRj-X^MEAjrCS1WhsHNY*mO97q{BXvlnWcx-9J7b7qNV^z3m(S8dx0(`SXsE*ZkdrM$Ssiyr&3}zt*<iLtv`6<>W;4Z!Ofs|<Osz8|U@{uW_<X(k`B;@1X75PX{{YUwHV7rY+?G2GKbvHWJBD<|iV{Q066i}8btwkbbOb}X3VB(kvawivMMO)?g)>iKaUb)uziX!Re><r+_<VwyRTq=`#HR0&7v(?zOL<i6#bvCdALQ!Bk3@1O!8S8`8SM7)y@Gx-{>lHklDfL27i16@zkbxde$r4t0T^OywP1A~lUF?Rc>p>P(lx2@Tt@1j}{3IrAK69;QPbV>Ns{Blwgt@1LbZ@~gnhJGrQqe*b`>&ycl|B1sIG3Sya*53~pLJr#&wzBJ-#OKW1qhyQS@jFwE5%pmw_UiOp(B<U+E{h3@KDCJqU1Ip+=l?wcy<U(5)qORvc3HjFsPE_v2IN&Q19fAvoo5HGny<*Q4am^DHN(?i*LD2p_riOQ9n9di!ii~=gZHC{k<&;gVvz)hgyZHVpaqp!Q(-=VOS)mM^VnqT6kDzxlMmYt(Pn#arZ;gls!Rb62iwes#-^(ve-{~R(<pI8Eq(J&@xSZDkQ}~_;X*jsFg2MNA^mh98t2K%njC;e>yWQib23({Zv*xpVt)ovR+%nP}a373EXxg7=eKt^+i3TE;GOqC5Tr2ZD#HJmhC3B@=C)WAXeHgA&R=7Nt7I5UVx>biV8VnTp^pNLT11j)bOXnAsYk1ps#RNtH2uwa5|vmd(L$$gxBtKI&0eFMPM(Yd|7NFC&(Gczou~&?O(7bu(_^-Co^{Q6y7BHV*Mt3`%Td9b0X4PwHYUth<`;;R>~16tSNKwJI<Tw3NQMjiYB0iL^Mc?c&p!T*x$N+j8)%nr{NF<lc9YyEXW5cN(W9`wjZ+qo563dyPv0G#xHKDsj=JnTI4o7u@djA={hSvPW_~0`7gudTqV+%FG<#)osCWVP6ntQVZEibISp-*<^UO!k;d253^VDJxoA9l6=W)?)dlICP%CV7rp!edKz1(BG}}-AYXGig|9_nZQ`VS#5|my?TmJYb^L@Ah9)FD>`rDzKW*pZ_7`YRty5V;WPDU#$un!e3wBxmAg=8ksTXc6+6&UQrlJSi2<8Vmn$c=|m2RFz_`@BH6xe`nV<m^a-ypFnkZY^if7~Hi<M~3&Z1%U1JP?y>rlOXWW<cIV&T8OFW&^J3etOO*I)-*in1_pN^KMcS%v9oX<Cq7|uOHxzV-B$~>dm)7kFs{S1u{}&|3Jy1A(L&XEVmuy$h`P$-WCJY?#V=I+N@d1GXiO+m;0i-`1?RtP|JvDBo51UzW$s+mz|wcd5T%r#CM9fZD0U-#CavWu&PGZG5-9w2>yMAl-YuVSU&_A;-8gC7>)UriQb)nk?@geVpdcFMxV(pOt}qMWU&l7=xBbqFVFW9UB!;qFHZh9LyW$wM5iboJ(4`rc1yfG>Iwni8i^pJ_?tGR!QBZ?_6V+a4f{%h3{ApB50bqTwg7pPiML5}8Q8;R3Ck(R-<zr;6rPmIBkIQ5SszXzOqyi^t1ZvaO`>$W{319$422RIF?_2-#<+lCNah>hK5u@BR?>JUqUS+!PCqNztJ1hX<m!pe^fCb7!5}TH||E%pqh=tujxj1c8w-gv4s9bM8xDML_7>xAEPr>^-z1q620hZ^c%pioC!EcTqcD~s{Q-BxYH?F$nK~L;y<;$_AO9~#_a9AKq&6<`86w)5!F)-sLUew<bHD+lGfcJOpIiWjsFL%N7o?4ku#DHSZLaML@my`W#Weo({7kd$7geuKRjj7!M6acTJQ`W@X5GIcPu)@sCLk6DEE=uKp&=(xQB^kQU<U2e_<Ih1Gq!;uTg;I+~=j*<RAxQYqy=W&FhF~}G(FZKzcy-z;fa3)oa8-cU>q9t*7smx(sYd{Gm^0P=&|&^=Xm3D(U~s!W%^dLaCs$?msubDi!=o0>{>@=pU08RX#mB1(&`_l+>h$k=FYqo+>JyOBNsCZ2t|7KSANn>Qb{mvkS63-e6}eso)g`${E<Re!Yf9EGLi40DluH>q*qkZ4x+Gs~sj2y)!}2&qcy-w2D#4@{VAEPQD6sEikQbw7Bvz{}ND)u>@<pTwykw5*v9K3aU}V7V?H4i6_&@Ryk?3*Pr2Uy1gChYp9s==T$^dc9+7;4l&2WeOjFOI=@>RccUyPHHq+esrC=9z*?NfmitJa>do{EAfLl)2+Z4qdA2WuPLyOY6w$^`Y3F^nx=qv7>9429rpZg4<~y_{_Xig0B|OQ065bHMBH3cMEZR(yk@Aq6uzM}>73;fQ0tM*aV)yW8*o?|9$$H3hwRi&QI~x?%nA1Lf-=Nu-oAiB!4St;f*5@p8NzodvH{Wdu(IUj!nfQU-%(q)o~nz;KC4%us@cona`@kTIZ;7YNkqV4V!(zz7V6=Y^i0JF=t6ER)`}IM8{?5BsEBIbMG1%b1P6$4&J@O==|3l0-=oe}5lVVt-1VPKpQ!VyEv*LHcMdRXDZR>xLI9EYB-M4NJb6^SG+#rsuWWON!_J%EnV?06gw=&Trj%#q>9i^XB`@H!#7z<i6W;ZaMsOUPLM@F$eB0O_#@*>+0rSf`SgioMP<X-HW~JT!sWjNbp(X`_}Wk{(Aku!wxcL1T{3kb7jT4{LH!M_wLMpW=z(TODRq6F-etA<bU#d(&jcHV!+4Fcw;lhncHQ&ARg$Dft8SPJ1~clZA-;aw-US58qJI3zsuUm%t=wx_GWo3Lo$A)jQ#dbefe|M`Z{TjY(-@-UgV$AZdZ|4>hb@rdaLC#FxO!S9<mp>d(n(TB*pRre{>uV&+dI9?mg0CtK8-~_GlS(YL-WGjyTyNHJz8uq)AK@H%;1?jZ&Z(cY7>-vUI`pqMuIgr>Se9tv(ui1s&WcElj``vNPaBiG2!vRyyl(KYqIwz2QqM)Es5CQkT_dQ<*=bO)tG19{tg_ynH*od9#|QyNs`W7Aq7`kpKcIPM8o0IRK=956(v80g_^cNCCN(;;}m<)lgqOm9>Y>d|32G3P)c@bE^f}3u@rdfeJxje!;z<u2$|l&U@~==g>A2RrtS?LSK!%HFDM{l$k^73+8lQwYKdyYt*u2$@)&7Z)AoW<R^ND<P$$^g})aA8Z;*M!1e33Fq4?cOpu@lhJWRp?pDiY@<m=;yJ?cF)sW#kI939~<^~yau5aa99H~XggOHhLS>|0v+nj5MdcO5FIs>}3`suScuW320+QxPu0Y>qCtOV6H*Y8|o&cECE<-5#TXQUSH@A+=!uqCy~9_K1apCz-4S$@50t7ktDF=K-nh^X40fZgmWNpHw&1!sNlR#`eV*Br!2D@%r2usv0nYOA!B){<oww9UlO3fa}W()@N82nt*XryS78?^koH@3eJo|4S+<1LVqb?`mIe^f7z*=Iqkr=}25ZTaVZ8@7?MdS|6)ECC^kurw@mi!b3C$h-j{hHOo#o5_vEe`N-p$y+<Mn1VIo4O{Q()p!sr`M2rRVgkLG-q45j>QH^5&t<23}cM~HhJ=Jkg=Mxz{{8F;qbrerjDRn|gDZg@dqEbLq$3xB!hK>}p!v@3y5F*?_(lS&4A$=oxvyc-Rj}jc-Gv^zHQb-TGL5CXhPR}#CP1161r{`%4?SNw#ev$<Vx=M<nmV;sn1UpcvoZbxzNpNqhC5nKFDXO~dQRyRNxKKI);qSgf+qnY-L=h%TF+}CJP^Ya>ntav=3SwYmDrIL*<r-FJ)!Q<%FdO@7*LZ{Z-mJ!qnaOcaF$1E9Ec29<ozkIkqlRyX*0GP_I$?^luCiEm1I4vtw5Y`D0>y&SuN_$VU1F;rQ+xGX>5c6=Z|1I!GSl8J|HpgS&RJfyv#UQjj6bf&#r3<~eH4F~rWO#jm9E~je?Mow;`g{Z@iunkTcp=&@1)(-)^fhquN!;xayXn??fvW%n)&IOC7sRO)tegwd(nXhE<2Yc7H>YD_%|C3$9qgcVfb<BS37O3-PHHx%P0M6t>vfpm(p|EEjH&YHLaKP)3>_XvhLcbOIH_5lk&R^mA9LFg?eZ*IdiJNuSefbuk)rjO4K7eoJYfc-aEg$;N>SLZeE@)v$p6?v&r~+oO>3Nc@MAZ>K@J)u-=W$So_tbw%SYdt&Fo|mblb*iQHfy7u|it!!uUvF4JlLHy+1+RQ<1E(H(Na01?g#FL4tZ-*B|nG<$@jIgzpC>oxBUwe-$g_itFJP=IzD34^I}2UfWc^N)L$X(3T3G%`_K(x=2pwlWzp3_}V((6&tyq)82va=RFfJmn?2X`8T3BDtw<6Z~mGw_x8EKk*}tFf96b6NK}w&dYX@G|#%n&?xLY#(0x5&%dm2dAV?4dD=~Z?V?@&I|;%;-zA4saiQLH6&gtNdw0iGe#NJS!VT@icUg+c-S@1A29Cg<@y4mN(_CK`xEC5Y!i4#yuwUg{uH^xDhehL*l24Mxa~$W&wd}Ul$Z_eo?4$$>FL*whw2r$v{@+?_2J_Wf{<m7^+hy6DpSJTut3UR*tLi>l=0ND*|6pyqo+V-5S=0P575hVxlwwaZX4vIPwwy?kxVNZT+|yP}dO49Uumwe$%%AVz7FC=E5`E6DW1Bo6NehuA38V7Fp<RBfzA+~d?bz5LO@k|qbB@KveLCB6;zfFNl&?^Qyx?m|WpKwmw%}?tY3-eIbwN4mVna{nJ?o)I>u4F73O(*9f6mjf9=b^G8)=&*nqXVhFk%K@552LP-&9RV%-UW4GJjw?U3(KdeU25+!M!$2Fw$6}Lg0gaSB{v-CkO&{Qixt8x>cmW{M3AJzD~Ozi7q;(vd~JJAS+R+RMW%Grju0KoAk;?GS;KDn_pKyZT&iNhb^6z^S>(=EDK3Mm?V*O@L`2X%3L@pO{u58tdQ%c6N0uG$3-MDQ5s4Np}MKv&iC%Jji5jw@}ZUXG*P_s-5al+iWT#t!X?N@CP@3n1i3gr8fO&eh(~^p&WZrg03w1NwqvtKD^yL)Qey@Q8W^zwjZAb7f*wrRK!XRc5;#y`ApiqnLNFtn7yvU?_6Q0U9*f7bVs<<MJUgnVgIQr53vX6!>`>}byJ((r6PGOs#{>!xJb!aeWJIto&s;Z1Nea%!Q*cPO3zbD~@J=bW=wj@sNU~HX0Tjxy&n#S;l_}140dDOR+MGZ^azKf_U939(KR<<upJzA441dO!dfrp4t*usTr(LBP<ENqU13Sjr|GSrIC#$KO82f97A%bWDd%+MXU<a9f3R7zJ(kAn(HTpTP@!)ueKUPTctw-h{+-AC{;INgoZm5%F7V5dAkKMH8#g;>In%}D}he~B!p;9Rc5lf(#IDMxs$8pT8%FFTYtoF)Rwq?$(UuGPhTBFgLtMQ;RpCws}EcBBQ`;>g6I;QEtm^>4-K|5rAVOS!>lk#{l>{c-(63r4;Dm9io;pZbt1IhapQ#+MKomLX5ly>TbsZvWNb1X;GVGqrDO?SJG?D^|&swQtXo7A^4hi;W`zFWyaBEA?mW_*M0l-?&MA1+0eYLZA8Fl5j$mc`QYY*KopS1x3rYFzcOTH4;*<*F0RP*6G>fJp-SHwwehBDoVVVR%6WC?Gk(4J!HQ0~V{*@@L5`%lzdlm<)wmg(|(WY{l!`rqTVSrM&jXGRl1-hao~6St5NW9CEOrqXtR?0tsNuPqtlzHYR#f=BG|ieJk1LN_9-x2?VjN+B<~uar}II96=D=Fu_z*_MD?snLd{#KY6%MzOqAbgP{C~o{2jJ<b^`{C*_{PDrS;nxJg{2G~2KH!<|SvFWcv-T}qzqZ^OTKd>fyCugug*>5y2VQg~M<8zvcp*<5G}cQ{ElG!!sYqXZH%XrV?A9mLS#haxgCB6EUOQVNOt)$)W=%lg?Lr{m}%+)wS4r=+;bNgdw_Be$b=XuC*Jg&3%`PfSisq-cIB2~TaA;`zdq4hj`I?UU%(sWVBulDN!jD>QLBb?D9dvQsF)c})zX8}w17TzWcYC&XpSQB<~yYbnu2@s!9B2+dFy@Y*W7qXL>FD_Mpr%`hBKOkBiX-rg(EPVM#RF3DsNOn^D1;Lgw#<Dt&ou`|BdqjzphsF6NW%8Mpiu*y-c8daaGa8V<Tm%J^Q&duR`P`gQ1*sXwNUu$1Jog~pV{`Pj-($;09cH;R7ts>9voV3`is9`B?Ew;OH-jppaKesxoCek)cx4<iV0k;!f_ZDAt)yA}Hll0QnE${7aKRb)Zp-SKa8ZWZ57wJtE#(QeD4o<@)ixZtF8wIo)Lmv5ZDZ7;|=az@*yN9JZCPJQ+5{r~K`>iLH2;8mL7VDKDU>?+2uh#c=*LEk?a(A|>$78EAZ~yPTr4DENZoS)KZYyoLk|=2$N=x36q#HUP<2&^~M_+pubE-=M#bn}f6-G+cW|1QYO6P8rKe_j2w~xK9(2era8Jlxn*`DQcwR6jwi=X2$K7BXjyyl!ga0Z7oYrSEz^Z&#y?`-*{9oONfG=Q91K&0ozwYSJ^rEja#6qP=<VFb~Np82X=F?{6tceqyX0&W?*!5{B(Icsh*DO|M3F15gl5(6|7g$Yi~JZhKg{jcM#+}O!pKUaK*5*TC3@y+(JG)ekSy=<|Vhlg97tt8lnLsI8^#+H-st&{>r5zZ!~FoAJIG$#<qvvxUWC;8l2jwE}2dFj9PK7V&+T(hos+IlH*8Q-5Z3tC8K65`n@5sR`|EY{!0ELK<lW(z81ZmWZyeIyl<zUv8|To}r!`%^ugQd$^V<bOtcPN_BFYegcO`MgxV!QLq;jC#I9cg6rARl=CN=+gGi{5qD+y<M7~@4*Vg!DBLcN7F!b+$ERsNu|DfNuSclOP%dFf>%@uu^q3@hKU>p=-|Md2+)BsNp)lc%sD`Y89);i$dtqeD@5{mq$%sTm>$zNdP(av*WGc)7>P<P1j^LvjYe6AXS7{tT#{zUm}y?TV4Ym(pasjcA@dlSr?$(b;mLs1HYju!E|vozOQAMr44U}a`<s|$x}+-vOYy2ZCArbFkEvqr?Ru%)<zB(m8#Vn*N<G@$m%dU*+qkm1t{wCrBTr0H+QrUoo2JfJ7j}c*>OM7>$z;J|uCx{AzF~4vC=cdyF&opePn)#zal^rljaCc{Eo={kDbKR`!7jQ-qZHCe_0#OM-i!0Rn#=y;_67-)O}l6#uC6?{6o;(t<G07pwJE+xiaEB4#Tv~}o=P5%tEOvzE2UM(<XH+T^BPJ4sf0Y6)SP6a^f3_B_Qs~^l0upvaNIl8A~^^ubwm#p3}68un2iAXXK%5JV5Ej&Uc#xxN?45aJT3%+CJl@jVuKx|Z17Vu(HDYxo3<-(Q6mL{3S!8S2jI@&L`L}0z??=1SqRiYjrPk#BL|ad#^_NBrIb|T=%{fdV+xBabd6jt60GB8+5j;oaGSu=2-2|w1b52xO-GT78{_CCN3QbtXi_JnXP78{9?xhrNjw;Av^VIgk^3YGg+@fBlxd`?S6`gLdkkSV^F%UNL}r>yV>3E;yq{GF5<)1ISeG?(9n!YC;8kaXAoo|(`V-fm8?4;b{6=p^@W>iwBX73+sr-nZx;9T0_UY{M2#5XUqF?{3<D!sQ>V&f+K^B)Nl$nUaT-LhobBsos%S0S;*$wi6@!TaN2!On<0hDgvoRCb(NVXlMe4<xtCILn#M7^8x7k7V$uwsE}Hi<|^gF@tb{C70-LA_1wsK#FFp~;%hXl%VZg5q_<3O2wP;RYIFU?GGPv}=WtoRrQ=;Kaj7IWM7y7pZM`F(i&v=ptY9bhP_zqBaDgg&|RtrcX6W`tegHKMoQ@2_nbO(veyWxjQyp^R{g!IQpTBJhuupj1_+N%5GMuQbBF2sJuEmKX2xX<usLsSuD4-tQ@nrxL+N`UvMvKKtW*`O;@*FeW@CiJnnzpzB)<e+O^c2<~mir*v0aOMAAvV-#jA-4KU|ioLX?bpUD*mS7!#Jf+I2w9LQ{?xpFI)|1u;)2kAH46WC2j(VFa@4|&F^%s=7|E%+mTL~6O!iPmj(+E}MtJA2Zc)Ho2*X9KaWx4NBl^3}<AxTUtem09-HKQ>v{kIM06-d3zpX3lbG*weYLMsJP&LZL*+JT!>FQX5V;D&?N~mismn$^3S>+UogcADGZ_stL-&6^;+Zg-&62KmKXvR5;E+0kWy6bT|4fqX8g*0Fyuf7#fgBMDmbKB9i6d2Q&i<(T5PEqzEOFiD-_(Fw!8Si~<8AFat2a004R%Z%=9bxIUU>pmgbV9Mj@pc-S&gi;TA-IS;wAKJ;9evsXytL*wK>e*rOdU!GKa)4Qdt2SxOyV5Ox+dz>W=L51Wa#^E2sgY#K<FAx)NP<?kHAZx^<MFKmoecvFG(x<gR4KM99m}fw@G(vmgn48`5-{>U8?nnxfS1V3Z3ngc;BijiDjti~1s3DmyoLhX$RzRmLKO7;_A#veIHnamAsM{SAy@rzsWpn@9`!TN$ULc9-WZq)P{3cWAJEh53zd4Da)ShPcF#MMmH`cX)@;KXFg`Y^mpNu>(@c!<p27^o`k68k<n&e?s7*SS~<L%X3f*V4l@K3(v{e*ViAP9NOM;vbrTK26%V>87qT3ae(7~5xoXvwk=?vq9YPm9aq^HQ?=QLyD3DT4DuEz}eunm`_+4GJKD43{+gITH9_A1hw8=GC3!V8J8c%GZf^^F9S@(?%k||JU&`hJUuB(k}5$@0pA}AV%(hU@SI)WkYowTNU`Ka|b8($PH#<0JFXsW0%FZtbk(l-5igQHAt){(&Z|ix1grYSEG<^0pJg^!4qT!6dR9ue9P_jBlohJUp8v@U;c4Uq8%G(E2bo-6&`$?63V=p=k+o3_k;3G9SKdv^Eg(MB;1M=rjYneMq@OEsAfMVBIa?4hq=W*X)lkDxV$Xg4_G!#b_Qn8B`p9h2$O?c{%6ejE!c9PvN<G$A)3i)@>$hqn#<r~TOv{DBe9B@NmA(=*C)Fadot2P^FbVHwZH+up@m(1m0Y;%VIav?lo!c27egC7dwVSokYRrO#*e$ajuqur+`8|Td-$LY>y7rgKWymCrm0riUSF)M%E$eg5S{snl93l5uq*(yN#O4>5pQ{C3u!9M9!bA;Bisw2T7FP?H-`3P(fIgw=2H}Zs+;W6mt=2k$SDH6I#$1FNw+lWHB^uZV7_YI(>hNWW%!aeq=_;b)?C$g=hFT-v??vw`F}i5JOgcA`eK(UQ4qVECdH|ZC|yJC8#i*CzwtgCm34PD_$lhwf&?aag)o@lBK|9KPl0+rrr+A#?+4B}qD=dj5dvkQ-V((94VW?;L?``3BXr$(#l}NRLx;hmm691Oom}JQ?X<iO?1l~?F2@NegN7{WgbfB}8#&{%p&u?FyXd@7uSAO+fiV~>I8riWNmsXpP#o*+ct24bmcxMaN$R(IR>YbYK(YWPgU)HS97M)Sv$FmQry=~GM&S()24VW&uqzTwS+&A+Z$=Llu|Y^2fjx2|DJBjq-~dzN-&3Frd0B(XkZ<L&3^`1s3-#|Y3roit^69qN!y=>vghLyETx2fh*JYX-iis~%olpP9XdT%UMyCEuuc{9ieV0|XNY_Q0OC{Y0_kv;Zk%*JcE0lB4g4&7^N3r8Z0pJjXWH3hcyZylAf5^MLFmO&hPgO@h)QUxV<&P}9@gYQh*Furs7T%v`ee)od#QEYWdbgbt1sUKbeyfUtHY^MQIY11^{Xy<O11hzu7xnzze_f4?hO;?9xa(Mh6~6Ofu=c$X_SC%aJ26!>Zva(voUXb)?CQhTPlwA9yVDBPSMAxNMtdn|g9;FJLQFbndM#J3_d?_9HOak=W~Nb8v4l>%{7D`VHACKK)Ebd<G{Svtb1bs4HEoaDEiw(unXy*#neRqroZeVcO}Lvl2!mY5S3jlzx;Ew>$roAiFtJ>(<&zwhu#><9DU(3}%Tb*SYosf*>~Oi{*r_Agp&z_FF#~1(((a^5k1tmIKuov+!ec-k^?hdkwhES^^?bWuv5+Y^tXO1%Z)$~psVZt80mu5pnlKmjt~y?aVE1y-VzKdr1#<mz@7i=LT&s)RJ~0k_Mjd}4J{W|3NXrO}F$P%P8+h_6QNu?-I~rYuj_GwiSu-|(n^x_@gX0IahnKzFc694(yrr|tHs`dg0aXVQ1|W_;6Y3oEE(L3ZLc^9(^b=fqrHd~}-f*8CN0yeh{9n6H)k}C6edZrlAlI!IEq8_-xTJ|PFu~t#kA1G&&x@x9>YBaTq91(DSio*f-sYm8ks%m`gwJRb{JYzp7)ECs%``gaE!NlOCi=&)<|O_8`UDo*j2b{Sh$+VBdb}3XaOzr*R3+6KY<IL089k4jLu|(&atF)()|VMgW|9?iCm~0-jf-?BdfR-v00q4!q8q?cg%*#5S&SR5horC08?3kR7`vd~`+MvM`g<5R1wSO9@x_X`%ksw!ma45w6~=08uGQu8fB%EEts%@<>sT1(x_y>B0KdP(I4})O(D0Q<AV6FjSLIexeLn0h?dv9|&tV>pxtNzNS;C84N4*DXaZepp`5k~!v@+-bW<@_GAp#ZQ%m-l?_FC5c!!?Q80y~M!L2N9(m)#H5aZki*<vw2BMU5{SmxO=0cvGVwjMy*k{oQud{tkTU@$!l5TW$5+CUZKg+l9>F#k0dIffrnXK?yHN>Tlo@P@JhX0VLCd5^6ehJ5_XxzZ0c>pnrwjQQ?~1S2c3R6+(U|Fht|yO+jG2>5(`B`+wqC;zDMW=1H6~gKs>I$dzT>`Y)qagYBLyNxwYCNofdsD7T+;v#D4qu~;@)EGEfgNK|D;jmMpr2bB{iMgM&*K(&7=BQQU6ry7zHq4same#NfTY+nF@HIOgxz*Z^gEgBBylo{?=>E^{dJkjxq6i(8h<NsAOPJz!a1Q!$0RBAcF3xrXdb374rA5htxIC7>qX`OonhiFT5o5>jcZ<BypbCQ2)^?ng6Kldr(hgOb!s&fZ2I7GQ!jcI-`8L$(-N%pGQ!&%Dn<yQBH!!nXv+hsn%yG5+enHWW&!=eI-)@>fIuib`h&=MI*+zw)iGra4;f-wguCYQ(Fr$GLs%w7UrU|#O}zbJgHj2-KAR_clphFJ9rFzDLh4o6CCe8y^-^o++35Ar50$f>GU_Kd`!sYk?NY;RnFSp{en^YMUui6GZ*l-vR)K064vy^4aW)6=!7R)1bI!6a%_zSSqdK}^`&JOUD`ART>a^}n)eo=2C-;m%*c&*S<=n-&uos-E85=`w=<etL0GsY?lTAU7C3S&?y_4--FfPmDas#HO=QO#JWX>&w?slm|}VwCZvCZ4P{R*s<;+F4r?*gvLep!_|3rPqtVIhB}5YM8b5>?<wNNzLc}LH=*OZ&`N#f`@75!;cybkZZDc+jCP{pWM<_F2v_y}Bn-2U@zl)cYHMk~pX%BwS31$-h3XV5p#|=rW8w5V4MASl@x%?$6=n_w#!B2nq_+e!TIwx8VC_SV?(7q_EZcyT+llfxl#b58m@}SE4>b0IADN^>mE+|zO4hrkWP<s2lWqrbm~a=*hM;vA9qbV9sYZ;D*yl{KDz(3S2pkU0HuWctH+@yK;-Zne<sV=cI+Cc&@FFtKtS(#ywHs(0RyU|t8~Ynq?LS>&(5g=XaMl3aLa>||4Hc&;obYVi6xU%+2<7NaxYNsaa^vBU-blu2HJua3Ey0yX!|^_7JBPGH*=oHY*K6Lmf0|)k&WIwhTpf*39?+;O)y2TZ#YY(Q9}2ueHlqXTL`Lw+DN}t(fs<?shi6v>iZS{I`?IZBkC%=jdc2MK3!(!wG>ba&ig~yk1)nrrdwS7B>;!ilAY<olT3<O>j)VIZ)T)mQcmUcUr_XJb2oo-FDRSyf-n7?y^H;2^-#d_X)F9ivWp6WlL~1%D&+XONm<)B)DLehlfULm{{8C!YXGz!{voqEx*4eNpFUd)1vi92{FG+#1;{qO6LAE1mb_OPL3$`qj2=8GfU6E`7t)Ber*0qV9*v)VyaIFfs8l(<OS2U3AOBuy=HhKbQvglrrrAJ5ACd}MuB61KO;6^sh-H$O!qCW&dL~S!yj*Xj>9Gh9dn8p#HAFvw;xEw^Wf%ou}aNGa6le2~TNH=JWTiHOllg-y<H?3`>km~v@f|v?b0-=Ie_`}pujrgRUo=@bU0Tn;KQJ2;!4W+|xB__@gS&^*&gUAP*gV`3U%yacXP{E`b=AXn>53TV4#IHmS6*0H)XzOe7W8Xx^6q-Ak&iSS!yQi|bO{)7*y~IX5tCP;M%Fp15onBIjT)>X!VnAsi5h&fd94+leZ)1*547~xROLM%zTP=I#tL8+2x?}TraKq@mbnWe(n66_|N4c8jN4=$^UQ(1%`zK1B-d;OX4hipl1yATzxKY|wb9?_2|4@d5t?NNqobSx?_cmo6^&C0ohou#!O&X28cBmh0shxhQ<Y+<aRbys*kYBz_m1p)P`OBDZciu6VDF|XM1Aoh4GUx4QrmjP@`6ndRn=EZ@e!!)}0v)1$eBR7);-!b|rP{)>lX@lEfVZ|C#6XCScS+UfP)hQnN!#c@C@09Jd)dT8#m(H7MC7<i3sRoNM+wM}(1}Wc{J69~PJM6>@5LWOZ8}-u?j$0y)I1&A-1`U*JB31qHNrZkG2Nz=Gu$gVHOnh`q>4kwsLLihM5p=fgaa0If_Tuugkr`Q%UPn!wW<%+GwWCy6;KlLhK^?SZCW4aj<Vu9e%*cCB{#o(MD`SWF1g}qi&#1y$;Adsz%Cc0D*=2t7wH-|_n}96?}}-$?@=4o9wSBNhj|phM$N;7@Bga@KCCnJ7JHW;z#5$QOEAg++PwqXCpwuOI)PUdL~<tOJT<Le*GbbaL6zMK*J<~kiZ+0G+Epl%u*fa^c0zNgy3TZY3NBVjHa@RAj!g}V6x(N}>(<=k1!k0(R?MHeSDTnYb2N{UqV7sr02h)d`p1Cl1h{qeBQpCO%o@pU=xFwSH{-VH;h=zZa-!pKGP_bB-*&tl^3DAmpJe*uojo+M6DsM&!g&hrM_26tJf@Q7TxftQ3UC!oDdboMi+Aj=2OmCzZ6W<+PvMM5;Ck#-E3zh<D>4{nU<O-TAJ?(nq#w2Kq?}$F9DG*U#m4j<?CXg|Ojm$$BAC0^LbVJgQ^JKTgFn{8%S`I+q6*IbOgz-lKdiqGf3@34-&+e^>&0tFqc4Zr{!}y0B>MHME~Wf}{OQnjwj*6BXHt+fm^JF4vAy<3y1J|YTB~oJSP5uzJFt==8yfD)=};H`L=BmcP)Oe406@v26uA}>y3JQWr~r<siUU1`UmCS0)e~7qK`4+nzRKxEJJI8}1_zjbsSqGfrrI?1WVuqp#2b6VF@4*F0Zk-Xb}kSH2gn<^!|Z7wJe-&*MJPcSNmznmq9uBFu}DNoCLJG1s{<D!+Dz$7K;A=X1zH^BuC;bB{Z=>C?Je>;+=(j2=}Ucl;+F~kWe@?<gube(43FRH=4`o94HlJ25UEgg9QCk5i3ZSyHk%$~`O0lvtyHw<^Q<i<E9WcV%0<N922klvb}w?UM&_ec^`F4qVQlt{INpRq^UF-kcxAEEh!A`0LC?dQR>x%kW4Hbc5kPTZc<HY9PFD0&Gapu7n^Gs4WRgi!-<uxMn<Pl_-0w_D^5^D>v|{0C5gwwAp2Qw<t^6UU$~a=zKJuUPPR2_=*-mJ9Fu}UdekfnhAWz0tOM?3)J@(7jDzA|pNSCmUOge2>@4k%iz}UqYviNUMXc@w`_;w{v7tX>a_(X(ZeDoF`n9tQku|G+eShV|@oW@niZ&9juO{4x>V6(`!?Kqt6E&i1lCZgLcF>lCRIK$i1XrrZ7{c>0#0M86ExKPNFR?G$5=!@*nx)7y*{r07)LM#R8N+CNnl0fq+(s+PafNb74DF@&-!Fk+oQL_9p%oWOTsqTN6%q{Il+T34XsxV%6R-%-{((O;6r2?|d?z0(8)j*dCKWK~=IetgrYgoy0z>0mZFM|Dix1CWIj6VFPpc5WFD?%(nk}SD|&9W@~8m71BvN=3ywL?EMUBY+w9XDVHO8$~~H#0t5uAEfM)y(OOyWCLsUUHBp>_+O2dgVtNs_xMM(;Ns1w?w7(nHu%gc16v?&cLFNS#768rxO$}X_{8beMik-2U75}EX1~Fo&~)l9?n7hQS$ocK_4_b=n}-&VmWD_h&<wYkx4&c7I3YkgHm^7!n9Qmf~{TdGf{g_uuDh*o=}VVq|95}ndZ~Siq@~5-SnP7h-^T$k5>MPf&4*-43*#fbdO=doPn?C&3f8AiMtCE5T4uqoCE#Ec^!!c_g#><eXW9ehbjP?(cCFZPN#8X(=!<Zw(TMzM_P%0_X*+7-0%B&Z<O?dSw3f<vD)A0XutLoRc9-KG9X3p4I>q^lpEuQH#mMMy{^-Rn?i7wlO^^8&6g4RL{w;fF)?oynRevn=jl^9(-P$~<B17e=`pThH{*3LOMw@5fv)Cm!yJ)L?VGbE?9K3cRU33O<2fEn@*0g-<SCZS<Iwt9LojZzvV;_bZ^N#=5htL(W+2UE9f`-HhDUMkw#oG68gFn=hE!d=N)fI)Enl22E}Vc8l>-lo^y`iwP_s7RA$O3`1cf@3&zlRN*m%7lPj4w$t%EppNl#rs8Z!63O_qOPx;2b=ca)ltZy;mPQy*f2vp^F@QgP9wU9fs?h?k7w2bqgF>VCI-3<|Sr9s~TlCP3*Sy|klTR(j(NCzz$k@}yG$#AaDM_RMp;dW*MpGqcyeRNy(|&xm%|LX9qCu2z%xJ77;*7?iW4N^5eBkTgTs{Xe;sCk#|g<qcfTYZ51k@&Yv3X%g<bmBmcOUlktRb&9w-%AuV;PB3|>D8e;c;J571EaA`7)QVi~%;jvejaUX0fCrj-#&;`KFvogaN$d5_Hri>9(7q9}%wbkj5ZJ0U*IV9d@iI-<e**lYC1!OktDqd~o!|D=FzM85-d6<liFMEq>N7SB^$+u;d4t79k|mV706q^#&|<`1t5}4`m-krnS!X<~unBNUSBucBwzfeMsj3Js`{q21#F;G;>-mfFth)k2^8ljvT78^O>`{`~JtK0{szsCKNVo#EBjVbA6Wfj-Bcj9KY>8RBvWDQPA`pVcJyuM^-AkCn&M5z>E>6cOUh-T`Q}{*wcPX?+u>oFBkW5{xy}q}!<tug|x(S|4x~2Ib!}SxuhTC^-TFlU#mtOr5cBF+6|1cVWl-S4&J^XUg{rJ-vTxZj65)tE-uCkZBE9jT}Yp>E$nc8>6_lu&H|A?6NC!+EE#AG=rv3{yOLDoi$&X!#Fu$O0nHYplhL#ep$inFTMf@>Ios}BrzdWl`axk`Bn{IKVg@_EC9IpgOwDX76+>3w$gl-HAD6&sOS4*wdzH$Ww>3<ng+yqM}|5{zus1<RO!391ehDkF;akTUl_lXz3^VyUqtz&k^^pUe=#XpR9*pW<Uct4CeKFi0Wo)kQVsi0`sS0bUPyCaL5M86B<=m0pfvuo4W`?J%e!K*_2u%Ly^p6-#Ny)Ht<pLSpsJPLP>tJHeE7g5;>YGwcHtS6%6$jh~+2k8y{{k4b$ECyc)ntTF}JkWm2jLTBDI;ZL3PKE&TkX`kq%yIvien?V!@Z4>&?5J(vDU$5QFaX~@|TB)Ig*x+guJRhkykIwlysaTC3_OdwU=z4)OxCJH2^kHSZv@If&DxJh<aEWz!PXncQ;t~|SfC!%QH`$;8TbNV~aE~SD3_R0xj0E--OdEoe!`Z)%bMgC9(&OrA5RZMofM#ot07F8SXQ^6G&u&)5ra?O>$Dj9scL;|30W^*l8+Q<(H%ryz&=MWj2_PwHzP4#B{vR1h<Ur$L_ai;n^2xE>HHkC@F8Qok{5|}?St{X0T3KwbLBLcW%!n>Lq-VT`jin_hOTU5+`?;?=Sz#IHl_O1zp?SoakbDx4s+S!zvc!76MX7)t?hD-l+%uYL=_k+k&5Cj|X3G$#d)_PKg<UjdkeOd+_2bhO_tfEg*fUJN@#J~`iSso#G>;||(0QeSJY~T<vyOYv=m2oFm;O3IgSKq=U(jhg_1mkli^`skR%PIxkOKRalp`3$ZiD;`6-^lyTgp7g%zVUQPhJOnL~}`V9N<X8jbS<Gn316w=L3+wV3u>_OpMJd8fYMZ!x}E<@m63Cu#ilkV|6!}NYy(5SahjD)2P>L^yGsFzzq8V3N>e^JEw+!-vze)$GfJ>E~!v40LWI7yZDlKa4;52q+QADC%Lc@ALxn~et<d8w;kCP;WaOipP3bxt${kDA2Gm-a5mPa0>n0TR@7C2Lw=@1&Lj9#zYmT2^poJljvsqCNf}HEg+NDMw(&_LP%3=!F;n|HX7(P10q2VfMpDoVxR};zg;f*$KS!k|o?Z6sU|}~*2bRYmZkx-G%+e{DX(CJP;m-;^9(geXE7YWs_UOB3og#0~sG9*z%S*#7bR$2Ef_7>j*<U|Up*{#qNh9A;F$`1G%APpbSle*t<)CA#&v3a8PNuUaH3?i$E2dh&Yv;sD%i!!Bwp$4P1EaFhm8Z8ObSWfc5w6oIPtu8crD>(;FJfr{aiw_S5*_SVt5(*6D<~a3V9iVa%Weow1Q<)Ibj^*AveCtMZiDm64j5w+AuYp6PCW9w$qT&gMyO?wNSc;c$0z!1xp?~lB|MrXMU;S376+5yGJW!JPZAzwwEyVmiM&qKu)K?}q(~jJ;yAzLY)?BfyGA}{DmY}_A%{?}OHXdOL(EB&-=y8lU;~6%e2j<6OYyhh(MeaObY!x1SE`|s{nVpS@$$KRoN;w$i#~&_`e~tSeOqY=XL3443Uoqg*CEE$yGymrd<O05X}S<jwqdTrnJ0uFfUjaY`)JT|z3q;FE6A$;v3Jyu<qnH#Ds!Rtb_O_S4CAQtbQ&8J53tx`1-a%f0z56U`sb3}EZm~yC(e-+c-PcqTQrD~l57Kr$JUunM!Ibx=2KeM6CD}KW|Z}F-JP0RKD)*)d{R8&Y2Z3)7(E5{7y`2@+l#yiffcU+w>tKJKpH=_4kKtnG^Hhag_NO_MCA~B>WGlM{qZg`1DY`HH{XQa8wcEh69~%%YDCUv^LSNMb3PddZ`6CjEQ9Z!`?fLnuz31zPwK)2KeN^Ba!M0oPcz+RfmstIR&`NiBG=u_#F`~^G(SpyWJAyxMOEXUlLm&`;fhWP!x;G+8)RzPON-Vo?I&+^m?{!ISJ`wgftcgADVR~pv1SKQe#2bKtj|=?#@Cbgw#}iy61lF>et2kJ=uF6r{rLynK`d_+BVy}H;JX432#Ld1T95)vo-$u>h&lD23JvDU9Ygw{<3VFBd#r0icj#y-$K9EbgG?vi6dUeVqv&|f&2w(2fGP;PY<+=WGvqYNVnu7mInI#ZtiN;GT>hNF$IK(f#*bq4u-QYXyz~c(n%p0<Ny~1XWTY^#D&-N6HCOJ1C;G!$$(o<5>1z94;H_#3P7tT5)?MX$Cg*RaxBe0v<lWY6zf}*8-fLHsJjflc=D#1LyfE{QSXvNa*m`jnYeCmwC=@x$<l0Dgz*nP2yc^d8FOEK*M%F`lP)hQ>DXhJ?fKhb%hqXSg93%icg501faFOi<JzZ`=IOZClAU8Lk>lcLXznCX6et4C0@CIJSdsn{FvF?|a$vxmCq3To?fVz@^@JF{KvpEWfoqS6;mW_$<%{S(0P)aAHWR42Zot;+(%)blKbc<o3DUW@oXAXQ5)aLCoGZgj(2Y!!c=nm|nsg$Zb?IfQ1{2~MbJL9t>FEC|^|NPyuA+8gzjne~A2KG9bT0}#|9#N{>1bQvNmle)V>)UQZT%mTmF_EW&v3J(%Wsh!c{M<6m>Rv~S9H)90AA@0OAn?i8&_GNWJC6V|6qQ#?7UletD7m9$CH=v)jyEWO`iFx$r^+v#nY!9=i|Jw!|DFWeOA>)VFi0Vg6ib!?@?JS0%OXS-g||~%)bcy0+EjhW@*wz#(H8yOi*hC1^*vgJOj`HT;XMcXjBAH!dRV(4CtQ0uAsdu#I|BrWjxNl4-U>X5yF(f(SuF7G=k8@)Mc|M}@Q&4xkK!ZKT9xbB75*{Ny44_(8h1NKA2fOLL&Sni9@q#>2hvgE)ZhwFm`+4cpCfmmjo>^xMr#DAYq2Il=z540mk?s;Y6f!%5Zhl6U|NNj3pM1mSSN69T0%j(1o=`pqP}T)0K-;5CWAFc%V7EG-GbF2D-qRtvrJy92VJ{OdHOVV*jK5jht<X?LSW{6x}WcEoQrt{&GRLXl;M^!c;9I)Mu6kFuq!A&6vcTg?$LxutWFcNe7u@&h8w1-ft6=ISTbxK3N%1jV4~WF`vo5FBhLZRK+rj|tDXqEW8*nw|3*lsDl5rtxg=zP$e<A%*s?(ow-*TiW{^<vnq(90@#E%DKJ6E4?dB<$ke~*vI6QMT0G*ICLAb{}x8a;p7W?ulr!<|G>?&Pv^6);|{q*H0ErV2H@=O-;hI(kP3Ee?5BtPRZ49wVt2e4GwznPgoV8C#&G33brFgOtK-LBy^NUG<iB`dsCg~qt(_UWb+4VYKbFMS$Mnt0tlGuRjRivu9Rhe-}NwM(WUo<znAxS8BPW^BS;|Cur}nKoGd!3#d1`0PlUVGB6}cL({M%$oE-!eb}Q9~71`it?fb4)*r}Z^5MwaS^GG4f8x2W{k*_(Jk5Vt1-1@lY*WH-#f78%CA4<W7}=Q0;MsfttoE{xK1s(H#SCp8$CYS;tl1fp?H-_NC)*`DiO4=um$Qgr0qGY+SrMW_dUEW7{aF&H_u`(>FEO~V%8HnVUx5Ql(A{fC?$v^<!NO)lIig6nEm)V>L(=pzi1N9(0vTfhKm6%&XiMQK^l$&nEas?i&vr3HV-Uu@|)RNm$?W>uz3q<XDi}{{rHgjeKY;c*#KCiV*{H28WMw+H}Be9&Nr=3JI!%?i^sI|)d@2ET(8tF%eiWWrC~^^)XKq$uuphA3!VWQR5T6<y!Y2D#l?`z37ajny<WPPHKtn0dQr}Ff6S2%$)Iz4>?L<aWTZf`i0KZ^mbOI0J*IRDY(TSQzNS@LDV>062$kE3cCMIaWNe9^+IqB~8g8l27#m4JRYwNu_}<0dVHfc>r&A6Wg(rr{fKyzZQTX7z#hWvx8q^G%X5^dO-nyq!1<`XdidI=NuB4<=J#`Wuv=?fY4e9&z+h+TBIHfqydTs<L@GT}7iCY(MB~;FIzivcG*4cs&Fy4Vrx+_-s*b1%VNSL&**3_2CVVhlUphxu+7P>1ItXz|O@`Z?!xweGE5J?5nz2UTj4<AQg<G>G~tMIqZwVQ5ut5#JLr{y@rrFy5R2?u*uSvaM8v_9FE59>9aK<(;{=R*iPH-|*;8uMNPyBZ*iO-Qs$d~UA~+^6~rpW|%K;+$qfCU#|h?AttDGq&V+V*3z+pf10MhFfdVVqc4O>&l)~>O_TDfG940HUuG`-hg_jTM<<lqd{$kDS2`bc;oVi*VJgG7bn!)%JWXQWVoCq1)6-*%wHbMtj;rMMr9^BB2CTM;_DKghJ}Y(X1y-hc$5Sk)FbawemAsoUOY{T#YKfk4YS>~^*jV{09K;qE8Xb6+-UsT18}5?I4TybJ+<LxrZ;~_a63~iX*70h&abw+nlW!^XCTd({5AonHl@3^Fv}mXONn~_=^Cukvog<1x#kg#41o}dwZ#F4+7yY`>yiv`m1?HvjB8*N=ht-tvYtUCwkmXQn7|lU%PTR|4pGpkGynbdyM=rB7Fby=DCkQxI0WD_-r<wL#gtAL7BN`41$`3|+$+wDor=A$cOG2|kIk@2u+(zdKc~i7!X~<`-9SoF))h3zXf3-hg-i{0mu2Nrzl(2+4_mbx=dhHow9kkj0q9T-%X!R6RzyaC18sy}Qn^K?l%<JxRNpS3zz=%`E%Gav__U8v2EVwzqEt>AAJWDUsBlgK#7r=G>mJHpHt8wU45WoO5MSW}`s5X=QwPNSi0dL(oln9%t(3mE4DoU@u!TrKmySGA8tH)TV#_~k-yPJ)2%-m4wLa1kZ0B>7FpRt17wdtL_qh)ERmll_@n(5yIl0r&PE*FJX;iv|7`vOUu_d^<sIO?EprDUYb^seWv0}+SfuGiNE0F8ruk?Dui$6-P^(0p{xF1n`+o9vDtguA0M4kwUkw2=q+nWen8#M06I_uT9lkb&lBW27u=%C&%1?|<4Dg~YH$6Pc4XY*l}HFr#WZWXDjgJP@N#bkRPvi2gUeHdv5DWE8V5`o4>IWKo?YDbPw0M_&?@74j_)!llACp+~dq6CqJJ>^7>z0Nt=w72r|qTy`4GIbG`&V%0XIQDm$SF**F;Gy0yhbX5dJbK($!$?P8H1TSXC4L~>%i5ersOGz(Y_iibR(f(BtGgj;%#QK%=xrxFgdq8Fa~j?*t^>GSAM?gf+G;nKvJ7ClF9@cyv4~Q)fp$bddUE<5F#+GnqqQ{ESl`~g$=$p>(vEzS2$qG%<1vki|G#Sg&i(|j61%e3q1C1PMR6@bFe_~hiXqb5YDfsdfQcbYsr|1{xEtIaUb|R_rt@@WPXBtWAm4VJ3qL3LS$k9}r!vvDay%dVHQE3T^laJ&D0dL(t)5NVO6mG=5%ux_FwOaF)%iZiO%I}uI_If#bY{Cg*va6wR~}oiv4i{^+Blr+0jZ9RlwyYd>o->4XuqHB%ExduG1H==^h$(siW+*lH3~IwAh|e<fm74rHTq@_nKNDOaHP;-cLD`ka`Gb#OwT0aN^#$9Bod*`CV&U=p+%?0g9CcbR^I7hkg3KPqW{KG@G#7f&E^1|OTH5twGI9zZ-QLc(zx6MR=6Os*Q{*yeRcE-yAN8YfJjcnKJGlWnZ|m1K}?eTs*|Q*;`Mr&`4skLsnv`Bkwl{m&KHenEYLFn=oVo`vAoMnl1BUP+Cb(ljF}de4oI+iN=Wg14S*$n#((?ZSDA&)%TnmW%NCRQ4;3slyTr$bwsdDGb5`JVhwm{Yxfrq<lb0pk^A=|qH1RnD=RdziK98BS%*44=Rf_K2StvD9K+~Fuv+H{rW(<nC^wyk<#o*B3FXe2M#^s-UA`x}_V9yqz_<GMq23v?GbGR1Wg*;=tEd}T9w~CfsXIW#XqJFdrNtDgIBUShsc4Zt9lwq~(A>R)UZsl0OPl_H4GUV~`AmlM-N9shNB5HRGMb1)#b>gQZnUy%-#sHY#(dPFaAx9jvM$xRu_i2$G6AG#e)j?=f^?mvBNGnI<;0v8E|3$kMEt`O~Qv~M?AR@EUl|bMNDz6<-fmEuZXbndMB)H~z>MRp6rZCi^n?V$qYn1mExzB0AbWhU5A;(4G2kG%=u2~UGrvI8QYAJtxyJ_Hy+ICTsaEL0)kCWlC7>7FkBt+H8p&9LC_d30jB}unuD0p%Yi_=$dIxVoP2yswFmnBkManWTx&2bl9;7}0-?bAt@HAEin)ot8Ehr4yA^+fvc*2tVZQGSJ@k6=s(P*CITWY@ksCKIJu?WdBkIY^{L{R4@QP|T9{%-hQU$GVJg26iZtfV%q(HbAms@9EAWSEH{UXuRw(X$@m{c`kys!6I3nQ~)T6{F1QYfsSrx4FZ4ie%4M>$*1TQihnadMPBbi5wZeFHI?UP{<I1$Su@r%)ewIDwG*HUpa_azNqET3p1(SFUig=Rs~OGbc8N~`0$0@2GmOFil|)47KkWJU8GXUQiW!wj?X>Q+Xj!+x^+ZgHoYKJPSWD?k^7Ww;r2#T<EKA(`*fm1Y{$@{N2g-TK(FlY*EFWjshb?ltZ_0<pLB1roj^D!zY&ec8^S;G9c*oFD&>Zm`XF0$c{ySELI#0b2p#k=v6doyiYSdc2DiY^o9@QyaoGaA)G>UkYN_Qu<j-~kE@F^H)%{eHt4nm`Xm%<LuWaidd61T^S3sl(?O&*6tL7Mx>uCp<Tf+3ZwPwDuotje(J@~Vevn?}VRD5j_#!#}@;soA@~ss#pD{Xl1ri_8zzuT)NO3vyMej0x4rF<1?;TaAkdqB1JWZ*tcFqGNxoz}x0zn|~Nom_?H2x?f7&I8)TR`0tYFVW@w8bh~h{G7o6f1DjCiEAN+3f0BWCbz<%Yf<}03kQ;{P7y`4rO1XN3whXa*qwQXsR1Mt`0XxC-_K+fi$HrHxAHr*{F`aaR)3)QWx~;Cs$Hz`prfn4I@a+CaFP|co6h~pAsx7lLp{;hZHA4NU#*c}0?ywfaEqbX9mx!&}&Dd!>dl}2D*UfDvKhbmYq7Fde_*QiigmR#^+KXvv?=N;PETihh^(<!$>|x7$?qqm6^+GkW2j)s<Z!%EKGGG+U=3rf5t-{u{^U>8&WXe2QQG5vAO28cQPl=i1762G5>J0Dv@zX0_O3L@RSAllZgMu>dZ~N|`2?v2<{{`3-a2eV{aCkyx1Hl$O#k_sLbzMM5H0D_U1K6DHBTCeTJ#z}NinL?marlZ?*t7~3a=I%vSQ$t`udqP&bhW}ED-q@)sKM`#Lm>tAa4^CC$eLn8d}KSioa?2~TU4@N<6F;+vu9>QnUrmrp?OVJD?7-JT*Ea#6&%L$KTSSo?i-IgDwPb0Fg9trr<9C0;dw^N#!zSJ&!Z5;;lMx_`{X|78V9kHPn;(X9yXI@)<DE06X0JDqa(91CFLJ|k;lMKs&)kG9{CGHm>tefg0Bp15E@+JH)B$5U`%dN!`}n$i+s~%#TVF)z0Fl9$FX~Gk(G-(4$B1=Mnny=jcn0trmI<8_!4-`Fgh0*RE7%bW?ON%1kwssJ#XMDk&?Yh{HZEexQZ6vZ45?2iT=zMY9Vux_n<Z)P~qV&&@dCsw{%vo*TZ0dt{|1Cx-}Q`&cyt-W4M|)*BsywM@;3)<m|Yc#yVkKE>dxgex1EMfTqB2A2D>Pv&uMFpmLqJLsGAq#B7bj{Qzvxw2B^I&uvB^7qRhF9E;F~;Q5+YFpY<tA*CfTu@86mllBgNk+ubwSfFilAgBEYL2L{wkF0(Jy3>N?Rsz66D0AGqAvJ_gVJ+&!W17Ehnx<sN<r>~DgNh`Jxg5J~&Q9Qsk(xSPhq{GOs*kPv<`=4=v%%uQ(c(sUgr4RLS{+CZYbxcQTa!~(NFIq{P1ul1=<1A8ANyuZA<Wp*&J52M!<sA9GEzIqUb$5Q_J2du2&*M|Cz~tziQRmE@^^v3H;g1CZJ{*sco=k_Qp837_7-B^JIG*!$v3p_->IiOyC53@s^4&Z(>t#J0AN~7=}LH+po0pj%uzYCWbRT^L82aX%<dPO;~_egfUM$7ENO*UoZ~X9d}#yZDE5vi`D<1qLttFzfwY^_*}${gkbaT+Wl`K<xWS!l8mEz}Jaa13bhm?QE2s7mwFS*a#>rGbW?xiZ5O^4C1%?*AV~nKyMSmGIthGK509KA-O!y$}gD{Lb1SM0SC1}fpC^U34$5Ub+0T#07ypQZQ+SdB$(0A)*K!pza`FbkhSy>|7;e0fv{$d=iHp2k^M~gX@hDTPbAKyDww(#3ZH49%QA~>+-Gfu}V4r>GmfOYHvReLs^c{b#yC*Vbv)%kzXw(<9gk%9y-v(5VtRMnQ@KE)+tZPP{PbN}&Zd_u$l=kLt^XfiJD^mUGLN$Tpp{5;(T7L%<(Gq0ZCB1yIS);O|<;d6w9*^%kywzh?5Huu^MkJ)Vr(_o3Cpqw5R?s-*zB-c}U=+(K*uKPteW)IIxb1;j)o3>?guZ6mn`4cc8x4kJ`V0AQ_wtK8*+ElD=Vh~8k%aO#1z={9PnIcnC48?-zKdnu;j>hvg8M_87?;D}jg@UWr779MO^$KvYEp94~7XxWby-vP|l6X1COaT;dfxq*GFHnp${>O&tAc&MLyTzctYfQ9_Xr0-9eH%8R3owfAAueXj`0#j46qxH0oNcP4&$`G-hEnN-6@)*#$>kJGPML&HNq?;lrye|L23nhB08kG2zy@?mAC*gmCrADCSly$_#T^PxU<;_cgO!$(RH{371pRS_pcM15d_KekH7IA-540Mtcz6uoWeaxyjJMelweY5Iw^^e0CyES^OB1{j_47PuWJWIE)1NC9j|48KiM^zH3s-5#?)=r`K4+w|e|=V>+0wdwk&L=X^wYp4-I{(wo5Hvd$=8zhJcRnqu|w;9)!}YqQ_Cqr=>Yrbfr{G}YodD>H7~#_LMBz}k;*<{a2+Ttw~9oNMg>QUo^Kx~3mpqMw59A8Q8UGB)?o~=)-sH8jjD=ndVDL2A*ARAFmK7Cu}G4G>emg)^tTTAWy8SKw5Kg>VEsJ+0)OP}vyrX#Tc_4mfrjSJp<B{&yv!wIOu3P;5C0her5R12P;WSAQ={8e5_8lI5_m<wfl`vAQ~(>ap8~4y_b-Dr^n9{0>U{$KqjVYCS4EalX2W|f!lZ!qY#H^L4e#HW1=_jTGB1G%0leTN9L!(ULjS3T1Kh7)rrzp&^XdBxmsTgUAmUcqg(q);ytlt<I;*HpZdnhqB(%5{dCfX(AP0J!cC`l661>Fe>c%~in~*DgV8DikhfAsVx0)cJYOLnOE4Ewmyg^=rSN(9nQxY%SHt^sVw}DsG=Wbb3OX>wBtu9QCl%gOc&Ix0q_`B_OoVo446gMPXFk0(!5ZXPkIC8LJGh^M}61n9CUqBxs{-Dyf3Kjyv102leYQ#MqqF5Hh1EAk1SP^U;ffSvLPp|+Ved2I{Mu7%0ia*dC3@1u_es53LCkSRFDV3xL?;yVW9trRtE2=Q0!22H{-IsHhaEega*(@&Q-q<r#k~$V*cNHi8rw{^44e?i2T)W?lL?k>*_Hs=76YdO-;)?Yv)VA~@sp8DdNk>GjafQdS6HP1^QtYFyJF$DVx4VS~Og-H>AYqRm7-f_qKs7czMN}iziEeNPZgk0>i)%<$UAA+&RemLeGIOQ2xBpM)Fm#k+7)+nd+#LfKM&gCg)1o`7h@mD>Nv_(=8kgU2dD>dzd=V$_0wiA8f}78(SqNOVDGL+8N~9??`^vmS-UcW+YmsxQgXlpZ0Evj}=K>(wM#6d0x;=n&HWN_8Ie_4uOt7=Xj9<)HW}ubWil3sqZT*8Llh>N~0KjNf)3*hFKHv?5B_Ieat#`0_ZZZ-wN*Bj*z#kde+6*mdvYPdEpg)LOAj<L?^Fnq5*<YR^8j0gGKjW6KqSku+in$nOO%Ho6P+DxbIUa$?=Ou?zXmAvPo2R3?_B_3iZuw^DhLb|!VHOZDK|<kmL2gt|8qcO&6&1@}0Eg8bcxzwQ(jj{B$?{M<(Mf_>hK^sQU*8ezfk{y{kT=Jc5_Y8f8yr!a3ZR0Cchj6E$Wud(rqk3Dh&lECw?Bk>)3I^+Y?ce#y~b<@$;Scz*?gdA#rg3BCqH5NB(g|pLl}_&#BbSAi<JB<$fBmxsu4L-ph2bS&Mksu2`x=HVaqwd@oPfBuqHj*5hQv!I=jvuU8S5b`?Lt{+Ov_fV9^`@LTs}ZKFIqIB7o*mInZb6M0B9Mq<qVydbG>J07`X81w#!+coVjm3UGVUQ1tOLKxbIK`P-?~0R@OjlGjXA!F-^<by+<8qhb$JW!`~NGpu_!&<Y`ELNN`GHg>5~%SGP;4E(+u7*NAP!;d2{(nw5WIHYrWEK$ZUL+k-&PCF7slsHj4Kom${6#f4~DH18VoKW@ag|v2xZxm1yBb1=A3ii1mF=;qeu@~Vm1!JtKC_#@E<UR=uRCo4)9&v_{u}Gk~V0!6f?jn5tLM+}Gr;Wb1!kfd`1RP}pG)keP5TU{+PKkdU0VCxP1@Jw1o4MtA;~oXiLPBN<2o*F0%<29`FXSQ7?vhjW;Z|8lb=O2x(pay~`ao!c2^)Unj?K$fFNO!sqN*#5hf%8>OJcDP!PQb>MoM5^w1$@WE1$=JA2>X^eG(mE6RkB`$wIOQ5Bx$NB=2C!5sj@3s4dpJP_>XN5{mAgfLrALpj2?B5ucMR4wyTEc4y3YYp06LTGPJP8EC2ucGM6oO)RD)Y(zAz5ZMj^A;$^N<2(gNJAVw<o?$%O2r?zWT&!X~x+tv>;VgJ$BL$}4Ei^4WKNZ2#s>&1NRkclMylxJAU!@YQ8pkt%f?m$V><<L1dVaCL0)JE`7Zp%n1=mI?GjNuxtOlq~VR6T@Yq>{onN&rCK!rTvkY;(n<pqd~@J~8WBV#op0#7joXEU?q>jCcF#~sieElfkiKUoUvqn2npJ`m(LqJS^6X~<wqf|I$1tjkK=&y=vmd|NuaM)Fg<rb-j7cqe5I%TOY+;B<2?#ki#0NeSPNKr@erQ5<K)+Q9hyV*Gbnix&__9oPq|J*gxUmXWP=wuh|C=W`chcBte?93H9WrHlNI01$dODg%K6pQxaqxD3U$ycQi_<UB7-Wu)pn#I6pEEqw4{H9DumvyuaQAlLaQ?k8c#(xK!uyQUP&a54v7cEg37g<ZU|3l8PI|1bfKD*a*|4xiNzM2oo%<9|Lff?gX39qnwicN;kpdt{}ontW9?SC#WH<00i<ny2(RAnFxESfjQUIEj{WaGxR2BE35^UAvS+RuI1HL?cC_e6GNFTz_^vAU$;Fz`W>Zd+`N42sE;v5>kcRIq%#$-3@B9c7F6ys_yjU2cIMr`A$ix)K?Ii%J~BFGotNvKIK?wLnINc16{@55xBtnB*4g4%q(3T#QM+3_B+_P`g<!X0#_4lpbwI4mT+X;xtxQlTqjXU(r-|N+B#f@{n_Pok4YIh4Py9IA-R~15(jtZ<m=tb(gF#e$llupEeoa*6O#6E+h{9V0XRQ{XoAbB3_(CkzK8LRhpVDl0Co3BPhnK$MruoWz`?WKAjc2Z4+#NfbDGyHjNoEQV3k`nBlh$Y)McrN*ikACZB0*QhnF7?i;{n0?(>fuA2f2!`6}RG*Y@A*Ck0%_#T+Uvw>!btySL<=@6xe#<4WTdl|+W<0C?V{DKRdgg{@hZ^VuIxfD%7=PXymA45a@7mkwJvUQOu*W;VH;Aspwy83p$EB@+yx{!rZQAZv^+<1T5Fs(NA0EA^(?n$-CL&W&#i{PZtmP`!zocUW@%0Hwols1`!1;`bvI2VHJrPS+whb7nbmj{d!i3TVY>1NPsb@9l?HL^-cILZLZI47lJCaFv`DwqSE@7QWq#1hnoK9`;7-##Y?uKl$;I_k967#yuWtD=(l27{Li-&C))3+dK-3R{$AX<Z`=sIL2SeJCz^Ep{PFN0alaV0uqw>i{`~-H!9<-=f*U?>;`~J2!&Ijds^N?iK=_nBiAKntDVHhp(KiqYs-Xf!2n2PQX~G8lLkO%HHnw#W5Y^6ABp6ELIbw)ThvI<u0_c0`yc0o@Ivb#PYFCZ5gLlve!)MfWv9%xS7(j)pP%?Z^_6Q7gZ4#drnunF{ma%;UqU0<C%A0@XkAuakbheyVeY_t!H_g!9(wMAlQVals~7oquGbS#CXO6Z)PP0y;k;p|xPE=C8a+492wVI%#pVtZ8&eL|63-`>u0G)_5OCYM(PCqA+7;cJ(gL`AGJLdW^ldpPcK^o-1PgqOxO-a6XRBPrz~e5fzakRyfBqr}AyUKSz|9*CPp#q@-USMsOc)ML)J57>h_L1*fi@05D*VZNTHI?|z&LV+Mm7el2^%BNkpSgHm1VYvY)Mo#a%lIe_KKh&vVoRVN6TI3d5tR+Xg!z0JgL0*V)%>78O?6+_6zaM>xQ0%xl+}iWTDe-9SEM>>@{C6SO=88DM}!VHc1P@ERUG0dtFF%bKt;<)FpO1`sr+L>O60gJzl_?;aD-ScQ6uDkd4KwU`W2<#~^G>?+<i$x4i#{2?gKGY;`!A#?Qt=EOC3$4-}zvkGwKAS~qnn=YxkwV^tA;A7Ezf9>D%r3l`>M`o#ND`?cpI4ohk*#j=P_-SWa(F@#Tv$nkuHW_+PE2d8pPYA|s9jTY&B1mKJf1joLyB`{*K?^XP7pczs+zVr^X$DroBv&?%i0>CKo4%o90x|Akz7b*}mzw(-i#0RG3?W^yv(zcI649&0LB7|8fWOd!hhRN()cqfqxM`NXOuF1jgMV0qpJv3oi?ZPV^MIAvGnt{!_%5q3Bv>k$Fc^Abzo}nCos}EJ6tHA~wCWGd8seU$HBXzz)u<ItE&57tnnMHg~G_MS45c8AyqGt^NS^MhL`hoi6@2kkgju>j(39sraYED7blq8Sat~IxuZ!)>A0<Vt}1t%Y9WGILAYtsotr0f3~V+DK*eL5_-Th`{&`A_LmtK2uRNzM{TX8mdh35|^MVf!+Qy2_NbxGCL5S~}p-lToFQEpc?dx=vSc-#EU-)HW|tB{$=TI=&a5;qOKiR<o*_961`YMm-yt`qWYBhovA76bZkJ!5UzzklVvVR<8bheql8=Hyfoatf#+0BPlL%pqW)e)x}WhI?iSgGEcBEe;qCnw1Pzr7g#kBoD(aWjC)-O`&I~Pv8|?Fvl-Ei<4F#+qhP{kl#9H5-{sZ^uJ7HT;Crwfr6=C48G`~-%1^_#&ToqPp4d`7B=d1hNVi03%qW2S*HU&Qhi5a@2uAN#A%53cod$*pf8wIXmXp3P)X|4japaQ0(lGQ^2*|mh62-RIhmX7E)Q@AH;6-FGXd`!s0czVg9v%QEuje-%##!;X5@96XyUf?I#OG=`II5gz^8if@{-i%yI#CIdu<C8#Cn;x)E7;9S;kpu#@1T?YNWH?Mbf*>mBonmeKlMV}T%*hklVS?fn68}_nl|#PlWt;tijK8fV&Nn<qJ0u-*CWouu#)Mg@cp}aqaIu<^D@UHJ#uY;4Q@9_c;l`uSBOqER;ve{k-tIsb;*=MP(pQ4R44@{OgCx5Q58U~pUi)BE53{iDiP3%C^O~|GQ+HcXx}#SF9pL^t1lJ&?=)#(#_Khnl~8$eVBlV}s`VWM)Y_{6dBU9mBWJKdQes`om39$zX*bRK;fb*xDjZ17WR26dX4&~4a{HEvYLF@$Ow-zYg^G(Jl&|D%QOd*7Qczk0ZhkRiqj7@Jf!Tn%M6D^cvq5hI8jIW8+5(X3I+Qpzi9qx^Iwx&Yoy7cc(uK`i+m3Lx#iL6h1H%=+m#M%#e1CPk;lMPE3XPNaR(R(LvOc8H>Yf8YlWCjCLsc8K(;mk{NExQ5JBme^;6B&GAYZ*!Fn$ew;zaz}6Vl`=LTgfq0<Ug>Y0MsYuCDPxLTQDa8*gd-M;Zd?H^s$&X}g!~)bbPo_C?TG2EPh7$#%n3z5GF_jG&WPxp)ygm~-Oji2>osfU>ywuHlKnD9Zm&urr(tT}79I1sw)_4XXs_3u{B{m>3iLZ4-QH>qg=8)?9Op?U<~&k|r-nL1ek%==}o)z`-!mf!JcpXk4r;ay(L=seBT!nrf2;bec~PJYr<*C-gwnl9)_S<KSC^(`M&rtmCxO#z%<G;H*;US8#=K>CUvNkNp%WIu;wxg!YiR;@xRX#V?-ZLM0MQNM*{pJe(~|5zLV-2Am|i|NJ8ayk`-#2N6b{sKCJ*@*bpDObk4&c)4Cer8lRxG88YTkQ^1^mk_ysh4I$z=|=@ewPYhz5~k+Hg^a-FFxMz&c%XR+hlNKv(H#%dAG~{5SCSoU+J*#=JC1iH6W{3N|I`u`Ay+=x4pL-efy|^nXNKcGw>#jIj!a)-P#NqN%ZzY>b6oDEI(N~lLpTnai8?L>aPyvb8fQ4>J-sQNR0Ol#uCq?*cAN4IefHqr9Cw@QWkufv6XYMaNospurpm-5WO<n8n6b03Fiy#9okzpgfAuZt^DmsZuAqm?a^r6p1<3bSrYegCI%?#PM66YUF8M4pbD6RtGXAI6j60nMj+_Y0(<ggoq3B#3qn2^(jhQiuoH>~Imo-i!SE(#PH0Oo8zLyrdCCdL+m-dL8*I%9HxPL)WyOl4XRhDf4pExhg0hdoU;?y&O&w5O%ojZNHU2vfKjMYmOroCsiYC(GiGN_e%0pbn>jRPHN9R`TAVphT_7)BwK;_6JMM))R0Mmh|}@?YDvG|?t&ToJ8N#gX~eW;_&-5aG*mB+gb?ocJk3^f$I!PRPC_GG-`m3ERF#lXFyMDe^PEhPda`{~}>zTfe#F^R(c8$ZFH_=&pcF<FP*thELle<~nY>sc{Eajun2!?R<8(C6-t56yUz)a*Cr;4;qy#trbo)rr+%ZaKQypJBd1O@O-aFw&PB-fN{b8UlZvQswIxess_O0P7tdFOZT!w5;-IYlZ9Kemf^JulGo&OQ*$Ey{p*)wI7NA+R<XqITM8j+rSI2PMTjYvHBoQ0xg=J0PBBKy7Qv@Zb7$NkTTUw`_a6n-)~_>z_tQ_?uRV~H_@n5mfB|1C3h4AWwCNDyJ{j>fnfW#qw9&0JohB_Uj&MK|qE1!sXqgFrp~sUff&Dp5Kb1Xb^l_e8HI%w|a&BD+3i%tzqVYA-H2;ZEB6DMTffL%wVordfM(?`SaTVS?-(6bd2n24d*2`W8qoVXFJ8yYD|LnIv%7IJo)!u>AJ!Tw!hhhrJ6|8Tr=;gDUatd-&h(ROI(tCl|D!&58#w2kg;14knlik6<BdYQhvhyS3`YL0ssJz|yJw;KGcY^eMU5T%ay15kB@l{s;*+$2<Y+`I5^Nz5HB?w0qJJicrXf!nz{uMv;4rUmK38S;WOBprEl{D1^6cO}Dc%Krv1+MdBk{U1MGRN!kj=Wk_%6ubHh$;Rr?~DJyJs}qv4|mn}A14@t4ktpfR%9CI<Vd9V?rEn0Cy<i-_DjEz3G>x!GfAg6954!}k{L+2WmMSRF9BH$3VsD9-0tT1nke)_!N=Wv*R7&U6d-WHJI}xIWT4l2o9MVOR(F{mQ@;~|Or5QjcTpuD^gQi`;K1%osGC8V-UQv+GE5bZmA+~c#ONeFk11M^LUhaI`*M!49`|b&$c^&JS`JzhC`Z>>wN~-0>Q+xOJ~S97qVoAvO~|0WAXuc6F^WGBPX%<x;>B6Ic=2)31i#=M8NZ;eYy5F`wTAjP!$<X^V~F`DafDOqkN%LmO2Y(`08i_!V$gF_6aH45@$~Z1mrqj$+eLPwJsdn_?iOOXv9LniF6Ml(tI366{vhW;YS(du<5G0cKyry3^mc|pxc!vZasjn5gOksJu3Nw~s<eVA!-&jV%(D1`SgdR};*-CVZ!Rbh6LS7Hn&*c}-dOq&=HK~b+F}$qSPUYQpHEf9+A{@Z9R5zC3RCO|P(;OtDAphG(0Ux|<rkL5v=ehp&s``6s`MN2jp<V{O1Ey#y@rlcM!53}kKuZ~>(u!=O9(Rim4$e1Jmw8}_@iq8y@TF$t~SUQ=ReLDDSILsmy?p0Gn{cwIj@m-6jS=;Jmr{f2jD)I0W!-l+x7JOji9HmTF+zSKat4E=Rr^ly^YBTaBIJt5+O_(ElaMnG=#KhuJ@L{`6z3FFf&xdH=fUVX)wq>?zjsbs=s=A59n>jVQs$GzZUi$`){`8mUN)#Wabt}yLrt(gWuHfLC@pHV9eH(#8Qu>T$ViuUuJU3zE;1nekm;;xOY(O7?^9Km10O_$;ku*X_lxd+DVpUflD-n(W+BQr7M80@dj?f5P)3U&FbxnV;`1-=}2{Y$$gFL8f=R^L1nt#A*8I;3%$Z2BN^UG!JMpuYrLMH>US6X4HRJ3jywJNS}l}l9=KYa_wGWz0fv5Z3rn(5S{bnc!l!ntdKFw;wPY6RMssW>X<S+iDyyTsu8jCinWYw}qw?2((I%GY8sQfrZYj_O6!4cSzo|B#7VP-6|MGJ+pCq&^L@9V{%ZW@4K!^sYmwKqD(u~%IzaQ&}wtx9y=~M!V02)*)OElm1QTdZTH#f%%dU-m^7uXr?_>Lyk8x=&K=c0y1OStA?^D&sZ8ZaFb@%^h}`gqEABZ}IErs)sd0K<@*_$G?@Q=B|lOQSi28R&##dT#wPNytiQQ<wxOCK^vaNPdnl`ge?L|3~Or$K*QsDT!Zku_{)N;fByX?>PrK>syzlW+5JXW?tG6^s;{#wAl?BuEie84m8M(DGN0^mT+wqErWbTB+!jhs>7I#9o(p$>@>R|-Dj5)HGum%UrQ$V>nJ=`3m~d{lLFzu6Y8tw%Do9N0$cZ6nnw@5CbEo}sjimQ@Uz=yHM%G6dmF9yp$9p|F&F{5A(q&~g;FxJ{h>ojLGDPPKbxMuSrLEgTV`Ly2|@fQpd-2e_sYa8FEMkv1uPjixV0kTPV$H%3Y(@-?Bnk@YJ?!PhuwjRrl!&{B$6hq)}!oM%mFwCcaGh}gT%5@L4dkC65cC%*6hb#MSeHITjl1#;N1NjJpQz<OqC3k^WQjz!~_9FyPQ-_fFNQH21nL5e!<IE(vv`;#qoo+eV6D?nYdqJeXwQ>I@17zged?Ig|mf4j&-OQu)XgEW@H?SAK<Olxs$B%2&{uF(`$v*FT!(`6c2d6S~9L6^&01k!++~0Sw@lsAm^!pW>rvgv8ZOBT*8PDN6WTdViUC7-lWk?6T+ug?JPA<ds)zm>469R&MLIrCy%7E2+}3;&6Wt1@j^%mlJ4lKf}O6igdp(nEF+s0OK}-VYwkssC;c~CkA|}k^0~IVsp`kTxkAuek|e@7^r`eMIbrr#>ji6cn-n>;^{?zVQ%M@5jY=Dy<KVwaDB4uQU>rn-U^2}n9NoX8=!WmO$2<H?uppa)9mIjfLX>wx#JP3q3__d<fXnh<fq>-2g8A;#@S5)p=8Ila$Y5jw_+H87=O?g|8z1-JVkak>AGwyCN4;$|A`F7LX$nQd2k>+$u-2q4ZuNHuxWP1ch8Z!-)O@p?bO0zf*ZxsEuWU_y@^UV4ug5SMC-Fc|Ze)9H<;Xh6awot4uK5}cJcr<<V$nq=2fiLzRSzqdAy!{Yt2!YokD}~Njll;xv$uNPBy(`uz4EWA7W3++Nslc(xxq?M##puPsle0LETUqLlr1x8cIi^&$On1<>Ja()_CDVu(fvz*)Z<8OdgcU9qlfbgFH?^~eNd=+a>rVwr^3Fip9v+je=*|`pXY{gz$LAz^WU4HpDd7-np%D0L94pfuiWH%R(CAcTv$Fju)qNg*TFDfmIs@&!LlB^j|`=p0&kAk|7~`5E@U51TM8KhZP`BWs7NnC4kU)+oXGD}y<HpMzRCZQn`$YU64jG1*Se^&EiVi;H_GhDQ2{NdUm~j791@zny+vapOz5Kgk=f{YUsxiE3&)H-f29yI{5CwZXuunAhrL>CYbgURl`#V&I1<u9H%cZ>;Sg-yj3X%kUbn=zyK_nf3p8_ro5@rJ0gPVE@d?6@s4Wt0@Qm_?S}yCU?VPSZwt&!fZc5k~*3*ue1z|zH{h<M!RDV)^;Z1355uI9c?Bwbg4CM^zsONb;iV{ah)4ZrN34lW1Rs_lk?>Qy!)xKn%#d>m&h@`UOpQDHphunD1^<rEkO#*L54NmcT64!G@J;MhfMKwCfxNs_ryQmn+f+Z`-JwY_UO@CcQ;*T1qk*R8vtGcey@vrOrrqV~jp@>~5d&*j{bJhf;!33w=5O(qYf?``ARG@8YM=Lk+NZ>0)z1%rvlG#D@H-H?=gWD<pYey$FvwssC^0gm_LMZ5|f%scZbelr@-bP8Y!=scKK<#t&rP*Tv_)U+LfD%~66FMGVzfH$K5<X0Ts_cazlBR873c;@0!DLMCq$qknfKH!6-oFt=Mk^-MWy?^1<lQimG<yS;vW&O3;NGe)JqSCT298Mko(cRh$U|$vMcN><aHr4fNW%;Qg9BW4>+oj!uP-j9l$SgdC9n_53yB|jq^nzGE3H5~LE__BhasWU3T@9?k_>%&T`B$7RS2IN3^ZX2iF>f8#d^(Jpi4$)sM5L5Tkd-X5w^jGCi~dCx%b03z3$iIkaW_e732MdWTp?ZV%oj|xoT$LBuscAB$|0VaZir5R$6HMe9I!Sg}ep?I#D+f5^V-&)6f&iGhJX{JQSO2W%0t8VC#Q^Ape3<N?boIc7cr)vA$-XoL6G|ka1C4B6k?~Jd}G9ngNR}@*2$OURX(w0n<SE?bQLc;0%GpYbZ%L`TxwXbrTmP8pHdY;6%seUA|;<Y6#m{m~jpc-usZW5n|`=HJsOon_eKKU@8l!rG}FP3@GXos$KnXSK&|9$kiU(K_d61+;!5nSBYG6J=sW;d3qgro9Ce;#vq>1ftJDubY$8~i48s-3UJ|h5;l-~gI(_eK^vvEsbyxnAQk)`K@4RsrtwFhi!b#NypG~EhGTjDJ|#(Qyr`aOS~CUr(FtB`;Hyhq5D=&<U_*SvB-Avt5mdD$p;!=pPA)=ANDAcW2c<X(Ai!6nX%SNKW9R3i2$FUf3JByPK%N>5Y5YzHS^llf4$_+tZex+8y%pgxcWErt2<?n&Th7*iMJNerfmFg=QoUjWXyD8Z4m2q%0W3sH+eF==UaNHeFY~sXYklZ`+Xr&5#B0BUU>{h2Q#wss1Qt7}ma!oHhqM-x|04o=d!R4Qd_Mgk@CJph;hyQm)rEb2!CH)tcs`~ZfZbWG8B5?diLbZ@+B9m$hJ%`475p?4o$h?1Vzj*~(dWBa2XV^^%-Y*JY*=bL=MYuWLAlGCYR^n~a|nN~_^y;iBqo0z7cXo$`DKCMOGkBN4$%^fJ7R`F{h$j=fyfMd6YzdQV6^@QMeulmGGSqX<!LLFfH69#o6KW&>wPP}#4U0loFuCMY)697Y*}o4#96^Qh(Yb<z?VXz*q2{3VYS1PAJBs?be#!xA3ad6u@Uk;DKO->Bg*bH2rjU=^WVdBl8Z=xH2O|#FC!`I3>;OT+Y&DfD0RNgx|roEK<U@%S(tJ<uM6a;IEM*r-%*oNVtXS*bd2Ch5rY`F{EDUZBZ7xUpXK0z1>_Wss=TsKAxA|#Qcm8>WKr!KM&P*+6u|eDL{36SA3E6Ok47FOTT@#;=r+}9C(;4JuX_Z>ww2HXJ;&okuirYo*5R+EF#{Mt+fYdjbF7Amhp(8+c3Aj)nRE+R^RLMSOJJ1(8Vb3b92!TgNb-F9zv!4NIX1X+G~k*75nLRw!`^`>OxBUR6A7#tJeC~^_0uo77`qnw&)`j=rFXP4!sURX$7u*Q-1DMU!a$iCbfCSmB?VJjS!VHS!Y!7{1sjuyk&VH~aOb)DSm$64ZrLMuI74I}oz|a-E)A(eBw*Utv`_P67d<>Hra2UhF6cTzTN6QW4S2IIJ9{tubc_?z&$J{j-CX`0r^&w(aEh+&t^`Y~J_F9H6!nPfGH98lTwdAU*F4H}s{MekHo?XK1R!fK=i;u$kyoA~wBQH02_dYU3Dua}mz&b#LDT%08!Xk8_pjg}yY#OVIaHiDfHcsL$Y_~~x)rF|+TN*ddSbV@0Auqu{M;yOx*}_}q6}_OM=u|5=B7to#pq+ZynWZlMq<OQPI*AIjMTqMa$rrdxzbrba`sKOW@Hm9ah(nZTk}vJs?aLw*|NK*txEsPaMd%JPUBjDitOO>^XX@D32X}s&lS+}fIF#``?7bdTkXTOk>bv6=^8vr#*if@T%B$D<mu6-!VJFRotc(&Lmwxn^bh8rQlB4$P_<-7CF!Hh{;U!n_4A_HkKcn6AfWaNfHXR2?0IB=Yy(>Dd?WX6!~^0Vf0^{H=2f)oYDt7=%m|cAtd3ka012mw{!o$^G@hT3-2sf}%}=6hYXD@n7{R!Z2CLnc5iAyFiZRn!{R;z*)duY;J(V^OyZ(JTyUoL`l(h#+k(j*O9JFsp8&1#ZWddt^Q?b}`)?|-@#C7R4P}NzQ`;x-6q~&1#yxZbcdMZ)0q%ff{dHF;zAj{VSMFhXYI)ex%z$y{9U0AANpxM<*3B3Fv>ywEq{IywRKc+qew7Yji3MNJ=M->G%{Hq^7Vpj@nDYTuE3*vyQF%vNg(kgD$?+N%0PdQZ6g_;5LK09Grko+;<3r{S@TJ@CQ#Vc(K9tbjB`i&HWFPn#-zm9=#{sL4U&6t5Wz5j8+66kV8*hz9>A2sUJ@CY9ml6r`h0@}NaGI+-baqpHW?;hlVFE`Q_v+-I>%T3YAgPP?cJ%XA^i<P)A6u@;G;iE+8o$0Je#-~>y4?y2Fr?7`JC^kM3Lf%vji8Pq{galv(G~&b@eE1)=CT7NUB9_wOl}=k3e*sq=9ssnDV9~**8D69#-6RJEmRa7`I~oJ)=)i6&V21X60|=pn3X+T32bQ(~8<?73V*_UbeJ6=qHTxw*&x83X5uRdM@pK|WovzjdtJ#_SGdXKf8|MV<o1y7v22t$*7%Uh*w*`ah?{Vr-=rXc!M|>#wC{LPoF;wpge6>apcsVMtA&Kcvh9}6D#p)}0ecO6Ge;b+=@HR#`^;9{~j*AnS$3*-4^wMqF{m0D_nT-Af4%HYB@swjMGzG#b<to_B!-v<zXbOy&_kHr!^uPB;MBxl=U4H!>!R$o{rAYdQxNup}HP>(Qpe24S^B`_8dxG{&CU0=4z(K7&+%Jin`gK8fez8~H$@PT-MifG5F4}1s`rViMAkDVjeJkD0qtZZIk#LwmntBK0tU(UYudMyQX_#QlFNM9H@yCR6J-r<atOCtRqr3_qd_^qwQ}05T>*)El1vak3(FmKEeU4@fh)Bq+3q7N%6^zssEM}iVTQTwxNjL781>3LI+D+)@YbcjjRx7^1g&~36bzGEGaBG|&z)N;tfK2BDx4{I4KH=#0p{`b5?#*=a&(^#7OB_a&-&Gl{!>YOOd6Ow=u7wpTam8_*1o098e4b+^kR!lMdu@X~+myHsXcO$UZ<&rj0AOa9M+XM_j)Ovj48lnBFwHm=;>!VwnGH@JD)WwPEqg#^B?D^fx%bfJFhost!`K83NT8|8imQGzoGtfah}j02hptj5;+*I*nqWFl<g&g=A}Bp;`=mq2${`v%gu@|ZG&(5l{hqp?MejL|DDg5ORt=KFOwFyS0%o=*R?oF}(-opQF+r_ldwWHvqCW$rwB*Ftf}zzm8#cC`eR7^M(;;KOb}dEIYY+e?{L#Ylzss;>rjyJ>8qH9me%Cx<4-i(EeMeZtH-egOlci^Sv{Gj#dXkEtb0N`!-0kwnvcP7nTz$A+p|S9C2+}Lv=~w1#t==~KpFKcnDhT;=SnwYV#33JG*=>Me8?3()CWd9V7o5d<)HF(v`mqnN#<fJTfXXwJ_lyqiL_h$L?N=VsQK!r1#ucCOM~lT0*#W!Dx?_6Fum@Uem{B0W4+^=Vz2(#4a2veU{|#>)Z<jKqY$*%(Qtd4vZdoA`dU5ra*rJg!FngdwP#ye_Jq9h$5qc812}k`4Nv{c_?Re~prWga_u=)F@(PEO6*$BF7_p@JB`V7|I4{HPy>kK*r(JU%5*3<UXIyk;)D1n9miDhr8Ro=NdneVgql5rp#{rop#ZJwwvQP9_C(pZ>)>}>#bAB?T(M5fJiX1GXkzKLHvUG#l1Z!R@}hd<0;VedqzDLAigXRFQ_jP`x5@MZ9c0U(K}Y8`5VWs<xveS+ZR<<e53fGxB^WOQK8kcYd_<|?Lk2hjON^e-oeeMd-jsnnT=89l#dI2~)itmDNRNW?S8^0SmpzVjQ{U^K1Jr;<qxS+`%9u+C$0V196a)AmwrP~cr-_(IWeVlAF6!2MI^xsb%1uDT&fz&6+6uOxvr>+%ygA^ntV?~0N9ltrMD`0*lJmsK@+H}Z-m7pokghNzW9(kRWNqSoRvn4hK;+Ns5v4tZv*aBB8@hSZQIKjOBq;TQXJ6Tzn|N3BQ|ZxZU^k5kw6eS>ur)|(;f^`q^j13B=y#%JM)W7xVwec>;({S%?l|H~R)h4I*wimpTr+Hzpl8hGZp#!G8Ah}f%q$Q<FYB<k0t3|o|oZ5k~#tvS3+;QaW|v~2QmsR>3$T&CixH|mivg|OgH^6EStAjX^f_*}jYt5xYcaUAH|!c6a7<lL(vY|7}I(Ad$Zk+7FuTFjxnOQl!04(8$Do@U>f`v}9?AywBCR$3kyVdPKa%I~t7p`oKd9@Fi0BG<vL_0{iXw2|P~x-geqElNRq9U`nef9~rt4rV}TOKPDDnchjF>7{}{5EHWwJ#jc%@G(6Rm_(Eop*JMPyR->4+{yE^4cE5{fUg~l`8J8=Xqu>tKU~hWrE@U$r)O83_fzQ)ZhDsv!aC;U6FBD{UBUn*gK!A6R$^}Wb9M}4JbZE{cA<vftM!~VK#2cQ<w%1H!G|@yEPt^p9+BwA4(Y}NOG6j<v2<JhFRMVydVP@q*UwQpHY@AgCFWbUS!WE_rJ$i&RO;N+EKgGwoav}2$aF+d45>S4Nd*~E_8zHus6M_qw4uY|(hfMI;{tqo^rl|zSEll1Y;gfVqnZI6d4k?d#N&Tp@$zf@bPCzQQA#F$3ZTlk<qUa;9#Cq_MAe^8iP<R=arWHjdSCwvb*hZNM1o)pn6n(=ej=&MZQ~e^_QCW-ia^@`WwJ{Bv^8Rq=CGo`UiV>-W>-##CpB5dhHSsR;BGKwriz%lTIy8Xf^(Ee)or=|^Bj8Gq>jZnJ)@+5Ihj}Jh78$%m_E>8yDr1fG+>_vsQ|OjV(g;q%Q7GF$aTt8M8AJS8aK8^bvZRm*`QnL?`D+AY$rvd79)?bVI{8$x517mQUoY1__F!HMo?zYrjg+~*1yVf9Sea;^wg_m{24A!BDqN%hOV8g7I7et-)<)uQ(G215~H$at!`D@QJ)InirO@NP`TcxC2+geQ}{@Sl4yyVb7Uqir>A*67~}RS9_yzf>TvccB=!XsZ4M(!^<%zJ@F9mcM-UhlJE%Ur23N|Y*4M%`7e^e$$k@|t?*<WYrcJlJ$zpftZ(bn-#;voScC4nY2J!e9Tp&7NZ;I|@xr-Zn`m+NaFmcn8`dSc5!}tfqe^zexi0h6qmo*X4I4@!(d$7HfeF>@%R@pyA1q~NBx_m}4wolc!iQLAl(N=kqC7(I2PM%{bTVQokN{1S%x-sJ<8=*wt@OU`A@_12Q9uF;q&EpE=Xy`;8EG=15WstE|mqy8x74M{a^-prSF-se{Gah3UUt$(7Cim{352-u+3{AzXd2M3ZN!lX$QfnH?$xZ8NC$rNjUf95Hj>n@MzBu`3bHw8{r-e;E@Z>kL)}%oLmD-aG^jPJVA43!cdGT}Cg0K^GbUMUg^vAnPKMP*Wy_5mkBzw&8p2T1)X1LLFTt}NW>(lo)Cw~nzUq6~7$1sufVwn~jmg=YIWP-eSO7quK`yoK$0MeG5y;|8S%-M@HYgEl%HXj$`n{LeB_E^(fuyqQSTeU<i?}-!Fj^QISM(U&K3Vcfc%@+`88MDj>xi3x_9GCxBkdQvEosb;fu9@#IB<Kg5@wy<EQ}YPHOD%Rmc&q()``;(pk*=!7@?qPB6K2&;T07TWuo>9Z1Cw+sR&an;w@t&ljRO)^U7W8-U+6l68#682qQMm(D}q5_hEZ)Y<X`OvT7DUtHWhQ5mKVS8xg&sHbqOr&|C^y<P^$oVEEuUGV=mm#g4ck-TWPjz1t8j}vr(O9Jjp~TE&#^&#;(0JwYxUw?7sb0E|`?`Bz@6RA_M4jw}RF<gI&lg8o{&e<Tq!)g28+HCbo7fTru=5wKBMEIWblWPCdX(MjZI}#x;!st^cWu`L1U%sTdhY2dy|`>`dno=>R}O&3Ql~{%?x<Hz6@qJ?<Ie-GC+c0+mTR&jO|}y6uUXrC2Q`Svc<FgkZr0`lYCn{?ZO(J+B48o;`yXZ02il&O4Vb!QCsbsbG@D2;A4zg^DdC${>mq$mA8{RR{vTEri(CCYJ&k=u*lqE6kOUB|lR%FSm0UMTc3C58kKOL7LBT3)Y4{?o{qBKY71!eYPs4;g%d?XetD=QnuP8SuOO*nP)7(0SjQXHL|<vQ&b31{(<dQDZ+lh626j|X8PHT0bTv<Y`nL$nMmj5PyKs93s&}iWQ<Pls*RXl?^*G-cZn4?GJb#`qK6X~@L=Vt<sZi6^36MY6$VRrZ~3ERpa)Q%Kw8Ay1`SK1NmO95_ws|uMz3p)F)vYuDSk7fTSbh^KOp3KBGQl>QEcSpZNQoqvDYiFgEK#Y2o_>ufOSjrnxdUp)C$~{WpJXoN8ybybRt@>H|d#3lLMFAR6?6|YZU>vti%DGk-9QPl1~Uq2<3Si;T-5dEca5ye2cjk7y<m!&&ttca#t1)=UW-lCF7P;byI#qd02pS@PibFawhu4;0b#)So-{?$I!4fCA^eI$6{b0IJunSq&6U%q#I0HP=k|E7VDctYg@*(_m`_eYS?PsTf$cdwWW>+-yE-mQl*gj6I*}dYr(K7{vB&#Me{dD-@x;DNlL^Ji$C6Ojmxf{WOorYXjRbl!^5*udINp!y$}L#BakDlo&6FZo3*KfXMIA6Rm0O3hHk3bqp1)Q{E~CI+PWE<P0)bc`<RZ{0||d7;bn^zGY)$EZHa;a#ezU~?^fz^KYW)?y!6v@o7hP39jUlV4z!d29Qa9RhQ%H~@8SJ>O|wSH{1~L9U3#e`nu!gm66)(Jv3MzaDyqWqRrb9o@p~8gy=ikfGX7dckqMN{ViveZ#t9nSIZ~^xJAFQgW^mODkN2m0N0wO%Poa9HIQ~Ht`)UY9HmPz7D}tV$n5fCLmWy1-H>2g_K&Rc*syQ9^x_%M-1}a<0cI>7a-_HPNF*U`iNQ-Q>V{kA;3Jld;4NzW@^h$F%&gSG}Fp`JwQ_qF)TVTbqihE7#6(!^2Bp|_2MUwzLScY!It3l_UpU`u5bY7jV!kzn3p>Mg2Lb*4r)xGugY)@-<@FI@DGZ|h(bXMJtN=<@rW1|gyg{q9<)+@F<+)CN8B1*NpE9hp#CK8S3**73T%J#+l%B@`BxsJ4flTf{$>7G=XX6Cor8qJ;n0B<3n^al3u!8mBkjBPk5{S;+1M%>X;-hp{K_d#fpKV?*>2d;b=s*yp*4typW^z(*9$CO?}`Vi;a2!bpnAt?mV*O3PqcuW;R21*XXFUsV37=c5kNUG|_tYsfs7NHs0UEx*yJhWj1){AQ>&se$0iKD2T4NtmRfjA!f^@aDG8;SIy*9y7!s@d>QM9CeA2}MWl=bONFgsU6CfLtw=9w<A~A~L$czyT~GdfF$V2r?@UK8#%Rn_=$nCtwcuw<7MLt*JyokosPYgasw{3Km!_7)<eZTSU24?U15%#}2Vy#MYov4et<*1Bv7x3ctey$`^6mnkOfZ5MA12sO5qMCCDc5;=PNsrT3M3(e-W6=E%3!1DU@NQk1iFm!EazM!*ALsE9vKmMSU_Lws5FXTYQ|hFCI+?!epe3NgG8TNUjpU{|oSf?FUWxYG}718iKwk01`*y3jakoEcQiO#|TA?)<AR#D8Op<pbg538+Q9Z!neu_&giDhSa6vFgLdGzhl<ZP$o%;4BlAOv?_DqbcT?t=^p^>r>0JOeQ*CgKN>^17pbgZ3x}9Ixs~n**hI1EQ6<+(W~$|~DqD+bsuc7p%|-FWgQ~zI0$|P$W{NoYL}D?6>3bPQ?feQyJ%d{><~SCQPB~J6XgiQcz2Fgxc_F3r@+JHG->xRmVzsT-QWV=0&87=|S-HlBy?940qU{QJL7v-J5X*-Ei>Bp73^DK2pfz|;(O6`3>68{{bYnO*C`ZNS(E^T%3cVp;zfvG$4ca7FExb)3X~Y0b{U6i#7!u1v?HQxYMjEmaaZew!q7v}-D;Ssx!%r$_W`2x3&;`Kwi*J=3$%qpf^W(Ag%!Xh=K&%5&R6bcBC-JUBZhah?&ElIBH<wjLZ!fj{vI9LQ4K;s`erw0phB<JFVlyjPqw9;tKS~GCw=ELC<u~ysZD~mA5pD5@rrpZFH_v)(?&(J%ff$yTa<nK0YcN&z7O-&8jEm%=VdREn63x&PQo3F;`#21|$PS~`>#7P{0%}syOrafs`W`hLvq7g9qbaiOPE-rDWm+VrfRq~u&VcN^A|b96V6M^_S^3{MC$=V7C2TR=azH3ZnVo)-P02!usVxUtnQIIRYWBN#NXIxNP!KI|1lVj7R-VJB7SVZDCia@44}yM_bMjTTv>kCR)}A{7hy&eeSb9KdEE7N7MbVeVz1|UZm>ecxau6!&IT(`>evEQ)xYK6>cyKbMTdUo!zpD{AgKIqbcBpv3>%0@PC0M-8e++#96KBLDR9DNwwtw@g?p{*-w<NEA8+Rszf7kznZWr_OvTN3Jsyz9?@K;*CP)B|0xnMZQ+1&hSHMzQuz88v~5qlwASdHat|A*s8{%}IaVL*(dJR-Oj0<X{)L@@p-%(JrF$1+Kl?KgDJyo&F(Gb`}nA^wR6I4eZ0Wc?7|*a)fU5D4u9s{=!btY_{B;)FId61BUb^87Mn979AAbWTV<D-^L9U91+tf(s^`vBvz3aF0(fhkhfagNzyIf@dHtDwNkto;as4`YDOni__92N40@jw%n#Nl5R-z94130>5-KyA#EfegWD!4Q)}0zV=o&T@q2BGDTQaH5|nV9A`bGQN%I}hzT}le-$T@X<s7ABKpihlD;2spKUXrB=fA4Y+|Gq6Je~pbE2TX9tED`SL({w#kUUOIo_Lroc5ISqE_2-3ZpC@QYc2lyq@8u$zg8a!*HnT#JFo?*?bs;l6jy!^fv)QirCeg{%i$yAl)6_%kU~Y~PEpR585gKSm$kSwz_0MSWJPdgOnR1wkepFsqps&6F20eL;Y%;c6h#bTTEqN`kCIN~_xWuVzJ7U<irJV>cD$)wKD_KBq*@HX>$IuyyJUufp9&>Lr!sATXDl_8JliF|@lZsPwH|gU(<=iHY&>NHf<8>!18FQ`U@5*8cM09r#TZ^rv3To?MSX+^{=kG+7+sg(2v}&qZC^`APiAg+i`8Vx^C5Uh_AZOJqTP18qs+R}^5OFc%7U#rp7^`l1xwzsgrqyj{%&6HDXh~wxzcrl0j`oUMMPc$_A+x~F(WeTOTn1dq&<5m1}bNJ@E;>+wviITp1`azL{gWY_&B<V-6G}cS%k=5xyR|I-Qo_U40}wBI)dFz^={qVkSa4^i$ofdfV=k55sPOSK&WOA)6a+^zP;0$-09B6T^_1J`K_&8-4quwRHN6NACpUzU%<d@X=j)5h)g(<Gg_!SE(@9m{x;cL6j_F6Y{iSPxgnYF{L6<NbX<K1M575rkmrVmPqfKRA?j}sJk@H|%_=DUVS`(kRXNhaO72A4A%wO{+SrIK@^aPvpXQj=4idF<^!qiIO-FtC{0i-jKJu&5XA6%>KxP|{m#Os3e*^amWauD%Fsd6vXr;DCGT2^;iN<gf>gTBBB!GFhN4}*P#uZ#3CL-vPryv%!p1*Sp0!5PnQf-Z7phK*Q+0#Vsq5zPJVJ?e%BXCwDN~-*a=j31+grMuoP*sW~I~<y6xFaU<>U$LG8%iCij?gR+KF32bwf32<4DOM5t{$A*IAzj~CZJL%S!ZCZS%QtBmHUg2t2PFxcxAU*a~PU}l2Z=_8PlBDLg)IXdkjaG%nyuE$_O*SGZ*}eb^*P_@887_aN?(aghp1~IWReXsFF=9*mT9DVL}SP2#0hr1d#bZ9#?b8!mH|iN8`JnN)HT7cd7VGoR^^-N#({fGRh~odc%s&u7#Kji1B66@TK87#RJKXiKqf0fh)q^T%}4ovjZdt+JO;y>Vc4D%q=pBYwS=nuLH!1K~Lic8F_r&OiO+Keuz33oL@VZjDJp75QL>>H<4`%U<2Vye_%PrCZYWaU53wh)&K$hih^CWlzcw12eK7U<7s6`$9xVF^>dwEr7Bot!Mk};)N9@=uirv($2icN?Z|-<c?(m8`LP?0|E-AQeX&7&LA(A!II#W{q1jS}>u=$nfZ`t9OW$9DIfYSae!$U%Vm3(1bBXfl7J--*UCX=O=^oZ5IzC@*=twMv${!$H7{dOGf)%e1NP!PUpZ?JHVkxQyl1%vIQ+2!Iq$||n&G}ZCIs)65k@h{*;V9NBZeF|-#v7<BNmvphW>>+X{Sd$)SUKtHimNd*c+jAssf$<~=Z{rqdvfbe(ea?vpy!DBp>bwBUyI-i^uG>v$^iv^y?>-gjSFcBX@j5H<DRl#yz$sfOwY#5l|3!IYScoBl30(tk5qopP;_c}4QP&!vWYc)hJu<7g-BE+^NF(x-?YInAyPFC(6zteS(6rfizVwEMDTEl`U^^&+M(898yx5eu$^%HdqxpyRrV&|uKLGW)1oW<6r+XBw#__an;tQ$ID9GwwF5*kd^kxqU@h%?bx^T0zC(_tLCA}oOVcLjB4E;<ERT=2%%JMg4|G^)OhSOV&`k(g_nl(o$`H8QL3c;Nac8>t;HgkwH6vy2En_qmi{fX!XGmwlRF#EHC>>HO(0fCx#}|Vm<SOYsL;00>s2$iiA@N6%qKNYrzxF;AK_7!g?~kw)o5gxuHI?f-4OR%gG*1JWI^VeZRq^Cv^JbnQibIHID{W8C-9Fi1Lh;Srx*e}PJSnZno?fOTrgh2J9=<G@3#k^{&%PMvGJGuf8cG0?>+~X(NO@odQ+ya=8p+PQz_BP8&GgZOpZg1a9k%m6i8*K;d(kUg%o8)_o{9BH>q3?EpO<1vS6|nqn8}0iJ6VG<<OGb>2+;p!tq_~HLXK!id)*K-Uo}y*FrW&OSrAs6|GF7S&YQiLs!io4NrFXE^*Yu;))l+vQ!on#DT92hhuW{MfiCU)=sI^2rWlurpC*bbG3WFy&fpBZooLo5#rv@)f<r2#oR&#00b98piZ}10H?o839xyd@81c}XqSkK)R{_UiU4UwZ-UAkTNWCi4h|n351%`>dlszoXzU_Pm^PJh@3B}(%uE);}3AITU+#UBlcoTe>g(BnGC^8~LjJ8CYu*aN_R4_rA8Letgmozt!k$p9|X5Kmd?N}hy>u}vMFpTNlPN{5w#)i&6=}SwJg>-Jiw4^eQM1#<2NN%Gb4S@L>E@e@xw_Du`yjlFWm;sp0eLt{fG=ePNwLV0IREr08L}h<0_CgAUsUh6j0q6D=Gt2piI?l123A4&i**@=!u*B_VdM&+Hc+7$zbx;hm0;?H-Zka<Mjco&+yB$5I^-#t5e=l%`vy^M;{i9Vdu%VDA00a*J^ZpGsOEx*8MhRT!w{UiUnCW5+&+p>t_<W^DdR$ZOjFak`1%dcjuei)%7@jT*Md1l%(tWAKRMll3dTg}T&lk#l0(@^|%m;&X;4LI%V>)@RTuDw5?tvGNx7x?(2QTI~#!4!t3;_w(?h?UsC8vl=%{0CBUp$K*$I!w7s&Gzplf?=4SgBR<s?<WeyL{%LY2{iBlgRwC6%-fa&%Y8+LW?}pvkw_nPxe7m+eaMr9tcVLfQ4o-GZUs(g^R0_vqr*m83Dw+Uh%;=cm9pR^h)Pp=VXoX{2zcAfvfvy!poWYz(iD`=DI=wyfS@B3S9snhf2I#N5i+qM_hGtcjg3B`5VITrHvzF-=@I8mzTB%u}IMX7gJG>04*M2JT6O_ZmM`DSLVDZ5h+BMBZ47|b&v95wT$#A?WQ{f>Bz|TXVel(`q?ZKWoK6KWnxoD#ckr@XruV$Hw`5^apKp(wcVDL>k&E0qntzU&T?Z+I@`!(&ANT@q|jkZsz&hQO2xYAL55&ZvI~vIgwPNUgke0a@!Mf6*WrvsJ$&V$F)H3&s;_<8z45?&$oL1P#B>u)X6R%)YZncRgWL1>xXe7eMTJsn5amh*x_diFtHo}Ou>++`oR&kEfqAb&&B1w3WajP>;zB|+RKtwF`gw3Gh>in2SUQgbp&xsk4Wz)3ESWweje*2IJg1Z30xx-z_}Ixm_@=_2!E;Im$};ewDrsYjnMOE-lhF=wE>;a!rUb+};=gCIBpPQhu;GS2-tnXur}!R@CVuQ`OwShZvNyI+Jp>MG-u2K1&P@_)RtWg=@n;ZsUdrH;du9^NElxKomKCbyxok%cYvAEuSz3_kWODXc<73vQz@tpZ2kAg`1eJg_o^P1%1;JuQ*O#3`jdmQ!N{p|U<-Y5#VH}0wROJdR+cRNu>?%@^o2e}mc*|<*DiqO%l^t`rSOK|V`|-2iGO6_mc$6gzo;8vUfPqFTh!4hjVD{3uMpXN1v1^kLzT|(j@bG-bb`tp>R<=VElRMx9hOhos&ucT6xgJv0TvieSJ@uC}Fl2$x4w!YH)nJ9>0*GG|zdI)&^Z-rZ!j}-75+(rPeaFcQH<fAFV$BPod2OgZ>Teo1)?lk)PREsg7}&V}oQ!I;Vb2At>`)GwL#A1VE<Q#>m`VqQ>NeG_X=`S|KsI$S2dQJZJTaP0_?F@LslrxM;3?gq&s?9I$O1tIxf2=bTZGsqFGRmFjBq5_BP`MqiLe2x53sUlph6A)@!%nVn0*sIXsos`49b<kAPj@jTZ26UQ4@KyY>AGo<ZCRW{ymfH_S&?-q+D24chKpcQQ_JMCz_P}EUQmH&DcI1I!mt{W)Z8;b6V=MiqRbyEVxc>Csk~-D+b*_>xzkdj?Z$%06KAC0mZCuOGktQ=&b8BivUe4fCnIP&u66r0S{N%VAbH<gG>}<m5+C4!v&pWVFy$jVWZDrF<Vun!Lu3me~-@310q1W)PH-~K+Jh&=)fe1xuNTfKFRw(`RE;*<Rx<ZA<*JRe)+g1=pgQrqoxy6o%V?x?u5gdxANJy-t9YzrL7HES0ac!KQjbmY1n~S%^-SF8$@ou(2mbBhhHR6)}s&S8T4fH_`(;<Dz)wr5tn~9l0;8~cSOR7I9E!TYerm6i9(Gic7f9q^+(e(|82bY%<fZBV(S1q8qkA&&tn{dO3<Rc5iNNf=6sVkwr(ZdI9cY<*_a(MW+Fbfxjp<NIC7;A>i!5YfepCtMBO);Fy5bwih#?ccelqepE89?MFpHTJ~$15M}M&E(xhqnCe1ibplW+Kq8__6+@Kf2eO)OWH9g{c4f!j6?6KS&zKNeX<VD2KLppfRfkCKNaitUiFZibC;3G>4WCg)izS+587nQW^=EDrc-Si)<AdC>#2QbHpwUj8rWrhQK`Vd^wKM@J0j8w6kF6_5hnj8itw41k!xq5}adlmouG0GmeLqEHrIj9vuO7(LCu46U99A#d1%-->v4#cL2uL91?8~`Z8tOo!ggr*Ka4i9YA=H3SV7KkT|THvEYA=V`TF)eL~#f?9@$y8;(shLg{tDxydA*7P_r%kYwPax-p-A1}ygAzj;Z3@tQ^#qM(sVuwpBT=VMwJaw0T#$7)l>}vjs3T@-RUOcv3(XK(fx8SY9Yn0vA!cXV#WO~5FhW5-52r8p9fwIyLtRZWn-0U0ch@S^Gw6xekRVF5I0jj*g<S>mgxzLXB8e#S@vnlN{F^Vktxu|L@XBMJAA`ULN9em?y*i=8&c5b_GAi2wtCb-^%oNFrAm)R`cI>VFy3M`T4lgGRRK%$rx?*aYbR^^}ox58%ck1GzJ$3FJZx~juhN|2vpr~~d@w58()I>2h5&!XlmIqCWak)@@nyhwBvkYy!e-<KQz=r=^hyHVc7!wi3WX8A1`h5wUj3c!P5{M-5MzOpm<b0@zi!dkU6t;zy3o>C~Rv?N7h#645hznvG{J!s2(c0NUP!(2aW`Y|fM4i<Xsb-7)BwKQOaSP3$QNjxeu&N+%Nf~_pn%r*?heXnrQ&?dGLavZBRM%NO?z8HH#g75#A}TeR)D$%SG<Q6v<VF|Dp^V$N5yK;>wkEQiOEMbVBUI>FG$AH*YBNhgM9u<MzVi_6TGtqGgP=#@TIkE<m1yJ}uqdO4rc}tmz{m_xu+?ch62~|dmE!=ZZ=fS-?uOA1#tS#f3jH)1P}YF$Liv`7fge~#L?v^Xj*+N5tdiok{F(32F*unvoOpFW46K1*xTQjj(sMrWExPauupZ=x$qFEh1{hz_WHL)z$^jq>r!V^n?XH@nQ?3MKyb?hz5aqkgSMQd}os;n-i-WsNS))p~a@e*$AdV&_DX43IP%VMys#y4_E8WBAD4=i#zu~~pFM_QFtbKs{rZGW$;`-~*-_Vq<Svm=fqb%s=eDVtxzB;%f$4e4j(c5HzP?gnF2NY#e+7T7g#2m2S(+j8+hmNXq*Egk7HN-VCRRCPe%4WK#?8;eZfLc7@E83XX&^PD!ciTxv_UY>0Ls-2)b_nAN{#O0E*u5w>F^ZEkL>vNmBG~1e;dK~^oUi^nb4IStL`3R=GM)bprQ#N4d$2KMkPVY6TrJ$xroiW3*w0a5gz5w!A3HAvu`9bnVC@=|K6%y(-GW)5T5!YcK%r%mQ)=4(@N0U|KO6STw~V3dxU;Ew$;^Q~);b}C#SHlJ6aO-N<8<%w{d&Dz&hIDPq5`M0S8b&zQw9iRjaqZdPSp$`ZTXGho_o-;_Izoeu{oq;o;NKRfGJ$GEF}-PV(Wq#`M?N+V;V>kumaQe#cnsTFYUE8n3W7G|8#Q$2nfQ`Wy`6ej6BhT1moAhATWS>z2)+^+;CFVN$oB6#j4ylt|a}Ngf<=F<HY=7mkBJmLe@0fLQ)OJw5;T6$-GdeAE`g8#-BO%&uDcd!Ne<R^S`3V+Md)sd|1Kn#M#C&og7bjPcxo&KXC?Gu!GGm@@&0uHJnxAfB?O~DPRwOub8|SLBPgOW63kosXLd`jvQF<pHs#uJJ?OtKa~(qWXxu)knaG)>K>p*GBLYNAI}gkBP*1(3G1gGJ)&4oF_S)Nrr9_V^u#8`op)l70B=F2<MQ-$baFqI)iDS0f3fMdi41};_n$Rt6n+)|HGTg?PaHAdY>_P8xgF-O((YW<sPePCHdW)`lmnxDGz`v$&uoM9um*Z3hnfx{Gpf4AKf`j*zq`M<oJcqtdmI|!u3(Y)b-L42j;=?RRJC>Hky9$p<o3wAHoAp^gO--<HVGtg#5XsQV25kA>Kx9Kv*VLqYMw>@3=A&8!+5(yIgsmg4c@}jlXztxMog{k6s7HWAMTcXM~T9KsL4107nZ-Vjmw-y59l`o^8Bs$NHHttfz%Rfe<vsdG3Za7a9u@UK~@cI`tWcz2NEQzAkT0>(h&~2v5K~LEwd=$!U;W4oDH>@>pt=WmRTmmjhKy5V*JniZ^SG%(bbP9n(^{yR4tqvuLMR2PnQ&4|I18!pP$*WfU%%6px%xsz4#pfGXhJcczS@%G-+;FPztozK0k^FQ?M1_Z*?cjBgXg?A)+vWGw2X>*8#hoKpoxz-~q$|AP|aLdLP3+5%rn8NF1we+Sv5ucIV3)Q3)k_edp!etl@ZQkH0qa4~`@Ut=R2LubVHi&0G(BozuMj``G?`dPT{x6nD3Zo^8GyR(N5BF40?=29pytLy7WC6KD0+|MyA%WQulO>JutrAE8f}k^+-^RuWJUKb^fN$%!a-Qi!3}#^m-BaFm_TYxRMCg9tCQhxIfarC%|ZfE(e2XbcF^*5l|MK!8C~GJ@g**NZKtxx=-~PCcm0_+fnE0Z54fCn(h(_@javPQ!x{YP^uc4?17Zssh-^3Xl{W7B5P}(dp+Qv7}I?xU)k`cDtLrTWRHj2PIY>Zspl44|Y9{6f$SZ+iag|r{3r9R^N+D`PeJ{@O`&4#pT)GJt-6=DIzP^%H^Sy55s%)dABf+z62Y(QoA=0rgP_Fijw(qq_5bTG|%^C%9EYX4}W-T{mkbWJN+isKn*WJvtJ~|PU)?`%A>|nT54Q79$7MVuy=|3oLz1rhZHZVeC6e|tv=khZd0(jNpP#21VJhCJ?^V_Mke0YkK7=kZFTR@!3}PhfcDnH*=Y2Yc;>po(7}gn-;y#@a9{%oApF-?D%onaGNuHYDg0J0#Y_=>rfiE$8ExRe2?3r0#mHuJ7nSMpfTWmdmY1X=8xCiyxJjOM+Zu;w?ZDV}VF^p1kVI$3VN#Zs#RDw$Zn4+_83jmiOShhrs{jg*TcykGvb&sHOtBo%>V>vaL>IdQv_YPY7XUI%G;xd?Xazrt6eOO1w>cyRlu-K{M1y4$Uh-i;0n<`a?UG7`+%B+3>0Ih*CEk)Jx2aXq&S|GBrBYLoR@z3*6$4x=!8Q`5U6Ps0)j7cOvu-Zs>ErQCPXwMH#jK?I%uOP5_jx8mf)e?v6$Bs!v|tzk*|_0e=LC{*<ARMCtuLg^p5s6=3+3uNu_uWpY79f+u7=Y{C*@FkS@%{vyA|`y2#OH|Hd(gAEBdG${E6ug1Vx{nVcF7azk*IOHUYs-ch{?T*=Y*M!wHhF4mLqqXM#YX?CESP{_I`r*Q51Xe0B9o>8;qK|5sz`)r@I%jc<4Ft=QI;tucTE0TY~$5zdJd25e@Sk^umM;H2CAq_&rfl`yG!GS|cYcG{!WJ6QlDHpmXX`iIB$@G`gJ{IzNdb||j9le5&^Z!7Jxp(!9axn}(C8Oxai!S6bMr>(929+_6F0|$RY=1#xfjM*(qtU&h<M0nsB?10VPnW&ALABtjeUr^Fxg915Iox9G%f9ZFAz3h3NS3U35byi=SE3Vbko?A<+y_#ZbbN98n#-Cqn?7DW3ul-E_YsDIO_^Ykm|E1pb?mxC!`>T3gho@J^`gWAg5Sz6W7Gi=2A8;MWTJ7E-IFfb>W4}Y299v1dw7$h;5*yP(LMya~u;(y8F(piA<(MG2L6Jx#!amxqXedr{xuU&*k$_<UV0**l<!Z^6xVI>lSeY^P)jh$HjD_mC(Mzs){>2!(@1EF^#QB+3p{5E&M3LP^^{;KU;8{^2ktifeQI)WUL*(Q4dmU>Ol+Yuu*4J83cE5vSp;#|0(Tv_)4c1&b?mUowoep{dcjAj2z0PJkd%Ifo4e_RTrS_ODJgLpt`hP!Ld@rI!|0TJ_6k|KL_vA?@L9X@cZc0H5dZbIw@ngSPj?fa4nJQIAwL9X;VtpfBNEb_H0$sIX;;=9v#Iu|i&1jrCoNM1|Ji8hBOaJ_+x1w0Yke9wV({bLT8P9Gir>plpD(7-Cdegb~_<y^(j<JTLnHGOs$5zAXIF^&?wOsaB249WMbe_GV7TtZVdkj+w&`KbeyB%PjA!oXPG?_sXv;n7w`^GYOp6Au*dVf;R#;d&-&(`sNc2j$=XV*=7D~vjylNiQfHeeeAR$v}k&hL5C-p*ym;#s3N7T1d5`BRHO|2J;ET;Jj@QsVNbB(-KqN&PM7zZm{Zf2(z~mhE;n<1K%^wq9!Q>|}jTTRgvYmS=ZkQR~rKt$)@oqSmxtY%_;9yKNfht~qjSx#w8T5yzUN?P;bqd);+yrM@Rit9I8D|Gb)JTrGYEFvsQVc4xM%FPtLvPO7oyG71zPufKcs^fA`mD`L^Swpe6m(|5CHy+UO1m6Z5Q@FKNJozwOfqV4T2T*W*7B861E)v@y(+c#5=YL|=Lq{~^;gE?I~CQq(Y!^lmo?KqjROK0p>NEVo@&<<@h5`8R||Lc`R!!S9bXb&lcDLZs*5k*cNjj~he^EkSBm`eGK7O8C$^Op{s8Z*9KbY9Y>ylfY*AgA=w>7Z2fdSHiLTV%a7^Pqo2>m_ft*({lvsbcQ2vl3VKW+a2cgS*q)91#{Q?g<nIoH&6%35o;^NI@UJ#@caOKZcck0)Yai<uy%2l<bvZBDGZO?ozBfUAtZBt)4H{p6B82b+xv79(|23wzl)CyBw4$taP{8HKPFl06<UxlRy9*7LW(T;b1@>kqFcD1MD8Cvk=bh5?hihI$(4oPlbZWB9Z7<1kq1L6ixF+e}u~7jVL}pb#){H<@x}rs8tbpPLc(lNpsbqlIOU=KXpnwzQT`9Yfzxl68RjjPSWDqxxFHjWyq2A3x&Nm+!ytiL;HxYfoqcBqNnJc(<cnIX2r=Z4PZIzgmsuXUueqIxyDhTPTUIVXz2T6<~hNvD3Syn`N+o~9n=MD*;ZPVY&U6Q1v2o4r2?e0@5c;^r5pWPsHrEM{5G&G0!7@;0^#1|T4MVvXXbFQmuuILKuJ40F<$fa5|5cP(5{VIn9cnFED1;zayQk2neGnpl0!QJ|1;3nbuic^qRc(8V~1(x@^_+@lV<+O?0o+?S0ZB6kQot-DYJEmnypR;^Ma?JgTqemzmHXhX_u>x38$aN^}so<1xbIkQB6YxCA29B$F%IZQ|y$4kt86AMMiEWs52Vr3@%?7;&KK3c9_F_haoe1;XqHTraKk;3e+;Ud{%NuoK#&000KADaoNcoMhuG^#X>mmoq9rRFKI`0BgH?O;+<F!UTv~%wsa1Z+l&hkh5kYc@IRnuOQ%kEaRyG(kYahDxufPBf+p@!Mbe^b>6Rw+I*xgmP+U>5{W#xxHqevdN@VVL(9q=Y8Q!W&)I<K`0|;^Bo;ATNAq(HvE)Jx0u~M2B%M!CaIbxI21+P%*^39J{9gWRPbn{F>6YB&-&$`8`Fm9HIKv`ZB$^QjplWjh2xxeHf%o%t<2o74s=tQ#73oDTPAo}sRE`wA%M8l(Ta6EGMI@Jmt3ZVwm23}C!?C=bEuwx}XIY<g`{p{-7m~Sd!`+@U*erq%?B$MU2*F6^X!Q230q0kY_PcsxD@5d4yuABqN<7Kh{s$H$HLOmsJ(LKZ0#H`{F0<J<OfuEdE^eSq0<UKQFM$*p1G)Pe8rMWokXJc0f{doHxqlp~S1yk1~($I=Zj`5g3*K2tMd-G~GI37?wXL&>;Vnp$%K5<+kA2N0UIueNgUq{C?y{rNe$2(@5MsxTX_$S{X8u-zK-d}yQCc2ww_43)lp%G${Q*9s?ePG4{RM@3O<|{(RFJlDDL0_JaATPVIZp@C`x>N6aJE1Ml;MHd%(MVIHE=a%DVUUDdNx0Qvc|+!v-WQu1M=eIf)7D!=*q!y=;aD;x76hWI0j*4kIl63IrJK1{4|s{@%DwJ9(cIH-Mrm=%{A0sGc%0wt&M)--9R0at$hgl%8Lrwer|-3ZlRmxUyIP&B1;>uB+A$sVj#I=2!r1e&FNq~1om=~gZK6e7D4N%MyIY~+eMpIN2`%3U@-)W>L|!q*eBhfc@IB@&N}p6T8l_*KAuY2J7UGL`CcI%eL};qsQvoYqu#*s))ARX9YJZB7|Mq(&V^Kp8y5nCUj(Mj%cAj~sDnwePx6&iApc#Hu$!MDhqkgL=nrUDebXM-!AYkzTsBcZ;K-lREhqYuRRx#4`sBp@rwOe9Ac<DXASw`KIt_fVzmI8WoQ=WtXNcj5fwxf<Uh$2LQ`HxfC-GgZfFCSk=uZwwP)NXx@Q3s>RJE#*z`?B3La<}q5RA$93=;@NgN|qkoAQArn8Up!lp@EFkI?blK4+1o*ZNt1<SifYmkA2t1hy)Nqs2BKAqR6wRjdmtrU|%S?%{ZHbzODf65M!Vl)?9X?tEO36vDw#D$`pr{RlA{1Z1a}<FbR`3c7)<(hl5juGxkFBT46`B;>JH)Ub_CHjQ0{`jQULV9hh=I&?MApPs8Z-J<2*l%uB>LH_Ae8B4m&!em_M(tZV!k*7u40*`z8WFp^TmA&m|Zrxbt_9p3UG>$JXib$=<;$uok%L6M%xt)~D53GM7Ybzbkgf^px-?`uiT0xgF)6~KICW{f_vTo_t{CCtqsUc`9sPXBbQFKK~7cw)?KF4C+uBG(e=&cQWwbHPBsiW#mbOlWAeWhw_sh>#F73qDH1ZEp^$v96*EUu3<^L_HF*31JH(l@S)2>G&Se_QHonY3`Oj`B03v|I`Fm95#V6UfXSZ*C!s6&#}Vx@fy~#DTT5PTy7KCuQXL`DO;|@>a0$SkgTJkKWIYEypPCm#07gS)n|XAQCSpfQmWV*#rDaBQa8=wC-O<M>dMiTi$vk^GXPrcUn6#}NITEXrJ)?LC|y&+H{zor$f!<`jqhOJn>_kk@F(4^Pe;r1D#4^7yBqZXx?w4S?&d5TZ;FVhM=V--F76qx-@J#UB~Ph4q!<z(8F|pwVQC*p_4RR7Dv);>-Q<uLS=OD5jJttlQGn;ISi%H?V3Vq12KY=DBpPaJAgqwaX7KMn+=p_PTN9jMVIK9<e)^2^^BP7oR5*sl*NS`zg}e{h#!!Ebi$c)XCx2{$$r=m{+P`V%a42Wc?IbdE5Lczq$9_s{AYPL*d(TOGBN@qd%}r+LygSWs3DBd)Os_C3GGR0OnU4Imj6l%B6T@0$h8~kIU^WPa<#SYK54{;~Sk3gVk%ORkhpf0R5mEha3x5O#B_#A0_ET;wlV&ohdiU3{RC19MH}+V9lyg|z@y0qE0C-q6&9*QKh2-Dlh5U@k>FsCLvj(sxgt|qfpBN8i()y46nH{|=PPG{vRJW{|Nv}GC${P)3!InaVT?zjpo;(iIyGQ&1D3ArE8mA~uEW-qELBZ<Z-$OWr5D!0;)D?(}ZWc`jDxxk{;~oKnW(e|F5zt|wK4@WYQ;5jg#4a#g+!~QXr_+llG|+sQRwNUfj8N=ODupyyLm8mrzFQ|kzQLp&^K+p?)v@6HFOei5!ubF=4~tKuh8A)Sz}aoO*vsXVi;=BsS(R!dr^OVsGe*~JXlFZ>&^uL*G=D|JSu~N-pp@l*Ist|c*6?aC2iV|J`=Xr1{znp3{Z&dx)~)Id{;bL$Uey#F!w@2@v`$o36KoZH7dL?W^ycWAjLh=lB<OzC$Z}+1s5=RuffT%Qu{X8>8r<JN32TayF(F}c5s2yJsbkH^SEnm@nF4|z3KdN`uL~+KkbP<?U7E*bkJ~$~Vtc2ehbEf;WrG7v=-IJNrwr_NO6H5LI=WtNz?k>n*tmYZTG7)eZ=;n$6`^dh5;ap_Mx1169l7M-k;@_P#{*p*`D2c^MC2TLm7)J3XGGXGa6Nl^zeI3`P6~oroiy`F*xZn)DCqBj?gRao&<3q<&DdqQrTY_6Tj<pK`yJII>mF)RS+T$%2u<ezVeKhoY9OU-(LxvDQX`75nrda#qG->f?G1pa2KQ<Ws8kP|G_Hf;3my=`-=8eE8ibz8VPB829Rt@$IDfF~L@&=DXgj{1&#|pJ!v&Et@(KuzzZ;H-0|n3Bhhd$qgvUN&L#oJ0@2-~Sku$Skz{@``fx%DF9zSX9Cl{D(R+y{jGnBy6hOd7GOX^6zGj-qD!29Bt{)Mx)@`%VFc&(`rWNg_K1Pm)Xb@fbqZ7?E?$-=TDOdVnfr=RMF1MA|<D*-tq&`!?<gZnk5ywN~C6Dupln40799D?dr+A22YFrrrnuWeTNx{zDH(~5aFs}%#pra`Vld{oEX4fI4S!{jgc_+-?UzvaC9mo6ZMHfwyJp`aY^y+tr{q|lH^O1wFut~bq{hv7N322e56dLeMuU1<m|nQznCRo_#92^}^i#Wa*o0JeDdFVqt&Ktq|b3LkL(wQS!x!RV3rV=#aV`u$*A;aG|}y7g8U9d2P%z<o$@N{bk1C_@2$bZaab;Eiphjtl_egzUdKCadd$10yUZQ$=S<Xx=hEx&PsU?B}N0kZ}Zpc>{)GF^7rc>==!Q5c<LUCPF%Imw)J~pFfk90X3pxd?B0!hk-Nt&Ux$JqptL6m{5u{)XUyS_f~#EYfY?A7K4nrappylgDCWex@wpIXMCGB@mtP}zyWm<EavnmnlYw61OBNbMkXY!0V!v(b4v=Ko8vPE;V-Y#8BrMMClOM>$VH@*OT=lZNyPIHeS)Q2TXS*{&Ke*K(wA~fT`VcZwdgtN;@5XY<=ZX(>23kgPNbGEK|OII0-0|3HT7{08Kby*3tNfTv*at@a-U?{uP^yKSiuvCWqImXEap>Mc8#|Od2*6VBC;jk^cQ`yj-~0iUlKcRn8?ZDoLszL-w_UBbfPgb#Inl(Q%O@6LxKESuyxoM5cw-PlDbYmE^4#xyCtEkyrx}vjSMRkU|#{4R0@Ta4NVPVX2j(VEpD*gQRo>ATY1V$5kz~KX!eZ81YVcE<dU=s-LXfwBL-WL^geru1i9Rnh~4#z{TrA_S`|83z^j;l(d-vjF_Fo=OOhlUHqB)>9+j@;!!<3dk=GQN#-e*)d%}ytDW%{GlR={1`$jPj5#3rqdHrR8%tHBuz{>U8F9htV`2VJ4w_KfZsi6-57ecsN`T3&{!2kRkUf%|oIPt&eut`>D9l*|z#Sb+l>`<9P++`OP8)U1At49-X?x3w*bAOqBnFjxsji177zrH+%J_-0=8%z(-w1pa0dCRZP^!+1;e+1~Q+EKRua&#I`4nzs~31CiGWW3;xf>}{2BYwN+abiePBfLC_buyjAbptqP+P_@+@k3l$*x8(1`(0xa6S}I2P&`f1^qV!AETTwix2sRw=0i_92`NDxUsJLzP)6jtbQUT|KI|EB{=T0eHnq{TWrN$K9yHr$F7`18`^8S*`}C|{f%Xx>y?=Xd+>PgeZBKmi9D@O9MZEk42D)@OR1`ckC*mCL`L4YQBX|p2_Db#_jlUujS%^wYQVTVfGo47sr}Pe&SdQ`eXvGrF4EM3cGOt3?=lWp-kib6WD)=|5%z}$NFI}m|2P+SZWVj&Ct-}w`v8MoZbm7hfb%>0DRb<Gb-S(-DF<LUZ+DvgWDs|u|Um<Wg#7<1NdZ`IhyxVsy#K3A*e^CHhD&8WrEM5HD46u|~O9b>zDs%&oS)#HT4H{Dn3@>{`#W|}0`Z=A7B!6A7D|q@#x@c2zV0rOf=;BYj21;!H%ZFN!vC3$1$EoBt#WNW8mBS-vLPGzAPpf70=9wzd!vQmgVM-z-nq$KJ5t}A5jhXBGcF&gBg`<xy2vXrrA33V5{(qnZzp8)AN`I`Nv9AL;!jFhSQy9g8u_lt%w&iKnPg?1}b&NZNgfwo-Y=s7oA&~%yI8iY<uw9q0FpjpyunQaT>(S)|Y-3vK@7YC6Dpwu&yZfG2N*A}xwNN7AwB_<tBsRh~$ma25QGs8aS;3b=nL|Tfr^w<Qabk03yxq#!;kjfGpkoz$a-iox@ip%2vd6&UkJiOByb+VZDFNixSbi4{OaPH$AJ8kn&HpW51R$zn?nKW5*M*0&;N*leS&M6D8-@W66VH`u&+AhaSa4ra8ql_0y4$IZx>uMeWF1?vSx5&)T}N{lgjg0mK=XS8(TE&Goo;gTfYxg-ocZZE!dKj=FROK;+$=G<J8RDp6uibJz*67Jdq|+fKpmj9>Ves+FdUOec|KA$0abeL5FOVv6f#cZ>417?aoKbt&-2*GvVe2A|HnhO@xm<@Z)e(SRe(19CLVbL7q>z&@i5^*-_V*)-s42N%Vi=Vj$xsAO}X{U-Ob3TPzSVRHF6^r#0z2t|NGS#<kmL}4~rN#t5AiKzm@gGk-jyhU7u&f?3s*<F4qLC)}ncy{5zR8zH&g>7O=U?@PPz2y<N;WBx8>pm|8L49FDBdEpMbIGB;~%M-Cg6P4JYU1dj($Qay(VWpNP#5kg+*j@gk3_x(xmy(F{CrW;5vhiZuc0Fta*cpt+euA|GGt<GFB7*p`K$7ju=6eEuAgHqIBs(tK<I0dy5=!hukYXhL&&)BhsYgmf3ZVzJBqVM*5Mk<gsJ0OWDY=ED((jCYV0a4gsyaw17NQOU;0*#!k(f4a^I+An`i2)D;4cbMwd7hfVrlR~CH6r0l95TW+vZh|bSFG)UPSZDr%S&TzxJqxM-Z4}&VXN_L%iMI;w3?z4Uvm-}_GhwE(dj%0c-AD=Wgp~2{X@<lC`w}*PQd>$v&2vheINH2&sq3#=RCgN6A%T>V14$IF%(~4ny@rl+H~ogdnlC*<R*?n2;QC;`2**<LlFMLG`Ml({dW6TW7#Z48fERA{RRuBy(Lj4%%2#@v;a<L>~tec4#S>;C`O)C0qECSY+C@N!zwSn;P1&fR`g|C{Is|SThR!C@onPEqMUGZ1wzIig=mWfSi;V;^%Ui-?kf%Sn%<93L~ngh3I~9F4c8Dtp6P%bWG|laDT@hb^;D+BecO6ZuFPEW4QG)}i4Z^4M_21yM5No(^9&wAOH@B?phP;e<9BWOIuyS`O<69Xs(7f!xevc>F)!~^H)2Ea`bNt9ESbk6y14vc(E?NuGYO&xd_vETgp0MgjL}zj*qRa=5L8{W7k4ZUX!1X18`G~lKT5w5g_uOqwrLhG($rD5g=_cA9Ob<8Se&Z*DR7DJFhTFg#IihF!)r1;;B`-^zxVA#N1Ruftn|pRZ-kZ@f4@u|b2=3LCwPz9-nm*?^rjqcbZGAQTY-Lt|03IwvhG-9-`u_HNtlcICEP4$J=r%<scA_6=MrznFq4S^sV%Q2V7}HN74i=in8X2|+UX}HloA#GhZ$hbI|F6a{ab>0R-~DYO;CAQ4tJ3KMiL%9C2rsF)Evp<w_g9bPHbo~fhPnGE{!nUW6*uN{9>vr3)`_BS7jtW<VdC2noKY7cHn=>NfPY!tueq_{hHtD*)`a7tqNgGQ7_6GbeHc`PzMzQn5Bp1^<jv6Y8b+p@!)I$Pb?}5G-B?D2tGR;+AJ)?-;kN$wjpj$3+Id2dT4zTp$XfLZRV&UsjFV%RDmR|hVazU|F6mN+=RVr2iM2J{4~jtA2YSf9B<yNG*cv1Fq`J>G>`}`FYzvIJqYdDVq=^QW+ZO$(j}IX#y(b+8VWyHlN$D*un|1dxiQo|fIEvL)oS?Kh#UJOsvI#4w={<*m7qSjdZlQxZF8k&iefB@-Y_Mt>rA5x-@dmY$ST>}a!i#6sA9;2onyyB$*Sf1-b5sVi#t7ANw?J$QtT(Z!?Y61Xkr|nLqip-eh}zrj{HRi%OM4-u|+`VoFvgA=%<ZpllD)OqKJMmC@?!2h>vM@$_>`}&L&hHR)e1%)L}d-#*7N=Z+d=xpt@2HHD13l|0+ouIYbwUubAH99k<@??!cU!fk2h!$G1;in2B{TVZVduyJnHVBT!}cL}Tr+G_u4$+L5Iq5;Qn6&x#8+G9@#Itfk}z@<pp;{EqMIGISF8h`B6cL8Gs@N$>@AT{7=*BaFIi4iN*nVcpR+fF}i@rncrb0tFg?<ojlw^9urhLp^<nu@(;^B|#tq<QotdpVEd1<oZ8?mGC(^KeFCN^7w|QPbp(N**7~fh+fOgFQY+D9%6^y*jyWVu*T6$T?MLa(3_dUaN0w_o27{!MZ$ZTKGp5Zp7&hU3KsepqgNDBy{hhz&e#)WXg?p=bs%s4THY2zGe*XvXIR>9)mAq{1Go80BQsOW6mXU4iP9jot7NpIw$q|MvoX9;N^g{(MeaDbsHT?Vi$Ka$A)CJA8ctDY3FST%4h)@%B}dGJr#CvFVdYE%2I|=I5u^=gbvG3*&=U2_q~_$Jg!5u(#$>!{CIS}o>W|uUHXbk4GB0t>7TFE@R81>bOwjQumXzNxSK^x%UnN1?chp1x?Hh!W65#-tQDr^!o&k2z;|*T8`((X8k|(3RYp2XS!SbQrPxl7JwbtQdmU>)N;}2TO_r@?~NgfEq02HblF`t<rQ?CqTVG4K0ESSe(0aLk!QseRj$HDQ73HPxbeY0I5Q66kmD#b-1pqnL#;c83i;dRxtK|!NEnE{=3ZxV5&|8UCvlEV3|=DsSrfZq4)7{RWMpiKN&h9(1QIzQqr9#i}7z5$S^@eHHHP%hOEya71ebdZO19ZR@cH?we;fevis4TS1)jTJc(3={9Vku{zwoqA-Wi5(Tj83}g#$}mL)i%Xq=YAJ+it?JC)+i}!ernKutBL>FPNQGk@>|x9mNkaO{gLHuDDO895UEBNCCI;)V4pZy|<uBsV)SN{KyN(D@$QaL-X^62B9^ax(s<%=-9gw6>Dz1=>k-OraRu;I1LiUDo(3%yIG3#L}Um{#TU`>exeo8apXs5QwpMywR90Ts36>dZd<VM0(wDFCyMvjn>f%k~74veP5h^dJJqL9;X5t5|TV3haoA8GwzHY{s(q)D&nR(h6}X2n}q?03}|kB&qh6+!w@+XO8SO4@KPePsRc35MV@u@1o5V4d-UXC!@G`s`=vKw;wy0V?e-g^8cu5psX(>qWYWpTmk?ZOtanFz%p534X%Ed(ZG&)0zj#k?vc9%>_zPAx2vCOqMbdF|w-6@8NGN_h??*t(+$A$A7GgpLKVDVrF{#=^^dk_Rl>P9&?tvw_zid#EYUkgzwV!Kq#(uLC4!Ok^!%t*!a7BSuqXwDY39aKMieu{MWHJCSq&dek&<)vHhm%6`XlxnEQ9-+3Z6Q*cn%D;XMkP&_H($6!<G55=7LYGePk_`BwrB1Q5LmO*dgWLc>dd00fs&zj=r!aDJ?Vv5TR}dX!=%0y1kRFUs39m&{Zxgi6b>MPP`hn;w)!^F5RA<bRbU=WtybIb_>(?1PfE{qfC(gq-xD7}GVdwF>lj^jUm$9IB)sIz_Sxj+5X*!}7LWyw;+{n!?4)GfAx6-y9oMAB2^haH|rJ@Xim+#ZSBfdzIztY#ri(2&)8k&Rq4V(gqG#C7k%JK^*5Pox({!)qYT8d(i;UkUL#sObe15utPbtB+P}BYdeobm}z7bIl>V%+Y1p#-DacgkB{Y1=kG(ahB<BBI{SfU@^RW|B$+tBu4oxT;~~={=Xa%9CAELHN``-Mm5kLE;Bth8C5<Y8egs}u!W9@?S>n5u%{%xK{1>PdspvM&LUHV1-9ar01Mu>^F3T@pi!6!kc|TxFo<Oe4L-02-8gI5^g^`&(&DkMb92?J6Z+j;c1V2~squJ_JCt?d8Q`}69fgp#+!a^Wc$zR2hRTptU@{wTOJ$5(OsB$?nah1>&t3BV4LI%CsKQmOPZ?M36?njN7W_>9A7`E3VE`dI>545tMLTkh6Sid5U%lSz*oz<Z9b)vvtZON8Q6dWd@lWPm1oP4E@#%CBPG+U9~cY9fq9gv$diSVHPPC;l+%dEN*(+w}EGc#*Iaw+#hA*ck|B=+ijp%iZk0OMT0X*JOPs1`|o+dV_}cbg-?PoJ3gqB6RFPXCXq4Lu+dbk;e7nCzJ6oh&DkA`|BOw(tvzT6<OwMFi5cR#Izzh}2TrAQBgZxD{VQ$#IM(JuwYvTz90Q#O?Z0MT{nqD(eKA0dsdmb@-!cfE@M-WkdnS9cWB9S|FQd(}k*ZA32`>l*(&ddImSzsuRMZv=@xg0kYkQ+xrOd9Z>7+9E0nM0>(n*>Yanp0El^40u_U)w}8iHQ1bXNz_}LtL2#K8r!4JBZ@?=#8A%{E(=3*71w#)crK0y2$Fv1kpgrvn!}bnc>HGs2T0hn<LI730Mx>j4O<(t-?Nd$#bm%1KDp&r&VErL!{U#!{y7h(lr`qD~5$tj$z@J#zig*ME<7+r1f2YUE8IkZRlGMdke12qMj8O%!1tELOInHBr<tEGj;UzTdDd`zA+eoujPRGn70EEmOWHc9mBS3EOl2iI-pUoxy@4b-zX~6@lj6qjcft~Nr;Ygi|6)_7}j|fj5Zx2o!Lu6RFq$rLLN7jMJerKKS#87|Ow`}Zid$rh2$g}%6!g=VZ%FYiiyVR_6So`elV=Yq`#6JxQiFbS9g2tRgCQxQ7KzASDx2iV1)(@}X8!Z?62BDS8!ljI-ur<mipjS@x>=YEt`V@}KEX~94F1G{3H)lUl=JX0eFrtbJ`&?#pPBR>|Y|1a3hu%-+H$75_seArf%FoKzzRu}=D5Y*f!<3=E1sxOkbbPdpW=h-8__(c$w|PDfAy-<io41foISI5!f#nYg&Na2kl~t&)lDyu=xAB07Fh$c|3R8g`R-;oy!=jiEa^Gm|@>p&!%}#>S^{=xq7^)cN4w9abkOJiQh=(*L3hylUjT#+a2z}lA(YTF1^JZ}oJ9K0Qu#Lwgx~4@>!l8A>CFC>n6e>`r$BLb*{3NQHUIfvWC--e>P98IOch;Tqy(@5eR;c!`Yrf0ALPr0F3HpP)A(DgqJ44uh)n^V`-fPhe&`C?}iXnu{VhFQsC&L}2*Ds0H|1E?2yXgLF6Y6J7K=j-*4Pld>;i)LniqYBJJ>(&dJ;)Z6KPS_*vzXeM7wi{j-tW&|2V)_*dURst(~;0`LLKTX9ddK(5E|G`naPMcT}vP~>Mp*G#V~-a^|ocwi6=(}&ah}&#9zG7=3we};fLybvF$EGHur`jIlvO%Fh`95ZA6k*!TG_`OdCs4pjqN1yv)vNS^O(8)>Fxr*V$EKv=R;GU}_99z`!sd*j&O6rikLX{|@aWRU2!-KIT<18^4Rg3q2f5_GaBC|K&cU@1&3ETnf#mCYD{woP08!_2H(Wr+=Vun&`c&=ir)UY?D*>BU4s%@tD~p<6@uUTvc9aIH<6GDV4lMSK&yn9`Zvh&<4pw2C9XEZ<G;K6mQC5UiMWdTkMrVH(_*^Zd64EPnQ<Db<GT8!`<DkJRvKC209U^AB3&mZ29zq|DJe^n)sD3Ao)o8;lOG4&1RU9E#d#+I<0MG`IP&)N(Wn5Fg8A`<x{E_jwo(s@-(8kH0B8y{9Q^TJz1Gu>Nj|D5p)P=9<`bb;?=I5*jP)PD#%&#Y|RIH;?u}<j7}N1EGZ4oG9uM-?JU=7Ay|CzZ4lGlVE2Zhwc4P4(cEC*gLt2^8M3^y3k2^2=vt&~{RaCd0(8}!52BRWj{BnJZOyD`(o@YK;bx@t79A99G3*z5lG1Za$TuZQOqid)Po86H&XG-K5To++F8w8y*U4ZebWq*|$u$;mZMWX}!lG_jiYmK+!h$J9XuLykeaaIPyYJ8?Ckt;xYZb@irfVexX0ngjagm*_VukX(dO<V7WPYz!jm%+ZB5i06fT#BW&ya@V4AEAGP0FCLTj9NFIS13qopaUjh{BGa5Ju8IGdP;}!@J2ieZmiI6Y3`Z47Q)5SXx~jRn3M4wH)7D$D)y!zcDq}k9mksAx~bsZqL2Vdssv6!I05PxH#;ajuIA9^n16?j$fp)?mITk<dJ5&s_hHdrv*vZA>jrJ13Q?lA3D^)rLNInsJoRf$<AU>f7omChi8W~^fZl_3nO`+^d3l-cs%*MzR9Y^?Yh`e+!!uuU2+_*r3kflxknKLAFaur@8A?D_vj-fKcRK^`Vc0fdEA6mb&c|&*)x6Q;@9A{!%Dk=H2Sd@3m2GjNlTjBm;BbRj4kKV38shvN#(%yoLC2JaH&|b7{>uQNS;HK0$y%9&2)aM;aHPimzHkNtd0H{Zk4`MfuoapMecMi&4tL4V&nZWbUmHZzvKBQ7Kj}w%$wbad1L6~fpJ<WA@JfmaGk3-L6Pignw@kDjq1<phSzTz{<s=0j1X>tgd0$rtuVWwaNg%!BR%d~S80>JpG}>y@RG12uj?*pI2O>XU3U7MYXib!C5O;tx)KE_StN&XSE43G3$sMyLvt3(qNkv1#Lzw;=b+Ov1`<0i94d+|V~$4nSO)q)Y@JvaTqfu1cN~xCL1qS#Kah80sBaQK)sBi*E2Eidftp~WowplKQVKw*DAf;eF)GW&sC+^0^a{y(Pt4wMfc9SA4%_ddy{aq6=gN3R_LBeYjR!lje!i(H6y?26yOnlb>HT>x;GB^+^xmZe;t=n8%)r$QzR*2c)q2{(oV=WMx|TgFI$+iGmU6;>sR=pnKRfqZK#4D46PUrioCVVLg_;#)?N(aY<>Yv9V4jAp_mjlPvgv?FrK$+vq}Jbx71>f0=sKC?N>uW(-H{3VvF6Iv+<sFMtt<S^72lBWgi}~0wbw{I)$}JSW}PGllM~@5a}4RvPOxVL;tgF)>hcvtjj~q)_aJU`+A_%Yc{}GL+_*|1e_W_Mu0Z6$xw_>XWKG8ZyOgYQ%v$qD>XUE}A#r{eZ5wkN>DcJF$8|ckR6VT&0DTRo?4oWNWf2UFWyq*4RI?I(YhxIVMs^?y)iHUwyzZCqr^ju_H$N0qv+n}gmreheSA<<cvUNdzx4sI-lPzjlg!06wHy>8!xe$DZ#dlk-P%=lRP?;9UO_DM0tNW^6;PI%uJ{#&AV+Uxi3mYWJ<Y2qZY7F<`VvHy)QoN9oc$m?bgv<Sm%cnH&AC())J0c!<&CgN`8QcFlhxQVXNNVw6<w=S&t`64grxg~#rPTU}8mHamK(AUNYb;ZAjws<7ad%M&1V&%sy!Jf`2W2MLf7R`?B=(Wm=7VXqy%VUOnw3;rM8{PX(=^lgfV_o%vLL4lK#|cdLPge=IUCDJvoyL1v)vq-e&L6g0f(KetB)r`!V6x3WEe7WL(mohNK+k^p`MP-wo)4Ra5~^3C7gkhg6#)9MEq8JrRdnK$v#D!#A-*t%UwH--N2RO5Zv!V{y46XnH$@n`8GPIx&}JKYgf#fp2PLv@h2J%+B`FlU>52aKQy|#gL*sz$(^2E;5;We8~<{D9%noZRKpgg>N@PHLirt{Fe&+7&!r1M!LLeADyOWKl;!l+O3S%85UX^rbyXN;u0-@N=+uWC`-L4at0;3eT^Jo%0VId)b9ha_;3>W;l_Uv_>>gTS8BjYu>!Mh*$>2lZC;PnLtaC5=cG2YU4_)9kHVF@f;0?6?4*gqJzG&;X9LY!1s<1#$53&lmSC{5nUuO?GRZ#8iT#*}y^k5iN_yiJhixx9vV1C1xM5-)Vc)4F^#LVnMQ`V;1ropig2gnM(dMm(}<hWp_S97D^!qhDF$YdC-9O}9kW92Us2fJid$a;Z9xT)a05wJ+$6Y%SjV7X#hy{&qqC0KKZ6__^U9(sg<4+}p?1BxJu4=K9gBe1eh5t@azbSPP2yDu5#;B1naOrfAJXkpHqo3Qr^Rc%Kxw7-8}ZP0<>q5LC!6~r=Xo~f039N2oSkYkljVSS@0UCF2aR|f_GtGffXgX#jS|AVe?2?MM3?RmkTKC=c(R8q<pIeh*ZREm+3HM3{m{3vUBrpgpQvJ4h02ylX?v9Yh4TeD_wpPjVyzF_WyYM~_6_R>4*My)+E@>I1p^IQ@~XgcxIc>&)?Y{-0$2@8lyYaA9I58iLljxcU&HlQLRB+D#GG6;d5XB)^ix`Sn#0wbAjZ}O#uW%Ea+*(~k<7Z=p(^Y(&5V12%u)~zsFwTO%`x^##sT3tR?yA&GQ_x!3KT9g)dV^yYfMa=Gg&QIGVE^k~6mpposK)z;+%`CSEJ46{$yz-i2%lK&`w;jfgj}r13uybXcOkE#2iI&fH!Q`mJL!&Icukd`Hf(LgC8kZU9bNMa0TW*2Rq9JRVC0u>kJLbsM#vvimH;TRXhVA^Tr3*p=hU=75^?VUW(zC((#bkw5FF>?9834vlMXk=_^_eKh#so>T*R4bTu;>6*UIZ*I;_;<q#=rSRF&J2bjYuN?+*~Muj6?81#(`gR0q(jDjZ<3|gZeu+!49*JJrA1`Y4>zI5BaNKmrH3|HUHpR=_}TS;26ayfax}|qvLvo_pG#c;i7L710R&6xu+j$)WhiMH1Z=kw8~94>9afR^d20_6r63I<b>5mGhEIg3+v$JtiLSqb6>>&gb-y75iF@6tqLg6?y!>T3wKC<9|e*it}|%fIDejRQb~Q~JAkkF7JkKZ#y@M6Y$hs{x$*))%vGSKky!`@gx4k##acNNj1&HZ^WoGg23~^nkrT@VfG)X^hAVOrp^j^A*?nP`53)df=V_Qoa-B}=qaX<IL#^;*Yfr85MpZ>%OZ-_k(ehpf8}c$6@Q-pddlPa-9~dwl7Qp_~Xpq)|AfEyA?sZu?CRLivQvLAWa^B{!OS<DM>?DJzXP&^~dKuE|zBzEr{VBD0erX2{Op_dB9xve-v_0J{LS;(u{9?NbE}Y=2Ll1;^LzQ62Nkcfx5c*O}+#9}J%~iM0RVm|ga0aPsruHsZdAq9Pro=#8hOeY?HNy=p_81Pj0a+aGBZVeSQWZI6P(`&8J%GS4uYn*LH`|z|q%K>dNtUjC8;Bo**sKZsdAw4Wwyg!nJ)AAm+<dU`0?_EYnPp8CipT1wEe?j5@Es+gFc{*yt0<H@OG^&!8zU2~7_t2CHxL{1pxcGLT=;ys6_=N=z+&4~2wKpCN+?r`Ae{;W;(wCWBwXM=mv~gRG)31mD{aqEQ)7mS$WxcYMdqOSv4!(j4TnU^sHi^X^D)1wabJm=IM{DtzXZH-i<p!MvlhTr6%A!wNm}LLZO7W~`Z6irm;66}R8X5=omcVBahO4r%4v1T6n4^ocY`vN0vvl=@1~q6=JG-R@T^7VPp*e&oEH9lx(SpOI;zm_95|O&Ra$Njl2(NOF&!|aCIqHLu<t_uXTfKD6k9p}Mw@N&q_88eEpkTuvX&0KlX>Be#qL68=`pj3;Ju(y?nv&cQXx)@Z6d#yfAe?Zr&JXxH3>hc#2DF9kvCNp;CLFckgt!}-4M4Dg^X_g*N~uIVpx0dJA5^ulrOYUu}X>Gdn$p5s?;6Ps9fAv0+Txg`)X?!h=wa`L5N&JuSqEmm?XtD6bS&SwF`N#0trcQTXAj7f_Ci+)&tVDV2X=>&EDBi`)z1LPLIp`#vu~X+kR^~S*7UXi>qJwmLWl@izTaJhJY;ZvfgQIYeB<07PAo;+Q@m*{0Rw9AAQ+1x2oKmHM4wH*BXwJSAK1|{sp~khCn+n+-zXiKdH*}ogp3ec+wSDUx&-f!~_Fbstx2BVDJQhyjhjifI^yniuU2O2Hgi<+EHkBN17TX(RUf5M><-3^2H=K6nWZ>43X)&ORaNsaZ2f1<uGum4;7L#0xTHyDT8l3AP7<B_rNWgtf4eKujI=h+&%?lHHjt#PbJGgI<XOG)#<2k?EdN$nMBSwSbKe>K|n@+;0)`Dup!KWP2L^}ORPS&%7nlrn@_yCt+#H^9UIVrU-D3svqvnRyjJ=Ob+!yIi%)m4S3hchDD9nP`!<B!d86Nj6Z@)rJ?xd!X#zlmuZxZ8CPmdn!uw6!kxiv2@Bs?`*ueGj0<6~QkgINNGaQ_E!%F82fqK+4I3UnmRxO*({0kA2(76Lji~(JLR)&Jx7(N3_St-Hqqp-<n)sGQ&?4%kUp^7#dE*+oleF-VQ8Uk>32?xXI*Vuwx&FMO3WoIQefuFzm?=pI1PDTUT*eoOpf)4Exkz+?#zJdi3U=W&OALXH<r<l8^)8vMz_io0<?Rxa((AgLK4Aa*`0(D9Fl~U(%UJp8m<Y@#Q%fryUO+G~|GQe4YdSbM167wlI3Z-`V$>p(cqKzFd{geJm84zlYuIfD!CSW)#ABoHcnh2_(K48rkTCRy#NN1qJAS1u&Gn`06kKNz?$BwS?n)~{%GT5siALwT1Ve|ptDJBox_`Y5X?U|A$$Fri~2=r7$zC8;Tm;S3^(ecP_B7+`IH&Doyevpv2TkxK>#*Xdrk>Gec4%J$c4#wIEi_VhSALx16$LQ-`?mr1{WwAs$mJdAx$bi*{D^mo_k<7NZ-TpeC6i?syoM0hZmL$XvaJ$utA$%{s*2urg$gF-GR<M!7p#xnt<=hA$L=cR24YPPSgmpQ3vS4bg<lH{=oLhepz-5~{OlQrrLB8k?4W8U;qH19D|5c|G*9Ow_ZH1@|;(uuIvxtZa<te`(EOirrGRifbCux`y(h4k|Ax7F=e#KjjJ+2@j4eCMUag^yDtzJ<~onjy;5%x5h0o-<2XiL`uiAmbqRk{7YTNMK2R#hfMEEv)=RY+=OuJ!jwPzvG%+5$>a-#q&ah0ei2dmwLf?Pu`J)KV6@wRaRT)_HSx+)y}Web^x;T;86r+VR3<W=#w}$j3dvW`n4Y{7PX53^5(#N8o(|XQx;<PdVW~Q}T~4`U5U~bXH8lz;s3_&4Q^rH($IUD}vy{DRLabmZ0MFu~QrvEX17eQhYM3o!N2}XV9+Eg&1dB13PX4&S^3^rM0CQAVXAU6=D<<pd*CtyM!u}RGry@b(&>T*2pEph-p6XqInOrHz{Tua4Sg>XIjcPIX#<4M8^msQ*4I$u5jIF?nw5du^ni5FCq$!#$PYH;wN4PzmP@TYu`e{&B&9FD=6>)nc_*cNX)3cO6FyRyAvT61+<Bg_;_U$oGNE$rV-z38vz1obRTjIXn;`Zad+rNz0KiXIyk{*8Bo_reh>;9U|cVjNz|5qF+yUG+mHPaG`luBo3(fI5`k^0k@QYM-TJ)9*eq-qeZ?UvxrL5mE$OtUnWVxN5(teV4StifvocbltGGqwS43Jg1HF$V3czhpc<3S@k~%FS904sHce$Xrc5*8xKRqxtGfnfKdGiq``Bv>I!%z023@<gnO(ZhdQSCKtbueDl#g+<ZU9yZUMjd>Ju(Q#T$p1tI@Utx1D01jWP$rDaen!P2Nl`sY_)2q`5$O$OcMcykOhX}<DB-suOe@$GPfA_U&4#VZ%PPtD?W#i3kHhWlT$1rxV$In|ex@L4X(O8{gs09x`AOlC1gyWigGJq-IFi0)s)!`2I2<09V+_g?_zp;fHINsnS1}g_FSkOB1Tj*Wc^~$~D&8s@<L!8&)cPlBY!L$D2511cN^Ug~>#P5~eW*Y=^8~(RRREQBn2l0?9nqyK1!vX=Dco2^w%Fyy7T0ROAYVx@Un`PzO@}}HxD9BH-<1t$oJ+;s*WDw$W~_Rt@JA(q!uC)qk2Lf&pQR?YXZ6FjOTm(oJ<xIkFBB^G*sK?i7gx6hqn%P7ZVihSq7c4hknyO%07L;cMpXdCAEQgWbe&4i5O~q1lSVouu+T##t3Ui!&OtKg3v~98P?}<D7Fy^txk5m?Ti6mou)G`2L|)kCO{66>g0i>+hbc=JS|plRbshmY2L|U#tP%V0#Z6V}{u(8vKqb}eAtfnHSw`JRv!JU_N%C6@=QyPyNfqTnmcFROGpec_rR81-zDJ^;j$OM8d|Cned&CtvAaT?I0F0hGR)>TmLJEWMK!fO`fo5R6(&O`{i+w0QBQqPRtZ%QEQl^wrinMYQ*}g$m2S9ZNCO!c(0c8PBS+f}47!M;_oX^8j=An3a^TxG%Ig5GASZ-|G&})P7eulFy9c7{FR2dA!ul?p7+`TT>8$jeeKUC<u98U7;ZZmca#)X>fRUYdzF6@Qwo~U^mW)pPLR~uuRqrAPb`#Gamb9$I<3nx(8t-A||qIf9gFh7QKAZIZkhT|ITh23#;p?hb)E{sXO*3OLC&F-&L&dsn6@C_>zDh~zgK@JDzYgU8dC}e8DWD)W{1F7L#cTd@a0+n*BaJOA!e6`q1rmER&w_^)CzHw}YgR(qXe6z2L+xj_&Gye{wW=L)ox7ReSLWhuj@*wM`sv<CoL?=0~>N}_m#^>f|Oe4QD*uV!fj~j~_cG!%)RyrEJqxQFb`PTVnlW9?%Gv5(nHURV3MtS@8usk>!O$Nf4v9Iku@8t$P1{wemkS>*lDxX@IE>s|FkXtil?AyK;;@AYlShh~<bT~nN-L?#6fJ_sKE8spuGFn0=?~5Jlr9<)zR<D&#dHZok%~ScGzPsnpeHprS->1=iXN(%X8+@KDI>@?GZ)Da>^(Ubb^QR1%*>A2ghuIyYU4}QB{Q8NQ^uBvzb*!r(>8aY|$7z?nDRkBp<Ive%7#!=P)Z=SfVplgU$KZTsJ-+92eeP7>yw)5|26FGjYIQtrHsTt#!uH5!X6y4c8;s2}%={*Mzx=8$_GY8E2VLVde=P?XiJT)jz2?G%dX2>7&NhE{<i0qy@9V#13|sdEy>aV4l8IBux*7Jz@QGq3`M(O^DsM*H2$PRr>%Us=>=<g>#x~mT8am_Hymfl<G5lxSZb9#i8~+#>-|Rug)oT@^xGH4r;{+7T5$WP83!nz7D5z8$a(NU~JfBbk03A+vC?Ubm{q9b?traO+g*UkWtaSUWq$E9bE<0_@HH`b+k0MoA9A2;pF}Wb|Z~xYGx2_OWB7lR5$MC^`q2r@9#^}7cZgn4XqqABiuswB;UGuxpkpjdt07Z)rB}&4U`^^a7#~W|Ec8Ipk-<NgbTEM&L?$bHrgoL^FeXDOXm;wl<{q|Ra1(c{-izyFPz&Qrt0Z5er0(-!&2bArrGc=gM)UzMIj1a;La}R8l<*JJ`J%25>WYlOh5?v5JDA6La%)&+>4s-;PBFz_%^iC~|%Fw+Wb7)<nMG_HN(!^?ER2333VrptxMxy>6i7XKjqnx`c(KY&*L@9Df?&)RZB40!%??MH4r372PWR2NMeWOGo^`>;Dj}F^zT3MaO)~Y<M(*aGOMgU}a^%#j_dL87hklfhV2o^$mQC#~lr+bl**QH~ca>{GMCLoDK!!=#f<US;qe%d5Wqz$J*wO8FJ|1FuN3ldBR3`_zDBslP3YOpaNO-cZWaBXM+BO;Q-G$aSjJ*$UN>K~J#Yp)Xm98bjbo5$A9ImhkyTG-$w`?efMI%Y9auTfIOA>x1*=glvak8hkHAfZsEG`YH`7_e=y-C;N~gmLJsojS;tsMKIAWKq(B95s0|*kWO@TpVO*Oo*QLl&7q0YBY+kSuWWoY;&j-$Of0xC4m^#CI({J!9EnjFb<D}ktn{+dnxU@G$_gCXF~%-`fPM`LuzD5Bikq2XZqM+OcH^JE>Q=A{<yF1QYSrmyX^nk?j+MMe_FlJ@xc;oEPk%@C4rvXK+XK^qP7*AE_YLo6}CQYYj$tYTYqZ9u2><8VcQ5J<x>eIi>}X`zdPmAAJ*?&tWZsH>j9xc_YM04k8-TEcKbam1_TM?KmZ^b5s4!*iA<h`aUlBv-OI(+BG&`x!yt(e-Oe>Jkp{P+%Ysv!qlQDj$}Dnc?}s~T%F-u>RZ#H)8fCbLMy7~pt3n=F<WNr<e=J$l0Oc}@Fxm;f`Km-4r>-WMljx@<PR~sd4TS6}6zy1g3c4t=71yDLy`C3oRWXyuMu}vBY)Z9E2B#9&G`L`4G(rp8rhZHI+gVV4j#3IqLN9z^xHUB%t0FylGsyY3XH7}QcO{C+NS9u>nnJRIbgEtC4C}petbj)4zmi)a(nxw@>`x5><h`Ip<a|tZ4ZRVCRJSd}BL>9>uy$evT&9jE;?8?d@^P}8KTH%Mv*;Rjvs1K|*J0U~Cu1&^G%@5rlo5jjV1*1@$n3|$FFNCzwffDq$zVvi`(juA3IUtfD|Y4gtKe$Y`%xQGhBib?A0p6)D)4Y&)EneJ%{tI%hBTFaEIMKoR^+|-idPOOR@x?ON(@B{{5F@+r5tgRi+56|tgTWZQv<k`_kIlf_`^*Gjewj6Fku_ILg^5Cl|N_YBOn5!A^=EZ0slEG^Cno0SU^dArRRhJqf<1lOQ(zjCPD+{p$HP>++|SYq8H8DVVybAn~MIPn)#gJVXT_(J%4{r4@ZuSlh7Oj2}^4uRbUNvI)oJ>yM6%D%OeUUaG%4}Y&mJLtn}V<pFBF$N-uS#`}tWswVF)ameoy%@&lKzhQp6wc%GwwqU*Rmi|YKp58xscO~>Iu<X!gfkp;iElIY(s`0<Y-KLnE8dsj<#7nIB}N)Hn}?s`_SIymgQDP~%9v$7OHHsUBAyP9tIwcN4`1Nc8fqoVv&8bE|7g|hmNl-r%PzE30=k$t{Jb$+M_1D~LXb$T<=Z20X!)AIIL8c7QOmiCeYVK{$1#Oo&2SmOcxGPO1FfFN;*m>EIjA0pIc<hR>HJ+0^D^_akA)%t9BSD=*a=_+IHNm#kkhh`}PCrxWodl8;yixFv0kKv=-PBr*6Z=O+Z{=p4VRi8ZwDRJTfav?`dtG5RxYcG2(WMI<aU(D?~uQqGRnm_r<A?4$Z<rX|ap$AKT`=zG)$k#pTLU*ixG)T|-0$JgY1Nn|xM=PCW53IRqCqxhiC!k16ynMl0S&rVZiiMf`RM^iTTa`OY!fwDV7a=O1!~j^xGv`nakJ9b2@_*_3Q3BKIv6RCPlb0jP(yKgydBt67<e1iyhK|+PWeIf~+Idh9h{Z*$4?ErvkcHe8mzH(`KmcaEF}Rqf7l@nWq$+H{x6??es6n0|KX1DX!9qhT7yn+fQ@`>6s_l!P$_@2&)^~KrRnl__dYC!rydKq|F;k3-qy<Y=YU&43%W?eo&x)eK__xE!?wF6+gsXb_0qwBiyYqpl_G((*`9ON>eYC*4p10qh=X<p>pjW!`lXFr-N6I=-F_fBLG?xO%H@2&NRv*iU?ugY^_c~aEKlRB7X?p?Thrpeoj6oYjHop$~Q$P;##fT!kGiNwte`GzT7KHw)4a>KfkRm})YN8Xe8M=$#a`7oUIC{{l{K{~&h$L-%JgfY&USkpTrJ{&FeAD=-mO9eGK(>&T-oG!scVyr$oAv4hC!+pU4cWVH`D-QD6#`1UNMJ>amKXa_B7^bLh`0jeNcsI@rRPnl(>q)xC(@yUF?yi=VI=Jav+|a-VH=AskQj}RO|U0(JdV}r&sTBZ(x7Bef*?;vq0k!C1p<r?Gljq+dx*-d@6^hr<jw-`Wcm@MD2MWGbg|=AqR?1eD{(E4!iT%-VSZ6hadgwAZ|F5Ug<I@%r8`uqij2R9eFJi+LN4k(S2zcAA^0^NHKA`6QPzS2vzj$E1Mn0n(<+hr?SD$W>pllBST*xUiUmZCt=mj-djS7K8?$nnT*RKT%ODf=r@jL$rU79W9Ce(5-4l8_Q5ujn`#AsQVhb>cqDw`|7%1Ni{ykAK>AHO50JfyTfeVd9Z1rsRvg~>ldHGAhT$&W$Axt&b;BkLCU=zpX1(K85tldfEcql}$CosI8+lF6|_#ge{Ek)KmlRH0b1+~byMf>vK(t`*xtPQmOr?Gm3p7!X=YwODYNr*8gF4G``mXdB<466)=WnOq%?@?DQ+g&L3>|Bf5@0h6n&4Hp3>BCpDn3@x#mI_AR5V;LTb=lZ56|Z9Bm|<Zia|LOf3^KzgGRQ@8NSS+J7}M|eb{Kcq^Fgx|{0r2|5tIeq{e*OtBwWaz_&D*STjEK=u}r$o+Rgf7Mo$$xjwW&Lz>7T~`-;NQ`G)xWb@p4Vc^xDhy7jgdlAC)lP%}w2*fk3OQ9$u$zwboe>9b{&Rzr~NTFR44Lh>o)P1woEP48Hb6b`_J@gsoG)QJ-FDQM4u4B^JBr*tc5fe2WZY<WC=Ly;7tOM=HTzp<w&F?hvKa+WxX=zOXZ^Z1)Gte$|l+Sy5BhQjV*QRJ~AYPnfEa0(YwH|E!{i$=3&6nCH!2H*04D;9iW_{zxj3W-nvPKzahe)fWgIF>aEy8x*v^c;KQ`ALG04w6+U#^x@@(ZXd{@htWh4)Leqovcuizz4WH>fyvTW?wLy?6koki?foZU)w44{T9$lu}-jwgBV(@fdCs<at`;kZ+*a@M1_CA<`x`pDsagke_8ck<xh$&#hKWxwgUZmBMIugY0|#KgpgQK$QzRKXOF$!jRn++zq?Bu%{$!OICRL>*1XwZypGRJXDa?j2=UQ;R1&>A8ek{E5guRF{t)9rr=Y3-P>Cn>RweYR9OE7TMI<2uSN_V-3=!flf-<{BGv6bt%goiOJ{NlK0fJ`@pipr`3yob~Rz5Z~Qh42!Ors{Ax&s9@5V0AQv?}R+C)2W)N&UF+X#o=fxIP=RN}3gqfkYL}tj0|QO{D3Aku3hGvKmS{x-uOX*&WYu#5zEQI+7h~I!z_pRmoR^v8z%HZPrz(Rj4Ihl?qjMbX5`ot9Y|m#l8(mu}V}dj1Q}ZH?gWqfKj!${=@-}1=U{TDze%yXXp{ku+R6CWu-P?r#ZDMN<LpG+7M3Hv$+|vcw~Rah@JLQ9v8fqhD*79F<QS@nf|ww6w7NV!_i?BKni_3foN1#L@t+fF2&{cuRx;|$@7@z%XF4J{3d1h<W6cFTBJ+&7LnKsSSrjwU05~Im`A!wS|rJpiJE3E(VB_5Yz&1BD=$~&LeXJxMx)(4u%QYHpb3nmRgdt{xD4TpZtrkxudJEalEQmR<{BAaoZYI$ZolW%rtAdy!8&~K350^m9S!9M@;YlyIUvia=%C<Ftl<t3O4G?B`#L(RMBzm!(a-h94!4^c%MtnS=GJrC%W0XL5WKO3o3w@}b#KZOhE@kZDO|541LB0Mo_K5CKh%Wd?`;$hz?7)rq1go$C0}xVH!84e{Rze&UK{+N-QTO#XuCMR^6ulL-QPW6L%|4Dn<?M~s82DL(ALE|o?gi^Gy!MB9_pq_SXDc7*pk>F>Xo4j>N4ic=$w|pWmMzqNS@7sa^<}-?ApcF*HM94fFsG)7kx15K_LL|Ie1?}5S5bCz`HIXT#L92gP!7pE)di0X(Co~u}-zD8we&&n<JC*(a{oz-SZKeH9~@DeGdY-wfJu$arbByh?WocTr7YWprcCCn@~XcLhP}FeHcqnU>nSy3#bQ5`3Q1_-W%!fw$862f>K<Tc3%iQeJW|n)mn|i1~AzP%r1`Tu+-1{w<aH(rZ0BK<V#L*CXAmo6rkWDl{Dy^56$mOstS=5MKX_n>$=CC%wsC8->c8eS}L29{vhtV#5=YO?K>t$E%4|RCXNRzQ}RH>P)<X}BPluk4SFZS4LP&K_BGOQI#Zm|ZkLP}B(ItwJU;!tH@XrhPhOdA3I94nFH+`7{`7C0nePNe!D=U%TDL=4_DK`^+kPs5iYjb$tBw%7WY;5HMe#YaZWO5&LrcP0OJ<-_?K_WVfk%X&d;Eu##C`7cJl2}{=)>6KE`&dT;f2duTqVnViPyKpm`m3^7aO?~hV(MC?z<+D#jAuZ_-6GSG=2EwSv022%Xa!woqJ>&(VYt51#${mE}z(k4V<*7;=^0;oE%pem}L={1wLYBG$1Dwk30h8=5PvBfnCc;iRC^*DWms}g$4FNDSU9=@Yy6$&^4Z+Y*-gTIiLuJ6P`j@>HfCl?ZZ&0_5_GDQ%cEf;)Gk+0T~BvI{p58r%blDD3k`U_+t71dhs03Yq<4+z_}FoM|o+(a{n;kJ=lRT+gjHYYqI>SD0q+E7lKlo6&m<SAn!Z+;n`G_BuIaB>BaCN$-EO^zRk)63fF5h@k$UN)q5GW6x#?*#0b5R<)*XD`jE(Iuk%1ATSpR@5u~4hl^(|c_B;sEpJ>0;NCV~X@}kuT&~u1A?imt9mDL4ze=Kr8<s)n<9$g@P<{wK2u>FX_5_6QEPO8`~q;d8<ruqqe&27wEy@Vu4*mL3smyN|fcIrq?xe<BZyFcP>YQ~to{y(Nq1U}-}h(e-kP^Qzq*S?%!7Cbd`{s7Qp43tEcL>Q|Jf}%&1ASzd|^CD?*Mm<9!ErCokZ@BYT+RH%2MpHPN8kEyygg}FZ)m_mHQ_`TUYv3zNB}k8Z_->ZnbgI8ZtRi&L=A=v#bTRVTM@t0Bxu&rCk$E;gaW-8uaKro_#GJYq^QGgjTP7_9>QR7#4*fk43ZmBsLWXf8tNmD&1gHXk6IME3C<tK$vK_!wmQ5<<2Z=&T*a7~RY*NPu!76G`cX>E_tqOJ2Dkbw+oa9z4)W$OuW5guUXaERoC_|Ur#QnSFSA-UFWMr|^F^XPj*f!ma2^^1;%BY%GbYko_5uSP_T;G6$Rn5a7+@2-W1*jGD`e*?Z#r*%0$*RMn?I<|l1A(a|yI{G-1F|A~y6Bt^-fK>%;6hSp&KS&kj-M_2O#B&Sn2CZ6gqiZVRs@mmDHnM&vEo(KIN@Nmp^8s}xD4qaHc&+QY%;iqtrOty^%=jM-ui)SRK|#WL9%{*1>~nuI}LOS;7xbtWX8%Q$YBoGFTKUNl<?kR>{$tgUX>-2*ah$+?-{vfFzWw?Eav=1S^Qw{UFwWdwPNO24;%zB?_4Wc2R%HZshWte&Al*WNxp?LgyzsClSbi6^pGw*LMi3I`wvHiT5yqXGWG|x6s*tcfp|h2`ar9`?GZ^Z4r}F`R6`acb8=9IQPw%6v@S-an-ZlFmFlnOK;0xT57(RZFgPRzal5R>gfKuQ2G?(0C|z<uEo($p0>T|&0K#oY^F2tWbJAg(Fb72>HQS4`X!Zh?s0tT#D0b{Z1z9^y;A=aaA$=K+B2V?>h&jLnQD8gCULM}yN*r|7H;F9JRabr63Knl=Q^?{^$=4B)o#ibBc!HWJi*li!ssVU~WRs;rrCtTRoU}D(r)2f+DQX2{np^ao2##)i<Vld*W*~gnG0tmqBveQaWeQ^d<S>5~r{Ng^*uQEb)!)SR9X<~KS-sz*xUYW~3YGN)Mu2`67pq@;U@`6r;$~JNioyoWustk(YU8M=e6G#`vxS&V*lGl~Qi@2~G2VZ2ZZzIe*pM#A#gI*0V;H!E;*_GsO#)0^>4HU8Iw!eKbcv=jC>ezW0I)$K7=7+cJ8aNOeF%w@<#Z+k8z~RPM<5;b<Z>GHI&imy&q1l$2mSvIh(h5{vm;;Gb1J7bc}jVcWEJ3LA)o<~xZ23(!v8j-Q$K47sl`4Spe+f)N)mt&d_4Ba0igrxBElWL6CNiEM<)_Z4Gt+UpcT8>HoV0fe$9|WKR=+2<v(J9Wt#DQN>P~@i{OB6!)y5z8whjX{(J)BO)`XPI#<X=(5K}Hv`CeMf?tUi7+mbk*CBar#7V1SaH=g0{aMwh^ULDsFsH0u=tPLcgqTjqqvX(fM>3hl<er0i2SRKow&b(?m78Sn_cFehfUQ@e5#V9vwo|oXQT@5XrW(Titvk}xOg>#lIB{7ZIb<<``_)(A>OhMORaPPh(VrR<euAN(FeD;E4hRZnmcgL88!W_dbUL^2E@Y+892#p?9a2H|Bf&vIzdw4)z5Mu^BoB&CQYmBWrZ@A!?4<DKNhDHl-2rRx&ozXeg9}ua5tDMXb|!B}k3$2Tr^{xjw`K<n{`(bpzK&BMh-!Qvf?xRo8xY~EJPiWmejHf8xEY9aP$X=13t9nd3IrFgUe@H;`F3D0gg+(V<kw|@3IP#v7tK)RhSD2ndVUk#60_6%fD|U`*K32%``ISHX)GoKZVKXsi@Y-q3Fwb$$Q8KV_ULrTa*q0Xv3Qg2by!@$5%mneui6)4kPe#j6@$+|JU^*ADzL5zNfOLXxvmu+91z$`apeX~6f&&hW`f`BpgUF<B<DCZSHP+3fx>{U2~)99x>=?yeyKFb=OTpZjXFwQ!)>*JLkO}i53GU@M7}vLm^sfrFg$9*c)IoQU6&O%a1#0UlJm3-NW18Zc5@n{(-fellfTshqAG%cPOaTv)!Jv`>+Z1xQdmF)aj1q+EXx4OxjepOMS(g!-#qs4USPz3FC0*MfIo-xqgb0_1{sMGU>{A@+l!a=8XO(937eD8<1{tQHOS#GJKSZYeq)Cd>4F>DF4wN=ik-+BjQ6ks|5-YRw4MN8(P9k|gS2GCW;Ad(MWk@3G-<H!0Q+4_B<?7xD(x&c{Apdu3S9sVC@f@zm+llyzHwV-KU}N~E+Ku$+x&x}FB+P{=%M=TdpNy2s8_8{yA?Y}^5YE>!hKBc-AlUO%kr7VyZu|H=<VyI!5jTpoLcZHb~B1o35cU1uu#J=RY<GseO;+7DYJfkP7Q2a<7~q~gT@etbA`N(_R{LG;|=s|;^XJt)FL0Er}Dzcf~EC67^lP-1&B^&ImO3bOK>OrW>7S&xT#l>fw1Sa@HL~mri<uA`X`A=AV`z%(E3=%1~}9V8e9G}1-bHA_u2{DkN*!HlJ!Hk2dbF73-TvUoG>=g21&tsGe;aEC|vo{m#Bh<@tTuIe}f(=+@G!sdI${|{?Hp=mvmqZ2(v>yv#YTCx&)rUbSnzPUtTN=^B=qc;n0-}1I7q1E>4X^&i#(Tx-!SBj6mI7J$-1P*RX3{pWHt=zxZALLb2@KB%KMeH76cI9g7b+NEmgMkAB+HLU2<_^z8T3q%3nX>wk&1Y68G5m;{Ri?FucQ$=LHSHg3n2*2fOd<3tgwRU^gb$c5J1Sx&&mN#6MZ^*Rx4*s>2Yc>SG2W}QXP`lXD6>aNaAfKbP56UzB|CGR7n3RvJ{cEz|r4)DCqH9jhj5CHUja8XTDA!H;)3T~{0s~S8sY2zKOeTw1;6lUCXTWIJg$OMhob1I-v1kU^BCLOi|SA`fi#w5cKTGbMalDf(Q>T#S%b|{)=OG(6Q2E(cO?1+S}Qw|tZ);9|tUodcTh0!zvg<qTpz7b1vQl-PmuXY`S$$TB{p~f2<loUI5?&^tmb{{f#u;9S=ts~vu=*!>f4<g}yu);@)V;!4i*)PGC`g=Xwncn1{y40SHzm9xmLdS`y*PiKaZX3ta9~C5Q@L<G)^nJV>1UDsL+Z^>nJ9u@{8MhhmPNXyLkbtY^DxBN4!!4kxLKXoM%p>mlSgOiwr2X=>F8TfEjLG{;FS1`dk=$QRm`S#o)cc*22+Zw%O<Ykj(rfpYvL@@?0aTIXWz<$#0``Nji>@3^e$bq@>8WfUN^4@N%tV|QL6e4bGSD`5AAAvzn6L1^f^84qXnuTf)=BD3ZvpsFRd30+_3V9ERQo1LlFh#PbMidX1Tj5eGgu(GAwvX<Cq6|J`pwbR_Oj|#c2{RwBv*5Pnzo|fB$U|S7B&c;Q^|`owkUhAp_vBpr(X{D6?Y2C;ngO9d<zD1IP9E`4!IWWE_dh;R@k~%y6FM|r&EKfu5r(9BY%EJzblgtLdtZyRiM)?=QqMc=a`cUw9(vj$b5|-5^y%Z<_&u>P7u`5%^8jDIa`>N30~($>On8u()eH}h^~4-UQj4EeQem!gR)<SN^i8AxAPcWzrZ&gY}xTgMH8gUGO24q6So^%iLs!<1+xP;CG|O66l;gnm9S{g>^l$d#<_fRyzL6*>A#vn;3Ir&vg2v<Nj&gJLjV^E+B*JX{$721gTZuvZO2~2H(a0kmdjXW=eW;knCjs|Q=?R$+I%uOr)2x^@z6p8b|}aPh7N8uD&((AD1{aa{3Y^~vESzx;Dx`b^Nb{zNDq`Tp_~~x_4oJ93f6iv&Im}f?662g#!{A#c7y(P+*MP^Gq`Ruj<pIYnW;7*SrCy7y$CfX&_2YYrBUBpW3r_!bR2}vdej8Qv3D5kg~v;^I_h19rLN=$0>;Q(;bd17NgusSt5*_3<3b8*me;<V4c^jURL%M;zf}1;#Qhvck!p0QfL~dv(g41DHCQ)OH7)Sh`Pf{CU4`cJ+=<WS>T=Bb>qqeJ+GO@`+4rR%U#oqN<yXYjWN#aXRifD&AJf~kI~ZtHwwLE^v_z@caI#b#;L|Wj{XoC8T=6$dHcBAhO>~1>Q3_PBvAnFvtUVDb_ylPfQN9zL1AX_lV%z=jE(_7xNnP`I(R^k&0be!uh@INvN<~^wm?(oZT)1c2=FDQemn1PDi3Qc^8HZ&LUXBDjhPI37jnBlS{D{q*KGKCa%M6Ap3jdOA`*jWjus@F&t>3H^S2Pc63sNeCBtW|u)%1Ay@JiKO^i!(Nq+7@3W${FZ<->;k1XOXiL$|{z!=F?l;AQ&edrIiu{yK(ug-rtL!HDGO-H4deOyae`cIf#My8d$fbg#vwoTl@tZO->$J{MdtV1VtAV+B~8L&4hMOhkPM#)Oh$vZ`hJ0erpX>9qJ9=rj*q^D={=(|HuKC)(^x&}j{skQ^;FfXibVVd<f#y0033OacRGbYmn21$R+Yy9t>oxj~!2Q~bJNETOE^&-1!^8OJUvhoR}yk*ksnqtj5#@ST`sh(S74&?xY<3{{ISHugE<ry8SiYvfUHclTdLJ$S$ab<7o->@Fgian=8-k=XT;2~F7J*N5g`k&93jqryu+2Z5KVZ`0J`M(LXnW$D?4`AgN!Ov?>XIytZ&q9BSnFt@{^<dpwf;k+$qff+|{E(lU@vn(J90fw1i4dN-KvTWuMQK2i}R4-owri2ItD<$KLJ{<`%%mD?5jLZ?`pQ`j%HG=Qu96$Tm`X>>O$2ZlN#o7Y+HOhO;jxS~aS~1upWnD8D3UN)PL!z32kHu#ROjS1Q`~vFZ)=HHXa$)By=;}N;hCu^?Y|{MD1HC^*f$r*d*sziO={6^DSApRuGD9O7@3*$?KX-Teowo1%w-HCg-(khw>~+uo%_i$=&Y|H>VsUwnv`51})#b`K#H<u}b;%X{r4q@?n+9<nXr7py18RdZ&sf^Ebi!llxc+t~jsA%o=*YGVC7fC5(x8VBEBZKsk4Mg@adR?p%WgSTsbAtQf{*A2%aT?Tt}QhAJ3bAxpWVUGc#TyR%eNCoHfs@?AAxX_n=ZnkQs?liL2&+@O?2}Ik$15xT3tWoE&2=+Vly6#7_D%sp%^5CD2P4lbjTn=H2ow;&aL4jAD!(yOnePA=>Q>~F#}YAD#Cj$#0N8F)wwndxeR1R+X!X{DW!(1#da*0d$9}a0M*g7<Xnq4w8zk%Aj_c5d01d+P{XFGP>Y{>VOJ~4It)(lWH*766cKAem?rLRkvh<_wMQ+bJViCZ9YJarCZl4M#g0q9lf$hso|QzL>^y`45RuoCuv2xQpHQ>1^CiJ^-GdBbR<+9|JB42HPQ-7pHXQ4%=7c8uvdrH~V-UmL^Azv(V*ihWSygZpEIaU~ZLs(Rq5QG{ZGtmAGz|E(RoRpscZ$R;B#kPaY<8xyquq$0V*3wg<{&U3iaee@ml*uBR`T=G_w2fY({md1IXxp>c(C_bP2a12VK~XOCB)#ww^`d6_a3vHIl>LVF?{R{J6bk#QW@jL8I(CHmT&7)-5qMNrkz`$rWw4GV9SxVXSLcY0f_~n4#`ZK6}PUhEMfJ@%FquO@aGjAy|p>-fxBYo<fZOC9AN3!A!tv^oo3X2yl}pwY<ent^0o^f)qOb#k@9X<3b2`aBBdb?tLC@o*eirT$Wim+=0}Q&#&E@hB?<VjjRSt=l2P7c4X~a))a|nPh-j{ZLr6>Ed&A${_><CpvauSM*<)Ovh?z7orYwM{>YmvWuy_{CfRUp69&!uWo3Q#i!4m2^^f_9E7u5N%liT%XY|FwK=3*JTIfX=It}dzYGSZYn1M<TKAu^`-KxG7`6}6AQ>j7E-V_B(wsdvUIU_in6Dt4A*drJ0UyBScu1|PLU;SA&@qr#}QPl0J7z~fj<2F0F{&+3Oc<^V4#ljO?-Uy%eUWu#a(F-rGHzA}sxYrEex#}}zCF3}HZJ&+ji+L5g;p{kV4^+X{cXz}9{BPOgNI3tb)$ubSaU*y@Z!Cuh+{k$w|QfE|b3w1iZ%U`iWGbt$B@%xX>{XJn+4dP#eVHUKPGNhtNkgeTQ^tfsvRT%Pa@FRaQCu+`i5?l5$Q|&An2y2Rd2Y^o{*(NQSecA(x7gIl9N>Ua!YnfOc{}*Sjv<(*OWh-`1KdC${R$32!D|emq>JeB)6EsRUav5Ov{yliIGyGU$7eTzJ=HY+#ux^Y?fyy2PgZP0>12~dPnE+08X=P>9*kx|EF~uB!xu~iN7hGB2Qb_(%dCYJ5-x=5rdBdRfYc~%X3@ga+kUv1BkR?%6Q^+k(l!A}6_YbDZ(c<<580S$LS8Mu~zdiPD^LPm*`#YZ5%wLZf4~cC!Pr36kpa=)F$Z*O|(9@$kI}{5$ierBUE(bPQtxk8OOmsrid7civMd7es46op@geeYvE4VEp$Wz|rOTK%jZ9q8W11U1(SI!0!rsOA>cQ_z2J8sqfWB)y1-{)-V+SuoxsOQ11bWS?iIE+}~QptXfT(COTy->*7qK<q0h{qT$7Sdc%gCd7*SYuWRA4Kc$Ah(Uh(zW?ComdCUI+Q(OCJ!(XiY{UT>)(cExJ_Fme?-|9dL2CSkikoxeu4mGiJa4j-;nB$H;ib06F9JLN^QYNxGqM=T8UV1$gSAJyz?~1r0Cn)JQHltz%*KGLi+-9Hk>CiXnXVDN8ASxRZ|mTR5d79vU&|tgDx<M6($CmhhOsPGbD9&wmV#~Vx7E9--1kobGf{QytboUC$uAVldcnmMg#_<_O}_j?zgemv+U}vfJCrwNMvdt*-hC0esut+w9ub1GHj4q=d`0FvV4fIhsX(sW49kS5lm@6<T8jQP$8Uln=-!@<6|Wu3V+RF3-SbKn~R(jU%e0(vX-BoH0#pi=q-ld3?>zGMY#XT^dV-Xz`jaTg%(nxXUl=|3FH(XS=dRuAak?|KvY)-z}kA_;0HUicTQ(JCQLY$1pS;I(;Kj(UR?oI=dgTLxqJRK52dn?{co;zTVSBpx?S%EH$~urv@bQbHihM0<+Sa6b3?7gH9pv<hlzl@iB(}q%5O<-SQ+dh^!0F6q5+V*`qN`5K5+UWQix{M!i`wX`SU4m=0Qgb$sBa}esg;!r`(+DmMR)TB*z8TK6@PmMsGPWOkQX-w)l@C+4xgQIk`D1UiPbv73a!`?M=z3pL#F#NX~l|WhpO1YWpaOMArU@8g?OHH&KkLULfB@IBU+R6ay822w+swgLx?IpnezkUHISBu5iT-Ki`as0IO=GOjCpvC>S`|1klWR9F?I>gawJD-9Tb49Lp+Azy<_sxIbgEc~AW<t9sxM%%iO`JttMNxda8opju9<fuL6rVhh?^?;&yjV1=$Ph1|=z46=q;%Fl=X4E13=I;o{p_F_T!?puA0GQ#RE5l~rfPnNoidzNvKQiAf?9EnhpbVnjY=rtla=r0>dKcVSjfk5^(I`hJvXM8q)7BM$S^g1P_4$h;I=}FS-lH{PIu5Yt&dgCL;w>$;%HX_f{o1Hexj~@uX4ps(P88yU=f-+p$gW$G6v3uQPttIE@0c;+Upfe_bE{Nb;0GPuv0ge~hpbg+~9%%+R{Q#Jieoz7Scs}YkaJPG}^aMP*64}2*JMhmo$DAfCEm6CQ<pAnqJ3v?$^csM?fpJ-&-sS9`W4I|(4bw|~UVs9|f^->vR&85;iq~Z-e*~3e_OM_t{X6ezZ2d+75BhGUkt!vQCzJw*dFr33w3_z`tS30mLU<mL%QT`qC`sW>&uf2_QwuXNzjgz2PeiWty0Rt&Q69NR#iEkVGuP6HXy~3j*B~00zd(cx(m+`;Up|qUfTao;bDrEup`{7z#Wg!hsa`|h82mfq1!?ZD4C99?XCJi3H!SA0Isd?u_0n~g$zn(21RbCE|9ZUT8k*id%u$<f#jPG2XAGp>EB!$#hxG#06(@C|&B^tlsg^xhA&3E8Ul<npnGq05KSC&7Zt4=ywnh$CW~C7Cd|xmNzhAG^B}{8hv4XQ<*{Rnv0p4-KH++s{W@$~9rL;~&m=!oGE!$>KZIx16gakw~rd((ODwKcL{wSg*4t!3IfcXLFfmu5~uG2}qf9(qZDqy!5Oqu?eZlNNzyt?_vY99(^UrN=v7y2Pgz%_g4c4uu?2?gX_0lL^+B|i{rY&rly5dh!{z0AhPx?tf%mC4jYH39@sV7LMtgUA?)jW#B}4C41vQ}UdHOev+5QWES6qu$X50064s1|9-C0!IS>&8|MNN*JAMG0&Ra|Evv>KO22BKT1A8G@0p4T-WBoWzuThzN*apx6kfAQ-5<;WHb^n>26YGeK=J|f`rbeF)j1lzVEu-ySL^|sgaN}p3TQo<!W#<-JY3D9T_UJ_AJ?-H#^f=#2pEVc{>sn73L-Rl%;1k<|($%XS~i0j*ZZEb=)GTF4bz~&F}2q`0MStI<>xj=z8mh7N@$v<nmj*x!2$Q%^P!{HvS9gU!_myqPjK}79C7lR`bK-*4iuE?&jlcsUjgyyr?8R5@+MVWOOo?iy~rUUDid%Q>mn6CWCoQv(_}7do`aK|K2jNgFps&tF$EsFt9jQ1XDIKQ4=QYBZVR5uoY3iHyIOEv6*^5wtuQS;%9E_XaC9HxwU1c|Fh$D=IzM{v4t9wk-T%cETq;*r_!e)b9E@%Uhb=({=IkKA2)x+&Th@)cHdfO9{;zktj@4=cGFeO?(?ZtnNPQp9^=WWvn@24P9_3H2B%wUH}1^-X54jOY;8YV+ao_~H{$oBMKh1re^VPL>%Lwrbbfcnn!Zm#q{4y{g5{C=`U~l%{X|T3uIi$?d^VS>Lyd$eZp4XKH8~sS=S{l!+1ULZ&%5m>UTf;_s^3<<r{&I_x)0SS)#>$eJW(7BE81Y&Q?kR9#%$~vlooEEf&EPwVy+Z>#-9v^=5ui&?WR$xJ{wE}C4r(NQC%PFB9_FpsWczXE}mCdn9KT5Y&f0kQ&qgSU(D|l_6;8kj1|G!OjHpa=DkfDsH^6eol?rkd@`JlM1;;I*Lh-w&Dg+G#KphjxAw-R;U|<RtO*NFLq=J1?3FM&7v>T&h3+>gcFArVQtVnHg_Hsy4HT<TN{N){Qb?gp6DdkDr9znMF`JA{_mCrGB(M|lAGfi7$p-VL!XsVsEZ2wEnco^SYdhx@jtU|m6O#}ECoF}+1OJQbe#6rT0JTSJ7m%zWJF;Ut3c%xNE)W_jczs(_&i`ZHRGHh+5h_6Ykg=r>27`$?+}38r?_S2`-~N%4n^dYYstN0=ut>#ZF71NNk2}3L`w<_6DIQpRo&BxhwiNd5^|D))6Lq7)rjmI7s%3Vv^m^WH`yFSflAxu_`bsm+;>qIM_Sg3~Z(V(l`5k2=MB+q98BT?fQB5?<W;SfR?(4+u%aOweHdlq=s%bE@HB*)Stz!F6^w(zLgTe-;DK?twvff+!^|SYz4FHw2{!myE)&(!97fju3d`;|J_9}B-z2`P(WxL(_+Z(1w@>pD*iHgHs7u#*)M7`#Xnty15z=o951Q|@1&657Zu`VvF;{LYTw7a)cb+biG5I>#^E8^;WD5{IkTwb%CeC*wPd_SE(fBrUrfkaVVo2tsxzxZkM*7RmgGgtcz_^2>)PYWV85)yDTns>xb-d|K_`n}BBuZ!Or%CbunosY*NgQCJDR_$=w_D}t`y?dP-4j2Sb9Ss|#AQ&hxWFZ<8Dj^|;l#r{$0;_a<lvqrj4u_ADP-SCeqk@t~wNq|uzT5AO+5N4$s>V_~_g1%(4k3`9rJ&~Bvct`N^<2%ijTq8RZ&6v7N`=JY)AwGRIwx$+@j2zXQvrt7rqfJM<aqqVR>pjU-;|gnmANo@Z!ihTl6bR~t?!-JcKwp23+q(m0%$MYi|x1lyC-gz9#|kC?>|J{@11ZHcU41Sp?Ut_*G+G>tTn$^(r7G}n8y57%sQ2AFYDGzl{g;1mxj6J{{Ll`xvi%uO-xiF74wwR`HgXP%Jo!CK`d-+t30LnH%&vu15O7=DkLN%AtWRd$wcy+eA$eU2H${H*5_`lS^2X4nO^wdcu)|1Je&w1>+_ik*pQA3hz+PVp@wU;#`9@hhsGZ6vYu+|D>5`>_lp#}cBB|Pex#6M6jQ)KLpwSsJdEsjAJEakt?|>_hSRBNjLg_gIv(=?BS{?1JjLW!m&N&K?=7c>kdxq8TqY8=5vy#eYPp?^ogpJGSrZkN#47V|kcEmZ<XjEa=F^F=D7e#kbxl4n?P67WmW#jE+H{#8m^|gnH>cWgHspKOum+cX+dUgfg%QmrNmN`G6RDR?IrJg&@s(R0fwSpwHlNJe-t0Xe&*xe(e?>NO^YUHdbSiG=*V>t6FDq48R5VyXpy;%RfN?*Tt@$}HdYb&wM%au@=knpdw04Z!kGUy7n+fn%tJ#+*IuR8HM*kk(n;_7@GAp$BUaA7BpS}5>>c8vl_sw_uz0KKjGgYy3^H=pT9n)Ep^L4+U6{p1A*4l}wiKoBU+uE=Hrz5BDa_eo>Yx$h*UbFT7d$-Y16Te>{@y<7K6W5!ke9mr~KY8AJVz#^QyG=el&F<w*Z;7A#-guvnIV7b(C<hHl9PYh=hXZ4`kff`H1cFZ)NyWp$Qp6CV0tfVZE1nh93L{f>t_$dsJ^%VsRZLi`S7iagv*AjDrn3~4xi%7?zuaW1iI3304k^z~;G~iOJ88ghwU8uEJyOMm`OLtO@JJtzg`vsN@bO5wpUh^WGt!mOAWEBxqH{@=G+j|E2?EkV@iJ$|4Uvollu;uJL7`aC)pt(hb;P!PyiL!u;oUBBCw^<n4VBv&67d^qr>2EfQ8WF&DMPy-GGk^oHuIv~ZL?4*6ss^1#Ax)u9!4IP2Z+(ggrj02K*d5)4MNjL1&EId4Jt5-3b7Ex$4JG3XlZqzs1XxUaIi2cG@*<rN;Ek*l+g#JD6Enr2MUy^VsUs-kB5C=%R_EhOdfcG5a58zq#Ar=a#*ND2v$K0<-t0bl%jcZ!IBRr763k!0ttCk81o1ji9C!%AVeY$qR|CrVmYaRE=-_@lhFjSh(L@W99du@3+#XqglL0RL=GSTCQKIyl|TgrWkiiUm;fS5<N<mZL5LniqtV0>GGGL8*C>F<!Z=DqLL3!Uf)EYD08T3B;JO@25ZJJ=0CO0zxI!Vsh8rNEloSdgnBW47i2~GBp&W3oiz8i{sh4sP5|vn>7%D0>F3yC`34{_62#)|x0`N>I;3R;G2IrcfacL$5k8`M$vCgNhGXVes)3N|0Bn?SpLWv|uA+_=WL?n!oNRTB4*^nX`$BZ%xhztk}07eJ^00M1d3|f0u<0Z%_ZI+2u^EU)QodYas;QFSC0n&}m*h(M3&=Qh~nzpiULY46<4TqBg6s*4ZfpXyD3C{{lOta{*5+gme`sa-iyw%K7hiBd^LD0~ZZON>CngC#H)zS0x2RQIaraG;o(O~_tp1)SXlf>n&ehq+S#6Cr}X&Q!XFP?gWm$_AUA-iieAplDISc4S;kTEsb-pozxgY_tUipn`2@Xal>2vMAAm-P1da19n5&4)bK{@5LezOMxagDPER^is_jV;21V;+Q%A&fT*Kf}@7Fk49LM8AHGIkOi+jVfzK43V9Arqgj*DQG%QVt|DTm@SZ1W7%~Ft%Ew4dZw0ENHG~Z3E?H=oyMn490slMQJir5_d^~+x>1M+U+{>I&6W>CSKnHMMX6D>djULNpncovLS@YFemhOlkwCpn=Xrv8I2w1bqj6PdByq{&zZkLLq%d%STdov{>4<x)Tj9_r_xHHV3TW)z_Ejnz-qC8UNE3qIZ?;+OMk*sHb=c&yB;JhL|v3Uf}Zz~&pVZMb&-4viZtp7i$<Tw=@)+{>j9C)%BLM^+4046O5stH-}CHUcLFZIW;eV<?ST&_J}YwrM0`X-NK%+`$rv{*ws*6EE))D<}l^R=sy(P4UJE5h*<Ki`+m;rQ5hvh1rKlZ0>)T?*2~U)4VXXxPcf$1QkpP%QGM;M<s4hQb8=$!(Bnm$WmM{z6Vcl_L{~qW>4u-Ob~9=Kr#ZD!&UFLLim<aUz@q#}~O8yY~vvQncu1%KPZ>htiwFa6fdWGzKP>*HmF!i;a4QU`kICR3t$@?(MYDYHVDyr+#-Jbq)P1fXS<du~e?xq+X#ZzHl4q4;oc8HJa967<idU2`55>6P!$PSTtZ6a+;wGH<rz@fHucCq-9OCRiB+I;vkzl>QC1@DZ43%F}?6ozEM8Z9(YR(l{4F)2SHzii<^>q%;1N7qLA;JZqkC6Dx~Xn<A-A+tI*$sOGzjT>}**~A;oMqEa(%|apE$^bI@9RI>ma-)Giln$i(?H*moXV!(XA7fdmlCr2RGlkGH#rScDs(qX0Oj?6Po>)#Rw=LA+BM&9m*kvB|YdMzq}0RT)}8!^{U>9465)#i+k`x*0a<2W)$;1sP94rbFa$@PO~q_AajUQIfYKHL(Dq7}6h&MdFeLI#<a$fwaTS4_&j2?Cf#xG0#1fUxEO(kp=jqZjoP?T~+DZi)aUVv_6AI4dfd!No@b+PzqKH8lEW@yT`2*gVvFLTvWv>{Tm6ag40u*#E|kag5Q*T!j9M+xLrDX1VDz-{wh}OTdB|V43A1gHkP%q<1NnL4d5swVK4&^Dv%105f^ppwsRV-{~2Uh<#bp{PZsfnyZ0Iq4+iDt?qOKEXCY&l;MLj@8K&0k?d6^AgS!<%4|HF5Ndbt)J<xc>pJ)vgc2iYl5Vc^vXC1wvpYw`@VJG(9;xT-WZWHkJw9Y-Azt0Nx3^VP35ErWaUzRX@xN9^Z(*SE)fYTO+6G^OpI0lO14k;;US^F~!JhwQU+M<WUk}I|0f?}W-c7<X_hMZN2$i*tTL+LyP^BI&4h;vBSwbZenw74Tc<4N!m!~%~YHb%teG7ZdQ0Ch{;<+SKlRAJ;H)duuBc^S4#B~%Q;wu%o<L5UqsW{GS8*UxqET7Ha*dfc=&27DkkuyTUSe$$t@4-G0`T%REkJXW#gFR;kZ_jb_KSfkonT<(U29MeLZ%E>kNfIN<R8K#%(K;l?TYUCpWqLqC_jF*}`I{@g=pFfVBF^?u6tgrwj&7Y60{d|S8_dTMd*dv$hn_Qi3N)K}gKCKQ<nRq7!*#CfkH0aRyx)n`iCaBi1pz@q;{SzNxm#43Qc1Qb^=4o!?zQ>Z>#6@G-2*n6T2p&Tn>HBsC@?t407>gUpnx5d$_siJbd7PP3P0c{3n&g4g=;&DAvPO@|d9rq;wJS<YA;g6PUXcI2=r08G!yE7b@ep9n`kZ=&A>0o#`SCs(P1D;Cb_`R9YN$nEHrKWOuY0|zkrrkH&uiUj|M{U<8!!O)ucg4u0`D2wWccH}jX@=|w*5*a3~YO2=#S~wuj7)Cj{gkQQgnkfm^lSUtMAr&D~-siDcStA*q^Bms!w{9S9gDyf!75~{|Y71ceBwLj)g#vqf10?6)*bS=5=~t=`kb}x5*d?kc_I)7G*BxvGt6eF>P-vDg~J+a0gECa}u<Kkg0Oi>4w=cYIHL-!$>vy$u2o?cVKofqX`a!XbMRsVws~%-Gb9)rn?o=0SaL;)K1W~DS%<CknVE02Oc4vF{)_fdh4g`{9YC;|LacKrMhK?$J?zssY#rjnyJEESn)RegyhHUox#2~Mxn|$g01;s0@FfJYaeirDx;nImP-t1<jaiH!~oI`7LJ~DaVE(S{Gz=zTH88M%Yl*;l*8CYR<XikxPG}rrCE+&&&`RCzHEcx622ZHRfJ4S`kH9!QvvMfvK7>ujNnU{t1g8uzzjr8;wu{SxdtH1@wOeK@h9LNm7&OCNGSJF%OaTE4UDqj>co9$hKmYVTn1b0+2}}W28YCHoA79^N0v-SYK_qNZ=m7Cy=R586t!`Wiuh$_XcSR{$gixqvjVFjvibq)LTr|fb`kxG1?E76r622zCdg<00of9Jv2{GF999{*-G^JyV3i`G_L3@MGPx(ok%Jt9<EuxIvD*q<mlB6<49+(V00tf%fO>r2h|vj7;@Y#Zp_^ibOcJ4NWa*V}p|$7$-!eCptd)z*3-%3hg%w(xUMBPaU=qoyD53%k^NiK?YoVxVQp$X9nUcXgRw8w`i%)NwX((pnOer)Q@R%rV9tZ#m(b?CiLWE`v<|FCZ7GC{`v|1k=3*UD2ar!6aJY0N*!cOdX?`n}n4{)z>T|Xxo_7~rU$>F_y1^+2px16ylGB#%Qm|p7^>@X%g1-Dq{4eTnKmHJdcEq;q{Y+VLW?0o(;uZ_iwWl&YAOBhKtB}KF&Hv}H}V2RTaCyCQEG3h=)E2QxL;{)KSZSjx!NenaEOyl%xdMJF@vRDGkq9_fLDh?zZf>swz2*4TUS7itEu~cf6)YbKC>971Icq`B#LO^mYjx;S0PS;C0Le``6K7gJ#Rd1xF;*tU%_&bI1yoGDc)W&REr@%YZ1zN9bw!)~?X9&l%#<Y?-sh50&hAN^dyVh&JC0ayiBFUammwSGMxzO4F_X<c(3;+Ov?Ji9;5fwuA70hk19N5~K^r<0KDQT#yn6?d2ipvHiOKh+%3sCm@*M=aO#Y%_iV3k4Zj%2nUn`Na*#F32B#-!Ejzg#0$+9ly=%+ERv{g~C~!@7XEBo3Iy2>~NOjvPg<BS1u6B5UWOe#SPNUmxWcpDOv$N8`<q82&`wWl&MysEo`C;FG;sF@k_XoK@J19OqYa%lU?3QiE`hm-C`3(ahvCRs3JylrT(Vab&YZIeOx#azY-&*7=3=GAkRYYS6FB6J$HZK|V~03DU+&t|UAsu2btwoM#kh9}>Wz7Ha-$-jC6gG|DwGIOD-yc1*?$KJG3+B7ncj?uEHm<)eaTi-dm5I#QzH3+O|yFZ6#gTDQGIH4Y&Fj_26<@~%r4dKSW^I>U7~MvHrGkv&;PTKR2;Fayn{E$FZ2^KQKCgsdz8&eo->cLWCjFz#P+35*vFxyoml+#mHXlXUF408OPe;2xZb^n~)F3SqXWtB%W)((Pu)<-b;4U|Q%;?h`B<60-1)APH^vj2y~2uIV6LCWxr@ZfMOoDNR%uAN{%w!g3Ezx#F9X%)kYg2jM-+0d~&V8+bK!I%DFWa_K|}x|vhJB&rG>4L7$4;GVM^$s+XcY!j<#0YAWqV;lKaqj4OR7nCGqpMj}6S+Sqahn?TPt{L&&>sTlm?wNK_s0Mdfc;VA=0xu)rszo}WLk?;5l>F@_B7RF0eFRLH5~y7>B^b<|M!ocatNs9>MO{E(ddJoRFgy>YRvX~XnW}s;vRXbXtZnbHouv5`<4OdNgiJ;PqZh>6PeR8vf|m)b?fZc?2O@d4%)kw;Ot9$T2iYdV*)jD*6|?)To1IFH%8_{Kbyw3;L#MxjY0;OTE)EobZtS3am4t!D&ly{=F>hI9`viFf4fzaJ)ynM{_3Igm21CraQ?su)Uj%_qCw^s~+n@f*33>Jt)uC_5Ttj4F1f=?GDYA?E|JfKh1t(4PeC3J`z<N!-jY?t~<rz8=L`!~+LW2UP>7#XuQfkeA{$`f~Wa3C2=r^w<%}r0n9=RvpN>gLuPY?#hK6`W@Pme>w!4y@Gl{T2L-0+zt9skp?$Sx<M{_{7#0f3?xTilqXp3Pyjb&Hj{%3~JA@-K4fhS=KOAzKtb7}5^wk#VstaX{kVvLN&}1$D@ZcbkG@sjjaZp%$?1^lIQ2!Hq-y<guI}0f91impgcK`Z+-p^vi2aBbm!W(S{)lCl>6T6cmmUe8`B5P4lvvCe%`;xEgKQR>g&}6ei$JAgxM$E&4VT!Pb?neyg_c*%P?im)3Mad}@%8jxkyT*za95P&ehgRzW>&bpT?Hs^s|ty0lkAE_oZ9GnqGkS`w5<b{r=ogw~Z`BmWf)`A#6hk&d6p=VX*58d!0*G!*J>co&q7h^Q42l~=@EB^(<u2s1|@<n3@<uYN}tBca7Z4sbO=J4T>j+!pV7{ttmlxgb`vP78w5rNFL$E0=<XS%4uWBE*b>VG<Vlaha6w#AOZ0JPvPZD3xsyG|X^>0OJ|i`m)q|v|CyF`Wr9tCL(LyBnyd59_tMc1*b3FptcZHGB@syZkgKX37)-YHBqe*{@@^21E_TdeGI5&xGtRX#j0gPB%8~9C!Dm3T`FVLW(`|b??_E<8T0S45{<)%o<WW9anfcYS3o4|6wrW?_zR(l){lO3U`dt@g_=VhEF*}s_&agL7adi9->moAkXdtFhtSV=!G^lAinPSfLw+B-5Hd?n<Kbz<|AJf@3$~)S#oqfFu2MD&_@BoyT7s%V=%>Lsa_Te%KTbN8^q0G(`f`6A`bP!42-*l^Kl!?fd1T-XU;4VFb*RsFK%pezy}L_?s3#5HyxR5?2dd9LBX+_uUluGrFCPjFaPF==8~fKS9rNacLz11(IH0*(Zcw!e@7CIJ9}Krz9{s`}ltfPjrsvU2#=s-@8IanLcah}N{`F4ZMSn5!^A;%5BttIoQ0T-d{b_$s>*}cufhJNu?j4CfdQCE{!kb(!zCBw6XZR1b#-t-|UKTc;(o9kMoqB=Jrb@(<3}8e^q{{{L<?+L6`ve3QTE`29?5KgK#Ma<A)Ul**rsk6k|4Uv21{uBdXP7<jt0UNXf&sR{#!?Fi6eMWiV3^mcSyqU39N`w4B#h^QP_2>X!AfQp6ZQejZx?%8HEj;<VJ*)6DmE5b^ohXd@c=dmZx0%-%LtX;5*fducClctd_Es>S^YuC;Mi$HdBg&2>ntIVTd&QC468xALV@rvZEn^D`(dPgU`P;7x>j^fnrCXzjRAYXUgz;V4<z^E_KDe8iXOvs_x8mjC;o6)4DJywX_sA|WD2$@5s~R3lGmlBoT?52w!@!P^=+0_s2Fy8(zzd<^z3}QZF^!_Y>oV3S`@3d<OChAACBuoj1I+JwdG(6!>Z!@M1wtgTEBT9Eeo;Hax6Aiu`ueGu;56%@W5i^M|>qeqfSc5gKw|1ei0_$g*-WHuEOB_WI}yL7{Z7?41W5b-hepHmOLCx=}ag&G2Tv)xXBsH7L-C(wkA#~gKvG5+C|&Y!q5WcR0#KP*ErPq%n1Ux3u?mvF)4~F20(e8-VpxaY^ylh7A?GePqL$Q3DCXh!ZJGV9Y`w7JKPgS{9&i9Rf=J?4)C_)8Q^-{M@m4y&dx$FP@@oBKi((f<xiW>R5@0g(vkH93Uv)Zp>e&@bW|R)@D3-mkS{d95=ui@dgr=Ej7;5Mssf*isdW6SsjyQRxOc8^_RR!TC&k~qo>;iSawEL4S#X(f=qZ}RxOc)KL<VSS+M=1n?747{6ODYeJH^%TO{K`58ueP924K;v6@qGb%;B1uYqyT7bcd;OxvA-1`l4R!Ke^X|{!5ge+0wx*P11wPrl<*Jsd;yTuiavHyaikXsLTwp?jg2jAG^D^)b11v6!CD+cQEC8gcT=%YwL*Rh($30xsxk?fS{b11ID3`{(}jU_>i8|#;WYBNc{e=s}=YP8D~vD+Ekho(jgAEDrqgVO2&+T=eU|oa+L-2_oKLwuX+wd(o<|)`rIs(-=v42=+ZMlO=xjahU(|0lT3hT)ARbZ4~Nlu1l1}_Mb(p@+{DfFOF``q-WM-Bz-a7E!$UbOwPKMXqzbMGLcOSb3Ry6o;i2S3!<|8YihqMGP?>J`U)I^7bM2UJLRvm`=dQ6KL+6a}+Ycyrf0(kb#9x|HnH;Lc5XPZabg&17tvfXBfo^XXF|Uvcu^?Z0i51ZtMkC{#z={<REwu|+f-)qi_!(m2Nu5wgknUw5MsaIC_LGTlKhqNaO>4(b0~QT>|I{5j*UhW;sxfpuEX;6U`vxq34G-(FhG+3;(9yl#rrR3cjQ07WJvt7~mF-7SCW%(mqt8iP0zlcOt?X3D2%*-$akQ1qt4che7+hb}!OEYCY*VCO^GdK#RBPY0Z^bdk4kD^WgQ`VQ&!!R=2@0T_rbQt!rsp`7SB>qZjuc$cadjB95RBflY$mAEde|X)YJuiM`t0%$;l=U*6|@E>19gRrX06AbS+Rd6*?{DWcgYNJxf<F=RaGuO=D2Zo6}CyvWlPtN@|Q?wH+PzrqJZFs<H^}4<=sg&W~G0Vj-(h5x!p61M84eKVv~wMTX893e?LluJDpD5wkO1CqHZ#nW2bd*l2le4;b_2bw8zvfWdtU}X2uPF{w1QvMOQK^-vIHDpFQ9cTZ_?l6L!Zes+nxyZD|pO|MKA9#Gp|m!QkY0#-G=hfq%Ti*~v&0HoB8xVtYX5`%`~fa&UEfh5ZYVPBe-smu!U-knV^{<6$QRv%-YZ$zv;i`eISZS&V_(OpV#ZWlFe%Xu?{&Y|Pd3ue->KZ3sjlOddxyRgXBF%#TbXO)0)JXwQ&aS&TqXc84*MeWoUfKQSszg0M89I((bsBZGt7##VO}lgQi;t>b{Pv{g&js&EmIo;77iowq-?a@+FD=3`2j0AiBklca+FOqr2XER41uO%o1Kkg~JF-jDtCVh<jTOaqwT1M2wyiwgkIfQcwkd-zIkkdDX;m2Y1NG`g@C1{7M{gA$s5w?))1Z+UiR-4}1eF+#|`Ut%IZblb|98i{wp)(cYlY*LOwa%Nz?m&hmnXjp@T14<qE7m<62Z%oNH&^cUZwIVfeJJ*k3<x#^1sy?Vpk)t%H>J~*9XO~NNq_R&`fyl{5n`^KZ#|dU4#wcfz_E2E$4~_0&jsHS;c9G>w;S1Q@0GCTcSvGB2H4`iw{?TyBK=^JTz8?x_JkV~myUa=o<wOVUpyD4{cCYA~P=rDuq$mq5@42YBbn7_@VKuQ6iadMg#x4ec6+&MN2J9HaTAAO~6a|hDWqj^AhcCTjMVc!0jKn^y+#6dqB@QKSMX4{Xdiv?Hh2Q&+z7Y}H4HOA$J$hlu5$066!&pSl;h59q+1yvero5C7!Na{s$-RvG!Gr(IhwX#W9DkyzQl$kzQ<y;VK<EVI*BZXs`zQVYS{0;}@fhEs06af}B%QoYle-(k&@JF;Np?sFw7`fzGrOP*5~3i;e>0&yQ^A!2ql>q>f{bH(9c4rGwUjBsv&ze{j7QMksAS%4SrLQIE*m#sm(qNnqk-&(!9Jq~B&%uBB&ctwLZU2j$D&hvmCY-iRlPXuCsw+dPsTLU78Y!<0q<UGHd!{9jZq}n`_fPL{ZpCq&jEVU6=E=k4BZ;aJY@~Bo`dlC<-JU(E{U8tXb5yU&5O3`0!c`;tbTOTI2)zWFNQ2j&a#N3E0Cch+5YFdQ`jn&1HFegglO(WCwD<%jLH|coOwsAAWD{(VAB+lq%;mC<rIY@D7`eZ3*sEPl@H*{f5&_uqHj|cJ^R;{8~4l#$b)4sR<ZId(%+@ILN=?kMhDH%cZki`cDg$P$^~B2?Fohe`QuPmf1AoQy^aS8p`iiVl)q&SA%fq$FVj<n%!mWGmA3<)#}!-c?|`o^8CU50qj6p+oQ4d;ig&qECZsC@vbI_J4pWrv8Sw=(18-ZDHKUuCcet;61x|PaFLsj0lg7{#Y8oShI@;URM0w`5Rs6(W&ue%D;~2OG7LDh9n$R<=GTW=ghSnA8)pdw>gx2U8g5q9{p$vDOaW6f6alHEIT~r&R!G!t>h@+sZ{$N3%&9L)$uY$rs>7n`Ywo+>576D}n4fF<Hzw|IyL^n3lP9w&dO1X?A^=vCcc~rhh%#%aTi;v~Lpx1D#+Ld9DCqw4O8*ECoH`(<p)=1cn(WsHSvFrQ4^ngt2%FSDH=Cj6&Bdv;ejfHHZp7iBaAi2E07N(~?EPs)Cse={oj;Os2J6mplx}*MO{xZm_rfG%aY~WV?2i6N7`tRc%zJTba+6-7&IfZ};m(a@sl?B~><-yr|1|D--_*vaYJ~=Ij>IUz(=xl?kzM9+iM|FV1J#?#A+t7{&y>5-VE2<iXhQAZTXiNSSKdt@yraYb;re|_Eek)^-u4S<QaML3CvBl@{4GU{S9pSUhGzofDW}`m$aa)g!E4b4iKjAv3I+J}HplnN&G=ECme3CLOWp1h#%P;n6WEPun@LeRb!k$_I3a(mh0--F?>k@1cGLAFcN2;swO_s@uml>Du<}^-3Zv8hcmR>jVf^OWbmzmmxI73>tOkpb~*BSLvuPfY${Q|fiJ6OnaZ@faO0U&$82#Z2@%|)4bu?zHfh3oPSk@8Plw#1{na4$35z^qNJq}_X?K+*onDnMr#Zd~It9SQ{B!)~L~f^KKkk5`Ls-KWx$>KItaKwtelVymKPk4@bc`;2RqrNmk+m4enIun)lciX=h9*3=d2g|8%`Q>KR~OGyr(!P+nBfEk;=H;;jlQ^vscf#m$<<%(@n-;GUY;jY{W*#DNPpvG*MQ1TUaDo)M^gi?S+<?@E~)G8q9<%b!jD99@Ss|b94DTU@B5BrREcDh#T+Pc7qPF1qGTa8wpR8&jKLl3bA_`!aXi9#C&7dAC8No8Nv()TkV)^2h!rL&nR{;zz^3LPte0|8(yL~4;Y<clJq*`zCSz8;T2fZcJNkb!d$d!$<{A>Bm36A1RaU#?iz7m^a}_`(&esR)D*f8epMo;yGQ!W&~M00hK^epR<Aoc1^?vjM~cKGLeTI*eR3*2_z59$mq(a(P=q-I`)+s};3H)h%zKChJ6g3aJ+)Y4dF3ii~U;F)!9L0B&>r++uuvUoLItGO37!b^%z22$FJ*T|h%GBGv#z$RbMUJ_?nNBhKohUs7DAA*6-yY0q^xRKo;b?Eq~<RSy>IiUdC}X{g%8rO9by9Ju%v37yRohZoCv;#8H5z$v2YhEDOk&^|Sm7VMR`4|duL={?$6HeVb1IP8eb#fbWA`iN2{p9xcvL)B~BUp|kV!7zU(>OZ0$xF^3!v<A)aJ0&HgL0f^&mp)<-&A93ah&Cig%yK;z;`~F5A+f>vRb6xE6_&9KIl!_YQd;F)c(AZ1mcZ78*Z%3()@>IL@3)-afk;LS^^2MGdxV8H7HT^cW0C-K%TAmOykvmA5(nu3NstTgg1vU(0P<rVyfBzzr3(XU87mn<=e>zvpp-H`<+H&92RhX{Abo&s_h&E4vP?QDMLr)us#bArCPr1g-q*v8OWa8?U_{HUz%AL*P~w@zYb#BH=RQ{XdD5&!Rb9nSTF?Av4Q@Uk@G9Lh`{=|sneEPx*ZaQfAB`O8v$M=jt78NstKDVB0%c&+;!FtTiR&d{D*Newxus8*Ic!(<+JOI_^-X_1had~fOd-Qrb?>rpf&8jUEcp2z04Xl5SS4gq9eIaE&ZUveft%=-X-!eXR1qwS`V+w$5-PgpFriFJ+HIwPxCmebCuhkH+dd-)A2eK`{HzB{T;d9nBKuiMK@7j9T|^gd?bLb=(Yz@P^%2xp<@w(?gzcYEnz<6KxCE^hFum))MPhGK@g<I;$707dS<yQ|PAo%8>b=F-#TGxUFc>?;z$si6nu0SA3;~RjQR~cioWsL{En)ts+%tN%b<=}VUJo98p??(HQ~bI+Tyh-lPC>qHW4FoBOtH_K>p1-v)aqSs-@!6?cM$CrT7Z?~5|kl#Gz-2P<4&a?sLa=D;QTh~%^%cQ``F9u(V}wILH~FyLwp_~?n%9X`lP3m#|cSOe^k6G=<wI`n&!p(n#Z|I6p*36X5h`2@|-0qhyLQgGkAWgalM7NYxL@r8GJVH&*u0SJD8^A?m*tW<21wPXeI8hDgspJ{FPuT#K-KJkAU{Z1;6+Z;S#}>iT9m&l+mkqr3`X3k38-$^^mK4&(#GT>y!cCdEVC9GMyD9y0>QE=v`&12uW~qm^wPTPDG|!AUK=5{UGM<nCyG0xn^CJarcwwAH8?DoE;F&_0D~+AvvKxx_N}se7%Ksw}R3k?DVNcZ*0>E#v!joaGAkYD0Vo#@;A`F%?-m9ufXNk`Ce#D`6J!?vy)<QhnL4n0)Dc3=0-R+R{-zZ&H8G%ynaqjhONE8!_BP45?!x2`zD5hOPsq?5Q{-Bjs!^b2Fvr%#oVizi>obx_B=+2F}H84vca>N@4`n^7y~24s_S8*tjAeQitYZ1zGPD2B}fc%{&C;KVS)5n{LNxTuG_dnpEhC9ap_bXu8D8JXP(+f#ZpSS2QHc0O`uCM@)l=qQ=bYi(GLkVGil<NNWWunZ5L}zirKHXyW~Sw_!PO#JKwfUHOSg4VB8DT<j@MgV<p9cG47i2k_M}LS||-;)gM($Jg`A@?({p@pj(4c7E8TRI<j<aPS_wm+zVDWV(!}nRh;6m9|HBujO&4v7L|derCt-{T5Ac+c4Uep7;cPYlr3WF6xZ0@<@vVW0`5?EjkH^mpd3MuQ;aziJBs(lqHJu==dh36Nub?=R`z67pr))ijgZjtgA3vI3>P@7{Q_C|<BfWp>!w2AiV0!{@bx8a)+i^?74mG&3&a(cvmuRji#PAw!zzg~F_WWToKF1pbGDWqZq_~|Y5k|Ml0FsE<)@<*Z9Gbs2%DJb#QQBq>Uxm|lDKhD8GCN+Qd*}fI&;{Dc~#aiCmOgGz+zERf@t|WMpNjqI0O4@8;H_^>^R0Xwu&MW<?&DK#B0uGf(~op8Ek<7ic%m644@_HX-mSDfE@rhCy4-w0FeOI)#3I@>jv%1H1t*JOO#Ra4W7*DH}!5s-Vq|dkX&MLEkWsJ>Wal}dxdaNxQzE<=ye#rE13?Gk3&_otZvAZR}S+FC-aM5M4hRIuybPFXU)8D>r~Fnl;mHy#|Jjd(8kg9gi%iobrUfDnCJvb+lbpTpwd>4(75Ob$|V{O^4i!48A<!X3I(;%xJky%mzM1XUTPga>!C%Kf^#pbC<VEv#TALly?bGh_Z=0aMHcxhm8#M(uhg|gVwVzPn3$62+mMnr`Ct%5ejL#qH4R&`V9?#;Cf|8$H;k^YY5U;$_f@<k!|S9fUcdi>KMpV;PBl$>7(f1fyo#?sq2YTpP8qFX`<cdK2z{X30dA<(I9UyWIu;JaCO9?!j6<oov(1D=xx<76ZvRCcP(sm9W+IE=;~@|}{t)P4b<p8#CN>+2*MiuiRztmsAR>Y=V+bw|W(W4?9r<9U4iPaxe1xC47YAyqEB8`t<tT8c>k1?4@(Ll1uNd!mr(G<(1;aGLE$@|iqC?~G@bXVm_@D>Z!M_BHl(#Ekc-evW8WDojtWr_UCZ1(RHkoiQL4=G%*0M`9h^yHTw5$t0Q<@BNDN4Pygb?2Gg}?@&Kj#VmCP73QFAVOGR+gt19un^>5rIRc!LC;VWbsfqpk*Z=g)*7of)Q)+{N*8tEy4(i)d3;~L9&5@K6M1*89tENWh+NwrkV_rHY~#O#|Wf!d*#)5+MI3-7#buThq|b9YHFPagVG3KkYPBJ1VxJ4qyxhcQ)2KCl0;@mWJKh`q%e#De;f-`4XB1^kivZlNk6;VT*RVrE=sZ|So2MQU3Ow9j%<4&9mughFY%S;VaTw$nxs?WM(z-3aDu>Sev<}C$wkU#TNAdglH9y){QN5m$I{!}SOTILb#k$+$}lPLh}j1M1!@T^J+D!~@Ve<`;Ig?jaQ_W85k7$438uJJ)jqN!12^<7j}VB1vqV=ABwRnKOdo)d5gi4>=;<^-r78dZrj<hS{J(#8MkjKJgTJcEDGdtCl6ln!e`PNE8z@<nvez;XIpXVI-N&=;*NfL04~hs)#ZHw1udJk4+>`$(NyJL%GVaB#ZzAW(KUb&^Ba2i%27e%hXbxmvdw-NhiLjICl4b(d{ev7G16QOi1T}SiISUWGH2wE!?RcMV<9A9HIT?-Hzpzukj}IOFbQ2mrrL!r$HdmtKm>J_^u7C2314hgl!;!9qTI!2u&ai=N#~N$-0>7i2FZqq+;M&oK!1dS`y$oD8DR_az7QWhEsUyE>@jttIY3zKqQaQ67?Vws~tKFr|;Tc%w8~Oe&lF<ski@QLs9RhO(_8Z{P@?sbA_|xfR|49xTPyB_e5{)_~glyEe{Os^+DkBft`;t?oUY@)XAYpSz<%_qK8D+#JtoR=IXUFHCu<Kn#z|oMKAjr8S(MUs8z<OT6ZFx8dAww!`1PNac;%Wu2gLoc3|6jmB49s41@cK~vjG!ufX%u2vB2*z96DFShv&s)tKP{mftl7~U;Ijm>j#d6h=$!STDx^)wfFyvLiflv#=%^*|W~;^H+YAh+&%2GbAS~d6<g~9VM9p9Iz6J2xl_kQ`GJ<CPT6StrBxb*F4UHJ0{OO*w5nI9nrPStYutgtwjE;j(ItY}W+wOI5r$fACGwl~Nt%$PX7tV(|=sT3-%otnI86nA|Dm#Bt#lH^+B$Ny^19JmlBPSnYLCjnD7T;wUCL)F;ZcM1{$78CsHKUU0<L<HE33ym|fIBoBXneevl41rHOD^YMNe#%sS7S`5xn)M=^q<=Uh?sdGL4KN|=)?|1FBe|2!n&!$UG9IXEyz=|ZmkB@WGkUl$;TY0v4b-yybbfms0E#VLj@_tH8og3=Z*4@xeaS!ecTs=OW7O#D&Nlf{X?#XIwj!Bxydcm$Pzpe7%oW0@R^1->vQqD{gnhjilI{AW3${jP}ZC}4-v{SD5VGosZ7q(sef90z`Wy6Au0Qqyh?N$g5b89w1}*PKoH_57|pmCCWtXMrgoB+q*|QDgoN8C+ZRo5pJy2gIJn{2uE&rDtCuK$kI;w00TL2RVj8x{?|n9}Q)WsRB}te7fM^Y&8Ks0;FDaliiA7XdHeWV*X!7vK%+H1+K^6<l6f}e~hW14KrTqohk<$Fah&|Mz%8om9`2n0qWR--~5GHdI)R9vBHI<I)CpCMJ+lb1WA{OpeH~<(NoSfz2rZ-5Z+baxBR)PLYd%M=7g%}mk57SZ54x8ly8)mx38UeEl;?}Fjpy1GXC)OqmwgE|8hUoN<SQQTqzYGC=ANm#%^aT`gh$j&PrG$t*<(h{$^!ozW*gv0L{)1-hKk+v4KiT#7f3sPiK$T>;DjXdly_k!Fs%6A@BZH^e)!7Le!0Oi^y8jf9v+EJhc%K(RRM10y6ne@dqQ@ouiYVhU&JNMDTmuPW+oF}&Z%w)ITSvLxx7RB4&Hqd0+hhtU4D*cepB)Dd>M5ujoLw*4pk3I(()g+@seL~ItfvgO9`K8~-URjVdhPzNbi{q=joT-nf3?p)l{MMtwjP$Y2pggz(;Z6|oir;W72fs>`FQVL2!~URJmt04-jvoz66&n;nN3+YEtk^_PH`jO24&LjmTwORyn?oZ(o2}F9di!-2rgYpPe>mwy~|JdSU-<Mmi3GlcD7$TpW%31oc#K9tK52QCM3KK*)Kw#D}*7o2p0(w!1m%86PRd&J=5qyyGD(Lpsd}8zMW|}ta=k~!39jOcm)XZ_nExP^MC(kZ(5ie!k>X%dfP!Ni$@F<UvSsfdJT-aOaFn3!rhO~Uc=aJmVt9a8ml%Dut@Qcb9Wlr)7r!*C?lZ<Ja#9XmlA-$B4x1ujQZ84Pj7;OpE~tO1k3X9mzkrxJ9Nv+SOwryDRvxlip_~Q_tt?xRW!pkZunc*6Drw?1b|SvydhdLyqN&fDO5%L_pXs4!d_jK(Z<>@o;btGtDO5z8H7U?h5jTAH$YJIiEXNS4YqeI99^>j#UoV3E7w_?@T~;Zq!W@%d70jM*RXPLGFh}ob<WcAlZOK+KWt(3IQe8Hh_e4ZpmI3eqkn%_73h}FVI)n}<vPOfRzT?stg3NB2u0`((7q#UdNRmvqx2BBKulnW>G!)xc=rChc1&O41lG3W9f~h0+oOhO0Uwpb*)Gaq-iNSQ2C5+Y_8_=D6P=SsqtVL3m&tW<Z4%4PwW0hrNdo&Kf_(_G;TH3g#F=l^homkc(uIcn6v8(Fpq6`LUHIFIKJ|U4l;+n(P54g=k|6saMm}dnQotcxBTJrr9TbXcr4^MqAh6jW#$7+eA^ND-3{qfEn>DBJ04BKtP-p%;j`R|*AjPM-X}bYDo#!0K@C@4cyCFMh=j;pHK9+lU>lK}Vt({#r=ZBoty9ceW4ZvEQU(W=3t=p8bZn5@GuTYq|;;eb|FqX5QeiFhq2D}^%?4&~C*=vy4QFSG+yJZG<4QC=b?I;`R1Y2v?O)mY~2u%$+L0`L%5ueiKS;rbXT2?ayy^&A!1@4ln={s>lK$j9H$uHLZGZRAS^i8)=t7`C7<^KeDc*F-sOM8Mm6AA*!+-g#W(c54O$*Re><seBUqgDKNYZsxEk;iFZXB#N<cy$tU_o@%+Q4D1Y^KP-E;oEqubW24uW3X8<%#YGyD7AvYjHzpEdyE7r1Gi6w70z>qqa3`)?Y_tCmK`m5%59fMae8p4H6k3xNOw?<1!+US1m&@PnzGT+Kwe0_^309HzvFB4czt>2dPZ8a;bql++yQjqU|9~(F6A}_LQQd`b5vezK2SA`1##|+IyT+jMZ?Q41p!jIiazDb5vKjM=TT+hr%q<n;sFPBCC=*iCcDwPJEd%8u3tVH#I!t_cgt#TyAVv&Usf%(KSJNoI5%mJy`l9|gG<90@|P&?-s(PO-Jh=2s`nyWtA%T;)E5#65xzR_B74ub@+dGLPBE@`h*NnkAkRv$Z%D$DqG*@4aUIDIb%cT8wh{%y4a5`G{48OWbEAp%^FW`MMjz|=ohUqp8#Ve8zb9b?eCQm1Iy4zdegTC0Jy>?n+pKl>%5Im})G;iwc||J$OGsLe!+VHEj?;A@o-sYLlg@Nrm9$#fnE+??1`+%gH*6O!B{Op^&+3}rA`<l8hNB(K^l)?N2zRRJ8<XhTwO|l9h5Azq<ZAJgt*?O?B4i$FR3l2wR|TFP7{(t><0G`@6{mzEX(mnRg->e7&Uuc}m6N7D9Fd?$)1Eqpju}YnF2NK|18Nm_)wT?kt0?hr2{9+6@5aRHW9bY!N?T6ky~{Zc`ipA}xYvKs;8Spi0+NgeH=NTlLF>co<xRGGk|XB9Xf_b)loMwCeai9osLci<5V<UkrUWqn@{EaA!NC_b5i?fd{QJ@@Ox=1Y(;T`;GzyCKPYOd$Y(%-X>76j^jGYaWvhCJ|r|-CP(j>`jTAIpJiI@ThWJ;AL(P%xwvRzZ{ETcsWLK=OVY1_dSEP5`!>l;aym<dTzMnHCcER5X{qepWpB-i*pTutm1VLlVg2TvC0?E(n|z|5jrek*X&S=#5KZV5XqvX~8sJ57qhe(sCT=cY^6{O$}o>C#oLmSTjpMb%g{NYmzS$8w|~1_n~2n=5l<b^B$}8gfE;V>Ni!@=C$m1Qy@U4M!!W<)Zq~URF>vQAbEgU70?%*!+lugX&E9%&G5<E6?Ue8HL2J;YLHp%3k~Y9v;zJH{yusjI1Vw*JL9Ezj}!T|IWb&(6zyGJeT)g3M-IMI)v*Ao3DI7ICW-?5dv<t=jq4xjnln?hQxWLL0~U(0IIT;Qzm_xHI@vQwy-VCs*&K`tMSsqmJ6*QxHdJGGudTQS<ijV16a7RCYU%b3Yo-wBuUIKKm>irt7So?FIH8E6^Z02wJ{_PiN81Fi_p|CCPLTENS+%{2%5%yUYSnMw;HV|7e8MdA-p*BA8ZP&^q<6l%HS?Bkjb&l{$=vFji|pIj}-RIX_i7<x7h#L#@y%<)Hp6`p&KcW2tl(k$uNvsOZx@tZmL`WlMbMVr}}!-MbQ)H-@|HsVh%HqjoGeo%z-tTMrx$|mI|#;=kVBaCJaK?E2*e<KAJ18tC#QC(i9V4fR<aJOOTDnt{qCQH=EMOzp3UcZuTYxJ`iB(BWviSvB231G-RZ<5xZPqxx6T}=v_24uoo+Hr50us5zf0n7<Z)*EqnI`(xW-IpZ?(30H=qB^B`Vf;WY>cjI}&<Dp2u4T;cD_mG=<rRRD0B+&6TdxhD<PdV~(v!iE1q2#5^`JlAF_C@Fo_)HjhOyeX_+B<v2%YtMsp_U8Dr^sampVE|66K~<}vmrFybHk3;MXEa}50AB!H098y})Hl}l4Q~WP09g717w(46Mn#yvK|&j)aG`#lF~|l``imG5m0Zv;!$9((wbw580hA)^V(id0I4q22%jB~#i3p|}$OD&(;Q6sxLlAq=GD@9$m<C25@ma+WBA$g{6WvgR6Q8ak9$}Or5QoObg%v`O5<OTWK`B1b5X#^{91*Bd7jG&HZjeC&-LFL^EFmspYg+@MDheMV#aRvp*+vm;Mu!O}rPqEo5#osnUwz65zLqfod*KCKWeH1gG1lRnVH2u61cUIy_X_Ur%C{_pIu1!Q%!fZzj@xJM8K_1CwhxR-hGoKg7lDeH#1~f4$q@S;$g!Vl6vh#|=PxO_O@_2Aa3Kf@llw9a4GcO=*kS?PtidF`xIFgx<5ma;2gbQMCkkhd3DS+G0wv>i({TELxw6?_G<aeIBmT_Ch1r4OVF;S~o$v{ix#EM!gDo)<4FV7+PK@XCQD!?tuwULn@QOD=ke6f_JJuV6-KY{ADQ^NP0tDqql%|qgQfpGkU<pRpI5Q?yl61_#xUHq?%!?t_ix=QvuDhvl3A?2xPW51lVDlLP_=$_HC}2W8X{v6ye#LWs?iokx?)6I>>*%UKOQ*~N1T*RtVD;Y3Z~`D%)GbeGoKRMQaAqMUi*f^>{LJNWkI=Y}^hu|qe|qEst6wGx59=ZRqUgOmkU>}70IPNTeZlv@hun#}=8$Ormc@<TO>%4Dc`Ol29osLQ#217Wo(p$shfY9a7dp*TR(&ND`u$e(nwNzF0fGK<Laony&ydM<31m@Vr~tA@tCsEwfZBkqrXMOy<)1SnJI$I0!(G!Wqy(@hq_!eXRnu22;APKOgO!?XY{qRuQ}0+nh<#($?SHI<Hd!fU7Y+($SdG+ABbZ*SC>V!NE7i-zfoo6dU`x+q1S2t4+eh63w1%G>L@AH7c(<lE7jx2($65c0xN@<+Fq5lI7{k%r66;f$eRHB!-}iwP?VB4GbL^Q**ekJS^Eg{%=ptFtf8%7kJf7O+<Wj+QPLNW-8`gbq=l_D{6y~>xXwS7m()d04zkVk$Cf#(B+l<_zcukGH<++TdR9nnWe-HaTD^I&@d&H~@J*6>Y_~TubOZ39@5O-l5IwHOk{REmD_%#DyiRkFnXVK}nK;pYrb?7=ZSSda~jcx7J-;v-bt<QkuVmD<lC(jrI(Mw7K%b8@H!le0X(e5lIFtYSsuq1kvu`$)4h8CY$oWo^Bd5JEh&>A42bd^q_B<@UrW)wuSLBi4b;%&IS;xkv`jKyMn&Z<c7|Nmiz5_>f>7o2Rf+fp7kz+Ui?JkJk#<WaU<^ve6E=g#pcVOwxx-;yodOi91l<h=42(BmLNYYUO(Hl>EO*4`Ajgx}(NI2U;{gYYGnZD-+7OvI3iK&OeD+`8aE7+5;&d~5B<ETY-&%D1+lQB>0wfh4c%RpXEwuorp&)~(R2SjeoT?4kU#JdR5yD1h%6<RB?H_E4==y?28DR8iT3TuArlhyDwM(33jPkqXAu#-(~*Vti&FxNJ<U&4~<vB@I-T@;pYo&SJ)$5v=80BI_95YkUu=DajI#4qVh&y=x9-8d*%nx*$<<^i7YA52JoKgZ|ibA2_kI8eqbqz6H}8O4y?r=(lk>eom?JyQuj&#-7XDn-bao1}(&I^y}*gB07c611%nIf{EccaU;ww(P>bn0&@R*EOn^epH`YUY2$_A=r;0}hE*7WZ*AaB#rdKc?#cp7*=uNJb!1JDUs=TBp6S9AggLxw9R(Yl-PZdwXn0}f&hg$dX&mdt$?{eoa&<rG6O>oHYSK~#7?#>;Llz6EVo!lTP}{tt%^;zW<Dbi^?zrO9x&F!wkSLNyGz>Hzk2Fp5i+om-&+|vJn1kOO&A3QktGHGtEK}1Uy_W!(X7)Rrf0+)!=Hzi@3mlboqX~Qk=CfL?bI~-4jN5g7qtks^-7#8!C+ti|Y4-*)OyJ8bkbWWrz)uKA@KB!jY6?k}^%0WTl71W<Qo(>JT-}DUN_{2ax$Cea)wHWfDt1x5mbjt(t#5xRSw|%)LJ%Zl8O4SEvBL3QQFnCU4T)iI%HqK?LC|<4jRF|37|<YmgrCZuak4PwS_5Wdr>hxA(J+WMMNl_MQ;j^Trev!cBjUBJ#~^@GnTg}#;BDoHDi~caG2Vgg0Up*SrbHO-ETqwV;;_zCwL6UIS=!l%8Q+0EenCBwnvpeZK)kDnA%8zPh=AAS3~?>rxX1&z(k9I9`RoSG1)KN7-C7flhW)=}N^(~{x1>f8wgt4rV8L`tR%oetnw>AZ|Mv<&3bku+)i=3%Jy}Zn_l!`lDaw|5hh7#yT%78^PZ$;`F4$o@qreJYV8&3ndNoeUJuv`q88Nm<LlICH_2B@~R)T^kshQ`q#$Q`xMI(A$?ZWZsK-`>(orVKpJL7D*)WRGv+e!1GS+8qHLAVA1<N$(2D-S6f_;5YE=B)ZkIXl?_@Jk4^v=tAFlY6cl)^MZ$B|U~PIxWHhG2ca+GVH*K49YDw+SB@iKI=TrK6@lF`BU88HV79D(&iXA-D6|x@gD~}Aut%1$yFYg?!>rnA|C2*ex+0FJrdGlhWlqfRE%!mFC4*%b@cHAYo@*uyl*Wncj%{b*|Z~^4~?G+s!T)~+aRBuO}nYr{5J=;0H5_E`35-_E{j=Q!lO-y->AbQa5pbwcQ*iJjIBwDLO(5Gu7Nc{f86<Dc3c(?c^dE~GNR(~gr{##caG}G6yc~0Bi_3m>jV%zMq^~F-#o^C*Y_x`_pF$Ji%~Mw-Z0{bq1dkWSxg1OTL+hQo0lsl^poYeI4BpL#QMXHg*fC+G0rMzdnzaK*}V|US<PbPI}K7X85L31xYL~hQ=u-FaLss0yXo2#oBKnh^Q_fD+B~%=#uXpvYZFl8&8=P|0F9?|`!HE56e%_ku>+xrWw3(^I+L}P3Fn~J#&5q2k$BbTlkZmu?#Z7?H=*K&*?A1~jDL?`^696JUVw2rbkh|*?d@g=Rh!0qooCekU!1pdW)8usLzG<L8*Y7zb+|FXO0`>#LQ(76brn(LUiJkT+fMp?P3=zAVZl8I?zq;#LFx?k%?ENZsE5Mf`VzU-(c;Si?*1uulx1EaYYR*$0OsXK55N_2|L%xvSrNH;<9`4GLI6boK>+FqFu8}(GXa~1H!n<FXOCs%Y8c@=Vn<EM0SW+8tQm!j>nb4+4);ZU&vBGzL};Rp8NvlQg~%zp#G|K|kI!-s0k8@nOj$524IRK!qIV0===%^Y+f6UDa}i*v!eJCKE)0E*Cc~*1YI-*6JWgZ^s2mW?3nCbC<lxW+^4(#ghN55*OpS5erag>Ya|_z0#XSl4hM5JirKjW$Yw&PHCY0tOJ_r9+<M1ss6x2jlJcqD`YLsW{ZZU~!fpf8NzNuTlG*=(Qr;Ui5gjj=qw@2Lu#>MhX_s`5xcrFj3rjU%Z`mmOkh+kdc9^0o1-XG!cMc_4?L!h!G4`C*nL#|Nirj&$%?ySKv#xn+?jDSF+7=)~9(*a;zDruyx5_VOq`1D7OZ@RMIztof@hCOXj8#mJ=5|2l)XdzO}6TpzzU4Kww@4)itSM1;cL+fET^{x)21;{lr62<`5ISx*sH$x(R3`{vi9u0!;LtDfVSc<>tn_+>}p<vT+03_i^%5PUzB1w>khFSZWQfR|eYRCq8&&`p;Kld<|G>VqlzLJSTrvblYs)&7?*e>(gW8H?>V_}uhJ$uavo}f2Io)PJ66kgb=(C)lFa0^SDz5uJ=F1a1?oT0M{iRnkWoAzgFr3CP{$|PuhOVMQ5raou9yjR{d_mUGkt%~lq(8Cve+^n#`zI+YOB1WaNV~(eiq(2{VjtcO>;=AM8Y3flnloDU&ANFTI+{)O?hM$BRS}VB-W56Q++P!zuq=~TWzKX>U$h#_@%-Cu}JN$!!BU61BSOahv3~+(28iK#N|MjVfd3-#1HKE`f@jhQNzvS<(l<f&SCF-yVJ6)xoT<iegRHpQm8%vAaw!ihc30>v4^>cG(1EZm;3y!HG=Exwp@3$*}57d|DHmoA$QLU`TfpRDQG{GE)eD7=)#?qYw7fE6sNo;Tmud8&{>{%cpfq=qj$0`Z|z`(Bj0(uahAXo-=+9Z#dDg*&KwNs+l6XVVA^<!wv-qekXAPgF%ITpmBy+Qq)%vzbrtCN{a?Imtl{TKVuu@9a0gA6H>kJ5etF;UYiebCol<gnyrjY-r)jz?gk;efie0C?Y<by@i+lUP_h)GDVY8wb<g)1lJ!WC8CgYok^CuVYr83P$x9xl8TwI!0;XU~=J+M$ojQ4;{mXAmGf0cwFLqSsneZ4$U3nWY>2qBQnUbhUebZ-4G2&&l}0XUt5}sy(}PTcwi*>2d-bMnWD>EskzCV1Yxr80?C=`MOO|_c&VQzFro3rA&NS6uJQ#>m{@BR%JL)`QZvAaEnI>r#z{zIXaC3;or1{F&XhekM_ohw=>7O_MamaLT8Fgu^_AE?=(857Lvf%2O1};Ypsv{)VO_jMO|C+Z)fjKG*-syr@@H^m`at$=Gi^j4mp%|7=ih*&VIzbJ1l8DJ3WQ|?2kct=ZfSsLL`sf+s@=uHRY6x@ae%GRFYr~v{0}5{n0gQ(=f@Kw^K34$uK)pUasb#&HsI*<V9>ey^ap6LTppr4;o_;yAt|HrMAUlZQGq*xRmz(Y5%MH`S*B&CxHi(vmn|UVD>xN%b&d1Ek3nSO2ka(Ygy7upFp@9e<~y6@@BzFTaqWX}3W&6aH~x?MHVCjIbJ?B8)^2n#0Cti>C@^&!!qk7A+>l}!5fK6OD}Afc@cXKmA@nLWiR{gUn}ni4Xkd_mFgO4-05<?vmANR6B;uThu-FUsEw8_x>7b<((wZE+M4t1_k*I0I!9Y)Qf&ahGYLoL(en{dl9<*ezNLd3PHXLcHkUaja``1sNX96lJ&{QWNr~}MvvU_}-Ntk1G4#~}b<NTYC_btvh)7h?LH~E4)EfbgCFNnbeD2>j`VCb2i3SduP#hO3gZ_$?UDfQE*3S902rdXTnoXMA*22D~*bi`r)eFGp*V3F!<=KR~NI=MM1B{JYg!`N99Bj;SEa??5R*R*<y<bN;`;$H))qfp;u8}!;Lq>3!}i2;G{sIfAeENejs0bwZ2A%hSh#7TPM&}_&=(lA3LGE$ftg<%eJAunqe$Z*oJnFlMRJ`4#_pnr2jLqx&{7O-&l1U2auE24o$*IQ(>rIXuQ3xW>Wpa<^4W2}SUps^h>_Q$iF#nk?Imo|nZmr<B~dVkSN44;+-?TS)!IOQFgETy6REw*Y9lTPqI89Mbzv)M6P3t^3L9(1Pz5z=V-rD#zvunmGM-dUh{VwP60!eKqtA511pQGW+YJ8rldX!l4$Cb3H{xc~*Dvopr`A;`sH6Z{|`@GQ!-jukeN5RsKEtzJcs&BUU2Nde&pJsyB6@<LX;2ck7#f54pv&y<i>b0!%{ki&qP-uf{k^*JI8x2;4#N|NjFL;t`)ejC;K;LC<Y(2r6hPmbu#IYr$x7qJx#1QKUbU9QEL8%C{J1c)t6YGhbM4+~7IiBnpa<&?arVB4y=On9*{xc9gS5+@ZUQJFmaZ?=P!(E~5GS`YqW8A75*r(bNKA?+-AID#q7&$47xgDjCvslWw!jFhYWsoFZ~`*Apdi8n(sNJIO7KjPLG5+=XU^eZnfK?y>{d^&Ms5*rrI^jI_!!i<`ck|mUFlj&B_?#VDQT=<@S$)=Z^s+%J3=$z`s`ePtO*|6+OkB>g@NVs`J(qRhlZ*XVr71-d_ks&wAX=k2_O-Wbtf-RrDm)cpkE8eK31Ut&SAd~rw$RG_!NA}_G3=s?Q+F?Ub2%H%Rlka8aNH2{^dgO244D0jlv7tCW6jqQ*=tdWh?89pvr#<@gW(o|IV8uDMCurn69*|Mt&#C+-OTtG#W@YkG<#o$d_Jf$bLFD74(p=Rsf)eHFI$!yBKd%PBgJ)@fe=c_JL8NSy*K->};X$km;13Nwc#l(=)60SNQPG}H>Js%EqK*s9adOLis%)HM6)O&SK?@pV$g0)D;RYoP|JlTX^cL41jPsQ#9D3hi<2f991udN!E&{j}z^J(LQfG#l4Gasura<G&VQ@SPovG4O@`{#9aSBm;|JY~J_I5|0oCN@#(x6KD@!)_Rk9HnSh=r7D_f`n%2Q(26-xCHG%nOoWxth^<oj#{L5i&4Nu+x$N+#)nI#8n=+&{@hzAO5&WtRN6f449!3{6LaG1`(skgyC*7O<l-+AeVTxRrIy{iuoh}<RqjfL6={MW$Onn`TUKMYHvSq$Ez3-^<O1&*J8sfM9N7D;dP;Gh1X)7Rfm&Aqm^lFF^JC!#yiN-pBGhZ_GnNj0vMD7)ciw$EKSkr<;%lM2&@|^80dsD#1_mOD-wpN3-m4mHC*%4APSH)jlj_{UgtqK!3^YdXx8&HMcey}r0il&&A6DLB5I~($RC$mKBq0nML*Bhu`nNAy*?08*}{0MV3g1cAa(~3ySbME*}RhnH(L-`U0Vmz<02++B|NG*V3v7U<sF!J<x%k?>ydKhc=IE3ufq+sC54POr+86LxZ{HBx9uB}niXOqKW!F8{67@&rUb$-#x1;jF<%$85d?KoI`;JmfTo_F#q0&|;ymeW%^9ZVb<J`Wr1Ggy5uZ>PaPOX`1Yh5Xh3;TVJ2<p<-_|iiv|yq{<CtR;JU%u8r5zRm;)R&#n)6O{Nj|wNYo301`!avshtI{W7@~3ot{QnhaOYqfew7Wa%Al#f8Fm3=%K;kD;3Yc%Ylzzz09deK?GM0W4;vYQZygwprke%uzfC%uV3E15&9s=E^Sl6=vX@qNZ!T@gEhobdr2ilNhZ1rELIOGhm*xnN1SUiZRh8NJFpV%n<cOY>W-1=HOqSahu3^iTr>Yv94Kze$?O_z%s_N0vQXXP(<5%`JF^d?8Ii^8Wkmy*LR>5E}7>sK;M&ikNWAU=*8xa|WXErcn6pvqd;}QP<D%aPeT<3@ik>0qG_~s#}>|t1jffy#j@j&;T|Cp%Eq%%gCC;O2jB`Hzp_z4vKt*R4){HbTmQ_h^6AtHQ2Wej5q4}}7eYy$@o2@;7&0Z3N@>Gdc2x`TrVavNB1o58`gk^=`w<fQ{khrr<(xD$ZEM5R+>LMcsYMwdQ@chE@Yj9W6D3q@w~-t!4`j>G4hyjOXT^DxN-b|4305}!O1;#3h?tN<X<7M`^aR*13W7~$8_UWuhEA6xtHct8PzA-hg10TQ7+-I$mb;6p)%JN>UzS_|>Bd7s|<(B(sf1tN~8(qB9$1O*^K9DuC_h8i!$j{wA>!7)HI{iT#Dj*@lB%IhGZY4q|+(?)U5DnY`71~>j!NhwTID@`h8y%JA{gvbI9CUj0Zr?ej-x{{m@AUsqFgGMx6GC(jOvcNkw^3UpV_fF0^=Pd8#bTHoWN!4kHrfXb}@SR}mPf!PGB^;x#@*gBPNEqtlsLJU7ZR82b>aMd_DtwZyjRO@LhKU^)#EE}zFdHbuPKYGyP#f3=Qvm}a4iXwTL=K4{6*8fK1PovRB2{bgga!u!vcmb8Vv8Xl5&T-|4yIHi2Q>KihATzUOHcta;W53EOEXew!-K;D4jd5v6H9(Cu212lR9Z=j00O>|#598HWO$$eApyU$B2U=)E|75Koc{sfG@23@bhbw4@_Gh_jwG}fzTY}k;HzGFa>i$`d=pbhDX!5oE^bEIMebE(%$za5b|@&##&=EoP}9G0syvlUBj(W<+Gyia!I2tkLqjuhnf;=C%oj2h=5gtncPcQ|(@&k(Z+EFAWqcn+`&7pK`r=ibbfYV#_XV)1ipr(OiY&=7(&@}c#V}bP@5bme&ql0e?IYrZebw2AOCm0!Pg|hQH0a#~9d6Q~3)I}^;pO!=_hL0QbZL3xFcT;4c$rLuD0Q<V8s*%e441*7DsH72TVq#om}KLlD-u8S`Jq%C%Z^yJp3q0pN$q8vKXhA$d+wvV)+wT8OlZQc7ZAfSEdI5fDqK<--8iYe-WiSO-^H|gzck})&Q|0(Sv;P&UWnUzqblcjCiLbDzc@uw!3hhG5(}@mST2z;kYmJIIwFBWuJn6SSKGshIzc6FC-g}jw3WJU?KztEg<_LlXA~=rus$p<cjmvlIu-0p=_7=BdQWG<&I1;#Ia{)0Y0zEHuAv)0lTU^in`UrtS806r#&-_a2$BjDuVy7FKAyKjht+e}W<Dw^Q;cz7#<3(h<2;9PUVa+tYa=L&B84!_d)6oUyndl#MhmlNNgTcaNg7>e98QK^JlBnZ;n(}+$}>uSU=)~99J3g=$QO(jYzYoD8wrfiapf#u{&mH8Sr(^U7fgmt+2yj!b*F-Sx<DJJ%fw+-RaNfLskdoRV@WWq=HA8LD#h1v$#IP1mc%DuU?PRiP#6y?mIc6rBE#pY*U_Fgw)U(Psp~o~9Yy)=&|Rt#zJ-C6ip9P5@bl^1O4e%5Nd@eG?)p*m=CJ(ep7#4Z_tI@H<fhl@d);2lo;_={yn&7@&f@oJrH^cEE;gP}d(vkz@1CYIK3q1*u%~Okk+WFY(VsQ-ZV?a_HVzmC2<Vm;WRBubwH*%@#|MW)<D{Ya;yCq3F55F39ea;}G{#Ef)c0X?%dnBLKnEMvpWcJ*3`BC%NFl}nKq6`|QH)$(=v&rA%m`gWSa>q{vitxhyC*~iyR+<dSAJb&4(5-ywo-&Fuj1msaZ*%`E%%nZ&X0aQ&$dA8a#U<!TtrkE%NgcRmQ`b_>&l)y!CccRZ^o(dEMu2OgVQ6DVY56=$W&-LgHI(>D{Gt)J~;VV9F9_kZMm^tP?@@zIF$<<&6KSCYtnvAE*OjGClUz@v^-0z>ZD)&C-)46BdR%qqel6$gv}rwqz}n=*j#PIZ_21tVUCDMOoNG<F&L4*izWP0V52^jegX#n#|#zt#-wx3OV$(1x2`jB!zQmf8yjY9x=!ZsH>o8X-^A_Qo$*opZ1%6QFh}vcWNd^NXU$E}%j8PYIx8O;r(%~X`upbmC{F022gmB(bX{qya@J?(Kb2;ltmGI+8%bO;)wVZ&%enEKpQraUK3stn=_7^0B~KgkM0*mGh|7yx4IBM<_DarKVt+=-{)^Urw78{+MybY0gG$mxGd|!KMTe#6D)otLdm^uE^qa{tk*gDGH(mGR*fNp{1EWEmtEwBMks(i;94)uK(#w;L4Y>Aqr)N3m$jLC>T#=$t%Baq%TSIJ<8>}aB3FgYuZ=4c{*wW<+=fuiGQEe-YZXVE_UuaZ?R}HVBq2Xz)!pSNStHA7@Rh~t=g|l2`S#Y!2Y%Hg&jEqX-D$T2)G>+0VK>sd82=vYM`<5*#DpzwtGrpT27!SjM81}M^g1pLcuGo;X1{fi*!6B{k2-h_9@BqSq<aAxvGqcQ_*n61d(GqCAM@GiXV1`Gy1DRI=!`(6E$Hp}eot#Y4{RGMh)N%q{`-znBCt2pduIsuk$~)_Kr^yomE5M0ml(Q(wb>VW>%zR?*6m{Wpr~L9fO(vaP9(H-Us;Wu?tqb+qqFlCl63Ss52%Go>$|kU?6_rrXt!Ys?+c>tFTwvBR3Q`cODynj;atY-YrK%{@qfpMtPeq}smVv1_$;-UbFjpjQ&4>Eo!E_WJw3g=q6|}F?JfbE}O<>M&x9w3*Mfu@@Q+Pn5rI~@p<888R!*LeGG82?#9#H1`VXY5G+8kwF3Uc7aHyjS-cDgj)1ZYYvk9zs}Sut#xitnZrUEkZLRNu4T<cv~EH2$OiQ^w}+J^2pa$hBiB%8=eWh_P$f)!y531YMKCMwv2?loh(LTtNQu){EyHHfj3rB5EOz{Bf{dbC&#G+F9w-`W%hYi~jYcEu;Cb^-Ik~t=2qAGfOlQhM(Qj$w?AgQM2_e8a;gc^zTkkNCcFYs6>@(rO76M0>eN6EFzLhWishNPm?6q9>gPyRm)K1q}VLVQj!@(7#IK$5C8xG2m}B<*c7Nr-29kHL%3@ghTgd0_1GSx3^s3s)l1U3Sj<bhG3nXxlAdHudcxLJ6G+YLOMXHaL>!sH>!mi*Z~Fo1sae$XQwx9Eh5doWW8ioZm@;SdEEA~u6YgD<OZu4CF2slp!45v<-37{2)d?N;KxI-T+3>DB1Kx`@5i*v|Oow~p&9xt%mrB_Pg#3+#xf>t@{EQ#7&y+yu0qwOO(}C7D-pC1EMXCvM$ptOAFvgQv&9<`rk=MuFa_yCb<L4RbQl;bor;rgRMp(hrn_hsq&MOR6^?M3<?62XDaw<T3pMXel1>#?Dfi{27B?N^)Be8c)&h}B*p?l{7HCQvc+44SYi!W0YpkDHx>?Y$Jpoo<w8H%R61^`;SyG~_m<(A5+a$&?x_60`UVN53)hY(u=Mk`xU3egs8_c;v7M9P!TOG66?{qU+BD+V{)&7!0YuKR8TDgx>;?)=qWp^6yu@jQ80AuTGt=bwBFl8zML0q-KuQ4zwy3P0Hx^du|w;LAPXzE#FOyud$MOdV&J+0mbO99N(QX@;hDy1i%UbTPK-rA2f-OhL0*UeRf~Fk?QFSw4bLw`5z|k&`XjzO!E^Whu&mVn^P+X#~a?&WJn)-o&_aokWmrUw^}6k#pjxAuG(&lN3AwOd;wI4YLuS@6=?X13H;S>`$0#N|S@fNT5W9iDjozp_YQLMl{{yF{yA>!z0qJp;j995)}T+@}R*Jgi|*Xcs&I}hLh;^g7BWu;;Hxq;@Bz==6^Z=hQ8HtAd%6E&ki1ts&@6i%POBl;mmkJJDbq3-eh4kby@&V>fy7ULENX9xtqUqVqi%NLfdb&kiMZIrvq~!Y7bn(8xS1U0~T&I<>WsjcO}$h6i3!Edb92(?c1mcQpfS(;}bl8V9~?u|8$ed6VNzFyk#Z?|5~oTvNAAh!M2lwF7WwHb8iUe-wS2bTtB6%HHJ|x2|R=suu3{UlNdVWhfQTv4gs4%7bL;PP&WtS1QytYVa9Ade||RsNN6I##FLE~i@>P`!}g_@&*^D(zZvtmsxvpKlnB@Q`vy7_{%(6mN4t4a%b%D%Q~C8_@PkbL?k6eQdsu0@LFO6FKZo`26UP<29^2KGLIi1|m27#ooeF^mQ+4=DM{)RN*an!;a;!pba>Io)lx0)MYF;1E5c0hI+%%0K;|T+TJ)Y&F7Y-!wI|H#<zH>#bvXNIlLY65WQ)O3$L4o3%W<ku1c)#`|<Y4du^I%%6F@|=RhMv{=AyM7jTB;$qW&&XcCsd1!S#VcWt&?2hnTA&^&7tq&R&K<;d`Q3{3+7)%)Ux`RH*yHI|1j32GZ}D@*II94eO;a?hA#b_<f{x3Y*z}hvXrgh-HYHGj1|+tlyCnZ4Q095#8}_{`h$f+aU&;AYlgf;J`pgN9#W`Cu^A(J3g_OWNJl}HJKHIZ0BJ`OVMeHx;l%h{+>TlBl9umSUWOl%0FqnF-U358o2lyTp?|$1yCoAdZa}aLZw6ALa`x+TSZxDk(n+VAyS;vp3Jw5%VUuDcMglrJktOrgi|7T3?N^1ye9P8d-Q$+AQ+i`;MXxjEtV5<efd24<j#!KDeT!Xw-#>u7y?!k-Y?oN;xtrB{g<qN((3L!#N_Iy-jDuhUnZnc5roS=x6Jsm$OAv$|_0(q8CcR?_nG2BdU5fFXexB@F`~)es>;-no34}5;F4$ueySfxA){0aWVT`djC`uL&FGf?2s=wE09%#rI(@6<Uskr1Um&+eyxFARBf_$$Jc+Olvo|8Z(d6<&<6j1dcft)1<06p2oT{4FNQAx2Jl>#(@Rr#8Ug02LHd)H!75o3LN2-_p%JI-O4vts_y5IomIJ&Z1Y!XWzulMTB1n5sWnT1jG?ikU*@UDJD@zEKdg65=0^6)&cYj3pWIqjqB97^RclVEM#BNbfEn?Nc@&j&<^{3qcI9i*0y=kZ8;cPA=MFTSBG&hF_KXWq{{JU*oUT7l++KN~FG`9YiCH5AO2_oEu9#vUxVlJTrnFauCB#Fwm%hV-o*us(xquh9&RpmUkDIb81CqsEb#~Y_B_q>DT8%c&W2@+Ox`e8i4cokIlH0p|vcMMm4bt3^FbqY5(MM3@?X2O88*Lp#8mOnIFP13EDcvcoqvD{vpBdUt!Q|rnp~C&hPZktwSK4D^{GY;jsUCXotC!R>#6gyaMOa&{#V08TW$K_Y*IIFQ2J%OwbiOjuc51V%I|B$|}UN3iPyCUKR!&UBe}k7WPStKxLV`wSUS!+BB>l?~KA5xCblmxnEn_u3>9PT-U;!GwBb7V12j+;dEAfla4yG$Hpi`8EO`I5jmwA(=hV(b~$i$<}mMs`MkKOdC1e*J*LU+g=rCNdKt7(>0mKtXC=-T3p=${BpZ189Oc$^IX57PeoTrVB4Vgkm(+DQU0ext&?^?is(C%eYsi5G*!>mB3~xr+scF$eeqL{|KJM0U;_jktfbDtu=S*M=L1BMpAT(92`X^?$qmqM;zMPkEIpsWIY*}rh_!<$Og4TX<R5U`5z{qEuBP7a5!de*wM0qQn`kkZ1pIAniW}jDGiAhAjH5I&p(3>L9e?=q^UDsm~4(*G~91O0DA4NU14Q%mw;_=v+Ns$+$H$1)GV|bzQMHy9q7TU#aa$8{Gy(`TnRc=TgG-NRYs7@9VU~l%>1W0amgR_gowVo=y*l^b$m@_0OebMJrJ>5@Gj!|#roK(pMm*U{;uoroRm1tO*2L{Y>|8n{RS{*i6g>)XXBg^NC>V}J!rb6tvlZrrVS<7bDoigf&i2qIMvFJVdcx|KyYmWZavt|S|5)tN=u_*b(yw)lk!ejFHS4l&K=soyj3(v^v6a)aw4L?&(Rkakmky0K)F)2VdeWEs5&=gahWAV9Drz%OcB*MoIW?>nS^r-8ZkDiu>_N2*~=_5||CQw$X;f7Bt8aI=D%atSYF~a=9949vfAvs(m!$Go<k_pt&-f+e-XNnY=zni=B{<2WSlFIH|rSzX#jw2y-H{ElQF)nn~`rwxG8vi0+t~eN23nP*`@+_2m8-BpgJIaf4_$B5q2SF4=$8|#|K4X28gCjK-y2;ft*l<?}<1k<3r?~!5;cS<xC5=`x3_7}uEj;b&ijNhRToNTJ>q29)%AE?n3Y%1tyPLF2J3BgL^-vf>PCRg9?9kHl^)-Hp3|-kcZv(qj%63<@5at>y42Df&?B!@EjzK8=t?<f59H9nvs;r&TFZQ~43>f@4$voDdl{#uq;>Np5fBBTkdc;C9MWGBZW@KC?sr$v+JHG{Pg74tf2E{>B^ZmV53|MXoSY>JETI`NSHi4SgI~f<38CF(r<R)EjGR-W*fkhgDTogl%DkZ$0S$-_^#S|>yO!<*zP?LIB-w0`hN6>rS6Kg$pXQW2AQAu*c%9J?H=4iT~+84?f#j-bPqIp0!rbpYv>Ur4x`PdSd(yX<~Ho)WJ46FwP;QF8t$2z7|hEZR&hf4ggJ;zn)1pLQ=)x$Eh03#SMTQ{6xTl7*YKp;RRIz!wR>ln{Eogqh%Kkw~Q7z@$_%p)r`Tm!!W-%0~Z5G;)lf|yjs<Lc?o_@$mE7#>Yfqzw=iCATr;$R9Suq1l!_o_U!tdGfrA1xOodcj(;N9)gM%nOz;n9ippaG1_dfK<LMwfMOCnYU7h9Am2`O7#B>DbP&MaD2#<Vd8l|1v~?&E_Pb5)3_pwS5DgT1@-p2GqSeo%sM4V^B3TfTcBO9wMZk7-33`!WvEnZayHTuQy2ns6_`Y0x_jH*J<lh!Ks3a050qj8C&l%}?Er1Lv4^?MDn-JIwI*d+{U}|H|)h{(LAwWv^k3cXbP~4vZBuAj9@QN)zPjS2zU;LEw-;ey#|9GGiL6WNwsjWsG1IKc~g5!;p%Tu}jYQxDLkzK4s6tJA(uA6~?(*Pc*l&w#s_x?c*{ucQpe;wt41B!68Y@*KC%y3#@;wl0;PSamkTK11fh6T3Z$wf$pYI$Hqk78ltj#IDWEdLQGIzcnRC7+i#l8Zk-Uud2Pwxs4i34?zl+yMd0z$K42>BD=|E75TGbZWE4s|YXJ5LDwJxT^)UGLpIIab)OF=na6g$0H0!)l$hAZo{*-4h1DKZ1kRF(Q*rh;51?NI0L_Qujrd*Kv7=hpJPa#MNorU(OS&Xy*B6g^iLE<z11HGp)1mgZv0|vpGAy8#8DgS4mu15NDc=0688-rufLqY>N&7zB#oU;1DlJQ0bOmHzaVVvna#{TP`#RVra)3!rXCpB4**ocL5Vd_U-9-^WWl6_4r8RtXXPRwFht#Ytiq5#gbygqMr6K5@$NCJLSZ5K;|=`vb~D>rB;YPg7}_U#7H7x8IDzVb^+X+WsMP90ud$$gi>|=gFgZGp7IT6U%UIreR->tmV0vbBDkrpuxFkie<B4SQ#b3y#I1NuZ>3o<pGc5w_+Z6#PJvmR0MqbX_h@Pw`x0|L<01)<Oa#P$2wOInR!6(uV!$&z2ZeT;GJk=zw<_D!EG|l$+xC}CUG@M-`?Ij>(SrxlsxALm3z6@w}eBH9pD{nO>@&d8ZZO28@6+D&jx@SNoB}{K+`H+~hwkj&qIly0>um#e2dzsQT!o?GDE)5styltgW@(hBqgIcNEmVfEJa_ykEi);B<V;gOo(w$uQmC7l4y^#^?vNZ1|!BXfWr;%0nq{R#igw;I)7@H;cmo>4L3I0CtzTXfRr)I`K2u0dqs79)5tWD*A0xZ;fxf*45ch91rxp%v<+oV9n1}n3NU_U_dPSZ{)Wgd5q1YydaZov!2k19*^on{RC>Xw<_3wZ5RpTSJ3an!DWrsr(^jqK1s7!b?PzZC-*8r#U55o-Iy5oP2^U8-%X#Ol%Ezn<(c-<nvyxd>kX&6EiDq+6Wu!7yS9NBWAkauBEu21?_l2pucRE|Ur@8Q0<d=eA9Kbt24(xU9BVp|uA!`eCbBnx~v9;aSpAIz!0OQzY9b)RNb_L?_~{LYezA1e*b0Oj^ar8V6I=R$}5#9^*yXd4ec8>3~^0bByO(QoG!kyY5o8y0#)az@kuiU<lZCG~hU{uT+s>9Srfq6VeYCt$!0EnxM5~;xNz=zUADmM9U<2)M)t!2ah=zu+Yr(SWxrfgu#}zvU#$DlOZtR;n3~F2jv#sThnQ}3Xrsk!0S(Sg8;Ayti24VbAw%hH27clq<e?1lRRbybLl7q+I1vq9oP13PcYMn*8=!r0e2SjuK^4k)W+m2W~BKHvA5iY(dd&;)%4DFytm?owJK^PZd)g%(-K<a^wYt~KRc~@*8{#Spo++^k!b3fck80NB}n4Jac3^?t$tj0cqUII$z4i$=wq8)!hfm-PkofAO)T$Dz?6Xe$Y2wfr&emPW2MN7(7`y;a3U#8QB~^aBW_D{T#t1~33!r1dM2c_1nWZ!aj$!?6%o2vqrH(3{Y6*+r%}(^t}zCdsb4z}HG#qkK3|3E3SQ;{K{a5Y=;?*GH>k4PKBMF+5_{@&|BdM@m0gTkwmVXq87D$;GObv5HTgjcDS*0@9%__Gq@N!`V@Hoky>Z(C$dSxWZE9`?8ZYt*;ZQCGJ7^WfrdTHwAj@NFN=G?@K?OiK-|oi>P#2dPohJbF9}e)zI2s@H8hvJf2^n9iq0YFoOgf!D_Qy&|{XC873xw@}!UjCF>jBknxtN6#CP(PZ7<r9m_Xj)NFlTsM{NfaG5E=|yQQfv5KEa{(wO+}qZTIT-MQD+$F}#D8Rl7de97g<4cDQ0?Uh(W^?54Xv5&gsK1n;BZ7~9XFQ}pZKa1?!HlpWA0uncuRZ&<R=tVdGz!vO}G#b%sZ-${F6m7o$;Er*a0k{XJLlZKnzdmF@bfXQVP8gIq01JakL=Tfug?_o8#DVdP55{slaOvHN4uz=HRjM<rQPnLZU(!JN9Ch<S3+awym;a5`YtvsO-$j@$H%C!H^&#$}I_xB-ja+%Zex<H$e2+`;4HHgc3<?npm33(-hEIFi;tNUKO$>m53hAAn9Shl-5UQ*<4Y|vj;&>d_A+#RB4cG#6~&T8J2*}Ou}-ck@7L&LyIN`SSiI5+&*$NltMHVgyaBLr%Glvg&8#!ksjEa@q@eF7sGUIlE4CN=XQ<6^h16+|v3*G=o{4=60@S9-TSVa^tT5fi&;C*sur`ko+I89?BY8z)@njSi=Bkvw^*vIzOrwc^C;?}pyD$r);0k&>%1OD2$vximZWo2H6`D_315t0dt-j6VkeItVH0{Vv(jbCOdtG}=Gy8|H;#Z5k7{NH=7X^qbQ|piy3-fjvvDBfeO;DsgAO4nBddzePY|$C=}yH@67}-9{ALhmnKv8feXwxss1H$<Ap<vDk1ZlQ#ewBK5??aSOCGzH~EG<}FbNE}!42OcFdDF%Ze1Y-hejWy+HafmCx!bCAaHSq4_ybPe>Dr9=(VLfCW#yyrNGI2_ZBOn40Xqp*J)vc_k{g8c4YSnjZDfj4A<%-3j!R0}N!@~OA=1UCuWl-D9zCVMqh8@34ka?j`GF`gdn3HeVMlmTD>MO?szgAE#b3`0j5c>NQw<X{3U-pck-EXrp;M|rngcr^Va7(=Y5$EAib#jjhVU>cwYVeD=+XsJ-<kje-`h+%W*tR<qX4(2|hdahRSV+G<mfwqmhYCK(?(Qsuc;|V%m^n`Z8X&b8#xYe*HV4(O!YT0wNB5X^gknmEp7vb3|vrId8lxq~GAApj5W!&E7=x8%ag07UIcn@2@Od<kwvF#C6I9PKKJY5y*kMbrgGnOT)Nr40URmcRFfbYx1aeB7R2<h<P2F!j1**SXcrrt8hGO}q9k(FajK4dvQR+8Fm=gt9?w?K?hIB-^*oNdvFVdlj6JoaG&JcHVzRk?;?9hbNBxSK3Zo#Sh}&wj)Y?zdF62VW+)*-k^Kd<Z%ZiHS@PY~@f~%+F5J1!)Deq|yuYH|oUYMN9B}Vd!g6JKBqh>!Sf3gU^lgLNh~m8RZ?}GM453gA^JJjgt;aMIVZexx0Ft$||ai6DD5n)l=*ktRh=8L9N?1{04mtm&cF1OU(`ooS^8-*>j9AFb*L{*C*V>iJuP!u*B?65;?)COwzZvqZ9VLlsT7(1N1L~a~y{@u7m*lY)NXF<IbQ<4Pd-2RK=i~NDQUs1ZKRBYzjsgV#T;1&jn<I;}dSA*I`*%jdk%VUHuzcFxD>}pudaKTS5diQa)xFR^t?Cx{;_bMdib8kviD)Fbb!eO5TKSh$0RXOvh85*a<J~{`D2T1{-jkab7YBT+~E{-QQoQ0sFs8r#!3IlMLu;!ZsLt+7oV&RzV~bqrKmLFn_q6ZNujVri(n4#8W}LT4bvTKQ|Fns?S8%epESK_oGcuMDm+O;q=Ei%&-7W*wYVifP`Ivtm^FM3HIrJyEuf1tVh)%eqIkHIhCWmfWj%?DldEw1LGM~?uRus7jH}r5V75zJ-u3*$m7@a$BxZSFq>L;zeO@Wirk9<=CUTpW#DZ80|R9Ouu(8I@w9w8BlW66JatKqdDdee8AlKt3-v&T5@L-kJdc5stkYfSy`ecF4e-`lO9ev4FGnxoqp+(s`b7;RHCC4zJ6Mi>kg?I4dFwp@jr`dA`B~k<U>G5AL<o<<Gjz`!wSFKYa5>0Ik^QI+wWbhJZ(~Zlk_&YzCsv=FT@}KnP^Iv$6xn1~v(GfoWCoRlPPq3o-7Dyp_YKC<s<+vs3;D1x-*_hSdMm+em-Oa~QtVTn3TSCo#aZ6E5Tev9!5^1h_J&EpK@_+ag~aw8hwr&H!wz;^IF{0AdQU`~^*b~HLdRojlf9ogt%1x}KB31MlHfO9NGgXE9;iGgd!EJS$PXMk_X^E3ABb-1?Mq^$Cy1=IIluObnMm$A!tldE-SWi`ou*#|#<B304jc#wefu)Q>IsTl1uiwYB|{@GyCdQP$nhe)xn(U?`m)pFsNf8MN5G=mIL9CwX1pK8=jYV`A%YW_Pj|ru6)8Eadj6BA?mBTX7z1L3@(2wr%W_6x+_<@pGIzEl3W@Sa%)E;sA>J@c5abG5_vyV6DA(^uu_$>iB|Prw%}6xeAU8qu1t1$4mk(fGY9xKC?^W&lm_`fTF`rjLH*2ArQ^a5lWWj4pf2K9F$_80fa0P}w71c4tQrEO4dSA*pqqaLuzcjGw%I3?bk82mDpXecdNpC6UH<V0Jj(L<=dh4H!gDoWy0`3lgYPxO?VF50~NhnhrYHr7*Pbr7A5H)fc^B}BApM)CdsdG*}-V2gZH#xI0Z@*vr>2O8V*rm?Wcj|UlrsJ}DlK}*f1+UhORTlkWy?}fSjolAwHpJrnqtz7smMH#Mrj)g8sZbg8q4v)Z97XMMeQ)DldGkPh{%|Fi$LfxobVK)DCnQU;HU|x#Yk7<EL!g<9(*!RdV|fc)`7Y4&P6SI~!6x&yEiJkG$WYF>ZJ+ix1u3R%^PVa*r+C2I&LKSn6G*8M14UtS1%%kP;2+M|&he_mrEWr<cP>86a^1C0+;(sCe*y7FFt9zMDxt^h(5N!SY&*rD##J~2j96p>JVYAdJ&3bo1)Q*I;Ngj0<LCUbG?VCs|5~Qs7|S^-n?VOhbb72S7F<>_8x)~=S!@iuhBu8?`r2?Gs1r@u5Xu==qdN!{K}E4Lhi6B<mn;Pu>4@gO)b<lzqBeK|*dp^p2JLx>i`LFxqyaifG6!_^mZ9}`cE&tCZuQ`{p%$<WU?gj)^t{DzO1Yzh0&QcgvumE|ZlG!&<)SsR$j7{TQ`g*+UPRf6F5sU%-2OZMnci24*cFWD>_ANKh7Wp{iQbsk&V8mPoQp#Nr3~p~-jQ)5B~JyNSY(lKjDX{o`<fQLSjc-W#T!`$2?qosAF0sU(%s;B$Uel9HdW+c064zz8MX@6EiTo0p-{Al#~qIYHIaHacq`yTW9oM!W2B5~Z>kE1A|adH@}{#oM0W|Vl9<lcSdV$`yJ8PNz3u6c;k#~kf6o1@pnJy`$G&qN*I#7^>rgv|%z)_$Z2TVZV(4HatTcEgsKd&liY)JAofMf4$It+F@H*CpEG%$cQNd?35PDH>ffgTmhGVjsjVplOLQpv^1rCH(;H#TNEuN;@;iO?KxhRGoy+NuMK#Xg$jR|pnT2B?YCdEKXnWZlYxV4!Z;Rqg3X!vD}LZOQLUMb_oNu;5;+vj8|si8xn?n*#FNc3pOfd9$ZKZ%qy&1^1GV1b51dh{UYQ}p@4IwXG8dV0}|er92WH_gli8f(xE*J;gZqU26Bg;44ik<i;6h(|n9XCs$<iRIO}=8P~oi$Y#4bhs1gkNt5GSl6L%w$cN2NbW~qQhx~ei1vf?*i@yJ(xK;OAur@CSi;SzejUSM&11F;Q<5#twxjzg@rt@7!>SqJ3#Esy5ERY1(}{uJ5S$EcBmAf?{aT+rqXkOy_6=L}IHSv2wPXA*20>wRfBnvwnBGdsLoBP?<ZMtOCrEa6$BG_~Kd?CVIJu%^kkE=zBq<bb9O(U&yzN3CYjgVPBOlrxH|piV(E#7D$De!MRaFQRSiyvWpq#MT+SJtrH(Vy@!4zxGc{XlVw#%p36ej=-5bO_3KuNuNJPDW{yzYI>8sn9Kd||bScT#MV?D6vbb|+g+pgMEY0_3fK_`gU6@&panBxRV!XF+`qp1JZ?z+eC+dA8Qk1Da8a0}+j&bp@%Ssku=)-6+Wk6jC8y-{Cl5-Mg(^Gu2c-1@$NdpishJw^z&LDD&}K#FZq8AAPPEJFq>V(;;c;ERNW`u$pmP?-oHl`ia0epN{*#u$bTtkkeNzC`51`MH7rf;*HuAM>iV5C^}jRl^IKKl#n)ngPNBD*VwVB+OBh-di(D39j;&-Z3&S`>F~RqO1<upBiH*Pj*n5B!5LI#V^NneZ+M>5X7D&oGpdWe>KgWl6I!FFcyrj9<IgA)IZLgRsik9QtaGI9h16i;#Fz@M6W)RVc3426Q&AFwJY;s<sd$?z?<7gKWTcc>+Q&CMPk1Z|WMTzSsX0IDX(3|zB%gS*;BTY`EKqJKL%)aAg84RN%7hD_?WaRJVr)yXT-`hZnr-?NarLlXj~B#|orG4C-sMVI;F~7b8V{>K;RR6!0zvp89J?UjE_64jnB}WLQ0)$?CWu&p%rm@+^4Fk=TLXKlOMM6@ViKo|(v^$Qsl$>!Y*;KHLtuPkQ`rc_cS;y7{3cVdmmU(a?4XrP*HkL-vtdq7-Euo|Twka&xRip7qz+Hr)Ylj_IO!oC1^=rv_lM!tg^3$Geu}J7jLk6h)Hn#e{HOXL0a7p_h8f3hz3I8OqHQa<^lcG92#Cbb5uwU%PLDUxwH+F;ITNM0{1Ee_j8^A?nojfe%if6RR2-SE64zMLBltoKQ_47DfnoEV#|`cDU<=)zV9VJDM!bQ&yL8(Hv<8BL7y@-XXIRHhp;Ljm0^>1|JcI=<zH-=>?bNvZJ;H^#DCaBj6X2l}d-vs9c0E9@$K4(epbBrw7(hTF?}~$hq(QOkS&<S&m{8^!SC<HM<rJ`x@<F!=UHi)*0eV{Xr2p}D(MCcw#p5-MaR@2hxYe7*5lT{hO470X^?G+8Xcq{ZlV6TR+!2*&UKEYzh?Kr=3r4mM?|1NC0*Y8ANGVN870#GtWfEq}Ivk~euk+(2kMR{6*JjRYmQQ;#V3l4epk+^|nCiaFR~@VY)AN&B0}Z^UDT75YYrx$1w<U`2y+9?dRyGY$JoERZK8CA2IMtt2b<E_(FcL%Jm?_c#H|w>E%prr<l48X<M%pSO&VX8u33FoXh}r<legNL7fOPC17i}@AbW+)3HWoo;64BQY)&u_=I60TgZSTRfD4rLoJC%66(v#yr4cdAIhyYq#07ohH-BPi}4QT>Gc`hv4o}x6NK5Ll*y_0KeAf8Z6!0l3=e6!I2ou=i@67t0hhb1bPIf{t2N3W7yT;dNG&cPUn%ug^+DA@zhAGQkac@`-|QZ|mzSKOUdHdY#`Wo`-1C_kvXD@RtrfnqmkaHHGJc`;HvU4=+=!G>U`ilJQ{QO-I!s$ZNewDJe84H9F@FH83vY^gjvXv+E8p>YwfHX;|DA&jPa47uYi0&q+aYjXSEc;VNiC8HEXiVSEF@(`Dm!H6A4%nTfam|m8I29f_Y)<6I8?&bX_*i@w#$-v;VEsdSZqW{Z!w@-wqhQ!pfSXpYu9Ay-Xx`w~Sqt2WdDE?5fV&uahGEYVFrqejZK#MB=qNq7y1?64CLSiV6x`0880s%*uc~^v>bX|q6kyH+F0VT`Q=9CLVTTLAybhNcTYSf6dd>QmcFhF3`?0A+-MvZMyOllbiURi!M3&XDcs{4EbVpFmy-ujrtZlZHyZaGt>JT&C0)b^$|$-TyondRi)Vgz(vHN~*zTH6{|X>IoDmk}`v_7(S<qJm)G5YsITjdMzRZO|x~3h?DIdp!9{mD*Xi`1o!6Z;c&r#AkXW&V^g{%gLX-ad&V=zcIu#i65^hy??_;%P5L1km`s{1`|t;CI&X)QS@~}@WPo1Nl`org$9BjUcHMwwj#Y;ABN#t7QkovvXEW4?7~a9wh}(qZmNf_w*zTd*75eI9J637&##Vgr$_v>GK|&PuD{Ig1tZ2<Au9|2oK22)<wf&dgZ9?<t4#slKL~xN4(~{tm^U-<qZf)AU1A>9*rL{g5dD5f!-<5^4s|b49~*XA)u0CqRz5&wI*40lP`ZL@y9}P_F&B+F<bk?^Nv~yJ7X)GMxN&bVg^*T;(MOD_T>t*tl2Ao5L}5HAD6EvZJj&L^#A=Mg`Woc;;5hp#r1|y5pIfcMiG=b3c>NItA<ngJK|5zKDBZCBV0Jy=4qZJC2(WjSD>vXY!f6FnPC?}NltH2b82F`%A5{=8aqX<^itjzV&pDCYo)w^?9vSsO6{e)_CtBo`MIy5VLN#<JEvzzf+P_HoWxV7iX5N427G$1;$GPfWhc~c6u!6rJ_s--`3{^5P%3SDFb1j)r=-$d^^#q1{n*Zu0;~PP6YPLx6kdfD4m=o9%Jn*7Ts7_OfUsKx_Z1pP4ro|mZj|fvn5QU1ag+-{oc1FVbKG;XC76ry{tNVpr@oo+Yj?SvQWjnI24^X%`y^b%+wGJ>EXq0oG0G9aI&)SSax)<1lRjaT8uqkGz!#Y&DOi=hDiPtvN@+o&y6$kB3#c<5rLaO9b-tK?1?HYOzD-JY*y+CF)VsQ#OIPIC;VA<}w56WguYYdI*Ya+sL90SxbccZrC^GrJ`;3}n+xQ<tLEkPQ*8-}0zlZw3@6#3DijIk!JSFb$=N@JR~ag6G0IpiuT4O{So>nRR)#0vgpnTd21CQ(BQEC$8oUfWWYNANGanf>;_l0Ls%+%6kbN4fI_+U^}~CO%#H!-6o58z@|`QB+_#uJv=pMg#bHAXId;x8Pu;#T4GHl`(8;BiX>e$nGlRu1OenyCE~x5JZ4<&;8_qj~g&e`Tw8Hg~*8o?~=ZiO5}uB@F{ZZZdKO<JR)bO;wJi1e$v<NK<q~uk0NE;33_Mxg|hl)ED2Sc)d$aIB|4mtTgC4}^GaoV`W?Imb8$Bt7FbE*v9*&-(7hWKYb$watoK9M!+KakxJM5`ksw0@|LEe=M7rVSB6}kFF~ZSF$-Z&lMxhXWipJH#Kk14hCc7Bt))&xrC)`K`6$qD3ko|l%+kPXRQy5wL<Pag^M4@0&8NcNgm`IpX<jMHqeuO1*;|MMqNjw&S17Uw}z5{W2p$C9`USf08v++R^gfS9|D1H5YHr(Uek1a9<U-D|z<5MqPyox`(5!NL(#X0(1uL4cn30@e(6RC5ZUby#H-HTkzV1jN|ls%pE?!W=5Q%e9e09FA7U>Ew8B_x2o@TI$|JRmEIC?^2_{I}y*KZl1)m~pEQmG1eY&bq+Cs2o0cL}ebMFkU`-w?8A4)N%s*+=HOyzKW<+HN8W3Qt!SCwmC1R^_B<bKv*oZQ=>C)nYqK7CLE0=@$kdO3>hWYImT?4<T?rI8GFL><G{a`_{A;x__TIEKwP@IC2cfCGx4JW9ZTvEMl76~K)sH#g}Kok=(@w`CP4jx9?avV`XlD!Mpe!6mL1xyE!TRnbx1^v*KCv@seDu=%b6q$$|2Z@!PW$zNa<k({~p?K0~RtnCMbl@4o!&o<1rWbKGNB=Ljxwv<T(`ha0L-_z%ydsPmmFEJQdWZYsYZouyYuQc?{NFgsRzqQ5!`TBZFbr*ouoVvkct)Pa_%qaHKzf>Y|Zo2tDvR(&tAEG0$57V>hP(O9dBN`O8)YG8!IRl8gAWwpK2zm_4Jy1{>~t+wY29gvQQ-5Qy-)KtCa3imrvV3BekSi~fAY+mRVF7TLn%G8c&d4&qFY*D}eysf%6&Tx)20y31uP8AzAAZgJ~(kaU#MI7X$@KUR#*dpgHXNa7%<G<N(O9)Q-c<_iM((j>;(3POr+NTbZRS(8}rU*Jww8H$;qyD(@@e8^c~uGxtmz_4{dYq<hhU2#@3s~Pxlh1O7TbmpX2uElq3SSTKvF`NR5m0fD)F%A(aE6F9?LNREix`WMkOdPsqf~~TY)H~4G<Ms)H7yb91U6%O2uP<g)vDyj9m9+6AT`L}lwTG7#QmaCeC8g{c)>Q9#BhKsukj*K;+&3_KO4G9C{_+_9Pm21qVId1BflF>+jq@EgHUCE};q&V(bQelYn(&w(mEU%1M|K|TkEYvPk;P)O1+W?)XRh7lYT@(O)L-7(6D(j!)3TVBF1p#8nI+Z=FqOrgkU=(FeUdxY5%NOg2#I>Na4a-qMcGHn-4qC}oOw|vzD#J5R0Iwlv~xfIb`#ibK}yo{=rWn9!rIEJ%zmsEROeXfG|Hb1B4<i8I5(NN;k$w(PK$3xY#Ig6_Nea(y(^|zXR4*yhBM9j-Lt<~lW4HI0+}ZK!@*$z1^K5ui+EBaqU)w-gj)VzkKvj-<{mcHkVV1YY*+nWn*@_%A!H8#p@7ohhmgLx)<<!@8fR8FEI%Ur!x~kPD<Cmm?tyHgq)7(iz#rhIk_|z1tjo)Oe@|O!mj9gvPM|6u4t`68=M)T~EXXtu%5HR~@gkiMP^VPR)|%Nyt&b*gdO1lJxsdh{p3=JLCga1?VsC$Lk?_O#{QWUH5ZH|Ip5nc&ZuP_@i#d6_mrsLg1iEzzwz#dL*b9b>`Gaw*6oI>-NVdHI#aiGjo-b(G2fr`HS^B{za7t@|Gb<RmkiFAoj~{x%dtKmUSo2{h<!2stC`9v+INWIViwu#U0IeJ~nh_voZPxt$qlwxtv5mK@MXG+Ax@KfA6Jyd_8{5011tgfcDv;LJlJSoRvu$64DaX=lC&+6jzyi=Meuwj2Zq}QXugzxiF%kgt-;mp)+FjGTA-X?s6}Sc9J*v1EVO^|2N7!BpHhR)^ac=Zogq*q0Ued5O7uKehsj$$R)Liisp0i0ICvRP)P2Pe{*0MFeApzq3@$12<U1^}g)<bKq&{_jP&b=AgvTz*E)tFt0$0ipcY5{42?<D&E`HQb_{KkSB`~scR<<yA^P1c<pG?>x+BiwcdHM&k+rWqt%X792y`~;Po7BN;22|VOQ4fyn3G47bmGj(aC3<*mBT{+HAGZNnKgQq2P%!}enNWzfDh?q9bs%#4}t&|}ICXds*ckqGogjY>URkMK~<3%uto1<MhO{A3@5s?hAd8I2AiW{Y%2G3)s`nyCxDVHX$dN-Er{B@7XIgvN|9p(VYx~MY&IqC*k>>xtBKdc=HRoy3&6F46fM3nRwDVHWA11@DoVvg6dyP1x=013lV`CI5k0NH*>CXfV0q;siLh8sjqGL^j7E#xI!q7>gDC0Z97unTXQNK=E*&Zn8>l|Ky7O#oP^KjD|Ic_B?e*sS)+>3&vA%%1Uc{iZHrzW!LRcPrPl$6rJVJ@I0UQr}%SOymUi%Irh!@>r#%!^OrW&5BlA*-HN?Mg^%A<|9P=2oIs(a`<;tWaIm+qa-Q(or7cJkK0zuu7_j=@BV&g`72y4<R|5on@oosb_!FY$FsY73bQ+hc{Qaxg}CO@bc8El^nbHR-Q}H3*473#mgkl)ZP+A*Og>c1hdFa+XfFtDJ&a8N`1Bwk$);dPsGV1Vo+GR@4n{5qd8o<W$?_M|7A0zMbqj*qW7b&SX_<HX#n9JUiVTezh)zywB#MeM3_GGbm^O1r6vLoKy#9b`lnyRb5l4%fQuVu0iEKiZ(ufGMJ|a(KAb6e6hU8+H2!vXfguMW2Fr=$sxdgpLaPm2g;3cL&ym{n;DgRcaebi?ZD%**tLB`<!v>IG1M1y)!lw@E=GjL_;DR?hl^n*&*|1{P)#=LzgwBe)6qR*<4L7bw1+V$9XW2)s457zjr_0a^TN*7g}NpG^^%ZS9J`wZ@}mKPZBAIb*GWI6&vF#^{?4Sc~(3t!IJBMsAL>#dmCRop2Q{6n}wx6c<zU16(4uQ<JzZew6ftT8>Z{@5Ml?wdTz$}9^yE+Ard5J{veTWM|&vyOA<Pu3Y&7rV`93FcF^J7dn98pHxggR%WsvK7z6o(9_KsGnbyZJzW5_H0y)+?(kNq9zA5R<y8-a0g+YQRrqc^H)g^5SFt!(^m3l2IQkxqPiyGgc_?=UVUQZYgPwn>ytpj&|sEmkucM2u`yBra1v^o-JD)P>%-O%4Cpt3&2r+6-{8$HoZ()no4KQ$hR`nx2W3lwc#(%Ru+>@nNK`rrh)ipK72uD7PU-Q0=LpZoG0@{Q{Z?}7$V!1}zzJJt2(_@Bo~$4Prf<2ot&ZmyXF`*r<Yf?LmJIyJ0lKe<A1uHMO&h@B&r{!d_xWjrLFTm&RcQ4-2S9BjT3V8n$QG%ih6YWpt0-V73PAAz%>e)cks_jSQ)T)dW6I#ZM|Vul=0Zf_yf@~-o6k<tz4y)^^nV{6d?SkF%0z*jshFv80<f9zT)wEuB)xTq2~y%VtD9w`h$s#RfW;feb2=D+JzGRf!g22(t>NQia(Z)7mx4p5H6YMQWSSKWn1zQ^#~1lET$WG1$m@3Ddq4P~i~U^g?=I|S`0v5j58Ha&eK&G)?;CEr!`;|YE=vjhxhG|0Xz5md)97S`m}hYDSHU0llhLu`eNf8(_}G1XuI0lR6TDxhp_A~zPjD`}dnw%)oO{?_0mdiYo%HxFIw;@243DexF*7(kH*6zAl^T(%tHN+gr&P8;1Vp4FL_s*s)&$Y6fDC*VSclWv#AGAcxCl{HjIE^e0>H*?Yp{;rhk-JIE<&BpRjFLfm@);y;9#Z{MO|C=Vx-B}BzZvS=r!5JJe?2qTzYvr^kQA|;Mu8oL|URI2v(VL)0m~H!Kx5NX{ee2Hgj%dOy4eSahnu--!mliK}De4q7*eL%}JWzP_;~z1`SFxV{)d4;&=dfMjMF(>&blz#*|nb52SpySSp~Ufz=u)2OjonRWm|-4a(c5<-(TRr7hJ*fPkr{(s~Go2{Ogv^YW2Yra2?{NA-b3f>Fn0DtV(sRmR9{P*7eG#=JkFaS`_WhtfHL%!I_gw+!9Bm9gQ3d)@Xw=OFxuv53e_SoTU6opkwp6A(NkI0}cz26!E_91|iK7#yWp=U<2mnxOy{8^hi}jeMdLz=VRNZ2~cA3MLEY5unl&GjUK(5fKjz5e!qK+6bZ|1`?pMs7^9E?00Wvzl%;jyB8mX{P_9#YZ#-9P`caacL)2Se7}-i!uSuDUzGe%K6kIV_dA8&%`xwDv;X_(|M>Cxw%@p5kIni0UEF`q&!1#|yssa-!U!EY3Ew;XZp;17!4_rnKPMSR_*(P^-MI+aV}DzRQXB4fZ(R3Xj**{hMD7NaH!@sh_qG+4@Z<9H_S%CYdg}LWhQxIyhlmCTO#@pL%bS;Z=}30lsxBL`8&>lHqnPP-N!il5!RY7!eOP3(e%tJ4N~COlUff2@M_ZVKL^>H0)P-6&8@5ORCdHmB=~7il8#~*2luD(FI?(NM`};xn&pk35kgzy_VBtW6MZXxIpU3z9En)X_DAoJ9xUwIri?5~Q_acl8_VeLjQwLU8K-Ck#U;ySQPfF=sA+^PHmwiT-H-?QV6J2~WllJus9Q5S@KX~fxT!s1dD87>vT{K_+Fa4v{(X6QBO2uTF5HLP&XU9iks){sJRN6=>Ni!)^Q&sYiU=3WWV92x)rHxD`h|@!;;(JgyX(kj1j7)|E%u*qSZX5vt^&lZ_WHhLb1ct_eF`evE@3LKZbT~R%^ahRz&BSV8L>O?+A<A4A>x;*_uw3f}MVl8(C{`ILA&9TQJ%%A71qEEtI_7_H@AKIQav<mayg$a~bqLwb?ia#u*8IDF&9FHG;d9TYBiS)1y7l<(E_pro-q05^-pu^2U50|<{ljW_W4ps(KG!8L{t#d6d2T;CcE8Lo<GmeMLqvA{3Z7*7iN4Wa{sVlOd3eY$^gNU4htD<hTkyDZhRsfanY;~!TDo5M&KmcB{d4Rx(m9iHy&V=EL6SQSL;v1R{%78UT+4_50Q)Uq;$|`*cX=~M-{=$+6blp!yWRdEA#v^>JKF)tx33o>I&2Jviin8NL`-ye|9xTzI*jc2F=XbCZ!fQf0nGyg1Icp=2?@Ib7ts(bS0f>L>mVU{x3C!rjb=iDKm-KDgC+x^amYj{fY4+f5J=WxVnKn15eVOipmBKH9uE=ZxgL**33ZEI8am2B8OT(V$=q&J0s?J7I~C|p2i-YAp&ESyGqbQjK!Rd{F>_F`cxYJgrh-Y8KBlQ91Qj6}BAs~wsn99X$p~E&962OO=xQSh1Bo<Cq*41gshR}5H!nsxZ?07~q_K53r+fpaPrd1NS*(|WOI>zma5k~=bzRqM`j>;%g|qR#D!){&)<z@uoo(#nq4cMMV+R~?U}YweSYaoVYD5E3KoHbvF+`ry>`VxlJlr8P3^vK|keE&ypb-s_g2}**r>bX;c(@`G0`ln%P(VaPMM6R}1f+p@CK4m}i(!46lI{I%7W@6}xQ(qkGS<3Lb>(|dQ7Y~25@MA?&`R>&sFPdNWPu9lB+P4fuBw7qNh0C1(V;O>)>ifJcpFtiMx2&;Kuafum6l(zWuo0E751uG5>3}_!@6TNFHW|3si@heDYkAbK^6|#cU&gZi#hL=>cH~@^PU}S?!0V&EFpLMOOKKx2jlQaASsDb;kJyX#o=sPB`qoA1}myWZ8Yb{h_eYHXb<%wFV%Wd9?@%KZfr;*hn6GjFbGlSJnMXP;zfP##?IfAbw{4MQ!YZ?r6wKzl(EQMVasCrtd35%reZU5+PvH_CUfgjsjzfj`J(EYVtp0D+{f#>R$D-&Sp#`d63SNBbx9a=RmNOb6ao5e0&!i=@wulFikVK>WWqy~VJ7ONOtpY1nG{ExowNl|+Du{kVND1lb7SSN>k3VDgd#amuJJ5U7&Qu%mZ)_0I!+=20tF<~VHhMH5r{-0fiw-HERBBTLW|MIP=k~JDHc%?DZ??EVFm#L1OqZ60|^5HiZmx?|7t)n3z&k_L@K9{c&;{%xGRSYC-*eI>D0RPVTOATz@GUhp@zbI{FXEkzy@h#wo67IY3gUbxc~f>5zTDOxq|GiB1Nf+*9B0d5QlC7fp2OmJ+_u$*+fM`^(e<r3VP3GGRk@F$D+0$=fN1t5?COK`2vlc{>CV-a6w8RicS#_=R?x!Y?X2x7hbdw64>#)xManAGqG&`y<Cr$RP+)i{6OPF?=$9!hLmH6PR{HsTruxaH2%7bLfT`;?UB4{5(a9)Ea;qanPN&l2r(ybrQMDxG+PjvDj0h`^_vLNr8maV$(KeJDi*oEi+*^Kp<>5PGNUlzG+;h+AV!x-X0_3zN(?crWm~HRJOYb9k#FGKK*8REyXCe#OIhifXZ8wwG+c(N%o}zvOiet(5o`f&n6yevJqC}HpobtYElR>AazZaa?KcdVfpV++$(8-l+)pW{i6_pXG<CukvN;VJQEWWl64)kk`7&8Amb;iyoV19kDk_e2%SohJt&i#F2x_c6HrN1MGS%2*wwGeRrId_cc}-G2T&1x){OTf#m^anyd+V(a^T9#~0%s&JIf%VoDFoIsQ_<XUrps@t;vmRN!pwD2kti_2(BvO#fw*GmqX1Et8$8u6&1~uKR(&sztTaIbQ7XUPV)f8_*$h!WKxZYPOZ3k8mAwie%@%KdE0PMA6hp(U%GowGKt-c6kS#Gi6LNLpPn4VZk<@rmo`!32QTF95M^OK1OF5k-La!t%+3y79=BszBK;xe}9%z&xWR21zE1rk`OyI*BGXkLAf}iazj#C!Pj|gltshIZo?<1kms@{g9qwc)2yb(VEaloD+0n<cgkl;@?dnydSkQj@gQ+9E#@<LDfp~Mf<WH#Zo8XG|8{|X<XKm$08>!PglOY4DZSbe%IYjV3_p7AfbWhUu}_C^V{vR6Fud9A9fsrgz*Qw1vIfw5HM&+GJypCR@aiWY}Q;;Z`ES5m)n(g*>OOaO3XRMfG>o<iwomLA4*1!pneX<Y|T)*ZSK7z6TiA1zev$-ZQC$L{zG7nJp>R18EHYO^s?nLf<H!0}It$;=5c9X3qKLZlXml0S{nUP7Qi<`x1BPJ?cs2QAYNK<vClT(JVx+8GMnRSx8a%A%}hMFrhAI!R)alskmf6VYqb)sXx}Hqxkahe%_gzzCInhJx&ZD@P#&kFdWL6cV`3B`h4l*}*?xZdaW;+t=JPaEW*FuA3<bVG+EYv{%BAMJtywYi!#V*63z#kg}&DP=2d(KvmNUKIl<d=xh?ZMO^#|V{5Y6Wr)ndD4@YfBLDC4LM`YhL!Ln9|EJv<KPx4wKS=1`UaxTD9}N$odjFp^AN<#IXws<X71yS-V02xnwB4q=Vtx`qiP3YYz}|Mk6mTpth&YQO4X|pyd3^$FdiAjAsbO3}1o$B1WrYN_{Ko`_r`To~P!T-}Xl79=z3hirs?~e|H>}4}n)>%AYW$&r_;MZ<aHul{TmFMmQ=}xw19A}q06(svW7Q=mr%}zjs5;7wn2Iz;|Eiv`7Zfzc{zbfqe}^(KOah%)-IIK(kOsly@Rjwtbi+lwVVe?aba9P+!$3u+uf{h(>$s>VK|ED}2&3M>_@EZX30gmT13$guLR3wb0ZrR0_8irQeJ*`%^@#iR;>vDPOr_)ec!{V-eq+Q@mksHts$QNMn1apZ0>LFn6r^-oA!j45NDna7_?V7yB=Hy72%|DNN1P;xU3OKc7*BDoY#MfDBFvt6uSfY8U}dxET^F)l`iVg~;)Wy%pF@G-w1J6#k-`&Dqv8aKB>Eg~4@vqk0|LD0en$Q~>7zEw93{X~m3NH5WF!YZ8NbK-*ZEot_QP62A#p!0k|#)hGdl8v<a2)u4o1n^jpUbGo%4{KfiRr9_t0nYvvQMEL$Fkx{4gGSa#1*NP-E7jTwI(k7@hl`)<=a*2!O7F>w_9Ds`LHOWb4P`GwEfEkz;aY%YnAc$yX-g;AuG<G4e4AU+sxJlJdL?)tv9LE_~~$NB9a8NCN|_+Gt~?fwoL(E&GK*1S)D2ACT~ONWPeZStWs0iLrEiluU=vaAtb@SPFMzrG&_{3#F5!$8`gkvrNGefvo$}GAy8h-`J<%LoA&BV@c7n6-<QAC~>&P(@*N7#4A%ub?Hxljh@c&8Yyt%F46lMOV~~?!?_9gJ0YWd`J^wtn&A<d4mIQDRw~8SS^~f}a|U(BZn~5{lFwjKp)pPI&^KwYlzI0Ksm+4$0BS|YMd(d8^sEo7Z1G(-0KJH1J@t({6}_c*W1fPt+7VXPfsw3UX&J2krq->Q_Ff`w?y3;@I5^EJuqk$@PAV~79)y9ZRHCWHu4h-GQas)&N`@|1ImKn1q{tP`P0HO}$8-F)qBFLqZ^2BA(?qi#Ev-<N5GSQm#kckfKERCGG!pg2HvNpj$LCZ^#%o)@A5x=NQ9c2MFeh8UL3JH&3c)3Us2#iLRdYZHW$%>ztr&W$@C?Mame0rX?Zit#Pbb51048e)aKVexi=#CktsR~m9@m2Ia!!-%iSgkV5(5ClQRkEvJV-AMs}I<nlXH1&74W6~{ua!d;r{)=8J?w^HZM{4-j)cyopopHW3{9~`yn5+SDY0*)iDZwfA%MOQ!ALK(sM*6Vc9aX=XJPc@z-u!U}@EspB+Pq2tD>CwnG5h7e#EElzlHG(K|SKaIkLJ0eI_0fZ!^OQDoqHJdg)to<4*%^PvQ@jjv(h5uzDJ3BodHRx^}+4`qRRwPnKaPApz@zAyqM4vZDxJp30S`{4?*DTAi^Kx+h1I#5QDd@xWO<O~$9?wLAb=ys$wvhHqCxr7>@-LA(V(NfT3C=E`DkMmO+$2zS>M6sZ{dxO|hIiFJu-%4hp7*~<&-COYjD4SSs)_X)%`zzNF3JL9x3W0ui?M|JH4U1Z_i#Rbd!1!l?@pwRf6eh^n3Uc4xN&KgR>a9Pj_4X-p?xPvKa_rs(L>;>r+G)&69RacS)`#-RsT;;;ZKAqaD@`)_zkIdfCq!zhMzy@SA+zu!QERM<Q`kQl3E-pYNh-BJuZ&-|Vr(QY@ns%}gl9?PT;}*?^f?py%Y5CLyh$<U_p$Z+kr1Ur2i+8ra_4lD0Xk*+8usF(Xag)r^(V;x7D=Q$X3wYK0s&Gh%Xp@h>B)E!_02L3AZ@Ad?QTI4PEb$DFg|7G(B|2h5!eW4V(SbD*li4P92lLY#m~@5n1DlQ=rodQuN=Dlf(TD&99Nrm9VD>7Dno63BwwM%fId?7ft2IywizAdPiA+YK)qciL8-bZKGiXn6_>#Zw?(o5A|CP-BFrmo=LGIJU8YMkB};$3s#W`7(lpU??zS!6r__xHOF)q19u5#2<zNn0t*HKwc75beVZ2i|9`{1##LY{{^X_Jl+xY)V6+?U!Ef1pk5aBRBLZ4^X0oT?ADI0c7oV6AFcl2%8f%6mGaM8`iYGrdAgM9$v4IPP$(7b?WrXI8T*4_U;r<<R)ZTxE!FRV1S>X10eY7i9dk3dCVzGM?yYU*pT#C^f8(!5f;ssB@@U(JNyUe!MZJ3ezP6FIaqh0<uDGH=l#&u27ITQx*LR<XjCM#w?5V$Q}wiSg-4^;Xw{+2K_5fCwAFJ?gnc82z~XDS!qge0!5xFUu@ROOnlze6`EF$rnG(xRA%6;P`R|lx}Y|63BiGh$WgNzAe=dokp=L)g8H;aXEwRWzHfWQ-=F@DD}+WbDRS_c68NO(nyTi1>FKM8b$>&p^e#&Q{F31n=|!Nyymg4wBST}<|x{J=Z#aS-rE#vOJ@)In`k?r1UK!1LtO0Hq~;@p;+M4FQN|)~MOEA1z@x`t>ojIIwIv~7FF=4HIdv`GTvKNAR<S$d<w^}@Dd{Z{0K{iOeMqhMR|(9r7H9eibFQ<<v+peahE%~$SdK>8-i9$@Hb>a%_%Y}}bS?{GZ1)l#!9ot8MHiTKr@Q}DXatr{9HSVw<Upx<6wisoFrTOi&!?}d-S_hO5`Qzz)K$XpO`rrn%9u@xO~ljzTY-zD=+(>v0FwLg6he=!1L8q;g!)HCuCod<nKCzH!(`g2Uy>w7Kbp5HcUCTF0QW?SU<IsV_QK~ZhE(CU(G9mJS_ls+($Mc7*y-c`_*$AL3jBWG0t&V@?vlW9D!X^|;+@%y^CPBJiz}JDu?4u7Zy(3=1CqfYZ^I;qDy#ZJj;EUJDsPQVyRNG2w0`%{E!K-+7G8I@3iHy&g+U=^Haqy~o4%&T$|ZpPGz>kN??c?w<?S0$mKv2vJJ5YaAa(ksGY38Sj)GwS@sE~rF#%;Smq3y~L*#WD;y<bfjA}yNmrj1(+ieWxyd7uh$p<_SCqDSd>_3oqJ0<sDDutE%?^M7bB7Qoj$?po_V<3&g>t!q)2tvcrFcZi;r_F3Yf5<>GU&!2MAW1kI$4V^iFUsSARHjG|RSJ_bZ=-cGVS?Q5_-bgFTvmM^<u(`F&=vW=FDh^|bulsImjzG=-*Q$P6f9750efw<*#Ijb6-90U=`KZhY;np_l15>bc;N&0^Z+FF10wPN&32<n$*}AfNLnz$fg31fH5wmutK~?BqWeK6P7l)v^AqgjF8gzK_Q~f&`*7=9boOh!kIuO<mTMOiC3(mCx>d}Ln5Q^e8Sa9}PK}vi8oiK$P}F&y;i0(Z$LYIhDJLEpE3;E#`(Cp<chNKtOVf>YLxL%0Dc1B2d91NMr|oIZ^wSi(=Q=hs;B+Z-znW>znV^wvRu^n~da3`2KL($X(WZKJ>whF{?a7GhCxtw5!2yQKOPkq7bhvf9_DQR3BmCAtd~VxUf^?wJRRD_AnIWKS4=)xdi|wi26>tt7m|_t~p<<prh)yox-_hO`lq{lqcx%&Pio|-5_5dImC7m0Dx_JYGoZcf~U31wgUUTA5W7>1!JmqOkvSIR^bd;NUa;e+)dqzU}bKdD*W;{+|8y3-p20^_1@4#MkfUVNL2Aul>R^37s9zG3eN%}t?@tH|pCm638vEw;;KgBak=olfVA!EsjkJ_O=LF@3K06HsM>48SU>>mr!7`M2r1N=XB4XOig@tTsuUEMrWQ?{p?q(4dNY;u~Yzj7wJ0wA1<1SOWg?=C2!B3;@c<PqvIyP>C-=eNB^fd>g#gNs?}@mP9XBT3;Gd=sHMK)^{15211?3sS%&a@!0jl0yp`fC-DD^^vm5`&#;$!-lDv2tbY#op`{s;rR56Oxa}-Imb!Ljusjnp#cD=5IYgu^LFBvc2?46(>~NVbd0Xf?t`i7=DQUADoA`U4`lzElPLq_GD(YE;1|DS3>|7GX&QPQL--k5LCrG@T&D2)6z*x3N;FwvqI{XZ_C1wWyP?dOk3Cv92bK09-8XnzH1+<}vvlmqCubC(AOrXKoJOuDyQt_i5>%Qb(#Qf(JD?T%zm#+B>P882Kre!I?uHIb%<k`O$@IjkMAq9LDI#r9oH>J=4VB_WLQw@LyYD-E84w&%_5^oldVXyjrZlV}@!4lKax+P1p3!}C>@K^fu9}`IU1f@oX!6Cy;H7k5oF^{bZUa3^^eeZh6#os<@V6l2v(ST&XArplKh{h*qyu2z4+a<)#L7oN?)!SPuOCoXnp1WY!GoS;L-C^@0-V8}``(6UMwA=CXb-u2Hr*;+G|8oS{bwvOW1O3MKpjN#9ZKsXf!1CIm5y>>%pc0wFD_61%|YHLmWTd!bqNQxTTEqU4D2emv5bzr9z<%Y$X3d2Nixvn!@_b)L`AE5{|^>@H_baM&{C;EZ)G;?(~J2uZXF>TGc2SUD*ndJ4@v4=F2@FB6#c$XBMI834EvoS<9>!$oE9_7I3_4<y%4nO6KoiXRzbUZRcz2!IZmf-Hp8Y$weoxA=*VHFpSn-YwCm`fNZZz;SHUeTzU2;g#6)pfLA0(DU3*G6_{$)rC{JK47C2P$Q(>~;kIGN|%_273lPNRC6WPI1c&tPyr2XcoprnOj9g(Ente`L@I4+O(=zIqeQI^CZfCM=_-kbT*bgR?)^4ne#06<U`LNo}ZatmtyP=Bynp&as={8EJS3!B;Y6K(k8MY{!-n-mgv@VTqDlQv7WqZR2(*u=NV^n=Y~7EOlKybH9H;91@ob=){nQ$?fhMYQ`LZY%Ko`whj{8jBKrm#C0>9>=gKZXCn(cfr<;SpZhWt_K`l>V&h|_vM^jXj0dEY4eSXb51;ybT$S7)~M{uF@h%xqsZ=e*;P8zc_z1<a%JwH%P!#yj&Hls&RB6qV$zW4R!s0lyg$h-842&z#DDvF=6)WSxk{U)y#T+gQo~cRfRwtv)Df6%9yZ4{h2Y9*asmV>PQYp9F)3a0ppG(dJwg!+-W%2Wb7U2Z+nPqOVc}9oy36%sI#-9WN1$oo5L}MZw~^&}+6qr_)t}j->wFJ!@d~n6>BxOGqN9B#nC=nT^!*2Yivmwb6wH7wf~6s0DuAz<!cj|A)cC$8n<uN`VMA4%>*$uEaoJ(kSJga!=x}OzK!O+^`x|VQ4Y`vQ_!CxjfRr78vfF6x&oS|G%;-5rLW@ip)nZWG|J%HEnI&3QCv-RcfECVJI>9KX@vK7vFUn5&z>4<bgTdE$B6x{VF*Kjj5GJ;;m}{5<+UuRZjL2&bHqg$XVMh7-DY1k05Th%cQMg`sOpEF#%2Y`&`gxs^kRtW1)NnkkEQT=i^*+ds6GlRX2aV7+UZ@G%y5$&n6}sqxzpislKm=mbQ$I5Yw`SQb*3l8Q)REO}_IG5K?H(@Z;Pwi~tWYo+;5%pHf~so86M@j2iWi?srZuA<;jNDRc2ag0uBiyOWxCaO0<7OTUytWdiHZA|vlf=O4&sk<b%#c7{eM(^p6Ddm9oH@6ir989wkt!1fqEFa$%9JXg~|YiYK$^k`s9Hgg^oHKrR%vaH@~Z*G%B7*l6(M_5%kR6vCTv#4Quy<wP?k=KgUW@bzjbzv@VRklPHC}*I77661CoW+?T`?FN;YlhG=Iy4&^PbH1*eRBa)#hk-IbS=I$_D=MZ?sfGZ5;A6HntFB6kyxXD|wo?nu&F+kBJBF$y-V}lAUS5MTGoc(ErM<+YV{o-B{xa}8X@O*(b23ebId}ndo%ZAo_psz_9%!pj)FiH&N<q+;SJ1IIM+)7&-GT}${KiSW!74w6VpDiH7ye8qwd0-eO*Ot8+!SM}|bWTEbhyNGP+lL@|{TT0I$A(M1EL^Kb!?@&?WK`e~hLNi?d@j(Z0m*t>)&TnH@(coX)R_FEa=aVq%w@s}nYeIlfWCezjY*y%wTVYOcGuK)uk?nQSk@=?Q>S>#%MHl*6z-!DS^4o*|M{XbGabe;yasXzhtOz&+?bC!8bJ(9g?GoOfZ3g1L*H-=P)GGutk}Q|v@r!mXmDwD8Yw^*{GKKjbG58rvCdPIoOuBZs2BJ{CXJTv!brTr?0oJaehyS<{opD+pll4=mr!M^5(Zq|&EDN0Wywlb3-6d?E<bW}(##v>8u-D(X)hI_F@#8@l1zvdFgxvB9pApagGCyqg|U@m(sne~%RZ+X^};BbFbZk^uOVGLD${vNYN#09W0>-g&6dxC*aXe7E73F9fK(VhM2rh>f(ENw9Y3I=t^{~Mi&}sUX9YUBLWRYze6JqZ>4rq8&&~$FQ;+8*v#F?V9w*s1=a%Pw?K^I_^2xDscVY%==%s?u&o$~jE2gj9tKy8Qm%2YyufIVd9LihW3lLL4a~jG5F{Ymkv#9`5m>j{_x<k#4%d%a^HWQSgIsDOolXr#$`0Lql_w7<dc9?=YxFA&%F&?-A<a4C{IUB)T*vX~o=greC$`c?_wCGcSs6c;m0T4+IqTHbE9?vr<H}+h|l2ByZln+TiZJSZI4b8J<c_)@(`ynY0YA*+?wh{Wvv<LGqQ3Q8wAYHesy%c*YK+pi1>7XyiX8+y0jKW}SIc55%ppEgf#hSY`j@w>|ZL2VF`h~YLE(qe-WIY_F(HsZwHO>`rS|Iyk_sq%tt1bgS4L{!-bNE$QFNVA!)k-0ryfqU>;K~G|D6Z){V<+OvFCUUic$)AyFdHemg>b2TzJw<gw`dFErI!u>lOZf0Hq{c7eis8Ad*ZL5m=?s-*l$JL_tuvwTX|tE!-cpD3F)FQ%r?sR;u8(s%kDmT(hgDu#W!N9l0@g-!2-}Tf{yxaFbB4E;rp>wN<fK1J$9#jZC3S`)A%R~gW|duS7>Jn5ye#o^VNT)GJ*Ek0&4{Y&-g%K$(*r2Lp4~ZXHf<<YCC0Xejs6G?qM0c=zwA;uh{N0EKCN}U8p&N(`G=FTvUF%?}1j{-V1{{!mqgy@CL-dFJfx~<K9I{Q#2$0hX7hM=#=pvdP)>tI|d7^zYQs>)-kI{zoz-^coeZ23@@XxJBN}KF|&5?zEGh$QYHd5K=eK6QlplK5c&Y(m$Hz6tWuEG-PePuKLuD6fhcsm0gEcpXFUU&uL&3%_!(iG#bm)YK+;LdBvhE`uPXwuEhy{rv}}g*n9RK2eeM-hx<@WF9|K$S2eiO^2F`PGED=n(5bve{ThwGlxi5}g(s#f!Ar{EiG%V`Dv-ZqLV}rMxIMqCUD|zgv%FGK@vS!PvZ>Id5u-5?OzN}=!F9^Hay!(YQ>wmhwY9>x$+k#h@Gz+K}!;RBBTB~3ZF7XinKQiIZX$YXe0Nx?vd+=e9D)CcvdO$M*BN^r!xg!>VIMZt;->ihVz#4~crF+?W$NVenPMO_nJ!lxC=a=zw=GfiNgb4I{sj8yrcr@DDL#k@@l1n6+x#D-9<B=LMZTfkg>DC##hRBY?2p|-R6^9pnG6I`(cxV@K3~o#^DM{9UTTs1TiH3xy)2E-08GF|)_;5x7HN%nZT11+;@dCWx2(k#+*{Ag%4{Q&+Qk+8Tq%8geV7`QHMa<;L=p`S<26dX!GkVDz3cV-zuYo&UY%Vy|mgC`{ePDHjt1X%ug({*4EGYw{iyY+hA3xcXodvqKm1OOffgO|7;Tcn&1pQ7}K(*XHDpc<*_2j6?(R@7qpcQgo0CDCGksS#cx8#U)TkkC&T_P%yr;E>JuXpLU%UzCu)==AtXs4sgCr<YF>+0DMqyt@fKM;Y0-7r3?1kzt$Do!@w=2prb&r}3uu(c2VyV_|*=TjZ1Vo3($J*(O)u=m_DGyF%x!-{i}dU#aUBO|9#nw8k{yXQh%+mwH(d;^}5Tf}{5jIqO_7jekq@;L5uN{q;tvCBmY1niQ`;Xv&2eQhcKK3!~m3;?bF_xaW4$y=y9Zx96bO1aQHaZrgaZXcM=`_4k9Q%ms=1y18Qyfwvt0zT`Jn}dCFMX?qoUQN6*mt973Y11DuuGvGrWyp|J;khpVveNmqj4(Jd_$8?X+cPvEG>1IR`LbeiBnW#$ER>}*pu83D&j@p8WM-TEOS<`$As=DpuQQF*ERN=(D~*LqNJaV-%pH9SIuc#6`))R8@GOBKn1VxghycrJJfayW2i%qf?+iG-!^fkP^sb{^bv0DUh&=^nGl*z{mNV6^G%G<?sK?F@_O}gh&gmNaZ4gzlX!>`&3UpWrE_W!G6Mt?Mp@3?p7{Uc0fNWhVx=05Nq2$l^|8ZCvv}j=0uo)q=N0~pg|NqH;%BP7tn!H3zmZ#VX@}<V0&gG1e&&wc-y{7Ve+AN5VzMx>d*(FEa(ZWH5NqDm17@LeL@&4qnGX+Kx%`))?TxwVGGToN!>Q?N=g%67NUN1-<Tf3D{RD!TjuD=!QRcp=;xxf6ly@D}y?BLFi$~wf7Yn4tJ?;pZCm^4@kR$JHAhIN7NqqOc1O#fXT^J`h^E1Z>c{!AEY4nJ^twz3CaJU^~Vy9q?0=hIz97l|{x{XN=25+rTnPNDdzN)U-_DN@rgYC=yOK;bHunEh#7IhHK44eG(ZU>)(rChSbiB(QnSsM|)HHpcxN?oPkO+!&y`odusdaDWdu$L|F3%@u-*7t9U@#CWSnwl(f>_nLx4zc$F@(*kYK`6}_N=;!?RwlD!t1o)C>873?fVFu;LDJ^>KJ*Kr__>Yrw7cs%g%uRT*A3mHizT|U}d+%!5+fKr9StU!vgf913%1fH0sgfsWv3U^ZzRzIUV_eDc2Pbw|$v%3>Q$QALhlaPr4+u!@Py$eixR&*m{4U+#s*bB6r~vin9mhBfqaR5b+8icb#Xze^DCgVhfl2R!a>++*>`8Zen@cI0)JjxK`S{tbHceht8N)Dt51TTY`Vd=G1}~pR6Uv=9ZA!rmpSj+n{?g!jx`IEqeXjAr932#aU8!e({m$ZcG<usd^;4?p(;}%?nde=WEKkwpV_NG04a49T;cE`~$-cI2{p5hH34DKnPJZ-&0vyiHMh$#wuuUSCvo|^U{w5=(Cz%|v*U%{QW8#Bw13PUy?iK>7tji$SsSfwHo3{g^?{PmFS3Ea0{KXLzn(_?VvNP?qVE#sN2IfyP#s&jH!oZW{u#tIa`FjVdlEgiKI#g|1hQMTa?&7{x7&5xi0QR>Bz7nn;V6(`lBiNHn2wV2hTtO;Kp}}UIaA`(UO^M^ZxDW{ZQY(B#L|!MBkcEJGp8Et%BsA;-PtFA!gA?+Mgr5~R_j(W<mk>?UL6>>Jg<wvNhR#7?5dl@PZZeDF0E!!9gZ}#)M-(&U+`u&ia=2Qt;PSlECzrOZdlJi(i~(eFBuml3Zz#$Wpgsb2()TgBvJ*`k&G~7=0TV7hXV81x<K~i^5%j9n74%TQW7(5I8oK}KRO(e0C{|JT2=!O%m8QlNtwXJOM0yc>**q3f0z50-<Y+BMxd-E2gSs)?xP-x}r8)lmLP4?=I7k-~-=Mz(cL+#|NHy^+fCDa9n{wqlC$u`@YJ>kM?td4w;*3c?ki{vd)TZz!J|^S3*>Msvkfw=m1#^{ZAVlS{hVj?UA<6wvx6p$M)ff^CaR!ZI=k{Dw5(;dL7s`02WtrUdzZbbX?tn|H`#M3h&Qf~saVL&@ZZ13~)|azf2OA-86Pce(hbN@?GA34YPC_FM=b~&WjRbNPN=F{-<y#I{ZT!JtWD;rx3yWbUkD>^l0>zj|un57;=02StSU`Q2ndD*WeDAwxVn<jPsbzG!{IlwgmxtCiJDOsq4^4%y!0^)-?AO-u^>R^vx!PXmiIl|t6$bZf;BfhmjXb?SycnMDUJD%IY^x!dMf>F!(~mQCiBYUrs+?ZhdOQ%eTZJ@jP(lrm+Q}mcmS&c$HVVrsNYCKvr+kc>JBJ7Z0A!4lq*a^uxITDu+o<3f%=ORx0tyWs*Dmse5kl)IGCHBh!oSW%q`dJ}E4+FRZ4v>046sb99MYR~s4{L)PkNJY*}=Yk9=>WU<>p{1G#?h|Gp>VrQ{O(ZnbR~@1ZYA*OwSsaMwyoa(w#@0f0e&qAqUcb2}}l;H`_li9lsE$r~Uw%n?FoDABPHAmUt@+fkDfR(7}jmRAOo<pwB<aN<rO(pr9>V2@OCO4f#vZWV#qDj$3EhNq1KpIr1gAuO5NVHZ>ajI4Ik=BeHjKZGB!eD!yIRx1oh@TQYNnIssrQ3Vik4|APkV1eInn=Dmm2wk<Ps(D=O5zIY$ICN>*tLGiIh#ngi!z5kV)ZoKwV0#kqDGatt;meg?CYOjTdI(>ly&7pb@jAhE=C2N;VX3m2-=hXxi&QMxtMI>}8iNq_qU?0A?W3|3WovZK(4;Lbt01T4FOD`nozp-@Ph$I6jZQc#G_k4g?ItW~B5ygQ9zqKLmV@bAGd!axEa?})yGb`bfZn?w#7SdX>@3p3=kko<L^v_Z-npgg!Ka1em%F{?06DUu-G`%o4fD}`lm#<-aiEWYf+=wYcHTrWwWN_04`T|Wt(2V3w4Zxwse!C0NMhMoq-H;WZT}ju>u40EN-8#VNz>e!H<S_p@PR<F^Pf6gvCzW56RjjRSI#756ppiTjz#|&A2@_ltaZb6&(s0iRt4HKc{`4E~F(e*)$v=Eom6g`W+~FHcQ*4_p1`vL_W9f1iGJJ+!R6=rM=zrmkd1J?OPSCyfBadrkzm>lZ8RGs=#{4!;!3Q}fx65u@`{$aHP9eOf&^~f}ALgQiwt$n~L^7Zo#PRr79z?KVvP$z?2_np;B>TcSMZly_1sG84#%RE8DCf{SoCdVKI`rF><3-l}Hz0;{+T83-2X70^Kv|$po@Cu3d`5eKu=*!}^$^_%nv~fuC{S<qhq<po5^PivlD|S?@*-tlfb7`phZCysBTA;mFR()G2HXSRv^S$bG<X=l^H%07DERjT-0gz9s5X4PtF&H}Po_KNJ6CSKT1;%hsY9}`d_b$Sg55jCs^_mQU|$&CNI2TlH&Ud#H@@*_Npis4%i|@SC}Wl4Q!YE6W%diNRIFHEq^i?U=ctT>IpgzCp?s?1X=j4o+Gfn&PgYt!H_H;0oE8pGhsF_+rhQ6*?j%%@15V8~;IVNnzf)6$(=x?nlgN1HN@Xo~u*uvA!$x>yoYfi#k%?0<Xf-6LyLfNoE((LI^qz$-*hg}!n)9`nLkEdy_p)b(v{QTQYt?8z4c@N$4#;;P`Qiqair>Z5=SGPAJ{F5q0x<xMrW24joq^P3RT*fZD0b(G>yxIcSrGm1ahr%5VJe>4z#imqWjBD$r&J{ak~gpvz*J2X_DYfm+bZfM*N`4x3=w4%#)sLY*`?eqJELhLlz|&1lO6&nc*MKp&n?47q0$TW8(4|mNkX1c`N=I4`q?=zYEa5ouMNIB0v*{K$T)Yk%QtiMd|L7?I5Lb!5a&y8<j7!6%?7^j(FCKjHE3`o3me(sJV>tIr4UI>S@<rI2M8ddM+!*~wMpLP1uT)M%zdW_Le}d_((wy7!lQy0B0~~~ArfCEiZ+^0<V;{_*_I;Olv?!od0s<JI2lN!qOSe&hK956NnP%W?fv50($s^zEtjiTjq0l1L7PLvn>_T%sK6fWa=g~P9sTZ!L@$m<w~58!W~jFEqcl@UwPs~-zc+=w*&9#ZXC!;EpGc?uO6;59kE!N$-~gbz`5S_C@tI=h3LRbMR;Pl*eGY?x8bxIF^iot4D2==EV#Ia!>Yu|L%=1(uYl_}aw5JQMzx(Snw#e4e#2x;NoPpN#aOqK1y+|<_%=}aKFnQ!hx0DzCTs?{xAChV#62{4`LJAT?jAG`ZvOXZj7vw5I;CjJuuy~<+RU&_u%;>RumUPhLP8!-Ky!%Jg^(}r}*b+y7&Ad`dGC0?nuarlc)k4hzn7IoHCjr=UAH<#tDV<lmrR--%!>v>~E>{WV)@E9a_vo1rs~-(i16J?Fm<;!dv})--HW{q6L8_|(@1RtbE%ez>dl^fw#`MTZj0hksK$83wWL#vP`=7vD5qL}1wj8QE$(&Oum%4px@zRM-i#p_x0MR|E1?q-FDm`RMlEKS)d%2lS8V|e_T_TI4)49Sa-hZ=2XQ{$=rS0D-F<x3_WP47rEZ5DijGtLU1YW?^k;*fe%Z)(0`#v<V8k@vtV9ecF>a>wb`T=r>J4q4t0g9D)si3;BnP~<^;`EhoEVURMvQ840=H))PPz!w>Q@!ho^VA-STad}&O@Kvk$DHw86W~wSlw~#zlI_b*TfCS7LZDwkpsvV7J&1Kc`NSPbz-yBT=-MC<{-p0_p-*6wFg~jo<X03^MQs|*hZjMx_Wpd}AQjw!(N+)~@cginh~s+i>rAQ22QQm(%)$eM-{bb1$X<WZi(0JT+XRc^A)@;X%(0!XT8e+ia$cZzs%>R}PIH<0x1;+tqu|}VpjZDW=VgH$trRnoo{9||^9yah+<BdV7`!nNeo2!hc%Se`(M2b=-&VW7s77{e8#1jzDG~kT$!i%mGKYCy|3asn4yFN78%-C%aE-IMQHAt`h+XuEmKuzSKl2n#`GiYgdo$EbA)iO`a-70c<dQpZ<m_hC@2fgu6uLA)^`Y~mP7oCpe`_ws1?x43QcW)@%&`=f+ya-&K*}E70kxQ#Vk&^ZF>QkI;80zLH#gpyRHKp=!XGi{s|<ISTU*E~|0B<ytc7|E3EKT4mBP@2{XDf@-F>kKueyXX+oeWM+}T}<W}ic~+58;3g9$pjgL@`ZiENdf3rS&xyQVqKB{w02G@c!TIQ9hZt)P*~QxsA)rzYWGx2Zktp%Md9ee8Nx4BBdlgSR#oihmeMp+mVS2oupOw26gMJ2aNq;Il*RLmy@6OwfS%cmihNVeK|e0CD_<hXp|Rr$!KeTsygW_7ng7#(+$jiacgZh$Lz;^K5bsbI!`(i9)CMuZO!E6o<B+)tSMLIUfrW4CC8y<y!=-9gTs}gy)dv73<r8qdHu9`^dsIxe5csU`sPT42028J18r_m5N{l1Q+?NfXV2g3W$(MXxQluGVBJY+^N)_%1rRHF_iynvz3&Rexo5fdwP)xViL>i;abiiO>$o<8cdy7L4E_VC}4xtAm<q}a4pu9K7bVjvUBVePt%<r>DK-cOhWyDb;n%2sPH274!^h9-?@Dxr-5LjVWik#TTnTfiL%lGP+7&ml_iuhiMC={4Xajb{VpWut`BJlDnQ+vv6+v>oInJxLk^Q6-!_Q(*#3zo>!g>Uztqcv{N^ckT$9o~$|JwX%@pN<v6Y2A3pi$5eP6QRya||&P^Sy;CUqvot_J<6=nsc@96-<h78?z0Q%6(AvRL%xovkAE;4l86X(;~j8LF+b^<|tM;i{ZapHe7X{Gzv4^*{}&Qp=U}GCy-fp58;pob1ybP{h+1&~+E7Ti&rzT$vK;CRdyeNusl_?4=Q38IB287+83oh9B$R)|t2lrvXj!1r-8M<GlMjCwS8fzq69b#%6Eyk6>^g1wo2X&jYRNd)*C{6-~16=BcWe9tm0oCNb~XA^4`V%%a?NiAa!E>p8mRgqbM?i~Z+dI6qQyFbs6>D-NDFCpmyErY1aIyEeerT+k#h=NWJE9(vZ5Mm;K{EIevz(gwPWQF#@24z)@{>ytn4iaR6r(MbB0!f-S4JYz0ir{YswrG{^^R>bkR_3kbw&;qBbU`&XZy`Oh(&J~s-6C$MIQ!C4rHc;G5)QmATUt+MAJA>9_h)D(<J{49D|HHF1dNcC0{aWxz8sy)t#de^p@bmbRlc;#{7wX_HdI$gk{(&}IA{VikI{F`JH*R1{EkX)bpt2TbT859G=xV0giWY|05xAz{h@Ae+bPPY+kWn(0eI69<);me{m)&UfZDuu#Lq9b~rOJaFK`fQ!AR=gUJa)1SnL*6w=6fb2GAy&?%+Cq%TQubm7hOC0=vvB?uB~s^PZ)*2g-mCF$K#d0q66*<%l?GXVmdtjDZXfiMAP}pJLOWA3_M*YmT#hpT~F%EbbDG5+Wu6Z8jCE6^>kpi#FLBDvG)qEo|Ldhp+esyL-#mMolkE!M<E-0xmI@ybAWaZR8=_`H0_Q(wA&u^*+Kr`YBM=oHVFX$f!e;K#|(^T)b|YYCy(A!Od=r`!@y(#a>djdJ*%H=#t%83yxuZ}S=)z(9wj4Khq>>pB0`BZ?XZWm&@T_rcXVw?zIx0P^zRYgE}icH?$NbNa5H|RAU^7xMKNnabv^QMMIT_L&r%M{dch2?Vi4{~OKLu8My^W+qx~3Y?k}uhD|YK8UOb64nyj?pd@<SS1k!O^6Ps6X3#yP<fOL$}B*zJnj`SmG0R0ddZ^i(+V)E0B4GSp(;O_@==n9Ik&9o>s`-F9=cehMOOT<^t$amtOfbCpi6FzImb2Fa)Z7Tnz<86biNGWDFhN%Vm<wx&iHy>L|G>bN6d$#nh)#=?LR;~<_Le8o3sl|~mD+Q!7`O-eDf5N2n%gvP98Q;E7ne$ig3Y-&6v%wWkdHS)&1_u;*##2z!9`R=Qi+FcL$b6D$_Yc^OpAPalz{nfshvaJRH7hXz?q=+WTy`&&t{w`dVuOoruwF0;i=}~r(J*mXp~X_vjrmNnB2-Pk3DAH()G&v-Q0E9ilIdnhWJE3VMFX<OqNjUD$jR1nWV1gViiX}({4=Zo8qy2`Wy|YKVhHLKOu4;iu1V6_b1H~K_swM;ENs!oM~@$WBJ`b3uWe`pd-v&4CiR9dLct!q{{+9YE)l88AzSnh9pIqnomjMiE@dOqiu282cw~!q?s`BYVkAi0TxY7>ugxzGViAp<!2Wm9EakHF|4jp;yroL9cKqq7p2o2_x*fvtfxge%jY3`r>60kvj<Uj3v|G$b08@W(GEPAS9szZ1@M&XF8hPsCYE?O8Oh*8AR!SiN*A6ZKNdPNh<v<l^1!5>3Rh#VAWFt++oKgD!p)L;uKL9@fK>#i2K5e&Pr2JdpH8bDYJ=K#vS3Z4DYHgMU1|6w6XUqyNtonwu<4B?O#6gV*U(rJ8v5rEvq=fvG#JKYsGz5!t{J#CEJLlendV=Q{H%GXBZ*LlQ?c3aId_VtC-&Tjfo#!nQwY%9}c-xoAaEFo@+|@4b5+^B9QJ=C~it8qMHxuTXF1bcy0hOu&hG5uMBLv$D8zAa(F|@3lbFN;&4wy?Q<>J|Yiv0$_=qkPIvMuA<`+W1<)9~Fq3$-etSDKaCSJzw6YKpd0t#7#jfSGb^+5cwdN1{wAV$VlN>{BGb@;|3?QWB)9+S*S!61AqV90b3C(Z`5&5t9Ui61>vIM`<@&(FV&)Qp-G(av>*EJE!0S=$jTjs8t2l)+r&LcJ=`JKv~LNH3Plspl+>&#d>u36FYrxd+YTVIEGL0=6)uq)0A*pBj=MaWEZUl#Yb4=7~gV7Q{hrfDD2Ry5M`X3n>KPcRMjTaWEX&4=2TC3>GOg4@=g#7f`geQ&JuTtQ2;@}z%Db3cSz>8VXS~}P?_FOg!M}w_>Tw>P@utAnH&#t4hRI?b?g2p>c2I+rC!Zd456`HdC|L<Qh=e4M(=Jb^IjOeqa0TpK->#fd*BVmJ=hNaY!9PM`~T@>Nv=D8Tc^r|IlfzBl5~u<CipLi9V&RU65P+RlbZ%!`pc~~sgkc5L^u@y{EVC4JR~`T$YmgM2DuW<#m#b{+p_!3s5a<{5gTbH334oSYyPPgMYl#h!l?QzdMT2e?_owvd4&30B74u6wAK(-d|9rJhKXRSmD22Wgo|TpIEQ%D0lbe!`n#G0lcmw(tMVGnH6<=PspP82mo*MQ#6StcjTjsP@CBUQk*eLn5CnhjmON?-AQen#+B-zHb0LaTb~mcnwdqVv8%AjPTacF27)ZuF0#=orHFrEKS5x)tM6<_Exy&6z>53~!QBrk}*+usr5y;Ix;Wa2ajn7Q^LeyDRBZ4HW%8UzjQj#LV*u-ciw_o;?CVGcSCzxj|S?W5A*f4lwvET?nNiB{DW3Q;r**oxOZUIzrPG#ASAhw{}R0C-ANSij|T+WEDUWs{gT<(i8KW(wKU2mL1SuuN>yWWs_Fg*+vhkRlgoHowd(Lrgbpj>1iHXX@wx;i6(SikajJWN*rzD|VD^l^hZEH=jnnc;MWZci;l4)e3MLpW7^;*0B9#NbPjz7TxT(u^AwS!6n7@XQ(cA@XBO*}Fvrb59vDi+1DOSK_KRbF)rcz>3bUYE!f>9$e3nVxQVIG~}!05f}j;v`}5C#8_3Z2L+y8Xe6?ZW=c$c8iZ_49?`B!K~Pu1iTr$Hh~fQPIo>z=2KPj;A?(P{HnfSm1zXq{;b|_A8e~;nAN{QmCTb<6RLl$f5b0XXzNlDO8?z=U86r@rdNVmgw}ohKX?p9O_`t5akF!-dmv%s!{1v*PJ4T$pz@BUk6?#Vr5Kol=NZs~<lGe8Uq1g4Hy5N-2on0AnaBlyjf{e-pbSBd#I8cdY#`kJftTQ=DRaJXP!XE)izqPj42N!R&+7o%;oa?B-WWGhaQ#`;2%^m)@-O@#WL5;VX*wj*PoU>;Px?U2U#tZLT^dsLW6ua=rE!dD@ZqQZ$b8h;3)?v%bAMu_}wR4D};sNxa0kJIVOA%8n&GRvN0Gun|X7zvpT8A&=QsbT63-;+|D`@7xpOrq(Tq*@NgobrzEEmjZkdu<j=|8_`4F_9FTIHg98v!)bIlwNdxhj^uhIjxKS{V=HU`@|S9dBEcRt6e@foT9Xp*~#gz{D6qhSs`q_XeO<m#2FCrhn<8Q6Rtho+3*?NR9m$19<Fhh@&t$ab#sa4;YI725dmu&XJ6vvPB34lhSE622jA;@lDMFw~s^xUeci#c_NWi;_W<BdcvixMv1krKetYdbE%p_2_~mc^PY*K5Z|`i+fc{;-w?Hk;u`*;-uk?Tsx;3La&-z;t@^K51a{AmcTd_Swf<nt0L7!^MYhm7<f6LhEuRuuRCq%W4S(L4Bc@?xC~(V2yEaij)_qO}yiMg64`D2Hs@<4Pi^Ft1iaKxLhwKX8xMedR*x*pnfeu6(QBaJWq+Yek)a!TZb>+R!uvju=8$?#apfTfVHQ|QG)8HcZ+SgDLHOf(MOd|^Qi8=6ph%mTpvOStK^W(Y7zcTdpT1+v9*t=nbA(=boxOyW-2iC>qM7@dbVBYNm|2RA_G=Q)0&{YH!ZIMmz#Ej-->k3MdQb(Hd>sT0g-Feqrw8A1}T1IUEGulO^ISr^yG@o<^7y7L&HoRrh_lU|MFX--$M9X#ZZy76TN|d{jBuktu#35NhNXJ3!LO9+UFMm1QF9e}?<?G1q>2&&@(f$=;lC82x04BN!jTZ_2Y@MmWR{;u*iPhbl6pwp`hy%TCjnc#oBsK$RkeS(x7nQn2sSZv>^z!!r`OR;5(<s}`1V|hyM`cUENhMJO5TZ~f{`!uinBcWlj;w=ZcPqvXr-kY5F28sd-4Y^R2wYY0%J;H(=4LQ#ndjvQQdUuSSJa9v+;GNv@-xNg+#PVl@XL_ll>B;jROH(3!Exm<c>g%}$+j9kj{Ef6*tMN5YlZq~(f+0IX4l2HtI!Mp)CwZJ8qgIq%@Qhl$4isUbZdjZS;)tBJ})I&Zk1jzVya?xh!h$d4k(4>zO-y_sOCe+=n10Dt0ZeCKN^gR>5m#T{W#Vl<<^)-;%!#@6dY$1l>laZ5_$5Ls)#x+n=AvFAO{Em3IcP};eRjwicr*CV+HJtD>`)ZGWf2E6tkW<vl)=`M8pd$A401O>_MiN?;Q3Q3%V%4(<)x>={u?dY3mccIGB<*U?W=EOX3JpyD9CD<J7czW#S?Dz(c25lRK-%2(S{o1)ya4tHQP)k&y=sd{=`76eR%Sjw~H8aobQoTFsp1V!W&AVt3Fh+fAh1O8kC07_?9@o4>wD<N0<RB+c3(32DYJ=$r~z6~pl8INvuZoXN@9W8-+6_hFd1ZdHBVyNp}5*N1CnbPYb;Yw*m3O<Rn2ESdkllJ%LtY+o+7+sf?vwYK$i{0xI7BrHG<;#td)FjDw9qP75DdsYfl!hu1;NevDJg^r_ulm*b3;-i~9mkLEak>o)t3IGHXba@s_C&8ovfr-4qDw||DDDzi?RaU5mn*&EcP{-HKCSXRN)<A{g&k6M5V!tRPbY5h3x;vqyQ-w<ZRRACI5;`B`xY*^D4G8g+neG`_nWlyK4i`<^3`~UV6NQn?gbreNaqnD>(ikryWGPjc!*Cp430LmXij#=g#EJa4%~TFmS2nr}!PI{|w6>@%n30r%p{0b%a>JqT($V==NQCZsg?E`Bnxt;7k77SRV-3bK^iGPyrcqSd=pi1$MbN0=E~&U&5M*d5g5~Q|%0pp65HI-^q;`!<hXg@vSH?)FF1Ou>L);+n#G+GRqh_)!dhwA@wTmxhU#e%A4Jmm%OJo<6SDSZ?p1}$yvf8eS+ByO?CFL2RWR-NM#3U@E<OUK(b10)Hl}MeKyI6ml$+wWv;OKwE*MAf_s~-`x1RWHE@!2n|F-_)-$A&^RnWyrr!q@P~bCEBh2v0<V_JczgYpSBUtSTuRK(`4@f^6u{@(-7R5f!AUbTu?I%>CBNmLn<?LT+<I0U)@UH&SGFWh5|0W72}I`<~I7m2F4(N->ljm;`Si8f7O5=F}l<zM}C#>TqSE(=Kh!(9d#s*X_v}!PE`^O74Rwq2=H@BZoI>BS2+XJ>{eYJ}J&h0&xqC;=@V|p(!VGVB{CX%j&OyRbi^=<4~|h;jiMl4bEV6>0RozqhD+3H4zIbA~Qj`A~N}>VY686TJX*n7k30b+YHloH(<?IpBbu#F}dlc4ZMbiVmbjKf9HP!yuip$dc@MieOVQ4&2=z{2$yLqGBS|n++uX#iQMtWh79LMQ8Qe98>|zvzBjDuP1l&B3qG~1DkhRu!$R}h9xm7bG{U({^BS$OE1)wXLF%g=YgKe%LiE#nKdeDA))555S#TcY3zubX3cC>aaHcD(<5107o0k<qk;q>lZy+q>6@Sm`u_NEfD>lWZn|nU>HkSY*IQ$`*DiN%MJZxY+GK~`pg~LLWiWclfb<5vGoawU8KS8JEdp-?SOSWO5VX=gB{Z|q3=#JuorC5NBB229#<bWOiLVY|i-i4O<`DGzkhTB|<hHwQY3{@RJQv9rWuCrs2k}wdzwTqG`*mb}*Tc)WPIc~4&#NVVg5sDO6%e|y;Zr)2*${GZPbIyoxRc!*umxVzrz(H1vKG1XcUlFy24N%cCH^6nH2L=(;TzAR~jBFL}{3_$8lV@(0^l>9nJ6lXPoA=G^R1`05fM6FTDdpx;U$9xd@Sfp(SLwn+?AEBoVZn0I%4XYPKp|sMRR^SppKypq<v9m3alI8XMIJO3H*23=6bG)d&nI-k0lXssMj}TPuxU9*45B*^rkzSDlT0Zk-*1?zLI6PkK>!Jozy#mmplDMt3?>{P96>yRf*E9YNu-<z6`2g*Q1zcEF6&dorW=mvjO(nF^hPPPEB9$KJFzTM(8{sLy)Q$Z<2uUs&M4MI@p`8cuaV1X+B&|^YZkgxW`w>Nay5dns;Y`p)ht~7N3+_DIT103pcpImIvB|C{ljug1_ou25HFRqr+0DA{#A7V>e85R>>>`tniS#jclgNsRED!cqfcsrvKe)YqL_>gXAle+yqKr3f&hehc-Azn^)<;}cNGf@of;`bYMu96KfI%kA+d-=({Mv}vJBH1Au**`-B4uIjut+AbxHpc)kwxw%R|InN^FbL*7VCKc)DzXiLBAFmDL*25Ftnz!ze^SMDl35WTAnxYX?+h038^XB49geQ=(vBmvMe)0ho1fATa>M^Y1i9z;(m0towBO#DL|0G!IM(?7x&&A^eZwbBwk4l3FBa550K+$Lo2hQSKzvmQU-vx9QySm}qJeWTA4>eTcv(8$*Glc)X+dpwF1ti4uxT;jkalfII%rwtqWEB1E7CiG_=lJX-<8Yvrzq|0{WjE~@ntqsB?Jc9Pan<o|EElt=)R5*-Fp1pcM<FKR#7nnCre4^}BP8k5eQcp{OvZ-TgRYm{kKqo0MnUQ(tO!<~jRH2;63RRzcd7H?{D>5p4cmm=x-Pp$32#_0mfddmIjUo%&e#AEOqbY~W>F_lKl{pg`ZduG`T+1l{5UZ->r@kE!L5s{U28C<1=k|*w79)4XfYkukVySZg!6O>sbw<0&G>Amz@FkdMd?n(1yQbLgt6T-gIRiw!=eqC&Xy82|QXovb{oW%E2^JrGK74~+u)7w4}5HxL@&{VHa6TUC?cE}q_VF6DQYt6zby5lsgOUy8@4WcdCX@UXbL;!;tLJ$GPwv=4UbEAlu21!<nA}y}ds=b2b-7_*QJ*tdQAu@mh(*(V&zf(o#83^DrDUNt~fg*4OkwpAzdPa>Hi06sG0zz%<pD;W~GBOkfkokOo)ZFec|4t=hiAhJExP7wYCiZikvn*)a2fV^P2jdP7fJPP_KvWzk{D#DV8V+&8&R>dQM|EUzpP@qUy1SD}`r^S390?_^B|fmv(!LM3=K7TAi;vF<tjm%dq~99Og`vqfCDVvtzCDiTIZ8<Js{<+}X|%cIEuXS=@u1<!EPY4}b9GYBVDP~_n+GTC#6TCMsNuJiw(OugC`d?S`?R^g9C^yRu73p}JMY5S8!l`^H9H}LS$QH!6X_o!6c*>mzy?XxUyGLF)>SF?M)(GS`|P3FMEuB(d9cXxtyAwdjx7w?-bpV&5%$gaMV1c_s`5VGlu|yl8`+6Y=u$k$Q`}pzWNL2DTl^jbxR1wuqT5OzLuge5m=A6(h`oJki$uyi`Z{&cbgpN{N3oyzeFc+^!G!!)7OuCT#uKiU%~Nr3O#9K=Ie$+{iINfA$N*Z@=oc7pD@t;ZU>FDmG(V)IC+uAj5s9?^|9{?m0d)a%0aUrU9?F8X7)vPCb`cWJYbfCwQ8YW(zDBP2gI_-M5PFrYtQ&U;S9^q^yrVcJti|*XA<|0C&CI9V3O1{56Aymuhk2GLz;INPpf)II^$AS*>K?x>bg_^NC3zT4&=ug~lWkpMo{>e^9V(`QtOURY01#jR*QfxY05kzT05u6i1hFikQQ`H_`JhkQOka=f=)-J)xcw9C*gHkTo6E?<BHk)_u*_s+v`3>M@hS9kkr9Qy6&GfF$Hfl)3<m~(5CusfLKxAKFZP&?D|GK^?oY*bbL|v6h%X|&c{Bv01QiNFJ$!1x4y%OKkFdyM5#MLL$t57|BD4(!&u~^);J+AT_y|)>+RHS;3^D2)>^!=Z5ZvZ5o?VXcpdq*+cR~<{>s3HUjk!OnYy%exp~?edScEx(H8!*oIH2fkVfa|D2|cGLWrj--tq3At77f)sx>(1dpNWo?ns65+*bIJv0j*K#W+7r7CnM;)cofxLusj?hqYDjADe7lGyt~;{Ii?X4Y&}y{rfZAV@J#0!c`VEvqBR7?tP-sRg;QN9IQ@ijA(bbgp8XnXR!mq!$cXZo1WAgNt&HiA(C8CbKyuL@8khtk0-=%-M%sjTpJ@q4k5W2~@{=8GHG~R9L~eIvL_)aN$lnN@bYx_)!%e%y^~pHj%y9>Y*%q88@(>#DNEjQMdZf+$g^7u8L}kv%^=gC-r<>ho{a`j4tS%NCB&@Qt1%fn2kA=AehI&L<BN62gjg2pY46|m0rkz4i9EOE)V%IPJ+Q&xo5hWBS2|-H;rB@&*2^7Qp4+;xsE)qK^xb5R6136PCQ3Ip2EwbKs00TVl2xShuLS;6b!Da1lOT!Jy)Q1zAGnkAR7VM%t8zN!)0-;5=_18aYj>=+U0%h{D!chogad#JQI531Gpuj%32gEq6p{9btVXo{e7n2q*UFiJsuyLLN<XoU!?5nfFwjPS4K@DdR!$hcrkuMqv>m8)RPH_0}QHTc{df${y7<w6<VKY++S1iq)#O!Y$ad0jSvK+Z=|3@=tLC9laj~{*u@rZHAkk(!R0u&;C5b4LZIB^;{NmPc)Kbk)D$S@Xjs0@cV4E#!X_8ub-LOn)VpUL5{aitI%!b4z0XyNS0{)Y&|Ed+;B4?*igj}tl;<*_k@oys9D`HtYMqA|PAmCh&<|1TFvg%EQe6A6||ITJ#m4VpkAj!_^%W+Wy}D#s>Lh|$6xV?tQeyhxm6LWsps6Ebo_Sa~^Rq0Z577+!{3!S_fX7a{%<R9lS&H~if5aZooy%ME3aQ^apV+<cnF9K(bc57mPRO@^dbD1ys66cG*g`f!xhC6v~LDMuk$EGWZ=I2ER_9fLs)mcNLXu1Lf5G$;>RF#JWJFtc!j+z5&$IP#eb$9Fl3pv?IQMEn~Ivz1Q>Lc&~hTwHk(7m4W4iWwrJVVXz1v^SNfpkO<=#Ynyc{bn9(!oUs#-GvF05;?n=a63^9JB;yyTN(<Nirf``szhS&!#5M1Efa*@Y~;UmtV2AECsQ_muj*?6W0W&=Vi*{-MuDp!F8V`*ql0vj1TIIBH&~SjxvCZ6^R%MN5+9_?Bbbq182EoOMea>R0us|Wx=)R*4PsVTf7A{m6O0IDTkvXxB0TItCN~~pW{Cws6EYE5NqK8fjHh*Dvep_HLuK}cO*8`e;gT~%Nn0j@h>HoKU9%cuJhM@lhBfc76buug1&)pgi@<vl?&8f29tacq4N?_?n23$XSKNbqE;LV(gx~UwfT&!dJkLQd7xMslcsF6fKc~@&%{HN#v{8&)Z`Msu7<Pf*MWQhuF?@+A)bK!o4=NhS*~dJqxpG5P%#O@7G$aIrCg02*V>J<?4RZGR{`2ifBtn>pyLlLaA;Maaeg3IGVJ965rUb<)qtp%o<?XiF4huoq1AGZDIMX2(qMkYKBAWV-9}7Y|icF}4E3VGoBvY0NFi0SX!f~LAa#cE1!wr%N3#H?56by@k10f1QLjW)UAQ+M<A_N2g065xIaRT^wWJ&vUA;k${FM=9&ydtU|W?q@(nlWF2`5~%wP$b^Z|2i@bCg3bx@VVW4ncVzD!g8_Ad-pp}UQfFp1au1^)Iys+n85gYyYxRs%*$Pa7bY56B@#D}P%_-wTrRfjOTcsvc*)yVNT-MbYW!d|wG4ePV#mLxFhvwW3N4DcphSV##Fw*f=$Z^8D&p<NBZL55rYz<@p@Y@}4R+wUMk14eTB_vm8vudnof7cb*YDT|nZE)eOuZUSn6klXU=mv%tpR|T@Vis**5Pk?Chs3x#=`p%=C^!BE?MVX?PNxt(G9#ZuKg~gh1~k!q8A8J&JZ;5t6oqUFlBN?N%dpGT?gQ^AQLc7e@vpvp==ZDaPFq<Gn4q~;Q2l^<r)0bIiOd|<pNh^oR!sxEV!!m`k~52lUSoHy@-=7#bRC;=(sZ>3}TQ7SF&lFu7)H^6+IUiTDEn|YRga!lJ|rJJ~_Dt)L3mZGAuv`4+ix>-%J8&kR`L<2#F1wV!5&uw3L;=KW@1?tyLFFB^IHegGW4-7C<xa=l#QrkqPoLF$3UQcgmdoHaMWQu+P2FOL<t>COsN?v5s7Z@Q-Cm>~Ca$>4id=M9{fqeTU#_;|DrdYvd7A>QC}~1|qlJn~Poy5zoWd{hcL*gonKLUA`+Q9aRNPym<)hlNM`=0z4RNldyfG*R*~tT<>8%gBp(|pA))6=uov;_e41l^C2tbX(;uy`dhVZ{oZX`<zbIvF8;-FXKbM6PJ94|feWJ+ViTonh#lXm$@XJSfU0?clV$aRx3j-&PE|6=cgyIMtWmRz>j8aB)e3zB8xOAqWNJ!WNje;3G&&r27^7pY&r<zi95EJL-epy&7I(nC#T7&^U%?0(au%fiolNp7bWTD}RoTY>)2L#WFxG^lKso{}-qrA#!^pFT_ipD3`L=}t>~1DxWFAfekmO2pBv4AJ-x|`nt(XedK4P!S9D7;bSzut`d_v|oHvvQG^9Ogfd9r^s##s?g4V+25Kz$D<p9R+YRhbMn(O+Vg<sK4s?Z_Rcg;@ng(_+Za1KgCsY#W?f;1Fg*Z?5d!ak%mYWY2B-1n_V$rQ*SlZD25fbsFcP_HE5~<lvQ_prp7wP9SM^R;49iUos|ApP0vo%Q|76s8@EC0@vdOq?3qeycgVw3ufGcp;v)gHg9Hf(*U{jkW0rO&B7S<D2%F0G_rlkV7uvl5#iLJnmz72B1a@VM@2a1wsnUFXv-&rdm}2DoEe`XPsA9v*IgokxX+H*jCK%T&!)!Dlhp4N7*g4+nN40(wakUeDd@^UO^X+}KaMOIPMlv_iN(%DM5xy88wVn1KY)BIoh+kDcH`D<V-fp$d@m}_{UOOnr$P`}a<`?zL+Po*Z7QX8io#dZqTqB`0*G>#ivYU53>8U%Bz6GQKrT3}Aa&f10Hq<Tqp%9V{l90_9Q5RmVyqhFthz<em`1`bI9>`f3VUX<*gX0rZ+oHd^ecPGu@gnjBJqK*xH)SV_pWtI2u6>crL~u`=AWDhYKxgK1J+|@fF-M&^=IfhMXNn&TmxFIT)WDD(P3wV?IF(|rjDh^ZbFUP#Pf0mFUG|LYvS`DEpw&md!bt$zWde7t}SHi&;@QQ@NP%8EKei@naP2PR_FW9SRXAfFVcu?jZkk-Z)rW#8r@-o*B-{nI!{P1v!pWuP?+>6lGX)2J%EHyLYdR1>4x0p;dkaL$*F|#%zB9STXo|&I1ELzqm}lELPxE(m-#v&$=~H8&9{4tI@OlU4fCGN_XGWiObHOcET=wRkrSqL690VJHTV<=dRP-$dGFjsu>kmb$PPp04s;R|^fqCfD35;zWAd>q`R0L)0A)vH=Xr9zOes$TOIr%RgQUVTJi_jq7O&fL9fXwM0k(kAPpW9gn^q!%HDJ15HF2X90MKQ(^aT&)`SD#@KfL55coRtKdcqIlku$&vp<+Z$o-S*WygQ{I>GeRy=vK3B428CwPAt8&VvL*HAr~DTPl2<|_$pySlBB|BUx@pNA=V{c-JjiU+Qwkn{s^+(KTI|P<bGRC$Aks@v+Q}FGPGh-b>P)kIzi0la`_M{!%&lF8xl~+6JMDz1=SaIW9Q$bw<*>)nUm3r_cX@*2!*dHDlzUK<B&kVP0B-=+9~d_NeT88>eBtK-j$L<2V%OrZ|U7T$X|$8KeYSzxzyJzGzcYk>_qsCy4rWd^FcCX0|+@)VXEIJ^@A?8QZb9&j>XJJW8-BDrb1?*BgYsp484>i*6NYZhpdmA9;J>6<e5II;ld1tv@w)2k`!hKuZvnj>J;(AVJ~3%JIP}C?}D{i>jkr4uc+h#{BW^%ygSebXHfN*dNboNAZzR)UH6Mhx4oT13e<9Hw@Dm>+Qju`BU+5|&at~Y`v^EV{;gxREa`Vma2h`8OM<ESBgCf+)1${gx?h<^Sogkn(77G`<&Bz47Jt^}iW%v-Kg&2mi18<iD?XM&!W_}v7s(Vw>z4L7XY%%4je41#zwioe5YDw0Y_Ecqy~z%ZEE%xiO?^04m!>Q91`3wykBt4}f`PkplJSF1)Bl90DOMr-XVUf2#7+2raj-r<ZDIHX-mwk`(GNLcEOaRFMJYk3(xeLHL>-R(kM4ca_Z+WAM`fk_cWc3);zs`ZVFWx^E{oKKba&<^asLIo!bk1n`?MA<QOY)BzmCGaYOI~NjQNwo#~&QS0gcsM=>M4hdxWZ2L9PJ=%~LHu00Rt|fF90=XNSSg{=0=6RJIl5R!VF|4J8XjaJOzR^Z)-dTurod3hdi@j|n^r8p(L#VLh(!tQy|xOt>aem)0n?G~rSd#^`A3C_s$V!Q&F2zvkzJS3Tzopv+1FTK{%NzA{Mj)jt*ScUudm4cwP-8>txp!B@N7(DvR>L<4%3G6vNvgB#aX+Og{I*Be#KQd@}oH&u!_H^D?#eO(vZg+&jrJTRyKcxH%-d#eEVzlT3>$ofdIFdm`RYfAGIW`yJti+`pA>jMZ-jlT`ciJl=_LlA)mXeTwmU%;svZ3lo!w=@C?X=jEkM!vy>)YJ=wuKriv^c)J{RaXarz@W%#m)brfKWe|TqJ|=o@?1ddAIn2j0s2GoF3BHOEg<xr%s+6REbMDR(>i)un=rZ%SO_p58=G@%_!vZ~V?i1a>0%bBFkGwX%Uc2yd-qG+&#Q6OjuXq?E&$RIZ+N{y#j5-VR{OP97)}?&=jqs^BT+;6?=;Oe*wdl@Ni@rnbv4?rCT;%3(3~z{`q@p%K5NhD4X@rOr0*E_Qym2!Fy^z8*H_G2_=t&jdmKWZI-lCLOQRXq76|ZKCnup6QiSOup$;Ibg>b5l)KGxUy29JtlZ=VEehz+ifcjo*XkH%C^!+OF-YtovxlBt2NMePXgx-6lAt?_pSKAh1i)g$YNt2D?#kmn&Jj6guJl?lt4Po!njpBAQo9J#4)^{ylFO80|phMs*l9<|}8;#r+s>1+2Z3VzZZ>nzViR;ikW9<0+_SjLx-}`tuU+A8<An(~l3k2Zgm?@{XOfGrfIq`b;iH5md`XQkPAVCow)@3X&TBmh9VxyC<Z2A>SE_tHL@@Jk5d6m=}Fl<w0iGjp*D2P~A6&?^5MR>x)&$gKI_$4yA9sC-AYJvg{k1%~Fvu0!&&%sU89-~uG3MWr36_Xw%nFYyRt-~P$Z})j;%?n^7w{SY;ZMY~qgEKA-^qhu2FKnrobTCzmCNV4YaDEdJ&zvjKikoW~(N0BAeD;m6bG)du5nkq_%LhJl5L)4t0VIDzXs*XRE@xi+tcMf?BM?f2RGGQh{);QYuV}587361#ory*(S=3@!N{$C-49XEVKUB#P7HxK!_oE4$`x%j01UFh_mg#gM=K-|v<eKbgH6t?dK8lz@P+stsmHtDGFqvKW@nAWmMJxYbayiXr{x9;5U|zIvKro{}O4nFc%Yew}V^~Ikx@<xDj6WO6${B<!56X;NmXBEtE30@LA=Ve_AfD)%lQD&!c_+9Y?eV}FGcl(ND>6rTV0hgi+2M+|8--3xA6j!Z^PUSs$b!;&6Q*xmIk?E*G3y<jX`p8~*r0cbC$#s<3>LQY2xlmBgfcf{hniN|vajHTOoj$+n$8AW4{)MGjeO?&*9gaB$;glAwp9r^jVROv-=|#N@mUx$B2%|>P7n$F^#CpF8-*>KO*mf2PJhL4>PhIsZd`a3$;05mSdO&$*%(GSTub>UPa9YZ`qXZnO)UkG?Y(F1rN0xH*LixTW>IIkbx__tK(IkmY~H>TWv8i2x#>R8<-{_gc&8F4<s(~W0OgV(bnA3!eV=iDM62a;xwvE7k8-pIjX;QVa-xXg4^gA(MX1GNGhxiAmGE~aWP@3jiEi$?b2urnFFBqHQL+E&Ev57KnIg3>k|-Jp<Rm}FnN+JUT*9)CrtW(|u8KkYLLa*ef#?fU;X-4q5XYczjcwjK#bIL9?{N<|91Ku=944tXZKlB`r(tnBiJKm#McqDbkm91cY_)@SIbyQJ=B7lv-$6rlbyiCER?u!rF7Rl%n}hJhtx2&*%zEvN;|E#m-y>jIY|1HknY|ai4C_bUvX#kWJm0*tkT8K|ZAl{S=ZxVzzX6>qLRu3sIyV=+aRXi9_Z|;g2(m2*Rc>Y{2F<xcI$ddo&uIr~nHVAxXe~<9tlS9SA_?^2<0uvT1q%#_92?~$YIMbxF1NuSmc_jU(%*_I6?lqvU916G4Cr%j!IT$bqWi+7Hdmc!5XGF~Z`V@rdb#EnL!T)H2>Z!3k)mA6e*#Rk?PdAJ#|u8_?Ij_zA(r`9LLwN6c__I!OG9L<;nYbSZp0P|1c|$4c%3{T8QQa&`Oe)=7?0Sh&ETli)YnLA&pMV|P$6{^j;qQU$4dCc?b?(qUq7*v*OfpTc!_?RF@5*K`$+1FPwY-Lc9bKO@8n64b5VIH@n*mW&sgY>Z+gX3f>IIRrMzO4&R*>R{mb>1bS!42M2S;;rN=NtDLaxH#paa~z%iXyI)Ya_sfl#5d7RaBlX%~7FV3YvAuV?G_I?4Hy5-5*_D&sAmwcMt(TXQP=_dN5Q({x!)n0f1T*WRswvF1^w!l0R%eO%%kcwOXuvT<tEl*@31j~jgOt=MSd!zxC2LVrtwRpu$z6z~l5tvLR_y)%i9`3Xn07E}<DSv=+-$K_U>>#4|TV2eP;gvgcDa|Err@4&j<RDDWIzG?>%V=yl4qs>+?bQ<AXW}{(j(rJ%m=LfeCkH`YGk}(;on?~>{lzo@nhT4ar?&mfR$Kz97ny<0Nck{VpLiIB*BnJqncWSLy>w^*3X~@zh3%B|VihbR0u4?1P8BHzf*wN~C0wrAp(hNqvxOrpr|Hgh>lnLZG%SP9hDr$tpKf;})PpU(gF~SrS88$wA%)^?CI9p|Kp(%>t=a=_+E3Nw#TV1U7h)QA^Hp82TH+Kw_g)TLA<XX%3Kec=<*q^vR@#rKo`q`We|&P2`9_9PN*WFIWL6Y&xu)*~xa>(Q+U)CLaG5hPAaf%C58#ft2)$<1@&)Q39)X`G`r~jRkl3)}`$@yV{;<k)$*TmEHj``$4%Uo}xMpFi`pcl;4Wr-wLbi5~7?ReWIG4oEGpD8h;2n5s4EHiFz<0>oo|HhakWKF;l!b-DJC9ovZFMsTMEtFFlIHCfad^i?-TA53Hp|yBHlDjC#DKutXTc+Npe?I#LKTD`GEU8d{uu#QcG-K)1$Hb)A)<_?DB<V7-Lxhbl<`}-ws{zL2n~&pR;3%Cuz24A!Aw?QnM(L+4@D={{Z*I#kh_?2ti;7|L4V&Leq0#|SA=xU`eRoi1$Vb9r@NoX&s+11#q&!2i!Z2;7&6~}-J~Np-Oj%fDDlqUTlLL$6dlc%e>VX_2*>Mb1!UMmvK1kTLknU%L-b+_P>1i*6jMigxYsJ)`K)9{{k{&O`%g<20eQ=H#J;PQ%UGr?cj?O_fRBB>K#UoCX8=0m0pMp1Ea=sXc1~LO-R$NhLp|irCJ0n+WArO~0X4jc2Xm18Ltp?JQY`|04eGb3cT7;P%YXGl`)%Ch+EpkLAb8afA^4M7?MjY}0W%^-Z=xElmsHsd_=WsSv_AHwP|R)|Ng9OvG6d8Q8}Qx@&W?gS^I_BI3IfceB_P2vJYak})FLp80O1u-hTv2%pUc_c6);Vbz!Sm@xNtho5gY&5q6-4ad~1EAX#kK0!w3O8H);XCofH$4>{3q;T{5PuNIAa@*b#R`(@a+f<{Ot)_#yCDC^R$xRy1Z5z-Kx4!hovYn<|q`DJ3a+C)6L@TmW4FU;q`uPEHjRlPEndw}Gm<hK#M0J!6$1|3X2XX-#Gp#Eb3CJ&m4u%!L+C-uc{i7^{mPhpW>RFHwKNGjkI+#3iH;i63myF&f<^+ue2JQ1CEh8UNKWhAMV;ju;)^id9AvOK?FHo#|JTF%G-KXkN~SOsR2@hVpoFYnDff{=%Pb7_y?CkNV062oottJFZBULg^xSi?q%vAsWuawV$I-^u_w3w2R9RRcZ3aP-vEl*}0Kq^q~|dMwPEQbq0>Gihs!-QW_=^ZX)A>6f!at^r>s#N)t&V5>+(ZeGJu9D^+QxMj^W~ltM{rc3#6t%}S_aZ`+qeWnymN9P0n9WsvHGj7(91YV7)?lGn7oq{_33ypISgC=_O33IGQO0W&}#NT^0FXs{>SA)$t(H8UoWDOVT&jJk!4c7@J!xRJ?Q_@$D|x=B<KKK!qmIf_s6T?-Q7YOcojL-W(NqO-ahdmD?K#&yw%v{FSUN}wgJQdti4qL>1Llen@fyY8~kM2ljSQN|$RkSQ6FKmrLxf`TL|NTCB&V=<?TdFF7z6}pL<tGx@UiFw=%iW*Iq7x&kFS1hZ6<NNj8MLVb-RGB{Ax1iY~Xrt9y&d-I;9&F+w-(4j)or5mILWAyzq|XI_jk_GRL_EF!R3mtRT-##FKpD5?Ye9r=Rlrx^wq?+ty_noAGsGje?mb*J|1HdQ9kfpf1OlYUBR>RMQE{%J78C&qhU?^I0xOc?o}JXl$QpNE)e&Ad?lIeCjE>fIezkt{1GH1&lSP{XHu@V0(ftfLDjw)@-}@c#Xbi%YMQo&)FIj*be=cNxJmuNYvPIs{U55LSF1XQ?b+wR}6UJt!Cg*qF5B@#XYT|y1O`xM%%tAw@(wS8p<sT?-xC#evO#me1C&9{xW~+rE9AO)G4$q=`oHD;2JH^g$$e~H7wCpuZ$B>WuQRtOTKdki~7B5YU@HN5At3+f-xt2NG{DUxO%ls+Jrpell{E8^i9|%xLj_rCu?CW|DSa!GC{Cdo|maf<S&HCwK*M>ABRsWSbuZx^(FBc`|QN3+ndo@b!&%x<)^CJz{A>=nMuA8Nnpc~s00=~56GUr!v3S#~(esnmJ2Sq_L+Cl#ykS<FHW&on=W#2k$<%Nz7Rq?s_n{MS-V6X(Vj?0N5>}p$gg*7C6JzLJU?@B@m#gapThV`hbS-m)lMAiY1<{hfRMyn27Nl<g3*#oMPxWYa_F%W{9N_|mUTC1X$Nk?oQ8=sdy5}}!kLi8?-rVSDyDoapqr)7j*twyWNwI*2qnlHu<Wj^3`?${5MUX21LlONugVA<uYZk%$Q=HlMtV*hNh_>|uhpDE8jaU;%|RmH$1LsqcRI*G54Lp%p0NM=@6>X?toTTHZ>Sfj($Nr!9}$LE^0AXjTZC=XSRcL7cwLp>6M*RA)VsHw~|tOZw$AbFxD&&IgmJTXyh?>)68DDv@)(hC4L&da4e^LgBe|8un6FCle?{aeQZz-=|SLq$v+1(L4>T>^^#RZ5V^@D7XpRmI>n>f2o4srvIg{#}!E1u_&c7R<93z4zx3Qo~VIJq9mXZ$n=`1r@GBo)Ea|cqATGO|8;9O4Mort#+#nq)CG&I}b(jz!~-IPTYH)ZND?hEr6Q6>y%0UR?lyrcHMU^fJ8=gxxY)N9#cT%njxLKK@`JZkc}}!N(<ThY22xq_i*ByP)=}GMV6rPMd3d$ghMb)*uV3!dzp`_xZJp(M@GdlnC`cI?Y+_5W@32+jAWc=vyOH+ewNuezAG3(^e-~+wYNr>aSD_Ip3pj!z-zD->~7ai#}I%^^tcJl{NK#Sm;tC8i8|K5%>uyyAVm?aw$uCZ;#&qk0Em8-ZvCD&&1*3VmyhSWL@XMo;!6u4yVp*ozWnZfh(UL^zVz5(4c}X-_gQ+(uY(P)2&vF;0?RJ9d30#XpUeb*E*U?j+5<6K@*_4`j<UqM!agdtNxqR$pG<lPCA`x2HU<J6Q22>yMMwaHVvWpKk)pN8sE7O5Ie%#FPVjTkyh>&S3Yy@ZVbxvBraz&L++z;rOFlL9nSb&Cq3BCy1iiN6fV>)?-rl5qb}p|*h9##SDKe}*Fv>>^<fpT&+~&k9CgFk8x*c>p0A>|NAn+JHbX{A37p&{Am|kKb)eYj2BBYe7qW&0L92R|((>(w{05t%w-LZeTcx)l(W$RPps~v8f$I4_(##DSdt0=`hf8@FjXDXkje0sxHx_M2Q5RDQ9rwF%%^e{ZKN}53ec-HwJA_9@0%afq)lDa?-TCNZ(2kjQ#V9`YTGKDaTg%H@SM`5!+fVY5blOAj2WPI(YQqmNE^B&mM8CyJabVA*})|mRl58he-YMb%Zvx1*?f2-fG&H1{$_qto1slE6Eb9U_Rc{-)j{{t=kIzRu!0kYH48Q(2#_LuOo#ONxqv$Y!^uW61+5Cg-@ci9_5eG+vI2G<}fnf4{<xB+0|$S|2nWaS$<ne7^vlAa1Xf|IDi#WhJvh2g>wgdtfH1VN6Y2=Q1wa)2}lV<>|{3KEA15fTv*kw8R5K?;(j&;fQbW*SaAQY=fIN1g`z)u3waY2t!kc$L-z6JyP>Ej3`&JQYuD!oN@>Ejxh_QynBaaFQ$cJ(4dR_s~H(LvP8}ZhUPsd&4oqv|zv&tSOznAK~P*J*S?qFFMM+bB^Tl4mzU4a5HWK5=!0;yM^ix#mc@ZV|=iOX@F-lOtIpB<Ac>hM8}HZP`I+F6(ZgB6S<e5?!nc@K|%7W5Bmckt^b+wJ?Cc!sAuo%O!pd^23Eake%Gs>b~yca<WT5z#wGQvtim#;9@XPD(R9jkqQOR7N8(~LX5SY{iYtiR(Y9=Y6rCX|pZhh}K`l4?t7m=PeEeRMtlKnD)RUT;Fuza^5VfHhQOMc7Bs9S8-9ul#7k%r#`n<hlzw_v1s{sokJq-kYZAdka%fc)8?v_kqJ6cQ}GfRctCT)b+>|q!j)c^iUNfFjsiX*pv*7t~CZera*Zw?M(HTxfRx)bX~@xB+wOMIz7EK3rfYq)0Q$gg<Py<E8oyDhizn%uxl(~-8H!B(=E(WtruObpQSBF&2kDHza$t7vXb5(1K#H1Zlgk(}AUHTj2Q!?z1uE)z-WJkCzJD#xe~WRUtPCT7Kf<v`Ro<#Q1}!YTx^t_dc;HNv@QPSkNH>cVB5lGD{T1m;^&yW&vSG9Zh9?fUs_ngR>-)9-HqBtGo*IMyO`bbFTF?8@6Kl`qmeT=w1OaK}@D4I)wk(m*5R<%}8gh;^jWSez{Q?1%#Cu*`tk8iw|DT?Jf<_1Ne4U~Z|@rzd41d1ZiuS<l)?z3_nr<u}=0HxrCKY<HjNGb%UH80GWxwG#n|n`azGNcX+nu=!Z?h2=V9dt}Tu#G%e{VujwaG{+8{3<3R0F!Z``ENSvGD=3K-B|M<c2C399tW(!}F;fvB*(@&MC6^~dL<Q|df%c{++WU9okq~&^|6B`g5fV-C*%T9dC}&-%rieZchRuY2G|;e+{TAzkylw6ajX7CPSV;<BJ85S2FBK*yQ<V{?KWU5V@}(v%YJUr9Z}NOtqioQA9@wAn7Xg6q&}|W9>@Q0o+ClXLCe<5f@=U`?kTx%FDDvR<_QHC@?wEOPpl{yLz3-HrxhyBU9w!YTK0_ukkJ@(+h1=j|K`5{hDo6wVR4~^LvF4&k+V%lhIL7-US5A4w%sLSA7CLJN@{k>19cV{{C*6kdZ2C#tgEuYin+GEQ;;^f!%@WR5mNQv|bRNnr%=h8gLRzRQ<{8nQj&Q_Qp+d9*0dvFVofrvbY9a0QY|7w^ry2w$>`(bJi7Fk=c^_&3y@EkFM$_;Zf5HrE2tqE)v2tY7OQ6^Xc1B&b7Mg{uH7xNOVq_&}Ul{NvtYj_Hb?7QwfQS=x@M|@<>Z^sCixTo9Z|bP&nj^@{v!jHRT`(8Hc3}G!WSD9I3g@68+<ljY38rZz!8Se%V96zwMKd=-<)5gsah;!ulU9y@)Ij^VhVh{=94>c9Slr%l0fUMoKMeltN^mRpk1g2qKH6|qq+Dn9of09g5rF6FAHZhV1N1C-4WYy#aCS5m4UEA(1@^ueM5U=l6p;F+#I(qiKXgl60<_UE1YUvf0_vq8DT8ARrzMc=&zaxXe-7baLVEkx#v6~o%bn5J7+FDi{>z}iYA+)M%I+rs2T2^%$5p%@*sXQ8-j{-3-lW6+%$><lwjI?Hv0otPYIl^X+%l~@x#M|;uyghfrPmFWu9n}!PtF}qqPV_=K_ITV<nwg~&#%{%;u1?<iWpfb#(q)g&f*CcQm<peoVZCDbIZoc^Vo|QC%(%;1%UxFf@p|jnKs8@OorrS_(Kz0WEx)s|Bay16O+7ig~9inpO{f`P#y!Q?SrpYAL0TQSbIpM|Gq3h-Z@J12zadFxudb?5x{KZ1!83)x9TTt3?uocx;L7D#KoK}La2s;h6LjD0dS)mx1zJe0zt(>VGuOf0AV*0L9$MQRGhT>Yq$DQ%4U8jr~Bj~IZus;^90xzXQSJzh|~>P{g29zv>5-HJdvikk`08@Nqeq}L4=VuQh$hkN}NkH=pXE@V3ubN3;&eOGtaG5&@(*~oh|C)MYNp4fms0i_?2W#cmSp;f+66TZHTBgGFH=U=2j#B7+`*714-nzWRq+Fl)(&R7%v2T0DJ&+0OzJ;l<PdtQ&XI94r<;qpPd_frl`G;iA1DkSCE>hsWLCMT2hltQ76+BMO7xIP2-q~BI;F}Qa7P)Qkem=rZ8Kk;!KmOWTojvtEF$fcedC%9Y;~r1<Y2e-f36E?0r@DxMv*oaw`Kh^DQ83K?Xtq;NLvEyb2IT7M?Ly@4f!n#W*1p28ca1PCkw#qSw<Xnwo6OG92xqi!M4{*x!sV>ChZLj+++sh({=V{mIAncx2kc@p!K($FXG^m!h{2KtClpW<sBsRO*64m032})`HPIq~)S@NK2WxFqbkt-6NtY?`YKKzkO=t3D;KPSO`@qgC|y)`IRoMrww3NXn6{s${*l+xs2mA?+RR#NPFAsS5tL<`U!Fvf1f?`$Ke}ZFNgWV|A2q5!(Iq}-+g#+2%~cO58eHH!RNZ4RPVsgGD!A7Y{83h`g+dayXW1-ux!74z2_Dee0$$EJ{^aa9O!)@4wp%hvGuB5O9xiWh4?uKpYy!$<3Q_H?~D%Lx`TGhdanFqNtAgN@4r!Pc|y-2*8bfaYz()hD?nm846T_Nc=bRRzic&}Z3kAa`?^ZX9v2!iL)Vq`<{rzsWxabkoxF?v_wT(iu4d3L-q+rD16-Z`0);22BO8lGl0uEf6EP4VAQQ)95^*RR$&lcl4?|({iEt1RBRUR6c#bIJh#?{+5{QV1CP^|J)i?RA`9&Fhu~m5RFb)W^qa4?r%RL7KPMyh8^AZkahRkc9J;Q`5XZuoO>6I>a%4G64FCVRCWVnKt4;)@*A4p`Jr{MPoFKQLL{uim0+2a`gcy0+{U_^6rAclB7hWF>eza-wnvI)EWA0WH}8X5bu5fz(X1m%L`5KX^VZs;_vSbI9_{PrrS+x8_HOVC8qRABWv)roB4<TnWj-=yJrzQDfd+a(K5L=W0p<P+{kDq-5IKVL*P*ad0yjn9*++qB12Zy1|g7}d0e^huK7Jh`2_axpN@h<SLikl^cwSSiQgDgttfphGgvMWjoH#pQ>UJdS%TyXDY<s$!vVSnB%|3PnQF5ncdQ3CoPCLYX$Y=2KQpg7lWxDO7*2Lkqm#!X@iUrHau$RpromGt8<gwEm5L-cO1^=LhJtswx3=gfRIP=>}f7((jrj5$ooVPKVE8xg0>kIH^MRIm!&+8a@$Z&D`pp1M=@bLnh)*?rKI+AWHXAh+r{>%Vdk?(jZ0}y30x=kYN2wl7Y_+$BQ#KhFKrgN^g|B3&N?TU2zRt2Gc9nF56iX`tXP#;p?<37oXmF;Xg;?wYX#qLxBpj(1!0`RZs_GLyrH~GP?<a=!uxG>X7m_;Q)X5W}Zf%giA|54AK|@l*Fp4R%PXlyddA4C5})Ufkv#3l9^<$L0Kpwpzy1_-E8DG&~7Kf`s@Yp@j>$Hna0x2jw4JP=3EmJ1eWSRZgrp<NaN8LSmk%X^12*m(Rm2gbB;aUGUe?GbOUu87hta?h>4UPjE7`%GCe4yLVT?d=Dvej1{g|+xHB(W*@RGlaTk*Mi=Vk4ENPD{ddGGE=E&xZlU~Rrf`%M&daf{zW@j!)44Tr~;DkV~XYBBI4g#u&FgxlD));M3QlZK;)c@ob)&#1KZ`b3qUAU5bYKGznEjcMz;q*g@BbwO^Eiz^|SDN?;K6UcV1Vo(q_fAVuvPQ?Q!pNtwWy$Qz(uG1ZaRN?cyRog&@OtV6*lekns(}w&jD+S2f*Z#Rh38paJpgkwcTqdFC4uuf#wzliA(IG-MvCWxoXUTCXakvs9VnvCcxmLvx0VY&KQ@V>G^*Wr)FYbnA`7G6Ov3)`2xv^$1YjtZ&*vwB>T(+g2nu=3fx0AXe4O=(WvHE_QfO6F8^MZP4SdG^a|Rwog}5KXAqvynkHD$>u_*6{CLbPu%>QEG<Ez$>;QFzC9B7=Zy&4MY`5K|f^+*fEh{|PHLsMdi&MHRoLIO`C#_1a~@SHqtBls8*q3UlCB~<pbXy-YwbE})0K$+YQ#_G8qq{^dPPO5Q*&JeSHA^aJS55BnQa8Fuu_LGy+I<gPr9$+-eNyi@m*<N87mF?8(JJ;ed*Gg){$eR2aB;+FK1Lg=XZp8pL^Jqvn-i;mqXGf|@?%N&Nk&}veOpclY#ijx^xd1RVgWsolj5!8lOIw=#PX_0vfUjK@@oDg_osi6`!S>+O%^AleLDz1#fQXP%ER<FjD2u!#RL;vKw_?adzb;rt{$x^AD;F40h`Hs(rrA34c9w=(N5Gtu(9Nd@2mV%^W~OE)l1@NGe^)b50|vy18em-_p!hzIINH?QMUxF>d<>D6w(T#0JUW^nt>a^_5c6snIUB;+8Hp$ZJz@M19UI8o#XxXM<*M4zo@%U|I-%74Ueh&d@NMaJMFvk#k6s7az!6)a)E7gXcjBmC_meBUqqT4M46~bw>1C2C#(w)|rp`jCP$eCoTlc|3Psf-_I&=R?m{VI&p@Zb^?x<4i-92Nkx_4n>QWyfTfe2%274E;DzD}Dc>3{Rz(!5#BN{@Q4AQ~nUuExw|GW5bwQ0lyv15r>j2>|o?#qsL=ov=NmqO)UUnhW~HMv9Q;s2xq3X*5|*1dkK2dasc!4teR4b+IHbs4Z0Xog(l^$q@Y`DM!amy24ul31~!l5lJanx1k-XX|zQY4hl=EO?6)0pz(NXw8>3|*Ej&J25p)h4yxQ<B0Cl@VRsetQ)DcPtEhO2Ntcv3eMzz@K8wnQ2dV6TjU1eo{O3Yj8IvqdnNKY<*O<~e`Ah^$4mVe*+>%-9dXK^=5DAyS`H$R0i_2h`HgK=2N=EjDJ%#_l0)AipZjhx<XHJLe4bTZUIlv`_Rm|A@qndM5c?ApCRhYr-xc|8rLdHc;L_#6ms*TI3Ilh7EW5AL66Fe#xJNsBEbtc+LC1Ch`HWYtca7}BEg<Y7g1J{2s2G0xh^SJ&qiXMh)>)n{hvz>(aYCLV=UeU-Z6`P$*7XH)IlhVDAV^1$Ij!&nbfi*7Wcg)`me=~$)P@Y&;vy0Tpb7=?iD`0kb%s*6Tdz2ILi$ydJv6TZ(-Pm`3eflPD)E8$uyQ;ThN-~Lq(LOpEf^5%XR3M6}4XF+H%HWTG=Lu1voF{kNqDNvbc4`SFPXRud`g(G&)PQ;Y%O{40z>AR`+xdLdyj6Ijm6Yt-Lo7>XOz4^X?cu2;dlW9ae*S}TRF_qE7{DAQE!b*^T-Q29A?wY`iBWq8ElPweOGYkd2iYMbK;C0+Xe5agTANBmMHkUGAUY<4y{{mJAmV}tvsM5HHQE8r>7Rt4ub7?wqr4kGYvTrH;e3<YMbn>PrWwhxMv~gVppqac%ce|p;;m=>k?h)$gp+^Vu|_P|{$E1C?OoZAw}a*Llb3;gIfm6PS}TT|Xom!c9T~@0zV?a{16Oxy%@poffg5_eKByhRn!5mp_1XMS(Cm;|?9fzx1zPWSVj}5~y{ZPAE*>H@_h9Fu3oqdWYZ&R4Cma;7ETLahsZ(d}s!=#}u_nbcvOT_=L=HY0{0WC+cVg-cQFGH(Jst1YvW}QlYZS`l2x0c7q}KevD|?(hRu)q7<T?X~<1MBH%0oAR>;A}md*Zti(v=5aVYD1T&uWq|QrpOUAnRU?m5lk_-`vT5xs^HlwOhwWBI`C<+_*1fwzn>%k4xGB@g8@?GZ_n7r^bz6)a<!55ypN#1qj4b(xY>H%xmEG47(h8S2PP{c}=R-Vgz}OUo5R*91oBtjvT16pViaeDQDLUHIi9Riz-|e=UcukI@#rTQRoux^~3iCnL<NA`bn?a>`$RpW1G@MMm50F-k7*PUQ9DjMaaUh7EMO-d(69?Mv{6Xj5b(N+LhqHbS~k7z~w=Yz2ykZcr}M_o23q6_-O{i6T!Kjb{-~{>>h4Y10LkkbE4=2e;RF*5rJ{7;*q2wO@@!7T#GC`zlqyRWPyIKtN1~%!4y)nIxkt%FjP|>TH$lQgLBW>!GuUIRRQZ1riv@T3&=js0D+8<cy!W3lj`&B!fmM$7&iHp452aev<T&lSd%eAbe$1I;6zQadEvDTvsB>o@?nQEeH@g(-OL{$Hm<Jzpwa9ZY#Co>uo%D!VJz3d!Gdg0-aSpTUE_!a;SWUpEDrEShM&h4zGk~H_#xf9T~$N{GT6t~j0ab%mNYC`&fZzToB66%w7w8IIso}62G#C^VY9I<zmDH~JL>-0n+7jr(I6IfW~+@lN##LK8#}HECeX$={)c0$3f0%UQG#cZg^$bw3oYl6WbSXD=FS!wqMs{vc=`DX<~6|^AMzp&=b-#lG=8i0rRg=MA-91+0UUO}yC<ukaSJ&1FGKP5C3kF3`HExEUQpQ)s3h5AnIhvo0BE*|f_yos@j(jEfX$yul*N3j?@NG*VT19@yA}UVglc8=obDz2HJ0Gr5_C#Gn*KyUy!6aW$x=!xvSr>)5FJVX^n<`bHS-&%jHykT!0gf*Sa@ER5n+WSN)S!((2)wW_t%H5c+U45ru_kuLMm$_e-6$PVTt7{o)gLovxG*d<j`EjTj{mP9qA{myeiynvmG{pQD|g2P-iY#cFMkN{YR#@rSl^J-!1KEEId8IyAOEoad(3!Y#T#7G<P-3^-Oes`oTZwV+z9s+3d11vOHrf78PeiTO4#nF986Yv2*upi)Zc=a)GgXAk5C9E;B>yZoZ&?l7u(XqpeqhgvK@mD8hV3zv6rfhiaY|s02Yv%`P+5Ny*lii|))i_?7_l6Bj)J|4_4H(vo-6$;)%3Z<`NG7bbJc`*(@pxTC5pJZnCZ_%2uJM72A6^N>jMu+gfTn>UD2nsE9Y*fbWheyfu<cH8HnD03DxZOEzX4U+_&fQV0nmb!6|%lczWY9k-vk$g(Sn}>Dy3239-x0iGgRI?FE=pO)HQzZ=Z^!OJS;jPMxS7@{c!PhOa%K9Z8R0jhr(gDi2=pHZ7igI#;H0Cpj{yB=*w#f~Clp4ZH)kG{#E@q(>5fPDYy+jhSRvCd8Tw%I+00IaC!vU%R7)ci@&b&Aclg;$apUylLE^ADDXmCiF$@Z7)D(bVWxWwF_Rma0x(Ey<k4G-$D`3?;Wcs*;z$PfOo9w-`^0pm&3ram4Q;HAyf<eiHc41L+FL-hB4AIo67=<3?2sSnBiJ>xn#*`bDPKE;X&c3!BDn3&i~72Qfto=Bxte6Cg>ZPl@1K?DQ@HYze_zYnU~8G&pOVzCL0OeJ%ZlolAYT`Dyygi<LE+hjMZhlfV<(73objbq?klh(C{lKfD&)rnA~Z^jj_2pwo-<k8Ylm~3p6Bxv_>8#UGD+yn1Ft1v-GE?FoM4<Jk`Dyq<z=0ZbLQHdlZM^w3n<B}<8L^V*(aV~gJwJm_NDp~~kq-P<d&6`)4dD-B7D*aW?jmzlD7($VwU_qj34u!}9RRW}gz)9&BV^a_k(wY<!@`SVy5Qg-CMTL*1?TXaJ`JhAxLGjVFHj#lz5r_q9lvMx(W#O#IX(ro>0WDOsI1D5qLWB#bauHS9U7Ux5Mbesyi3F9AM2Z@y3)M_I7CI74xSLQ6+9^O`0yM!f8NgweYMYc?$y$xXty@ha9^3;<!UhgNc(Bq@CJA(eI?Vyv3UY3x|K_G&iMqvdjD)0F8idp&iIivnL83uOrh*bAsm$w76;aSs4W5ps<R}aHi=`&AS53spgpxaH78+av3i8|qOoNBA`fN1b(IpZlwmVZ@-p0V_W}9pkG1<c9K3>er-tz9e<WzQyYo%^4YM&=$?D3r$Hoy8JdusMlUajgJu}-G&H<>dL=7{a}$7jwoQ8C*Udn(6nygY<hwpJ=cbt=Mmus@9;?k3j=SJ$)EBvb3I)@c%MqsciFArL51w;45+L`Txl6KP#a2w^z)ty@}n@Q&QssM^ic0ir>v1<hP+{aoG2>TESRG2WvpWr}?#HmdsR@1s83UEK@QyE0yF3^3F8=x%gng{rO}KUq`ZpL>RXZ{dKo7H+LBE4FrppGkS~{~xo(8kf*Ao&6+Bm6A_aemAdGnVbI13MemCVTOyoMVS@X{nfS0I0vJdEMu`voC6roe=CT+2SwV2V3xScmi8umR$TV%#>j1C@G-zahwjFwwvB$Km{NBgEA(ioT)r4NT)HYZ+sa&wtkP8FhMU+GN4*a@DH-?Onry_2BgYmqTrx3MhlrV0`!zKxNHaaF$Z1MC+Lc^JMh65POMsE<xYp7_0{L*%aU7LkLIb&vmLOr+I@Owz))I)?)soh1P%fi!mV3B((75nnt-mh})%66YN=YpOOm6D3RcLiZnAn-Pk|OJTUeGS4-k8tt=db!|cXj#F%wK%>XZz>xN*B{LJ!K~!W6JQN89^?XGi6JyQZy(9U8(HpfQcB<%@{v+QdQq7I#g|j|IF>1$rvK{N~Zm(yxyOkz1+;1DOMFm&f_m}>w~Y`eb)Bf_kYi9MaHfxKlK&AIq}N>I8ILAp18AJ?wHh3VT6B_@5%%(KejLP?9A=^Vg>`*v({(a?y$?*u0&k!m8sV=?y}~eDUnQ_KvXfEDMM%iVyzy9j;TyBrwIpQh+QXOFt?YNo(|FMyPBmoDz7eWUJYw%Ruf_VYcXfKa4E=AnV_V;%;)81`rh5j6rXLfUF~#tN9|?{mHU+`bC#OPFdk*ZXN!-#(l%RP^yPidOwG=`b(I}Z1>2O5hllp|J5$!}D>rdhB_}V##esC!)4CFIk)f||FCF<4)wTs1nPvoJtlW_m4nX04n0A?9y>_8e#+8aOU0Frishn*f<Vjp1k275S{69iKEXk;L>B?0M)Xzlxw?ypHH11MdTvWXD5TQvKK2t5K)F6}%WuYn<zIrwS-fAirD4(cNMj!}UA~+&pq`^#tOhbV(w=xQ3LPbS|lk2Y-RsOB2Zd9Mg%y`{@J1RmxlAkkIyp;Cds#KL}Reqv2ZZww`Hk_k?QFjn|fP;Wuz$h5Fj<`Tv1MW4l)q0wbh$4%mSr(dAawJW192N*5PnR<}_7F;xyF7c&his@vh0+X{OUoRy*G8v80pfg6I?utxix?vZNk;Yl2?7A^CguZmK9D0Sdor$wz5px$A_+jsKxru$5R#m-*lf*tuuw=i3ldJlPzGoMCqfgHMFNY~lzcP^1`-YnILJ^SKptpfMX3o&o%2z7K3&mcc~Z~PL{WlL!HC78t&rhbED7<tN!qJwRSl{zxe8vPLQ35dqWcO>lvD*(p+P8pD_}~20(^8zlA*++M6YZOZe_Mx%>kMlq<s$*9}m2@#?cxF>ZZ#`TvQtSL`dz=>VeYZI8O`dc<`iqpjBDX(THU|Do7LuiYS?w3J1bW8U}*9Noyu;lF=mSFGZM;#HbMi(35tx%*IButh)r|K$C40&qOjn$)Zsfj>ScR3kMH}gQQRNoI|N#yPEj95K5Pef?j^4CnM)!R&-XA0z#7u0FyA-I1pIKV}KAfCLZpN<di0j9102zhxF`R&COO32Sfoum5xTaI1Ua>$c9Gc5?w1ufC!V8Cg~Uil$xjnmYQO>0dxT4Pyiepl1&5>c|;`0K`7S;bRvt=ijCyN_$(T!pbmmY8UzLq49I{$1`rScN)q6@4=nBjsNmUkxkZ*@4u}OmS<Nkaq#-(g;_d;C1mSleDrMzWIgXvvzY!&g1@g3A|J)r8EtV9bVGQd-a`TD;F7|TZh`tTM;R6+TZ6SD>yR#BuRN&)HcAdcj2k))=NR>%OFL6Az6=MwUERk5x$r5UemOOjJ_6@`Xe(}IRpima>uzJwTk4<gRc}43~CBvPyH1{pubK$DIyJkC6d<Qb87n8f6;<jwck`a~|_yY+toMxYVNj6cbHKURT#14T7OSSy#4uF~i_tjQWtKVaE_Z~9_R#d4ez^-uliF2TID&r#PBLx<^Xg#2l*?@C>^(|`oaQN^9hC2E<oki}pGbE&G21c&@vf1jkA&zN~E81DRHW|3&!x?C>RrWi#NU|$4FZY?}tg{*$o^1bb3!?M5+G{4_zrhw6n-dZwbyKKH<RI#dCU=P$1IJ+(_WLE;y2Q;cs*>u4YgZ|CHCV$XN-@IjTZ$0@SyJ_B|Al69PQBs15gv5ys%U3~T{%X(bXB`lEe2OHRw8I!Eo!W6Bm~FN;8t7Wa{McgHWj}>6ZAt5;;Q(S{Y|dB6YP6npenao)sl>!_d@kC*2*1N*GO4wQiO=GC$M%PF9fvRt#w@iPh6O#VrGIx3i9GpqC)_vt+D6?+!Toz^+f(6m$H$CEbR>Pl0Y0U4uQM>HH>u#GDbmj`@Hr41=|O7Ykx;VMVzS;cGsLc6|HmR1Ds<oNr34*^fi*68-SCmaYmrH2vEY$RYB|FBDl~n09*w8!MS{knB_w-OgdCg8*ufuz83SSW|T`~&8{MOL<|ddh-xw(YuolcnGj=@n!4#|k`p0~niJS3g(a*WX4ee1LMo<OqB_q<X*RJ}_ELP2B2dYdu~c{oS932=7+kRauNCbIJ|iLS0n*`e%KF7vNjTs)5r$=UU;MAj=l-cJlUkNUWc6!&4h|pV(t#9dXuwhem1>|<<HeNDRa**PXst&RIWVit6(4QH#s=5XnR!`H_t*@W6^x2u^ldMxO)E$`sYJzEct^uy9o7cJpoWLk7S0Vo;OMYIE|<jS4{}t*WA`5*jO0VQwjrXrmL(*nuB`ww1S^9<;6P5r6xokIU3Q?tma%(fFCvU&wGeWCH0w1xjeaXhk7x&Y<@;ol{a!y!r+Cy=p7s<<;vf0AY<pQ^?z}+L>&3;SKiJDp95|$8v|8f8OdG=P<i493Fbpw~r6^e1rGL9|NoygJS!0p6;;=6thZf^G@=`nwnkNT{po_Q+h!J@V6p^AE@bx$3y1ar3j0?YI<WDXOCf<o2@~<2;E6wJ>oSltWG}~JneA#SkB)bbbj1nqThJq7q4Fe03?A)>5ha?pELHVf3Z0gP>q6DebDb0<dF!_pYnf#md3tq=@(q1n4sL*e8jQ2D&rUU+m3FgeG5%dX)*hv7+yrjMV!Tknl{eED|9)Joe7Lb+hGQZ^uNc7<Yt<AzXl#+tz2rq5L0N70$_H6zI83@__OrEuEzK+MDrKPwnbo#}VoEq*FW%uCYOd}>~W629bt=f%1&!@~-^V^W8*eP;_P;Jcn$XCi0_Xd;_3pfBwF9ZBP-pXJ3vQpMM0<m5wC?y2;d-ED@iZj{)Zl#mxUh>8!Sg|Rb0B=cU%5n)NpRWKs(CAIL7@6jZa}3*iX2vTmp$|isudVG!1Wja#?Kb9A^(aoUwruWkVhtNk%esb`*9dK3dBht`A3(N=X%v@DUAf-{tr^WVfM1BLj+hsyz{Ex%%h%NJstz4Corm?Tkh31QC|4;U8rC;rT6xt^PX?!V9m@f7NX_rsg`$cjDwe#auE~@wx&#~4K84Au@BIG#piTD2|5;?UFyVN*564!l05(eWDEjzYv0(`<Z?a_vTX(L&P`L^<)i-SM7yf&SAfVg#vS}g(;Z0jdh}q!j#S;RCKk&#VRF4!u#VRbYJ$m*&z<#0Rh%su*YBQKB%1=Ycwx>0Ne6}aFkMs_l-C;WN+EWs&XopV3pq#O;7*VeZ^D;6ma|^7aT48Ci&`;>X0h*3u<T6pz1A!E}CCd8U5X+(c6Y^6buHzvf^j+K9N7Fd*69I*P*^vJ#B)RcRDVUGhRw(Zm2So5zKtw#+#aEJ$7N*bfk9t9bZ)WT_a!u-9I$xGMKBAj#Aml6<%ns*}VS0CVL)iyVowvtIus=d>HI0VBWtO&{ur5R~Avp?-!M*WEbRWu`sM^d25uPEl!H(mU)>gVK2xlhYc{uapwfX&>qp}Z615ja8wDZveyoTux2Z3^Q3hO9G<d#RJ5CW9wprb|<;t9)EYHRR4E~fK?io$({QVBA?UlW&_VD}f~zxB$4*ON$C>3n&c2vjo36UEb)!$OR*Mw%&HVbh>jijhz`*7V}V2s1okRe{ycG#)E;Sj7S+wpIQ-W=9yr3!xdpLW;hs!}s>bKRkGX3vJ2l_yF8?Otfj+R;ys5wlL`dA#Bhn4U-2DWEBsO*^;ax)P&Hap9l#fVimzz%dR-Mu$zL8Vw)nWo9@$0?DZ^_mZlCxS1LxA)lefpF5O`rlBmFCgordZZQpE-d0%@J-hhddWqeBa0D!Wf{WZ-d{Z}nkj^ALOKX;;d6ddRamYa(rLAm^($A9geeimo%KTBf&w<x{K0ERF(82-SmpMI<H{COK`Gc8nBQ=9Uq);YgVx=wa7K`e$b4@DN%aIAtNOKeAQs-!3!#p*a<U(`LFM~@0Gg>N4oDE;&e%*|W~6jBuB(zFxYp~=M_U^^duE;a31=0_Qi%~+x@5WB_)GZ_FfF|9iueB4cBm*%Q;H^@eaONCL91r-gWWY3%s)_{V@*#b3McTJneBV6GUwuIPfo@~W3L4tP;f(?J1FjYu?mIM(Y9>=2Xj|1S&(b5c{twAcdF-VgUlTeUj4G}@fJ&ibN=o%B$ES|d&4k{we?x)!VX45_1!Z6>Wb$-*DANBOMw-)H)8^zm(N{?9?$LPDv3>33`tRkaC0SF1F(%W+xW3%{PkvA(#o7a?pCr?6)x{P|R`BfMy-GXxqaRB0)PZ;p;v{ll>{+L*;t6Ep6!osEEMkJxqb5xM|qAw^m59ujo-onQWwas&-XUU*qDU)*0LI;m1(uPN_gGBg{uY{0CrwkZAMQUx<lU)TqZvOup+8GzH&@)|<@7iwVJq@gQ*J9NQ_L7Pg1c?9>H?-)x1o$aXQsJuP{`f3SouMB_iNjzzZ+Ckq{RlRxkin}xtu0L`P@1crpEoguz&YTcy<7<c$G(I6k9lN~JJw>Pqg+{6I*U4Y?iWBJCR!`e!YYzv6HDZ=Q5ng}PM!!^7Ob)N+{e$|UKN`Jo;#H0>^PY_2;Vf+iA%c~YpuYhvv3Teiv;MwNCtjJkO9wuU+@Ff1!*93xbm4RN7lPUG-J0X%a3rCxh1=bH_h|G8k{B?JNba%!?AkXjol)Qw=-2Yk-qY^izC>?j^VinX8b<EkRd#=?yu}cxlTyH&KWmAp5aSLH5RI_AW-Sm9SR0TL#CW2n*m|FYoS__hf*#fI@YMb?WLO@Pt<dkwm<E*0c&J?b+4(~;rIV&1PVQ(7dp-C4ht~$rEbb6ga48HkPERWVxj{>D-;Ac6lYC7uWmE+1tj~4ImpAjH-mdRpL!^awo|MB&vKqNM+=h3E`WWSw>c>cM>~&$NY~hF7Q>0bj8vBKX>DE<gOc#vwCZae6VE~YSeAmskj*&&Izj!Dvw_%02FRm%1d~)K>I7;D3~*A80sQgCi47ow?Eik><v!@W7n3>gAwb>SJ><CEa6cHG);SzOI3ggBe0*=JGXEhmQa<k+*TB#3TqTV5P8%jJSlD?C$UQ(GQR`l*3IWMFL;;h`VZQ-3au0ncJ|D3w!G5uzTpr1urxT6^5Gv{-`J!M4NEZ9by2?whu**v7TdWJm)RLKtWCxozpya`I9qy5_bH$GJ$=i|77ZJmAc~Kf%*C28A-(SM!1KVx@#K0{+xI*a6C2L(F@H)Rd$083X|8vQN3cBp{=J|`AHG)3axUh_CVZ!GQEGfi_?DQkx^#KLSde-?c(14UjkT2`9je3E-=n(ct!4QQqkPf6E%eY$6CC&V~&`bDSU5!D_<h)fQRqlN|RKjNxAMD?@{=R+3nc1Y+*x;^LgL<M~_|4f~2SlrvJfhL<O<KcSTi?8e*ht<AEQmuS7>ltD`<6Kc?9EWk9Ep?08Y9BT3m!t+-z_dOGs1j>*O$9`Be)9a4p9MUz)8AWbpR?@)~1vu;ph4<?cykI+}H!zlz#pZpulxvfhKtD9>oR;i8&S7L8deSK{DH=sNJdcu>Y!q?0~s?SZtQpkao)wmPwkjmO#NebeZI2+Z>TY%G%r88u$|P|Fl5-XvX1u9Dij9ZxK{s#6xNyD#E8n=ip0`;vI8t+Q79hMR|n2@&o)Oz{l@BFFKZnK-V$F0dzoNQnw_hGFg`3lD;Sg!J{cE3kg(|?o_ryoPlm7mgCX$m&gjC3jWWG@_+csvjY=ZQGFHnp_DT7X{>w5N(1PT$PUfQb&NN&Ry)olIoY|1Q#umo<bc4+wqnq<FPv%>Tk=|h7_-@BTiY;c0t4cf&*S8Av!DrkT&4RoV?^2IVq({>`d=J^L-hzW)c^rD4RE4<fVw&v2r`u4q^jyG)6-605wjG<ozU{0uU%SN$^o~W`kEuHjsfPYu``pLqo*`!LM2?k6OU=@9cWy&N=s*KHQhy=q!u$8-hQ}If@j^dDoey@q*wGHjlMjr75xh8kDguvy#@k2t||<iZKPCS+~gColl8t(p?`smYAx!D6S6C{gm;x3&sOMMO_;Iasn{U>ncW62wX%yQIQ9kCPq|dfY!J`U*GF%(tBMGtrxZXGvk;S^FS)|^G7b=b3dGjK(tx@<JP${EL<<n7so`NabaCIj5+T$Jb4(HIE&EH-Okv{C6f`a2NV_^YHl);aou_KpzpeL=B05NV;rUnnkbMQzandooNnEKL#$Sgg%sjM+_U&V62T~$GM*Y^`K&<DnbyZwo&saZx?hxy{szNoJ^!C-WbREd*cnd(yY5-VFKv6v(tYiEO(tC_QaZ;=3Fmj0c+9o)1)hA!{izRgzGv~>_&4!Yq%Y|Z7o_#(X=q`F{0orY~l=$TzoCMEAnV1T8+#FA;aj;!ZqGgtfWiR{652@?NUJrv1=S|E@5e)a_cV4W{1IcQb)~TK$QS@f8wo@5HsV>@uK&k%(|6_2)gtLN-wNpXK3#5f^gIg+AcyCGHyq+~2$Ic^{+#ScAvvl@CTu5i;e|S`l3uL1n2BE0E@`<UWs)isyDJ?tEmyA}6tXaEqsE)v_e*RPnGn})WVhD8-j~`j*GL`W5igNoZ>xvrb;~)$Lrt^Tq15P|>C=|k0CiuRHGI(5A*Bp&Rkmu{z=%n-bCJT)Z)*XVVXA74e_n^X3BMs3p1jen7Ze}dA%`k>pyV8ZHuvWqFZQGOwJb*s^W>B-xOoe_>`2-vuLAjwVn=yp`U#Vu;%>%(KFuV7b`bK3|u?BzhQgB3SF`#NgJgJTedX6nEq%~}nDDOQgomb{5Wz%-=CeTaG|8~}KIKV36nNhu~uf|!{PjVz4rAR#%TH((O${d8Lj7)$S$I6D5Y4U{{N&KC$eKIOLh=%2&129AkkY!y8EDB~T%wmIqfJYgbnfSOU&8Z|YD$1^2d<!qLr{Pxi0nBz(lw^_I2o&rWe+&rV1qh@O(ZToPAocR8pSr0^xwpM7AYq}&MH~Cxn6DW;Wo%@SLU^HD$Cye6`xn2}>t@JffqlB=MzZ$amz5I>`rG)L5E}|u9@lXn`6f9cUym~fb9m+rOsaq)2@iYUUIUt!TDTY{Pu*{i>VvZeEbxXelSYtB{SVG;JMYQc_st77{c~57B~8DzEjlSiGt88gY}X5^GBrW&r*7UbTvkU4`<^W4;YYrSS&RO(4h~NYPDw{WChrRxuj}q?*umy2OiFdJ;q-m~5HS!cRQ&t`1(INf3<7ul*HokPBR6MDxS0%T-Sz4Z*g*w17FDF}N@Lo-$Q7?yadSRc;YcncJ50wX#0F3LN^PD+IX>l4faMgpWqQLjiJ1pACc*VGnt%X8LRtYXT%b!>zNQg+Cs4^2qR(szImfba2y{{*UVh=!e7&0DO5SioZD2GrF63zqQWvVohsOIDaG{VU=6G6-%9+m*eTq`26%QG8;I{NB!hv^6+XZFy{taOFvQRhz;`MN_9w_#8+*^!6luHEw<Q^pA^@@fGChOY!c4S8m0>k5WS4(EjeIAoDc?rUzutc&xcQ5pghh{a2?5tHxP3Km_rt&RpOkY#~U6mfQCSn;02aV(;Wpaq03)os;Vd7$=<$$mcd#Y6FvOZO*s7L!CKYLrfXp#bZ`X|;~tk?)pJNCjSeTlq(FzQQmgAt6=X0Nx&MRp2bf0y{&r`c&6iYul57i!@oKq2751F7QK*d$D>CBAn4YMEaaO}d&$Vk8+H%C`O#9<&+bhpL^NvPYE&Q~NvAAAmqu?t}=qY@&!GL8vIeJt$8Q<aGB4lLCQ!wEBs#W}L%-;!D6D`Igk9fWm9VRpD5YSw_|t$l9vRpv5{*ah$2@+W-_r=Ba`zR|0BGnhP=Tx?0g*{Oo4-+o)E5HXrVk>$zeZ&dsdQk!<V~+4GgB-^#*vkI2mrfo#dHW&ZqFLpj!-#@eN829*+sofD=ZwU_(!h3c9M1YII*QTo_X|4~=3`aWruz5s7km7zSTa%8kLhde*EKp+H~4S~fG6To*ls#FNx0Mpes_>K%)04HSb#E+~AmhI=N(M=|7#pdSELi|WcExzH1j%Vgfvi6)whQ*oD<nf8$mN+Ycp?)P^hzsX}wmI@gU6-tJEzsY=lN9(O&su-*MZmLLJ&v7PS+y0rT5DM5u5rRs!d?UQR5<ObBLFvjz;3%7fYB9`(;2(ituhMg1Z@(19Ro7|=6O6z<lVK&AxALsdEMMI4P1bZ_^!E-OSTB-mrMt<gQ3iZE__$C;Y|)XV$oVY<NoKs#u;czVy=}-u3v#yUmt2<R{t`Evg?D9{5lj?SDSwg<ksrY9XL5cO3PE*WYre-Ne~B+Ip`jQM(9DOef;yN05Xpq?6<TGROKoH6uZ#6lcohKmy)Y!PWl7MSmS|R+}GACBugD5N6GoJBiThTtX3^IGe1|HsCOPeMbc4$YN3*AY)W4gSv;6>{#x-&zGb;!RPWFivf*zl`CmY6Ibf{<ekC(r0r80yy`(=A|G}ElR5IuqXr0qZ{yqW~k3&o!_-0OjscQf@Ue3=Jwfkt3n&STQ^P|$pyZvJo3S@Yv{fmVzeOzTEJ0m29GXa?i@v|&ABBT5S_gKJWEUSaGvZtHB!k$oB7|`KET>8-?8nN;7fe1zbN(B;hQl~Oq$nx%#QHPh4{`b@t2xl?Ohf>iG^)`Z_J^CIA-2jZcnj1^4^UbyOhw@+aiFieZB&CaB@jH&4DGfK9%dB*5kRt|sfPWc-9N$MHSt~|>5Vb*t=|B|@8ssml=73n&d2;t3*C5}M>yRcRW~}Yj9$cm@Zfi^Q_gnCa2%g#i7d5pzNOQN}EbQQK#r&0b62c6+q;uMaqgu~@Dp_Vz&7@Oays*V=JJ0^T(Xtez5I>~_p2atPX4fdaQYDPMp}^wtsQo_^BiKt76sul}k7;n<o~Uq9hd>iZ-3Af_Sc(huJTQTJNZ>0^wvbg|GbcbKJ{s-3pRSnyc40sdkLwMNmT7s{fKs-JMX+{~LAOzYv{|(=*&0LKDteCYr)7_FJ`bBtQU@-w7E6~9Ef`r8OFF~Gqz{jA`T_z?o}Sh!ia7+T?7*O163J5dF2hX0CO<XjM6fyFA#jcZ$@7-eQV=;oCDk5tMvVn$D|R!l43Xe)BScY_3?YZP*s*LlMRp*(FXw`ER1>t!#*=X)q<2Bn@$-}##LRew^H5V+*E!IP6{c#Phmdg9N#m~GUEwGIncnZ}vLn2E9J@LsLaTzj7GKveKsS0(`NsG$MRIP0$5HtgP3cUCVPRN`=d}`?U>(L%+=KNo*n&QnewT^bB4`vPCKUmZ2E1+_G@UT@j2HC<fnz7bs!Uleg&r3P34QRbJ|!#y4%B>5g!s-c)Xi#1UOY+r94qo5J~G882Q6~}0Qd*&eLCTaB!m!Yr%#IN0G8<I;8a*-kvPceiz^tU$3%R4mT6}m?f#K^Ed8!4-Xx-S?e1=>B$A$Sg|iI>i~1xq?}0@rBPzH!q@WRQ_bZBL#_>xgLSIR2KeI@ldI+h`JJ)(2q%VwIy)a~0i{EdsF`g)#x6w_euP7TqQv>1qYB5k$yj*zT#UN#j<l`3@&MgiLX~#Ole}$(h^a5o9vw9VCFUYY6d~$-^n%hlidIhx3=R%W+Bl6BfG=iV!mV1Gl8H)91ZL>{{C(pY_Wh1P8$o0fyqPK3;q;CK%w3kMQMs~489fC-92B>MxWJN>p21>6&WH}G{uD|#XWo&sJ(MOS}EWR)6yl&>DC*d8{h~l{tm)^xgbkAG*5Od`*fWc3C>B*TgL6B(?fIvnrJqo^(a2h5KtDMgZKE>pf!dSehMRCzu`o*MEy_F7rYS&l1ShFn=E>T*%)A{y|OA{}xYeSGSVGU6sJkbC!GROICyp_QLkHZKRcw)4XJ@2HAXI=&&4NYtO*?{SUmO8j)qsfSL<H)&qfmFWPPD`Z7sD@j;B1hUN(2y#XKm@rCX2B4xnju`D*=TY}vtpwXE}-p5)k;RB&$)WWV)sD85qc#cH5Eb(=SCP4DqV|0N}~wSO+enIr-C$$#0+V6JqNjS(!z<&oFQNB@%VZ(Vnak`kLO3)g0cIxBi-GDyni~|!_p9@H^WEUrstk86CN=<{QvAAf@5L2CFR=JndEN<93cL(&i_{1jOr>5)}c_d=##|{5kOOI_MSqf<xi#}s7OV`Yb?Sv`0xf69Q(+#Z;26Uf!fLlxmBaec8lwcDevI4Uh_Zyb`Thz=Z_yuIj6!gb8v_eKXS_=wShi=y!Id&(Hw#v>d(0WZh68t!Hj>;?9ghmT2tE~r!}gA;7H```+j*8Kpz;T%ygWd6kzqG?*c^rL@Oa1g$9%|%&4m-UsW9Ga5r0vVPN>|vzrLC@rFayi8geny{5u_3iqi?;q8h$)IsL==}@9(R2zjg=XdQYzvF;hCqeWJWHm~`6>a;O`PLtEf-chS9dAIYGM)R<j8HS4i#V1_U8b0QKxTnI&ABd_Q(tMv(a$~uW8QkRIZLkTZxLZHy{Om&sE&slL1xs{vQnT(;CNohfw95;ifMuNr3N|)SPVa<i(a)id?Y9gBZ`ds+_A7ik!~h)8{fWt`c_F7Q{Z74mB~8drdxN9WDG!i&*EGo=ZczUl#LSJT!#AMUP*<8I$2lJ%an)<tDGV?UVKI2A{M4BG0MQ`nD`-F?q#p32zvIHpP$tI0fSguMU7@ti7AMe3|>g70-({!mAhrIfqX`(2iZe%<qRnHUDn~3#zC=ZHCRz^Rb(%0Y0b2PO4P*TEeMAO`<0&8zXZTUG@4LURYmn6rgS#v#kFo2qBMj0&U!D~Dj9%D#H<9w1T|oWTZ~=TLZ{OjOh9x~`@_;<^rJY}Ezti;OKo9*G3coMB}J8;kAqKPT9?#W9&0%EE?F~9)8k6|yoib}<QCv#vGEayUTK_CpHboK5z)M=lh}&=;MZ|~(X&wyacmb+1Ra$?`I;Tll2miggI27H>S0R+p!G&;-U6n%bVzODxfh_es-fLcJYiHSS62+AElxOG26|!vhls6NWx;_=^YiMtN*KXiL<SJK`N)jD{}T1k4c%WN0|eM9>XbF5A*!2l55@9z`*Yg%Y$IhYq)k5(s<Bt7l`TjX0i(MiN+kTLtCKI>Q~N}xy2b?c7IsSg#k2%_SiMulX|I|A8J&wPuWLnoj!1zWzk3Oag0y05M)YMLQz+?m9`<xSn))*!O$|Mf=WTOC&WBy<I6|oG$%#dr_5tjN@Fl3N((@bPFY=vE30~5}7E4l?8&tGC;gv%BK!h%xsX%-%NDwxctVX6c#W{I#pY)tOx9q9qOFIo=n2ls&X>=R*gKtc;1i08M8{%Z*6eO+8z0v4VVi0^+fHW17p+y<heeY83iH%V@3pI-3Fay9wgOouy|KN5rRczPRwWWR>NN2SAXwq8tqe`{iBIAKOb-}vfl0whdsB@!k2s)QCBltfKC=>EGJ1S>*y=Zh8R6lbaCQ01sCh9wtWAPKDCJX#ccr{FilZu=O@#W&q_{{38GN;<o^e5%lP%g)b(Tfi|QW!Q1rpMjX0N)EsN@!~-QFQcCKe{;UC;NhkP$yuKmZ+2TyIhv$HW{xs;B5ie6b@KF)@Ax!%_{o2Y|!j%dxZdQ=kg`Y2XXiU7Y{Q(Rcxff^aH+arj^s}1jwyQ$Kea-TgxAIe28%2&ID`PuYwtB+_K_m^;tET;3jrxqLAzX&TCB-Zr-lbT0Ao@hP};{jS0rTZJwYbt08l*ut0bu<N(n49D`<PedLC_EL_m+)FyfLr1bX;xSmXp<UGgE3SM><OEDSbC&)BxZ&2KbO#O`P4b3!#1LDBku2X(KHX&Ei=@C-Gbdj)BMBWB(SVI$u)By1g|4((vr??BuK5|xO`ti9Adi*L8P2c#$1;G^dQ!7dnthk1@Y$@faxecvCRcBu)uRZZ12_F6q{7&L&;7P=`hCwIR>eh#3cRe8b?9;zF8zwFA<#2Hd2)j_@NbC^RS5u5T)~DPDQR27b3Fn6EV8S;hzA#q`ghp}}6_}?uGw%&YOL!K$lq2<5j|<k{>T8b}1`S|zYUZb{Tnzz*%ZDwaa-GEA;`M&)bYq##1~comj@vA`VDhR%rqYr2^)D_Gd^|uti-8QH?MI(jCFPCFOs}Z@i+YnZJ(P=1@5RI-<`-fSQa-di!2&Z71&`R?%tbg(;}0vClGC|=%&-ZYRlk{R34EHXLg)!4_Re*JUw@kiJ?VtEr`V~#n<qy^j2Ou4$irx%rif>IIJ~9*(Xkksn4k~NY_((M6ngsD)OF@tJn>2A9SbWqQkkg~DRrPiH0>?$LZvMb`(6O)g8Xy?OB%DMq|&j_7W=`#l#9PmJYB=TQZ7vX_;nkN4=}V2Ux8}XhlF49z6QXa=NCv=RQ*y&5AQ9;PeB4W9rrYjGDPjiLLNHJ(<U_%E(DN5hLz+dQk3Dn<Dm@I#xXM|_<}VS8yON34_%94r+!NRp!Bqs<SRv{`?KI$Q(KC!v)|v%=V57jqV}Y-XE9iG=#_2-V)K+owI2-l@>RL`twnp!RM%igZN}{>>n`b$C0!KWENAOy*Qo(i0y0#)AI}zqobvMMiXRR>fr4_v<9#nFy8z?2*XtlDB1}shLron9Y}Ov9NNlbY{AYCy7yX<A<JVxTCmahu`kFd6*73Y7jn}wIJYyb|Qml@Pa#;F6voodLh#Se#H9CAbVb_~wks;FwPisnC0zpv<>#L;GR{zyE%-G;lzg>4d$ui}L2tAQVz0F0VAec`h?Dai6=y@q%bYX}6EqL@Hnwm^VoQ|5|Mo3G%aTzNMcEcAQ6wc>YlH63!{kOoFru)|(i!R>_X}<+Yv|`|Cf(5|v8&69Oa>kP+92lpkHCm))!3KdtSD05<%Bpn|vEW+h@#rOww7M|lTj)$)saQn^iQx|pzCiroRB<PX>$|;)<2ma+CYw5lM>*l59jyNY5UT?9h|pKHGvT;^&U{m1;pq7Ys8}`QP0`RpioKqM7?kF4cePed465Z-y_#y<A1DH-dAq9YgUK`dP{@-!w#w~!kR|t+!5>7@mmx{tO8v%40SgJf0GZ%k@yvG|`&gMwq}`M!L-46Rk&5qm2BeVp6}XlZ)xX&|y=WY&L_@z`VcK4^af~>&qoM!IhAKvMZ^_j&0euE~WtM~jn)I4W98E9|e#TVn;lz|-S8f`gW^RB>qkE>4%rQ;C2ScSUESpz6t+l{0YUxAgN2p*>mD?qyjmqvDfO5!Ojv=1&27de=iljy=UGe5*LHa@SX;J5LHk1}g9Ff<i{-p1<SOgOFBLx(T0u#Ya%9bsM0#~WE1|2#CtmA?X1FpsAwuSDo6lX6srJRHZnZQKz6D?^r<PQ7Lkmt)0W}K{J^r%M4VFJb+E-0}FaXhL_t0HnuQmws!pai#nOt3naQdkY=_xyL%--B~Md9N`5Pk>Gkgq+_2S197|23#V=uU5dyiN77cA?^e8o4~C#tB+QK1Ulb48QmHIZXA47+)RFVg9pA-QaCcnHz5F+<v<-c8EY~A8&Q(v4u-bA0L*4V@{U|p*Wg<L8IhT?*0*7CfrpZ5k?HRcg4HCNNg?rI|BdCd#5Czais(zpTZI%7g;?N_AQ7#tEnby=)a!=`B*k)R5sd<j7i}$$;R*a9T`oqXMC9;0is)J4%GVlF^eZXU2_&j|V~R037CfMP_!y$$EbMr3Yk@!nZMM;@lVR^v7~)5H)6ry!RWM~;^cWLcQLO!mGzd8weaU;rpEUa{d{dZ^L6=W^MQXthNLok_G|EIzv;v~!0tBN5AU>$racHJQ6ML=xiiW6QMx%#gs3<bV^(?nh*>YE`qaoKsRZhwZ4K`bRJJ)M!AFh{;j-CZdn?u(pp}ox_aZ{kxrq(5(k^==hbP(*5v~-QypfcIEHIyjdlqflc66Y>Kb%SVv_1sG9zSzW_wMtIsG~JiWB8Z@Z9j4uq-gykT_1n+%#<y59ixo?rj@$IbPy7%aXFn;{(#x*WmK@EV&F>!CKtg|XAkr7(2rw~*3m2J}jN!fbWO4fH4GmS`CwG;+CYtdMG%DLO9~F47axFrVv<jwcKmK&79K#wC;r2YFp$w?NI_+ACO60fA9QG^+FlyAiUjt8Wi$i}7qYYG-@o0J77<@Q%B9NYDkW@Dd&Y<ZS;jk_^Obq%+VAF?Ch-M-W;c-P+buUI<k6CW6kObiE4p$pqJ=u5lERhydTAE3qawIBbpr+QBRCW=cLMRi79_A6zQ~$5rfW53TRyx0buLz7QzNUeAh2h}57j{Kv*f;F^11Pq*QnBvma|hJ;XgGtJp(BXITRF&K+LE6_lwUACjCFc&5r$#9?f<l&v%pgQ?s8hG1#pxM73fNmz{*>J{iyT<ilNpH8Tz)7k{vj9KZR=<2Fv`~{*I)wz~A4Qb}krp@^`AV9TP@ER~ioVTL(hC)U{L?DrD&K&0S6k0UWX|As)_2q|hM9FCQZ$n92K>#ouS)6XCA0cL)ZiW8jCt?U-ji1n4v6kc}Pf;iU$J2esGTX$qFC$j(;=;^Q8i=vn=}e7gwX$Z}3I^Nk8a5Rrk&u_#USfj}Dm_^X7Vh@ylbm$}Nu^)#V_fGl6(E)ODgJXx|b(J2N_UaYqWLEiT!F5*ZmIqi<D?lX{HLnACqbeG@A5enyl?1!dkqnsfX#KC1!01QGN(`04kQ;Nj@E}0Z60oEPB6|`nu*e_$8Cl&{Z*C2r*f%|lKrq^$E3x<uq|2two*q3&8Wo`5>x_{vrk`RB4a4@HXvtgZ*@&hD2q`A2|2_nd9&AAE*XpukVWl?U}*g>`-?Z4BY1b8D|Exjk7v=X8O%;+c!s^C5F?+Qb`sE~K*@(8H7gs<w9V(jPangiPeEPjXEbCo4OR?Dn3Njjr(OBt$|c#^<8Svf1i0h8*={dSqk2`bc~i~U1ox3QILa%~`Yhz{IzEHo3bIl%yiFP}b0i5jO+XX(F;C@rK75l@tBBQziMXccG(+9;ui*DE4q1Ey0jkN|^COw@J|0Ow^+3fso)G17D@jJ7o*z*>yHwRp@$#nWz3V7tyxCW#KAwpOI4+zsCAO*%SdqsH{#910tfc>Qz(GH{hcCE)Wp>-q`HYdtu(eyo#pu`YR0AumrgJ2bS0&OLOwQ}dT95{fhd4wkrIWY>9WLFw7pjuA%4g%GTp9Br0bG(<#QhyND5Z(@=4&OSpF%Z^S~a`;EVwgAgd*aYAN_v5hco<!?YHw>fiuaOY{j^jDJ=1Df#X6XaRr&UPIYev>|3}U!Mo6n;!Oi(A_OI#&5s1Li%g-@0Xde&)IUGa=`qK9Mjav{M3oQZ+@-d;<hO5%j%C$L*`8J?i>li-_Qf+q|)D*cB;y|Hq95yjQ}+bA-K9(l(;al%M2go`v&c?LstO#(a(`oMK9OOj}LStG=Zf3sM+cS=zPzej@I3OWUrLqjvq+RO9$&_;)__YfG{_)}t}b^VBY0yae#EP1?HUP5KPV9!a7Ko1aA0STbVATn{UO9zG%Mb#T#P|7|?+cgcn(~H3q|Dr3khJDEnJLP7isbi&hbXtp9WM$A0XC9%Nrci(j53ch4f-2BoQ!`*RO>9C9>THI?Wnd#v*Le>mfz`;MJS!{%`fR+CaU6~~d@|E9qgtggDLyM!L^p~VpT*?81Q&qTY4C3KSd4Bk;_wb7MC7}Eh42`PNOB0hG_2UkK`rX;HKmTQRc(^NArY))?1*Rc0gHgVoXojD4B0>0y8b|j$vq}QU^|X~wmsXdP?ow&6FolEMIG|_W-e+p8100?qDy<CwUll-9dzc2%>W81Mu5pgBDEm*BQyL+gHbli@wL_=dZKYNr=Ym%3$#lGHg#VNyCI<#9K9y!QeE_?51umW3bt!i<{a{)PBvM8%4=I6z0jZRI(wq%4YZV`h3~jGc64Ur*foD@jE<#xMVjtoh`1E&FRw$8o~}dW0j~%4ola!2n1OC+gvG54W$xP5wRv4{u($;d8XVk-*tGUmKltoD_pij0L=C&#--SC8f;BRn++{XfCkybf&r1I=rSs*YJhW?%JRt?^JuqLB9*z#Z*a=X3Noomz<}~P8vA=W5A~~>%PH?u~uMt%Sm`lJvlSOQHdhX;&$397fsYO`8=w`PnKt{l2^4oAVG@+l1%P9hXb3$TX(%UwQ-_11o>^w{i!~`LsSePXQY(pJfVV%k`NLp%#;&w%hpVr&`j4b6|veYI{TNU^)Ruzvdj=8U6eg(T<U~Wr*@~+XUycD%w4T<a?`mwi&-^1B2GVqSA0O5>WofZMI8(Kp>G^Q<Etw3vKIc?Z&JU`8DWUnvMqyiPme$tTS;lY5msb)ZB;dVbHst>@_czUw1^s5i&N9Utn{fVt;{{hsf9LQNNd+%S7*B@bt(qXR^PuU6Qkp(}~VRw(ro_V;D{okrti{+||G-285fhAG^&9XII$zG?*g5WVSMe(`~i3+4aC;rGf$^hNK(f)$hARbI4r8+`p4w6aMviypIMuqiX9|l2PKw<~uuaTpHh*|j0RlQ79SON$6MoA*rEA6h$GJU6HIkR&uc53v~{4}4`?=pF&k>JQ-#kmNvC6A%Pp12<#<A1-~Rq98E_cU1r%0&RG?UmGOOr@-fr2vr(DuG^KE)?bB#L2H&&{96?8jiLh6!MVgx~!;zVF&pYT5|s!P1@z^jc1Y=TN>YdJZdvsJtdS-j5Lvg|Ih$&OjeLz)Bu55q~sSi7$c`vp}}zWI?17_k2MPKl?#h6bSz0LFp!mw8E2s=a5p_Brn4bolgu#iqo{^(U*nVQCnB4b<0cw$tT6N3SXeNT8m9U-N5^>hBXLnC+>p2TDj9j42?GEHB<6!L!0o34PQRZX7Togtvygwt%Hk(-CC}*@^gb43uMFt?A-K!g+M+USH9NTYoO1+eWdv_35_Y?-G1>qIve{tc&7fe}6D{qjJidSVK=BHgk*luL3PL@VRhPiSDtm$+-g!DAI7oUSQjV}zOPVHI;b`!VNQo%|*XJ*#1CRafxYw&5@GU~??P-pi9M}X(QIV<>qJTn)($fP?5za}-#A+l72M}%l$@@&~1Yn)?Cd0}oYa_dpt*AoiW7m0^&+Io?Hi7nzPw?w3zoUGu5^t00`E6R1arPVNNlY{lYS?O>H_GKLmRdCe(%?|o5`9Bi+HWnZjC0~egBQ?s4{VJN6IyMo90{0NYCZ@sC$}}I3htsJCJ&P{Aj}5?@Kzj|r=u+F7A!XX{UCP{l29vFJ{Ze$8_U3!`f6quvU1%(?BPiH0-<Pr-hdRpCNUF6t}Og||3`Te++g;7v?A+y^pr4tMG~{hu327sgo5{)X_8;|vET@7itC)KsE=F#>`qQXm@o&bM*B2SoPa(&(fK*XU(+12nqw{NJoK$81mrx}aUibAke7PMGN;wj<&0l0=j`)qG_fH&Ap?xw&=8S$vb}*>iXpUt+51(`$5w(<&K3`G3U{6izgy;}w`AC=Q0VxP#1o^WCWHl=JX`(sPOJ3JBH<e4Tnl}6N%$Ljpf-iKJS0Ku-8z=l{C=PuJV)9@foI6MxIPl*A8@;e;R2lwW$x<I#nH!q4}>=EppVW1(QtVknP@QV1P~@Cb7nr5)(n1U_KkyacrCyXdPs+ivQhoxQ}HE~_l%g8Q8aCDC*~u%cuZ@24&H=yz~?JOlgMSus9DKflANgcXIDsr-WJ!S_*bG`1!f${K6~j9=zE_yiD+>3!b%w{KZWBU!YhHjxXLF^vzVshZX$X}z8>ze%YSq}zdVN=t5-$<dMfaDG4|CGDEGns>NRjkSeL9;|AbiHV{P`@4GwzfEYT=qBG1RDeC_r2ZKPjU3qWjOwxl}&snJDZ!-YI=Y1n;1C1k1sq}&;y%%e-)nE{IfS&Bb2V4b0{kgmFp5@qV<D!MwIc16H-lMyjffl6F_!vbpH{3k#lYesDV3;+yZ0wEGrI0Ar>o3Eh0@!hdaOrU=h@iBF#ff~=xe7Y{_d|`e0@A1m+O*<ohQ<4;Xh7SQkfIwk@0(b&v0;{T?i4cdXMy04rfGXOkt%43=)1I&=Y#uF%<yBYJwmce)L;&d2){R!xYKhPQ9lmUo>*(K`=OT~(4c#Mj>nU4%EhOcIX9GVcdwO)xYxF7QhvUPjBmpXxZ89*nOti77od*n2<Rlj@jZpGW7@F`!>HeF&=X-I|$Irp}pwCwuW;fI>_Pa-B*66f3BW>|HaDNZJch8|gv<?SH+H5vavb=ZB(fFc+9lQx2`aOwH+-Y+>^_M^2!7d}El*p9nq=O3wYzdAzXM7F@)<Mam_=SlBGHm!6CA7knN;AO{TSZh7)uBb$%?1pMY67TXkeE;>d@xjl3r+?D0|XKb6PXLl1cij701hWK<Ala3DX<}B0x9qNCk{?1-&de)=nrRn5{ZPu5APwJGgfA0(n<81MLWTX_yRjLi>g{}C2^s!fV82D1}~09;=-0HlgUt60K<dPsTQ??;AO{d9g>6j0#i6}fj}<2RgKz#4H`0-bxa^_Gv?)}Q8+|az2F{;BFQJR!#We2&-NdEO=c_&Bm3_#O4{!=wlqG7VtRw@^NPQplU}ffy6Mf}gQ}??8Baw=DbtH)b$vxF5fw;LL=lB{Y1Gyjie28!Qdgy*GBS;#QB*A9601wCMQcS_E-*uKDx>};q9XSo7OLHi>dEiVqIv>F=E4APx6~U0MGB73$>x)!4gSNYJ{W(~hKIAyK5cSYd@Sz_G|9)6CF2YNieJO^=Zt-_#Ru{SwecD>y?+w~|Fl)p$EmW2_$FU_(ODMTwN34;@Xz#FF@h?!!D3BBU?2pXb#s9!)|*`gssdwpFfN!?F))+_+jySG$1vxfe>9TO2-rw1&E)f+^Eq_}`@5&N_|%jzZdXuu-2g%N?=f`HIsF;sd%yQ~{{CvsSal=A(QZgal-(`ggR|jtGp@BhrVizypjhXTkr9FZ&W?`?@x(a6w%ooyntE@*Xv8B`HX$C$!}fdO<e}V8Af|Aa&7-%-v`yQD!C^xtNcF@YJ@2uUd+c6={VBsT8xDJHYho?64hD&i2D&P&HU4Z+v1_AAo{fb>20}^G8ZM+urxc)n07h-e6HRE0#?W{o)@U>u*Bp4}aDcfW(Hh}ccsRoZ@2WDp9nuJaAS^TxNV))NNLytj3W;^Ry`0JqTrO1tbLwBV3BJWBw$i!UsUXk2;jE7K#-kRKGFu~Cab0(|BHpPaO?B%Heyi9D-pqRt7^~yq#hGC9<}X`25XG3YFi~B$hIlwt;zS|%vw1^~p10=pZe1T99I!1TRij!C5faC-H&c%M-3%v$&;lEEV}t9o%i(Yjy0Wg+K9duRT_an!s}*V3R0k9)$%aF#RSB>ch(kn`6xc9pu!Aw0U_n6FN@AHSP%4L_Si~B#gRn|HI^JETqKnce#pbkBoWX!0gC|4gLbYIufyEx0W;qjcCZ{k~3ru?<J~j#5?vtDoqg*pH=6Is2M<T;~q8K;D7|In`)obsXmW3^j)*>|Z!%ZXYwAS@(5ErScbm6K}IJ1_G#Z4}%pS8G6(^QS6SE9RH<y0!v%#J7u@g{Ok`c%o%yq{1<I#or*X2Lb(BEeO475C*5WiWvA;L;aY)xNOf+7-Jh)GZ;w-5ahh!bQ}U9E6bM>PEw`G?SBPnn<%kk%L3*piEo{2$Y{Qf)fX{Cz8pV8X;PV6gn#t4bE<y(;0gE*yKz8Zj(wRbW))+R^pTIVWb#NhKURu&P+<vc1%be{QY7(KYN&&LSL5(Ta54j$#$2NLSIV=8#ef|xd|b^_xc;1(V<VL;FPg-Lw9HD&owAr!uXh<Gi=j3AUs4!;4%G|^f&q}xp}{S(b+xRC?CdWpWYsuqjOH0>)D+8^gnh!`&{6oFz~U<awOQI!myiCbPJEkzdMr{C12?``GMjtRB$Lnb|bFp3o+eBx@$4t$Lv;M=Pj}%*yc``Oy5FDp+?lY8i808rfX{BI<g@D)PJKCX8H4ae48h14-AaWB5_?_6zakTaxn<IA=IsgK)6npx=k$(*9{kuuyYncJho1->fzYj(~H+d8rT(K2r7~|O*!^-EV!~%BfAg~6!lnY@q?=eLVY3=mQDm;93r6fe=y26L7F$PS;lyA>IrqeMm1;h$56w0cT?57ve+J*kr6G%o6d9EH7PnCHZ2jgK}EGVX18TQqwo2cI$KDb<afwl)kH|b02W+O0bk$%fB}#Opp;r^W!PPcF}Ca38$Rl#s+5X*L=xeFIf@YXDlLZD42b3;u$w~=AdOB%sWrM#Dp!sA$neX`ktV8>q2sEAiBH{#5aCa81qdWCkwbu^<;#aPo~n8-np!mslmXf~p@8PXnu;-zLqyd?)C^~uLqy$mwpLuOX5xFr>|@<K1h&X}9jOjAn|Icx{<mh3txze@f^azR@9aW-+~Sq?j8CDz=k5O;-TV4ls}mXSi>GB3ixSx`$g4hi2C~e#QTF$XPwB_`TzZ_(ySv@rlk}&1^cQ_P7$tm;z9=OwHY_}mBzm9!qLbYbuj9d&|Lvso*fr8<igKvc;nH?<VGjHBATZA9pwEZxUUCd@L~zil;AqHDJY*&WM3qh`<tzR4%~~Vg4}^vY6V9T%YZGgWu__90U5N!$h}mLS3z+I6gFpcj9zb|dkx(QKngs}vL^kEY!2^Vj!V6zmfUr;6H=T<S3#~d(BkS+6*ygm(%?dSIH2{ty0A7c?o-RIi)3pK=z{lVxB}H6?KsaQkDh0)I_<1K1fm*Jv&2-jP*FbJBQEL*aR2^TKsKAci+)MX+9;1!Ui9B3qH{bn<d9~PV$hz1-fO>)RO=8Ym3^ltS-Vlszs>7XHtq@n<X|Ad|&I9gX+`kzi46y@k*x*hm;Zo$2Ja5`IKY6G?-sUb}d-17UZpi%(R2u}J>n5Fi(Pg`PpS1$)*L?a(E7-;J=N^0UqFZz?PU+AarSM62hmZEQ&-Z5-pHiVvJkr@d?r-~pg6!yI!da0Ir^F=_Ibo!-LHG5^oG|wLok$+Ob-%B8^lpc{1QBEqourb$0g?xj!{7AyQB5iLzZsimqAb2|Q1(hGp~#8sCb4Fk|NYGukM}g1#UP}U*Dl@DMxV3uge}|aZV8kfW%F+B-#o+Mo8Ilo*>mz?|74yY-{N|>*U$6l?Y&W_lZrER`0x<9<-Yd&oI#&ZLS<$}aKyl$nff)@%vwLYJ*DE^*yVJwT`w~ZbI$9nrN2$+N#dL^QY0;3PX3_-_bx^{37=J{<o6gln*k934TCTM92_VTi6jz%I1R%rlK1o>Nt23Cq|`V)9#b(P1c@Zd7(he-24FD20096}-?_XbK>pzU?+?=gfIe=yxGT0t$xX22U}V`n{|B*Dx|(i7OE}8Pr&(jbI-IcvSd-NO@6-S|_I={8U*5!@8xItKw%seS0bX!W->x7z>F+@(F2H~>Mys@m7lP@yg`~T>sE|Z`XLD<ED;)MC1@F9tY?7JC&!ZE&vtB#kV!&G-(gJ$$RS#kqW1LAMPN{$_BV&|is8LJ>YA_ri-3GR4ND1x5tyK^`nHpF=$q)-N(T)?Bj=6B?YJD2?v==J_TQqqF(ZNBVSL|f9e5oDmr;C5H&r6t0z<rr=Nc^BLTew!dOae7!jStlGN|){J8A{i64Jyx_#3SCt5Q2BF4jLFg&ekW;0dUJv>Wpkvp1!G$^*0)$eu<2i%>nK*MxM}*3%{NkukDQ6j>(`skL+!><pnT5b#S|XW5ZW3k<{9Txc6N=1j54iVxQ}FYc6Ltb@3>;B)UkkvC7d_;bnH~K;_xV7C)l;<Sv@v*us@kwT*@LIn*cX3K%SXziuYriSbHcTS$SsbHcTZK}^3Mex2b_peJV@`IYOPZ<6FA{5%{+o5GxPBsk4E$`@qyf&v-m+pj3w<~j)5s=*cB+6k0vOvy@LJ<Jz|`sMx%SQ4zF#>i7SK9*SXWiRUP!Sw5(ZapW>)QJHc_X46sqS14&Hg1~!@O4_lPotFrN9=ipVOn7r0OKivL(r1NVJ3gdzKhqG3E#?};7%`Bi?smS`SO6f6GSq^t#21%DAT~nZI&*M#M1S_kU879Upquz=*J{1rT6E^XN}^OW3PyYK#j&Ckln_NSzYXvE<@<`6)}q+C+q1ySEh-5ejR2k^T2?4B#W?{2UitIpfjQcS~n9-XlZrQu;B*hbYq}xyZPJUV`!ag1gxs`qs&%-qC@E%UE9eFv)#>;3efn}MGQpH<@$Z(GGa^>bV6evPuK{T10%xv0^-S|nY8Xw=Yk%B25Rg3=zv%q?nc3r5dM*pUmelJSJWmk9_mMYsPyHmiF4S<so2ZNGYacsjti=i>jF3&(Z)4=eis<#m1KTjX>ejbZo>3barOIn5~EU8>#Ie(OcNQ`0E!?U-7mq7^;w7lIPIYbz*!@K=#W-2#u{?Rhk`4q3`UZT2|~YP?~MFO|3ut^LWPWCy0MngS5HS!Y+V!)uu&rnYQ+Q&43)I$Ka?PMJ9Z+Zvn6TmEZ#>CeO((am?}Mlkw>6~B1UTBERdsC|D_R{gtn>@k@JX-rcLxUW+Md2Yb0vQzy~buOc@$#1kE6X<cCJfdF_)hxjXqiWIfuWl@zb01~cJAmVC}gp9VZ46abIA_Bvp{s-nXYL{@V#c9uH;^$cs?8!>aB21T!)UZF+c+mF0mKoM{9bpb5zc_WZZ&h6t;_y+m<qrW*WZO2Qdqdg!(L+-=Q2j`!JX*z`JsS}Y90Kp*j@6*9Q@6WtoX_wf;$J_r&DX2ou2PeHCqhTYfMOBi1oil<I^y>O#;3EP@S_tx{#%nHDn{nNBjXj7IP?}vcO5C&nqE+{|OuJNO^=aBioJBhn7Wa22EO81>MGWfd*(CpFe5msc1?me?kTkRnV?#wVpN=5N75|+Oq2R_)TN*&NVlthgKmCjmLcah=2hT4vVx={2N!{3?bsmoF1XCAae1j2&kP_J8zY<I6aw(eecsgqG;dnMZj8&<Fp_eEI8^qNRf~08!xY~!KjPT}Pck(~)AV1tt%oOS5O6shE(F5okK@lv_(O|R4#hUlC@NSgVF$1&uK%b@b@KxUvdHt>APeI}Qam_j0)=S_r^A|)zORcpA5HWywoU}YI+m}i4m|82bL(m2%h^zccfz?*^t5M8TJFf{GtD>NsMJGs{-mRhs&``nK_mLuHi&@r4#ZWXtvZg|mH+6_qZ1+CYT@d<7-Gjq3CsFkPa{t%Q<?aa_R9W8EJ(o^W9t*vCkBiPagiBO1mybsqzh>d6;;P69GHkROM+*^an-ycUc-|R*ZHs+>#PZ&5Q5rJ^fEx}W+t{=Q;w>(S@8^%88vAYK<TDEB#i2q)dTEmKCVC?@i?m4txt;JP{atgkj;^U3+K%VmM`-M5T9V7~c3)S>Nj=lDlf3z`mDtT-5-Yh;Yu?KXHYw`ou!4R%9|-P<Hkn9~)kqCWdn%+B&Y;BoH0$34xes&6Ne9(6FDw>Mc}@#B%Az*jlJ1n1%eklUCe!XbS4HnIL&awGt}_R;)y)zt)>a?Zrw;Pk|6b=8;OS=G(>yXcENj)Gii)pR;;C=^UxD6kS0szh6q&>usbnZLwZ6dp<b8$YF8-qZJHiv9q`IaLF4RN5&#_Xw%mjHykii9q(R7Nseq%X=Ae2*4!B5lTNIk*sGCL<%G(VE)<*a3ZBi^lQ;||1uxbW?iThc+tpnYf^Rh+nwfHU`w{w{c?&AthvT*I~AMAcS_%Wsw&R84;H3`V0J_W3AV$`gGfJ$8tApicsW%S^HL+5Zd)561oPTlA%M@>_z1&x%6-i_zNjwseqP7=Xil)gA`F5)O8RVnIcO(_6~G!;XRn;vbe+krmz!Q~jF`eS+aG2O^{AphsTgI!o8vuXI_D081Y4Q>WUHK|fMzpEytl$^si6<Su5>U4JYW<YQ&mWGI5g4Me&NStE^D2LW%)sloT>XHaDW+hhgQfeuVEdAr7N2X29LKcjClvMm$5B;oCvD`hL`BREL$Wx)2;?d{BryPcHO4DbxRv<HGF`6O!-W+74;;>omC0AZu|A>@-k)pBLR0{?i{pV*QL{6_*zDh#RXEtL_#MhUA42&k}0ays@zsm3NGLpuXJEgdBVhGY|so7idU2F%z$)w2OC{vOKd&P5#%GjZ<q3N9wq^n}r3flhzbzu;)dtOOPSSv_12ywREvP=PcR2q7L^2v*hKY8AJj!yT?h^G}|``W}<LJGQAR8|WmrX6fIh8~#6$ZVLQ@>9lh|7lFlu-l8tx*e&yW!8=_@fju|*ugCLy>?#URUaS06OQW(b*?lL1XXn??EzDIKV@k%MTI9C#8mn}KeWxBUMXHwY@5~IjjMTrw3%bwl3ry?xRu54o`lbr$-X7eNIl`gc5@?7DY1K{I^F59}1$iwYBriIEXjoRKev)VAfrI5wUENAwL(4(bt^ia1xykll);G__VQ_ciqm?Q##XWXL@jt0AT)O=ww2bHKTP1g+(~}=22DfhA#dYt>)TRlTCZ~uM#9S)g47L_dOE>%ha^qHUZc@}p_CZW-Jn;Xhg+A6!HTI*M<FJ)Ri5I7o)~7BPl-+O$>HI@e$_xB;#sQ$Eg~94z#YC*->4Hk=ZuXxyqoA`y3yxACEka{4KPQXZAfkHcU?6pThBal&F$kc}t_)mxO5MWR1Xm0SeqyXi#w%-G_Ng8%Bq1NJB%F-^ZBC}Pib|`Yd7gqq+Z@}Ho@-$$x&rG;=2PZwTx}b=!hi=N)&0i_NIf)R?i{o-ikFDu!ncP$8N;q_&SxK&13RQ$@;%pQ+gO$Hr_DAW*p(pQ`czd7OKV^zuAuAv)W^)w%FBIfBf|0WE>eB2Ccw2qfviJDz#!|`64VYb9o=dC;%R7Q0SbrX6s?>;vy5l~(@wsSM1>EdPy`_DRM+j2U7%=8;8<mIYn<IAxv-^P2u9o&HslfUo&F~#Tz0X05p{6Y)J7ONJ8J4jiD;iJGn0m^Wo18Z_rELj>~(@MnKp>&%+7{pAA4FscK*uEWqShyfvpF)pp@DkV<XE}SScatw>Mad|12!IR*8BIG-)6FxCvA+QanD?OC*02+9f|2H{mhk>f$ZYD_&L0SqjiYY*pd?twL90!E#<5sX0&PWX|_A2Ey6|S~9iD+EtXI<k}4_;fl6eL}dKHD+j_~!oYH>j7tG3*ORBW6C({yE|e~*EL4n--ZHWoM3`ophIT{4EI~X$EDr%h2&|dZ9>z&O(t>ErZv=RvZ8OcM34h;${WS;G9oz#vuAV}Vox>b-D+;&l!E6Rv6hRGw792=z3WThzin+G(iA>H4Zo?p?Uu{f+_9XeX&K?gEytSID3^nfIyfY*)LhjY7(IxJYR>zV^gt^ON_w)2(dpKJPhpedvR~B5d$P)>WY(`m6JJ2V&xItKAYC;nXv6jp`jA<fKk$|O<EQ?X-J+E97Zxla5VQa<--@T^xr**lH!ZYm|EMV@!fX9a{1oscEBd9CEeYmF=XE)H^;f{WJ;*WaZz^qPW0y^0tY$Xrq7m~(f+}qAkS+=&S_h;yE)g?3#Db}3zv?A}-kyEn}NJLOpgphQab5z-oZm<$Q;2IWYMiVIZ$^go}HhutUM`n0<ek)3mxF}KJHi3%(h#I_n*1l1H9FGfM?kDaXQJRpO(fO|tx`G_}hS-<QWndEG4m@}=;X!)x+!5;8AQO?vSGprRh5Be`OV)kW^m}f>@@Q#a2)jt<HHlnl2+Xn%!2r){Xy}yVwA58<UC&T4y?)^q=|=NKP5n~emaNg6m#{yW>lsbA3sEs5+^AClfZG4C?9&M|&AEF`Q*C7RhbEk!G|N60*tgYzg0F}p8-RIXyb|%yy73uCd*(-6B^*|{3ecI@wbI)|4JNlpk?8!WY1=IcL*pHe=oX4GD>R-o0XB`Yr-kf~pf4u)YJdw_YT$rWG#`!y05p>+0i}IM*wtGldEi=`S86%w7kFX=PyZQS|0MldK7=EuCf31hC5-Wbp7?VK^tK2?ipyj>+o7Dmh8Cb~n%;76+YnbkDuZ(`j@b?^%I7s6URTQ^?0XS7ku7DSMD5g1_7n!<|AM?4D)koOsGwACu~zUDV1)Ic7SO0F!66nD7;?{!1!%DH7|Q-a=aw7h3TWjwzBmQ-i!*-L=<tXlohy}f7>|mk(-k03lW9f5T~1w@PAI^KGrgN<9<I7)Bv3m#jZ$yUrf5Sw4I+82!ESVM%PRKO@*Sbk3Uo+<qezXlbhfrP3={z~`u&6emXSi0lC{8sJ0W&^(N$^~wlvP<v&`7Dy&^Px8><Kx>anB6cjDAEG$;T!-VBY#&jqvM?uUWru4U`tlLX|$4$(HwT=6&>F@vKY^t@130>st3YU}$IfaCUE-}G)>6#AjOxJ?Enu|UGPx<%_3bR(Tmsu;IA@Xt{*tkd?4M}XLyI?mSxDUh(M*n)z>6{}3=+PyyJJ4}G1D$LQG{`2k?V5tE`N+9{DgBoU^pn09#qk=LIyw3MSDV5{hR7LQovFaRjS5^@%Ra_vdoOy_kAz!cGC3w1Zw*s`<91GxN;iQ}qUMlc+Xn^>Laouv~*Dp-y<V0q%x`Bwac2tUMQu}j-LY033?nH8Tb}xd+31BCf6aWftJ_*7mF#}niw|Sv>!vA#Dr&7N*#G%)Qm^O@Sd@1!?7Yh8lL{V<Zf~%tq+7yM#p%n99XidVS)QX4EW>S3QeTy7;Cw|mFX&j&}m>Yd;He<9O2&NRWkF1q2b9e+u@pl|VRy;7~kHc)!-0<aEJSHZM#?Kjm;IDq<7LY^_yHJLPLG&YfFS}wQnc&(;-N*5;;Q2#Zu&@^Gfp1sN?y!$)tg{M6SbfE=n&gL^PGtU7dw?~s|LjjLGKkx!vZBu_%<OTl=TtJ3pN)jD4X|^lFi-_>lr5oF(V3<v5#qtyHX%+RZ#kuH3L?=BafNz!`F#shX#uv0d-&gQ`l1sABr{#b#XtdD3=v~<&UhMUpCp1cHa{O&$0NB}`I1<y0pjI(=+-eylLr)5wWeM=W@C_}(^xW77L3(9WRqK7XRZOh{yEUyZBT#>xz2?GEKf~UH$^xp%wEfFWbx}jlzO))cTPM|`W^zB|CZ+cg`<JAVZVX!btr*2{U6|`c^GFoqtE?Klp~zmz36V5uZz?%$GQh%4?sPZlo8J*NGgeV&cMPVmMjj{FK18Et7Ds<BEKHYUlDa+P%%nIeGk|1UWJz@=!wbNzXqjy!Y(Ikt)@1<C{oTM8G~DqMin1BB+G_=f}=WIQv3|+_t%$U8Qva81CMkfCeq{ziJ^y&Ub4w=1Qq|NTc7~*C_wgSzT5XG)QeJHv$QdI(tj-FW@g=Ek`mS#xktUqq~T$Fj^km(B|h{COm(C|L=Z<>a*cSP8}Q09f*D9Fe^@4IQLZbN0p7SDa5O4L=uCAgV|L0NkA|bOD%T*88i|cp?e48Pt`0I9^Rk~<mrAVCDH#GRWCi?VN+SuB?~L~jY?0-2s28k1R07(nvWGun7?B%6JX$o}$2`a@kso*CQYqqU14Zi{sVoo@K{=ibr5@suv;9s8pHsxYUa%3M8|~VVB1uu3$<8Z{s;de$zGiM)w;h-oGQ=^?>Qc6lRXFEMVuqRC4wzoov)|$K@gu6D9l1zRZ&gMaDuolV9<f~gGMPT}%=Apkv3N`Z>e<}GGx`9w8W(OK3-(iPJAzA#4ht%5lKs6tg6|J+H4DIbt*}RLC=M=#Fode9x2%{$;n?AlHH#LO()k}6p~pw*g&_Iz^_?Dj)0Jk_xk-$b@d0o5CG%mMz0Qu)))q?5%G>nr!iP)NY4guM)t4#6fAy!XzQPyN+p7@exdB9KWju_>aFIqS4+EAaTz$+eY&!o;>5PJ%^r<p2)x4LW$G|l#!2DXdRHHB038a$h1WTucj?OH{{ac;mn-8S8+TXA;aM&_n2&$8`I<Btdoef;hRBS5_Ch9!Y9(y>I3U&Saw(G{)zkB8cpViG)B(Yu21T&-oD5Av`*~%4pj%-c#fJ`dxMQu9TL}Zf-%AT!>SiR!0A}0kSIG32wfH({1+dnkc$bf7EG%Q^NX#N@cEeL7s$<3yPQL@5djBbhJ2H7`dtswG5j^!3IEaVd>QxF?vW$#9_?}rjDd-c|ahLQW1ec{2Zpo>jc4frlVzG0hJ6TtYLS|=_(&-zJBV|d$Pgz4*3Xb`oA`myp?%M8~<ny!h#+Hs{e`S}iWuYKJz2Q3q)fiFf}(kw6<zj%^IBH{&Cz{G~JzXJD&K6%LDU#y&vsYY*=mum_NyT;1tW0y1ULvx==M2?X^ldW-oeWY0sDS7qXUq!xK_h;vGxy1ws$9<>|A%Gz$v7NJ%nnoblTo&j-sUL^u+x{Aof?Sbpc-0+WWN-u7`d6`=784wpT<nZv!LU8n3_A_sAfY=ca}@S)kw2%={T9V0+9`T&-?Yb<>%pZV@_1|;h3+XMF~vNzl=$I3_93FxDFI@>MSJ5_vsk`Y-BC`SW8q#UDAkI*6Ee97PaIW}ABQ+wVdG=*T7wrwJr#ykaCB@1+NeAXL2@29aLj>M@V`FQ9#+O{l~6dw>x5{++Um<vta6WRLXJ!8jr{16OLcK1J*<WIpoMJFZSkq8S)sF9R=EWOl5i}RMI%ZN3QI86Mn<m@?p~e1?HDb$+c9<3WJG;P={g{rkoKpma-G0(6j&Z`vM5_dw5ZyZ?xU2^ppuNiW7uD&0|?MM9&Y}Yy+;hpZSTpA)tVR%J&@r*YcU5#DNS|9Qol%p(g9WBxR`dKORT_25OMC*pfh+#7b!BVW<K?sb5{(UZs;|K@7Z}fwQEQrluTT=EbBguhZrtds0#5fQ~9^{H+Miqig2yi`bPC@%-c}vsZl3I4z2pkXi>{kw06a?hl+JaZ?!SbIaGpTKaHsf?o#+yYKCLsW%Bj$*IYnM$J6dbXcpENTm}cB54{nlFL2yu4x(Z)<vt370obDQ5N$uXddlR%5Sy6?@R*H@5^iE8!W96pvr)1aY!P)iY>`whM@OUu9T>9|MeQ&p`Yxv#DRGz7m!vu+@c&VA*kBfqL=Gw$Cd_X=qRLzi>kB875*fysdnK52QK|Iz8KJXqK74F*X$o-C7kx#R_&dM=g9qbtP4!xWjg}t?-zZi3M2{bI)d%cnDK)f-aKkhEL6|K9XEZ(q4oUF~f0^NwBz4gaBdzC&(I8+4h1weLz1r4A9H{m@KDkt`iwY$Z3Fp`fSDcL2gHYM;JNoOx_w^CK34pba+a5j~2(I3Nac+n4@^1@_yMQ4W|I;O8ebuM7t6R#5Kz0g1jSMAh%N_^rmJI5`d(nc0qTBh|M*Mo89JzzU{NfKDBaU5SlxE^HDV#gw=st42LBZb~p;f=0>aU7cvq{KPhm+Ip{6)i$RKt(-GG+IOdZeVOJLqDG!S~eQTuw!jC%efG?)I!Co`c`JNz_qfK1Ii_x_@MCbNQBG%n5?)#}fLVP4hemA$UJObD9!b&5pAKSgnF0cabx-Ze?Kh8_cu&=a5<lCr0#E5@IUcN1qVAu^9Abcf#)W>jf^-Ejb=72okKHctC<($BNZ+)^7sXjTBB7gsh2tmu|FuIAvK<1Nz9S4Z<Nf{V2D!m$xskW<YzvK54Ch9apOT4Y-N3sb@BaA-oGOtwbFc>=t`;`|)pD$qo+bL_8c_hcm1jG5F;I4!^8TtUXX|n?JHY-ceWT2#9j>!Y(xSBuq>OjBZtNNVg@qW42Hd(zV=>1DaTHh$d~v^pN#V!H5?tym8Up>hGd<v+1=BB2+_xhB4}$t`G7_jw9uRkV-+``{wM^7Hsb)?1T(*ZTjlkX3|~M=c9xuhqx_eKPA@%J6(^WPDFl4H|Yw3ft-(8tqVsx1756dU<X663O*YMOAb3bV#ZO3GAz68f~X=ZF;mlZ@`rJ8zB|1CxPzkC1E9Htt$CX%l6K0}c?V~q>laG(9}8?*0CwdlxicL2L`~)U%zK?pDd!O`MO#xPF~yV_;_!)In!7;`Bzjyn(#tx)G&1`W;?kXr2ubnK0wjJpka#vWXi3$~U~a&t3C=q1*T!9XArEF@5BlURvZZnwDfXYjS+RSiEm5}`0opxW91$gakPp1Y-9C~~2TkX=xJuxLAJT#>yr66V!F}-Ba-T^y)r@p&<(?hKX(*4LBmQ2MNc-yhLhm?rPWl0ZvV`$raq7ubyiV(s9iq;XDNpyXu75}MZoW=ZI!m($6w5vgfm(!gDBX;{+a(5eFiiCmPN@DY6xx+J<hJnKJBomMF##^#Vwb2(Jwrlm&r}HByD#hrY{>kT;WwNGIsu%*ESB!Itabu4vbK<*>qEcyp({cFSUfMOQL*s~H?7#c9^AddmkJkM?_uaQvaH@uqbH|mJ~0*mZ`e13v=(b5Fn)1>3~r0%JC5U!R`<A%*E+`3tGNr90xl4YZ6CU})xJft7p^~-h9()5%?n>HfjUKWt7|4o5<m?(>q*0Fs>p<9Yo*_}^zQPNbaT5snJ?()4=;^7Kmgse?cm(JdpVMq_I6I06DgE~(m><jaI4FYR8Vtei3o9Ng$7L+-5a^j5O2sk6eBA1=2|!a4UPs!1C4Y+MJORP)Ce@x0XV@_I+@Mfoki?eHQuzA-~R8L$24-ySF}ay0GWtbV;dh0jd*^sd=TjifX+-UpTc`tzXtIBqK017w1mPyRdVfE(4S5J1P6vqL`A%`6ipeX+;d8Hvm$ZBu@t#0rj4~c!}0%Xt2gt}3B|p{f`X^`f%QM+BKRqR4MvEhMJj?5z=t$MIp9+7%wnHxr5YujGLH_zuystFD25(l46Kd}L*+qR!G$PQJwcfilB-9$NPKdq`r$M&<A?Jw*H<v)j8kp4ir5im)~u_~v3+Xn`jy@DgbNKR7A;Y~Rf3a-K@MwcqWcKjv>%X;s6ct5*b3tnGZ36{xhIjRqYQCE(6y6<lny{x`%KkMDnex=9FY)}^+5#!4V(tk*CuCz^?N2!<#>KaFH5r82QS#TQR<2A;@FX_6R09Nbz+v`XQ>loSaqc9K&DIfTh58*EiB@j{V-S|izlZl-m}fp;uW*iU`edkLd()H#$%OI-u1wb6;t-QEQ&N4c5zkI_h-aifHat@95nxZK%0yd@|8X_^at+zUUcN8zykXB#E@YuoST!+hn~Igh30K$aHQ4;Zp|^1`wErHk4Eps?(R!!qvv`FiXLjv+%ezQ*=?mSzqxunyrr=#&U!PVc~{x8HG2G+?LtgYr0RbP#2kr48}Kw)NTR!+2{)KIiVj$`Aq`2`&dQ|p>j(!1A5^EA5LTdQDHC>33b%XwhQ$jG09NfpHOvf0`;W;7%BSAwJm=5_pbY7ut3fVqqpSm$_}pk~O^wLlC6B<czC6I!7-ul%o~eQFVu}TH<w&9ba{1X(6pK!GhLU|Ei!D&9&d`5kKTZ+8DsIr&MSxnBxSlWm9S*Ny@M|`LKJALGp%Oq|%FFg#&>LqwZ)RcBly}q7W3a-<!}>!bF&!<NKYFTvF^*>#nCDZ~xL8coB56k#2#WBdC?RB{xK%h1RjO3W1zNMt7uN`&I|oTzIDrcQF8B$oPMaP8WEVUCo{?(oEZbKLY?UVy-h79kLj{hids32Tghy@WPdQ>q*o-8z@(j&BOQ@1IjsY2LA^>L+F2$<(1Ty&zPa{U8SKy4Z?E^;CBYHc?mWr$%`m#K6MKx&p;&S(yMJJ)-h<(xES78c@Yy8$?pVWlXa5vp5Tv;6d%aaPD489teOy|~3Sn_(B!M;US%w&tUO54MNEgrVwxE-?up#eECVCHK{ERlE_u|~pHFi2=%iy9JPNPt+x%U6<^8Jg<l5rBGy6IVbW5k0?)XehkpZPk33gSVT8W(>lo#2@YX&%gK)XeN9%UfJDE&x_|mzI;#Ft@)6EeSQosg9urK+|aK(NQm>*MZ>R!FLC$E^fNep$aT$#75;KS#U{SJ*#$81n*%X|m`&uI?#(cFzg_Ex8!2;_2mx5#>Zn`9Sf<)L-qNEQ7g$<FqcX7g#UKPaGxc%r4fi4Na1|g=BclkPm6Id*$uk{K6JnEY0oiq_1+@=#zy~lW#d7SVxw8XIBH4%<*r`4VG?HXIuInG*zc7g66^uc~iR5?jDt|1WuFJxe8-G8)+W8L4X!%%J0+9v}SoJmGP}?b4TZ>xmYUC5c9c#6IB0$C=lGTz5EQp87s;edT;;MD143!1@y+I7|JE6`G36ds-NY7t=DoU_}d?G0YK;WOD+XQfbP(^ST7ys1SSCxqK8~iP!FlHpxYo)n&G0(kj9!uI#y(oE3`EZ(#nUHfWkzTBUBJ(SK#qO=*8kLFdW8E+|GhebCcaV%dd0eCF=X4YtrrZkAojdB`04)B3Q-@hZjRusqQ-+U{DF2HrpyB|8Lo=&KD6D-o3arUjOH$kO<S)aBigShk@QD+B3Oo)%2-z{x^A9wrc|p+6rTBl9Jck2LOQ!{q-L)CfbVv-mHDlpS4Pv~Q(gW%wo2J<*PXHr0#*kRTE7h(EUK|2oa8>;HM;eb2q%q4uz@@{7@mOs_&2hwAsbW}2h7sU7IBrKdyFcJ4mx&~Vw42`$X1jK7_78@giRU)p73?+)`Bvb&l{qrT{iPrc41%-YCPP3e(wzvYlawhi^b%@;CouSl=KH8L*C$Po>t-CR6a<!=xA(AC3#HkHaI@~yx!<dqkL{07(-m{dmLXmp9ant0NEu^Ru1E8GzBDk6W+VCD$_^3;x;F$BuDwcTdh(TVY=ppcG+!Oy_s%oZT{jw?8n?0@0=j!Q(i>W2v;5yrezWe@!9EaceO<Pam4)pSZRXR%vm-fH`7@$R(PVw5RpCQ5+c>yQ+a=GFB|8TN@gvN3o_)RTKJnP6I=*1vChGIZ6vRLmQC;OcOC8FNm77sf-W;e;+rE*D;zQOZix!V%@UzT*gOO($Dhh+xqGDLZKh*^!6R`ShFt&TBxE)MBYE@9&K$=)N4M*G_C*}MHIm^l65>Wm&g-7s${?vGPRX4V22PbO{^}Fb_Qm0s|jMD&}kGmZY#RWg+<^wDZ*uc=<-s2c2m@-@p!oM0ZobS<b3ze%?u7X~s9>PW~;jxSy{=ml2!eLcAn?)Va={c)LY?%|6gR{wovMTMK1(qMl{q`97X=(`(zz|TnqgZRVsO)jDKmZmwUPy_ug8hsoTyoA0K<FdRefA7K+Thj2o+16oXmT5R205OCZ?dG(n*n`-=bAjGgrqu5`<9C~8}98*^!}>5)-yErkb4pb<ap@dO_ZBa_i=<90AQoi2KRBxxK#!)Ihm@#wW04%6x}{(SVbbKq`<?;S^uyZOE<7*5)x8bR0iV4nABl^LSZdeJ6OK41IG`nC+`3YN^%fb1vK7LJ5gjan;q{ZbmcLLa;U3|{c!I0QUy@J9MBikvPyi85}>FueVhiZ7|q5_U4%hnmTthdppe>`h=g?EAOrvw+Q#4_h0VNC8#b`q3KI#edn>%Gz(g{3aCuRMScW1HOSFO-;J`gQ&nk0L1Z)?=3(8G%G^j&peRzQ3Q1ftXQK(&O%VN3NW=Cby5D3LXZIk@fmjK4GDo}yQZGwpqe?zA-{nAmS*#TzLu0M3498Yy{hBMtjz6VmqATrGsM1<&+)C53X!!on@_b`0=G#>wjquF21MF}7V6^hH3b8T|kk=X@i$EI|#jSaAC{9Y6pUI#Z=Y+8_>h7j5*P;m*30?-yf3g<OO#-{xL1;q5m2bs~H8^}m+zPXF(TO(J!kSNZX&BElS`kygC;?4NDRy^&3k1}lDrAdNrx_9R{7?ZB?g_8lnDyJkxK9CB)9^_2LI`&sE6oo=AT8SJUr_mT)Z4U|S4a`UjPeNC9swlxQV9Wwn;#e9M31YvZscscVVr<{amGc&$_pnfY0UbW6VdVZiw4+WGVEGZYEACiu5S!eP9pPal3mkfp=M)9sXd*uD0*$Wv_BfeHOmpZas=8hNBX>jj>Ayjl!K47O@HlB=l&6EVxhGG@zuo#@vztLKN$szeU^)m$;V`8!kGhY4)i$M;YC4)4_<o?{j{r=m+}z>h=LLb(Ha2N>aLd{JiS#?-Sr`zi62jkC0*a!>AX3{?N(&6>&w}B`v=okiZZnzMIm)yt5-QOeztyx+B~K7f1S3x~1EHPWTOv7?N}>i7hg!eisehTTrU;n8LuCFw&Vy&_x>6JpzUn?VD5j#=%PfH?dZke((tA@hhXq(<UoF=ewg?{9!5>1a9|Uz)74!gU?8mC2`_p75N&#BZ1yWogbUaq9)$Vos@jUm9eYAO&3XK+X6CIr3SdDU^d7VT;0N_Myt~HuCrz>XR+eF_lihzM4goWqk?T4jStWv*&2L%zn@-fBPwM+j&_EE5o|5_fr>IIFsr*}&2s!PBpp9hW26<6Eqok`%Rmn%sRz9Z&Aw@4x4)rje{`2j#%vibP~@y+f2{(V##tVS>yl=;KySZj9K8|bNqG0N3KMeepZO&sR3yo#)MjBeyM4iYh?K=E*w&KLrcC%}(hgcB`BW13w%B$$n$g329t;z3OsxXHAOB~F-tz-~5W)I{o`Sy17}#VEmVUp9+7k^^|aF)Y>TXN)`f0dnvAmNZNHA7}JfS`XMPt0E}v8WZ``Gfs1Zf%*mqz^cw)6AfvgED(6n1S0a`7D$6tRy*80YPMn?CTUNb%(%QV$zUb1PRZB)PjrF}XBu~fq0V@09UhAHdy<mVD5kbI0@3wE(s_*gTSMYmoa$Hc#t!j-G3&v`?wkYwEWhsi=?L@dpY?R^CDKK?)@m}<cNau?g1|YYfUWyv%B+lF!l@PB$y-dP(YZE1Rb*R}GgE#yg2;+Ii9l8MNjU!;WsLlXkFW#94@Cp>C#~K0+gjEd7Cix{G|oqkFX^}?K6w1tCtJc)xNz4j)FmFnN`Y|iBGchiq}Oalwf_FU?b7WQy{DepbKy+tqtRp*+ntV){hHTen$|y-)Hl}i*NHxp)Qv%uLbLMegi|O-@SPS)TW1nZ>=GWI<sSuJW77lUzYH-o!ej)1m<A&PswPwGu#tRvxuT-@t|lo)fj$>+m6_2E^{dVYOQSRqABIVNgX|4tOB;e2J_K&GRFg5qLBrLt|7xI6lj0{n55PvyfyW+a#x;9C)INlq!IhjM{BN^B6eg%!^mY`9lH#|gk}QROQ${ZHB0w2}(11*3?`}Ud1{nk@ZXOVg*lDeh4*=k4mzo#aT+102wQ$uc^o*#*VytG8mMk+YFZ!o!@5U!vxOY)jC#HX=Ys1fJ?(VuDwE}BE1bBoq0#)*8ZptKxW?eW37xG8Z(Laued<EFa6Z=@<PS^mpsA3lR;lePDTy&Cj1w{zeR1NjIL`jvJZF5Lx2rtrmYzjRbQK_$g9EsK78~9FDjA7V)w1KC@*fQ24N<W10gyHiy+7m_H$MA$_gqDMFSx&U(x*0#zF@&Hp1hc>O0SKxfCQnk6FK+*GIb>WOoTdhQ+>C0bd)Lr$xl4ICG+cV2yCa%cjg|PC_|6HZRXMT89or(y0S<tPd!`(P$9&c$D(8tCQP}40XSXVA4Mth=!+sZi(M=svdv%!C8(9iVfNr(5v6yKIE^T;@ait=J29fJn<C0{&QmEzK#=M0bvZ_dd)|;*5*?x8~V(tbKYb?BoE;eR;FAm1W$Ms6Ud5XhQAA55PV}9vze6R2tnF`SmTSyeCDbicAVBh#`Tu)v1(xdcpnk*k(sYCm(n+%LvXRgyl12hjfSgZU;NkL1H@^lm!CGjoZ&%PSZerMfbpkq$I*II?e{n8}<FO+GKGV}w*%ro0v%vbKF5Sp;*<SKTV^*}-uh3suT1_jU6V=bP1bt2mgx18Dt-GheA7{LZr4vF%_#oRf1p?Sr;NlY7^Vc4_4zi0nTk81Bi*PXWVH14e<+2wPs4GWJsR4v{)E!nE?OcLxAklKr!jl;Ex3@p(R<pquQEpDepOZgFC&5{}l^*vsuqd8yAyA%KV7wb9t?TpwNc|S-%1~F5p)I_l<1Yz$&_eyV?Qe7ti%QzrTrufTh0z%;W+yB&I^vYo1AD!w&S{EZ4#)5BH;EOVGxl>V6H&>SHxd2dIhhfv{&tTTGE7MYe3xy^>J)?bzUdTQV3eETucu52{JWB82?Sou!!0LLyCTp<7(&JEe7bh{tkplvKGbdk~a2vb88h(Ce*(~2p`Xv)$w>;=OS=6INAr_5cis~d^7#wi`_03MDvc<!Oy!ZkNGL2*P3*#(m?&WN0{^l>Zc7$aY8#g&NY=@Ncv|%Oh2T<n>uqEV}@R!GB$&T2&;n-Q;LfM6TgU6v(L(Ha1X`MwtK#fjVM^XYd6AD6%$$pjx_KfRv@l4uAi+RWpm^k`X-Q3(eOnz25$Zes|l-xjf;Y0iudQ$go&8g8VealpwW*<pB`&+yRfOrwan12-il7j=nbZ&{3kB2WJnAwH|DXM7IC@dCCne)P$!$f+nGE35%SnnMf?v{3iOZ>#)tDUiT<vFxA*M*7sq}TEU`*4Cmp@w*7RP^#tKoDU8+cJTxZuJW#r28i0T(Yjuc&8;*iKC~9P|af<(&1iK-XTW=X6<)_uis(b2$o&<T;0IjuI2JL;-FOz!6#v?t)A9RR&i(Gg*vrQ1pjY^jd?oKt;7(&Z_vgcwt~GYcu&Qn8bTZ*TEavZtz)KgN}d$|OCW#;4hTcgtiQK%z*uaJy?X=v#lS_0dL~_yU`dz&$^0=dI$m5I3cFWv(FS_g8PRra+nGq4fMlHz*3*M!@)E$cy>cg67WVA={Q|0EnOt>K5hEX|heA-)0=rO5QH+D~T1et1_}p&Q{d^8VO@}Zm#GvD;dc6sm`tEz7dVA=kmu-CGZ=}%LbX%8m?%Y_Wp?_I#r_&PBeuopgOLQV#(wD$f8C<4NY^cj60OTHf0&@F-35eP;&&wby7aSQMIJ)VzR3R2nB4#K-Xj8U9f_LFu{4j^#ym;Um6;`YZ+@SDh#l!IX&MHm8XFxlEcl8N@_8*(OJ(FI2Xbac_WH)1Eoe4Htsbo&Q81J#wmrzCC6#{&){!BWa4MJ-|R_fk#0)v1b%xxf!ko~C>!rC-ODS+*AnV17Cez<39k{<1RF#SSG>(zvRF*4*!MHM}9K!!=V_NAbU%Rd(cFzp%g3Od-;0+ZBNYe#{@H2G63u14+&^Dy;cJ0~mW5{S&nicl2J;AB~31c*{<eK@UE7e!VH9oABOTAm5yU5quuI$(<rUfIOV+m|Mm*&lJbX^6l+bR4CuW0o`?QQj_;e8~qAJPjfq4Ek}szkZoH87=sP&MNpok`FNa72S}oq{7tG;(3)&;G0h1ZVCprKMhcnLjP&$n6fhpJ{rF6xMBV|&p6-vbsEil69}1j$$+oetbe5*4mg@YsD6RmdIaq3Aw!ByO_137De#gv)wECPN;!^FATZP~{$?=+9Yp{c*#$UetK1W)pH6*cAdU6~aIme$7mWWA;FAw=1s$h6;*n%pn#72?X%ESCn3fx~5+r@_ri+E3NMU{e5qcg&33+mZ588S^>L=D<Z<()-6wHKB7=w$4SR+?Z2w!aQrA7SD>cbiRAI!{*Nc?|)2<`OU4UJ#zP-s$nxy-|TP!mpcepo63BMfAPSP`ik+lGYwZ-<1LigQ~3m~w@y_bQ3g1-?}EoY`5a^jF!sAvV1b8Ti1;p<o{bP2%z<49dwy14IRrXt+qCl6PmcMh0b>MIeoibK-Z;Yx};g@n{{^KBVq;J!YA5zfZ)%q#4Tm=h!Z}%2?q{4C3XJ>O<A2#IPc^?R@uf@T=1?y6)}4)>N>T@3M4DiYf;1>^+CyT0LXE2{4^!U*|M7=;TB}qd#4Y38K>$OgIxIN7E920}D;!uz*Dkl{Sshq>L;$s*S3i_<4cwydy~_NSrF`X1+dXZ<R8OPnW{KZcF4sJ^D%ij)WLJ*lBPUZg7!g5=#4HWd{#L7e#dst>kGsjvxGIgWI3qU5#~NH{E00`MOOoy9LbDb``uS(!rtft$nU%^Q5TTUb(K7#ZMsU;Y2Bf8s_dD>B|pN`JJxuSzTOMkUOP?kbES=nu%eTq!WG@^zel<jPGU|-853Ux)g*Vvc3+46itbdA%jB!hoOL~)Jk2KCAtYelG<`%47L$jkPEb@?iS=>B-=^I6!GSMJ&pbd=F&FhM-K`}l@A%FzVwCh;&%<!eK@%q`WVh>0}`;L8RQWkn3cSq+P_a>RV#`)1#gR=j&7H}PI`A!P2SdiW>fT3g#e)g?VhDmzpCRturctfjcqT&(y>YcOded#HK1X-?Xzuvw#CZ==GdT3Tq^JF(MZC<A3U<Nmn^imsF06ss$@rEtC61@KPR+tz?=+o(Bxr5R<d9nNELKg`sc!?WBrn85eE2@IiDlaO9mUtF+tGo@xYNzUf3rp6(~N_@N3_v&gwH-X-IRMxA8Jv7>jxmQXnbsWVkkr-u)FgwvKXqULin<gzstOrnsBM!%A(<a>t$XCpXOX>{}jn(_=PJZg#nE@%#Xw!CrQM#$srNYnuQR6#wUut!1Xj9J=F<u3-By$MHPAI%aL5QkCN4WC>($ihy2zNLaa?f1=-tbk@byoGiph{><Zm_W5G%mYz$Chb2UW4QlTi@KTfxMc~WMkOky#%H6HQf(#C09F_eYfbU0^xtnpJ&xiD7xsCFyh9#{GaRNvV@IUuQtp<f=@Jg~XGrbDX`xk-g*GMW!1eP@Qe_^E{q*NJ!E`N&>H2mJhEi$1b%EAz6^!zo^$c{BWJ|4~&m4d7fd0nJn7)^;yo_vc_a5+3>7t!B^?6G=SUG)N%j>4_y&0y**j(<4erCpzSl@^#3Y7M}SgJK07C_3I!VaP!~tN{(HP8`MMICTKSS9d<Z=r~5@T!$r&wRc6)AS%Kop`wbO4a;z5AYdbu8Avhsd(ItKjB9*RX~|~?LVy^~gfl~?!?K<$#&0oEL2)1SnDX(3uvYwZ$c3xGy^H*eM*(C73&hi6zrTFBh-%o?twm{u$h<Br^0Rh8+Fps^VD|#nJn#f#EcW&v9yLYCr|d~;VJOIU(|BaHU&Fea4UH>0laG+%dG;U7{}5Hg)zJ3!vN*wt10cU;Bim!TNk*Oi$vuh#EF#FP`e-HorTQ3;^)+IdAd9Yt`EKGEV&Dzo^HVs6Mv&FvkUB3N2HMBoaLtb2Fw5@YH7F1u%#l@sm$MF{hve%b%VyZ<ivc{PYK~i_=+9;Rnagz#f~7K921>{xw;Ii{!2M6$LXc5>pLy1VN2ArQahk|OPUGnV<P%!M(`k%z&ehVOFd_F2Km<!UGGNH!d2(#tBq&<lb+&l5(ZKJ37B!pp{$Z-N>g`ijNk1*|8}y2L>=1B7Wj^F{)4@DcBJ!D>JJc481rag!e!VsifWO`(OV!80$EU%fc^IbE@^2(~j&T#IqQ`l}b(Xt+uom9!NtkUs1petAx;BLEay>NVwH}qQ<np5Wj$oNru?}Q0`8Nj?kzqrCm%S<EIawq#AUYX+WLFeYzyOQOw~wy+);Mn$Yrh2=SI13a>V!9}=~(Z;kTLNX9BZK<F9y6P<UXLy2MLq&<dcFS;megIY2+mx%CsoDJKbMmf{;ySEZ?PIuzyY1wOU|#vJn2c7uoT00rV#<?(_W2G0;M#poF-cogGx^Fl8Y~NCaahkf_j4w}>jb?hyy}3XN!qEaH@<o%n81xf)Oa_jMj=VmJ&iUNq%66|3reF`C5=e6985A^=`thGyQI#pV+)@9#&#W#cha*uB2HpfJuOrN8~f74<^NqxU4v7?qnJ>HpY_U!^kNXGxBFiTJ{XrB-As<(lI$3l0!EQB`PD$L24WMpsTYF>_im^&bBil(xN~K<N3^-XjXO2Mrb?Qg1J1<N`W65=s1;@dQdsF~!)%R&&0xT!L%bxll@!oATXD?~S`X7OH?G{5eUmfnIO}d&%5<z|H`3@!K;&D?|XJIo2HwpQgz5_sD9Yl-X2U@<S_N;D|yb+f^R#eK9G<3N#s%Ez6f#tYow5Dr4zL`_W}-CGcV0?Ufkbwik$=AHF-4vNxVCa#=+Hj5RBaG_vLX625kieqd;>Y(T6S+}!S1ba1rZI^u{HX30-i>F|c<?G1Mui+v~0cGpd>0AHO^<&U@~Kf)H*1o;aeJOn1q2CHLaxZ$V?7r7E3WUyP*2x^Ssx#qf-FUWCl8g)U(_dD@Mb*P-P04k)_zeNlz42RIQZrqh`aHXafpXPCofJk=xV-(@_CwYMidO48Mv0j!`^iVco&ORBr2j6w6N^RBm70uVOgtVzIFxkyF>2bE}ku`B0?%Gw>pn483wsH@R=5cA}lmpOEnTiL^5!-Hsr9_(&8<aiino!S{lb-k{vy^Bnr?EXsIvW&y^cG{3WWmG4OTJ8A$*us%VSCxq9huIQ|0Rr~A<y2aTD%|Nt=WLuf^cC1Zd+(&f`NGxp4(?m(hCZFA&&DISZNy5H@x28Z-V3_f}x|RRaP?%&)M*U!xJ6yJ1qBLF#mn7oF07folYupy@++=VH5K3Axt$QBS)=2Gmw`0CsvHh$BZEX!?LqKx++Ar(@^;(56bx6^QV|&&rNgB0g*?YDGS=cGU;9!rd|NX-UzpHY1jiy?PmNwFhh4RgB<0f(4i6zn5?;V1g1*7tYX!R#&M5SSW>3Y9H8<hu+|IMMTgILVu~aHZ<KLe{Ewxv(B#Z8fZ=N0jL@di>O#AFz352O*a<u!*!7<xjS)Xn3Rm*bp$VOBwS3024eKzB@aj{}RLZ4KxJz7r&mCAfSi)NXW|(3-X%6MtTJ9Wz>!v`OQ1|H3CrBG3DG2Ae)u!kAHoeK6Y9$$oxp?QmMqsEiq1eY2p1Rj-uG?Hvsae*D!3l3K=s_LeAQ2ex$mrHa-bdZaxWY?f?ptbcpML0MbqeKz1>PD0AK_Q$56PwUOW5@!I@mYcKgPFoo}=<uM!#eaJ_5JxG#*f?VwbT1trMszNvkd1`1psjqBJZ~%jO+-j)>|bpJCxh-S~&*AN`YcJUVr#!HxW&LsnS<Rv5u+xOts^RvqPJ%b|gO7%tYcNem}me8;Blb4%}*z-w0{PC$l3DUrp5K%wUv)7oM8RiXZ<1no}E438%&A3`%S<7Y2Mz#o!g<hJYORqVCha}E%K)^#8}h;VeNb8P%>1+KTNNoFy>{GcRBwq|~Y_JSGdr(7&m-5I$RbjcUeF5>pqS@O)BZo%N>ynQwqsJDeOAOILn_KmXe9qT*bm4!5ClDmt4cZ6~Y{$C9)i4*$jvP}{;mI?lBv5+#+Blx`hN3npSA1a>cW-QkpWA(uU+Z4UW>ou{(+T*<VmV`nw|MDEa*PZ{*e$wuDjnd2dR%DP%>4LN!aAn{bx+hmtD<rd=pyw68P@<(o#n>bgE^*>b@5}-fYW{X<jaXuTEvfTc;!JtI1=0S>BG%?Et*ijbQf)8%vSpzJitidbs4zpRg_eNPMTW&A!nQ;!^&XL`WWGCpEzBz5pi*bkI;TQ$a3j%RAgPZupkk@M&c+bu*)3}YZZ$lP0$$vdggXj5&+NwQ(c`H!5X;O7;EuwziDWfMBw1S9EYBE#!o`tKxFabn$b>t5k7zeg$-X3m>?=<Q&4vhG|MOtV@dQz&TZ&o%QW38WkE?eYF_hRi{Pw4gZG0nE0Ck5DXc&K#Zd;UC^d@HhJ~8swTi=8M-X=J;&aj0v?QPG|Ge-X1SmiNO2bkTg=x*QgOsI@od3ag`w{d_;bToc5<m~*d6p<P63>sWv-&J=|?YG}fUYJ6_H{y*SEG0#nomY^MaXt&vgk?;SO5GGNt{3+20*yXpWjm5v>tI63(%!IupwVQv-_w9#jY$X5#S5jDb63Z*F&*rh8BMCVLqBog{ibe$kvi%c(wJU)1YD#nB%?rBM<{RL8>Q$yxWXiE+#btP3-4RcOMR%8agb;4<g;m{$Ji<><3ABqQ;*ZNGoR{`5zRD4KPLik`qOJE?m_1rfv$g#F#o{$6s{K~C@RX-a10z!)yLv2S|R_M4t-#Jo^lXLEYoUs+#rf3_gO3zS(zmtFOj>erC6S2E$4R6$hmbndo?R-&jmPyv6x(q1;e&FU6pGy^}w>AV~N*-MkwMvfD=JqBUZ(=RUVM4Sj_Lq_-mSKD!>!IkpkM)hrT&)vJX|!+D7UXc^U3VLxWFSC(K1$@Gz{xi$C52<+&9ItglSXJ_LACf)o^AkU=MTckr!bGb_vK;!@Xr_NE&^ZYiH9DzhQ10)Z>8J?!sLPoE0(*=K=Au;SZ$QCvE849bFajnZeP`vOq+G;K3I=O6po1uYWf5_P%}2i4KBd{2d)`A@M4I5r*C2nvg5mFV%Oi3#Vi6d^yPu;x7$UG!*&;h`%v^DWHG)b)lQGgP(PH$Jls)omq(lJcM>A(cWe`~a(ybI2x|aHO%$DE9Z2(1$Pz5zV+r!NR)7p&LR&A&kz>X46|rY}X|!1>fk<o;_t6%KqY#|IJHR$&ku@nF}0A{w8jz5d?3;jLI7*!Jr1NURfPYdAZXi$bo{=w)i$^dZS;8@|U4QUZp9RV@||M<E;kgJ(u{COxSu!&Fu&z>_4keq2;xsD>OJ!h{ruz{AxR+!i5nARb#&-UK44!J-UOM#5Hx`Wj&F4&xJ%$cCeP;#eCLN+46v1-hA50dwe)jLWLmEt7V$rJ%k*0MBY0M_3j{Wq-F_maYVi^)9L=c2kqit2Rp6@%tijAtO(M6W!R7~CJDAxB&T=jOxwLAYOaMXR-Msym$-nk0$eK7h2HmUP?!A@m!y=q)WBhPYnn~$5&+y};}x(Fvi8vWBXgPP%<OE$!)Bwy68aW2utsVC4KT~brDpBWx~odGU0V5=C`)${rk497<*Th#gNBXV*`O+xG0QfB4YLJhFScn+x<Z!{xNPr}R2nC9qAT1-+>mBy(_Ifv0Nv6tn_$_M?~x<=Q0O-Gb8T?u*_Wa{liVgv!rr_`lG!97eBHN%YQBikDYHb6N0X#&k(<LSazL0(JayfT3Vji|nhv^>ssjIdnhsg91Sqb%lzA(koDE#l3Q+frJ>OQKIb{D#$D*VSc14=eRhpvNFp=inES)MY5rw#yzq&cbh=!7)t&fM|7Kc_Jj19EzCtrdkGpiX?M-Zfg&<-v6cBx?Dj}u0xd)C<Ny;P7zp~TX}EA&@vGU2yo#9%^>Fs{?fz2Kpi;t~+au}14de-Lzz%}7J4ye&A;V_^a9#UIRQ^YaOCmtDvkoKKLnDv<i|J<TG6$I*wcvtE1F5H$+*J0_9xH0p0!`ACct?*&5ba92SNSLL1z8b*n$rH0z#YqM0BT9TMv>!q|x!7@ik-C^YnH*6bsFaYWLwa111dJdyo{iU=$%Lwl6W*R96(MK0N?=3)vqJtj@0fCo2E@7Kkl{u7oR*VGgUFa~3v;H5;_Z0@=ZGbU>dX>~_^RJhVTp5E?z-zx!nmfi?Fv8j&fQjh_3R^TskJV$qn}}h=b_Z-$TR*I)#VE*-f_-hsNi;O27h^2k4pPhikk;?%ObYPXb8Q6$%c9TV=Fe?=fYKai1)M4cz|_b<8|1%IGauVP1Sbp371za?lyKb1a82|lxL4@9Pnr=_U=|WzIhh)YHHjH_`ADRvcy7iu*FsDLOT+Y?Kw)PsRBjIU0ARv1EwRK?D>}kYS~(%>n~J_0gQcdIGB(>G#@%ehId0-lx(J-|vEwY<HiOO%c1y?%S!8S5|8*nCVC0&r!O4^u(ZmcMB8{W7ptj0`TK&)Wq9pcAcAPSok<Z0mXFf2i(DGmqwas!=iMqs)(%yQ8Jy^G8(~~!!Uc?=tDxPkPY8vH<^2iX&3_+UhS~UsXbN#Q?Lq|H=l^{$W(Q6rM#TN-9Q?&*g`4vL{hING@MOznCel_S7bCOW-8@+Z+ouDw>ic1+3pK#o!>VlcCh?8>abVP&L%P*%Y(<5QOS6z_kYsB{D=ExF)PB4dDW7S0Zf^x!PE6SaY*6|hlQ(~=HMoe{OE@^)eJ|PxzP{tAx3a4)XIv|HSCM8+xq=I1-)tF5j=ip0E--(l34S9*<!lwS=Jm3|WS+Ew7{$$|F1U;ViW!Z*fwt%^{mi}W%#!qmJ#ow<S>!qfB+G|c2zMjMBl@`l05?r$@3Q?+<XiNb_-$L^Is%ASeL6t+d(LhK6kn!V|t{sP(yg#Sa5i*6{6x=s5$Wgat2e2r79tJ$-I_eFDFuvaL#L()HIIVI2r^CS_GEP}7MS(DDkN>LM26EACD+B`bXXM56MrempINMfg){PzanlR-tm#zZXkV_?rS%_pQ$be=gox+>c^7_OXv6R7j`Ct!$+Ft3zDjmY8*^Y>_5He*`R6jnutxcP$9R$2!`Aea)LbTq>yHF#5gPLO^A<goBWa|&~a?>vqW&JRWjfA?S$#&vuglYO3B8CoLof|?wt7A$V;N+vTm{l-sGTRvs+Z^$WF8Z@Mte&>s!je~S#zD)SCtD+cJdjQmiW=LTnrepJn-?($+RGC`%IwQ#MFB!RznQ45Y)_f>1x2Pj*NiO#Q^x!=FZfx$jidYg*yF&m8*w{vk8p?`i}%ka`Jn|9%;a05P(}<rAGh%{P`~<uuG*?{p}-KQ^n)S3ZyVvvpQzi&m452dZKRDs=JHPFRksaiPSY%BNP`>fqf+8nvH36>srn|F>@<d=KOFL?VKSup7}-G3yh<C+o2vX&Ee+YLQiT{Qm{b0eRYNaY#cAI%tfa3z8ac(2H%#yi72+`9dbr%ax;;QXi+bpYXFv{eFL{&+eRHKZBE@5yI_Q9dCbyVz&kUCDb7{yu%(2CS{U?r{;V#aNpc1j<FG9SOggJRT*P7eKUcWd&q0S@)4Z^g=dsmFe?kkB?{=bpfk^S_lE?XS8i|Cpum%(>00s|P#v<Ri+GjGiKQpShPmNGtlo*rdXyRgVJPQ5J0iHfRc*EzP{iSkBLqXGa@t9^~T;k|ObVM5y=#9?PQDq$=9`GVq`o(jYz<vwt71<?@^SXz6uG`!kQIVjauec3(lNG8Z>c(hPk&7?gb0o`hI;gvks4DO~`3P_Oo(3)7Or0IrhDV8fStZi`m!p4J}JN@OBML)H2r0P>U-0VlaosqD!{7wRN<LNi2OKLplo{a~lS`1vH0KpxI-Ol$5*4fKvqtA0(a2xuto=3-F<A%SZn+gfnLoA=gyA9rd{V4-Cj|9B}INXOV4C#P2Ui`s^l}yREWt>&1o{*!>lahR7saU`Bsy1cJ9!&$Bin@0xrT1wrljXA7LjD6w6Orl{A4s5lGZoy_O&*=c<p6HxW4wMUQa~67ptCBM$yOid=|>k7hmxf?aZV6ug^*gGWoYlAV4k#ZI{uuM!Y6MZK2Llmj9qd%N6pLjGX%a%Lk<_}W@S6GZ_-ykBh%OdBRc2b`buX)y4xksgfhQeN>6a22Ou85;yv(L4Og@*{|tHOfTB`x5TFPCy-*JXrt8FTf$e*$q!h8lxp3Uo!M>n}(@2{vM@0a$u1SC|Q#-22wH+(>ckZV3h3J1F^Wo)^mtOv01vmmXXkLd8-(xkeU2n?yEIyw&gUJWze;?LkZ?zId>mSVKv=k_7g<jTeyMT1Z=`e9TX7^;gF1<Fx9ERWDkCormA+L)VFyxeSm5771KpE~*`E)a;f8b#Z4G088=h{5&4cf5_gUrDAMwQuQ#}&(rY`nNzEWvMUm#=w)93#n5P#~KBy<<o@)$3#F$NNBJ9}48FOr%=#Pd=$sV28rPCtg-_z{lce5EYesib?X-({72)fkRi#u}I|LdA4CgjdO%05Fz{!qp=M4i)duQyV5Qdn-MFWl{8u0Z*J*VZQk8$J<L0J53IvN>j9Z~u^$I<)Q$!;KS63dDk=Pgn>oP>lHXN?73_d(0d6G;loBOhwoE?&qomLJ_|i=fD(UrD6FJ)aG9lXxbNVfV<EYZoj7e4j@n;hkYd&nt#S7{O%8Txdpr6^new!xc?+FBPn7UpWW~h`A*)k?0PBtno8#z2DSr78ahXcdK6$XEmutpTSwvFDj9BUy{HK~Bv<CzwvO6ot~;`7aIu-khQF`>V>VKW$;jN9JKJ6Nc&G1TpcX+7VIm5l|#Q?2m^H3RM{sU`GEvN(exBpNF`#dC43v<ry`Y5fM4(0+`)DzG=`KrQVr+}R>EAJ<xhPf-^01Q$qqjFKP2#?q!9R2J~eS5&)Q-_6Cft<zdc;PQk|pO`{gtXaNuJ9in^O&dd|tJ#8GJBnJu0<4t6Kvc-bYjEYJtlSVRVgd0*dbZWJvuC;;jLVMCG@(|=?6{^Yy?EKqMIw)nI`Dh?VQbs;_=Hs}UMXgom5(5M>EbB(j4SZc7|Sc}ASTdNiI5(6iFxV~)AGq}%^EB&(`HoJp*dn@L@9ss@GuN+m6gg!oY)5y``i{BH9L=?hq&$Zxk`EwEB!1hzh&kKM)BO8+e^u1$><XiQ~G|UKL4yNy{>V#ww3=2lKl((6?=zNh4e|c?%xweKd+_%;)O1CmPQ<mcW*M=xM#gSD~CW>UREiJ`yB2KOM?fJ2h&5+55QaqTAxk<4C{j>oX%gQ*@7a(d1Rrp;~6%9HlvoD*@~f8=h4^@K~=(KNXeuTUBqHvw{@&qL)6iR^&@k!2DT4JQGy1Y8rii~6#?P`5-0hb0UQXJ`!?iZY99*n_E(-Aj;2ERe*NTzsyS~}ZK%AIMWR76h|1#tchpH`$$En|$hlHL%9%S#?G%9FTluIQ({3Q57(?b>u*&LCu!4Il5~i`@u}q?UI<>mXhc+BTNcaSyRpv~L05$oX1_~2tSa4h-%LwzO3gwgKo|5EO-O};8-Ht>YHlW-d;5<;8ur*2dlEE@@Vn0&ASI>$R1oZcil%yxcFjG3(;Csh8TaBxP&tVyHw=FbM+H*2aRuuLIcRNTL1V|1bBBAX^2cIZ1?3bdgtr!aso{9yp?p;2z<lkq}fC53|3^MFICc{lr((Gmic`Z|SaqVclA0}r|fIK(#<Zu_uoJ2vHJ@zU?82#C}V^7!>S1<Fe63&msw+FE$%i4hB8}YsA1^R&%3l>WkpyA2~Sw(FG!i2+PxSXE^3je8g)^}XzLC#M2zG|fd&&GmPD^r%zFkrGgdM7{rJVjA-%r*sjfdMGh0rg0)Eq$DZA3w_t^%@7hS%prJdocr)Vyv4r@X=zJ;2WCFEj33Yl`%($MAJhRM{`v`k1HQEAKn;<;16(Z0!+~BS{5Pg^aDUo0aW1uTIOseIWUPRIglg_3=9mwfV>yBSzW`&@WCF`-hK8)7u6TdX|aE>)>;F=0LjeE%#{6?NJ4h-pc@SGQaMWkM*?619gzYqH78UGL57cKf#<UOczsKwjB<Tm+GV@Z=9biXHAcs8*Alb3g%F8(8_$yFz=3siFgGDV!02N@N5?Y(0zt&}a_z)zS62{e!G+N~I+nS7P4teXnv94hKB~bk47~C}3btuA(ptsYhS$8|-J-?(8daEdZK+xuYvYg!m8ytlvLTzVCu7%E3e~O4Q>W@tc`%D8(Renic%elFR@Z3AMJ7>ov90k#(e}>tGpB(<YCsJUR0;}+DK!{su+v}`5(5JRLmxs<F*v!p%C}RQ^w+90QF${S8vmn!fMv)AFj#mV3JV}E6o3U0FgWlbl2V2Q2WD+Tn2c&ehYcT*UNeoJ#O33f3;bZo3-f@PHO}%tbu1Q~$ay#^qdAYr@<<jUjgzs^$)M0?!UN*skuW@u1`P!~5!l5?h9v?PSU`MyNF5o-%N!;|VDKn_0RrZ$R32o|PzNx8TrLTFpTqzJ3v;wAFrk6*d}KTvI9OWBjhM~CyOr;Bh?oZt8jnT?#O8&lUIUK^G%^-H9aM^38hmhG@1ZaHX}hbRUj8E9LUmvEd@FJJ`scYLu65Xdy}0y`Pt$MLf3>bTA8z`y`%1-3yi|AZrOo(v_?_+x^Ksep)-M0W{(SC?Yu7LrJ5`t8)v@!J_ODLV#9oKW&#P^9G1DEdKi&P;F`JvOJ$14EQrG6wL`TlU)xUU`5#JXR@h|T(`SH@VojG--dio(F9=am4;@ajs)?JJ1H&^m|u54fEiN1TO-~X(R*~u8rS#pxR>l)9~Ud&X!*wOLWa>?&mhxKK+peI-5-I3$!?`4d4$h@QYcqm=%ZukKPl9FCfj*XnyeIZI`=Xb8@gmketO4Jwm7PIjzuRA>px4iLIuUSB?u$w|1QKHw2_*~OFem~9X#dr{oCDYyx=(v;u%wl9ttOGQdYanLq7%xUwczIdKws)#+DdnneBC;pX#<9;|XE-(`bRG*9mLVyX$t2-j(wp#j!L`Y$lx@G2-Dav*_Lyqfx8qi_n-d{QgnFIof<x`%V)4PvA$54z-Q|6-UllMEP|I%fv*S%F6O^p$B+pYs1Be3+oI|9gcX^JO^P2q>VxvJmy8~dOIkbe=&izKxS53w7jD{PU3!PZ!BrZkcue|ko>X0N-2{yNsNGCcuUOr5=)Hu>7!NJ<2mBK?Uw#&+Suq$41lDTYjs!KXXeYsV{Q?2FQ@4HG>e0$vc*OW*PBU%!cAO{DkrQ_hxr@Y0Xq+Vj{`o^}k(g#cLKK`dqJDc^%nI?VZ=fqlh6dDXJY!>U|@t*g#I;QFqzf6RV%{iFGXgH4rj#k}G<7eXg{%gIXFSKvUX;EVG<zX*R4TzbQ7ymID5UUUu)p0kE2R06tj)z@<Bn-3QGx2<U;9Xwl5gD;AN<9Dp#A9JWk!<5}C@#*~*l3=OiHQrmc<gdf04sbz6cLxFQ}-<0O9aS*NT?bIfxB}e7FY|i6N{G?8D<gRr@NSa+s}gr5CfA?Nx3eM*$hjLKW=c1<{QL|w#Xi!bh~?&j(LjI2ItHp>>^H+5qU77gvHilxQ}H(+*#mVSO8GKv*39sEP07D`$DQ-;pN?nJ*r3~3a!YYZ;B&yf6?NsB!!Wo#;BovUXVggQOfQwuvncFOW|SR1O%e}+n=8lxunNv0;S&{1#*e)LR0f^aut(j({^E4-Kx@a=HlQ6PFO0dJye;9XsfoXmm<S6AtZr_Pl<$o66vwa%*KxY_^TUL(#^M2A=s9hj+jc-SJ$Uy8;qvmQh9&TO3&n*a584#&+Us$jdoELqg;&=rKm*1)54NrG^L0#$zYR_NJ8a{Q>Y1o5(AP~$@(ym3MGV;g!WafqF%!Qq}+uP6OD%QojS=jgTd0aVwI5O0a|T_SR;SQPMoq(PWYjXBv3?I%>MY5Z%Hrcql6?(ftaC}q*i)W_FbcYZwQJw(p5T|O-2*3U%Bj<-g*sh+9ztp_qVQ^YijgeY%*B;+{tJBa~#uM8M)Up%wkJ#&-qWqSBUKDnh&<&Pg#1OeAKBS^3cJekrHhkee|A7Pgp2^IcFrLK6GDK`P;h}QJsOrK}CfUK~mA6A_7FAK!^YV0wsc^LIMN`3<_W%k)Q$rAP|T$p@M+~0yMyb2a$t_3I-7jhyWSDK?MY=m;gawLWKkf5CRg2K>-jBphzm9i3FQ~0tXQeAUt>w5g>sypr{8DNB|KKq#^<Yf>0#ruhMSi-|on)W>HgBsFc}QoUHh5mn+=*ocoN%o!e!*p7X8iHmgKh%&FJWy9OP|HuBR!A9QE+-CE*xx2M0x+<fRKh#Y*+k=Qh8?+)A3PMoD$XPwd!Gw)BLjcX48(xvKq=rtR*91m@y8~aP%MZHLq^h}v<u5nc60b76bJdV|nTO0E>X^$%()ol;cA}ZCS$4L=q0i19sJXp*_f`dO0NJzRWcXNV5FI@fTx~}{dx0{8MG0`1s<yPwK`sj;^JDGD}_L6ZiG19Z}B}cqk%@)%p-?z79D<017H6D?6RIOviSN)3ldK`Aocq*GCVrR|TXa7Zri5D`bokTxTigH|rc6Cp`SA<!?Y*de`UbitdQ}>lsl_ol4+1N>@E+)iNH=JLmX?w28F&NYELA~AQZ3$O44BdLyxzf8{>!b~)k1shGy~pO>I&5^<=4RE({WYbwItO#xr_P<ac0oGn?Q~to(?Zr=-gb{7op8T~pGMki{l)!0T+@vHJlkk&?B$X3ySa9R;~EtalSV3Nt3#~dXPRywp9nso_fwd6C-H`Us2sBj#(J%}tf#%WyV|J@Vps@^`FjM3&u^VIHDpd*x~T4x15+*baPXyVU#bhuDY~OBs0+v}Xzp>G1{zp!{p#ydFE^B~w-Y^HUVBpOsoun6c`z6c7?IVpRE~uL^Xn#1A}zaX_R#j&d0Fl_6N7zSH}fo$`ekaCh2?t}$<^19Szr<20CE820Ym};6v#wEgf;JTp?Ve{B1uhO@qIWdqGIJVp`>61ld%tT(-|RDeSqQ>S4whPW8-*w5eo#AU#KLNDwVY>5F`QPKmZsTlgZ=(c{Cmn^Dyl@1VYM`3y>qUNGZ@XP>2|Epvb_$00aOK01yDN74Bv{J7GYSo7fdaF@v%NJNz&UxsXz{vu*U_a1|x~c$~vN{I7x(jd{h_&hdy?fryPg-l01A&li`HUYvsHlCqWjkyDy<ww^*Eg_|qTP>TfhZN8obJ34<Zp}g;Uh4&#qc}81i>BCD-3lx(o`kwF$3D-;`!>~s<7Zfo_Q?SFaFRN5L*HVj4E9RE|$K=(!rJAG%(C8|7xezpT>%Y}TSE>ds+?lOXNGf3qt*<^1g**{&vk}j<k;({`=nnk!DTW_#KQV*gawC_=AvUW?5lmw_TZo$hU{uARH6LL}qJV+5afpH8;7sVO0*&^JZ-^$1rN<>Fi6I(Uq4tO{kZAd#r<H3VBvO6zn15nb&lUd{yUnH}AK^&Die^=|-$;b>#X>}EKBJT0dlQ!(ySk6dJeUd<SH?MXP73|t-+ZWSXAObbitU~-)Qs_3(>juOC&#z1xHhMXa20#?osk-eZ>5uqCyG4u)2kY+swUZi-?BO*=U3jkjdlR+u8Kzkxx|O6vtgqJJX3<31e32M3TF*~*-(wokQIAc;ej)ti4IHwYyo((Hu{O%(L)FSL}!Qs_lHPxJ^`-Hi#e>0q(C-MY%tHpVy%4j%v4Y0%?`~Z=Ts*0XC;kr=C)s$DsFBcm!V4JZAM_BKCjzUA?WJk{eg03cwOKH(r*9bX(GF-M@ecb0hQ-f0$V-Gh2F@k=)=>D42JX?dzDniki+3-DoIR+o@Vf#y2rW@woK&3Xr;!)NRdxrqG-|*)OdiYb#5ssZ9_X^OY3BCg#njJ_XF|Ckznje0m$&;z^=r~3V@ka9tNl(r%jo)uwdA7FWwSJo5Guc;hvk;yrAj>j1dQFJzb&br^K~Xil(iQ;4nmu(nZbvT09o1_MW9D<d%`kxvBHZEW1TNj|jsEINismdPraQUeP;{cYI2)G4f-Qr6U=cqvB;eRpuDE5)XQ+azoj+iOzrBmoP%AhU1*#OZb0%4WEn04h{-Lw}5--K7fhr7Cy^_o}5ZEfG~m8+5bc|fHi^2m8jtVrfiZqQ3QY^N3_RNSMt)Yz2lQL_dgh(@`bK@M)<JD?t(AcSO=m}C6ZbY7<mznliREUG}2nwjf&+S;fJD#kJchS@D?iUvXJKt#C^oG?(@Fk+FD(>I|gL;97k;k#AFZ{Cup0KovCacAsDxO2cn^dal+!Lj}mgh+@GFZO&Wl)r1H^YeZYKvohu+BYquT%=gTKC2>eg2pOu{=p4p-j@d-HVrkU(lU{P{?vYqSiC2WI6;G={!4Vy#XdX@f(Yu~Y6P4j#3%EFTrnPpWe!VT1P9tL?2v9Wi_1<2)s?`CP*hZdf2RK*az(Z&WWE1IobsW<5Vex}cXh%tA{h(;R6*{dw^Z_uDlzP^9>YMjvo16bg#j+ba(;s*#;*lq4(WP!<hzJ8MY4Y9Y&&=^I{hFAHS6M$%DN&QPyN+hm`x%R+^O{r@B+~YmrAQ)0uBFSUKa7gacpIj(@^fbNVgu**hl?E9DdS$D__=Xp%EDiu}*xbeCq3Vl8Gru@0ZHbd}xc4vKF?>o?fS#y9F=Rn>x<mVYvm^SP*Md`4mc@&>Yv{9_rT@gDN85cMsFINua|s{>y+`rHJ5Q+tgz#ZFa)=l-N;T%rHFgbWcKA(O`ONn{B>bg$iS^D}{fXi%A+q^}^;O_IayW$qr<Ad60x%=>4<wwhydDd0sOQ#=na|`C8HD0X6$UlF@B*e+&a}b<80!E7FOy9YTl~`lQ@RuQ@;P91Zs$5vtzqL~CguBnAB^XPIgn344Hw^EmNpF`(xLoW0EiR=+m3gd*aoPxUv>ZOi3~jf+30uTGjJF<mFRV7F&f62S1?PU``5^u#jlaV>b0;-f3|`dg0Q^{{#{VsY368OquR~#+hc)!T`}Hdo1OK4#z=vR@WHDjOJT{cw`Xjjf_JV$+bu`mJ%(!ccTA$azc)BT&0b@=S1K53$)6EhtQL!fOqSj9WA0#fRHOOu&D#1xpO+;BuGD#C*(BWU8MVM*y@^dhh^yYKkw#qLog;cWD_@7vjB1g8b<qHe<?;V2qdN^z5mJHL*@b88y8JN2cLDlSTcWMh+5Q>`W|&r{TmU2tEHu^sfZNIQ%fis|2}Bb2zifv9KIVH;DR`3M_h7BW8b}V@w$8(mq%8cze;F5&!97KKjAcav=36wEc$y-7`0($@p(}u!VgoS}`G88?9=~bdB$Gk4dDr<4tzXt7&NJyuXCBF(_ynHJMJu*hw2`y`_>gUe(I>FO>o3?;0CYfr?8CG5+91E{91=%AJ4Q-pxnDoX&EAlRC++b0I-~|W$&#n2jE%{iOxby@jS3R%7e3@Apw8PQ&?-;uKB~N71^^{nv6&}=H&ubtg82m37K5hPL+Q<JaTTp#SAU2<iBFcCq0+Nl1O>4>G;cJ+DBJse(I~DDa3Aa;(_rjTqxF+ruQn|_+&mShjq@L>{F`G0;$#I;Vs}=FXk>YYIeCTEE_C3@#5CP*x@IPfesBhh{P)yJ&>ewA6WjTUuW~AB8dBhHlDqkok1~f!hWXj7==9%{9G?;$$(3!g;w-<EYHePtagQ#_e2sL!O#h=V--YxBJ6~uor8seHrbhYI^fKBr$x#uHT+FWYd{`J$#x4k>hi9wv@qA~JG9xW8xnz*Ekj#PtN(l`Q2N*DBD97w&1GFo6Y_DU=SWh0j#xjpLNYGH+$j;CTlgb&AO$mK{LY_cqeYZMeZ%`?nV<d+f5S4p!Rmb}QbX(fA$hM+pGeqQ+P@rv0jjh_8?Otv!?-6@^BIxni{~SL*B7Q$AhaA)%HU`5H1id%(XUDvaSF*KIDP*j+O%bIN)Y=O&z(r9J$st9vYSdX!h7U%({)7gIxx9I`iO9b-TRMOgL;LVrvO2-f8p1@IpPAm_AZd&W_a<$F=)*Rs3H}s|JoB$Q#q1K$FWEPchM?M)-2MeyNocDjm!{q?!+?Q=7XesZg)(njHC!OWWr<}qVH_Hwfd7pJaxHQ`3A<5Js*y+2-O~KL8`Lb7UW-CpI_AVbrgo&_3l#+U&L10(rZ0eoy}3Zbt|tt@$z)YhCb!XRBX<5(Ta7~J^BQ1viIJ?|u%fPxHK!hFk}#LJ!K*D66k>XgS1_DII)B$dM-5Y0_?>KVVqrYO&G6djyKd}|^N9n*0pBFd8U4eBDWeu|tnyLOeh87f_v`R9)GIigsdrgaqKTSn&2J_a4>)b1FdR8I)`2FSSzy?U!X<hepAHHgc$HA+D<G$l=QI?}vSihUab4uXF<dU;R*RF_PyLK!W+^U9_wQd5<E-ed2d(7NLMbZc0$gy9?s1m}t<UXR>}zp%xP}CEuUCD#hbt)RyNytIeNvIIDJ_YGa+(8gH0?Fv(Vxf#c}J$_xJ<w{Q}zyY_WBDS#^{~`U$Uso)DrKw8hs442k;pnUY<bGlWuy%BdG(Y3~rcD1uzVsSgBX%`i?=(s&7abG&fS?Opz2|`hAJTxrn5y?(FP<cnC;ia<s_f9~=Pit25vUrMQCX@|FbzG%8yiDnevoE<aC)(ZoU#Y5tl11>um(m_X9n>k>gplhAo9iCWa|E^FA9?p(1{20}V7E(fn3)nNfR67$S`B)EaF%DtbYxyS@m4UPq_AdD5s``4e`(~RPsL75bmnmQT^7lDFDm8Z>lB}nvjb^$>cdI4|SSrwuGMN8!&(rQh;i!B9e+of{6Ys12wC7`l{o!y$s{oULBN0y?kJJzE4I3XUpy^p=_?90amdLYFMh3c4H8@aardcHB^`f)&5A(4xv1ArU_WrSkCcrvw;{zQ@(vRdYIz4BhgVqu@SY~8}IO4yTMZ0*PSe36g>{!ju0FaCg%7%;HIcksGLI1ZB%&PoF3v>)#Z;s(as?<Cdw(bE#(NzfaVIpXN;>0y>roB`?<ruT3GMx0AKd_-yvqaQEM8b|FGCKRqq(nN~ZE{Cp>%r>9D3ZPHtvWwAdadkx+UzAfjr=RiVocA50EA7}E6}Vt_aUV7Oy(opnY1k}F+E%KgZ0Xl+<(WU#XY>6GgTpgX1;W&1*ArlejSbI%sebUl=dR^?g~WxC^sA_>BJM|<4O&LXkAYEGKfp8y#)HybCt5stuBWo4M}x9+@ZUF<pyQ^q1(Zvq{Qt`hkRvY%#i*||(1khGC9Ijc6%oF~WSZ3g4cYOI?XRZS@q1uQ9wjubk_Vi6Up6aNP!?|`Cxog{R8mauf$;pBOd>+EF9QrHizVxh#r)#nA9=tp1<_jhv<N6VguzGYe!r2z3A$Z_+?$q?l}mkZ^@OE&h)MYv5Xd6~SA)WH{Ae_(mQ|G*8?aslJ;VnTu+=^qvyqcblXwo3Yn=ql7)XFI3k1b**ITB+5Dz~HE9R)>p4UDmW9ti+Gq#dN?<ePRF+RLoCy<EfXkHSf358K1_%Zuqv-p6l2J$0>Qdw%ZnR}wC_5di%W!vkIQ_@irnDyB^@kF{AF0)CcBBj>#FIX<ZZU6s5_pEms2e_LRzw=)cCS^{}0sjqcTG0L$;8!-<cGO*H%GJ#l3{_+d2gtkTNqMV@kE_GV_ZGn;w#5l~OHZHq9wH~dt}En-fN8Tq@L~$+AK6&%IVYXupQwy&QOS6svukH%ox^xulIzTh2k5H3Jk|BQRn#XFqizQK7q`xcY%D_9+C6Bm=-LyP{+P2E12YQ!ArItq#xBkcOS}>?^N@iOnn|-YersCvh9x-$47`U2k-n4ZbY$IezwgXR%Hc}~HD!F|;GSLVrcOtd7<?t*OTE%@lJH6Qfm_&Hi^PwlXdD{&<D3Ni<iF84z=Jun5^=+1Lr+EG(80{YZRha}G1X@>-0M86At$(z!w4d%Y4}?c2-G&BVJ*yxW?TIv9hNo}7Gw44+%1DDfzpP-F(wN49D@hV7w6NPxN^lt{P%&6rbNEVrHq+%=3F~>!$@y~?3U08%!Uv!A@wEk@G8wIbRITSdX?=RgNupP#SEoWja942s9ha_;j1l;ojsT&p9h2u7_raKI%~6HMwmKDQf|I-n4+J7?|=hB)ydwgiaBedykSLzExw`-t17~J1g7>1CJ697Qv(Vi(8zbiZ0<ip2aa2A$?owA1!pr0M;^^qLuQtxh*9AvRdG71B)Rg<&p;QSJtTyqX#J8BK3ul0HaD|mz^vi)uyT<&VD%oOE+;ehM@VCO*EGDyPckXY2%C}G%qd3!R$OX57783LI4O8>LOeEkp<1IRZq2DSxi+*U{~ZN&ARSHcFYndXYUT#1ZMep%%+bGcz6<_<EJp3lSVnwKlM`DsBP2^h@H2R0={INa!c&0Nk$_N9G!FE(ak)H7n0SPmZrEr}X|z|_+VRbuKv-&QqX3fG`IdWjZ&WL=hvtnjhn4EFk_|NKmreH-N=7hHs_AiP=jhSs&~JG1{^Zlm+G9XU<E}ZENkQVBGu#SyH~g#n@zwp}Hj>NiTAjc&4pWSJlJkwxo;91V3BCZZA-Spx`JI6<+-Acy7mZ*UP;4VO4WPy7xVaseVY)>r&dp|d-3Z(DKHdwxvGM;#41`nSVPz7@G9eJI$p({T;;+3aCjOv0|EKPD=fv(A(<mgb;8<M65#QZ~*X#~D=TL!qDH42!zE>Y1GQ1$VLzEZc<2)Bl#wV@HlDI4KBVZ@DfG&N+8o=l9>^Y6Rd1-!;v!#CC3=@%i!~gOMo=nZd=d0pobrQw}<Kxr~H86XO>O{j5saY{W#fiTxAR5aFE|it1N_U8jbnzZc75C7%MDVfFxd2;=7md3H!y2Wuns0n(oRE28Tywe&GC0Uth!NJWi%}1UmXEu&h~Bjg<QA1Vn<7mf8@0#_UMinAXze4zDb)KV)*-;w3ltfT!#)vX)<Jf4$iIcC<O%$Qt~@aJNgbdc{arPxy1*&^d67UI<D4f{{H)DUH;9(IoA`6F6LqkAu6askfFO*oI<Gybn-&47#WUpg;@;8;ara*$H)U632Vrp0$+<lx4xi*aKu%Y^iDUpM1y^fy8xZiomM>9<@CcUO2W;tT8jz+dtng9<`-%1<xTneiw!;mF^1>wVScZInBoIxiFE*p8#37JK?s*}+%mn#Y%aW%e15*5z-Q8G}goDpW8tdy?{(K3-T6F?u8Q^10HHIQK>DZmBv3#3;dYb`de;rmIM{hlJ3lG8lEi21VAfva$G~{JD0qF5;!5QAbOWp|V(Nj_r3O$J%)gZYjZ9*iv^S5x*{BKC+rcv4J<!s1Vh%I>3llh<NAPLKrgzpjJd+ft~E>Ox@gFENn+rR@L516fl>p;y<=7g*-*i!^7ZLby?1EU8bY{zf4k&zGY4aWk!fpgM7zEHGk{Oz3ku<;=Kj`T&`<EX8RzL~O7`|1LOyoQ+dR)<207<399m?h(q&xQ!KU^0Tk6duqf2ZO>bZ72Zrc@ga+%q0D~V=lOl2Em32^-e7WuLVC+nQ|vx?eERFnasE>s73a@w-afTQde;z)r;m(p@zJWjWRL^S#!lNwvRgn==0!a`c_ql>?gVsR!T$PwSv5^wttiP-<Dqi%zAzhwFs)e(Rq`N-EI&)MQs!4?qU+jkI3Y^{x`{ELW4Mj4cm4YRrfJ_kjf8pnQq1?3TARC7)~5O2UT#2L3&c5Vwblj1cN*q;)i-mJC&0=g#buD$q#U$eGi}D!mU!1=BGjZM!e4=&~mWn;=WZ7+2FFLedA%FX;dCbCM069qhMX@wxosT0*B7G?dtNEG%zGy1jCx;1h1&Mnt*#HCm%0?$&K2^cw679<5%;*sUc5`u>n04V-3XVj8WrsEV^~&14frzv8$|I@tO1p^IJf88{=j#z}k~G!6wFr4PlNTp%HBskiaJvYV0I`*%EP5yy|DEsjv}qv6A}_sKtRI9NS7reCg`2VTvm&bB%O7x83x$!0-3{tw98I#XsK0@c0K;!Hv|nr+yEL*uxlBB1xz!*^Td|oQ8#XVeiAU*<yDsXj|PU);Bg&$bmvN8Y=q(m><!Az!hp{qngacT1%)AC{6!dxMs;x94B7qyQS{7CGkWWr;XL)Vt%5%=k(Ne0!Ap+TIR!TPV-0@C#|GqzMruCE7i$_gafQm^x66gD46#mf`$unMvTE|9s`?fEjoQ-3Nji;0_204RpsP0HWo8iD0Dx<mPASSWi&c50J{e~NPWRr^vx-6<sFR(!Bs=bFRqtao$g8=6zCYKeDIjH*n~jnrmD&+G%6>+3ldK~jaLDS>c*L3mk6`GbxJ1poSwsZ<==^ooFoeiN(mLyg7ZUZ;weU5$nS20ct*V6*)8<oP2_G6_(TGNH$A3|9`1=bDj?iKj<gEVSC{%?AH?km#1iU&!0B*aH%Wo=z>nxVDiAXz-i%LDq75iLwrjr{jqEK{eCa>JQ6RG#rbeVDRFvP8p^d7m&<I>;6tzx%sVcMjyPLp^2@q(tSm#FCQM?a499#97JC2$>ilmLu;rN+@D1)82(3Oa~qP3(x;T!K56s^fbAG%xu2(3j(mAQ5?h1nzA>!^6j(3(K^8k>yscm@%YRc}Pc&EhDw^5V+Js<}Dir!zvB9|P!)&9wgt>%uZH;bdjG8|jd(uYe%UTfx8A+O^7HCIoa<fI`y>sIn@RBytJ4u(HS9Abkucx*<(`NT29x5?--m$wKs*27Lem@DK1De*odcOIMrS`vHi$g2G&;vSco(0A+e$dNtkae9oIq^R&zW$_HqJpsEP#SvlN&sLstF+}sOI3tzz$($9Yd)4{3|M7x|P;1*&fczb;1N6~3}o`|_E`oIdtCFewb%;^9STj*CS3|c4ZM}bZVe2^GLtWCSUecS#D0@Zb_%F0pbZ+^n)DYtIfHTpmWG*N>LYoR;LhaHp7htCAI_cwr>UI^rSDi%!c_tqlJOR^IX7<A7)VuRCT21pjzD5{nkmW+)f<xLiDk4u*4_u9v(AHB`V8^?w%C=^aT98J~DV%k2m2H}VzBJN8Ol~0l8MS)#`^d_5qCXd>6%&<gD#}27hTNrE8FdZEOc{BoKih{z)<C(~E5g72tMe~H<tSymGq={|DhfP~%<udjEEBQ+^2$IJcO~Jf$+1G3H(z&o&`q{1DBvRS24p$ZyR-IcXs#*S<j1X7&ZUAn;eSry}nYBK>7a`4{x?a@+)Gw!I1POtdB%phZwim4!xmjSi^IX3MnaFt_1(!r_bBV%@m9kJxF#v6Y+Q%8$RORj4as7zqEGEg-qj7!&eA8(gKv%Gp$t>h3gtcyMr+=HH%jnKS^obQQ&Wth+9yta#U^i8#eiRJ+t`W`}UY8?6z=ekKs!3Ct#(3ec5m3@5po`X~=80ptV%ypyANyD_ZAPy+N-|!j_~;`#^AYQ;xYfQFA;5(@4Vjd9M2B6`!exXmRwYYUFd|m;iAdI27*!d%s&0tuC$)wA_YcMR!b>`VK-@oohm>e9<^Whf+}7IAL~XXJ3y4A;=YLM0ll=p!R54z{CotSQ8-IDGCD}EUYG+_Nrtx5}2ezDgox%112f#R62B<)cqJxmYnS%KYQD-lQbaRRf@<1vqqy80i4Hrj^qh330RZqKT1MiKh=w85Qgov=h;_^_lc`L5e%&5k!Q>Zp%(^Vrxqh5kHNhhV9R(t7(>5_MoB@Y0c^#%D&J#YBfVu+<WSE;KC+N_@#SrW;lXTf~@fPesMp!Y35U>Q=<k);4!2>1s<qplC?6Y<G;&J`epC(A>=&L88^ksP#92qarc`nAmD$IK;~X<)?;d{1zaSGc9c7<Dz%>T3TH3v*I|k68pg<l|BSidTDQ#4ewV4hJ&Uo$Pkmw%#A&wPib2VyfIJCEVf*i!d;CG-BxgTRv2I$vz1*d!#;wQ3<a4Zt#<HjvQDL>F+C7zLKPkaV*vj>)ix-C}dDRvhFR=FyO?&SikpRPk(BlEq(g#t(}pVjW|Xn!gZX^07`ub(H^m;Fv#GDN-zb}l;*{au*R_Dgi<MV8dF`)K)<SwLy16`$ifd;8CR<f-szCe;+97lHsq?IB_By0>{@ekC64T`yJTd~C`PrByzj>Jcp9tstqBhG!f-|njdtW^Dxd<XTl@Q;;ms^QQD$*Vo!|ih{VQPkD)&H}G^(9(65G@;r29qbkrpHM4ddI5dX+3za#bkEH*WO3P&dqb+a#SfLZ*|NE7S?_mkU=IRd_;ixvcU$f@gwSbyE2a?ffh&G^bRJIK0tQc)OctJ6T1zfdeBmaOeiBDuxVRf)WNKcPbSHuaCB}eAyU!=PhK84^9k>J{(RtO8L#^6Az<u!=I6>=ShJkawcZQy`nT$Lt=P`vyZD|?GVV3rXi7)1X)bxXoqw)k}3nU2Y|Hbr3WlwB+PfTSz3?iWS74mz(75jQ@K%s_0y>6Zk48;9$nQgmT9V1ql_-1#TxF~TffSkV=|N?i4oaWIw!w)NTaukZb*j4hl1U&B+m{A%IGatk3cR>aUFK@-ckyZVNM+XUuPnQoL;phoUZacAx+J}mk4P2&?mi-)-ky%BTD}GMOs~tQiui#(A)_S;n+_eJJV)3-VtR`JYhVVda7oejs-nuaK3RRCt^WvKnFf#m+|1M$X7EjDJbwECW1u7Leg{A3a9TW?g;MJF<trK9d0Fp<KX{pzX{na`-wcRvLu)a2*e1!!a}_eZ{*fU@t49AZoNK_u)qYk=?do7KLbffciW8LE=x2b(zfpwB$m9x$h<{9FMbV28b};X=Dt~E?V4RI@%<vFv`eIj`@<3W{iSKL>^=<gD-C1k$ci&Oz!h^O4BjUPPYHxRpKB9m<%6`HvZCDXc};>EpfYhZY=P{pQVmBMh*woBO?aHAetk@A0~$zM2|S)(n7k$%<v&(`%!kcSG7EWLE+V@~2i{tvUO<MZf9}>K&Ec9#1}sS>#GNd1fwtXn)mX_Sn2%tH%u{<onw(xT4s@>H)Q8B+Tm7@p4zpD!SgC%w*;@UjV4kKqH1it*JQh_SzI9@KV9}mo(ox1#Dm*_wsvFj;#dVs7?d8SB&oE_vuXhZl947(JG?Y=?@%Vz{-#2g~U_XDe$iR{ZfE4~zP)ju25)?7JzS2`RZjRIQ<`OLzV>Gt=&a%BA2xH1h`junUU`A*n_8R%m@`U@ER70qNC>DFCiEMUoPYB{!*Sxhv*%QZl>jaC1O?-7{9gB~WnM$>`c!$ok8{=B3NP&D__^N~5mj@P20&mXu1BaMp<z&7xVQ~zkjLkzFq+<|w=QU5_^pvnI5n*6$RYoXRsrN^Yg;pe4HlmIlqwy(7k1NALm=|`Slu%!VQHPhzK`OKZf}G2!iV{-h3%C$;TIv=*?kAw`4dyV-)tk0dsHfCv>iCdRrQLUHhkpDgkw~R^xr^=J)+u!pZ3X4U7^DyZiMC@6Q^hS(dFW_A82Z?-4*TYL$o`Y$neGP9W2Kfw-okorVwg4_!`3N*Y~PU7szGOQdtRYzoKcax+ILnt+7z`N?ho+gMLXYi)Mb5GK;9ft;3?v+>oNfd>3<V2^2B<Qx45-t8ZljVmH_Js4eYS9kJ?Fj9bE0p$r~%m+%9g|o)?1cexfj`Mu@5&&UiI^ng&{zwv>_bO^n8sPJvKf4kkDcs`VtK;V^WB^+A%rLC~@2#8)JmQd=`YHtS#^zUJ3TH;N|%)AA(8Beh)yu!OjJGM!^~_x(U>s8T*fL737{hE9eChfBR(+_N|zM_k8pko11a1}0*<M}YC(%2DwkJViJi@Ud^2^FtH@a7(@bnwSFG*ejpEiGixS$~hF+>5mMt7)UajfzPA4@QCgSKF;44&RqM7N4aG+G&<_u2-mrksv0c{J?PA9A|kvh;!<~@eX`Q!4Ks$mbvUgr^;f#!=*@c+y_&q%i!&))efZ>BpW&O91Ytb}>C#k=&fmi+ROY0{+YB`TT!pBLa%itC>#xm1m{6|+rgyJ@LFd>E*1(St;hLF8uwi3g-oL9X0tBWv!qDT$&HeOH{pbb<m#s-$*F1SBcz^SKvk!}P1$or#+V0P5of&Ipu(Y>v%=0?gN|<Ja;>TFW_%I7AU8Y<=vaV2?x@Gxk7c^N{dv<0V8OZR7^UHVP5=%dpU*iZ4B#}v-pzd|cuVbsh5AYfrNxFwBKTbotf989ws83UE>$F=Awu~+fUBjR>v!!nnvWYplN4(H}Fc04o{9kcV`M=UFCl=2(%+_ZCk4^_8;2Xd1iZIjEajnoGIoRFp{aA70npQk5LE^P?wh3+~Tgve|9vDh7qb#PGduvhi$BP`u*!S7GRYx8*tm&k(dLggWU*Ye)=mc&OLkjqYO;M<2y1A%;j`ZF-28KAK5P=G!k6rJRtid%O49gO|93YVt1fXu)0|)!;2cTym5U0;G?P|SfrbUlWBA#8m?355qNL-omX`6qzZL&<zZCgZIm4L}ss9tTinUOCv3sBRs!wZ)etN`C~H%y2#@kcJ}LBjyuHzY?CQ8c=u3{8uX59ytVGgLcBi-Rj9w9lbOk9HCg-DnJaYW8=kTq-<<<cJSJ5Z)cSfKV=>P?L*#?%7(wWL~nmfqg5N)R`muNe;l|+qf<joWvwB9wcb_%c9d^n9}uZ?icuZt%eXIPTCmDq(2~GKDPr4VtK46ZKGRRg{C*9pED&3Ue1`$sqF3P9|R8r`KealPsyujZ7K&%9A9IUZs##&h|h-)fCh@fK%99XK0Y1qvYSWv_%`?{Z1{dVtv}m3C}?-~u-p}y-RNH2F!CuL^nBqCPYa~v%Qj2RAGy`RlI%jZ2u0vAE)#QT`jkqM4Qp$)uhnR^`x3N<W?Q4;RXV|_j|b<CPQw!|!x||^qGZzYNsYkP&;b-nCIyI+bmx`HL#REi6oOP<#WAKY&7|G*G_<B>0-{B&3BI&SBS%ftVBK3KZt38k{34tf!8#HVq(;1=&`df&da)u^nRtwkP@Zb-AZ(qrIkcaYmbxo8qI|oeX4TaFh{e$DJpoO={SL4NWj-ef@Wg&nOc+*7+d(5`k{E?6rP4IrZlHw%${)21{JXyqVxxe|WV|lyjcotOsN=t-w7htno`oLl>IDDIms<dJSX%)JVeg?NWcGA!umg+w5Uv4Sk6IV?DM%a3yA5wN<(n2#)xMlDar&-VTua$&CAXiZqRLp_nU*mofskhhS6V;15rZa+guRd`m=+KqCLge6nADO5+G~kh|1{*&RE%$ZT8+RYk0hV}Y^N06)9X_B920)N(Ud`n1lZ!dGvy5{5PMNEOxu>%ji*Csq~=~)V_Xu`uK%|EW-i)-VMx=E-w5WV&224r1S{4}qn(>{Z!%1{EK3^_m8|U=u94iK!rcu2^DYKaA8P>635y?2Z7!BL_2coMe@vwg#ph!ADa4#E{8zYJL>XXi4+`|7V-Tc@F)2ODj&mc*yYpZ^?bzWOwsm&+(e+$|P8{9*39ocS+Qt_u78Xo55sHBFRh)P%8og|}x(>}tv$^(^1{2i$6M>(p1ZajSF?eU!N3!_MAY}nHNM(HOhU8D%4K5W_dL+jg*&C$s|46n0*D$19M9daB)C@Lh3nB&t^F~l;s9prg<aVJ$wo?P4L~>1F>jreIVgLh{0hc!PB)ITs!&EQ_EE=AfMw(1f*ixr7ihPWK&-f&Z4Et@VTqFl~=eyPdMSHIZI+;ysEMH`XU;HM!;(a>h^tQqmSDwFS*F|Ia;LajhLfCAV$THfaM#lUHKGPNamSeyt*#o!8l#FQ6cLt)v!=*uwP_Y33$CnGa7|=Sw51;=_BsbRkLJ10-2MRgKP^Es2d-&S<xkA)yeorAvQ_-z&OcIpb-u*$_sLvqf^fVeNm#zNDk+ElcxX-42xTB)Y7kF9U<u^7bqf*DF$5cZ(BM*UqWVqn4!=QaM=yTiOJ3ciJZkiohw#e~KbmTc1e|S<fi|9e_<4afiqJY)QNGYuthB{|X$UV(*O31ckgJ76ZSXV|-WeY$$y;R<WMW3s*RlD5M@CF39o|F`2?7zMA*1upbmqVXhqsK7+j7Io@B+sET1waKRPNfKzRfh+-_UU)3I2Mzne=S$2^mD?TAN;YbDkp%PO#0j73kqL5poL=<+Jy;QZ}QabghDhw-j0Te@{REsw}P6BKqi-*nT;rQ2@S<BXEv9TBebl{k${R2yvQ|FQHvupC?M9hJN7V;T~S!?zKD;SRGw!(SfDJVJqko0$pm4b<3J$dzjMF50)(bWI*I(dh2q}JSDA)>R;)o5c`DEtI*@CWPI{ugfOG>CqIifpQm<6Fg8qj#Y}HK*sEewX8r^hpF;H=A9bz}(>U(?PeA=a~XGGX&)f{Mwwdf_+5BeMIKtf^+))9EEJkmzYKMvMbT%R;o{*68Ljz^oC58p6Uy`=n1_^Map<@k=lSF$)??;K*W`H7XFH{wTn_>ck&Sa({O^zHr>9%KSbK`z(ToM9qT1k@uP6QXRbkJF0_>ac90wxCAte5;7>I%7or3;fm1*7PK8Gv|q*DJ=}~ZnHrAe8v%y?7t(bN7S<CV}^))@<lhYKwl_`SATuZ+VUlr^cYU>)?y2hUgDgU?K2MvBZ*o?#y=?Si{_jmZdFqhJF@soib^16<fx!=#c|=+9uJr?77F=T_zlaZ<_OZ1^b*Bi)<Gd5a-~e_=9Ir`<sF7qIjfU><7^W5GI)x#g#HIA;@VmIyBN?aFfEWn)iaIIATl)edV|L*6Rd1hkR_y20`ZR@hYclGreHsOGia_J%egDpY60DM4FfYr(-TROA()0i4YgI>wp;^II93Qcj3Y}pBPdOr&g4OzCA^H3JMLjti4uB5zfQK5xhqRhTKdN<i&5y#V?BerWg44ztOsovB<zxrRZb8Lpz;K8+5U7y0ricylfc6oqf0x>XErZ`Trq1;kT2k;VUFj9xa-Xq<=hbkbvMxlIzPBL@hFRN6lGq<(qKD7e7=Tl<wrQvLx@3%T%>_5pR85fX7ZE>ebQO)PmNLJ)MW1MR2a9G=3t$=L8)Nw>Vv<&(Mzfr*tqDxH@zHZ6?)+$Z`PdFtRb{t4b_MtmmRebnClk;Xp12*e2EC4kBUq?I3<*x$QY^z*%7sPUeiB<E7)%NsgxxtHFulVid5dC52BIa>jU$M)$QQ0A&e#+t#l#HV@dS0tqD;;##9n(nW=)B8p!E_kLK7&<dbte`KX~yZjG|i5fzRHm6ELlQM}Ibk3}uBZq$_79!853RK8NkC;<v}Q)a`B1S4V8?H<G!FhxXuf&WEXQm<(i|4XPb3eGXbjImn=V^<`wG4bp;+ht}A_q<HW-({HInB)iwhKRDS>xEU7BoPyt-;pyT@$!$X>b0A&cJ_K40Vq7GuFv;nHg9^SHFw8J?0}c}YXg5%W&@EHBbF5k$s|<rzRX@%fd^C5f`U#}*~QeJ-(t`M&4cw)f#${s<emgNi1f!jjyHfi1!;Hjr_Ie^w?*JGX;9;yD6N0*%x5n@3u~o7iB;eD$-@S_k!nqOSkC_qqbje@p^fuJvc-DOLMTu-JP{Af3!1|&th&-E((-NAIjoc~78UJXGcjDF+R$d<=i8r+rQ~%o%mC~VN;bABVPXQ%rWI)+oB(ex0f1Xua~D$ORGaJ<Ip^rfbo<|*KWT_;Bvas6%B49%!|t*Xrk;9z0FgA0j5bPhUFg?NQ8mL;SD2o{IX4qaI%(CIAvarM9ZYq?sz?T{+7XJ@m2~SSX<ASjQ%~&5X$09N%xX?evI1@Bg&W80yNoK#9PG;{9Z*6;F#v1D6@{KTD(8ApBi>|V{mvrGFTGeR^kj07IK;a~8X&ugLS1~j9`pvU&mb~GzQu-Nai!kUFhHp^T%kU6HZ)l!KVqsO2i;@lwEjK#0tG*u8O54w#Kii}66)7<&w#9>tOEvuo{20|IvafGsXrd}*f&aQ<A-brW6R6Gz|Zm0D5_%N8jx{$y|mk*mvGRRFxsEs-&|+|<RuY2sPg??I{5QD|7$t<<&Pqvm0j7j`9C8IBqqx3c~!k(KuH7QV5BvhBeMGF2jKVLCT=!jn-2t}RC6slReAw0T79VC@upyM{=-2RI4_-lM|<cX`=^H24qaoFZam&!IHOr2XPGb0Y_J8GQ}*iE?+#_)qyZDZcoU0QItw?A-#|(KPd8kcaB$Ae!UANZ$5-H1p@CjslTvwpXCS&73w5cEKjb2YbqEu4)Saf7m)(L6^&IrI{I1`A!xCZz+DtDzOu`XQVutMVG#nDT!N&>}K_UckOADA$c|#CTQ;QmfUC*7hrFdL5!%SP^2evQl6i0+A$pvYxru)eOz*oulB!Vn-fVCQ`sy6ENqqU)i#265bmwk?MMUP%rR%l46_@Cqbvs+|ybc8-Oc1({K71b(tOvMRkCmTM&T3qKYHxLNBWmm%)%d0k56ss(8z`&|eey{EHDj;R0G<I~mQe!klp;|T2`4dP>z0XZFU|vFYypYvD*)p*`=x@<YUOgl2;mGKj<~S&0vkR~r(Unb^!$hujkGcO{0`_|L>Fr<xsz(hk2X@WT4Y24Pl;k7`Lml|dz#<Wp`VYq~$DqU$G*O8j%KX#~8Z@)VAex@urAmm9yMEXM4M5D>Liy?msqiT9HRKeHznUchS4_U8*Xv|~XAXyt#~#s^z-rU|9wz$7*wq@9&5Z?>`lcMf%Xm+yRKCUN#xYJZ3D`>Z_)zDaykxcovH%<z4rTj5#q3(}!2ot<(x(u0Z&2k=BI{h@x#2!g^FLB#%ydAS)cqq1?*BEq$yhaxYkux#fwQ!l>UxY9GujD;bjvT^pK&B(>tu&eCl6^d(tdks<pqs!_KY7Y$1r3F{@ULP5GSYItLsumLA>t<G_l9nOYTu8;TnO>`a9{rxE`k3TM+kFK0x;aPzd~HM-XB`iWB-Me{Z1Cg8d2wr{^Jt8$+jLq>F{eGjAhVIkUh#wL%jY%CWhNyeAl4tk)vJY>k$siQx6wj$5O8WDF47yz|0UoYj3*c9U&CPKL@26Vt$b<11hhK=M5UM+C^Rt#TD5zBxi3B(emcT-D9Rg<ysN621x{2ZZ6|FU>&Z)lb>_`rgcRfEHCqy<sOZ$^>iFfxHAC@~*<$H><IINwtVI=0ZHl=zxLKa28mKh^tHSVj@JXLB|ZS8SJ4C9Rh`<aVC*Vhb!Rqr$HTldOcq+jGE&~u1^jERikB+O8oYX{#R;U6=Fufh8L7p5g7gYZ}NVNKT^>8A`yvz{wr&+0LTCecZI<??Z}LP*Z+%JoWkBPi+O)utBZD<!3BN!Tug}a>OMYcmYZ@mAc~O|5E_N4E-EVwg(sS+o$g<QOfO(b;A4-L=s%9w;`21l_@~YdZWEra*pkkA^&ltM8^X>s%$+s3`7QGH8V8O{5Od#XWC{Y#tTa~jbqS>xaE$CJ>H!RhdtV;yQX)yr+_wte386A_EYz~dnnn)6tKPHYhX#WFtR<JKALl#MmdkMkxoGb6Y~0qCUJJ;tBfhK4R+{9(f_>CQV-3s2yzmY@#vViliH_27KCPG7K~<Np)5;0Jhd!b^nCHcO9R&j(Yy01!&(rb^=MYM#$P4T{C2NB@#Uy1D0`v}jz`7BH{%$q}^}NoxY~JYJe=Qp+ptptlf=kdaCk3h>ru+Bx3#e!Zvta~{?F7R!1W3vbtdOzl<j=x2kep8sV{!!T8QTO^ubnI$$q#je+K9baMnjHBR#Pzi*r$h?L$4~IXJ2IA{IO7zfoVZ-b8s0SM~gMz0U3p17a-_eYKF-%DBFh5Wgbkbo-M!(9R;jrVeux=lm9~n0j!gd>DB646op%~XC(BJK(0pyV*wX4t^$0Q1lqcNN;UvbL~Z>4x=SCz1#K+`tHZKkY9Sv&ryIy%gAFz;?!f={7y0g;Qc4-oy=h5}1<n8e(0?caS_Gg3a0JhBdP@;d_BO*t@T6Z<{nXj^y?*=ZT3drmo8tjd^@oxMc|BjRZ&4}#VDkS`oCAappRGc0;XZ#$A-gMm%+0h}HFI5C;s?{V`{w`c*PAfzS!=?l{+mzTHnwZ|nH@{EWm4I#OqVdz`5-&pEI;Nnb#pT%jLgK196%<sBEinI2i>abs7wDZ=yaX?)70u-gYXyRIg~ZAMo{dunLYJW`hC)C)r7C}x#xEbS@&7TkYPWkb~sV)3LKFK)MbJlnLz0Iy_~`*s5aUy4<?bxYp2`Jzg^;n<lDs##l{n+-_^(K+O^efzS`+LpGFKJdab+_!h#@?FomL;44qTg->~01h7*zgCuE&q-*$HHV)^Gb{amhd5h&To1WUH}^_xrA^q-fp;DL+<4jBs~$XHN7#sZ6&;qAaqn|)jJ|8?@}O3?%_+l!KN<j*Su!~;$i8CaHkZKf=1u4|On$vaRUgfD^a(CyF4u3dX;%Km47iFj39kNr|<IaO}4YKurBj^%4+|L^VU(^rU;jyu&mu>=ckeFt~n3b`jDs1xZ`WoqAVmi$)Nmvi4m4Se4sVpZA;KWfdLwEg~Atndw~A$DQN;7`v0@xBeY>S~)WxL@ej?c?{>S{;1Q<N*N%6mU2aP(T3!9$1h-aKOajFu(x_C=WOgX~5x#OteWfw`n(m2a4PLr{0uKpa29M6t@%T0DbAIca3}5B=TG`Z~pgs&H1Ohi!K-VHnPv{zWsI*zi9V5h02|K`yPCW^Tg3p=H0qUy}pXyS%W~U5h!=+V*Qowo8~X;+W<aOp3ha&eRg)g<p^AX?ve*xb+Gq)9C?sL{8w`&vN+y1>;!W$so;Zi&_yz(uTog4<R<D>n<#w)RJI-zwbIQuSiFm%y<t0i*;G^4*vqgvU^Z5L{)Y%p-sBtlM{-p;|DV3&ojiV>EpeQkoK7DyySn#Wq%}1NCq2>M1{@GLL>ve#Bus_xR{N#Sds#5`^LB~U)!WyP-|mAEW&YeU$UP3mf2Qa1yY=0fv*wj7{En=@|A@A2T;a<Y2&29y58HUTIj=LE$Y|vIeNXS7do~_5Ax?M_rMzF@Lu4YOir1PW6AI;*wN5(H6MlxzFalHmy-!fkI)?2N6vFo&h2_3GJYN5FB|lkyjJIJqQ@S$Tj@|C6Lg?4Ntz+sU6p3OMC54>K!eA(i>`7A?Zt`+YF~rxZ;FKH#!oWyOf*w(*sUH+UD}K&B{Z_XOxh?Nv_agq#96?tE%<p6(`DeIFpFfN&)_acU+po!L^KGp*FU8O$DQ~K_A!TdG+pJ9m1lqJ$q=xqv8x?RP{}}rk%*WazjJv+XF>RfkHsoup+n&3l9!RXy-+#%Iu!HW+Nej5@o1nwTP>-s{y{-2lD>FX`moD#4$^GiM>Vw1T`kcaV{o3kU*0%fjUoop|dUMR457}~0;6}cg6K?7T8x0i#QW7h1m8mPUwAE(USS^)^hkzn!$;yP39%R4q4?ak3=+o9B1{bXou190W#z)5~%zjTfeCY0Jj&$EWZU!}2;^Srbhy*&kiLy#~BQ$flZBG^;I4oQ$@_C*FSuDJd!~+Tx6N$ou4KhB6uW8C;mPK>{DGelDMAk(<5*3LlnMepVmjY5kY?HisiHP9cJP$_X)-aZ87Dj3kB`Ya6NDGXL5fT=Q%(6V72;%cFRIt$SpxH%$CsBxT0H`@4bwgAl2o)-&&1SPvO9Ut{E)>FoB7}z2fhyJ#kqyyC8X6B`@{44bR>E*#B-EWyL|4efLk6=%M8woOBcP3p2SujVC=^mE<MTis$b&b=2juZOu`Ist?$$jF5YLJWR1l^1^bsQ@Vzk%aK!Q;M#W!XwC_(73J(2K6420DOQxI(MS0M|+@N_ECa-l)oOcqNfN6Hi*C`R>o3P~Co#h?VpnDR*r3Wa2VaHMAwkz`tuBVIhY606hzg#^NYT^_2^sZ>y^1ErLpNyY-<V1S4&Dv(D<ArFVP3fct8Nrfzt)5+A($>(xmnV@*zSRqzm84xT`0~!Yy$Vd%+oziW6dD|}JQ`nwFvcI}d*=Jww3BPulKEf<-f~~#n2t}Vi`=-7SE;~DQ&hN3vayR$ul$$?xy{s>+8hK!T&;8a4)69<I_AP9hpnG_4r3Z=R>4WTk9lw96nQ4?}-7~1l4~RIs51+MfWlmS0W{E9wC)}PTYps*~D|JA6&(tvAO8JsoO3oV86HZMffFl0`_JE8N5@dvI{ENKFd*|Jpz(^9hzWWglM}H*Z5z1<J1XBF9Oa9sSOI^z!w}pBZ%6li2mE-6CNV7VpSm3#D6RFt)Hy2-bALdK_RF|1bB<v;%o!K@dNO$Q%o_p@sMDDIt@p!rwQt{2!b5RqZ2@(DxPM@K=iQ~tv|Ge#UZ+qWUSGTRY?R=fS>Ned2ocsT0zgOPwR%dthfB6!3cDl6Y4N1xm+}8o|?cRsFYNslA%?2<LDNY2IaM>!nhl62?yxerO^(S!?$)sPK83w{=RG9dP6zR4hgGv1G9Fp1kYl!$`zUkCi`^UV!xx2q@)flqJkjIxjrmbQ@ZeSEm-J`or6p@0V0TXd6vt%8=uCiNSU0peG=<eLDAKXZ@cff|qswJ$fx#2-n@g6LM)3%pL^nshL^y{ywuH_gv;A*Nci&D0cx3?24<e@e;i_?iXoeJxXtPaHrOC@C@j_OQM6QT(Uvb2r#Z<IH2{Ek;rf2LgO(`|>=eGB(no5JtC7w}bX)m&}sOmP?hMm@|%93n1pcoEnl7U^EY)-^HN=l1%seG_#HIl1C>BW~S&0fJn8Z&!!=bQ3n~-KOdM!0Vp<Yq#mG+b=78D>;r8)JAjPNK9^+TPTxB3Pr2xF?7n!-szfn#Mz%hcG%t9aus~}s#BE7%!(9@W2UJ^W;!tGVFEk4K-eNl<UO=SCS|;;;PP|52_voF4mg}UBv|mq+nc{hmpSZv56l*Ff?DiAJiQF*x#wUmzkL21+Wl19MkuWj-Oh6RMjW_#oxPodQS4-7WOXA@)w$D$U50I8_G*%MGlotdjEI#j1%0kwxz7BbA3nAUVK<HHv+8n0@J4J>R%WYW0hOume)es7SK-RFL26~*_SfB>!M>CdAiFbvXU;YDe&W*FO0<9pA`YyO0z;PXc)<{SvBDGM02E9Th&(*oex?H?punSS5Z5W|Q|C_3&t3{BoPQTS_wZ?d7T%2vRfvU!7||dcTA~m9uyEoc{O!1VLUD>iq^&dTr;c0uYv1(I3CJN!Ws-5REZgp<4;y31&G$W~@2;^YD=x1G&;`oEzAAj~7xKTR3y}Z_%wkcu@ceDd`ES$pHM8b+a)Y|~VZP(>H+OX)(3XDtwgC!opg0atV8Q`ZcCYH-y5|mlkN4>>Z->rXec~W#&dc;!wp)iH-S^(Hq|RQWJoM9a+AF=?pBbc}Lzhy5829||&c7aUZs#u(W}CgSW~TPsdtGAXQV}9F2=gPP#;pw*F(wC`J>h<Wo-q66vOjcl{{DA)y;tSy&F0OTxj%FVU2r(E^CbqPlEcOz-yj$X_Z>9BNa&0!mgiJUgv{hv0u+5~;BH{(9`xHn%EV0~`$o*adPMTFU#b1nm^DJGS*wXQ)LRxetwyQFQi-cc)il+8IO}dl(yYaj?)@)pZk(xgIqyK`9`c^5Ohe`c-E*j!T$`@M$w8?3>QUw4ws#DSXj{Ea&uO}9J3K(h?aR+FvJU*sF_JUP2!m10PXZqvG~q%|_;@u`evt*#PtuIVQi)zu1)IXgty1qMziKg~F8wFy5(k+XV_KWjhY#;H_13E}?R9k7rpgp*wra(414iN^%1_rdQHU&r6DMJbM$&64QokzNJ@>fXm%G<JPIhfsn>onTH!DU5po*8mKYx;U-t7Pz_M<?d=!5e=Nu)VMCJxUzeAnKG&yjZ7uQ>_}s}3wQpn$}iL;baft?aqbT|Vekn^)WAKJ(-C*x!5S<j<u$_S7I4=&5OYk1)Iu7D;jZuI~Gxzbg05t;ba`5u#nrC6iXOd0{TmvjhSJ$jjO#chK2?Ghw)uAJg64{0L*gwh37?BT~+cl+Yhh*vzt#aSd4%GET&#WN1Lxn2}N0Kse-#=W)K?CeY!bJv{UST=)+*Q)F0+Qg_Q$!FHk`C4aWsFSXh9r`JG_iw2^YCPLDsXjj6MUgf#h-gBC=@xwl=UJHl5RYeJiwYJMlo4N_YLzMcV1euFCzCX!tgN%}T|N2RZnJI{uGW3g&RJ%|*u?&)-kYo`##ZaUyetN7E51jCci3v)^y3hUQ?0gv+84D8ag;3(wL0g>c+x2yk<;|D)b23?qGhP0Yg`}jXN+Cv&k(^BMkSr`LAjmEZ<`OrMh^v~en%*~)FVQTiPXva9K94OUEG{@VHKILIsBBQl@AbCru}C6=QT3!A!jFxoufEB_C=@f9!H_CR0ulkb1gumkd7=tfglHKG{qN!GR!YgUDN71k{TiZ`or$MFmI}|4Ae2!*UDgH#6?FX5%)23QRb{f4ERV5z#{W8(-6Q#Xq~&-)>XCtErN>;GLTe&M7)b2L3Y7}`k%UBip6MziF%%yJv1oy-RlR$#vj;V+M<%6rm5C3M_aTuS9f!q}poSD-Q9Mjyp=MWBi5goW4hjc_K1|4DgJSfSP^qX@NCj#c)ijU_6b=b|(Mf$=Koba-{ff;~kz^2U1IcwskPyYq2T73Ts#HadM;NU=ePpC&kdzN;W?{)<QBV{&s$+R8m!%_N$*^Qf3R2H1BO?ikl^L-kkr|#6kVZiQlh9N$HJT{#Xfztl%FYC5;#rg^SU8;t3x!coS(<TVfM~YvX_>}qoyJKKTIrHuF?J%T2OCeylpd@L6n#ZSMT<%U%A~P0J{pZi^K4|U?m{9ChzC4-W^ssvV*9ayY@$>qDi4LHCN>*p>78Iojb%picaMpcnl-$t*A4kNC0mC(Agt1!F0hndM~ziN8t+GX20>y4mKKL<{%2i}HOFa((`kN8WLoPOXR}GP)>`w(-lL<Tv3W$9hM+R27e}>qE85V=2u_tOD`U}E*0WeBG>>ByK7&wn43d~)ahZE`Fpvr6a6A<i91e(V-TILcNtsHpsd8N?K3Q21K$q$$^8r22)2tnXkkV%kI$K}%*%1)W0#AIR1{K_5aL7T@l8->>pbz>SKfq<_(70MvtRN?tIBl63q;GF@I1-pfNUwq#NDGf+bBTZw&R#z(P@#t)5-8xx=30Y~jYtd-vC{)sWie$+*%VIX>WU32UWBNs7cJjT4HN7Iy_Lr_+Mwa-P>7G$&{^@p!{Ka@6OQVo-(V4Cvd9ZJbh52R9mjzr<|;u#Q~{!}0YzGf4m`QZ%}N!u*QygVA>-b7BYbXRXA@l~IWU9xtle)R9E`-s*6BnXNO7_uIW!(jg2AC08Yyv!F#wHCC4dM9h>L=p5h~L)=aiwwrtXg@Jx2`3gHh}W^(SN|WLnzi0zqQ~Ia1Qbpw%F3NyMcjl0sr_B19uW8Kyx519v)|PBJHAi&{>!7Nwj>Em5;P+gaP`q*X~dYgch%u!%S|*ph2m`n16!V(_$0P|Ot^W`<$~Z#EmAklaa*s;xHR0jZQ}Wg0A^2N}OX<x&w$0|p8)Gt`62CPi$DpeS+lkUeU4=y54N8j&JuToD=+7Z)ur92%?uR7M6Av6-o4<#|NT28E5xiwH7pXunYe#4=@?nCY(dcnso590jeIaj|05K*9kPmMUviIss&)BPG|qcPTQU=96g9AR(NkK_sDpqmwvd7iw9wB?Cl^6^abYuoh!%u63cp&1CYr)Z8H1p(-^@N5(>o3=o&JpfS+^xoA?8lYB0kl_^y$mddK~D55txoX6c${1kdurlgS`oFHbZc_0{Kh1BF@5#+%Gf*|@xD=J5G2@EAjGw1;ws~eS0=QTFLqETU<#z_y<w$&v<MFU+HNDGwFz+$m<kS?4jGj6AXUFF0WJDt>q<)m^hsVSsAVujA5P{;++3O03uc0quE_BzQ0BoPwGwDwT22z6OS7-Vtf*j7G9cj&Pq7$EWj0FIEbfxuuPp$IWRoJ2AxGF<@gVKfGYMpMyf<Z4RzuXXb#_dBL8HxsI+Rt{cDvb?Cowkb|j1OO-kvoHW091;%X;dnTl2YQ@%AEe=k6b#S=#6T$=R8bj28EO<kV1xh$AP@iu07Xw@VJGk+{q@x{?`=~Vk|<G3R+Bh{+0jmlS58oWRA_)|)x8CaIJG?mj<w}xwnG}IO_xH6{-bL8Q9=LDNEAlIY>?w!gv5;^`wo!#3bJ+}n;~$%jVb43%(AA&4TC=jMK4rGE5=^C%h7CfMa@|aPwga!l?p-jxJZ0oFw-nwP_j*pHWbE8!|F9djJMu*gh^Pjkwjap1f(o%6bNQ-V)vgXKKSS)jEdl<VigH#(7svG^J`Cu+>vgZWI3i|TKWYp=|JlY5fmT*`#wt4D6)#b8w+Q9>XANP!Bi9T=<Kps_2u^7?ImrQr3fu9xj>cJUw=q<>;ze=ma`MHrJ=Fo4l8Z>-pQQH#)XPYVi<nWVm3H2PFT>gR<-9}2^FjiJV`)Vob%SkaPOO&UYWx$T!}0x<n=$Pknfz2;1I&JMtHHlZ0<<bx08&_hFo&f2kzj99C-;pbI{Ll>3yg%sVHLM`DAyRo`OC8Km1V-VlQP1j4JBHL4manhiRbCU$49ByIdA+EvQ0*mhflgcKJ_qTjhcRU(aVcQ#KqeMia-5NSV~7mB+a=PPTDSKI2y{eHh@Bv}D#|widRbjMR%-GgMK3N(Jb?{&xRhqv6~4pi<9w1xJs;gE>|Ckb<@KVp)6{KQ^P~$TfAzMk!t!0@gq?ysei6&G10<o|d@4V&|uFQ|P6cV)dj379R|G02kLWx`MnKJ{iYgyy139=uilH;Axwazw;d!9^;c>aY2#gYx1C!QdRoe+Ip;;7uL1Ns6NXr->}(0N_#AqglweXBw9IsG_MQ3%<?!adVmvzg^+~o2r)ZGo-4ai*jDvGDJ`WUVS8ZO9IRk)u^m2g|9_sI)wBE}C-JKos3|!Fh_da{ysk_^_FqX_p`8si6-k=-#8LrY&C-l$8s_TP8n>9?y`uwE17`h{+p`VY?MyT^87<puxm>x|QszFpz;|(Ho?dj_2FBa(O0<R`)e2>#Q9}C7t=nH6D7vx*RKDD{!jP3Eq8+UAWN53Y0(4}?#|3)rL?{~3DGo>GwAR2W?aRq!v3Qp>n4Y>UDC*2~9x*0s%8G_F<zIv1e!0@=0VwN|Iw&?hvUb?W*5Q~Iyf~qZV2@zS5S<XV%%QX4IB9>g4d*8KDdi;viJBG1ro0dQxKPV<Zltm498kLLKES;k%grDAwvp`L>`z{pn|3#Q_$~VwGXaBs?n7>pWsL{i%t~0dh1wn)E{BJX-Q|MSw!(KmAAVeJ>Fw9YflFx>bNPh%y9x3=YOG#~Qmi+ofOMHX;epJwq~>tuF?~YmixI?H5UwMWv@L4;N!*Pcte%3w?0>_l>T#(>+F}#)C_bgBmdQLwmWOaI6&}uSRa!uM+Yxm8QhBLTOH?=f9atW5wr=RoX{n19QNm)Wzz*Mb$`A#MOTJu{AJ8@dReF!fvM33vCGMR-H{g!R``;N7Y*I(lu~DSb?3{SrPO==WI`2Pa_CE|QwLKF-7q4pwT*cMK!3S*|D9SW(OXX!iVmndq8yz|R*<urVR>L_#BMDFwA+nm#1`zS>>}isVH|eUyD!b7ZX%TrnMQDy|+Vk5+6TV%#=Di%8y=F-H<cV44>l6dMO1REw^+_ljh3VXcD6|T}%zG0SCK&Fi>bAeUEJ{-IsJYnu*<@oudmo*shQu18s=HLviV&#gQ$BiAj7BH3-o>261b2Up>WWV-TisFq-rv5FS5)S;gdL(073Au)Lk;3S5K9Q;l?>~G5_HftWzrT%c&8xo76tsDUHrJNN#uigv^`hEi8b|}B4^mSj8`(`pb*ESF&a)=0vWHNvDVdaRNQ|d=m#RA303iZOPSRC8_~ERG<kD=*&1f?QAD2q&xH;XwDE(KP2bjl<-z*Cg0G(H!fd+-CM-nl83|1TbZx|=>kOot4ILT8F_`VoB<W7lg{*!kZoJ|a;^~Q4XR?~raMLqU0RKw9G(ACt#!9NfVv(JX^d1Uq)8&g_cx@J$8p4i=bnP+6B<y<5dZDWe;&mMN))1DBTQ6MO9f3l2g8B^|UxojeCcOiwvtPzM+F1u39THa|3lR}OxCcg&23Ob(QmA?odQtKiEZOXuH!F}5VuYdu6rbWB8`~VUcjIr_WRMM^0w}x~cFP}?LlzsF$?A=ym=z{)&n2*1z8Ju*8N43rt~&!!ul0b)z=hL*)OZ{-N-Py>yfpsOz0}hEkObVp)oqG&=%eQJA!&8{pU@>G(-H>JL9}1$TOjnbRCg-J=s$8MwiP9?;Rv)MBk3jYgCKzb;We-x&(C#l|6h;H`bE?5+U^%5SuaS%S*nYQUP46cKo2jI+P;xz{(8Lk_uz@HSsP`BlVlY_=q_Xkp?mx<$4MV@l4^yl7Vn;QkY---i?*>xAy;<c;P{c*yzsl{+3p-M)r(R~n(wX%_VtneR?0G%<qAP%s}$#+p3KI{%IC5QlHqyYf6{u0iF5*2FC0p;;JjS>r_Jl*SxdgutNo0Gt*5KRCnKjYNr3;5%?0HB%TX6f83|hcl=0vAC<<q5N8SGG$m}E~w&q=9&^57RS<?cfY87`&12c3XJ?FBoWP7?gweB|72Z;U0(Ko|1HG^&pqn5(U;~BD)^T^5)I{<urqk7ZMPuBX9Ex&_O+hy!m>~baPRVH*X#oRW(R!=x_bU;QM5;*jp`?+o(wUr{!4F{};{)K%r-m>yfEoqE;xFIw_jZ{E(%BqW*R6Z7dSXyncgxS6fT(MILPGFoH#+|r}2WK~eZ!C-m0#(>`4b0eaB;SQAJd5J+=CL$_gtqN0sK~#u<6IipCWNw5lsh=>az`rEVMnC;wWK|?7XPC2`<NeXR?iQwbx%&}$Q{~32Jhw4aGoESfCY-=&@1;zw%WDy5Gl}oR?(614AqubB@pS3#?75{XXy26*1b{&w>n0u@pPBQ7LneFDv6OU-^Go+<l+R8@AN_aj*7E=yc*C-EQ@X4tAzZE+d%Z7f)4K0A}U&SpS5=49Icgn6_=QAySxTlZPvEj0p0qnVOxeW2t0V0brRxxrddN9sYGqu*sZ;A<=lpZreDk#_gl9Z5_WdGGooQ!8OEcSd<KZn@lcO~ggM|JPlktu%*iR+KcVcj+8u7ru@#3fSb+s02Rx@^%zG>;b?<?XSG5wffdbBKvyL^|@L+nG;fI2S4+Y3A49|q@u<?lZ@LL+&{i=D+UsraG>gxDX+0w;(+q3;uWCq$7khV)3t70|>P1)(gH3@ejR2fG6gE~F@K^U6xSB*gm>Fy*PCwWW2aEU$8GKyy6^{ndtT9IMi@<^Zd<eJ1*DHAI6hgMxM21D#G`D_HB)8?G-Og`X(Xn7Lzo1>3$tFKy-hg<!V+E`Y@k_YZ5n1?n^?c!uDQX%qsh=N*N>$v8N*v9eTWpJxp4_>tF!{f8;GHo}@s(){Wf}$|2Dy@5{TUTTAHEXyBRu3Ah{E<E5fuY)X20xbY=4@_`?TIx8#aP?!dI9?W4Xgqoy$b}BM1AjVS!2Kc!i8(cVWo-inkAUh;>T=t+<8>E@f#X9)ED+Y+C<~dv@-4t1N0@GVccP-I=x33*%aj>ceaP(eHHVKJ%kcpX`1U!XA*qe@SfdO$X1hObI9|av&6v$6KExK3MgMeN=ZZ;I1pXvhf#7cunvoMHQ$TieUufSr-^=!A{F*y55ae=ZE9L}hHZYLK>pd`w|*jcSByn9d?F_Ih@1+bh-w5ylWiscr3laqx&*yfeWncQI>zW9BPq{`Az!$f?|D^JzJ|+Z%jCKIo*_eh*C`}w&}Di|B7{Sa2%zXA%#w-jT*M7FkMZ+hF?`bO;(>Ejj`w?U=s^$sD8RuGuVXL@025}pt^Mb3Hu1Sr{v)eU-olgAXwHkh<WUUj2jk!NLqTdFXZK5?r2+s*Hd^06J86Xm1<dL*pyS1`m#y(0b%lmD<bu$tsuzCRAJlB+j0r!f3xPn8{Sac%GfjsX!yqCG^kWYNlz$Y!EjWU*_|9+<gx6g5e_izEfMF-#e>dW<S}O|5RX}ZX1>JZlkTs*DXvfE@2lfZzkIYMM+#|IV1rQhGk;-Y=`XhVh&txfp{W+XqG>m0gLsWWd4~R4;L>pmdnryiM)FAQ}->a=>Fa#fg_Fh8c`|u~x=R!iK6*5d7;40ZpdjIeswp{Q7Sf9hD<bO*`D>9F)Cbd-nV(Id<S}aGiGIAv}2;|Xd-=L0PK6`kMf(ajjmgKN-Irp6)kXBjIX(F#UH+9#61XTk&D`^j{@Su5xVs5q|W*feN2O=Df)8F$P2ntwrL9SIQ6N;FOjTm6s66qZpD0I@HCP`kono4brqZRTy{jy@?W6%?F>F?YE0eU!)!~7sm!-qbnxGW`C8SqP5V{tj+&|vciQ4`(^`d<38zF?mSf1C!ABpak=qHv!!$kNsB;+hEg=(|aY>PeH@{7B9hPBd^4FX3Wbnx%n@2%1b3ZY>J*_qRfIVMdotReUXD6%`W|ymNVOD#mG<C|bFga^^i<(ydbG&%Zw{a$oLx@Xa+}V?&_u`q}_B7wB|ZSD4+B54wc+T+6j1RGYh)t);y`k2%=TR5z8y7(>l57Xy{T0ra!5<j$E3dGb`V>;#C%cYW>arKW&;aBf~JU;clG2gzmw5d`3bqw^c}N4`94A`r2AV_kdaTz8N-f7X9u#dq{z*csX?q5)=arm;m6uz~!8@wM=IJ>mP!^=pNbB2)ts66Efva#!q@|5W;+e5`*kLQwMQ8%SMzlD>o=0a<8}Os<P8sTB~70cJ^b5+lgG<Dex0LfC2pXX<j|8Omy;LGzOiF<(%Y=Q!@;9Ju(td{$e$54gba3Qr>?d|zekl=CEBkt_hPtrpODoK)U6rDT3{g_{G7tMB6Ir|FE}=dmge=8gYkM81vRl5fRWLWAaNWC7483PKjodI)<SygB5`-9xRv<I4k^=9PR4qMAyKW+zc<(W8=F<6}POmk{ncgx-(_!$X1IBA?j?v=hn2*blA<R7nIzW*w*{(1!>Dk?)~GYUJJ(eeNjOG)i>y(aJzQD$%ZnPy}v^3eMfscjfTnLwhKDW9mdLotw(~>+K5q)7PZ=NIvPdK?JD1ccFeSgo@?7fBgQUY=>3D;TpZqYsj<fC!SI_UR*+U@BprE18%56#e=H4#e8Sb7aGjNnjvBj()0q$+E7Z!=f?R2j$gGC;&H7O3fm$b-}-v}=YC{h2lu1~xio~r`XRy#M{iCIzeMMKt8L(u%xaOWfJ=B%;oVaLpqW|RN;sV{Z`rQKObho`0;AdVc|t*w;#Gwm{qC$quJ<{xT4qjn3-pA!vz!Q!ydf)7*dfp6Hy5Bxle2Z|Cbxw~$b58pghA8cKn(w@$N=kOZQm~d$5F}Fr*4cZ%hk5QK^ep0x|VB*^@BfzK%B*|D@~-uV6(TZJhAKyL}EJBzqIx6*}bI_KcJDqYhvJXdqZ(-FiGhq(F&gGeZ&wu6w!>s>!yEY?4Z_ZAOtuR-9AaPdSu84>eE!;=a-6G3KySfm3@#Fc-DzAsBM*ZJOEu@2+(p+n=T1_ngtOBQ8Y=MCWsN;ljWJ1f~Fm_$(Gw}zXN<jI&;Yr@uV``y|C9$=N{E4mvqzi5_!acL6Gh)9bVm&L{mOSlgmMsz1ajh(XfRiSxMiLf1vZ!L=24M!GdHXU}f-U1qp7pCdK>{E>a>30KfHEY6_h;m~|>su7#?VVn(3S%uC{!UPj_+&)EARsp5#AA>;Z(G`SGeryNKWF>Q{XP3`zf0(t%^k7X}N!4HMpryrKn1bJnnJ_}S+=tJs0tnB!)Hv%5uOLIuGaRcSUsO{XODcXOsD|vddYdwFrU=9IRwZ;l@*1o!%+80y->mgV5i5hD{rKFe)rpM?;bXR*ozseo5T|=$q-0x5Y5sh^n>DyeMQ>}!*SR#h+D-Lz-!{9xD<i`Hhx1P2I4{56Y7^@g%Yp}{74iUNBHlUyP*7D`6zY4UMn{2*)#w3(%g+ot4R0k|H4%m}kG*Took#cYGZ6KBh<>M1#01>+!f?I}Ge{%P;Ch#6{7alqX(jyckDCAm>J4Ol~9$|*a?aEa64h($|(Pvwiy%*G(@IPfAM4q2V=nk|dq(Ymvr@7D`06Zdft#3)dI3g}|fv5m)aWn<oE8cZGVmaRu7@DkN?`BN%1c&)4G0{uEEI=Rrz?)Ub{&nL1nN~SP&yz1lp2Dtn!t;T=FgAur2XB*chJNPCgmHOU9-{EL5l4Cd+^|#~;tk%l)DP5Vf~j;+F67q3izqwNw*dv+FBkIlRK!n75@k?&<B&nA#I_tdypwWrEMTH>62JL(jPZ?IZ_FGHQ5Hb$olz{>O*UTb5taNN$PqYXT;F|?^>h9*vTaQPf^yB|U+{KZ&G)wmuSu78>WH$9!H^)0UeYi~HP$Z`?5XrVNf(kI$@D7H)_mDJVi=1th2|x8v}uBx!ZaTio8FZG2dSr@V`6KE6b4xaLA0EQp`;Nn%!MCgAi5;_H#j7U@QnQ=HkIJGCj%;K9T(el7?$*+z;MW2)Mpll#7+P47-N}RDaZ<jwvpkGRVnYhc$800>-cvKO!BDB#Lk(H$zmdhtdSBuCX3@IXBvM;k2;oEng;v|H7(%_?Yqt`z2G;rZji&MKQ;t8RCBz$f)Ann4;hA3>aA4JidtG4^K9oZFy3LTeLbYj7AHb86`G<w^`D8M)<T_5|KEpl#C^>adh%XXBjMr~{MqJ}4XHkQo8av7HXV{HT^ACzH)yu0LNtUWkOAI#SI?6k<{N(REQ=e+mTjkUD%Mhk^n{*IS!(P(Cw^YkMZfMPBo{re2VN{KASKGUZj?y$IbX^xm)s=g-EQo`dp)+^wS@~s90|sA#(hP1uH`V(+b#*EB4q*p!7wbV`T#d`x-KooYZ8W=-FT96NayB5f6A`qn3@`8MA0^NvT(!J38W+HlmqZ7RM7!KoLjaODudq_NnEC-#ae#Y2DRp^jJTwu3-F5g7=mVKVi{Lr2EweCucxJ}7t-e7T$@kO>u0&8w`Nwe?T_QSG|`}4(`w&15vG41OR&}XeDgYypU@DtP_f_WUCw*#w3@;l?1BE{S;_pG$dJ)=L2L`cLPmm#LFqtAt>IvYg~)|K)EIMQYl+SVdm!xD7-^8e&_g_;Jxd|Stq9kJv<uW`28--G-1N8jD4ruIZimz;|G;|B0UkVMN>B<{BmuuC5*!I5vNQx_LGKZ!4VZ0?4N49e<`f(CjTb?hnLxw8IM!vsXv$~U)bc!oMDf@?0YdKthnZnftp(Ip-3#>esMUQtuN=_+FTH)P)bYC(LX$+ABSVi?(kM&62b$oiNj{wt@$dy3dKmazrE~9^^U-DciWmhdTnl2>QnBOOE1l<nA?^Sm78+y3*%AJFD<PTPhhE6|ykqAFV9UuMByn<JUY;aZ0ZM60mj|1BHdkKA;35nvTP(VWk4<+%12`Ml{^wnTy^o@WMz_rNcnKWJ=3JNPAJ%Pb!cM92A8N&;XmF?&fbPVd-EKqJ(6DN3Uh3)95<F6;TK)v03!HHs*3#G=^kV`IHlI&gU-4wgQkh^(8jnj?g$vX9N3;%{t7dFNw`(dESvXXJ{J|FWV3i)3Vv}*QXua*a@E?6FL2IVQRG6IE#}T<DF6;XFjwQHFm*2^KlHB+%cS`K*5fi%Kz`y4UbMSV>W6xn~4w$Q~gg+rH-I^AOkVQ`;2@2|G-0}-(30OcP4ogeNuC~1`7?24FVT~IFvZWwJ!-+}#+<b%q%mcX|_We{thOh}H9DRKRTiQ3r@H#v1Pl&7t1(DXBNOX2tF6p)GMM`vzp`&04^jRc{hq#kaVSsMmEq{c3r%ur^P>#odRhQMU2vxF0Kb8hAW_Q=9aTYuzT=O__j3Ry`xz36$<P(|3ps()KYA0<t;aDvd-J&`-iZKpQrZi~8b=0K}E&GLhNT)~${wyCfVJU3XF~Z!iGY;h}Q_xOwE(SjFl6`vc5wFxL>$ik&nf%T1$B3MQY#<5Gvq|OG<%&p54(AhxC%FKv5{PR0NczqE6s~myT!f$rWjlU!0jbS$Vzrt25I8!jE6+M@7MYLlZa}vw4lS?%I-=3OB{kk;GstIW6q;w+kuJ2G+>*~1_Z&zxE5=iRmwbCHqS-k!rSDM*V33Gtb5G11aCJv|11HM5lnLb>MC}S@nlkIWncUJKiV_yzsS_D1j)gLnoDn9xJBg5oo*RcFX*Wqdt;LkxECy^WSSzbuz%ZTZZ`~9iBYEAFM8t_IXh!3O`DPzo|3JzaXs~=BYgsbTM(y1sAv1c^<(_coF~0?S_s^r$UI0*SMtwZp`{zmt!hAIX1(}Eie6s^&zN|ItVj(^oBRVSZ66+e67?zk#g=W1%X7+2Npt08gV}7mIgaFtQD--Y-><G#7SI7mo5e<wGw@XXvyT2-Ox)toyVdv^H@L;d$kP!jmw5lbj8`&0ytU-wWB7A@LO~ve!>=CNghkIe~O;ela;nfEjCKpsiXdT1fuC`CO{PVvBE)j%4HUk3iWS`L-^T|Msaj>Xxxq4gUwYffe%(-0He7}uQ>;WJS29p(BibsEm@A#rv%flgOiyn8DX3hR8J;_s2v2Ft1v`E{FDjE;+_Ld<~LdbYZ*@ARwMnr0SOUqO(kqgzc4FTE$9pSClI~G)d)Lf3^t3AWvuoY+LuBfwSRa8gl{3pb`o69UDr){EVMX}Vy28cZE@!)H0nwne+J<qN4Ac;)|Di9iw6snXnIu1Df#sKt%u164)M_3505U?8a9+s0dcn}stZK<P0sHha$)$br0WNd^v<!w^9784A3;K9~GvqN&>4S~(dL<34^c2*hCX{9L&5;KsP__Q>E@@YiLEHXjG=lFo%*bqTrpIIOF5&rW51bMP?g%5}eEWh&^+>jB5WRA`eD5a=(sV*U+%XW#GnviG_uf$(n53b^L*hLpF@LHGP$gMMy)jrvE)Rltge5!?6Te1^jS|CABGZ3QR<SypaZr|BaT3CY0keeEsL*=cq1Y`Q_-vD}^86qLiVe&UudKhlY<Hk4-yMC}n2msJ07{GN6_V)Tbc|1j~lss{8Y48+#&1?Z60`Q*lAVHn=uH-yqK?3Uap~4@acI%E%YP6-49jvp8RU44>tu2~0v^1jP?b5hlKSL!m;kD;nAEG$|W^LhLSg`!#aT0pSE_q2-B|e`rn7I{Dj^s0fabvjHFu9nI)(lHq$?^E3YI16M7J`c(Iw7XV7Z5fJ5dk87us9mC@>I;!X}0!Ybfyn*s!#F@XXP(~!7+e1RhB*{#gTW<N+D{^t2efHQvZKb37(Pg_c3P?^t`=4cZZvXmKtOFA5U#q4njxs3hcB2z+ovsZ0sr|KQ{VqPboZ+BRO21`tNi!ehz6;sw2Z|K9ZV4#}JpDk*r$j$aZg6iFw*UNv?!9&<arOWwLqNbZ@oQ$TOC4DNfWUBBa4c6DL|wA1e>gUNF2=DfwiTa6&gLNL>*9JS#OvD?umAw~b_as@OQb8G^mt7}fIzOx~ZdiS~QbP{mPvhPL9!<}-%%ym@;ZiA8QQ4``kur@^M%bfYRKq}1@8BJV4)|1qgkTtZvuX8OrY7prOk+(-IxIQOv$t7(&iqzA<G;#EaeSSE*c<g{UM(4<SWalKwQr9lznjV_gihyV)*98|m=)mqs?19F~JtGGd<CCQj?h_D#OAi5+gQ3G77ceqi26xtRb=t-%gPv<%Z?T+)0N-s1SW%sj(+vUMaVx((?Q`Q>P_=Vd)wbH7=bSPpMw^eBOoXQ68KI01=n~;!l7_lqC!)fg~i+Mt|9#juKk>vx$AG-5^o@7@((9Y_23iqMp0qRm<6lQZ=C12xOylmEf+EXi_&-yR%$5(g@!xV@<OwZONiXUf2E9lf$xRk#k5YjuQ32k)(cYO`{bD?^4;e>)QPgFtBBp2<u<s6bGx*l6Ly^`exwV!%uY9y)OgzhX_FMHqYGr_8b+PAos7U-NLNt!$uXCR0BAh{U~*>}_AN?tgUF<+ERP~D2FM0!9T^AvYGC~V`&isL>~K<Gi6{!;sT6fX^q$9;Tr7<#VOQ=p-mxVUtVhDYeS_{bw`BA6GD2<1@*TS@QUFH+z*Zb6o`V#5N9{$q1i+^iJu76z>#HaiE9!)GE$qYD-&J<XtKT9dNuG63Om7si)afR$f*c0nx%(FRzVB)dj5dg|`R8hfIszvisdrOw1n&|3LQTY;ooj}-0<=4NoCNf-DqZo80_$wxyn^*m|pE8{!^Y5~3RdkDnk(gn(yJXwzo{?sm>a!h_c?+1}|g0u|Un=7>fcG|fLBcuw(+!}I--@SI8d28aQ4yD$)jUt*vOByyKc-kwjKHPV`DnDYXKmJ64sG<v)e|(!=+7d?i>y3g=t3Is8miHx^U5}^<@sYmL3h)8-+)xKno~;7lj3}6hV}SH+-rEO}_R63Zo<Rgvt>52i-IG}YgT|?5@{v^1mQRnj8C?Ql4wo11g~yF!I?>}-g&bfOfFy)EoLYbICQj$B)6In~nLdsJoALyPo~o4D4fwTao|RA9vVL-U+Mw|SLmMa!>Klehtj;DBwYz-$uPWTy<Dqvalj8}5ZhZaAWlA{=l8a>%Y$0_*0}%Fji~F#^&oi2Lw8}sJ)cUY#QH_i2bs~SpjXE@4tin{NC5x(R^jUR3dEb>wheUhcm(&^dzLpdBX~#<CAxsI7ZOaEi{2yw&-6~36iW0mm{90;n&d9uipy5S_8iC6r1!l+m`9m@T-I<V!<2=^g-zLo{c`vie@+g6~Zx}L)8*av+wxU?@;zUTDcK}h(&!&HT-?z^>5I7)V^KK-<;%<O}UNJbB9=9A*9>4%)%nEk98Zii}iWU>iiKyw!M8!K=zw*I4cAvWzXBH^IvM|@zTnw$lk9wepT3r$U@CE%zhX{uXl<^aa_O==qm`v_V(Ql66!#Bk#?#o`aZko(hW<918J^?O>6-vk$P?yKaa)c4UC}53b^Pl%;eDVDl>+<QpVhf`)*gms-Z!4s0fTR2DFb$9>IExZ>1ek}F@vLImRs)}dQT>hv6gy02v2fejGhl|SZ3?*t$``Ije>C{TY~irfP`@Wj0{y;Inh^r5=N`G0w9=EF9Xnz32`j;uyx@yDrNz)fO$P|WD7*$H>Vuc8Phe+{FWR)#Y2KePAI>YDoHlB80-ku&Bc>&CMu|~Nk|mL=8>Qk*HiF=}%$>c!d8_+|LGtg_kSOJR0w;%hK-(x?Wm!ZyZuu>g9$`F*(^mS9Mx&-894`BE_?|aAqb-eXIpQ8{dx9*Oc=(h+zh^E$qEj$<#hj$p_9Uzu`f{!(>#W#ZL_Io`iNXgVn8m`H%awGYuyzsN9RN6xld8Ka^Bqw_hwOu`2#P*=KEwg~cwO{Y4+wT`N^AHZXjh*)v+>T)*Q##B1&#($AK4OD`2C9US2S^9+7{-i2szR5?$r{@55`nu0TMC*!7rK-3f@y(rFprO%<j~80Xl_x4rpqz3d0f5mnYFM;FMpo6Gcks4`jHax!n~>70b>+v$8(tAUvA9@N6yYCKifzoCtqlJ&-wZmlhjs2g*o?$vqjl&^BpC>g|maOL0J{RRTEWNQ|gEiM(Vv88j=iX>K4C<-Y?v=kvJxziNhl5zyu$<b%pr&G}}UM>OiT#so0dSRGLf@tPq5e^QkH4#WDrNtwVm-}(r6QBYMC2iida<>6mOiQwhn3<+-oTF&F9_+>i?3OMFHZgn%9=><O*B|mHDUEB!cB>ldDn(oa7Ovx(5a&n+m&seMe?Pa)5j~@r%EhQVy*N-|wvU6~YQ4FZD6T_~NTm~Kf4``8*Pz-mZwI_AJOumUh;VHdqt9CTNcrm6|Xd{J^8d9y%jy!6J3o*%mDmX<jO~4>i?Gw^^Xxh`sL=mt?RM!kM-1!V?^?2ExRW!d}Mcn3G0GZ;>MDlSh0&^dg!S}Qs29&a6^f!w5l$K8U7Rj3aMZ#58Ksz11->!f<w{L$Xj<kvR>yshTKpA!i1%%j9@WcNT6VIGG5`6^~If&>3ydQ2tU!NHnQUiEJJK4M#MmmmP{89h;m-_3ZSRAwVMA=o#^H^}N{*US$G(;uw=XD4a_u}3_xZo7*TJe2K^CKb0BT}=7f`BGymslqy=u=t#wvlWSd-&U=l}gLIIT$J<F0ckD=AYxPlO2b;zM9|%<Xag>4tB3DTv{Kv);?n@D3Sgsl0*2ZquTo>72K$A01U_4@<6k&0b?yh4sjTH4_fjXSi048n~*mcJXUHJi`08S7dv?wO}66H;1%@h<^}t}YK=xTUhS&&g&wR3Yga^o2zgC*7L;9g-1jBCu#42$?xzg6b&&;Z{bss`)%@Kps&~-xe(IDZ&ROov+c7KNh63EA6>_kD%`)nq=POl_OBwj7tad~i*y{yR9Gcjv$?@Zl35%iyC+GixdrzebS9DfL(*bWEs1Qp`+0YZ5H3gL@iyLWM*%AV@Ez_@3y-fXg1ee^%J;q}zLsE|78p4(#Pn#R3!?hpH<gYG5ayYfi7E}}$p<2_Do0)f&YtE-Vy2mqtiRDbeLz6v|5%|$QsD&OLM?%ZVKxK9d3c-Wm22XH<?-_x@lB~6J_JrqBvqIG|t&ghk{Q;tTrceH(NQzhsRcWXK6PYv&`lMe~O}1KO!USyBqeHO>GhOXA78~AJ1K#~Hm2<0op&DQf$*6*2l5R_PvuHN8>N2d1NLHkVsYTNUlh^|XB6kgAYF%Q6nCDby;~`kGW7ddXG;0zoqpFgu)IZ#CifOc)kh8g^>u;l|n%ANvtGw%Tn|Mtz+~W@@ODJ+b)LdnUo@G;7@X*}Mbz0(B?+?x5v^0TVpjklanG1$dvL4%7DivLeZTy7I*;yXM{`U?aNu<e6tC>}z6VtF(e8qE|X{1+$uVH$M??!z^$A}DeyX<GV9tth!9aEf`?V1KmP&r|6`d7QX94ml5|IjiWV~}v>F4&h<!On2xc(9Ir{Z4DgF8=9-?2hYfo4L!wQU35PdE<EgDEAD2_Q>uO3pz>}N<}C`4}#vmS*1#qi@G@yGQqci91?jqVQ$+PDPWf93&13SWtNHo1dA4pW>%T_Yz<C9cJ<g#RK1ViL5}_s5$>KRT@yw_*~A{OdYjl0O$~qM|0zd?1H5Euj{|$R=RM}aUKakF?8lr*4rPGsz_ttR%y5ut?d1PRdoC!K9e6pP8ClTc9S5g}-$+R=-t-x<1D54ZpbHledQghnLP;Ukot~0yJPdh<b6Zuzw1u=fO&PI2h%JRFa+hn1!T>J#^-GU^qfhyd=6V<~r~)Qx*%uu}?pA7pXZb+R&nIA1Hu<bNelrCqM1xoK`@lA>@DhQ_&~9+WrAvU=GJ#8H+>1kdf7aJj0TJN|0kqp3dbg>(6BZMx9kCu~<0<zHwu=b*1&jc{l2`9k56^Wv6UVQzP>!1kkLIBk?BDsNGvkSJ24VBQ^*>YccS@{si?!>Q|4k0V=$yYwHn7CIHpBMc9e>su*TFL|FVN8y$v(=K;fY$iMGE-nR3{$|Tf<|i;m=j{#r_2#Ft2OL4zH1E+bcr7X|w3X*W5&?-%$;{UyKn4?ngUU*W8QdIvnv_y;0F;Rg9`8nKs=JC0hf1P9dtp@>CY~GEbkBnEtMphFDl<F$0Vx_V5FZni=*49EtjUsWL+JAs9|>#=j1G?tUWy8zumfU7?xT4{s{Dd3d_)6V-#f!L0=3!FKU`9ZLQeap!P~0O*ZYIztUCE!2mBRX;>bQR!>Q^e+)cS7{8ez{Ig~%-*cQibeED?IT7Alv}%UY3Hdl<iNW`xf*~IqQG(-Q(lFYjLV6$$$ChE$PL9`js>4GfF3Mr33x?EUg3HFGZzZDBeDSHyaGzEt|6?uMrzzupSq!Qotr^iv_DohX2KAEUT|>(6=$0IS@dj}J8(_dIu#5+{MfXhv(*Q`+6Y>+;mCMMX8tC%xNK3bF>#|*J7q^!NwVzJ#Nn!ivFdAp=tCqvrhXvAXDb@T2y9=Sy!)qedg@#~jC4mo=>1$#8<y6qGo{vzFpu)gB_(p`z=c)*kY9dW6J<^g{^My?(N#R0tLZ4;H0AvukZnd6AAT^Cp1t}LQp3@;9mE>9LY1PGOM;V(%c(Cx5|0!TbSJ>U!ws<7eI%Zl)$f}=4mJ^5=~Muwwq8y3ON~XwD>)mh0j4(l7ZoOw+DT*yh@*336&7VXqM~2h>Q@=&HS~odj~ofoxUcq1CdEu}Z9K)JE)nB6ok%SA3w2USd*4>u?AT5q?<ST6kV&b?em)byTc+36b5##Pz?#zxYH~)z3m(MZPI_DpSov21<U46yy#S8O?deeVG$jX5Nc|71zq_W!ENEI>q+sH}2EiXo*AYw`yUq_I2h0*1_2_~7CTM&*)DE=*i2oU2E8KHvfP0!bq;pijEHjm}5{H7$1;dMl$3q~|O+e{4_O-@d4`nSofG1s<js8tM2Ild1DzuAfmn{re?vh17H6bud*kh+&#4w3jLQN7w?ME~oAKK*H#I_KK-m>SkY{oQQpWPyGky4MGZJ85y!v^adlnA;O4;Ykc-GZ@4##FDLU(3)@29J%^ohX(1HL^G4q;xw;=JBTgRllptbc~I}L_`%(H4`Fn#(v8O)?1SVn=a*L3ZutEGrL5rCt#?VaBEdS^yjitA1_p-MUNRE%ESrQudd_81FklPku_9-7_T+-udyEtvq{51=0q{s17)HIOW{VKfFp~sRonMEri>|RrD(HCw~dc4X&jJL*)3*t7)4n-rYzhGI&SIgpFyO_3BM!Slz#_e8UQ+=&N_g#BG^X3f|Bq>-KjILVm9m%md+(RHGoXz&+(J00Fn#G{TAWg!|%F;1E{-Rs1NWhTbcG!fuc=sNR@7vloN!i2(6l%bdAbf{i{~29EOI9@>{5jupQ8OqL94#%ycFK`{^F)vEZl2m+V7o7+nabXX_g$bUTRkK=Jy2;IqK<Nrc2yG11cF#iDT3bA=*-MVf%eDW$We5S5tL6ZUoLPC?`V*wOQNO6W3+x+WioOTpXAh0xT=H=3s;jn+gSmKZWgzQM-L)e~DHEZt*#6Mz{n@Obp$t-zUVZsn{z1RSgn<45+2p^C8M?vXN0Jj8+3_6@j62aP;P*s1{7pm=!j7EpFDNLbX9$W3nz+TyQg)=a7**q2#bThp)2bZE9sA<ho<mG&_oA82yQ`?5*uc}zd*nz92Sqr%pDm97urD)|m_yOY2^C=J^{zJJ6%XEL@*^G!*3HB}haCSqJj2bf|{+D`-IH{`x()K&^I(-<`*1tzs?Pg@Y~jyCS{o^UmkV`fireEyXHF$c?y`cx?u@fS^uAFkV7Tn`YLO`E1(pCyOq?+slBPR0ag*hsqMGswgPKa~#;Db;x7S5WL*`&A&OB`WoAje;NtG5K}hX1zU-QOLxbC64*~f0|V>#u3AWPd*4i5reLoz7Y)&<`jzVH7|x^48$D30R9`k1Q~TWhoXM6N>A6Rs<#6~_$|HvOJN8>KGc)o_<B_KeIdG*P`01z(J|~0WGB&y`t>Q3?bGwg{&al$3UD;!B-mis&bVmy5NFzVVg*0y9?7#O&0&YLu4gYpvB4pv*;?=WG$xr|`5fIHLmy6+A<xyPr)sR8eo$vT-VU{YwKCmZ?ET24vmrmWRXu9&1qqcp5u6z;g^MfBPGc(*?!8DHF>UT0f4ea$nGUEdADTJvIKs%lNTw8k#rJjph_tnl4r?B&Ro86)4Whi{q%1q=96d+AQ5ILoHx=!&1_1nVVh+@+Zv%S_m7^gYSGVDq9vC?Dkionr@C*|&JdA&T&d=i|COSV0B(+tr1-&E4?zg&iU@cpLmKx~Swz|z#w8~a0+G;TSp6Y^l>V<}!ko-sr1td-|nGh72U?Ez(Z$f|s$)dTgwmKIZe@Am#0;@UY)mb{a5dl@JPBg2o2vVp8jVj8+Rtw5cZm%NizYLCsTM9rI9MDIPbTRbXNZryr5{5M>5H*W*x(h9~KNz=_xXGQgzDYR3o)c%m3vS&P@dc_NuR#KLTp6s7->@5!fm9iEV(!rx3GA_5Mw=X@vzJ%CjSB=jf!4d8mFsqt-Z|oTVpQm_F#vAoC943*GDb#;?K@GsDMOU#$_v9LFOI);Eyo@gHeCfFfUQQSavXrw+~2F%pRO2R@ua1G#};K}Lt@GUGaK-F>>w#TL<svp_(X*4A$Pbc3J2<prVnmic&L1ma=IM8KYp`;eiMk#Q#}Db0Kj3eNC#Qly*GXB26Z(Dy#-XEajozUM3EGB#1tqfP@S7=9*-5ZWn32P_ZM{<c@zPz_evBhPTw+HOD9GpZd+fvB}$5~t`@r%q@r_cQZjDI5ppU5SrjmJLl4%c{Z8bKVoqUttOWYjHr{acPO2BEqvo(!1a$TMQnr$n6}|6TX3C6jr~ui(Ka3(z*mNi)w68%QT=8i-v@@e|<%WNyV)y;2Rk%1eYDIoKjKVM(DCiTbj!#zMPf!aH43YF_dM`wJYmo9ZR(s}W_O)`Xg>mU<hwd8H@XWC15fT1po3+w|@+1tz$Ydq7IP5;*7n!n2ly_~-x-Eb2vXYfjgL~&-ApdOf1AtF`=T|_)%SiGp?9>A@p2r~{d;V*UkOf&M2yTbK6r9dl`Qpbs;4#Q7L~BJUjW={6C2E!1!kdIUEqtLKgSjye?O(ikU=T)g9W9EUcwrt^qn{w*^wFD)#=H*5%BfBjql8SAMg#H-k=>~}l{pw`Ss+C~H)2{n#k}#6r(WU>$>G3Tmlcw<#Ax*zd=n-;m01}GG}%K{sPuP}xdJ6j*NM5NKcT&R(qw5%PzS{aY(!g;($c!sE>iXaGQ&t`k9%fsfxe4*d0oLKPEQ;w86$66GXs>snHdw>QqE{$HZ1}@;j5zTiTtFsvH&$B_<ogh%}w|mEMVC1#s-TOJ5!g3je#9eoQjDv1<|((F0@5CCX64-*m2R7@I1~D@zZSqF-iJ#*{4q&c2GBX&LK>yXLP|@8tcLGO(>$=B`jv(ol)`E)UW!jIHm=#Yeh!9JQzz@>4Olc0+*1k#;v0?prR<n4*H^8wxh4n@{yQc8Sn?y7S|C}&KnwDDQ(TbGJb(JN)Jp4=;>2E)QPd&N&U&-EQ>JYvx4>$#r}&otDoo->PZx47kaS@q0RgGa##8lXmfp}ELS?*i4zDlh|CtA;>>X(MM5X(b%{sp=dS=Op*L*fw;4}zlfaf%tgnAQ$ehZw|8bv}1&zP~!LNjXCXp_eMljO%`=Ea^QeNehG7m#cPqJD+UG}lxb&BIQ;6-bh6F`65Gz)aRJn5(w1RpkLJ{r0ZYjl^g+%OLvL>3nzK!I=~LVv#8u*)bA9ns-*zVKsNh<hVvBwSB$aD>3b3GI@)IpaK-GJx_*fc=-8x4))U5eD$43Ta`FKa_sXuhmbr-i$F14GYn}`AaF<o@GcZAfARL-^5LTa_S#rlj-Wux!2RT=K9?Kw#QfrNkfEKlirOFDazGim(=x?bSBcsqv_d`*mfSQ4nfv{YQO4cYpH|lT((*1^Ik9V>fmdbO{hk-X?d$MG<M{IWT*gQ0V}hILu~vBaY|LlWZd{z(TIzKot4YWmxWsh;H?rjr4)@_=xkypoXM;ZU}|*cS5WU1B!N@)k69td**FG&o$OPp-I4h<<dETgj&0OhDfTzQKL_O|fdR&%AsZQ)V`=3;B2D|2n|~|wHOQg(&MB`do!5D0rb;<wEc+t?RPc%r?1CbQ&oD=Rkf^>Gkg^#xS%g4>Z=Ux$R;(Z(Q3EPbMI`Jl+D|^=niBPQg65v>((#d+kvErR2|wA&+Dteo2ENP5^j1%y1E;AnN9XSx1VGy=jt5`^O6aYt#&^JYUcc=oAKVpj1w6vp%2A;g-P1eX@;{O#3_<eDu1mpY@+6n9Ah861RpYL$?zAVlpF?*H4yfuXZO2Bga!9Fzea+^^b#wNwJicB^J|F+9w1S2pcypP5@y>`^29siaU5;LfdXa8qZWU{h=2K-#tj3=u?C9N{hyef=WUWiswbH80Dz+i^`m*02#E8Jc7OP_04J}Y~Z7k7opcx3a?9(=dZ=tw?0Z#^+OOR$MVGTlX8!Bv$KiQg${83Rsm^MF_|M#NyIAh31#(|a0$fK{R{3T?eOwv$_;>sBbGb{zikszApe$0{==6KE?Z>$vb#}W}2hIkIft7_ks{o@>>#t-gH@*?ofGV4sNZImS?-pLzmtF~nZpfNf$5whMe<Oa1a{_Z4ArK$wp!Zs|*Ow7#|6UWd+S0hRov%#IiSdBz=Gy?eyQ=p=HQQQz&w@P2#q!R6!;AIP;pI4Tm87jc6-cl;k&S09?KX@sEVm!SQ&FnF$WFPcvMikq$XW3SM(gToUn+l(?BoUNeEPN1FQ*Obiw~~_CYaqJxp`118f(He0v>9do$319*l&4pS;nkn!#IvM(EQXC**!7)4sr>*%)@bA8IqR;cI3K8e*y<Jr5F(nr(LnxP=ISe1r;;F&xkv!u;pJB}Hh62C#ObJiS7ZH6diXC^<rQ(p7)XJxd#heVBX*G?Y^6fEy<mF`5{-aiaBoK!TVM$d_&hPYr;tRoQCM+ksq}!Y;%;;sALx9UJpad;47c$4V!9H$1T3tJOuCC^pyn_-fV%8aC-v)*;B+dZo=wvtNa&r#F?8EE;9kd3yMw-2ZZU$?cpWWr5NAb#N%fE`qc4C+@CQhVg3jkum(;j(7Dd>t?(S5gM4Rp{B#i%+8Q3y9ho9W_S7?N;w4q=mdbY+QIsJ!$Z)R0*DVY-es+|sMkB_{~Ixy>-yedfYeZ>(W_E@Aq4aRu504X<;3oDIaUtxPTSTAcV{&NrUVcRU~8X;PYo9mGm{-f8)%A&(27pOQnT%#;*uHOh5>WWmpa?nJqlEb7?=<?&~KZ`ZctO|u;Mr1&$&I0)VjoD8|gvU&FMfZ~6Or@kaz|z8-^12G&hAsotA{p+hQe$&M8rRJ5ofO{c=hKCyb}ZZEDhv?xqrb2>53KbaJi#e)F(Lqzjh^HB{*^Njoe-z<4h@RnwwXT>IN0cE69tFCMRFUmnJg(|jNujzkGnSacCZ++_7k_RAM`cGaQztC=^8pdnhJRjI>&?IxAWp)#NFP+(osgE6Z9ee+_w@xH&r8>xCUjmNmcue3#ZRUz{ssccZtid$8D$ovrWO2*s8iAf-{#$Z1VxQh%LLAp22f{yQCxMp1hjSnl-cM^*W<P1_@5j0!`zt$MrTY8mPZD%)%6?OdpCz4%TytB<htFj8Z4LUQS1dT?}0<k=;QnnZ!p5Zeq%vcPSM9C3ESD&k;)I(vb}MKwAmfWaX1h1tg${k?xCtNd;@ZT=vr3V5J@eYcs7;u)IPJF-V0UJ1KeV&PwXoj~_N7ALkSw>Suv@Wc!STGQgF(4E*T~&v}1^*lZq)xn;pZasuRaN0~4Qnm<&^)sk#XY8IVl3+AG}Q;3j-iE^eunACYWKibpVC2|SZ>Hv_2R|Ut@_>lyc94iwkBzq;`CbN~Dsov@4*=^_&f`4^_oMGAsa#!IZVbm@Cd?ZJ}G&shA`8TraNMx!pETt0@MA+5s-n(HCN@DzMdx;uMg;4fxUg*<GTVcW~)k-2=*DSew>M0dQir{KQip6h0+b^C~r$ejK?zT63JFAsKF$n7Jb3{9xYp%yJ^@xCL_zGx;riL#6AV#-iJ+`HRt8Dy`9_mD;VNd4n<`Ka*4YewAO&3|$d6zJYCL^-G!;xxog*C(d!f4|Q8x{{|yP6ovxa;5mB$)o2)7CJkD(B@9EORnSE`M$E$uQ}cZE<GXvI(kd3Zi5t9jrGIummbyPOa2?qX!8RTlXwWINsxITh_$PlH<Ke;fe|l<v)m_f*_U7YjgC;I1zIhtGTCe-7IZEmZggpi&C5>k8m8nd<k!HRj&K+fM8hn6SQ`f0#*0Bo{vu2E?&dmCML;(>M{f>WLnFGU6esab-N`{uPCJL+1Bx*agkj$6A?FjU*I{(^(-34AuO6*lH9QSdS#M$qB_A2!P+0U$uv#$P<wokZ_CE?sP)ye>o0hS9T4DMC>HqGSoW*gZ9=V--+oTZJLjr{A8^gpaV9nzEUzKhkl}ID!a%j6!(8!|kEMZa!14_KgG70b5hm9&1{WjYiXp80AzvuKPX|}5fQg_XrHKo7N6fCEXai%H9C9GJ+kj<Z(QWrXv;+Xbv=H7!3JmpAdnTV4QIZdhv4>~w0Os9o;0@)^AsZ)W;#`W1s+W7;+#R5`G5>sk_QcMc`ga2M9#Cz6y+Huisu~RFe76zZqPwH&;6885$8(7u6<Q#a81J(0gjYM4QmL4^oa|Yp%{wbWNawVA$ranV;@vzeNNYBuwZh^^zjJ(7uLtnmdXzmQd7c?Al-{N9pn>hqXZDv>bD0R#gNHQ9j<m@0Fomx0R1@*rw}3LWwyd3Y^GEEOWVKu6M3Pj~)6ZoPJD1Bw6WAiGBOaK5gw82^!W~4@xkw`c0-m1pJF4L>&3wVQpD9fGY<z4AM5bd<IH`xh#+p3_Vps36!EaLJ8%=$Ji|--MSf~IE_>jBpf_K7h#Bf<#`^eS&aKZ~Z=Ng8QVUUDRnc5`5QOesS6aY2@iv=XR6Aj+Ck|0AcN4cvHuFv`S;-A~fL&GPXq4|pb&&EA<Ye^*2ox1!ODbU^2$2na)66<QR&7s~d!+aq4Kdf(*e%!sejILwa)Zudl2xa!)H~@^kn!m|hZtgN8{%$aDRp3348DtPc)N{)ainDPIjRDFJ!5U;Bmb|iXIc7e|4>Mm>-dzsvyPfZTtZ-~U(=<zPp$vm8)3FHO>#dS)iNHID0k4j0mCtX&@<1-Lj(BDIo{UO31#HX1(*x_S6_71BoUgrMZAIAi=-Ai%mu~!%v}b5(_x1)qGf@*T+ncddqDWq@lF_8TOvt!fKozWVzW9AHP_}s@wUGCMRV(@A*?C5=LjOFnjUEQ7G7F$V=KB)|c>F=J-;g3>DEDa6@+#J^)Ms$&q=GoXOzKvA$Yr?%y*q%UT)*Gp2)~qHo1e?%V|1n?ckvz>_sEz6!Uq6tm>u$f>BmOd_!%$-?=Buh^MMyAsW1+!({il8x<J-ULeSv<&h;oYX(SVw>N+8MZU9J_H7<`;5mimpN+qJF9J=Supddj+hl^p>%1c8U0X`}xjDDsqbx|V=R2Baxqv;z*1X4vCQ8k~hKSa)WW-AQr1rwP#+UPMqIOGQ`s?KoBp;VKRb{30b&l!)>MF!bOn6#JSc2%HNsLl;T{J!01(tFcb7>Xbt_w1-++IuRBDy2G_79{4xX$&@CqHwLpU)e4dBrHndj2jT2O_|GE^aW4#KI60)ce8>HKnvr5M+;@?qH1SaR3~FcdGw2a9U<-sBVOrfVV7xpops8<Zgd!kNh8VI^#KF7ZXLLHG@D=1s3D1z?-~7r4Ew<?`^<FL$sp>CMw{WKpOO0ajm*fqevm`d)lH^Y><sc~dn7l=b}nmpjaxXio%FHX#K6~_HRBz2JVQ-BP(U}xGM17^e+*q;r#);np{?4<^41-PYw3pO$N>LRWx<J6`1%RNx`2Yn*8H%Nv*OI}4ioNUNFyi4R85)&(m?|h!ZQ+cQPjxU7(*N?smliomYm|dtv3M^Q%PTdsS_<!XNDg2y`dQ$UT>;Xd(KkswVHiYJ)$Zw@o7fH6F*y~xan3K)t%%DkS!23))^7cUJz-UnuM4m%Yi%MwE(hd{fQ!$(!$xSM<bhUhPjUB0ip9*hxUrBst(O8@1Q3}_uhKrj9WfAVVzv6wcw-JUAr*PQg==_Xka%SzRV>|WBf{Q@VqTTba0z*;*9=vx@TnpP@fXcmn9j7GaV5stSHgt=A1-BnqH#y6*0D&c>k65sYRMN0TuL$@UG0byj}*--}^OD+;KSSfJ^1sdMOWL)b40<r9Rk35Ua?$+lKj}2_C*>aF-egqm*MXGdbb9nnf$vbr3F+1Q3d?PqDk*vxM6*1&CIZq+)cK>G-~TaO@0IpV5X?|7_%gP{CQ}XDK4FuyY<gi!ic&<ph32a}*kzbJ#P|Ufj;gOjee2^S9f`{l=y=(chBDTRP`6-YNjvv(aFJ+ZB`KW;ZubzD{AblIQ6+lG|9?@<AZ_<vADZ^yV&cLRgWFA}in7yOFWsXy8eB&!NW~3R3rSenFBgSOa?Z#u~yMT#`wZdG|5!!?FK{2slGf^daLPpJMsi7YLK6D(nFBKNzJJn$Kh35hm~_OEq=brM~s!nY@a0nsl88*Y*GwR0+MbMNOG4Y~m-};D-jesU9V6%<@xX)iXve`$ZcUx*~c5#8=~ZjzvjhzCL9<3Nn}&@2J*hFb{WZ(__B@SNZX}iN}<-i0fg}?$D_t9oj4mI7Q~DO69>AoP|XvKkMagmgI{9*6y9utkU*U-oZ4@;cM2ACJ#CSjbO|@VHeiGRm`=M`-rH?9P3Jz>|CeBy${!m6fRpL04Dq@qvt>XQ_v0XhxlJ}pLWxe*VUwSe6RrE!CKw*qr?KSWf>}$#+IIxa;?Qrp7R5tLsTYxRND3+d6pSR$&Zt(rz7*DNv5&L3=@>$x2OMCiojZM`&2G2CvPH&)CkC%6(4bF#v@lBt}(s=tU+a3hCL!{6$+5F>VZg04`K8b+R(}uqVh6+BFIFMxYY1H00r2gqOyC46Om7-?-1A7Y<fG9jkt<Uz_0|Z*%gE32Kk8>cq`21n?vK}La_*ia&P2n8PR@NF%%OHHPG)<)O+?UwWFUoBKL)w{#-(Oui~fec_m=z-8&>z{j5y^-N|Z&Sp$|Qa`EqN*D62Co4tWdZ__PrZX6r^h0hu19<p_2zUYrTH@}p+k+{BK`<<em!8=Fj6}3EbafXsoKR_j#Jwh9GxMoNEZhE+BH%`eMX)0Fk+cSwX$sjg$9|gZ$1wCeY{wu6n3CC{3pQw!JIOL)g$i#Al74R)onxP27mg+t{;T-f&)N;@6qvb-ouZ7&GE?Fq_7;G^>?*<a?EEZsgb*FowM(FK(oMW}a3$EhbLChx9EQ3_tR#hd4GS(fm%=!q(TKe!I)2DCy*+h6KVLK%Qo<sWRu9Q0en)whn?W!8znNDHQv6MBSIW_9o;rX>oYI;y{H8!kIqRyFGZfS7GT=rwC-_nwu0F9DJGJ`t+_az|Wo$1-TkezQPcBIh6x)!jgFR2m19eP&3FmV?m8`H37s1VQ7#jA3_GJmu-)>I!E$4X^WP$E|vW*VXY$p-?S&#-Jnh+bbAZ8J*NS&rZjREN#ZK_MHA%(eyzIT*Fyt6dyzYjgTvtz`2+C6=Np#YpKWJ(OcISjWnCPF>35--peqnFe0j$?h|J?}jNL?%VM~M|%S5e_7A~pqf;KE9F)!oMp>%^v%-Jky&w|>h%+htlC?95vD#^_A!qUi2?aDF~Mtmn?V(2J=6=AvDr;8!?C;LSuVi=0L2upszjH`QpH-2ML47+;OawT8VyM@s4An+xcm;dasb_mdo8TSE%`G8aN|3SrpHY`d7|#VXSM{tC2-S>k>PvztyJJ8wvjaZde^Z|6VhC)f;)7kX43Q2Y?&yW6BjwR#pJd?go%u)Bc8N#S*zJkK5b9?e04Mz)l4(rO<tB!d^Q$UigpPczIApB>$H?wyYo;X{#<2qoC9a8_?lZHI30;tF$5A_HTU`ex+gA7pm$>W;k$4?GH-*v@f2{()new5;;mfBL9PX=4eV7)MFh|~QHGV!anq%q7TJL^_voDfaysNNu|$Ai#KzF2opUlHx`u*1=*wfp;Cq2RqB_=G7Wg0G(nY~|ViClvdmftO$07@^kwZ419%@B_A4RwNU*ix5as)Y+YuDEi?Z!EHtX|`}Dg4-EJ+;%UFuV%&PxA_Uku=K~YF>u|9lLK0Q@N*H)UTSP*Xlda+va~AJ=lRdnJRq;EGvG9ivCC|o}U6=#2Ts=l-tkJ`eYqyEraM`D&-rJmZ_7!y56Bi60X{tB%l#6xOxyq$MyeHLg1V*K|!B}ob@ok63P*%`)*0fCkj1G+R>n0glB1Q8(cZj?W3JNbwK4?*l2fOb7!KQELKa)^PG~ZtK^}L-Te)K+iDy}hxYPKi^BN21?SC@lRos*5!F`ITT_b5RZvj}gPv|D4HxMBewhG1+s(gzcHdj=jC&qxO1gJOm?({}upj3&DT9R3&0&K>R9NDuXt%gXGEnLWdDUr83e!Ok!%jA@PGIR_@9|&{j4gZ`?R6XiUB6$UM}CHfO2I!o7+PlD;-$Ze1e0q>lHO9mDRe>GI7F-OFYrG#38&{%=)X@G=>JV-`}c=2^^_Y<F1W(V3GO!n0h|fIL*5o?scvIC^&cRc94N|8YA%#(72uhlt(((ei<T6VI@)cL!AyB?BgkI2nb3MLSq}`&1G(-1!^{8=Q65&%<uASuGJHaG3ik<Um5^EygUq{K`oU3Y90cJz7ob=60Mr`UcS`NNV036mQnt{4*Ae1+2JDHW@N&of8~FA-^lheWI!%_i1K1Qk>wM}zdD77Pc@VCRu<0|xq$ql%Y=DlHC3G|rPvf(7TcP}D@6>m7`(&AdVHcw)R8CbENlfJ=*a52eW_o0kWLTQTTtO^1><B#(uh1EUX}^p#7mt+hLJuF6j-{3!TiFN;zDQU4V7w=JUes0|=G6LrZFnTdU2^rNGzBy$w08ugd_c3g)`TVspt5pDT%smSWlUptk#&j0rPy@8s#8)q$8?bTkz&%|JBpcyBr(X+V586`{+B;IY!EPZu&euMvgVG(y9;sx1@97?#GZ_XmO0!K@;jO=#v7or%weX1qEu@t?g6r<LT4V)G{Ahqk#kVr(`ip*Pz5`>MM3-kBkqBSnZ1yM``yU1A)$r;&4tyEZ;ft?x+-|HjuG1myVl;LM$vA;paLkC-%d3DAva1$`G)=}V-e^MF(eM}A)*feq)Kk`(6U@c*7)A18F3K$RUqV=Kt2UpMGnE&#HK=uukF&)v`+IBgcn~3`}{x*%Em}Ual-#{mMdipq>7&vOtfs^$RqO%rzsqHxvBPc&DOAkKd13vPa{#y)>K7dLf6*YPH=R66c^%Ff6Jao`tngXJEG!e9pzg;<G<^Pv(-2)A@v4Rf5ZcK<xgs@`(vpQH$KJGOkliNFjG};5F!LDM>&zfM#AuigAm}8ej-O=u(9ePiu1H~^-^Aq89#1#`jU;i!+!hZ%jTY`!Zga#+v4bMgB1$h7PA@+t^xq9A(P~ly2Xg*=Z$ajgL;x|^yK5VH+^i%cwEzx)a%*o(&hd&u_VS!uIY`yfm%o`DXrY8Lox^um0C*R*6(+g3x_Crm*N!K%ZPEBh3P`Jhyaf$6Wh_6+sp3ggNjJobfF2{9XE6mQr<5WE2`k-$W(fBctdegSA5u*a0mIi=)h0q2$frr9z@hT$DV4mfz={3Q?3SzT%6CTDj^&dC$H+af)D3iRY#@qlqs$ujP;e~l>ojxiP^Zft&N58&51?Z*IG>Paw;Li7u9_=Ai~@%m#IB(D_8vbMa82bmRw3=xCsW0uoJ4|WN?NGU_~bHuHN3I`7`D1N^yvGn`$PrifYGArlw8$kjsi`D&CYM^O>977oEbhkkJ%tg?{quvXzKk2BhMJ`2?U|RYkuV8->c*$0c2npc%zJlw%V@tY6wkj7C~ibmlbT^F<|l7}dPUsOB`IT2Qq9PvJCW+(ZKSpLzx`=l5b%{TBr^6nub~UbS{Tqp&^l#TEU2BPm(?3-sYOW>jvE^8~o@`sVnl?)2${F&61Aux}EmW8&en`mtHyRg}tchUAS*D*?ErQhluqVIG)&2CRWRp()G~g!7t~KipWZ?kG|W@-yoOcX>R&9qfUTal(B?IuH@)P~Wn5EWu&LRs%<Ir{8KOo32T%6S^%^tai4Xq>A#wDdv+H#n3PSqOsYjDQE9zsJu?!_l~MefywA1dw1pnn2~sIsx`7>Y8*+#xia^4wsc@nI6Ym*nvPmCiJYe9C0N7%$~4_@i$Q%}DdQdUvGij!aBK?TGKFB3!OZS3gnNX{3MpDuClhKEqysUUm<Cc0XZUeUfX{LoCV$zO(ffBza`Lx%;9NZ7z7Py4Q+f{D;Voex3<qd!7|=d~)i6>$#NrcK3%VOud9^pA6UupUUY9PSj6{q6eH{!(3758FP*$u5YmHNTO@p+4RWQusoZPvP=@c{}1yT}gy=8Lqh@<KH?Sod4#EyyUCNHix^=Y;}W&bfDc$1fk&$Nd<NY~id%ttIJ6hLWdpa&jQxaLX=zrr8k6<8p^v$k%KSFXe78L>f}iJds;qVE!RC%JjIyWva<750Rwa4XlpMJbhWgi*=1VafIYW{iR_iL$8kBlUB8EGS2+JD5Op+yFEj!EY-Bim5G#7?J6pT8Yj;G0$?Q@1|ykOdZC^lTWny6rxb-PJb4Gr6n1O?dzwmuVu#4*pfFNz&87viFGvE#`9z--11`lb)@RCUn%4jZaco1d#@k#5s8LL$qs~R;TwrFV;*uEwXGIBv}&26;l5BK6JflL|A!V}oAAPzkyU0Y0FV#9d360yMu(%&DPI1s&z?}m!~bi%0hFE2AYicg6B?oU=`irQov95cp-x~>jo_PinJFc|xKpZ9Pv$n8+Jz#TpVkvQtp9g&PonQv+>jCdED}f*P`U{Uq2a=mp0;H6q0!wEtkVnkNJf1=a~uEjp|&WAjjrjhf9N_dJ2mdzaww<XB>GOR0o3f^`M4e)^3LVN&bDUK;c<{~!Wz-gbt+UScE>rh3O82>g*!uc4{&k}40TZ6>J3<xNwhAeS7e)vwnqjA;G6*J8ouszrl0pdKiHcTpEh<5$b}~z)D9|A_i;&w&tbMbXXr$zocXa%)g-S%On8@~NmxSih-uH;Wk&$i_7r;xbx?2<5NTd8-5wC!w9;Jc9Q&Q-ib156N-P1Z>G#shc)bubsakR8-=e4UbfqB7vvOa<A;sUNo;4`Rrvspk{rOR$hoi7(J@0D$n^@0S$yu#3-^O<XUfESjv>L^gMVPLt^p1DvuCyBb_J**o1gZ20Fj3gs#0O8aHiN)BoZp((MZ4A}6QKmP&p1vDA%4+5yod{~PVUI)j~x0)i>vuoC9&8F)UBWLz5${Y9o;aC4zgnJND4MB63=bxV{sYMdI1Ea7qNOGqWKyS@+_s*Bj|^P&5J~#_zal{WC6Lu^IAP$j!qq57(%>_Dv-sGmk_C0LH9e5=?_v>OnC)CG%M;aU}hfXTnH2_;w7pR5P9rm43C}OqwKx0D2-i=fzly1LqtMdkJJ=}=w7^7fpqOAxbKpm#UkQpbXCG4fA8*B;b`Uo;qx?3gWZ>1`r91lKJvL>U`i8M2+1!hPVkqG1+YI60gP$vdY|kCK9ZH;c5n%9xX+(>#AKhXkaw!OKAsTx22@w$vKql|{G)t7h;%XJp1v$qO$nhW0j1{o<D7jKRj5B~ZO6Q=zaYh_)mnYw&vwlt9Y0qun&@2aFL*V=v?AS^hjry?>HAjCj~W45Eq@`QB1_eYIkh}9fI6kvFH8OWSvh^OrDKJTN5!@EJBa*r@?Ru(;GsgqBy0^Q1D)W6YO}8_Hn;JJvQ2GwcqzYRzbH7{p&zk_Q$onAcJy_D`AVeL_$Nn_Y6@+lrAq4XtXxUVuLX|-&4s3T)<XEMn8KC^60R4F1n(94Yzx%4FSC*AfVr!JBGhF+1<HeJ)J|zQLmE5e$q%K4ifU}gS-qZ``>QEwlLYRdum{ND`4&`>$gujJfYY)rqh+fimb=0O>*>$R-gwRNy=bvBS$1YnS-8MZ{iOBTC&j>7DMppbd&p1|>e>x#6#S_)Z_00y4@pc9+mYx;HKxYjgc$EKF));JYOysYAjF+8`n&e1sGQ21JHC-}7dGt>DC3RNk%^Pw7w4iTAJCV6Lxn;bx}^vVMCpLQHo3w(>d}LND1ZdVDQiRLDjFPUO3Cbb%S@FZ#h4lYzy6EI42(=y$M4@-R=_@){NC2%t<bh@R5ER)wvyYU29GpE;B4#)V}=21Y$Zc0z3kdP_B4&LVmIVWbyS=X@d9GknWfWh@J*B<9tc8hj`xH`SJYt&rxnsJ%e%2xOp_$c5_yTX5?+KA6gjjz(%=g(5D%4O_zuGA$h0xdry#FiT72xO(*RsuaSOofaTFlw!d2CO5b6%9lxZ^7cM<=|2P=uKmS8iB<-46Lf_}ToM@*z#$$1fMw?C~#JwUi51(X=8ydJczvY$6keb1OeEDdFyPD02LwZ^dS`20^yob-Xv5y9lSLN(C)q;O$hA+2;Q6;kH^6XpUU?r`hpN~n8UBP6FTQt=eb)n%xEik$3KmY3mfOKn&7fC5y9Z>#B_GpTMHEpwy`pPrw1FwzNg!V2%2OuKnH&{fh!WGU8CZ4Vy?!Zw)?kIgWI?^<HYD2!GIl7Ou*GNmz=1$Gu=t{*(_;t!uT5hnR!C%FW*HDJMq<u7HBB3R&;Pu6GzXqJOL8Cj3@q$&GVL65KwS8PdZg6J=OS9CT#Xhf6EX?X3PE(+w~_TbYm*&nO_)1Z$W%%r{<+rm7XP(K8x_nEG6^0?j`h~n1GRUYXR3)ZNzR{5i5gm5=6VJ9}bO-O5w2v1CDmvY_Wrjse|1Gl@NWF6m|z#QFr;~%l2U=)azMMM~D=->$et!~sl404*Kz$7F^rDmPMd-Dq{DlSDMC!!E1#u^SpYSU8hnD8ZKkL?6i4xpw)L^{A9rpKoB<e12<sD<4^os%H-$bG1TsR$QbL`*%ZnaDgemV&0IKG!XY!*h#qskBNf%R!4t;`SRs^(!ngvH9UVMB#*zYsy6_3NdRP-2ylRhW9U6mcQH#!I&PPL8BSn!pA*-=z+9mw3)Y8L>^8?o2qU^qRbmjPYEl*RkD6HxeZ1*seQtgTYp<ZPR?I*@#=vH7$NzrD&OpJ@Ks@2;lr7}c&%3^*NTmY3WSYsd)m8)yeOU*`S;fdhy41)b%{)_TrV{Z{D8d(1gKoIl@h-Jp}!@CQE?KzoD(90hWUbXO@_)O3-sLyCV^BJf|K%=h++c~Z$Nsv7{YaxP6{3D4nlbslRQ|AC37k&BZoOn;6OhMtAxGpY-*`W8~ni^g7s;2^D9|bvzW4}K6(-Xnm%X?NMUFQyFRjl-L{0YyR2d^LmL#0(&nTz4L=9tX`Q-JC(yWownD=B<C#$U7)X*eW9q2~e3n`h9vP|M2dz+>!2RK@6toJpi#)&uYJouk;v_I?3-9EoQ&Vz~ui(IPn=nrNhaddSasZj~&cTy(+Feid>rIw&^)k-L?IzYz-ho1?iLFAXXyX}e38*hZ_vOR-ejS0t(F*r?0WPw-M}7OswUraVgwf%Au35N`(lo(hA-pzgppIY2-X8#P@z2F9x+UT<0y1}=1)zapBiR@fF%BoTj+p6Z5wXp;nw_GyWA&kvG)W>j{|^48;}H+O|G=qV{|5-5Ag!$s_+-rZ2~^EJCdB{Chsg@g;CJzPd$O}n?@9cT9WW2z<=eT#gzzfD-sSckCa-e=Q+DuQa#12n#z-16PGN!<2W0wa3#9n)*T<z#duO$r?50<%wyu*Nm<8vYPr1XMS?;i-jYU@4n|4j)Q9T;|V2Dhal1LYgVTOMsH3WLr=GKam8f3alBOhI4L!bU2x0bj7&$iAQ63*~!bclhPX?=F?gW;I4Cp5T;4d$4Hre6eW9h5C6z|l-N4z}({I6XW&Wf=3Y&VKJE<?0VJmPqVsKkmCgcj%37$4aQyg##JWiAdO&lz^M;W%m4DRl|L*Vqobyb7k~)%9b;$Zn8`;vcTKPh$Bh3CTMPw7hG_9%{b8yswJegb5Ck9c5y*nb$ra1hNvB(*q0rjWr_BWjw-63+pg3~f8)|OBRsDns8GXxJKHaS!(BMjaKI}zLvzGu7;E&^q~SBby+xqkFUi*ED^-o2i`!&+yrnwuK<IjUsG_lqaoFLM)nB#(`ohsa%ZTkF>heXfj?>n7lkY2Q_l`Y1Jm&T8Bmku=N$sp^2BlFy+n+;D8|GbRv4e=&NZ)&exuQ-M(vJh5kMHlN)EFfIhmg_W+%Xz91o2~S)s{0r5=Jo9T^@^dcM1sGsfbUCY7A<NJpGYSf+pX8O$pI6D>#){@GYOQCjN|K?&4&%VcIt&t>;ikJc+PdJh?Upz*0&ujpgxxI8U)5A#Z-dbqn5kIpNQdOosX~*Gw5NxkRf((3ewb@S^D}08&q0ke<x(MFPC<t57K?kPtj|#{AF-10EX_|K^f03_G9Nq&{BA?8^i5l)YQe2Z-P~BD)OdN2bR|!FM)gl8+!z=uUop#ys9FruiL$AKlBBpXFkPs?^~mGJILTSRJg|Gn<}lcM*sLCWvWeWZTqG!zwcJ=c@+aJV5?U>g8eV`JFkFBJuzJx(9TxU!Rl0g~)&k>H>+f8{bbdt(mwd+4uL;SP~aCR-bC6F}sL^9VU57u{tC0+keJJkFL^X**=%3kvZv&(rSIGyvQw{!o4K;x91M#sVo?Wu?#ds<ru#p-v~;e>@-aaWCL*!+wx5G`f#Pdb%sl(Wr?KQ@!`u&+R76zTmP?tX%+GF8BGGNFp7>C@}wY3fHQ3JJ*rgCthwJQm8&f6P@0p$xU@WHA*k{&WQik!*TE&;Wk030=Oa=pFb@QN3BG!zUxpHRq--ynt92OR$wmL^BbEiNV~T;ocA_q0FAsR&8Il^ibU1<cF~BBcM^AQht2Qfukmkyu8FCGG*j(ZbxU!BvK$D<kzfp#)8lAZGl=Bb^jVSF~mwd>l`xdkGTX!%~dC5qdnh@95OT!Dn7Lc|`#&EEW-f;0HpikHG81A=Z(z1|P--3mX-ejpd6EnaSq;C+d-J~*I?`02<0~BKj{>hm+t%W%Tnib{NgpH?6hkL-Hb`09=)8u^epEdNF^X_ierPQ_Mw|-kaMe}yUCGiny+|KVHIK4#R-EZ*j<3k2+Nr+B#tzoUPNv`qYkgppP|F^&rap#J~y1H2Igyi8!IYQT9WiNQ+5n`zuT*2H@7^z2?j|6oNoHf`mWgTk&t!ilyxO87+Q)2qCBC0Fk;Z&ZM=Ly?5mCk0~YWhLez$tKX3?ZI8&-q~92*)0A)VU2^Q0<N|W{vJW*z*>GCfz;w{ITK4v$QLNT`q(KuAX?Z*Ib4DWqKtQXsRJvD1q+px8fjcOlQN>_y55<PMdI+cJ5{!u72OoWv*+cw)CcyB%zeUb~AZWXc_GKx0uj^nhn!OcFpcG9Phz_Z=lyX2&O0+%spKajkZ<Av>MRZzbwASNy^?Pble=ack99Ua+kwo8>owyBVf`P3Ud$?AIELX@^reX%Zl>H!zy$fH_goEJx6EB7@wz8l-(UeMQwSAg$wo3uF?>{KAhMvaGZ=T{KG`$>6O@(I8UYRaF#5ga&~uv7othGp3?1f0E%Vy2xyR5$42mb9=-?o^sJz~8UB^pc5M_z?opdV8zO4&z{2eXFcg~~U><r~WkIX)BbCNd&>TF9MR4(FCy?-G-j+9a02<q`z>`H<2!2EvG9xkcgZ)YqWi&?EP;c1GBl1l%Q}^9H|Mk+Ud%zGv7brZQwH3*U8|u@5Y9!3+Je&Cq;gH;^avCWd3>yAofi3?sP|ZU8hh-6+pH+>w^oxssV}lB*d#acHO?cC{UM!Nuiw_06cVhs8bQ`c^hGQMSuv)c5&Mstc0%M{^%(H2+b3a^qvqXF9ecCq?|ARUUozAxORm#j=6?(~mwcWSGLIJK9^WEmL2Bvv4_g^&_>YB-N67}}BD?J+(Nb|*M`zz<>$%$L)`4)zch@J{55?$z!!A3(g`%uos_otHoPCGFnjJG2`SUL8%Ftctw<@l>hJ;f(h@P3E9B5&(99x7-8g=<%R_?TEK49JA~TEw{yVUlB~+C`^h!s~5H(T=2YUWQN*5E&*z&7%I?9ROXrkQ{Kp1<BY^4GZ_U<zp3`0#mV$CcKqf$|=Z0Jl@(iGMs}YRoIzMu_=PJCuqy^J1`h~dn0AxQEa!yxIU@EHqODidE<*B&Gm(j1Y=U{FskCl*N5gWUg6JJ`J$FkESG7Iz{6FAmLh4K{&6M3;b<}=OB<(J2)H{I<k_$aQGAI#&>d$iS@^6tfAYb)a2SI<+0@dQFZ;x5;I(atUes}hr$QS>Tn%HtZ;eNZR!>Q}9vT+`L$#0~LsHEs7Kb~C=;0Pq3OOE2GT}}wECMLE%dsl)3>&oz=LF6X)?g_rO@x@X>ls10`WGQ=Ne(b0EDZZ&$8386b69Nzv{A8SlsrM>CRx6f6&BqCV+(PoqVXCTPR*l~%27bZwV)YilMH*sIBbsGm7~Nt*&c~PR4Di_7KI|LzWC)m*u;jT&3x!u6drLFmc^-MQ;egYY#2c_cI&8}o5iIWc$tUN%XC{;lngUt;D#z+%5N<cO?UCPa3YZ<qddol*mLJ>IA@fsC=H(?Cm(>KmrAgyOmtBNHKF-~FQ#r*g|!Jdw8~Gq#n<o9Y$uxqpX-uV))oy*mXw_RiZpoVjsy>uVRuqz|8CkZAhDIrQo-M<;XbQ^lKkPw29JYhPYi;s1b*}(8(!q20KFE|3(n|DPlI|3M%6UFDN{*nVCmg(K7r|gBvxP!1AQoASza0>6J>*&fJ#)hLE&qdFSDGB4hLB+05ky}TqmGzMRif@P=HQK3od%tULPp%cYGddjyx%sm6XjI)W6wu9u{ZJ`B01YMKRjym#@|z?>H;Kml>;&klMjmHF;o2((`#1i^_m*vb@lMME%G%W0u2J@$3FQwtlIB<JAOpvHfI8qQF7wQ+t{5P)9F!!j(4v3_O{nWgIP}-{43luPj=d2?LiV0<EIFhpB8BS;`lBvCfWUHdNC~0WDN^C9eT$Iyy!r-n?nWNM^Z&Eh}?<EE6}a*RCgUpZ(ZW3x0imfHcyS8`1@4+(v9E@S4K#N?u6RQMY7h0t5}b;$scC+h=jmIhYW*xT5Iqd#<an`r^q-T}RUIeweX?jH5Ft>2Y?fr3|R(h;!(m2_$5@q9o`Qq`?P50gIP_K*gxSgEUv9LNp-Q<L?QQ=wu;0AGso&?eihoHt8SlDi4mYv;#hj3B;7NqoWWms2;g73$`&)Q*O3MTp9yoxb6~ZnA>1%pvzD{H(|cJZh6uCODJDH=e%zyeV{RXk28QYEgdr+f0chH(mLJIi8+9fZ<pJi<gTo`?bEY_`(E9V5^7s@x*VXWFYS=ztRb$TVl76QiiOZ<f*_@mDTsKK%mJ-h6ErC(F+G0&I3d4tC_D%W0q@JKmp0GW<j-|uLdtgsQ7;wA>G!IY5t$-soub#=33Ft_3)){hM3AH%cg@anza?AgO2aUvpkiN5qcprUjQzu|1V$B@o54+k!{LeH{EI%;-Nf2_^a$<x)GyEr?HuX7klMIo*cAqX7AYEE$k;sNMa6~7&?j`8Qdo_T{6AgnI1b-Qp}Mr5J6%&v5J=~Hd2jV#8c7kroEi=UaxH3Uq^nnFid~^$EdgKBE4EecGGh}mFyIGN`-!ZE=IhDqm{V|qmRI|a>*>7n1c+s~9x2uMS3kjm_yYH6(3h^lv`U-vAjKPBB@6@WvX&<*R3$c&(t;Xu5Xh_v7C_r>_UV?{9Aba4gU++pU9wJC<?GGT;H+8NiABEE8043ygJBa1v!qmujxKAC9lthV0QDUOfSIBNKWE7}A9Wa`Z2MpJ*a`6}oE<TfPS(ikJGaDpCC;Z?BSwQdl5{V&SYRPTkTkc{g|*DeRHXOo8Cz54Rs*&Y*X3-}Mqffh%NGWDh?`;B+JKk1cETxlSk<KwCxN<W+KVMFppC2+kV-F{*CbhzK%LwP6pFDLG~a~WrE}E{)%{?+xFR(Bp0VWM@eAY}QPxmk=|s^1tX&I^a43*(BRBUtm+ubUHj;md4$EW;IJ}G;T^z|!W^&baMg)kqUm%mszyx=na)qmZ_5e&^bqon(rObfBRUv^u(ouWJG%KG#g8$JU0TL_aM@T6qb*@<m7PBP^dMuVfLBd}$m5kdw)<lI~xrnRN$i8aMnkgk1VYCd1mGjY?o+(xSE?Q{~S|xAt3d#&Z)PeT1#T(B}erV~}cHjFO{}3hA*_Z1qj9-v<?>NJxgHC%h619oElP922y)&+CEyD%+<{%7q9i+Af(7>OR9Uy>7EgmyIlYyL??Vf&84idp<Pc=Mo<)3)v&{<n`abmNucW~nPMmHE7?@F;e)xU5>SgISd<Z^QSAR=7Wc+u0{(I15DZD&wBnAX(k^60{lP(gM<`Y}uR;ja<&!K%~UQM*z^M?6>pw`0umy!}9`+azvW=buUbFyn*Kg}PrLMrGH_NTz*1B>I&(0$k;N**I==w&J=Oy5;t?m<bdI>$Wi#-zYfW*5@x*ULc%yT=EKVuCCkp1I@v*RtD54Tiko<x~(QhT6sf^0e7&j4op;Otd6(V=oYkm-O$WjD=E+V9a6-3Cq<1RPB4(WuNiiU9+vkjy^7wDmp5|pepNNt?uKGai#-by%E$jpuvbCS7q`2_rE-4W^Y}6?lEn07`7uyxrjXrOVbA7Xx3u+0Fc_O&01L*rld6IH0?aOwOi!5w>Z<I5J_l(PAA|LxBvu(mSH$DHQzE-b1iMU^2}`C$(xr;`s9<!^mMT>Z2ai;6=}AEnHOLN=WePiq{7He1e*q?E)%a#s>gp{T#ld!m?fV@J5^sB6&No@^UV?W>c!xeTK&wthkMHDejv}GsClgaQs89ZPIbP(-2!)=V1sD+RRDw-R<3)8fiqyr4J)ONIN}3AOBEzW{-)q@s?+2M!X$4}p7(ET479Kpi&3|dBeF|80Qei84KxZ5Q$h?*uMPRb32Ll*GD2dwudH@9`^GZwN=W!%hAV+=~;h2yFaTDycgbV|>%>&7rT$q6a?ZzPaQ*yaJ1bVJAm2K6_PlulW4sf*MwIjWq#-yuC9BZx=FGHFJ7P7=z$v2$d5wl|~*(gGb#G&M~thRy6XByXG?nVLvZCh!zs97m1f)unR5J3IswtAcdxMYPghTynLoRaTNrQ96NX+_iivY}Zaoo4~M8si8BpRb>QB{WX!x<AcU3n!ClZJ@;PzH$7%Qrg?^FqSSo{-oz5FJBm{RNB|YywP213$|-dHNriGY<VO;oguY8<dJTs{6d<V7iSp|bI0vgHykakrar|4nri9%bRtbr>0!h=Le<(S$?>e)usOB#qwc#-3zd_z978`!`|s#V--_ZX#$)uch6k|scnaM<e)2#Ocz)B;Nr^0aO+85T0l!840pyn~00^F1_9tHd)@=p8FC|Ru3;*C3N2&p;YXHT47lETggC$YkXY3Es)mfjxC^>v;D7tbkoYsQGovciXn-1&|0xS|FrKFB_ot=-4qVo1@8buZg+pWRE>ZiHIHZgC`0@0J77a!un-n|C9(mp@Q8G!1U(%<TfHb1U8|4`y7Kl_45<V!DsU8qd^z9+NwmgVSK0hnK+a=gt)EQoQo;rl#p3c;;?Npuw8t#Kcp{9mGF0wz4Zz2JTrkf**?M!$5XjfelYClv~~4p$Nq9rv1u7S>34DKL1*&0-xO9c+y_OebUY9A{K?vph<LRV8EFqE|&km>`&tqHrYE8G|8}9JtYGLObsyiF}a7BGnbak+kK5XPW|4c$yVs5~GCvIV1<Hz_EOkfM-6^RGJ&&Z2^h~V3&t?$V9w}f2pT%rug=niV4(7d&r~ejCi#{My#Fb^1ui~7_7v(mOeT~K{DpBw*S0%)DI5%t=wjMp%boX*(#WHiy}k(50HGuo9Czn3&p5OlvmkC*qzpJ68GF+A%d2MerZm3PkLA1WG(m_(n-9jPQ5z2(MqZxlVf5O!%a-~MW<2Cr2-N-MFj3Ld^IbhFf1<B7A}NC$-5nuL=`<B+aUKxQmwp)e)jPx{CUKuakQMPHG~>wJ43W~DFS_ua`^UKf8{#19T%(sEX(&qW?ef=Je+1$7djjb#$msZ``BdRv=w6o;hR?1u4O<xkq?j#G%Jl+zVrv(w1pFl8(Ft6CQhZe#pA%VMMa62ExOYbES?KHi;0HJW2)uM*w(3}{Q{faAS`K8mREQg>EOg|;=GmcY8zb3O3?b*tzJiQSsnv02DJN)jrBdYQ)s79|1BF~GpUCfxEiResyKVG&1Ab~6Aq)%*Qk>QC6&{u%0}Dr(3`jcRXecd<t7kaL%1)>dmcLYaBxVErqXgQ`T!W4v|wY>k%*@AXVM^eFSiUlYkcVg(XvD#lT|p@Zw#I1w-WL;z~1!{(;2A~B&TA1RRWySaCioFg9h>^w!c2*q%rVePB_cT5~mktUmyT0jm~DfaVnBMimI+^bmWw?MNX`jIp2FYG^+c5P<1%!|Du?<oLd{p0giEicb`*_At_>M0awj-GHVtr2uJ<E(R0+)Ky_*mJCx8vxF@<4@dH;4&pQiD2yC0D4s|Nlqw;dq;EgepavwbG;4-u~V^YrFXPdf*NeBnL5s`_(^vV>m&3)i1P^Rvtrq$y>h<`*Ajc)<V;b#L`85EX)-ySS;eu7bSB;nYkzq=;4^O`}B68DGqJ-1jJT7lq_)z?lEE4N>E<aM2nmWF$pXs())N%AcoWWO1z)+f&x3xp6BjTHeSWB`E9F&!f9aHtW#%UV}u7*zHTIsV+#F!4Jz5wADELKKW#iqADKu5PBv+V8o*9E++rrUgg^ImjaG8mt0qchavfO7_f1FPUlqu9tz<JG}E|zK+)Ru+uN}q}JrigDoi~VSVrd2mUI!=3yUhlCY0g-G%VZ*;cyfh+0eH=L^Wx_LNrX_@T3EGN2rh8u*Un1y-@C2L0pX_-n1HVDkNPb!e`a>kE0hG-Yw6+QxvM9s=BrOVw12xi}V)>=wke6-qw>eC)<DTWGfUoKqF|iLyP!9+HqNe8Ni$%H0_Z1cjSZ>M}kA?7)+xoYSf($yJzon$`RilLB7}jXbw7ln+W$G5&*h;=^b@X_~d_3mbTa*6+&qN+(5JuNi3YozxBGIA>)!FB>sh>wB5rJ~@|cFWreuO>x=WN$&<Srf_-Og;5uvAt+NS1QmgfRkG+TYpfQ!3?Um+C17?A1wKkjM5p01Cmx)%PidV)4G>+$8#1|V1RCV1R}=HD8;dp3!A`CWDKdnG^+g!pm?Z{hSF6jXe<}By0QK&g%oUolI@h*tS{S$~CtxGy$<qc#426}I4^-&7rMO|M<;U~*C2%9uP7hhaD+fiYGt(m>xWZF6XCr5X<(D(m^rXuCo@Iic+xOyGhBok4=KQDuR`BMj1h0XBMd`+nkAlGxtFNapvJQLSi&+sD2OG-Uar9f}<wcZ#*$0e`nsbkueQ6^V?;vP&6e6e2h%_E)E_1-J@rG%rh&XjL`SAv}q?UTReZ&h1)HQATp}YQ2(cM1TbmZxiXbPkN`Th9pHTKe#cjAYU4Q529c4)vzc|zLuu{ji^?TTr>n?FxSjshxit9&WIOhtY*-8L}a?P4wd&23z3ha}D{Ol2gRTRiLE+15Y<7QtdRLi*8tmjwHDdFTS6nSrw8PdfE0<}0??Xm3bV3;NI$@hMfo5CP@lA@GM6A+RzN607ETI{3vT6BslQmK^*|+knvq^<X%8?c7ARIoHcJB0Dmc4;uLl$q#Q~5TD}hI<mQieLxIyFoWjWiX*L_RgLzHuHYDGH!;!-AK)x&`WG}Zhv|a2%tD{xCGpNnMf*2w-)_noykfb^v=hO7;Dc|6l44O3FI>`(Ekqx|m_NHF*6!F!4FgV24gfsUr7UQ6%ESCMlu->bQp2`|tb6P2-ILMLO_ha}6o3=Jfg4t9FK&ItV<x1puf-%S@p?w4IMc&p02lPY3<E)%&LTkBI8Lp_S2zi!h-`Ef>+G3XL6ci-2xl%c<{`%6f<5bH?~^O2-UYy8^)4gwP}7WS?>kR=)0&}EMr~S>Z2tj8iSyVQh(0a$ip6%HJwYtOy=btDKC)04AO=;dsNN+5lf(a0Z<s#c>z3f%Df=un|DoV#|0VJUcEiauw4v^it|HbU-gIUE;5?`ajm%8EgnKO|4MgvTrec?MI8k_}^Zjb0e~q$iRb~Y#n-U?6@drIBmn6!>%iRI7*ATI*ugMWEGf?(p_C?T+d@HYkqoHK-c|%4~p|z!9^usq<Q>v9RZ3B*v2EFz4QrmFtaKWq<%{gT);sbEHNYcxzSK5eJ+2xIW(@td6^T`+aWkyhDFsU58*Sp@=)7mS+6>&1>wJMzu7z(B!zAx|P_3p9+A|$#lIzmSlE!BL<V~c?ZY}*6{=<#M=w}>clKn)*!KfcXCoepA@0y_4KSCd{h0%nPut(bFmp_T9awQYELeB42NDw&^$z2vF^1P+3<|KklW1=ls%oX}Y`U`i9<KTgc#giLOkIM_eT`&AwJ_b9G7VF;KQa|KJoH*3C*82rOQ4bJ99v#~o6n9&{k0(M!uh2&6b3wn1F46wH)?~=sRN8#{70|~U2Gs}_;y9!KY=)yqkN~#Dda&Z_^fdxe10zgo$vDe*_D?n{0ep&^-RDXi_-eiF|gl}@~d|53ak9PGRr80k0!pfSw2;rpKVh3f4_2lo@1w;{dutYK3Qk$ef+$YJ~1YHu&&Lsv4DqZ>e%b`9rbjG^j?N)b}AK*HtiY#x%-{ZUlA54W-K2D|5r^}Ku>7tbIY<Hzj*gf(45(|WH@r(Hbuay<xY^f9mH4#~03uc~Wn%363GdE#@(mY!krKo9U$F%}NKtexXl@*!5z0s#>p3RZJIcnWHTSJHY`0w`Dp$fWPJvbIc?Z}=B<U8<8no<yb-BR8Pw2W8=Tjs`c+?0TK@-d~0qPMECNNf=ac3?E`#CbB9*cjp_XF$A!VfZq)c*%N^5Q^lWF{eRNS*5>DufaK{#W&YqY3Qa40Mf5KXLb10<<+7lqyaV-TlE9LYUX!2dI+uKUpgwdwx={Tms|4}-}K)BoSdV1s9k`MwMeIIuBEpQ4n9tuYA77x8RS{49=gRM<KXX~(YyP|AVnoqS-(u;^&^B92I2mxik~;i*w?V^7k>mPEk)Z3>HsoK(^x2RYP=1Ub+8_|i21(*gskt9!PCwXmcy!b_4!;idw{vjc!@8kL@c>#(xeLuS8zG{O<yzREZi~I!y&R1JnWbeeGZ7YCoVyqD6(>L3kmZ=6+|h)````?j75H8nw>o3=&+OX;O{1o_czvx)}zT+!Ix+Fy<n0(?{ifp0HW);Bv~5lp#10iYacG^8pS30d(rYwfJGj%nBFW5flj{Uean`p6Hc+N#;-x}nJ2^ysAnIbt1LB3kwZ&IGLq1kQIm`!J4r%eL&-b{dt>QsQT)Y=F~%A^AV6a}pi>+<D=8{YB(bnj@Hje!yKVo3q-=j>k$k)FQRQg%3#j|a#Y`nK6vYAM4JAc0%AW1Y9@vsn3pVfermB_+!UIT;UT07flqyF+w^DBn3mw48Do-%d1<4wdXUYxH25F_p>(({?f!ILKnYeyzqQ=9#8kwnK03A1=VUw8#Q(#NdZ0zDNOo@?-B#vR(@-@;5tOp6EAWck=3dHaH3h6V8G2+RE^p)pZp9sK!p$`NbTX)NWSYNuGFvQ>6)>y}%LHrO|Hjc}}5Hwo_yDDrzPZO@>Igp`s25kNAX=g>>H3AeS93+89mdd7J(h2-ul>%6>fOzi!`Op64rCCCz{i-mt4O5Dc?$@7NrYKtxN7o7)TmTv^Lx3PJn*l38SnQKo_Uh*?^!etam1Y6j({&tLh8!-y+hwRC^uA>%2P|2jd?qH*mr2}(HKr$85ViXNAS_T)^}i#|<I)86`}-yxJSp$j*~D|`-2z0#G0Bi4K~|dySX+OtyeeR9`tD5B6=YwDGZBrumBSbG=z388%wVkv+d-pc;7AmSGfV(H;eYrhDseu;FhujH9|w8IaKWVyD-Fi(y{XeT?qjW69~sEHDFT9=iPC>rIADPS4DzHhL8!+sdBMWaK{H-=K+mA_nDVSQ=h=~c8Ad|V?<soZYfzL<+`v`LoAg#uanIBVIcqlM;_fhhUfW6?`Ym15ikA#10Xb`E8e}_eAv8{v`^HZc6Sx$Rl-LGuO#y^0Q#pe8vTKy)n#0(&B461LxS?XO-yc$DZFA+pmca;Ox{J338N_P_*DKwF7sR^SN%_2c$^d+@^kV!osem$BX1v&7*b^dx2HHa-1o|u<aTWCh0;<T1kPvm=yS>b&uIp<KaS$AQJ0YhsbZo|O8-?$`_Vbi0p>ULi1@$TEHKj%?_t;XEzwCNa1au)4SRW(mf|bILI6?*Gu2}YkcZkovruVIi-AzVbEBwa?em71ISV)<QHeKNr7RYLAYC_hMj7Mk#vn?Ar`F*SxLG?RFnI3c<Mx;XrfGjgO2nB@i3CuzQJiH_lXk*T8YWF7V@tR$VIY`h#f1-_^7r23gsf}Ic>V$YWCTCs_2qxr&>G#0q_x!6D^pc_~O(mDSU=9^D=qfx*ZbvQHtutnfX!61*N=!Nj#h>LEB7Rr;RcD7wQokePFas>cc<uG^Sqo7J%uRiSy6xJv4ONoII$^s1|1@lGrCm=nBVtKjD0iQuNXtqyzKMrIw|BDxx(N;s<s}VmI(lN|ose)r_M^wQ8G@nm&4gB*7BF;3qce^oo3`i$j5)~ZB0RYBWem4IvjldiL?IV2DCJZ^p;)n`nqZPJ9xbM+s(lrqG3e--Y8JC6$*@AZ_KI02@7mcqxLBTfbb1z_eh-B^X(!^@ySOcEfd%az6j&4cXX1}#AIVAM$~2R+F$wXRF#{ACU+&D$hK6;U?^BC&u?Vqjk>r%Z*z{ACYs($%wzEzT<$k-uF4fU2M{;}J71VsLCa~sA9=D?a-W;p#UVB*b&ZVT@(r0?#@b?6ip@xLqz6Z^n4W2eQNh$fOJjDz&&+SamUJ42ZDJU;#Y+eolbRm%2OaN+5K{EDb&2?@~`nBy`?7p9F8Uvo*pP@iyCdiwG8t`LC9obGbWVKb@29)mlaOO=n)M)esDb>SCCo5>m>*g73XEd6&CTqljs;~(K)&u3W%Ex*@h={kT|KKbUfp)5ihQ1_&zb5^ZImHxBYmpB98yBFcJ9?FE&8K$46v<nGk-bo3Kj#gg6q;<dbiEhtCVqF`CAIWiPr~`l?N?1lf3j6D2q~-8Pv_E}m}?$AXHoa`3Fvs)tp4j6%1CxoK|v`uyU)dhGi33S?TNer#*?!7`P0bc$RRN}mb-s$wD$eTVTjLfA{a9@#L<+(xEdOTx<LU577ub94deYeGBz5INco*Ikf33VR-TMqk1YfH9G5X<=Urkkk~-!B4^ahKT{wjY*W|%bCH*f~5iw{h<jM%stf_oy(rJ1nSZie-gu_IVwndbo%h%hT9+)J0ZfIDgP=sa6-^=~055!MLxoR-wvH>YSy(eClX^jrFM7d9twgkz!bp?mo@vKXoke|owb3?|EI%vUPA(fuo5JkLX6&MdstmVwRz9v=Kl9;CB;g=RkB;;A!TeEKN4v3>Gk0SWOr_KJ_Lis6DD95(}eo7eg;$krZ`kKEa>mkOpGf3@nlVrD-flz~j-XuKwV5k~At!0@p(XVYhhph8v#bFaI10df^jeY&U!L>mzd8S0->CV$x=>0J4g4Za1?CzXuYTq9}Ly+db=>UGnbq<D$ynv|7j8Qa`>b4w($FD?#G|}jQEpXZ$(m!D0<&pVH?eaevTUyErB*&BnKHIB2Z%4hjXawKA1rpB1L}<lM{yc6F0zT*PLsX$rg*o<p&r8!ngFLrSn4>lWw@+8m3sM+;fb3+6RFdZ+0)UeQv4O<83sfE4`ZQ2#_uLwV&}iZ$g`pR&1fl4Mm^onRjOGQ<*lAcpN8GJ)N(e@4(a9nG7O`t_Aj};$vl+su#eF>Smy8Aq<S?+C{BvPF(wLhKT;r2nAYA(}!=a2{mPCIv-GiTePQJVDhp?T*(-tzTK7^I5!_iDu7rq%-#c+>T>|79}OT|VJnt%HBClR<)rs)HJhk`r(`Z9nBYT}}pQ?eSfXq`so${-?=B3sF#VuuF=mN~M=z6*1fIKh1mwrr<nlC$D`SnL)O?}OEu9xMKlW*7m`A{l977#AGWtaT=t=2Yb{M#x~n#DWET_A2NW`2gmUoz%(;N_u;XJ>)%0qZ~PZ6;8$WJ2syN)~??|IOII$Lg#wR4<<<`?Rke|tH2|UE{Ve~o;@ZaVKRhNiStjSpsv$-hq3u(Te1_3ma1W{daFR2Edk>K;wb#KXqu|M<Mz(bx}hKl0qG`g^8V<HOIAUpWqGJ?etN}|zo>GZYNHMwil^G?%{w_03c})bPbF}yKF!iX>xZ*zCK(2%cg?n4f%mKQNzd7a`_1=w6eVj=YeA^{v|y6H1dE6q#uL<VtiC7UqjDL#ev6qHrbCV^o(?G+nwZtj4U4ql5z(+5WTy~7NN)h(vtNa~UF5QT1dM~IngSuq4Ke__qmbt7h$Sm!*H5~!auWXwoN)xoUS&Q;&`gS`4FK@b)o?TsKrjS1IAtTDF|cpg7ys=iKY;!X;uR$`5{TzG4t*Qr-?l|?*ByL!_okhaT9QOW_|#I(AXmRqZw9vmwgVyr54Wj1j6eP7bL=@Ovvlb!smG#`(!C>u4*rWwp@gv`vxNTtbjFW6>7?+z*z)=P+t(ji`m?W`P`>-mDBJmIOQ!xjUsvda+q7xB`RJRlU37ok-`g*xoZC`94%vrt%J=$3D1B-;A=T%<yMHnI>q|Or_n=`NzM<%0f{;Itv;XyT4^p45YuArRVuC)0PTzcg^wCI03FE)#{ASDQu~@Zkt)z{pARvy^Hqtg5X&Y%9aUcyuW8;&l7w5J05gO5ph?0cygwr-_UDQ`YOwP6X0n!0|p5rJd)AjO#EIu73uCTXdGFP)c8x$M6%RoRr9}tLYm50GaRS?RmQNsD$k~DWNd-Ub4HH1qa>@}%1D49qY^9QG!L|~G)W6(u`K%k3i9-q{|r5epwr>?r%T}w7qJ=0Cl_4Ll0`}C>mNmi}F$`V>_TiMY;iCbnf)kgcg*QMGfk8{RYE!8Gw?PH3S^!hQWCLoW>GnrDaNc^!U*Ix0;sEjKEfp{54-Hm<{3p$Bq)X!)OSdF-1L(C%x5Fo5h^WW%MD5Qc|tAb#r{9d)4=p<_~d$6o;mfOk5fE{6dOFFEz>n0~Hx{1V?OSmC1s!4SzO>aA^wOcEi&svJlcTM>Yf%dCL*_EhhZ)`Bgy-v-^uOt3l;;U-CEzB9A_sOG5fIcMm07V>>XE~+{#MSmMP3%-`$#rQm+C)tg&vcD-sFqb0)v^|G%Wp##Ec73-%@&J~B})*xZ5Gv{er)##OJc4dt{#tOHL6wWQ+;C0WHNKgWSqLDie)8LYAZIjw!Q39E*IX=C0Z+DSMg?_^LD+dlg3Oc5e;MEm|!|2S1;GzEN>jOAR!y-0I5PKlu$<1!LmTrda5X$lqgblH!0C4t%^UfplGgkbx2fmN&9>{E+Lmo4RHxwqRZvNT#|f*u3gY|wN^Qakk;H)gVVlVIfdHX2O?@0M@aHOt*kb3My08)%k^fiPG#(|sCh($G`*}E)jGI(H46|1ol74QMBGBZAfAxcwu6h@Mg>&{vK3@m1A#WA>iPKKEOW*!h340~tT9@%lwosI3ofC{g>fXZT_@5c)s}SIR1H2?ZR@asW7ms=HQ#8%Le$#pXS1JM;uFS`$;RAILgNG^NxGeraIl{C^ojesYQn1d*uRsK=8+}d)vo(=PIZHjPGV&dCX^Ez@oN?yxBWi4_DaGYvD#SjW69JiX_7r-M}7<^4r9BCXKY62veGMQijE4+-*7^wqR0Wyo3%*nhVoSvnB5BCZr_dYsq~iL@!`hj?>{yZyOZC4CH+JYz|teImJxaTZ)-n|;QxuPCbS#c&wdXee7*l&eHffAB%yD^*Z(e;Qn_9&e1FTaZm5VPh%Q7Hq7G3Mafocc{pbt5L$i^hBGqJsOLx9}*UVl^hFRII8Kn8xv}TyiE(Vh!VK5hKj2Wx27Z!q(pn(BL2F<aLXEoFe6)ZfMcqkt_sGz8rn0O$uA1I!juVYEj;DNAe5@YJGCCt-%qHz!QY$v(f*xIxhvZpvnlmv61gU?k0p_@qBHa0&>caXaKM>kQgVSVQj(zy)BfL*;PQ4t&Ns2FFYAQGF9B3iW}MU+Ld(UT2_vEZUkHlS2DDvPulqJ{`jD~YO%Hu=+Ya=IF#QeaFW0ii1;bt)uuFyuw8J@G`D+(}HDtZIUieNVoW_O7;2h~ru*)&~Y;nyzEJN=g()><R-mpQt*u3~tpWh4GwfQ>SX|rov%UGrV2x%gf+06p)?EU@|C`7-{*f{hV$))0^H=R#ZP6xD8Rwe7MMk1q>M(8O$<u1YL$DMz%dXI_%l;U3>a=y8RA+@Mmv)kUE2|0eyOo`VW#taXx;IwjM15E2M6Ek2>lfI<iqCHkIOkY2w_13lJSi?NkpNS`3%kWQR^!p-}WE-@cTNzWG=-jZB|=>fSFlq;5(WU3|{_afFUee%~IUeD{F<)H#kC#%Fg!9I+;P&fYAU=QD)wG|HFT|8mmVJ$)&plHY$;@PE2f#wTO!rW6%4ge3H*5PHvzRCbIEAxG)IPr}I0|D?nPiUt`O&VmEJ*dqkvF|43;HTpP8#Nu3pak1&@!w1a%tRn7Tq^ZZ*?k{O%is7qu6g=2ShET{-s-&~6(phlPVWB}r#_oj*!zB|YXe3N*I4o3a1yQM0!$JW92nYw63djLSjc5@Www6j+Bwg!fqz2ik`4Y377|tuRng;@KKwX5U7BE<V(WZ2oi>@Y|+fF6*7(t$!sK)61{8D-TydQ*<L;kA!=^)(qdd|0%cLewHGwf6-zbQKn`8j^HbcF94dXG_$F!b<MKOuzgQRl8-#ZW>Wr`t#*@)jn+!h><f`0UIta!0PWXGlJM9&1DB-cN6T=N)PY_sKb<Y)C)0Y<~`?+<s1*;q!1hCY1}F&gZ!BMUL$sJ^DN4emG;K{a$R2Q+jurI`6;9bNli0<H#~b3F-9z2;ciVTHN8g3{U^L>tGAF>2nTwE<ctZ5^DCYpxwI)xg*%<)xufcg_2GL5rhp<RDnT)!$d?ulwo4lrZaE2YZTCk9w0DzZw&<6L~L`RiC|M7tAy#);H1c~iC~y$ZV5~pWrE@>=#;2vp759OSK;%en|LM)6R=jHB_AGltOi<abzK+@I$5LZEZWo-c~qp!L2w?H?)86HZS`X@91AW$Fp4_IS4F2<hh_NxQR68iiKoM859lBfIfx*@AV7c!2q9X)MmFGmK}{g?u^2EnoD4pCbj?z$1;eJE-RaCJvJghB1~w3B0C>NkHJ($eTCAjqiU9-W)}UAd>PN$NDMW3<rY}08Gd{O5IkT3y4c0KUipQ?iG$e3^g$WlXJ_ev+(9!T;aEu8WC}^M%5wQ^r6FjI*RSn65k<eT)>r|pXm*n%IJeTLHlMWw=+ThrT_^c!$J@f`)zsHg``_C6OeDBQO+CKVLItA%bqqIG^4ZV^yP=5L%(01n*pVHWxoE@uYY2v`rrN>E|X~j)K8NvCnWo=oDPsVPJ86!X>b=^5?<p8Obv5pjp@+zm=1R~A0;9_@Q&u$!TBjP{Gs4*XFLYrt2100}jX!nC<f&l?&48gLO50q##87c}M6^^R|vmKQT(ROH5B8Vy;3z9$xJ~9~y!3Ivo!qF@}G9M4fihRL<SQ?kiB|(A&3M!lrm5<70UHH%(6<{)z4hb%n1x|*700ht>LbGfQ8|%}tsP}6&UH}k293n*Upu@w1!{NbLmge(;$?(Zg082$9L4^&L3-i_`gP~|NDr9IhI5b`d2ZHO&*-_y@j*mu%(hUYY7Egx4XSe?Z4|8EA!1u7>f`g2N1<F_+?Evv`GMma(S(u3l9n8hzP>^tOJ{s@CN2cOp@xWv@6(m$hw=x%n3l<(k6crvS9H98PDO)<249cg21F|j^TslBD8A^whxl}4x7w57pn5hTmlG)JUd^ju<DjQ1$QD!z6LJrHLa>0CXEE|iC3J@m414DTL+PHREQI5p{E1<mh+)@E?uBco#k;p|L@W3|c08>yzt;0k_K_Nx#-Xmfm9cIO`a~}iUuh|>$Z<nRWU&ZJRT-}cbAUt<D<XZynbNj{R#u&z9{JxR@xbd~@`69d@klhW!$<aH-sb&_Ugj^qrJ4yzF8nZJMfBWE01js3$dw<K<%luZt^`^1k#&7o*>8vQn-v2oFpTt7ZjZ}Bkv^!7POQUbZS56Adk9dr6r?V#UdVZzN2n$`8PAMM`g|JR6+mw2iI?Z>geyC`)$YjTUFHYw$G#Jt6OE2qZYc3F3paJi>e4p+8;DhtuLJ22>F-Eyt(XySof5!x5!-xdt8Rher*=VS@d_Ogxd^td#?Ea3xo3v?>qzPTCVG%}_kUoAq<#WFYAAIw<OUkf&ZZGUsb)_yU2ZQ54i^E1B5z<lA8VFP;G<Lh_HWN0f8EVxk&2BiF3`fdj9%Iq+u1Ck!-okzE$tq5b_a6loa<7d9+bcxfWE*sHo3xP@X)Q&-3vM+mAsH6Uhhu_CLIc+LA*4_kh0^WKAbsxRgRj3mN!|Zr8F%G~Jm~w^bLTe<i$o%BXV=uLPNdc~L=CZ+mD4+yJh9!A)X%%<EmaVk_+-(WwI*s`gg(Wl)}NDrK&`16-Q?4{0(m4SaaC*vAT;jYq=l|}FmD(wpJgyjx~R3q?cEQIzlz$gSc|hI*sM)bYY-}?M%R_JTdVfoZ3ihCr>eYa>o}a~QPQf<f{V%m^jVMN$+>j4Vs~oW&iQ4(Px{x#CSTjh?7E<f?qGC3dE2#{Z9md(5$>BCrAKQv1n1)?<!ojs<-+*haah}SaiZxCXHz7D%sw?9Z2x79bR94SPq3^i>p^n6Lnr%n_ha{V0HMPMm%~|31={MNf(jzcCbA90hbF~#kG2|3bGY%cC@A$&wy}$-Q#)#%mEGwy=pD9ow^oT_A6+RI#w*m?La6a4<>RnTQp$%+WZMOaf<={GsCD<kUT7MJ6IvFj&8n;}^wy-wrt)fRESK=m+c~M!wue(|-<s4a3)Uc|<_3yd+8$Ew8ntd6U~G$tAICQ}X|r@@EE2VnI2Jy~Bx*q>9BFGMnW#zu<q3>(qmh|vwWQ1hLDB{dj75RnRjsP0PCUypE{w0iNwe_q!*Ha^P<ESCB$8({*HU$|oUM{5rHQiEs-EL;A`#~}n&=Z(CywH9IIdkznxty-RU+{|I9a}t%yv_=sv4H0ktCZ~>5mGMc`8v%n%IVjYOzq-&@6V+Aw=Spm@*iSy`-tSLiTDOO2n!{%OK^hF2*sV+LhW6bDLi!X(LSyX(BGMio_u0i{zn!Au~x7gA$dIj^a8=9RWMG##CkMvZk?Hn}s!wyKDz*i^*Ux&u=<k%jc&s@|@ILexwva`aXX)T@N$L=-m!qob$n^G&Xzeo`@Xbzl8I~!qGr}k0>T0ln$EWeLsnRKVQR%=cj-X#`oYQo_->5D=Q^@+%B_~MrJAL!fmSCY^H`X&8n9R=RPtQ5_=h=lrEc2?~uwu2jD;hSe^c(@TY4zX9ful7^2@e-<0uTlpNUiG`jRRSw`ow`#tJ0I^&M*5=O_*tA@?_exq&B5$6%Mp%B(Wui0gLvM8t&*!VRQ0RR91lTZK{ASM$D#NlW-oMus&=?C;dNRtZ?Mf6ZDBu^n7#6plTP()+^2mlO_0K@o9XAAqx+HN3k^H2)5pO|pz;(QYv`yE^|T-vBzEA<-K8Jj*k<c|d&@p4vdX6jJLLvw5QK<{<BA)K~Q!WKjk1QUpfU*<exMTg-X;K<m21T{JG>ZW=@Z1@7u<zthGQG3Xi>bV)As6dw3z#=LqgbnA(C=uIal=J_!aNyuouNGVOYno^1$le9lt=xq2!5D5?mSFZ+tw|&Dkc44?u*w5?Ab->}<RHx1!GI2;TTPgL3|0GH4YwnV(=I^pG3)zKVs$KomIfX44n9jWk0SdGEgBopFBh{$mn?yD-ro|}p<%yQ1o8|-1Q@Z&H0gE-qzuhMTcaC+^=^sUl-ofDJMEYkYZ8ELN@P?BxqY9U)6?KbOwjBe<^Oy#JCF4^tsj+1*D0)Hw%1m+@(BqE4IY$hHgJAf2PR3lU<@XPl<Hy#(gtI!G#Q+!)~#STc1D7i3Hx3DGOvB9j7oprvY_CU(1R2tt>dq9HM2sce&42k55dA0L-S80OJ)=-&VMa^vhoPpB?}DH*-pL3(n9ztz5E+xkO?isfwn))!lyv*0u{iNu->x>A#oxFpC{qK=x0(}sF;$B;5EIuASlmAC=xa9tu1;k)(>S|kKd0ms@!Fkv-KB3pYfw_(ZS~+P^umZ(EVxsgzn}hT&JqlK;VDXK5hbpqXgy2jn=s-AnM$-py$T6#*QDqhvTYvjh{BWm>c(;ijQ6=hP#$wS4M*+;Bf0TAQZUzwT?wXbLTEoHk%W1!U85zT~iGe^wVycSmAVnb+&vVp}l;CL@I5*z^IYc3cKsEk94^mo&fTVp7>f3OJjWhR(wp*HHZQd3klbrAR}P#>M^I?2d#~<+yQyWHtBPaTE>0meR-1Mj^AM|5@KvNn$XH!|K-Df#qIh-h1}R5QpoL-W^Od>y)_2J4eR~Rx4)^~jbv-7SCM=9EOKuhEms?a5HwNlg`I7R&0O~JR(-nUXi~9`!v976V&&dvE)Hsy)$z4&<c-=~5F@fGCL-pIWP-sIHmpC?0@|q-Mq^Y}mmMsP({Xn^JANye7xGqLtWGJaBasGzHmLP1fxsy`p2Ont+;5wqD^Y!b&O|pgwR<TS;9{{&7=zGC3HG#oTe?lwqVMmY#VJz;bMB?AgR#tQX4KW{xS#Ug)U?@WgE{DXXcry%&NlfI<y3VEc2An?*$nlB?XJ$xeAER^LpTRWVL*~&E>!chE1h!z1tqap6_VW%H-JuUlopC;4fDvu1?wCaOII#W#7L(dYgo+V>_HMX_+``Ap+R8OshJ7?1`2|Zgc}_!sN_aM&@4q__uhu4&cZ~1M5Z{Lftv?m-NQKQad9EqTNf$mLm=LU7+{-$4X+o;NyP)&?!s}T9n+rBFikW?I<%an;1OEriYnvr$k|fbt?1OSf9U0gM&6A|sGfU?eCqq-{4kzW4*a;{3r%EOfd{MSbuYGuh}&XsF>f)Mu<=yj*KQss>Y?36;Z|a7T_TOK<u)S2<bTUGb)hZ(O{X*5TP(=bCc(03J~bm$ftMh=)HbZ>l4daM-!>;5PQ0M^4O$rppW2r4e2i<SNX^5=l=b}vq^xAu`6GLQW0OPlgce&9Vv520#(<=r+igdm5p+Reax&lGGAJvc#XbJE6_xt5QrmC><PB-&M27|J|6HWwz<k@-<uqkPrH)m}5br^0;*kw$b&e>NLxKZl-XYLLmb2Vcs)IQ_ee$b1&~Zl^8H|BcY@amHq^AcFmp73LmUT2Qpm)~0uzscv`#0xyP7=Hbn~J((jjC!22q_Wdr2gRhnvb2$??^I&1_0WK1oT3$TA=D5`&po5E7PpRf{l4^9kwlE`Dg6|!GG2|ZYq&b+l&ipENE_iV`@c51W*9&K{?9`P{>$Om~9rbFrZCvIub0nUH-$}1p@R!5remxyFFK4U6s;fgT;B8MFzB1*aH!D_F{)|#{XI<%Kf$f<Ja8SIKQ3Ub+tTRgemKJq2OV!Z*Z_ZeMh3<Cz$N?WG01-H6%BuCxKG>+dKrNGHgr;gHrhi2&EQeNR5?aqz04OhEgpl3t2t*F^qL;i0d6G-8Yh-l)pXI_*GN(ra4Nr-J{eC&};{EZ9lAMd+3%IqC)%7K03WXf?|jM$f6xfA<Yq58zQMu>)wrO5D+kWE$*s_28vWfYU9ZO61%<cCE!oaR;h!kPkQ0E1C1q$al<O9p2N|HT8mqWf_D$brKxYy+icNI$48H_Dx5~o0LLThhsOh@bhsz+S{A5NqMv*my=ANm5AFo-kdFMD{7@pd<bl;rSh9<)4H}dAJyo#iACQ{;!a!6(xj94lN#y8Tag;&(C{lr9@rqrIoIda%u#{%<^<PONDmsBZAs%bTgy-(M6gW{NoTk5|4f%s%cn@mhUq*rPXYO@vR#UXu_OZZ%=&}vCrAw;vP$LB`r_t0bijTG>8v?_k50dm!m!@73A7I?yUP1KIoJP18POgj_@eSf@w?IkLoJ#gk-pg|r+S*q9xp>slNb_z|1%VKVobvFTFdvY3d<XG#{44?(`BUnfm^b2skqB?#{*u(^w%VR}+z)CdsugG4un31mVhD8KMwI)7%TBV<Z0DJs9Xc8(Wb{(&m9e@A)ITRT!3CEpFAk0T4b#CTR+oc_r^Q$W^`qObYjd%KiQtYERf6e|w6OHu?m;<m1&frzLE-L^-=2I6$7fPS*9tuM!^1g<-1=VjKqi4OJ&Gh}6CV|b+{#4QPkEuv;(GAM7!!AeOTtUDPVxwLJKde;1>i5l3bvBC3F>4p+D1H0v8VnW(;_Z=De)$MG^7@Y<qL7xGrYn*Zu```rG%N#96JNI)O!yI)V^~wEJp>obxXV&`v_ZgjZu}gx3hY|@D?x<vi1Gfs_0v`$rT31PD-K;dNLgjH2ECn=)(qA02iGn*^H=#<Pm3x5#wzpi(vy`Jl>n0QklOFoSgl@do}cWzi!kCi>t_JGgV)sroMn&rPlsHtC>qXym?jGV*muE>Gqtm9ExCTtCKwh_==X5&ZK-yZQ%=mE^LDKr|=)blZ@hAEr}!dfSab>U<ag@%^m`)`hO#jwr#f2=(3P~*FML(W#;;CeD(#&A#p)I%v<~n-=tSnWC=(Z*Zo<hE<-Mx1I5A}?R$5mV!h5zvI~F?XO#k!Uj<3Z#T(|<0T4WI!CeuWCjhgUF=HVGO6g2WO-Mp}YEpTxvcy}%{c|J{xg5hMH(<y-A*c5(bNX{gS%|y|IkJ#ZiuDlKV<FP{VA(m_I!M8$y|Ckotblw_AqT#TqVOKoQHxpWs=^9>NuzS4CdFKKxF0@R9|pQ3dl`(r;o}xw=A$HS;UR+q!VM-ik#Qk33ik^ovQpcNM6e!_8uL7g!YgRqW?yg6!?;g)b4(4ItkK4_F;lyWZY%|2le!t4S=Qg22zE80B3v%Pi)|-*KAZ@)(23bDX=d7)sJ1OpYaUcyGV+u<Z2L5M(W0Ltu>=^NO!(9-9@ImoX3aR203ftpED3P*W4{1E&OcuvGIUn8`Jwv(3HbuJQFwLd)Z>ZV6W>!CqHzLbzgP+Mu=`y;84czJKG2Ya7XhW*)yIDkl5qbx-;k9mE9k6OTuvf4$!k@A?vQf$<=eFI%d!pIh2p7AMd1}PXme~g&dX%Mrx#c*&)a=wFnVw>FYw8Pay(biu&hP$#8gN7mOi)DGPXB1Bt&Zk?Aqh)j&cRnmcu6=hjN4zM&eZcRv_(1&6p8l;U|zHy2{fNO6428DwvQR^9Ja|P((D}DH+qjDrb(np?XMq&FNIkHP)P-DR#3(acz=Pm|4V9_6mkAgjYkgvEy~f-}+dbLlp4Qj$ah`lR42(?7R^_daifp+eH7Y8iNEf+qTi67r@R}(6`h(H4Rd_g<E|+i8&<1xpTGlu#EgXuxe{-H{n6=3zO5K-nXE*mSMOP!J^{$KX&BggE90D7!i5o&>14t4;Z(8VO-qdElFX>FYf!+7#g`$qT{_yyvrA)A^V#!4Epp*-=NsUj(cKf(UL=QYJy}$(E#^lUuz(2fsIV|K}c%cblgk6e;XU(dS#-)xK-*PXV8-?l`j^~PoTUt9v9ji@Z`U9g?1Mmr<=q7-!JGm9w#pnJX_wf5aKiZTO<bOgGo;EOZ;J+K}QJ^$CHC_rVzDhG@TvE9f3~|lG8R)=z<~)i=NkZ#wPFdTE1@>>QX@&&K|<#<cZ6p?C6y(?`$VvL!PLLUnQTLl5&)05&D5uM)ql7@QaH+%`VK5I(ng5EQGHBzgRPw9`D%;#(v^rm&>Yw)KQkt6zBaMoNhdSUp>411L5z>JzOE86=Ftu#t98~CLl4VUmDT=NmzT4-jdW<|JmxCe|t`*ay5a`HT}~e$E+i<^z#HDK=AnHQdP+rmTZ@sa-A3LXw^n-yA@KQw!aJf3|ocHv~VC#*=|{h$Li!%-EIhDPh~}Ab-IW_PE*)C%54OBy2SV9cGX=MUOVk8m?zMTGMK%)NgJTc8sc8oaHY#$0RdREY>N7S?LkDH{ZVp@Itzny)0g=G_T^meKmY(X0Y__l;*o;ANUX5yJcYpkkemGyuavOHzSGB&%Qc~ZYJJP`EeaKq$_1{pv<E!vm$)4`J$+970);b=qZE;6n}uM*`=Si}S8Mkq#6*o1tp4S)ZYd(<2QJ)h=@P`YVHQ<&*2ZKN(+oKCBBJ*fj%8-`H#ew31->lX+D3xei=j!9B*E0jP{d<Sg3WPO#Nm09a(`R250C!V)g$0L3sv=`@BZX^hRF}+d5Z`^V+!j2Ab1Yahs}U&2r<c(sAhzEOehlpCWL<|sc(O<7-6e@YO^zyjW*;NT%+#O#e;htg;k*ZuE6KKhwO*|C7W=RaI0Pd<6d0VfsaOc_jTGw_nv;73jt!qc;793UvSP_uyXGgGd5h6YctlLlHK=v2MF}nFzQ^EZx&b*wLe7@qrXA7cCh%aFGU0K!mD7boK2erFo1y_3FkmrMEPb8;DD?qETeFgX)Ejr0|-T02J~i+T8Ll!*h1fG^xhYikr-m9YNxa8oQ$!k)}YT@wHavdt8D~8*_UXCkb_<%r{%;9&;s}`-}A>6zeNbKrI8<w3KWzOxy{wA9BZ}ILh^Ia7f481pWkXtlNCU*@Y^qQj391h;$P_L$&xbUvpPH<n+Y7bd$wYm%9Q1>9*??AiJbxP%G@Ki@UpxFgYw9LDI7q?L|HLKKsRNAme(SfXw|WPL=rk?6X~Un>$2CGPi&MoV>3(Ux#%nJKo8`wI{{f00C_3Hkw{wUG=KSJ`gt5U%EdhX#`BsZc<>bz1}%sH7<t}Sqz;g!%RiO`8o*ck`SlV89E=s)d~xodeZt^eZ*@&TK3W@z?Qk9BfS4TLSQ6;RQ@hj%hw39T3jeFz-Ewo9h3X^-Km98AAf+^51`nz5w1C4`Ic5K=JonFigx~@Ep{R2fxb$A)K02mFyh|CwcOt1MWn;lCP7t!9g|ejQ?_|+K6t`8~L`XcaWJdx2SXz4-72xY;A7EQ<pEjsG*=>P}#v9<Pjyk$l#T@6(0dFZcwT)fkyJ=t)hRJ@Np(BoWyTn!$it3#~2Qd8+b5*^QhSmE-dMia{MX2eb<m?=?Z0v@1`XVyEZ1yku{Cs=baO0cHU$b@MI6xOYgo2-PVQ%ZzBInA!vXvemH$Tva#w&s#tp>y9MkKda58>@XyFX37zBX`tYaXuXq(;vr<sjy(%>=rfCQFpsE>snG)f%f6uYz;qwpX7H5LqS$d{RMQVI;G;(zjRK;SPcDgVmrKbq_Vw-H}WooOD>G-4Of~x8BifnFqwAQ6y~RWw8kglJQ$&ffZ;xB61|p*iq7@rBZY_i5gZjpn21yowwuXLL@{;(gf<$QP=!HV8cahq|9#r1kXnlj=+?#s@742WvT~wo~gQeXoVR7J}V}>rSf$jE$WSfjKAqVwdnDjTa+GJ9U=$g!Z^01*T10XpO-j;x-M4-T+lNY#_b{M8*;nHGwUS%=}*bTiRe+MHJ96+Ks-^$5W6YIw~RhPuhJ&mARCVs7h69|)Hwf#24Lk*g>PG$(24XSqUN3$!Uk-~a48Dh5H%dkS)SI22_DXYtcI6Vg(%yK7bvEenRl}{q~{T15rfgTcuJir5&b<cUp;376bxZmawP9rYJ(tw>9)$8q59i5fB8UhC<*S5m2xGO)!7_b?Mt+D!{TKhgyV`u4^=$o7_-|aTNTurBOR{(KQ}{NKsFHA!K6v_Skk;3qu*_eVxM`-lQaEA)dN&lN}IFOVlX^fA%T|ROc;G?fq~dz6#um}AA~Xdc(0`%qjT`L5d04cX6VBW)Utt$bCVmL2(DU9EU)%<;kj1kB%^5{3&`2e=hR)(;%pt72+?zuOp=uv7bdlY@3WBRcaST?2`)#+rH4;3nnT_J_0G>aU?e|EDK;>|5L6j)$T)L>F76z&e8tWlJbrV>i!~7!Q_PSb%JEF6H<^dN_Ute7Jlq$a%er&^nUD|^mih7pB~mOpDp@V~bgGw`g7`Fu1koreR_ThR?{@b4!jM>lg{%tNEQdCph{%&@$cvzN^e9WwYpMNvKky=FsZ=OzT0M&)GCzw8DO%-7!-JrRmjQk%*;^&cuDe!jS5~TIU~VholtIm}w`H_iZfGE2<~rdVTx!x>t3#?!2miSqy|Amx!(_H}u(uRRx;Zj*=O6k#bF;|4!P*M2p(HyOja{{VR?l3wcAk3Rv$Ne&tBr@~ViC*}3w&+(d2!>Wv_uRY>oyg1ugWq$;h!TAOEd!ua}HmdputJibkU)!k@YGNX94MlICP}D5f`(FX~dtLfB7Lr^m*l#uf{|2=8C4LG#n?sRCMA4V)|IJG}`5;px~}$KX9hRZ`i=4&OT&qbyzgkW*0$hsI;e<1lQL{0YG_(0Ln7UbB;7SR}9$X1DX2TV1v!=qf8cuNmSH|8&C)fZn7t;8i{)8^C=n7lDkUPN3YZq+4}BmuBraGTWLWR0&W9GRn_uac5co_f?5wVH{t0z9idFk14jD0!jp5b-e96b39Q(Lpn+fDE)W&GT%^J_BIhBq4)JTI{vU8z?qp-u??S8mufKnh=Hld6;3p$cJha|wZ-hXR9=u{BsGEc`hQ1F0+hRFO2mL7FDCZyq0A*lXqQx#xT?ial4u8}E{^6iH*bYK<i=xel=#y%)yY*FykkHb7%6hD`5WV+^_?I{eVSIH7V2}>NBAn34Kmyn#Sc|KfLBh9Ni(b1B%?wGAAYlp}tZ@et81ggmEz7Q606xLbF49YDQ3^=GSG~SzIYOpSXP$mi4^M_gG)Q;gtZ`}0e%L4*_m@gXk6xmr3dD~m?_M769Fs}J>dU?y+ohgJ5Jv3AlT)I>W_j6!z;~f%J8l3v@BtDg_-~MLeU_H$k2#d9))AOB7Tn~TpM9jSqXUhO!q<vJ#9JHXn!D(JhF;W+05l9N=~ANE=YyoDaxDP;a%aA^5ee0l4qa29S1}S&-(7wMHU`yhMUgB3fJ<oV4iI>ku4G%7WUz7{niqD)($Q4KN1l4(am?MDUpi$L1M<~TN<Y9rE12chH?br%C)^%0D_jXrl8VUc=XG!saY+Ol-D<iz6^%&;CJ-{EBQhCL9tJ6so9^Mz^Z?wmG2(8v0Q4FL4NccfoN-^bBe9)kOox{y)p#+|3xGvTnQyGJAjmmT66wpH2O*G(eQH5&t792ZZc=WV5u^lrVx1+hVQssQBPTiE(9*hW$2<jZT-lYHq-mf{2(}uN+petksB)9U8F&Ry9-^BN0}cz*z!IB)=lLN(;x&M=!i|F2vH(ApOOZi}_Y^xHHsiBQK7!3Lze`*OLar{pnNj|k%?tRMA#P*HxXS1aS-NI^GUX3M_0O6w^oKgF7T@bz2_4c@?`2yu{W2d9lQ8W|>?uBMH4?QPb^6tmbA?xIHLyE+l{6^LNj}(I1=2yZk;Gr;9$VOUI9bbpuT^<dux4#@ae=}=q`vO7VkL|{1oQe^B|N8PKgDUmp-JQ?Xw{^a>6)oyc0$Z2NT!gMXurQ-s45Gwuu{q<rlWKmPy}omv}i^rbYw9Q0c6;Jmt%+ioN6CKoCNh7f<%A7G+*d(_L;2?I?3=O<6(k3KXAec6q0o$#I>H{%dQEVd6&^%#$zkEwPiV0slu2u3WHqCSp!$LAlyOyx3pFpobw$zoV&XeDWlc{X1P&8C;K!2@V;S|j%hxH<{LADAjji>w(R9`5i;*mRYV+m7;sm}x5^_e9Yen07yZ>x(ywKh2glpWhD7mFc}tuEHI9(nQ4>68);=Qg6(ujl-f?Jt?&Z1)vibm>ELPCv)tqG^(PfJ-{^`3bSm29mV<}3=a!Ln;4^-$IBET0PZtT~JG~2NGI8ebD&IsBSftb#{`n~Oa1!U|7sLK-kcQI3_PJyS!7|)q!5Z^|KO6q(nZbnRlDz+0fCh*B&5SMZ`(+UE6C8!BVc=*-<FycyN-Sx=liDa|@Tf@2H3~SuMr#%rwtY73&xk0uSK_In+52wfnSyX?>lHM2QMIEj%rxXY6x+|s9U4O!11wPnvKr?I0JVI?!FAIejbO^;Sk=xU`(hA>93V;&u497q?Xe-lh;9^wJj;Kg-4y+B=j>*6%+!61eDTmxb<TCMvuTlH}M(j5uT}NxK#hETf5Ls$EAx8K&FTtbO>Z6)bOxV|i`~2?gmzXjh{hL?KsUb`C*F@<+=Z{I~Tt%PA3QM8~L%FJ@&+_zkFG?<fr>BA@7uco>iEtH2)mm_RaYQ6AfS4Fzxsn4TLZB3`bfppWdv?E}4_RJ#mOM}?g<0|yogj{YG$_KKGw;YKu*#3kGRvc<a;pk#M2ZPQ*f(t;<S<*!x?<qqDa%b)O&Zl<<k*w&OSHpfOp1cEd-l+Jb{hk069g`(<oaggn92=hMHp=tBc-vyIfo#UUb{u;%<<9Tj)@(Tvptb9wPZ{c=#97x&X3f)#3V@W(Mi@ug~0nP6_V3rq0S&N9jdM%72qJzqT*0uL2s_+XH~Irq{wyotrL2#2wC=!sRDYjzMTkci1Z?rc+X-}<b)FPD^E*?;+B{o6grml7#(sY^bUb-#wrZX4#~u|Q!%i$a}nFhkUI(Z$TOV6P0-CqNmp63z>_X%1~yM?&94pOi$36wkqRs?n<4k0q7te9N@TNAYcqm{J-Iuaqh21NnV>9=bP9b#AW<#+CBY^(WRlVVn9-8I8vzpCv1=eTXyIZHJ}(a?XeFs!!TEN?!Ogpa9%Q|d-m&6y!Ny#&^<Aoo+iP8}FBN(#%SQPa%(H)|<uCMK;bk})8M~Jf)x_d>{CF-?r@YG`Uuf5cHAk5+kFIdY%cd)&s~Th2lLOfuOkB#W5nyh@x$|sz=o&UT<V3?L;3;TPx}ct8Wp_IbwPL%d#5uRquJ+0-w^!>_oZO(`ODy<u?+lrWG9jiJ=l&Hu?p++(x}}Xi_^^P-zvJrNbe#2xt@98CwYPwi0^Mz3X{rFNd`!e%n$$C#9b1Wsmf~;Du$n<Ov2y8jXN9$;uCIe7g=i|<S!Y}O0rg;kzAP+Qo^x2cQg#f(O~hy%mq#q@yh>kX+aBP@3qFQl4N@&(ZnXs9IjmTxhbAGBBHmNBy=3AEnLaE)Boaw;Z+>;bd?)+VYb>&Kt3NH7a6V58Df;s|5?6LQr$D{>BvY*v0gTqJPgXqnnCck&Wzt|m#;-S5C!Dw_W~zrbhe?D9>FG<8Q#-sTl~Ech1hhCU2)wQdXnuu)h66t)Tfq~vV@Y=fZl*-bpZYYv0~ysIqY}M!+Mn=?;&FtK+P==8iuT5u)NEejE+H?W-nG&}@ylR3C_+$9G!>+rS0*R5gZMCH6usUuj9{1Xy%S<z94+1elH?e+WernEhZ**|O{^XjPk1PKo7~S?zq^Lf32)Rx@2WdFRp@w5U<fgw{_=rzj^Z!3Gx?}`TTwX#BMnJh4l#T0+z72Lh*j4NR1h9yJWB^bSl#?xXoU2Y8Hp64)*5$|Sq@`foJS9fP3P@a^FLRU6?rx**vI=#XrY~i4O&D>Ll*pDmj-YXAzF9%ZnYRL)J|zcNzjXM><%)|3vG{H`$-L73sFBU8!L(HGUD}85z=52PZL65+arc;32{alXW=XIf}8Q79eo2mnZl&S1sQb!5&~hzyK=B7w(Q7?`2*b~6WM!HB~7?im+tOM0i16iSvBf;E2#%upeh^FakHHJSUUcQa&BWK(hV+xR(@qi-+=WE5VXv<ttWh+me>AzckF;xCIzJ=ERA}*_o7$>W};+3t7}`<3+Ui(ka2g%oAS>jbSM?)Fr)=8exj-Ym7VWFKJ-ty(>C}7O1y)pE}cO_!Av91O3#KhoX5R375NmE<hMIbxYQ}TN&06Hs^b4R3J-?Fy|QwhiZG-}{wB3lVvl$eYA2RAv=DXrjO>h#KL|2}Y}}D0#hk;Ic4rx-TumGsIfH(Yy_3yKm}w>QT1=*;tZQZX?w-BhkdTle0%sr_uLviuvY}V_5{AP)JJFDzD%Vi;JmPeg859YMz>l}XTq?vZLpT5jQxf$f6P-=k+WaY9lli}3f+?~q!C+A-Ax5fOE0&<>lyK2t59bQWFf?{zo|?nuIolcLkePy76w321a-Lc5oF{~&M|;m6Ap03@USsh-o#gCd-cW{E8?s!<M|$><h4c~L!XPZ=nQa~wf~NnASy$2dU~QsQdr^X1u58wasEWF~H&fRyDc$gQ?E>iveJv?L`GHAq7+g;%+(qBQ25HIuE4d)TWEEqtzMs+sJ6U`}pAsNn)&xEbwr^N8E(YIS8K$Tt0q4c!(wG$1Gk}@f#j#h}IW~JwoVKiz0ghqFG7A(TL!!{O%-aqHW-V;IIJFjkp8Q+zlR6JX-cH&_!vsj5S(5IEPDTL$%K_6_3fIv44dJ?9$75l*=z*Hb?ebU-Vd06+v}a!Lb$O#eI=P+!1-qpaJylR#X&-sVN`DC;WD-woq|K3*>v2|1QTV7q>-RV>2vTxoZ6rb$a85~Oj4Ig)&1egbY&5))OyO9w=gnZs)(VoLWx<4sb7ZLoIY_+HT@alkx%f(YHJQ*xvb2!QZLpoG$ytN~i+R)>j)Z7<P|(d`e}s6XSgy$|(bu+Vc}8%{%9K?BHoX=vQBAg6ml-|wX<y>g<OQL(pU>H7jjzMun9|l=p)yNqjVe@bIYx=mRSAZey&#i|@auAy@x9t=#ZLnP%qJj&WL{M>ZK~^s*%#4I<58<TBI&<g^;i86nxFJhMZH7WN!DvaLCL#(I;7AQDfz%4<QWixii6a75ej_b>K9|?zMz4HKSE77bHxKMW|vmc3Ml}P+h&MjOSejSv$fjw8nZh5*g``tz<!<Y?o#EEAkL;~{nuzucDhdX=kudPdz?IgASK@11ejz}_M@Qp5*uwZrbHE??m7d>vF`HdkJyKoeDkfywNe6?c+s?xBcab(llx?qA+tzQ73z)vJ*fE~<g~q&NUxg!njVvmD`h2XVe0r=p0h`hYC8E5m~jRnCeZW*$fhL71?Y$>(h!0ui69HLSuhN3nmqzwi|_#q#xsQZ%;n4-jw}D5tcsG_o9Ckxj=E7)3YqO^TCdtN6rX%e4|V(C82^>*ir-WELbqoxxbX8CGBO3)1>oeV{hYzv@o{GVwgs2nz@j(7P#{`hf6Q}pg+sJ_gQt`U=y0fx-Fm#Vf4xU)i%8iQMti{PKn@}Yx%2`{Gt+q<#mWFiH%p&l){g9Q$*|-MF|ZLs_30h{`T2&NhC-etiE1lOia*hInW0}J)8Z<ig0P50c}1=P8glK(>8r4}wr`z)qc-eLyF?8nwbcPoN>+}2>JYse(sLyM)_aHk+eWIPCY&{{Mmp}gT6<ZvE<I*+VHjut5*_g)n^u{czGa3fG{GZcmn$g`#<qAGS^#b{`)a)_V9@Fx9+>=L=Mhh_EscO(y-j;^+Ea=JplrK_n|g*gLowIupo!1GsYgR!5i3<6LwO`7xb?-T-pnx!;N9a>D7*VWM+0#Kjz9sZKJzB?gesAda7=_OY4V7@W&rsg9QiJHiYjAkA7l3$*RB-=iA>m&K^)CYTJAtnt&-O}#5@1(19L86Mfku2Ha0kVUayC}9`t(B*HSBCylWSgOdg&8YPJ<F!H7bf9XK-;b2$j+k;k@V@>sf;@C{r?sVtI8>fAkN0-L6U>%7X#&yqNgsE**7$zraWFyP7WQdv;iC}T>pn2}y=R*^H6NNA*kXsbZhp1~?`S9+q#ok6?6hG!*E{1^p0>z1%V@9V&b;97Oq#|)KsN$d=^NWF@T-sQXep{$kLU#|3{^*2R`+bwy(MRQ6yW)EQJIH*yl3Rrr*6-jrkF0X}%D-L+G%M-t7ti~3wQ+i*jIKUJo1~oaZIoNt@hH_w(x(Qw%7y07vIW|^*!AJX$PpEY4;l4J4?o>nvAOkU++B{cz)x1e3LoAr)`1t>*d^UsNN0mD(dL0974Y%GvX6BDHX~St1N`jIth^dLFOXmZf%KV7O`DNwC3TY)*CP>7u{{@jbucJ!mFPQ;kh$xPddi+Xs{{EzCDORAI7xmmgs0#1MW-`fM2p%#$4j`>oa2^I!80jMbA>k}fztl!fn@4;AS<q@&*(0e)nNHn9h%<}K2e-ZmFuf%)Nq8wq8(WP5#rr?`GA%uCoec>Aw1fhB8jB^XAYnDX*^<ttn=Cf^&<Gh@Chq0ruDY&E<?zVzSF^Y-nlH~{Cepj#I+86@%F2wBS-2h<dXvwjZ~onHJ!b(mNb9)lUf?hb$Ed2FN5VAaN`$Gb@Ee!M#H8ZdIQ4a~{L79<Ym>>Lds~+&fylS|2FBHzzcs*}6fRDWu}Ot&b>#15OO(MGNXY7ZIf4o2^x#M>h2LSQjG>d%M%OTd`dedN#znEkNWPHZW5D_lF2KOnkB2F>VL!c22IB#&-GsITD`r25t1@UNCO^KlGemuuGv_xH7RG)=RQf=oQR}3Ogc=<N8n54&Od3oH0eI*o8X&Aw+QhJQ;e9T|*o6hZXobXgxS+3|HX(Vs15kA=<s?9&79uQc?1RKp`4y%lWKfVtQ?!)FN=*=%MumDE6Ak*Tkc&BSeD`=n$-)qnKIBZx3JK@K0e(satyOkdlHBrN4)TtQFIrj`68ibq%)a6CXNYFBSkUAm4mJv><V^J3wG&9G_~Eh76n&w6YC>!=uKSWwwEj3E#Hk`-+=7b~{)|hx&11Z@=Ooj@_Ds}v5Y`TY;Gz|Wvq8rg4U+6KeN&akp2}`IKQ)Eo=dB!q&76tbVvKG8!=@N;wo7A-`ooRi3yB%C^1fBE^GJxzkb13&w|fYK%y}9svIygW5cBmD*trdiZwWgQFLrs&qDPxJ_DBU$o$S?M%Si=C12QANZBP-wt)^NwawsHfjLvuj49tlB`m>!<#c1UE(X6=5(C*=7(F6^tQzCp1h|-bXMM=r0BZWjXFX~Cm)NXE-8432&WI)&rXq8<S=RAO0fLkeQ<$MV&I39H5BDbDCy-U~><yW{cxBa0uq3KeAg|$;q1eTL2hExG3xY&kcXvMphpu#<bzCB?<9T>nzT|vC0E3>tL`Qi=-ZEnX+p53f<TW%mP(ZE`Oq<P=bf_c7+{3+n+W39?m+zgf_HV()s&$+~FHA>BIl%?i<*&;rpn))*@MY}4cF(Zj6#y^ZLRAmb2mfbywgqdppvYBz3p`Yom(l}%0?30kK;M0Ji?(zvw&(Wv|$gwa9+YvCQ(gu?GpQ3yaeD;0W055=X9>c&K0g9qdfG!*5Su)-(;b_N?Y0d7B9R&wrV@gx)c~qRfBWV|f4bf)vWNY|UBQtWe!9eU6yfSjA?B69e#p9j;x_deCH(%FgcTP<5^2sen`d)H-Y}*O1>zyzmJ5D1MVGP5vd0Jl#bPc0q9eaCSsp$IY+@(QBW(ogG8X_Iz6>y7<cq-b(#|nrl%NXxxZP=0KLi}Go+#}IjBj0RoNPxgW+_~`cJRg8-Djf>gRx~lOacGObDuJ~FiPR-m`jtmK;^z*bRv>^1L)ww&!n%i~i|2!tkuyf<;Eio+lzfMo9xe;dLd*<OLe&%dmjkC3C>Yiai3y<P$+JY_QiArT$q-Irv$)p4_$~J)6w*2lUz<n*xP0nn5meqX`QA<w=kMR@h7P!}onNi)&GGY9Mdwlzn3bv}aAuLJrH-S{IvumDW3r$ChZZWw_0rkZgxx%tbFW55ANX%ZqTjoZ4DDnmQukD;JDG#B0hxigmF5#ZH~oHbSiXlqXKqyeO$x612*vM1t-2bANbx?LSgHx*zX)wblZmxOwVSJzctPJy&qFOBOv6E6P);o7`&Q})kIz!mS{%Irpa|c&1D+jK;^Yjg2KIxB1KLv@Wcuh9e^nw2u4O16(0qe!r-=w;mL#=!y|a_Xu63adr4?nUWIgG(i@t?!vIFUah73SqLn%&J9wRK&%a{XKQ18eKi|T>c;U8J_b@;I#&Tah9!5qu{pes0gMEvXwc7cE;5Kd*lgj!h_A=#h0nh0U{`=9=}a`XG~wLZ7$j_IdYbzT-li`d}D#Ar@M%Fda9Z1NUkDJ5ja`!x-qxI4=-=Ga8}M+u%!OgEb3?kd-!Q}h1}lct&xiZJF>U;ep1N~TA*YXuPv`Be=whY9sWM&3*HkxME2b`13_-QN@25Le%`n;SaARUEnSr`q&maKN{N9Er1egLUtYBX*U~5A6Q-%ET6Y-L*dk^HUjlag5EJhdG2xojv^G=;;3n$;&mM!XP&W(*zl?+qKPPUIEkcw-HU53xVKGSCB=9dWx>L6Sq8PU;?Qm2Bs1<bX}W`nZKSu&-I80{e6M@0LWvQf-Z>#=9P*MB*MhgY?$1FlK{fBont_hO*%K7?r5`)PJl92M+APWsNa*#9icY{U#-MF5-;gkIz!=<JS%*Vd<Ln$UJ8_pb)PL{mLwSww3>x?D2rpC<28JFFX|p{C28XMpo52EId*EQzjWqdf=Nt-HOy_Kp1>GzQJW6k>a>~JClc(-{7;4M6uBY1M{7)Or{;RsSvr7_!Zd?HNwVkb6JTOk_?{7K#}0$sRjGHw08wSVfxW~CQE;PvHA2VOw{~oPMG}hBoxA|a0q6lGfRm%M-dR$o4KYm4igV^{-MM<yMvx~m^mdg4{BaohlbT!z!a=P0uuXiteP7+3dNDG8{e{D=ebbLq`Jnp@^QCpo0nZq$Mn3Y)QwxJ7wg@5YaSd@i&!Jv!mg5f{fe+#j(GQMEENZcA3GDDC7EJun#jjyk4TnfQ#y%l6?Vj@O^N4fN?B8olb6@xd`urJVy&?amQMjI>(@LZN(Q^O<&gd+vu7GU2*~^kNbHYyXg>Z~hz)e7K-{B44AVOleJbLs%$swPVi|P{;<VBlOcD#iCg9Twb88=L#<t=%N!I&M>qu`bc%8ouT&`xKRX(3)45RVcQ)qHmK#eOlk>!Bk7ra@UH;wkvdE7<T<YXL_i0Mwgat{?s#B1#vZbDwvSa4TdL5TU7V;K+H*NIT2#&{7AY0N_W@PB+QUR#7bsTzedG=nI#q8yT~?!G$d|yICB*3`?<-;4T8S{Sn7u&)I_ZD5`-;P=-kW>3-!KhDYMljDh&fneDE)BN$`f0mA{iByfS<V8^qoEuU*4GYEfI1z+PBP%u=qdM`nCW~>tmRuq#+<@pgrjX3+d2GoIv;$86EcYwI<DiUV%kN0vAsP>v5@trI!N2=qWbeNS9`3E*M(A*yR-Bw<N)m^$qUgU>BcT6I^iq+gfM!#-<tVhXW^GJ>?FR%={l7LY?MKV-IJ?onGLixeQZo_fn%BdA7g_q6MG)wr)UR3v-N(vM;gT$dm7tylH)qZK5(LGK5=AHzoEZRZY;)3I~wCXLqu~NTG32RauG8a$adX_5TbK>NWjrbFvX@NrxM$Rq<gtwW-M+XI5;$~R_hk`x>JN@TWGPO+m#jUqV>lUsDP+-^M9n*q(3$K3}n|RNF`)TVQznSBoUz`pBX)yda25abDmVX8Me|+$bq2dA&@)#Xd{@6$fK!U<>AW?_nasj=h%fm135V4i_u;rTWh*0kC{Oe$vfiVJDju<9QkuidYQ7q4C_?t>B<sBK0F2GBd4@s2;&`{W8veqw*lBpl7!G$FRHX1778w!DNw{cnp49G46N-z_OSe9{fPS_wsFLg$Q7`yU#@b~X$V_P+@_8hwoio#syweWOxN$kSij(;(<LL<R-p|#z)et{d0-)z@8N=}H~y!7!HBVgqv-WpJx&-kD@GVx=y!yHVa(i4~3KxxBM^$eb<)=Gp};d&Ub+d#BA7Nz3|#uIJh1kfCUB$&e*aL*wHbkSs(4r7#~A2Fpnv;uu<giV<5!pyD^m^sTx5D-7460><)s*FI85mpQWR7ke=?&BE&Sp8EOJg@4JVhsoY=mRoSH>r{g*00md?4L`J9KH>u)^feQ8klHP7r=Z@@j$G^zQf010|^2C0A{4ArDt1mC>hvoTv1}FS_!JOLWEOP3GG;%Z9ze(9<%tjk?Jty@hQAuKBExTlkxZjIIu@!@NYj8@b+Q_*KgWE<`up*!WX<L)1Myzk^F8G#YZ#Ll5pIF2U=kp9;$~`f;K}sc5V-u=8n*1?u|%iu#eSd^d(uQ@PUu{4hhQ_#1Br0btIkYg9k5-sLaK}b0JpHGy5|?F_3~rx7OhI(ODMNH-}L%<{!XvCOel`38utDQ_#8<$=-)*i_mZasC4iE|0qa0m^-jmrq$2XOSnXpE2~x>1Q@BfV*1a8Dt9ciB13y7YKfPASQG4oF{Isq_xOx{=WO(p;*^tj5b04IV(AB2Nbif+%&CtmBAQGygLpxRmPzE-jM83N09UT?zLhIpNK|WF1nKU&w7(cH84kyB>7fxijT`nH;D{;4o6-LGoaTyU9#8@f3?~cGm7LB{L$_Kj8-n7{L=-2$y!jH0Rs@*&Vp#y8Fpte;d5r$D_>>H;_COBcuztB5$Pn(aDSnuiD@z_+wYpjOwyv+B7%p&B7&|Cs_S*w1Obfop)++h5(tq_Bfy|w)3TVo}sJTx@nrw*!*ABY7Xoq&JaQ)GLpy>P`H^Krn$u_pC+0?5<xW6;;tV-Ac?Z}ZF8|FEx-s)*tj`QJF<Bm!flSqNN04uUz9w6{&NQ0WBp3bG&e&IiM0lGJkrX>Zt3K0pF9dT9xS2mPj8NwaCP*k>Eu_XRnx=7SW%g!P|^^6#kX0u6<TdH2#?5yYdH`&%kkZ8<xu7=d?w<hM2XKAWDBI(Go3fxXV!E!(s5rzAeRAps~Il$LfAt?<4|KyM#m@dX`O1{dHzQejKM9ULIL2Z<r{^BQ}0KfQlVc=rp|NOQKn`E7$7KaIT#5e$0v3ni*^}LN__^%QVJqczlLH7P5=+>-W%;)xcKlBH{I*^WJ;DF>K1Y7Vj077J9mFTUUGz6VrBLfva(QC0VNH+V1Bu7TkpSNJZ>^)xm`Aq&^OjjiU=0ucOj_W0PPqKxii7`nZ7?&+c&+62Phz?PLr4D26i&Q&WJ|zm_-nkLvI;e)9H;|2d8ov2lg8&?!NR#F#MCfKbY<>&x+H2avN7)@RuBcGbad+r1@vmX4qXGYLxgHFpQF#%54I}8*amZJXb;Rf|)ZcO4M!&M;v>Y^u3qnQJOl5b1iy31Ua#w0iJMMJZk<sGLrVUx#XW{!oNQ90k3_hQhtly>-Bu~)OiLJ~ZiVk+BHji7suiWaFMXpEDR@kig4d$HQS<N)Y*47LyBPQ%@ofqIP`FxRG!?)73hu|e3#Hs&nu?fM8jBxqS5T<pv_G9Mic2;)n&41sdtr{9uke@)dvwW?PSLebQRfHX;9VY7M_WeMjF4!A<1m(q2<nmOpvcbPB40|$0D6N?wVI2yEOek7vXn?Xp&@g$Ig$RTPRjk}h`UlFfIBbgL5HFda_f~J9ag#G6tXdUt<f#ai@WT|Sa{K<Q<bm{<Lh<Y9lBN)+u!?3g{kI#KatuQbMSlIVW?5vRhC@1=TEdD@pWbMaXs{iL#H7Dz1SBIlsa1GMwPWr!v&04Rr9V8qRS``6>Pw|bMPB#=cU7JVwxCW=A2>da5=hFxF$f8o21E;sp#?NyG3@}d5Dq{}U`(3{ig=yNy=*4`RV!s3)43VCg1qR$k7#umN4o8=8LHOP_gELjftrBa&lnShKnJnsQzDeN6UAj;o*m=*Lg^~?emi*_0MO2_bpzGM^>ZPn&5^C-5(Jw*fG_N_pk6=IY6oI-6fM{%o03ExEprYxSyVkTww|GYo5hSr0T}oFv9<1>JFNkQ+8GD{;gH0NmcgS)Jqvk#s@RxI*fT0u|BzEoRn}b}H`07-gY6-;^@m&r*uy8_b)gRry=>o{?3@3s_X`_f#V<_VtOCil6PpV=OtBAIb-+Cb7G<@*0~X#cWs&Rd(=PMwvq8GWF~-3LR6HVlLz1$?mTimqhvaV6`@PfeI}348P}9*T6D9zkf)n(W2T3<Z-U7Zz3JTrEZD;kXV6$mrA@7MhEcwNlmskKg<Y9spV-qM&9NFZsCvcfvHPD1)uZ;@(M2Pn<6I_#jfkTC+_Emx^Zh9%9PIw3xBf@j>;aS)Y<$7tvI>W-=7F|1hL?t0~3=F)AydiZk?^b&HAPq%^tT)6Ti$dRR^ob)1Dv009{&<gvyQy%j!oU0;Z6>G8VNR1E7WK^Qil*Ut^+czh4Z1Xe_vi?&AL+fPc(l?ci#hz3pVD)kbUv&QVHSr2h&EF#<VpA0DymkFn{cahy|n!*^yF(G*A?dBNUBZBzz`g+h@E^FMT810*Ro~OfPc?jB8RbRs5BOR(XbwQRWB^k{Yn2Gk@=}*_9$OFbW?7-*h#Y*Ts;6STYFr1$@to{-tg}a_p%FAaNq!2@co5o&VbsBs;Ce=Cw7>tsY$Jm!+vHpX{Ki9Zr}w%It5=aJOcc_!Y>BIA0dq!Xu$`d4@JI>W(kjSlYj*%$1llS>);}9*GsK(7)X?^*sDlEHbw?~4W1BSOht{o9pq4pa~rhzowsRys7QthEpRje03e`a{~oc(m9!+T7rblggs{a&hL?bmZ#o3s#PXfVg#n;fTcX&p+KTAn@2D3`23LRG{x->fG_#kNT;i2&%yMxbbzfm(_R?pyKnl<T--b0;bPeAM4}Qkp1+UFnlRd>ExX`;xy)XwHI>PF(4(yP++>mpTDL2T4hL{`Ny60ZJU|Bj+_T2Ti=w=Ty1t|d$4n^ZM_J8p_VpQ}?w5281KsVWG5JRL6Ey4jxBxn{1P=aPCrSwh=4Ni2|1W`D&8!ybWlR`9-ix1u!j~p?hUGd}W#=ch%3~oTNa<CsDn==;3A^4Bu|MK1c3p^OGF7f|^8+Ee?X*{aR0xeh%-%jXDFzm+TN}Q4*L9Y)nr!z=QxW@-GEHRfeX||^eqbZy%2T)GP*!LiREsH!IF@c>dtyD~kvJR+xdN2TJR`wt!x|BHkw@HBz_;lsS6viRpLuzLy95#@bluWuc&#Y@5Z{){e1U2cLfJIWPi`3d-q3ey1W<|sI0N2a{i|I0*AmT?bpZeLv+dHIg9DH_uJQ%VLE-jv&t!wR%t`j=g3j&25^2P=dm{@heb7O`N>?~bVfD#mn>i|)!#HmkaBlOo(Vb)-SWi!h)UPN#T@Ch)~8_z$f1XevNT8p_>nM?&Ij5*%dtuc$ROqZZ+IHRx21ql=-`vN8BRrOh7Dq}B4D$!SvAE@_X6(;fOlB{-CQ$mm(wyh%p65`H~krL5^A*UxdOxkzRY7SFnDp-80N(9j-@R&)x^_<5<L%-DQ%vLTW*g_*le|hTW*+o<nKT%Meq;N_vQK#&bHsB-B^4K_`j$UT8Ji^nF+@6k%4j!erRs|*iZ2~wDCY3LxI7-&c5!J$js>}3W21=5uhvX{h+lw+2vRgLwW{_kC_mni?pQ4(3#$xY;M4M%Z<^ip&R9jD0=_W4tYABonl>)D<gMNJ?AIHVHNPE-hElfe1^?U`O%|?!53;u+>ZxtX=X|orw$WA?=un%{K>m43re~n^HEiu=MiUm<sM9_2D9<6IouN9F_o|eI#2Z4=!&mO6H)NLK?qTJTuv<KgeFfyL0P`<bgVMFG7%CWb$K>eU2ny$GvIs7-HGxb+X(+eOhSd136o!|d*2^{t{(z|fH`glI+L>}!=?IXQ{<MuFYYpC1#X~mvfH`RF50VfjG2e4&qYi_up{5<qD^Vz`at+<JAn^&gu!)NY<1w6&9<iZs=2OU)1zHXJY2vTWQ<*lN)C87c;0%#b^MtihWk-P@C6cGK<W1DofOfV_VU0}=|N+A>fIz}Cv>mh2W{n7yP@2_*@;TD(u8r{gCeP;Vr*j%$kw9jTdjsw2zbrU7HPMRpFV+{_FO+8%Zm@^h|tDn3N5Ko%Y8o1R{jTCp(H?9`eTJ^?ou4~Ig;v|-`Xv@|gD$*0mf~HY4v0%nFfd!&eJ07<Vz*@)y#U6j2;OBt5>GSM-c&YvsBR^NUq;kbtUnox_b%sulgbMr9Fa*~8BzsrmeHaRIJR)l!kvw4ritsTS)f(?o{nNl#>?L?QI{y_Iz&mdO!k|;@k2$Zu($;OP_lQ4KpGG9H&V}WyOc<)|!g6rMb*Db1TalZx7pwRq!t@625ZW<I*YBPSRJmbu#C&bK4BjtfD>BS*!xF$MyPnHWpu#W;qB+S>D*?}|@QCN9LG0m(x#cXh5VG@R;B#I9fBO=Uy#j(1*HMS#LA&2|OfyRzc)6>l6UbrBI<`L59>N5q(`*Aev+(Jv1elr5%eSTlH|pXs@LC6WthBA5lE1$-eA^hW!5zQ%rljy8)`D7Bwv-E`#y%#Y&FAl_N#x5iJrWVh?l)op`h*=XG-wsFLV4QLNp>wL*b5IG<-F5##JB=*hR^OY>7EdbA!JITJBy_@MvODe6oXtd;JjiuW%1S(OczF>m?!_5<pNarAGpy>aNlYeB;hH0;v{JKnqHWUHbzJ{J;?9e<;fL#hOZl03iACPQS30@kb9y{X90HV$r!{bY~j?tBYW{A=a#rUgpiRu2z`fx&Es)rE4JJhiOi{7BA%#qNTI6-E>|Pn4d)t<%_YNuti-rE0hk0@yIgfoJWJF4(**>g_?ZaC_6^0koQB43oq6Tof~Q!b^RO2)LLA*(efCy7QrcWSHx+Glmzzjd@WRDCcrbutpcAn<tvK{*uIaX5@Ac(P8sV3VhqxJYrdx8)w@K3g{vHZ$neIVvRKPW-EmXdx$}Xy9Hr-E!Vqt+M*QhlW@l?8%070-O=T{wR8kgB`B)=Jve54K+Mh4cy0>(eFEOMb!SiRv<bjbpkUV`x;8<Iogl3URlqD~wOvDP^mmRQQ{{x!BGEx;XLuIwCG{dVBb(w;NDrqpJRh@rW@%AemWRg;zf4!I1Uq})T@`rkt^U3tH&nJv@ttMF#G>T1b&$`L^YAG08o7vcb}17*gkWRNF&TR|XbQaF~+D=s$e>g;Cv+@K&kS8_2Btfb+>K!}3@zy~5YpGBFwLJy**>Oe)i@bKE93U`pE#CpO{B?|Cz2!sG+$|-OWKC`BpEY9o!$_QkR8N_*HwbfRiO=J)PWpW82F<YSI?AKtr5T*8PScB5q&6`Un34RBAa%_*`&Sr0iGKa;G&h!$H-$059duIh;yB??r8okaa^iQ$y=I0RUVL)P++KyC(sXc`O_6n(;z`QasRI9~%Cc?#q-@e<~q?wL3SHhQ$3bkV`I=O}IoEXLooEWWyZsIe;B?K&;J%7GQ9}ZLzZ@Baxs^{$J_wV4=ic1T^TK3_G$rXeohqSeOhviG%w{-w^L{U7J)BBLAuBjn+579hzp=^yat*Qp-fbnAxnYt#C8j5yHoG=F`0^U`q;Rfqb?JUA&S+5)-sYr!w@K0!K!(oT$aR_I>_$*j%XZQ60;?FVv6PM{;nDs5$(pTTKiY#&ptui?T3FjMlv#+Xh20t<gZT8K-o0m{@6<B<OwB!*8*<zLL-D`4F98Wq9{LE_di#WCxmFTO%nvO1F`K5M>Wm|xzG;*H^eZuHl8J~zAtZ?JI)cRajXJwOut%_wXCQ^p|>cM1>5O}h!N@9fq6Gj_-t~|niG4+reFaiZ!0%fEn&c~;2m#g)ix-At{oCH3F+Cp~kZ!Q|v@}kptWVMY^-Mvbq!&f$oG`3L~$P7#F0Uk~3liCoLLjz3ME%6CM!tA*9X<Swz9!x&3PkR;t_0A_XfGv(i*}`|TSA^A4#H=bP910(aXcYmnT;D}<G&Mx+#{#F6=crBlrmlZhenUsJvzr{itZ>$?|GESI!JAuS@`Z#U@I>QE37grVb9W!s4NC^6fO1qqmJ)Jddu71IF)T`}B^r+Jxf1<YdzoZ&&CD>9;ZduW4#>6Lc4@)Lqzt4;FLva;Pk0<9;lrbUHGp9o%8Vu$?5LDp;bRYn8qVRbGg~5^OUGstsc12Sn;U~H%Sc;&<o#E1;Zc}I|M0Nu>y;)`C4*}4?bkpI0rPpzc3cBGY8lG^gdZ&($PFdAdb454&Ru2SpKWdc2G<`>o##3Re0h5Y_4^(fDx*rL_&b(H8$V!A%W3wm)xiDQ7XVoJXa<nj`MaS$84E6$nQjBCn&-~usCmYm0OPD7@E}ma^Ne!m1m4(my_i>GMS{<^rZtz52S^}o3v#y4*1~>^OzMNN46Ay|iya@E0TK*`mC*ZOO^?qv0S*&jhO2VLc@X+yHMt6w$qI=*@HQ{lz@=TFQ5QF51692zvd)UgluLbFO~0d&a$w0wj{T@{m(K)G{NGN(l7+J!<tKyXmDN;Y!q3TWjLGrN%bZk_4?W{vz9IGb*}y<BZ|HQ6$gp&jJ?OW8$wd0!f+s`g{RzA_#5DclY=|b3Zn^lIfvKMmdtOxDy14Oh7bg<lMFBO?KipcV)g47!hRqgceQ~umRe8wG+I~5rep!c!E&U?splTE^Ey)xGr3z>mW{8<uwR3&(a|Vs)IvS$BoK#R_Fr`X<ae4;1Eg$`=(5|$&m!M8oa>ePDX~{5TY(X?~S%hw=--fTV1um+-n7WkudIPI?K9#Ufr<i`Dm<|ElymiW!&xMT7on1d3kQefXRdzQgOEqc$T0`BrWJT0AtU<EiFw)$)hZD=wnHgPHsi=?A*DLESoJ-Igf(|4xXZ-wN2|07bn0o8ZoKMBgPV>h*c+X=~z#OQ-{LMl2`f=D7>S2--Yd?TZ(T>^P6BbXjcaQL+#Sn`@=G#sliy+gvs<W)5&%%22qzMl?#0CJ739A6a(8xRs3}^$QcwOQ<4A{v*O?_$PCI%QO+rzHPm63$x{9*JRIm@|KhDay?C+ymFYSY)S2<#T<jv>-qHT~02;Rz*9Wyj^7kGc^6%ZVC*)k_)87z0XJvJKQ80;sMzbHtvBLuwd)!km@{Dqcs-d3PW+G%Q(s)UdbKEUyMdGk^rhRu+29l(=y<Bh7$*CDJY<Ln;MJtmMiMz%VThu3emkaDO5z(<y|WzFO{H0J3R>9@OrJvOKsFn`T+1t?6I#F~4|NPC6-J_a!4usd$?-d7XGl2qWIfLvR)Ss4us-KnK9l0oX1`q7?w$@5O*_nf-ISF_oi5#?;LMRWj+>3X6#IGQ^u%M<qsV2vw0Qg4qmm%F3H{yii)1lcMk)tMPrC9L~;n<#R%|&CcVB68jhPvxZ-NEv>?0g(psva?fpka%)~;zKWNWHam;nU3!a(AYTHbd86;f3@>fV1^qfl<|s5Re&07iwF|{!Lfr8;{5QFiFzmEmx8@3Eub0I#IK}*=3Y712Kr-|XOT;S}fi`S90+9njkle*_le+)H5MSo7cW;lD8Y7mgF08x<qLeFVh|WKKK551&obqH<3x@Nz!t=S*?q6F}Y$agj_mR&ns%n;E6IOnrq10YY5x!#&(8GP=5dVE)m0DPvq0-WQz>r0+^GuG{jN#>YDt09ej06?wISis`JSHt~VZB!F0x7lEak!|%j?ACdsXXYz(FQ2wlq+sJ`m%=WO7zInt4!!s8b(OC7&TPcx;ERv>Dfnj;MI=D7aQUjAp2kvibK#q?56RwQzWOCJ*3d;?UF;dMfa1akW|8X_3IF9@YYC++L1Jo2QfnD`ImX%AL<N77hOGVF3K22psWY*IaaE2VTvLz<i31Fo?K+n$TdB1nzJMlSmBkK_Y3V<H4&F-kc>@v1M!k^45hN7u#1-;wv96l6Ra_yca$V-{nkS?GTJ4$*@q2jh<TacJ=DSz9N({4kuys20+`zBRKj#c92!z=Nq8BzG0#D>1|SoTCrR3QJ|TWegeyC~O@6w_rXg`uB>`W3BT>@#o-#7RN+YZdAi|!0ehTz%L)u7_V1bk@9^tqCjIik#cNl6*mq?a?KPDjtCEdP9(BCLkg$Vs29GC0~YD$5m3OAxaD0x|+Z4jJg^9I4q>ah{&bIQJ1*mS{wE<NpAG!nundlFxT?gllFG&3fDR%P8l|Ark<Dyl;<Oq(=z{_*Z%h$R8EN2?5S)!<hc@*Jnyf|D(1oE3qD0u!)L^At>;eAp$rso{9X9%{MV8#{#KKw}5tlXRFOIS90OzM&EZmst+zoHk&5iwQFr^M6;mzB9|XwNi_FAQAIZzCpgf-fUa~unTP*=pygV9;w*?8CQOE{(7R<P}edR1AaU)(cmFiBM(heu;A9CGkI~jo_;{VPQ@Kz5Tzs_qcy3n9xZcOqwE7?B4C$Q#Hi<Dy^}CUX`^1jZCe8yt_GcN69(vd$N3VC?;O*L@6zA~)&Fepc%mI{Lz-NMAfxA~oij<`+S|M(1|L3fn&PWZfvg;EFK=JU9t7{D&8{*Ml6V58MQ|5Wf8n7;&)TOPwKwp8VmT*>dgI7=uj3U?GkET&TXItkmlmn$2<CbCm15E*kl5BGmIIkEiaZ*6K}R{7?yB&TH~tUPbi(w772{Da2<5Jd0aXN68k|&J!4(6dHs`sW4lr8jt0M?#>e`i>?uH@H)IRyv$<t<<F7hs3^WMKa=EsjdiF#*Gk3Di?mfa;LB<1iIh*jn+CIny(&z7#v(aK3r=QfJ>r@4LcD@5yP-zcziwL)K$^X1_~EpypN^B)+WW+9ZI01JLb1y00!HNxU$$udtlj3D&GH8XY>XP|w89Zju2`NRoe4K28pkBvIA|H5Xu7>_cK=!mH6gI>sU`*?ve4PC3dJLl?SV|OBZBqzEfKgGA!qMOFa^{dK-O={*~*cw4=k}>p1j-Qt$m(<Ii2c1i|MQ~MWLqZ&~66I)IXVs6R1?J@>y~6jy-7kyZp>wVG*sqKs{46mESPMg0=+c+=+Z#w$d4xZh0;TcB%mtR$@%BnV%`fPSreP$6ccR_lSxj9Ayvztu{fy5IcsSbWDRmZv(BU#)G3GA?@px`{aQs7O80$3Pyd+>d3X3Q@Eeyop7k8lE{dH|NX!d410>&mUy$otjhs@!UQzTJIIAq9iZl35&>Hc%Q*h-yAK%}q7kcNOAmP_P!B|ITC10MJ%>F62&WbeL&R!!5MVi8SDA$jmZ@;M`G_+v>g)gshCayGYd0pF6|wV);kzL|NnN#mthx<ylEGl|4BPN4yshWG@wBAN~2ABiJ369%1WM<j>GH&l~CzSNLIVrW&dQ>NyQe~X8zK@h2wV4|iwlf*=oTX)-oM<bZBy9q}PP8E8>8xtZyZdw~`N-r$hr_XWWve{P6+uvp{@S2c$>4vcPz#+g85p*<=fqasyj5T##hPs<eEJ91DR~J~I4|=(ssk~qu!QXntI%f$ln_7uXvJrxU8LI)AvI#~MZYH`FD;7@XX`lv3cqgY6&{1K%;JVPNcA?y%G?jmFZag-k*Rdrl+&qLn6K@t3>j`g7onT|-GYuPfu_(DNr1P1c0<o+;`Qqz+O1m5MA8M>067snFl@x8lwbn4zl*Ass|JELugXQ%(fN=zVmL{>)=iIGH&eWV~^w<+{%risX0-8DvV-1a-SOsaQ<IE{5W*8@f+*p|F@1}6Q|ECg_18QUJHi~n_`{St(K~vxeOOxC)W^t3~*3&cdUo?${%IR@CrL(x)AqKBjax5NihaBHIO!UmrR#UR|*D^~vCBpMUWmw1^ce%(fZmYjKK(FRRch67`2O_x5fYajxp+vGVbjij#t5eRhvDSJyi{QYjt)~25FTL5xqewj_zq7I#fItfOpFWjMEtr*I9u(n(^bI^4CkibHfU+y!v?~RX0r_9#rUR3W5xSw*XU2?^-f4AOQVpNXoW})*>;1M0lq>$OIZ6;JfDDe_Tz>i6ugC*mc&@yi@RrfILn2tjwwV>109gr(7(ilJZ^-*qVsiENiwG2c7kZXn3=XX!4R%Hf4GT*w!$|<)HY->r(Pxudpr<HzwaPN)W)MdoyzUAi(hQ*6^t4+(rX?QdSKqz{V<5bUzMQ6$0~Zw(H3jO71GJO_Gr7tDWnvA<mkxpG9!uBXC5jFTZ@|N5g4;^xbN2tKXB1G|j)3GdeaTV3T0)3Wg8Fv)C?s0N*U9brI;-}nXuB{4%Q>|m^g#`t1eo=<fsL_rL>bN+J-IVQx?{=HWm!AXipohsV-JuG4P5Za>y0*a2kg>Q!Okqy*F+f>{i2Y|<Dqy8nu?cd^CfNp@_v3$dc{HH2>{S<Nm1)0e)<%10Hw09eB~G5V1?=s=#nMq%42!ZCJE7Of|Lq-A}Ah8Kl7Z}7$a<FV}Ovyc=vRzUGT<Zf~X~5M(X^C&_0#@dv8LgcvD1yvp5x{W{QHMn-nRbNa8}BYdlB4$TT^@ZU6pK0F!t~l5uR>y(j5i2<%ML%nMtLDjsVx9)?~{-<Ii^X80DrPTHjVGZ<YBDZ#<gS{6`$4=muHlmnrjQB3zEOVd;B%ri?Q6};jBM|5j4p{wp2X+`Vb#D;U=tB)PxEC88oqyi^*g?TLAj~`sA+Qh^3v|EqNqLWe34KZN(2SlHX95`Ivm?IBpuMk_nkwjvQEU0JlqwGU~PFqy<T;qd8ZPlyls3xCId;t(H$s(3#XuHT45p<Zqb!F+T|F1AHUIPVt$oX3dvk0zXh@Y{VFeO+U#YcCatOELL!HHCRxEvRd_~F923@p>;9N~iS40*Dc0PgfaZ^^sk(du5<{ZhVT@CPCMez1T+&#Qv>R7FQ?emk1|Z#~IcKAud?f|M&B)R#gRj&0NBI2>tLOooxOBoNVELZpE}p#L>2NRtHig+<<s6ZQ;hCRqG(g%rXc!jo|t0bG$w>x+tVP;QuSX=Tzd>rseq!%hsmWGrB@B2uQ#e8yxkrKDNW+iSG-1ZFc7HERGAFp^UlCu2C**?)bLW`fp~<DjO^6d)8Sos*<8*v1FEVi?QF3UDQ6`J4s_HmhLiaZ7dbNvjfpeoS&BIW9b4WQn7O%q}~kmT`m%AvuSC+c#}W0$EDFK?D{DqoSF1LyqK6Q9dEqJ2}K;pTF^($O%b>pS57QHoO$sWV~ZUES`c^tg&sRvufiQby_eB&kPQ9wY_P449nfgEzqdN<6yVA6Yx5sd)bZtw`PM<)_Pc<d{8GBEuxsf+p4T*kpf(CK<?LOOM9OAt2P=EV-_5a#l1IqdjQz&Zyx=L=KFVXK@0>{nn~n;V0thS-GGdGdH-*v&q3;<U0?_(WLxt5@P5=f&4yf2Z1+MFeh=o<Z9B6jJn1ZQxNsASc4`GU=k}wnmQ(uLTNCkWG7es)x2Hiex`bo+jmu(OZTJ_Cfh}^vbG=JdZkfkfZ0Km1EtA|$TRrMRXQf~9`su0eOf0hP;eHxLxzxuwIs2S4CRR?C4{Ze?=q9+Tlr9^mMdZ1J#O2u^5S8wtVA35=>X8s*aGEX!K?ekhe=;zfQv@@_ze1P<VQvHQi#<YavftoKff){?JCioKH^XbP%e<zVd||CGO+G@)L6dK86Q(u$^NW=UspTq0Z`e)Nj1Pl*)pllXmAJf_qYWbWVEp<bZ0@RX-`o9cP)?QR2K#4S;F`gFA5w+k^rEYsUQ7zBA1%|z{!w4YiBc`QNBmF&5Q{n=0sCF=_AEfSDS$ss3ddr@tMacA%lgxl9nBRoUoae0U(DwumcHq|{8Uv&Ctu{O4@13Dix`l=WipmqqXF3QLI^hy@0I4-@sIA|sFQR&j?E4b#TcTAU3mwFT8JZbz^H#_vopl*IfZFUL<O`Bk1Q(QXAe*x=P?x0Yr4=9tl1a7zJTRg%8+5)3e6qZI(fyETJ`wjwNY!tC?{|eZ75lJJ@mfTg&8GGOqqd9Z+S#!(yExla0quExVxD(1(<6M@iDehEiFL?wyu$z0-hs5jOM<aL<8l-8Tp8T9kCJ|yN~qqw<~ln=|Vd|lt4XsAOdP})#w}%G}lN{CFhw9xC#%ME>?i~8y0ui*xP&wr^eHP+z;N6V$3@PGJEOi<Ka99DRVRN4`A84R)}$P^Wr5t$>AF+Gub={^EdawPipIUB)INQGs`hQE%t%h<40SOt+%h&SwqtSlF7u&3@cN}&_;YpIr=_SNq8A`z=ylaX_UIeshX8Sa3|f!nH}(H2d_&Zp}IS!n%M$wgB-@%SoBv7#@<6d%=e|>YmV~A5DS3t5t%6ME>l}erHkxc_AN!9GG$|Evw{vX_qL>JT)rtnq5eoUXl9O|dD~nJ;HQRs!ssNuV{sQH;#eoJ_p~6$Vt@R0L-aA`<{t)n!C4)8p4!Hde5vN$sorer2eDY?Lah=KA9^8XwCe;4xxU9<PbxP1fbVtr0B!zzA=1ll7UjwxYg8#B@LhOh)5M<b4IjhBNtxc(Bxe3VUdx8>*cHbR96I<YRV-P?pD&6IWpPks6-!qTYNFE5U2w%t*Ry{&DE5I#f_HZ0wAr=0Xl<swJUV(+8m9Gd0?u68Y%WsqICy$`K=rYs680vT=Pa6plgq(%1YR1Qb0q@Gt@0v&O1*!Yj0k@Ge!fRLVDlKFr3b<rXn(Jh52Z892Ch3j!BCD9Q%^drs)%uqJvA1VoPMfQ<=mm0_Q*xao7R#C7tIa55tZd|DD#d6MaG)2w%Cv<)Rg5I2#DVb#AhVKY;*trd02`sMYoM+T)DuIfm+x^;1h~WzjDOMbWmu<zp#h_7V3a1KTGuQ)c}v)YK}TQ3d0g{=NB;q!MzY*t#Hmw1!yPOjs6$kWWj*ofFa&c8RE;s{Q}2@EixnLS~VL!*~w@XiG#e*nRg!{YE|{ROV?oTOBrzA`l7q3-{Q4ryaeI4v*UBfynP`BowG*beG>uzAM+9qH$^HNh{jwV^_>^C)31DD_#k0VPIZ((&k|uZNHhiR9I`OwxR#?B7iR!T<59W$SV<tY@`+NSVtQpqAGfay8ObJKppdas>(gg6i$5XNM>Ln@cR3XEK|_b7PysdM7YkUz>as&I`{Sr96;qp4GnnKVLJjdbR$dR_8pTsrUa!3zCCzNu3e>uzqq)8Zx#G971y&5q2Ux-w@m^6~(XZ4yID}u<U@vWDh~%y+U*pid(sh-e0H}94K48mV8+;etvRA<F5xZ7OsF+PO+hcw;PBFrDPdoSpY0-JyZQ~M6JgOenxDf#go;dO$1B(Q!)Gj4M&O(6!@Z$~i{Cy0f_psrJFcudKy$tP1d{-L4o9Hn1S@99BR<!z@wls!0;gOu8RnwHC;9sonWw;~IG%V?^+4pi;z)s+9jBew)-KZ0_%eJGp+s+!!e&|_^@!wQCpHcU137!Lw_Fe(D@rOR?Qr7US6X3*|=wPKzc)`^H$ET2Lq!yiwBZVL}X?}>8Bk(j~*n2Le2zS(u#!VjgPLWFkYkf>;^r?Rz+)O*NQl#qiz`MaY)rqc8{7T~TAOPTHo8qh}Jhsd9atuWvq9rSjmw1@Oa!wy<BW~IO$)h!Et5*+Ua1OgIK`j?H;N6W`dQ+<2bdN(adDGt9+m{5G0tqK@&D~WaK@~`>=}4xihP9H>ETzf>10^mS9Xf64GZ+@~1?ZmEBD`dxrcQP^?}Chw=}8Ehqipb-GvyZZ{q75DlCy8IdbXdH!=SFxmN+!a6S*od%dRs5tr;fguyx*zkf55px?RB?vd7Ii?tpT%g<t)1Scn$Vj8M|)Le9nu;Fb9X`Ta=#@ynm}seia{6f9Cuqi=VRriaVR$<azfMFQD-CFPlr1GNWM6q)Pg8V0I~#|tWG(f|=wz@Q`|YIcX_H>9{03v_{L`$;wVtmxj{B7n$^yBd(j{CkWi-i0;N3C$IU6GDDiM4d{g`^kY+Op&NMnL+Q#NFGQXmQ2q+=Qnv~kfqBATt3qt@?JugxnD;8t6v2A#T7Fq6x7QD5RNY~Pj*&W7O|UFBzY5Tg*qvpvT$Bc5KDMcg{KnhkuoRMmHJC0RRwqZgEHN}lY!h0y^RPX^32%DOjA?i_7+|0Sq473XfncurlnQ?_j8SmgmYa4*Tbu20sR*bKD>}is?LyHWT@Smjm8;k7?@RJDB8hXJbC2L(z#J1OGwUa%MM?HCT+l?7Wns6kTu2XJzs7|O+?WxuJypwq%F)Q*x20RYGu62198y?o~gxPS8qzhJ6*T)#B@fs)f5k%aD^dvd#YJ<Mbt;ZP%BJmlncbs#zui(*bNlCq%(JDsuBZ(t!|<vXGsmD;?nkjO(G&%M6ZUHq<uM$Jr}}h#PsYqj@eQQkmomsC7HaKdvVOX8^&CVt!WK_M@Cx$44vd9FxKDs9BwKaG+dT2rYS4-R13sMT<TY1m_wDt%MiTc#y+Hf=`s<~RA6+oZ4!xyWJvT>D{7>VrUz3(dl??kg2>J=1mSqI;tz8@b8404MQev~u>b<%OR^m)VtV<#EvgHu-_isB!w`a9l!e1+V9)^ognqc4$|?U64&&;m$EJ%c0q=5GiHq;Ll2@-Wb17_=KLp5P!B6Fjr5p}T9d#G1mHHN%;Jat8WMtLEf`gpx<9e`CAEH&5ZOcbv4-i9Is)2)q=Or?TLx`-gK7mf)7z}6b8=N>08#~&91~$+&CqM7T$2bmB=N$}5nk^>>I?*@ANO|9s=sh$VZ<1V=rU*`3D8mkKm@b=eGO_S4OJt`<uSlWPK6z-SZz9YcfCb1*St89hxt(3Cy|Bo(ffds+UaGKbS436P4@(UG=4RD-KrLEyo_B2vX7RZ8<oL6iH<qCgW@XnVMNpGre;s?3K|WtNNv~1%XT{G)Ff%`%+obNNh6dv^+(Qy&3F4<fY_&rO65|;~4gI}N`@{k#{^RHpc<Pq&*+h$2gJvfOV9*YD6J0Vtf<Gr@D)%L&`~WB^Xt#yv;{o!Jp=M_ta>2hSi!IXu921CEo*jTpMQz3rZ06TfL*a=%u&?1|@M+fQqf-xce9my6f8BfH*Z<W1Qp2tjROhLL)PQNsfX1Wu2_foWpd*AA5<ijac!>@khERBrpHd0%4$8%)<gB!QDNr#5dtTLhtIP!2msM{G__7@qLgD$Gn{fppOxTn6Q2q<U9MM*iLkga5z}geU4dMR+CX4cu;5%nQdxGpV+j&5}Y1)M!fR1~~J<>BwAEgWfmvQbiK#N-{_ineoIvMxETR3UIrnV_DUcM-g*Hr^w@m05`6>_c5--N92x~z%i=e#<ae&Znsoz^Q-9uIG{R}2%h$gmrFLCAj^q&z#2ix4{9uaPlK)NU#xvH?fgqlZV|8M)Hp;A}(+&$Pk3a8^8*l&49J8F?9eUZ*A?#MF{1gNoS*)i+Hx$miBy6VFBuldYfSHyIyDp$ZJ;71@~ZTO>^_wZ<wuJ*fY94?}n+c7Mi{V1jdmUIRx#X41^&k#t*S?@z7f+3GjT^4T9UYLT*{<p=IQp&BaCJ&q`tW&g@{JT|-oFU5;Q%w%GfY<>GNi3$Ie5Nvp8j}xli{}aW}o@6O7hv>#8%qRd;f~MdX<z>|R_qb4gA`<ev!D5(6Z2%gY%(*sjpMT)FA3pVZG(TcYs}a&PHcV8ziep>np+2{-_RLMkrg0e9F6Ovrc9FHP%ASLE>aIePvlRAe@V6BlV+<C|ooGEJgayBB=T}{-%wpo8uZ0u^IJ+w+sdQf!(+s)|9rxY?QARg3S)LFIuRUH~YBU9~XvG@9&WMWbaAC}kD;)XX)CczsUgS6nN5F07sv}bo2S~HMNgwyBWx*A(tkdWU0Tu0Hr^S55aZIS%JPm+mvH_GU{I8apSPeK^=4^8ed?KcgglMvaX%j+)9w0lClGtfcj3T5YwekR-EP+?qY1fW5>PeWk(Ej3%IQB|cZ2d-FigHEd`S>k>U@Br~+6_E!34L{JUL)pmnA@G#2C$Hu!7n^^L-XQN#a@`sATQef?A>HFwyzrJ9W*i9f=3DsW5l%+B1h6gS)Ny4mom+vI>tnwk6xI0E0M;r@`MAjGs{M@jsqkKR~pNjHII>9{A?}6+0e%gG=rR?=(2C!!E!X*#c;3g1<(71!h>HE0Fv@3#?PJU-4MeU6t$y1Wc~U6N+mIAG89h)R_eI)o=!NZ%=&7}`2?<%02^8qTuBVlSa9T<I2&h*7Q1mH8}|kOX;_J5l}I=$J+IJXYOM^L+y9_|#1ZbxkCn6ybkQ034}~u0KTV!<)a)ebQ{#H|A@K3$9Q2(y@_wyjs_PACfOKAR3Kw<VRUeodn=81j^P?Kz@eYEE0j^w>UeTwH5Cd|CynCCyg)fiNP4b8>uLpu-)Q7T3rZ_sWq^Y%NS5arp%=~fnD*n?`Ida_+_N=wvnph_QpGrOIa&MFnXn*3*EN(#nIa!Enkh*?!BS)rpN%@<=gch@BjE180>0bAw*w^&VD|&7sYfFaSJ=3`!vWIL()N-WC>eOj9sEx+jTku!)<Yd}OLe>KtX49~{pwx($GC6Nj?5q#nSv4yC(ZHmHFmPiL92v0)R?R_;r>g^yQj%<d4);@|EQq~hM1!zJQ%yV>;rexWzA#d7G9!G_G=r$w$5BtvP)Z17OHS#FQForSu+(+3cq}|S+#R!Mk}73EV-(4I{Bw^k<@1U1W{l$DWyDOJvgauHbLz?bt}<s<F$-k6pBRkLZB6a_Jf{x;)}*)(2YQvW`EYr@5<Jqq>@pWVR~RO~)oJaq4PDk-RLX47yOVy7aC2_k?z8U*@;s<6kEB724}{A`*L~!ZAU$K1h}wLJ_`%GPnxrH}WGA<3$?=fpe{;(nGH%FLBq85OroTXi;BTpY?}KIcEoioM6*>c62@Z;K)Yt~<+FXSfFzBliB?dnTkS+lhNua04Z^IvbL#$S%6!{r1n8KnR2UoT>v?;x)5ZEBcp;z-?^Ru%c!0h+!czYV@L%R5Rs)D~1%^bTpfES_cuuBB{+)lW_l;UyNV_iZ+b;3RL@p%=Cl9XL_RI+gR5k@H5eG<5s&>NFuSmAQV#V4IYp<`VVlS5aW|1eepkX=!Yn)+bS>I~|Zo+?9eq$E99iz@eOy>1Ul8a|_PHv=Ve85KG7$5&9Mg?!%iVVGD*$)QQUG15NZ*V2$*IQ_VL#*0fvtm6EdepdM{yfZi8oLG#hT$?dK-w24dv(U?VS6Ubu)i<UfFF{i~@hlS;fvg>qL&bVjaHfJy<q0l$6-5!2l=jc<04olS`p-&90MY(ROU0hFoj-QN(d3V$oxJC(=XN6wQK|YcBnTSKOjl#LSGsXNi(E6XaqH5svJl7@{QOz$qJP*}aG^PaejBDADhMVTszVry*7c7P8ANnYT7M6T&&wfZeZ11>@rE8XSQIQ|nuk!WR`Q-Ra2e3txbqQy53!aKGgZlaC+$XS&8h=gqTOnHfS22%vLFZ#`s56^BFbz;oZf>ZnPvxH1FNHQsDE*y-!O>k@ic0W<T5~;84(0PE_x?FQa-7v%!lOG${%X(dp)Iqa(M!N&=s5txP9gE(sXsznTfr=RVkp~^ra70Ht=e0UFMo^p>||;^Uz>bA4^B!`IV2}57bM_Tai1x@4sgXIt*D2+LxZAB6GO3Xfu6WS&sxu)-DT+g&TM>*}q(fuP4!f&LE&1;6jPEIIO`<^1~vX?=v-MhRKu&fCQq|Rfy$1M~i$kxQyC$A5yJcggv6=wHtu$jY4f4jzVB|RX2n##~8dSM7M(@0u%rs^)aOr1Bm-`7K|KByXtWtrVi*xj=x&ig4FpNDGb}#=6sw;L}DbQ-W>cpK<pCa67)EKM)*Ud@Qv~nD)Mef@h`t7swli-K}eNlNR6y!>GHq>h1E4#yx65iLTDM;c??Ca-cw))FEV!hU^>3Qw}g?8%0f9-eQl`CvarsUM1Wl9lvzVy>yw*~nDey8B@7n4grC232#_kr@ter5K0w-30;6inG7WOPpJ8s@qY_xb(!T+8ydJBM<&!Nt3A#c6f$!0ft_0*Fs=++y-l!2J$mPP4w$frP<R+haJaO&6Z2TJt-UaJibQc$5vaP^73;p$aP=0iXX()M8kGF=jUedg~*4i%=U`tACdDaYP1Ak#bSr>3GTm>z#@k*%bddnqU@hX0)91)n(1v!FH{aPu7GTHzkxWAaoFbuX;zSgkSj%PIpAI`4Rpj~1o`=%U!^rLGN3Y<QWJ8*6qg3Y7yd@#Fcbpp#Z7BW+R+1LWYEjS`GzqI%D*N7eJu{Q`s0yQz4jN<q<oAuda-_SZGghSuAl9wMOiLqZPwY>1^Fo5nAZu8P~j|eEA<lV1$?JtUm$NgKb3XN>~qf?YT`7{wgWg3bpNI?|H>FY`dUPp~TpkP7395`6i)2bP&L31|9ka;B<lmTpJ9Yobp-}HcJq53c^gU9%KoGTUNtOZC(HXV&*PU&hue{Z<b*f97iPKFYs)TP<}Tp}skbdYFhcOIXMT)3#Mu-_Qv#fIvPE8-#al+BPDe&ol1c<3g;iCfbw5FUsZW~dx<ZZe)2+KebY26@-d*oXLaTatgCUnQc_Z%>-|N^buvU3{9G|NDjEc*PX0JKoS5Rkm7gY+aG<isEYHU_zfi=m<iv+j{@KRA?Ke(OGP*Hq9!N-mwwmm2Wx~YlYMmL#ma&l>i<lQrSutX-1*7jprdsL7G?i?pmkxvhFPib=c-5F3wNWyPU`K2OmuDyA_mpooFf=hJY;Vv@~U5e>Y^y>!WYeYm<&dM6Zg~_oF6x`E&y)S2~)!29Mye9E`dr<4@5bO~(WDNxK<l{<wYb$Xl*_6TcEXZh?9zl>IEsYcSooMWz?A7^qfftc2h<mZYIffH7x$TVclQn6d$%evh#ATSgf?bux4AgcB4D<2e|rAISP;0s-J~mwR6hy0jc!QPC!SwYEH}N5o!R0C3!xnR@b|Mex3sm{OjeDv@|XPSO6qk*^9fOv4g4&QO@<bik$bjx;Gy^mco^%>eUAAz&=R=j{!7$lSVJ?8ZW-lX6@(4h6accdcs}DREGdtmw~}w(=i?(*SWleC|$djo<~9>^O)>On9%#jpIKwJ)-np5RHpC-yG6}1$zLqxAE2O-M2TXy(l~HOKe}3PC9non;0}xDn0CZD|z&cYUy;v%WQC@cvCR))Mz=9=5ia)2?kNWU_XDl0x5%BLNAmPw-hmd3qN7dua@RdoWk_P{llI>GvHPNZwsjdFbR(iEis=qQ3jzs%laQR&P(I7w{pTidtlTq+a`^@sR+Ue5dkV#dHj-hHBa$7xIFDDhARU>{}D^p{C=K=U))TrWH%oJYm(HbZ<|f?tNccn+FEjmmJ{=t6QFY8HkUek!eI-in!iw=SNN&!-+MEI$bMC6$hNR#C6tYQ@-mWLdYjcjd{s`#S6`~c$Ckklz8k_#FToe|pb(FJ@5#_2?E45D^6y(O6hyug&e1IQWR6;PF)KNL7wa=Ezr|wB%_ikm!TfX3>B4B8mwiop_h*=XlnTHnotzU%@VJW8{q*~~>hf*FFfYKY0gbbFB@v@wir;SvKM*bUAZJA=_u!rGv%RyuCUao$EJFA?+S)pg`AorUKmn(GsY!KMXWpwc#dX*ade$&9qOR764782mByU|qsy1^;5osHkt&LU^!dA@$Vf;LJdy&djc`bQd2{f;o1opN|6-R8J^b;sJ!6u?kZnh>62J5?58|<RqXW0L{7W)_!Tbv0g6Sl*oO~GIg+$Lhq&V8&LDpKjYPYESn8;r((qjefJlIq0myZsoVJ*wB06nco2*kG$IevV=X_ndA{P91u>Nx(n@M_Ud2Nu<5Xa24cSdZS4DK+TdU6NLs@<LC$naxAXIkc2UPB!bF>ln~*$+4ezV<plqP^gvPRlLR81>zftSvaw)^L>=h40#kGte|gO0`BjNINkynYwbfd8?))^Q#m#eW(|+2=#>mJMn|~#^>q;x8v%VkvI%p@@o;76z0rpo7BcqMT&VTo>KXKx{z||WAN1V3wn7g^m&uFxy%Usl#%5@%nZBl;v>b{7U<G65Q8&c=0nJT`k{k`QeE=%=5@DpWHs(QZ{{xcfaiXZ|524%SB4{*EExX=V!#DDFu8r(+N_v+oblA>s`4vlE*=%S<?ZJ@?;p4w}^;D-|2it`o+4|y{Zsq36XK%`nuvno0$NBmVr9H<H<0zg`voSSiz?S_j(af}pxw`fJZo28i;g%t=O2{5S165`WKnVXs5<4871+*Cm>v*FwwSb65+Dqvov6~ngCdIXS6uBnl`lAYL-y@?wC*o)lwX>cNQDb<Tq&`iT+y%8S<R|ZG1o{-{&ukk42>o((wlz{<wO2TX1VqLDNwxM|J{*EHAgd|hoFe71#XVM~v25u|Ize86@EN!B8j7vVK#~${A5Jf#LI1?L)CM+{le{GPSdh=?XT;QrtKO>_t2=%0|$HFVda8nT5V|wSuw8vM}dE#c-!+YuGv=vyaQ>jdTO)Q$c{11^t$W8UMkXDVGLcUM;n`;?YsF-T10j<qIHinF3Kwam7e^K@5Hxo25(b*^2HMw!;`Q(?o#QmO5OAp7N!YF|hVcj@{o5i;{tVr*6(4C^q`5Ud|OdpCg1@YTX!F*cd*0H34mUpZ=fkpod6ty4UJd_7wH?~L~KT7hC_;F*~r)Uhaz^K11SUUnyBPt<}0ilwED|F2X^=KI=G8{O&mzxWE`^*DDuB>J(GWQVD3w*}w7I_U2AS^r-?ac>y#E3dE&YHV}z&>QnFXM+%p8cX9I5tBHhg=FI4W>GRZ=DHKj1Jd1TuXE)vefX05H1A`K96E>raJO~s?85nAX<u=TL|COnb}+wcJ0a`eL$`#ZYqbtga84z4oU@Jpt}h%fu_L6>7Px`qQ=akk=k<?@2g1rUCSNaTvpQb<OUaBLq}YE25`_m#54wU;JSgJq#4EKOri@dYgWu511>Y^@JtACwHo5I1wy+s8{c<qt4U$-fRgm8U>K)HWTH&xYr;KH`fP&|C~b+c2PkcH90hTeeRw2fe{E643ATkfIFB&g8kxR>E$}ZU`GefQpG3UN54~{MMM(>2U;ipC;g_Pn<KoG{&>s4zs^KZ}WmHofXHu~$+I_TaQ;HR`UkD1RqGL5zP}YLO8=B@p)!H*jEE~0$r5_Bye@QzK2VpP>^oUY0uq~qlQ%RZ^eHAWg)U`<~j|65QtHd?e2i1w=a$fu3|Ms1w4;|wlEe(^<o2Z>5XH|JNlFKY&mTsf><O->#i!*D2VOhY^<HRn@ZJRr0=BXgjDxApYx=)w2!b^wAwgueeU0ONs%)z}d7A@9Lvy7X8Ri%WxSFq`4JxSeP)2jDox*%yW`sUM_BX7Yt=>DwaPdS@c;Qn#I6l`P?z*s3OQ%nrQ0T~`+!<LrT-xS>$X6vD$0i(Nb`Ib~Q`WW!XVOY;hp2+yngVm^P#}DFs=4Bp{U28}IEs^njg~WWqWks!Q0>n4S{h<;K9?|<Dp1b9aD47tmQL@^Ce$CI*zvVU0@^wG+U8pZhMh<Lm=N}5V^TS<Do8LJ9C6Y1$R|fEq*Gd}tEs9^Lm`fLH24ff=bf(l$o5){x;_#Pd*o88*bZ}xv(cN&c!WJM_n!~QMk8X@&w93!2u*w-6QhRuGyMszUS*oFK<`I~)$Zgr;Ok(U-*Fk`nBi|6mpgdaQ12I>qu|YL-Tm=O1NylM$TW%J5TbR21aQ@KZ{uiPZd8Dk?8axI=7OL6(^5sFMZFuTlHULMq7L_3>q}KCC&#%@9tg~|!qLFEB9J{kr;~$c;gQTsIH#{oSK!2}Ig0~j|ZH+8L7{n13b2BQ*mKg&L)F~W>PZJqlA=BwU&M?Sf7H>LoLRq>BmT6M!&^L-=1^4S-i3WqvV2h6hM|-HS$ucpsP9;F(%-O!mRZ*7U7I}5D*%C?2Nm#jwKVWU+AuM(f%it4biW>zqc)saWf*gx{>bF=K@e&p<U|7zrjH-z_NWwQH!-1Dw=5pNKU6Dl@bw~|GANi5tq-<ZF8!Y1W4Qa@4Ve{CtcY{;wkXDOza@BYhPP@#b;W>0;vJ7hV>_PnEd7T=ov|7N^S#F@09iKOQ3zM5sz{*lEj<h^OsT_i<m!R3mitP)A&oe!LsIj~^c|Zx7f$YBb87~lYnH&j4hlUUBm$eD=o!%(RJ&LRR@$M3IDI|}}WG2NZ#R|}`_S?jCHt`*qO|m#?(~I!ipeAH_WO6qh{tO^GL579=IcQiR;e>R{#ST}@oUV}8Y^55;OC&9B2IYR1r;|oPKM#~fK?KD{=O<es;0)vufUz2j5nS?YT9A@~W<83wvxyzj(E%-T89y7IJw3@pmGE;80v)Hlp@$<M^oMl_teG4YvpWwWIqao3dVe~}Ui@MdcXpD<9x_js1pjw}Z^p0Rm|X7&n7==d<TLSg40WNhUcweLH@4y6!Ud-iz-7bJrZV!^@l%NG=pG<-F(-(dE_Tz4z_8}=0Np+cB#Yw77Zpbp%&41yZ|~|$=kYrQ-dbnmddGc0RfQum(Yj1TI8HlPD#qMx0&`yKc2o{A{+;iHA7=UXD>oJu6Zp3KzY$2#TrP%x8N#+YG3jLUYfQ2Ojm{m$KDm(CCY#X3DaJ<sDSs@oT8OOo*l%i3C(#&tm+MHQU$)DF1aZxBdf^I6N8UWE&<O;s$oa!WSeXZ(SgfU(%N8rI67_my*`Ooxy+{g=WVie79D@?@Hege#`~w)Y-!;0s+VVQL_I4^9$qZz1sJ12(_!%8`CYPu~z2?g}vZuuQ@8Fd`0Y7u<LjZmp63Qs?&K9Hyy8-I5_|Bmxm8^FCpQ91~EJzkb=$AIowwoRI#oCEOIIBZF{?tY2n4=Q0?*GwVRsk9cjhs5zEFEI79HbU^MPnoeQm`l5y#{8oH^^TPd07nPB8izBhf1+y%ZPB~yTPB+T8I(xqA8FaMem=cC(xC;Bbp~_Xupcq<w!jQFyi){k`efq{8vh~OPl;Eng}FV1hKKXA6+maIN1&YdN9-`n$1IaKYyGO<&W7F5<8SwY#>I;ylCya7!!TBD5P%Rq$gq6Z40p4S?Bccm;f713cqjeZRlG&=RxN9Lf}#X^O2$gYL`qEuP9Xa2d-Wf4gjnGjI!%pb5qiFM<tdS#g?53gp)wo`DC879mciX0ueiFs&aee<bj%vxZ6uaqz$dVgx`DpB}b9OO1j>~Y;Pr~pdu(2F<Au-oo&60bgS16M1s`4S?Fm<2r-`fTLW7z5SXuUZoCMnd)&{~)VIiE!I))~d0&Sv9gQV~QtX`=VG9?6U_EwY`+u+38-_0EOqDLViu~B?9+7$UWAypX&gHBL_tVH&jYO*gP~v)xbMO&fNTGH}ZTW4#rozyd9X~<<(cR3Mbr5MazR$1ug1p%Y+dxU1(wkMF5EVESegvv91I+9@Jw|3>tFHe~&RFozggRyOu%E}tE9UU4Gk}rP#<B25L~HYi4IL`x&Ml{1?85~$Cxl_F1)5$t=ajTH@j(4y74t5tG5nshb9q&viY(t3V&RfK*5MB&j}!ozo6$frY57;wZ9TXN2N4Vf7RW%=#({|-Gnis;L{$$}QY>mqA81P;kjCHJk$KjoWs<UT?f@ea$U&aIyx*@$LN>vz%Ni<}ujoiR;PB`GTp%YBFWooxCW|g9W00i%z1kQUUW~>~kyC_L*Vsqz)X~`AwJohol98L4NN<+tbA_vNO5)1l%<_zGanoaARIl=kqf)Tm>E)oktN`mtqQA&~S%k=471t1~-!GrXNnen??pqkH)BSVe4kevkc4-;K{I+SWU$@9`b5EyBY!$2=XJKa|3$HU%&@&xYj)aSSR+un`05ST&_1(Pw%c8R|0MH_Yq@V$(ztF)9gMb^W2~D6_T(T+;!x99Yz04;C8H&MAStvcTL~zKX;N}HjhX%+xd4Z*7@rFt3JHweC4+VG0`vvz>xjfP;tv77G{H~Xh9%yfc(Xw#ewwwx-4Fp(jM_~98ZJgj8iAqG=flnyoP!wp_zWwxsk$)s+wr{~l-W2x&dbtt9=rm7*2Ml`)AN=o=>4>s8Wj0z@H!+K3&xDn+?Qq-5RV2r<LUdoRea0O9yd${ro1yUFaY{~~Z?k)5XQ<8KAb%r}uo4j&>)RK6l|T;v>cmz|P+DO~x?fX8>!B2VLjBK;C)oy0@xqQVaTr-)N1q}!Vqk-Xb?U7MFWDi<0W(Td>#=&w9!WEI@$|jDZD<?}^+YpWFW-A0oEnoH!%kBw2REa@oHm}OieR^R8V8mbsi_pSrzys5+50AOWD+)J|A=x60GPSWA=W?M=MKk~F{c=+q~F)#le}%fK3FMJ06?`PO-kx%4_)fLwaU=?whp5y7cN*}O66h<c*xFOu>)a(7OH)mKJz0}2%QE$J61)M4KJKcL#f`q0I2%u1wRg`;7O>Q<<ML}bop7pb8g;Am*@i}R|h24)o4K@OzA5ay)~f}Z=_T}W@-EKo=ocRxWpe)ym~1L_trg5mA%%!^qbpR*P1ZZ{SF6yR06$<af12(?Hcs$uBHm15&GSA60h4=?}U_o!J5{Y3>n<$BCr&vGmT6%+r{qsL!XpNe<V)cGpzRx2~ZN;4oZ|PnTGi~1Cyb`sy}>$%dqz?*ci7DfJpa~X{StbE8UsN*sWh^)@*c)O%1?Y{M^eg!^;3>0amuZ(ljS<j+G9~QyGqv{{hT#^4Gg<GAZXrThs4{+y+M6_)bt-<SjUatu+;c3!N7&7{dZ82&kw-NkBa*o@sby!dUxq1TPmo$ACsSE^Y0GW#`q(#M;=*^s{dnhv^FHe$W-&!UZTT?~{hXR*N((8#xzn`gk@W7@z0&%#f%T)hNEGtNMM%rgj`nm|D<IhlS+o5nk;Hr6d94aH1rh=^SqEQp*chmPLCbdSH5}$(J^LjEFoMy9fh=yHvSo3IX$FIa~@>4%GCilZR#kUUyQB;EAoAHv0irRqB?wl7<=ECad1<eTQ2|zYQE3Wxo*-`QP75jtO_NTKHnMh>!%<41}<|%p<Q(bzQ~k!3T!J7706f<%>44rA%dqtQ#7aDSh19%aI{g$O<$s%gf$;t2pujw%(xB$!8x`XCH}O#Bneo6tbKxmkNu|qdWCm3(DQos7C|_XVAEk<UIU9y$RQHz6pzP{h&%UQF$`7`~`>|AWNYZ!9O)nS+C66=Q7b^5ph}Q)q+StyJw;sp#32y&$U4&{bG?G$PlOo2*;~QSwcLbFJC}D$rv2jFPaYv&mY|-s(oXP4D3bT_rpL|kDhn(_(Wcu1D$w>bg~fLg&~%gvzlHy$0pH(fbu$0bPz;RXmqlp8?X?H$b&?(q4|&t$Pf)anLz`G)b_&aYzXh@`8k8@IHb;=#+IbanSJj9aOTo&7@XEEIVW{5S|dQGn_dub;KQqR=|lr)vGlBwaLRylcJKXfJUp9c<5B~<=|sz$hIaY>t>px6v88~#w5#mi?<1-1ZvtAAGPUwC+!lcHta6&2AnoPJg?<~+k~F+edqEqHM>SfnwVr*oB9#Sj4Gy8Tost_TaJ45^npKg%`Kf%>nSw0_v5R2Y)lp?|#`%cRWIup}{OhFSdA+UF7v!hFh@2`r*5hZZ8o0n!VG>Sy-tt`U5B3aw9U0r-b*>SXt!!hn#wis0(qROx1B%+@C{5syIBhV@A%+=dm;wDkUV=Z+Qu`c~Tx+zhh`U|fZ787M2wVLv!VIQ{M#c62k86R(;~oLDP_&B5?(W{1(px4Xk`D$Yf-%NKn0WzQ0-pkF0=*%%_;1RfP`q|Z759^3`Sslsr^lt0DyadmRKi^0t+HAuL6pjBy931OOXyE2wH9(#T$Qdbc1$}zVeYs(eOCGIu(}YX3Ay*%(w=it2ec4P)ACYp{2FVm+y6OgDeHw2UE^DwHl|fmaYt=v=bio*UvKR7olaI(hbvt1jUVrKoEDvr8~dHnIWAhKFQ<~Kk{uLlFqJrE)1ssVq{*r#jXK>8c=mdYB9+rM>g`UGj6E9!$tT;tKy|}kPKitPNoY+4pok>Lj(hr^KHfNSA%@o7>0Z5`%C2^l5&}g`sGeNLD0~dY(1Fa64%`S%F1~fAewq9&dUvSX<y=jzz3Lk2y!+J6cGpxWH^&1{RILI<W%71<&i)8{#75*#A3i$fhOk2}lud1<$r^Byy-h78-P!b(o)n`bWu;EWFch=lRF74cCs#l1Z2R?*vPOZD_w|Qq+iUA}_iP2nSly`#efU`<fe<1-7(hZ3!tnv8NFtQUHb}CK4f>kK&YXAVo??$0$thE_*mK!oFw}}BC(3z5^?vosb696P1@aXiQiq{wYAyap^Kizp?l<c0(2Ac9rL?ehx#g~WpYl#A*QA5{-8RLrrIgOkJp9`CVv}pnb8caW*QKzsZZ%Q5!H!`R&iMaulc{9Uw3a|EUsIXUWW?u)r(+n#Msm)kE-_`JDpwpiW~G=nKDo=^qLoE%78i>VHxetWC39)Hw(qnK<t7wrv9lrho{k@Td!J|^$N&KcQpboEWhoL>Pn4;*x&M4sD@NiQ=~%ABG%aXd0Ui#*Pm3YO6f-41DvvP_0$ZSD13|3c`OxY2Q(E$1JH*;tC8I(QXzK<?m@uRR-+~3LL8s))_INz?%67ChH)DnUq+hawC3*5_un`Dx6bb62Pe8h>%z2w9r;Oy}q;=DvhO0E#cGRhvw_yQUd&wpT0(Cm1Y!GlIkg2<Kcb+<TgUAbXgX988Q=72XQfeD*#H3r!KrZFUrX-kQ167S!HYVK2Q_1jCp37)dDzS8PD5m*wUnRYCYB5i5S80vjViSVvLl6SK-+!8JXGiyU{kT&9^f5(oO#f8ve>rDIPMZ^Tk7x4aIH?X3AkJHW{*W59l3fhILJ1+4YowpcwTU=$t^8k~?g7n_dtI46_}t3M3i2_=@BgT@qZA;IVZN~Mq976(YLcfXPGU^y0G*EgdfIMdUrDt%ztwu1UiVM&3H=z{f3_JehF2w(R6ZVoa-eqa5P;Twy;|YL%iCDGsIpN`ZImqBd!>j}1THk?N+2H+5Yb_;Qz9Wmh_nFczl&_(fDI->gm@@#$wfCvg9{#Ns47ywP@`RI4=*}}ge#Oo&_n8w7J~~gP!oy#DTi{_oe>r7_~?jNgG<8#`2Y&j2TVI0pkR8ufPsq-wZme-LG1XbHDGjLf(9>A$Uue&7mz+aqQ?hz!9lGPcwoacLj@t+K+5lWDD6-%9bDE^iIl%uFCxKQ_b4rlb0SfPl8ZYz!8lLn$~HhQt>nVua?Zqxj!D4+!y;lyv4Uw?aVsk!6qc(Wb9E`j#tD_~5kIZ>m6h_Ys{`mn?2TEkbo$fZ@Ad26rIPhnzdzH@BtA%)W)BmZ5g{TTBRa+jGNs4-m>vUN`K7w9Q<^7Gs7{&dK6;7N-np-eoZoeexVeZsATm%>uAA0s#thWCJA+7(QcSHFuq@|R#kkp_Q`M5r#tBeY&6P&6g+$ryVs^FngO*J%wUg>^+&<!4D)D{Vags)aG>~GHt$=icWKM_L&>0(QHx5PTg$)HENeP>h&1?@>Hlu0dHY3N`{JU?hyS0>@f`Nw_jbestC^E`XBxub4O4Oo!((Ypv$}vVr;ldvp9HuF^JpDIDL7Dow*D_={d#0f{aZN?(Tw|K*3*(G)@WNz?VG#FTRV`X`6(s`(7K2KdF_9+t>73F2%a4`H80%(3pH5if59i&dM*2X^IcJ=oDrfEL>iyTkO{e$8>iz0DzskS!s|S;F&M&!B0z@xxHT81P3#VI1Ijnu{tm{I|L2)z>ujt8kDVt`Ev>X-I|2P|j>2-zb?91`t-TQje_#T7keYB-?*_OI`|KmBXQ=fCvr|%?%v0gvgxQzbZ1>|nUK|Q3@V9Q}S<~xoyU-SRr`Mde#r7;4Gc_n8B(+~Hp%_eeI56uU?^6_;nZ#(a>?XEfIoUl6;wkU?~-*u&*+x28+SfzwmmNTxkl<d)pU%yADtYZkHfUZOOKpcp1R)rUR4})rab<T8(*<+5*nNmYF*W<feg+!teSqc;`zu*hfyueR{E!NK~t}wCQtGK$AugS@mu_!U}Mk*Gr!@}a)Oste*Ke6dy68%gx$34f<?<hHw(+D4y?JCs$^?1zTs!ywwIFgZz8WgFTyy<*7y9{PjvZiXQvrEfW{a=*^DvATWIloAi-gNY!^?iD{(%gV@LpUO-bgN9ROQ!c1qjOX~Cdw;2(f$*SrFx;~<QFedmrPORL@8Qyg)*TRTeMuG{5Dg&7A$IN^*XD3m_0L^h)mqXm|W8&MMhIFEDv54wugKlmu6vM`IOlBd0z4<@#*-fMB0tsXN7m@dGrD;LZn5k7Ei=d`M?Pt01v2<a#;EvKTM7ej~@vk;sA|^?r4t?BId@n2+8~wE-n-M<QDcZ`7)mt$!#A>&mjp^D3V3s)MggpY_z+-LLm~*R}QJLRH#rPf}%=Qfk~QR^;ndd&p-0M^3cNklB1)*+O$@d?O;}n8l}0rwm4?j%_-r$fJ!(oYF&~u%B#_`EQ^FP;M{dBOP;_|JUJax<?iHu&ST5#blTC!g1zTbr$wZh`9v3qKDAmV;HI+@ieDY;%=^8)r7~R-Lgz5{U}lw4G%{-x>mpI~EaJHOs5qzh{!;oRm4B&i`@W~Fby8SXuXxV*l)lw8i2~^BG?+~;v_esv8#}aR<2T7#pNgILU=+Wxc)Isr`5ceuyQO2L<<x)Z@kkUNOHm!K{?gs4Su!~uJYl5|DbD|wIJ{9bN$5n=i%?7<-4$eEY0)vXQVuYZ+VV(d%bTVa4ly`*@`D~vo=SgPdNLkYrv@;x^{OSgTqn+SM(W8)X?nlJT7IFVw%+KJSm(KvjHP7EWztQ!|Gk$pFT0MOmMiSd%n3*0m`r}jDxO%o0~MUd%*Q|0Ohd+tNaJTlQ#a3Ku3dE9B+a$EGL~__E?`voq+_;DpFZYJXmui`S#&?jM{+5&3~E%F4d?k9<$sxz?6Brcl#a<)ZWGHVC&+-|VS02XIu@O>|1FhQ-g|a+BQu8i<xx60=@XGR68SJ;VhX7*s6_dSB?S}-lP~}r8juLY;dn3@jHYQCsUM_4$Ww|>#0UeHs5}K!5DY=$2r~wh0fHHfG)Vxk)FZRCfG4Wx<r&jb9|ww9APmE$jAG+%GD-#AGqw(?1FK8{(}3J=+AXmK^>o-MoUGFq!sYcjNNa=n!sLR+R7-2n-xvX)G^o|cRKaAw0hq=5DKM5vJ>9%*$%KM4&Nf+^(I9k*-<2)KYs!Zal)v2NZART{ZT*D+EV2A{CxXp*XrK&L6E-dKdWGi8?=;zU&`cw$yi?%^MYk44+7`OO8;MY$=~s>V^fqz7n{!A{d{cQ%k;%p{pRU5ACzLypUC7c>iy56sPaFW*!|y?x%!cLdkoD1x{4Nq{lzZ+!&1)*vWzhv}3ZO(r;9OA46TjddC=>uQr|eQ-+>8Cb<3P|kfOujOC$z*hh7RQJpcltv&u5UBN3-x?MSGEgoCF0e>Zw*(Nd;xr<b$qr-buN%<45tLkY%r22`tku8TG(((8Rk%sReGtyYfAw*bBn!nK=V<nKKV=hsg>)y7ZtiQ3e8`3>T=}SNZ-i*L(hbq-aTfs9Y>9H6B-e%e3MsY&(h<M#GR*f9xdP85Ja*gjHWfDxLy2njh<!5O`dI0sVWO9WhY7UyMrqI1q3kUH(*VyR%MLXEJQ=KHv`1T!tQS87^dw=nGD(@osLSD}q#!NsP|y`{1wP!3@RrQ$!-LtLXZ+2cdMyB8)xanL{D6F)Ln0pJBZ9CdrP4=a<#UehbXg4+4mz7=(x&$-YW7Tc%2lrk>zFZ7Q4ZX3bLl$v_TK7%tWiN)Jp$0$Ni{h-J1Zc3>(2<+j;2h>$oR1jJzNAx?4|?2g5rId*F!_0LNB6P>x_9SF7Is-UbGV>#wPAS4-T$A941$nT{ymoz;b%eOvy>NZOPb(?6}*&Cg+!wiy2A^;?*ti@<ml9ReEQCP{7kmkNvMKlfs5iH#XXcDueb%<KTk0D1`C-$oce-O!O`jq<@vR_0kCwXcbv9p1Th|0VE1&tp8Auw;XY0NXcWX^`(PY8iJ9&;Mm0;cK#|A!$@ybMVwQB5+@Dr7*ITOuGD?q7jLJH=_8pt}rSLU)Nli7y3&IUqh|OEDO8{Jji&D=mxjeCVs~e+_D}sCNztBL>-fQkaS&ac!V1-em-mF$>(j?Zpc<4o+0M`Z*alVqk3ZT=ACUS=--S?=oG|^cU&a%)+t3j*R<wlR-8mCLOOl025tm$%|olWUaK9_JG@k0871r0%H?22h_+VD6I{bs^UfVS3*judMGlQ)Hjq*^}^aGfZ@&Wb|S!t*o>?=@Syb8NfM;lOGNu<_W?mqLA=>wl>dR@p^U%`04hDkqT|(qB(N=}AaPZG$DF$cP3Yc3I>B}6kriv{IzVYrnf@qNka!+<Qg!SE_Ye@IcJ(vF?W~hLPYPQpF@TAvbQF7QQe?Ljm$FS^L%7hyFU1*R5Ai|iQyVx{R0bbBz#&sWJr4x3qwZx^<uZaQG)$Fnn)3wLgik=!3FXO-o1tkjh;2*_)8Dj%c<xqNbyFKc6dz1owxQ=_?(Pw+9JeKY9o8=KhkR~_A=%$8Rnn$phB+ZU6vA@+hoG2Cti)n#FVdfPu<CL9Bz2?)d|-kaopOz6PDe}by8jW70ALW9zPq>?w;fybP#0YFDi4c<<nol7k;5SD8^;6yfTRF3g)E}5T~^#qbLFYrbJV5yS_=v5BESTxAwIkz)&*1gb|f9i)%frhZ`O!`bre}#MBl>AVBoi;>uB914MdXB6ZGbLqe&)@52xlYX!2pb<*Lh0a&#|5P;Ay4aS*|xJmYJaQbx0ZI-)*gJ)}WS1UWZw421RY%YE*J-THuNUhu^M9T925ggw&JNU~S$Tl9vaf?^zQs*k;JYN)sQLkvnMEF%6N1<NcAF65oI(4&gu&UirnqG3jIeNV^W_36AUGubVlh~aHD{Ta2>0fDBPWT0`x#b8*rldd#`-Mxus3`L|75=oXv%91B}S$<M<+`8cOO2`=TFsLr|^v3_oT9$_VfETTU%86BTR#D4A+|-MZDqBy(7xNM!61;c&^N+?A{X#UYNi_<NjZEUxzH*w?f(bGZ+TT>jJSWy(2&a7TZ3}($Q+nJ;^XTAZX>nV7N$zHzV}zIoIsU^yQK*IG!^OQ7641PQ&IoLyQC+bNUQkHVJ8cp^>QO`Oid>5fq>GteP!F9Eoc`vGz#i1<jy&>xc59I<<u^(o3YmuFk=ww}tkBW|Ms^;wS32XxB+TX*zzBf^wy{7DLX=Y04<cVp0HNFR&Vqs8xC}AXErUA#K>+^Vq^tpST^Lh*)W+L?9r=Z0$~M%aX&n-^(9G)38PxV?mR;lsbo1#twIJPFsqv4h5xyaAYk`ot7>m{Juh;nE$gG$X>VEiwSO!ofRARPho3rc|Vvbpa;~;^hG!!_oB%3Z2gsW#%?O0PW1vNbF$nQN4>G-WtW&7ol2Iu7|%|Ky57$-rg)dU-AKm`FUeqxptXC#qM11NsJ1wiSRRAqP|F5}B|t5zV@zPd5jZ59)adsnxrOqLc4D*$?f_`y*fB)*RI3bKvQy)v9B+^;v)oL_kH%@#?VrFFqdqNw0_s<(3O?iU<5R6L-RY<6n%0-ZBTA<~@P;nnOWwX%^eW`eFYHLW_fudt!beG~$s#W9Ffu=OX8McO)fp9rIc8aIxJtOnSi!At?|kQW3OLrf>+qoSy2CM#k8GT;O;Wr#rqa*lSz2ANhJl+r)W&<Df5T7!h`2b@oWEK+g|O9#7n#=C|A+fq#0Dv<|W=#@%emg92+m6#VaY?Y3>Ckx+lA0Xx?-|x=ZVE^_{dsum_X=8xL1hEK4^@<f<E{&T+BI3&}vbm@iAgMM!943*BVlDHa#eC56*1^FphAvZ%a>lQ)A8C$NtP6US7*4AZ)S>%E1*0vCh4X37fn#Y}NX4*O%B)7_3+nk8!MXO<aKY2X9UUH#9i(qj>mP(n^5`#OLh7dJPbC%NlYSXt<<H#la>99<6;iU_dYcKfnL__kA4gi)lH%VsAX7~ugKMsiBCag<eLK?W)TeC{>%ApeS2czyDpK(RoVqXdqgZukSVq)1Bp;u02kX)>(qOr`*1mG6?cE36;7g2ru?IP(4^kCAK7AhC7E+C$T}}v5$G&e64hrt@VYlrbvZAd#G=i;N`6cAhBOuixhj@>=X%iIKu3dH4o41M^%OZ|AmGa@@hXf_lF4+z!=%9b(N)NNEPQm-L0prqWnuY%VhF~U4UV+8=^{B4B2+^<Pt~TMGA_?G!)%w8?rlbo$juc=(2M8*}EH*Yj(|}Xn7xzar@_ky4ff=0kG;eW3j|(3bLA^1&L{lDeVa|uWa5h|cT(b?K3zMF`=I~+7HqfgHTP57hVH1i>?T{h=M2v3X2?92Onesky@plU9d|W3#V!0@Bz^qt!Do@gYb*WZcPtEy4zmG0PNjTe}Ab};H>I^bME**aTX!EVO>h1>f_05_5<b|9B0)?tw*4Y!s%iQ?FXsvrdni$mJ?F#@p8U2VBt+BRH($=_zg3of;z$^}j64+XYng>cUOGY|P8dTpwGF0+#X2V`7<+(g+ad=<d78$%R69i2U@Wcy?wYzlpkN2BV2%16sgYx*i@~(k?txf1vgy+s$NU7^Jp%amj>!o;la7;7N){4r+|255y`!uD^8X(riXA1%=FA&WP=4ZC>h?e|>3uB-wo^6C4r_R5r?)6{URI!g#)6J3JBTS{XnNHk{piGujekMb4!eah$o1$?r3tBWI?BK_Ged6TCiIMu&X*r+J--t?fmf$PI`kl+$85%c=ATC}~btT>y-K0Z!<0L|aP|$vK-qZ~27}Y=BQ^^s&$%$_Y3*|_YPj$5Ni0&dZzaxB~n5*00A$vwsDQ6EHZw(zH8(`u%PgV|uObQAF3hC72Gn*looWv@nRfn=|-pS2ysh49=ug!<ecv2RLVLa}Ellem)n$~RUH#$Ob)i+L=_k*Z}H<FU}nHo5*H`zpsJA!`f6{bgias(wf+cj%zwn>>ILY($UCUw5@iPdJYjSUxwvk%s{kiD16*3dqSxS=I0Z&`!UTkxH;$Z}B<rrF4jww((|aY$VRD+|2}c?kzbYdX-4zuaAV*Y93dQ{cVaxoH#~vj|Y1#tTk>b33bx0d@iTUjx=$J@LXrmtUwD0SxhzwzgQ>NN28!h~xtjxzQQWJ4JOnBKqC19gN{arkEo_!{Z_*E&CG@-CqB5prMZ<NgYI9R!Rz6AMyfT0=JMh)=bgQ&jRNBb;%0#t!yYhwX)GaNK$K({r#@9F6F<r-YIJ*z~OcO4{xr&m;r-L(Gza&sDfOZ>dQx`?bcIme{lc16ll;Cd2IgHiR~AQs|r*xON})EYo2*%h|p))m;@7!br;dIjo=svZ8nyOJw2rp@M2Y|IhiXOyfKcto!FxU{Uzk=kXf7>0uSlI5jZG)f<Cl3<<btF@K#S0zHv(Dm>T=~?_|#}-D962A!CI)Vff>9T}>}nABU+8AmWrwcKPu+d3W5Pm<9HXB<#0?N1~E2e7JG_lSO6PaS)ROe--q>1>F$6TSG1vB_MX2&g0~^NB~UQ!htOD!lU~7(Q=V0kfp$tBsGYT$uejI_iw;*hrD6kU_xX4vFO^$;HBanmr(($(FK~XUQo_D?*+W}&jtr_9WMERl-P#H27jAih7B0$zIyjd9b$DjNOE0_`hx_c#rDQdhwwt8RTj8?t`z^nzy7c+-NQPEJDu41YonEF`a8(oz5Gd%+;&o%)Z5b+uLxy8gX+4GngS*+_Wv}7*ri7(b?<uSvs88fPk9sS*mbKhD$6iHfVv}ItCS=#bahaDb<=h(A@qwcQG1gU%gL+71ERO2G*WgE#r>Bq7xej-`#xLx5gyHoIc!!Zrg=Y|Niswrs5=6=I6fnasaLEaK&xuZFNRdX<wqTvN+Q~Bzlz<_nRzwfRr~t%+fLxaxaLsOX4RXjqT>AHwiuTPDM-`^U<Z0#V1GE-Z|Q8o8XfXTY8#=!rv<*v<a1XpW*Z>Zn!E$fDa3QBf~afu<o(UR2b^nwKH;JDlAj1ESLX7VAXkbQcLF@>+VfQpES+?d(dl;MnwDZ>dD=N=W{_(2_H3B>`!c$?;UZrrwGbe#qmN-g#s4uyS!rPcW$<}-foYSIIlP^v5(QBHFVcP|N_X2H&$_#aOz{RndEEJ3e&&Pbzb4q=|7v~!sdnle8;#|^1)87z6!0AMX2Ut<DGL`zYy$MNtA8Rmd5HLDQ42leBPrbUnXCg20UL(bU1i;Wme*&9^5G4tpHi|6#Yqq7^<l=?!IBoLJ(Ms2Z?BF+TK!j0B(Jd_@|T>2HkR3tE7Vp;qgZ-Hgc_a5@|Zm0Q!2koW^?KjGx{UdqJvSpXlgWv>sJ{huja;t<I#-r5FVvkWDzvjIbJE7rc1=ZjQ*N#TH`a_K;jr;XNXxqLTek5yZQjL8Y!aL)~}NFHf1}i2SatIao_O;V_?(aEg-wZ`yCd8LPR@RE>9A&v@F?2(U2)g%i8CaPo6_HPy7Y^)Jc2IG)p^-S0edijdY3wwI1`JkFBH<sU;3)L&kEQm6hCPgBZ|*L7>;9kGW-cw~G`vwO@qj3;B#R@O6~H(!HsG50%lbDvvv%EX{C}(En>sK0MBjFT2k31KxxCDc#cFAkKPl2OZ{NHZECwMnkk-3M;xl%?~XoRYC5-T2K)<Aryok>0=bvdL0!iZZ2{yM8Pr$<ZM9|xrTGG8`&~L5d6*Yl;T`(3V=2+NlWSqz(%U38BnGy`QMP5qO~5c>kod-0a@)i&{H{s4E*H!2m0X4-YcFsLQpe`p+bGcFQM-3J|9NL@Mx=JZvFvVWC5Zb5NBWqLAZn$6xu@e2<^{HR1F+1Ma-p95D3W#68}QW;pG<Uq`T;YZhpCFW){#+fb7EZph@?@&P_74W|*7OQs;SzC2U20<+UT(28!k=vD=BB>(77Uxyu!h(nOH4geh5Ai>=V5Tfb!L9N>^z4p=iK@(n3a8y;<ESi%fF7BK>yRgR2DUOCc~jF{`B5ufHxjY}_;-5N46B846d^p}x&k@#aoyn;noK#Qub!(r(!b|J+=XaYQm0UNnriHe01NKvZr(#_EEZ_-)=$V{C`%!Hq!li#z?HK(1g@D=3aR?6qz{un`qDi#$Tj$1gU#&!r}DCC<J4qeSLWKlfdndX3QSj4yN$Rq&xCy{;s^7@^Buu-N&qko!-{Y*p9WPu8R7SjE7(<DUK<DE_}7~!UQoPX{G+{HBEg$M3@4%Q3~l@|-q7{<_v0{9_5c~gHUVQwyq`u#?+3ekvnyr$EilEzCYj9~Y{*j5qGj!`=aFbE0*JN}_NIM`6`dVnsy3iWV~4zPx9v6XG)=M=zWC^MzCTIqF)m+3y3lMe)xu~Lv~#%&Opl8S9P;FfIe(~asJiaXEkC=nQEUgNBdDKKy*6*D_B{8DNVs1HLwG&+yoFy+>&5Z~Gjs1IsJP2@?`S*(``QUuIqZXix0IipJ?(GH+>G{SW3;#X7(^8GPxE#oxsc8h|>nR8qJ1Ro3_$~jqozLl^LQKL2}VXlm@8ioAXoFTW+RQ{)QrD|SlMD`5T#SWU*e1#%FwrzCaRtI?ut{%qZl309w9aH%pu~mZa35DCFLt!eQxRy6O6Dn@_^`zo_>YR^N+>C};ze)t*e3l07>|BH^5WP%mo?EWjUUchGxc3rz00w78@W8$t2i7dgtc&ZxDb32O-6Ccw92-UhbwCOujY+WjQB^5Pno{VMwj46Xs(Wqza~fJplgqzDOYhWE#;O*=MCzUYW&Xp<%p3QP-Ccc%_-@7(P&b>+bABXZW=B7}o9$M;g(Ge#Cc+GLPdMbQ@VLuGZ*_Pugc8bz{Sm#_#_=v(Jak9yJjrfDSCpT=BN-`h9Dy)jk(VWYBo!z{6baam%tP3tM-fg{@sh+*W)Av7GRB9+i9|f5YI=#I)=Aon9m4ra;^EPCu8ZSpTok~cNb#})Va{+uAoa^UWN~!LW{@D=HE?o=#g&P)j*JXRFv}4BHJsK!xC7+3xtkV6brgu{V^ZXg+fj)9FB{I&rX>XIy4>=xwx`oXqp$?Y7M(d@8Wdso3hpty$FO%Eso0F271??74%_6pkgZ^6&~s+5V))h|TJ&!cu=~?lRfCS&FozB+_MRRM)>K6u197%X#?cvZ!io&Hxy=sPb{Laiu;II~5CbJRto|cXbWW=3Zh)Bbx)T;$4)-Pppm9icFFQTP115UZr`KvyApmT^g0P^TamUm9(_63I0(%b!W|Sg>y3~!P48xbLKsXG{P}iVXA9pg$C{k6VE>;^=k$z3nzptXYrM_U{r()bNYD^{(blOhNy`uLWTb@^?z6Z_5(~|Jl-dP#`)1jJj+&AX1@C!A^Ll3+7>lE24(2x=gr3AaT{ZsQ7aXussP>QkWht^oNDx{)1g>rZk4#Q#a9E_7SJflqqu%pBKGqh)_X8;DDO`vO-g`2_K5~#?;iL?dqT*2R3JiBnoJo9rI_-eNxAta*0E${)OQjkW}u?uTin|aSL;d^rAdiKp<#%bDo%#AtPBmVQu0vli@V}<R71^(y3K3piC22r?af?*)=ZWn@f(o8#vWnRBSo0OLwNCDRyK|B~fqhO9&J-`sGbKM`(u!NfEcm})Yhh3n@?TmaN`ds^P^MS9mudgc?N))fwW|N<AJKa(scG^D%WfM1}%Jp!J3Ac@);^UZF-J&N)%jS5kCcr4~IIhntQJO`}8iHhilBpe<FUoD!t!z_RL^C=~3*vjZGp%LsqbsIq-x<&B<;h3;=f69d*38KdSkFy;ml<P(O)L8!{;Gpn=>-G)dwFX?ClWTTEBYFIG~grs3i+|I4n3gIZA^uJGAEE-hj0;$xlu>(D$*kAcHfGgUy6)4I!qYRU&Xar%(Z8{#UE@TB0X9HCa5uk=Y+zgF@M6kNfKto7Fjb5wx&P`tP{*=_YrHe6o(WzAOsASIzWC+NkKaqKR!XW6|Q~_sKzElvz3FEJq*?_8!FL`00+ubq-SM}D2Jm3ja;NS3zKV@LZjZA<cf(iR(?X-p!yEnSKnMr7k`z_VGRw9a=Z>6s!X|jDnFd_J+&>WuYv$)KZUfGdjpwKC;Ff!vVwV#9_VlJOQR<vEqeO!tHceHHiC3rnI+<naKHZmNhXGyAF5%kA}4ro*f@`hb+oi&s?LX-@xMpZwF5Ne<72|B#;zn9ybU_@tAGY8x#AZWi|CdpZZNRKN~Z%$3Sup<L8tVm<vp|+9X2bRzu-J4?)lgeHjGCJ3UGPfCH9;m>4J^C^COvyISQ9|zaGy^3Y?yZY&gbHy|}b5sTkUjiTqtcye~2ZH$uE)l-FtE;O=&Fiu1XyC{bobuc{j*b%Zfm2=de?sJ{paPj+0q(o)A%Q?J>x?}|Y62LvUaPC~^Aea#d!&}|l414i*fjTOUHZsvu04M10g^$f7~=k$3%$n!-#gvm6)4R7t|QHk#HE;k>{4&zU$rL|R#2dhX4U^#OmEF|7ej_B_O`h(1bobnpEvwM%3>OG4px}?yvjZyX|=KXEbh5K;W+!lmZ3qMO~y5Pg@gq47bnyXBa`Bd7%6zeRkrU8$M&<-pd<QL%bU-<A?dDnAccM8XX*n-c?IotAvOgc^1VgX`>#7;(OKw^>$E$xWwc0&*<t=990dEhh92r1>UXdo6ce~|Vvdx*!7er9MV%7}GcusR5AriQ810spC5F6s|qO;4<|RD<K|1}N}XOX(agN{6{M!eB_LH#upYbbHhHVVXa3ABqR5c!IfES!zRvWBhb#cSnM}hHnr@aKppu2*qFGuk(_>|65pmS`DW+4Y~3{&z=4V6oz6I`cpnG6-SN7W0Gok=-!YG56xPpZQzHdggC+E9Wx9NO5a-k6|>)|hTqR!LUVt)Jd0#Z_I>bo_4inHs$wNs`{F)bIh;}_6k3)WbVuVrptB;w+R5O*d5H~RzxGj*kq;|h_INe^#@cW=N5>!g)MxXc!9b%uPUnj+b|2hPbQgmm{V70ZFiOVV_9O7BQ(}tgMOFicZxL_5I$ZH4E@4``M?3F~)i)<j@f&qG6E8U88G>pP!cLmu7v{;-VOQoSh-kg+yXtg@W>dL#7qeH6w3;E1zgt^q3~Toq3Sjkb31rQfwM%4VM&LW!kSr!$g26P^;Wnqi-I4t4X2*5cAvK#p)LWO(hTc65z&q13hSf_9%HB**KUAf=qNWq-<0ZM(u|i{@(80o91@|F*-7!7~zR(q(6I=+$E$OsV5T#bsEzM#t#vvdSsBG`7wtn+Nv~Q_z{A%JfAH=hxbV#+B4p$SuoTy7^2s?1PV5_E24ei2c%F~M3c1+%v909ybM1l1U%4vp-Z$MjIuGzn*h4fgr)|&w?h;fQh0)`L|#(!%8hPtS%&i39Z&^1oXA*^$)0;*PYt~6ET;2n@O4KtrmNnhbW*}zURhcsr4^C9xZQDqO7AM}JIuDB$6DP^DQfxFywzqTXY<pJ3wr7xIDxWaD=rv!4H8c;lIp|0?b4X_V|tfjC%${`=Gqi3IPZy)p!G!{{2c!q7%Z2)eEU(m`6R24=1PLU;`^Xh2YjxpAOoBn~(0xIL%UD<Qi6d*u!Rd~2*hdXAwl)t!v<c-BLSW9K7EofZW)4KIFQE=wBUYiui1DfC>Zh-qWx*g*<iwy9*Nu^ejJ{bagS%H-pch{G{5>a84f|8KrvTlW2+KG}ZIcNa8lsPPT$=wypQEAn$W41)|uA!Z}vZk?8#H7ei1dHJM4^xh&%N=2&hB&c|<7HiR)cr*B$rfkDzB&Jd_OSj**VI$}_%N$le!M%t;?2M<no6#|AVY@Q&iqL)HvDkN+1ZQk@9Q<=rKv?{gV~>`1_9=Ew<-ABiO*nemYU-NkB&P9cf)D7a0=SJwSZvt`=$S(!^zFk15M+ojzUWsyRs$k)X)Cpsny$qQ^cM9)n3?<B%fPe=zbZyn!1Vb?@2ogRGw_q{&{pEK2S7|xlGCDvy;_s7cc;J^c=|sW|DzPj+@JXPYu)4d-(lJ1Q2!dl9o4$Tg6HaH~V?-+#o)%6hQpXarCXBd$#fx7TYA>m)VM|VO&fr9Ex%n!grRq&7YZRzWAz8hxs0iZ^e!Y9J<}EQ5Ne>+g(&=Cb-`-nn)FivCbA{`9g%9%rE$cSN`jOKBlc~TDfMtvN6xT@BjCVz?7L8x^@{>^u7ED#GI)~6?W2)@C^WBTfX0hw)h%jZME|=6eG+5>pn{-4qvK+GH`>>#t9`YPXp^KwNmNmqKR~uD~Avn6H##TV<OU+mjuT=??z_!Jw}c=jVzG{707Yq{bh=*EdC)H<i}V#zM$fa28Qk<Q$9Ipw*}Bs?jE$2p;=2juLak@wO6)ZhE0>zk@(6;mY-Oxj_<i7)wJng15m%`G^R0E_ayQ~6%@CmHUgL0tNZiJjqeK;_Xr_>Z20i5pWQWR<mnIl_DlSHMS{SD$<4G2BI;uBuYHBj4!Pymc7|YwSHg3H049LGrEd1BKEo^AL$%&uL^@teh!(YgApy$S@OZYB7?Q)PBkrVu$=uIKkx#mq5fMWO19+gESp<!^83Sqh7ITtsw!Qr>5km{w2<?B>6PZ(8RxOc|oxJ=jvfmY&0K&z9K=8Ikka@{z@i(%A*E(<U3J<A8io-OvOBlG_DvL<Vq-mmC32`eA+?v6ObdG2!#1@8e@&aXoVz@LI$F1$Njf0|){_wfQxY=B5Ln@al8BtwhO+LT~mZgW(6cCE2uPq9Y7u7K>Ppr<rcAJU3JAg%#SNNp^(X?aU6<365W!b@ewqCIANbPhl?wY`$?_fkpxY>P_BujTjhiUP<?*EyYM1>Vy4kp$W^6TJ=5xZy;m^7HG>v`tv<EaD6i)!uvV#w3W81-usZ?p*^Twqi5v<t9Yt9|R7H7!m{Nkt_V1`b3f4^vEM`K~U<G(Rmr$d%NO8gLAZGTvm<A7M<q{H|O$%pS(6Rc|9JaI(VqA`pUbB7ES`1EOUl*Gz_T;n^7^4mQd6-pa^78Z*Au#uXV_f0=>Ykp7SaT1++h>Sihc#fw_@sfLJZ`JJsDD4Q`UnQlHwuoq1`I(JAa+1Y(vv)dd_-HI9|PXec&{FLAVcDK`KLig}s%Ao?oNfxg#E2u-`EIFd^;v|blVKnFvI!s_vw@v*VmAe*|^oYTXCni64P+A2W;6&tUf@8zw&?yuVwgOY=XP2zXdB6)YYKFG|mKW7ws>1n|ebDeb<xnNQ`U43eSV)nMt9>oMuI!Z4E$qb(hS06~p#KqQP|<PUXc)%69(PCW5~xW<Kjc+0mYI36P148JRp2a4xDe}!)(Uk)e~06LmxNx4CVA5Uk)pGJOnk_o35V);zS|f~v2;V^c>VruZSX)!s4Y%Z7Y6{S#9(<l*{KM#6S&ZAfv&OsC>_A4nGU^^rBR#VX?Ie@+#1^^##Ni>n#!s%OWi?5CgYKFwOZWQ{`hNom?}?IKm!H)BCVydT%!FxK{<Yxn$xwO6L1&OGodml{av_rch>r_?CQ$_C+&frScXQ`gY8WlBLtd?rIdV9095u{FF;uXa-yKA$T?OLq7zm)ERqNJwlVm1k7I2X?q$#{3`_wF)0n?);uO$arE13mDT2XQ@GRtBgq0oDn&Ef&7LTT-K}W%UEZp6}E^G4E>=~RXe-~c-x0|EMS+jUw=QPXR6};$psS^JHf89_7wDAVaJyt<ya~I%U2+0u@Q?|fRQ*#?qIZ{r?S$PUA2wId<{%!#W^#dtV?*a4XEIkgJ@-S=1&!i3h{}Hz{ti+t3xC8w|zS}(5Nvip}OlZan8+>hP;)d1sf@FiDwbKGm`dFXG!|dHAvBApqvKBSGae|<aLFmAplziWwj;kO^49Kwr0gx-=n?xw81xz904|1q~WlxDci5paW+ThlY59T-T`G%%bs6RLHIk*y>;tjQ1g4!+@GYFxnYQRL-><nmuQ^TzP#YMCZT>yt8!oE6eUK5G~{r0=tXsi>p;+w+e*6BQ;z9V7^TKbheO?_v`oO<I!Ht(Uw7R2f*w#2zE32g#HZl@d#P%rTwa}ZO30fN^_Nhy)LZpQ6r=t+l+&R$;<t(MY<Qh3J7_UhKwl3ZkS7KM4w;-Wo+j<D%zP_u(%nNpUsB#ttrzUO;!&JSDr12&dHK(*A=89$dMk+v~yz{f)WwnZmZVd9_DZ668_@d_^V@j39*Ki~=~=P^&rg~bM34gb^eVL%_YEI~m&47Avf6p3CH98XI=>o0l(yYepxRG5+%Nt}Uai}feEWTkY;R&+Sq4yCZy6}NW<=g_=3TSNn=so^+3p{$tz=Vz+sX%YKkWQ?2PR1zMgxWp)PF&Rd!AKe5`&m=c~Csg$%mVv*&-vZADI6=@Dzm@s@Z-l9hJ#lLiRV$Rs_)i-g9dv~z+{)29R4*0desC_!Yu<V)6=(4?BUCaN^JKaQit-ehCA-0g_tEsju~#c~L9kg3?UyeP&N<MY`e0xPIYu|r)<{d}-3<f-d%AQ<d#R+!6@V`21_KUMcKrAQyQC|r-fSo`UJLV93??8igjXK32_Nr&NlaSq8<`ow+=ro%L)IJvL2$K{+@@7#HWkzsm*8&F_EO{5dj#9*%ty>6P{u#E*BXvfzFFV;1xzvI?I1YU>30CluPoPUztM9)Pi_B2Em0;lW?B$1yxvn!C<bRvh1VQ^fuDJE_%?k}IQ;xEWBRaH4qx<%91WJ3weme}&5<w&a@%x!#|+N2;pBrlK_~|s{x7)>ZgawUKp~#-67p05Sri}1){PhWN|5UJS)xc0jJM>koJ**(w`jd;LrE#T>CfDBNnob=MEd4v_YlzhJlC-og5wYHF^2k*{(`GO-n!uP8=;cOU}!-l;Lb)DwHL{(+-6mdve>utxNwNK><7s+ZqNL?sbU+yVg%-e4Bt~p^_i&>P<g@j4nmh2>AyghfeJlq$0En(byNBm7$fiu;^H*2_iC+$FbtJcCZ`3-k%6XOmeC=gv~EDR`oYMZ3LHjGbbuYY7P+#7S^oWX@9ej{oRo@v8Z#1tQR7ULYEBI~^G1<KlA#gim}2n=4$~`mM+u?AATp}TMGwN3S)}rLzy{W6Xp9iOr>+pbRfS{V#;4YM#ihLIz^E%p3+1xCd%zGyzqjSD>z1_}>vmsVw@so-LR+fwMburarH+^o+WBYr<>hSu2+y)i%(9L<*qaleEq}F%+LFHGk8LUdLjlV!-iDztHWT5-P%Zn*6QS|k%5=-E{-O%GUlXc=mYIKw-PTZ|tDSk*^4?l)ye2<lAWihG$24}CXgv!FieZxD`Lon22n2Nsne<?Bl+5uI_-d+Io5)67s~^>%%mUxbEPC6j4&7VnZwp(RPuL~(N$BX%u;6%AmA3M@_;}juMF#)N^&ApLT$X7R^3nei=&D+TKm8nT`>0MvZgSvgyPcaa@1(BcRQJvy=m4W!4^^v@C$-&()KoK-TTV$rmvm--RDUnw6feP6m4c2U2i^sW=SrIY%=Gm17$B)6SyA#g=C}YMJgpJ&zLXR}s4z2Nh@^5wXRh=wKJMg$&}R$6#_)NH@+aMRdtb?k(Q7H#*r`K>@mn1ih%87-|EunLJGi=eoQ}A*5Dc1Poa;U?L@<(C0QX%2KJV|-c|h`^X;o{XobO<mG?vPzHxK}&y6q65+BB$uOmEqDaU7I-t6R+h97q{e8o<RqURzvhzYvuqhStaZtDWPGU!Xr6-J%mYEr&`yI;Eis31k}Li4v2<tUv>(SfLtMxt<KBJ(jh!)MdrdqZ=|9F|&Wf+N>Ha9EG2PLzGB&P{fKlz1GrWZeJpd2E2vSNJ576a1Y1cbdIotY<WOR1+X{_Nv!DePv!sZ4NN5{!IBVu(Kn|a6`#u7nj@mI9Uvu%Kxw=YEulqKz7wR=`HsZSJEwZTZ3f^aI2djw?pbyi7St&@yKJRpJY@PnL5m$&?^51)DXO6dUk^ksC=IOX<fDqL$cGj7?UQ3DE7DjBvi`0xBjqut&<8S5Ga8`=wb~RUPtAoVN<b#rLM=|MaVOdv9?(Zaf+^U!h}Iti%3#SGqoA`B<*Wt-kp^~bbV7@FupTpYHI>BF0XOP1IV9xz49Kk>%S<{zYLLo74R>ZOgyM&l31t@Wm$rM%m)1Zgz#j3H9HR&5lr#z|EjoSoeP~8e3A1Cd0#Aw)!7{Y_U-r(F3~d7Ne8cTa;;MiGM5+{d>)r31E{7{1cIdFE<-qh5ENINlJ8sk{oPa$%!lTrjuSGZr0BlwDWDBsr0I>(Qj~=MEJl7ppuiSIq+Wve};y`%D^=~YJXhjLdY2OJj1YFzmpDgQrpeVlj<4eB%PrXi9#_Yk-sT->M`LxGLl`7&gV>vE4)4%I<Roe%uF|c#uT?I2LF~n&eTCV~O#6{R0%nkUSvliPmIT+3Zy27aqSIF06JmUAXkLW{gJ|)zc`oc9bnX}Y=gVEWuIAvGizxavZ<Pnp}QC=VffsoRBhqu2Wb0su7k1jg|B;ux(xlU59P|CkbVD=JjuUF7YQ2I(a*a<FbbQwZZwgf6`gWeH+Vhx~Q13e66E+g28ucJwJ3lpRBIE5&WIDD13#gb;bI)0h*K$qPJ6t_PFuvTusZ~wZ0)pB*T_G08LP{HLPI2#8gVnsoMk)7a%Ca$9U8h*iASVv;9#MqK55Nyjvcr2j_k>K%tVxF=hb>0vl)~Dyc;QysDNSdGTYf)ekZsOAUfe2O6iZ^Oe0qo%$X3jA|#Uct4t`mxy#2Dzrhi%WqtO74iNpW1AHq2o%8R*E6fu<$@=((txR+=s-KwxU2hp+Fbz1;i|&KOL1?c)c0D0dODCkvFH2$Y6^XRmR2YnrDw7OQB&3P5xgA`(=mKwIdVs%<9Xo@Y>n^;IzdIsaJ(=J4dpY(Q7Jj!*oi)`ah2jd4NO_e6|}eqI;kMLhXFD@Vrh0knkSnhs*N3pT#Bg&ExLWvWk8^hBULY83yH=eT+?b{36Rmd{3^mn3|H01=Z*kf>>nO8Rk2W|4mrzHTJL5kRLOSjf5S>|5aan;pDv$*@8S9^bx%ok^T%K-F<guiIp^E1Ps?Gk7c?rb*bn7qGX$&TiQ%fe%?kn>C+!ls4aW<W&hi^b#7vNakn;$FYyH7jSy}xC`d104&&IZ*T?Q$!zAx>zFMi)66ZubTrgK+uM5cr9;*nJtBIc7o>g<003&-^L?8_MkK@6bw%j;NsAv+vGAoe>se4?`2X$utI9wQt|t*t&txiW9@KX|fu|JSB6GN`13d=obXZ+~Cw54_{0@)uM2>x}N8!T?=J1h}oBOs6*EhE!PB14AAFxW>G>wAFt%&)vc1XPzF~5>YFqd89CT8H`AR9Qm)Gh4bR$`3%H&;n#>(wrS*=r2#T2e@8q<J@>gA+ue?6!`$s+iqsbHIYtZzR?X76xKvRnGQff(L>QVf_SkH)-u(ZU8g{MTDVs+sH5Oys`^lu(c0+b}VvlfvJ(zICqsm(2v-|azx?S`^|z`FFm9-*XM=r4(%&mj;(n`f`5W?&WlAYo=OhGW0K@#?c!y~lVN6v$~h5acXap|Q3SZoLHL{#+<Iw3c?A3`6mHV;0q-Pp6X50eT@(hpY~iGSeyYeRPlpeh)=l{<dVTJ|Y~B*`r3_)7f_C_3ni!?WHyn^}(M;9B>=0Dpb|&DSTNZz^pBG`#huYgpW|k<hgLQFf`pRw*k2-CZDPr!?_Va0XZKkcEcx{t$VmM@SOKh99mH{8grY2(<ft(DCCLP|D&+13b`h!(t$$}mcG`z~VoZ;LKxQ~HFx$CCXgNah%)%Pyq^%aHtE)x^viDZc3FZbZN9^!3it&Wa==I$gKZFW1RhRA7GDZFdNDFhe_MxO|}+;=Pa&rUHem9YS{TFKT!5yzB)nUFSA;2VYpFkB~&$xAP78Tr^#4-^LaI_j|&p1j4WCVQgZGtN>t8CL4{W-||KL(GN)?mf%L=S{gZ>dBdUY|4+oHo)i`nTigE%BQ!$xAQMnEyV*zh>T@Q81jIlGb5BG-#vJoZ@FR9g3v+mp6<qn$}V<6M&y`{#ixWcg-EFpc%&_izjUGqm>_2p+GQG~+C4-$JJx&KN-`O|@e_dKg+6v09LXRl#K+pvXp(0iPt|dX_gXM#a4hUO@Jv;tJcr(utTc^YGoRI;sSBvzq|dj@m@%z{<wLpAmYKZhBV7XcOF^KS?ew{R6*lFkan+^eHc<<+R_JYRP;aI`PNCB=Fas!Ny6n<2!)X_A#L6M<@<sd!aItPhZqNGf0IHL{+7^m){^+{f{?taQ;7QgcS)9FKZRgG7PTufh8GtwMi-O7v=;bac_!uU#bTh|6gsuKk6@2vivjnvt>r$9XjXThV`RV+;3p})jtvgr2<7OliQUuVi6`ka-Tr>k(GYj_CpW32%K(Ak21!Aqs6HG-Qa;b~NM44QeE8YdU@bPtBS$~c4LR@0deK61IzWy6}2>B4a;p>k=<QAaJW}*a{F^_uTMJ#$fPmr;KK32xQFttGb*wy7so7>f&rM9gW)l#c)w<To3ip-Hq<}082JWI0{U+Xlz&SB2!uKBwMDKjz5bHMBU7Qik8g~?}PauGI90c!4470MonguOq^E~;7V0)NPvR@s<nnryG_-M!Tg?g0wIa;|k8)8z0p7{37;d73Jv^}WhN-qIap>MG7CepFVG_=>-A)8xIcvvI?<`-4>+Iv%qoDj4mB=?ujfc`o=AAYr8iX2*c)-Q(>nd<i3+IJ6}SC*XMTDIWQtNTjE5J2n8~5U4mA{c5~-dlZkKKROY58*flHxLO#=wvM`5C$I$RCk$cpz&PTTw+da2Hk@jNJ_|9oFGqn;#J;Gz29vdU)>N;43jMo?J?~fq=mi!S?Sdd4r1XgDSU!49puS@Ief(yV4}d)kA*8C0X^F&Pj+<4;%PKX36N?}_Zw5$n3UdLp!=g=wagM~f16wq=O!_yT&r_HR!^85gcF9>HhA-Al8?f!Osq-$=0r3sLyfEF>#v<JZkrGw@szH`|4Q`WSvXLXExQC40C;Y`eE&Qq)3eBpq-~>+Ue^EkdFbclG?i<X50dB&$h&BFVH(_{+FfJxCx;F$_M5O(>s^4q@zG7)D4<|5;Ws@?Qb}1gkXZcu6<%cg_WJs$!tB*l)I*)#CJKd^nnu{)>1eiV{K~llbJe#yVrD`sZEWSX+H)Hx=AVZ=rW0Fz3$HpBbGH3wx;+tB~53|LrytW+>dh(pkjsYx3fz(0U1Q{D!dm|USSs=l4S#Y0yxihIhCI>VCQUU*ydQUXdYiU`{8;D0wyD^as4D(BZ!EK|52ACP18`nDt)OgMDwEdi{aC$*AbJ4?w4?YbE3AXd0YMd>1%*$R`FrJ<`J7WZhJmS&hZ+y6|X#GayKw{tt*$V-93q3OIwy&AVmKQJ`WK-VvIdWbii@L-7{hnhWI8LVsh8ZQU`q!t_qcBBp_2Udl1yUJ$`!FZ@Ng&1nETWs4;0tTC(n*S;U|mInJVEV@aa>~$V$co9gf9w^D`HP2EMI&R1U-DP1s>lg!8jN<UnADOo?NEWNcuC?a6EyUPlYZGwR$CP+Wg6Yf+`WuLWT&OJNh4~Y?9=b5(m0ydz)O_xoDmBsLcCpq$WWc>!1=M`~V(1g25V65uvJJB`cv;oSviCQ<K;ljS@Vc_)5$6xW37229B07<*+$xd1(SsO)_et@a_H>oCfNRPH?oPDRE8b;rq|SYe`G1s;ec`n=x1IcYA757n<m48M;P&?4tErJ)^?B!rOL|eE3XNJ(keYDahyQPoarEz!oEn0!d`oOzz}tSU)EC_iDU&p9DejRZZ&<O3_CG@UeMRY`RGA=n3f8K=MNzKSln)#eOk6S@1E&LwryCoPzYEM8*uH{@qYvoQ`8hO4?fM(Cq$5Ag?=30=&8_qlIfmt4?{bdayo_@VieN{GNB66WKleP%gRRL!|~%^<;N0)dIaRB~y)+lP{<sbBtJYM?CbH@8$i$c4l?z70JqG>DM*64!S&5?~xz}tMKB?y^V_W&<z_tiELO2U>@ervXETFVHj`|TWmqFPkg5n#G7COgBIvk{wm}Q{gJ0qBXz4;6efO+{ZD#yXpB$P(_`NXu~niE1ZNpf5F?BL2H@*~0h-DxmHBt#ffqoM<$IXex5?|0!0Gk#GGiyy#8c*NmJ(DBy>d~rMrNuud!K}{58B`$53yfEs*{tj)095)`+<AkO?xJJWViHbI2bXx9ayTH1&wabNcO85+l}M-n=UCMZp&n~Af#MrzZd5X&*e|jMT^V=?`>r**D}bH7@;0#p@4E<`y_>@Hx2B%oZ*~O4=GK1zqrYQJ|z*U?hfqC+1`e5agk}sq{BB!l_E3mX?E>PCoNY#LV|y5qr93smCWeT@U-J=zmd6WmiY=*PJs=pgVSj<EtS#qEwUzQPu(coYanNjqBSk~K!U)b^#?VvmUj?aHc|_$g$;5Hj@aFx_=*yimwo9H#CjYUQFh*DLdb68Q|kFxFaNX?gxD(QxvWK9UNuo8E5&10=n%DE#W+>xiEJk>{qkBcU%WLFtaLnUB3a5C&}#g@z;1XuXJHN;EsBWEjwm(Bigr(ok_gEF!MvZWT2d~RlP!Z9vy_;n<7)>McArt%=}LttPgK>7c!2Lii<%jS*v4TL#1oJY$Y>P*%GGTW^xYIwf37%OQK?bv6iP({3xZg6!Ynq1+~MBtQT1`!Fq+Ccn<5%JV_(-Iyz{_A+p8M|s>IG@ycn~O(6K}MKe5*!8;`2*<Y3Zms)arF&PO^pgXBS_4uLLg5+6=Z_TF?){WzF$758QA`<`wM6?pS2#vI8Qqm#Z>q>|c-UIc$hstf^PXF@a6g;*k(ME3!37r&W}rxIg*;t_RPqT|DdHpxK?nWrvy*q%B#i5U#AXLOg^(-beXcD;u;+D{pyzQ4O>Qv|A@prx{8JbzDg?yP$rXog2Uf>?j@a`%)M-<H#A8>w=t$8+VA)&QOc%ugbXI~{M;c<@sVAkV?SZ~+w<jxEXE-AVF1?mWu`uZZC(&T3DNLDQ|$f*nPHag-suCvri$+jWXPjn#3}dttj7tVN#NB1x-(|1yuZ?>E2R5_y(ER6}WlU1{;65aAQi0^nds!0#UxI$t-tuSv!GQVnmK;mh<yE+VDzKHKHafe-oOTMtdk5tEa|lbRoqoO350Q>1~I4Er1^DvYjO(Y_2<(Vn6!i#s<B-$)$K%2vPZ1w({{r<e9DvEtEqV{Bmq=SZF+n=`J2^Ui=2Rps%y?GZo>LfP9dxn|))*8)R$3z|dT$Wk%~Y1Ya4FETd}baMd!&WcY-RD;J}C}yB<^h2~Hq$lU5X$Ul{+Y*OQMM++41t!icSY##HfhT0!E~c~r7Fuz75?9~bb=o)OftSwMd<kGdXV(P|jS794`<hjJ6Sg@z_73Js_~Xg+6*)FBB*GKz_ud>h6f3P-RugR^<&hqH-~bdE_%4)H$bNmuui#W3a<e9S$RV1kNuLJX!he}dBRZwFz9hiaZfq#7t}UN~^cM)}8!z+zj-fbvuywCSW&0y2y(rO3a)VA7lq7wK6YQhFhPP`<bW7MiXwIleMtmiW9EMS44)PPqfe=~V{pD0y0fTsmI-H}pBHVtgQ4ADqWVJh5Ux+TUHVja~F`{)K;nxBB;<TuM<1bO+SJN7C9mpw8RbL~n2L+aJI}{|4JK;@I`=LRRhPbZpybc>ZZ)Z+?(#!;fYQA&%oh@#zzH@(G+^jX}Q^-tO>ihc|dj}aAoSn6{b{zAi=W2dn_u>zrFac)E7;Dzje)fGHg(g#HQzgB8udZQ8qxvw1l;&{?>fJRT;s<(y?bBo6U>@F`5842j6phiXjMtoQ0Gyo8^0fuC0{x^Kd?4YaqA5ukxO&B&=`n>W+T4~7P?Y+bX($a(l@0cWiEAuDeR?04ooea(@4c9Ku7A{Kh&UhmIg!;Kx^pWPA2Y9#p6<8LaAUuy=y2SJ)REiUmdKvO>4D;3X_nYJCax!2QakU<FAGXNgm$wI6cVMl(y>=r3d#0IFTPyMi_kWwFcJCCJ(`O6tC2CMX<;4tSf1)~Iv6EKXQ=$(Ix6#NzRc>qQ|adfH)Lhql&>u89CzQ!bfyv_P<;mR)AC5rFZ6OOy1}}3v6u`|d4{@Ca@9j4r@bSo$dRL4?4Xs%+*H#6;6ByaH-Qq{-+es`)C@xfu23I*zKI7IILen0b<a5B+j2$|zvohI4<lKnaJTA|j7~my=I%a3`vjbYSvGUfxM9n02_zVc+_LN<rg33Qj$N!kj>4U8780mp^&SU}hF^tk5IK6+sEEBDJx34&MB|vjnm<gBFPZ>AYVRL31oB}v$bv<KeQuG$i6TgJD4Zf<*R9ELUpXGFh1RvIlZ<YVId%y@t%rw~yjf^@HkiRG(?#{6AG>pX1*~$8_kXf{w8XYc9$(tPVWMkJz)S{2!h8b%#*^>+De9)g-rD*gyN!`E(jrWp6xW`Z^S*+b;?Pz_sPkKQ9(Jm9FT+`wM4}!S8Fbv8G6wTG#*X+Y@JHU88@${|@)rw~0tDaNMd{zlt)Gb4ZAcu3QRX?No`SjDg_W%n__GG8q<&9Zb-q86SgZ2f-n=cmcZ2aB??3DTN?_p0dyQ0eKA+i&h>*=ZJbZ_d{OK96Q8V-e<>W#tAWd*G-m`zXvO>3c9w?<av<|ErQ#*-3CJ{%m38Ww`Gh7x9rvKgNFL|}i>B9)WT;%nxH_RLRLpl9&_&^N6#iIci7V|eIeA61Gh`DKABo^dMjFg#jg`8W*u-OJRHfA9<Pe7K*Z}&W66n;{7#*%yHMq=R!CtYV~9w%_G?a~5#=!&j{&C9xri14uH)posP3N@&=r8D_Q>bu+n97VE)2Tr6PJ0{~W`2?Q&v6DlTd=(whijYdGpRp`&VX{3HVUF{>vJsB0!OT;UF>upOHdfNL2sh~xgVD@s;vIx-3c{v%)vqjX&WvP=R)$o!7@SggAA7A-NiXOcV?J_N_;@8#X+9s9VhqHccVE{t%pkj$PuG;7#6sTcH7)eI6vZo{IxJO>n&@r<KpeMUE+nq(W;fP7rXvu;;W=x1H?IWtwW&&<c->7w|F1iTg~$%>k^)rW&1~)bRnFU+$pJL+)K0bK>@;aS%~tjO?wu)fZJ-Gu#TpkdD;7&Cdgu{ehV6xv6pdH1Sr3ngoP#BUT;3NlUIhn{8>>w)`!}qn@}U_2jUMuoGkRHKbB4iH_CtC9`r65l-M`m;>p~d0k+^>c3Y;Fz6ti_95IOQIcB_xuzZ?p};srvwUXuUw`geL6>uB5rJG%HgnA-W2*T3cGdf$ezIw&(5xo@MXhK`;;a%c(An+3`IA{g8h&%ASnjZ*Nydm~T-R1$Mttnxfma_h(7kXqQyF%r3yrnf(cf3a05@AV)rj0SzBooSJbv`O2-vU}i~ynGbDU*zG+s5F}{Fl%tx4QVIvA0beU6()a=j|9YdgGYm3yL;~WpHI4Wj{h){`iR7~Rqzu4IpVfYfdko8<o-R>(BQT*i9J!%K+2uY#>xNNwgl+UQRB`rh+SO3{3DJ+^d`^_Y)%7q<K#D<#ofbnBA)uZVQIE`ko4U<8U=6~Ap!~zO6KV<M_>(Z1Ra8~oW)Q%<gS0@)q-_%c%?wk`T&6_kpKaE*!f04T<9J-$0p_5({vo)?-mg?&9-pb)>UEkJ&Qfhrh*g`8@?iVN)?<?h!ZY>&A%B;JQXPg%3fP#IGE7SrpsX1SE5SiY%f8pGNp#9#&YARm%!!;v-pHB>v?EHX|_!%tM+=C6FlBB;!a=}@&zI8l2g)&xPI$l=hnC2jUwO&q{9s$=>>KPQY!fGKyu=Ec@QFnR)e}!D2~vW6~T8LJ#6K`d!gun^|u7>kt%4}NH+-d_$`A}*>i{B13%NvFE>qovjyQO^wBKYN#8CUk$3(UY?CTW7EDw61~3UxM6R1Tq|hd=U=jzBV$eIYL#~%z?6QG4<CP-Eq?}SCN<?n7w<H}TKpN<!x`k*Pvzr{r)qNyC6v6A=gXOICq9go{64Rz@&!&Ei?s0j=-jDCG@A25-=Pf02vCBdkka51oQ8FB7b-q5IXZ`On4?Q~$gW~7&Cd<M-OIjk-aIqh~UQ48hoXAK$dxASkLJe;q(i10G|LV^lK5?ps;`$@16+Xf+*00snN8OU0K*AI1i3YH$4MqwtCjuUvdq}%~tU4ja*imy8fMCR{l94~#J#-U;s3x_HBnOQtq8KvAZAq6+5g-=g1z@<2dY=wj9}wEv8w!-Ev%*=EwpCZ<BrQrWwtWeV#t<r9(;54b56rRQc}SQ=7f;k^aJAtp`~5j+(Y&^IRr?B17Pk34S~UYl=@*zBIRdPD-cJI4(S}YHxxLG^Ds0bl#b_|$u}3Ufx4@eD?L;w@Lg-I8s~e2$-jN}ZT#y%hj3E9JUGv0N6^P*YF2B{|1p|F7*T@N5AdbN?sR<rC1>@cnAlEeIJWpUz^FqWIB8UnA7_yXz>Xw^&(YrX<WUenfoZ&6^AB)t*6E5PGHsZyDjNDunMz%dG8u_;gZMxlU9iS}}df&L2)jkHxNGltpOoMYWnSBie9!N#m@)X{f+YWfwiFX|$BrSnVIYvc5{s#>JH8ESyY8LjVB;|tW0h)$}d|cZp+gv`)QglG@yqCtYJ*(8h0R@q`_XID>4F`6<KPdU5-X;^EA8Ttu9~i>`=pl3l7m4m@zLA?jp(BKZl?pB7P(k2|oLop+5+8`mrU$^Q{W+T=Hf5n`;L4V3tYUW?4lt}Z1){^I=X!m27z<%%a)*JtUn~b9!N?Xv(Q&w|ODb#iUOiFwE4+bzX32sP%6DEg3W**g@}V`Urlpf8$htkMR8KHO{{)mgL_{M2!s$;r>REr@I6JPjHE@V-gas#V7d?m1tExNfIt>;EHbR=Xu^4L6<ClJi<XfXSCZrINLOPb^15oHlDh?(lzY}zCNZF?LBbWSJM+L5s5M|7-Z=*N+@_BRo-wVM}UP~wO{gal`0abKNOo%!QyYX9=$cKbZHX`!&OGCy{y-dojjfUeVGQ#+45@Q*XlZglyqWk#MU)l>0ZW80tDaeAc@aE%0XYyzv-ehzGTH<Ni_XktR{5_uXn~!O@qS9F-KXvqu49Lr<BVsPJPNr>qeb+XREOL(mP_ZQX<y4ehpR{L@sk<E8*4g~HgukHt!O`H#x%z7|dUM8`sJNB04YNt9W<1_g4&&-`A1u6{5rbjmW9ia$<)A;ND6`}g9UxDnN<8^U(DIX;(R1A-@QxIHsDMswGmm02Ir#`N={C7jek>yBi6M4Rco5Pj2Gu<PK?ncnXFsGEeO%tTk}(~>CZHl)rBbOTz4~nF?|+JFfYkR)eCq^>LLJ`0BX!C?&>(i<=r@r)!^`YQGElEE?vuWZNa>`dr87L}pdcYOa!2D^-3XWf@<r)J@UlfnM|%p6IkyOzLR;>+yOBXGQQ8lQ*mJi&ghNBL<hS4K8Q`Yv8=?07i3lC2nDLFaJ2)<s{FbZ7V>U)z%jhvN!~><y(iXr-zb=d0<U^Zi7J$if-U)$MiB5>HsqU@+9C&3sFQjGvNz?&synRD^9I4kl$qAg53fw{k?-CY^`cJ%FB!dqR$4E(Yb>i=~f01(pwhZmlJeC`My%N#y(l~mF$)#!d?$lbim+5h>O(&2Akbq?GE@_DvvskTW@l+ACk$7M%;uX{5)?)RiKj2E}5a<fDrp+DEJ3XRbS0yDJidJ3r`5MI8694Iz@gLvMfA*b>3&RBJR4@d1ph!Tx&w^_@%o*wMW5hHg%^p0q+$&<wkTP+dpg%YioL5-!BoyMk>LtaDJr`D8#5n6M^r(b|vZkPN`A-U6pEceW|2t*ybakLR$lV9(!6j9m*ln;1L#}Y0btMiH5%`5S_YDSzCtvqEjJ$j_jGN!|P+7<ATf|g1Bo^wBB0;(uY9wl#E?o=i9|1uAq94eGgfI1X-WB8sn2D`Tyvp~w8`q5K5f5npc{D~yIXCMRw<xEepo2iCHkL7{>rH+462g;-n6!}lP#DKss*d|6Tr(z_8=oaXx1axzp=Gslx_J;3em%|KekMy?EXKW$cVQ(8FqD`iuC&v>SxaHOS9HmVU3S$hZ+}5n>w}8>aW!@N0;<=Y77i0%j?ba_iB2L}n*K`@FnR}+jo*&A&h#0?m5`tWZoqbK$x-1Hkrq4FIK=0kSXhBJvb_=Pkp^GlBLWJv`%E({B(?$>D;%jnh^JGfsiH#(4!1}&ipz#=Iyr3^@MqtnxDrUJCUaPD7jYN)SQ&z|qJIKHr*$30^kDTMgWyYXo*SBSpb|fc);<wp*swX_K%2x+FaU;B!Zh#W6U}Vhak37!_hF9MdXY(=^Vz57w$4^D?xA=ZYd&5cDo55@fYXWNZ;#@ZHEFCfd-!jM!j!lZAH&&6vJ7?Fde_#%0?g}(Us?YTy(gPF&}^qAHy8$h{zjxLU|HtaOar(+{c@5!6OU1`5eJSMro8&_A;hss-CI#*SEZUw#~;C_THOxXDa-~w&g^|oA{i&8T`FmKFE?-I@0F&#wmMiRXTI?ua|i$`a#$1t*jWQkQ^5<5wbx<|rBqk0jA34d9`%n<KUpd%x3ty#+6q9dIPS`1z045Y`Sf26eM~sH5F@+e9mZVaGE`YR18^G-D4yw`gr`R2#s~q!%)r*}K!4lk;ud&mW2k5;S6YI=n#3!tc-5jdZ5|a|Yc**80B@D!Sr^c#>Y(cgCRI>%yp*d=M5M3v`BiyFDZE6Z5nt)WTnM14yGj82gH;NL{}1I)Vf^&=!j0UZIO2CAB$+u*t1}^#@=}*XMe<QUaIzECjb#LPyaQ8v0qzmIm>*;Y7iyF(S6HEdMz$Yhm8@J&@1H3q-4|f@pV6eIV4DvE{PWKJca?pt$CuC{8{-vZbAwGBV3~pVUr#~Rj;qzrU25aQRux5zL7AZ$=1*2i`(<m3FC)Rc%|5)%kHCC#!;lcnXl?f+p2tK>s|&b|D^0QER2lU|1aaL>SO~WX4Osz8g{X6zJ{{u25G$+%K!Z22ipB!k1XxP9?i+P|w1tF&wWVV8@L1ZzF$}$m^<DJY)mUyb_#slIg&V<|DN%*pO6&x$H<UY^XU+@Du_72B`jq%oCq1I$<%_E*1VoX=rJ<K$AwI;bGoMA>*M_(jDx`hY0Hh2%Uk4n&mRUurX&=^aD`5K>aZN#yM*)+Awgn*9HTsp;o*b*DIDLonRv4A4#}g_!=CNlO3rGVI4c;Ehld}9^2G$py6x_eM6#X^`4r>FG2hdGA3JbM`%@iY{Y6vhby%VCq02mOkwb|&c>i9_XA>}cqeK|CVxl+ZqN7c+lH4;OHl1~?b1t|NoCof2?AEjRt@_}oMNV7F5e;AbutH@KSHm9NzB_++9LMlLzKg7rcl;yl5%Qt`iOS&>vn7VK(Q(=g@0}FNa!EW^IQ>fM3N3f{saUw=!ezVJ)5m>_3vg^HGHv3lfQirbC`FS6LzON#te%|^iIAU;ktrqaR;*TtrQgwi;@%WgGX|h|+X*9%KFL?dVe8c``NQt@5Zia>}>dYhp^q&ZU@J<jGy<O01M~Q@-BS_R$g(%~tppzf_S;S->NZ~sZD4-^{dU$Sv$ddfX9uFhWNHAbZ+i?SmW)iQlv_2YnsHMVD0O<xgl1dX#o;@XpCoC^cJPW$)N_Pc3_4Y-!a<c{3DLf_$HpU+I!3c!fGQACB$@y-Dr9nz2jby!GpoXk>w}$&1ucNtBT$=0R4=b7812PW_zEOO4#Ufe!G(+>i^c^kbx-y-XwGg)19M^MtoM=;(y*o-UPrRaEIH%)e3>c;p0?GsJIj9A)wxfTjkT6Dy7Ml7)xb95yqCiki(!tMrjL_OuRYoachVzJO%MQx_fH_6kHERxxQz_L|sK9%+s}?USwM%olI&>f-rP7VBQc$(cy|`4)Q7@xPo^1%;=|4sft&ZNti|0AuH2<f6A<Zlu-IBcMIEuj*$Rm`kO;PMzpeOrwYWikcmx9BKZTITLPem;)(Ra<2dxi4mB^JExGhc9@Q!ZE<R=Oom;7WI$6NiW*1lS{&Ji0U<WF%s4?R~0(DE6ae`%YG8rl!jcPV^Zfys>fhFg|hghTZ&|fO<k~a}%2z@)ReL_{lH#mIq4c3LMGBR82}!cC~_2iZ2rAH}}!Tx})h|y13{0(eq1gS<3%!f^R&Z!<^X3p~2?Fe#&NS49-NlIO%Bpn$5VzzCeYwDC|&*un$)$AUmInZ--A5ANQ?EJB@*|{V`wPy|J1vNp~d(I<Vpu5=ggVT4@HbA^phFh5@4p_dw*3<A*0assiNsPYv2BgInj??IX`EGVd=HUy(yVEKQlv;d#oe#Y>GwQA0KuM3NoDfF}XQ$3pxRC|K#ml{yIG+-u!aDXeL6&H8`u1zNqqx`XB?kKr+wR65@rEd6@0#yXF#R%_(Y!P8#k$v#Sep6E5y!&78@hGEL&39w7r+@#yD<;RGq2BX;wschw<eC#Q%q~L8qz7#L~W%n+auua}nQ7g8@wTZPsV>8{dLABaR;;|pM!SE6zszl&1<{A_!_pdfKUM@gBA5-g8JSSPtrdw)EVD2M+y1n{!u>QU%fWjKvy&PzV<E7Aowt4`(2N3MkQv0z&RzKVIQ-V+xb*(uWOY+#SH(qctiL~eALTUz#+;=^&lvyzf5-I$1iS`oh$d1rSH%{DMuf|WCew!}07MIEpA@E0YiLB|0`v8fa%sxI>X~J5%imGCICtbn(-3V7!)K5*QV$1Q_JQa;i|74ziJ=K29tt*_4v1SUD?^wi100jZ8HLwugzvdbV>L7MQ8SgXxC;!PPpqnz&kEFY3R9ArFZx#fD2%wfwP0(a>%7f%)aiTvqv=w`M727PdZ@u?c!dE~kkCb30T<Ug)P!O>kt8g1K;L(PWbW%O}cTL4Z<3ziH^{xg%ZubTdLpF^P$QT;xsq-rvBb-tz8S2n@0X<~al)`gD7fOk@5svmM#vU0A-u@j&Y(ttw_em}n_|2q1rC?YCY}uW*)6(ubdSR1EmGS+)P7*~bH2Hc}%xGVrdtM9nmCVz0AmPi$%g+-0RWzjMZ@?oRr1|&Ch9mG$*6W>8t<phe{V7-8gFpZl;Qx+@M@~|XLM-_SD~a{E2<48f6JSVy(pB1936>2Y5!E}q7A$7}2mi6ie2JT}s%C2Plh9ax$*9L1MO6iul1Gvr?8xC5&HrqKop`pq+w1V*BTQxhn;zn%!QaIUhB&owXhaT{zBvnMLT4Cmx#z=rf{%Og9yFb-5EXb*STisLZ9p`t^`fr41M*DRTKy_4lavNT1?2AVyKX*+@X*O{$kGSE!HcXS$>q(e{x#I_TkIm^7GiKk@GLT6U{xp=kJbG#1wU`XkbE%=GbbubU6Ctic>B`r%7m5Q>6CXJ=Y4JI*4~-~v4f!S9wroK*<yyt3hAAKh?1g3)P>-4<@Si19M9%MUV;geVNU#34DWJHN?jzf(h@`o&NZXc=$-&Bn&?7_`gSqkV<;`dwX;qIhk2$^9j8TjL<G^xH4?9}2oyTJFD?yKEW0vIDikFPqJ6kgdVYJ3`CmQG$K{<2R9RI)%P7kZ4?>Mu^|o&abe$gS;%VQq@E8mN-x#Y~06NC&Cp;x<`lzY$#rT<bfN0MCRgyb_;c<`VIznewZ?qb?)hWQFH6I;6PHe>MtEyt~S~OuDxRW5>^4#y})f`72tkT&4ZT)5@{fg@PCN4a*YvUm}Ck9R6kf>f%bd0pqLkG5wQ~%OSNLdZpY?OfMe3O(F+Zu)lCP;{>|CVnhfKk7XbUwQb*yg$?+RrjsIkiWLH*xu#^|$Vj;S=_TU2(t}T-2~j_&DQRe__bT)hAs$O9>b<#c_vA_=QZMf)5vh$(gQY%=z6zSIf}Mgwt1<Jz%2{^+^ziVk8Ek(c2CwEh06`1)mF=WdvshP^Cjc%>x21681_TLZ~S@|7=Aj^`4LigF3?-6YFvk7ekBCpr498E?CTTt#r0L5pnCvnMu|J=od(Ice*5`2Y}MYqR@807I;P>2qz;b1uDTgFy#D3k+m@ICikS>(<!W*;~N)j^EA$9vFUi@aXYg@g$Q`v&=L4rdyHezgR4Vq@ad1?t6c3&Yj$C#QhJllQ~NFClG>)3z<*+wVE)-WZF+$x2A*%zj(j8J+k)^S7K>)!i|aFnrA#cHxGBko<-{#-N>?x7V~S4T!><_NV+<76Tr4K(e&D;Dq7nZNgmojd@7+1(WVbiqLxMKo^H!>ak#QKexCGpEsFkD!q|YIrH4MSs@ZO92|MLJ`Gf<+X=z}W=3N<AjlD85{9fi4jU`WJ>fOTOwgR^^19U&i)hTAGJ?Yn*9NSvCBskiWz$6B*@mk&mRMIV}}xbuk*M3k9q*OTdRJ7%Vl&6SpCBi&1V|3;DNH9e;Z{jaOhYfs@P?L+S^Bk|S#2|{+uGFGLI$!Faj$9lSvXTN71K~7Xx?)s3~%FhFc?x(d>7+*WJQ*A$`07Rh->wyubbgfmIEr3sUvAziF_deNB%Vz{B!kH*dFK<iV1Yhq4f-n?mQeQ?pV83Y;%7~Ne4?8l9wnEt@<2(+rz+v+U_8D9)2-lwgo-iV5VT}#KKUj2Y5>3OwKhpePwz-Bg9Owxdcz?U|_8AC;9J_~0>-vAr+`FBDXZ=nZwO2!1O6-q~6Y(Xi4*bA9SB<4wZ22hpxjmCYWuQ-i4&Pge4q3`56ZLE;1POtGuo>UiSrSZ(ojCLFZhAqM`jIK6iab*+MTr{=?H@ry!atvu#lELhrSTE3*X)C5Cq-5!1a&T}`!h*q@JLX17FuY50?lme3FP727-cd6l7feESyoHX7|hIh+9GLHQhzffs6EMn+6p_LJx>HKjDDqWJvruZ#WSxZmznv>%V&b}ue&KArGF{F^tj%E6>iD^XJL*#`ZU*p_@vFQT}FO8<&Cn{YN-<5GakvXq9h?9hE<Sfj1%OSR$FA+knC&v>v0?*=G}kL*`7lwUSLBS7mGk#&yDSLqhLOa!~kWe;n+Q9Kp5IOw9Xp~8rWr$e3nYURub1b)6589oocn?l5UX1?4)-?$1zsOK_+wdgDFM(?EoVxR}tNSv*~b^YeRp)Crmfr11NSLV7(%6wpva{KEkN6hi$uVZX-7Z3Ubs#ae3|-qr_z{lI54v(}{m<5P!fbF*Zn=f7ne1T_#FsuzSf-ebPG(u5o0F#0ZTyDIG%YHUH{4GDnl!N8`bhbL0{|+^fV5K7tX5{YRjl`90L}P43aMTvCqAP_3Q0(n4&G1ux_jDylFE9eVnq+3<jCG;p+CA(4!WLVEQl0<gp_b_j&e#mv8S^SGI3!lfI^ZV-2ZNVUosF*(68{Hg@ktOg6&D47kqG%9`y7qn=}%)a{b1yh$C2(in5GhA6pkMe5HuVM63G>khb+Fg6|_%WwB-tuGUmX;-W+ktTiahrHBqHnoP{z8e8SIcdH`wXI?Cap2p3TrdSY&1Z?NlxlE^Sj;mkD$S|<fEst&VM1qkA)=Dw{_}uxw%oPkRq;x-SSRW<g!R+efB<(Noz6}#@=F?et`9weU(ib2t*h`+`2y<oFl1k$lzC?;A2f!fVW^gpLGh~2gw4bLYo#QJA?8E*8|O)pW_KLGoY-V9nZu^vQ=0LXq@WGDTv6$VR6(pnT59ch&pN4^Ro&)6(9-4g;JBbhd#2k4~t^hvv=FU-X7XMM)rAauGBZW+9C4*H2xEtB`hsXFEpa=EfzDm6K1t3)>bfmiE?LWHYs!}5Pc#B;;V!BWZHNj8+{6~QZTv4C(TGQ6r9lWoP&K2clpc}cJ)RIF5^)otY5(ggJo%I30@?&eGh@a3fqnR&C<Y`>W~+7$d8deMr!8uu*F7~B{@BX{Fd-AfjX+`!MiBb5x-#t%&=Pnk(C2V`lv@d_Zw``sjpp`HzcZ^yduv|2(o-eLw5|au@5)%oeWwbwJyRKFWl-MQ=BMS_Za&DPxVtgdv^_e+j`bl<QPUgbFDKjkP7sf|Hx_AlaoOARMj7_Z^2DoQ>J-Y43h)k4d0n7-tgIr0?7fjW~3qE-?q1T?VUN*uL%&K?jo#qr+wun5fEr_dpdb~$SMng75#gRctW{gW~O4e91|RAL`j@Zgj!FWdfnfq&UKYm!UltT^PU`hD7n@7W%*XMuAXr`Dz@N@zXCeY8`%-a#+Qi~Dsu=o^J&uupd4?^V!Vl}&5WQD&2?>3nW^17xmf^DRt&n6xw*_$-|?VGBy-dkr#Kn{QQ*s#_nzQff3+k<1<Zph;RtMt93&YS0UXq|`-;Y3wwjZyE3{3VE-9;+;Txc2-}0(CUrV{Qio-U(L|=!?-cqY4-DS4uSX0d9I(KeTmzW$+bZAGkVI5r>syw~R5DQC`NED#h>s=+6u$*VZnO;*R|0cxrmHV!Wss)1+vq4CTqkjTOjFtR#gmP53xb*2v2P~v8SO!of?R=620c3Hu5JKCP_JhNWJhnAv;s+ZR*P%n_o0TrEx&Q9eMG%2ei>lK59%9Sz>Y7b2WX-mv7Az<yqpMu5%PoO10@Z92KsRBEQ3OE`M{5n8LJC4;1j@!INb_w%X<w_i+k{0t_>;H*3i9rI?S8OlI}U|Un*;E?+M(6-9Kldzmi-ZSWWfC<-e-;n<U|DO-SVQ!?U-A>oi(_Zj|u=Zt@JA+<C$OC;_@f?%cDQ%tzF7ehv%fd*1pjl7wr@?WYH3XnxAa^!jeG`zRHS}0dG%B00@hyC-OVdTt2Nv*GMy*!baDJnL|-9<izSJUnN^q_(j+0fe^~#qU-6J(;-PMx~{IK`vP&ZUf-MfW0DejfT!rJx^Y6vL&n*H^gaC@g@`Yc0+|e|xED4{u`xl^m=mLEtsR;ix63jZNzf-daypPUs9D{AntpucTK4k5Xdc&D6Qr8(5<VM|SRI+A(p8M8o6&8<GnW60#eEjQ?IT0J2=d0XG*HKGUkR%*632}}YrXwTWh+}-+=0Qd$~Mgo49xvTlmMKcFw2#V=k0&>;EO{OtLz1U*`|qcb3`0WwuxL|inmA}TO~um5>8{j7}uNQqNK9l8qwh8?wxK+SB3#n$~nz4Zz*#m-ojrGl^AWC<>-3I$rk$-TZau)iw~Q?Lq{_Al$EWe{qy+=yyTKtL9i{gHIANN*`0vH_Ke04Eq62Nj0KPh94(j4*dM4$wi_2OrusI?8?k<uRSVV{ig*L2lP5~Cm+>|z=`<|rk_s22(EErUp!*>Wf~nzSD(;?=pUy2e4G7SRggBElA$Zw@)TgInsrzr<_GyCDH%tAG40mtV<_NN;iy`TtY}qPm+7ZgoV|CzgNjruk$!2IJJSd)B+k+(|^AjpaXapT;7)V!%^6o|7EE>d^aIYUEp`Opb{Z)^B21k5Gd<do$GfRULpiMOFkdUL`5wn>~E2CThVd(F-1=KO+F-Gr<jF*jL$>B0`M;G;PFs#SxFo~)}{BVT&5MQ&QYDv(u5ph?CY+B)!y;TQfn6)x;VESDUE9R10X!Rborg(Aqb+CFQ*c#3XICN@b6^jz&_#i*Lqcj7l9!>M^2F+FgR-ETAocenaEh%U?a3TE~aOZyM3KXL30paIT1<dID>Xeq_7Et~2f-zx$t&+Te&CUFOq@n2o7hHB2XsZ!jHtcz6_<&Q>khOfVJgzd#%(r00BTj}_h2<mI8#0OpH8vKj0y_*eTM|Hc__&UVxo_DtOitK?6ypeJf>pOd*gelR=?$e>f6AO-B?xM`rozG}zQPh=4)=EY@XyWFU{fT|{wGn@B*ImrT5?%F3ssIH!0ZlA<abTcB)=K3AM$4VqXh}C!U;S0#o+*F5#zZ@Qz`Zo2OWxe4uOJ;OaUSuPBwFek8b&PDSx#6pZR9z-ze=4hz)aAkoivdy9Io@XZ%y{R+|0E*P})H^&1Iw$#iUU%Y~ZU{qn(vBLno8mhbyx5(zKSYw4${Ra~(YI0C+kC=Z(-ILoMfu)~=7=^{U9_pEuvzZ5M71#x97n>e+K{TXr%mP{1yWcqa8udCiY9NEkrX%jcH`7X2Og*p@TGvNeZkz&bQN;T{uKbHBUaCV;eM`!x50F6ZE)L|h#TY-5`dz^BMH`C1Ky4O`OBv{Wa@>3&K@WPQJ3QPuG-tqQr$H3=Nriy$m2CkQObgPRWVyq>tK7yC+&n~SYjm1+k`4V(hEZ$r2_c>b>x01HXuS|^-GZ?JP_{doRi%g-@_;ifV`v%4c7W9UlMO9-aT53)Ax7w%y5TPY4_!J*Sz0N0UPMSv4<+GWBV%lUOiqyQto-ORRafzcF%~k+F<K{#yT0?sz<K>cC(O{Tq#JHO!vN7d8T)HyRUt-}cfKdoWS{Sj&q!?Fkv%;_lQ>S#uC_OfCYs%BLMrd*-CJ&<?8~jzo04D`(FttrDQP}~+i!Ig8M(^z~DN4SG(gs;Su8fAWDl{w!dBz*+O`QI0(i-?-mNW|SsQ-{P)O!9_1lPfvGKq@e@-czi4#6J$@_jJ2k5qZH<_+__^$e?I@m+P9ue;3BH1hAhTW7{fLbi!!1CREbuEJxsOYktCd2>_G>L&`I#D8H3Ydvr}cn?=(5GtUfZo5#^blrm=!+UT%ZH%3Ueo5wtp#dN~>VyQn3E1PD=_2IHUt+Rp$r_uu(oe!<lb$bB^MuLT#3KvxCvOuUJrN$>B<|x6&h%PE3C+5YT<1ymW#wtw*E;D>G5<;!bJMjzHm2X>QjZ6q@7W!vJiJK-*8!;<J_#*_mJv8p6FHD~Xm#vzkQ^@O#o#eTkuNF{4)-)&2O4+ur7AW|N^~k*XaFgDH+IxJ%%zh()*av9xE*D-B0qTqDMru6I@t;ItaO0-2%q~jizPC3o+1`&)=^C_41dv^fkiP7KrQYF?i2|sb+HK_Zi)#4ZK>{3X^a4f;7^u-8%%9buoN7|uN-F-KtgQoIfW8jLea2pF-xKne#8DF+G>dIT?)1t(DhY1*f&1GmRRXlJvazOf~m*0MwX(G1@4uU({x6Sl@8470f|O?!~|o=H|Ir6%~W4NmKRgsf?k&uM*2RZ<#VbL;VblcMbjVRyLtozScX95Gz2%M?$9o@lKQvKzYl+#z!5So+=I8OE1hT`n&je4M2*H5d1_Mx-m&SeImO!p^j6L{4AkD}TigQ~7&a!%pGtK0W-QQ>MaX#NZp}b=R((@7p?+b!rH&<+d4Ee`jtt)vAWj=*KcJ*4E=9&{*g0)rNU_rX9D5Epy&HFP##+IvI)kbZspb@8Fj#2NN*l94w+>`%2J4=^2S1LPF+YR3Awu((5)mR1qTf=#Ve7}#XB*Bz<iftcS#@+LsJw;YG&MXlfKo(0QL+9=8r}O&^S2WyoU2|=w=SkVen%-fDPTv1q-W=r8O}0G_A5uP1@}Qz-{?;Vz#sM%UmzF~)X~+Stn{+?g$MY?^IVf|09f!5C>=CkWT%<USS;&>^(CNc>Cr|~SJK~z1*Zwv#LSrzy`(?x$opikgM;Mx#Q#%nja1bIUb&l4!*j3zxXE4GI%<{a*{^X~V*PBb$drwpb65Xkadt>ieLOJa#oNpZi5wSy`@A4U<m@}!l_T^!PUHsM^^3sgclZV7wcQVR@&$6kAZ|$BCN*b%Yei?GkEmfPvo{P0r)f7zE$xeCQ#F`_P`BZIf~N0U=!4eO#m{gO0A!6~!BFVp4wF6+&ilUayN};T1QiQ7qhU0;_5d!wJqG(R3{(a)jrt$4)WAbFD*@@TgFyO$J+-L*EPs$CV*`6tRMwCLhNZ1xZYP#bl+(@?0J-Bad1Ip>`0%R1F_(6g*?D=opUfcoe~`0{X(OJ_U&Mb`v#{beX5`miLL-nYEsxM0i$3{3JlO{#IMDg;<fl5lJr&~UIlFL+ZwU1j)z#L^*KMDtVypy`*c+H<t&r>oHIS?-)xC1VdC%KOrS`zy#!^5*UCxe5Z&U}=;xLoQg>EB_&9=e_4Yo(kUkIj#hFJj!^~y{~uA;@Eh#Q8tEjX?tfRgb76zZ=M`zmREVvCDLbg@?$Lr;p(gBScU1?mJEheWk`nv$y)19G}WCYp0X>0jDUWHzTmA?D*n7K6VYA!D>Gg1ibZscSNGfzvOHB6`3Wq+87K7clMTh^)|fgRqm{`LzD1Q7g?b_>HR^MG+{xQFMh2$Sy&n>qpciHpd-#2{=NyTp<Ji&LtDB<U>MFD)r*5;P5-1yaj|}C^j*OPX($p3Is+GR}G#0gUi_H?9cQ;sV(r>gmlb1iRFGB3kG0z)E2l%3mow&QY!$js(^uDcKl!^Wdz;?i9To!#G@N%o1Yz%z)_8bw3d?A68LWfAV~_O;R65=b@__^hjp71Ii$w+MQC}WXnsPJy#mQ{VfnZ+#{AvDSe1DYUD~X}y>M0t)(=HA+jOvI6=y%e7Yp#k?RVzM_$_W{wC@Y<)e-{2kwov_z2n$#F5yhXEnp+R7iO=2TCoVG&PJ)fN?Y<Grf*F%(jhf}CRbY!N9%%{M^(YXLPvR-FBea&ZFTMSf4+Gr2}4TKuip)o>X<z*!`@~m^mLB5BM`J5iwmLR1RaJ>V<-vx6mB_5Io79qm_N6b=;tcV8z95y_Q(O`LyVS9`RaO+d84=(oFia~FXr#@YGXCrxirhrgo|t0Bk}_R?SNRvTji|R0Mi9W3LvroZ5$zx=5ojvJ^T#1T5OKfIzA&?_~j`r5YQ0m(tZ7{3K~MV{Uc)Fp;c`u3Gpq{teO3#K*${dM(KcVIk}5Y@EVM;#G#4m22JJh*$qIl$RP9U5HX9)(@oXxg@NR%OM4n84Q{w#v$~yDQdr)^^e8&zgq`=(c~7uCNA3z5TUaOXY=##HlUuarQ|N^q;sqA1e4Ol|6j&I8Gzo9_9l657NfBvQ5=B`*b#~x7`QxJ=k({B9cdwdD=eyBrPFPMGwzug%<w3c~rsSObzlTPD$$SQu-M)`09NnrmSzVrL<Zx5gq?Z>#+*GutY>6*|y1dR6(uOVv{CkkC`qC&5b`WZ@<WGy{IJ&~U3&yDJL6>{Z<MB!`mx;JI$a0xW671}t;A_+KfeLixWjR8(Elq_FhlA6f*#zz(=*Wj>GkYV#$@#G#J_B5@fk}WS=ru&GCtWoR_rLy-S-*SDgPXio0oN_2KJK4w&;n6xqfP=>&B5shHu#P!TDmuuZ$om>qqti^lHO(^B)tl^daioa>=Y4n4GAu*&OFd(emVd_=(kQN0}Q6w@$Q667-8my44Bjh3G`zEl7(ezD8mk2?dc0{mL>R~V{g+k;|nmw0YFK&Vio*->PH+I9^8%4zoltKzo7g52>lOLh~Ppk!0p{Yk^#vW$)h;fb-==rw7ABpp#&*gT@Do-G~x9rO|S`ORy>W#!FihSCO=`}&eq~~DF{$K<3RIE&Zts0RJ<6#zEt}FdD==(D&~p)tCsw8V1idr;!FQyW8>9Nn9_d`nJ>$pnDd6hGVr%8W@}p{?_U4rAR;*E1`vV~!%tw#T!fVXraGl7U~f7w48t%0z2hPpkWq2sc_6KC{HtMuRVEf>k}0K>QWCjygCOc?C0GKF0G$A!0KAchK@Am+Dj1VY%c@$Msf9P!vp<U_%mfXU_gJL=9y)+TUL=><a_d@V>FL_@_mbV)ZfkY<o^CP~;arH5p=9n@|D>$lE}b(b-BG!rr?Y4=IB<6Klx#1td-HWR&Ft3q&_C|!>z3Z^x^rFKXKf^q6rIeu&FAO6DDdMF4^jd1?!7)ug6?n8Nj^{~tv<2CRdJ9rd7xx>HkQqxh3FN2NKD?n`i_)qaYuwn&C_X5DH2uTM70``AXz{(2y73OrjayK(=7i<TVKj!>Qlj+SaFw0OkgN*tOZ<WFL5wy_id}}Kr`5T72{>=kD@9|4+B}d7@hRJ8|U*dBnW^2B`aEwX_ySV<d=473{ISTa;G{UY;(P69@j{-WTyD>UH_Kt!VthH1JH&>g>B*|>1nx@TrV2%xJCfjD7jgW3qcCeeyjoBXSzp0kPg*AAR%-EUe4-rEr{aiW=+<HqHx1m5}b;oijp=Is)gc26$d3a8F^qr9gC_ZvrE0UGNOJbrk0oagkmWXjkIaQX$20gm6;0S!Ag=UsuyoY-(P4ZiTEv<lNhl5qj;om@lf;xbl*Zz1i4O@|6|^fxXBH(w86OlOTRW_HGaiBXLjMg7ut5>CuoeRt^I<sTzRpK+*02ECvMEt#>uW5V@{D%8Q*rnBWQwk8P`U4Aq%5nSM}}3&2)iGR9rFz8RzYCxp1!60U<}7_MMdlrl*51U@I9Ns43L+HM?x=*!P=ie?LRcldASllYg}IF}<muwYp0lzL=f9fW5Ll0~mdImkm<EsJO-f83F-@k*u?7qc}-x!(b336cP}n5|Km=QzWOrKI?YVG&Yz^|2!HmHcg3b;)fN&hcia>vi0K9cdB9@g+-3nI_{WCe1%*xjc;o@t!NaEOt1G4tyVTHBUiDIHFt^==<z}gIF-)v_lCk2W?<9oNu>p%Oi`%Wa#-i!5uU-z7sZuG9(iKOE3t5T`AqovYqn?2;WThGLZlt`;ZbaLF`fR)Ga{5!aR{2R(g>3HdH$s`P&5=+-JN<5_%X|BnvKM8{?Y}eReTDB`O8HE_qlazbrY>5Gp2y_@q_3kp|$fw@WXHoJe{Z)&CdkNyYWIGn9Qd;(As?I{|NT@VHhbQ`axJZ*CyE5(IDnmzRJ70(eSjeJn=ez+XJY<^=KoYhMUUx;^*8CBjj+Fx#27W2J0(jIOb&%3RNfev3y!@TZ8CZVK(Se-FLWay9K@aq9raC$rv`JD%7sdQ-*A7;8;uv7Mh@KK+sw3v-bTLcVk?j;^-^xIh-OOljdA!gXMTNDuUa&W{@{yO)CrM64dCXQ)IB=n|4VJGt+Cc1GeLl_Z;&+gqUa8Ns8K+yCPJ}6U(4AcbL_C>v1C!c0cg^3mrvrHb4)cO9O~P^KzKn{#X<_%5l~9IREme0b+FdnP<y2u%{B~k&HPeG(2u^5yqPcQMWJeDJtw3i$I+AxUTj62Nwa*H)hJeM4k7-tv%dl+s5zR6kUuW8KJfzEP$=!_pl_!AFRx)%F11a>kd>|MYLb}v>80A{Y*;p#+PZNoKyPs6^5E*jbZ#kNx`S4-YLD5mpc}#LAO;*RCM$5s!miO3(?v-J1rv=q4<PDQ`(tWMY>_JtA0rebA4=7Of;w7{+FJci{`JKfA0<^n+}h^)$+?@a-+3@^9Bzn@B{fV@hp~1@|mW8h+ru)s-F`)WYk}9@`%clEh|aheD%pmpYkU&(O9G3`$Uo!1$?1tS{wx&**IO|S^qTgnlY{2Wb0REnW-VF(h2q%WC1n5{h1dYK^LnS@%Wr#YuMq$-)=KlVL|Zf14k8R87W@{%laso#<$YNJM~x-%|ix7ZT%O<pu;4_VCRo%aDMu(pjxZL+~9hiD-P~-bVLu~CL*)`=Txenluga@cRH*@ovTKLZ@jr2aX<AVJz*wCwvfAv64>Z{r6^nF&hXCp%2>yX9c<bwHO`SR?9-?+JMBhq<i1g=tGkq}!a_eVgsXF54o}{x{=~P53Isl+aTMG5*$)}RhoAPs^q&pz=<T6^aaYY0th;&D#QJE~!~i0-t&s}p`m1m-6R#way-=Hnp03Lbsr}X8SGcfotLy#i$&zDB>DVYGeU;<<_kL8`-2R6KzOMTR+B$9{Xf5BXO^v8ns4MV%r|O`y<$7fN!4zDEU_2Z+VNbpZN(_~)7=?FkZC1;LY&*Zp_RcwCccy^qcV&2&n3od@3RSm8IH)9ZD0+^TVsz-dv%#;U*au~8hM@ewg6isu*e(tW33ah-8(1+jc89=?@D2uIAR{&^YBaWgL{uNUi}A5;->5zM94#V^Or#e@k~Aiwz9i#<_4KR{Itqo{?zyc~x&}iy8WnVPIWndt`aXyo3~Q3hePri<Ut%Q|nHN3e-O0A((Ru2cvF=s})FrU=36U>~79o|S$GR1D7C;ItDdC)@{yQQ<_Pc3bdPXy+&01z_ZfAe1!`GRp_plL1PD3e{U7wz`AoY^JKb4gqO-mz4%O+KR8t8>>KXo%aXxb3nR_zv`nghG&kI-79#ZXL!D8@?b=ru-aH^$GLrsYnMM=kJrCNFYXFvz3G=}gh41xaC|mQ@GKTofTvV?$<0M}m9cR~LlTD(`sqX2cuu#Fn|&DI>_VEB{8?88r{YC3#8skekxU?IHNTNWy^g3YO@ba86(~Obgy0ofRJXUa5zWY3Tz6qXE-+0y+jQ*Ni9hB5Ab>XKprXX_GaWCEZek3&sk)-UYBe5b{&mY?8g+PdK^|yTZfBR&1af0lzP|PErd}$Fkq(9-k><OCl-HMsm(LusOrOgQb+mMeQgAxw;=P4qfy>a*vV9E{&rOMt0ADWO@?VA)k2bg>HRo;rQ7h?{CO8>zj4f<)#9+!oasYa5h6vl`qeAGlJyfJ3oa9E^@ma`yH@IzlxBc1B*h??Dl6FQQRw*DT7ST=pra3xxUp3s)a_`vV=}o=t`IdvxH}PfS$4)d<-t+S3*hfn@gnRq{%^2B{~QfP#cUGLIaVO5CM-XN;u^Xa$HL-+auQ~rI1RjlP#F*K(U4H+FDLpel8o<#tJpzGyR(@V&Gxp^H%S&UI!0tG-d;A4V#Fyp&df$uzp=8zN?g5t#hwL9QcOG9Zn6(`hZ0g@cBZ%CfVuSMpwIMMPcP{f_44%^_?Sv2lT}-FCpx^ettmr4gXy+yE8pqRL!j@>_Q^5xQM>6@Bgn(2-kBPD*U0E`X75y?0~?C*s&@FH6S{Kh>#fK9cp<zCmd1w0P<snZms?WE34A=c<31+Z#lZD+3zKQOkf=FUXX%-bdTD!%{JVJ4!e+ERD~8oaFlFRz!u4)%cmZ$Kh66Ba&}B`feZ$l%+(RiY>SB%H~fmltGJ&t>#ga;Ny;UX+7QvEZ@kEVpH*`f?kormhyMs@TvMk#tC#zfqhWzAN{GrPVrD5^fA#I`-V}t<w@FFG>1NO}Cr`JNY3>|=3Dl5D3)JK5n9e~8geNIj6gIc*CM=H8d0$c>(gmGJB>lEv{ZSEA7WKz;>;;A;WT!TlD?`xPToI^1a0HrUDe9R3s3Ph@N&~05GDQFGOJ&CbUWwX@;EjOG){3MLqq+_+c<M%J=|%B1vQZDXG<u3CW#O$M5%-M;3tlQ0#%8|3R1bWc#`8!}RT>e<re-2_lU#S)C!;1URHa?fpxS6jcmwFvLMvZM-mWiM9`v0L#E)rIO&m5DPmNo6IzR1ay#<PeWa^@pWQYU^P+aZzJEq8LE2u&y7|;-4dKnDjvVL;&6iYm5gEVfV>>!;M6bef`j4qNEy_GH-NwJMw3_xsP8ukPqN?FSsd#GdC?yo->x(+1KF4_j<vN^kqNQMim?X$TN`f-HIX6;J12!+mNid+^uQq|M7tpov+K(P`?dF=1)28@{<Rn23Pk8V>y#nNY4&`S!U9-objR`X7C!UdvCMctkXx5)ZRSa75A`jB1@Q|po>$I9+k#=kj7vmz26mc`6MO#q77<W45I(gny6*GmoP4HNWIY2rR5fBrhllEg;f*~bea8S3m~q=C3E+;K*MfsVM6kuyZ8AOiZZx<Uwx<Fir}=B1}K%pe34Z`eR`P|F^~*hBRG6KTi$|1EUr3{gJupjbIjTs0*ndFVhvao3?3-~L0euWM|L0?!^NuNt3KNZ7`OT!WY_i)db&kS?O`Pm&JJ{=<K3)m7hXdTZuI@dKJ47<Sji``)SCl(%piw00OxbU0f930iI~xEEVd0#VU<RuFbd7<Tb?4u*Xm6?#(Sf@Zhn9MAH%6WI40B~bb-BiZCYaf|r54e$Vq&Fa+3*|>q??By0NT~KD82&bXpCrL=#<UJ5ioJ2$KCXG?Ojgf;6L88W6xxB&~brKMDZmW*olcUNQV*@n>R2qbQ@~s;on!&hM+21WmkL1ys&q)^Klv2)5SnLC`cERTMbct`>P)bqn4^a#c{%eXL$O81qV)09Fg7~Tcb5DM7U4s$>zz!&t_-3^TX6Ci#p)hR(O%BU%Axyg36>`bCW^ZVEeGa>2cu;{ZgB345)9-K$XseIg-x`6w@=JVbD=7VvAjf&T#lNtm@Zi<I{90r*1fI5_ar2_?AmmTvB}c<#Qo3Or6;FY@8V5ycSu_z#@(AV`<QA#07}2AEs9m6T?0KB?2>JC$o!MQo3-4e{)0~?Y8y6lt;aKQw|5K+$o<K;%=A|62^jvkT#rP7j)J}ypz=`gg-95#Ifuoe&AJ7QRl`bI2SqQh!z?(odiIpviDM#=!p`pdVa-Fgd_b4A!P8kCT$j2sR4GFWFD98A04(I3B)Ad9E<GE|zAH&8Cvwj;fbK_99bK;G;9Ypmq0T!&-8Q86B=Hn8al|a0%OSLPyiLC}yJB>WIeN(q0;+hSU-Nk3LYp>5neK7cN;|=>!;lA&+k<I4?lOcZ7VDzo`t{b~AB8hX21rzC0TVvdtfSIP~&)c?U`chHDFwS;OP6yzH4Pnkc@Z8*mH-}<m!930ASNljMJ?Wxiuzj|J6L!bqL5%95{c%v#_?iWld`9Ng{!bgOfdVU&-jo>7hS81`mv5S-ENyV*`E@klXbR<<SxO)~9+CmD$#MW7v3{q{xpKAvU#j+YSC2OIkWm>A0nvSA()%}uKrC`qULHXlaoRu*jg8(zNtoP#A4Uo2E??M-c`DR&w*kxvF1Of!+|vQ5Xvfb746MpwlMs8ZT($*kEbNGnO^iPM*lUP1Xq%LaMxmNut$aiSp6#E{mD`b{HJy&+atPI4OJZ@sIu@PIw}TzPhO7ai(!dVXyhc#9&aodQg2}N1`b(E|2Gi=eXge7|clFI1gBGPi(BI46{S_B+*;NoXY>h#BtF!Q?Y=~Bm@h}bH_G*dsw7DwJE&n<hR~a^$pX%GvxMp#RgJigwHD;c(=N=g@lG;bm)_0MUUgn6un8cEwgRilv05jRL=t*18iP?chgjCW5CBur$CT}5I2rb}=%9|m@4?09|UhGmCJ*-ei4&z)m%%aVuyLO@f73;C#zHdYN3}cLP3du*nK5wl#1J7j)LaH+CbFZwXU~Xex9xo%2FfMsVs=T(W*PLm2OWZQ3Hc>7lTeP9S3>q(*?>suK;HGxbB0MXnf6gP5JEmPJz{@1M?i6euO5N|@?J&4mKm|N`C_*V##9H_Aw9Ip~^y(gvIlE`xxj{qc!ri;fYm@mZ_z#9iuz6l)ox=VtpBZwHebm0mLKX_b_MmMzsJT->5OUQp%TY3QECN1e+XPp+Du&-x2lfa9h#~dP-H?LFFRGp$=iAZUAlC0!dRU+|24U;i&6`8{TzquG{+?5rXO|srM_w_asJ+?)!dwH#F+CtjsO!$aNzHW1c(PUc)C2N+-u&c_<k3gtffAkt-zeC4kj&aUK0kAz-X?NyQ&g`3KPM&al+2R6A=Gzf_Rkaw|CWQ!Wa-{3l3kfr8|e#7imGAt@O$Ni+b|iwf6>gwp;#^%1)7S9byyJrZpoh2Uoj<vE*MjiHA+Jn_GULWElH&Cj-%-chW_x9$E-&PDRkNf!PQ_KX`xO0TUr6{kfxNO1KzYqEK$+aqCmV_p%Om7`CUp+up!>_p1iddmk}$f2p~XD5!{LfgT1oiw4M&JHw9A18?v|a%K~han9O`h{322a1fBwF@mwf7AdM&;08j#*3J(n+3?v9r-rzs_3g{>`MzX!e==If8ugyR9-rL;h7MWy9DWym)cjS9A2n0xgRcHcv0&fCx0xq>HmMde{OtVaM=^1u10o|_ufej5FCW+0tSK)leA`i;GTEmrml{1DJwHf|xEE(ncUlK8+SgyzXLF&t!O)`0FZafXl9!kgjs*-CBn%bG6uWr^#WAl1;GRaDsc&Nt5sK%Z<v^#bYC(D^(RijWSy=NWYHo85<*;BQwGa(!uI;iHzQ07>2WMocFYM+{o*+`Yi`hzt!pE4(5JN*NyiUz?0OmehQCwr<v_~!N**YuXJF;#&(1%S?IXFEE^{HAMc*}Gnj*O)mtJX1qmyDuJS0JoVvXn@msxCx8((KH{+$;uSKzX|%CU<AEeq*q6{$2ynkst055r25OsFxr#yk2hTB1j<F1q)&G?u(G8dtvo(-USLE$Y^V&#aj_b3-e%)!%sQDbUjNKqx-&Nn;ZU2UKDPYJkkP^}e^q!n78EKVH*I23I(eq58<P`{rxeD=MWw+|m5Yys9x4l?;zV#!aWFm*qk<QZXREJVn#581u4Ef^bgxktojf<UZA%9<A1{jojRT6&xV57e{N^<CIV5?{w2eRHb`UfOn5$PwH}~A|a>Qo(LO4+S%{fr(TQ1dRVsR`hLa9b+tBFM$Zyxwk>aoLPU`B>(Mh3s4I}G*hV02*U=-y?lyzC}SbZhu{b@E$YbGuHMa4%IZ=TeT4XL~EP#66R0Z72{IFtF+a4i9!bmT_P+%D!x|*-6|J4H#*ah~uP_ACO{W;&^d`zCJmLtpX&Q1%?GH#071)nl-UMLk_G72ISAw$J*-ps5S^{zE}U$kUHtzO(0gYL{K6)8obSG(Fvvng;j$FmFgiywCaN2^95*;p}JA^jReG^ssqO&W13#F?SRwueouX&C6F@Knm@VJlC4^0)yX7vR36ur&DIt<i9|D{=s_>P8CgA}4nvdJYzyymj9YHwhs)o=@${on#Lse@H<4rIBk5Du&SVTV!@J5?e;;zs>f+C}b;xO|`EW)vr{;y{z;escyR%pFjXuWwtT#is{Fc3Ky8N1-g`jgUYjdyqC`+o%`ZoBn@-gp6a(sQ>z2m?3n!lAjx#hZip4Xv~fPgYxvaXLp*yfD{X0nvM;!oPPhz`k&TR)r4X4NtKbr{eO=D@ty+ub~B*tC0c{K~r7P958ZsS$^RCn_%{Yu142(sBb0P{SKDZqu2d2W>aE^SE`A@6(=*I+hC2`OhsiU0u?R*+t))Zg(?E#(pUwLL?zkLN(K+Ye}e!g|(m)SfLLp90}_j2{vItfr*T133w!Ef_o-ys#CgtPFc$7U6Q!;u;(T>DgA*Y2_EfBQnF^I6JJtSH`0$F-N)%l3MsGi^O}tD!cBT*NOF;b+~vK;-u#2(<daQ>X?i59GfT%5Ql=dd2~iJptMW5SFMl4#aFJQFt~okfd^T&6CC6i~jN?QSCNL9x0>uR7(DjDHIOA|bHB?O_BNEy05Rt(_12rrTg<}B*1jp%sAnMbTY3fLzKIN3ih?U$h92cn3P{YxPFlj2RNyA{oMq^p3sa&|AltLH)5%JtOjhu=P5O*SkRIs9Rr;%4RV196zbg_8k;tvd71|3AlgGuaNr?z*sx%5(-nOlRNz1MH5bk1CEcgnb|yZX=8Apwk&L6`ob|JAtT*9j2P11-@xrOiF`s?Kmx^|5!=sp@ytoBd0tqq9*-W88)KHkRFN-So>=W;#@@zo^ciMeDM8UG^9%R*%_!=VP~t3vo6eK#>i_qp5bxCM^5furlS@3Hs!c51S7VW!w{w^6HRdW)05Raozmv&(toHsIYtQfUe9Vs7GbY+V#OGU&@>JNRnuTZP<eDGNldDS68>H+RiYxd^3G~xCzN**q(8pu37C3YNMGxP?yAAS<$R?`bLBdw9AeIa$xmjtV}yp#2Gp=tMY#9bbMemp8qlwV5lOI3I)O;qEtnn|0Pl%+sC27T-I)D6`0w~vzhH`6&Vn1oQ4wE)=AZ6e`fF7r9)}g7w62vfX5-oBiDYKTBm!xyVGiFb948T5HlzLsy-44<k0W*t=CC(f})ll$=x))X@7Yk_qe*Zm8`_wy3aqTIrJ}i=-1t))QbDw`2a~A^g0%IDJGI3Lxv2>g9b#INGedEP=P|D86hEbPZjueP(apN4Kx)fFj#@YMgr&zBm)$vp->z}iKtN2@^AoQF;OfqL^P&26cwRhpr{T84A=lgDxlAHt?sfZ`=&!7O-wu%Z6h*F5D27zPtK|N@$~1Zj2~Z5=K@5kXFh!HtAQrhgT}1}oDWDOf>3CEQf}j+jZWUJoxi@}R+a50KTdxijdG>Ol>f3<t8AhlTNYGXm95FM$>dqCt4;LacK*OuS&A;bYAQrQ&CFTS5@)Y<!dY8T$C!gN!J%<+9A!4CZMsyK*gc<JeILeeN#c*Y>P{a)K0(m;#Q*d@ZBn<57wO^4e|XwM!h?v|troX;-(fU6N#Zga6$TiGv$2r@1)m5684L<ok%;3&pe__b2+-<*!*NhSOfZ8AAWnpf1;IfCkP0rKzzLv3<AS<46Q#hz!GS|f97l0L3@|}m90}&a;kZB!5yd7Q7Y&*Y0TmM_K&`DqQ2+u22w*`mAsrBavPI=*dgwdXUnEJAh@bcTXk%>>Rh=Kn{Zk0H4BLa*V`H|es-En8pTFjkKMqo-oK4%g{`R`FWcx5{I^!l?(%!p~KI%BL8AfL+t3vd%(SF9vEJf`#ldDr*A-iTLx28@}YuoLt+p@{1aW(jRQ%yrQM%V-oqtt~1cQ4xwxWQo^87u&xz=loLXSyk)GUUVMgM-0wplsd^F5~Xj{2hk{_%{NHAU+B5dyhFOCs$8*wMF&r%E=akWHa_g;+Zpi&-z=}e}my!;>cOUTmg|w(HA$Z88S-6g9eERD_BOD6%x%|GD$A#mZV2|R$Hnv%y6e}a!DI>dG_0jeu7m3rs;1vJG0rfb&HvPL#{u$#!Hu#lJaR(kFP3g$2PTbt-fKwa2ky$CTbbBe5g6xlGGrq{`yEyf})Llik3l7OGh`YLZeMfpjo|Ig{9gwOEVK#EddCK%f!UxWCd&$FcWZ6EsI4pWp+|2ZWWKnxeLTkMA1x~r8Z9VG-PG>?Cj3G^>K1~K5o^$dv@2YJsZc_q(xz98bU(L!o9fUJjNZ^jCDB{nU+<-uxOT#=!u|c9eXQYP>Gc}=S^KfplbfJ=bURzm+sz9nKo{obLP71@%zo3TdKD!NaqE0?A=+j_gJnbgbN)UQ)Z>M#;9y682S>IOz*NOCv)S9tBotp)pqXKLZqD-tQ2;vbjA_%0uxaH6cCS$<ne$&AQJVY)A#{GH9mP0CJG=?fjkMwLT|;erbQp{|No$RufYohaYK0x7|!+$sv^)TsDu2N;_RAbN0pO`mqQvM?y!Reehg^s1*+v15UfTVB5Fombv%7SzY0QvkC>$XgNCx;37@%;Bv2BG@EEO2_xtrphdJl!{nMNiV2w_|uGe$+fu(XWXMN$-G0Ki6;IOKdfXfLb%H6ruote$pq7t8r-|&U9`xh)IO1rUVh7UC6sVQtpfUyxgoFWH8!5ZbeEku?cER~CWP2KyR<!mw-!75VkUUf=i`+_#Z5!V;71)>E!kawHg8+*Ndfh$omJcH0cEOOH}@dBgQ3fVjI0}Nb~RYX7$<OIc`_xRUY>?|d5i5P`ZE8bop^ToN|*N}FzFZ^#}*pGq3;4K0KhDk$kh8k3<d~h!NRb)Omf0C176=Gp0n{&0efVF{=y)*FGFl<!S$xwSh;r3T4#5a^!XSgl`&{M9xhVd-;agTElBfTMD^N1c-sXUVa)@S?IG48lNNwiTExrG-kv1@Gw>6F<eKr78<2R#zP{)xT?@aas+FJ!+r%eUvHzBqvR4RG2D0*80pGYG=tPEJ_>I9KsMb>eyn&usyku+C{Te6}AOTIKO_c1??h+XN1EjJD2W9I+H;bh#!|)@f6Wy*cxO37@EnCMN_Fqs=N}()NSBK=C20!;ma7%!X5uS-9VxJ<W<5!GwW_Ba_4}PZ?}s#eQ-BAXtu^OHeW4HOb8vfdQf2a|fIe#|vc$Isd$r`@_1&NU70iY<Sl1X@Vi9fGap{kI=b~IlJ8?Vo$TumMT<rxNVskKS=0Qd4mVL3Fn{M@&Fm+aaab@p3r6IRg?^WR??hFcCZNFty#fgw!dbrTpT2H=~O&~;`Za3YKydR8J6jUE=oK;h{BBvJyBR7cVK~h<WRj$4VySLH!?J`iZr-EXIk@TQuWNd6p+wDhR$r`x6C75exjVPT^AUf6?mjaesbUS%)6-Upa{u`*3GxuDsd*npWRIwRuHI1q+-y@vVzzFT(iJ_GC-~spZ!JUka<oCZKGKte3XC%sL7MeyUky%nASwX`bE{Evd~)q=*R?W%ytIOF5W1(>k;Rybk8dyjMP@Qql$~zVS#8%@G|dI(s)*(_@)WY;im$UQU=h*K;5y$91rsrJS%Lx&gof(5g6}o9^S9<06Zo?EB5hQxUSECr;OP>*P|U)#4Zd*JM?K(P6Uz7nXufR-JxGMugN=g`aFvGJZo@KvaT&YlVX69AA1(!D;FUUnwu{0u%qiZzim~G7yXfU0pJ<47R&=87t+~$YpEawzRq~}0KLLW${GP9Dm^XNC)^jRv!A+=f8RpFKiTfTEhJSqVi7{VEX~f_xBVDg)yL*yQ@7wea?v77mISPi{g3cxB|ZE5(?+F^oR;~P0x%MBP#V@A;zzJ=RI_C=HW_gaOes1K0w0e8y%uW<ofT(x?4a17sxSMJ?Yv&n|M0BLa4t7Ri%;>-jqWv;xgALbu3>#o?4(U><L3~L<UYCG0<R!X!hohXgV_bQI)z)Ebxmo}1LXMxJYI`4aRTWkri}Ey$NWw3MYT^w+x@Rc%q$$PM$jwlpvHxc7RoNyg4P;&u*XCA<^YCG7m=7q^d|_d?vlagIKgq=5S<Yg5H`5t2F9?~VW3qTM`X5t$sP1rwZ=ijSJ$V^0M$PZgI%ug+|OZc$pVblck1i}+N;Y=GhfRxX2z-5xh&=<kez*<@@^|%ZcOF(l=;bY>u+KAckzCc!$S-XU3Px`9%0(L9p$*a^ozs0&=2s<5+oFqJecjAT;t0^X*wYuRM<^1*cmrJB*|rPHziDrSqPzyY&1X|_TBG8xM#;kAF-0Q*Lfo<H5qf%MA=;4>@|mO9mqKtOy}x65oqkFjpK^9w|zTKAaYo|sEFePD&HvtRpz^GogMhC=ejNt3bhv@c`+&2xcaP`FViMA({=aHRWu@*3PL?HhN-{_d~Sfo;II7V6(LAaDDj^5Ropld2Qm_LlDP9ZM|T~U%><;4g%96Q*}W7GW8XI6vN!YDJv&!C<O2W?o4a+mm4+z^m1i(pv)xNA`zlb&y{d*GJ%(>wra}<HdEja;qVquaiq{-I2IH~3ML%psrrt%k66VLCy?B`>_LVxus87)Y9kh~i)m70(4_sYK{(}rJuM$0=k=4N1q9`ySdf=?g!?aI&Kqoylh9tGJ`3*XQ??3BGK7Cqf==iddPM=qQU|DJUE;TDnNpx4tatZF$Is+4>EEyC!Kl5j!*=GMjV=>n(|4!UB%As|Q679ESXUB4lAqd3w2lfgjkvHbWL%T|_XO!e@@EK)9t`YR2D9foQP}cp+DAZ)-0i82B!g2G?6BJBL_La<9x&3K0?sIVrj6@|I(dDtF#er$2CxJUy@h7$^VU^2!EJG`p?;YTy92^Ql%<8cQ2@X}>|6MG21WzLkf~DWHp1}ASl3GAuEr^svrxA4_<o!wQ2@fKH;kJlP+_c=;Uk7q`DX~3K=lc#X-jKLs2g+n?TW;}}aY+ug!x=G)iN*WZ$Re9?j|@W8gjaT9n+3hv9wJ5n%^su*>*Xz^YNf7faAnq!hM{#OE9WRd8ly=g*N<b63?d03eh8Y1xH5!?NxF$O*)*Oe&(c7M6guo44mhO=#flmam%#<Hp06<lRQKLG{uRC=w~Ge(J*YuK24(Ix?Yt^c%7#R>z}(o?<0=aPqq2fG+f!N&4D@<NXW^o^fUg`h)0fIv1`~$5r!|SWF`e@^r;7Z97(JW_WRrFjltTU{jucrkEYdJF$+$E5cBDX{;SzXJqlWGTwC%<hFd&~?jfF_tJdWF7Bn;j2@X@aRlu7J&Wfw<~;B=D%M9wcM)#hiNqpDQcez>}uxg;3JZcw`hm7$nfmzlL71|hzm!TcY#1#A|252JJk-jDsB*`TQKWlVH>kSLONlJY?0i<!{Dh>_}23l6yUr3?<}TECBk8B#c9BS%HrX9E4xh`7IE!E+YNm!=l6=?zYsqOy0{@e0<phVe3E*a6`qs@FPDG0T5)RN-HvA|S0apX5?-CBtXnt4F8~z}??MDkl341r(Y*=~d5Zu*Z=xah>ttgx|2IiYm!$%%lpcLctqRx)pGY$x}%fbH2K$Z?{W+4uefLGye7P-?{KlIaI+RMcqxm$u4h<Dp<KGV9)9lV3t29feq>gb48Mhxrme>MwzeQ=~kqOAliZPDaNv%o>>EKO~rt=!c8IA>Fdpa3!-~_Ki&=6%@8eP8k$A@C1Ec=K(2!p8r<O3!&1QXazF3d=>F&4K_~=)=>LoWr`|g}MBWh{mtcg&z=vH}Pf$@bo9{W5Z_4DlaVPrstJTU0`hMpOqv$m9<T`lo0l)-f1)QmKZxh_PM13l%FcH_uESlD@2dtJKxw=ih&{%E?c`V48DGjqFBMqzEfLa<$U;DqNG$F!R^8(ppe4cXKAOL9}DSpVp;yxhsZOv2yQVKNUr9TO<FFbt!^?9+9!Z?@;2&7(@TH|>8{sAxXTM#jq6kn}=dQ`X*Rnm%p00n_LOSk4?3owzqn3oCaBeCP$eWp^vNjTU7U9*=3FqmpZCrCpCnSz-WYB0v{Jec-aWD$lu62;UGyd!He;DST4mda}DYBJw9aoh(S(RKhaX-$^b4=XyMn7jHS<9ye}9hcnhfmuL--D6!5py5V2*%|l2FaUzfu&UkC8ISy@0*Lf4$2&EkqPZ^X*DQ+YEYNnFfXl}wI0KiH^q5sRT$Twmx(I$V&mcA|r?`X#ZGh@?5O*lP?KZWDT%^**3ejd`^442i@$SG*_ll|CzlB_KHGL5jS|1fvFjGHH3s_XAjtMsQIunN5Hv`qy!9Bq!oB^n;Ma&`1e*o$oAtBsB@_bc{RWqBl%UH5Pp^~=)r=9Pw<i?vJ8viL=7Y`#@^b2Uo`ma+S`^OPVH9!FC_P?W$Q<pv`ge-Lg(Nk`L%HKn|=eA>l73KUD=W;jRqfSsNxRe}5FVNd#PjRNME382MYv{Uva03gyz>SI{;^z>CDq8>48OO|?7q~D?PTRsTIpp+wr7s*TKTP0A<I4jIy!^n>Q{EE1!GkqJ2iXBTN;<h12R0$bjZ<*o7@dDIB_v*J`&(c`cs}+34NyN0AXtH!o#<AhKNG#oD<ntnt<Xvr(!l#ycZ$gX!=ho)F8!iKS`iw`;Uh{$Mh+8yp{Za7C-0KBH7Gu<Z>0B-1+E`@ZesH%dwZu)r?uK7{yc);Cw%i@^hNtX667^4X*WT<P=N%wL(9VRXObgbl4pj`=m~*?JZ*dT&)RoG#Y^o4*QA)E&lt{0>0>|W@i7La%J7WxojJx)>B8@PijZgmm)RBseFGod)nCQfF)r?M`Oc}WNXodyxb2^H<6*^lI=*zm@oe4wq)_gd?j)>>la+U+Py9kuO8kIN<@eJG{sWpg%bgFeNcc}5o)%I42I~lYzEAKsBVnZ_yiA`jKKS_&Ku7ddbsQ4Z@|T#f{K(KoUGotfi4j96*=cLY<P8zmf8E42BK*5qSn%OV)4@Qkf?J3Hnoz^r%>b6T{CC^g*Z9?b!z=2=@<KBxr{&>E=05E|{dcxMTmlZ>ph>5{;DBFB;&5FcUb19KBycw&5RdUW0N$_ymD}Fx@GFBVd}!Xzb2g$Jx~Xn6{Rt)^eXYRbx!ma>r_MS%rY!wdakd(QTqVH<_&Se9$RLE+2(s=9j2&s%CiX@h#mGV*N!bhEt|OO&L!jUA!c8Libw~)bLdQ3FbWPGxq3N)a2NjD#A7qWtA^My(BFFD!0146=PG^**(fA7PGkZPLzP3~fFl1o4j^Kry@)hEk+%s;-j&uX%p%EXPYkw7J8V#^wsR-W(=&Y8OBnQAh7;G9lZ!|A3wVl|~gC}q&Y{<iY1s~Y(x<-RFdguSb_ge4iJ(o}KSIybQkN3b$_cVAK2vC*ax7D$$L)1sI0>vS?K4%+9kl0ieXiQ)1lz7-Q>d&kkfYFFPsG53Y%mW1&$FzM$$hD*k%(6ON49w<6O&>sM69z*j6;9iF52bM>VEr7&7X7}x%<4_yaVWB}l;CBgF&;Vdp3jH~OC&;B8Wb(Y-jJ(_%;YVqDQ+ee_H2QNA62C>Bt#c&9zM`+#Ujc@TpXN((X7xJSS!&Ga3tQ)x04oATuvNuEy+{gqMOB=vgU*DM_2!<fb<z$a0WuD1$OIK&TIC5^N*ThznGNsr4k42xQ&QP=N5kg)#41jFVDBhL<i3Z_QvQY64bXKt@mT9d$4%bd5K@~PbSA0KNLH~v+1efqWEoRzdfG=J7tw2Z*R6&VexG?E9iQVt3Etr1I95%tSzhTP%1d%eX3}ozeeK9d0<aaA7B8m9WOcQcMq)Q`yQx0EIaz6Okn3341Kfi-t6pBBzcS=`pGKBP*8!hJW6QHdB11~mOzmab(5}T>i<T-G@Smi2Aq~KbxU`pEbiK<*_hn`JW}7wr=5T{B|945`Y_i~PZ7Z$kUIrCYaPH$IXM^{NlJ*D2i$su7yqpKnvpmT<}wsG!_kpCS~18Xyedsc(-WHMaYdOPuI>^t?P(LN0gfz&7onXK2zR7A7<n*}vE5C)BPI61c>1MOfH3;JHr^5wzx%Kg1JJ&#U_<?|Q{4vq39Y)lVM`?a0v*rmG48|1>+W0gN`fSLG^j#IDBx>Q<<+yQY!R4E)UpOUgs~>dy%BpF7376zjls^XSb?nFI-bB7q2UHxIrisA{fi^b>-$@jXXcU!G%;WHKa1z9jRwf3L5?ktHaZ{At@32)d!2_RHC)IYj-h$50@G#o6E|$dhCQ{#G#IO7Tr{<ES#6{DqQv?2O6&Nv#70vXI*|XwS_(j4={_TYhbFXbVP5xt8Z_;JU^7d!qdHv55{kYn8`j~U7OJU-<~_(S`}YwCStrA*7|;?jI}Kyf^VQ9svFs5=UkSCK^s-9*AI%}cm)igyQQ5m!TYCDiWUJJLD!6jVEVD-;;lukfH{$)HeeY;;FBcj}+lpH8nz|VI5q83;V`LYjaUbF4&5?Ac&=<gmT;T=D!YjUhc}PK2B5J_Ndj957J4jV=I6aVLOEe5CramAzP-VR&?&VtWNPZbBv;&e+{Bi%{N{T-VG@iHD(f=rmjG0SOeYSTOSY2cE#Q<+^XssAYDr1vdgtX^g%90CL1#ZH$w|YNhI}=$(kX53<LOg0~+jeYUn-I7)fnLtyu4vj3;!icF<JRM1RSpk(w@AWtv%lbPBpyyLA@#!bmLW`oGciK)fdTQ~#+*2zfXZH!SK*cfbwr;?kU*;9?X*JbU~mBgGI5ZW@hf83#Mo{wWHZoCM?GKVHwz@PRF0Y@%ufL1_c_A=IFFMy{x9T6u-6iJ<batm0(<8`BuhZWXP-(E5|NS=(y$0p&rT-+=3qM3Tw1kc1CB)VY$tmWRWd~>dW76y;co+FF21};A@e4vAE`}4+_Mzc!bA2kH#P+;XY!3?R!Nox_?_OO@~SL{yhNm(TEiz>^t6g>^2=Pi3(+cDDOw!JEzh<r-y73neyW2wPvASo@s!UZQ5pdtjt3h+5N{o#avIHZa~6EJd}zEn2kxb>-bz3_#rcn+=9#S+$RzGj`iG{jH(y4m1A%uk51)1O64W41I=X$)Fn6c6#cM?Xlkaw9P3EuT+i*%7ZsFZvXj;fiy;$7$s{`rNOXIop!ghKcbA@<%$p-=4f3J4?tWJyOgZjQzAX@hlHqVCpwq0J0db4rl6s4Zp3IoIbpp|f8ljK!;tWL%!$AzrMSYgm!&!hgS)Y@5v&Vb<J<Mc5!zW8>A^m`n%FiU_|^2;v*pu7u>a%vBCC`P+??Z&W*9!Z37775TDNx%?KfHcq}#UhCorj7LLx>%0n+KLkUs5EJpuvSi*bl9#~8Ao7+>fCK7nP1nZvslr7Gk%AMm3~8_=GWGcfBXv+I#Ky^D+Bfdo!Rj`3*Az#H$E{NbJAlvE5Ie_2x!%0!k9&51ai%qQf+uA*tz_vqw20s=!wIp_qgaUV802&89On((f<x0ia!CIq|fC95s00ZMoIuj;Tf7P<KnJ7sPn4H_=g6GWl9n@Pjl^4QK(~~Dmn6C^5NL9CrKjdij*=&z_3UM{IysvlKhG^ulY?G4D5G1i(-hK?$X{AF%!yo>EDahm@e&)7xo)S3oXf07LwvomRB4Sjp{i~9`)&ROVf2cBE;(&w-;ktl{kt5+^WI<=T$zRa2DclxmUgdQ4ou^-1_BpVh$lbVZ(wD3PW8rzu`_Kc^om0YOuJ{K*YT3w@uu2rK>N_=hp>TM)|G3`nr}8u7W$|Dq)uEdQ>=PaOROGdGO=Sm{vDH<rY+VEU21Fr&YO^RWWPPX5O^JTs3hU+Uj1HQpHpF{ZHv|RNl|UvEQ`z@XW4}f5#fOFfF5L@V`I}Kp}QZ^09Q^%2L>8>CW(Fn2s6mbP~u(9!J<mse$J2m`*H;@*xPeO;Bw4__|X**HrrS?$(+0A@~QzL&9h%Fw79tN@Y86RwAI+Xx}&jOyt05q~*itMVTV9kLKK{cT!HbKBXT)PKK47mvuichU=NI_TY}Ty+F`DQ}l&i>okVcnIJ0>wh)g#Kq+mgkfZV@fy(!zK32;9tlfX6Vp{$<7b#KBwx|u|-+xm2g0E$gN=i_nvz7mC43>tHTZd5LL&7r3_jR63b2_6r)dEM)0V2$Kh$^TBFbEybpI#}zlV?Nuv3}*7XG!)+dUmpL1>S5y*k(oegC6=kd#PcIq>)3@xs?9LcFFpsd0RmCA0Ol0j9zzVCj;bcU;JTNiou10Yn_U}D_09#mP%K;M;ry*>9fW4{ZL9R$aTq}07IXgrxCq)k>I}gP#-NWnvXG{Ip)l#_dyUas6XHjWe^8&L|-R8GqpSHkfu%moo+M(%vm(1tO<A}!u}25QckimmwQw7y{N24P&-KhOBZDaU>L`vqD0TBDv$~a7jEZla7@8`BpFn{!lgIJ57ZQ!3aAi=W~)C`H2mh>r+)ysRqOkYEM(^Kh3V*691;5<_>z-aE_zQecY15>w&h>E_Vj5JLTw5r+V#?MI2b>0FMKDCVWdG2S_JpK*KZ*Ni5I907ENP$5Xjr=+zoDmD*p(nL&$(`o)g3{OeSO2B%2xI2oo9L*5^Vy+d`vYLUWkBLCjFQ#6zM8raCcfmHo-ZD>(A~iODIO++I9yU8{;7(;GYfeJ8q&uHG~l%pTz}zR}_WO^hw+cYdIZ!^5!(-Ol0IoF+C8f&ZDHj?zrGL_0V{@RG{M*+9pix#>{M)01S~)7|MO7;#Mw^lwh*@@5h&?hidwMJg{gN){hd;1P>JWdBa-a*f0ZTa>Q}<ij;;o^h`&I+40yY-~f&xVCSb@ANyZwOtrPF`b7qx)YpY)K6Pu`zNY#=}1egw0LJ!ZimqUB#$mRFu#&C430P$59i1tks_@0$ou*P^27CsiVNt`XRY3Jp~{#7Kw*`hAD8p$Z)eRDVe`XrJtu^*TgzLD3Rxs0e&U3I2_pf$>E#3(58k~$Co>TyG%<E<?{ibCHyIIgE)4Du9TL_tp3PT&lz#XPW5SA<*s*aiN(?McQT@~2a{ljQf|s!a6N4EA1a?N5#1M!~U=3zQ>9D^KT>;}4o~9^~EFwv(8U_;KGF(nwV3D*Y-vW!v6@Zp(`Ok(S0tn2G(;*KNh?Ue}u5bmszi!_5$%bg5Jvqr{=Kx1<rs{O2q`$YCj}Qhd2m(R#=fBr6-yaqAA4Y%T*OKSYc?=CZz&}47>08}y)?wcb$MX9o!WrBPP-0-XKY7-c(1MOmE0Hgo5=q_dfOZ~#I+$Sfb0ijoPnDUs%?fCkqHa3XTYj`jV2AZQ)_%j%Pt$%D@idwPXbcia8IKbCnq?TN$lrYlKkF)7Ty0yOM|ypoV<gatFGKAn;$}fW!Zm37_^%mc8qji;<vZ*G^`>2YBhw8YzUBeyM&Oq<zp)_46>2_&JAfOf@POkf_d5>)>(Aw|rmwptVMw;mPx8nNh6;g)gMsnWD6G@pOVXnuL0J0nhZ={V+U!4O3nSo;`R$;!hB`o%BuEdZHh32>XIb`6O7@(y9BSXm^Gc;u9ExPHM#5b6xLXSHf`LhxQE)5ykPtK=h21fET(SSoP{`8e%A1hPJ9P37xIpd%ib<oxr6SL@f}@WyV5V5X;i2mua|YB?$yMa~zAyAWl1zc+%k2SuO4_Os<yIP!X!PI=Z@X0Q7PRO!V=6(p6(nwDUXUcJOhFymlH5O83GvK(IweJMSo8=OHASni<2X>sqt7&K4j|8I?qw{D7N43hNYKyhbA`hK{H-mNeRm`zJ?d1o6A&X>zAgz_eAnyw1t78>BA`A(Zh=;-sZbS(4Gv=Aa;OE{b>`EoU|DCjIq0o3pZejuVq>L<*MS_n;6D$F^1j%+xqQAtM!@C^&x<H$3Lngl<bA73E5^*xP8O47rSO=rq!1+jGN2}^>qt<F84GjOg5~Rk2@zBV<q5bzuR+Qir&zjPVcAIr<)YGi{~B7Z4v}NEfuKQh#0Y8lt(HO}on3~<+%(ODX0lLNF4#k-YCsZks>$CVu3F@J0+q_k4*{wOFzRZ-x<vo5j<%1<&LJ=SW(;22UaNEk?YewCs-kEq`=LlESm0C@BuUHozD)~M2wXvOw#cm1i@}+drHHHJ$dW<^PT_(MIVIF68wI3qP&XqnDrAOxnXUsMf|jM7!v>&i^NS#{T;%HkPd9U=ZBhZb`72X^^Ay8N(KK~F$kcAr#8hXDwMJ&R^}L7JO4TQ}fZ#2A*8Y_&BeQ3cRl{LGFF~6RZCt8x+I*cYWiTpl=W~jy-_Z@F%I%S1lC?TF1oinRHPoB#LXML0@HLFa;v^--w5otnHjSjLGr(UAUq=Kb;i&SHvfp1j7(jr^_`}%l^tJ0PtWgkQxK)B3AP)GiFUNM5&`_~;%W!IDpFd3~iBDzg(={lDG<KEjU8`PWBPL_@uVXCrF4jXT2IVRyN|EP(a=RdnssRs`uFIyZ!$5C*><&cS+TUoF(*t04tO{+#jX(+Sj6fwwZl~f~rGB|}ugQ)a#kn1QpwNT%iwQ@FjdyhOR>{#Yf0X+TZ(wWeFn644Z<i6}nDn4yHeFd7g%P!o84S0(u{Ftmn$a;K7f^-b9C^cMxzUPEfM4eS6>a+_ao2$FV~s-6jsALazps#dD5Ie`>SW58@U>t72Muv!q<TuqWbrh>@a2$8%}Nhzfr)s{{F3e_P+L5;x(PGe?AweV?|r=MeMxi%3RK6az>85$EJ4dKAg3M0z7<m0jFyKr#4T2$2E_=3RY{UbQJhtye}ECa_MT3GA!W>;A1>||$Wi7lo$=(c>{oW<VOOWda!1;6CHW(5q2Xj5@k+6o0L3RN$sWIv#(ko)XsDYb(&?1*>KjdB^Y8v_r)sA+;D#xI%?5lg62>8v(STj!M15PwRf4K7%0h0czFhpy7G_OI8zogivv8rqXX;@5@hJE@U2-N8P(tD*61jElT!{qaP9l+i(>77+Yu7C$C_#fIlpqFNM&rk7%;8h!66+!U|0PBO2P$wV9(b&UvT))73_M|xQRB_Xm<`3rg(`>!Yk!w-l0nHY*maA=mA}H9w`(4V!xEzgd&O$AqH53zCq|d&;V+b!n%vS3F_V;BfL*dUM9Q%W8spegV<z6*Py9dh6ctD8rQ+Bu5lwR8;uPsK6#>DrSc?z!L(&p+#R(4RfStox&Ay_@pSRP0f@4!e8+JO>@RUp7tTZ69p@uxC2&a*km+DRZ=5wFfjTj#d1|4OwAbIMcwb$|uUkZSA@f)YyDA<D*3EQx^3kl#j6Y7|E`}K%KG|Q(El|$U-3v7~aLV#6=TF5!O=2L5?VPmp&a~ufNfNrQ&SJUl$N5nOvdGwI*Z*s^VxC<T1{?<mW)5tzmh?GmHD0z5i0$R+JTx{CN&3ufN?;vH1K7sXs;C0k?za>rvp1+qZM#FBzQEtBT4*-XqG_&wn5V!bh+98noTC8G&Q8Ag?5Svs*CKFt#$!O(T)wa>%U1SX<d9d$XsN7n-t+=hEmOUT~DuBc?ioE5DG}|4&n&NgLD~IL{=|tJM@14P0h-ug4qCeAU-X#tcIPgO5z8shS+-YaGY-$H3`^8sf(D@7`++}dz<NQqK(R%XwvE~%aP+{4@NvN*hW{Dj;)Ujy{IEJp=L3SgaI9D22Xj4S_%Avo;9J3L7ZbHr8;RUHWq29qm&`F`mtJ11Em$A3(jCPN5;g4nMcwl%5)|>#mtS<isnyzg9?_+81+}i$k!&7BAT(*|LJ5dSRLI4+xdvch6$yZ=4xVW_H?A4fPm0L4Rpt-u5cEgxltxY7a{MFh!-UQ=;+ZZ3K#Zqn!0<8ACCw#Q+rImliVA2`fYCg;nK3gT5%1SZO5HZENGF08Sl1Y(u>Bz~B7th2O6D8J%IOQ}bT-6-t7BDF1goTV!<IswWVstv3fB+XqH&Qt(Hpn4e@6Cuhr2tdIxD_WrdILZD=Ahgh@n27@nAzs}h9Ue6MqkdB^UKgBTkH2hjZBN`rhOo2f`LKhh$>LJM)*b6gl+&`Jj^DK2(0|)KnqB>GB=s@+|3M<pzy&K>3Uv1nG9(w^)-&@is$bp`F~W9QFY)MM2A9Kin>+G&P7g817`IAAyik%2B4{GKEASEuI-?Oqt-?GyZEF{R8CMa^mHsLt!?U;@7#-_(CVkOAAm4p(?laqwaZ&S{jH;tmE`=3m1coQatREOwCX_y0{NE`0%T$#Bv(aErG^>;{$$OPAG8W&&$VxteMrzYIE&}_J8IaDz1}D#;-07((fC3caRXaOaKzWh{n{NvL24wx$#!DDJGNy}my}wy=&*>LVco!kF^7wkdU>Lmt7jw<RVoNruYYb@xwpwDy&h9_NF=kJ(YKC9;XF`xGfxmvGc>+87Jg)wwoy)nBQj~JN%1*`oInh@)-9!*t7(TZR<4YI>xvaXU2@1O8gD3nWD4W+V!b~wm}VBP@_xEQ#v3JKRtO{eo#v6x*`dFeS;ub|p%~&pwYaYzh{F=Ed~~NHg<Uhi_vd>K7DG|Y`B+~lrME5fcki2+Q#v2=$RkzZMNYFEm!X!8I$>_&6Lk=YRTddn9*@4pr6ld>)>mRw9!jRN<S5CVp+<qOPbo1gX-o;dH-#S@ETKy>J&N+)lBZs@!KeX$1^I{N*RLs=EZ2=PORQhRk2dp;kO|03mEPv5<o0PvF&y?UiyMP2Vv2R9oF84k>woycZ^EBuFpJOJ+#%U&WGm~l&X}hoWV(ut-<HOoS#jq>Wi0DLc9!v*xoB@kIm3DK$}qm>7i-|lbhz&r>Y1;4rb5AU&#B*f-}#+Fo!@axbGG){k8<@)m$!*|b}=t6$3<1(?186hI&T&np!BhEf;SFJFo21MtyDRlf1M{*EQ3QNxQo4J({qI|9F*t#HYV=OUTnL-lsP{}160SfX-Pe9SRTSxMOyAAWaCgMOP}@GeQ#pYh>6CykG;W#{IV@GGi&h2LKVcXOD%$DFduMA*hhAkF@Y30JU?h@X%%S4x1~T_*js4X@ie@IOE>FVO?{VE#8E*GZIp`FA~C263gza0{JKcQX*N+t=!|PrA`WDPQK}NX`d3*rB|TX6P~Y$+H7Foq#X=)l0nmiJTHk7LRz*B{TNV88`EMI+flwQ7)NSPepGohDds%?`uUxay)mSpHVGAg2PCtC~W1l4r8$ASp#|rEl?0SPM)1436;e*{^pR#L%SsL@P!Utsb<z0MH3Cv<?K$3w`+HY#TQ-%Fxa!}tDfd)-k&6X*uaX83aXGKjA1r(flWJ<TG+?T)&LTC02c)rfd|9GE&_mO;^2SJ<n-Tu*L>572?lu%i4p+u7?!qdS}b9d0uxkI{UXhhqoN9+3Zk<?v%vmdri3Rs=CYq$TR7=op_z%bYz&-M09N#DLstlUPkc{rCe^ol6YPx+<~0Sui*vonIgc5;m`yy8KQq_wN62$Bu|Q3`Z&t1B?9S;-=;5EHi|Go*dsW8&5*4fO+?@^~JcrtQd>LTG5^JMMTx3>8$QGm~&Rio+I}>nu8Ff^~?(%?wD$T^0c(bL>btMKBD3<uV0C*ir|m(~*CAe<<9dT{<TdBfzcEK*UV&Sdbf{tpx;?LMR^JU`Z3S+|WcYvt?`3PA$mxW~88iA9tO(^X9;_Es>e;4VnlsMNE20IZz&PZ&=Yy_M(3xe^{T1)_M5g76s$yRpl;~Ys|em{f)<K186G_;*a|m{ht5Yy3MEztBuVO$PP=qiE8|C1Uaj+LG76<y-z5o`*5XC(VA1Vg04_>lE{(d7Kw4u08_Y7ROljNQ_4S3F%EmEI5|t`xQZC%o5XAbfR%CHKUi9TANrbGAbQbzlIKa)7jA!8t-pJAPqb8(II&V4cslhY;`~a_grd9Hu{NI>6S=aSka-oDD}*(mnkOT|LbDJktAYmlMnNJMYtUWxyTHFjkq3F6cgAWuL$;kke^r+R{=gs~128U<Qxl_OLY8<ID?>To7sE!G)d<gXM4Z56PrLu9p>a-dRtRIZC#5|eJ}j!1D@SQOB5VEmh7j(Dn9)4&jpP5<p0yl7Q1yY3PJEqoi8RBnS1%C~9*`Vksc|g#3F%$r&h;AD2*hH;C)#R3+<<p#<j{)E6DKKxM!^uIKH=OMM8m$;FYb-2`YNg!$3sAVr*XmIT&$H|WT3Z9!fVSskBl5PkMctSHW!feuw|c^Kl!Q+)Y}5a|Dpg}wsXpM#+Z@^jtkL2K_pDhM(ml@xF5&k!K6@(tY@Y})v_nJyli&Rz#OV*!bas5IUag$yh<|1XyL_mK)^@}TFJ%r$^nO99~<!}S7eiSn&DfUmmN9P21YlXaht4Ra1Kr`?+kaV$!~0{ym-Q!?xb>{%@gBF;78@>dW9*iG=r8ils=!yL`9+lhHNJRf6qBq#TK~Zgdg^CAfqPK5q5%?kF_Rtl|_G(^O&5b{?H^PN;MRxt98}=%c0hDgVXw6b^Eh5B4z%J#%UiprgCtR{eKBSzd{!Wco3PY=1xzx;=m|CXqiFIBo5li=>!+e|1+30A4B};ZVJ4fV8jbZ|67#BU4I4M@sNbVirZYyv>AnUU4xZLMSW2E!kiZCtnMspKY+$IrZtE}%uF|33+qQPY!=4aiUzkFz8X0FKr}6wiG8S+FfLCTswT*|FO`H7!i2+rcn0`K7QY=$caIlQ2g~t}!JwLCPA&D1Q`SHGLSV+qzr!Ow!hFmooajAtgM?r}a6}>IAUOF@0ztdCiVNI{%SGjM5pi!BOveMW;=%c~0nkKBS;bpLiP^#-OmBA|uq5bFGcs)6UdG3zhn%TI#{ERcl!2y1uY_c=#RKdgD#c1Xjzo?E80Tp7MPfAKBjC7oHPm4wnBcx7>z!bo+3}-DzGdb+BfW4u%X)Nqey-DGZ`B@D2>049W)9uH*Q1@E*(L#->U#NFM>_^Nc{hHe)_VAM&&krdn&{+#j=JEv422MyfI!_&0Iv-Q5FR0ePC%=8A{~DZG1@;FYJCdgh2YT7hbQj{?~=O{g}6`KU%^Ik#@#3@j+`ncu7Or&SoFRHb4V7^J8#fMuW<_f#A-KTdM6duyy9f*O3kn*j88A9BByG53{Ox4d<lw0E(5Jl#YIgB4^XKM?Gurp)^#CPrIiXj8uSsF?kn{zGKj)@$fSB;5)?A63)Xjfk#n@)lm<$!#X{HPSlp0oDIooc&;+uU2H^VZ(X#Xk*!+VHAn9Xrs>&OROGvG_P)H=1<jfAfeQoGrqjclan^?J})+B`_=?aPHmz`>P5ntE*dXC7xlWsxh&efxRd$`;g(ae*>Zb%2hF7jv9MD&{`WCZxyTtplg5mpr>TuE0HPIWRFxv0oJC3D$@$udUcVM9<QKGAb)c@1Ro9Bx0MGEDhWdPpjML_mX)4`Lv&8PIChWV7Cc@lHaDG&{pdOtqJ@SzP?!xei_kx;M8+8&{S9_!XW59|><G69mAOw9!sT>naJDDzm4D{>jZBWJ_C>m}+2fLmXnkE-9xwR<$QUjo`P!jdX;{9_^R?M4Ry=8}DNnVC#AQBZBNH_qZpytVL(@I4mf8(?xpGTZVT=DOF-=E};d&rrtqNnY(W9704SJ-vzCXgD?@|6bFvsUA(1~Zn@1y%txbJJv+aR^)F58*v{gdi@nciTKVRnHtLMidD4YDs3~%E9@V1^o*xj1ReMMYePm0yp+Mi0T0%A(dQ=c*l$}F`g=*0}Xf2Y?(a&5QeTNMp;bn)8YA_JI<E$mD;h69^AO_FVFnTCm_~3y0(e|kVHsFj+;3RcJX_<Ne0z9p)j~lG*R3iB3zA)&sy4}Q_y|}2ObH6P)tr#xl-zNVUVpfS&2$-m2c7Q(>y{^Ri$XCJx^&j!Bz}K@JhPZ&N&Rhyz=CWOMR#(N=BBD3(KQ9;F%dH^MlQzJ*f*Uj5WMSdV@pM#fyg#*QqQ3&PC1#@(M0UPNtwD%)Y%|y`g4=x`(18bY5X7x?Y|TdaN=>eW_F(I`#43Z}9o8nxi$Lpcf_n}?(H}V|u)#NS-D%L0y2+(XMpP4q80<uk4E{odNZd*k;|e{^yE7&A?(wd0v!^*m<`}?W3d~c0l_1ER>VeMcF#EGL|JToK?d{Dra~f_Q-|8A`GYGns#CDY`|E}j>Ly=zbRfkZcAT~FsZTuANh(gSk6?c6oxs-?;y~0=v9>wz`B<xwgvl7ORH@KI>vfe&|b-3TjMA)Oq5$o17B8X%z>nsQG_6(UdLNtiH_NtZ{*XxD4TsNMjI`_4g@&kou^^FH=P}!1zKCds+>n;Rh>8!P%v4ZuxOp=)3vXuPotcgM(Og={&H8*{Etv;x`%j9~DvqpL}z)uqBhT$3xCxgl;mJItTE}2w{vKrzShdyz*!XoXWWfT_Q*s`q20c;H?5Lh<N&=K?9d3>DfMui<@f(}5|vdEqwt)z<#Sjf;N;ThK@Rr7ej%EvM`iZOI9HZ=-f^A0I&(tjFo`(r4LPjMN=CV#Loq|T7p>X{2t@9F_V?I)WGI@3b=hqNQQBa;iDsIu!KOiLK@!7QvPqDOgEBdKi9FZC5zRcvtfRFFQ4_#?eT=~uo9qJKO(K0d#P?wj~XB!#E_7!=Y6Fw7KSZt~8hf}CZcbf5xg6$kp{<EWm8DyQbNgm5F+!ikLe{Fx}1_2v$|X^DHT0|Djtk3nZ-s!})>%fO@R?kA5c79x`zeiSY-n=c>(9_-kdz;?ZnxF1^PNjm7MsFee->U&6{=Nvv1f$8Iw;eXbEU3Bj#R0?TY<8mVf<l7SA$UUowVJG2{2swoqGE8>%^wwN{H{sYxyFPf(wjTp=0&-v<0=yC>9WbbP``Mul*lW3y$Cqo81&vHAg>J0r*?%OY6A)CW8L%ZBcHE)X9BK2G3dvFEozFmr;bY~`mCn#j2O5~U?xbNmA$5Y74uA_M-4Z^@rNs0gQI_8H#;ZSPVy7k!30w|d(WUat3p^s>k;Ngp-j*7Zq|BvMAYyfonBN-#{9^RdXq?dkl58c3UZ@zMQc#~F6ir5vu|?Q27P1M}K8xvzB4?qusE8Q7H`YoLJQV^9yu6^@;%v3;a)OVj*JZf-@(aZAg8f$xt5v;6KA=g`VT%%y9PXyO%|$wVaF~u};{Nyt-6IV^2I9`)Z|Y5?GG%UU$uU&NfWQnKk)@_m)N`8_Cbmb6hVVz{=~OucSmfw^oLOR0nGrwv5yu&wrm;IKE&R05=6v+}4>F1wOVM>HYgy9~-!~Ii-78f^q{zDc%Y;gm-j+UXmZ_oK<Ns{$|Dv>pu#$UK`kO=!ZI&@8R5a*cZ$||}1?|Rwb@Q~NVc$YOh019vnH$Ln?M{YI34^_F)$>0K&lS3XKgZP;yXH(f2VYR|iX6Zc=RwkGq4sy*4!bCLj6f*{e&T%M4LWHOI-4{3Cui<0&!142f;>IMm1g<t=7!Ji)V9oc;lZQaO_4pl`TsZOjcKZgwQg!KI=6~I(i`@l-IBY{A9%$*4F&S<yaqg#H<z!*not;2i2jXo$8K;PP$7J$@I{yJY2dhXLxLlSVUq9dGy|GF7QHTywS$u~8suNnF_8;HQ2!AyH2_lT&V~P$8L57kOK)`^P$HQ*!X3~K&8b3~TQY8{ewhj=?41M*(56vJeeb)Ej2`Kp?sfW0I+g{xTn^W`B}>>JiJjw9drBxq3kksJ{D8s0H9(_bc{d?-1|S>94)z(&He!HxH^paop!#RzjJi8M(d@Smh^#srb-@8K>4w+Ote7(VHIsq<mle`qd7ayKfr-T(U_W4($6;c_KuO}4;5E>ylsjYwJCpe>Hq=MU-XjkwhX(>U&qn!rM~c>ENt{vFlf?5RAP=AxC)f>ntwikrL8flQ6a73bWEJrwq<z(SDkF+XBWwv5|Gin#(p+ZJcR&+BN>Fnx#&?EXSe%pK+L4l#oeoh~@QgLwF@(S|-&QlU6X9)RdC%fmT>r0RR8h+(nj93SMz|NFaG^4avZbIP5!X<V%geb#w<i0Ik1obfDlo0{or$ywpifm}g7N5-Dk8kn4<C|;MRPUMcfwq^1deXYo5ti&=Lkz*PR8DKg8}DBrap5+5xA?bJpSGYweuQ7xV9=onjjawtnjhnJgj!Fep%oFKmr85CWG1H?kWelRtRr<?LbIwUd|0R|92G6-)&JdbJkV8Q-*>m#miv7oR0aXQs6KeXC!GkBXx<r-cf5h3l6u2Js)jJqUa8*n3F1hNaV+RjR=XK=#l?%Nh8XP)+9$XS&4;-nGh~=KCpPzBtIWwB0eJD{9wDYbTDf4e}pUD(A8XDG30AxJ5^y<!Yi#{Ce8x(o~Aii9DB=`ec((L$S_{A%z*CgS<9B|$m)pIfRbk2r*Z~FXmFZZQ*iEXQ#4R4Kzv7Z+1r7;LWy;MQR|b@NbpQMY#{dlTZC`y?95;rm<&H>Y|#D+ofb?=M9^m*UQ@SRyv-heXcTT*seX4|rU;G1d?F+z<q1DfyTv<yN)$xDR<~Ct*0t5Po3+<*%0(bxA&;eUPLlw-_=gpZzv({72`~xA`7HaCYeRyf^aEJ5kKJ6EXzL>-Y2;b?vd_yw<a6?3dCN%{L06;t{_P@1dNjDRCgN<i*u~fK(I3-^1NdM*ZuSC9DofpGKCag_AKmsRrT>|!j`MN7OXs7H=2oMkA{A;4edNyJKYgiE!>lwU>Dshj=adL7<Df0(dCaQ#!3906I{#5UPF{h}|6W!Qh5E&MY5Hf}SA8qe%0~^m*az@)v{nx@sR+GKC|6R{t<n)_=e(J6x+ua;Q2}lsjze&A6eYe#F)4HP3`ah?-6UsH_wO>Jc(!c<cS=5{akIJp>lCNr7|nHj-f>r4{?52i5F&-Lm+fS@mjy$Qig?<Eb}u_nS`)-;6>lL*{+W)By75VGW)<c}QM`r^s|pz*hTD)1xf&uI6G|2|{SY?ykY-+{RPNwAGlxm*PJ=}Vd3w!j00t{fY)u$1g3GGi2gEuS!zn+fZ9`sLSeq>YJ9g0c1P-=&ZlI4~9O#Ycc3XX_vrsC#Z+hZZs>H`uJv^I7TA{@YI04GgsK`+^UkfPrptnQt6wwm@7NE+YOkb7ZVTO}C2)FE_CuVKx5Wew<acaN6E2!3HQm^hkb}>l6iLZH}?_)ls=o!xw#{u5D=k9pILfKCHn~imwJGH41pkFsI%jY+FB9z*YwpU>6y$&nO$)?J$klcV&NR7{5O9;yeI0YEeGPm<5fi09en@xPNw9}q#=$O{S3_`?lnuskBMN2-X#-v@$CooM$m{vLamYt=c23HZ(O6E{DeuN~~=Op0@1WEX`dO4?EQEbU#SZV6Tpd0&>90r{--gNy`_dF)peyo%xPxgSdC7^D<Nq$7;TGh4cO$XRl`{bxfSe4)6bbJ!6-qIb3fjN}3nu*-PL4L-&mzY!xM^O5sUoLZZeFok3GFwVRX!qR%zP8RTfc{?oUkuX2#SXS;@R-JX6(e%j6$Au;JP{2CYXG*JLyJq3<sk8n`R|ScW6p23E@TNpq#yxUKX_cC!C;_swtvb_L5@n^RRRE~NBQxDxJExg_b0{D-`V=@RepL(jGFTeVpz>+Ejpuy^fV)WyvL$AB~R*RMvU(Px*^WEV2wljA9K0IrZXA_Tuj#xvl%ijoa6!2J77n9Z>X5$2BVDEix)yH&efpREQyR<dW=c4^3GlqULTjFY*JArKh<V!N>+*&CdJket7crqwO*eMLDE;mlpCfY_370rwuOK=irj!7JV=cagh{=lD2a*)JxT9vU)p?GC5tD@%O3O_DFX#U|DS@u;eqT0YWHT6V}7EZD4zzF2SQ!m-c2qHI9LQe$ar<|fZ`}v2ExJ$2yETW5@FPof^r}??c)EXr*2`PgN>*ag@;WJSs|chF})_*KXrf8+_HgA?CB>*@Drqt1{&-nR`1j18)!khQ2BW%;;aL33wKZGO|ulN&mcsfT&ydl0MwYd3gft@17%%~(BiR9_ah2`xuSY$bP?vNGLT(ZMB%h5_1Q$W@FY<omNt0hPq2<-7)zsNer1bjZ|Vs6d?kKZXdSXg`JOJs8P{fVIQq)qpn4#lAqvXkjhK*%onEs3RN_!1R@*H}0?JQM%wj~s>KVa9aW{*#XNr3ytXh7TE>zIyKqnf2*F$|To%^k5BfbrkGr*{q{{frKUB}26Wg3ul{HX_2dP*wpJ7xpJAi)+#?1hR@6^^C2Qt0ur`(}f9K^5II_?i_;MoeD$+5G>P0u)3V5ZvSRAoWVpZ9`NN5t%`c_?HW^M1E+0s#BFXqspPl5Zu>A?r8F2<KoHdWG>0K6fGZOrihLRuH9(s#j)<vfd964XPmxR>FnEl%Q$r@(Wn|-seakhKg)38$;b6m;St6+fZLLAUXLoO<ELAdpw6DpcvNe&6cDa+zmQyxje+n;lo*uZ6*QF|h6<-juPZ1JxN%z00oL$4Ws$#ylT7nR`!6LkbSYr0Bcq>WyUWPP#zr>LtSX>x%ttMZe5YWwlOY@|P;}-5z{oz@<+=%}sW5SCs2m<8F#IElX<E~@J}}uf7whCqPC)~+l*e{t%~^cRU!W%Xoq#w(R!CUp;mZyqiqV^xC2A%|Ym)v^EDc5>L-w`T({S+*ougUF2E>$R^!2%#6u%Td$skSu3$S6as8!<!NnC2dkYP^F{msUS68Go6u=V2&5f*IIrP|Lmz7JW{LZk>*Z0K8%gMeZ!O8J2k(-g!aAxMXPionHJMG3cy`&Z4N<?gxDw@BGB3XMm;334lNAOpbfKYgdgVsdr5kUDDNY8hrBqzGPGJlmlvMLRGNhM<g=;oDj+J%71$esSd!U?49FN$PNjJ@x5_jsOKw=Jruq?*FIaoO*q3bM7~a&G`IUS}6@J3m>*F4}BrXnvQHY%qhP;3U_QvTQ5AEmDaJ?JD}*;w@9H(zS|#YC>DEXs~|fWey$8wFFMJ<PO&TPRi_gArdyA6ZC4RBAp2EiO;ew|WyenCP6E1rX{JT}Rv2Nvu-a<43_998paO6noXU_#7V#Rr$FUj{7(&)zdBwAuCyvi1K{?Goq>QQo1w{YQ4X+BiMVLm`h!HI*^FoH(JpfoyANtMp|3*N8GF-bYL-`3}3lDI$I@AJ%a|n?<-|_^TABY^5((4=ZrZA49p{Ju}KW_qdihU5W#~Yq!O)=_T)x?p<x5zQY;~K5XlmOulqq(!T8xSivEUz&dtw4?~lZk?Zih%>Y$%gc0PRedsU3rcca{v$2!D~&rp;7)zsI3xIw<IS{2(TeG6Z3)0x<HYpAA)kG)bR&MwsFC2R}qQ<S4>SrjKAibMFM~p+0}b#WGgL^))L+XQKIr33_M^)>rQZ_%8xoOUD+4c{I`6&ys?-I&65SJy}nJaTBv;oKQ|5W<1?ymx+TGpdP{<yQ$XYHNN2f$*5?2~0Fx2<h~29!lR%nYZTr7Au&`*Js&RTwz7!eyDR}t{=PmOu+Lc+hObRNxa4G{}wCpS441|68e-sH3kf58)EucHZVk%etbYK(^mu++TMcC7H(tcH7WeOEf*bug~x(T8k)z6&mXmc=pGna<-bviAfMS!}fXx;<ng#4+a2{>jClaPR=ROAty4c8uaBW+J+M$OqOd~OF~hpkU3y|<VQgRazTI5dcj0pbhAWP(5}^y}<o7v(-5k``e;nurInLH>C_?Bjl>2FRa&zkR1_bV~PvD?~}XS)iEjUd9{=7P_)Obi%q;LQi&}g<9h@0bt9;WjSU+Q{FS^bO8pGj^+3=)nt0i3)#bND|GI#k+2t|v1lMFW7ogY0?sx?-%1pj1cht?stT+PH2WTwkVw+43m~+$(3l)&z`!1udPUnWbJH!bNb!j3Q=!or$KuwKUL{#skXZY9l~THEkmEV%pQ?iWvSpkHg-GJoiZ7Dn@Ii#q{83dsf;k&Da;s7(@VWKmv-^(&0+Gkyq5TfApXiP20E-9TEel$NMJT&HE+=`Xh)%(jbFZS5+Nz_)tQ+ZL!mPP6ni6kZivVK)6wQO2SAaP49kYlNE_KC&n2{R_dPeBu$jwk7V+vi5zuz;e6f=;?Ic!0&tyO7wlq3P_nyEc;elAlwMyRTU6ahv|5h>^*NL$e2alXgJC5)Pgz;s{T9kvN>CIPDI570x>bj}w*8bV5$ndGUZSEiO=cH|smRB7o68we6xb+%#5filwGhN!aTw|PcPajZLeJ>fIjSOuC=<cyC|Y!GV@wUolOW6tpdM^1UMMyD=7D;bVJ<z3-ORZD3M-u3Z5QJ6;xK%ZPF%}r0yMPeZ;@R0uNkByLq;)7u2;EZrP6T+vEM4h@pLO+5(<JkJFa)d-*v5U!nJ<nRP@l-+|&-E)>|KXC3`QLi_Y>949`|BaP7D<HVA-2~6GGsC&o-<2K<0<l*R1hL+=J}@a%E}&nh&y~LvSHo{x9cgIR?43S@})ryV2}V7SLf{1A#+-C)g)e=(ydv1N-TLbZJDYD9Z2_OeJ;PD<w|^o43S#l^q#A&p&C%zIRNY2Fkr@RrA!rd3F(Q%f6~It+|>^|Md`}HTvvAKgI*xGI|O#%$~I-JO;VBskrD&*(o&jnBjyS6>$4C0_e-}FdOH9@HlQ%?f!1;zRdEaJuzJV2r{%TN*?NL3CD*Klmir%ESHmeeX|?*I#E1VQXrHWvS!{XdoJ%?(gG1JRthVPO;u9=^C6aClaj#WlLN|R2esGMc?-(k>Q)C*VJhia|jHq_olG*{RQf6M7YWlLDRaJbuDkbmH`NT087$AG#JmUEbjF~yauWnQ6w78eA^VkW0QS76_!M&e(u~4YzM5iPu97-+iavvRSFYG$RE5Um5L6W|NAr@M6j20(wfY~S&*$lp4w5YIT*~%ui>uT+nVVS{uWvW6oYwFQY8j!Px*epZ<?uVzUX=297jhh*Y+?f*_#6lq)El@?=qlN4RW-%_-2lvO|A3LRx{eUm7hJoE50lP>YIt73HF)!a$`v&AWd8icr#;hqj6pVUe{e(51piIZO4+g$NbhV|${;cbNG<I)>v~W!~{bdm6mv^Hj7K?=XiT~7^42c$GBYSFh_Q!57_Jz3O_D;&N=1k3k;w$LL2GKZCBa9i}$PaM_0V@i!bVEn(F$Wx22O=2>D0X~*p12uOLW|N1adnMBo#$2Cifg6qFq=0QC!3PD36Mn{SbjSzJ1@f@Amj!;dpnLC(=<awQq?<70#UW^ORl25_KOW3%TgLob4dJ!Hs}s9#vyf5lLyUp6>EnF{sz|Cz~bAi>N#P%4^B}5KC&7|16q%E;PBSqEc3HeY@(xoTqQM3LY!Q|AFPTx(B*>j8QC9ww(E)m2*B_^>hFMXM@SN;!<H+7(rwUKjh)8*V#tHtR%XrGCeoz8P?Q!&N4_SlSAwr4E4477;yGHLeqp6QZ9F2w5DvNnEO0b={Z54NU+oNRmsTG=_ga3N6G}C)(9!TCAeAOBMLJo<NI$e>PUKCtKpXDnB5*#dw=wcN)}0e?Mckp5Eoud;f7C8r7>*Tu-vjiDyQCOULWI;JQILJ#+ir__cH2vRGVgYV;S7`F#=l`-HpPje^$w9MIk<olWlm#e5IswqbA>Gw9%9s_W5<{sj5|aN>*NVq!qqbZ{^OsE;d?8c2MkB>>hvT;kn-5%j_;1)9+4?S)NkfxKXJPM`-y&VETs1#>pOLrq$b35VMN>>U{u}*LuYM!qn&FMc@Jkag>Ct7#tRGxwiWLSn_jNzK171Pviu6{g>~?*HYe&jukW!;&<&~IJF6MbNe?qdg-<>=B(F%PKWjG2olGjaz!VFIjJke6I0(<E>mC%Rm0z*(Yf7zx7aw>8IH8xW)##-xV=u2SjI}v>5{+)Azz{Xn@}D#Ut*hqQx<La3`@WnZZ&04So&{5{=UiNN;+sT5lpop)k~fNa%}Nf!E5A($^boJZe_Tq&f)QrF7Q{cM?@u9#^f2hTWsNHA+Q4IAjQNEGEQ0e*5{}`Gj{(sDA+GkBj8Yi3(#v(Ydyu^hEh${#0NM^ySqO@c&xmtt3_~lL?kA&)A=@m_qB4N=$83y7zSf?G?Sbt*@G2#kjI7&DNPh20<z<6>zznC=vfvIZezn_9^%q%~X67dK4KMwb;rh(H2q2qa`w0t2rNP1V=JIO?fn*Z@54*VM%EDWvqoEmtLlds50p#ilU)6Bl_>DTWX+-tffcU{|dhBQfQLv9H&+ayKKE-0mw?*_nv=`8J0b^E+DK!3qIY>(kGDM~&v0R5FvzFxX`Deu4kYheMthc7%)(7zKuDEl&<s2yS#M24oxiIe}wP`!stP_$bungKF6h$zRUH*YyNE;2r<nvVyi6W&@50BKKL9vwnzF(mZJ^?Xo0K2CW3<z`vKt?@fb-*kiK1ku{9Y*j?7mpVLcr#9DyLL3=Ik1HSxwB)QrdDK8<DYa!KDKDW%n=!t&t^GTwSrMfDD(-hmUU35aK@#|VhTyAZTN4syl@7>ums>HH@M+T0tgHNw*pA7ApcfC(w5=2P#Fr5QsnHuV|l&7Xa)Pf=1go>5JuG0GgoleXIFZOnbzG14PI5X<jD2)&4)0D^|4BMglx)MZY*ubhli5ZXkyhR&%Z#Zh0J&kgXdm-yrvp;1%v8Zu|kQjYJ^DGyAX{k0xrQl)ZtKGpo4TXY#`dv-hTigMWW@GtnC^3|AD{m#R>|sJ;S07GO#VWAx5zG70Xpk-5y*Dm%hFnDC7xb{j$Gu<H~&`dpw~@f{wW0n%bi7-{Qn(g5jS+Va+ss+UWkT)xK8RS`R#E<T)h=q{lU^Y$*{lQxaHW8DGF=;?DIplz1Zs6qFpWG3euaK&Xe#3c!@_1%bTRAFr{gMfmOs)7DYrE++%@N&!~yl{7$)bHnIEe2F8Y*#}G?Y7KV=hP98xHfkb%efw(%1bzm;Y*Fh*Lbhm6TCEm}lAZyCI}?TghyaKHq1(Bfi;xK6na6QV_B|gx!#_$X&i<TU0m6PvCpk&|AC@|!VkRyZ1A<@jU#+ABZ5d+7RUfUTzrVk9gM<i=$5r`qEUGJNUi_T@@9Vmn$K0Q_@2J6cs7|Xh^3xiF;3evkFPnWG6~XE6@BS*;pROOJ4<3|AjUZd|>Z0Zzu3LF%0R_(BCrTg77+Y9o4Qn&4hI*96FZNq{j8Ua&8uhx)OPO7}DSPE{osRSY$@gB*?qq*|KDz2h|Gbnx`1W~FZl2`0%_3s50%H2)zsU(y5*a5CX`aDGSF}CEvfR;RI?quS4{q%t$G-6GwB||@2!5cXG~=$0PAJ4{{uaI}PM9wne&>5pr%mDLF5N9?C3+YdT&%<BshX;(X;Ue=AOgRy1G(0)fJ_h$;>ohwkD}b7sq&GD>Ncm{CdvmCzWz^AixQIZv$yYT+U0U|cZPP_O=(w~zw1FJgXL?3Z>H3r(_mP}GMf#K6K!NIdv<wi1shV2E)s?n+<Y?(V|+bx{;w`vKJ=9dtf$mR%kq~j(;fZ#uwk5WK!&+=#J}DJ9*L3N`ITe0`ny<%v(UO6g9W<usGMDV@~f3yxVq9rIP+`kwD2%?;cBx{v=<c%HO@xXMKKz&%mSoRqXjh`74BI;vQJ%*vmHHyS~+6t&dRYiuKL{96y+!zdnh@aG0z;7bZagXwj;kr9L?3zoU-&`j^eCz+x7|ob1(oLG(a4W3FP5$JeWlBoPEXK;_q%QI)NvI5|)+bWg?`hunxkx=IDv>KnG>@6+Tq<EJY-bz*sVg)`aZA8Bt$OLBhfjiR4c)d-2k5&*<7mwAFi|Ohp(h%>fQzQmnmsWhHth>C#dkdVdXfY^y_Smj2GsuIRbm?;}j9wf?MPkY9E7<Sh+5LkWSJ9NTgge9;#yzECOW|C$C5kQP;Iixr=a>HI^;?rijs3?JxB>6abPg60oLgM-|w9@BKLWO^`^D~6}AFgCNNl-6TKETbcrth;WPbl6kTzFKW)9uP8oL0I07ck{m5*F9iEZ%FS-(lGws%djJEBIFBoJGBP&w$kh+<Jx<rCpcEwjAwNIokaZt+M<MNzZ-+jyfC#_!GPqrR*v4d0C+W>rn=I1qF{PR!XLyo>Hcf{;Bx;fP<%!wcM<(q4N2FG>c@-iReyk!ox=2S(reUFY>aF3Op_d!k|p{5q6$KX`6d$g1aLCuURAhUslVy|=s&l%O<;M+cWq&fr3Wt0wzFlv;9yz4jE;4NXKW3`i;z>pDM?#BaQhWhtAQTe!yo+DhQd~{!;Oyda)&}#rY8<J{0QOv0zPdVt13-ThU7+d<i@#+@V$z}L-zGaH(U$_touhtfI3zQ2mgo(zDZN8Ir9P0kx^cHYf_+I^EY-%gJlrHOMw3I#=343BHsRrr@CN1WGw;>r{+UdRG*wxPsH!wNoiq~c??!oh3*;$Spc-}UGPlcOj5Vv)EEMCC&wdm@b?)DUpIk~X;cSUnCGTrJ>iA1w!H{a>1lXWm*6}KBk11rWLXJL=NNE<jr^ApQxRZ8*##UJFcXumAvXWXhA?bdke#z@$<T|97yx!$X*)GxVNPV6qK>jdj~*~6HMl{!(TZL8BvC8@$*1|ksRPD^v)(_T@CSZ|%@JByAc`$5YWS5DM(Lt1ox5e{dc~x8xWbNxh_rBrCM?!`G#%@*DAy4hDKFDsH*9d1J2iW*KuI`vUFmW5)Ti?Nx<V4V*+xHV3dCakHH%ZUL`_KKZSY`-=&Vto=x9?{dFXOK#Vv2f!9SRKV0Fidc=I?B5(EHwfLW)x&j6Iu%)Gn(N{A!1Ss%DiD(et}B*ugpAf6BUPjjD3hXDI*WwQOoHG@TFD^OdTr#);#V%LO4{qZSPMe~a_RF8LGDjezM@VKU=ZPe-~$=evez=6bRhKAT3?DaMyV@A`Ed?ZJw$Y6MXJn+#a>8y9Wvy#8CV~`RyJ_Vq5Qm!JVogAFksfYEUiDd!H#Wv-Fn_I{VIc>9Z&}Z*AA|9#xe(NM`#H<8B>`kxRIwc@caC}<j*ATCP#S!#CACfnJ;DwfrcEek~JS`1_apa{Lt(tE^PyrNgj-O7Un+$4a2&S<n0~`m~{TLMDGwfP<zn(X?>Qggq8lBoQM~%c&+=|ED)*jK)s~bTEX=+vIQy|t{93MDqNALSfX|8cdvd_nF#UgCrNCn@-R|loWvYyovD<{jcD%2`ilF!F<Y(><6#;h@iIYrl1gWqOU1$~M9L{uC0U3ccD8_dmNeBB3^|6We;`M(3kNf-$`?RXnoMb;V)FkeYB!yUwkS32y$HlK7g&Jz67;v(-yNRAz#xU!LbE)`j9S^!|KKb+71y!p!g@sUTKCz>`m>j&K69jc9+W&muywNC2x4c$Hb#iJE4Gr+}UA*t9;lvR<8f=-zvm*>!+W@loOF%`U4AEPnyY+#wC5s15oKL(lGoC+Ea63*m|{V;k<$S|UqEzC1f*A6k`G-`W$`__rZGFcYy@jrgHe{C{B-OvBfV68JG;UZGxF<JirzVhir#qEaA2X@dYwuwRQprIu^t7Uu0r|TLd)3vUoMgtAIc)n?OMEo3?kj*ZNcqFSlDIk3RFGoqZ#|9@K@SZs0PuDxAB=7w85HzuXG<k$H6Pgnc;X{)UuLj_D?&;;ZRe^%~;U0y)LKn5Nh#fZ=sZ**-r5)*~4Dbg(3@Y2OEuTn_CxA)+;-(A9qqUMPY*_$%Tk)JAK%QzZgbWnMCTWfX`PN!*wvh+wN3Ye3o05;K_vz^I?5X0*{p2LpV%*N>M7MHobMXS9n0*qpVZqL~2_H1zU`xK178kDxsyI)npse~->&?Ds<2{^)-h?UNZDyX?BKpbMZZiQ4_hr^q`C5vv!QK_Ld;mI_623_ExutknY2ojTmlW2h;w^kb#N=d<{dC9O-Y&Nmr_7T^q=}CNg_J{HPqiyA7*YcML@$uShU;FvWZjA#(LA$N=Vxp=@5L49fqli^PKuaOZ49Qz3rkQ#F+JsPZKP^CVFM5TcqILfbdRDY#yfK4_$!(!t2Tp)zuR{=o~_nED>)Z+%^1s2MYpyT<0eesS!uMX(Ry`x(>-7F5_&Re+W1f_hp^13?Rp?d(Er}7!Fs+<41_?>qqY)8cKWLF+}Dv1L<-|vmU;Wi6KZkv(pQDij4?5x>E7;J(?Bg2OczrAf3<JJL|{&hn}Q#si(=IaYNWHsSJt+R`zttABP)UkXpnRf4OEm74PaNY-|ZqEHs+16_$?Z~M;!`{pZ9@D_ssMgU^3EP?3lCP3Ql**^xpUZ+p2WBqe8Yt2;p@fc5H`lOwSVcyc`<nWv{z#F+=`jHptSTXd2BNWuHun4VD9LweV8ttR>EUA?hjNB?4kh8<=uK_G_Ud04FWVG#?Z>N7%U)^D5*DdlFB)lLd6D!SaSjM>cH?2I&TLjALeu64OIeMl3Se-xIN%EaR^BpP;IJYaBEfpt09d1ad>t)->qgC(J+>64dKeGP4<Vc#R{;(`*)sZzuj@6LyIii%b&RJKUJFabGKf-1oq8i0;d7sPqzaeY}%wB4YNR063^g#@Kc|vu&e&V|4p9`tdU{K;Amp9$$LqNSarzhvmNgyrg>ucHYZVAk4Tppr?mLPT`IKaN}SWDM!=f5Z3q8?99WoHJLs`Kjp6iwV%R7TSooj|ENw5%@Ri@fB2oO3Rf9Z@W%GU#2_v^bs5uWPRRoC4f0F-6lVx@E65tbu21Cu4^5(DvvcX8L$mf(pVX#sl&h1E%sbh4Bm*E&8Z#~8T|j_&w=>PVXyY!;c^ByHyfYW;@ZRRDS#Hy$(<e_zA3bE)jwc!F;9B9!pWT>74_P&!ocP2cDT?EYB6mvh@+pZQ=LR%+50z3*>)>#-DP$4}F45puXF-LLgJRtSQJg`jypwKPC}O-7&;x7T(bK1nI1Dj?eIr)}fiMP_d}h8A^yi#);5R~iAR=NFqYfh2CWna1nsh_NO&3YJP$4sx>Sy8oD4*AL4H`mbu7(;%V_g^##kVPO5zjdkflZbZ_l|&zT$ZS}Hf~UYsKEU%sA3cq2m{f|YHJfU`dMQB2~DgpFA|Hm(6bh?F-v$A1T9B57E!zT^}cl$Fd{pes7VRjEc3hG|0#bh1P$)198x{R(Ms6n-o}g&Cci)0Wk$OcGgmmKG~4mjhu7^y#AWNKRZAC13VD5{rX}PIrFD;=RKB7qFxag+M%ze4QNx^jY$gNz$|b8)w6lwnoBQ3BVGjf^yLJe5C9L;{E~T#qL@)P)=%dd6n^!%L!>^VMuG4XT5q>k0yE^Us*iZk5Za-&9gwBX26$vOBO$_*W^rMH8%Q5Q}3W+`77tYfGR-j<AvQd?8sg8O`0upE3W=Oc1$Ny8q1KH{f(;lf<EKZn3L7B*3BT6i>s5%eQxZ+b<2~6+Nfh$JSXeNimt=bZ8hiU{(@gRMpFqT5rq~--&LU7=1<3>5Y$25@Ff;GqnW2KiF891AxW7SX<+nsg~d!w6|6qaQ`T~fvA48A=ON6RhZLClk8tHO2B@SxV)Ih}T#{?5omKIk_AX);oEa^MjZB)kcX$aj`Q)eQPcU7TA5rs1L~X;GDIjTkPpqvuFS)b(S(1BnJ_ow)1AJ!;xx*9xqk$oELPMwsPswqf7eGk6TR%N3S37)Z1Qpn^)Nazvhm+45{(BcbS996<P(;43~l1e0~*koPH$Pd>(6aB>;h<%iH--(?M+G>_fj32O?}B!}3sv`f%tH#HGo7Zi%>qbl6+q+r3a{X$8438j_NAW#mh&=y3tTDihwHw(i(JRi|rzPO@jPn>WYSVQX4#zMk$sEy(HF2;^Z#U&V}an@j3b8Df)?_FItBzTPNsVZIW3=TS@*usnln$4_YBCwVb!9e>6cFNdhOG_s-*kxu-Z)n<Zso(_x_tuR%2Y>)nCRsgV<rRYRp<JQz<&fDlbz}SUBq%Z#nVdiuK{w7s!K#ov;tgeQ@xwqafgM$LgyE7fDA77|cUOk&S~$r7Hosld>0e#$0WPc@><=@p`n^Al7ZD-y=aB^gnPf^Jn2{KH!^yyZo3xQ-l{phoX8>M@f=mA6=u2maY=0IZHYJ)PG>*jVO>*t2+WvvhtSJ$lRJKminJ6Dc#+)W44O1{Oqr(MW1+*?zSw9dWZo>P!<={4V0J<wM@50Ahoym+X6D7|olvD-megtxibr~lJBZ5GO?v2br2_uGGAd}7PnXo&1+B?v!52rz@kO~IsXCXv1lVeZf1kg2ulx`}kdQV?yR77Y&GVzh@Z_D_|5wWEUkjJxbo;*)D>Dzp8s2_9)XkSykkyP<(HnIwx;ARy(o;l@luLdm;MNeL|cwjc9#JSs^p|?2AO-MHtFAnA=B<!|%Yq%dq7>?CXsoal703QKRS5R`A1JL!PUP`}U9T_Bq8j}7C8^n;3dU82540bc}o4+(m)tkan9)zS<n^<w-8@Mc?4WX{<M&a;SMo{Dd9Z8MVtsWD>Fm(ASK3QJ>gLKkQ&}(o+JFz4R)*EJ9-vZRbY5nM&F#_(hkFyBRNx>i4Kg*GyZP5s3!&2hqZ?~^clL%C15ktyT=cC-gz24WV#}Qsu-1NrhOb3ADANKy_tJwL$&KPkH5GPG_RGFf#ILr3$K$IFE`aJ|$BF9)JhxtACQt-xW@}&5knaAs=x|*;nCb9z^=n^#^lnx7XJPIftB;+*d+37~c6(=C^XD8H7{lI17$+&}<-g=ejTdxr~u-kK&A`C9H9nL1Qk)S?1#UL)dbO0Aa+6Yf9Ik%J*6*Dkjhxzl5^O5P=Jx(e%aLQ%C&*Gu8qebLkN7kLfQ+{Kz@}-}V)V1tO_%UJe%Ec2(XScW=%_;n7^#Z<L%nUf@Q0B2A*e<d8tP9^Wprp_Jnrp+)43E5*8u|5tBUji|l#PLt&9n3^$PS@>cftXH_^-ioq5x|_4Lt!;K-YW*>64|eP`$5pBKgsSkBAK#5|JCp-Cx;Js9Rn2PB-ti2lT@FClE#~wQ&+xJH9MrRVyo#LMhYY`CthwjOt->QabJC@Em-^?T0*Y;<Ezej>^aI<iG;7(g^*BcG?xXA>#+IH%n>HIRV-sW-=O)m9;m&JZ6Oi6T!q-lq;0`VbSmR=5n9o9r{jB>~f%^71Fj-6W;no4R*;fP9&g)8&MyT9!3qtGJYYF)&d$W!6xOgWa%nS=Kg2GZ#=j`A=^VyZXo)R&d7NBZ8>d+?tjO&F3TjaLv<Xg8~fPvZP?@}R^=U8x%qk*-^^X=VrWeH0SD?Mm_$;usAD+CCUNnBP_6atXW~HUuM;2U0e2ZxEI*BLKzm6-k#24!eZs%!eZgb+&rH=d&pTFF>6%Tewo)vjt*+UW;JsL&G4C)-W<VTd9?hKBkVt~2^r+`<Q0>{kf%U09J72m_rm@+qX$gvA@fn6oTJaT$?kO*;ePEXsO@?!6t!t9Qxs*2B*92-Ro(;IEAc)qm%<h{pA*ahjpZVP39wmCbNyw69LoZa=JD^CZjnYIM`<xuTy8PJQXZaJaGCetz#?4oJk}Odq>L4weT)F%K(WPpkasT*?Rg(J%gz(Q?dy)3Y$K5=T9PxLM6F9#@Ksy8PQzbuQK%vCV7CiNC1~B3++05p!#J?NGf;vS3o%ftl!*3!$)7QZK4z91u!A4*_pNnZOR8E8q6Tk~f#u18Z5Dhq(PZJjouR3YZ!{E7p&PDDx^sVXclXfm)l7R&=1p_dJ$%Zc8;lLI=H@bQtEDoG(co>?ICRS4xGM7ho?y5CPK#)-4Aj<V^rk1yF9no?z12GVp+;;$TA4%9BzCP-5e`ko*E{a_c!vKXDck+NNg9G=XaAv9xzED&?8_{kC*MjO7!{?Qrq~9FW_ber3k3fKyk%KbZ@70T^ti(*;QT>sb3MWd(dD##hOBI+zgFwZ6c|aAE9k)hrmsCh(<;be5;F6kh=YX2l2+ADr^U?%|rIq(sW0Xx_BBX;^G<<s45Xf=zUrtbj4$orrNG5I!D#x&+EzY!lgR>K+lc`jhEVL8l5DY+%JXADfZb@M(l27{0BxGrQGtdfwy&2|P2=SrOx)*Ms$+?UcfY}S8lMJ`#<4P9NL@HE;5jQv2z_{$R1zl7Wh8<>s;shS24j+mn+{-*vxR-O2MMrrbFZ$w2Fs>zjP7rPdvB}s|_|g}TPkLaNmmA-hS8Ati4thM$Z+P8}T}937nD|F@py7YvQ2YBFgtq^J5LjmWd?*N5v_AxI9uBx;0$5JqIYN*_`4G2M2ggwoRh1cyCXH)at9$(o#&`jp1bfN{|E|Kleyz~Ew(-cxN<~<MLyk?oK>c6?w)^kJrjBgOo%nv#n81s|Z-JWmMH@EY92fwKcF9{%e28NAlOYF}<nczI<n5c{kHc%sm`{&^R{9}^VG>IApfpV$AXobJQifs!>`4Dj0*7Wrek`jjEPmTgjqwo;@Qym5i_Ja;cQqt$(hZ86AvUOigq*RA?627koBjnWP)!ONGr9C#%c%LJ!7Ln-vACD?S5tZUD9rdC66@;>7bZ%5A7X*BUW4D;Dv6alcBB;3RR@LKP7b6Z2BGw=GQyy7s(B83C)8uQc?-R6MDd1l`WG~8vDC28E0mo3x&9d2bCk1=W_L)^;pu@9Df9P=6|%vt(C_!Zkdos4_^^HB+Ftwb2nUJHF^^{+@4#+YTt@Av4Db&bsT@Q#Z@B!3gwRIkFi#E!=)a7da3M;70)8!qqUNe`(<W9J>SY8=g>bFOU@8ANb8~UHXYkZ}l1*C)CzO&I`gSTFOvOJSzj9Bkq&r3ASDItT<t#^d+8ml3?rv;@@Em4N^em?k!8ppy0sSxlC2H%f?o3{krx1b=8*-k_n#Hp$;`hWkC9^x37xhBk)!q9@gu=|_)C;>aAE=}!MRXrmnuNmA*@T4JdJfNdh?JPa)2qz~|7M<CR&0VX{-bmiS(xQ$h7CtRR9Ez+$G`b_haZH8$}F?fgBV<?9|>CwCa*M@Kcd=~=_RGd4R(-#=W;ca991Qp+lFhvDs}PM9~0qV%z{lY%<b{g@SY}9MM`kF-~Omcjapkw8s$ySn0hMu$#E^fgBNHtD<=>v8t_2fc`Pvrknad{=pr$V+35M84|37%T}^t~?M$=tS}O`D^gB*S)rL(8(&qwu#F8DOI%e^*TLa_4GM{xr&F+X$;hZ#=5ndD<-eSjA3X7<K8SB)>eqK|jJRT|&6ia$(g*#S)q;&<s>T^K1HUU#M&s1*8(I9qGx9*IQT)IJ@TSZaRP$L{X(!jZdyv^&ikhMLeYkeO%=kkKY73^xM`6j6*UbMTx1ijf#Zo(y6mO3P@dxSZ(s_MmJc%A6`$=BZ4u&481Cnr}VzN=8hSv+8`w00>nJo-<>0RXPa#~q0@)A^V|=2W_8{2N861ThUmHRDf?kd#frExoZs-EO9*I}$)?m?ddtm=@$V@}6qead$zY7Su7s2Q;bU9AEo<X3t@MKdGeHoTFDVxP5FTZ)2AzbDB31>PN0y_kE3cu1g@;!!0%GfCcTQ6qmw{d}?ajS`4greUq;|EQwIO=+$Q;-5Vl|*bJf#U@o4%2x;<F+9iZuy)0z15^JCehFH#;Hu!jp3lc$uW~M~x&TU-3HkoFS%%vp;FgBo4oO;Q@o`6O%JABiEkk_xrG`chM48rbs<lSddLY0t9_%#*ZE2K7Akm-AS@4Pb1J?t#Y(}<cUM<JM;x`tn2kpn1L4Ti0UTg^P|kYcm9z-?^>8px6MnwSgfZHeNrkc9j%=ZnIj4|HK4b1D(r|BB6`JJy}x^<0_F@LMf>jVgPbZrDJp7Nz!TtUwTr0`3X-1ruRc7w8X<Qz%*ZSmVS5$Cr+`k!nrld|R-d3NZ}JGV}+<GmcQuzXK`Mw&}_!Wm!Z>RuUHgGSn56H!JnhYaEbfn2^c2q~fjRpIPu!VzS$^eP$e~-2s=UR%CXH!$1-N|5m($>eGgS0?7O^(hi)^>Gh$*=d(yUKd=fL`|Dfq+=PaG)N{N?@&wt~k#;SPe$<I~1bM)Bv2fTUYR3i75B`>%v#_p|_Qn_(42v<uq`fu;*!oF6&%G(QH1NDRvQ6kAR(i!)aTtcmBC^8QV`@bOnpT}%)&S#Ii$O8)iCnQ?9Q_u(-)s3EzgE!*Oo4-m0kHM10-9IF{=ww3yv}QX8t4AKbY{Jvch$4pKL#%%A0G|1c{bzVB4PRp`x<q5EO9l-jqCp$lCuYGO?CT$Jb3aV8M@Tc(~(jhX7>&7fwcfsPHg0CiHKmrEEAv`0PO^s^W^+-mqP!UV}7WyOUHQ=b<qM;cPL;?X!xO=YIilG(BQ3B@7m-6?HPj)OP%)Z9Q{gmM>?~wId%u0HA@QhLYyzq7T_utjFusX&fS<`2|mgyDOae$B7w&r)5ro7939BJ!H33sy9ldmwIfrh;p`+6ROk$9fN7omCNzW0Bkwe)^^Jw)hiwN>=vHwdTM_y<%2DJ}=)aI$${VdZ*Qh~39UU2g?`wnPUiFgjyq9Zd^2Jt>Mz0DsfIJ;v!cRRCshyvY5R^c>Fw+%{uacEWTQy-5=zY8pBM795sEOplr`DkwYvvuO=@QjRgZ2i<)4$2Vd0|xwZ=eh6gcenQ|JABs9by11c;TrP=P4vAVIhCq#J&F^&HMM@TC#8k#>IKkDL{gk#Z`c~qW`0hiZNHE1cn>g#Ehyk??5-)Ihz&mNm@wCV1Y>9&GvC7c)Da%!RZ;&>k2-t6vRUxoH=P-2{5Mtf>Z4vQ&LRiB?~)g_lG|#yZ|6JsTGO|NM8l$-`l9(1)7u)3)Oa}&N=4U#Gfcl@k~5@phs{PRIg0HY0(H+kKrjc-BGR=M_}{P*Qhe99lR`Fu>DfPMX5f3Qx_xnHZ4!06<Y15ms0?)Bu=?&$g?cVP)MKuAE|tT=ABnPmRnm!hYvO&(OJmmCQZLU_88I!7}L8v^LVgR)hW3d3834Hnd$0|U_^;cPE+hip4>?%(8+N=7M22p-={B7OlYvwHvm!ay$Mji29P$a{)rV}#B8txE$~3M9QkMVm$v_mnMR;z%Vxn`Hp|gFG&&etja^l=C#)l&a;$xzYikHddy2EM+s|CBRJeD3tLVrM0wh~A9J7aHMu-j};{Aj43Y>xeJvZe*ydU-Pxo3}I)Lf}YP9p8w=JHrk)X)g9c^K}bJ=P!s3tNnl3lsS-JFD@5mHDj(K(cy5qjcTkOtPn>(O-%Cd~(?0^jeAlIZ&Uo8i>L~Gs;GBND_lIh?y3EYYHVH+!LcLGc=NtCAej|QqVgCfndrgZb}FM1uaHp@UGX3-SOiNT;O8Ln4F*Q0-rl;DbMds&m?xi$H4<2WvC2WYzH2;h`|Y|0+IQf7fAP7#}_JO^k&I_-7`JjlLae7oTD6FZtX6cQi0Ty3-}A)QKfjas?~g4pV2I5J-r<V4W<uq3(ip$vvmvo;v<K4JD`*S-4_Jjm!@JMkk=FRO=GV2-)dQBc>yq@zSCJf>RMl|#2r@P7~2lJ2F(o3CJO|rlI$P)Jro!<$NK4W;wk@2V9jz>L^%*XTd+8f8)+1#TAyl1maOP^=T|u%Wz6UEcLW(});5+xl-ms+{O)Tx;odI;=WbBY1O?70I*=w0zVZR6!oLS@Mmxt&V&-7TOiK9^N2)hX8(>^6>LD^sHvdA53;Mca@CW<*lMAIlk-<wzQ|#2-tg5QE{$jIjne+=|Nl4vZAEOrh(z^4dNRe>`FtQZO9+dIEn5B|SUa)Ob37@B+8Yq?}m!x%yS(HX$`URB{hlN{RTsyd}B;fW_)u%o!@TY~#G!$_)%APgS5;O4@6fJsqP7RVQvnskv!x1b`&;@0g8>EEE{`X)-WOJrXb~h)1Il8rnm1a*v%<2#6)`xLi9BgHm!gxL9a|wx`tHHq4=P1Mpibc$F0&fyWwQPBTfT8_ji$ac|1E2Mov4nPJpbF?6<PH$A2>SI55O=Xt>HFfeIzPn-l|Wh_A2;(|ng~kN=C7mlz*^Gfq*3(19?Q+iDDXrQHSF{Ltj~re<HZsL!BQ{|!_XtA2i2+?9aOPYbo*+1w{s!|qPA3)b;MbjxzKZ4Vx`2!a#BcV2kgOr$v^y5qBE)-dVD<&y}^DBz4!UQaR~$Qi-!&nseP{t+K!8*Mm^@kAyTt5wYq2N62*&AC)7>CH^o8p!v|5*3LTyg@Dga>jz_op(sqWX6ROPr?zL@s=3`6jD+WIgMT;89DD=q`<+)MA9k~2plxLUOFDX9s>}aAsLmcy$-~`dD|0s>;fhM{Cvq$%`ZcP7-b%L<|e9Fyk%Wr&Ec9jnL9+Ej(fj76@vdXNRy06hYM)xyGCiq};zX|s5hkM&(2nj;Ixob}qJf`S(_S_mUSyv&@4DlEi?u+B^6^lQ0?i_J!tZEu=o8Ijh6HRUG*+L=Wc3{o#l(O~43b1-o_#iRjg_C2w1f`ygj@sq`BWiX>UAkz)F2^#;Y@3Q)mD7`X!O<u0QHN}%3p(*>8&|L=+C_1CkK5XGnVV>LCeHSx+McVyuMlIe{$Q!$-%hvyPK;LtJVzfo;J)xp0Q<K<n#%u`{#)C##H)4og*p277{29W?h0dhf;-)Lhzux^N^R&}T@c?Tv(Bn}_?w6st>=eO3++WN&<i+A7(t^GcQUcNu1riBEg!rI8!S_+3O!upaceOgk}=oK)KcLdN5WH_Hl0NMI__*2Tk4sM=$*!(e8i(HfHN%0Qt6OEMj1`4`*Vt39i_iaff=^?F8$~`3$t?Ili=(~Nx@rbpEe9=RQ<8RykqOXjMeA4uBuCXnR`KqUxed1q3X*cd3hx|Kez1bTR*H45%=s7Ziy!VKO{iZv$l7cVR`fp=AvSY5E6_j)5eRY-<vQ-zB@7Wvhf7t4{ldnW}3H$!4)R}_lL4VH{>5Fa6tEj@ccN#&YKRY?{UVN(bBMX=2hn5UF5WboiJ^;cP{9Rzaa1djs#5e-xAYtO~IV(SDzhSfE*g8yNA#$@1A}SN%hR6)<*$l64ER}Uszdh%QL;i@1W^tJ7XhK_MerwX2@1ojLq<Xz_Yt(OEfIK>Sg_Jis<;l#Q8$vY~CYf6=@NNc^2BysE41P#IyX`6NarPjygt$vy-(%g_`q4ZZU^|f8c>8Hg|`oE!~&9#>K4ZchP3*>uCC2<ZPb8=&c*VdC;=hk~bu?EQpU{wHoQz{x;qTxMw*dJC3MBvqWel<`!B*Rd~*}dh{bW*P_93U-^4Xw^UYmf@>M?_4VRw#Eb&!T!G`+B?_@!;fu{CB&s8muOg|yb0x?bkj#GN({~ja8+o^1FnbKrrg|`VEUbst2<xOCBJ}ohBVv+aQ4J<ojf}$M3RP$ub36-+rqlxiNn@FfkNJTZG*QYMmueU8nU>`DfN_f+G4n|}F7iA90d2K-%Y~PpSAktdl5xDJkD*`o+0l?+f>JHknooSAMIACQN0u}tR}b}x81VW>kT+P~07Y8RNla*&ZvZn7*Dl?A`(KRmM>rarj%ray&UjEDmM%mrN?l#%FM-{N#JzW-K+R29f|3vB7ruoP`wmQ5yXoKEO2CGhXm(og<|v8NSU8VU4R_lW!dpiG;PcL#Sv-Xoy*0ez*D&7sv;{!aoM7N}W4s11Btr-LfIe5+kf3Z0+E+yNLDKvV2V=mm;KMwC%XNa@P>p{JDBOxmngoWfp~_LCV$A_V)6pg8$<2OZ$cWZ(MgF|~ftLdGCW3hs7CU>O2^rV%nV>R(vHnk}(;Z7rR;<G8PIY&#`aH6>ADF3_N#N^FB-E1Q@H1onsF&<p_rM3n6Z;_lUSP#R-f{quGd&n`E^+hmA+6RTP~dkIe%PCpU{(UxGvXb%?KT2voS*+!pTjt=&!8Q=$5`Vf=vE-HgNP+)L4OZn-89bkiCLqV9uW%8_xktVSxH-u<cRY@2YgLW*mJ|2B}8@YR@#HfYzvpZ(!wq7+Cxdx)h||R`wwy2UjG0BZ>(Fwx)7ivSUWU;26!Wgp9tuU^1p4|PQ#uldN9RKBdS%f|5=yBa*w{C#e>tjEOf-$60%J984Kkr!_Hx0-T?f6`EnfkeV-S0AYtMML$cTNs~K<lyV7bE>0DVvhp;=lcQug6q!R8z&5O}zzLxvFnMpE0NE_0OEsHEW$dW!0AveF7vck62KM7EXgco1Z9;UY)2gU9Wequ5=2kL6g`XvN7qvZQPiorn;&MdCpYm6N;`Ua_9*yQt?*gBD1TUK#g&^BI*P-8WPhYc5Rl%8-*3J|TFb7EmxlqW+P20DYgp~AH;1yt6+))bs=<gVSvwNma0jAj8&fBRkZm@yQqv}C%aAZziBdF9gw2uvzHxxz9(-<f#RWDy!O)_%VF?dKl{j}cfk-r2~Y-LBmCjV|tAMF2q^HC9fwF#nOZ8*A3N`#Ik^QKz-{rCx!U;^*F)F}%lYJg#xLVhYvOcpTotdz7Zad&Hh*>|%d!dCN2n@P04W{$5iQVL07cs$eVK#QD9_?taBep!C>ZEH8UYjxg{61tiwR4*W${cG_tIUj5@{FurbQqE?<S7#=#Mb-a(j4q)8G3ckAiidSFJ7C=wR--~C5G@X1#D}V@}NUNMOKMLY>{cIE3j4N+mz6qMHWJL$H;IFVGERg_qx~eV^c{<J7e-x<ws9L>B4aby=3K5nHPrxxQn+nfRCMjh~Y4Uq*SE%;_0Kf_W9FG8v0IvWF+QWhZ$?AjMr|*<eLRMX0_NWndOR4H}AyoOk{eSiKd70T~lr3ZLn-3kTPLA*DtEQ6s!HbV+f<%FWh%iCCLucMy*Y}?@?*9Dm<#liO-WMV7R2gSKNBP=kcbv0h<k|ZeMt+Aa;XjgV>+6ZZTC8nl;zT~;_$2d3*&`mSY6-Jt-^aXi{kD&w6Ttd$#)eUSI&VC9Q(QP{sD_YT_^m2gMmgW-+jaK2`s}|5LvVHbBg1zY=X0s;40(F=huTw0jq>9<w@T=w=m)SJBp?t}BOKk%uCagL%9S$4pVIZ`#-8&Z&e%P7J~*X9=(FQP$PM3lGC!%rJ3;ZaPW6uPN&g60`=5mTyvkEoLhoMrN=%xX%mXTNnYT?o`Fb1g1D9($w`6m`erRlNQl}FmoLrU4DkMnn!Ws*L@wag~%ifom{c)<R>pEC+ZXHv(xU<!@dcADLE*vY9OvGVqIat<-2y5Y7R99n@my+O;ai~%TBC8j-V+~TNl$1v*U}PeY;!+l;fsyS=3F)0U0Ca~<g<^H2Ox=>(NGs^D4Aa;U5aC2NRh5)9H$ggGT#y(*=JLajDy5YD6H1QGaT_|z*&1BO3CC>(s-c8}xNLBIu4dqx^*(wV$P_ewOpsA%Dk5ecW!Z<tmhdEdw0~Qpk$c9lbE0;12)WgCX0#tKGmkQ6;j)vfZ`4?<mk!sTyPlOfRK}j@WD^2<y1^7EM4(U+CW(g9NXAIU##8eYK4;&$=WYbWVHv`L=<0mC?kTo{lKRzV*18{rA{KF+U)PNSWE@x0y^_r#+vm~}Fwk|J$n*Fb2?)Gjg}l78D>g$jB9fFODYOQ!=5hn>AigWaovR1szAepTntP%2?_q=prH@xeb`gmU#(%Hnpd=8uMkj2>6yn1o3N2*$YdTmwcw`^LcK2K;?4^4+d$-9f-xRlQD8GX~L2^1p*s|<xl%sgE5HRmKMhe7-4$u)wmK={7s@(qt6CX%DcH=*SH7vF`nSQY#PN+NERER7+TqLG==$J-h#-;r4R6t{_9ciZ><EO&5%O1yTNF#SE7z?J0;^%7>ktW@V?1+xnMYqMnRA?8*q8*H+-;M3f8$QSKP+X*~R>dln`M1l`r34P{rC0?mh4$)@K%2GV<eS$anuL}Z!{HA+skjCJCymKs)PjM~<Z7oq+oXSu({=e*a|Z;?T&{r1R{UWGs?XCdycE}x(gzIb<_3$PO=)}BDZ8B+2ZD@ams%<CU@nQ!5>y$0M~S{SV%y{3y6Nqm5lK%pMx>Y)3bh9f2p{R#KG-oJ!%NBMi7@B3n?83mvowwwTu$Dl4G}pL5lK;$!aAsNV)JO&nArFjkDl*+Jl$ipUi%#2L%yk)!aINZ1lsk5YFp}jH_CE=B-@nD4KzA_4T;5jk=wY$GdgXlP-OzCBFQ~dYroGE=%-4{EzPL_qN`2l=P;C9oD`6kDU9i>j)P}-4>$n!?b{yndh68hAk)k6l*Q2I)0tY_s}LC&`=AdSObGmrLJ#_mjM80B08$~ZUoe*=$qla%8|9F~==dKsylVoA^7Y12=QEXLNcTkMgW~6RqTkVXUcJabiE3mhwV~G^-7WNlGn6s-H*q8&+1#C?0W@C#P#$$t2p7#0+&{HN>xHs<lVM}Zo)(n4jkclWh3#vMNs@pH9msqQ6Bo&lqSxKixTQ?;1p*u~#^7<$IekLlzm6{VU}y(7^yfjCM#`oulAt#kdVFeu73Kxi{<F#bIgJuy)lu1t-{wS_`-J<5Ke>R9CN%N?IT+<t8C8P4$*Z^}>joY>Gk0J^Djqi=hQ_zPGY##8>FbTJq>G%F6z%T0O{z@Gz={R(8=zy9GSVD;aOW_g^Fq#Ij@X37>Uf9e_C*M&&rv!y232)uVafugB;W<JMge3=0cT=Wf?((pu5aP+)d~z=pyn=i1fiMO8h{|+R(dsM2@p<xgqvQ(FOSxFdb}4Y9>%McTQ*e(=Tjtg<N!+MIo{sEaW<b96#>(oKN3}Pk2$4q)PmI`S@L_aG0S_8MWOX?y5e5XB!wZ~e`dcp$hh2-h#By5f55Q|H=g02T|{{WU@tF+7a$Xe8Im`ZY1D}iS|G_>U1&GCVu<h5c6tDX5;Mf2n8=m__bDy~`2c1={`U-_c8#7XBi&R6U&FO!*$3Sdn1NOF|09bVqKdvtJY(t=e+^OjuA#W8npL|IM(0(w_U>BaE&qp~#K_RV$h?LvULWKL)aBP1WvRNAm?fqX!c1f9?c6IQ4ChO`9lHL15+Ob?T|!k7Vs<6m#H8>*(1JS5uW7&v4fj}Q3biE$_$vZgs*zq*%45~Ig}5P(;J!T5<igJPc`?&;9l6W|3R-c8HP{z%j15p45s@Hw7NMHL0n6ez9z$_pw1^dMP<=NQa2Zm6rN2twXm92F4Mt8{iI;=qwDZ?&l)Hr1@pV`K3JlBOl!A|*%h_~ouNo9sQHYUCq@PVlElBHzy8O6vgu;c>_jKGS_E0^hDv+hE*H5D8c2&5cLKqMe3VwR0>8f1L(4|No!fXh%iYJW!x`EEv*gEPNG5Vu3Iis-)w}~jpdFw3+Xz03x&QPwUI(S#<f4QdJiSkTY-DnvH90=_cFDuIWh7}DOi=vZ(q2csVRcC{gmy&q?xey-$rGon_U40qt%k8w<avw~6zlUi+9CR@;#Ubc$5*=;~etDvhIWmUwt0r?BI#1Z^_j;3=54KF=_vaSn*u=SZv_Y&sVfo?=nIhn73WBYSfRO|}DFgO>dE){<3WRaD`A92C@+cfNoH$f+Ha<DSNDkk4GRd)P*Am@c9c;PG7l_L|7TA~pW^nNqlO~N5D`n8>2S`)=6a)$kz`TCgx3p^Vp9@w})w33d7a)p1AWyjuIkZo?-%TG9GQb;w3cUKqY{K#D*QT*YpLfcn6O~+h#VA3ddTs>J79vHFCe-1~?GHQ;ffsJEVw9^y=Zi+LBud1#l~fCqXzE_)C#06RIF54rP@qpj5UB7HC?Lkz%PmAIs*UqvA#!hW3oB2!mAnyN*L@tiC8_IygWSRbN{Ad*n4!Q(Cmu3Pf(_N4fY^V}RIsX{iXWeYOPFH!Dteo{#z^?RWFKv1J_5X;OD1fDQ5KNLN2%dpB(kI%)9ea{@O|C4Z0$?M-jrlwWLic%nE^cvo<{<LGJ(rn-}!9Tf!s~~m6UhCM1^VbZe0?=6@)xalk+o^qw-fvTrGE8uVHmsLA2N{YT-LW483{0oSuhnrI_%-IJ@2Kuz?Rpf55?BGkXlRFl>y|cnvi+cVsVyd44JTW&dD0XXa`D?k7h!xfIA%KxjVFOm)1v_rm{<FyR8?s)%NQi20cQ9Suqh2p`Cks?bg81JgM|IR#VM<@-GZ+S4cK#NtGce3Y6Bu(BFY9E`jrjl{gR*BWKF#7ec4!@&HtSrZY>i)E$eqE?)&<KtIW_7N~B@)Nya)~jfAxL&+E<!a)YYtlcEFc%!T2tBkl3*`52g$+e7H_9MTL}^2|smE7Q+7_|^#yMJSDHEEbaF|T%4ezsP(a<l9L6z(9hZrmk0lP0b%J!rXRhRi$L#3AOJ*G{o^+hIUaoRY52|4I@h89KdWZGs9W?C9l04ER6_8;_K*6255S`u5F?caW<rmdUSv|9+-w2Q^6klxxKmQpk)$~LuN-b!1hH3k}9s|2<9{QYpopI{E{bz0Mko(-{x%NGfWTao@KW<;JwCJy-ZlcxF&Em8x1sN}HcTP*s6hZ{Y1vw<ky_Aua;_LtNK^dQz%Z!78hl)qkkx{b0(A{!9D&<>HpXXBG1@?Co{1N8i%aqJpeB-pi%PyJ)VyZw?R-6&$z&KiEMp4ad%dG^L;IJlO|WtW6ou;oTD-jK}rnQ=LJC7|-LrPm)}cEc%?Y(no5IBTv3n}?>_5*CN6SlcMKcZ?N9ce<9ifGZCj(3?q9g>o3JySazTsBQfC#y=y)E(wu`yh@sAP6a{Gg5O40tt)y$`vl$`?aMN%KiNj*cLj<1epy!kTyaoO3XYmvI?sw&a*R?5H)ttIin=pMAIyP94Yee5)k|bLopt(A(`AP@8=v}{T8hdP<pWju^kXyyUHl3alJl1XO9lu2viH0a-?V||{ul3nr5w*Hq}EClWuw$LE=i6#-{~{|BRVq2ZHq{n@M-Qkstk!3!LZ1Q$c@a_F-`|MPA|%aQ1*bL1G`zB>4c>3j?q4b7Q|XFnS~SQ@a#(mA@1Z*&?jLkPm2?SM?NPAch}RLs93}a;<TOvEa-K&zAL>R+of-uow|Y{x=U}+WCne6g3$J^JlgjYU;apdKKwFVmYOB>hG|i0TNOc=RmE^l?ZHBlBksrD=p(0)9@DSn%bF!K*xmeW-OmQpb$C~O_uCZ{v9%=%MFh>ed2s_N#V0};Sk7|c5;plaA;jR;cLney_q;RCPp&RkdyS>Cq`;x@l+RI7<hUr&Y$0k;iKw-fayZZ2N~sqfzvFLM5RR&I+hXHy33gR+$h)3*$`4#iZsVp77H2gz3s$Ql3!aNgqb^+RqTYj$!bz|w8O0hh<g!%U84Ji&F5BTh;Wj}=qXSnkyG%IExX@TNFg9<BgM!7q@Dqg=Z0hU!lBKyPFOhL>Z@yns$sjWW`VPVhT2S12q6}Ny8237Pnt`mznTUqo06vaD*@nt3!vZF3;+Z?7Q__-Qf8%6|h%TN6EaDIhj`fHx9#mf);QJ~(BfSIhPu7#T$u28Us)g8(H!mLcheP%c92G{X%T0w>gFJ6D;p(q&a*HP?pu*5}Iu+wtMxDd~n)7}7<713MjCdCvLWq8Z&FB9y<@F7NiE9NaLDFxzrB6nG%oi~~`ZD_Re!P<2YCM86^fOmngzuCzwva`!DKGN`X5$B37z8x6;07v^9n!s?IAPWYvQXgVZ9}Bt_VLfdKQtJ>dWT48?`cA$Bm5eBPOpG&`Gv&73X2f@a{D@ho=T9ty5&%Y+6=Fp3i7Ud0Yg*$!H1ftyar=Rr(B2bJjsK3>nS$`K!Ap}m)_p)-hM{Gj(tJ>(1oDCo|I8>%)t4EdbV2uhnT$ZHCCIxXeenY8Z!E1Yf*(M=P79W3sZSmeSipyRAEPAa2-uW3}JThG<YDy+BebYXE(-?{IV*PX`z7e{8xXo1YS?WPXqFX24F&Bw&&}~vq?3reN~OVjv?ieWsL9)zX2*2kj9r8w0_ktSr8Ph)hRIM%ce)U+bpA+zvK?$UMHR=q|m6d7&{%BB-Dhs7|`bqBw92K7&;*kbgnd-HUYWj>z-@j47>4&tAg4<Uzf~HjP0s{K)6Rf|G~}^vo$s`)oiQh!lVfkR)s|<#_=r-r4AJg@6X;<?2DkFb=iSv+|^WK4ulcvgY?RfW~cIDVp(?REYa$)px2#gn4aXY6;x<rhU2UbZ;m?MPrGGp=K)d~dI$`R6xi*GNf%l`HPslFsn+B-%(GAL<9}VzSs3zpcT%O+qVh21k2U43#A3xzjL$p!@_g9sd^!g2+llm@<-2cL+;wLrFkAK>hLnMeE_?~WC4dTmm{T&CVzNCo_Uc<EXX2`SCRFTKWzj2X9?&M?TQ=!R?)^L+oZkbehPZ+&K#C!KVJ>?e9=WEjqTg@oaqu!JD4S^x(zPztOs?tA(DrqpU_nKp{~%*V6d=<5WVcMDUA4F~8z!R`Kr%E(MzO=eK_b{_pia+pW>f|4jFKSb3Uj%Tj4j$ti&_W`vm>8Iomyk)Vb$#))UkzyqQ7NS3Gc4-O!G070)|fM8DMGt7ZCe1nr5j|N0AFc;X1hoW7%O+Vg|urV_=k`Vw?y)V)W6t6zJ>B!RPM9XQyHRQpjW%Tm^VdAciv5BXYT^g4!$m7=d(&Oi6LU_%-$l0%PPJNg10W&VO9Pk%cBg%p~8O_LMxfJ4_>t{B_f%xQWMEHgM~di*~qbacBTn_<Jh^@t9YLPTqd=(5*fISycrSJoN)wC*?Iqz;1}B4QPAjOXJ+FZVp}Y%TFFmk_Wvn*cYX3&)Nf8=>KXbeVzh)kyVYXn)4n3tV|_RcJE9wBY%@bM48j>uPBNFT*bLR12qF#1CX61J5Th(7nxL-C`B0$3*uov68{p>Lb?T=)JdIiG#*gE2csk)5{Y;q5*fi|!DEBQwA5~;^Wjmch_DL>lJMX`<iZmn@-WXEz0Ibt*hN*SZ9>7eOLb9MQ@YDeG@Qo1&2ZEuRlr=GxVbD+ccj6VLv7!fH5PqWS<qD)iErt1!g|p!eZtF%C~*P9L{%$?gMF53brWT|8DmJTz^Kr;`o#+trkhB&(9NlC+J(fmVj3IkI<+H$qELr6HYg(s<+F77MnB(GQ26-RUGVjLj$ONd5))1Js2tU&lT@_=;fU`*qy>>80N7kAT<WDUhhw3#vt#CE>87i&AoI8Ycl5DNx*=^xo8cl7BNCfsE)tVbBoc{4A{Zc8L?R(I!^L(iOr4I#gg5lQDA4UaF*y?yldp6(D3c|+B66T3oJ@_xjFSl^K5|=R@OCQ!AJEXX1!e{wkKI<pcG=7zpumn3lYT&?>AX{Xd=D`CoS^ajzi*@f6PU1wSnv^WDzGpD*>nI9z_Q_NP~Ibf1TYsW-&+qG@C#>;tpJaY4)v!2yEkA?pyHv+*T&-@e|KznG@N35-O)pE0SYjiXn;(G1BMC}1;{)MgkZYEt#C2nEs=MCiwPG~$D{Kz_68X=fa7C{@;%L5=7bx93@*qQpF<TaK!)yfx&k~DPLxfV0u$b+Zcg_?un~!lQ6z$)0U1mX*o<B`jPr4Xk|l+)pL0)-@cE=~{(H=jMj9D@$N10Cr+oQOe@f>Unf7EEpPh2Q!)_QU?C%KYliwcWN9VvK?S5uTC;jIxVbjU4eNrl6d=I`Cn<;y@Y#QJDh8>CY<BZQ4vXuP#A4hgLn{s<c$#Wx*Hv4l(<G0iK?@y!qV+`nHrjRP3f}+BN`aFsp{qy~(l%h>Lv%mhwOr5?B(MLZT`&;_Mo*$?4H+^S!*zXOeoK$Y4l${|)-<vbGWC|mMkeeH`vGm2~ma^lF9-9N(*)jGvWl5Pz$p0jNJ8j4>8=FkM`MW8*l-~aGA9PNnPNV<#<8FTUju;Pb$^1^c-<*=tW~R*UJ^hl;Z~s4{5045K6d<?>)ltwsqX~8c(zDO}ZGtKI(&WN+ft>c{^VUoqwfkT*yA5pu4c8cQdl2%A4!X(gV08YVHCwJj`tKXk2VM45YVDexhf;nGscJ*WYn#ZP*e^QDs@ov*L24aFo+|obWVfI<I3t9y;%U4c8yDv&BML?1wS!7yX*5%`SSIJ;JVsY+=_9dTHJ^_5ttBWX=3-O)u(Zj<<Yk2Y+|({c?^|SvpD^~^p00Ts<d6HYK`ABeNxSflS5DvH+t##g#3HgI-u4{imXAhF{_p#K@$_kere%X-;V91r11E$+JLV(1_G(Wf`TxPz*a1W8NzdZ&4GyX!D(E1ZFLpqg%F3PlbHR_*lB~+I>iYD@;*aEmxjq$#*Im`03L|tCe`-${3Fo8g%CvfH#kNqR5rmXVjvb%lbKWUmq#ij+XP*0!pZ|OlQYh(8@9*yK$5h7Vp7Ot^|NJQ7qYuKLkVg^7A7Rs;JYyxk!^jWPb{QZ4&j@wrIT?EVCpAcuNt>uOaW0DlJ#AxDYx_V=CLNK%co*k2Z)A|Fg?hWZlVu_~4C;r7Yp=_qCidSgti~5BhK7f(-?j9%#Rn;;9$e4FY1EauEQ^BeU9B!`HeB6c@WDnOA5;C1+T(f5-bXKFn3ymx0wS7er$5A`TF&PYE=avVSbJ~1SV63T2xQB0K-CWuU~s|4whFN!5tnaU=XHxZTg|OWU6R(1t&NnG*W_Sk<rfIW<JK}@qWIy0aJItu7l;Egd4oWp$w8oxa383$+dVgKQxD}G<psKaYOkQon|t5n3sTrkxT3R}&U#lo7GQfT)1l&DaeDNcshtfdORby@ST7U?mko`w;Q7F3G}&luH=@$PY6rtKI<P_Yd_q1Nw*w&X?HrrVofJ!GJ+J9;GDnJNnxwEvGVdWGgMqQn;k5d3p-m<bh*T;v)k&n{scvGyz`{x+C|SV!Ybx@R(%?OQExB0oqJ%7wFhA$#A{VqLSrXw05b7Pq6~x1B%}m_H%7id3jE+#-)-qO<32jFxGWpOV80-M34`w+`(`AZ|x~P-0AR(Ka({X!|_D&tGP5HbVY)9ix__w>^2BMH=L6#~4QG~7<5>@KtA*m5f*6vUB4L^;mE7abL^!@X1R|uqnR%NkR;!c(q!}A42uscj1+@UKBCZT<0kuX+9Ss(#Xv8q-GQ&m<dQ(-FX5?Le(R6CYXFIUwrk%UWYwzk1aQ(=eg4$B>44T1FY4qfg+_aIbtYlJX06zTwS*Nr+Q!BCS3!!`<q0>V@v3`;@MsLKKgRXvt`Tp&tBu_1~DQAnZ?W`YSOYat446<H_|^s|Akw|y3ZK0ts#m8unD&#GAb#@py#RkJQk`b_wNFn+a|`%EKu9NEZ@VD(r~c|;W?;>$kIR7u8yqOtRh%LN1iHPDliR2v6}zOL#lwrWFUAXs(XvW;is@l2d-8?}+L2rEc^D-l55z!_nbx}i{qT@fA+<(NM#t0roD&$6j)np?9CyD&`?g{aKR{=2d=%DP&I!}PA*_B!vO^GGn%tAeRRMS+6#L4krLnl21V!$qOlVLOP2nX76tQ+s@Ervd;nm4tc^JF%>u=8?$eh|R36uC@s3!z2<_uC0hFn#odO4O{G5?Bl|!>S?Wl3aaJ7Qo(dpjj}$h4~i9QWig}*)|!P39@TswA0H6Q!xg$P>lVjlO_Y&=fk9Oo>gV%mRlPv4t4S<T$WbJmQ8i?$wI<F-#Zjh9NZ(n~|2I3YU7deUtL#-!6K&<HKvoo557nk(HL6yd(R-K?p^7jfR2m{Y*DjY^8|rFQx@e)e_jS#Puow|mLxid6X8Kf=ZB)!uyp5_b@7vl;-KF$Nj*H#Tee5<E%u=91saU&r`#tA+oLt6l&U~;-{ot*lTr4haMT+K~Cc<?%=UGV;+FngZW6QHp9~R5R&$8jK>AfT5stH{?;s}BJ%$sG+0@1F_baiZNl546L=jvK4YvALRSLH|>rqpnjELisG_|Kb0=KYm#9ah&1BhB6}-Jkw@6_X032BEjbKKn^$i(^$ab(TvSvtw#?aNtn2y<8?L3jCI_t3j&rJ?SK$Yb4u!+vAy&$&(p<XM1<4aPX!icDnDH#`Osa_U{)bPZ$5Xs@LAuXRE{x+Rv9RqhZ%%GUD_HlQ{mM)A#M4e8oQ*x1Vyd_`S^`6rH}Smeh#yR18kQi5Xa>O1l%<VjUk6r;`a$SOudd?5Ikr&e?p?W{c~w&0{;bP?tvsA)8L!w9RJJe5(cfNVO#qS6#{kY+~DUBAd-Lq7xu^wCXk*&11rA+C(DKQmCwD%CfAkWutjABy43FWo^rNM-xX4kvu}@;k^-MS=@^k?1JvpQ3OBt*qyMU`LqlacBPi-fXo>|X)jt_hvHzN{5LjnFf0SvW)DVukT^2zebPi^SIsmY85tNDQ>`96)&pgMg(ssjC-(#PCbc!q#%2*sBlFJOgj&h6EXzh0EcmJwF>UI#x!TkaQ=_c*u}JDi!xYVi<~XVtsH&M1EI^Qefx*IriVF)C!-R^Yq)FSnn{R9KyIY%@DD>MNtd!_^kvC8%gJMXJ`;j-+VY9WFDqPx4BtzdCsI#ysH-sK9%aKKu#*&soqT&IBYdJV7NhOi+Ki0?)Hgbk%{o{$-{q(?Tnm(0}X_|ggqH~z0se(f62O$Q<HrI>?u0mA`Lh_!t){QnHHrkWbqbz8(o7elM&(+8g=egW?_e0Y*-32dbZrk><9%V^T5~fj~2mzQ>O!Y%W^I+Pgwa`^V6$KHhLKqmWMV@sOlY|pN2{zb3zDIv>Hp|xE(J8Ar!@e3vKV*L?&i0(f$2g2+4We&D{&>~EO_l~NawBBNR`iN$hTa>8iJf*kc@wWY>>PQ*8-)^(#@U=sNn4`3Cz#InKsvJ3uYH@7-DPYEr+7&x+i^nYWKOt}AFO~cuEUP=z4_WdrIT4PA9r|EP_$nSZgf1)Cwr`kc8iBnuFoiY{<hqQ6BQf11A{DC+-B1-lEdr;N7)d-GW7s^@IWM5sX@t;HA*&RjXMnyVS3sR(O&E;a(P~jpf%!Z?-15XReMx|%Ove;S9=m3j6da7vFU-V=WWn<@O4M{E;{Dwala5!Gqsb+RE{*Yrunei1`R4c?2PQ<qDCfBOH<eO5gSC@Mjird#0Y}LwhCb_wsuGzS;MjvP+sM^)^k-))vVSmk%wyL(w38XWHlRYI8CBlst>zirHDxa+0V9GGtFkiiEJdof~cMCa2OgIhs{QAlWAli6&WZ%2pLr>twRjj)?i2!Ga^yO5ej9T4jbywoNGgtaWp9EQgB!StRSf5*V!!^0RRB{0MkGK92^qJB=T@H7z&akPxL)>VhPj=&?MA2A&^2qM4=2b%s68}0SpLWAOQdXpJ>?Wuqj#<a}P{Kz#+ftx9^WNdjenY0xtiRcv@iok=?V++s|tYu?ne!CP87RACMMnsNP$Eg))91P0U~QpYseU6W+@o)a;{G-j6o{)9CC7nqN84NrEw~E4HW#24U%LM#L;|vQx1Bect#oI^#-|3yE%M&o-=}){t-BZ0SbINQaiA{VxGe=-cO68Y9^rfARy(;P*f&7YW)CE;39^R(D@jTp7dn#je8_Of5iTIi%3qzyw}~$ydarN=S3lS1JL$2<>QP+M7P=F)kL>quf>ItutYS=}9;kvr-%46T<_O_d~WyX~!J2svS~k(|-zdMS$cKXZ^gL(5kB9F|&`YFG?c}J&dQpScg3f=!hXlpj=dQOEwOawl>h+6@T2g$&J|B-_vnKP8Jt>c`0ze0+Ul!Uuz`o6hH|vS72UE@?MUb7|}l+!5>^3?#&12G2+nSB>bk-s}9MojG|8Vh$Ue*EAAx4q{mcFY`sV34Bm!|%PG!L)nEv{3^74o6&Jquk?IPRV=`eReMCZeuT~sLfT2!-wNiB^e%i8k<AqudK$v0Wg9p3HY3X%}Or_tCrE)^J%99XIBxh7Q<Nm$Qk_oWG$&)t?y#6Z+{{@$5Gkg$Q;5{n*>e8zy*MD@yZm<#p7Ks|YqH*Do3_lIjMIYia8(2c_WIk6)H~b=os2eO+th0_X1!k6mJj-r7Cn76Qm}->^w{caza&eSe9l(<~>X6HgVnFT!nl5fLEuOaBK}T&|<dcXQF|w*<&ID&`rt+i@cbq*`ir#m00@MJ;Aqx-Vhz=bKFgSdcnzy{9)N=l#y0La;AzDA(P#>*W`ifXkihHC7h{yA>w1#wCPVwV%KGHc6WGljyt(VUd<x68~zxGPlmZ=e3ZXnGSMbQ_jdRsmcZxbF01s2aNk(9}??T<+@n}E*~$pexXC+t%_u6BuV%i{X<vA}yHed;%ZJQcclD5sWgB<Fn39h*;w9m@qA>xp+j9em67hgWiIO=yh+KnNSAHMUfT6tn?4trGnYZ!DMKtm@=Lh%gAkj|e(sED;NfpPa$o#d$_w0DJvY1c10yz#2bdvDjiEpa>ZAu!L;1j=`8J&@w$S>a5hlK%8NzbKG9IT$p{LIuCa(EbB|XY<}q>8ZGdVYZ-J@%V5C%S$w6{ArKPf4}z&ALf8|K1iiT+t4sV7%HYvfkSzrV-yqO+n3LIAAW<jx5KhhsXh!^%f8#0O=LQ#V(`TG|zVRK1(g%gVPH6TVEkY6M&G#N`P0>-!di-dgG*zD+Eue%}f4#y-Hw+TBGKvF#uPEIv<C~nHWle!KhS^pnRjeI>09?J#eQ$c^uaCgq#+-zx?ot?Nk&PV0q2E^nWy-={*S0=8mHY;cW8CMUvyQPYw%ZPq2wx2$gL;^X3q#{?d~xB*kMNDRE4Ro?<kvhL_bPlF6(!E&8$(*Iz(*@K`YqXYz8*R!u$@2hNFPYuafX)_(8&er75R=)?^arMAWra7V-d%AQn;^{JOO3`l8|C<rDiEiu|tIuSWl$v8rwR|17#jgeDne$FpiqY0&aV{T{?}R`pNH?>->iEmErxX@OYuziT~ZIdvPhh+0N@t`F9pxwx|j!1m)G}3gh`co3SGWnmn%_N3{v?f?7~R7qKDlS0r^3OyFh-HO{ZtUf0au*`+NVl)Rh$;0=p1S*<3M^mW_+r8~sD1ontK8;iqZ-XsOdQBikSraG1LDA;}jaErFcD!27E%<Hn0Tc4x~%ZOE2-t2CC<N;sl9bg%I>|m%nN0)LUV-;Shd5urD1+6F`jlv4553_J_q08uJytFF3Yrg$;o*FAI;oRdtSgw07=~C3+L0Y<kJQ;_8a=k(J<{;xo6aytv-iok&0(ndl?~9zmL-6xD`q*C@&FHSui_2))t5+r<QQHgm6;p{-zyvg~4QkGSh0Ot%{*Oa5s=*MIG|#@_d>G|7k)a~D6MEk~tP)`R3lT&?-(rHnXima#z-3yp)B#w)O%Z=Uf$M~QiMxUQOOKSJs~!+y&&Ye=&@F;IeG`4ZjJBPR3H6&-e+GtV$(iNjJ1<xV17tjREsx_0sJo?o>UIz5zQ)xQ1S{8#y(b{J{Xp>g3cy|>za;W8Fn^3Q9OxPZ7IbQI%Ba-A>CibVEFX6aVAxu1WhzySo<Y0`G>@k+U{Oa)p+s9lzNOD{!^Dj>E6`WwkQ#A6|A#m={+x+0jlX6;2GG+pHGRk#mFL1;zNM+O_%x3Tul2C4e-{>=jWv@<#pRFfwtTpKT6hhf>^QbjuR?+aq4O_~%qvNcFTC1^_NNA@m4^*pf75)74+Q!mnx_GIs)arx<Xt@+#65iBv_y+~SWwVVOt@0*V>{;<M_7#&%OaV!_b7;rggBDHKMJrCnD6&!Z$h8nJsm<L4GjIbZ|&9D>0jpDBVv3F!(v11FP5)}sK}{JQ(w1t{P}6OnHKl+Yc09}i2cUSS5%|aAo6FAJp}^;!AwsMeDq}6_6otF<4-WVjcbv*dMLjiImm7wG2cwUI-tVtBfZFhi=2_~d+dqZ71zVsSjU}FqXIi=((fd5K6_&};tKB*?yL;}nOiv~0p+h@5&-9XB@`59FWL%Y-6Z&Z?E|COY{DeL>+u8*gjTtCqMy4{lfY*BD`#Zs{~2Im3wPcm3MW^gglAX+LHNb)hK%%b(hjaY9sdK`7c`han(dkF{YA3P@?(LGKN_wE0<Y1ig+*284Ma|Kd>Z7;ClTW?kgG{h=r(HvJ`40XvMH%+U7Y8t99_hX*8->z#|aeJt|BDW)TDJ$>%_O-fhfdCh)O5R$U1bpR~D>wv{yHfhqucGs_`i8rrd#T+ft|z`B=LzZLF0xCT>7J!I*Dyy*a053NrFn@c$-DMp}m1z*<aKt1-rKM{y-)Wm-to(EBYl^P`J~V958$>0Xo-kdCaJXR%FWp6`#c$ja+QYHkdA+Vr_0=ylJ)>)Ye@Em&o>wMbKfb2!VM`}VFXmyBr?gg#0U6nSzd7KiW^&;62E6_jgKA*O@j+b_&w#JNP`w)tqK`ZMy*z8dbP5V(-C<J3!`48(zr_Zxi%E|xV>CYl$Oz|e96RR$VWE~Ku3@$BCF5BK-p;Vwlyt!XnJA=g~HtBp!La#~hu$?XC026~#yRN$NzR-b7V_!^I<bzXkxgATNFuy!WozS-p>OkN6XXOD#n6CsNZu*|ycYHbU8-A%S2g{2NLn*1Mu7moQM7qR`d51N>Ncpsj^v-%QJW+}1xgY7D7V7B^7?PcTmwR~Z=&54QW(-a`}_NJy^O!%QfIEY<K2EcIC98^b#F+&W>^O+};;F>!SAQZ4ul_7>F!Vc)&V7yizzPb;UnFKGAGR8`0^k+)0H08}N-3qS5vId21N*W$wzo(F*w(|fk6uP}SV~m0hBLjQD(tImCZ*4+O$h#hioy!)uGSuPl-1o3h{8wbf1K)+3OQ#eAuwXSznLq8MTkq7jipn*hiPxKO{)7;&WD*&5HL)P)ZYlRBr8Y0%$lpf%d`xaDi4+8d1mppAe+8gP6I0=Y*y{#rC4+bx0pF2wZeTYZ_p_G_&px;@$HN9>&vgT5DE06qP4umt9yg2tKXL=$A!%${_^ir{yg|%@7S^cL9x0l5oZu2ZNEHL*j{}j<i#^8OY6zDI!_W@7#`RW@s=2~Ypn1G(Ezy}$&&O<H?_r)mF&@MeiDZV!v0dOeyaMAe!71e28$gnni)`x<o2}AFlieXp$d7$Op)L>ox#ZsvS35pRZz8>_vf{X?dvZ$PKB~J^wy>`=xUppMZMTt-xMI;EJDh_)EPD{sRGXrqhBF?*&dNO_oIO2^GCmo6Tn!sYs?Yd&!?k%XjTDZ|nY80q<Y!ekO4@{a2vZ+ZgysQg&Yabfh?+@`*HA!ifz<$6$_a$-weGQ9JE;R*7O{`N1Z{`*SR%85z+Z|Q>_|7V6>r5D`izY>GgJcy$ZV?2eAp7DJ`!v^;{!{^>jPAg>`CfllaMTer^|<ct7%?F?n(b0+<?UdilWyk{fIaEuO%AXz2ifmmPYQ4<9~dmc2+R!85IPi^f<(cn~B9!heojlxfJ)<<j%UprjBnR{0}6sfgHxAL`O^>XWcg7SYU|U=1V&=0mcHaq>FUE%y(D631K`^cAkyO&pVKdC=GM+1wVA3#M*~Y2&UKzgjf#Y11?kwT+^o|k<|VS*GGx3++j%~HMf$A#MD|nvBlO`9;?D#Ww*rsFA<P0d1;N*2|p_JQ|Xx=&-tQs_g_VA9mjV3Y6Vykgs?t%0Ki|>-PTaMnVo%Q7rYmg*irIM!KP01KElC4_{~0KVv`mE_Iifo0P)WOBH9hwtiAqS1D?NdiNNP;xtlaK!^UdLr=|8;k82hA)%H&B7P}iSaOUzjXzib#c~X{i*t#Zg4_C?ob*=ZhvlszCj#zYt{tg-YhkKpYqj*-gqLk;NuL{lz%g>z)y#TCxj36n?nn$2grpoJ-(aL!sW%30iXbc`|Z<+9N#T3HAwgE}`mO_G%r}2xPo=xKRAX_1*E68zh_+M;sH<n3o1w*I~Zt&lnwYCqDGRt&P_UKQFmk_ynDA=-*R|dr`Yqho&Qv7uyw`m2Ll#k%u0T2cT6*{|9c6>wqVigsRq?|%Ty3FJvF4R((7zHmg(9gNYb@mfd(?9!;e${)O_~ip((CE##@)zvA@W<?Cwig&#?ie*h_y!viffWKVK%g{=Y&OwNW!=ak80lVgvM$XUqWDW)jC(9nmQ#+~^E`v4L)VLlxf=M!_(9i)fcqVARmD)ox4x^Ej)o(t`4XpNI|hw32Yx@dimFuO1m!L)S*70+NQeI=F)}neNdepAK}a1&r0F!P*w~R})->~X!aJ$l&#w%XvWn~wN-{;!=!CcT_!jbhTO=EIUB94T#+E|58c&wWsCElJdcZONNB4RdUCq&2`_s)PPHFL=t$dl7CD6c+3n=J(cQhXW-|wr$tOBs<DKQh1gC@eoTwz<JaTxi#cw-bFr00}(eDr{hl`Vnrv#Hc56G$vp!gz<2H!n}ZQHNl6kKD5Q?6H%DrWHt6g=&K{(UrGF{b7RG!x#@?U0Y@ieZAiC!883<7^SSDmoo_e6bszM?Mrd+5mRekjh}&5E=a4s*}MA`lNy5Vtf2`ciNE=qdzo9^rT%RsR_dXKcmKTM=2`AElm3Kv$j{n_>OWTmC0tK~KBR=<m3j}*JigD^`O2Li?#O`ahd;Mzi)ScPUgby$W64N?m~O4Glx$@qApFg55yGk==}pc`Kwiu(E=4vL1?Br<njP#sb*VS2(_QnRpDU_CDC5_wpjNH~iKdgU@G(~KsZ^|1tY})!Tup0AmMXlOgJMwLPwIq6<gk3m^Uz8KTA<GPt$1Di=w^yDlmE{#XtEQeC;MlS7_st^LI!y_M!*O%q7!7tdf<y_fBr@E+z7>gmzrjb%9&Q0GF?)+E2!S|kF)77EmSl2Slx`m*FTeNeY?H)>_O>~&;qLrWHJUbJlp$V5E59L#+jY}g!*~v`{|MnCs>9Hi$G)A=b}5Dp`eNSWqvOGa(tAvwqw5`Lo|?(+pYF$UVcHsx%eRor!GL{c}No>7N$3xCDb>1VH+r6lQPv~@Pbgfho)!Z4Eoza9b&XC;yXe|!R!!=1GY7}&i&&q+RnN4hF5J3y=R(oV3S(lq%<hm@w?RqW-l3VJ?OYV6|eu*o{81oBB&cD&+V3kXNN2qj-tGH9t(sn=y(|D=%f>0bL%X<KIp1kBgX~1ClYeL_Jr0DGxHWYCkJ=70A0=Da~Gaes4PVddqWAp+J=C+0;%6C2}LAVcqGAn`>EnW1GQ{x6rcEzR%^f(r9=xaQ&3<iW|*SOi+*Mh#Ss~znZO$8=S3~+S~umEqiSmBYa=X)0|1%kbxAuabcNr>A)0-%BoF&XGj1*2sHYXS_`?57uw!0CuZ=WBr4D|VkT3+8w4TD4^k`^{X3b7(L+}%G4)ZUWa7$^4w0aF+nH8yrl1ec_z`ub27pEPX#d2=u7h0)^s^)M<%tLd|mO4*Zshh*S{u)_Rcq^&0Oo?rm>lJ~-KgS{B-fx269ifaDfGssmdG<z^^`;o>A0aE%2~h`rFY8-nRqe{V8zR#nZlO{i!X^=x;c&fV%kSeQb2{838DwBw9BBBPWmgZT0b8lZ>vLbEL%uUrp;U}m8I>}Ku!#m&-Sw1WTT(Tpo4#=KiQ#9Qzc0~%iXpJBEu@Gn8&Jev<K<wG6}tw0Dh=3a;i>7-JBdp9UX~gf<JHX!B0O|#^|-q6pd5TM%{i3(>SXhT`vyErc5f4@k?NwZhqtLTzO~&ZePKI)kYkiAk{}=Nnc}m(AW{&@Im_^=_=Tk2Y(UM)44Vc*M(2S&O)By}M``wt#R}QDSK$-upY>ueQ>s)<Y~SDHP$28LW<`a!>}M<8BkI|-RFB{q1~{D#ZeqnnAcZ%A;=*c6UiWwBIfJQVFz<?G@EdDlfx0XeZ}0-!NFoLbsDFWR@R<d)DH6K*RTX!+pG|x-4(pVAcKGg9-&4PC)Cy0+1?&Z~N@JuqeG`J$fd;?`<f`>lXQ&VHHu+w__ZUve)RGP%Hw#c-)15;!<T+|e|6-$N@4aMGq=8K#Rn6zmvzGAvOs*Iw%`~&oh#5m)PY<^Hhiy<mpo&3BnP0j)k#~zanWN&>re$<MokF>$$tk2p&T)qrQlmxA_;CBXHxFd@>s5aQb(|&TbKhCicE3=osCxW?+fvr=ywp>a2CCBBxHuL&=3OZbdhnkj%`{=T3@C7<dc&zVG9qWW?OB~fVk$PyQ{gOJ7XMF0Fn~-aZrv1FM<Ny;BN$rAIXN`itiB-I9e6Y;Yeoo5^G!0lEv=<d4B!~_z_N~Pt92oPeZP4vG_($Ho=Y#mP#%~Orx$1RmVupeVV@El95c`UP{kC#f>L%9C~DDg+8QY5Twec^UD3Ui#khbnf`kjy^wR(tDWNsy&5Ko+k65=X!PeO4Q9^Kq!J7J~G=<IaZJBRSF;O$l`LC$O*;JSPMgp3_tUMA$V4{H6a15(ml$E94A^tT*$VUV#x&-!iPdC~{i38sRmJU<zr;ld<(J76x!ngO&nN`;Y49Q*Cx~>4(EafgW*KwDn9e0Ui^84oK*$kN@cUhVwu4=nn1Xq!nA&@yf+y!%EC9+dOb|gM@?dBisqSuVW<R&j8RGWKGfjhug(|tn|Eo=-8Tue4aNmMUmp`~!<!Ob)8mR58PgsIDc6%WYK=0i0t820Qdih{8@%53@2WFX2sCxT97RAwG8UrEP%N$duD0qajP4U61fPOr0`HM{u3R>a`T<_Bq{#!K2Jkd;Q^CYv|-V;qCoh5RF<=i&KWD!WP4Z{yWsH~)@mp2NF;D;06&z>EZK8?*B)1gG#8qNt*k;7ydW?#e{!BFrxVM1C$xGWV0t*w<kh3Wg?rQ!`>W8R$7JSnEFxjh&z4iD?y8g(HnqL91QgwBR~C`SSK3?w*zmFd;<)bk+F!l97Pw%h>7}l)j}ZjF)(%%(D3sJ9DP<RoTd~+&3{!ZsNU)d4Cw2=id^4cZq9*FEhd`2k43*cOZxPu?_m<H{H3s6c!9n^v;I0mh2N?q{nxgfyn$81?YvUhb!=trHryLfSBy5yTcE{!n>!)O`$|}3nK7hK)HPd)|<yNGs}79PaQFE&^W<B91dAx?RwOq?j|N%(et20pm?xO(DSX8X|#wmPP(Hw%57Xy9Yxfa;;kPTDp&%a4(!rHU6_`<$hkDVUgKR>qyOj7)&58mH8qY?qb^`_sM{ETAf1ab_+}xKmrwN<xClxE-?MC7608P>5Z-gxH*mvCULgNbM$2!IH(5?U4*;ZVgv!5-BHt&@AN5dvsgGIYe)#CERHg5QP<wvDi%P+qDoA;J^)qu-oj@ZXX>tejsKRMiPLo}*C`>!gBFzNPC|r7Zz9{!-kBtjg-V(-cYv$SbsmjQU;cT_ANMYm0zN#dVO3t3+1k<0`*#7ugR?U%aQ<k!&<~rZlR?(op!B(WCu4gTsKXM2|OCTsxuv3OF0{$0NLr-)g@_7$w@TVscUek@LtjT$xrdR>rGwm!`JpMnaaU_YdZ;>Py)JD_&a<i8xOQLnTkt|U#U?GX9O1~_=Nd(L10u*M{NDULI01Y7+$y)$_?}zC7rhy8gJ;!)3wBS{Jy0|Im_1R|7RNF;-NX*0Zb|*#X)*$&h2RR;Lnx1;l<x%x8fo#h2$b=@5>F|t9c5!$1Sab1cTivNMV=+}AhYg9Oa8t7;Hyo%rg{{U?))R(ak}k5y<B}?IBqPj`#<$0=(t$DqtS_zH!Gla8Na=|2{7?*3;Mr%E8K@#}ga55CDHa%<9o6&SFDo_<r9I`hoO2&~$=fR@1=*JEl3WFn<Ib?p1v)tYKc(5-*Suj<CPXM$-<t1+=gNE!YrE&zRI{*&p1uq=lY=CP|9VaS#Te!bsXh$INSHHu-9CQy0w>tm-W$X7W(ZB&296jrYhYhJVrlkVGZiRoa}#SAS^6Rbx9&(VE}3QHon`evAv8v#ln7zd)|h0gQX)o4OjW8R$iq55{|x7cs*J}9y^}43-myQ(UOW)W4{l{zLH5<-zdA*M&i@Qc!k(Tx$7;qe!2~B?{bABhKl<ha(jVE@FI&$<RJL|F{+d~&KQKE4<6-?B;;WbEN%u9S>iK`cbLtI&@j%uKLE|$@mnGTQOkQ`#kVvxWs1PLC2>K#h5A43zWW)C_S5<z&ZRxeqQLvZunW(WN<@obqad_YB7Vk&)-NkRc#hK4aF9Q1gPGptJEf=E-EZ9jz6}PCuRd<rAL4{R4gU4#X*0-hll)-xQpDDN?L0#Jt*gFtnm7#|YZmQX0_Wo2RE;yiKS@fSL1(+>Seq^N0-4{t4Cc19_q+5M>eehU8-Ai63(J2~vnaaXWrpj(nrBAGPP`BXvr3WJBL4T<68jv;{IBsx(0n0%nOhYPv#KFzSgHs}ihoW=Ht@`N<`4@-C;sI5Mh)<m3d4{%`v_K}Jv?fIu0^L{O>hYGj-Y_n}^UE)=`EP=E6oDJZl6?%Lia36PwarEDaZM6bgb11M;hWl-0b@;2f(<&JW!rA2Xch+g6tM;Xz4djCBCIaQt&yogRTItVEA*_<1e<VHe(OOsmkG1Pd9LSc^uH^rRz>F`PZvt%zmV87Exh*IiZfJ+m>cD^lOyL#WkNBFR$1UzbB~(Se~%E}Y_Yzv3+>5R0j<e<z+NOaZX-rJIpf+QLr*+wx{gTLW8I9FQ7BQp*4TnRwF&Im_r@TaG2P4LEX&0BYq52c?l}2yY|a@O7_gBvx|C!$s2u3HVQm=`CQ9t#g^1i(aWBWJ665gCg){Dfz=P)M&v9SyLa>;<D{H0EGe+WKg(ySisJekzUFxf?C3rU?$G?MDb1VNdX|PZ46eCd}n>3O(4*WhF%XKlH?ptLp?)Ia_r3gD@<&RYB8804qfHVwiCpWZY<zvNj+cgJBZFoV#pbY0?a_w5NOzKAZl*CJf7#gK2@md<M^59){P_m-BqW)ZFooqAnDV79e(R3YKu;;SZcq}B16<`aB(QkoJ@fn?QAI#&`>`4C1H1(;JhfLPDdzp!nav$ZNK59B9wQQY@xNZeDagPy|bm7q^9+G!Yl34-zCzc&tp5}q<--n=#C5ImU!~E^Q`d!{~-$iL^V=Jf-S<cf)kb!moTm&e;i#N86K^HQRw-YEpfRHElKd1K?SX);P9`te%r2SH{#p)mO-=_vY45zsRfjAzu`UM<)yvmnQSHKqi3;5*4EwfB#1I*b?>8-3R$_kI2pVM|=y>*aSsxYs%zAzDSN5h226?O6Ew7S1mu<AwbI&6pISYeE5xNo)yIJXU)Rp<mh;wt<S-T;YEG(*#weXvBdQykI$iS#}cKOE;DA0In0YLzTG&8q@df&g3rke4N_<W-d9_)<+0^>rXGWl^WFn)EKlewF7m`AOt{X<y`fIjFpXXit{K;ygieMb+mN2*0^nTO8({aYu7bVeQCf8-BRMefj2K^g@|c@)k_yE2yIu?-i_pdf^;+iih3Lz%#`(h_(xVb%=`vt2F=n3~;q%V7Q47M#45f0QhJjsM}iBR$+fZnU8~ihxPSAE!`14+Cf`>z3YT3=B`et7X$SUA8-IHaO9v^K-IeuvN<t}s6f{*?V}~|V)ea}r7t4^hGI|xYuh+PKe7<s@%#q2A`~gTsB{dvY?CCM-QdMofwp#>xVOQ8;D@F`c11@J&c*Xgtf6=-ek7iFyH2A%eB)6#xSACL3nE2ezcdD(1uSN8#lrLH)r`Q(&5^)fza_9vgWBN11XjAz>b&;gfoKv^(BBRpYz26jNywgZWqMuCDhk>QAaZfZ14Sn^UQ%KGoPZQ%QMS%bR4=RH(;;7M?N-btL>FJmqXW`q!i^@b0@K8UWrpr;t2B{g6tpa0dsykTRH=X|31u5Qw=`+97F+k@qRF4wKmBk}2J|F8KlLKglot>Tl{$SEn6Njz%M#|;YW_v^21qj3&m*+$^w+tnf(!~riKaa0Ql4lV$6Jb8CU)RlnC8RKL%1$+6c)n*C-T^qt8s`d$sKZnedJ2v@dP{Ef*HhJZDDFf;KhX38=AKcCFUb%bgNF5YlZp?AMqz^XcvQhb>dby>uRu`3@l*>5G$3Vre#Uue*2D(eFdLm79DwCh29jLFzG-Ss!Bn?)t)T=Fo6hq0bX0sg`2Z+LJ}uJAt~*caTDr@u@_6ex4UuY*yr%QG(lJOO9;7Fsp)?qN~4Z@4gMC`?oRJpDQr<Bb~~d>35la$)CW9N5@h;3+2|c$&UpI^wP;SXuPQT(_?)=FM2v^lGx>Ojlw+JZum|a*+F%to1F}_`)g;HRi_d#NNnSr;g0a~E2WyK}w*4CY|I_Z@*;*nYDea+0Me~&(_YMvDMx8?C3zhl}5;Uovqy-Q-Zo4R)uc#GtMdhKIFv$eSDc4r)&eo{K0>EEPI63!iq839`WFs1HR)9{0L!bf?Yuw0+OB+~^Vvu=;(EFi$;7n~L;Y>n#rN%XeP)$;pZahmp<NqPJhtEBq5m|Y8QaK_p8ON=6Hbz03C|Z{&pIZF_07^%s242^uVre7lnI7zEw%(wPBRmI>?;LXd<UDY<sHYi5HwsbWhN}Mz@;KEz1^ZGFO~@;89$<JLq-5;EY!_2Pt{bH93-Lf?BT`$}n<vCk@hjKYWl579EtpXd4wcy@sKOCIEcY&4*Hvl24}&QpS5Eb2VDvE`E%+e5tM9u9fNp%QXKFcPpZXwVzwaMzgAW`N0~S#DsLuY6xc6r=jJJ?YS}9Ulj{u12a7r5lMV?p}tdHg-_kb>c=et$ieya+|o)F);YT-+&I6Ncn>O_$7f5`GFW}mgBRiy;=oM`|(d9H*8ZA71~%Srp`<(4XxOJiDXu!>z?GGY~8BGI2cP&)*BdNo##$6-mEBjH5*xU_Npgp@G|tdcF@<z+od6_nu~r4s4<ZTtoc%mav1_}X2+@rOy|&}sC0U`w(<`>Ij!+D%ulSbN`WNGmYe@2eb47Wmt`buE$X7_rkwARkGTiLm4*2dTCr{Cy~HsDl4!SJ<|vu{)G2-k+G%?vmZ{&;j3Vx|u&kSRI1@>$&oyd^K<}FP;x3iQPln6NE3Y_Ct|jq##^ksV;YdG%$MIt?CB0j7UcJ_j4#Lj?iQ2Xhn*oUumftXk__MqR8nmlo9aoQlM6Zp9)EPo!=iUsNtWk$N*;{<y=mc(0y@dkqh6Ym^+K7eLRy7p@{s~f0~QIvE0E!=vS)rzNu$<;^G8RNYXGE)l#IWiE1+CjnpRLRe{x3PFME*b`eZqUg2+fb)Y6;uR(2>G3>8u7wPLgA8rJnO~%P`TmHVq!g==pO!X6!%#GuBN@@+6O{0Dzhzhc_c<4P;&Pm!|i}SRQzN@x0(Gw%u|Dc)o3Fc^aaWfflB<6>Pd0ObdL!)W`Nqc9+8w`_HwE3?aX;jfCDo}FZ55doc!c}vECxP7vX0s4S%K3l-BEs7UL0}8QN2n8{CGv!*$7u4t@4+`{DkBchh8d?)I%79Yf7ZcosupY`qdho}E{`ADzBZPM&dWyT7G+wZQ~#&)usgtmto!GgY8ocR{C{IU;59R6X>b`_RdT*HJAZ(+A;yWmczd0)vac#Jmj@DPUVXl<sD$Pqo^zgT(o6*a2o{I?*!`|?qbRg1<zSiAC(EA&@NGYqME@vngiMJy2vb1W21jpnX27_~MBuys9lglB3JOIh5neS%u$OV!VW0#RxD;!&@3_$2@l{Df5D<Ty)Y)4*%zMQUY^6-<#Ezskr`d+9aF$Oc#3vYtLR9~?WE>c=Mus(jg|kAZ0Vm`J;kHCYYAC7eP2on?i$iPd;%g|W60cY!lXO`#d#TA+-Nl~V0C~ER3c!%jH2~vSn<T%CC156cNEC;+yMfpzx)%W<3J)iIn3u|$U=aewC!7kWK1*LbQP+(mDOyQ6+x6$Qf29}JK-8F=E8~(dJ5kRrTQ*E7%q|A~;d4%+sZY#b2eMwlcWGNVd(?#>E?w<}M+6kMP^rw!Jf2UXTnKIso^kz=3{0XQ>p&)ZXxLKyLAS>-bNbQSiWP`@alY_@ql2=VTRYtT&Q1M$t&ZuXV<L6DSA&*&Iosmcf$+pj4mfq`f#y5&ml-LQU$&=C{5i^_tjppb6Dj;4t9C#D`qC3Ged*It1BrAhJF-Th5-WW#N%Bo^bCQMmyVxQLf{xyQs<_7k$0qI@tN24;XqxSMrCROf16rxd(uz{90TKJTS>guS7>Vnz|L|DOMutRsP?XBVLkc57Jo+!mAp0;I*g*MSJ`5>NB`Y5KTjE*)1*ZJrHT#?w4({dDC#)rTkr+ox_~ci&(i!AVxTyb*G%s_~)L|RYNP|<a1ILMsRq=-`9fl1NP)X#D1|rev?ZA!?j2fWETP*uXa7zvu=D6Fx!Oee3db|kk6*M3f)S`kSBs}ix5j$<CNqN@`z-z87qU&4c=2N|+OP6>@FJD^<#_NRMt2BD}5ec3I*9sBJkMt4!Fhn?rFH~~{9TC^eJpTIbnx_XJlL%?Io@|)iB{JArwYw<<G~Ap5>CHu93Ow}9MS-?gt~aXbIif(zo1wr|2=NX7Et6@X<`bvAgXuntq3POE(s2?#AY<>XS+Zx51PmH#Cl~aS6^xWV=xtrosf?TaqmUSsCd^{lxF67VPMgqQN?(Uqy(+2?B1Z41C?4r%;Zi^z|M7N$Hjsuu>kF~m>3h@vL!a4+IiZ}hJ<T+#CLldNoieOR)|LJJ%d1{5`fgICEqp~Dhb{Hf?z)KrR;|@k&n{CR?MxsuMxxrT9Zh!6P%h0`Ik@q6<%3YdaUJG8eUu5TX0dKGhJ%h-@9m~IN{D(+i{!rR%vxUsD)E?;hSxQqKkfuc5eUO0KLc^X3EgNT=fG0DSyA!#{sQzQ6U<i8?IGSScn2+&mi-Y7y4#7*|1>ai3w#IvHLG69A26vJfMm5HW*Nc-M2~&^10h<zIMcQZe4mh(N#O)0)!KF798j@mP_=h7=1;X6oNiwJLw4ZZ90IVlEclqK^?#&lwok40!3H`+B!9=xQTNtC(2dVbY8Q1d<Tp@K3Ly@Hd5{$`mB*sPxnB=GeDv6u3a*68k?piK`iP?zLgZ?R|2gwc(MuSGM)<s@0fpvgbEqlAjT%#9w<MOvoXlZ}ZCe9t;Jd6lfr|DY2t5~zgw?<TH}-h&zh1|Y2NbQCPv19eNLWoj-kky2bGxTh0;TtsYlRtT4dtWq@)(d4X#%P$EpT2$bc90jU~D>F68r!L<(#PEH3aW{+kyf;dI?LdDG-YAQn`~yvzheHak*TEO^c~JYsGu~G94V7lK?)}BQ^CIHyf`&=uGQa{lYk#@B^XwYW0HApnIP1?|uDJo#gbFU#=X6-IE%u6U!<;9Oq(;974;DK7__?S6VM=c6N4B&;|iIWY>f;NswGhX#Ptc<E$&+xgYp6nv`i=JPw_hLNLPp?hs(E#jN;QO9?fA>Fq;#8U#8PBrLu)_T)d3*1gPz45A=3_Tbaen!bu{hKaek7EXQ&56_)^(odIGLTUL6kLP@*B;wEY4x$_GqS<1T1q3BeYTfN$tDazmWsSMKRG<9PvOb~X4rjiCEfTP7PX_thQH*iz`!kBsX1)M;Q;&kpRD}{skU!Qq@pX|D?4y*^VASuxISnF@UE!kMZqwVILpB!|&x)k!upUIGql4{fdmYGnO&q?(P(u!r_<Vs29~9>6aUoED%09q~G!}pxFPWj4!JCHBd|tD#c;75?c35T;P2r%R*aP!RfCD`Oj#-VwD?)N<WFhYeqE2P`ZPb~@^KUu#?cfQHB%)<+0_j#a2|39+$&Q{6LK9k|U=BUNdeH&`HHF9wV7j}D`sV3)T<_3~GoOB9ZGE_IW*+bT2^`Mb4qeF%Pl);~s3)ue!45Y2z4}i;sS(N>5ZAGrOabA{kpaP;QQQer3wJ(sEu$Sa``RdQ&qaC6LXaNK{zohGT6eUW-B3vR$4ezmpS-f<eYK>pD`VvQRK&(#Wd7|~*~o412`5^#w4Gl3L`vL#CrMt&qWmiFP8ezg!%|Le8p|V>cn*{s*wZS8B(OYiYPikrorT<bCK9@5mdiq)G<UtI!`Vfx;l>h0Mt<l7S_^*{;o0;<Wk&H6d00k!Uo^pHQkgU?3?a=AA@X}mVbiM*QdsU^&JD_fo&;`E=+r~rjRoiC2)UC9Ga10zvY;D{7l?#Ahiasogj^9yj?dyUwVfK=NX2LSetS9kv;%#;pS4dj#sVeWqM;Yd$yE$AAJ2#Br3BdaSeQU*!<cFU8Pl>?^rdPy3S8LwQe(wPSqY!j4DS>oBo&~!p#FF$@)mT0Q+ZHWxahxTfTZ4cQJ9rh{=p|MR<`7&a)hbJq<VWvH|?J!%t6Qa3Vs`VUSz2&Y`lVg8+rV>RsaJ;?g2{vCuZc6evDW{<#Qr!VTTE?La%Ta^MZ3DgdYCtDimQ830C1qlZk-=Vz4R|xQ2llK->v~lQ0F%!3G_};d4(v)9~(yEKZfr>bO+IC~>AKfMWp#9TKJ@n&65wAT=?9@8yJYs$E-QVb%Ypk+zvh%%8h%G<;ED_TE(Tp5jrL!{Q#Dr5W+iPdG-jdNp+r4RXf`h<dCcGPCd>u4%7*JddF)D~<9-C@;>3@v?`)l#+uHWK;4KVh=&C$FU%OVdh;UAS<r|%kF9ql8SQLB{WT2WblN^L%!TTcZogdeLeQ-S}`&&x!EP}4xO-z(?6uSfyo*V;qL8?;F|4L#!@E&Eey!q-ZuB(u;A?`5zf*KEg?!qxNVOrB#&bx7p%56Vy4iMk2^#X3n-Z!?N_fkta3!<XQ>CX?9UupH3pa0jX33Ljp^_jWxtu4ceaM2zD6q!55T}F>d#vFY(<UD-hC>cE}e=*I^3q@_0)61_!`G#^7KG<v!ORg9e(ry#2u8oa}x{ELeRR}Dj!O$H02=EoMdH#kgY=>`w5W}WkMEhRJJ?7n-Cq>#Jur00Hz@v@sN^6GVn2d>sBPPQCk#{hK+N>t3k+hfXIi~+Oz?|Y=x71nZr?CSWRCZM;Ly}QMS-_%g><RyiX6lcIxv3pa%tU1#(w*yS+VW|H>-&jrNT$AhKF>EU_Vh?|K6PILnCBncR?v#P&?PXut^m4g9_${`32WoKD6ShVNB3lLLdf(UQI^2qCKAXe!aVK=>Yn8$kY$uS?8LRAZBET;Rko=ydWak4H-B!Hr{C)sTNm10@Q^;(0_(;KR+0Fp_6+A>dETXoNoh-8GO?^A+zOIdk@MS)fE;)onE(&!-g&R=c6_V~mb>5*)*Wpj@6wRunAaXhbrjIzTZkB4qBC5o<!yV0=W&&KrD++s&}8^D!ez@pM!1I?KGn<FQl{KRU#zJ~(o8I1Gip==@^1JUPK&%VBaphC3&wR#(^{gy-=d_=2JWE!Vp}NdQs1o~I}XD1~?LGzkk#!giIb@<<}fgN++Iia7LSS|-A6_rZ)&IqRcE9+{Tuzi3zjr2e9uNf+>vX?w<s3pcqM@H*=Ku;I7pEV*ZpZ4GBhRzKc1F2yhHDDH2-YLT5e+jt~zX3`*j&460&wuTjG1vlsS7@&uRA?ZNTe+2w$gr6pwVVI*B8V^lIoF0rw&}U0SlY5^wmrYS>XY9ZGbpYo@lGB8+{PShSann+#Bh50l8WZ4R8p#x`^$0^nf;yUND^r5JipW|j&n=7ahlzf>F)%;t)3CTt?fmzRSio};&iWGL5&-l>o}FCVIlvB`?1j0;=xsELnkNXV3mOn`Kq%9jTk+3_4k8WNns2hs$Wkil8$F;q!!-eevBI<`4|v#vJfgG2k9{npy>yToP$?0N(M(%pqWJ3JJ8;!=bQYdzf{#)NP?3!k02Q{B*Q9A(6>A#8t$8=h2gvVLYV_fgk4Be(y9kSx6aJ?YYeM*w+a^%>ac&eV!v1wyPlv=#on-i7BYIE}Z?5p#D^0(QEN9*g5nZGe<@XjV1D70!8-ulkcBr)M2f<B-p-<p8z{`76Ks|Z;$3-Exbi$_2$CLnL3g&=gzVu9bt1mDzL|1Rf?nDBa%aymag*?^8!dS`4Lr`(8dafDf4j|ljYavmDrcj=kX=G_7@@406AWuk{B<dhhR%W|WoM~%#G8{{tl#q}?wgaBla0UiE;+q#nEE^Y*)}=)@NDB4?P&P_|0V3rCV&Q^F{_e^P0GX?yjIQP3NVSj`K*%93N67w&g&}>sg@JCE^3c;MDEho8m0w2Kgx~U|0Yco9rIn+#9&KVe<iN-_l4-~svz6U)0`e^f?K+oI2;wxyUv*)V(~lTs|M43l-8#eUpz2j>PfU2n6&wPRL4&XWxbD+Nf$&|)>_u?p_H0Xc|BqP)K^+i8+vkYn7#fZjO&l7|I2i(n9MgzLwU>Q3tLY>s!3hT73td9mQJ)Y3rkrb>IhFmof#jC@Um$?^GRNhR_gn%bB7{Sr!#fK5;Mj|Bo$hp()O!2CAkj}?Y3z#_PvHor@JlM|7N>2~U3Zn%<<H?C0K&KZGz8jhZwT<vEeakE3{Ba8UHa+702^ig(uvAj6VJ7K;l|0AXWI@Cq#@x(0G{GTHf(DCjTM$po6VcN82SrZRIu7Q#|=FD+`vmK=RQrrM3s?Jx5A_a;jBC;dH*qDwUTXRc2*H6`NP9y3+MwyXFVct3w428LgInFN*RzaIc!Lm6b^MTTtUTy?Q2CcV%xY3ibcp^sQhg>7z_pTt%9WJ1U-`NGjC3ED|r?;fPN96?8G3kuRxIlzW!f>)aVkTMhu<yReKWNa7z#|MM2XJi)c&W`JBwfElOFB$)8euu+PN)?tDY(*h@n;r<D}Vo4e!Y@w&sm(&Ep2vH8~3GYitQ+a+Anc*p;v)A$C)06fUh;TsCQj#rY2Y6_S0HkuDZ|L=$45B%k7xo<{Mf1r%X``wSNcHX>4kXs$tfLW(O88eHsCgeb-F8XlJBSS9J9|}eHyTbIcOLIhbXkY7am=q=f=m=d^?a(0@sELRMu{+@Q1qiww%ouOzSSS7gr)K}a%4aQ&_0^yo9m*^^rW;jY+Yx@L>+p5zmX7B63yu2KZ6>w+bkVq@QD31d0TGi_!6%_pvOc7JMz$epITtSMlsfqg-aR-uQwPx}xG!(dA>0Yw06}<;^dm^-#QZ^uG;S+6rPqc;$l)s|zfWf<__(M0F&0@Tsjf5N_klW!i<w~}p|i<>P>5MS$U_pI=DBsv`%vUJ4Cw0XB%t0P2&7u<ERKj&9m7*!fleL0gRGiN#c!!96}VBeBD3%3x|o8ci?w;kIFYnLZ4>@m{a4S#Tc@4CO}o%@IZdprlP-cv!VjdVg7k0`Xqf)Q!Q?1`>^%E=8rICvBeNIlFDmH9#LVBiE=o!|n5RS9$ah>Gud`3Z&OZWY&HJ~1Mhh+hrAHV!aU)ynn6te$&sQA=bkr9LPK|*3A0wC01Vj83?%|9!2sHHTqm%YiW@oKT#6Ki6<l}E$G-nVPiC|oiVbgJ}D>pb8RY)-i>5qD-yQzIEbNpKQR!p`M-Z~Gfrm@Kf4sE}It}J<+>3WsY&lGQQV{>Wem@v@3@tVT`9RXb&QlS`RQa|h>0)+M0gEo)Xr-UyP6XYwYXIRfPO!Ui?$%o%*b4^*sEWwRYD;Mzl=Gpax(~5u10+cj;QIhg&e#Ot{PubW$@F|lnQD9_zo|`P5QFQA8MihA)TWRqGA37nI79o7VIDN6i$}w82CA1}os47~;ss8h8c!)n9c$TlnBry{(p5gm+uhM{^12b_eynnD|yMs16lwYR~(&$zr4F@|v<RKWk_^Rk8>Z3!5sDFDca*|WQR_T><gAJY|cWfW;4b=zD3tI!C;2a0^UPO+5XiR!M%>!#aWBXDpjtiR?`s{9bqRXYc{%j7l+C)&KG&NO=i@51QGu|BTSv`Q8nXOl(B(GS78u_N`O5v1>!$IY+gWS}|61!6f^a8;zho29#(d>tYVjoEFJKy=q9rme3R+|Zzex1e}o1BFrnp})j!Kfu+UIY(E$|xZblU`3W2dLGPqVcFH@+nYJ*P%1s2>rmL61!Skybuz`W~jFIsii)FJVLl77n^SC0!2*CXwD)fO!6PVFPa$LkGm5^(OoQZtuQLCx_8ZrY=X24ee@X3q<kD18th<tAIQv}vW%8JuDOz$6+?;Z4H|a+SCGb6OVjX_ao|lJ(k;Jd5drK`NU%q5R&1QUG$Ifx*){PSHd^J1A>%$u|6F96yMTFhb~sM#<|2TeRFS0xqX1Sj0gHR+Nc=srpH+eNq^Q$?rp>7Ib&TFL1nvd86K-#(OdGHYv;yQ)(*-fyb~T>jRzQ`v<sq9Cl{3{{&$75v!nOfFEo=$6taN^GoM{FkSMPUrRZaMU&j{gDUuyWbdPVbXyTnBKYpoiPN`P8C?_9BuD|CU&IA5^=Hy@HiQ$j$7^b&JTTtN_a<-ED^Lt7Cqf<@5P12g{i!-2!Ln1R2d)Cu_ielNX35@lmp(6E(}KS0@d0I$Gnn}dyl`hvuJ0uPT1<a-f}e((2JR9@h<9O`%96DC-*%g6}tjo4}Pg$$9uvn*?PAsLn?1IG5@3({+4mYNteBKXF|)uQ?OGPf5bNPFwUXM2~*()4Aoag|himlf0^fet(E^~C#mXPWo4JbTj(U+ujE(Q8`97kNEx$e3&p@5-Brnx$-7ytWWw$K#tL+#8rh`o8Wj%z^}JKF*M`;_6P~`Sc2G#UL%&%|xVdj>}X1Qe;Y9!)GfnV0<E*P>lpq*(mc~{QuF*)?dwEyAazcTg1*5kIX$iw3*zBW=koEWJN4vj_0U2S)Ft2dj2+47STOidJGUV%Q5hYc)mjQra0|<k-VOa(|(VSjL<XtvAKv9a*JrMAOb-y6XGIBZQ~!6Kh{U8Lx;4K;#>=MNu4DlCH?$a&M~Lb2<M5bq~eST%5KAPz)w_BGXkpBYhkQtm^WcJwGXgd`WF#{6D;EAOd(^*vODiB2#Q}8y_8rozVIwZCEp6Tx5pjGB~c6*8mo)d6*T%Ui(7|S3;zjH)jE!zu3_>4weLKN&F$&Eeq=6Wob7C0D&TahlXvs8GmAuh>RC=h9%tJDf0}KnZ#@4R3gOu&#(mA`qc}V6MO_1P`KQ)gqGQ2*7<(QCaTQyB$)x^?>E=^Yc?a$81Ec488QvB#p;dO>I@X$EKbr#N=$5Wu^4xx@gTS$TExyV6K6>Y&<uI7m@K5M%z#s-4nZkg=JcGO-Cc1G30OP=|;`cRGt>M{NB+S^a>12sN{B8FX%!*<KZKUaLDAIW<#wdh_z!r!JG6cQG^EwSr^Y(hF+I`w8yP^HWfxp%0VS~Hmv&np#HM#Rn9-rbE61g^vv`d$paUwdq<kKe*EGk9QiFJeBGf9n1FJ6zF%6Yr0Nt({Ns8`7dM`g|Q(%4A+9cccSz?cU!{RoR`Ri%%yBo@QMwS*#hmhAJj;1BABthH>!uK@MzGrK`~hFC_7`gNZ`mTz>FCe`9wwg_l`@rb<e31UvYq@hKqFu37Tf^M_>7fQhJ*<>7%HC_p8Y+hUlHq@<UX0IyVXr?a3j#~ZU(!A93<X`TZ!6XA%itCV3UeDkK2YhKY?-3BL%EshLr6zpSXlBRJp*<0LS}<hD?qa3n0krt2mK_>Gf?raK5i0l;vj|8Z<TooB(Of1{d^Z;Rg`gK$QrZ144N@8L1z1t;Yy?t-tBc8(LQ+mWOR!&eddg)9)}yrR<gBJgIclW>f>7`BGJz2G0&qgRej8QKQ0Ed-fQchODFz6jMD+uG8H3J0PMN2g^>6=}8hqS4&sVBZL3wm>bTME-65JI!0^K9~gU&j12%b)Pu+?`pp*#m4eRW*CQ1P-jw!F0MbGN?~2~0F60`zGvjf5}G**rL-p$kB>31mX4eS<^s;rXP+8p#Rt{@h$yelk*SzaIV-@nG?yDiU+s(}HVFqJ+Bge|iO=$jDon@!iPtA(9Iej2>t`lN+!2G``RaGyi{M-%fqBU}oFM`^<bDT?MTbiPsWQsW7PG@^ZmUucHZu0_$iDswJ5B9uA*ktBfiz<|j75-=q|b#@0b3Dex<hsu?|loScgN>`_H`K}yrdjqiU2y8SLcvE)W+aZ#rYx{^T~1JZ}{Wa|O6mrsXzWf&7@?ADyT!i}+$Gcc=Zk|_F)_*fUUw#e7eG_k+YOegFb8a@aLRqUP$6cjGGb0O8aC%GJ`nGXMog&8PB)G>*X97-T`&DLu%*Jz*ijiU~Hfq-3w6F{5H78<Q+e#d{c&z^emi5-v6#PLdSJV;Q<X2I)vYm;>ePhsJnnF|x1td3*CW49q0GjGC!ZgWS~%}EEZe5y1XthE31Tr5XG44e(<sy7(kr8B)#xEPssQrzNNHyukpo>Y@njyTIE*7ELNiz-au@k`(dfX|0YLYifogoziRS^ztCNcdz8W=CxKXvW{hFB#P4=e}~Q6sr^8{uWy<3%dR`jyB6aBjBkA_tb(5vkisBsyw#sO{83WfNgEX4gLG;fh%Fw1{(P`X2EI$sT=qJBcB$~gERliIhv|)$`<B1P%HDanY~iX3o$gEeZ41#F}!T+zN5b~x08*>BBUgJmPexqOMOtuU#65mg4otlA--pIsu-37V(1tOQ&}h(fi1(xr|a&`)_4pa*5MY8Fm@K<^B&=(UxP8RRZ59Qs`vcan)tzFGN6YX?afIbyJ5`1OoYzl9Cj$gE9-#(d^vSO6o1nF$jq5<?}LQ*D9w&ty34>+(C3YuJ4yKHvOTQhAjm%F|6vh~ub)fNrVn_r0|}7adBHWO`iEA1<6Y;qUVJwjQ<Ts=*Ga5>9SW3NK_}5&G#5Ox=4v4NDNR8ddrp~N2J16HTVM$X@m42D=wEn-O7n=Ar1z;<t4{IyKwtK#8~I}9*}$13V|%R`^Po0NaquNc^zST8tq7iY{6inN$VKI<qC3BB{0oO@M#2g}JL`}m%*wm(6jq4XgLtOq+Ht?Kn)wo@=sJ-(O^3oyInD8-N4_6YI}P@?8Ck3rfb?#bDjEAY1@YGZ&wk8d?S)R~$cKFY`OeMyh&)JfY!9Ku%ttNq(}63ZQOZfQSq3v?N80I77oao6ddO^QXSb=}UxD2BO4Y{{#A<`1Lo!={9E;;s_sYsthZaynFdBX<xKW!y_Q*xn8=pmjUkBJcTTc2bP?A4?2<pOvW&ALfGhpE-xsFIjEm1JvXBQ3H(JGjnL~;Q}lQn@*O22?tjaS<3Bv?-t($VtsLlzd!bFzB1+ilbOo%1IE6FdkPR)0?zoWr>ghdpA1rVrR`qKBdXH;-@cF3Brw*HC~@Mx_P_KKz1NG{}MjHiADacoW^sf$bBlqEj>ZM@Wdk$~72Y;2xM>p4KVLZSqs~Uv{x@qOqpEjvM|?{X$uWnyLAo_M)4S+89@B&VKYQDsp=8u21q|5sDsA<wFGQX@{Du_(OHKR;|)`0C06~nHO%yMi8;Pf=^@h;L%o*pcMRNTMj68Ndcq2u0*CU>yZz^KS!QlHAjcnHH-{v!wg4p$q=1b|6op5F5B*Pe5>e_$DH|jsZmf#VQ}cpa|pj09NV(5^0mc3gO58yH}b&~rbl_+>1p4I&?kp~2%FY#A3O#_;r>3vCsO-0EAH_q+85wGAuA#B94t$FgFom5uGhhJ>Ju5qGkCI+IjXR356m(6S|cjOiyc(<QWeNwaZ<)RgL{^AGN|0>LTs<f=>w~0o8)!{4St4<Yk{K7_F|8D0Dp4P^Zg8E<XbuyPA5Uzl+h6e^Gsa-(uqM0m^_D~AEyDfdDV~oy-sw^dByo%shXw2p6jiQ0vRM6A9`C14>g4{HR=w|r)*;Z?^5e-hOIGzeFU~ov;PnIA@hmKj?K?%LkM20wNd5v=_SWla-d|l8A=f`Vdpf3B)0o@DdHk4<cKH`wr0Ofz+NIw;HSZ{&5si`Qq`7b>3BfwOaEJ#ERy2&9Ixt*V6i;qX$?OAT6AB8v_cQ>{!D#Y5A&mMbLva3E4@BrUz(N4GN*rf!P57@;3!Kgh>Ffd(P#?C2B{u*Pa+eFR;pR&0t$^6`i*=F+mA6y6z*p(ogZ~Vye7NxkCMPGw3|E$i=&;Pz&-|EFG11m0&qS-Dzw4zzMvhM!n`gE9jr;D^~?3_AE|sS{aHH!Ue7D6Gi{yl=n8qAD-1LagbeYG{K<THvlw9b<>=UY`3VLxp@NW}KgohHUSq@$<yc>+hoqioE|1*hgx;;cPM+R&=egQx)Eak`VzA*14Q3#0gI&3THdE^VpU6lFlTZxiU`k*uwp~64r#jS}Kp4I5zGdDQkbCFMEbarUOb-)~8W8fE#}O{42p#4C-Qh=ta8-phR|T?SDkNg&vAC?I#IctORg3R|s89`ykl^r#@1T$2ClD;WMuh*0W`qydXwY<*`}pnmpHOKSrwBGNDBleLr*xJFqMXL}VG2!pQmGteL~x89HfUIr?w?*ztV|?UV_<IrD)uD*vGLC|teof5URLHG07fB)=~8IfkU*eh?&dBB`(0RwLm>g*8<BG}iEMde$#>{CnP<9i<huc4DOtH>LI4hdfpN@(3qhZ0?QNhs)B{hI{%0?<1amtHBi<uDso?)D*iOieFtKp>c?HO?Ah!8A(i4~#?>+mDbGMHG=7yOgZ@4&<7nwN`oR{dmN9{Uh5=Wypfsn?hlu9N8QZc7l&CmDA&0#m>$s)JPmTzhCk9B3$+$biF0r&lVrFdE8ix2EufRc4KK7Bx!hS#K`;ch^=k*vrB3(Be3N%6w)hde_&6H|6N+STz=yDymq<3$`G{T{BB${%;@&m3J8Fw0RaD5!{Yfv1yCyhw(fxfzC{zCD-|MGa?A^nkD9iopIRx0A1q5hHI=XU(wZoAz5OP|2qHUg%jlOcnmYfod6L-xw=$?cKMfSXHop@nj;>zV>vL6if~TbCpO4DAh9;9aQz?<sfyvHFBJeBknt04lXt#R=Sish@datMz|neq-Y-#8NRVqlr-@Pm&y{OaZ%m>chD2?7f&jY;&62s&3UeYrCg3`$XP*UxBbTSC_*w$)Lo3e^H3zGu0cbXAJm2$C{;nnVz^|GhpE-FjoVqSS&*~B4fV<&01pP7K*I+={dZT<d~RWXmv{JDm*>rLM%Ml-{LL@*)y@FoqR~z8!!GRqo(~jRs||-lK&jIoGpniRk;GvaXnB;b^(?n`l^=)Glw>For_>_)a0BzM)O_N2&D4icYH593!4uZC#H-~XYJNFLT&jbFkIC0=mzVIY6@)1yx)xPS4r|JYg{BfL30so-|LuQ%cPrg~cVIisyE0C@eEy$A6GOQ2``c@qd65J(0Mi9))&4H^^aRv-N*PaU0;sa2WJrk9OOAC2>pO%+=1eH=>4Br7_-8pOW#-7D#YPLD`)WClcTcAht$6;T1A^yj5A}4zzRX(eGz*mhPE`i??wZVcKtw!$gX}QHgkx}qWU5+<%q3d54XWN--^@dEiHwt5zRAZuBYa+#2Ne!GE!+JQ{h*rWJU*4h-<%rM`{+v5%YPvjeq!_2<2%=v=U^U?sI$H%DU;Hc=mGh{DyG*p!LK;`9t>%D1`BhEEf=;<{c^e|P3bYMQrqYihT`7>bgb4dNM=MxfknJi@E5d91nV|kMA*Jz@Bw!BMSdp+(4T%aQMV{doMBXmK{7QT&x`C+fcxjkShcG)?#4!n6I*<T+v=#O0=$RzETRNscz6O@6Z95CX;6adcW9=+5Xhb4uI#%AS!hO4gET>Q>+DrQ>+tXbOB@w<RRhNDWEtMJfb|j%&#bj>tV)E;>P5c|0j#|;FP)iu29ecA7LWWrwgD6fiNkj&kN>B&8u(*q7AaAsnUpyg($p?!SD1vlFo?@7Oy%<e>AQl~w7U3@*AvsTbt;gn)f<Tai&&Bcj{t_JtoQ2)Is~7@d-0AZmh<-njgmn@?PjCybOcE{1`dldP%u>q>J@OkRzGLx_&7?Z83xDLGC%AP<YQPZ8BX?-C8Qoq$kxWy?bsOQ0Mx<Pa<OqEc1N%I0hpL#GYDJb-OX1$TUo7<mT=PeeL`EVDigQ_?lCc0RoMO`Zxels4k)51Tut<){;C3J*Nkk;(#A?aytq4+$!Oi@AA#Q^o@@p|Y_T`1%L6lLMtn$&V1dJ!_(YI--k#UWSjB6v#qHy_q=DhUj#^}@*+15V=)XfOh9eYvG<sfsnH{BT^9u}IY80gPGDUSV@c@b;S^00~goz+gmyl)~>E%%9E@!NEx8?q(5P@rGbZ%=C$o1SVGNIwMN)&5a0x;{xnv;M2w912i8Rs?3iX4c~q2P4Nt^3z=Cn)|vkfUa)Kai85KM)>2eh8x1;P)AR8cAco>8g;Jm?G`xMy|iP{(%&4?0J>Mm51EL;ygM0!gL-2LHPUZ%4E++XvlJW7lf0F2x8_!QF?BnBKUG0MaZL*y|VT6r-dX&E-r<Z9?*Tkf8KlQ%?!PlgxnWMzl`0E+GJ=(LCKmn3h)7WFo8f%Y{9C6IZI^oR2a`hwXi`1(6G^PThkRn(a}lmfamLP0xc=Cb(sq!M$8lqg)qn6jNqG@<Zo)@6RH2z$(Q{BLbC%I73ov^zF3ckRYb(6aNfScS07eqA9;n}wgo<<)cK!m5xp!*b*QMLLJFhNIA*N~TAEI=bmlK8_eFK0`bLrUku#g9%n4>rSwj4<wVO}g`vQ5*UD^A4p@8QKBAAG=O@>FGv@TfEoUDvDJmMO7EVNnW(Y{*Xl%eSo&4mzU6DIWBEtH6S`6J6-U)NX3kZ*|)GBSANpR@?=kOac}Lns_7z6C1L;%KtU9ESLx!!U2p07l~!<Om75o?a2SbC`6`owu`r!Za$qZWy}N_);j^tx~~>U<=0@Ll?Bvb&Y#%W|&FXec*G5!;Lw*Sb>VVc>%!ZeZb2uNwyAZC3e}%=Co<ML1{D=($HkjS0jANU+3X!#Zh<91b;{+$MsArSIXcdJ2b4EF<4Pn@<9b@MBB{GT#D0A=B7#*^VfbTC090EXt?5~F%cUIZGAC-^U?pD0xzbEJAQk0&diDSy}Vz>qHj*k9o5GjFKFQAQ6DH1ota!;1Jb=z8#5+sNy&<xI}qT?)pBG)vB3sOe7z?@Rrfg4i(1}Y>)Z>~(hkioE18F|2h9qMyq_K*+8E~2Wr7yN<$c`M+{ypx{2TRx;gVYt>@`tnxsXBvl`V|i`&mWKK|~{+`vMARO>!f*g{N800U1wr3MsB-y$|ky$r^Audx*!KJi=~oGTKzLwvj%@d3gH~1R^GCktTY?$E!A8hE;N`Gi*g8PEjAsx=RXD?~zu|xCm++hqUf*!<B|oP`r&jaMAt8a@^%kp&y7YDw5iSBK8!ot4(WJ63?4A0Ct+?E$k6^0ihle4KuOhN9;759{LRY*MG`$f1p2d^R>C^#IMr2!#Z0mVN5=u2IV#?7)bg@Y;;&y$NJ6*J~Bed!<kvpGbqsL7)BeJ41}D$>3PP$o8)=T%weNMVfbj8m^lEgpMV;H$1s5X?G*VE14U~n<tr5BRS8g)KDcCK)EUjWt9Zf<loruFJSB8AVzm&mG`$f7T`aF<o#W#5<bk-^GCCkW>f!+;4t@3wBZw0$z~f673UYNNMqxUp0FnE!a%@&mbC%>Lj_4;AH?CT0(FxiVP}qzkFa+25=!K2>B?#@zhMBm)&|SjW&l9~QpvU0@7p~7x*I*ex1as<1PVKpHDkXvw!j1C7N_K{hMZ3ll!PBLtx+K0<oIfe_K(iS`2}?^9G+Xqlm*iqCI-DjnVussG=O9&~CHsV&G3ZnYpq6E;Oc^vYh3WxaO5Lil38YF<xsgg{N?Tm_DdP$P%Qa^l3D3GAON!-U`{Qwu(kbe_g?Ys_lnR7~4T?r<sXRjqpfr}fl~3_JW0A|vh+s#Y1rc0O1LCINembVWvkk(TFv5%Y*$N()_-$zMxj#l~bHvtSNjS#pxS+P-NM<yd5vXRcmNTsJAH?h1JS+MmI>r%IfO$Pn2<U!|YYol_XeEpHK@-?vra<BM?kT#Dpedsiodpr;C&=6jW#u^&jIL7~SZDnQ<tQ35fqI*!#os$o;f&p)?L@81^j3KR!W6G4ytSTrTS=?MUiPO*W!^<W@jKNAfymggYCCgMz=^^o;X{P^;J@i^X3o8d*L0x*S$tIq$!~UZFF5IO(=!T*a)@b&`k9^?Q<1kU@4|kN;ZV0LCAQy@^Pnb_BH1_&9dib=vjI9PAcP;g^{!_2g&Rw9t*<(!$s;EDgkf0YOHdmvZV0MeGDJlYEpw5u1)hY!!<DBBRu~|VoLla!7j-}jXDSK=2D4(z2wJ<6KXk7JWaz-F);BZo$3+T@7F8L!m|HO{Jw>YfEK(POzr!%G!+I@e-a=;8BxYN&(Bk6rCu-=H>(#9|V%#4u11`bCbi4>Pa5yUc|0cj865`Wqs}`HiLw!)p>(TBiNIf+0&-R-bVy;8mcXcdig)>igpcH?m&GVX~bWx@N)c&Mkscbt44lf?T9trv>De_^P0?(CTOXqO!$wb<lk~7DWvro!HW7xM?(g)Ie__Xo}T6NZHvBUgnvWL}H!CZBCI;3f?o4^SXPy~hhCxi~JV(sSAA}Td72-mNH7q0~)cfX)5Z)HP)vCruO3rq@zQJp6VZaRT1bb>In<c&w(ORg%BLxcnvhAq>}h&?uM1(1V&<op@2v<i1oba9Hr+f?Y5059?}=Z+li=E;<-`UR<`P1ie=O4P1x+<e6C8%L#ll<8ThVQwT)P!CX|7U6@l0xM8C+pA3^xTK$Lgn+FM9KnDced%{X{xY`|#}`w2MGZCFo@MvAlJVGMl3X?>JAGeLS+4=0Hzf~E$JfKKNyp;YMpdXO#Tq~TDmggEdFdA3X<ye&3<^wg-@}_-QV_xsGwJ6sk{@77@G2#H@!yhBja|`4&d(N!^KkByl@xFW96ci-zDZHdyA8&0v2<w`Sj|L9et4`)lUP`dXlxxRfTf8{5TMP}EY8BHJjsvCc2j|Wdc7Yeqz)tzKi7wV+Sf1wy(q;6z)m!|`z<o%Bw7kVK1+4fgafjH4-up-*0j#$5IRna`c(S}2AKN<`!VM2lw!^awJwT2uitPdDoY$**!iH1l-##uhpWMGL(6%H30r5xg=v`6HbU{<Bc?gGP^C+-$r%V^T8XVRDTs<7@SbyH5U{-kPQCa#OX7Jh)nTVYdS`?1^q()$)1gZ?Vz7xf+ik$N8<CYQh@hT``p_U<d0Odq54AUyclXJ=oJpUTyZyr>r@YHGyw>cvm;qsB(Fijo@T!3HROG91QvVV<6SZ!+rYe=Jg)@ieNvUk+5nx)M_7nEoG>1SC1gUwDF-ZHB8KB)4;_~r<&iI(Y<}^nMXj7WBEAV@<ojb0zP~|cIE_R-kaFNqtI@dl{pWuH3fYcxCes(UOxLPs~NVu@LFj|E^<>t2o*OQl-J@%Z=sf3O0L9<3(025fjz2^YJFh>k1@EaNg3g0PDfx=Zp*WDMK+WfV3BM0~oh%=tEeZcbMv}BMwODth}My6wlgwgX$`q`m3i;0|YMgfqv_T!ZLg%R=WK*3#TsrkjJYy7&~HStVO@MR|hfqe6~^GqA1AIiX8v(5}k4Z{m*d@vn5{TW~SFYFwt*A55cc#IOxJzfo=uCcqA;Tc#%>VKb9E4_^pukqelrQUL>*haiO?9NAxKoh?*y+XpZ<IBkzoF}*Ac`YzVr_dlkuQF}g{0`JyrZR<N(kHdSRi4j%F@o&6Y)7ByR3T~uy|9`*=?E#@)AB2D#rt?|tMF^0d9(3;Z1-J4F1;Y~V?GrcRKz32zG27j(p~5G;z~QrV1cWt7nGl!pT=1-z(04jQNBF>e?~C)@y-);q-$6mH%fay)pO=P!z2#%Lx#-tHoT|~RtSm9xoJr#ERHwPi{gnI_5$z4(}R!9HgTWSFApLUBcT-x3|3%BW7w<|>k+_A6+9QmGvwUs2e@Y6B!)2{LK=x11>zOfW-vOJUE`9#4Rer+DzRV|S%kaoi7S<6ZjY25y*J+l^wpwLstkiw&-FP#WJsS2o~US&Ryu-x4U32tXYAYoQb)Z$$rd<cug^7uOd-@rI;mvtc`E^A1!T^G7(4rKj0NiQal}=*b;sm$FeoS=MC-jN1V-iLTQV)RI2MIP73uY<0;fOW?x8TMMX!W|Ix^vuHB#;n>3k`NgSDomH$~H;74c>Xb{7!R0D##r2$GzPGw&&Wo%e<MCP2Q^IS{D;$E-6QOPS2UU70Dy3iRBLlf7OX?TCHQyw!+C!1k@bS$Vt&flrdhIIU9(tHP4+zJs2WS%$qR0XudOgzXSe6I&ZXV*NE;et$WyGwJyxe_CDF&2EF8mkpxFbvg?Jqxmvv5aE1*-FbJftTLFu-U}q#JvuJ)W~WcXYE&A3ppm*#k05s}TY?ECa0631HrzM%e&4`w2`&G}9S}~&u!0V6t$f5}osY~CP}CtnW*8>HIZb7QbLi|+t^&Ht{VU-ikkj*ujjmz<CY>BZnvfl8i&m(y0!BTC0QD5hDN|yGP77TwsWv(3uf<HpJjPj88xC^x7fVnuny+<t_|8Zy)|8LSSI(es`aT;^VAyz^V{deqIYRV_YcM34wEg%~=7f06l=vx~g-$>NV1KlUW8K}H&a22(qsqN-KT=ZQy}$8t4+bw|VivabDuf=!8AOC{fT4z-X&As$lm8e@=g)?b<w9<<oElu>g}plox-g*nQY?d$S-yl~%4$xA_JBHPwpaIU&UNShk9f?Dh|V@InSoH((6vt3Qo|Zc=PuvQhqTCz$g$i;2Q@Q7&Eb?4C+*>T#>|CJ8P<O?)YTzA+|0IG!X?fz=S@=MfwB)9CZ(+8R8)!?)?s0vJNVc$A-sw}^Iz>4_Q9cW-H(4qY0@I1OQO@k{JFpyM)RufZ@28ZK~0O@Q;nAmh`jLzzyio}xidI$^Ai4BCyCPMkWqs^6DFG>=z4p|3vDVy{9Xg8-G6yCJcfaiF(v7dM^A&!?P@|t-KxN2C|EUfgDDY_cmc-rS-ZcDz_i9<WVuC!VJm!p%tXh`qHR-cMUyeh8aKA!?%pGwgqqP~(c)M&8qk9I^uGE%;d~YZ;cEe~w?!RW1X(46aITs&d0`OVP-y-aSlQH!cq5o(09248m?PB42>y))Q>ZLZ_kcLR+WZQ4SF9XTESDj@R$K*-We*gSaJpu!0VH^=2w2ywX>2EZQDwvTy(9A$0azxIH2+xHm3<r=9_>D=X`OO9<V+4r%(^L}wd!|Gm>#pI8fPmp@>Ce+sWW6YtI1gc>!3`hKM3J#Vq6f^Xo5Q~+|`1#;p&xId^1rP{PLUS+`eyD`A+d$B*_FZ#MFY1xclvLzf1Cf4_ck0`x0%f^qO=;uut3rF)CzR4)LCfsTCl>w{Y+Jv0?=?NQpHsh|%624lD_|iJtNN#8EHO&X;R2k`uu*O_9<}y+;@=8v{^c<;d9|nJtE|p}Cdm3Cwbplt>Q6bWvIeLE_(J=7Lc_U*P~4O|#t)bjQXc4f-QI0A=8pLr4-Phw*}UNeP%ZkFuc10``Tx{tkJ?|Dc55V`L6}6aF(w{xfnqk}j6!yHQU!bV*}8gdE$1ljZ2{Y5h0DRWw~oD03?F++ua|6`eU3B~yu!=k^34%JuXDayes}syOM1nbDAkZ<2~D=*Vs6Jjp)#4e=vxh1ElERz*z{BJ=lQ9wmYnR9YrjEBF|MA4){VxbEPMS4#z7iMuS|npksIdG#0ZnS5=yUv})*xIhGCSb+Zkz>3z)=E$Hj(}@mOZsyJZWg=F5BHJChh<4)m!{qdhKm2w8=Y-IJ!IO*A$gKY@PtG~vM7H*OakKm)!3OZEYx+Zgemf_83h~nMpED~U=j$!;{5_K)PEVdv;>IvR05^E~eFd<9dL#wFfacW#B+BdKd{8-0JINZnp(T(!?L^0Y*8fHJG{gh#BJRYv+pQK~uxA|8n`Me(`ODyzwV;b+ebik<9#qS&ph5NOM&sATbb4k$?yRL?zqAO59eI`NF-2FXBhNuvNk!?gpF^!-Mea-prweo-g)ReOe(r^l3mq|sCA-8<DF-FR@t;0>;ewTDb@#P^5Ip&2h@8rqIsB7SDDwzu>c`z81>SnNcqth;(;b!cL%u_nZWh%8hAir0zv-6bq<fhhgm15s9rqNJ+$`_Pmi!9mTE&3IXWDlw2IWt<5txF^`biuym<elDD@25dazI~Wh<lsp{>CQOJlqd*B6Kibm^av^M7Bh{fx{z`UYW$oCc5UK1-0Bxa0u00rd;Z1DaEYLjSqWSVi`b78%Ew-tM?-Cp33Gyo72NZ!BI~eTS-Fw9#0&TY}v^V!q9EIKeTKp>5m<_`#%zNGtd>=b(uHs)it8mo{Rn8P+;#=S7VWf*}^h~_Mx=BxHCI|g+t0P8m@_5aIN+X9uvaYTo{p=ir`s}-401~Wyc0=j>ea0wMQ0X0)QTz$(XC^oX!^qAbZCNWfkBQWpgv2jS*7m?XARX$ARTIJPqO;N}uet(`yn~>{a}=u}7l3?OKClBxzIT6D*lLEUmqf&MY6Rz0n#dxZ-c_|D*CqjP`->sw}4x2~{W%rkZ8~VVK}r$CF7A(n1eSGo$}xTAj*V*xTg!EFp2tt_^k4GnlBWPV*IcMW->cq@<97y&&AKEIjsfY-gu~3GnPQ)>uBWnG|}|AuIbN;*aHWIHChh15MGM@xFa>->ObWwL34G{=&R0C~~;vQv$3_E6!E)DDF?eJGI@WkMey<Tp+Ioq^9He;<f6i$;X!)8;X1kz<`Pt)Y(AmmUDOz0UnFl^1AT~HXQlg^jvGV{c=}qw&Ax7Il0Wb7;JhN-lOJ?{$d5Js^=`g)yX1<gn-<@MmVLwNQ@JrlU@{NJd3s+_shkpE=I9{s)7g|To}!fHErey<FPEV6XP#aI&KyMJ$cbA4aJ)PbjGbdQe#~o-dr^wQD^_VDC}a;XKx2rVU#lj2C(6zuhAkFDM%0g4nbe>8pK`)X(JIDZOvzGUVF=!u>bZHs0E_SZ5S?+ZYAabmQX#x*%ovkGq>nY=rgzs`>ZaA)$NPa@x_^5|FJ&^x;7JB!*B^xrRbvji10?}per>2Ci?D9^JWiZ3e+}9GB9tOef+5Ks+jNxiq;%pVT>VB9+nh?8D>LN1*MT;HJc8-PXxKLvZ3Ot8>_t_zUEf|K`excZ3S+8#Cj<RnFcxTzuynoudg|zsOm0jl9w<NA`kF+C?yij(^I>d!hSQ7lR&hW2u2>4vuJ=7WIR5z!Uk@TqfPJLx+hji1CvZkZ~q#b9ZuH}<vbHdRbL^HR}&nR>!b%cnezfzzE90^6-6?|?bU|TsaaHst#x`33Nd2>{$jWWm01}(^GbJA&6snlrWNDKp(MXfbZ+t-dEe`Y{xjzmtj8PldYg)~Y_0{5z9V{!qfH7i-tPV`ZJA*6WhU5b-+NAdv-6+~b0Yk`61_pt#2{%b$YJ|g3&^R9@-KKSBcfnkVT%x!ivSIPmr^xH?Oh3JqlSV4$`#2lY}FA3_@+3-^vRZ?14$i%p6}8~S^g>qIsc6`D8oQHrGPi02@9N&Gy3p`wsqzG=;eAXP5&HoFkMyrb}1wNdz=%?wF+(P*Z7-uZSNe)3Qck%9<~%wG&x#o*VBXKx+f(gE0$tkvXqIeXB7>Av(kS*L9DgX=3k7YhHCHp!f)$tm<ZK6DtoTA!$?=aZO;9GyUw~)beeDfKUG1av!#~lwB7q8#N%rMVnBiS^5p{86Q*6mgQ=}RL>~Zlarz&tK!U1u15r>{gb*RYf<9s4iKQX_XtsaEM}&?GazZ6><5Xq`e5^}2f-54Rpd1<QTBvbL5tahViI@T+%orz_MgZa(=DRZz6SCGi2*>0?N&<J=6mmQMilrN_2$*r)EaEQGDhU`Zd~z>w-4#Nc8AGG&3eq3p7ZvEuOn<`IM|kKL)y4%0JY?bNzAxQ7FcPDi#*dc2T9N%3$H~}BJCQB5_Gn<aLKyThrmH<=qaiFnWG4@yPa9zDFGEaUpg9Y{8W6!KV&;ho^o$AA;URlZYDu*)esOopaDG*ej!D6d|FgOvQ8~eyddM2ct7T_n#I-7_=`-H8c}$MVXh{R^M%WEQnuoLjpIBj&uP4}jFwm!x`R-FpI2^%DJmA1bIlRE1vN|=w-PtTkTj;X1g+K>HXn)ok65FBmMWZ>XYh06LkKdytNRo>%D*)0g92gqihy2mpO-%6?J^kD8SbR_%@Oi|^<?J~}W^XymewX9d4Ya4<r3<rvZ2~p3C*Z*@j%{yul&uDX@WuR1YW_Y(=OPOm)3S@8haMjpyq8H@s~ykeXeZi%|Lo;ywMUc#K;I12wSM0pzq%Z<h_#btZcHI%%XY+R8dL1sJM0xmVq$-!fY!S=1H;hl5;>PxY^WGF6ozlCBM?M?(!#$|FWbY8xLvW?7XK-+YGW3t<Im{l-%lDvUN|K2fklFV=M5OdV<iYY&mch5ei*}yzfod;`w@6-eP@Z>rvDtmkQ1O_A;@lqXa+`Cv2G6RH>gC~Xxb4EDp9Zm#!sTKaq0rqc4oCm!1>C1YYQ{3bF~tz?`NhvrV+4?CX~%o;6&NwT}~xX8r2DP{U%>31~D|ptvf3;#=6STdc~u$t?O+8_isQV&jPtXIfw+egfY|4Ff5K-;=HD-w2_V_)A_pFWi%_--wg%CA)sI)*Y-#IiMD*PCbvO>4yh3x)MB|Ba^ZEOS*@aJnA<8;(Orhz=D2&o3s(1}xk)e|MZDl>MGVy66?$lhR2@rDH~TUiN}L)Y>S)p4?Y=irO7yUcgbgJ}giCckIWQfGb~)Lq(>I0ib6XNPKqE@d)ISk>B{>Pbzu?($7HH)}i3doT)icg*<>^7Ks=9I=jbDIG4Xla#!PH;DhQK}D(}*ILPJGFfCmAXP*0Xw|ze*t6Ly^pzetl8y(VVXOS!r3NmvJ}YCQJbW8(xQtPJMw{3kgMd>&alsrp(?{QrTQx5caO6PQm+YLzFOIIKdbx2)1dLgGt&Z;MD{{U;&>NXAa(h_>aw=C?j4I<=_2zq6&Mba{2pC#`JwVl3QBnhR{d8Jq0a8-(*VuAYwj79vToX9pFABW^zIE$E*{KO(AsWaSTD^034HOn!cj$fFlqxI1-HBuLgLuQj|Zs)Mk@Yc0K7VEc&N=&)nyLB(xI(d<CjS$%UIE1?Xo@H>g~U9Ah>Lt2SY~7u1(T2C2e@5?~Aa%Bw0;U4vc>?}2N5!Y3oS2o%>gBgoJPL2d0jEFzacSeso%Xy~&~J0bY%clEm_e!LGmSC%%xfPLDjT;z&8(jyA)S`}A~j?wT>bQk}Up~ykY&BK4=8<g~)p}b*Uw;4@BHYj6Bn{@C;7hsxKx5(msul@{Q<z|q+7z(+3^^*ddpa{SR!7?y?b+DU;|DL@8wOe_R&ISEmJi8(C{8}fK#`&PMSr@K!Q8N49!lVX>9n9z8%cqc1O8PEQ=6SxF<;otT{V#ioF~+AW&1X5!lZjy68*`pqR8k3qcMNpo^caJYKjN5@r>?u$bq(%$1Q;S@QiF2}0Qeys#~>HEd2g!nYZDoUOil`?lj|sSs)$}~pX`L5EG6I9ls*1tK|H`cu7246Q0MliDhBIT8h!ZbvKq7mfPIVoR3yEg>tJ4!Q*^z*vP94hlMvFszO?i84+ZOZZPsGY-ehVV1P?pbRYG;-HUOu7(B#8{_Qn>#^;!RklBmf=;UNLKM_Tm8ueG<dFTR>`#S22aS$G3kE~+)hiYz}E`ph;GD#kl(HK2@U(eCn^J^fmRk9`&YP#UOE!7cMc(6C@H3G)?L3uQ7$n)OPY+p~zsvF@CBq>c`|25A-(w!3yLH=Lq7hA@6IR}JyKXMS#4Mu>mjRC|;4U>P(W%kPjSuuAli`$jZ`mNYLRX}=VBE!VD@exl^oWKiTMNL?mRE1E88N8=GiVuED}Z{a6)G$x)Um-R*GQH!*m|G8#M@BCOP!8*k28qgE91k}WPK>K|=80L9@7D-?d*j3ENHuHhCb@6juA^TFrmf+m8ueJ`}>;oD<y%1v88l93~^o3dg#)nLTXHGysc1kLVZ0ZPD?cBw#Lvwq*)`F=JZ|;p>5*ZL^$&AXDQ1>4}FHVwvfQz+4%6_<Bstj=@lkaFhDi{d<3%bQBhxiX^FoqaVhg)eNszji388SHZ6D%*7g+EEb7jbjg1F^U?wpKmuEQY{Nc`)ehbKrJ(5NxT5%`zah@jt!n`XzJ}dcNfV!(dpx3o4;dzA~O%9lJ{nqh!1hX9h}ediZI~ggEw?15L!}s0ZO`9XJbKOo^iKO<tbPK;#o1!6PeJS(EK{dwY3ILHk2$<gZb*ixVcjl}|VmrVl21PIf&S$3UtMIL2tu0TCo~Ul}cS8~s{3!8eezo(>~>swVp-VdblpHcdjASM!(eF9xu{j5<m@iwq*JRk&T2su^4a?cM@sc<V-Nuj{9V>A_0l9+7bon17Uc!ZmFeGD}=?X7SB!!VqJp^FYJ71X5NuKPI#wocq6~Pacj{kNA&Ve9>~;MbGM$3`h@R1e9VR8pI+K{q*2M0hpJt?r{%Q6h>r24}ii{DmxkaLCZ-gw(uoT8PW)kOuZ;4MT9a@5&`7T)e(sbWOTPNZ!6Y75p{Rm5oNaP%j_bxmM!ULHGVJ+0F*C$?mv6WM@vx9%6mAMQABY-L=PlosuU27fF}@1>f@S54X}s>Ho-S=lYhf4PLdspef0fpd+3XlTnw3nYL@BK-vj6Y;P@*_A<hpwa4^uIiQG<6xf-l(FWw1~7u+1sakSRDn+8hD(<P4NNI_t#bg4T!Le@}XAtwOag-qqzXS`A`^afipk=6=FlV)L*hIqtk^y<YNcJZ;1ON#LnlN&6cQh%+Yy}^=kn+|#&OOa~7T-d7QOX5!?bF}#8s4;Z!K!0w=9v;*8CwK_|c3S>>aseZ>sVq`IQgb=+Vel0)dG{15-WPOznxc4{2Q0c|Kvq8D@qh&Kt^4)RRmA|Eu#J_6+ydD^A|MliwD=~{Nhma~-<>kDvhFGJ0$#fG|I{aLl+7=tWI4AU^hBKJdcQ3LH(X^wp1`*RNcev~y`2c`A_j~zes=$5y^qW0nWfVmJxAWliBGRF!{0WOQ}RT;3ywkf1vD)rNZ}T_+eJ?Z#i}^)?4zYhc~M&&iIP+E(vE+xm+YGS1RavyB#g!iX^H<4Et7eNTDW+HA~+h;{{^*RiP9!%k4x;vdbfSkDOz$R<riU@8)%#u_ZY))Y&=<Ns=q?_I41`FE$op0eEd8-N@{$Z4`xH0@ZjZ78vPrV{}KP{ItsEA_S0{|3{(7dC;1Dojpa*DcH-RLX5uyx#hp8p;5+A|j7NEtTNT`7!}E)|PTgpdeQ-&d8yujj#(<o+Oy$vje5cB>7qB_7aInnl3<2kM+i8*jhb(ha_WN*IDREF5AmwK-ogbPB7S-6!iU@Rr<9M4ajbvsxsbip01_rhv5%2UGVxDp9#Ci$jaGa2T{<65`N)jHnN}r-@`$=o;o4`Z}qw^L6=|ergWf>q*ysr*BwFwK-AiS!8L=JH(EK4rM)%=3JcAaHf3y4CqAk+<;TyR_~sDW#d+bNSicN=#(@Dj8JIndLVk<>Hgl4UsZPOCKCR!QE<(jQdg@W!(XU07;rjDgUY>XhQ`JZ<BI@IA-T`^kMnFoy!l^z$|*$jaklBJ?l@<SaxSZr(bZ%)KoJTFfsU&R&XPyp$JGyoEHLAJA6lQ~c}snj)CudaBYMNIm)k17$JDb@$yh?RT6^Yvd!0>A$N#@>-1h>YfHnSLa>CLhaLTImi0q;r;9U!9(zA0M~Omj6)hAb7_^2H_#A<ZQ$SmnKS1@Qi>_}w93!=6PZP1aq|;#`BD|&Yox*RTg7oG=JxX%(()joBrx<>2T>fs{|r$shPFO%q~DjS#AIdM3L9*&F|uF0OIdcf;h*?#@iK|Nx1uGae9;dgvr&Qv`QmTbcVwAbbO?you5587an6^n;QJPu+Qi+Z`47?7&R>UYv)L#4Ks4$nN{Tv>;rR^$tg^YLi-C_?!hk|iaN#hSh1*ib<L4yn1J+EpH@|A4wf)IJ?IwO5SbU{Dz?6tpng9V3XI&0zOQK=Ge{Z>w4&UYF+3~R6Vkv5&*wA_Xs(OlIodH~qb|Pw?&GEI1B9I}DRJe}W7BmHj8)gr+O(|=k@B}~_MmJg*2dAi$ebuH?1*1v=x;*cm1eniXB^FxLM+Slr6p$~U&%nsFufXg7;nEr2*MB=FMTEwpC9CDPq1kK2R&+_d*VOX&-CvooB2+)n)e#hNTG0EZRp5X&kio)*g~dX;R~zU^IfOhRjd$`$us)z@^2TY-!jHqXqE+rlx(PyUd0>{u9+<^qHp9XVVg)Al*Z1i_WfaE4`6~l}+!@GU60lSwB!Q?4FPwV}JQvpo**;~s(BgDuuV`lKV7H*tL+d1wA))f)@O#AInHdvtMxlcUIyV*Lm`(h;y)uK?C7|T^R(4xAx7V>~0)a772=ddpGBL2|a)9!?5?;<q+Q8IKM^`Nbd$H`q?##ybcy?VXtA(emMLzO_Dbh}IOi}!e>YXxJJ{+}bNq)u#r6j>0w2}d5W|cLVaK4QQCJxT#i2Sx=VhyS4R%7rlg#u6Mc9@~%0FJZ8cbR2_y6Z#<UhD1~ezA>FJjWYb9lNFwAU&lkS@xYOMZsnHD=&`&@SIIy1qP0)XQ-lM?IIKs6CUHI;YoPNH#o(ybdsJW_*XCh#rcu&-D0|k*Z*cRUb$0VY^+9{iSMX}CG6n{{xc%{@Ptx~&lzSH?iqz}s?nu|D9M{1+qc{c7!Vtoy%V)`^%oJ-$#BC{-E8iP;VjB_Xrf2l($>a{IvA841j_h4Ek^K8hSUM@im&m+YQB~bvQt#K-ov*oFgEP0FeAnw<B@A%eI*zT8)FTfM)4WWg5>7F@sU!>BxOpnduQ9r<$mI@_|7oU$O6Fvu>w9nyh*cFO!M_a#*RGZVjt6TGJGoA*^X)e?MEpV%>teeq0q;}t-yi`IzRfuQ%wsM6m6haHK#eTIjJf(dCaPM@VQ7}u^b;2b9OG(<#M^qiLsHOT<9Rc#f9Wk(LgB-OZ@b-Joeu3Y{{s<ZqN|P>}QUq2iBSN9bb@2(yC(dn9~APk-;&sk4l9JAXFDX6J*jrJRWKQ?eSE=FbfrP0tgRwQmG)J;IlE-std>Ne$2TSjieB$NntXl1IL^+4(vb~c}$ArHTV+gHsIeD2jP6uvKe4oMu89$3iyt^zn_F{-&_ScwhMR&4DbL2e0S#LWC0ixkbys3O2X9sEnpd-f%cYx2VMXN_-HEc9fA>Lka4X54!AaAnuuud6Q+283o!dcZG|aJK9QYElpTlw1Vye0+%L743gq-nG(krkk^>EpaJM3W5O+Z!fC&Q(lZgXMQ4%$G-G$b1s^2XDDmG|Xh}RX*T%|I3l;5oYR$4{!CKQR2R47qGL>D7eFwyWQ5D*hbX_M^VsAW>FOPE2z5}1vg|8p=t$?uq3^1EwKV$i>*g9#Eq@1(zf?OAs0Pix1}bwB3TT7%94(zw_W{3a#jUT+^ge)~7)3l|wtLT32R-L7Ahjo&-V*QCpa5M~Z2&+h#{?|!az<o6iP7TY=Knw%ctN9TVNwsi6xM}F_GwVn^%wc{r{PUl{0&b0<(cY}~6w~j9P`NenU7P~ENY4Y2(zxUE3cYEG0x^vjv?lJRwh{641l;6Bzgz?+HDC7I*3?t;YvB<Z;$Pr;TWS9T3eU$EHyNfSnbllI*AEkSdTgs&@?e&WfMvWv}#YD6WRR9bI8_<k}W;5`Y8kOyn>{kVeO*-(y_F`JvE_HfUI$Fnkeqb4CQf-=y=TqOBrU(v)qg6E>Buu*aVVc<D-e{~ABSXCI`aSlal*lGK@gRa^Avl<zAVPyIV)PnA9=XQQHGbzjzLv0IjNs#MQ1-X?qJvGwhu<wD^ydvB?0=3C5&ok~_#)(vF8g16E+czv4MKPS?fHB5_F{Y49J2d=Et`7@ok!{JB7DiuIY$W{l+c@dj%B;|V0-I_QM!%|8|X4!Hk%)60i@XplW?!HIe|bO#WK#+uuy?@W(L;5B%T=?OK}jf6BURDk_06UDJ3Q$G(RLJ2xTmi*zgC@Aly5+aZ2FX(X<AQ1}LL^Fbl{=blBhpK|&#3t{R0a^UdGW$~CRRHJTm4)(-jO%k}o!rEAX-YYY1|%%f6SUqMS@RW<z?sdPf-Mgz0EaT4Jmn~<;&D44JlJjg0|bKl%wH#h71&E0_nj|mb?jCPlzC~7H>iAg?L3fm-`s<S(FhSY-dF}pD)?TEm_1?C4OjpR;g&bfO*+qq+yR-jCmlF)Z+W+*PYf8cHla&RnjdqkR`&Nn{L==`tAM|Yvww3<j5p@{o5w%;_qm+H;6hz+e=V?a^P<+W;I)s)dcx$~SJe#pkMHqUIXH=@<s@O8^2=-$?hVYUbp-&vw5WQjr$LnIREO6-0r)LkN*n?qnDrO%yPpO){5*W5%kApy10^eX7Upl)JYDa;09VPPR*bU?RG5&hb@);My5k!9wGV7p3DA3%VFBy&%ZvPr%|dHEX5Dv}9>At=%*-kNK74oY4I*-2dH-DEpUOc&iSE^KI$H)$C~W?yN)ZSvZ++RkNyQizCRHGm>3T^;p^Ruhh7jOVO2h%{`ds;M5+V@5=nm>5~8@R*~$xTw$z|Ex;WoTCqqiwd=<u*i_OxTqS;3D}3^k@@JwO9v7M5)LR}5>=I|j2%fY9V!sN?MM@F)C5wb&MJjryBNFDjzAv|9rHq2bWQ=z!P#L}{Kq^Z`d21?CQ0414A(uw&a)A%ls7g=W+w<^B-(hldNEpQXR~Tq&St*7bQ4s~kG4tQSqm}C5_K|I+j=!NcQUxTwV+-}w|U-B5;_@HTGi0Lb{`}xy6f(-3ZxWh(gvcytc|VGw`OMFM~*GAl|FhUI2%^>nV5uQ)Go(-O~Nt`3&aD6h`FALBifjm%Otb(0?h}PahXU&F&!|_=wq}Q7k+3h)oQnlagY6ld_y0TyXmQ$$JJ=4pLp5rLL&15MGW%V;Q`_wQC(lF<5`*?2`MzO#TI&1mVS&#hj3G{g(X=)u@-Eg5Mg)}y37Vec|fb%E;K0ASJh%jLlvM(ba~{`fL(BDG?+Ot892O?<ZGj@MV|}f>cGfMU3X2+k|cf3;@2XE<bHNQf2pEX?@RXeym_>|W%KLU^JDQDxeT}UtvSe)5x*&NPJ?TIO8KRmVn4gte0=8Iu$dgHBI^UGE{y#^u8s`G$6<@_Jz%VApt32ORMr<$0^-r%iwg)NhKvXbipMHQ6A-N&!Jm7IzK_nVe(7sgtejt1Hg`R+Oky~pt;v7RajAU2_Kcl#QBmL4k1L!(_hq=yee1g@y=(sMf_N5#xpmTUI2g=xd&7?Zre`r680VHJOw?cdiSx%fF`mgdbg|n@ZyR4*ZuIz0!d`Z>x37(4XuGn?ZI$28m;_g&k*#rVp|9l%#rCN+Bz>4ao9A#GqW_m>>9+~dT3yNvjQaY81=kv)<Ak9<h_&Mj7m9&_fiY!O>rY(Q<mdBYhFJ5Vn=_$7qx;dHnoFhCR*?5FOeNmQF*(!oeTZ3*D&^oz7#J_poJ;02lV2`Tqnn|fIQGUc;?6@n2#IEq|H4Q<%2&<#lqwo3-a47#heAcj1z?UsA&ztb5qMDDpmvwL)iN*5MXS`V4LyV$LZMY%-i{@c;lI<tS{-D=;)q@w4;kJt2Z#k=s)T7ylJ-@A2RA3RplYiX#X9}6eQ|G^7K6vj^0Awq=~*g98M;&e62L$N!#E}b-I|A;t}hR!e-*P7g_#`;Y$pRoEfALR+Y1mr8IMb2tS)UKx|hopk|dtm%8f8ax!<DO_$KDWCY7MEOF7laKrQvrALbCql%@-&3$P3GnwOmyczAH;Xf>(}Mjo+lpfX}FC3RcD@FXTpAdpqvR1kjI9F%xdvFoNcKp0!dt9QFJ#wwfa#i~mVdPQ7I)iih20@Z*e2@rFFQJaj{E?}@MhJko)GG0g9v@RD%g<%Oy6{)U<h%OTA4#YYgb2K~DbHV1wrlmu{2J6|AhFYRfp-qy>^`IqFg$WOwf{X;4Kr0_Ti4SGC$*DB&n3$l#(uwk#`@?gOQYef-qI0nHBj(|7DvaZqAf3y`NGr>nl15c+HWbEm5K(Y!IM?KSDn8<?A)~7f)@EMUil(U;#a2)dmQ7$8hFv%ta{~fwT4{us+en=;``S&+#{-KrD@bJmMNu5AWVu`dQ>nZhDha8-wYhsY0TW?H%5HHkuBvs!gZ`0=-Fw~vQRp->veX0V>wyH4K7Cg$KZI;g@hz9{sXU&S|E=8OW2mnsM3{vRSR|C8G3Z&x9{Y00e{8IJk(eP5ewFQI>28P{>yPez!&>(K1>&L=K|oeDHLS)*2ozmM93o-i8QOMCh0(xh%n)Yv+R7yKDnZ<(9>n%%wI;{nN69hCD~)zTztd9bkaA=Zng*r(T>HUeyF)U&Z%61Y{=?TzvQCpjE$t%^KPXAwwm2^x<FIR2)j7<by4|n=02LcX9vfPgk$-;D+MhE+-Ax*ftbsH$e$a@PQ+-}lZt<Mc#u#_>-qwB#u3V@Dd1|E*00000gFpZn93-3w#L;Ll7G`lIC?6C8h|<Z;1Pa52s4#?85X^84Bhnz^01yyhph*DH!l<|?7Vewl(HYlNh4gLtHQolGMXWtlkZB6&{=p?yG~X*a)o&=-&ss_B1moMRfMv)Va6(`E7>PJh9{?4RBac(|4|y7*&=B>dQjEiQg|e$~JDXqZxtw8r(pk0G3l<EJsBr3$T~KK<$YXFcsThqQ(YK+J&Z~5~1Q-XSsuOhIs?nG_(a8+}!e%DO3U@RS5HQt>KLzG!Ob0lD;uFXnVKO+m$M2;tgO=eD$av2@iZr@-lqRs9=fa<j8_?sNHUdH1`@(TC;?ImtfeBj4$$(qC4aC}-flhAFEMCz$6`((#2lQJ{ixt`N!%w9E6ID33TeJulh;{E?cDOu7GsC=4#yrxis!gfzo=Z@pGJPdygYsL%FqPwfK)A$i-d3jWs|O*)n^_q(9+6c!e)@jww0mu#oQMar;Lf0*V#*owzZ2xlql<2OOlSE8+&UUbPyr6pxWW-Oa8y{ZCIFq$tADhDLm~ZfWg9}VT2>C>qG00|4-qmr#Gvq4t)~qE9|a<v6CDw*R4|y7?v)_fGX%onwvX-_c!W1_NdaQn0s@Boi{&AAKLYB#k7sXn8S(zy1_+Y`9RBXr6^(9RB;JLr)%2ul78XT@#7l^*`RrI<7lm5$sMvi!NxV|yTah;D#EP5%Q09!Z%T-^sakCZf)+HR;@pNF589wJ2yIugonoGldVjpL=W{ct4_LblSJdFj)iD2dng%##)EO9cDrS+?~4lGa^y;aO*5Z#eZ!h?E`1{2ml5HR=sLm;F%hP~IxVQy<j6DggFs(vwDL~xbXJhEeIN_SLqwkpw8ikM%*^0LSxc?KW-_)6;+{=;DfRys?!3jy@L#k{A2rRW3+9sy>67Pn`m3Vzg|!ChD1XzIXX;1=3pM!f?jGAbA8pRT@J0hJl!5bNabO$faAvaLDUG~o>E3klzh)#j$fEytySKbI%(#CQljhZjrn7IDfb;Khv_hV=RT+JmC(d7a<>!;q3XWOtTcY0Tv~!;P^bi{PBfuW8UG1ufO`$E%e62^i@&K@XeQpzh=al#)|`*d$z9htA%?D(CEc5qivpl2=2@ZwQ$~99^jtW>Icl9uM>j53r0yBkY?CxW>J>ycQN<yy{I%ob?v)*Zml0)<n0eNADH`omfV2hPsJcy}Blgsg_PMgZV*tgT9IGFdiZl6eFcglAPZNr()L+1`h2=HwLx-l(bcf?07PB*%x<@@x>Bt(O+B%kB}N4A%zFe4ge}Ct;<Z)yVO!g?l+Gj$V&#(3-iXRJD7rr<Vu*wzgaaeL$j($h$Gkoa&nbOXBoUewVpz_M=~L)cnY*mrS%JxPy9(0o7SLlcQWmVR-UEQTclO9a1pD8pZXYF=W5mhOouxhTUW8-YMKJRfVX!Kc@t|j&FfJQT}1_SUGRQ)rcg8bO~ERChEf9*So(~roG5B6nmQq^>?=0h71~%4AVp@3ZBAU|Q2qtHX@b<d{~DGzos%7<*bVKvigpF{Xfwyk3U&f=(z@73>$5Pu_jOzDK0mQYI09Ni|5tt>dKAiJyFw7uuKX<zO5a>;T5<$`LcHr*^m=fM@IzO6!p=WC4V35ctT3kgdKAFqv4&oFtlkB+m%)QAU{APb`)C=)!V{kuB3@P>=Td?cN#>+_k3f^kDA2o?rE-MnYF0f<$t{2HOJ^WDXq3XQfU0a2`BjM8#VH(<f55R11I2gVlIxkJ1USK0O)+aM6|3nMI{K9`q6;C~bFHY_bHhjht}9x8JyzwYZu12<^jtvPa64<Et^+fYKLI<mo(tzu@ye}iZ-E(Mzor0SC4Z+vH1-1A$E4IiDle?(<ebz{Za4aJKAw$rES<V<ahh7&!fQcY)eA5Q7WZ#Czw|##BmhxbP{nC=(?lcA+6aqC5nx>Kc{tcZH7MdLfxu$+=<3}IhImqA<()ms_ii@@JYxd`R;v5J8R_h<nZ)8*J{MuyP21t*V`z)uiX&U@MSy2}@p(Gr@IzFSrrs-qBvx!yD+M`YgEhp%a|vD`VLLDuR}di%^X80~^>+u>w{bZhF-b%N40G95u4eTO$U1N#<4u*XAs2WOr#m7{l&s^<!LH%0F7@6{u^1OLStVV<`AUZFhym~lSt8nMz@jY5FXUXNsqjn)6l?KQjH3O`@HxJGgYpg_6aq1A!E>6Khg|Z&adUB?5fuiO&DElk00*V2aq|G!T~GUvasf$ao3*OFw$nTys&)~wGx*A)xx=|Wbz+UU9ku*um_F;fe0SAS;koD`hGFItd9*hpQ<ei1!r<4?LG*H|VN4Ck?H+Y96su5R#@awXDK^lJa>PZI1<%XgN1m6oqy1M+^bP~#^)qZexLxd9^4W0*lwoBWEB?Q31gP5(uPCa>t|)Yb-f3!Bs3I)I)43&T-nd+=`*xz;rvZsp0eZ*lHK9)yq0Q^#5>!AP|LuXZ-tW|gI-2myWu|ak&_<Z?V(`HPPeA?fr+Mi7z602yIUoB9LeU9O8zqSw;U~HjG5=M&Cl|+qT>-#<(wCN1wbER%99LB<F6z0Ri}7486ale8h^eivxxVw^PcedJ>{JDqhZ~JWiv4BKl{n;)mjPn;yq)YaW}@fYOt_n*%8~IU<9u{PXTSw=|AHs$`V%Hg^tvL)gEk}8i+_nGz`U(?i%MRNAz^GL%^ZiutKU+D@*MhD`T;+G1f4ULGSX;Um}ibCry}kGrm!v|RdS9gf9R1E0>(?$&wq&va+FmSNG$6vNoMmcG!mFo$)M!Chs;shDFI14WwAKm3{m@8%w{tb)U{>At3?E?LE1abxLC|kPVKH|ZOARiQx_DYpW>#0X5&ppni$2b>meO{A(_uK=Rk3UOPD{R??{hy1yP-$Q4!{f^b+$G_L3VujZ9>bZO6V;h?swXED{|ki?D!gFjn3lV@yEl@!jtJfj6>M<2vBiNs+dN%-A^MQk$eWqyWK&!h8OcHv~2A!Hql)YPKP5=aYze=#-}Ow^GJ)jmD>uJjXZ}Fi9f$=kD`j9Kpg<DulMJwwkq|jZNW$%vwmj_(s(79}|~{*(A9%UCNPi!tVob=BCssPY>?WnowJutrhffdlmGZ6Ihy6He^`b=ZF$uhUWGWdD=ZfY4f1C5!xEG8hXaKtc^CXI<$ro)2Q%ssTF;nBxfkT&+w;x=#*_bo|x<#eVe(iJ4opP-e#M(%yVo%z()Pv#qG1!DE$Sl*4kS_=NPw-b`lLs$EJ$gXKOsqqTD|B!#a=?gKG{*8obL@3e<FOCLtYj{dfsbW2hF-;H%Wb2xsLM^s_=@(u9n24OWu0HHsWnnIAdWUZJBZhYiFc(z=-c=2lhZFi%nExhCQ_MTUB2JHO+Lc%U<;4H|GDhw&wfqFk@ZB%#GhGifD8WCgrssJP%?yq(54$uzCw7U4!qaWG5$waO${j4ZL6*W{GlCP;VuGq!?H3grbqg2zn)I^zqBvxy?aQ-_`H-kvHPjkqI;VjzzLYh%SMFUtHE--8Rk*9)pHSS#I2FejA^q22F^pz9C|$Z7$Pkj543+tUFYfjt5W(MsyQd;0KXoyofhH5@5hlc_Cq*mHI;*z$UE(n_ps^0eU^R=rvDsPFPzXf?nXyY71U0u$e7a`8}AlUt16T0Qt6VRWdRW!tVBhA9}?9SJ}T=+DfSlbqY>MkQ8|1Lv{-8E&i~*vl9U7$k-7X%>V5z0jZvh2m#Q;a|4(e)fFfv#8J`jx=sx;y2u+ujS%<^Y~yN3w*aJdflb0J>d8n!0-s>1u3A`PTSfc60S>IKBGWBEBlBFzt>m>n?q$}|EBVQ?TQ|wv0Y*XsnOO+7y-?zQc=ur24o%CM8VlFJlYC2_YaCo%+=b~j39o7kN<q*J(^v^<O;U6qU*0+3*p3w(h|6En~<w&tDxIob;`LN!81;;6vu)}l2gdA#M4`pEoow>EjJAZlfi7^u`iGgbFUzdawR-IAk>FMwpb?CEPOe+cGAnbQLo_h_t=b^E<PI=%r#FpS9kukpQMo^u(b`kJ@e6U)l*~@OJom6cJXmm2RLkZs_O-!vwV76drbOK&y#nH`mOQ_a;Whe`=f(q*P3qs`^&u-;G)~j=Y5_OM6KC$&;tRbVkP{ap~cf0RKc!q`0@zwm1yJMQ%`r5V05kEbt11EmGN^T&!aj-yomII6dcuUhC3EFC{o}1O?W9P91Zmh$IAo(x!gXkt3fd<e0ALv8z08`gq@S6%U-0gk=E|Og}Vac7MKjJPxQ(XNE;lr)^6wu>?p-p3Fui*-X6F<JTo$sioA}l{A$rr`+CmhMkr}k178{Pgp!YWCD!1|E`>N&$O8Ozmwq|z0kq<Z<z!eMjZS;HeLTaN*t--BKZ+*6bJ;H?3+&=GX+vp2FBn`ZMHy~~K5AE(@F6aj(FHD%IIvy*rote0VHpoo=bvugc9ox26ifm28g)1$jbkB%0ahS64($YNE<c=Ft;%TIWw=b_?w$q<2n8mLGB$*rb-O+3u;$=f1ZKL<$k{Tpso=G9S6LK=jsG1Kjb~tYygpmOITlHGI&=Me)l)MsAR6*z_@re$tHOr1M59{FM&^Ir-uTA=g*0QRL;>bOvglvH6d2a2g00ZMbNb%2W12v4M{X1+h&l43e05*en?47UE9+b1FHaE@ffcR*D=4~SXYr|z?+P0ho{ykzLIEB|rvkI2WX>X3*&jRM<hw&HxIX*{5FV+rqP9V+2@IO?{3I2=lQ3<q@?fr^?xhc&*TJYOta1nUdUnlh=y{!c$kAYL7;>`XDy)!(@Di2f-=bWh!G2mbqTw^FK-U*qpbNB)xtHrx5<>NQj*L?tAa*n$fFc=DIH;lfAIfATW9lrq!V`jCnXaCidnN4Z)+bFsozU;w?h18@GEE=Ayu8Ql#bA5O?Na%UqJkapfa%H+E0D^|sw=RJ?$y8m1b4a?veEK)Gb^?b{{d*vaTZYoRyC8>Nph0qPt6S#;12vF3*u&%oaO-GR%o~nGE9)q+<ML}v(?OX>oZM)hc2QA2m0lAFv<&BnqS}b6S#H_P2er%;*e^XuF^g}Cn=T@v>+g5eVd)x0?gwgJx;p%Ku3;5^IyZ7f;|pgV?gLJr9*avLH2jiixCMU5Y@B5_GaS00#{AOsi7nY_zy_y7ta6`<QN+(R5anjSHiKq^AAk_hIhCi8da3YA=ddD3RfWzCs%Xe>@pqL>hi+TxIN)W18zZ1u3th;b!7SNN3C-?TgeD`D(B(L>o*(5E_MAxl<87|AiB=x>M|JNuM_(I9l3idslc{D8Ty=l3%{p79)w-O3Z>BZ19~z8R9&I~sG5i=Y~3-^t~^X`dbYr|{YA!95WPp~a)goLxpJn6ULLw<DkzJH3}a~Xw&NOdZ-V1bYy_(52{*z-vv9w);k)wZiXB%-C#zMm$7_+kDRHbSz?c@KFP@Zzo|SnbWptvKX3NVJ5yM5O*$5eQ^nFtj6df9`)u7o15?>9UD(%#jY+k%Uv^`v7+I+&=!$7iVFRt<$xLr0`iv5LlR(t!dBF+xChloz+D6g0uBx@SxRdzTJ;<Zkl8}Xb(X^0eFo;Dk*1Ox21kgxvXQP@_L)qE6`MocH@MtVzgE-JQ*BfJgtC{~z1pAq6N(qGZqMM8NX+pVR_Kg1^q$3FT7yhr<Y2|zN?0R$BBn7g4_agYypVKaQ~k0I#RbUe4)Nyb0Rmhngb!FfOC2ITF<XeJ8(5(WL(V-N**-Qlr;9)oW*oL~K4UI$zF<sbYgokL5^!QmU~lL2e$-<(nQbNI8*%F9))jdJ>ziTse6v$=d4Y8>LebR~Jo&7-Uf23T{3R~S2NRE^`pIh9Gn$t!=?Mq`bI9F1>b;ILe><}c=%mcVU+LwtB3n&PNJ<t_#lc2a_HUOL{8t|2{s&wA(uY|}^wTMT%{>(Hy>MAL))9|J!7isf%7mzTv`U8?GcO1x9-J6xdkkmPL9k1@>0h(XOTvh_s+Fs%je$JbAO0e_OhKW)p6;f0_i_=K<NxB}bjD_H?yND<KP_(f$f)^8g*gzt%UvtgSG$nAIWfgBJWKad@MSr1K&t;|&PI`b%vpm-_(aVy?sNm3r=iQguJr7jL8H4{pgxMTy9LQK{0k(*aDpbcXf?ZM&`^_I`0cdDJZ$mr}4o2@YAb7kt|kD9(DUbWBt?UT~h9<X-6>!ybQAzlk~b~FZM_A-YaUaWiArA`d+Qtz~m?~oIsnaWIVHQz0pP9Od_ogWQ*Te)%2oR<M|i09ZsZ*w8-%5|J<8D|+#8rXOCAND4kZWCJ%mb+F>dJ9<{C~<j|<!Z@{DbXl<X8Gf_n}iGKt+`Ud*xM}mOONnKUEj~iOoo70bW-Cgf1pZ(TEME9RSugLTU53RJlT74^A6%9Vmy8v|2$$t4rNN+7`_V~^{g4oz5i8R(ZT?zQbg~E5z9O2*cmop9P?kHN;93vks3H*t8Yo-yR+|CN}7MbH^Eh~h_Ve<f-_+FYNs1Re}vp{ua1Eu-Dfvr+3wST=B;Tx?yD@><QI76eUKgh0s#Bg2B~S1i^&1kG}3EuQmJNgj77)gLe{h;3<ueck)+2(1Gf9fw8iu9w|cv6c@~J}Z;?uJqgfeX6sjPZs&Y>}4OMchRC6Zg0~Wu_JORio^<MtYFh?_{Xd^cgRZ;m>*XjcvRFV52tL=S3HjJpM1mT{5b51Ona;J{Ib@Mlg{OjLqFis{I2H1gWPBlj-84iF?;D8I^SU$m{srX7I!toMfxx-<ohvMLKJ?B~36GP*|n0p~^EC0I90oOvx{5RrEMVgW7Xt2<%Kv@Rs9@%$&(xhlLB|N^JPCT|TikiOeOZ&5n<sJ-@B+%+(jPJ!rqW4ywC`ko2oDZpqlN3=jOs)OTJ}ty>)kmQKK+MA$iagv<#NNa6MEPz6Pv*k$QnO_fQsM0*i7%v3?z(Y3gzEUVS&DbTR-9rj_ia%)7Zg;HLW<dAa0*eN$5ZPAhre|qaIZW+-qQ4eJs`6o-gAy*2LTAD#I!m<fkdL^*9hlW2$0JoZ5aY;Pame;%EZu<Ko=V$Rdnf6M#*14yo|7y(%4sSVlk{;2eGR?EyidK=mTA$jJ#41-PK!Pr`d%>wQ~Pag4ewx(Yca$yMl7A#Z%)e(=TYPx=Nf?*Q!=l@q~I<ApIfo#fonQZfLrk<JJ=UZXbX4=1EVzWLExe3-FEvoEx2h0|x`bD}IbvbP`C6#Xm&(ss|Qyg2W@3T%x>H<K0M>hf9?TY3pf$E2{XY3cc*O<Ai+U+g8i0aJ+yGGd9`18%)kboFau87Z)=$GFa!JYLW&r#|5L!Z7i|q0K<bpdlFgi&ES(5CBX#})k|(PHJL0eM+((IaEi-BeLeMp(=upr0S-ke^SdDjHY4cojx5o2TMH2#h4t?vnI>ja1yr5wSk2;yk{htMo4=ui{g@lSmBx@(i5*p20*Z+xx~v-<iM<`J0iZbKAGF9R6R{eo#uXzf7R{B{#azQ4^$wD(rmKCu7~(KLR01-nP})yY7h){SI?extuGAfN&|}c#0|Z+RF1IO#+b~jz5(fuUv0^HtaxGGd8l61lSDLwf?Pw>z;!0qGMi<pbLq_!TP;lhIrZq#56t#lCCOFMYNw1y~3z4YjEx1?<WEG4~d6xhTuTpOR`^M20(-b&B;E#{0Xkyzis|>876IdXdAXIog$D@^t1Sw4rClwA0O$qPQh5xbdBYE#gpwWufPo2eCRqtqwej1>v=)#o=X0y^Gjx;^8D-D%h=g9Ev@zL9pBrzg-I`A)lEH-fp6vT?apvV0d>Hi;cUX%mu+0=K3903(;h08f_W`rI+k0j|u{1)ZDV+#v$q%$RvM=GTvKNge!(gH_Z%e)U<>6*E<%Lap3my{N73MHQ0-MavLFC2Q)<IK6<0<NtQ1IRSHEtyLM*V812{&I`U2!7Lh|KI!sb9N<DkG-C3<^Z#m*ls~`&sDf@ZoKA}GB3iY#}g`sKWF|6AEClwUs+1VY+{+zt{E_(W=!n6@~ojuGi6s3156h~DI$i`O9SRQFg?lZYF%xOnc?n;c-#rStnW#MEw$`Vnviy{55PUf*+5^N7+Gb01!lZFGVf)cI!3CFYQU>EyscN@wUSO9FEC|^!@8Sjj^G6NG8SAzvKf#3>zA?(O7%qm7L2mcU_$|7IbcY!PmUK@5rmS58{CqoJK{f?dlw_|70jgpWoX!H-hm3dB72`8n%~f^J$B&VZa>du!i4|;8Ue})(=ZU(_rPewTy&*8Qlf>_4j2e@>sKee;paRJ4tk*1{`m%oajK1(9i25Aw+K-w7E>1LqF`@LyBU-`mNBb!Q|$BIrLN{+Z2W8g17$+u3?gVwoR7ow%Mg|v1HgQokz>sd9TS!|)7$)o*z4o4N@5EQm{t0E2RC7*F(c(TIOTW)5A{WL)-OS*rxICnzD9@uZPGb1S*W0mKhX4O!&ojgkZ5wd{|T%BBitsOusL;IU5ik<m&44S!%j+(@QDZAdL>FInLXGOb6%_L!XC88DjCHGNoBpGsOMoP_GGH!Q$M{f0pY7f_*Bb*WxkQHm;e{HVWTHSSWT{V#Q~&1xEXwi>W?=Vr5_-vN=f*eYb}CKT!?}#%=60)t;NvGdJ|$2-w#0SLz`HnP92-4o<*VPyoF3%tu+WtdA$vZ18TG<sil;?O0Eazn78*DpPvyFR+6YYAk-McgV69_Uwz;HwWUUUbjAx@ZrL!ipU`u&ay!ZudCGoyTx4V|c{Dy<?1oK=;5vv)V7u%+-7mKbAO{Yd6>8be#i~!Cp614M!r@{Pl48{>HDD7_Iytxn0fd=g7mKV}u0eyQF=sJqb^pLImAOOF3XsbB1_eQ6II#ZfOXK)f{l@)z1gkB&EvWEoD!*{^5%H1vsvVS4_7Xj?vJC92N2IJ+kH!x&8XKk{k`X>wMfZ|;lb<p0-2G-aeA~pRI+#C(7**!QM7K9$rW30|gWxE(<gFy85f3+X&v*-VY<Pg}UUKeOE+U+$b(2V59zDI;K~wB5I5(gTO}j_k1LU&zdXIUvw$=bW#X+d$Pooej_ZC>Gv8Twoyln>0-fp^T642|gNA(QQgaP-_cUd+t(BJBXTVg<68a*9ftLd748_TXeQ^7ObK5SL@bQUu5`B5Ox-pj;Sm~~AKg{m%W9I`Ix0T!E?CUn58q!pi(i4z;ZefCSjK`ljlMPIEE6SQ9HA>kb7n83uAv|745pQCKAQ(Q0y%*f|Il+;Q{y=N{Q#c((Y_DHXiIuLyKZB2Z51LE~T6d{1kDFzJQ5?Q5<q$p_?!+Rx#Z&6=vCX#!@5V0itiP&d1c3wNe5FvFKjVi(?M{8J7<dacG3wWggv(L15+~$#oI}h?Px@K%|*J1E;!p!!084;_9=fk5hpodbIp}tp92c=xJWpMC$7)*-?h*j<9Q`Mv-zqwZ)8&^$MHX6G}*o6p#Agq)8ZnbR9*67|}z#jI!9)|gvhSg!j4TyYo%b<D~c`8N!5RcAoeM%R<>RP6WN<{FVRL&Yd)@pEU1{8)sktEm*X?0JJkXe4x+X@@i!U~8>icZa(XP@)>;g(y_`KD?E4z}Aj;qs~eQBtYB;T9KMtytsDZfoKp{+Coubt>jAQII<2;>cxn+L`b*2m7hF+OLKmldWE2KZ(J$<*22ohmywy<8NaFUc3-BqKqLSi;p}DHfs_VrBCChe9#R0MLtz=4EZ&v-iqSfz_Q{4rIQ20sqx2Ea^&rr$`(Kz*`WrRLz^rLMh}^q-x)==gHa?>l77YCNcyPHTEn9rL9b-dSQHV)4-)6FsRqZWBeT0SeNZIOR-;it&uowxX@Fjn{d=XTgd`lQJc+SKjfmich*-3clwcPgAXfOmY&4Do3S#`IZsrugs=G};8!m$g_CO-~HD_=1Jgwfk!<R+5Lvss<{OpC_iX@Pag(Zk!Y@fP2{lW8U&FpG=lCJsN4p#L>y3u(&xnXwcA3)NrmOzWp1*Hmw9d2T-Ez~dXr~$z)c&2(HM$FTF9dsiZ{%Qi`#&pLZTxsiS4OdZ6X#ThZtv6!|lo7L1aL9Zeg@mBBsNz`IM0C`o@*1_G(E^$W>Q404jDI#sz1Q?(6_X@$dIYVSETqiZd71#B4&M)oqT}6fectV0x#_4eB6%0(n--<xel~<T56V;lB%klDDuHTL9IH}%fNRXm{lThZ`HeJaavgxE$6h#!>T&kwCkHn^vWBQE+-Cb-dcvjkVhXxz(;9XD&Pc~VwF&Ai(Mj+|#1Y0<8A9sYj8zI-ASS_o#8k<9q;@edI6bg3trCub7BZH*Mo)6$R?lJ=7&W&ylzcpKzgSk-nz!Dd0j)1+XJF!Mj9Lj(k4-f`Qs5hmeb2&DK5;6R?(-^#n(jLog6xTs^mFchTKd$Y@qa|~ZV?KyHwDB4;DsTVq=gMVW`E=sFc`e0EX0nB1s+hC%=C<snJ}jGdfo6}T125B@7Q!{sBOFNfk3l23t(KY8Ub`_IU6^Xc*s-bfxO%2faN#M{~L$mx*uvSkPGgm(!Z5M4!%z%Mbv%iRZ_$M|MB2_4F!AG?qX7U>(BIB3U^sVMNY}P(!|VewpEQx8?FRAj9|)cXj&1kqf44Yw>E`xTL2hG7leE=h{I(A3hfk(Zo&zNyp!w|=UoIE&O|dr9BoW;#&b*qIz~8(KDT8}vGe*skA7?fzTK0gWHJ(#OsJVSeik$h#e`QQ3whS?ixKd2^{SwBf&$5Iph^vliPGX}L!M9G!Jl>m6<xWRQ@5$m?NZ?Rtm=2aJ5F^9*~|AEBy^iYE>&eZU+DS<>KTf)j(#XZvJ(7Pd?mBNa%mPxxTQbvhlh&=CG5n$#f6os_@N9c937Di;wXDqWF%V*f!*tDnkuyGKvCffV-Wl*fA(7bNGtEVhEE5ce^CtvhpZo%@;UIniIj%VRhcRB?s5;ozi8hsD42J^ILhv_UGfH6pt<?YpT~pc7+B?{pD>wu^GjdnM$RZj6GGE_D|H=vIT+@2AOAZvQMFUdQZ2sm<wA?U6qLh1)3D##Q<ok2ev45=Z&M6A*ev&bnIv2fUUsosDs<a0+;M}fcT3~oMID~ui-TuF9613Ndpf-$YnI5|usx4?ZB)#O12GpOC#5CKs7xKhW<7b!9VbZp0)Smph!t_N9KGi(8YNZ)e9XsXN?+LDJOwu7?-;mG3R`5V+`qHP*Plp^cy^G0({ILqX1^5Dw`|rbUj^*L7`hm!dT^So`}g{x%Mw@iaAxpG@TT3wPKY>Xmxv=V&JN4u0QDnz7N!wn&BA|(V;F^0k?b1Qn+siZG;%qonz3e1)sMhM<_eCdo8cB>3VkaK*LKEQwG_o!`Zd99nCn8tf3k#%dL7K#Ie;G8LAy_S%khPF;KuGl$V(CbLS-qZ6FmnALdIEaDoCh$vNJz?sE%g@W=yhQaNZNnjRhNgB@JtwuanU1w8))IbRiFcMxi<CiEZdYv9@bY5t7p21^(i8rqxvr&dlD(YXt*>ho8E^5g5iySf{~`c72+1fGCs9&CiOinKI{0p8}hjGQr{w7>lVt*U-9^(4r9TvkX3YjdF-1^rqL(B^f_Jl><xviZBrk)IJTA0xP)kGBhPkzD1CLuw9dPTs3vx^}`I@lr}8?aFj`Fwufz*hchr|l<*9K!sv;?Xi6CS(c2804%PSimk0GC&IE8Rq-Atz?IB3ee6jfa(wKUzBTMeE$268d;^K5|?=F90Ig*D3g|h@}{<jvWT76il;ErAIfruoZuq+oJNjN#*9eiQ@J;F9kj~-bY-^B1&vZfCvFdX7aSLR#~RGrrmgf%?|V~zU=sf)TjB*hlHJfu!#v2#lTR*DsyVR{F0<ZidLY?{l2gy~FyKM94js3td5)-0D*TBK-f%<Y32@$?6Z)zo@X+zFnoLhaut;Ml<4r0(!FZgvJ>^*7MC@+siQAjJQQIH@U_3W;&m*Se8gW&A2a2}i`ZkM}ad@Gp<B(xkfHT;PjX1?oNZEpVGt3>jAPkel;;eqsyI$IG7wjIBL)YA~Ae-lhS1wW5oT%dd=+#!`{Y+#)e|4g<$vpR(d=RjtS8cJNcRaW1J0+(KxSAY|2v3H`&2a7i2Y#R)7oG6MiavSh2|cf2pAu@?(IBu~B%*WXdD)!030T^AN09FyY|Gu-G(zKRZ@csQ^LlYg-QrY`i9rYe%<Vr?MOzorG24ueBh90jo~YlU%5A53;5k(4$k9k|4sMOC>I6p*m4Vg3UFE#$$2TOljEe8*;WMbhCZP?6wW-?||<0Y#S0N*50WvNa~|eIHH0nQy5N(-KnRL$CqCJj+Ejv=~MWr*YEV;#0EC4^=uXhX=WQOo;kvlkR&>@?-ib9wq+MIwaf0L8xv`<f_|1IWb2MG@HnUug|?@5Yg6R2t;#;uXQzL+$uqIcfgeFSU{z37obT6v=W*Sr^bXEp9*3*99_A9MkJ)`(9HkPT(jaIVK}`GS!1UE5sa{@K!lB=Z)ytgoqRu*ZCTyl*e)Bb=jd9N=_^_!p9Al4iG*z2Q?H6)mOu{Jee8ao;HfQU$}pwrXaz6&=?0NjUzqlC5Koure;FTUUTNO@g;ZtdSr_M4SK0|$nVSOJ#=9oUV=!-lI{|{!QKd(0Skm7H8MdUjO8z|mqkAmiag6E{Oq8b311<E$i<aZ~irx@AfeJwWW_Zta8Q<{#^v&L!=<W~Jv|lrEy1L;w4FQnp#mY>zeR`t@GOT656VX=2$FxiMjc8XwggMc1j!5c8sb}7lroge)Xu@K2%D6G+0&X@>4K|Lg%N!NKYJjgXwRT&=fk}E>+#ls?cGgS;&s8B(`3HV(yH&%G7ucVz$ryk#BA6WDMEfsyOV5N>(Vucf!n&kN-G!W@qNd%AGwbt(@X^QvMioSOG5yX&^!`UjHvLw<?Sv_@#G2W1T9GhT3&Bmz&2iy!t)Xe4v$*d-Rori{oFiT_lC!;6O3wCc{Cz6)uj=3erZw&8579Paq)IFJwu{3bDv(i;YA%St2$Kw*z`&3-#xqHI$6}2sSUcOWt<9p}j7|C54;lP5P%)b_-&niN8i$~YM|n<vo--;DtdSSBcu%=wbCU3l)Go}TMu4)$XOK_40E2Z<pTavHg<M(r)pbcI^k$N47|~V$-L&{=D^?A<P5WJ><>>az2EF&|{kx=(h~6?);6+5dvi7o;AuAv$wvuifIB`1(Y-w8Ar4e?>z)Qtz*bF1}aMiUQ6EH#a)z2gRuL7V!ligFB{kIoeh)$iol3_#e*$ksC?8zoU879MW00?U|^NXKxId4+iH66TA<PaqcNtc<T_%kEk1j6p=uam@|;zl|=8;XC>fX|b^05i7kTR{8(1L8{x0Y>KtUwzGA#nUH*Yt6l5VOtG~KPz3m{w{gU1yDn+gMbtNtE4UsKz2yRZolzEE{bo1BPCP{Vt({}H<fmozgrgqu-avR@Tc#=L`8cJbbcwZ4o|@dIyNr|MF|d0M=?)c#?Bit^}%c&!2IP!o$)>9qkg`z-K^6I&LU}}xkA^h-ww_R!w)BejF$78zmFJZ`XPSsk%6D3&~meFh?o-zfsSBPCJe`!w*TR8Z5ghrzSHX*Se~{$FdTmGXAh6%{U2UsXv3;pstt`Ei2ASgbsVWspm}2ri&`?-bdc#G=DLIU?N%`zcojf1omztyl})(#71KzZiGvr~LTUr$<4mtKxt+(shUH4CSeLQHb=gv!dK7~!eR(wXqWQu}=nPoa7a&^%6K+6P&4H@7IZ>;3Y(!yFCjX*ubKB88(AXr1p`rvlwFGJehI?T<nIwp(4Vs4w@?0Wf8rtP4rq`0`JZUZhng`a?Kn#4Khr-AbCjB)mBb~Ar$oX-vo9RN4PD{DAvvlxh<6y)!kCp^TQnU>0bnUM(aesc9$SKuMkKZR8u@EJb+5O29Nin~mHs+7@oRr3_*2)la_U-8+maZPSZ1Od7b5PXC&4TkKhGqgXisi<kEV|QP1W-~8#;4PIXJ&RBsZ}?8WYM=qgp*C2L(z%9AZ{+DlX&)}12f}NpRI%b-iahPl(eWiAIB22yZu^<<)5G&w^${XLc1Lq?6B?&=p9)J8!Z4_s2T1e*hVsURa}4^+*y|n3&iYlt`J$UqF1|1rB-u@X+LoN=U2?B7epDtSOP)T5V@eUJ1l>80QXNPcu*FH3Ext<ZKz1hQk^P&VtF}kIi8U!Y-P9}X*27`hbBzaTuhvLIa&a1xPH3P^z_IyrkjaQ6i1SQaS&n!Qre==2-MY71G+uTn0$+=LT?9a0Xih-%WH6`PvZ;<ddGgBGWT4J0Q`@i0c!c&tFQ=17Da$H<Swv3zsv49znp82uJg1kFXVh|Q!Zvu*eLZO##7jtA9eHnPP^Q3sHe+*wCat0*561~s0ZTG8Jv7Y;Ya$WI)g;Hauu)a--Ie(I$MD0vzCo(gFCt?S0FGC0oWxrQ{eO*Qn30AGKQfUlSvlZb0DL;Oko57kzXbD`#$!I{!2659>I~k$M(Wm!Pg^%?d)4pIfzhWF(;_dL*<RaJ&pDl;vYU@ZxmY4*LCU^nIPEDl#wfAiQ|!kI0BK&_Wcr}vjcW+j^x{Yx<R*q9Bg=?=9$qeRz<Xzr|%L?w+z8v5DVd%84NqvZ!&4`Iq7&|1#h@@8l+h(5o~9@ld|o;S`aL6=aHkqV#kqH!>$ng22^B!@bkGxcZ&|{N7C{xiG6ab?7t7R&9swbLTkV0ATQIs$BtnH-<X<VwriS%TXXVKEIlKut)!_P5^PKtQ5>C+&o+}ioj!Eay;Fq#Rh%%La$E6u!mf%oxq*6gr)FT<<w%SxX)@9dr8G5{ZV5FrBd6JckU8sOD!5<;E2N4@`O&Xqtq#GhZb6Uq^&z$05L*OK)GP*2Je}!ucNXtn8OZUC9DNi@&LHLbn;#&YlKL?i06I$^hD&`@&!#7FtHw1>lU{`%|Jm<1_O-2b`Dofgtl+UD-`+e?-qy=2^EVA-6WmX~f{w?q|5<kUU)VGU`Y}}0ZX>~96oJ2$XQ+->3gVBers2i|FW@SM2Hx(Q*mWqvfoG^xF1l6%$Wb4)XTTd+zP49RDM~0&hC0Y2-`fO2DqKn}(iNu2iUoee>JA2^a5GeYRzZ$hJ3-`TYE26pEg}L+JUgpyjnx1pTW8N;H`hh#hA*k>t2r6tWia;U*RTBh!`-Q=^3;j`)F%m)9M<cTDiTFV0LrQ^v+wZ~)wD&H7mI6SQgPX5k|`|x%zCqHbe8G)v(*FPuCRmnoh9ZIaddBfoeMAwGe%n7b)b#0?fBO^?r32HG0a_vWK@R$-#GA|Jxq+JAb=sL5Z+E}YY*mC&v6$=5Bj~-Be0n@xj$<35AvhfW-vUP(TpRQIopUJobIM2#XWvMN}@cVdB3Fs5X9&1g}R;l&5ltw*;b`r>Dkhh3X}zaI)l!!oLXWOJ#8_)8HV_~PLD2qCkh>`gj7*$)RO|y2t{VWboTO4=7-X1Icf`>lL>SZDmx>B>cd}g)Gk2h<tH-Xe!{e;-d^bIr9Jgu(OBfM>kZ0zU9+>i1gJhS<XQ|_`&WP9B#CAPWk)(pl;h@(+MEsx@2QP#hIb?vOeF+>P_1jgq*J`GQn;wbT0E|u7386L!(w&(R)hF%K0JSsm-q*2XdQXbmdywD?*&CS`HP(uJZ}AYcdE#mZb7Rb>w<c)5+idI`Z!Z)oV^DQC0f^!H-&zP#K<0l`2u`)FC@D}0zNyH@N_<*6|i-)zd#5~Am-6(w}r~7ie+rzVI3PET$z&FV2b>C%a;DBVOLGq*sr@HY+^N-F3vbn&lZKKj`3q;OJuWwhlbRUMXFE5pSZuswGVWE>W~~7gGO0pbVk&21WJ9>CVw0<c^F;+k)YF!>>I8_9cpPQGXDy6f*%QkPf5S`Hq>G&3w3B3A|emv?L1WbLf@egg~)pxUvU&jt2t;dF4~zU5`PIT4yf6PW(=>Ayf0ZeJs9<qJ4}O7@2$KqB~s6yn7s!sL4=L|f+{ZfTAVv(@s~L+S}e$3S;yEcZJKNUC@jvoDWma{3{v35hUI+?S&u9^&jjx-Sr#S;EAjPi8o~>Gkca0UZ%QTy%uWcjnsOXqm6Z>$q3o1V7BB`Se|HHe>p0cK2W};qzc_Naw@lZP6ru$Lv8K|EI);n_;9{_c8+Hc8B2LDWG9t71_wt@C)je%2NzNw8{kZ7`>|rzwf<hNsHjEbH=otDHV;V8uS5zX)fR2#;I&JnsZ*MSp10n<`n7XG1%>yk8FrZ??K=US03)FKn*^mbM!0_2t1!O2m0Z?~lYc@mf4B^6AAcNQ+w_i-VAw5xr+lRT)o^ZDZir<_&X=so$DF&z^#+vcpVGXj*W+7V1I7T5j`r;T)ZpB4Zw>tM}f(T0ewqpK@K~{rmN7%Lm<7(&Y9h2-STwz04pZWYiFplh2e`*pFG{*9+oXiHq)vmf@g?89m!fG24NKGH(_g~aesVDOXm;@gt3uY5q(l2fvD~D5*ABMIjz+giF3qyQk<^utY5S?Qz-em3t@gOkO0OJT0hl|yxA5bqP>~fEU&LFffAe*7mQa)nqeNl-C`emRH@9=U7rud$+=6sBXvl(=jatSI<-sVS8TqRQ8&n2ej3H+-JiDWPMc81(%odNorlKlePjW&O}H*+GPg;ZgP)$;I<?u&S**zBtiNV(r&f41XumS(96O)xZ}XgQwgL71Ou(#Y6F$Lt1Zs7q4Qa=aeOW@NEKUx?FaC=oL>&SeOqWrpE0;;7veEnuf%me*gDKjpW2BHFM8zqptA+nB^THx~!BzXJQSbc4fa?56P*wVq0L*HMv)8j_$s5Px7j_nM2xHTTh2)N@K(88F-uOQ~>$uvMS$rQATqk%Y+ZXGJb22@+u(7&-N)ls?(f!y*$PA0b96D()S>C(`K3bc|<s_~-F}@z-ZvZVv<-S&z`CjhsFJW#^ZHJXaf{FElaOXTG(ASS158t@9Ul5Zhk-=2Md&qkbTks9C3TWm?ue7iEX1p!)Dqz#AQOT#3+UQtty*b@wC3ByCy-4Di^%f82@J2uV-Un_b9E;gp3JufPM2GmZ+{!HCp8$$9+yoclPN4cV#2<6z%|^3PJ!b9x=5D%yRK(SOIVP39_+Ch}y%Ae9*3tmHOH$B*d*1P0UzQNhA^5h|3lhn6Elv2+@<7SfjhARbUp@GcA+a`%EQw_<ysd|&6(WYziB1V@Sur%3Tszl9a2%~t2J+a2|1p7v$``tN-qs>}yQk1b8zw&IuCGXm<a!r<Vh@Q+wC%Xm&#%fiRd=m9#y2rTIal`+wB=cDzibk8D)62yNtQSBiZ;&cBnRhjC<e84&#tX06P7%oSTSc>aNC?$P|wP-13FqIk24@_e8(0J;v%6x1|U1w>K8vU}A6D0#q#Hkz-p-faBtADeZU^UhVRQos*;q8XyA3nGz;-p-5O9?{Kj!`rJ^{DCtPALNqOwTwO^NJa#&ngw+O5H-6|A?<~?a}{Y+0%%;LojH3YvK4KFMO>FLtw8U9FkzB+803vQA)wuWeE+xwBgPO5Vo6Mh8pa@Wy$jF@gVrx<T&vgveKULe!6^ojgaY;XJd8StXa_{?88!P%rgX9%OvvBhM_UT%#fN{>yF$P6N^n2D=Y>OvHbBx_R-_|e<xeVJEKMnlSC^TTHJ=xb<QU6Z;FM^rnWPnX)kl46?n_a`1ow+R($g(lZ3U%?6OqmWfe-&%$OW36}Jj)!-dMW!tlX}(onIA_pc(plh2p0h40v{1rJCeG&Mr&K4Wu3`nlX($oIei@sQWsO$^b4<Rp+huY=_9$~<K*ttk;g&JxOu=QwQYpF3}!;!b=E#z}jG@wmcq-|2+|a3`0=<I3}YNcVP}7vc^)c<1u&;Qr~8;WqpC0~B>&!YLv{E=1ms)?oST)rA$Kb4t@L9LtGb{UqHa2}U->0xT{WW_hSfEAA_$99}Go`%<!*;Lu%UT#|^lew&<}zFp7P$1&>C7+Svvs5`E)hBagWEC&@^0wy<GtS4s-jLl(=^~T%@QdoWl`QKzZR#@w7-+!SM=63i<Ld^P#lTkYZ&{f5;VuoeP6B$3n%3jjR>0`NV;If0NqlOSIpq4w@C|d5D4m~^vk}*P(;~}z-H&41L$lO*OjtXpU+ZR~FT~J)sr5;0LilnPztwpzvQzF1JCC4b5hRNitC_Ia^Tp~w*VGoEAy5Q2QBL`%iKnLkdCVz}Mi5R+Q{NLLs1Ooa+se&XdD`<c~`7U5c;&(65-$xK9t<nS(#8Y!k6CZF;32_;B7R=f0HWMrWq9ItOU{7yP6tfI?hB+t;xN>?32Zi!q7H~&nWjJJ0_Z4L7NDQ0!ZIDWm;bVfal36cO(t2E@T47is@EmLullsI&=T*hJ<TvHvk`uu}_SDb8fzE|!h7&bgjShvODOMkvsyC+H4`Nuc4WO2vOkJ-FIG#XW2MzQUawLb{5x3C^m;+uwB3!mJcTTB@f;f~Y7@8VUZdp@Sk|vCBoE}(<%u02`z!+19T#{%h!KEK6j)(z=xYF(G`7)bnbA^y8Y4DB6_M+Ypttk9c7u%;@&?YA*4NX?iWhh*uHn)(NJ>(t?xUzilpw!P3)ek_zyyivn->l95{$ec-U7fuLOZlL^1>^9+ulN;)dsz$s4886*?UVv;(vVSmc-y8CphCHf1lo`8)ZHuafC%8931?SUOHbhkNBZ|Q9<V_#3|M9(4~@)ZAVGX|{&<O{qZU<6ttKonGWl~drB<4eZ@8+U$v2om5jf44tYkB%WcgV&P73J=pvvq`vR^V0&yt}r0Le!riI!zIOzcx2+*rnm6)R}dQ^E0q<h2HgO&SGTnbbD81jT`Lg0=r(WW;%0SF;u`<<E^l=o^Mu_p0vI2#C_+5e({f&SgMV6l!?Cli_0*U&%%gOVM8yAK=ZZQdr2j?#}fy%Pz!3mI@UtB|c1Rra>9<cd_W6V26NFVU)V4=Dl<p8$M^+XZ)%`$Vo|4@g_Nw^$xcMh@Nz9t`#y$Pyp3IIr#KWs6WC0P5g8&r-3r)l5rU)f6Y8Zm)URUX~jm@3K@0C?H4gC*rXAjsBCFW8whPjeg9*=o~*ljN~T|yD;Nd!SoxcD0I;)4A-Duipi-)(#bDuvWI+r;Vs`xHj2zenQs|}0g+*3hF%d2dH{NEps@3vpEL6l%&exV$<wVHomVpT*v5r(2Oi=yQj~;_YFJ@qj|5-SF4`vL|CY7fe2p`L><56#OvA9<39F9S3>wIKnL5u50Fb&2a-TO8RxOD6*+BusL|8s7knD#38BCgcyPN20GB-Y8w8qkBJ*A-5oTe<}ur5D)L|3C$qX99EquP7MX&sh?*zHO<-#m8WL$fXzdIj5dkh>g)agZzaqH$>T9(GOh(s-+<!M%4j`ra*BzA4mGhT(*yXJcp)WO?U}akQ5L8XS9J4HY~$oq=7A-MtEzx9x+}zKfvm<&Ke&XRWz>3c%1y+5_^Bjk@(UzD>AJRI3Z%qsGT1=(cQPITx~WU5cS5sn<|HF0Occ24EHnUwnUk-sVjj`5(LB97Ytm6eW7U_rBE3PMq~<!PAn3s?z#}#p(&MGtsv(V_xdJcfCEu_*XNW>tn8xY)lh=DaJ*}2X`jpcd2pgL$?iDI!_6dR>1<OY^$I`^y;daUXNje6@>ymH)YAyE?8n5b$jJy()T2Z9N`CfUqM;HMKFT=IA&6zzS>~alfH|1OL&OuGj;Q3_pa64Pp~=(VQ#b~NVb!#dZ{@yeUF~H)I*aaIjdLJwGDOmLKzx-_ZW-|wlbU2jez=RI<o7K??^0dXWvg3wsuzg;w=ZeEuOep^5E7!KQV{mqaNE}N4T&n$niE=o>Yqo3$MUq?;jCCtmh`0R8R3!IwH%hVMJP^>{zW$Q?V+q)ytnX%p;%Zj-AER1?rt^*LN^@tV=GWJYr{mA!}WrnEP2KTLS~UV5>y5xryu2N^QWaYQ9Wk6MOhF5Y>N;QB0=ksDdaqND*6SrI)rJ628OUB+o$O*uSbsvj;OZ5-9rXfXO8`KElS@L#Y&G}KD|AOtN((w>bzFqEJL<r`b!YU9}uzv)C();np-&f<3BZi@F=!quSP40B#&}@c#?U3$J4t@aUXjJM6fSQ;i2|%dIQ@@g*!;!HU4;e1q>OR5ka6_f`P7q8}wTC_pljkHnQV_LU`l9oH+B1qVV`bT=#0O_2;rQE00Fgs1b+(6Hyde>V9^6951xVlYe)mj1dy4UC%^TDc8o<h0<4V7P*)&{8bR6tKRHHOEW^;4COd$Gzed$gkiU?pnLw~mBCzJ0UaF~ak-NayUn(p3K=Q)-bX3&-(QjsV+>nCH6F;eFoIaYA!b^ao~$k^8WDt*IV)&0aK%{uha7&8k2O!FtxZ-hYy;waIEq&%8y<sy<z`|iU!b%d#f3+F>vHUzb`zFCr01tq##B;R63GEZBe`v01Uq273X8Z>iGL!51~Wb!kzGAZ)RNL2OuBxvX!&G$S~+40)6|n0^lH>KXeXp?Pkoez+ldiN<OGLDM$#hmeDn{GNRjrW5R6_mlwl>EGr=16jH;C8J25@~{&C0tm+2GE>U-dH9FV_6-w|4|0;AMLu?#~P>n>E@ng=l_21<IaJT-ly!Wm6aBhRq%)aM_Or<3=dt`brc@1tHjt%vDbYTM|t%(J~><!ihe`}{x{$P!O5f|sDK>wzn6dqG`k*YwNg`+BzxFPJ`{bZ|FHbtR}bYyenn7R3tNWt?(9ypL(90~ZxCu?>4s)$h8nAgYMb{+G9$gwG7P8O{r7IXfLSY|>Q)ryVdK6%UB>iD*oV$cpLcGCwWxdJ1$wU|DhsA4HVsqYaPm_ZOl!*=X<qby4fs-?*q5kTtNbJ*9>BojI&z#qD|;;2CcnsWn?t{?eh>-&q{T!re5%=ao2+0OyhWjAdV^ts>?TD3H{COz5Bsr`l%lc11aWZ<{4Ego!2M$P38_8%g9H7cvis_q4wA!wv;bT87b-vxvV2J|$f9R2-a0oaJJl_}KWmMVRp-Mc`+SPZbEKx-R!~KeQc{?m)WDEt+=#R>9&}Ri=anUxUJ4%HYbcF{Rq`t)tQr{zo9}6$avD9?#wXeD-zjBacW|vK}UwQ(Yu1&8N2}idx_q?358%vtUkbdqGDPBcS<9D4?@>KxCbI)tL|jVDP3Do)i%>b$}y}uKO7@(uvCT9sEKcqg+*<$7s3nN1>YEX)7Je*|C>I90aH!Gy?Nk-Tx50fg6n_w8nW#`b@KXJz9-LSFTD~9C8sdGF{^kF`4-Ne!onhTmI(t#3m+voqKYhT-ot4o;0u#9ZN~xe7@m0K!n$UAYo1N-CzK-IV$BuAlOJ%%eEDF_YX)$K$YXP&;bAPVdgD#90xJECD!>D7}nq_9@QMJ*&S}Qqn-@_k~$Nc94E`YG2wiNDzGU1SU~=etS2I`d18QB+VA)~Wb@C>$_Q}-4Rbpf#q_UgBBx=O5A7bqO2qfWK;ull>7L8IA17%puaM@oiV%UTyMB7YN$_-;i3txxRNA}lZ=qM<PhfQ6J~=F8Tzgy+D>VrD)VYMPOsHR7WT*pwN&x*M$43fn_~Mhk@qS$(&OG|SCl5@^TkV{4;Qe5bNs<&;v`^9jUSe+XM;7o3J#S*86bOv2S38XJK+|PG*Y4953-<egUqyl0uAj=+<XFyq(H4q1yS3=7lLY9vQY&RQ_Wnu(mDjD4)|!}-0}U6{eg?CN6KY66zif^HJ;Uc60itFF`6`FycaI}1#lartTBy5(y%q=kf?!d1$)?tRLestAx&h+bPgC%D0pD^Icarb|HUMdCQ5lR4bIL&apUOa@EIFhwicME>m{4V$6+PY59*0V>zI?Vhs;DW*z+VxJWXS-cG=ZozB|vQ9G&nNz7n2m=x4+6&tblTn6O2(xm5x4l6wJHJM?Gfe|Jr!0g#1=KYl$Zf8ck4I?t`aCM@@B8{gA;+t+(L#{0XX)QH#vpFO4#jXgNZW6kj&YA94R5|NSK$$nQAww7P_;%b7s*I7Kqv%r%(4)nDn&z*N*KC0sl)Ai~^ddp-xy0@=G)ZznhH?z}|xz6KWz$oq3zEL|#mq{g1db;g~3g}kQfHf|G~0w#aI5o45G=BuueYe%arCowp>nUV||_G6*zOzXV^{SmEX+v*;`@Y9gpZk}z#J&n8(%ymdFv_{lD`L^;F5^IQQ(`+C(C7I)XN$Z<AlQRFqO%3iIS{6i+qqO6j!Y<Xc?E=j4EzH=EW2V?yt5?sE=<RagrUMkmsBdeSM`FAQF&9Wv`c4n4O%v5cQ`JsgXMGi)I{#HPXLWH)lizRVDJ!M6GNB6b2?TpJZRBsS%&77h3lg33QX*EVC-?wx?B8D1pv8wehNTS)z>0Aubd@FqqZPBL+z#Czxr!=W(4B<3s((<B`*}naqS}^}+Kugwu_^YfkwQbli?HFp9OIY)zzk8Z>`=gxg>geu!FW3U*xjt3i`2KhO0p8V{y~yNSu0_?;}-dHroDoY6k@C{FE~K`#mE^zoA_UOGoiuIJg;!>oSn<IwFRCmPXc8p{*&Q*m_kGtQ%H<4Q|`p|BlEL6OrQ5Cj+mIeR#PB2s^!NJ{i9%R=5YJZ8_(QhmA+Ecq4XYSPWl@O7s{OOF7jG!m@eBu|JpT=j*y_sBjQKiSQnVF<WOLPD*BS5wf%~7q0VFHjJ-gp7L+HyBKGx#FG0k2h})mFZAjcZ*WZ(!n(3X26}hQ!`3hzRA%#}z(AFM=8=9p!sc=a$cP!8j;2qA2>V@$`&)pu*+^+uF8bi^4z9XThrhs~_9IqWKzX<?zx=3tDEFa#|aeu_e7h~0{q?W<OXF)L5L$B*5(2+|*Kj4g~E^7<%_F+=Mv6Sw-RCF9vT`L17!SG)&qHUg+&tnVK9>Om%A8hyXMd5%D&^Vzpph2zpb93-N>hm<o%I^O>2kvhlg;2I}G!&r?vd={Q`<rzpt3DLfJiAuLMF^|96RE{g<VD1eS8~bdJxsjF<pI9l^Y|;LUWUmbe3u+jEfmG*4A>Mu%3LDdKWJj<m9<NddHgQ*94)35*Ykmys0MD6`}2Ubi+3T;<pd<LsAxriauh>;KBRvL(VDp*C8Hnoz+_-n+ZuhkIz+5VDybWjOM!?oK_O#9jxWyO;=(l3aAD?8FkdJstq0g@v(Y`_Y*?ow@rAKIm;?C5@5V9Icq7t-7I3I)fVsHNLsUjZ_@uqhWME7^+OYM2@SV8*5trFbdr%;{F!cOUCoSu(l9ZoL65qq*|D+`OMevWw>K;Mxui00CR>4ojp&}}^ad6e^li(i~snEst&~Ur_t`4DM5$Q^F;0M^+#g~)-bkdt{vq5@iajz^C>8b?F%GP|NQ9J(>$BnkmrbW9<t#e1JzP#W<SxJ4~@4rT~3PdJ!U2?PLy0)2<r%S|WbIER+NeAt#uNVjV0%5Q<L;i#b(Th%C*&Fc?yx*Yc@EkBVa|%(nhp`nZ#&j#s#MtPWK~Z@kN`xWlwC-RdqDAYAt1eC-Cq&!j;-1F-H1}`Xs|Ms8f`qx&9fOQGM~lYiSKv}>AZBwNF8{tNgnWY@0>K4eo<6_D6)1dx#$MoY-uF$0kbW%PNuVKr-r5i}GzO%DL!f=4tC%;-em1zsk0<=KR&jTAo#ifhZFr{>s2zt=0%@Dpj1p|o4Y=uG8GPz=$P6`pT?J!>KB+QElz{sF4R5_0VMJON)@bq*DijnzSG8~<qr{UXPj}5>bW<yq^hnU^ol@ZToQ#ErTJ8Q{y%h5EBuJrcm^}~KQsIo@L194}nZJ^L5X$T#D4FLU_&O5htkbzGl7$gvt?lzI5ZVRzAyV=hIf?*ZH`&ocJ`DjltarJMpc~82r`qORi&+%B0MrPyw51?T5ZRQIvmcGs=C#D+MQ*K5+;~z&;AXUWc4q@pEVetoxF?>9(VVsq@Mw!7-{RAvmuU&zCPD{)G-EPc`~5<?u@kFRmX5|IN*%VusyUhodO=gYDHU2q>KqiI(#K0eIo|uoH;^X#9n1&xBp*9Z&mkWhMVvVcXXt|EK0|?RCdie&(i<Ez0zAAjKHov1qFXW=&DL%Jjz2_3fANy(UV6(e%+={TFzMLSibNc^_lL;l&V@iStD0`q@T4=x1;({Up*U|A_4n~5<rXj3RU;M*|EmF=h$`yly#;T&aRZu$aq7bVMi&*DE7vG97zP|a!~l*H{`X01PNua${w@R*!54ThLvzS7kMYXE&Alu>QT-Lj=AyN@q!YLh1n%%A>8o>W1R?9WhJ_v%Q7{c&`Ve+h^zsLp;l+e_p02moPHq2Sla4-_$&Hiwoo}L{-b*F0*T>HD_`<%c42vpo`qV1a`rKIh<&05au)<%OdJrWMHT;UD^){*&T+Jg`#;CZ?*E%qe2O&sizk~b{)7giNZ-Bc_sk`<;7yoqv=Txh_L&ATw^WN-gj@=g~_YVEyW$!`K!k__2r^Z+*2XXL0mRJ&3VhR7Km8v%j=j)$3pSJC|3c`t`pUUzdFF&^(%KlHu3xGTe{lL7u0LBpJ#PF;LP)!SvgA93Ikco6GT~FWO#JdRXpiBkDQ%ofB_--9ULdqqcmix`S1<?sS8;`@XdSQ^i>q7WO4N#jVi~i8bDGsxgjavX<C#-fjT$OnHxMeC27|$yE6`YTXTZ9dl!i(iH5u9RZs-Xu2;8eCwT>;YeG6J90=nPFSsG?7-I0|USCUPAdtyLOA*aVeD;Dvkfn9(y|mVu$V7TwyO<qS`LYV%IoUnwfziaf|VLK;~e9gP^kY7!ehy9FjouNnp<%1#<%W5F>jtx{6*t1#KyzhW$Jg_+~s*HGs0J&LtLC5<&exn;-ku6i-mEo0Q?MFEk+5lsJVWUcciWs(#nGH;^mF<CybPSlXmhk5nqT6M=9MfFGPx2U~nt*8S+D%xahn|TG}Eo54wSK5isQF9cSOJCT~z93L->+}$@5x;TWQ&n&#K9-R{E(nXqSigavm9VW)^+qZ}r{&aQkZEwuK`lhV050SwCObIFb(xBf<i=xw4k|nH-;&{@?CG`>UC4EtEsM7dr_%yl2h^hyF8O2r>@8zde-?Y~X5CjaAWFX>GDAanl~t<`_mCVbx<-Z_toB?v;t(e{dOv2Oelbt34T|wF{J0I6PBIlqku}R&l5A>*P-0>NlQG;}CWHu*W$82F2CO3v6ar(gSn&Wd>9^+>h(1Fh3Tv;1*i6<oiIaGUn0pyhKN{B2Z?2jf1ZY+C0XsiVKZ-*$g8Hs;mg{6Fe2Q1GbL(|(gl<;kAiAB$$U$$R5OY?wahv4rA>+=z+L;7k2<`WL;}d2IY$1hq;vI*gKSjV`&zO*5h|tOxV!K)jXz3ZdWpZxiQ1q<bzCU2Nh^0>js6HSILXo1$mCjH`gdRXoe|yr@AAV&S8s#mBY4y=`tilByPAtVdcS4(+XrNjg^3S@F-EMkad$DDKBT;{A8A&3Sqy666CndHy-zL9E3Vzgw-mW!kq9h{1SkJTZjnm9-+>^Cx<P6@Tiw2~44U1LnP#`oVyM0~I>8n_b{!t>0AD0P1=+)TXVqJJ#k22E6tnE=xFfG73AR+Bw&+xc#)<&@)UJZ31m{pL7yI}{AGu>&8c@kGMGGiFy<c*Y#Nb+<YNvvw&pIFTLnRC>gWIub|#o?~#ViSFjiT@N1vz$ulnT%SG1I24_O}IwGg*YJLAxqL=cvWA9JfDy7_?_=Pm7>aydNsUf83UXOK3en{YqwxaFZpN33F~)RckXbpE}+qwwF$Hj+h@ct=@%r9)<gkIgY+f$<e1wuI9OFrl=bqq`+;N41EGE<@_%x1|7EPz!rLm-CTPc1TQ1+@pcbL{P&7E_>*SSKSbGd;(DF}lZd~mcUb;pndovInXD4~a!(cAbA<ubX3RJdT4yM7;U^W$G0|J%P+eQMavirUr))<Jd2(j{38D3DsHdMyoIZ#g`EJWa*sGINyNYu-PWh;r5jWmVOlOaIn_tGkyMuQfuMxvBoBcr7CC*K$2dJ=8kO~u_Zu1>DT-iXy;*|ItUqFv`6yDf49BwCSansnD&^~6jvJk2il6}eOkO#%y$k5xBgDkv)3kAXag_!1S|gH$L{H(j?%X?n;0^%Q3O<bXTa1I?OK<UbI8wN9l2sUdSp^#rML3Fj9LG0~Bye<o7Wz@=9Vu_ri+xCgB|W>mp=%c$dRU1TRV2+ivLaW(2eobl9i5_Q=r=MW9=Ib&l51qI1<hUD@xhQD3%e$JhR5Cg~3epk@e>w%E2T39`py=hW57KDk=Hf6q<XF(jmPdke|EWXzkczfzSIKGi%n`mS*<*QH2yzn0%&f$JxE<EbtVwrneS5H!d|EVF+sMgIy7)?rDJkqZ6@)_D2sT9E53$~S%ia^^B3_aXn<6u7Vt*Nr(Mi5&Mr?#zH8N$QBrN~PPtbarTe4c$vQZ`%RKU<)M>-|&fdO9%*nAgCeQ*t%jbfy^^_(HY4g16x`8d-O#&bGq6BtSn)so=>29cqbkV#!;_g(%ZW2jwK9!m-auRlzEFo`x9<qYT-uoTm|XA($r=kN2^SrxC+(f$^MlXC!{0!Zs-F_J7GG0N<F>j-8<tF^SHEHu*NY_jE+-T8lH8q~WzL(x%$Nx;eITMlLVm2g3T?b-|blt8Y?p9Rx>;P*y)Fl@Zi2xW+&=9iQx7bj%sGu;JR!;l7-qBc(Ucd#3zt4}EE(la0|yCTIXM!8UVoP=3cNWs*XBusM=RW5<<(fzF5c1{U#xW~YCZRYrdSF>!n2-g<=#uY3^7K&21Tpze<WQqX@(5XNz1gh|kWS!neXPf3P}PI@ATFLth2PKvT)qHgWXbsn((_ML9vHZ<>tn%8s8BJq{+gPo$NoiW4<I1g=#zJ7L4c7lehGY5C3cp~_}GFFVs#dOENvTtYb!KMMsfS!}wU=`|C7*6+VWztF66G;|&;laPsVN&5&GX<|@4_lD)b>C@{5&$=$J<HMg2{`iI$ci)wn46d}dEO&ZBlY_6OU;39w=j%%>Lt;;mg-SNZ8t=gxTT!Q&pJZb_iQq?oa24&;g2o#A*3fg@RCu7hKXcOVk+brziZqJZiIhKjIcOnDM!QWLi4C0`c1I7mvE)G(tyAdyC}nt40Z{-?YCz~xY-(j0}AO>mc7yZPECrZ`>M@4Sv~FnppwSDJ3x~|+FaP8oMCBo%}iAG`YwV(Gv8DE$!*Fd>S1z|ucHWo27*#m<=GVV>WR%oO3P~Ns0^D8570yxb(>BQ+>=!*Vas&0KDK<B{&DOu#4OTbEFAD)Cm+D){+bMlWHRQbiYM+G9<z&p{8t{lRu3U5S&z`6FsentC+PmdQwbpR@3$)r;HeVq$kG^w%7RnA)HPGt;^YiZF`dq|-nWe9F=_|?E<<^+uSO44>&eEt|7AGKBDcsIUFHbx0zamgrHxApVElq!g3F$w9WnN_CJ!emI3I19@;AY{;;()ngD#Tze!(ov_dW$ZMvZpgPl)iRAKVFzi(lFAN#Q^P+OjaXvSEyt;qsTPeRCrE=KVf5%2D!xwP#x4vrjh(BZHuQa*>X(>x7_!Iq!gjHfJJ9j+gmL#6Tv2l#r>dEEN0mD@%;nkzKci8-V9W_09k^xfpAb?xA{ZqH)>kuw-#G!9#szR){(Sh$f28q|Y5rwO&!BeUEkSMQVON^pje_kVJwlQAk!uOTZNxY}!W#0bJ=uNe{*fMlvPJC0CaJ@GXJdBMJl(1HAw~DB?PrI_f*M%<t!VE~uj^o6R553KAU+q8)_TQ>ag!jGSz=3T#*87V;*yr+6N3viu`79adG!(cG)tN&5@cRTlbUg3?iJePV+8C%uypAgy_m6-GiT*FbY9iBTNFwGqyxQpwpbD0Adq0-;uf8NMZ`26~7K<xO~5;cjCHKG@vQiY>t(5ar=f6042X;>|LL7fzOoNYzz$6zn(;RQREhx1y!4`JKQ#h$Z!Xcv6W^>yd}<g(0ERv~1C^7^|sF6XbyiPtC#-6lSD@UgMB!3*Y@K@qq65klCYqc`ut?eQfg*5yA48hEYKe8L&QxIV!@L*SBSe`iDZ5rKl#eTuj;ri95w`5hO^sNnWr`k#GEQZJtj>vjE8*ecg3k(qh_GOGPV3nmX=Pfd9{SuMt*~AJt}lC>08jXDzgZB%l4-|1>L~t~q~TSPmO@GJ=3We{4EA6{szgM41aw4`($ASZS3uMZq3};p(aymW3e5b*jNGooD^INTE-ZFE>b0Ax8*b9t1&U=_TzUPXaBA0wt5P&^j!I0)jZ(CQ@g|uBe%LnCSY7kzBD)+Y+j6xHK<3_ZBhkqXOK@H3Yn%gPG7i^1Hb)rb9!&XdyMUVc*9mG&p82uOhZr_c%bY^(}T*Q{kw5XK|WN8(L(J6sLR2av>Wm7h(|&UaBDIuV)J!L2eDGJk8Yr)PQEHK#9|OD)4RFT3Y*Bu*Mz-C`$$QpOj_&qKL8J8i<^y3L_fgO)!hl=9C5?RZM`B@&XTkYkB#NPQcl3Oo4s)-e-hY%M2lf8HaV`LYz>x&J<o%aOVBk@XSi#$b>7Fi{qeI6e-AciU?11?o{;!SU_8hZ^_vg#N9xKswf6Vx&}dAN0_>|mzns3&qMRYD#}3_qJ&MP9H`(ax^ckvi}F`9fy*ASj(1HHNzA2$fB^s8xSSevP<Sh41}Hn<`W0a7F0M?K4GnuP@>S}|{vC2t`76|<u8+gF+zyJm*X+cTP<CO2#XEiBBiT#UIQW=7H`4V7tDx&dfh_Ncir<cC5a5~MHJbBmP9#^i-niRq&UJ)7xR9PK;93<WTEUU}F6vZLBkaE&aX+y_2OsmkdlBw{lpDbAIgbe0A4@EK^tDV2Y5hlOSI+)=mvORAB9s--5C91UhUe(fE2lPq7^S+7Ef7EsQ(%jQ)^oJOxhpL5Y9BN8gyIpj8A_l2Qb}sN-kr?>pQTQaZA(S{Mn5}e0n*#Fl^605>tJvXEU-TI><Wjw4_q>g=#ia-^<wv>U!EnkdP~4x7<ikYx#PC>pf10R)+$NZb_F0gWPXGqrGp%e^s#Tuk3ftpPEPep+hNzxacc?{DOOWmDAokX4#Wi5gkW9)wX73Fcx5~l#J>5IR1ae#5`J9yWkDtiPf;WiL=QUxI~=5E*gtPjD6PVEW{1#cZt1$s@cIRPpi>Y}LeN?9aP%92tN-Rk4Nb_Hb~}_YL8{nFHcq0DiVJ{gtbJ)WtIzOm(p^Po-aK82vuueh_(<#U2<0asBO_E!;?J)R&FyiGAqMahoTwqft4dbYS%3ice@@o?E1GWe&os;`8<Y87mB}r58!BR&;aq6PYZRabWXdoLxFQ=aAvap<Z=q+wDE|@BcK#KWBEm;uJ|WBgr@q8;PY=0(x&^m0oV)+2-il+T<LRG9HCk?%Tw%BdraV#1<v;b421Y2=TUt4c@-7OE{?6K_TN;kwLKwgJv?1T5zoUX`Sm|F$%6zP+1jNut&F@z33K?Z*;=Fkac|HEjGWWhGFyh7mW_tYFrKLOFL`L(;fj?%1HNe&CCVzESobpKCR=Qc-XTCj5$m3(<7#{aG<0<$OZ>u!>)Dx@I@HH-hItXCyLn|&@kU?7x>yT&U#XJfWBE<;7!ax<|)jwEF`7X<gLkYoSh5szlosl|apz7%Aj`$oYJpSS2=NYh=k&gT`Dg_ThpnRXLs4Ww+SvVxjbBv287dp18GK77Gl|L&OLFKo&g^T`IT9Tr_Q9;KM9<%2<B3D72ZEs7`@D9Lbc?DYTMi})_F9{uaziv0@mVQ^(6PmuU?zz+$30|0(8}VO4u0-!lr&L9itfg}tzlc8wvS<6VFh@cv%lAL235J9BSRr0UD9^l%mnA38@d*Zaq~&<GBP?@yQ@;*49tWIz)EzT4*Ji1fR_N=zM0Gq8A=yFP3L3Y4^efh1&~H=t8)&)tHl8Bv&FQ0)psfz*TwHLipI6<Qj=bM({*%`82b9gxv?YBJjlP<~U>SK=SHNKlv6PqnaW>M?yKXHpjz0KN<`-d*f3y2$B0D_40BZA-?tmm!&c&r;T5#m-uZr}G;ydxzsrS?Vs7x}b_%!dN5-lY}jk+tUc5j$DL6lt=_p};cKNHug7*_`s&u>&coyF{__^xp8mOyzEHc$;689XnWFg+uoo09r!D(AFmSs6!Kc{~z_36nF-NpJAPem=py&JwKRN0O`MvEVSO88Oj+MN^B=DNh=9qsYMvAAQ`2?V`gE0+<l?IvI;ZW`vIC%19G^m(v+Ks_G)L&Ej7s7gZS;N^KjN`4opwDaF>h`Z}mzyfT1F#oEXwZ8PxayG4XQ{3GNz!~t`lMTmx#8QbQ-ye&II96wAJ6nU$T5c{Ly!$E;@%9NuBC}t~R6|zAEiDD*fPz~!Gpws-SiJpv%4CS2>BBH1Gl!gq)h-ID>i;H?(!U_k?g^%n+2(^;aN-{~YrMz(!N0Ri}PdnmBZbKH~umqZDNEQxO*?1<_9f^OPH_Qr3evcc@*tBn6|9oQ%JPKHbXfnSv#M~LeC)1GDziJvHbRA?Qe2FIzRvd|oX^0D5z-b=f8EmrzIpM~J8lpSRrZT4wNTgIl?&X4r{)v#@`Uz&b6pnZ{D*bTnBxsZD@gIsLYS{d9B3#D?#AG8?Ocb)1h(9Z_-KvE(_eV<GrFI`JOHy++Afh4JL33bot}R)A^*J9wP@0{tK|q;GOl!&NK)KECMdAh#>xTI1YG|+Z|K)~s@;?+!2e~0;@<RRxskM$9a<dw&R!oejw6smsA5FGRnm{ge@DTI`$xp=83m&q`y!!=;&62&=|8LQ807o<Pu!;PcCf81Y)-eOrsq{iNqZ~&sL}T@T8e&*CQHK0vZ2fru3au`>%prUrha}f9??Dv`v}wnk4gW(!q_w~!Mg+MHg>|m2A>+jskqzSN5$j|~2NoJJu0g$`V}8*oo&2o;9AMc2N-<@954V;`Lnb5(ExZYf5=`wCDD<&dM=wLZvyk{G^DBxfv>R#3g87hMA$VK0Xox%<AtA2Yg7lE;4xZIbeo;!_`nQDugP`fXF9Q2p=3))^as)nZyban@*bU6^&M=5NdC0B!i?(K1YE&N*##*K|+x<`|p-|?pp-{Gn!gBbF>~u!5B&f1g6@y|M-|Rqxr(64BEHS#r33duJQs*DEYX3y&2B`UZU`Yi~3Re5d7xzI}WwHo~mZX5T(tB4rHF)mNA;sBB<Phv5Qk-A_BV7#;<`mf1q4wqE3%*$aI@AlHOe2FgUG&HqE33|ft*1$`gdY*7pE2*%NyCF+nkC@04huHQ{^3tUJpfw53c5qZ2`&Cq88TC#dC>8{B6j62Ut5S+3+=5f!NDv~g*)d=vxr8|d-(k)BbGt5^2Hg0Wt?toYn~7qCVa;hd{-y>VV7c^0$3xPx)rsh`Kx}#3+-cAf&N)9yL4lE#X!mdwglMnL<mK{!r}%>VMla-58wQCDaDj1x*@K(kOV62+XpF)t?55iXlKxjLLW`&!vOlZ)*yH2eaTk$A3@vlvCajd#iz|kp&_WBDOvl&WD;=`8FdE`bNJPx`ddwlPBu18F7G%)`?%Zbn5U1y6=cwM1Qoj3^9?;_z3{JxSp0khnw2MbY=b!N9oqTXfD7s?jIp|Lgzwdb`%D*Jwb@ct+*ZtLw~H6(VHu{Qq_kXbwM_GLR+C`2luLJ=BGJ`sfyL?x3X>c+7p=Kib)_d73|~~Gp^9uALdiTAOiOTND}2$Q$GL4cCk@`BAZ<!Ra#XuH;CwuB4$4d87jG_E&#Nn~aS+SwpA_hGtQF>&v96e&f&8HhI)cTMYh{9p@L?pts0=$n4_MDeZsN_25fthSNHmAPk>qnm7r}mD$)X&lwZi2beLNsTwRBda$8iSwm^W^fC)iw_g`{pcw)hMQBH(g8_!zUWX?0K1*VY$y7ZH>Tc9sl*rb9Wk5PHh+aR(LpmM!3;5F&hLG!tBeQaGt8eqtC2z}{YJ;Bgz{^3>pxkXU!{>oZ+4falC_RPL@C)StL+Grz=jze!19=GWkgzk`pp)_hM&LQlKTy8gLa*#JyFG<=(gt$Z0)z%klbBt21xxwNvdkqP@EgokxH(Lsm)K7K3rqL@*lBmknOrR>N<6ri?;&S@o6gLd|WNVwa$qYZ34XcXZnic<A}p!Wo6hHye#_NixgdJ~3M4uWPSy?#@O)l6NwBk3Q3|9K#jPOKNuMa`W8u+t60So)USk?Dcm-+1ATMXCFx`|1Rg4AQ5kH?(DOozNk2XMJja3=^{t3%wGaJxviEYd(Qk-ApNb?`Uh-mVX^xp@JZ;Q}{pg0ovkiRg=8uA})G5%AMbihp-8%jx3@nbq^myGRXGNJ<)%Y>r=zY1%M_^C`=Hl4}CDEKTs)4d#c9aBZBWJy^LZyEL{prEW_U5vv^h@%0$8lX_RJhE*(ZvBj=Umo|46ET2mn%s=Au)Mu)}r9lmz&GZ04s%ZRSigJUATjhGh(4_`RDET%Mhx6g8*54r@e9zm<3aJAa*wA@5{3p#bEFTQHC#EMJjHus+?9DeL1W|@}fJ|-Bs2tZ5Y7NE~UlA+{99rSr7e1Un;Ki8@S@;Op1HkwayuS~5{a3I7150=4mokh|#(UJ-RyCPUMM~4L1Zc(zu_dA%lU!;Tfi!8qJLl=MB0Bi%5zuEKe7eYeoejc1|Q1sc^@lfzx5ZUK8qL$)wb8=70awQYKlcCMNX{TaP2TBAcFfzSr!qxLz8M|OLy<F5(N2wTv-ciGxu_;MXDv&Z4NHR4B9LL^nt9AsA#1UZ~1-J@0#ZHL-iy4RHV0AS#<U^OzN;5-a_L3k<E9MWJYfrin#Psg~IRp-9&PzfAEf=Z+lw12Qz{@R%0wtvO9;%*;TRi941Mft5ujBfzjG@|Y{4BSs72mR^j&l6=ym-fzt*@Nr&<=&r+gFuU)Qd-GaqB~eF^kaL`-H&w%Sk1)mT>uAa7A|UAp;E-u+D^!MiN)W{Ka>h2#V~E4=1}jCk%^Ztc}C&-|W#To1-Hz<RKdTuVjjQNP7>oTjrsjAh%dUZdpTD!wr%wjSX7>T{90EuMb&bx&jsGe)Mz^!uUhdHke((4TbWd<JXfBEw8KSS>-Yf7Rbv`$$;6WH*Rbl^@XqbBrkOK3TLvLb_z~#(u0VLWTVefLOlp>qaD0T!se~)k~)6-wwPRany$?Stt+%f-TtX~w|QIhXf-3+(N?=ivrx)_S|N2=aN@dwUs8EDA_iiXA*@oO%e|C<)dgvEkTyIpb|3MGK%58PI1{~LNtGr;_EaxD$Ti>K5Ij|TO{vfihCI}I#8kH<{=iVo`J_(WEja{2n}mpdKD@B$fM+JnBVeY5KV8K-&&r_9VH<)rk`u(3E2_9CW3%zne1#c8$#h!sx&#5`fkUJ+d206HRQX_R&-E%r?G8f~ft7iuu7mev#(T#GBMk#C!hkA8xVl-r+_D?~6LQ2cap0K;&*H-Q;5pA1-Y`?Yg-a}nDPqD^KFA8Z<6>DVR9z-pXc4#b%OTqm0B89}3*3H=y-Pm5u=!er+?6B?!XKi#D_y<abfH(-YI^baIurB~71X2+`q?WS!`Olsq@eC&+3y9bCPOl&+Q>aP?PvxOz>A|$l>tXHSAX=}p(ZBad~5&CrzONZ$q{KoKp*;02+LJ`5^&n|E#o1SBaO>t_~36!u7i<`LH(!0*e7B?z{dY_H=Qgpdf}oJFe~(@>yjgns`h}HT+mWUa-sKNGa5DCZ9WPNmv&(U1Z6o+Ml|SgUAw+g7=Isvj<?Ye!?Khfr56qD%M>olh`^Tp)@#;Ge0#zM2$(@cS9_muR>ATqIWGw~1~znc<LTc12j{MyVY<u~688`I9VT-UWXNVT%10aA>W6Fyr!U_C*nM3*S($0L+|pk@fHN5xHFe@Bn7)G9B^f%X*NbOT8PJoIiIrF=THWQLC3Z|sgk-qdVWUUX8sHw3O}vDU5%zD+5Rq1OPPTfj7s1*2b7vhQ4w*gfF=K3_{tP6LKG49}K`#a2a)C;tE4x+jwi@|?!;rk7XH<_Q5!fm)ZmDP!g+<-6U^3tGBWBC(*W0mct}!~@bph_500Qy*d%X0=H*kZ2;*3|XI3Xt?8?V8y*bhmzyJCb&c;qV^wq8_F?uNb>aFS)#wpBe6qliVzqky`4EGRn!N@v7G>H8h8Gs}#<Y6a4(KXj*3#1a~MhD~9({s6d|pQ6k@n^@d9fQi`?$7^w%4OO&+?aJpZjPYrzdKCv$aSMaaWwykM-oR(pXzT}51hWp0Cgff0rs72u8R}QXF1hxFPusVFLFa-s)%3#exeO*u2HHc06V#lgjvxUnnFnZD8cE!FipQKzkVf`St@?Nl6k%u(gDaV6dft~CRnk{BX0g5mG7O*0b0b5Zlfd*oLw31Po&qJ%St~9aH)*xv_bPgyyw{mRt@tyOMb0T7JN+CIu(9^e4n8a<iUN|&0l<C-HNbHNd-ggyqd>qH%`}??a-6UdDPLoe9CrVDJ3tAZH@_&m2%@CU272lzz=J7r<H<q}HT4wX2+s)9Fc@F7@b<#B#Xal)7^;8`9c(pUA2g#JBV~^NGOxkAwCC~d*>LF4A`(QR#=rjY_=#AZjc3`NU<TnVvkh|EWEy>g^+EBy&D;LDb&<nrB29dvzE-=${IQDk(0{6^9b$ALe;6zx5234c5H>|hBsXn?<3`GDOW0S#(KD}-O3MnMC`;k8QcR$2NgyE{7*IzOO73q=!OTwM+)fQbw3T*A86cs8xqP>1sk$Ss1l>DxGi(?T%&Qb-R-9(+t-2T0Ac2K6v0B8IPgTyD217@?ZY{VZx^0_j=&q!`ZXR&{$IyLDG$0ZZf8{R$Aj=tN(g;drGKLeID{x^RL`ak;=hYd-qL_Iu$}v%Gu-mJNfN>@4!V>-Dn;1He;U!*pLQYj^netDZl5=mwx{6k-*<d3H7y7DgYZw&+?+D{#HC@^bhwnR2Bw^OSz;9WJ&ue>iL3U_sLQWcZLc{RD2^0mmwtm{zC<4Ic1KP3qlXq}lOFxYTFY%pGNrm%%L2q~o<d8#GkYco~23->N67GzHts0F(!)++sM@+B&5@-TW&Bb<=&yE2GO~4{%3*({?d;+j(k(HRe^e~OFw2mBo3V&G*bl$k{W%)O5pP8!kro-NJ%+lr{k0l#PJ_<?|*^MjQAMp$10R>7cr#t5YY6~uK`fmX%wCu`|7k&X{=tM3Td?d_QKSjMQQoI;$ZK)0RC3NM8a;*Y)B=N!h5s0bz^h8Xur;dg(hXxm)wOl3;-DhMrequB@`%a{|jC|8wM8hxdp+x8SCd_>%$}><x-lrgv<)Jr24f-O%Cy56nKJg)MXim@lo_o6_ljC^ZK<&N|V#}|)#Qtu`ohmY_iC7Wr6cVjyo+0V2?+{?+%ZJ}kXYwX$9=31;R%_T}OZ!ep<tGK9`&sJUf@URx03aV>E3hM3ynu5yIC|C=$Y?DQ%+|tHoR~$~%U#yq2+&wqZxQ8Fi+BB(2<+hnayKxGWneWMNC-k-v!QB2FX@*`4E?V(=7l?+S)(h9t&`?(0NQx^rAp*G5B*pe{So-k9{+30N3ExKwD+kia&0ya#kxq)9~|!rnTg1e+bU16-4n`9`VC}5^?S!tdl_w$Vt>_gk|E=XxGLQlaFII9C>e%!ERZ>sCyrq-AlXR1+-?0S+2W%|xMfK+Z`!{R4m}f=K6FM(sXRYQE(8|r8%F4ZvSY3^_@O<MvNB?S7alaysZ?Du*zh2tD_bgm6BP`Si=lHqj3c>J^Na-rw-j`3o??9Ly(Hxwk)jUhIav2B9F7krw4n$G6-G&JV~tmXNH)QgVv@iWdvA$gT>n5<Gy=iof(mzL$ux3{2Pi^39Iljy`^?@nomT4Fk}BhMo)+AI9k5wPb5v9uLsHx5qkrx?TGLCdrRKOJ5N%8c+bad#OLz0#=?=y%x2;?g*xvewT^rQ*z$8A8dH8i{aAZj6SPT@QwPH$Nthu2ZlSm~etH$P!ygbW}y8bug<Zb*Y3$BDiC7C5BfemShB^Seq+s=|YXJULyy4J@W$|HnPAaWgKXDK301#~Fs=24j91AGs39F-O`4Vj%wYrn$h;%wKEFk2YM#<OAI+MQqVP(q0qAyhtT85jJ~%hWk9^~N72jp`HVMOh##wg}}p)|hc^3(fUES`BgtmfDHMT_6?@Oq<?K53hLw@%_;#3(`x?szB4Mf_VQ~2M6><dMCY`5vfQsHbx8pb^1y7UUw2cZ2RxfS2O|=YAX&LS9-`}PgXu$JZ$mQtDU>(;sF7^9=IwizIYVyG<26n?S%JVy+}K&J%n9NuG~fCQ{Ke3QbEUxL5mE?Y_&IAtoliY_t1ZOz8UD240F$rrZ9Yu!W(y9G}4-zj#wZ$5SMt2D89N#!r~?<ND?pIMk_{+w#g48+ERrg>A}TYUrF$4Qu1Jo+H{0#pS5H4DSd;QLy(U$bOB1-hv(s{dyGWTcN%*9I2MjRX2hi5R>;)XfKeBhA=Z|xVSq1Q$^*Kab^iu;qE8Sq!fwgeYLmr;I$bQng<ta~cVUUqXdoS|l!+7TW((=rp3=QIYH2Zbj5sjJb}k$6{ao;y6!An{f5OKR99Z+{pKfo1Oyh`fKi;wiA7<ce&M<%!He>owCXmHkI*Ts({9|~?%^MdpgU;DQ974r<h)K$rEf*%`JH~DuRS00_)HA5)6H>VSAR1_-0mVt>njZYKZ9MkJ`mZdTGq0j#A*lG}^=+h#iXx16f)9KgZ{8wDYOf((a{Jfqc?4LV!Ik|oiZ?P4mGDr{GX^H9;l_v6mpM}h_@&K)PoMlJ-+~F^E8<rFh;RM+5nMf=Lj+<H*O7!kz=(`8aPl#YeQr4P0eLinj_W><lKWGv%9qk!teXR%x#K+klwnh>o`9zlx5_fvxD@6&X5+uofN-V7b6=fR)W$e5^OJ)EXs64LHZ%6HUI9|Y5E;eEN)Ip38nO-}Jd{IQ4Ps|_;&E(jdiRGxFj-}v@OXr-D6$Ulz<>g2eC^4ID#n*N&rg1_X6`eJcDIjI>m)`mLaW%GB!3rNpK#T<(Sx_w07BC}wZQn$lF(IfZggt?4QH_uNpZ#cg_`DT1krqd`YJX<(!5NV)MAk3ad+wGN>G__C_u%43KFz%oU-DVRagInm`IiCgfD1OjmvzXIz@yA^%Z2FFPrexjBN&>(%o0Eh4u<U6~d0O#uW5>X1P+$m>)u!1Z^$32@~7(tYVbDNS?yU<w%bfn@qdO=(Z8o%!+c#fW)U?q0^!^zVf}6&@8Nbaq!UI7Zd@Z9g@(?WK9eSHi6M=3ei!k5>4AN*1(1iDyY;_hqF0@R?l+qe4A95AU>?Be5$`E%*D3Kh2RZ&WU8<!bEDjhhJu4UI<HLyVz#~(q?gp^v8EnSPnK`1keTi^s|#jXz^oK$s6x^ykQ~Hr9oFemPlX2L#c<$x4Q$gq$G;LE{pjz*$o!QuQo94nML3<?5=#M+wY4twO&%A`!F5FoBBB$ZN>J?=qXnhS;LK)^=I1*}bVm<iT^r7d;{cM17}>z&0(;)}&M^SW5TOsJ7`A*lspTR>u&}D|UGUL~vee=`JrTtu;LTVA16&!;o&yorxT2XE3@AhjbZB$5i`TjAy%tmi7Ps*M7DNRPaG%w%AXNLp4+Wc^blf<&J%Fx0XRMd&r+spA;mmY*!&A#sf11zBPIrvikM#ZwhBz4e0Po?`#)8&{ZO-36UwZ-fphLxWUJM<ADpv63U@K3c;FtAqO?1#v<YEZ8GVh^BB*4icTmmMhB{Yit{md<_ihcU;uty-Tjodmc<FEdt^;*ojshtD28VV0W2VhZROWq`hkqN*Oqi`a0I#z`;`roo7v>(>i|M1$2H5G6B12hyMXAn|64TjI5dc_pKEd>sClK?phk*=!r#AQ{&uO5qsK_P_J%)YA$_(Z=t7hQp8r*6h4^zMFf-+=<EXWSF%K=h+U(<ippe3moPo&ZD9Wj+STZc}Qw>g<dN4cigQ_1XbvII34}kHZhSDP+f0_K>(Ko+4SjrpIr)Eaip|Aen|au!QKFmOpNU@^Z3|nG61J40!xnE*F;F_B*3Ox9Wi-_F!h+$^MtF>b9ij5bLHgAXkhQOu)4P{1j*4$HSFN?qE!g2{Ue<M<x}8?uE$oterF9JR?oi$dOqjMhF-HPWK_J!(5{1>~5-;0)zfVD`-svWl4fi9E@2AOY1>M4JDw%==kBd2<s2p^A{a-ohryJE7%n+0RP5+joMk#uRT#h+nYAOZ`vROA*@cf62FYbvSXvQGE0H=vwM6#uttC{9J=-yQD2-NFTCyk<6#8xF|i?y<Xg6Ex#Po=6&{-K1qV=Z$&wyCxJ2WFGzlZ4lGo>$DVkuCNoTg}DuuU#h#L|#hrJ5m-0IMY#YWR_FyjwuwmPVpme`(5SzWvuk`(!rCb|n~q!w$*neGiTfuCyX$fIA+T7i(AZVT}efs)3}rmv>e@y!XKe`7c08>p#;9(-Mp)RYl*Aun1_{|zU_3G4p{MBFS!oH-2s@)qC7_&TnSPOB~{uxT4=13{!V2yX)(e27pj;ihpk5KsVK%(hHlM==@1ttkQunb378*QV4AO7n!k^OA0^*>Q(sFu!Y>*wlPD-wdRpkj#Xq1#2LzXa|=HbohI2EIg!z75H<rLtG8dQ~Ej*$%R5qpz{nEukJVdg%BmW@+cT#P6l#5WJu!!q~_tc7I+rC6i$mQS@~cxg>Ypks;^2H*7{_ezur=)Ae{Nj7%fDB2*^`tytNuJ&Rc22mDQz&foF&m4QD$F#cIlY)zmR0T6|y*8t|JO7Mh4C8jjg2=YdWdq)dd7%2AjW_yL{6G|*{udcrwW!Nym~d0=Rp$OuOwFzXQ5Ns&oxX@e~&{_1wIK@fu_Vcovz!CNQHiZZUeuKQiq$}#i_+S|M02QFX(fVay~J@=2zJPgC5SyXmJon{}fj?(QS{I%8)ZW#4@cik-9-OFwzge-#6My{U&lxp^AM5gkeT=|iml$deR<Af&7NT@-H(j0)*sK~2ULOU;>j|dd1E|qMwXH4Y*h$l4T=pzTmOa2G(-y5@V7=I4xM1{9+Kq@LYRQ7+G8SHLSL1)oh0~Gqh5Rzs9e(ruL#g}*#AK`+GY#*&8z7SBvUS!kKs6pEp%7oyGzG&7o<7S2XInLckYo5OxfJ2EBp74z!RQ_!}oqu}%{ztC5C4HUED*bpk{d;c~5F4rF`jq+N*(PYDVipnsczr7`d2&R}Ht0XIuX2fyhnNGtY^(~CyfNH^@b2zXPbawYj$lsBO1zK;jW^V9!!^Erx0dLe@0Fm<TBbufEn!;SDpGe^?4hjzutIg|iX|d)sA!HqyneN5I5G=*`PDQ1Jm>dYK$%i~N449&Ji2$<&}q8dp4aI!j0A~^5yGMt$QD?ENEbd=H<rsJ=jhLISMNJdd=G-9M{)9mo$Q-E5hCQ4l=U--MJD!nWv4IYZX(XrNrLb|z}R%?efu{NXh#LrMMpp!#nk)9x(iu;EF$4UPkJ!~RGQVktkkVzoW)z{I&l<>7}K~I)x`XOhzysWTA+fEZUq(JS6qiq+lgvxB(^x(r?`bzkZc?_=gwQbkT)8Ha6Jz{O}?s-0aQJ*7)=>&ez4BTQxV267f6b`aVlsZc%L6TwuugFdWYGx!-e3TJnmbU8?}qy0&H*L8d124T2jZFU`6=ENtApvYiCRwCG?$QMc^`(3tu(!y%LJkwnaMQV61f(+=_)9r`6^lCIv<hQvG|lF6nBGKwU?Lp}K~|Tmw4%Oe{k1OopfpERsb7Nsc?drn>O^bVuBd_($xm&<FH@ogZRsRN$Bqn476%O=n;Gi4wx@oifRkRN0#dSlthX#o@uCLahS20@wl+M>i?999;GF9IvDtHeM}8jR<<=8Xc=De+#o&>rHAw<SdJ=Nn&g*l_@nxFei%0WKnmks_oCM$j-u!C4F%Df&fSw=~`U$53{jsTnV1S>Df?_CXECd%`_wZmmGzN0@4U)(G65(bIu7G7nB9=Z8i-q954#t9AFq|B$djnXkGxYl>z}IZ}wDN6k#NAaACnBp-kA?SWHfZRV`+yj*_rf&l-kd6b2Ky%VJw)AQ=XeLA1^nl9?h{b-8St(N#}Y+m9K_o}1B7pY@TjP(d+6PqzO*2qUk)^6P{BUW^zP80%9h-@kX?-AeN-$4b<7-}cFiPdiF@!cI<POQpnCUiHW<`74n)>55h)vE}o3dsO+&QCa###u%wkUR@)TsE`tAO1pc|LCNH?O4uEVQCn7a9X3LpM3oWP(4Qek_ey!r&m|FAiA)|&C=xQu_`0voy)x<dE+hX+{-(s&eHBT|h=Y86g}mP$`8DgZgd<T>CJ_gwv{oYO%@T5CS#bxa$mim}-_@t8j@@01Og<7PT5<UlXQ=SCq`(Lx&hGB}?4A;dk?5eT%?h9VpSWZqWn>qsw@M<B5|w4c$Vca<Jaya8W4CJ-icF0dxA*Cbu!uf4kz80{6MqrcnYj>&Oxi9F%m=WLG#_j6L)%Im0b9-(i`D~1Qi)BeV?|de=~`==7jyNC8fj!I+f=Ovr|DOzH7WZH7K*@7_iZQU%+S5o4o+;6jG<c2naL)`f&n2h$bvzBvv3fL>A>3aC&C@X1x14i(oDJLG^=e>n-pzDU{LKQCMvoFA#EaE)x^+NW165b9RUOoEvC)kP}Sm{6J%LTErgdX?FkjyrRRhS>nlsd46Jo(EGpvExW;`vEDSR-R>4*U=JI%~>ERv$a{>vKK2N-HtBnq~kN=>*<o<sx`sP*Gix<YBZ)?n`e7%8b*q9mjz@i9mn);~#=D|Yni4n+f4+<n)+WLH^PX=3jS-o67-iwo169dV@V&h#(0R(loE}*^7t&U82FRjl0sr1a>{@6RdUCNL73&K#W-7+0lXDCz?6kWr_z)mHbFioA+>K-<*E-;(TMx&{4*=)Kalh2}W1y!!F&Fg!C7b(2mGIY-hH?;Wu1qraw1oX8dV?LOEuOA!67_2u@(kYO@9)<PjVR^vCV8lqQo35H>H}jO3f;FS4K2lLp0o!vP(zO(@Z4DE$6fA;5b1+BM0Ffm8K1Skm9*<KXVLj2aR)lp`!WQ#;9*;-5OfuG^X2+sFjB?DXuG&>f@-U886^)Y4RbaS~yAESJRYdPaW<@u%_!o?d4&BtA9eV`|4e3%*s_r`mw@rdwI0<i#51Xf@-H@r6T)7=;H44;E)LN6XjVD@cRT0Ih*0j;6)hf_$KzO3sQXjbNx>}m5S{<D`Uf6C;6RfCACt4Iw4E-GB#_qjeDcN11G!+7<sfxVyx~-l+Gbm(~2IVxXty#5=7Hyhr{(Ao=HBcDY7Q;$IWAQ2m@<sjcYr3sfRfM#jYdzJcEF?%<-PX5-1!OIbYAt6mwa?UeHV-sb#1>l`6Kpi8_3I#<87<JnKCDAp+<_6PstL5&xCRdq5hyG;P*`wqyu99ypDmz6xBG5a0`ocs6a#FQKD807P6wQ>&x}GqJOsDCJ;WPXiqWHpS8q?0uK2heXF9$jWdHro5fT$`bTWpTo0mn&%R)V`sYxGq<wGG8wI)nR50+4)KWBZealwQCnVB+xPG`Z~*}?CA-<n+dI%&0JK{K9`wAe~3k|Ig+c%n?l?3h48XPVNKEMS#NB|1m!Spg6TDI;9yJiKe`X$!fCE;JPn-fmqNxCe&{9o5<<!bun!jYevW#B{Yg%$-h$Lvc9Law}unknXF7%M@rNM01)Q>pe7FLUU%c>4C#AFhUOvIDkDmumJX8Km!~&00NUqB99q~@R$+U1E*>LK*oeKGeW!1z8CMr7(cERFROnyuWTO=rUdmJ7@V-)3lzw}(r$-9#7h)kgM=<HX51npfMGSR*s5q1%aGXw-52@X@GZESU3TM$6@&-XXB|fU6`OTdtk_FPe1&A<Q5y#Cq-1veEA(QdD5SL<jTvMHmophptDBE#qOl51)fiJ18yil_h^*SqX6%Pm5+I2-A;Cbb*;-Y#jrE&029V%jO+{4SHV_bpM1%xL!d4Ly5{#Q+b?bDP?5b7GFq>Mf88rF;4Hos>!Ie@&<TlqU`8A1$wlXYiAdaN2!O`G+i>&;R8mn|y<GWUX1@!l&YYouBcbyeCZo4N}gXQefQw90O{>h1A$|jv$F-vkA9`aGBonaRX#F$4xyN#$z6kl`L4261LBKuCK^X}<`be?~%xV^D4Ij2PaWu+PAK}3Q%qo`_Fi;0kcEef`xKcs&C*h!5><5}7gw4Uig$PBwVI{WUrw(Hd_N`Bv!(fz^a&*Arb&m&}KxN<cviZd}tOfcGQ#;(dV={gf4wK1#DV%E&t$ImCO$had!cyE>Ma)j36-q(HDFWGy)xE}iO0SN>lc);q3DB>h0!K4+f1)B$*NF!>tA^?HM0{{~&(S*liih$N*S;$ysM~8V!iQ<S_RfmO|m`SZxJ=kNtkfoXpo(S$*!|brEX(GJ@Fd#7wT!68M2MGt#^iW}|z8bSg(6NqMEk=>EOrFh#XEP%UTP)48`hl2obH`v4qgB&&U=<NDFBfU*bWB?T!{X^sm}ga(n4B59Fz1DPXc=Z`oncJ1#aOGBS&Z2(`CRSzUB0*6?eam65_){>+_Bds?Ec8CZ~yVi=#kYQZ_C}+_Zsf&_qx7s;m7CCJt~Z<VWG3_?d-1o`W~(?|L(i|x6UoupZxvbmmj<1bJ*^$&o5i9t}}i#<i{Em;(B~A#*fbXmcRQYTaWw^D!=?ye&74uk-a5L{TQ3$gYX@?T=vzslKDxwtiJkqz<&20^2L46nVbDtGW$R162gBCCDdPy>@Z4g=uxh}jl1tH!*vV2pM3tHjIZiaSvJFsQpRo8j|nUveE7>A6a7)Pzl`j<6YBUrG6<hs{r)IrLwE3?{BH^M^`*mYE!E*;pwBlx*fFw&yt~Wf_in2?otcgJppX22&Ke!Ob$PMS%}$%rP`;By0*Nqb4<0md9B>>!7#4&{V=%F~F5Cw01d+WBAPD(TM7^=WGC~}j1`I|3L-rkzL3k8Ma30LmKmn#L8ccLYdR<g&K51fNy~twpj}VE8TAwx_HW#qsU~paMSu2`R`>ac&BHC)|BFVW$7TaJO)n&T0iIpL(34()w(17)0-^Cuoi9eRX_X~MB`_|p~t{i&pye~w!vM}$qJ&`h_FpTtgr-VIV90xJ7Cuf8SgD{C~IYd-OssSvXodHn1o_{}k_uI<r1Yfa!hD^+>Gzoy19842XK`?wKN&5OmcV>~eQQ?d6U)w>xo<Nq!NykdR3s)7!djAohJbnK<r1iY27E>G^zt|l;)+)zRh_(=IAxs|^hBVIC=5k)b(}gppn6ae{)7tX7O~uWetACXQwQ23tug98>L%M2$PwRXbTKi;7o(j|^NaA1xVEhoN*Z<6I!ZSOo6Z1%;XtQCK%|;<G&(JFLlPav}0;P?p)K^Kmk^lst0OMc)93YYjq~T~V63MbKPsBYWg2+>f&IM_)I!G2nDu{&`aljb^7!Uyh7@182%GO{JH^trnU@Fb2zOi9u@J%FxiwHUvokptxLL+>&usRxv?7Sldtdm3cq%DAASlgd#`@=q(TBevag0koXicNFfP*%iCfk41Gt?NmN<?Q4#xrAuhQsvhH499A9oVabntJK*?*7KnyKWz!wjs0vW?dl#dQmH?@m_Gxn?B>6)iUB*~frU0)G1*4RyR6j89wAX;1!Q)k6n}BFk<<k9hBiuKH4sn=YtlbW&e2C*mPRvELa1l`Bhw(PtR{a>;fKxMt7Q*P>zo_d+o0EHHbUy&1ssZvCP1}z+fM@sB|ix*d#a@r9gW&QcwQI5<)cRX;d`QW2s$Wa7vP+F5tLp&8z=!dek^p!lh(P)F}T|?;rfjuhZDg1$a$@5T_%W7a21?gXhir-tNy1w`Y57au%#wYy(9?QQ?$^2OhSP|N+MGPyS6qigCvOa<562XQ`=x=g5p3CZAJA|g1@#kcPbH8woOSddfX+nHF|<2^rBU-`_PQdiif>`>uGud_}ECfnO4H{9rVtShTAlqHV{6d(5?7PFzqMaKa;>96j2LUI+0SX>7#Xn>66t1s*EN_l5;>FbZbr3!*ij+5fdFh3t{D0v}4Ks`zt2@2;>9gZ2R-pkm*Nf2b~tsiYL!iwOxq0{QbCdMiu|M+hM*S!o!oeDKaKjM;X%#S>G>Ules1UrasXG3ra!4Divrz2jN0U6t%M#q5Bcf+6HNsSHY3yl0zyI7GNQ$ZCBw5K@MN53EkSvM^N;)`0mpkp|N6xtkX|L-mxUZ0i2I;ir_u<h|M0UE`XVPBjck=6^71mym?A$%^#h0pl(#Z{EYIcSzJkwr;5myS85Hd#+|BSO^qsF1l7_}S467;N08!-l>(aoA&0Z0lCPgU&Vl!P1YQ9f>F`}p23u3!6?<0?0JnoA+Lj}%D<>qDB3cmw%GE_A6uxQsts}q026M5}@K>w9Z?zV()2e!d+WIndp8#y3atYE`(i;&K^@|-pk#B1x3}UZ!5IY?FQ+VbP{MK*U;KVGkn_*VYWB{}8W!K2^A}OgfVT5Qp8Al0K%izGQ>Z9l5f?tII&RrFl`QRr<b!4e++sLou2$Hyc=Cfni1DTQrlS9_Ypr`=g<g0L`_Fusk6|3lbR&THsqO&G8#<C>d6N1fp)2puIyQL7Z+UmonL^3hg^z;{=uWwUV;0=PX_NrnCi0d{SW?(mHSdkA%Ngy?4i<zt7&gh&43umccg8;-NwZ!mV7j>$yb!SAeH=RlO0o8-k>V^J%gXa~_94weaLl8C?8lx|Saw*_17}RhKZHd?Bgm@+L3unjRf|JzZ%5ZZwSHs=fLeMGYN0dz9D}Io%H4f8%0Hna`jX-;ebEg%sKwyN|*^F?kugy=<7xi5iW2cG3Cli>mP7@>jH_<ox)DknRjpB{W`^oBArgkN-(1w&6vAl{;SIU)WN`=l(c-!Ct*|DAg;lv)7Wr>8Y{_&7^zca3R=>4@-s(%Vd9rA3PM;&w<#xl@jwpY*!Ey+xPUNKX_pp}g`jn1oieubWGZF5;_jADIGrt1%U0NCKWQ@NzDf*0+X>Wh0^+=|~PVKmvKmd9L?ysrjWl!^LE0K4`UiDWd_GeKDvf!j4Xc~LUvH1ijIJqh_Z@*7qtchxL^ksJJl;}l2s?6rUlZJb;b0pW+7CR~~bIp0-ZBkOh1TPxkOOGU<uH~{^yJjpogZ3PA)fCf|A{INBa>2eLyg<|zknwUmoG&;t`KdBWSwkK!mi(mE-u^dxjjq40B7ILc~-ZIUsvG4VYLDIg*(Ss*rR%AYIvV;nJ9`H%i9T)gEh^!Q^OiHJJ2CY9>z-Xc<%sUZ|tzOrB@!#_=S@SxGtvzm{aAu9s+vaRGha#yr*0F2mCqAs{F@PSXN+pt!QCy9-cgH=ETDdL?0x)tZ2^!J+Z0|&n5p!=Cymgdta@vJ!@+=yn{6BS)1Zc7+KZ0HI>I_;hytN>k;~T)5ov2Z@Zciqf&<hP8EnGR|w}(CqP%qAeu`}wl9|BF&XM7|@u7$qqt+HGks_H*M{s!`1{_STc?>gDMXYB#+HaL-p=mgUK>3zck-*C7z8Bgd<%T2MI!JnscmDmFEA_}g&uvSxYxWNY@$$v3YeKW36mqL6@#h(7KLc<!z5w>3XOe3XU%9o`wf-h>e7bDu|Cg%|7{0$*yv_B9qsh-MK1)6bu!9x%<*=XugebHPec(-KOPwlL@Teu64mLWz@V6)05kF;9qw{Qfr+fFSvXDHOMt+(}als=Bj1oUKVI>yS_3cAiV=(0!chr0XAPYkWZ1H5^^O3V%0{m_*5{`5mTA~sdkTg4PMR%n?88lB1opP$L3cx~s`0czYhYkjDfehr506oPM_jTF`_)JKFA_)nT(cZH+e@`{idXup}sw}4buV<N=u=K?%`@Fo@@Dayn9Lu9X;pg9mn9a~a1w}+zDaam%!!VAE9x*xc|f>b01RDf;O?NdN~4qBVt;S?+s^=7(y?%PY?`;@vG?MLcHy8rTXt#srF2IS3DjwH;0^)M_}0s#E)@pU<Ei(!c1_LG9UYPF>clCHPq#)_H<?6_;e9@{SCZwt6yPK&);MiNJ%R0^iw6#G?A23-guA<me*F)(^(JQF9ylLK?wSL!ZL`B%=!Uq}}L-?%Sonc2giXk*@Ri!$i%KAX#tIX{Mzu+yvH`~sJuR~gjA^h4$g;536}cg~h|zW$VqnEuqpOt<}<kdNjjW1R)14esc^O{6sEw#ma2s3*eV(Z!yo0We^@Hn-)RUoz2c*bnw%n|t|H@V~t%6wDR#NZDXN)8b(+$JT=qOs%-zPC+R)DU_k;)Tub#-HOb|Y7jkY!UF&24m>oU@ndVko{M3#Vt%A{{*w&IzQ!OMpT6;_`v`=zb6=frt3z50ExGBz9I!!v>LLzl{l(5WZ(TT#mD+yOnthl{YM4Nabl4&VG^k<-<<7L>4saA|2tl-a++h#k=#WCiKT(d9sGEp#rpGZsI6yHr2JB868f7)2Jb_Lgsy+`F@0oTZz~-^0z3mUMeThm<7~l+TH-I|kyi};34q(+Usl%Z|JR~Z`+XduIGG8J!g=rIF?sUvR6FZ~@$x}YQlpY6;DK#4TKe`fOZk=1yh$ypl{BJhRMZ_7mzDch<LTW(Y!?leTr)$Ph;&J8WvCk2?0k-=&F*i;wf2$E!0K%|>B^la(M1pLxSov!ONG!+$lOfvGVl)vpzfq{$Q}_hXdNiZ|s3Csa;B%D|%+5g+&Iw(Niv;cA+$>$_X8u)%<~GH#-%=JvSBhiBAS#{L88_0%i0((@d0hYrWcRPiSR&bJ%u8m4)3Y9(8jWkGnSp~IWuc&{svzj+@2bNTgyOP3EI$;rH>ft(U1wKGLgiv|G0;H%ji5SkRE`#d^vY5>r<R=F3~b+)QbH2GdtQJ^q^J(NCO&KmLv(Tqm?hlswDIL%dz2ea^%M`g8p^{Cp64qhCK#|uM8cC{#gzUZ3oT01lH77q26L^i1ou;Mr}4!2Ns)5<MYuC9DkJz53Co+bR?$_tP%=LVfbQ}=DC!&nT%pA*HiK82B6mm?Y-Dlk8r-9p3X|rp<7Q+Po)4o6gvKlAA8M4uw6A$E-E>Vw^B8a9hEy-r_vrN;Rl&B-EF4(ll1J-m=;)5z*fizDHI_<aI)MpqYMpd~6Cqy}eQ_7k5+28bpAj-1f(*2x@er2?y_bhw{3w;7QabcCGcZZ#@gh|Cr2})O%)?jT-0G}oVuJDGO-F>W{O5LaJRSDH@YHn;@pSxIb<1SxteewJ=%6!DJeKv@Lf^RE8RFGxqhp37purSf9MH`-KaUH0poXwL5{pm#daC+=HaQ4dyHqJ2h~9YUHkpscNUmC*hs8vpc>~z|R+;`R@NQ7KG2b{`iQJv?{CskYZhi;!X$mkUAN>ob$Z49_xF|ikZ}Cu<KaL3KW+9O{1i*AA%XINCwXC%8pcQwVdxh}*)_VrD-RU+8Bef9J`|jAEi_&LCDOTLq^+bU8#I&zDi~Hz39#`BqH8k!M;u`lwAN(Kcn<_YncS`Gg+8d*uPy{;Er`#UD_7dKGl*^36qC<HtCour$G9Lon8n=u?R0Z!_O-VrL`VU1sq>yqVmt8quzn9uo?lg;ceiTB%MGo$CPT8X70aP_r(rPf1Awwjlv9<Cy&gLHV#+syDst}H0dojK`xXq=ibi=xa5n<aa)D&Ut9CImp*H)_IgB}}L523<mXdl%jUpF2LjFed1Cj$BHFhqihjNNDG=J60Cr#$2M3n#U2<>dhSJZUsoq=_3QHJCh;k1+bk9`NakqFC!BMb&{Gof~^EK+g$e60cEIn#MOVZawA9d<dODZ7^hZtcA6I5iV)U`O#`L$_w{X(I_ImRV9E!0h&s;Krjq+*YO!R`YYhiJRI;%xQ1fWfgvFEsPB##ZFCZfZ14z>G{+q6{rSo#+g#VMWRb7qNMy9uNzPuMd?o3K9b+LU*c5>C!6bcM9%}psNX+}CpH&7y2dTYT`SJ}Y0#$GWMI&O4@1r&)HMo-3Gh3Yx$w{LDoapd{oEtJA{WRyoo+f}ikWtdwIZh*1@An{UjZtYyD(dkp@i7s{OMwj~7ayEA5VuIs%M(h&As~)c5u%e2cnklitu=(hCb<#z&0dS#&HrfH^Ewt>4|oLB0ZkvU00*8RT2g7Wt$aiQL9r!KIYuFTa}NxmFNY|)@w(NA0V)H%m^+{=l$K`4Rt@jOVU;SnV6KuDs>FFqA?P@*iHYc#UJDPP9Pi%cNy~+o^nhsf@El6BXA^1}p$(t0_}6d@>OS+NKg1}VEL^+1jX-}f4a=cMKo1bOfQvR7eMWj$lyvF6taO1Jz8QleIv^Y<ZwfVspZ^>{ZOqqErAUccJ^c6>aMTb{)|9HhXUi0ushnv@0UL=%xoTGZ6T}D`4jF(3XHRQ+i-u6!q*fQ(qXx{cq_xRRH%y)G{|ODPkfcmIx`je5HS^_$Tf^<xzPLmXPN%8uuSBsI%qPNkt)L)QW4X#^eE<BDjP9dI+z$_;()6A#xy4&0Q-X@?pNzp}r|A&195C?=i;G|paWlCSaiA*~AGuQXs1c4qFK0nG#hg@G68N23fu-zf8vbLpm97rhmPqXWU*Mp+aWqx|jTV4c;WqY=VDChx!~%K%-D9?Y6S%piNZzna0#ar_-Kb!I1tg85SoGO}o}e*j<Z>!3rShErckI(`-v|aP1&zlt5!rGS_d?7>8C3tMWuM82)XeKvuy`H-kokb6Qqm$qukzP<QuTD0GCiBoJfsrCv5ovNg%?bNC6<O;F0FH!H4G5%^6Em1cga>ZBBb?$UAdwFT?6gr3@xEx-lx_?n^5MiV90E6Im3gQW7E<|yv`K>w9hrOUp56Pa}7a@Wkv&8Xb&57G4TF(uAjHbkl5lGmHnl2)_g<{iZXJ^6~B*<;|AUWmi*8!+f*v%pPuLr-sU}|8t*CxEVTZ-ZQ{s#`gQ6btBW~PR9Vng5woEw?4u+RA5^7WjJqq1c^wIQ4l}I%X}N0#qi9d!=9)oU452V%V8RK;jTY6IHl9iBt!pLuLo9bu0`oQTNTogXQ3oQkhu0haj$x(4?r4yWv7$56C8Y*>YCvqaS!|j!RGX5b=AtHaYrC{p^_P<3?!&fax*lS{2;Xjt_1o=mth<VDE#<{shNl|U-P>4a)&f^@+)d3y@-@Z<96Ui9E%6|0TG;Lrb;@mx+3pSndKp}dg%F3i2G-=Wl^a|^p(ES=u60O^OVso?+2^F*whS0H<8mT?$piZ(Zo~Qt)P>$-vdLd2yPt(o5eT-o(g^{-HOrwy`z@A8i;Q;Lla?$V1j~ejwi8~|O$6v>Ak#bqDwuy`KGZPwc{?Yf=lRt2TZTj9Ch=mdi$9rIo?IQ|<WHm_k<LxgYLg^d%hrn%iqDm-I&Ulyj9&<rTv8uNP?Zl}Nzemx2%?&So?-)(cm>VSaM<dM6qLhwNn;IU1c;u#NKejU<o~9=8J`h&Px!kz;By)mU(d*$iQZ=VR8N+2Z^e2rvfc>l$qW;0ck362m=i)N3Wx@?c-xgQ(8iv|jK$DLZE4eQ8nR4;iTu%WkD_AmXeS;ad!biGC*x;8$s5nB|3Qo@WztSMM;b_uqN3P58C3Snl<QZ6<>t^!0@z^6U;M?yYj~?kPOQ24_)noAKR)e7>8o?B@&<eT*`>RES%Uzc=(a5Gz)kh{cW)BD1{X*(3@F2J=0vgNOPu6WmUKGFSmW9Hn;l?yCZ1i1i$EaQg;w`#6bAZtI<)$-c8xo2G~QEg8Y3O}LBbV@G$9;^KJcm-gn5pCCaq2eGr>Y>vLT?tU;lTtB+KWWDi)DHpJz=*w?*d)_$>0hTHDP}fJWWOME8i|djOObQa+9@?kX2D-5FHp`>l&e^C<)ExWjGPN8_BaY%K0h2C@B5(mtSeN5A$zntIM;e&lMXNwjTgNKZDSuU9?;Wq{UCgyoc}5g0J6E-g|{N0!=*;lqu%)w+@p;7PxL7oSrH{=bsIO5m_r0bn8rV|#ONr;mL5_I|WFX}VZiBia6iL<-PK1}*_8+qtYzxTIg1UK{{Tn4H1|Y+7d>CAdL1^-NJUk7;K3B5M>O_0nOFb(NT41>CV1Wp<qHjj5ScK3b+qra2Y8tf$0{03#Wckmvj({8=IpLGSUun(C&*tvTRk2A{hV#}9Ff>4xh3o3Rqz4Qc^fES6RMVXVqf+itwa6}HT2ZCj<DmRwLl0Ix3xRRo7Z@+C*`M_&pr8Xz2MFzALvz*7Hamk-eWHLTem0f#Rk=dbhoDlP2Z_ltWGCd)#Org({=sUgR9>o5sa&O0UrAlhjTLIShSYeMNiOU00%Oc#K>9aW(Z09NF|DSuT7u*0!P+OGhX`eS!pi^IxH5JiC_GXc=2Ga^RTE%#+lTsHF5-@5YtsZA!c5FpqCISMOK>YDl1W5roWGsx2@b<@7Vgpvv88UsiX{v)`KSUisi{&R8>^-jj#x&x)22pXj6)E{a2;({Hsi5u!2CI2HVReQ&XT>&shg6L3V{7B(q0Uiz#D4BV36dH_L5D85MP^>BkMhX-rPuI=$xbS#{43}ODzXe=siBh0II<sSQ1Vtk*cby8P#&6RywJ9$qo10cON_3+V(t-srL1>?R;NXGwq$A@|=b19W?dm3H*Fi~v4Z5Nd=xsqR`M3cA)s|vEQ1^XR`Y}?bp=#c<zcWE(W~P48jpm|b)C;P1vq<i??3Y&f6E+l!M+@*G^fEa9k??E7`mwFg%LB^US-r^QGJTa)4H5j|^%uAuv`<Xk2?BEX@onhN`}h6&pAke5Qu1y4)Aeh2H)SERmlMWD*tZyR21zVMsi9teDUp;jTcY?n`ORQTU?a?0jNm*PnmGZ72pvIfr5+LpE4mh7Ch9t@D~X<HH(8^1hT(U%)};Ge7*uSH>QT!ux=<J3q&x!%3rA5<tP1KDL+b&zv6u-a&Q+zTogNMkic-n@gBu5#Cr;qzI|wK!lnR1*Oypjcyu%A3>_0rq@1P3OliFtFs=#Z@fwkv>KH;aC%edruxLD&?yrM}zWoCs;?M|H)(N{v`NwRsb4~v|5V@NIjFwccZAz6+mVS2iZnK}@J@f_Ln_(w~9usb7G9%WPN4mTi{(!5QVuHa&Mw|88CrC+5TJtMDDPXY_gi+LFjBlybP>cN^P8&%<vS%oR=d|X~iGWH&`nUSO1)2~kC)B$yuPMO%~XGB(lOfuSvW_(Fr@_U+Bpje?7119tcc*xqVp3yHccuq!a4H+T}tzlVal5wJ5{@(V?ySsJQaCyRjHb9IP8luRYI(7>peo!&ViC@XKrrIpsSD)Hd`zuRQPb{;7|9?)UGKWxwhdWqX$wNxO+dXM>G>+72-|?>ziz|_`m!N@1jf9@@+vevR4zW%`!a7<a#ZKrEsAHy<brH2!>PNmu`UI^=ZD1OKoU>{Tcg?ws(yu<|>`x08pO(+?Y^ON0ys0^sFIagsT4;z?^@vZ|1_bX2y)~dVstuIcYZ%%(>r&DzmhVcYNP`H7MA@^RJGTq4d3v?KD0fTz_8&naa4suFl-|3?;(_~87se}ZF+7eJrmI>FxW_m(R9CzE1`h+59=*s9xfqHE*D%%}jgJeR{$Js<e_LdYVt6M7wPy-Pw&nYs++a@$q-06ST0K>ufFu&P@%9m7$T*cy^PGRL+oclVDc0<Hg@I>Y%n0n&hB;ubR9rHW>)`}aX^M>mwFSHga?z$BD|Wwf`Qk57z42ncyf1io2ZUj!5|9Gkdi7GgE{2ME@K!12#GUhNCBNhiQ^T>vdYOzapIP<v{#jRQuy(vI4$p;<<Lk1R;(tKhA4=s<F?+A>1iZ;CU*_>_y-0(-gG@kxP9Vxe1AR0oR!ZdSYX<~&$xnCIM_ezU`W=ccj0Ax6-~>o-Bb9<{-|{j6F0Y7&!$*tum^xj}&7v0tAT>gz!LXnS%Ll!QEd$!1M60lzhVJsRW~JG?o}4^!ta%NRr)owicML9|R}Y@V1i#*&w&Zw>vNnsv8voQErz(?+z)qXNUFvq51v?;>)|VyJ91Lo8vu>Lwsq@Y)$zwY-=rIUg$agcTWp1zY*-^)KMn(9eO!O1}2!^n=<s+5=;ol;9#cV#nz#Kb+qBiIjW;gq%+AzvzYFTrE&OPCHoDjdx!oD-me=;hz<zLm6Pck&&SPLIE15ATLPwNugW9urua~-@M;YRrfe_ORg8_&_yd#B*TKuHWFFtRgz70Q3isnav+AjOL55J~R6eagrM7!u&X*Yqys=a%mC9XdTYUCzOe&t?4;vJV{RmT>(6ooQ)d@tAKgrtf9d<?!%rAvOsbcoR0%&I<S`mBZTMm@ZT5P*z;KPT9F2Msp|B=Og>zgy<fjh+1s&IB0FQ2e;f&6~vjmWdUKo&N{uv;(AYBRE{4Ply~!F+UgD@jUrRcrUQXY6adP<#(;^;TfY)!YKXheMz)S<9mfbPyj|e9BOy^2?L$cjZjGg&$V6B#84wJolGmr3(f9jYyg#RKmBl@1<2ld!t=uof)9xtU{E+ZG4PDY!3TV(!sPJkq)~v4k1foIHp4j87Sf@TPw?-?OPJ!SVq3+^0$z1$TlqH=Bq9`X9r@FLW^nvIkx1AdT(`)^-Qkc04nEHuOUQR{mQ`>1l+u}YuXVt$U#M-z@cZP6t@vE2}Bm`xGj!FE*xx6sW`RqUATm}_;NY-9sli=1GF^6fn2;h@d+=pmL-|IPyC;S4-Ah62oZwBZp>=bnJ`%7&wkK=Gq3z-YbtM^T*fHXmOb!!*+!)SEiM~H}`%g|T^GdcRlycKyd9kRhFugfe4_A%WBw{m%pgcQIhEuGu*$v6_v4`3ot2raSiEzfFE7CvJpZW=t~Bk1edh)EljGi1I>$YKcCbW0h()F8_-WF_34M%wH%bqCH-=b@V4O`Fv9G6RR|<7TVRn2Gs=AwY8}4HJv`+xy6tU?}WQ+S;7maCrT+TkDbpwmHKj@;Nq~Op626a87tYAfi8dsW+b8uax>9R8%s$udKgdIf9T=;H4$4mp&}%Oe(5ZD=-~5u5kKU#fia2oX2+TL~~*#hw1JplrC9@MEJmz1<C-<J&icsTQERL=W8AK1L0#*qYk|oGHjN3YH393bQ*e?e74T}&@EnwS3mBCiGdud@WcW*7WI6!K`SoJ@n(~tWV`(mZRDVcN_^MtMa3j%f*Zl@q$%G0h<w>p%q0{pB-5;%DWU#!Ll!8&&<U+mBWMIj@SF3)AruxI>g1abJ%XtNBCpAIf`D6v$HlM29lO`d0BMf7C=(_*cM$&<HW(C-j%Ntc?ctgWX_csuA{wNwbq+FeQ$WX--o^XSo?<&R=Gf@eeMP1K6=;rhXGao$Ctb(>PHt8pNTI~7Vk|g><w_`2k#iZ6UQW!;c)*;BKI9!sP(1N)HIm-W!HWl_$yiCdAWrXIDOL(gDKB7qHxlk5vrhH@Lee;Ugu=kwYg`0uJLbXS%_hbTfAYQgc4{Wn2`$kRs05Zan+e;N=}k!4;U*pQK;g~}^Z#G_DTe(>c_X6)n8aqVYK?NTg0-KX7!S}zvbX;184k!nRV&i`g281k(p3-TMSXh0Cf3XUwb+B)JgbCeku3tchQIl0yF85_zd0&?9_0*STw)K^47JohZQ9}r#NCgicLy-~fb2U{bIJjzPaM;tVJ8!WDmso@$CUTt(A+pOc*4jb3Q8FS2*}ap#KAa${$)ZkjhiXaSJEjKcm<C13OGro;u9>Pjc8?`2(adOh+ikdMQFZ7iG6&XWdTb9#N{#ENDA}63X;_5YHZ8fV#?Z%ec~D&^}&i64x}@|w9w3Xw@sU#8TVJHgEhe2yLvQIn5LYPhseZnm2>}T-0enx!r-pSFoO^!u-IR?<tVj1$;}Dq7u~#TO5!w+n|Iw4*-~#<3DYV+2-zFA^#urEe^o3+5dub*Ik^|zYSoPW4qbSS^Y35|-8^ehdW&Zw(z;Ey_Z&iG4_eiheL6&K9b8$uHEo9d93iTQbWb9h>O)l9Z2Cx!jLb&Q7E#iRpi=Pm=e!#!$S+Nf4AMOAKOD95f;MRI#1rO1nD%|!{xRrrW~S!cs^bPzawn6M(w&MGQ|GgrEEjB`$7p9~2hk9xLfU5EsV7!<y%rSW=ORaKIUsgf62hW>jZiH_Na|W!E&O6zfXbLf60Big&!=c8OR?(?cywQ}#8%1K>?qV$w;}ch8wOP)@$ogHe*1Njjo3BmzCzB4&xk$;aJx4;g8maph{|6da<(4WIWrX89LKL18zm6t2!^MeK@6KVwE_%eqCw*27j=P=?Dzv0J~~>dA#-tcY3PhtzBNSnga#iRA9DrYr6M<4;Dqyc{lZ^1zcXEcTfiWz4j3d00P$ai28((Rj|+*4L^xCkAW$`O@)O^E0^KY3d-0mSvWK%SKaJd#P4}r2+}v6Ocl>99n9~=Rq41<L#Pdv6%FmRx{LVZ?^&B*u`vBR>{Yb10YJ1837HT&jbyAbl9~c1I;PFX)4NePyh390t%CchU=LQ;v;Z*$5flHuLnvtGk_mERPbDU}0d#0wNhS?nP?Acv+H17IdVY&aLha!9L1e;8-=@7WTxdyd3(ChJM(*-msLm(=e8gbG521X;vLy){UF?kb8E%avVgP#%UpErb58g8DT^&(*cK`K_E-j~HYf`h*E8UbF5k;FOmbhh)MOjrK|yW{``tbfF)d*Jn|a#!Yj-bm+y0Vf)sfc48aFYf5fI1{V8bh?$v9YrPoO?JwOydZG$%oe4o!WZW9cOK}c;z9jKWNV^Ty9hk-fOoX$a4C0uA7*V*W>KLYL2yy{*SMce^B|t2P2fwyMUCFpkVtR69bwO_!V-Eg%2c(t9oCEW+sCllNq`ozwZmO2;tP?cO(lRuI<;uEN}|+sg?O@Cs|`747LuHG%Hsq5p>bl76ZQj*b{FrB$$`vQ+2jqcD}H{H09n-RBE^*K4vG#(xIEZ-FT5B}uLnGd7LZmj#^X8)cSOm+ru6#W#SAy-{UfRW7}^4;K=SKse4v)`9KQ5AV{d;RWjR+&YxzOD1Aw={w;NOqNXdG9x!{op!90PZh&sl0dcW{&_0Q>intJ9n5F_qPR>2>GMlLVnK4OfCe-%<U_)GZ=(m%!b?fkRip|n=FeNreYBZ(8f1A-ZKh(y<XxV`F0SyzBn=q(!1_w=I3mXeTdE_O7>BhTuKd7U)VqDND*MtD8j;3$0H6r5#X#@zbcd<~&3FDH4e8AF9<mP04IF@Q#a^&wOPorsl7mKTgka<=h>r||}dX|u98q=<z&PON)jroC#EOF(N;lZiHVDdo0@DFD`@`rD8YLYt2u?FE{oddOVvbCco9OWO$O!El?z>~GwB_bQXl#;}suC>*cS<m*tLhX9)MKw<$gcr`HAm1{x>s&t2ZTXXwh5mI!Z<#uAD*5ndK_)<-NVzIjp>VvI;%L!_G80?)s%VE&Q?<mlI;f-V@hH7UWylK-2#p1`j=q#!)6turzZPJ_Sac=?H__0#V9c!15J99<FUUYBw09bV@LQ2oTI@iVM6`b+(nL^6uUpa!i!BvX-i00VgRZ=2m${78WQ)YF5zhimUfUp|R#i)3dLGy~c(OmtNiNL<=0`ai;Jy;m5z0u-PBx|ZIOE;_dPNJbMmu8nC<=hYqeJ+)~jsgnqVTlGUNM)Av1r*Ey(KtUup#SP>$HZv|`4xC?F{k(;Q6qsqBs_IUy_XY;&UxQBu>Qatz0d9^#L8!xbDxYksws0rc40TUOm4Vs6fNOh7l3SJ3B2%{ZD)3csXLol`9ScFpMUVU_po}^Dp>dwsK~4tx}9-YOWgb%^W(0V1DXVRQbx$-Qz2j)#YYF1{)&0tJ2l3%-!3$M1t6Kb8}^A!SjxS3IE(yku&up+YYY4puy}V9K^hV)oJe$I!aS6X7*EPVOL*9n{aa^(1Js*_@Pf?><02HGyb^vMqqadUH#hOE5SS~aCFG{`!*;elXI06!gr=7S-l3b+<T722S>IUfemSz~5UVPdWGriRyG_L|Yji8#Md{(JiMV0CA6g+h3nk%h(~hMHLrwo-mLw1M9b(WQcG1lBs4H$f#l49tR0wal%pndY>p(Sb0J;m+^HWDD4(67(N7e=gS8;dafCLx}S(7oIvJus?Qv}4SRHEFkRAb4CvBwk5Z%Q0EqI%*k<EDxV;Ni?UyQi=s>%){dCA2K7!OZkUVCZ_Zh_sPT8L$Q@x7mnr<{D!I^=L)$$baY2Egr7rYK=W!<!0EY3P16B-Q)quJYjL?)EPpJD3j*Psfj|$gpL|9nEd3>LeM%r)47Pu<`a}65Liwz4GPZ)Xhq_5b&vwADGlR-PV!D=^$yePnDXObnU{H3BS;&D)*M7O8IZ%G={;@>TjqVZqdHA86UZs3KM47>SusC%P((70FeE`Kc{B8V0P>?M5fE7+Yk`x<K#<yjZG<2=co6<vqNjqGPXV6<+65W*!VodExgRyU7HwnFFGtLEpAiYZXN3a2TS2-D4rel=+Hc=t5`s4K4!p#9reJ`%mCHmr7JlE5$Wz9HdQiRILa<kB*wMfItMCFBF{aPKE>7)_rewY)m;_VIUJAN!SCa&G07<QBs$?N}aQl#H8ynMi)ir5|t-AoE7D5zufK&o*iSi8_AsQe5Vae2t*-B0Sg(eh#XinfsVvsaz-5$Bvv7xCK+}fpOs*_uZ)5z--J|cZ?>?A>Cg)libHp*f(?5U57G~iHoc?Q}zywh3Bc<3y!8FjQOGw<-p>-Y6=gVvADyVl?kr=uzS)6c6)HSi6ua>nTqk*U<EDr61k<1`hOI&qivELyI@c3#0v!Q(Y71-U@1e{L*JRlSt@H&SxyyF(&BaMcW~$wG#KhyXw%Z-D@wFuG979ou@yxCfaFL>x1%VpeKECF=L=4_`WQib7s2+2U`oj*RTNV%W<>1T4)c?rE$a8E2sjIqf3KW*^*3{kemVc_Vycu`}C3!R`j&=}fyy>a?0wmv((@oKfVEft>tV4v8*?=Y|HSOczwH#j6~xHzR4;&jb|~*Yc4;`*9?*9AQ4rSNst$)QfWx$k~WR1Sb9BFbNWdu??E}nh(hY&xuEpJKEwK6u1p57{eHh>)4zy+3EhnWtR7l9z4E}FV!05Ye>hXOk4PKk9V5kf4KxT0{iw%&9`Efb+rrtT_r4Akun0fLOlU%$ifMaP|2jm?p}fKAuK7>+2%8rpMaMDEj6-6!|V=~Q{eNA_L%%-Uak?X>=~K)pV_Zuk*WTmQ(vP7tivNkSJx{}yb4a!M6VKASkJ@;matkwT&c!GOT(UctHLL{UWt;Oank*^?Dk=vyVkl=oWQ#s<$YsL#MQ49OpltKb&QU+nr1S_sj+43^hCm`9u2H`V>3Ay;6rSRYM;9tVh~GQ0Ac0rkbC@fuR@4mm0O=JRhO1>)ksOLkIy|~^}+%@PU+g@#hE=ho7G8^q_8!AEUnOO!49El6@X}z5KH8xO>a3$Dvae88x#_eXyMIRZlq?LKd~O>?8H$%28SVh6$mkcwOao$j^G;MSP!+K8i^gFA3U@bs12BkWlUy#-3)unI3Z}r-VS0-nh-a-{+N)o4?2;+g*zH+X2Wi}%?b?hGe81CS4RQMeZV&{93mUlW!4i?ZzGC|u|<_wc%q)(zD1|8OBmh=<hs08rEeMJ_&`U@I!?=9ZCiN&rKG0m^29QWFZlR($1u57!H6u{Is^#v3bM|bx~p&>;lN#;Jkf3OY<@;mmF`>`|8dz2J8fRT6UYl(1}Yq3LvvEWW~^58eZYSs+CO(6_M6(H37-1%l^gCManQNmM3TKLadQ#n#+$={L~bL1O(5P$wco%$1hKm31w-VyLfoRMHHs{KR17ZbV7)fa7)Y)q7gGv3DX<9WwhIr$nHc3+aHrcvcwVNb6@ZQvxO2amv#8}Bck^VFoJ>neG>VilzzceCNU@uvy2WL9W-_tLYse?V_M%vp)OtH*M={LWnx`vKPL~0l?)|kx%t1tY%duT`gE_|^i?_GF48=>~^`(A)b6-9ZN2oE)mt-snFu~ka-8WOMnk%0wzK`82?dH6_9gYA$m~WIbblL#$qd-!$5~#f@0MSqjx$$pM+VmKH57}1rGyu;sEIhJ1uQ=lMvAc}xfL4~ydat5L#tz6;w>^cyXSZ-$%sR%tjBp&##P62B55gg|PySL?^E?H3M#zow7^l0W1J+A@Na~4uM1VzB-Z95KPMXhYEv0gD-5SEyK%bEk%ok?9&|Zx0Fwv_#<ciJ2IQBHTz`>M_9G;i;$(6xT)7%qn(^>kqI*qe0k?0VzvMh|L;`YF#8m2HETwH(vqgQKS<pKpl2-a1xtsqV+<Qjng+I5|*^X7#w6BLHc0um)I@V=PbGMOwZHvtP;z*Izk+EATB3i~(>SoBwgUJ8t<BjR$%0+yzvy^#2Rx|*K|C*I;{4mjOpx`p~h$%Ohn#^-;O4}5075cj93KT<{Xa&AjNMQt_xlit=d*;&`FBj;^4y2Yeu3*vIt2VtHCTT)Nnx7{#d;+a)V!I>aa!TQlF%?U<AK_`XLqrB;N2Mjz*h&<5vLfygVeVtRsQKaq2J?qVl2|R+M>IG%4-$wvWDlJ{hRgu%QOd(;6c5`<IY^1qyIP@_3oppqN>DMkC8E;LEGh)A_5G`}d*pvwfsjeRibvfsgIM^%y@J!<f=JqNp;}U;6dU9Jo)+~T>Bx>j3J_GHH^0hX+j4mZ;Xk6!!q3*##BjQHg+N5LkHxU1LOZbD6?d^LL7wcP9MIf`Xl9OfjFALv1%ADQ1osLdd_;`DnSvBjz)@B`#F#eQkwf|8_h|ILbDjrEvvWFw%{G`73<Jv?q;}TCW!j8JAH`n{b&X{u`vO7O92u^A2a$hy_zrhZr#=)g7gnZdh5wI#8{kri{U~$it@3&#I_vZWgWX;!JdSR_gLk5ZgGvB;(!jLlE<mfh~N-*O-0bXG<QyGmDkXSqalQ7vn6hlUwgrKzU5~MsA7!#n^MFnQ$;xB7vP7R!%fZ9=f;XI5m$t|nb1p#wiqEh&<5qFeda3Ul16h&heZang;%?M*6pKGzPHs|@JTgjKvc^G3u<<n~@HI;jNLF5T0JSN(UJ*&B+Z>M_<MDd&(mTy=jq4l$muKA@qEqCF77A+VJr`*ir7j9a}!|`6i>0AfWC?B6AkSk2<IS-(!tL04jk-*%rXTlfR-10TkQUg)vl)0)ESWa4t<&oqHr`lNQkB{!|7Itc)zmu<l72SolGPZ~jzjLGi`qZNk{r~$lMG}7S*|5EU%$mTY1MOb6B`L%qF|6pU@d^~Lnpu8OzXRHYV?ulNo$v8^=cgAD0*Sp2H#E-O{Jp~cGW3I5lZ<9(DkILwFb$lZi98T--Twm<X7N9;>QMU+jHY}`90Ort!W<CsbNyYnJh<g&lYyyyjG6-4RS^k^LQ!bqt8Va-igUZ_a&(q;9op#hhDcQbvVK$>X(L5NT-&dCIVT@^;R}S4h-F|j8|92Qn2m=%X)`o8)f!UW@{HNLc5Y>q(>o_!+olA1bS1U_B4$}#XrSm4&<KzhDMgy$^ns_zzA!8F9hp1rjQS?A5rvsAze|{E&8Kp~a#ld5U9Oz0)ym<I00<e&h?C3Y_@}CPr+XQ!1hB6PQ<kJyP>U!kgzGhc@E7IeQYr{z6Gl8BdQW)dT4V1$;bu$VK?Lv=No0%b13h0rJz_fxc~lAeJQI5_US!b?ge#Tj(D-G_1b#>4LcOX*3%4Qkb5(c+oOT@Gm-TdcZ8kIhnsd%L!Pcwc>MO`MmIUUs60asL|0GX9qZR}5FR9S#>R31$V=v)dgZ?5K0L68tIC5HI67*X?jjM?W#;ya^UdY4mynO4ikgx~4a5|0>#;BbQ8qpJEqj#@7_;3I~4O^8R)4}hW+w{6Bs(ACwYrp^=7=QUl$mEb)q|sq$f%6~-7!%yyM`}93LW3q!P3`K(Y>X{+`on3E*GMB7<rV0bx;HxGhRSg{4ez=s#$jfD!<+3mP>$5I9gy@g0ysE+nK0iWQQ;C+@}>=bt)tu!ov`c-*4_7#sj(pt_^Ni|Q}*~Z6azz?O47^u3%|v7=W435snIaVdimq?z9(y4xxSt3hWfAykeYIi^*v5hEx1L5XhVs=Bh_j>mHen{H0$t)gf=mpidd@r2M6dvH-nMFcr{hNmoT7Un8VltrsT4^hRPYFcSDmLzU^<lC+c8m9^n>(Q-6XDm3fx;Y|A6%`>F``Ak?t!(h0jlNiMz?C05=$RtCF|f`49}`K|amxSEy|`ZR6|BuXHNuW&{2)dRfFnuD7@jeHVHc;4%5<SPWx4jr&jIJ(4vZOS{A3?A==vPT7ZJGnNAo!EiWJ~2z1q>#YxsbW{x!nC<?T<j*hh$$eFCNhyAy$0s=g1j2qYmZU4w`{Zpk>2GAFpA&D4?lmaJvReKuS7@viW#2(Kjr{yYJ1CnP>`CW1uzaB2h63J6_6$$Kl6LuS942I20znxgW5!45U5=GwkduigqH{ddHpOd@JTUYL4RGS2z$%C)uJa+AM{&I2g-W@2Lj0g1ZteGgeO!f@J!!nwF`ioP?BOMzdpD^f_faJ(2~5%+b5d>;ulMrK`S9dpvK?hP)hX$uLowOyyh|cIWn{3*Fn!lh@hqGXe(qnve0#f3|o`}Xv1d8RnSUPa*dC!S=0jc%%aC<cek8g7NC5#ViTG|$~rA>VIC{*WuRbvvEMF=Fdy^80*edIh(wOC=_VCKUY!p9Z@P-oiayTw^yIcyr0n!@b0?bY3Hcal_3~uEc)R}PK(7#pB2)h|R?zd<_xZ9BgBk|ST>{WZaI6|Rjo3-0oX&U9nW%IoUMZ!r%7IAy=Ongrq@-Riz?%PV#KlFts7(=r(a5N$nrtE!v6GBV8E392Ymqo1<6AG%s#R{OCEdy<E!r{G9_vIa{eMAAZn9{lG<H(O&r#`Gi=84H^bj0-pxwRI%q?G|T{9fRWh+xF(Q2VRj_wrbuPqnp@ls5LKh2bf@0glRqT0BY1Ld`x9vgn9rn-*z5lTIdk-0p|_qA5E(TW)wcolj;dONkTchlkkoby{>zZX(dP-`N<Qw;D*gK5xDHZEyP_%?1WfdNo*E<DUhv}P3)&xQ@c!R!k!UNEBf(LK9iy?;uC#^8A?YX3j1&{s_{{!-3+Rl`!e*GALm4f3;Ht0lU6Fq2AQ;$*+vBFg@)x>@Ga15*sdwJr_Rh-ffMk^V0IE*9OwKyB3y3Cv#QiSP;mGJ&bV%Toc>mn*+}?mz`OGl+c`8tI?kW(hdC(wm5KTR&Cr5-Nisvtr@7c@Z+8ic~y1M4$E^*m3X*3I3VW<};As+@0q}#ree07yRjw?qa-ve*_OFC7bc7`Tr@+ngW>sLy$soVYqKT_TL&zqP1^z=R=u?j^UtxCwVd#z#Ts3@7skxoqt0x(Vg!=y__j^c8yG&8Df$y){mF8t@u0MI^qK%j1#U`L4j?dsP(-om1q9y^}&;<SYE09sTdEBk}ts({NF?aLwwFLDIXQbK<??M;x$c<KCqcTABk&6o3RkWd_v;jE^?wZ6IKC28h}aBmj~N|=qvO{KE3mYg6h#b_46@Sa+BZjLnZ$9(`wc4|C%Jl%6NtYn>VYKOCaTokLe3p#KVI_FJ^rPiiYZUuH;@caJ)e$#FDXs1!)ftFG4@v%W58zd7e7Fg=5(q>eD=p=~wObmOWiIgc^*Z1lLSKbnqSI0{ODYah?UlJa63BbyJVZ1sw0aay<=Aa58`7Z(Y}TfKp({FJw{*;5QtGWeuS2FnhO7p8r8RqmTE&<CzA8?O3ZvoKx6-6ISUQ7(AkbWqOc?svmlbe1MXS>*xWPOe7VzM*SJ(%(o(OwoV8A=tL67g;0;$a7XVjHwWvhvr2$+#37<~`<kqMK(I%0{m$?rjCq}e1j2v5tF*H3k>Jt<Ic!hp=igKy?WWTr0bJPix=L6b9OtS@<A>w~jPna7(uCF_JHCpRI=@aY+p~tLWH46<zH8Yu5Z}7;kZQ)1Qd>9rRWX@cAHi1{#D)7R{*`b{PCm|%u>Sr1QQAOJpZ^hVAj9Da0uXXW8H4StP!Q+cWaWj5ltq}yGd&Qm@VxUPO%y-hIW>jLB}(#p8&aKFg|po<L=4^NdwclN9O!<6)2zRPlO}m*T3S)8YCs8mx%DN!2HB1VqMS!8)a_EU%!!`Q*;lY{=h#7{tKYpkyCg?+-xrjwjv(r*Y?X9sBfHHF%9GRTlR5IrCcf@Br=oy4UV&})ZC%)auf>oP)H5ZSaDNLJ;i)2CkNSxDi5Itl15*u*x$4Jd1g^+cNE)3wI?hYEjBUbft!q;!kkUX^%y6kL^^Z&E(!*dlZr{^74|T}K#XGO2$~R7-2m%Aoj`=F$OC!BAtS%%37{31~qZUF}qCw#m0n=May-KOr+v%l_aM(PoXa)s~0wRAzgp=TeY5+q3-cE~3_EPbZaPKo^nm!hz?@?uP!pWqf0fE4UQTX829m^RoP+LQ<I=0i5f9T4=h@Z<iTXgRU$-ni-+U<u%cBm1P>wruZyyh587lYV=-5J-)R-Prf%_FE^(^P`Jb!q@6%n>1_JI$RVSS3WvT^qwB#-WP3u!pSBa23i`S<CMB({C3$-lamnlag3)APMPOuzfh7&lI`${R6MVVJX8S4P7_@ijYk)AVAAU=h^;8Dt!mNT+Dhr4KY~5JJjupWzc_Dev(2ZaT;P{ao{3OgP&L1z$);xFf%Bc)7DLq)A||K!W~o_pz%00JEVO@xsa!TmH!)&{1HLk_pAzx>(){slu}g&dAUiYPVYW7u@#O10Bn|d^Dh0#!3@C3cV*rX`&1Ju)SFU@*K&2=8RF_Wh5k|ne%N^C)7sU-`3$**S@a5|Q*E8Mvmsp*@$;M5=(30@0kjA6sa2ReQ<WY{X+n@t4=<O)C^2LIWT+vMK%U4`N>IK=*U+Gca_&K|?I<xP7U5jWl+=3`x1u(12r$Ua;9i|qccxoJ?b(;Y3EmJaP%)ab?y~*Z*eKqX5a(DsvS)L@{vbiXD+gsp?!UCisbVwW@z+s+ODa5-6!y8(o~V$X8_R@-<bMH!!^#V)WX*(L^Lej`7*-iiWZiL8rJ+IS%LY88yy-BBy`o=bDmE%A(D<a3B~kP`e+)fTjn@w4`)iTO=dq>myJFUNINYXnq1N@GQu*G(MK6sRkpi2`@KI>UysUl~Gp414&`)y38H6_Xg=k(kAH@t&Wnw@iMvPGty<9QELT=+rWZ4NQ1x+pAF5GU`>Z@Dv_VORF{B;95S67xqDrf}2)~?11a_tnSeDTNVCCvD{13qK{P0n<<R4oalB-eBRGT>B-&VrrIiu9K!(q@){z5%{M&qaE0S5J;+0a1f)gVez*Ama<y8o4@|iVOdpv)KB<HO1Y4M8#c90glNrjlA6-fCxb7K;R#GfSPbOiP61EmbQ92zCy~#C-GTi>y&lt8?%AhmF+?VNi{xYMgp^`Cx_yG%ch5O`xl6+ZmEoP>xuGiyMb-(iMXVRGK@nn#s<5hUSF*WOc^-Z+y(}H!WU}t*%E@mLFhMwFdHH+l8RpPj`Q5xL^FZQCa}u}LP|`Ch)*G2w8#_Pe5$9u!WQIHNx5;F4j=_VGQGDAEhE8&h|jp7y%`r*(k)-A*_o5unC{N#aW;KLqIJj%><|N-;<z766Lq&+P5L?7y<sztE~9&zx#wQ$Wo5tYlHX_Y{T%keFssc)7v2h&ZC30M4b`T&cvc2&yWvtf(ma)Zn2(4?SD^-M@4<w0F*sr&LJ$+gJ{I=IRsL|{FfwUU28rGpElLf6;UCwI1^!p>)ArYOqvuXoplA(q+g~7kfsBh__a(P&wm^*yqfa{ft9AdTH6BfR6@wO=_7qsmHjWG_mi}I6Y=@`e@vSE0=|conbXHdNqmv&q^}BhO_%Mk-HZcMCDN*^zC5shxYdcuSewgBavxeA4MrVYcn2+-bk;MjyyXb-C^kRdHqmRXCYO);EV<d;8j$GLQU^^<YC^ie-eCu)wzy!*DhFZTx<C)b$QStY>6g&=uHa?pVG0-(QjQaCuxh-iC=^9bX2OE!0144nH<d6b_FrRgN&bWi6;Z^GPqOK?V=&^uT@{KZuU4$I(H~^%H@9=UzYH%_DAStTM9LVNz<Jn1Ay~Hl2i|$#gO?Ojv+x;`IQVyrURJdFKTwRVh?p*!__;K5G3gRyJ3RF0dK6F^173X(-__Hw)Od8X}2sdal@8}^|Qckvd>wWBkFY>a%LM@b=1+Q)y7VX@50O{g{d<?zxtR-N?+9(TJxn#!Hlk%Hkr+om-?~PD^0egL-$u?i(sXK`gs5qX+eq-v2%<>18W}fQ(taEkm7nk^;B~=JEP><4dV+?$FuO5FAN}u-GQADU<D?0aqdHF2==#F`%N3vze+41zI8Bsr3b`Y0&5dGLBon-?<y`TB>>k_O>M~fv~hfVwoM_p|JlUB~Ls3Wj{Y`0$`@W&M(dPBtS^{<;_G0g<}n3t2T*#AC;5)1)=V*Cg!8(Fgghto{JSTpq=5bS3TbhTt4SN_(FFwfs)nXq-sB@vw&Vi`^cbgH*Z$p5Bdv}EE6z-g1y?HEN!>G}JuW}POZ_S_M*zY60j2MG|0C?bZp6r1^DrpXibU+X*drCw{7S=h`;w9fcn$}!1s2?mLNIu-+=_H_%D%z@eK+(A|?c3mIh;IW|Gg$;`a-A&gMLmM=A)K?Xk0tT|fTZenu<}lR{qR`+6pmba^#<ig1)gLs}H#g9v0rY8DE$ZB%0(y|w-|7nk9WM_iY{zoCHb6y0Vv$lk*VLWTq8FX=^FO5t5^<97{4Ee+WC<Fh#a2js-jVPfPe;ohpsT%9h`=g+5^7bZ^WD?=bYOg9GWIszJIqLTx&iZ3y|>IsESS#&+@Guob8t-{P{gf9a}^h=!O8yYdUrxh*6>ASx1^{X{37usqF+lk93#?6uDB#N=t6&4R0w*c`HSMOh_>x68M;|a_p@a{C!gIJz#TWl1JArhQiJL;t`;9y(#Iw*Fc}W&O)+?Of$@zc&Ejbp%)780izZZ7+*w2c&hWJ($mfCyX<f^VQi~!E*PULyk7m?0E!SCqa$4Fe;Gz&aEQ@169NFtMhB5<vn7{OBSJ9HE9Gv^mdtTsNpqLm-xKDUUz-<`lTFdOHZnK=JGsRocL0$9WoQ;CuV|kY?Ws5!FU*5gqQ5be_k}uw^dZ=U89ul#1C{$<TH#Yloy$!ltA6NR0-xuySqXKNYAA%$q5sWqY=<Mj!ym)rOA)+ma{i#6#crJ~XN1H=L%CHQ%l5u_S?6PaKDao>bjFRf25K8Z{dB=dS1nhOCSvZe${K49^#5%-M{@QCIlyr?C4$vnN&*Ek_F|$eijmJJOxp#BF6|H107Xntd4(8qt!l06!teDx+YQx(mxAg-^o!Kj`vQfutya1hXAZewdU7~?IFx(<-Iz9ub<i}{?5qnWF<(3!?Ys`&aXc%X>edMwkPc~w9BU8x^kHX*}oQi>;!5uQo#VqdEfiJRzm&klZNcsZu;NV!sXoPpg3Gd7!5t*P@8ccTqMWb+KdjK@ajHH$>bO!U{tR`@)F7&+w^P66I2Jl$M_g#2|`vzOIz}|xy-`Z|Kgk3Vf4(}F5@|+uh1^g=pQwZOYurb~PH4$qI2>uo`ihqlB5a#pR;-Lsu5Z<t*=!j1dJT0eu_kUhg{&eY?HJUCi>#ClSTAL9|GmG)WE9d&3+q@+|Us4{tM#yL8^<*B6LT*KZ?3*#~*`_@)_hqk9Mmm(X3!3Gw4=mIXAfath0+BlY#5(Daf&zc%x;D_He@O%zL#j7}qZoiJf8191?InB<z$#ovl4DQymzG%G@u^|=b<rh|LfESTxqX9qe6c6SYXgl}Z5&|5@Krj!$50ZXlBkp6gC>a>8UK*0JejsGYA7LbS<jByP{>M3#lrHiZZBR;Y!*cFO!Xq_`*<tVA1lkQ<T@*t0Dk7SfF^LAo&Tm{C<9F*>#$d5B<fq24;mG|WW1J|iXbr~AWO-(S&1_k?Oo_!qO(LzHil`$lYv}8fFp%Ip%eHY9QAc%%dKa!E4BQ5Iz!4pTP%tv?zkn%$sigd_@&cVKdi)Pk0#f-hZT(hym~36M1^`5M)O8uazTI|x<Z$O#l$4KH(wsmywcD?j)5BxGW!m1>q?a-?1_-=Mut?`Y7v8n?~QbqA7*b1RU70n?ufX@I^--UDW@M~?a60oPG*T;04{XGMA64(-1ovXQmSmy+MNglIJ)0JMoZ{r<}ofA%-XjSxGKmRBA3x-P2_%3M7vuysn)C>hD0ilev*WDV1@Hq{jx#@hACg{$!l3rC{J2BDW0J%#ET?t8Z$NCqbKYdVpqgoWA-Z2D!`?Q%jm+p^YAIj{fE&{px(xqe#Dt$s6O$f9qH<z6MC~OVuMs@QCMff<=NkktF{D-3iy*M<!>-=nhj|h_KbV6L~_UY3XPZnZ5M)54hD}1T?uoBg-)<o=qJR5ssvO`gBS^_!?*G6IKiurlg1w8q)w5On6@}ctj~zOVX~~Hb|M@54VDsiCB70KUpJ}D`3&|Eq#km$G$gm7C2O+{<a%A)EIL2;p)|%RPQQvgwRpGz2V##jq9o_b__3%4&D?jkuH$W@wvtcuSE62CAx>_i@vNYVv>4=U)TE$>Mu^9klAY!!R`b83RGZTMHmK}Mg;SQwS{!qK^c>pIm)Nr~-c&*CpF|^S(SU5drRAiQYf*iH*TwY9Rw8M(@S!;<=)>DPv_DyP9fZMkwyccqf#u-_k&t{@<WWGCdF8<dq*Szrr@cvK?z?%MR11-L{JHLXrNKDRRMzf@xyzRb$44k;w2O@wcKkEX&no57^C}a$ro`T|@>A7_J>96gYmqff1zcNI!ZjmCGDr~SP}`6MsL=LBCcUuuLH7dSJ)ZOk2Bcw~R&Q2xoFUxK92&-j0%w{z3IQ4sD*nkFB_JUzxd87yF@#-e`oYV(bg=fbfsr)NKyoFy;EtwWfgt6bm6wu$%7+;Oq$z#?7=n?uvkjH~bvD_e__YM7o?m~@>zuIN)QJJKoZ-c^UC83|a{4hj{1&S^J{W|5Gcv?R)kwrMP(HG79S)P2jx|#1I7%R>51G1{hOG84I<XqU?Pdpuf<c12lMti)QXDy09L7P~7iJcOKfV&MQ%@p&djt`T<2fz~ZJ92mGy)B15E+$zw*s$HUq;3H!t#LOfNqKl%o+%M7rQhtZyslatP!~;7xSFYN;($8Qgdii8&vWt1p#awS&t^iAPRUS@@h&tn#;u5+vJ$>tiSwVeU&ibawrw?b!}?-b~Dn2NXb(gPGW{9YzHhRoHR<pkrYu!zQf6A7BeTk=m*c5dWq#$_+Y)h$!+0D!FacVoK`fq)!5-htv`)z7Rq6$F}3iJO0>^9_4pwfO7HLR)x&{@-FMpMS9c7-$|1A&IC;-3HH943#%Bx4UdQ;xjowM$o$ZC`XY^QTrWn0f)k4g`DwH40)3<=Mp$8l<Aa(4y(T)IOL%Ku-)`sSXn4W!q{@<RX(0UD&)q)BtLRn0_vUd=nS>zN(Or+x;qJvs@Mt_r%lyC-|I46cv;4USq%?mjgrJvQ%)9Di8O6*Vvr``1@r=r|}3x&x=$4dc(Tt>6g5A6x(UK2Mt)G#U{k|gb5CUh`)w{g!D0AQAtCx#G-OY3w)J+sEzB9NJvDMnEg%M+y|c-pq|ngmB0<Y^qTuBv+IK=@rfh+T@bR<*AJ#9?gSxL$zh#90!?+IL@xzU!>3Nu0XiWuZBD(zskqyJRrKo4MG?&pl1->4z_0ub%))Qx!)4Sp$y?yWSLHF{#_JK_2XL)$RoHo-Bi`-qj}_Ve+J9E}brc=NSAkAvRa)&VeoXe|&JGtG7E%mDB1ZUpGn#hSeV$l!O*><fl{}Xqq>l;oM+L{-kA+X$`@UWhw5?`kMc6Qn|4cMR4KO!lx4(3tmYxbn*f$4R$qLGT1HnA<FRtOSUum5)W>aIODTB@b1W!3pVP?*!?Ov(9bA%S5#0Y|JUVB@?6BDF3Jby^rxA)bAL@jXa39OP<cYAbT0U8hwUl<P9+)45hju(;8&k`vJ+#;IcaoRLebm=*7OeYN+UB-<s>Dg3l)4v0n>t<9|d(?g1-e?EHQCOK?;qI+A%;+6gwM*V^M~gh*-hcN+5y@FO5-RicP3<ozTUa3#ur`(OFi@-1;cuu*A0IC62kUMTBt-aRkW2o@j>$|8*&(#P{xvV3*^xbqFAbOlypcBl_B%{TPWy#o<-mTvy-kh*m)qZE_G=L68vIYlw6&$igqUYjS8e&tB(zJ(;LC+}E(Ph%d%2`a2?5L0R{Yu3S@?NTbFoyR-4kbm680JVmLEmmHg~PZRHCWYn_BP>cWVPCQ6q4uQ+sLmEX`QiGK0&GnpBHU@v-0pUT*H>A7n)dRNw@Q>HvY2BBP?}+IQFH?8}u1c-~SCZ}?aO*Q!`iyoNKXDwId%SCCvfAK1oSgEMuLp=@3+US>r6-;8D{E6xxQqqdq#Kr8BqFc^K;Q*%vH!2YW0n0OS2`(%O}umbZ_8#`glPw_;=^LaKqXI5%BC0yM;eFQjJXTun$~yn@L`xIQ(m?*khm>Ui#H{!bldxm$ddNFcJ*1k?bcRd%|{O5!6g}wDb1#}GcAM;(SN_~8=)Y(guN}|$D7YB1~{i@3G2v!RxF7a*0ZBU5dn-w+=`xwEF;(_z47G}vF*`}EQ2`6STB$9!;k*iB<Ob5i`}+<nH%`Qf%~U{tYoiL6t_b>(23ZlHD>4zL}-qV(%|H8Pq(6eokZT|$W(#AXdsW}c-Hej^7dxj2N3j!Xp_oIo5+2&2651(@uOB}7WL}-;Ql=t*>}k$*`hc(6W3CHPyc5xsS919v_A|>f^N<wLt)!LQkFo2V105YP^`XH_5v^mBn~D&Q&v0R;64K{nSmc?f4aq#@Ie}X*@t}~dAC5JFTI~(6Bt_sO^;T4H=6c{dimWs4Do1JZYlA4{AlWRGnn$%iUpUL(P;zNDf`@a&VT)YdMuC<Gv@~jBB$Xt=!NjT3ogrT++l^5cK#Ywz8*1uky<fjtUQeG9t^Jc`M2~uCod5=iY@oK@XS=XmKQ#^syMkanT5}&4!38tGR=E`kWl(98b3XFMqTx8Hy<lJTxofJBMP;6o<KfK^R~Ah1mKCqU1G|(t5C(fXw!s;`GoKT{!f%IIb8Luhy^!qW7|#RDl-EfUx|K?A0qB^_*3s2Nu8W1>Ir1kE3~6$U3^N*;^3E(8HDva33lGHpeDYB4qo#yYPu||B5bmen}X!l-0E7HfdW2_>du!f&B07;NE69b<b3+z7E6it8V|+E-2NOY+B~ta#ZXAgk}tg$XOjeO_)_tkW^FqKnUbWOPwUFb5tEyJ!ACr!kFTUa9-NQ|O$tabhH!9GN8B80OFcrpf1a$ls`4xFDnKJd6*emO0b*GAYSN>eL=>OK={tJ>ff0%ih-AByAL<xm2wl?lgv!p-O$w&hoZ+a2`~+Nz+TI@mmUFL+EpX2U5E)KLk$6?%-8OrLfIgF;F`ST`p-3bHliv(1-ta}FS+$8456^euwwZfRkgm@DOr*RBDq--&50fjwv4J8R40n%v%A71G9#2N$ld%mMuG4l>ZB)S<;u~$z%V2#YwgICO3K>CfuGQdiTLlZUQrs3KW_gH%Z}GNkRsa502Xi@_ze=Qc{Ukq)WS=`qEq)3SGUTbhsVi#+YItQRqik0vPdhvbLo`#1nhTL-*}O?pkjDhqCr)?>f3mc_@F`Md^-B8G^pS8#DS+y-t)jR&vOb)!3)=bvRdWSZ2x}BXYxmLG*2x2Y_`&U>1ICq8tn2)2pKs?;i+i_4WFHArD=IFz$mx&jzI@9NNVH9TEAU4`X`smM|9{ZY{g<6|)$m&2LO1Zadi~9QiPR5E*im5oFU=v@ejD-=QXO9^GH%}lbw**}y%L@sHLAl_(CEbsuZXcd(iwSeB|_r^Sj@>EV$X}}jp2=b&RCqh4II=QQymv-dKqR=i7RYbf*+*VtZ$acmMa(o9N|)9;#kmRE;C%IC88JFUI*@~QvxKm9n1$FKBD!wVdS{cWKxIJx=1g}0R^848XT(*Rs)5Wd7-xPnt6bX71+p8c%vJs_@jbVqNY&H#K!Ba&fb(X-1HF|T$*Ukdhp1@feR?RX+OmHSf0>1UR++t?uw7}XlUW8<O9ixZsyGmM;-bl)uS0TP6Zk<3~4EKjYHyGULAjI^&WIj@7a@}1nYSP<&4ej)+vm!hCnnj4_aBgbcUE{fD@XfCqoifm??8YRtPv?!K&G%bspb^cacEgV1ZgkTmU5{VKQDLv>57N;1YQlJxE<4JICsAm2|pRub`U@GOr;KvN2vp;W5ro%)v`mUu%@u2u}_Zpk4qxq7>P;jzw4X4PIdELxir6>JuxN9SK(0uBuNxoQjzweZoH=Hql3QQG`$fXN#8x<1S<V(t;~NzJ~GL<)(n<fElaHfVj8$<FX=<g;UAko(3cFmUIDLyVfk6NS%~gUl(A#K5doF;K*jm0NE3%3ycX4GYNw8hPE^VsQTU*3=x3i-wV=r9lCiqc3YXl(;A@1Nmb-W*60UJDIbiUv-JE*#&!!B^A&J%!k+p&*2KuzkC{gWQ`D&j&>mFLq4+I;J(dhC>Wm8=Zz>o$iZRKl{RKP)=w}H$kjGDk@Tg5Hp;T+m+}B(ixh!oFfxyjB<rxITVB}?5ZtuGo_#5WSDFvEyeh*{nAu;MTx>|(3FJ-v_<PLyJ-^r>cxD?;GGVk;OwC`g7ma;HoD1rEwP>l#99ZCS50=pAcXQ8$Pfv_e*Vs`#vXLlF)O1#uNx^d{t$`UGIziGn8e6jeJhXU=YU1wDcJ~PEy<jF5)2GDP?M{dZGM8BQ6y!mA9Vpg2uu%<HU7vkSF@VtuNu7C&^jnbeA>)OCqRKV+eTxuy(7o5rr+M7g{=-qye%||$N1VbDFlJ;xP+6Z!#l^1J?XcpY>uHvCNjA73#e1P!3YJogR<{kD6JvT~$^$Jb{IO~1xy#z4nKQu4$d6TooaM=7%Pe>PH(<V9)wC_F`#an%D(Yx8cSIa3^m>}YrVnB^R(|2+o!5+YWSQf4cxn6<(A^2vn0+(?G3Bh0zPK(O)sy!{gpv)1^-+lcS)7+#d${r4K=IZa9fD}IJ$?FI@w2BSfSG-hk{l0=vbY~Hf^i4gJ{ayfVo}xF8zU-r(F-a_aCKg?R@;46-L%`sBt=Fq#0qO?^O_x8RKfX4OpwKW+y<B}v!FQZS<m~4EWq(+@PrpN6R-#ikMD~w?Mw)H|w`HTI!l!xQQd*wyi`1B0f=GOtUHEs+Tkk!L(3-i^G)Ue}tyyRQ48aH7%_)9(hMx`1>0d7`qHTEGBF)^=DBuS*l1Q`FVOCb<w6L}WV$%gK7F3;&66E$RmL91~?gR#&mMO<w26+{JNKrsh06Hm5n3u>vP=sBrRp7HeHkDz<6x(m5@J%>NWzxeFNY%9r`Ib}*KK*TKb5Eb0Ms*ZY^;y;QhrVKs=P#{+n<;RGWu4>+>;!u30iL@|Cdoat$TOGwpk_>-mvKS5F4A=VltQ|k65GdhOVDc+=3C(BIVrWH0Z|V?9xv7@-SaiVuq+rghfm_cCX`QYz?mM6fbVV3Qt;%fSApN|Pv&S~d+{Og_)`_zfqv6R3@BmYC@fJjo|75)LOckWGqcwYQ17}izVyC$h+~Qxd_tG|o^m<-fI%yNYJ00ZexzuKYF^Q{dt7zTfzGy<ZEbShITj5LCWUbUk5N-30jHSve4OujH{7y+nmf|QMnxUkm$=ubqW}Y7RdBJDCONd94^~asM1C9^?Sq)<G5MmXE&NzcD(Uqo`ZQ2vSXIwTxK$gk<P808_a9kW_=sAY{%1&B0?1jy_fb8?CgIW|<<$->$c|&b0+@gx#0I@YNC1&O7a*EEQ&gmP%ZH*znO&Jf9qdyV+XZA8J&-Q<(6{H1(En$A$^E}9a}cEid?@Nz3hEkPEd*{Y`rtYcZqEZjib#rr8I!VRCM-#O<M7K)EQUhkT4e$GurOHs6ErP+vfA#tM1v_W2Z~J--D$<<lu-*0K}O4FTo4!>bPtZYL+|nRx<m*ZGCk7t>ORQi9y*Xs6UKxgU!khNNmlO;(MewkJ8+;qB9Bq$+jU<cDQ>_bfl&k?ebrufZ7@Zn!gsY@A9D+>zhw*j4S_t;_3t;wwAwyG4R7IS3s}8(>TLEc(Ye&0qMYxbW0as>((5X^x+D%``lU4jfAxWH%MXLig$b^)?-`+1kP^>t>dd1QV@JG3RX>@aBNj&wKFvY#!okT(&w<4Ar?A5n;3`kZRYK!dr%(AyAR>0s%s~=ttq~gGH2z>$m-2%hmyCwB{srHY-uh~UH<?&?^8u5JZzwZtZZp&p)@G}a^IodLE`|b4dANFkDH%2NPS|S|wrs)SO)%vWp^9wvl|40x5k61r)rl~%G<k;h%0XB{@|sk2L}cUOSBeyn1XSL%vQ*OZC*%@{<rUAD&l{d=^ufrc_c(kFrX*}p@j~QTTFW_*c?{P~4Q(#pj*sAxK4#1n<_weI{l|!Mor$JCBJHw`Aj(2^$yAtwRpu9(myt5UPQAvU%h)KocvdS13<W}t{;U5Maq2LMon@t5pn{D{ocPTS5;zsPDfg}M-1G&~6b|I^#-?m*?7u#n>izu*@ky$STsaa;2%PuDQeMkn?76;WkMy%*RfI~-`4g5=eEN>6d_akGqkxhk38#L{A;CCQBA?HKV<Y@hHw*PtjXbnp81t#YEia|d0~hx^yPaTki5)2pA_A$sLZP*}hDnXEGv2$yNg`a5<G@<Bh5zq}T(ksQGcD_*P9I1;#<ojz=4dB8t}y5u^854L2#JuJPExN)8hAgx)BwL-Ie?Y9nYHeW?uzqEb^#FcV^LCuU_HINrJ)LO|5OZA2LIXyMlK0p8fZXHDdrXJgcepNj4cLKpc-Niu7&QM@-bjfm9QUcu*5zrm72qsT1l4=Vd|c$?(9;MFB>t+<U;8{I%6HA{OH`YrV`E6E#3WDxR#Z6hyqSuMXKE|DBJ4>!&i;J<_j9jjE;|sHF~AHCF*36_qXlQK3zHKAoV#uI~3$Cf}{fYrcgqt&ZdwGQC1MH@ka?=YD~P!AR)xp=sq=^VnFB95m%SCx9TIMZM^8m(4uW@DvO-xn!tq6H0wS@Tts#;_zVNmgsU2=l}kL+dtGH5>vm^X4UsHCzUSzl>0c#yL&;NU^_u$=iBZC%*|_M~9@NlvLhusDeS^K5%^Z2};7lC#Dj2zBYbV-96zItt1<{~ZNSRWnPTMvVCtquO#j*rSS<oC<{)-1xe>tO<3#lkR%VqCnTnPA^{Gq@<>7v&$-9dYWQTHQDugSroW8@nP*e<uoDM|TD=~e6UZ)bSH8Q97mCg;Nw8!{Oet=6rP{8$nxIg8Zyiu$jkLizF?ANTsTN8W*t?0g5~T4iWr<oG!)$ZFPrf}3D^5-9fP`KtARte7{z0PVhXx$3a%QQvM_p_toW%smqya&l63vN#7g=C?vFie48<I{FOwr|c^)gLmNe6k~Tl?{I2?fxs-b?u+{ZNQzaqgEOp;?cCT@06(~|DA;J>Vg_F$>omoiADz~JLmzPqUav<mXB~y}^LYAoERXtPN}Xldktm44{|)ydV{l&`Z);?jQ?`T(+zSy`HdYNhu=?20Fc$|s4Y`e{<crDsY-uA88*Q!uvs{w+(YlDH6!}M{<H9y~I+NJe_d#mj5IWu<QBQb}#&`b>A-&YwHyvGR@+l3xfE{A?cxgcpuP3aY`ZmoFi`KD+1aM<AdLXyzcBMgl2k(n44LJ2Msw#TcU+p+rIcLe)JPJ0oI4V?4T#LdOb|da01V1lrj4Z5>RCX;097p7{b!k&`q)LizY#gx!j;{SBj;5|F`ZkK@3jwu@d;YxK3ZO$_#wP|x;c)k~JiDomjZjd`HF~csYE<}RZ54oS3tcv-qY;KA(5c6o2JtT1-lLboAn8M5Z)@AI2Z6{BMx>3u$flFulaG;ZDrgv(%>aV0hj4GXa|qwIsTsjU+N^RF!?Aa#sj1QJn<?}WvWw})PI8+Sqw&-r*<{nI8pK^yy0DdPPak~81aTDw2BRpqOXa~z?mJire#)sRB3T!l*99xc8TtaP?#ioEH#NGX&<W;7c7{I}wP-5<EkbkKrvjK4?#Q~H?!UsN3+OxLul1J!oWzq)HpRyyX8?9?nqVFZ`h0-S|LQ0EueS#%wsG{s5lv1d0KLdCm1TfXLTwelOGz1D%V$CKgJu<_`Z~+iAd*M?s|X5;k1cWI>|&ssG8K-<A7`}o{-{o4e|%a;+65k8(yO6xf;+;yoMrBb-Mmh^vuS+qjy6GqtCtnggcYsjf+F#*D?ROMT%1K4`oHmZ_3QA)DCeDVM%|C`lSA@_x0;T?H1`plEP4ZL7EO;w2dlLsBjpi#Tuu2BX4IGPf}1=pF9F1?3Uhf?^#-CgzE0>^``lg<=|*MEf6~%3PvOq47X?OYadrozrMw;$g2`7KaYP0^^qwiQT?Fas3akcJyg7rJ=1*tXXlkC)nN={rNo<(Fp5oi2afN8)3ZfF4*J{54J&^(~M23e*lU9>v1xw}1-ZwY45eatCodJ%2O8_G}65$tx)#Jsi$#*w$AV(JMYyNor$<j<&GrFETc|8z;E(N`nlU7}#Uq=kDh^zdt6*e;t8hUGK4J-^Y!Yvj75$i8<<5Mor-Rf-u?c|~673Dq_NtpIJ8%Bhk_(hGs^80L6n76x&Xh;^<RU*{rotthz?R#=ivX{x=I1Wd;R;mpjNwdNMJ4J%gu4To!@oP60v{3As6`oXKOub4=o(zPN{(5UW6<4#aw#4b-m_~_CIfThkxw#}}VsZfp^2y4)z6h(N+sHU}?YR9B_eQ|}74s^vNYl=%X0FU|ra_bS{?mZooM)RPQWCwk);^t3tVpuP@c^pP&`?t)sBfNYHBI_imz9L=1A#5I@kf*z$;852r1hS)oRXHVlV+KnbTDWwgtdrRW)w!%p2yz7&s3&<vl*xa#PK9sbe4V!8p>`cf*!#hbbT+Ba6mO*w8{A0Kq`pF8v7&&YPZ%Cdt;JU)5-KqlS2MUx~A7Xl6?(6+1QR(zBh{w@D;FlWd?Hg+1fGoqg73t7;1bB+wz3V+n71e`9#MyXzW5_B3M6-CuG5)HOQ#05~7SQK=Bbfk0w55l;XD!NV&fypGmHhTUR$uU^mk?x+>Z$sVh`hEa)5u5)?Ht_>uq{E$Fag7DR|<X$E|j07{2+4;g@|ppXL?dy%nccrQt)_O6JCL=k~P26h$q0PX<r0Ku!r>1K3k!qB|1c#UV!15%G6td=OkBkBg4uwgXTOc%(Q(_yL(5qyigAOHc)ei&Ci`y1;HoX{AnUQo0T3nP(?q@jHWSP_TMNM}xM8(0jR2@fU}ARrVG!B)Y8h&_mm#}`>qDF&(@D0)6&Cir1DWYGqhcxB@-hEULe)oOL`9qKi@MW*^pA$H+oX~LtCRD6(uK!5?p{5}irWNHSlFZvH<Qj194OhWjmUV|k@R1yyLa+3f72ox7V0}pm%fXR+W@g2geq%uo0LtnT!hKFrk<dIH9As#q_26Zho*!v@t2}c<Iw=_auyqRz@`<Ws{5ku|(r?nV!IXW{nY)vSH<U8myfjsc8BlIlIvs1m0)Dh!YL^wh>OeT(jP@$hNw*bH?a7O;clOUR2zr~l7^B|q8$s!(dj#|4IYvP2{&tgYR-60zqQTcdqK&5c|MUVLSqp@_9hPs#+IDj8{o$OU*Q86UeUgU;A5!1797qVrgj8$vz?Zp^4C?rO)i3^wnk;6iXL+6JslIqKriivs1rS)s4X;NBxYIqJLxCJ%r3+zDfu!4?=RrBCXjQ+M@ySwhhf9o?6hv^ef2nI1Yc)|XT500=Wt1OpZ!Z13N8608F@=Zqqr2)|kf-wn7^mUj^rOXqkI)v33<<i9?G^ea076vZD9Sbw_el7~rXatg4o!CQkcf{pL{1w}`ghY(REf^x4<+)3kzgLt5!9105Ecg|XX-5x{HGb%z$Y$7wHB@AsCq{m)85o|RbLc9Wx-BlWg2i(`EDR1%MzJN*7;ZWE3c>Cw6NaF*`pmr9rIzrBAnCkuhmjk|w4T6e9DZQpCa4oCpV)$x2xEL9f`P%T3FUX5MObLQ+~UvFgYq!>FWU#yR2-QgEuxC-4V)uBz7yyWDO4~|7&R7YVHlkSA5zEj^BqrGanPnEY>qiStN{lG`riJIeIc=3Zi+JhyE)R&Jbiy_a3LsC;4&f{MlKD1XYp#rx?=~`Yr!_qmu=$dKjV8ohkQ&#0C4q@*ad)3cruZ=L525LYEXMK?(hlHh1{s;ln*H7Fk}Y1`WU@1RBar3pOvJGF&HPx3!jKcQiu|W5}{j*Cv9i?hgC<Om@=Q@MYc**oY_clM@c}+XSd^oRnvbd$j35H5wW+TV9%3=^cYG&U6i7`Ph+M#V`9hu1zDnyg;XXgs;m*QA~5Wp<;<Q0ltpm%h@ebdaI_0wrHWbG&qc=1Q*T_yLkzF&kO+q-tiwj5!L0+6)CnL^6etH{(^OM55t%*z3PZyt!+YeT#KfwEcPgiGkMbhXFp5R#ow*T8bLcp&`z+2BzcPBAwjpXa!Z&>A@IQ0+U~0H-n=e%iaNXzgt{SY9lTiGkQL^44x&0l3^`s&#RW?8_cA+0-C!24?w3W+skcRsHsE9(E1^tJ@e@YzaptDD&uo6S{{vr;J2TG60pKm#{63GW5qd9`a1W#m8o)$eJoT}Mqnle~Cz&cAKxPWOdsiEy(A8Yp@GDo9;<(esc)zJm{gbeIPTK+-%567Evl!q~lGjy9TZ91Vhb%!V4&`@V8VQLoE)cGAf+x-jy7?ajiz<4N}1lJ%T1eMs^m{70!lQ=gO;-0MrjGCgpH=&5)SXo|U76;DH)Vj!zd7Cq($iyN<W6}}?_GZ=%Uj!}?;jy*&j!RgH*3l`A0*YgmP*Yzbf(rO-$`tk3L#VhT;s191E-~o1mTG=U-C@_-6*c3cYu}5gJ9Y+=3i_EsYwzE+JD;J)Wivw8F^S|F_?{hTOMmL1LPD5L{clG+ljKp6?)sa!BTG}Bh#MiF(H^*>8z32{NsdPv;m|7Q6NR&@_4iaZJlpi{c#X&-p~FNB+G7Tbe1y^fO-WR62I<c~C8~slUM(p14=<AQDi=4Oj3l0;@wQ*0n&Y7yS4zDP!)bMLk1vI=5vNhTi9u}nL(zZUhF{veC`sf5DO?I!qALI>T@4v2MG?m8$cws-dszu8sq!eIiz*f-OGF6jg4c!8aS%U`bI4L|?Ea#k)22P>W4g+6UD0{#@urCF@<a^op*w_BgcKsIaF`HNBuI}!NC)ZwZgeoLl{&;3C6gKqHOsEvFQMEavzAnQIbodwjfb=7a&KJ;(!fs!I2ioSz*eHCU2{W!bx}un91)e%6hYaTqGA6wcjP2`#|mit(sp5eHz`xl1FRWTF!+HLXuN#vkVC0Y2Ckd6Gv{hkmIk6R33%U{w_q;$H7ljh+|=U40`x^I9Slpf)o5hnmy0rNvn4opW@TulU7EkS<@*g$#TMX2N0=@^CrEZsG-{Z1RXFT48U)^VuKRkD^^8--D%Rx;xR=0Q*spkVtI+;csT;sxtXw7$nDtWas^MeaEzv2BAOgE}QxsS)*;IuCmnG&WCKI1!>r;ui1Wjpb{n7gBF;(~w5sA|jpl*UlBHLeaQF~tWp!td!Tz~Y7fO>22NsNj&Wa7O+9AIRv)%>U>j}LTS3CN$o+jl6He?`o&-;#C$%SZ@T1iHWZxb{H?pS?=@G+1sqJABiemX>fYbHeb@>)Ed>UBd6K_5=nC%#y)THth^-pA4e`?Cuvu?LJtvRsBdHGF0tvq0nh|0IAR9#NmH)ec3k-0J(&*Ohm_qQA<7@88yy}y1T09Qv<%H1r4eDCZG9c^}#)dla7n1H-bF`qSDfE8D+9tYV%y_aV^1yYO>jWb1L$0yF@Id7I>-HR!IG`V2yJ5%ioMU{IGFi;eH;L=F<)q#QY%vc$-2ifeUu)Y%}z5)(%Rqao{AvV&TUj{)=V;A7LQV$&}lyk;8O|%(y7l?2-u!H9OXwqHqz4koGAFBc+lYL>kWA$wyS84>k7CTSC>SPiPMjRNzd#1d36<_hw$FUi+^>{EeayW%wwgS*yG$Hyksrr5@-rJdtiyXvgb3^P!gRMPv3cf(2U0vHmmrt|7ITdmChM#~(PD8aMMm2ZB88Aqe#AQ|bEn7@S`(gXkfrzXm`1;Qss7?eL5w-lH|(0~pO`|4CcaO^EV&^aHfrWiC;#^Ks^G3jh113e8x7mvxYpJvI>@>dh>!_&*ce0D*wH0aGqSA&^%#Z|DHkcDITJHJ2GoWdS+NZ@AG0*T)FykVy3I4FDYc4FI#0SSpv8y+D8@gL*K|0Dwc#Nfdrds(t+dFXfFrKN&Ni(T4)yApgu-FN-dh#2=<~l916tCGpc&G%ZAK=3$=4J+qP#vL$uAGD{${?qEuS)qG9PaBC&EX^H_S2!AG{G~D=Mryh+udnW}QFCzZjUw%Ng+{ii7?8?rOJ$pwQ4uCa4hultF{q!I|hBXcDk%K7zX>j+kIh__tBxA~RCKUMHy#`&(XQgpp6V81lLmzYCi#*?f``$Dq4aowSk&`Q$&b<4qv;fbhP1ne6_;;g34Uyu?KZtvaBz+{<7XES*8iBQKNG3higMih7YLEv$>4!zE$Y^kbvOZ`mF%)LLT6y4)EgEyx9R}jr!_769j87sv#$nLN9_6uTD8qKz(w}22P`w<OH-*CEb{(EpE%9G{j`05fL6~A>2%180^Ef#OMwD^SLP|{mrC^NMhgO5Sl{u?ByAsZNr`uIHJ@6{gIRPNL_i49Qpf2U8L;?!w(IGl+K`cVJ1#^SEIKvX;Wv8v}kTtg2XFSFg_3C7ct_f~_Al~);@$ur-sMl=F`$@A44g15TJZC$nYykFd1{A0RFbZB1tRhkwQ0hF?tt~I8&$9uPk4^3wS7B`TunH0jyJr?;O>rQ$MvrFkKpFqAIhF_ATs+A}o3fRB2yYa}e=-{8^*|bZ8}(N1<DB7wq|+Xs*E)dgM)V5&OS%>Cg&v(n)=vA{a^H=DVb*4=Hdfv@@Kzr@8sPBXth?xu@>`<_D+g+c?hGK4Sf02Eq*yevAZMZdK81$5DsN8CpQkAEsy>(I%W`!3eZFH30B;fj8zn=wTEj=&Kf*YM9<%xl;?Oqc71=vZuQEe}@J^A)HrfvWAO9V;csz%dw(;thf0eq8RUR*}ahd>ReF3KY)Okr2xO!@&S*LN51EZ4xaS%yF*3~CNZ^#bIoQJXy&Q=n$m;C$0D61TO%qo#BZ-_>Y;tSST)_lmcUKm0T{(4%DN{fT~88xh{ob!};qJ2$A*}Cj4an6MM2%lfFPAb?G6d|uPGraO<_|AIkOp_*`(F<jKT55Nh<QK}4NJwXRDSA_O3h?pyf46EaCQ8%<uUc}>M-=UGzT(ix)Rda2cNNqw$Cl|rbnO<uI#86M&{Cr0s$G}~TsfAwVQ5>hp7qzMdw|a{O=_PR9}nMYYonJGojJ$$^KWSiN@DS>on>-TS+$@uIf8$l1#fD?ej1w>|0G~gx7`%<sAdoPe!u&*3wWBrVQ$4!_pyHN*bm^~e=r&C9rC=BJwi6_3{9OIl~e4Nyv87v9cL&y@`wm1GJDHRcy)AVoWn<d*>8-rU*ohsRcA)zxE!e(f8XM2H}}3>T!1Gy2RZ!<q>x%pffU>~mqryFlx0uKTH2<piWIt>L(Dfex;wjzuwP{y)+rM%O|U{7a}S5C$lZ_0<HVOWbO(0zP4@q{CTc_6>63unj)#cA$=y`0XBgkbQn~U_>ATk~Vwjj#649E7pV&nd*a*}9N`_w<!FNVH@IzNuX<Y0!RTBYxH7Y+BE{#*E&y4uFTU40<RXh1o)w@qu(dYH<nML0xir~aWEYmdfwQg*1JAnF!50xwgCXUd2fP<YVHWjr0e5_BY!O+nD;KjvfcV8B~fB|)>{a~U`5i=NXR~Lh++E~^kTi-ni9bZrYL=*9orZ4<TyX!=|3cK47RhZwrQj`lMTqhHZ&lBT(4_k^g1ju3xl%0!5j7ug$bFNtYO5Pq*9>$<Od30n-huqMjV;C|9O}7N`;7aCabiRebdVy;y{B12fe)Fgu@VD~Q(3$)6#EsUBw0<3$$XhY?nhmTQLXHOVCf_hKhw(yaWy;1_)3+R-{H*k3zUy3Zyy#2D1nmEgFN<t&DCMP`NDE(v55T2I%;AX8pNtm<#J0&2SDY(~PbUi72Xu}tD}oyjcp{FWv`1!?R~Gt3QM#}UeSUW&N>gbh0dsYni6NBYda_Y5ZBrlmtohLIeUi}YoBF_Q=t@#rU}lhUU_&Rs2}G!mpf7O$?#e-(&U5-BqNR`hlFBXCc96I1{9yf&Q<E<B$8Jy_hQ-CMHuEUgBaw!@DEz3Isv5YB$0{}ZN`p}n^{QEkp2{)FV)^h2?sEvfFdM2hy>wG-S)qW>=o2<jov!BWk2OszY(^i0>hQF9El;Jt8;Wzai;&A31o-4gp&lw$S@|KaGzM=Dcft7L7H;I2QRJ6K`nv}((2xjpg>%&X2@~~6>Z>2i!mqjs>9hkLO!v1eXc>sI?P6!7eIJ8Fs=#(Ts}2flw3SrC?{-PfxA6SbTh(#g+AH1Yt%?(|&NiE&h*f2zf+d1Pon7%jF8ku59}E0F${bW?o{?)xXB_Lq6`e)qa(fKPSSp}j2NMPh(n0da4=5t^WUch$rX1mIc)8d>ef|J?BH^-tj%z>3RI<JFYo^L0cb+)%)5<mUyQ<1O)-@qG1%4QG_YcJ)8fx6!q|G=(l?zld2qq|7DaU0*X){U)h!3}wkgwGhji^kINrVR@MZN%hkpgS%a*Uhz>iq08T~K0LE&7Yq<|?Db7rFhvx^M@o2VvCm*UbLo@e%~J@4_0i;tWB80^2G3yNPBrtw<FF@>Di84KRz@Zt?MIyjK;bajwZ6BaeRCaN?3c+nWN7Op>>H=PUi?5)l&}KuKb)ouHIR_A6v!px#SI1`_06q$15grAAhLYayxuRw|CmWfRM%vEG&NO0>Wq`ZvL_bUJ`t)6gvz^Aqub0r!tQA>GJ50BSq`!yf%w%P$d^S%vm3Xld>0jH*A26^rk*<-h58R^7_=r`=J_HpP0J#`TCN>P_V|tsDRtNUuTwBrW>tjXF`0X&qty$?5ga0-{xa_(Oqbq3@I%3M&zuYKb2$mHQh)_-uVUd?CG!);q>*Vx8o5&>}&8Q2wp-zc$iproB}^GgKGo+BU1kZ%N`^Z9R-#MVGBr$}7doaU(_ID~MR3tj->%1?airrs}udeCVif`hrfiHcDU7OL!1>=G7Y;?(`QXM639b0Ffu-j$i}K)9*H#b<dnqY9Im^^xtrKe_1Jc>{T3gD07)fBQ6w1>CPFo`F}nGe8&J9pcoV(Ky{`A+zxhc=Bq3@=dy1A&`6n5N>Y}wS=2olTgDt92Oj|&0T}_G5k`?Kukj{&WL@IYRPR+*NAsczza~nXd}JTZ9At;3wTh`Z=N?W@)D7#~+!?XwQL@@Lm(W}z<{>YMhca|lEiYb|J9p~}eL}1#A(E1%h-AYRajHmYriiOnw6UofxBM5CzY&#|wl!J>hyG2;WXL6x4yY8GiylVrr+Q@(Ra#yAL5Q~fCF`ga8d+sBG%+DHuLqeFgG9+9k=gJ4^kR;j(9#jPh$rtU4AP;Nr>zuI63Mw;L_>0gC_0MCvQ3qE`r<4)6B@&aIe|3u^S#Q-2%SdEQUr~VpXGA;<I45~4Y^!xQRfTOY|gufa>5QR!_AjZEd4L5C27l4QYBikr&;F3)6~3|kl6Vg<nWgH2bK^qI8_RDY8b<6ISH!j=I-Vror~0GBgFeenUZSGBDvFaMsY?}*)#mYnwf+b2OmXRPxr}J$frHWb&q4>f7%NhchG1uu4DW;*~m~OPAiivUU`BoTVCZ;F{d*jqT;6iRJ9|n6ubDGbYqvPUNyD-luX1yMlac0&WQZ9)V5Z5p|H#=j<i}H6buc^<1<3!y15JMaD7Nxs~VYcFOD!&@p2Z?rM&D`O8d;JcNj~KVN|1LI?Jp)VUQ?}t4YK`tX1aplgP}Bi&l=m5&9cZh#BNHpM=Pn&1AgOrTD5&`i`{v$4NFc$<a4Fo^3D@ziciEq8WN#9idrF^6b+RnW>T(p>rQi(W=r`lDgQ}cr%JgDsl6YJRw?<Mn)4g0{>mCV?;%pU9BQ<remT?%+m2h;-#r9CLbjzHLQPv+*IYS35!=2n?0vt&v;a>FQiAwaco6L#(yOP=il>k%@mc!o+^%Myo$>hGeu)HYOhZTCtUR~3>)e=gshu{YTJ|<4ALr7O=Mq-*QA~1a+l8&t!P5V&r}_Q`|ExUTT=bR#YCa$MLQDgsS+=niln$D${kUe_3|a^g@z_vF}zAdL>N=jKhe^WNM9_vJT9B2*vUyI8k?pOy)AuRkY?PoB*Dpofh|p1rHyN)(<?-;r{asXEc3LItLUGXf-{>}qb*XIV(LRK6Be#TVaai9h9+9DRBCXi)STqLtbeGUqKHpvmf~db{za-tG^vP4B1BzB6$uP^;7G%19WB0hHe|)b#u4!tzz_g~r_w+ZDq<Q$9wN|$6^8+UKm!F17bvg*0f!3>7(~Ee0yJnKp#cL@Lj(>&f&t>8LCSoPKvrlFd8i;7IvwyqqI0lR!y5B20W3I7(CuLo=z#zZ4%4t8Lc@du8zfkmuz>{#4;3s(ScC^AEFLfkuu$QG2oj<mAe0^|XfTJ$0}mBiijk^=>p+V~hXWikFd%~rGN3SrIap|r5ClM=0AT|M0Ky!gfdo1?NfuxL00xRz-GO1oo)5J~w1C3`5I&$Vfdmmipg;jE3a1H5f=6Ho`oITafrWZ-SO>zu;4l|FAOrdFaNz<41_umqI9r`^L++@ls0gL@FRY6xMc0fBn#w4s!uX7;u9~df%A%>>6%>{}&TEc=-l%B5CAYF-#l@Pq*0xM5CobvV7pZnvDV;NsXVQ9!%)`QqFt}8+nT3aDkomLDAbKN-RYdK07#$dD=o!DBRDTIFtvKS-(F(sbcXmQS5@-6D$#fQ|Du}nJ1TGHC#|e4>lSBaw6o-icF-aIkg3__F2PDA<6P}j{3&#f0fD|kRaw!BNDV#w710nzb5CB9;Gkm>838Es?nm(@(Onpjn8*SO?@cuWm%!`F;Xo>QxZ!DByT$NVcXaptQTy>8g1-rZX%B$u<oGrcyAlO?UA_%>SbZR{-b@S=o71L6RO6}`>P4ggdZGV}n`n`itI0#>Yd&E0oq^p|_Tj!^!<<jbucn|J5l@EH2Xn^o6TN^C{-g$__l@*fD2e4{`AV+E@XA79O{-R1Fp(fb+EQ*AnTT{aC8&yXEz7-yz1h;VJp}9TKq+qTX(pw7h!!zqEAbE)Z5$hn16WjE$CYxMVeZh$YqPiK#yTq$eq?%zkY}6K9LV0DNaFO2556B&wKz8C&Crj=?$qY>uy_?kSzow?7ixkoJBU)gF3A&CD+!rp$)x9qe!N9Sv8bkU{FXFU1lTJlZWw}_?9ftwJu1vC7=k2K2^KLo{287T>6iM9Wc3pHZl-3}i#}pBhVldc4Q}kdEM<p27q!tUeex+<&ongZ6yoOw4v}Xb{wY(Aw(`LF+XFB?_=Qq8q$qP_M-^T^4!K$2{Bwo9)WH+=Q?+2$gWX+O2j`Vln5?=GMDn37FKhs+ahuAZfZkL1fhB)r!t}bjJe=yGWX$t?evW~Hi`Tz`b0>TIUAWwz?m&CE`ITL)zjeTFb%`nP}F_BY0Kd?uW__0cANZkMZmLWm`Ik*qC$Kwd@ii?^Pn$FON(nmFaE9Jt9jOP(&F%-=wYs_i)vzh#Ok^BByU@lIzt8ze00BH&Kt=k<#GnlF}mbS+TS;uS9u;dHHOHs`T>>+4^!<=X)l^PcGEdFEvj1Nj}^<={RjUwX{#(=64bh#4q^cSd}tlvl-OSl9Eq=@X*8gjy6Lu@V6EIc+^@DRY%39I6crKvO{d;V6#=2S+y(Z({ChAgd*KAbPxH$WDidk9nAmE<YNHY$+x64=7{05Ipw$;A^NRj)sne?Xmz=l&keo*hNta4~?eUY+H&X`!nwrbQXpX#70N%-R$giQR0TZZSE-LSty-BW?bO4g*m|V#{#f4eFexy&{{8&sKX^T&v2oH*BhAwcx0a?Ko!!Q9v6|Ow`EUji?);VC{a)tiqC9v$`fVMXiBlv&?EL-_*EbTYG`0#_NwA=yymfW1r&2YExPn&}Qw~MVHn`>6X#5W;b?=>WK5=3W8lMbD8vOHGZ3H5x~tVP4|V_#}n+j0eG;d3B_HJ$d@MxSvjEv)Ld(JE}W7JKVRk78ou2;uJU#&u1s375t&0145tJ2GS9(6`X*5(0l2QhoFJ^-A#j=i$Qr6LqwCSpca|mm?53>xZ0fA$hn0iYs|#}AoMp!h5ar5vmKY9nCtzcL?2e}|$4+;n5@Z%+R03?KRSJ~V<`upQMjQ5~F5A)@q6hv%_c=$gVRhN~md~A(%9niAJ>In~8UXBU<&Ya29r;ukrrNa0!@rl$&Csi%B=fLaAg4%DD&42NolDjBDpc9lzJ{&AYj7z$v{^7SYrwOoP|5XV+1k^QUR*tr03P`00xIueN|JS4D(5;Kknk)iUo=3{I@0*2D*>DC>wqbt>j<{2V|)YvYqWAwZ`5dP5Qja<HUiqe3oJ5Puco^euHH~ZQH0G2=tHi#f)CnQzDj6VgtYQrx``3bh2XUcCx0(muS|3!Ct;Ebn`n7@WoeOhbK@XPZUZ*Z(48r2Q|S!Y!>cIaRuA2PzBY0RXZm`MgbPaA%ceOm>C3e7xnT+ieJgV|Z_|l44t=V?>9X5m3ZFAd&^k<5v-u?gD_x_>Q`|-+NyAb7L?aN_e*L@=y!)9T8gF57^LYVL-h!*(5I+bpOm`VPT#3Jd!bnr3iEFuXLB;j;@rB{^guEmZ;L5{)r0z;ed!psY2RL?ot04;o<bk7>`CtKwZMqbE;UL(=g(wy2vL3Kpg-TUZ3o3uzjvusk8TU3IdA!KL#7-F&2)LpaFgJ{pnQ_TtRR?vI5^y(-iE2{0<i^5UpP8ZKn>#2&9vYVmAB%e1ewzPtv&xihP$FN4aUXnSy`Yh?k|=W=@oks|gjz0cPgkJJf5!g*#c{5hpTm9HOa94wmgSc!7yl%%0IwlSRR)3!-HxSSXq4!##9bmbmSF=vT7;KhQZ+l4n4@Pe@T*;0`H{Bcl$(z=?aI$5g3!-$QQH1V0aHt>%}j;MtRP#K0mZ7xlr=*+gRG4YOQ#h;PFWxv73mOeeGm>arP{+z;y1hn;vjEA?x96$2!2=GAz*JO7^=-=2d?)mUJa7t!QR&N`#krxKgJh~9HWP|Ckp;Z&^RU~ruw1ojG?Q#VB<C$)B!o<{;xq68DcZ@&JngOd@f;$Ta@BqY%)kXyni(iM!sO4w>Y&Dnd{zpYgv{lMo|Evr9}m!D@$Pq>a0+=8iCs8rAGRQddG-o7T$z25y#Eps**>#l#8n9bfE;v1^eVfTX76*%+AFI7*jaY!XKJuo>7?S!_>4~4r96UFIezI0f*?RWlp32zy!4|bS#WAInz%{en?{|=k2377|{YINC)2ITZiNJy(s1F+UX!s6djLND?m1gn4Hyj;gPY?;@t$4Hnv^_cXnZ6fame%`fU)a{Q5RMPhQ$Z&ele!p2fZXML#QgmF`D!sYMn($~5eLDY}UY-zNbmI~Y1&u!fUskjp$t_9^Wt#&)Ay9C>WICch8|yE+0NGt7zlX~MX;>nH)4xH@VyMDr$9F=j4oGQR|dgx}dIqMjZkf@YGjqHlX!70J9ax6bA_?IR}+@ZSeH*bl^(^I<k1R{=<yTeoD-OW!k_UU0=qRHK_H{@l{E;F8q{5MSDeAbhl8wWQH<l4m_Ct5rx(v^%N2jkY#qV^lS|cZWI%yT{}O%J*5PUsuPUjK6?boa?<?j$XoX!LKGc)4~2bk^cM5<xz~qPNbXV2=U(9Z+Zc#+6!hjB(hSn3*lGDgK89#lQt%NC7);@>{31l8^+%Bijx0ylqQ%@j^@G!y}iq%tC*Xp4lNle{7P~wq(dpRTR(fLwU8BD`l%ys^!uH(sq-F+OpUODW+*&*`2`~%MML=*3^j;*2eeb4-6u7K(%c^o^1%CmNYY_`{)zohYhc7Agwme!^S;m^2b`3oeDP{wp@RQI0O(l9x)9wiWEE94M!2J|X;~$Om02N?(L)bhVbn~m{>K&Yq@&g-MNaewUy)LD8hYp;(hS_>VwPO>3S1Q>?O-*64yi;4T=-B)tRKE>^GazOKS0Xs%Eer+#*m?;foN74x`z{Lq)__V4Z<|SaYCgjcpZ|7Z;R4}_@MSi_i8C+cEO|$6e=j@@5%wn64X&CESwrQKl2eG;yweSz&@4%R*e8ZZSq^DhD`-vM6jOJOxi8P-4p?&wuU9}sGy;I8I5}Tw5#QYwzMRT4V=oSCW4!N?;Fhxk7pgmLOdw6A0J8cY{2~E37&O_(LcO@>g3EQ0ZGtUEx;=tip-}kw{(#NK!7a~ov49;0R~W1=mYseP9=phn=+BD@f5=ffMH#uf5EwxV}LBR4GmX6D?{3zK{c!TOGcy0Ym@^BUZ;a3+@vr^A!*=tB9BFXZawKR;^S2iK^Z3iYrhM>qJ0Q?h)QtDIs6|(8H&!Bl4W+k1x;{lgf0O*Is2uP-X#g~sYG6QJX4ZzMJd~rR5?gw)9sA;ke5UQG@?Wd@zVZyG(6NOx2x?WV`~Tbb6_umNd#+QMglN$qL<scDqahE87LW^``~FRyK)N4Kf&+`%+*j;>tx^J$>1w<tcygLXMlo9A~FM`ZaS{8U$^@CsaIuDj_5VeyfK-;ni4su;`x(<9Xx0+G5F}XTA?nDm2xpbpMl9nF_=K%uSg9!kwYLF2#-dr`Qh6X0}yi?4Qi-2d{=#e-@gt_WNmZcVOzxjjOT}+p4GyG&i<lX1c{5I|Fj~9aZe1__qSFrx24}vzCERxF}Ew2x?2xpC$8=J@dde+uHO30sYKVxsynFN8cO!h<AKJ50p};Hr_6*lYR1l$M;xN|aShR5j|_z3LICCqyn~oGd=uP>AcC~T1Z9*LkmgW=;|~;{bOorV)2y<}V@KL5e=-cyr#%GfDKdvE5=m5$>P(spDu+?#3Qza7&7$I?iGs=->^D_~V-(QQ_KY~kAAlyE0Wv5e6s?=xPwGxIDv3m@1q%!r+ko%a8hv6j6y>;{MJAhR`MC#<XI>;Nc~Yy(K2DqR{p(W?9dhw4Z?KxAqT>D1e>$VZ291N>Kk<$uSFBQLEkgY=l2PPTKFS{WOe7hI25Ay6ntUrCk`H)7VK0f@DkTP^L!#-7RzQoD7h<zBseHz{r)N;n99>qvZr_16=)i;Krk&c+vj*|2#7m`pT<1gs4wE?$DB{dxr9JC&?AZfSN6o0)2BL&b7HY4BAkI3cV{<(9snhgg$=ajUD-!J3+T4X~5Rv>LPTgkxjJf5}ZO;i$-1M3+UA)}Eo1r*p_8I)r*SgO;G)w7>E7F0VRP^J;EDMH}rmxOVhAV6bc=R5EyZjwE(s);m#LcC69?IVa#d2xBeZYmpN<)Yg%9hjfJ+uQ{y?S5phAYG{0-6byR4>X=X*SWg0m3gqRr)|Lnd#ZljOzkuOXMfWYO<Pc#<E7${HczH{Bcbc)6g1m9#f1DL-*0Y*DXe=>s7C|EK(CBPsVXP>&2Jt;40N0Z9`M@%^QdBix;f9Y7Vd6#=j_u2fH3FrNq-CWnx#^7$#Z3*HeVk#SD*w0*O?#YPm!+x~7(qYx^SuAZJtO52Ld1=EUokU^Rms$Rggjgl~OW^QECWx;anR5Ec*pkn3K$YKex-#UM*v+jBfrS64zpm)ZdLv(9cn`F|yJbOpm;?`Y`&2`!gVVgeOiz{~)MJ~8{)od(|_ZBq{Wm%y3i7Nc-a@wjw;3;zz;XtK$HpiLh9?E&Zr7Za5gc*sR!7Han^Dd!k}Mv^Ha!xz#bP695;)u_of4idR{uqzy65BVri<$<)Gm7z6c$$9)<k9nsyqYR+os~qQ~gb})yHi7XJxQf_TO$CXGs;PY|Yr*#H9-8}86d7c9>Fm3nE^e9<=yUR6p+zGaud1K8r)D9Cia9DFs-9bS@;c~tDJSMFsjeHKLB4IYBy!XbAd;Xe5wz$a`*A#L8sw1Xy!}fD32gv_@LMH2eSWhQlt=6Mr%kLj_Owxb^*(WH8cS>-y{J{E4#%Ii2ewv%fhE#Uf)6lW-~c0Ku8EMo&*xC%WrSCNNpu&C1{+(h@v<~k&0@;0bH^h(duChzsggyGJ#|dV5zV^C^xDXbA~=;7p!6_(ONX2n{@%<L-1%r~uwlIi`cx_$F(UvN?2t^C7_W}A{+k4ir12Srm}eN6uZL0fb*CVpG6a3f#wo5=F7&m_-3M?&O2%rP6)wy`{#jVLkK3;*X6F1FAJ8qb@$p!4k8uk+omP~-${AY8-FdT_P~^o_cC+>_%Rr#Q+V|wHag!bK7D&(dYNw%K<E#2xaa1ibK_DeG`n31ozaPL=`ya!^L?M~&X=rZRVyzqI6?Clv5j{ixKh^h+ho!F|%S1{@Ax^|4YO+o-!TruH49yoMAg1=Em`8uffLUTG`~mct9lVPoQ+Hv-?IltA-A^WMa8B&CYK;Q*9<0NO`+msKA6q$zAf{dd?;S*#_X}XIfm-9JopMNvJ#2T-@sQZxCqKN256~RKS!4s6m{WZ1d=&UBtP0&{a^ICXT18h&Nog)d*Af<k3+vw{5`Yl-|A^L>_R^1r4e;P%>pw0$xg%zQj<404&c}+ATE;KuXayu~E0n_8<b!RE$Y3@0=qSJ3{uPJyTDbBq4vS+>1T50vaeajPS;=(P7e_zcS6;LC%G;r%<(Yf76o%38B*z=1r`-d)??KdE6{(>1dMKe9xnmFJma}Ji@vR2Y;{k{3SN00<evOXf0RgW<-Z)bXSc#6G4b^jeb;yH{g6ws$`=8E^l`XP<3fq@mDMtDe-lNqPQb7K~vwM&)K^VdvL6EomR}e<<^(c{G2;F34??nU~z-ACaP=Nj1?bg5^b39$_4D7?_wia%^Hg4$VY81f4EiTf@76N$#-G=d}hQi=rFMofB3*>FqVjwKLy<Z4wsWayo&{s)kaDix*qT@vXMxMkpF2j^bHI=vyq{aeweHZUuksKv?{H<KL`)v5(8Xn*i*{WiB`=$x;HR$#^Kqlpd(i4hQJG3}EyJ0XZ#7nk?QAr}^I$Fn1{Q2-dL4rm2jw&%%hao_pY6=s(F;Wv5A{<VeR1bG`X&y+Um<mR)ONy>XBmVj2b)5Hhqg7#_)h9oES*Xe;mDfVWS6)C?0jl7Ph_W7QD=BMew^;dG%Fu;1ZqGV|YrMYtyjPcS1@_$cj;nLr6buXC70;F`YsJOwPntgT;o|}5&+e{y=WQ8oz(_<+DwdqutK$Cx)EX2yOFdZ3kisG<lxek0u;fFR&-tbih^Q7;Lb#ZYJXJ{%HbR{rB(L$?71BE8kb*SSSuOvER+ipnYDIWhcuK4WsYlSwM8|UO!UnRmLCQqXhge-#`Oar(O)bOt9dzXED|Ok+B@gLa?kZ`@{xkY;u&WMHIuU7Gt@PXaV;a<01DgJLEky86hMNPd$)9?hh3{#2`3<jdJ~z`we`D#%8fSWqN6`1gEDpnb^8oVDf%-ta!3NeXrIbmgOifB|%HiK0*hH!fJOq~l;{v?`5eWixFGGjV-AOljKg3->ZqNDllTqUZX~v8G4B0ty@B4OBJICn#K*ID~x^p|pKE-};YIbg7mNCM9P)=}qFaH|?dw0Cs-Gi}B5Joq_?P&U=b8d1T!2$^6J&%%^CBF$u2MCjm@RzY$htep#y?>0Y4_><2=yh2%#v$26o0hTBZe6vE$ZIjmpn&h+(!Iuo&(JOJ-H(i9o{Wr|Jss!x`7VqLr)75-;k#31+?#5nd2BRIIl88SPGKF9#b849Er;Q6>C}P26a(sbcaIk&^_~FQj_%NTTMUfNL>5?P*+rGus*tK`w>!JPhW?~yc7iV>@rLnaIr(V>z27s`N+kJt`+NNF4!&l_QgRHJ?xAz&9Kzv2K431_IW-=;n?82`^ibeVZ~y%<b98ZDP~^n1V<YUx!0%l`_woP1=-T@71l@Pv#!m9NcG2O+MS^>(;A(iFpyA=c1r&*g2#}wUWKJi+Zxiqok+DtXf6xI^!J8SEx<XVpTFT_ynOEKQ`-a^We4JineiMYy9ZUF6I>`55aiOVD<&Pv8p==pmWAVY4{4O0jyFP?4HU}$@HG0|1dov*acVzzPF8!V4$gw-J<BJ}-durJ5EoAtdeOaM%r|-72zaD3V1Iw~3>rERNk@4>sXJ{;h6<N7Z(BP4VLK;G$^4vtmCo)Vz1<};lN2@M9O|VIRQpS%DHbZtPpQps1ROxt}c}q7al2Z0Zin$)x?x%*&&>w=i<a31a-Ptu;=pZU?=iJpoD4omb3ISs~*lxB63~dn%CL$hv_HJhnGK{a~L%uTaAO(PQ7{@-AG&<6k=bZ38vJb6rytmo?m(3&cG<sRp%rGsTX0xnmIYf3>iaY`q$8P+)r-8vl!=`ClXxQaSf<VCp3A_toDd=nm1NBbgonf4c4BJ#dmc^1+N)RNuE)GR45{B}AT2v{V$;3B|L)lOw##y#;&6dJuXiCalR9Mzp)52gL%7j8u(0NfL6crCn1!L|KU+e6u(9KlP)Sm#F9MYvosx~S%Hny@sZR}DWlXfxZlob(T*RdC!)eNN@Yy-2w8EJAjYRSGX3Y}rs#lnSat|TF$K}j&cu+2~+At7OTTzoBM=VZ4fZ>m``)?TEG!`TaCNmgdnqAVuKU?>c$ungyA?S;W?L^pPWVGQPMX;OiL*$JhW#<dy~ot7T&D2)zphcQT<t(bT^)lLQz%k3w`G$R^B$oF7c3A5Z(k}88j25b?BZJ<*YjDzvI@yyVkYmlD<>A)d3V25Y7sD(vXQnmCvAeRdb4GjnYs?g)P5XdC}3y*0+lHOl^tuYs$M-Q6tv1i_1Q)z^hl3VBaVa$SvC2Pn6YF;iT5;P};iH=GReGl?rAr24=s>)_lRW@T|#>Sx6qIKN|2TPiPBA1xHMt$21q|KUB!xkEab=Dd?H5b&|1yZkx>&XcN=mDSy0v-x*HP{L;FtB)TRq}MO4JH$va6#K_Hk-$0^Gt{aeJ~YnR~J*OR!u<9#RCIlRaM_!mS$;_)k!rebP})_>!9%()Zj4jU;q#e7F(?VX67+Rgog&-05Mg}@9hC013;%sRmngU>KyOzjY{evaZHeah6xDs;MOyPwp)nqYL+_|b0;RIecg3?-yjYYg73M=JvncEz3+8=cMV-Y784g2?U6l3(B^@0khxt?Wx<nyZ#W&B$?*<t7QC$#T&w03z?=hcnpRCf(D^TZOQ}=8i+b_)mj4gm+exncH}O9Am5`%@&h@(oBXsw&TgvB?ze%=F?55bzrB5%q2OZ?d{_;r(A9AzFlj%M8h3}kQKfcG8&+Z<~eD`xbQ4nmexw#-scgk`h;#`O}GkS){E=!j{iE<{RHW^d*i6U>wADWg$jN~*Q42%b3s*LDI^g^K=%EZi1fs}P<pi?LhrOZi9eSsjVO*H%{bXPetb=&m4qaaA~lSCob>@htm!eFychm3toR<@1&f-0Ge?z(BGmf%-l%Or>1R?vfaT4m=KDj1JqRIObu6H2stu%%0KQP-?owu)U%RKCWxqLQ_*>i%ROSD%z0k#Y{9gr7l?^gN~ikDn@mdgAx2!mvjvlTE(X{T4dqqLtoUM=pk{Fpu_c6LajRjwF2!QF{HdTaK?+I*MCrR!ImM`!~BNpu}$a*Qps&JW&_>kNjbtm{YfmL6>cXVG2mun<dZ1EMVA$v2eMdZ(%R%ZP`+^5-xL>%H7J_v>cMGe#=p238j5HoMn!Yg^0wl;nCc<RuZ|!<^|bL>0*9c;Vvgdt~alZjagYNGed<6>=-nqKy6}yFcB;wLNm5^PS(A=PHK%uHyn;lK?%oV`PR^Y7)L|F*lqAnwVn<$N6F-==Q6}FH5!Vk>44h%i|x$tb>`-o*mbEifD;N+Kp;R5PECbkPG##j52bi&r7}n|7n#kdGW&8kEW<8w`|1Vb>?Lg`$Fdv$g-s*UP>o3uO>iig85@<=3QwM<X<>j&Mn%PgW9iIQj_izzk4gGCDf8}|qdwvdGOZ|f%t<JVW!goGK$>=8mkQt9F-p>R%!(ov$&#ju#!R~Z>g7vE#a0i`j%8W1swzv_AM}W-$&~tP&*Xh)r*qAQlPP8AOd-f-1zlV&c1n`;fY`+>w0SMAl_1Vis6@=lLelCwTh-NwMJW@?N|!vMIh@W&ylIpTCE}TuMlhC$=1k6<yxEB%f<}n2tCI8xjN)PvvnCo8VvIwfNIDxT6DCNI0D)2pgLhUB_`nF-V=eG_EC}WX;?bpp3rG<>kE47CZ+egrAA$^UJka0N;BYaKt{XTwfbPBFA)bS{fes4BW%1zgp96+~4h|bkRpr6C2%&sv;23}b3$W#bJM=)t2Ib+q!6Dof9iVKOAp8Pwr)g@C(ZRbsRwlzL5#Ey<IDUZq4%jh(A*4%gV3q)s4ITy#e4qgqxR9U(5T3x}ZGUu+4nTHtNP7n!8rb+v0r?`(5kHrh-(oiGQcVeFLv^zZD0)%i*Zdv`<!N`am;E-Qi$l|_hh<&55oq#gx5zmqyCcf%ye}6?;WYLmPK`nmO{qQE9;1-Hv7RiV(7t$yTy3J=cCy~s1+iCyxZbz<tWt}3wq+=&GFS+A>E{~zsdc+9C<KB*Y7r59T_&b0KqE01VT99*z`JaJ_k|7u9SKyRJ+nihP#Wc0jfG`*J2*HKf<|d|KiaBOS)iE#S`21dp2^dq%4B-5*|n$xAQI~wgxz8-c=)F0{Jx)+ygL`J!%94xkN=S0FO_#=5?`}w)%B0-$neLb+`$03#b}}P2|aLt%$Jf2Bs>?s8Bz!JPcC1p`<tL4qA-Cqm<WIY0&su;Jai!tXgZDNoAcPr;XAh~zpEs7Cg#DsLn=_e=N7&@W`9!k5<?G#35qkwP5z@jop;%$slnL({O|s~x8zN}+N~i+Ni;X<^}D39KT4`bflqBZb3P<%V~*6mg&W`Xb4{mv9(PyJ0%e?m!=Ag_6C_~xnb5LA%Fx7n%*;d~MTVYlKA)gbWIzje$0(iU7bjDN3NfNRk+?IVtTg#G*BosBp~aImNi5hb_*z5d$PSVcuO4KvSgh%uJ+_jeGND1yuQjvK6UxG*m!0I;GNzz+ka9YnrBEpEQ^J%vPE7^VS!n9-)8WjH?Xb*gZA&Z`%jDw0Ac=@cw2Cl}<;l?e#f4<^;%cySQv+(3hvVRIH0;r(d8nipiZ&Ba1mi#eARds30|I$C8cjkR&GUWKfrpfhjl~Hhm6$vQL=?>^qKG2~7yy8QK)?V1M@DFYNf$%sGMfc_!um9QXR<Ji%?-b@EfALLc9x9G9N<Sc<k%QO9GOTSB63mnqFrlbR4`4nOd6jmYfyGaItlbl+Ad+1SA=sCl2<``0x*n>tzU%w=ab@fJh~tepn^p8P9`cUX4@Pn6Am~#wfoLk5d{nu8RBFkImyLlJ;wbQNs0;oB$Jf{(kWbW=?o34g)3dn+T9cRYB52~#VM@JT>}0DOVmbn{=RQD_&W~bn^}+v-=gvofyqjNIp?V#@QOGfJe4`ah;%r5S%pj3zy0HWL<(@#Fq=$ywGKLnS;cB<J)AP5Tl^NkrvK5MG=Bl}#5zJm&3w(%g4W9*(o`#_PGzJfrR<);(F=7&+;MY}2&fM2h95LO7dYA38O@OsxSyW3%I%#weD-c^b`%ibvuW2D+U;c2Q(OiF8UoTZfQH=0V<4lD_Sj|<4O+hey?F)V_`N>~xlG%wMw~%*)ErVAuO5|a>}cq?!RghBjzy{DuP192%PL7so6873xQe|?Xa35&YU67%hwQu5);k}o8btQp=VNtp#gP$t7vCVhCrf|rLg{7u%I)_bhf5byz;LNa1lA2d`jd)o0j|3r#w?CoX{X^gOb7hVbC(P#7p_V{4xvbjAXW^GNXWa`IY$9e$k>(#^QdrZp>K5l|GkLJme(|o9M)x(6=E9j?&xZ^>muh_nvP&%>8YWGB5UTq$z1<i5{65h3z4bT%NXi)VUC=00d^TJ<|VeLqp{ARNz`^*F?3P`Dfdd_t-Xf0TLXV=*$!>;B_7(rD<DYDQ2VeGp^$Tm+Hw@Y&=14&+jdoUb8GEYIn(@#WR}dQ-W;rm0~0Om)L~U_hg`iW{puanZ<Yo^npGhO@oD@D`)o)j1$u@wcE*V0K$EC_JM$`w*Pt@^mXq)AZoNuAKNa?)&xOm!C6BLQ?>)VeD6XruRJ^_}WqZ#YO?#`!G0<6&yo**91_$H{)BX&nKp*fqS9b}{h8G`UlElYYekQu)NE(fbw^aTIS&+9E5ssd!>d0xux}mn7nLIrQEaZye<JkLC@GjAPusdT$W8R4hmxK*4?8L{q9U`UpIaGH5jfG)CA15Fe(9I0-=+)|n|Fi6XP*C9|CQmEWwTjaoNLUVjS)AxrU;yMn;S`W8m6T)zTOV~SRC&Hc?ZpTGJEAh(bo%Ure9qmr&O)dO<p`c02ZXZ#RFR%CJQX#6i*@0@l@1GC5gmZ1mUo*)rKZ!08ka%jlOiAu&Mz?KT=2z>tg5Yq8Pt%Kc*`gn(B%c2RS!BCLFZceuXy<*!lPWq*Rg!lY({rfKwJmtmAtXBE+u@7Ewptly8fR^qDg~4^p824C>d6a!c`N1xu~D`p-5`EhDttnRRn{LA7R?TNVl4&R{<p*_(CyWhdil>2}|XkN>F!*%Z|j842|GpU}Ao<esf_6sXNTcKk3T>y@T^Y<p+B~eRE0?rGvt|He!~Kq|5bC_;v~@t!wU5<GwV>xa@N-QoT!Tq9wC5AP3ZLRL_ESqex7eBoM4H>*4(?3zDeCyU#$*CcmLXfb8If9{v`d@AI^xbB|1RB1v9$`<d?2?35))8j4Jw!Y1U51qoiD+0DGFSYiw|AcSEKu>K)+C>%n6lw@SPvWjFAmJ99(19}xz7?ZQnfN!AN0%cfZgw2~7YzB~|{r71ysP>RV6-eWb5CY^Z=*>Qh2@U<V+*!j&OodEW`PuBm=jOP9WjLNPXP$8APB4x{2SIrY4HY=6s=Kfl8onz^*aXH9EVale{=H~DAS4>3gTsk3ekpj(3(DXcg6$g25`0H^KwNjEh|`i2dZItr{UCry6;H`#<*kUFhZjKSTdJr&C}5L8mMl8#<X1bOAcC0wtB2axgDDl}i9lXmS~2D;S{38zGfB(<<<CKg7+|O=t^rW9>Y<~qGu<)bEtZoBaPeC6fYpGu<=q{}*700Z*Ty3KUVsV<E4w3rjBv-bk)?DGAB78o)puuoPMTHF{NsAQV`f4tKwh<HiJ0>j>Vr#DbPpBXpaM-ebYf5g-!&$O38Y3W<|U{a?u-yw2FVhWktl$C(Q&C)EZoCV5MdPP0PyCiGfzXNcR8;{2{Kc5iWCJUv`NB;jTVKSNJ6y-cPd_<SN9URJhT5HPbgySqc@NbHhdMs%y0;a+9RVY5}9UPkONU`oA-P3_iSQKz);aYLbXMX|7f~1>N@hTj#h3+)3^<A!Z)*Q1zzcS_J_TQ7M4C7E_cZ~8$te;m%+LsKp_lT;Ow@sQdY=M@%*pYfc`+Xx|Coku;%T+qjj2UwWH@3!8z{XUYlx$?f7zkp@>H{uojgSGgHa3N35*a1_2VD^V?sP`~ZDX!&8D|-Z@<3qkq}M?ILw<8Yi?<Wd)ky*j39n|5A+{1=C~3-*A*&LoZJ^?KiF!(i<8gkx~SrzQ12HR8pK@gUa`xoVVasD$dPzkr+(x4MmMzBE&?RW#U|`Q2vg|mC;$0Hj%fFOl|2?a`=(cgG|&zKd)C&NkG{o7hIoM9X0E(AGk&U@i^a4-5Gc2MG64#L)6WANG;u!zk%ng{D9=O*6|T%Lb{Q;yL=H`<v^r`TwIz{3?pV>qE-}TxM?@PI5t}Lqb}%QYV>BCQXDq$^M&ACOyzjm=3e{_&@F~@;R+3!C4}TDRqA0k$llOjZ6c-~T~s=?oc@quYNvRrQ4t7t;iYyvuD-9zTx8HP$+(hBZnPQRXdPDswRS98Sr~_{SqKC##YeaXXyvF~wgE<smxrDhKhasE_@9+AI5cs>AKPfA>Xo^O#HoaHg3^LC#`AjBxvMk>%|o2+e}+q#7AUb(7%o<8VUxB=lH4ca4PrwAouE7ec8B&@<%OFn9BaYqrs1Zp_MEXphsMl9v!;&xg~Un4o8DBa^d#6W5t4f)?l-b==H2d@G?G)MSe<@CQQP-<N*oW%acexI+mlqeo}-g={v~;B{qHXv*dM__({N8$5K@;Lxe}$Bx;%yc6-fEL6v@7pOouBaXLT!>c1=cXad=aU3_^(x)07X4u2#2RFR{<jEkwwXB;#jw6B^xqyN6S&R;0phqBA>#eR4v!gd-bNE8jKHgKRx|g1b9^;J%(q{r&vx*Zf@b7Jm%EHo`+0CWsK~;He1+9lh_#M%B#6E*!%5SdHY?CIWzv<2(h_Ii2D;@sF&KylTcUG|?)$NlT=vv2ul(xg2aCuFLxPLO;y0g9rfH4_h_rd_*fEl0iGbGuv%s7K%(sP7C59gK0tK7Z$NVVmn9~lGtxSQMJVBOY6#Xf|*xVoW;47Pi>z}uihgbE9A-HgI37o72N;nXutQynFa<>hne}3B}gZQEQvO$kMCo%CJG|rdWKLzoEGS7o|Ercth3yz%-sD*W~OW%6O(XscCJ}m`iHZh-M3}P%5T-_HPd<PK&`SDPS|c;MuJ*gL><uq^1Kh-zMc${s-E0Ip_lT|3RT{rp6*_QE@GNa8!xN*<<D-(z85euwnVrNkaaqTp{{Ha*+<&U`A8zkn)sJRr#2^5eLtFvGz8yzaUt;^wV#`!P#dsQq8z!L;0gCpvOK_A#%mvyi;Yq^*9!MOMOb`rEqp{HU4+YdCnsOLh66BuYbMtbr95Tv7)2oa<g1)U_BK6EG%6c<m1}f8;6b?vw<{Z70nPMRbSC0Qo~WsheA0(dg$Shyy1LJi0z3sIm13dJ<~e|1KFmRW4HCywtZGLbXB1t2-D2raN*2hY<R#vc;u9W|jld6(PGHJ;oHES7wmx{V6iM45>>+(VlFWu2U1u-R6~n;+uVjUmOh!iNX`^`PfsLa&Y$gd$?TNG^#799JeWmvDSPDxqiwRN!ox5>@q#&G;VXcH~2kLx+fHHbt3KxexbX<`O)J3kh@0yxV`D#s5A{un<xfes;ijttl%{pOdjAXciyx`a0_?D(0qo4qFgr`zCcJ4P284(TcMGo0Tw6^Mumge|+OMBCuGV5p!iB|pe8%Le>8~Kuo?|Y4#mJd}cLLib281fn>)aJu&Zks})DBC{xE<hrQZh4Z{3HFBx|1Zx|34+YyMPc6BS<JSE^}-B*v%;E;b*ob>M1Q<p#uluBcuoy44>(!87+j+!K$Z){RmR$vx2J}LW-wdUoE?Jd5KrX?_p~X!P8EissZdCV1Az&<J_eQFqKP+C%|S>05IoOtC|~SEZ!A*XelAA=l%*Z|{MWYLvi(s51P(7#6M2I^L0&|AG4$Bc2!#4sYnPW9)Ns}(WVvGrql-=sWrGWaJ9`;|)HtCw;%OmB10|)ahGk=fJ{P!kDt7ZLGn9V<xuw~H+Slq63Z%M3;@Jd2mJndg>KcX8D&gKoT<s*!vb>D;YdoVb2N$H#8fBHvX9ty`?gFFKg}DF-j!_L7H<2T}g)aSkkpC`Q!aRwKKnnsvB&;bh;unPO6b^f-ae-J>nu$r!p*^&aTllfsgI|CGn|rc++Sg5~oxNAdd>H+Xua{I=#g@)}zKP+4YPHwt5LsAm((R4nc0q0Dfq|T~baWkl*ws7>zg<gu-HYzUWv-KEf2h>$AYwh3|JmuuX4c$DunG+iMwkK;V2NDFUH(lIx@=gmZHNq?9*>K?C{?oUUTP+;Vi!s+`Z%7owt}?6Eoie94$LMZv5s0MGGF~MW(p304B$8CX-yb7;+V$l?Pp29An>O@Zw@8%N)Dt<%}{dQ4d`%w?FFMuv)E40Q4kn>Y#qT63#2MwzM$t%b2FHjP5J*6{rrXoSByhs>Crr!<awGMtK0=E7+JbgmnV(3gane)PDEYD)?rG^WQJHP-69lFLdCI1^WFiCVXYYNzq#@H!uGr3<@aXlJ{k$uZ9^j+ifK8f&*GH<8COqgb~l`Q5o%8(n|<ej=cp=WesU;O7+kUW%dbx-yJW;2Ja2awX?G5q^QyCsW8HUvrfH$A9s-WJ^_@As0Zq6pXG%zbivo|ms8=lqxU{%|S9P%wIYb0V!!p;PI$s(SH$`Bs5=@bZ7C0mD65jm_RyO!ov}K=Fwa^i~6MmPwc{!1kWm3BOi5WlpaeDZ2?``}w{?w`M5Cc_wFaUf<r^~pv7V{7krhUDklF8>QOy>q=<)qKYpP3?J`t-&e_puXG-E%8Kq2!#CHDh~Y@Kz#=io6)yKa)|?-(anx#Vb~<Ef#ekJ9Q2fD0*;+Ed99R_@`_yrwoT$BOWq5BdHGdd@%WS2sIeEz@l85xvM%5xDnFjM)XQP>J>?!+PG*`|71t6FQ7fE3WJCJeHR=8QfghLTxn_vP1Y8TBR7XIoC_^aGL>Y>JTLu4Sp!gb$K(>F_L8Tl_YHbP5draSat5XyS206y`V7%lJ$540d|-=bW<bwQZD+L8F&iKu>k2VQ^!<y1oVd{#iv(!r>!ylCfG^g%;D>yv18S0q^w{K}>U8<;Mr4YVdE&E6U_4i*_RtELyG|QV$RzvSImEpuP}DFG6ec5)e=Fak|7TS*1bEDeP1CINvnvmXk^%1OfbxCf)ZsgTP2BR4>~k0DlLkh$OeVvw@{%=|1m;rUKH#KT<I$O*^ofeBI&KLnAr(6_T{n47a%r#CRVm+v)9MaKzcmrCYaf1ua9p6Htb6vhEU%=8YZEg6$Vfif9XWOv<AjizotCSXu2>)enz@{qD_b$#g<mp=d^3KZH)BT`V@>-<>0ivZ82**Uyg0+)Dr6c-h}5xa)spuGt<Nlq8U+*bK?(m>bB$s=r{kEA4G)ceM}``sZ|#DEem7QkzW0DgXj0jRL{WI@ULiQ%TP^uWVkz1OalX*x)OrF5G_Wr_R~3oPaE(O~K|$4i!A;2Cz2qk%Nb+Nuin7w-NC5w<WPSvS;P6;q@6JmOW|%<>ajqah9)lcb=e17xhoFjHD{-MZS=i+rK(VCPQ2ZGtdfnDales#<f$-EeynP;%p>iRRHPx{n4pwFL1pc*=sb*f=qHota!R2&InjRw6D%hHwBS72~cy#N=hp7zl-WTvI1Y*=1-tYd-8i5aJ2z!Alyez^<IB<RN*qJNKE-F^y?!(lI%ndj8*2$bs!$xV)p`+Ur)h+c}Ktx$=7t@{jjw#!7H40j6Iajw*sy(q-I$SjTTjd5h3x+cyyjCxu469RX+?H+mL(VVxq*cA~yUkqz8y|fHLD!n|I55~PAGXykn;2r*6FMPa0l3E_#@hE+%o;!1lU*h;Llh)5Ub0j)_pA+EC5?RqrQ=Ca)h=xxhq<w-TI1M0z|ud3uN~$cTLb1a8fz7b+URw1sV(YAPx*CcvV|c}vZTKs!ZT&Ix6sLHsCnlvLp?qk_J$6ZY%Adq!>+55#9;Py_rnjK17a4S!VgDI{yml3a2GTrKnW7DOy-eo6iRo%=T~B{5ms!or+w=*1O?56y?Oz1Y?dan!Op0W0y=UnWHU-3z$L7^pZo$XX>jILn_XKiH{wwwISTonC(xu03Ep4?JZO%j7Z`7)3?(r{+EP;dn_`K%l7V4EXfW#NB;PXWL4am9*0b;<-b>5hl5UKRH;`k7a6IHYmZh^{5&Y!}xCI*|uwjZ^W<}TGa6qXz9T@%58Tgv`RBnxMhAj>xYSRyY5{Z@gWhyw%%#LhvF41&Q?oS5Ei_Serv}HlE=#ixWHPNX=@yo6uy;e$;rOu<1o#$x2cJs3P>LLCuM7kus<;a#j?U$N#yO+3(kZ#^X&=M_1B97_NvBqO^)iH6<<G4lLxW-K+j9_W%&Pu+`{GjfCV4^E;|7ga61mYTIiURutaRRHM5PG?s2%6m#Ni;783muTYZO)$_P_VSZN{^b6mfP-$T+%XA4B2Gh%Nsr}+64SS#t8(4s?qu|s99=UwBsEVjGEsBDSb-8f6I&neaUPcbj5`CPp$woQ-$TJKp<VkGDLn*ei}&HT7g2&zvc^7(N@k-xmT=2r|>CVGP(KY0?U^6@^wh@^Bnx+D1O}xmx@TJ2vU`eA^ZJr;-?lz3Ri7u3es~wS{rYr!`e$2uFTgSg^anPX^B+g)_xu@Fd_>-I!x0ML+gh@Sig`H(K-I>V9H0qk*-xQ`>VVk`u{m>r?uDwlTT}rgN2({f=E_md9pQ-ax&2XCuLHINiH?DazHB3`uL!8U9PQ}YsE**G?#5Ql#AdYIqOJdaYyRhh2fDc4b0uzO<4Ro>JpuNMHG|(y|1kPCUs{p(63j$<<N@CDF?xZ5`ANM`Y|aX^ale!i@HQazfzSJi{>?Okv9n^&Y=rYhxKXW8&KSKLC~lM!kv^ZHUY<wc7bPG-DZhm8P4fMUr!*Xi?mIH+6PldsA@*o{x`wnB7khx$3k*t@#+sECF5D-d;yB168)Mfq#w$*;Ci^n@H2oW9ebjOVd52q59}R2JhsUfxcVV%OTI1Rm8dW-tVTw+GBoLqTm8bPYO}2&#pR$qeoF(())j|a)}YajC@a3tUNb<B<-H(;GPe(pkES81a|Yd<t5J$QN!sfgG=|4D;#3JgIxs<sl+%};gU+5H_+b=ah{L5p<wBSQjyD;49|XN%|AxWWP&qKHIqg#@S}T!qpW*xsPYdRwmuaLZe6CR1I8`~~$G4FNW98Y!_R`G$Co1vWmG}S<#fp9k8D{lO%22zq($N^C498SJME2RsS@uhOBA3f*C_E3HRgFaT_6F5<VL{u}4lfDr6&;~hH?1@?Oz#9$iHgh-(Un{LW(f|XX177Uv)e`n&=(+Jcf`P9O?p@7n)gqtLqMIJPF0el_MPT$TSm}D^e3scO9dOOhO2J_Io|D-f*FNgt0I962rF7n&SPHBV;ll#^Mq%cqd4Zb^+M|9yy47zu%j~8@0pDi+k$-3Xn>;+RGCUURI6oICzBu9uY3Ha;98Fd%;7PpIiG<5&<<cQjELGEhSU4zvyWWz7i1l?615?#%XVxUTs*bBV0JCFY|St+FPAlXiN!wi{G{VE#&Vh+m_h1ZO6JVCHJ_6R%-Vfz7?c|8T9(i2^)SMcpgkLMWsj+njN`rPt1qNc`Ighr!+y_WV*AKeIFBi3GV|jCMe~>rTx3)WkjZa1m?8pX;$4W?G8J2|K_Rz&7j6UaN*vBTQk;fBCJrXdW<0GdLMadJ9|ag2nnQ6E@VBH8&Bv(f`e=5u+^C?i6Gp#ab@hrJqFG2z1qx49Bo)N~fWBhqj=rW-Q}c}DhX%Ud<++6JUIu)|nIy55OEp~OaK`%)*;~ueI0dL&BTzIoS-~t>na-8rN(A-y>D9LR%+K=*WYp_PsOsGhXaW?ZQ(N!bvWP9`K+ZSXzUk2|dTf$+;-kke3oYWPs3W@Rfh5Ox&6cke>USnNWpw!eq(#USEB(K^*8?O4n5z4&I1_*7s1~L%^ZfAGQ@l;Wk^~Ij5}EhRF?kZ?K?~{ofwRJ_qcpK*hP9d?w=xzuODU-}gpRtHY4XuP?)##9@|uTn_-6=c%T&mTCRR|QpGn-wtkIba5Qs338K_h~7Gc?T7s@KyHkb=~7m;pfE0f=?O53+e?wi)P+Sg0D(x^IHWnf&LO-thf1v0$P$J^^2bWIt<b0ev%#KVSl9m_iLm%B#}GE)K4N|D8TD%d?E#)k)c_q@bVsd$aB-l`Gln)LsQnDWTR!F3`(M^Y9bGzv;kAS%5b&Arg0XN$6HnHGuU(NjMnwP^CkuQaJ@Yg93J<$|J#YGm=l$_pUP9n{9XScOq5I!rmj$D{J`V0UG73hi2%ZH}Eh%Z`)thWD)FKiIyXZ;IkhM;4Yct4J8xDGFmn7JtrqwnyScpK^1KCz)*C7Lf&?RH9Xa)gl63H+Jm9K8p_|oE0ue6uA;KA2O!U)Csu)KJge2#B4bAP0%)K^PUv6HDbJEQgKR>89s2LH9A~W>m8BcY2i0vgnSY`UUx~cZIohFZ2fIc(yi9jNW>i+1!LtfyJ2LI*{p@@$5{bofXow*BkwZet~&WTgDkR3l)pkA$mT*R&G#s@0GerNUld3Cydhk>dO=df_1uqW<d~KCM*FlkD1~%zi=1KJ#A!Ft=M*G3{w`J5xj&p-&2quJMt9<pEnmGF#0JBKu}2Pc^y4@Z18K!rGt=>vWypEZunM#z*c)B&3;k+HPWxkYzXH{vxUU;g_>R{+IK~j28hN(e{&seu-T0>ji1Hi?gYZz(sSh;?yqeOjVHuTG$!5k+AkVc<IT)5T_>lB2KEjn{2$gFqu{niNfE05-WM0A{se!<!dL#WKl{Q%9RA1V)g<r=db4i#PA^@VI{u@-O8Mr4W^=7_^0QxXyjE;E0+js)1k<0p)yUX+3Jm|otnGQS9UaIHsr4r_dEEg1yQ*7l3UE3?dtNN*nx)W{J2nwM%Z>>6r7qX~kNB3A%%Wt+9i)wL>$gBL)Xe_)Li$pIF4q=uDq@pTTj<u*h1SKu1-HOWv6ckmoK-a7R+%8#EchaKDMj)jIEsq3yOE|Ie3F0r1M>Rkay~ln%96RW!#;zIF1C^tSoJVO@Q=zZgR1*~=m?O%OTjT0Dr&_0U&ls5Z?bf8~wjDEa|6R90_<<_`?8=tJTNyr*G+Ef23X?6^LnOr@#g#yl+QC2)7p*>SPaFklRdw-tDk&u!vSFBtzV>{gBJq_ScWO$-8VXjV`D|3&Hj9#=?3P*bRt9tn95~J7sHDUMb^HxhRh(ubd!<1pbRkj>5XxzdcG@K*;rKm``}KDFSdg*}dn+Q-Lp4&=RTeQ(PI(JO2rQBSHDj+$YP-$P>DsFN>-YK0f;uG$PTgPpGjb0g*O#vW+`c!XA}s@`85pdTi4)xFdd=wo;m79}kJx=i+T2zJJ^^>|pA#4n@#~&I_=w-`hIuP_fq8Z2!y`KvK%T}D&5(#3vtd=Wj6_H%!@qna?0FUPk;(??5=16`LETAheqLMQwp07szvU_JdRx>*z%5lvWWQHOK?%%^I@M>_vLM%5fT&~6nsudxB_;Dc_dn>o1xILF?Y<&HA19t*4_k{dt;5KGeO%u9(br~`&JM_-lmP_Ul1RBnR8^r(RpsZp&?i2*J~x+DPAk`re}P$V2R!e5U|?3;KLwpQkK+WABg-Va!wjj;#}^_`>7*kc11#U@lD)kzJz5xjR3u5_i5LVfSV-IdI!7(?X`dN*fSkrV!fE@oP&Fgdxbo?98C2n+q|WZ7CUsHHN#Osdo^<l`2^YbV5VuJ3c8r&oR88`(td*h=TfbQxXM5Ydiz7?zBISk7=tu|pI48p@JmuW+^o<Bl?)gA?-5fG$sKYkSi|K&uuY#eBMQ_EUWUf%^tz?@BfN*q37+ZprHUMX=hOyD0NmO(@P<c-y$IkN>Sq=(Ze$~&0x8T#rwC>7|6)52S-%#!0`1?YWk_co_+c1?|w30N)k@BIw{x$<4b)n(DoniW{&rLP@3pGH=`ty;>gU853%>H~tp#+4Ji(_m1v}-)+vPS0pF_3K~H>sq@ah{LObJJrirNl__VI>4eo#Lh056JW%xm$ksDr*?~LXCQ!0Y$jW;xIw#QmmwS$dGX_0k$U3^YI#;fgqfb)5??z1hB02`4r6$C8p41ki}RwC*g%km(`GBd}2))HKbF^Bm?IqoJXt|guc7%Ccf^WVM)XzTO`;CLt-rE-Xo7P)cy+9k-x6A8Yli^<B6bynbg`=G6Bt@j|03Pgy<+jebWMC<PB0Ajgf~~0;p#>hMj?Z!ddGS&iWwGI@V6?_o5F1-P@<96n!zzb_)tJS{P_G2-`I{wrna^!UkRYU!9P^YP-3*MDu?zX>CHi{VOnbH7#dPD5s^$+Jb7gmUB6nHsjvCE+X_=-;MKX0;4^y_!JFlL-z6|$CwfY-4!F*0Ua^2x7}s-$$3AOgb;~FCPPM4mp(xf)v1#>oZ6W5WtO)-3MQZh1M**=?FK-g5{Pr(iNx|_d$)zOp8k^SXVC4CI89X;j;WpEpo7N4sOuRX@=mFGFjDIK`2XKnKqn9kP3sS~8c-m`^qWxmHtuR!oCq?p3*lB_>|+qC(pZSOs47pJpooa=q;v-qMK{(<=n)~xwp!e-L*nGZ8d3*$``~1;ORN>xSIXJdB==>mmO1TA;)sdT)YLr~>sV)gV!)b;*LEo)saBesdoGWP3o_?Hen)m8EK>c*urPxjnw&Ji%g@-x*R6I@X3hV+qiD)B>_MVdbVWsDEciE=cg0l*-<cb|VA)0mgMtTKeF^*HGkXsUtWRIRhk$Vfw;I*dEcA{d-NhDv3{dbvnb-^Hyz`X&OLz*h_HbW)4lp}NI8gE<5~8;L%;-!(*d`u~3U*ZdXq+%n(Lhy`3MMJH4c`m~6TJv~^!U>7Ly<nXLC4j8?|Y)3H!#v+1>eFZfe=hgAZ4T!mT>po9rP|rSF1eZmROTW&kK6pck5`~&@D^Q7tU#7iA8eV(#Dc!C64-FKY}({0tsDO+-+**Ny4Q==|wZ<=DCS`;UU}$TM_VI0!21l-Z4I*Bc58Pwg*sbLJB4*Mrn)M>x6qVzSkcNL3Fao-X((8TvCWZyhJu);NK+Or9gbNs{`$fXh$8bHn7GL!CppJ9#*{W(Y$dSIaDmlfRF%}Dmf6aUhO^o;6FN-vE&feN-GdgDMD}DF?5pj&a(tBXM7j`s|oe8o;h5ly6DF0RqOj$|DZ_@C0Vf=10B0v06r7SW%v-Zu8P1qEn+UJuy6`%P*%ycJpM6<U2zv$V`B?!?}#@mG=Y<cs!tV45}z#tB(ZyDjb;Lm_5ccQQ((ph>f~q}IgA{wm>!usvVy5ud*-muIy_J0>U@7upijrHsHvww7qD*zGc?DPRf`7w^2ZiSV6tN_q<eg%t*=u49$f`IgH0<1(y1ldoqd`eh4^p&0fbs|;(b}*3j`orW?>vL)?tMWaT&HfNw5e?kQ73vA5?ODCfwa+-Fatr0Y{K$*;=?@G!n84Ly`K|8>Lu1-`60~+t5ei+Gr<&?)9`rJ<m<G0Xs86l9eM_h(69hYDosohvOc$<)R6-Gp%Gi8kD?a&nFmFus!BLImMWoKVgzBmGff^Bo$vna6;}iTIvztDTtm4PQr7Pq}3+r<cL?K>{!d!_>LYOy*8liAMF{u26z#+Z^NzDlK6p*y7xBX7y2yg)`L`ue3kp*6TD)Xq{El4iN~V~1K>lctc^^HW5)Hs;R^V?5BhJL*7T>kSQL3GQ|L%&veNPZI+uQ-Jw@g{JJ(`vwUhN}4B&`}yP=~lEvVCWKZ28$b2#uOhC>;2vh%r%k&-8ey2z7Av4EqH>mcsMp%|QX@%n`dP>u#Dor<oynGmqH_%BjJo3JOh0B<b}7Rb#ug<X=5?kgJ4Meg}4<r_h~1R~2_GQa?9gh^sbA04fcO4C0rc|G(y>L$wrlj~gw2<rw`dB~bSz9M$P5cc4+^p~Q{Ej8Mtg$>(Ba({xWfpk^IN;!!lYawM}wHC1JXmzSeWDv-_8GnP8zx?zFx-<d&ksOZhv);{LLzg#~>eukoT~DS%F52WG1CdzdavA7LLA@%ZBj*;&BFqV>3o6?(SjCB4)_*!+sDV5Kj4KdAY%q22Eh^^q?t$ANrV`^CYu?wIz}JCtrhF4>jDDWE)R=)&Q+n?@!dJ4}HFI`tU3q+lLHc*b429G=DBu&fkEi})Nwlc(LmiG#X9}A0k}u5)*B@&4e@3BNzNd!raY>^6Qb&jpsx8u9M<Q`i9yD{-xiG~y?nk*MggZ1moHT?dVtIerfg%J5P`FB1+Y|?M#%qvnWp60rhhnxfaaSy(58q*?0u+q8Y_@DQLb_0gM*py2t*h?gC1yJtQ;rjUlF*OQlzOq>pqT7tm9>^H3!wz5mbc3#n&dmYXUV!Wum?%rTux`|pWbeSUK_5|lJDi3z2*{k3~%^56$*VYRhezR$TLRz*&M@CS|IgE2}b{!$Bla57QaQjby17jRXS#HZcXh%tj!Ak^y^#3?rR1hkoyZYP-o|lN2hVWbOF)pLgv*BkB-ji7#E!pA)hc4Iz;Hs5yU$UG0%*=y{J#xJXw^A+9Re-2j0U%-IEq#cxa^J`Kr^}!f(Vix95EV=b_9T+t)P3qFd4&6$ynyeAt=AWp%(2-*|oj&^Ls@$(H&xw^09mYW3V8SKghIx2=X5o^Cqvzl3)Q$l!?iJb9c`&XHFmf4%AY9|P-(ayb3w;IxN5j}=(roGs00Z)GtNpawV?xJ288{ig!S`z84hiBk?|qI{1;y64wl=lDBFR1$zkr{ADL0Ukj<8aiwYE@ET+Lqfap1mzi9iTS5<Y=QRfZr4InN@P_^87OybX)OF3U;l>16BWS-NmKE(GvWzkMXsiIuy3I0Vw<gWvPJCF6#U8}30ox%krfq(86u)%g`=KkTP0{Cf~e^Y?8eFAhga2G2+XjfvR#lBgeaiGcy+wrzY(2Yhqk5l2q<#%M{?+b=fxSvvV`1&xBZDAavObC4ys{21jIO$157nx$rN1HjKgB8*tit}J`@?Vb9oMgx9sC*X@EnRc+Ur1(q)`;?zX?|kMemDPhu&JiHLL+C4MHKY14U3M8l2aZh>u((AxHoJK>Sz1K-I4fC5Dp@ORG;Q*TM~fXHEUlB|s&4`s$XevezuMw+mo#J7g}K_p$s8gTD6vrQr<&D4w<pWvtpVb3<@wNA#aN9PhB$B^=YV0h+Ca}9WI>3WapkPvyYkmvtN)w)eQ46BFb(BRS}j#--bOfg3|v2oHd#YbjHz>CjppSU;SVO!_!WcLx%{GEuDCED`bJq`_DnYN|J8~z9e4yqwv9hS3Xh|{eiq=`407u<34uN@1u(<w9Rj3#DHU9Et<d1~PJHop%=a!iIiTsckmb;PN)LIg`;E?_?EfrcT^5f<kwOa8d^!mths)vyD{5*|zlg}A4#>$CZ=%7&ujcl1b$#HR~_K*BZxMVv9##BW-iQUMVgFs^uwsd%VC_~3vS@tGZIcM~Qu1Bik5Bi43W*c@ylehdyjDRdQLNd8dFYQ{19!h-E^%#O(q5JzN=!k)B|jfIJ>$Q<*Tp^iqrFf2F^r4tVeh<jn1A%~2{jD5WPxC$X0pnAgb!KG5iZ73a$Jre)Bg5cc6{b>(sS~F`95HI=Yoi+!sk>-z`ARXp{B|IhtIUBy6g3gf)8FIL;VB7GBgn?r^7*-0$b9^d1wg46wBCKhduh<A2Q@75bq&HxUKqeRt*D|t>R}2Q)QaZ;(s@`WF1Dp*3MAKPWb~ak>zV4E%nFjoAYcHH#f1dV>myx6Ol13Q6%?JF`_5!pRa;%J8(?G>r<v2BS-#=A9?feqnAz>Xe+cEmDRWhG>+xm`tu)SMCvBjQyfq@0fEwb2i_V=*!Z2W0EuUNOZ@j|`q-5%T;)8(e?tX8Lwd@5)Oz`;UkA?3iJ5Xc4OBK19Lm|5T<5yd-Dpw+n+6F!WX1&qhO;bAPg^~X{FwPxx;%grFkeXxK2{Pa$X*!<O1;Q00-=#4=vVU44{^It~IHg9Dmo%fa*gun_kF5VKcyODte_NH#RVyUsY(Zg9qeHr_$OJW&IsA9&83*LE<3|x{-Wt;-N3Th7!{h?$=KJM6AVWb8@!Its?zXyDZdYHv>vRzyk?@0?)BG}+*Wfs!ODo}(8!GmKyO?m{lBSZ)Elur|<oKJv^TqI)0^mm&9WQF-Nm@HbN*%i<Akh<4sJzapH#;~73W0q$#+X!*aO?IzoBWUVNGdA<vb5H=v<J!(XfV!|=djJg-mG;-l%oReTRX_5kU#1`LlR?-oHSu~B%*1oC(@;h5Bg{P7wkD)&<Fp!=e0Mr|`6Mo|K34?butwwI-WQ$3rv=MON}M}eN(APbMb0R7EVllh(-}To#W9qNOA^56%tol2XpV|i1I5aL9@fm+X>fdof$_Mtv<4Gm{eovePzDKK94HzSlk{6tiX0E6FmA7i+j~y_YT4{tpCQRY+*+Dw8bW`E8JNC+{xP2)_3Fb~8c{YHazg+?W3!dJ!k$mr3(*i|h=$pDs<UtEL>LImI5Q1}NrE_b(MdIwWEI(c^Iz0C8Z)sHTgX&#c0nLtmWIG2Jnl0}A2tI*fl%iffit{ZG7WGX6IEd1EO=9OMf~E>ZkM!@M4hPspwpr5c>QmHl?)`%bmZKwLXAFN4q92>97J)!^#9XW9<}%@&$U92aAB>vK63h*uq+`aF|HlDy+FdXgqR15ztw~n|5Z_3#Ua}5y?pfloUMQ`7PGgj1de2qv!mbAU2~vbxHn1;2Q+&Lmt2b*{<L~ozif|FG7JBpZ4IR}qKmw;1=v|zTN6;$j3iN5rl-Ppt)(;5^R(9*c#=G*p-d#h*A^x+RJk3MR&%<bR+mk$-6Jsk52s6#NnLT3S!F#_R<Co6d{P1L!SEcns-dZl4JwWUMJr9tPaTjCV?wtB<Q4%6DL_1HP=C9HP5o|RjpZth?hn75mu_Hj41C6$(SK~EyBR8O!tSmt8Ul}2$r6P_fM$gR>f6&f7frFvhfLr@^8P92sq}l~6`IU4ls09e_E0yA@4Z?;y$1E5o+lh2L~F`Phr59y-bfeJq};+Pirv&ltw4-V*<=Vk#Cher20|C2px<BN=7dsHGOYCp<|0PX{oIW}p-e4+BoXiHsgMkczABD%08`>npE1cAZdjv}?05`=X~(a`i=Wv7NyDt<>^$VM8HX3CrrjYR7vpY+>?YH~&sk0*RI@jZeUQ~%$NvX2a}H~Y-l82dr<}TPxw1(U&pyX#Q8~t<a^1iA_UO%Cmy9~d?<bQ15BZVQ<wFl%Prxmn+?b$>Ql$YRK>|g_=^N+{{SXza^Xd(|%3+j14p3O@Lt!6}ccxg)Qe;UHTI>#9P7G4FqP9=lxHo2KYxaX*^}Jrj!|osEvl{_gK;qud(g2jaf6!)nB+ZfS3B9XsHFt{Irv9zD{xG|q!xLX7<*Wgl($(sKm1)l8xTX58YJh^Y@zt$Ei;ySr`4Rg*UsokIo4`nO4mdyl=jY|HpQ}$JI9E$txjGTFQfGW!igjXts`i|?5}2ecwZy(2Z_NI(`*hJ`sBUh8Pd}o#Z|vJ<RX?Sw!2Q$WSv*ysG!YAV4f??vaR7DX9b|~@&Bmx*oOx+q8M@?Yu<z(#+t|7f;#noHTi}?h)wp&WWk(1>dsp?EP(61oE?-+Gk5;(sfeb;A9hrjI?Dh5mgh*{}cW{iHRm_Q+^iuH{d2wxuAHW?dk#*kt&cW2QU?T1<acZq1Svkc?<Pe|`iT@}|7!-1j`=X`s+$Ivu-NMwNrQVt1I2UDu!@CHdEA)~?uF4jkOWE2%L1RW8cGzW;5c8KlQ*w9jm7a>#Txj%sP8U}o!*^4~<Vdou4O{F4JN6qWdD~2X>LTUmfSG6u2T+8r$OCAI_|)PHZubRK3@AD$2!tM3J|lty7Ut_p7F>QJG{}rnaSe&&LWOPKY)s)`v7*(;Q6LIxQYih5SeX#^*(c!RJhC`!Dv^}%BNHJ~ff{UBQSXNG%#wJlj2b@)77#+kdM`Gd3T&$7<kH{v+n@JDYl9*x7+65{=f(MUrvPW{@!SOLLO~0-SC3r+=j&T+Vv=+#4hsxB-}mUVKP`9Dkn>4*aKCf7X?h9&JD8{mYr*aNn}TnFwk0p3W?(Xggm~Zne@nyFoQC^_Co3e{4mWrBXt@~vsLEL-t4dBu1JiW1us(_<2+td3i0z{|r6^&8WajzvFl2qU2wFlz6AF7H9@QM;_28~i#z0A9zVtwt)JN=1yw0xL@{8qAJ49x=N%wyowGR$BFz@26cdXRMNSz)k)RhkIm3&^Q*qPv#Q+Og#qlAXL8K)0TC;GWii)sy2otK*y4mCP#5EL%_&bsPb4Jx-)8b;Dd6~;R3N=+1YV!bBqrQK`mKc4k-Kvsi<hYGX71Uf1To)5#5-<Z`4Ii?4d$Ag;O(vXLTQh!tzgeu?NPKu6?TzX!Ue|gif0A7hrQav6fVaNEHR8^YTqK5c8qzaGMmEge-Bfd+wU&*Xwul$iD5k!ONnLdhsFOWN~>Ku~d0&cLjY*hj1(bzNJ3bLJd*p=61I-<D{R<<QFe^16Gv(pjFlF7!t&^uFAd6?%(;jq%~Xme~29MLCPpZexjxa%iJK%f%tm#8_9YhH^-Al)%EMhT?2((-zK`V{LZ*pC=`fbZ-<C%D}ZL;yrRQj3+|OO>Br5b^-+n&XaQxayub^H)wFFd07s7o+ByL|uZ|Bq5FHxaCH~j<~fvKf9p$unsHEtw7PqzZ!O9+)hNo7_P<m<o0&G@2_w5CXe~3?gwrP5b`E+uJ@vn5>nv0&UlZ*bJhas?Xlwl7RD<pWuhpY5~#T5%@coEq#8-;Gd+5RRX;tKG#>5^cjiEDYbb5IXdG`{=S*<Y^l~G$YKG9gx6WZBTit;1f6RwmhT~yeoiZ^av^Qp7kr&gW>`M~lW|ysm9Y1J2WpNl1=(}a2)zKD;PI?mwA(eol_`T9mj}ubAjbH(UA8}-n9+|s4*vm~HG}tm@Q_VIeATAXI9sMznnlNRVF@}S4UEZv~$fM~|dKPb6?86S^)~sf!=5sd5!p>Efo~E-#u_Q}fTlNSIJB0QNYXKdy3iH`MroGZO2QR*+PJHESY+#W{YjtG@Vi_6tUHmeVzQ1wq+%ghx6x=_$)O@THsB_tN7Aysh23lHEx<qQ3&xbHBuOflq0m=}pG*I9<+Sd}z)&fSY6@wb56_4y?e*k~-W3w6Cb#ld>Wy`#=st{1T5M%H_RVfL(XEz<tKR2&{rLNpvUTVq}$dtDi;RGCnAfXvm)#}_$%A4QYUp*twq%7--VXo8<`z5Ci;Dv67xmC(}je^GGK1F*%nG5sliatJIQ-TZsvg_um$`3B``#}`-2$NTscaXaK^MxxsVBo`9`7&dFv@Xw2Ch>#P*RPTFeQ}&3pBVg$8mP%&bsWLN_%Men!d92AhnAcA0AU$S>S$lMzRQsblr5PODk?~Ny^T2uM_C^OgXy>Xk83$dr3_|WB{#9#%qiQ}v#U<GzIx9}DxCEoOg%ATN1`AcVJ+4@Oa+P=6QYQ^g?_ip94~!u*9Yf_>*h-qe$R8v*RUsUZDb-dCe?cYUIl=V{k)}<)>B7-A$tCtQ{C|EhU2P{ZsDpPwM2dBUJ^My8k5GOiZ5jD_uE4(7KB2QW%|(Bkf^1cEyvoBae3lXx#Sa01j2MB9G7I-WY{}{8cA#u)=?!e$wF(7IB>Dcq7KmMH3HA&BhGVl_jKZ#6422wP4|5;5)2yP$|aH<qgBbLo>D+4nuGvQC7QL;Cv^(2HWLeqS>G@)dn&Gex?UGwjzx#v43FZa*#*)9J3CvF7{sydF#jzkBx^Jb@VlIhOP{re6a%Q+cuFChZU<DZ>QfB6%n_A}D7U4XOd>oT!P13SI1n*g7Vm+H5m|-AD<PnTOzb;J($kyWchM$~BfW~pimGXU%r!7OAN;ZVV2Mt%HcrRS;Y;9f!o#>++DdEf7LFZ)TK?$L`mP}&lSZFt{{Fe%gc|CxF>`!GI_&<%*3oa$d@z(-?n*+0M9e(bml=+MTd?e7eRx4*+N;I9kScr{YDJD9MCoD>W!t2I@suK}2Ms}C#AX+0LX1Kq$M9gqQ{2Qv59u9l)=7}}B>%M<RtBFCfUDLzHK08`IQ}c;DFSMmg31mvf|JwGAb~0cJc|!jDHEu&M?6Gf!zWNRMjRH!G>0L1!);R#1)viY%%>0eL($bvMY>EY)NNIxX-qLjTd|+1<BocnU;dWVrb<pWjr#D>zMHDw%sX2jcQYwH5N&G(^9T;!XC=n6Jkf}}@<KyOCt%14LJNFAR-73Cv_tT`GgOK&&Pcuvpmc6hC<$3E1i$1pFAaT9(23|Nr0XKz&Vx#I1#+v_;NPk$h7Su?U9<i-GrfKy)X60r2g61)UcA#MG2*+?o~ZOjQ_N4k+(&NeW{bucYBm)Ymi|uGzrXl8^1xk;Y6Qlp7}P9q+ax@Iq{mO$2!1@~{9yc~p$GS%?e;*OB^DqI!#7Lk4#3Ut$5i|#nt<R2J4UJ@BCyF}H@T)4F2R4R?2)#+i;pyvh8GM+;9=UxG(G4=?ww>hP27N?Al7H)sje4dPSst9ua6ptc{w+_X)=tUKTVoWZd8TwhaY|y`}<5QgmLEqN`kGN^L$$4D>aM?Q|t_DU1INd;Rlhy*!+$xGZ`w)4vyAN>_qrOj-um8Mw#QuIM$u3OmkioSZoe#!cu*5;ft{Uiv(-yDo+h)7nYHoM|l*s1^j8WPqI`{D+vULfFD&{|DlKlWHCxR(po;O%4*Vn)=gxM-<h>Qn*-1@c`ud-mj?aVrkVL8(ts)^-=+-_fDcHQ8f)wP_AR<&q1FvF+t#g2n(B4Xh468k$=D;xyR<zAqfcr(vV@!H!E_z4^kC@%pT(1)5C*eMIvzltA-YNd4^xvk!Ix^~g2R1G2iSNH%)uuk{P_6~gEJ}CS)shk1%eu9C4vgps4Oc%jI@^-f{5&vYNf4G{DBG~1o1;AxSxY98CtVtP0LdI=Sr)fOcFvbunOAf)G~7xHh7k)-T7I2tQYGHUu{o+3t<qucha~qqK4|}Y6GUA*lK3h^v7X|y<*6fG&U^>>(;Ol01f+Xk#2s-@!bsNzC~8LO63B4fWi^Z$fReKEgx5D8U4&tQ-kS_`gRqE?%hb0Msfk7UicigT3sH9!k(W^{@xc#=PtQ1w<2Ep^MpIbr97aMofa%WXRmlo!-UB!3a)%-Ne(+{2jnRGZfX*hrc9W{QA+NV$5p;6w!+(xLOhN8CLkXyG<6{SjpF<T`BlG$L3iPpH@St!VmEbsPD7j-qA4)?gTb);1gueP?J;bzsF<7<W0PdP=jCopqj^*Nv^DlQgUN(rMf{^j<ft-KgmxZ#HG1LHZ`~$lc2b<0Uxu*AkJ<F;%Kkz&VQS4L8<mxTL-*(PKueuLBz7sdPMXThDeh@o<}lW*bq*K=HDynV09`;1QKl^CDI3)58VguM+k?Z7gW9=LUEZqUAdHZ&jYqbzoa~Q;gdS-uBy*C**Fj=zs`6daw>C)Q0$_X+=mio{?Jx~`Lbf$)w<}|vT)Sk=^i|sWw{m{exo7}1;w=J{S*-54=5h-yMNEXrx`!C9ClpIjs&qf3KtFfp3qEro0XrczSjbbM&nj`kX<ZW<!;-6`gQ+_NP)ZrH1bLPLjqLv}`IH<9PHj&ni7t)CQbPQFwGz*Oz+IH$OmvB?OuFDN39jYv^=t~rwg)KazyW^7bq7SW4(uJ9ffzbx^Rqg8cOISbL655KzNjBH41!VHaH3!7%0JNAHB}7}%XmfyiRdDF#9X8wD=|85t6ml|y7I-WOWTbj+rwkPl^B$tm9iO9DEEOUM+sIN(ol{cjN}*Q_Ub-{IAclvRrvTuKFv|-#L5KuL{N1U+`Js;!u(IwL2ls{EY_<jgDg3Y|7*cy0iq#Ko@1#QD_?5n;O}S&!Jv*wp}9nX94>VA<_|t!9`&dV!fIk7i%4m%g(L+<9@&-PvDEid3$SNYRAQsE93ey@)zD=v0H}*zPxg}EPF=+iVtYw&?0>^DvsmB64b{^x{Y6FA;x4&Spd?$wLSko?*gzn5l@Oy-kPcU1wXj5EDMb4HiXwMatHg+oIiBWI6pz_IMSjIl&=yzRd(-vs%CSUnTziyeE_IrSw-A&%|Hl1@A&>(W(?A^g!ojYlFeA^vY29I?MHhkh+2(QvDrkw63DV0zvt`|TSe3=}_))S(Cce&_FzAv6GlKwoN2<tx`v!v|?VQx)S3oRhTbt9Q)~pl(r7gb8K}%<)<DcY4Gx{APDcESO)G8QtbFY=^F)eBvvOe+K^#ne8A*EOkU4;rc^Y)B_Acn?1IA=r7@gSSdfvXViu#{l~&49;nw2iQ!e-s4c`}k)CP^a5rHbZDl0Iu^X^6T)V<&-jTveU3=Do2e`Yw_OyzgAGrP#9Dq-V@u0#2KIm1bOu(ejPaSYlsv0S(+ILt3ZKGY8^PSIf*>-I?>xRxD|)whC5Lm)q0ls&~&_re+~vf?-pc!rcug_{(qNt>OAs@<cIX*Px{ggpHi%b5hcn)vV-4Aedj0U&L|?sMvY<2zEH&?0+^4(50dzr8SGMBkxL5-n73e+)AMN19MtJ1w>-C}k7p$&2hMkn%gf0R>>oioQQ0Q!bl`2-zfIJf9ON|LCYI)Ktn@Y!VG=(Vxw#951l@D0RG8#0o(8U2O!88m#6j*dzR0*!ZMo2<x{k>vAiPayC-*GwTP?(-?*cJzAP)_2x_FwaczCEO8@hfZWmav3ZZ%ry%z4&Nl~Ba^7ZeUj?P<sS>D*~4LE-D8$U02B9+GzFphH>eu2B(%wGP3DML>RfY|g4ycPVrJheHsqbVrLwNRF^emO*w$;n5!)xS}d|8M8Z0qmcLqybmpTwo|x%@rwzd(^wdvg!7=0EPPnAO)Hkb462owazot7TD2ZNoO@W`XP!qHKCx;24$kI?=52VR&vj<5Lt714xpgJmz<W)eg^-0xV$wXa2I7c)Bzx%dj#nXmM9Ii<qG4B2frVshx%*y2$F%wrAu^0CgQQgt9g;t&r_T{0yV-cFFw+WoV4Xs0>-QjPzBCefLPGOUBPsPC51Fk?CKu(X(m0)Qx~n<W%cO#uH+ht?RnJ^OX_#F!|IDLfU}Tf!)P;WSK0S)s_caJMe1}OtsGnR?#+{m5zUD3)z0W6j09#GD>SOZ_`~cCcs)K5tXK~{Q^hOWGr$#)6S6qt2BA3afO&SB26SwSXUj&oZ@*8zRshTL$Q;ee5vNTP`T3ZQ9zbR$;&=NrQX}>ZMIs;OMzx@{WjQ>?1Pb)G`!Qt?up1#%<{l1-6Xah4I15oN}+^cM<T3TA&s9dSl9$PgKo>~XQV-Ja>VU4Vos1ief$8tv6zfLkhtV!NHOsWoNpK=brT5q8mXc^4qTQJX!*a9KTY%vV622%C_L1sCCcO)tU$c_o>KSyZ?V|)|u=W;PqP{agRAK{sOvc|{00V_@rQsSWNWE4SJ9iQ>x3X}1aT^z>E#P6rXy=Sth?gBo3$T?t!94H)I_f+0S)75o1A8qO8up-9@adhDd%uq_E+!cGQ9>%KzuCTBYWn4qHbvBMiBO~g<9wMKR9CD91+iLsK_w{BAxHvD(aZ5BBX|{3uv}vA;p6G!=&y=cKskthK<3Tv|AFW%qsp`rRvY?t&P$7RN3d#FYYGz(ppe5J%D{oo3C`u0d%KQSp;~Q+&&e@6QR?rslQ-o@B;z{Dc?;OyK2S?ml5+wiSSIj`5g9xA4Hoq)26Zl>Trk=p)L(s4xq#;~LPk|RHUYjBQ8oGv@R<Ts#GZA(~%**cj5HrA^>Mp-X{g9xlTarkdJ*9MZ<HB}sWLQ%vlT$2$W&xe&ZFQN0;AAXVZOnRJ`2D#ab3V#(Stj@mJKpR%#<fWe-Vv|iDoYFtY?Mm@nC2A$8uq6N&?YS5V=0&R`X5mYe?OnMe<(QIl(v(bW$|y18QM`C4oyyQ6B_?{XZK75I34yS+K#DRm4lX88EP<>Tc`Q-n*_=@7y2{0eF1bD;--xd+&?aoGyq$`{=QJ;Ez{X=R4117H1r)7h7VG7Rg(@bxsx%wq8pB}CQzuzCK@6OXa-<Ig<Gd@XS{IXDF}$tp+{c6?=|zmP!3N_K*-3LHznLh=|~L>T?{#7$?)AhNcD)rjEjHF)oaGX>0QRdw2Y~_&v{i^!+X1!xSgYx1{canMBH81MEZ$1l8sR^osn}kAd|%yF(uht_9H@{rN`ufAxwo!hlgJ?YlzG=Wqy)A4!92pKJh2v_;q8tC*^={sRqsHCQQGiFc|t$bEjqq`boV6r1WNO9104T35oI+bhJCBxFa0(WREL#15HJ`gu(saw}C0o_jQ@-`A<+JHhvm<LWC65WH0pH(yW>!TBbeiXNuMWXSJpK%`Wv$@n8@3KA1+|QLcj-&mbnpu!{%a#_M_>^k!OB#cb0)gPgTjmjAgl5C?{*?xY%`1R23LNF>Shm2eyp@!3_CzV;WumUl-Tr51?3x*A{-^JZnjeU(7Y`AAF-L}jL0d~FZ|*17XN9{;PQw{n$VhS0n*L0ELy?<?pGF1`qo?@Y3;O*zX5=4*b3?Tu&AoFvoJHN5}<7leGImCgLK_1@zQj0_VaCu(Vv(?WgoO4SEC+t=p3EVYri`ZG_1-i5EF@rG4hMcg8{Z&&ll08nw)FoePAu*+*AqJ8M=grF^wZ7Xf?Z~#R>-yI2cw2-hlvG}PKNLW2{?p+iINn8#xU7kuyDE5o=3U0?Fi8r|Po$SqpTf)*`Qsqr$3xdFcjlUAyZG~AuShco@|F3$pDh|Rl6fCKzWg%yIUuL<brmUBE>!NriOtdJoLB{We|K=XA^8~~IS9buH+X8mv65NbD@7SuC7Um~KRD+*>B@M;mHqitSVjJ(15)6*2#67B)s(61`76%9EXpPe*r`qUOu=>wC^p$+a*wvdyYB6soWbLXm4=BXW7ls{2-0K<{knJ|L8WyX28X>P4k!^SjZ$xb<Bpe;92r@+t>>VDlRBmJds{kYCbvM-D5^)Q4{t^2s)ZMLyA5mVHLdQIQzjfr`1XX?Ou)>e)$d!0i17+COQDoE43z6R{|3eXK1H@HwoSPX>In|Hi?)G=6XXw>ID?E^5B4>+-YBB^mL7h}=x%N;kpR*LoNWnH#ON$M5sB^?#-c2Y|{GnaEiFo}fs9805A~7YRYT*6QVA1w8Pxf7`S-5ROxjN%e`l|_M6z=3|g{x4X3PY5>&W)cMusc;aE`x|Tkeu(a!$uc5{Heh>F{yaql$p+#;hjf7Msi^7RQ_IEjsY2XnuR$ma9tAR4IQ%!nP7My1b;?C#+rBmnruYKW0&@qoY77KdoCtT=lDJD(^b#(Ylv-HLhm`jS;Fwif%96R1ZFJP?5|OeM|5D=O)xdv(drivH#@W5afid+aei7Un|n>l#C!ZuNRMcy)OcrmRKtz#e@fteBbcR}Bnyj$q51*zu@u}e;Yg@TtV|&Fi2gT4J&@Wa0e<_veo`RJp@C33G-e<xM+?&uj|yM-L&EG(1~qH#-&mSCO&(nJ`vU??Dy3`&-yCk(5$a9lif2oSVI@ghkm+YQXxWQR{El^Mnt6t!8Z&kQeaiwFttf!UcTAv^jXBo(yuv^SxuLg6kZa<OfoS1OsdTG|gVMBgaXl?#27XQeSE7%a!bf7PTyI+jg%7?i>`A~2%W-NjOGG(*&y-3e8{>e!qX;YK8=zOW-eSF#QY=6tOsUlCDjRCr>=ifoN|O@*itmU(@41f>Sh*VZQ1#ROs&YVeIx}H51MI({JrvJ?HhZW8CK>up@dv%-QyCkE7Xuv-1>spZY;ci$Ka|rE$r$#9!yc;XJ}|=*Y1(bj?3~#}%)5tL1$pkr{lEQ0++m4}J~LADnMP8sgR~B>`Ea>$SE{tP8#8Yxz;i+&F)7+jz9w75sG>iN?`%qN#9iyBwcU8Z9ugZ!x_bbw{?NM-ju@^c!IJ4oaDWka^tO-EAD;i@{y2)?4dfaSz`k+#Mlzs<;A}DnnjaR&<+S@LlK1Ryud8J3HQ9j@*kvERk9nb0m()-y?bl6cgb~MDP;8y31QO}m@o8h}b0`q!hWbe8oZAHrV}rzeNvvc?rdBn5{~p0Y<XhfMNsH=O;WbzAX1!VkU53Vu4mQ$eS9Iqf^UE#@{Ux~a)zU!!9%4R$4f-dLw+>};PIsXjWQ`jagCo+$qqa<4WK_VH$UvD%@<+CwQYxvanouwVG+-b%4acK<u^$|JeoKV-gPv-7?1)XJS9^!P`i^M?^%&{8hAAB}&#>#>yQMr9RCNvL-P#MeahC^%k^YntX>i+^^nY^~UL|#2MEL__*+{9d#`qDp4v{5CumQhtZ(lbu?2`(VK=$DPYGIzA>Wql1GFp+B#UY%lv?jqEL$BzX_iQJK883@3{P%$@z6#!yZ$FR3doCg*n-GrkClhwdX?h8FjiSf3`2p`;bz$iqm<(ZEGfTT@QdQFO9cdd=Dk7lcv9<?6vN37_L~UdO;W;$j=6NGVmu-R3jol;!&1AjVEEYn$*Sj$3UYp0%^J;>H*6_;7Xa8kb+;!VPz83y-xsv!!00O!TX)Q}Y5b+a`*EZ!L(|UrHHT!_B)Q3tg&i;{@jXA9Q{}&eTyMLtw3yNJJ{11i>;T3wG9XxJlxViL`>d-K?=i3Bs2sZnF3kqJQybFs@^=Wp8J2U|9{-@X`SIsWm?!rp4mg*uF4FgpkqIH*ggUBcMwjZlFzZq~*HL*UZ5=%i{1pCkmp8bK&*cV*@j+fpNxQ#v6eIZorpSxBr+tiz7G%Aq-8&5!=)k{QjdV>>8p=c#<5!$$TIa^gso8Wbt#g5vrvj#TC7mX2cx}tD_i$%JN6T8M($UkbvcVLs{?(&T2?{fwUIu<Y1`=H}G59yFY6*Xiw33FlEiYn4&Z~SomqZ}WR@WuePAL1`rOwt$oU`OqmD7e(JP$>H|nw`fiKKeo$Iii+hJ3~~A_6YOvU2%uASsE-g!3%Dg**bMPRA7g0QY%BXAhyWH<&KId7I+~tkN|`*E|~RZO$RmZXhjF?8n6Ojr5RZ5IjS*XfgPqvV1qPzh2>C)MHzuc7eXQKIxlHTTcnq$PLptc+ID1Hqv_^52_NC`0TyvQ-~Oyqz3^~?s7g>oo7qpd%FYnj+~Nl}+_oX))PTKvU4zhN?&6590xlpP1xU@)UjfFL71^q<s2p#u8g@dYK~!-^ct3`WQ^QbWo;w|tWTdPh907LaA7H5~NnRL7^nJ*=WiC;)af|D?5soPZUK)2*v8tBs{FNO+KkXW_99Hi=mBW;~RXxm^d9p!8bIrB0(1j@wZvZO<`p;Zr_;Nub5JIpuy^@Q}bI?yV$Yuz2JNh7%fs_hcGSRVkEx%MfNu>sL>;2f0iUTJuo8o)U*@h4J9|~TmcFpqz|FRGTC%zD@B1(%mGnQ4&K0}J<@xg_FMZs8W8=jQ3Gr8k9O5Y!H3cEJvQnL<<)gqObC>;`ykAoDd00g34ks0}GRTXI+TZfaN+z_Y5LYnfR;yrp`QcCYkE5|IHZPO80aZCWR@pqmkniXzNFlUg0>Jbrpq=;xQC^1qQp*xEU&t6)1NrU^EC5S}m-NhE%-emAwQbw>A0?dJ8L68vKFIgCyNuE<z016zsaoldrPX_&t1auwmAX~sSH|z1mSw`^a!pwHv76?BoV{!@d4nn1Ci2&&ZY<Y<oNMHN}Nsv&#d=0I@@0%e(*Rr52A3#d0!`>^6zoM1fh(7669UYdoQCRl!a`M;Zr#!VcPKPY?VprpYzD^rT9sS+!a=OM{A<f_EttR``BMpp+7m=uUG1e|Y0k7D1gd-bsK>0>;)ly|%#DszwX$^hH^qg99<FWz?RJnO=JcH#AnR_W$gz=S4ATeS1^<h7O2m#C}<fq24R)Yk!7gK5lCfGwpB+Egi>IgX-?cA2|FQ}FxQYMbuCo(8c&hNP(^XL&m5!y&0R4-xAPj_$_am-@ks@l?76RN7((y5p*)>4k%{uy*@>wb_Zht810O*8H%eIz<-q%#6#{4}6EO~8WYc`p;88t7gD1QD;q`)(C3f|geI4CHp)`5%{6gm8ieiwY~MYoFf#sEJ!Ix6%<g2YZ&ouWNIiHG8cTsKx&*R!ufsi}J{|gkXagARsfLR2Ya<ace4i(f!vMW8VT;L;g$sF*~&OF|KWr({9fPts2|rZVlF@Oki|Z>$QIGXYcd`?T@8GJo6O2BV~Q@b2%NvDDCLkL~(>`LVf6bM>;ou=s(6h{*Ju@5S(d3JfAyo4A9>rS@MvYLgtw=KodZ{o)6i1^oZIdN#0N&)?enxsBkowvRukVx#dt%ov#SeYkAN@ny6QW8R?}bBUGpw$fs^0F2YV&)YsAla1m=l$!>JrB?J{9&7+g|9Bh^Irn-eahcQ8zJ&z{gi}B|3cAVB`0kGGGjj0!`$kp+9BN>?hgA0w7EDckI-@--K$P9a%Rg#v%h&j84Da5k~6|%`|%VHtJU?!tg%!7`W^D}xJtCGGbLL+6KDuK+BXR|Ejj1kbNgu6KXI@g2*9C^)3jVK5vk%?FH01~Xv4OTgR{0n1!$5j!54^xRD7Zpec4vN>7a-HgxMHgy%S<qz%B)TlNek~?B9}Ivf!j7V|AlJZ0h)wjNQ07CCv!lTIyAz?w(p`Zfql1}q1p=u;4XwOc$in^B9qX!N4*`N$W(%cwZ3~G~n`pJS<7puL92p)~g6;QNTRc?jLtWj;`$@sCs~i$(1UG~}1!gvau06`G{tW}1YPiTD>a-|P;#_aBB!0Az|1%%7hyYVPYR93v7!ac$R#h@~B4HR+DnsEX#@=BHwhkI?L_pb1%OJatF;$s0-iLL-jCHo1Jh+;wZ8%cm;kJP&1bmZ?3cv>+=`RFL11^`BDz6~-fh;HQL6tW|aJycy=St7EC+^3AyGt?f237_dVS&@WyalMobb`4ch>rTOI<%6K6;XzmGIvl|ZOl|fg;<%=^_8Afx3#)MrPl;hqPPGGEX5BK@wdqmc(HyqD+UYoi-u`46QQ>l_=DK3q^aiu;nSB!@2{+1exG`qi?e;Ws$Rh6)97YY)665g=YU)m*SB0*!+eoycbGFG-SL&sx5`cu6xwO>f&X#fFN}?CUhSB@DPib%W=%RT916ig{K^2WxWZ&kS#tKJ=-1pRsP~G-=8zay*K3)fo4E#QM;ME53f;UqX^w@(n@pkxwIT@7YMBe%LWn5`DO;*~{$77ajrVeSvs&bXV3Yw5Kzi499|q6?ZcRRFBYoI}9=K{yLRb{FGNEN2mijV>5Q$OV;yQ;UR@HV(3kzv$2$|@y*S~yxPw5&t!2-sNT_SYROUW7XwpIZsD^eX22})iI8H>PKD~cgPi*2^P%XU&S|0FY8KHQLR0sU^pDsx?ug&ruVy9X_9G!{TZ!wDgFC6p?32fm#}*-tl*0)?*7_j^=z#GZi$nif#q<KY?1=YaJ0)^C`H51#?>_uFFUpl44^G2z*GU~ZO-q`uwrG+hmv3K%$Js#8=FF+%~(5@%i83kF#s;qH>rQ_Jl;@PPuPNn8N(#?;YVjrU8+W9oFmkN3OpH=m(KsnT8V;MiWbkAt2Cav47nnni$TgykAZ*#$EmhKbSy%!^nubzqBp?(UMOGWuY}tN~-jM-NA9IM;5Kf4ub*P&y;n#2LJns{%M0DW0+wc>rHW!^0FtV_z6)UC+_c;sP_!h<Tk+vBd(5V#6cobySxEN0|F~*;7eh57Uh^0YgNO&}C~GG8*tBlul3w%EPNH4gRYxVWKrVstkl^5qMaCYAIMueYn344M{gbH$_CF$`;*K=T1y;PAxB+OWoCnr{$ek3x&U??vwoJXaQ)awbjr4ZwCVm(A<iaaSEU;CJOWIEhQ|Hj&=^AECADy%<Wpy)B+|FrU^$*XoX3Xic>omYnDLRtbbwV?T%ryW`T7H6%iHB$=Tv&k4iMg0)&HtI%T!-bvS>WUTgQ#dEDhKHX1#$aJI<m>Y@m{T1{hbHB|e*AeFwjYhFUsj)Xs`4`W6k9aDw@Y;vgeHwjweZvJHoFBIpo>Rod1ybxN^N0R~R--F-{wL=sqO?jBS|1*Oz(7&R-%C$qzP~yp>3Y73R_KPt%Ftp-*eGAX+U4&_Zy?po#AND3vY~!^J8yfoNkgfbf+XiiSJNGZ4Ar|+R82}}iNYP|XWM}eHQ-#83t66I|Y7!x8S<*Oc7uz%KzkP($p!l>~g5Xu-6}1Zol7w3w^qA9Cxf|LGf$$(Ow7PaadP)R$;u)0IHqoWPzr<ZrDZgn)uri3nmFwU}O>i6rK~Mc-=5x1f0VruZGKEC@JC%58^M@*6pcvMMK|8d8cp(J4b>KM8a_7?)CGQ2N_z1FFg1iif3%6~g+C|g%H&1`BYcb9x4R>A)oai4dkRx1C<MW?%GQ!7EbkU%WoKrc)G6;)m%Yea*EA5T>;6GXd0qwSeOu74^+0N7cZsj7}c)G#lK+Mmy+3Ar@0aMHXY_EG=1dOVH>h-kht?kvrt1gS#-8QL4th}M{sPf<N=rQeV(fLsbsWCS<+}jW9wI#4BEjP7QtfOaRdO(sUbUelIYk+!r)zNTQofZvmB`=0g59TNms;UJaL=&N;-7qd^?mJv<jc3y6^}o?`7KWrayyh-aEh7OHurSTDIHmR!lnkuNqt!tD1{T$RdBD)ik8bMEyv&kD4G1tRG^x2OXpIT38L~wmcY&bq6?IN0@=d2$k9^g?b{L(Bw2h63*%#ZK-JhEkVn71Sw%|U9k=FM=#|ygpKcPJJp1B5~aFlUKeIGvxUoB;yi@-ykbq~(tE|$}AdCl*Ut2w<n+xATR2IaS91R4O(5OT^6(M4*;lsfZs8?1r3O9LAzyjKjkIpv@9%oy}TsJ+90LJq4PY0|Y(PX%UVo%~o?nemIiL`_?3DKY%z*S0CQ9Q1g_%)vH5@`KtJRLEG6*2XS~u60631K&fHDr-g6%8rM}#Q5$*sDqRnc`#KRnWvVVEMaVBx~|mnNE}E4uNzSLQBx$yK<LzbKi`qBhC6LG6r@cx-SVuu6Dt1p-D-odURNyNOhS>--i+rFkHH{iC>4n{v^O>3IWmzT)&@2hGJ<U9L!=p)^0or=9wcG9$rE6i^aP({A9$MeZ*^u^Ir`QCvb|Wsd08cG_*1-e#AH&{2$|CyZc@C>i=3iMPnTpvp<TwNj~T;w5qeLB!z^pc>da?oOuF-?WwD=5@C!;cSJKRj1%sd*@v0#YNhs+`XZNEJ;!89~g}-I^X7fS~#%lwRbwb->P5-USJQU79)C6{P3>n|pI0YQ<1j~<HI}B-njfNXyi5;jt_<5v)29)*;R)Zluq^~UPH7DP!4Slbt^clJEE6t&4(i_PvDVLbbn1&tY#Qv`2>3&g7+peE*DPtt;$9)Ik5i(B@st3Fh578RfoQ+notq4SP!5z2QW1}f4Otj?N89(8eu^h`sIsC{VpddjytC+06Hcu}ao^SZBD9c5JBD^D8?Lf<IQT8_3><l&ZSD028Z@vSgX(q76-?IQv!b(Ko?(ctD%iKt>PEEL9_VRl&?cXLavEyLL2rtXD_9YcWZWjmqC8qv8TD0*0=uW04wbu!a5)$%jBF0&s%4<3Xt=uBTdQJo>cn#FtD6t{92eNjmKw)>JOU6zk+M?EtTd$p3wpE<dlo2O8KQ>jpW$gc39`JA>ajA$GV+d?uqDE134_6NxAt{v7MbH<i8=>WBbj~73nTqS`QY6H5J8f2pcs03XI#<YwcM>AO!u4MvMyfMM+CxCU8cY=#d_V#XL6*!BVltEPLbWf_$U;N;fS^(%#C?ckKIgXR0;s3jQWd$FN&J7mCr$b~v?Px|nWV;dfV+>soP~93oQ|zFkLR3mhk2^+R##QEG-GZH&HT?a7TP`<Ci^eDhMS)u>tHvjWz1DMFXOQo2|W-lQF=za`>!o#NsG@wbGCNl;`d?4Oc!Au*?bv1JayLz#NIBPR1YPOU*tU@AT-49?Z`C~oQO9+OBm$wN9%rqx6hqA8~6Pb0J6wY#P^6%Q>2wO$SJ2+@5jb(dL*<s8_8x@dlahAuMiJ<6GPO!RQ|3RMHTN^Q<-tMxTzMEP{t%-aAcGJ2@Nw#4g)fpFolW2^SFTk{WLF~j*L>^1b2PlAf-8BfkK+PIdxLx792hFj|_|qdkUHhqC1!I<j8Z|g4HqXYIiewI1<V&x-@7fA@g)_{oPZj-dNheL7zB}oJJ8;silM*8Q8~`Gy8OSz*>E~nN}o{yO$3S6Rm(WA_nX!FQ&-8=g^&hxgTZMZ?<3k5X#Y4W5Bk6?g*o?e^Wi1_5BCra02{uwYCUyu+7G+sD;9e)Q0H45YY^WoDKWFDo$odot~@WKLWBRv#REU2vBf?D4hAItgVZ*IeY`m#CvWd9_ysH(j%uog;`NHuVLaKaVBOW=A^Ba1&1@^dVlIAc66jvEdOpTfz-BgZdG9NRQ+xK_?gc1wseOU7@jZ6nJikCZ_)5%qC*E3T};qeEaH`P`C5^GoMnJwDLqNow}K`OOM7T8*zGo5_|mn=t2mi=P3oy`4?&bsm_f_naO}2B?0xXTfbYoAIz9rxgzB%MU@O{!>(7KfX(<+|{?BW%fm8A`A#V>GJne!6xJ7};<ou%%;R4KlafFX`TObSK?OC3d1G6|-ZRGpSw+Y`@1#^SoP{_~L5vPNzJ56tbAaY^o7=93zrrvTpZCf&&J7f~>!<!$}N00c^^whkbjJifF%WBSoz=n7KZ@3(-=m7&sPupVUU81Dv^j0hli$y?bC1;*`O_q|N#e~Sa4{(!#vCfm4j&#-917OSJez1n0?G565Y%VbBW(i>6+&VPKfQRNSCFngM$m)sG-+se?bO0$tS8!$RCXejw1Yk2JMZF>q3odxz)Q>u|zgU<}ZUQnhjYPICi=52-o?&3og5YY0MU5ThH3t_Hb+@#>cJ97tgPItVsx|Y62x~l?;wCr1aH1mdfw`YC;~f%r=267*HJ^QiU53?V+>L{_WPrSo555y+miKYL$z2DHT|T}MWujXFl0I+?=mu+3`K$+ZoT_tmE0HKQTwnnQjDHdGNwLkmOCU7;u*;p%S^#Dtup_Gx{@d_6pZvw)fPn{9|2s9G>}R7<-pZF*Q&;(0w<vH4zG(r|pfVKthY?@oJ^@y)mNNjEI{g11N-jq$P9u5^nOL|`3`wpfFm$-K%7WbkRAU1S-djp3rA(!l$BaOLr2oGQJc<C10EGYuEwV3bMRY=4V2s9)i`Jgc&Bpc}B=d}-KlYd{%Rk?r^nW^Rua+|>jn~#9pV-Zv^FMFaESVaL^=2wJr7$AwTv@y|%|-h@V#~B@6+5_YkOONhOQH2<<?bETQJQ4S#7in_nfLD#*wZIdtY0#|*mV1#EP*Oso<4C$*|ckM%+)J8rA}Mxq?hAtwJm}XJ5GE%S+3pD&nVW}dE2g^MPL9C5h9QpSjE&ss8ZjAD)kd7ly_>`0|O<Iw0Y7dYYBZ1XEQE6lXQzI|EZ>Z*{_){y%)`zbYM5>&0xJ!i!qxC)u*^>&sH9yZgt0E1%Y6dTI$guBxk0b?v~l+*Bgegij0;K!VSiR@Os<dIbmv!R$BH1^rZFi&i+cHce+#Bt?#R4=Q^p3Ey&jH1LSrwo=!VHYJRDg|K5t?t>VjNbZm^w`Yj}yiD`g5dntYy3|CvG*Us9Rt7BaFWTEi$*WlRby)&=I9v;BPXzBR4(maz{-|Ly%)(VDfC_T2gv~$NX%J{qQX~$8uweFt1tNl5noK7^0YZpaP4+>JK00D^9w@QsDOt+PO&5G}#%~{1d#W<ecNqF8hG8h~*GMu~rU*%`#Sl*d_oz0Q@zV?u?BiOq*@4$luz_1CkMZN}rI4zB6SfG=BwmI?5^ed2je|O<L?ffJw|Dr@X;^LgKY~q_ei)jrfb%oWz_jhbBSO2R&_hJK&52&<TZZ(1eV*mgQ3<t%8lDS+&*#g9P;0MG&iI$lqiS3XpBxX2bC=d}K02ly30uTV6?bv4PnUW&+-)R;4)bE}83S!Ty{b-_OqtT+k6Qi@A8T0|Cl4ET#4^hnUHHR6F-?MJ%co6N(qdDrCj=Ghf4+n^`ABVXPwlEm=M#Ao@<Mph0@{4l_#%Egkx93Bj@KPOr75mFq=Q*I8O%6{PlmP-s`AhyY5QvhJKsGSaz&k>sG&xJ#Xi?(3e>g8&E98*(JA$c_p5j{9>nXDb@q=!jEaf9%QUPCuM^nJoxAew|iXDU{B!qh4b!a^x6?>uUpTzFI{xYB|N<CZ+E)=HUPKqUu%0D4`$k2`6JQPB^jCe5q+E9o$<+;-)LeUfC(3x`1(6L1C?41+|b>u#OCN=h4`hhn!9kG5yxJEL$x?|J7qA-guDT<Y8bSTtVGiTmide8Rjp$NR=$bO0bLfDPi#xQj7%f@TR;Ie?xovh@6;U-26xT_g6`ASJ@5(YTG(<PmS?lCJHH#h>d{X0)aC8lXwu6m1+q;Y#bW5Fwpua;@ENjtk!PsSqS;cB`V{x-cAPr<0<6_@w$-{L+RIu=GFN({>NSDqan4n=C+MQvCvK*<nr(5uM`Va;NBXR;*e3zuouB9@?dubAsPHMl^pP&9M7BU@icMPl)Ls~Ewr5yx_dYgIiO2GjJx`jAKql<?uu+x}V<g{Tj+tf`p&X$1m-ko<&vR(m-?S*MiUDyB%7M<0$dOp88bgE5s&nh@6JiibRbgv@LSIM|8xljMR>0XOFNPa$HHzp0Xq)j&(D8V)kly+}hMv*eKm+P9szDV~}`U67N*FwJs^CjWAnNGo-Du6)kS(O!@Gp;Kn{hnxMN!qB>ATw{Up0~S%8@u`)l@3|ra1>{h+$w^P4iutoE9cCGknxb~^O^sSByS-ImG3%8%SyfjzlT2E<$ikgAu4qC+vO``OOH_>sTX`|;fnZj8Auy{Sz)aQI{_5S+0Cg2g#B)}y7)i?@J%DC4eQxM#%)1a+=B#n_^$JV0Ea2BDc-oij^jsE!Iz7##{?Xdtr7gu<qY3hd-I*ESG|T&Jn6ehB$;sc0GHH)WQ>P}CvA3x)hACFJ?^Eo2N<lC-c++klIr4axN)&Oj5$F47oQo_g?<MC+kRen2e>Nmy$h9-2PnB~hjY|+aH6!X07#(tU<}&J_?%)m~L*uQbO%u`_8Rr={xpovT#a{lE#(JE%ypg!Q7G9&VRlKo0<8XS)>51nd+$5JF<n#_pJY<x2@<kC^0u}<!?NaA$+P3fu4$@IZ-Bz3vbik4^NePK>ac|2a1&7+T?a|%cluUL})HpLj=j&khKu<M@upfQ%8fg#8@Zy*RY-Szo_gUJWDunI~G0t4QDH)}Gw9RkXz+pOV0*sCZU%mo{_aHr%$M8AeuAtK;yJ*WB)^Y7W!&@gTtaWCwA0wSCU;M!sR{08S3vp$=IW0*}_8-qVqQy({O_7ec-d}iy%m;y+okGE@S~NFYTL)Goxn=pHe>SqKLFeq+KPpI-Ho8qiYOKdqx)aQT)Ms%a_zz}c_4pWJ6N0-Dt=_d$j`785e`{?F`@wN!d{s=aA}AW_%*$flCO_a)y&xxY_iQmPUyyG6?!3?*=g1|PC5rD=6VrWON)Di7og`G@??f4Z7ne4>BT$4{2sVaAC6J32@W#Q`&|crWAD2S3_!dslwV7eTQ>Q;FrG+$QxBfPy_B*FWo>=x;?G~Tkn+~7HVbsfwF@X-Hj^{3ZSRk;G#E%Q=Y7QCoji+JPdCIi=P|UAtmkBm(wy2mHK*Ol!LOx@<%yZ3j4(WqoQiC3x65rQ+Y+`^^pJV!<MFgSIQhVp}yh8`h%0V#FBFoZJH!bf{Nw&NnfnT`us}d7(3G6&J5;_iA3c70a0#mxer7rF9;}*e^YfW~Oq+AglGeeWhSvSg+Cu^Fbb6p)>kJyEenTPt|MGm2PvCI_Zqi`AIW7C#0SXgfzf20v@J9mjQh2biDl<2_PwqB=S$jmW33G}DhBh%1r8^(j47mAf!BQn~YDgu4&*}iI_0Rw5Tf#@QF{v-61t)9v?DB5>T?8GIEHee+`hG<VG`0A|$e6GZ%HK2fopfX4;ZF>566R{1{_B_ae_KMF_y=OJU$2re&;CQ~oyYxn!uxWDj3faL$z2u<mK1>KiJvEssMyhPgJi^+qOq8e?qbd@){F2mDc~DIha#(cyM<2g*uNLw<S~B1O%Fb6-i>#~8vE(w6RLo5nqwrWnkzL%t64RKQ%`28>(lHv3umUrzzzM*1y;*$(=@aOjxxr1e_=TARW6<s8@U#Z-wY3!j1`DeRU$ROrV1epQJm}9Eo&oY<2^Jr%f_$#sMOahMrE{!Bk!9CG8LzD{tw^K8v!=7yPpNy-Eohjm>IAe!99$#763_%Q_X#zZiyprhA0EgAuZNS+`orXGCdo<A4CGKcmzwg+fJJM~jo?I-Z`KzvnZI62AwQI4I_H-kQr?1P*?xiZN!?vyWZR*btlIx^`02ppgj5uoz&iYRQE}}dgFK1Kpu1{u&QIW7aY_+WXk$Qq5pD=F&lwL<mzX<KL3#5vJ{tkuHr|y|w=b%($?urjNZ+a&_+S->apELH`Md&T3|)t%$)%0%(q&ZO6;(os(%Y3mW(GAR^#VW5_`kC)<BcdO@0_vM<N#|;V2_zm-APh=33Q1Hrt+dcjU2&F{$$GhB|M0yePH_xr|2X63gW^`#dW(Rth*#+t$TD#P}ys!nIw41T?FvV+JKOWi?gKNF}urd+;~V)JHOC;SF=4HCVLTX{JQ>N-{OyR%6`uFMX}*}Hcy+Fz~%MYBVhgMnBlr0R`|_U7Fn!^J&`}0=qQ&8s*Nz|?TMGKPo^yJi3m(7Erzq#<Onl$og65f;Jo@f^5lSVJrl=O%(}`E)NvO~Bi^bT0gok`H9C9j<_)7GxpDyr8U$6jwiHZP&`1WEvJ47yNVwM{NvjnEwm7Rf9s~Co1R#6>m1b+{+h=Cbc2^Pa$1r>A<;S-4K?+!R$r0nsbRl5eybLZ|iHsHG3+1zzdV@d#w>wq}NBN31;0)|1+~rG%+2=Pnz#Z>)DkTEMztL<R%-@;s^UEmj^tG4EePM18v-M}=CW_@i&MITSkThvGx7T@Ae$IxZpo!iUA{mgG<%?q54$=<04^&Z$u(0j_WC62Vmd>=#J(4twOW+%%S}xi2RmfsswGth|@;(y~2nLHcl;L~_>hJ&h^!Dg|Kd2LyQrQEWU5cswa0N;Q5g#tD@}F83Z%05k%fQJsC;Pmr6+QY(`LN@T^nHZ7f)P2Ine|gYk*z0}uJP)vjIfRs-|O!;ZbIpKXziA?Rt85)zU{b(ZX;5)8jAW|iapYuE<%Ho)zj?m%O0=NHbE+%)<FRVoSkIbft3S~a#G0UTzM2w{iQ5pP-G<`&wsVHB$wiW+G94QCh;Nf;<pFgEx<6m#M2=*8=0h8KJO<HkM||IuhB@OR-izMP@kWhdlM4D?p&A)iSr(49AYFenMFsSv)M!tkLr@$|B@tJ2(MhQ+77FlwGU|txsn>Pz+@;WBz49zIqron>J0>9b44%b*@lLM0Sm@i0m8LmPwQYEKl*ckWdsvEUnrN9u3ghrk+yi;!o$R9qgKHLw%oe-FFHKGeqIxv7|{=|jEaRN;zfv;57AZqw<VJ%c|QbPGMmo7<Qc`lYNr~5x9bTq-tW0pe6VpN1D_bN=GO%UO9N;#PGGeQwG`_y(lXw-Dz5c=S<OfFhv!?GRrbu<g~fk6jl3){vVH1KwF?t@CVoi2Zs`F<p|0!OlxrWA5J<(FKd>>tDc^nqv-8`K8+O&V_|JL-8se*lbDJ7B+G(cXjNr1hrn^lrBI+VF!-7LQ69r`hE)?Sxb2{>{Of>_4DdlVx+%K7nU~VDNhOZ^C-Loq9LrM@r<K^8_yWFglnA#_XU`3+<40L9UTM49I7BEThdw^CS+ptg1PbA_Hplc&2znpgJ!g*9E*%QAu0QnPX?E^TUE4$|3c_gkCN3}?E0;-Rw!>JMSLt`q$X*cn?(?PD%eW1-3m_-`Pa=O3$86YItmH(ATtgBThCi?MIA!bBkAoH4A_Wz>@l6#u)b|HDi4G=C3<f6eNDVxp-*;7ks3r8s#@8fC%a}4Rflsa;lVE@v66DxW%-YW`%XFeGwa9rQtQ5Pv*-yGY33b`qhiBZ?ACw*Crn($@GMP;i37X#Ni8$m}*BFQEs1Q$FW5@p_jyy>>MuB?3dn$@nVt`fk2tcB6A!DSRz&g3({Qs@<K9RqA75{Zq?mhS6i?iREI76zW62>9!bi_Ouq@b3TFtU*A8ZU`^jX6$TUgtqS~S7rnL{;SAhlcAI%4--ZXzY|Wp7mTkM5%#KSRAl-kffw5Hy#@5eu*UBbHEDs<z$iyZ09a=}d55c)-ZPgdD%2Ur-_0RrGKw>D%43ES0Oy34;G&BqWxu9AluDgbb`nO&EO$HHkK$LwE$EjOHY|GYP89+ZdKZHT#z00D#Ab;8b|vjECg)b^{Xto|)w@v0ZOmfc74UQgz}nh}P(jNH?ujvQaAJ7jfv^v<nXZMR292iKCnrZv17#!0MqFVWAscW6V(KOv-2Zme{r~u>UhNpOYnr%bw;L}M@0#hVxj4M}JNuk(Jk$dh5>rDv){`w~#1}-@QP_SIx2uR&XiuGptH@w^FNbXSS8*+jdY&6L*FeS##9Bh0mcbuA%B^L9f9slUe^!St9p7#{GIviX2BYUrS}@L4(HTWjQ$k@U<h!_l2y0-ihAZWr239Tt5=P=wyHg#`m2XOaNKke+@8eKOJDI27ZmMLu<zeew9@+Q)0{F_Rn$nA1@5QlIhap409OK^9Io;wgl0jd_7fnq{8$T+WQPQuQwwshhzTrblhEJf@E3cM653c!yvBA1jU*tV4=+P()PR`Nh4VnwBNHYQ;RSGkL7NB7yljx!ogC)({MYA0Q-8QpNrJ8J7xkL<#h6+Ho2(@y|_?LmY&V{}`Ud`sDJh9bdcy{IKjcQj|D83z$DKfi9+ML=J=cn;^$pZTLjAKa~F+Fl~co!AGY%TU!rFe!N*ujag#hGAJ#+a{w$tU8Y5gMy+t8Xb4{B7IxnCR=|@_a9^cKn}e>_}RgwDNp%q+vZDLv?ZUt+D_)vDgNqGcIzdVY!Zi-|Ds)V96Aa%s$9+^_#UIO?p?Z$|bDrw42=$RV7ImB7kS#pbQ6M6x7ruu@yuK<!ENYNb?A}yl>a5d1<JGUNC+6v98nQLC)!N-fd@3wwlDen?inC$pPz#?ECGmA`C~nW(5s3BdIjfRZENpC?QVD{tZ3qZec*VX#$8=uy=A-_HpTA1ZA_c2BBZ)<2W55m$q&akm5MjJdR1XD3E4Vp87AmvX|T5dg8m5mJ8lCpXHBTKi-igYcsvufcXIr=rsqiRUmA%?herKK3zlKdIkD7s}h>0!v_|GVu2fXx~|R$1b`Imv^T#0810$kf-?fi#DV(n6ZYRs01z~`e6rpL=qF{9^(L8p7(%KDgY(?%O)B~TR?b0s==1>HQ&ot1Qh>gvJ6%{$<LpaZz9l6=EkDbUL@mAS^H0!Ag-Xx61b_n4e}1W|3VAY}S=F8maRuZx)9Lk;@-kON*B6%XU%TS4^j!%E4}CLsvW})ZkJeJ+u5CzTE{tHCoN7#SQckj(w!v2mFf~@Xz$dF6La_4LFX6Zh75CqNJtozkfrrn`pwhf!NgDdGOptOrel~mR{StP;qsa$q>;s*RYr^4WtVljt(!#u|Q^mvztEEz(0|UlDr*VS)#?=<O)JzgIG|to9aCxS9g*luBzk>P7I$%C$C~ue1kEQ!z{{ojJ;3*#;k+g%D(j|cD&UlW5c`Zs9j-eQBXPg3&sfQA|PgjC4U`qYoYm<USH=~xJTcX;PY8Tn4w%yTqSjQ_zyKNaJa4}L=``HcFN=g17-iIsPIT$B&L|lWL4;FC5x-ylBixYZX1F#asH{VN=d2&>C56RHJXu~?dmK}b>;WQ`rz}g*ukBb1-Xx_Kb-tH`8l#QEZi9jq=HuUViXow?`5qHk5g+cr@TY1&;qw6A8BEoR9d|(li@Z%amMO&*g5xv)TzskHsVHN2KY7TjyDQn_Bp)-7sP1Kd~i1NG!3OQ&AH=Q3e=_D<g%Vi$Gx8f6SV3`9@e`P~DIm#G6$hVXuVrmP>fAzfIV)T1}aAKj5H5R&16sX4^pamBf&c(K52_zUbV(r%S{uW3#1)V$+rCPS!>k$oe1VMw_nkeg>TGnx?9nn@+<mQybS3;=WFhPMPE9Gln=IUl%HXR&(7K+SibX6iLKttZ2`*yb4e6=}F7-I3nE}DqUBv5<mLaCo+^TtVJrKS#Lj2ssvio^_hNoxdMUcLUBHND#C7A9ndh~2+%0j9}G3aQTwH|aKCDY8M;?a%2BYegLMgMI5niS!fTjLzqit-G?om-l4Q!W!~!Vpae8YT*R>x#TJ$JhLqX-v^H-m}kDE$dV%`oUI!E-jBG;F{aT0bufweYz4`SjF6wWL{mcTLVX`yn9Kxd<7$7^qu_Grd}M$qJL%m~r$xT0K216Zeo&7d`Mp@<<1`d0akC<4fkT36`tNC$9FPZ@SNjfRa_W^QId4FC6CtDHBu19aB0yccObIR5*;??U&>P%JcKe#m(<l;diWOoD=u1tpu(iSvaH5t_V#*>+TCmK8ii8L$qMe7vv=IDCfDgAOLc_JGFg7GB6bnj#f^7iihGd2i0;j@i&XYLA;GYY3Zia`Pl6BpaPoF~-6bA+_EDcTi#YEti7DjTSF#)_qZm%U#7;?I(5`-A`JI*fd<{D37sXk{;he<lQ@a^M+gDD>yOWy$h`}|c=GY*dIed1^kredt?>rj9@sk!_4s({j-r2BO-h!VWlAUy!k)}b{a=L=MaZ%5U{obAgbY0UN~WJUc-4IFdlFmUiLN=Si@&CKZ?u4ni9XhV_jc6^M8EIxSHxFU$TGXe>>Tnn@#oq|2yX2SuW?`X?C&?&O54*l2CY(k$t=mDxeIko!pyOa^q8f*8V-WDG-ZVghxZrPYFERvaGC7dkkGVwwLjSEo^vYUM6aYsdtZj?pl?yTvPic0;)1X%}-(q`s{d=RI4p-!zP;0}=y14n%Jh;Sg93ptFn9gjmI`_%e}Ey?8j^~^bG@2s=H-3qayi(sODvpE#k4797BuGv!~Ur^^R%J_lU8N{ixVFwxCBe01G-hK~aGM_2mAP}7H2ezmm^C!%vDlVdw^#Fb$;kI9ziwmT)4>LvMyB}J|m;C10q^3<ojSB++USNTOztGI$nx{UWWciR5pG~DAvudK}o~lc>&H=)eo%+*$Vt?*aj9C3bobdV>hjg2<ZIT4*!NRE0$CYU3G@+5zvpOJ>^O=@?UWaeZ-*w9%k;X_XkWef4M`0;^uj+aFKvyT82OW7V*RvB>jAM<2zc_9>m7_@XX;O)2?V;%K^_^4i;g5r?DK5e6hdY56IG=a&zhx3E@(>QaoL9s12?Fkmh>tvo-piwjV55XRQ#t`2ISgV(Fn|@8Ocv17JX>4Ipb)hbE1ht?=gSrX<#VV4>u2_Cww+V@Go55od73r?g`UKvlYei8AkK#$^;7~u<y`lKD#Gq4KR-Hn4)AZa-@F>u@)9B*`{sSft_xmY3*g|QEH9%19ZC3PQMV5bmM*6+*2PJ?gIslDJ0IUnz0DB0CRUr1u6a7LT>RDC5YYdTfs@NwbyN#Wx0%0+EW+5#qe??inzuJbj%h&WH~#FnYQvk^TDtlLKoj&`s}4e5ig&}@FqXq(c1=Xc0)|<aa0h|_1|Lq)xHUJ9#?{^Yjv$jy1)0|quWVSdzsqid{n~U+#4_CY<f$s<|3T&@%ldsL9Zq#afz6*o(R4B2wWWFokJUFd4VM@8qX1uMr;vq8CcgyTccU6FBJPX48Y^b4F{@%oQbHlPn20;cJ4F)Z*Ym?WWz%g2gV`uf36Jsm3zd|CuoNx4BJwOqa;U*J7|Tt4HT6~U)R6;@n!Yjtt30y>wW8m=E$FH5ZR{J6bIu6SzyhGJ+pxXu90Qhc=&<|?5XdKk)kb#_;JKJdofPi6Rsb&)6;Vle=a)=JT;DK)?b9H#62rsF^E8`EATHW+tqD%VGx)<4mP@Rp>b1+uwMJhV!q^^g>B}*f_Atbq`M$S+?<Jr$Hz<?C&y1>~MLj8{@p4shm9pJhV@%?&FcrA{9HkC3%u2YR{pN`he6NJK22fSz1^&w38l$k{0mez}livi^7M;I&TZ2Th6n5e&IW1y543<*GO4<!Cbf)JC0Ek(WVVx<e*`pdMRjd*ez=N1=tMkrNVNhZH0#iq7<L<ew)wp^mIG63~X@9_sx@W~j&9KYHT>^hx!KG(cXR2h{;HbG@q{;6oD*Wg*a2~w%;tqLS815Mrr21*KL${hs)?<Y^g)8=N1*;FM7^i3|PEz|TPU|OKVf;pPl?|@GG+3NNKukLqD>^MU0lIxiVHS3-Mk75H6c<tGE#{ksMU~>GxO&sqoR$PL-5piE6A_YhX<{XK!)uA`pjRq#h1W88-fm_u#s5g6(~t&$go0N!iMEdX#h|m%tl%H?FZS*JX+BS%1VJ8*8cj7IWZ!4~0J)Mlvs-_~odew?nTuwdTwCaBSEE<-7p3e1QUt>i1Yb?iloWVbMT(FA-0=7}s{~O0X<2o5u~7nl4eb2mJ&g<Lf1}6Xn5TYi4U+b*_h=diMr-kb-Ad6d3yOGomujO4U}YRtO=Kggx=q$@a1S@tJ@VWjI4~kU98+fG+Zg}Z&K0}U+QwuoEoh}3MM?AcT<!3)JdA(5vk`$Ynr;Bc3V}p@&_kvfQEJ!|OyxdmXkE1=LHCh-8-a{2yzMS2GkD90^z4fDS-(v03O3)Z_tcHN#UReOaaEjHj-nEp!ifpNJ{x88_Te<E1%UquQ|;`uDcV*D=~T28=X}`h^tDt*#Jr%Zo%B7ILC#RSKzwJo`5#{TL~Va9r~C=gvR^2A5yQ>w(|dof&{Em^Qk-(zay==Z@{^bXy-=}R%T4{i4%!&ufFQLX_a#}7A&W4xealHEU?KQ)&IZ0t$1nphyFnVa?|>gs>bh*h1gfnA8HvN#jqOh41;BG3x6uN4<DOoB;X<~`5z6YVt<)F$p!M4fuq*KIk{s+BP=}P$7Z4*ka$y%xTbcChWd<nao6##;HDy=|h!K~f5JG_v$G$}eFk0@S7)6yRj+^=sgMji1#QrGM6_onl;An`&SgH!-<-Imz50*W*Hij2<5qSvHCID6Zq`3R`<%O<lui`-(70<hww+SCw_c;b)Xohl$l$A5h3{RUGPG=8@V=>T?x#eyqKBitf$s>Gxgo>O-Sd41P=xu^pLs{9->NXJXi6ISAYz|%EdDe3z@xtL2>_FVpC&Pj3LrLPctC11rfkl4a<*k%7(YJ0S6rx&stk?!Iyy)aUq_(klkD<wq0^h;Wbilv3j_P3{?fEJX63b+afaauZrV6sSM7qOjqE2F=$84DBPnvH|D(rUg*&n1v9P}63;_HJ)7ug=P773&qNJlr|B@AY#N^6(HYLR=E<lA8Rpr6G>{xw~T&xexb<Fp5nBRmW&BKH+|A%2UNCHH0o9Y)LmgP!9p{v|a=tGEYmEC&zFxoM&&|9zFP3A1Uqi~p^r>{wwcirE-E>)}4m9=OTsb0O&ixA)fZU1nC!2*}Zz(W1QL?k(cWPzi|-g%#Gt7tBVJ2o!Jd&!?6RC3xzOBAb<1S#%++LU;ymY90Zl^9gSKEmMua_lGOyMkk1<#cm5}gfk#7?^}jG1GxoQ%InHKA>rdvOW5OBWnEu`9gum041YVUJkWkc7~qF$af!jr-eg8i1mF`t39Vj3!~<z`BMTg-+!9Anl7;yjZ$iyk;~>06Fia^9BvC&Q9vDO*R#8q^dpm&yA%pw3*5j?`HfCO6d&fA*nTWRNZbItOBDvEb(L*gHf^tK7D5z(<B{r8(0Q^s2^#C;M<j@Pr`cf1-GK5s{4!W}DTe6+W|C8Y09Q<VLMwc50oWV~EIxvo7_bJvUHJk9dP&~V1$P%__9A{Ektl;_wj4p+MAOS_a5ycMsvF3>P9c;)9v3}y_C~Du@6O66sdK6dtAjTySVYA~$Yn21k3SN{r5BL6dc>|HMSq8)(W<*pWH+pZfm2JzR1g0B|)YwZ)@i4+A8*+?OhGFP^fvCXGi7P_>7->iW;|(A&va!(P(^uOPc{$3UGm@nrqlhMT`vy>JGW3LLD^R^vz9NL_?l|@<{);*H;R8xy9Km=fQ-<(y5zhNvH81howaf1`5uoai_>v_YV89Vj*kyyJ_qj@n0W>LwR=Db7B1@SPyD>2Qo~KQrsU#V!KjOe2{2M3L+B39-M!@YIOnDBvO{8d3<jduvpT9(q!pHDCWz>W0{RD;#lK5L-l|hDxI_Eb{{H<PCcYzGGIj`<eqA0d}+8iXv5SRZYh}0>MK=!uh<<}9P^~xX@)*FRWE<}|N;LFBygLX?L-a##{!A{(#XFut@*=^Y_;=!vjKKfH8BDpBcyWL<eLJW%EIK04DX3N7}%2SF$!abM_0>0Xy*Fc6YglnrQY%5%~`49A$6|uHmiW{jj)hgWhqq;824fZHp!gS!6-0B)TM1u={cdql^hSx^cB$CwR<Em9JiVs<_dnaW=eF|21^G2v9I_BJWe;1$@%u&B#e=Rf!9+m{FXO5pEO0ZDv;Ha6EAk=Mrl{3@tT1!SC=3LihQZ4T;NDG6?Zb6t=MiVDgvTeU3-2qrZD3zx+r$r!Rzfh1kq3k{7gQ>i(AVu+OQ;D?h*%!ZMMtmpSEBR+l;S)T{^lS%P`b0c0QW^x17OGncGAP`?JtZ3yFp*!Fh#)Wwyny+btLv;S#%bTg=Hyx1Zt^_n$s+9p(?3oAKLN;Awpl<Xeq?4NvwZ1)XrvC}$>UsN^{*s&n6YU$d5e%>Q~in#&&p;cC+@Y)C<f_}(H&Re+-~G2rFpP$Qxr0h-i6v_IIf#%M|eu9{XjpW;sUIi2iCwXUm9YQ09ef0fmUm$E7ZqQH`h|St+^>en<lfjT}kWNwSCO(2T}|Y8~DKxv0*22w!(qL7QVX#1Af{|B8N)|2PwGY&bIJoXiwkO(F55jWGaeo@WfvCatD}+^f>yRp`F$d%xW+TL7zz0xaNr%%?%+5)jks?#$!1>ugF?5sQR`DUQeH2?v<nzy#&_nUdl~!IKRTu>rLALxalqI)ord{rgq&)dB8iX2{0}&BA<sI9<#IZQfyiD-|et~HiH;oeQq;bR)x59HJ_3c{lkU0G3^||@2rSJUPP}crGdB%rQGY7i(xn~TUp++5e~Y`G%b*lWocW%yOA?8U-{^IXnZA!O2iJ~#)!gtc>Xv6eO6&ZwmkW4@o$9K2RIeyq`mRbfMv`)(dNJgh@Dt5y=SAIBJ^z^`DHZzLU~m*$ci9@&8p(#OUuXgnbAm|HPXAiFZ9=OzOYe)4b8yUNS(3B<M<qqY@J;2e`0&`0n@V$X+cOUx+F7ghzs5BP>Gn8lYiJ1t+>5RncbIBW$XTC!*a!g=p)WXwXKxLJj>}#1iqz5_A6)_mfn34WBGQLiC@Zp-7XF<l)l;53eechl`TxSf_;^uhF}pvTPD<lHnjs75~R<@%+SO)+SvEi$SzVA%WZSTD|GSruC)YFHfb4A=9Y{yvd7joxK2TVl?b4Uz%tv~U0^M=lUUwt5)Hsi9UxNjIKI|+Bz`Q~wSg-j{U&7x72`zz8B-RzsQ9X0Wx#$v;|~MAOBBf`^Dl<A(YD&g<i^KoStl_H>AQ`HF7BZoaQ0r8zaHdwB`Ep%4*Jk@BDZf(wp!Fff1gZ7XRHRY=jrFd-ioi-q2O6bsa3WKZHiTD)lLCOFP442P)hFadQJ&0<eP0Q;0swiDuVE`1$-^U>7LHBfRcz#T5|Lir?NF-e3UGAZ#LXRON8oX2HNqli0Atq2HX&A^l3Po_~(+|WJ`c}bee6RYno;30-pg`gP{JVE?ntSyrc<AQGw0dd5WRt^7cEmGA5?isAM$T*=IZ6vj}zVQ+4HUGTWjwS!LOeCMTaZh6g~|uKj(T8o4G>+Fs)kP904jEJnnE`Xau<jqjgn<|)BbkA;%Ia_YmqDdv&k<*r%opMK-O=lT*;bHovr+fZ;^$kqa~xwN6qw$3U@G1@bOO*vfiJ<Kp}*GRK~_qhU5m;6Q<8S@es;6k=Dw5zo0Tj}|HVO!#T4B_>X!R4`+7;kr8lL)K+n#P<&v7tlAnRe&RQUYF$JR0cEFsC=xcH?VhSE%@{1cV6<XYEp4ZS|JMZzB)0JY!p=d>`JRnWke1V6X1!rlagL$jh-Y>K})ilp{f+W)95$0veK>8btta#yR}||G)0l>z$DR+x|lY_U6w0$J@ihW9+v79Tz?{wAI$}$fj4iJcDM2$=uK?eM=%`k}2|gvwuqvS*WT4RZ{||0h<AX0orb8^gm(#f|*Fp0a2=bJc)i$;4g0Ve^?yAa3CYY+V_~KmT)|!^_a)JBrOb@W}?|7pzm>X!B|jimi_b}ZD)HBNIP4hRnhP6a==0l!?3SaU5uJcMnXZ#1-Y7Ecgsv{Hf}$aUERmkdvE%U%u}1o2KraZPnkMTMv==~o!8-rX7c_BvlH_=>|dkrW)RKXrWp3K>9tjb8?6fv*Hc!aFkn*{yeVd#TYd@^ZIUHY%A;hK7J3SuTo}VhKcQ%>?AQPBT)HO=%Y|^2l{y`eD(FL*%KU;d>z>lovM`y>XI7J>-=AP;nq?S8V<htt%Qjo)fHDf>fH)u(z~lHgH$vNx+-^1-%LD7B42I(|uR3XV|2aHS3&CFLv3WSpC1q<h!$N4!m-d=g(WH=;LGeKUAkYQG3E}T?|Hi%m@t)5(yWflZoS%#hg1?d`Y-jWsu%y`2_L3yTZ~k{V-)|!QhX@QV80ByviBN(D5(q9*(0W)FOSYEPNeB_tS2!NwMB&MQNF5u8<oOSbmMI|O!qGs1Kt}<Z<=}6tJcRrKRXg|Pi8OR}YzGiZVIe4t;4DZ86Ksd{SbTJF-%9AqNoM%iFO|NNImnFI7jYa84&SnsUyRI^6FQyL=R-NS+O;lWZ?Wu~s-}FrGl?W-6qQG+qk>(*1s5z91bB@p7x{Ek4WT-=)ma(LYnvr7LOHvVtY`2{3&y8x=a72?O+Oj+$utq2l|}QG{?ziBFcnS%2@H1m4C~<BV?Jmb(xm-5_a2*Z>}psbN^QgR^I;_kg6UO1GCS>pq;1=_ZQBsswzuW&L6aqf-rG+!l-QaFU9LXv>&^Lql&nHHX^?lp_K0rBhzhPyLcS78u2U^nr=<FLfXGYs2HK?7w0UM^RFi5AN<VFBeLYbVdQgos<c?3ZPdar-<|!kR_#GY~FK!Zm^6dia&3#2VmpLM0tk}2JXY<Bo4>G#XW*E0ONp5gtB(S|U@A)wPTK1gUoLSE`z2j!;M2;Q|Vbu5_e_Xk(&oya$GO+zfB$`#x&#H$%k=N2Ef=t4*EX$atjq7PNx>4P%$A(RZk91|!@vfc}<tMeB3f$RQk576?h(mR5T{cnv!oBobC(my8SbaqlSa3pnKN4028CS0B-sV|>kX%A2O@2~x*qPnkamFWSgv^F6&1@odIt%3$LDazk(sjhz*B=tnZ1~!jgU7I)qkd9Kw;kn9DIwh5mPa4uzC!O@jY74Z@(7X7Wt<N-CB0rr+>T&g%RB;vpzN{a&CRSK^#8l-@s&oDp^)?!*(Y?zfMh$XiWi5{1`@o`P@(s0p#lsU<7;i{{$@w7?ZvVC!N?h=0G@x*v^7-aW5^dP@_}T<S<P!bQtuo@8E!Ycs9cRpjLyEHP{%FS*_Pd%&Q#xZtI;JDtl(EW2C3nhcDj2<$TD;2P0gmXkG!hrx0WT~1@1kMbJK``_vZ6CqYzrMDyM#oaOx&)*%<TGQ$D|>Pn2-pywR`L$+A0J++MByxwiYBd)2A3D%2?sK*EU5Wl8|anzpM4CF}sIr<k`R8z*lM^3K;Eid)xaVLS>Yy|U`)VD*l+rRzYU7Yr4z?e0q2S7^n@$RtG{#l}FW&hzq9sL9#m?$r#drf5PnMS&>TfM%+R@|h<kkxrP&1`K;$=~PI~I4`a^s@)-}Pe?L<WS<{AMEmj2;Y`3LOwz!Ll?cPYLYEBtiHg2m7-^QhG;u(hiHb)0z^nnJ_kodRS?D7vk}}EKtzz8<d7X<S_b!$fQpn=I;HG)~8E|2kJ~MDr6rdz9-53>x`*fR%5RIk(uAU~B=w19tX<e{6(FOqSH#R&`^pE63i3Mlma4ZbC8`>}{Qn7r><oOgOzvqy3Q;Z|H=%wug3hHtMB54VwWMC#VsEro?4hUF6{E>z-ys7$845RY;MV*pWi3exsF5}})cQi`rmb|{xX>~aJ`GoA-vG=j|oT}bTX5Z9?iw_qKB^##a&oB1Fg~x-Ex%o*sGsqIYo^+Mo4YNt;Dc-Q>grRj7&BNlP`+q2;UA?*L&6S%TjIW<$sua^9Cd}|F6;oMEyhTfh#RRiT*6WCru3A0C+agjGixC{G%U<ndYv*c}@IF}uq0Xp8T8DE41amL|6c!>7h~wdSI3CWj7*YEH^xy^(6P}2d#mxcpC@{tGjAIzEzyJd<FfbTs005e|o6*emT&MYzl$};hFF1kA@j(S??rAbPE?HO-w0axX%0ku122Ti2oJ@7GG7=za77I*426qRYW{fK^Aa?i%H_myQpP=zpLTMem!0c3Z99=BwL39b+o~bhZ*Dyg*iU^c&qv!z)C5LP_<-LnV-FS@HHS4AJ&e)k;H9497vfq#bLmJt!-Yb<0PN~G<s<N>A$6c%mU-wvdD{n{7y@qNZ#Eq2rjt*Z)OBp2LDSslUfnpx6ypd#o=;OZd!kzur+g{NDmT8*`;CF_0Naq7^a_AWoXhpl@>SimXzlN>W@hG1*vCbB~P`5(rLeh9~$?a!LYOo$9C%T@lYSeiF4+{alw2+Y?O;l;dHHHKJ;S5uoL_W(lguaf$ZT!_A!E3fvL)}^YG9-B_<3_b~JzLAiG+ETzU>o9s)FldPkgB1DkZ7$C5ze`9k0_M#M1?jw8_Z6$uU9Wj{k$F;S7^3FHKB>6lVsdCjAYv0{x2IgCf7?PPfURNbtcEko|{X0kM>!Zuzpa74bPZ*goM&p!@G`GeEGDGjs4?`CwV1m!+MYq`he&Dqy0+R&@z4uwmF})B8g79f9jc2pbz><q7UU7{qaOn;0ypI{lmu%NlRVMlulQZxnSxLoH-T<(am()$%H=t$sbIwJXZ(QH_6}6BH*oJDJ(<DIWpXfa2eYkWB`G<ieFiv;j1sk`2xkhUMNoE)qgy}L_R&_f4S*uR4;Oh77&6d909uBJM!*VP_5-IoDD#*Li<(t%0(R)<=v@9*{`K!on-{TG)OEBN&m5x8>rLnQLrdC*q1R&M?FHj0wdv%&#U5t!@O+Ff>`XfoIOkPTJLtpJ3)dhX?$S;2KVw$3Tf?sxIyqP7r6$XDw(<qkjj*GZ8S)iE@>j~YRUzDKEG&fhU?pj`^h&ha<duV;oK5KlQ1nZh|W#m$E3aRM{FW~B;+blY8Z22x@y(YD~yIRt=#}8DQV;`WlW4p^;S7l!hTzvCGQPw$jwt}q`#DbI*d~c!2rlEfS`@0p#7;qGN?wq8sJWeMhYpig(+Dz!T`es`%zQ!Tm`<nZ%?4D3z^VppFU5OaS~NeF~FBZtPQ9FfsLiKn~60q2KdlvmP<3ao<xys6}K#eaxYa!YySdio>z>=h@7<MB2hz%$2x=x2X^Ru#Ok4UT3XM5JYg0hRuNn4^}SLilFFuN8Y&@^^hQE@X@%iHD(Dl(3Wi+cnT5dMP2tz|iuzVuH#5aWLCH-dNjFftA;MVP1HTr=mpI<K5$QS)5O)V!VdB}RUpJVJcIo9b55a*<ej&cEhF%WQYZk&7){Yqh+Q?!>Oro<re74rTkQdT-=(Wz=wfTvpF&__jZlsbQLZU?)idfI$(hOoPn@lkk$ubt23NSQv{`H*2hd(u0+}4|>pw{@^KM}!ww_+p9Fh5-DyEsBw@^jB1zN`=;M!w_lP|3*9nl&OaMUb7yy(U!DK`KI%CS~gR-#GK!ZwPyq*%$&sQ-xyTu%q0=1r`R+Yt-4;(*;XngN_4M5o$$pag1Pd%5gh8bsw;ns3g2yAuFf^ML9L)lrIYBXXJJ{8tsqLdqhohxDDj}c9OrXDqci(?zuDr5Q0tiA^-5v8cc-375Wjerkx?IF<Ax!Rgnm$`)V9Lst+xs3o%RTb8-ib=4-<}+OSRn+>aPce(b--X}D`sxOmDE!=BdogxE4iM9{Z89YOWxQoyCe#;jfQ4LejLZCn&EttLAQ`Gty<l4|@66hjH$Ck_I0KLI(tlVYuWNcz=akL46bDxd2dgvd3befMd<u_s(KP9a@U8h<V??KtEwGHvwHo+*MU5d#K`J;_D^*_jMj<qKv%lyfxRjg&3j&Q2wz%(CvxibDAQT$+iq^Yk7Ev3JNrt1K0eZ;6FRdSW2z{}t;c$5D6{n1%TsG}hBtkWArxnj-eCCOkaC{;>}5^15)OhjzdjdNLkxY@}K;YzfL<EAutk{i9j-Dmy-}0A*<hQO^g;b*yQ~iUv(hAtZ%Ts({a@&duW;p;;TqpmQTJ0oJ7v5TB<<St13~#e=~RtVcN<de6u}_e~6ieSD24SWRw}LV*>d@ao||R#rqu<@yyiv*Xa%TG=WU8=(NZ{d{sGdRr7P?^<V6)2rSAGDBAjAim3z6LgaTF!K0f14OJ92bCJa9{{Mo7puKD${dgDr(F+=PWxZZV8G&uOBH1&a~$g6L`(7(Z{tEzc+6C2OGfPL_UZf#IVba|_-ReZW<g4!o$=+y+0I6KKzDnE<W%u<83{sd_5#iY*9l`i&kM~@_aH#}4}^q!j5LW&qeYhkn2x!;yKv6_6_%fF*bB*Yt>1)5CMRIBw>JYTivoU&$ew{^HWK}8>0<7GnpstB8SQa>tknOMOS$S*>!@-KO25bb)~mj%0ugYEXeU$;8|s<8&Bu=HNSD(78w-PUH|JqRRHf{e;5ILXgLwh;+8ImN<LWS$zU{84<=&_qK8j~IL1xF`*^wwyDI$CD#?DH_hSkI(bIkjTBJ~_R%?^C+mu)*?g5^>k`&$nlL~#a|i%GKSwoD%|(ugU2S>SvbMGWUEk`sIiqiCIEpkty2_t=3yRLR+jjr*cHQXv}vcT%@+k=8o2#-e6iawGT_CX4z<L2<z=XRvd+NibdzX9{+NCG=40s*V7HMIK4x4fvNV#lD2t&x~fjnQMk!n`w``gX%gAb#TKQl{^kzhHmMI*OUQRYtTcg##Jtdh^6ZX4Z_mBb`oE9RdBvx0*l`YQlL!9bPo2kLUuzi1^L7GImJy*XQ`hp`%t|Q`gLkm;@oz(+awcNWqpeO8qIE@_BpQ*HFa9oWRAUx<qI?7CMu#keEi1sC!GN7l7ENLnH-&1G`n@vN)CZK{8y8zminkNOpS(V<XpW75Ksv`<hs#=fRY#^c$)m>v3usXtDIHHQ&SaEakNl%kR{-`CVB7orXjK|l_2)O%qfkA8vc{KhB)bX(oww~GuxPPK!>&zx$mPq?<d3bQS%x^Z6UBo1~x*8P{2r)dCPgk(b+||ehwmR4_~5i=fJ5zGrNl5wG%63y;S8VZYA7-?zM+NJ%peblTwy~FT3B^6kK4E;!ilz@P?IBzFF8<JXE^=Q5K`41X<7F8O@%a_X8bj!vXS`q1+6J$mIZ1eMzV3{Oqgh^P7Zkia5)sN@6wb8bv$u3mi(pR*{zE(GbTI{26)$xhrn0;2$-GR;x=f-M;Y>{3S_6T)Pvzgt0*u><8w<>n^VyB&5>k3jbnHXRNOCuf3|c6K}ZE2=gXIz@LRO`i6y+PdUhgS4|*`RVOIZScHs0ldCfW%#EwwrK{xtg1(yTj3Ug2MAXPt-F|k6fjn!7&2!|@%Aw$CJIFapRVyX$gwSas&?pAq!JHUe;G;PU^v#cgQLe|spMZN?n49%UTOG|CINv~S_s<)Vv0JGsO{7ybcL|g7MYt+SX8}}mRkROCw!-PT#vzUmtLjG1mE|OdsA^|?oin#nbJXU8d2|T&s2wQxa3|^ydi71sjV#w-Q>hr1ov8t3l9Cq0n;m)Zrm-z$P@?K$O)(tC4W&$`auke2UWC2>l|tH8sM*^j8u_91e;D^oH5(Xh61<A^Zk_<)QyD0(MTDQEj<%}fDiHo2?y&PNkY>cWjYeaKqahf`x*Bm7$-2+%>mDG_*|6QA-Y4@;aJ0+;%B6wbL9^(yyap+|@^R#a*dL1~b}W+OGJ|iw9KKk&d`0RRPBaz)0fNfVXi+W<jiE2<L`85{PAE_6Or4c-&?cjLpLwl4BECy`5UA-l9OgSQdvT;y=57;S4Fy0l=fs9F1M1Fz7tv$ZU+Ut5Q}*^51yEn8bx=8+^J{;kbp*7Y65?B^U)B7&?{1mbDTG>Ny@EOs(YTm@{lj-@`hkf|tN*gy_8;WtyLfUWq$0nw^bv#_G$L0xXaZbFr*EQyYA?K~SHvkJx+_adPifaI8G9-_v%hf8FQvLZM}TfyxC!QOB;RQ{*LcXL4Du~BY+w})7@Uc(VR8+!Q#p3zSob{k*9MT`4D{gA_2qbTv3ut*uP4#&@Tq0Rz!T-bgbhAjHpR`$=qXgZow8XMX~*GOg{>qm-bSNK4#d~}O~|i#Xje4Z1!^OP@L78z_!k!O2S~b&$GS;CRGkG45y7H9!tkIpEnb2C{X^Pe%YLAAjvCMm83cHxE=Hq~Ua4ZMBFz$p3hmU-YD`m-X`<tCIXUSbxl~vt5LkU#&dN)5X@F>N`d1KfEIKfJEUTe{S>;lgdIkMm%T%yKDG>~jY3JobX2c<F6|IfSqVFzeIst5+kOzgXq*efg3HYTxg><sVj0$vF-`an)1qeLB0nrj~o+ZKPiXirUpoV;OBn$2u30jA}DiLuii2BR~Kv#NXwIs9sC?9N+1l;_ws%FF{JxwQs;_^W5*SqJ%Tpm4*J7dKE))ZS&uP*P-Q?&ssX3AR%8si)7x`QY(cJ(5Y`wPvwm~lVq%n@L8ykkQc#8XGraTL<)5lD7S20_X6kp%C`UZAP-B1RQi-!VYh16d>%rkx}i#r`5nl)~cWH*l4uAg~I6#W%WP_OrE3LjrcE_aJ)&yHJV#w+m`*L8-5?O)*Ez;sjQWK-zx{%h|Nb{EHyP<8|H1Mo*70VSkeu-QlWFaal<`z>zZ8q8~N5J(P@zTW<7SUxzEVOUY{WlA^qL1APShclWh<$`_bl<wB{l18q)n9Jz`dDnPLd@;DgY&_>=P(X59S#<ijVfiXGDy`I+0n}y`WNvayI0dKnjw`cl%p@!diC#n9>kMdw-o1ejD=tm&rW?CYh%CS6tH`xTTPg+U`z`DpM+M$b>2eb^<9{xpdffeMWF2ozhQ)R(k3?1g;++0qVBrakCR_uXZLa3Vr__ZS7!E8-7Hj9}*(RohR&x4FefgIy@(G&=a01l^yVgwaMBjD~^bsw7^dEFIc>9P2{gY2V;kIKFcwBR1kAOKJnzL`Pu;E6<fdS?BYXnS>bmJlXY{i@<=R=5Ro;vUBIf$G&Z5JB|55wyopB!;{cr$(ub;`zK%$ESh36J+<?@PPL@_8I*12Z+YPxHbcNu%!^ck^uO%CB@$lNt^K@m)0I%O%x@p)+|YkXEdAnVMkZjZc8xGi!wi#OO;Pkk<VqU_%4tC*R_AEgb<YfLgxzx9X0y+{>D5D?WxC$Aj!jkLeMdUg#==$OwS|^L6`v~oR)fKT#mj{ZiHU8Ek;3s<sf0iLNFqYqhFgFux|iHOG?2R)({tPoAt-<++^Ndiiwi|FeO>uF67t=aUo=Dlpq9$eFv;wSVMYO#+boNNfbDJ5!uG^WPEsBuz7cP8))|rM9}VJl9h1OeqJwMmjv@H5d;J_&r{jdP;7!(Hhc8IVL`%2N&5kI>ACGfprl}f$r%$mL+uTX>@2I4Cv%0@#4k7TX^lUpAk$#H;8hAu72#6PsEPC7GJ<mkPsinKaM_w`YJu7(ti-X(2)%)7Dvp2?sIVcz_g@HZI+>MCTpuVHCKDBYwb+IVDv*ks&v+qBw7j}SAO9C-t3&{_)<PDP9*#w4{RLgNh0ZQ~dM!xxU4bA~Qi751DH+vAkN5W#P_x9rBK%}Shtf(;Es{tk6p}*Tf7yC=rbti0>Di`bGAJTg#Uq*Gu=&<-!^N6BfP&-ei$q=on7}u9xQ9U5EH@4aRa^Csmy@8A3d)bp()-Tx-{M$)XqYZX@@j>p;|)aARgMdOEfdMdhvM>Hv4Tn6*|@dil#IC5)+(Q{N(Alv@RT%Z<o+y*MUjNP(3+OG2D|QgtCTC5+sF!otJG^?>zl*OkTI1CAGfd!cS>=L!gJo8JMtapqL6k3O0ADfvi0u(#|%6XcEIpKekQ5P$_&n>PQaycluK%0SDc6hhXC@LK77ru4vjYz0uM$73B0=&M4{S4!+{_>gbj#_v`Fq&W-bvl3CKXmXP3Z%gU~CS7YFVO2_s)mM&KR9eoksAo1`qS>S{gXf}KQ4M^0dP+ccs=7H)N7dlJy3WKx3}mk*O`%-vH88@ZtkoP`z{XuO`r)VxIf#c{Ogo(V*FjQ7dwA$>L0X^tSSzU&mX7ii%hXxLU1Hwd1M*wj1Oe=dk3N@}99$>n?l&M7;3ULkc)tjImXbiG02wQ8>AyFgjLWQMQo`ev3FMP*@*uqN<&pB5DgJV))3oQfO=p!FtT8ai|ntmF@WyJ4!gRpCKi2%%TaX_RPg((4Tcw#J1QmD$xL7GiDy*76?St2!)HP)+${uc5Qqj@!}-0Nw!*U|^lyv$jWVw)ys6KWOMCwEp1^V9@%8Y2{eMpm5$x2G2Y=NhYqASCLADx5@sm!k6?R+&g@6W=UytQ(3`4$4NSJMVS#`xoPKy3w83dbqJSGMI;IDmLUcEx74S}=RBadESQ?^`0qib5SoVz`+j6j5dPV;S`dp#Z>o)Iy?|Z>{XG-eGXY%(@5b<Z_o?_bHFW%&|EVI9B>*F$+0wXgQF@0@p6|g95zk9Y$ER1tAjW;C(!Rr}R-S@&8cFn95<s}OoIG(%oRE#D?a=Kp4gW#LN0HMz2LHnX34neix<-UNKb!|N3w8t8_t~u}Bcw}<vfGO2*YWi=_XAqs$sG*U?M8V~^rRn{*^3{*^0I6%pb#>D;X-nUt1l^$zg%TSBtmSRt6gVZz<{WNQxuM_O_>bu%gUZd7U!ODeQW6L$xZ}6LE#AJiL?5ZbGNU!YaY7Okdfl5hpR@ZMltbv1i*<R*oxJQTzpF5a$8jNj@$b0d1>r^pm2Em6`nB;sF%(l?dH0YUCeSnrU!>|3<iBWk$3{Cb!mFlDZ+IsN*F6wJ_Job<*aLPXTgXJlvTvQB<!#lS{Ib<AB6<~ZS<?o#3<i4Wk-i_5|LpOV>Ou7sBeg+oSAo<$sGjyo~I~XzLnccLm8f%MLebysIV4*wnG!+7V{)&J!4ypM`p!2c51T7nw+u(VRA`WEplX?G{iktKVm7uV?dCaOC%#N+qgUC9R_Q^8?^Mv!uF+bGm+#MM9z(hh9ZMwqmz96!;_ufPj6f-;qhcX15{11Uk&*oh%zi*A<`cRH!4|$2}&-b7;(7ICZhR>X!t5LZ>G0aw6)I|nF<c1{|N=n^%a_t9Zwk-od?RZB&N3>==V!gp0Yh~s!sWNt>wCa?=C+HUdi9Tu|TU8%xeVRG2w)A_Lc(H)Jd7LLgd09uy+LNKM;!-)&S+VhFJ-y^s0bo?To5<G407^(h+)&JVO`YM&o?b2OyHgF1tGy=(!4!jGIU*cXA^v({q(QUeHo7nO>a9bSr>C9dCFC%KOFvlZBHGvcb5Y$-r#{-h0*1x+967SO}z5uOT;$2%WqrVK6Iv63-eLJ$Z>yAC=up;cebz<B`+GorkIK<j@dS8=o*4;MXAZw#e>;C{?H{{q4=9xbuP46XjByezv8onhaDSLeYLUW$Te!7j8s!`I4~BLMNjlA)@>iDx~#Vji5S06Q_x#t+hPs=!-xf&9kz8GGIs7J=`t^%WlXb8GvDnd9M(SJn0v=+%%xoJlBzE0!Lk_si#AOp_Z?$gx`7pVYctq1OO&gS*AzLGalb9BdO82{jvu}aiHDev9*6UPW-@;jLKz({Eo`U(^*VR@-{facb6s_%%)pV6Kk`D+ZR!#(L5#`%P1?ef5EXMb~0a4qi==BR3G*USL?qd9OkWUC$&2Vj?~GAvmh&aPD!wRwk?Fa&6IxBaJ*EVKe$t5>3zU*GpQViE5dF_1ngD0`rD^9=SCd<hqGi;;_06Xu^T^_0F}PN!<2YdOsPm0QKt&%`a-N9I3elOhbbU>ArR$|IplZwfRh7J40CJyQz38iy5=^%YH0v?MRh$jQk$jt9i+GrmJ|tP?{6>ZGFA=MLu_`30*7u)?kgAR#V_tOIp>q2)yG9Gs-)Br>~x6L1XWb2d4RYr!=_#TCSX73<aMVNJf6UTdd}2a$x!E@T^=5lBt*Q9JnxLt(NUP&3$E@CK&$)ODm7uco2EeB-jg**$@z7Hf?BfWy`ese*_+Q6l9bo<vq6p!?38%v!v^T%Of)T0-8w4CJ*e5-UdzbKg$NQ0{irDgd}Y~C$TrD9QV%2pPP@pvN@4KB&;j}WO{mGx=?*yZo)OjY`u60617<nDoSE9dGB&NwbD~9?&7zr|4P(gnYU+^Tn1gx0a7INvR}-otoR?@!no(5LR|{-I2Vsc;MYSJ<!V#FK;K@my<BK*?1i1tcw{g@?MadIG8yLfpa$uU<3jrsqLs3mm&_Y6-5(#_P6V4#MW?0zl*jX^1<2V3OUG-RrX|#BmZ*qL7usxI}{8&eL6=k7oHYa5t3@4MW(G+RNd&Th4Wj6`QMA0w_VIUQNWw&(fY}%6ISF1xEaBBya$7BL*#o(qM;>cCZy5(32te9Y${r)&$W%%YjJ22ZZx-`00spVY!*i`+G9dj&<b1T;KDh#BPE9WmcokXYB5t5nv)sWowYWOz2<Q@R2a17HaZ`<<ArZ+%`h(9nd1qSEaU1CGQ{W6wZ`$1LgvNe9#xXu3J6?P6$Pq8%Z`3jC|oktwK_(tt!Hos}Ar7rB6OSfeE0Y%c>r7Us1Nx(l5qUVS$i-ER^pwiLw&VVOSk9baN2A{?Q9!5NNPkEC==jk_UFN)#)I&_<q)Cqs*9Ce#m-WX$B?Uzh35(e%T`@CgRZXOf}KR%3ImE&-?+QO{mRKS?uF-A)qagOa9c6%XM3MPgeOXXPBA4of4Ne})9nsD8jH<^`~q!pqeW%eHXUlp{;hO{%${&}=lo#AhWpXKra83atbz$DwCFcguC09|bxjvu3c+8WsrE<0R-E5o@b6b-aMpH@FM!n$?28>2GX2}^sAnKX#(FjkM`2Ftv_-YaWQHDt8$L6h6fgLduV=nSm+($b)4Z}ZO2j-Mz{LnkR+6|PJ2X$k@?c_{53n&X|1LEAr1C(J4+s&PmvHU2F8U<PNwX@};mlI}Ayog{RY&mF?LVb=XF1kO{XB|90VAl+CnvM^dN>J6|0t==tmwqF3xjPp)EZUN>NkyYK!u%pfhJSq9_*tlOUW5BP-$$3Eh43^|SRr0Ec{!y|@aXO`FB_qZm`$M8Q0ptYtDD_CV%YG)$8BA755MV<e)O9PfH+Ds#V7pwclL^f!#U!bHuG|dgs~qj1eD@y-VS{IW?D3Ka>U@xw&jJg1K<Z{$QI0X$8iBb6LEB)hN0d&wi5=hn%7C17<hN1U8x-z|mn}$M!>lNMN2#Qf#+#}!@d%nzFOE==7aI+!uHBCfs@)3W^|Mw59;dkkC@;OMDFG3|5sDTu8zQtr3ZbAKXIEJ&j{OduFWb!3roalF*u~7&?qkoQr`8OysPIasayKLPBjIhP$_*40U@_v`;9i&+Xh{?dztVopD7jed8oK+*EEhRlY)v`V{oI)rnbKrKtzo4GI?v4<l9Cq;g{Vm*K6w&rHp$7Nu}ndn_!R_meoKwB_w+D7aH`1?!nZ-ZX>QEQj2tuHv0&;O)SJz5N_2u0myDE}!-$Pi;sJXVP6Qk$a%R8@vvBHMvY>;i-q;YQh_bKA+);KHwn2#AsjAdKI7u<!gg=N8rqhsuvlW>a$@|h3B^Cq^e$*Q|mP<Tv&W1p@^_&~7J(R7?vI>r|L&jH2IO&lH@%SnICKa`D7*mqzhs0Y)(oJ0kya33>5j{9i!wAy)U*(%K&?EBeYTjgM*P-Xh-cM+W4N4fsIt|i!@D<ugw_<~5?K)m_B@?(JlD}={qqUlKSS0N52CaPj{sfWjzUg|WF=~)$NWp%J$h#iJOdJd&TflyJ$)i7HFDo5u{R^#97Lig*cZPNN;m?*kg2*H=i-FcUTXyYQ03}>HD^s$^Ims+CP=_#*&KZcYl7<`T%`dBN+28$bSX@C9r`a|?3fmHL+s>=nqJqMREm)b^m1joJcGwhn>Bd(hUOk<)TBjv46&_pyIz056k$M}oQ^Q5`a9oH09)b`MnSEGmZK;8}7_;ru#JRT}^>2kB#HkM#ns1E<Xk5K3HBTR@n9_w_osy9=`kEAg)JTY_F)f|19*`_Ef@uK_C{&MkrXt%=O!s!_XO$38fm9tZrd4MJhg?Tw;O)d!ND0XAT$e8B*$g-f_OEt1P;wmxuFOLqUM%Y<up!`7Z!FhjBQbV9S;vH74zSnY1>=KxK{1?Ys%@d}A1rr#b6j=B`^IzE3xp*#&2Kh_`JC~tM~df>ML1;txW^I{v=5hsRy`eRNeiv`YqQpiyPV^M2|tEcNtKB4h@ZqP?M1HqSsi8H7BQ=iC0y)|mEELeN3Di|N&%9#ZD1Hbn1FxCAsCoRBsc&?U!T?=*s481H)Q=<$%kN`TR%LtgR5)m2D+GMokvNnR5bN{D@=&N<A;KKkN)ng-y&mLoO~o;-Z_)~jsa&t<57>C#2PhkslAEQxc=nN9UFn7Ts~~c3H9Q*5<tU9ss(={6>sx9hg0L0Zi%D(fwfK6w^B^bf02Fa9msu%GLW$R7iw}~_$pj)@R+0pPQ$BTF<fLMf4X%_<(QlYf|G-6vbW*(XQim)?`7iz_90){gOGbSgsT}6LY`u9JgZs2!&fUiUcz;486AXRYB6L~Ct)zRyz#oSm1=?NNT`YJ)TpND`ED78KBWagI&u)66gg)cBHzo-3uMu`cq$->s?iVT_yJO-w#m+w4@Es%I=@}2Y=JmkYln)6`Q=S<Ng=*>M@;&6Sxk<_))(00U8W0baF{yST#<@FrWug#pPTu(dX88h(Q2x?=u|eBQ?|c-z8ls_a>`7^TY8#|N@btM*#j|YQ84XNm*p>KYY`(U>Q%EVQFr(|i<gAQO0~GxG(fJ-gEqUTX?sl_+UePrR*l_#x<%q#s?f7!Iu^rmvjV!S+SykeCuWd^Ug3P<V92b2(3Cc<s$7I1BeGzON`;k&bub@zY_{^M{sq4{q~ew;f`~YdOUAHz&?SnYGHj4#c^&Nol3qE<xE8k507>4c1Q5gNFn_qtPWn-F&x_Q&Ihb24JS(a(pjhDhP>Yz-t`kTMqgX_8SFLL^9v-?2?9#pNeQcWwH=u0)=1$8@_cK`_C%jXZ-=pcj`oAfCVL(JE9ErnF0oF$xBQu+X#yZFNF?W~G5?S$WFqDs$sg#0ES7&(GlWF%L4~dpA@kIO-e3m?xS)`Y~<|YzK1gjKdOd=BH@Xh|&6|^L578C=p{j%e!?a<NT+N7Ebo8&~fKr~)Xb*<MsX`;gv*{m1_l#uTzO^U>HRQnU<mfEaXtstg7<psHatq893jToZe7?Py^j8N>W{GNDdnR=rD{mQf-FwC6`tc_ckvG*v7?lmw8ls#!;-)cVBQG<AxnuChk14Hlu)8w#h_fviF*cJ7mc?y!ivxI{cIe}iNg(c8D-_)|Z=ZiI35+uASa+HR{t_vK-?HNs+$T2!1VMU1?nr^F)3@k)8+$g|B%y`$<2l+C%I?6N1s@j)KtjNGk^g0bGvw$O3HKl}{l6x^t>8oq#@Ta!Ldtfsw7A|NsxjQ>W1R4rveg}l$G~H}ZJ>>c+cs&N~OdK%@Dq@5JMv$}O1Xd$}$gWsX0rD^|-(&(2dxM*q(UceHKf0t!iaa*3I%xkN6PoAv<x5@~_Og|o^)aX$r@(Dc9ujo8?w<nOQL<u|(F%pfu9C1n@rab9?#37Q7*23qlj9(%;W9F^(Ly7ebDCyOLQWlpusYI8%<i5H%=2wU<l!nf!wc<Y0*0}&(YYADs7I}6%Z0npAZ0KI2$;xyzwU4UFc~wO6u>^0BE_`vL>p9un_USM`nDMepwHtjFDLaM?OtdApQr(m7+Inh(UNp3zT??r6f;7)duqtG-kYQe!mHSdfjz4>!oQ)H?emf<{}7*$J~);(S}?Qd=lgy8*aZtwSE0~@h3~#Y)#rcofs~3%WjINX-`*T`mY95T*asEkHY6GSlIikQUmF;Ezl|#FR<-RneCK~Ht@uy7I%t#&lWOpn@yD_KKLOz~m)_i!an`b$|Dreg1A#N7U^9HbD%R*F?^p$3C8oP{Z%?veo|)Nt-bB&6PmQP1-?#lqWNLl`po%6IC15?~1_2F_i~U`%v~K-(;MY6xG<0OQhBQeA@@Znoz`Q&Biw4#-;zSu9m-Q@~2dvU<9F1fm)U6`H2QHoBL8CF_&E^Y00pE5W2sYN?5!YEkpQv(R<5ikz>^W1)$rQfTb1$H|^f@W{1^p;e9uK^KNGrGC3#8#<c5dx1V4Cb~_yRG+=`(=2b#_cwK!xBG0DHRqrDhdGj;4)Br*X-%9!Y`x%&;)5<v*K@OvoGc#t5={suZ}UG+#9=*(E*zD_jX5FleKrwe?8m?01#|#a{i`kulyZ^+C;?r>kL5|J|y0FMM9%hqj^F?pTBp6>uOVr(H|z^#6?5Bk%o{L|iTG1mC~SVo?nBgV=niilno0p8B6)s=NsO)mwwbq3r+9Y_8A$=Bhw@sK}1kSsO$icm5$Pw$92C)r-%mrAZ!7;*=@%*05AGaC5(Dmigxx#~EFwBi##<bsu~=*yQ$7FR<t_i<Y*1FdE^SnFELW3YRSYFECmUfGP>)B$q^q*3C2o10h&rGRjn42RyxUFL}A;(`Fk)3L6?hjzr-c9}u7GmkQG?iXnR;nG8p|EzOjO%_}3ex&%W?S`!QQ8<dGX2#hdHaEL^ErfTr!pXEcN;cpA;3e0yMmbZs-1XfP{u1SK((APYG?Sds`1{1OX@fM*}Q51M=qQI_6uaDt?oe&SLJBvykWddh!5C2IdlKbYiz(*FM10<Dwvc3IW!h{)BXwXUzgy{xA2p<}5#+hY8BPI-p#^5vjZ>`6QX28Oj5O%=`l_W?j^m6TiPf0bgO(d^02%oQGT=R6B@l8j=gBjI^{=_d->BquRS0{Y}?4DpVlui;V`pFv#`)*@<H{5;ET%NIG1Xz}hgexoDRt6?}wn00h8B&2(2lDIyb}R9l^QISUrxg!~4fU_I=*$H@{KRm>z8`JSdw}^JgKSL6EF=A(_Md290)DpzLSj@&eHW+9piA|<t302w=CZ&oO8QPn-=@%5<_qOS87kSvS_QzZ;k^Mm^+!w+LT1Gn4GqRlm@h~><f=A{ra%{WtbpfbNI`Pkaz@~)Hj4fPIuB#{h?={20VE1iZmB6$4N;ToVdX!_EiDU4m<)8EfBPNpaz<Z1jg>v`BtOnH&oeSkhbc7|vr-0sXvLNplRYNl$uYY(t5w1P!D3C>HyiYU6(yGzb)!pQy`R<h$7q!q!4eW_t)tU>_s}TW^c{&mphNK_89jt5!6H^!d)#TsQ{{FBqw7DEpr`X0QESb2L_cWk*cS$p>)J4SFgO04w@~1YUGNL{lxk%D%?W!5nBM41Qv*CA2Vm^qon%pp7SRGkG=Sbj@-a9eX3i)((34yl8Gj(qyScz|g4_%)<v~6^VpSK_kMX24dF(enyBom{*#dXk5rV2+R%;kxJLW4>Vn#TzRj_sXCSP>E!+;V~P<wNBKXrg66hn!KLUc+87z~s(4YDbY87}SA8z@_a+adV0E9&1crVat(7Dc{%M2hp8w`lE2mY^?$P%wipP$o_|CkdZ>L`kFXS8xEhvp1P;9-j=>7?uQeJ(^N)?fsYp!BNJ5CsY1Z75<1MfaeUdb3$uqEY-k8(-BvJY)1YmS^Cf8c`oT{G2v`4JfF*$Q1|vfyKCONJtJ{ZT-;fIXdQ2{!@|qY7vVgB3vg`4=Gz{UzMEOpUC2t;zxEB<hdAuUx*Tsf^%9<WNJ&Jz4(S*2)pGBlmPbp<((h+Cl;65hI7H`G(y?5v)Y@Ia<0u~gBzSzOhp*SBww!eqVto@kj;tD;&>*o+soJh~>taZB=@^x79s<c56(2hz-(L+#nVdE-EXS3<l9L%z4wyw*fH4~NuL5CvTs6+O#-pN0a=}fp3xCK=J=Dsb$GcQmiU|=>lqKuRpL{@OyfX)#aPHMw9j8}sAlCku*1ga%1McK77O?vPBNhd-ruVjrqWoxvCB+YHqoR6=r~r}kEqwgB3P+Xh87>SFz&O|v*>&rzb(WpTNNcvxJgc!y&qMNo7EPOcZDL0heK=8$R#bG1Lr4d&Gvf<LRr6?#XR^Odop*5)kuI4@HZwqva5dV`uDTx7L~MeMbwXN0I*af{BC+yexqc)QyDO~_X%fy$QjC_SKq7(btvmFYxOh$Y-SMMxT}+udEJ)<1Z?Y96EOpwJ<Ll#h6MU%->HtOoW>Hv1>?;pAW*OsDJ(otjSZ|0R+Y;h6EI3|fs7D++qCBOE_$}ykLZBM9Z^j8*|4I7-=d_cT5B09YlTyy@5;Y%oz}IEJa7#LYv8baWsxL@Kr*!W~&<t_%$t*Bg-^CB>ribeSZNmqHvqG2A*0U4HaSqB6D?KN~IOR-va|EL`azdb_1~M8=@zfFZiZs)>S_ZCOm3A1BW|Bb8AZP2buNjrJp?XbsH)A@J;lD+9R^jrD$wNnzfuJah<(b5g6Rxxm7U1sio=V%G+7K*<iewn&Eg-VdEQ=5)4H*@&3R1UarfS6for({esv%3?(A9JPm^i&m#V7h8lPLd<ygCrgwUN=u5Q%$TTM!Z=clmuf&SSbkxg3a3hnW#6k4_gaX<nv~2V}cuPaX(|cNcP@J_lX3+Q;5^lRP&~rf-tuwvKdl&y>7$xls<PRzXMvd?3-bX+jSakzusm4QE-#eQuJG_0QQr5VA~f7V=1*%fnEkK#bd$7x2++wtDVv#(Ddy*h68N^AFFU>=uFzw5@8a$dXmmDk`!NkVMiDgtAhyXB=u#j;lCkv>>G+ZF=(a_>G{g_b?3n>b<adL^I@Gpk*9QU^@A1OBWU+Ez&i}mXP$8RMrXOA|{YblF2K?mOO_Oe0fBz-j1Q$KfAeCrx1(ha`C^m%F|8{&g7EHNJ_d8<1eG`xn#fza>qZASh!f|A97h6JoYJIlS)Vm&P*d0m5FbS&9VPCMGq2*2i^;k2|+rpjn!hUHV;(FuuV7i2E1rgo%Jv8hSo>GN7*YYQ?=A;eDZ$xlJ$*KNdpKHnEc%21X&(fayjW^ppK)YqLYo{oMpD%;v4^1dLo}Q4^fgZ3|NTjCSw`H9VbVy3&A8HQLppGIB<f_ZeaoTG+v22-`<RvEl!!BfXf?;J8<r@mX5*ACJ!Yb27)~UpS@DU6@e)P<+fd59SPf_MZrrLNh4dsEYbyaH_`!cvWM~j`~^)KmVw$a-qV~_VjP&3({`;%nUC)}Af|wra5R^3UnS4c#Q;lsW78VEc1>#j3#6oW3ImgcCu-O#qQ;QAs2UTsMef(>WFooP)Dyal$;r->i<G8EmMCYu!-s-FCveOSuw>%YYjviHE(*y>fkd?N%0K!}&!g#ZIui<yQ2E{=91xiQvRrc}@Cs06G1`Y@_j7s`hUxuv2+dIf9<@Pl(^}Wq!1`jF(Mk_7;OK48C005wEPdexwGH2j?NBl>Or;*QOrag~pO*^D^xXl$9IlHxSN!W$-kAJR0d+dHs}dv54{l&s%nBJm?XV$r|F7MZ5vihwL?1>21P>wRo$61m5#%0J%ApdA3bpM~;M#e*$z(r}Y=b>ACvHk8B=6St>=4!PrNso*w(R%gmjoMHTmeY5?EOjB^l@z<70x7YxQBezk;LI92qGe!JpBwRP@br&DG(W>V3o(rIE?7^xF`e1i8wes?m*Yok;MR+afnQI8DAt6mP8gGt@F(!GHOF=<uyOIo~xNJ?HHQ?yA28@>uwkeFuYcjn>qlI0WOk|`_BhV&~EMII`)w`BP%4wEJoAUbR3^hqy?-NBvPYQl=NJ~D~0LYL!a&}g86UKAr)U4L1m`!y$mIcW2<O-ukXWG(yqG5g2kgv5A6pZX5>IGPg9w3VX1#&Sq<Iv#Jq!U7cTEEX%I(NFb=NvBi;n+i?EQ*e=iI`Kq3pTxE4G(o#g<i0f*UaAfSRbWiu2~MFd5<>}{)ELjYX<hdq|lp^c3yI3->jwhj4x3$%xVd~f0A2px~bOMOW)wh`><_WGin$7i>*wb1a<g)@2f6ZZ8mxtI<l<@l4D;Dl0e%p(90(`UH0MvItmvH<(+5GAKr_`A(=T2o4A2+iqmmp|aU(nVhz2;DWti$OWN<UdImlQT^F?DDR4m;y2_38OEnT2#|v90{GgAb6J{UP=g$f$;dp!oAgyX*IW3v~Pf>r1p$Ns7Dcv`?YX&(~vC*`9en3wqlz<i5M66klGA7y@90_a6yi?q-+H2C$KC~(sDBP(^cXsym3N+)e%*i#4hAs#y#!i#biVc?IpuFXZ?ax6%hM2J?QC<#|nNT3|h9LSj^c#v81ub$yUjgg@@)O;W1MWN`Mw4r(zGv-o1?d&O7nq&a3xGuV)PXE&yF#A}Cr)URN5#<qYZU5J17d-3}2MMH&2Lg;0aP#)Jq#8wN&aIR;`se9(~VV)Q3l>J3xBS16cu$z@E)|I2~BlK+)`tao^_uWb|3D4-Bpq|V(+-!0gfKr^nn&%mja-a{aMH*>0oRQDG0y3@!ayC6X;aTAS11UBa5DlCF;_e#(+SYkOvGC>ezV+2e=r*4JaLtrV{2$T2mEqUxw@fD}UQWw;nk%@6ZLN!{sKP%L@u1+8Dgr`iBRMcj)xVo?i$wsTg?VIv2nM?sUicenl%flo_5Zq`Lj2p<508S>D1|}AVgx_N(gGdCb4LQT@E=px8jv}I449a#vgLH|(<rkT2*9vEVnnLtgR6{?D5QXgTF|<l*eT<ey@a6b{$?a-cq0Any(HuYhPfxUF@ua9==-M+blM<<uOw{~(9QdkDhd~zhsR?$<$A*t!1kX>wxH+UjDhWw?)TZzd-OM50&6^n*>~@0(XIf(!kZk{fz?hEnmyJs9gGIDgW#4(w-dH522w1w?XA7r+_}HuA21>M*<@YS+VbWvd_s4VE6{P_3>VF4QQovYMg@acz&*H5vg7qG?)(Q`_U_nz(;zrbIssGa44}309U{<e>>=~qZqoYH^EobAB4sk5LdgxOk=+KAWmIA~lZA*|`#_nny_O>L>NAqn7S>bIvEXB|UQtNJupW}k&r-{CoUP9jbqQR<jg;BjO*9KSml<=z$^6kNuUR+n=TFqa%X1SPuUBF=wF@pZjrF5kBFeCTRMP0r<L5>8Vv*Hv$G1{#O9@3v+;hMgSx)IUNC;Bd#$+5qTmbxslD~uZJII6<c4dd%GVFaU<%*~pG8Kcr8_TqV)DMYQFP?NEt+mH6D+9<JxjAL7R{#0r%pCg%f=x~rSwmJIV-s1n;4zNYqsad^Z94)dh2cqm%+?{QzdNml|C;A4{NCI?)jDjPs0`Ast@=AWsc+~`HhsAhhZSy1MC3|?FC$m`R%C5VQHViE`J?TdM)b_xQ@m$Iq-SAYd*^@>Sy^L9LMsE&qi40n+s(C;S59ws3X-O2P{m)9(j}vb$V=8Xg2j|MrwL~*@qpmtgp3$)+x(nrhmy9u6cb6XKH&ysI*-K|vB(){Wr}P>6Whf;Z3!$Zk4W^6q(Bvgz1xa5RKz{mMVo}Z+3mKi33J@4qMX4Kh-{ZALvRNcxk`J-KS&f>C6kmC2nPb6@@r!7V!k-%^MJGhXs>+v=;d>bEev&cG7KBb^$w{$<>MUcyh5)cG6$;eh%PEDaXuV+B%B`Mrg8WokKDbneuq=mF&-Msh*+Y_)8r%(P))DU+E^0AGr2gwheZwx5LOAA1yWCZmYDAWJ%2ni@g~%K)8BA70S;wm3CEWb*GMy4$*aojLG9#j9P>QB&QQIbAqE8n*7(^XNl||mtQPXqI-4sf4E#u??C!}N8Gh`|bRVN=Cm~$Yuc~*vGNU+*Kl)smS=NC!QL<5Qwfy+nl&H6DepbPHROzT{O<>KTwt_#ArB5Aj{7M?SkOI+jo2XT$daJ%42)dJV}7;yD{M34%Wg(YU|m5E%YKo{3c6Q>dRJMQ|`5AuA9fjZbzxSzviN}zBr`)S7`@se2^dP}(oPI1+o>em!^JUAgGDFQjh3cyq}U?v_mNw&{^OJSPkpZj51kQ0O@DJjq)T}IqmbljVXC9qcxf_%(**?zhy5xpn`>HX6a{<!G`79pas47aNeRQZbDJytI6<h_FpcLGp5o;tjsIN}$WqJUrCD1NxYzKbm0KFx%!e>+8E&OKZ(iWf2UK{f_K?G6D~_IEZ5G56Wt2Zze{jD^R09Ux&pFB}8eaWF@M#KzQbgx_9jz4Q$9IfufQVBsqVji2@ppfE7t_Mhs5PP-f<@M3~x#eEKT+{eR4EMFQ(I0+L+kPmdzeu;>$I;gF7hVA%o*dj>wgf@PGj9e;TGYK6%oG44k*naW0MqDnf1ftO_4Cwya^*alti>Ez?=TQ8Xm_Bl3t7bN|jZ`v9+KQba9yFD}n*RCYrAI=zTSe<JU;v<{sRNcyk-b+31q!0AE<S0VOr7zZ&pOY6r^%y0Iu3pMwu-tk5#W59b~Gy$0+8n&K9p-WK%;hYG_v7Zb(<kH)pIDkZbGBM>=SX9lV`lr1hgzCg0XC4OI*^b<9!lXe)W*~Fpn*{#FXs#HVNHx0Q%g~3+lwd<Q3WoH@d{Q=E_&Zbv%sJ<QE3RYZ2b?J)ojfL*ZQ)c}gt9A2${ok3c*zVzcBBn3J!a05n2hg_nBSB<pacEr-k97>p=cWLS)|@(FGz*qLNB>LH8K3Yu%dOaK<PO<vrh-baYr*Xg1Og-USXQmS{DvyFo%-zYqKGfEG5cVUPrNRsxAvH^Iv_XF0z1ZTq+A>CD{3HOeQF=d(C?=_EWfX89Rv=eLS0XCO^6%A8ghT1+HTBnA}Vo{+_6J>$v^xW^Usa9wY18o{3@+-24dFDZcLAb@CdZAk`Ng#rbp&=27n4AHD-;DGq43Hy6eIY3)c_Wo0e~>Uge00^lkqc3&5^BD07qk#V{I)EJXb=2ay;<9;_^Ufqu@x8WyMv{F6$pv)7IaMBwD#bE1tGxbH}-`MzmyINKQHRN=#st2SzG`79aOu<e1b-Vw-dC;pNsY`2p9go2M(^J$5&Gz`Y8s++{AXI7uSiek+|CSkvY(yc-r=f!!TC{0T*F`h^>yN@8*9j@v3Qyx)e`=Yc4K{rPbBl%bz2ZB(rM{L*v7gOM|lm6k|d(tOXhG_p2(q{gxrZTo|t$*Hg&e5LpxU7bi!HNw|>z1aWrbkvNfX!fm3x?q2yu*t!e3TZ2Ef7`Tv$J>t{beEDMbww!5B=PU05s$yWJTtuCE^tEt>z?YZwae2bM)S>%xiX&I75L}duIG{KM8+{7pUnt_?8OwC+h_-nLUDt}tAk3nN4nOX;2yA!QH5h@Mxti}I!LZ%~i-Ug0Do15;Mi+Za2Cx_E8me8$Vl2Y;&?aQJ%R7XYs*nI%TbBR8G~Hy1()@!oOYkm&if@~J*!o}(yx7g*hglG@8!i7?p2u<xCtiSsE=3G9Ld6<5l#M8UmhPQ;NZVw(L&DmmvX}Xx!jA3}1h_W~O4{Trr{b=RX>(hy^33&P#=#Y*#X!ZK7HUs*70CO-iNpIP=laKfcheMeYkCFE{O-<t5n^PgZM>DdTIeVo1nkZiXUFg6x(r*Xifb=0N91f&TUYA}_8QenIJ3%<AUN^C{6x?E9o^M7*a8^YBkmt=ZW*7Jwy<jgw*kQTZ*Msisz=`*j@S#?iPiS3=7n60Hz}RNvl-%RmcFB)jaac}X_s<YD}vssK%+}T9=w8Njr!ty+q*&&?D3pM49g+d{2)CA%e95C0fU5uZVnH>_m>n`Q(!GKg5h+D>yKEKlr#4-kbz3{G>{ryT}W~4(t@Ee@&P$qPaX_a=;A2i_8?#&>@g@+1nIq?v@}7OtS#38@sVzmnK0nfipP1tA9zghk)OcaW9;nT?kn+0klvfJr#lgW7k|HFGrrw)ypsJG06>H@@(a;6As3A~^u9IvDD;cV7W|n}4TX|$nvaBSfEdWtYNKvde_*^o(hbcMrSTpZTcEWPjUk3hI@+guaUW<uIJ$|1k|t`*v2fZ1A0&Ghivbi7yv)7Zh?<&Y#%05<TyD#H;JtI1YovbZ$yG7FOSDBASf`KQ9Chj*qSKo+YU@`Lbsib1U=Q(m@e*~89=lxbgr7QKt|M@3!?efoV{iE@QLB?V2`PAn)3UoHX|q0XkVU?{!3lz6y`+jT_%)V|u*dueV9x|6nTU_z_7jN?^Oyx>FTX8`{9YyhzWxwQqViQTiPA5VC|1P)4yCmQ<EqJsW-*l!tGC86iI7j}-w<Nr@40!E4WQ}r@oAb4mit_mjNpv9=+^+zX_}{RBdLF5rvV;j>a40PO*1A^%Y(W40GH_ad=ZiL>w(D_W1)9xve7Zjvd>qK4!<PNVr@L|01Gp$fEmSZmx~_=n6cX&MgSavq5cw9Nu+jQ!**1^M6@#7a2qIAtCz%UVnz{sNwoTibuM={9(<qk|C`(`xv;S~D&HIrw9ygvni(-m0au!~94CULLNIhRnPqDU@=ec7F;f{)ZRB`JM&kJ>8}zJ#weO4O;r5tB99`P1Qo5SDSbVqr)J^y-PfOlAqBVKuA$N?nsMv~?0qI-~bcH3ML1=tKDC^(5zM+s|nm$E+=**jT!~rAY3)J6s-fL!BZ52?$#~MrknAhs{v`zQOkvMWHz(Fc-lj=M&Yi0qBSH7SPg(_$!{kD}94kYJqdK=&jJU7DH$dbu*)#Y&~-NBEL)4oofg4<--_h*gknnwK|7QDDHKfFT<Jp`MQMMz5tg2!pZ<KWVSL6)ClMW<0MU+EEQ>2Xw_Ag~Cc&UI622!6+&+k>p$E5e{FrzpsugEtk?O-ef<IUUF@Zig4Ck+FG+g!D<#!3!;1!#_qhsyVx7rS!V~e09K&L2bmQ%z&dd8rLA3vPiz&$ukM~O<^RlDIVR#;r}E8v{~;L95CxjIqw_dUQ8-auC-SzR?TG1n%&J}9}tsOkW!`u*5Tlflp%5u7vxG;joV6_;MMjcjwbg%-Q7EDwy;%@Uo}8Nvofixl0QK$ffc!tTu55Q88=pjpYR|Yaa<){IdS8&&cgVLf`m8GQaHK0@mbl<X*O`vBNl%=9fZ~e0G?|SPob85TeHMe^j|KnK!#V)Goe(|-8ClleRc+_8+b5B5W<dBfYgn|($c^nrF>_ra60Exu7T88l_zqTI|JZf-*jSPY*+S(deLi5^+GBV`wTjv1ypW9IJgS24aLPOLh~=E-oOxCMV`c2e?A(tJows_)`Tc0&J4JL#FMfs>m0+$mdcRPm|Y^k<@n*}eMcSP^^f4SkhO&SL!LXuCI6i_ZUp6a<H22aeX+kE#>2$^Ds>m3?x+P07Da+yyONauvRG*z6$*#tOHTVRpgOw{>*OwxR6lT;cHm-AD{rutBjs^1pn|Z&98j!dd9^iyYW-w#z=DMmLoGv=P2}9;o71SNhFQ=JvFD99L=ib18{x44#dWK@J5VOgJVOM&{>y2+qLhIU5Fz9G<OCV(k^Qi<T^3hIxHm>dobbO(1%&IXL!pGqa-b*!N?r*nt#~vxolGuS;5kofiskJ8<~0zdaizJ2ksPn5{(Ur&n0SzpA2Ffa9#-xln;EF)t1&U1Zbl81_*U!=^sfz`MdiS*2QzR){=fG#A)+#0c)i{kZg7?LUu;B%5<dw`jcLHAElWXkrY^}${?4aRX0W>S$^ntX()iS~!T%d%{LD3Sk%9ZHm6o$*rpaqroDr2O66`iumW@%FWm8Q@)Z9C{GQfC5Iz?G!pfhp9uch@$`qwo4rAi~IPFtPe3kLzM%CKZs2^}~JUusD1pfk{!Qdfc#YwE4rmo6lH5X>A1XBqC`SDq>g{g+ID!QR84pNlbY3|E5tyjW+>xJHsR81)b!R(^4Z$=V6SxqQqL4;q|XU{acAn&*qj6Fy?9(&=yE8*Ll0J`~JmoEo|E-(#yL0*ZmsL{|Y;lI0{ro2M^9he|%zgfgu11@EG5-wVZ-zcolyLnIjc;xHe?2lYxE(G~Nzn;QRo!G%VfoL;ymC{5*?86le_-}XL$g6$DSOhX?ztc0~6FnQPS6;sh=eaFf5x)=09Vc)KZMm3ysfbj-(N6Q+R9fR%~fIy;2=<urP$QdyCax&-Dc{i!BJNA4b%)`#trOjHz$xF8vgI8n_r<#xn+swqVw3cv(pV>%5$PMsWOcE+VJ`OEHH155LQChzZ(xq#deJt5<BH=Qa<K-K>`u~}(22RAQtfBUS*c3%zrSu(hjw9BpR=0A;-+X-=$FchutFf0s|KzRGu~>m^y(-^_M&dMqz1U~Yu&{jIag2+e3b_-Ix)d}ZE&y!zpdpr9-neg|Oy;KRg(WTqUXE;+X3n>-x+AH-vbiZY)<`a`YDF>G^qLFw5_L7E3JAaYobAfp)}cevbu~1?+moJA&Pa=%j_uZi5+L*;Qa+aMV@3+~8lOIa=IrbTmR(S?pOY^BW=V>M=28wcs~p1f&lIp^^FcV3u=XXYM0`5U#qF~#Wb58Lr`kqBaJ>X|D@k*awG06TyC`w3ZT}r!IvA-+;J&ttpK)BtnaR0mkm^c#RO#HXJEu_^iY9ne=)pvRQPL<7=1bW8lEc-JU{RF+lM5?hk+l!@X)v587!E*9QL<nQb3`7@US?$t3@3-G5j#Yt)z1g90t??ookHdT7IBj}2mvHUgugB4cp}F>jcT%3ESG5<WQ_&Hcf@3k*Z7@Qa4hJR)@fE`%a<yg`VNJyPqj=g*=z*uE|gfb0d?miwFr&hI7T{lfMQ0D7SX%7T~gQpu85cy=Zp1*kdbAhbUuXZT;Mc7B4GQG$0IkZdd3I<=KN!u$_pIOSIx+n!E2pK-&yzHAR#mp_ke_(iww>{^!&^Xib^3xv2$!PtPV<Z@Z*E(yy%Q29#lHVIY3>{{AyuvkH2U0VQ%Ryg}q<nDU?<`<XTi+V$wIOhM9gLUDn-HifGSn{iQr|$=w7dU-p~+=$<|rFX<uo1vVelk}qH2-Tww|Nij3yofTus^9+<>+jxDm`jxKXDu86Vk|<VC9bXo`eS;gwpOyJ}yK}|ctcBPrCiO;O1Vf}c)1Doo90ifv9qIi7?3L#6LdJ-Me}&(3AY9@Mq`6ydIKgezdsEep>2v4!Ye`6Pyto#Hj=5_@i}9h$SGkI)Fq%dh0gz$N+T)@SR4T7e^fI2oS@L(_K=OZUUy72&i`*F7(m&znE7WQu_0JLwZ9r?eI_p*ICF=#Y4iy{dw-5`lu^-qtVW=lu<i%-R+ZtE@#~VTr+aehcLw*m0uC8RNQ$|$N?FmD0ugO;~d-|B(d}#qAogASZB<~Syh8ga>5lH6>o)&)O)mz=xn=I(YH<J1EX}aA5AKhc^ub3>+ee2Xgs6;O5iFJn29>HvEEU(|t$T&#BWYp9wIxGmD5}4POGQJ>YW>XTcGnW({V-t2Tl!g35BXkZP8z$bmqp@PDu{W$B^NJY?l{+<*5cbys&OXFpR#l7*dt9pY?UtZ%_Fh7|^;+LBY!xIOrw)lz4CfoNQqegd<Xe7Cz0*I<$1tt=(ag!oJP<U}ETl$6IiW9J<C<jquQs=RXUVD$$*(1G!EX6m+Ly*omt=cjOH8JT0Z0(qAOHhqYGkP4pagndasQ>%s&Wd<V4oo79%>i`NO2{!`e&2Pl1`rxd{TtPa(-RF%+MqHcH&>(>5`xZQE1NBND{sd-Tyq;whsnQb~VJ07G^FceWP={r@8`J>*h>8t_Yt;RpRP`-Pu!3uje>6is3Vl%#7ATQNb07;o_C=JK9i+I?G%*qGV?VJ|ckrp^nYoSYHt^sh8zOD%n=BEjl^91Y4RI@N6W8yc9juvHOoyHy#0E#VjXJ`9WWth3JdJw+UF=olS1&(X*ghUq1^o17$`?B-_$bg7z+GOGIm@<d?mEPOgQGXEJX=9kH&tL{IW^bN4Z^Zy*WChC8ZTF@4xrK~9}kw=bzJoWpKNI-8>R$a(Q~h6I@$jHaKM8z5_0!=8GtxH7BGMJ$tPRT^XNP1fS9+u=EI(3i?yTGkk@D$>F3Q%vC?0z-w!)x!d~UK1~h&4{`hZm)D}{Bj!b2l;4#1pL^81yVgxEpw<nYLl)>%jecAbkU~1y_8q3)_z9VO1!+j^<hl=bU8GKGmZ3!?)_!~qCU141;qTI#EbzoP96yn@9BhzovwRQ_6v=OVEPSeGs)OQ91Ufnjm#1@9g|u%)*lDZ<Qz7c<0%wPU^jemoD!<%^W?L2L!&2+7B+PR$>;vt@FJHa^{f4DFW2-o%^Jd~oC$BF4Qqck@2V+rh}8j56W^0Ju-q&Zw8z`n7OQE{LVPOg+7pp4SU#$95Q9*ng2qnSGDo4zo}MqDB)x?|)v@w~Hp1C%(y$Eiu$WD-s${)d9-vDmd8odA3xih)Tc!e9&imz5t!!14Q-A(D=8_f@sa=M*^#u_pp6Bmmmp8VMX*(V7bFVBl$vV!IYpSUo3~CTqx)BOz;f43e4U`6fgE$S>qZ{Bx^oldH(zm;>d%AnygDbuV&$|oM3yzg+Y17&<w%E64>PyCm_$+)$Hf)oiJx7f6n0H~24BpiOwX9VA>$OjA2c0|e+gRiAB8ob$%B*2LqMw4$ZwETFh6zN&n^LiOK-?%uFsx;o+o_62ptc&+DV1D|m-zdG7&zHbwt!jGL2O5k!jA@Q&<Y=5f$>1!=66<4qt?)nxdx;KWURpq+IDbz6h)!0X4eStY_3)>N$)1ZM$!g7m|4+ZaS#@#Iex>}y8-<~rT3Jx8Wviod6w3yt+D2ZG2VpSbHC&k0u6GA6GRI?vzI1Osik_L(&{PZ>Y)EUg}cX>Sv^K@Nqit{JwCQtl{2nbrewW+0;X!HA&7z2ZS(}}<r`o`bd&;tq0L5ZZ2nNKm3)pG{SsF(n6H?^s}M_vOfkn<z^X(vJ^-F=?t{Ur(TUJS08C9U*3j8I@8p*dZr1~*3GczO9K@Z8<4zP6(v1}ZZ4Sr9>q$f7?(&cABKRUQ4<bEQp_{nL|6+hs-C<k}^ObZ-u#*i@J(nYBfL6#X_Zs;@ppd5%45Lc!m0d(QJGUyPMDf%h&ZT9>7j((D0JwJoB8w9?O#<A?&$3;1tsiab1`MeNJoi(UE_=7|GSq;&R)HCRWy){$k?6O=fqKvHPoOY{wru3;R&dNP3}?oq?N8+|fJTJn-Df;?L0MaI7HWD4rAD`kfE6!C7{BOKG`d3_9$k{DBoIoc_+M**fGiO3bLba_e_I*Rk5=V4VMFoEmFxw+e9~q)eM_2UOtB)H8UKF&ht;T4!d`8_Yf<o?pX($~eY{7*)?>ptXgHQ@@<Api%HV0p6z>Hra*}+<P_dYd3_U_e?4^7rEAd;|BKV$6gn`Ft>?W$#n!T*n*tv%sv{J)zfrm7inj@WqZ#D^AFCJP<hXNh!HYh2e_dzQG)=}rfq<5ED<PWro4-sTH!FBqk>O~>JF*eyOYGFE$B(nAHp84gI0^)ZO`Ow_*2AT{Gl>sJb5|N9nn6~9<cv~nEfgu)tX&XOCj+1uJtW`R7n<KWMqICPe_QK1I^-VjOqR3R$GPWH;fQAPtsTnoFmZYVSrXU6h1$;YF<<inQa!p}}Zp9EH#@rbKNEQ?!xX&u#-=UzStKrH#mANh=)HS616?zr@AORG1p8y;gn-}uNmqRG%$sKfOAWd%eNbDbWesg{@zATiMKUSV3815L9*_(!TkNa$@@V1~7#hR1fh!b6ibmnTt|2i%OB!cWmAr5e2gbW&L-DzFPSBR!xnV`TfW`d?Xwn`FGRCpc^1e%SNSuWdRyI-5owL*;Fuf4@Pz{_$PFs&~xXn#CfoAYKtnfYBTX$7Z1bfrM4&gYHd7*21u=eyR(K&Bx--JMsK(s?@m?j>%c0vs^WkmU@<%08-f`gw~t^~UVN^E8hkf>%{r@BO(+(D`N+eW8Ju;-vwYvPFkQ^N*jQIR*%09TbiAy;^TLX{1Gi(ONe+(2`6>^CxmGSqw&_Q-e|Zey1;I^j1H}I7`oY=@zTQg|{;}E<>0c_f5xTjD?6Aij$@U-_|-H!(~)ShIau3cQrWnn*;%p#0vxy@0|OQueutv2Q%V$1ytU7D-TG6*;XQugA&*TTe1G)35JYpJ+)<D&*GL;6e{?Ddr@G?r^SRzQqaO`#K2=Xkw9UMtQ@u~UMoAS_Tgq&eSVa*pefYLLq`u!W3IfmjGbdY5fQWdGW<be?lRU(&IM#ruSINe!}SWSNktJ0zY$T6BNx}s9XliJ8rE&R9q-T?JH0A)g7anqj%RzJu`Lkq^IxgdUq!`MDv1MNpawNp5mu*_&I5=8BQj=?UW`QFO_BmTs>`;gbQ!CesXIk_#(6SK53<e7C-Wl00K_iQp4}AP32xo=`A1)W#12(B#u!1B?s#?Ib<fYad?FZrIH-&miBCS@m;2KWJmu>&j^7G7>spsxMdLdqY?|sTw>JInd`mUX*t5fBw7}M+u}bzp0nGxO_PEiWL)9?iG(6#BH5ycQH;JMO7_<V-!5eCkpP4xZ>r5lPgVOPqObcBldf52DjK6?>yE*^>!B_7?$<VnZHL1j$&+;dli6Al9N{-HG7sIsYk0U^JglfRtgU-n~m{=u>sbtTSh)OM>Qc2G2W-5NFsb`N~8}wp(-q(|<@ro$|reKZCCm>LVF*Q>BCRtkS+30nIH1ibx5ISIecm9Vxz)T?ZmB*+$0fwTr`?|(4b}lB>Ng<&&DOj>E&@lq4<lmb_Qh+1p0N-!{jsY%=e<KZIyweql=EwMZ=p<2>rcvNbmw5CH0px9$cH*Y+0T9C82nfrER6<JNFtDYhCi}K;E0=RtrE%bPl~>(*2l4shF2k8*xYoX`Jg*n(gNd1SJ1GW(uX;!K@4XUbprS<{ZKPY*pR&D%w|;v26fESL>|};htGl7-qe>*adZ>b5tVdK>vp8g!TVY%sdm)>5^+evM`gRkH>L|pmA%~=}TJzj(ic;EW;lSzrO(Oz6&o^Ywn?=_`AF<2cgpi_e3+=J0BV;{}xY6Po+|M9y5Psr_xK;JGLfTFp6gIUwk=`PBbHLci7On*sdB2thQ+c3(z<7e3{0b5&Pdg>R0#3y-3N{O#pM*L^WAQo6WeQ>1x^)&I)Tp*esbTIHr9GQ6c?_u>2#z|x(HIrleUs$G)|P3JD<?Hq#i(5cc=NiaMmWm{>sH|h<<?_0O?!iQw3r`y=DRBGJz`(gVJj;XlugrJFb~t9YpMdlj!#BHyM-VySu5J}19y8`Vb-B7o+br~QqyjOL-XqzGt^?8t57~jMI6$MLy7F3TUpN!&)&|hOqP0KoYBe!x}dSN7;?9gqjYM~bhi@wG|}OrZ6cDL*=i}Wfadfq0uVM<o5Y<2*KmWlWTbxtHmaa-kTC+pzPv3Z6Ft&Go_Arm8oB&TTv#wgc2Yjdv+*fnJn>9dFZ{n7eHr1xqWrwV3Rhoh-g`SO&;;G8K*)><1!x-VTSYDEfQErkN@MF%GIC!=uIQ@kU9mH~PI`t*V?y<jsUKCVg%mBbth!g6%u;&6?}%wMuEs>)S=7G4{@-CdJB@dJu!c_+TuW?5XJ`9qsx%)?U=E^>#W-DV4_98euuGQ~9(*h2I5}C{>~lgy&F$8yLYcHK5#^_!j7m2XgnwBS7VHPsK10Ah0YgFc4%u@zzeP??sMoK&s*9s<p?ksR3x2^zSKr?fTVB_Mrrb0m%7--12$il-?&=#NNRC7m#Gb+mUZsH+TXi4ibJ;MLabx}-aU~{J)R&}4QfE#a#sFPo`kVjVetlNe$T(isfTB3{&UWEj*I?VEuB|gh@sA%;a8UM7+$*Xe?aTrF@)hvvze%3?yDe_ipig?R^W2vLwCEX<Q3}lvi4CD~zGmpEb9`?YH^y$qR+_C<#%f8Ej@q3j_;??z$X@Dsa7xI!Oo00q<rtda4BB!ZWfx|<+Fa>XQ_yp9@znhF5hmBIbDwA>z_fuUV31heA#qv$j-!YI`lOK%ENIp5a1n!?FlOSRmbGKHfBO2q{t@IN?2jPa%8B6MRN8<|qGgV^C9VL5VMfv0{^^F(rI2A&y^t?R@<DNs^O`1tyk?9eOr3=JjYCxpk-Uy}UwzKn^<q_BrGA~Wn926L`dWh>$4)cpSFy3MB@28hfb&5o_(iiprf?u@G$PWsSi{LpCz;T&mqzYQ5exNqNt0a;(Dw<cN1Xhw$kGQ3!dQ`HIkMgs&q7X)L7&DS#!VD)UtgxU#11qJC|`iD@%o9CG}Fj=A`=nt60bIq3Y^ALjyx!rP2M9@*B45Zow&Zd6)T7(-`@z%$iXNxIQ4H9pK_XU71$&T=K1Ies)~Y2!&7>6){brFSeAa0WxNdDBLssJGbJz0b(Wc@s7qdf+wydCv>qHew_<i<j|$O3KPqYJ6lfB1xo$Bxa^H${jjS`SJR?*ir|=n^0l~n1mYb8M>4g-6i9!EJ{%6=yM8~tTC?4&vtWqEWU<fKfH1m$7x`EaPC>yJ7Iw<YONPDo!IileE!^teH>bVKymL^;TA963tevZ?jmQYLfkj>GFo9sSUU=<XR_`#5zBWG)0A*>zj@N!N4w;tE@aO;G(z!6=00*0{lSf7VO*s7z>1yGfy%hm_-qv>%bCiLxx>?zh(r^;Rd*n(z4V%V^jqZY~hdgAo;^K09P?ld4f6naE)3UmG+Vg-;vJgB*y<!0n6YZ<mouMweV>PGH=m1OlwHB`i_?wa;fl~_m^vMj@<<3w0zaWZni!hB*Y5!s{RT+iF<lpITA;6rjP6d0hAI0$it+{7B@>b2$W&JC?X+POPh4vqugT&|a_RD&&19qbLVV{fY0PKp5fB)M%~Rg5ldu#8ml-JEvBS|iK)IBCkCuzI^m-F{7XXk{6rhmj0;PLPD*^1%>uD-2MSK6!)b(zp<G8Qo&Ytcb5lUtHW%)nHkM@=^j6zT=yHNM5=WU__&kaFs!B3cmv+G+Ha&Hl5XFoy6=Tvl!TDP0Jq%>yYqX1vo%UM2`(x67`L>-oT2;f8@NB<N&1OWl{o2TmX+T8;{ggzyn1tBqbh7hMO$ACL<oA)Pd7p2@~~hIz;&{?!ZkHE02us%45D-`ffmJgt;V_qh${8Q+(Zs48KxUfB!-u7u#YixXRhLTWJikY1~amE}l`1{%izzVzThZlmte2TC;J(FZyJLu#vl=GOMc{<mecHwKFGjgS)V}9V>{1`i>Fqv=aPZNZ;dmLMR;y&+TA7NAU%+_wVC}2;xk0Ol0t7U5OM>irz`ydCJDY6+Vonm$otHLPQa^H)NA!x=((y1rOT8wG%1#PQzK0wlzVCLDC2$h=Sw;l@hyOMC=F3E1Crr7T(7U!ln4>dvXK)4kRh4FUM3-a?Pljl-e(0n&%S57TbZ{rDn#)hc2F#tS#3K#KRY)J<~+GJsOVl9!40p`}DlG${w3LI+czbAtFM+`(2Qf`%J{#5jQz5pRlGu^+HD@n)X752lQT_nL%3xa1*410m?~44mkj^r~@3dRV-zHRcw5)CtxhbsQvc$|393KDaJ_1ZdxFM|9|-|k|0t_nNo@j$utA(ZiT8UC{%>g0M!8604{s4hLE!LFN5NGsiBfe)=a9IE#03+hZIV>Aap@zO(#R6gQLK<1Y%=M1g-}HV1GpkzyxR+1Psknad;@F0l;kCrbp?l)ltLO7>4y@7=}Hi92@e-J1HqCu?U<_+sUM&L^vQT%F{9avy^eEv%`PR7OSDOa4r+ZWostY_%InM>*I{&BFkF4UOj<u;yusFV_6{aLC;8w?@ps!IA8tPTFJ@0GV@G!X^TqCJto3BHZkmiRqR4UYOE!J-t1g<dB^l;Bu0~ECTq*ol!#BH3`gxHkP=Blf)3K7r}F7OKRb*ayVRtgA5GNcC0TloTpGm@Nh3@0vO-2Yr&OvYC~Z{k?QUs7os9*BJ{&G%^ysN=i~iBU0QA3Jy}Nsv*#sX2=SIsJ7MLy79@$G9*=|Hdq=`Q4;Xw4kE-C!mPUP|-$uyFRgXLA(`iT#@HifH6{cQf}y_~9_&DVem*+I6@0D?k^;hGS?Gt7uGA>r`?uh`HN1l$oOLPQzqgi;gZPWTXlrF_j2tgRqZz-D=Y`fs3_7~_e(;Ng2dE@7b`(xrV+i7MAtbZ2p<LXv88Cw+;CSeR8JTB%4-R%V@r@=#DLmX(ycaW+6498;~;x^0wITWhVo7mfbe5%zO1ERMcQ$~w9aB#g4(QP_SU<Rt76t!ULq)es!m7~(t<3=9p8OUDCoTGcEsBqa3VUt>&hbYyHE@^5P*oDE;@Nu-@ti@YDoKoDEHe7e8X(=V4!$&=kloQ}GnE)&ApFV0%>?$Yo{e;1h(%f-n>{(RcT#|zpj$aNLD@C6)M5vA(&@sUx5KpqYQ9|a!`I2$IBMiV|A{pbUj4BNdj4`WnPR6J5dDIF7s>ukIYN~t3Yf%R<yxXggJ=?VgUEUldc86gIn4h0<uxqddB*x5)`5zblYs~l;xZLRjSmg$sL&Sa|9ZQV#PS+*9A?NeoO*LwqeA-BUYM=fv;#l!?<tq{)A;T@f5%Vlw^X|<}VM~2avWk;6ItC^|E>~Wp$#)kd;9^z~s@!g|0PHpesasTD?)V6_mOWypk7d4q>KV6tLdv}vG+;CEEG2Kg?<I0QFGK9Bk4oD8l{yM7a`&I|#YXOldtVEhOPXh=D0JA^<6c~~SCBk?#6p4~BO!IwjV(+z9fbP$SENxruohV@6P85eT_(L_{2v)jk!F0#2$l{8cQw%4a`rMouKe07lt_Roz&tEas2!flxjQ`|#+Dl~8vx?_A=iWkKm@6#kOhy@eTrxet#-s%0kB-P^tCl3_Kv^T(X31{1cK@p1;N#O==cE|Og^6-&L|c|j_<Kc(%aGr0IwpMDihzO=U)R6sGr;)MH7lFW#{kOG;$=|Lj<2kX=2V2Uc2yYo3M{MzlUE4xpd;MWR2Y#@-QK6({NR4%IP@_E7q#SdUY%!y&fk8}v9n4>66CQ&1+>_0t$=`T_f9SW2WdY(cYz3!UcIc7|994Dod-6W+cdb3j~^*T)!cZSZjHE>dJGv9wd0;MguQ=TErLsp@uZ)&f1)xeLs&O;?qf1)=HzAt-p@0;?l7@rz_>1kov0m%zhivZj99B6xX`XG9;5wq%}U}Sj?+|QPz0_PtXcHxCk8swD(*0A`R<=xHs~ooQ=Ng8ZC|4Rz4^pJc>-Hq5}QdKOitV{sE?jeV=uda1yU1Ac+lN<47yLwA!3)cxiEUt;=#f%r88wT1$zPfpSS#nq!(0@``H~^-!dkUjkSB#Zzcsxd&K-{Mn1skfTNGH7+)9y)&>BcQ0V(Rmli9GZM5_yJ!mp8^l8Ox=?J)5Jou6Q&N|%^q1oc=M~<)bxM-nktd_xITl3#3S>8K5Sm6FJXX2wCSbl+RjJElw0oPyaTbVr*;an)URdJ>i9SNw({IxNU6p9&3p79<$)7+0;Xyo%k<MelvA0A~(Yj|7Uk-oLi98OMnLKbj2N+~}Z|DQpHh<Rufhcp}Z%8XdSv!1GmcgQhWXT5ctEq0wYBQUNdLG6Gko-6GPKaGFo#88x2D<$qDP-?#=J9qFnUhEA$+G!kKHd_F!=Z`~aGmmNRf|1`*{=r)^cN?ggtlGz)!C*SnbCTWZ)|RYOh7(81@mSJjHShS{hZe7h6Sf!}07%GnwlVf%2=j1qea7eHwKrr1cexT|uIXBPOqP_i2=7NEF-A}^w&d}kLXO-X(}Beo=_^`5F;^y#{p!7eYSYn2>e`qWIG=sFEl;CYZDPVuM=3$bqmoC$H15i8#&?=Rkx(b!J)djmC+}N1Y9v%-?ICREmXm^rlbSwI@s*P*KkQN0+UuB?j8dMa!B!WDIu5an&99__6JcrBeuWAy*Z|<w8YVc%Rue2#(_zopEg=TZlWYT(N^rTdZTZoCw;(&_1EXdl=H2yjh+5a&%c9~6#}HP!H2V0CK?27P46uU3@H`5~A!O8wzmab^`z55|K)mh4ao>tTPx(TIWqg)x;AkEniN0o(dvNDa0wCL~bcHLJC{377t5Jrm(*7jwB0d1&+D)OdQb$;TGWWmj#L|i*gOZ{JmQqCfXb~WgjTUybe11va1lsd}gz{kq)bqRRAmDWDLS70WE+z4sC9Vr49vl-6iD~`emMjfh%4t&|wAphxp`YK&2FWm4^C9Taltuc0t0bubGrQLg;3JH#s@82;j^5d{b}5RvnIu9oHMwb}^;2fwsyuiGxoahr+YxASMUxhutsyvPB0o5a8Tv#NR|OFNzGtr@YpN^+(Rgt06ZsVS?4#J37^2I%r#Yvy4j@3rMHp3jWP0iJKZ|eVNo_wKvqn`j)LlYWiUK5{)wAaC8rFaAQ63cZN+2-w4_{2t(D30K^vqs)<@M}|kG^l&Va$UW0ES8h=0sm`dxQyO>4-{C`kfIIotyh&I{1oM3AsJdM|qv%FtnxxcM8*`Vxg*;g*_psD8zud>dyyK4$m-WlT&iIuZ$sq2)vcyvzMbWTa1Z|o|mw1>g~(5_QVWbVNR^l{sm$DOUpA!6r#%{*g!F%P3VEbk7rRK)w*Q~jPZGOIkNgO#B?1J$Z$`e&BZ2F5?U%<lg?st)(YA$^n4)$x(cTwLd{&ivv4pso(#T3?r~3pAxoV8$X=k@v~#;S=SM0c*bcy?es@T1#syG0!`2}S4@h>Y4+C}4XXk1dFDoi$S^k50OugCio#}btxOA|Ufyd<wU=f7f=?)c?0U(&<d%9P~nnR6CeezT#=tWXS;GSy+2;b~^l6OQy<_7aD9f?X84|EV>`g!>0h1!~A^Jpp(7<;(blRXe4KbIQ^+l=Tid~jC%U=E_74fBHQI*-{ir&;VLFo%RoA5a$5vkRbprCIEMqRQDf$fJHkM<k~Xw4q4;C%g=>v}OOkf85)ol%=iXbu$Y!eGmRR$C>v$<En!#!WHSN4kOL?see&5`XPMJlj60x@Dc6e&)G}enSgl+RRXGD3O7y*!r!z&I!1a?`%77$Oh!YJ8Wu}Q_%awM7(*zXm&mZ!`sUuy122h$NWv$;U-of{!7?2NXJVV=d)5*2=X^(wtGbVBZtUP`5UQ;3BD@e#=<Z5tMfoI0G7c9KD2OFlVHMy5o{FxhZQhR$EBgR;i&5%=<M(!mCph?w(-PxP$y#Bfyp(W0(vW_HP)KAzDJNFHxY}C;emu7ruH-Mu@5&gW3A__1v>+wnN1NIJWEQ~wDL9+E)GN4;R)Ru`dB;+Y5@|_2q=c4g%^KHqj5CqZp9M0=_LIod@obY=m*r;k&-A1APj1Z(HOfRqyw4q-1diSJ`om*_^SyK%a~xBQ;6aG0!{Ds}tCS4CE#*arHQWArRKbOF%GNo`53u#d$>&g7HKStet<J|4sF>NQ3fLO@WLVPedP082gB7%Rahl#+9Kyq`<+%dJ9G-|8#t$$)HBv<>Jf5h^&QxXG7!^o-xAfw;43MakYGe|CLWDTXu|R!9IkD20_dKsMGL?L^gxYvS*pIti^}Q$S>6wLtz+0ygvr+Y3$^9UV{@(0Y;=zh<CyHMLWSUEyv}%w<L1)L_UX_jud}2|AE!@dC3%jvc-SaV!)dJ+JtI;_yMmeW*0S=aw6)AzW5U3jAz2arw0}N}06;%GBf>=7R@Mv=hBcX_##%px+Wf+RGlB`Z7uPWNPnokxlcAZ(LXe*?N_z2QpJCS5h#0-|Z*$HA|Bpk)gzzzr?5i?;cGerYHgSW?==^uSNU?WE$Fd(5|ks=gcz@N_BquHx(UCW0gga~_{IMTgJFIzmrv-1xSWh|*V32}!kDb>W>w7z7tzgdzX2)Dkti3;OeC2*9UOSce=>?(T@XMBIuiDYZ+Xlbke!hV(~0*w~Fv`nCy3ko9QPgLrkqd8MAe_3Fe>(<1R3hjRsS%@?r!M$*Uup7F-j5cme+FyUF5A{6uN;tES!%Lv&NLo-=(&`yL#P05Cv954Cfwu}#UA3G0He1bgq+eu?W{ZcRo%KiK5Eq*2AVdcXxM&r_Ibj$Uk0;QVS{HU=nQv%zP6G+OGG3pFf$_n+m>9hY8)|uIzw+5lznn9;ZDx&6*tGp#wBbXQKdZT1`ALpRp5qvkC9zHuquwE<lsCIF>l>T66nHkbJ#-yVw~>GRl}v>fKHuT?7hry9)Zyg@Ak~A3{Gj0?gXh{yFHm1sQK9Q1*zS&P3dDBAeb4I_mkS3l9<4{`d#RXd`Drqi=O=i}Vaai`{&pH_A2Yxz$)kCJ;jtT&EWVi>{|Ze{D#3N6RIcR2dwWk^S}V>&W1-GX#ORP2T%xdbK0e#jRt^P~q6xK_8wEmdKr@J*RCf0F|L+BqVlG0Xw;?5{=oRyMM41jEsjm|z2v^vjv)968?)lvP$`=8|1a{aF=?>R*UK+2MgGjMBFx=VUbE`~GXig<}`%StQOTCyd(4oFBFTpvQ-EsakPyD-ze`7hgDCPky+c4MuF3&O>2GC}c=oTiB4<_9p*MD=S!!YZGV;U9)VWyt?2;Z^+adzIlJm5ubtiI$TTZuLh?;&!YZkjv1r$nQ{AS<Ovi(|MApj{lJq?G{v>(T>J1W<`=uTzXf)dXD9GHPYCUujMrSvNsZIvJglWEJ(!t&hh!VoC)-JCJY$Ff^(D7>J2<tIfs5x~`5bwS%Rmk~~HFBa_pKWeRaXfJG4!%&~X-6*Y-m%@VkEGp(hu9)V-LN$RQ6CwQF*&X7KYSgtvLIFOT_3ter#kOvFX*|5{kjy?dfV%S5vp*)bV1^2~DSIRlJWlb3|k7j!lY4_1x8H)fPGQJs}XEK=*wWSxSa4!jq70=gAj8<IVwj$FYQ=YneE$~Q(LoGx>&I%k0Q8r<t17v8@OrAUtbbm<3*^mL;^^SYYcoc|xHsR*wGu(%a$>?1p>g<N42e9?u8ThE2tY>(QiUl?KdphSpYa(b<F)C6aQ4-$r1kp2H7%&wC;Qi5}{2<S=LDEFEd5=vTws~kJ+qcc@l~`UMp^l1d*;a0<mBl1T>whgF#RE`Y>a%r^@@^7n;As&#zbsrl^|O^~!X6)y_TBZ~@YyH2yfRT-q{R2*(CbrNQsc-g$mcp4A3u1ZUN>jvVH+o<*5D-)d12Aul}r}d%&j?ytUEZ6z%acJ+spBUHp=-graThK?3iGc=GKH@v6v<ce2yDyV2`?!F2u*rq8p4Q%)F6k6O<}>Z~kR1bkOo{K_LZn+9eu5bAmKoU<;{gH)$E5JxfY(<m^8?1qY&t$`!i?(33*^0txo6>pO~i5zZaRF%l6FCP;P<%1-I1NM4m>C-L<`G<5TInW4|6O`0c4o)#&x#Gj1Nd|1lrbBOCShw)`LgZYEzVe;R}zAY7-5EQ%reu0b-xWK4^nZ*x%0N<mih9-|E)G{{PeY)@wcJ?Asny<Ut>4Ky(_wd*gkf0fWJ|Y7)vLx5__M5WTTBi1dum*F}5EflvTE~Q5=I399=@m@(0fjlbm3?k(``pZ*Xd^=OCKJx!9*v6eN|QEc-`|@9I-CjDIf6m`byFu)-Mm|Ev%}S~97{4e@8Tg_EcF!n<1hjd1B#1IgL+F-N3pmTI0fHVA0%SSs(f~*B%GLn`+R%$el!%#%c^ee+I<mpZlP>ngW5TahirY)wZ3OcF5`qhS%<PclOYHtU|SL1TQIA5pvlpR7Osu!S~I6PTeF=tbu>`5HLuy;KK$4A`VM1&=k-wN8>3o}IH02ek1>NaIEDyAM=x0^X4D$Vpvbt4F=+Ko!+Iq+x?kUW4k7eUsng9Y4woxs^Qz}=IE9z@?7tYUV<J9!d+lAL4p-$GdjxY{lYb(F)0BJ{<LBWNOfQ!gTcDXxhzutD*h=69((geslg^l)CiC0YB*#v80*jp?L^I!FFTJU)!;g})tgX-u(8f4L0dJfUsB@n=?}$ycJLR&og+-2-1#hP>NkTi{I<;J_Qkem=o(Ql$79r21h?){#z?<Ro@LirI*-Z4fw8XE=Kdo0{cNRF=Bu^t@HO2rf-CR{`djq!gxHjVQ$132T!+<K%+F83j|0zyCstj9(4C(Z>{Mvd^yrpQ5YgxKVof0m?onz^G)OCp#Z3q}i^)=vUU~pJkme{2{^4drPNfW>0;=aL9SYe1231Qm;n%q0V$9vTU1nLMe{tDF{Lc1wx245PQl3x575N@($V<)Ils>y%sIyc@!LAnl^R;WIp2EXc3u$rGx7RHEiY~R6%O3xWm1kYUs7W<|<txepSG*#;p@olELkHhHsYa@wyQQx_>?g$Yh)G;yMf0UI8K;dhWjmK2ymG3XrxxLozh!t)rp*<AcUv?3Nj4@pHf$|A_H6)f}I8pepA<XifqBgL3BYFh#WlR8+XreNfJ`Q;otN8+2Yf#fpz5#k6_5jEuB|VXiej6w~00d7F-8wb;Sh{Op3o{CJ!E~m$0D<65XNV4Kz576c>={TC-;(q^jruyIAvFiOvmrnS$eUo|4E&>9CcnVY`Y>TvxmZr@%kXsGCKB8Bdrxx^rQt!pNtf5HQG&o+X07ulP60<fmf*C+tU1eB-R4*?mjKwiJEAW|OoTQ7n<h`a_X%O`Sv=xP`~c4g#rowjd|*!yqOUIJVBDI@fqNuDPx<@aB<W243?zxhoo<PRp(UV|&G7FaSMh^WXiqe@M@2VLF9RQoGDZ$jbiapWL?#pW$10y`iKVsT@X`@W=@3hy(j?4IlokO@!5V5W_*{`D{1w?(kQtu9J&}zUuUoS8{M!h@xl7gzHC&iD4+(Aii-P5JMaGlgD#yL&LQEMLS)npnOq2|6mNfmC9PuW=02xMf^s;cTJ*PBb>-{!mi3*>3H6zRp2+!G60Be@frG(dU@FYRBje-NCm3Z`bN@p>#jJ+qO(pY8?5MT)70NexUXzsj_SanmE#EN#u#tn&8$^v|;OWPFkJ$1VwO~v434SO>JjQwD@=M_^Nb2bZuW=E&&pbHoog3<tmH5f_F?DphvI5Os*T!G5Yr+pvX)#E-52rC!!+?C<fHFjlD<3?N4J#AL#2-FSUbiyQYP<V)>D&uh0p{IZD_pmopj+59sJQ-Z)e=O=XJp2F##l6g*gsCW`&gAQM^7=!GNr~g!7X0klxX;6h@|xgQa@S3;+shA};RTfbn*GURVp>k-<FjC!L+ao|^<OFrbB|2O)(EJO>&o3`3aKKqn|VMz4l}{q&;uhem(+S7V}b<sS#61=_N}LUR|{Wk)Pwcei@Du(_q3cn+I#I2sOrC*cAHj8F|~yLd0Sf1==D$aI%EgC$zlDFM4`!X(=egm)Ig)zYJj_On##H6$A<O`bxVybWr+-}BJ=pEMPq_za=OqGD;fgE2s0j0G34J7GEb;RIhXLHXD5hYWzITx|KKXw9G1S@=H%_4Gyl&CZuNdjO*)*jeil=DN0ZJs5cKeDyD!}V{}(NDU$NxDU6UOh+bu#wi;hqw%=pykPs9%5qqFILPmD34@c1UMPTbkqe*FNBFWNna5yEm37tn6y!F41kGW=uZu)49HzgLFA)YDecYJWq<yJW)^kYONRfK7L-3<D#OOjuebI8Xg9)w|dEK7j)j2WYy2T@4SEh7blNro;L=o3gkX3n?r8=7h-ncNMoAUH_DmF{>o{q={t3A7F-N>a`AD#F*B#7}<Q0npv@77^vEMKBumjg04bIvO9Zn-3YD)yT`Q@1I$+PuOv3>YWNzD0ZiJ}#__enf$1R4tc=Nac!i>4-AsdaTO$Y)R71Nh9{6Et!Ku_CkN<kT;LUK(wZVJg!kC%Y-UM95cjPm;CEMw*k%|fmG*0Uy`Iw~`MCzQUq0LCR#D1^V;~DE0GPl8Aj>ykRk7N$$u=`)3?Iyoc8mfl07I}YJJE32d1Q}v&e{E2<H><n4`*Pd<62#WEX|5UhK05*C63fXE+x*d`UJ+Ra$j6g7X!s_eW}ZjHA2&(}t1|}fYg@zhw#cTjAXsKzm~6mbd8xH~@FSV$V`x9bYRZdb=<aHMIc-z|{MY%o4w7Vh3&-;7fd@sRc<+&HN%b6No}0e>PUFF{<ucT0>L<V~*7aWy0Ce-lb6F{#yAAa#e3tmqC#`zS;jw^)uEmw=#)XWSg0*$<9QJ;OW))-6^LMpcRaK^FHs$(U>6EfClM?Y<h){?KLgIQ-Fmut8!Yw7ZjnT`dLCS#`8<3J(OoxAV;_nVLIpcD^<W_V8`Ct|zdkr4|YAG~iz62Pm2yo1CGyqSa>-0qaJ5i?dYA<|d(;NzkE>{)42@aYJSU^X7xnC|$7}>a70zf1n1!I(W>DrAAgSQklS1K@POu=BtwokKRU8nR61M@uLkAn~@>24VX7}&P^iuXPn$V8?HMTCp_9;Mp~Lqgh%CRu9IFXoBm7RS&Ve-W^w<Z&VF2WOM)8)clxJghgobDl$)De8N`8WH-!uGNYFyC#NMwx#*HI}3?LU_Qv`18(&iRD=tiv&0YkhrTl`p0#Aa0%srM#s;lcNKe}$42{o>10Iia{uJFm4@k}<7&yX4>XN~(o^Vs!<0Rua&bUT68?;-ujkk^c?$<w;M-z^oOaMQ}Ez=F<zOju2CDDI@sc7}qWYD}TKrA33b$#WOk?O;CQ8$IRs@hBj1zUWeZQGjtZzl7ss={!GSJA=~GmIF8A*bJ@<pTCilJ<YleX^y2k+Cwwz!wE;(-kZmM~E$bSTH*#-uI!(^-CvTFHPFUdRccL>_ns_Br0?VB~RrFTYwE*cB0o&b_e94K~icLVO|=k7<8!1YpSm8#PWH$owv`_$N{zsjJc#Vg|}_|O+YzsFjAvWoG{&eatpV0WIJ42a4ySOlNcgJ!z~aUczas4ms<+CsVs1g{w}#cG6YFYl`f7^t^sL<GA4Am&a!5B7=%mNw3rs}T(jQt7Mm9BblkjjG>j1r=sK`|*mARP<Tg^m3oB{WC%q^K1WgVE;f-pN-Nc)#z`x+RPH~6Z9u*0vZ#4&^=nIX#&=b_;+oORCoc}CBhWMH;Rwke)q$+?X%D&ywa8N~SEOWFTSxt;NEzuK8Ay9u(8)sVuOCKazi8f#gXe6uP$ZV}bkC+xk=fd1#k`_Bv3M4Li6;Yraijga7RLALzI#=>?vOF8Jn`_;3VrH;wp8*PiiutRd@j*gn{0aG28G`1Z0q|9(r>9HLC{p{<91Ilvp3y_yTWfsvk$_7e75VN@m{;?wgo$c>2t3q7-S@E-u%4EEqcq6G##W0+`}wYA4{+Y?>*<OrWrDs$dIUh_+2tjrxjhA60{u<WUgt+L^zhSu(gmk{XXdHrD-xz`)bXDzc@4vgE?mQX5mJ5#5}#ab^Xf(m>yfUjUy^zb_Hu27lNI8&Js-<gTZijL(co`z#@GgijcypF1#}N;;-I6LEASUjxLFHw)#Z-p9(7T*+i!PfOS_CO=jkx7v=KylBsm5Y5@ZsSYepq(n$N}wAiuM1AjjzYXxeCnwCjm?piYMVdT8?%MS?T)#LV{Kg5H;jBYc1TG>V(Z6^?u?_Gr!XiXwO^v=xTxOkgm`5MzOSuaPv1fH)TVZI@#NaieuYE)CCAMP;A#YExJQS~NjT=}c~}MEiGE7vdqIy2LL>5tgKM4clrDqie-uc~|CBIxnWN?3_qoTfZO>Le5FFKnU0f#fGyy%RtOTdL;QPwzF$MTW^z)nYdp%^!pY6&pcu9lA{uRS0tBiY3TD_>uYTnG5yw!SY|Jk^Gg+fSmLum8FK2mZEq0P0Q_U(HCm%Vl$Y+c<#P?cQxg2KrW0FH!FM>8|IbacZ4!r#q5YrPvgH9UBbr7ukeD=K*DYZ?LBz{TCPCJ#G=UBMBPiuU#m3q<QBwKSmb%yjl25ZAIBVo*DunGQ%#EY&j0<>_dU<fvC0k|2s_z#~7^i*{fqB>nf*ip$_Nj?@+woo`0vz{;OIvWQ*`ARNzdy7hTUEpBDZuEUhOkDFK$;qYkI%)1KEUnA*<w=;p8o<?Rm=+1BDPMa8-qDVZX{LYu>2Owz)q<GIzsjKU~ci=2WT$}P(<MbJ}s3|Gow=<iP)ky>bqE=y^#cJaUy$(=V1$lyJSwm9|t$zL%3%q=cS$%awi7d0vhsN&}l!wG!bB}e@%C#hRGLLF*st>{=nj@*{hi7)^r#eJbt8)k5Do{p+&KU|G(Z*qSfk5YtOG5e3k5A(TifjM#_K_p}ujakq?Q=cnv~N`hh)Jx>)fnor}JH45wzyVmAT{#F_Hq^icyZ*xwNx5XdF;rUQitX65|x%nLsL3w*~P1xnBSb%LXNmXKP<_}asSOA{J^;(`m6gMM$q`BQB0NSPZte=u6+o}m_$z$s;;$WEzp!}cwfIpriu%3%up?Y*QtKMe{YiwW|6A`;yMbFKuaV)6ryVeb;Cp0&LKDL$3@aGz6^VsW{uucHE?OSYYh9l)p<7<|5?ArD|$9^X#j{OJ;T;u}#=3=U^94;<t*KHGc?<FHS<TWdwbStZ6OXhE9w5~(1u@ig3DQvJVuggFXllt@n*xAWvuPgV<V?VI*;rKX;tCF^c-y}U{jVkrz&W`6^5UCC;NtLVhaAWj2R=P<(2>2*bn$oFWbo_n{5r=5~}Z><@IgSOvW9sqo+ECr0%7Z#(YBSbiF#%yz~%&1GC%2E$%7#mvQ=O4l|It~}~oY$i*C4%Ws%Qx`fO@R1P4VK%p?`57)fWPDiow4(@K0JaLfmwb%DoLC5_d4BekbYnZiu#3pKV2%;#wa7(SeJFjN<MCIG6sknQ;8dbp_qek>AP-44J6W#&`gWWnh886<;JY@aX`p=EX=}=0KG2TST>@)3jO$znhKJ>9xS(-y=RbK?RdLtu~rsucm_8kv0^yqofIG~%LL^fYAgVM2Zu6PNG+7P_nfD22p0G3=&du%XF*+K_0y2M9R~s9>B27((Z<W2V(`|8Qh~sd-@niWC-#+-r~c+6yrxpZ&G*<{gYzoImR3g^bNxz^*^{-~1;SX*a49f8UoVo?kKA50nbF_UnfXC#K~TPFNyU-QEhQV~Ix~(`7Y!5$Wq~Sy)rymOC?5-_@4FFtUl5ve-ww;n;F}OHnBR89gTPz^_X%(Hh&~lrjLc?G?k_!BMZ#_?Cks)`v3^wC453ItbM+VD&2&SKGqArIGBFm5?b^)JnD|DHNmf+Y!;cLYJ`>y)E(ogkox*EnkRWGXga#C4Fw$BAme@KlKZYU&uT-ycQtUc}qY?j`xB;d%1Mj>RZ^a^>SC4R-{|<7W(&tqk*s9HQXjZ=34BDxc11&gMOa8Li_lTN&f_Ox^+RM(>kCPPKSQdaE7aAkkf$39l=XsT&Xz^30UY+~6&zX}Hgm{zd;TC)JEX$SZg;#}}G$5X1db#sxu&>&Pz8Uw?5YJ*3I=+onx>hYI#nT5)K=b>_QMjj!>n70G^r$Eq8Gqri9(2t^Zy2NTCQJD`blk#Qc7#n{*U)2R>U+Nm%9DC9XcUO2utKQfUN6zu+^uzR>6S2Ol$@vJasUBaas&ent<hhTeyiRW(56EgNMf%!B7QXYko*+@wMUvQ?a?MbU%4v9kk$^hNDmx7yXHuA539wpQ!f<>1yg8Mdf#|J<QOlcA`f(NKpm&B{2i`ecoToxyPvy`m-1;N&h%il6B1gB17+9Km>6Ga=bBeAZ!5?S91ct>2;xcTla?Lh41?srS(%TlZ>bOE<S7-E-3jA8^X$ZZi4dP&3I`%NeZ=fxmS>sgDhRgP@b^Mg8WfTJ<Hzd6v3T74@Vn`A)^|Pi_5|3*QJJ4gCs5y&QzirM6WE4K+Wnq>4-aa$Kr&<k(LgZ#3Bnc?!*GL%yZeK(cN6M0-^!&x)0c&}HU0!02&dB<0yCa9hza_}Rz@@X(8D_mo?!9)>#Z!-Dgv&O`U*dg(lrdBiV!V=7?-62bry|VO2u<n-dIfm;2L;dg}TRG3$MH50mzXFNZW70qnEB3ZfHx_?Xx1Xk{qobS`wy@x;owF?kJ!`2Z9u)Ok98G()#SciUioz5eqWUYc_En`E?Bs_?`-QTj^y(Ia4X$V?haiK3_ZUU?ny_D4xDcoGwu1Fqj{~k0h14GNGvdy~-OLS;DUbcRFQn3^=RKuD+xEhu}pzW^PTOQ;E$A4W_h2=)r4VA<x=+Jl~y%(nUuA-h42j^n3Kx&n%oM>>ezoymN}3-hTKQHBB935A^GEOQ?pp#k*%XG)KXs##?exW(h2i1v;pGFC9Dfm)-4C(2%|dNQku?E1nk<2tM(t^mD+R`v(*-?ta6+BV=Ddc(~WbGMc~PGo<R`P~N{3Smyf^YXxm?XtK8(Xv6n~pfor;4pBdnFbfw<uUHC<x`+&ALS^rX2uEcZfJW9?{YLQggqBnHXBxW6u2Lj`m93vj=HX|atWui;08#Re{SkQhlRt+*^^(#8m{(2B`H!b0l=Xo>W9vu<>Y-Or5Q99~(AE_O(hq|dC~8Xh$N$bIllrqYI?5`kk!LZVy+?BBj^leD9`F{4qyvz?J|QwCd=t#Y4ua7Ba^<s`E_*mOF(~O#EI@dF{X@|%IVM2x60<5!7c6#Y#6ct%o!bo~z_Xi#%}Df}1VM+IPmY)P!7*!N;hwe(iJ8DnA?`)k5+k#L*=D>Vzi<Zho=dM=5w>exit<BJAK`VcHmr4hAT9L^{T#*QtYc@Fs|&gq5kAhgka5roB&kjNi8ZcJ+Gl2&2+>C=^-2FngDiiRK)+@ETgvj&>VX_pOIb#FkH<1LG}m?SIdb*RP$?84g{1>uy1;osBV9}d10WjhJ*A6WP4((Di;Glihtcuhn_N>OWax&iS2Y7-qCZbQnom*+5`N;guLPl3QaYiN?`_v;%?$b|eDOF8e8j#ni7X!7cA!3eTG`W3vw#5fy#<xK)DGLAr~<V&E^S>!BOX4fFLefQ<H<k&LIvTR261q&d{>__Dcty_H5#EaC~&hJpRkUmU!l`3tZgcv4Wy`Frjd`rEskuucrhv%J_=52Z0o1R!i>j1nbaX7vTwN!9%zX>#jY_@<0V^u&6K#iY77{AR39hIhgHnagPcPgkYArZy+w*NTLW#hahCXVz?^`z+vNoRw8Oc!FO|qJ^b;PmYzsC}5+n&pG;X!{{z?w$F5jDThajqG{9%)2T`e4Fc7Ecc!rw54Q5{ac-c&a~zzXFoLA;m5(P}6=XOC8eXH*bF6Vg)5hhE4cg%N)$Ah8h-C3mcwV!v=-0Sd7yEHxO=Pp*O?YSWv4;U*<efxF_D2loii2n~x8J<A*tK%^i-Qyaw0#P*=ECX9lXhN%H%rT^>p#NcjF{~tpbRRzXlP9;W9n9|m76Fl*k__(pY^W%#ELMfZzT}{h(<8MHa^$Y?<1L(rfK^Es+vn{+2@DIiS0*P#d?J;6UHxWw({BNr|GQ@D|i~x(zJJR7p*%M+Gh5>!dW+e#zT_g#EznIhsj(zBV+dqdm;wn+InZY!k99`seK8_43;m3x{FY()0y-|2?sMQ2L;nAV3Xhq{;r;m1p-R&}rXBEonCypWit_Zt)?*SNQQd?KzOyBDYwUJCYKsz+3)nWix<+&yyFmmoDv(&7ImRDdUdDqZ@Vz}xrJ5>POKCw*`CRoJL#C4=Upx!yHBW{=wo|aI>N1P@Zs~C1?uqo<SmK(yPc~Gd(Jyh^Yt-e%r($0Gn4$R$vq{V^08Ve(O0K_xDdEZ1AX0yEiU2eub0XE=#_N&f@Ts1A#8M(P}-<^Zy>&^CTxN<a?CB8+8h2E!i24}6WZ2>}041)od?3Zslx;^ZDQ50MkIx3{-Z1{6P0o63AE2-XXe$KMfhbAJRV~?9f=j?xCjaiTY(>!-~g4zDWQ<b;&Txs#w@AmYq#!+3E?tW(q`QO<0a5g3F!VAbLs#|8J0;VV_-lm?hZXV^i@P+>@wd(T=7=xuk(qMN#<jcnx9OX*?Bu{Q~t-;Lhs32kX;feUt1O{lDjLiTrcH^)r1=i2n1wz~!Uo~TU;cB^`IA}I2Io-Kr6L{=In>!G_#FkH4*=4VlRrSo|Eus%!-v4<omEKlwY`aO5Wonv_5ad_7J_3KtH9!9P$japJeW+VJx_8JN3}gacAlj;5Ef5eC(iIsEEJ*CTC7qk)I^@H)M9EQshpAWRHsczi@rmQCzp||^ffu6k=OM5SwZ$a{FPsoO2;9}>Rzk8YMpnOP!IAhnqE8P_b@mVdX5Oh917%@W<QnYEa{YqGCs6)=(Gshzz>1CwXC$ZX^KC;eAS75}@~YjF(GFvXY$AB@cLT<me7T<;*C{8ff2U(rcWA<bEOIF>Iw;CKu5i-ohOUP{aFbP*{Omcq6ab0u2}zSpd|cIcRdnx&q#)r0ndhJSMWFecfu!MZkMxX8jf+5Qzu8UcAdzAqi0Cp-nPKtjF+yAo#>8m;@J@9jThv5`_F6$U`$~vt;F{DeN}I-PP=i%oo3Ke8!$WW@$smR~CRSjvbgsuL-$x3nZM#u#a&M$+0QRlDZQ!U8)2=mJI6AC{FHbr~hmPkTq&|tY$iSS>sa+pJv2B=G3!Ra~l)Alm@zRRRK8BXu<3NJaw7%}QpfAsSNjuSObUjU}_m>>4cWFOO9SW>-6Hk7vWE2sxn^*`i(P<3`%QaLzyViYP2)RMW{{#;xu6|fAbU+ZkJx>LSDpp~j*hne_Hd@wXS)f>@suL7J@8b%JoG*eX;vJGKl>lGgw<n4q(`%o<fcn@_92)W0-LVz8G0g5dw$g<c6(~6!BSz9+_{fNnZ@_Y}h#1$ZWpN;4j9ya2Nc6b}5!^T{7=rCk;+91KgS~NI;YW<vT(v!vm#iI7m}+OSvQB=mz{Xf8zs9(dHv%gE5t>EJI-1(AG5X<$;&55l7+dEW<L>(%#`;Lo!#Jz?LtNORJMKy0=_@AG3A?G9O6{kl12Oj1DJIBy*%R$_seNKe)I-FYMasV2-?O_?{Sk0SjJ^*<jLWyhf=@&Ny-!<1rl}akgbPnSeVK(hQH0Yl_xQ7)7z--c!az`rTY^g!-~RKblo3xyp!dJ9WoE*z9wk%M{_7yTTjzGQN3_~Jr=<vlC1wq&l355`@UkI!SeVUfV}Q`6PlJj!KuncD=p4^zuYTD+^XS<36a$*aINAMn%6JStWiItpbMXxt!9$0&V%uUx#i`vg;;U%9iG!Rqjw;hoR*9vW!kWw<C|I`aVlHaHzBtmiUUgsm3`8KRv}FM}se}qKiC<nmUsZg?ogUueeic}8_lE?Hk-MQ)Vo1zTXueY^?nko2aE!&?O;eQ+sn{#p@@FH@>)7DL_b&F?)*45`7goj?E6lW58Yn6Z?w_^sH-|In+(8t4L2hmOD331>ypl}=Z#@yFvNGE<8q3ReO+C4hr1c%4!yBhokAT1^;W&?AHbpTFa^ZjSAWKFqlTV7tGP;5YGEwmx7GIe>`k6ed3IS7cZJ`9N+^H@v8MS!g@KJ*=2AyL`Yz7(VFm?kSpD?8Pmaeo=CtDK6i%seP=ys@+MB}sNnzkxdYJu#3PLy08W#Sa)F_LwEAHZ~@$=@&h8P$!_pV59xpR`;6(n=*9VA}yO`m)6+p9JpM^=2r-cu(3kZSiN?I$DAy7*}aq(Ys3V9dMB0Ul@v!Qc*!QjDk%6OJ|gbCj{}%{x8|@d_Vt_eToDzpa;EksR(uoQG}Kl04FFuM#26%=v)5%d-s`Mfg$K;iyggtKnM7heeQ43Ld_ol{{EG<aA$uC_6UV&x0MD8jAx5v7l>%+-{Uy`gi5?Ker+}3qX%Dj+2<xf6qBq9UuWGenUOI1T8YzhGk#+nWXaNf47BK&)lSN1OK!GU<Ch74L0`6>c@aRPp~u`kw&d-9%l%~Z1g{Dd>OZ;wpHl>g`JV5nP-AD*g4vi_MllP9juz<=is;H7VXwHXI_>^5*jR2RUvn3p$=7H(H7aMoV7<o%VHy-#-4!pHy`56t;|`8c{L?Av>CHkQMg_&&Xr;ZfdF~nj|GS@KRIQ1{Q$TOp+O3Hhx6l4sLK=h?XkurP85Is|6vK)FCY1`7j(e$TNM?vVDUbY(?)z(4m%<yDUAd$q&a}@E1<^h2Vc^-3C<IN~vS!!5tvg5Y&y+QyoT-D;TTdjHg*0KFaV7%s;jHR}gwc5YPU@coq8lxivTF01$$Z*ZT&w#vVFlIs?MBY}zfsUau`u=VRDUV)P0=d&UT>$|z;kqS(zKE~VP?gr$;jr8G!0sbp)_b~|3^#;yv?M*d2D_peGP}uY-vM9yZKgPDp3192=}j2cniAe;-Ej|K|jHVS|apTi-q+~Qwrw(+q&i>`Zz=wyJY4Ft=hwJ>eq?`cO2^dHVtJs1?fg8z#W;e(jKOB$5+cROd_SI1@77C&Ik>5wOb+YVE4_<{HHXt?{9Ok-lY&_O0!F4ym?uWS+24Mdr3ahbYc2|C&`N!P?*)=b4u2+P9x9*?KleN*G_kp>rfQeLL=Fe65q*XPo*<eH9ndnS)*S6Hy_UV9{k9x&t`RTV!PGYJA=}iOp*6N!mU}h-H#(uP@3TM5<-Tk2Xzcuc^PN@pt-xNlHwSsL&Iu%+BIK!f%r8rq+>q*WHK%;!NDsmD#6ClY-P~T8|2O;x#$Lay`XqP8xe2DY}_8h@(wib-!D*}zy(D&h@*S^WNU|K{9QmiF{Q*^)P`Ge6L(Fm&?8zm?Sj}kj8-)@IH|<+c!M|AF!aF=#bYFWSwcQdCq#<WT^!;k3e+zT9wv*Q>8$5A>4a<^%=5LF2ySDhYiGpM4F}sj7^b;y6RdKSbQNs~7WB1P)5{phI<*yJArPyuS(X=A=n~SzhrH0b+q$(p1vuvpaK$rvGJrfR8Q+p%dWciETE8J5Dot6`91U&i^V-<uWEC5U1plZQx`!`IbP+CmD1iQ|zJL5Y4|k9#?$I@&>&jnkITVBm%At-cWnvfnnb-m1;Nw(|Gg_0Kb336ovw(_FjKA8BFxO_`%e$I1`24VSb@iw~cG-#=P`&7D?Iugal6vCp)axrRilrP|EMHiFW1~R?5794+F<`~kwC7>ra5A1}iqHzt%Q=8RcPhj%&<+BoXiR886%!D`g^thu%*YJ~aPHz45JTI<`foy#5TU6-S2-5c0P=?Bfmt<k@bTM{9R_KV-Hu40h>XK@gr?n>9h+SBKVJ?ScF-di${Scn0{hCNRbDuPc)WG&G)ZAnY9cJ((Wfu!?KH_ZYtm}yB1cJ-o)@H`rJ}nnNrI?#?{8)sPg7U%%!$A`5Z9{8><%ef$yq<1=h|@`2}hK;NwFhI`X920y4Y6yW-u)ZwNmn<Rvr}1V!F55^^gJ63VE6piaa?zKzKQxjg#LD!dfmg;&|ajVf0u!Rs(MK32|v%lzJ^1Pcd%hUMsIsyLgdw;~Yu-D2HI+c%vPf9P_Y4Zs>=RS;qG@{}$t(i=^B`tHfA;)L$cd<d0{`u&A-M`Cj|YFc~@^aZxLwRZOQD!4+Q=7a%XzeKrR7Quw;NmkEA?hdzY~g##mfxVA#Ygd)8J57P<WaJO)9L5$;Uh30Z`9DOyUMf8SfYMVIh5@jApGy`H3RQM**!}@!-Shko~+H8qk!=|lto{E#lD7GMHxKS6L1^AnhLD9)@nCsxp5B<_aB44sS4djN0FQV<5DGTGP%dw(^^MrU=PISm=YPEn|*9(<(8}>%Sbm*i;-B(ymOXrh)>z@=0ob0FLyl-cYuiqk{{gAv{rc7ycx1gu9{m+}!rgUSWK#eyBKym281@b2`Dmlt0ju$MxHNMOsY46>p=DQ)-ltuRm?65}%!6U(7ps0&;7JVO#w5Z=aoq@1Px~**K*c79!z0F7_JIJ{3vjH$Z%mJg8)Cbh_OZ$0HW9`{pWLZBfcvidg?sy{by1G$z9#>D4*Pma&j?t*@F@%RC6Z8G36}!HNT2rx@Ta~&1ulI}ZY4o6+_Mmaxg?Nl)*~vEQL2P4rV0muc*L+Z0S5&^LwMKP)(n`61p`*|Z+Wu54z*+dNN$3>m`r!n&2dHZq^wJtf74_Dfs<dt?tlJXPP<IqW)IowIx3>OmyUQ+xrwOF=Y1|r})De%U47#B1uGH|Ssux*ajR@-+BZByjzrx~O*<ad>&ueOVL|g?t03>Q+cSfml)|__>*5~W77`Qd!;oZNRk01Ka!%+KDgOuDX$@i<~FWb1EXaxq=#znS~EYOd5l&WFos*O4XiQI(xVtVG|MkX#4<yCDS-)f=@MPN5)SlZ#`6~ZG4k0GH+i^fumn7<FKk5vx<nM?J4MwZHW=iVrXG>k-pqAn7?0QQs{LSVFhtQ?BFC|3w$L}L)b8J4VhBZ-MlXu0Jt4Lt@`QvvN_LnZ_QB8vvCN3-f|Y1*$wT3*1e@5f<czhk*tZ5W0k4&M9&K@`Q`OU0^J-%p>fsP}MtZuP1g)S0}+P&n<wTQF2u(bIbJSpW$wwNMP3BkT|5I*M$aMTYXNch$v&5+zKzs*ZRXYXDAzfA*ZsV!#5q>p{bjkYeUn5+Sv1Pzr%x3->HMRI#ZGs%RFHb)LJ2HSgPpKXo9H0Yym9DD2No6((t#cKTE;`_Y<?+2*K!(OL#QowRXaW2nKUiZEprsa5LK>1gK?g<zz}hv_UQ>7@icbZ^PD%yuvNx+K{Aqe0JU28R%-QYwDAxamy>Mq4?%KBIb|_jJ!S9<B_kF&sO14|57m>l7ml3XA&eblU#2!Ct~v#EHiX(7R9<D2zG_j6Ek(@aHUf#{=ISj4u#3U-*G}3tT=`Tsm2_T@JUFeBler7Vt;;PVEQA<+#}ZM;$qI9}QLmV@TZT=$a|QU?w^i1*B$jwfk5)S?w#qEJo2wNmMm-@XmKKSPBDc3=3zqkm4!lS}VW?jR)(l+BUbo!@%0ci(;{eLvY)?FOfl6jU)z5M~u(%RCC}$=>Y^!sJV?54P)@e+F%X<>9W`eh8Y(Q02g_p#`xiR>Irp)@B#HKETQ=h!91i<Ez=AEm#bpfAy1_n`8<XqA~f!*0!H<jb+9u2Eh3Z){-^vG%pqQzn|ZHTo`1_(v=n$Mng@%n>Smhxm0ss}16O3SU5f{BWf~_m_R7=cwi+wG!CWS>p6k+Vxp}ax$=r!&PMsh7lLh!8#v97cusi_8W5uGY{D#3$l<Uv4rBUSQ+IVX%T}@Dl$o1}0wm8fo5Wqv5XBx0*A}9Q<v66<N??P@lJ#x#nd+A9PfWOSKX$1RICUQ5Mn(v<fUnN*Ti&t;<Lkcvu#+Sz&WnWl9^zmIIzYxGsa<oDw&BLtTZvxl8#RG*bvd!hFV~Gqn<Bue>YD;R=G{{m)aofD)=7v;NmGCf?)xC7J18#>#Z#l9RklYJg!3C*DjKER|$y2;Cax?sKqubxaMkW@gn&ZHSYKIwEd-*{Op<RC@a(AH%r-ra&nFz!#08&UA8=$KLzkd54`*1S6yp~d?BwNZP4ZkbsQm^3wi+l?$nE#A@-LkFIY|6>2{eGJ1GGY{L6{RdKKqLT!9H7ZE6pZPy1ngRRH_z{Now@H<&8DuI8Trx39=93w%>nu+z?<Ky?hR3dQi3JC(q=X7XCe0zP}tIXY=F}QEZO5~E|90v-Ou}Z=IiZ`d-jnf)-m5Oh$DA#vaLLNgx{KRrW(3KHyYZ^WI2Cb0p;;-p9o~1qsA74;uHDIX=H)vBfe5gg^w(%g7fr<oB`i6fh1MY27d!O7`49r69!mgfUzD`F%Z+_(UuaGv<}$q<Yf<S@9{X+JqFnJdW2;j6r`(oYisKgn+05hKOLtqf-wO8%aC={!qtOyz~@#j9_RvdEpgXA<A^&!0*!sB+UQl<Th*mF&LSH&ME+R-lU&G<p%?$Gbk2UMy(w_+?3Ry5&8Xr-v)Q5_tEM=#s6MUF4MJ=FR#XVT=#oDHH598r{CVE9XJtKKaNZ0691_YO<fMWo-X;<nQvE8&gpskcAX8}CDa=+)eIz=FTCf<S^;NX)=_sBrE0qy8t9?AHdz;%d$3n;%HgYAj*FW6ikw+8I0&lN;AoiV5ht?_JDCc%dc0$|1|5Ii=)4Jo=Y@RYu!xHqQrp?<k;K7n~jMBXoa5%gLBtWEO2p$83J8+d;=v6vyZ06S?Aj}{OA)artb~6a_=9_na_CgU}zD|93A(c7C0Wq+h5#}GxX=q`$h1DS#ar98-mBn$3sCD&=Pr)&aK{x=ZrHxs0M{OBBYBN-vLP&Wn*XpdwC(-U0TIOnFN@%PQrIiDguSw5|K<uL#Lx7)q#1kbLB$<NHeio$1%VIXz*Zx5_ch0Uxz&_>Xnst-XC`TMKgzG6)A4=>v(EzcbyWw}e^Bg32u`&*iGJD(`^#d{78L8n~MiAA85YUJxtI<~_{dU4u3(-#TJ1whKQ<kSh$HL}QJ^uzj_9#5!;{00?nn)7MOPR$aX<b`3ll64n0o9LUZzuCY9~1Z{5VA<qm>^SKQrasp3Tg%Wras}77{5#0+hfGGp{BlgOT*;#D{uYUpmnmf@-0zY?Irsd;Efqn)Q4u{;nhWdj?TQT456Y6Ip|V@pQ%JS*P3SZ25I^u>c)n%-OL{SAz8Nu)N)BThMEJ<B*-B%Iiv?zS#V_=);)FJIy;PQky4ZT2E_KH@RU~0Hd^QH&Y)O-Lpm|DU+U@`i)=jNJ@2u?|6GU}XIUvI&<4%b;I^c66xT$p5tJ@a_NrWq{+=_gYD?!ySpF>&pEHnNrozo7u+@YocC;pSYrJ`8`EnkZQFAnm_To}1oMYx*;1HXy<}IqCFF-1~{#pWyIEp0}HaBe*p#7M~pJq#S?J&%TJ~)e2n=m>p>b={2+d@5g^jG!gA_Pkm#O<8(R7R*dd|83AC=oSwTI$IB3b+qt`N>*KrBv9-*WANtxiz%uA0|~~3gQV{GCn0WY?Tsvtp7?X!ZPhwWz^mmk@R;9;qNH`-9c<@eRuk<tHU~TRt_uJM!yoMy3&nrD&9nZvH8iP!nmlxtUmo@4)!?pc)fznM&CBjTVy^i-C4BsB0@?G@3MepQ=u{tR69@kt+d_$ellm5t(QGFvG_&5&50Nc>DqfvR2CyVuy+KKeL_;GZRE6b2oV$t_jNEg8i!PUa8$Lce#K*K97Hw%1{RvC=t^V?G29;PW3lY$hzsI6hyBKJ4<n{?A1{iu-BtN3FR75k!(&x#o}40G+guhRKdN~1%;?L`&@kzyDXh9-^RtqecX=6rHmo&K4uEo{-$r+usMr@~eBDG(j;Ja3+UC_7w#LL;8|Fdx7z$RjcsfU<kbn(zPeUQVMxNZuC-Tfa$--w+sRHx4PCdP?h1Ao|)J9m1TJoyGq@2>jVi{U8vFC}IyxQu=atAeLf{nN!x2meRIKa6xatts47FIJ9kT-4EjbFP%b&<U@NtQ;CbN9&sE&wh7EC6O$L<WK~fdWt@j9<Qg>vwrsRb{4^$~|CA&qE)Ezj*fYOkS^4GIDJZp(DHlW<ufUfoP^T>#QbBN}Cet$*OHtdA6bB74|1nR5a9xWQvf;LgRsl8CFv?XaQu7)KmQqV@>=}BAW?yigKsPrVWdKHm59S0pHh^D|MIAtx;Xa7~3!c77S-4hNMXy>T}iA8u84xLKn3rOymtFP5%~fY=#6)<wmf>DC*2Lce|_Cf+naU?a(Hr<pMzjVQ`jYaaJ-SB7%Bih)7OT90CalA&L+rAOa#V0z(uLkr5FQW6c2u3F^Fo&0s^WE`U-ow1rG+;%a%1wzXLIK8EcdrKU+CeVcJB%3_7uQjyRPLJXY+ETjXzSDS8h`RG-C|7HX|XM5F+_>Mu$s!d``3$QA=A~^7wjMX4`p}OT}3l;6qE@Ov!d*4(jj+e?3*b%7caS2A+Kvy=jN<%(BsbIJXK$e5avNItR@}vzKE_OeZ4CsWPHYs_Kuvsn~JK<`Y^*!cjrYtC3cj`Cj6A|IBExB>|t#ANg;D_rD0e~H<j|2<Dw45}6CK|hQ8Rg}}yA{dSuMprq0XCu_Mbx&i36|(so8ABV{Um^JJE#Y5$TKU&l4HiLulwrWo5FR+Qjk_Oo2Gw!WaLit=TDQ=O|XG`vH3YhEuS2aJ%5Rdf`EG>hgL8ilT@O(YQ_IT<Jjd@W-5yR86<jQF3m-mrsx2~FBhjKg?$65Gd(SZRzP^Dgwm#%0dPDuf4)NRT}v5uYAiFYZNmuW2%e$Wy^9y*=i*k9#LF+L8X9xK)Pa?2Z=@0t538=s15vO>m>%Q}a7LXtGz5xfWFyOUS75U@pV?p{%hSiO+`Ej)pok7g>Av^%<zDZC>%ftfy29eL=Bp17htAk>2#H3T;btA&GgB;%8ueRADs|aNyZWQ(F(D|O;xNeBEz2a;oK-ydeP*GACrG6^Azm_8A@x94b~+{JD71md)|LGA=L1D`(FhTFj6tmkEA&f09o4E`K^BcqJ&LLRw?MCE8{QE=n13f-D20^=XDA>LACe+qGQ_7#V-XiIn7?>hB1C3ufCk*v{U*ZPM5U>O+`eQabV$Ed9*AROl>Q=s*DePKW~%DC%5O5NDi8l8>gFQq2~wSdA?(A6L8v~^>70b@#92SZ6X}<1PXtE5v#tA5LHCj|MUfWev5F1pCl3L9|9%8>OIZ<tbPWr^LSHh3`QWbuiGg~ud2lC-Q!^FZA!MB#CKh~3mfvsG@wDGw1U|?wTCu#bLb@FVcfUm8VSAgG8wBWgTjIdAiYZaPzLOC$F`YIky~&Ixv~AVgZM`8Eabw9-n3G8okg7zCFxyjvsa3zEOH;9l?{U&MsR#*SraVp-#<i5urPh^Ya`b5FOL}lkwRjxc4hIIDRH?!+7V?RZ!`Rl{FF^LKXmF>2bUbd%7hKKO9FA1;LYm~EaLu`$G&c{;L5rIo*`I2@Xx=RzfdzXGhpA@UC=BL8gVkKV?K~A5v%}VHgNr~vTsNOc3q0sehQe|LMK|mu_J;Lb9e`w}y^HPV9AETjbIB>uFsfbhslWv$)=+q?XIOnMp}R`g(K(yqf;am?$h67}=Qw>P2hT2*bPnWIL`=#r4w)&0yb!K_WPf$%o(h?7W>G`_Nqv#0L-A^^iE?rJt7XkKOE`0yuNdZMXk!o<(@QI3)k7VEUDo!T$1H|8=WF*yyIJ#O%1-GZl*<8bCVyg7a}CdAAlh8THSgIAe**oql>r3Jjr$A@_Lf5MOz%Y2G)dcf&1%;2BjrG3N?SEZtyd_M3N5PhZE{KV*-Mm9EFBs|__l7CM=+QNC9%x0i4PcBGB!h*C<L5IQQ7jlG9fOQw#L_CjH(J(&|GZKomD)u8SI<;$Me~g=gtnp7#s-KNfINAfh_Og*4c&mKIw<Pz-YjZgv(3dp@Ufb5&)8!!`4Fb7usk60=2RLCO(E8P)(9HPzj(j|9_W2MyDZKmt47NX9-$YV#O?5YkmN90CE7gB2Q<50Gg$+s`>@<4Gb6>C?lp(UFE9G?}}#JRa8mX#LOwEQrrr+U}5%o#l_Ys{ufqs)Ac8oiQ%G(X%!~Z*zfg`E5(Z5fQT_e9j<U#@Qu~M;~ATy+UeezGa9)zJ6Lq<{C-6wQ_~`dBPwr8iYxW?+&XBkHzs1(1jQctZXKd$D#ji$K8_s{4NbZ14bGjthGu`QUzF=^9mPS*Sm<+PdS-$`*{0a@4Ij#2wZq|uUwZPX%d()kk)htOhLPlJt2byC?dTYE;T2grc4wj$d8WgW;a}lR35PswS?S%T(x#HayOk9tPw%(<F{iLj7iwKZF>`A7F;g*9oNnKYiKjc-WjuA%^E2(ad=|%RS=Vp($|#A<kiCkvw@5NdHu7G7Ggf4lWb1jItjN<5;ncmtld=A^a>^M}C5*?qVfv4#3~?IP8zth4Wd4j?turg;MTjbXj#izNZPNk~94HJ45*Qo`0Rt3xc(hoE@L*vffB=vIVI&|R4<0PITaiZzFf8Bz1q%fXATV&CkZI95oFGWdR2`k>KUNXPfWa6VJbEmb#V=7`HHvm|-&d8exaox`LV<c2`c%(RHF!0h$P^~Mi(Muy!l}_@iasnzgBbn9MM+;(tQtaklb>ZZ?N}*QT4d;M<S`3~m8e8kPFn&3C;&sk01OJB3Zt>0U>U>)nbQNrAPAHWmxPW36~ZG?zzhfq0YN|jL;zrbh{PBapb(G~IXnbDm-qi!(OLWFt$3E6kXFGAn|9lxWsp1g>OiVlD2pN3k(U5z@ZU{X$L*+YkGcEA3bdcMbh(6#z4}#w&K|{EN|e;F$PK4WM@5bonMML2n2lbj@mU)?xm+BQE5tX1$c<*RLqbO4%{_dA7<T&_IDg@~eaUhq0dHT}VI__*TSu2u(SIE0y)P@A6!Sb?0I^d)g8{<}XfLg6Rb19ejumP7Q_m`U6rl`}!9n|cslWhdlpBk#3pK6&-tyxxaoFinXbuPDRXLz^Si5F-78vSK=<M6}vR?HNr-t>Cl<~ZC$O}Pvsh(_<eymX7b}!p3gxTr4CIRKrPajyB;$E(u$(M3L=%t8beVVSHr3k{pE>nyDrp=MT!keHX><3QnJhlFdf3*;HdihVWr2HRsn@@|B#KoA^<uHX0Z};7NJ7xad*a=wB9=v4v_BnK2cQnjg<&yCx@nQ<*@jO%1Fru^j;;UcEENJEA9^fh+Z7Qc2hjT7NNy|YfvV{P5M#W0yME>r_K{Tik9#m-P<FRK*2~o}lUE%Yu7FMHSFV}xS&w6ADuGbhA1|VqyUP*Jy)ZW9d6g>h;X@cT&c_s`n{dn6Zz{|I_;_N^Eo1)zE+rmQgM>v@sRAYrc$ZfxtVuNl@W^{Qz7`84xIA}D|mSI@9L}Wa#6rJourY)T{q|re6{?L&1KRHO!Yh2x;J+DY2BR?Z53fLL<t_D{NvWg&|JA>CU51K>Y359n`*G^Nk$+gRJg5)qPY96LavG4a=n$r_h)0d=*J>%#Wfe?<OD@DU5+WS4xjiOtbUsjBbAQQL2Nk5cqay)1>_PpQ1IzWz}nxfjLU!5i>l8s^V6M7I4u=sr}7jG0iph&Q8$0>qD2i94~fUr@@p+DS$lOnTOpPxNNOc_!~!;F3`t_@KA5M4cih{lvsCKj3gA{^+=N^gEDFu}&cN~0NLi@Xs8hX~ZdC}I6_7*QpxT**A+-78u0{ggLfiOk>ykz(hkvvB2X`XGGnfK7MX$4Z9ARooy)Kc@PKK{?MMa%{PDl4uNJsz!Sn*Xdyl$A9g<C2iwE7rnYM$MDcOTa^e*N@!uF1|jJ<X%Iys{DNU@rfpN}U|fCMa-YyH9&T|4>{WA75UrK*mFH%^j&tO*$+wv8Y&ef11kNBF%LF532+RRCT}|0GL%Z_stA5~|`Pd9Km;maNDaL=eKfux}jm!qQfK|cBxoY4mItxS?<Gh8eW(#4-KSgHXcsaS@nMOGR{pJxTPgt(HkYs=ZjO%fOWLR*v5`ev*V>pa8B`GGO;_gJV64}I342Brk1i~v?EJt7ooFUb&)H$&h8}0j9_0A1<q5OJ|v!(Quzko)u_dtISt#@U2@CKUg$4{l;lt>m_cBTr;d>z?|vAAgL$owL&Ri(*MNWF|(E`z2+GRyBq(^aW3>)uioxOAWPql{ibaMR?Qh_Pw@6)FUBl^W|9%m2zQ_2Y;uEgv~8-oi#5-kxO8AH+t6mfD8!2@t=?PVKnG;GWm8quhA~2vz_JCv*cH-9(t*LXy=efrilth<+29GzpCOl894M+GPmrzsU(pJLg~x4ktN2J%7{sWs^l3z|2yc!^fc!f!+{9CqGP)A4YJ~k$Pc*oEf2%{NyKRW^AFdvW(P#5!ZT{?{(M_5ck2ussZA>=G*>J-J<>ttW^1HD=+JRPk&XM&;>;BE=$*lFMV+v>EHgXJUvaoQBQAK!!yqJwOn!a|4yvukd1~YfiV`*;<q@L<p>^+F1)5cQ51z)7*dO&x;>;=D481NjS|IG5+$(HBpNq*YPr#H-cf%spuDXtk^Kg_kQR3x?hy^+cU)g@?>LJpxzqmjD(FYz4UI#_xneumWn%+Hj}{=a<STFq6}tv(`-XwF#-i#L6e?~_zd%Cu752;rWk<r+5XDCoOLfSGHuZuY5L++}X=i54XkMDgcO%7oEyXlnx{(zi4bxEh&TMkU>}%m5aRV<C`U{{MmCS`IWo_Z`b^68=F{eG22u^@5R6=<Y=Z97Fd-t8?tS{{$=ET)ZRH5vEpkK*yZfX;-3gxKOPl`kCeX7N3@B}axsj7cNaWf7@5pmw|t89lo;^NNjn@V?qjn{hp*YU8WnnZnx7s&q;<gg%9#$Kd_822LZGyT`F@XprBwD|;H$lm(NO<_vT(gQ)oD@*haIQe|$a&Ahk3p%vSTEaaUFW{;cnGj#lNS-;mKa4_3$HDPcs#AVCvmc?gvFe|$C8w3}R=aPbTrctKliwHx6HuPq;}oqm0tvIqBnx^wv2lpPFI3SF#R9)`kDX&<>nBWdn<t**WGXPOCZs+-=TaWT*NE=N#*H|aYn}Hx%TMSf#iSaLkzPNE25E7#q6H^dXIIq1bt{%QLy)>cH1aH3()iilY9J(^dnEFYEvD3{)ht&7amw7EX3NOUA+GgNO3~ICY+0>9cUg=*hG4&DhO<uB5>>jlOxtoa5yrn({~SkYJQyD*aDsZBHpyP5^W>b!(&`@%Em(q5+s+<Y6jVCPY(yjr>=tduHJDMSvM*0T?2PySs0}Hxn-w2v{)35>jKh+7Ph$AKXZ#8N-a|=1L(~xhA3xTJj2L@Gy&a3fN{$H$BcoI4&<}Hs*poMaRTZ(_?7NTrh=D0PD%ie6?IISk#Lq(OL!bJx0QRK`vJrJ$MXQ(JHWOKI`{TgTMZRCIF^8Myu-A4)8{{)DVPHDDyLLjARKZ&>TWc4LjrFd4B&@<dM2<9fB^A*XG{g2oD8WUZ8Ry>qg45)n>2F(rQWB1NK{OpbKoH?V^xv^d0HFy`BcB+-Nme7HnE&WpU~=eJ&HzPR7A+TX#+hXDcs)KGp%0a5G|0A(QT6iO-zGBTohrl>_L-4pH5>I<Eun8=K{1aW^dqX$-RTXfpXD``hLBok;X4znbeQm#5h5kaGX0A5<+Qq99VA6rW%sMf9cz5v$U9QmoF<C~<0>Rijg+Eyra@QH+L8WZ<xbbf`73*TMe#x*CZYyyS$js>%oFYH-E2k3PJhlR*2y#|FjD}dR^_5WAQE1iHvxwoU&-bt9W|)SoxR*2m3)$eEsXDVMA$(72aRXG^qF(1n~8G^ixBlPszRpRF26k@09gb6pkP&dmyRNPeEAzK{F|Z!C@B#->C;in_+-(MyXCp7w{eh#F2AA9E%;sm*#74%s1Ja^yFb}whTselJ|7_9n$^q8ys>x-QMyW@8OG%9^0$ROj?{qGrCwl;;SW@xWK~&IIYrm6`7vUSCFWoRcGXb^guiR%lEyg|=V+BGw22m-(1m}EY)TD-0;T62d8Nq(l9erSvSk7s9XOl|;r9$j>?#JwOYlRbcrl_x)luc~R?myZO*o!4Kg7<a5F+m>0~r)ZE)R9K)sWowZE+EB%hCx^jwk`va4O9$)W5pAElTOQWVx%dSqREfUwd9?veDO?oMR1*iRZT?ZIM}Q8>BR}M9HI*zgdB*&GBf8JSl2F1?UO#7Q}qvxBAF1vu^8Bv<ny8#oqWt#Fv!NIu4fitpG>#l1)3gQ%az}CuN3*r>+y#DK~)}qK8%j_p7&E%Yf}lXp!aq+aKwP<8i9BzdU<$)M*y-?V`3Qn7e~OAi0It`AsPYnV#jzldY5X{@LPY@PX!I19n*J-mSF9`~}s*J480oNRcy0k;bj8vyL?1VHbAItm?eafchAdyC6P}UVtldeKDKHXNyhi*qV7q^34XyC`li3xeOe52AnSj-BGE$?G~Ivb=E6R%L`{84_xPyH(q8AabDTs<QsS%L7U_I64~lEkw;Q<001Yo|Ig+h>?H#VKqZD@f+qOyd?3;;KmlB5S<ZqxBCH1$%0?(9K6c0E<t4>BtHGMz6ic2fsV#z2trB)v7Wf7jrzAjVD9h3Dq8$z?0qjZ62yB|17M10AIGxY0s>Mq|Q1-o0NK0F$FTh)Jt)WarY?c`_{Xup*Z$(BcTIr}8oI2%cFkwI3cB;MYk`K;)rL(Ot&s4|ARRFgn93hqy+99zib&G1_|8_I?RAMh#YHl~x37i_tjL{5W%%>^gP&nBmE6t7qRDhTs`L|9+Szmj!*^SHaQ$TI#kFMXw%EBbb-;xF=RKnqi>J$ehS%J%UyN|AyWSSO4vKvSxlE@#(r{gE$%?u>ORcU~H@dshC3A917sI+GC-Pnnks#cxn<$$BEW!S9DDI}HH3q$HCJ2xgh7_#{?p1*?Q2@X$kt*0gR+;<&#ByJ2)Fsj_YZ12>_3Z_^ayT|zH4sKe-Ok<B6{t%D~ZJV32eE@{I8QUaCo_D5xXH`3&WNO2Gnzo?}r^~J*JbrAvc6|L61%1%++c1iYf$wWDH5OzEP)UnHuC^Mce8rPD(3qL*xf|$xjX1wMY8FD2EmzGtAn4&01?5D4-OKm+$<~iPA1H{8d}O#}GQ-I7c?m9^GRc++L$M19SVwUbwAvQ=VaE1s6NY;4tTo!M_u$KAZfUCp=lR$9Kn-U;8Q^O3X1G~WZpV<`=7<EW%Ey1Mv>ZGTMhOPqftnqzp#*;HMvuqm4WGT@m2u&cif`qWvg5c~8AEzY4Wsfw7D#nGSYpQ^Bz!~9IbC*E$#{b6Ck806AuakVRJxqeXtI?!)n7&1{53tmrrbquSPBO8atx$N(A`U_P&|gyfFle!R!Gi>He-TBHSa1WfLr1~fm8=nl4!)m6{*5JFkd@9^C1JQe~#vRA{LwZMb+|)D7}uyGa1k--a-V<t8ln5eI6G{T5FHZr>q|_oNP0;6=syQuj9WrMKE>G22~dRb_(-a%E6dk(~djA6HLS6O>ver$H*^hKiu&Jz<o8k^qWbMv;riKq8;F>sUJ8<of$2f46-w-d1>LGK`zP7_cw9ChdhUp>cGd<^RNzB4dLqj9!0;}J5RPiui$O1*Sio3x!^a`@qjEaOB|<}+Uy(qIA3|@f_f61w?@07(Gw)T2TqEJ<0<7nu8@H#&q&vwTGQ6+)w^%rS|15*b1sHzNLG+1yxJhYOHe!nh|;v%YZL~el8_xQu06H(2TTNGnTNtjq!zd6Opu!KC{W3i&1gbk4^7CETAI}=>FVDT8PcSHy6QT?GNXQz#r<1g#f1nAib+H<^a>X-j3ij+V#%Lf8xidY%hXHKI*BnoMzmqwQ-w=QNe6bxr%7U|j99Y!&_)9Sg{fF@reOd`iTXuYTR$&@X<WRQJblgQZp%AOr=K9>eX$oFaSnH6F>hQfR1cBTfEsQrD7}#IeBXDvJwVVi@weHhCBRoF9n)8a18bu3i-(DcE+zTAO0H|MUMU5LTh1~mdzD+h1(LZ-LuNU(5kVTRLtq4$UGJSQO4?DQ0H^6<CRHNy23lIo3iM91R0)tUbO|G97?j0k1_{xKfRokQ7#PTDUWBW17ce8J?N<%EpibK~rH*e`V)j75t*-PN@LD~=-f+ARk#`d=(eGk^9>;Uj2t6mg4f~!A*i!?1=6C>H#)@_<Vo~^`FF5$ImfS~w-skgEfArGAqpi4r9%-TKB&>CSe4jW`gKbEJ*9<j}tPF>A6o!)2%Z_Ad&OuGBH|WC<fA-J4W_{0(%k|FH2GF<T&85NIL1D{pInAeB89PU^Q9MESiu6e<IIu0~euW<WIZL@D+lJ9>3;@~vFV}|<mqD&H769&`ALy|&7uH82?c#zFzIR<oVk&h>umN`agJ<0%#y6GUbN~8HZe~v#bp>|{j=0ruM$ZP$+6EMLP2JvrQJP%<l#voBt+D!PthP6+)SYW+F>8fG0PH*XV%}-ra+H+ZZ*x>zbTlw7hj8J(T^Z-V5lq0fS^O0AyQ6cxEc3^NV2h9_#fSHSkMSmIs8M92ztH_GEclUfoN6sl@&{cQd#Y!5g6%jMFiMo}Z_{~RxGLMB;jX$j63a@<I@@B!hU*!gW=@U1_(T2%>;#OM^bCIu&f3}r!`8+~eYr45yVj7w<{VJLfj%G4qxEp2WR&4a*_^EYwtgn}_BaHcy<H1L*GyK3X!V6PvX&X;cDpU0oR+?8NKH?21}HKg)>?le&mR&IYS!AK<IgpKudf}OG96msQ{!3KZsHauDkNsDe49y{cnog>GE~F5!ljTkAOL}tco|&s8vn|^!qak{Y@n=KHbz_sqe;lm`l22pl4=KV$|*UwN1fvDS|a#~4=tLYzt4vldNHs=crugClMGQ9viRF|2JX;CooOKU)2iv-7U1P?6lBa7OtWHG164FuY1Kb)ISZWv{hpI@_LFIvPqb-vISuqEtJlySSq;qhvsKmdJ!C_w=|hON&s+U$A|1u0;+cIw1;vZ$Q;UsLOM5KrhRoW(9--X4*g$YBDf)s~SvW`-Ng0&<Cm01tsSDb1La$sRoG$uTa-G|*Xr(zOu*cpIyV+eOUQIXxpm`c0jNvah*2k+X$mqF-&IoHd>VD!h^4UAGrW?YZVNH`~fK1N$JK3AQGj<ZX&Iau+5m`jj($%qA(ZB8^f@ff#v3lO1x}Q)3x95a{)}w)*%MF6)--{xFT5kMg^wXD77Q`{mR~6+n&M+(`s2Ru7+Q^V4I9wC{u8LdSvCkZ)vs_ga4pmC^mfFKWL;t70TdyLrYce|3IW-F;kSIZ)yKW{i>(xq8ZUseEiee}AwyY;pP#T;b6(Rrt",563558),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",47618},{"Guards",16821},{"Convoy",11461},{"Atlas",25206},{"Heist",44655},{"Showroom",20155},{"Yard",14136},{"Market",33938},{"Gang",35085},{"Perks",14514},{"Aurora",9288},{"Winter",15045},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",24388},{"Region",57655},{"Dynamics",27658},{"Geometry",151880},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",100779},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",89499},{"Mix",24138},{"Display",29414},{"Force",31563},{"Cops",25333},{"Teller",19676},{"Life",49895},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",114361},{"Radio",14955},{"Guns",39183},{"Boom",14919},{"Lamps",6068},{"Roll",6068},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",92446},{"Skies",16472},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10349},{"CabinData",56666},{"Cabin",46393},{"Chase",50296},{"Rivals",3109},{"Career",67473},{"Phone",67502},{"Rise",10341},{"Works",39053},{"Auction",20758},{"RoomsData",44402},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R93"versionTag.Parent=hud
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
report(string.format("frame time avg %.1f ms worst %.0f ms over %d frames",total/math.max(count,1)*1000,worst*1000,count))worst,total,count=0,0,0
guard("trafficprofile64",function()
local names={"frame","traffic","t.plan","t.path","t.clear","t.cross","t.park","t.pos","t.show","t.detach","t.move","t.wheels","carpose","crowd","estate","stream"}
local P={}for _,name in ipairs(names)do P[name]={calls=0,t=0,sum=0,frames={}}end
local collecting=false
local function timed_(name,f)
local p=P[name]assert(p,"unknown profile key "..name)
return function(...)
if not collecting then return f(...)end
local t=os.clock()local a,b=f(...)local elapsed=(os.clock()-t)*1000
p.t+=elapsed p.calls+=1 return a,b
end
end
flow.update=timed_("traffic",flow.update)flow:profile(timed_)
G.glideAll=timed_("t.move",G.glideAll)G.rollWheels=timed_("t.wheels",G.rollWheels)
crowds=timed_("crowd",crowds)show=timed_("stream",show)
local posed=setmetatable({},{__mode="k"})
local function wrapRig()if rig and not posed[rig]then rig.pose=timed_("carpose",rig.pose)posed[rig]=true end end
if G.estate and G.estate.tick then G.estate.tick=timed_("estate",G.estate.tick)end
local function heap()local ok,n=pcall(gcinfo)return ok and n or nil end
local oldQuality,oldAuto,oldEnabled=G.quality,G.automatic,flow.enabled
G.automatic=false flow.enabled=true
local function poolN()local n=0 for _,b in pairs(flow.pool)do n+=#b end return n end
local function run(q,name,mode,N)
for _,p in pairs(P)do p.calls,p.t,p.sum=0,0,0 table.clear(p.frames)end
local h0=heap()local hPeak=h0 local minModels,maxModels=1e9,0 local moved=0
if mode=="drive"then down[Enum.KeyCode.W]=true else down[Enum.KeyCode.W]=nil v.speed=0 end
collecting=true
for k=1,N do
wrapRig()
for _,p in pairs(P)do p.t=0 end
local t=os.clock()render(1/30)P.frame.t=(os.clock()-t)*1000 P.frame.calls+=1
for _,p in pairs(P)do p.sum+=p.t p.frames[#p.frames+1]=p.t end
if k%15==0 then
local n=0 for _,a in ipairs(flow.cars)do if a.obj and a.obj.Parent then n+=1 end end
minModels=math.min(minModels,n)maxModels=math.max(maxModels,n)
local h=heap()if h then hPeak=math.max(hPeak or 0,h)end
task.wait()
end
end
collecting=false down[Enum.KeyCode.W]=nil
report("TRAFFICPROFILE64",name,"q",q,"mode",mode,"frames",N,"visible",minModels,maxModels,"logical cars",#flow.cars,"pool",poolN(),"GC heap KiB start/end/peak",h0 or "n/a",heap()or "n/a",hPeak or "n/a")
for _,name_ in ipairs(names)do
local p=P[name_]table.sort(p.frames)
report("TRAFFICPROFILE64 metric",name,"q",q,mode,name_,"calls",p.calls,
string.format("per frame %.5f ms per call %.5f p95 %.5f peak %.5f",p.sum/N,p.calls>0 and p.sum/p.calls or 0,p.frames[math.ceil(N*.95)],p.frames[N]))
end
assert(P["t.plan"].calls>15 and P["t.pos"].calls>N and P["t.wheels"].calls>0,"traffic profile did not exercise actual planning/position/wheels")
end
for _,q in ipairs({1,2,4})do
G.quality=q flow.quality=q
for _,p in ipairs({{-640+4.6,1300,"sixth avenue"},{0+8,4300,"broadway"},{810+13,1912,"junction"}})do
place({x=R.origin+p[1],y=0,z=p[2],yaw=0})frames(30,1/30,5)
local t=os.clock()
while poolN()<8 and os.clock()-t<8 do frames(6,1/30,3)task.wait(.2)end
frames(30,1/30,5)
run(q,p[3],"idle",120)
run(q,p[3],"drive",180)
end
end
G.quality=oldQuality flow.quality=oldQuality G.automatic=oldAuto flow.enabled=oldEnabled
report("TRAFFICPROFILE64 note","inclusive CPU timings; measured Luau heap snapshots include GC/fixture internals, not allocation counts or phone FPS")
end)
guard("streamtransition64",function()
local oldQ,oldAuto,oldEnabled,oldDensity,oldRange=G.quality,G.automatic,flow.enabled,G.density,G.range
G.automatic=false flow.enabled=false G.density=3 G.range=3
assert(G._streamTransitionState,"actual transition state hook missing")
for i=1,420 do local _,_,_,_,job,trash=G._streamTransitionState()if not job and#trash==0 then break end G.pump()if i%10==0 then task.wait()end end
local _,_,_,_,warmJob,warmTrash=G._streamTransitionState()assert(not warmJob and#warmTrash==0,"startup trash warmup incomplete")
local removed,raised,oldMap=0,0,setmetatable({},{__mode="k"})local pumpDrops=0 local pumping=false local auditCost=0
local freshProof=nil
local allOld=setmetatable({},{__mode="k"})local destroyed=setmetatable({},{__mode="k"})
local quickReentry,tombstones,trashDestroyed=0,0,0
G._streamTransitionTrash=function(m,kind)
local at=os.clock()
assert(m.Parent==nil and#m:GetDescendants()==0,"retired trash model still visible/collidable")
if kind=="tombstone"then assert(destroyed[m]=="reentry","trash tombstone wasn't already consumed exactly once")tombstones+=1
else assert(not destroyed[m],"retired model destroyed twice")destroyed[m]=kind if kind=="trash"then trashDestroyed+=1 end end
auditCost+=(os.clock()-at)*1000
end
G._streamTransitionBeforeRaise=function(b,retired,parent)
local at=os.clock()local old=allOld[b]
if old then
assert(old.m.Parent==nil and#old.m:GetDescendants()==0,"old same-cell visible/collidable geometry survived at start of new capture")
for _,entry in ipairs(old.batch)do assert(entry[1][entry[2]]==nil,"old same-cell collision batch remains before capture")end
allOld[b]=nil
end
if retired then assert(old and old.m==retired and not b.retired and destroyed[retired]=="reentry","wrong retired model cleared on reentry")if parent then quickReentry+=1 end end
auditCost+=(os.clock()-at)*1000
end
G._streamTransitionDrop=function(b,m,batch,revision,deferred)
local at=os.clock()
assert(not b.m and m and batch,"old active/batch wasn't detached")
for _,entry in ipairs(batch)do assert(entry[1][entry[2]]==nil,"old collision entry survives drop")end
if not deferred then assert(m.Parent==nil and#m:GetDescendants()==0,"old visible/collidable model survived replacement")else assert(b.retired==m,"far model not tracked for same-cell return")end
allOld[b]={m=m,batch=batch}
if revision and pumping then
local _,_,q,_,_,_,turn=G._streamTransitionState()
assert(not turn or#q==0,"another old revision started before a pending fresh turn")
pumpDrops+=1 removed+=1 assert(not deferred,"replacement used deferred trash")oldMap[b]={m=m,batch=batch}
end
auditCost+=(os.clock()-at)*1000
end
G._streamTransitionRaise=function(b)
local at=os.clock()assert(b.m.Parent==ny and b.batch,"new active model didn't attach")
for _,entry in ipairs(b.batch)do assert(entry[1][entry[2]],"new collision entry missing")end
local old=oldMap[b]
if old then
assert(old.m~=b.m and old.m.Parent==nil,"old and new same-cell models overlap")
for _,entry in ipairs(old.batch)do assert(entry[1][entry[2]]==nil,"old/new collision batches overlap")end
oldMap[b]=nil raised+=1
end
if freshProof and freshProof.want[b]then
local _,_,_,revs=G._streamTransitionState()
if#revs>0 then freshProof.count+=1 freshProof.first=freshProof.first or freshProof.frame freshProof.remaining=#revs end
freshProof.want[b]=nil
end
auditCost+=(os.clock()-at)*1000
end
local function state(q,x,z,ax,az,settled)
ax,az=ax or x,az or z
local cells,active,queue,revisions,job,trash=G._streamTransitionState()
local level=math.clamp(q+(G.density or 3)-3,1,q<3 and 2 or 4)
local range=({.55,.72,.95,1.19})[q]*(.25+.25*(G.range or 3))
local stale,activeN,required=0,0,0 local models={}
for _,b in ipairs(cells)do
assert((active[b]==true)==(b.m~=nil),"hybrid active index drift")
local d=math.min((x-b.x)^2+(z-b.z)^2,(ax-b.x)^2+(az-b.z)^2)
if d<(b.range*range)^2 then required+=1 if settled then assert(b.m,"required target cell absent")end end
if b.m then
activeN+=1 assert(b.m.Parent==ny and not models[b.m],"active model duplicate/detached")models[b.m]=true
if b.q~=q or b.level~=level or b.spray~=(G.leafMesh~=nil)then stale+=1 end
end
end
if settled then assert(stale==0 and#queue==0 and#revisions==0 and not job and#trash==0,"target revision did not settle")end
return{stale=stale,active=activeN,required=required,queue=#queue,revs=#revisions,job=job~=nil,trash=#trash}
end
local function pump()
pumpDrops=0 pumping=true local before=auditCost local at=os.clock()G.pump()local ms=(os.clock()-at)*1000-(auditCost-before)pumping=false
assert(pumpDrops<=1,"more than one old quality cell retired in presentation pump")return math.max(0,ms)
end
local function scanner(x,z)
local memo=setmetatable({},{__mode="k"})
return function()
local models,parts120,parts300,models120,models300=0,0,0,0,0
for _,m in ipairs(ny:GetChildren())do if m:IsA("Model")and m.Name=="Street"then
models+=1 local v=memo[m]
if not v then
v={0,0}
for _,p in ipairs(m:GetDescendants())do if p:IsA("BasePart")and p.Transparency<.99 then
local d=(p.Position.X-x)^2+(p.Position.Z-z)^2
if d<120^2 then v[1]+=1 end if d<300^2 then v[2]+=1 end
end end
memo[m]=v
end
parts120+=v[1]parts300+=v[2]if v[1]>0 then models120+=1 end if v[2]>0 then models300+=1 end
end end
return{total=models,near120=models120,near300=models300,parts120=parts120,parts300=parts300}
end
end
local function settle(q,x,z,ax,az,max)
local last
for i=1,max or 420 do
pump()
if i%10==0 then show(x,z,false,ax,az)task.wait()last=state(q,x,z,ax,az,false)
if last.stale==0 and last.queue==0 and last.revs==0 and not last.job and last.trash==0 then state(q,x,z,ax,az,true)return i end
end
end
error("target settlement exceeded budgeted frames "..tostring(last and last.stale).."/"..tostring(last and last.queue).."/"..tostring(last and last.revs))
end
for _,loc in ipairs({{"sixth",-640+13,1450},{"broadway",-1380+22,2000}})do
local x,z=R.origin+loc[2],loc[3]
G.quality=4 flow.quality=4 index=1 spawn()G.placeExit()place({x=x,y=0,z=z,yaw=0})show(x,z,true)frames(20,1/30,5)
settle(4,x,z,nil,nil)local scan=scanner(x,z)local stock=scan()assert(stock.parts120>0 and stock.parts300>0,"actual street details absent")
for _,q in ipairs({1,4})do
local before=scan()local stateBefore=state(G.quality,x,z,nil,nil,true)G.quality=q flow.quality=q
local auditBefore=auditCost local stamp=os.clock()show(x,z,false)local switch=(os.clock()-stamp)*1000-(auditCost-auditBefore)
local immediate=scan()local cur=state(q,x,z,nil,nil,false)
assert(cur.stale>0 and cur.revs==cur.stale and cur.active==stateBefore.active,"quality scan failed to retain all old active cells")
assert(immediate.parts300==before.parts300 and immediate.parts120==before.parts120,"mass pop on quality scan")
local min120,min300=immediate.parts120,immediate.parts300 local maxPump,totalPump=0,0 local settledAt=nil
for i=1,420 do
local ms=pump()maxPump=math.max(maxPump,ms)totalPump+=ms
local s=scan()min120=math.min(min120,s.parts120)min300=math.min(min300,s.parts300)
assert(s.parts300>0 and s.parts120>0,"near street geometry vanished during one-cell transition")
if i==12 or i==30 or i==60 or i==120 or i==180 then report("STREAMTRANSITION64 sample",loc[1],q,i,s.total,s.parts120,s.parts300)end
if i%10==0 then
show(x,z,false)task.wait()cur=state(q,x,z,nil,nil,false)
if cur.stale==0 and cur.queue==0 and cur.revs==0 and not cur.job and cur.trash==0 then settledAt=i break end
end
end
assert(settledAt,"quality transition did not converge")state(q,x,z,nil,nil,true)
local eventual=scan()
report("STREAMTRANSITION64",loc[1],q,"old/immediate/min/final near300",before.parts300,immediate.parts300,min300,eventual.parts300,"min near120",min120,"frames",settledAt,"source switch CPU ms",switch,"pump mean/peak ms excluding audit",totalPump/settledAt,maxPump,"active",cur.active,"required",cur.required)
if q==1 then assert(eventual.parts300<before.parts300,"downgrade didn't reduce near geometry")else assert(eventual.parts300>=stock.parts300*.9,"upgrade didn't restore existing near detail")end
end
end
local x,z=R.origin-1358,2000
local cam=G.eye()local oldCF=cam.CFrame cam.CFrame=CFrame.lookAt(Vector3.new(x,18,z-30),Vector3.new(x,12,z+100))
G.quality=1 flow.quality=1 show(x,z,false,x,z+150)
local _,_,_,revs=G._streamTransitionState()local protected=nil
for i,b in ipairs(revs)do if i>1 then assert(revs[i-1].revisionPriority<=b.revisionPriority,"quality queue priority wrong")end if b.revisionPriority==0 then protected=b end end
assert(protected,"no actual near in-view moving cell exercised")task.wait(2.15)show(x,z,false,x,z+150)
assert(protected.revisionPriority==2 or protected.revisionRetire,"visible stale cell never gained age priority")
pump()pump()
local beforeRange=removed G.range=2 pump()assert(removed==beforeRange,"old revision plan ran after rapid range change")
G.range=3 show(x,z,false,x,z+150)pump()
local beforeDrops=removed G.quality=4 flow.quality=4 pump()assert(removed==beforeDrops,"old revision plan ran after rapid quality flip")
show(x,z,false,x,z+150)settle(4,x,z,x,z+150)
cam.CFrame=oldCF
local _,beforeActive=G._streamTransitionState()local prior={}for b in pairs(beforeActive)do prior[b]=true end
G.quality=1 flow.quality=1 show(x,z,false,x,z+150)pump()
local mz,backlog,needed=nil,0,0
freshProof={want={},count=0,frame=0}
for i=1,8 do
local zz=z+i*180 show(x,zz,false,x,zz+150)
local _,_,pending,old=G._streamTransitionState()
table.clear(freshProof.want)needed=0
for _,b in ipairs(pending)do if not prior[b]and not b.m then freshProof.want[b]=true needed+=1 end end
if needed>0 and#old>20 then mz=zz backlog=#old break end
pump()
end
assert(mz and needed>0 and backlog>20,"moving fixture didn't enter genuinely new cells during old revision backlog")
for i=1,40 do
freshProof.frame=i pump()
if i%4==0 then show(x,mz,false,x,mz+150)task.wait()end
if freshProof.count>=math.min(3,needed)then break end
end
assert(freshProof.count>=1 and freshProof.first<=30 and freshProof.remaining>0,"new nearby/look-ahead cells starved behind old revisions")
report("STREAMTRANSITION64 moving fair",needed,"new required cells",backlog,"old backlog",freshProof.count,"built while old remain",freshProof.remaining,"first fresh completed pump",freshProof.first)
freshProof=nil settle(1,x,mz,x,mz+150)
G.quality=4 flow.quality=4 place({x=x,y=0,z=z,yaw=0})show(x,z,true)settle(4,x,z,nil,nil)
G.density=1 show(x,z,false)local d=state(4,x,z,nil,nil,false)assert(d.stale>0 and d.revs==d.stale,"density did not share revision plan")pump()
G.density=3 local nx,nz=R.origin+2880,1800 place({x=nx,y=0,z=nz,yaw=0})show(nx,nz,true)
local _,_,_,remaining=G._streamTransitionState()assert(#remaining==0,"initial location retained stale revision plan")settle(4,nx,nz,nil,nil)
local startReentry,startTombstones=quickReentry,tombstones
show(R.origin+10000,10000,false)
local _,_,_,_,_,trash=G._streamTransitionState()assert(#trash>0,"no actual deferred far models")
show(nx,nz,false)local _,_,pending=G._streamTransitionState()local waiting=0
for _,b in ipairs(pending)do if b.retired and b.retired.Parent==ny then waiting+=1 end end
assert(waiting>0,"rapid return fixture did not queue still-parented retired models")
settle(4,nx,nz,nil,nil,420)
assert(quickReentry>startReentry and tombstones>startTombstones,"rapid re-entry did not consume actual old model and its exact trash tombstone")
local cells=G._streamTransitionState()for _,b in ipairs(cells)do assert(not b.retired,"retired pointer leaked after trash drained")end
for _,old in pairs(allOld)do assert(old.m.Parent==nil,"old unrebuilt far model survived drained trash")end
report("STREAMTRANSITION64 rapid reentry",waiting,"same-cell pending old models",quickReentry-startReentry,"early exact destroys",tombstones-startTombstones,"tombstones skipped",trashDestroyed,"ordinary trash destroys total")
G._streamTransitionDrop=nil G._streamTransitionRaise=nil G._streamTransitionBeforeRaise=nil G._streamTransitionTrash=nil
G.quality,G.automatic,flow.enabled,G.density,G.range=oldQ,oldAuto,oldEnabled,oldDensity,oldRange flow.quality=oldQ show(nx,nz,true)
assert(removed>100 and raised>20,"insufficient actual retire/rebuild collision proof")
report("STREAMTRANSITION64 PASS",removed,"single-cell retirements",raised,"exact old/new disjoint batch replacements, 2 locations both tiers, rapid Q/range flip, fresh moving fairness, density, moving age, initial relocation, deferred trash rapid reentry; actual generated geometry and inclusive CPU, not visual pixels/phone FPS")
end)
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
