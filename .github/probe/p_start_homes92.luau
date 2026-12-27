local PART={start=true,homes92=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#BpuKD#0MxYts?$|kRIrYQxDEWEe-*n^`bPcCCL}gHtW*SD+Rlr~;Rp2O!p$c)#RIC?B%>wJv#+>BNwj(qRrMvLxVV%;0spz&!iI=Mc6WC+h2C0h!t|%~r`nwk2WbVJ1)~KZY{DRm!7$pSIg^wU;<D9VOlulywhYF#Z|i5+TbW@MMcg7gq9lO}<Z7{OF@AmLycSoC-{#M<>u(694tU@K6A2}d_&`YmB$Or)N+Tu<lsYJ(L@kxUgqbu<854%7W4bVHP_^34t60S|gC!c@3D0AUmf5s*R?T9oYt^^bjLp=HzFM^z4I}T&w#(z|wQ$Du(wCaCmh_NWJMp!cM73*^vdXPgv`Z&_tj%h#*BE0-mWTC0f*${&>a@q1r940Z%OGIjgAogOLCyAxFaimUwbyxCdoScA$~0qb=U@H$vNWSuRHJkjwYct)9@2Yp{;Xj%YmBvAHA{9gO*Ndg)~Lo=+j~FDwqm=HHV>p)g!RoRre$oki)CLiI<bncee20zY1JBA{gd3h?yJ+<S*zGLcfQ=JuM;h{Z1wCd+xd8dbKN2eg%L_5NEpBa4lGb2QNlnegpvoPsf3aRN)<4nM17``vb0th_@GomX+$Xl115tBqag!B$At|l%PMwXq_z1n+bcw6(F++uPmS+=Z01@ml14Ey_76Y4uUQrEE!rcG_?U*#S+C8u+I+L76lN)nQWoNaog(Hev*6D%CB(H_oAT$Y)~xf@Hq#bUt8u2&R*N;JGv~ipV;a`5tm5o*RxQpK)1>86YAwy2$2$(zne^6DEL%&_f!9+VEZ_yxG+i)YGBQ&KhXw{C0|WKgW0>C2Bl&8nU}pXdYgX#{_czrh<Rz-;-k82M*S#evXFBt}EJX;{h5SBtFYUgqQrBx#Rhwy;PTD13G8k80FXAkb^i-mTg0E~lOfrq)*`h7t{=L4=HQcLn{(I|RTp!c2cI_r*itW{(Wmu+_@XgmPqqlWHu`-1gxTguX$@5GGYph+YEf~(1i{+wSM6~34&-Ogt5lN;_$j3RZ%fPd_kK*E{q4o}q-4`M?*H&qy#@ecCtav&j*Nwd9w~BwASF$(BZ@N+3JPw_)_s_=6VDH@gDB|N6(n)U{d4`#xn#k=#w(&Qjt_gjeG_r*p-+014GLcW;^3pTmyq*css6s9ha&fZ3sqWE6{I-yTi{8fBolU57d|N0SH^;-?*?bkwX77y&&PjpDV4${!364~?5x<Nr!RI8d^Ewr7A>ZrFQu`u`X~v?Ek8}=7`|RSY@toMi>HS*l;#svyuV%5mRl}<1Z5d?q^W*usVofc6s$FU`rqzyg57gJU^=Zxab*(vPTBfzGH`5y5i=`%g))Z0aOw%-1lFWD3$8RUS6nx)$-6l&aNhOBe26ofeO`Pk*2l4UFI8n`F3(+=Ftl51bnmApZmK<@EYSkEmL|R!WoXt~=xa!-+jXte7C^ApVh_gnYtF<|s(Ix4%IFa>rAzj#~Mm26i+}4RqjXk3GX?F3`oY^gs6t{H^>M8d2Ev?#qy)rv}_8+2B`}q2fLg}p*%^D6db#AIpcUN_IX?cqKLOrxVO<|v^iR8Y{^W1lS<VinzQKi{DQI6e*zeeTRaBfy6+{b0-b+!{y-<&l?rwV)bI2DEkjZY6bUbo0jr3neA4xF8F`|J+9m|~d<u4L_2Fih8+xnM3DzF=fB+Rf~(BKj4K1*0({y1Cv*UKBSk<UP*EP4}PeJ$&psBi`19eB3h3Pw2z!3?lbJzRC^zxZxdsgnu*4ST@IZc#D)2RdHU|v4lM{cAJNa@#EpfVOD!IhFsHOC?VOE$=f#Fn@nUiNs)WH$k#o_!X-lk<1ZRAFy2Cj2FGK-P{C+qWWIyO##;dKoX)|~_&n@FARhh*cHu^R{@FsRuXp3-3vs3|42?VtEoeXq2$XoQcTl|aQ(JSTI@gN9V0b#sQ@w9Q5LM%vk!NErWMGu6ph5~FD5)^L2vRVqkirV{03|pWfz4BA8Bc4qOlJ(k7Sqsx!?Hm`NT=bO{;gmIBv@etDOiC4O0=NF0uD+{kAji|O0b}Wf)togwd-}oHq$1}uFbU8JZY$8U@~ys=i55|`4TFH1E`?X0tJ+CfB{OVP;x<Oia-e!Oe|1ANdzSoN+p=)0ZJI4L<c2OC`~JrCKQxbD5ao8f>H-1DlmC0_007e@y=Ms*INvA+!l6W$bO5r=JR&r;&&nVl$|_m(9o!G;NIAc9tewl*pW;=^Z)bzyYiOr0CtP4<fQVcAoc?UxgQpg`T=&}#imT8)GT@{%0*XYe03GowBm}x$B?EA$FcGxPkFp;g!*dkty;UQ78sB+J+IUnc4_S*o0QOn>55^OMQD>`hCjpC%g~i!Yq2{m#@1Sz(&bELXrc24Rut3P|G%X4hTT?6Y0Y2R4J@opFU=S9;_HcBwsT)(%wC8_Zcj*4<Ud@ZDI!PiMK+pg(!;T$6FZTwrjS)F#g?JU^1+!%EN5LY3#B^IHdactjBl1*n`x#!R&D--IvLjbKa4(>YcVK>>W#%N%@>SJgUK+MmM;&ntu;TP{(akPN^{n#R<*_U2F}mdr#9rCje`@;={#@ycxN+;9h|`ZA$~@lvq3phaojei#ul+T-X7U-zR>0#*g5ER<I`{RA{)v6Y?0#}I&V`cb_1F5tn~4vH%r+<*WNUmX{}hj_P)ldy+W1FSZ4ZKotHK#R)`X!;E64X>lJ!hiM9_HskI2vYA41W;)t>uRfv;+LSFBH*-81j35T;m1H<g*q$nsVxNZ|^!i*U{*t_>!_Z=77B-gR<`JID{^b8&^gi*0Ux(^=84Hv&|ZsRs~jY*Lnio80pSCwUZ8;}oiGkGW*&r$*IEduO_JOfo##Ec41%4*w)`~rRn=Q*7I;>M(~Q$Cf!XlxD-L1;SMn~)MmE{c^)hlVkesgT<S2XY?rjgecZ*c=|B<YKj@)`Gal4)kog<?W?nv1~EqI|jJ##CaX#vsswq*E6zyt@wuhbQcYt!oa~b6zknxL|X=mit<+6L_C`fgJW_T-u4N*2C(nU44HHx3w*P2!q7&Dh>Kazx<!$HA;#V`rZ;&Kd<sLC|5XQ4$i0zea&Qo<+}q5n=iE9Qqlj5}bWlFb4O%9nkcSAs!D<Y*i6iT__TpT1j<Jh$94bIC@Kih8HX8(k36E7jwntuVk*i6&SWCrd3<D!yo2iz|1>=&9Ul-ZJ?jy2!I%BtmBbyM8X<i3I9`f;x#+-WUjvzLjNVlO#ws<|x^$eSi!`U9ov*s*w@6A@~YGSp`S?kPVjb&P`OUV<RrLCS?Xx*B3sA+d%)mE(KOLf**(^hMmVV!+n>x9H8Uu9uSIhC9iutx7i%CLn630n&(ni!6Xg->?IFQeMkSku?qS~Ur0YOlSzezqE4iK~gXmy9+^SgzZeVD~E+S(D<E=oZ1x=4JI>TCw%M)pXWhwbeAMT5DFbREjM|ueIpC7sXf0cKrB<i)<XUO2xn!*kX5I$kEt&TL?5QRJ$WNukjYDkMl5O=B#4(>WlAdJ29=8rd2M~6hbKjBa|qcbG;Lr*24DEI$N79t{29a)*G^cRO?QJ_>d(SHghpZs=uG-4Y5a$Ye*~^%NC4X*;jil_`!%02P&nodVL3K8n%|^6Dm+AP!geoTr0E@CS2gs5f~UjaYaVI0-#W$2mys#|7vebs=oTZhA&M?I={}D%#!7-V!>ESb=5LEk>x8-TI+?Z8o*U!STGigMMSGsGdsC(>zZs`Fw4alI%6lYf2r-PlyvhJV_<Z2bXZ+SN)Hc@PT0LX-_!Y!`mXaOeDfz6IhXvI;~cD?ZsZ)vWr?iwD>g|q@cOxC5Z~aU$SINI<_81^q!33QhB$_Mn+{`=g3?kW9{|Ne=xV9Pd3UhR>q@atHe$!U#tUiawBPDUnI8(}d7%!-*n8M14&i3mHq#7Enoiix$<~cIT;qb+4en_|{nB^eVDEi~!l(P|K=D7JkA+Z)*KL_rYF4qXq3yMw?_j_cY~1+9q*m&eTz-C5am7%QePP1}3>zLD|A8YiWuDd8Z6kGaTxEmPfuV}UI^Rk0T(x>EJS)axHRhhiUIcT4NkCUc00AZPV=d(C$jAsqfecV1(}?6DkMm_vyhF}G)P+nEtGCkn_4P|k+xB9yXgjmN^I}Y9Q+rzTi+YE0bzWPFrgLqYty<UXYgK>A?2?c1m01s}I@q^1o4UTOS!UU8P@|Z|Gf!DY%X_y;Up{`e?sCyrYdO=)T2+<Sx>Ri`E))=jD;Hm~`E?^o(+Qi0gmhA4K81i1C1`*Os1zQsLJKg3fmUe7>ib!q7quBimg~eAn^`=$5JWd*Xt2TAAZpYqV&@J+mkhdP#4l{9%y1Gzmg$Ygjmcpo>LG~M5%+uuP5<pdj9@m$eGx}oM`Y(e8wY_vAke3eW5?JX5C{YU^$ur4Wx(Z#+8gBmece(ay-^HlC?0~4pE;AKJ{>fPTS$TlApl`2@%S+7<X#<f$`hk-*6zZumBM{R*YQ*oY{@O$&^apJRvrgMu2Hh-Ox{L>nIjIb%S<qo;%6JhZ8O?5HW*4z38k^YJ^!hE8I)&|qd0w@_nOzdvI8l$nwT7VJ4lbq&|rcOdeY@_eV8FAl=P}#YcsyA7ilD#oTnzb_eI^-$i3z{9DQLyqM7yK0$(32MA=#wqwKO6m5{cGWNR>;7L#*Hi+LrDDo*$v_#Zj3lu*sfO6+_5(cT{tDRO|H1{E7ngbh@{10qZhcrXGA7@+fWAvbL=NZ1<9{vx(TXY@9nLGPii`RW_-h@%JbgAxcKknmtby*NJ>BM+IQPshxSq$WUt4yG9b5+x9nLZE@kgc1czC`}@ayl(?Ip(c9*@*y?tM<LDFLr&ry!i|3&hLNZFd}iFljazislFED=I2(EoEu#dHbz+==Kp+l+=yx1Ro$!I5PM9P>acaWg1H>qH9=MH&TjI%87Rcr{zRpxp6qNz^!9Tq-H#|CigJAG6c{J36^kH7TgLVhE2#~Bm-w1NpbHn=Z{}jICID$O&+vX{8qXL|CaZ(l3oLq;&M+wJ~>}p{#w)Mi<y_c>JVy~pzHh*)!bw>JEa?bf+e?IMwt5&r|z_BxDXMZETvpai+-~<AGaC!)aU`4VwsF9ZmKMgk2$Tdhx1oPn<BmX#vAqQV$ZuW=Q*jP!el`Z6GgsU}j6kBJde6|INB$}G7+T-SNG{5~PgnN=idN~@s6p6l%`$GW$WKM7s9|E|zi7Ein+9s+Es28iwW>aFtZ9II6b1kRNi2!gD0T3ssYL09puG<#VxAzy?5*&@)kKNaCI_{f38|3rx;W9=Vt?CWb`6bn|x{Wf^4qGFm!U3b9^}b-iT&DY36ymO}_I0*nA9-r_R%aQ>_I#WRw~*H;uDM>4jcc?@Z5?r@zhYqre)yM^Xie{Zdp&U!b~ay<F(ujdVvoi!O>uVZ*F`SW`4XJj49hewhI$9g*p8g;alU4?{-yRYi!YKrij?NMEo5LUm1-*$4O=oyGng!cFB!!YS1$MU4Hq$0)7nJ>SXQwX4w!H&_`<;iECvCCWvoTWGNnjlp!5M&YY80C%!Q&r355_!GOOL3X&AG&YK*JZ8fIy&H(#w{*kannYSr~#tg);!5~>8HQv@Xjs8BLN2>~TOF!}#{R;ePoxwKhd*XL=sdv~_i=HKT1t#x1CTDv{G=ARlXTSEb$0;KtkvOs==4>5$};+zx!sNaD4Iw84<imEgrF{DCPJggYI+#se3oM2xqu8ABsh^ot}&TVmVdz$9nB1TY|ofMg;B~FlF0tZSIBupHI;z>+&aKZ^AI2RPn5<{Dwk@PL-9XD%-9hY+lJnvOi9d>S^Wlla9wzJyO;%P5JC}H{wDW8g#95r22Cx>E>5W)z0^AL_-$k*m`QwLtM123#r*JXFUz--3u6erTdcfPYPNijwJ-MQc+oQ0jh7uVQ(bs5EQ+mMjDr0+oq`GSNCgunyS2_EcmazY>fOi3}`WkM(sPACBd4wR<XfCmx)p-)0Wz8ymK4u_}2Px#49%P1GdHp?)kfuaAnd)3ERTPp8FZMGQ04o+ERs7wnW_Q=PHUByY8$z&A&Nh1*v5C{bNzB|d5q|t+n6}(;+AMxD5LXk4$9L~urI~#BNN=Sacl%H<z5UfD#f(T$hi4%k!1cDT}K`N{FwjMIOv;g|uOFp0PT~5#z!F3?e$ZmkIXiAU>aPx0okYKg>Mq+683hW`rFVojM-Z-VKLU4Pd7g+?rT-&>BfEsuhbyO}1a+#j0vMO;CYD^y6vlu#Fa(mR_z;%8lbcfzkDss`ZH}_#m_KzFMmR43=WaD0Db3c*Qnlz<zUlVRypWe-$VcdHH+8}+pHps_)d<}hoUemi>GtAz7TL{O<=y;kbq3`N=TPMfudLb>YDC8wODoeq~kk>^`MQZcu9xEce>+qiMQxTf%yp<)zYP5;-g4azZ@)PPfp5bK$gKg#n7&JI63P|AqB`#Ct1S}}Q#^ix|X{{AU(sC^cTy3snXa)3s^gfk>1YSUWmOZAnUUlF3S`*4RyVqkGc1wpTv&4@z?OJ_``uucr8jaRy`WUL%snKXO7+)X9aT>>Q{5l7Jo*Fash24@tcjr{{w+`rywij&=zSMGN!Cqdf9zP7#;f9g(uzw*L8{dYJQ=2a2VPDuDINuTf-$Drdy1yVPZJpD8mM<@kh0#g5?7TMK*?3wqR|?%0`>E9U(k`lPVTBv~gft#gzLaf=tiJfFYs-;EHHD;H=qrD|EUw)#>aaCRhRupHY0Wmp4YD{7qHy+4KvL$J$?BhDDIyZ*dJ=~s;!rl|rMO9)7j68KBD?cLnIcIfGT9%Esy%v<I4Kn<;<cj4tFrp0+iKGSoE~2MPX+SPgLd&A9v+xwAwgSe3)c{q#|Mz}zQGW-BF3%r^^oU0-gz)Ifj}M|uxSxeG_W4rpm0w)50b|m`Hn5E(5fiahKJ5k@lEv-d8B^fLHh6#FDddislVtsn-?vtiw=_aq8~@j*~I@UrSl43qc0E-;^~hSk!z*}YFk`*;=C+8OyNsQ^kC_mYL69Xdhh^t9`W;`KHP?eNm)1>UW4oUw|zeQH|0KLb<r6@-f=ol6vOdC#s(KR4DQ2qHeqFMaev;^w@&xEiEG$AXnIwP&3iE!k93WPsae$~$=;xL^6$d+C7EP{T?QH?n<HZ*B&Gbiyfdp8lb+gwV@eJ9R&#2qJ$Bwi*J)ujIxXz16SW#guG$_7%@)NK17`@Fvz?c|AxqS3l&o4(f2D9+MWJMRTJ}y^DWt9Q@>F$BCKV_`BC<o>6JhDR@K8&smg3nHDY1G<J1Iuay4X_{(y_9Hl-+fey*V3jleq#zj-g^3VQea(t$rKyZINoL@zt_=v8UMQt5IDsYHdcfTQ~nk5z0djF7jne5fKrQjq@OW({&L|-^bTdUQ_ClJ2djc+#2Ug(y!aMa$dA*OKMNm$$dF)0i439lv3=KJ?qQ>000001mi#$Bp{Uv#ZviT*xU!yWsK4Y&ZLuA5`-a^G6p$g$iTn=00e*l06;f{oDP-I3Q*lTbVVw|wtB3g)L2m|{yUBL5C3F|ovt5YJnj>^&wX7)(O)uJ1merWunGmVv~&{v0JqDQJ4jpBvB%x@6{k*>W8JT+YwnO~4P*3HBHg~<<4d%5KF?V!8!nnH+YT`HZGlVSxaUv}A0tlq5gu2*i%RfAGxaU%3e4dv0^{Ke@qC0^{EWr%d@)x>s~(E}G#F|5uzVtbL@|@pegt#)%hzPRk~z%$s%**fy?|A{mX}f;__xN$+*M)Rn95Q@X?Z}B7N@-qF2si3lLMjwM66=f9cWS$0iYNT{5DQPlb-)rE?V0Ur+z;_nHjIs5M{3i;`4h;8y(a~p`VWKt+xRwo7?dmy!GFN@H-J7<PJ!;DhTuXGVYe6hb%^@13lhxub+&>e0i3vT`TP%eOhglS-?xejm$4Z47?36<;ogz2}zE_4Yvu)J)v}G6_Qlh(d|w`3+%}<2s+wu1K|ye)w})2w%j`y`6fu&hfYtsEcstsQt4s#acl>3vaYUr+zc7=3lOOv7MaJkoHjqB<HDQaP<P$Aeb=MZRILL;5Kz$85d#u7a_+N7eHuf50CWY^@=?s)ZMZ0+i&uZ|Gd<Z2y!>FSz<RKNp_eD9&+ylU6+a%n;h@y37fGh~`<PjLZw|ySL-k*W*!RsaPu0#NjrTz%>dkdE`#g^JYUVv{a%I%+CpcHz%G4VAxL`Mz8gO$9(U(hqn9c#31+<MP8+fw_YA3wZj#d=pS_UQ4Ip+bDwLSIpucajW%-(MH8}UAq%e<M;I1eyx?}dS*E{vh`xb=Z-aOcZ&sq5UPuy3E62(m4<D6f#e`4EX*HS}|Q<gY}X7=bbK-xBOMSo3gRYw~(iNqQkauIarGr1-g8M2>UKI!G&Ip(dQ3ZUsPEl`c%+R3OgxFLb3m8|TtUCgar(DAt%up%j6NVZSi%7%w9*+7#Te>gCGOJV$C81ZUHKgZ9HBIf3nfh?t`1wB7|nP1Q+wc$A>z^wy3KYD~D|+;l$;Ro%Oi{e|Asamy*>$C^VArzrh7+MhTf5s_gsJcgP?_#S_SNDN(T$RK02ica}XS3IR5ELCZNI&7YInRqM<1EI}#!6PD};84g;i?)^)H9A|d5j{8Z!buZ~QbyLWP<grV(ikP>rn7V5u7T62S74Qq6@)l{#q~<ANKU8hp-C>4K8?^=%F_{rGF8GAY{SbX{GJpua?IAKqJx(g0O+|;K0smZ@^ov%YnjUz=izy=ncjVWF}aCD9>{aEwlM-Ri$0Q$_EW29{hr&Bc3s6Rxrl+*sBdYtg!-EJA^4{c!C>I7`1A7Xm7GK6PN`|p+sPXVOqP*k%aZrQMI;+Wlmpckj%`}>+)GGiCJN9ejJh*iiAg>bIgSwf!BqmDI+$~9>7%G6x=OQ?eZw+yA2MmeUMtWX_~#?q+vs6;TFDi6OZyy(4ZU+f*s(|S&}4ZoCYNhpvpmLT9|O@x)x>y;SZO5>NdZ`qmnqbp-VDC!V~NX_Q{#T#odcOZx?XdWU^nkQFUUi1k7`q;l=qyKFk6&PU}lbQ+NW}B(M%o50&#kT{Z$tHqW}*z8P1{|(517el>VE;>a8i9+FWU<B~>qxfXEC;0}fh!wEST6paZ`QJ7G0!lmbf{%!kQ@gOG28lByx_rw~@fGs*FRFUqYdWpe8N9f-i=XcMKKF5W`kJfdJi>EC~#sX<Lss1KkeoYS5Q*FS@T-7p0`7r^~T;^1`t_hg}!ZN^VsO$5!ge{FLp$C6XyJPZ>9XS}KeKTzvqad*7m=+Pg1ViPc(&(3;nxk&AK<Q$L&{hY^Pl3a_JM@*qD5x~MCB@3>EDovF<J-8zPMAC^VL&;wf0WNZEkb#s}*G60_^{N`{A4)ByuK|U#xwjoKPpS$q_f4{=Zp^WpK@T_VmkqyW&etW8#TO9M!}HzE^{Y6nE!YBa$T!}EY@v(vv5gj%4D--X23elswhL@QP^8XY2Y^k+Xz(WgC~v}XK7JTGEHFy+TDQZP38;%&4Gy!~bwP>1)#m_G5g`GDHU}A;fIsaRNNt&>vaw^7Dym(Y6}xCK{mC_i=n39}3y#6y^q>4XDyW*R(t8zsNPQCkT?pEZ{f)cN-7Wz(FX~QN2%m>YoMzN;4H5=a1kmwvaSoz7P3mS~r(%GKlv0BixjEBv9~mmDUC}_{elxz@U1gNBe&KWkyNbat-TV6p8iaDXl`^I{9I9E3J-|3O+O}sF)+i<{fX^20qH>c(W{+bOSPvNC`u$6nDL|_E7F*md?AsF(Ng65Wz|#TN)dEoaOziq>;=0~^3*yN_HTLeFv|m#buXG-{J-Y{hlw#Y+Eo|yFfL3Byp;Yl5fXaJpw;|!!e5ktiU{#f1@_?(X9|ax7OnXmusYyb1>r6}A*EVakNnF=<Vc!l+`fL?>1F>Qt{EaG*A~uZZB&k^-RuxLosijiBMlC8WC3fsla&a~$fcZl*KsA`a`LG%a1Edd&D)FYMdG`SA0he5S28qc9mR@&auWgr924B*>jWX7W9~2HisMN^zPlR;qPdNNft+4Q$o4(B~GMUTA%O5=aBx;6z+$QCrEaSx!6FRQmAz&tzeEscDvp=h1<O{1dRt1O^osUDy74;pEIt0*~Kl3yoC%9s<z0Bl{CyB!XN0-NE#>#e9@mTXwd`Lv|@!AcW`KF7hVdqoyISzw*6naN3Xz1TlQ79V;L_Zug%~Pa;gf2;mlFTt~|GhB2{JjX@YkV$(@ZRa0mguqxJg)vs<S|2Y;Mn?6EINzFt#<U(#nQ4lMB|+)NYt16>qH=Gsn&Vah}hy$7mXNPOGPnz%;OB$OKidf%YMngx!sDNk;M4xow3X5Wct(D;~V+lfSj$R@ppL%(t(heW!LGbqAM!1p|`$cot;eII-p(GSLnXu`T=4c)EWwC*r~VR{d$mtIC>ChZM`SW;kw>1#7Bt&Hq(N6N|z^RH768~DUXz6Plw6fuBumW<tZWWvoW@}KdsKaDsLBA^^mgKhsBe2ub@Qnq%jSV!3QP3?6in-yF`VC=Ho{LUwUwu3BT3S=!Ghp*5Es_cJE9v6duJb`DhNNyM$4b`74;P@Wr&SIbCQY^Wz^2XQ3pAl5F>>ttqd)7RCQ%#T1zXBUsM21i1(duRX$PGk3eI;--Ifyz5j`Ln5Oz0X6!CT2w#LUl9A1m|4S7NHiH9siXqmW_aTL->&Ib+PGV-U*)~9E{C;qSyr|A_+B$-KjS+92|#|qpD1Sy^Pa|<*PYR#b1b1<ebR|FZX{kuyM#{XHHxHrMT;bCOD|F(I^m42z@{n`xNd8@E;<f)4R3v0q|U-@sfp|GjiVlvTKvjc>XGQH;d#W~U5>Y<c5myY#}ix!i9)zlB9<pD4_y)q#gCL6#2$|T39QWcDgpk1W$%i}+){<CQ>1kIY`rX^3Rq$SR9}<0ce4E_(6|#=MZ!vHl5Nl&0LDmq_W7_jv&uYDW)VfS=E*H^0IpoF_6XX`WIT$IZDuUbp}z%amipZ>f&~JhRiIi{7NP75@NcJ0z%9Jls4ELk=H9!Kt`f$9_33mvo7pQIu<UvhD&g(BnT#ebkd&fs>t+rMr&al(Hl*yT-4R}`@VLS>uPZT-1wGYGZxZG(Ty_(o*hWg;_|2v^#PeF+s=z8?ZXjsAb0&Ekj8KSYbo?_?5%tq0;#&f~KV1=kW8XN(TdsLfy(yc)bdHj*!4`3pAhj9)la9lX1HEbl<$l<o7sWXmzMi$EO$e$|d-djbWPq^l(3rGT{{}haSf^X9)VS}pslGwnoR3q~9c4ycPebi((4#`}t3d_a=gN33^)Gs7vW;dh9Y&P)t*Gv`-@ciw#Y-sOlFS9+bgcLk(@A`K6lBY&dw2k_!*G%J%*#OqYV2PB{;vWh_#Kw}Tv%Y2RN*oij%gjtKU7S6x!~?6$w!E@I%Z2}6u9FXjDckT@#`bg0#Z{<#Zqm~wE`&gve9+%N+ncW`K;*FH1vUYu)x`F`4u!+mfvO;rOXAq3B3@F<*bhNU8Cs+1Mi%Bc*qH^F6R<Vs4+gMpgo`uhLfdk`mUU6_5n?R9y$hdV;czH5c4VuT_-6mBMX<*Cx(}GN*Z}KHP2&D+l#2lt0T*DC-KsNPzpmmVO1%!=_;sPeB)KhnBQK<3?KnQ{lmJQUCY&Z2u<w44Q$hosFl<B1(UUZnp7d0!@#bKgUEf|Vy@w<ufn3A8dwG+mR5PGPKr&W2KxS}$R<iO`XfTATw9HdRYoI;S)}1zhml|G_z&nF+i$OublE4oFZ4lO9*&m;5aQwEr7EpBM;wjMf`-(w-W2fB24+!$GtLKwmP9@&XC1}$bpnw%sJxs6Ihh}OLDQ<V?MCRo2T2n}uvl!NS8K_O%Uj`CmNOl-N6P^9^EUP&bbJnceeq*yq46AJIsGw((Bz-{nin?z|NKYS%NGlP1gVg(+8TeCtDJ}yBpaZ?TIBpRi+;*Y8|*)+EpH?^?EsrXbpdfhZzSgIEQ6-rt^a#`*TH+;i<K^A@Y}DDQI6+LO?%;kIRI^qU*5V)MBuF+rRrTG5ZgC-CsrWs0Wx*@LED1eFLyxOUXnk`?ubE*U^f+woD4OIG-@Umb~L?Wf(RD8r5&RpB(zb`w8^GB@yKRVAIG02Hl1V#fn9Ku{A+9k0Tf#5QpE^Jj>eY=o%8pC1PFL=b2P17Xe0=swapb2y>J4W)J9V<;W_k1Dvy@n?L+>23OgMgLk5w1NDUVxqCF)PCS}#X|7M38CqHz+6cj)FHy>qD_ww0v_bo)lON5o!tt8qZ8wBp70J1XYiG&#_|LF~z$_Y=m+Od>6kXLxhWgr9eiqF|%AIoE!s<w_dAW+q@k^ZA$kSeb)8-45M;Ik5b?m6%}W~EaSc0!}VCkbHUG<<LY3#%!?y<`*58`ga5-U_PaPnz_GQ!UW$!AizIs2oyr)9J#q>q*JC!677$BwV`fWS4sjPgbD-==fa5Q@32H1(MX<Cg(L;n-F58ACZiT_<1i$TgZHUv78)CvZ%~vBLLJ`u1G*~CrKe#<Qxdn1)bm<M9J|ArNS?vG;vyKD<z$gwlzvS0DQ%y+j$J;IHOZ|Xqhr*Koqr#zMQE@D!$jLjr@YCLKH_<o58hb+}U19gIINc?i8U^2^+a1&_PFV;&fq&Q48{eU`hUs$~jITqlMfCGB9NAOj|%m#%E1P(y2>&2Z|V{C7MGMOTfY$wo~Sy&AxZvIdTZ=jwD_MN26PjU9<7HG~N4lEu=fW16+umBuzxMjt*xpqFgBWhO)#Re+bR4?t$Kj-P(-s0fDAQer1yfyxjQ|L;`DDNi9V8oARY;rmlE0_lGK0j^>U-C|Q;M3$Z*@b}xI9pB|N`75uo=t~DSyJIEn$UkJ)WBs3vCW%E|d$blUJJ=jPGdy&>IC;e-_QgW^cygB>DP(%#TQ<fu7`7Yt#-bH|pP(r89iu5I$lmNa$;R|S{`r5xK&gh<!3{g)8oWJBfgEUWYxn?|gIli^nstjvhvxJ6AOXGw1QMFN;Q~)oDJC|?A<9y&+{5kcg)J67=aLvX8`M^0JAT#htCK3Rw;&T-iJ?fLnJ$YOtN=G5+b>^);$KZEc3WPZYW_a=eVt{>q11Ym{`x#UVnu(!^>h-qL(OM<UJTgvlk@v+h$X`hEf?;G3Z*6X<&J|zl)e!9el-d64%#>*1^)d))wE%6~W+D>Am7?qzc3VSjw2V*lt5^*jR(^#~`I(Vx%kfy60yE`U_0epFSp+znLtrcwFe*~u1dHm@Tz4YtyoiQcV2e0xH|D-PwD?N9s%FN8BmUj%23&zafI7+V$~=O-{)@DoxnT~c10*(3d|PNrV`Ik_vD>?C99c0c>gKdGi3n3H^;=SLdxmzhcpidKwR$vp0U<rRiQ=<cF=u1H$N*xUJMRg*(i+yn-*8|ZS}o!^bY#Ecnotkot}yd#Dq%&NT|K;kF*Xu8`U61Zjs4x5Py7{7sAbTNSon~JG^ejwrC#GWixOY8B;4p-yqR?&y+$){T8AZh?Cjb=6d#zat#FuJN_TLtKqv5#QFjiEpo5G`I;^V6(|?ICrDzjUR{a&Fj^l#d#eF)d^_1!<r8jUVQpQ;}IXGnr?vvCcr^ERE*5dbM>{GGP)n!Nt)zHHWLKC0y!5gEr1l5gG1`k?NGTzU(U=gqxMpG}cl=@|_72?RWBc@8J%?t()PLD0z@r2=*ZT4AV`IH7uhu)uF7(`p)l6bsLgOHXEk(THUF?_8fi5D}(aDZoOE`150F99LBfNFgKbV^c{z?CFOV8wZ}tA$3JzFh9ni0orDE|e32L@NY^q?>bof9!lB2jv5BeHrIlL$IjV-sfFCnx@3IZ6R3!f-%MyG%U>NVB||<`R!I~ALSMcoWF^GLu1G~xjY{t)urzrw090gJz4MtCkvBGPZQssn-(_~!Q>~ZxL*)%AUJ<kB#|-C{J8yO<?ZGSTipu*^RC3sB)7b0=lCl6vWg5;lXN09b)s2SG$t1iw9Ic1)I|tvvj(aVuDbY3iOmZ+%xj_^&kX6LK%{9juPE;%jU$JqIFC-d>6v_ZDQ1}?i$|COvdI*`ll652bjw6KouZ8OP#Ffl%3)TtK3I$vVOS#ENyBfVjq}Psjz}PO??k6lK{Q1(lL|AkAk-aYd}m3iT@Fc5{V^Vag~e#gbVM|1?5wl{4Kn<3(WCG*#R9gn^T?L;<lbc(0jNF?Tis0=XJO^xUyhrY!mKP*$*(G*(PJ9H#0V1TorDKym~8ss;$VPs=+*khlYNsk$IDFyxKMb2G>CuKB{;&c5xm68317Cgd<;?VO5dSF3w+{3{^v-Z1A_;4l!1jh0^230iCm+`f8Aj_t*jRBJ;Mh!-cuqPy$_lxnHxQ|ckg#jo_{k8?FH_!KE}1Z?-GcQcM?0rBB)e_7kHfTU&84T{;UcU98kCj61I8N3K67)gUSj{Iall70-=e`2q34;WU|)`!)UOtnCo;dL;q%wHojP2f18-iX^jSnWs4b3#@+e!$j59?@nC)Nl)KUdB8yNe8iwjH!`r=#3@CyT<q&BmwK9|n;M#<py;?MjL83zp69^I)Ji+(@#duIeZzGmBA#<h^n8gjOR8o7fw1A=#I>kKaa*ayl(IGGhEHaAzGbgsRxG=bdQ_b|c&xUb5mk8V>KLf770KMDV`D%n`=-yzOEfoF=S}PE+nga-#I4<&|2rMSTZAZN&ih1cSn6B90u5GWZoC%D%uA>KyW<|c1<|f3NpZtyC#^4C1Ss$zQcLAjoFu%sDffuLUf>J6zx2*LZyFDwWi;*xyJ7v=WL?<nHou*OdbXEu}b&a^%t{w=V&!2FPS$D(a0J+Dsn!@?Zq3cexXnN0ryz{zjHoMJ`yV(3V+@FVd7GI3kRSK1&Q{4p(H(QbI?#gLX{o^)hc;JHEg;4iOx6wmhP6Fkq4njThC>A}0jHjSRIHit@XZqHBgN=u0QN$lxVLV5mMJoDADMlyxeB1y)vUw>OfrwV^20rk>g!FexG7}X)l76%@XHe`ik7I6&rbbyIxdn5bXnDCn7!6?IVUKiwJEA_8yH~>Dd68eISk4<E@J9n>g}MTIzi$vM$UqQy?1@-r4^h-F<3b`s#HAZ_6T5fsZn2fG0mXY+T?(T?6(6{x`$$=DjvEm{ne56c5!1lXQ~zF~Qumr2h`E)Ver`8EpP<eHmFoR6g<w>!uk%JoGY7r!MC5OMpxI0ZGLo<Uf|b#dA$l*@X;*6vw$=3hI5*-Shx-*)zl%B0j$Z>Q5rqBSkMTtjr1ukNN79yJ3NZLoR#1?WoH@gohkwI3UOq6233D$>=Ap~w74#&QR*8>tnDY-9(_MO{Y^)foo<YRQE--{<XfZvHCv%n^RgZ`&;1y$@B(oyU2O7mrxrO=H5%Nr<q~{te{~$G<^MvaZP7U83=2-$vz-J}+&KxDM+fR~XX?C?`IWq)vpH$}y&8wC`_%IoVE(7v#01f-(7=7=~AQj;_LO0@W+;N4@*bS+U#pV@t)V?c2ifIiT)Q3%5_iptdTUT1Wm%*=E*x1;MMZf=Q;%uDR8l%}W#Ww5J9@)9a$D9CgB>VV;d@p4VfzL@^8w4Z{u(2Q6o^dWG85vXxk___gN>Gynz1{4RfU5uu&gvTX`milIpmdp=<532{C^MzjM?>gwezlPb@`4WVLS|o+dP?pkh|ZhO)5cIXQv1NYMcmya=9#9WQw5?#9aT&H&F5VPPZSHDeT>-n1k}x3IK|QwD6o0gu*_~X2s@2lQ!mR!VU8J<x#L^wcY%_wg`B1ny>p<aqI_cwe5+K`G6)oQ=j(vDCI9Cvs*aCZAExEqHj32^;OZRqx4z3!hKKIl^%ojyIEEvN`3N{LYYT^2$TtklsPIgO%b$QLtMn&!%*INhB(<{1=nIY19Q#SF3k1JfEI#h3W_a=DQPu9NuHnVr(A7TM(j(p{Bt6$O8>F*}DDhXlwO}zrmm3R#fG20>9cFmkumufG&kyc2Fk%Yz#z>e8LidCKoEvLWs-(-bn+wn~&<mhH&5=uL=)$T3Q3Vm=R4O71&6_ZiFtNAN?w_Lx!k_Wl`lSi#wk(km$yVeW)Eh!X2n=A@QU4zkzGgp*nb9D=wxm#}Rc;`x1uQV-H2<0gZ-y9r$POwXMr690PFn6PEXizW;NAhMU}=K7JaL?qTiG8|%rJfWe-B8I?=Z;Aq>PDm8p%Q8FX2m0V}{RKw=*onXQCaLD?0%R2V+Acgye-(!;+rBrb)%N!2+cu<xsER4kFc=k~oNF+X(P!)R8%ZDIAuPD6-)v!cV-KmU?OfP)!dB*i=ESGY4pn!a1bMXQjD)VJBewOIEDLMjeF4DC7d~TuUm;^r~FI&Cf@lU}Kb_Cchu>p{PDzVT(!Wq?7iASoR+&o6vgIz6l45NIBOx`&ht(gmk(11RNvt`Quy6g;qfww`lFESkC|fNR8ndP2yOR-%680ta=q<>0v;g+df8W&CVuq0BG;ODe7f_5VKUB(vo$GQx9rG7ZJK#vYBaJ9v&bU&Bdg;ZxW84NTrg!-q%->s-VY1=0=ynCgtv7sf}fuFb%Mab5Vj+O*$rsXA~5E-2Y}kth=1*ak&BpQ2+w0tfN5}7x<<4RK>AY>k`B%T6~v>C8G1bUMgi=CsPCO%rtbImpKsZ)gBGcZhlxhvSh(k5NR-gXEP@_9*Ph3?Jd={1^ZTLh#O5lQTs%Zbp4|{4W&O=dqk|(%IE2Pms|+)nV@v6|DNQ)Nr{(Hn0W7RB8l26)e;{R6lWoSBopr&R;`>$!X7MnQgGI3sMhG3aA$4M!QYw*vZKeMwH9Su0O=}oC1oG|X&_%+ByIT#jJo>;Dr;@<@TZhE__Ks;rW;~vTmkt6*Ueb8+WKm|a4iC`Rv<FIL1YrNJwE?h09lYY<6_Kl-Wm0)p&yhdv~+?*!q@p>Df@-7M+em6Er_#^7zU04iB`M?(y-X|1#!c0e5svFnDFfD=hW}`mcX#3)T-_Z&iXCkc}Br#T#ury@E|1-VU!pyCeYR(dP$^b1=upCb|sEc$D5xvGIy=eksq7o=3&7qE$+mXcph2ovl6LUc<x5B7HzHW7rWLnsz8uV072<QtaF^uy$|~MwL4q7GdRqP6J*@&pcCkn<OI4mCs2tJCL2f7>471#I-fN|?|9$=fl<5^i4Dc|PCH<bTmybYhh*J1AalGHI?W8C(|WNJs|cTwlH+OK=D;(1N|)GSz>8Q@F)+KwH`aQw{#d=_p({mRDL8SNdb4iUY4*O55>l8ZTpH0ls%(Dd0eSVpj1jKt$hrWa->%ZQ@AQE;m?o|QwUdN4(;`4jBSIladT3hk-%GdX8k8FY<;vOV*zTb;jd)N7K4sdS5*Fp5v$@yyb}cRn{(6M7HN5d+pLE&*RC7DE<dG)_DLD)BiDH0Q$d6!Q(&SHn0r;Tx^S7MHBJ=a>a*KNhZK!n4e7jz6jnRh#jZ-eX%yOyLxsX)ydkH_Av@A&|E><<;Vj1{_f=HovmIDz(X1rq-*dKu9)_G7Uy~<oDC2zsb4t7WE;7B4nv+PI{-)2pv`hA6nE=?dQ7#QV-jmRRldnjfS)b-^vcf5ckj;3-kYXfp_RJaBghgLMOXlyq^lLNQY;7hfI`e(rVv=Nbug?8n;DFb9#y)5By4L<z6Kruh&d`)uw(Qty{1`X)GCGO^Og^bucH-nrIL+DFWy{EBQKTAz)KS`;h0&qh~$@Y)J1N(}lW+Z=N-w6fF;YrP4O55u*LUM4eS86V2nw?wP>9YkAXnb0*<rIpvXL3q%z<~M|DdIG!PS4P;RlebCV_(cXUd&is)6xz8l}2MSY~YedW@Hu-+!Lc8cpMNqezI-~;a?>bMes#n5D>nSYmxXVQGq4M4iOPKh%H`nD%}$M<e!Xg<itqv2ouDr$8JXrnj<;vvO;)c0Sijgok=ldxk5CfbR%XI+JcsxvPRk!-I|M+DRlRjj{)(LG?7?ECp)~I&ISO&*sb*l7=toIGcZ`?JWo0tLA|}Wj}o~xFJKuDk;-a?u=*3+AMV>Uf<)X;#Nc6f)v@7xHuqA;<k5ySu~?tH*kDQV$meKt0|C^S0ik}f*4UBtA1=<UD4JZ3?j`%)yGoZBzC^K+xTYZxNckF-y?n9K<*bWYRRh*SP0F-l%07m&rpcsXv^g0^#{B(H9%3MD6vDI?g`JLj0WkD%SQm5T{WXgBPl3)80%W4r7<HgPk(zE{UZARJSZfU0HOGsWA#7|t$Uo#26_X4ZA7tjSViDG&b4R?r&n;>>dT&umAeqJjerKtUA36Z>SQmZ%@6G>bX&zP1n?4T9{AxxtEC7)Wh&xysfM`xo$OIDPl;vm+PwJKdI%FWDGoxYu!vCXD_9s3p78u)aFWYAO)F)rkB(5FRz);#|=BBH_?Cj(z{?`7{IqB9tY6e4qv(bu#P%wqQ%$>nq90yvryy_~Sbp{jCPx{ui)PX%@zbD7hKzGZ+@4j4cD`unJpy}h>ZFBjfwKli19!H8&POwETFSmTsbwAy>HWE7j$01Nhd@m_XR`9Eh*4Yh|9-JGREJSFkmzhj_5f6Yptgh3`&n!$I{CI`0?I4k$xDr~XW{IZ;>oSOfEFjBZ&~*2a_p}-V>zsDVP_!}pz?%W1=KZUA0p40}k92zbu}LN5I8*r)V#g4YV+M9KTjHO@e{SJ%1j(x-@;zmNij^nvRyF6KqDT4!f(W1yjhT6dpl=eJ<<S_d1}He-I&k;m$GrqR8BnsmS3pp(j^|W;1N#!e>CUq&V4NAoM$7<&7$rNZugjY~#u05^s+rc9YxbNDnc`bGS0-cQc-}K{W^)$BGa9bY)Z>J2pqoSl9^e5{F&m;mM(p{+V#N*?5vDztcbHF}P{Rh%JhZ-)HZQQLz<JP13Ev}NT`Eu2@^tlN4+FQ`kTB~cSwGOwzQBRx%;6f8vo>2z1cur$A{!~IZokh+1xNs2O;<*BZpAk_2xhV^pU{kO;xa%R&?>9_cY|7>#cfME=P%l%>e&2wpeJ106W_PfjO4C8T9>U6xO{y5Obg+!8{7L2@nC-#`ql}fV&KreOI~GJ_5ja-$Rr*kZRPHMapj(b&tQ=DN1I6#U`>tlGei*r)7g%&v1MG*@o2u+<1?95Dqc^-;P1`Z?{tYzInA#0-vktfwoq7r)Q_k;RmiGw^bB+ahBC9u1)Zni^g%-zjAmlz*>L-Vsnq?xuDOH;of<S!NW&;W1ma|t7MR$|<`R_S9$;-srPDuD-Ig%<VR8gPef{oJ)im=~5&Wsbewdb^LWS7-*=Uw>zKEtr%%r{L?Tv~o)3=->DQG{Yov0CA^4#P^DiYtsENZaCP;Gx}5n8C;2|d3GmF~lK4A)OTzq=j-WC!3WvQR<!{RdF50f=ROrb5DBUNNOj_uW{<=o*}PSfi#6#AlA<7Tcm`Co}cB$D0(G%0roSs;ar~Pi}%GkO~e`4N0Ut-)4|e-1Us62kX_Pjps1s2F|{|8(H7537&8b1jcHU%$DcTCnai|EKrDpdw-(wMgot)u^Qa<nqeu6=a|EUZaq@e3M*15;DX*PGK8F??P`T4f~w{?DB^I0a0fUQKJMacmR9<14vji~YBXSqLW*lKQfAV`@;48Adjv2U?UE&9asgd+6BWc$c$xxOemYKTr4H=%XYA5=+Nm8=w+rtNtOEtL&XzspX;0+c2D>yy7KPqrSim;hvA4=)5|#(Vy-WERgv^{S5lmspg~ad8rTl^c<yf0sMvy0G&h7`H>Sz<Vk`H)MRbwVp>330XJAYkPXy(+r7%?l%d!YcO=`=PD2Tz~LcBQE!Cc^NWz*|)_Dii>~WuS8rs46jQ0&gc3qu0_IRDT5*8m@mHDbl#n59uB%vFH0wSs@<S4VJhRg5k;!wQ7L3+w-M1xp+jM<%^4c)j{fx?vTvB2<L*DDR`pdf%wHtzXXh$gRVmABeUkhL(t?1Be|=ajJG6!SVSJj6q28D&U2SGuCs6!Q$7rEW<`vGq?kNi7&J8>>cL=rGh2H`+jy24!H?;Ug-fJh?U2kvlPDCKNJnk&4u#R<gh<iA%y6raWP<VlZF2cj23`g2W=_{sF;);I7H?NWsqyC+wrtDBY459?w*+}@m!DAuCX$+6+FVqv67!(pJXTa|_Ci`X5KJNlG0q3X0{zldk-^2@P-mW-eA}CUk5xbv=?h=PepB(EXT)hnzyhfG5**q0Y`!_d=4$&wvllg*!c8@NHgnv3wD(x^?J!j0e>^N3l_(cfn*7eC)~RiW1?+%(j<Sx0>}oV<sM+;hW7PK+ZzZyqZjl94f5&gb9-7I&p!Mtd>Wwlp<7Sq^KZsB?NM=yvMRwBYzB0{g>Q~ja>gvBK9Uo9Egt1U-8=wV?o{n-_F7{jaLFAro+bqV5doqZrwvSkEV2|Lnzje#r8i|B|_1E%3gO-v^7^9hvWN#euCmNkC7_XE&0+Mp+RD2rT)kpi20EM0?6o8zrWw`&gs;S{Sgrg(OVDv{FVvJRI|8t7WCt<0KYS6HO$Rw~)DlCnv)$)BcoAagUf*k5AvRIhQ2}z|XwA<vMqF(riWHo@7RiT$afh?p+oqlY)fM*<j>~wxAxkP9Kpai+2e6{hmd(IjfAD6s!IWU5{-(|r2elujd9JA#ZkvK}tJUjDr53@zZrBDOFXx?r(;fbsT&mxk_Rk%XLv~G3_nnvqA1h0|;^i%BLwJC$J#|GD=@xv__b_gu7a1!JG@wcJ_*u;d`iZ6n-2`Rm(If}EX8nV)l)VSujfpt@|0Pv-_rnCyTN@MJygD&wiTdA9o*PR!{P0jlQ8@Ava&7OgH3_>uV`Y?EuShEIW3_?d&Y;LJJk?k#-bHN3zc4NtcNf5Pk&BrZJq<27UFNricb~+cdAT*j1f%AN5I-}!;m%iays<)kw7#({0IW!Qp2I2QdB=aj1RxZkLynquF;bhc3`ITIXgslk7$HNb44I<@`*mBAKoo+aSMj437Ng8xn2LqlD4A+RLjcc8*oSK}ma`AGWFS1R$B}Xq_QWQ2AsiqLl1XxLlBUU}rScaYDIs_v&^#Ulas3sPHxX@4v6N<{Rk500X@xsc^;_<g!bYL&GhX#x9Rgw>XccYiYub~gxce=6eh^T3cqV%CeVk4DXy7xLBx3cM!rcgTxSfKZ&r}l<@x&89B{z4VD;QD=E%ps!<F~t~05k+I{1w)SzoH6SZCQETxUOS=Q@u%b_G%G3bfK75wf2MltXyySmFdH-~`pKBO<Y_<4LTGHPyRg|o?5|G3@z*yetI-`}O<4L%_A#l((aR-(-?R=eG)D25VMX(SulV(^Uq#P(JK%|)Ad5cSH>r*>5w2s?+X^Eb^fudp{c}Z`x2KS3tqvn}Oh@DYzcG__&RL6A(SRF3L#K^)nxJ;rv1^^f0y~E#w;)_}AMk2cLebS<ZIXX@-h6<2M$lAI?4NThX3nT5fCN_wQ41vza~h(lA%YlsXT>ljedj_@y3UpAoiWN5I{NNNtas3l-V3h}M4?-qEzLAuh7iFJz;Y#~uHGDc{a{Cwqa_C=lt^3T>Cc7@1sejxu-rmkgaHx6xOy1#OPkAXeG3WM=!1dvLk%v<@&Qc^IYR`_aKe}OK*6<LFu$`-d&H#&jcFRfJi!CPAT;h7HjMd>H1xy1?xR9n@Jk6{CWI2c%;S)06m7FsF+p}cs)4QKO;NU?@>v0`kUpc>r)__DZ`h}CfjnBuvWPrz0SEe&f%$JXQNYPLfV6_DG5GkN(uJYE$QwJPbc6j$Z6sWB^*HsLOl?~?zCa52462YCIvn@H5sB^hgrcCoGqftc^~D34UF?bYh6U_*065Wx4rh0XXv}jmp)|!n6YWt;u9vXRlnZeSSb_`gT-BM_ug>6()){+ZKoWofk%IbRX`P$T3k7)^7E8AtN82LK3WWGKs+w(z7<XbT$wxbf4jDTkcX;49McWW2JcUJPcPIn|$U3Ra+A?6_h(T${P_RaXF^hl|A33MHNbWhdh&p;}DzvMrQ@3r8oM<LFBS=BJF!{Fy_5X$`m2VK$q3*V4%(Y5>0YcIlXai*0_l`oG2l&njDgfer_WPu&H_-$}3J%4%8l8H@&LUIPN|4-!ouriDBc?hGbpMhu1-1q`mc{~XVfmdf7j4|d9F`M=pvHNnyR7KR5-)}4MU@ETMy4hCV#$_9lG8m0FFT8f`*##Kyub=|2c+V(-fH08ODAI*bVT)Ds(50=gZ;LrhPm3~Wb@4oi?@_gn>w#%7iOO$E=WaDxo8T2J$+R%P#2w3GY)Y)-%MaQ62{xau|~4H_aUbw2P}rpBTJrz{x#Ba^c}$K^ha|P(@Da$ON5!U4~u}-{CXEk>QEyEgo{B;*q{}lNt95JOdKBXit`2_$UI8a#&3*Eq4macAMy6;PhL{I*oHBfOJw_($4(pE`G7&hg)(F9NTrC<DB!h&jOaK&;nQ1zi~#s{sGMG)%+E#EFcUJ|bKvwxvUqba6RS8a&2qFyW3VpLaLQqnl&Hj(JKt0#T)#2LtzU-or|rfK7M2oc#{g(CPk^F~!*3p?&b5ip_)>cLOi&jW3Lc2>vJZ!nu@RXdk3IZE`0}P5BhEQBaln&;-|a?s!Nz#3evZ#31yF;3t_A+?#N+1xZ1C1tppB&~&D@k+zE-MyeP`{xVfsUaOF>u*Ih{1e1zMdi5NdBmRQYOx8lKC^Lj=vdgz;Q%H$zKwv6(hF5xK$BykTK3epu;Q?`W6fQ+MNF+8rmennYCI#jr&vrjV#=k-+R8Lte=-A%4Z7CJLk4BBtwc{*(z#jDkP3k)9g*#wa#lBj=JvcFR$K-E<b64NN(mw3Bu3cYzRrhQgWJPB?_Ys*qME7pUKh5l*cu(;4r~CE79Yin$|8DK4}z^^$3?xDF!ZJo+vfZcM_*p)lke^m#oMZvHFNc26CbXS;L9#E1c;gOJ>uSb~KE1@=%StlD@Y4F1%B1{=@@dKe4MJ(C`tWhQxm4>Sk}!i@%IM;&n{QuBG5u%=TsCF=N1l*?dJI+%y&I6yw~{I3?x_-lIt_KqKInEtWYz(C&4!x|V%kcpKkfhFbkSz)UmNajXvl=Yds_&*z8lcpRTJ;Tj?yVHEKH|4-#T*gOdX;lC5H7GimhprzLuIkd-+L}j`{d#IfdtD?!xo4Fc^4}GJRH6@;X%^j_F%j>n*``{AyV-@y)R@-Gz#Kj}c6KTXtA&1fOq%g-j>dGJ|G<j989j@;l?u3np?h8wA9p9hgu_aBVCuq<Lk7pDBV)(grJoXy0ouEAE*=Y+LRda2k~#!w9F#XG9)&X*uWp3aDQc3v&Xy=rAD@|B|JDX~Wv~J~D}#(=e4-6h1jJ^yS3Hd|e?_~x%-Nm7b|=m3L6(rsCG%f9U5mJ9&IdmW8J*_RSkof-MGZdnue4!OIVz-JL_ZtX%a6Re#^xpba?b**qZ%~oKUV8=14a|Xiq#E^w9A#;Wrf+Q^s3CD7kR5YiDA)2*Xp^=e`#l9Xl`<4XjDY>08QNy&ip~<21VcQ-!9U|zhmKCccmbyFTFX(-~nB`dl9%aWMLcVFOSla^+8bIs4?24*oOwv_LmC{7#w2S@|hqUakk?f;G5cUC_biQ<7u@45V4;x;eiv1^F#**m|!RzRlxjJTL^mv)LIN@Pp7hjYB-H$dAuNGh*50PIftWHO~$IP=Kq>?FBxB^kQP?XHJHLtUo~oGi{U9Bo{1D6P%=|EK0}%Lj$S%{xN<!?_zGH}*HW5X6U}Dy4<?s+xYDY{oA3r|;_R8EvH+;2c)UZ7H}jVyfNHj(u^*dXJEX>NQOw2^_~itkBhk#~*o#}}2Wg={hII8fUdPbAZ)=22mo@(Rn{DlKZAJP}z+bUJ5Ixy(Q4;2Ch7hh2+<tLJSD<H7w$|%o63$O;MH!xp_rIxbU>=Z`)9hd)y(XN9`4?8^dW!w_8_^6`Gn^fKK*(=;GKyyKv^Bx>aonJqr>qGB(`j8RdUuSN;<L>7)nF`x-IX$p7Qcq>WfOW})0=+;TxAU=iTm{fUaHTv8s@|lCph)z(w>*zR21kC`jKb_)?)FHE0JsKfB|KafO@gi*gS{N(aIZbjEH}IiZ^3m(kcnX0j|d6%o@Y`=3c62_G`%sby#2G$#&1<N|gG#oY@>6(ya$rzIU$oqQ5s;v3n;)fdD1{$j5AU^Y|uVk6Psl1>7w)c#Z@HrH<dZR*TF3<cWdthPZUglxf@D$(GQK2liXvEneHfUKWY>))EYxm62YLn`dBd$96m4S`BXvQv4P+Zq-wDN)qif!pAerd@0rNoyg;DBxNvB#b5Q)rVRk)_sJb2>udOhwlJBeOBDiJ;!wQcT?Rr4mt*?h_kFm`oC8Vem`Ap0YVwDaG~$v(=T%UCTw<uIl|v<<hB6!JDMelZ_-0aEOKNrl_}Gx#x{iJs-9!clW#xwelaSp-BZ586s#tGaGK8fudTBD=-(-^7MKB4(ihrwPAA-L$8lY6d%ff?&<Ii-$>~|m+;~Q1KW|F?v^YeMVp`BEY=n{~sI7p}tev*Zxme!~zHKv_y+V*<=<sNU7nP-XpgYU%sZyGlBqN>^^dX}Ul8s^+c&yaH-ibAv_Q3E$r^60l$rQ!nF@SCa!!E1giZrgHCIVpFE08gKB7lb`Za+pnykBE3h&r#uYos&=M3mc1Y&~$`6y#f+aJ4tkfRu<Na28CPDI&nJGBd^yPs>^eja$hJ?!=ddK1~pEDz=w~+K)m+dsMA5!6a<>sE(6*GEWEWXi}hRfvc2bL+?1=4uG+icjfa2NyIY#|x$&*GPQx1-zbk=JgK3Zf9;*~6`J3B{&GYpeh8h*}_81zi5#NgjZfC$CCpbQ~AmZbPOx)c>^Y#vJwQxn+(c9IdjAW8(-ni}!oxeJtEmwdo?Dj)bf$<p`VwTQiJVz2b)C$9Lx}@S!H3~LINxHz2)F-<`Q5Do6e{6G$EBo?J0C$Ri)+!m|A@sp}rzC7CpBgj7zjcW=gGb2PIdD#*`O(yKxD|QiX=0@<H3!klSXK~*3mjFY;dMCU0R8$DHocK!+Q5%5r+DAHL{XxdOtgK*?dPP9K`$oyQ7^%Bm-kF_cVj<3sq7B70Z5hv3GHc>OKkbomD(BmgGk_4564ddC<*_Q?-*}JWHNU#6_Tbt3GI^@q}2{9TAg#@JFEmY!)ZU*_+z#RE#v!|=PjMidw3<ALlKb%$|;2ksK`l>!bLN#+gq2Rmn+1a-9IBMAE9~%@$x;sP7s<2D2jNy6%uNw7%2XVsS{*R8t=p1l2sPIVrJ$Q(X$TU%yUw3CypnEwE`2MJ3REk@zhKUL{g;{um*X2I1Wa+$6;!$piXV<^u}v(7@12SZS7hKne2yzM46=rLr&<KME!t_{4f#CCjEWIJlL?B!AC$8cxj|n`rDa|(#ifx7Z(A{22!R!ij5nOwj>L9@0l?D)d*J|J~3%E1wh`KFi_di^T|4MPr3i;(ZfY{G_6g9vB&z6fB{rIWWaNUfAoJ-n}B7l@m75Rb(*>4w~z%ihS^vHQY(DYn^tDJC5YKuFC-A*#wvo06NymEEz<$ss0C<(u?LI&iUgWH+4CT!P0<c)0?2qLRlwqy0ca5&Fj_fEl*xLxu)~O15`oW3#~}s7dDj#b40V6RMoQ7kf-6Lj!S58F8)UX9nA)EyAJKv<S-X4?-lxP6Y%RHqF3ppa0nT$ptkFQbcoW7gN$RdKM?xn-7N1$2K=HR~VsuC&%$BBv3g1(Im53G022_TBBaT@U39lKEE>InEJCm=6zSnsk_xM%JbrBE}*|fzK7Ve4s2%{JZ{%-xAXMuRi5MWD&VcPyG!!AyG@y*o#x2PpL@0A|T|8BZT%MyTI;oSV~30u;aZ0ZR8>%L^j3$wZT0Ac>t1SW_FOt3E=ow4KEMCRMCFH9Suv!{2ks1Z%8)O32&ContLUQx}$go1y*HbcTGemOC_(S1QFt)a}H6H^`mXjD%G7gS?Z6h^_$<3B7Rz@5tI=}+K8v*Xjz#t8Skuk@vN5~fp#E~s{06ynZiNU-Wi;9pBTb<YFwNxZ1U=Q!M&)_lA|kRjS)DHciK<#qg&b4xKc$nvtUnOHje#EdHCg}Lfw2xW}VTV(rlJQs19V~^j{A3IUyfl+R7ud&0cU?IxBU&M2a$e$ZkbGXz&{{~%7O%nro?8a5qiMRy%=nbe%p`zs%B{kG=rAP&kk#S%BbXceBIRbFe0e}IUv7QPx2kFVzZh%+hjxe%i?PK=u>NW$Vd1O_&3C@i990W42)((U+_jzm5Rgm!WS&wBI3oQc?nJl~Kw}y`h9FF9PKPSdK5G0`7$-+9v?KR!asER;TIz0oSYT6Xz6sN7TiI79fp*G1sk69CQUI~3%sd(Po#fIh~&DVgfcXM2!tefi|1ITXKTy$UswmA(Vf2|ZN{5a6L=g4`!on{-Shv5QXovP1p+GpCuvEtck9`k|09vvH*G*Y9@@3A_-D%ZcyqqQc|7gePVonk9|KacbsjN_{6l2Dt(PloDQil{p}8lcxX2c|+^(Th0mUwKcl1*{i}KLdyZtVxl|++pbZ9AQP2W=d53G{VRFif#fTU#4m_?cWmh*vZRaiN-OCU+EYGq!@?Tye0dxi=-7QBm}m4<_h!!HoEn+jpc!0fs>{(f$sMKvQFM#=vR@2un;rugs8hO9upVZZ_%GAg~Q^SkqE4}?(V!KQ9j}sJ^Nrp#0LH1gLQg7Bh0hRnA=M7{fHvH(=~?cd2t$7`oGxjbgrCtJrL~@Bef3If%7HV9_bjf?oe5l@;+TE;LuPdiG?tmT+&)0yON#olJB<^onh^<1Pxf)+A&$C+fnLQ)rC(^L3@I@)&ERtjm+vE!2z@0eU0wfal0lyVPOpBU8kLwIl^@w57@@Wdb6H+EW2ohp+{c6M<<hjG!CV{0w1rB?f7fjjf(4N$`OhvFy?S8V-jwPZUO}k&w!A5A$N{bOe><r)Cw7alTnTdO1CUw(JK@42VyTan`vj=uMu&-mi+KF?Y3?KPx`8g$o|KZsEwT$a83nU!31v-2%xqNM)SQ@Z!8KnjkQY6dXs#eFeIh`o!mNi+T>F21kb%h4hfERA-#qaMC&+17UZA0$&zE<h1LvwMVfjSNz@u2KA<dNg(GrS)RdV3tzo?rECgkOm*{)Ta5cHI_5aT0rv<+g*y_uRGH9dAmrC@W*BB6W&T;P5ND`ez-Em!{UPWklC4O^(1BiqwOa_wUC#1&iq)>@^EpNLG!$-p*|2CC1UWVCDpe)L<hvC|Evy!G|3GcB?*5T;+eKwD^nWzxRrYyU)w!^g<xB$c^PH^g4>Hs&izY_NVJju9bmaM2lLtPxXpe!+PqNa=#1p-*J)v8q*!6-4uDsAn2*?Yw_LMERrJSjFb;4dV}4D|~)xa!#f25wrkOoWGt98mhhgH;?pQm0jh5Bd)PN5ntT=y=BHv^AX;(d0C8SSjk)eaA<fGknS?KYMr}!3;Vwg?7PzhRYu|{X`@!wd*u+weKgei*Dtke!4Dlh;o8koad0Sw9#j{SzTx^8H0@Oq;z7=G3}o^2GE($Dz`@?9)roa2rzCR$#x9HSNj`Dzm#fnjwb<R=t6t4Y!oa#`N@<t-N_S*D+UaGRm-Ts&~VvX=nec@YKR9kU24`g=0pO9xjf+JJA`yH8P-NhiHm=L9@DXBh9`I9h<4^+YgJNo%D*HXPC?H1Tm~^ffa=y1T(E0f%6hYD5_=WMV4Krkij;1Uvh;=<LRN%xelgrvuUQ1c6H`Zd>X5TT>SWB|24Tt1g7S4LqWIR(Jy_SAXWoo))5!Ky@?I9}Ul?t<x)V*^tm9t>EF{`7&}RABTp+?jRi4QuRpDp-8J?`k?<5X6{|{^LSjP+^LE(cFkMO%wbKoRlYEgKBQR|JX_M*ve-<Hz7`h#UCfs=xsEChootQ)mrh!G|kdk7q}+>c%Gb_=?es)XZ}O-=O2tK(3HJh!Ggj(@8DA|}&AR0MeG%&Ww;&p*0~Kq>(lOuBz^TWn@Y8raTVHEErbnPJGrmU?T@<lvTdnIVo@CqPZ?_52+D?4l|<O&6NUC1IyE2kI@{i#yclk?w!f+`FO`$9s4XLM)j;ou-+E=2F9LrrP~@`8K>mmv`6G5|_tagt{BU_BqU`mfk!sbm_Jw1zuK>#NHyZZ&6siQ|zD7jZfO~=t2^;4q-9~(EqG;#r*KDC->|-A;;Adw@7w`q`kVdZEbsq?c6EULw4vc-HZ`Zm?sJ-F!@T^(CiNTr+TXG2QLV`!J~J2gqkKD1xsq1LPi%VJR79}R4I{-pBy*D=iXC?i#?d5i31Z0jiTVnc~U;#rB~YOBhzgZ$GYGn^vRwU3i-va3g3SqR&sm)Lo5>jeRI-=jld)Cy8XuW_s>ax0VF@q(xe-t3+X9MO0R?me4#3JtlnNiFQIpK$9DJ=;rxxgeHR1^ANtXn_<r))<%+^MzK4tXTE<a0gbOZk0P)DUg~y&i<$aAn)||em>-+3FXd<FgO;O}^vwKVH<g&=-^kd>Ut^PK#1df08*m35tCJDY>+WT(zA^Ul{t$;}W^S50-5Z>fPmv1rK;9llgH{~SPGv8oUAbzBV0$LC~HA~=f#yK#|P&2HDkXvddD`vu~Dz2)kD*ERF=|OzQG?9#J?YZCO+YR&s;{-6|!NErc2Z6t0_@ld5_Lfp)OUAzIM(G)5n1vXA0WSkM14jeZgrQU_%~FTcQ9-5nVQ5%)u1iyg?cBngh>mE+^}enfc5S^wGKr`i4~3vdje7)+CqTGjTtStto~vunMhPyv<))5QskhZF`?{BZalD}A$2AoSci;8pXO)+YX6(BaDk6dzz}*aEx(_g}rJHdv*e3uQkig>BQt4CnNp4d5a$h7w;pie+RUcVpp6>+>(HUkd61YFRZXPxAFucNWJYjX-xeFG8Mteay_mRmju73Z)OGEhz6)90IzyPPXmfas%ELatQAYPk`&X;nVVH2^U^F!A<@4jo@y1kzA)SOOD#DA;vhhRQ7qx<NnPerQZl<LtGBii-tnp~re@eu+<=|%1mCO&<7EY25Nsv9hO#<WE*tn}<C6Nkf9%9Sg&8J_d6C%1d)e*HM|R;K-?`ZCO>>Si@xnoLC`yIOW}T@;$-i(>tTqvl>+FW~j4eY?6J^A}cjwaj{Pe<UZ|@4qg);~}~YV~Plb@feDTY@Z_#b2SX*sc5notJ`-$Ne~5j=~NuC>Jfg3E|MR|l$a5yD}`R8aI9>RB%OrKPG?W|5tXEFE~E`oKa^Trx~<B~Th#(Z`vZP1iKOAr-m)90ekx0TA70)yf&@qJ!>GKn#K;-k8P#pOCpnzim$$cnoD||qx0ieDjQ#<~N{S(;5_1Jb;za~iAS=V43Xmj)`nx}dAE#ZF`)&OyouXata<i?bj&+a5?e<9rAM|&xDtvqpiKJt!n~^nE7^DtzfJ_Bd58{9zkn;CO`I&Wem7u4JAD`lA{)p4$2)ci+(8Rnd5J>zuAkLFWB+_-#wm*@PK_WHn#+9QdnLee@i^)9T=ySW4C@e`(Eb%eo<7;JYL{8Fq`a}#lUgSu2#%&ToqI|bFvs_qdDJlb+wsln2f#%c7Km!d@Yye!iV3N9K-*mf2Wb$Z89kr71uPB!3D+-QGe}e57M-WK_c#%FaeD_Iy2qXbM1wC|)VOWN)R4QlnTI{tfo~uCuSX*cUmd93~EOgl7fDe`&e0!D8IxC&p<*IcYIkn(h@wiAx70Ye%wVJ{5tk6NorvMB15JNF&G|bjQ1gvE=+Y1^R7&C9MQV@9)1I(6zLk}%Hg*y#K1|}5=kTkLhK>|}I88h^tM5Bri#1WCU3M)i<qtGLntk5Wir6@9mNYaG*tPezC5FA611D-ZGG9fVT&K^IHC89o%_<cU3=?i(*{yNsouKi|HqC=C~I*YYTXE@7Q>vYDQ*4w7DhB<4wjKdgPooQU|ww!fYrn#)^HZEIjIon};HLPuRvzfj*XE$pZr*T))R$uMfF1wf8?#+19?A6<~H{&dKGtQaQId4{LT-IUdxQn~3+jNJs4c|{O@0}whaHloA+1zP*v-d5=8h4q^_-0!78xtLx5m>|I_sICbWSzCW8T$<o5w|F+&kpD!@Z-2+1H6DODlu017udb%%99GHcILAMD?|k@<cs~u-j!CN#=5ONqF0D-L_J0*(&V{Q4_K@iAp{mGaFD?T?lVLSA2<sq-Q&RW1^AY7HA)p-RV2c`^8Lw0$@eG6?-Y(k+}kv+>onO1rrd<fHmz-3z1pqWJB)$XdvD?tXAmQmq#4^;&Th8znGwN6N<0L0QsLi75{4X->}t-xN0UE!occ9A7&^MFu!;z&gQm)nnk?k66G8v>=pKv1DW=+Xae>jTmOn%Dy6WG@uuQwOt7HXwl&4*glZ4~=BrQSGNlH$io#_|((MpD5DTbiUM;e*Pi*nye<+v^-^z<kCyO+{`NxV47@&L~C>sNNEBn|Tz{)tHa|Ep=W>lSA?>$XbBxurUDeQB;!n90ywL5(GcVP1Mb5E+&`tWu?qKWPj-r!>3xCS8@y0Ko;*1_~0;p~Fs$lI3}GG=(Xx9pgOn&h@s*lX^Hl%W8DgC(aFNJxR%u^r@*Fm7}Y8_4~_3`8s?2)USf7yM7*_$VHzDx1XtF@*JEh<zXAU6e}#TQb~lfN6N8h%s1>~(~(M1ZL!C**42d-o}!%2IIio1=Eg*a#|VwA|HDMeV(d0w%|B3NnE2RS{|yl%HXNj*L`6|6gq31sUY?KRN40Bl_i|YsrqRW^e?CcAc0i8J0smI`q4)_u_<~3!dR^a(lygG1C_<~7Ed?NahibLbv2?7xf6;MI$NXA1IboonffhG}DhCAxLMm`bPDPSG!w*S@AM)P|2Qcy9sa}Wx=^B^2**)Eg+Z!^1Pz>X6#bT|3F;>ZUPS+LJ7dw?$=cn=mBr7cyj7bjVILYBM2F>I4@YI~3+A-YO4QefxF_D6?&U-?f#kd$8qJDk8PL;XUo-3%!@9C;MvkWmjR_5{0t|MtBrD9JWk%ba^%l&*Gzo??Hi@K*L-O5Gz6)g&cU$PWIPLo9X6B3D3(JF;~f9WU`#^k2jGu52a9CeZGMP=EuxJd#-kFeuaU{_{%x>q^><dg2+dnO!`qdn5A+(jz+WaVJGN^4uE-N8S3>*R#2rI%vlr?^M8#HSbmKcr%lzLt2<r$Qg{P#&Ue4Bt@5qM^_ACmyY<mr`g7QM#h29#80k{<7TX08c2$g{qL2Q;2zq@|B}N7#;Ztvrv-1ko+mEY(^0g`Bo{;VM>BxwW}{n#u{f6wL$1bg+ifH%UItsm()27C1KB`%W4_xoM(r#&kaUcQGyBCau|2O<qR+`%P{6FOz6Pc4Vx<}K!G&=<>`G+7?y14B}GuAnFd%G2C~6vm9nuxL9oU)TObdjO>uLGlwjEDI@Oz9+diO|Wf?75?7c9qPh#T&@?}MVH8!Ks;IvF<u*KZHSMwuK6n&&EZh(}0!$C@vARTnit1w74SK~JCLDE8rL=mG^(1&(4Y{rrwO0(<QKc7*==bO_bKj4W!0V|j1S|LI4%XckH_64ZKyOit;l3G?y-sM!w(xTed>j}wv;<|W|^!(&`33&qal(F(96i(%Tn_$O&F&e@-8<q!^PBKfpp0KPDB72u$my<YQSIXp1l(;?lN5K)`1%eo)6v|P!07&(n!}r1-^eYICsOreqkdM?*$RbOy^Zk?8obPkK&-wHJPjqZ-Iyz@$x{S7-@|1>#&Uh+oU}S6=8cxg5p2B2U^C**zkB*EH1rQLDNr9oK&?C}QXr4j;kx)pc$}})&n}LDB$R?n{1dM^!WDE@)CML5tn1FQ#$7Qr`!2yS{7@KB;3?Pi*)@5WI@Zkj-x-G*<fP{_&K4f5EXkfC<1Q@8`Z5NrgiUX#1cI8+^n3Pl*nMjcZ7MGLO7OfULh~R>iS0qsS3a;3_^j1!EwN5jwZk3}$J9KKelGUv;C-t(+Dmlg6Ex9hX<hl^q?ge8PAz3c>m#%nC&qxH4D7`2kzN{oIaW3{LJq9Z*2uVt<wp=p-4Oo<}53G{iuo5-l@1+7-8+acQjbM6|de^Qz(!P`4{>!6ah{6|R*IBEWU&?92wK~<<I=0nb8mA&Sq?UNT^_E-)R3#+$ZAk(`QsUrvIFyp-1ATIc7bSN`G<i%&9*;ULkqA^yNj;S3g(4N31W|?^(BoFqC}hdWAHQ1iQYHTHl*yAk*4*^JrcBCRZtFn~;)sM)6{70#ozD|`iIJ$~Ee^l+l+Ro7uUsnm7g|16{aRbGzqq(1|HWl#xN5HPb6^I*_~;nnfsqU7@Sq1Q%N+RDWz1s1=}zm6U7%go7n^Ks-A4uq4-ChHBQQ)r0Sldj1vJc{VXFqaEr7vjBhVrOA7Zeq)o=zaP8b2-989o*0Ui8?9BKe<I5Iv)d~7m2vg;4=@W5z%BLb7LQu=zwiCX;zwW!v8ltY3ip$a#Jp9+y;=cLt<oG6MT9Q5K)k?$K#np%QXdrC;zp`dWr6^ufiP85oTD&3#>#^r+I0!0<StQRB{BcbHK9fc?xL}j$=#t-n2m-~d{Pvj-y_5-x6Uj8H`q*FmrtJ1}HYU%z#oDlr4s>(q>{G-IUfA(0VF41#%q0;a`104J?IpD#vG_X{#tVo4~MZDZ{fTd+JZiaTj2rM?p7>Qcy8yKz&(E-&Oc=|?*vlMj7U6s+2)jLfd#i5)yA&UFSw}&oNhT0R1>PnW07#Jhd;LPXzKI=ned~UNIWoz}v>av0w8RreZE=xL{t6++~A*=wbwpOf=S*&?T+8LX1iz}IeLkgmDw6CC2lpq{e_)+C}@h+az{iBPX?~;}x5heun(a1a3T6{4lA-Q88HAaH54)!E5Tv{XPSUMGaN0MaJa0bh+qnz}}9%Mvg%V>-hQmt&<8Ir>=d|hi?8N-i;qC68ERJ(2kXEtQ{aTja6#GKCM3JIL+>l9a<eJACv(+fk1u#Mkvi=y-joWrOT7AwMJ1OOBi0D~|9BtS?el1PMd@lX|hRAft%$xr2@*eFR;G^Y?^MwtPD0T37n0t5i2qfKaqC}N?4Tu{Z`7&?$X?F_J2TP~}tUvlT=Vc<@#G>Z%EmOz@=pw@U^%{8lhDozc=hlQ0I|I^2J^6za1wRrJ{(ob1bzG&(wF#5>!%w8hacxPH;cjRUtg*@Ev(1bQ9irX?WY(ktaN4}7TXvC1%-dh$o*SnK!zD9DJ!Jf0=X$y>EM9A7a&?l$oIw2~=3Wx*Q2_r}{Ot1BAh_&j#e)KTVU5bz58Hm^-aLGF?YX^p%Jj4?gllAcG#@fEhLHIl76yZn$!UdWbcS}MJR2Cp<lO!w;Y$Lpl@_q9zCdLLepvzb24S)@oa&@IIGhvJZQLFh|93?^^lr)q@VS@RN0@<h2=AW%}K8Px{?j1R5uB~$!(<TdM=BY_}g;mfMm9R!gviw_f(CgCW#D`)$UGa}1!TXm>fOag`N(wF9DilowGfEs5xo(GZ0dXj+ARiM*;kfyPbw}o>L6x2HlD)Ob=|seQNtNrF0x?!IO<TzB0M-})u@dw;YbJ==FBVs^JPycf%J5XEGv?(HQ`r0J*~Ui2m-b}!jT8?DZna{m`y*wsInAWXlC8sE&f!^|<~er@V>?^3ZQrZ}Ill%_FK19CK0OtJpOdl;VYwbgt_h-akoK{Ha8}AvlNma6jg17BI?7DycojWL-eTFl0H*J_`C}&^pzxN6{Y`U#st#IhGm4kNukVyR(gheOIvFLm7`SK)J*flV*$Bkz7)W>WQYsrWJEq$c?qVOZ4MU;G9Zg90vb?bB3~JqHcVuUy!~LCD!#WbNxQpbbv08|~!uzQtbK%P8ivX!U@vfc@x_pN~h2#tK<dImyWQ=yoY=qAvIjxcom@Hv>@pkCsKhy-P!ytzA125G|ccLN~(LO<0aOa5JTZfkbR76v57Rcc0n(J?IJFBqdB#iHClBgWJkeSg0h3i5{KxRbe6-*hix#dspo<1XRXcv8GZIqfokZ4Q>YBH1wpNP9m@^Yj<B#9NV7{VFiRlFE-HUfA2QNZ{hp;Sw{xIn^O!t@jHV{N+Bc>&xyC1_<T&x;DBrg#)rC4rhcTaCWZ^=bv8mtU~F8EFQ@b6t1C>x}ZaEr!$8+PZOsh9ryUtOaS2JkLDeoZ_#DZxUMh{~TuD#s7zuUq55zNAu>)yWu`y`C_zgIdH52mIBNFfN<t%Y(w0(Uf}_ga<m$3tLHl^_({0I&KVAo3EdU|F@RX?MilIVvrL|6OIUOP`GXzphf;<|a}?6&6G%lE3$ujV5Y{qSnxoarMx@>gS}!-d;IS)cljkJrL-vVJ$EYN#;LO@IOs;&DPVy;uW|{L3G1EYjYEbxdt4c}_$B}fR&6|VlKQ9QWdPBTwqRGMlWN6U$-t}!>v}iW%d|XSXg+U%2TDw>m3h4R81vCw3&hM^8kAi-faBIG%B49>omOixDVK2kyI7P^W*=1kpiw%H$!zE4WsxFBe19aUaz<8;`+7&Iv_K$RlwMWFw6F-eatTJJ6W~C@i9S@uV>1Nb!e2_p9SO((^$uJJGT@E8sAsXw<U^d~Z9(Guyk<}p#eaCh@=9fCj)I-1yo>U+cvw*TyV1ft+qpF0$x(<{&;WMRY1OmdBK*&6p)=_a*o~y)Yn#Fj@8l6z&>H}qyQ3g`}M#8<R>NPi+tj+l|CouuY`@ID3^^U}&A9Q4>@gcw%dNW=6F#L-dRXJf+p%R2Eb|{MK=B7q-i5k-1qny+~PeW?haIa2LMR7lU`z)HcirT=9Ff==u5Q+eSq4Fk;GtFZ6#0=K$AQ}iFeu$b~(A1``<RaPCYN2&`i}p#9)_}2){#|o%p=bakdD>}46zzAyr;_^l_Ft<NUV-}KlpFZ68f=oyM^{F#y~8+J$*F16**{1NMBQfp3Z8v@i0+I7KA1+TeQK;AMA$K+ieC=!5}?t!+yQAPQjw165uu9xL!W>KcdN8GN~+Nejacx8{h4D+YKVx!r41=yx&W@V{R55*oHj-h+=W!7P8WoT8v1mU`A|~ZZ12E%5ir_IFT>TY6)cCWbG@L(1Xz<Pdu9%g6|ztb*`88K;g{yFEb=pkY0V3&kBeVaq2>DY?BKzNegE_1f)<+@0YccEXb{*9DBPJam_fK<?~}6Cp?o+{$exb@JtQRSfiJKTP6a_|*i?gB)pX!}gf?wQq?;tx`WTKWSJu!eaj}|lG7+F`&K;u{C*d$;gUXAb8V=ePcLM~Y1sg-``!ZqTZG#x}Uy-E4V6$?!L0uc=m$Yz2ynG4F+b;`5MGps!dTfLMb?8pMmEc;W&;_mxap*H?5+OA(c1E39O7Ej=5=0sV=>|qDUkW}$JXG>f)exP}x5K8~%*MF0fq}A=phL-rP4rh7{ILB1jfbSD`<(3lu)YAbf>`m##e8TjmdRc|dVurP*eyn02~+*+!!|xp$x4^kQUXwHqqM@V^P3wSOUV+Ei_7cOeW}#6wSMAi*&h8X&6?Lpzq}L%7;46>v}1j8cTcHz8Xw9G@y;nzcD{HBx|4dQ$KPWrl0wL7<|HZF!%{3<F@~-e+q8#lt=$PX(O4xw$9pNOO%R`!ac4EUlP+F4(llw{6AgX*rjxjdD6#r#B`mQ5KZUFp=X=LTHeVi5F-9pB%9GorDWM-w(-NU-Gx#|fdR_N7jCg@H4%f=%8kdwOD1<cFEV-Cb8>4CLas`nTfLMv2u^WabQj1r#kAF2_<S`p91~@Upt74!gfNV*KF90msX#+ci-(B$~2c!{#1T=-I1jOKx2OqV(b7`e&wkXbWf=0yhjYv{ZtvvTfQG_mldjOy&i;bu5fyK&<55gW6O-yFoE3?V4F-v=ESoGWU`qcy7CtTQw00dBRNfIR&;u9`yjc7t0ESiYk%0Vl@MKx-tP0wUAHe04Mz8AElB_WUox94^x{MvO1m{Oea0usE1=4Psdj+DjNtP9E*KGKBI(d`awiHegQ)ZL|MR>H6aDP%ZAcVlmP69L_?DfY{z7uJXxQok*JIBN?~w|HlL2YnIp&9;s4<91vpyL1vaBUg4!M2*~Wp*@}cExzn#lRw2K0^>4@@LsTL+NP&;MaiGTGLS8Tgy9e3kTM8Vs+I*hPtWfq95>qg`K*G<88}9ka({l34=D3Hr*q}#l*5-PKQIbJTtvat%8B5bNl$`}a=)6?@FZ_Q4?t|TLlD_qJYw%^s_ECUbY#huSSKha{~}FPE{Uxt5&~cjmP9K3-vYj#SJRsAvQTwPp(yD<Xsn6C>+L@>Iydi@noU#>BC&*=pxD@<PCIP-`4Jux-E=nW*oG>QCNeVE=iM?-t70=QEhpxQKfu{{d_7MqSW2QP)v#heR_2LXBdj8kgW~#b#li}C=(#Z+M&o&+%)_r!Pn;;VZ#q(cJj5&=4b*2x&zXOi$du)8@lSXeq~fdTI+oTRfIk-lTf8Gg+mB?}I*Bn^4;t;QdcWqd-*~l$=?npGq`HPM0CYR8Z@1sgl*$zlsaQ6S@fpe0*3>z$V=nykNvdkA#a0C_-r51eOwlij3@;fQ#S}cr&|!@f`==M%cc}y30K{ubOqpkc6Q~9HL+YuRK%wnvZg@0Ya*2o0kPPf0X!24&=&~Y@gJ4dek7yi<wDWdK_WS4>#P&p$<wKu*`U**OW<QM&+%tt}Z2*<lLcuE|T^G2+IWQiu_5$~H*xj;1NlBNUd0fSyl?cz+;V3=bBq^`6EJ+r_HA4#mO16c}GXIXj$Z|5MgbIY5jNk<dSzejV<+^f(&u(6rVC9ANE2Q$0QoA{By#3#}`xl3(9_J?{$>i$tHF7bWEb_Bfw*Jp@N5pc>oEQsp{IaEZse{g?eLYe68s&E2`??iVw1={Xt6|Q1-pnNAp>Ta5UvG|gD&A8{xm97kvV;JvA<7F=LdjOV<c^<e2{+x3phieX&=k4K5vx0<N^%mExpJA4DnUZS@D#PU8`i6waBVzY9x~z}Op;!k$_{bO#}J87#BOX?244(+5GKT$r3i?ehihU8MNq=)6>uRg?_@q!7VTE}5K3g(&xs43x2FTo-h~dK(;XB6%sCPBY>fLM&Ebxw`ct^xJVT5T(3Uf4YF4sC1_HXNOcA-jnpAObo05f`p1b|`S9z`ABZLk9tB^FDwq_trhs1P)I}Vw5la!8un6BtyO%)Bim|^Dtm&81lb~2^j4|tjAADdS4fLTveD^k!6QYj}XE``RSjENDY4=b3RS29V_zAQYDVa+Z%3A@Rfk@|!)$Y0F9+H8TPD}-kk_M$@Em8d~OU^L0rRIbIweT|wdW_}0$il%pbnj7ROLO@3{1FqP9=+$iln#MdiVEvYn2vVZK)nB^F89t%^oLsi<2r<~)&na!)<XVt(0ADMg3X5MKpt2ESe!g`e-SR*T30wl{C5JX0ZYyTKXdHBjrheI75YK#UMeQM#sccuDwEv-rr+Abf9YHP?FTohjB5*WF3Xlw?uK28ikf0nKNeX@-rhF~s!osGE_LYnQ9HdjLxaEm;5=r*>IA4!H%6ydLmlprz-FWCOLbx_`9Yr+~(tlmUPs2m!O7m%{hv8bc@ZPLO3<&1P=bz8$BiG1g133Pa808=!g;3{2AMEZNCs%MTKzABynti#ES{kra)BkzrWa6N8zssSzGx8K+4BYuLTb!a*GFtZtRocUKoW@t;wC5&82}prbV?E;Gdb<!T8sEep=o!U7tiH<XmHuW#T0J31mavDYwXb>9(S-Hhc7b6k_ftKt_ArGk^%3T-EBdk6B<e~I<!XIb0(J)<uIfpuoKH?m2dh;VH7oifrBl<8iYKX-tsNvSl<BAUw?tO@E|>`Zmgw%oIGh%-&EWVTeNkheNB_O!nWw8GQ@{)yD@9F8ybztVC>isW?Xy790yI1Y0GWpKH8CK(Zh9!aKc6nCG+WK$_XRWB<XNA3GK|jq?^nblU2+)votYF&>m6<Aw9l5a)4EZ)-pB9*wm!hURDevE1rB6IL*RQ{QSb4Mjr|3O=qDm?e2PFnDDvKVV19Qww>qI(ZSM5Y29=UWcv`{$AOFRo(^(^YnISI#S5n?=5D!x*M@vRH)MBIZF>hn%Dw9P4MFo`jjm#zkM}|mypzbfj_+p&26x~a0sG9$B%>_N6vQY!oPMj#Vg9v;J8o_PAe|)})*8*bF$wbm><Yo1iIILlGrnE$t0zH)Y>V?08Abj>qeh{9h$9R?8dOe%MwT`^&BNKNt!1dk4pL-f{?>WW|49-DM(~II{4Sh+xr@RGm`U0WAGC=7|<ay2V7lBqoAOMB}z<s&@^%OSL6ErshvtTQPR`<c-$MRn!Dwupweu*Y1xf;64KSovTWH6&&?VBK)1W=Ine00k(G$^z{VcbrS>ix%l=8br=<)Y}Dlnb3$lVtrH!w*O2GCC>}4H;OGO|$+O$L_Gl;IkmZAF31LZ6O{S;L-6Zx}-{(NWS5sSQ{}L{Es^wj7OOsRdoU@8Jv8p_gAMFo_X0>(X+^|#jGyhV`bwZ=d!Vy-fnnT5aI9rj~EO#-CjE5KkrTL9XI1f&yaiHH_^Sl^u`sXg^vO*GDuBWw@pKq-GPf-&{(HcovAGiMRmH&k)pBBqi46?o?eSjZ7qw-AYLO=8UGqnA|*^vUj|zX6%TqpD)&zxkmM<WQ}lQ(Bf59hI{Xq2VUORV9MMCz4_4s&sKJAm59-0IEFt)?Q}1n-{vPEYpM^!}S49X0#5SwCBD!K=f!M1=Cx=G+8#K57#B=}`!OCUK0Xv66nJdh1IjLycc`q)@l&)I+9a-6eg_u>s6f|Fjys11dViZwnPo<{wF(tt%h44RN<vCzog-ly+2`dv*#p$e-0>eW-p#bli>+4W8Z9Ra2+EE?X2h_9x2p#uQgSl~gWF_!?bUkjF-n>GVf`Q`O@yCH0j$WDX2PRrgq`xbrFiVjZLi^Mc@tSiSnLW<^$E(43d38y*Q>KY^*@Gl&XV2fZ^z?bzu6@78PgZq}X3bne04(T|d1yIpk0>-;sW`#$c95_ARzl73%6`oP?d+IUPI(;6H+YF#{Owg?xEN6S)Uf&W&G?DlJ;Wdlhm#^q8d?dwm`=P*@~z`0p^E3)QH1D`l7p_PugD}yC;AbH5;n!(nOX*k!qx+EBgsa#gpr^wl6PE{`!vH*#*sD_=E`iRMlYC#&OxvXBGA)OW43EiK%DUvusE&WYAn~mV_U8jAbiYS86<BoEb_7P>bvMbH-+#lp)(h|m<4<4h24iKD?_t-vT5L&%}uyPKdH&o?g&T61@Ud0!17srkrCYS3@KD7O$qC)yxg1Pzs6=RGnH^V?L8m8m_@z;9)YaEydbI4ouYmNv%nc<*S6x^8gkeH|6vmYG`W)LR7b<DqC|GUy&Nv&>nZp6r%Qy8{9UytC0Ht~O?hJ1ip4LL99XGkkt!vgYy0+|i7!eqZ4eQ1HQ0>c7kACB@XW%~Ic)f-)w_#snKW^!NZi((5KRt~>tqlebz>ak+f2VsH}}-+Zk!$U<(dA3r8*RyjR@E4!c63ivW{y^V<9>f>w*f!z>p5dam@K@2U$i{Jvx_Wn(_hl5uaG}<8&dFM!Wdi`}=Rlu)VG43|eJOcjX}^TB5k@Ivon)9hSogW*JyE2?#5s7!(7458EUYp_x<|xX8f{v4EiJfC_hoEA5xH)at=p1Bs@hY=PJ6J@X6K&M!>NqPSg<v>k|9bxOuUp|rT$Y<Q-<)cN~MlPb=3a0F=*XfmtxPz&x0U|!xfA6auqOB};wx9Aq3e8A(Kw&n}JGDdrmEVo(Xqd=2_<1&1ykl}R3^G<cihg*RO_cE!xBy@efY8*f}0W*rw%XN__``dfiK+|DJzd#uOP^kr8Y-rR^I_SC1lCm;C^p*R1#N<K^V+UULCU`X})Adisu+fj5+Qknz*GMp-7!{x@%z9_pM6q&VY|j4cA1{+8o_~%_^mgU0a~AggFli-N*7tr8BA^ctn}IL(0RuHGbRliHz1;IHSkFpW@bQaooXrvJs3I7c(>@weYSVS|<!zz5bVgS<QWvDSC6Pkb09T&C+ZdMxh%+N38_+--S^tzbBlS~f4a>qaH;M0A?-3x*z#8i?*Y;{#wg`ZlTw<0&sbygv_dAKJ0HJEIIq83msv{XS60c)nGLE%3f%mZD+f7nU4LyJ1A%&_%Wcpfm#V#a;Fvq6H7Xwf;YNh!)&x8<z?P-%U+9>j&{nB<J*EUxwGeWMiAXWuwO%XI$D%6X~F!<YyIyCbv9Rkhoj{F%PfEN#8s)W#)7>o53_Qj)=VM#l`z`eko>`7?yGzRmGk#Xu%BiR;!HOPh@YX(odBG#O3h)E&E)0=nOtS}Qk;*HkaFG%Wxwg72pYaOk5>CFP0sknN35V;Q{FzkDOOIR)G5Xy;{r-A=q9G)~4C(N1<Cc+F2&XE4gNbIlP#n<J>%N3I))?#9=<ge4=){s+1wQ_Y<XVH8qsYI1KnQvpujkOE1z%*S~rK3sO{ZqS*)2k@ac#85Wg0`tH?x-Go0a<F*!xueYcK*L=|30X)<5C>qql_M);-&4>JO*}4k{Vm`>a}}2`rbi1#DRbx40VF^$AzyADb{#-0tQ!|iRh;opdBp8$ZdL1N_@XfQyj$j&m!+g1fNk?gsqg5-Z>s^js3EHZMGM3%0y<#J((YS6&3K1Ta(&rL^xi(y4S@Z@Ei1zaXssDs?$9o9pLr0>Z)a|Qn13t+Xa*uM$?PNszl^G7mXSWa?1p^3o!!p+7eCV;i?JcFLL37V7i{YIJ#Fag}#T<H!&emk}&;fYL9$hsWjQwQSdwqy!IVZeIA`YqD6(+E+3k5D@~Jo0ZH=tND#7E^0Ih(a1})!_}u7@Zo@kKCM>L#$1L~^*SKL=!1h_d<iYG}t=GXQB9(3iX!*7CS9Fx_+0t1#ScjRMd4(`78-PbgJ>`g9RRVlO*o2c=3y#I={LYcJTsF0kPC$%NIPWb=Q?QswhNDs(3K%(RC~in7F<gJ5lxPnu-~u1^{S(s(|D)BrsmPiwLx(TszB$%48<y`jyepz00Ea~Q!WPj5eFX{9YMl6kRt~2Th+~DoEFf-?A+zFNau%_^P8+}07Ay<a($}Zux1LHv;R5-1r4g6PIsXSgv^%PW2lTn+`SX)(NClU8{M<$}fhtP45Ibg>4~|Xwxn)X*2VfbRgz;Y}FQG2@zXGelvsFpYap<9$2_8!zA+Tm1eI}(>qVo~xEd*Q}>Il=A;Q089f#RaexGNQrKC?8%;CzQ~ZqIXg;T3%Pv97FPaQkQ2>zSay*%Q}0Lv=AK>C$GW<%l7*BG!mX0LfgL9m{4FNU;N6K@|@`U#X;#O2!pFM6;OXYQt;x1|AX!D&bX--@hNw=4!PfFW<J3|LMy&xkN5uL+>o|nF!F{qnT|_A-~$c{49tG_77)y91<!G1zuxS({=Jb=@^1|vjL3*_H{I^TsaE;J$WZhtP)$<Pz#OXb<aoehpu?^v*;zPl^lWp@M)&%3eNFJ&)>`QaKJj#rcHG1-Y(fT8Y8aI^5BeM<LG$w;j3VnRID)cfZ_i)TZe0OfU!8(t9ECzli3xQcX#b;0z`tYA1~7pV%OvP1B@_rL>rcU9gyHUfiEAFXo&-DU5;a!YvZEYH24R6$!~=4zAsVP>kd!~11~Zi7+n5Z-9VU3xJexi$V3NX^Y~3*i|H5yW4#M}7@3nf56I3J(Rav@0`QNgeC8ZRGLIAji5D^;iilsCzV=)t-Qyo<PEL9bo2VmaNKI2!oXS*?M+~X3J*#))E8C`E%&b;yi>Nf|js_u9cDnqRtWO7j!#JNXz{p2Gy6gmOP*CWMlgElObMogWBQ^F2qST2r&vnrpM~}T%9yn7V@hd4glQlu<BlmxObyFN9WcPlS!0@GpFB3;v6ZU*(^57wM?0du?YW}#C_YM?e;w|Fo$9K4+R{ofdlP$iOA1e?iGgLByhAf_hQD#U}MwQFaQ)WM4<i6r&wf)?BxW6=sn_33@X)UoNNX?48Zj7r}*3Lf&A6%Psi#sQH1+;lj36mX-B~Fi0iqLJ%)khUsD8Ly2<v99)JBZWMHj@LfNit}(+BR1mRGF$t9e`axNyqc@&c`YDlw(Si9NP)fk%$mxu3e0YF7*L1vd|$(_jcL&<p^V^`fLz$Pa8#V(m!4=(+(Lyr0T(W45oB$`AqCDmmz2rI$8GFHZr2$7@`3QUfajQ<wT0kq}JZOWKy(O33-PFanHW@-*8e0BYm?|K=oBpK6C|01Sm*UF%tf8jQYe6b~8MkY#?gQ*baSHX<gI<cbVeA*Mrz;MVVo@HD-hoA+&8$;sRx|aZLQTlQ7^5iaH?j(LwzL^QCCnXV2lQ2Bsf~e_snUd?^UEbzBhSZJC)iG$61nP6DNgt}7YaZhl}BzU&)C=*yPKYTJ}0G~^*E<A48x2e#zBhR-&nyz?i3j&K`nsb(l4*`mIYA4R<yGs+B!3I$wBucrsF57$bhPa-mgae^=?+FI5Jl2pM=R_sO|MzRYch31pdiKb9#%}IIQ_M^m?vtv1<P2qM13%;3S!xW$E<v$2gApyfqX;0-rOH!h;?7O4Xhe~ANzy8UfJhT?dqLhTtcMx;vvB?#CW+I7w$_T*AE)I^+;PiTj0-C;|0W2>A^DT$MTab$Sk~|hw@%t^AX8&*1?5{beyofOB1sio^(7CEFlzetZ|C7Zo<J5HtnK5i~{leHT;NI~ZSWlV~jj1T1sF<&yLn)E`UFC+<d<KNIBR1rA3}f=3oxSp>CV?4yeidigP=Wn>W1LY`A1(5xaf^)@>Q?|>4}wKDN#V`xZ%)<0Ms;4K8l4KC(UAzCgJs^?%AiH5st&FeLv|FefQ<$t!sFnQRnU6DZx7v{49N9!g3<qL>}$vvDEbjxt9ZUjn<dFgGz}(FcW?_4Ypycmfw3n<<X^DJF6_^f^RRrf!BlEt#UJi7(<vl&1S5V-c_%VUVHb#n7u3<1b!qCL!pF#tG1m1v)H_%Lw>kL?6JGcu6kRr?4!B&V#Wu))O#A}w<T`D+ok-?w3=mh91T$gj1vOQ@DiJy(fnksFhv)--W$&0Z9sS4+M-to>_wsV#1Mg!g>i^3rL@gq&6Up2~5l*8xUm!<3;y)IVtZhD<|Gyo%nUlyzFA-&^{Kz0Sj5$iAq35-lHw=LbI0>Mw^9T3&2$4N>8?LBAQS@t@2`scVvAEBDywu)B9*_>*&u^g2FGRRwIAQHQ^k;gBtGG{FFFV>6co3eL=zMefIT}oEigDqPw2Dxc_~4`BUn6+&eue?aKB%^#nWg>~bz|t^2tx~xu@VHZdj?l$XKkSO)hJIyP`POV#F)((W4WGbU8o;!w31$NxoVx0ZUBTD+~JNy*LF2s!qQ&SmvE56<cXDBiK=5)0IYS&k-XJL06<D;13>q3;Q2(g>~0GD0T37u6Zn%^+vueOj42ZKtIRKO3(jB>BzP8>T1#y~xnAwamkO1(U0`Z_qk2I_2r9TPns}NzqJ~SOH*q6nR=djse>yWP{n^LmQ^WVq0SoV7woPS{-wKD(&<d;cCt#q3C%(LaI2mF+ID0T;R97amz;Pb$Ao7BKP?lCqX2O8KJhci+<6Mz6ksy%R1~WVFg+5Fsf(;exf})-oTe3^_y!;1n4_Ww$yQE}W_7oh-KT1kB7EAm6!F$BF(IKU^Z$tJ$wfjE)N4j6|w6l$p<U!S({Bm)rV;u&Bm=x5^;VPL{OVko!{PI;pt_>V-?k2^e73JE+3GFq2aLp9Vkm!%{TfN+D0c^ttPNPLOUU)}GF|`ZdaoZBt1>Hb^?IHdNkj?o&{Ade2Y;*Q}`6)vAq)i|V2`ud_0wI+k`?xIHIU9M{gpVUUSV?0UMq4-*1@N=XGx;9@4<dHtN5VG2PsqKcYT$&#00k5dKgZ{#KbH3zZM$<EY7f-daO2r9D8X0<U1ewERa0DHu__m37|BzuAlw>}AQ6nb-VC7zVV|Nz;>qrjan)3AV#}Iace|Iszbr<9V&9aNK0aX9^O?AYaP}c^(%S=wYMm3FyyK!16A3v*gR5l14U?C(^e2t4p|nP!uzk$(AFyMq4y#K#_w1o%Fck9rGbtu>!>D$uXo#PPe_BA9YE%-Dq=2ni8GwMou6O+SVCGK%Y_eF0UbS3t9@f}~tCJ85iERNAMi<%w)!8IbQrgM^<q@VpUK(&<427deg$kigLOkpvkId_Z3<#<b94Pg1t~}%X{PEs9WM$COGgmyeGnxtdgT2}h5Ck0Fxya39k`_ku=4Xc4fGUXX#(CYLR}#<nKhUx`i>1|QR>vR+5!k<aX|A48tdRDYUvM1Hvofz#00bdpe2PFf9j%#OXs@$BrdPvmxCdS-%esf=|EOMVIg?3VDDn>M7yh`r`h>^rG2;g8Z4F<210h&5O>vXXX2+bJ0vJcP=m_esJRtdpf!K)%nD@{0PV<PhAyr(?Hx8h-p`L4~t+qmCeQ=Exm(;U1ogyK@ldal<44(3NfCqLiedAwWCL6IgX${3l2{QjpKNki;<q!d<1~vj<ky1~O740rq!njRTH_jDaf{Zv8x>#yBO`8x<lz~{=d9$0hBu}pN_!>O}dVQkXcPw#U(-NF~4RLHNL|Z6lT=n(hel7_{T>r)ipqq|M)^3y<aIF!9!~1C1X9li??~0ZuwRzc>^G-3w8Nd}5n1hfxRXz0NEw>j0eQ#fC3xk5CNCFPP48!8wXc|V=jwhuFIbKQaNPl@!Jajf(%r;L>65>A&k8Yoa5<)Bkro$lQ_u`Znk6!q;4#)uejh$0e!BbLC4^yA((hf7FAkH~=Rd4SB$Da<B*3-{QvCDz}yOIis?<Z9fjmHv0O4v&hv!j^3gP4_0+*ECI3=t_3oG+BtHh7h{jZu&PWuJORS)R@FDT_gvotun!ROL_s?|mXm{8XSI_WfH`MVj^j<^f2IChO*>Ub&I98+VRV+ER!O>z7q%+!kzbRO?%h@(>C=ckA8|1K4=I{>Sp7U-wY(!;#5hEcl+w5+$Fj`h%^`+5RqI&B5b0j>7SR3aPJ`(|ql@`x>~5iq6)7-MQGfY}oE;Ut~qC1Iy`JB(2-?aLD;vLJY-Y5$7CkRV5;fwjmCM>i-<y9Oy^xfQ%LS+?mCZ*^bD0f+l62bEeTQFTqq)UwNpUCVie8{{Py{_l(%taj&N{+}=V@q<n_b6M#3*w!Vvvm5K4P`LAsR4n!r}cuU5H9@VuyQeqa2Ae^j={W#Zd<WzyPFnd~2noof_XmN5i2Xt=5tMc>I2&piTc<fR=w2!j-y89!6$$?1m_-&Wm%Ii+OJ)-=eRHOqmY-;L_q>$mBpa|#ou?<74{L0v-ZE`lKs^H(3!Y;~m_f$B4F&mEOJ8GEDwI8d*K52L;Y@-HF5FjT~q90l$3UUsCXnF2gqpVo`n7iiB0=NbGtHM3=Q$xv$AX6a>$AY$XO9U+0>-cSM)>lvj@w>>F<*TX|B46-fd^L5<^3oKQzLQud(cDx<@5JnkUqm1p8=T~Mt*UmH?6s!;9peo#J0uM+ImK5{>%6G)GWF&Z2++WumDIX);akJo3s96`ZGVP0!~`$E@EAzBnSf|Yfi1g-8VOofLL+y1SJWoD^)NpbzpIoE7jq{>AYd&CH}2JB?d?-{4(J(yBC_7AbRa_+g;mfayyctoziP6-NUPZ(HNo-!9+Qb6_@`4EPCWmxDa$B&R3u`tnn1Dl#-BQ!Ks;P|5fYNn%Z^0HY|;z>Gak*b2LwZlO=x~D3Y6O=gW$Jg`J}<dSjnQIt8L^<0YJISEML7z>9iYckm>WlWiEY$d%G6Dr4$e~@NnNt*W|-_wNiE$?r_nT9tz;K-^a)636t!!Da4})2La%EXkx5nh4!wHl9zI9r{^nTHCqnGQMw!<EP*!}AHu8lLJY+g-t6+gPY~dfBT1`(f(eh48!MVGV2^|q$Oxs`jrcW2`NnpJ{>2!&4i$wO6l+l?I(d7b1#05O9D*g4^6tnVH|JJsj*>L!QSy#~F0xEla}_mO{PvxHfqty3a5gmiH`@t5YTie)WshO+=)#8VMlA+n9-uIL>dc!=+QMh1(I(G~<gN{EE^f&aH4(OTb1h*fG&X_Lgd`NQ0$*@U%L<XUw*1!=OQ{c*mjIjS4@ecP##zy`F7DJje0YZBO0o;JSW0s)_H-}mN@1jMp<&#eZuKp~UVU(Z_IpR>j#<xWsOY*YB*%Yna`iQCaG1<cX%DtGkuhVFGa^20g7c_1(p!6u8-~7phFwm;G70vwLbYlqdK!U`^^U}?T7(TEVjn>|c=1ZocrH34yvzl4^M)cmm8LAt`@T*Y+{?(#L2X-0C?^6mX-7c{L%}^kc-?iIcKTopKEycZuORnRG_m<`ThBh|rCf;|3$25i?7H+T*@m?=!T1U(?$8xCXqbMFon*+A?$w?ue4guQpUxEmz>v!RX7XHNXx~XzN%_=8I4<4jHfa>ozePJw?AN4%QUsZnh+YfelW%wXa!up>4)NaL&u){X$6XRb^$Og~nw#b^jXclQf(f<xQoEw4UV6lAIn`a#u#04R1BV}i2*^sVweU9tSyygTA?6ON!)FlVSpSsFOjNBtIF`GAvxlKAJm21FFjhpOajfBGFxcSnzcJwlSi{#!%1>>e^SKX!is8(C%8h5`76R7Qt_{gD{)mg$I_(NoTA%;T>_W=~=&CuY^Wsen;ggD@q(igpMbWQ$CA&0Zj}aVW+amC+r%(2PC}Lf{7NwK4U|5u$WN2J79c7AjLS@lnRD#KnuG$h2sc?S7Xz1G+y0x;pH(x(VkjtnMcGLCyd<(VCAh}_R-)DNu>N`0Wt7vq8_;ZsOT_DB{k?F6wF+lk`OIIE~R9ZsKmFwC;f#9<UW3o_&yfkZ_3%KhO=&Z{eCiosaJ_Fi`9x|M4;mXVL+>@q27!z2F@`8w6@x>A8pqTCV`>pa4JXr?lz)uzCQV=@_NIcT{6Vy@bZ+%!ZKjSHTqm7Obyc+P_eum=5X}qhyRD7UxTGnJadtN1wXH9cpn7BE4)?TLe?0c&NXKoXaD{p970LxUrfDtMMJ>-%|1*Bb;g{lP9^<{4>KLxW%p9uwwE^+(?o>2yKc2o<wlpCqtfrzZcH8^82PP$ck3+8%(nr}*P5MmKCLsXI?BEi~2Yj)iTIuNuq-_{hyIL%BM>P#VN^t$Qc#%C-VP~=APH%Yu2pV5{!V2RUn5mK&{1rb;BkKOI=3Edv0C{ZFTpS3LIpQDSwugmYp@p5==S(?Q8K27m^&uZ8xNh#O|_#=*Op67M^XJJ{l#zq^R6)U57{NCQ^K1dBHy20uYPm~9BEF8(!>;CFP&svrEcISl0QBzB$(RS^QPM%NYZp%%7u7|u9(2=HV4@rwuP<IylPedW1{~+d#aehhw1Pluh%y+UdRZy%>Sni)VG{GG~A>i1x0I0?J+=0&^cejGoGTX$|u{BmX4tFKBi0P7)y6*xIe-_nOpnNF)LJVliRHJUvHUwC}dI3io#)3466GZ6Qq+5<<p#azSQ1zi<gp`oAwn(mpEttZ~@BqTGEF9>bV#B3Iv3kE*VV|`lRJ*18Ms&ztZ7OmAD7Jv;Y?94IsN{&SkrgEbGx6z(K^XW)0#i8B$~!O#bkWBogw)E55|(4hN!M!~XVSTA0#G9rW@#1Df9c<D>cXq4yd<GKddzTCW7xLnI^v1Hp+3esPl_I(i&H*B6mFCF8x%(qj9egsUWw9A4nL%M{{`5dWrItEj@o1ozJqS|KQ@W5Ao%ua!*eFL3TfynEybcDaT)VB7!A@Sd-KtDM`5q#8Y~fbJB6y+6sb9HN?$B0B+s169Z+a)z+6|*QYIplvjM6Wxte;{XMG0p^7&GS1lTc$wKdq3=k5I!rs&Hyh8gE{Fr`ytFsK*yOvxw_ATqBL*Xc-;-nxB;Vnat&8C=L<ArUmTI!#|{*feb(8gVoqPbNz>mnYLdUWvxy<+upYzI?^T<v@SycF!K&A&b=knJMQuReWAS{Xe%%v0=!|=WQ#+n9CT=Z!<qy&Fa>AaJ-cr&v6)go+TqOZhFKpJ`zRj-KPgT0l;90i-iGc*xFR9P@)<dB=nYo0cmC4SKgh!S}AqfO=Pur5#ZeO9E8l5LH)x>O3sp%BL4#k!<g7huE)Bh8k75fCkqd+rYO$L5yBi%xLyjkmf)$o#!!#4LXoZ7-~x=-T}MHw9)#(d^-alKugmC~+FUtwwcJOUy}4GcD<b4Fz&<VxvMk{3O}&&JLlQl}O3=iQc>7S`BYT9GM-a1Ift*Q<|G(IS*<{O*`ea)qttQ(%KH=y<J>Gc$yLG{3KOMe!v|~jV048!TB{19xt$eTWZ4WDl-dqVEVi;u7e_*nyPf>(yCK49`$Q;eR;R@tL633;2V4IQiX(m<$*K4<q@x`X9T&}Qwko;@EM>p$cuC8&LNB$RxlNy<|Dx@GCG_1##i{*}4Pk0dGqR;5ueM#o2(hS74#D>{o>G-(CuzMU{4g#2vg65OmvZH6MKQx_Ap--k3SCB}E1r9?f7`5dvu*M4ZW)F3RGIS{8>Wk)Q<01-wguxE>hVcTIK?la;3gpZf!s!_NCYNsJYo@JUztVtis{Q_xu-dV&YVgS68*tzA#`;DELT;*5ldRTlQnG9Yk_E2JBT<EG;5rOg?5l6Ua}D9X{2YRk&4+{?Dw|pnblQ=q{L!)qxNvUttwPj&5@#CYAbn*+#u^t`Uc??5AT-h$<RibOWEJlqSnr(JMskO`lemuLl>eg&gD_WGlj1FBZy;CiybTbQ^v1Yvj600q*{78^cnGwl>L8KV-J@qqbBpOJo4edtnjN}8NOgDaloYa;k`bMcK9c5t>oBQ|IgQ>`@xi!WW>HVy&5m1bN%XDUwD+K!Dqx>t-DhojE6wk}&)%Z`_N8eGl~|!-jbmge(tYw<q9|M#$+OqK0w~-74)osA6yg7)({!wL|B4Hk4dqpPuzV0VO-RqoR79m~sm!sko_+r&xAl$Pz}P}1+i*p!EP;)pygZm`#IuWJ)TO5u{V*bM7vW!+J)qshuH!&N%6;#3yrtpBefX1DI&Bk?_6njEe*V=Ma7fuQoF1o78Hr1+Gxl(3bIMrUd{ZiBG)QY|zzay`g29qh3<NTeSWhnC>BP?h0`DcGl!7NHI&WB@4gw&MqC7xiPXGbpRx8I6w-Mx=N{fBw`?j6uGou{+G_5b74r)v;Sr`!j_i$bFi~!qDpjiuAylhI#;zG$t-r%aa3Ify|XRN4=J~jE);%)V=l|zgPtNVaiaihW^!@i4g?$Kde{GmF4{4}2G!;U(7TwkhrR(&wAMHcCgv|vUI>Q9iba&;CHa4`NtwEPX%9%{#603qAFO@8c7+NOjdG9KoW1)PR>N6KtFMvejGFY)2CZcMEB2yp(nk9>5=diB<rF5v(i1=n12PV`*Xj+hdh6-QM|n=%Vb$k#g2taS}c<G9PbbYMzKeF?I=T&Qe-uop^DM`M@r?}|hSy<-$@K1C{F8tt`8cK#YR#OJXAtN&U_eadZPgjYp#lE&BjTCW!58!MvG=){Pg*W08CJIG2Gb#hC3kF8MbkQkY?Q%7yzM%B{^*SRW7DAS5)t*;!K#@#UD0#XR<%{Z86o$0`XG6tjfu!1=cb71jc9k^~c#;hZK`Jl(li#mA{xvLO+zq=DS2kODug41X4^psLmC8AMfm^^P^7kw%UfU2)NVsnH~Q<}>AX1Z@um8c@(f^HVkmKDPUom?M&KPv_m^>w1u1jWaC+%C(>AvC^>PBJ4`_H%e-$m@W`jJloO(kLlu_lMd{cjdZ6c^3lo=`HJR2d&x>x=GxeYFT``Ev<NT$MXGIP)>Hq0CD<3_sMS5OFsX^#^*2siUOw>{UIe+n6WP#^t2X^HR#f8j5B3Tz+iBrGzOE=Xty#)|D#X~2Eja>sr?&ZWb*1Ipc|sG9CUU?C8c{DLxhQ<%rOZ%O)s6?f0b$M)(?qN&HcoDcBWdKb{fQr-3~Zp@cvaZRPOfmh2lk7GhKTpp=?WR{CBK0nR5wLbwn+iY(rz^mYNNEY3I&MZQ?e8@~?X`EO+LkH9%djoXnOw*lDZcs&s;l@r42YlF|lmoQN`C!NdzN-dp*R%M}faoA$<Fs$-aNcER2zO4Dq?RRrR?o3*r)H_DZ79B^<joXfz8CD!a3ycCfA1)EE@dt(z!B~4cH)W#t#l4Gw$+}g+U3g8~#&7fP*`m?+%BU5(G2i2+y+Tr3OS(mM*M;8s@enfr>a1m}C$J_w{y^yAe+Vuvxb3KX<K#E3*2wVUL|KA5g$5_9!VIPz;X;PMt_5*o!qsa7E!vxyw=crNbt=8^@pZ;+xyOxvT4N?BKIHQG$lM9Nezsv|`_CXM4C<P2mMfo|3szTHH!eB>aalvq;spX3TsGY%!?IRBRT9;o0fnQK}R_jjROGZZqII<YGULRU9BLWpq`(Z$uVOsePFZ%(BA^wJ=TVvLD0UWjAkh0W2=}vJiYPHBIO%sngG$l#6EpdVEf{{Rc_@8GU4o^nR3P+|UB|>2@X?4(3g|#5e8%!|HmZTdL$(j&0CSE|%|Du2^J$4o@%bn~gL?z}$^bZUfs{m-CI9d$7%n_FDCODJQE<wkVrzh}WR0@})``OfwMg6c9U69J5SG2bt_e3XU!;EbwXMSXeC_S6jFfanO#%=7b9M!FUyQ>8y#43o4>L*-~ZpPRq5k2=~&4ww1_2<{HA^`%%L5^Li!;Bv)<e#EE-S8>ks#VfjK=>7(kA%%DK`lt(#)?=3Kyd?(pmeYl`s8Me41fIAJ0XY}m$fp{fN;2hs*43zL!9~F4K#<3a{~JbsM_gh1yZjYP}Me(ekh_1Qp<hH32FjNY9Z|0M5YSD4Id>s$oyh&ikO6Q8)0kur$Sae$e{;dD~m98oKmj!Z#<FJBFnS&DQSUAxFVe)I@%->W<SJ`9OQa+l=-_#Q)=uYAq;@QvTGRLY#lO{z(Ac~jg@-va<2b~@<*}}55AS$!I=S^=loy{(fLQD*lw}uinZ*6AXf~N=V3lc?3O@#W+H!rD`(HwB01)tVvXwTJ-}4Z3z?>s;uz#6YOw+eFwM(h%~8_>#+f!w9HZ%Ko;)nd1!cz57-i)K8y_7srrcN`lPH#=z5NNY;SYL81}UJ%zv$aQY;jeP;a_?Nomp(uJRObqi4$!v$zcp{<v0(Ds|%mr&+@A70}1K<!c#FbkX$;@TX7SMaz0wj&cIkaOS)_&Cwf@ne|;u9<YhX(&*SOCW@@&=lIwLLn`HkDH4C%jYP=vNs>%;fRFN1>@r@Q%jO0Wl1UsOY^;O8CDMATcH`GS#P|i*4Ka+EryO%$SM8pt;{T{%#yh}E~FqTEXLxI5Jz0L~X!y8!QCumOgW9%7ZLdGi*u_-K0-=GNeF?qZ=OZO0770G@6mOtqL0bBtDg=MxcPqNqs9Q%&wG1?6c6+@GNUU&6mZbmEzxL|pap?0o%J84DRE9%X$dmk%x48m#c^0xdu#JM>X!`Ezgl9Xu)9)4R?`!v9oyo{6IWp?1P&b!2P7B`S@)ELNfT^3DcfyAOHu5`#wKtx1o?nfjEsZ?|q@D)|V98YnA%@05fhEX~buItB>{Guc&LBy1w;&CWlPmPv@;9{FqhYsH#w->Ouz!bpC)nTtgu2p8k<shTsvmKxec^w0sN_!uU9vbfwt4xvLY%0cFV6;ZyQvFlW=`2h&J?11X(%h*dZKN)~8OyrQ%O0zO!uQ-N<5fR~GAj;yOFiT(eiS|9JdSVEGSn4x_m#2EF^JOhoXAcA80$*_la-$ym(bIxS&kP=;&xiN+-sb&j?IR*#w(4rcJigKj+c=rY6P>%gv&v>6fQJQ1};H!y_?hYZ@Y3hP!Dv939uqbOA_$D^2+VnH?EP+W?>OX6sD8IY+gl@<oTC=>_%K3-mJCfHzCOQm?jBq!`y2SJ|x?~(70uy#q*`?tnxg)qQwT|3Ia?`0#64=Ahph=^XHp&Rh0^rFm-hMYwdx;6+8BQ-#UX72g8^$Jk#tk64%a%@3U7(@1?*dg>)PS3wwUWiEtv*zz2W7+Nft13QCjJjNA>J`<OKtHMVy`n7QIB@^b9Cmg&ZXvs{1drvyzK8#8@qoZ#Tq2jn)Q=y}L=&}m9VmSr!?nyi;r3_hJF=fP1^*a`Lp%>)#RQ*DHA)Kh_)?ARO3kq&ooiXUrijR1+;jQU?Qgp=M+o0_oOg9}$48Iwo6qzi~$z?iQyK&ts;$pC=wvLBPMwOFE(^#21K?0RBBfmUD{oh}sD!}natB;j*pT?|aY95juUqa@PaLYNh2=1~Q2oc1KN!Cp)_#04);R7gf|a7vxHCU7F<W@_bH1}<lsff)&2!)HOZqfih|JRehXCr|Dqd_aW>#4l=vMhNwuRvIN8eJ8CUSxG2bl=|J*iYXA<$PW%1a&X_D4@wlO6Xi6cSZl-TTQ&L0*m9m-tnjg#aogp~CnNk-D>s!UcFj%*aH?Obe$F`)1LL(9AW+d<2xM=&ozoeO;~A@A>CB~9W~hzMBa3*+Nf{aT14@Qqapijxev<t4(*aiGx1#79=;!QA@Uw3&L&|4rJKdlK!a?OZG#JOkhEz+)Z}Dkm2L+1V1fM(2^G|f^aBNLpE!ssU-qv=e68n_)gH5iYuHCLZ?lol-Tg<0Tq`%kTmul^SNFfKklahdg37dput}7^~D*kGzORs0rJ|@%TFy7}0R*Pqc$80ek#i6N+Bb}HgU^+BLrZea|Nv;IBjiW(Vo=y<dRe#Cc=B-epXBe*kwu*Tu?~G!&E9R_N#b%=R;P4Eg9w>{IU)MiU9JlsPKv9UN9VPpynVXCeTxc*Q`j@LiEW-WKMRoHrkkd3f7grvixaI<X5nN_V|Bf)aIucJ&NqeYMelXh2AZ+(#5iAxo{pwH&*Yw34OI&CNFyGEYf6>rm;Ffc<@Yev=Luj44?JkZe!=Tyu>nCRj-X^MEAjrCS1WhsHNY*mO97q{BXvlnWcx-9J7b7qNV^z3m(S8dx0(`SXsE*ZkdrM$Ssiyr&3}zt*<iLtv`6<>W;4Z!Ofs|<Osz8|U@{uW_<X(k`B;@1X75PX{{YUwHV7rY+?G2GKbvHWJBD<|iV{Q066i}8btwkbbOb}X3VB(kvawivMMO)?g)>iKaUb)uziX!Re><r+_<VwyRTq=`#HR0&7v(?zOL<i6#bvCdALQ!Bk3@1O!8S8`8SM7)y@Gx-{>lHklDfL27i16@zkbxde$r4t0T^OywP1A~lUF?Rc>p>P(lx2@Tt@1j}{3IrAK69;QPbV>Ns{Blwgt@1LbZ@~gnhJGrQqe*b`>&ycl|B1sIG3Sya*53~pLJr#&wzBJ-#OKW1qhyQS@jFwE5%pmw_UiOp(B<U+E{h3@KDCJqU1Ip+=l?wcy<U(5)qORvc3HjFsPE_v2IN&Q19fAvoo5HGny<*Q4am^DHN(?i*LD2p_riOQ9n9di!ii~=gZHC{k<&;gVvz)hgyZHVpaqp!Q(-=VOS)mM^VnqT6kDzxlMmYt(Pn#arZ;gls!Rb62iwes#-^(ve-{~R(<pI8Eq(J&@xSZDkQ}~_;X*jsFg2MNA^mh98t2K%njC;e>yWQib23({Zv*xpVt)ovR+%nP}a373EXxg7=eKt^+i3TE;GOqC5Tr2ZD#HJmhC3B@=C)WAXeHgA&R=7Nt7I5UVx>biV8VnTp^pNLT11j)bOXnAsYk1ps#RNtH2uwa5|vmd(L$$gxBtKI&0eFMPM(Yd|7NFC&(Gczou~&?O(7bu(_^-Co^{Q6y7BHV*Mt3`%Td9b0X4PwHYUth<`;;R>~16tSNKwJI<Tw3NQMjiYB0iL^Mc?c&p!T*x$N+j8)%nr{NF<lc9YyEXW5cN(W9`wjZ+qo563dyPv0G#xHKDsj=JnTI4o7u@djA={hSvPW_~0`7gudTqV+%FG<#)osCWVP6ntQVZEibISp-*<^UO!k;d253^VDJxoA9l6=W)?)dlICP%CV7rp!edKz1(BG}}-AYXGig|9_nZQ`VS#5|my?TmJYb^L@Ah9)FD>`rDzKW*pZ_7`YRty5V;WPDU#$un!e3wBxmAg=8ksTXc6+6&UQrlJSi2<8Vmn$c=|m2RFz_`@BH6xe`nV<m^a-ypFnkZY^if7~Hi<M~3&Z1%U1JP?y>rlOXWW<cIV&T8OFW&^J3etOO*I)-*in1_pN^KMcS%v9oX<Cq7|uOHxzV-B$~>dm)7kFs{S1u{}&|3Jy1A(L&XEVmuy$h`P$-WCJY?#V=I+N@d1GXiO+m;0i-`1?RtP|JvDBo51UzW$s+mz|wcd5T%r#CM9fZD0U-#CavWu&PGZG5-9w2>yMAl-YuVSU&_A;-8gC7>)UriQb)nk?@geVpdcFMxV(pOt}qMWU&l7=xBbqFVFW9UB!;qFHZh9LyW$wM5iboJ(4`rc1yfG>Iwni8i^pJ_?tGR!QBZ?_6V+a4f{%h3{ApB50bqTwg7pPiML5}8Q8;R3Ck(R-<zr;6rPmIBkIQ5SszXzOqyi^t1ZvaO`>$W{319$422RIF?_2-#<+lCNah>hK5u@BR?>JUqUS+!PCqNztJ1hX<m!pe^fCb7!5}TH||E%pqh=tujxj1c8w-gv4s9bM8xDML_7>xAEPr>^-z1q620hZ^c%pioC!EcTqcD~s{Q-BxYH?F$nK~L;y<;$_AO9~#_a9AKq&6<`86w)5!F)-sLUew<bHD+lGfcJOpIiWjsFL%N7o?4ku#DHSZLaML@my`W#Weo({7kd$7geuKRjj7!M6acTJQ`W@X5GIcPu)@sCLk6DEE=uKp&=(xQB^kQU<U2e_<Ih1Gq!;uTg;I+~=j*<RAxQYqy=W&FhF~}G(FZKzcy-z;fa3)oa8-cU>q9t*7smx(sYd{Gm^0P=&|&^=Xm3D(U~s!W%^dLaCs$?msubDi!=o0>{>@=pU08RX#mB1(&`_l+>h$k=FYqo+>JyOBNsCZ2t|7KSANn>Qb{mvkS63-e6}eso)g`${E<Re!Yf9EGLi40DluH>q*qkZ4x+Gs~sj2y)!}2&qcy-w2D#4@{VAEPQD6sEikQbw7Bvz{}ND)u>@<pTwykw5*v9K3aU}V7V?H4i6_&@Ryk?3*Pr2Uy1gChYp9s==T$^dc9+7;4l&2WeOjFOI=@>RccUyPHHq+esrC=9z*?NfmitJa>do{EAfLl)2+Z4qdA2WuPLyOY6w$^`Y3F^nx=qv7>9429rpZg4<~y_{_Xig0B|OQ065bHMBH3cMEZR(yk@Aq6uzM}>73;fQ0tM*aV)yW8*o?|9$$H3hwRi&QI~x?%nA1Lf-=Nu-oAiB!4St;f*5@p8NzodvH{Wdu(IUj!nfQU-%(q)o~nz;KC4%us@cona`@kTIZ;7YNkqV4V!(zz7V6=Y^i0JF=t6ER)`}IM8{?5BsEBIbMG1%b1P6$4&J@O==|3l0-=oe}5lVVt-1VPKpQ!VyEv*LHcMdRXDZR>xLI9EYB-M4NJb6^SG+#rsuWWON!_J%EnV?06gw=&Trj%#q>9i^XB`@H!#7z<i6W;ZaMsOUPLM@F$eB0O_#@*>+0rSf`SgioMP<X-HW~JT!sWjNbp(X`_}Wk{(Aku!wxcL1T{3kb7jT4{LH!M_wLMpW=z(TODRq6F-etA<bU#d(&jcHV!+4Fcw;lhncHQ&ARg$Dft8SPJ1~clZA-;aw-US58qJI3zsuUm%t=wx_GWo3Lo$A)jQ#dbefe|M`Z{TjY(-@-UgV$AZdZ|4>hb@rdaLC#FxO!S9<mp>d(n(TB*pRre{>uV&+dI9?mg0CtK8-~_GlS(YL-WGjyTyNHJz8uq)AK@H%;1?jZ&Z(cY7>-vUI`pqMuIgr>Se9tv(ui1s&WcElj``vNPaBiG2!vRyyl(KYqIwz2QqM)Es5CQkT_dQ<*=bO)tG19{tg_ynH*od9#|QyNs`W7Aq7`kpKcIPM8o0IRK=956(v80g_^cNCCN(;;}m<)lgqOm9>Y>d|32G3P)c@bE^f}3u@rdfeJxje!;z<u2$|l&U@~==g>A2RrtS?LSK!%HFDM{l$k^73+8lQwYKdyYt*u2$@)&7Z)AoW<R^ND<P$$^g})aA8Z;*M!1e33Fq4?cOpu@lhJWRp?pDiY@<m=;yJ?cF)sW#kI939~<^~yau5aa99H~XggOHhLS>|0v+nj5MdcO5FIs>}3`suScuW320+QxPu0Y>qCtOV6H*Y8|o&cECE<-5#TXQUSH@A+=!uqCy~9_K1apCz-4S$@50t7ktDF=K-nh^X40fZgmWNpHw&1!sNlR#`eV*Br!2D@%r2usv0nYOA!B){<oww9UlO3fa}W()@N82nt*XryS78?^koH@3eJo|4S+<1LVqb?`mIe^f7z*=Iqkr=}25ZTaVZ8@7?MdS|6)ECC^kurw@mi!b3C$h-j{hHOo#o5_vEe`N-p$y+<Mn1VIo4O{Q()p!sr`M2rRVgkLG-q45j>QH^5&t<23}cM~HhJ=Jkg=Mxz{{8F;qbrerjDRn|gDZg@dqEbLq$3xB!hK>}p!v@3y5F*?_(lS&4A$=oxvyc-Rj}jc-Gv^zHQb-TGL5CXhPR}#CP1161r{`%4?SNw#ev$<Vx=M<nmV;sn1UpcvoZbxzNpNqhC5nKFDXO~dQRyRNxKKI);qSgf+qnY-L=h%TF+}CJP^Ya>ntav=3SwYmDrIL*<r-FJ)!Q<%FdO@7*LZ{Z-mJ!qnaOcaF$1E9Ec29<ozkIkqlRyX*0GP_I$?^luCiEm1I4vtw5Y`D0>y&SuN_$VU1F;rQ+xGX>5c6=Z|1I!GSl8J|HpgS&RJfyv#UQjj6bf&#r3<~eH4F~rWO#jm9E~je?Mow;`g{Z@iunkTcp=&@1)(-)^fhquN!;xayXn??fvW%n)&IOC7sRO)tegwd(nXhE<2Yc7H>YD_%|C3$9qgcVfb<BS37O3-PHHx%P0M6t>vfpm(p|EEjH&YHLaKP)3>_XvhLcbOIH_5lk&R^mA9LFg?eZ*IdiJNuSefbuk)rjO4K7eoJYfc-aEg$;N>SLZeE@)v$p6?v&r~+oO>3Nc@MAZ>K@J)u-=W$So_tbw%SYdt&Fo|mblb*iQHfy7u|it!!uUvF4JlLHy+1+RQ<1E(H(Na01?g#FL4tZ-*B|nG<$@jIgzpC>oxBUwe-$g_itFJP=IzD34^I}2UfWc^N)L$X(3T3G%`_K(x=2pwlWzp3_}V((6&tyq)82va=RFfJmn?2X`8T3BDtw<6Z~mGw_x8EKk*}tFf96b6NK}w&dYX@G|#%n&?xLY#(0x5&%dm2dAV?4dD=~Z?V?@&I|;%;-zA4saiQLH6&gtNdw0iGe#NJS!VT@icUg+c-S@1A29Cg<@y4mN(_CK`xEC5Y!i4#yuwUg{uH^xDhehL*l24Mxa~$W&wd}Ul$Z_eo?4$$>FL*whw2r$v{@+?_2J_Wf{<m7^+hy6DpSJTut3UR*tLi>l=0ND*|6pyqo+V-5S=0P575hVxlwwaZX4vIPwwy?kxVNZT+|yP}dO49Uumwe$%%AVz7FC=E5`E6DW1Bo6NehuA38V7Fp<RBfzA+~d?bz5LO@k|qbB@KveLCB6;zfFNl&?^Qyx?m|WpKwmw%}?tY3-eIbwN4mVna{nJ?o)I>u4F73O(*9f6mjf9=b^G8)=&*nqXVhFk%K@552LP-&9RV%-UW4GJjw?U3(KdeU25+!M!$2Fw$6}Lg0gaSB{v-CkO&{Qixt8x>cmW{M3AJzD~Ozi7q;(vd~JJAS+R+RMW%Grju0KoAk;?GS;KDn_pKyZT&iNhb^6z^S>(=EDK3Mm?V*O@L`2X%3L@pO{u58tdQ%c6N0uG$3-MDQ5s4Np}MKv&iC%Jji5jw@}ZUXG*P_s-5al+iWT#t!X?N@CP@3n1i3gr8fO&eh(~^p&WZrg03w1NwqvtKD^yL)Qey@Q8W^zwjZAb7f*wrRK!XRc5;#y`ApiqnLNFtn7yvU?_6Q0U9*f7bVs<<MJUgnVgIQr53vX6!>`>}byJ((r6PGOs#{>!xJb!aeWJIto&s;Z1Nea%!Q*cPO3zbD~@J=bW=wj@sNU~HX0Tjxy&n#S;l_}140dDOR+MGZ^azKf_U939(KR<<upJzA441dO!dfrp4t*usTr(LBP<ENqU13Sjr|GSrIC#$KO82f97A%bWDd%+MXU<a9f3R7zJ(kAn(HTpTP@!)ueKUPTctw-h{+-AC{;INgoZm5%F7V5dAkKMH8#g;>In%}D}he~B!p;9Rc5lf(#IDMxs$8pT8%FFTYtoF)Rwq?$(UuGPhTBFgLtMQ;RpCws}EcBBQ`;>g6I;QEtm^>4-K|5rAVOS!>lk#{l>{c-(63r4;Dm9io;pZbt1IhapQ#+MKomLX5ly>TbsZvWNb1X;GVGqrDO?SJG?D^|&swQtXo7A^4hi;W`zFWyaBEA?mW_*M0l-?&MA1+0eYLZA8Fl5j$mc`QYY*KopS1x3rYFzcOTH4;*<*F0RP*6G>fJp-SHwwehBDoVVVR%6WC?Gk(4J!HQ0~V{*@@L5`%lzdlm<)wmg(|(WY{l!`rqTVSrM&jXGRl1-hao~6St5NW9CEOrqXtR?0tsNuPqtlzHYR#f=BG|ieJk1LN_9-x2?VjN+B<~uar}II96=D=Fu_z*_MD?snLd{#KY6%MzOqAbgP{C~o{2jJ<b^`{C*_{PDrS;nxJg{2G~2KH!<|SvFWcv-T}qzqZ^OTKd>fyCugug*>5y2VQg~M<8zvcp*<5G}cQ{ElG!!sYqXZH%XrV?A9mLS#haxgCB6EUOQVNOt)$)W=%lg?Lr{m}%+)wS4r=+;bNgdw_Be$b=XuC*Jg&3%`PfSisq-cIB2~TaA;`zdq4hj`I?UU%(sWVBulDN!jD>QLBb?D9dvQsF)c})zX8}w17TzWcYC&XpSQB<~yYbnu2@s!9B2+dFy@Y*W7qXL>FD_Mpr%`hBKOkBiX-rg(EPVM#RF3DsNOn^D1;Lgw#<Dt&ou`|BdqjzphsF6NW%8Mpiu*y-c8daaGa8V<Tm%J^Q&duR`P`gQ1*sXwNUu$1Jog~pV{`Pj-($;09cH;R7ts>9voV3`is9`B?Ew;OH-jppaKesxoCek)cx4<iV0k;!f_ZDAt)yA}Hll0QnE${7aKRb)Zp-SKa8ZWZ57wJtE#(QeD4o<@)ixZtF8wIo)Lmv5ZDZ7;|=az@*yN9JZCPJQ+5{r~K`>iLH2;8mL7VDKDU>?+2uh#c=*LEk?a(A|>$78EAZ~yPTr4DENZoS)KZYyoLk|=2$N=x36q#HUP<2&^~M_+pubE-=M#bn}f6-G+cW|1QYO6P8rKe_j2w~xK9(2era8Jlxn*`DQcwR6jwi=X2$K7BXjyyl!ga0Z7oYrSEz^Z&#y?`-*{9oONfG=Q91K&0ozwYSJ^rEja#6qP=<VFb~Np82X=F?{6tceqyX0&W?*!5{B(Icsh*DO|M3F15gl5(6|7g$Yi~JZhKg{jcM#+}O!pKUaK*5*TC3@y+(JG)ekSy=<|Vhlg97tt8lnLsI8^#+H-st&{>r5zZ!~FoAJIG$#<qvvxUWC;8l2jwE}2dFj9PK7V&+T(hos+IlH*8Q-5Z3tC8K65`n@5sR`|EY{!0ELK<lW(z81ZmWZyeIyl<zUv8|To}r!`%^ugQd$^V<bOtcPN_BFYegcO`MgxV!QLq;jC#I9cg6rARl=CN=+gGi{5qD+y<M7~@4*Vg!DBLcN7F!b+$ERsNu|DfNuSclOP%dFf>%@uu^q3@hKU>p=-|Md2+)BsNp)lc%sD`Y89);i$dtqeD@5{mq$%sTm>$zNdP(av*WGc)7>P<P1j^LvjYe6AXS7{tT#{zUm}y?TV4Ym(pasjcA@dlSr?$(b;mLs1HYju!E|vozOQAMr44U}a`<s|$x}+-vOYy2ZCArbFkEvqr?Ru%)<zB(m8#Vn*N<G@$m%dU*+qkm1t{wCrBTr0H+QrUoo2JfJ7j}c*>OM7>$z;J|uCx{AzF~4vC=cdyF&opePn)#zal^rljaCc{Eo={kDbKR`!7jQ-qZHCe_0#OM-i!0Rn#=y;_67-)O}l6#uC6?{6o;(t<G07pwJE+xiaEB4#Tv~}o=P5%tEOvzE2UM(<XH+T^BPJ4sf0Y6)SP6a^f3_B_Qs~^l0upvaNIl8A~^^ubwm#p3}68un2iAXXK%5JV5Ej&Uc#xxN?45aJT3%+CJl@jVuKx|Z17Vu(HDYxo3<-(Q6mL{3S!8S2jI@&L`L}0z??=1SqRiYjrPk#BL|ad#^_NBrIb|T=%{fdV+xBabd6jt60GB8+5j;oaGSu=2-2|w1b52xO-GT78{_CCN3QbtXi_JnXP78{9?xhrNjw;Av^VIgk^3YGg+@fBlxd`?S6`gLdkkSV^F%UNL}r>yV>3E;yq{GF5<)1ISeG?(9n!YC;8kaXAoo|(`V-fm8?4;b{6=p^@W>iwBX73+sr-nZx;9T0_UY{M2#5XUqF?{3<D!sQ>V&f+K^B)Nl$nUaT-LhobBsos%S0S;*$wi6@!TaN2!On<0hDgvoRCb(NVXlMe4<xtCILn#M7^8x7k7V$uwsE}Hi<|^gF@tb{C70-LA_1wsK#FFp~;%hXl%VZg5q_<3O2wP;RYIFU?GGPv}=WtoRrQ=;Kaj7IWM7y7pZM`F(i&v=ptY9bhP_zqBaDgg&|RtrcX6W`tegHKMoQ@2_nbO(veyWxjQyp^R{g!IQpTBJhuupj1_+N%5GMuQbBF2sJuEmKX2xX<usLsSuD4-tQ@nrxL+N`UvMvKKtW*`O;@*FeW@CiJnnzpzB)<e+O^c2<~mir*v0aOMAAvV-#jA-4KU|ioLX?bpUD*mS7!#Jf+I2w9LQ{?xpFI)|1u;)2kAH46WC2j(VFa@4|&F^%s=7|E%+mTL~6O!iPmj(+E}MtJA2Zc)Ho2*X9KaWx4NBl^3}<AxTUtem09-HKQ>v{kIM06-d3zpX3lbG*weYLMsJP&LZL*+JT!>FQX5V;D&?N~mismn$^3S>+UogcADGZ_stL-&6^;+Zg-&62KmKXvR5;E+0kWy6bT|4fqX8g*0Fyuf7#fgBMDmbKB9i6d2Q&i<(T5PEqzEOFiD-_(Fw!8Si~<8AFat2a004R%Z%=9bxIUU>pmgbV9Mj@pc-S&gi;TA-IS;wAKJ;9evsXytL*wK>e*rOdU!GKa)4Qdt2SxOyV5Ox+dz>W=L51Wa#^E2sgY#K<FAx)NP<?kHAZx^<MFKmoecvFG(x<gR4KM99m}fw@G(vmgn48`5-{>U8?nnxfS1V3Z3ngc;BijiDjti~1s3DmyoLhX$RzRmLKO7;_A#veIHnamAsM{SAy@rzsWpn@9`!TN$ULc9-WZq)P{3cWAJEh53zd4Da)ShPcF#MMmH`cX)@;KXFg`Y^mpNu>(@c!<p27^o`k68k<n&e?s7*SS~<L%X3f*V4l@K3(v{e*ViAP9NOM;vbrTK26%V>87qT3ae(7~5xoXvwk=?vq9YPm9aq^HQ?=QLyD3DT4DuEz}eunm`_+4GJKD43{+gITH9_A1hw8=GC3!V8J8c%GZf^^F9S@(?%k||JU&`hJUuB(k}5$@0pA}AV%(hU@SI)WkYowTNU`Ka|b8($PH#<0JFXsW0%FZtbk(l-5igQHAt){(&Z|ix1grYSEG<^0pJg^!4qT!6dR9ue9P_jBlohJUp8v@U;c4Uq8%G(E2bo-6&`$?63V=p=k+o3_k;3G9SKdv^Eg(MB;1M=rjYneMq@OEsAfMVBIa?4hq=W*X)lkDxV$Xg4_G!#b_Qn8B`p9h2$O?c{%6ejE!c9PvN<G$A)3i)@>$hqn#<r~TOv{DBe9B@NmA(=*C)Fadot2P^FbVHwZH+up@m(1m0Y;%VIav?lo!c27egC7dwVSokYRrO#*e$ajuqur+`8|Td-$LY>y7rgKWymCrm0riUSF)M%E$eg5S{snl93l5uq*(yN#O4>5pQ{C3u!9M9!bA;Bisw2T7FP?H-`3P(fIgw=2H}Zs+;W6mt=2k$SDH6I#$1FNw+lWHB^uZV7_YI(>hNWW%!aeq=_;b)?C$g=hFT-v??vw`F}i5JOgcA`eK(UQ4qVECdH|ZC|yJC8#i*CzwtgCm34PD_$lhwf&?aag)o@lBK|9KPl0+rrr+A#?+4B}qD=dj5dvkQ-V((94VW?;L?``3BXr$(#l}NRLx;hmm691Oom}JQ?X<iO?1l~?F2@NegN7{WgbfB}8#&{%p&u?FyXd@7uSAO+fiV~>I8riWNmsXpP#o*+ct24bmcxMaN$R(IR>YbYK(YWPgU)HS97M)Sv$FmQry=~GM&S()24VW&uqzTwS+&A+Z$=Llu|Y^2fjx2|DJBjq-~dzN-&3Frd0B(XkZ<L&3^`1s3-#|Y3roit^69qN!y=>vghLyETx2fh*JYX-iis~%olpP9XdT%UMyCEuuc{9ieV0|XNY_Q0OC{Y0_kv;Zk%*JcE0lB4g4&7^N3r8Z0pJjXWH3hcyZylAf5^MLFmO&hPgO@h)QUxV<&P}9@gYQh*Furs7T%v`ee)od#QEYWdbgbt1sUKbeyfUtHY^MQIY11^{Xy<O11hzu7xnzze_f4?hO;?9xa(Mh6~6Ofu=c$X_SC%aJ26!>Zva(voUXb)?CQhTPlwA9yVDBPSMAxNMtdn|g9;FJLQFbndM#J3_d?_9HOak=W~Nb8v4l>%{7D`VHACKK)Ebd<G{Svtb1bs4HEoaDEiw(unXy*#neRqroZeVcO}Lvl2!mY5S3jlzx;Ew>$roAiFtJ>(<&zwhu#><9DU(3}%Tb*SYosf*>~Oi{*r_Agp&z_FF#~1(((a^5k1tmIKuov+!ec-k^?hdkwhES^^?bWuv5+Y^tXO1%Z)$~psVZt80mu5pnlKmjt~y?aVE1y-VzKdr1#<mz@7i=LT&s)RJ~0k_Mjd}4J{W|3NXrO}F$P%P8+h_6QNu?-I~rYuj_GwiSu-|(n^x_@gX0IahnKzFc694(yrr|tHs`dg0aXVQ1|W_;6Y3oEE(L3ZLc^9(^b=fqrHd~}-f*8CN0yeh{9n6H)k}C6edZrlAlI!IEq8_-xTJ|PFu~t#kA1G&&x@x9>YBaTq91(DSio*f-sYm8ks%m`gwJRb{JYzp7)ECs%``gaE!NlOCi=&)<|O_8`UDo*j2b{Sh$+VBdb}3XaOzr*R3+6KY<IL089k4jLu|(&atF)()|VMgW|9?iCm~0-jf-?BdfR-v00q4!q8q?cg%*#5S&SR5horC08?3kR7`vd~`+MvM`g<5R1wSO9@x_X`%ksw!ma45w6~=08uGQu8fB%EEts%@<>sT1(x_y>B0KdP(I4})O(D0Q<AV6FjSLIexeLn0h?dv9|&tV>pxtNzNS;C84N4*DXaZepp`5k~!v@+-bW<@_GAp#ZQ%m-l?_FC5c!!?Q80y~M!L2N9(m)#H5aZki*<vw2BMU5{SmxO=0cvGVwjMy*k{oQud{tkTU@$!l5TW$5+CUZKg+l9>F#k0dIffrnXK?yHN>Tlo@P@JhX0VLCd5^6ehJ5_XxzZ0c>pnrwjQQ?~1S2c3R6+(U|Fht|yO+jG2>5(`B`+wqC;zDMW=1H6~gKs>I$dzT>`Y)qagYBLyNxwYCNofdsD7T+;v#D4qu~;@)EGEfgNK|D;jmMpr2bB{iMgM&*K(&7=BQQU6ry7zHq4same#NfTY+nF@HIOgxz*Z^gEgBBylo{?=>E^{dJkjxq6i(8h<NsAOPJz!a1Q!$0RBAcF3xrXdb374rA5htxIC7>qX`OonhiFT5o5>jcZ<BypbCQ2)^?ng6Kldr(hgOb!s&fZ2I7GQ!jcI-`8L$(-N%pGQ!&%Dn<yQBH!!nXv+hsn%yG5+enHWW&!=eI-)@>fIuib`h&=MI*+zw)iGra4;f-wguCYQ(Fr$GLs%w7UrU|#O}zbJgHj2-KAR_clphFJ9rFzDLh4o6CCe8y^-^o++35Ar50$f>GU_Kd`!sYk?NY;RnFSp{en^YMUui6GZ*l-vR)K064vy^4aW)6=!7R)1bI!6a%_zSSqdK}^`&JOUD`ART>a^}n)eo=2C-;m%*c&*S<=n-&uos-E85=`w=<etL0GsY?lTAU7C3S&?y_4--FfPmDas#HO=QO#JWX>&w?slm|}VwCZvCZ4P{R*s<;+F4r?*gvLep!_|3rPqtVIhB}5YM8b5>?<wNNzLc}LH=*OZ&`N#f`@75!;cybkZZDc+jCP{pWM<_F2v_y}Bn-2U@zl)cYHMk~pX%BwS31$-h3XV5p#|=rW8w5V4MASl@x%?$6=n_w#!B2nq_+e!TIwx8VC_SV?(7q_EZcyT+llfxl#b58m@}SE4>b0IADN^>mE+|zO4hrkWP<s2lWqrbm~a=*hM;vA9qbV9sYZ;D*yl{KDz(3S2pkU0HuWctH+@yK;-Zne<sV=cI+Cc&@FFtKtS(#ywHs(0RyU|t8~Ynq?LS>&(5g=XaMl3aLa>||4Hc&;obYVi6xU%+2<7NaxYNsaa^vBU-blu2HJua3Ey0yX!|^_7JBPGH*=oHY*K6Lmf0|)k&WIwhTpf*39?+;O)y2TZ#YY(Q9}2ueHlqXTL`Lw+DN}t(fs<?shi6v>iZS{I`?IZBkC%=jdc2MK3!(!wG>ba&ig~yk1)nrrdwS7B>;!ilAY<olT3<O>j)VIZ)T)mQcmUcUr_XJb2oo-FDRSyf-n7?y^H;2^-#d_X)F9ivWp6WlL~1%D&+XONm<)B)DLehlfULm{{8C!YXGz!{voqEx*4eNpFUd)1vi92{FG+#1;{qO6LAE1mb_OPL3$`qj2=8GfU6E`7t)Ber*0qV9*v)VyaIFfs8l(<OS2U3AOBuy=HhKbQvglrrrAJ5ACd}MuB61KO;6^sh-H$O!qCW&dL~S!yj*Xj>9Gh9dn8p#HAFvw;xEw^Wf%ou}aNGa6le2~TNH=JWTiHOllg-y<H?3`>km~v@f|v?b0-=Ie_`}pujrgRUo=@bU0Tn;KQJ2;!4W+|xB__@gS&^*&gUAP*gV`3U%yacXP{E`b=AXn>53TV4#IHmS6*0H)XzOe7W8Xx^6q-Ak&iSS!yQi|bO{)7*y~IX5tCP;M%Fp15onBIjT)>X!VnAsi5h&fd94+leZ)1*547~xROLM%zTP=I#tL8+2x?}TraKq@mbnWe(n66_|N4c8jN4=$^UQ(1%`zK1B-d;OX4hipl1yATzxKY|wb9?_2|4@d5t?NNqobSx?_cmo6^&C0ohou#!O&X28cBmh0shxhQ<Y+<aRbys*kYBz_m1p)P`OBDZciu6VDF|XM1Aoh4GUx4QrmjP@`6ndRn=EZ@e!!)}0v)1$eBR7);-!b|rP{)>lX@lEfVZ|C#6XCScS+UfP)hQnN!#c@C@09Jd)dT8#m(H7MC7<i3sRoNM+wM}(1}Wc{J69~PJM6>@5LWOZ8}-u?j$0y)I1&A-1`U*JB31qHNrZkG2Nz=Gu$gVHOnh`q>4kwsLLihM5p=fgaa0If_Tuugkr`Q%UPn!wW<%+GwWCy6;KlLhK^?SZCW4aj<Vu9e%*cCB{#o(MD`SWF1g}qi&#1y$;Adsz%Cc0D*=2t7wH-|_n}96?}}-$?@=4o9wSBNhj|phM$N;7@Bga@KCCnJ7JHW;z#5$QOEAg++PwqXCpwuOI)PUdL~<tOJT<Le*GbbaL6zMK*J<~kiZ+0G+Epl%u*fa^c0zNgy3TZY3NBVjHa@RAj!g}V6x(N}>(<=k1!k0(R?MHeSDTnYb2N{UqV7sr02h)d`p1Cl1h{qeBQpCO%o@pU=xFwSH{-VH;h=zZa-!pKGP_bB-*&tl^3DAmpJe*uojo+M6DsM&!g&hrM_26tJf@Q7TxftQ3UC!oDdboMi+Aj=2OmCzZ6W<+PvMM5;Ck#-E3zh<D>4{nU<O-TAJ?(nq#w2Kq?}$F9DG*U#m4j<?CXg|Ojm$$BAC0^LbVJgQ^JKTgFn{8%S`I+q6*IbOgz-lKdiqGf3@34-&+e^>&0tFqc4Zr{!}y0B>MHME~Wf}{OQnjwj*6BXHt+fm^JF4vAy<3y1J|YTB~oJSP5uzJFt==8yfD)=};H`L=BmcP)Oe406@v26uA}>y3JQWr~r<siUU1`UmCS0)e~7qK`4+nzRKxEJJI8}1_zjbsSqGfrrI?1WVuqp#2b6VF@4*F0Zk-Xb}kSH2gn<^!|Z7wJe-&*MJPcSNmznmq9uBFu}DNoCLJG1s{<D!+Dz$7K;A=X1zH^BuC;bB{Z=>C?Je>;+=(j2=}Ucl;+F~kWe@?<gube(43FRH=4`o94HlJ25UEgg9QCk5i3ZSyHk%$~`O0lvtyHw<^Q<i<E9WcV%0<N922klvb}w?UM&_ec^`F4qVQlt{INpRq^UF-kcxAEEh!A`0LC?dQR>x%kW4Hbc5kPTZc<HY9PFD0&Gapu7n^Gs4WRgi!-<uxMn<Pl_-0w_D^5^D>v|{0C5gwwAp2Qw<t^6UU$~a=zKJuUPPR2_=*-mJ9Fu}UdekfnhAWz0tOM?3)J@(7jDzA|pNSCmUOge2>@4k%iz}UqYviNUMXc@w`_;w{v7tX>a_(X(ZeDoF`n9tQku|G+eShV|@oW@niZ&9juO{4x>V6(`!?Kqt6E&i1lCZgLcF>lCRIK$i1XrrZ7{c>0#0M86ExKPNFR?G$5=!@*nx)7y*{r07)LM#R8N+CNnl0fq+(s+PafNb74DF@&-!Fk+oQL_9p%oWOTsqTN6%q{Il+T34XsxV%6R-%-{((O;6r2?|d?z0(8)j*dCKWK~=IetgrYgoy0z>0mZFM|Dix1CWIj6VFPpc5WFD?%(nk}SD|&9W@~8m71BvN=3ywL?EMUBY+w9XDVHO8$~~H#0t5uAEfM)y(OOyWCLsUUHBp>_+O2dgVtNs_xMM(;Ns1w?w7(nHu%gc16v?&cLFNS#768rxO$}X_{8beMik-2U75}EX1~Fo&~)l9?n7hQS$ocK_4_b=n}-&VmWD_h&<wYkx4&c7I3YkgHm^7!n9Qmf~{TdGf{g_uuDh*o=}VVq|95}ndZ~Siq@~5-SnP7h-^T$k5>MPf&4*-43*#fbdO=doPn?C&3f8AiMtCE5T4uqoCE#Ec^!!c_g#><eXW9ehbjP?(cCFZPN#8X(=!<Zw(TMzM_P%0_X*+7-0%B&Z<O?dSw3f<vD)A0XutLoRc9-KG9X3p4I>q^lpEuQH#mMMy{^-Rn?i7wlO^^8&6g4RL{w;fF)?oynRevn=jl^9(-P$~<B17e=`pThH{*3LOMw@5fv)Cm!yJ)L?VGbE?9K3cRU33O<2fEn@*0g-<SCZS<Iwt9LojZzvV;_bZ^N#=5htL(W+2UE9f`-HhDUMkw#oG68gFn=hE!d=N)fI)Enl22E}Vc8l>-lo^y`iwP_s7RA$O3`1cf@3&zlRN*m%7lPj4w$t%EppNl#rs8Z!63O_qOPx;2b=ca)ltZy;mPQy*f2vp^F@QgP9wU9fs?h?k7w2bqgF>VCI-3<|Sr9s~TlCP3*Sy|klTR(j(NCzz$k@}yG$#AaDM_RMp;dW*MpGqcyeRNy(|&xm%|LX9qCu2z%xJ77;*7?iW4N^5eBkTgTs{Xe;sCk#|g<qcfTYZ51k@&Yv3X%g<bmBmcOUlktRb&9w-%AuV;PB3|>D8e;c;J571EaA`7)QVi~%;jvejaUX0fCrj-#&;`KFvogaN$d5_Hri>9(7q9}%wbkj5ZJ0U*IV9d@iI-<e**lYC1!OktDqd~o!|D=FzM85-d6<liFMEq>N7SB^$+u;d4t79k|mV706q^#&|<`1t5}4`m-krnS!X<~unBNUSBucBwzfeMsj3Js`{q21#F;G;>-mfFth)k2^8ljvT78^O>`{`~JtK0{szsCKNVo#EBjVbA6Wfj-Bcj9KY>8RBvWDQPA`pVcJyuM^-AkCn&M5z>E>6cOUh-T`Q}{*wcPX?+u>oFBkW5{xy}q}!<tug|x(S|4x~2Ib!}SxuhTC^-TFlU#mtOr5cBF+6|1cVWl-S4&J^XUg{rJ-vTxZj65)tE-uCkZBE9jT}Yp>E$nc8>6_lu&H|A?6NC!+EE#AG=rv3{yOLDoi$&X!#Fu$O0nHYplhL#ep$inFTMf@>Ios}BrzdWl`axk`Bn{IKVg@_EC9IpgOwDX76+>3w$gl-HAD6&sOS4*wdzH$Ww>3<ng+yqM}|5{zus1<RO!391ehDkF;akTUl_lXz3^VyUqtz&k^^pUe=#XpR9*pW<Uct4CeKFi0Wo)kQVsi0`sS0bUPyCaL5M86B<=m0pfvuo4W`?J%e!K*_2u%Ly^p6-#Ny)Ht<pLSpsJPLP>tJHeE7g5;>YGwcHtS6%6$jh~+2k8y{{k4b$ECyc)ntTF}JkWm2jLTBDI;ZL3PKE&TkX`kq%yIvien?V!@Z4>&?5J(vDU$5QFaX~@|TB)Ig*x+guJRhkykIwlysaTC3_OdwU=z4)OxCJH2^kHSZv@If&DxJh<aEWz!PXncQ;t~|SfC!%QH`$;8TbNV~aE~SD3_R0xj0E--OdEoe!`Z)%bMgC9(&OrA5RZMofM#ot07F8SXQ^6G&u&)5ra?O>$Dj9scL;|30W^*l8+Q<(H%ryz&=MWj2_PwHzP4#B{vR1h<Ur$L_ai;n^2xE>HHkC@F8Qok{5|}?St{X0T3KwbLBLcW%!n>Lq-VT`jin_hOTU5+`?;?=Sz#IHl_O1zp?SoakbDx4s+S!zvc!76MX7)t?hD-l+%uYL=_k+k&5Cj|X3G$#d)_PKg<UjdkeOd+_2bhO_tfEg*fUJN@#J~`iSso#G>;||(0QeSJY~T<vyOYv=m2oFm;O3IgSKq=U(jhg_1mkli^`skR%PIxkOKRalp`3$ZiD;`6-^lyTgp7g%zVUQPhJOnL~}`V9N<X8jbS<Gn316w=L3+wV3u>_OpMJd8fYMZ!x}E<@m63Cu#ilkV|6!}NYy(5SahjD)2P>L^yGsFzzq8V3N>e^JEw+!-vze)$GfJ>E~!v40LWI7yZDlKa4;52q+QADC%Lc@ALxn~et<d8w;kCP;WaOipP3bxt${kDA2Gm-a5mPa0>n0TR@7C2Lw=@1&Lj9#zYmT2^poJljvsqCNf}HEg+NDMw(&_LP%3=!F;n|HX7(P10q2VfMpDoVxR};zg;f*$KS!k|o?Z6sU|}~*2bRYmZkx-G%+e{DX(CJP;m-;^9(geXE7YWs_UOB3og#0~sG9*z%S*#7bR$2Ef_7>j*<U|Up*{#qNh9A;F$`1G%APpbSle*t<)CA#&v3a8PNuUaH3?i$E2dh&Yv;sD%i!!Bwp$4P1EaFhm8Z8ObSWfc5w6oIPtu8crD>(;FJfr{aiw_S5*_SVt5(*6D<~a3V9iVa%Weow1Q<)Ibj^*AveCtMZiDm64j5w+AuYp6PCW9w$qT&gMyO?wNSc;c$0z!1xp?~lB|MrXMU;S376+5yGJW!JPZAzwwEyVmiM&qKu)K?}q(~jJ;yAzLY)?BfyGA}{DmY}_A%{?}OHXdOL(EB&-=y8lU;~6%e2j<6OYyhh(MeaObY!x1SE`|s{nVpS@$$KRoN;w$i#~&_`e~tSeOqY=XL3443Uoqg*CEE$yGymrd<O05X}S<jwqdTrnJ0uFfUjaY`)JT|z3q;FE6A$;v3Jyu<qnH#Ds!Rtb_O_S4CAQtbQ&8J53tx`1-a%f0z56U`sb3}EZm~yC(e-+c-PcqTQrD~l57Kr$JUunM!Ibx=2KeM6CD}KW|Z}F-JP0RKD)*)d{R8&Y2Z3)7(E5{7y`2@+l#yiffcU+w>tKJKpH=_4kKtnG^Hhag_NO_MCA~B>WGlM{qZg`1DY`HH{XQa8wcEh69~%%YDCUv^LSNMb3PddZ`6CjEQ9Z!`?fLnuz31zPwK)2KeN^Ba!M0oPcz+RfmstIR&`NiBG=u_#F`~^G(SpyWJAyxMOEXUlLm&`;fhWP!x;G+8)RzPON-Vo?I&+^m?{!ISJ`wgftcgADVR~pv1SKQe#2bKtj|=?#@Cbgw#}iy61lF>et2kJ=uF6r{rLynK`d_+BVy}H;JX432#Ld1T95)vo-$u>h&lD23JvDU9Ygw{<3VFBd#r0icj#y-$K9EbgG?vi6dUeVqv&|f&2w(2fGP;PY<+=WGvqYNVnu7mInI#ZtiN;GT>hNF$IK(f#*bq4u-QYXyz~c(n%p0<Ny~1XWTY^#D&-N6HCOJ1C;G!$$(o<5>1z94;H_#3P7tT5)?MX$Cg*RaxBe0v<lWY6zf}*8-fLHsJjflc=D#1LyfE{QSXvNa*m`jnYeCmwC=@x$<l0Dgz*nP2yc^d8FOEK*M%F`lP)hQ>DXhJ?fKhb%hqXSg93%icg501faFOi<JzZ`=IOZClAU8Lk>lcLXznCX6et4C0@CIJSdsn{FvF?|a$vxmCq3To?fVz@^@JF{KvpEWfoqS6;mW_$<%{S(0P)aAHWR42Zot;+(%)blKbc<o3DUW@oXAXQ5)aLCoGZgj(2Y!!c=nm|nsg$Zb?IfQ1{2~MbJL9t>FEC|^|NPyuA+8gzjne~A2KG9bT0}#|9#N{>1bQvNmle)V>)UQZT%mTmF_EW&v3J(%Wsh!c{M<6m>Rv~S9H)90AA@0OAn?i8&_GNWJC6V|6qQ#?7UletD7m9$CH=v)jyEWO`iFx$r^+v#nY!9=i|Jw!|DFWeOA>)VFi0Vg6ib!?@?JS0%OXS-g||~%)bcy0+EjhW@*wz#(H8yOi*hC1^*vgJOj`HT;XMcXjBAH!dRV(4CtQ0uAsdu#I|BrWjxNl4-U>X5yF(f(SuF7G=k8@)Mc|M}@Q&4xkK!ZKT9xbB75*{Ny44_(8h1NKA2fOLL&Sni9@q#>2hvgE)ZhwFm`+4cpCfmmjo>^xMr#DAYq2Il=z540mk?s;Y6f!%5Zhl6U|NNj3pM1mSSN69T0%j(1o=`pqP}T)0K-;5CWAFc%V7EG-GbF2D-qRtvrJy92VJ{OdHOVV*jK5jht<X?LSW{6x}WcEoQrt{&GRLXl;M^!c;9I)Mu6kFuq!A&6vcTg?$LxutWFcNe7u@&h8w1-ft6=ISTbxK3N%1jV4~WF`vo5FBhLZRK+rj|tDXqEW8*nw|3*lsDl5rtxg=zP$e<A%*s?(ow-*TiW{^<vnq(90@#E%DKJ6E4?dB<$ke~*vI6QMT0G*ICLAb{}x8a;p7W?ulr!<|G>?&Pv^6);|{q*H0ErV2H@=O-;hI(kP3Ee?5BtPRZ49wVt2e4GwznPgoV8C#&G33brFgOtK-LBy^NUG<iB`dsCg~qt(_UWb+4VYKbFMS$Mnt0tlGuRjRivu9Rhe-}NwM(WUo<znAxS8BPW^BS;|Cur}nKoGd!3#d1`0PlUVGB6}cL({M%$oE-!eb}Q9~71`it?fb4)*r}Z^5MwaS^GG4f8x2W{k*_(Jk5Vt1-1@lY*WH-#f78%CA4<W7}=Q0;MsfttoE{xK1s(H#SCp8$CYS;tl1fp?H-_NC)*`DiO4=um$Qgr0qGY+SrMW_dUEW7{aF&H_u`(>FEO~V%8HnVUx5Ql(A{fC?$v^<!NO)lIig6nEm)V>L(=pzi1N9(0vTfhKm6%&XiMQK^l$&nEas?i&vr3HV-Uu@|)RNm$?W>uz3q<XDi}{{rHgjeKY;c*#KCiV*{H28WMw+H}Be9&Nr=3JI!%?i^sI|)d@2ET(8tF%eiWWrC~^^)XKq$uuphA3!VWQR5T6<y!Y2D#l?`z37ajny<WPPHKtn0dQr}Ff6S2%$)Iz4>?L<aWTZf`i0KZ^mbOI0J*IRDY(TSQzNS@LDV>062$kE3cCMIaWNe9^+IqB~8g8l27#m4JRYwNu_}<0dVHfc>r&A6Wg(rr{fKyzZQTX7z#hWvx8q^G%X5^dO-nyq!1<`XdidI=NuB4<=J#`Wuv=?fY4e9&z+h+TBIHfqydTs<L@GT}7iCY(MB~;FIzivcG*4cs&Fy4Vrx+_-s*b1%VNSL&**3_2CVVhlUphxu+7P>1ItXz|O@`Z?!xweGE5J?5nz2UTj4<AQg<G>G~tMIqZwVQ5ut5#JLr{y@rrFy5R2?u*uSvaM8v_9FE59>9aK<(;{=R*iPH-|*;8uMNPyBZ*iO-Qs$d~UA~+^6~rpW|%K;+$qfCU#|h?AttDGq&V+V*3z+pf10MhFfdVVqc4O>&l)~>O_TDfG940HUuG`-hg_jTM<<lqd{$kDS2`bc;oVi*VJgG7bn!)%JWXQWVoCq1)6-*%wHbMtj;rMMr9^BB2CTM;_DKghJ}Y(X1y-hc$5Sk)FbawemAsoUOY{T#YKfk4YS>~^*jV{09K;qE8Xb6+-UsT18}5?I4TybJ+<LxrZ;~_a63~iX*70h&abw+nlW!^XCTd({5AonHl@3^Fv}mXONn~_=^Cukvog<1x#kg#41o}dwZ#F4+7yY`>yiv`m1?HvjB8*N=ht-tvYtUCwkmXQn7|lU%PTR|4pGpkGynbdyM=rB7Fby=DCkQxI0WD_-r<wL#gtAL7BN`41$`3|+$+wDor=A$cOG2|kIk@2u+(zdKc~i7!X~<`-9SoF))h3zXf3-hg-i{0mu2Nrzl(2+4_mbx=dhHow9kkj0q9T-%X!R6RzyaC18sy}Qn^K?l%<JxRNpS3zz=%`E%Gav__U8v2EVwzqEt>AAJWDUsBlgK#7r=G>mJHpHt8wU45WoO5MSW}`s5X=QwPNSi0dL(oln9%t(3mE4DoU@u!TrKmySGA8tH)TV#_~k-yPJ)2%-m4wLa1kZ0B>7FpRt17wdtL_qh)ERmll_@n(5yIl0r&PE*FJX;iv|7`vOUu_d^<sIO?EprDUYb^seWv0}+SfuGiNE0F8ruk?Dui$6-P^(0p{xF1n`+o9vDtguA0M4kwUkw2=q+nWen8#M06I_uT9lkb&lBW27u=%C&%1?|<4Dg~YH$6Pc4XY*l}HFr#WZWXDjgJP@N#bkRPvi2gUeHdv5DWE8V5`o4>IWKo?YDbPw0M_&?@74j_)!llACp+~dq6CqJJ>^7>z0Nt=w72r|qTy`4GIbG`&V%0XIQDm$SF**F;Gy0yhbX5dJbK($!$?P8H1TSXC4L~>%i5ersOGz(Y_iibR(f(BtGgj;%#QK%=xrxFgdq8Fa~j?*t^>GSAM?gf+G;nKvJ7ClF9@cyv4~Q)fp$bddUE<5F#+GnqqQ{ESl`~g$=$p>(vEzS2$qG%<1vki|G#Sg&i(|j61%e3q1C1PMR6@bFe_~hiXqb5YDfsdfQcbYsr|1{xEtIaUb|R_rt@@WPXBtWAm4VJ3qL3LS$k9}r!vvDay%dVHQE3T^laJ&D0dL(t)5NVO6mG=5%ux_FwOaF)%iZiO%I}uI_If#bY{Cg*va6wR~}oiv4i{^+Blr+0jZ9RlwyYd>o->4XuqHB%ExduG1H==^h$(siW+*lH3~IwAh|e<fm74rHTq@_nKNDOaHP;-cLD`ka`Gb#OwT0aN^#$9Bod*`CV&U=p+%?0g9CcbR^I7hkg3KPqW{KG@G#7f&E^1|OTH5twGI9zZ-QLc(zx6MR=6Os*Q{*yeRcE-yAN8YfJjcnKJGlWnZ|m1K}?eTs*|Q*;`Mr&`4skLsnv`Bkwl{m&KHenEYLFn=oVo`vAoMnl1BUP+Cb(ljF}de4oI+iN=Wg14S*$n#((?ZSDA&)%TnmW%NCRQ4;3slyTr$bwsdDGb5`JVhwm{Yxfrq<lb0pk^A=|qH1RnD=RdziK98BS%*44=Rf_K2StvD9K+~Fuv+H{rW(<nC^wyk<#o*B3FXe2M#^s-UA`x}_V9yqz_<GMq23v?GbGR1Wg*;=tEd}T9w~CfsXIW#XqJFdrNtDgIBUShsc4Zt9lwq~(A>R)UZsl0OPl_H4GUV~`AmlM-N9shNB5HRGMb1)#b>gQZnUy%-#sHY#(dPFaAx9jvM$xRu_i2$G6AG#e)j?=f^?mvBNGnI<;0v8E|3$kMEt`O~Qv~M?AR@EUl|bMNDz6<-fmEuZXbndMB)H~z>MRp6rZCi^n?V$qYn1mExzB0AbWhU5A;(4G2kG%=u2~UGrvI8QYAJtxyJ_Hy+ICTsaEL0)kCWlC7>7FkBt+H8p&9LC_d30jB}unuD0p%Yi_=$dIxVoP2yswFmnBkManWTx&2bl9;7}0-?bAt@HAEin)ot8Ehr4yA^+fvc*2tVZQGSJ@k6=s(P*CITWY@ksCKIJu?WdBkIY^{L{R4@QP|T9{%-hQU$GVJg26iZtfV%q(HbAms@9EAWSEH{UXuRw(X$@m{c`kys!6I3nQ~)T6{F1QYfsSrx4FZ4ie%4M>$*1TQihnadMPBbi5wZeFHI?UP{<I1$Su@r%)ewIDwG*HUpa_azNqET3p1(SFUig=Rs~OGbc8N~`0$0@2GmOFil|)47KkWJU8GXUQiW!wj?X>Q+Xj!+x^+ZgHoYKJPSWD?k^7Ww;r2#T<EKA(`*fm1Y{$@{N2g-TK(FlY*EFWjshb?ltZ_0<pLB1roj^D!zY&ec8^S;G9c*oFD&>Zm`XF0$c{ySELI#0b2p#k=v6doyiYSdc2DiY^o9@QyaoGaA)G>UkYN_Qu<j-~kE@F^H)%{eHt4nm`Xm%<LuWaidd61T^S3sl(?O&*6tL7Mx>uCp<Tf+3ZwPwDuotje(J@~Vevn?}VRD5j_#!#}@;soA@~ss#pD{Xl1ri_8zzuT)NO3vyMej0x4rF<1?;TaAkdqB1JWZ*tcFqGNxoz}x0zn|~Nom_?H2x?f7&I8)TR`0tYFVW@w8bh~h{G7o6f1DjCiEAN+3f0BWCbz<%Yf<}03kQ;{P7y`4rO1XN3whXa*qwQXsR1Mt`0XxC-_K+fi$HrHxAHr*{F`aaR)3)QWx~;Cs$Hz`prfn4I@a+CaFP|co6h~pAsx7lLp{;hZHA4NU#*c}0?ywfaEqbX9mx!&}&Dd!>dl}2D*UfDvKhbmYq7Fde_*QiigmR#^+KXvv?=N;PETihh^(<!$>|x7$?qqm6^+GkW2j)s<Z!%EKGGG+U=3rf5t-{u{^U>8&WXe2QQG5vAO28cQPl=i1762G5>J0Dv@zX0_O3L@RSAllZgMu>dZ~N|`2?v2<{{`3-a2eV{aCkyx1Hl$O#k_sLbzMM5H0D_U1K6DHBTCeTJ#z}NinL?marlZ?*t7~3a=I%vSQ$t`udqP&bhW}ED-q@)sKM`#Lm>tAa4^CC$eLn8d}KSioa?2~TU4@N<6F;+vu9>QnUrmrp?OVJD?7-JT*Ea#6&%L$KTSSo?i-IgDwPb0Fg9trr<9C0;dw^N#!zSJ&!Z5;;lMx_`{X|78V9kHPn;(X9yXI@)<DE06X0JDqa(91CFLJ|k;lMKs&)kG9{CGHm>tefg0Bp15E@+JH)B$5U`%dN!`}n$i+s~%#TVF)z0Fl9$FX~Gk(G-(4$B1=Mnny=jcn0trmI<8_!4-`Fgh0*RE7%bW?ON%1kwssJ#XMDk&?Yh{HZEexQZ6vZ45?2iT=zMY9Vux_n<Z)P~qV&&@dCsw{%vo*TZ0dt{|1Cx-}Q`&cyt-W4M|)*BsywM@;3)<m|Yc#yVkKE>dxgex1EMfTqB2A2D>Pv&uMFpmLqJLsGAq#B7bj{Qzvxw2B^I&uvB^7qRhF9E;F~;Q5+YFpY<tA*CfTu@86mllBgNk+ubwSfFilAgBEYL2L{wkF0(Jy3>N?Rsz66D0AGqAvJ_gVJ+&!W17Ehnx<sN<r>~DgNh`Jxg5J~&Q9Qsk(xSPhq{GOs*kPv<`=4=v%%uQ(c(sUgr4RLS{+CZYbxcQTa!~(NFIq{P1ul1=<1A8ANyuZA<Wp*&J52M!<sA9GEzIqUb$5Q_J2du2&*M|Cz~tziQRmE@^^v3H;g1CZJ{*sco=k_Qp837_7-B^JIG*!$v3p_->IiOyC53@s^4&Z(>t#J0AN~7=}LH+po0pj%uzYCWbRT^L82aX%<dPO;~_egfUM$7ENO*UoZ~X9d}#yZDE5vi`D<1qLttFzfwY^_*}${gkbaT+Wl`K<xWS!l8mEz}Jaa13bhm?QE2s7mwFS*a#>rGbW?xiZ5O^4C1%?*AV~nKyMSmGIthGK509KA-O!y$}gD{Lb1SM0SC1}fpC^U34$5Ub+0T#07ypQZQ+SdB$(0A)*K!pza`FbkhSy>|7;e0fv{$d=iHp2k^M~gX@hDTPbAKyDww(#3ZH49%QA~>+-Gfu}V4r>GmfOYHvReLs^c{b#yC*Vbv)%kzXw(<9gk%9y-v(5VtRMnQ@KE)+tZPP{PbN}&Zd_u$l=kLt^XfiJD^mUGLN$Tpp{5;(T7L%<(Gq0ZCB1yIS);O|<;d6w9*^%kywzh?5Huu^MkJ)Vr(_o3Cpqw5R?s-*zB-c}U=+(K*uKPteW)IIxb1;j)o3>?guZ6mn`4cc8x4kJ`V0AQ_wtK8*+ElD=Vh~8k%aO#1z={9PnIcnC48?-zKdnu;j>hvg8M_87?;D}jg@UWr779MO^$KvYEp94~7XxWby-vP|l6X1COaT;dfxq*GFHnp${>O&tAc&MLyTzctYfQ9_Xr0-9eH%8R3owfAAueXj`0#j46qxH0oNcP4&$`G-hEnN-6@)*#$>kJGPML&HNq?;lrye|L23nhB08kG2zy@?mAC*gmCrADCSly$_#T^PxU<;_cgO!$(RH{371pRS_pcM15d_KekH7IA-540Mtcz6uoWeaxyjJMelweY5Iw^^e0CyES^OB1{j_47PuWJWIE)1NC9j|48KiM^zH3s-5#?)=r`K4+w|e|=V>+0wdwk&L=X^wYp4-I{(wo5Hvd$=8zhJcRnqu|w;9)!}YqQ_Cqr=>Yrbfr{G}YodD>H7~#_LMBz}k;*<{a2+Ttw~9oNMg>QUo^Kx~3mpqMw59A8Q8UGB)?o~=)-sH8jjD=ndVDL2A*ARAFmK7Cu}G4G>emg)^tTTAWy8SKw5Kg>VEsJ+0)OP}vyrX#Tc_4mfrjSJp<B{&yv!wIOu3P;5C0her5R12P;WSAQ={8e5_8lI5_m<wfl`vAQ~(>ap8~4y_b-Dr^n9{0>U{$KqjVYCS4EalX2W|f!lZ!qY#H^L4e#HW1=_jTGB1G%0leTN9L!(ULjS3T1Kh7)rrzp&^XdBxmsTgUAmUcqg(q);ytlt<I;*HpZdnhqB(%5{dCfX(AP0J!cC`l661>Fe>c%~in~*DgV8DikhfAsVx0)cJYOLnOE4Ewmyg^=rSN(9nQxY%SHt^sVw}DsG=Wbb3OX>wBtu9QCl%gOc&Ix0q_`B_OoVo446gMPXFk0(!5ZXPkIC8LJGh^M}61n9CUqBxs{-Dyf3Kjyv102leYQ#MqqF5Hh1EAk1SP^U;ffSvLPp|+Ved2I{Mu7%0ia*dC3@1u_es53LCkSRFDV3xL?;yVW9trRtE2=Q0!22H{-IsHhaEega*(@&Q-q<r#k~$V*cNHi8rw{^44e?i2T)W?lL?k>*_Hs=76YdO-;)?Yv)VA~@sp8DdNk>GjafQdS6HP1^QtYFyJF$DVx4VS~Og-H>AYqRm7-f_qKs7czMN}iziEeNPZgk0>i)%<$UAA+&RemLeGIOQ2xBpM)Fm#k+7)+nd+#LfKM&gCg)1o`7h@mD>Nv_(=8kgU2dD>dzd=V$_0wiA8f}78(SqNOVDGL+8N~9??`^vmS-UcW+YmsxQgXlpZ0Evj}=K>(wM#6d0x;=n&HWN_8Ie_4uOt7=Xj9<)HW}ubWil3sqZT*8Llh>N~0KjNf)3*hFKHv?5B_Ieat#`0_ZZZ-wN*Bj*z#kde+6*mdvYPdEpg)LOAj<L?^Fnq5*<YR^8j0gGKjW6KqSku+in$nOO%Ho6P+DxbIUa$?=Ou?zXmAvPo2R3?_B_3iZuw^DhLb|!VHOZDK|<kmL2gt|8qcO&6&1@}0Eg8bcxzwQ(jj{B$?{M<(Mf_>hK^sQU*8ezfk{y{kT=Jc5_Y8f8yr!a3ZR0Cchj6E$Wud(rqk3Dh&lECw?Bk>)3I^+Y?ce#y~b<@$;Scz*?gdA#rg3BCqH5NB(g|pLl}_&#BbSAi<JB<$fBmxsu4L-ph2bS&Mksu2`x=HVaqwd@oPfBuqHj*5hQv!I=jvuU8S5b`?Lt{+Ov_fV9^`@LTs}ZKFIqIB7o*mInZb6M0B9Mq<qVydbG>J07`X81w#!+coVjm3UGVUQ1tOLKxbIK`P-?~0R@OjlGjXA!F-^<by+<8qhb$JW!`~NGpu_!&<Y`ELNN`GHg>5~%SGP;4E(+u7*NAP!;d2{(nw5WIHYrWEK$ZUL+k-&PCF7slsHj4Kom${6#f4~DH18VoKW@ag|v2xZxm1yBb1=A3ii1mF=;qeu@~Vm1!JtKC_#@E<UR=uRCo4)9&v_{u}Gk~V0!6f?jn5tLM+}Gr;Wb1!kfd`1RP}pG)keP5TU{+PKkdU0VCxP1@Jw1o4MtA;~oXiLPBN<2o*F0%<29`FXSQ7?vhjW;Z|8lb=O2x(pay~`ao!c2^)Unj?K$fFNO!sqN*#5hf%8>OJcDP!PQb>MoM5^w1$@WE1$=JA2>X^eG(mE6RkB`$wIOQ5Bx$NB=2C!5sj@3s4dpJP_>XN5{mAgfLrALpj2?B5ucMR4wyTEc4y3YYp06LTGPJP8EC2ucGM6oO)RD)Y(zAz5ZMj^A;$^N<2(gNJAVw<o?$%O2r?zWT&!X~x+tv>;VgJ$BL$}4Ei^4WKNZ2#s>&1NRkclMylxJAU!@YQ8pkt%f?m$V><<L1dVaCL0)JE`7Zp%n1=mI?GjNuxtOlq~VR6T@Yq>{onN&rCK!rTvkY;(n<pqd~@J~8WBV#op0#7joXEU?q>jCcF#~sieElfkiKUoUvqn2npJ`m(LqJS^6X~<wqf|I$1tjkK=&y=vmd|NuaM)Fg<rb-j7cqe5I%TOY+;B<2?#ki#0NeSPNKr@erQ5<K)+Q9hyV*Gbnix&__9oPq|J*gxUmXWP=wuh|C=W`chcBte?93H9WrHlNI01$dODg%K6pQxaqxD3U$ycQi_<UB7-Wu)pn#I6pEEqw4{H9DumvyuaQAlLaQ?k8c#(xK!uyQUP&a54v7cEg37g<ZU|3l8PI|1bfKD*a*|4xiNzM2oo%<9|Lff?gX39qnwicN;kpdt{}ontW9?SC#WH<00i<ny2(RAnFxESfjQUIEj{WaGxR2BE35^UAvS+RuI1HL?cC_e6GNFTz_^vAU$;Fz`W>Zd+`N42sE;v5>kcRIq%#$-3@B9c7F6ys_yjU2cIMr`A$ix)K?Ii%J~BFGotNvKIK?wLnINc16{@55xBtnB*4g4%q(3T#QM+3_B+_P`g<!X0#_4lpbwI4mT+X;xtxQlTqjXU(r-|N+B#f@{n_Pok4YIh4Py9IA-R~15(jtZ<m=tb(gF#e$llupEeoa*6O#6E+h{9V0XRQ{XoAbB3_(CkzK8LRhpVDl0Co3BPhnK$MruoWz`?WKAjc2Z4+#NfbDGyHjNoEQV3k`nBlh$Y)McrN*ikACZB0*QhnF7?i;{n0?(>fuA2f2!`6}RG*Y@A*Ck0%_#T+Uvw>!btySL<=@6xe#<4WTdl|+W<0C?V{DKRdgg{@hZ^VuIxfD%7=PXymA45a@7mkwJvUQOu*W;VH;Aspwy83p$EB@+yx{!rZQAZv^+<1T5Fs(NA0EA^(?n$-CL&W&#i{PZtmP`!zocUW@%0Hwols1`!1;`bvI2VHJrPS+whb7nbmj{d!i3TVY>1NPsb@9l?HL^-cILZLZI47lJCaFv`DwqSE@7QWq#1hnoK9`;7-##Y?uKl$;I_k967#yuWtD=(l27{Li-&C))3+dK-3R{$AX<Z`=sIL2SeJCz^Ep{PFN0alaV0uqw>i{`~-H!9<-=f*U?>;`~J2!&Ijds^N?iK=_nBiAKntDVHhp(KiqYs-Xf!2n2PQX~G8lLkO%HHnw#W5Y^6ABp6ELIbw)ThvI<u0_c0`yc0o@Ivb#PYFCZ5gLlve!)MfWv9%xS7(j)pP%?Z^_6Q7gZ4#drnunF{ma%;UqU0<C%A0@XkAuakbheyVeY_t!H_g!9(wMAlQVals~7oquGbS#CXO6Z)PP0y;k;p|xPE=C8a+492wVI%#pVtZ8&eL|63-`>u0G)_5OCYM(PCqA+7;cJ(gL`AGJLdW^ldpPcK^o-1PgqOxO-a6XRBPrz~e5fzakRyfBqr}AyUKSz|9*CPp#q@-USMsOc)ML)J57>h_L1*fi@05D*VZNTHI?|z&LV+Mm7el2^%BNkpSgHm1VYvY)Mo#a%lIe_KKh&vVoRVN6TI3d5tR+Xg!z0JgL0*V)%>78O?6+_6zaM>xQ0%xl+}iWTDe-9SEM>>@{C6SO=88DM}!VHc1P@ERUG0dtFF%bKt;<)FpO1`sr+L>O60gJzl_?;aD-ScQ6uDkd4KwU`W2<#~^G>?+<i$x4i#{2?gKGY;`!A#?Qt=EOC3$4-}zvkGwKAS~qnn=YxkwV^tA;A7Ezf9>D%r3l`>M`o#ND`?cpI4ohk*#j=P_-SWa(F@#Tv$nkuHW_+PE2d8pPYA|s9jTY&B1mKJf1joLyB`{*K?^XP7pczs+zVr^X$DroBv&?%i0>CKo4%o90x|Akz7b*}mzw(-i#0RG3?W^yv(zcI649&0LB7|8fWOd!hhRN()cqfqxM`NXOuF1jgMV0qpJv3oi?ZPV^MIAvGnt{!_%5q3Bv>k$Fc^Abzo}nCos}EJ6tHA~wCWGd8seU$HBXzz)u<ItE&57tnnMHg~G_MS45c8AyqGt^NS^MhL`hoi6@2kkgju>j(39sraYED7blq8Sat~IxuZ!)>A0<Vt}1t%Y9WGILAYtsotr0f3~V+DK*eL5_-Th`{&`A_LmtK2uRNzM{TX8mdh35|^MVf!+Qy2_NbxGCL5S~}p-lToFQEpc?dx=vSc-#EU-)HW|tB{$=TI=&a5;qOKiR<o*_961`YMm-yt`qWYBhovA76bZkJ!5UzzklVvVR<8bheql8=Hyfoatf#+0BPlL%pqW)e)x}WhI?iSgGEcBEe;qCnw1Pzr7g#kBoD(aWjC)-O`&I~Pv8|?Fvl-Ei<4F#+qhP{kl#9H5-{sZ^uJ7HT;Crwfr6=C48G`~-%1^_#&ToqPp4d`7B=d1hNVi03%qW2S*HU&Qhi5a@2uAN#A%53cod$*pf8wIXmXp3P)X|4japaQ0(lGQ^2*|mh62-RIhmX7E)Q@AH;6-FGXd`!s0czVg9v%QEuje-%##!;X5@96XyUf?I#OG=`II5gz^8if@{-i%yI#CIdu<C8#Cn;x)E7;9S;kpu#@1T?YNWH?Mbf*>mBonmeKlMV}T%*hklVS?fn68}_nl|#PlWt;tijK8fV&Nn<qJ0u-*CWouu#)Mg@cp}aqaIu<^D@UHJ#uY;4Q@9_c;l`uSBOqER;ve{k-tIsb;*=MP(pQ4R44@{OgCx5Q58U~pUi)BE53{iDiP3%C^O~|GQ+HcXx}#SF9pL^t1lJ&?=)#(#_Khnl~8$eVBlV}s`VWM)Y_{6dBU9mBWJKdQes`om39$zX*bRK;fb*xDjZ17WR26dX4&~4a{HEvYLF@$Ow-zYg^G(Jl&|D%QOd*7Qczk0ZhkRiqj7@Jf!Tn%M6D^cvq5hI8jIW8+5(X3I+Qpzi9qx^Iwx&Yoy7cc(uK`i+m3Lx#iL6h1H%=+m#M%#e1CPk;lMPE3XPNaR(R(LvOc8H>Yf8YlWCjCLsc8K(;mk{NExQ5JBme^;6B&GAYZ*!Fn$ew;zaz}6Vl`=LTgfq0<Ug>Y0MsYuCDPxLTQDa8*gd-M;Zd?H^s$&X}g!~)bbPo_C?TG2EPh7$#%n3z5GF_jG&WPxp)ygm~-Oji2>osfU>ywuHlKnD9Zm&urr(tT}79I1sw)_4XXs_3u{B{m>3iLZ4-QH>qg=8)?9Op?U<~&k|r-nL1ek%==}o)z`-!mf!JcpXk4r;ay(L=seBT!nrf2;bec~PJYr<*C-gwnl9)_S<KSC^(`M&rtmCxO#z%<G;H*;US8#=K>CUvNkNp%WIu;wxg!YiR;@xRX#V?-ZLM0MQNM*{pJe(~|5zLV-2Am|i|NJ8ayk`-#2N6b{sKCJ*@*bpDObk4&c)4Cer8lRxG88YTkQ^1^mk_ysh4I$z=|=@ewPYhz5~k+Hg^a-FFxMz&c%XR+hlNKv(H#%dAG~{5SCSoU+J*#=JC1iH6W{3N|I`u`Ay+=x4pL-efy|^nXNKcGw>#jIj!a)-P#NqN%ZzY>b6oDEI(N~lLpTnai8?L>aPyvb8fQ4>J-sQNR0Ol#uCq?*cAN4IefHqr9Cw@QWkufv6XYMaNospurpm-5WO<n8n6b03Fiy#9okzpgfAuZt^DmsZuAqm?a^r6p1<3bSrYegCI%?#PM66YUF8M4pbD6RtGXAI6j60nMj+_Y0(<ggoq3B#3qn2^(jhQiuoH>~Imo-i!SE(#PH0Oo8zLyrdCCdL+m-dL8*I%9HxPL)WyOl4XRhDf4pExhg0hdoU;?y&O&w5O%ojZNHU2vfKjMYmOroCsiYC(GiGN_e%0pbn>jRPHN9R`TAVphT_7)BwK;_6JMM))R0Mmh|}@?YDvG|?t&ToJ8N#gX~eW;_&-5aG*mB+gb?ocJk3^f$I!PRPC_GG-`m3ERF#lXFyMDe^PEhPda`{~}>zTfe#F^R(c8$ZFH_=&pcF<FP*thELle<~nY>sc{Eajun2!?R<8(C6-t56yUz)a*Cr;4;qy#trbo)rr+%ZaKQypJBd1O@O-aFw&PB-fN{b8UlZvQswIxess_O0P7tdFOZT!w5;-IYlZ9Kemf^JulGo&OQ*$Ey{p*)wI7NA+R<XqITM8j+rSI2PMTjYvHBoQ0xg=J0PBBKy7Qv@Zb7$NkTTUw`_a6n-)~_>z_tQ_?uRV~H_@n5mfB|1C3h4AWwCNDyJ{j>fnfW#qw9&0JohB_Uj&MK|qE1!sXqgFrp~sUff&Dp5Kb1Xb^l_e8HI%w|a&BD+3i%tzqVYA-H2;ZEB6DMTffL%wVordfM(?`SaTVS?-(6bd2n24d*2`W8qoVXFJ8yYD|LnIv%7IJo)!u>AJ!Tw!hhhrJ6|8Tr=;gDUatd-&h(ROI(tCl|D!&58#w2kg;14knlik6<BdYQhvhyS3`YL0ssJz|yJw;KGcY^eMU5T%ay15kB@l{s;*+$2<Y+`I5^Nz5HB?w0qJJicrXf!nz{uMv;4rUmK38S;WOBprEl{D1^6cO}Dc%Krv1+MdBk{U1MGRN!kj=Wk_%6ubHh$;Rr?~DJyJs}qv4|mn}A14@t4ktpfR%9CI<Vd9V?rEn0Cy<i-_DjEz3G>x!GfAg6954!}k{L+2WmMSRF9BH$3VsD9-0tT1nke)_!N=Wv*R7&U6d-WHJI}xIWT4l2o9MVOR(F{mQ@;~|Or5QjcTpuD^gQi`;K1%osGC8V-UQv+GE5bZmA+~c#ONeFk11M^LUhaI`*M!49`|b&$c^&JS`JzhC`Z>>wN~-0>Q+xOJ~S97qVoAvO~|0WAXuc6F^WGBPX%<x;>B6Ic=2)31i#=M8NZ;eYy5F`wTAjP!$<X^V~F`DafDOqkN%LmO2Y(`08i_!V$gF_6aH45@$~Z1mrqj$+eLPwJsdn_?iOOXv9LniF6Ml(tI366{vhW;YS(du<5G0cKyry3^mc|pxc!vZasjn5gOksJu3Nw~s<eVA!-&jV%(D1`SgdR};*-CVZ!Rbh6LS7Hn&*c}-dOq&=HK~b+F}$qSPUYQpHEf9+A{@Z9R5zC3RCO|P(;OtDAphG(0Ux|<rkL5v=ehp&s``6s`MN2jp<V{O1Ey#y@rlcM!53}kKuZ~>(u!=O9(Rim4$e1Jmw8}_@iq8y@TF$t~SUQ=ReLDDSILsmy?p0Gn{cwIj@m-6jS=;Jmr{f2jD)I0W!-l+x7JOji9HmTF+zSKat4E=Rr^ly^YBTaBIJt5+O_(ElaMnG=#KhuJ@L{`6z3FFf&xdH=fUVX)wq>?zjsbs=s=A59n>jVQs$GzZUi$`){`8mUN)#Wabt}yLrt(gWuHfLC@pHV9eH(#8Qu>T$ViuUuJU3zE;1nekm;;xOY(O7?^9Km10O_$;ku*X_lxd+DVpUflD-n(W+BQr7M80@dj?f5P)3U&FbxnV;`1-=}2{Y$$gFL8f=R^L1nt#A*8I;3%$Z2BN^UG!JMpuYrLMH>US6X4HRJ3jywJNS}l}l9=KYa_wGWz0fv5Z3rn(5S{bnc!l!ntdKFw;wPY6RMssW>X<S+iDyyTsu8jCinWYw}qw?2((I%GY8sQfrZYj_O6!4cSzo|B#7VP-6|MGJ+pCq&^L@9V{%ZW@4K!^sYmwKqD(u~%IzaQ&}wtx9y=~M!V02)*)OElm1QTdZTH#f%%dU-m^7uXr?_>Lyk8x=&K=c0y1OStA?^D&sZ8ZaFb@%^h}`gqEABZ}IErs)sd0K<@*_$G?@Q=B|lOQSi28R&##dT#wPNytiQQ<wxOCK^vaNPdnl`ge?L|3~Or$K*QsDT!Zku_{)N;fByX?>PrK>syzlW+5JXW?tG6^s;{#wAl?BuEie84m8M(DGN0^mT+wqErWbTB+!jhs>7I#9o(p$>@>R|-Dj5)HGum%UrQ$V>nJ=`3m~d{lLFzu6Y8tw%Do9N0$cZ6nnw@5CbEo}sjimQ@Uz=yHM%G6dmF9yp$9p|F&F{5A(q&~g;FxJ{h>ojLGDPPKbxMuSrLEgTV`Ly2|@fQpd-2e_sYa8FEMkv1uPjixV0kTPV$H%3Y(@-?Bnk@YJ?!PhuwjRrl!&{B$6hq)}!oM%mFwCcaGh}gT%5@L4dkC65cC%*6hb#MSeHITjl1#;N1NjJpQz<OqC3k^WQjz!~_9FyPQ-_fFNQH21nL5e!<IE(vv`;#qoo+eV6D?nYdqJeXwQ>I@17zged?Ig|mf4j&-OQu)XgEW@H?SAK<Olxs$B%2&{uF(`$v*FT!(`6c2d6S~9L6^&01k!++~0Sw@lsAm^!pW>rvgv8ZOBT*8PDN6WTdViUC7-lWk?6T+ug?JPA<ds)zm>469R&MLIrCy%7E2+}3;&6Wt1@j^%mlJ4lKf}O6igdp(nEF+s0OK}-VYwkssC;c~CkA|}k^0~IVsp`kTxkAuek|e@7^r`eMIbrr#>ji6cn-n>;^{?zVQ%M@5jY=Dy<KVwaDB4uQU>rn-U^2}n9NoX8=!WmO$2<H?uppa)9mIjfLX>wx#JP3q3__d<fXnh<fq>-2g8A;#@S5)p=8Ila$Y5jw_+H87=O?g|8z1-JVkak>AGwyCN4;$|A`F7LX$nQd2k>+$u-2q4ZuNHuxWP1ch8Z!-)O@p?bO0zf*ZxsEuWU_y@^UV4ug5SMC-Fc|Ze)9H<;Xh6awot4uK5}cJcr<<V$nq=2fiLzRSzqdAy!{Yt2!YokD}~Njll;xv$uNPBy(`uz4EWA7W3++Nslc(xxq?M##puPsle0LETUqLlr1x8cIi^&$On1<>Ja()_CDVu(fvz*)Z<8OdgcU9qlfbgFH?^~eNd=+a>rVwr^3Fip9v+je=*|`pXY{gz$LAz^WU4HpDd7-np%D0L94pfuiWH%R(CAcTv$Fju)qNg*TFDfmIs@&!LlB^j|`=p0&kAk|7~`5E@U51TM8KhZP`BWs7NnC4kU)+oXGD}y<HpMzRCZQn`$YU64jG1*Se^&EiVi;H_GhDQ2{NdUm~j791@zny+vapOz5Kgk=f{YUsxiE3&)H-f29yI{5CwZXuunAhrL>CYbgURl`#V&I1<u9H%cZ>;Sg-yj3X%kUbn=zyK_nf3p8_ro5@rJ0gPVE@d?6@s4Wt0@Qm_?S}yCU?VPSZwt&!fZc5k~*3*ue1z|zH{h<M!RDV)^;Z1355uI9c?Bwbg4CM^zsONb;iV{ah)4ZrN34lW1Rs_lk?>Qy!)xKn%#d>m&h@`UOpQDHphunD1^<rEkO#*L54NmcT64!G@J;MhfMKwCfxNs_ryQmn+f+Z`-JwY_UO@CcQ;*T1qk*R8vtGcey@vrOrrqV~jp@>~5d&*j{bJhf;!33w=5O(qYf?``ARG@8YM=Lk+NZ>0)z1%rvlG#D@H-H?=gWD<pYey$FvwssC^0gm_LMZ5|f%scZbelr@-bP8Y!=scKK<#t&rP*Tv_)U+LfD%~66FMGVzfH$K5<X0Ts_cazlBR873c;@0!DLMCq$qknfKH!6-oFt=Mk^-MWy?^1<lQimG<yS;vW&O3;NGe)JqSCT298Mko(cRh$U|$vMcN><aHr4fNW%;Qg9BW4>+oj!uP-j9l$SgdC9n_53yB|jq^nzGE3H5~LE__BhasWU3T@9?k_>%&T`B$7RS2IN3^ZX2iF>f8#d^(Jpi4$)sM5L5Tkd-X5w^jGCi~dCx%b03z3$iIkaW_e732MdWTp?ZV%oj|xoT$LBuscAB$|0VaZir5R$6HMe9I!Sg}ep?I#D+f5^V-&)6f&iGhJX{JQSO2W%0t8VC#Q^Ape3<N?boIc7cr)vA$-XoL6G|ka1C4B6k?~Jd}G9ngNR}@*2$OURX(w0n<SE?bQLc;0%GpYbZ%L`TxwXbrTmP8pHdY;6%seUA|;<Y6#m{m~jpc-usZW5n|`=HJsOon_eKKU@8l!rG}FP3@GXos$KnXSK&|9$kiU(K_d61+;!5nSBYG6J=sW;d3qgro9Ce;#vq>1ftJDubY$8~i48s-3UJ|h5;l-~gI(_eK^vvEsbyxnAQk)`K@4RsrtwFhi!b#NypG~EhGTjDJ|#(Qyr`aOS~CUr(FtB`;Hyhq5D=&<U_*SvB-Avt5mdD$p;!=pPA)=ANDAcW2c<X(Ai!6nX%SNKW9R3i2$FUf3JByPK%N>5Y5YzHS^llf4$_+tZex+8y%pgxcWErt2<?n&Th7*iMJNerfmFg=QoUjWXyD8Z4m2q%0W3sH+eF==UaNHeFY~sXYklZ`+Xr&5#B0BUU>{h2Q#wss1Qt7}ma!oHhqM-x|04o=d!R4Qd_Mgk@CJph;hyQm)rEb2!CH)tcs`~ZfZbWG8B5?diLbZ@+B9m$hJ%`475p?4o$h?1Vzj*~(dWBa2XV^^%-Y*JY*=bL=MYuWLAlGCYR^n~a|nN~_^y;iBqo0z7cXo$`DKCMOGkBN4$%^fJ7R`F{h$j=fyfMd6YzdQV6^@QMeulmGGSqX<!LLFfH69#o6KW&>wPP}#4U0loFuCMY)697Y*}o4#96^Qh(Yb<z?VXz*q2{3VYS1PAJBs?be#!xA3ad6u@Uk;DKO->Bg*bH2rjU=^WVdBl8Z=xH2O|#FC!`I3>;OT+Y&DfD0RNgx|roEK<U@%S(tJ<uM6a;IEM*r-%*oNVtXS*bd2Ch5rY`F{EDUZBZ7xUpXK0z1>_Wss=TsKAxA|#Qcm8>WKr!KM&P*+6u|eDL{36SA3E6Ok47FOTT@#;=r+}9C(;4JuX_Z>ww2HXJ;&okuirYo*5R+EF#{Mt+fYdjbF7Amhp(8+c3Aj)nRE+R^RLMSOJJ1(8Vb3b92!TgNb-F9zv!4NIX1X+G~k*75nLRw!`^`>OxBUR6A7#tJeC~^_0uo77`qnw&)`j=rFXP4!sURX$7u*Q-1DMU!a$iCbfCSmB?VJjS!VHS!Y!7{1sjuyk&VH~aOb)DSm$64ZrLMuI74I}oz|a-E)A(eBw*Utv`_P67d<>Hra2UhF6cTzTN6QW4S2IIJ9{tubc_?z&$J{j-CX`0r^&w(aEh+&t^`Y~J_F9H6!nPfGH98lTwdAU*F4H}s{MekHo?XK1R!fK=i;u$kyoA~wBQH02_dYU3Dua}mz&b#LDT%08!Xk8_pjg}yY#OVIaHiDfHcsL$Y_~~x)rF|+TN*ddSbV@0Auqu{M;yOx*}_}q6}_OM=u|5=B7to#pq+ZynWZlMq<OQPI*AIjMTqMa$rrdxzbrba`sKOW@Hm9ah(nZTk}vJs?aLw*|NK*txEsPaMd%JPUBjDitOO>^XX@D32X}s&lS+}fIF#``?7bdTkXTOk>bv6=^8vr#*if@T%B$D<mu6-!VJFRotc(&Lmwxn^bh8rQlB4$P_<-7CF!Hh{;U!n_4A_HkKcn6AfWaNfHXR2?0IB=Yy(>Dd?WX6!~^0Vf0^{H=2f)oYDt7=%m|cAtd3ka012mw{!o$^G@hT3-2sf}%}=6hYXD@n7{R!Z2CLnc5iAyFiZRn!{R;z*)duY;J(V^OyZ(JTyUoL`l(h#+k(j*O9JFsp8&1#ZWddt^Q?b}`)?|-@#C7R4P}NzQ`;x-6q~&1#yxZbcdMZ)0q%ff{dHF;zAj{VSMFhXYI)ex%z$y{9U0AANpxM<*3B3Fv>ywEq{IywRKc+qew7Yji3MNJ=M->G%{Hq^7Vpj@nDYTuE3*vyQF%vNg(kgD$?+N%0PdQZ6g_;5LK09Grko+;<3r{S@TJ@CQ#Vc(K9tbjB`i&HWFPn#-zm9=#{sL4U&6t5Wz5j8+66kV8*hz9>A2sUJ@CY9ml6r`h0@}NaGI+-baqpHW?;hlVFE`Q_v+-I>%T3YAgPP?cJ%XA^i<P)A6u@;G;iE+8o$0Je#-~>y4?y2Fr?7`JC^kM3Lf%vji8Pq{galv(G~&b@eE1)=CT7NUB9_wOl}=k3e*sq=9ssnDV9~**8D69#-6RJEmRa7`I~oJ)=)i6&V21X60|=pn3X+T32bQ(~8<?73V*_UbeJ6=qHTxw*&x83X5uRdM@pK|WovzjdtJ#_SGdXKf8|MV<o1y7v22t$*7%Uh*w*`ah?{Vr-=rXc!M|>#wC{LPoF;wpge6>apcsVMtA&Kcvh9}6D#p)}0ecO6Ge;b+=@HR#`^;9{~j*AnS$3*-4^wMqF{m0D_nT-Af4%HYB@swjMGzG#b<to_B!-v<zXbOy&_kHr!^uPB;MBxl=U4H!>!R$o{rAYdQxNup}HP>(Qpe24S^B`_8dxG{&CU0=4z(K7&+%Jin`gK8fez8~H$@PT-MifG5F4}1s`rViMAkDVjeJkD0qtZZIk#LwmntBK0tU(UYudMyQX_#QlFNM9H@yCR6J-r<atOCtRqr3_qd_^qwQ}05T>*)El1vak3(FmKEeU4@fh)Bq+3q7N%6^zssEM}iVTQTwxNjL781>3LI+D+)@YbcjjRx7^1g&~36bzGEGaBG|&z)N;tfK2BDx4{I4KH=#0p{`b5?#*=a&(^#7OB_a&-&Gl{!>YOOd6Ow=u7wpTam8_*1o098e4b+^kR!lMdu@X~+myHsXcO$UZ<&rj0AOa9M+XM_j)Ovj48lnBFwHm=;>!VwnGH@JD)WwPEqg#^B?D^fx%bfJFhost!`K83NT8|8imQGzoGtfah}j02hptj5;+*I*nqWFl<g&g=A}Bp;`=mq2${`v%gu@|ZG&(5l{hqp?MejL|DDg5ORt=KFOwFyS0%o=*R?oF}(-opQF+r_ldwWHvqCW$rwB*Ftf}zzm8#cC`eR7^M(;;KOb}dEIYY+e?{L#Ylzss;>rjyJ>8qH9me%Cx<4-i(EeMeZtH-egOlci^Sv{Gj#dXkEtb0N`!-0kwnvcP7nTz$A+p|S9C2+}Lv=~w1#t==~KpFKcnDhT;=SnwYV#33JG*=>Me8?3()CWd9V7o5d<)HF(v`mqnN#<fJTfXXwJ_lyqiL_h$L?N=VsQK!r1#ucCOM~lT0*#W!Dx?_6Fum@Uem{B0W4+^=Vz2(#4a2veU{|#>)Z<jKqY$*%(Qtd4vZdoA`dU5ra*rJg!FngdwP#ye_Jq9h$5qc812}k`4Nv{c_?Re~prWga_u=)F@(PEO6*$BF7_p@JB`V7|I4{HPy>kK*r(JU%5*3<UXIyk;)D1n9miDhr8Ro=NdneVgql5rp#{rop#ZJwwvQP9_C(pZ>)>}>#bAB?T(M5fJiX1GXkzKLHvUG#l1Z!R@}hd<0;VedqzDLAigXRFQ_jP`x5@MZ9c0U(K}Y8`5VWs<xveS+ZR<<e53fGxB^WOQK8kcYd_<|?Lk2hjON^e-oeeMd-jsnnT=89l#dI2~)itmDNRNW?S8^0SmpzVjQ{U^K1Jr;<qxS+`%9u+C$0V196a)AmwrP~cr-_(IWeVlAF6!2MI^xsb%1uDT&fz&6+6uOxvr>+%ygA^ntV?~0N9ltrMD`0*lJmsK@+H}Z-m7pokghNzW9(kRWNqSoRvn4hK;+Ns5v4tZv*aBB8@hSZQIKjOBq;TQXJ6Tzn|N3BQ|ZxZU^k5kw6eS>ur)|(;f^`q^j13B=y#%JM)W7xVwec>;({S%?l|H~R)h4I*wimpTr+Hzpl8hGZp#!G8Ah}f%q$Q<FYB<k0t3|o|oZ5k~#tvS3+;QaW|v~2QmsR>3$T&CixH|mivg|OgH^6EStAjX^f_*}jYt5xYcaUAH|!c6a7<lL(vY|7}I(Ad$Zk+7FuTFjxnOQl!04(8$Do@U>f`v}9?AywBCR$3kyVdPKa%I~t7p`oKd9@Fi0BG<vL_0{iXw2|P~x-geqElNRq9U`nef9~rt4rV}TOKPDDnchjF>7{}{5EHWwJ#jc%@G(6Rm_(Eop*JMPyR->4+{yE^4cE5{fUg~l`8J8=Xqu>tKU~hWrE@U$r)O83_fzQ)ZhDsv!aC;U6FBD{UBUn*gK!A6R$^}Wb9M}4JbZE{cA<vftM!~VK#2cQ<w%1H!G|@yEPt^p9+BwA4(Y}NOG6j<v2<JhFRMVydVP@q*UwQpHY@AgCFWbUS!WE_rJ$i&RO;N+EKgGwoav}2$aF+d45>S4Nd*~E_8zHus6M_qw4uY|(hfMI;{tqo^rl|zSEll1Y;gfVqnZI6d4k?d#N&Tp@$zf@bPCzQQA#F$3ZTlk<qUa;9#Cq_MAe^8iP<R=arWHjdSCwvb*hZNM1o)pn6n(=ej=&MZQ~e^_QCW-ia^@`WwJ{Bv^8Rq=CGo`UiV>-W>-##CpB5dhHSsR;BGKwriz%lTIy8Xf^(Ee)or=|^Bj8Gq>jZnJ)@+5Ihj}Jh78$%m_E>8yDr1fG+>_vsQ|OjV(g;q%Q7GF$aTt8M8AJS8aK8^bvZRm*`QnL?`D+AY$rvd79)?bVI{8$x517mQUoY1__F!HMo?zYrjg+~*1yVf9Sea;^wg_m{24A!BDqN%hOV8g7I7et-)<)uQ(G215~H$at!`D@QJ)InirO@NP`TcxC2+geQ}{@Sl4yyVb7Uqir>A*67~}RS9_yzf>TvccB=!XsZ4M(!^<%zJ@F9mcM-UhlJE%Ur23N|Y*4M%`7e^e$$k@|t?*<WYrcJlJ$zpftZ(bn-#;voScC4nY2J!e9Tp&7NZ;I|@xr-Zn`m+NaFmcn8`dSc5!}tfqe^zexi0h6qmo*X4I4@!(d$7HfeF>@%R@pyA1q~NBx_m}4wolc!iQLAl(N=kqC7(I2PM%{bTVQokN{1S%x-sJ<8=*wt@OU`A@_12Q9uF;q&EpE=Xy`;8EG=15WstE|mqy8x74M{a^-prSF-se{Gah3UUt$(7Cim{352-u+3{AzXd2M3ZN!lX$QfnH?$xZ8NC$rNjUf95Hj>n@MzBu`3bHw8{r-e;E@Z>kL)}%oLmD-aG^jPJVA43!cdGT}Cg0K^GbUMUg^vAnPKMP*Wy_5mkBzw&8p2T1)X1LLFTt}NW>(lo)Cw~nzUq6~7$1sufVwn~jmg=YIWP-eSO7quK`yoK$0MeG5y;|8S%-M@HYgEl%HXj$`n{LeB_E^(fuyqQSTeU<i?}-!Fj^QISM(U&K3Vcfc%@+`88MDj>xi3x_9GCxBkdQvEosb;fu9@#IB<Kg5@wy<EQ}YPHOD%Rmc&q()``;(pk*=!7@?qPB6K2&;T07TWuo>9Z1Cw+sR&an;w@t&ljRO)^U7W8-U+6l68#682qQMm(D}q5_hEZ)Y<X`OvT7DUtHWhQ5mKVS8xg&sHbqOr&|C^y<P^$oVEEuUGV=mm#g4ck-TWPjz1t8j}vr(O9Jjp~TE&#^&#;(0JwYxUw?7sb0E|`?`Bz@6RA_M4jw}RF<gI&lg8o{&e<Tq!)g28+HCbo7fTru=5wKBMEIWblWPCdX(MjZI}#x;!st^cWu`L1U%sTdhY2dy|`>`dno=>R}O&3Ql~{%?x<Hz6@qJ?<Ie-GC+c0+mTR&jO|}y6uUXrC2Q`Svc<FgkZr0`lYCn{?ZO(J+B48o;`yXZ02il&O4Vb!QCsbsbG@D2;A4zg^DdC${>mq$mA8{RR{vTEri(CCYJ&k=u*lqE6kOUB|lR%FSm0UMTc3C58kKOL7LBT3)Y4{?o{qBKY71!eYPs4;g%d?XetD=QnuP8SuOO*nP)7(0SjQXHL|<vQ&b31{(<dQDZ+lh626j|X8PHT0bTv<Y`nL$nMmj5PyKs93s&}iWQ<Pls*RXl?^*G-cZn4?GJb#`qK6X~@L=Vt<sZi6^36MY6$VRrZ~3ERpa)Q%Kw8Ay1`SK1NmO95_ws|uMz3p)F)vYuDSk7fTSbh^KOp3KBGQl>QEcSpZNQoqvDYiFgEK#Y2o_>ufOSjrnxdUp)C$~{WpJXoN8ybybRt@>H|d#3lLMFAR6?6|YZU>vti%DGk-9QPl1~Uq2<3Si;T-5dEca5ye2cjk7y<m!&&ttca#t1)=UW-lCF7P;byI#qd02pS@PibFawhu4;0b#)So-{?$I!4fCA^eI$6{b0IJunSq&6U%q#I0HP=k|E7VDctYg@*(_m`_eYS?PsTf$cdwWW>+-yE-mQl*gj6I*}dYr(K7{vB&#Me{dD-@x;DNlL^Ji$C6Ojmxf{WOorYXjRbl!^5*udINp!y$}L#BakDlo&6FZo3*KfXMIA6Rm0O3hHk3bqp1)Q{E~CI+PWE<P0)bc`<RZ{0||d7;bn^zGY)$EZHa;a#ezU~?^fz^KYW)?y!6v@o7hP39jUlV4z!d29Qa9RhQ%H~@8SJ>O|wSH{1~L9U3#e`nu!gm66)(Jv3MzaDyqWqRrb9o@p~8gy=ikfGX7dckqMN{ViveZ#t9nSIZ~^xJAFQgW^mODkN2m0N0wO%Poa9HIQ~Ht`)UY9HmPz7D}tV$n5fCLmWy1-H>2g_K&Rc*syQ9^x_%M-1}a<0cI>7a-_HPNF*U`iNQ-Q>V{kA;3Jld;4NzW@^h$F%&gSG}Fp`JwQ_qF)TVTbqihE7#6(!^2Bp|_2MUwzLScY!It3l_UpU`u5bY7jV!kzn3p>Mg2Lb*4r)xGugY)@-<@FI@DGZ|h(bXMJtN=<@rW1|gyg{q9<)+@F<+)CN8B1*NpE9hp#CK8S3**73T%J#+l%B@`BxsJ4flTf{$>7G=XX6Cor8qJ;n0B<3n^al3u!8mBkjBPk5{S;+1M%>X;-hp{K_d#fpKV?*>2d;b=s*yp*4typW^z(*9$CO?}`Vi;a2!bpnAt?mV*O3PqcuW;R21*XXFUsV37=c5kNUG|_tYsfs7NHs0UEx*yJhWj1){AQ>&se$0iKD2T4NtmRfjA!f^@aDG8;SIy*9y7!s@d>QM9CeA2}MWl=bONFgsU6CfLtw=9w<A~A~L$czyT~GdfF$V2r?@UK8#%Rn_=$nCtwcuw<7MLt*JyokosPYgasw{3Km!_7)<eZTSU24?U15%#}2Vy#MYov4et<*1Bv7x3ctey$`^6mnkOfZ5MA12sO5qMCCDc5;=PNsrT3M3(e-W6=E%3!1DU@NQk1iFm!EazM!*ALsE9vKmMSU_Lws5FXTYQ|hFCI+?!epe3NgG8TNUjpU{|oSf?FUWxYG}718iKwk01`*y3jakoEcQiO#|TA?)<AR#D8Op<pbg538+Q9Z!neu_&giDhSa6vFgLdGzhl<ZP$o%;4BlAOv?_DqbcT?t=^p^>r>0JOeQ*CgKN>^17pbgZ3x}9Ixs~n**hI1EQ6<+(W~$|~DqD+bsuc7p%|-FWgQ~zI0$|P$W{NoYL}D?6>3bPQ?feQyJ%d{><~SCQPB~J6XgiQcz2Fgxc_F3r@+JHG->xRmVzsT-QWV=0&87=|S-HlBy?940qU{QJL7v-J5X*-Ei>Bp73^DK2pfz|;(O6`3>68{{bYnO*C`ZNS(E^T%3cVp;zfvG$4ca7FExb)3X~Y0b{U6i#7!u1v?HQxYMjEmaaZew!q7v}-D;Ssx!%r$_W`2x3&;`Kwi*J=3$%qpf^W(Ag%!Xh=K&%5&R6bcBC-JUBZhah?&ElIBH<wjLZ!fj{vI9LQ4K;s`erw0phB<JFVlyjPqw9;tKS~GCw=ELC<u~ysZD~mA5pD5@rrpZFH_v)(?&(J%ff$yTa<nK0YcN&z7O-&8jEm%=VdREn63x&PQo3F;`#21|$PS~`>#7P{0%}syOrafs`W`hLvq7g9qbaiOPE-rDWm+VrfRq~u&VcN^A|b96V6M^_S^3{MC$=V7C2TR=azH3ZnVo)-P02!usVxUtnQIIRYWBN#NXIxNP!KI|1lVj7R-VJB7SVZDCia@44}yM_bMjTTv>kCR)}A{7hy&eeSb9KdEE7N7MbVeVz1|UZm>ecxau6!&IT(`>evEQ)xYK6>cyKbMTdUo!zpD{AgKIqbcBpv3>%0@PC0M-8e++#96KBLDR9DNwwtw@g?p{*-w<NEA8+Rszf7kznZWr_OvTN3Jsyz9?@K;*CP)B|0xnMZQ+1&hSHMzQuz88v~5qlwASdHat|A*s8{%}IaVL*(dJR-Oj0<X{)L@@p-%(JrF$1+Kl?KgDJyo&F(Gb`}nA^wR6I4eZ0Wc?7|*a)fU5D4u9s{=!btY_{B;)FId61BUb^87Mn979AAbWTV<D-^L9U91+tf(s^`vBvz3aF0(fhkhfagNzyIf@dHtDwNkto;as4`YDOni__92N40@jw%n#Nl5R-z94130>5-KyA#EfegWD!4Q)}0zV=o&T@q2BGDTQaH5|nV9A`bGQN%I}hzT}le-$T@X<s7ABKpihlD;2spKUXrB=fA4Y+|Gq6Je~pbE2TX9tED`SL({w#kUUOIo_Lroc5ISqE_2-3ZpC@QYc2lyq@8u$zg8a!*HnT#JFo?*?bs;l6jy!^fv)QirCeg{%i$yAl)6_%kU~Y~PEpR585gKSm$kSwz_0MSWJPdgOnR1wkepFsqps&6F20eL;Y%;c6h#bTTEqN`kCIN~_xWuVzJ7U<irJV>cD$)wKD_KBq*@HX>$IuyyJUufp9&>Lr!sATXDl_8JliF|@lZsPwH|gU(<=iHY&>NHf<8>!18FQ`U@5*8cM09r#TZ^rv3To?MSX+^{=kG+7+sg(2v}&qZC^`APiAg+i`8Vx^C5Uh_AZOJqTP18qs+R}^5OFc%7U#rp7^`l1xwzsgrqyj{%&6HDXh~wxzcrl0j`oUMMPc$_A+x~F(WeTOTn1dq&<5m1}bNJ@E;>+wviITp1`azL{gWY_&B<V-6G}cS%k=5xyR|I-Qo_U40}wBI)dFz^={qVkSa4^i$ofdfV=k55sPOSK&WOA)6a+^zP;0$-09B6T^_1J`K_&8-4quwRHN6NACpUzU%<d@X=j)5h)g(<Gg_!SE(@9m{x;cL6j_F6Y{iSPxgnYF{L6<NbX<K1M575rkmrVmPqfKRA?j}sJk@H|%_=DUVS`(kRXNhaO72A4A%wO{+SrIK@^aPvpXQj=4idF<^!qiIO-FtC{0i-jKJu&5XA6%>KxP|{m#Os3e*^amWauD%Fsd6vXr;DCGT2^;iN<gf>gTBBB!GFhN4}*P#uZ#3CL-vPryv%!p1*Sp0!5PnQf-Z7phK*Q+0#Vsq5zPJVJ?e%BXCwDN~-*a=j31+grMuoP*sW~I~<y6xFaU<>U$LG8%iCij?gR+KF32bwf32<4DOM5t{$A*IAzj~CZJL%S!ZCZS%QtBmHUg2t2PFxcxAU*a~PU}l2Z=_8PlBDLg)IXdkjaG%nyuE$_O*SGZ*}eb^*P_@887_aN?(aghp1~IWReXsFF=9*mT9DVL}SP2#0hr1d#bZ9#?b8!mH|iN8`JnN)HT7cd7VGoR^^-N#({fGRh~odc%s&u7#Kji1B66@TK87#RJKXiKqf0fh)q^T%}4ovjZdt+JO;y>Vc4D%q=pBYwS=nuLH!1K~Lic8F_r&OiO+Keuz33oL@VZjDJp75QL>>H<4`%U<2Vye_%PrCZYWaU53wh)&K$hih^CWlzcw12eK7U<7s6`$9xVF^>dwEr7Bot!Mk};)N9@=uirv($2icN?Z|-<c?(m8`LP?0|E-AQeX&7&LA(A!II#W{q1jS}>u=$nfZ`t9OW$9DIfYSae!$U%Vm3(1bBXfl7J--*UCX=O=^oZ5IzC@*=twMv${!$H7{dOGf)%e1NP!PUpZ?JHVkxQyl1%vIQ+2!Iq$||n&G}ZCIs)65k@h{*;V9NBZeF|-#v7<BNmvphW>>+X{Sd$)SUKtHimNd*c+jAssf$<~=Z{rqdvfbe(ea?vpy!DBp>bwBUyI-i^uG>v$^iv^y?>-gjSFcBX@j5H<DRl#yz$sfOwY#5l|3!IYScoBl30(tk5qopP;_c}4QP&!vWYc)hJu<7g-BE+^NF(x-?YInAyPFC(6zteS(6rfizVwEMDTEl`U^^&+M(898yx5eu$^%HdqxpyRrV&|uKLGW)1oW<6r+XBw#__an;tQ$ID9GwwF5*kd^kxqU@h%?bx^T0zC(_tLCA}oOVcLjB4E;<ERT=2%%JMg4|G^)OhSOV&`k(g_nl(o$`H8QL3c;Nac8>t;HgkwH6vy2En_qmi{fX!XGmwlRF#EHC>>HO(0fCx#}|Vm<SOYsL;00>s2$iiA@N6%qKNYrzxF;AK_7!g?~kw)o5gxuHI?f-4OR%gG*1JWI^VeZRq^Cv^JbnQibIHID{W8C-9Fi1Lh;Srx*e}PJSnZno?fOTrgh2J9=<G@3#k^{&%PMvGJGuf8cG0?>+~X(NO@odQ+ya=8p+PQz_BP8&GgZOpZg1a9k%m6i8*K;d(kUg%o8)_o{9BH>q3?EpO<1vS6|nqn8}0iJ6VG<<OGb>2+;p!tq_~HLXK!id)*K-Uo}y*FrW&OSrAs6|GF7S&YQiLs!io4NrFXE^*Yu;))l+vQ!on#DT92hhuW{MfiCU)=sI^2rWlurpC*bbG3WFy&fpBZooLo5#rv@)f<r2#oR&#00b98piZ}10H?o839xyd@81c}XqSkK)R{_UiU4UwZ-UAkTNWCi4h|n351%`>dlszoXzU_Pm^PJh@3B}(%uE);}3AITU+#UBlcoTe>g(BnGC^8~LjJ8CYu*aN_R4_rA8Letgmozt!k$p9|X5Kmd?N}hy>u}vMFpTNlPN{5w#)i&6=}SwJg>-Jiw4^eQM1#<2NN%Gb4S@L>E@e@xw_Du`yjlFWm;sp0eLt{fG=ePNwLV0IREr08L}h<0_CgAUsUh6j0q6D=Gt2piI?l123A4&i**@=!u*B_VdM&+Hc+7$zbx;hm0;?H-Zka<Mjco&+yB$5I^-#t5e=l%`vy^M;{i9Vdu%VDA00a*J^ZpGsOEx*8MhRT!w{UiUnCW5+&+p>t_<W^DdR$ZOjFak`1%dcjuei)%7@jT*Md1l%(tWAKRMll3dTg}T&lk#l0(@^|%m;&X;4LI%V>)@RTuDw5?tvGNx7x?(2QTI~#!4!t3;_w(?h?UsC8vl=%{0CBUp$K*$I!w7s&Gzplf?=4SgBR<s?<WeyL{%LY2{iBlgRwC6%-fa&%Y8+LW?}pvkw_nPxe7m+eaMr9tcVLfQ4o-GZUs(g^R0_vqr*m83Dw+Uh%;=cm9pR^h)Pp=VXoX{2zcAfvfvy!poWYz(iD`=DI=wyfS@B3S9snhf2I#N5i+qM_hGtcjg3B`5VITrHvzF-=@I8mzTB%u}IMX7gJG>04*M2JT6O_ZmM`DSLVDZ5h+BMBZ47|b&v95wT$#A?WQ{f>Bz|TXVel(`q?ZKWoK6KWnxoD#ckr@XruV$Hw`5^apKp(wcVDL>k&E0qntzU&T?Z+I@`!(&ANT@q|jkZsz&hQO2xYAL55&ZvI~vIgwPNUgke0a@!Mf6*WrvsJ$&V$F)H3&s;_<8z45?&$oL1P#B>u)X6R%)YZncRgWL1>xXe7eMTJsn5amh*x_diFtHo}Ou>++`oR&kEfqAb&&B1w3WajP>;zB|+RKtwF`gw3Gh>in2SUQgbp&xsk4Wz)3ESWweje*2IJg1Z30xx-z_}Ixm_@=_2!E;Im$};ewDrsYjnMOE-lhF=wE>;a!rUb+};=gCIBpPQhu;GS2-tnXur}!R@CVuQ`OwShZvNyI+Jp>MG-u2K1&P@_)RtWg=@n;ZsUdrH;du9^NElxKomKCbyxok%cYvAEuSz3_kWODXc<73vQz@tpZ2kAg`1eJg_o^P1%1;JuQ*O#3`jdmQ!N{p|U<-Y5#VH}0wROJdR+cRNu>?%@^o2e}mc*|<*DiqO%l^t`rSOK|V`|-2iGO6_mc$6gzo;8vUfPqFTh!4hjVD{3uMpXN1v1^kLzT|(j@bG-bb`tp>R<=VElRMx9hOhos&ucT6xgJv0TvieSJ@uC}Fl2$x4w!YH)nJ9>0*GG|zdI)&^Z-rZ!j}-75+(rPeaFcQH<fAFV$BPod2OgZ>Teo1)?lk)PREsg7}&V}oQ!I;Vb2At>`)GwL#A1VE<Q#>m`VqQ>NeG_X=`S|KsI$S2dQJZJTaP0_?F@LslrxM;3?gq&s?9I$O1tIxf2=bTZGsqFGRmFjBq5_BP`MqiLe2x53sUlph6A)@!%nVn0*sIXsos`49b<kAPj@jTZ26UQ4@KyY>AGo<ZCRW{ymfH_S&?-q+D24chKpcQQ_JMCz_P}EUQmH&DcI1I!mt{W)Z8;b6V=MiqRbyEVxc>Csk~-D+b*_>xzkdj?Z$%06KAC0mZCuOGktQ=&b8BivUe4fCnIP&u66r0S{N%VAbH<gG>}<m5+C4!v&pWVFy$jVWZDrF<Vun!Lu3me~-@310q1W)PH-~K+Jh&=)fe1xuNTfKFRw(`RE;*<Rx<ZA<*JRe)+g1=pgQrqoxy6o%V?x?u5gdxANJy-t9YzrL7HES0ac!KQjbmY1n~S%^-SF8$@ou(2mbBhhHR6)}s&S8T4fH_`(;<Dz)wr5tn~9l0;8~cSOR7I9E!TYerm6i9(Gic7f9q^+(e(|82bY%<fZBV(S1q8qkA&&tn{dO3<Rc5iNNf=6sVkwr(ZdI9cY<*_a(MW+Fbfxjp<NIC7;A>i!5YfepCtMBO);Fy5bwih#?ccelqepE89?MFpHTJ~$15M}M&E(xhqnCe1ibplW+Kq8__6+@Kf2eO)OWH9g{c4f!j6?6KS&zKNeX<VD2KLppfRfkCKNaitUiFZibC;3G>4WCg)izS+587nQW^=EDrc-Si)<AdC>#2QbHpwUj8rWrhQK`Vd^wKM@J0j8w6kF6_5hnj8itw41k!xq5}adlmouG0GmeLqEHrIj9vuO7(LCu46U99A#d1%-->v4#cL2uL91?8~`Z8tOo!ggr*Ka4i9YA=H3SV7KkT|THvEYA=V`TF)eL~#f?9@$y8;(shLg{tDxydA*7P_r%kYwPax-p-A1}ygAzj;Z3@tQ^#qM(sVuwpBT=VMwJaw0T#$7)l>}vjs3T@-RUOcv3(XK(fx8SY9Yn0vA!cXV#WO~5FhW5-52r8p9fwIyLtRZWn-0U0ch@S^Gw6xekRVF5I0jj*g<S>mgxzLXB8e#S@vnlN{F^Vktxu|L@XBMJAA`ULN9em?y*i=8&c5b_GAi2wtCb-^%oNFrAm)R`cI>VFy3M`T4lgGRRK%$rx?*aYbR^^}ox58%ck1GzJ$3FJZx~juhN|2vpr~~d@w58()I>2h5&!XlmIqCWak)@@nyhwBvkYy!e-<KQz=r=^hyHVc7!wi3WX8A1`h5wUj3c!P5{M-5MzOpm<b0@zi!dkU6t;zy3o>C~Rv?N7h#645hznvG{J!s2(c0NUP!(2aW`Y|fM4i<Xsb-7)BwKQOaSP3$QNjxeu&N+%Nf~_pn%r*?heXnrQ&?dGLavZBRM%NO?z8HH#g75#A}TeR)D$%SG<Q6v<VF|Dp^V$N5yK;>wkEQiOEMbVBUI>FG$AH*YBNhgM9u<MzVi_6TGtqGgP=#@TIkE<m1yJ}uqdO4rc}tmz{m_xu+?ch62~|dmE!=ZZ=fS-?uOA1#tS#f3jH)1P}YF$Liv`7fge~#L?v^Xj*+N5tdiok{F(32F*unvoOpFW46K1*xTQjj(sMrWExPauupZ=x$qFEh1{hz_WHL)z$^jq>r!V^n?XH@nQ?3MKyb?hz5aqkgSMQd}os;n-i-WsNS))p~a@e*$AdV&_DX43IP%VMys#y4_E8WBAD4=i#zu~~pFM_QFtbKs{rZGW$;`-~*-_Vq<Svm=fqb%s=eDVtxzB;%f$4e4j(c5HzP?gnF2NY#e+7T7g#2m2S(+j8+hmNXq*Egk7HN-VCRRCPe%4WK#?8;eZfLc7@E83XX&^PD!ciTxv_UY>0Ls-2)b_nAN{#O0E*u5w>F^ZEkL>vNmBG~1e;dK~^oUi^nb4IStL`3R=GM)bprQ#N4d$2KMkPVY6TrJ$xroiW3*w0a5gz5w!A3HAvu`9bnVC@=|K6%y(-GW)5T5!YcK%r%mQ)=4(@N0U|KO6STw~V3dxU;Ew$;^Q~);b}C#SHlJ6aO-N<8<%w{d&Dz&hIDPq5`M0S8b&zQw9iRjaqZdPSp$`ZTXGho_o-;_Izoeu{oq;o;NKRfGJ$GEF}-PV(Wq#`M?N+V;V>kumaQe#cnsTFYUE8n3W7G|8#Q$2nfQ`Wy`6ej6BhT1moAhATWS>z2)+^+;CFVN$oB6#j4ylt|a}Ngf<=F<HY=7mkBJmLe@0fLQ)OJw5;T6$-GdeAE`g8#-BO%&uDcd!Ne<R^S`3V+Md)sd|1Kn#M#C&og7bjPcxo&KXC?Gu!GGm@@&0uHJnxAfB?O~DPRwOub8|SLBPgOW63kosXLd`jvQF<pHs#uJJ?OtKa~(qWXxu)knaG)>K>p*GBLYNAI}gkBP*1(3G1gGJ)&4oF_S)Nrr9_V^u#8`op)l70B=F2<MQ-$baFqI)iDS0f3fMdi41};_n$Rt6n+)|HGTg?PaHAdY>_P8xgF-O((YW<sPePCHdW)`lmnxDGz`v$&uoM9um*Z3hnfx{Gpf4AKf`j*zq`M<oJcqtdmI|!u3(Y)b-L42j;=?RRJC>Hky9$p<o3wAHoAp^gO--<HVGtg#5XsQV25kA>Kx9Kv*VLqYMw>@3=A&8!+5(yIgsmg4c@}jlXztxMog{k6s7HWAMTcXM~T9KsL4107nZ-Vjmw-y59l`o^8Bs$NHHttfz%Rfe<vsdG3Za7a9u@UK~@cI`tWcz2NEQzAkT0>(h&~2v5K~LEwd=$!U;W4oDH>@>pt=WmRTmmjhKy5V*JniZ^SG%(bbP9n(^{yR4tqvuLMR2PnQ&4|I18!pP$*WfU%%6px%xsz4#pfGXhJcczS@%G-+;FPztozK0k^FQ?M1_Z*?cjBgXg?A)+vWGw2XhM*(|ch!QRVCjl)1Fi1*9P<-IJoqAB0@x%DS1CSB}PEe{n@J9tToQ4M@)OaC>A9TK+RRyq-6(A`%EMAm`qtnkrVo9M&ac75?>~=SKx6;Z54@#^&+{&|89_)G?DP+!+x7j|`PQB0Ht-cqR^08O?;rni9ip#UVdr~M$Qbbm+mCHjZABOkp^KM}teF-*nrFL&1Oy|zU6eaWJNMErvX`b)PlqWl%AO7&x`kBu$cKS`Mff`<dX1_>^ozh!>l}C-EwA8qEJhEi!VDA$5IlJ6M4k=zz`O3>_TYb21-KJo5li*f434&7Od)!y=j7+?(AGtw7+v?t*gB#p10qw1Yv(e})@yvCFp@R?Ez9nU*;J^kFK=`k(RI=4-WlRY)Q~0f1ikTw%OxYHhGTOj_69OZg6DJJV%rGSb00hBFxBE$LFBdCeQuAc4hyCreN2_<T07h((9eni<kL%%OZpHa))fDVdTz4mDskz@)+GRsiKyq@;_}w#>GY5j-b^cCUTm3yUtyTvP{)Wt*e!Us9Tb5XX?jMNoz%keXo4Yen8#O-^#p1r8q{jw<KqzYIeGL0V)MxS{ajdp!W7Ct{oiA%dC6ws(otJa7hU1|<{@TnxIFcN+Vz)27Zob4eb3O2NPV@TjWBc>z6(z?~+}$dAw)t{c;e{2tL~mspOit7cCCW2RoYhzV-zWW(DcW_ZPpF7}gg#+P3QX=<NkBpTboQPkC!*L%A%<ETliN?gQFcDB)d%_wBD~NZ*3)#9e#Kk@ZiEw}F(5=+kE3@0Aui=*yLbgT<vJ=4?67N#^q_x3>m~2aHk&0gGgZu$IFdo(!QJU?jtC1D_XG+9PMknsq-2+%NWg#;^zjDKyhf*AJ08QzK7l|1(;~ME>`^+GdRmFM<jHMnm9%r(=}M{8RHT)*QFFxr*GjOBL}`~~=5loou>7o>OL_WuJkt|_=SMLssXlX)$lQIN$&jE#zG?*lNC7PvMnE=hxYs#>WZbx5BSz~BDYNG|kjz54`cCXgqKO*AP`In%G}1{q)Lz!T70+(PJTrn~1c6PK?eK~|DhGdJ`U64HXJ=Tp^xChWlZ;J3u+!c3>Roo40`hQz<g0^CP}Z3sP$+vk+loJX*ZTEny%t|xy;6EB_UQlBn0hs1T3zGY-Fqvxb!BS|AVI(c=OdlZcM>Ua`BRcwv!tZ{mh)c>f2P0Hx>?J1JDa~=TQ9YDcJ(=J@qDqfK)+dMd3HAzwH~e2`e*GTYEA3KHgkBh+oo~unj^=Sdydr{ajZGoo@Q!uSEp+$^|dEUtM<qDx}Nyw)ih&^p8?Eq`MTYiEeoWHMCzSXW6fn0C_G+&_v-0mth-mlqIqqx$j+wkX3u(s$l@z0@tNR7YL$~6r|nJK+g-Sde_!<%DWuZs*tvHKG*foUJGO789Mvutxk;C^rU!GnbWEOHHH<8=skI%aaKtX1v0H&93(Qq$hc+6CJ|oNj^-A(-7>1%fq!c=~h$4tn@f?jZx=*Fg<LI{X@Z*<lk=iyff9bdzr&42PyXd@Rjy9}Bc)6vb0RVsmgFpZn7?20#@n}FA4oTbk0p}OgHH$bG&8BVy{tH&4>IC7X+@<Congegm#RtU8e}M#8Ie5B9R|OcM4Q8Y#icG6SPqinwN_0<E6MfXA+cSN%G3JC>)f}yOviW$~;{A-~(3y+05}gRoI-Q^vbtmHTX|3M4H^ne(VBdLzjyq{|w36CHkQuz)bSO}x3tq5f<;{<;J38Z6=*ceuaje52ovVw~0z_6F=-Zn8<U7ky#(>p&xm>ADcxU!NIO3>iQ1+K&U@b2oRPq|~-?6hCGHqG|`EnRM>g-{t1u_UijnoGJ^>!QvBg+2P#MT=gJW&c;Pe{reZr)@P1f~QP&!J9}N%=NKsn+=HXTlgaf#x!#!%iV8c>F$MkNfg~ycT&_q1X8i&PCZPiD`nvLIh<W{vT&TixbjU$d#Ur+<*5GQIXX7z(nWS$iNeB=mUh_A(}kSU<gH^o<>``z5QUuue<dKBdp#)GCiQ0Jk=487*U!>^0{%3d5qprZ%MHBi*=MJ>D4TkRdmF{-WUa+LHp_5=bkx|=sfpeN2+^@Nbee84(%dFDHQ}_-D6`WL4|!<V#gJs1tdzMB`DL|sN!rr)&Ya#X5N(k>SFZp6m)@>OZ4h|u_5_C3HWlXo!*aJ%G>1Wml>*2I^rb~#nbjigWc1IbVOkRpXwK&c2kM;E+s1dCDCCF&Sgml?<l5OqT`cEG#2;F28p-{lil*P_(PpwkyHQMvc|JIaDdBmBDWT@wa7gB^m!)}>yO>R9q>%=Sm)P{kDQzwyqgWsxSd}8v`$AObn6JCx9Y*QG_(^Br&rpCzUKlglF^XU4Dw|LQ(r)%Q(eQpY%!Sc(Rmx;E$FT6EO+<SR-(O-xw3=ak7Fz8jc?L`_M=t4$Ud)RuGFRB28xfm<DcW0;|uqq1;&9Mqdn3ZRx!qvoJMX^`^`=~rh#?2vs$m-4|be~`l>L02Z~!n+pFbmjf$=AIX(03`rh<J%S!L$O#*ddOn1b0;P~nB;(Djx`F_`zNCd^3ke2HJZCWgX-7#os4j*5jIkS0YO8Gse4DS75atjE~XtOMOb_sLtP@u?gT@dQPR#}2|qoF0u;xE3s7@9jKV<%x6wL98Uj6Rj(U|=9g=NvY3=|+S^Cs3k9$>)vd0QP~+e<6(K;&|?5{ep+Xkia|D>^hLh8nfYk-kDPl(NSeV8;Zp_r({{P^tS{`D6O%bL$P2e2x-I(fMlx;i%hw6|3OEk1==v08ujfs;C{f!tJ9u}D|SBje<I=~Y&`N+3%Lo9K~Mb3#G9qt|FF+V;Eu|7b2qo7egXg;F#Rdu@W+_);bsRw)^y(oy;5qfW{zFY1#7NQ{gAwOKeZ8!>IjT;KW=<2tSY2seK4a2KC&=I6IdeJ@%F+z8ekiUglI|7=szKKAuCXSd{NKLz3G3X3{%IAv?JWwv=%I2!pNI^TCj{CMm;CEu*waOw{XI&!jSIg@XAsV4<ei}yBE1>9L;(gZ~iQ^;Dz7UD5HPY7u8~b*wb>v4v%NuE!w7FRPb4}>fg4b%~%Fgz|#`^%x0h2&U8O)Ct?evN}gnsiXDxF`R*`Tjf+?Mg>M%&8Dm)<YHh2s^~Lj&A*Hs1_a<K8R1a37?iElg7gh}9p)9lrn|H1Hh*K^L<%&X1*TQ_0X$Gv+g)$7{J~Ehoa$K+%4LCl)C4ggG3p+YEI8iq<CI4>4ieZzY#r0^vB+nrsUpX?`eOvVmyF)2MQqR~14MnRKHI8*})DH}m(UR!)BC(&}3(HNfop)2KuUN8EQ+rdpS~0D`_A|8CS1h3LQj_hJa_`&LJry(TDLC*Wm{_ww^HW1Yw|loAu5UD#$_{WDw{OpHYsEg9KK_y9E{{ihzN~`81ml+-b$`PH9D>yLQp$&aNHP`>TYMZz2)4_o@W=Ze{>+dP))=)}1dtse0R)1@cuvY!M}PMTzgZmYFv}bwnM%?sd5V7#D`<#8Po)K}{{^3pB5tDfr$T)MiVWkQzc4vbR{^ic<ZIqtN2<~?&wwCPtZJO;y|}!U!j{5r2(2yF9zq{A|Ag#WhCc{N8t%(f##Rt<ylScO!-h6el2HpVhofg`!~$c(;L7Sv)MC-ILRk#m**uBVmZ0Cql%I>#?`Xw%GQDlaQNUijn&1}y<m10{oEHQt9v(^ZIZ|BurJl^_*L#I~OI*OhoDJmLVoNefz}=O*GXkDA5^%GLcY94QEdfsq{fST}pt11%9Bn1SRl6d+!p^{y3|CK*)`_d=-gXebk{YV58;1LR)8TMUl_O<SC0R8+n>BtK1yix4;gv$dsMj$MP)(=NblEf37Mf{IR>IG*k93#P^en^QnTnQ(bQLTMi1k5+R-y3#KWkpfXLlH8IR%L(NUALY1~fGs{fIs|qVCXj1uJpu+|b~|kcVJaC-^Jb1mxHU=JWx=T0Y&)l6z23_Lc8NEMbJb<Fl-TkxXm~m=j_D85Oo7%6r$wygBJ)Ql|jBwWcdkB%k4FGBBpY>mp(9U!A)CCnXqyA1Iafj(aP!F%1IE;i$rCSwCJQ!22}!b4jv9AeO(bZjkG%-zDH$j7>|Q311yvYpKa#1t%>{S%42NlmhbqUsr@EB+>?^yG+tHzd9I8NRbCnHK4!c$m$51f4ZyZ7h+g6`>V#*>DU*0`39neQj!2t`&#u=&eB^NVCiM5tqph$k`U7MFr_rGSwEaJLCUyY=-4IhU#MAgs>WXvcmxmq>WII<M=0r)(TSSzqn%%Mp_={N34m390x&tb&N$9^V<o{e3;FlxBe+)DGJf=hn}qhwhn#TXC(q`4wllj{d$R@$M~lD!#wxGyI5PIch}?1ZVN`JdZ)%fR$F1Qoswlr1O(hgd5C;EuFo)NU5<JrV6K5<8<aYf>L-#eh<i2jUXv64QSv$t<FD-cUpC`%olC=^FmX0=*V-d{V_#Zh5?i_fE3)sUW+zX_7Y1ZZXQ!1zWVdj@=x@!IA?PPBO9Bf`f&A!$zxY)0bw-6Qoi`touJ1Q)73{aK#6Sl7QP*7v=DP%)2?ZFq;4Z;t4z!>trM5cbwni6q*3T1@T9W9YJ2N5)U15`grxCa%$9Z9ONu{~sM9F35T_Xt4^jH1JYs15~0DAQe$m83NADC6HB_4>n5SeEKQcV4GI=_mEfg14$@@2W8#JxT5w!TG2?hFTt=)Nl}8Nd5E@EYU)79q>};I>`s;NV>T6?a%C>!L|tjAnhKNf?xh4VqfZOz`9AF!-`n9=11Nk?$$;NKH;&wXYkF>nhubW&b5Sz4N5^nMf&PYno^@Mg02kr!VfFo3A?sfDL>r7W32m+S$Blue{*~31?}PXUoTY}bCSE4aU+F~i;ANY77^QvXjSbEJ#G)|0$QG?@o@WCY5wg|RAE=Y9cKRhuS0JbVs+h~C{og5{U+8kIQdGO-*>=gQ$`SsGgfW^{3x)Uf#@43<a0wbh$um4g5qJWUtu%|0D2R+Zo+g#hL`X|1YS)2wopw#8L>Wd2?LXQmBd5@I>VATuG=q1W_}R_WXo{-Knv0>4=UyF9q4c7e-V;=bX_+qWNCWr2T9uI_`ro++W80!%SCWk1%F(6R=hC+wVfceV%P-7N$^6$vI{L<YLQ}1>#F6!Bu;v7{w$;jV#QX!<%mak|L1aX8D5Qj+j33zjrc$as{s?|T!rXm0|u-DfcS|ayeG*_VWg32Wl*Dd(LgK6#V%ot3F3{|s~oy#%z;3<cCvJkF)?l&{Ro=x1&ujfXHf>{#`dZc_Mt%oo3?J94WPOHox~aGCeE%7EswzPzzpQ{uBlW>><?AR@E=trWZUAs9Kga-Lq*XIfx4BX3Iuj6;jWf>8}9-?4BUz+x{c^b9B8oOrk33KJ2}*4x#X*m6C(3!4@i+Ez>{VGd?N<qo3$ZfU|OEW><AbCRx{Px-W>(O+gI?bZ1So<u?6o*Z3;6qkh23}0U*}okK@P+i+CgXg|crt)|+Eip&YYSmBbaRGT&q&13vcW;HiTftx`Sxl}1U0e8|=aTi*~%m=D=EtZt8=<>5T6U$MjG{v?x*Yb!;aIFwgevLX=~YDxI4+Q1qoSfZo$8%7F^Rb<UwUQ5~s*wRc|9<<gQ2+e7MQ#UZW?e}zkW=%*g{H6$mN}roVuTB)o(k%uU!g)7UgT~ji805D+S;*?P`2ha>#N01cMi=MQf4y4PW062-k0T1Kj&a@zQc55)VeV)Py&$P+vl0{{Esbg<p~{C;l~M+R@ZdtKcp@Zc@m1(aS)b8bM=B({J4aPSv_pDW570c!y%3+_g-s)I*e8@>1!(LbquKa@cw$WrKGIQi42n~N*LXDxUND;_M1*JWnV+M|o~+u>O!y2?JE1uM-HH)hA$T*K^N|5ShOPh=pP{#ahs~+--7v|ymiRjGnPOAsf}~e~j+~7|55H-aMO#^^2O3Y&!;5L!0v2euo`<1(hl{KHVMgJPZ3!U)r`I0R&c36s8`1Za@c?=|<=WwDelXBKq&nYp<f@zRhxOF9q&reQr=<Lems=7!a5O%L3-Wq;<d_;skB=nxwvy*Zl*Ae(h^-Qqx1J+BI9DoJ_SY^Alb%n{xVa&Xwh}rrQ;-iLbC9td3>f5bpO>5yHtTF|@p12q^v?(vxZ;9XmI`3E!v}})Ma#rixOzk&c{F=raS$WP>XIH2d^qV0<aU~Mbti?!VV|<$!`fCuFyWrv-zets<5Bi}wydRQ+@tL=w~MuGT@YO{BqZMDg$Ek5C7QUJs0h8Cf8UC0x@|wc(rvU|Y#IV|lf?^(Ct)y@K>(<n{kW`jj5R5T3$B{?(OoV8w092QCUf@+N?=rpgnW)=bRi`iHZ;l)+!ODa@`oNZsMP)X+Q>`gZ(k?$&Xck?qv6YN*n$|N_Z)t)jV4MpXe`dw#LHZsr^ub1djl=RrZNI=qaoLan7K<0qAV3eh<E&c!#DPTtAL_;UksZ-gq_i?o)P1KAGy_N<nT1t%d;mVx{lQeltMj|xx&tq5YhmJd)R9klf^B|ew;?g3%!5#9vZ*sd)|B|;)6xT0Jh*^MA5D2MmS6-T|z7pPN70&3as!{bSKfP>1PRTf2OCF=J43RyEEVvEL?%<vqYJHUlWY<6*>G%Cd?1!<}424w+u=CsakRnnW05JfF%ue4~7&TgdxVZo-B5dUjHPP{ntkImm>HtrqHjLWazQ`3|UJyqti_!7DBbH_mD%5H4qP!JWma1$C%6+R?#oS+P_b)j(|eBY;<g;w~^QHJ{?La9l0xY3{B;xkjV}#oogR<_1@l+#bFT3^!A-30eVNofnklw5zk10cLh_jg=ebo!>GFm`P;jW<QL0)!5B4yrISTkf^&ht*)^6{g=WUtbeWl3S$)|fR?x*3>gB3tw4xnzFis2(z(7_XXzc_XPZOd%{BHRqQ9IVazT~U=bbOZs6goIcR*iKR#FwiO->x4sTPmGRfw;HScyeWA_2tGtPyIk~D(I0?_v<t}*fehLMDDC;3Nfn@#?5|;@hZB!+91jLeJ)kIlERT*CCCr4qfOBZ48)rRe|Qn}tlx~ogzRaZP%){5?!)LF-KNC^XD%I->Us&*7Q4TbJRFt<8uTI#cL;uZ^Y!Tm`FryiHR>zhfSi-`g9D-Noy{>7o8a-`WLj;7_|*HWN;4Z+1Qs6^;?wB|w<K<EdU_CB3bO(j@-5X%dZ?J46dMe3F+2z@zqOi-@?-a&u({Zq3P@IRGR_1&>6^$ZMkkCvmXX$F`H@<=T9#|E5GtNIHTbDDNJ@r*+G+5<`f898LEcW;8M08K1-|t`>msD6VuR%;0(Q>K52Ao+j!V_DwrrL%kyFOtapNediLMF0r0oH{qjY&9^v#L3C6ssX8I&<%=cL9n<fklsSAIezc1f@o8kieFcddn3TaxeGuShIUQNSReS(sb|jqJ#@Pj+H57Y-fM<mk3EodP^=x>izRX8RaCPI+`S50uHv7PJu<^Ex%EVji1`bVGB<J2eM<cr;hW5F|fr6$Xqoh4vQ9Ibc?j%z4uzId=a0;38MJ#c|LNoJPhq2p^V4T$ke~IB<$$F?D;CHA^LEWcA)27N0`?z?->vCSiOGdHU44Dd%Hp!%C%tJC*e?;fP;44qTYeAFUO3evuk=CqrqgRJ3TPHlKiLEI?X^eH$wbtYNllcu*rt?PKmx*B1PKy2Mn4VTZ{Jf}O7B=`}FNjQ-5ge~@ee@yzpgmyH&Aa<SK3F|nw%$MJYdG0N%&k2)?Mr71nnf$3A=(WlCNK;tg-8DNOkxe2QZyWumJXW_`psKKFOMVkO;*kdykE-<l2%euFBjjbn%t<J3vr^tX*)d4IxQ73C?sZtn>-~bg!9W^uqPBzWPG|tp;?2<xDO@HUniheU^6*{dz&`UfYHwG@{U}H&O;r%dJy`K|bsQD)r+#EybnuUmUV=m$WI3JW8xT-q<#W4!8Np{7|?z9aJ_D7|`>n9Dr-3b@X1h;6xC6E?&mn|qUFLB9;4scB>(}aI#hc2vY2{_05N=pill{9OZmOf|K0JT{A5Ic*G#Q!AAt}xPEsBLLw7H<5t&Lb~i3b%|ne9w0=6j#Rlj2#q!s<O%_4<o*k!9NLmZmWqZlk(*|j!(QGD<$NC)?M|vH;Ik4Bd1o&;+u6c&9fz%mpe|93xH4(&@c5Zs?Fhye2e_(J&}5uzFs&I_BP&#vG0bxQ7Z@MO7o)YjUVmp12|nhJf>=j$-T$jGIllSeYw}*T#*}dFJ8oRsLK~K=4uMRka?P_X<A_pp3FL3%Y7*tfYj_twX463NjU4Di~9}1g%7X^&S0lzQ95>^$NaH3D+L^{<RAc;LKLmvi7hhh^Z-#Qx&bJ1yKhAR)+-8hkIZu(3WBknTZ#FYyYgyie)A6PDfBIgf7tCr5j-Nb(1<)-de8^6AVI!FN!lkkHTq&s#QlK#hE|ihc?Ic)ayNlX5Vt;U0i^l-yz(D~TgjBaDU>``8uP$h^e7IF1M~kaJ53?Bru_MO7TiaW7_Nl2je?D2Xms5C9+Po$p5F66+~d?h)E!3o3>$Mf`e}1z*5qz!6wz3u2NWR>ld0R$lO}{TaBK0y5BJpNCm{b~Q#{s+G_@nUc9GbvuY&QGMIjU?IWhYBhZT43Bi=#5ZqMCG<|rmK`+$tZE=K=nU)1iq4#z99H9aDB6U`;1fdKh9*p69^fiT<%BLZ8dyiys5DO!?nxo2_jl;{36xjK7?L;&ymS*k04;jf)qF9g}57CcOxq&WlBf%<n^WFotbTAZjMzFmoS)f}gW#fs$!4NqHjSHwU_;H#hO9ivz%Wa{j%u08g|8Vy@M$Vgj#f&S@VX|yeLEb1*y8VwJ@TdN=oexcxvlma3Y@~F(!SWbSW-McX1=6LCg9H0z8d}KX5-U_LF;tM1zpa~g5w}?T_v?wffr@C!_pm8szV?GkYHE1ccez3<7+-j=N4$WIEQnX8=WMsV33+M1Hd<GmU2e*bl$OkfcBabj&M%h%QL0|CN>YM2WxMl?YM2kVQhvg|;G#%v-M#sCPr!z45=*dFNQzEnBuk#17#8aRanlP!9wVtbxUt$OoNxXVQy8{&5D&*8PWm`horF>RO&c}gRr$eo)rYQgJp`*enjb!Wv62N{$*=3`_XqjcuZeX+FKY@QI^Qn5VNVHb>&}!>{+QCwnM3ohW4*i<sv;F1FebBenlaoJ00;w@bScG&p*}^;h!?N;1*5hhekD_&8A<i7+G;xn!J-3j~UTvx&*Bh>@0}!diFt6MM5(gG-Gvq?~#+b5HzKnLEA24ENGC`xP6tzX!VWEd$1z%q)z)O-mU8cvlp*LYZvw5U4_$ndkil?xW*N2OJmMW-TAQ@9C1aA*m4EP}yx@54~SgJLv$Y@yx+o8&s&1nz+Q{d0S4{1Q_htiQtYxvNs<OZR=G%cMWi)O!TI5|3-C=(`hI0||a@dhUBL!qP%aSOfgU#kB(79QGSgsUVhrUo*lQgeeI!~%JA(jnZZ7J-+18h>?Q^slr7U_WRjVEGty`j!;1uP;vsmg#4nV1Xt@KE;9Jk71;UB&^vz>&?!vCbLl{x{>9qSVG>UDh;fBeeUg<CHoAdJ@*5?m(;eBr54uQvD;XC#3-l7THtFbj?~oRp0fd8M>vq+93K`?mAW`85l?SnQH~f#Vr=B-Av_Z;XEF#$o=Y3BGP-AFdx0vM7n-~Yw6gO9&uq~4|B4OT`J8OQA$UIj?Q`3PHZ3s`e(o44%BQQx&Mt!$_AO7UXNs~D+(aiS(1BU~&gq+WGs{dD&3DHS36O``db8x}K_(?bdZ@gn{1_u`<G#nJ@v)LTLpf8p$*$`YlSuho7tBr_4jRd_T?NT!kb87(m9fl4pUI`7x@!yZEE-bR^x)<T-FZibHtw`UtWm_;7e@1s<}L^V5U$go(fL9gNe_kR7m^iTT>%lRFgW}^6-=GiD`V1-Z3Kp<r#(aVu+Sh?#t1Afw&TgWjCkye#w=I^yYUD9tDO*`702VChQt1EA@14?jT>7A0s0?D;SDm6IS(5X)p`P!L+Fklm7{E$3O{jIIU7rYRE)sn|DHZ-N5@}<^K@wMa^i0kN8crZcC6McseqZ&$@4ogx=Nak(x-M<$O$-A5gh7#$cd<hX1dO>2dm+&th@|}xnmsv3lXi>5I6yj76mAv?o>JG5e7((uK~%i)0t>aTz-NZsiubV0q9nIOSs}RBcCpcHVh$3ZlM4ctrnb3L@kCoitCA>NLGOfrl`MfE}XPV(3K#ZZel3_(Crpl(~2BA^l(jvT{qV9GZu>fh<J%j=9yD`{DB4!#5%w4=_#;lG*x^?M4N5{C3lLi;m_BE{vk)vi-64Lz?`>X0rrtbr!-4|+!k0&s7uHd>1hU=a!>zWQ)Y#I!fmUp6Hh4p=lw+TvO}SJ2f!oSCvM~HY9HbECLWV=vITNxJG)nX$`vqO!nRc`yrox$7l>m^72(9`(KoLV<sxg_E52-5RY%Wlm8}3c!qQo$)~=O^y=qCxutQZwtfl>v=l^Uugmr3xDtY&ifOe8bMNS!5;jGNfFVymm39_})#^OAFy&9IVlv}L9`N7O=O~7B{_0f~<4^`)xG_|hgON9>zqyJtkYeyV@795xwe1V|{<fy^qgs<daL3EDvI50Ov?s-{JiKqLYRayG%B0MGdNSzfYmk{G()J2$C@D)O+8Hy4>5Ch{NBdDD&VwszxUo<O;o}naTlnMB$%c(`?S^n5k@>k`DbY-ZhGbZyfFV<MDq<}aWq-I~D**qeqCc=~nud2#kSyz_Ubny1Kw#$2&#P=o9%pW<J%}?_xsB;`M*it#I4w>Rk`p<Sy$0LAp@7zVoiF__k^v~W0h`Dj=fr-=h-zQpulA|*U|Ic9}DOIKAcfr=h_><8ATWUfmC8GK+^nMmT<0E_J%r)G$NhAt8aBYz`#IMU~!`s*kw+*{PVwM;)n+0!0D&>UoE)|RTEVjw~UJlLQ4nL(xsMMsK;1b426GdJwD$w<DU?GtrVst~?=N~f4`@fb16_a5t#NY6x2&G)nPQ@xC{N9oT;%Z=bQloO<o*I~(5bUniT_77*mIWbv3Z*ioIAfC3w^1aZv8pcQj^r|Q!{NnsIt0geR{#!3cY!G`{4;xJ!|b=A4Lcr}_=ZCyL~s3#<z$wkk0@8a)?1c@QWs020fvBHyvuph*w-2jYglU|ENC_Jp!w4>JU#lB)$SF!H)H1cEM{xC2(P@f;^G(kWHSbKO1RmMTt87O+jk~(Sn$#nDSaI%FB2UMlvG>6Ie=jZfM#b^mH~w|{W#mFa1o*pytJdj><%y?RHEtSO<#1hx#WjMT&Lw}Rb&gMbuabq=)x(bx5{DuQyYp%P6XHx)TanO`M?39;P-%fGTFh>aD2(vLF`xxPBm3cik@ATcjUw)Xw}(Kp}702Q+$Y=aj?GnK!boB8NpfWgRptbfrz|4G@4p{W|bj<TQ)!3Tx@S0Y`hiF*++6ylW&JFw!Bc<3N>pP9u}XDW3M!|Z)n;$n|qss+~s56g#&-pzaD4`=zIY{)azpTblWm2LQ483?m<SS7I*~;o@k)yq5-S4bjYkQwn>NO-P6ReLqR?26F49rE~}1BXa0pjlhWO>CB~SpKcAssGKR^(Qc)(DeJD&aTJuAM2Ro@iBV3}f21|f~yJtb_S3?$OpWt95;x!x?)i~V=tnOanP3HGEc)LQI%n4JVGPVsUg4Lm2M&!r{3)Hbd0SrPW*++V)$Ru<3=`^`4>dhOlal0OUHDq=LKb!gM5rMiqzDB8XnAfuh5j+^dV|kc!Z_`f^nGkRWP)`}{G>Q8Z07j{O{&RU&H_^ZzFaD%ur3?x+M_2V8X%jG<m5)qjLrn%-2ph2Th2C%SHKb#xFi_0Z^jR*_xUu)A|Jc!>yk?jF>koS^$_KLPJd9Z2yb4Z$`>(H;qCK;u{llzCcm%#mm_KJR#HIDnu;4zLO{A!YldTjo&{HJj<QBMRZDU8eeB?c<9fft4q*rV0mPM0n_6_vCj4|4}m)A+cTUnLJjO9ab02yTU>SPK5bV}weZm+wJC+!n5J_lHcg(U&=1LSViGlb}SuNtXOWjd=6gD7m^IPyS8-8nZFgam@o?4c_jj^etUPaI557o4*XopY-%0=O)s4%t|<Y>+J7`9-H#koX!J`u|ta;hO{LrT#%w0q-CBxLE{8g=Qqb4VJ2iL>Xmclan;)SJFC6o;h+_UB6<jf<11KkY?&Z^l_Bv9pPSK46YbBBpLoR>49%MHnfGZTErym?P`4g54H+{u~oGWJ_?5PoGK)pGS~V&67&Oc;#%OD+@EKeq0kXH2v5n|Nc{vmCtHh!`0QOp(mH4E4z}oCMHME*#Fw`ZRy$po?5v5v0P<-E*nAN6;olW@f<sIT`4Mza_I8SW<|$nMdzSR4i%#qk$(<FEF*w!8Wit|WXY7l2up(yKnIeWmlnM$@Upb0nlZBu8E`861yE7X{fdu+Bx{z`9a<I%P03A&ryR=!F1vW&+R-uA&VRE$EzDuaERn;{+P)>zBk`Bq_Fv9JFPBbq;E0gk!1MZR(DbmP)`_qg2is(pDWU4(l`;}C8%pLJ~G<Gu$F9b}X(fHTOuF#3sz!w69JM3G?a5GBtYlR;^pi%sjHW4$*t6{v1#_mPLrvYuDB^*~qMpNZ%%oOT-OizG7+U?Vh34NedJ?@5Hv|Aj;R|h88mZ!9O$OpY@(+tv!WsTDIFE+^UxV=alf^Nq~&t`30z9KLwH4<GZC|RE@G6n^y#=UWbn%sIvv7EGx38t>Fhgd?Rf(E=9?W~3<bQ)(#{felGW_0f(MFGwXB0jw2!l%d83`b~#<Ae(wt(|TG<huj2CXUnGGdDK^OTQI+%JAR4DB-1s@Dphbc2s*!tsX{Hbx~UFtxKLOlT(KrB5W)=67fIj0M0CnP;HKW)S3zD*zbf{ByDt$4_{{&*dj+m+Rb4DtuYj`5j}hh!nE>C@ubufx!KaX{H)S`->yg`|2SOR&V?DrHP)St<Yy|9kTz0Tp>0YA%0~;&Nznd%4=hRs#h3IglOhtU{^9UYIfmhjfU{XD3<17?dKIWhLAlk!ND!>%=6x8aEa7IMF{Z{7uGUYHAc_zuH$VZnZR%D7v%Y-i{eudXn<w%mI|Znm&1`h)M~N;~Dfpv4PvNeWV2j;wwy>i1Yl4>a@@+-3&U6^VAEyGz>TS6N#kmC9UHu+`E841`3V&D<D7A-D@<`*?e7-WVCD#wwT?&+x>`BXgc)h6Habvw;Tx{JI#yhz@TpKJEWFdUHIN?!&IfwyljH&?2Cu*1Zlz4_7E&n1d<s0LmU||oH?Ea9etbt_D3v}iqaU{krv(Uk3-U<TZZ2^l2PWd&QgLKI*H<5~I1a<w6pQS8bv`93s>OTa~3;~_{SyT3*7B^Ma>orPBflBHb03``bSq8k3V?nE@B#ASNbF8I8k}%4J7GG4vXVh061@c}Jyhp;Hj?q94#Iym*yrdvO@Q!La%)s}!LD}XH?h=b{UR>X8eEz(C=Yh};M)sXL88a0+7QrgONlgURY#?MxDW#N>qFiYW+9QV<cs^KE2;cz%0vQ6)Gt<TNOtBokHcXCkZ`gtw%j!;iPt@cfL(wc(U#fL8>*=q4WXY5Vw{M@7Hf4+#BX6$Xt#Vm<-qk+3HGim`-0*IE(<GcGT@FG*6_NqLs~*PP{G`THsr8ZV1E&wAA5L>VdFw6<U^*}yYQ$P#d8o7Y^nK<u-KK>T@5krN&u3|(%3P(VzUAXmjtP-^wfxOz4rv|lsEYm?Co<LS2Q@d_ZY#$ouE;gX@;hYqG6Br61*NVcbjgHV5Kt-lQSA+X{*#;6e7J*~zuR)<U$gQwZElsbU2dkTNl#|y<wjR>)LQ8M2?a1A3P>LP=kvO{lby{eu$IR!)n2nTDjBTfdoDgl1(A8YT;gXkwv4ScO3If)4eWSwZ%^feH2aVfA2O*C1$)vlE!jGMl+(@MaKuuUEHiOAMN#7Ozp};O@eohGowTd4CSu>?t8cBVtrRwG*6_SP$CatZQ4TWxRjP5K0~>F{ZI-?~k3Aj^YsiX<oZj{tWSF#|Kx9BJ$u7)#K}aAzoDS!|aip_M?@eXT&4ad@E$4BQou{)@F&!C>mdx3=^yaipzq4E9-~wbRDN7_pA4DCCjc8-(Uac`*Uy7r$n)4l9MvRg@hLUA=mbTTHm9+vVq;N0y;^Irj50wC*gJu9E#A0jhnB6X3x0Q_*r4r8^&-GSa1c(R~L;-|g0tF>7MWt(A?OlYK<}$7YtT`1ew*d4tzFsM}nk7Zua(bdCM}wh&D4X?kq2XeJNl7mu7myJQcZ$Qt2xbHawV|es49TsOOh~33aX<%!yw=rM`~M0Kd4`b=Q&EYWoi(=91qB7gWa1Da(<n|-jcmY$GO|uqD?<8^LR~m8r&Ih=MWd*km`IgKkwRTCBqSI_3?&K_lkG(@kxoq1rNY9POei5t*2z>k#|o5dT5+O0Bf`T?>)9<|x)v|ZCX;1?yqOUqI-(FEmCFz#bug6@CWLi#grX1|AS5xyRSIf0Idl`r`uO;8paNz@RA3gsEJxN6iJ16juL_lFmL#VvA*B}UU>zO0MzZrtI3f(!i)1wll8ATGQ>*}~@Ca#BTAcChmMDxDYCATcGe2|cUoxj-yWZ8>vUgsp-798gv#H{Q*p?C$#jdZas&geO$VZiVv&T^nF7=K40?TGIGsRO(99bcl<<_ap@D)Q1KkH2loT6Wln={PBToP|S%}H(^=jDv8(n9t)+fRq{x)~|Dt|D>!iywhltEy73?szty*5`CC<(=Ay*VdDbnLl@~(^IMi5=|G073EJP+R~0(?FCusEn3dT_Eh?8H=7KL%>`&02~FIHj8`=|8|UXSUHok9{*LF}_7kr)^=JLI>dlrrmvtX1Dtp}=v#F!9Cmd^=<vL91XAddj_ABd;VQ9Hd>lbHq4)|nfXhdt#7-=#rIF^Y+2G9k~MTSSC1gFd~5p|dq39P9CB#KtFCX2F!Dk;%aiB2SCLJ<~KER~z4%Q9wJrkgD#p@xeHlpz9OfD6z@bbu#Ar2+!e16zT_Nu{DZDjV3fVu-pR_vs&Nv<&dUO%yic#`f+`S!X``T&h>P59?I5c5#+jCLc^bJjF5NicE-Rx<*DyO4h1GjMo>94jjLHnh&c)!_NwF7dNb}gj|#=kuH^F7`jUo!l4ur0~8e-)CPw~ht`?CNDBp}IinEZQn6TvWc+w};MQfTTv((+%tI{@r8FKQWh%UxVbkPsshr5i68Z2Lsfc`Z-~%2amd7f&cq}Hem`D`jLsd*hOePZ$jqOUyM!tm>jJ0^Cay!ekaMo8xi6THkXyqfOTCY6Ll;@Q!w5q+=aHYmDbs1`#P{~oURc7|gwioX2gj90TXW2e^sg@C$C|Rm8x-xF&jL3?p?YlN{*~}$~fBftH?Ox@-lwuk&C7HvNNa=cU8BvQwrQ$FPgji@IV*-;TQ%J@{h)Bsrg$O{Hpu`5+y3Kqmks!j3!0fYKT9?gAlvoq&N<CcZ_FMLDhp<MFAV{GE3!)ntG@L|DJ7nAbso%DDuXF#KU7fK;2Y@b?^Q_tbtPPPr8+|iD7yt?RWCujR#f8NH*GW(7_Elx(zx{RhnfjZ%A}A;#CEYF3crq|(KpZ%LGMdvm&+YrJ+r4{h9?Q>#sDojVfuYI$;C8w_GnYCpR9x*>vOjNjrt=AdE=0@=x=?@ybCZ0!(z6@$6x-)BUMEKfM`&Af+%(W^G^-kKerNZ_UvJM<*7^#f>#ZAlFlaP5x%?j9-0ScD=8d^e8^1>MuTcg_LvvwKfCdmJJ)Y)=$E~&3wcX9f*-}41JcxumQA2Y9Bf?;T!Px+HBn*p-iwpu-crH8|APl8aveV%_r&n8fP1CtoF`pOz-d5N>c=+(9(T*fQ!Gpmgz|utkn?evEpk#rhR8kIG5%qhMF;NwJsrO_1r@AA4=C*$JXa3HuEi?U}J@Gp8)`N#f11N|s)SOP_pv{Gbs6WwZlu<zE0+gZc<-Ypq-+TA{ar0N~?AAPP_pNp2@qb&5r#tMN-E>v6yU$sxGN1OctR{L6MzYS<@acd$8!~KQ=$6`zJF~wTcik6T+t1ea$j{o1`28qp=JEP(YU5<x*Nq3A-+i&B?|X=RSPyA{2P5i>*NBd7h5!VBE;JgNlUl4Kl`M^C1V92aVE`N&kVr!Unncf{JnueHv4n5>Ykg_y)f&l3QR+{CEtM57m!f_g#AbusiaFhD1$tZY<n%sOiRiGhyT`&+B*h9P);@gDHepqHGss2fs7tZzd!_V-pduFg@n|tlWw5zI`PIxUTA^`q0;pYxkaa4nTck+Hd3422;7ce1FFV}hL{G#)@<&~@vd~R@4~MV1&@wc!Ml9S?e2^Dcvsi#5LVoLkLFj4+2e6&M#jYp-w?Xl6UMV#7qNAtPRdlcb7PQJ+Yjsx*?`1X0nl1)~=IUPK<D*>JqGBsLPgP>J;*s@OexRgYlxS$`#kC@fw!rg($Oo7p*Ns~==>AKn&D>H&6#NB%ZHUe>t^fsm)QeE5AW1<i5@X#ws0gNImhtopJj?WZX+=c$Tv>=nXj*#G0YwMZsd1F_h*5Q5VnB4)YfY|<@v8VOx0aKqk5{QF;xu`Ns$mLfdOOk0fBQsOGqhI;xxEv%NaN8CDToCct?ICu$(#kTijnmu%GuQQ`*;o|uSdHfWRLLen7^UWFQXoilTRXgf_szDnKvSp4+YpSZG<^IM6d|~T@Ur>kz5Z>INyTFWod)=uj-p&dF|`5J{*u*5DTU32k>A%U|9k`FJ8@nUn$G3D3Ah+%wa&I$p0ypncf4i5DasKac+G~35KBT6bypb0$6BpV#J|<lhY_IN~Md1Yw6f~ud>q}k-`eY?})Am19H;iLkU}AyU&c{B`yM5hsg1X4e>@V%Cg)q_?>+GvJ=#fR~eb9s&OB;Hm(6DfyyS@O2yqY7$b!7n77hKuv>v=kFj2(BFNFQvk>MJ)!^OvxuufxS>^%pW&3--ll!CHlO8hb+0pzMWe30+Yb5xYUpz(Zt-fALrxFY)#1qlK4zraVovb4Fl%P`Z>1gJMMIn|9<Es0e!k#7@5p0N`)PYa&mSGilBE@Jtyaja;5@7i0Ql>Sh4Y!)$&_#tjLxS6`wdN^92nRK1TZsIYWlApUiTIYV5P>l3TKY-NF)1?Y&k5pFd$r5ZeMLKiyEgd$Q!MpiK8DNBO}??R#ch=1(<W)X1f3+{2d<+<em5xt48Dkl$8J-8&?tfoC<{5M6D5e<a^0ahYq6W2IbBjOsmr|sd;kMkgMNG`c1IYgrO>~Wt0$hls0@LZX9Xs{FmehYr-XGkyX0vQPm$fm-R*0Lh}qBPmbZmp#6Ry4;ydjD9`~5N)t05!F6uLw3z-FzK*U`;UwR-48P}b6N3H~*MU+9UB9*Jc{cDm$fNzxYUQ{d~pESSnR`lj`iHZk-#4+>3Ab&iQ<L%rQ3Z;p^p702ZL`P0!4NZviL%^F>_WBraOd)X7%=1_h3*t9tu-FrtZFn5Q@s55I-oEzgZm}{+bnab2s$zeBJYJD?Z*nl}Comv^puAK1ojl6Z`CRdX5PTsI7sfrv6@bsR$TqgfSiV!@{mf=^RM6nPW%vU!C`A>K#GU3$O)3HxNIchi?G|wd;T>}<F@w8PGt9aI*&xD&ACHAD$Nz@r+~;W5Hdv|Kgrb|Li-j~Z`AbdFJ~zrXIz0~Wq7QD&0%+R8xeb5m_qV$A@Nc3T+%#7{JNhbNq(6RkR*pOJ9xEL1(j3q5gly*uJ^cR(3{%6`wZ2uHq1uxbPEji$D0&z7-xMTv{e6OG5i15QZc89QRIp7PZJO!P7UH5y*hiX2u$iN6t+#X7#a+k|r9L;vjzhnIuVOpS&ZlB8pIUHAYO*ltpyZ&S+oQBVC~5CP`W88Z#u0U&8Src#UUA<}ngc$c)@J?a&g%J$Ue>J};F5H}uD^53b-kg-XGoaAq{&TUGJ;;$_E^iBnc?4JBodGnypS7g?{r&gYwqpM&6owM<IuC;p%<kI627Ct^BDl?nO}KTrnW|iL=y}uVKaqk6Qkd1Astx#B}q#aOqw}1i?4X`){Wr5O(Yl7u<ys<`Tap$K&K(dpt#vOQgBj@R=|8Jjbnq^8s`j~&21tJLlNo*vR;InesuBk#6*&y6CuWNPaPmjJK;61MC#BCET<I``6RHD?nE^u%dTHioR&kDMK4#k)7zvAA*!l<AZF(D{H?g<*n~bX6SN9Iq3}M@rJN3skum)A0wN_I8}ioRaE>mbP@Oil-7{tS@A9r#SzLD^GR2*>!IiYEK7t1eH?9&}xU<B=o%L7=<m4<e`Gz(v(uyW-T$GHBV>Z%srjdKXP7wv^@fs7S1jt5;$g{RS(9pLydMy3CbIWLzhQV=6BIZcB^s)FS?qMIqxQwp5(qe*_>v`iaMn#U?g=;dA4s1&<i!s{pDsgzaW9BsB^DDWd9>ZT1U<}$wCjWYo&~3`07*rzm6*=Td*B@PqB2Y<2F-JS}dspRcIAc2GoS~n7h@RUc8XVhIQna)5D>zYPW!#4v{(7$d-|(8G79}bRv?<Lp8AzR6)9~F7Im8tfjQT9?7v;jjjOHjv0(wCQ!?1<qp>(8=Z&owk=9L%CF#0tyG*cw_TI-NXK{AR%(T5>fVOGFKo7Cy6LZ#vKhjg5ZCCEd87EvZ%;xzFlDyio7TYwG{A7Xbt4K1^WZ^O?E&r)!(n<FF+;j+*gLbFr1#@1(96uw1tDrqw4fhZ$J2|x*%tdPMM3syA$kM;D;wa8!#x$zQqPm&8Z*DH3#`>WvgJ|(alNQXB>+aJQXUt{oaV5*16KIv*8)`ZlRlRI(5h*sjg_*#E&Y^}9TZb}-umHRZd&{PgN%ax8Ln=U@khe!kXEAMR;`=I=+mPV|e1|HU44X}WPy9yyK{ILul`3FWF0N6+iEcvX=H_<X|*_<Yp5HULxiLplA5`*zpCp1{z6j?40_gDK|6lpdKE9^vPR+Lp~OlQo8St-8v+Wk3jCHZ4qf@w%5EX_t<?OxXD2v)VR{DPMbK&VvHHVsp|%1MMJ3nATm87<*bt!bY_lDoYttI_uaDSrr~pnA-`<g8T_hZ_YAvyw!TMHMMv<HA1~cz@kf<PEsQfMB{+4z@VeiF`C)@`b9~6qw{*7h7GqSP403_L$Hi=<<5h(Fc7ub-u06MB!P7&xPw70zxAUow;Ne0Ps_UnktwKYqTZd6w2aTonLvaRmrrBNHbFP*3=P75gu)VDrstdq^8GjAZvEEzoJm=_$N*;W!((t>ml>#y%ii$?=B>56&^6!gEbzN!N+ctMdp5;wwZEm3#o~2i5qF0jZCOEX?r>{_MT>jD_znoX#ukUV6rd5HD)X5|JZC8B)1dKka5aWc)%#QLDZz*3@lBYh+SmlXk>MGz&!Qx?wg`LZTZi+Z_dkQEjRH+Ugbb}Osga>T~G)E37`3;rG2dHJ?!E;y8l5sD2Riq8qv!?Qt~fo6|8DY#Ao~6JE71p_y9#L532<j+3wL3uAxv(p9=jM<kS+BlCT?o%e62n%g5r3IOrS-bGfoTviMtSKU%<Ay)ETf!{mjC5cDX|xYyWA&6-I;(uh;Qb1os*(1Z>OAhDcu3bWxw0a@g(g?hcqA_P71#zVL+(tx<9O{&TQlAT6NOYQPJ*`eJ95Oxh(xyAPyp8c8wV6}I8YTu}LNRZK4_7TqquyN)%DwkOu3Px$}JAJ)TmGJC^$<l@Y$h<~pNBmRclJB@3HsMsg8e4ZT#CMhR)7FVzBBUnqx{ki_9?b20XEzB<exNtI@)L7H<HHzC6@NkS;#?je(co46rnt-KRxx_SKGa2Xi&2t2GEz)00{txRA_oN><ZOW-lsiB!@`;gwyklp)b6;d0D=mlqw!M_EJFznq-I{_ETDjfTZwZmlGdX(DNTLJeXn`bddUI=?SQm3-yXCM>AK21b)RH>V8G!8L>|Flqx%7~M@>uLE)&>P)uW-utWgEX%bgreK#GSZmvj`u`Uw0`aUdjnq1n*|$Umxk&vcUC@*Rq0iB!M&3D))e;?FJ&u2e!htC$5q4%*UpvC&OHe71PgGX~U|dYPhfpjxO4J18#wZ(P5YnST_$*&sJqa$KMV5cj1xMS1GiPRB+bWjFjjrEV@ZtgO38N@)QBTSQ5lQuONm=;<k+>q}DN?cV%h`StiOQB%;E+)K6g~pVaE(***ipJUth5YKjxK2`r|@k|M`qaj%)!eL_VvY6|Nbyjv*<%)n~94M1e1Op74_5P^)|WdD=G|9J??i<hPo-P2f9m(>%8t|Gu6Jh5@7NnkYBU<GYaW4w3p!t@|^AxOs+?0(RfGp2#Bu@B*wi;8C%UaG%Psbb*Dt_43uoFa0%fN?ljQUkyxMkcm;tKMo#j#l!sz+IY{@A9SE?O<{LFqkGP<>kD+m5AMma7E36V0-Pg3a^5&AZdN{{VgSP<~cMec2m5x+Q<PzO`^wq$uM>xJIf2MpmOmKJh-;d{NIKcYbcLcc?!?co2{iNhhgCp9tVQ9D~|0hi2ZgFpy@Xz)Ji`iNDAu12U*PCUX(4jF}0y`3k)TaD3uy!#U^rQTPR~{$ecqDphHBCkupKP2%nNmg}{dq*UcJgf`ab?I*Cu#z{0Q<yp@C#8d0onZ3y)r3KfuETs!Nx7*#TYkXL36N4If7qlX-{d`)fWbwmEG!=S*?%FJx?L~`C!O{4VkU|2ryA~pH~)JIlXS|s~U&7Do#IB17NHki80*=fX4zqRSDedFSeT~`DE)G+p`T2)#U6pEf0hza)#rw@li2m~NmYUKIcHy~0VE(tIHB3w01Il^IX)WLgj$AtM6QM1;xx9W+AtD2n)6==)W48>caHFq_yHk=M&5{_ayxl|hFwJ#jxNdfI+l=@*5%xYo>??<5*x+c!x6woA`XMkSb^vmMcd6fa}d5&RBBiM$I8V_46#<)&~qnYOG;ydOFoZ+cWKUt(8U@~z{H7Dr$vD=_p$wQ7+FGf2KgEX#yq79i_Kr2;RVvG(0O<;gUDjk7+O)Ve(Q-SdZY?7DKr2<{z!&eslM@c)I(w@ZVomrr5{wHYK%L9lIIGkIdjiU4gq|C=X>LN6B5E1rH!8RLnxqD-)kg7%dc8B9SGH?9Wy$Ingh~-ns`tD~y9*IR5B2M~4(1k|PlVDrWiORkz@u_lD?#dPs+EUJT_ygNIi5R$em6fhVKCkmi7vCU^=fZ(|@Zya;*~)I{qULy7w(f?8g}=Jen`$6a-%!vbzOvAEaE!VuNyAo$jK)x(V}aSYiD~hI(_yLf1<v&2<b3%jH5DP*q7PNFc;q?`Q$o>|7Jkm}5FAIX22_xT>_DUARH*?ce|>NU9L5nl1{}5$Y_))s!Y^wD92PEce3c<MSV3@DBEx_OPBB1ma7lX`7T2G6XjhrFrwfOyu9Gu)5_ZtvN6WAh^;R+D063Mdk-%vsIBjLa&gj}F(G%M)W#hu1v?)&77rF9#A#?nMr4)5M5_tsu3(FfR<P8QVg$_!P=2E;cN{7j40oNK0`GDFmX-Re4G`S`<j2P##s9HUSt7H`;AZjvgG~z?LC)ShXUa)&+?yWkAxrguRHVG>&!q8H~;Ejz|<WPkwL+oKSl6F1Booyn3Q)+w1u|1vb#hjMuZ1Sw}O|_Y=R_x-3Vw39bZmc=@Eac+@{ge)A__}RGn2F@u>{v+r;Gegl&*@+vlqWkgAFiuiLn&ZinJ#v)yQ{M(BmS-2+D3aZ!Vkp=+_Fqr`q3EoKP9oK?ZKBc7J(Q8mYJ$hjY5Wh5Hm&JTa(h_P<q*;)~z;>zt$Js7_hE&ClG%iZSXU}C{3-d1mtj)mp&?W-|i<Y6pU1V!qT9eeYbYcmR#z%#g>fF1~?u@D4%|qRxQm#6QUB4ZAveU$%gZy$vX@#R*h5-BDg;)(FdIa=o8DYimL1}MvF)yE5vIQ%z!<I>B<TUd>A%**EI;=qC8p>&_B>MY^3YrnNO@k*uy|m7ggp!Ppx&Nh5UOyYRr3+fO*FQ!S^Nq>qTlD&I<67+SgOuwiW^!=s-e%fTUtqZAU3Xb3j{dFennN&^%y?h>*$(3F^2N9g6W7HC#$NUkaXZ`gd(*osP#d_1$?xxk}IC@zWAhlb=mf7jJmMa>ynNyl)EiWN~%sEXp9n<=@h(0!rkpn8)`RfZLtP!@v*OtHTWO44v(WXpRcj9kvYOSXgxkq+^qb$AimE9yBpkY&79WNwN871Pj7#*a4QCz+uTkLhpI!R|YF&X_rCx9ew_SYmu5*eUf_#c>9N5Y}q4xhSYEkWQ<D%OFMVzt)0t31h^m4*Bq6;I70hv)tbkMV@U|7m&$4^{y$M<9h`U*%-Z0YH_C??uV1JPe#RRbrYY_iDx3G-WTYb>_Hb9g4}S83vle&B!dv6@En$ouDmoVDW(|k*;z`kTE$U8J0$b(H?V~6i(9>p7m?|$@>)9&KEy+u*xhb7vMv-mRz&?E9q$^b{-onb0V+V&>7Pu5NiIuk@GNAy(GeBw%=Rgo<t%cwY^%1B8y|xz?j0dXmgW$%_O{#7wIxBj(6-*t>SjI^b#hR(Tr)1lQfmv-7AhJw4<%8TWZ()FB8Y&_Uz4r%=wx~&^2B7f1G$DF1I6ikz09I=EgXmAXOM8|*gMd1?k2g29PATf)@(-f$-u<;+y$F8N-uuJ72xuw_CR>h-dNH1mL`5lwy4l)+oQ8Wd<gR+X-m9X;x3$|uyTdzWx%suMe*P_to^K+AJ5DzvWc&p2r{SRUr$xQPIQLtH96I+d>r#9`9LIf$7b6m<6<%`p#v=VGxWX32>jP?M$P4d-ji;CS!Qncc%CLLT=6N<l)u(hFgA&~8OGO#5krQb;J+bVg24r9pH=-WTZ;!Z|njL1Z|Bv)J03Uf)O^FdOFCE3bc7%kTVyb=^4glq~uNt={g)E{5EZjuNmwRnE<EEJh{v&4|0*%aW;cznIK?!*qZGfZJ3dZyt1iBXv>k53uS2P_1JOPwSsLZ*Cy}Gi!QvHTwRke%mNy_|y2qPC`l7|dAXMKOoF!2da%pStI*#xQw6rHYV@&(|X;-_r^X)Zt|P*FRjg1Sx&Vug{<>cCjdld6(%9+Ej<Ajj6@za9Dmx5{_<49b;yvQOkmHBpa!S+dVA=`L2mUYgK?OD$W{wprv>9sA>%<1&Ia(L@V~2b73Qj&QHiA~Zz%M7N;Z4KTv$m1;I1VC#w{w%6I_^>pH?4ZV(JI*-v{zEG1AgV7#Q=u4ZN!fSU}EVm}bol|f$X`hH+kueBH33t9^O%E=LP&#kL2xY3FKm}i;O3ttvQ@!VS<+4TM?<PYgiaF3Gy(3*aAmNj7<IRgx>-GzAz_udAl)?j^XA&Do3a0cKtUJQmNIEyAc@UlH16b%gAx)6h`*RAyT4s6;=w#r{H_hop$V%8SfiSwh#8H&+&|u_>T%k8@iBzmZxu`qC%Zx~sQrgO#9pe@Q`=6$>$oeCbWS!$pP4y^1rYYsRr^+{?xK8~qiQnnyQGh_hR}x{AdC5as(g;}!q3_=zB7~nJfYkR78Yo!5)#G(SmVOLWeVB+y-m~NR#(TK!#Dpq0@NHxc)FHRBv`3;BQ885_m!zQf@-pfkqrAFqcmh(-y>*W?3`2f>u`8V>(*P1FB80=(KzQ&*&dFAnCt|yXSy7NlNh7G-?Jr>R(-KxA%oA%?IMxDU29;^?zKBiP@)+`>$?stGys{LiK94wmC8E%3x$?6DZHqm4K9*W<cp(r+P?SH#lszIF4=kg2u};>k$8}S`jNpX?2u`sAUwK^u!<zdk>C8c<ys~UsT+9n(NY{vFdMyF65dt#2k<<oGXk~>DNeScB{13U)z_0+jAc)<>id9sxC0^Q^RMf1``g5V8+HY6uMWVLER%Ks}Z4`R=C5p?on299jq5RjCk0t$F>@<;ziP_ZEq@$VV*>Pcbf6$D7p2Hn&X#kf(G%=cC98-r=2roVfVs)#9f`+cp<)EVLCS`;rok>jb(v~$*b(X2LAN`NKDc+F=+tF~~V^Dku(P(&_{wS9g&e1h<%^CSXpT1SqA-Pn7!&z+ti6}-~qp>t{nyxbSS(k=6C*FahnedYJTj_q}Alf_fD13lrdnH7}P<%Yhiqiw%<IB8jNAG~sJF5JhAU|dKI??sBH}q}zmu}j7L5`yT=z)hyx_DGC<NI-=Lh&7@2c<1a8%wbPGF8hufQ+|DQrE7m?}cJ%dW%3Fxnk!1l~V@;yJx-x$YW_fH65){na}s3m02TkMhL{Icd?mzXRKw$BmyjwN1uZrmZKnLiJR$g2TnowYA#@DC~HXvjuqrA0l!xwnZVh>nMw7*)wE+3wtx8hE3V{%EOd}OG>gk3W5)v)T<X1KqyT{+o@$B+er99{RLXl7Aalv)939|>7b6fem|O+}<8HtZ!@=v{^0UxMQyw_hvN~u5*{1+E)~f#W-3!j+Ya-Ixl}KgF>|G-W?TlWa%O-iG-nvs3Bs!{w7jnBmH4<Vfj@Islt>||>rG91(n(f~DRcJJpt3)>)Q}PJ0%FqO%qRbFhJ2s3Pq3H5B5dU{0^JotV&}t9pMfaL^D-J-cuVQp?0qp<$F)7KxR0E_CFyU5<*bnAIq?e=`;p#2@JE4Z^_k<Wd5q!h{$P{6I2=<0()Ofkjc9zss88NN;P3ZnT;t83<5n2C>qNSEPCk@!iP6~U~rVs}5p*dk<fcpd2C1ph=SMlMHf$kmEpu+G0>0ZihMbe~@fQkcW1eUr0JLa9t1wC`*AuFJuNX0i`r`|L0Q@Zl-_SY<io8_&G02Q99;dapB4xx?Jo9I!T^q@|7vs!4z9w=ajEb-&r>#?M6WLWhL{>Jq=rl~bAfHCh}E<A)L+9CAzu?3znk!3T+e9yzB>|K97KlY2RlNma3Iy%@>F4N7uOL5C+RK0xTv*&pRh5}i*rtsMRHO^4M-1Jyv6!O80Y({VMyp!9YqEKsW27IPUA`e`HU6FteUq)C4&l-{bxS<O%%z9mfDYFf69mL?jz_1Z&CxD=pc2KZ27zMRYLAxmmO#F>GwfYVoZ?ojRE6Qo?JE4W2Qg>W~7ia>-h)fQT$GgeOlB-z57G9fpfI8%T{9uxkot}wys8mA)DLoqYr+6M7qTNK!II;%W_AzUApXq$G31>t;MzbXlx_+gZ<W76+eB{8qSqWoqA%i#?0*7*QFs8Q3epnZq;jBP0v$CWhk66|XG@9A|;tGE@cJbq)4i<=+iH@IgQ-XZ3p3V!St224DuT7IN7#E#}bB!NUErBmY8_fL~gP}xIG2O7+Z0t2teKJx|_!YY!tU+~H&}?lov!R)4Zve$7v(gK9)$P1fXyaFd&c1%dP|K9C2c(PsN*B&eeWFhywk+aLBM8PKVU?(wVZ3sHY14*F?#({^RzCt4m?fAuRzE3#Tl$_Ydp`VxpbN|m793dCU-Z#~*Z;7B#u1yoPH3n=Jot^oD3r01`g!7q*+Ip*I`FVauk#WE7;P0b!DMmF$X;Q#H)8S?p!ukHi}e*B8W7lbfyX$*X-kLiQpxXM)tve~#i7jdFA1-j1>iu&!s>!HwB=tiR_7Q)AJIeWADKq=e%rB*jVm!jH@|v2)4G*v;li(OQB4<VaM)MIyiaY2v1I*n#lb~ve3-1!QS(zZI;+XO$ndu+D;y;janIhN+;g3O&dWLgIUk$>4AWM1zvqlQZedFUKFX}iBWRh=5VArWBhM6sW4OwzM2kYBqc`hKHmppP_8O=PvT}@0!@#ymC5*CKHPt*WT-;rz(8KGVNYw;}*!*xsYS#_L9aPkt0}oOd*j&Kq%0PL8(g$n=(wvmiZL+H^4ufI5j{0d`evl|@Xgl)ClYe#?<ojSx(EQfPxwTP{x9M*w;p9MQKr*{JNTbDm9kx_F>8IWFzI)oz`)r67$X7CWPQ=13u<Z7}aV_;DLjpoSV-F_pvoa7>De1Nu>j!P{{#r=IGF{!W3H7QnBp|OAS0UXJ9l8LEZZ`G?%;t+xbuQHbr~mcM3`NLHo?3p9-A1#5eya%(bTg@!4Y236K52J40w6NRQx-4^#cJFDDs7D|gjH6#et8%DQ{L|l8f%*zwa!BeTIz46N{g7OnlA{^$>3XFyaRFtc)iE}4s3gTW1E+{q?5ZxZ3M7MRcRyN_^;2xd6)YL<VXSp7pI(jF@Q3^rMjjTh<3@)<>E6qIqY(CbTJ!YwJE#HateeKv#ejLrXMBb*xwXx@SxD3&uF`(tj<X{4Z#=L;G{1v2J)m4+5oDJ2jSeoeOGlx(1|;?w|ID-F2I-6Ja<LYc2}h#<O}Yz8|M99#kU`Y{*?G%0^n6``dw8KcI&aQd*Va&nFDd!*9R%hbp1QtbVTewhJipdXAZPo%-M|z^J*=Z`sqn@$*t$prC#^8@(6Rwu2p>81b&G%*e`9gn4*0(l^Pl<@IehZxJzK95!t0d>XOjh-QB6Io?Nd*F;$@yqp&HV56(5T|CGTfl!K>+k*#kFb}f$mt~e0*a7fwc2yJ4@V$cz|Vh}x+Za?|pRk=Dt!MLk#$CB=?W=&Kf<9M<Ze)Bj?*}QCZqm-Xhx3@7z)%KC`@uS0gsNe&l&TeUDr(ajl*lG)`%j7Au9z_@-k(j2A=iAk*T(kZh%6a=w8oc+7p=rJS0t}?b{>|fyjBwVOcGL6tsJeW{adq7U9MG5-$Za=mEc$OOeW40@jD8TN<*Jul6q#m19S5OZJn9E=OdLkk%H!or9qV0=gVl2d0c&`KeY{Hu>eAj-=>WM?P=cV&-n4n*jIJMOwd?=?sd71DGv(+L8#T4ySDY%Zmcdm)As>tA0%y&~;c~cFI0_F>?paPB<6{TfpAYjx-{a)T?X&3<yjIS(U{zruzWKuO*a?JW=V`t<(t3mH0>CogHC|oqGg&Gg@KG|!e;`9-SDcKzJ*RE3qBZq#Q3{AMibztyt1TZwcyjypp`4CkRnq8ui?*BQvqNXICq*X1g8TjYEv%EH`v7Fdg=gM^QcW3mhlStJwo0rR8|>oPpcf0|-7$SQTSULPi4g4*G=;J$SYB1lO&<Y{O=kwL7KLibX7@{sD7HT%j8^!ptSjnplvz0y5*?r{#`*NX|1c}uv}jroyqBtf>7F=91x9o@HEc{L@+t;9_#B6cCz~}rB6AKRCv=a0oyfyhPE2Mnkve)8B4*75dTrDVJuHT<T24LhwQQAx?4YvEfj*3*2N!qD$jLD*5sNpFpbdwa)(0^$;jEY}G~j-~_X4hFxpq=3_hWB<kET{=9|e$UVa=&l=!8swqoo+=<S9qQJY_07P{UJ6z)2(dMgpX0SX6EIF{vdR>1WTHt{cw(y+c2<s;{BjjBOXPIkuoOa^yABgSe)!4@U0I;EL!yQ$Op8axFf!;v0g0R<RLXOVKrk)C;Uo6jM)!8B>f&1<=!r=yJFUc@--*;*up77Ww+yd<eO$RuOZ*^o2u?8LDi`FDfQYTlsBKqu7;7b$Zh>Mxi1(U>)WnvYRt&gQ67Rzp9en=C<&0cN7-F-)(LJ>JTh{Cg4K+NjWidm1Sro7Afn?S7TE`LXcQ87SbnR!>K(0XNh*DhQj%dKlQ_PYQ)*gdfeq>G@qOaOQbX}p0y>xE|gm{&QMYSPch(<lyb~Sav^iyxDQS?fDA=GT&S^Z?vxMe&et@QSGoD(0jSB42ZEqpIGBK;9WR-WQ=o8l2W)(tKeL$=IJ3ZD6osMDH1w@m_0O}1M2Fj3hi%9a;Ulcb#(w7g-=wlej1@F@a+Z9i(7WxOU>_*C#Dtg)6gaT7mnG8{WPL~Hl>1>6Fuu2bqM2vR(zR#8kgmA?b~cUvjTq?UT2=y=Gz(1DL5N>{Y{AC^oKMDH=oSQBmEKf8yL;wGtia}eC_zp_+kPjRY!)UkI9;z_R1Nd(Jg0l=4f*jX+@Q8ecvR{YU>S<%_iZ9OZ78jXU$J|AAm5^6R1zDevzlpzry9yEa#KaITb&LcWJKG$WaM05PTDbj2<!Xnoyill&`0H<u2m7jb*cy)$~xiN9HV7OTR<bKkH<GIqIJOu62;*x{Jek)Qd(c>TgeGmBC^M*F2QFog-<!4|1!K-zq>^czcAk_XKk|6x51l$Ns5eW0u70Kw@AAgwfm9H8dhN{hKD1%gE>es#j&e0-;8iGisvhlq&7H&0Z8PvMA)}F<V~QZ>iJ@5uKy-8%u;=6P9y1rXwmov6yaKKn3Ia^$TEH^t%EqtY_^{ln^AlRe)YgHb9SJeR$;j@lpX(M`3uf?4LsvmUCrTIYa&iV%ww98Ri!fT-AI<ag?limFD4_AJeyu`HaL7G=+CFG-84g|zg#~nH=shel=mTH(yQ@fnD|H=k^PJy_ww75wmmU$ufFFAg2y84^=-<nGDjCLP@Yk-e>+R{<_on@3RKz*eG>R{WcRGLz-8nKP~eb_NiT6*y?zJ9`Y;?i4+A#o6~t+6f%JgA_-MHhr4=VQ`s)ZSk>w5&wUtiXbaZ#0@=;R&kqobNA$s2JR7PxUClWHKU}YJ4E`PNzg<L9EEBr{EXpSpJSdzem6%P27%|?5VC5-jpp=Xz!UqrlgjvbZ~x8O;U_2<%lGqN@=+GAcHN+cc;ri^%1yVG?Ee3ZFw|IYyU9vX}BZM9B9ScY1FE~ig;Th2e7TCJ-_eQFl?L^nl*fsE+VIPB|^^)wI%TxiC2tOw#okX=zaK2W^E4A7F5MJzQjg5v@_314B$GGL#m-Ai=uvDd7lNN6b_S{YlJ_^wn~ECI=9v5A{E3mVg6+&O#gJ+R;-p-;|7N}^Z|V$94V$;z-H)?T~PTvw*L*i1j`kUC<3YmR(vnR!H5t|MXrQJ>=b4VPF~;>?(#bmFSe_KQ558ti)gpSj@NmO7$>TXb|fp-nTYLnpYpc+LI&_ckBI9|yxM<i$rqu3R8j+f)9y3Sp`)f?U%h`(h4iPVS^~J~C7Bp!07a)hQYk001eW7E4F=XGi$3$i8>SWQLvGo>++fW6Go+Fd6mJV!P8sRTzqut_Pi!yXV{*B%3B5#=m(_gxy230`2YfSPB;bUer3hI`NLCb#*Q=RCXf_B8F`?Kr>wW4C<<L)y=k9i+K9TDSiM`p(+{zc;)=AA%07+nAp?_0Jw~K<DjM2DhV14Z>aE4KL(}1L!zgqidtSMh3C5~9<sinCG1%k=V|HfP2!iIdf45j@lB8LDN)in4<9iX(rYvyweuN3kqBy0;*~uSqDy~v2@7`&NB<aE9QLw@V&+X5?m(klX3H96fpEPD?#F`(FFyShw8d@yD`)15-@VdeKs@pl1$pC_a|cN&_XI-^_aw9Atjw8!!38XOoV_|X_V_RA<<?=zc_G`zgeqhr*UssMWvMP=At(zw?)4FiqE)Qtat#ed$+kg_S8n<sN{a)z-04_T|5^2j;~ohT*(R{ABxi3m*>m?<-l-7Pr-wL{@KQ|&l&mZfa2j!|_cic_D@e$U1lK|NEdphNMd(;1={*V&(QdOq4u)xGnO&RzRSNOK<KsxMwBVSybe8Y__J2UlE+yhp>%-M#P_3ju45!WZR@T6@qe<{{oyNx>SBtzu3mP`Cd@jg=ggg3{M7ZN#C%WlgAzeoYjX}a%Y+i<nb-x$e2xlK|Bpc}7h=f`f!cOb{2iG@F;f4O>km&@egQva2$X2hV>vgvjCdmGfV}z}%SE1wr6%E=g%fr4?#KG$p{+Gq8=b>yrSk&lV*+TmCvn##goCwFQD_<)ECIm}GEC1a2Awp7!xyn3?EnJF@4KS+jW6!quuv5_>Q;e2OQC*pjwKe$6fgPqhOUw3pCiF6+W`qFXV!hNBc(VGbO!EIc4>#CX0+g%UR^RpG6k0#_0w!xgx=knAxv(9ovX^=XT)q{dRtLuLuv@tAkgAyc4LLG5L^8Go`s@=bV}QsJ673OW_hI#W+*dNo+QpUTv^kG9L%`vJHir&TZtgzQ0(Y#OqH&4jT?mG=uL(^0%ZV{}L36pq9~9}rUzW_pZJ~JID{!niuEFnFrha8T-lL=py(s<Pa#GvC5_#+W5$MvOP6eb$%f<35kcsZj0GxsDK}>2YxyvD;gB_slVkH(bnwsmAQa#TPp`u|Gu9TNem;hxXCy@ZEIS)k|eG<{=>S-S!K7@nc52W_x#{}-m;#iG<M4c%bumx*qThtR`B$Su1KnRXjg=3pqukHas=PmTGxN0u=`r^sPDy}lf%HiS9<~>YiCw7(xR<WE_A>`UdDGEiuZ&a3`C(AL(JzMZ5HJtL<8o<SCxF;bZ@hVXk_7^AVr)a8JFp&C<XWqT%F;n7}`QR1{^$E}92wN+%J(6)<n>Z$@Sx!8&>NcD8!w{KU3z4bnvA4;p$6djr<`Y;d3d|VR$`#g+XRwFBZHQuSqEx#onGa$t@vMTT7y(p4#OeV6JT#U7hRHmDbOGHBAld;W`yP@4{y&fU8<<DueR_g8ZYRjUM1t^NOG}*gtahZ`h~ZjvaXLU*H}x72ytVg%qW^+-PdYXqv2y$gm13CzW5PQRzp2YsoQxZi<VTaL!)X9;(VZh2{28JEh9=D3Pzk7`2uhLTKb1}@TFv`Z))N?KIXvIU<&7u}3RbA;3GIb-ZebR-Xg9O%x%x)7D<SPSz8p{%4LJ`4ng*mH`7FCd?K1ksMI3sUWhKZeiuuVdClke64viJTwqe^X<I$vg8+zC1zXL2JbM57}k~4L{^EtX<n%Cm#2j1@yzm#4ScN`J~#1HK6F&6}u?94Ib5*H&chp;$z07vQY%d_QLFVW|xuLo>T&>m8S?0}hiYI1SKUl$<kWuJp65EkO)6SoMFAq&g`;@2JfrFc^k%R%;4h9(i^@l=^9`te(#eY%;Ayav7{rq$r)>b3z7;8>Y0SOSxbIv0{ewYHvGKMJS?2ezXj;C_G|uwYjo!K-PWFF-&bfcJ{QDcroSmsIBAXg9x_?Q>!5a}{KjN)Lnta08W9?hIN6x$=ogWfZI<du?Ucehi;p=!z#RI8N~Q5=zliH<H@t0imh}&eiY847Fqg`o7fQ*mbIlQ@-{uJ0^Ly3Ld0VTCW+OI?x)b`H~=?*l4>CT%A)Rm&@!ro#4U-4O28`hAk@lM|a+(jTF@fYNsf_;B3?s!BZ_v3p2?=vr#9LqqjP-4Lp{?A59?;Sxk|hVtH|S15>_#1Jgsc)`Jw83u2%<3vrs!n#0`L6M`Ue`}#0ix8~Yv>&n~|4?NTZ5&p`W%f(`m609IQKDkbG@QK>FR6*LCT^HJ&(ZIO5&^Am2V?sA&+saPaS<3}wf~q|-P&5fF==}5u9++~wBthbPSLIOsf5x3p;yDNHW9BU(DUgr-!8-Ye#A4<@_PN`8k1N6B%mbtY@cuab>GLsMT>gVW>Y%<$r6H6hM|i1;spUB+_Eu6D60pQLtC!^1N2)qQ%88a_TxqinaFgF*V5}`5=%H3K89o+}&QkNqUdB#Xnh4Yb`RPsU+Kw^?cj(TqL*fC%;s6?gz!y3ot*8S4HUMD@YXSg-Pyj5k@eerCfBt}nYUiL=JW8@>k#{yCx5VB1GMQvbDW%Bmijg*(RR~0NnNI;|0b2ntJH7g7G^v`G&Az_*?%c`!>>pC{tgSEwm?zsnB3;cU6Ehj%Ygg#3{+Zv=6bCYXuKqD5$CKZu?z^qIBaRL>@$j*@VGH97^*wg@Uh4_V;MJBrwwsu>g@GLT8S-m=3>Wh2erPiCs5FUcqhSdYV4jF!)tH{o-Pxapyu8raFii%+8jGA%^;O+<|9InT!r%B|+8Ak^qQk+q?4hs!zB<46gVIR!5Je`DWipeSNnKXYUrkqTh;5!@50xYAb<7_99mdp(szS7VJecNwIpgEln)@R3T>Y0M5k{3-8a`N0WAz~|v)D4M{Ud8!cW2jKRtF);3{_ZU65A(4fm!?}^Bi{V*U-IRD|~M~`2G59!9zuXZ5<3#-Os?c5&9~07gv?nWBPkw;z&WL93(mu3z9dShncR;&$-a;J9qzbevBsEu=0FD6{0alOVy;&x1D*{uuf~te&3wtBsXM-P@@S)$ZD)6K%2;;`!sH!OdzJmVCENE=c9FAyVs$+uLxCyo^R?i$VgeAKCHA4*73m?9kvK(xB`hl6cGZ7PkaO#2%ppF{TZ5ltNj&Uu!7Ae6Y9^z_&V8N^DGUqPH5(@C_WNcf&~8j@;yleic`fh>-QCwO>7;E6VjOTK~SdIvJgc_`)nZ$^c$a3-%CI!A(1A#$T}WO;^Uxm+*oof!VFtlDcFQI+Gpb8lTn6kwM*}$v?XEjzxlpC%23|QiX!ufG|FaOgy~#qGML80I=yGT+~b&+dr|YstAld6%C#5B$nuq!iRC%j%k6d2V6S2AjLR?kVl$Dhng1Mne`M6%0aa95meGfK{_?r%$JpH)AMBG14v-QF$tgmKJJ~n@-(q_|f(i|kT*KELsG}%JNlbE(Pvc||P(aO)W8BvN*WJNXnM67{SPw5+u2#kf^ZVqvD+P!ct+%RBGvo6$eOvPv-x(p%Ym<S1K57w+$Rf}?Q{RWKFEYcYU0GyrK_rwo<IWkM9lpEO-qnGuqXhl4&*gWvk~Nu^Lm}dP|MM>^bjQwD-?`#&GN&5X{KMM0u48BCzE8K(G@dh2^SJ&0xt%KezSYX(!91{T>%{eAC$FVkfw}F-@-y<bbpk(fD4+w{CqpVCA|4_lmWU<ttDRv5Cr<tY-rjGI&U^c*!*?seq-kuRLKWIYDGP-x2kb$TkV)W*R$@R5$M}92kA%T5nS0-^?{7k671O=vyxen`mvgT_ue{vlC`4c^iL_w};dh5XB6ak9g|VZ3K(P~&kX~~@Q&rlkzSZbsTc-WPs1_wcNruOp&_o%J=6WWkUSUz$wbRuj1Xh^`giY`|_+I+JI!kS%V4cuMBBN+m*t|?)(!@-L?Za673%ZKw-CR}p9~Z(QeA%6<>gnBV@*YRbb#l3iLtRoSi?gIOFqTUyl~ExPP{CXmfs<w8xR^KyaJcI_xzoiIQo&?md?T(a<xm?D7<Zj4lhk#gtOCy@WxCeHRWuc`aiJ=h2+L|%*wPq_jxeMM3yGzzivS2u^&((W&A?om7gtHlrQt}fI$14|fKf{c27qa=tK+0maZbY{1!75oTu>kulmthDDXEksSS3qI$|_+{rOr~OJ{;=9K}cOtBUeF1lmIZWwvKB;#l%Fz2|!&ajglpGL0M3#l$CLMkh;9*DFB6Wrwr^G$%~gVKnceyux$~eP=wJ(1s4$_+D@m;n4^x<1`HZHU`QxjTjeUCZJSnY9LrCrk&i1R1Pi%F5Fil7rZM=GAQ%C;Xapz;P{F`KNq`E5wlToiI1C~ZG`L8VPF@#?4VMF)2L^+R#|h%ZV;lK!6_RO0WL1zNOe3etC}dR03Ik(HIY!9r4?WfWBer4D>ALdcWvqJn?j%>=WA~Dkf1&bfWX}XI!m>=IB7%X|I|qrasALi@cd0uF00M)804NxYM}rcHTvd};+XHkY%hAXXW%bA;#xf*_7-EDN1O^BIW)J`X1W>%HkL2*@qt1>9X4B6fGeEYt&Ib$I$&!X#|A3}LpC^i_ik8C)+tP2cP`1fDtYYv1nmq;gomAZ4K>bOFRR$Gx!mM(Hsx<`_*KbyyVgbASSO+VoS=_nyF&KK5ZognqtSp#Azl0BhSE7zY(Mg9yg{7AZ*vr^9l7*ab(sx!CjCOC<qn7Cxlx@-pEZ2j^ypT1_m<uNB|4P8R#26sz2LuYwUqk0g#vk5^2PQ$l0w>R@6UO+yFOxa%Q&XB+{-I+SRMbFPgjMEqQTRe`emcIe3aEE28@)Ndo3*q7*!)xq8Y$eLb()Ajj$nmEm{mkqdSD>f8*-{Kz2obRpUbjm&=w>L<=~AJgsuKpeAE;}R`If#zyj4Ma8T&!^<M2mVFo3aPkKP~L;^SGz<2{1_I_Ova%=EP=k_X2FDadggmm#6Qvp(=ULj^(9CBCb9A(P(VMQ3A)CG3njQu20>8!ts$~yRLmJM(vp=F{}qlB*hp?W`x@y*DD<1e~G_7gG8tper)zswX^`<?1=u3dtXx^_NrJ!o#H+^K`O;WuuP8uF*BDeu2k6I1Bx(-{~AGVA!;2Rf+;;#nzFfeI_S7)(MbV=&Di*o~!7r4F5^L%9T!OI)=zjB2W#ZODKXU#?FR>wHI22X>_!HPMCw`z)AkJ-V}6ZuOr)MiD3_&?b6RK2$d<waoF;aWmWYPqTjJRC=)0N;WMb=ByQ5%E1omNl;1XCI81jLkaV8GZ3qZFVL!=qEKczj}06Re?i<CVP@P1vdYzFSwtW^fYC`5h?u@|X;lo6F?NM%mBO^;7UTn`ZQ|z`_WU~JFk*!F-vF`m!SOMJ<$FlHT;c~XLrb9sVVY#9?h)942qyy6@)39rMiGgDLBoN*OJl6x<`B+ISMYFW`_Bs4Mt%?uk=H>BLQhs{8nxH8z6q221V;{(5Z*3}24NyVM^<qEvN3{g=AaBrMFI7+!-yEmxhPLEA``Ci?S#bz-^flY6<W6FE)VYwIoHaeVs$7?T;bBJN0;iBit7MLLE}{by3bq^)TQeq46Nkb^WH5JZv{)2Kk>Pynag6f%zQ$#Bhx43h5^;q1FrR<DgmLH4#*X{mw|0)z0qMpwy=bE?HQquL$@Ua=#S0bC!oSHa^*cUFL%V5D(6%7*Vu&#J|(BailG`&QO2m2U6>A^74BP##F%hvUcLkk-Eep+4eOoS_ZA=ZDi{#G?$*nCZ8)37APA*g!4JI+s@;j2Q<wzGNpflkhayfUrKuuGT97_c*yQo9a{{#v&!GUXp)n7k8xGF}9<Pffh6Tl+um^x6Y^fS+b}+{oERe7`11wcwB{i3mJ+vx?ouyC<bO?e?ZK_zIqq<(GBV+{4B@I0csxoBh#@z&&qqTtQLa^HHsJ7{*yvTXJ9SpGg<Xj@Kgt%H`@nlZ?Cf~v`pmvSedR4kao1P}p|Br8Z&8G#_?2`UoSLDQQ1t4Hm4sqDDA>>@abP5YYaXQn38qoW93AJp^{{f@+SxMRU28(n7O1gh-GZWVBYBg9xj!iB9q6}6?QkImo0}}6}w7wJRvTMFToJJkEj`@LN*~-59yoqvxIuH}41%(LK;{RG0XUEHOGEx@0DpI>_ewQu3IA-vpFUwChaN?;@mqDTWtW4-i`Ui2@%q_<xhE=$_OkI}lcK<qTQo-#in+C0%qbt+kRLwt4TjCn-#XXxP%B6STK~LD_<n`EWeoVY@WMdKyT2-}yY~N<XMig!L2v>7H+2O=JyPSy|L?N;v!DO|F0>9*K7!42dO;wI`erRX+WX$$MbOGE0PGEL3%;`}%-SY^ARKp@d>bDb^lPw1SZaUI)VJr6<yPsYEDOwv|A>cz{0I_ra{KXQMihfqX2az!~8UbgeBf&1Rep@mc89;`Fcp$`Fo#)+fgVP<sEn(?T1zunr0DTl&$@k!E8SY!YPI7<Y7}rsw=Syp~Ou>7>H|Ys1(#V<lI_`?a#U9DQA}>pi!14y@PxHs}ZO&9XsALK407j1YIj%a#LbCF_nNX#qx=Irm?W4E20bAOJQ+%E!$xK-<dGFI1+H2>WB4{Lq(~%W-+e;@LD9MEL;h7?J=Wg0iz~>H-q>z|1R-{m3-qoV6wJm(BL1~Tw1vN+5XRz!}%E#xL7&|040x3<L;0~(O#+T}<-r$lRJa{=yq;Omm&4o^O$Pt1~Dm!|I$8Srb?|=bQ0+L{^@yzGbs3)E?sdBtnoOoU^7g;|*J<r3MOXM)0hlV+dD6hezNp&ET9q%RI2NZZLo6K(yL4xj2zO@<=$i#L1e#FheXr3(}SYIn$-90>4PDFUur=H)3cAs~%l)_axg6LCsd9bpO@>gB#TlcHYf!gYgC6t*UVUYMuYFVfHEsda?ARf>_VOWP&4w)Y6^iWI<V8;Ep)7@vWLOezPillDQ|BD$iK2KCfUmCdvn*$ik8}%lVU26KzUgi`yHWBufCGe@EJGp0-dNe8-A`5yTs58_T2h4^;2Dr%wd!fxfe~8O@`@|P@Amr#iI_C*&=jWHUl_t#9i};&pQ}?4g_d5>R0aH}TSDNXQtP4O?(s7@LP;#9ZRL>vY28i_3F4LG0?Xbf*c+;+q9Uy<5e<3q)iJ@c1lkPMxiWREWu%l#Lm;^ik{aY6GaZ_BvaYwZ&;7fHyxG|9J+D`Wbi=l$?*`G?5Q*0msGT8MD-Z}pUXcK+5T7#*LtG;MLh!zt|Dko*sivmS9B8#SZ*wREJ1fR}9Hn(L!VeEmKdJ|@p^k4CU4dp}I!SVW5GQk5%*;h-Qc7ZW9H=|=4t#Qifj)v{0{I2!9XG#a)@KJh`KX8+RH-wDjcKgX7WhSL;j%3I>hhbQ*e2e_=%YZabyc8M!37V5pLT%#{mq}yT*IT<_!jWhz`YX{8+?5zIVt_J7ILj;MX1D%CCzQM)EhH{c0%wenz_=c~A;Au@k#bO0Gjj{b)1`P;K$c7K5iDRliMT1F?U?j}8eCrTbNN`qHTS|<8dc%342=*RCO~}#na-)o9_?QiPyO9(y~*xCH;bW@{g=HFQt|4!8|fF<%5Y=h=!vY2l7PQus~NsE*i>CL=2<7#M`JBVal(`Vrt-I_vUzCgaPFworQ7^9m)L&ak(%79ObH?~2b^#`1CH<oz-FGv#fsDb=)RFND4|yCH`^TAqn2NVrXdcM;hnQs#!44dHP~g}yp#BlOmmut;MjKo6Zo&+KH{0k$3D=YbSXKihbtKWodPl@1Bk4P_52xP1ZxYp;*29B1!aMRQayOY`&5A+Cz(rM7v_ILM_<SGQN3RBY*gJ(RabdAGHJs{$CsKP0<;|{KsvMKiE>CM!oeG-R7k^V_1W-<>F|S>1?K0)NdYVO-4*Mw(*w2ItXR0v>-1R#ltAUiyEehyX8NX6hM$)QDf}T`G)%GTS<mbkI98vL)bdR+U5)m@cj8j?Tme7hf+AgeXK6V?rkvu6f{w3Uef6PeBC5xcWA8^m29LqjhFvbTks_jJ_=%c65~~S<+_H<(oTZdL^<rsLMB;htFcJmQJpuji_(7t5z<|Z!c#n|h8MtED+8$4<eEQ9fz0B~p@=7&G083w#*`HdSBY9H2wJc9!mf9YVf{Y6eBJf(-RU+1T2sa12LwyIri$)S#=qN)>I9y$X>3g5iq!zh{y%)W!02i6;iER3KbsMBWtp&x)xJhqGz^~X0EbJ~SpNW8?{ya$saO|_7FT`TB<w)E>YsDE6IyPuy3&fcM<Q81UJ{xP#6*|HJ?n)-4xlGM#Q?Fhy?;FoG0?FgJiWnbDkZ^SGp1H<l<b#aGu-A}byJTjkXtTwCiR6MvI+TVvRR;uk=1<P{L1tyyhuy+;P!4Q*i*IDwy@(szQh!v0V(OI~xa0abYuvBV!LqAX%0Xe)s&Rs7FqOD)9}i>^rTy157XBm_8T=R)ClVWYV3Em@5z7x3rUWqX?R4fBaq?I3WN~w494aPr$;TH7BYha0@jphvy3V#J90b{!P$4lWEpKezXwnwNf>_oysHGIy`j*;NwgJzPe{mkd{oOkg>iGnOx84Qw!#+%EhKqr|<Bn3uphJ&U9h$oKW#60KwT1+QE-E#E27a0=Fqr|biA#SHm28!wt=2Q?vZVmmqpE4jsIPEaloDzz!lkB4);jz_bHCz)Ri`w^_{zX;w#+=$&F|vGk+OH#s)fGLh<qr0S(?=$j#zBlUn)CGVrn2y)l{cg4({cIz`n@{;?n%z>v4tKxk#qrY^lov4oX=GV{DU`PWQ;A=?0kkZ~OuY$1&nM-5?jmH%!HRYJ}d(F9Qa?(h@R;1}7fOS9@$!ba_lw#!YGR3W$1LGKXdZ{cs}rN<`oIGe8Fvm4@qN-YLPgZZQsSQDuPWSsB(D#I6mD?huwD^93tJT+LGinDs}-abIwqi+EBj;znrdq~lEpS{tGE{v!MjHkbH~V<&^3Buf~~(6GypwKv}CO+V%@&EeIl59TL2;m2vkOe*Ji1e4q&0a3{)dJ%Eg1Hb>Y<3@digOYdB4OFD=?dJ74COudkrhOf|H0935+xOr8qeg2R)d$O8svP5Tt6;_}#m%1p#z3MFqs_Jl4+W-aNkpnI?RFIi?V`#9S-7xZ2L3}n+JVwsdx{$-v?^WocdT58Ok*LblS;zf=plo}jD*t<JfT0%yRZK*g;1HS*NP^hKr2F5{=$YywtNGJ-L7L^YZMSoBwHAx(~RGW*Lj)(E6GA?FR;L5%uxxy%#AY98B79&FWVxDRa2+h$6FnL9@*cdR=jt>#Gqq1y2a(Vx#~ogmEK?2<@?%Lf$?whu=G4!gPw#WM|b`<YS&;28weL8a9%jib$_jq%OFwjgHHTX21+M=zD70L7-IN0RFaebax(~MZ}l&tx^Evd%h0=5j1r1a;kCEax8#^B7ZJ|`4oAxcBSTLYtpy-!L#B{`=sA4zu3G3}MvBN#ZDk!aWs%@n0|`sadWdBU^)JnkaoN$(>cuJt2ee!<1k{z$&XgGOyv$QFnF5jqylyi{<W9BkADyD=F*l71EEnylC)aY?QKu5s800=_=^c1~m}@Zo<fJ<}l)QaiEMikUf!wlto?qYDvRDGo%XSbQxpvPN;RZn`yjy~B3LGIY;I<>*o61WowES;yXR>3(mLgTYVOM6&R)5FnKN=XenqpI#QHrAY*=;^UnHXp{oUat5n#~V9Gki$lUkd)~8nmljePoVj;ibNe>hUHy#48YKM8C{J*><IjPf33o8NBRidHw~nCN0I3L8j#d?0Yd8lj-bWmYv0aOMl8|Q|#oN1s$?hZSP53>X|!zO`#!rIpuNw74cSVen51<GysdH`o~r$<8xZ&B4-_cLp{y4A`8S-cZd@aSm~<3i8)phe9(lI;hVzReW<WzOs+tSOfwSq2ny}Lnf?J?NlHxKj5T;j?Oo-s+O`*QGZ7?AzA+9yStRJjDMKs~l|t)zt;D(@{jN#OVk$p|cg0>~8W{i>009-dRgrRBOMnKtnnc}2z*;cJ9XzjO>#Q-P*cm=>z=@W!aQOE&g!1x!8(ryE$4oj9>FE3Si6o`lzA@Ei-ig=?`t;dtSc&8yuwJ;xH*z$Zf`j0s4(p2u6yh^TvgJWe>a3)Z8|~nH1lL|>toj#8cps9~TAyw?i*XdWr6N^8js+q$nmE@s{f86OMXX+D;r$_f?LXrcbd5tqDCA;8SLcf*ZV;M}29rzL6fm&-H!MuJ3@Ch`iI2F3Go)VHK+LP0XKJ4Wa~`Dpk!kgc0JABfa0m(LLZg$59B<vav=FWmVpgP!ckb!(bT6hMamN@;On$GeD2pMA@_w%mWa*U@sUqra0JT-_4;E!Jj;6%rb{ZaBfS<Z8q}ksxXM*MJv7rppBh)OpBsX#$MhWC>Y(i(v=RSi-vXS{eM7OHG8up<JZKM}iVEdpo(LY$K)Hi)#3KM&tP+EdKw}$8T{^cHk-^(fGBgTvgFwYYuNss9?`gLQ}+Cq_*<OMq5@_+W33_-_YO+liwnJ&vz?S|Y-mc86M;vQcPuYNDUl{xyeN|hz)5r5qRS!cHl@&Z?vKP+IcG++B-Ak*L2CwdUGBr5nc^||<YJZrqQJlb2gkMdjfii3W_&&?D#rcbFbnS;r{dvn<&oj03NB=q~!Pfq`73ixyKP5MR*l)(AAwwb3p#(WF2$t>?rcYaB9IgwECO1XKOzZk_9Xx6A@Jyw{Fv#m3J9iyUh25TJLAw!q4J=3pG#?}cl=`_4m(R_DKp4Rv=Y9-Et&O0^)AzfbOx1u#nX|MtJDV8b-YH20ca1Lf9l8KPt0h2>WLcW7GQs<xI9&h0$TW%F9QVR@yUACn>p|?=zAcoKmRYz>su_OK;@UnAQ7~)%xgHZi)DvK{6K5zjIW`LkP4QmKFeiMJ2z_vc>Iowv(&m)g}XS7;_<Hj>CKJ-_FVu>iW3=cVW|5%yI?^?mNUDKDOsD4SyJ6|C4ORBJ4-Wj_a|2vwmQwK-9S}*21571y}EHw@E86D2Ha#0d{#g?S9myH@$Sl}3<DOS<+?oAoi)slwhy?V_K;>(3K1BMW=SF;eq-?R5i|6en<G(L=Vw9Ce>Fu{?4AS}kcKX?!y8K#XlY$$x{4NcHndC(#)BD4#Q^#HFIdSFw8syC9d5)<BfxeiG(Z)@B<>bxc9nU!-0?Bw$3b%Cg+eOSViL2y>KH=`UqyUdH-8Eyv<l9U8?fnOXw$cEgVq@uIXX)L(Hs-3R6lFjLozVrps#DOwo`VEH}7a3z6ZvA+~#cep_a^3ij=AqJ;DYROu6~t_)`SAzbD;^H|<C0WBwLjy0ETA+67f6?IZh@qOu4CbZ3^<#57A@kix;vlz0Pu9f;+u3fan{$AhX05Ta6FuDmCZIl;*INcn!6>{P-_S>F)ZRQK^xQS7vJtDxx*}}T*gmg>?g8}%MQJ*KJ3Hke)NVnwJjUP+h(K${hPBn&V5{jH;RmRv*Ra$A{xH5F1;Bn(PUCaj^fsuY8{kW+#~N`lwFlsEDP7Ory~>h^luR1+NuQ5cZt_ZaD0&QF~~Sly&9#+I@ye6f24G--i5{OGV->fbpsjbteAnCsqo<pLfE<s^V@RRgBJ8zp~W>;!Zjxc3q4ZsTBaI^@NfR8yTlezc=0#byAHLevkir%ea)7k$go_td}gI~&SvX<MS)oVs$YPI9voa}Gwnq7@7?+%*NWn^R-jkaw^mkZIc5xW60)zFT(#BSM+ywG99Lh%gtfdR8?7E-2cYydL4rK3MK4BT27<u8TdvANy0R=_{XcbZ6(LMz5(84DlEoE9W=7Oy%6tKF`;?B}W)bevM1b@nPQ{AZLA}DOP@<2Y56HwbDupzv0E%GD3?)!?mIE-;W@aPbx&qlW`Uj=PqfxjdKbd5bNhb0(c?&73Mi2%B0jL0`06%St*4DWmlH-dfCz|AU>#-ruefo@ul~a!E!54kRKa6tY@I-ErvV??aw@N$C+1piLQW+@dqQgZ20wDy*jlc#0jxvi7G_nXWpoAPDDmGX+HiU2pNjPS}2@@o4g|TAD5ugIbgba)Z8wNO>WxO~7hJytNN*fpw9zf723=0Vw^x^_T#)gK12p4K(U@SO=01lZ8V@HUn7~v2h0VWtppimGYfrbzS3I`hp&I%J0K%kgF1P~ws1PV4nhQ<PCP;6u*n4!?XV9>w-iAF;e?9f5OMb%+dgW*Gk5#+c4Ar}|uqJ#%3-HKDSnX9FGB*q(&cFLUJQQc740C46v<j0v$wJy<qU9GQ_eo;w$%_HW`Nbgq2n@GqHNnM2Ix`@@+)h(CX_F`lca!K#)=;@JsSH!eQeR!0*Bxb#0yT3SMeyBpJ*_=ny`B=t$ai$~X-IyZvkKMx?OD4$-ho+}U^+-uN_aOar)H7CFqTAJ0PFA|mM64H;Oyp&Tr5ciT(&de0@0d;Qy6fVxB+;1VOZ1@)t?1PIMf2daXEKMx5qibFdnLQY^VWETCOMOD{F5x+<mTG^m$|CET`AgIAu(yGbd#i;FD<smc#+oRvp%}Y#BpCzp@@lly4)(N+<npNeTPD%OI-E0T9sDq-l|K=E{lXVWlB-sQkAsH6HO@OhbMH0awS`8h(wopy2<xmyEb%vxwa>se_x@JBu_`ALiPI(eG6I$uQD<sxAW<rpH%qzXSL6%bk@*vY=0wXp;>RNyK-qYyPlGC5-Th9VX>x;=rUOg&%bU~b`^<4Sh=Hw4<gxznEYybl<)XQ-MnVXE4q=IG^v&>{*XHJ)+@u)=5>Y-TCK>^%9uq>Lnfi2+<(JkwcMMzBN5hZNA+;~57i{pPu)}*@pO9>Z{fH-<TmxA^f=z!(cIi+9yF&~YV{mFi0ENAw8zVju^;yD9rBN}5z#p4SNv38Hp)z0aW6tM<%w}l*DVs&<;6(kd?9*oXvjpniLR)0RoT5O=m0aq2w<4Od?x65);r=h6avhV2A#vGoQWJ5L<Ck4$bufo8xOJ(?<O@a;mMdfSNu{zz^}ZvzMC!t!gdNl1~NeQHZL!t&S6@#Y8OFmn6E7>8$!2wP&M27cX4~zhs!__yT4{K&*6DdwErsr@>fF!L&`6Fa6HmiRjvpB$vzus0>kA5A~~fdY$Oy9hpz%owS|W|A|;hlFM3}ING}a3zVa+(QW~K>x@aGWf2Z}|q010O%wsS2A$Z$CTuIkeQrL3`NB4Lj!~@CQGAiOc$gW*l-|<XU{(-<e7~yPqpd~{wo$y(B)zMyd*_V*2P-25Jp4Y4f{+M(*Fy4d|&}xUw00a}9I#%MRp=0zz<*@Q)gJZ#DDv|*a%;C%Q&0a3VHkME3gbU&gye+<55(1T+UD#2w%SLJk=8#*!-!73T%Ii_N+F!AzFiPUb@5eBNIrxS`whz-yvrZ1m#?1%FJ{)@dQyMZ914{eWH`@2!a#b=q_~%tuL=pA-^P$-90YeYxs4?!ZriKE_XpK&J_!&jtP?xU^!UJyy6hBu!E%R2h-x5s>=qAx8F%6WY`=*#m31+e6Eyz8VDFIKQZ7t^C4sFYuC)s9D&t}el8fBX`^#HCqW5;J18RWmA9SG!z*#IQK?tm2C3{m8Q@%aYUJ=jCym#q{a%fPxNC;;{Ch#f&b7rAK_2v6RI$P*tPnT329L_ta`O$}yr-v0?Rw|p&lzj!flDtkd+RoPjWddSk~ND1}`H#sEbEIlSG!=02c&%8IYYKb4sQb`MVty0dv*lT<oVa%z!;^goPk&FWg;N?PCaS@po6?P$iLgeEaljkOS#k<6lX+RLWR)7XVIMCVPF-VhDbxbYLTgt^dorr|x!&ooM8a~fwOx3{+!*<=l$*o?+#d(B2uwo=6$*47K;k-8zOf1`BLI8Uz!UrX6u<_||koKGca6mkf@yq7GE-$=1^tjp2x;SMPD<~Iq2FQgri_K1Z4EQ}tb8@x*P<xdvKE&?>x&e`ZN(cwxcR0bD6!NPk{n7ubCNy%bRXHbO0lg20P=nLfS&nXML0Y?g>d*%j5b}|>OThv|ECMYb7RAx(ut6T$Fkx#9139~}@KzShg2QN58>;{Ven8`wb(x55>kE7zeg!7%`=T!5F-R(+63ax4padf3bB1<^L%v&jj{Otx<i7-p{)_w({~LNv{GVwAO`y3%6Rwo2pPRifD5!clj8_;ux_)0CaGn>`pA5YxC|+W#K)g(R-V5G>9--0D<Ej!pAOx$O85j5}i{5--AUSAh8Tr_6yBhEt463znZd0po@_d+Yaz`PtXI)4l#EJ?Bx2AuCXozMTbVB1TP1edn@3$|T_2AK44?hd8M`&bTkC^AxvvA*_{PrOrPVF;Gg(lnIrH8yL!hw&-^mZddP?}lchWGjbcD%hP@H<n@Qqi@hC{0?ULNsS>+Q41bhJ9;B<Q4?BZwE6+a?8DrGzXxqp$jR@R<}8C1J&p9LzG;&^hAEJ#^P?$=BGK1Z~~VajUNk-t(<d@cjfT2e?b@u2y&4;xutqU3G*sJ2I`IwOTsy5iD&rS(bZJDxGA&b(1OXYW8Ev)71WNYpPUQR{GHOTPW!L3j!hkABx~~1<+-V(w4{nL<|`vasV-ZgK6N|y9g12Qd3ap*+7r95@SH<CW7WOSPbx}ob3#r_e+uvSiDv!K6W!s2jpazO?PpmejXxv$9tpe`!L<J@`4qvzdS0K!pu1ClS<kr0VJc&%v17rwofEY#5OO1<ZzT-8U2YI*Uu^XWrI|{uFPrNaAOR4htq}JeKfZx0-z}@ZtYJ<UYo7Yz=j;8>G{P~BN`Dz@B0(6M+!emlgW2*#ov_&sMG+TUFWHkCz+1ee$xtM@oOZoq)lzdyQ1Zhs13TBnsT>D1WY~hz__G-#hz$S4VqStdF!w+`i3<G4=a)66IJhYRWkXr?WnqeiAB2f?D`?;%ng|)&Zl7$mTT1M52CFJvjHorYJuD_jkQv+O><6PS%l1)IWr5TAiR(Ye!{5hPjL)gT^_|Fw!pwe`qG2PWk|-05Bt;Iv4Yj1ko=Cp$1XlC6+L#uT`R2^lUWZS8A(B}`#X)U5h>|eTd=F0qJ!j~{(RaJd{06PxuB=E1+F$Mi@^t|56NKaQ_%H4yg>hP)-gE$%;pC98ub=-AcU)+WNs!crn_hQdl4S8*XC5iXvVy7r?5CC}0UY|zPjIHeFb&)If)HVJ@r;LmU&wbm6be`%Y&))JbFUrBPC?VxW+m7YlY<DOk!SP5&VKC-KEDuf2TM85d5mGc*3pUZ8K505!;`LvXU*sjXX+uT?tb~>GAu)W%~Fff*<CH!srLI37L(WMX|U4uwXC@QCy$zS<FQb~YJH*^bt+$Bm*kq(CQ<@SD3O>q;)*{cQGo7l2aZ~x<{s4OZ_9H>cyKedF3j>mAxa%rGs+FM6r-$GIXqWBNuV;hCb`=y5x5x<ZZ5XeNK!T*b7Dn_d^ih@p(DYhYnI#dHv5%+A5e~+byfo4<8LvhH)ycv)Lxe!<02G!$wOC#yZB);C%?URpF~{B?1?;ow(0Gk-rK2!9$d_bmIayR&4$~(<#CppGSUEvyz0WzM!CiR-Enq4p#R%*1smGzLs_UgPJ+0s{kW6cRk=XnNz;UM?C=^EiwRUeV|Ac=LdQzl`+sn=d#MCtuQE~xSP3JS?Yh{yc2xTr*O$(*vA(}NU4j}dflg>}fz7mu2pVIe?W_!UyfH+Gkjo;4?84FQjq+?{DeeV}mzXDBL)8x^D-K48JY8O+?%AsM=31LYS*z4tbB3VsML%!Qp612V_NTy(CB7rR(AifB=HaP>Y}oQb7aQpK)=~Jt=QOa}+7db3MDbPSXW<Jd`9IdzkA7Ub`Z%NSG}-0cs8vdwK7*C$sB`YYucmagHUL<k{H5Rdhsb#s;(eV~Q#-OK$rW<GmPl*>PV3a0-1tY=k#_d)4){s%u2ibLTMk0A=SNWX1Yt_!3YN&#xuGkZ!FuS-Cut$5rVH(hj<HgO?mtPW-2w*7P{)2oK#m^&ZGF#-q2kO#spKEIbyfDmfZ@rXfh)Q`ukcSOXnoTORg?Mh*ewSiZF}9Y*emjR(Bq$vkmENZ>kBqDVL%eak-n{MbtnRVDj{W$bW2JKEL=JaNR?hL;H~{QoT`a}#=LjE&{!{crDICKK?qxEnYH!N_G{zo4#nOC7)>9fMdkNOmwq{I{_m%n!(susQx!}Z{UGM~0j-~<FV@I3E&=*CyII~Ef2hSAr$~4tD(B}()NFb(K;Pfi>IrY+Sl{%jtO#A^^vBU{$)X8eB53q{NG~@2OeIyBH=$(=U6;~K624?5q{P2@*w7rnB<E(^^Fcz9ZOz0p9z<A20<9adVl9Xnx!rf?D*s*q;hR8r;8KIu2lz2PW-n%~ff>@l;xhwjX{tldN;ROPsYzwl)y3}CBjrTSg)^yBlb>p5(K=b}E3R|nH3pa42}h;m+`xX_2(Uu$yepk7BL$>xyaswyJ1*Yc+2$(}<~(uXDkaQXQd~;OJhTX>Py$IcQy?y}nL`qR3rIAk32w#A&nBY;H6Hsx<6vX)?(7HQag1>}GZ%~4pFv7(HJ!Lpv?C;SUrPx490UM_4Rhwry>n|?ab?Ruz*V@s2>TTdojwR-P}EqS9<@GjdKqYV$v+3-3z5|zpKX*{=u_z{zg)WXQp3DfkuF|M;-+0LD#3r+)LdR=*%^5`*Hn+V%Lb3Y@7NJ?A3i+2%x^#{UFH>RkrBVEDl{uV@=V&$i9^D_o1s$ZtILW1dRm5O<{rM!;lAIKrDsPqBwQvk3!Nq~y95s}g-v=)nolLPmWRuv;5Pb2*{!;uUWPzgdqSGMBdS^~J$sFN+@Ko9B_^=;-XlbiTYSZ4qn^RJVA?sEi$c;5$d+YaYIXC#q|xumeJioU3M6A)*D}wt#<Qu}l%<7*%XHe@H=7BB)zx+CLk}Hon(K6@E?ydE2y@)>-N+~y0%i7J<-bsJO$tc=*S9bquSXjM=%dd%9m%5a+XC1xu!oLSME3TA>GEBW>9uMc;8-l1M@<YVB1FBssC0J-ZdQZ}$Y+4tKYZ`B{ZOFcc!-@K_qH$t)`E?kGb+LnDR_Cjq}>FyN)qf7%O;(N@@a$vudya;5y8(40%t=3&6=}Z&V18VeqAqFf^A!^qh`Ggto;wN*-0bSDr@kj)qs;$gIe_wpBXNWun`e{hZreqY~l+iqayO2I;;&ln7p#u&}ykc0OYz^9=ZUyCCWquXt$f8%2>~#g_PgG6p9~^zdtJ+LxJHl;{?9L)h()0=bYe;+N>Ok!+XVvhQ?U^$UD`%fVH;J9o@iie2k5O+oq+AfMsj@zpR>*>E^DD0fLa(|5k@-U~ny&a+rOtgxzfFXu|*p8?Xie_E=`t^>`kz?)okSqUs+HEX^&r5YFV<CAB&Z*NkxF`5>th<|5$PD1r}6<C(EyLU_H8NXy-7tXXH#TzNKOA0yBY6l}(9#+84f;P!~^2ZS3WKWD(!1Y;q@N*a|A8Ce)@dW8rfFn#5#--LDmRVjyzV3*3`Il1qQ!U8bYH&Z;^<X@P+>|4Vp>D`NUetx0I{;<C?lr>Epb1PZ%oig(qXT)PnFxU|ae<y|*3U7X+1MZ3pla>HB4+Gs~p^OY`Z}=iqDhUR{n;ySVJ`jp2eG5%5|3`-nHz_;+^Y|@@0iQ!m)MR37f3Hg0mp;-)_g<3$)B2X93{oR}%4g=jv5>!1?(G)^Fah^<;C+Ko%k9A0Ss4Yj-~mIhY_(O-x+NTYALQu2zZ2YNt5j-ePA-Ts)5ZvPyV}`V#uplvh^FcMEb<RL)jjXWlXd=E9>BrZxpSeLlSmtkhyqxWhvp9fX<JAzw+Jv_v52Fi-e6=IPy#=+4W?<A3Go?S5kd1vE)xjpoBzqvn+I((|G3m&eitVUv{b~7LovXmbh2E|Hee@&XQOcs<R$H}9_ii8utx}8LvX;Pm`ioG8S`~?*sq^apOs5vnVf9(Dxl*MeI>R7skGQXgGr~SvI!l|ZBiSE(t*R5_J@sGCAjFemnp$|p+OX=u+UXByvmRyIVyBFWOHatn=68mM%#o|y>_b4P&Uc(FSIvQcEviLHlh*N;>}enmm6B=8)y3?+Kt5Jo>G>MF)#fm3Rf^OU57K`RHQL=x*?X(Q>ZgUToHj;U}J{mDg|8Brk#Mrr<`S5eD$IkX70*`6xldFefphqFBa@|ucHLJWj?=kFpTzyLlkH8a=igyx+$`QoAIc!BVOp3!$sIp$Exa(ao3xuL;@`{!^~B=`1M8Kq^n=(bPAG(%2tvDn*^pl1(!HPwr6-SS6a4SlXfK8$B-I+;Gj5?Oj7l6>4KK?LID~YPF>Jy4ur|xwSs(M7xIf9xW!)J*t(wrEh|^)-WEyb@&xZQh-Lx#u9|t=zaG^s)Pb_eG|i6IYA~=UlHsGIe2BjV$Dm;y52oHr`4-?e*gaK^*j&5aES@s1eyTsc3Qs$s)|BW8j~0rcR`!71XmQAHW=XFJ&AJ8Y2wD9_oNnu-{rh`Cwp22^m2_>9_uM_)7`=PMt89l!Qo3F7o^*@O@g<etUZ`aIP%c#=8cB9uZnD`=1tnw90gX}VPjrhfyKG&Rd2ji8iFL%@`dRTrLjFPQ!H>t5FNxapSj(GL=D9gGRJo`ZMo~0LXhfBTlBKO*3w5Rel?@=J#ev7`(@0`JYhvIvcX;IB%Nml*V&oQ@Q@8j5W>2a`78FGmJMFI~#gGyRH_=V2Wb|nGi7*eqe*k@ln71XHjCO=}1Q!qWs0(7$17f3rSj0~oy*7Yzfw+rHF$^eIiae~^3xA!PL*Ei2G>)L9zZ*_j9nLC-Z0YI;bRF0ckrYDBY~yulw86<AXl16#=HB;PGrzzq3BoT1nClgaCUK5g2dWJ5-f2{z!<LOczPWu(uKO?$mTDgGf|2Ls#L3}{fT1fCp#TbQL=GiDRk9qz0mpbm<Ko@H#b{6l8g-F4^!!UHlT0Zk*^a26RWZzg#sI?r!~mNQ!mz|p3AxA1k*%VK)%clkVtzK&s+Ct)BnOpgHd`6Kub-n;5|cAHW|K!uZewN|9w!=Z=pNU`=oHb&*uphTdyONj2J<wE5(&@b4xXAS4oMpOpS_N%!4#R-`p5HpHWmA2GHd6&4?>5V(fLmE96CDKtQo}73`;f3Y533Wl#D%0M{V+5s$`SuO>$_ZA{f4mq#n6rKMgPQ4pj96Nh1_d2HBUXkY3sh-3AkJuOZrGBq$>Z4~>{<5>J(qw1<x+^?X5RC^=QpxY;@Ei!)I^xrS;eyMr_$G{3Z@9$BzjFDe>k|EGr$eVdY^<jx40<czK$GcN6VIZ&{3v52#3SZK--(pV%@%ssl}blEgK7D?$zL)0+GjcPY>7#`Y`p~CE?`jOXRw3E_imLPIEq7ONm%26?6$!}ta$!${PWw<$1W<n<^kB8-_X6r;=o5QMJQG``0&mu2j%{j=&-MBtxN`?eYl#~&rs%JWLevr4r*e9F2WDT8ssa~cN`C|d+tLXCBea1H#l&E^F4qZCL@$Cj~Xw^VVL%hOhTpXi@Qn#LTDK$){ST7{KXW2t*!$rJ!%_3OV^t2geI$q1~hcojmMaB)@GaPu99A=$8Mh79%i|eMcx*TR^ODgt!8#s=WXK|(Z&t-(>8Y$5u^M~IFHLMz1`DPZv(zJw7z33z}nK}>mLyd@0=6OTPXt_&>P=z!(O+s_3OJdEO<W~~vsEA6BDd)oySHuN{wehVHZ#-idQnyzg;;CV`Z2uQ>DBy$w4CrA7IADMZCu9g9d|tSL2}mG>5)?Qgg9-yQaBxUL?ryxG0apeLR6wy(8aN3iu)u;}z@S)x3<{iJfB_Bwpg{l_97Iq600$aOAV7#w65;~_+?AXXrJNc_K(xVw0tgTSq<BCB3Id4G!EXf=_y{oyEI<G^pff1ofdYpOKp4R;1X!52F}PrX1QSG1!2=FJ5F`V50R|T^cz^;1I1&ViKwt$IS|ARBIF78PRM63rNebVt2FdpslW6$P;zL3;b1`B2nTmEV5kxbqq#$X$I*B4)#HiASd}Z*y2~`bcd<d;9=D3pzmL*53+5M6=b__ZvCB3d0mi%JsgkE%g+!3L4n<#lx#BwY;uD1k-uBapEGp`vA19Av3kT4<@O=+v#G3f5&@M5d95UDVwq&X#{NkO47%mKm)@K-YDJjyvC7Cv$+&jwbw80S@#-thuV{8)=LJB?p3M&={RPzn`ffvd^<gOD~Mp8qf{5ECYwMozt#)l3?V$$pNqzm6GwL)gR{k`z`eD$%A(FX6+rW{~#qN{=(BJJ}UCZBsJR<+10>(o>4X0vkl5Y)u2ufZXs}<mc_UBH=Ip`(v8%-BiYURc9k8v1V79a)5glssY&NSvpTR3-ac7(~`=iy#8A{)?waV5ZIxirHDcCo(k7;Ad-gf`5+CpzYD({7XmpsDv?CkI7z8kMS>TjY9Scr2!9?9yn^dTViOb7TQ{wFId{!7MfC>v%5SQqf;Kc`Qx4$P^X3%0#Mzl4o(%-?PcA6OnG<lF-e(x;#D|?xOIePVn*6kp_WmJ#CNXS>i85v%%7HKLeCr#Ra5Si`LkWRP$;-VJwC@LW_VBoaT`=c}9=W31FsDB{yPV99Q|g0PX%->lAt*j@%UMoSM_%V9F@i|j2ACE420sKRfjA-*@@d8mfnDsjaUX(~o~pKnrE_;j7#SDP%OnI!+5B-4$pz~NmCHMTY{Aajeh3Ax!r%OeyLJR!Iv35;%^t<4lN1-ct~^_zABl06(N34XUgnh=zvL(j02~|?QN_8B25(USw3i)e{s^8)Q?yhil7}a1qbT?2s=Syogeh478%%Hsbs=vq0$G?CL9znZ4f=fNN~oioMpVHJB$OMDjh`_A>NwZvSV^Y}aIQv06pSMJ0~F#wV+1wW&_D$n{||J)_5lhGzm?XkD9<@#Yt#kY7HiV2q4ZwmnX$;Nq!Vo&(WfC?QMwjgtLEgCh0B%l&a&@vDR6B^co&wKjdFe&tv&cJDIOykrTSAssSBl~v0mHgZ)=3tp+`rXkDjqHJc{|odQzjG{$)!mJHH7a`p;GOWjQ5a)C55P_Vn<C(&vPW%WcNzyh(5!c6<#k{qaW65TA0rVoy_$xxTdoLYXbu-SFUn#kvO~Dq*5zW-&*|?x?Fl7r@0i_!50S(U0!~L>J8z3RXj0bae1`aooW4-I^H{h)M@2syvS`Mcm%-Ycg6Dl4;Fcnd+<CD1z?XCzK<CtHkL~zU!_mzHhsxEQj^A#gsHRC&H8m7AF!3=c!U`v2TB-u?(<$@XJwnKtOA67xwNR1T6<XGBC#I<Q$7U&^k!OWd>hPXGik>KDmE#q@C^${B34|>`;PfC<G+IO{x9Ls%{bjXm4phmka5b>V|Iqd$QYJG5O{&lxSjGy&cA6iH>`d^i_bnO>>v(*bBGeS<WIafxa%y_=ccBMt(}>RJ{9wnEIVg7?9hnv?&b0NZW;&BW4?nR^!V5lWrPi>YH)!PL$tizP@PLZc_$kyw3^2#Qa8y>8;ND)#(9;pS`REvFcXCDF{>P@ZIr9lKu0FpMu^UU_TeG9eRcI3TX0Wl3`K(s4Gh#8))*96jE43umfiP*Fme3<Tk0b?u!KVjCTTrZDJ`l{KLOr9K!1DurmKcW&k8KMc96E|L>?K;{bS=<zn4xx=xvY_;+(Ula>^q-Wf51PR9v-sT$Zz8F+8C*vPZBu&Z(;_Tk;fiJxzNV)gIRHu%F*10S*Klmt#iz%fA(wB)Y7J1o**Zp_xmg+)!Rwjbq|VAEvWC-Wk-!5xbrzAF)ul8AGfu1h+%<{t>!*cKVFbY!FWCI$-T|IkB!Lb}LUc$Xz&Mkq+IQ(I0ELo<HVSw7yx>@nS_e!wxKB4aU!+YOdEE7vN9buSwGoGWpV)qlW`=6ncWL}fTj*wSKv!NmOCjRWn~a=?;@Z%h)H9AA+J+7E!y0?@L3)&cF0a>ExEj~X~BgfR|Sy{CYrD?PCShqxv8{}l!gOY0mRufjK^p3!{;=)^&61Qi8L)3zMu1hgX=C$A#`jyuH8b2z#q&2?aqx^-`5A_u^1Pr1*OevAf0{|CT<pRGA_e<z6+QePMtQT~ruE37wj6R&IYdGm#Y8F-hGyw%1Z!Wp$YVLpCJVC>_aAu6B*zVhce;g(;NL)m+(Ay)v#*v%stGA=R+v@DA_=w0Ou+)LT;<=Gm+M?=74tC{l0k=l{!`HD$Y9)kIaR7rWMSnC)20uLqT?pkkYy^*WyG5Z?7x;q#oKqLi$m)gfd1x8=R9V&<*!y8J_fe|=?a*=#6UpvDG?)J6J*cup~O(+gM8_$caN5ysZ3x^W<e&znfn8OX}?yDY5<f4(BXgHhPyUPaXH$^t{9WeNO7U+omY%*z39_XX|;BxKe@RkvP5j=aaQEcp>s*swo1>TdA;)zmKL6!zp8Iq7Vfi8BL8h0F*48ob8)7w`0=$haycmnvO$j#j~$}k7qHA2(}+Z3s_r!;<5r5{1S1H$E|d08`8L_U^=Gt6Ukw`MO8W2B`C>JlcG*51e66dA}ff%I34UARe!dJ3p?=RL!7kk<2@c4b!xZIQtz%_cnoyCqnvNCj3jHzU^!$*SLiFboh%#vq2-8@aA-^pLZ;IPN-%ok?4NR`XBGT;lrwL-Eb}scID2bHxn($(ZkL@0!LxiQi%4d0h{gYgdca#@Sc0En<yWq6r7uBJ?C~LFj2NnX7$wLLIvyW-w)$ukfiJzV+7Tsi1%<Krh=;*YDSJCNlMbHX?8>V6lf9mR1SixdBjpcBllo!-d_F@l8HhpKG>4&Ia~5KnrmgHSxrnUH0v2fm3sKwe0p_Q{yop%)jy8b}|-oVyu{Dmk-LxaH7<Qhv0))m0;9Onn34M94bZz>CAkd7Yy6S!c7!Yz@_!GjZwa&D&AGsT<m@bN@GU;=s!;@=hoM-$cQ;hvTJ@|AXAC`ilWVO-*Zp2gEuI?AIuzuuOyq6gtOBI(vU1-d6{AR`Ej+D@u>iOPS8^LR;<f&JH-p+rZA61czUUoW3%=2aR1tY;F&bfxobmvtIV|{b_|7M!=*?~@8oo_5*Z9zAA6se4ey~ei4Ff0R4M;kh^I-M58%c}jI0LG&lRcHt9D)j80b~2GS)o#E>9gOG(}d#&ri#?j?~AI$WqFXL1>H(Wc*29ZCF7c5aF!#$%qdoQLH9*`A~ADlK1+WB#JW883&>DFblY<Y---_g#@CBBuuVyDa0afB!J*3P|(2k=vwM+ynRKnT@isltMt6GA{7323N!cEIWUyr-1oZ0<-rWz5Prw=yU-e$fvL9e%1hI8(eaRAYp6S3kncEd=BJfv!f1JX^^ijJbjyL=D5V@~>AXqpl9q_exxV4%#lf?&Y>62T5k!=n3)K3!NxVz#2%}2JA>W3Mgc0rgL1dJMHjLhY+ztXA-?^*CL2iPukbc_kJ;xjtaz81PoA}0uaOern;Zp{lNYuw30$5f5uJMm5sua(K81(#C(E{Q00`weNVO&y_a`_S)Vz&JWYhocj5mvRNfXZ5+&+o49HJi`a)t4>tEry!cbO$uI$dVwP?$m|7s|;n5Sd1YgktP}Uo6tHvy6AAA|Kui~po*2&00IsNS^(N0hdpere)}QwxiU4kFN)5A84!x=YC5vwzxOYsHPH3C+=xz?&ZU1Go<6H#p~U%!RATa=Ry~aM-eaVP%J&kKCe4v?VL1BY9AU#gj7K*D+>La8O^0K6ffenw->TZTPLRm3h@(9TA47>b%xKXVHaNSr)YItgg=F)NcaurFv>Yx9HtLg`*B`Lpy5gmlcGc^{{&phCGDIpAVc--kFps?%;59Ph=h&(nT`}ogh{|OMp$82hZ9_cAX`1DWH(BwV`x(i19i--{#^t@WLD%_&C2<-U_X=qm!yb>lp2>$`=Onn&2~5jc%>*+P%xl|W=juWfWw$rt^-gzXC5ut<m!!^%fp!NAzyx`jg{7gM0GJ$s5PbG?j5GzJQZ?F>zLN0gz^dXPrgU`|WhYscfX}UmZB@-06@9X0sTP9ro4y@Lk^3=e1A#Nx#VBO;vRBC6E5;ooydgOFow6^m7*sTNqzMAUC`}<%*iStOryQMG8m8a^=_QQ1)0i1Nv4%6;6h+&lOf{UWEng{#V2iLy+4TVlg%c;fL>$VSZH5jQuRba;!6tMbj`yC`i{*^GD?Zp#9jw|lUh^!WjEdRR10euG?UC#voBk_aQpjh20Y1>D)kzv6*?a?RP+a3$I$<K;*x5N3Qs`s6wS}-jjN$8HlDpGKBsB;9>454Cf}d_9p`w}>*m-RAfAQ;EC_0U>UO+Fbhe{2<xes9~MHfo3L0=od8YkiJK!)u+3l^EqK_Fb5A2I9&^re6Uy-4O|H>z(Dgj$uln86`TN@v66GEr8{9M9V2)#57}&Q@zdk0%cCC`;^a$ihx+TZ(E4UocZi!#-TEtz9sy7XWxN!CK0r#0F#{HE#Vj!T~Vg_Pk9R0cFzSWIb;vEGPY!VSFtP0inND+I|>?6JP;1#q6*bG!LWL%lti3OQ07I+b+ThOWI5WwD~ChdPK&zPWFt(J-JGx#gZGxOvH@ZGrxpW%m4|TWBT?F@X(67uD>u7=WwVGom?2u1SLRjv09Sok2p=sQQ5Tdp_)_SD1j)KHvCWKr_C{ITQ|R8z{$GrdIKD5GmE)hhSAp24}uP^Lq)1y?W_!-DmMNk{5n^+Xg@(t+;FxX*C38EZ8{JUzj#h7nUf_veNFiF%HU9Ya&^vYk5gly)z3U?x_9tsp{K4+%(cB_$le{X$3sz9qqFz~1SFp>r8cv!Z0b*zzv2Wg11BmBa4a0dM2h25q2#Ax32eKk7&vP@c6-Msy^;YDC6D{M*-t8eVhM1Jm+zZygZRGxJ{@YUKuJTVZhu^9g3vZ3s*?$@=`a-iIDo3{+GJ74r$|mjBaJ43fdFba%0nAB3umH+<X2Z_F>Mv;v-cYiuli?FCnV-!KE(`$;49}5`J_~p3o`DVe!ptpAl!^w^?S~D+NsUfK4hrvi8Ci17CLe2B4JE@6s)@&pRDcO{V3bJzByLWF>Xn|FuZ-GL++}GKy@FS5z|NBaXcW9Izs*;gT#hb3f(POr;^B1=O14Oc=o5%DT%!xe?&3rq^f}iO>kd9^32Z5(Ta#OlH?=1IVWbzJBAgqAsuz`vD)n5yXL{8qfSlI`Xi*veE=;$5QosOwn)E$2msj@2pv}l?z{Eus+Cz-T7+2@bSn%U#4IkmQlQ4D4``!ogk8>m6m+f`E|f1jXU)Mk95y+4_CO^FD;?XC*|9b;TdoI06{FQ@3Bun8ALs)YvQ-1+Fiyh52UGCZzO{+a@J0RX3~J=vDVF97wJj9B$UN*rb`^Mv0m!0l`0PCN2wzX%9<xX?ixoAVv{5nTG!N<vx=fO#v%B0Ri7HLxsY7r3Cvs8$413=~cBFg<f1g5vj=aw;|0ys^2Anub(gfW8gXWH7SGNVViKfp&c#KOk-3QRIkGJiuzs?kCEl#nKxu3dQe9^=H1_=J%xhs5%+2K9OpyM!q%wR5J@9-HNhNFaK(v{T}DITW?eTnt`Y!U)0+5{*)@N9_Nh+H=%Y*9pLeMa`%80iW8DD<{j45q-Rlssn9-Z^}voI`zKl{vN_5sB>HT-uT=7n4>!15blRg_Htc0$Bn-@sd}q-C&@;SeN`R;FA!BMRIDStE+eshCSZI6_=ds^w!1B?50L?t%)WsP<%8^WYK6em`2kXdZM9#{yP@2i@hP~DtgnA&s9LZeWxYu9x?c~c)|CQ3)AM=$-3k6L9I?BB@PGP%hey&wW+qwDc{0AJ+z{gl@6DvcphQbYM^etI^X*D{Dh=6OJ?CYin36tKq?FYB2qyjkt%>HPhRc^hzXJ*V31z}M8*}w10>>29Te>c9Nj?^z`^9&nxRTOt6SA6+t}a^JJIjU=98(|P-2Wtk?nDGjg%NIF?u4GQRGK@B$qV>s*(qjbkhO=#lsLWj`B+A=S0Ovai&z2sZ$ucJ0e(kw_*yANX6~Oq+*Z|1)Of{el5iqrgt^F&DmwshzScs9BwPmRIL&!NSHW)!VPz3OF06N2M5OhQ*EcTy40+2SD5Ap3eQeXb5-$F>!m;;0)#x>FSVEESzJ|1>CMzZA+kUOimlbwO0iFvaz!hIgov9pWSDBxHXyQqJ2u`c26gx6|No!n?D=T=(-iFEFxAdrb5B&3z}F}Cf#QmqlV9o)6dtmM>(q4V<Q_M^O7u2--xf?$Uh6b~(P*fYV}m(yZwS@FLa@YC;fD(WL#P!Dh&)UUnIIP;!2qPX7*i4s4g~0>s#BK2)C6QgXG|NSRyT401ow8x)iiko7a$T&*<5v1BiA}aJS+g=m}sw5)j3nwt*q8kTvZTApz=g1J4v@TL|BlJK<A4239fMi3djF@1ORG8j))I@HfL$c@D<J)AC3d98c^^G9vl&<+yKD_v0xx_y%{(jrmD&bI0e*Nk#J~!Kd?|}4;&w8aDjw_(}A3D1xSSJzbA%86A1*ANYhMf4jT{ZZ_EE@*z2sY$BD5|OucHdv%1sDU@HozIwPn!O-NM}UfYw5rF|2MO+tJpY`S?v!<(qYS$gMdS!BFziL}m$GmVw9(pu`y=44=<9!@Y~IQ2QzFTJ0NN`zrnu}jaoWq~Yjr{?h}iKmSW#zQwUXi%DdZxx@9vB5M@)5hGwzW%bUD4o%#Y3cm<GL6k@H{PXeb^){tgEj4m`Rr%p^Qn)^ar8c7o_KOm7rA6kaJ&#dI*Y)`Lhlku4lU_`lt{`*5$w3k#OD!=6SJO_iN4cvGb!ze8_8N&-(;u%Na8?_=dv`WRh`kJpapUjwou9?f2d+<?j4d(6IM~&z;-D|90=vdd-qzBh*PC1-@T9)9v`+aO)Z`BtQO~fn+%z<x1U#a)(B$D!l_E#3~7AxbZPYu#pb{0Ojk1OnppJAEE<#1vW$VB5qNnK3Ksraf7QY}sV*mXVzb6ocC}FAYvGHc=y>+!8PUFVnwOgLJ}&S-)g5jhOnz$RQ_8m@^r`aWfF|$1Mn9KG_CI`5p59UDUuJY(L-&K%&Y1Ib2&p?E!!&cdbw;?V<|FoN*%FIz>(mE!y`?yh>^xfbohL%h6CZlg%XpHyX<CWnV%0S_2BuCdyQpQ5!jPz)@O2(f$6ZADUPeaee(|yHD*xarva2+QHEr>moSJ+TAT&CeoYFy^`nJuvX_u~S8BNDo-3Gf2z7Hm~m63Q_848ABShwseb|R^vWf@uoV+QA2&G>2RY0lG{goU@cG9Fj9KLL_}#I%569iEZ0Qw9@!O;r=8iVh`3!6)CvIY&Rq*63tZu{IE;SGu@dNbNJ<iwK`}httGjsi%gZd@zESk4|yD*6oeZ&MHnGU$&1<)noL$ir^I8`&Lyy)2Jxv58Ya@qEee8d|k7X%ZFPYD<%~bng+n5;w1##4DG9VMp4AowD8^frb+#^Y}Yi>V!6N=MJjfMjVr805Yh_R{onOzb_6Nv6GE@EN9YuGF#g%xHpUml`ThMJ*^~uh%DdvqCp;rKA62C&R=#lvJxk{Uc9fT|!q<6%7wsL-yJ!1Fl8FnQ2TcV6-lG`kPt&dY91)nB50A&%&(yS@PfcHUcs2(m($0D9w6e>nal^(2$|tW|G0N8rME==nCFhwMnrTi=v*gihNa~dEO<;gJ8M}9Yqwm!TOupB3@og6kb@XsGF&PInYXzlszp8Kb*%^L)7pZLy%tpqA1bgl~uA!&c(_q`yL7J_0CDvJ=+cHGbdPH7ET2F}$M&or7vb@Fg&N}78^YH?yS-pIhJnzNz*M;S=V01KUg{g0p*Bd3Hv6!5aQC#FDULx#P>$lzN-c&fI`x6{@dZ(y-4HQc25_JduizgMW&Q@2xBtkV1CigWNQ^!nE^j2Zxx~*J-hIXeKEa;6|v9;Dr_bNplekv7llz1VYPd-=Sr-PJ7)vNG~m3k27I-{i`?%Xvr4qB>aHh9WRbrGD{45gYFV*2Pjm&;(2=UA&xvr0HY)VwfO_^ypEtvBN8ZmYL&g{Q1D>pq;L|3}s8Z$-B=QWj~cd{!)EzT)|lC{hHO0s&Q6E=ne4R^RK_+=YO@hG66RpxMiK&pxB`FMHVKX)NnZqqA2x9sf&jpau!FU;D)P&11aC0ztib04V-75VSijk3JuA0J4vUAgE#UpHYF+9W^PDY(Ddo$Dj%J*ad~dBIb%-h<QikG*DI7ACHOYA&Ij9$O5DGZ^uXURy(yG^=Vc05m6-RTiZM+j!64=z*4#!kWk>_(zK188NPr>JMG@av-LVmkMGXTn{G3~Tcrmpe9x&FZ89q(Ba+@@*o!16vK-MroU8a2d>wP`?*FH!qikoJmz|VOw^}cHlIy&K7PHPY+tbdoW)t&K_?Y%g3v^xh+6n6c5p0a;!ZhX(9UL5>$5}j`MRFGT-JK;`ytaTE#57HII-QQzm&V~>8W7Wnm`ej*8V-_2j0urEf-idX7TEPztx}ya|05%E8It2-*Ikf^LC-cFzH^WhA{`onwWKwk6cItnkf^n7Q0+Fc#z%Z`IJJ|UmUIJ~cp;<PVg17;q!f!nr$|bX9;HYaIfYW`l&A08wr$(hFJ_AZN#q4tx$ep~j16kF>&kUs7sl3o_114uD6h*zE(1Lb!>~+hnJYf+f?X$O7vwxmk+6%|?2=WxzSCTX5_OlnB!^)a)*9B?)mjC^Dp#yr?Rf~RTv&v$z$|ucdGak;Yt^L}5urj05u)hp0hq+m67@7G7o{(Xd`>rx;?>vm5fR!#1Us>P1|E;t>AH>wY7$D_<{@?Pxx6=0(?;;p@+Cd8(;biJYHV#9ZS5sq@gc95lF?t&VXY>7IY+g+F=CHsos?E~dbIA9&ZuLI)S=7)m-wi}mFtvP6F>pOKmaHpkxE4(@jy+JDEJ=K154IQkYuFbEQv!@8Accw5D*Xm000mG0GoxnVU@_#H`@cjCK6>mEf0!)7l0{+u#j(c%DQMZjV-DWyMn_`g=qbyA5)&pZXL@9<i8z|{~B*Ka*89}1X!Tc1SU!I@4MifY`+Vfvq6y29SEXc7s^cZ;()U?SJjZGoe3x1N&r&i?pK`I^#>Ojy_g7Dpk&y+4H-aS-0a|MNhzU}pvDDw2qb?M$FL<TPq}{Q!$tyWritk>f9k-I@SjSKf(J?De-)4e0!0Opm;?t`e4C-W9!iXwYEm-qv*lsYlzx;4m3{-j*sf1b0ZAB@(u0(oNE&)ACLP-fJ7hcvyx3q1GNi`)GwhNTL&j6Mr^Sxkvmd2e4{f-3k$CKY!+xg)H;B6p6+eG5h{8F!gJ~eH)ZJHh0#Il<FY8*dsfpWQR4wxpT2H2gKr48X|7W7T?W<v|O?PB%dvt;Y!^ryKwETEV+{FcM|9OnAcu8k6kR4?lY_C@ROz+%rnx(zLXV(jfnP*uTx^hX+GmTHlb^#WKZ1B<$X1h8IO5e%QAV_3r<!;*Uhimo`e$6zLa1gA&1&h?lpa>04L+t`5NYLDA$RwFtG`^Yt0b!T;w?@|=v@*FakvqS&E+dTGtl0lm-mF(R+(%BYBhuNpuBt!Mx@wg}l6W*R`aTGeH}ZKH5El~5tr#KszP;s^g%RPspqN-W5`pa&jBONks)B*=j7B`IAit8{O^+tfe4N23jL*}JmYU9!G^p$4I~G2fq3L%`Mw)6e{xXo5j1OtaX>F=ii_H}fugxj-c{-N<!XWlZKTKA40O!Dova@GrXQcPS7!K<-F&uZx?!!_MfG82x#t@a5w^`H6OhkaaEm+AaJ}R{vjU;apK@J$~?e+drUxyJk&X7SHVHf$8iuR{}lGnAfRV%`L>=sHB4DoI_u*9GcoSEk|o-<pc)ku?CBe<|j7OUl!QpT+DGGz81tp70LJrKl8ON5FiYAeY&)6Zcz+-;ea@H)jzL*lO(NfrKXLdbaf9!d#jTlezXCUkrWbkc#)%q`41T}1s|HnI`7yxOca)&>0(>*ygeyRXb_6n_bpi%CUB@i3F=$Z%KO*iI$}tI}W0p9py#_5%hEz}VF|YFER)+|_<1@J5h5BiiUuuC-?0n6!cmq1PbHq%Aaf*C&tld4kJ)@wgqSlMI1)P4Zj$sc((jr#M<$LUqfK?(A2w5+|nY*8cNGD}?LF;Klkl^K4O}SCN4q@jC*K6YWE9xsi0)*w;i7dnGi$R+PbDXsCVT0DuExI|Q6oCr1wBM<6&U0NWe-?Ll9eeAPbB50>m{gy?AAFiyAXyntxEe#Ti`V2PAR&Pp3|(Y7ti7NNLI*R?MNkvZW5PgwnD`O0(H12#}bf`yX@AzA!V-ET?RVP#oMT8$=9rQog(&v5p0=A+T+a-hB<J%Yjlej!~z)lj*|Wt+apE?)`YP7egsy&P2!bO9A)BQz}DVbk6Po;r7yCV<*k@eeU%@eo)>e`PZ!@dN?e0HGSMNbPq3&wTt92?E?ESSnN|y`3F^bLxI-ZTYenfK;_z(qa8pCP_2Cc~c_O$ZslP{>fdavzTc<T}>)aW7gQEKrtRY<XZJulfnOp<cKl|NF?{qvf*Mnpfib)zsygHDQSzrLlN%k$`QeJF9p_nWG_C8&l}F-tP`KJ@)a}{hjpi7naale5N0GW9XA0x>w{$`1}w=z2!fMthK<W=8C+$7O;YiyP>nyfkGPa0Z3k)|G{rB^E^ZaJo_6DF5>k|hgLf8&A?=ZmAfI-ZkAhRti|%W9)WO2N^zn!I@uMw$_eug*+Q8QK^gKy%;ENC0{g9NQ=~)+#)y<(%!~l&tsH9H(8X%`^o>tt!&(NqUP%=UXtP#^jX&bp(Wk#F7I}rOC({AIZ!nQ8q(jPJSt80m387KaFI$Prah|WV`8HfOH-wIy`eIXHvj%dMD`z_>1v{irbG73WliU>K@`W3M>My>^MwIDqh>fyP#`Ja%6-ppaxW8?Os$D+P7NZts4{LL{tF^_s<(t+qp8mpQ#0*1O&T4G*bfDytNam383m$g}E+jq)io3_u-ef!fG*x>};4d;u%{G5rWHNj&)VdY|5(t&#I5Jqf3bnpzPttOy?B+|17`UpVUQp({Hz+bG1`r3Y(Ik@-PT;t(+s+8q?$lWiTnFAT-GxE=FcL2gEXygl>PA#o_gN4vtl39>%7sY}+W01^hYAWKNBs}hlYvv@peSWDfjgw5KkdH0U6%ylM1wWheF%3%+4u$r0D%yOnp`2+dz$t%$XdVhwyx>x8nvqLbfH+P<W3q7cN08EAVG5LfOzKv{yP_?)Oxb{Y$YHXn3g<w?RFjNvq-CWhBm;mAyW&lWapjf{sTN`6QWge=?J!0ejawR9qFSTv5M={UlRLPExGKZs^S989CM0nkjuoObyZWL;GOha-gdA$~7%#^to2QU{U9n9vt%ynH@6)Gn0clf;?;UsPYCKOp`h;(*hp9r=jNp4e;gPD0gDvp?22y89m(`S?pNtvsgt^RJ3w3*MbH15b)tn?cXG~$iEOWCnT~cB`&MZ0tgIn4NZ8tN>fyN0HfJ`YO$cmlg-gFRS!Jm;O2DT3HwhkDO-`9cRviL?1ZZQjU<Vhi(00N>eDTmkMS<4GzqU-I0B6dxfCPtQnXJMce!ii;Lfo*BvtFD@^tG81MI~wPvErUd^u)h#zDd_{fp5T|{Mt#>aF6FSpUoY@of>uLSR3JyK^05cl^{){FoB__z75wPHi4;U{;Ja`BA+m(IDc*__n(UQ4jK59>P_Z6WwKGs+K5^yqJDrGxX;Mi0Z3?0o!*M#V3bcxV3cB$I+Io<kaQ#iev!1SOOh!Sk-nTbJ^kSk74mR~XwoE<7hqjAO#=TAV$~*zh1BJH?uu6%E{nIG}bF|TR@@gkPKicL)0sLEVMh*C1V$B@PjFDUe{zO;R!5k73Pw+xjo6>P$WYi6kU?^tiA;h)vg+C<2y%=x)md)dhXrjaf&jtr$1F0>>mZ6t(9A@oP+r(plGP+VBSjwAuz{V*P4YxhGll4qeD<8owQ<>EPD1n;){-*)jFjra{vLAUyPaIN3Wd(XqCjNy}Y_)d&R^<b4Y2pFdn50e_>Ia27^_-4phpw#|m|HE!a&H#kf;QA@Q;=%5Is-U1Q{Pr2jR5os0~UJxMxvM9B%a$XB5Qn?Y2E3Od_H^DQ@~TFuF;^3;!>-S@J5`uA|QL*<Gb_pT&z(*(Hnstnjf-rzd3btyj0`#^$RSzJEJ&~x8R;tl_j|-U>ZI#wL94-cebn1`YT(GE~F`t_yEoVzmb!veNf|IoR|TNeJk5doY%FpVmM4cKYYL;f}O;J)NU>+;(ICl2V%h!pyti?FX{d!8u7C)<NkP|z`)3?6AXluAS>4c?fk(D4Hh{jw4R%}mj-E4P)+Ba-+Q`qj4U&XT`410P9pD^Ez)^*?qV7KCkX&-E&CM=MT}u2V-Kn66=O>V=H0ODN>S-@V4Dcae$5RlXP``$bUGk=>IZ{?vnd}Qq)2QwflkL<P|=p)&|su@`D4FDy1q(8*S-NPW8e73$anlnQd<Xf^RyV@UpTf9-~26h8+CuD^78tf%&?1atrvdQk1L<A4Un$zWH{zM@L@y*+qgj<%3kl?#C)e)23`U~H@J7aNg1^q!?NzR?OR}iu$NQ91t?%oimCvr33Ck610PQpQGjJ;MmE;UQY&`4c`x&}j3VMjz6gr`#DhlDl>YqQ82Jo`O{F2Trjv#=r4r;UCH*|eP;ySf1!*6E=R|bc;z@wK=wX{&I)kW(1Y2%M*m_10n-_CfhzbwOf0Q>xr&(%k2=bJ~uyifDFQRPGV{*D8A90Qoa~S3~z}3=LHB%zx&no*=vkyDpwdySW$=FU3bE*UiRc$@rW5Pz^)Jkylc)59TVaRwKg`YMjcE3^T@rDIA4#I!8F=;1d0OG(-*kc6Iz%Bu4l%>R(a5#<E7Fh`y)>krLc+i;_C4>#3zUYBC?qKB=)}SWhGq{3BXx!T5^Ud2pY{~@=HET*T!O)=cj(=g{XX}1U>YY@SPp>a7cWUKis59lr3@AP8i_PyHC;lhw6mKql8mV*n$KcqQDRb#&Mu#799}1S9zD#ii4EOOz=_TCDg>A<DUJscIXSfFKH?2KC3KIVzQte-YMgob{V>`A#;d7ZVAvqK)(TQ%@<s7oT`=u41;PkNFC(9O$0=~?9!9@E>@Zbwx>HreeimeDWqEh0cN?qCQvFrwVTH=+3SdXr_i=<(B((rvA3c=~0uownlr=533;7!WG>bJwM32A`mG(^_5K(x>&3Hu2@_E<x=FgxAzvq}9}EO%psH>sL!F2a)8#`28cyom%>vS*feJD;~0)}CAc?2ys$&*iPyJq@R{_&Zp*&{^T}F_Yc2+sod8agIjTHJlq-h<Hpw4kB9PgIwHs;n)lboOCOe0|J7^c!2l8LdgmW$vigOdScjeB}GtnSP#1u{&#n@ZIpQMlyWBZp2)txeF)7_1#HE~ilDp){X{v7*D~e&CbhCSN}*`(o=~snOjC6P5P_S_I9t?e!O6YK2#n=VcXD@t3i>57dZK+yXu(X<gV3kK2a4YG>AZQ0!rtp(7GdSRi0Z*WxY$;VM%(ym{!l#hk3UlVqVx@YulN`X@c1G}6+nfCxCLqpa(Jdoj|}t+?Sp3b%mAo?iv$MBK6lsTmovzCk<TVjojbEH;X^k=qT83BQtFTUDKuM1s+^-fF_BW7ki~AU@Y!&Yl^J}%0Fhr#YQW3~f~O+AGOc9B!KC_kh0(N-95>c<&`RgZ=F?B0J}zn8qzksar{P{x_Mm#}&yh9h<r~RiPLZvU3FK)o*pMqG!N1u_D?|>#R|BL$x?z6m)E)pBks^^0g;Yg0Qnl$&tRBEipJQs`H$@t?Vg1ypoGU&PL1f2TodOWFsMRtbq?VTV4wF;Nhe`HIpebU(4OCUs$_$ayPm*|GoFEy~*a#^?a*vZ!2RWQ1)99nE;k<gzky123iWB4gM?>C}DLbPIk$>?V&4=pUxXmTbMA6l-0#A^aQ4_gK1(=~)0Fm@B54}XW;kT;aQJKjhZR<M-;zayDuFE^{5$&7g0QR7J6TB8`vyws>!CKXwqHjP&v0Vl&DLBb6=+QN{C=pk;JW^Rg$+xTWWf#dJcO>@8b;3#XY;||=>;RCJ^ag=E@qfV>zBSqRH~tcH1BG<L9=1}Ktw2#sv@W7CWG#s?4oBG;12Nz);e{LZh1#R0%66C*zgNhc!U~Q*=3&QKX<TDVXkQ2EFMMe|BUT?M>SSs#gZnB0(l5rp<6ofc66%icU=B1yIBM$xvsI~RDWPX>U~w6b6RxxO6WRxS?LzAfR=Vf7)cZ0_I2HIbrXprS?5G7@RxEDB>{!s93y`Hd?F5V7&}o!}q<%d*2zv6L5l<gRYb08eDUmqq*z{hyFJNBOrNO1CNGlsWA1x48qG8a7V{1dNnaw8V5jXsx+hlwR0Qo^48jDHa4I`M+j*$2*ydJ4S1jZh5md8TXLP_9;*;+VjZKqHw`#}_<!(uO6tRvY5jCdnPc2#f1r*|nZ&87nU$dCcoLa|x0(t0Nd=p}>{W}WfS^yF)NrcNU6Hxr0#bIZzuZL;JDI61`DY?WT?yv(0G$lj$mNQ=<EQf?|A0)SS`C>#e6L`P#W8ho%&TaE3Z5*Z!^>y!5p--2{>1;a!{3t;XG<2szUD@M_&e<-Q!y<{(z0mjpa#t#tj%1awW<o(bp0*6Hrr3Hc61+({n1Hx37m>pToB!5Y^6Jp8%1~ix1_sdBmGs|r7{I;3FC())J0M6=u!w7h_K**p1Qk7?I!oi>G@N_B(CPbrF{oBCa2~v`I1eTOQK>iHX9f7LO<GuWQhV#;h9Xl<F$NA$SKSbEZ^F$EWD(})(D96BYE==L@lX7WP&RA`5xx-=?K@e?N&YdG>EaWukn<`E9-RnIqG{N6Cpq_t2dFh}T9G5jw4>L2oUa+_d=^Rhg*EZU?M`*&bU+{veafHh}u+)cQ1-SL8(s6El1i_r3iQtLBvl}>~^5-63_(}v1re=}kg>w;Z00CzJk;gmt@V+aHXxR32YP#Z8^1o~dIc9Qr(4DlB&0H$u=rEz+HKf1CoDoh{3om1c4-Z*8RD{H`(f*J{%ni)K(q!sADSm_gMgPly=Q7^YjH^6fU>EAq)j~^WNQ@)LpRgKntsX=ur${=wjf#QztZH0E96%+^L4hcS<e-BuaekTcdVC1%>Vb`x;OTVcu<6ze(4uM11R<Gc;mo!J?$z{XDxJbIb<LMO0KODXJk~t;io3l<*E)u)jZLo76(a!w{EFV=ayh<>^?-a)M5fUg<GydzEX?C_ya~Uax5Vp7dG3zV&}M{Z!9M1^32)&5_zeI_Nn8|aBo_G0A{QX1%fIp%XAUgU8i=i(bxk!3+ML!-btHf2MpEV-&t4`UkcGjN(n=q9&c{bHMIpd2yAtq4lJmsTp}@I|sEPG@xB0tF5`@7qxmi{SwSA^yArz@xzJhg+;t6wuYDM9YHgUCf(40`Pq%xq0aIj9p*&oR&0f;35*$pk1$LH)zoKeRQdHmLSD>IT8oX~CW&Ujq~4#oZO3@b?qnERYMBzos^xRntU;Gfj61%19!=Kb}O#Zx@tDS#Z6w=IPxp7khuY)@+2@+G}|eiAfzaSed=hNDfZ`9JFhE@Sh#mo?%_mdP$xqx(ZKO}gqnT1<m=NFGjm0*lQZ_hfxh%NKuic|+>r3$SKB9g-pxFccT6OM^jW8cr-tzqmL`?;e^YYR-9??4GKCBZCy!H?v=&cvESYl#q|3N5V^G)LSis=cDSl`Ob^O?sm%#_kvh+o6i7cy_h6dzacbR8DlmyC=YVY@0%0@2^w?Dn>{Ja?7ujUl?SdYNoB8yU5yUYK3T<lpJ4g!LQp|}Q{vt8wW!$VgYf}Ns1e=lAiy>lV1$t(kW4GPSmkcXIJQ$Ix0hPQ;ZR=Wve$}1)SiM_4$H<;pNf1*3CT588E~AKA{;*1Chf!}A@N`p-=HL(u+#bCjiyT6IPj_^5)<F^s4PyMXGDP#5(a9IhY7F4Q(H+fILW29)8)WaD%mkOdkEMaG>&rWSDFph35@vRCkP#Itbe!W4O`?Wa2R|MzQAtR;T9u!ENQv2gICEqfYCkZF>&*8$)Jd6Wv=5b)r0j)u$;r8<wMaWxNWzv(zF3KouFI`oeBPI8iY=Z5YWpeb!m15Z6V{jd!+YAb)iC_m`h-V3a+!D)`4!1Yz^BRaYdn8vjBo-lWrql%OyBOji)XjMHXqIxZH-%xIdn1^e6yix8gj9+TMxV=1mvDXzZ+!<aF@IKd`7??g7m$VEi$Mm()>D2e2-_EkTeMigI(|+Uoc^&1Z5&sGL@5XA~^WD_Nod@vK9M5Mp8c1e6FUePmq+d}<YVBd7`C2|eFK8m>nA6N}^foN*gW$9g4)!Zkc7PS1{{rGP#RmdGZ!wHgKrYcOr(p}z+TAT@$n+Z=<^4)N>!p{A{{f>cQ})W!>0Jg6Q8YCF9!7t)(o+n1KE1U;fzcd9YpHQU7r%XS0h2jhkmkS!4FZcCqOLwBgV(?6{aiA3`~Xzby2D7kM=1S`!1sjcN^vEoGsu?z+E-9e^NU5XVDRBj_CWIFO91cO}%-K~A*fxPp{rpsM7{|OVMBN{hcEWsKzGXWD|-wi^I-dUz_Isx~cl@iGDp~&S6dxSy_Jg4ha?Us2_Z^J5-kQ{YqNaVF9e?IrYA1lu4W#dysj+Wqp6-T$1@HN88Zmg1yt<b9jU%(<qiRcd6Hum)~GK>~Ix#o&PeZ}F;NQdtJi0H$Mz`XxIF}8t$Cg9e$!9n2R&FlcNgk{%Bv)Uq3v#yhFhr=IW7aQQK`tsdd1drsPLK;FOkyHVU#p@h+|KA{{(|D7oSZ6D~0Z0YAip!HV3lCjG5v7H8GA7Bxbg##Pg~q;qHoH>)4C&h=-4jM?64tJ6IFl%0SCuwll~lYy*1GAAO#gR&`nf@$V$Vn<-<`Ix3p9z;9}Q-&g<jSxNoW0SppevLjfAb{e+lB(Ud~)DOc{5G6&F@7h(_+_9*$)d)d{8Hz9Ei-77Kgjc;~-N47MLHbO*5%8ir9)!q<I-aDyS&1m-#VKC~UddfF;)v<s0&;e%tzS5G1F6Kudh6|lu-(t!u1JGQ%45PvPX$+6CwKmkb4%eygNFv~g`Nw7zVz+Mfm>;ZwHgC1PQ<3w<P=wvF7GQEWvWfC>;DQ?XA#pwNGnxUi@*>fc_qy&OJlxo9%TU=4V<;p~4ReT(XqH@BeS>sOYcUiODMsjjeV=YgoVA@kGJaJl!>)_VGdZRo<%i{Gu5X@4Gh>sDrZQOC*LG6CsaA8SoIys*C%`L&uyp6Ul9<>>-Uu#WymV9)Qsz^Ke#rAeFc?lpQ0)u!mE`*kT%5Oew-jedb>GE5}B#qG#(<p;n&~VG)bDo&13jFb!Hyp$NWncxSYe2Xx#X6AIb~9c;4PSyd;4s?4hX=F2gwD6`*Z3<wrS9&AQjn962t^jB^D$#cO)&72J@rv}a+9D+=UfD4vd@J|$Cj2}?lZWk693VD4*!8crA=lkC>5M=%RplZ5p9%#lKyB*GN!}gtwtYWQ9gEvA2gxaAP>%_8K<6FD#<Y-yGDPcm&6Z?5h=J(rY2KZDr1!b$2cC8;U*U&$n+8FoYq@%B?dgikSmUAEef(M-CxSMRtPA1#4}~uMk`=ume>;zP<$qp>{(~kfNG_%9nVslY?yO!WH9+;*`P2j2sraK>=vA(jRl@$BZUugco5WOiX)(dJt0x=h7}LN$<?g<ybrQ|ITV6LsXmZfg;sEB_`bZ^9;M9nxvX?+VCq*?_bsdJ%uR<Z(+j<qtX$mW<0bF7N|NBV?|fBx3-WZFgO=LlB`uhkf;urK#6Dbr=T%#@?xSIN<KA^G?vuN!)A6+pv@hQWODz#wbC78`+bIq_?;&G6bQ76duoZ&15TC4)<kCt-N%<mBO)(Oelab*2;n3rucDk2$7n&Bor6M=p9?g8aLx6XbpRr>4A0*THr*YezN**Yt=kClnJ+-JZ4JPxs>P|__VB}~`jhbWIKpFJWoke~mEk!cuc!GLgD$b|ExO3=m;QFr<!T8^LdPt^zE0M#_{v_M?mMW<}ke+j4aDWaXFvd}C!)6G-uQ5q2yxP5X#Yri(*--J|F_9LEWaKcS>)6y^7+Mr?$;}1&!Eqqn)YtW_Y}xr^D8N){)Q2jEF{z|mQR|-0AK}!bIfTPl!6~@qoT1XLSL7Lp{NT}pQ>d<~<bz;Cuye>_x*UT<T6m*wXBPAh!roWY^M#j-fs=TIWcS$X<iN^(>F>(wj88_7nyL+xo_2#9!&Ti2+5`3Od+-U|D2$+T*6Jekm2^^|U1P-V2mm)ReyZ<4*MAg8&ETVTPRQ^hN`>>sJdC#d+u74o;5rD)EkM=#ny2IQitYJgo1i<@qU=1kO43^n%>oJ}8AV?3dk)6lsjeLsfiISr8VF*;?Ci*D9U@O-(_VMXo1kw-yZac;cxvQ#4EC25mOMudN)fz`31E%F-wEKB>2B0a6^E&FcjnR{`?xqV>$sW+8A>>9WXr1y+;*K#`<w@>5SE#@1TGb8jK5-fRfVq0+vrk!LK4zaxQvB$pi`&)t$iI`OrWu2x0>JmmIj8g!$)WkF5I%71x)LQS^;0nj3(kooiI9GlSA5-!cef#aI*ZD!?C+U!V;RUltXHZaW#4j^1NZ_<i92=<D`NHrVkJc3E%zA|B%B4K8&rACs^sX)?9DVQN^U>sY6Rr0M7E^RS-SRD3*KKo$y~WIf)B)Q<%A7K71k5W_p0sCdRKA6sl&8AAW~JfCM~*wnXnoq|`-xMGtg5BRcqDgQRjsfq_cwWRFa75>bP<_+HUEje%ja_E3o)X#t|5YN{^2VJ5^qpD@BKsnTrv=ZNX|?l^>=6d`UvJon$Sr+VV)_78V0c8N_R|H{#Qje~l--5zG5GUxY^#g$+QWDe=#)_}!m9&Vfs#dFBh2O+T&lMg3?5*ku2m-WW~LvwrLQiwsVb{iAyt;>>gCZN2zCU5RINeU5bP@MTL`y!q=OB0Yg4c)K25kOG?rq<WFpy$yiE+c$e1qsTiFWlH@I)75;8HTL-wwIb!$Q!%N4ssmht0UBpOb@_vfCG!X*AV@@)&igi1XT$qH88|g9Cj$yXCuusZ@x1H+3t{hX?-oNv6s(w<JF3O$c7Y9dOMicP#-}R;sM5<iIq>>mOY8cZFc~^=z4w53-D8!Ga+qY<aV?E#Pa(f)iA{9O0*_{NT^v)Dfx`NCSy*Nc-V}y@j`_tiP`Upu82#((m2<3R`TKU@5yku<3WL6@ji>5gNT5<avHk=H8W!l_@gb0J&TKf_E@RpMX8hw`au6@aD;AKzq)Mv9(+?DeE!&K9$<$w6cM2JT`wdcbDIP5pKGN>6{nIh*U1h%Cu0d?UxncpLev^{9xa7|CPHNCE{6P3cdN=Z{wA_OhZBZrWpg3(B0pc@?3H<MZni)UL12y8rzjLFfEU}s|FAGR4<c9PV|CN(JT38I26X=(sU|O3-WXbc<iI2oRRKM&hK7YS&InTcNv6UnqA-ih(R<VgFNruy53mWViWQzH9zXw&P(F!5_{9a1##kn!@-I3#nbC(p9SX5D5h}2=vhWVb>0nF8^o4OBCL|iDDbymoh&~YV3A$xv0#GuvJo#KetK*m$UusVH1GJ(FR<UP1G75Jjt_*elA_k~`NyuinyM{LNnQimwC;x$HGZS*tFswX$SKDG9q^uC&R**yIJ+cElI%B#e0JO%<&>DK`V?KAB)UDdm^BbFJ{<7_}zmPvl*B}u=fbr~{*ECO0_T%BBH_q)mnOPYYF?_~U;6*VHrW`3=DnyGN7Qw&+95p$H$?n&K{PsFpzg$)JI3Vy5$Z{l(4o6`+k|19Z+tA37!vJvAp?cUVIPU=?{9;V8I{rIl4s1mIaAenL4~@=Ww~PTYO20kMar<nW+~&QtAklL1OT`@Z+mxQ^`AcPo_;<Fa+rKX_yL&pfC<5RPy*PKymt24_K3G8g2B{6+K%E50pn>6sXJN^qe}P?A)-0iU*VQEBI6Qy`u)bGfGsKVuUW&3jo9v)wdJD9D^fSu#D^eo_^c#X{L@Ayj1OVUiU@HGK8KFt*WO0_-DTW;v%()M+ahi}CBRW3;PT5>jU?BaS#Z!XvYr7xmEgKXi{CXONmKFD(l#z)fTB2yK=a7{2A&11y=LM&h=(e2#|Lx>Ii4kd_U0*@VZ8(%;WzaDXa!%6c@2pGuRa5VS7v0Pv56|X-2xhFc8ScvvUYsEJV+vbc0li$_?i-)+Nc%=EDIIrPk(e`2&N9e0R|u?eZebE(;`Gk7Z81^tq_E{S_?@hDETa8~g(cI@ILkpbuXj2SogWH^=7Np9Y3p|`9MgO>Z~-FO8f|~ypB-KSxFk@`%wIg^5H06D=qx)JkVASDUD=xLt<Tq(L4K%EoVW4Q_8|wo2m(~0z2E~?$$i_A#BB6d_J!73LzCkK6{3!b>#DILdSW@TGjVcY$)MDr<18rzZQR*cmAqSwKGt;Fgh&3heO%N8$8Q7N!Y*I;;-wO3umpd0>aI^ippdrN=CVCs{a5q!Z5ZnoM24a(TV*OXCmnzRDez0DLaA4Yoz<p1uNyKTh(RQi7&}7logi%s_jpIERR7`0;egt#-8AK20AAR~Ov&KPOCecqxW=zRln#EW+&y60;qI1X>)#GT<DTM&0jcR+T><bO(wDM<t^|Wkc2oi4JFJlMjZs|NUbd09fh7n5^l|@R6l@js{Cb!caTQ47N0uv23~Z=)bj&P|#S%>P{$l2=cQ24td?G<k$Ky`HfhrQ^ZFdSH6s+Wa4WRkrPS4Fyjs`Hy7&>a;EBtadN)a0nxEMW-FC?@URed}6hiKmw?J!7egOv;xkQ`B$xzZ(tVo+t@7r5Rf{_>zI8jBPe<M%x8FV6`u&FCm*7}T(5PLd;q^yRP@wm%~cRBLmmLM?H{C}niS7t+|ui8<0-C)^DS6Zqr2r=lZ<aIa@Qle;}l-|3O;A<&e}w2!xVPI)XcditDVG((MQA>=Y${D~JJu%c471wvb6XvL6P9jXoQ#DVoCV!GoFn~jH-jp?JOzD<O=+qG*RL2Ap7t|TPlQ-{o8bx)X()_$-~fENS=5WvDW;n>~0YV3cbWfss11fF)5HpGZ2W`e^jk~R&RI-AI+S1N#Ub2fRpU{_rT2RqT|!$z)Ez%a)*R>=k=_)g$xeBNZHz5e5sWe2BR=Aet+(2{f_>K0cg{wE04!Xc?AN$O5-90H9=bYnf>;*~g0W;hJ9FSKG~@>4V&RyG6wo}5H5^&hVf5|E5QCmivt)?*YG1KRe6m2W3PA_ygZS}8QUDFeKX9qtf>jY&R=D-NL^Mb(_Aoe?z8Up6?N6MW=w!SRo&%O|K+m{R-+5ri%E^LVA9OSG^L3EPC-F}R-3-6a&excPwqL}r_~Q^1&wKEoHNS6~tb+A3B#_d|rzvf&@st4C-#7XrHyHv-6{+I2)Z$BF`SUH04Ju~p%k{2*W{vJP!f;4#R)9^X=qh&cto3v*>S(3M7LG{*!pti_L>!inprd{5?|i0kiL(R&Ur`e0JX(TyFxS)4Ibl*=Lw<rh(@16Oo`){OshPQ;x{7Avi&BY&k1?e=Gk>JZ0WVT%GWydb5u(qGst%lL1YV%8}u4TR+XFL_|1;9oBsAbUG~knytgUeAXXo#M3nYDVSg0Zg4g)wF0BW(w32A<98a*k4|`rR@V1YihA08j0ovI`#1uqs_B6`g$tg8-Y=VWNW5)1Kh3`CbCUNFU`a*D7;~?h<F>6hm0&AjnvIlHGnylJoK<}mVI0vx(#fR5R1TNfY{8@=JAEWu&v9R%f>#fkf|4;aw<ID&B^UhVcA%Pi6Mwcg5^<e-O^cuU9@wUJlsFa?lPIqzgi>*G)b@;`AO70xOVnWKJ00<vi#5p$#&I-!_qBJ(pgigqeRJWIq^4%P+=fMt|f`5Q8aLh9*|3q9RqH5HOjmQ(h9N*#`a1h)yx>e8}c{ZU2C#75sHhAhCTb!910@@hf-)lhsqG?R4X>6<Km1rN1KJ#!p#-K^dPHFIk<G^Em|t61x@t)9q(lBfXBeDGtAQ%qamnpi-%u~oe2az+`sqzxO{HOX$p!YgJPHmD5X2t*?El_7QHLimu+YePyaskHTW`nxs$IhT&j+Q>&`Mnvj;5b|E#>`iIAAz3GQsH&bKm4$z(BI6L<NSGa?4S(LN=ne_}Y=Q&9#3Y@A{?QAIq8BSi2*@il%BrNogmpdY@9zzCP(fskH^h{85XfMc*ghzKbNWgtf;<VTbldc{cN-e_8q2YRDX&BjcOJj*@fs;vlpwX7YlWVM>_hy8si`y3c&Q=+5ZE*ow)nYoGEsp)VYn&Ya}cGH@4(qny^J@ap!1tH&;f<qfy+e(VG7Vr?=h;$R>!>AI`0j4wC1sR6Ab4s)}xT-E`_)s!i^|1x+d)Ue3k<P`p?V)vc(2<|$894`TSCvEiIF8%E86|-shDz+cBG3L9AE$d1dx<;|5ERTEIUW|65Np%dpn+GfrqVg>B-9ZI685So>e+Jle(*_-Q?dZil!%4H!ebY!1hr+b#tDpnSl}H<8#kJ_Lh3LJ0$nC~Xm|R=lZDB^u4ff$Qok@UK$UO-fS;}8f2hng%4@u4eUMs*s6VxSJYW9STne6E<ee$|<36cDcFbLkP0L!$V5RRtP?RXxK?n5pF>se_3_|JZ=tQ*9LFB1XmR<<ooPk;s<|3HG9%vnya1M8?lOQNc{1HB-fP>Bu`x0YK=o8CK1|j5VK`;e6Crg<&j}jv$*1$}r-c2|_xeqF{uL#YrpecWuB%CtH8TkrB(efz_!7@%HK~>J+LfjdQgPFemPINtT2EcTdJ2>D3x!!OtceLeq%-|gXzYoh#c~q?~onkjYi0|!>Z#I$H9#g>E7D@2{CN5LKr~Ah{$;pv^p?hqoMXUZ;1L7m)YkMg{g!=uC6<j_APfL|B9bsUMv6O#7ZZ=bt7}{hpQFhF!j4?95VbxNba|MRYHUB-l#T|p7?`(adA$K3FFw0;wYM>i7CeT8~*G(aYV#<p!L#THMoF?WOL0gKTmF>7F@jp+eAy{jqd;X(VyZ7QJ+ie2cJ9y%LZIQds&C1(Ay3ObTB7jEg8~x^5)Ajv(j{XGb#Jzvili6v!9N-WthYVom7>%fVn$xmLIQ@2k7z1!?$PHe)NVU3zn7J!aIUGn}!p$1q=)qBm&In4bk<`lK1VqF3Jej}}d`G!&UjwbN5!Dy`8p51|jVpJf<IIw%gNyaWw<f-hD|cBOyg-*T7Jq%7<e*3bUK{81xE{sY4xn^$yq7ep_so#%T~KGql1YqgilFkM2^2C_pp8dTAP5w*^y-(Ye3!p8X0F;pob-LJVt?$cI&Q%i2vx{xmH77Mz!pRZ+`uvRi&DYUzV<rNE(u^gFlN$$zhz)#JyRH3EBD;g{bd7N9XnM%x&|=p214dk0Rx|S{`qGf2W!9*g?T-(0g<x{PbGclOXMIa)KcUoou;lA$B0~3jI+Y{xck@b__&&N^let83BJLEl~;XZmISTM%8;kVnp{D+RSaD`MyPD3u!9G2k1IgIOTA2>TM{oyb(Q<e@$~p20Rwm7tyK9~&yIYB^-e`Dk6v1lK!!?6+OXFPbi=12dw}>czSA+un;73lp@4bV#)BNnU<x9DTM6QpC7^15Z!iHqkh@MW^%rs0?nXqUIC7kC+RQ}aLL%$3nwD=#5!9y;kdX)X2w{<vMo`f-@$diyMEkqekxkCUU<%Yn3HRnlBQ<F~9)OgqT=dLr=z45<wn#2~Np`7|&11R%6m0C}*YKh#j>-%hD^B{2Ul_~Nsl&QnxK~zPja*bgtZq;wLg?fYHyELi7Wga!YywrFgEqp-Dgy%Y!mB&>OI4)>>8zIF4r}-(U>3k~%s7~biatm~4u1mM>aai*0dCMCK{1V&lfCqjXe_lHg?%nHXc@sN?v<L}WdYPXT_Mirt)kvo&o=@o{B~v-oklD(F=z{+qv<bJe%LsAEj&HPaEV8DCbN_gQF#76c({-{aR-hG5S2kirz@ePeYR*6KejvD5=V3_;7mGXURswuM?Gh5TnPy4FkJ?y<iiJ(xdVyl<ON5Z=A37T9_-BZqPGr}QQ>0XltyBLR7qiA1b8^)g)k3}i}T+-tOJg-!#7}GWd|IE5Z%y(&mSVw!Z$LV_A1oCgpGQZn*IML2cL}f`)<f~i$|^c6q93ZSuE8CArG;2b5OAjnAt{=QP~REy{xzlX3Bs~^J&D&53AOnZ@0c7NbGoABz-5uc;}h7Fq(7pVF{<u7tgRVB%?kHu(<FCYkj$BMspa2>+JVR)`P!dl|o~{;R(XHp?3~WOqCBi#vu4$EYhEj-HuzFm$0j0j?cCH-|T0a`&wqaBXt>sfIES+KtmtK#N$q%TUYgwla8j-?NB-SH;W-wM#r-g3pi#1V@G~d0{9))Uw9x%njCdZI{^2F)DdJxD~Tok1z3{IP&^N193&F)D30sh8#kNj0i?DLAeYOwRdk#bMx=omD6}#Zn`aVg<yv&zGz+ryHONmDP6lh(y781qGm{ZvKNUeMDLdGC$6Vjt6D&v@r_!KH9QUnTE!ICrc5&tpeVwG_x}%$5OG#^&nL+}BczAe^k$zQlJzA=g!H)HwdrUKUjt%<UZw!XGE6tY{=@UQr&yi%;hQ%lFx2y9sHO@rXWMjG34xjZ&MO`Sb^x9)hN^EOV=k-3yCYo-OL>AqijK?1O{9H@xtA*#!Q-3*VQ_x$uWs-(+s+#B^Yg{cMC_qhuenJVdani{iSb<O(E=S1p*TPDo84OD2rCds3w92+Y!HLBL?ZJ0C@E{kD{kPMGy$eFGP&mnCrV33fGcx;!wV*l2&ebSlS|xZ!K>Np9#ug+#eB9v(cJYlxn<mXu5NerA?`~5VnHqdH$xL6Xyr?j?A{x+JL35|XrI1-L6^Ey2MNC?wSLvn_Lc_oEF@WceEe{)|koAitZdb#-6oMtpN>U6dd8%+4TN0KbL@wCCw((ZWSp>TNVa+ON5M(i4ee_D;sYw@c;E#V3*K(oyWXtQ~sIBR0V*ddOzjRnB3ZBim=M0#jRgr}cNPTot!z6tVpmM3sR+`yHtzRZ@dS^$rEg=CAHeb3Q?0dZ*#xCKPj~9F|z5V+Rgd}5RfAOByy?S_(<xK9&<-CJ30o{(2X>+D>_rT!_d{|qRQNTGVJ#8XTTDw2X!xyp}Z0<{qlD<Ex8Wpr^&`OkCXV3Ji<3oS#es4H3O!$aa`H8AzMZ_URcK9p7+r`L7ppf<4e>6To5v@J*FOMcezx+1VuC^EY<?5QTy=-WT$@g<~R|h0brlzP^%R<L5FJ`-ct*O{WukA0d?duW%qWB%vm$|KPR?RV+>Q_ma)_r5y7U)Luvf7~shO5FXob6Fb!N_N^h7fYUx!JEN*CAwy+C>7)5BLfMAoDXewK@r<iWO6Hg$3KsLWP{8jh&Z32OHqO^?OZb@%}uq!93g0;4Sf?#cZL)1OSsQWn@dgLk_B+_au9rw1_$gG{fDQyY2CBES>Q;7Czt?zHL_tr*39w_H=UQXGX)B93N)%>vAHOW<9Bwy^GJ#)q<|!oGGlxYDV_dP^WKtxMS%5aGsyY?^!sg(jPcWlkhq{c)>EqTqM3tDrWQ3>C?omvRTr!vM3>nJWfse=ua)WT{SOT)dubcR#p+r1Q{*v<n@GdBcAPxeXh7mzH*0K)bQ|%k$E=>h@}6-#6q{jHh%_vDh1|_p59yzBUinjoLCgeEK(A-C(y!Skkx%4nXvO|z-^U(ksM$mWIUv#B$B?Wyqnp)+fS57YNUC(2#}K7U=jeL0G%h@AWY4CM#i#N*>(}v9D(@je`hf<tsPsyhyIEV?OIxoscH<Dzdjf|piDDq9iwjOu;t#@Xi+{ghkHg|f*SmYsrdVGy~|&7Gyd1_-~mqnm1<~h!wDxaVa~o?m-CSBldfYvMMZyD*(y$FpQh9rb4Q~6j6<kmIs9Z)dhva8Q9|wdz4-XcM{x6H*Cn!wc7K~@DHX1c`AK=@CiKq`x&Vwqd^}7~A?wZ_ucjT(_N#eOM+iF@HxhlMR(YYx80~_M=D0;mo2`-J<wJ#{Vy@4XRRr_aMzK`_o1Otr(#Z_6j1xJ~S7hhgwEXf554G7HKYy_srOtz^OdygT^v6o3b%X2|LjPOoMr?ysV{?-HQ5b93VYG3u*wLkfZP1wq@FFzo7cMmap;b+(`rRl;2BS)WMTFWu;zWG`y`6(X5}-|lBCT$37mM);Nm#HvnO*`g`H4p0j(G^YkF?t;d@#j!McR$p@Iq*I!YqQVp%{h+>$S@i=hOOBMM(x`R25e?=YZSvl5h}0P)t{!BOdLbNBboL8BXMs9>mEL)O9`nabqo`5O+1!Y6CO@S7lfgGSZuj;WEOGH1`ZHy_I%fN{qMJGl7n<EZ>|TB#bXmwD8%UJ+3jOw!R&+7KJdM3^9}%6#I#g_lbBVnuPtjpc|x&c^w=1J&fz*cV9?@1SDet>jFX`2a(pLvJcIbW-M~F!&E!9fkmARjUaWPEDm$r59T@(JCAL*WJmE!%ZH47FjOW51w@FiB%FTsT{hD#i2V*KOtiol1x+nx0ZC^tTdtC<7^+lL`Bw7u3<%h(?dl5W6E>?jdG%~mRJ#sP+$W5Lx7Q$GD^a`8Vj~s+m!#h`(wrpuKH$Yp-J3gWv+OYTZ9EwtPH?ZWCud<M7xZGWMy->uT-_n{x5w5#jg%-4$SY0s3dP5>b9wA7ol>>Smg6f8*}`Fpyh>ooJe}5=Kr4#VlL_@jG2;tX>nMkDc4AV5mO&bEnyR7AG|h05XvKr;BpYTPq5$0tV7~<Z2NwGD-IF}&6@t(p^d|G9%XCFP0K$5w(x9(&;Q&&+h@#Xx;?W<E&{#~x!uvBXtl~0`*w@ovq%H=)Rd}VE=>U04l64%a&C*Z}@=GVUg$$K_GCf;ibLfy44gpL%@e!m^sF$LLdaG@as)~0;-Lki%RUsU>RGTxWbt#N=AZW)8*LweKP)H5C`UEFHVIi<HCfgy2IDBiS<jS5!uytplEfS*C$btfKkjz|9rBx~sjv+nrPu4DE8y;+}f&UPYelJrAN#t2HT7*Mwb0GMblQ91?HhEh~SxS=_wx6)oFEB79Oszc{61~spQhuniN`3>R%Rp9ENt!mtnRE{(+>m|_&(MxUO%!B9l9`wUjGYG;^OV-Ayv-}wZ70a9D19`6KhzLfaU!iGVT=Rt&OxqHyJ*$<e=99oCt|T-R{9hjpn1YxrlDdmk+^%fPv3+<IYuh4{pr+oRFlVHTjS|sNCrQ}a{h0*^~DRLaOKOFcQ-*`38s0d#Es1wOwE)M&3IvkZIP10eS44LmUZ`}{baZpp83e;mYc{opKwXesd3gH3=sK-WfMIF^?{Lq=S85ykbzsniI36&1Q`N~<wPecuuQ29*}JPn1TmYXXGb8~(xJy}fUcizl$4p7<;jQ!*x=%y(w}1g;9Ot=lmfB>9ZWh!*WYfPFFGWkaOez)&x*utz<dV}1Vl>{xXBN{Kp_rDuMN2oQpjS~1AxgOSr`ipD=_L%DgiR<MU7B2FCGsCga_hfj7-Sjv#bxr5+Ku&d2zo@xgDKye>+~F5)prIEj>AXUE9C==C+ZOx0`Zv&ggPod*+7e?~<GIZC|^}z1k}4OytyDcK&5gPb_(m`)re!`;nc~*IlM3x_a(v-?p`D&f8cSrgC><?=;!lW&7srm$mKwmix*Kx4ESaSrs355%WKNM?RIcmH63k<t{_ca*ZF;mpSv+vR>4gJqeFJlJG>l3k->gh}>uf_+xks9|c6+WEe_bwPoIkO0`f;R&LhYSRg9{G>&Z;*;7u<Yc}{XH2we`pcX@Vum*5!<c1`G^j0&R5lIO?hAJi|CK(BV>N-?bZ_U2@nH3iu2ogLXi0DxN=k$H&Wpz!}x4E_I{pgh2>UVXW?%$pPf>cCSG~L*Ouu)DZ;|r<<P_1$2+$x7eH_A~Kq5_3%mStmVDONRFI`IMssthN2;%l{=qjqx5;v@Ohd^}#v)8f~BXp*h9)N)s9sfMhg`FI=~ADRar8V=@IRn3WiJXSBR-MP1|vxjJ0W=5LE0kX-Bw;I-nw>$R`>KYxh_3gejFhoCNf#s&|zOxg(Imi5-&F`&_+rPuAceJ%@-q@l0x7oSfhi-0+3$%B)+it&`b9NDx>9g`gIPz_%5|One38D~^%#;Dy&3bOB1uZNs8WI)@hvw$7EaikMKo9D}f!Rofk_RG5`e!EVJpi!L$Qod0>N7dH*{J24l#eo%UQ@BDUYeK;<f+{-a5M&dl3}e@&4x1)K1Ql}nkMAv0!LK?Cn;z!Gfk6%Qmf(6wUp}2XciV@ET(BW_Th_*lox7Y6b3`(qoYPEC0%$5PvTgrQczT0mM%z3Q=`_(=0$M9=kPR5BFu7;NF=0Y`AjrQ3JJj#67o2!lfxOk2q2&o&|9k|LW9FXmZZQ&ORdp`YS1jB0nuS0EM#Qy!Vxm>6a`);FbWuOc@Pc_D2X7H<%9$hg#t-QXGHp3fJ{gzwJ?YhuVeW@<--~nN(%dpK*5;6z!4BnMK8)nXPT5Ucx)bQTGxXN_NG*jRHnit!Lx$qhRkRf!tP9_Xa|ANLmlc}U*&&ITnnd~&Da`iPB1sSX4CAn=Ia6axa<sl<34XsZt~{Uwhx`v%;eVYWMnu~;6&o<c0&Vbn%tBu$|*g(k-xJUGrhBlDU(`!wz2|u=|I2u%Z@1;yG{eQY$D%IN4a@xrayRWZ#K=%Xuvp%MCw|xd2^zfC-%<nxXn(d6;nF&LoPqsM9i!0m^;p)R>zGgn)*Y-W2e&r^|YG#i@zBe84no`h^k9*q0qbhAN+)zqbpkcHf?B-JRZ-42ji2-4ti1B_Sxy#G843@nAlM<K>@))!8hYVAy+|r)FK@^N?a&#KVau#VgjRp0gr_R#YD$qLZahQU@_65NT7fc7z++WxLE9jgrj<>e6)P%q2j^V-6)2L&k9KuoeT!^3P_lsvZoLVZG`YCSo|awK8%btvAE)O9v%!_WISM`k|@wY5dm7@Pr;K+K%=)z5@<+h`8);|jrCeSq6s5Ezo|1f*K44Iae?lbt<llFHcTouDtmWp{0$wRjA2IWsg?0~>{4T%&9PMrN2?*hT2T!i3binp42?38cvZ{QBN-ABm3bmgquxeZSkYj*vaq6(!U{=dgdq47GLM5qdL%0%Cj25vk0Un#L`EV7vfdN<n0!_))CevFB^YbOgrhlmPb7&(Di#U~ODPB-C?;C~Q_)y%8n6ZzieYFLBohfGOVBWnwZc3+0Bk5wKzJZL3q#?7SQrllgiD5Dcrcig6NznT2y{3od0`kMBkPS|tjB<o0b%aQ*y|nRXTO@vuwhtxmb$tn%Urz5c4<21T;9TXgZlr2gXD?%@atvSIiNa;N<`<Ty2FTy!;9j@S!+bC#c81N9tI*sK5w0{59#CNjo!ydDa6gfx{yvzPBe;>(MSvwQVkktXsiqtvUK4|0zf`gg@6+^frQ>Dr261_kU)@-kUSHT5VrEN)@Z?f;*_K)sh2h5plCf)Wvk%^y?iZO)3i~FQbUOWp9sgsvz(@Ba<+KtmSN!7Se-J<z?oP`2!D_%kcUP=8Yn0LfkZAfYI%-&8Lj1EAx+2v<io?{eJ}<_D!UOFh{A{{j9x}UE+ZiY4`P$$Tg&6QcqFGq0t-knz=4*Q)gpm~v3OjBG$Y7{*+W5OWE;iE_~{bN=qsfQe=T&LCm9V#mobP`Cc?@n@G|MeL)mU5%!4H1<M1ZLhik2nGP!U7m86VdRxVv@ImJsd5hDKvJOt}yHI6#Y<N#$Fj`GYi`FO2tBbU<8Jcf4cF=V92-sqXKbfJ!Iic=V#T9aB5`Boa5b9U4Gu+#N)EmfD@zRO2ZC@KybPU;3_)!Ue$ER&_O0e)mYSjc-TAsic`1nMFAqonI)rOTR1UP;NP2=kSs7>qzz8YHacVD$kl4FAQcEH|00T<GF!SL*(SC}C38mkQtL=^SF0+?==TCNDFtw#1hFzH(6;YB%iEWn_NVD;qmibn8vo(;@ph_TB77f6VP{_}QNQ={8xtu{LGb$nIQY_q^Gx_}IPJzILTDKdaOBx!lcn8>Xv&>wa=G_IvC0@3J}6&u)j?d>wJUsdFx8(^vQU-!^%((N*1Q+gg9Kwo|v*v>SgHACsBmvg>u<e}~_w=+-gkzoPfP?mF$=<#%sysjj@bzVCY1-xt%hp*uRajpMvGn<MICCVO4h&*a9A%v(42U)1f#cWl>E8yo&2ru)Qhyj;^Wu^1B>S@5D0LT>81{B0esFMp#iFS^Fd>DU=v)9Lbmy7O(@>8`c6f7@M7M{n+s`@OeY>vzod>^4&qopa8mzjF<f-MZs9bl4he%gn~|Q}I7hU7|a-emS}~b-eqZkNb#3Em9Ht$HP6gi>9d}kC2C&G2#N5o1OQ&SF!uuvud(0=iL3Zd3D*fn^}32lN)neW9PcP`o5~Wx!TIS?d*@;&|g=bem<@?=Em#n-F};6rZO@*(I+wA!z1#`8N$$aB+Ba6g{GRaD_1vk=}6KL8}3dn-Ta%ol(zk^s_x%?8zZ~-q$0j-Sx!A$R<=gr^76utSzFnQtz|ox4EM9O^mT{Z?ys%&yH{q}EhBX7g3+qbU@kHNm-(o)73;K&2mk^=0yA<LAR3TIBr=IK&7wGLek8+6Qi)E(qX;P!6$46$V=#k^0tgTo0U8)h7!UyI8CYx8)&1#gRKQFdxWMGDtoC)5(O&L)@iS3>rnzhRLK44v@;d;nMGT;(A`DxV#pk?<6@I$>4me%ja(Ng|ASGz@Yv=+o^Adr%G35U)1C`U;^i3d_s9&oGQ_mbk2={XPNVLh7`7l`mZmNcJl=!w;^2xq!AOJye^BL6v4VZHc^lH=yg-RNMXLd8mFR?zf4s~k-PCI6f2j7@aP6IzAjFWQD89sex_`~?Epg97wAi(qr5+JAoOwh~i5VI!)nuf~&{-dc8M>!<IYbmqH2)@0`B%=s{5O1w|GXxOx;9}$j&SvFD3h2h9@MA0^W=KY5jV6v)_f<35)W%_1b}qK8hoM@U|9!k?vz>e{StBcAxT)inr~oRfr_cykB~PbWG?!sHI8DR=j=Hzm5&+Pw-B+A-w&Z@U6Q>4E|E;ez!c(acIDn}C$G9cRY@Ur5tV70v2dJx`ECQ5^x(J{=ed*pnVOvfS8oUXz_1<*FAFneo)Q}=a7RAf|reGIB<~WHcj3HM88vpOzZt4u*TL|osSXW+@8PqsH?Qe%&{R0k<B~^7~)bWW{YP_0P|MW6Y6vgF<R2lp@^&jT^LFk94{U0q$tHgQInGZdgh)80KgXYb2B?I0ww^7R(VK0}mGKrz}G>R(yFGwqYbp%4+w664*bN#AY()`PII(RUhXIY{Ag#H9`H7)vzMlagV%3OD$beapRn5y`gr47=wK@;uuNC!TiQORw?TM;k!Dk>=1rrq7cyZ4yp!@WL%Gnn9j6^nsZ)FrjTOOmb4+QekzO~{u?LbHijH1F%vK)TVm_9%|hNwkT4(Py%6odnrW(b2|iF7~Kbn__Ll;W21>S_v~k@aW^qWA#osTd5Ji5{VGAU=;;`hIJijIDu(UZyAxMabu);FgPJBmmJwnvM3_qABQxoHqoL4YaLcEE66}jXjlp>3|1Klpy*`+9ZY{R#lbp2sLiB=n{q`S!6#xv{H3P9>kHsNL?XTip(12HfgWTUWPm7uxma?Y!OAXG;Xf>qd6_Q+P%vj7E3+?@HRwW&??YMk!mru^K<KnjhdVtSF7SrCGBpk(qOFPhl&#SbIpwpEMsJO~wMg3*%N@KlR$~3cFQ%U*dC!4!a1`|QTPNMYK}E<QjjaRLkYqAWD-8=X(P5zTa%bgXWO}@=lzjD@!l2??!}qlGl89JWCqfw*9{5^w7uXt&p{GGC)mzr+29L*rBK>ThzJ51iM=r6Vopl%_R;C@M57^N<RMitYl94@0^3p$S==};1Z(}>!|L2zCt6K(k!SIkG_jL!B1Evg8O19Y5v53mam=Bl)ApP+Il<d91{_k15@j)y9K9;34Dd8VX+)2ZFQb^>H__>!!Fryp`kC+6%UurMaOi$k`7*`3gs%ZA#>I&lS>x)&R&Mf%i@cKEwhrR0G+r?a>;xf=^REz65x`^<J3$GRj-}Zh8q``bj?xm<dOfXqJzS!(>6a>EhK;{8v`0d!JXHQJ<n9DJlo+75A6v21&*ymDqh!35WFI9235M;jw#1C)v-*K-dJhxdC1&X-DGV>@-_*ZU`by&TEdk?cwqT@wWOR3X247Kpea0QB1r=c7o=OmtC8@k?)>Y_2m0R6|@^*08rv{Dp9ODijDvgf+NUCAxE2)5{d{xd(tw})ITMVjRBK4S{JlQy$;A7zJo$YJf>nXq;cHDIhel^WJyX*s3D4;Ccy0;wRAX<T*^<klwe?{~@kzLOhu!}7)=X@HI0nih!wI)d=8f-ems1uqanOfmR<9FESWF>R@KVc}5V$N@Yiy(6LIc6X<YB9_q$x&CC-K^f-{DCR5NMbBGC$)AaPz5I_u`;QrC5YW%*9WcUR?)NV=ipd=MSZ1h(^I6sN=9vk`I`X|N5YslCz(gSEn#!|IWR)Z{&=E6}!VPmT|ExUlR;eqhPa$!TxIL}m=ZOA<1g+{&^aELP<B80=ilh{@eQwe9K)|Ql1||f(QiZZZpFRA|DE6chf9zv*C>lKz(w$DG)qpv}{IdS8&t;iqd<paA--n>kqJ5n&{+kq1UK!T2ISKTi_gqQzwTL1<+%CHbb#jJL5k%OaDhsSB*o!{T(i%-`&NAYR(n}VpR_oz*YoI3LQPIp;lPg@wxHM3Tr9gsr_9@F__H0B>8$Q9JyPvVB=A810o7VN3E{bD9i2R*;0%ik~o%BdZlcKWfy)n_DeIhKHR%C1-spqlL!EtfNpBoaDldhU!=WS3^KTe2X4^u#%4G48X7R##o0={anV-C+a{pP?JHM}&E&>G|v=u`yp%8OW2oC^~woeJxRr6^;`poWPBUnF1DFLP(?!Ul(9Q(1+FgcmEkY<|Fv{LH+8?Lgjgd){ZuHpm!tE4HZZynEhm10c5J4{=k8c74r{1?wr>I0-Kt^h9}Z!4|u$bti|o4r2BvB*w`vb*Wmz3=28L5~{{u#qd$ui3@@^)vt?SY8jzm<l#>}o(&WN*JN|oL+w|Ow@EP#L^=E6Rd+km0Qqj}*~v!HHc-u^i+)avI-HuVp)f|IH&2OiQ6+pt87VC1rh;z(?}bLni3^Ih%t&*I+oXXn=RtRXJyJ^trgP}OB7(pMm|>tB;C3Ss#-ugZjL8&%;pE)lmGROgo#8_Ak{Z7zgg?2x1=q=0hxVuVA^Lo6k$hkBdhw-=4hzq%&KEOe3rFr}NofnBi~BO0C8+<wMFkB=^E=_<j><LYwy~`M6dr`Y&w88vAb9Ybz&;<XBG*PimGfjQ6U#yzQ*D`oGtoCa^q{ONy)7_8yxZ9WY3`N%O49=L+=;4hd!~@Phd;^mJy9!zJ%$)Qh1Zx@p$?aXlD|29_aRzpRRcbFvB2=t9WDxNG2ywxi9*W~l(Ic^-B1<y6=1yZi<ugnFwUni<{$)to1iZkbYc>?uowsA3Eb``X1o1neiO#1*|sVZ^NGWLsRjRe2m}h~6qWHmKn?<N0QZb#brj9zX5W(<2m2)nnM$)sYJgE~SDKC9pgUHj*>+-Ln}`P%QX7mEhtGD1vsu{uwYN7x!7<9W)wc|!<ARF~)Y?^`3I14DsR*7DiSaq6X45veIhSTlsz+<)1E;pz?r36~C$G$mP-gIVA1HwXxv>e#EU~*0MVo$3bQujxf^Gg$vPvSDS~c2?1XZD>2|~bpZ^MY0m%-)bYMuvuHq}Ghv}VF7WQ8tTUz)+7e|}5Ml%hc#ywtm}Hu!re>EW_KpQY3oa}F-$p*EN1%ay|)=%9o_M=THlsN;n^ma28YYWefcTe5j8AYFjaWP3=&&iNH*?%kY}1FZyQJ1~|g$nG_r4j~yg5V$I=);!{Y65Wt_ozRiP$<W+WN@u5dW`t7rI9+t}5y76oCyWJ^wef*h(})5@RrnPGRq0wN9Et*g^)5#<I_Vc1@m$At(kcIJcaWMQ5V{OPNQFh<NXl^ZPjgZ+Oxef7xy4{X8I!O(DDc@Dr&k@dLyojDIhV2M8YD5lkC@09vv3<)ePl=ze)P$N&}|x-CvjXm&888Hw6w7rPP?X|&cB8%{@y?s-*893Nyt<SSiV44NL*(u(Dc$^jue|?EOadPQY=3OBKP;RMJF5*R`Cn<$;`N|QC|pF(Gv!A^+04KGUVF<L^EUq?cg{FEjdqyVv7p6Gx1ieJ+S-{urC=*UFy&nt@DQf=15oCOC`FQQP0rOPljEcQe|F4jo|_|G=j0-8#z{i98%cYXp8$!SB1b)s=U_mriN|Y^g|=<haRGxzuWdeC``SvehB+CHnQ^cJW0)!s!S984JKf!woxhO6+UlLA+iTHmcS@i3GBvFV}e;3BcAAPh}13(6!DMW!*$mTFEf|Y&J6LmBBVPE;O-T8lZh8u{J*G)S6+Y_I6Jna6_zIV?RBBL;49<9>KH0^oac>EFDJHQ1U@^bQ;B27b!g@dO->|tnNcNy^MWB~*7i!`;#F@vCJ*wYUS0*kY=*A`58OfahXejO(uJv@{=HJ!j1+F1vt#<Ynk0%zYzt@84VO_xcI_v(ge-G*gO<xc%ci04S%#KZBcchw;=U;X70=jXbKjC8zX{q-7|??E%LBAfZWdPg5Dggqo(&Y@WRx*J-2w{89Nw_9;hD=pup!E99I{*p!rMejE?ws1jODx)=pz!9?oJ`prOw=UsT+W3@Ji7G*lCp*!bNBLICWB(tsCwL6hH%19HQpcekZ2x*zU5uWvDP{sw8!bbG=J>FV)4F@ARKlziwuFR9Bn4eH<8*Con43J^I9h?HP`Nu(sQw!Zq}Yjn6*AHQO=3pmy9DA`+kviM!b6xS4q(AF1?87?li!&!A#DLSAs$oh|25t3pZZ(9dW^N%t*k$(=DMmBoxh_R$7)HZ*LX(gdL9hM2q}KP%;5O<HN1BQ7$~s~<36U;4^}_NanM8r4o~um*`t#T%5agIAY^LLg5IbvfWi8C!|AP%mUjbD9$f($Lm3$X|IZmtCh9RjF97^l|}6ItAO9r`BN-J1m`do*|<JYuwVC9}gI0%s_{h20JJQ2Owf~g6;TsC{7}q>(b^lq!vUL2x-jtSWQ1%c~V{6zx^0m=!y|)UWy1mpO|LxPfnL@cv^>ZFHQc{Q0c9`2U4tg%?Lw&4w=c+d~Yk(C7A;?kF|g1ouTMS9+(crN5IMxoQ}3kgD3hY#<+G!uPKOT_zU+<f{6jVl6dEC(ISg9>tWIW^s|eC?37VW(oCWvaMN!swiY>@mXAootDA<HM|-G~anpLOlf<Pf$*}}>(k&z&eOLy{K!Sm5#I7*TZVzD=hlCQ@y>}WcDabP5=zbH9`TG{@9weE6(((XV`RZ);3_)4>oTTDHs%{BIVYYDMW(w`V5@>WbSripqQA+Qth<N^fM88!N2|5Cg?uQEJa#Sp$BE=I)0E<<c%3q)Kx(z*6xe|u4AWnh-tr#cIMwzGG4TxvSB9{Y5fx8E<wO$sbZnnkw>Uqyj%Br@zd%WU+tIk+f{!Hd{%2tal_H;6=48PP|UYg=P$bcLuW&Flm<2$S9KnxZKmG|eARUysFbZUc<s7hg5*X69Mz<|%Pgd(&J=q-~-LNp!lI-kw%c^@+C;+XZ%%SOxC(u;OXR1_7FhOm(c1(6(PJt#${atkh*E+#}eD1lULgWbzbprWN+_+_9LS!k7R^W<-VVMNhJVS>ERh#-Q@_5KIKWQoA!{Ehun1m=yi`gZt51Dv@I6_h6<_@U#KbGs%i%!cI5a0Wg1BwlzjUI)0zp7V)oO0~GbvuQ1!R#Bwn%t{r|U!RfX=FHN7qtJgL5|q#(t+XW$zbT|kQ0!)h0QBcIidi*<0BgnSog9|`g>6~99ZeZHawr#WiHd-cJO8RjF+mwC)5a@ZH=JFM*bavbNU*bAGpluR2Q+SPOgIyn@QedY#kez*0mNuSW?h8oVJ0xm*Zto(Sn5oUJ1d&KxvVJX%Nklm=;DAkAY?}k>;$w%gN4Wq4oc$qw1W29Ok$<c*LUvRkK2ds*drInmHt7-XS_hXD;O0%;|^N|B08K9dFCibNbyMup>jIjtAx<x#0CUJ^GRVn@)PDuneYvbPlTR9BtEPhOLy{6hkA+$13}>a8>EoZja8Lv0Tp~!%V?i!oKlEEOi^!rwo{4^Eim&cnDm}XK$&!xn{Ytr3#%;*P+Wh%exiu0Q-Dnaze2b=U>9=EhszYsBAzEX6k>j0!>$B~3!?;c$CO!A!JuM=Zhbt-rrx7x_A|VExP<4a%h<sMMR1*?L#C<`)jtsEF@l_QJ*3I${ot0ijb7X;cL$pkR~b#*X#J5V`|(7qIaWsrbHW&<GYyOPW(D6m^CnyAGgg+RxOh^W$BubZDjs`FR-{3#M~=-A<gBPPm}<M^uux2zlr~P8d{&{%O7PrD3u3gQ<vL*|Vd@+AjjS8P2fGLah>*hSfUh+N3|RLWu~{DJB~+s@4pM<24HrHpsdy<2CC+uU>y+ScBGKHCxGuSj-jb+Wh4wr`Yl4SF(D?0Q2pJP#`%ON;Q<dbGI3^<~d$lYzTW<L#R({ZnGz_(>mv7$;UNnj&6NH~rNLM?3BJS1{`&K#SmAYmZr9-xz!Kl1Y9VTaq(kpjO?l->T&ei*<K=7wF+Kt;7E(D|}hj{43yul}|4d7I);7|-?g`^Kr9g$Uh(=ZSUTt8CeR`qB&<MwX3$lE7f1xh)8;+ck!K~g8(Y{2B-<xnivoife2O%zbeSQX|H;buIqy;P}h$t#pP3N~9zZv34%25GgogF1R3vP%ld^?7r6j41W+Zgdo~*7nR#Rj|v%Xrfuc!B9KR@Eq__E%U{biyzo4?dcT9L#^G<@sOc5Luo{g$b|ruoc*U>0Z&oz8-KCUbSbW7-|Sk~&t?sM55@rF;enR>+e0BW-8qi`1PV&+RLlkv5EZ>X>ug$V9_@{9TA-T~aCF!(C1R0yk|=RhSbPbEHg01JFmS$OKniq)ezvgodRL!UN$VR%_gDEdsFoIGo7Ji?zcEab(Nxf(r=GZ6@m_+=sK`iT@25nn6z{-dc>gFtCAcC90pbxrtRS1fb-e^%kvfz8!(_u+q4PmGYBsKgUA|O=5FQqN+8r?^j5)N1DKp3x(!vruvon-E_(7S}&H;Kj$)K9fE(_)+u_S79%R9i?u>66?xFv{&DuIR&lK(o%Z)s(ek)3$r|8u&>x#e*ACd{B`WxTi>zcxG@djB(~8|Yro0lAXaP+U=GKWkuNctR#B#F>sQB?k7E0__dR^SoYS$YroCj{35kc;5h)bU}nD@ex_Uero&?n_AqoJSkX%AhXR3)CUy*9bh5)Ar%s0v02See3iduNv|32h-~%&>qTgWQtOXDg)030l6s(qkPEpw0f<m67(T+}_Z-mnjt>Prhqmt_<1$e;e+EMrW9JA+Q@M~1y0=P0D+TPv-f0jx4?mZ$3ooFd!5pE9jxJgp8jw**7OOr3jy)+pB(yjcR@U4M9B->1T-JqOGjNx#$sv>d4?s<nkP_xzAXu(LZ8eDW)5X<%PFJnttj>tB0REL~W1kYzX^N6e8+cOg#??ZX(9{d=V^S#Ly!#3;%5k@GwiQzq!C!hK?%NnKN(|dA?Zq0pJP|p`G?A5wE_*TC+qk6wY;@rg2M2WWF=iSLip>H0ITs{wbPvq4rW|l+oO$RMeR&dp?ZQq^df8C;$&2*x|E==jC^?SS%T#sjIGEKYRX%4LH**z#QVN`oNeUouuq9R&6ywox3k-@eDMW52YXi3^*?P{)=M0GYWSK{q;^&_xiQ}0sn?JcMnA3^ta2m%<4G<XjUh%LA`3bdnO>;n3pP13gK9Z$6v4$pjdn~cZ%}IV;5#=O4nrlvul5z>2qH}W)k6Bh~5AKnW?Nt`yd~S6qmZG})SC~K=7!FSXd&RVG4Yu;OUpz<Pd}GrA9lAqC7L(RgQqr#1kR9LQU_07uO_uY_a5tey2x@lWev*k^`y*Z5T^tdWxiY;Q&V6X>`DNiP7J>i$Qm$;JhM;5Y;=ECHO!a|%l-{A#E+}Q~Nw_)D08V5snS3M5n%?-9*Tb|#x!K8tec=r^<0Wz%N{vr4s}%0m^093eOfL&46Hr_OtbKd~p_!^7Vph;I2YDPmiOo*u0p~OwD!*&h`j-5L*z8?)U#4<Ibdr;k8V>oxu#?neHRxHwP=*HeSY<G9i4&B=gJuLG3<9!&=b-(eSQ2%>kLltd>~!Q0mawG>5zXb0BHBb0b+<|{Zs{b2u4o#0=H497E_WcJh{N;*_rwM!S^)Q=hyQsZ(=bW#LSNEH%KVw`urJp1W(*(SGNr~wd*{0$HINq(2q=WPx&>^j?Zu`jwnU)g*xg=L?uk$cr|kcWkJF6L4+4`5egNU_pA{VA^pLGutq#EsfOUHDUt1#0p%pLcTKHei|I#4wr}zcM>OAM?oTcR*vXq8+eK0%1xvUL~_-g#$B9msmzDIuonk5^@OYFHr8M}ec+L?@F6>QMt6CZv{h{T-gl!IR%|HNdeb<gB}Zu8t*c8;6;y3VsG?)FRoi(e&)rzpY28a(P90)2cTA3Z+@PRe>`V=fQO-3<W%F1;Y<5$QZiy!w3=`d~7v5BGIGEQ$fl*GAzhY8s)0SFjM0M;-jJ3w$ux5*lDatOM%507i*TVD)>CghbH(Fyi0iKBzl%2}Sf6Mw3VfEVK<_h6V5BnF!pXj*4@S7U#EeueC&?cBi;ca%a$EGYvw(k3*2kB$!%08L^;$^h1uhIm1#c|A#|tv11~a$W3yAE9{z@pluWchDENiW(m;`6?Q){Koz}gfy*>E7Ln>Lz^%-%U3gHN(u#UGiJ^Oo<(LG;&I*lo>9ziucFuA)qi{FVGseN@FJ7>^89#Xyqz|iB=De)e2sN81JJL#b=Daii5NL?%vwujJ7YVvN{2EjOR^cc#lZ;Y7Nt6j0wHu!-UkiRKwHN=#l2j*hNq}5Ceku0}9{Rw1%VZ%*^@*gh^*!U!*atIlTyjwe^t(dtgp}jG_%gf!P$tYf3%pS>4z{Vxrr^c_^~7@Yam%D-41|)4sRqHe;HD<Xz#*I<M8nY>6y})l=*}EUgcEG)4BX(W%>nmjMp&YlMG_W4qJ&@C(7C3@ZVyC+DK!3SIuHng=9F5Tz&ayeTUyoHvU+PNC)mva9hAxD(vU)(adECvDSJ(%&Im8AL>H2LbJ7tJ<bPr3IBOAU*S-UO-F?a>n9{4?%hswlFlmVBJ!IQ*r4`D~T4+L$BrzPk8l$T@h*63BPv-{3A7WEXSw0M4GPQ1=RGtX{+X$`cwy0t}M^S#z_=osH#s^{N!foUgR}#Xs>xWmwvyPfpFXe62;eX@x&Oog^402#yWQa(Vde6%Sh=d-ySzI^wIo<r}u8^Ucc;^XR^%$v6Z+}5ySf@feW6;g5>P~1?#gyc?ZdINNU{E}TNW7XXztLX*#LQ;#V;T9-lOReH3zZq_@-_(`fO+UhQV|FU2kD7roXVKy@@f7f8-Gg-#}B<lJfjW6wn{C}LfHnSj!G0rAD6#6rQBkzl*|On_Q#1lUE@%WwpX#UDj$dqglQu<YTl}al1mcSb`b&s(9IE&7E|7lW}&}~hTLr}2V%+)S<M&2YFU~NH7@Zv@B^lI31UOy`x*=wW?}Y}0M(yRr50>C(d%4y*s$GHb^TAP`3YpFi^j6;8K_}`T5>z6EdzTD+C<?3B{N17ID{J9iFH0wuE65<UCV|@*hH!28)$AANH?*FP)WA3m&ECQCnq|B7Xr{$j8#eir`(Vsax!FUI{@zf`HesI{#F8o3E;9np(c(f+yV>)W(KH1JA8wv*;YZ{<ElB{FC0(3j@7w;aPMOi?;{N4Fl)4j8P&9k=aAm;Yl!nUqnaGxuBBxg9%8(?=8Nn3!{f(Tj+!{1X)~)5tM1Ug;<3hXgh4u19h3@Wks@%-%xdFVfu|c8ZyjvMX6y*>XNXv*JXj%Bosv+$+ewOkdfo~lsqJ-X+$$CtvQ^>m|A|Eol?}Ib12MkXI$%-3n7;I2%g2DmSJ8Y+g!B6?P%v+SFpNx-`B02aK18BIS~FU8oX@7Y4Gs68L+1pHl`2{12`uOSvvIQXlxjFs3ABZ{J5i~GEV~Td0(#MU;fLBPY^yhB8B7om;)kC<(O2((MtMJ_us6XF=h6IPdCMI6#V|A)56-d{1#<qv$0kDG{#NJ*eCdRyARy7p5@_>h7`To<{D*ZPKzFFaY2DM;D0h#ScL7p;XPwK_#92Qw-vK&pcILi5L|88Ror-A?Z390-_IJgae}sAAirkc5{<{?+25)8e9guJnmRQGI@oIN7nrdRd9P}FAiE(G2D+c&V5p&RE(@QI$X2u{PbM15V8drjb)+HFXjf=*`EPX}h67AfonQWREJ9_~tgwr~!4W+VAMkn|bZHR>x_~RJdyR=}GuX*THHH%rVRVp0q{q)i$)g=PrKSE!Pn9G1E;e$>#1A}z0oQ8~_a+NlcbF$MflcU47V}1hnxXV<|&em-7q#r=`ZU27_mZ5W+jDp&6ElNIZII>m9T$ry2HJTfRRri+#a9b>)_SiamC^^oL7<VQkr!+POV*~)X$ig1sMY9WmEM?pQX{7j^SX(#yv9$UOu&OzF??c=%l~-Y-&$mXnsx0F_%#|%Yph^-sH~6RU7=|0!vs8B{?$Lmb@9Z9hB$Owq@I(;@xR)1FMgk7M%-S_=MxDVZX}gq!a%KtUK{>GkI8bMR09{M97)dQQxpJ2?a2dmHQKZJhjy=dwY@D(4nOL7mRr#3>)5Y~LSJN$NMmFZQLgaYphzQ|BocF`XtNdZRLY*~BV~BlAVv+~W8{msd<_TA~ZNwR|;CW}K^DqWD86S>*Tx&X!B@a8hR!1GA#{S`M!UFenyeS@uinNKRE0cHvl6Q1w^^7cVsd?lzmlx^~6&%5N3Coxy-ul?m+ApBSem-P3BFw&kU};)`w@|AN^R6XyFmh~<a3Ej#p#9REbp4egiUcC#S;>j6D6l~EA~{49F6;$FFdr*+2;Ds#O*&Uhm1AKi7nK-0*L2#Y9so*@#MV>z#aI0hs=h;FXvoCk3G@n6G=kx@h#H!%QDze=_mKkC>9X&0Ol@V=3Tbop5Ye+n!|C=55@o}B<hYZR@oa;!SOS1wA*zGzj7v9Oa2^P=jdf}?dZUD7%pFw!WjU+RRTSETAKiwKf9tN7v3i+UEf|--G};3CekaK=+&xY(=B=RSGE+QL0Q(g3X*OIm{b6GEQx9$PBbr7XWjpQQhzD~t+5_Fb0cera`)h3JK#Na=O#$*4@5Lt**_&uZWjK%*6(LcMEc|qTtibpcoOPE5nt5*UjL^7jRBKef>(w0DB32D$J=;-^d^Up2S-$}#{TnJMKqA8&sI}<}?Fh3+w8|r>=M%w{aKz9w_8Io=v1{$&3RAKGLGWuPengO59q*p^E{TWVN^gKJr)xsDdGUXEsf~m!^-Bxd@Pf3YikB84&s#`2TM+XT(OcK^NDEtP=DmF4F?Xr!=K+P;fN*l9XrXkyebY~ciCZLIDP2n!CT#p^0lVg4#`h`P8uo>*>$%5}e^X4sNx-9kR|W}7?J{n>50H>?GU8X1+<BQqKfzYc3om-F;1b0PI^tjKMl-I>Qf^=$e=ur`>3!Gaxkf&gabvH4fSL+(Wp-5)R+_U!rQ^!Ft0jGI!J;pvdgo@PhRh&XF_~36vNh6|Dv*sOEXy#mc3fxrtafg-gAg1SRlP8s^m%{^{`o?t{79l0r)C1;@GezP_2mw9%|vCYQFgPcV)9Dn>^H^xf^B9#1EmTYqyL_ay`!=9R02APd=?>3pkK4t`AYU4RoB4U(kg|+qHxz>kYGuHej;1^;2_QF3Jn(ss{rc{R=vZq3`F*y==>~w!ZMD+>(?#{%459Mu{}@y3q(^I!)1Jr%08HUWmh=FT6H({F%3BY^{ktC`MC}W(qN^^B68Yy5EUAosK3Z=4<|WmF^zo6G{l83oj~EaWa3U+t5IlQE6d?j3A$KD9p$Vq83_kLyEclBEU|iZOq=1Y|9%(Y_FHyJHZY2SsZ@0(wH9OjunP)s`Mueg)en1nCm;ICpB{%n6mJ~EW2(B{FUbB_6|S{10rm)jreted_M?qLZ^X=ZkY^b1#I6$>8Cbhqj}{|6`6WdrIW%{rN~fUQb4igQwbb=-EVw5PZjR=vZ&>l`-sGDM7egRUIMk+Efxyd5^)`^+<Y(s-(4CmKy+#v9JyCajl7;2QA_k<ndaMSw7r~{Y$!n8z=&C8odu6QYs>cL^P%gzAi2qXW^_BBfG(<=<Y}$Rgtd2+o^>=hthXIK|TW_JKZrC?1Gx2^4v7ymHNMj`LV4{~EJ?>O%nJ}U^_uvE8Bc7z+2R#!yA2%h-urrOxHW7c*3_b|>#r%+nXoajsv|tRap6g<tmf}jVL;tU}wmHxa6qrC!COUL$SOM~(%_W^5+;XYSb-{19p?OKmL<I^#DY19)Iv=PagQD`>{c}^D3P^C!Me?|+a2n8oOH+v_3X-;{$XQ=2QY`|rW@@A?F>|0p)0;6d$q(z{HgMFxcdpf{Uq9afcE$iRde-UB4)q>lxWI)2S8ifj9{uzbl_a2_%UBgs4d2Sr8(U;WG&A4sM>cul6t!$%ixIprYnX#=vm?d@ik9%!JM9Euh8{MIuWgfS{@*Vq@evJ$lNM+wKQfyA21m2MGNEJbEx2y*7}_f&RGsle*lb2gSs$3!`brsL?MIk9(>U7*Q`=jL-HPL<(A5gxt#7D^iK))z-<Mo51SX{G&Yj)*5s>G66s6`7rhbXZ3mT8|_Z}I(c@O)&#Irk|wm^U%03m$y^z*CVT{WI^!h@n}M>hlNYG0o|Pf$@DRXiC<3IH+_#E!f3(us_8tY7-y&=r4p4v4bq!QqQ(T?GA;$ecv)`PPxplgK<<TA+!~1?i&$)oH|`)Qf?g`d6WmuxN^d?F<NX-#M2wWcB%J6&p0Vihab_Bo@JE4FNVY3DKnC2T{E!nakz#37oS+Z6naL_o0A<1QC2j15-($dpX8{=sUDA{M0TQwGPF-a1h>2_6<XWp<y3QL5ZQ9U0D9cNlk=dS81+PAa+fK%fHf8l(V1&6}3hsrb%e%JZ=V)tIB#c<MNHy;2|u!!=ju1?dK_ZuZj1djg2~9u~m_7$hh47WmL%Izd@lh#O03`#|rIj>;NiS$RjAKBNllI%h3gT9TUNcRq6sb)xF3ojZz*GahpC01b5AAdgUZA@x5~Ar0(q$4G&`g8(+lejPt;cF;uQD^0dJH;48PdZ5>)fW8U^$c@7irz!dQ&#l185Z}-ZD{l24U6iX~H%MeqDh=%!C9WRB9EdI*Gau#NCunZp6$S_Cw8EzPQ2vzpdx{UN!*no3w;@W{~ga;Su0g43#d%#24(m9}2e)jDeER}>xK=Te1i@%&59M3$)U84d{PisZxh=+(ofkbh!;AA_Us{ue__t8j-%P_`cOiss?iR?36gJ1aK67HAg^qRxPlDPM3Nex>jJcdu6de|;m)R3<^c4v8(Mo3`*WpZ_Riy>IeV*CLDZAgHPXrKiM;;h)tl~7o2adO227jIs>`ebtXZAg5U8=K#)=6@>ax^EfWulq&Nm2a_?geWF)jlNVvHVdN~Q!xY0{hE4*-uw9}5dV@RVM8n6I+XPXbKMC=AXn5W?FaTXDP@mXQe;p2b!DvUzyq-|3xNOmba;nMK)ya(xNnO<WKFKdSL9PQk`T%jh|k#}>C6>!;gnqN%hL|8MQsCCWQ%UYK?Tl}qaP895`|H~G%}<?zsCW6EPX%QMdi}BwEe;xHhh_F8#*hhvJUBwqqyR#+R0UmX|2w`S_mew0dTkS{*sVYWK1Ih(@DdQQMYj~SD?X@aBBaVLfeEhNjP_hx1o0uW2>S!oP#&qSqRA3q2?nTS)j%*ymMdojEIQ}v=wr5s2gCe{hWIv{8?q2O=uZXtrP^@ThlO-aVA+H6PAAXa^k+xw$r<$n+dOhzNq@!loQm~NGM!Eh&B=z_0qL$f(%PFsC-?b-&u@f(>@<+&_uk%zUGKRg>@}u2QXV($`ZFLxA*GHG^5mx_|d-mMaPvV1wlHc_`FQ2{2r1cf<ee!sA|8x>}~5fz8kDw<`zA<#x}>-q3);mk1t9=ZElr{>v@@KfTrq+nexAkSWi1;Ika+tr+Q#zGGEvuyc#;w7c0ZiT8azi-H?z*?wIUFJ>b;I$ewsc3t~|9g$N-y-A_bCZRPLl-fnbyyYMgw>zd1XYjYV!TDE>P9$Gk_YBGYjf6x*jQ_}a)NcWNnVvfO5wIroF3oV1RmN$1IPZtis5dNa$P8<@2(jI#a7HZfdP17m?mhQRBG8#X1OYgp2%1eTxPeDpoWk2fi(_?sZqKFg^+EgtT;{nt*o4{CB7lc<AA2+Mqv_s-1wZznYpQ~y=L9zZwb#n{ZWtL3rAy?4S&2m-q>DwATP;@!*Ay1zpwpL1)@s8z|Mfd(8A4Y`1yi4pp8Rlz3uxhhs#xt|Uip6rsRDAeN`LR<fJ0{e}8X~7|nJ#g1ssYf|a&8X4z-mJA&;y3n3cTHECr*SWg7mJXD;XB&!Kk~ov@<s?u?K+%o$x;H0{B!a6>4~x9^>DD)jUudL9q<V#>o+5f=op<lHd(OcK{q-YNcS1n!uhYdqLQLTE*@N;5KdMTn~0;_yPdwdsVe!7B8VD^w1%Vfl4+chbyP=b0jhyMx#F~n>IAV1qZR?*p>_R+HoPLPp-3YJg?vv|L)Hu1|_3zy#*1zN@>XGiY5H4WGrpBq{BpIwpk4EuaBk)oCx4Y@_c0fiK5~X&$%0LIVi=2R=qMG6c1$TBES3))R}Bdi|F@t-yT`7*v(t}pQeRGedl^o;i@NT_XzxFLJ1^IzkAq2y~lirKk$t7z;+X_;IPR|OnD0AP_wE~z=J2R1l+u^om#>LRC7DNJ7vnCfQ4o)ZLEYB|KZC6WH^s%i==s6q>1VZz-}J-awK)Ff+1bxTuiQPYIj-VNXZS25fQhCudeolAkI{@Hc+K{MH7Z4kdPfa_@j}o@zQ=4n@f&M*Tu<?AVG_Y!GByw6$<z(eGmN0Ok^9ZKG905mED57XvkR+Vx??2E$ETW*ElxFEAh0YK0s)tY(mA@i2z)*i$s`C5YPD;j#VyTd?`0Y_^Bdxj-M57meCw+M73|<o`r{_<y+@06v*V^Xf?EGq#J?@0pG7+4oYVnIiep8!|10j(Sml$1fMh*HO>uNmS!pb5WS}ys{3^0YbD`%V%3rEH9Vti%H?1rdvdy{CWES`usZg;qWfZUjkzI1<8q62$|eEvc_Bwm%8I|Eh_ELF2Urs0dt0&j*^x0x*ev7+^L1Zk7#XfGKF*ZTL+4Ef9k>9SHj$c%giD{r&M`-}Yc_vmkVzxT7XQgI1h8s>7o8!8?}cv4hhW^wHL**X`P{exRzry!u?Gq(Q#z*eu(gz?LP7TRc%o)}!-gd1EHfK5h+1ixmfKu2Xw7&GofIIL49o9VP}?6x54i+9fPdX3s-*)a<<~PJsuwj*>j~?URVZBEr!e#%Q14IbO|P1$_L8B*@S41KG@<qaOMB&(xuY{k9J^r?r_D<-8+%<NjV`5^?&Uv-7#7fM>G^w}-}GY;>tz}RBGS2;&3wXwE&~oZSm4(BQNdn8af`|OHxEMv*wV&Dtvu4QL7AE0T#Kdkl);l;Jmzfps%<xhSh)u)jZd8JDPwyvu)o4sw_1nI70%=AGWQP@pVo@`Yw6vP$Nn5ILxu-~zg}|F?90f+?4{$4fh^QFnL|b~c3PaNb{-`6Kj-u^%2w^tms8!U??6#Z^jxaD>9b_!K{d!d-$MQS4z>)7eWXRm&X#dh8e#C%9^0tCW)i0>ZWhR_>Z9up_<V!^KKy{=6^Nfm9liJ|>-a^CY$ak|LfMp=MI*ecWI4GvL^^VZ#Zxr>A*sDL6R<@1R!)#X5rz&Dz<hAhAXnj3X)g#-SLk3AiDl*G9(szu8k|y7XUWL7O0{kcB#Ht@^pw^_iX(^SzceuOKPuS5W<?0yz42oE#G<<h&iq~Ne^~WND2wffrb05#0SMnoZc-qy^j<xV-_Tkk=o}eY45oa<xDkg#w2`1LZK9nuu@8|*HIH#jWrngP(&@Q`p6W3T28tz;dW{4W<vnNB4jC(<x@X<p5S--W6fmhtP6madY37~<;lu!!r9z?Sd{;Shuk#E`5yjc7YaME@`$;@UQ2U%la70o3_)~zVMPR5Y!dlttOP?49g$m;V(j$xBrR|{VDix|9JJ_N$<+64}UBOepi?7?{1-}5fi1*4MBT7DI#F9S}BNo7Of0Pgyj6zxgcuED1z%ZjVm(>POcH;3gcLA-+gyPBAw~dGKuUSEnM29Ei66{U%_8aNo?0!qeFwj^?D?a=R^WzcbY%*yn$z#3+sb#c9f~)yl&t0jqPZywy>T?GyPxwEe#Nt-REhRZMY~17NK~W}Npdo}av#BvSrg|5OK)h>3<ZUr^pbxx;PM)p43`nSlA>^8#Y}C)=f!LFJZU*$4y-|HMG@C9nnoFTFUEAFQ1?!<^s2h!@V8PCfg)TM3n>eJmSZ)AoLOJeJQ#pHl((a`+rE8DNNFv1wZF2nb*Ec|AQ@k4eJ2#?}678Ia1#_I~joO@-!Oa$rwMZSj>6j41S~dJj)tk1eJrSghkt(~!s9%HVRo8>+Xx6y|mQpkc)y{HJ<?L=>nAuk~A`;<&BxQYjLT!TL^t*FKl$UDm)1NH%MI`|3;f#ffnV$`il2YAXV_F>Ms;qZc;z&YOLa7kNN3>5RhMbeFaTp~>B2AszMI1s3ZKH!^r-ZGEd9xcv`dJUmIJA73rK2S}ReJz;)H@gQz8J6z7ti2ZOv^5v;c@{p>2W5^qv}n@2QIoNs`t<)fcJ6x$kF^1v)E+QgNeGtp_OFGFHCT`ed_Gy2(1&B3LAinmnrB3q7=&EJn;vB3@>cRX&hG)6c?Q37r;D<M9g25BZ)UYWRcYjZGH~`l8X+!Fh+cgU8-ZpW<p0m;1r?b+#E|z6_G3ySxSFHBD`SRyaTF(EBm?1H<3x*eBGP+d%P49`s#gt{P9$tVa&}dZ)jWv-@<kPg7Ju!1b>|w0;&<7q53L`d1?1}pxs~!y+}}^HSVTP<4k?w`0&`}PiL3W@;M6~XISHDKT=sw3OSGBAp4t~>dBAe-##-Y{4_7HZJKyib^Um{K;r6xaIj<KfpV$d8r=b(A+NhWQvUdSum@a=Hkp9m1|0MX9^x&s2JaMM#Pv$EqYkvYwl*u4Vh6M)8DCI_!!@8TpnIMpc$jH31ZYL(C1q*0Miu|F#uWF<s|v&p@5b+-zP&Oge61Q_viyET#B9HTtQs&_68wRxEM(=vKVy}N(zQU>xMV<tp}+j#(q9l0)4{uVCU%Hj<d8q9IRdoq?MkI`Pl|okc2nClNJdX;oDm{!({{o64ttI(Y&16v5X^I>vWMU)X2eCcK4Y(pCp`X{U;!$^oRonUK^;nr1^3hzM=c4R1U?{)FCND~xfeO=OYy*#iXYdVyZ-f$8&vUEb3UA*W6O|qM{8VzyCqV~UypQcxRYu@;qLCgsWDzNs=Nq5yi#_N0Vs~jmb2AKSyhQ}TX~pTnG($KP1s1Q7biOZKG;x{I0U|cy@;bru{8iSwvN(#&q*Dis|C&I+BAk0mv<+S5il=jh~e>-mV}!H$cRL0emMi*@EKRq6jV#~OEj#4QmeO=&|@mI6puX$ysp^<%-xXnVs9e?^r|$0`rfP}Ac+e2YqIcY#7=mOw;)aaO|a1Ih0x_NNPFzXVnjc{BSZ&nTvD9Q(&*;7(T@qUm@!%LCu7%@A`7TGIkOcWjMLvLPhC%dMP(N8R82{wf2=Kz_5cT0@(-Uy(kkF&7_K5%)DfU(O&_2h@(x&X2mVHhTs&~`#I`<66>jFoIl@C*4Pn<mt!`lw9))YA4NAJL^`Q6&vj)6>EOze=<qnCs|DP0s#?>km$Q)Ln`u}9RZzEgJjl01zWb29wZY}L9C|#@wccdumkK%5=X(>O#uC>!&g3Q=Xi&f;OfA7pLv5sA37R>?n?*>qz$E?S#loRM7(c4fgD*A<G+`sD%8`#2WX70C=2ws4N_RyG;=c5i03jz%w-%;0XX@Wt79O1Apz;IpMTug%s*24<{#>*h$qHUi%BHFj1oj8oYGnpQA0R+{u8IDS(IZoQyXoXZTsZQ4Ob-W#XBDT8;iu%}Jo0`R{)gGYlR5QW%512+5eZ_`QSCjEFRYN+012|ooGg4Tk3#L%Gp0#Imq`P;gfJUb-nacO6z?X1Oz$$-4iR#QI1;6)Pqv<8h?YarIr<Fm<Lma{w?Po-fj{Dv9%iQ$tBmDUuDyJSG&V&1p+7p|Omw+56h!m{ph+Y`<MTOpInH~<D4HPDcC6ZkU*?6_lD>u*?ei(&Ftpdsc2Q-#Hf*5$cHG?3y5GhqTJ<Zo@75eBC>mnSK4s_7!epZi{C0-g}(mFj#lzDe^-18`DNw(^0Kk8P65^SA!%ETeGNojTB5<8Qtjv*7k#;2!)8ds_ozzwc6(Hc3rc-T<Bp`=QnpIsYpMTF+?y}_JK`LK<#?dctWJ`*Ll;QUx`5QpWfq>FX8Z>`tM?iNtSxs(8YPAO2C#YxvbfPKJ<?G<~Gs2}iV9EcIfbzcxui(qda^5)q|`xmU|M2`6y9?+V2X<Pe|NKT6$tD8;H_s88cg#miuMH)%fZ!T(vinPAU2^?c?i`r#6Wu#MyX%n!~!^}t+Yv#5UJ~-G(B_TDG$1axdS?47Ftgez3K+WyQ%%dsi402bgViL?ZFC>#ajt5=>ddJFTd7je%JHw_>_G!qqU1b`$7oi}CEE}J=1|d!(gZffcL?APt3KGX}V@LEUF#i1{U`nnfouAI3S3$=V<U!>2M>GRmue`-2ko=V-@p#Qv5XSdDf+Rp&S-)?uVdecU;khm~p~sJ1xNV`}yUqgb&EJ2P2(5TCADrZABP3Cl+?nRd4(Vv#ngA!}0_y$lwquSSS8+vKbu5dE7;Z{^XNO@Z7~$71n3quP69S>|a3bx^+mfJ{e7hJtPL7$bOiZtdta4>AI~3|XsU(P_)Q^$TzY<#6n7%`-e?(O;I^wD`Ob@@NX(!99p*J0Rj&*l=9Hr(-7JOO&p?b<?3y%72_7z1Ir|kE9`{|4DL@lRM{R@&v1cwt6JMD^X{QTqgH=^FOQo$=9CI7a|W!U%~${2)t=T26bdeZ-cfO7&^&Vu8O_n?_r1ye0ZB(Q5|{*P<wRn((;MTH;b_Y7~^<At8;sVQz<t1QV=M-&dOSlQnTkzv1lrPlh_YS|*;I65*P7*W|&s;F!fy>lW%*~NklTtJ-}$dXbG3ag<i@zT|Nf-ze0?QDc&^#3c;q3qc-ErugZ6ahK}4Idp4U6>A0YdJ!Xvx>)tGv-MtQ<5o_whFcZ03ZNx)d9!>$pNg)In$0S?#xPri|JYo23y1LC!Zo8*6OQ`x^fg#(@;r1hv_J~M*WYCsa2<u9iy;_d~SzmixZ9}(UICFqTHY11=pphL`T1nxf1Wgi6XyEGM4Gwy;`$6)f$`%M=C=U-1$H?5h>r#(IdoJkuDW#Euy^g7S3fHjqxlhpK`_y>1JF?<w7U7YYlOTdr1BCAWM@2dKsm!a@i|X5pk795|emiJ!?WJiq1|-x=IX>Q>KtkL^wn7epQOE*3}hS?2km>{NYPKdxU(_3Q@@NG?wubRjSQP<8ey<7$Ol8msRvj_rk7B$eK@!Wj|<oG>48yHl(OgB=#V(DCuQ4dy*j>4xPHuqgJucp`3HJcN)5iIAcq7QxdIgg31FJRPfa{m`N})LV|?Qan$fkA=K})_px)MtK{OcJ@Rp3SjoS_9$vVSG3!+HF_B3b-GN~$Qc;Z`85x>$A+Hk^E#xAMD&KRmXMe}hhd*dBa+ru(JvxV<Vp*t`o2&aJs|f4kOLmY?Yt8ydJg_v~ET;ST(J>rCl+T!m!<q9{CP{d5AQ4W8$Shn{dO?T(Yf$wQ+>k_0B{ObJP3Wo6tfdrFvOeYF=V8zvB*HSYltTobNyoE!xKcu6+N1|{A9mi0^Eg<REh0KIW4uzt|1nV|BOKB_rrxV&E9~HL9jcVfG2eX8bguBUkQ7TJ|Iuz}`H(0~Lei?3bs-WX@>Eb24L6d^L(-;fvojSFHO|F7Z5%}m$EzW>6+!9gCC-E%IjeDL+za2eo#o8>Q%vlY45w!~CakJw32D$v>shn1&e7zuQDe?S_8_X;8Ob-Buv9#o8Ht<n@knK-ka`s*t<8wTDODfyZd|GeJB>+rK4&hq5Xs!NizQQfjP=QiDvl*)nJH~G4pgU>Z)t6&RPWbchU1FRDe9}|WSKd0q8a%s<i^ZMa5TG1ZI;YjENoB7sm-U@?=oas(sh63)mvEPWS)|lnu@r%k+~L|Mj2NLT}2;8(L<v|Y>Gl7La}%!oJ~t!A?1+NO(8D+E6UVpN+cDbs)uIvx&s|Xr|}^UB!`)_6ScA8!qfGrwU3mfWTfZpuoprlvZbhqVk}?LFB2t6#muWz$?>$)t+VL4!%-xs9Elzwb14c|W+kqTb)Qkg^)e%Ki!J4oF{>pk-mduLipW%UqBj%P5j37Bl@=*;2$HFN81;s@)_FBr=b;7kT1$7`#yw#Xjz=1tuR>Hm_)sNgNjl>4NR3K0YGKs49nmYC8jFxNRjE#y4>w7Li2jR(dQL`L!;iCSgf>-Bg~g)(B&;~*QRZA?{qo697&@hf#8l^*x+|f}X@AI+b!?~6gQYCdB|M>-Stj1Z=@Oy6wthRkNKTFZ=Uk$jBq9eIt~|nXGNj1E6ic?xA5}yplG9ISHu2ztSWi(|LnI<fNr_FFqp;kHM{!_7NP@$Ur$2f{Yg0|o%Bh&~qbD)tD%OIlihGZ@Y1GUZWjzy|=*>}iGI@s})tA_$HN!G{S?Mr(o$9_cir@1s!pJPtnWkfxa;gS;Tv$<mOGau~WX*~jYg4nB^zOQ%DvX{d8ku^n<Bw=FiAO)(NVF}!dXJV_VuV~Ns*;eQn8rwF)jh1NCPrl1;_Lk1i`0lFqDU6f)rrQ8#~{A`62F3PJqwp&^Aby9(?v+qb}**I@oD_hbqr&~bXlHgoc!evgKDoRD0h%hrKZ)#YcZcn$bFYcs+?-|TUA11A#b#hhW5!9d0MAVD=j*a|7-Na(1&BQubzzg3|sAxh&@Dp5XsB-%C#iQjV2ADzs9}lqUvxM4wMiM4wc~nfo{<7s;0pi2&e32nimCx4=Q4=#ZC0^{|Fb=pASGFiirqfw2XZKf;-`8oS|?ZC}2Sa4k`d(g98f~0N_v$O`rhkAb|q@ume0Opalc~h=GLwIPk!L0T8%h2oylUg9!+zAiyjD0S!20U_%Ng(A+LaU*HI9AOi{lc+q%BtB8pqz(52cJU~GMAxw|~Iaor3(7*&4*gyh_K+_Rc$_Nf45SPLP7+^3|hn0q4L|~~2D<OmhT1Y_y1txGHga#Hs0Rj{p#GwRKPzPQ>2LTFLVFdze!V4YPP>yQI!{4<q*if9gNPaff%MBuS+{P;Rrk&5*IC(s`6kTS@5hkLlUMf379%yrVHD;6g(yEY&L!xP0LsD+>Z~2Xe_iH*b^;DQq2Ds+()Ca>*$v!j^WuYRC`yiZD36bZg$Q++d+N}bEOpN2i5M635ACch}RdQ2s{7%(V9<nN%-$9v!XBLx+(iK}9S4{s;@-;k$5QZWmw#*pE8iy(VKFQR`pO$J>XT6ar!WD8wy-xRqG-kr2slG^5C@u^gl7;15R(!}SG`BBxuH@7>(WS&%V-kv@)=hY!o5So%OT;pn8zJ=BMN+jH3cFW{q+^Duq^RL3?H1ycry~l=re6h1(uQZ1!{DiyxTBfq!b3r$D%Y`!J&Q@AUd)L$F(zFd*%+byZ*Q8)Nea^Bla5U4ZBwFt2~{X98kW$ah#byd+TF3&WQem<h)W)wPK~grR1A-8UH~FNKmZeF0Spp}!gw%_B)N0u1N5Se(uoQs!<ZNl5#r(;4naf!F$Mt4fEWk?0b>Gb{q-mtpyB6XF3(j&fCs|Ej93I&9_>x++Uqpw-1oh4=hAv?XFJ+Fi$FGy^jE0pJgf_5Uakdw^SJC{vr~2~k<G@}Jx*dfaaOWSVjgdg(nA66fuUazn%AgTL9zm$3TkT*SWOj0%JdJ=f!EjH_{wP%F<Z|-$eXv$+D-DnS26UdM??U+b&^L;G0`4%)#6jlqtZdzzfIPkB{cJAQH?B;Htu-TeDO=c;I69S2}Z)XC>33#lJY_{O9#w}ALz|4!Q`Q?YOjZL60t8Hs|G<S|LMcbbJBY_XEFFmKriAUwlSKasa0J1)oWmqex6>Yv#ErKUF@qk(!XuBcEQ=2Y2r1MDu6`z!Z2fc074hj3K1{rlGGQv1BdKsHOI4-Y!5YOjgS%X?+YEFYtCw!-NYGM4zYUJZsTMLwlmR%eY7YQgi^?l?k$M7;Df#kna<%lh2Mr-auN4|W{&Gi{)r>~s$)JAb5>o7ZE`0T8?A943VAqOj%()Wv{M$~NI}Biu9M4LkXMwi*k7M!|E@M%vypN+I{MD`LtH}vJX=fu0J$a~Rvc48i4zZJ*K`@(x6i4-Hssq!TY<_3A`lH4V4FxVrE<tgU=J$VO$@69e2ddrI^E;H7RAk_7f1%3rn}Fl|J?EZl~6ahw}zJxmdeMJu7Dn^kIq^5(N()M0;z4kU@Hen9M_%)Ti-Lstp#Vj4v#;>PSIh*GDeyV5qdqS1!KQN;6HSvwB^*$_i)!zFvHF%?MsAqL;c+NhbC!ro4ZwJB3*qEAob#kqea`fj4EbnR@(v@{@L=-M|UPs4U@%33@K#B$TF=wi7i2;neVvy6Hy02Mno7Q!T2_<;7=J+^M*h9$+iPEzJ^f$MzkM`NseC(zBojh`iXJPw@4iTfpM`t`;X9bIR6r4YS|Z7rWw**4Wy(F^U?j=|1wj}3uK?koZfUS_b?J{Rh9YwyoRr_2({6|=Rbqfhvy;rf`w6exR3a!xu6?>b-IxtC+j3QDh~91?fpmTu~3XCC%9rR#+`n5)Xfu^xoEY9-L0~w8&Xl4M+9ngWz(Y+Pvl|yS<xZQ=DUtOf_H@oW8ILA3>^rn25}XKjt8}C1v8fnn=SmUw0V|)Ew2MT>sL6PsTwb!8kN6iP4EmJuDp5XG||6%39i~Q+O0+e+7A;Njf%H<;3>%ukJd%%jGcZQQ>cP;$TG9LpqXf%Myti!&jn?N77`)vE<#$gql;iML>!S669izhRqk;QUOQQQV;&w~8;SxzEw-y}fsouP?W<ygH1xdhs$-UUvLokmBCb-qXy&!}MyZx10Y<~i+j~;5$zdoUqN3qC{W`6(1FL<wZO(Oqx>I35+sirYsz@!lkJW=o9jzk!(@W1;3Vl0#+PNw4u3t}%e#-8EA*XnA)Ea=(yM?Qj*s_>!_*JI;TxLF=a3<xoO3b{sm<9Hhx|%zf=ke4K((XGhl#iHwY}!vj(C-M0*F+;!I)4=j%JCN)>Nx|}GG~YUxUHX||7*D*aMZ>fwUMY;ejzUj6w5N)zh#;wZG{HP6E!t|JcVF`3v20$#gnB)P?;c9m57Jnipw0zE*d8Blb=`E<j`K?E8<lCKoF&5Y!x7}uNlto>_lq|X)sf;uUFl@_0eI2{9DJb{<iB>flSn1dQ;4UN^5cL^(!?KvD@c(kGNQZkcWL-_e@PuH{NmACBv56=jd=DvHN9yL`jkth0^lS^@0Wk(nn!{8B%z?NYnA4Yk6d*=Lers|FqCy1@M>vtxIy^!mfwqu2h7K)x$n^`%VXx+?`xNPOC#nv+B_1Q(-)GK$3Yrmkga%&nt<MoMr*W>k%v;U<3r-084XFTBz06562>QhK;|29|@PtMd-atML?TGh0YQT+o{mdE177|jXmD9HflZ;UYP%O{M?bYJ)L|6FwdMW6<M&nRP;Gm^LNiKW53U0agnDNzlrI8Zh|;^t2&he20cfLf%!N<G}M>;b6Bckv%=mT<0EGWiT0|c!38i~%w{?EI4ApaHQOHMA^2f}?&MY0BWUo(xer=4l^Q~B+lnMh%c$K%FkUcyNtB7+r<PrqyImsD8#Ifbm#deUA@}Bqy+-ZQLeLrR-^9cLXj~1BRD|$&AlcvG^ilj@&#FzQ?PGs-@j6$kTk#-V08IUP!T)pWw0HK>!2<uDP`mwac++scpgz`2*0)HMPliKWAv^NAqr8--$kYl-ov78QTTLV)%S#u?rO#WD#=!ZT>~7K<Vyo`-R0|-acZ*~a^Xtj&ryjKew*{Eah(e^m(&+)gGDnpmJ#^s1>>5v_icDI#Gd#@&c<WyzzT(IU#;oOk-{^+(IfUkxCB|Sa=zJs-`gF~W$`$KW{1E8wu&=Y)Xa*<(ofyo3nI2NQdP)4vGe;V~iviqnT>`gL`JeG!R1pvnRH1@bEpn$Yx5la*@ECxb^ti=>{N>Hp1jLXB)V(HJqR>u;ycg}s6O0n4HwWeQG=Rdm_VI>0%OrmKnS_H`Cx?vemm$4nPXM_p?euQ-0Qw;XxjTi^GsHan?z|pKBG12GD_lub(&7FwETPRqr$%@(A^u!G_ZUD!F6ZDc8YviMp<iJeQKUIuWE4T!JmizyyFrdI7&bPc%PIg+UJSZ;z@M-8C5VioR1O!OOP|gCbTMd_PG(MoLcK>xn0w0^E?H~(Sr@=)z9gD@-Bv1kmZGG$A3dL~LQ;&sSoM(#RV6#4@M<(aUH<o?x%u{-gVfTj_s?H|<U^J;Ru_Pr;ORyA#DlOZZ4hQ|iolwomYMm}P;bp3>3Oz8nau^9Z2&Uj_9Mv~B@)<|*Y5`JT*&n``~J<90HsoBz4E8Ny)x}aa<`CMEC4TfZ;T-lf0?0VU4p&*&{K;*;vCo{PvqRr6a%QQG~$6W#BYX-e-dFD!VM{W4PFB!ATg&Ubo~#*WmqOV$d#rqW#}5q+qSAcVHPB}f#<A=tW|0Wo`o*}9FzA;z>B56a5>M13+NA+E$w;p4JHo|{DloZ$E}~!c_5o5TYgdLs6<)5TWW~c1mt9)1EZsLWzy*oNDC|B8Hy|jt09is&*X0%2OP%9sWV7CCeX^_&tkO`HY2wYT@F`?SO?Fk|C!gd7p))M@>3&`s~z-dVs=6x%PhMA%YZy9hmMiBg7XUC%EcTpZ7v1G2^VBBpS4=tzRz~CWB*<<QXgFboG3?n&JAb@zLvG9u{TI)5Hf(t8Ukvt>lQg5(A~qJW;mM(at*S_?i&fGVTG4Hc!oq-{l<xa5lRc}%rmLDqBNGSi9aGa=yaM7?b-V(hnnGijJAK5dZN(m!tuIW=8{#y0U(7uw+b)SONA<h(RLm=oRYMU#gAA`$Syv?gz$!-ZJv43k1sD`^z5LM>BK=6xsW_Z{q$0idvWJE+H#0!m>6XH6bYRkp4=H8EI>{0^0;Eth>&??>eB-2=LNtXYfHYKu`#OsSn9vC_RP;73#QF(S`$=_7OY9c(jqyO@suh@l%)21>XqsCZh`X}j4&ZC7oX|7Gq~RTjhvUm0K~qOvH78^TA;cWjNs@*&e1H~lZ~Hhns2ZS@{K4L*nZHI%u&rY#}gVeswHaOHO6HND9z}(^3-r_%sN~Z_{hRqR5#)e=a{iXf0qugUzp>GCJZvu`AS7WsHY$a*~wjqc3ZL9R5h*f#0*#zWp?Ri;I^vs2&m$|A<rBfec~Mri^av&Nthl30=OA@xp{n`LSS;5vsY+Jo#!p*9<UQL_A#$6a_lAbYXt*K7DsBXz6p3aJv*?o73KZQA=C<1YLw#Q3p}>Qjbwr4JXM|m#Ax?uW4YH-T~qG9b0Ysf)33=|#CC14$U6qc3Qo09!ftyPS5BMa8mi%OfZ++E1NNZ7|HJhKxxs=9<>q0~cbXkkgID9xvbp7P1ah;9lecU5v&lRH2?oDS4ofJ;^0K(uY&w<8d{*-#07+F{P_wP9uLAR;f)OR3v|RB>;ilZZ^qkP`kL+Sj^>9CaNc6QVOTgT8>jBw}t~F#?p*hxbV;nXAn%l-IG|DVj>_V;PWHPLLW<RY91ih9`CXgYBqvni*u(>m};|fXTAFH;AG4O11Yi5eMAa~AFS@HPf#X71Z7ZDG)k5*C<;@SZ$Yx7uZF~=n#Q>~M|SIG|SO6!&Gt%p-l$xq18IamT87CM~&?*4jLKRuV*CW|m9X(7~|mV%~3Eu#3<vPP!{sDvz1pokslh`=Ke7Ac6_8$f-MRo4;^=<45t&@6cJ&t|NF%2{`y$MM1m>->!%%+{)Sl9k2^SL*G$zSFW%IPstJF{}9p{_LzrSVZrmeNe<N>@2P*u;ytFJwMZ>UJj7N%1e~2JXh<r8oC<8pq+Z*w1mVpk@+t_^A9#`z}nQ*m3Z!kY~3bNEhBiTVoYjAO2%SkHX+?jiN|-AQNR2>EN8J%fZM<jwLq{er%3k8WHLl6n;;8kXPE+Nb*r13X=A3r<ta*QPiw5+h}+B_f{)Jd=q0)Ja{z$ZW{J=`(}n_&2rQIM9m_8UtOhnf_V2W=BrJ*R%*Yz;+mpsw%ATf%VGHfO3k`5>>!16I66`TTY~nfnvvUk%{+IVgf4|H}gh`;#a5{A_HgZ}+G4ZUW;;>I~V{KU{t9xh0qzlm21IG@PL+d0eK=AL_nO6&Y(6y>@fKAaUcVV546SK>v^fXY=NuD~$;Rn8{;a_$KOS!o{GC@cn8ej^rz(S3oq$wLxS%Saa&pk1&AGmVi1^{Z<O=5vZ3VnR-ydT~c4e-`JsYMb|;;~Dw^Lo9-?YYurd9E1Jzt(z64(z`0Q4Tc+C_eeN)?!TMZr60J8qa32&GrupOh}NLf4u*rY%mBPVaB=~1(jm*?XW0OfkzOL{kv>!V3qsP-7!Hh`_TEk;Z&G*+SsP=z}pX4LA0_9K1HZ+p$0*o*D52=yg&gESzl|0k3Zbr+F2hVA<04Zj2jWwv|m$L)j!05LLHMGl5TGkI&kI<agRBG>|<qF`xCRWz?D??fpS`7%ly5=&6ap0Lc1$ROTEqi)Q&+##7VG8CogK|02rl9fR4P${1e&T_j9U4_sLFwG6D7CONt1-6Lsa=R)SVSfS3kZN^w5I;X6EzJ1WZiUw6|J$S{GY&_|11@}MEDsMck~HiyeCBLqmTMf?QV3w!^3udDxGSRb^W)YxzCl@x&={?;95AhiAy>GE!WC{f1+IFqyc)zD&ThH+ErDfM<Lv~a=&P}@jfHZ48MQ-WPoy6@sc&LNghe1DX)_#N;`X_6StZw-D1+GW@9t%5(;4!U<-17WhG?+&$@sN!Q9Q!(ey_GdeeY;Ez)<BX5?kgUy!DA2M)(K$=gvws=CtC22n@Q<rPtH^4tRoE;3qFwA)BP$!M?V>*I?fBC*TY<u;`orn|HEL+?oPPYk*R)ZH=k!Oxj;JsAxP)u<e<@hunszyS3hWr(Ip_y}OgV<R@ViDpX#0WKvcVSW@xPn<T>o>N6;jGdy!^Er|Fn&W>aSt|uyWEHpnKdRn}nrhBe)K=X!mh1I!@r*Y$PO#^{OE_Pjn=G^%qq8DI!Va6frxAO8Vm=6fYif9#CNu-0>z|3}v$4tpcnz49_+sSmk%iy`wTVNXb$%pA{%saBFs@Evo+?E8z;|%oH&2Z^h`TLm*kuQ^#k3^~>0EJa5(2ye3cw1x8gnm|_!9_W$Mnei6kPBLaA=h7YWHP4KEXYY5-~cxa=4Q|Bv(`A7TX68@allH9<7fsyd?7=VIA7HH3+`Z<Ka`=E@r>y`V!bx}FI{mqZgv@Gr+(Qu|}0nT-i=&nrH>0RyS2S@|vTR#3HL>(Dab?IMjqi&G<$d;GfN2>uY4P=;^noF#;0>#G<;IrD^He@-`h7b))Od9~Q*8tPjrZQ&^Aj)p3R|3+^hFM%O^MKTc7pjx`Nky^qpB8jm9X$q$`B3`~`!f>z=ED><yZRZ7t;_eu%7MA)54|VIAA}^JM<;WL&(qVs79r0Y+vFxpVhqkzF^z3oM781E<Z2^vGQbZ@4q6E$f;Mx~?%hve-j<%)EhhpQV<qySl7WsDWKBl8#un$nQ6t%&^bRg++9jQWmO47bpbMbQ(-+Yx+97<lBP|H_mZ<m$+GTm<HCmx2UHmn^IZ^>q?CSoB-7>mEMyreIOSFDsvjR1+$kB5(1(x{|I3i*uhDL{QHQAqf#l%v(wLAixr;~FghDe1OibWl9RBL;$j*Pj0vUPdvdXxBq+Fl(t<$(9EOE+(xHhqB(c<-f&SGf%61-N5{S%f$a@9pK*<bmA$gZ*p^Au1o<P5mY9Rl>Ow#dr{Prfkl)i5SA|(#4y#nH`i{1eRTc+KVKEVg&r6c5YEyhIV+_!d{rpe=LA*^ajIWJ+Y!aV}D__tx8WEhQS86oC$wVXp{GzF$w_mdC1C{i%i&YKkk(2yWuj-7tD{<E&%Q1J_uMTF{X7ib=?0w#Lc~|EX^ejRavI_WLs2;3a7&Ur7V#p&|&`1Qe1BoKiu&2f}fpc$8364a`J6yQaB0<YdoTzcS_EYLOiv3dd;7no9Is~71J56WTl6sy0z9J$mBU4DkhystaOTt@J%gt^-2*_HJ|{@_IfxDA~Fx<3ZEBl*cQZ<FTf9+F#QHOyU7q6@n$|ses^THfL3)G1R&QdC+9HF=gdxpdywMf1X42yO_6~4$;Ey7(_jNh(#~fNV8BMljHx;uvmFn(F&Hd1>sLv_EaCcN-q-m*r5L$c)O8S?*~sZq{OJsfh+Fn%HFJ@8uSI6QMlNCa3o3q1bmkhEZcrYM=l}rZ|3{P4*2m(D6dBA579UWz=uhYxrFm(=$m*@?E%j}VB7NqXHWI;E+Lb@RPDkRa@WPIQ&=AC$7j=M&dxoLTXPLQ)xSkmCfc&5^cP=b32kg`&rO<S^N+w2uC#DxfL?QFFXL`F%B^aOrxp8`vdBV>0k6q5O&gbi6gS`_^m*HCv77fQw*!gfKWxmECYHE}j-2)AoJrAhUEFJ7)06~>muxA#(hAsib5xK!m2~aVo=@RNhlaT#$yuJ)UCe{ut5F``GddQaVk75^_NhrOIonHT@i*?i!xP-k4i`3={f`^q$eGlLREs7C)Kp6j%5k#Bnk+Nu*C`*iR*TIo2(mx;OWqYz-v!=Vue|0E$L4$^J%2(8PYJbiX1^2qn#6Q82r74MJEW&$az?2W0xnz~=m(V%u(o%49>k+MDm$Qt!pXN5_9QSBf1v!5qiUuKMveNmMtk}&|QSesY+skBFYx0JIgHQOQ@7P*!%Vl!&{1yMaw-B6PH;NR#NDkLXD<@eo&b5O$Odem8xKDF2&x8wtST#9?K2qDf4BErQ-1JN@bX@yG_!tSaNSl6e2@ktCBQ!DFU5l$ermp}^mB;F@?P{VIfAdU<7|KC!+iG5q9};EV#L76BB;KO%t%{oB-7I)xF}nPO$1t*x#j*a1mw`#q3Xc?uWLf#mQ}ItuLYFx{fo18ET&{&K5b~T8Etdmnp+z}!y=btBwnAne9JH5^fYF|3b5>`-oWG<Sbj^^07bNU*L-fzK)(<-8HfqKq&*FX`G-qF+RYmNV-hpl}T7FBnY5y-};gvu(z)__n-)OmFNI?5MGf1$vaRFO&9n7H)UF7Hg2~=|iMZ1=f=eJ|-NvxT&3}I8+=M$F;md~=weR~3Cf&GGwIg8qK+j1=Pr?fa~V&)3DuG0|2VK}XkFWfWzE)ddXIM_Vs1u)Ne@?G2*Fl5YCCb7X*QTvmrUFVeKLWE|1H!jR>P4RNUk|h9U%}sFP5(w#tFpVkKSWB#{ow9ubXR0-#+>^ZDPh!i9%7l*FOnY!gxBi=_zbhrkC3CoxTSnazCmh0g=^ao^{PHW5#B8(gG5JI(%t?W1v?%4DQo5Ns;-F-LE7Bk4aWT_H_m1&i(p%3AX>aJqk`DzF4r<o+kV{Cj=95j1_5`ewm#9pw#OTIWTXp|g#hQ0)-KMkaT5e7a*kK{PWvnx1mx(hs{X|9#4Cm%y2o}uY65$$Du1bqZdGbZ>IsnX;$pk+iNX=$9C41Uu-e$=z|1&FRqcWhOt4^$j=fkGD9rRC>r>><`E)fOI)>Ol|WgU&RlruVaj^P!$S$lPx_eDD9y0KFsz@7y7`obYddIp$ZYG<EPp<jLj6wHKi(s2ZSCK+e~Eew!>21F*;N*9sqgxqR)C)uI_crPsgKt_32Qt;=N!&N~Bq8BNc_NYAOA?QAeS>bZK9ooTwIotLpR$VtrXS=C9&MRBd_6Nc&w_hIW)A8O<q9DgBwI&9MA=qvuH|Fnv*B}1Yh}v$to1eI9!am#8K>23kQf{EmhThi{kojH(kFL{Rldum?v&yf!o;O{F3!cW|<3Ambgn6Y5tCut$>`BZi_GnF~36QhIPqZi2BXg-T;im^F3mfo0;t##%*z$cj9<1wcnfrsYNWfHK#{%Y=DEr^aEc4|g0G+MoeGWGoTaY5J_JPz#G_N-+_s`tO&1L}<KJ$UOOe6J)_YaN^NVpGP#t?tC{Z>i2q^EaC31ujZQs;5S-Ts3%WuTqE;!7&3{rr}993qv!X>CM)9XCMg8U+Ry-aaROsQIu|;HU`!KS!X`{}y1S5YsXPTfTBcZ8O<~WBk<ln}&|zAHV&sNe>$dA@oQ-Rp#MiF5W^|J==L}wXgVb42l7u{a%#**<AzyD=`GUadrPEepMUbToK#^>)Tod4P0?m`g(tSeUTaO65ho6dSh3AU4+&?q)9t*GAKW#v6NE&06UxQr)aqy{TGJ}2ORIKD|$F_d4dDUh&bdNV-aE)_VA#R1m8BKxKtH~27e(q_+^s3_yTGVQ7<+CX^h%D-KGDdao+wZe(s@}gX7r{VZHJT&c!eI3O^M5K0!sda??&JBV$t%QrDpF|9|NJl`8|a0=ojs+j>aQRZ$BZJcv|Wx-E3gk_PB9Q834JQHVoXep*C}^fAPwo4*2AF(*)@CAnoiAr#xPG6bzgZXLbB_v>$AOSx={7$g$Vj4&V&-4y8hk7%vv-cAM%XL2|aXL39i)&mxu&2%@lOthgUeZXv>IV~BQHF;EQQm%jp%_5p2DB|B1)?!+yhEYsRT(HZ<beVdg4V;7tSt1mTCy6yhw2KBsB1j@AP*g3A!PEsR6lURw2;ktZdqzSu#5qV}wgP3UgK9-MV8Bu;qQEcc2s)s@v5Gs601TtEGt`iVRi#pbgjvl8Yf11%BI1EW1c$jX_E?SERB3JzQUoYODal4Bxp`&m=G{nyVvj(Qhzzu0&`lTP%8RR=>~$LV7eW`Cwpn4O+@`uwO=uaAFGa@#(KGN1HETkKRF}<m^`$97TL+{-nNqe4M$(>u-dKBkak&TIis0`gL&Wf2$E@5&d`@W39v&Xgty^tXRS~y5Dt84{6;BfAHRur{F)LwG?I%Ng3MS}BMr)ecVH!Zoo)hSdP&Jkq$kUE?qU(mRbsV~8$?wu(?@D(6^~(tNtwcb829=0d&bQ(5GRJjq7g+k@Mv;Vn>=rrVCaXJKeSI8>c!SQrj)2J9G@kQNE<TK{-jT)3x)BuN;lO}FqInqLA(1GBMu7=k6cbZ~xtKbk6Z(J$6j}CWN(0tFDJZ5nF)3QptV>B?N+5xVCD0&&)%Ce(Fh$ILJgh*$vmeSu24Z$DA0HMDhl(PpYLyGipj0djgHoX&po@k2bTnha^Pw1%GwDwIp-~8(je$luI17T*fe=A}I-O2uLePbdw0y#B)UjxtkEdBE5D*Vm#0fqbPX;7oS*!BNP(B`|d_EozNG38j6cnF{36HM1`RK-@8<30wWqn+x2*hPJQOM_GVT;nLsv-g?C?+PRg3Hvg^f6|as)CkgsAANk)I=$)NUH=3RRWB}f~0rKs3=H*L`0+(7Ba%07R;nf97L0h^H?OFOJojM##}@zk%|KiP#T!CL(vYjA`i}l0Fa1Sk_8BeA{sr=2}-8oG6Nis>fbhZ?bsV*J2LOaSWR*>(675*U*BF`lLftcAu>1L#@!fXmuMO~7-|d`O04C52xYfFe+-O&>D#@_(yhPO=gS#a2me|5aZ7K0>m0X#|5_>I!YB7%Z0P$SH^1xWz8k(tesq=~?=A3m7&l5No3|J4|0?S~xO9%2wh2RGAKB;EXV-nfp4Qt%=^%zHniT3&L?a950fyWEZLg3?B{aNcIbG0Nh7oC;KbOQog!`U<yZ>c7JT$Z>Y3A?9?w?;n>CJDw)wtbSHW{Dyw>x^=j?&%zyIm2seBP6RCp&ihFYMR0n||ELucJcfdC~O%=OpU9{q@d=Z6mLK?!_4ONhcvlF+I;OvE;V+IgbC&u``VCEzr-k%Uj5FtoprPhdMPwBTX~QjA>fb0Sqa|Z%oDx%yNHtlGk0jeqS43uS>~wZG3dYfCdrTHzN1k_$Yf9w>y1p;p7_oyZGq3_QuZBc`iQQn!DdzUk|o7y+;<U_v+L0{pgbJEo6Af*K~JzeeCtySo4anO%W6lVQPqGWPC($3O*V^*PKhTJT_5BQB$By58X_KrID`EHldI?mq+szGNBDhJsOoxE*$*2oj8xsVRSnQW3}7%m@`pB#8><m8A`})UH<Y;8XVR#OOFn=_jZ(Ap-Vy-UyC5Uu4s7ZhlWWzI7f#Di07hw`SwlV#7!^_ZvjK%?b$ZEoVgc#c9t;YLYJ}O!^ijdDl??}!iN3Z+!K~D!VG<W{2*)Kf7)ANdGNXIxXVjAZj-ttv4YHs$nM)_dc$piSn%+$zr7O5=#%b#Ua->l!AXmT=i<@GT9OWm!F1QwZ(GJqIXDFQ|8+;l?9jNlPz_}eDYTqM6QUN>ZU3eq7>4eFZQZmH`+VY7P$jal5uz}4qdv{<8BGGs!g<bUQeh+_i9|FpdVx_MFQYUI1&axVY^DSQ2?q!bJk*1SgXX=oMrlo>%_Tl<H%XPmtrav)i!sBeswBByRclxOCCu29eYeRv5$(WEXRUvVNn;0^R_nA5v~0y^kd1+1<3=GYSHf4~9nT1L%u~HtfPa(qt4=VR2O^x4V@{53Uz)+|+caF7SP$cC5?fLfNs|-7fwWX&-gy4BsEADzv!)_qn#k0As759fnUM@=v8bzK(s0(>o)}=#ayLC28?$l<DO$uLJ~5Jo7ud3Znnh%hS>U39#L-~2G)Wp!71F(VBfDiw*;QIu;wh5e>y5m*vMizjXqILt2Lh8r!s^(r#za*mXzSHegu!SyFyv=%cK$YTFbrdt2$Q-{4h{`xL*tT}^czz!5t&P)E3%Y<c2jFkXc~5Q>CL>|w7k!}ZuQFN_#AU58~$sI-LbiQJLsA@`bG$&^r$ex*1imz;o|3~QnuWSf9r9fOMbh?G<2mM_k--Pyu09E$`|)ncZ=U9-R_qg<9iRCS^mCvEc+w(bNG>;-``94WZUh0v?J<z-xKK6J-&YT2xEl&z4F0!9Jym}{I{OtxHkIuG4zi>DBVH0tKqhtHYyeWVtM}JK6DBBJ?atqdN5W-`5onZ=->`Ycf9NG9j|xst-FLkc>VI|UWT&evh5~WnEWO!TyELkTb77D_Fz*qn#wYDWo5_^0^;ExboY|`x1YD`e-3)RAU8oIjLu28uCeN3p%%x-FFV5jZ`m8Avvlug2qE15mu~xgY}pb@Zf1!g_1oRJ&n<uH&{ukV%-sCU>ag*$3h69$boBd2_zxXB@8jnSnTWMJ>D%$H@51Y=E5m(}xA}zdvUy@(TLCZ-s%B;^@?F1m+}<+m*QS1MkvG7RcpXQA3mK>|ZUP=uN2BJ1M$K8FXf%&uo7}RmrX9r3zK^-VwvDj0ZXpnIa5}Ud+{o`9&*unXN54O)NB|j&X)^Cy2AZIm9t$oY$VD8q<Ube^Uq5v2tGu!Mqm2DH_H5N!A?tpf`Bhayi}7XqhG6b~?XDFPKuaRoL^K-BM=I^kIr;q(h3NPkm}Qf=WQQJIq6}Zk$*Y499Fn&Zk{IK+1j2H!p(kvCiP-4y_zm(wClm%oFN>mFrb275G#wurlmn1<ad9v^)s$e9`MB^jTwpRBl>nPfNPGwR5l-H|iNl+;uRFLGA8dbka3A}N-wh276J5~$WQ_k1AEI=CdKt7Z8%QlwVHreCYF#V~C=gj876}?{E*7m&nM`H@1wJ?*(WIf!rEW<g5>*SWa9~*!cobMBv<`GUkg1jgg2-B?s!*#?V2GxLYX(6Pc7PttLt<=s%Wg1J*~hTl`8|}|-Pn@vAQh3Dg4O)M?J-IY#gH!YvgaU_v<n}f-btyFW7%9BF;plKM4$>NWJOz5tcaIYW;C@`P<r7An`??9IjN~)d7lVRAIUY)1i4l)L9I1`YUtaErgcz};V6LDEy<06e1(2H*jRFZK6NT?sbhgzXTeCLQ*mY>5^SX^8D^eId*5Q$&uZAdLALS2G@%znYH!KoE*mBJOOytsatU_pca?~(XzjFOMn~#I{~&Yf(1<XU>QTHnH5OX2c-1j5F`yru4@(uzk7~Lw4X63NV$L<Y+}I?aSe>YYE*ZwsG^r0`%z^BO;sdQ`!UIvvqt4SjC>0eI5j%|SZR2kLk@Y?K9Kz@kDma@3+jFho)f;!?<&C#DAYGD;NGqC#4j>P34Db*V!+`#R%!4+p>#ua*+8lQm#7UTy1acuN0a_Y4KnQ@f{V{X6E?bmlB-bc%HoD_N{X!-)J^Ezq-{``zL>uZi8g0ZPuTF0#=)rFrevE7a=FZC!dzKj7Z7F#q5C(fC4_oL7JOKzNSRS^#V}Zd|f(D_ksC0HpN}B-y0084a02~|>2}A;UKp<yHK-dRl0?N{fjikgdEgBSpI*4SXK?VT@24p}6Fqj|!qe+sx<R=c^uW@sp{Kl$qn%K7vv|pBmzrGRHaSF)!Mqj^8S5)9aE1CzC@Ap~crDD5vNKIFnaR9!UA7f=JL-@q1JZb;LM%HBm)y2gsTzY<{2$uRlFYmbrpYguYe@{JpSeWMfTmM}sDoQl_Q!SuUJsT%}g{+nI@duVB+_VbDLQ;L>22qgQKhN}ObSrpxiQL^=imX%AQumG=sacRdWfn>8xinwL?gq28(n$KDR0XopxaC>e-9xJ-jj)G3K$k?q+D&z}RWU@WYO&uF=}A=TTEG*yUGd4)hdi4%iLI${Y^1&^FPn@s6fLxM;+ndG`*RguSdjuK)2-OddT2EpR)Cioq_g1#d2rHZM{Xr;u>^-MEfqTdzOeC{mU7C3kuAe&8we|4NB&XhF;>zw+3Nr?R!k5SP;2b^z^3S|5tH4<Dtls6P21k)yu^TNK?_R=JQv+)qB?Trd$ib@w1{nlW4}<{q_B!ti9&uVQDkTyAl45lFz+4<B_91Q-eL-#`GyhjrpZKyb4=~Ff=TIz>Sl+cO?gltA(a>lKVWvU3}o9TzTKr<<nT0e=!0wsN;Fd)1;=%d78^owu~{Pyj525F+?sS~W-ww5@FD+#$b1T1G8KF2Z8YR&2beCqF~41CQ?Uhalg7)&k)XJST~e(yzPyFgO_3*z(h6}q(8h-86o;2tnO`MTFvt5)N<$qc?AfFztNcU;ZvAoUc3t0{e}**igi5ovoHf3HK!X)0FqYP;+Ec1FE^;kOMPC+o6Svad6i}~on|7eG{;d6}A~BX7KKUFCJ0G%CPCKB6Hy<$a9@9W+P~l?qYAKIXg+Z>~^V~a}de5ke$b}LD;sENOnNBzI{is_Q9iG@Nn2Y!inIZuB%79H6rUa%IlH+<zRHFHk+&E>kc)%GAvBaTJg59Nh?pw!07W!pB%A3q({kEFTT`KLm1PnUuUi}jbmRNMJ$N(j&we60}VYA?2iF67oS&*VZ!v+w85<6mOl&eaVRGRX5$g+HEQj`0nyw%3lI4}(Lv(+n>Ju%xP8?si0Pn0|$nC4QB31~-sI3o8<Sc#KK(1imcZk@HdMW+YX1l_U}6L#%}aU!lLqb4U;D{9li{&r_Ph1~97GMpsnfGCQICaLoKy<AjtEW#Tw3-guUBu1aXj^QC7&?oKv$o#0icp-E31wAEIr2~XzHfTT1x7=3o)Jh|5HoWiEBD(MB86?izL|_u?B9b-)T~xaSVU1=3WhfS+DOX%-aW!0#H{2jZG(7ZMv4DlKlKTkV0xf}I&|2-1E!0$Z5k&1lv6<6ZBdMU(&l1~^?it*Rbm<#wL_?M)BB88eHxmXo4*_26K2e=s0tB9{K$dw(?jJoG`iamv)scos`$EB3t6c?DYFU`1&hv?X<f_MMj1OHxsbeRlRhmT@yrB=W&U);uA!rTMh#PURy*J%-#3}<Le~${C;7$X>FPrX36<zr&YIW~P)Ch``KrLx*p6ep%PM>E8OB$2df$r_RQ{MxWxHQp5pMG_u!b9Dowttoh8M*gd8QjCi*qVE9LHPjOt>6ZvJ=tv%Hq&a|LwRM;NW7s7?ZR>1_-Dt`ghW6Xc!2<<0Bf~~D^3qi#$X&D#(gQ>H^x%RteWSlMb%puwrRO7OFE8r$r%FM?QG%Nn(TUdF$JlqrfZd)L=00|F*fBkMn(SDWBtA}DX2VqP7)NCi*BJ6y7jhLD8X@7_EZYO(MatoJ(s`De9RsZ94)ZZxc`}y!nhN<CdWkz7_T370L>{>U{8`~S-KD-uEk|sK8oW*WNzr3Ymp|RfTDclL(V=`s1ysf1~ALa!4l8^o1!Cj@|u(5ebdmPu%%GkRmNJXT|qG-$0#p3_O#G(Zuw(#=eG5Bc1VGcg_L)?OpjKMU0|WsR7D7;q)t^f$c_At3I&ZT4<hW(69Sl2L_E?TV>$Q9(BLX%(3uYrRa8FDqSoM#y4SF_xY4VZ(^D_S;9TAqdlA`@)iviKR1-v=NIpZXQ8j6{qAP?C_xwdGE{V{if`S(0@e4JOSH8%LoByhEBflc!Pqr@dWJ0eC+GZa&_2U?JeuG~lrw*o&ZdIfVUQujAgZ+Zc>moXB(s)FJQ<wjAL=)L){5*+q(_SO`Uv`GB!rWUoFl#+cR9{j~IKE6d-_cfNg-%K=7)#)(W{FGsvVEqN<hIab3Dk<bSG=`t1C9_OvUXF^j!_iYO&l}kOLX5U99!k_5(lGAEx?Hh036-;-_Vsi{S=cwJRK*?Cc&(Z7)$H>pD7JG!Eq|r{p#(duJNb6E@52toTOK^Sk4odm~@phO0$V3EPz-<NU2{bZQLhlykhZ9sc`^+cz{YL%c0cXU)<^lCkB`lP#GDNx!Ym}U<~U#YP^YcNC|~VzC(Bdi_{@ed*iObhl6*JgR<^1C3|bnKC4XUwt1!Y6DprSV*$^btdBb8?6*{tsmDF{^HLteRVe`*;tEVZfCx7C8qj{&^{PQXua6Ns{3gT72k@H;o0d+>>Q$JM+i`yu!h^#U(f@*Kq@(;LM3&;~?yD8J74~abX$F+&83dQf?>3<7X#b;XXB=)5$qG88i|p-^ezz0KF}DzyX0bwv07dPwpH=s9VVk&Ei;0D4b66G~mkLE&(M2CN59QPr4wmrh&6?3h^5l{Tz-*^eD_YZSr(K$%eYJ;}`+9jgkf8XoX;DQ{k5wcpMz)7^pcY36WquC**h<L!Ftg@`gkGBV?!Ie;EU=7CTwl0He87&kl0_r$A(Yz@2o@3gi-Csq(um3-U0*OCgO>|Z4e_a4oA_SX4A*}Y>M(8V=#RB9t)v)aBYT_#Vj2eKbj{u|0ZuE7Qj-P=XtWLIRq-m*KaQb@N3T6<5P;MuMhqgTK*zf`RsN{jY1}yqG4OpZoZ|o0u7)m!UXipVU4}fx)5vMzyzzl=cp8Uc*TYrz@9o)!TO^f^;s$h~*vSJ|xc7d#vr#-wp#1n@>g85X_wm5eg$9{B_KY?*K?qLd)^LaaMy!bt9E(UTC33SfL&L(`<uSiNp>W@12_2lY#T_d~I?Y!Y?fL(7+yU0nD*`QH+{lPio0*9pyBA3Z43;mOQmy7{%Xz72Ze}~cr+22k%(Y#Z$r)!1mLs5Iqq&QZi(aC0BiT?9KmvfC;cs~Vt9MFh8wioQ?WeHMn17z3_~w3|%z~o>y!U{}MOH7ZrL0VOwa%VZs@;6)dfp`SiZ}4WLhVxX^#J^Et8Elfk$0ouY|c{X27VS=qa>AdHRlYJrIQ-goH%^}&hv#k6nsm3KefBj_Nmc0_9?TSQHcz?lbB9F?Om?o$=$XwYkGOAuX2r+5!~#Uwzf=y30eM;`@G>oqBfMR^ms8A-0&Q)Bk7#tVcgDUsbC2|X)|!*9|=?|==9nas&PPP7XOA}Wi0uA5^q|f9UT$-q+}dfJO-0_DUUMdM{VnFI*CXo>GdO*5TaUb+x~&Yb#Y9xAFM+8)>UvpH%RC_!UDLe9^-bXXt6LZBh0Eyo2}v_@}qnxj>^(EbM6VW!hELBWhjSB-z)bFJKjE}C<d3z=Q+uQ{F9Sv)x5i(q19n&2zQ}Ws%%U6CarWcn9_^FCY<8kxR^89z1zt%0kq4mSe@VkAApSgw0n?GHC*Rp4QEI?9q^KZ!wg#3p%z*oaBHd<t_XdPCq5yxI2X)<4O@46$hD9r<xxXmCOb*<WjKzMa-n0B{%+B4eZkN#_#wP_S$(^K_U}_I{3vqNL;6b9G<V*NI6}D_tp<}3@&7)I)TCdnM1PIr*^d^y^19HUaGMQCqE8MUj^8p*#{1Iy=5KF!()+=ryWCzE=|Cc<)NZ*BX_4A+S282T1^pusV_-ob7&}*{N!OtL7Ix&-R~!?dl+IVsr;lZ&Hcoc8a3~rJlW)s{91F=|!uukU_nqN$D6xJl&7ltj;D!P{YW`JgP?E0?6;Pps;q%0%CGfEn7@}hLo&uhHX|<<sbB1d(!x4!PpFExdU@)B61!aOsVjq@)--m4P<W7W3rE0X7ostIPnau5d6}W+W0ET%XKMAX|5IjgG&A5v1oVrAS#tnVh-Y6-q!bP26Nq=|sggL_u2Ieqwt_5DpJD{LXX_%Mv)gVf&NgiJ{gG`nl##%JTj;tG?LasxrZ8+C{TRIlW1E3gnrdU(O!z^ACaG+e|&fWT14tieJNtq3?K&(aA`UZ;BAR>_&;#Vc9R$(JA?Ic@lJaXkQxVQrJuR>WPpDu?6$}O2&C|r}mn9-AIqqHFWCsv^N<hk0)pM+9q8*WE%^;nF{Im|l%K44>L+K(TeajUs(oC5Y+qZn!iyBn<~(P}zMII8DpNS?n}fb{|bQd4=AGSEf)X<Sun-UtEIOujJR7MFZnACm1lvJghtBlyIqxuOo%s{obakSC;y3cu@P2Un#cVJ-i5c>?nrgZ2#8>~mn4-t6Y483UQCeu7;dqL%xBwW}~l)$VvrT5ej08^XITAeKqrZnZh}OzFpQ?D#Y$*n}*XYd}Hb<(U^DIv&;`o2MV@%_jJ#h_xh2k;ANB5=Bctj?w`fr7F!pDUqm5Zoog7{DG<%$x3G#_~o?*9V`}NGn(ygF0nF;lqo$t@ItrQmjWYBn?}HzQVWXB;xqIDE{OU;HM7G?_?D$*=7xAQrcyjbXWk`ZnY0hhVygbm)Z)*IvUd`<LW}-?&FH|uUxlZbMSC*o=KMdyNF_B*-d-rX&JuWCy|&kuZQ%0+pRGgSSyD)eJ4)(hxF-f0<YOLr9g=Vj2!x=aX*K{@-+~YjypVAViXm=7W>}7gY5;N0)N<MtLkWiu#YTfR3Kt7yb{g9eBlQKgWAqxjk2a={Xp8Wei;%#+8)#^RR;wHZaM#H>mbu;?2&ndLz|Jxs_DN<{-W`t0rMW+2as#NG3J)nRrDvj1C1|3@!IIU<<<cZ<x-&#lbjmq9N)H;<@SXKk4x2P!J(l=m=cCDPb*nxGC=y0o@vu8Y`xENT2b*_>(C-PVE6Yp-9Gr}FrVN*o0_2tm*JyX3M|Xy@&SbS!-SGG_vs3mC8~kJsz#g<aSh0fc#Q;%ps^m_<i#)3X5D>ycVx=eWV#V6f1_uu31Ql1Q4iAfgyIax7FeJ$mvZ~n^+U?+RAV7ti4B`eVp7jZjAKT*ET7$7n<5Y~fCq7prOA&lt1BwuhGYGMRm<%^hw;V=k;{}{7y_g4HO)5D<JqTLtIr4-AN>UWwo3X73gbBV1%oG!LbyF`vs)XCIxFE-{BCHJrQ6j#iUYNcCu&-Jiy`3wWVSQ;s3lE2gA%LbMvhqbwp2Ff98Is)T&{zFnP1`G2bwehVhL^c~^yZPGboKSN<7j(>@C`$$h97gZ21x@N{yA7~L~tYMH2tFsa*s*x0IS@rEyL@Ac6}>8Pc8@=Nx@85NK`6Rv1eZ8_Ls8jCY2kG=byG~S757Nmt~Q0rzySHfpaOzE7w<G`yW6A8|k0xx)dw;#`mGCxjmL-MdyLpMa-`tKHWvgrM$|}v7hKSq0FSUjkarohy1e0-awvKi*iFZ1>8k)AUyiE4u?ZlD)lnKE4%L#;gm4Mo1_PF9S+W0^$#kmFcrjcZR_$)vzT?F)RTGF*u^*3y4$y!2VV69e_7rM=w^i+7x<f6ZRQpHBn9%JOu*8`VgU3$Zl&sQhip_rG^UH!UQaQ0kIj+=3IhH>WSOuAO<);eqGFo?<XS-l0UMUE{PPYRn*(f8s36f@wz+ZHLIu_uQL~D@|K;0bN9m5lMG&ljYjSZ9awHQb=eptB(elAHhy;x5NSSoTgozm@)hNwSQ00^j%G(fGOcblOX?cl<HrI>fgUQHi*$VruVvMvynt%2f?W}n<z9*X!ZwovN7O6GQJ8zCljIA~uBt8GDl42iqt;t6>WA}74g#rE&qV9OJu&a`KjB5p+nwPzX+X@$9cgDzwyQKC1OUTuHLo-$Wy<z+#{KxOA^Dx5lIeEQw)uKbSFbQSnCe-?Bk@w1mV{qI7Zlx7n4jBDtqw*JMC9E63rNu(O&bKRRJIf~@9U@RAuT@Qhqvy>2A;$XXj13h%>VY(7yw)kNv~YzWzMX`1RgU);S?Mh^A!~v>Tqsd70EyH1iUr&Tb(C<4d`n7P+9BB885GG7e7w{LBL3G9U?HeDidNg_5&svM9n9PQe#q??JS8ltITz(x=fV>a>yT&QS$Z)2E<LM(lkeixgv1W_3BRI(DTp0N(Gb+I!|vdfg&lJ9As~wmRhtgDEU&&V^A1Pi(&*n+u07)M0v#ejf|)9FD5OlNt)^BtG~D<^$WfS6><fgI%dMdmnX&2+ka<g;7oRkSl90?PBS{gk<VxRFfFjoIVB*O#^&MK4E4VHRp+}$Tb?Kub`Y&{Y)rv5-_^4$K2j25f!@6ThC4p|5bqmL^;Y0^g_zUpVK~br^oyNlUNMyG?Cl~`xng|70<xizun7wRN9US5V_cv)X092r#b8WD_ls2vCT2e``wXmBVrFyIlmZ63b)D|YDD&XNjA@2}7jSBKA;w_>IVxD}6SKDwXvdX#kSItQlLxma^I6zJ1j_e1BE_*v+lf!>37ZIGYT2?tfPwKS^&2%dgMvIu43SzQef3IbiP5|mEwsy+}g(=(qDe*chnCTV&!mb~^iz=KZ5-?rF;oP&KVK+~1JO&KlED=&DA72|;yLm9Je@te7G5IWofaSx~Vmk*Siof4#^dR!SQG|-L+C?Yi+H(byiHm*9SbDj<-MAwuL0cTq5;l>bzT*~a@6J-`)LBvGS_A_agc*}Tp+`IHfg>c#-7)NQCer+F@cG>AZofSzaTg+B+9)GTvEoq%|0W%W*RefZla`Su6FVJa8Wnq!Q&PbZIc#bKxPq)8`v09@A)Y!?FZ<Tl#Ia(XI)T!rvQmmnkCUMIKK$@nvY;3W;V?SHOQ~W)>xKrZ%_2bt@7w${W^H?;)4XT_84(eBIb$U+<DMS&wtP;>bkf#%PeBf<cEjiSZZcNkHe@RHhH*Dkjq}~gE45)xYf@q-2cXg+37#`hE)1`7`4Pwe`4=aYp8#v7Fb+4#8Kt=M)$CxB(}P!~<JJ$QkEF8U+z5aFHwID|z3#SngGfDo4AUb4<CPZZjnL(n(3BE~X4b)3eBAlT3$3mB9^t27l^agMZVBc!t{rtA!H)$CpfZgbyM?MIW0gfYqs<TO3k9waV;ZP{F!mwKtJIBKSE-uLt<@!LxE?l?t5`ra>+@#z;eS6%(x&&UMZDRsSf0dnqJT+M?7T0n$rvqg4|dQV5hm9@ll%AmGdr2Nx5;V&g~RuK*k82-K$1j{(GTtxXW}A0GljC_ad#vzRBoXroPviw&XjyI0d#AB+0K+gTU9F#Vj6gwj4nUB2jiXnv=7>+eBtIGr<2nM9v4~>G2wJao54<ze`G>ReFD?YXTKz#4V}Z;$<>kPKBcu3?Ql;F+FZNe(Ck%V-Z#@Sqo^NCe@hE9v=Yu^AniCdMh3%r=%k`%3CdeP#6GlpLH4L}7l#lC!L;1<F<HDJgC-JPfO2J|Gn)Cb6qBo!4wvP`@!<2JDlRK^u@}pp9_eG^zbuIGHyJL@XsJwH$9}*aVthC^4<KYY82E>CfC=Iu#(}assE*Lby4)Xevzo?j)|iF364v=8p-039`zXfOp>I&;{vT(igzyAa9=09%Lq*82;2<-%XX7=Cu?^s>4RJYgbjeJj;)h=R;MLgdND-7rXR-4Bh>h|nH)IDTb?Xceg>b_C50xsvN1!_Yp#{t>r9y9fvmk9vE%z6K-*(GGk&{So>D;PK#Lhw^Y2vW*JP_-zk;Mvp*fbp>5f$AAfnK~i%rJ?nf+))|uYu%XC3F4ct6Wx9-Yeu4f)085Q@pC1^+xDD7`#Im;Bvun)xGU|+q6ZlR)MH3Px65N44S%T`2YfriuZ5xNxDb`BGfR4LxKnGihv`VSsdiD+odyqyCOiE?}M4xt7uRf^23Cmsc2X_aSc_Rsl(b`Q7@NyF%)l}eX}!}O?#vV2`0{d+j#Z?Ajz8dhcsLFU#PeeN`qRVQxL^U4Z8kfL38>3X@(6q_%FY0x^{=BX2IF{ZLih^_zFZkAPxsKt;EJl=hsTnX=i7($3#6fRpy0EF!D<#U}2Q;h-l#~$6yX<wxddeG*p6a9z58S)IHv#$L5y=+J{RL@8Z7zqud07P?TKSLeu=v<Z}$LgN&Yti7$p>DC0pGOI#D;z$|1&4&W2N-Ek9F-Sp$q{7A=1wp#HPVPsB0VhE4!pV6aZSQT-#IEmb^8#Uo!WZ^1N!k~!EwPcx)-02Pii~eyeP;mAvIUzQ092>Q}4xs1Eq?tr*O+86S?UGC}2}9Gs;1F!wdx~RR1M&NIVJjQqa`^*5{IsTRo9?_Xn|Tr%&o}LRN}1dCausCMf)NZf_;Hu1M)1pwp<>F%O_R}LXI`jM1>i2EHj9>5tghq?&1WtMZeS|x!6((AqLVU*7yycXjG(7Q3*5No2m`)swGruImpIm~t4g*wdSS5QMii*@$Q@+<bFzd$ZZd7oTlgkZ+jLy%BOO#=%We!#LETe^^yR^j%8wf%3ELE|aHg;}zr9FqjlK%S<#L`TdgW^`-7|$ZFfG%Sw+i?k)nZ$Hmi6+$Ba8tiSIaD!dim)Jph9YqBJq(wg{L3UNgBZv-R{;WJt>>lkU>95)+z6=#57PZCK*qJpgiDEyG{fHSNo3tALE3u@0g`ifLxHPKGQ$%^ou4Utgh#2p?Wl1(bK=9)`3~H%?yMr25XEw_g&m2u43!*+@Xce4z0NZ)6KXvajC>uyBmCvgkyLpF4co^6!61<4EzJXV;|@kbO1p~<)f>duT~QYfZgyc$B21j`nDD8X`VxSFn^-4?vF(I7GuC-9B_nrJM-_>%h$gSwm6O$Fg%;!!EcBF+DK2V>(@<DuCcR#>WurqAAzSvHBqWAB&G~k#|j30&DHLJ?3^9zToc!lBn5x>JY2RJw-;-A+?d;tX!+B(j=&ljiu9Ty55Gl@){^u@eqoHv?(!zAGV7)%8GOFDPm~}Q(N469sU5*;PN}YGge7T)Bt^2{9mi%kH{Ae~&i@|@j18-W`sX)CH|Jdg)wQno<f|wO1G>(msG&=Alf{7c7&~fvep(}qVu%x-gI9flOgtm@BfBQ!7PQWJ(@XV%PZeU}96+Rb#6y%(lpUyYxWFln1~8eood@eUY=88xF7-h#u;|W#eFBb)m>}-$hQDBJY<*4y!5sm?o5rWDTDcFqk^hrwuu=ScVL|2yzr+J^`h=ZJ0Gv+m76Rl`RtTD}Yb<~?hdmmw1=rr4TcpT_&+;Y%B1-tU)N&UBq0oL;&5s7lCY9uo9+p{>PK?~(@-6KGJk@q2gIInG8t(Ojh7K<>W5>ZxT`5~D&&`P8U>@uZ28l(8`u{MSc>+fRpyN?URWnT*PA<)9ACKZ+-nzAetnHh60f)=Z6;i*T<Nn45hYAbPd@SiHZH<KG_X_?IA3spSsh-{FFpxW@LyS-7vJHE&BFRU=rcX<uY^**W%|dj6ARQh4*6Y)MuFf&2Dk%@hy{!6}29fXy(}S&A555mCm}WLE%huoytbt~vEG3f@DceD}OU}i}i%)v;TMN2*oQp(@1$NiLvM{dMIzuBJ0QT-t4Tr=zYmMpN$5lfn?dK6LjoH$^sje?<wMed3@eV{VA8;z(tz3YL^QfM*my}?A^vd9<GlJB^cq(<QCPV;LBJfeTl8^Z(|7tjQHd8m{!)_O%b|=!qW{eII2jg;z#fCl(+AZ?1tZ~*fGzwN;>!nV%U<9&Lo^Ef4z)Qvdr-k)H6&>fZ?(?sRDR*@%t`NnZ<IgZ~uaURH=Q}2_!N9ewi}Fstk_7ns4;Sa^FS?Y5w%56e0Cm8BQdg+?nNTdjrQ8j%1@LI7WJxlLl78Z%FwQ_<i6D6NET4}f^vCR(^ZpZGqjqai`c#p`g(IcHJ~cB0vfjYoNYq5r(<R2uTdR#zP)=5!*pzvRGkKq3WgXl!O)OqbpKaDOaVwi%O}A;&0Bk|ra%bL%Zo=lm_f)B-D8@ERcuwq^uYTR8@UVI`#v&)c7U-O)X-Vit3q+~p7j13z_3f^vukU$ParbKX&et!xBIUfdoHCjtmR?fkD|1H?A)^E9%L$R;`gMGO`fLz!x+)DKy35ixvQJ;8(ogM&_eT-SHLD7jMmv^s2t)lB{%b|GV&X^ND^XYNLG7ptH!=!!2#1@zZFVwAwitTGIiWN~T`jTf3KQU66`5yiI@ejuSc|XNp8m{y4qh?^nGo{!E!Ww-1fRjLKY`argWXl(4WpG>AH{6UGSKHn;lCS?5OxK<^{^J9eh$yjNBd(12B-PJ!{Xf=Pqvb8)YsFHVDpy!fIuY33W<d3A{^<e^lgDT|E}}48unk-`-up8l3sZFC5>dSwSA0qye;rqsh{IP+mkE*Bcg2@4c&=E?N`Ent7Wk2c^u>9rjAzulplQ6>Q}1GTdF#BhaOP9oCHv$27nd`h@|Hi?3nmKdfEMnxwMi4z{t>G+Z0B``s5q_`KInTBO2|u*(gX+TTrYx)}N2yebJ&pcMV5@f6*ENCt;W<C(43dG{=)~7HqeNXn9ZVS1<dihqSAY-2}!ZTlSimx+vUz-+3RMC!y7_JWxGDD7q5C6jRv|rCMb0NvIQr|FJ*CM7JR0s;K}&_uZhmGeIhTQoj-cjqsz$ZF8L#L>zCzgDQpiK4*w0Jh~M1YNLodA~=+#pQs6vW(a~xrDYRsj8P?IVS4Lc>IP<I<yBDFH*=N+4P{P(crWV~i%MV;#m#+g>#FuO;)IL>7Ci94-%v_)o|}}1ZC$FCiUd(!01wv7O=C%uXCB^ZQXcpui@*m9Iz+BFENVRNY1Lvb4ACY8`d9_1nWbr)nj3QN3RpcjI|3NPu}vJ{A@ONo264b<%F#h3McDEPz774`P=?U>O2G~nec%ojDE8j=v^SY6QbW;sNg9#LMeyhlk6*{YF2`IH(xz;cyY6Z#^(%uZWd&p2E!+!f|Lw#B!bLn0jucP&-ey@?)#~=AsJhRNg_8L*)6GE$mw^HltxZl)Op`y5#(*D$op`>olWo|G4kkm&f>hK65TXFe!t6B|RtzYUNUPx&<)3{<uA=a%Y_o-{NirmtJ<!s0RLru7)5s?F(+CWR;7tNqF`^xOaSrv8b@$jXOBu)BhFL;MQ_~vzO836z0?O!>(S!hn?&fi28Rc(t3q!AvM}zi3k{jvT`|>OI4Sa87fEi+4`*_SU_mN!NA;g)97tvhNzd54{1FH`M;~R|ux=U?0HpxTfx9|TUdzBS<tPGPjRoCzzyxIQm$@Xun7x2o@NMrz-zTviDdTq?bX+^R<LrB$XZrrcMJTX#PYw;Whk&K6r_*P;%_5)o9PbKb0=_tqq^q<D-37u^(*q;?bB^AHn{9&o#9tjnONPYyxIWa@jg2hYC_@ee9SEeQ0)(vUh(MZ0YP6anCDzWX!Fm=Aj8LgSH<ojR~Q9062_OYWy#RgjXj5ddeaxBZEJ<A6eQ}m{ascs&ep9E5tnF0PS64d@>aN$J4A~Y@5yZcH~C0gB<RAsFE907zbROA=?&6g~HE{bjfYB#XLjB|M!Zd(@|<b%Nbg5W|+5;Fr>4G|fv5tkI@ohmMT)XnYur^p)b6v9^BN+dQ&wHMamuNtqMi6wv7k8*Ej3|9jsBrAuJs7bHhpCF{J^xw{u|G_-o{W`al;LPVJIX9d_Ckp&XPH;O-?y=D<9Fbk6iks-Xwy;q?6E@Aen*Q$5<7mVoBXPyZvT8X^pK=Wh(60hf;Tsq5>I0c7z+HB$swegBKB(PZSzZiC0i5EJ_O?oF42~T|!f$bjoMJHOjktu-+v(nGRwfsZ=@)-P_}s;85@_mE^7GNe!T~7-C>QJ5UuP*M(X;mXTB)nO{jxV1r6oTSxJj87;>VDm!k1a}cvonLT=p7rFVu>G`a={5Gi4^i$0q7QBzPVLEDzdi2y*(p(n&!cpOsKQ5fonrW&=KYNo@+qy;e+3jz#UuP;!ARwW=EQtj_n1GxdH8Af}PYM$yfM1~q2C3n6x0k!UX<sAlgcsMQyl4}@PeuIpf}UPjJ3MTUGexol;OUFy8~A#YK#3;};WmSv7@sj<y;O`|ey#O9?6KaO;DU2_8=rG%9$(mkpOR`V)6V6C=N;#yT^$XBY;8O`RXy-sZf2$E)Fg5ysL``iUoDN)#7Oy?)?r7-LO2n=(tYGkpjtkC`lMKYvTcQ*nSLgT^IG7v`ro|(?X+G9a7JTaq1wO?ch;xv<0{UzeOUU=2Cjh#Qrxnv4;OAk&Yp+E@otMl>A7K)-fOkm#~b6KSnTUO~<wp`=tfrNb-b!$FttFdYXk!81SHy{hiH(cjB(}~^6qo4|~JP~nW<VEfQns`Q%E1{|mnedU(>t?)JNCGE_3wH$WSvhllHRV7xPmpk-jqgHgc+(;UED|iAJNz@%<19$2g6qm8w;bSQ2ZS0>7=0x{*(HQ+ejyaLXLfLH@YWpAMO{Q08_TB+-D)HHB)MY}IP^UT-_cEAd>oUU&^%r8T&7~iEF)C;m7m49)Owoq2ZgPYvji<|#Td(j*rS=YuO})PN?n$tq;-uW*-03<q5y1W{;&9b4;nw@NoNn$1SJPJxu7Tl=wQtJMT=)TEnNhIv)a35Jozgme6}Oz8?Z+KW|J96CZ4*_?$F(y(_dK+O$8ENg|^RhV(udh>~V1PK|<PTm$3$5=Ec(tMsgo7KCc+^Q{1Ro(4nE`iggO0y%XkF4PCmS%Fr0$w^Cng$OIZl5DL>QLA{qBn|B>>V<9=XCF@i3SKt+-3FB<|RKtD*h=vvX-5?kt0mb7i$Pz(a3>)S>SLOnbHhRW;xIlm(!;Taa{}5@f5qCx3n9v0wajRS00(Y+I<7OTaZP_O{_$ZmjEcq9jw7B}m#vTn-^<}2^7|9WH*s51hmTm5%Ijk)rz?fQD#xz9p59<Gy^+VW8$Mv!|XiGWPAik5k5O7A#XwI#DpZO`#1!^nJd;Bh9b82NbY-%c?@@}W)+nA4PlDE7QcV~P_ebPaTY8I`h5+56zY{?123pgz9JUcZTX-k0qrISbTtn-+=21MxrE8*A;<qhJ85YUfEV(#??#*oDW2$a%X-_GpeN(Dk?8xA(OBS8PSP<>w^ZO7!2@_dC%`&gVlNC1OhJ8RgLO}rg-x~-yLYfzq+*UKn{mRQbfuW!&Dh9JwTHq)|p_kibyqX-9xf16K&O$o_L7a6{KBOvonS@h96qZdkFnStr+4+IuH)4YgV2-LH~UArri<s~nJp*Q9~HErFEDdHjZ90%05<fI5zr63kTQw_8Q%rw?R@P*NzU)efZoK6MTGVU#mHWyndF`&q#r}u@@5FY&mtpeoKAb}KtH65HMsX>%7Y~e!wWR&aFY1*M~TSuReFzJcnBJ9qW2tb$KcTw2)KkSrt;l?ZyO{-fZ*L03<_M+0n_#u-d-3Wq5fiDWDGa`nl!$L<6Rk0564P#NrgE_LsJ$f!vT2|1Ko>Igzspv&%>~%Rqv&v`B5L8nxfFy6sJSj&7q3<stGzZ^DrgT?8%bOt-L%zFH9bMV@i#MKq&x)ua#+pLohxQ6{ujmbTautI@l92XxlGua6K>u7MRrr-AQmR+Gz7R-{0pXj!OgniZe{*|7Gu2&3Yk86CT@SV_?Q8j5)XUk$f{XYhnD<~(6zr88921}svSPqABI96^8c;7mwSSf*$9xE0<vMM=DL%r5P-Pf8Y#W2#?k1lcJ8wOk+^>w+kxljUeH|KjD_*{SJ!cTFe)2TGwWSkJk!GjJu@1DK-P;w4g?hkD!r(jI3+SZ@1Rjwa0ozpFOQ!WNkUfHGL>Z=?N0s#4%HT#FaiK_Y2iAgBREyD4k|fbz!iL=lxrTa-I4rN4wjHE};?n5TNFtU<@F1#xshSp7R#bW3YXdm1M;Z@VqQ9{?_t-MDQBLt&mc}pRFHZAPm+)q4<o^j4xBkU9x&kZyh+i(9m{c$XtXE{-u?fN%MH&HehsdL)uhepsbH0DDrFfvCG8XS>d9~<CzaHtdcU1(xNc7V$ex~ckka*a;Q^9S-Ws;Y6Lqiamun1cjpJ*mAGRx^iG3~eHIN^Q36P}IUa>TR|DTaasV)w+2B?Mp&NK1~p&b)g>`b4<;W`V3S+Z`p+RjT1qUYLz-R5_%IC{R))w-94OD|HChGuv2P623erfHG)ba<52)^v~Cive->9PlR6+kRsY;nYa<VLe<}*L~PW-bQ_!(==4*_axsHxrjCOEIZ@1sev%<VEn91_UdIL_6KUrM|ALnLJ(3{0_q-Z8LXW5+Ohn?3wgYJ>;RsJwV%-1dFgnM=6VAw$inH{87k1$u>2_~5mEURde;q+IKawn3P?0pXG(;(5S_NgQrw*uyh{EnLiBq${LD;)O_75@sEC{hO^wR38HoIXVUYtBQO{7M>;vH18y_^rL$|xrgaC9&{L%2URW#igNDSt%nfv%%Hfrid+*#KmDA~r!mcuzFkYL;S+OpQF@MGE3ZR<rN>%Ok$|&n_)iYm>C&=<jlhr2+Cz(34Oc!G}|d%-&X&6IG+8g9l(0eZVlJ4@x3kpf|jeqv(q|y-_N(Q{<eM7YbGps>fs2QW?tO87;4C%?7SrS`1$x*GZ81Lgt!z!}|3`F*8jM&?IaKneP}aQk8g4*1UuYWiZtt3B~waCQd%Uv^m9^&s~b9?5CX!m95z?EVIVu1hVXV_e;EV=~ZJ-KXUqR(_O|{z)d>E27lz$0nAn0-u5Vvc?CdH0-CB%xu92O3?mX$#*tE1NA7!AsY=h18O>kreXdmrNlei*?XrON!A-R8;$)J5_L$-jVa{cn=C+MSQDF$p;{M)U2%lP4W@a*sk5{<Tw<W$ppa3XSc15}5z$1Qm%IUG!MueF$#m_KxgQP+GRVJ_hA7z9B=#U|AQV9U~IET9fr8alZ0O|$y?i^Q;StiB1tedxt=Wf&L#EM;1?!BPB)twcvpavgb!@?BgjP(30G@@n1%e0RwA8l#d<Z<&{+;qcs>*6SJ*8i~$kOANnF$RE`p$3j7J0Pn8p>$)W5V%5rKDfM`G1uWr?X$q}Ct3;w0}6w5?r)(~S<$#FDNMTDl;t6bv)siJ<KQ3pNcmQm7#21rXA{cw5g+Yejp(y4OxMd;7kv^|^lb5H_ZP60oxFJAh?r|H@rJLVla@_#)J$j*RG$w^rnIz<Ct<#TH@OpX@p!HUsPyVs?#MbBD><vH52Phd<+ucIVh|4XtckRk0NL;p#z~X#og;Y+zq51Bthv7=GR6(&-y9<c@cZsUNr+P1iA@ns!}6);BOLQ=*$XI+OOHO)hE!<p*7Fvj2;7dQNSGCY6RW#X$qBA>Ej(1|$_ey~X$d{HVX@A1`Z@!mb1p8ju5$D3Mbho4%+!78N$bSVKwq{zMQGW}2~Q-esdv$(lG^hQ?4~H>eE<Be7Uc?Ljv?Zz&Ysi9C>@zx(P)r^AtSVdFd{u*SrT@L6+^RALx~=`^LObyIK+p83PK#i6guCK$Na&TmL5FM8Jt>zX~!96-AZP0M~4A_^*xxWf{)s=c>^c#f=(m>Zp0%K%0t$bf;OTIQE5ylb>Godd*QL7!?!#WM_rBdmauAOy9s@P-42(E@A~_;)XsxCB&~Xa!h3(ED7J?1ZCjPH_r8jx=R_4AV|^H(OKPY23ocp`waHF9{`z*OQM3s}dS;0xnR4~BG~-lm$4{$`?D4nm?UK$%5;=)afJ-lZ9?O_&iKwNXI4KJ;95{B2eo(NZVAz;p`XQkP!6IOF{hpS>rK2T3x|kVED>MNSdmKi9Cs&;$ce%DpbvB^h;M~G!Q&>dg8DaWd+GqN?eq?2~K!-rKbCn{zSitYA=-2F=97HKuzMBFqMND@Qz_va<-Ympv&Fv6l+31B~Dp>Op6_WYwGgp;X@K+58+@y;pLWMn14+T@@%(vzgAA>`PA&=&#lO=X&8*$QKuLv{uiUl4*LO6h?*uiRcNA75_SHz1ZMAatzlS=seDwZTufiZ^X+<~jFXr`D<6H+uqE*YwCL>rvt_J%F7iy##6q3b|>)-|CiDSEK3xc|{pWYkFCunz!)VQOOL`$P8e6bAq!6eCI@{`fFWxm}>5@f)8M<(s5p$^X%W&=!v@Wyw4W-6p@f^7Fe;0(#DZZymN75Hy2nmy=we)+fVSHF`p3X#>$`JpG&3Hbn2uv3w6ycENi)*HS+#Z;S`)Q%(!xL}fg&c(XZ}a0<y++m$k*W}Xd!bdL*+5X+QStwg<4a$;SNJJjFZwMRvn2JDyG>bfHOBfRtF12CShh74~JW4U&^xa!UNoaMEQY*}*gc-09gW29&L7v%^(-H|+tVF=M)qOVRPMf8o+D;W(&y-MxOJxW#mcwsCeRJ`VK>_dYk#C`Y#ct7|46~gf%cxzTEc?nTrFqrU5_1}=K<kMU!WMN{h<TCu6^!I)co)cGFY~sq_xsl`cR`{29w9N=WQv_&>j(L)g)khkdh@$TkU|G;|`rUmDr^}MnS)ohyJHl3^v~su-nVz?U4g`B-dByk^VP6k|^dQf0877UOrImbBp_%smMtQF20XDjde?_@A`N_boOk@D{g_@LWb(iw{Kf}iw5c>S<(%4r=aijy=3Gg)_87htJ91qGw9mo1SbUFps-jJbwO6rC!FROOH5Z~=!glc2XqzING7>j5bvWb_vio>2MNdL0w0~j$W3qa;C<=S0a>d>j)E9dj_)qJA%91F)WK<bbpkqVF5E(gHETI%xEu=ouSErKbW!64bhDt&0r7+~gF8{#GXFUwi~F>o?~E<hMoSdV@SdY?M+Kpp?to8Xyr;hEh_Ub~_3x>tf=))B}}t^~2S(1XqXeE+!ON-=g=+7Lmd-n+?4==KD|heF;}KE@cHznRALXewu%ElP^~CI>o}&!<s&nXxf9nWvF;WOss=T1rlg2hMwehZPZ-T29Set2>gsodwzX2H1A5gIY9)CBPx(^!r4znxl)ZC#*GnzUkSake9^O;3DpCK{)Lg({xT^wIv&bOgF-KWAjocK$hzpL(XSDCb@e<Dsc%g7vI0nd9Sz*^nMkNNZ!EHK^DL%Y&>bZtBfZL9FEgdF<PY1wc_C_J%Z-u=F|`U7^vImh1@(?h}fls<j@6Yk}R6WF2iOWY;@6pb~mnYgr?15kc%wH&sm<n96=U)4H*9c@S_49i!ffbnR;9RG`v3~Jvi;m_y=3tfYZi}ZFDVbEW~hYF;*B2{`AT8m2KM%2m+40tz}aWMr3w-{7Qab<)nG;B(2PVCPY%$O_DB3{dNceS`u6ina;hI$~PnXSe2)hxak8!NXR{r#_W0Gq%eRLyg9&kb12d4A%=_w*{`oGrc)@<H<p#n17}d80kgRY;mDToe2Ttg{)riybe1(InqsDY##ijZ#MG<HOq!#F`_E_`F10|uwwy-rAxAY3#(KpZ=N6b6#SdtAL<Hu%oP1K6uk7#=khaVv8RF4y-~vq##c0G*R|cGH1wUAPTI8o3XKB$_C-SPAcKrdvV*SoW2Y3~rmbd^vZ6ZDtn5FCu*w`V!9T#fZcUj!Vw&<LR+Zb7;rjm&xs5(?n)RwB4JM6Lz`MV=bl4T+EsHl}g1k^oTW@22jIjWpkXma<Y3cY|IC2pi*!nRyW>AIYs-R!8JN+J8Sy@olS*xCtVu)%#~Cw}FiHK+I$3yj=!KsbJ+0|IDb6j*D&KdQNebf!ER6*2;*3%*(tk{`s52aYM(IWj5I2!LiJs8349lE;4<lq7}2aP|vq*eo9JNTupZJ<Z98lFCBRhJ{!UCDkJP-x1<!5?z~+IEDWd<r8U|*g|aeg%DdqqU5qz)U6;9QLU}#KK+*ZA$p`3mKM<gVB%oH;<(u^AK&HB2PLA-e;B@ZHB`PHk#Jc_*+d}GvKtBB@>t*xvFDEgC}&~bi|=3pL7Q=rL?$ERQ~=c<g+qtNeZB=#5G*3&+P-2fcfi*1dGHo0?>MVJXCY)4<RxAHcG65We!!>4dZ0m>7>@EFN;W`nu_($1w2ooU6g7F&`Yefqm>JDG$52Hi=k=`LS}c24+M^*EqL3tI2L<bR-_G_<?Ne^psN7jt(@RXBgiJTLottv4Hqj^nVyCHP)xoV#BGMDISzl^f?NH)Z3sI5|C1rQX(FjBnz7sU9&ag>9)~ZRsDMTO0A_#L9YnV2qQsFUtthW73EZ^cWGSn=2&bW;&e!_$BxBCe}d|h^hisabf*^r5$4J7-~fs$MdKA6WC54e$$WDM@bCyUrqrvs|M2V5$7;G-FEpbobkcT~9YDzXTkUaJ^b1aV(WrKo>TCSpX}5Hg?=s*|E6DjvISX3}$GK}qAd_dD#o;?UpcE3`3xxn|4jpy5OMC&FZDhL`G@;S6Sv(Z$w<!^FsaBp&*Z7t!eCp~YJfR_(RO>mhP;&6H4YckapX>RI2_vq7F?X*mHDYMg)|ojkQdFi+Oyw7@eZdT<`m10Pmyo-00$l^p!<MOL}uYZ{!28xD>=lU8I*`v!Bq2SN*6{vyhs#{u=_rQuwip@Uk9H&00R+Tf-TC7GmGTHG|~K$3r1_S6g4Ij60KeQtT0n6~PWWGK}u$stx27<S%=_Lre5-8^Ms5&8g3_CJNAEP`d;ty9H8X<qJBIdU%a2R2p0ZO1$(q1*CS`qIG|FKZ!+B??&p`<6GPdH_`}5OlFiA{T=o=lmke*v|4_7Is{vPlUJ_JO*SLp_*jCmArW)1Ew+MuZ^AHA)Oj#4?MlcNF0{zl^sO`UFja!=~=t{mt{h|Sxw7khU<JVKx_u)VZlAPSU@%S@D(q>mkKYyIZ4;PQ%D!-G?5g6Lb?4eZxliu>q|D}6azp$>unRIR&S099eD5{nYCpjuu2!I)`KK80~EzoP#Y8qJ<Uc_df<6Q7PRX!R{;j4e9dGP{3%IMaS?1*Kui=;bXUKEE~iU;8Ka|EoY!~_Cz=b~zYD5*p;aDakcoTXx%<IP+Bq#>P)wC{|LhFO_kTpVJELYjttM4D00TU99<Z8kA~>gLyb6gg<d1k+w%fq$^xTlq|K95gxX%P>!;=`=`aQpF(A_L3-Updhpg}r_nmsAAp!z<13#Wv?hWSt^rOY<*I}^=St}1aYnU$^aC>ochisE0&NhT{NHXJbXu8d2RsnlhWtv9njR2r6F6Uene#+L#@C{cuM8U%hZFnkI7NQqdULOZx=C^@w7BO+cWuAMX=?9wVw7PM=sho?|%I9Mg9r1@2ao0yIF9+en7t_Rzgz6G#m3Szc33&1y{$6GuUwBiY+DzJYT%GRarsBI>)E!VjBdfm$_J=GZMo5KiJUJs@=;2(y3Spw$H>0LirydKWoxya7sH)VR6;Nz4PHA^3IL+28~W$@a4Uw=%%AuKV4$d32aRwlPxC%Xi>3x}@zcx|S!G&i8XDSisxx4STUXAiq{5k=`%+Wt`ycVPJknz)1n|2PjSi5B#i4PX1hc?vfJ#(Ny-EqE8T0rL2a^G~aBgTZU0sV-y~g{HnO6Q>}GfQ7z_Xrd$7T^E{G=IJe`O>RX!(g_ugy5%>5m_3(jeYzkpv8WOp;rx{D7APB4P-!N}sV^fECRaM8!clEwjXna!9r#zy*HCzb$5!lwDKmsHk{RXs1<{&xb{et3b=5>k-10g^H~{|+SYlF`atMl!*byGo9eRhTXQH)H&i$cH?Z9l@N^JNqosp*c5vU3qLKQ4U-YjN9yuA>~Ne&qf5cQ@C00N_CZhFZM(V8fyIn99A_hlE?G+F=H1QYy=9BRe-LJK=3_DGZ8pD{k|`2i9X2$=IwD2XYQ@TG>UjJ}|%^xM`9M@`dzP=j=E94><~q;%c%um@K22*X!cpy=a&rC%IQ0r2TrF{9cOG3hod@=Z5dvT_ceE(K44ye_79!^Wa(tsNZi<VvF1`jv*4P>?b~7*1D@`vHomI}Xzmw#&Rv1~rKwFf&HjneQS2d0$B7{^5jtv_<|^A(GX|ga9QW{4@V-N+qKchUoO@B<u3vbAq|((qI{<UyC?Piq<ODa*m-h@-zb&L6k9Oa(xe}VA{w=e+n=Jn`O8;3%_$%q<OVK2elZnOVu@=SqvNFJ-^u*20^?=e__Ips4L5M?W3KCS=2cPC@np2eZszlE^v@NQ4a<hPttPx*T;_fYaET{t$cK>`xOZbYJu%i=*qT(__&OQ!m;b5tTpJN!~#Be#laf12ms!qx4J%?G+hk}U}8_;PFO%Y(Vx?ky;N^ZygE}u<o7pqM-njg1Hs+P%@(`?b&y1@33I}}uS>&sZHg08wca~tYOV%c8`7!*YTlAs+8>diljHv>jH@hZ^_8K^R7c_$MIj01n(d!!BaTfEqIr_NpCr)Kh$~=3*{wE_5m%Y)WZ1_v@owdEGJ$V!f;KN$w~ZFMnRY$z4igVCk(2Nc<|=~N&`ejtp>hG=i||n#oFcxj^$mUvOIJvi0`at!oj)milYH%T_qEQi?Dq?sZHd{t{aWeBFR`j&huxDq_Pp*l`alwyv}3D!6p^cI<088WA=HC`xooupC7jn&?H17PT|s59J{qKgHaY$JMRKA*TenFzpi=X*-xZ|=m~uPk73%rf!ysWxQ9EZ$n#=!C?$SQ~uuneg>+c#yEYU4oTEJ@_;o!28XFAOuHvBX1H=chBHD<BdanXASoO;@b)Qn~+glhroRB{N+BU5m%Mv~~226g^$*1$u&WGJ0%UITQHN=n58-Sx@LT`MRHlmpGPeC;xb(*>A!?teHrcZeqfXRgOGg2EEv$v4C#Dy)QZ8e8H!m3L-MDs~F#Y0fyGly{k6rg7u=ouz7onn^lC@*XNbJgdL&*gN$;!FxWf3MDQ87jPwI9#h#{vDB7K1}~tYw;e_Kq@nmV%bHY4U31+wB;D3Cs>_N8n0rWHAt`sGqshBmsP;@gV=Ln_9_`u;;7^G<6jOpov3`)R1d}Cl`5GVyi`3`BCKr<vPINKrG)i);q?UCRZ+L1G3g}Fihdb0x7PB6qsDDb22`oqzPm^>HcvMuQS*!6Gd?K;|<rq{Wcq`1A8u=E?7sJ-r=GQR>bdoN5o|}d3JtHGCnJ``=Ab}Z-X&BD2K=l38BgLx64oL2S;ftT#l6j?PaPxd&YGouKoY0`$*LE&*tJ(Y)KR7UuHYc@Q3ub~Ke2vKl$VxWj;LU6d|FWm@X-}i}xmpFK@@b2bx(*)&^^~eE;fN}GLWg($IanPeZA0oEEI|p=Nl6_N-VskYCvej!=+lE4*F9^2nnh^YYzNagNmwER<tdR62~i$ziIVAoCK66MWMX+F$s1sA|K)Ke0stUOdK*|7Jax$KbYqm*0c?FQ^EUgvmQ4sx9H;gb!>v;Oz2$9^o8P9qaV8Q8oy7mvR$#?e(~L=1-G4;lZ#5-fxv(XmLs>p(Es_S-gsedn=xPeE7#2hnwK3lbn9>vj1en^kHNpasL|u{xpYkFMt^gevxR$&@WMK|L$0qoD-$ju0_DuA_G@0AffGxSJF&MJ4i0RuyOql>m(R_-5%f2Q72P0Qn{(9Irg<aoZ>W8nmUMsgsXjLR}rLt?*v;&1Qyk-K!uPzoG@kVi7a}~Y!EY2;1fF3I}7_}@TxOAN4fbp3B7@4Ixj4{W`={x{U33t&r>=-JpS;$K@WSO(~x}59D<rEDl%qTXbCM;z12B*jjvF(O(O);S3v$=tRE9Nc1X{rJtsE#|J6GOI%!pp1t)k`{lBzR(!6yCrBur~KUZ#E*`IVA1l*R_xZLBpw`ck`yu?$jA}zPE^FJ=qWZ2G5~S1p67t-ss2O{43nv4Hv#wc3Hn%8o-eF!<&TTGq9wypla+~NB-8IT{v+{lGL~hJJ5(h;LKX;U@%;x09ZWK!Bco#>(=@J8={!KjhTyiqv0cJd`yOz96UH{p64s#Jz1)G)C?X!AU`Vq+!r!Muc~YE{DaW8eC;v*i6tn@8}q9Suc;i)uvTNuaB;!(Rzjn?dCYU6zgXkzqf2k(dPp~<hQnl3XbAr4{5jQrd;qAET;BTj)n6z_T7UI$5+tnmpx!=ch4)w+U%M4U4-gInWF#=+0>mxB86QmgwG#qjSHOG?E2IX^$^E_TuB2h_0u}dEWw_iK|IA>lJ1c?6T@{Oq3sn-)@c1eQM+r{{uYO&fp<NL}-GqUdapjXdhsJDC+@`{L3mzi}#HN&kXXhf3_$IFUlceTlh{}v)UhjL|CUl(LokWDb=`fO6Aozpw(d)?IP%o!Byb2$n;5pm*{cyCHmtdm8cv&DbofsrJw*!Hsm++@y2=N*ls``UpP3{NFM%e9K3*kk*$l%Y~sa$>$@QGy*3je+OQ)jir66nmZ+bbEc@wd}K(V>&A6_|RuIL(`g@EHgQC)a>_zL2><vgd?9qVrGzfeOTM+b~qR&u0#U%^-~?pEtAWHh-BaBZi$^7%;VkOiEIGJ-Ow*a#=CXY_>Lq!Ox^eFiMU=u!z$X$%L6S7g(3*#gc&)e;lK$?AFhXr`lg2x5)>lU<LDT+5#TxAakOsToVX9<PPDT>FF)8OdL$%0$Q^576P-bhN_t6rz)bh;M-YM9@k2v%Kf?(X!3!qs;cxrmjzE+5!Ap-#`HUrCJ{qkvZy6K3!}>c$i_*f&3+;?4A@l!-hp)Yg_j0GdJ_#Xh)bC(8O6DkvNACQiy1C+wS1RbG1BdF6lWDy(@YYD4C`u(Z#bG+pL6moPIuU7FH5_m5W@{NhFH7vowaTs9tRS+opvq7Pw%$pKPU4mYDqc_WhXR1dvW)wtOpbmIX<CfrzZ$nPsD6g9j@Lc@_;|0Yn}#pMs!#YACNIZctTQ=ipr9s^MX`!mY^o?o-24#k}hfbFdm9VDbtj!n=Ni5(Crkx&!&NotrM$PY{E@#MO>v#rnx3DBq`NFW_9q5F17TpO!GTod0qIM(i;hOVvfDtGEui*a{_hq1-P*UvAyhoVn{ai>A^G=3eyVV-O0>{RV>R15Mac4(LkFJLyUW`L#lj%Y4p+_aeFm)0Fo1U1vI@7a0BtTHyGDemt@TWhy<Eq4H^M1Of**Rca9LMztK9P3f3^f=G#s!-St0FW7dRp$25E9Syz5W+G~c;2rY%VTB7}7Vn;MuhPD;6v0Z5r3$A+2qy~{$lw+=bQL_KXIKvpuWXlo&mnS8Bg5#u3WX;EBqv62RI{Wo<n5u~k9LQJ%9aOck4}{ZM)gHha59#&0(vpyP4ik!e$CrtMqG|3~Am{ymKC~$_Eg0o_av9Ocf4G*&B6+N>E#bIjaiB*9;zhQZ5*Ok+x0z@FZ)G46ET1?%l<S%sG^CDT&fy=A)cAP(BkQES%`p{4U>iS0j2ie{{IdZ<q0n(ZiXqzKxgRNtx*zE0{k-7w<4-tmZQx^C>!)%eWBp9fKwAG9s=j$Agd$U9e6MmzX_DPNiWHq?%VhfqJb@^CvrY-m$$Q`cIkLEA8h|LF@SfHH7|#E+)lEx*vTQLJ3qI({WKiF7`V?1}JUi3)EoVGkzPJa&J!+@m7i2w5G=s*t=d~{EyyFi{@24>Q9UUh1ofARRwNfC)7$axa0mcXdsE-J9D>i_LNBegJHMYDt(_2mQ=`Oq-xtplQP(*e`kgGr$ER;Jn1E;e+NEU(tCAu_~Cg$fx<ZF_!nFc%Pg~(nF+5>M>oN-3|E^gm~jcn!qMaFqWWM?N-eu^o#Lb{1w!=wT9D3g-$v#nll!WSDf*7;~>8MQXAHlWfc{M3MYiy*rq{La*nxxZ71GThbB7p7!AV$mw;#0>E_G2&>${w`WvuDSqy(o%%smHj{@_tM%AHY&^Oi;)8ssXDu&jD#t*+$U1s%y}b`6RN)Tx^}dQl;sAwC-;P2yLe;7^~<oUaNK@+bP`~$iLw<+e?U25CyrX1j^b|DjW&bq`hrbddYN7ROz!+<21KFkRYq=5>4C!2RTvPYG~oRwPfyK~6*}ZX)rnM+6IHWfFLll^F|gUxl@k%>X($<8+4?#L<uK{G8<rx?u1V<;=@pb|4gqsVH|mC-FccJIEHWYrvdd+i8$mq~w7-)hJ*2g>Qw3tY%M;R!z>X%i(`aH$gaBPtNYu!-M%bcDM(>igL4m0FIK`xzl2zhI(IRSWQYv_>6@fO9E~2m+oPeRwH0A>l1%*mZ)uto0{e8wG+1Oe)GhgH6Y1Oi6T6b)@H3!)eyga>u2r0#C(TR_$R7@OG0`N<O>*Db0qo7|(K~_C%#jpPoTg$Oy;$rzJ#I<05;+Ky=5MSpe9rRm~S&s1>nIw>#DB(&!a{r66!C!6op{qJZhQ_9Z0At~Wubw!F{L>1jBeQ`!hnrJ_OG*@$Z1d2Xt3<^F#$6{G25zMNTRsReIz5RJD!VG{Qk^y9e^noitQ^2%gcEj_fC`40J3Uu6Tj!eFfh^0{1$%z(;<ygJ_m?$z-sM7xn8bU=b2L*Ec4MkM?;Iq)mcpjv>l>~*$76YCkv%;DQ?d(+?UID%0BfZ)bYR(|{Em6c@OOn!gb-h7D(u#Fideb>`-7N!Keimg?E@uO{3a0JO>Div+Z&<WQ{Zl!8}-_K%~tf5z>*}fX|xtjMvAtK+5g{}DmAtFUTXY(b)H=Ao%4jFxV}Qo!@fj89jR<@fFeEr3g#4fw`b3R=D_>72HU0L%N2n?xs(*we=Z0+a07IRW_Pkw?~VdN*GB*`*6Iw_9VTFoVlLPY9J$uw6s5b~ER{CB$e`;NAzx!;LGB<oWD3T6Oc@$UmK54brLwh)I1UJ=$zZ=%N<sv20nk}oFjnr0jj!}GA<t&wcgkO@jtz5}8#o#`la6XidV;8CB;z%b=z+;2BPdI!OgrMOxBZcI4re?yCzzQ=aBZIyArSDc+=ax($~OIbgMGP#0ypw$;o4fkbg;0Nz1!QI@g?New03HN5K=*FN_YDj)c+yVT@Z_t8u@c{BK(SMG?g7fx%~c`eL4iV8tl%Xl$Nm7(1dK|7GHQhM6kj*TDix9GGQX@aw@ZRW@Ebt-iU9M?X~T(BmXyg1hx-&IF=NX%@9?Fx?1d`R?Be0KpC&$5014N)E7^Xh9%kKR>#UVtrSc(aG2r(K!aLSCNLw`-UoNQL};;-TzHbd1hWyA-Sl1Jlx~(rP1)13lDTBzRxtT|Ze<U@7S{2xG<)-Ge(V7aFl{!n(@$+3@gAMvk(XA~E`H^2my!6;vCZ>SLau>{!gWRu&sCW}CH#Dd?IEHf7^J#XrXjzVGht5}rvRxi$bsb>t@7#JVRqL?LB^oADNIT1oAFK0)(pGIZD@{y<_Ae5Xu=P7(IY(sw)TQnzqsLm`dNohOLaujTW-5O7Ld6AOYI2^r_I&sJDfak8*ONb(v9GaX(!=Aiy<2P!q|P&J-!QElSUl{@zd-GpVzr$a9)nGAP+b7N%XhyoY?ixU5aBZ(Kk4zc;G4nO@>00a#O!Bv?perM3y-AfWZ$V4W@+FCJ`FYyeiccd#p%u?~FOv+69R?yj11p>7Hum+m9etcZO?Z1PPW1Zl5&gLu5BejljAyum0|EEYcm7iQR_GTqJYTASxF#lbRPaWE;~5!k6DV7xXzmHM^$y3&|hvUS1T<OoJ`b{o|s5B`l2P6I3LBZSs;$YqqOCVqw^)P(2j~uoG7_r;l8-Gekb5i?dx7Oa(9nzp3d5*Z%|%Ad@w?>n?9Xi-I6~p~*MTo;fkF?}N~W#<oEH`0e<p)3{{*y^y0LL&AuzHk^~Hjh!}j8LgN=uut%Z>8OIN>y0U6BGAS+<AIug?J!R?m5Xp^s|<(dij)C^`HJ^S?Hd{JOT)=3^A~-+bp)9(`40y!2%|eWUVL{-mwtxn;GkNDFkN5IF`)9v&QLk>fY-0RHJ(-iveW}$d5dtY?`ky$C@|++_@|d9-$(n60_5jx#_wHP@q{8ctvux34<l~aXkM0rPJ>5SvaYkvcgTDkDCwRo^E&t~W-9r<Ap|+P%9l8Ww*H3+Ob~5>gxAP#?J$5OL!yZlIx@q(Pt!_h=Q+PrnD!+|inb}j^qiuFz!FQE^PIf6Fnc*diGyktFNN2FX<(T!B83lEtpC%km4Uzr_nu#h=XTI$Liw$sWPD3H7eCF0D@H3_zVARBuZw6uYw&~=8jkUEQihr0arY;7;~$7T1<gk`V_g}I?(Pwb`V68}9MF5TyZ~gyPWO)@o;ezFU2FFs)s8|(sNveBzo3`JS<ei<>SIX>#M=;B#EdigS@S8WL-UN(=c6Wtd70_HoihY3NQL8rdkIhgV;E!jhmI+<79n7V8({-0mJjheOXiIAuQKcF0VypBYu<|gu6|uY)eq~<!|OE<87i##c!Q|+2&Xu}*0zvEStrmaZlB*%CQQ(@5v8Vg2nSs&PJBo$v2okidq=g%u2mAJsOirGQmn%(jSvsLJ>BKGf)I<-uSo|}#Te$<pTCm8ZIs0`Y#xGe^%l+Y#YvdmfD9Ggt5q!Y4PsBDx*DWw&$+nZRlLf<2d0sl^;tT9)LIw3XQEDDjY+#tbxB<*orgTg)g2iE_d9rx99qw7Lc77*V%6wM#TYC~X84-!?7gW@ZfVa+26nAY=JU>xecwTgb@-T#n`_7r@5T&a?ZZ!_??amb8<)0y#t2jF`fo|FS`D#@Tn>d<i`pRmUq2bXM4ShH(fE1silezdfG+eugXuZm)i-$d(gJkf&{VwYZT-8*d)of=4WYQe-OpW8X#-4H&eXI0;0D5G(+n`4N^J-dznf`x-+ZO$@g#Qy8k-<sN2}J8TX`=~%b5T4tTfDBEpM`(O#}V)<k<vLER+L>wV}(==j;YjM%dN-`-}V<-@0o>Z!hD&C+(yiSeV~W14WJvVZw1Ky~6s^ejv7M5p!b>R*~BzKwXeSjIe_T_YAN7LDVuM%Q9~kahZ8kU^#*-bMTY+&T|v9qf0P~>H-{3_NCIy1Cq0KUn@w=8%nvzmAjn-QnHhBQC@Qm2!QEGr-znSX6ETpNr8C-_IQzYjmXxu$m0Vvk0q%D$ycg-sV1_XZ77|fr=tP?%YQCYxYR$hlSq}L&_DvxN(!s3sJ9$i@{RSJ^(Vdxaja{?l5Y&*96l$?xf6w=<p7D+YADX%Z$(WPhe{y^<W90((SA0OgZB0D?2kv1HTM6EvJ?it9l;%g${$iH6{+I7(7T6mHc)|CM5GW%bBvG)XV8#`pkp0l!C=8RBj7n5wi^;!!^nPdsxz*G!gr4MU|~&^DPGYW=c*hW?3TG9^{qn&8k}Wb0!*;gu<RYt{-_-336EvY74HrZ-#l}$iF99_jj7K;IgPl^Vvo<nA92VLN0i_#BkX9$&JZ47iS50X9!rw(GK)wS6vc^X=PxR_TUaCgefFurkQ@&_K*{T5^`nCJ)C28-Cehxv8&9x6%l|<U+OAJ@!RJ_-*qd*_!ZozW#}Tx7X>Epwz#*|{3CI+;JR)Kzz%O_b+^_d*W(g(Fk(1-Fa?+A?po;mZBH^0u3MtBr$H&FK0VKl&n&5>{MIcFt(*Xbs05$`hK!^oO1O+IOqQD#QkDx}d=R9jVBZGM1Z^x>fxQ)nAS{aFm%`tsmCYe%7De}vm_Llw7YzP2L!C_ei=>*;cPF>}q*xDG3V>Y#m)oRrGJ+;j<fqs$F2Fg{SHqXPKi!B$;h1#BZvQ!v#BBrQxWz*Fd*~$OgEmJmb73Pj$%-mhYqWmxEN`%YGRM{69aTm9^zf?pzO8LKH>tbJx8*;99)8r}__kQth%k56nfuI5e9o)PnT}~$L9FP~Ary?T<BD&Tm^LqI*Z%ftYEN-)PXRqeA*mvXZCNHP2Qh&CpqSIyFw6!ndD)xeuLj%kM2M?1)$2=u3$JnrGZmugbZsm>J8TB>Q7jyrW#qyU*9?1{tIr7N#O1)7=bu17=g$CJATq!(2%DGW-pE&msV__FCIujt&27jI^iD$~G=ZRFYMyUso=`-o|>b2$ag3zt%HsMJm#U6yjGvQfE8Z03m3bVw#oTPb_QE{ls2Tl8;nBY_ROn9mlv?uD$q&W5@g@O;Fcq*l*gKq<an2>2Ck$6zALi9M$mvZETj6obgJrF1%NhY0S$gzO|A5I>GQW6r9^q`~%AMkNdBoBxR6dMzmNifk(dE489C`%8Zp|E2e%J;jZ>_EEMB1|(=dYUit^`JsRB&uU4ug_c9;E0}L;wiv*6b_$jJswVi;TN4EW0+V&c4+)mR2YFk00%sv0r&s}z=QzKNow*ypp=rLC{hojW<R`4#j{*gA*KfyM2S;W-{grjDnw#2h|a_ji4PIWdy<Uh;S+fe8{`S3q>T;sAXM;p8y-w3OZWhYg+{^}K#9VP2XZ(n9!G}r9w+(;`S=PFI2q(rphl8l;&CS41~)6g#8XP6=kbTVjk7+DdQgm&(hFka*>q_``lT9=De8eIeLR#-hm|$TNFGX|kNxYerZT6q<+p1+)dwLJVLTR()I-^)kZvd{V$4B=ECrN1ij3MS|F1fYIyv)oZCLu&uJV0kz6~GEco&;BQ^)U(HJ3G+vhI5!&)X2fTqY&NTV}T1{uIHC@V)l{ZAcszq-f(IB;<i(_300f!r>0}dYEE;NQqTJ<RCaEFM0}x#1Sb@)ewio82Ug9s%@$3f`C-I1zl(-1!^fFWaroiC9y@e3KT<|Xrs|V_4PnePFlf*#YP0~dHtUAE5K0C$c8oH(7<4^ne>E{5o9!NDoJq6K*!4oha^IFWCw>sf*cNq!xjQKa){7en79Yg!N5@g)l;!iDn~>{J|rltkB>>lhsZ=#Y$g^g6hoD&^Dsjv^B_bjF}DTvK9Llu#@O4apsZ^CV=gzW^hA@5dJw7tpHht;2;Hcda2`{-niqz`K(*PG=y*0b@aaIkbSbw5@<1|*7==!Sr)?#Lqw^*m$w>1r%|^-UN>rLFABF(~DjNhok%}k5#H7OzHPN9XX9EpJ9N6$SY`_Pp$H9T2gN8xAD4(P_YEb0)Ak<S?@kk=jco7pSCXJ4(cq#^<GL!@pZz4ehQ3P4LBmxEn@>N(U#0M;|BT11Y%0@<so>OP2ltRgwH+?Dkr>MZq#RUW$5Ns|y3@8=gi7<<!IuLdsb?uJ=x>OSE3j(Gp)E<f?mWWXVNsq%~14Rl+5vGJ1NhLf_U#bUsD3HQotqIQaz{SCdf*zK?C=8<FMUcUYhZ{wqLBSv<c^-;_X)Mm;P^7ZR%=J1?8c9S4iDU#d7@K&!2}Ppv7)gkYiVnuZ(5S$YlCi*w$0{&083_anbQokZ!zx~8kY(^?1+t2fObZLl)WF9k*u={TYcMilZ^OEHI1sZ~90}(ckvQN8I#?=X6nH8gM}-j_c_I|g!g~f#A=&U+yVK=&D&=RQ*vBf~dN??mX#lN~3i+)YOUV3}&t09;@i8C<ZKP)bqcL|c`n!C)cZ|8$@2MTK?|N=(W51ip-C08BE}@O2m#Vkug*bZPN+5_~qB5w_M|mS6-t8=(9VSQ)>~+@4z#(}P6A%hHPlBLGiNlE=heDxHiie#}g<6bESXJ4p<nBb6Fp1I?Nfa_ua;U)Aq$#br6BmdMt|fQtw(RyCFfc7Z2@%V3Qv>w{D(RhW{3dddDn*;vj^{zD=FFin@+!Pex6^FNxU!XHZc{bGZUvl%kBXi25ZR5&eI-+ga_>e_nwrH14X~r*O;8*VKL<KG-h>H<LpJu@R=Yj_lBfh7*YD_PDA)1ocd!**JiPi?19mPrcBT^8syB-D@@=RYIn>NnUaGi}F>54j=&?!{uZMRX)$#jLp+C2^bS2BpmAsrT5U5qxL-ZT<a)vr#fxa?Q#)ejznPa0rh=%T==AhIdu^LpvqYNRTs#XK4222f@$z(E$orIG!q;2l?-IgKcvaPldMzpKz8x#_~O9=|7kq~59cuyjMBte9X2t*#GE*?A});sCCu8oh4kqT#nBF=}-NJbPYqS+3V0TCmKfhbEF3(}JylDdcz<Y6Gn!V^gsOr;A5jwm3K4oJp(8Z<n38<1k;LN$<JLNX$vIxf`PBP@6o8655z5#c~%vkI_a(&;E|{nP~r6ZopBK-py8$n)?(#n_wbMocq59t;WDXg*Y%Hv=FWHW$p_$5Ky+ff3(qo%*ex-2VBKb6u+@Q~qb@JlQJyez*Cr%2;Z1*;*O9^yK~Qe#aU&zW2WKf3~c<n#<puadUN<>b~ti({<YZo2=P8=Faoqm35<TYg^`a_x#${F>a2vRbFi@mEAdOy8Ex$-2T7o*KOWB+b=U`$N0H<^6IN^Dr=5;x2w8uT~(Kxxw+5n-Iv+&@29$I>a)7DvTnZV+^m(kUbgOj*|t|yroZ~#x$K&A&ad0nb-g9$Iy=Yyt4;k^Gc)y*U)6P8pS8DM=GL1<#s&-=l1ak)yv|yt1eL=!H|Aumsppf3q$DMHFF|H0jSO~Bp{2C{v)1QM#;vn}!-I$oj7|g_3mPn#O+^98a}{UdOS0R4PlC!rB7z5%&SPP=plGR%r^14+y!e7A@yqj3$k;TnAOeF13?dMKxlEQRVo_)ynOY_$0@KZ0XOKbzwG*|^m_txl4*?HC=`uy$$k#)Pv47x69tEB!fR2LzP&p{eXTHdur33~vLx5kJK(I%V&_<M=1q-T!s~Zpxq=&s{L$UWZG|biqQyIxx5Z>f5yinoNDcM(<%w2VfatQ~%&!tK+6luj1eNq&21p{~&I=m*>d8Ls)^FfoMX(??e+;|nw2tHKMKaX`7;D(01caLBKm%Unjw^o+66J|9Z<_hN0sC3slyQVN3liA11k6xCmv9_))m9hSNpz|F@l(D*OqxFnj&ep$a>vB$2dtIv3XJu?>%f(_*cf~68L26{K^8J^_{gY0W>Dygft*W&0-?^+3RhclnGM6vvn(3grfCNmy*>rKhz{FtUpbIUol+I!DzAp~sB41wJQnfZ&S|!&6InXmFCuThCayU=a?JAqv7`x?GQSm$5+RV(=Exj$xmC8#uQSWQ6ZJ%H9K=s%#K0FVq&tuhfv91n3I3L}-`D*Lmv085Y7*KXges9aH*~FLDZJ%3u#nidmyZu-A;-4GU+1RzVYq=NAZ6c>>)5hFAKDP%Wo3g4Zek{1HRJHg-R@qM92Dg*@T)LV0;7~txNr)E6*?8MIxwUpTx8+DPTB5;szd?C^wwBa=nQ`k%w-~yt!H40w*e!Qqh;m_A7!*nn<&z``AV`qS@vGL}rhU%7aC&>=Yn;qUd78<~Kp~l@IZ-14IhGWCPz*DpPQ^}tXPQpm&1AlxdpB_vf3Av{1@@g3>iPQ>N-$A?iGzuR1~8M01P7#O-j9MgCqy2_$jehzH6nSZ#b|`CYfIhUcb$|u1Lh;1G3$#>qu1ngs1P!#?C!*s@Kt4PNQv)&`AE^l^Hk}B2HDeocp=H0NQwys4_<=zFm7@Go|r$v*|*00D-jk8PptBjYnaz5T~?TH#HvqiYUgZX3}d=of(h1^(hwm`DHBP1*WUS4Pe(beT&DeWiJ9Jl%@i5mMcb_EH)_6;^P!HU9Hrp)>eRKXs@ROpT0>m?DxDm_!R>=mmk$f#j;>yvQ^#6UwzTHSm?zqBUv(GrH#4Ugav)w*wl-Z>*#55P#n)BC-FBnc<x00QYh_te#;|4cJAn&9N<9oMq|rW)Qg(`5%4(V}Sln9YcVT(jNijRM<JGL3kt<N!OdlxGhCOqor5m&)UprADQ*-mlx$@4^m&f$97k5)vFwFg(x(L@SjZLnylf^NU`{b4*8jEQ6TygH(G*vM6*Gikb(M9y2W840^&l!0yx>de#%{6YuXVvt(HM(%lm)5zulwS9rUA^^RpavOdr{r9!`mc;caKq(7<^JN@YN&*KXf|pUTjH0mL(xFE2C4T8wbsZ!y9>ADW_RsdYgPUQmIe$WFcB;a7+?@#!eAgofB*p_!NNcS1PBWrEU+j*0t!qf6J`Q~1r`X?0uCHh8aOam5W#^6lLZ<um`n^NOejoXAOXTe!7?p)0HFXF3xnw*0U;291`Z7%IB-yDz%pR~vm96^0dSZm3?fXX2}T0DUhLYxx-)ZYX1>1MVYf$kW9Qor+GIZFw&#4$e(vV{pqRUAEpcX~(xjXE`{1W9v6k71tJzw6<#K!7<Swc%rDiYd%`*B;ZmqlPTRS=)vbVTS?7)^99ewq@zO~9LYpyYL%~Z%qtPf;yb8C=ifF?>YhSk(DRQCPdNg1`BnE5xg@V9z0i1XT6CTFs5nyfWiP>%3No>~P{ahw&;XXRd9dl74{DUnbixBk!ys585i46FbfD5D7?bKMS8$IfJKsMI#|s`{%34lXg0(5>r-Fj^^no`ngG#Y9{(73Tz}9c8_~i`&BN-PM-vV(8jyM{H}pI$<ix*>+K2Fj90TM!b2b4iL=DO%Zg=B2&Sd?&i*4^Ad4UOFv&WpMgmP5acVy*>PTR-)#QLl2pKnQnN|vIEo$fE)3_2y1_C^X|*AmI=0C_St@MNC>vAZ3ty5kZ%<Xo82xGa;DHUKF$4%}u-ljPv_*V`v`~i=wOt*R5Py4H&+ls7OxK>B-r8luR5&vgW^s#RU?`(X3=DP{r(p@RyxN$#rcH_9erxIOwdA%DbLydJpRHR8W1A2gNSQ{=*=c$Q88GANTLl@2?=slCrWu7q8+MmmOKshsinBd)&LxPS<fdvGqHW2mU>nnwYL80Pb0)fH{O0Rz-KI*kty{;w=$s{&B_@-EY^WSh7UvqBr514_7kO}JELbMXH*W20^E@if?S)j>XmrX|^H&?U)Ku21$=Dh{F+k5zb7GJ%R4RM9Wa7Hkvaz${_qI+0rF&|&m3v#;Wc=F(e?x6;auu~`wxX<_&KfqBF8K@tNXRe%Cc^*|G7P{V!vGks!<cQ!+scXV&$ybBf*yEe52;+JC7uZ;EG&hiFfL@I=E-}}P1MFNo)*Vk-Z`(h#xS>UZsW$y_@eF?IM8bJBqg<snzWg0s!VO+^Dg&))%^6FXxNr9o7Hw;B&TD#Ij39JKrS`PGeX6!{+imlsNU9#pw%&;%_v!&LyR{>DSQ8V8~j1>vo;Aj>&g>Mc<TddcBD$%p}D%IO@F-^<81C93x$XV95|Rv8aQyUK!QWX0R}9S$pR4^xJZaFL9isVU`>_kgosO1^v~uCH(=1f<kHmQFs`N4$QxVMWtqO=uA)0j&ssZnH)ykQuakb$)>r3N=}j_gOBZ!(um8>~t<^%GtC@2{v9?C*y%@xksdy&jGN!cIoF%$$zKHV`HGXGeb7W+G-DfLYcO@cql9O%z-zlOpwM)DeQ0AQ-D~HO#$VE)3P;sEvC|yMbZa}Qj2BiGK<&yq^ILZxw!0<MKn;o}%tcX~4KGt<?vYEafF|Fk-&aQnz&0KW<^tNjGeMYXd#csy9*wWo@XZvpx=XwZ3G3P97NmmFH2Qbs5fpp#^=2G_RMskY3*#^pvUY~zo_1%=Kzv+6~e`Ih+^{k;Yr+2SjyjoG`JZZoCluX%Pv@Yl2M9!87Wvk12wbyAfIPf*D-s=6E#6uE+Jdm&C#e1Vc=;9ggWVu|twS_14b-r#&e{YcJ(YB5oB%S;J%R=?W{7U|*6}RaAT78guMJZ)0w{5DL{LGoQm2J9IqFs<m_mLrSGDH~27QU=gT&cBaAzG3yR;kYLWXOOV<$6k&ivO9w(SB>6&e?R`GF_Fn{nQb>8dB20akW?~?&~zlZ+8%e^gsDl_QZ`goJpFzQnb%TMa?qO2Zg^OZCpS+8{8M_;T^-{Lf1WmKKp!bh|`^3kr=C%5BO|TnJ<S#7A&--tNS+B%^!&2v{kuwo*|NC#Fmw@y4&2{l$u$o=2FPVX6Ltb&iI+8q?=6j*FD<JMt4h>El#I(-bJUF>gh06qeyjTYJ1g`#K*WdCmV<YmCNivI3o_S*Hq-R2wkpsE9Vm_PGqP>8ND);0s9^PCI)NMV?+0jn5|QO>{QjNYeniw>X9laMS=*?AjpHqKMo0sdu{hpBpOrJoIdxj&(>~HPwTq+5;pd>`2E@Gw<>Q6-ver0t#E2Q*DKB%W2@@*_RXRaK|rMLj6j|yxiiPQjuQjZx#rr2@nB-q=(f46s48dbuKH4O7sjm5)%K~IJJ~he2;HX3DKE#}ba|KCvGeLf8ctt!xpgPM%#j>RX7w4@Mdf_m&bwJWg3~O2ab{yJDGt=qbDc($47BQ~M7CL0s0aXn00ar6KmZsTl!*iqfjAzI<1mhQ<l%|c%1`9OI4zutkPMPW5`+v82!H?v000C4nH&g0x|4sh`iAsp))6`LVK)(gS_t5*&(r~@08z^e;2rh9c?uw49XSe7dwv`xO@~RNR(ldBi%qFZaX)6|?YWa>LL1vWw<MdAIu9?qr5v~XZtj<ZH7-tM%eYjX`<y`okqG+03=#Qx%B?U7*enNX1)hb~(ZqEZn9IL(qV6cr;oz}AhUs{fuaBOx@AiY!4ANF$0^F!cL`luh&fsXw`{)>#Zvy&L?()?nLD|mhQ(3pxV#$WPOOWaN>s!isejTIJXPwP3m_bWoA#Fwx8#ZNAZmC142KvFmbu@*VtbdT%&!zBn50r!W?FL`Nf2*<coOrQ4A4=LTE!)d?R1FM9;Id`F(pdNCAi$hRpmaE4m@B;SE>Nx6V*#)J<jH^ir||HWe)FQH`$#}i0xx&EL@royA7-U?B<Gqs`_NX%?HyFx%9|QdrIHwE0oklNp<hM)u(&iYQ=Bx-mNQ@76|Ge3`}MB)<hLOZGOwGitSkNX0y2Ixgs#$Oj{;5$VQr8f4*_$%GuoW&$Og58lzs&MV_C`(P<xm2M@{OJ@(cSAgoFgTCnmhN+{T@YCMZORH+^VVfSNmr@2{tb^;cD7Xioa+BO6@if^l+9h&1^2#Iu4IHL*^6hVf~JUJf8PlzkVdl(NciywNN1jToZPSm#8-UT^hHCtl_KlSeMuFW@SoDMpClFezmg10`85xOCLN<pY}lVf}bWlcWzbbqKy$B(Z8!6=l`};Sxo~n4sZ#WgTTm1lR3$3L4y7fmguc#{UDzz5XT4NYAS(0g0_p5w&EPhIMo~{LhvMXE$CKR(=VTBZ2aUwILL`!L^lFxzPy5O>JOD1ULWMm-wBKkw+k-YX^$PR+;Y|0t&$x0fBjYvC|4!F*_(XP0u00wR>%y#gP$44q2eCWK=3OECbBk$KM@xiU7QsrLz#QtXDcU^llC?nDd1EnF;p7{0zmL!w{i1JMGZ^U@bX`_P)Q3>&yF>1gKaZIj0L*<8)DrZ-BMIAHE;=<2Ly+cuW`ZZu`SJh`;v|iZbLzo~qJ8k&%%QnqHge&=rEs28>CsgQb}Ktbj2fix|pTV~H+!rU45{z$_u@qy`{YB(Y?RJB|?Lx%yiybFM}se*pngDAR^9yg*K0a0PJS{a0!cW$x`XIV##^GBTrUWRc0z&5j1pVO}*{W7QAt%KVpRM*NTtk|mP``#GpTe0~j!E5AXfu<4Un#MixT6M<h>K%kpPkyu%Vgo&D&c*d`(<P?7bp^?Mev{?=%smGezRii-!h_1RC69S08VA4!6)Jts3?y@MluaPddy#=(FD?r5Dpd6*xPnFLFlvi*GXnis$R=2(RO1Uqf9qCII!W>?~26jqXH1A=_Zd=LR49nKwk$W}4hq(46gT-u02qr7`i=cw1e4ULL2trlTS!Hc<0-Q78v_h#@ZPH)v7U#)`$=ld+vA<GaUgP(6;|x}ML@y59ZArD<GV5bI1_Z``t@!U{ZzD!$TpgqX$V44H2#~d*6JAO%?Il=(g2+m8u*Pemr!<okO*)`LkkMmwfb<X1X26*V?N|QHBJf5hfh|^(L4z0#J$|)*a_vc4d32USy)snqk9feA1sQ<$=`>fA6nkquVi&Y6qbhX3KVfoMk}9Dp)eGZpe)GKDt9+vuB;Ij4XPxtes_x=%$Xitn0dod9Xv%Tk2jT@z7H|$q4K?Kf<z#&<cPDW`U^fJ&bTx<*9%V|sTJ-_8I{~ZmKa**u!9Xy)=`j*DLTK?KIc{MG0l1bkISeS*hyRX^1pT)j#x*2qC?xqN&QPk1X4yRAAV}6MYvi$Aq0hs#mx*4E%I!;xKef;7puch+!Xb)$c-*b495gog_;Z~%%hVQ`>2h)e`ZK_jnVM7@-t8mL(W6&N;3+t6%Nhh553&npgzRe<VD!RS!Wa!TDh?_~_aL=|4G$Uo(X3}9lbz|!P+20a>4|&Z2w&RVkj+tyR0iNUapBMFHR#<ikA~}V66kqYy=>1dpQUQ(r<p0QgqHZ)J;(qRH2<buq-b)@)I^#U$E3CI>rbGGmbikrbO*aKe_tUueP@A+Kn%f8FqLwt?Inh(D-ro6t0CbS(V*HBMKh^k|DbB?pb!h9?(#o7b^)<9RY3|m8>xndH*-KYop&R~@Km5*&IkasKn*Ei3Kv@J)I1=z2>roaBWu{*UioU%PSU=Qr6SYyd%Y9h2><0oM_EGpE8?`HwvzLoTf3XTV1sD{8)x<kapD{3;-Tnvuw1Fxa!$IO?CD4<(Jc*US@i|Ql-u<9!=ck96Grsh9&vX(s)4pJE4;suEY2=SC}8SLX?y1LO)(!ib3_o`5p*FW&dFA%LJpqM_6x#r(E>lf!{EvX%_(~zt%+@Ayfi~Av&2LV%;{-e*n}454$-pZ>2Z+oa<OuS+BRCOnv6z~HwTy!f33FX9Bq<Aedco^iSUg?V0yNdSO9ddP=k3B%4xE3u2>zXmgKu@``Oq`^uHwlLEG2pXM8<c!>A6&8#=6;!?K!XMv`ZZ2fV_)Xq_yjPjP@Q^B~PskPe1)|Ew9oHk{pLrysJ!jU4u^xoDp?cnM2=EluNq)~@wwLUTTLCk=W8nR6nY-JiDlHJ8hcA#`5d<xDfk=^$hX+P`|xDROAZH2^CWC(;^3H0XCw1Xc$9tjHpI`J^HeU|uLk5qgwgC1P|TC>Vw)t~oSLcQ8ZOX?C7JQ<R<EYT`}-S*=;Bk25vb@=?uk$%{~+9b~1xOW`s#qfi;40#2Lx6ym_y@Zn_DNWlc7f|k3>i8w=&@3r|;dMU}ygR6nQv@Y0<nFtmf#={FwJ5yN6u!1Z;PO+pY4t=n*0)k*)ScYv1^KI4V6#2UaBup%|z$VjF=SFf@=u((mFzo-+*q^Ywl<`Y*X#~x3XC%-fMaJ%Va$IU2a$q3`h3U%@mF4(F!>xR|FzFC09Q-~F3q25wp!!<?7iHu4i6ZnV@<Tsk+hsM9{*MsE#;k0{Fw_OI7AquT;sFm?EEAlf9gd{65*`k6w%8!_8mXz7g$J0_Z=kc?XiE=E+aO(2n~K&-f@T}t=|^wCpa7AwyO|!+zOIjs1i%?PN<>w59`gW-JJ%TuPobm@R1((pR+ZzjRuc}1v{|UGd4z0FF+kcNI>7bAC@EARQE9jr)}^m97ZwvXzB<HRAZGH&z#b~lGcQp3$FB}OuqI-HC=&{^l0DdCiYSrE&c^COAL^Ng4D)u8dQP7gv|hk6(L#mBnK{sqPqD`7_>mBS%I36=zye}JIw~85AqkPI6nw0y`>f^2N|^&;nX|**$;gVr#X`Qr;aGAz=s{+~@psrgROrU?Bf7({68)}A-ua~B9$wpC$2O(1h<;PP+4TsI;Ic&4;Eu{v;RM3JVje4hLZ?Yaf|uW5Q67>W&JB8Hkx!F^v+fZ%fRAT{KM>6(FB<4qf!0pJL^->@(n#`p{9#4+O=B8V!r~oO%Wbr|D~l_rd9UgGweHv)LXCP;XOtb<7D)W#03?&<%0o#C%m1Fa9zeoNeuPO;z>V025%UhShZ%`AnH|)|_@?QQj4IRJ8Q(5zsIzDe&xU5A_JAu>LIZnPFx=|A<pfUtsfCRjbtYdDiV)<phXC=nGatdVN^wC{c94M2$O4!h=bT8#;L*2S#dM{-MN5r@0C)`W3CvF4jRtPtEW!L?jPi$=kDQr_)31na8{qhK<~d!-%u}xOxPYljrIV_N5Aj=ZHZ2B<t~5J2BZ@UbFk&RoEVVdnlq%n4XT|fc1;*eA`6J=lb`(#Rp(NP2!%PGc!fUoLll+WNVwwuPjYd!+9249MT#o+-HJBX^F|G|5#!DDs9_)E7q>f*gP~)G007N<(_Yo!d>A5tcniiTnJqQ54WtpS8cnmk(jDX_brt>xlXTPjR2HsFcB==yle!f1vTzIC3f^BVh<)Y@QYf}6<*fZzLiqO9BiCD$g^iPcMyO8CD3#WXbwZ?XV1(<jAwv{L0T*|cyedJl%<x#nTjIKt3^^YZ=;Om|(N2ji1hV<P44rK;=XaKxD!?9)1fI+1LYR#dZS0u(-!&@$GJ0skbzi+#?G~A%wX0Lxobp$RP>6yns0{fh>`vp?#y>9i|R#Ifas57M+n2m$>`}sDp>>SKzYs8z$$>h;B0d>xdzyEOg_$x<poOdsh(~bbaWLWm`Iye2YBCpW4PKXG=*dMdR)RN%(nr>R=Xk2ckG81j@tVRN*uIHE=Wyg(g4PWT%?m<^l0<oL&d{3KjYgIXVBm|Lt?D&?xW~jq6p;T!Ka62S(#^jL=;Jbok9HerMP})^9h6xz6eC)Z<7Y!InajNnPtn_P|SduWY7E^=B9;lZX<ZVecrq}|^Z3k2mbHISKYh8X=qVuT5T6~(%6J5&Ag5Eu*R5iY7_7D_@iB&nlPktX0P8+ovmx5xF>6z#Q_)K!dSw95(==QF$SWK9^7S<ukE|R0ojBPm84~V$;Z^k;)3*0Yi8$cbg1(1}(-4ws4K>IpEyW>X`5Nlfc1)&YY9lw;+TOy|W<^2m}WZQ-5*w4j5!}f6V-4~^ZPRTXp4KpBqo*7R+q(Muu*+&P3XLCA8xC=4GJv<0b@eBL~nXCTFoHVE_nD0^N90SOu9~Yo96Z8#&KKQW)ojz9$32YVG_DMHuI9Di3Ycw~*PHHG?lPzh`ZgcA-XY>hc{TCVXXka53>JOH&VkRDWFWUO)Z*WGW;vV%#b6isBu3^h$DAia?Eyy9$#sYNO4xWPn0GzZBz!*ic`Fbq58c(&sfY*e{&6}b3(sJ&0AGw5d&%3Ucxwc<30s4@w0xzW~sA6m$_2fA+)N^fgCsH(q<O}t%XYk{|-5zX8ISYIo3!GsTD~T`N4KkgS&QA!V2geMZaE5sQ=}Uq8iMr9NyXh)s0!D>qlW0^nP9`7(*aaSPk2C1|H;35ZeMIuRjW?sj7%xyV820=hnBZ7O0xNeF#Fz*(2Wtc+WGCTVXq@SrKt=iAZA5$_N3K>k%-2)Zr7`m9%@VUprU-{73vFeU@zO$X)^FE9DRfbMm9i~Eq+=63mp#zx?|8ysm?g_ng5(hfjYNaI##nCV(mEtLu&xlBdL`<jQ{`m8deD$Dhz04WR>-_3$C`ncZheURv9(-z*R%<eS1NBhiFAoYi{ze9wk039rU&HjRGwJBaH<|%;@*8I%5U>F;Go2AR~TLs@Fmd|t~?AZj(X~L-Ltnv`T%x<&PurQK{jbvq?SbgiT!NuHG2hZR@cU~oE4;fkkMZs3=l@<m%MZ$ZFGr#R%4?WBEkG9)}Z^Anrm-_Uoz<R7v$qU5%R&OFE6NdU9W~lr<d4*F#Psw<oFt$lm$+@LyHkG7CGKr-!89b77|M$CIL)|oNZ_s_nK!sDqeafi`knlAs$RID|GWCaf7DtEl>|sDqZTAB;S9Bgf=eZ>3+f}-pu!!xmF!LI-&2(PSh9d5f<n6Fv$Xqryn=$xIq_6qo$OY8&L?FCN5GK_HM-t6kAfv02?q$rjXdFF3SyeavptFN|yW5LeU}TSwkRw1AIi1f>zxT)ZPW<1+oOXKHw#l(v;4HT{dDAH?XM(f<K-{0?i++BZjP${V(JmY4SPp5U4#A^i?jmf`gWgu;O$$eaSASmuVFXjd%~A%PzVEH_93RX_S6K#~npY{FmnfyuQ$0I1sOzxVEh|ei$B|X*Rg>T!i&2tMx+slt0j)kE`XsSgJ${80LBgbt21ER{qBk%Rr)Rm^9O>gMYLQBVgPz?nONP1Gmry&S=xHlzLx;*ati_sUWCV<*Ia#9)P5Ourktw<y5t2jIpcRtx*a&-w3b8Dm6BWrlr*<_H0NXq^-C`>a0u26<t#OX0|PIF$(?in7K5yBhroy)i*b0D5{mb5f@j*zN`!Y-Dh1J%L&sec)n6cTp+njYSUBNQg74m;8|WsjsB)3CgKM-0Th7_$;OAWgY@+o-L4||`%vz$R^bN)GJ_2Lw3i#ecqGW#Czdy*^o>g?B|wur{|m(VK*0CdZE&CVZxcy&ZKv4T;_<<cg_1SSNC9DarkaqB{XrxG-^;`z5KysRPrU&P3kuvt5DloqwPc(KYqy+O3@Ym-Juo8s)<|Y4g<VJ2@o(Ml++DZll5qgO6GkmAA@>G<0F}Bx<_oNZ)h5>`8nMDGcFdj5XXF1LcKqoos<;(xv44IT(9Vd1v}RFsz0)dlkO7C)mH)MuqO@Mc!E@k>Cm;a~PdnI7M)yS>5EQ2!I&8HPY~+O?&g&Xzqj0AT8kmyM4zbq@c9e=yG5isCJd<&;?By63WQ7kQnrDnTtF?GxweZwZ@ymozO7Nd)3QRqqa{m%Tn1Yo!wwo%XQ!r}H9I?~V15Mt~Z8X<;Y=JJimAjx}()=5;JBT+h+P&N=(4?BYP|!L6QiLb$&HL%hlT<Ze33^B$B*pQWB@>@RTZnRF3c0fER*m_sSAixuA4csAyZJQH5g!}5&Gs0$2W%nYQgoP}n~HO!(du!fCd?xm{%(4p_aeCA<k2IQ24z9tCg=Yj=ULwWF`)v!$c1obv@(y%dmSTRu01GM%ZIM`v^R~ir%rF8Tlr0#gcaZ%&L&m=30{5y+bI}$zEOMiTnWoEo}QY)5uA^_k-j|Iun?gzk;iu;Z$!b4Nv@nIO8lqi^_VzK&A=_P(vd$`GQ5pFvD{t3k8(I}MpNeyYW7p6)&dEJuVfbr+dXDfxR>18dbsCl2w;sJl>j1yNwTW-4hNHlE`RnhYeD@XzH+WGYpdH0JR->;1}ava-=2uC-)PRsOC)*w^W-@ZJWjK!LwR|%pT46unZ-!E_yDwt=ZbVaWRtzli?Z$0W-LS2`+i5y{;rZmcK`Sm2`|EDZD^8S@+jo>5~X+@BBjCLPp`SaNQwM^I6!G68%^`HFWIr~s0)&R`?xf?G-Qlq-woz5P0Bvp$sI>geO=RyMt`u@ItGN-yoI3q#!ZfcAG=O~IJ`EPBzdkttfjIIayo==N=A#9VL^ArmV?`rAq&g|YSz!oG2Lj`bfBKx3O7Hlgq||AwVHy1z(@2W)#TT*kI36zms&x*MxNH64nk(V-F)PTu>5FJa8^nZ_!jULRZV*rT!NaHK3_a<DwQNE<fF5!jk@G81y89Ol)#%5{EGg;Aml%2d@1V^Gfh5=+ciKyJl66jPJxAtliO9=W5s@1LVI%JVF7mYRhK}{&|BC<nX96L>j`7c<-`~;0qLOEm%93qe(4T6S=-}+?QUF5dex=aFLK=_Sk&<Y9aU+N!X}HE6mHpV7P}eedZUI4#Bwl9eHAvFS`8ljt<%hDA+emQd{1WOXTElPwe0fhs8;T+wP|n}8JI!vy$||DQ(T|~%by504c#iQY!L}5=$19?`JL5LBi@Ri^U_ZEcOJ@ql9o%__Nco(zS%5K&AA*1T|_V-=1qa2e612C0=D!9lx#i4OqlD!woP2`8=H@TCmV9hY!;-|O*SS(^zd~%&1{8-^i3=zHHeB=Dd2D-`0dp2<Gd?tk!^dvrspM-v_kMeon**UX<VSMVz9D3y;~diH_A>EA#+o=(cs5TGGK|1O6oL5*W-78&D2;Hqytg9xt+q2D*$_@?xjB%Rs;>FUwODud;1kB5ouGnT#=aoM22OCD_z(^B8-@L1Iyd{b<h_U*Ao=+AFULLb}=}l;ZRPb?@yng>KV&Q0xH#6Notc#^(rNYU>iJC9rJVAK(#C|ZmAZFX7dF+qm^`(Kilt8#7vw`<>8)A>e0U--W@khW^U1B>IUrRSOO$&G%5lsGhXR|WV*t6pT>09p#8e|g@6aFc%F~<(8VFJ`Ei^uhHp{*OK@%D-%Ei$V8K}Py$-2p>5hwf)Xm$_2_xXywf#|5Sdh4`LNN_x4lcoIL|HlqJM=%<N;T7Q>+mR#))R3+b-59~G#ZMD!nQzDEjNW}ci{~X@=5n2`6wDDFD-QAD2c$!iwj(TXQ||!kE!`~t>g%G`p*YEr(wg-_Y+7=35aTxNfr>1v;ehp<|Yt+j`Zk5IS|<`6E>j>;%0pgoK~(0PRmn^%;<&5JgFja@n6wT4}b3rY(jxm`wcM5Ko#vh1m&jWE{pLFP>y|NY4gPis{$f*p)Vzq?$YV-jlxE2e$SI!uP)x~0ok%mJVhCyxly`?(JcIkY1B824U(ZYrk4Fmr9CXkY+$$3;))vcVpsI9o%)WcGz*1Ud0fNuatM8xBd#YeiLE@-3uN&FRPcvlIrlTt!wc{^LZnRAb<W|PD#cjc0Wj4(0O9bj&eK#pWI!Qzq2{?JQ!&(Cc2ZWM@m9Usz8?@Kup+`L{9a%pW_sL!*~$1JfESL1hZIKt#}46b%*Y2;I!nM2>uNg=FH&fLb{dD5TJrOO$4r4b^#o$x&y2Sw1{PNNW+A%f)6VtoVa_TJ;y@@$yMKxZ+C(GVF~fYvFu5<AS)C=O`=uT{JhQ-<fhUtE+JeI<Y`J>+mT;ttv<_^L`=Zc3n6u<Bup<B=AK25uo^0*-zf{t|p>wZ__Gd|l{9`q5)N_;I@D;{D^WT+T#X;mu>5M6z=1O*V8RY^@<NfGOtj_Y}0x}Na%_#=@7;_v?M$-)TPSFDHLigsq14cv9i)ggkek%ON?j?WUe1`Q5G%3D(+~_b25pPgaltT6mPEGuW<yGpj!>9~hM&~D{UZ=9Yb}wDF7ZdqSrUZbIC5Tf+`R?{?sJUcJi1V`5`$T@n5({(-{c3a=fDqsk;}KHNuM0SdqRCuPypyMd28hBWh3v8>oj+WzS?yCOJl%n~)*fIayJ?}9@AFC`BBy>(a}!5LRPl`DFidahuS^R;^qf6FD0O!m0dC6h3sPkHH^{DUM{@DtUA~)BsX>th^Zu*$bUEMUc$oPMunYfVSoHIcXEs9ns6Y$u52Z?SW)`@vWfNji-W%@7F4w5qK*R=-3JinRCsdV_2o}iF6EZiTx%t-LKUF}pmPUvPBBU+cll_@A`v=rVYPaZ}sL>(R1L!VzY^0v$?3pcOH3QXA;Wt@&l<exH{|4dN1}d^ow^yJc(~(lpJN@kj+B1>Ww&~Ip)+>9M+aYH??`$v)MGd(gBK9MeJs8XZm>52D^hw1Zy(%A8{mf!Ijt**mb9$_~!|cqZ&B99!363L5PLGr+&&L9s1l6qn@sNw|RbVkc3A+-u_qoL*`jhFuWb4_zO2ATJ`+QDcVbo&YoXb7t4OcZRIGLbu;i%M!9s`)&wD1yrG$5!ppD&}4I)Y$nFF#rGpLFN_KNr~%9agM9i_}Ly-sv0Z4Lq7}!Z1J4dAETCUZ>oJQ>vqU@kXMDj8L8g_ou${c|@+9i2>7SXmrc9le>uuuGEr7ernqj(urqhiUCJPz)$$I(Pa8Zy=g<6{`-y#6K>(%4#pnDZE(nKUv8g7&J4K7=;$Ti)b=-|gCMdqUU_0LCKiOfpe++r*>r)1w&+W!q6dd=?+Xc6V||w-cS$dZQ^x-eFlIZN!`$!5cI7q2;5r^o_#6w2;?Q>A7s~Sw%%^WeiK$;mmmYmJ=QYK3!@r84j^`X89jgqb3a)}UI$p7PWpb9mk}GIjyip_Ky|sDMWxpg*f~z9{FeXG<a@4I;Cges_Y8E#BTiS|;QIg|Yt95?>88A;wkA0F!)%zI|!8Okj8$ml`WUVkh=E$A{X$(Cb8+1r1KUz`<8Cf0V<+VLW>e#~=kKy;&mH@@dG>`xt0gUgYMd#*AlvSl1mpW_EjRV|yHh`|nUtImW*V!{~Vs2BL+*Wu@F{-Vs6Y*6^YtEC78JH!)P!!|4J_z6q!;Thk<t$JJ64pbddQ@Gzi1*48o2w@IY8XE6mVpH$C23pz)LnT*6N2eOteVr$*j)Ymwj(!{#R}tG=T?}=X~IBm08dWTq;_I3Icb%!oZ|5o(g?^V-A7a~gCD>yh^m(7&uhw|(A;yw=Bu^LXWM$j6*az59Mi)?NoYrhpqAozRYAqZB-9;qx{kBq@z)(O@BzdL?D1ra%H+`|B-ZEoA;w)Zw+9e&Tw*@d&y-CH(DlKHjrmYs9H!ya+RQb7H*6E5n!^>d2!|9)Z^*h<J>0Vff0Xz`L1=Ybly)+;g~Gp~e?87t=|%4AudH^SS4k2Uh?epd(Q87Fnd&QY(qml1#gyr$0EgGqv``>Veo7i7^E&w3Lt3I%?*;BgDio6QwjxqJ(Mu=g9x2Bx;mZ%%{UR!>q76@Ay7>6LXj8h9xs9hAF4?Auo+^=y(C019{%2VTwa61*dfHZK;!hQ<x1w#Z{Ux?4SUg#CdAOKmOcH2DeAg%fsqyCp)T4!@k&$xSCGVEId2JTnG8U#75H$Tp)7YN~lyn`Brlg+-L64?e2WUleY)Wj4Xu8IpJQ$^Kfg2O?c-4yuxsoy#rjnFw5ez{QVULZeqz@pP-Sx34Fujc5E(0JY(diqB->jRl!RLSKfL(bWw1qP8Fkah1#dlcR2LoR;FiZg!kh{g#`zU{+0I3uMmhY1;01K?3iy6Kj$G4eG`#5eNKgph_zR#$6B{sy2{}=@1@hhrXKQ|5zTl>X2GPw8Gw4x$Jj`UaH9|~KMAJHu7!i3rpg5m}w0+w~CFqo@AX$OSu2YnSB35;jLj}5EjqN2lgM^UtJc>p2~H;)4vQ7@X8E@`4L2?%gzht`Z=kjG4ayHU!e=(e{<A+>A(+^#GL{gUGwt-#Dvu<D_g^H?C-d{oE@x(;Rfwc9p6E`*|br*kIVP{hpt^=K00aJ3m}1EvKtzA{o}BRfQ0g&4V1P%srPgPN&HF8}#3bD^`vR0AK+7RtAaoDtjO#Cc1l#5`TeCvKjK;fwx=S!%B)dC8B6`}SC8E?}e6NxM!JhAzi1Q*7OKY*EIO%$Z{=Dls6nIpV<pE(o~M%`<;kzKk>i!w`S4$LXg!9M@9G(-+QwCOseG;6EK#ulZvQSJIeS*iW+^X)kVXY8dYuzOm<k4B=ICb`tMo>k%ItclAAU&eV2GWldp>31jCJH)yA$8(O<P&KEL4;v{0F`?y3?*rQT<FN;io_n6atb?rChX27XQjjmK3n1?F)G0=1&DgX{qts%VIjjK&iJ)LmRR7Abax<{o%5P>5fSuK)#!bp&Dy{0fL6&;@g<_~QgoRu=cE`zvADr(y>GQzrJyyNXfq(mmzVq#e-^;sz?$<~e1Z9+9t;t#h-q-uotlQ27H*CIbiv5}Y*x6H}#2sVJdr1s(9n7h^ThBEZS#8tEaSRMB8@|Q-v9;lO@251I`u<G-``i{>AQqF3r!dseb=rH{ZT%?sMCPJht)`V0olhrHU%o&6#bWF~SDuPSw5}kKR)b(Pi`6|}b15Fllu>1km@Og0?g;0!GxQPy-C)&<-VivNjl_YGSPD~FcXWL&vv(eWRgM=d@IF|xw2lLboa5K##WeLdlD|CtDeR^Jub29b1L?VDoO)`YsCogG?_+b>Sk#YzY#dnagFmYUINp#v0&e_PL(~jECeO%XnwE~bdaJuARG9zG+va2!GoK2y&<PWFmr2S&!uJ{2-z%<=LM)gZGb1b4m=#mC+>R!QeI^Xw#j{=JtRZw|*IG}&Qr73DnYRhX^b(<~%T*~KF$aX9*O!BlOdn6>=j9M6AZ-5=J4!6JCIQHSZ*51#|U!0dK^b^2PrbaIdaSo4n4)<!4?axA31{0IfH*{&ZE))#x5Qs4WVIo9DIX2iAzaxnlu3;(o?|8w$nUsW>mMk~Qpg+{b)iq>RaTvcB2rPUytZ?a5lR*eH0(5=0DAtN~pe~SGl!)Afk2MT;knBr(QEeJk7THPI5>H>IU{)8R;+?rKJx=_XkYYCrG(UaP^>L!@5}T$;#tJUt>W;vdQh1nQ5Nw1DR2)H);;zhUsF9qxB<K+7i&9T>3mn)}xU!^f1I7`#xfaOtj>xDc@O?}@l!p<*Z`o|lZ*Nu_a=o#^y_Y!#4}ytN?(@OLh(^2WqtcD|KD?GmqE?9z{>$UPHH-zwxs8OJWh$zMIKIb(@YbM0alBz9)GtTUg;Hy079)2WgdLp*AFuolNEUNF#?1K(S;*oY<RW~6TR-y+2|YRnL@ehO=ttyJXX;FHe(EM9I4Hk*pZ_E2P{4fyvFLiuBhs8un_1DEh-}M2XcAJS(x+af_9}uryy(Z~^})zoA-p=Cq1de9{1}x_h~%T_t=g@C5EyoAb;agG3?in=^QZyPpyp-u3io=?`;Sm}2GGt@tU28qJ(VyG&K2em<~q?gAIejGjx=<#K~*P_cm}c|5sBFF16Eq)T56`NY!xi<TQ>C|ND`=~vgly^gog5LkPJY_C>`R^NW0d8#EvDxHDm<aaL9#rm`^xM56SHoz-B1bsgkVmCWjxz*s_Zop%SO%u@*pX$t<70;b_^Ksj{xX9cc)}Cp3r6>G7^Kd(3wnZFsG4aA~oXf9SsaB=2i~5EhHB?EB3me0rq;FH7BxjGdrSxLf$)%`fsi@it@Kd7GmUXG;Sh2uC;JdL%zAs0v<3mAcnxW46a;8LFPe)<xwdInGI7@%rLd*s1gl;}kYb-FeAAKfeH7577Dm9S{sTj@rn;XNm~6*{(olQ^+8j&GKk_bf^c$hr7=J_(3lH!_RPU-Fmacg+V;GRb{N{{rt$RyKvL0jrn>(q_M_X)p5n5F&JPK3h5-H51(*2wG<45P7lKJ>^4DB9-CAEc%dk`Vg5c6-PR6`qJ;unNFk>@lxwtNWPd3iaE-SSk?Q;2o?%|l6*2iWPQyY%Qi(&QE}F@I+I%Sx)j<~|vkE^XDDJCA6o;GiRaMWhFX<|8Qrd#S3KBZw^UeOWO`W8cg=SvE>SUhI8GM^N!FE{ES2`+oE@6_oilL#|sq}VmP*|a%(-g0S(LGP&1cc_0VRO?jp+M9~=w%{bH|XC`@;NhfGTpBcLNIc(p{Rxb*r_@FDb1g6*pmW$x5)z~Xs=3&_xPc1LcdAs0Fk+cdh8R<Xu3_~Oi98fV$r%isNszcb0KtXD09c3Mzkr1)|!#Za?)7TL=iBplCQ@LiR4DKVZ7a!>gc|CP;SUm*4O}D2t@|s8^@?wI+oa*SHA15X4(VKgl!g|v>%lLdwdJ<AxRIgi88|mLt>CH=C*Mw7<CpImZK4D)bX3g|DNQZO^7*r6ZwZ$;t&zS-LR9KX)~3W#FIERuZ+2Cu1Rz6?-%^Hh!G~d`8u?%b4HWeHdJr-`rRsC4`cW;qhO|FH)>POG_0&B#6Jw2mCmjOL04zvv5gIO<8OGQmSsOzPSK;ewvz{hsEoN7d|7MPRM9^duq9cV`CjK`8Oij(Mnle{X+;$c+r35Zn;>O9fY)fMwTZ)RfXCP$vjnN4zJ4p6&#X=+2oA6uqR;<d;Fb5HE)AE0j2M!ldF-03Sc^U}y%}zfg!TWA&EP4$0Al^aP;>Pax}Uco3s@x!8%-HsBm>A#%gcn|KWu%?p~qvgl_?q#Y8eVCcgc`uwdO9F&6L-vhl+#6wFw2%O?Aa6Gztr_JP;2(4MWjz)y?3fU4FCtH6>K=AeKYAfPbAfvYO?8l@bP~4-QUY)~5i7<=$PT-!A^fvYX0-=kIR7{JR7_Z|0?}7;fa{XpitDoi`PtH(lykV2H~Twj|U6!|4LOkV&a!iyts#R3O@v_`{u~sDqVQ+Z_K}gw|Wk_=tZ8qrg$rFrg=q{-SINw`^NoO|!rSpwPYE&Pu|-<Pdm)C=av->zY3v5W<0*VfVdYNsFXB3Pk1BI?o&oS94EZr8`J1T~T3DKlF`X85FHdFJF^=39eSec9&*tp<S?EoVyr?0??Y&^cqpbSUtl&o_a|{+sxwRwCcx|+N#hw<4R|BpMDHtAM0uHCr~x;0GyH4Xt{}(Y=;73R^GDxy^gJQ37;_5s(`&;E8w##a3Vk@<WzBu%R>49V2^>s6?J-QS4Q~Fj->+`WLWh9h{->|8~p*K%~&RAF4PYohYH%dOh++X)BuHffhkD3*K(XUljdpA0f29Lvp`kkt+(=~`@d2*|K`0HDkgjd2uMFu`RvU|C2;O?6n9$~myo>Sb_q`>+Ve!iZ3zWdH!e95`H=|+fZ#2^T1TLD@_v+?LEs<8E<|j~+uPsv*C3l*2R*G^v;57$mY$OMmc5|wRXB)x8>JQs4D%sm(wo9(!tdFRDsu~Ax~C%9<X)MVVNpxg0TvJ94=5e})W(2R2pf6okg&A5v8NDZ;ZR)Mcz#V?Fx<svP8!Wh4PU5RNN%J1G4a&)$+T{hMLc+4S<nu^u*^Li=mY7+YPR>|8FiSjX^_cJJ9ed8)y%9d`01z#<jD{)9||f1kEbz~3yERJlAal!voc4{#Pcg;Dry9oHP@-vu#z1-0zvY|(Ujw*M|@p9Cum^m($7{nPvr+}>3M@;!PI0jqKf4qml5Kk@5b#0Tq`gk4>Ref_mZU<6fP9{WQsD&qxg0Tfu9o4XpOdKPu#D;F=_Ig5EPj_c~XX4(r0r454Sa4P<<Z(ZKGVx8R=9d^!sI<jB*y1<j_ZBgZ*sQSG5~0vDMD3jr)i78*OcOn^=hvbK>G16EThiWt=Z^M5g%pCREbO!C;#&!kKCNumG`PPY~}Id828RD46=ud8`V$Xw_<-_?s(wtUbW7hPT1Hku68XaTyhg9-sg}Vknlg_PxvK0PPm&!Ng;1cSW5qBQ#iDQ-Zh=F|b{VJh`Pl$3`BUTUFoT`t{ki{rwj+zQFEIAoTqs8KiplVmHA2At}%IYizSby1W%~-l!*ejuj7VkSb;nJ|Qe<Q~eVrTCxttSkx%>fM794)&qm)LdIYXh6AWRTLw}f{?LgpaK?p^K*zF|XSz9V274hDJ{4ax^pbOpC8l1#rz%q!Af<a8_#3Fq?}gON!iNx+UP{Q_lqkna3-uP&cI6a#hivp$V+hQ5_f4cMs58=DdJMbd*@V>l0;hffepBZ*j@05d+cuV@k_y`1PhKL4ap~D^A3wBs!3k>-%MTb13A$_ofM}%8KL9X_`(8bfoaYH&upAzi$NoCwhUXkOC`gD`u12Z18p_YXCHiUp#125=7mkPvqYS_%HxW@JbIvwUoh4L|GiDk9vDIux)a8?rav)=X)*AyE?)wMvTFq9JnC{v1D1A)SB3N)oLv<~y&g4#qWTORBJz^Y$Aq=jT-R#Rb#5!wq^!I3>WR2|h23PH{`&o^LwG7H95*NL&fCGZ*|NSX8!qxkORb<t@HKOIRQOUTzQ+Z<zi;}b;(hzGDX!a~xKTLJCb4N&`)&Z<_d3r?YE3{WrZ>xRxBE1DeV4O(l57?P2pbhzVNIv40nwWCJ)#W4~<zaKTb8|sQKCg>wWUm4ZY9j!b#RTv){qI|I)Qir)`RX$?YKU)jQ>q-Yw)R1J=^MfL=^XJERvgk@4BRsWt5&#yvInEug-cA#jRCb^RNO+ePM(hVc9H^+Qsz~LC?wLYe=lUiyjL?$()y4|vSx=m75*aN3J(hjE7U3t{6)x`pxsm|)rKxV;ufUna7Y~N>1hGnO(MNq_1&}}jTt3$gPIpZw);xt9En^iN{Kc_Te((%;WT??GT{S0jItjN4-=)lvnj@{pp@ay#p=<gK%>)MX~-<$&Zi-n+=1WYYN#Dza^xZ_vognwtYPVS+U9~+6SF5;YFD*~CES3`cgU936LhZ{idE1+{gH!XqlDelQqkSytex)9stwP4(-PnV9jL4XO(#8JT24GBgD8?vW#@^&@>!o9@*z^?DkOty;;+an37g)1w-AZdFIFz~ah-1RUW9`DnG+-GFJ!VvB-K+C?(6bB0b|YTH3G+M1L~6^qz6o1XGGPuyCVJCQxW3u2J}1uFF!QPzjhW0k8z?5Cr=>Un=;*uYg(w~4Avp8BwuXh>uBj$;WBh=6*V=RSPBY4#zgRvxRLZ+$U>9#L~Eb>sip<pOP25jq~ZL4cAfFyc=W$pYhnk>{wI&uT|}n><S2qOwxC|3Vp(>-`19ZiIa?o|ut-Tp>GE^y--JYEce|Y5rb-YI>Fi4p66+#y$d2Y=8qPEI3q}-J84+Cf&FBQe)WQ-EFK?P$B6~QD5rM4EU{}ko{eTQgVEFwateufFT$<e+yyEY3giitihX-pDm;d{ki851;?s+Y0R7-Py*aH5oN5Y|X7pbX}Ci*yYzaGKiBxsV-Cvcx%kbX@b^B;}=5QnWA4hS-q+=1-kvSqX^U6u^~^(mvZv9!@_3$@6Ys4-BH3y7^24~101VKM=(G<R!ErcvZ214Z}v8#F{7&-Bg>?l8e~y7MEJ+W@)N@!3s54#vzLBAbiUGq=N}A6T?Em$b?emWs~58fAj@h+90eS$QeWjb|U37uh?~DK|oZcR)G>N1T4)_V*195U|nTEE{3Tr<V(N6{Hdk4+I6wu3hPwjZ4OHd2<=V#fFXTVX$o72nsf$0-Z7rO)&$nid2#R)SkG%Y}-l*f+&-{r;FG(xW_3Xk?RPnL_G=Uymfy7Gz|!KXN-m4lhM3tZB=);_8A`gijEV=Wu!?3?V$UB)bsh~e0*3I%a+oRQYM^^!6{=?lEc;vVj!<kNnE9$S&2xTHI!_gkdot%!v#huwG4#{%Sd%PDJu%s<jTYmmP~C58!jZSJmemQ$EQM*MR2|PR1prTv%n1k|E2zOFn<cTH?XlpsIF?uwG}lbZygC4RdgpdPtlJl5~(Vhmvpg@+B$WF#?C2)iTQRQkfY6CGp@g-d0rH~L7J4dkh5)?$-5Fxy)zv<&pi5-=zR+tR$?%uO5oTb31q(MOy3qXi(7f6W#ei^u4dnv?&+*;@qr;C(k>8>e_BDFj8zAu(kdYel&WEUbW;*Wq<{SY@e^H*(pP5pzX$C*K{EINO%e*&v1lK~wDR`2+BcFnRGfFa7_^-(64-s1!IBwaRXym@3pPHuO<flqm_$a%n=4(1g19&U?0Jy>r*sW3w<GLPgdC(s>x)iMBOQp^8kAwF3v%_>j8y-lc%qPALpdHO?p*-i#8nW}xi@ydAAlegZKtS>DgC;1t{WVV&h;;zD-IN4kL4Uxq0-xghl6|cMxW6^k(lzt;T*(`eZ!4{6a=I#Wh|N)5aly1eE1Uspmdt^;4tP79|8_YvMd8{Jwto^+$4BG-AtT0=M|HnfTu-}>g^G3w3MO68Htm#Gg}I&3@YMh??9@_>av?<4DHcjRPX#{g^6QrPE+)9a*!A2i;(dtl#4G0Yg&>_NZ^lp{tV>y=@YOr_C;X32ZM}4hqh9_?x(Z<;!_Bobr|g3+whwM|HAYL3t~X3bN?qbBG_hGAUWTG&c&dDe&a36vewzRGn@pSN*~7^ke!U{R62sV^*6VgGs3a%lSoQ2nU{I3pkvKDEv*&D6kq47gz5H#(P-%y{8PZnJ%w*OOXW*D<P|BbJD{b~)y~Yi@!_912YDByxAbH4^N-*c5t(EU)Vywb(rh)Lfv(u<r%TY&Lj~FinTN5WUR<^3rri?WG6XWb4fAqli{FOx6M1rc7@&Paz1@?uzEV-@f2Ds$@TPCz?sIAEP7bzZ-+9>;H=s~#RA>+}T;uk3o)qSq4m52py=|^%a5I3V9Iu1O;0hXLF@0EYsk_QdPvc|e`U!UAvSF<!vDOQb8u|*i9bPAlNQp?HVRehb1?JO5ei%dV%{8#&frkjf7Jb-ypT14$eDFb*7UOsjN%4RoyACf>B3B98j6mFRiqTH&ZF4--KELrS<RxaZ)?#q#6K#_b`OMCw1Ov-+t6t*Va@I?H8#j=Ic0Ve8Ut-|AV0GsyaGNCHj&5==3=Iajb`WN{aJ<pgWf-*>$&=oZa^`_S+9j^m8&F(j#MmD}qBGY}N$uTY<ruILBzJk3LSXOE4-$=pA_p#VbRTL)lL_|<&f}=AsApLjGvUN0AlT!ta!rJIc#uNlw1g&pgbA%@0j|K$>#JUjIFhelM)Cm?oVgv)L4?PO@*A9$Rn~e_2su+?@GhqLoH}exUnY2N&QE2s{gi`Bzo{(V#37Fs>2{f^Lq8u-1iX+IihCvt@qy`x%x)^m;aB8fzlR#O(_n0C&)vFj56eZc)}@Va4E3i7a6F5{5L+Mx7i_cCaJ>5+Ec%tr5)d%Q<ac63V@avrY^bs8zVf2gm@Yv$nw?e^7s~{DDIPQyB@KAA41A?fLdhiclX{Qs`<JgRnLtF@^yifcM-)a16+9`g?uk<=%>?rFKzpWUGP8xYy)Ui0BYU~+UiXd$wlwx9zlfeA%11Vg)QHij#iV<ums+HSiHGzAPo)&CUG1Q9p5m623zCr80c=AddPNY5NPRma49<xGP3HL>Fj=%UO=vRNbjr*Q>s;GF8)XvmtwZL6L>kvAg#v&WwQc;nybBbfln?;ChVP|lsrE=?P%B`0k=6hre6aHo{8uh+MRZtW24q4ehLVu#(>dpe=IH>s2C#l=UHDQEs&jX9KTwq~SV$3}rNhMOzsBxbN(z<apIJrOnzFYgE093wP<|>cI65E(|H3j{f80(BR5Ft<xK7Qf5~14r!L7$M<f>Fe`uc2voFtEAKmTmkT#xsb4cU&*+2w0QN<TBAY>|3r>O?rE7bOs?v2{~wIt04Z+?_SX%{1-qZ#zSC(aLFCV7~c{pm5qePv>$^mt5nM*K${<0AI?oxF;$JW!G*a`=yHRX80Mq7{K|Y0RRe&{%{Jku+OOkk01U4lsXul2g@Zwb2{?4!mSczAYOI15`YGdj#;3J5mIW;Zl(CS=y|-c*TTTPt+)PT6n?Jb(V78-ZvJXkI$B!Wg^K4Vrki{rpePq7`H$|#0;(uM^h;AyAe5#C8vjJ3Koy~BhWQwryz5#m{xit6k5mY3s@;(N(RPE43YMOgn32s^GWZ`M7+eE<WsjJ-bEpXrb~S^%f;mW|&;Va_WpZZfkj-Yi>kI)C*mwgvRSfCCnCH?4<dpM{HvEG*Fw^`o)5ydd1*vy}X_b!&``N)m<YHehRVDIk18-njsao=k)o59-#u6?={l&rgIo>x~PWPvLaoPCmlU^IcTX${|jApxlmSv9`UH`A^nVxtUiUHrVhZGV@TrBG3DieL@A^`Dl1sb!f0RTPc5(04mJHdJ1=MPHm1+PE}95^=$c@U)!yTg0=wJ%pSveyg;?Q^K;_S@JFO3u*zf!BCq5L?9vn3v10;2DsyX%+cPfbAsEX3>LcQvXKl$#5jcrsMaP6t_bVBpFzB*fEWKG?Am+-+M7a1HHNmEpuv+JTCEEiob`MkVVwl_i_DiS`D7mOPZ8HhM^`Oylt#T5xZ@Uyg=~mh)~yTRH+`2gI~7?)gpPKw4c7*-7pRUyh&J^rzLKsd23FX!G?kE*5EU&GNTa=AXw*b#-&h^2<e9@6;@UGiLRYaJ6#o;C+T-6K~(xN!7fLCEME{Iz(FScQ~QFBt{pAmK#@pb!qhEI<un-p>B5XN^+S0@_C{Kf`qttcBS@RYOMOWV#hx=;KF@fxto&AVK?q)9JLFP}jTw#+YjYEOcsK$kQ12lG9|J0HKGU_phLA}LEM8@TDmQ8!UymN=O?ma`n<766<-1#P@A6lYL%)z-+p2gfkQq9F3zg25puV8_d&D4nAa&I12`;byXA>rL(-iF@`BDv=(ViGE9a}+mvsry_2^I?LCd;}35?_rk8VM>I=X%)wUL6Q=8G~^NcuNH@+S5xg|2XWoGt!uHrD^umz&u)DKJ@aC_agPO!V6xB8|q61UlGI)agSXiHj!AF?S`b%l?^FC;dQW7La;s(<OCLlz)ZUJ9A#dqsANL9t}_i2lY2(xj{}b@H2`F~w#p$tUV>o9?NmhF%m3AJMWB*i&Qv0cX)_GXVsjACde0G%H1YVkEd_WMv56c#`GzR6sQu?b+(%dewtNrJLlB3vx7Y@ym%PGK^m&Aok~m4|^^?*X+njTRlM+Qw5sM$ns02hvF4*mq7FYi4@vN3n!XSs0N(`XeQwL3npG?+;_$sU;7gBRHG_|~Pr4F1_IUlklKS1JM^gK!HUw-)&Pv|Ud2kOUvObdKb5l#QP>w(4|ukcvK#mpNO1O<U6A%g9PXG6&+bK#d<MKsrcIj6+6idH8{<F3|#c@dqOxe|jKx>bp2K>$&FRtTPqBQbNbm6GjrolcC3PBMjB<HXnOhA}cy4xtySMBX<S>Rsw=MlVay?fOK*t3U|t@>oN0!Rf}17@OAOQXvE_WXfBD*`z!HsPv}?6Hq67yCpudF}_Zo6lU}C$bG!_guMm)1kre2)4RF&@|k<Fh}gwl(B>yDKA&7MZnp#>EG=_q$ir)FT1l)kJtp#^OV=-5+F-g2r>9CDg12<m@r-5^S&__*YdJy`%GX7NOf08kk@tdJM&OUZBS=V7D?)xl#zqaHQkn!dcB(@JPD0kFhU%h`i{-Wuh~kBS>tYCOYa#-1rXo|VCkJyAxr_AjV3aodYSN<`hz&4`+AA_rQ{>jHNW2|5KvY=2ka^xu?G6sx&S>J&N*poZu`CM6h$e~k@as}aO2K&W(V{yfhsZeu@KGc-twufQfr{6IlF3%WD6jL*H@lWuHl{HapFFh{jv#hn>fY;b-MwtMF=yJ1x>Eu%N^*|KFY7KAw7$xp#a|6Iu*W&7m~osusdhUOq#t_QZ?at$YnbR|N+2)8RK%njD;UyBeWG7DPU)Bc%)Ajfop)RIL`ttqAholHb>Fp#pK8zd!B`_|S_)$aIN<Pz9T>yGs)Luw?5+~9Wo&XnGGAgu>i#-dtKc{-sKZoJGBWdrdkkuDt{^Rob%`X`h<?F`B3<9f<$ISe$S4?pn$ZV4Ap*5Yvd%qJdiNedPe*<dEuMbqf}X^InhmP9*F*WSoc3*$Dx=Sxja`ZKG4L`hOAuFhA_16}C}&+(J+N;=#%=aiuAEP>|Ae6#4WOZFN}E~pO|{07#yV5X0N4{s3bv`;Vgg{N9kek$0e)Tr0HQ566pramn{3EE=g;JM_dj3eV>nu9r+B?IXY+rC;NV6WdUd`5L<k(M+tST-Ij$o~WfmVb0T>LJQ<0#dQ~0~kzq=9Z4mD8o|De*w9ifgrMo-o}hFIt>dScg6TTp7i+Tlb=R#K9lQ5DWu${B>2<#_otpzvazgmA4mL@j4+<y^jMLZ76nzg%Q_qgQvu8B7-P8{w%*YoQd$7B&xM4>|}xF^bO+jo5%LLa4XmT4#q0SGw(Z<`7l#i<~4#90&pPgm|t-7pU|9&M5lN5fhwkmX%-AlLIob{J{7Ed`@IAbvDP<3b$q0Loh1E#_QP-1Y>o+)64Nv8md~*fI1O!y@cJNl^y6yt?iw|>%7PZ<fS6EV!HWVI`HSW<ktccavFz(O1pH2>OV0{BF>BP;-Zo;P(uSkEz+6{WmW;)55SP0MKvF^mV-e+GCP8UODSFi$DR)r1#fcCoc}^-2^PvQo?Z+($hWECYC_it(2a-dm(FDU&Ds4c+Gt_r%qfF9-urqnQfbM=k4JCf;@>wt#c%V{|D%VCEDSpOW&tsiqoFErlcFIULBhoIHDj9p1k#IzTD<e9qd;mM@@B*^BT~#a#B6Ob1o|52F01Nc2{i>;tuH(*;mBrUhUN1#f)cvxJB4Z^IqG6%4kW0&l@(B<u0|o;bD?i3jIJ8Pe3j|}wgq&G(}p6-1#GP8401x^t7I2R1P@xqHf)qB7R9q;>D7=&pe{>J!ShGa<K`kLG#Gw=&v<_s7FmvtP%RZZ#`TMe+$twhaV2OceV$<D)!u#yz+73u4J|Hes?9x#RqAuV>S~ntSldq3NexyGaCDPUBO@tM&>9&3smG$;!@aZ<&tWhAWOd}(GP#(p4~v1k4kPXR$S9l=*pxB%idFM*EZQ|?ok?;*=%w515+E=Pz_+P62{=4q`ubJupCDHs3!`@ji4$eT6bF9e6XdU0{{dW&m(Y055tSC`2`#yyfFZG4-IQ1K3nZ7SQsF=);7@2E0b=Fjt8`_>ZVk;$Q?%gKtfT@gm0hx2oWCW9gYCf{2{5ZtyVFh>^iTeJm=cXSJ}T0tv>Sq{Af~Q-@$`+eO)}NKm3HI9@lO8gY>RROuxt42E}-Jl^`fA^>|~Mu6RqFC<GbF#A>sJ|p1<bvQxMC&v740pixnJo>z<R5asI(<-TMItwwgM+jThX#6Et~uPP}Z*+s5|E4uc{bawEti&##F&*oT?{ezwwZDIkb*e=ULaT-v49&N13b`z)a4;E&bIy?5fcN+1Upr^Oc>!xX)ROWZ02I=>2quy<BtLd>HaLx1xp6*ZdDcTlF9Cxkq(@c}kLEV@78cw&`P1V_}mG3iixww}s+lF(+kHWJW?$XQ|$pq^Q}1=|Ppg_!w|TsWfU$!m4D(&k6E<IuFwL?O^*{3lqa$o`pJL{JsOUT&4eZ$CzR64?h3`szgD${ChRAWT>R@$&(Z_tb+SSBoRme<d>e17cM8>n$>o1*Zv^pjm=^IwwN<+s|0pNn!f$!t9r1F94=f!xosS2*;N`5pWPs12_z!I1GWFI6#F)@h{?_4h7|hq(M5w_o7qbj}bOJMegK>QBBw<iT$_JrblcuQO%aBFyI9ZRwd*6ex$r`F+>X6tw?b|Nk5SBQ}%Cy5bVmJ$L(No`493JA2{B*QR?$>UbTzzKI7t|oLMF?DC@p^k}+?ZY=1R|5Oh46-SMcT5fltGrFId0&3`RqS<tJ;;BiK4^n*n7vw7vtJhH?cvPrIs_@vBVoka=kJ%Z`%BCNG!rj;JsdxCRe5Cb(ve=4!Wtn6;$Yz@^1_%fELZU8_CG!i;i@g(V+erX;4DMCO0SZ8MNHAI6So=}&JhXn)|mw37){&*nsRruj9%;oQ>lTcd<n^lOt9Wk9PtI@6)EBr?<dJ$N^bI0pIeug1$Yv>6zPR2DGb}IB<s#@8BhM`xh+_H8-sJClCY6bXx9(Zv6@@zoSuVbMlr>DRz!^zw?8;#@$0^pB;Q<~;B38*`tW7DNq{_9O4Frqv5Y+)K)Yy<l#AAgv{XR($9l<XcG=5isNUO2eGp=^rvJ613mL%1%Ck+bl{u)<jxd+0LP@F^_GvHIg}WKQf6L9VIBpfr5WbGDi*xGGg@eByk~@`v<b;unJ9;Ieug!m??Y<S34l0bJ{={19gwhD)90NeM=Q5ZWz7jj!}ufP>RNQQhmDglxSuGcW|bf%-2iSz>WmF+=-Hd#+2350j?1Di8Sz!x5aXatGC6cr<&?C)?sE<%h<+%!5={70^kVeMu9uClH!Zzek%o^^^i2hg|uZg>@R`FZTn5Uk#J;fQsd$Z>aLpwDE%wt&55<M&L&qLWcl+ZsAC~?ooiFS!a1~x+>M|M@GSE2xu-d5uHbwxw8~H%)~%xc?be}(5QZW7$c~C#qa)-EQ4fFnjuBCAW*|UK+;^<rtylmCK0cK@Mdb%&`CyUP<1O$!F0C}4(-<?gGYO-GAxUwz#!V0aObl~R+|TEhy75ya<(rdOvdBBm2yw~t*;MUPrZ;1YW~0{)$^Gz+s7H6>lzHg<DG<L@8TtbcZVJg{Eu_(5<um#<w$i#wt-LI)CKi7LXp2jyUXTyDE~*Ee8!pmdP=G<j@tlWXu8J%TeIcaP?9<ba64neo(VBMElb>?xOnLB+U0^i*D+@<hZ}WqDwq+vm|0^LA*+yQw$Opj^RQmohzL{V(Q<tY*Ccf`3+)<LpFB_q^xbgfWdToBD}l!oU)#h0rXmbN;`Q+98RUhYrr?neS?_d`B(F35<PF*s0X9eAG(D*FLRKG@u{hs;g$2#mL26djtMINM(AdV5jNt0Q7vYMR`?Y}OV-+QgJcIav{F*P)%Q4U9*MX#cJMmIZ3`oBh@J!T0qglFMS6HsY7oZxDz^9UZUXc{}X$3I>jF<Dvit1E@@YBgoi+7!g($Jr<G67dpW$^1qs-ATx+C%tSA1uV6St}CVEM07grE37dVRYwyZ5+H1xf2Gjhv&%u5=KhS7g3|s(OBkWx)aOH8#xVj5S6;0*s>gn$@K3e`v^0?stn6aCiu9s!tHRw>FW%Hia1AYa_$j(T1*-Vc#?4VGSIs21mZw>Ag`+%thMy-XDfi;>0plPEn|k6SLRHGg+KMWfd~z(!Wg*>vh6`91K>h}4H0r+;%ZXRd?`b=m`TqrIT!Q?kSJT<*>Q-~m-eOqZLuSg_Z2k{u;RsL-c(<XG!d`D^c-A!;)=rm&2f)a^5m%nZ`!!;^1CF#fp!V~zx(OE^3-caPX?FY$CD~bm1SRflQIot+y$i7n)d*N8%VOSr}4i>6M(Zr0_h{Ir0`Ye{X?hg*cwcVO+ItKIq&@YlRHQD0PDgzUZxw%7M<f4q3G(RA`m8eg%1wApR{QwC`p%n5|Luz1tMA&&&nRo*9QNXDr&<>x}Y~AAaQaQ5JE%z(k~rDThqk<yu#(d=DD*Id5ohqc0c**ZYs!!8YVL+B6-p%C|>(%Smd239><Rk@Jb4`X_(r-8Pqe}6E&qO+}TqFb^Y}L|0l3<+?dsT0dVCGoTVY%dF#&{@Ixbx<TOMV_%EX+{W-(Ypti1Zw-yWJAm^gEao&v#+77+=E-&Jxk<1>4<Y@a2<Z~n?vfes$_UjYB35xa;_2KUzviIQp)@rA1R^zSxq#O{1u7KOAAlt-7-b>a<vO2c~>Ch|rW1zbPHntF;ZH=F^K<z;5{xmq+j#ve|CPw0x8bm7-wUWBbXVo*SzHk-^K;(};MnXTg<J3V(>IxI%A)--_p6*FKtOXT8+cd6M6!MV}1eGQa3od1qb?V6mo>mg(k!YtsG3d}g3YNC>Z;f1?&`k2)vAmpz%R0es1;DPgL#m`a?Tuf}w5VHfP>X%C+w*8RH@&pXocKVAC`JMSvvfhTDFZ<5lS&Qij|a1zNAtMd%F?v{C&HB@Sp$_7?;C;3F7ZkzVdMcS_bc*leAbzR+15ZiQnoQ&U$J>dS&3djfl`ynIau8b=rWHAqOg|aHZwRG%sdj;@_d?U6U3uY%d6vU7yTx#;!DM;w%@O(ViMX3LI7AJh3YJHQsSW9OA>&daCsAlHJ!Q3nm|A{OprWjDuUdU>Z@4R_C<GLI{GOIhrXUf(E|uJUq2mo7dQxXc{?9Usw;B}SM^>?XXzQAsAwT;9BrJM#nFtbVi{zW4oKV}M5)az&A)hrG0OGwq4_4{y_<3xBLg64I0RywX(g4nDEuY9B}O}gkGhi|P~bhz36;IlzGa5kC^VD4O|!@Yz-+SZnMb2QFzs1jw_TpQ7t7;t({yW~yZTC(9L1SVt7mtet;F0660x#qYT>-RQ<LI;P9*3DSS&z{IBnk3BH~k6DGlvO@EHVdKLvHxFDQVyl-HqmZHo>vAv_TLQo<dDo*hew?OJa%`KFw7o{Qhgl_4wP>WOBO8h}lR!d4A%7@s=w)&560zktZy?ZU$Qlfwk6fe&E7Nee>Vjq@ZB@orb($DT|FXl(=V=L^7rvj<G>TG4|(kK!8~tZy2vt{w_`vk-FcOwb$z87RbIbVgCXWMpBjLwS~?=TfbQbW6N0v)Q_$CnJf_h#3uN?Ef;m+?Y5J7~jqcON#fnTML&h|Ah__7|dNk-v!Flu5aR%&v_rO7B3KLY9pX()#UL!gV0j4njhty@-Wg!+YS*sM;e^C;}mh9&?PP5EVvN+f`0u@oH>Gp;zCP5;c36W-BURiAOOc~RdArGDv1<x)Sw9k!=^E7W7f_CaVsDua`Yj(k@at$&6-{8#;A{IB_X?cr%I5fok@t2z)wO^=Q$~>VB8uhg=idT0%a|iywdhJk?P!}wbJs&byLD8bxO-fb%C3ikPc;sXeYtxKy*6=NvS+4X;=aEV1l<=M2G5UWZ@J+gV1|zdSxsGL+VnH8yX4~i7ji5;HTo-58Gjs=$<|9c15J7Dk2!Atrj%<BdAS!3z0#HO^H<*L_w=W$VB~q%9S}2e0^H^s_`VW9~R1!Sf;LzC?gCSCH^bm5W7i221|r_jqM<wjUl)IH7pAlqS4Y^^iRVZKjYX`PYyu#*DR-75@kS74!P?WR1yy-2*Zkvbo!3{3r>(*skgvI>5+Y)wN?oJ>ZGY)9O6OzNo7h|E!hganZtQE|6CW=!<*cKxnfuNAe*K(^h43#wUe4|G;HSV1@qV*fiBRA2?e1pz}Z`E-pf5%Eum@L;F*T%N2MDpaCxl}Q!Rmt_8LAjuF=k~hEJud6m3dYr^=Vxy)_n8gq=km>Wfru!`~TxulDF@$9Nv!@DqA}Z-<aYqHjlV_X>a=nIpioO@U6G1zyvnC4G-OuOR6H9f=#aiKgvp!%s@ga&Yj2QrBN$YiP~Lv=v0oKXDOwhB_FpI1G134h?l;gPg}sLfo&y8R61xXQ8}$u5eUxYkztQW@5Ba&TV(yi$e#%@rZ-iIE(Bl4P2@@47L@RoNm|~<jt+;+{D#Lf}fZ&Jn)iIgrw0<6ZfNsg`c%X#f!fstr1<WmEH6RsZ&wJjszI%j8KN1Y6e+s-2|WIX_zwH-CW>c0PFe%(%uvjL4kCy%~c?!V0g!@`nx&|q)@;5k0<4Uu1}q-31=F~xd<}BAwbGc%x01m3I~_TO7V#fa?~ry*a(5mDUepN0wAQ%Q%ZE3V_U&<W2fRO6t86BMDDL^+gw!`C}4?bew=O&-uMN*029SfgsSlE=@U7EzZ@^&t;Fkg?2WYk9GY!o##pG2Oi}~MuKz)Pre0)NN(SR`JiEqEeJ=2JrR7L$&%;4y7drsep5a<aPxhM;aGM>w^d1E_q&oy9o=mN@Kog5Og|f3}ptxh3b}G&?iRuRBB)t2gR4z(qfnq;7NoC-6boOa-!7Zfv>T+N54l|aYJ|!mHv$5L%b>)Sm4F%_R)a4Hm(bSD5CKXjnbw9SzzjWBj>qI5zzIiBiXP{<hJ3>CzwSw3D>o@;)1K9xES8+>9>>CP^!7qF$Aw_S3uuuP#nuIwCyaqa+`OL~_QE=irK3ydZGlFZ%bMQ@^iE-oi?d}y1y`>{UF0_cN^$CLn3PBoV%gJ}7W+O3+dD+t+2w;;+K5FHlt4dDET{nz_Y;6UKnErvM0fZTW5zE0Gmts?{hrPGc9wS;8iX^EgM2U{xlph8$m}bX8yU8udV^4LNK!XbbLkO{%0t&OrUjr;O^N#^2(6+_r+k}%gfj{nmbPDc)j0*~TqmQCbjuWF%_7IGL)`U*m-|axGDey<hMa(=dK*`T8+C=dEtIN)OweMvq%Etpv-rBS%C&uNU6@|bXbul#I(EZU!F=S~G!Ypqu_Vb|FPB)<73D)+)B@-95OZVJcvPowBMH8Q76N3oYR7VqEVJ%q@1JjJe4*?F5crC8$TVA>RyftwNIn}%ow)Xm9fBNMpCB5MCGTZrp-+6C;sa_pHhn3)jd)hyC0~Is_nn}27V}n#9#F)!4GO`?=2rH!rze3u0th(*lXYtn7gMNlifVzaw-dEk=eC0N>8aC&8j7P#{T?$FcIqk^X9V?Lz1Aa>zGf&`>u1sd`wIkY0+hxF0*;ds1WKrs@+YDW#Tdw)>nfoT)p&wW5d7$2T+J_$LlibTDboHehOtC(Quz?+jJ6>`10hN0ppa^Mh;jD>dFqH1JPGNtvGc;?iYI-%d8+f#I7ec*c#kF*<LIS^pM4+E%eHvO6ahhfnf+{f-ruS1VrQp#7(N@3AxA`-Q=H=WUK=O>#?SOm?I5+BD6reUYEVJE&@u4BFK2$?P{H}zfO53u}ko)d#po6PcWCM3B3|A57N}y3jT+jUbDw1R>_a(XwyX#t^kPMRwvO^kTRI?3}gk6{kiGtdpq7{0Bf%dWRE@~+8v(Uc}J|19AmI{RxwFE7(5J;0jzfnXP1lwn;<O)n`Gkq-@{SqpIzk5H~*?+8G>(w;~Xv#X5y|o!H=^1#=DOrkINRLgnQxv5WWNoC%zJlA?-mHrMR6v}AGZ>E9lUn9{HBG$2#rSsS6mSZ*lxY)nV=vj$5yS$8tTt3CecYpxft+Fhz!TKSF+eQ{uioL{5)?pp&+c8t)pQI+rb6d78-@zF^4nRQZuN^lB06<=jnd9hEB_`QvZmlG@TAEmkyKtz#F^?SzK5E<yI@{Uv}MGc_RjG9F4Lx*qq_!C5UxR6ls09p`Fj5j6Kd5xBtcfBnp(_QTObjNK3Q!q`|(v6`R$RcH3OW22;0k&)-YVG(UH$WOm_B)Bk`?Nfgj2cUNnU;-afci05{f(fJe<CSCo=4a1{#3qB6eMJIsl;bLM)-(cljJ!9mZPddq56uVwdugDyBiFZ(8(b+gb9xy?5DdSX2S=jmS3_b9RS!Kh;NPx^6DUro_&&mLjr3{^QFXwwgF*K#a@E-O}J=eq6j;ccD(Z&#|L$^7SrkI~ZVP!0LVigt!s941hfIw~kl$qNNIJudd_DRG`}E~#_rC}&bz%CSINa)v!01G*j#OTf3)W2I|Vu7+{q?4+C$UW)TqH~<+G<2t&XUm}>&lM@3tbp&*@_SGq_bKyiq6jhS~tdC^X*}{p&QHR|IQV1yA`3MP91RG?T-bREugSjtSACj2b2m`&gi?pG%@I~5hZKUP{j8S%794NrvVTxMjfMKx<tuOIGtw<``Ji(*AZ?nNcHwW?&XZ+{l1WgW-&Gn!o{*-phA>RsMhX)a&|H*`kA3=@z%On`Wu{O~gpY7)b^S`p(%>W<k1CsK;7s~3~AY8=X%kC`<e)1Nv3w`IPb{nk+i&3<9d%I%NhyCED003CuYLzt($raL^Io78fFU)&^G;$1z!CqPP$chF6uq|-sRS@Mrcp#tw${eE%&<Qx!OVX=SputFl$n~}?#7W0nh-aJLPIP5mp;}YgUWFH0Fz&>?IB%SN`V+*-3z*{K0R^@g(*HR(`;^n39)gNC(|%PQ4=}&*B~Yv(&X=PvSye5Wo;MTEQ<F*e5X^8qzI`|40;PNZVq%kj@*2R$pTpms1p?Vlbe1Y$`|OQ+a>Ai*MtZlh3ke5xs>8*O^OHa=_Sgr~Z_4`%4GkzQ_)=G2eiMW;f0Cb;sW{6KK4fo}j;dXShl6Rp<4uhZuOkto15#i~S$qEkbu3ZF%nH^S;5L+fIeS)aE4FE2<Tda}|LmzzO9mAS>8<av5ZzSZ@xq=|ERAdUR1zHh6s#4}jVo6wlk~d{UBZNrg(}KEG|R?z!JWE~q@cqz`rFAk1k;Wah{y9SL}^eqJPe45AM-)?R7GZ2a|<Nl{sLruB0*4IBX|kQYgQvhO?Hkg9W4NPyi&rO5pA$U86s@)=Kzl?F7bMtz+i6;qVI;5b{hr9TDe)R`_1DIZ$<*nwHz}OSt&0MRK(Dk_^6<)0q%f?=PLeL2BJ~nVOE8$ZQ!ehK@AkHPUw|NsGpRZ;Z%U0Gp1B)=ksIq<-iuVTq7hvmP0L|?Z6(MTo#7a&+BNQ$=<Hu9OG;#!5|gJ3mp`V>d+LfyT6s345@X!$l0EHfzKgM3XdYF%N<oA#L9>fi4#l8wpz4>`mdR7)NN;8p(V%te4JblcUi|7$a{`V+NIKDDlfn3Z+$YvsU3l)RoXCN8R|lLjAV#a!*!CRoos9-wM0Ay55?Bp6PPCeFFY>X7KE2Px}E~+d72CQ^Tdl*DO%JISDcl`0StK>K%qEt*fd5jnp2`-4i#gEQdbr&bVeRMxl?Yfp!80C@+F1kyV6Zp07FmFFbLxVYTo3*A-1kLyV+k`u{0-d3%LVkNqrIOQ$PEHzW4(Fl|41-wOcTKzKTG;8$f|pMu#X6E{Z6@Fu<~bZ_~^IXeYJFpHZNyjzl*kXr8onAaDn^QeP{DZ_^jY1W2WNf~ENNqChMUK9$Y|;Txbh>Q#>LHhcygi0baNx~wa43;+ix6<aw6Qx*@cZXW)Y3PJu^+fl<yw>(f!uz-%YP(=N4Cgel9k0Lu?-CMblN63<nJ)=%VcB*aun~X5jfU@tkC#_Ek)|yd4*E^Dh{fM(Nye>l%6Pb~1!(nl6!xPZxGaI+q_5dGFO{+(V5`ztzJ**obf8~yj*$F$&DdcnAM6{0}PJ^t-5LSWbLeJ6=PDJ6$U_97JJ7CwUfP9x57Sn3Q1B@dl!-<RY#$FN=07mK<X29?%=!-8y@vw3adsx7s?0`cY?U+-S{6q%muLy3Le`Dx&&lfFTumCVNuy`_2BGLv|fQg~8zXbP)KDiu|0y_|7GG<%N=xQp2U2o<1u}iS`VSzrAn{)(!CJXKUOsKKY*UhWk>MHWB-``Nr<$ES99Z#Y@Kmi7$C+*-WZ5sg_ehun@Qb|q%2la%f7`dXt_o^0OtT_gWfUitzT0C%I>ai2h0+HP#AKWx52g&<Ml}GP}i-4T(`&(ovrJf>ni{^vBOg0n^v53c3D0Dg*i8GsrZpIIXtq<2$Clev{t@6g_&0^=~i}>3nyOCX;ptLL?PsnH^MXsYj9XH_vg$LKfI~;rnwL=Z7h}f|;T2}Fp9&#Q{aZIK8s}IVbX{wReZgfP7`x8<bChW3&8$*J(+=FR?<PsGlA$7@BT|ST=qQc8)%C?w}_!!japc4rzAO%4iF*eJBGUZYf7C305a<7Q9n@*thkP>ICd<sL!$YV%hI{*Omz|B<!ZUWCKu(aT)MV5eAPOT@7jZ;R8m}I1g;Vq^E0%$*c7xh+N;m&4N<_d}t>$8Gr39Y~zu60%^t#t=+zsQAhrRqtzm`tHpxj=>>_U_(+VR%?G(%>wse1>oS%@|s`0p1*1Z0BjIg)4;!|Cv=~*{nS?pmS+=REYI5E#KO|gbS*$36zRK*eH+2<%TxbA0k|2W>qekIqHy$aYsITs0Mcws+Dn0pcAzG$)BL$+J$MQX3)|r@@hZ+Q3^=fcwVOnOqcqiDTAZ;(HZK(*^8IVp`2I@&_`j+faFyk!?&mFw;wuU2(FojcuS1S7JgSHqGUe6&U@Jl@DOzowh&ZHMuu<?bXa96D%+tl`o^G1Wa2Io-_vYL;=iNBPZ>=(k|i8tn4Delh;uUvRxz9<C1zLxcR4VpT2$fRC;kqKbL}X~r7(h%erVIUfZuf+FjyRiYTjuHO<F!Ad?0D_6S(+64SisFnkXPP5ia=(KM0>hNJh<1${}IAtgr6QHcqYCVI13eRvTcj#~-a-c#p1*hMv^sOrNYv`=UbhL&9erbj7)AT@aA<`-LTVo_lL#Zo=gD`D3pT4h*X|z#z0Xdb#y247zY27~j|>5M8iOAXInQ5m{dJ&X8_|yWis%`}d$Wc#$liQgjhNk`b>3cRqAX5Po5UoidKC6{U0HnMC@|IPE^V-cZcXkWk9srs|uEhSVf{L>+En+=*fJ?Yltu;LGG}aNje1nmRi!meF~J!<uqxrns_j?BFu6)ea)qdqNU59m$A%>>%Hd@S_7yXC^oigc4?nji)t`4D=Pe>t{~w1l}gJEJ63HfX!X3IyIx!APpJj+1lr@T?dDW^fq~7;`i~37QHTpowmD1cYE*RiFAn^xd8-0Tt9Ixf?ZI>YRLR(B19|$VuPZbICwu+H%c2$=_%5H-d(jRJp@-u$Zb>P?ONULw}G8}Trj}qmulSsp~SiCGwy|@?}7s>304dC4W4>i{5OSSCnf1P3CDuN0jyKrQJ2*{>gqac*Ql)GPuefiQNMO1M?LdG1}4DxiOvBGJ7r2pH@ry(z?}!qLs%ym&BovmB5lR=5Tl)y-PR60yy@Jw-u!o)(`y7o_zl-mW89+7K8`1xWaJ}Fo$8$2l=GjK=YpSrYRKq8roW~Q<~e}MZj?~UkWs(vZ;_+$Zr3BCw4;hRO<qATCQfgw<;78Kz(3Yx*a2xs1nVA1jxikpG2x>}v`^vMT~Ha60AJHn{YRh0xeYeD=mdi=uRt?_EvOe@B<~ccGYf}7*YB4ky13J_z~jnMMY#Mbqo(FQXFX)YvGXiTG3!*Tm{4hk8aT6GXw)D_(!8kEAhrwPJK0(i^5{%PY^Qj%0wfZ0koMFhqL8hb5w!sy0yuPBJB-^^Lpm5i9y@y$*;EyMDV8OgT(J)+mguR!>>zJ-3Zn!p@&OOx_>bg&u;?7aSH0Z8MJ<Td3la|yo(!+uqsi=L%`iIxT;p(@z2z}FqLWwkd|!RZ&=ykXFgsu%m(S-au<t_zFU<Tqe|9K-9o6aXlC|v)8G<eu_6TYAD!3=FDc>7<kvChr?_$Ef9sE-L2NSBBg@N`nM_3)6vW{MYDE5Yn?%;>iy=Mff?b!<4z2gl7ZNtjw+oT)b0iEnl{D~#LT2>@c7+HITp!JZnMM9P6`e;8d=b@0~6@XhIxgPAd8y<y=wN?zsYqIpzPXm!FE2?78)*JS9YdH-K4aT1wFwAW+f5%A`f66nyc&&#v^-5ULtP=ysz&7{Qw)!m+W&!xQ06OP@Yq>CqBv{Tr?athjV0`L~W<4=uP1OORY_0D*3-7Xg<&3%cPmTig^P&sV0)^*6P#%{1Wna@!w71`ssgq|3RT_*tbX>7NLnG8k5TcmwxBU8kOz5pO+TI9fNO}}Cs=X${K?DuXx91FvphImhdomK;vF*M{Hbi?e8_uppe5N|Vv_4{VXE-p8TJjZ*Me5Op^IVLSnqnhnhG&B(@jQ_5dcut!WukCa)^k%2a|jNPASGwImRa=}p7sY4e)Lx15#nyGQP!Y)&80hb*exK_FAF8Qd2BT3<uS+q0a(3!(g|>{6gmY@qz8oLdP>g8S2LXA%cxo$Cd4(Q$>&C*dgqhT+*T9e;_36oz#Lo7#Bs(n6=Uq;NIPIyynLA`Ht2cu`1f?|N9QB<^YVi`F(ZoecuAUI=8R{}Y}Fu#p8*+_?poE<be-qk!+=W{k_4I_9h$WC6b2kkHAHSB9OL=#m1u=|qBshBVYELltUEs-!iiy=9~B__ut(G%%R@3La#e~+zgu!B02JB38&31|bYg^{{aPDiE>F{gFg=WbVT(x2_#|SC3{*#}zOLoCZ$CB=8aP25jUCWz#OXl(C41s`2y4_P1{~!;gBBD=pUjpCiW{2=X{rH+iC5B#1tBGGCKKZC*K#@xt}+HxB1TnU=8$+t&`)m!Pf-`Py!=IHq`?K`f*blvb9;Hvk<fg(J%PwDIL;B${X^bTZ4%8kv&E#I8<vp^Tg+806>g2ruuW2$qef2;BsgTK%DE#su+G9P{q5#TVTRQRy2)wWj^?w;79-H(+ZKH>!G<bv^B8k*xE8;Y&Vq{m_DoV>Mssj%imjz5%XYj;Y3mrAHIPw3`m4>3ZD{$>L1DMu^Bc(AegKNF)1hJZ92S4<4%R;Pzw<PO8Gvd98Ak!-sEt4!MB;M|t;uUZ248s)ar$up55(ESNO8CgL>SZOf^Hor^ja=IHeAI&r(mJ3k&#6%l;{~MF0!9t!iS$dsK_GB50w}mUlLb`w>RvYjps&k{+F2&l2}R*_8jP~JRS=ymQBv@=3is5z{kV5g(eL;(lq}Zt3Og45Be}KLnVA+NEB9T_qY+1*+)4-Vn#Vt84%@Bsvin1st1je2%tftB(4|1<<M(;P^Jz-73)WfS$p9_O2}D_uLh5*y&T#44&s6e{wiD<5=#?g+st6(h{>>>BAHJeTG?672X357L~<`!Vv>Ip>--6vWlD+P%(rHqw3?$M`^peCLGL-HrJ{Lnu&hhm85*d+aADIei*y>sacSY~2W^VJSNLs-eP=1d;fOj6T%>VOTb?qE()uGlnV_~OVM*#qJ=+0UQ6}xQp0q6swvMxj6yvO<q=uB?4`Wu#W~W3cSZe15u@Ouohd4eF^TeKQu<>ljT*T0xD+2Of<w&(B8K=)`5s?c6d0QDAE=icip#6flQoRqw{QO_Uh3-i?qgQnI((`h?P`&FZOEn(~gwF%PrIsQ3-B{qzT@tbUYLDUX(MzabvGELJ4RXU~MAv*vkZ}|5+BgN6@|$}Zu$Ybcy%@-Q`i{Hb^81H`lv=Bbo-^s{;~juuPqpW|rAJcM8le@rd~1XtV-?7m*<^hR$cMy^;aBfe!wEafNonwtpgK+vVzd#E#S7U|ue1-<f)8LMh0CmFx{LwXie!@#v{MVD#7JE8vaZ*F=Y>I#t=I$sC$Qed8Ry4>?_MZefBF02)V6fk<(BV^nV>VcEmg124&|Gl+S=W6H#eVVcdY%?zX>EMkq4H<wE%gj=()B8*QrF<L5M8)`0Z?nXYyWsP5D$G2<iE}x6@(%@*wr4i0g>@P?^xwA0!FRTHqhUk^LZw`HgJLz!Wp=%4sR^h0K#4)#EH}$RR2~chknDx(ONHCDMg8AS}O<w%CnOJfKV%J^~J7GlBCF#}1NEr+%(cFF6&@!_?z{QR_!NbHLhPNa*NB)ISHM{iWB54(aeB9I7}RaOfm@M8>r@N8b_c8-_{V=;)FiQPJstF8sy`SPGnhz>Az0=>ZlR<X%+brzu{&s-45fU(&&W0NZI8p)92b-eRzTrUo@$)a8Lg5>(Snl}CUPnPWpNp;cPf2rmvXVmzL|>AP)WMBELvPq_4o#}9+$3hewV0aaiuU!DQ=?<h8gdV_MwWL)M*2>ouFs6xHEbG3gk)J&68sj9sO+2UJ)ZU12o8TT<k8sG`eY3FcI*&VkL(j}o#g-9|{;x(vwrS0uhF+&H8GFRF-+-V3HZC+<vB`g|e8@QXPr*j!!(0o|^IGhe-DL>|TR~=VsxgI%2X|DSxa3yK*E#hY79SK_$2*6Z&Dx6f^>?fI^EV_A)f!A^Lp8qlrrglLw-d3y&FnJU4dnkWsk=*e9e&T3Jl@zy)SW6DVNGdIy_yaR1Ym+mHR^=?-f#N2on3i(M>8fSm^lh)^NG#7eXpA2hw(peWJBEQvKUKR0yHC^=L4)>MxhQp2`l)~TFrv_nviC5CbY_6Xw-E1XZ8A7s1BRGob{Omvf!SW9k!uvGs{Z7DAlb3#v+-(2WMg|UWjs~Dx2a>Sa~chWFXepOMKp1TO`ybT#=iEF{}j#si{03<jzZSj>Ngp*l0yxX9KG}rM_eV1iih+ujmfmcZR^Y(;2y`$!J=?66aSwZ5TM_3EktYjXYu#)<%DJSff}l6-*)(4jo}uD)ps^^;ee{}Sv7`b)_yL|Wg8mnbttcU+&J_P@EnN@V{qCh0xSe%ci#2eQYxtj7DNZjtQS&6+1_$HLNG?MQ)V6tf2AdcF4{npUx~S1;Kn$9NMg+K90dGBWo5w1+k5U<U`l9NhXGvs)Mk@C@<cDVYC9!{w>?Y+y(I1MM`jXtGlFSJpz7MqFCmcZ3k)vU?G7hXh4$AB@~IxokuR%A0r3Q+aOnFF=b?1>_fXI<m15BuR?{*&E+!P1n-m83%KFVez-$o%S7oNfRt2#6mKs7)mf1{wFKpL>X*`F{U>|h*ZzI&J$Z=3CsCHc~^2C{<H!6$@OEH>_K6L`a+w777QRpYPX@raTcES1Asi_qH)|i?}mp!9$aNsKgCKA9zOkjzoiDUp_8TJS5vvgScC5k*><O<JkbbyZ-?B2%<@>sJs=wP9Z@jwLtl*2_u$%!l0rsZa54q}_c5sK^DH;Ls4ffdL6P6e8`5h6rbP*v~Od-`{v7_!6Urldbairf%&aBg%u(|s?e^B{IETSp6fQi2Plx`xwcNyK58{=%N`(UadFDen?|1~^gn=X0%h+G+*~CXY?_uz?LsY|uPs46hT>YMM4kuTO|m3T1E!f!w@`UWJU>hJDj5rU1g2ix0!JoabbuQA3AC@f9GKu|uTmP@CoErh3XGActmrZmCbJJNF5jcWFgI2krJGyDUNz_;ksDkd!l}$j40p(1TjJRztiAfpm!%J>7uW8fSFo^xH$xdf?2+Zr8aa_Lm$D1Hmjgg`mZ-NZ_6Uvo~0wWEF0@umYUwTdbx17vAB{8Fmf0z4d9xfMG|tAjZbjgT^s@Y<0OJJUA5kbtGnhCWIW^^uD@Pg5Cr=nC4KIsJgm*jnRU1r$Yy8A}1AMA?VrluBR!&>2^kaejD<8G2)afz?oSU>fI%za4w~>HKBP9&CXI2^3I-Md3WjfQ%v<sUG8wg^WKkPn}kF(ZaHXwqC*icoB^SDA$;28BND{}E-B>YQz7ptm7xh$L@2Q2{LrIdl+lhFQ<=c{4YIBM=71mofpWO)3}LfOH_a1N668VIYW*NjYh{*b8bAToPHnQG)gPiLrT=jB>%x<x@E64aeF<aGD^+pQ(Sxa3l4?RoH4)DgMon19c?h%11(>tCk_YM0WUEqJ{LONrVvZ$EhI=4<438^oQhGgnJj1?ui#9_?7U6zw6o3;5R-haRPNyRw2cVnS960){)1{hle?*&$Ph%9Ik%jRbI%2s2tYqKs2jLK0<XJ?mb#MPca!}BXzfc~uDh`^gC$`E;se37spQe##0B1F&&Lp>}hnS=X%ZPb+Tx_LyS7IBR$_VfzorOPuT&SJiAK#!U&^TI#XnQx!e2V(<ZuXiW6y<7#BA>l0CiS>1FPhbBqAR<N^QrR)=mmFa97C=@32@AdaIwWu%sZD<LMVsGmfCSlmn2HT2b}h{f`-Lm_OMM<O;68)f<8Y646*7)-q6}fmT^7D5K&i_@xJo|Jm1VMX@A}h(`Zp?7O*+23Q}V<CPbNM{Bp+twHkxcD(bJ%qW|^~!tc^=t|qrOr`sW`9f%t>m>sW4)6+_@)+<v9rb8141#Q)n@v-4<7lcsUsUJf<{%A9Fq<w2Ve0!s?bUh;%f;fI_B>are{VEQWLI(J)Jr4}tNfSWiM}L<%Y+mX!0y>D);}NKiymj5ef+(J1dQ+XsHYf9#`v8*|wZZ{}>2yjz*XyTh11tFexplxXE6J1L{K@`-Fs;c=`2O$+%cTCJ$zlF{wx>R^%NlV^rkhO0`7FZNUMuk(0oZ<_CrovMyJlOLSQ%C_!oAi_hif6d&J@*h|6H=2Zi(nUL1vEyXLX52yH|iJFb4l?P9~nKel&h-&G}r05lLMg0xHyjpJY2r1q8k;L}{yJ4}WRI$5}p|AWv|v3{#5(n;>LG0AMc(L_jh=z>{_Er>9s{bno!w%BI<;7+B@X=)N_oGtknIhKQwMw!MkX_RG?7Fhkvd8?C0v=%PVGbDIb))WrJ}U+ow_EO<OW#^e%_rbT}U;NV715%6!bdMZ%mIP^ODh|&qSr*>G<B&Q5Aroh+Doo0c;yN%VBHwGyK6>T06&FqO*h$aDWCrm|oTGuBT7HIHz4Lc*MI}AWGE0io=E=2TC+>N#J^cS5&o``bPdAH%wXiR6v54^xyB?UZyf(({AXolPYVlfwvqe1$>JO76x5^nG6--&&?&@yar*%H?J6)%i_&x?-Yujmy*om8oMYv@5GklLIH7(z(&;F^*jhf(V3Kf+-p_(s1|)of7iK8h-p7?JKikI#qDJHf~x0oRBxmtT;2GeW?KTowRYxo$38L=1tXSh~GkeJ}-8P|*3p<O`sGAq&ZD4^B*jEE-0cD7|ZfaWSO<1R(Zg5p<Ji-rx%NE&5JvoHnq;zIE8j&EseQCegINrFa#)THBo`;t_>?cYlIaIa{z<X=rB&hkAO{Iki{ELlTisVad>Kxi%j&ZCu3R)md1SuXsJQ7!c+_N#bmYVR>A6z8JJwdyg{Y#IGdXe&+LH_6EXihVosm+G^=Oj(`!5KPXxEmkuk)sOFZl`lUDKd&6b!Y}3#$lPKL^%ejzX-{Uj;9#rn7*XU&-*#llFLg_!4430i!W(bQ$mIp@cHUHT+KNQ@1iUep3+svY$jRz0VBknQ4+I&#QV}+&i(xm1`3l_>r6q&@#yVG6lD$u47a`=2@6;s8IAbd_C$Lx=f;E8%PlrP~<q?Zbor53CE0zhU6uom?(j(g}RbupcoykZ&pyhSq*);Y@1x&I{!^#UQyi#XT7z35BO8n|a0me>%q6yB*S+0t)sTyv=Oh_#Eog>i`g3{)J^P)MWMX>LliG>;j%S+Z~>J&nk82y%qy-GvtYi}M{lFC(TTPd_FgqhUQSHQ8Pi0-txGxIUPs!d0XYr$vaZ!uZ#F0{p<0-e0}L@EgIvJF4#mMi)Z^29Xc4;EQ6o(o)f%n<y5_LjbHeoUjS~&&CXdDl@6F=0ek&9zpuD<;XtQ3SE3T9U~$d9vMV%;lTlLu>B7Lf^sY=(IZNB*Aj~5$TuMllfpk);WlExdb3kD5<srorV&3zgqR_ZR>((hAUibYzrVC}!HPI2kGPf?If<hUar^8KXA<M;N5;U_^ku}#shhLznh?CY*c8Ko$o5jzp+zfg9-uUP0U>jiBkVwPZpj+x4R-7-+fas$dqYB^R`Up^7HOTuL6{lcO2<L2>K_VFCMNqPdEg1?WZ@0%Ak9mvA+SCAsj8Z}cRcVRa+7a|KC{bl*Mc_EDYUuTYHR$5UI{PrzxMW#CT4$w`v6#G1F`-ex4vXmRG6%HBHiQBJ>rqoA>EY(G*T2+AEu0qg*CrK9Z}ltL=UruX9EBAK}xN-Isc}P%-)rEXy;rpO!)Jo%M;rT3kGgC#Q&&B5<r2VfCa3}1bb~87w)A|w!m}Arze9)m0g)dPZO^iKR9IbHBfU7oUH@ZEjNtf9j4YoIk1y;dl^hc7+WM<t(vBObVgJ4)cBw&`V9D8r#>-{{03yqp(EY)X`1)_uFOFc*sp+xx$U!kxR%jQm~Enw&Ip^5XW9P_2%wb#!q715RZSi++Oq$R&5D2B1s<i()XF3nJxnQ*pVURmir~Y~;8lLNLAO+t!(H1JQy=3pRuXLWbXXaed~%Z5FGsq=o}Is6v~+CR_cj$lz~&iZ2*-@J8|5jAr?32}BxV7h+g8G!&p7DGA<WbmbWEwvKiEm+`%cuEj&IUSq~G{qDRhd+*5&WcrJQL9RO*e>&4CjuOzc1832!h2b}<aDy-;j6$R!A7K6_N$zG~Rqc?s2)fjbu*q`f9|*lY5YDQ)pF<eAXmwgE03!s3Tnig}@eYozU1mxlq9jxEE`D(y^5G2>KfXWg)^f}ng8QSF&h^-(T`9v~qZ(@1`!05S3|!LDLHpRzv)^WF{c-wkIH;n{GtwwZc%OeY=$MD($yC=hyko&Ka{$Xx;84Ok`wV4iC^2Pf%?<T86Mq|S~^_+v$OlXT8u^KgYpQUprE@jd$niYh6@kT<SVp<YP{K&>4}i%H6#;+7hV4FEF9tfGz>7MH_h0<Q2wJ0_Vd0OO5RnM*IEH8D|qk<h<dYDr6Cl|72l4&jK4E4kDXNB0@FSd~7KKqyenzLGskNnNhd`w*qQI^0WG2r+4Hcn#3om8|vm%*HN)Z|tnzhuy*e1HQsK=~1Y#c`crR0dP3gNq}>~!1AP#45d|mS{DnF%X|fxXk*-q|257S)ZGTs5quLzsvtmyUGaB|zd;-_WE+k-$t9XcZas=RLx%svrYe@I{FK6yg92@zazU<*(iL#yZ{-%0G6sbvvK9qF&1OWt$M{aY<w2U{3#4M}#n6pE1!$fR2TFXLv|~ogv{e!-M5mlHQx=!Kwh|EdV6TeSK+#lwb4KV+E)R*~Mj_A|+z)<;HQXWd)PdtR_dw$7c(}v>3WSXdP`|YFH$nZ9?D^BK+5I3PIn%FgO|aVGMsve*w~kX#htGGOSSng0NWuy=5@nCth6ynig3Om9hx++3l@15k15bo0{3YtyWM@5{uAGVyo5&+F<2WXV0xfhz;^8JaHAsyHj0)zU;bQp9>CW944SqHSBh`-c&+mSwd|!+5Zsx6h*$yBc6TRfVE0KHxlFH|E;3Ij!z?JTI9hdW-gsiWK;iF)-gRzcdqE5%fb!QK}rV_q<H-}qCv@O6J^-y{Xm{jUO!SuVoPK~JV{=I}Crm)y1h%H-a3+*MeOiP>qQ$LAc0gK9uuN1r{F<J1+FsiEN_XX;Ca}r6A$W$nre(4eO_AB%88SC_Qt9@o+=qLSl6f<x4&aK&@fwshwM6d6ZN_c253sr4s)}pCpuwe55w+p`JG?s<g=^g{u*OfrBTOg=y1?x=#)nZf?>@z8w>r36H$UdzsMFl}-CyF0Y!!&6Fd#;02WLxlwyNe-(y7Z|Clg|}cGp~U<Fo-s|g|DtLzI$-=d`Lx4QEChs|EwTn(Huyb2@V-LOeh+p*2?YiNte!%Je14dVVm*-ZU9pXxFA6zZm08t;Usre&vQ8(*lT8oaZrFc`S38A5%e=&yd+jV45#*?uR$W2L(IzgWX!||P?7gr`==8wsz<S-;7j12GPn1xC*<0w3G3R_+F(xAe-Nmn^YV8ZCu-Znfnj$gv(2#tU5AqR%VVSQ3h0zh=4{(%+j%+B9C4@+m%_b0$|V7fXIyrhqKEdPDHPeJs;fva3-S}f=Wp!ViQeL)Iy@Yam8@CEh?>q;fBdk?6Tf75BssohFGug_CHsX_nZTIt@$g8eOW1XVR46{v@$28aWYsY`bs*=gA5We*S?_u(rYt58EB`H4?>}6Q^+dTJuVg3@w|H{6sc9oDv4X7G&xy`CIyby}9*;b7?Xg)<9z40PBl!V<#$Hy6!$NB9ZJRC<RL<K51yP!U3v{nPI_>sD!Vz3Nn+Ua}ww_Yq)SzUp`GI+L_WyD-d_mt9_E`t0If)}B-^Akp+k1T?Y+k1Kxg~TggWARoI2ol&BbWp;WC{5z_U@LwK!d}$Vr4&~<NJNgo2K9O=}1x}gTbEF5ZaX?4ggXCe%0SrJLGM@?K>R9^ht)^Ujo&~lT>;WSW*M?g>@WBkstvb?`;fdX1%Mx$UK)QD<+`o^QT0kA)fUyrf^<VA!B_m=^_P%tx9bB?L*wGl6xtS3HV*U$G%<FE-+wK0B)VB860PEEL`+jtora<r5+~jSQCkH(3XIMg0@Yn8adsBHK(x7iQ}%Ey90nj>aGWvEXS<eaOjDn$}T#zM8p)5@TgK`;|1~9aDvG5v@fQhJtfAe(luYC-6~A(*nn8`gfSuU!V;b<9k&>@;IjksXyfC{1y}dV;n}YI-B@@qqngNC3hYSSLb?C)f-e>AS62(V5g<dAAdp{%o5fy<LnHqMr00t1RT<#rKkU?GA@jZ`F$J=YtFsEh@WZRrTgbSZx^G~+$&O_Dk&fI{TwQdj3Kp+i@euNR)?$18ZrapxJ~?<3Z$sS{{u)Z+rBvt95q%*f6O`5UaKe}j=3J;oApP~oC=1~2@UX6=PeEgfKgTR@>z=9MBJCImUU9rA+2*_e(ev{qxGFTvc`-1mQ?thf(Uj*X;?T@>*ooJgER7OUnA>fmoWR{BZUUS>zE6*}F6)@pjxP#NR~okh1y5%Uo=yg$*HDWCg_PWW07SOQ-2o<CJWt5prLTm>x|pr!Hd^94gR;46{~sEvtpxVLRMKQU^SfJ-8g@P$xf~wLOE9nSL(ezLcDaTcvsjROX39VnamItO`6J<a!;eo`%V}j$s~mp;a1_fVjHt(fjq4aRhze{%$484{;{mt9Uz&i(c2OO~js_FqA$Uu?D3^C5kwyT6drWf8fxBh=5QSz(1yD~G*$hY~7~DGMjZ=W0rKAHyR~4*r7G8;68Je@>z#(<EHQ8em3ql&8zscxIbacNV@BpFI!EZiDfV`r-5G;CMuI;2VzobKu7G=8gjxmxGC1i}}e>m7Ktpr<(K$jm2VU~L#8n#^S{(y^gUZy$rtFkGmV8LW?X8{tXDg+mAK~M4`Dj?ATYDH>1;@Ebf<}I0tI7_q(=(gxr4V?fVXd9R}oCPFnO+u!MRRdm(u7Z4DM|*&j3FmN8XT(MMyMw|zW1>J&`xrEAOW$Xp(8Z&r-}gd?g>Y(9Z?H4e7AH>nUpFJOQjOf_yhr_x_^fG5y~pMkE3+^Q+KbRRRH5BDqQ7i*4e*VNIc>#I>oMPy=H&3OeiW|ultp!W@YBMyp!QOXk5r6vloP*ZJdx4@Ou)4<s)<>VGFrSo7b!@_Q@(BJy@zNIe-)54e~!)uRzJ95^|RmF%`*UFpzO;~8e$QlIo*$@x~5R$_r!b=%517;`6Mf#!#amh?<!R;`f^YV5K1zVTQVw>eUz;zi3Y0DR(?rr@Jg0gXj3c(oY@Q1^yf<FO<}92C(KY;>aUr`NIPj}e&=5GYW)~(z6j{&J~&2q>^k76wRMq*(U?k~ZhcGEvFweUmL_%rJwILLxdME4M%5JJ8sg_#T*F`owC*GVrW0to0EQdQG#Cw!r#v)0GmXdwYiBGA*YW~#+)6Da=y>{0t*B0ksVtxc(yq4%A<M!MVy+Or@@>|&sYY@u=n*K%uFonF+}#;TJ8kAT80uJ$O%*-XT4mD082jpXop`0j==;StYgt#?)MPQ)>AgAoZ>OxL3GXsUoq|~}=*7nPu*xh+E4Xq1J5*+CTk*xdt{@`OB*X@q`c^R#EUV@x{xeIdwQ?#QkCGTIAw8-eqvR%NM7-oWLo2b=6gesPM7k5EDCPSSE*5e!U{%ZR2S90tQYk>VKn=I0S_{Cy1h>QOLoDAygd|<WMi=0vjG-F5-k)v)cDNQ}m0PP!W?J8~!w3H>y5;X4+!sQ4??-q_U@G23sSxVLqut;?A@44PfFm-Zs1*+bN#g!-6pzG5Kk(9W*#VB{3*WP8gZ$ouIOpfQlx5JlalhxVaiVUT#b+=|bf`25FHmEbVU}@$R5kt<Gyc$0DdZidHx%Pnyn}}|*BD__CH}ACltmlfBWINcD<lyRT@!SyHFx1}GDce22`X>m@h<A1M)Yj7GC*OteZoO+&~UmCu@ledg|Hk64iMxtKSh?hYw7<LpXqS&JKIoE<Jq>wVHoM^(~_xF8IR~ooUxueT{&2VTj`ip9L~P-l~=ml*$3BojcH=9`#+y}>G6<aono!_qU+mLCO7?7-i)Y`w+yfdLq*_<p}xZXdj-%zMJv^rRY);7?b@q9d<Gnbfe}pFZfzia)U9k*tR?2CrFOzTM_rSIv`MhgW-Id}e)01^xfHy#t|!tC_Nk%5A&|~H{5gGALM-guwf{~7w~q20G2@j>ZZ0LXobY)zdOFn`7!r;Q(Q(cRT`}aHSr8dCdT`3ow_b#KRhlkf6c2Q8kR4!+5*)zZ*OMPAdO<nH2_=tkEj=4!(Qv?b*Kr*iws)Qu+ya$EXIx_vH3$SQc{qZ=Ev2vi6?Y{JuW3T?FjM)Eni0CbzG_eN&@1bz(#Blb%XObUK+G;_*Le_;5^K1=jinZZ%UMnGsqzaDOOmcNb0V}I8B{-&g=y-JkXykJ6VN%LFb|$349sbkPMyV5-6rFY7a*tyP=<khLw~%(Ks(^iAe!?V>w>S0Ilf8%-3%_131RAnO$lei1beprkWw;yCJx`>(1uW6&i1%KYSu0=tB*Cdllgl?uTRHVdt1e~h8+&_FUYaI?sWg1NxNsG{My_%M6RHIJ(sqFlmM~PdfInt1!0!8?q$W>#=kQVY&T&FH-bHqS*}2z$KOM<MxW?di}(3Wab|iB3Rrw)FQm<VSXr(rmTon*;TKVKN1`?6K?M!95n5?M7g-ZF5&jTb`9GEOx5#ir>wV}9R)G~Nb&{=v3dO!R5_Jb^(MZ&Y0Tt<N5OJPETaDnB5RNC$$1Sm1wr0mNJNbHSJeLL_xg?2}F}QYkRz)J=)2z+H-+?b&1oLWHZX%joEt^-o><E?MmxRy0f&(GU5br2^n~E1to~v@@zOhL<kA<=W_s-jf5&#<f{OPeV2H~Ecz$y-C(6+b@-6l|Cbxq9hjYg2Ew>B3mc)xV|yM|@bA}?fD!x%rex5{I7<nYt2XknCr3n69P`u$B-jZFfKMq|S+<xG~d3+#%Lq-2ICkv4Zy@8J7SW1Ln`Erf40-&1)SL3T3!iZ*&a^+5FUn1Ckru{csM?C4r6*RrNNQktg2Jjw4~=zyR&$*Nz)0D>KZ4#~xtQYYm8V63IxHr`<Yyl({Rccnl*5NSlz1^@s60stcb065Al3e{G1_hXGmDbQ=tKOE9s^PG2hf+|4&wPbTEyLU<%`MqhAOaxc}02~Ai0?q^R0}TX|fdrAZ$d5UtInm-j1gLb=;uBm?&4N@)g?>rIdqyZ|elSQj`I;pO;ptH3?A2*nZRqNJpgGkevZNImg`fhkQ}@{^V-Xmp?$nqP&n|Uku{=5yN{2HWDAj>f6_Q{~6GH=mA(Eg-j}A+Z2Db#wf#obi)8uqk9i4qF5>tc2b3Gf(227)1f)J2t-~bwZ>DncHYuDbb4>q!FF%s$5+%KV@yO(%;$lBg2TZ^rMBye<(y~eJkY<CVBx(lTJ8+;Afn~M&=*;||$vf%#Q_G|C(Kv5Cz4ijL<mW@@yg&3DEL?V%+bod&2d{N(7Mr9g4CRw=!B2M>vtgUVLo*Crk=b8FtTjK3`WUYpg_mo;dpId#oap}hO)}WWTHeLV}xwk+su(M$SJEe;kAyE>a^X_e!(8`0`_K(|58jXJth=U|F|3e@yzKiI4?0sBb%SHc-iWlV?*cJ5W&d@n95aDYL`fR})oR7QvLAg;sGPg61M4*JFbJh-pxL1S`zSXcG9uI^B@t&>6qA(zgiHi`(&m}_%^yrRXbgd(d{T(AahW-4|HRQ+Kje7xzfW^7@-hO=S{r~LTId(5@RR4Xoyrk?8&UHg_{ofCE>Y+;TGL1k(q&O5_f!i9yN5iE;;`TOLyBL9zh~yuH-&q6{!Bfr0bXW)xMX0kvTx6~nHutVM=UnVp%_WO2J+4_~+#r^8M`P!vgRKtJ0l^Uw`LlbZp+9bR*si&Gt;9*^oPYZ$8}jTm_$9mgh`&1?B8d3Vl6HHM2ru}vrLSFV%&UFQ3)!p`HYsKuxfa`jmLBS2vpAiI)1k2M>Fl5hF;Nr~aa0FGVMG`Tn%c#>*Ak)x`h&idA5(BSa=*fJ$Cmw`Kf&X3&wy+8XWr)4&J&zOAVS3mg$R)ia#<K(KCcEzKX36P>nLH^($^s#Hw3nG?jQl%{M<WsvLpA(XW!j;oiBLDhrO;rzP)yqaVhlKKwUKFE;eE}3^s(pC__=RiY_7hvj=%e9K^YcEZxcfZzbbC^%`Lov!(;{#+Th~MCgJ<eq@odMG;6`_{%CYZ&tEBLS_khe&0X?y2b(yTx;*|eXZO~p<`TdSE$Vn!}E=x5k@GtJ#KWbBlLAmC(wRBLQh=saWX5l=x^&7KlWqz+?r(E8V`xtJsD}z+im>y+T?^6<@$S_02QQs^08(}w(RKQV(HE)j_%L+oq4w%H}xpBAHMhZ`s24oz{j3fMs}|^GVJ!}4n5Khv+Qu~!j+hJ$eZ@aATRem=FOiSnmM%r=Wb;`m2TyJ+;+F{4Z8SVx3~LN8{ISaq*LI7#seDr8+QUy>SSZmYtqEZeh`vOtaQvN)AQwtVign=x&;)y=J0p8gbVyy%LECOOm{sa-eU)e#QmpKKW*+jA<nGMK+%PY&1P$76lW&N?96heG55o<|8Hofr)gn)ujTvmg03SOd{T_8Ub-&{qm#Vqxbad~C?)S>7g3&E&rM83{VKLb$m^J2VL?iN*WL>LnwwDPaywB(gnEw=xv;=1Te_9e*Gu*oT_AsyG1EkeVq+y6%jU22yVsv;6T?v7Q|Tg5x-*Y>Zjhf`h_P|nw~A=-BTF}C#*+7$A=(`g5eQ+A+>SK^(o#xb#3KyR7MqIHf_NBV^mnfPzhU%s*xLCSluW&Mo_GXUd1u7PgYI8JzWkVxkiZMhUyMMS0z{$^p_9+?_mj^d5BFn(83)Y`93a2|5!V{*Vtex0-L`aaqlC=w%@4Pqd-N6E#rT}7i*Oxur%j5GP8+x9q6lxGCznlt{v5;iPrAnn^2;>19!QCxh`Kozj5hE4im*h_BMKBqZ}w0fl+NAj)riF&8FzQ@izb$Az0!F#5&LS^;va<Nv*`i@Us@SE8|EfxDirk8Xeb*7CtdSA(6wt4xgcA<DBm40thHSU`t<=-_t<K0sm<n}z6|uRWF*BhQ(CA|x5cB85*5Z4BV^s?3;kSuUmWzF)vQ45`Qfhia;t)cNdG}98H{+kXFW35NL76QFa`NymrmkEs!1qrXeMb`x<ruKd>Wl)gKKDLNYFHV+wXmUqegQO;cqD;uoW1#De2hl8baE8qxxHkq!S$D<z7O@RKP-3;=qDlE*D7Z6%k>X3@Wpk*D>pJy|2=y<!3Tcp-hf$ww+uge0zEFZe~yzQ1*Sh)~$kxV0NmW<d4XYT`wm>p@~@y!g6F4PzAUZSgSVjL<ty0)DB%ZC<<(3QYJfQQ)_;Q&3U3s9s>l)P%!jeyeK22E;w>)69WQ?S1Z@UQ`7U&fh_l9R8BtW;PW1FKNum$G^01dgG5%s&Jphk@3yyo$$<ie0}I4H&!f;Zc|Vnh42K5Icwn&eVaCRa!K_Op0jZ3n5|AaaPeeiHMi$brQf4dy(1qA$z1K3CcyFF(VzxH1II|`;qX|n{278H6b5fZuYkEKmn9qZd;K1?l(-MG3Gv-VHdY|Y&14RLZQr&De8=fejm5^Ws3z`ZX+JPW?nye%0sG{Ows*_lUx^$v3v65TjFdb7+7Bp;{Os2Nq33Q=(IIOnjz>rcqpGSJ6hxeQh>G8N>O|GAFu;GKi@T{uaST^i>2nG;wO3W%o%k`_nfo8xrB{Gf}IG#?%d_+fQ&4-7>VXzX8`o+(2S-q^q9i45>Q3rA)osKOmq6Sa~0|z~r4LrNq%~}<;`05qHz&O{uDc){oXER}EIWmIzod2W5nb?VKolc~X;;cg(6%STHXmCZvRxEQOP_dyPFhO9jDCs*<yRbpXE_pU~?h)zpIni*4Q0`Xp!@yu*n)YK+P_cm;s@xc~n#5LRE>&5F%Gyk+LLm%WFhTH6r_)*IL_VqJL_I0yL_9@pdb+c^)6rJSoYk#-A=pH|6+UfGiz7QO6N1PML%Bn6+#Q+_zS(RXW4*IJRa*_?0V!Qw7{?`g*!di4mzuBz2pMxV>cO(<)(DE!qbJ=(?+$vP&ZlBJOrC2};UFQ=R-&<BA)quGXwr+JEM;PHE;255B_he#F=1%NjHf!|Uh5H=)KHFs*3?L>ITu(gKw%lBtTi1v2xzvU3fuc`2aV*76~}^=IBP*vS<vXHM@&MkiQ6JD%t>)@z_2#wY{{}QyWVhl8LT&0>C0_s4(3E)u;@WWgF~`pHnWm_ESa^clxd<gPrjGKc^r(&U&i-Z)e3#MLe4nzFd)nZnayluk@WC@Ac-Hk+Ek6^EF4nl8T62i<_k)v6C1;rc&dn}arA*&zsguBC>hAYz)lcm!8A>dIY1u^=h>azNzl!lIcKNSS#~sMnPbt$QhUq>o#?=l1>yv~>_D3q0w~ZPOO}BM1*WyfflbNn3c{etDae{KJNxEz4tgvEhLunN_{3tv0KvgRlOcgAX;=w}#$gvC5aYy8Ok^^YOvN_q$`{+e_xeA`7%uNhW_{K0PT>E@+!~Vb4B_r9W7YnyAqw8k-9sp&+0iVdxgnAnI>-y%E?dj}&U9?*{+Ub2&qU<RmV(~K^=sQP_nto)S+kViGR)7JS7YKmX=P_;i*k|7)cb$zwf1h7YZn83cJFub|6K$fbuIci24Q3IHCS5f2n)c0M;k=JS!Osiy`K^e$v7K4b0+YBqyUhG$NC@R1PWk)n808*War4ve|_J6Kj7fJTSoZg^Da)_7aC@UgM&F~3<?S#;RRo4DS;4w5B*<~;1U!dt)0t{486UJ?KOV50dmkpk!UPav;L3#WMeM9xsH+XbFeW8OZ)`*AmN}NvyAYy^cNc+Oa&B7Y+`qD`?|I7i@lEHyYu$1H_6MN+}DWynseMBKwJFYbxS}13JHw`3?ONMWQUI#%7)Q3JVx)xZ@G68x@RX*h&1QT__2N14vM&Ae2^(S7F)u?M_$Ok*1dDj8Kk6>P*r8bY6g_fArEo>(8bk=es|4zS6g)M+f~*s^%PCYeH0o>p}9)K%Z#GTmePn$*{S0*o}M#0`%9-?$ddf<@VLg?D#qsQ_;1Lswau2+DjDCA#KS`e14(om5Q?)9(bV^kS}TYjnT)2Qk%}ZvWcoa?_E`zmK6<bj2^`Cf@;q;_LC&$&1T(?JEOP`DsI}Q?lcN+>Iu*vkc#ndDB1RMxtuoPSa6waT!oyD8%kFf!w9U9QmeOc!waq$fX1tjaFOVD@y1)V<El}{t@V3dDZ5yWcLczsiFija1%3`bsD3s1x&U(-U&1P|WE$MnMC73iB%_xAB_Cql+6kHfwp37`-$+$Ewm&?=81Cx>2?PM~li$NGDH(u(ZbzT@{Xk4FYXa*t!f<P^-EX~Sf7%xS}Vm{B)&~`YW=;2bO53rfh1Q(BE4Pge*XqxeR!C|1f53mM%n4S4t?7Y}VJDmq;axfE2#nVq?Xyebh4^LRLvav$AWLz#!J2+S<f+jy$H%pzfwfcYpwmqI1h(~*$#)APGs?PsJ{>G1%o)#adt+7AkgC5L`JtpNP$CkREE$La&pMM4)+OIvD*KT)YtyrCt-h32@4ob4oToZ8EvU9IT<C)rE^Y(~zK@sHm_%(M@yT?qbY{lZTuoo0Pre1tFhD%l5HfE}z_0bXO+D^kufEqlHN@$~x+|CXqm2AA{nfsSyv)W}%r^x)p-*)&=7azKyuSW#a(#RY)hE~IjAgJ`44JZv>RH@A8F>aRBp&22F%}K6j_29!9dRGsO>T?P+AJ+S!jZWk8DCAIxVmUmOhTa`B%H;VhH5?iaynun(2F>Z-f})xw3e+&FWuyiU4GWj(EI%Y5iGryg#O9$yB8XZYFAIxk_C`si=2)@fjV4-){Ltt#N%u+5CZ^M*plEJXXNqgr)TvCGNmW7WxzcP@sjSsZw-u>nSg=ZlvYW}w%9F`tGHW{xoQB6D&6qfyhKq_&QcVa9&)PX{R<T;AadbjUF>KBbg?hMnbX6ag1&SU7MAW9LfL1FO&nJ_~WS)!N=E(wcfyW-3oYZjWe{7^q&;&{Y<;jRsHEcG{*1byA##W>5!AHZ=XO71zzGI{7vTnGB#3(KD0aJ}1HCGE|+&}a&NSY1UP7U?`p7V<AIgmS?&ikWbbv0z1-d1U?wdN*^k4{C!<`H3@8T5;zTEi7xRP4l8>9jCYW?FHY95PR%Sw1GA37Mpd&1OI|_~=AP4Xn|4AR06p4BP&(6J@4UHdc-sn$J=W0>DdswEKXb=lO?BLdqR$*X-?27#;?m`OF0k;6iYaLgXV4BBcT^aD=`fn{9*VVl@-20}{w>H-dHj7afiT<0*YB2myNVG&YurtT-0`F-e9VBw0AfwGFl=A3ae7hWYCdXl7G4vEQhKw;4v`fF7eT03aTcP2}NtG#clD9(f;>!H5*g&*alsF&veGDu!mHLB@bG12P~20D=H+L2%kfR%BZgWe}MpjF4<`h@|iJYNpA@2q;Nw>W(hc;@o9lQkz<}Sg&I5&;mb?7sBMf3^|8PL-qv1rjb`(fMHC-9sG$@FdIP~3|9&x))_2wM{#39!Vta@qX1nuuO}`9ga0B4`B6@}+=JSSQmFfTL9e7mrlhhMFokGtkaM|3FCB*fUE!>>N!l^SeGpr{90n?iUP$m8c6v6JId2XvAXU9gMIw|>dY_JdqiqbTt^|l75JuJ})Cj~8`(qD?c~M=({d^5i@?Bi3pOmy%d6P`kpPc(|kS>WU_%s`JJ~1U0p!?Of3Kyxk)szNxWgs;5S}`MChb*{Hg)#*N^htDPmFxtjxLL>SIhT5s(@p5byHmuDKv1Py*RolJ(}yMW?m%x5Y;La6WXkNRf25#pYap1drP?Z@V4(SB4NsunxIonW@%|6xD?h^!$=SJA3_pGt_pC7_1D9Fo!3r3IAY_ca@nL&Z67w1gAx1rym?s7q-}{rfK)c&lbX+8!5ftO0eDcGaQ79%=Fba$3p!RwMUycd=6A#VZhH!C6;g>sPzkR<#p9UW*&~WrqH`8Y-f2C<r(7{M6`GZ>`xDlao5s4)A<TJUs9>j(&=`;_eBKr^q;-du0Lf8ydW;S<z%tJbfy0%i|E^-*+2)N@`tE2)CPggn~vp64T+CY^R7@1WixswUrxz75}k2`5Dy3#c820Gz}?h4Kf`p`Pu8$$t3&X}&!3~9DaIzw}B*4FR_mq{c%<9C>PjW{hz!Q27l`&hMA<@`GkEWJix7$p%oqt9_M0g>9dV&+dfZ^hA>cHS_4LSJ_}G};8Zw#d%}*U%iNBV4ma-|oOU{38q&L9V+`VBQ6;mon_qRRY-#1)lTerF_hEx_?;gXLJFIOO=He`NSE&jU$FU)PaZ=xZSWV;OuPndBKk=Lss*|vX&>j5s`eTN(PgDY&0J%!xtM+)|pQnm;oE;eJ;VIVLwN{PUjlkle;=M0Cp}rGqk!Y%9;-Ws^WQ7X8quO8HPMt9pEK-hQ{n>*3KEQx+5DMWH&yZ|ITBDY9A)TUzb=2nTh9#Vprxun>)^9+gvjrOzEvUxZ`O<&)&fn07^gTxne>YZ0~M~rb_53tu}jVRpR4q_F1fM##8qB-Sg>;Zqjnfb<WMiy;b7a_vhI^U8b*q8~Y|p*XS6)Tyz}6-e=(mVXa~x*h+gfLDituaoD4>tJ^j}Nexm1%#nfWq-xJR6N$QS&JPx0W$8XB?^nyU5%D!ZDUrh(q+kIc&vuzci>d%b8l+9A<N!+3<E_hXjp?mh9|}{O>gj%68lX$cK7))xDI5tU%93?~Z2cVL;pzPFS(+P1v;&dI5$Gl#@W@o=ZOXSr*@q%-(uHYV4AO(lNC|TrLs@tl#Lx_&;8aVcCN4E({{{qQ0pO%Kz4doBjM<`<(3gduti&OO3=gI|2=*tS3vrPEQkoe;i_&){MY~m6%~RrNhu*kk)0w!o<pgSM1BZ^SfWUjw;Va8mT%<E!@z*67FhcwE#)P);NMW`$0t}y7c&Ym>Wp{OM!+4==gRj``S|(Bet?uWF!$>3WUc*&zA$0>gwn3@>x&_Y;cv=VI^VZQc5Iv>=EA<l7a*$Sp;UjKivZE4t;TK_`z2Vd_&D(Z?P)^^=zX5XyZ=eKBSz`UVBv<Qza1?btj@P|5hZHs(8y<!uinhY~u2|lNi6}Yik5Y2(*c50qBnSqtM#VdTlv#Nrtew`%gk2o5s3Or&kwGx?wl@hpNOw^(B!uBYZo&$|hP{4`F=9e7!;2&ZLNLCr?2-20qYWrNCsZK}7Y57+#>=w3IsdQh&nHAB--7oq8k+su5jf|9wocZmt`=8fUdwTT9TS?TR1*Q>jps3vPdJGM)HzF$@v=D|tR+}tv&vN-#W=U+=`?9eTK$JMM8IseW_YLS(@{27ev=Uh`_U;egkbK1sjk97C@E-(Lz5z#V50X7vD}?p&9%{%V}=McemF!aEyA7&pQbkL@HkHVyUf*ORZWwN!P;Pb2o+68GI;4ZCOUIY3HfmRBO!au^y8v0SBd9I$Qv6qBks~23!AcBqvcsxBejqRMx(&#p3JzaLTU!W4#1+Yi4ANan?F)XLX$qC>??>VNyWig+{LO*e@;zeF-zdafq=Nt#`7$4q-r9EM2@Mk@6U1>k-_wZ=pE}xy408dc$ZTI(Xb7&sQoWJdn4rzW2Ro)FM)m@g_(ux7=1yzVtpm~IlsS!4fh@c(1Ht<27dBO^b{z;W!H5gd>GQ02>X5_FGC<6v9ymkt7xZgQHoUIP2KE>LsyGB&mAa$);j#;9hW{)(-WEX_Y!9?K8vl@9JvnylS*_4QjYoJo$o@^Be~{xVl1jAAI#l<2mu%4k|F*#2G@GUWQ0w_V^TS2QSAx;Nj1a<QwiPUi)v_m3g;q=hsdmrJ?VGq#oe*E7}yHkQgapxkG0AW-7D}FX%nC`2XJ&n=l`UYGM!&Ma6ezJK2?cl`_so{gY(HZJNtP=+wL9a3EJXny`IGJkCGvyrz@Yd6%TH9+s(Qn6Bj8l&nnR0X4b$c9}!}Iy5bBsI_X|*;F?1KpZaH@|2=g~G914{fD~v|w{#eKr<*5bm6*QI=m<OuB9wtz=1b@_2r|kR%%X;no_j9h2}B6Tx`OaizYnUgOn9Jc4AcQOP{ZII0V>2(A{OEwfqJ1QjxUlzc<i;ymBG*xLF~Notcv9=8L^(C8_fKHg=l~WWq|yg@%HihH#r4e5#1#E2402za`qVl_;9-~$yol<!z;<zWlRnek|1=i1~%I!A0;^=JU~0p^$?a#2nm2ReyTCD@`r4vbR-3Dp*1obWJuP8p$jY?awQ>b-u7)LQ>g~Xi_%&8$>;!s)rsF{kUOZ@Er4qs^C~v4F#+`v)BV)Uo8z#?LHkZf6Bq6?TZ=-O0t&>IG~}br%B+dUG9WqS9LvMa72h!K<>}{QS%fIJYx%SmoJ}9>r9%>Wt!Kf{HPXdGO=4$2Z<nZd7b&K?^O7QKrlI;9^^or3Hv^C&rCkaEE)t*kSbrOi<pcu2GB{H&9;C;PY$8<Rcz2EI=QEE|s4~~soG{0Jp~#xC(1Y2|ZSBf;61x1+(=Mv$Hco7$mqldp7=`h6IvZEnnQ(O+BQ)A^0u0xa2)6=<@YX`!A)fN1)>=w^xwKtJ1ITbUXVRgkr8$0`=6M_CM@#@4L+~iifSigLDC7xz{HuOMCeMSFC9C=tpOCS}F*Ane$#8!XPA-^#v%1QRd_H0njd8z(a8v`@6gj-6j9sF|{R~ra|2UcQT{k5qN)7z+&8reUlY*qLnJ;dw3PMCFx-ANo7^OpVE*>+MM#iGXgoX#N?Y6YQ1TO7`^abe6IB*=%k4a43HriHjhm;Z-$%Iw=gVgAs0|n2Pz9kFGR*TTcV$K&j;QcP|ReZ9st~peY{-DcBx#3b6Z?C*NE)i&~1{GUk%|8-3S7Jq*vJBdIWqhZu)M;Hp=j0s$FHw^gtc2rc`2)=wD7X>@nIz%fq?mN8lwQ~>^|Q~IOTkHZT~3q43JORP?1jr^_L7@ZaaqqlTTtnx%+j#QJ+z@Z|1sxqD74Idn|vzYH#hfu*hGZHx=p{BBe<ibFr!>i$1;xPVEWx0gu6TEim-wJvHp1BXPxa9+?>DiCuiZ9te4~xq~DPFPMeYYpctx=$XaYM#1X08?`=NG7*k4$<YwN|!7LgM^ss&N9jw*>7(ib5j9DSYXytCWXz@?v5w1g2ubJMFz0%r3`ChV48bvd2MV?*h%C=D0xv&Z#>5V}Bfb}}DdnqNdC%=bSm6$F#GT$8e2kQCAG|*eX4O5D~17z842I^$r1cx}fB~SbZ-jKy&f6A>%Zr!jga;m9Y#z+&}teh4cmJXtHmA3id(9Q7Q#NQOcgO4fWep@dCQS&~|+^#u`^F|0nB~WswXs^>Id6Yk@1N<e2f)eI8V@-A)1EnNr`ooJOD+rX9MhfFIWNVb1e9EpOwmmASnc(N!pN`0j%O{8gV$CxSQp~Hw(HOgF@V7?ddB#TdZtZ)Q)M#N^ns*Wz{1=7vU~zP{bV}lAcd<l6p);WAY$>v3?X5UMy6D*H!F9(JKnoI?ddG0?c+jn{JG=bDeS11q(Wfzw1t+zR{AV3$<P;Gvv@5*U-Nxa!xqc>eT>JsVh0;{LXH`*$9i9pH^JyL3F*}|Ck%JWbuwwEWM&T?srFxv_ALi3Tf7O1#O{|=}W-dQ;$x^oRxml4?iWli$<0Pik+Qk=|)mP}fLnbL}meguyCfjA`BK5d9V|f(gUW_UB&W%&ttRnM%HSZd$Crp)J!s!>4j8-v$GjDZU@!<AcskUh3aTfuJXXdLgNJ_?7TOJ-&KbxpxW)ur&niXg!$D;bo!ze*D0YB+XGkTf}Cn;D9eDaFr$7i^<8POf8p!&m8R2jD)rN+-c;2Y_3NjsB-Tc!?)iyix+?K3IFNJ#kwwd`7M5MClMe{UuB2t|y6bL#4|JrzJWIWAJpp1(8rlAZDf)<S#V=hVPxrRoIHy#czRNo&nRx*}9BiQz&56(GUXp-;R@C`?-3YZz>>JiX=O9%IQ&>=*TZl4SwZs$yAWX6hZLjC*t?%{vI%Ewz}xK$;I-fz^)GUySF1@*hVfq+RorCNmHLrb748jusboY$d!M5GKOfp?X0sEQ2O;y(!OXoX?OXW;#>aT}P7_ImlvKkse?PsIS?Y%#O&Zz;)K<0;5g&4~LKN4HR51R-XU!S(AL4i3aYNieP%JU^j_!i<-P;RmseZ`lcmarh^)7?r6ihhHUTwk*C|gWSQXI9}8l6DI+;(Z^Q&+WVF09)%yvg#~Bz0K@SJ>x+B_5tBER0vH>$Ji}g{ox7vU(%oA8+mMKv%A;96xU~3*!ntatmb#OXNQ=o(GL8Vu=15<#K$MMvLwczxYl{)kn<%13&Dd#B$CMO(-*E>FhTiubWlH<v;^Ot`uKy*Rvz=rWtx~Lr0D`04CMtCxL%@HZT?hL#^)L;9_$VP=ptdMaJ7^G<k2*YY3CkrEDMp8h4EDV|1KOuRA-;adWsAk5Wj5dq3N`&F0uANu^m{eXcE1WcjIN`_Kg(r5*S>ct6>672!-<ysXxs6C38Jju^2K>N>aA2In$_-INjL<+KGmvr!*k1hdhD0mRjk7^C&~4c)bCTjYjPL~9tPnJiF5m*0Zh<o-d$BSia#Hg|_O|}~p<4GVEdck<<*Ouz5^(0*o_`s8$Y!*@)Lh(?Xdu%g6uuYzYr+v5I_yi6#B%+d;Rz?pRcpFaYmniRgRZj3<-_dKVD(&IEon>t-2N=MHrP4}X??V6H&0Wdt1Oq3J7iiLbvvBM)r$GERdJO5(_+?{+!lbf2QQgmC~d5i^D*6IXaNZmh@fMj^fufVE}Vi009Ju8_svr=XyHMHv!3+bTrQ5)^&#GRKd66GJ`w1L?P-=jDzx-;?14AIErx|#K#netN&tzH1CxqGn1F`HO!18br$^)N4^7^YP7$xtQ?V&+Y|WMq0+p>Ngjzge0E!!+#EfHtLu3GQ+q5IvRLXA?G99pB2Ur>6$=hT&_s~*Sc-+=f1ktgfnpz3`b-1WtV;ps|G<E8j9QI)ivH=F%J3YB>d3qCD(h<R)8AJV_z|i#8G+|;$HKr$oErlw;LW`wrr`Z1Bwg(nY!7C>y1B(c{()5W+nTO<*zBp#GNqc-c0k4Q|Jz12ga|MwdOzQPfq(-A2d|7Nb&C?-$>PkvY%s^+w-i0q$_ihXVMdFCir4P_4L`xn+N@Ztw>5ZHT%<hF@-yTM?M0=-pF2Gg>D;h)k+TODAi?wAzWnR_Ju$7QD&3Wnwlx=}G5rlV#k9qY1KjI5%i$K5pFD9pR#EMw3UTda{g(&2Xur`@2B<f)lH}L}pBl3~?^Roe(0GCz|HIRyED>^yhZp;OE;>W}9^&tN;rx>W>PXwv{SU8#n`W)<OdaT3^H{jA2aIFMM=+~-L&z6^a2=qGCqT}1}4HX@7ES&VA4$IBWV>!taKxs%9)-~F}`Tp`q3$JUziN2t93pCoZnXl>2Fa!0k_iNv9X6<{Opm5I@ZO4qkS#z3%Aq`D;5nq%YYx@H6$=S1{PAI;C@Sl?}_@W1uOm1MeO~F*K+z3uf=gvnrDRoxMiUbUS;_%f=xqwR>KFCHOn&Egl$WT;Y;CrjbooC0(LH`(4m=*mg7BVY<N-nBiTd=Ktz0$CP#q;x3V&YpP43z1`PD#jI6D)D7p^WCI;ICUgz<OA2YF!9R=&V5JBsE)s8`9d|c3;x|D01=uh6M+=mnt4aM7sZvtgI^Zh+-XZ^}7D##L7@f{4zgUcFN6AQtIFxb9_ZHByRVp@)N!^m(4l2&a*}oGvU|CpK2yk%@VPD7?jqS=xaLL62|1(;JgU4*&0ZCBR`Ys3ovXh-b^9JYhcojD1oK{p=PwCeqbQS6Bw}E@@D;vRTVb7g>}gmbS7*uM{gNkXKOzS%E$pa+@S}yUYdO0JQ53+JEJb;=`tf!3DZf*$ky&xgbMuM(hc}3m3<G`3`_FztuYaXwMN6A+WnvC84sb(mHas<L!eeXvFvez9%d`aO>0p~Km>Wrk6D>Mzzi|uz0}+gm1#m?*_NJvi{#3>9nh@7+pkQMDbP~;BQo`NnnW>ugJST3b|IV3i*uWsq;xye+M1z~J%}tZPaWIC-TA<}<06aqEOz|0)Oaz@PjtNNK)#R36WkibU@3~;me<)GJa|^r1Thd(6qE*35%UW;D~HfFs^90rU~JfYDZPgs8#+?J_2s|W`L~h@(T!d&*T_2ZBH+t!LwF8wwBzrAMo7`i{}o`%K1on6P|5ArF@)QC_$tuz9SS5G7Ko^maCASVY)~mUz(#?EB=#5!ijcpV1f~<nuI>OI|8TCqA5B&qF>iF-UkT*aLEh`7yY`>P_eV}E^yD7k!^-i1CQjNA@{k3PL`5-tEV;aYMFHXs-zHjPDTECSMVjboSx1md)B#UIA)~}`OV5i{JoK(zI$4U-N2?I(Ib?F0<d<K&O7L|`GA|+D@FNN8LQZfqXXjn?_Tq}73Qq>v{!C5Sp}|MU!OMHFBC{}GRp<Tlvgjg$!{vI<7mUr{Oz-185fx$(4cw!%PlPI5{`S$rg)^9n)vj|HK5%C;s-~rA7H&t0JCzuXSX3p<^=&?kfLW^wM`(IT47kBQHdCv6-OtsYltUYa!qkG0ekhp#+s4Q9?GOgrk@{8PwADO*gg6d;h`ZR}u;2-oM{JrVGRKT-Mx(CdqI%-OnHcnnK0u|%F2&btCM4&wT6ojna@Ek`p+&NP9GRz`5`Myg5=}RxfUyCrgu<M?OurnIjy?Ft+a;<fhUuc{yeqjx<^CDP42O)39~xfENb0tapd{1;7Utb2gio4kpl~fKD8zYsyy47=C*ne^f<cO9j~yONH`DHlU5r170vp|9%zC<k8%Yi?N0-TkvECQfmU2o=(^cN@o}B;~>HvwOuU@a8OM7Sm9Lw)0e-=<a2Y`S@kQqJ17nYMEMJub-HV7F635URwizgL4Z400U56>^X0QG%K#5+QP>qYy+j|8QpQ~%o+t33Ikp2vDq*W0*JbE#NmdqHAPt{3jXT6*+^Ik^L%^wn=4@!NMDI1LIiWW%~eJtg52-NuiOUrq!Z7&cQ7!#J9DmDZI+e?h7gBqB_<3!=8D_R{C)&$(abBH9S0z~GZu86cp9L^7_m-~9g2$JJm2o}vAotrQq)ddD-Gw!1=6b~2F!Me6daiNZzX8*c($P=9?Xw-xL88t!~crZr@(3r@DWI%vf8)j{|2--}2-XBIcTtduwFXJE%deTa6qOc3>v-!$uiQurHS<ir6-Alc@86U_H1eabl+J0Z`^Vt}lL$_yyFWKRa-WZfZ;TfExq%zn~zyLm)`tBX05L?S^xQ4mSwPqCJy)+^?Wq|DRu#5W^{97#j{kTfN5;|qkhr3~(gUwZI2W++P3+BqBerOE7oKwHzOGAO>!j#trPG8N>#+@K&`NcUWbE17>s?=NQ!{e%7gKXp);=9G0T3};3DhB&yF(k_J8TnE6;zOmF^Qgk)kPLsX<&U(47Z8f{BQMp0=r)%5hsMH^dqYGu;kYEAzw`RL8{!>*1-LS(p^|P^$<F#5o(vnuv=?jqvv`=5lj;p#INsF;2N50jyxr>RHp}<b1aquv=!T7}G{RlSBZKZA<g|}i~CnFh)E%_<alqid0IeJ{nK@iU6gt@6Nv_n%GpwzToNdUK*w)bOdz_6ZE#kHiT<e+|8;a53t-PptjUQ587H0NM$F)A8lb7V%((u4)Rb>^ytYD5q42_y@y6l@e7wBDuig^}A2gGmm+jTgNr$JFlC;(?=0(ao7E6Vu^uH6tB?sw8lNz6-p2IiC|y--!eD`|PvnytIKzY+-B%f)dkPT;0<n9EiA=6Ip7iQ_&jEa?~^OMY3wX(egUB5?$$1J`+_lhUo@W0xJ_5sjU$AnWkmiNNZ{%qh}5CE9XjOXfl1i=$*~d%)&nZZ|w{tFpN9JWNd)>2djES7Urn@q!=y|GS{+iKdr~7)xbB@gss?{!QvIvFkmPjVw2C4a;P16dsSzGl~5p`#jCQU4M*nU8Qv{q_>h0Sg;yr@H8y5>55t?rPOo}x{&F(ttFDe=)hEy1T%%=W3SBO`{t5Ko!l3x3q5a*$a07fJ8Y+;8|K3xJAD_wK33VByaJZdx<)k196K=EzoTj}5U(dyfSc^9ZSem~oPX$TZCq?Z|*xl)J!%)WFC`_9ix*+H0U0;LJzm|Vuf=Nbks9MxDL_@WZOplXLt3gPf?LGj=lp9gi;Du<fhd8R$K+0=Mh&hh$CyvMz^I!-V{Z@QtEhD2@)KK(wR#1X@O<_ADNOg7bt4R&8Y|@(H65J_nfOZ{_iW{AYoH0RGFMDP-wH5^4+P6FAmA#)_oIpeG!l5)Wz4w+pu^a0oU+i;OcF3=pjVU?*7=n~JLqRo=C~~9S;rx>=Oy;<D$()PoU(#ffIUuT&fIy1TFYhu3dV$YRGHcjF?9u-nYHF?#gX0U{(_bI9t-P$BJdZu=0Cu0bZz}-KH6}f$o3yoK56vC8E0i2Uto)+s<n$ughhhGCe4-zy1na)RA@qm^kMl~;7UXvdY@2Vy(NC}n;jIG4Cx&GUk#7JLv9O>hcI)Kd5dl8pEn3+NpQ%IYI$}(Xk@Dv>diov8XPWw5z6L9zcg9?{0|i69T`VMs(B(ZyB5wIdgiYijNXSG@E&U5N39z&vQ(5TM;%m`0E=b8VK0*(HP=|pbujw%g91})y+k5BlG(osi{ux$bso|E?sG+L8Os5#O2j_2Kga=KR(EH8C?9#>;H<sVFbY_JH7kuy;_M)|ZYspgoWJH6ZR6%I2s^5OwA9Tn^_=FE+g+R__zor<(x27X}g+Zr!?y;q}$?VqPxHy6k_zPnZM6S8Ge-%<$DKMnqKLtCXk`_hORaC)A%F0IvfuG08!YPXTrt3lZkojT8jqRVvkU|k2*ErHCJz4W7&HNEN)386^5=7Tm`ESU$NbP|y&FPW0n3*Jq_m2<aAMw?;^+X}?X@1`G<oL*(BKpKgC#;ZZ<bg_=rlj+O0aVHr8nd`3uff*0Qc*^dOKYkYONo&so@9$v8dXNjr$LM#4g7h)@qe<%ns=CpA|8>P)|Z1;6C`OsYHT$1NTp<VAiin<v65y7_I)?6%EM;i$ZSAAkcTv!<7Ge3`GcB9U7>5CN?#E}+K8!6o7(%v77E=m2NK3A*Pl2+q)GXmWWHX3@Lwk6^>2m+GBo*5QGVb=fkjW#zAArR7lb3dHaeVB#9*^GLEG^*_?r2lRPeS4!!VQ)%|@t=6T|^xd=Oc1V&n;k=sUR*>60eb`5|C0EK9;gT*4)6b&`}Y$!Y2zLv=OM-^%3Lg`F#>rW$g-$|As(Ip?Omshp=}vh8N#5ScfrSe{ZTEdTzt5WS@0!I^A)&4U6$^2G{j4(}yzUEO+1+UOE#W{;ImfHrc)X_mGhXk<ffdO8)~8H3bLcLP<S0mEmZ(auR1vgE1P+5d@ea~;`N7^VTYO73Y^e*SX~Z<XsX0d(<6qjTTt$G!Z=B8u4bb4`1PTrX5OKj}ZAqjz*R*cs6j(H~B1rklhC^n;L*_|ABMo*>9)|Fsp7A|VM7^tA4Za98Xq{|mAZ1hRcMVdYx;4P9N9Av=a2pDc7Yrs7DJL@2o21I(W*0D8(ibKD|fgzDJ_hTyt&1Cr4gqj?$~VtVk<`1j}+GqCuEeO8P&kAZSvZ-yWlI;j$Qf_(zDC@BD>pcWu|j45w^B@={k9GjoUptn5wu$;pO;r|uP%-b{>0owY<++kwixf`-svE1qtB$36+ef*vWBo5i$?&0n4$r#V3!6aX^w4&yq**cW!zlKS!U*%3tl7RO<C<|ycT$jQ_q#)y%e<Es0`y&Z~GLPUAH3PQ<8q@)Z4^0~UmK#~@({gQ=xECFZ))?3~MQr>alta<V;rx61@&w*lXisNvoKCdWzo&e@K3PG#Yt1(4=CfZLga{R_!{UuYFj#*5Z>2A4dNS&61kT007SBz`*weB^E}^&q9snl(KOCq6k+$Z_<U7T?U@?|x&P6>Cr;{#gR4E6a^WzhydhE`UarH|mv_!stOI6aGwjxsx?j8;LkJG2|RuW#E8%H5|iH3E8w&6p>Q}bp02<AyOBuFX1Di_~|dk#S1G0x_SmL*#WOr6~4xo8erL1S;On-h`Cqh=^|v191FTPjYNk>#=gBwn+wgc<W}#c=^t&<ui38*3ZM&hW8W(pT#pc!K56j0})}tl$3v4%t<V!`moacCj_WHH?u9SK;OAT|d-Az~?L~S!IUwCfKWGwUZQQPy?nDZOs~hmDyYZ@BwEOaxw;*wl{32gES=_;zx*4FJsKfU>_|RHdk6)P6M+}hcJ+^=oUu>q9~R;X+MG5NU2L-q;SpZHn|CDS*MuZb&6JbfCuKKEj(%mSnCf$=g^2K0z#ACX~Mhf9loCl+cVZUOpUqhd>z;K;mq<r=pdEfvKEs0bkb5mUP(_a@bJcyYoFWQ4ffSVY8Wqvf^D~UT5EHK_2G4eBu2^HB|kOdsEK@y<0A_KMZl)vzZ?P5OIe2LzehNY1($BA6?EECN)=}uE~@s&jNn8wKlLFUfvl5nsB|IesV04MIpo)9^3Mt;SKBGD5RM$DcES&hIEyOJ{0dUL*G4XlANF{$ack(bgnPMAztbPqZ~VX?K?@X|IY6*2feyn)J66;5@PFDX06ob*_ple4n{C!~W0|4G?zmgT7pKC?Q%)Vp4mJ5xQd0)1X><d;M?D;`-s>WfCr-bu(^^6LcO4+j-^-KuxRh2EV{ve?fvc(#;dp^(@>l=ntv7EaLn_8UmMe~Fof)J9`cZcD1~lhA=4{FHS6%Go4d>hX@kb@96NS-@8Ude!nT*2(Ws2-pLgo?Q%%gNf&zLYMC>{L)SBADeG52Ak@SZwa`OyvlKa&IK<I2Y!VNLltGb6(7o>k)=3%ZBoXWP<VBd8PVpHV!B13&knJCUaDM86~u6RkbK0<Bcpw^V~xk>b!rEr3UIR0F<Mx1}orlg}hEH9^K6z?g0c4*a17hy-O=Kn=FTr7Cn)bprhvu9}XXNUleot=&z6r}W1Ax<Q@=Z;x?KJQLGIAU>=*fj?FcB0)JNS+s=M1U4=H2gsRRSUM>KrPPBiN}SS!Kr!PN0x5DTccz4cGVs4U$l#gBH9k5bm2wmof<i$-*ZD5Ss24XeA{&lJEYR-VC=7Y1n&$R|OZF2Ko392xL83i7f9@Eyw5AMAwQ$TUnEj95#9IX0{gm%(h?4QJ5S`XcX*gev=C^q~l_`RxDDsa4y%4E9=nBCdzZ{KeJ3rdd29IZoI0Xw3U{vwtL&t|4NZ-Q5K7datwF~6P881vp4qnLo$6&#}L{=OeTCsa(_@pKbJMHhmgt!jlW;!;P^v)n0crGfRWuC<S|I)^|)me$G@<1k$1ITsCZ!S)c=S=IK((TKdzyiSzEikuw{MBf`o?&h^`&UK7(-9De(nL$fcS5B_X`z<8bxtlbqpvG*82*7rpw$SHk1zWVe*YnNkV?p9fWQrgB?i*<r-4Q(GaBtU<*hpqs8gZ5+e`fUPz7Ybo>~7sQ)$@UejtNU7R(U|2OrQW$JAJcvX5>E4j{DYImADOK4EtT&CL+6g|b>C{deBe^Z&z4z(O@y#Ek_DTibCe@KWVn!hlcd**i~-pZCx?E2<93ouSkN*`gAJL>ZbYN=(?UXUjd7+y@G0vxvue8{2zrVU?<i1oJsRUy)0$C6wvSG6`Fdasj`(VVH9`-5ulc;}CQ;@xaYYd!BM=q^F--XIJhFzpcDAhqifcX$)0tjO0;sw_%msNhcK&x@*2r86OaW*mVf4&c0zWsHL&_aC9AAj#kVI1nrF}3K2><fmtb3151}5RF@f2ZE?^8f4Q=^HrA``Kjbuf;!L|fMc+;l#(F<cu=RcZ&BC|tQ^8wEo!_im4mNgdo(2}oi2gro^m<dstkGmcn)T2yBgLHgb0tab`9UYz&Vyk!R&Ov+SY(6dXqEaa5G2s)AwtN5OLcH7|G4~k0SY^>8awZr;<qRiPc#&ZLy8Bbf2YrZY@4GZC<8E(fZb1yoh28!9|E3GlXz<bds&B-kpm|<@6v?MFRm;lw)8cOad9Yy`HVeHJ<kYfJ;P3b={r#|Gi(_40KLh*VP74!j2_97gQflio>M8+&#q<X_DC~R>Cqbfjio<9+n!qd(otUSdy%1KgKVkv?!6v9+DmG|ZV`NKab`et7uTq!GhZ0u;)=trF`=*x^<NVgk{Pm*3#k$pcK!hBTqp<$paaYQBq<lXlooV(u)Wjf!i7Xkgt7Vz#WF%fvm`Vav82!sI~HiP`B12IJHMx8fh%LqNeTBQb58B)er9wi8XOx9?tTH_M%=;Xm<A|4n}%j59<1@eabnf7jYe`<8MnhK89UJrV?0Rn**$j^Uy&@V`-VwbVd)~usy6@FV#H?M$Zd$)rXuqI4m~S>%b}j+(Iazju{9TEv|SGW1I7~XW)j>3f~9$2BRJwR)vNE=yasbZXUMWyqb_}?{C_=KqWdKL556)3Z?k5H3bW<_1<R)WWnxK+X>med@~{Xrftri0q=1$+_#07ST$iS&UCnya{=sGHV~vLeA_)%_Mz=E!H1lXM?wPF8M&J99UJnILu$t)W2ApN$8x8AtM+yQJo*5uFSn<}`b&lR=la~RwdlNsjP|jMBL=17)poc3ubGmz{W`Retc7ql@cB>|+!70^Z0sqSlw#;sbSK-j$)*+`dqI)zGIA)&}DWqik7Xiw2i$X`*)0u)%4dqdBCKh8wXr?qt&~fCKItBKd|Inf_kQrrPaDc^euZ@wkw2i@(Q@@}+G-eT?!OQkr#D_+8SJpcvd}H$O#^1}bY?47EJl{mBjrvhGU5p^5Hd=DQkjh4*=?kLx(#-7qBa|UIgSPE5(Or05W>f64Q>Q@CP}}O!x{UshPxL{zMY$8rfJUAL4TJjB@a@jFvZ<yw#jo5cR;P^hiyO=2nWphnb4%Jk7EP~R8TNa`9$3J|v+3Ad8Mv|QM?s&kUT8v%4Wh~mW?;ngi+r;v5Nio=`_R$H>Sd%%B`pZ&n_h&Kr{xaAk%61kiPjh+V3q?Lk;nS19Bh;*dk8SkA+riFJw(8whGJ__;=vTAi#^N7fn)m*!7clOmYjJ^+%lsYUFsGX@uruchyFZL47G?9JZ00*jeTGgV&uyKF2+7G-lu3V29>B;RT~1=5M>9pn(wUMKzd<`|131bD}*w>9i@W3mhahB<o;c;Vy#R}-Zi7;@377mbPO6Wg0o$EY*NHZu$wv1h)%F?!oaJknbdt>j?rG0AV_2@n==Ly`pfS%X9^*&Cx*Jt<}h1`{*6t&4B)>S{Y*~6wayHQJ{Y#qAnoz}qQs*I6W<CHV9dSA9rMrtLBjE=FtYcy1~BG0wb*MPTEkcuV%h<74AeCh^oeWpGJJaCx}1eOWs5-WEKW1TTA%GK8*Td&BfNxdCl(D=c{^-qtPn^cjO?LhG$Wrf*Q#NvI^=})Z0muxoiDhF;i@WEQ1$3_|NLz>+_S@JCW)hM8GW`NbRQw((tRlc#kYnC(b6kf`-H<~-|TU<m8RCOgx+%tJlJlN0SbhHrG(mYCPc%z-ev%NoAD2D<g4UF)*Q1LI~fRwjGu#UXjAU#0%gmJOgn!hqjWP_Qq(?uyTY6y2lkgn)ul@=o-M3FO*BAs_-B<4o#X^&u|FfAw9WECPhbKfAtK?ZmwoK|Pc-Bz`+5Fhx5KYM10b6=Zt)wY!;0as2O=}N5v$la;=L(~SSq&O<g{Hn)Y>6!3`(7<>tj@(5xUaBi&<9^+}>4?+yV2s7|JCT<Cw0WP0F3!FvUF-o$(V~Cy$qh2C6rV3O07mJkX(m9ID?cOE4mw{q0rlHbJB!59|DdirsJ}J-DOe+I2IlIiQX{G=YL^&_vdg+|+q^CD!SZOT$HB%tp&A;twdpeGBRw>XO5d-PxWLSJ1`wR4iZsR+ri&Hy5nKi$xbG^^Fpn)pIFz;uUKU3rjyU{I$yJTrbdH;%hD8tsc03sPXs(zX!S`2-H1j+uXPapvb=jdHpfmN050Dn%oIaS^0R>wrVm^RRcNO=2g{aX%2~>27(<Tv`rj4X=QYbq_b|vS9_)ps4@t7f#@Uv@{KosSXFidXX2<_(#d&hjnz{k`BCq`7X-(aaCR{l2^x&vS?S%5TSI}cT0J#rSfWTrZa|FZ0l*Pe2FlE;I7_sLovH*pksvu7I`#c@G=EMBP|6&`%Q^z0!~PIg6eG?0!pH{Q?gsg?YzL}hl}rw_>*Yi8v;@*O)fiK0u`e^xMTs`Rh*>z;CVeS6z_7vZty0yAlI4V-e5fHhs6aXil%@b(Hoc3IX+OnAd6*$535G)Nd&1=ORYF*mv0zE1_+<Dnh7bW3!Fh}H&Da$jgFL7}6}&KP`aiuweWYFMtc-%@%Gl>h-MSOn&NkBvC)#mU3*bIsKkjdV>GOjbj0dV5w->Js3Tp*8>|2xuw1P%k!l(5Lz9~C(&Tr%@3xxyBHsF^1c7D5z?Ie@D)k>vBTyP|MZwNRcmqCni5M##iS~acFfG4n7fV?E7ra3+49K_utJu1i0Ze<tD9&VQh@raQo5>5wcP{UP7|I|S%3Z^;^6x?#*)H&4~^xUQw8*DNsfhUE|ki*&2bIy1|FMH6wMoz)4r1+!b49sV?c?UICZ^Gifm%Og#6pS+aQC0Cl8@0<~?U6m@1vIYzFn;_AZ!=T^sU}@VNl*DcF*HDDox-(#4FM|MYa(c~r}38dN&ko{dkZ`Y?(sw#f|I!j&yjN+m|(SWDa0$3uk3z&!%-t!{bqh=W8Arm&d$qxQBi#_fezl8au@=Z1B-!T+|9{dq~LvF(+=f@fiUw$T}?WX5GGO!Zp|x)E(Vd!O@=a8O~==PdAaL#Z>soQb2|;+|LbYFVoyOlHQ{hIjunrdE&WI3*MJKs&K*;=Ot_M6DqPj*<EjlP=|7@G8U2T~ScMZ%%B(0YD{dwaKso-4K%H$URy%}Y$h!_pRfbl+&s`D%DHt)m=(Q!49~fDo3S$2Po~RO;1C`dKHU3CQVO5>4)-9RULv97?LY6~Vx5-R`btheV)>tP((u901x>Sza##s9Ej8qGFe4i(VI61omv83A`?7}yurIIuG)4a1>%KdDaImHO67_y0(wvLctFp6jBEKrP#`<X#3e(O+-9m6O}B#7b$rU4mx+f{tiU$3?#Ce*@mQaDs>8(nZ8x}S5pe183$pqcA~Xs@|R1cI$cmw`e^pSuEZ+m>thgcCulP|Y|QCIcouwZPa`N$_vol)^qZQ;psE``Hs8V>sNUgiOgKln&?a=r)s15YE!&y}gi&7EMf7|BTS~Ox73a<9krsAD9Akeq$VJldaT&S)k!aV8T<yGrNnr*4-!mNiNr;J+dt#vSH9;3mrPTo0B$V@I6Ep_we&!-CJcm;&(D|p2i!uPai#os>9`RaWO&ZuuA5DVGDhE?|=C5<>C#|a;*<bJ}iw_O-0sBw3%_b`=^V85EyC^Baw}60Ntb97cPc_XfM$v-G#W<GRMXB)lwxy!Nj)=@}V#P3l-mP8Y?Y^4_+<5hO;+jWFCAstW&QkK$udX_*je|hG>ui6Am1vV~P9)py^4`$ds1GB{2AQvQbOn2@X0Ziu^lD6xe(QigkZ>{iE-599F&vWAepeLrN@QM?UoKk;)2V%V0GK3`pEezs|*ik61KlsqO^4R<KJ{9N9WtRCG6ZfB_th%yK)11%3VCS>}2DU3_!V02Kdc?QRC@C>#(UhY#cO)8a@*8){#b-025Vh);BKUz{pUQzo@mPMUxy2A9^jJk5$LBtE7ls3lqJO<X@?chdNu|FhN#ndS@U|JI>jl`wivGJ$E3hnb}AL*U(QToV{Uq#`&YtYpo=vOWzNCwBO{D_{g+GM6Rk=9VQhSld$Q8tBAuS^X*C15JhbBXe#b>>oPwsj@&g36QspAxX0*O(@S~u`Q}-M{y|<TS~jxLJ}Mx52G+8%*+Zdrk_B|9#6Ds0H;`fMz5XLKRI)7b9hMYMx!y)az^=ANt`8-qkXa7AQ+*W2c7G$_%=uw@I$#8!$Su6gq$7b1F90bAy*MP+%nmPa#u{qB()(!-LkweyrB^Bmbecy2A~lyhyTH>oyZ6MPgcps;)rh`y1nQwos%LYm=b2gD97zY8KrVFbc7BS%4rY{vveo^*e*H{sH_3`fDTV;Qts={90Y3CE%!ndJYp^HLiwMWms4H%e`RYMqLBYVy0r#QOQ-xCc_T(#sB|C>ku8Y+hp5Kohs18i&oF4!N@$n0Ved(Hn5{mCZ)9Nve*{b>l-6v>dc_cA1_1U~kjb?ir>VpB6=7@LO`;vq>f(+r6Ct3E%)5O8H>ecMphRZ^5wB7Is3hEyvbDyuP*AkvKKPG<UFLRNnvK!+3E*@{?s1h1f3s|`rL1UF;6Th!3A-`4rSyQ)@+h(V7krPCiDDq!r>5AR{CU7vp<-vhh}Gt3NJ&}=fxc-#rI}`n$OODM-V@RMPLRqK)xCGP%fCLw_ryuJIgQWz2>X7d89eoDp@9DI=VT-(evl1K8+KjJ14{90au8%F?|?^m+Rb$he#RvK@X<QNb>c_s-ezZ;d$U<b9mM{)-KyWW7W;itr%p3^O1n{#F>duoZ6MiW(qdE&)L2#Q){tD5g8v+85oRlebl%n$6kslKN?~{U$+dPnmM~@}Ca6f&NHL<*Nu#|sdKbMj5wjH#fe@d7+mmRlC`%@JS2#0MP~`+J=w#J%VNy`p164;9z`pwV%qbG`*@1~n#x+Q6PW1dPubpF6O1kcCYx8Lao%=14{rtJaEvtYw=)K=z0cqS0|1FM{sp{7kTAGzJI136eu%mj1Hv}eoIZqWm5Ea?ZJ^*&7UYbr{1{_gY@LI3gJdl`h^c46DEAx;0-A8>Qv9jxu3;oI=OFaL7s#9`kSel<#vnUqBJ=Db9Zc%IPaZ^qQniNW;phZ;43~6V{os^@ms(fWYG63u;(fAB5ecNh>){L&j8X!`CqITMLAW9xJ^E)69%Xm0Ddk^Q*I>pVwfiof|{j~e=KvzdVpORFZ_tD^R<gu^kXR&DFv6~zkm~Gd*wjE^B2I)56H&~}$sULxa!Kw%OKG$uFHQAba%l6Ta<F<NXi-kvIxtbQs8#HT(*XkWPyIXzc9F&Vtes3Yx=RZ=j?nei3n^C`&^YWhy4h6WFDjx)^-Qbitoa6DC6HuivhQe-kO3h$Yu#nQE>MGDkc_NR$D=x47vjicKm>W2t`su-sY2yb08DD6;s}HtHYZbS@uFoFhz1<2sG0B5dctNo&OTsIL6J@~UYot_VFFOB??f5QEtM>Faq@PiALU?63wmInZSUaM5{;E(U11D;1FN@+Ctu&-^vu1Y^G~U>w`?$QAILi!uXp%E9haa$-m+fyHj&4o{Me!xb_&n%|KS2b1as;L&lO9)&XV9l+q*cF&4<*NUKce?e4_YYk2(enJBEk9!{}lZF#Bi$`m|8T1!R6agLwE`6TJ5G6+p<aB>dInfi=!O{;IBb4z@eD#U9PuqER&`A4><!SD`;)Yu_VJ%_CS*eT$N1qCuRk9Y;`<=t(Yon6!9cgvA|FEk}T1O#0m1uz<JAA;U#ML$aEl%>VTW&tlVbKNl}jCPmVQ<t`F%28$Z09mkS;TUH*Dj;w<<hzw(lCK(%QW3-m$(BiO8=Zn2D??8Tb<?6I@@AvTi`H~L6N57;uwMAHO94R)`s!*aA&>%NxQ9)m}Hxy=e$h1;c;=?=OtuGr_5gx75v=m9HaZ>op)oH=F#1Nos{9FQDz8ZR<e9)gY`a!&vU|GZM`!fxVehU~6(mXR5jixM8_Ej)Dm(<s*m0C{`dd^jo!5dwfAh5(eDfLUK98l5XUMka#q4K-Nop}{n493}uEF;##aPcS>dfbnZAx|(B#Y=!5H1UEJ8deXg5++ndP5vv@J$4BFIhO{&f0CGd#5HgI9$$v<d!2_Oww1)wETN^!|V($bW4Y$K^@<{W)DRAzEX&NT$q>cSQ>i2U+xAH9a$0inBrQ=X^a@!{93!A1#kioLd2~c+dY&Y~0Npz2is@PL-0XHP?VD3RRe1V-vU1w1t1}CYM2j}CONyMOne~+l#WB%s;=+^fcd#Z1SmX^>_^|y-#K1&cT9xwrav-8gq_@Dgaqa%1R`RT%bN7R3nmK<7J$AiOV9=HZN-yP=Xw-rG#iEZ(g_UdQSH=Bx$FxZ%ETeCtf1afzSZ3E$Izz4xMb*;7`Aw_3j`8^&dVCYV`KTmv`^)Gc4(rK4Z$PjnLz9EHtA1NUFt#&K?mlH7ToeQA^N;_WAFwFfs0luj;nOG+Ksp(pglA^3_oWAuwzgo^MaGP^3xBDJ7B3HcO*cTcCdrXy4+?thbkKo6SU2>#q5erGS7Hu?T=mr>^wC&4^b~tEo(niLg6*j4zr?r#=Mkob(PT{xX#mN+guW|ZhPyVx}jxeROXlD4@`M@tpVb!yAB+3~kg%s!wGKRGAevb?{rdh0blx|UWC0^8DIZdj`mD7z(bdBZ~v;;JVv5SCpDD_{CZYVnfz6V-KhI&|9C?7_y?iONLOW!Fu=9yqfNw7(Fj(`<tcIy(BexggN!SU)8R97@RkG;Ve;iOQh**VE#TVO-E>x*l-w4SZ^!&M@NTxmrWFpdGVU=eNT7tLghj^m$TP`-r61DM_k6;-x`pneceQyM;s0=;R`-sPhG`DbI;jG1_<QDs1((U^ZfOzRMs@77eP;198h(R#~PAH=i~73I*lpTXm#0l(2<88hBM+qOfI3v~-}+*e4@u@tTq+XF-qA~`v;0U`XkWE7pV`|7-D4~uos+n8b8I9j;xV~#m1`CVn=tObFAX4#K=<)DIAOz4o`HyxAFi4tJc9OtB5RXBI?p#vAv#n!pINd-MmeK6&!xe8a5&QOFKWPTq$vO~+B6!C0ps3wDf=sF}28-N4DH-KT$_gE&X;y>N|%fI57)Xxl!N=@|*oC+^nDO*SeOZ7HzT9!<;BgqmM$9!WHESmg$QM-`U@8;w-xOZbd+Dg!2(!pas3N`uCxD)LzYLxX|h);4As-Tjp-XCq{5xWXLJ2M1;fJTu0=RAQ|Mz0qozBnSm+O`?-&lelvX}~Xbh#NU9GX?<y_-+7jq~^G&@6eE-x9b;x<u~}RFL%uaO4aKx6Ha!1x;s&v7nQ4F#MRu9SKQLW-%?^?F<w9=p;la9aqgPphUDDQ)Vvi?k)P+-efda5X;jRGpoJ}tu`~~a((BZ}G(#eqvqS*Q(M9%xe-qSO)e=#yq;e_QN@NFFL}SCmbHu(j-5Cy(?NU(d8S1G*lkpK?C!2FJIdtYbZX}gF6aTI)80(lCMolY|t1;}Z)Ia=L&#IU?QBDuU2nX-_G06Q~$Uw(NMxoi7F%ZZJ?)E&Bd#XRH-(An5K_rTa4tj~52q}HSkmZBnQa6@Kmy|`8#pR*PzeEflEasVov?{14*ecJUE?lIA?HHhRiGlZi+|#uU$CqXi30h_vsuA=TK#_%#yje)nf+*?YKFyh$d>^*Om&2;D@OtVmVN||Ss$*8x)XJ8D1EN88-K>GZP<+Q!g?Pds`cHOZ5I5n3zKDvzzlZ=078}5`Z|bEgv5{gyE4=M?*33>Z8MtFh=b4?9z=Oi!`T1Tz*##^Q)>S_0uSG;iYNu`uTrZV<uy!8@MgFduYTnjVr{=20R&{UEV3iM5z$o(Ng)4y+(!PE~x9<75A&~#d8(07~=pKX~U3bS9?L&caPC%r0oTMgJ_BI8XO58s=Id?;nUx}id=brPDQQNoY)hK`3Ok<~%GS$*7HHYLAds1z^8r@{<7I`Wq>^h6GlfS}Uigv|wYw4Uej)SSWcM0K4lAXKAK?vex$k3?fw4R;OqOvGf5bGA0N7r_+HV#WcC?q?amBL>{Hegf6ILfgWSlX8LChdS0GGbbR@&pCRn^Zud>L?O|KXUZlvauIv#a#oyg7k1#P3(|g({x~=>ie+Gh_BJ379RljQ~q^q56B_$+54Is@frDY<H@=(4OK}R$X!_iNuc`<1qt`ZCMuIatE}n)gluY}Xs=EFBQ`lrf>guhb;dF@s@02eHWmO?ebw7#Cg(qLQG>eoCw{H&n8UmO(te9dOqZp&TBuZo_!SbR{q;{rHSb1dho(vAHzfT04d3!If?2?&tV0cd<~pT;h-$%c<(R;HP~iS&s~p!u=JjtMp1=oJ`1K=AeUccHX1X`_mLq#Un)Nuoxd#bOKEOgz)KYDJBShNS6wQ__-T^}~=N6x?|GUF{rtXa!peC{nqwQMLhzB6ZE$#H>u8dzA%3bJw*%j0OrA}`sD{cI98FdIPCn1IE=oCcu?-s}ayT9oL+?Zt&Bqx)OtZ2}UGeb3M^*Y##>@!Yt*v(lr9FwsaGebxLb;$KJ`kDHC&YIrB(7ve2s;5atLe)F~pdCD(o63ISb+~oy=}JpyK>5*S_1GQwqkp;-6y~uMT8+<*rd};r7txz2-Q@Kak;fR&#2_vIPH88^2}g!XHKYNBulN7=HMgeCtbcQ@O7R%CMH!U{ac)HLLQdsIDY`<-z+f{PWu;$<IXFvw9$4k4Lr3(oTHyBNunGJiHruSgS;&y_u>bc^H^(eUrEXT9M4@0~&^wO1pKpkM#o&$&O>oD)=2+BtSwOoJLM8O&%HwvLm)wktO=JwyO7Brfta~!C)<eK5;;SP<z}$6^Rhl*_o57i!6jK5p311DX1l$0|a;^Q6i;fOblmz7z-4!$?rO@y07-_V;nu2bMz%^gOB1VV`(YFnHWr!kei<+vuUPY?480>i=03}HaZxY@i&)Hebg&Fr1?FBv{e<U#*S7`5}Gnx%l;1kE(+nyLJ@f%w`=$&JJ#uMw=NQYi1sKmp0x{gfg4Ly!3J_bOoI7ne$zJ>D1m>{BTq(p3{7-^b|7L7Mqb9(F7ANzjWb3#b|8XKM8r~<}agEyl;88H6-BprUI7&Nk3V$Ovt;~q}*4k~4bFMC03BJ%hlb+~{Fx^!@(8~kZ>)^Hkex&}TSQM5qIcEjbMp~f8z5GCR`H+9=>+TZwd)SK&^Rlg%s5q8D%S?WBB3Nsea<YY8_--1$_y@iSGi#la_l$<ME$zhhyjm(ZyOPEERmR}!<^15JkFQ$TTHfen}0}AgK(IP={wU8(D0AJm1ao<R%L{h*CeC~9&5iNI;(3xT}@{seEhwvB8dRGSU!D>`)FE-6{3zc6a8h6sBVNsB^414kg+VpBiIlmP=T`NWSs$ZvIQzw-Q?ro2P;g<Z!IogR&w?P6Ci`P(i<+CNfXe4#k`kBWM{S)vm9Ad1#a(t69JtLyu<b{DC*;4ggphFze6k^n}Dy<H@{_~rhGTy0n70lX(a4)}(N^({+;d~RA*un=qP~Cnb5YWY!95y8CeG`tm*&Q9$(Cn54J(a@_hXCc6&Y1<@@_RrD(v?7JMZt>NS-XS)t<#$6v)jnN*ve;9gDK>km^wH@X?7g`TAW2>9oVCd5Qy>+nUsfk&xh!wK!jI71eFxSYmE@@<YEdah**l7&T=QRJr9v(F4E8H%|nmF(OW)c^OR({@*E?Jk`<M^%pfe;qa4Y;e93lxas<p|Et5N$cQ)C3oQ1RJ#E{gKSdo6ByIdM5__U7!bmyR{uP!9lgTd5l_fjN`fUFpQ9X54(5v(>cCA9mT)W~W!1z^v_6fGWR8Q+=*I;pkoyk{JntnJ38|NQf43c=S!HO_ZHjb&6^xGaZzF_%&l6^Q^qQ05c5J5qD(8*&9w|1*<hnl7pG6G8_iEXi?o&#PQk^KtGNEbq9AD5u03652Tv!%4yamk1PK{*k)~!3$hF2?%|~1GI(uRB9-mmH=wwQfwo!iKd-yjTVvQM82wAK_y+TpbR8nP+LmdmSr>rT~B&|g|JKc^~`^Kr6d49D9++>IG3}FqNnk}f!S^g9yd=S0J)Im$5?4z;eT|))4<O75dN&2Q&*17GmMlTr(Eohba@pbu#zv_i5`EI1Ogw$Qn~HDjm-)~8ikUNep}88rxb+%57E*}=mQQ|r4kaVGS`_z*y&7$4?rd(vgRktRRn>$;%)r=dbQrVPn<i0ZmOqYo??FaFzM;U4Tq)_K5SThG|8Zh0b1VXXn1I@8csVwWg^$Ak{<t;?2^0pTk)1weBqVILW7x@IEZC%T?L`b34GXQapUwc5`b3y<H9W~YzIm^HwNsUa<amJKl1&+IHU!1<ee{<43p2|&1*7WJ`2*PAbzcBd|4LbCGADTlv9qMqxn}q+UV!TZAa9Q#%K}ZhJVu@q@Y!Mv7}-NhzCz2wMoxzuxV#AcGb$@(p!teks)-Br)_aon_c8|4^42w{Bk%cswM$5Oynh(&b&cV70@Spcw?)dEYUp`OQwyz>MdMe+gTBcz06q)QJ#fZp}aGW)YZg{XEWV_fKSF=#w0^Gx>TT5f5<R#MMzNy)&X9-+r1;g1$HsKgovKCR(~V2(C6T9TKcpqH4G{v?k#N|I*DvvsJUW&U4xFC;3%14p*K2@O;o?9rrz=JLWSfJ!d&nz@nz@83>lCw=x{m<PUNBZ5K!fPjui=fNR)CFP80{-1)0nzSciihuCQ#eea#)4g5=4RNuoYeA!*7EijkS+M4hT9xPhxx=?&Lw83Zk9_3zy)lF{Xcq)of`o^GI)n(=N!oXr`+{g<c^P4}oBuc}OC!z!;lu;oVJt)$ZB!#3ez7pz9AtvIx#9f0%dm=PF;gvv^bra}p%?dTmN#HkNcR9Syqsg)cy3pt)K8p!O)*;~U6v_kCisERP_hKR%>zzBow+-kT^Rd^yWCL_HNM|C1=V0<7ZTr313ta{^`ora$OGXCHJ5d_h8TDHcd02O3o(2h%*85~C6A*L`_X6^leyyeE?Y_l{08WJc7D&m~ire4LcQL!vcV4-#5CzB?YQJ*8nNgih8z1OgnBp54`Nho7@9UEC4mdeRWka2U}6~*Phc|40ZCH{QbRYN;NP>AV-w8fjHrXAu<k*$%;GVtYV)|^;p$}&y7P#$c&ZR9^-<X33Q^?Exp@qxWeO$GHU)dVg5D5fadZOfwBq*RW5maZ<GKiOcBl@<42?-A>_`E)l;1+5pPd_YIaJJwaOf>jZ(k0i@e5h<!n1%b+SmY%_SuK$FVfoaUi6V1Y_Q|)-vOWcY*cgZrMeIXyO1V81T;U|<RgNNEcRui^hF&aT5K~y!8=o1QSIE(8Wbo-_;{O|W*E>eW_3@4z!f{D~Z?1MOzN-^Y16x#cXi3Vt!FVDXFwT%5%^Q5&G@<RF0+1`T}63HrVv`*J;=g0yJUr=qGkl)~b=_1@w&$IgbnXtA6)@W43urc49T{!|A7Z4$Y>H>Nwl<{PzBO!|elnM7dx-@>5K7i3Av!U#W`zL_~>08>B9Vck4nmvLh$Q1Z*xI?w|(ih#8n4}-EE@;w=i99GgS^;WZc4()2--u7A@}0|AIqwrSR5*sN3<esk+B-WCm?aTa{E8ng#|@=zcrY=C<QNqT&<~G5%GttoahFBmoii?C!^G#Sbas%P(2{}dT$v%WS@YP*&H2Pe(aPr*Ld56kQ*Y9R76VR)?5ZK{cUrov@_K#EpaWZ|%&Po|=a#kAwOGX#e1NfiEXt%o)()kS&9C4sn}w4#S%s5ZJ?z_6SH%fd;5%^SAYXoqacx-|tyzuIT5BGPo0MQ3K#i`#gdMc%aYUC~cz?X}&0gIDnxUfznQ>i^&dT_)aF5?f67fiwUFq!<NN}lvMDB<)f?!;}H)Y=dbtFUjs@^c3aK^RdCjbSO_1iLGfj*Wxa+Ls>9nU>k{#EbtZaqOxa8cP>C0QxL{4SuC7oUMf>HWMvG;##PY<w-i35uR>j~LV!+A+V)wwAwg3>Tm_Zn3#Zn!Rj;|EKn6aglBe1cw{VcHEN-6!g0rWpjcIBb%oQQex+qj5>g8gaAFs5T}{vKc(V`1NWI?LyFSgl#ujclr1<Ej>F<Yo^X4*|3tcAvd^%%!#tTRk@)risE8hbjhuK&JExo8e~~nc9C3oNPv`oCK#=T|dc{PI(U0>7V;#uJ2DM7!wBlGX3^+T!P0UnNy(qpMQSb6+i&;6Y2Z?r>tYmhi0L|t%kQjr97!3yhtGM(LWk6oJgqH;RAwZIl^Y*C-3Q98K^g?Cd53G#Ei8?g_AtO2V3m(N1(nA%4<ioKih`KEbq~wDRp<tL{toV5Q6(9n$&!V@3d7DM&|1+E)y4z9K*I2|tsP~Y!H(w52faPcD!SEf!O(Uk+3@9Cvi=Kta1x#P0F~#sYdU<Hz(FLX25*EzhFQsn%20z@{Czt#V6DbIcBiuJ>-p$#mo5~<-mQDwlb)o^|su4DcyX7LrEpm9V4p39uIQ*(_n(xRDurI%z1SUujjNAFX;0P41sAXYE4>3tTAI{wA^A@o5>_DxQy;wX6Nx<}21$s=OD*x?9{m=MwuR51vRc?1}%G3<~j@agU-SauNot84!3EDim$u+|r`CX$sO`lN5+WMaB+QOC4nIwzrL{RFNQF-5)vi1kZ!CMoY(xu!*%rcxY#lpD5p3u5t4g{@}7umLp3&ltmgoAgX9DppYf0FjR<KDFG^0B0qEr6!q;2bI>E2~&wziA>9IvEA1EhfEI!6O%6l|QG}YhtrP))PyJkAfVhJDZd>IBOyC{(z{$hw}vt<X63%X3Wz@9STmVE^F%EIa)Vwo6fTF!q3f$W`GgS$1nV2NnB;JhP-_k)}E3a5oK}g^#IQ~()zY!2;6ItcLGcq5C!UM(cCWb2&uS)8>`kW(mWyEG{x6PAk>nq{Cy+LNwH_`aeTnBEJ-$oj~pn*#3I#oA4e*7+;aaGaZv3XQ$47SyP*`0yFArj4SPQT`xk&XK6*>C8n55Stj21eQ`cTwH8wUa2+a@#I|LRPtJ8RCn7kP5pA`rc8TBy{z6|$}!Y@k{?igj7QAXUt0CMw#wZHIX32Y8GhwYRsOO@1-!te<C6>v2S169+lB#;|G*r2@99^X8G6Z{`i`f)Qjww!Z72!U)ql3jBKIRGd`*G_<@G>1^O{34}t+^Ayl{H2J$3-+e)7|xSvZ7S_N9RUbzx4uF3<Wq2gPBKpH@rVW`HYIAx{foJp=WIU?R2>wIXV>>X9Ehkq<l@SkiRUy#op^xRPM8KzOl*RUnetU78)d-Oy0W7zu0#O$#K50z3G7*j!$B-o=6Ze_hqt6XW*d##tjq@gOD*^!oo!}WE}ZZ~1siXHkdsYA^{_v?c74_h7~0D04{8(IUX~GY{w$j+c!P*SYE}h=d`=7!GV>N~KzbIFor!7{peCZ{dj|A7K$5S2;zLr<*gu<ve?0)~CbA=j@Q0kVDoumI{8GQ#@qLw!f)|j>6RN{m_DGmM1upB%W@~-_jvg^^xt?0{D;F%PqMb=_*|ztH9KgPSg;!6dv<x5ml5h&lqx|&?=-A-{h`MJ3!kE3?JPMB>-5z&qQ6%zPxSiBRfXNi*WL~=w>xjz5A=@s>f*z!uh-@3;zdgsNt(x0wV?WPlGrNgR@a=LnOS0_jWH;PXG#Dd0A6l>;-J=3W1Jj=2uUcjAe2T2W7$RJT2F@mj)NPpITh^ll`JSaccOON)3>i->A?M2A=An(I2_Cd6Bd38DI0Q9~RAYQx7L{{k%S-uJo_4Qs50iC7{6;->-Q@wVLaVOb#n<)=U3wkU|F_WTAI$tk2zkvt_W!0D3=^Ii`FcR&tp*3v93p|s-U1Skg>SL@hojP$wC)8ymzIDNm7KpF;oF>F7=7`>;2^s-9|#tiO<|Ich<pv`s1I}=AzBK>GAcDm<<k-nW${?e(~27imwbhXV$#AFKOCW#_%%G&xqRrx6!v!QBr}8jUQ+ocql~m64_)3orJVjZcRvXnfJ@vs78Htn$yi2?aZPuyW-LN}4Zq%(k@aDb_rx<kJOjoy3DZKR3L8&~M)NzyQzE&Qw=1l&cxqOVZ&sIE?I&W~obnY#vnt09te9EuLm5q2ngog!?Lzf&W`ZYhAseCt01X^h;sVXZ#G$w+kU>SX@vV974mLB#?Hwmily0@kM)tgytJQ^rY5+Da6wd#)w;9Mropcin`T%A}_98zgg2F7RYg%N%oW={9fhNi*d#uTJ5QE@V_brx%a#<<vsn}XnBzYMyi?Nm|{7Od{nN(8nFFK~E&M`eT9?qjhD#)pf;R`xtdJ#E?`EgB72|3|m5Tt?X-(DvWbSdtE>s5GQ?d-@&&3X(X#W%BOA3ASv#~NqHs*QpGQRz@?1JexYw4aW|CXQYrhEyp}BE_md#7ONq9U>NSLLWhD*-7~E__>S#^ycJ@JM6X&wQrE2R^<;b%-!ikbo%eU5=&-5IjXi7UZpE=TJ^{%CESZ>N{r$>ioN%-2nY}zpD(S%S2g<WGbLVBan#75=wI2sC%A+{nC&VT6B*HNW60tq@8fl#6RP)R<yHVUx0J~YUAILrC&<Lz8@ELSwjONnC`(?yKIaH9{yUy1-qDCG@e}7OiI&R?wk<BxaE}Av@+1K0Z45XmeU3L<6u4t`OY2)UJQ0P`q(GGQDzJj|oNS~V09~LllqVuAnp|SG1A!PV_?@`P4WE!xgHK$#0Y`_gntdI0AQiRIXupd!V*Cvg3ovsTpe|9x<-1Ibv1B(_z3^>2=VCCg3N;UAAy7mRSCYU@>_iV`tt9ONgwCLLzxZCI1)BIC6|9b6ujKI>UJTB>_g5Bi2W+$rmXp8p4<7{Dv?Iusf*p!qt9aq!hFMyDPp%okt|Sn$mP1%0e}2Z62SKnyQwb6bzyez?+wia`+n*F5zAH#DLE|N{gLMK~n<YHD1yRM>aH0@`x$D0WWoGa(1D{_DU%g0y3y6lqO>M(@2_^7NT=_iKmHTWtn?wbTUFNgjf^omC)G==qFvQWp{(-F;%j7hhi%_1A&oqPb#H|w>?`HxhkiqD<JWbVxP8`mmPK%JWUi@sP*l-ibNwo%_q%Hov<^?`@_wv_)-9IEPtj{ghr^#@4Ch&FIM?oZ=A-4Ju27y5`UDzE30MZHo8SYn|#KikNAB=(FSgNX@y3SH3{kSWyooO6e2jtojfF!Em3u=^VjaL4#Q?z-Zp4@v6PTZ35)Kc{f3+H2oWqKqa<pH>;G{;F2lUUZLXAy;Z6M;D@WHT75@cU)(cZ=Zf(A>}ZvUa8Ru*Z>baFS-4fn<j`Ax*@_fX?8=OOE3_kxPel5QA!-OH#AAQA!({VOomJ+e2C;azr=OJ@d>fF$3$vRqMCWJ>OgG6?L6@&WJn1T`$kBrb_-y{)SQbMt*+~-l9|c(7c*<OXLqHqV!TS{_NT#gV%Az?JN2!*s?dZ#a}n&G-~&%!-v(d?D0WibcFI2kaLyYOC)eyu+ly|yNHQLFcf7J!aVo4RfD1nl5h3J2^BuXSleK_S#k=?M?6^dAywWtNDWH71#{*(7q?)v{}1o9x`a_-kv0>Q84^>n(+MWpL=27P0ZL099LgGoE_9ZddCF&_%ecX*AtpAA)K(mOX0I`rZAR{-@F8S)o<}u~)gXs*w9d_}%MoSsdeIwYn-plnj3m6=0f69Iw*xM7JXAh-*oE|57vjI|{Fvqox+9QeU5zD|#t&ThEwp$)aUn=uu0r!PYjJ~EYtSKs<e^+t8VmZ4oom%bK54Dy_O}K_ObWYaU$Au0P<K$y6ZBkWo;^NClD2hT8OYY5qr-V8C+N65#<Xn%MIJg$;ny9CL<sP)h`JBY?~Jnd97n^^>Q<-ZX}bydPaJjPd+HTz(kp^~w>*RVfmI2o$5hXNAxygMiSKm#A~FeekanoxqBYEL=!WcZx=TA#;?Owv-3~M|QIw=Sj1626zAFWxlYwRlBsEMa?$DI<$wcu&V}~Ad2lIf1m?x9BLn1s3GM&l-Rv~0;T1k;Lnd2#mXsKdHwIZ#^w~`<_rGMc?QTzTKi@aU|Xz0a92A0E6Uczw4-c>}Z^QG>B_)b#@t_Mq4!b1LY=^;Dql$%+@IvAm??GreMrF#fB4U&YxJUV!@>Pj*vrtA?E2!lI)EPh=(JSYqehjE3_tIm^*rx=o1h8Bu+PJwAbmLiBFPFz}>9ieLxgwJ4JIC2hCogi9Upn!tdLx&r4j@_yij$J$MGaT3=GZRZnC`LM?$-x|`AskC-QCv5leb6e3GL8JOtJST1Ym87JtVXc=&N(jae_v<;;LuctKB`(N(J^v6ir^a3(yThca-|YSRiDyAgv}>9easpWM1Wif6L5}iuV{kCBfX*tdpgyUfIWC(<tGjdQA~CfA|{xuvRGqS#JM_vSUyBcD}*T)UL~s;x2ge8hR0g*?jmBWt3omdocE4l>Pe3uP*BN%WHP}H(=Egips*2seggPeF_>h0-*qz5gi*k20R=c#vh1~$3{CKIEi7@jwaX1ze6hzbM;L2AWR{FypPuLXKF*rU{U;fF^UX5EGaIf_&`l!6w<0~g^=7J74Gyp3Q?M3it4$iNvN&)E1f7II4*}-4;#hegw>^c4x07f;LJAisb082Ak0=Y|T235((W?I(d2MxUaHwWb6qj!VYpW?nn6AdrmbI_BQ*{!O(=vzAN9nTl);#&?hMg&dJF;%$8i*^kCh%Ruo|#T-ZVF(JxZzE3v2cImrFfo@OT;Jv)P~|(qTcexfIvrLz1F!|3i+XQHdq5_=d*P0@Vezq`NoF#i{EB{2tCwzkv4&f+!|4pZ+!~V?A$rzH=WYOt<_R`UF?|L*7GXFjB?I<>c<_>R@Aa~veuE_0xUFVQlnb@-Xd22(d&RwzD8D4hu??-R0q$Ml?@SZPXZ&iSy7C_hav8vFnZGc&jvwt64NYrI3&3{0MC^rVA97Sp`SW>ct4zLmk(a#*sQq1QNsL1dcZQR54DNizAk=Af|H1x*~c4&ZdXR21J)@S0>sd2p$HY%{+?BxfpQD(l?9MK4owGBHhAb$!o^jYA|!*T^+qa}@%eqs1HRl%T|IW&MYwX3*4(q4LqGVh!wagPHccwggWt_n0_O0x@Ky9edkLZ<bt#d}<v)F4!%1N&u3trFX|H!Uu)K!jvRL>!df`%kkl`55@G~v&_dGD8^xUGa7nT6Y>kLz_hv4M6xb0&?DeoA>y0%C;PpHtbM(|@qN-z8Shq3e&P!2k@209TuZ?xm97LrNa+-M0QGo270l$d;een8*~8>r$Y<_H~^t2H8^5=#|Qn|Axj;80b23j4v638E(?>uqx5D8)NSm=oDMB*Y3nnZ>t7s+@pM@&AR}q@+f{0aLb{9MGC3KtOr3#Q60NwlobkO5KomKv0Yp%K-h7@VLicl0AV7S8xcBvY38H-}sc>Y3lM^fK7%deOJGm00TqiU2lt5DVGVhG>JIEEbTU>!*&+X;*o)Lu4YNn2J}wBCWTKn6%1rC?xO;}%1~kkM-Oz0YKdJ9NJ&-$gpX*6O)+S8_N<T$#>hD#5ygsp_~eM$_sKf8HlS8HURX2hby0N&T{^jrU4Cmk?rHG7<fH~8zg8xf)E*8;se=Wy`($Qwl|@DcB(hwk#2xpT-k3&_ymJ~<9+d}?RPvi+Ky#pwYBRx8^nA@EKeA4;3$z6K#uW`8v$$Pv)hHVKL|K@3L0Pa7PU4XIEupTL3xG8K-X@28zf`n2)9?_KXOYD{NNTumY9iVmm?0c@P8z!wcyve<ut~S<b{*zrD-iv2x14={j69nqsTv;ny5?(ZI5bAk#~X<lalg^k9-M_K@Yfb?_>larQ1Qg?&uGdV_fFarOC^tMq2PECZjg^sS|<sXcALR+AGU@AxdP$^V(dHTQiSltjz6Z=q+WP=Fhk1$MlMYZC^Jw*3$#WxxkgsaHt7X%#&0VIr3zmQ5p88)Tv9q_dkw|~tBEsw<`uAmm)7AZ2XeS|_H?f>!83>41Q5rEvO=X?v7jJQ^Lpr@jtH8vp}^LaA<*dsrTVNZqI@QrpJHJ0E;_Z>D@TioZFliNo`RX_8qf1IK19$KP%5o53!@>%erOREo^h;NuG&$B<}A3yE{BN4CB*Ew_ou9KTHR5+r>=xHW9o!g6qPfKTO8)5P_Hpd%uuzGQQ8JiT)X22bglOAZaZkS@I<dSdU;cIef87AlyF^)&Dk!)UXrCmYGNyIR2$ME=uA~5Kpp;AMpDkDT(EvivOKSzz<Q~Kph+U=(gddCel{{J?g`|IQ$JOF#TnZAIoA6mqpuj(DQi{5Qo5)B>@0<fjG_&r6LR6~Nr5bA>o9@9RQHZ*m7WBVQ7e8awgC`C$VO2Q)U>G1Y*gwvis5gn%LGqt`=+?1U0r_KMHoXX{KLEz&IgX<9$0iw>6yS5^;|pmeQOy)W?kf{RV1}*jUJ!&kC}-OwM;5Pg9BO7W9SElB(ZPR?O<^5A3$s-wJhOoySU`-ZMVMqiq;AzbE+!DCKuB(c*tDWkQW`yk?@4k8lpx4d`N7Ht%sEnZV{Osw+Qps&l)PHYR^5lQUCIJfPM~zCK`^Q>^PyW^w&NTmI9L+O=<B*nbeG)Nr_RD5<i=iLYeX{4i}&Cg!1D5YD{{}Z_%X8@!DP}d5|$ZCfdbM;e3*!wxa$<QeMqD0la-;RNfxP9I$Qlzeb1(R&CwYDrn2$9@}Wcq=!;UsHV=YCko9M)Vnrs+^)rz09hkv92)#A%1xe%91ai!T1`=l8>LWXk_Q;)XX1>%N<C&f%z~efedQILfne3~L~-jCEW=vTj+;hL?v=o${KTlSq{6PWte~uIwVu`{#TSX!3<<a*tX*CTJ62z2|AF?$?1&)C3*-}VcL(TPCK*IlEVdnE!!UG=^Xi|wsOLo!RTJvWq{Nb4iAm_XVkKKRrUeW$%-gq2a9od1h#sQZdrO?7B~6z_DwVgQ`pQ^l9;smA#Z;slU)8^W_oJwBGQeS;;chtS)yn0RmkcZh0q%*s5iSyI1e!~wW|ddHywH|5NUOnI&pBzvJ@g8o^@wbOv4G0>(tUEy)*@+aeb4CGBu~B7ABEfIz~R&TA_WNPu5i9u?OD;wRlzpilFysL4AR2VT_j1+dJR*VR5%b~Z?_Z<iDC4KI>tdd(#}?MH|=vwo(1?&JYLL@rresH(|Yzbb(-{cCTu;tp?k5j^c9s9tB$bn?!i_E>|*7<lEN!=rDCjcf(RL&%KuAz;~P0C$FK-Yty;hQgzCWf&U8>&l|p6t<m~1Yj{?a;0fz6C1&>be+1^NEYC3__a7OV;V<X5K;f3?mAFJ@3Pip<etkZ=hb(A&44i<h4b1r<Lj0*kO0td^Kda^A}4PFc0E6RpoDfwpif_=_J=E4g~w{F+jHSK;bRWr}W78zPKVRb$LP*S8NgYX)F@WXF07X5D2G;(e>jf3=rWrf5}^zD*wXa7%2>$FPY5rZ?&^op;DmFuu#7Is0?XU&krhryvw0CnOUl(Y(4DFHA*`d0OHoeJ@<#vm(`0cmpu??+^&p$vrb0lY%d==t2`OleVtn2I%KNBzI7`GgCtS0mUHA5oWxE!Cl;4-hV>$#JE}&jO8+0B73g-cZzKrPppd-xQQ=a&nDE_tU8J>Zy9~vO}=-6wznY>})Itthe^Hsc$A9H*uQf^3yoL4?qur-f5($RG+4pU9M8TDEx-LYvJSssJ>H|>7e11^yr#QAq_J^wr%DFE4_kKG#p*lhF9?Zbl#chRT;R}0IDsU(O%&aSNxR?kk4qNOKhra#x_ZvHm;{9EV?7tBH}^G&=}{%%qmoBhwzommk#&`f)t7(XLLf$>^D7Zrt-I=wPd`NC_2l^?|Y(U9MJ%p<m?`GpVGH+{*w<IM3gUxb8lg<<w~w^G8>Li7jOFSC^dx2mP6Tq1}u^`stPt<_84-seEG+gzRHfXmEF>!0^(VzvWV2vtxe-ckw|WYbOfv3Gi!Vry=jY=Zk;%@3CqVPMPus&FV0(nQ*PxOnH=w}q}?|9Ma(pBhSd|<V2E6)F3%vI4WNH7_uy<Z!(+4<m%1UP*eu9DbFVYSWdqhyxtv<4nwAc<1)&1bLxv<o{scU&Z~#Ry7!k_~5aChDwpBR}q;QFB(T?I<MLNOZ6?6i%&(S3vU?v)}2!&^f;9EdnR(eMeISvL&oRfqUyh+einf!sM!>=?+t3V<v`dh%!2w&CNbY*C_->W!dInvSRhHbCT?V>v><j&n+i8(;muc1TooPWTQ6DO@tj({umSQzcCC+`GVu10YPM+bouoybu+@1c6?@_adYC42j$w0!9Dzk_kUPf^Rdq;4)x67b$kR#M9%&s==ZWPn#JCgj$Z<kcQXnpHw-7C!2@p^l2_Mr)U0$!mMz{a!uR7U1ZJA-eq{$Ks8RQq6_d0o?KG-6iZk-`V$j@$S?ZL%Qe|dMXORgPT%Ca|Cos%3L_{&c#aWQ_R}JII<~lRvBmSr=yT4H-#S#B_$OKd+%##gx-sF>A5(Xv1SG+L%`$EPPGJGiiYo?@DpJ)C#09+Fuk1(miF~A3JGrtNe@k`Y8>NQM$Bdba|3Oy<zDur_`CSD$r%?ubZkWSg`k)r=|PLNt!P{dY1#=<|JFe7C(6=Sp%e(DJ5Xt&(w_miz6oxp1#+=OMqqM*n`d|d<(x~)mdIvLgEM*B%zD{JGz-5eY{h!?E0LMgo4pImIwR~(g2L<jXYOx6h5ra59VH)3A$`CJ+M-aLP^&>OwZG)9sUA!++bkiX9%_<WL>A#RO$6285T!p`I&N+YfV7`fu`%%qCmMnw-Mi+#vjr=O<3Qc|w{*Aa13Go6ekMReR-uj~vy&XxCha@vUsO`c(bYa(96_V(c)m1;s!ZAf-@jH*_|6{2`l|3h%|j<uWd$o!cXrBOz058q+|U|?d`>5;f<O)YHIR7`$|XZ4=<C-|J9>LxW`PES7Tks^9Ud(d+&vTNtwyItT|hv*?&AI@rWtLL+Gut{lE1oii^i#$bZz>Qc$VNrXrbbu)gQU?=!UJJg6}4h^}Li&%%A{J5f!dLqPiK<NT4LAMfQi94iLK@=`Az?w-)-hnvpgm*x4h3wVsWr$E6Z>9eHWMTRrM%sZo@*sS&d|Ml7bn!M-CY681%=4x=scE|m0fI}6hUH#N?qDo8JzRhSuR<F8Tq5{*TBV4oUxJbwe2m?igsydiTXo<0jc!3&U{%fiKGjkvp92sqmi_4~;;TOHv&?oQ>6)nB+^D28jH2{0gi>dl1oN{+XlY%=CA?<E{b7K_9rvDQTd?P_ukP%Yl+JT}9cby~`Q%t8$g10e;xcm`(6DmQ{2mrm)eJ=ADc^@$JcVsx^l!5iphN^_D{gbs+yYuebR+9zaK-eZtzOL}>OM^L3%nK?@DwQ-anX>2SK4tVZ=s?bx0y2YBqeZNjRk{{drcj=AWamVPnH(Qk(f!$7C_Kq)4rZkIdZUgab7<YhcU9~W&?{_7)Y`$tTQSl=IG<pu>j|&@<gf<=%HrWL_ab4(<yhWp1Z^EGPdW{qzQ8$1Z^7aKMIhI~j#+NZ&-8)8mKzS{q=_`5&U}a4N`rU=ycT2@X8-^|r1TaDg%?JkBt3*~(uIit>jo{_7H|olH9XC7->JCfW6HbBKS_?G#B!ZiwgAj=`WDN0LWj&u&)Gg6JZ_c?;p8$xV#n)1&U{pw#>d8$Bi;KwY$Y*aEE7pB>oS4{oH%|7uCZ*{sv7CJ{oA1TyPT@o%8q&`c4$%Etpgo+V2A9EkQVEBMD|r5`i1D5MlHs0Di1MrVh<z1|_Z^1QtN7`AD)^3Ylc_@yh!ScAPh6w){%eQUXdy)1hCtPEQKYwNe4Ta^8i({`x^wi3SQ3pgnpgh^MIl(g$WD~*_;xoa3SdL4a>(#-GrR^M3?HjwK`DB<i&>atpqBP@oENIsX~4O$nYvR#Twac_3W9{ht*bY<hN8Y7A9!jyO0&<732dK<x$Gx)J9Tk{+sVv!;<ystK>ZrId*@0PYadi<XmceMRzdj4jb(t$H=1boVUb_;Tr}`zt&^LYvIt-gJ2h@MLS%b34LKJMBuxbT?3DHuxSs?hkhXc@D1_7nlr_(pQhjwGmVOKI4o+qnk*ijbybYjLy)(9B^W91cMY-BZX&n)7Tz%z$ss7)=F*?X1Lnv>74E?C8QP;wMA1(}B$WreYnkUFsFLrO#7<R$TfEUq;9W??<QGU5jRTv=1Wzots1iw(s57&DIrm)0|A2L}N3{sCt6-*Kvzllh+FY|Wyy0956{<xYC=+kd~{PbIdJR;+J(;{blrU!=W7{V>HQ>OMbG#&Ru0_hK>8R}8!@|Voe0GSyvY9`j?`6cWCha+?HXxVBo8L^==Xb-?$s{)W$nPyxXWeP@+#gj~EgR#*AVEP#%z<D(!tuxQgdA%$xtGBs}>=MD#a)C<5j??bG9X{ZOf(K5t_`y1zny>o2%TM>TJkqcG$D6I<M=t#@w+Fm#9Sp7xM!SrX2uL~~TvAyfK!=vP{gJby{}PnfD@mNaO|~H|WDAP?oiDL0Or-JZu57SqD@ki}MN-B&`rIvO8<2TfOUfujg{oB3aU1yUb%PHEa&tKZ{VsYeAE6ZklbevsEkJEg;z^@8GIb7e?V+@13#PM?pKNKkilgeU)eciubaAET$8yhUfD-p9mxg?^*E0#7`rhaB`sH#(FTA=k6+j)6B(!A6f2gS|$X_$x2k*IK*ujYMHAz{7JI782`GCoc0vK`srk_2gt1Sq}XFFYZg%U0M)Q*~325Z-Yu6w9Og!-~*ECGBw>kwxmj6n;$&3vSaVB-6JWy1LAZ%riu-@^ZKLr!F1TK07@1>Q}#5J$Al$4Y9q)8wH5C1nGS*qH1GzEizv0OSH`+x(4s<Xxs@mqf3*0?K$g+CzQkzC)ETaYUC2a6I8c_(TEm#rNfXdT8P=;Sff<lvEN|+W^Lbb>=hj>nJb3vP4Tal(p1>`1D_PJ`_xQxScKamV<A{MX$9`i(Bu}WuOE68j_j#)KITAM545Rh&H1ZA=cQIsm{1^EU}4wg>oW1NjM>P3Hb2*X!+Dl-AMd1V^&s8!iRlXuqh;l<GBgYbvxzu%{*%SNfeeKd@4NYJP4jF`rC~i88GSRc>^vFHR|I{rXHqFuSHlViAn0JXOx8bUr5F=!|G<YauC;Ti1QqB&CFFl2^JJ-%?z_QrGw5KTOVGJ4dVCMnZS^NLRMTj<eu?pP%UJ^pP0MCpp@b|InszMA`R?lH;hL2#T003f&*bD@^T=eJ?SM?ItiusFA(x8o!!2lv&r+&3%gRRDyIRd^ucLF!YP0rg_p>yC`@HC4wUv0QR6Ev8%EN9*7*;HjCZQ^`FrGy7>zUA)oautxKK^@4}qxxSsH-mQ@{H?0B%@mbM1pF{Aa+DOfsKB?&P(-07#m+v0=zRU7@`r_DRZy?7>5_P>~uauT-arwQ_k5Khw}>zYXL=tdwst+P{R3L0>Gav}IBeWv?{m#@IsWg)|%v$w!+kSwj1nti4zM$VJLgNH&bE9yJZ)L$~;(J5lMSp;Io@DV#=ctvPAGLyoiUO-NevD3{@&7#`*i%S56t3Kz)&1PxX~qIb!$B_GTdqP_F2^;3=RwehN19mfxl#o$94@jF-oWv_<d$?iPzNW=<o5`Gt4D7hZ?6Q5DzB6W-&Xq5oc#&AqUqy$&XC>x<OVBmuw%ZN19aM$~yIdPySh$9AuM?%8|m*Wu_4E@f!?R_IieRVHAJ5Lopu<c&blGJ8Wa_XE(s#TjdfIoi)%C$k?<s10s`n=sg0Do7Hq66y?%sCJ34iE5^-}ac#CZrvMRu^tOqd(N<d88~~a01P-&?KndSLN|9*z2i)8W+yi31|&yoj`^#5du^0@c+(nbm7=_5q-63#b^ezAtnq?R&Cf8(i4g<#A|oYM=nFCC0dz7T-Tv|CSiCMZ&e9$Nbb3uLwX96Hk;!L4q9{Na#bpgmCUCVdP1zVzYV*y9;;8kitkl!9F~6_%Z*kOKa+DKlJpTJo)xzahLS;%BwgEsmU~*9PIZu(!en<|KHyZGI##6^8L9nD)Upsa+EWG5=YxG4I*tO>HJAeQTqC&_SQAs){A7i+9S-kkE5eu<Xx3L90tm6pxyuUj^woGEkmq|~COkz4X|TWbwy25{h!bnzCzGz^gsgq>f68J85Zs5J&CGK{6s2AS%X20z>}29~HhkH2-d;k<yPdak#rmWF8{ce-gYg*+#@H&fDU?nf>HqnH{qHgnRYTqLjX&9!bh0&0=zct(8w8<UQX2yv-WZD)qw*eNsBQD@jHD=x5z=b%3;s`_SK#UA@*+)ADuCbii?9D!1|VPJS<+nMuhjvzK=gt8l}I{VMrj1H>s@z-kZW&=^sVGID&Vlm<y|^(GOpO`w?XuDV46RjY;A#T?SQkeBP^trWXS0GDpw72tSYw<D=TiX3%;C_!8S^=^MwW3@hk06LXCnt>7I^j6PsMJSnE~YnH&VwjqeFN_v6hI;sk*nDTIO++%vL;EqC&c!A|7Rq@`dY9*CV{Kpp!ljEAV+hvPYaMT>tIz&d60>GB^0+(8K?7&Eo{^4no~B*01#>WL>Cww<mv=Y00X#HrsE&EC1k6nF1qXnrGTMWO@R3#>{fkXBGC0pWEZ56k-RakFls_**Q#ghy?X6a}HfK7!U3hmF0mAACv&)+dpz3Pi+$(;<nbdz`X%QEAjA7SDR=DsEzJ5$%X`bEl7s<Z)9xOsKfPa6;P)>K`Z?{$_F<_GErsk+4z0O<WXL|45P`l$Xq=SH+nY{QJc+d6xPrlv!eZ{Nkh~r?L;%4_to>24h4kTW%U?0B~3gG~Hcc2X)WK65QoW{3NdXUW+np^vu8|tXX8$vw}jIlIS@silp&XLNTVWnJ|{*#yKn423&Qv=pW-HHQI!WI&V?JV4Qh193&Q!j6eYgiIFXVPEO2*mt*we<hOGOJDQa)4{Mk~Iw)2oyYnX4sl~_13Og$N7S!O{?3%n5o5+5mo!Bw?udu|H%>!YJZcgZ;7$&9yevl|H=Y{l$G`v!D9<<pYY=#K$DC0GVkX95si_fvP(NNsRfpQ?kShI;y!naGH)E`EeeyT%#&<{82t)N?TcCO28NaS<H;393Th+q#|()k0Pg9OLsM&WQJs#e0oir99f%_V9}@)H$o_I5Y=<1IW)8ZD+G%B-a)F2afgGJ3X-nPZD>5$5}_EMi1tkpE}QN*>#dZv>oajEgWNuxT?VW>yfs(PS4*D2KE>`{26Vg%?)WVXcj;g~vd``A-E2H{En)WRv+O>XMpt0GH>EqblZVAc1w}N_DTKu0JrS>_fOUh<8|WyTxw=J4#D*f8aqt+HTCQ?wgl_3Z&N{r7(m2$TPG2_c}4f%W@s^%*>#kP00Ha<xZ3TwP>y<osE3q$mFPsCRJ#*zj_qV#lOS?&`QLc&Kj?ve9G2`aR|7KHMX5i#}<a)mEB=lHOqz1QoJ&DzW;|-h6o?fKgDpsuplr?Vri<MY7kAawf%h{L668va6LmwuxRSxj8X~XHIls|W-k&;5U}fmE9tIPVS0mP$FRD>`}i0z6LJb6rGbI-z$X|0`uBcc0dI{d>{tl5`rI<;Rro38gm7ix6K`277{(Kf5cPG83ZIKZN*qXE-=NngakS~n5+`MD+cJ^r5v(>Lu|RH$jF11vLLulMOwYZp(P%+*Z22kzXx#I&*ul0wc08eFhF;r=;b9LshYae0Mqj_fwyCR=CZ`4a+y@&7j(W+8d8`dibTn`qF8sF+AN`J`H(2pC$ZD;E_Lv_#`)~Zq?Ft}%w#$C*aSD{&5aKLBVw<>>R7mY_N=}En1n(sUIW(|0?=Gs4^oq%ianT69Sei;4;)5tb#PeyTa7KuPK7Rcpr)K81fC&VFlIB<$+u+c#Npu}`K1Xq)R}=8-XLKubW@x;aLO{3^-#9{MGY2EYwWPf`oSmYFC7aMnjY~=w$b7g)BVa;|70S634HJ$l)JQv$!>7^17aP`;WwiOI65N?oA8!l(9AUYTsI_D4Ko}g-S1^3>zdew_d>9)T`Mec6NeThS$MxJT6dWh#NI|bwDn$-oL*ACAM1n}EqyLD5{mdF#2Z$wVD$*-g$DdvIYL~!I(!{rQeVI}T8XfTb3;n%UgUglEtjsB{LBm3EilykhpoxzpZT<Yo_#@T$O3t0`j{#D;LTGq7=Oh(xKr0{&xMeXsQJ6&hbxNB6w1LQG)vP~kyTPY|%v6Z+lzlnBQ)k*bNjqOOl|Hbhpsp$cmQzrEH5`ndU@#9&wdlO2Nw8y|gI}n|6u^m@li=5Fm1)IHVrIecs5)-?U#+(zY>t%~%o=8k<eqc0ZScME(`$~7xM#joFqlG+)>>-F*4D+;UwSi6G3PSlHh_<{-dUJta1t7Tz9wi&T*FM&5;DS_*7m=XZz*#*iD~vsC9y67@>H+jJ$|8xcAU8YE4oeAOED3HJWXijp}LppKo3?G$>>As8B1IbpwRou$sFoDy*fHzqHFmS4jidAZgRKhE!)9SBh@d_tl!MUnV6A#$#DV1ybN8R&wUvBlO}BgY;Z$U=(&#K4KM;{wTd9&q)a*>q#{64k%R}5xcov9wj-Sgr0&Qu0x^OfYRbZUvlohB)QS)h%;X>YKvv9Bh*7N(irAIL03~zZj4S~l=3GQrxz(iUphoaFWG?5<*6=15nZ{tHovfLSgJV|A6kTy`$+WyZZcr?qKJ_^twENS#Llq(pE~?8639pY$42>h{x}fq72>mRv4|ezsrnjcK>m5aed0<mhm<m1L0IAu!oBJe3lkeu-s!gKyFBlwA;ib+y*sAtenb_Z0nhD|A*p==2Hz)_|YG7u)^$i1vSj$?_bGi)sA0qqSmeNlB>g{xKH!lQ@AhX!~7$14yXTy3SrgWLrgDL7}MmN>IhE|U6gd?$S5{xT|up@cf_yAmu?i7v#vUCOi7w!9rVqW)<H<h>DhJBu6?Y@n^TUAdZgjZ!`Wj4l+jvDi5g~Vo+QN017T~sjM<XYVym_Jy#GKF^P#r;iJ_t<2KqHn|xaL2Bu`w0P!J)l-N(0@i!?hGe~O`@}D8_F(!Wv5RC2ukEWekB)h73RGo4r_0J$*cWc{noIdyY6qLnx54Ut7iWRJW%2M#Ro6(RV7*P>311V3{mS_d6vbqLh{_dW4YGpUljoAC$nD<0#j=1(zGy3WAf0S55U}%;B?j^Ae_pU|7Vv%aT>6?%Q;nNpD4=fnl@RJ6SS+|$b=svmpTZ}F)Hs8=#oA~!LdRmTm%mwUkF}Dffd32seE#Tj$MGqvkC?qE3nlSxkNyFWW}2l_>sFk$H6qk-o09D)ER?i8lqB8mg74;^?c%?W9!7k7DOojc@ZA}Vmt&XyrK{b)#`+M`NhAQpcJIjQF_lK236*O&?;DyZgKx)oB9uebf8rz+hWXVj9TyDCpZ6*sqE17rVJZAMRpkZaH0@664lNSK+#l0EMRX4Yq-5z*8}ge;yn;p5Q)2kNcbb96_N?mB%bImVMMl>73#>93$U_U3^aU7D@Rm8j}50XYxg%_=;7l1ri(WFx^-%f8LD6}<x+ec(j;nQT|^ll;NTs7KE{DU;aL*<?(Rw;8%`C_co}ZvRv<*zDzJ%K$Sx2Vfi^i8sDFr753v9Rrbn5D)kNg*{XJcItx)9XPHCLheb$|b?!2t&<{397I6^sS6kuT*&%SH6FC3IiS>u40_vN~OeWjgNUqEc`9GC9?Un=J=u)-ip$-l0%8+Cpxbd&0I&eds5YjW(g5~=--MB=&PIT6&TI1AuEn^U)-ceGUY+^M{u)DXi{fCRee;b(5xRKYir)3a{>(#eX<xodY-fUTU`iu<JR@287{KGeuDo|KZcasVUCrSNm`jY5FH%8Mx?Nt}X6-oa;WZLnA{K=ZT!I5EYcKfd%q-9O~_jfRO`mb@W5oR7hfZ2(C8CxIJMe%+TaE!fn3mE(T!KMCEb+2+Sl2>b@!Yhpi~wIQ&-*D8{4<r-O-1!g%iXBAqC=EoIL25r@Cs(#okk_ALf=qDvVU>3ybZ96C8%5;7(aR0`6*1tsxC4ah;Vkl-Keq06U*<}WNr*K32@SEA16LOUC=2!r!NDJw}=OblioT>059u8c}?yWF9lJRUB#}ohSL^D|q8&?*xkA#=g%OIm;I<66^=lhC8dMX2h#N?KJv&g*KDsKy@A2PU3=ZyKMYlgH*!_v)wiuv;HXtD56VXyb#1_wKX*IRz3+-fBlppy9}j4Kh?n&gDduw9_4k|L7e4R~^;fS)I`qZkV+Eju@Dy6PlW&)9dwk0KN05Iq(qxM7o$vXd+u@6J>f4$CBLkya!T>Qwd8Az0n=DjFwmB(Qq^qQrcz4jzxF@(e+u1)dFw%DgGwD#t?S45}5an0#rdipX_8U?b*n#|y}SrbwO~?o~4m=A2rOza`=?3Mr|akNAoCe-2bN9TtR&DGzF*LC>*hRFX`MHZrlSWYgC+=!{h7(~hjBYoS`G|H>{BXwOSEZG-etCS*r0%8tj09_aq%Mapi<n|=OD-F)zA9JUg*nx#h3$$;^|TEOfc5oROsU)?_24#uhkYckl5F;@W66V7y(yMm4j<6+D2h}dN^G&9@-#g$A~A_;&xM9lA8j-WIcf9YqYUJF7n9&c73LY(GF3$63c7TXd(Tinf108qwv#vKh_nH?-=Y5NHwTfanLlT**wF<L<qf}+@A6KkzP9x9+&QG)4beZBUn{CfBoMrUmnlWQShU5|;PZ?_yjWvCC8&T2ws<>ExMDnsoqOgMjNhmjAhl46!hR*dG9qi)#`5~Rb{sINA(m*!Owk#)`~m3{+!G-V*-+J?7Scwi&tvYh5Ph?XbAUx1`XD)=xz`;uUGKjLx4D%jR;y_^nj<zZ}7_M|h+Hjr-XoXYc6t?fut=~>pG+CLikIJT!;aV&d&E*aWn<w@r$b}lfB?Mh;!RW@%l70O`;ZuHeoZ1&aJn43A0{0Q`60qSz-6Dz<{l{NqoHf>$2>^It(J({YjDi@<@R%mE<MMOkWw=&x4p4C+pMJG{oAV2{K0X6|`>C=Z15g_4seI2)6cI+bTnSV2Ha#Qv`G?(}AO`QlMo`<I+LWx3&Ldo(_9#Mu&XY(>TST7xsA;J+KQJ}1JC=R?-Jboe4TIykVa6BDe`K;2GVxs3l$AXm471d^wp)Q@wL<SKd506gA<C&=G13<>)d1Q1Zm-ozDr$$l3Urc;2WFriSRiu<tDijD>_O>bpplEe@GA166Cu5?bZEjnm7is(?opeIP3)9K_XiM^?Qm<9JZKX-2WRp_<k|MbY6*B$hQK}7YCX67j;zmzN`>josl#s%ZetH;{sp9c4eYA9LFQO>>wUU7upMiN$K2IWKd6-eATzo|k<~2q^KrfO5@B{5@XlPtGY8xXBeL$WDUY<s#OXdkVzbKg)E|=D1$iZM-BQC8J4y1IcVionP5<$>1&qPof@jx*<opa%m8{?>F=eI`Rd-1~zxqbh%^VH4Vncdo@{61KG^xHy-MA91Q00Z`K|DBu3pBh<;+CHou?>}{4+--Gxt$x%UnYH#z-SsQe<@Lr;d7Y;7M@NU|82Y+~&Y!Q_zrVe%-`l@a=GXkjRypdH6PsH$RL)M$PxjB;we5cI)z;VSdM|57b-VuEwp-_GYc7*5+hp!Tv%%P|zWeg#Pv^{EKa=@(w`<>z%{AxDudI`sk+nbBb}q8!tarOT)6I6u(rssBy>QJ@ojP5O9XHqYyPVpJ+KjP=$`~gIwzI~VmEYO6jSi5vt@(dhGZw=J)M4@S7#e(*_gk~_Vs{%ag5ym(s;mW3p~0a%&clEov}~kWuJ7dX`TR0tY{r)3#>v!uI$rH|m0#Vh#{AdwTIGCSt|hnbJL~n}+itClC<_E?2N6FR$&JW|H&@fO=4Y9$)4kU{Ylhm*nro_U(Ya&U+ik&iJ8bNk{j0i(1rk2Yx1IZH!*@*o(><SUBQyW(Y-R!;Oa#DS76XdRNDm+uPM@5u7wN1A63to>O9h8c8Z>;s&~1{eW{JA}rn}ADr-RTFt_lP;od_Qgi$~$0y5K-mbYKtwgF$>SS(cI@!Nvgzjt=Pa-qW~vFM~!w0S^s|&4q`;<3*^54TPFE(NOd~+(gQAC#|DQmfmoKfCCD*BAq}0fUu~>)<%U+%^T`E=Jq3=jU)2@S9v*H@bW6VxBM)>)or;Wv$n=KZBRnc0(^i4)&U6s@&Tv?bv{tSi?DzJ0f~0jPBCC&fP@4A0jObuS!2%SfP@eCNkve)Wu;U$7P~fG(Jp+YB(yM<UWz6N8uIeaM{$Zm1+{**%iZqwgw<cKjbLkG*5W#GG>OQ3d*=~B5>bSjGErorp=30(ED#m1lJV$elw}_zQ7`0$guE%5Jjf~55---)3wa8loDfhz-z4G;IKZ*6iuY7X$wJx{L6LNsBxg`7$D)Pm_0$Js<$D$vj1L}CTl%^t7ELU#lf~6alP4)mst+ArTQ=F)iIO-k19DtY;CLA2z!BDF!gH<72aLtVOO&-z-P%Hq#Jwib<6I&SgJMmHybZ>ZR4{;m!C)Ybq!C{j%}Y={?5}In@1@!?wuRkc*}Ew|yIaUNgRjJE(i#{P`Nr8B6nan_f9{sV?3P;%D#-+o`KT0l*|maz00IEBU;rE*6v{^8csL$MX&go$)ZxdIOAp0JWYu^~#AFcAK%&6FhyV}-5C8zhkh%RZ>t)vcS0wan+#HU2nRYN*Tbob^iUL#PVc!94t|O8Ve5#3~Z{59wFnV`=I0e^tGO}_DX8^(#z!_HQRB~B+N^90Oxw3ZLv5d$^?&*-1ZR9G+GY2k8kUpP5flk=C0ckXE@+npxevWyZm{T__H9`K)jLL&=Yme8%uiR^;$Xwd0xe3P@t-H4mJd32qS0D0V3dgL?LvHoWc;vxLy(##(c7L4r>3c6hQ?%!HTZGpeL?alzVGSiv-t=bK<gd@b>|ovTPuR!e6@qN0?M&x3pCuFJ2}6~?`SSy(fW8m-M<Lk|Ltnw0*Z|8BQUx+AxowW)bNpxli!wOxfIQAMR-0=vSn31evMYx&w|^v`?2RKyd9A7ez`3Qe@ws+a)h)4G3AF<L=)e|bG>g?F=g;e|n)Vbq6Qcw=;WLWz?~bZkZeeJY*5hMTExZJ>&Ai5f@4!)USV|oUa?+!16z9p8%n%39THzHUDN7v(Lpoe2f3c3WCmwT7aAHm!alvT98g5h4`joz95>IJ}RmNwOuF7TG42Y&zKVcwBI~Te&7GU_zCvl3N(ctE$mBK0e-5VgJILxiWG19WQ$wy)<i{4=z?gn#hpJ+vLh(ydkdOMjUAUB48(UTM1MD_Q%>@f7fcY3a$QkruiP9g--r|HpH{qGpDJ@Ok798Utjy#K~tw>z6ngq((v)c|&2vJ%I69m`&Ju@`p=I13_&-`&|!NMg4u37a65ZjqZE-4K<|3lO^pCE%#_?h|Vvqq5^%X-B70ZEHJNP02a|%2&X|2Z9=aZwN-}YR9pJxS5YXOX^YljnRq*Z5m1{yut`7Fi@mTb_&XVS%laJC&JGu@oDt#Mu3kbVDZWlKH<0SyQh%|cO><EmqZI=pNbH3CZvZcps~v!gD#M5Z|Bws&<O?FDT+iv3vz}aRSxg~SR0am#?v9T^CZ9dX4CcHOmd?^GtV9!^tx3BEkmCkkugdXuL`z-kAod_E=ohu^ky=;{MPQlWJ;oxr^pG3(9l2_Zl;5&EvRk*{#m;v6!fZ1*`|OOr@Fe(lFE!@_MljjEA~Su0_r$eWzuaGH-W&ta~_q1;D04>W(NA=4cOkIZ3sC2?@F5Q%yPC)Y;hqZG6(UL<nxrUhANs1v|mA+<92q7X7kPn`}g_ll+I4qNmeY5c?yr&p-UrGPkUHn*Gn^ffj*xzpafL0E@%+TEua+<P!BzZcDY&hkOKv<BUdEqj?H>InIo-DLLtlwa7^SQpKk!eUA+Z-xX1T}QHgKPpt6~DxmD~lo@tw7cjxIBbEpZ!Brj|4)=l+We&ZAYz6=G(IsEFCd1lB5E`m0DGLn|!DVr9hpIZFsp*eZWv#HYFjc*$9t~*46yY5h^%s|+GcPZa497_b62-dCED)L82B-sE<JqM7mk3pokG{+}`0!{j8=lm|&@?nZ9WwEWZ3n7lu`7}E#zv)rK;EMs#%z36HT#H0E%1Jo`)GW$aVi`UG1ox>G1Rot$u3gxmH4FNMV`Q!CS($f#J-ibfZu8n{g1{STATKJ3Z3%!B9`!%nIc0(fPV`+jydU$1t4zLGC0_-(WdbkRh%a|XZS>2o%umqp%LY+Kfo%8z7C6p57ot0w1;IQf=~m}8A!e+Oqg4}+y_yQ0eChP8LM?dDN578Nzq~9*)`R^c8XI+%ps{(BN(oeE=rVNIaZWZiekNie+oSQ|Q#f~0xj2@z{ytm~r)EOqevtrn4D*9r1s-F$1lrtr`&<ejlU3>Q5^^ESmZK=1^|!7TvX^MO3bc_5eXqW%lWV-a{7N_%V`YVaKU|XOA$?oDy-F>2e{#qOU}#_rhWYLjRsBgYQHdN6**6Jc$k8rvHGysg?{@^IAMv?A5KueGQfG$HZEc)e!u(u8ybsp}{3CScc{{^7Gl^Sg&=H-}BC&(JrLL)Wp@Sip=2P~+Xh()N|3TO3kU1{9ikK=XL&linMlw44U9{9wSxHU;hOZt&YY6fx+&F=T-AQY%eauD#f=}@)YwLu(rtLiI<dD1UcJvBwJ5%=K2Puu&62?EWjkaNogRe9#-So}36&@X@{c2HRke}Q9Jh8^fI6&dBn!w{?W6S=7y=1-&+p}IoTX{@JHF{;XhA1R*tH8B3MD3_{@xZnTjY>(ojg$hYm%zI9z&}v9GN(3c!tlW%BAjsRA-2?Wb%#x*3W=!Vqhq+gwdL?uw_Um&MSjec@3FmYNH>V+DGl^+)x=d|eOre!T`h>`X^Hh(i3RfDf*bzIz^f1};G87TTGq(4D=3#LfIK#0H6Et)hQS=X^xO1eVYqpkbAZ&sx;Y4FwXo7f7m8KWRPGqfTma`63FX;!DAk(70je|kdQqz8b8jjd_oc-1aHz5Fmd=uV3T(D%B8|Ozx^~xcS*m0f0rmK0PZR}ft7KS}ZnfJDqVB)bpk7hyb3y(AiA9W9IdiV7B&Rm>iT0KJcd5E?h#sXyV<83@PAdix>$tv?lF*kpLC&(D75$)a&03BsD+gf?;}I0s%;a~0B15}b5gSb+teC~82Ch2X{`_OnYp85Es>4dYrMM}0UCDxZJU3*)<}hP34O&h1*27{bPZMU(0|mDacG%K!Ewu60sR6xesVAUpAb;`&(8Fz9m`)aM5XoSh@>*PjqrtITCAb7_$QtaBY6ZLVx|`(%aili+gmuTLV4#qENviCaz<C+=R0C7q&g&?hC{01QNjiC5Iyr(2xGg<y50q`1(GBJT7}<lX^VDfS8uFYRPa=NL!`<zgR+76^bP3RDWVZBq@f)gN0}pWW9Hq@eOHjJYnJfY~RmPrBv!8{Hm6#WAp!#CkV|5%B^4~95PLeW9^w7NoOG+rh1RcFeiD2B`NKXIfuBeucO;KGwWudVdFVSbM3x{wy^XUe*iLuL-S?}{)Mdh2v|G|nVsP`#HaVDjFhRnF+3eA@?>NBxIPo+~HUErmgwbW=-2?luDidlYJ(?1)(Z|4=%t|Jopk;if%q?U*YWz2w-96Asy@Re;l>Sd<gt7yBONa&pSpLhf{Kmza;!JIJ_$uovPjRUBcf}BDSXd%;1|3#HZDA07Ve1Hp>2YtpSy$kFzRL~|CRyDB_D=Sebu6g(&3OdG17JMn-T6N1Gb-v;^dG-ONQ#zr_mp$#-IsjgWSnzTxbg;JTkg<3qys9g<>?Y-F>>$0u?g$YMrOP~7Ym6$}`T3G#5~6xqYBzaja0Y4WE~DWP(V$P^{9fnODc01j;3!V*k5K|W(d|ddxSse(=K{?K7l}?zjj4az9l#uGHzGwTy>E6%3*abeMENl`Dhlo0u_@3iS4Pr2E)(&qc@v1syk|SH8t?!I^Fl;N-+HhBc?t=%ol&3eIC3S<<!2Vw`Uk%iL?uL5lh=<b-;lZ;FCkVqJ8v`psEu&ondp>E@(k%`cvgRK0$Bqe{?bMwGEuNjd4&_h_!1$SxhRrTwNW|uq(g-Y0#Zo~hLD0cBPj|oL%6gBug4m%CVEsC)FVv(%JB<`So}qnPrj|5FEDf;fy-gvt$(ej53hj;7S1_L2{n=FFhHI$PP`;I<=!*jVb$OKtuIkr5H4{CB+zlo6b{3*(Rv;rAPfnBCj2`!yjGIx2+KMdyE$d^20H<SRi73}C2>`W=Q3?seeDqOzxw=~ctsL(0`llH)Q>=O9^cG0PHrcwkzpt-xkOG4$Z`>I_v2f9R6uYS1M()<-d^xAVW8fMUQv2@Cl6y-ennnZ4V9RnOkqHIA}_LGN5G#9_7-o5-*-js1F}5pdJT&!>eC~<{$>jRJ(jX;_t0<Pl{gzGj1XM#;mGezC8ACLhNM{@go~v$!J8(oS=)6j6o*+ROenq1B27uKwot1NZC#{WMi)WMNXZnLOgt24f)WdBZUv%Tal{G%QKkB-n`>loBtc*3jf#z;${D>Bkw1;nGl80xEaB^(`gmqgn|~ZU`z(#DS0%2lLCq=0Dz?t5U~J78SMeR2@B_|xo=X5;Tc1WonBf*;0a2NUgZ|Z?fXTtt%ZPa9H7LNE>98d8cuB5~h>GuinX>Rj9=OA!zF*S1^1Sjh?h=B=so+sTNW2#CFyKI~)hzl@<;nM35HN)K%`EZ{GF32<lR)lz-?SI+^NPBRxfPs=Y@s|(!6~b081;q_dT^TGTQHlhy<j_nI$aj&EynlIq*h3uY!m1zK+x0NT8tZz0rx5sHQ;vS93I2`FMyb`0WZ*m?ZD3CmuIGk;-E6GE^>Ea{7rJ+$y2v<UqnTF9ItR^CXwwH@Y4=qp@ulOL*gvQBwZ!^J*)f~%5ZC-gkRxb)XPPLC!DtwSSq+fXmLkAd!*aN4f9gebdpF+sbtvxQelQ}_kpQ5YSW1ISJ=lm+!~v_UuxKS2S3Sq!*!A~^J+~p$(;j}oQ79cl8JpCzBPAf$mo$-j?x7*W9MT1JwzJ^r6cCqyPXq>c5()b%dZ(?Q&|<fRM*dNo)kM(#DB)0RY&~#Z@cEZ0fN)MS8s*&xsdd<e<y-8;T}+Z96xFR+EYg-@P1*uRR@R%O28V)GS_VwM|xR;A3u8Oi(fM{?lnQlrB=?<^_L~;YrXUyY@&+_`)A6~vH^ic0>|618=#1THru$|x0<WrAMceTO0@q7Xc`~{em_Lqu3J$+8G(}SE+%FQI+mw<vr(%|RB$RZK@pBs#@^^?V-d7#4MR&1oP9>?i@vYaqZGE$EO%p5B?X&eGLM{ki>MKUr@#e{%1GDOPVbGXWm_E+;~2=a*7B*D;IB9*9H^XU*=~lCfOnI>8bc=b(h>m;*;L-?h}S4A%E=Wl<AkTVbKpc1LbTK(5-#ma?kO(-7)U=TAvqy-+}6U*b^TARlPGeKY@lk2;prv<Y;nW&4sQwNhi+=sPCXwSrz!3{C6Kv3rx|L@b0c;nCT_jgxX6k?|47_%H5Oq`{B+u$d?ZE9@?cJ)Xch6eqteXUZ|c7q`fc=my_T)*To#bT73fKsZ)PTf0a$1(E(<CKpqXvEt96aivOJ!<bF#P@5J}_4;QcPHGn@)knF_KsDEOEQj}pp9u)c1sFKq8U<6lPMW(Wi59S}@R6@e*|VP0r#vYV}JAHK@C-Q=M2j&uq+H>_Dx_(uoD{a2=t6xu?I!39}<aU4NO1-;tmL?Y{MrA-Is<m>Qn9jL=(c<EDQ-qJ^>$fIjJlJdE&=f?Swwf7WmcP%U2cn3{-GMC2L<8_;dJtzO0@rN(9{EsXC84jW?K`dI~M?6{<TkI%msY$~ydxI<#_UAG8=m+I9KM~Y7Oj;dg9S}NBDV^4p?`L1cazz}JS%?lpFfw@Qm@f#wmD}fw53g6R+~=Kz{_NDaEDlU!4^WF>lD4p(rLD=wjlo6a7tlAM51<h(j5fL`;oHrlECz%liz871$(Rn9g#c3P*@7R`(ML~40Y9{%?}4n?z&k~Gifjeq-wW=;US{o!>l!AwWVlAZ8w*kuGw!OX)FHCd?Jnxl9UfSRq>HFTuEFQo1*k>Vhq0JY#@!rXB->#preMvdF!aaqLTP>o5bN`)PxEOUc)dSQq}wVotX%v_I4uw(#R<BIPZ{yGH4M$@780`qLN}noX8C@cD)?Bf=DBkM<?Amu|3Z)@K7(krz-C@613MANXn7bQ=~00$*bxDh7N2<cG#qE1-iw-VC1CSO%S;qefe3Qu;0F&Cs=4l_i$StNWha+3CR&rW#r5Umh_u)s$H~^x{eMPtY&D73wQK+@W)u$w+>}=yz)(%>%`DhnJV`F~ysI^SWUSJ5om5p4sKC5~J0@suJt9Qn7Z>#TxjGN@2>hx!t-%<ZKkxs~eLW(xYC=T!7&`1e%M5UUB&6yH%7XU_?jXNWfpBkFmu{7?eu)g1rS!NI-dTyW_FGM5lHz;{{n5scIdpG?IM6ul<1(D=ZYws@Dy@4Zq#(Up`wg;+b>IKK?7-30&hc$E@Bg8=5Wtk_`H_qjFGLIn@oFg{d}b@&@YsPZi2!SEw`)GfuK)Bk`9w(8Xwqo+4XdCLijJ^ptD!}X<n9?-Jfh#-@eYSpS}@=U<`{iQwUbIyTxcZdIfvfY;EwH4u%g_C1<Y9F@!2tTxBt$guI%Y^(I@bE3|8GvHiZU8!@F^(!s;ThP&(bJf*S2kF@oJYP0qbk7Un_mB<yY*yOVGm*3rL4@5P`bIF2b!B5eJD+L6D`cWy)&^tii8woQ-bs?>e@hj#}9o`8E$N7cP06T26U3hC-|jguikik(mJeA75>s(CL8FG}o6pnt%#&Iyd#z&MhUZsYLZz?+YoS!R|t9!*K`Y>JTlB426S1?E<_e9=!BDtNm1mlBV<+plcO6O#u@Gy{!?60t6=Zt38VYn|`W0{%~0^NDg&%)7~+%XIosn7eRDE}MM?yS^#>_Jl}4LD$Bkx*b%kV!<O(hGkmzotOjT6_eBi3he+KdvE?R7XbNoIhsD>p<{i4E>PGl?5O=(ff|*gV5I9qiYnSWl#aNj#_p<4gzRe&`_ni(XtuIL80~AMEI%V^O(b;=lamz!xLsoIb_jRuj*&Np`jmBR-qr`T!jb}CoJofqZZ|-+uH)7?sYmV)Pt<Rx29Va)V47hgis24BdJ(`*SGSNVa%6iJ`5FBJ+cc~tnb73s!9sJ-OJ0A`zKA3c;}WrK_F?i9i<rH&T7kKKs7}@v&DpDwE@A;}41Qzdd+W2#zA=c0gvY~4CjluUNku$=iXxSYC2N7bpw3w(k93E4*k<qfTkBrL!SyXJtP^2*^Nq4L$u#-Ol<;kF%WlG0yn=3Se2IUV$jSbSaaWPz39^;ugvn&+T=lsjh*Tw3iMT77l|~=`e7mV;S6Pxw)YlNm$)R8KUL0TD9hrn$dv0ox$vwB>BjqAHuef$b?GPi#C`qX45e(#BXAAWo^!Z>*>hC~=1dw5bylc{D*sboP+67ewhVSYSKf}n4m@FcoU7I?T9+`&ZqQ>9?Z$C_ym*`H-%8qMlSIqLH>x!zGsB7KCM$WG?Qw{`&2WeoVTywTK>K)qDFPs<C`Ps$*XV`)3ui)(xvrts3kLjR#pTL=W-l5LEyPHrU%IUQrj%e1le@UqudC65WK)~+-<gXc`Q=%<3LPB<3-tk^_<sQOfhgBxa(?z`GV3)N261Jy7=nWGIEEJP?nF-XWmjF)5hAp7_KC#2qNBIt_Br{!IA?5V)o^JVLq41IwCjLX(O2eK=RY)Hq?YV(5q1_wz5hQ<zQ3LhAN7I8t0*4GU=>J)NQ4`^KzXB3=ePoG7-j!(wfH)GQMIy}|D<fWfuW46CwSd&-zZmY|n<q)bgJ87A0IDBGP7P2@NTYN0uw*Gl=3!^at+sq!PvpL9%G-&PWd|{7HSmc-v5<<~JifYST0yhoZ!Qd>9FJ<-%4qcCK7xY@br3CLBwGO5_5c-=*eM#Sc-9Ptu43Dol}W5jG-%@dXA5X2F!J73)OI^^4fv}>qA%COeRqmcBKM{01cd^Pcd3#cB(M#=O<D)nvsZbG6MC`(vzJBV5DAw4*MSJ=xu?|B!JB-r-Zyea17-pGRMzGA{j^DZZnU?eWdPmJfJ@N^trJo8;(MflKhCkDH&86o7D78ig6_wyU!+TJ^bC5SGkEIm(*HT1IO>RB7UX-3h0v%;2yOe|O_zq^nR%>r0vt6k3?Ir<)<fI`;+{zZt<K6*yw)GhVwEa5wSPRuKmtvw;wJzfq!pi)K_ej*{t|EwJWnHlOLolUPNV3Un1d7xAQtn$4P|iAW8GYpx+QdL0AS=4i)tMR?L6J}2+ZWSmmzwkOzdE>3>NVjJ#-2mjv)<Y!qf`M=W?n{btS^}_Xdtaj3K^Ja*zy-tcZG@>ed}w$mWTN!&8>wF!aNNXAT5imnk(dhGH(62?3!f>{5P46(wE{6jf16AeVbwknzh0Vw)*o#lQ*QgX=F$lIT-KhU$dTL$c=xdXoQ56&)SC0#QW@Hwa|71LKMRXK9@Vfr7@j+e5^{&Zu6>@3aG03*=&DJw3ch9jAFOQ-Oi+GsA}e0oNSu0Q6fKMeaZ5IptKNQdR4n#e%C6di$&B%_RVUrXLRkzSQih5{ILSgc1AA;SSvWFCdTc5;Xe`$WDjz(|?c(b1yed?zrw1<?Y@?Hy}fUV6g^AC2vB<Tt>s-O7c5k;4+Rghl~MSO>n)aKYSE}@z?7i-z3(i(u$l;i%vYT2@l3GJt}rXn6U>|M1B^e`QoT;0Zs2kLhz7&bj+zlMp6Na6aWng&XQ#$tlf-FE#U5xE3)4T28|0D4H*DP=dGnwSY}#*kCi>hDAZE<D*IFoz<_G8c??@jsnUBcHp-37drGI~;c+pvbAX)~`N^dWuOWc6dBTE$H&9ylon{ix`#900*${&4Eycx>X|*{a=mduLzMuvC!$X4GMXh^wq7b3>ES{s{C`)890i6iFk`HYBP*#Gt`Y~{Rtt2A3nhXUigcrdjZobJ!9NXjVl~6@I@X+KDun4sDLz>ntdujxe<_Zz;Pq}3_O=1o-R+jqviZs?ljsW`*i{)~ImS^AYNZ{5Mv)YO|Ff#l@n2}3j=+c$L>>F~tq@fULIoi|IddUs$OQw3hmVY$aAR^~MsDYZ-1GZ$I*f>C+Xy_y0nn-5$XQ+|}2!x~=c1jbY;O#(7IDlq}f4)8YT=AlpgpbMWCgMfBnEpg{zu}UCzi>TYpQQ<ICmIv$xkHxzRKNCCF<*sY+8IP&g?j?tm~c(Y#|8w|&0U7ma!O~{^;XyZRxENXz&rwvqJ|%e#he;OCo{6(Lf?1M{7GdeosWagg(*cojnDGC^Vog4RMvPVUrMI2tHJQNmaCKz$7P!yanYQ+JPA?ftAoq&q`HDOI&Yig_Xn?dkbp|AV-)X~rEDhVS<urR{mk|6y_>41wq&P#Zq{#{YL6v&fXuhk;`n@4rpAC(I-eFfWaU(3H(b)V6F${3aM<t=^d}(~as?ehC+P{my;-yGHK?kfO6?_@mLFkS85TKTaQF*T9-&UTwgQz=3QHu<)h)S3XJ|-0mFn#^W(JPxT|FdQx+f~+wsbuT3CE8a$%N0T$Flp&J_rcB=w-#NYB2x+6LRsMG?RT?mMY1UNYEY)PC_4S`%heSGzmGY$f(3wGr(?3RCEKU&N&jfB?oo26`4Kp08&7CMBE7x#?!t$vMgo&;o&$)p5R+4y;~f2-=f`a=c%xqo5i9KCF*S*i(;~-q*nl!5~=Ai(AgO{My<XXxqtfesTNnX^-Eu5Y|rf{)T5Aeo(Q}q&bD75vfu#)mw;9t&ewF0q!h`aL`{Q}8sQ9M6aX@Lq_5E+k~Qb23?VrNF@^DHB1O$@%82yVZc&ZJWZkSfM31{6H}Kg#IDUbVIN;0b6x7q~!$<xPixF9xaH-T+SbP9HKHSmRsY%O8!8gS)x_$67;K%PBpE9TM;eP}sPJ~quXj}Dq)~fG)wPAr0_xrOV<gnR2_1N-yheRrgO@dRAjy=%tR+W$0cr8OKa=F4RwPMUXiUi3LL=iFwiU8?0QE8gKy`G)6C*Xyz>X;qGe$cG!S}%~NAks8IieR&6r~lHvotq3&qqYtO!+7t>zdE^A#HEyKiclDYsZ<nU@0^wS`c}!mN1K1(pyB0r1UI{zB_QFGHSV~Kg(`(&$p=ZXk^p=J*-Tw)N)NYg?b#^ypt^_^#i4Xt<-U+=bAdEX%b~x8<{^Upz{0)D?~2@=`2^po(bZWHUg<m=3*wLe&{%!f761b~6=7WD97Cl#567t+(!r<3S#Xoa>|H~d2;k54IpI6dTjQ;v1Y_s`*Ojk4Lg)m{4k#E}yo4DfO&y}DAnIIwMx}iGwGx!+mLeihurZwv{YA3&u{N+0VhhJx+l3fjut!Di)A5S_(j29`C+-d_&T8k)BF3|?eQOQL0`+ful5nxj!TNE{bhx~aPBpSq=4kQ3;VRIPy$fIjlZ99|tXTjwqvEB`UeXgP@sN=(`qUrSg96McSZ%`p<OBv$h@1G9O8X~IpL$`V2E8WPQ0pEJRPafYa}pw)ymuo@2scVS=o&&wp7s@?CMB3oKgNGAKryd9<OM`yhL-_ip;;3+=KfPNsjnHu#U>2W`Y)ocppZbTKB9H4=RQOuhVWpS9{L_`_7MM3cv1B&Xh$H22M&#xfPkYYay+fM?@t-Td@$dz$O1Qm;pFRu5^6R5=U^P^+d^!yr-e{>u?Lhy5?3~b`=~;wx8ZMV869`QY{7A=24SM`6o}CT^tq4VE65p(496Fry+~ygTsS2o+Rd+jfs>tYpm7QGCnrB`oT4c)U+0xwj+|bb%16|w<_YeYW5DU4AHx`bT3$`gaylin(a{RHXX2=?h4|6W;p7q$%Y8&I{1;zA;E8=c-7U7M`kAE%U*S`f%g84wtXJ49JafQg#GD{SPkaWRKtwy>gu2k%=yFW@>EWeMn;JMx$+u~J#8%WbjiE}Txb+OipyFwVij@Py<EAvbl8~KBcuH>cpuLr&A=?{#aIO#yx{WEJKt;f=D2M&OEKZDAH-LA*<IhYW(78SS4xmEs@*oQcs{mvCf}r8WPHfL<+yb&5mAHkk=I#;7CL%+_2N=aIb59HlkWY#j_5uUxN3cI9(yZ?qT+n8cIdR3jTm%nebn<fD*wZ5PMY@96yNWc93pNQAU$7;^CvPqE%dl{sl8=7ulazyEzG<|Ld3__gxe{f{SVAZ+`GNv?aMab=RS&59BS2JIE)_&k`(KEK?ni*cqiH7Z6$aisK&%MO5s)3%1NuPkGl{JRYR#$hc3i|DatorQRZ?9GN#y$p7u@-K&FKFCD_te0(qeGcU6X0qL4Qu)PW*@7qu{rB1T=d?N&nK?;U7A(CP{^4HS>YaC4`Awy~$3r+EY{9m1|WH%k6~mQn(bMh@+DAI22GptuqsH<iM70Wu*JL6=ka)ThmjUMrZH{X9n3Gon|MCuADK1qd|y8GN11q;G6j1@JcyQ{^-Qk5ezgoouc169)Oq%9B$TE7NdS85hccBr<=Y%u0FN*Tgx_k<*{N+T@4b#b*<`4mK`w+D~%SZ{y0n=eA&O5=kx#p;gh|a(Vi|w7XfjDa{I7?mOHjuyHmhuPUMT8Cp2`(%C+4U7szVH9wECS;1ALRu2Q2}{Ri<C=-P697Tkcaa2!p_ptn5iweOb~>eTk_7O%Gjl~>{;A}f>%H7D^H(D*fu|26BL6pz!0T5)NdUdy}|4+BUF(3&_m*IC3eO(Dq`RgMOq;#Q$E<eB_JTKE}R0m`8Z!+9?zQD7B%<)biU%tgj@aavQrG+E+8k+C!9x4!hgP1i7@^4MmG;omRY$GNH0R_j^!PaC%1YlKW)Bi7O?2x;-kiVf1vBUcxIS!W*HF$@`oYRx@eo<(A!JG^q?>`RGVq;vhl^68>42U)31YZ+Bc-wD8$dz4AVAv!gvuz{$d?Fh{dJ~AktYZ~WX*EkI3h5O`X$eX6cvPT}2-JyadIAbsr-LM}mXZFw84^j)}+dW<qM_*FmDRi_;;N(>=C~qK0a?BI)4t@!aa_G7J6z&O<CLNy4$L$$>`MU<$(PcpSfJP;c1OWt4AoNcU*^Z6PPBBHp6411_N0kRnAd>&`l#4PEs)JLgbAORwdaR4q77In}8D#p^Dc7)zW<SGu@4$1ENXow~K<d;R{3&_3BB6T@wQ4*t<EO37J<*`B85Cq$4`8UPu;ks+j*)K%peR^hkx)e&c4B!Cuq%qus&B5ZL5T>INTdSq6b5z_As3C*iJwB5Fx{%x?#RTHL=<F0Ct%s3^<2b{+ME$XMF4SuY6+2zKvh3F0#>Bm`WfjOlIE>*r9zcqaD_C6_A$ur!eu3ofa3<6#b-TR%R5t?Z7a%+I7eKuhGoTQr=**zHX|ebwA^Z|^jKr*bixZEI8+==FeTN!Wv#iCSLf8Alh?-JPf&F-TL|>wIWd<A&u`%_g2rp<GplrFoVY{mSxg495a36Gx{zA%d}R^~wX5><%roJ?rT;G{KmQe!`)ria`68SBd7>gnC1}O$N_nRxZ|0oJ?=1JUJ2`<eAhMDjK_B}GLHr`7Ng~}qDyykcvnMOJuUENG=V<5V5L4s!9kc%|oY_l#y?<h>u3#6%=arnPOTvBmR+e809`cEjYy*nAPfkL|uI%ddh)>K5`YjWcwow@*vsZ(_cBwiW4^pXEH;pVmu<mqmkc)3US%h@=Sx4h>#@rX!#iYrj;ah#`<u@u(xLE?u9?VG;PBWr)I_wMBYoCSc_S8vDIv*g?@M={!_^Bd3)eTJWvOIz1S~BiHwF72j5x>k7?ylf;vu01tp<`7Vd9Awdn(A;pdn2H!Yy~~rZB^7R;hd`|H9>{xNWJx!x1J3<Su=~}J+-Qjlh=7p<LvSXiRAT^BP|)8+-R92gV!tKfP#m=9^`yy?gySH!Q}0!h`ohe+Z68;Sfm{x)J7_#%@zf^7@#uM3)it;7&hlyha*OT9i|hMebF#m_%QI7w%04OQ?9mqi&O*<+K5P~O<v>QV|7|_OLfxpyL~<)J*qbtD6}0Yv8Rr9crIV3Cd5v%GVP;wlK0j#KCi_fPa*?VfMXK~j(y7Y2-NO<^x4lI+pzGFUVcMej6nF%TO;5Hq-Tfc%AyaIwSb*dR-`w3szovnt0Tj#AhQq)+)+CG@yfS2!N}$@!>_NDdP(Y|0>xHq-5u_<S92iG=|=Cgffpk_6RT(?;dQMUrrW)rr8>C5wa1!5(Pnz9DjsM<y_HG(qdhS|FC^C+mm|tSJZ7vc0~>84bQg;H>*P7bzNVE8zM4YM(okPOZ04Q0Ar8WK^nXuofWWG~89%i<D&@*=E^|grSrJ1o&}4XP8UQ~O;$uwk0}f~h-g4Y1zpsXSE7^?+I~t@j+h?`hYanRO>(e#Q_;U%a%FPuo9yORmSa&X(KxCO|CXG%4Bhtwl45U$^1^^-_PnNhzKbr5rt&mF6k&Ya+5(BE+kSIpbkZ9WgUzx=5%N~+_piZKHAU}Zi78>H)BNCCA6b3ANM6;QAC7?A>gG&PfUR#9E-p^Ut-MurSt&>QY)EhI%)kcu}3w;8U0$&235d#pgVWiXPHXiJ{whsxm@!41)0*+=Y-~$II!{#*-f?>AIhZ9?7laV7G2dm`X5lu%opG*nH+z1|yN4xmz{u6}6GOPogCO9-SXqOA5aU>qWJe|gAvg*PtI&`iQOyuf3WN2O1eKInHM8go_bTEzkkbz;}gN6Ycq6-WYnhmJR=s0ppuoIZiNC&z^P>76}a2jUh(nK^LuB^*0j~H<W6VX62-Dkt;py4<us?|UurJJjx5y4104(Bm~0m4pnFw6!JXZhO-ch`oZz(^^dqcQo2p%LLIkrk!T8BmB97ZL2Rh%PRqC|a`<y_1exZTj{c!CiX%h=OR!?kL4s)k^scR&J6ECf)I5`Ud~EUDl59y%O@p`AwO#c9m}ZN=j@MtUIK%aWo(El*bpsoMfN3Fee_(T-P)&ThhJ`*lXp#Pq)%LM%kA3JFYIfPXCt`-wMa-J!hS=!l7_i%Dry>A8-ApeB1khPs-O?`~JH~zf%Km1qb)r#~%--G+Q|Bn39}4-T71w(PUtK)~icduVsaRG{W*5XY=|dLKH#;Qd0Wu{Oj+MN_wYkYUzEn)@r*k-1_7HInsf3O38@vRx4j>+=kz+oD=-%+eBLT>68rQ#g5~2%E6^iMUe&a{Xt4~r&d-VTz3ef`*&A5@dNhVPOp=8l`kg=XVFnp&^OMgB6{FwTl}FoFhG3p1V#3goqghpIOl|W3pEFHxq+ipde7<A=g|v8mVP^xKIhxU*!EXV=gW>Yb6`XTL>iF+QAZR-BPi{%XZ@x>vUR1XN<mv`<G#~Q%j1)7AJ*2PN6<#XL4O$6jbSGw49gx2B-)4crmfZ5w~p`oNq(UQPRQ^;3-ljPiRrwS+j}=IBSJ*8>y_8mNvl1f<;3;v%NuRA-nvVPzt(@ztG}hyit_XJ?v=Bn&fpa5DX&8(91e!0$G83yPx;o!Yub*b^)%j&GTM0(^7xLzt!ZT%oq(>NGemH@j@`6U5)lw_;D{oO5SI}a5s7GHiVxn85#%lSL8e9~FtE&r5Cr0)$9-%Ob!ygJfe}xT-ir;662iixZ(xBKi;IbY?*+r7#m~!2jK9-b7SH4X#DgEa5+dVBZ`7l!EW<MRK8X8Y#AVpgNSS4EusR&--aloQp++WYY;)lw#iQ`YDy#Yw?C416oDq!IMpC?133x%rCDIUK@Gy{|f_gAPQ%rdOpgN#@t`Znxbb2w&`qhG*oH^K={CY{rohVIdMVDX#B>*`uKp5`?D_AS3qQZb7M$b_1fsoJkx;;dYgYyrM@U=jukIyR>$b%uErqg}FOh&{opo4}52oeM~3?*Bf8eam2I*9Nf!b3$xQ$m2);8e~?9_+G-VEtI4K3V1Sp*)!<>-b2N2V?_M@oDKIP5O{hmoi%H@#mG1Q#n7zhp;7<ZQq0a2x1H+ZKq#JB5<5oVt-gC#uY+)y;d_y(}-x_e!bWut|GM54)9UFey|^`(pLA)traGf-2a=LHzqm1=M^JiWIqKb6Y0VWAKfkeI@~~zia8_4K34~50VxbL06Wwj!m*%002n!NS|kJ$wYE`t=x8?C2-YK-ji^U58Ui9sr$HOAK%$Yr0*3^h#@TqZ9qr=*T{VheCRav8%Q7-DNNBnc4T&bZG(voX0@E}j1&CY*bee|)4(J%bqjeG7^(nbfyw43}9>5{?brtlezJhIaUHw{t)#t)T<pKJ%$BMTTDQS%E3AS4wr}g<4&ums`CF~ntmesdtwdRfOmRlG0tk_|t)pmUA5WO-=Yp=&ht!-N6w7LfyW?e+@KfR8zkH+|S>%1<c=d`tA4e=scL|bXvgpK}BE$h<VxA^ZGD18bkjdga{bytBpn?Qjg!Z=D}983`crRv{_dfRB%?7F~YiD~#gqLS<pENSZ{C6Io}>)f5QbkP#GwM}alg0LywUfL0u5RKAML%MiTei}J<YxKv~!LAGSqhxsHmzzF>l7-8$Gu-u;-$JsrYspm83Bn1X1S^jRDW)z5MKy+#;^;Yo4m)Udk15Jn<pd?J@zpq&TuGaz(s~lrCYDa>TvaA2lfcnJtK~A<l=CHN69q{e8SKJP_pZuS_GF8vqpgi0wLlL~gmqGm)H<|iDw3zQtf_42u5+bYX`-%%S9L9EbsdFbS>0COVr7d(bzNt{%#tRlvdmnOVoN$*-xRIgsaxgDC2dlLs~RWCCK?R&#1i$S>2XwKkERlbr6Zn5u`iQ`Z90>tDm&>6elV1)3iYEndX>Emccbi?>QIdE&MZk=M_bl5%1cipJ&L0U*O8eJ+9XkrN|a_TD&|S@3hLD}6MZdnx*wD>-5GKo>@1NUd9X39M2vSjzS8ZC6Vn>+#qSkkO7Z+Vuj6)qD(k(HI>y!GS9gmVE1mQ5k>hk5jq{@mi%P8qzmU`AWy*P_Q;Qkr1+BEo4f8VbheBJ^)>0YW(z?oMTBa%K!{V~VwU$E~yt2rLWd)se!<?lTMU_N(WUBiV&UV<8EH?(k(muMQkwV_S3fkwe%O~lc#fIFL)fvpT7jc)(grC^k)Y6kXo8Hi$#3)a;Otw_eiVGvXMWR5m^wZ9^U#pXR;RtzOuP|+UZN2WkbvVZAPBr@0=MW-37+{gHaRG6$!Fq8ct85oaY!@yx*ReO~y*;(Wt|%Uv<VCiE8CFzKo8rL~IcvOAoj~PQoeeoM6*b&j)UE8jD2o5tTq?YES6p{z*iW~lobW{X1h0Ib@^aTBxgi<c@3yH0TT1Et%GbWv@*1Rq*e&W(OPa3qD7~;-EYzA+{D14(9)y|7lBPApX<0?uj3F8y@pOv?TRd{!UXyqmCuQj($1N1|<qy(YlDmW|@qivtnmilGb8X*g-I7<9MKN=g_?{6z_7WeF1}i84zzK#%r;sU9NEMZ$Qm^$9{LhqxdBn;iGeHt>PS!+8{*knWvff^$HCl>gl=0dbU0y1wyz<}TNZoIHQ-_sj>LYg{tPuTNBbtEAiANEHAW*j8>TXqwv%qJ`8@Ynj)?Bw~oup~<y{Kb%XC#BNY0GD;I>FdelJKydahFHZSqL|zmTf3C1yZ0(6;#9O4CmwoXZvhGOc@y-jFVE#!(iOsAH}j~l{AM)pHN!-KS}yU&zq=&<&=IQ_9&F-AAiePwn#aF#@bHPddVXz`7^EhE@jZO{N&+WUlY}`(x0kR{nDy{K+vgMEz1Xb1@cH%#j2`fNU{Atl$u((^B$IPJD-L@=_AS+*7j}^>}5sutRAe_CF&1O5`-KwmaFBJ)SY3~9X6tFsD#+~v6=w@0)s#R7#=2+$iv}aG#VyR9O(!2VMx;pP$krGEf}eIjA9vR6hWW>0Sw4MfB*m@U?6^S=iLtG67GbJE5<K;^jT)sA`!e|4P?}-&dorNX8L|p0l_#4$6n5;Pe-9f>5ySYnj5K0*C9?V!jxL^6dhQ?j;Z3PvSPZTpd)t4j+=qCMmgk$j`WY$5uBx~8KmmRucQo^YFO{pbK(Tqm}HoPhYaq(O?@Yyj!W;x0>*P%DbAE3FrkLCdtj-$g=d4S!6I8<91>|qF1M|<;5$?Cc!*?fYBI?qaA{HcgGs}6ZWB|tyTTsh9=!2Y<_adC9%qbLM4yTxECkG1?Udj$C$(#i#?)DYm2z62+>`)<1~@b)(G3}Xez4kpPj?TZPRNdxx0g$TBMI)pc|&NrM4)H-wbZ#eP9qNUv^N9Dkql*Xb$~2MtG0DxaBIN^_2QEN33?n*ZpiYd>jLP~a_?!=2|_WZF&W>0;?fz3C-QY2l(|yTkMW*BN!IYm;xtcKKc_fXV}a<KwE3b;N1GtpzOoe$8F$x%BN3DV(<1~9RE?4&k^K+o+>qT(b>}rIO(Lj&$>6c4Y*<9wro*|7sWoyfm9Sg3p)ttx;7#_4Rle$Oe}rS@jt17Yxc@SUL^RQ9IZ}|v2sf1PDMf}_dYM$b0QVw{0ZfcGHj*}ChZBqiaF~Q3-3{Ol(S9)5fNu~)#W|nQCD8!B|70-wSzP^e&viZqg>YygGYye-rzKmVeM&XygS(sU;PnRd2V1Y0s6#2~${y%-lXqtf1d)<jl##BI15?YLy)et<qwBWRHfnOJGma%yOeF?Tp8}W-ncq;f)z~kY6sb>?$xy*fj953SgJj=BDc4$!D)n_&xo-T*JLGNW-~BMlwh1{;ZyijDxWl0t9l<a+-uokUks<rFYElZHQYWT_9AR6v+%cPaf7Jt)&m;h-EJ<^0LMEDHE!jWtASZwJXS5xbI_HzTrhU!AxSX<$VMj}hST_n*UBI667@9;>E~)mn$RIG)INe{}Uf~Boa3;lh(I7ZqBJh;T5Gx%g`{Bu{QU}g{@Tb!x2hI_3;UJ%J;2aWM<%D>@i?=%JpQQA!(2W!NgSB_{D!+GTR<oW5*M#O!q-ZCq*tp9(OYt61D*9nipsk(OCuwgl7>V^tcJw`vW~*kKe;)k!hKKOiBcKVc3q(nT;^gGn5Ms>?mP)e%S(c2Bjn6RcU)+PU0Bo^qT?@T79HJ3*?7S5*jM;}scs;FGBdKg<Ec^#=8-Fy`eIEfvU#@b3;drZ*VN=8H-*BHex<?pW0C+QvqE|%38fKfx68U(=?!>EG5iI^0fQ4~?`77R(P})chklTryEtXTzKH@`xaMa_=$?+E7^^%EEN-W-?0cR{zEZL7R2wrDvB@a``_<*o&`sVYu4m{=ZTanmTwSnVRT~Sjcha_F#t-WrR&N13B-%91O?mzP6lasJa6KHmODIw{1S-ZwHGlMeEGU>DuTQ4Ys)GxykD5-NY(mtMw@72H>FwN9`NOlkI)cdE+cLE*QK6Xk;_`*%XC0J9lG1zaEbuxgQ`zk&#38|yk=Ey_SHR9-?Y}zV^ts|7PV-@G&VtDM1#4zwLJiz4|o$e*W#uDmDXnJX9NTVz4@~$N9tH?Pf%dY>$7V5PqLZ4y!gONG0)=F?`=x4wa4L~IJNRD~g-lD`CK%zbdg;KfF<Yg_%eW`a!UImATUga_rr2%`}*s;ekHe{+@ox$Q)4iP>Z(k}_}G$LJm9g?^bwEm!GGuDwKI`5*~u3Q3yR{dy(j~DDu8(Jf;-EBt6p+`1W0GOQ|uNioEWMHr=oXI$*p21aSrQi80{C+PcOUg?QG?IP^jv8B!35AGvO7NNG1OnQE!eh&62S3uXZa0DyY1Kh5U|Un{kNmZ#z{MszZ08DOLK$9qX()ozcF3}PVR9@=X66JD-X3><48DsIyg)|J1vM;-H48gzH(NR)JPhu}g!=<F;gjw5CW&nT#k;DTSGM%$+W8Ho1Aoe-ts_WJxF(a{CCy}sD1?jg@^BEl)hJ8^%6>3WuBWd{jcP5j{67?-hyc45xJ$oPMKk*CF8eAETcd5s$G~>l!9I>Wa29=-oA)Y3sEAO0%tI0=vd9M@{jtf#1N+$J(k^vgwZImmA@kc3rhh>2pO=FaJHbr7J3P$@M#^oZ!QsE2E{dw(pG${J$5?KQN|UEwCic&GfOctl96x0uQ99MT{w?*r>svZwE3d+Vhy4T3a*~gFa>9PT$yeGri(Az$#nzzwFL;+ty;d<@B(9-JCPUjj6~vo(LAw2RkSV>LMAW$<-K<tr4=UoEE^%C>C{-UQPdn(xqzd9&b$0%sO#0+Olg6aTmh=pt294zwJRCC{?<xyMkm7o7xkL?@f@?|+R~D0N5fN_%q2zjtB2?rQl54p{J3P9qe_IW;Og3Kno?R*^4LVZ<;!9#xOgi$enR50CZY9X7_cHYko6)i^vm!+T$hty%_;l_+&yf*SFKG@t)>UJJHmud#Dnb3Q5jui1C-^9;<$MxzQemVoU$jvw?OPVoVS}6ZY-4*Ht2;V2-2rGeZoHw*AeD=h@dTWT=F3cZrka3FaW?3!3xB0d@Rv@e1Rx5*mkU0eCh=+Y7Q_~o40UH1h>}<h5>2IC!w#)6N$V(T?7?4{>uk<v!=<*t3H1Tsz`Rl3ovO=or2K*Z=_>$du#RUq?n2wn%Hz^djX`>Blh44nTpofD_4v2Cf7kbKEpC0!n2Ruj%Wn$$90>lwuVTm8eMH8aA!}miO;zLYH$ue^7=X+AOe10L3(J||nh-?M?Bl`xW?6W$#WETOKCg<UYUzXtvg;Qx@#jH5gV*8;s)P!ftF3s{sd90z*E{YtL2XReZ)k4}y(hv;BFwiN6iel3Uc{|f6_bfRgl@^U`MVpa^q31306wuxHb?;?L@(LMPGsO4llQ^MvHZO#fv^rg*I4LwURjMRnoSDI@WW5PY+nmJi|NR^WPeQbJ-5Os{Y@rw-LuL;AtC<IQU_<EBv<5ptFF)-R)otPV(>sw<k?DOGGR$KnB#6J9m8Y^qfP|?)Y7T$93_0`N9p7RD_U=g0Ee9B^Ee-gIR6eo9PAW!R=P^9!v|#Ay@i<+r-)^1@~9Qla~)N>@a{4HUhO)fb_(4pmEOc}_`3oFt(m4&8dm`1@Sj}Z0n^(QJcJG-{vC1!)6-{FK4oE<P|j}M!mmWde<SZP%NRPU^P~BYX5`d|>7XS5Hnqe8cC`okpk7S<Y-@D0rLCyhmYgQysL{~@=?X!X*d9l<h3u1;h)Id+!)<xpLM%W-Sn+83K3DRITO+y-J!r)pKSXI*1gVM)!HhJ-BYLAlDOx7=??ts%+wpMS)ckJ`%c?MPqOH*~aJ+<OY`n-4C=IT$(r(8p-uyr(@-T@&P->F$t_Ky>355x(pvwE+{3^6N1Tutp!ZP^&7S@#}v^I9Ll=I_~!{5?Wrm*n@hzbo+9#BygM<>hmbWU$Kq!MbskUe*A!;QZ=^S=OfouO4=Cpl?8SZXwwYyiK{?+1h9%q+6^ipMc?AwSFPoxpQTfu15sjBg#s{PmL0*+y@FOy8K<L(wx(Wfj8N{@(zRQmXodY~8U8*$Jbg^~5`zBlS5Q93t@eA4M?Lz*-B{XVondd|J-Z@9L7I%tuUpdNK~KdDu2W!CAP@!R1(N@a3ut24q3bp+31Ozy>4OISXHO95dtY)Y#JxN5HG{L|b21RDWX@oRVP^ZqAfRLwt`%e%S2IgMqopEeV}&fdqGxzTt(x|3bK%vckPH7wv1Q`m5iqnNHal)Va&~v5CbFYd*}Y@!SRog~Uq^tubAQJIGlz+b^A%wWc}^z2VmynDuhwOJKW$_vCKmC<@wCz3rW{Wz8zO$37y;l~RwB6HXJgw^8~P%Qn`!jK8*#_6b~l{m2JdKNlC}NdV`f#*#~+i+-zotg~Z1*V8>=AEn14(d5@zjID$N`Jm~H-@Irrq|;PMgzZ2Au^zOKUUm>WC9`7}v(4bd*3>~}Uye!!lBk8U8OQC^!HJTsr$D<qGA6%T2C@)d6+C94U8O27ubGy>8E*P-2z5hla!R}};$~GPM7Zk=`M#H!j-)V_-*E?_K6xS@NQ}OP+CuL{T~R5`0^-0ty8+-{NcNTOYWvdE<;I{wk7OqOTmMgO4RQ@)lddd#US7lb$ulLX_L5FynM+MtrbJb-I0hJfm{IS7WbmfGt;~hi*`w-ezGVtyc?Wgg%CKWf(Q=}2582%B*@rtrhIrw{cSV={rJLvfVkZ%=4h@!4eIoQ6ga1f?QlRmxLz^cA$(28V{I^qyIed>aD;=%#7q~;=WT}uW#;+zs#`s%WJ04_Gmptq6w=Oaxo@!$0EoN^En85pnMEya7en{JeTYtQ$7It`jdDW#t8C){O+K~Zy5pd+Hm=Q_!xFcr<#|XD7unurt^5RPR6nt`}Zp-QnF7)In3@Uy$E`oTSKzHaAm>Ur)be<68%ORJJ%g32=T=Q_!A^1;bFwl`5z})h3Tw8;{flq&o{P$56egs25{vJ@k;46T*6q*B_a$9Bd3oz+mi?Os^rSL6*6GH%mjGq`Y01$zfPl<5YyP4i0ttdf+D6fd9APb-ig0q$u99Kp)e;0(SGH7xlZ93hH<S2lRKn~`poUS>rVL!CYYik|5-<dAEP`I5LeaV*A{{27y*m>L7+Y0t;6wYG31xLm1l*`cRxCX7;2&l^jn6Bb32{hBUR2wP9nqT;jEPA3b2N$?wAVWENd8sehPc$_AK>7d6JeVH?MB>)J3XAHnnwPhJ!cM5sId~%gbvq(1gc|x#y)Apby(3Us${owmHRU<{g<Ii$FwtvZ_{p>$g`j0xbaIOQk{0KZ3v2Bht^GVQKS@?v+e-)1F@`2WP|G{4Qt+Y~hYh|}9Qzvfz*ev|lnPXXH$j@UH@>{CFzoYUvrfCQv28(Jo??MOl1QiJN#BCF`KIlYRRa-?G0O3u+ZeuP?)Bp!(+E&G!_ycCCVBz*7y2;{^GZ<KDP?OgfF4H%Rjq@{QkeN=G+u`cgtfYKrE$*XhBl}wh0~gwQN5-K)G1KAsh-U<-=lG|UE8n)Jq6HaTqoR#ut%wjTG-KM?Rr!j%^rAx4lsx<RfD>@Eno>Ldd`acll4)r56l|vChsNpj40rB6=um1bdQ#y+QC&ZXqc6h2f70Hw&EZl7LxwemCsn;?W4za;|K&gd$`y7f65ffq}Najl?ivOF%#n`e&n@LX!YW9$L|Ps+L1;!>`<vCz@J2GI7T1zt^p(K22H(l$nVlL8c0p+H62SM`LV~zwVY1B0V+VE@+xj>E1m6f<m8#8nN6pTh4O!R?sIbWOsf*>us(L(Bp3j9#7tw^deS7`W%AQ0>s8}l1yd%ARiMKblimEPTEQ_UaMVeGW2j9=dX0rSl?sN6E!mK)4~VyiAj#8U5E5U7+mRaT(rk<f{A&U}?O1Uh5S`CXQnQXNyvhJ9yZ_cZf&H<KPe{<DzDc0|OhBa4Llt6J1wT3E!Q8L}(06p8JHhxqrZj*Mu{*5rYQzCQJaVeYw}qu?&>vIlmWKVq>kwb4{lCQ(NS2U2BRMDsn+2p!B12bgYK5S_4d;;L;1Z@gi4U6SV0$M(bDTV_Z{X`J+%j)*w-goF=`xp5QY31W4fQBOZ4p(C0-lZ1PpWwW2i%MN2Vj<APhKG{WBTz5j}73(lY$3kF>!X+Lk)wsU$(VbkteZ#Gs8e{GBDrsLzoOQ%obd`hV-nwx!UqqLBu3m7ya!mV!yUsudjy3Xejcz%<b@b-XCG$4;PydU*=^cf17K0v1G5z1+=vFXj(z;01Qh^{Kd%AS38XVUPs1Ia;M3X5J<TSxQi9g)crkKVcHGZ3(pO8st9CJ4J?XsB9~>Jx+onzOZgwK#a9PSc(q7vzpF{TBh@?3HjFi!4{8`XJmIpIW|n*sNCdFOgvw<&CGZoap)0~H1%qcQxkWPi$ydQY@Bp+CTW}mXjKdH>=@eG^RT{Fccd%Cq_9*_IPcbckXuWiCq@je@c_J+>3`P82B};z|5p={Rt|`yQ5PRD1<rzf{tayvqrVPg-*xAFRvZfxyvcycKku&zy7m)>c)CNhsQSP)ScN2sgC+S1vSe%6#!(Xc|!+72H7A~_)!g%fVPvvy~8NTj=Wa@GjBhO$Av=E%Z)2%b1>kJ?0()e8iXMT9+)fem{4{>5sngJ?FTAY+y(KHL8zO}*nsRgigcr1%ZQkenWIL2D$A;%%C>m-ng<$C_TkA>%9%jIhHJ<Qox2#NCyh4lo-7DbIOLbKpA`1r7y0Z*c0qereY)i4uG(P_HGLC|wpPDs^U%EtV1SSu999)AT_q{=sIZtK@5`UXc|!7ZMxpj#DDi2G|v#5ZR$FlAM$1LBH{#^l9AM@hVsTa~j}!0gPxEA%oa_WDa8Nt++9(Z|Lpyy3D^P1fri8D|VGU^HM291`&Y9)gno(>s&U{k)g7&gPVyPdJe}s)0c0KhY>2;S>LJWi)dV6#grOhBEV@7_}pFNTbNZMnT)52*AzOe@_U+QscU278w)E1yN{X@x!&JczSuK2IaK-8EQincX$)U=Hnb=oJ>RfzKG2*<>_#W3Nb4KiE8C|L+*2BOtU`JXqwo8M$<a~K8+87Y>On@Vu;@XKwZ&YQyrrkOw+uPX__jEu#z3Zx5uVSc4|v4dxA<y$LSKBCr}es|ChJ6P3N*fqq6R;b^RK7=QJnPh)nz?w&smLf<eNr&3kI$@rmJR3~r8Pv4Bp>bG$%w*hpFC%cHMvo$^Fy8RLO~sg>9+Ai$rzDGbWHZR^2Y#5{|cI6jM7TsjuG7<+=g5HgaBK5a88-Tt&Jc)n)_ui}DLmnT%*5vCAd(vIS|pRyB<l7(bbIMDa1H&OCk6Tm652h4YOkD%)*S0SDe@8R<}6N0u%I47js@JPX)t$7wH@&9h3sF7>nl5YGB5SiN8fx=E*$Rm3Mwj6f`mk=ajm4htSpjE)EYJ{~9_|n!xzrgU!HWU3`4CGn~r!QDsiGhUtQOeeCX&Rb23}(QTOi$L{teS##E5;!hhzsx9xJXL40o?{N!qGZ{<h&#&Zx8&qdyRHBN^%L`>T1xTr6$!kLd)ssja4Z^D+@Z1NrxTU;$<bd463}W6?9ph-am7pHL2usHDz6+iS_0U%sqd&*sh7&D(uu5%ePoJY)o&c^PFiYdbr*wEGL?*VT3eUBt3}96(mf%URj#o^!Bj0^E_%SjhCkR6nUWvy#%yNB-R#P@(zIgW90<o#J|Fzmrx1zEZRwe4U_FUYVNz3f&pjXah>V<{lXuIU=l1(xZE1wrx*lS{cD8hcJ=bPS+^i{A9Khg1ltKT&oggxVYR2*vf5<+;2F$Z@>GI0zx4D4V7@eZ{O8!ymbp$cL{gKcIItns>|@5(A*sd86bWM7{EF4wHjd}>UT#nas1ZOD6{h2Y&8NQ^e$Z>=_9ila>-lUrggtL>yI3jYKGo6=d&e%X=0Z1FBQQ-!awH8o=|1?D=X0odJ64RaA~)kqB3N}-Ev%*sZ3eD$jIArTK`oD&H#-L0ZnN6wz|FoLH~#F=nE7`!(%gyPVzh!Sy3-l{F_^)H=x{fbv&|-(572{!L#_xeuJBn@1Au81xqh2F+LyKck5QIE4on&Q8F|L2bXXYbwg19|m-=4~eFJ;(SE+M0ZXmoaFtl-#XO9x1KFz!Kf?ns=BUz+&cco+3E0v-^SP2=i^sFojqN_Z!D8HKlQ&CpZkr7%{QmD(2IIqiy7Qk9mP_QB`?{TcPff?ZfBr5o+6^oK|FJ{QrRNz?UqQG`8DmC_!Lr7yA)}vls%d2J$jRub%;QRo-L#nq!Ujb6x4QuV_`x;wkqoV@n|6V&~hKfCMHEvgrsU$i^%q0X`gyy3o*mWD~Ts}TkqTN<W>^TT3AO&cuL{K{cEKO0*a&|DfgW=J8t;e9zNx)HvTIV%Xl=kIgcWqb9=_Ge*H%!ca*S@RMcG|Z-D2V6s1y+7owTt8mY?FC^s;HSgZf^F;Zx~B<;soJm@R7ITYy<S8*aCW1C$^H{l*D83pULA)f4xRz<>5GgJSMji?(EubnS>*{lWLK+ArA5c=h1whuK9X)J?9}4)}d+hXq^QC70<3dmsHtg{}cRvdnR&l?z5<D00_6<EJ<fsXx^GU1ff}Wp5}!nmZM&7*~-L_N@lDU5|oU@xlJAKbhiV|P^XH}s(54eIiX?a-KYx!?0~G&;mI*_oOphdh==3z#0TY1)t9h7;)8+^J_t8TC!TR?OyaTMUTHJxJc5NH?sRP+IKM^|+Y9e&Vx|ii@7&d{jviUE-s3hHtKjhZu5rT|c)0RR5zsF%6^wGRO0zUA#u`z-HD}%Q7lD}L?pQ4)C5L=zmR{-Nl~q@;kQ<}Z=4O1~@3ydil8Rf|&D9<)<lqCl_W28Tsq95cB%@oAWuO<gYA^lr1@=>|Aw4yjxH?=WyjwrX7M$DjuFZ>*>b5BPt7>g^&P^<mUicF8;?*Th>lg@eSxJfIN1P$FKrFrxe<8yg-^1Uh)>z63D}Yu%ZcFX=|7h)tG{ZGjAQevp$smZV8DyxcwEftT7reKsBT0Abcezr+qSIReHw9A|H_X%TFqZv(qiVsFhY#ui*NRW(`BMuA0l$zt-rnq{H=c~Sg4&1^Rdy}$+3ZySqe0SZ>P)8^Rfja;srv5P)W?>qeD{X}(zRIOP03w5e(zs4O6N$IsZiA@I#GshFD}%{k*be{S@?|UvJe-}Bm9?)?kEm^0$jsAXw%#ca!aDUnXVvc{#5GGng!Yj+6rVG87#5Tn7FJ?o>fHxk_b<5Zsf}j-|U<*h##^E@p%56%gQbriqfbYTi-Iulip<qj){M9P)dQ9$gn^Qitk^o6Cg47>2+LnSAdkbi|ILvRDF{89>gc3X0jTu3L&%}0Q1qGsWo&YH@akqg*=a6<#|mH_`x$J5x@`9^Ed?Z@8kY2Q<jVK5TrBX?=+eYR-QkoBtzy1bl>7UYJ+p1@-M+-X@HMV!_h!5eBq;1&uSQ}++HmIKfLoCpZtDzzJ^ocn@Gkw<4-{pC10pZDwCIk0F>f*OyyD8LDbyA#@kU3?LOi2F(b6FVjEM5OsOlnq$!2$>83SirGHZ*^wB)quJXiFZR68G2rjY3nizX2Fk{Gs>Ddx5d{AbRkf-Z#yHCv=5;53n1+wc@lT-KlfEq+JW5vlQNOARc#ew5K_QMA>{`rW=F<MALYl|P?2LphWLd>nE15bf__8to%95!J6n<}BDxpU=2z~FRwFi83rY4E;=NBoP9zyV|UP_58d!Q{PSVG{O|Un^ec8U4fCKCi_g%i3UjYotb{C|!v`sbgvQD7+DTBK?Q!Ts}S|mf!0PKFy+f9v29fq)1+E>e9Z^R)1K2_nsLN&Q@>~|J3rXT-9JX2LJg4=b;G6jJg^HKtC#s8L<n0`0C@Oo<gA%k3mt-gp44}9ea8rz=vH-pcnFBmd#;WLyl{+Q*mA|gghJ+ONxHGBx+}}*h<;I1Ga)`3_;OEr<T7TCusGesBjY<f8g_RLYV;YMk>UGR&qL%`H5)^8U%>jU<X(L%h@q&>DsAFNa+g&IrZfCNstETD#&>><g0>JHd~ts=kz|K4h}}%LMUsQ!&&Nu<I?T(vobw@Wacor)7j?Q#+NlPZs`!bxbfQv5+UHL(^haaQlP~C?HU_qEMA8Uc~7|e>L(4xP$L<W#1@Nk4i;JAXi4uQ<#V4V0@%(CpttyNdD4FTg^U*Vm4@!ffrIg;REfl^-Cn9MFVJ{+`v=A<%*$f8Yv(5g7oAi)!x8^&&~dz+Qp0y{^cF*)pQUdOSUevj64x#-g{Z>*#ORsbzH{~#HPH2wJ>-_a%~n!68&P3_OszyyYQfRm=I4c{TzhSGPwCHQFs9qSWe;|~YNp%GkeB6!)Ix3BW78I#yxD<#l*x@eP<wVc<fZv6<s+OfI>Dmk71{%ihNlq$r$_|4U$?9+mM=neJ#|@>neu79W7VZyv#S{Q5w11642MWXG)u;F#5JMXoW>!sxH|r^ucgqxlFnJ5l-1=Q`ON%QG?LME@kcHH0c!VyRzf;J@O?uOY}<`>4ph6hAUt#iLZgD6kmaDfzsutc@InH#kVU@Ij@pUG&8envApiACO%IS|(*=W2?$pF&^UQYawf<n6(zO>}EB7OqIS7q1*t$EF=Dd3}5#FPT-DL+0mb#kD6rE3Rz$2vbYXB8sSZD#O!nIwiFdP(qR)A51qiw+6ED2wnPhtN)2qA#GJa^4kN&xt_)(6s_8YZyZON!(86;PbXVQZE|?iaaB|4R@&d=_`LZJCGMu*a*sd;pwZ(TD$H*j(zc1kG4$4J=tI8v~AvEn;qIFR}e4XG}F+yH0f)_mYRgdf(<)Bdcw{Aqc|tMGQOF>J?qW%`mun9YQ|=v0lBHJoN~Gc?0ECrqK_YFKN<IKD`o1@I-+^X*FXC_DWfvJLFFXl($2VVgLB-kI8@5_D~czxwxfl==Kh6#TLHls56AcB~#mlGf5PmXSf*km?R!>Utp+gce@;(!yd9AlaD}tGt&6<@>+ZOtq$mz>bQH<KEr$ZYA%9<TW7Pr<)LQcT>&c(znC2lh|+7I!{n_4AHx8yRO3U{6I$Z9cX~CZ@IEx7ZHf=wcfXejM>4#S9dOl;JXJx?XJes|RZiUgEHMw(CaWDSQr0qU5C&hMp@?Q6TK1el+9g$++Gbp}b~Pb86FYqtr*4cP@zB?U{4p1(&5O$}ZV_<Cj`@sh-(}tAr^F1<!jW8_;g2JH8xfXOw$V)r)Psxuck9QkX5C6p(Rk=X_E5=3KxXQ-43HA|O*?Z;wlg?(U$}oV^63oB9M~^mqHOt8t>qZ902izUMx(2rB8;PAd7M1WQdj7+Ah<IutU&ZgK+HT~MaKk4wMRTW-gCf~UuvXCdV;T0Hm{Ua?BvnAS(={}-JWSry&>!yK;D4@E^j}8Y%TF0zb;6L)Fy?4Hfp!yEO8!;L<9e;1nC2#+}j=q<FQ2fW79yxaV<ZW-u8fNpFXggeSCe-9IK=)ON_M>CQh+WB(AFoM@|mehQu?1(BiZeHGFWh04RjJ96NDD3$F>n9E5Q1ZbPEgf<I4fTCfg;8|f9o9r3vhFOF=!NOZme528!)qhn5q_wV6(XOaq|7nYUc+`JyLRAcDrp6WfM_O_ZMAfoiLz}4o)r8Nz{Y!0{Vc$rRkhW_9$w^`yBdN!|m&gbD}^9+->c~rA0s?ZV8O#`FCX4KaYIzmkc{&ew0E6l0eBFgtbuZ4N&F3cmwu1XkqdlK}MEHgKza@ccD7gTgp5ldvoYTKKI+X0))#xoA@?Rj7mj9c;>x1Y#cabF#ZhM({U+F|WP5WrQ#z+5}m^_50=HEMUH$@|wRjrW~lD%#X2&Rraa9i|ygm(z?T5I8-mN(o6F^3}!SyIgiuOD#NAmIpdfPcAUz(3F`sxgp!HR{}i{2Q)^X?U$|&krZ#E<34RP!JAd;g1y%I(`GeN)?2;Io2{U{=aQW?L8H0DO=5R|px>>fAp21^R9vkBZ$-a1NSl*%JjjabIg)d-0*HM~s#dLk+x?Hpw(&(srQ@iZmC=L7m8mozTK)_M&BAD@74fk^BoYn>kTNYT1?QZ3zH1&_02;rb1{`zt3!GQ_M(4z!u1ifBn%AE@d%!V2LSaylMqi6EehQJJelH%0eoC}Hp~OHb6xv%dqgj_;lXH;4r$sf+A;YqP{2{*EbEj&C0c$2DkE8=CveaHrLxr7=g1WIjrUa4;HY&$;L`L0p=}w`)TZuhIdP!gIctfN<5-;+^=>MN8vl2;9V8^=?$e_m%L)?IjM$40AHlSFhGJSS-i^}IVP<#l9h4nBa=E)nIZXiKPyNSv>;X&(3UP<M6C*{T~`%==)vQ#90S5G};*M>_V9|$CoWb?vuRJ7X2``t-w`KIuyT=^9WbSXJ-%^k=i7!0k@54_+^k8Yh|<m@mBH&<*A;tFBj&O)ovJGjjre#JsCn#eX^)<tI9YMY<vRZ1p4sJ&04pjOh8U9Ju*S+(WGwq0gUP>9*D=p`kbG}UP<skWE*ZRTX3ZJ9?xGqJYZU>u4rBc(veXP%rC1CQts8|*L+vMn_`DIS;mM8?owqHOB1X1P(WGK%GV7vmj^@*4CegW}>;9lpa3^~`e>c|4wpD;d9<xO_uTK#f7cix5?=e&Keb%ARtPM$oq8PAiq$snr*nG$p64Hh<L<s{O2@=qN&W6{-IftiX4p!s+|F&5C8(1nfIY3VnqyaU2BCAp;Em2R}^+@T-KkN)?2kn0@Y4$&&9Ww&Ge!VY%ugMyTa$1{*SerM^L{cjd?bSk2zxZ+8g0_l6t7D^s?Gk-eLd)|o}4&3}h-hr@`hJW$Ex8ENEB>5)}#wCynEYDel}9_8XXq&5(ui?v`16!2t1V}q`elDIUa&@D<_T`HSdkwb?SS)u{hlyf+)fy6phF`#<P9BEgfLBxk`qsJQS#+H;Iu9)~Z9Q0d?==9n}K2fJuP3vc#`DG?Mqcz!K9i^`|#nrVbZo!U?f5xnm^-<sopPTE^3crmW%`gIgTOW^%i<ZhZ0cJP<;C1`RkD+Krl^86YiXXdL|4YjumP`Z>lTNeCZsXHajL%H8BcyH7M^mDPIi4PePXomz-P>cf9Hu|480To^WEM-O5jk|wijp~E)tVD&mesgVvpT}j2^a2XAg3#jwETv8QSr=<pp2>Z2JCe1!sXyoX9MO}vh!Pd2oYR*WbHjTFIz&t%@ll18$X)u7LkDh5E&68WcA7c00LNgsAD)`gh^<2di<7H7Aw|tP(ErL2^$1JTp3_^3abAqXy3T!@R1G>A03qQ=nvj*k+6)2JB5|(USE~fjIcCUSwB0qk@s#q|LE8pU^|Ano5Au3asI^+2i66a+}dWM=-Z8=M=UE~#ub@FWQE{X#}N+<qM1OEIadckkJz&Ny6#vG)1x?4%bvO%CsU?PTfa;XdkYUV-siw=plH+l(5Q<Gl1joxujd35gnXW)wLJV8R+4DqE*m+Kmb$G-vY}f{?nHx1dHE><K$V5<X(Q#p&yg_Me^HIIby#&D0|3fcJ(xx7|7}%eeMDJDI7Zjyf#*R4*ftDJ%9sc^y~PY?g#pVcTe@nngZ`;(l0evUmpr=>anY1sF_+PI4IQGu#kERE26fenlmI_KzR-mo0QmN;1WNhFBxoBnNLY;}r-i{sto5J`ahjR$Y>J-%a=ptV5?@PP3p2boz0hXPsXdlfj0#5<oKW%Sfnia^P1g*iLAf64mU&G~U`Tp%QN|P3Mo+#;={e+mK=;{PhNId8^uoPnrfaP*uFuwp&FDb!Lx$LR-lP|gL`0k4sHP&QI53GU$`%G;G8HVfQ9h_+JTN1vKFxMgBIU8(BxH4MY>%TYIbJk4xyLTOYBnfi*C>hYK-~)?0h2kIqnfMCA&CgQ+)+M!cTc_l%H`20Ljazm53+gJ3WEWz24?YxrdZfOz$tlN5XZ2i_Nx4WN$?Og<hMvJ1g(|G_bZf7*xU$ysBs$?##Kgd*VHx2WU3U7sehviqklDMRrpT2Nh?xP^)8nXTj4sMB9%;+o2Pi&YP;_^4C_}{=R&Et17L&fl>w#?L+QMe7(6M>_IyB;c5iua^<=MrKU5)SL2zk%&oc)yb@|~_=1Ln|4JP52kT7^F)D(z{V`g?EKvJbxoVl?svln7;hh!4catF0L&x<nfO&Jx$df0{&Ew?|%7;F>k1WqO+4*LrJBYj<<RH-}_E)wLY!Kvm4qwRnm`95XA{Y7SuqD&=7@b?prKp{>?3Tt-~x(1rkjCTj^9VA%6$D*?aE^#9%j<Rr(6xVf>rHXy+pJ;3Bm}0olE!_=NBnN7J;NaGQ66|9HkmX&*GzoVK)isU+LFA8@Yrfp!ijUgOxQJloFwC!zd6oTIT7p~*@cW#h6s_g)1V@P1!uI0jMqqIeI!?#HP!2q~?0H12l~-PBzvImL@nv=u#OPOcs#rzK%<`8*dTG0O@#&V$y(lPN;=`0c-6_fV4}{1!EW{Td+}y4cX_jCyav+p3kPtjo3;@@CwM*On%90t|PZN{iHqT3)opOX40X%$8c>J|DmMEc_xbZYiSIJDiGXY6Hp-xI<%v4ZEMqYDEc!RX+zyMGpLXe20PbNl%LyhJ0SMZCX34LM{s=63N<_pbMEcU2sez-h7cu}p3Ng`O7NK|m;8>PzB4y{s?zP=t#Xw_-w0Q*r3!=px%^tNh_0TEHSCo4U#OI!H3Q*0;|ur@xz;bEE7r!4}4UZ*)EgTQETO)g1@rar0^Pzrq4hFmMY*c(L+2*AJ$10Pv1x0vT*9g*nL8IuUN;sb?A4j)}bacmDG+=p^!hl;uKDBU~*@@Fj5tBKshu7?vtqRI~=_Lls@hEh)}oi+ANeVUdSx>E^Aw%8_WNF{|_(^}*<o^I$gFr3nd<%AA&M4~CO35P?F&soWDnTImma~!jz9n9}m7vVP;q?xFFM}Wgs0bsr(n-PaHF9)dxBN#P?N#C`_Ac5OXrfhKpzZeYNVcJw3IcKjt@yEO)<LeYqx~FvHgIcZdACI7c56S&wrZ<Eun$=mRQ{yW(4jo7uV2h<2#23bWfO5w~8$w1NbTKH<p!YDK9$inRlE0+GFR}<##CNlCjvBdy_%VWMVd@}C!~BO4?J<9+Ug$YgQ?H3N<SPbUIWBX~1%!br$`pfkYM4%ZFjT$BX=Ag#{IE`1&)q4w*lYO-#ztp?21EzFChmCH4qesL!;WK$twuB20B^+VXO*2HCb1dxaHn;vZ~QHlUU;BL$w298ZTa=6_rL|*9jbv}rp}O=I#C;BSn+N)7TWCKU?&uBwy3vqsB9=RTVRlaWW=crJ<rVDm@rE6mxVk$s*yoz9{UAa{RYSU;P>ijxb6t!hWpvk4Q}c?U|-06_>K)<3q0n6HO%sDfx9l{%~B`AXmpZ~dsn?DE$=Rb6;7&V<k@|f5zg!0>L$VkojQFO*+9G4@QwBctW^beE`U|x9OF;HE)9r#=)nDERS9$Z=6<`3x7Qcr5+}-}zHywx()~JD&k60o)w<N>619Amb|p_HwS}qEbIJzIzl346OK132WCZf2G{CR$3P;2EK36KTqI1P8t|9Jm41tl)06$Zu^7mM93!vQMAq^e?uN{x{023w#-ZqtZ`6QO=q`b+?W|zN8=dQ4EKgtcYSb&1djE~vXA2b_yWD$l1IOn>~nPaw`Y>c4*)ks;nRr^)g-vb)*-~#ydmn9#-n|wgc;b+YBH>nsY3;@dR)lc-q^smBJksC?^(91TM>$989TP;~P;}b>wX0uYy)IWcHA!GSl3NEM*;59~#!Dwgl!P$`uSUnh|3?u1U`2<k)L%$aJ%o!ZN&xPiFda8&uVchqG`LZCr1E0~Nhu4*e<cEXy8|!0o6l{6Wl7uYrW>Wg<IT7u<i$M%z;6@LT>BG;W2#&y{wim;v`Yg*$s!D%!E<sBu)SA^n?d=+LGD3VJhN>}jnC$n}PT^sTQ9@sVoxroicO|L3CQ5ZPD2Z*^R(qIGFf)|lwwHZWiQiG-A%mN*4|55v)8}Z73J~t3RVZvKw=(V=J@EmPj_S;|7yc1T?w+^>T^gz@CtvnKaWmF#WUDe0&}+iAgkGG`uNwWk_5$fFFv22RmO;`dZ)h=%WyfI`wT4a$2>I4k6f*Hu^oj|Yl!ekn<FrVYhM@3;t_u)RgpA#0XzM+ALhWZGvVdNEq8rzG+IKrN?UqVLQ^-(d>JSp|n<cN~_Epcg*Ej(Jy+?v=i*kR+{PAABRBVEWc0vraYYNL2SMlm}4G0`GcErI$Y$G5`GM~l&b-OX<D1GBPx{#KV0-bN(-&L!nkS#pN1!}M^ouB3QM`hz*DiKyJ5hHjJ4}60=`<9|_zBZA0EPA4Kr{y@Vm$n@e)l*tfX4Nj%j4`rlxFAZxlG)i}TpU|>n=vkaFu`CkSECm<htiGf>CtV*r*vLj`LO<Y9d@b{l%ySh436O}z1wL~(Lf?j3i?Z7c#4>v-)TFv2@Xw?x`O~DuH%#+oXMUmFiYK4kl8jSNhsC&jkiu+!Y&~Rsd68*xy3kwAVcGJ=2n1f9GI!y@Djo1V$E3<n98ys+1$icyQJ6J*G#HX<5TZtOY{Q^MRqcvdZ>KkCmvJ~gdAc3nVq9;L)Q=_UF&SH(cg5q8q{8j7!nU~d{mz;L1p~@R`w$Z5}QrRg89F<Cab>S(NcJV!MHh)<Poa>ghQ<DM=)sg)@!9<fV?^(s|-UJzS?&*zrNfln&ByYzr6T%8VN#uqR?kqpN(vnmxX8^YI2sCr;ed%4r;ChkC1z0PuiDNVaS%kHQN>|u_XU3S<dA5Xx1cuDWcC@rfn_RP@!2DWCk%jl4QdP$^~>Orf3lh+NKu0dQf-}qKmQxqP2dV6tBQx*C}haM10cLyP){Ud-B-7(Gh)kY00p3uJN#?0b`2P2Hb*X3Y9{$3FMd8?9iHIp2TiJR)i~waIb=_c{-xs1bHsPOU|LbtYzTB2U7E^Osy?n8}qiI%EpH6OTN3qztkvr!gl~x$0MC8Kl%Jdnlxl6MJ2))Pr^hNZHMb)vojZdI}C7?$q8%{IG5@Y7u)8mRH1dDjeerOw=O<|KEIwDmtULqCl1%4pk9N>`X_b^c)U_M23nY94xI))$yR={8c@hXV~Mbk8U27=R)h;_XI*8~2<6YgSB=+EZ+y)mGDA*rouv(UEcb75BU#jz=xV@mn{K*3YDmn*8D7e&=GlBqI&<n9@ZhOp7hUJ|w}l*VRRBF&8wJ;ZAFj)YUQcMBOd2rz&6@|KY!u~}Lwy*ueAy`2k?eJif>j(Q)&h<}|9o#0uor%b)iRV=L_H2@fXw_Ag$dp6=36Yi0Li{h{l@&IG7!@WG1a_!0h#*Uquuf@2=fx!pv@vPw?#<l@itlQ$RP1R$cp8oKX6ZCiXMw(SXrQ15YA2`agwyjK8A@tQ>tbhK87g^P_w~FjkQemoHfyz`}mn=qX4S<jJvZJS0OP~v;JkF1JV~0_>j$a64k%(us~tBMEfd0s7u&3KgSjT%s^c^gM#bd2*18%4u7><X@Om$om%eb@<H@`am=ln=1D2Te`l8KsUoH$6AxegqcaUTJ;d7efaZ>*)@Gx^U!<K)8P!%P62JcbVlyOQ!33T?k*CQ;FJd*NyJ#4}({bPMpy2MU?QsvhJoJG<xETo^iEo%?+j#oF$*O|9yoY_n#SzFAwKr_z`|86ggDYOEk#O1Jg|SqURRv&4HFR*)1*ZrfF(ZYdc^p-I2p^WiD(=lpc2!{DicnZ2jy*xkiEqmEp3_Mut~<)blpJuM*v{Qv76D%&*GV5B=YWF)d8hA-HCfs<n${cz*ACn^%8$K_9a$e~WCIw6-yobq1g?76tv(<{_~w5?E2_i*YrFWmUyClpD%S&8+BvzJUES<`?f8VQuoJ7dy62<NdxEhdFGfO10P=_(XM7$z-VsW_5@Fyp2i+U&I6|M(^-jiwZE;0UW9Dha%H&5cjDbTtDnppYpQ6jj2>WIN>x(@QLNxeXaUry>-X`+ZszPs>s?0s0$7-Z%Tn2`v{Gk&4CMVlpspKV(gvbC1M_ET{0%JJB3hNwGvT5M_qj>~yB(KM2qmJb5NwB(^2@5-K?lzmZ%4LwP0V{b!9|Y>t?dV5Rzne&!r+P1$+bXRoM*<o|EawJ0<naY#Zv&zQG>R5sJFpXoxONX+`rb?Xlk+;1Fu5(k^14vDp|*qwTMNwWWwckKUeLXj>LkXCc9KHlfOB((rrQ#>)!37vLd7sKMu5%jD2){Vy62ecdG%MsAb&|QS2qSNEoJ%g3(oL(6IXk6pwuUh8P#kD57RE`g&IH^zaq<r6zXCX!lmRYW4hH=DZ0RWPPMP*-wIgfP;-~?qrNunh<lt3a9js@@EMu&6b$yX`*o)n<;Im5t6jQi{nWCz9=f`arQdi?EN<&ZA)2ep`E2wZJtG>mB(<f#Om;fvZMj;6?QGPAO*vViCcWN*7R2|Ah{HIjHqcWL&B3gQZK2wW(om)9dnI{6<=`86J>l^uWQj34j=hTETpgum*q7}Tm-O2z$D6-8$-|=Wj#v31C{L>XYl7;jcBuFOyWtr(pvoLplmB&667!Xza3XHjb>YW>dNXg{I1BNgw_?r%))J)N*Zf95cCI6-$nV4DVhSj}QT^$ba|%U7z7Q+?0z|MqAS#;;nR=nyWcDBewB|<DRckg<>=NAeh4W-rHln>Kg0Z9lb`Hz#IM51nSU<nS+95-Xtr!2IhU!tT2@=_4;~7vq{+CbG(&+SSEO}t8J_l-Jy2!F<SiV$Sdt=j-3`Bqqz+PSEi=05Vu3tnNcvK>;FwdHKEA~Jaa)65)b7o|g)<Ek^sXZycTqFpCu?L!loh3}gT4rUHWiz@nN)@+u<VhYR)8n@iDY4AUCD|{&6aS01Uj{!C*_f2k8^V`Th6W8ZTwGBCiQVl4?3h$sO^nZ^BW|yexp>WfLY5WKVYqNX3eMQl0RM$FH#w<Ztp;Q1kLm5vyCIg2Bp)QmjbxI}J{KaLZP<PpvN?1w!5Or)fN54<i3R|a;0(EF{7AZZO&939Qa$hajG983-cBL1(+OmfnNWvdklq+3G=b6nNxMt@ghq#{ZI0#Qf6UL0JxD%W41|v=psMXIAvoPh^xMX2)5;|XdlG#T3=aOoDRdh|;vrFA@VXdSM7EKoZV)}=_^r`QCB<i7l3yHjL&=T4V1d?No^3!2qOxlR_@g6x<+*_DL3qWFwa!`io<V?bB!T+;O)TpGd7(r!Nw<@Uok@-W>k<t-#*CtyOg(k#?z~#H@es3rTqc`>`0sZ6LJG;#(jWrcE-=@%(4@^<qBmFIT?XRtG&r}TnIT(@-sJPKG1zUrN>#C_crz~H%xTH(q(r|3o{|K-qslP&|Kaf0dy7D)N_kbpN#So0!l<qBTTkYSIjF-r;9zctV9r~T3AZU)Jn)IM0${JH_LTa@e=4XbG}*sF6M`ysn(^DVn$qAVU0Iz!DC;^QYaRlG^l-6#p|4a$y2yq1Sh1+#&uYr@4M3)oQ20s`B|Go(qj@E=gJc^=jY&f3j5JyciTi22;Oz>?n%zQ74SoAe;RVX^Vji?){D8Sdk~nS6?qpNWFCSrM`zrDTa&H25))Y}9ELWy5T7`+AW2=ne6Ypap1!fAmmBg$PPiW@XlS^rX(**qY3LCVxfs(}U-qCHL^}G#D+JYoa15p;XqgKcuaZjJ>HJ8F=tSoBMy9xf?B@ESgYL=t1nq8fTkc~d>-!%>z&=O(v0+Yyp=vh>|C|Ios_wyszsnYh?#SfQ$5oDEsco~O1b7yTyGZOVRPB@J}V=y3-fJxF0;5n2*MucbzXiIUgS$z#Ifx>zC0E`O&LR^GpvHi|m{!w{}9VAyF=A77AHRv3{L3IzK%EL}=FX$pwn~jznx@Mh*HEDy2*o=NM%VA_r_ipM+8o|k@u=a0GmCdy_f!w8KTc-4Jk^IB-PLkm|8I(A2!YQs1o-X(_utzIjm<Mz`piNTdfcf~u8pc_c!7S+(33EIESfYbc-S=}H09B`^-{5MME16Z|E6hnxKZ&+@bGE@6tcoJcBo^&VqSp90^i<*y;1O+-5}YbtkP(PuByWdTDm;dSJGG_XQIX`^@qqp9VQ<9qvNG%5`Z*V?4I?Gbs*Ik4V_3m-Mw(Co;`*(kra1eT4nhwDpz6t_L}sPDz4!7cPQO{REvQ_`>;o|QeB)~~dIkw2TyyE_2xDd#&p7-3PhF#<TH0SctDQppIH)L3$%OefX2It`HD<ZvA-pxET11L~Kc(6KDQ08fz}29+$0x&fwWEyNq%%wRtUHmBNLG8urn8>F?Xw0y5}&PZp0F9yTk*hBQqWHYK=txS`Lj5{F+K=pC1Zxt0e_2Ne8Bx$p;jEst_%TnHxI+B=%ij9JLti@7UZeqTg61!3QHIGS8Q^yoNrMRy*Ge}vG*!9nJ*XvafsuJ@0kX5NpJ;fETry@i#@a#0c@8xafFOhQjepzuKcicqsyI$U+zTdjXp-v<<KpDvPIx&@e@2(DnghYgS!Pq>_A@%`-`ur{7O#sX}ltbkO3x}96ZN3YuE!5-|iF-*p1rD0REa?!QV->taTQ41k0VsLUh7MKG#(ib-dOeYZ7BZeZe~Wj_{!+{E!55!YC`kbZ2v8(KKZu|BqibS#?{CW^q6pN(S=x6#i|)i|w|#R<t#*447yt$a4t)Bh^x#o8(10?<Q6-q%vsK+(<8>pUlqxa(;7}Dl_Ngm?e@u5kDf&dK+3pT($CDmUBuU0}K}1r4A!ezL+TY9x;Sx<iSwA*<MkM9EjWd14H;!knn`JU3CbdN{Q?h7l1=FK#Zihx1<BhV+<1Tt8V3OmtCtD9mCi-2W|_p$!$guT#M_Ei7EsKFDF|A!W#@TlwzQxHkD6Jv2J`DNus%Y)%3v)&w~^aiHBHii-8w436Fv~zz)bJBqWDT$KWW_C^p&OiR<~CZA$Fi0*Y5f)RTG<w{D=aTK#S$LqV$Op9puq1PTv^Bz4!vtV+;6t%YVnka~P}rZgpB56q_@z1PU)*uY(uS|p!o^vLgqPSx<`;^-xwe2LMO+zzzwhCy#O@^p)w)~wMW!AQOTqo~Ljf=A3^B&6?_j*btzyAXIE=Mkqn=a2Z3E^W~EscE3|GNr1y5k+_j!UjU_L&lJeRMkYCdEA=JvegMn-1XtrOtc>r=thdHf7{|@pT;F&hF15MU$m)e!;dth6sB`=4RGL2+ozs9r^JLPvcsAI<aUa#16a7|@tMo9y=Y29Fzlh!2~(2HnjCy0$k{q7Hl}8yN`&AN*i|*Y`-|(0+>tX1jdwu1YqtoDK>nti1`>QFOYlA65nQ|udKzv*tz`K00&Q6OM`tTpBEh#wvCwDXH}ZAe;;2!Ro4B(Y2Z=so_K|$U;=XXtQe^-txhBsfRf3Z}fn&hqWP$IZ;P)S1e}8~X;jL)6j7f5WEtVsn0~YL3lVWTnBrhpw^r7IpTwwf`rxNJo=e*r*UL)F~fCUWQ3|d0El%?><fT%oV=?esl=DSjk%P|@rACWm>#gw(inpd+P!21DjEI-G<KM+xM;!O3u5etJtMnS<G*qTQTNJYLUmBoqWchPXhogaHkol^ybFn-pf+`tx%7Zj<O=FEzN5!0zX05QCR&H&m2%GlfHxoj;O8dbjx2_M|taydA~brwOaXU6(NPAZKnYzX%8@qp|AD~+RoRFEy%5wBl2)(bK|dqLi)*(dT9VR1|RTq?e7iWNFVfy(DGibnPTmip{zZpn?*_U#ptZ8+}V@n^>y*q`OYN7PO|-@wplH3u=FaeQ->46do;LCN3>p@jd(h+g)A(GB{nON@TC{k$3_-x(Xt*4@Bk&@~gI^bf(%i_{yY5f}RpjwnT&l1Aj3k^Pw8s%dM^2ek>2{uEazAq?_B!(GH9m#csPn8)=Thfco;gj+OZG~YtYOPy+oNV3vcGo|K6awu8<FX=U^oKJ}&e|!{A1cMoyL@=^7<P8|;gsOB<&t-*t7%vq0oTby}uWj8T+ArGrN~&87I)Kf)7Bez;)?0x1m%)|ytp9fv|0tOG^7&~xut^dP!ZCn`o>Veato{!MWgjZ$KnP2;o{aAd)(lo5!t<jJo&*9oJI8-T?JP?z?+J@*5%xfx-FaFE5%AUsP)8(>9q*k{78`{<=l<`2<`&s;NB;mk=sngrEP#Px4jW7VvMHHzvKpyaLLJd~5(QZxBz4=YMZ|!7XOKrTA$?$3G?%0hDuI}8mC9ph9}gz3S1@3GvT9DXUPA*CxDKI(r^nAvS*AR`=#bk+taVhrxCwq&fJmQ@T~ET37;Y2R2Rn-KPM3LC4A}k2dT%me#N=x#aIezkEU&p;r;S_^ET~qLkf37OAviWK)HkY1$BN<+i;T1F6J|@?QZsg*!vu888D*ifNTZj*bigwMxWzyPVJ-nPOETt~nUMhATBxB2<t<TV`u`$2I0$GjB{i+j-3ZWdoXY5VRg*5(XaGP_o)}%hNHS@44lqN2ODwM#j?yT(zOfo`wdsp|JYIO5fnYx#a4-TTfF**1*=P~<HWZW$HfG8XEj6yi0*r|oi$1~_CeHdQ2)ga)cpK3ULusG7Ef_Yc8F@0J-vPJ3qlvyp%l_`X3Siwaz(CPimh|p%jbF()$$ua}$%#Ue8LG2ztV;%{hi%qevGOI1;XkJq$t2Pwgqhfexs=nuOciBB4pWao-?BpnvJ2u2^Z(1WP51nu(w|2B%|(~GkiY3CmB@z`#6!@n_38J;nP+^Bl+*+W4+NjdpUFllDe+KQjEyDP6Qk=VG~OGP5)AN{1^Er;HLX$8$TRd3^FRkTDwPKf1}eT-DsdrVTmoqXp#{*jxC0L6B_8k(3hszu`zs$2j=XJgK43QpdOQTdIb6$Nzrvh3Q&L5|GGQhV4{=KwU2rwnim4ev#x<a>je%7KIxugn97{`LyyycOuf-Ow;zsz;BoIf8fWF)B4?G~&aPtUDz`<4;rmn~n@Hu0)oAw=@Rav6wB&<5TEq^Dn{ki<}8>H+3aS4xrGOQLQ7)5+|0bMs=MRzj<{%@9FNz1KAd!6$}l}BD_%MinQbIm(uwjK|?J^a2%z;ns=zE7il2Xzoq4?<+XtVW3r++?`P77E+q?s9`x$&Nv!|H+5p#rU65BREY-1JDo-I;#k;_B)<EE0fU<V(eihdJg9c^a-n4Nx0&<rYe#bQ{UsRdAP!aVh@d@ZOPNEQ-1XeEcWA$v4ONStsq-SrclX=2^B1+mPv{sAMbLCO6|%$`RCeNl&2aaiZrNaHL(t3RzoiG)u*vDTOVXn*N-_A5dDddMC#FDUfgAIUfiknBRrj8^@~XTq{e#8IEA|<Ar-)Bd7!QvNU|7&T0uMxmW3AODFdVNs0~XD+s5BuNZK!*YQ-YV_f~{(0guJe|Eai6n{Wsf>gdwNBc>d|z&SzYBigBvC?zFbnn{c?gpBn^WLz^0;U#zefxsV-g#b}xfCF-mAhQ7VpXFp4Gxwk5*bvZdjUYdQgEqLrfRft<bS*N-(nK@>3-pL|XIL`qBDN|u5ELwRaE%^^_be==zbKxh4Lw@XYocqKh^i8sC|xsVtcU}Ry@_=pUV?Lnjt8Rfdr(QPPrsX{)}SJ`M3|YTpw8AAA!;B%z_)K5<G;2bKf8Cv7!}+ZZif7I{KuSXd!Ry>OFc}>s9*L<Lm6C{_Q0$D#bH$l7i#357g*UpZ)6KZW}~;cKqFklGt(>!DVADEa{#&&1Q>Ms)88zVEcY(>BxF|Z3vNbBUc{!|B~Q&$jCIVPl2>)67|yM}ui1Q)MOlwD=ESU+517*2#7vU0y_M#Xab@nrN-bzpn*aWfrBY{WXP!eK^ahG;Wt&04F>v|O5L#uoCImT!xGvTBerVqazUmnUH*bwEW*D>&AAJoAs(P3NCe=1R*<U=mx=?C_NKo5LL0zPhl#TWR8)Z^tqbFL(BLW!ej?F+zyw4xUkRlAhWfKA+Ky~^DCb)qnc7aXY9kL;_eZ9J8XjJ56i88J-jXYGL9Y4gsF%E>EAmJoE(NO4dbmS>aXjDBmMgKJ|ReNHIP$e!%I*REQs>08$>r|O2{`?pQ6Po1cPfRLq8q6~io9mpHP<9KujUzHZzD%S~Z&e&8U_YS3QbB&=0Wo`Vmhww~rcZ<7paCi07)rbX{Q&!fS$nZbnB~oYMr8Hp2_m`a4<S-;xi`z;k$<YUfU_CU3S9$#C&H{~EsZ0>NYu1tHyY#DIZiTI%G=K@5ef;v->OfEvmd3`Wlw!}PN0G=h4N(91^3(^Tgf^T>SGwY5CqN<PUn*RV;-nlP8ePf{-8+!#dego)=-<0tvu=*jGItRklW~F{exKcK4ZfNaISSc%DN?X(k^_GED-<)fs7SF!$a4I74B-pqPn-|<f!C)T24uRdDn`oIaMhdY#-j%+vKwQ9_G7;3Oy9`s(kZ#4fIE^vShI+X=Qq|E|V;f^?{N@68oSrma#v`qEL41o&MHXmY#0G;+S;r*vj3GQIh6em5AIwq!C^sjFbrCh?EtxVjY?9ToIT!Oal=`6ajB~MuAn#B|@yKb-lS36wD0No%OGR_}+}g^#gL#`eu<Vom3vxITS02y-NUs8oR;h;bN$2<TU<lkIHqX4%L_<NF@&j2e##6wU_d5dTXFgYyua9z|;5v)0W-odUKL>0~5FPV(s9MVFb(~RP!ok<3M}-Pw9>K?bCd=-T;3r?B#IL2>~dGY^`Vd=EXUHnZjW$>~_1zjSVY;lOR3yQhgH<fb(kmhB_PMC&I()2v!~`QBXXSe~rR9<e@*s<&|_o*kk$?S<i(COIq5&<-1rU0vZ39PX`#%ek(o7_a?4alZOqdhTp*b=c?c}nJJ3675vvy2Bbm3o{4ydP|EP<*g2!C32~V>Ypy@V(;kC<xZ)Ay?U13|z||(yY7h|u0BP+JD0)`1=W#<4{;-=Jw*s02RR8zEbY_N|Ur1hsfKAIGwNGuZ5SX(pYHn4i($E4FX2HZ|CY`hZSusGoV+(3zoyR}=f4Cn(wXZ0*ZB_s{_o=(525$15x}jAPfjZ%eN0`Et->x!;29ZDkD!SK?C9af$`+nO`Gn=HuluOuhfhhz49H%<)^u!#mB&*^=%TZ}2G&p9~vJ`~;xI-{kEZz}G^lxo7C5xSOTbYXbz0+b@dq<x8A#kiyX9jOf%V=d=Emwx|^c9F^fqmZfak5TaU5;@L@!?;5;o8_6(pp0sSYt84?VA<u#T=aJA-JhdXcuZ?2j=&tL?sveV*aOdqrAA=g3F+^XzPE_4GjVs794_uPUFWG=R5~UR%yu;ypSvnSrUoWi!gr?^Ub9LNbiinEWP^_gp(?3f|FeBHoohe=;#aPLV0T}N{KNf898)HB--$mLGW>K!>QPn`T#B-uzgO+e?0$J^ZkFxgQ0QavOYK`Z48k{QB{7xg!$mviF}X3W;oi2?|p>X5LwFszN`@LOEJTvGx#p3vUjk-UD$Su^4w$}zG9GW96-WG0kX!TXyw<Opfb<FV5M123Nc+slI$Ni6sf|eO-Fb!4ly)QYovrr1KA`Aaa!|Z#i8jY!nhl~B-OJKSVgr;EwO0gxDhH^sDlT+nwcj7pXra0H44C|?yz@(C;Cr%=kR|J9s>V}THZBs9tXraA*A*kd|0b@b?`*8JRDS;Gh|@3a*%4SL=t#|x04|hK3;T>PfvrGSF{UEEHR`^OX~7Pmp*oJC`NRA&9Io@4#m<I##`5tYUOheq9~}kbWyEHEhEoC@embBR6&fU$_hKgOlD&5Pd6lW7<lQx4kj5tB}zc4=9nP+Z5zRlM|eaY_Cd&VLKD|Nl<88vd&Jsy?W!V!(LjMj>biPFYVp1Q<F(#|ggXPV$RUL6mxn1asx~z_6$RongbsQ!on!Icyd8oRixf0gsNtJs5wOCnCPS08xQK+S5I*hOL}TFbM3%~J_9xB}RE`I6#tg{}e2Tao9;oEKS8tMK3vLR`AOSOQ2x%m)p}xyKHC<tn?}pS0YAUt$#ElP-i?6Oh8mRX}pj_nD#fqDMjy_IFhqvwxNN)Kw0+N9rGYK9DHCrXvej{c7DEqIcEeg_icd&kk{}@Dw#grlfs;RLihC&O)#pFS>E%fB5<kZzNqO)@u!}q}8H;;s^BP-r}1*ZY<jcjAz42s}qvmtzvwcm8y_DG{94U|(`6wQV)w435viMs-*3|8i#wG{|<oDGM43Xte{<N3~Z>BM$vr;{sOfw>dvWXsX*x9W5U3LR;peVY}5>WS=J+d3`CUtpeslNucdjy77+wQUPm(M_8fcHiU-#ooy^l}uhv)7`eTRf-8xnKpYFQ`~+O`$$JXxA~&&Olp#3gTuZczbe>{<u)fc80R`WW+0U6$@V%Jw3e@MWvIhwKy9@vb3F1;XW+7SV9@f`exjpBF0-A7;P`OOm%XP%$(}3YWoB%`aoa31>U-VS>TTuD31#J^!nB5Bv|Z!wJA!?(g11K8^4(DJy0m-Zf|^<>`@>&60S;<qMDv#xsvB4^R<#4Tb$Fs;Boym{*#jm@w5+*!oja!bdO+E%`BF%T#j2rvLR}$$3KROiKTg3F+HAmnS7t&*5W^Aq{eRL5%H`hQ(ET-Dcl8$t9*B>~^IiTcs(|+!28cw}&GT~(@Cwe)-rG@TbLqL82&ZhuD$C%{#%#vO71D6&dH1Fy%jy$=rx4))18W4%F?Y=`;-!M!ux?cMFlYsiEo6KdZhXTUFyuOJkx#hd1ZL2#(vMaO3(x87u3Ce@#d*=u?Pqafw`8C?K+*g5MZ>)Aj@0ckh@(=wOI<BWqpJMUP)a?}x9SAj0S+7L1NZ5-0SYYqN03lt{&`}wqWeK~_HDc*DdfBJtw@spMr(Mh6c6N%GxvtS@Y#{3%KOkXDP)i~3`>LY_x>4#!a__Yo|HXK8UXIFb6iHwslSEEA*YklwI<XOB6P^SwgYE;RB{d;)a6iE(B8si%EcE<E47DkVW=0w@M47Y3gLr=MOUEQ7^Us}o7N{30MP7Vi^#;pou@(RG}wwvGUGS&g~q^CL@s;ae8ZRLIiP2VR8`LAivc@<@;K6T#6Bk$*f~^MFmPCxll+df;<=Pts$irEwDOw{Ne|8vufwn4str`(5uoCYc%z2l8@h^)b44vMyyDsC7TN8q5|fqcUXM>;@}u6wZE4=vDvl+JaYCSY2ey7A$7rh3cSe}d`^kCA5;@NcF;kT~ms5BTuFgr}%C)JVt>(N*Htb}wBRNzC@aT!Cr<Hel-LIAw$FIJkq>fo(A%Xj%*#o|J72jc)di_(Q{9eX=+qr~c^D{y<?=+TFIjYk~sL;gQXNDTCQb@ZBWra-;mQMUs2}~V3)^+6f4l*=#?Dm21)|?vCyAzA5E|kfw8WW+*p}+GIObxXJz%4$DVMMs)gjo1%oD+{<qaDW}U|%H4zA<XTn}af8C*_<&HY>%Hx@Ox4ac?F1z!HYqwEX!amvQOAEe0TeaL7~l>`s8#s3n>nH}+V6ddx14tXDYt5lDZzFia{;MxBa>0knrJsDOrv9r-rLwZuiod6MKtL|A1d!NFdSG{h&k_Vn*_ARg$9&%A?04pUI?D(Hn8mjc!PttlBhYq6WO-~|%s0b~FasEjR_?glzru(J9nS2hu|ic_vYt0z9Skx>bB^(AtSd9k`#7=uYe6q{uu*B{pK-3&~^_6E8hqNBwHZG|wk;kXC!n2?)5N^+%Kqr|vhsG1raXD9-)VlmAzA!6^qVYkrmRaac73MYH<C`lrV#$8cW%N)<p#dRO9GZCp1i~TFpmu23(up%$k+TJf==>eAst*(p3H|Amn=dCo}^Q82fYjSF;gdf$$cC`M%5c>*^2f_U83o-v{Vqz$PT0n;}OC6&e(3wQfX_V&xK&t7~Fm?~@pNdn1aeimDlQ&@bvB{?KBrJ&1$>vQErFwXPO1GtfY}DG~V0&#UV<6q4x_0Vgsg?WiW{4ZtGbz@Sn-=DtF+isomM8OE!qnVkVOLG{_f`=n*JmaRHb=PGKy2*eg=26f`=$-boY=eu3aQjLFw8FxDVsss#vEVUnYvuVfx;_I+A1QZv;gsU+K}%!<<qx51nSs=#Zxj@AZ|TGbI687OxT3u<kAgs4K-_;RI%2;w;)L?_7_jbxZs(SiTsfhRY@4J<{-$COV))r5MBZX0bu0yi01d*i+1^qd#7+)UrLjpKp{&ZqxhMQxdmx5E+b<$<<%9aG%ws{SyskWmN(p>B!A%QvB0ZkWf?jmxzH1XTM-*4&Q*)^l}{DaHFq7OEYh*{l9Rydz(lHow%H4jfY!mpY(hOD93l@iO7s2Pj`I~PS5U!`+d0h9v?kVz?c0Ykdw;VkFx%FZb$~kX97t=_*PPlB@_=Z3m!Kdvm`s<)#1F|p6iA3#ZAmnEF+>*Fd*nos*UN&-Jtr>EXg6CT)bI^BKOEQA*j5i|CS7bnMacw5LdK5tyGxYj5py$kL|%+aeKWz@F>?`tq0|>fbWZ03dx(lI21XOVXd8hOZw$SVNLc;#UQ=DANc+m{t{B-PLdR7B4;q-xG!zvAgo=c|t!GkE?NxSmUd2~L>0O4|BJLGo|Iu8y7(6c?^yO;3;1jj`Bk!9|m2Onqv<a*w1RQsh<+~;wPgBXlw(DLg9s+);gFj?t9H^(L1STNQyGW#RsW*D9>x(Y5k{&u!o->8X5fIV`XAry!RZ6?`%<UYHOpx+4%*L#7u7&nnauUe}CSlq2!ihe(0U>xm)@<!3FZ~|02dGZi4_vU^nVR^SxuyU%RQCZ}suQ2ffXn+%qLBP8&1Y91vd-0!*(>l{u6su(ucH!rbo@oa1yl(V@$ZpjlnNbKR8Mx4r&cqKDbF{u*XZAabu(o?P6SagcihzGjNEATx=!I4|5_rgv2|0DOx6(1>#Qvvp498ZR#Pq>MNAWsewQ?k9*rYW-x(R;1nE*w&}-x;n7RhG>RHbdsWZXH;F!X&>MKxbl$jhb_RDejK=?p6*^Y;2n`wxW++o&=Uw{NmHD*e|*qZI18yw7)Wr*bE<fn$9Sd?Br;{@7i4*k1^252!h8BTU(1rxW`DCs~fKc_JrYHi=CX|JJN1tqtRIw}C`;W=cyuW5R+?%8HG3Av&3<k%vY#PzN@!+pFVSH{vZdDm+wRc-<2jf?is<k>K-sq7#k=H}94tV<s|Grg7NkUrQ7M#gM7%dzj<18Vdk9-TMDR?V)C-f79qpMq%%_8;tsh;A}F66a`(H@3V!IP8L22Wf&oo;s)7jBMTs=RDbmBFbnG2uUFuRKAL{VCDYQ5n59J!d&dixV{wvY(Xpun*%^2L7o9~+ptlVDzOfX9y&7feG$qUFFjH<=0s_^AmKkJpx}?Ta$J-lP6f{xQiq<sv$gw~wgcUtIQ*t&i1o=@W4loST)*YiH}KN9-9Ub!WBhV3INK056z;i%>cTV8+0#vCeX#Q|;xZT#IJ?;^j9FiCwH#)Br;6D)1WLIEQ)^grIKzBs-%aT>1pYuGSs4ft6_{6glN-SP#8<GDRmcEXcpO|pK)1W`%x{|moG=1PgY+0o;EsseFw9`W3^UB&0xnQVE};*D&I8=UADxdCBpjQMEr@^c!8O{~;&nT?0+s3*4}wf>-{LV`$?nZ9xzaWX`H`3iN(5t!i7@j5W&xQ2d;uvX5*4f+gSDsRA_Pje2bY)3uZu~BVH!puUSG&rBfKu5!&+g5uu~}t-}LtTem`uW?uNtR==kg5k@3LM!ST@V$&QR1xlwt>2)is7R^k7xMx|L{RQ3l`sD^#JGH{){J=^%%ZV#$G&#F5ry-Fhrb1Pk!Z=+9#p(jHtEj3XM0R8Chbalo_T^#+#Nqf_Q@6kd3e@flwEA2NUceT(y$fdg=o)XF#9YQy`)K-S0R&V+(rL+ua9a^Siec0ABlu}4333GXhabhHo+tvxc?a$1#n>gE1S)o%~VOu!8pLO^Zjg#$Vr>)Ol^?vg5(rsH<<%1u76u!qRZr*0>M{D9C5fU=Wn65^hK-~+#3nzAZA0<DmAH>(PIe>^Rb!;>*php>PYG%=0<O#@qAokDv-Cl&K&N|9fLO5aj$DZ_L!r?kbtgiTGymO4Tjyv*$13tNmpI=U>Rc9EtJ=hf}DPXX!)3sDQ9@n`^wsJb9QYzh8q>>``8NYtj-j%R<{(O*xhr>>H9Rj=^dL<#1{or$Mx6^Wex0a=;tl92S%6^|Ft5B#4-6yS$M~7hx&>~ciQf|utB9vCJkIq&w&$Ad<ihG3;hDP$EV%Yu6Wt{RlCB=m3)>?<2eWa(75o{q%&<y(#NGvsoe+Uu^8B4r`7GnMl>FXM;_N2EtYky_;x1{$L5V~wBxLag1e*EYvEFLvGbO5yO3NI5(c&u$>%ZyD$Tkz?NDAbCTJnMnBKqP}il~hL~0R%SG>ga$#M+@NHVTT4KVDRYB!CkDWmTpdk4KG|5D)tI2xb+4TZ4v@jx-Nujj@Cj27OV;+dUZ?J)F2PnZ#FisVo+C55FH?)(y+fNA%WzqU_pz<+)xWPc$*CtCpZ`Z0}~}&kU<5gjg80Iuq_+R89@gyR4z;aLJX*zVHrs?38ti^flXbdP}k?hPe3pg!WS<X=93c*sTC%XFdPD5ri;-^ORb2&m`5JOl!(BnoT!wfU`C{HO6=f<HssbwDP4mudwJ{FoqN9D=B_T+%^02OVsN)+a^br?pWYvpsb9&Gj4E`WeH?}_(_x=+vvZJQw%EO2y$j!c@FQd9GZjAPdX-L2JeW#EKq7ouY#n7-oang`7nj&;VC0fz)6Q;S1YS61CJ_pJWFMCZ2C0as6yweR43`;IW<PZ1(I55?zxRuu3jTAMjSZi@a@<-PQKN(~$f<>eg}N%(FSC2u<S<Zf=ITq|l@ZwGUQrgftPEf8Wr-;5=>{I>r$fo%l=O^lJ9k2%bfZ+<A(g}IJ?4*&c@Z;(XfEQgbE4J)MfI)~MJR4D95O(JcwC3VD&4{N_Wuo3!<&t-45sVgyEzr|L@ePcP|%u#R`l4RP-uQ@EZ=1zsaY<&kXtp^2XL_U!6G%O(|z4f=E-7Z0wIyws3Qx$GL~+p%*fiV08?WzRXiGjG?;h};8dsT?%RE<?&feoba!q6sH%0U*G8n;MdOc=Zr3zolPtCcL8HDJr%taM$BW%9vL~$`*pB`6skGYLwvFfXqpkk^<i`RfCsRtNyK_O7=Tmr|dRPRsg2!?WL<CQWr@3>N;yG2G6MsDJ?5%aTW^zqhvtUDt7D>TP#ALDcVTE+RPWt4Mnm10Ri$X;Sm=&$akl}=?y6sl(ZAnO~&N%B9O!h*ICPL!2UTjQTjaiGq>@dtN#SGhFhu1}-G0^z3GB}Ze;-kYDi6hou%17O!zxnaK>G8aOWup~+oJI3}#z9IcKl4e^jB@tmSv@1c5`N9>gZ(atSWD?MdX+vyn0xPKxgZ5@Nd$)mQ8Tk@zB&o1`-V(u)_iG)nAKRHjJtZ0#fCBV-%O;M>8AU`WRL7)SZT_x8V#=yc7^>fb33ZpcZ@JLeV)}fTvOpgDdqb+$9HdHe)7QhVCE|$ewXGsF=i~)P>pofH0c?4jSM==EY=k&PRJTRDfTt0Q+h|Dl#`R$*nEv{E3~l&m}0C%8Jp=O38OFo92k$t<I!*^8VZNvG?NeULz(<^GcH;n{^2ll*|yv%TvJNH>1VOxiNi74|BbFxL2M3R00)r?b=#ta>ww>6kH6UKxxsFy3_CV(%mpKNRw7U#is|c5xp0ZQHD1ZGfSZE<eUO`iua?Uh_*GFdo&b4YkpkpW5sv!H>?f(=cj5lD+kY<4Nix=b@B3X<zRIBV9|tM_0(H7lWCLY0X0IgJn7jQoO_5=p9PZG(69&<DdNe%pGW{FJI1sJL4F`770cS70Tq?L=wTu9l+_Jp?(4OYX<)t>iF`ylc)5qPy9w@qsn8H&*JeN&PgO5`kj$#vM2d!OW%i@-*?1>}%!6Tfp15(5@JY;^W^tdj}DvQ7_%qK|VdRdbSl@vUh?fy_rn!lvgv_bwty7}Sh-fIZ6yx)?YnsKaJBJml)9RxzAm{i;ertuBiInA}6?;U?SuImh`p&vvU&I)a4xu@y>&h*A;Z)1qw-!$t(6&Kv+C8KzKlKVAQ1!+1rpvJ4o4+rX&@pF-d2Kt-;oA7H?M?>pow178zi+wbO6le;Hy`$Q?Xb7PFY*=b<=_z>>>yCaQ_nh*(rKd7=E@2;bV9JmzuP4{L1raMxB(wdQxW^J-#i6o!BG%G&K(B8};|k2vd;W-7cWWp2(3%_fM2T~R_?O<u&maD`<RG5KodQI|aUH@n*QzMhs-vSNcn*^E&r+tl2LsSoXb`y4gjsawdN%9AKbk1^;JBeDBn|yIc@kW$Hjs&t9=Ic+Cyv}q{{ZVB5f*{GqZOj2$|`Gv)xbho3lWcZX2CvaWG!KK6^Bgpx-a`wz2cyU?O2Lnh8M{;*aiUS;rAyxe}W1JE?H#mbPkeA^hg-Hz!m>s-UdbV?ON`66a_^P-C8^h@^H7_(({+;@Oghy#@iMavyer#y-~M5eF~)bxz#2C@&JBtxV2V&jhtf)$|7M!NiU>Ua!OVb?Bx!MZ~pbA@rmGMlsL$u<buQyiO*Ai7(?BIU1l8?ISGfw#HV6W3)#0v^V}hUu2R!jpNT1&pW=_;7y=W4QgQ?9Kpm85nV*-H>!{O)j@=e#S^6fbYG`WxQJhh&`YFK-yj)FpFuOOyW18x{`iszwdS&~QZZKRtL2-q9De;!Cd_!lT3dV*vf7%Oz(ChA9LF)v6$GnAzSOE?NcY5axpZBHMOL8y-KuGq@-hcn$;?4Y(#sLHd>+K%UA@4+Oe{rc*+{2{W3EkDoP7$?$(_IkmGFCHX19IC#I13p+DFCi<_JwkwXpy<>XWpD0(mp4^=*7`1CL1`KM|`i{S9(OjOwUj7Yfa6LtUmRI(26bo$Do|R#{SeDgT!~0+03bq3&&nRvgzeFKj0qbD>GX`?T?EFg~N2-M)*b(w`DT3ydo8a#nXa(+O`$1EWuINV3aZ3v{9Mr{0jF|Y^guZ1?!ZqMr~Qx$@vAh87jmdj%h<cn!RSkviT_1U=(C5!Y7&hyTJ@AdZ2#9AI5Ad3M0&rP=j(}Yq#G9nyeb_wz`p=cT3E_cRfo34j-sP6L5n;jdP*2hX(#sCq?LaBqn4`SZQ0tH_~&GjX|x^+4|%QP*2YQ`)D0AjFh5gMj$6edHsOIk@#>PWO$==lH2iZgOpAkM8)XtkF~a>SUhOr0}XlzwprjBeA`RH&N6o-85xO<PWUT@^(>^7+GMf;oLF<(I_4gIlGef*%DbfPQrE;()aJ?4-Al%M;3I$ReJJZ^M;o-#^taL$N_?(@(7yyckE;P9)nc%>eIy?#av9`Ns*HoEbZvtV6P|s`3dK|(!>hlNAO$c=F`ibm?$aGW0!Xvb@laJQgjA}7s*@H4bFd>tzMtY$h`E3;NCkB#T+kRW#`rdDG4IKbZU?U=f@*=@W<TyQk?GiF2@olt<YkRccD%wOAY3vWAdR*P&CuYq_>YWn7s}vxmANf(_%J=&r8azID2uI@kJ>~Jj9!CKpqe2*y)?K-h^81O!llYYA0ctUptH6o9{Y<*{vpFHLj~g^BNeP$yx$7#`vXP{TUtj=p+XUfLQ$5-Ue0WJj$l4Gx3$ZgB`unh!!HOwnzGNkY^6ENmmP7;)_>`aJe=-Nj#4}DFxXL&&)L07l687UD0c7K#Q%Sp)WTvt6A0Fp@oUeWV6CVr3bf#(-*a!Fw}TidBdfLJdf1HyW6qKZP6P{s!RJMwXC}ZBP;G?g<VR~?woK^!BzYml53U<wzF${zG@q0oOiJqYKHtb$8A@Y=7r2;p+un%c`wb+jLTcgJhzBP{dOSLWrDo}z7CKt6jAV|<kOCYU_XvMY*S!@PJ@$>cPHR0y`r+GFOb$}x|7dYn`6gzX0g8)Q_5rVvOkPUb4utmMrdv0Y6hK?C)7;wF_2>7#uC`|tPU(uut|v369zaUc1-81=hlI+>U;#l43<smP!V-6evQ=_Ki;F8v9@R{PZu&6Uk~$CE&&}Vp5T-|6n-MeluY;0J!A2xRo|h-lg(jU^E>5c{o%ihWtJF%oAfecXHfgI-9l&4VFxvLWs_d!$(1D;nr1+7my_ugj@%-o(5@H9lsm;L>{7<o>^DhM5eEXX8JIYj`1{MAPr@EK)>GzuP#nq$mEQERiKugWIb;IvN=6|;*Ua3K6J11r{rv;hVn?V&G?8j&KIv`-vCH?dE_+7|g-OB@8JmfAe2dq^A%hZ!uA<V5n25zgopl83{0ZMEp)Z3}zD2*}Ooy@`9a*hg<tQqcgu3#`<rGYT5B1dzzRO@S3f9)xlYEPA200oStngg-O+%#83Ic!QTkhE$hxC_0lD@l?5P_Nx*lP^r_%A_pWmOw9Mp^*yBS~Cy+4**M{0$u>oY<Ioj&%YylgQnUPtOR~fSbaQFcQ|ZI4zN73Wj6E0!Lx>@EF07Kk!>;*EJLZv^q?z((N*x>fff1T`bo%e2fn4Jp=m%as5KU@aImYTzGd{xjx;sz63=5~p)ssk47W&{WowM{QM{DC|1kc#^?<e^2QeQ*L2q*xeHUVlBSNAarAAYXk5qt3_A6|p5)CboTP`Wzr-H-n6DS70vh&`SzAirbPu9+2(ysh#(a#K<NX}m&K)*lV?ey)`EPP!bG&9!*hfy0u*w(5%lAv&jJAo&=yzuxi`+k#<v2q4Oi?TaTz}?5-BXFOM?-Qcqe32vuymYj_kmDwnDXK6`72;2VP(OK3h&{;~R1DDo>BkqV%X_|I(cXmrkoX)}pFN;I*{xx-UD5=E?4fF~u4{Y=c!k_y*1wI5OaNUVt0M}#`fdyp$`2Oy>f4AXC+hKUiW^y{`GDFDAFgNDE!?#3T@Pu(H7M9@RgHCm=~5j5hbB|o1U4@9{2xFa@4cXby$Xy<TPMq;M70Jl${vYNntLpJ*AlgMmp<8&ot4$nm#!s2n$77J=AMm<3W3H*PEVtl9sDL%sm+tPrO$T0ITSF%qvG>w3jv9)*_`pC0f}^~r;4C2yxaV3J2NM!#MeQ$O${8{A-FgP=dKTn09~(~>v>rxi6n8U{>OpytH73^27>eN&5v}iS9Pqg#s>A*%D`so3sxMa*gJ`{?*W^V3$0A@A7rr|&ZJ8zWOT))S;6_!i*p6h!1g#C=WdkkG{E^t)!d|^ulU>IA4?^?Ln$^IWs}Jou%xW;XD-Gr;GssfE?^nX<olNWWAL*#G{)}MzF!O=?#5mhV1m>@%E<>_otusTg-2?ADuIp0Ds0PhC!`YkMQQ67`qSh-4-=bAF^FPoktsAcIDtCK0DR<%#T8_9+4+}JmUDofzHfTOE=CoSERB%hTMUH5dtB)D`2<OHYhbx?TfiSEr*r(bbnjNunwbP-U9IXhuqI%CfvV0huSxFzKWi1Jr(uGb`&Ej_#mLzqD881mdG5|st5ZSL&urgEz6cjbL%Ke;KcO7|#z5oQWgLTU<;$1{mXh=4a;H<cGJhr4YD?$l{=sX1k(LP2mEi@L|GZwFz7z9vCC^5(6M^5<ZTP8r;??l$fm-^2KsNmI!r2%sp=LdqossKg;0|fi?HZ3b;zpSd!b?I~+W>F{CMcbQ5AkIBj7LL4t<It-$OLx{EKo0y-*YIjIbbaGH~6HZSg_6X4Hjj|t8=<2ooR$`%pux6G;SW}`X~#*t^@p%q1NVIK$Keh99XdiijbJg$w_&@*)&DTkuryFvs^-<K)szymVU+ZR=(U0=r2GEB~JF^r4BNQnF{4IOD7P<YyA%RF7-KofjYx_d)Dn-SHGwJ1zG~aAbx;Gj@zy|mtpu!Wy)HOj`T3~a8(RFq7=~G`0!v(5hn{AS`!_FpzEJqxiwjSe%)*RFE6j9f&s>~1HpcGrV(k5VZLw^Dw26O!V{;MhCpHZ2X|LOfyMxhs)88`)~XeO@e-(nHJH-?v*#5ccz;R7aGmeq4XCV17_Wtkk}yBhRNEd<L=gbM@gGA%?U_Bxn_z=XV}J}TRTqmmx>!-IL?N^XQ1Hvkf&Zu^v)7rWmpZVIllGGO3W(|keN#Rj^Kru_OX>3o8!$F$qP-R@tL0~!csy*nm#yKV%JX02D`58TKj@y#?U~c8D`W++n}&uApD<84`Z41>{x55mUDPlp`S72u_e>zrDKw@B8%ODir;k)kwClDuJ~WEJ1)duCKb)1D4lmxDW_{*|XD&MO$OEB`Lo;i~6V-Anfm^Jjk6x4u(k<<f#L{I0qfkkK`=V7%>nA;vwa*R7ND`bCy|9x`9hzENn^o={Wd{J9>m_eh`T%b?4)jb+Ww4_p!FruJSK#`}EQnYB&ZH~%lY=DU-LR4z{u~xEw+ad?Nx-AD?LR#r2#7Vpn;1vr6U)5?#;j68BDV{^ZrJ%R4kDUOaTH;U6rGt&BJK5L4GcX?GssR|u*EN)SfJ$~DU7eFj^kio1>ow$TMs=Dc9~LFV2C3EZ&5<^NBh>lL+3qfciEum*JE_%3DXU>a>FDCNDpdTMkvEHXy{41Sdym(mc@=O1OU#pj7S=sP2Z^P0dPT>WfG_L&qi8gcpgZq=egS@W<?`WRy>MqKP3S&<$9ur)`sP26jWSPV-aqXM>37~bcbs23_aQP1ZtTBTkM1-*av4t2i&^S%}tAY$x83;XP=o%ypBM1;dMv0G-5Zr22Fp&9C(%o+~Po=!_ZQS4F9efB-g+xg4(fyY&Y95^Jw?vJC=2kA0_>`dKU_V5@<7RtMXludY=y${T(9I`}$_UFACxgndT_65MjZ2p_phZQpQ8(Fnn1FdV6>BhBZ(udf9r^>^1Nok)R&+-yzH{p1n_rp)7E`5`gtj4KvySgZ%-pUxuj0{iWFojaWz@G|{9boCo=q$KzVdqYE}4bUq7+tcjvMzSFTdGM-uId-)X@A}bBrlsVZoUa;<C$y{8*wZn!=Mh+cveLn0~5jbv+kQy%WSwhN(Wm;KXmO~la_|o+?=CioQgu+Dp;7jTg0aX_G+h*F<AIWBZ+mnqv6t$#S5{{<bk7e)GFf;%l>>HPW3C{+~DpIV$YkiuF$c`<LpuUR@%e3jS2J6g_b(FFhq|)QD4NA?dTA{@peo4R*toXYW8Zg7`fN=6$Je*wfoyu13N11^`mIB9DqJ)9-71STS+a2oXXJ?&k+XP^h=ij3{Ho@<CFsQg~!qF*a&wC*HJ5aD%!uEkv1*iXMom+_B<Kh122zXcVjDQVsin8O0mMGc6x@6+}u?eK55*BfNe;Y45TJs1Jkmp5~4evEWE1{*jKu-_4QX{j%2@n@-z<9}jeAgmBQKaTBdmLd31pgweC^Xy$$CwtO(HrB@C2n~mZ(*%3d2`!swW^p4i@ghoR-kVg5sv@%oCu8v9J6*8+z5D&bl4-s_%$oMK>BnC=neFl{%+v}%{vw|+@b$h>07Z>N>@i(#T^ji1qAW*Lkl6L2C7Zt5?|NOra3F`ZbIL2?l^hjP>)bVK}}?*DnpZ9u(X=^L4mLi2(+qkllBKAC?iU{{j>J-DVQMUiP#`~odOiR9Qe;nC>SkCfkf^a8st)%aF@hVgzC1W8l_tRdkPIRPp6=UE(#V_9z=;$81@7qJ909vf=N8>IM>c5GKXn0ppjt$BugIla*1gb{#-r=z12bve&2C^IpLAwA4od-ec$Z?(nVO!6IgvxsvGncszDoOP?e`w?04jZ1%U`zi2ON9fzzRDyS8x%MK*(at*@Q~$a%~vo@1^kW}<vox?&NrS_$9#HfA;t>(rK%z`S)qMg`bsg+*rZHH2Yk4r2F$A>Z0=0^G7Z)pz{sU&E+T7?@6y^-`Gg(RHbN7$sfp-qS!SR@Q%nrD-c27I@5DhIo+qNEjjjI=*1!&z;A<rM5Ra;^GvBh+uSLd{yqmEYa|&UN=2VtD506H(bp?c2;?*PK~?DdLL`;mhC`zbWPSAc;YGOQ>`OTl<)vcAk;|a#5Op3kMdZf$_wHyY&`)06GU$x6?}E1;>Nsvtt~>uZGKU9X2#l8VQS5Q%z>^!MKFwo|2zV~^Lc8!KPD1CF|W}g!me1fu(TBYSz2TLxLdnlTxMTO&+Y)}?0_PhP{Tg8ck2;2w~!cN4lx}lmOba{M`nU$8(_Cuc@r#MZzw#Tkht%yaLV6qb$!#$hspNj(Ew#^m`K<`SwPO+q#dT0fAgzRILv*nL7o}3alj0mJeBboT!u!AIdgTG&h`bDz$Orng?wkGy3QofFDv$ld|K?QfM&N!`tWxys78<&EbWZQeq{Y?={HenBJ`{JHX-8AY~XVQVrXpZ_>f<J=Sf|3f!!$BgJVezv>huN33}^MWB!Fb>;)EvJ?k-;3F$S_qWXE_OGo=^#l_J)ORrafx6bB8Ef}Sw!+R{#gz@4fC6jcSEh;Zvs#~^pn0nH0sXThI-Cgxo(7?v~Kjn#OE-y4~h03|Q_J?dzDtE@vkM-Jbm`dyexOJ0X@weKpli_6heJ_JYf7`@f4w#JenhKcTA6@n?PX+*0WQpkCz*`p8B|Z;siAmafR%QkaLRZZp=k`i_k-VKYkYTZ5tm#QfcMYYj;=VS+%ETZ_D<y&t3MnDm#Mfj^DgL}xj-ndLK8~7W25aNUf+O+uygG@TQQ8i+Z-KJ7tLM0a^h<?#?KO#4UKDO|W=uX32{2M^84k}i#nYE#6*6uGyD9z9CICqdb#pDs_ijct2ya0!a-wB&2y24BLEpQC2nC>{J;^*2Xe4Fe5Qd$0n~wpCNbCP}XPKZa@GpnXfan3HBmH1sl5qxxVq4VPr!&dNeZ|S{XeQ<wTiGt>ENXe2a!E_0OF5GTJA@;!`v#-WuPL8?1wJo&1It*U<qZeoWGppc*m(+v>rfVl`#t;uvcAg#&GANE$rR7%E=IfY>VUS!ryzrJUibfNBKyRqYaYv&u9;NrWtzUaoceJn>vf-zShdf0uhaja6N4Naxyq%)$F9`qbvwh<W^ML%SYYrVHQ3|NnHmy#w#<|88Y)6_e=cJt383Dj&$bKdF_p8H?|-8$e)-e`v;?4pf&gAS)BpI-?*RYdicZS~p8_xYM(=(Dr)hAh221^O*>q>7j{`@{;CA^#%&&#GFMeC%)()+dDF%WI;LYvTcRQSW2Ka0Hr1d@p&u^Ew;!L}0I|&|l2EmIp3zQTs3Ugjy`#(p=u!rB^oH?pik*d9_u%p+rCAcZ;(iD|;=uX$AH1)d|JYfw<+_^l6o98B^QFOmiDh7XxwHFYoSoFyKjLOFWoFC%yXHQ(FGl^jE3m3hK#N+}|1Zl{Ht7vga{Q4!lZpHx4pfL?N-$&+9&9ZZ+f<AtnK7umazzbqzM7^B;R6g4)JV9<AGn9|oY--_nu`8FvXp-Dgl#1{K)g`+@!xP3d8JS~YQY&(LLMCGnjJ24K&cd9t#bpbJlxeyhY(TRAEqGmVLY#wO#N~~FU^H4N)c1@DdnGX|R|e?QoPCc2)2cQhns(l6BT3w9!ec+JBhG6bTbUd@|K<p;&KDG?O76T@2Ma2_f;p}bqcG^QN`JU_;p&ukT3zLJOs5yDq5zjLYbJxyezS^m#*9@xn<fn_2Vs`Ji`OUKZsSFeO7qt(Yn(uoS5WcA2gyZx>e_b(i$m}29O_pOxbVU>uJYqXfKogm*%Z)xNM`qR)rA@&Xb~zz<_C8X<kQOWJE}HSHC2^>d>9T*VG*lP<qdXYcqU%WkqjE?!ts=_gm767*vW!yI0*X2XtCh*nzwxg_4``PCc6MX3|B~1hG{9aH5}ws$bG9Ig4Wh;PJIWYh85=Oe}@I}&Drh5t7EZfdYJOpo=*cQ2771YFVM(YCI%?h>utE{vmN0R6Af_^VsW|nYJ*~i1HQPa0#wZ_Kumm0;{0eoOrdFb|2;T3VGPx&Y7LoHo6G@^EWEhTWiPz-y*xHBgT5yEE<~)rVuG+SMPd@O0$mBBvlOZQ(W~D~6<;YOE$<Q-onez|nKrndKFpP|kmR?-H;7uPYgOM#a;hA?n(3rmn;;hzK?y8<LgfcUmM<`ANcn1H9`X2U(l<jST)?p?9WBzRea%KpkQh+_vzS~9N5j21Ew9ZTSx=@KvGYBaV_R;}Rsw#3t-aAT4<=CHY4GGe<5yKn_x+41zvR{eEl#fVF3!<HfYI%hWvqO?FVhGYNH%&>r<fJFaV;Z(g6tasl#t^eP9IkHDfZj&wd6dZjW?eupJv~VB$@Qsi_nrwXS~5~9@&_D@X)P5t%(Z=co=wXy(@s1_#)p-?+KbJIo$3)V)FW&BODXi)SZ9*RssXTEt(<*XH34ucP>$nVv5;r&nePkL|N|b2ae>&Ipzmg#4|(e7q(+%n#8AIJ&F2r4BDCWxv~*rKpL(J462(7%uxMN*S!e}9ss+$ZEtEBhvZ(3yE5r+m+Aa#%A~Tu6QK90%IS|rI`Ab@I2p14WhQvYAPUYojar9Gl2|CRb2v6&@3bLB)hUin-sd=#Z^T#*l+e=;V6F#D-RL<Y)c!2`5~`TflSum3M9tACDJNol4dm1gG$#{(6KYIJOlGZInmVYdhdL{Kou7Om1wzP4A6iUG<W%QPt|iE|<jblMXbJRY1`7jwp2{dT<a=(^5pu5zXgzk%D7IIBTWuOGw?M^;C8Rcm^SPEPQ_;U|G2*fV8R{a;zh@EleeC>f<G$^a1!yKQM*T|3F_A!CY|e{KndqG<0r_KSJIp7`%^&#LPg8CM_$2WV6B9pAP$nsHj<Y8CTUKNecI;@SJuQb0KjFEdr=HJ<I-SOr)RxgkQ#xS|&IeBi>@!_&rNjw5ejZf-J9zOSyTRhPfOQpWfqymtw<McxJ1HV_S50)4s1-9|_TpX>uC%OIo9o<GUb56H;G3rc3R#FSQ1CLYYK}sBkjsW#k%?ge&_df28KN7l3j?cF66c-NCUT$?^+YgvQ492{D+)bBf9rYbv<%fW4ii?QR{;3X(AZAY?`2<%y)a^*(UR&^>mFDDcKI%MWJ=|?B;ofR@SfVg*k=!mSw>M%5<q=u2NF46OU#vdekn0>1R-|`(8w1os>#_cv|wKb8P`^4opq8pl%fbDzxQ<SI~hPRXFCYry#pL2x98Qm_(3@sMiNWau-`a<5aB2y;zm-LbQ!UZ{Wdx8T`rGCk5vepce7aTD22f}Sq-H>OI&#Ae{B+qCf_tMCU;c!H=&7^1RnH&Pd+6q#FTGm=CjQV`E8MD#Z3^GQvo|OziW0ipw}ueA3+2EI7N90cKN~aJF=@^ch*+FMV@<wKBd5DkAmOWE1Apa=Wfd-QHWZ@+q<6wj{S1A5FkPEp|z2k5FJ$Ths&mEto5LA{55n-kjNFqlb3ZCFX?(*n~g4TnJ{#19Q1lF*leGE!imG)-QsX8U#<?z>!cVeI^l}RvDB}P{K8=(H<Dz(d;+#OW~~Q970-dl82U!3qW&*THuTF0We!<S6w;d=t$It<juL~tgl_>6hOp6Q&aF0Cm4P3#gxKowRScDWCsWzYK!xaKRM8obfI=B8A~U?dje`-ylZ?-eN0<NA)pud`@fAafsv=Y_d!GnLl<F2%9AfT-y)+h$!_8`r)t6~wG*NdhcQl$tZ&q7yV`RrfbQwpXl0uVLowE75#}3Z_RPchFa`e`dr&*j+|90{H4QZb&%Y!&|cC29Y(#$p4$>>rEouIV~+}FI{m%OC`fj39S7+%JLUEn)pgA~ws5!@@O&qz2+?81z_Y`hPw8x0YtyP7j;JXVa$ll59B5ju+bV3tI*VEeOjk?)m(BQ7I`U7@>0dra{HxnunBwg)Q;>F7tyY^M-~*0Z*@h-Z`&4RprAbMRn!|8&bf+2r2Cgt+Av=OI=(?R&1Mrag+PDfuVi6`hW4ryWhIosAz47Ut)Qg~65;=W>z^nW&#-swppAic@Wbqd7z}I>bXw2(B>n;fcH(t#H*upUH7>^mZ`hMYWUcv1s^epsdQ!ubCC2w^Wa1(89pbGcG`2CB*QFNQxBr4e$_@3fHl(+Xq%I%y+s2#_+XDBJa4)D9X#_>lhvRfQHyi>!<NlyM*FOX}cT-&ur2VoH7YGbhK#hFtl%sd(cx<$hcK*D0<q}YGu}X*<VA3Jfr9IEG<ZpJI}~s19t#~g1JLotx(QnCn~M{Z_QQ!F^qvoTh583rRqhT9Kut`8Ci34klMD~g%Fp4jHbC%l>!ytz8q$G-CQB7KxNVo!;)d1tekitNJRHb99G;wci9C@hBHG#_FpDXm}C~1vI7XTq8}(RL$=-8zLAdfFJm|7!3;ciO<@6!enRdZw`_xJ4T&jPF;}xA2<9u1+r&(1%AmRT-(V?L(lB(9ItIaud+c#H*plle$X_5h0BozE0e|i7-uY{LY(?H>Z%q*pm4jAn)kr52YW8KkK$5L{%0Rqp1MvixY4v3&_0xXr#ZA)J5A6y`dP(un$wK+_?{QEb3!tcWjgP`Q%?r&LcgUa<eXu0*pif~cgfhGF;DX{i-3Fp{$yQ=xC)d~FV~yxg(X`bDD}CT|(TpPe1wRS}frNw^hF{Mb799U0!u!7T^42*y<x~|3$~<U<5UE2C&dLNbB(+Z>Lmgt(KHkSscyh>`bf=dHiYGqaH}Ku7xjx=|U94JJl5_lwCV>B-&=3qVq61i$CO+zKmwuK7dfoAU0PFnAvgfMFX1j=kI+|piO-<@0tjdHzgz9itskMg;Y7`uN#b0%TjnV_a!Em{|2`t4=STsgo`7tNyfEY<X`(l@~KKw+regyelhulzrJ*YBaFNhTQx+y#k073V*XJ$UUtZXn9z`4%K;5hejzf?oSe_z?c<MUA^L#TYddqte`eA8Z3bh>c8*mMi3mmXgOPR`yRa_aYbo1R!XN)KdI`>@$o&*5{~qSwPZb^K5wf_0LG7)E^U09SR<xQ*@qS$rQ0APRXRe<rlf9u3F!SGSyldSRV<md6I>bP#ploFV5!|7Qi?*UJo^{zWl@gB#j!1yu?&5vlburAClYKLLXu$$Zez1NCw+yTNn2p=1Jy42GOhNY$d_9|02i#bvq23!9bbys0_>;0o8-r}2)+uYEoKYlNXXB-DpJpXd6EJIX~!<6|7)YjsAG=r4-~FGdo5kXl3PT_>L}>vtdieF6?9UlC_%QkW@ggcD3j_RvM7Y24GHurDj|>z;r5goHV<`nU&82PnaI85~E$s3^XVHYbRbU@hi?k;kUTYnmW1wFgwlhU*T<!X*Iv8Yo~3M9@M3b~%e($`*0<Zp!rulqWamW5xH~nqa#}I%Oz1yoq8=ftGgzi&|y6S0D0YccZV=#KtB4&&J<=*mfMONzYCNbdaHzDZ5B$CFkE5^W_3X-Ia!JZFgwAF=t+as-2UfYtQUtt)OT-pcw(>h{s*)vH*`PaCVnSZl*#8z_yHx!5@#Y;GqGm^;2^1K07)3#Snw^z^K<uyS8%w@I7=H6`(M}Jh!H&FhGQ^xchs1@7OOL)1y+&v_I;|mBZYg0~X#Rukl{gZ~t&CAaC*>VH!8i=S~s#pitk4HxY&Uav4a%JU>Bsat#Uyvq{E#@?Oqb31*&GU0D}e!q)Ey=m{yNi9;X?ej!E|TUE`h`qk$9bF~Z7;|QM>L8h-dQ;P9t+!%6ruw2^#H!dF*5mZaZr!_`Ma!bEM6wH~mDf9C!IPbzEViv?IR!U5kVC{Kr$qK;mRl8bzKHa?viA5iVu|DqkB?1+-ORnV}k9H**FS|2`2$8l`WcQM3L_syU%j9y3@5TJ~lcR9IoN|Bcu5rc4=C-g!*HBTi&b*IPT(w~Tic&ROvU?X$!Q>f1a<HWFjAxZmV$<z1HquKG9#E0TnZMQC9h=$7GgFl5Kd;}M8)WKUYN-<xPCa<9daYH77j%_kVN=-uc+%^`_`&yG8Dhb^BkCDd5Wy?23lAc(_in7Zc>OL_1yHUAJm@7M2Ai?y-e<}ci*0uEWB7bkXc!^(f3Zrf^uXGUO52C?nAEuPkM)7G;OvQi6j)VkX2X}Q+RSaH6Q~^6cAFMuS54y;jM~zt;!I<}HzsZrFUUEWmtiN6*P8~PTYXjq<ddIf^*A2HPW6a4lC*fXz$hO&Qrmt_+m@Ij_D5=4`|sUW`m!LHZA7Be@29Pr`8h!4J#DjV(Q-hf>)L5c5vV?K8D@(hR&wM&@_oK@+HR;Ei%E3I>udafOxx|tOJwn5Ci3AyFg4}$n6{EnZG!E+a(zsCxdfYbHH<jnBj2oS9Eww%C&u8$DVTRsVg-d8HiU4=0922%#VY-klF5k+0xCKECzfQaCbsS2&>|7#@@CSN=FE0@vPDxBqFUO9k==u9?&X{C8;^(gvC{0kz}yUry5wNNe~6{^9!{Ybg9N0$!Mfw<W7C1CEZW`d{v3yO-E>HyQ&sRAASB>xbhB^x2}OEOG+y@_PKLdW-x~raWMf_3Uh@R>!N0hNE`S&JQvZRYaJ>mx{hDF8*+}`Fn+^BePo&PY+U7Nt58}PcB8><)xRVY7Qu|3tdUA`s#x{at=wCUDB_d5nf27iaX+M`nqo?%%4OW2wjXW%TBYRlbA31IlvF3>^7vDc-J7szBo5*)1P`yaSu4hw0DqYuJqR*sW9)E=sQ6Z7x3rO4|P+CYkZ6XdxV1Np>RHjv?QX&IUiRxKAp+=Bu+zTTxc#<qIJ<0m@@+bZK7o}B)UML#in^N2f1tI?@Q0=}Xrx4d2caWBOYY%3KAEqHc+=XXgZHICL|6NGV))z7%@^GCXq_WEqGF=fknuGRS4px0AfF5>M<{mN9#(Ha0K#!#`pqD-EiLOP@+&9DK7BaSL<S3|{ZR-Nx2^<m4qK)i?fiJ6yH}IVV39&IXo9zV5&1{@ViKv@GJ3_{r{VgZ#fH;R35K)pLKO;&ZZhTwB9wa>tGsSFiTpJHfF2q&AND3an7tyfHtm&ge{H1-KZNl-Q9(?3_Ppi-4vuLsTPvSbHi(Cqq=-^^mQ5Lb0YKiYXiNEju9_s5jEDF9SB+GD~#$<v%bhL$y$QtNFB$0+|yn>ifLMd+qq$j9B`Vrwg(0_dmnL|KkqbQvh#Jg5|k3OTlSi)n|6Wc(mA7%=l6T1g}F?8=}ENBJAHdjicObcFzHAoWv9#UfHcGIDea8}PbF9t{BV5FNU(un2004T1bMyr>CtV4_ShQehkE1Xr*B8^M5szo%y)|Eg5`hgIctl}Udy*#E_p{}rq%<qZ@=ZHM+TR(vk^Xkj1TI)tUHO-CD+<7{R2f=M55fG~ffdtKkckOM6v0Xf>fOLfvleWh`1FaFT1xT5o1~5S-A_QWj0+{`L2pLjInb5UkymATAX-^<l!L#n_ny(%oFyLf)!cN#U;@EV|gzR2vGQ6hEV$_nD4gw531lik!AD#NzDNE^V+`iH(fP$=T<+{kj4a#z#9+&cY!uCAQjCjc*bDt|qt!pzlBX?~=RHgBz|0)w&Kzxd1ANjJ$8V|}$H>!W;2I7DxU(xg*1$N9Q1{`bR=NJSTagKqTstBG{Mgt2?T%N3!9`>iJpMwrSR2i~#4GX)5Qg3ncgVOUXH6r)Su*{7sc!7Ho@S=v`z%AlHxgVt4WVrOPes1am9R_R<G1h1eXh)YoZrBW6Ew@nhXt9Ks2JWuOM$%>^8M~g^0<U)Gc#0T>OBVun_VQMs^4Dmdp^_gczB2mjEn?qRh3_2LVb967Rm+fIb>U8Ca5zdBF*Z))Jm(J2U7u#l(jP?KL@vfnq5C3opVh8usZzw4ZY$Q2kP%VBgA#iM(V9Vc`U4*I4AwSIn-13=mh`mx1-G|Tor6hp=;#og_JaY3kcQ@o*I4xV3clmy)^LnrYlu)eAC_MMcz+}d8xx88x-2pjThq3Y$^5O|0=E=}vg6kcUuFB2PIEj65Woa_NdWo&8<u95mKlFV2ysZ=b(am(FQ7IXC(ZEdEJOcZnnQ7Igrke|xV7Ti)rv^&i--=(U$q+%WbJliT#}as`{d*+PdGEv3F1YyAIf;r@O|%8AR$ArdGndbI0QLs(6m{%d#pW2HtQ5G1rT2Q(ml6%Zq*n<f~u2PhT2dq-p%s{ohGQRjnK5(B!BX2y7A#q+19xm-AUu^*iDNBU)b{rVh_BnG1~gX#Vr_8cHL4LF4X85SkN3t^0DE&4Jg*Wr@lOSjI{9~y~yL8xY$`l^ti&4nf8TGZ*ihy;ifWcUNqbzOo__7H+B#+NPSrCwVwO_@**K*FX_AD-2UU4_FSJ(aHdqU9tg2T6?gH6N6&q!N>r7W(|&_pj#)>-Isa6ES1`$~;c`cY44`as`{cP<HaW-o<h&5$Nq9aAu5~r5FZ&}5JbYV-{YnDTn0#|{&9y>?A3BxmetLXL#q&e;g{PMHRA)vlpl~Hy035X22oWY@HHK;(sP_CrR*l>%nXHma*0|bH4`FBQ60``4VQDLMq7aSQc+UWCD@%a8I0FcWSBUP2wCU$L@S%QXur9oZ;KR2Dou=D#kIQ<E=v}ulY3+JcLKo863w+|+uNZuWalw<|mrbN@gV-;Ot}@(YUzpeku`HC12JMX{cG9NlUCn7>0tZ7!n@)p;Ho<Lgb<)h%<<&KnEr}>X7@?u`3Q&`JbEl1am>%3BMtz!%)_7`RCI~~W*3cd58<5-u4yaM6hJVlR-M`0nz-KagHa4_Af<hvI9}%(P+gKE6x>k*JKKYo^WzZxg!p|=3tuF4S#M?td$9Z)#PtG8oaj!no`zgZEMXFem`5cv4C>%`~2l|Q6nO;A=*}JDWw#Pi<|HRONx-b696YU0cVTeHMK&y@XOo+Sirn|9|QQ#J<U-SwmD)9RTJC!MB-v^l30CCQbV28^C&`@KfwgJv{zxO;BvJ2-zE;W3C+o2ypVM#Q#c^m_tMo#n*lO;+YqexBhba9;G1iGV~7TAAMvh1ZYi~T_F)dRB1M2_pjapQSHrE7(g1WjY8I4%2hE5)8Nrf7EECV4Oognd=l#U8Fp+(-q0j}bF1zA==|B++ftzWG{(F@@kgbu6#iv^~8wxN2|3;c=C3`tsH5!#)zkm+o^+;fWrjo=no`0(?T?sUe&qRAhpY;habSpkp}tx#U;S5)p}Au5qvhGErE)ZNCf%wMh0rva11HwyR+=i=K1^9GVtYMq>|XX}l;mm|3yz46?PMI-yex1Cgpcln8&z^kmL1g2%R4{$7+xR#bdY)~H5A$$K~?Ye44HEaz%NgR+WjtCHstMn(-g4Q8#05oH7zz49p@dMHSo_rWz`DbaHsb{QJK<*Id_#a+u*S%su*f!p9E`)c6I+FFZ3HrXx%1lo!^I|u(r7dUPd+0b!q@l7IURk`aPaD_?Bi62{M`Y#8<*aC+^$B^968t#QNwsLK12gl|xLVDqpli)FZj3yj$AivEi=oK7_92?|kH4#{)r`f1{G%|Ow&uENcY7jbL|2ElVdNS<hO7p!4^mc8pa9r2_G0j=fwkDCefqOL?&h0>UR)qLp?+#+5+j2Cplz`LTmhvJmLP@_#Qf}%(_+=14iTH7m6P_}{0l{bS3hpC$<dPOyfOpJM8V9Uu2!o9)cC+ydKWYStpg(aC0Zi4=bd>ium@jLAxdjZumA4W_1J*CH0+-V-YK0S$!YEc7rXzN#-11sk(@k{ld=Nm$l;T{DGp8Y~tm>xowx;lPe?rKTuI2NBCN?T<*B=CvU5xu6_a76F#TFb4m4d>TEnBjM7O9Z~#O=AHOzNUv9EhWul-`i!WqeFKe?eXm15X^>3zzQaxPxybK;kwIt_rUNr}sdvC7%l6jLU$b=Fsn6qU>}1or=oV<N1`(d0*yYvk{mOH?$1UUegYMu4BvkPJ7#MZ8ufTAE*zSJQFsW%c0pX;y+~SY~O+xQwTI8?G7D++X?MHBQkQ*(w6Vj0BMqTt}0Gw#os^&ZFb$gMkeIb?1B_$%T*j_SP4eVCYD<~8Aqssw}h022kmPN^mk?bM6BdOKALF~_xUC=P~Gz68EW-lFPxQJrByd%@ky%+%aCydp*QRYqcbli<#;1134O#ITqhW%Gh<sxYt<mqnf$s8Kf;ckI>=d<4r$22ATaIe|MxQYdr60AN?_?9QzckQ8sgi}3!e>&jC5WCXf<$h6^ku-ZRIB?Y(qTU9(_`Yz4fb+f5Dz1UgSbSG*!csLCVaJY@1$iPjFBFP+T8$AfgSmVJ>HY+bwS`zNX?FsWOGZP&_<p2t*$Nv6}%Fry!8rBVwO-lUH5yDCE;W08}}`r@}B*2<R$B?ch2;p+o^5BT!;H`~r0mJejR)JH&9fG|)8F12R=aqEqC%`>X;h*@J3IWQ3+#WwZHPXXq;3N2$nrm0Cj7{a?n3k1o8wg+V)fe^9=NxG@=#VSJBjA0K^@4V?$NC;+Wy(jB_uN9H}%UjAr_;sEriY-Pdft_B43`U}sAMVf?<89o|asWPJV%uSM|?=1W3Hv@;5r*t#RY|(Xw2?Olu2!wm0siHc99W9SY7&{09gQ&I+yyQC#+&9)K^C~G^VFEPNWT&6oO>k0@c=>t7;^Q8?B?UX60JoW>CN5n`WgCr(aO_n3V<nY|34&=#g4tN!t9ahfSUPkCuJt(wS`_6N*FD~81#{*z_R$Q40(7fg$HF~bb(f%U2YIqSXCO}28@R@;9ItwF&$w>uf+G#Lwg<sHh)In?U{{DD3!@@U#e+3xg`UXL$x;j5QN!3NPK!3*DNfCQa^!J9&x_&pPK+V5==#H><eX~Gug=k2tB~}yhOD&uL)*I{>!3imPRPJgJ$KOB+WCzBdWNZ@o?SgCrvfH{%4&5t;4>4aTAsi&u-!C~xw5!4Cb1rCGzwI*z=Hx6*xVIKC5pN}RjMdL;KTO=dT6WQZ6T4v$E7)M`lZwQ(PbrpN2i1sGM+qwT$07a`n&w5e|Exc&u}SdjIRY=U4NeYWOWS49CQv|!d-|g_-p0^+&32LNi;De@T$7fymPV?QS1Z;J0(1o<Z&B_>>EFfg1}Y+izy&j<Ew$2?`Az`i15Y+YVGNp&>LFS--I+1f}Y0IT&yRo80SSh+ohf*QCCJ&?~&nLPnq+IO(~AZtY7qx7^9koq(v9so=2XODU|j3Z!UblTK}q4CxM1+Li$OSu{w1A<w{{k<Ed<)HCq5BZ;{|9C{*993NNv^HJ=GSVYIl<@$9UFHMqVtUHOjHNG;thPLKvx`@I;MvqMm;kPT^z9QiXB*`H)Yt~t^@RZ~@;Z8b8W=U8tct?e6mb)t5E)qll^!8JNSA_n6ru`J$IG?)#^W_w9R48uSYP(FtJDXiAEo+!na>58vqio((~kdS8Kf5RIW++Y<_(yUMH=jN;^@s6t{L#|kcd8A)jSB4G)_97)gP+IAUxHlB*^BPkvPkO&}2@cNu8eMOSsHk0S4CokL>9Mt;l7bg(ZD1^tFT1IUf+>4b4R-SqFXkyMjZJ&Yj?QW)n~x1*4~C^unF>vfnQEU=$?>#*@zO~fdGuJPGU3n+vnlJx1S+@0Pf30KV(z_zFk!5*TP_Dk;rJg~pw13J_rS?c8)|PT?COTPekBo3pe`9F6Otr*)!ziPA~EkFTm)ypm(o67n=&s(f+t{u;OtyP9Qg@4Klu{j>(%t^&2J<Hi{;_GAm~=moODALaW77*H7ifVN|l-~R;;La5?rjt;+?A`DF9WI;Np|;8IuazCa66H$LTeCs;zf*IanmM<J*WNwO``YwU#i8+^eTX-?#@{SH@dj?IV2x{^uxV3PM{h7uLYHWZOD3Afj<4nL$c~=8~Y6Z@ItNFvb17z%~KxW8Xwo3sp?XNy@!=D%30tDLWzpt03uM0001y_@vS`-ijpD-UPlmdN&4rZe^2a;XIksUqlb(2l^k45l&&23w0=p;NxY^PTp}nHeA1ryx6Ny@aQsl34R!Y;2kS^5IGs)M=%X6HUAp?$_BP|t}j<D2^$DihI@1}Nhrzc!cQ|I+x?1eUM;FtDs;ke0a3eeo`3lc?MFXT0S|x6ht!I8&EP>A(HEt{x(+xzE{}A}Q;7fVfJc~YItoKnGj4bF4?^yry9o_sm5bG(H)Jg3L&8OW#)zw9er|AVu6>=Gb_L#OauTN*nk7@?+eE|y%yT249bJ*%1j<YHX4gJd-s<Z}<4FrK5>97u6yP<a^m1xkkX5CD&Cj@kLEZEPO_w}(Pv8Ktc<u=<gqCGV{lt8e&H&`l*Nd(&2Wn#C>fTg2t$(!vXb6!Uz6qwo?mjpgR!Gg|HGYz>*=-HCpf}az{iWR@!9dPj-!`nm0`~-#?XdbVOWkE^`dA~r+<{C*;cW|YtuoZnJypcHoR=1|Ls~O_wW@;{yg=p!iH-JF@W(<5moq=il>(Gv+5YJ?b%-`LtnDUuKuD~HiJtC!O0UVBl?Y!fO6i2@fT3#0P?+GtRqG0s#S8E??4195U8iH`?8$;yWgRdP0flani`SwD6f()4*0Ya}E}$kADu4x{%rx1$-9N`}*?QDU6huGz=TIPxgGYm0qF-e#j`+;Cz?*epvfsb(IE2yP7_J-gPw3z#JTH?L8vftDkkelAPELNZM@ue1=EH%bnS;;)t~a6xk~W%PvON8cA8xu(yyaHNl~c5_OT9@!{MVlK&Ep#fbTvisTviRZ*19f#`YJquqC2j~DCb9;Kq9DK05Fhk)7B0YJG%bG5rqoN?>8$!FOr|+UToteE125lX=}aF7JxAVymY2IIoSQWH@2TGTWJQJWMbmdoqbSuc*jSyqFYpOrqWGxD~mnj!`>plDby$FH(|h#U*5;vYdFZS3ROO232x3>mO<rrQOR0{hD`W<h1o+Dg|<_I=oBL^5O&7vp(nu56#WAe;5pfEzJPi~Bq$z`N|CVU!y&wy62Z@wg;XyHdAX?rb%M4D?{_f-5t{X<>_vtBOb?&SmZx`)y=XIulmK}{qRpg>r}R`PDk%zFMpkCdC<t*;M@m6G_l^ECzgAylfdx@_A!jTpYzX&g!`wW2hi9pgbhNd1W*TVH=HCb9=8<-iS3v_V_RMRrKSpf1dl|dg<)7|E{`Wf6Z?Y?C9_VxPE42jaE#^~OcykZnhBwVSJstY7+^J%Lhy;K9{ftehlGE#zKbZ=z*BS8&yIv2ouH`C(ilgKY6`Bv3!(PjqXG!m^3O~;gjYyXfCmL3b3SFYgM@{2agtKu$s1OmNChh+RJw_Rmf+ICkV(xYl5RKG1EA8c`$C*T0f6wE!y8x_~0vuezP$(?%NS&Ne+BeMcb;7|$bYW$IVScRLJ%Sn|4NKf*iRt!^BmJ*=n|d2Yc}Q6BUUa)?XQ+&3=57x0IY62D?E)(uE@K}za!Q(38)=o)w`@O6jO}we^?qIL`U`BjtbHg{SogNtqCu$6w03Cxp*7Y8$X6fS$Qo*_!;t&x3bH<AYvr$l=x1pyIxT0XYE?U^(vm0?J71zf8yHRH-^|w16(kRtU6u}GEAS_?8EhtCnB@q_OW4-2Ko9^T?Z2LzneN-Ek}^I?fx}J<lvZ4KZ_x-0u|VxsB(@@3P2$1?Bkl4%XM`((EE(jOz6^kq-JLVx8sRtWR}S<nxn^&7jC;1UjuX0!XD!X2h9A->*SCHf`tQv(t!a;tN@cUOT~#}HHAFP~x#n)wC>^$(nf#>Rmrwzo$x4ULtz?ue!YCusY(#@3-9W&M@6TD1&KA1>XNzviLw*R|(o@wGQ~YrftI^y?qZIx>GcFUwVAKg?hPP_w2Tw&QRT&5cK~>wchx_NKQY;vGp=H+SY7-aKaqb#rLW3X#;c>}Q%X?U6rjv|%M5-*e5JbZJya<{)>=nCB1c(~pls;>64D^-5$XKw&mMCEo^OW|pspQPRA%I@Gyn?Fo#($H*!sb%v>4?Rq+s%S2?iJ;Ivei;m??A;-GFUN{xH&Z{;`!PMzSE905~H-FD8%^MPKgkk?vL$kUAYu5YeRAr3r}5-{8X!nPx&E7Ac<%LH{^Z?AKMBId4d3ApG!xbrFh+5WQopnDb%J@{_QA7H@5hk@@`0Wv<kW2Wzqi4XVJb7Fbe@G>9-g*IwS*W2#S2hq?=KI4$A}7R|KF|a8`d?8nuRSZoTGUQca;u(nC<-eT%{OstjCGdiiSTbdL=*52zwA!YTs~58e#Bi;@I8YQu)_yhFv3{`TpeYCL;p#<jI(3Z(whveGs(u0BNlWz)mDiZsAuu5p;q#o)aWIJi^f9-WkcroYJ5)@NR#NyIt93o?R=fzd&Mf&Sjx@Ox=AAQjo5<=L`AWa#q%Z1EP=3SJq$ER?iz-1jp{q#NAWU@bw6yW1EWaY8#PS_!VM3>Iwv$ppov0{AhaAf_*6NA))sOjvyW!EpCxOl7G!!ml|f8}ygRW4xc#HD-8+wmA*pE$@eJ{#`=5-Te%q$fng&&tWy!{NYRRZ9|ODh($sXl1A+gX$G+y%`|Z8ojRSF+Vq`#4miGiP-(jP_6Zq<#ecQ76!W^@+z=ZqMBsy6zD`!*GK0*r?NJ&hQv{&KYQ)<6w}jVBI}~YAA|iC7&6w$SII`h}Oe-nVfvo&n-q+@Mn(dTNl7G=n#Zn6?4!AJ>*fKzO^I<HVS#p#O!SRS%6<Z2R2O3&zx&IJ?&w;X<YxrvGb5yb2llLszQ*R^TtB|&3ZuX3f<Kx;J7U#POcyB_qeedk^-d(9Wy4FLJ0a&yPPS%Dp*>NJm?aeDUIabZ6rtrUDsviZbozi4Qay}@E*cOi%gqdle0NHSGh^B)noWuu_h?T@C0@|=ZA36YwR&7k)Wr4l@zXt%;Hmpz|q}Tt3Bc#{wxTrH(Sf19(bTp#f=Vr>?J7tm?=`9lxvc03K>Y-{%0s`Ry-2slCnN0w?iz^Ta!_I1gHc%TjY>@DHY`g)j(I7l=Pr{Qe@M3U-Z7ML`QnXip2n9Ql4i`!>?Jk8a-CU|0&PIZ>;gCZ)b5gK(6h%=O9D%i}NKx;?q=LQP2xMw!DqF16(dBG3;hh^D4QaIG<2Drf{8JU0rh@@;{5w(6I+(JUs@K|Da>AO3+TcKWBBg*E3b~!3&3g85Ju$}7ojrdX9V%r1oq>4B_xrNju{%SEj6yhY)^Rk^v_Ke-hbFp?>wC$j_0JF2VUN_n8Yp{LIX>QaJglS+d~oy3&Et6*Jn-@8>@UCFeKe;x9@*`k+lHAr+hQj)y|zLVhe#Tx3967b8adoX{9S?xh9@x$O=8nT0ssO4Jd-t#XHFX&^?4+o_5A>3QV%uO{FaiAg^7ucUgbA&Oa)v+;X1tEq{BGO35PjZqPHfg%ov*zHkUe&a+r__YsrO$VIxxkk9(Z}gSAfbSq&ZclY$5saPC-gF{xuEqNU3%RSb@$tC|zZZd{-N$ed6&;W|4<VmGSe+#xd*8N@U$a5zu_L=wQ-SzSzKl8L$Pr^LOD%xXG%GAAsEpaB7T-Kx-`yq_||$HZW~opqskbK;q;E*ldQI+4j>DpZ&rh$Qr}bS)><AJR@Fp;L8AXgK%CLlB^-wbVyeH|Ri~(+S{08r?QHC#Z|k@r<J<R!l<p$yYH}Jx}YSY~NvZvzzX@xxg4L&QEEms}!LT(*cfkU)R=KwN$^P7Mdykmm+BHS`ETz(>dm-q@2>@3j<7#1!qCs0S*T-A*O>^A1C+zIb>T;sYpt*zSlGy2?98*2>QOoZZ7|yd)yxIQ}p{|iFLlg%G{RZS?^t#!tvcjY{-j-KJ<~nVk=(U1=By@;w*mA3I1>U^7n)1o-GhjSBAIk#{X87&#5H=QMUaUsZ|+@86`38Mjms-8%O%>iv6*%srw;AN!b`j8LI~sM#R{5Ua#BgV(8>cx&80nbIx$3<hPA6dSBJs)wYMtBZZsY;ll6B{wufB-(M37=yety>*T8YTj{&&&Qj`cK*`eGzBhE=_Y61IW039mHVEIwmhY>h8*uf(5^#zCzBXJ#|K-!y*r-4w2m|qEGFOF^(;>(TRfH;#1jJkhsk)d<GwC8t9OZw%|8bk1b`hb7)scv*BPvABAu?jE`lgr1J|!KEMjsAzAGVy&0UvcANJiHM`*ctRv5Qhr2^q~$87xCteA?6?Gzjm!0-e`Abj5OE3lSthph!@QULr_n4b%*V=8RIQ+suGGc}()r%v8wj?VM1+x6I76DKG(-K>HQ>!5xgv`Ze`-B_Ivfiw-te@I|*3OE{QuO0!f^Yq7=7>{;ZiwW5aNMm?TqkEbK+!_A65HzElqa(}Ni_iHF2<IZVUzAe4|d38z1K)GvQZ?#@4zfQi3KR^m*IWvi7j#!L(j$X4+pSb_Er{3_=75Z?b$DF$w3IXE4uA1q;$NXG%798s`Y%(;n!-`dy{@9g?iX)*NcUd+&KU0`prNW|D9x+~F2sx0-m8i~ScIfB*O3cyC&}puySi7V`Sl-ff{FRQl9>sDU`69nRAK&LuIzG78W#|8Ktmj^h!ACjbM@qZyvTNwBHExy9EAqh~9>hGmKD<~L2ndIM=6^2R8!r(@g9TH;z;_mlrI+kbX)}<Ez9o+?38b>YqbNX?<I1u0hU*&kzv!4fdhF_(!pt5il(+C{L6H=X&G~<Z{#_m=R{AN4wK0)!ON8qpN`ivjU_(Vo9Vbppa{H)Vk~t=%XZBFHo2U!IykM8jA2RMj*?Cx~>;STress|5o8hiijUsrnrnMQ3bQ7^O5v69O(cFxbBcljbicn3&vXE{CiZDko?~SBe%SMmVqt~zfG}@qH8IH1vaFwst+Fcfrv@~aF<f|WsW&A))s{x;O*(i;+YB}jt?Tn^f@4@x_J$8SQ7Psu}TqV9&@$K60-Pit*TVL~Is1aK4q;S7t4?D61$v$)n)pP6Sleb;{OKj@f5j<XiDlj;!4oXrlh6RKBE9dlG{;h9Qx3W(ipKCiU=rKN6rq#BR?PZ1k_1kw|kgVtyD+{~h1-c5xE35&j-fHgm>pN|)3um-k<+NOjEn?Aos+`wL@s@*FdXce-q64{$oo|xYuEQb}T5jQiYvI|&xQmO+>n6~y-R2q1D+hSKuc3>AOW<N^%d_}4xtt_A7^mlbCtX_<^kE$6PweZjuuTy@=+8pBZj0aTz`vf|H5VU!-c2^g-6Ee}ID(lBRR&`j)m#$BL6n$E<mf}+-NP%VAm#fSKOVLE!!XC!+&2E5C>vy<0s3+(`}8lDxIZ^Ew~E=<NW)j755@p33cb((vd~nYDc`zQuA6WBs;d~g$^GwU4S~wumSuY#U(?o7!;KZGtC^vK1#RXyrNx}sc)6Q+mot)UZ89_@wpk=iMx_{}YD1a|Xh?IDp&OEFD!;xWX~SLGvi}|)<5wsdV}9R0_uNkK%C1Ti$|iW@+WF*?MhAIUe&s<@Fps^|_LyR<^wyg)+Mr0YPyiejkx2vskwhMmq9h6A4=oNU8iuwm=P?;IatqQx`{r?;PhMFrki7~aoLZdi_r2=LmHy*(>0)&IRqQTo)}$XMm5}#A<w}a^u-QK;@n*`Jq6l3@-AfEy8{__?sKNL6C8_&o81hkWk`a`2u4v$k_S>HMN8rv|rX4pYutC>5aF5ZTU~5htZB!@YnvXmvf|C9n_z*<C9Tnm2;_Af?D5ME;aut;j;y*K=8*xLQ<a1U@ZZ`2+MPXGI5yEgAyCEYWvSgv;Kv52X<i47rGo|9kKbm-^%<Bji=~%2+vPv<S!`x%SEJ<(^?ar)N=LMYiCw|!wIxBLHVwBF>({m)2(9*D*LLc~KCtb2&;jBpI?%XLnw{jBIwW@M9Ow$4;Ub+I%-SdT^+<8q}{zBdlL81_mcpU+thGzPb3J+>dQ&6dZLBp7h)v>kl9&C8+tLzH*wpqoiy$4^6d2qu1N%u8~V;Vh)@?;k{O*h(ox3KiH^XX=lM{^%L3K%5S4QT#=NkWC{MkqfO1o|O|J<APOWj}+QfwZMg$m=Dc|ClQWgR#tE+oB785bi7(V&0|gZ_5^27#Y(D%m=~EPV=z^ooL~5qC(olegd9kM5R@J+#;*=`QS1mwGKHFVgw-|4~f+V2#4#IBv7;}$qDHj?Q;yGSW;y?nXzv{^4`SbZM~oBk;kaspEEq<Nh)B3FV(qek`tJ@w#Z$$^#Ge#`+$@?R<%N$-a-4-VcqTR5!ZY!c_PbokfHwFLrpH=JRsGk1=fJM(>#OF-Wo)HnA!b(Ot0zZjHy4t|KEdAaD9mu!adeJzhOjheThK;!B0f<aS4D0a{+M)rW~HVqnWF7V21OIbum{0M%pAGyu+JI)By&<%3{gRRy?~?z`T7o0~OGt7(M+d!%tZJq%A#}txFzTrY~hZoHrK(X#(oMGuovlGn&SGSHk~LZxvfa)Zbycp~yIBjbr<t2U2UHXY43o8J32q2SC7fk`H)uz)hCDu5uELK8#P3ExSW{X;yI^FPR2%FN}Hc%A2z&*nNz*vahJh<EfURNhGD1-=x?WqCpsU0l1HN1j5p{8C;QRC8Q-@?Uc<2hE?SJuY<?CQF2AAcU+PVMCOxppaiKp$12%Elq2Xt`-3uMJoH~H$QB_;O`!5^&77^{>xr_-&vIx`pP}rIgaLxA+Otr+=1V>g#I65iFDqEEc{W3YsZh$_fgIL^my}*+JPU<uL?aB33FHuV0-hF!Jdy6yn{k?hG$6;GIvE9Hpl@lw>`tZWmtx<Lg786Qz=7VKb#1qhy&dIUhy=zL2w4oGaJg7#P64SgHHD$O_DyBory=eboq>-ifaR*%`vC{bi)A3G$|8bDtFlrPjmy(O@mPBMHOj|2(mx%I^Z6wPqV1~#RK;S}_~E5>gguHYeLAH7`c<<Zj^1jSQTg2g=SBGAf~Z;SnQY0<QVG>tQX?X_RFon;J=liC2?6t*Ln+h2nr+;p?49VD9I5NVbd8Sh(U9SKF#D2vzeVu@Zliis8Fg+nV8pp^8YfkzUy{xP^-`r%(o=n>zYL5CTOfWfT7<t4EZvn7j92juCFvz?=mPZl7a`d%QS#5g|E~h1x3p}yhtLCxSNc>9k-CV82|dVgxm}4gVI;oKRIJV@A~vZo#_J--cHGv`^^9x<oBQrT%hZ^m#3K;VI@$T*n=I%0Zy9&OYr%QV%vDq#)D^GPY7|`cn@ayi;lj)?uEB-RGTLruqy2e3O;kspJ}Tuq8DYjtwnoT6aA5pGdWm2RL>;1}fx{~<ReIto&?=y=^dQW}c}@p#>)$D%a@(9#X#TCABV>lO09-qg^(1q7aYi=eXDwzm+iI^VYDUO`f>D#~=fpxeGnoNK(ov(=5tf?%iNBc0v6nzJM&jH`=vuy>3XF;ET%J$P_X6ekDm_6*X2iq?XO?A}>jdOhWQC4>KVOa<@s2mycK58!TH(t!yHBySnS%_O*CS8EJJ9!Rv%nP)qt6i5=j~F=9Q*(w{QzcH!=foIyMvD1A0dXFZl~BI;KaVF=MJECqKzbMkx@sfc1um#dKI+*r)^ej3^AWmV}L@4pYk&jE$K)i#7al<MS#fr)M8OwhQR98LTD*F8~AqOI|i=V$S*-|FC559_<yJGbh5a*J`_@%!c#5q77`v|qh*bpyeEoQF(Zb+!6U{uI=ZeNE=u^pWCjS&>lYHhu^&sJlUx-DCAZ8CtklMve?gTxVs4w=RUhmmg_6{+<e4LUnC0?t*B`5wNx`U0`Ku_{uywP3q3m2jW@U3g+l7693pvPl7Y_}4KK)Ww;dU|-jtExOI;n%Ju_Emeqw)x5ca02WQ4Sg&J*$8uCLY8MkBG`jgxt@j&QZzo<%CcdEV3F>0v|HpN`jh)(lS2a3V${B<FnET2_Tzrn#HtA5&Jh+m`O$%@&;9VD{%e8l<-sNi9U>2!-SZygccHQ^_ZgQM}4E8?#E~70oWV=++CZn480M%@r)z2y3PTK#|n|hd`loUS|oD5N-xEXN(JfT=-cTCTDCTjTV@~F;PHcp&!juLm!0_F_~LUw=W+3?GX9miK8KN=5%>)VO{&~OW5lfx7h3+r#Gev@_wi(dxITb*ZNse+i_zc%b<kRqa@0r$By>UvN>7sh$7`^UnF;cN7+s*8CLDsCLF(}bc%X3s6kK#DrY$So=D<)n>kI&~dUh3aDYwVY+ys$ORRxBlG4tt83#3X*t#;1l-)i#Px}DMl=Qqs;3)pLYb6pH;`%a$)G}4bB=XFb4(w(WkB;a-uYP=mBS*DoQ_Yy$K$&mO6-BpwY1}#?|_+Juuu*frj2+lNb06+co=1=J^f$g?_kbTJfuMi7|EC9BWeFZ+Sn4SMdBvpU}B_Nv{?gxySs`{y1yMTDMjpts3U(@40Z#B(mT7f6_mgX!)f?^xDV=jNR0SCNk7!6bFR1reON77c*)d3@0{@rMT(b>a7T*Fd-@+g%JV}yS3rYGB==2;c;wj;g6*f3sqJtkoNIBMFZ@eppV2m=(eNCU9|UZ*EjB>VYETAV&tVh!T-{Zs;Y9yd~IAl~e~T6Zd(leL$t?iJN$Ic2_&9W&BLa<k;n`M7H(R<J__)Eb2f;I!O-7B_m5%CiBj5Ma#cu<4f}U1lR*C>HEC(-}54a$qtFs&$$gNAC~)`)c;~DMt}sP)H2`TtO5-bMRra5{+iPF1F(23Qe?#1EX|c+=^a!&!&rkMe<_zKD9wNHYOI9WX8%U7<d+mt?v!;n5O;nH8^r?q4M}6682h-Pf{S?oKUYH<g6$DGx#O9Ix_^l!6xt3Pca}+gbE&eCyDm!)7{**cmTgWLkqfuyJwHvWWQ7NQt*22Y)WZ!^-s*ICghg^HHU?!m>SprhcU#9R+!oZ;^d)MG&ic6>Z%ecBey3s1EJx`&B?fl6i^RQoncfDCFY|XIFSh0QKex37YQ(>nF7W6wQ>|nX9i$IBl3a{VbYebczpM`7y2RuB4FoNm%(j<Ka&6p!vWk&dPqvbl8gjXCM4<C(uS#JHrrK>qE&iKxKeL(Umemh=D-_iRzTF;>S*$#zH!VBd2Ra{5wQwniN`A_Mu9HY<QhRbqMcb=2Na(&U`@K6IXgBe8<qEl0q!mHF<7(5ltjs5NCE2)Sk+yBavkR)YcLP}LiNXxg{S!NopLZmxQi6+rjUfniNP*@L;&NA@v|DJus+0@M*hRSwhD=-(*HPImuKs5QW`k_v`zmC(bXJtjS1@kDT+x#lvgE4!uXXCQZ3;eby;UVg7Q%_%qM^sTsB;X*y2<1$>OJ=s3juDN@~-)xt!GjK>|W%is??pa<j#zRV6A}x*doNi_KEQm#N~=!MMib+xxyW&6}@~3qiIAbL~yM_n&CFajw5%z&vs*165SNEO;dDSi|yjS1fi4A0CG?_wCpdyuivn7RT_X+tj%>jU`DmW!3WhPJAU!KJt634;9Xru3U)d!yDPSp6Pg9S~f~m9Dg5Xx8>X`)Ys0sMOsk`RbC78?O=P|(^Il$<)W~}g8!ng2P<LFTE{y}Nhfr0$nxN2@m$9E1ZbcskbH$lYXQuYX8nS1MhSIy@Wpe5^Ddq#`6awg`EAu<cYNq=5*!Si%zk!PArz$z`k}FkV;5j(N^!TL#bU3~Rv+<Pw=rBKrU>GFCE*zg_Em)9`?+_8f}_kFswPz^u@Zrqa_(lyY_MAhP6_aQ3xzLSiCs5N=v#sfOqtS$&QSUt#JQqmE4g0NRouY7I^5WlV+%8v(xV+3hqAY{*>eE;4G(ywi7_5G5($Pf9qVhiP!?7KUCmV`aiKs}0bFe1{X+1Mg(GBZ&KGH6fM_29tVn%7eX9JyU+sDTsPZ|Ws1SZX+!W0qp^ILBCYni56vE5}LxzBee@i0clkEW*<Hu%<hHDD(mw_a|a4Y68P9#E_xV_ePNwgsml~a2IPaT)oTqNZ7<1R<=d6oT$?L)^3LzB?um(MQuhjS=>i4Iu~)@+lc1FqFUZbm|a1=L?JZHBT@t@MH1F;##r`%!G0wGujvH_bWArW9R?V>I!UEu2;RGTgXb_?{AP_kd%*h=izJ4bJI#s;<9aDY_BAe8FSsrtxeK3Cy&CJzyf0=-L=OYq`GuO||FW*e)xuD9$Q_PVoECcvk>emxOS%qITFO%xks$vk2@F=BtgDn%^7Ue!27DB#%r+A^VpS+ttniw7}3C6zjmVj!>cLFszkO={B?nje~N(z}_49gPDW1?IvcnZBgK87tX~E+3oOB9%|Z0%z!rNU~>8yls?*c1S2IJL=Wn>mrT@7guP$cyM9Ue9=!)r!DdCNHWoVL?Fh(MlbE(3L%;(cI?WH;OIug7lUN1<%(`G6UBR+BWn{$B*4k4m!1^mXZ;Nh3K=r-qrAbFJ0wyO5i{gTe1#hD#&(>{y?US{3VUWZ}()<5rJNsuR$|l^1%90Ql7((VWiVWP(5-f&b?u17#n(5{<UZ5HanYT`Iq?>R}MgV`js?mNQm-7JA5mcX^0}tQs8r`vzS#~EnEY_yD8c#Ok|I&(nlnWyJR&@k*c(=mvsgYx6H>28RFm%#fhDO4~wtUze3j29~$IC`DW|27sdt9zrJj4^E$@0~(C+c8yZBC8Zx9?7x5FNt5Feql!lQYElnqcr;og9I0Jrl;eolr@cgl^iCjO?m^LO4=nv~-W>YiB{C9gm8e;4ykU0>kLduqE%M9>$v2UxO{XE18e(1XPPkS^gzQY_{X{wRwV&l0cK6!JFZYj5nxf&ME7tIpc68Aj%i!mC2jlyk@AZAuhj-tOdeD;d>}0pILLnXO*t)$Zvn@#OWuwhd)Fu7l4)Bhq1L>NZ%wl-jco;8pnWu=mr`CXL0L;HDz};3Zta(agZ&j8#!CyvMmFrS|li1f!|`*u%lWLjDF&d7&w##43(jj{tU#Bm&|AzwtLLpw_3T&gu(iEfF$hR{?`nmL?PU>1yDO^`qi#;YQSWn()>`jBYfyk3|A1lOAh&PbZ6~w3{ha{c=PC*pT~Zd5|0SdU*FiOVMD{Vt>qhXmdCx3JM~N`ypuY#X;wTbnm6Dv8!aZ<fXscL0<zPG4k2PI`?m1GI|vknyb$)Q1<)FV#so+U6dBH@CDvVst_C=ALSo|w2_yT-(Y`gT+9!akT^X=>i;PQ|*gm&0&!wl6__)8=*$l9;g2koGCuqS$O8vpqLt1+g!|QlCydljzjZ+Vm=j;Z!Dm@JUR0qt*hd>qVeq1p8=?pIy^$s1tMF2h=;rlzZ@ux220YtkQ61L1UR_z>yx2!$$pr^?l=^5H5kjNtvP5d0~7j-5EShWI-(yFjrcv0)15E2t^=q^!6O>OhPzr6TNb%*T$p7#cm-|ma@6L9Yl@G{fq36fqjycOjnWRU`A7g<)p8%5FE?_<t<WVgeJU)NNIV}6#)OZafmMm6|V7na+bd_vW@@HoV25dt6LfMv?~ZY*U-Tn~ZUp?6l7<}pClg*-XGtAVa@UQ3L#!|uuj{3vnc8sR6391Q(cgd2imsN*KQ2m<L6VIT^w-ERezM<S?+sQD6kTUo#5x}t#CM!|zRNM~E-JQ*Qk6wA`%nVwS=E;(`eSI85_`XzDYz?Ept_3%xD3p&ujr?rL4Z{(yz1aL~&=Ks+;Idq?63LJ>`Rht#GGSRkE>0u!2B_)!~FbXW8UDsC;U2shl@@|^}>9zV5k3P{yll9PeL5=e9EHLqo<u#VJh$j7Y=D`YY)A(bq4^3_4Z~GJbzdzhG{TmS?Yh|y~e2a>~zgUDL*3-RK;(1$aQDUjqV_K$BoM5@$z|x{@0&~R-@bCqJyL|$sUvS=2so;6lP=F_+tkE5OrJ3kV$@vSZrl{8hcR^vtyAtq44z78f6i!G!<9VLT_7nt8U#Agx=rEU$;>BGgTOHIH>7=^o70ryH-;;K#{ncm0HWbY6&I%s(15ho7x%Xso4TaXZlmU^D5?$TbuH#uZQAB8D_I|3`l~{v5{d51}hb0V9G9^s3o(Y)i21+0}GON5@Bz!raNZ+H6`N;>gMS3}xLJ-u^u+5JIa+jEBxH=_$FP?zo3FmGpXINWO(U&RGEPl^^_#}t3u!i%p7_6zrwV0<V=(}%_OI=90V~}jAw)?FhT_lI!tC`oTM1zT}imyzPv5TWBWcVHiC;et9Et*JR=p3>EM1NeLb@-pc4PL{tdl2q94@5XbbLh+lAYP4A!1`P>#z@9m9FnFzsIj60yW_B_`P$6{X}-aB3uK+gypIzzQ{$3|SnfL1^-T0et~FGs{<i-xT&M2AAJIG#jd%eBbLZkcRLnyqvh)`sQEA8K7~{Ndyf)@xl@dKO*B%@*r9owqCRCD|J}VJZ#DrqL1jJPskqCe$Qn#Ed+%G8tw%^Ots9|~B3l~|&P7hDkE>zo&BD_^=6S10y<@_!|Vzk5JT|cZQxV8#ZAJ!P{gKzPH)w{PyQgUdSMiDt>RI}o$$r?BL3-txkObe&fDG#g`tDfE*Tej}atE>9y&y~(3ZgSh1Bl7q$ANzh!qHIZjL|5-7E5U?^O=BV$_3wM&V_ZCc)zBltyYMVb!#sxOU5p#`W=yqFKz%=umRQf?Z;~Hm`q8x%v)0dzJVZp`wN*sp$sVhkY;mrWC4G}mX2i>EAL`3VT7p5bgNp?lgj3qpc|3VPFJ5_{)&@9e0x4Bqs8Q(z!;JomPzTRp8jtliD)MtWdDt34WoX^M&M1_HR|j#@m__qicLFjR1cHbyr19d7V-Dtp52304aUVMTV%OPQJq>6_-($-MGfa$A&-3lzBu5uF_$Lw5@V{zeKJ>PjE3$M9je4vS6dtKZ?&N>U=ALkL*DK!^_Cgdk_G~HGG%pXzciOY$8?^flmau78ZJe18*axmM`@}|X&`w!0Saxx#!dm+<Q<p?xUYwGrsudpsArN^;GrVkL*AF@8Lr`tM>A4M{{Ob|=;;uv$tnNc?;<%|+VF0t*7PLZI=PC|{Rae?BbeMMN*{r%p?LPkAbBkzq)?1{fI*wV0TjQ|wb;tSH{eZSv^zpZST~|KPR{BOz?3_sRRyDA~t6KOj<F3j|Y&R+~ePXg~u>z<aoau!UVcj1z>aweAvs^45txoXKEAI&ONjTJU$5ymFHej$?sHQc_r%Dfp6xUKPjhXPSGCu5!p|JZ0LU;g9gD=*&?55a3R9Al6oE1Z|iw|HCZ-SBqy=UVFji~(tqKeqvAD>?B8^4vyks_+m=R|IRq&)TH!(Z(eLyz%6b)j&H3ux<yuFnwJqsY1B#$w)yat`$k(wgM;KA-ZuujHjF%!`72SIkoBeR=EK#tmB?q)W8-i7;O)i}0})M}ERKZ%9F=D>(D&CW|<sw(g2AA*^Ab&1^9>8NQdiFYU}M`_&tqhE(i&^#Q<=f(y<5^e<OQEkiw0rk0<k?OW=nWDO524KdcR-4bfMpo>llw4}F~?_|_ttVTkww}4|~yz2T@W(9fN07!2iivkn|IZvIA6K&dz6zFPMNHCb9%5}BYibk9X?zMOYk&%~X9?o8ad!w79aO>O32x4x&d*dAvRS3j|^K#)KtLl*h_E7t7!eFrh=}DW|pFl56>p_>YfsK}Ir5VVyWV!XCh0%B&jC;~-#;XNRT2<f#gbhX_!{VBcZkxbs(tWD-6)b%;ej$4Uw@>>Q9JQLQNMQ23F|Zpnzkj!qr5L1`z45rNfzLeX0x_Hy7r>@Iu(<}B5lYEgc(wC(<Ur=Y7rhVE$w4U6cWHR;R4sxYs5vDS+0!Yq-!VVUf=x#?c%SL6Sx2q2Ux~%_KC?Gk@tJGSxo4HDFcKrcCH$r?$${;v=zF}&`&9`E*DlIugY3@&rG!x|b&k}5=;EsW+t_N`T%DzCheF3;x*|zaj*PR|!=60TI)RDFm9R^G^HEXaYC<cm5*sRsSLGAKPQQQ?ZSV|=@{sMIqP0NT9$_A(T&T209&yPT-dnI<+v!Og%w_9s;6e?4ChT`R8+goouG?L9bMU}N<08Pl#HOY;_&_Kn=(b5+9Z7D5o!c9+6ERHmFql<74-}-f9-GK%N_Oheh-J^GXrdejN)5bviB7ZNNqIq-*AA?_KO>Hc{_^+6Y+q^4ubLBAdVm#XaSHll-xs*LES%L_V4+yo1Pj;;{0`_u#D0%ang}8iA|j3<nW<&iMmQqz0h~=gx)Ic_D^#Tz=+M9*4RWNWCKn<=Mt}u)YYVgj!?tDCwKhzNj`in|s<L6?F51~-z!qVmn^Hp@wdPU+iI>(j)q^b#m=$8BS}S5D?XgaH{q70uTWiuQlKh2{V2If3OIzeS|7bqf&H`tl^v|%3!W0%~h3hamB|RN?uuzeycu^{v|9iV(+kgy{ZPRV6%Kd%&B=2r#dagc(*`Xgw|I5Djn&5*#UQbdi4Cb@N5`vFUJYP&9M5RS!8fRy*%8tfUqKP*)vR47C@|_yPmHEw#C6JX9-U!6n9D!cA6b%yERYXuVFsPj?Q+>=njpTM~V$_zfcSHgGs8}Nw%KD)Br|y4CFX<LZd1uiW^xRaYm0Lq*9aK2(x>oYDmmV0Y<=}0C<w#H}jnJa0nMJz`Tbya7P!ktg)K31O?8q42d^@!SNHrCuSCrElu+{@{K^&?+9yUr(jaN@cp#A7<Ax<GLtfZ9yksK2gZ1xW_ru4oEn!_r1Gu4Q-%*I?j8Sm2{Ys(28ourXJn*)ns0@@Dad(tAkQaMJ_qLGUkFzd--&!k5|)<U22b8_td)dqX(K!04D%~39q-bG6bsHwEOp>95fm9XDhLUz_@if=pA2_Cx8lPqtD?H>V?gGkWZy8L~^famP!^B$AG_Dz8&ls+RRm+TEyy|ghZ&9&wZ7l=fQ`sa0N==#20OM@)futUzix`gBDQsbar+4f(e2+wpec9SF?i?L*oOm^v#w?WfcKkhKe4h|F6lzjH}MJ@^>Dcbb)6ba#M`kERfI<}-{Q4Cby)j^)tRx5t_M#GAa&@c|z%KtJiPu7kGb&&Mt{gX&8?7@3`h!iA{cD%J=<_WD4)sR8qPYiTZY|1`)4CR8NqeHddKEK%Ky|IRYM-V5Qjek-|+s3h41Hvq$Xo{Gy)uL|VXbWnXMVJ&G>U(+?=5Tg##Z2hwwN&-i$=WmuPLp<z4kPCOvlY<RayzaMYA(@m5M5qD+);`HPhD|vAo2&%DTVa5sOe6=EOT7~d)P;rml&0yHCa)dCVqDVP|<DMoLYGww+z@<xt*g6Vw%0auyBaZX=6N8yW$fM(olEO0QENVm^%!`?5WX=5&Ef93RkDGcHS$gQcr3W3Jiejk0hp7Wcbl+*##n_+h!;t-<yD(I6>|ygssA&!$3eT0&^mENo(CJ#Zu3U$OaE+bY@jh3R08B##W&S=&J%{0Ge*<gDL^A52%p%1i1-}?6nrD7;gm4?cTNQzkAU+a!HO2yuqZS9d_sNqyR*Wx?V~S%`ggx*T*cg>~F{~QBr%3>6geH=LG=&XeC9%t0DR2$W*_a=+px7<Zb7|KotKR*V~xZrUtR2Mij`IX0Aw7xk1F7J=WueI>j5<1QJ6btbM(9v}aWA0%Wu%bvku1-N5XoOsrQqdqOUsv!LF<sR2ufV4TH<qeQQyR<Y-X;U9#nbq?LI5}j?n?TIvu;sUhI0Hu%*(E12v7E*jgF;GwAgxrP6k`L4(w998eG%%LOJ#x^JDZ>DA_^9#VyoRcYeviNW@Q*kBI!~vt)}W<&$gmMD>lZCn+X7lSKB~62GeKoSfQP;Q{+!#3jxmwQux1!u6I1U77HStq?I!(_-eS!n$<%{UQS+10o^dt->3E9|6HoSXUHjcv8++bVFdcCq4Q|V7R%Uwo@?IjTabQHRRJ`cuCRLb7(b?O!#Z<$BEA6c6FCUuTpeyiX4cR7N?Of=>%nW_e!aR_p)np?<#n4$&1Gmo}MBH5|?<Gcb?Hf-Kr{99W8@I_(wV~Ddp|ydZsWT-iXsOpfCQ6UezSd=|{JB;FEp1M@$DAVInTG_x4`lrvAR|Yuwq|R`X0{Zc_j9k=frrdytuLdy4inj59ztZ1HsxUgl6t3M;&SXsc&62@3}S!o0mc4>yEAXW*l{Vqve>#7;ZG`^Y;krRU{~NpImywkS*TV!w1)c5x3kIkn~A-MNT;?5H5vu8t|z@OBOv4a&Rm&z1h>|vldT+5+lyx2UTg@}AusOi2Jov#0LnC4253A6aIDk4LpS-)F)_Mamxcr;+H?^)9Dicc5`4_{20X~#d;HxY!bLpH6_~cK@c{2O`}cN-==~T8ixce{9*WcEV|mW>SETAHt0z0BCBighvpz+?<bY;4nd6<sdRVxB)@GHqbQfBCslk2e6(RUU%>U~pC;)WXJM@4p=9GJ(1VR%inPZcIXpyB>;0HlCl3MeOA_;W0H_z>)<kVO;X$2$k35JJFue-st{wV4(8e*lD`i#)Nnpx(<|Ei=HBEkvB_fZHQlee1HjOX_I3zO6w3dRM_h|)C&Vc@L`Ti!z84z9a@ZgS7saJDRqZ4;mCP_)9h+J+Y5v5vmdIYM&q)b4fQ>7-Ie43r+qNx#k8C2{+WO6KJI5slato^UsMqdTr8i8ukSXESEx-L#>_zYZ=G)&|6@`Id+HhbO#J?H?msdgLGwex$1jDDD7+(jY!&P--XOA#A9@o#U8X*wP|alZjyRH56zRJQx7O6pzK5<hm`0awU3NcP@xWNT2>naA6#zDG2F_ZrT$H;^OzS*;hK1P<>J3_P0v96tx0AR^;-sDuWr9WOZ3H$*U%6$`xcW=@baC4aSWd7?N`ziw+**;ql8t7!Qy&?;fw_k8@_j+S{}$qCh<-o!vc|b^9BLF5092O=ziihW(PuU#>CbE_Ts%kbqkxxt$JwQA*vav+fTTjcgFD+>%_N$tAkNO(bqqpjDq^N=#i;Wv;A2;;u0JY}RQxLCO-A?r-UH#CSZ<APipZwA}?)m_PZ5*86S=3Q)q2Rf=x$NsC0JH$;^NqUb9Oj8CDxOU1BzUHiD(9)7m?SlPyi0AEFTZe^J21uZK);?P99`RSq|3woEeuc2UqsEUqwbu1p7EoJ#K)mffxkoqMLfxU-e;FJMl{3S7{LLVmUkR@21l_agmZKj=$-N6%KGvR!i=o0SJXFkns=sS{ojj6J$K^2XWkkX8=-lw6-9rMMh`4;dc`tQWnwKWl9%>3Fkf+RR}8PAnXcRu9b3fo>bYi!0#U2JYO**24iinADo<CvB(L{6A=OW7?eD{rT{x=%7I@lsCz&jbHjEMhOT4-`_51rUE#)xT)75N{)aNFsSd?;@UA*)K6y8LTITy*w^topQyyLQEdt;Cv6hKL#)BmA7LKLD&25qU{2kr+a2ymQm}AE|@7_8X18?MqR-Eim6aBx#f<crNEk<*PYw}#W^^6g2Lmz1X2v$S@)AaYO*u_B1VubB3hw?NI_CT_m+Q}Rag<sRJQTp<+(ScTtH*L_;{8;*Aw0JXaR;Q_$0JAvM8+!H}$SOODG)7bp2z_Y;5tL=h@vw3xbaxUP-|qJrq|=w0y69;T)v>0i0Ovohaq)f2pyt0<laphRf06H2RH9R#BTHC1-S{=wK$kYB}L4&q(y_xpW1OONY$-_54J5q24cp^2F*xL2)i4t)yMjMOA?^Y#c>jC(=5dI4B+_cCPY^C#&&~Z|1Op+**vd-le<qzXra{!TpKA2yE)Jk2IajDhbADzyC4>>F2fL;|eQuK-ZW*gW|<yf6IOg=dB7#qC&($G?YJQNo@B*)ei4QzJ152Y`z`#qo7gScgyCtnD^*kSA%?H3U~;8H0&OWd|B|Lb%>Cv3sx{#1;I(EALVnVy&QFGqZenD^NCKI)(!SFX()}&Pm$uNA`n_PV#m*jC1f2KGiSqlI7@tw)0#B#1Nn^aSTY-Hy_XpjEir<rsK^_!3Kyc9H0?r+8;|N<U^UD*(9hgVdNvk@DXc@@MEw552+Mc8dZ7;@R8L=ef5`S(0}O%ZjHNQ`OJ<oojme)GCl0b!thOLBB|)15;PwfTsN(|`imhNeH-M;P=-L%YG~3ctd)?p_1#_wcqG`q{{OKm3zX{qolbXKc8s5D-rQ{Hh=33BDU7ubva;`jCv*tsnxqU`j(b^&+mmeh!$X-<ngHXL{g9zYViY4@lk-SQ;yHLXeC(1{qX@(oaF}A_DXbML`me^cRR&z<!=trv64mQ?v6m@Y|#+M1YiQ`WrUMiMaOk)@>Tnpe!E+Of0)DE$zIA?-DsT#Qq=QKP_Rs1yWm4H%$luay^b=KnD^uqqsV6yeQ-xXkL+dkSjpi~p+6g^@VTck5u(M`}OIBizy`-?T4uLulH&q(iW%9vCT!)!~##0mbL^UgE~z<PhlGtx(|R1vGLBZ?Mv7eCPg30dcETgSh+H;W*3s(&aQpH5Od(Wg?Bh(e6%D4-%Kv9^?$Y>S~G<Py`D>I?<ccfj*g12|M=5mr6;<dy))D+tFuomi_%t$~U*G?vh<^8{t5j{yHqDA0o_>nw%A6UNjz|7Hgz*tLk@CMtv(4W?lUL(dy`(S-cRwJ2p(`PxJLA%A8yB<p>5f;a|wDJLckg@E}#FPsO&f?Zr|MY<VB;!aneB#zXu!*8H_b-3>I{YH1}y7wc9!nR;hh`VJwu60-dpo=OnZah}0mCG}IMot$TCVrFL-@2BQfiOh1x`@|Ki+QT)Ia<Z7xB(37y7a{12_LJ9mBB`TI|_%vYBYIw={16cb+i<RexE`wE{qE4%33#DL`X1uLIDllc$4XWzLWzCVi;CTUSZlvw$KZS1}AeL)FQs8eWu2$We~+MPSe3>{Z4((Od2<6KL>ksL~buB>|6!p=Yrr3v<fNPgq_%P1F{$NDd;(j8jjWTRN$O$YS}mON195MaO&3(pr^NB{k$)m9Eu#xnN{Ww30A!8Pjn2`r+Vc^CfNB5INrkP>!_U?5-V#W3k{{aA7Lt6xzc0;TkVDnT$1sBAO#$eOW&-+GN-6Lhi~Dkfe%6)T>UZ|GqPma7@Lk^ylCXA9353an8gpGmbFORGB_HZ9;gOU>ekTxK0POO6{0CR>O45MY3)8Y#HnU2SP}za!kY@tb4J$=;x*X&#Pa9t<XM1Ju2}CA{BWhn+IC}}OGge*7XMcgp4k1Sy0l;`yt%peL@G)~YH_EYyW}j1FWSNz#pn=^0LTIp=mZN1=%Le9tZ%Z2l!Nl|j}IxdYbOR}d_w~fuj!S?`)2JT1>GvTus0Q2X*d(zf?~;q6aNPu*ao1mKRAgo!#~8Vcf4?WNU~sTTPnjub#p=;NizUOHc(a}<_F)4FW5vJTxU*&W0V`hUXczZb*W9*=a#hvfXXfmf^M#qqw;yDXCwUfHHt*IwIE3Bi?ZMzYpNVG6gr~D<`DQrc(4It2{uGfvRaJIK(bpfHnRwXMgm*RP~h83>`|c{VD=)oj`?mV%sH5yk<rDm9ON~e-hOpy(ADykJD|(q$GK24H-a?=i~~rFJ50>Qbf>=qEn<FS0eVU%8y&TXXnX;;Ro%wb3C!(Ts-{8qs<Enc1&4)|3dwbNz>#$+e4OhQr-?9k06M1FUT*?1zuZT_I6&lA>tZ8;duL-`U8HOG*CelD{B_9(Q~TzutfNtCcl~5hVKs9@iH{*e3qa2r{Z=LMH8k|P8HLWYAPy!Kjs7IsvCSgai7#5!X`^vM9RWA+40Fi=@$#W?q?0H6geYnwlNEixOf&U%Q@Dspnnj(){fAW%c>n)lQ?&5DjECU%fhrOdCM8(4M6mN}Jgg<WEpcj8FsRTAdZqi<dbs>}J#*I8SmEqxCy(B8D<IBI&+mo_Qu+y>_5jaG`fdRPCZ@C~4pp%N`qDVHx<i#KMI|fhPekE1KFE_u_Q6`Vq6Pkdqphf?gf5Iu%F$|sr>;%N=+_0i2HsUZ7g|%UL-)cLjILQ7H?r@JJWE@_qejpoZZ#4qz)EdHICrk{1<&`k=4^`E5PpjaebA_YN8!>DVjG>{kc7|w?*<Xp=;1dbXEjo@qB^v#b(=u}DZVRnV-%z<sr$DL7S&8Mn9M;$#9i_})<Vs5w$c@e^(cwTbv(nAK|FYOVBOakr&ujA(A7hCeHc((Ip{A91HM`=r(a*i*O=b#gTea@Uc{bYXOI*XxQct;X&a>4wH?hDQHgze;1V+Ce6TaS*P-H64gtZoT771aSH~Z<Nud062NM}6sN-67P}8#*gqX@1Q76SsiT)Sqgc2`6Qkv+WO1~W1!Q*;=kV(`5(z1N*7aU}Qm<t^@KOB`tQ8|RJn5%R>r(_HG!6o0|hq6(HA7l!cy&)OSA?=OLkFJKMOqBC#=*ahT4DcG9K3`=b-B$_0U+zhZyF>?HRzmR)OM~^4FuLjyOiKuR?KM9a*8BxJ{IFFp-41U;ztkM$>`#R4b}<DM4<<IKlV0%-m-8Ou@}tZFv7O3E$dh=g4g%I(wLVsbFC-XS;*o`gjS@-g(Fw<_J0$dMl5xgsc~w^%uCKAv_-llm4um^(!Bkl@9ba1`hIza0K|k?MQOdLo0(d=(u4$7-V<(&aif*aoSR+C5h1_HDfvRP3!PCfeFj6(ko(Nr&(29qv??ziBwMg*v2xXTbyZmGqJAw**mc$F2TwFS*W7U%<#2~qX@;6&~__lLt6XzAm<APcU?)1+8#L{VIDcCcJbDu~RM3u%JGF5zvb(+n}KlZn03z_8=cp-xMUKJi>B|nT~yvY?0DQb9U>ep1)^TV;TYaj9V%~`xh3L$MXNpUktoGc+o^$&`8gHg!OPA&(!pb00_dY9@Ih*KFSrs^B3`sks5<7u+<=}%3p&q8}T^z9T~Uwo@n{m?Ny<}OLE)0Iq4@ccYWU3KFRVG3GYn{*>N!X`OE`z%2@(#7lhofOusFf@M&?zoN24EZ5DW4kDe0!U00LMYx#Zw#B<9dwgqmljo_siKX|*7V_FS0VKutggp>c$fN-*SZHPMpa1?q{}0P$(@c}VJN$^smVYJrgMDj;V6%-O4yl{20BwacGvqG(Bh8d;|+`Q7Rek?0vTPJw%%<kbL6!{Ce&J<_@Cya5;<<F{kg8+sN?q>n`kZRa)HlYP}QJIpwdFNIg7*>CFnFeC(*W#RtgTzNA03P&kK2hz&ZFFfZugmPWwP8EpvRhoI;H<eH>{%QhnnE-3Q0CgO~w!q4KS8W2$=bf?KKl!tDWIKzui&-L4TWYJWpfy`9I<ac;mcE+!+71Tk_<r-pHLeGHw&MNsfvrDJG)3h?JEA4O0dL=w~~DMWk7iwwAL6|^B3TdcEN@S(acQE#@SM-83Uef0NFmN>HCzWBqb1ZFKCpR}Xmu#K<S2OAz{p<+`kng{Ex@vD!8aWv0n-V@4dn5p^*(67_yu>po47JrbUD*R&tYpnvXN+7&#4E+on#DfWA*hS{IQMZ90VPnGE)1&AFgQ}94V_(sM8Dj_zymn3iVL}dl<^a_&IhcVXAdshJ_{(6+VGem~iXJ9>bED1?8gKUhynpS3#L&`VI11asK!(F!EWcd$DN(Hh5z|ehxg2+*+)GCcujnn(;lK_z8b-SKFzEU}<$7{Q(ns#o)gBcIXt2PXSLJC43DWL}J`VjB3B*ZT;AvzZ9o4*#767SoEd>yR)6bqrb_NX!w>LntiZ{?3z-TPkEm~=1WT`gCEvW!fbRkbxFAU8}_5$vIg;7MULm>|Ev~V#tD9F^p$AFIRzqyA%9#yh}E=j|vG9;LcZ6Z6}%!^?<3vnyKf%qTg@rNhr9)@!G)hWUcK3YlB?FsJgDgR57i<Hzuz0LFDSt$b=+jU!LJZl&ip?|(1maZd2+$q4|b*6#<&%EJCGTk&x$+CPSzzWW)Wh8QpSG8APrLsSg=t&Ug@FkVEFtL5P+LE&K8{1yF%z-=HyIi2~Em?WC{v*7b?A*k(Ix;gMa3%p9Qc(8*a;XSL6ilw@Zdes>%)SVu`sPQK^Dks*xP4i>@iXlVg&Om|S^bJ2@DW#Yy=b$JrrN8x<WUdf;~=FDHDc{R&?4-d4)3>sEuu#E{iNnR8tg;h8zi5r?Bb(=C(P<LKz>j=;HW>csk_2Y`9L5zjnp?CTFdkCkTP5@O9?VuMN@Z}qwZ!O`~b_zx@ettoUdt1gAlmQa27mLf*16?Fl#G27i(VRHK}bKVl$)&<4&B9g|XbKJ}JrPEeocSGxmD8K&9dZFp^(H^>$2mCK%7ccFByhbvl&=6u10}gBCyY+2&AOcQvG1i#xe<EY}(Ye?mwB|Ha!=l*R@Mxxiz*r+w=Cr?%Sy5x=Zn=;=5t!qYetb^ttJ9C+<6>u#_-j~eA)uc^FB^$ngd(q&S%V(c_15qPRUg=#3}9pacZ-rzOSBrFP#C0)XVz02TQYm0gmx4s=wUMEsCW|4$}3SRTnLHooI^Y7w?V}q$oXzt-xb~LMg6BDk-@cbZpl<Mn3$^bc5zs&(k#4@8?%{8rwi}l~xsa?+#OVCGa6e6efKza>sV!9rl$z(Q&1ggP?wbMA;F%kn})13>T<|+L37EK_cx#@WKBFIu6v5#iq>m)7K$sh+V9|Sdt_=~83lbzK}3%dHelG^t*a!*{k>oG=s^^%9$4M}h|5Ukx<*~tAHWL<iP{9z(}bqoCbUwf5j8?<N;B17_-3GncgoTW}v*&iygT~*Zg?<~sD#2o)koqRmaE+xDA@&niz?ke5#*C5sPkPhYMVZ->nLUVYY_oWc!%W3{sU?{=s9vFh^?1Z$1e&h(FIA`<}m=N!SoEXtu#<ye^RJ;6dZbtXBXZeSF%JEPz*YO~rMIdSMr~t!AIn2pSf=gT*qNStOzi9n;+#HO%J=giqGKh}<qrZaF18L`D{UhY_fMO)n;EfI<JTB+6!V!726EZhXiOnpaogI*6*rC60i2-y=hO!B>XH7&;IIN}YQe{D){~$<YOdH36TT~?K3RIhUeE(Yf9MS9ivsC3>BAbYD&8V|NOD^TNOV}ceY7W~$G+2Rkl#|&h{rXV|VngJLP}Eh(gkVY>vODW^=}1yCIUNK@t=D+D!=RRF5;m^j&gg&{&McAu-K-pbTdT;RVKic5Mgy1rPR*KLI;b@o3@;x~$q$yAc^(rkB6h%$LbRcI+QTU!@R@GK-odiDumR^gO|unCsj19(;mlr`2E2(+CHD0+OS?z;2|xLL_4y*(N&ag0rPvzy1mh37Nk*mgMWMch-PG7)HHN<2%+ziyIpT@p7QbN5=o%irT}CDYz#o$y`&Zbn@WDvdC>lL?O!mx4M&ooU09YZCUk5ayT#vUp*=@v3@;E*2mAh}PNog7A@;O*Uz*JsFi2YFIP88IKs6?1>D#KiT7A2<c-H}9#BJ`SaJ*Bpn7@J`0%lNk3qxcejAn+>mAMAKh?!dGuxob>Uy{*BY8w9}W^VlwLBoT+da7dfdim#G9#Xa2<ax%h;=!F1Cu39iCqofb{wQ?(q_I=I2{2F(w{a9`or@Y4blqoQInAB!=w)rJs5Fcdp<Dk(Q=!RsrR+qljU$B4B3DvD9Vaf7d+K?jp7e@kpI&Jg1lnYG)j1mg6$1b8o{Y-S9h?`~1fh%lL2p{pcwSnLh351yF;r6#OKSZqMza+I~gx?I)RplFU{al`Zims_<=#rz7pi0JpzW7(f1y^n3g-0LcE%<%7x5tUahgR(F8(1qm-&d6CNgIb5KyiHD3_VoDY+L+p^0(ygR?jsWtbXMO4MI}-u(MW#C=q3sY@R!_W4oujxwu<g=nNQu<-oIhzw!OFD7{>GQcme4uacjb#jS6ciq+9W80ntmsvn{&B}=s)y>jJ4=XN}AbJ%H6ug7M8DKvVggw+lmI84Fc@rC9GxXcOMJLzr&KH{(#SE%keYvNonV){i#c3avFyyX-(LLkC0@emGzuT;9$QfYO37%~lI>uE%<sEwBk0X>XIHa>|;L%x)swnp+?P&fj)`!p}hc_jKMeTod(?|>ly+@o}-;Jqa4mYFKPfPwJ=%85LtT!@x*)G(4X*g=a|NiaNMPV(YL8%GTk5Gk^)K+qe`4gA`e&n#|vxd4fPlLOarSh|_GbmZ&VeK8JUli>>g0VCk?a`&ysGNM3?mr3!6x_`2&pVJ<dl}O0DgSdA`^HKsRVO_<|En2xO8vM)d#oSMN4<K@MdZCK{6nPlrj=$vDDyLwl*q>*whFODY>vcvi3-_$2vjV{Iy^dg5f%o+Kt$D;Q2MC~lDgJIoxY`}&-0Pbe&?Yh_?jYEAK_G_HIKTUYi1nNV)ZG*@j<*v$Clww_PR(~nU|n|Z#c-48drte;Bm@DVkV}Eii32wh@2A`PvIWLHTQQ?P6m>M#F1a;(DPRa!?&Na|ib5l=!i=JAb8JU@U*YJF)--qNC>Iegc!1&Tw+&Xw<U5^yjHy>7wuF{v(!X1wxv@Ui-j|!K4DbZkI!pWJIsAX2LOAFt;lD&99tG5tfK<x)U)ph(PyGq68X(F@kSDXI(<=Rn;475FCS3L7^c*K=GMpAkr?Qm|@5gCAR5k#N*f#dAVNk9S?^IEdNw@SJ-~j@0R&*}--#n9k1HG>n*o2=|C;<<3R07fnDRyz3y}XVwA}XAV9F2Wjg_Cj!AAg)i!-v;-X0HZ#Aa<gAV<h&|(h+VDkBP3g9RV&t;QtHrot{tggF*3|SmObg9m)fgG=kdSTU5ZZuv&wm{LWbqS+n$cbR-3Kk12KmXSV~pGA8se)Xj%z>?&SZTof%{O=gS9z(u|_1P<Fj_^_!Pk8-^kZNgnUP;oxoechsNj+U7vuhm6|yNGdp2MOYAAZzFuhvBbAq3ebFX8jtrDKK;VuDb;(C}*c|?7?cWt;k2Pr;R)-(0wZGWEeHt`3>ut&3ADyUD))%|KX7<SSY~3_tOvlFA>&Umgq}YZ2#sf?0AJUAj`^;PL~R;i1uF2ErhOM46`}{RiwMEZSPmK<Hcsg9HZcw`qSMQ+x$d}Hv&Io)wBdrpr*nzlbuULJYijH;<rLUtk?%Y2MJ5B6O2Hj-P%-$SXsdjLB~c9&?8V%nog#t4p3H2D&z(aLH#MM1<{hzV1dhq*xFG7O;kD=`{4s+&Free`rL~^3lo80LiOF+%N0|1p!~S5A)P0ZR$a?M81gDMSo3kC*dl?aCsXvFA`fTFQ!GWrQV@vir<}Fya-10XAUk+b)~bg{2Kt*_#VFyC7JYnwm;$;+nnsX7TsvFwM|9o(V@=usZcML|YZVWH@e}qAsUn+kGEdb&xEb{wh%P$-KJxf>leS*#6Rq9`=Rx@GR&uUisw@VNj=fp{OZ4M(4n08-h1Xz||6PS1h8Tbu44L|UZ71vVQ7>#3kA0C9<&(M3V;9Ltsq!wgtQfNgH}pn;N|O~NxrJ=rj77&|DbA!~FhVAxlXG3a$h2*8U2-aTFfqiXuoIy1oa;vM^i=2d0j^pe8ySUaPtA?`%MkL*h`jDVb{$sRcT%8I0bN%;N4Gdh1v3Q*gy2TaR^<Cs4~^l9C+0Q0W|6MS_|jkW54Cx&Pp392B#~=?8=TkA;~e*V=ZpDpb{KbzT6$zT#)pR}#FjJALiWU4K#%5x46lG0=PB=|d#g9&CM+aWK}thSHH7RRH}7K*{r3g0*>4Oqec<fbbU}^ngj<M;hNw*S=Tkex7i;OTnjSnRc8l<E!oa&l;KJu|<lU#5U7v6aVGHWY4zme1<gBNYEEYto+}NoG18_xiA^4qWb-O};B3;+*JOJidm=O|%6gmtG84lzInLU`tkW|djc4lOMUC@6pX(sD|^Bsn=TDF!y1O)w09jF?NEl&%()f89GHHFqrr}2ypFzf^ZTBn>GH6W4G0f693$YvEn0yt&%M|1GjVXtk4TrAa5vJ;W9_wIc0u9PyRlu|Ovo&7FDkstsJ00y}Mz5%TP&6*;PMrq&vy6S4kC#|0M;#kwQ+Wc#br5HT~*{;U!@NQkT@Gv;d`FwYEzPM-K>W=*0ka9m>kJ)lR@5q$=cJ5`(ZQPc2AAWxFgY(vVls?_YbdNo6=c`_uDL0Mrad<EmNcAuL8+QP+e-KPE&Mwz3!<boc&|dB9^kIFtwSyJ*Lw`)3v$K!bvUQ(YyX|H5wrw#>-3t78O<fN&m^MsTs7R1!t0#>WPSAtcy&cBJO?uwfXWP=XsB`_>RyER2e~N%Wgg_Is&N>c8Z6@%9y~vCekO2`e#H@=65iU9=P7ozXL5tI}-AS9jwk_%8Ub?&#`<1nsq#q#(!AI;QNtgH9=<;&3E`pY0Tb35u=I`h_H_g&*LsE+x)I8pM{p>+Njrx$RRS(+x3+>tw3#Fv{Zo8#%K1R-74>uR#K*6c6N0*Ac^*ezuLZD!x;1ysf@Q}|CmWqLNR4O4IEIK|w5+tMqVn7od10WoMD9Y*Uge}D6zHP;*g`@pUL?|Q(OArV`AoEz9%ri-gkf+2^4~Yc}O09)~#lrQ|_K9Ey2+G4KDH*-l@?m;5uZC0*Ff1|280s#!>-C&Bg&J?ZX}>lY#D}1d8gtXcT-$SIo_KY=z1^ci-L36-H(oB#LyjlMoZDq5C~_%E-=^tJ?6?_f@%Nwcg{5|1j_yJ1A?Gd*a{S*^@=bmYf`Bf~V}srZJ8DwNkRd|`)d2+3WG)&IAZS2%Rte|;_erB4NJ7A%IF57S(SR^X4G19(D&$wt3L5CqXrR(qkZ6?SA%JCL(rkEGu+~70s%ShkP>ocmFxUW9G9ahke7`B%epZMfU0lQsHc=>)1(SDt-PQ5=6<V<9zUs^O?_7A)5%4tU0{lR!L=*_VPg2%>cKY>ob^IX>hU_k8?bz0F+(=n^OTFXe6z{t53A?_#oQzwU48NwP{rf{c5@+)zx2sE0koWq&_~qC0z4+x5wypkv7a}07BUL6bUJ25DssGjW?{n;QE?qwU@ABj#=qCtrKDCR^k+J7SiW`^FJs^mgnH6`%$<B?#yGfU(xzVBgS>+y#g>yFm+~}AlcL~tioSnO0pyjJ>dWq>`wY`~18X<|zNmz4P)Gn7*m7)hd%~o!*&4XcBOFDXOHB)B&lG}}lM2}I_ZYg`OB_sYYjb|VB;Bnkx8qPkCv#Jjq_P|1Es;TKf)kvn1`T(kON=g*lZm3E%Bk>Tmwt+fE7*FPx?gOL9ve)(Z|9aoo+WHzBZ*#7{F@Jqp>!Zr!af_5CPV(j@_*RdkuU-dksFpY+92>0ULyVw^Tfe)7m3mie&-N|3tIn<0TJzPW|K67M^V+XpW)F^ieKXznSCqG~ZMpyD>%BF=0*AJC;^=Zrls+UJ>n?wpTvN8K-Oq3GKCfDNy?t9uk(g#{YFTrT+ueQ3y>eaUnD?2wr~2&cWTrf`rS6N{<ajx%+EV#C&Ta2j#Lexe>eq{%>uXJ>zzq&C^wBWot=B~fyM20F6FHNg+33p$1Z7wI#nZTbsCBo7Uk#gkyMDJ6^TLp{dk*=#o`7<>YvQo;VWQqq|G1B&%M#$HCoJ<)%b<1pZ5!{d|LPLwYn@V5S28zgPTRxl8&rs|6`(en>?nznxIV;WNR$(Zx!Xs6^y}(fJEAJtz3Tlj9QnZUyt>yBVWp~6NHmm>ic%!&+BpnA5s=BoVP-5NReimBFLqc)2W1}^8YpC}3zZQMO2SN-2|-L$hO%^2D$rxvph00KN=a$S5h)9BWJ06}fCw-oB!wnpg_08#3!F*?!VpTO#ei=I5eQRRGMS<T1rng(3<waS1Es_X60pDshy}HQ85JRlc!Y?k41`L=azKIFK+J>!q>vvKwK5|c4XZFgh5`i;V+=7CI7nb%1LHz!P+%8t$H_s?mH$PObcs4X*Kt|zle^zhYVNJ2@k;l=dbwo%?C!pHdw!3-^szzPww0~7U&s8fi(~iduYU9|{>~h2+}5hj;i}ual+Cv8R(H1)vFGZz?yG*+o+8HB{d<||qmd_Tc=t>(4eD80BjQA<&4)WL-jEyM8p$vLK!gpfyKdr)0%8LKdO!#%dw-HwyEFE#eMo4>TcK1k-zEFKx0<BWtGDbhPW8X7%UP87)&F4J`jyWucfO8ukB4iiqhC*VhDDvtclu$za%o69Xuw37u^=WjO3lEq|H~w`$X${oj#A`hy1TOD+qUVYWzeQ4cA<Jjtkr+5uIk+wH>cM+hko7E+F5R;B#oXbKJPAXi*=vo`ynM9@Yx6>qj)7#2Qk=^#3;S*HcC%|B94BFc#;8@O{^sMYPRBlUISqO6cCMy#L;jx7!ZnLQ0oWqF6CK!m#4DV*w-FFY`VJDmBKKNz3I_El*D6eL8=Kppw8Nv1VEB>-{=w1a-)3k-ex<^(Whj`^fir0eP-G-nWVRe6riPMXVo*o(=F9gQQrxn{Eu`F{ERDrf8b8w6us|r5CtGX$%D|YdhKRUEqEu}zll_%yn&G99xJq(wzyOKceD2M=yN2@{Z5ie8rx4rM|WEzvObZmeK3WV31!M)(^m3HtVayIpOkj{%)cX)tUvflm$}*AH8JmvkWohI%^$^#E67SDR#=U(_s};lWV=p`uZeo`xn=1lZHl&$sR-4U76QAMqAxB^I8A2vPX3>+lvtRZ40*@6zgeV0OtJDIZYCH@v1O!ZyU7RjOLAFYW$HBNCt*zaJkc=EPyoGIoCj!nW8QUrK;bzUEi&k9pKmu#x-~?UMc}IcOt|W$Atn2y<DDcLw7-}8%Is32i+yl9>K4PP$9~C6x#~9MHY=K`by|tPRI-jKzV02r;r-@`+D$lIWo%tl#KZfS9%EVIJ@xvNan8TD71mZO`2F6b{e7JHUzqPKu-i(wp5MP><BCv+D?PlcyGyPF_Y6#-&{^xs3xCn-PF$1vUyU-&z^875xx$@S4%Ki<{>NSf%;20GzHs901-!FYv{m+`T+Voq7jW_vZSaU7L0Z&P7O7rMKh8GO4hVSI@)w|aMON;j7Ky981ry$d2UGxH2}sB@w7u167W|)iIPRkH0x{nZQ3Hmfe5=gI8LV`WgHzsGQ|O4=6X?~h#-$y^wVN9PD!)LLtO5c{WClc~Fo;ftPq3?K3_&eSlmwswFQ~%jc1W&l5(#aL&ZV3B^&!BVb8Ct0y8&6FV{1n>a%RKQcV>FN<a&(K!zEy+-pY5GlXaB4R-o?1K4U*Dp)WR>T_!vKf^h5XN_l2@7(Y+dE=fZ38^KK}5s*kM1HJn%vfIJF{FzVUk~b5_QsZx}V%7H~<hR`jqYX!xq=+yMeTsnqdP(cbdOiqPLn(h2R|7FBPA@lJ0KKi~ct`$#fs+drqbOojBPR3||9YpLr7teAc`*LP+e<fJ?BV-_JY`nzUoM8e4crG9Cct7?1p)?NgR<mv-KDc4D^bo*a6VIkD8z+0mv<M|ZMakF3?()YjN^5(*!~yXmsJX4x=fYR^dOX7l-fy*=Y$>iNQSs78vwR%6sJ-dljy%?;S}t!brjcJunmV%*l(e0`P<8^ihOd><@x=-vQq=e690a00eE!2^E<mAneulr_K5}whyo;DSnBZ3VFtl)-2F-du+04a`krx@=$!fd;o{tV7W#z=v-0SgJ;0)IGeHB6(eZlB8WY1LE_eTxjZsrTk4S(gAp`HD;S7$%aAs`G93NPhFFpig7)T|CB6G4)3m0Oc6RoIIs2x+N%aFY-?C&$>&*J`gwYcDx0H4WClJ;H<%`|k!9YvJ1aX*9{^1Kv4a^<2;i8cW@RMMZq1bo@8)t#b8^4!P4hR>s{lNoZQ>ebWKrp?R2HC$k!*EHRD^`Cb#0Q}?#vf|K!$c^>8RXkry)GhP7k*sN_9U|?o(uuTNLx-YeFMuyLu30-Ct=M-3zHKqr<Lei?!p}pzcX6g0qf@!KmJoVjF*h<z$SRt5gZ8oJPg3=)O&V)BLcBBE;#cbLx(Q+r+p<O(Ku923Z&B)*gJzY@io#`yGg`OOA(sUyPG6{7gi#0Tc46W4%A#oN{U{QwtPC==D)xVhIYi(oSlgzNsB$V~fqWulY`1w^R)CL4_<xbK0v2@&;=2k!jUEuef#YukcOBt0^zM9xi;?2$bXBn~#w`%-H&gHZPmRr*i!Z(4q&~S9S7ZR%7)$k9MDQ>VUb4bo)`uQ{Kw&e>8rZKb09~a2r|tXN?$s0Tl(}u0i?MGN;T9vak!xj%0%;=k1kIw^9jA-RHTemhOQB$UVzVwvK9AipaSf2DVXp-wDn{^yI@cKsJF1Q!W1DZV>8VZ_U||NG0%fM9IrN>PTJW!SUmsWO%a`N4Boh%vG){3EPupH?+TXh+{_aD<eOU;I?*jq!zC2;Rtmd7!$NI3~sgK@8i}S!;!=FV~boJwt{XeD1Aie$lTUMzn=$?)uFsw)%M0CFnfdiP{n(=jvq)?m#f<>nupWpk-7Do~aRjlcT4aGWC2i8j#;&oAmn^1wn5|<koi%+o6jNChr*;A1U-ez{5gbSZc{XB=5&wT|y%u+!f$ACR~vfLa1O^ax-%2HZT0%W}6EFR-b;fX{%zUEs_QRZ)6y{ITul)XElv#fv@1@*iz^JwJg$|$=aSm@S~9`<mkFAhK)QW5=$L@S42)ty5&$E_yk4fh#=hOh}KZfAyN^b^_YIHLajBR9ro{XY&O2X!r52I&3iFaTWNQfrkegGCP*(jwHPQI{PvU-AOsjFY$XXUz4y4CL#yyXN^KXeywmgp}#aoVWq{8&ALY321mPTA=h=17VU6JE~Wh0wxa2Ne^`eOpsJq@~{9=W9^arUK*%EF)eme%yQ1nk1NZWu1$%Zu@^!#NbLv6^S<)?!07p-%Q4j@?~Q--MH(?LWF-H<n<?i2se>;Wyz(jg>z{f_Eq#x8jP08^1UAA>h?-EG5SWa1;MV!BqS=8WfQjQ9f{ONA#HnzL%%}QrC%~F*5f8X1e|qe9G75wM6vMRd;{4ulH->2WfgwV$K%vg|;rI49q7h7kpa;0l@8s_~D8NiM!QA=$415o!c$d|Sg5%zxX7{eFcmO>C9?AB-aP!6}61<sFk>_r&{MA<>8~1}5hRQ0EF_fvOg<bx|XU@x?>(AaC{t!lMd2_hsM8?O<;!0SE9Bq?jDxOAEI)?W#e<!U#N9#hF%zu9^t1HMbId;q+iPhl0MbYoZ{O4uF*p``pGkuwaBr)79r#1$aKWm^h`eJCl@x1n#f~>x}Wkb^!b(@tkGg*VDagpnYc$BhFLEK6XTgbD~AG5VXLwK%!7H`=#GN#luN<H5KL_3!GC=jUK9~d@D!hhiliFQ?Z&xm(g;xl^Jz9G=(sCu9IcVw+6ASSt$KZ{-wK?AL2dyv^=4}=*dZ9fhg_ve}3ktkILcX_s?;((p$5$_Hlx`GWkSUuuB>Zuj#8+P$=13MJ*uv$Q7kicK&bjm->j&S}e4T7RCDo<c@G~6zWzz~T4DBL(xVH9vlO%NWWO4-o2yo+tywA{h3qj2{pVp|GG_m!8`A$74s<+Zh6xA<Iw8;REr=U(B$$b&TsLImECQHq+tz6)C<=#`ZrVgsNzK`M}JT@<HQYN{ISw~pix+ANWBE-_L<HtDkcxOK@Oy6@LR&<^6t8$5LACf1X!@$}Iwja#G;K9cnLX+nTe<Mm;1@rmaXW(C~x-Vr$jzG54T2Jd*FBOyl3+~p=Is>JF42X%w_D#mK+jXg8T@i+4+O;`%#dPZR4GVd`{IXG=;5?uomWFgkP%utZ}c$;gIZ=8Pzrda=^=>naRpSB})O{N{`G)6LZi981>9B|%#L!tMt`$t>F7vR7rf51X?G>^l4AQpz&Oah|S{*-A8A<)ASq%@6ifEe*JQ|-`L4b%>_I}1(kS`>h}B8{Rs$YwiO01nGq2-)=A4uAd+V+CR?Bo&5h2Xu{XR;<U2=+(>{J-fdhm5{tZ<b6$qLC(lvg-E|2h(!8ytq%oZrRAEU&rv^`*4z=#m|Bk6!?Dxn>eZr1cgIR$Q$Na%8Yiw_884*_OCWrd`>O+Ji14Q>3H-Y#e5MWaVN(i;u%~~q?v@L{-;Z?=la(0?h+=a2o1TH(Uiyp~q%&(KJg``kZ_Z<5e^ninIe3N2lLAfx`A&j8=i|V3yN=i7qy4;ImCcN|o*?gBY;rVZ^}nVh^qXj_xGBXtEnWSL6GI010~dr--QX0MR9uY^Y@Z~w`i)!pgv+!8txQqM-s>9r-=<<&SYe2OHWHpUgDZ%-Vf_eD$X%qjjO^1GsAs^5`=N9lwJ;|eTpczg`!D-v(?+}b`~$+S2Z->m2{2Ev!WVJ{qBR7oA_qRSG(9>?(X9QRC3#aO)r~{Azn`X7jt=)bF{7fnYzlY%d(r_cFjgRwPOD+lof*)lQ3aW}P63hs1f$;jAFkG_7aG=@f^+O~|CIVWGNN5&52zK3*jwhWwIoCksJZUn<2lc`ZQ=*0TSFiDu(*#2y<~9XfYA$$I2MEhwsg{KpeCrnio$UeEFi=rhq|1x`2Cw+BC8;dau;5X`q@=s1XNi70s>)?&{_H?cTk|NJk6I0M}LYP_xp^)cqieuh47y}2Y5AwAUZJ&S!4>lR!G7a)9iZevFyAsl#yssJJgjtMg<qTB5U1N+tX%&eRsa<o6=S<qG&0W*D5PIkeWOHMTREVMI|m7#sfqF{@i1|CV;z9YyrZS9>5IH;xgz01Ai_;Vo?FB1(yq_mR!;5l=TUVqI))EM-^~kk;e3wSJK13%;A#Q(CE1CQKR6RVJF3f&}!?`xhn4Hpf+J@@wG_X8*9)u)2VKaaE?{@t=KDC{X!^of40rbU*W$|QE~Wi)dYn(I&@6Q#_HKCy?r&V_8&w>LLb3F<$;)kosj*PZPY2kO`XnH)d8K^{9eY#7PpoBG9YzzKj$}%Ig{}p<NAEU9q#gjp7pn)AlN^Eh@k=ci~suH3bKFcqsK_N4jw%v^q}%@A@^YeN3foqzs*qI7_Z2+ssP=Rh${cm7$AuiF?C(Dblso(+*E$VRMf=J!5Xq|{Q}N752^fG4#O_Cux>e|`Mc6D2c=Rb3#75}70sYjG_=WEP9A)0&1_&mU?1N^V{&0Z3Jw{D@s<pQ(${LL2R77(qy)$S6%368iz#3d{WtpawZoh!oLxxIK<x+(JZU;k%su%m8ZCNT44RV_eVPuRW@TiGRoXiZ3_Ch`kE2B*Q0j#o_mB<sLo1+Pp@|Jy_J*0lYoD-59(e=@!pk=SS1(#G4&O4<lEx-TSrkZcYtynk{!9wfCA|Y-MxO-l?`hlg{wm)Mm7i)aVv};7J|i|xvXc8j*T<OEDnlHVU@kI_)+hXgQv?JPp8BvKH0TFDWYs@s?2s|;PJBneTXAOGZoTan9E~?6cki~Lc`lc?!`^{DA?Z#!xwuk!;_Sl<qEg=nY?R--y<hzlPR!1SOK$L{591cm`v!{weFh|1n~{c}C48jMKNI}57eL3nnDj&(Xys2^DE^W5N1>((c!?2AQNq&JegX~=Z|ZexZbXjgX2s*fU8jT0<bLzD7NRFG`z;s)d0hTD@%$S748P%{)(c&s;Zsi4jQPLb&=38e?GNX`he955=dV6sQsSo>M<6~*W~bi5Atw-@@;P*tF#}+}z5Vm+Um58Y_?_o8qMWcd+*;)OUB&jj0*B}Fw1eD#)Y;)~)=PJ$UiTm!iTg#@#TX$jA#^4PwCiL{D#P~6jT$Z{g8B%qy_t3$#yF$X@(tmp+0(Csr<fKx=K}cD)WRwR92QGZF;w<Jd~q6q#;GE*dMDG6avd?98B!X1+~7Xn>j~-uqf(F(4J_ygJmRQ|^7O&HU)&%Qb_0b=BMzHu_b<?#Dy$f+oLqbkwX}^31pd)s1JQZQc7gSFdYs;ezzuXj9?BJb;Nt6A25a=r_myw8UerAfo_;&cS({%T!;$XN@H8b<rFv|uNmmD?kL1l1S7m*^NJ*f2stQU>v+SfR+Sr)P5R!vIB_453edaeA0q4O~9%i6Zh6B{I{whk%q+*hvUUQnnLkqz@&(@ok##eyRG>%>HJ@&HFn~pqFWWQ*F_nR}G;WUk3nh47{LMaFob&frU$%rg=yV?|36E+@bY1FT+3NT_tM>Lr~!PbQv<yu`FCyQvp5)E2QGzcG=_{jK^nJEq<j!ieo6FGxsAZ1p^pVR<d*Q<iO$zb3c2)#V8=YQoYv#+s#d=>l1N%=u4@z#!;M;mr79%@kS#n3P2c`uoa^^9EEn7j-G=N8*br%koZ7Oz`g;wj#d$??Ju+hKe5q14bJejD3wvFb$jo`@#U_rsB8V7g5z(G9%fVR<+{1B`cv<XIMz8GOMRk5`NBajd{9U1G8Geg-#WbbQNMRrkT2()V$F#<InS!z8FZmZ9JG0`==Q`L-Vdyy&B@SiOQIoE4+QAm>$-7Q_wzDo^AlJr48-Mj&es_8|_qQ(=mV@9HY<zEPtwdzyP-zL&dJ2ioxL=(<^AE^|5I0((g0$k2@vB3z?)a=1p4XvIMSw-!QzKP$9m1oB|6%kInsbPO*%W?G~yvU(_D>|~OyD6j0gODvWry5-*+Cm7zpos%yJq`M&GNg`t-ns`tpb`QGpS@|C5KPj8E#ORfM*vAGc9=5s}GT%+&LlQIH<8RpH?((BNubte7iK#zqdRQ?D*l6%SVLkzO*~%;Ts`3!bCKeZN@vc}CmAR3KMo`KVQ9x)waw~vMW*r>Qw-~{3YevhlL)PIaITGo-zlD5eMdE`er|9h6cs|)_fTlCZSvOZh_cPoo!ux!0dPtRqi{Nm?jR%_YboqYb6kf5RfVR{UV-*({sjza)+FaXXvUMMQhK@FIl4}Z+CgeZzO2LO$zRz3K&!)C5Bx<yt21OYNMv4=yriOdF#DqAW4X5(|sA_7jd9U3=OW!u=$tvcr;ynR4?W&d__#T+{45?=iekB?drSGa7>d}{3c*O^>MVxv`#Y0b@ifom;P`y+x%SrVYm3#7B=EAgpsM$Nd+=mGon|+d6WuY!!Iu~~0)-mFUw>XO6?B=|8r}ztCZLUyWlJH`D{qm5CZHYJ~XU6>9^>Rd~py$ZIJLDdTW>~Sb;O9Vj^^$ns<vK?4Ay!Bh1f=*Q1*U0$pg8_ZZ!gFDIT9HMl%o1<ze8XFV=RUNmVbjr#jsb#%HE>fJy)G9NgyVjAOsg>J>R#TK3PVGYOKH_G&Sj4B5dbGNQ|XHFKTfKHEqK2AIvG3*5l!a!au!R<mAys&%GO!9;d)~dhrs^5XyoTA0c6f0b=!yn>*nRyF1rzSCJ<1B09S|m7pEv^rp0;)ML;D159v`0whqx(#gy9t)m&%PHa8D$}b|2xEQ3LB_!`4*e^xo?M(}%4LyNoEbWE~FgXNCj9_K!X|U*JW$1M_N$3!)XvmBRvYwGA*HH(nvCXBGL9RLynSMLTl!zBBN)agJ)Q`Unr(@zvo0Jc4!uW_7w1D@_XldcXJ|=Fa0CUE2BdL*OHUqyKZc#beyCKdiQm)o2Pe(ZoPd54YoL3E^l~amB)Yz7{6wCLTsqaSRy7PqE&Ny50X$Z<R0Em3S$|HzJB5~3K&1;_pZ(1JKuP)|_|Dzp-fS7&y`yuL?8!-nZ?k?<uqO3=;f>8H^FJzvOwG<y*Aa8cMB_RInTP)k$Yt@4bv)if5{I%y1P=eB%YV*|`48KEP>XprXO&z13UiTPFFSOH30SASr*NH_m{_jQ4zKPSv@xYAr8W5U7`P!d`J9AxLaP@}kW{MKE+Kho=jMEyq#36Z=d#fSiBE>>x(pVjCuht`tP;<7kAazWk<13osVgb(k4O-TMxiIUFRtuL`0#Nb`!IU)`_n;7W?`Dl16|Ims4_id_I}+Lu4+Lq@s92mbwkRGk&h#s=K!^mxA0RJdgtUv>Vk0qw?P|Td{<MT=MIC;V`QUgubruaKBX_8`6dYn|{)jXrX@7w~&ZPbn&#%2eD|WoeLgZ4uH6Y51DgT)13Un288MJA>HfH&6fn4jR6f`etmW_Yvn!3{tdy3}M<6QJe*#Fh0s!jNB^!x)=VtN3g)93QUbVQRDr%K=>g*SLzHjle<q!m><<M+=bmJswep>l1ba<XHgPLe@#>bYBGua!jlC(`>EWn+;R_-hqsm;9KxqT!qQU?9oug^B^k>t=eVh}GEHrTTuP#tdrt^Ro`^jLSF4b7xc8Q_5QeiH7N%Ry)?-<zl{mhI)o=M1BoBJ0dNbjv_&BRrWs{pXc>tTVN#@bopvgk(%XkTl=_EZW7{iI4BErG1L{s8}7tVM_}Wq5{nBnfUPin+{80dx;nx6JXycUD5>>V$ZK2SdALWlFJ?W79#v-u&b*n-hw{0SkW4ECK$6Poa_^}4&S{0`Wravuv`3zH3|5`nh7qGZp%&xm{?;6RJw}0wja=Nxn^w=BIW+Q-S3|9IOSl@`g+K=G<#weGSUS&Zlu%i^Mx_>}1OA;Z#GPa*<@hxlC4YBIax_yuY$@4<5X*<xozg>1CE$0rm#pvle^_!zoI`;g8G;QkLIutW9R>*UHFG1814NRRQKNNApM@ZrNUY736r?DWePE4jC^=sZc3v7Tk1#0%cYLV?f<}qD7}`dsQC4RvcZtZ3c(nl#rcH$$WkU&6k3RLW9qe!3{##L{<^Q}$1!Y`|Cen)ir%t|rFlJSA1liHE@^6xK-3Id5Aru}YtjT=h4%h9bWHg^GkLY<5!8{70s*M2}gr?w6X%uVDvvvM4IpzDqkd*n_@nfJ0+{pzYx)otuJrs8qO2bx1Be$t@LG;hrwc(fQX92Z!d<?BYdR?hZ22>(A@s?%DgUc7!I>Fz)RApT;m0q&PR|wGSi;n9LP)feY^(QC*%buKHC3<Zs!9+?@{1g|3gfXu<rn+SJ2%{0joAX1POMENyxAnEtsa+XE!cGFZ2rC$j@-R&-)I<^!;nV|$$w`zMVsCXsA4;p4*G^0@m`d5{8>V!YsL?W6`y-M<ott(WS6j3pl7y;`aQ9vP2ZI+6vA#e?Q;|QFJdD)tqiOkDn)dx7hAHF!0-Ay>(vB%^_Oh5d=e(yhpWa_BuN}Tv-{^&J|CATZ)BKA2(9V8k{+H*HxuxMIs0R0KC*NM)B;I0277g~wK_Exf_8Hu0DF5)Ij;z6(c?XJN2wKJjST@_@2(tjtY<*B#f1%M8vEpXDv1h2K!~?+mCd=c<>g$t>?KtB95tD^%a+sja`mBm!tqnWw`Yx#yZm($ovPVn4(u<3CVVs&iQYjSVFfvxjYeP7;8;M6*Oi$>oqhJMZ5z-LSzN8yma-d=(P-&WC&W<P60USd=c`xcXK)*)xv))X|h&x3OX_3lnil#*smB}g(r1|gE$ga^qEQ;DP@>^4=!}aVu!=o((k++DkM;?Msmwn@W^WW)^;KD4!bP+;EWyRr{I;~A_KT>&@j+|ocjd#{^`#?Rm^61LBJ%psH;fND^bEk`B0AbrBwAUw0fa@cox!i}7)v^igRoWEbfc1H7UA!xw{T81@nje?zjSz-qEz(L}$ZD0|#1e*fqivhobp)Odp0_?HKcYY|g}t^%^bJaHf@Rc97~IwLOROVfHvjb~y~#Ihpo*A-W8*hU3}#M|$f;7;|AXV|=U~?+22mdfTsleshQJ2G-C$Zu4f2=M72tQ_b;=>hBqp(!g@LMfA+4e=P@Bw4Y=H>~Nbg!Q;aw-B!12eXm&3{~h8)#yadHLJr@d}oy3opSI??9<-#$|n=1gr7rRD|-g8&W!srhp^*LB|?6!q^#|FG|*tExj78u<VwWkrYw_T8*e-`Q{Ken#C{-n~F21}DUkY10zQ=!id(1KBiD>aIeFkmJvw)0g~;Ig0QZn&`P%0fs3O(+Ots<N5?du%2V>JS^?WXZ<(x3}^Q+4aUwuoY*q!8nR)eHou!x{L(V0ZHH}j$n<>6!T{8XGl|+&;b*WoilC5vf=C9325g$j@;$o`PG$F7#iV;9z9wSS<x($e_WpyMSEx-9?&sLpjRM|Xx!^o_5B^-nH9erV#3ST=-j~$y7FB``2e(m11EbSlNYcv$m9g~C$JmBM0ld&KkP++=v&=x9hU^6@4Zeq?9Xt``51xG|=>_Kxt_`u<{H#*?MUjrwNV2OKcS~1ZFd7guB5oxg`a%OT?E#X>i~Tp8ZY*tbxWm0sM!Wx@A9B|oCyo9)6*<!o9Nkv3a8`pA9Kk-rMW`q9tH?3ozHnSbq5@kcucYLuC`^s0)6x($#Qq-GUs5c$D5lr`Q9_kZ@;-y%q#I#z3MwU7+dG<-5I4^cS5iR2sEuF^!o%b9TLc>M*K@Af0P1u0>pwAO20WaE)Cusg%N5NHY&^!W(xl%av%}(5`&5kRqV<vQ26w#?9uIHnA;Q-q)Dmc-nu?fp*Y!sS=|C4jyAE66Fw1pVz(nXe{OpJC&W#nwDBNKtw*Ne+=8RsikMcR|X}2yjp0^)osvs^<+j>?Nuf$=kTowa)Uht-{047uZa`p+8?8x2<VGA`HS>MTBJY3@CpgdYTpwJ*w8YQ|lX(e%z_0bJB=xYyA%sOONZQv+Kt|6`sPv25VKFnp{cd)TPGl>>TsZDz5GQ{jfT$mV#>ncR9)5Fq#X%9eE0#4v8SSNLe=xDo{Y%JsnG2p-k+h&uyp^ZALVyh@0-~NM%=q)%^^>|7omH&;&2!St1CYZuXz0sUAKr7;A968;5;MC#I;i5n_+5)uL_k5`Aj0$<USJTxAM7)6`IaGkOAiiB`E@yr#P6r^7v~2*W75c_53ID`!C4;RxAGl|iGBLFeSFI5NZa(SZLa8!ii(9#6>$P7AmJx+BiJ<wgR-529JR9oTIHA4{pE7(aZ$;)5h~L3MN)@EYP?ohgG6ePDPpaNO+=Ymn@xX`?<A0JWshH1#A4#E-SiTY8CPYC{q2`h@F1!uQL4XA5uzb=uNgwOglL~kpZq>~jhC_aa;ULgO4Qbl?Vd2y!AFZ^X!B1tH(><#XY0l=YORF|vGt-RouOG3Lks?3j4jU_`C<@5eNV|hWjs<*IS}o65T7}-g(j5r0wWnyFRS!V7R_#lXO}w%bjGPGx8B>X@;_8l1YnWCJrPU4)Yv|Exi+Cl(xOWuubXv`jGO|D#-f@iMKp`E}ZYJY^Zqk;odbyUx1*3ZGdk?Tn<4nmvl(ENj3LuNFJ8;M5=wd}@;FnL|AEjiIYHB2Vj>gEDjqLEW)?6W8WQ=Y(>O|+B<7<fm#|<JZrFv?~WW}vy;I8FzWu>d4W1{)>zW(oKD-Tb`Qo+PE12og!dtWqqpO4OP0M#XE;6?2dONz!Ypr=yB?kUXn2kijXkg-?^$7D2r(U$vi1ou3(5j{Ci2hfmO&Yxc`?#F^PlT_C<Nulfs_KRUxLk)W`=;I_QNLy^<M2L7DX$Hdt3)Sui7gIqj6uF*ocSo8H%2o9ZC1Ud`fnBHlPW{0Rr2+>P@Xs~9k(PylT^&w*yT^rqs!s+dZMuCm`)+HPbJ&`ESAn$9PDdi(crYPBwRgxRF(c$NA}}MKR{g}wh_c`^g1(0*g6Jc4%Z1oBQ^2N)Jt|cZ1KYu+n39VX50Swt?O-(FR~}UwPc@sq3^DM8bffys3%UelDX;=Z4=W<G-o%a1{sXyH4&2|@nWteM2*?sb&v<pWr|ptL3MNO*)BM*ZrW|f*9C3vppTRCb9HNHZ1cf*m1#XGA@Ugu%zRY-og^f38OGMi+6`UFUts>kli%ax{en@Ic5FBcN4iF|lYK`mN{=6Ok2ZT-0#jp`k!@Fj5W<kfc#@8UGTK^iAkK@J(x^aJZBc*71p^sUBlDG^;-i5H?YaC!KehVlK1wSt$Lh7kpK1K?sLLHakcTOa<j!)%`8(5$3u*QrA0q73&baIZ#Y#}Cu2Wx;V9KN7|e<!PcOdsYu4%es{qK6DWo}VAO2t$@Vul=CYmJupRF0_3OaCnukAeN+dcHB1YpZdxfj|E@gqE~c}we7RSVSoaCk415`%6zyjbN&E_(~1@_j|Fn8Qce2;sqe+AIv6Dd$yD-H0aFFnWHL%xtCDQAHy8OpNtW(Ak14n0Z|k*{JhumopaLFSMtdz+cx*RKaAjwPtPCbK8XB(g*E^YSVbiX!3;IL-^R9;j(ZGvUcS?He*G|zbQ#Z(tw31GKMOYbB9?YY{Wq9s!2_{o~J?Z{nl!6sMSU!b>s_o4tv74(p!Nw|8eL}ywaxdG}dGc0Svxr;~B`$~lh(Vhy>^X-@->I^s%07Ju9(I$0YBiQEahhds9meAatT2sbS{`9w2v~#r=6D>idnX-XY<IQ>^s#&bZY}b6GpsUT*H4T4GC&Ec8Ug$pTQZ*ek-fmW!MHS?+N%{com->Pu+F*~)g2{rwKtJGW-ACNdR+!BO+p^4K`J+WK3MI&=Wl6^OVpn+%=VJpYNwb>K3h>ub!7##L!7v-GYfYZGAYk4y%f3fqQ3ZIPGYTdSEj+lRo#Ie0PEw7U{P0UMp^}4Od$v2P&mXR8Y!W#82bQSfXygbr9hL=)Fu>0_6|SVbBHk=@t2NRK7Qu;_=k`-n7^EDDa-Oo_Nj-1g-qM!rp*~B1p`&&5LObq!tx8`Ep#-xa5I}35g5;p0ElGEs;U;~j%j9@)53=Z0>ZqE*9;M?zQ)puM{G=doMiZqydG6Rp0O2)S>7#MX>%@O2hVtX3=ms=$Og6&W*4R_cI#{hwam0G*Wbk+ZQ|<*zGX&lR%uOQZ}OGvUNnXMx%LN+S+>4tq_wUt)*qjB6i_9JA0j0kc%)xllYIoR|Mf&IB`Pv35HhNXq^5>uleLpGYkaV`kUds?686zs+fXW=aKD4vc7E~}CE}=}nlWX7ACq(gMGKemwMf5)VF1;*0n=nVpRSTxDU^Suh7}z#$Ih}Fh-AzWw^HBZXol$-yHPa>`POTnGM(=&;gf*DR7oz9WzJ|Jr%|AO7qrzUj;J{{-&-|53`<p#oN7992~!j5IkqqfA;{&r<ZZ4N1qx#CLA62zI3z&7z=W)+v3%JgvQjmt%X>E?#>{I}uAj}o;D&&tDWk|fp%q%<Y!uPUY>8bi3}A>KYSDXtAVf<H;}bYFDcH<t!>71ESV65>=CmHvQtoE{U!e!-b9!7lU$m_wPEJ!O5W$Sy5a>B}vzqueI+!X|J{iitr@lrsBrSI9lWjz+l+?520Fr8fZW+lgSz_iIGo|^xBYrUJ<y@NS5h6R1d?(R5>(%vF!Y{C!UQNj|N!?7K#5x;7Xfsy@m~VQiUTofOp?+E-hJ*dZxE1A8%tXzUuThY%HV)tYCXBBcOkpOc3mNUHY_(0+858tJr>kJP%F>)<e#1oPrLt>~RapEstLts_xrqg@%yDaeA&v^K?0pAY&kU?*k`+7_PJNE<yKTod%<rnx{8oCwnrZmX<?TWq{l7fR?br0qBTsmWpYYA@XR~O2p(SXIdxc;m;2Q=+RWg6nj#yDA>3_Od_iPYc?hp>@;?dJDEVCarIRcl?Z~TFE0B%}>iLs$WcvX?eIf`{zNDv#$7dCxwDtE-J+XSMU;6mIl!br|So}_{i`mamH3>wUq07%dvyGwXGhaAp~hb6tKUF&vu_eO_dciW&gkLEH+!leb)-&Nm1`-BUXsbm={Ubhm1eNgC}do;^I28F0lp3oVcP>D|e2~Nbj2mh<=my+J)`qnpAls^@awe_Qs%r;7m9+0gD168ECk~K6_YZOvEHX<}gH{LY<%E3{Sk)&zNKfcN}JzZ@Bq>wi%LFsRRtLyn=pGggyeF);QV(|@Ds=?L5W^uc^(Qe#R_O$7AJN>@J0tn95F%=!pEV4#XG4KcUn{wQBz<v*Tr0>e6R#B$7Wnb=%a~Uwaq9%?47|llH5{u>Od$dNnGvfv@W5;d<RF|ClNSycu@h5ftM+sw_!N5S2Q2Sk|!nmBP!c!{L{0y|_+>vVg8Nqg{uXR=RY3hF3>`!bHd92RS*++g+ti#g$3G*~HItL8m+p{F0F^-knF`Ea%J}VKw;<slELDz*<)>(P&JPb}vZr}?_R58wI_f<&;Kj$y^6Bd+P<qE?#YZjS85Ib2B;Y$0E8**##B%NW+FRDDarC^bLA3_8b+vhHq7@DOcJwd`2MsYo=xo$;ZoYKLAyTG1IWqd>>#YH&XQ8XFj#LIMRVeiTyi*KkY^l<(7-=Ybe6J#C1AcF>;&IJ1fF%m7XK=2#3G>IDNG(jFPGC6Fbx;4Gi21pt+^(fehyYTJ2Ko3iwuk!k?qJtvtVp6!2vttnVvQg0W(?5alp85>4&TGtgC~#<AC2ps>#zL&~yzw+HfF{LHJTLl1$E&~Qmm(_u++zC#;;JPkL<K0jZ(L9rqT0jm8v8h$dl=Jq1I3i9f;20-S!*H-MIyau=v%n>hPrs!)RjL78gD!lNdisi>VuTZH|TF0hLusdP1g+NHe7j4fatYtl0%N_3zm6UVL7Yb6BmA__Z2HENa@t`J-s!U32AWjuaPh>3Se(#j;m(ORnsz*&66#{&n%Rrq=H0rxj|xHYY;^&^Dnr{mIwLI+io?HLc+OV+o*{F&(WYr4~$F00mSI?A!{Sfm6=b+i=l7NYIx5<B%Z+CPrDzI&2}cfRuF$|-^xB4KIk1EQxeMfyLi3o3orj#o?$0U9^bg~55$wv5#+W$xb3-Lr}g_gzgG>|_g?YNV3%SXa(zMq*l}kS4IFmgYw{_uTCg_&L~T@h#ee`;RCz<xkbj?WM-3u<x8xVai);BR`a6!0IR0}kxN!Ye=_3Oswozr?K*lng$GcJ1V+n{aw(J|~Pd>GQ+7vLzEG_U?#sSq1nF#{m=pp)J5=jWz;B00!CdZu{FcTER?9tQAZ5dWvCieT1z?S+leXZO=aSkmoUWYNOwY253gn`kX4&cfqI1m@})1Ub5dT&XG*6^)|m&qN{X2ubnMNFQyXpUwsOBs&RuJ2<byQrWh-Q}o5*`#E($B(wt$n~-`)fo(~p(K9hD=OL#FnWav`FrB;^=W~tPaw%Yy-N)Qb$*1#re{Snt)4}UNtn82zb>35VWdVWWmhLy<d;QC&Phn?dekYhHN2IXHyW_@bqte(^Y8y704j$rEWR?#ROOtWuHraSVBJ#Zej;(0;wb@iScTtS(u8ODvEAIa^=LF+7!*l|ilXZ;=pCoWkuZ&|OHJDBv98rg`&20IfJ^(CMC*L^ta>_tlB~}1ij3EfO?t_&9)e-hYA9ATfama}K&uKw8^Ck{q3T)#SyGvr0QbH?7o3o#JiNs-@O>owOW`dyzb1-exibfh)Fk5*ENxt}8d)5n=C$ZM?C_C8&*@Tg(>=5q5Davg$Jal>!4j$gLJ@k)HbC$eg~}0;-!~whjR(C^x~aE8-lY`i9JZ+9t>qFsbO^p%A_pvR9yLT4QD@HBUd&;3Dvb|+3qf)aIYI9h;Oo$qX+!YwWP2h(rvScbv<WRS?(q>IZ|!Ws37?FuKAd$zu&ddDtcc!n+(evS;5jvWv{(2%M3cBxJZNw3_3=?Kbf>)DQVPzZ4Df8%4ZU@&VvwfXjXGdWA8)tZEYsE0hOGW!3qY3PHlYdfsM{jIhehNy9)XfGKEFIMeE|;<X#eQe+P8?M1SdBiW~yj!7pOZC%kyb1C@M?u!Ib}-)T!cSEJ%Kb1?jbT51K_D%Ns=XKC47Ns+vHUo_)<wuhp}4S|hS2M5lK>^7Bc(f+x62d>IQ1L<5bZ0$6nj&+Md-wa-9&TCG5=hAUP*I`|Qjy|08@WE4yBkcsbsty0L;E*Qv+i@Kx5*gppHEvVx4NQ?XCoe)T`Mlb^z_W`&vFIGP6pdMhUJAkA!aha`?4&&BS>kTC&(w_V>%IQ|WJS;7pKYHVZ;wjXmB9pFa7F{ngbC=ugZq4Ti-ha|#=}@@7_Hhq;oDrNoIar2mAgm_eg+@e2G|`XrGO9&oz@)Swr?dK#vQjwMsW)m$4etBdNAXKm8$V)0Np1BM^xP`1>2i#t?h#d1o<Ax*FcaS^APbS7XTWA!XtgY4dp13s36LU+9vR5-+O8KC7n}W5zi`Own^Dg9mS3YX-mHNYgr1Qk0eyAt&L_0Sios`-An6tV#D@&U@hx9WB^V0z8dzvvx>F5Hq$fdy;GVA=$qSW7+XefNG~;<UbP5<U*0a!$)S+IaaS}i*wX>OK&{5l~tLy1&&AhV{>JD4fNN71XoreT{>}qrGbc`|d>S%QxB0|}ulnM;*?vPSq_g^yZB^teAvUA~Be+HzE4HPHV>`j3N+i?!`r0)BqmG0X?HB1f}ss}i3o~$gS3FM#->AeqbQcfti6(m}qMg|xSG<smrP~o71N(CJppfBv1t4D8V)9H6vU*~}s-}=lGgu6A#waF4LSDZaVkY{nd(2stl3V6WXH})3kg0PwH1_VeZagQ9VZ2|~M6oWia$m-U~EaKvEM=tw~gUm3~DgGXWxfYjLgTX{#7>)Q-{?`@Mwzd)%@P5Rq3og$x6~x8E^vvb;WG=9IL={0i6%qZ%rg^z^UnT}p0BwNO3ck&F8w59JD04?08}w5dEN>OI_Qs8mpt7q(*anHbv2C(jCTTZ<vIf)6=^_5*ujM-8A~lC3w2Q6V1>6~sLZDhi9^)qN>NLY)Q1l)L^(y?v*Tmiz4k~6=nxP2n3)2dA)MJUiM3x0^TLI$)J(25QcuKJit!LSmsek4eK41#siLjI)5__swau$!PvD*Bf^u5`|ZrXrOPfJK|xpA~Qz`nY%g;Rszy*QAU%R}j^<JBmu&$G3SMhXT|u(f6Hpx{8xi!kO1eGT*|8hhaMr8$7V_e==mnhgTUVX5A_z@HIsVmN*j`_Y}EoHJiQOYZ+m@NRyFb@ud9y@*)@kj5YnTYcbq)iPd$zb@A{o{7WzVvzE~fM*Sud1+7?t2sVr1Mw&q0t3|86=aO(x;;seH{j}2JQmVKUyw#JNRxDnq;gpiP&%K<$EKP7x#Tmn;YSO|kZ_G6lT!bwnv926*qI_4sVYP<$9%YOvqaiM3rhXIvGrAxx!D@tAh4j}q0^aZRP?>qUA1+PO&x%H#3BPioQ5tkS|MXUF=p(H774_mVC5AVTbep_9y>KE&X$O@oTUH8g!zN^9G}V&g)=@#1NhHSw$)J<5**=A4LzQ0D#Fw<;)ekIx`)WUy=b7T3$&EE^MSrF%|MPf$wyMu%P+Ohu~d{b^eN7YrKOMO&Sjc?lZ5@eu;_?lz>Ql}BQ+@qNA^>Q?|^lt*v-_JYowF)Y$;(RU)?hB>G!BU>BrNG#zM&vOlwdeecn=(z<RUJE@dZAq=7*F{(+`fGnp$K+nRi|0Gnv10uPa6xy0=ME^dih7LWnxAILIbP2I5E51}BAB0R%tLeH-HrgD@x+qXn=`Y3(&pA}Q&S^%_1p_T--I{Hl`>}>%xYhb|;!-foxL|^yC|16jJi?*fL&SZf4C`V%Qm@ExU2#9ZD2tg&9&jKUZ?WY2tmbBM0&g1Ja$sEE%D+@N3`LYlDq?0=;)Zc6gK^xi8Y1(TeprY=m)UPoNHf^ljtg`;2tH7Z%Mt9=eCM*?r{06`TkZx6-d=#Y~WNm3=y|LENnJCIcKxVD=)^5Ty>_Ui<aP|5n>b9k9LK2&libiPf{sszFr)2-LqAq|fjcQdCph+#s`uv-ez)}~~;J!nVFGMcf*s3O*;KnQ$Z)y+A7%3HGuye)YbOn1xV8w1eg?(~%743L}XTO)IrpqsiL+yfxRdV*B=2aBnE7D+x5=pYtrU#yzdiZ@@8O_=K4H(<=H$YP)<Kf+iaK)KQnVl`^g$@}|TLxaKDWcH3rR?p9VdM<J=z>4sG#!~k_=p_tn_NaNl_&Hk|9IHaX+tWkw!-hHuarkn|Iz7U2An|G4=uzs;!~+KwR)tei20eMe`!`ZC5zOZeq>-!?zh6ojeJpn$7rN(DqAM;uH<7ag$mq!#X0d*PJh2KkX6`MG+$ior!dzEB}Yb*ma`KVIKetRMg6IlP2q|di+jb@LmSG`I0xpS;0|fh6`cp!riHfN{XPbxRF=}!D6t8{#fx>WNGvvI_TRd>-<HieJr?rB5@IyVk5G3?woP?sk7pOC%iSunwl}5roU%oWigZg#@S!}T@<_Tq%M-S|+v}&I;@$`Yd4h=Boa;^IV_MS~Za0*+Wo~zaYc$#ug%WU~(H#^VcWntySy0hEP1%A^6!}z-)z@XKcW_d=YSC6dCWqDzBpHEYZXjiAk<>OcBW0Vp^bXMjDkY-ejL2g34yZuAMF|ZUm_HRzra7J1;wPXYf2u%{PXH<Ir+d=q^f&3P3v5MC$l@|AVc#M43>%WXCxV>rf9d=Qo`4^?wsr;2qlg&*eseOg5sGgSOgv0e>^Xq?Zbr@@VR+ttzc@f-J+r9`L={Unybi<4Rn1p12H3kyr#;N;C+z|gvD~3`c+C(8&0D<^_H%^C^Px0m2t&aP#@~LS?gMrcd2UiTB{=<AW4<y@5m=DK*@3Gu(eH$lhfys&U^f6(s{4ST$P=K9EG)F6gLqQJ`KntKl#00**b*}S-u87OuAGYsSW$=)fq6NoKZics(u<o}(t~a^9j6t<U)8j3{vB4h)wFkw+ct*8vxwO}e@aCaHTy(pwaknN72?~r@-d2HMnUmTOI5$B)r59xGou?HMSJ+L<up(`lQ|VY539zcXsndDNLp$9hsepInG0zJq?{Wsqdtqfu_*~}Sn12{@i>PaK*?n4(+G;7zLud`cUh?=*BocE^#kCExYo-GpAFXo1$f7oRv!S&ALtxnf#NhOf~)Gj@SKHc<(ii>{>^`JCg`g~&D=iV!b`I|FfU$~@kM7$tyKz4(P*k9tq4w+s_R{Lc3qOuX0!9rUdyHOK*yYf`9t<U%K3<C{1whw8y7UH%>QEELtj`}R-FmJVxAPsr!netjhF~8^1VN7cjos+75tAlrQ5hVRxSp*)tkaqMwI-36}d^QfCW!m#*1Ulh@+2dyyh`$?~xghxh*klO+6;~nBsRu&v)QE10oX-np*ycS{@KFo>+^28hX6f!ClFVb!t&dhui;DZOL#7IoN~6VGJ^Z<@y_b?z8&+HH14bYDCaI@H?%ld|x})nr3+Ua-`aJT{tItV!p8>CD{{>Ttk*H{$BJwR$P*sTP&Khr<>W66VBx^fD|4}nMzY_=0J`ZT0(Z35O5Pk^I5p5lR<*G=nwX$j)AJo_SQ$MG*YO1+52+P17*6T-f}}khHKQ8jXFz|mq?u$Vc2xMEEPwMo=+#xu)63t+xja%Iq(L=wa`+d+dlhpzjAzLYFspIYBb~Ap?s(~k6J^~g4Fy+2Uo~NiOxTC%TZjUS&ZTVN^uAkJn)p%0nEUqYZ{lFtg5Po86!oQcNlSmkqtqtJyGk5H1GxbstH;E_Xi$QN|};O$?ax`QQ9_aBKw@U&{hFI0XG4eW|@`%f{?4B>dJ7K$Wbk=hG=lBZFdv6y_~x)hh<+K#*xw=(&k@rZM8hp{aw-xo|Fy05pkOln!$-+2KNzuj^5o|Vp+AmoVGe~@Kq*gUcIi}-fn_bxvu)UdJT_S+2&)pmq~SHbJ=V*7wGc=<**#~u`2iCf%j73I4!PF1v$%oDpy@-w{@x8hCnTQvUOBxpvvRXK2p5sQKA(3&T1{K#>D}P%A#yQB--_IxkY*W5Q#E<Kx@KKN1F3cZ4NevxXG0pjY6a9y1qY{D8_=i+4`DYKptkO>Ymx8LQyz`K~5;C1sg#gkWyAbyKU^cRaMGz4^%3G1=)j=N@ZnmwW3Il1<ORhaAq{Bq^&Q%DpfT>V@aW`%Y%)pTentAVxU1u$+|p)WG081FpIl_)LI>cJZpxlg}Ds1vZ#|e6wG=~R-uhs(Nxf=GGQKOF*3^U_t?2TzW5MI`JPk$e{v`EIr+^uo4ebojB)yNej5?@4>mRqG!Hr_3^pgz-@BRF-}FgoWS(?R$j$E19rDI+rcXu+XGgivDTI+y7-Lh&+aG)SL-`ZFts&xasj|_gVvgy!vU^4eOCfd>%6Htp!I}&m^FH7)QM%7nu@kNPTR_ZULQ<92jg(ZG%7xUI?R_r9{^^K9ZKek}QZ;=%RTX;?<H24wHKpTbDa^tEYKM(waZ6<<%u!rN(UTHHo5w6b*3z<NquIg2f<7ixDsJRI+m_|Zs;wVe7|5e*Z7%g4v{Kbpxn5M|d0)wK;oO9!&O{4E9GnMpB+IHu6@}V%tKDqEOKMRl5=^FG+ZL<^Yq7GHmMUeEG75!0qmf4=ISn5ZN(&UER9?2JTgtl>i${o<f@zi&CfAJ<Dp+V7PLpulqd5o-G;3Y($^pWcBe!!qMY?^f$2y%(FXEN`YOxx+k;TtiH|h;EN;#}vU71wX3U;~F?LE$PYBiK>4&>25NTZF6!XTQaK?`XBFsT4q)v8*-@d`?_EB^6rl6hFFlg4=^GfalS>2g<vPXJOSWzT~`!RkQ6ksv{H-~#2IKjV{9N;v7uj^2^sdrJ!6n~_HN@j3O8xrqiinGS*s%s=6KvSpNXI$dUOr~GF7WRe}vkKv5{(`BUV@<H!!>e1&vNTqyH&dA>I$#+fkk%uM?PDnf@5QN_TBAmP|S;`nEmHsB>2q~TOX@rn6-KX;XJB4xnH~i^MyQfB^x47`p=P>?CpYi*_x$=89zow7nJA^D(q%|}%LP4iMMuC9>rje-KsWS}>zv(->!+vi#<)m^WrR)qf`re!^nZgJm<mOHpEq(F1rR+GP$Ht)T>=^r-vZPEU<bRUCo$^a<GWF)~rtDIB`^$gOO_4f{{@;(g`Q1CFkh~@HJMDgRN=loVGQ0QmjC@|{z(VS95*Wx#YF6S_wvXLf8A1nvNaw^-VZm_DDQ7@DL$ejZOn@tp5n&H9Em(JBoD)UJN>=uWrG}tSSYa^kt{=*X4@Up5oS8x5!ENqtjB5_nar`;Q42Nn;fA(1|Yk;+t^M8FUwvy?<u`dHbpa6qThry-+0+AAh5`~NgihaM{o}Ff&N}YN+5(AiZaz35*T^m@m$q#mCAl!efv0B}-SiBEcE9$hU%*63-E&v3aPL;GC=ZgadI9$oy3^z{O+Rt<WmS-MiR2G#0sI+-!p%DN8kN^Y;gFpZn8jpu$@^Ca9js`(McORr7hf)bo1PEgW@u(P)!jJ%DP{t7iB!L1nQj#_uh&n6?I2YH2SxB_K5uk3@-b}X6*7esB6#wil9Com&ngG!l`G2|J*0zSFkH40;_OQ6Tem<y7Y&=Fqce_v?g6h)S;Y;FTwqwL|>JfXnAgyZ%h%&EB-wK$5z{8AIq@`pk6h8qBPtOTFEKoS4>&U9FO3p^n3#>^h0RyW57dDO&3nSYnhu{E(*$tad&<><eMCG63GGaKWS1+z45!xf-&#g+^?E!v3D=BBRXi}@%y9+?e%1!hGRDDx`((VxsqQZIzZXuO{!g9qzK(B=DQaD4h7W!7acv#_33VGxBiP%@&T0JU_2;9sbF8eUcDGd}7&@5br8+q&Jixx@t`LrE3$JX}i|K|XNIs?V~JItODSDfk$3#K(z&%q<iY*#XHXmM6z_0}Y-gWQBp_pSS-3{V}sr<w~wY_^bH!g0(7aS5KN24Zy8>M~@KVwX@Q$1lp1x=+05h%NwdkHoHSbeY`;B)pt&^J9JfXLXmss%>RHwM(&q)dDNOHeJrLA?2?Yo-sB6jgc6IIgrs&edBw~e`POx$ZNg495@6@HG)57rPJxkL}9~p_?yIFZ5*?=6E}$`!735m3l`<2m4f2Htx2LP00K`qy;kmny5A-Dyw<;uW){22<~bhI2-%i2`i`f>;nJO)iO2*i`?4Hv9gjD{oDEeh7&!di#ajz&70H}LcyV5v5yE4h-AjcvHt9)#e_Q8Haw!PsWlITM;y06W0}j<?{56ga@f_7agtRtZf1_!X>OmWh-*hJqv}9D|jnVZxq=uVD?pxplCbnz6mYd4B+8|=8Vz_iwH~KphoV9@+ny_kH$y$>}s%!*D0K|C2gyQhB@*{;TOrr#pE<XH<P-MJf!=xdBd>xDmM<RhN44oLKN+I4MqR=hNLo0TJGZ@+D$U95fQM2`u1ZUUSWVYNC6&o6+gZ?);@thKdHVPab)4$8h8~OwB(E<8N$@Y{7zKZz|eNsR|X*Y@ytktn4BlL^0aYC)FfjP2lh)B#OA(F<-j7$0ARM<JwPHZQ=IZuVJ%Z&p(q~E(C#<=OCw&2U*_>fzZodLK930u4=f@-)(JGe{w@wWH=@Y%>i<<PrY^;f0MUy0?F!f@#4M;Kfe+BZr9?P<k{GG3o739bGN<Bt;wlpEAfkxx9M{#f!5x}6!!B;mC{*R5C0Jsz}gxneGxNJ$VVv87$WCR|H^Isi7|t(m`P29&@3US;80(%=9_p(LGBHEtyl*acMv2PY4|HzMET;Jmqis|YVoe14&r$cNe!1Mo*W;szN*F?B`x93jk}ann&pCrslA$K|8-w;^&3V{eNT>DY&TCM<JsTtIoAj~`FAu3Eo;jzu^s7310>q|d!wpIvPwx)r0G50JQ~Y))RIL(@PI*<M5+*AGSvH{;h6+*EX}XK;2>00N!QT}B3-5D=Z_gdPrtvc=5-avz1kn@SwbhW7wQs*L`&J2A^WS3%}2Ow*8|qth8joLV6a`_&By6POSKj)DgIhPrgX6HHJkk1waiZb-uWW~0-A8hWCK8i786)${ePUuTvaBxBGMnHIvJu}+9N`Zj><2NVYP17bGx7Q4HfkYBP9yZ$DQ39O~NQyoD51%Loz8}@e9P`~|Cf3{v^2Kf(AnKEX<@`h}+nXoa8lgw1;D9_jExJZT;eR5A@V#*W-2<i}#SU(B9(^oD3brW;@K{B|D2M<nvOg4!obB5&5BTOxUd<k;)*(OCJ8WPvnW{Fp%Zf-EYLEKAfkzYz<DWT~(R^qFS`qSP)S4N2Qfk&B{?Xe+<$JK_9d9Cj^Lwoo1p3x0Ln9C&Kc6V#jA@3Pj;X_^mbZl2f8g?InoO!68tXPa3n_pt3|KXYPQrm1{IExuqZZH<REMj&5^XM}=bExu*+ZLp8So6E?$mA-^h#W-XBN^eqfmpDi!Ah+RHR%Kh_gj!RT`<cd)G|D-Gj$4<)yn@iRRi-BfpX-GBy&K*EwIBT&xndvbVrj!;oM_hRJgKWHSYU6;2wu%-{T?x@i+I}Po9!O5$`5ve-mVE?l<fVuIJUaUBYcTq(p}pUV;BIuHi*ytua&brszhX;)5_GNf4KjCl?6uom8DFP$*Xeg#o&3DQK6t6mFw3yG-6QW$hZsjEp2*<-P_K%jF)7n6L)~XadMu%pt1TU7{INPvQ>}6~`Lso2r4=jbNSQW-DaZN{sJ+R;N4)pNLi{gTia&8G$~3y_FxU8(CRzDmjX5Y;9nUPQrlx5|=}VDH2nl2<RxGYND9ke>O2i5xBz%x{Y?wS6#zP`%K{ob$&q+-%>ZxtC3f$UM$4DaRi4!GEGHMRi4e5rt3(mS5~mX9S_Huh{Z;f(!c=(54EV$6mnb^_dJH0iqT|NxW)BtJ>at>^@sf`eJ59v?~ff6*%Z4DQkds|X<qCS*W&9=t7`|B&ITM0dQ*_Z@4sK2!G{$(@NDJtqan5HUI*avi95LhdYm@txB={;R+kw-^*h*~Tp<e9NJ5k_VN6ik<u2V-8Kt4YNv=9N3^$4=e=3uJZ)||?N)>zk@r@)+W7o8aVv@7xEkmfc`XeFeB@`4C;XY5EO}k9tOe_CiDFQGrtphKGZ2G=fgCs;8-@smQ`kJ+A5zknPc0Q}PPg+t@=NCYI(do;DWwqrIlDgjybsUe$#DvNJ>2Q*r&lvm|qp*ls6cSa<LrCb{VX*Ht=Cuq&WRk(3TkRu>C)t4tUHt3v2^q>oz;OyVW5Ijm|MPwOb+NoL_u%_N_;=6nb!tW@zD=aHLfJIP2}W{YL(C-i-$F}@z4G0%N_lCM#j}{k^qL2YTTFTklpYC{WqcS{@e>+QY5)fJqoKu0Gyj@yMYsaAXkXxj{s?dt`#_@oCGl?RlLQ8{U#hnBVKZUP>({2R?d8Za=@yb}^%RgIiy=P#P$9D)AJPf`ZNsDg4VUOqn2<C}g<v!aEKwTUR#Fn6;K<c_IL~aAV*SbO2DVxt{&@$-LSY!X(rJT$BE1#DGth@IZJ_T7mr+Q-I!-=Ew}ja>cq?t-+657T6|O8W7(D0)WU!$!kQ~;tO(nM)O!m<~xOORaBkrv@HHQB8l78CF^AU`KF27tOL@mI@I-|RV70J?iOxGtE!u-0AHmv_D_TrLxlhrZ+vc~B>{3Hp(9!O_d`FFncx*FVcsghW3daH0P0?;KnyUM}iymFxVDJnr}sTeUpZX=w|xlW3`C@p-Hh@mF0mebdxTWKU9!)CXe<u~vp${+If8W@j-7uLooHO+;^!X~xD3|<h*zS|Ga&Y6GOzwlGRT9Jmn<s0&m0;=OZOL_SRgxI?US2f82KIRMdcNBv17RVrbtHRZk#5kQR#wp}xk=?Iw&mL4kFBUWO_@XcpVDi3(VeZJ=HxduEo#9tq0xLa*oFL|}+c{A<joJGf8?{2mE>OR+$VZT;sHf+G*~%lw0VMJ2Mh(Hmt*zf<k8jY;B<P`K3eXdLE3|0fySvo3iPDxCJ(tv?w6A76hP+4ogM>Vz@PN$i=Kj7Oar+C)P~~&}5Z0rijQc{2vYj~MS0{j&vuas1Ds9^Ai+pi$TFVL(GV77^h+8+A7R1I(`}t-xWp_JzwirH)nPg1+MpZld>peBCO0}ld?UGF!Nr-~l(EhLnvn)xrX`s7Qk{sPo^m;2LsD<Pc;~alNbs+Y%rWJY^Vrk0vu@aX_{ZS_(PxAt&#!ICB^c$I0gM2t~hUXiLe$y@n^mem3l>Nz@E%B1Gsd#jb6NG&t$@Zzf?|4c|6eL~-L<l-3q*YS+xCftW%du<c4?ToPp>V)1R|T*aUD)kBsG=1j+}c^G=VZLb@MUnXYNn3s*;aN5wIwKn0E!Gr@*X~$k~{*MkGj2X+fDbLvSSwR6ybSuE!ZOz$WEM7J;gVTl9j<&LFi5|#0AhWVN0Hwl2oYBXg&D%umEjCh1bs+sVpU-)87}wiRSbUel0`>y2|CDr*%)@?LtXekvd(xsCr#L13)Y1@b4Do^>L7?Nz%=&T`@394+7vz<z3XBP*o9(4ist~&Lu4ouxYujADb?Vr+Iz4IclklrYID|>eDVp(~hc^<{vr19E)Ty`D@to;JInbKR2p)C+u}R>xNFO#2Jkia^r*~p<E~4OdQd45Vw;~X(kS`>j*zEF@o73)FU?)TgSL&B$`br2?&oz>FsqBPo{IWs16l;46Tb1S#bm<&Z*g#LPOm2P@@MN|4xg_$BI3t!fmagIYpUCG`?xk0xSq{r-R(OIr^<Lo_)Cj9{a5yHg`ogO`cQlIz;=t#E*&O2T)y_F*LJUni36<uvINivMLM^9C>h&WbOU<Ykg#f=`rY)Owuelsk?`#a3cGy@ZdE%>+RYw(Q>1YN2Hyn?cxSRHzz7^U~bOBwa4TIA;e_8cNKUZ?s+X%Aj>RQTVg3%Qmjz|l9;1nXK+!-wuK0_O2o0Zbb<3sDotGIPsY245U#6pvqAB0mOfLV;$4q5<p<j(SN+>{)L2^0f@g3e3(kg1BMQ9IiwXw8hm#0VQsWxdCs``4VmV}?{*rX~k-tr(MI#4SF#ViQGY&I64eWc3kf30h7jB~vK%3->rW`uZ<i%|Kbn|64RRXCm(6=X6P?_Ss5@l?2?ee_I(*Vty7sP7l-F7zvkr|X>Z3YqacV|c0qI6t_ee4Sol;@puu!SKQBK0NDJJWEr1N2p_r^4PildKm@T^|zcuLWt0e_0mb52yND9u|k%>r04p26@mJ!v?Rww0TFYphCIn^swz%j+_LlH|IV2r|N7k^3EI3A?#$~g!t6&M0wqHrsi5hs;~6(wbZ_;e&mwm%;ZIHXMk7aJNFJ>hU#?12>4D*ZX;L}%lc)`ZDHe+Xtq8ZA(G%!vQt^t)19+EpzsR3khT;w`h9%8jDQ9We|HEeia$*vb%bBh=N*1%<5wmLD=I?3<@OCX=#^X1D>8>Nl)c=_sfiV^{J3YfL9$j;2FI8Zhg^7sJV~5+D;{qM&<8)+u5Xi-Kl&P<e^pQYd^(;_Rm+ANsYL3d<c!85JTXgzm%{bDyV4}Ce-!e^d3INuzDRdF>a)Ltz`SZMh_Ig(HUI`!&8Nr(K^IRmxrQwI_KekU-53+@Stj*4ISSRgN$b}lvFu^^X+Vpi0e82=vJE)_HA!xzPu7&uF+|m&Or5B{9W*OWkrsDltotjzvqbLGsx&oWzC?PI>x8wU`HQ`7#@4pC$yh4NlZ{=Bn_Q{k>cJ5Ee;oFUhV}JM@HcdO8fzP&TodWJw%=!dp)>3OS0BkBrxSw<58DZHojjJ+A3T3z+>8;N3XTT2$#5x{E6F0p=x|G#628i=^U&Tt_GSE_eA$`epH*luhl3I72;^7tCM)qdDP0!%ZzemMzC5FiO>|kPO-zE~N5P@0Wg6q}Q;p2gT=>8@G#rBX|D8qw^ftoI6E+rl$`}|H*ln^&mrU1d7_pd&sk;#!fQ_lMmIvHF=`$Waf3jgwafe2oR?_DCAAl7~*zidF(Z8NOAJ#peKH_~#8Wzpu?%Tudp!pbIS5}aDhu1QdUqWyd=mR;)DLJc{?4p`pBFYLTHkD7mOL(fln}bdP4HG_i69M{4FC`UbLjYkxwSvoFVyHi0F2^1-TvK%J(o;DOLQl%cW=fm%3Iiw;emV%+yfI>4O#2YE_=OAbhhz=t(*n^I|2FB!VP<jY0!YT`$VjL2U2F~8U=__vC{ZeHXJmltX*y?^0Ji8kVrikiQT^yB8US?kGrjtp#~Qc3%)lo-{;2xpHuDlGV=7yQPN)2}EW!EElhKrzN*!TbKN8o;0j40okcL@4I>^8%tzkG3b<F9b%S7wzNJ7@yi+@_feiiE2PFSsfO|u5M_2{-J1%lcr7Lq_>pG;|bbALfjevmz$MN%$M7}T9=9+CwSLXc2qX^-|teupu{TfA-_Wqa^`mfa_<#*5CZS{#~yE4;iFrbwR^7bS0xdFc8MKq}_N-qHxy-0cES@FXl6Yh`|-sc<dAxu&?!E`Tgy`idyX86-6zk8Xwv2tq=lg5R!>QgpR|heYJJjaB@^+oQYof#6c}GMMTPmZkysXINMpZuue%CXl7&7kXzbcNkVL)+`B~E1c+g*Y^&m0kmHCGsxSWy+Wm7N}z=1O^$`V##K7mb(J3FJcTyy0b-D94PwQMqf!1LxI33@VLTV~Y|}4O&r0DB@Q8mygdKj<G+OY;l*t$##DYh&hoH1%YhjANT(T&2yVZ^-M1S?eLGxINSN=iTpO7cg)xI=Zje8;O&dadGI!M5dew&0})ivrhRKNsZua6h>N^xLA%4VoV=RZmyl$FIzsGN6WAefi<?R6TEw9?AT8yDS1O=q^Q{Z1zu52-(bSOwkBj2{Nx{}5W9(FI;xKQ_vwD_#8+$99?@pkg#;dJ?@Dr4*CJHE`1;yAm>f)h`l2<S^SJ5sCn(Y3_T4Yb*5)+#iolLEBbpxu(}CY`vs}i`I6=$5lO8<(E+{3ha#W0f8cAly1VitsW?U1tc_Z4envi%(YHoKiFZnW1RP)5R=)6!vz>26f5AlhjyZ^Nyw1ksg5{1TO&L`9_f|MV$$s*YXIwZ&^mEbRl?amYQi@I$1dFu$Zwi)p&uj#%9X#-rU<!&>%D|-k2f0XHs^EX)12yG@*yXY#c)YJyczY${?!k{&N-PDMj&Ib;8h{YaWM4&TKAlpd6_8~98Q!@e()$~1ouCex#UYEFswakRUm#qv!Y>qVWPGdVMylhuT<cfM=ZG-GY45Na>?0<xZu?9Wk6Hu*ht|5#yK4j6R9B%{@8|o*v9aklMc;36dNyq@3<n@)I^0?#kjCKN*<5K8kE7@<lSiJpnGeyoPepx@KWV~^SV_1>f8E84;T&rNBm7$tl7&?dPeCY-BRyv`3V%7BZn)XD4$4618Bm6v`5opT^2AO0iW_Rm!pIGRa>F-)+)*GuB!n9nTl?`FHJC=?ygpVF!#q|m?I0xXsI?K&I{nd;83$hfsF%1SHy2WXQN2CVGfkp>jBR@!r)E*86znH<Aah~pZj!B&S><C`e`?g6j=G-htlnaAbJ%g-T{pHpx(5~Vd)TEkCe>XZ|G1xQE^4D;pVB<QAd(GVfl1?)T&kfL>p9Sx-X$2{Tm((QfV7oj7vPR<`?G^1Wgm~?(nU*sTKCjEAlbF_CZBM_VIX*E=dNwgMyVPg&n3WVY^WPia+J{(oT4zp;WyTf8r-YEYV)Bf;k=B`Qp!w*gTG>&(3xr@W}3awewLB%s6jatGsUOAkaj?DYnWkC(H%A5g-5tBpd%A0$NTuh3E7#R2pXfk)Mqu^$q8wqVwLIWg~XFwfa#{31?tYO05AL$E15VXq?Wqo3CJP;LOz5%gi)ze9253Ss%N-`7W~l)ch*j(gERZRRsYiVWtSk*ojpA$0?>Y4#9u(ajIB!4IEghneeHD`kMi=>cz@A%dd*~zyiqm`2JR~{u4y%)y*kIt{N=aj1<w=&}WEhL$vGnTyuj-oIKpecpabA2%qa6YP^i!vcreBk-W%4!w=vyo$PEB6bYeW4|@5euQ{mbKNS~Q9wC+OfNZEYu99M7+*$x2xz67I^$YjPCBP{j{GR~W;O{-)oaUekuxT2=H`W<LmQZvM|669iHnU0T$Rbkl1Ij9!Y-GmepUW>pikdH`Njeq02z-!ZO8Hx4s5X#s4}TbBZ9~(@Glw|y?8t}p$tFYJZESGNM2#Ne^wV?!)!S?*8t-JUNQmF_c)QRbGk3?}t)9{HO%hH-3RNbC2gq{>4<5MP_;{e1PB9!B%-(*<cxKCXE1z<1kesb`B{>?1<>L8DjtleWU_!=35d-(s{g)*7<oH&Q3}GfkK*W3Ehh3{~rjbNguNd}X0cl+!tUsZeKnr|y65?B7N-wY~d9^B-s4v`ap_kA_ktzCtW=1_3ssf%udM_h-S06?o+mL&(kevu%dUb)#g`3gZYJ;0BfUa#~{vjZ*wO6qQ3jJx)h7Qn%7f5m)pw%|B?IM0MW%V6>b>sF3eEB-vs991e@+q=XIX}4^Kq!cPj^a5$<hSEKDA{_JqL#iZUYob#yxc;t%5kl?yseFg4}5iHyYX^!=9#ZdNj{31xkb1GXMJ1O5@!uIM9@O*p@UZ8iy<F{;ti#RUs`NQ*^Vmy0u%C9PKM4+chv0dlA}0f<uoG7x|^WTwXD@0esCc$C16AJf)s4HW$L9aYU=pPGfTnv8GA_fq7>-afvERDMRKX$47TH?8hK+PJ=bsTr>N<iz<YnRg6EySJ*=n|QJ_Edk_ausHk;t2rrYba;&@smRr)UKTw^Rj9by!Uwr1EmpEP#cf!0^o)V3{cA@rQSX&s(c4v!!xZO{Wrg7m#vkM;ae94Ud$v~QBO2lmqBt-ahJLMe>=migxjbEw6|6Iz84iE(2>)3PeIrh{6fDRrd$ZQH)-h?F_Sl(RiXgNoI{)J$iQ5i>tsygk7eB@baBNd(~-qUlZ<!Gm33ha(+ge#bx%roYrGfv+)U{QRtpo@U<N6Jn$>-T`dCjV8;K^m{3cl9kZuP8rx16$q1)%7TCI#^is2<<*oImAz_Ki<u%%l8>xwMbk2_+4wn7>>>`hn#}=0SxYCj`$EQC`3pqTj<_M$wEzT+r$sLf74>ic=sd){EV%-ju=DF=1(Ry9sNvC}P19u{-C)HyhsLPUJ-jqx1vvZTe@2nM+|{B9%G<ZbL8Jq8dMzCwH{@ka%LabJ4|E|uy}BB9%~U_#941-S<{@!*;%jZPOaZaD6tS%%jybO~TBUnK2O>lCZ|xSUH{t4Im6nL!g#TpWgIYDlwn=2R%_)u1$JgkhcG^Rndr~?}^vo5XyV4S#C;Fc2C4I}#pB^|j>!O9?(>qVrDcp5|8@pzapsz-1z?_g~G(F?iQGyixltxYQehSFi`s)|sqd7SQP#>Ad$#;UV7Dx5}8<X9J0SD_8WlRj55@_Tb&@OMl%+Q`ykhR>dztjI)l|+a5&Y_wPwM?-Y!A;><P@hfp<?G)%mxUWK%CyK&XPGbm^85121|Q}x&p`Q?^El!FD|W+#*kH0oCnrE3y;Rsv9WGX&8}sD}45l%#18yV8pEy>F;)v`iUrFwKN=EXL!1_sJNmgVwU=i(wOd{_P4bF=sD5A(gZb&*Q&LCo&_@HV(3v`HqTlDDBC4n4<WcMf3%3#04z3ZNtsl<N<XR$yv=uK&eo5To|2!0hB;#PG*L*(o-Nyw<MjE(iP(0x>x*PR9lLFPrn;O3w1k%;zf*hGXW<%g6r*2KUUz><d&=^}^(qCk|)zyeOyLlxD=v?97?qD;S5>>#m%RrJNI#JSil5rwk&s_<*+>XL{+onP(O893r#G~JT&;6~&5y#rFdSqNIDuZL4TWJV)ln|lK@vX8v_NU<cNqRcGD38y*ZCwnA*=dh1MN07YHBq{U4N*na|g|2XqlT;+4(->r;+Pv+e_nP*{Jt~I*x(ff6Q$MrItDDK)Jzzfp4|45O=Sr~bCs?Xl4d_{-1mS=>5t$=$@`oQJa&4XI{9@_;Pfp!w=b<0ZAG-1F<_EejdR|CqLa2}g`5s^GP;l!p3$B+8KI;C>0{}~P_^C=$m2uHIl22k1ce~A?aKmMQt}+LLz!?&I=G&t<0gEP?$PJA|8H&Sn7NmWPkEjxO-=iZbG0<tHIIrAdmUlW-0&s{2$ugL+6o6Tw?#<x_?{AyZfC27HrZC>DLFr&jc$ul0vt~xDnv0A5M(Y8pF>vUF`(&doh^gr0-X5r;T`S_vTJy=lpkdME2WgMwKy)0)oHmJ;`HupP3JB3rfs;y*l*kzS?z}_Q4(pS;V7F?tnj+SzqLB0>g2l~QM=#i_|2ZE9L=_G$w6myNlsqn>DE&kLMbhOGW<}XGM6*2;{wb_nc{C~r=|57y4=5Fnq5Cphk_>)o6ZS0*C49*7iUOq>CL`_uK{<!=LFY3$Qy4Okdb(=xtTT9n2O3kIW-OW=Gatrd98D7;4Y{K$Xo3NGE&H{icUEp+o8XpGDmUc-0rg32g(R2c*zvK_LrBMnu}mBZ?TMp|D$-C%$!#GUOxnhP_m<L{;_wnos5NUsTX`eq7#q-BZ1y@lG-XX_?hL8!6**_dgTod>JsncWh_nGL<;WJc+2_)U)7a&2O>g)nTj2I_fON?>wOYWvMv@K3$ua)N4<)*l&y7r)sT+@yC+WQm*vSbfC1~<85wD8U2Q?Dyb07SZ>(@bGqZlsm1EA@Ha`(BACI~MYpuolIMfww$d!z|_ANzy5t1kP)xJ*Qd`aJSF<CrH|3_}((Xn-)b-zLb?8QC)dn2hf0kYD6KYhAV>zW!MRZc0p!EFOuOU2^RqZT~>Xd=X_Q;dztfOO%iGm;p@f!xVnT==ix0{@Oi|_2&sucX)rH2K%^!5vKwdT=-Di`ECr0c<EY&jH;gZ6DMbwE>jX=LJ?^4(thQU>}c4<Fxj>|lW=EMv;*Sx#q&}Hy)c;JECj5Xrqh@>!Lgn|YBi#&RI&;AmI#&INPKkRxfvgcT51^t<bzZEBDoVzqtbj*^@CE2_D!x1HB|z-H>^Te!mA2yk-5jt!{P+2d(Rd5R8uzO*vZ-+7TZhB4U=w~QvC8w$hEeWHQY0749Cu=<?JtqVIKhT>zbVK6sRr?E2TWJ&Q%gx1Cr~7jgqC*%QTG>V~82y@R#+})}{{1!6JRN2{9LnhdW6dLh$zdfQ-jdMG@5LjNjOddTa%Tn@0_rw&nHQrBj;(w+BZpCzgR=JvVzvg9kvIfsf9GA)pJp%SCuO4gN}>$wdxsi;j&Ap@x^(uDX8hiLjU<0jWbhhB6fQYS~opyTOOx(I^(t+n&|Wus;D;PJJ)@Lx2Os4O1O;1~n0=1iv!S(Vhk>0zp2*F)kOKemH*%F!7q)bgm(p8Tn^XO~9o@q=+8w!Z03W8x~sbD8SoC$gl6&nMNYZBp}hR6EdoPX)+OB+yQ0~Kn*@sF5EAeEHxyR(@X?y#|slFzj$4eVw@R7bTJo$)(D+ga_^KCh8d{ggz@u_`@(>Bk8>Ow?3`tw&*IV8?ILpRks3UOsr*si{;k81)bUu@-lNf*6?jWVw^~?rltHS}3IQByXEW@=g6f<l#de9-r!JoHe3JLvPgEm*SzIq3C&rHyXm&xZDER`68z0|+B0KbT=Q?Ej)E5UivC>+Q{S%;7D3i|w>xI(EihZqv{ryf*A~raZ2#H8eccq3x>grmGZk~$Wq8BDdkRh>5#z~5HthSJNtvm+`)t?rtgAG(Yh4bbrb!V8jJaEMA2RzW>O^15=$R}v$6N6A?)XFoTc1v$akOAz}6Vh|2ns(BejB<$g+Vd}yu|i6TS}~UM6%zlr=r<<0T#|SfbEhUY^pL&^6JUmk%=$$YcGZkSp==u`>cjb=6f1kv!oq`mp|D^B=V`Zeg(eU9&-mPU%0N+{htfqLIz?wB`Sd(FxQDJJ&h1mNZGoL{02>tmpFiG{->MouGORiBG%&A|dUM>Dj@QF+y(%3MFf5W99+smVDtCUhmc`G6l90T@8JLGPE2!%&#8>v8A3&w|E{6gSeWJy#{*^TN&j>^=D;*nckjo{iwisB{+sob55__?XVcSWHfwCJ-HocrpY8w%}t*FV6Y3;B8{U@z`&X->Nqb~C_4djzpe5KG_D?SDhliJSGov6~f^`cX*OXkSv6vxf>6@g0yU?YIm_(t58(d`)_ak}>Rne`j7r^KyIVoC8d^tNH_^&zDmNI~Stb8>;zPKoWaaz-4bda{%eHD9&6JXs{V128n{2gwEmMcb`$+XIZnNcsdIME-j1;+n{}x3?fSqSc_nqWt*D>L|NER`Pp<LRqgX=;*r%!vHPWNaXB^mTeo)dE(^G>KsG0ZzANRSJnIuI<iNBMu8DM7o)#Wtx<{-fD9DgBcy218E`tMek9^Nb^Of3?0NruH15##)#^@?Hi-djh5>;Be=yfm4HPSOBo;jTZT$@_h$e~tAC0bw5yC=d`#_ZoXjKzCL+Cl^zrImbo9{mcTfCS7M2I|c7{Kw5*4U4^lIb$P77+EENYnxHGVXprzJP!2ML}r<6MP|vc{adzb5#qlrv`h0CSi>nsCUy+(lc^Ek`YCj?IG)YMAnz=xv7|B=G7_ejx%0Ws-xU7iUuL+BlCd5R(8;g-g!xDBCB6E`w8<j%yZ`-N^8_IN65T1K?CvCdW4L!l`Iij$Sm4AJ$4Fm;P(j$;9Lh}VYMR@ErXgP>S+7AxRpTZ%+g6ir%aGkV&&wFzQ*S)zhr)YF|QZ%_lyY{^fC043QuU)u*CE|XbLf=D{}+=cKNITD(*-p*-Q+kU%F<qMJVcwxVcdS*JZ9P=!#;Nt&|xH7VtRD@j;knUgq_Iy3S2-js5$0z<09*vt;6DiolK{Hi6q_V}0@9HwL@BxP4<DvTY_M^QUmRd0onhMa^T3M<YtX|H9l}5h@gMcdgt>*8XdcC^+pSra+0&{$M|CIH39juoS@j4}7D7FwSZP?xQ3~RYtEaY51buc45N|@|031VNBuWUtGACIu-NiZM;LT-U{pTkfWNOVM#<k`DavY3YW;k@rsycL}7_{Zm1a*U__to9{@`1l1HaUA_Ao(n~_WMw6ag~^m_3}@HHmpSJObb{piE#gnRP1#7`b6R|*2fg~b6^?gx^@r(unM$6~z}k0q%wVMN14YWe~`c^~MgA<49g3|A?!!K+GBzM-`ru`AI13&WsF7J7xb^!t{P@T6HcoF>HL5b3W{dFP`r$UP*hudfD}f*K!U24(dGM|NU`^AJ1!ktrbu1#@SftSAYUv@wi4H^RenIKx?~#q~YDu|*V7HK%{EhAldA<NK9j>H>F!7kEPGnX!0>7#$uzjEFHmufi5(#EOiq$Km))Jry5TGET%rWsM!+e2xM4TtWvd-6Cz21eJnf2Bky!L=Bc)etN~)C~BBko&xlx%(L7;W5{4G4~Mhn>folGBMcP@f~9J3ZTnzlKL(jxhTJm%>OG^bE#;=6WSV@T3Y@4I49J1141?^a$b%I{*&)(m;3@h;6LNPf48o*JbHZi$76|t5I0W~@fQ_h&x6(Ly*GwV6Ol*|%oHwh^vZ3D-&z{WlWN_8%eK$y;KAcC=jm^$cr#oKd7Hj&p3X~hpP0tQWD8zFTXZQ=9yG^SyzZWyzo~^P7X7Z1sU12-RMGXsaTt)Smm!9~|N4ovc6e=5;em_ibCE&<eF__i`&0TLLp6QK9kMDJmP>J;-_zl$)oEwMRm{scfY|V)vIc7No42gRI8Yp~%mPLtr0m-+5ltF88NJDfp#b{hbf2;2Hc<@}IS)&6%qIsPFI|Io~06j+thwg}p-He{adyuQEcPXGZ+s>o_uk}JeS-<0&uC<`cMbxUx)bMA=z#X6YWot-;)(C+AX^gXDg>%wgbb2wPcMDCdlob*6*H~xetM{oo<q@S!uvpSdHj)t(<f|JStCJ$QX%k~*8=!J2jHauT>iW(Y(bSD&+!BdA1L<&lNOO244AHz^W327T&iW1lBe^Mw%hion{{h+XUbJ_^1SPf|#eRu5rw%b&;8!-`>ZBnY2AtG!IR9#G*y9t{$!{nV&sC^_8|t4eH!4MX;Qq-kK*v@5@rB3;EfzCqCY3^|^u}}!Ku!m(oAF*pNXm+E%j#L8bk~#Vjwn$A(vtKPrd5AKdzY4V+`J&|5Y+KHlO|Q4kk>wDqH&z(|1T*Pljs#YW*?iC+h{9FK%F<~_M@NR_ANmXuG1y62P3tY;Q+)EG5^gQ`7mmCYk97BJ&>>Jv?L<(qL*+)5;tx>;s^+>%$zm);?cx(v`c@T4HEe!p=5>SKowMAIdvJ3ef{E!ScYbXiL%byIIb2(%>c-y6$vmlTPcpZ*xsJ#je0wLdxc=f*JEIHW<o^R|2rM`J@KkSa#_4y*u64GlZ6X#*L%V%Q{00lb(}2JJY^k%NswzU6(aLL1!G`OdNc<!-#nrDIw3w;Tj3WuQX14;DE1Z=4hy8@YdgHmIk-I#9D1e_68k@@S=46TkwecWo8gkxPCAKU2TDi;YStg+vx5Ffw^>|7xaT4q0$0NMC~~5bg=Y;UC%Sy;JkO-ol+L#UYpxKDU|HS&pcsV+1#uIQ9&Vd%G)hrLgnXrGL3f7CL3yo8F^aq2IKu>G^wQgw*gu;*`CT=%>$3n7=-HYZ?ayKs#bFvKZLTezj}D{_lP8e5abTQz!p#ZvZOP{!rSnf**c!EO7q^KMgRh%^RqY89s1cDCXJpjbaRjO6`@C>)BB~|<o*$FKky!&*k6mUY7~%>(gr)bk2PpbU{KLJ`cxgy>b9n6E!<Kmzqs5>yG?+>&#IlYR6@X3GS%i%rzX)egJg*xU;fkY?CD}Jd-y^Qd8(Bu+u;3VMJ+gs>(sjQkU6wKX-ja#9XfJKBUH~3#wo8w}Psrz4LlvG43%H2JmO*@t4!kr$O~97nKP>mLLPPm>s{wg1;YH@1$s*I#C8EskTf@g&0pK$K$YO~`kO&#~^90CGn0wZgKkTKDc=|C9HTlwUU_@PL0cadU7!zW6*_?)VH51gBt<rB@<pHyeX#r+0_U-2M`q+^!!Pn@c-@F=g1~r<G4hXim0t?XCV?=Vf4ZS4z_+m+UU=5ki2ObN-1g-;lC-7lOZx`dbcBsRUVr@<`e}v9}<e1hcZX!HL$mDT%TKg6({=I!z3B8RA`QU(kxg6E~0sF(`l617QxP}o5>Z&7Sux|yEd&{lY)K=Lw6V7dggoP+%0m2h&66^FxQ%(K^rJw{kVP-0NyGlq>8Azf*pyl94j2lQ0QPYYG@3lzbZ#fvKS%;|Z8L%6;xJyh9!wYv+Q39^bCxlY^YqN^GtV2v-q6<$(q6O4Zi5*^T5$!EIK|Pg3uBCx95CRvHPVpMEEHwfowEiExDF%T{3A6*U&9a#2smF=9bK3If6J@AkfTrl!O+j}75V~aKh(o_KkL=*CNPV$B*z2TqB-jmgv46-j&_{{Lpo4N{t^U6RUVyIoAn%p{6uk=I-(gfg0gKd27D^0Lr^N9ufIsjwReu@4wjba0DId!Lr^5(|5W@mC1q#=TrNB0KUUM~TTV9sfVB07?q*O)Vq@f|WRjpB?E!KR&r719$N=kIskmvVhAe7gCD^g7a9geI1nu|80>$o-`_7-x}WW|>jkKwS=V{+v&j|aY3otW52VBHsE2v?ba5$+;6v4?fgap&(cr_g*%y%YfIU4NsPXkx!_KvS^BCqQq=0WD(v69d4IY*0}x@KbGBfX@suZU2oK7fJIfrn_=F%g-|wI`C^DUbWg2q!BO|YZU>dH3VrrMV+xT0(@I4^wU8@xMv47%~!LC*{3t33ZEP*#qu|FoWbQuH;X{fnD4$z&$h^5&%T}k5?Qq0<@Lp4L!pJJSKWzZY;*<|ST07GPvnnrR*8TWm|G1j2vEXa(RG`d<m8fu4b<(jav;e$gR}oFs4sih3b1S$<-hp+Bf4i0s}_J83MHd;VgS@M>>*Ao!l;t76!OkMaFsF&OLqc5^MR;L!RvL{DgOPzyj+a@E5b8axRuVb%5#6y4#w{~BY3c->?=zaL&9SwV(37swEh0}0_I+I<EztT^swL`_W7)xsSxBL-cl4=Y}!4bQunFHD2yk34wd%NB~}HURRyt_$mv=<xM2Dc3eJ1uhTx-_y%!&P^t1u%#`a8jxra3J4?|w$pl^z~jO%a9I>bvsk$|1v^r$m^nM&TW0zYOuEC*;{NN=(bqtZ+4v)Dtapn2v|t$R*+?j(4YGekfMyw{G!LYNV%LgD%tliSEH{qEdWtD<ULY#i=PMw($$oI<?z#yO|+RY82|E~9cK2x5Q&Yf3Rt3uUh$fQ1t0u`i>Yx3emPHe`Ti^D?oMpa~EFT|GY1%#tO*4`v2xlzI2C-SnwpAJ7<IOSYYzx0`p_Q0smvY`8Q1^0Nl1(ez?m1i$q01ed7@O$%lXCOMU|L>EI_k}MT$*Hp0PC8`FRXDcP%+Nw@6xSd(i##w&_gNtJ#9FYYKOH;Lbo)+3^%L0!hu14HhBUz0~Z~~<n<)66*`RNH0!X;J-mh+_x-kW>x!ZBt^<q>(FX-xJ8r_3D9;egeHk*H<g&uD9-Zd|%pL6^d$daC5W1Uom#q2W?L3jxrAlMw)&9H8#*(y#v<W<*(7`ac4n{p47#c4jPv8QhG28;byi>Hu*+kdyEGl;PzRBd|nY-*fos&SD12s15GS%)hX7k%N!<b5L%SUNav_{9)Gjp?o%}%0nEC0Lxv>c7{j64+>EofuM@HBB!fmws{Uxpef6xs1s|uOgTL+2&|MDEKh}O5J@|DvHs!FiEe(b(DdkW;5XRArT6}I6_+rTM|9}G=-4M*PucOZWZGjMJR&XYr0#YL3Q0T{ErdFRfTuXvKYYN?v_kv|2MdKxUW%`t=3%RlhkcbJerMX2&wq5p!pGplP@-sqq=r@_%1Ydf>939xgHaACGGB}x_G?EIJ&kO>8hk;sa16}zK&L`s85dZ4Sy4=H#yS~cK|W>XZdY%7uMCk+d=JTpbOM2IDU!-$n;P@zeMZz#a2<TGsMiGB>4$rWX9$UKz5#VlT@zDu+RpoVOxA@@B7=2?4>x7U>b<f~jh!!Se&s(6N9HXZq@jm?MOk`bRXVtSogQnlU&*XHDXn0OqO<&UJ}7mu(eZXCicqN?<-m)c?fg}aL}^-nRqj@EyA@CQM6Di77j5EGj`P>7$wER{zpAZ`988nF>=|jfVSCOgF+$z;rT~`i2|3{^Ke4f@;^8IeeIV@olIN4IFg2k2*4lH=5~^nA3n=t8O_lH<68<9GdIpGPajFiNwA4npYjN>a%XRjahj$k-%G$<;TJ8pNp*O%fsh}jfEz88fxl@9z(YL{yq+pr4DzM(giDT{Iki)z-lk4>ySC0ofZSIL~cI+rE_KwX>9H%o;_VK9wz_W^iRPV^>8Eqgotoy5q9;N(W=F>chi(@bP{=~)`cu6_GDe2#FXwL+Ll|J^^^^9q5zl_!LoM#PB{DAA35VwTbal-toCwZ(+xBc|xNwz*Nq3hsT(^i8g5FP_iaNEV)U|6=<!CWS`yi0-^F6Az9xc9cjy!wEm0mda5Lw>vBYer)GMXgT&q8}O+s@*@h07rNP!tHS$B5y`gujUMBqc6i+m{+k>w~#89!yKgwX}Z{Dyx+hF*d;`b{w|cRn9bbXyt?1P1Y~=doIQk%yL)<Bq#-hsS`%eeKy)W}^@VMFyMSqiS<I4tTpb(qv;PE=Ymi}eMN(!u2++($K+>ad9E<h8AyUT|;m%+Fr%B~igGWPgP-g;9p`vX`2FtTOi_Uropbk&SbP|gIo2FxtTXtp6j}2&IO)xx-MkK3i95-pb=K-FUG+HmDgy`wkZ`}yzfqIMMxi*=VLz-2rg^^BJ-^Qb@f?1NaLPSj~Aqt3uvdC+w2G2jMhd2TwEnYax+O4PW*2D^D@s)JDJ@EL@&NxLwRxpiSB984UV{F+sGd9Zj&g>Eptfc7-Yq~d_Z8P$^1;odrH{S5T`LU#5S|dJOcnn0PmmB>gE{kfP;z~&bPia-5=}#qeBwDlw29j=VC_bMrf6!Dd=v?ZBaKYM;j|ax>5yZ^(B|o-%1KrwcamrOjeuf2Z8K3V{XFO!`Qp1ksuu7C_ThV-CS}in{;aY>v^j|$>hZu03eq=IX`6i0AN9Ss2Qr`f8wl^w0?d|hB$`#Ae*y30kobBv`>SO6nz!ufjef|=<D;#!xClrFY$)#rU!R*2%a4z40(3TI}|85v$#Ef6j8|MSM<y87_i{%Y>I||_ib;H)Y<P{b?{6&8atGH<xZ_Zu-?V6K7FSqeF%aBe73j=zsbg~37jDo&Gs}IWNcOhT_eia`E1KeUK1VZ%&=O3%ZRB}iRI$l$iG%9W!`)ImfVh*UROUwv_wys-y-%=npff3Mp*xC2Z7hi|WWHSWD&41=jogg_WW))Ll>i#0}QNfye2v^ZX^FwVU5|ZQEZ!q;yKeP-rDGi}R5RJYN*kZ%n5(dW3JZH$W)RB)72U+_gk6vkbfZi-FWhFqG5xZAS_Yy!O{rUR!rH%9Z48GrcY{*`M-G-z)5g)1r{11`Q5mDchL!+Slic(K|50Jlj36rvrBknPs8c=y!oEvVJ5Y=n8(qdc|5?ogRw&!&$AeB0g$1L6we?BHq1o5&oJKB-(uL`Q*#k5K-6QQOgQ%W*THjN+@AOt{HTmW4FcmPh{6LtOnxkhw|t@*jCPaBcdDeLF<#!Z*+B`S00I@eEK?U&vdzUJb(Z`OThUjE+2e0Z+te0&Z@10;kG=LO+ub@pno;=kvi(oIyx%-=_p$A;p!vc6@f&H=mbJHj%p`swFNC>y`W-Gerbfi7B%)vyJUla7h1g{rQ--OKl`6*twl-TI?5Vy654PRH8KoNoQ`V}ACxiJh;WuQ~Tqd7Y~3cgot%@v&|<_gX-_SLMuq|J@hcScr;<fF&%>s<kwSlHn@=BB5HLOo%xt6%_vv8;8u6R=0H|wQ>Ej<ZcX!N3g!BWPpn0amjjtN~!B~qiV0sOF@OIMNSbD3#3uV31Mt}*ELcJfh8E05K5gZb+Na`oRC;(Nc2Pg6NS5LHYW-Xo3n$I;L-&c6AsysQgE%s{qb)f0Ik&+N-R?|P|G+`fI=<C7-MX~fPk@&4@0S437zX|5Usk^fECqMk*`DpA-;*YP$o~1j(SGhg&YIq9dZZaP9<Pi^)!$xQRh(?KS`yhjaq9=PFv(p<AHJU4sbJv>vhpLGIN8;sA9Dci6%+X0g@nup+J_XQJRAYnL)Dy(tudZWDr4vNFX8;h=_=YBq=CJr32l0G!R5I08TcVHd-OM$_U9cg+ycCujo7)EXrqpsnyDz;;y7hSo9~mY<7JP5TiQ5$1C_O!$R8pV1VXf20`H>@8E21Ec(E9Nda_8#?plg>;M)`D<`W+=`ws`yzQ(l6K1Ax5qzu<t0ZF)(zSIJmP=d`)Mi}aG<4Ocp}_Xn=<3rMaJ*}Feyw4GGxkZZax{xn`1cV)H6zyyTG57o-n%$dhGPero43C`1~vO<YHwJF$&O|~-Y{cZoph2$(_tE#_d~~IUVVeUk~X+poHe-|J<!1ZDF7D4_D*`^;c42>D|`QISN>qYg~FazT?pB`=0`>NY%Z<g!n5qjxc52}G!<ggs=gd2g_$%>QI~o0{%-0d#u^t(sTV`*V(V`r&%Yp8kK@EsE+?BH1u@`{)7=Of|EQ_SJEZsTI^=fS2S5?xS3)`F0O=vuf#~{e-ZNDYwOIxylb1OwLS#j)s`tt~JrC<PzzwP6@OaunjsOsQ^}+c7-R-Yw#GFcC51)ELK)V8s-=Z!R`L*YO=5@WI)66R?4cbvt4*D;d>U{kn*gCtKg$!Cfd4Pk0VE5!IP{(wIa4PBgJbV;Mae$}6`cIyyQAMeBfbQuQz2hgGQre5*q+B@)(hcwRfUMalVU9Id{>!^(CPc9;q-ZsoiREb5cy~|0R^bh~ihrah=2U@5h!8%bsTYK)0QN4|G5a*@!GiO+!46fuJW*P`C!89zhb_#<#_>w-QQ_)kUJQX{FLiD(MwPMNR1pO2VA)|hz4FNth_^*qdD}GBDv;Mh?Mivk3hKIbPgJ@ZK@|BjP#?%eDq88<(JZ(iF%wzB2k(~~4cL>}vfy7vEfVhe-*4%(_d{8U-)X$AT_o`(0hMMCvtLpF7oYd|Y=8l)T}4OCZ62u2Zl5axte0w&PAdJCI}|EV7YY>n1|C0*B39QDp^}%gtcrjs2cES_f+_SWDGOv%SimZqmy?qj^sm;osUqJT6Tf6wtk9D2%G{;#C>?qq5=RwFIq!e<kM@<%kXbSrl!^^HWdRk$q#S7;{cmtQAH7hAH#B?z^&P@8WYF6MKwPlMW0J{b5htK~Aks^7YSmfKB7g+$;BfE&|AOH`N=kE|g&>vszq+jGmY<<vX6J8WJW_zJzvQQ!Ui_+#hY1>+$an)}&L!}<4ANUuGreL$Y4W1rAH>soJ9E8Q9<2Wc-KXsk`PfEy%Hvipvh;56P8kzqe`YoEmt+*c34ZUPgJ1phghrcZcTjO+s#OQ9W3+u>3HkF^Ev>EX+$|#THsny~O1ftg*{BHXQ?)YEyD5utE_h#cKo5khQ-ZT-A#zdS8dwTtL^G)GQ*nk5H-f!TeCnh}Q=0I|1Q&tp0pJN&M#E-WV#!kRlGBMHDo<4a4L1=+5qtg<cSE?~e+-{sIaa;<M^eA|3JV6$*)Cu}VlX2hqKzGd-vj34l2DVp$a5^?wp3BzNJ}4paFA4<kif=0C&k#<3(jRIH&c*_i{ugUO^eLSpRYzFCXm^*F@H3=e&71FA4EZGK+=8a){;!!GWpe5VjBSVE{)&oy>~}zA;9wA&qc)|htxz5dsaaRBOn$mm5)>#)fFMwGhrK``>;9AN!Fp*ihX}ahyDR9?s`0d)$$d6G3yav(@#(ex4zv4km6Y>S399|16bSSFa0+TLHq$1N4i>f4^c{sE-}>rC_;PWQEZ1pP$;EGNCYfgz)Z;eMwNP}8#0cFsM2XN0Y*uQ$4oVPDa>YzPnek$^(gW-2%yOSvdnXX_vbdvd9b(0u`jW<3P+3hYfF;v)Q*RtUk>cUW^C1CR}eUn2X?{<GID`2Y6>XyewO)I@?nrFWG?#;mFO2i|Kv++Q3D2*gf5ZWiyE&704w(`AR6Z?Z0L?M=1d3)NCQ*7k_@-MH~n2ggK6mD%D8BbyDx9!r5pXH4$k#iU@3%40zF{sFu0}LTEvZX4}`CO`T9KnpYESUnuIyOKcgYzTG8x_*ys7IxuZ0Z$8zFx-w5>gWd@Zzk=9|!-R<&QE$&I-R&}=<CLGN&4xso5tM0w1wMWv+(T<;9`~%4zlThgV^ob;Rv4W<fcIeBraEF=}1K<pS@xC)?ITw9Q(k4jkp7(A$s?(K_aLO+-m`60S!U4pEfY1caRMiUIlN>8g*g9~colifoQBuorxM_f!FoX4T+8i(|Be|>as9z`SXoCZcP2KB0{pH6{f*0m?`V#gw$9st=?(lhn@7RmTm~<XxNeZqIcz$YiFzsrRJxF;Oh;U%O_Waw}GI5RQyLS@smA^Wc@#23DVF;LLw|#XIkd2!ZIq`kiETv7b=?~%=Kb><EDi2@F&ek<dLUou=mWFO-<i5|3)MNhL3m`h(Ygl<^$0O?{c-Y<H{tRK!>OUYs+bT`yOMIWShIo^X*}tHqcm93gBchFqz)^=y7!<*A5^kb^go@}TmgU!?+j7iYyKv+V3y41QAkmv4x!}N6fI$Buw^&;L-0ibV2M>nU;PmsvFp?*x(zta;-rX#w{}jSo8T19!lzL;J7dnL0)Zl?hm?l$-G3vCb3E^|DuS4X(KcIjT`j;o;4N4HWhx0;xW1_PLAh(OImZ7&5@$2Q~66gK~hEg8H#G9mu!KhnVlec(Qr>L8+9c472c@$EI1_lzlnOuYU1eErt9|TB4*M0P)g&xckZv@;|FXOpX2JN7^di7TNOZ>DU?2tHbB=I854QV{^a>tLCX^7u#$V|xM!hCE!507&jy!|$Qf}%t=>7T|0aVn&-kp{k>7oRd5qA4U~j|U0PfuSqr^NJ&QIf(@E*OoPfj4La(qM|{@4P5_%pRz5|4G3ZoiX{rY$_lDbu5b?`3E3%#yVuzn7DQIq$~Obie?^nmDskTIO7V-<)RMXzm4hMfu9c2)ZkIg<5eie+r4$r|67p{W7{eN!F6LoWN&!}D@CaZCL1ny7GJyp=E(8i4y);MAZic80DA+U?t7Y5*IZ%VcGVF~D%@g_$>bLT(P$mA0|H&at2WO^6BwU%N_CdA9R~0y|?CzbB-#Zb~^|m>{7mtFg4G1~|CIdGE5sw0OCU`(3UTQot*N!2l`kXK_`ve{xoS?NKH8!Z9RPi;uJD;FdA968dy(Fu$ta70bSss#vG%i$myydGtbfbsvH;u&OQT_FcK87llV!W>E^yze4A-yDZTBW<~Ngc{*p^aCp*S}wtzQ3(=zLnEXS|hw*jMGLhMWRm{|9b0|Ug(sOI*ixLN}<nbBbStJt;cF%qENV9R`WQ_6hW*}x|c&J3gsu83g?0E8W>C$L&0wEhM}~FaYH7qoueu}r?jw3A-xqAeuB+RVWcD#LCwRI+c?XjBF}d#2_21hI~XCX<l)h-$MhYr!+yg{0tOX|dnX{mX>H}S)K?27js0<*2xB-cNUz8<5P?8+%bI|?ArfF@pwWCA8f4;Rb4zb&UD8=vmU0q)=vGrpS7$vMTS@m}0a@LEM){2W;prRcbRy43lP?m9niPqk=+gafoAzHIN<OVl<Ys$$MVWm6hSpuQP#ogZn@`KXfF>eOYxAM#bks^J@8*6qz})N6h&MxFWG<MR0C^x(qG&wUJ-K|a$o*iL1qU>^pb&@$`#S&v^J7b=f7!MW_^q>&+6j852nTY#B1<+i!(>xY(bMDM>mh+D6bM8v6=|0exq$AYU@#_nDn$tcri4#LW~D3up~IIrmq1#hOWdJ!_#zoFtS*W8<b#?I^ZU{9`fezXVr@nhu7YF4%}v^jnqw59gm46-2S9~1ozYsR(MM6-_9h%ES8Ja$q}O-jV73*?=lJiUP4U_PA3M7A>e4GeBaBe046US1hW^OVA%{5~Xhf9}7v)ke#lz{q0z#N&15-dG66ruB5&}2T(Q#qXn(DrMJUT8H5=QYv5GX2$P=FppAO?aZ*lk|SQ5R4G(446#D$CZFX^O?OXxJAX<)#a;cboIeBDYH%tTQf8>zc2!I1clxjhEtQl@VrzpbioyRH}PD9_-%NDC=2DK`ulEgoS%ZB}~{ysjuU+?RJ=A@_R80jV49X=tmkFmeLjL^eQ7PO*<ci#H7%li|`?Q|0Z;xa5_5f#+CL-s#|?*(D^>5{+J>ZbTSuYZie0CnYixWUY~ss6|yhVlgur}3#w3oNLNIXn=9EwJg`5hk;#ZeA{N0qO_w(^GTu4L-DkOVzajg;?)$6*>VQDalQmPFDWmazT-Xu{_rg<Z%k5aMHvxetiAjiMRps)OS=PAo{+wpaVH_rnsLaadR~cnF{$w=hx*2}pj1MH4aGeDWLnR?$c}PfjG*>}ca1!q_{%e?V<1VMU{#-!8rjk%ILpQG%#2`uixS;n*XI9^Lc|wIW66xalLb`AorotF&%r)lWu<C-CEwJEP888+!S21OISRNLOUb<qsV9XO3bW|34RD4(&+{kHKTAr6N>B5DI3aYYjL!l5?*L`4)B@`^u=vgFw;ab>KZ8eX_<yow(@tV@>H7B$m$nG<tys8Xd5tI7js*fg(Iz!dDSWMljQ-U*IcyLJ-4=M`};Ny&wR)=zY)kiUuf5X2Q9(2Wnw(y|+)oG#1(oE4!<;_&3f%AKFyJ6jM{-%8y`0Hpi0kE)K?B9Gn-`bY6$x7$@CWK{fh~&zWiO9S~Eu8r{lgIHMs3*>-zd0Q27>J=fFqq~Lb1_|;@@c%Bk?Yb1NbKp}S;m+KcAMrnnkBB?%zL*Z`XluAOc%CVNS`oR7J53N{ENExl<~gr7<rcuAt*Oa9HV^8WtDC@tt=^F_ve?zk&#hxXEK$_5+`5iwlH1GLD=e(gj}gg*$)C)igk+Rm$_ufrzV$I&-WK?S#far_RWX%(dnK-1z)}u>N_#!D4vq%L)hezFv@Gn{z;h-v(o-~c``ct9fZ2t{I67r0$nUtV#QWaPxsl8EB@dat{pk!VGAXwVSM*@!4g<J_UH^_bVy%(*8N5LB#f5*+A>}f&W{(2FPqoI|K1<yy4c}Is=5GyOmT-gh(4r`vTon@9~MTcWu)F9en#rjiW5tY4)g+IZw`&jdzO;LVgY}Gieqs&jbbqEb-a#}qd$clT3$|wgD1bkL&Y}Ms0W5A70RqMK75TSN^mlDhiM~y+ixF(IQpbLDaTst^%RycpLcDOBW(VQI}#D;k~imOC`A(E!BmrTIxCwMS&W7y&)k?an$0j?3k6M*WYOrtRZ%7FNnN95e78F7#=f3Obu^hppN@a|$0%v0ojR%FSW`bZKvdws^~OdesU$VdNiTH=O&tShP3X=4O$&;xwa~?*wKlDV%8b?;gamyUV}%0*h=+c^7b<uc>QW7p{O0#+ux-$QwStrtt$)_R`4@bbdPKTyhtTZZA%C%bE@tq~&Fw5mSq{{sVJh@M02GLJLm(KW;SBT0-BCp~jH*#Z1wRSY@1Z$75R5<r4eFE>M*Cj*=Tk{pEIq#Cji1rwoT#N!^EA~hKxKdQki1W0f!8n`F|}#*r(xk1l@;|K<#(Qje*QHDR^WeJI`xX=D>}rBT9%is*E{@w#V-rt$5Xc+@?>jW(sz&#vtE>bO1Z3!T^&Y<2x-gs)Iw+>&v{)G3t^#ibU-}(L#;TD8Xpjp)<IU~WyFlNwzRaqo&B|EtUxrC99Z-T^Ew^YOi$Aio<)N~J5>QzK?NjIBzihtPaG#u#+IyQ?4NIV(B}2CfgybtaUggn*PS??vVrQUVt7G#nS>oXh7e$+(^hw}20t1EFDzh$|1{1=pZf(#DFNhe?q{>Pp~exq9G<B$b381*u%PISe<7owxRFNssr}_Sxga^0BnZblDLIH}z79H~FUR!MEifGb3xx{g8ssjhVvE@#$<f_pxINj;I<lLUIv$=ZnJT0&dYZK9qeIR2W}HsR6Y0prYPg@~sIb5pot0jvWfs{71O^fgKuVVj|Hwtn97m)Q-H=Gx#%PpzF!Tt+d)!5qc`P2Th|>=n7HPz35$2La4<mO+q|0p`k~?v(^!<ORnjb^#l^ZdH^nw%0$!_#fMXSPKFtjP{Jz=_wr1%(Ghhz9kgF)a~VJ3~0Q57U2idNSeX{yQ^Z7NNLITB`qK>c$FH{&XHBnTOPx0++cxe-G@hIS0}jy@jBAGrtPt6)_9TZ}Y!G{W#i@;zUYl4z(#n$T>qSVWpiG@&IVOt}gYs)8=@a3YHI(4&VIJxrvLMgj>a9YGrPC1EU+E7Xban?oH%Aq^tYr7&n+j869Et6jyG!={jpp&04J8Y{`93=76PX+jJP|74N~)1X_rAkWiyO6V$zsR#^^doLmu8lM*uVc~%Ul@V%H%T!qw0YGNqy$g%`KmtNnA}mlS+zQA?_#%aUx;x}vEHkl0<Wi{I+wi$9(*PSDN+9=vLSvnjOKRY!lvgZ3M~8<BQIWuR>3uq#=s2UCfZJGs2SEWEfPm@lAg@M&Y7el%Pqa8`0$KqV@Q)jGU{YWJP$pu&Z-9}J01R*)p-qS|DVjAv1zMydAcgjo%Y)gA0}p_BxLO2qcBHWiSDSG}!KKf&fdxo-*&>jz-5;Q!aa7s{Iue;8w_9dJ&qsX9mcW7}Y6$8wBBDYcW_N`e5hEy6QX(Gg1!1MVpuz;NvjPE8kq@!rFli||T$cw0QmO-$)zS-238DY>>QBE8C?-NvUQZ{y+&U<_gjKpz2xE+~N{mp4CSF&C-XEuZJN;pXM#En7Bc$`MzZ@JqOepD`P9>xi)*G!$S!KNL+dA#TNpJN_UQ<E~>3kZa-&tR}g!FQIrKB-R8Dq8Xu~vA&==Lu-A+__NV>pIOe@f@|7J8)b(!Tua&?SWs(pfqFr?uCN@6}d2V^e!sI_bk|E3_LJ*TksyW2<|Gf6Zy*w3nQhzqIqZCVV*UC8>peT^+%Q)TyP_W+)ELmI#;#0W1;F0Anth-r(mHBMwb3_>QV<yc!^Vt+^IQ$C4ezrT+If<YA`995Wj9FHftr2%S!cDe5*%Z*p+b8nmEqu%&wAai{LS;Kn#SCeLRxqOeQDs0dxUmAclxQ?O;)9nF&RPmrOUq!WO2KDWc2PKjk-3>LaCnYhnwO9ZUaJUcv*PN$VFkk-NXbu75UM%Ox#$kY;-)-=nq+ZYW7U68nyVP4jNd6d<hd6(M81(_s`F9U=n%ECNIGa3BnmL?8mM|T7bPKYs(=!r2tAJ$GR3@N6)50!zj%=uXJU>F9n&S0E`OdFX6Hf7^XGIujh$At?O746;(9i4%y5CO`l?9~pzAmuW1G&-BGMJ7Lc5$?w&%d#vhNw6Zk)}(c=>o{)T(3r9~gpu43$1R+TcUrm=sLQbu6AmC$OqhrOK~bS6P%cuH@YF1yWi!|L0j_bVM7XIb8UP3YKm)Tt02mw+NCfg|I2KBxEYCDQMB<533J@jKNF^4CcnE?SMxbE^fdW7vfPn-60B30AL64EyEft6HpBZ%MjK&V@K<N>5(Rp8^a0x&JrrU3!7@CP&P81FSvmnvU@tK=^Sd8UbJ8gz?E>ykw)SZyrjI?L?K(p<x{WE=s$;=z!+l-#%qkV2)CmR~*%Xa{d(1M3<c?g>Y=PzFinvCS-ocI|is03e<VBt1f3+<F71FA!rmw&Q))Go)iS{jp$kkqVpSM~_nRe4p{q?ho(iu~y$5h1V6i6BtCY|hS!cTOPU;MjwOiOvS=4-W|>becML_bXg@3qqwCr`-iqJC0z5GfG~V*|0t!T~Jh*wmj113JJPILCXBVEi?ahzdksDZ=cZVS2^PTX%Hm*;LJ-a_y$%nP`vT#^|7ExFbs77O;H+>Ou2%GN&xV6oP#N7yWEXsf5S=URNLlLJBwyk`W1jOc(^G$rAlX<PGRFa9sn(O%K&7gfrp_^LqzJ+%rhf};aWoGdV)O}Lbu^?<M<adB98OMZEC1evap>q-bxs1O-pV#I13!?;FcK_E3TQ(e6O*e;3FV(c!DGEBkpx7J7r9>g5v&~juB>RFR1(q7?G4!<A14Z(9$H-jx)?at)^SNHh`sYV1%WSNzYT1%*lW>a{SZ^@$ygPp+SzQtfKTBGnX=Fui#`^;@;S^kC*43J)VPwX_STBq85)gB><=I_rfNvZzbl6Lo8mO={ZASDk<Weh_Edc2Lb^Mg0nL$fQf=!YdIJ^zoJ1&a?q$d+6M)aDo~`^l#%NLtVD1%1|Wy*-=>3J#Pg;Zl+^)|rqjTlo#Q)R7B_}G$f3(T_sx_UVM@U^{leRzU4ySmKmJg6HaN#t@x(zh>g%bexsbU(P^H8l-v)%cl?h^^BpiHj!p8?-b+$6A^1U+ZStbsYY?Eo-1}hedui<>Do?FijEB7?<Suw4I6CuOu`~fJZikcXskMf6U0ss&W$`xT#LRq|tKyutfu1BS_!lWex{WVLnD=XkKSPF+rF>Y;3J7Qt*gE|_C<RWnum@$J3iPZU`ts8qX@Wl{h^WBog(*20faMjFBd`bI|p;8#7tsJ7Kc&R4z<xM_fk!2$1%!JxeN4APx8r(MSVN8~!e`?Cf`n%_ZOf-Oz4u56X?yv8echb<NWIDr%Kr3`X10wUvp!sTAu~C@mbISNc<-FUwg|KoZafT%-%fp%Io?#{ad4iti*)nA;gwj55v}FFO$%ZvZf(zMsyD?0Pfy2W12#fcnIS1jZ^90I0{tk4@3aNMNWrb*mb(0-w{PSJL11G^KVBq!LFWCbCoFC94%>Sr^w6WRr2rmjjsIQgtf<aG~63Cnbqu>UkWsz}=_R0&x0fHXGq4jMjt}vz-P!MQN#*l?Gmd~n?44Mt=W6R4m1h_1~W|iJPw)Vn&^2!)VYPJwn4S(JQ?4{Hjy%Rf??zcnr=$QH4F~I^DNpY0RA74L9-yabrkOx6+BG*$s$At-WW^yxuV`%xzX&r+CnxPZaD)@*tzQQT$Ws%aw@W^KCAh6WlYN)2PN0t)MasR9_CB!Wen)XDdVf3NlhtGH}6X5z8nNvS8n)ZDsP;i=jw!7e%-&BXao%bbdMkY{a*g&pDu_u3`H_sb%H-amRM=jRNhg_ps3-{-&w{DnxcXh+N`xb~T|J@}5x_^uo$fd}!@}^T%PjK@LS<zJnmjj=3SbREjw!dk806Vc-lP|W^fh4J=O1*VIC%hBASx7+unuBbGfhUU_V9VxM&)PLw_?6-iXsqR1CqYFaOBT9DYZf;`7z<p(u{p)R3$T6j+|#BJ@hs{Dglr-aY(%Q43XE=xuU8Cxv1n`v6DV`6>ls^uCR77xlTD_&(LEk&bRqnC`$LoX_r&~l6|X9NysoKh19K>*AUW?@n9FvH`UPKme9(3cR!J&#kb(TSDW3YqsJT?`RkV@}NuHQfu{s03{w@Q@Ftovg?2eky!>S0dJ@|6B^=D_xM~~3R2AY=}@gP__Q<~OwMk=@R3KUI<0SO?MhzZK>Pia0wLK7IuDEh8Ge2}J?x|9rz;t*K5rGhV!+Ct{V6lD!>CzmQNu#CxF47vtIu{f43Wy$k>SclemeBHA%I6fTFhTaYe+32Qy8SiN!T7qX5wFIBoi_6qlBndbX9mEp@D%{4BZseBoK!tcX+bJD4c$!2E$eY$euT5E*ob%-5hSdO@*P5e(JLZ~tPmlh&>#U|1!Izo|j)vR7#T2bDx|i<ewL>d_w5(luzOZP^6Z90B7k~-aJZ2BqrGt<mfyQF+f|l+nje`e;gC<EMCqMq;PcP3N#-RQcaI!;w?h0iILnWy@Cp30Z!zUNbNz<JLI_Jdrk(B4J4m=8h4yaiN8J!YsRsq#ZD*7ng_yC9pI@Z!cQA5t=(#o$iyV$osB+Pag#~|4-aqV`Y7%4GCP((;IX?X=)u@|ay+U4yt%z)}M?nRj`E4D4<Y^*T@ZV#Soa5PwQl*YCH6;mM6J1~8^n^w8z*~QPIQ5L3`T0#ZdOBH(c3-yf0=Ir#KL^6msBT$xROhydA*%gHDxxP$zzo^`ylQr5BDsl(aP+~nLMi4&)VRvsdtDQ}x#6bhT-p-mf|K1?Q!|pD<yAvvMyeLfVXW}8CH>q^@il4zIwu1^*eCo8wz+Nl)*?`p@8v+k?r6<3^poB*U2x)5Gw_R9r=an>(bF+vA00e>%kA=loyOGeei4>AVx!sY9NvB=?*+g5)*jqVV^41R(oC9VYibZY0!XdMEZ0dBSW;K6=m>*?O11M`BD}+mD%d^ODD#TFflYAeOr%AuXP4kdnQ>?lneU?l^#TT#TgTI?~b`0*sC<vLhTRd0Z=5WHBFT;1iGrY+cw{+D8R)<<LyTrP6AwA8*yH|##SxkVj1PuG1*B~KY4VdZD8@@{?d<+T)CHeAGs>T4l6p_})Th>5^J)HHR26$sLW)f-&vY3-Itw>IxG#vVbnW8(=$M+D;$x5%9q`Fz^LY(}S*y*V451QR5!Xo!t(rqB3aXV-T$1jWNp#u4X^**v^)v`J4%2igYGEiQ$O$vAvVPhvOB_c-?O^#G08q)ULzf=zq!1BUeio7UK<;5?&VVh@6O;YIS57FQ`mIo}QwbKVa{UG0>4C3qYR$qy49rx*IKVT=_h&HaHctK2v%rS6M5sDrfD)}%TEz|M64~aqk6hr%%v=>Xu0dVU$kC`%zEEX~#x}L{`;mpU>f{rn;Jz7xEN)=CEy_ir~<HYbN2M1LCDI_#}Vh@8uO~!`EyBq@PVJqQAr554g9SW~Oe2*ts!p0_Ke;8m?OehJD?{r1Ue-IxbP*{cqd$J?M_!9E=<rmwv&nO=_{1Q+*iBH>jH?hHi&)<chPuL;c=<xO$iO{rDE#v`O9CD?dv%ST8{tPme5Lc{uNQ(#ZSG+^|DrPcSJTOOvBMCTKxb{ubJ6fQiPjQPN5iJ~!NQ%pJ8&8O-%uDB|J&XIKc%wQL5p}Xiz~g*L;i<;}44~$_NT7`*5_na;9b=o+*FCegrKK?+C1p~{^|py5Nb6Y-8r7p7gp;d%J=z8`?ZQU4&F~{DU7FljnttV^MQx<gb}b=Pkb2LvZSTudP@)(L(=%i67!q!Qm1`=}skRc${_MBln9eM=lp1>&_$Is2NYqt0^0{peS`Ts7oqS+^Kh4FK%Y``2Mx<d`ySb6`_(hsS7M-y6UZnGXEm6H}-}@TuLTv=T%}>TO8mdF<EUaTHGf~KGCL}?=JH01wx^}#Rr9uP#0vOfG1ym1Wj=vf&HXZbZWd8nqIe1XAkFIk&n^g_T+7Ea4P4-*o;2LT{kONdri8KqN+M|Lp>CNE4W)D-goiN?eVj6W5-k)n>aDYffz9vw$K&!M5r;UIp#7+OJF-Yafb_JHOjj*b<Z@CRIkxL7m2wyE$(%(Rg9o~%baDbmNgE=5}jq5U*K?;OOp@23A>Np<X-V;tm;NUhMgn}SKz=<sT-|{z>_78?6nAGlx8qj=4N52sU%cV4aMUH*`iJdj6&r*L3<SnYp#lVaPf0*58uu(P=tBiZ%tPvL)7E^QIoKGNpZI*GwblzZi+0N?-u?C_EcqepV&AvGh?+L)%wjQoY#}lz8;xn5KliGUd`3Z2ca4V%#>xrgy8pWi3um)B|N9mh45dvs4EfSDbvZN2nEdTk`Tcm53KTB-=79N<Ue=K6Q-Tdsx1ZaV&j0g>Y`k{RIPYlVfl|AtvPV`tv#kc-s1`m05#As#_xkYaEFg4KL%iCblWanU45mZiT-gW)2S0LMa@wRvjpb56-W4(Tb*OS(N-zgBC^ae+}u~o*lBLMjpPm6Sr^W~ZH?dA91<&5<wz+`ssj{zH7(fF!Q&xjyqI|7DIk#UCY*eUbM$;ol+i*D(yul%tUNybz3tF9qGTz4hV`36V^nF9z!-(u|JPJowt|CqTY{EY#<{wb%qezX0KyzEvzMB=VBvp$?!S6y|VU2~9`O>`mGoW^wU$q3Ww-N47gOD@@yDFLwxaYGcD?6ZAVkNU}rGlv6v#5)larR1n731bL20B6XDTn;m*B7?h$D=BajU-XYw7#dCj48?n$6(I|aC2A;FWMqvnhd7b@u=xpDBP45i{E(%;qTS&34%Vo(NFwiv0$!W2`7P51i6%tqG+)|x$tUS!lv!r;rhcA`83)$t`NDaOedgJB<;Ql2-Pt@WA_z<(q>-@8mS4_rc#qBb;`-8EsMua@g$IX(SsV)sBlDP6H3C2r%)k`)i|Z<q;93VI1i>6iD}W?|UyVv^G$(yiAJj<bpoS!3+wV8J;AnIz@_~A?3!+FZMag+iH0WB<TBrLT{f=t|(#h#IBwnJmG;U9Qc~~81v|emNEVHZ*>-6y8i-4DPVgM`fV)2wcp6Wz0_dh_H&0?_gVSqTdxJMal4%YsIC~|`}8!{V4Y-YoN0Kj8S5vt+1>COh4F5Ja^mgzknl99GGido2&(kHK9DRn_<V+c(la^`vq{`VELofw2Z&FSTv*;Ev3X>wXK4Fob8^eO;7N)HN)w;+85Zq<Cn_2GH$Ipsj!P<{d(3<JxBn^s%lDv7Qc7bDEL16d9ka`nU0|3}k;I|^RHPs=Px@<E3b!k;K=?>`qFeKMx6k0}&L`#CU1#>e>x$QNn6!EB^Smkk>Znn^wa&*)PC%N#VwYQC{H)iHcq#=;za;8%eFP0TAdam<dQV{RGbvj`*PP?)M*F)xpex!<94Pij6Xe2qU341<A5@TNIgCzIC{nW#!j-s<A7<Ukwj-{7o>+pax$Z;URJl9keRBFtKOg+4#KyHqf@7TCb`_GC!G`Df0QyWyvHRA!)VB@9@{B6bnvt=OI$M%BB!79#f{%WlPEWV%F*U^WLx)O2!0COmdHL$LKhN#?T03DwU?IN1`iaXeOoQ(n~)ReLc#YG3H6WbcTcF`4y1+?RF3k%M9-O$BkO_nRD~(FKi9g^_MRlG+^__y43b*nJBHCD2>Lqx1)$AR!vW+EqRgf9z2lgi9RR{&#oy13?i7$s%ds!engby%^*qOVqSA%?fil#${;&Hb065=OIoe$2STZ`3LIEZ-4Vw8%5Mj^R>opRp-*_#}{;fShe-mtM}g<r!ZyHvIPa!)wfb6kBR8>4Td!PSuRQBA;w-`7G5K;sfBS6p3Qst6ArE_LGUPMWjsWnwhjC(p2o*AUZVx`O(y7iEz=>LJ(yMpl*v2RuAbagtcN+EF{R!cIfQ7&in<=yGz26adilTS`!VD<LjuYK;5!7mjd;#Ij1Aq~?Xs_PIKu=cG2taF)uLbn2NKfdO?79oT9cb?i{YxbtS8ym!V;u7Y0i$d9xKISUo#`?{lp@G>;uZQzLa(#&i<_m;Q{fHYSC-Q?;Z8$x~HN$LirU_e;@0kXZbym7oRWbB~L&lY=)<%4#2qL-(u_DC>DpB#?uHR<|lZ`aG_rd{1wu@q2jCMbr8Ru=u^hg7Do#XpzwOhu4ogEm+Edbg@MLh(D0VYSNsq_JBTb0tPH1R*k$CYFl3mER~3Dn3hZ802EVIqQx|LgBh02a_xw&?pYJ=IXjhQA@k^m9QPk80Q`ef_ip(h|asSa!!k9J+#S0$mfn1_p_^Qo&rM?)YEmGD88@$fiP_fV>X|>H`dO^{H6njqzmUPJvP}i{J`046)nh44U7WWN%SsKsX;L%&~2evW5!*#*B-+i8ThJQrTuz4Tx+G0}y_F2g<_+_S4Sdw0VusnX$CMv1=cWb+igy`pw#=~Yw-{XyE>P<V^j#s9-o;Mz+0*k7!7_@I;jF{EQV=CI$%A1VLR9uLxP|&Syrp=kun&U$?+Xy2?(pmA!KE`1u=Izg2LXu2@cl{VPm?pRbB?#pR{T=p@n_&<p$PD)SVzR?mtrlQ3JftvfU}{{3$uwbdKBR%lSISf`LOQfE3C%s0M64Bx+!ga%r!YeIU>$76N)@qBtP+zqg>04DL=Ku&yT8)d=@dsmfGh-O>3BO8QB|^`vg@xe0!J7DjL*Rsg{ANgD<wy#IHYr{Fb)r}HqavkKM5W6rn&Y<cRWSTDE{BU6a%jyyekxgHIlr{p8%aJV6TZzAi_<IUT2F?@?D0Q=5u@OY3L*pb>!vU0m-ZwrKVQI0yjwjZs)~1M;9md-Ou<w*@(sEBVMR#^$78dk|39W-?NXFZH2E~#|Tk=Mar>aD-NA!&>^IDeSHZJlkD9zp@Op?h8D`fYaYJfG)@u7V@yg+5yB+~gm4x(qf!@l?JFxwM`W0aypJHw|E%yyaEVKl4uS&9pn9yzdlmWlQeSaBRszr>=y)e$JPMM*)Iev}2YO~d)+9J9&$XJ3^NYRI>CLXstSeW6naPo-{cQ&y00+3`tn%B2Q++CD(&UgsB$YG?AsS5%<Satd$u?8ALazg~SqqPUV#5(5r?<?xc(x`PPbT8t*u!qp`8E@f0w6sSa2SX0P#jDyxb;v<o-~0n3;HkBh1@HGP!Lu|(9uNG_jYI>*9g0FN5}an;3H{WE_~y1zR5W;cPqjfY0HzNJcO89drt{!WqdL5Es%0W(fJ_i-j<KlTjE0j&TPJykxsB}hi6jDw(yBJdGG^q0)VSG-Yzb;EULjZhJ9~DPyHsEwMQ2V#c=7F#FyjTDLHLme4Sm;P5=kA=x;7Ryx;&l6R0z8DQ1MxHFZGd`wxEABq8W#ehEmb*Exh}^hVPmeb0@a+$n8x2HjnViSR|$^+zKB<w^y7N1#}&K`ane{)MznG2T$I4WlY3WK{w}{W>@S9UX7ZTlm67U~rRj?q_j4xh#sZnXXraYk`B<Jx?841}tr7$tf*5Sr24j5O_%<gvY~3^yhkQTVj#W1lg|=ze_JTry@6?+`y*<(t2`ttZ+`_8R1ry8Bd`xl3cu-f9TYtNzq`L#vovT`!clAB0BrLs@H|S6gg@J_cP>4S^w<V0VT8gJLWwa-XP&7vloJRMfkoM-z5C3VG1;Kn20Nrh2$700K$8PPd#M5{xIxqtV)QK3BpDe0qUS1{fr)%JPY$*+Zyy#GC63-d!IB-bj-C_wRVtCKP)tu$-9_J*tx$Vs)Rj%H5+eZZ;>aGUke>8SB5rfdvG34dmn#e7PX=MbH0tJJ4B{e4wz95t<wj3(q-WTy@+sudS}g%sJj*L7>I)mHWcgto9O-3LZIY;Rv*BmRfr($8>PYtq6boTTG~2V2L_`fKI#G@5=Tu)4Q~6|?%c*x{Q&mM#qkZgukhnlc%)En&HrvaTfB{>VCT64{c}Ni9aIHoj`9XGh4Flk)xePg?f>6vBl~uDWKE9H)qKeN6-k3c5;$3coB1WS*X8-0%>kZ+#}3ku-_V+p*T$4QrgZ&Z=0a>Ao)6K_Bxv-}O(ITmDK_tFNWWs9LTsl4+;S_j7Pc<3r5h;a)+e#VGIA+w0lN!4Qs37D9bhLtcHVWL*rhl#R)Z@Qw-V@PyQ#3k48knHz0g(o8FPGukBhIX&J!5LR@>Y7bIa!6I|2vwY(Py{(2f!yKyD1Su`PN44PwBUj97qpPh8L=fw3Z|p%8qpD`V-4vl$~*dcQL7y|_mZ5wf^&U+$GKfLlOE+o0f>k+uyWWbkolrlJW^>*Ez%n;&cJ#wwh1JMr(UZlOu6zltD={4J(N422^MyPlej%_zXjRh799C>9vlrP>nMc<GTix+>r%>>2qB4qb;hnwiM=ONkFJCfMG{`WcSIkBpVK*(udJ*eb&{yz<y9pyp`oKeYR4_Z8EJAmEE+?AmkA?Sz8Yen3CC@#o0Ll>8W{;84xdSGcO`QUeVgXorr9WBKS~0Apaab+S@5Ji{|4&@8SnK-GUbP~yoU-{R-w!cdLnQxLC~jx}+M{+Bp4-kw>U9)I-X5+uZliF{?p8MVxNUB02I{QT0ZglFt)BgM>;zPk;Qk9@DQ+LrILPb=t|$&;BQ#H*0NDa(^r#pb=6<NH_ep#5P#Y7L4vuRLix#@Hl%MdoSiKGo`u2r;Q1JaMlrIPJz!55p};iWe?Z`-sjJi6hLrYvCrd!8;BDtdH(d!ao+M1h(!A+8e|3yWT^zGXq0bpzro-Dg-Zcz7R341jyo^4=0ueIVLUErde4bT=kqGw;_uAd$itYwnG3w=QyfO6hP!BAoesCmd#90toi7vkna_~(eZB>-im9vqbrmRy&Gf)M$8`>P#&m|t85j)>mp~s_l7<2AL<Jg>POu_BWDgfX|>;p)=>jZTI7`#BzUO}P&&85p9IvuhRG++9G3Y|5X4gp`TD<z_PqqgquJb+?8?I(IH1q!xw-zPooxt=2E1~Hg#PaU&n=97MNoKM@g<yQRSIGA;oXn`FBk9NP7~*UK$L?S3EFL+lJ{35+n+z)9Py)NH7+kWcMY*cowt{qsD2vM%%^@E5}p@jw#{r85o>1T(T-E|mUTI`t8RCZ23~tYA<hmc++IZxQ1>n4LZpemzQaZkw=yb?DXrGYl3$sz*0D9+a2}@JKTFMJ(r(-iY}=MXCeTN=`|(WskWfKHO7?==qBp3in}i|!6&!vO>qzY|A+eSUV#OBw+a*{LlUEBRp7noAxcme+D-8L2u(cOu;nI=2jceN`s5`77R<gWtky?_`P9J<M3jL`We)0F@odwGx@y6qtU_D%mp})O*`ej!d1(O`5ZjmR$#e(zU-l(o&t0EGk3Of(N+`2G}73U%W#!C%;*Po$vzT9x^frjR2E*!lm-~mnqc#+U&rY<Uh89y5uFUC^|uo*q8X^t!-_{Qtrc`$VH-uEuO$tFC$@n6#t<XRjCHHpSjOE3?JdC@X(SqJBPLD!mAfulT{;O8GoK9E4$9M?u++sr~2VfpgFhI!n^DoPlD39YNDMZX|W*<=eUoaHRTWbzq!&e7_Shy4VIhUDhszDva$p%0KsmAb>&?nF_8vsEsEmJR2xDUS)8PE16frYPNey0u&Am21?5gCw<Nnxv!VICb=OjD*1?pCqn5Mq3#THw8eh%G~IQumMzTFh(&+rq)2EP?B6y2Epr;gSp0Kro175TY;%$v50Y-Tn!IRehLX{J6*tqLfgHwn~)$fGI9yLnQv|7*5<W^JnfO_vEvE@L(CisHxm{L1s7RyqIV&`(&=Y_TdjCg=uWxm*3X7pMP~@gME$MYUoym%%wi@*O)M2B-_X5Dp3QtXcyA+ek4Xq6=i$~Mg&q)|uRvqc#8{k=JT!uvWf(Y(FmQP;LO_k7dzO;B*@$lp=rE^Au!(`YlzOg`CPITI4u3{~p-_a~5NIaS{fD~$J{$xAknW|`9>L>LG@B=aN!1qQj|(EsEcS@F)ey7@!^jA^#^qIyQgekN>_IGywYi5{&qqCCvcNpS;CPUTNW>BLV!N=(unwXyu_UB2H()d|7kcXuWv$Y1mfZnb$Pd9np)L>osq$|`$##5@ZjRoPI`5OndpRY}KN>ET$*l1+B(dJ&0QX9pZbCpo8w3Y^;Cnm^RGS!de`XeJ9YrStkd+)p=_Uprk_H=yHF@TCeb-#SMhdl&D>9+Z;VG`Z)utc*SGE{*CdBHy__f5f3`zF6^qBV$7a)*wqC|gA#$sRjB0y{mJ*8iSwnN@AjP3Zq>O<}9XB%Uc;Y}#Yn?^QTJOT#@CK!%$G{gluPHa4v43Lc1e-S+5sX(VXx?Lb2ZoXksP=AbYoBm6<qrn7<M1FkI5I^)^@Eh#BqrO0Zjg|vhLp)E-tW@e5Lz$;OgIno0VT-4wk2&`Y;c(mJ8r<HB!!;4;0wmyoJB*X0MJ*indE4MhVEo*nOFN<i92>ln6zTrW_dohgxOijlJR8FgDv(u_qB#u(KUtWl=!ZB6;Ox3ej7?{GU&NGLb4iOXYVZu#DUXcYAqpe^TS?iIsTF);eH&9AYuc_J^~8T#2$UE5H0r4%Js%BJ=~-9LS*2i%t3pWciFOdI6@UgbYVABR!Cx<K|Bw`9XB!XC?gvRMDwU+1sf&F_;ShXk&2^dBaSJMWJxAq%c)bS^l?~L^UhTR8>0Y?p@#jn2O`67FV`(+|q}{2<HIUqVG$(qC-31Puu`rJ1^2e)5itrrP%~m#a6D~qsEr{+c%F9JljSg_oAsPBHPNy795!qHC3%ls+Hm5u)IsP}cKLL;olG@llE2tE(vbAKiKORURyo!XML7w+1CdgW~h4|S{g+w#UUl5OOJlkhM%ECIAJ`8jwNE+Clw6)lme@a*g!c+%<x_-`D=m!}x%M3G<{U;TY5KNs3NZOGrga0k#v|bg`;B_LGZN(1!rGb<Kpi>OCJ9}>Sx=>&C-4X&dm<j_ux|pI8>KvFuz-u^=sQlqN<q4&d<9g>)uJ_i<g%Od)*ea-FFAGKCWwV=}7Z}IG*`Y|o8<NPS3W3!H$r`19Hc^hshGnrH>0ThVLL%IlBA2>E>~o~7tt_^IJZ>R9N0#5dXwvnvdg2ZN@(y`b#gNQ5ZdWaHgA3VMr=C+X21II1?8n)pN^WD2Iv|{rio|kAhuBL`Bq`hfmKyTmG&paYM%Sz&IFUJ%`S6DkOeT;&Jtd<~5&b(&WLKS2k$V4n3gqlH2VV)MX`<mYt_W?fDmfpc+7R;54#)o=efu!HHOEVBY<4yQP>Tn<=LTYy84W<Ydk;x|?%9BMcwZdJI*a-(6!bLtzY%xb8H^k@>=SpF1EAnznVgaxhaT`(Pgwl@XkIEwxm46EA+^-S6IO8WdP4HMSC&$}SnMRGX$AOL0r~*;JmbBu{$WArW30pU+;PbleLdOn;WvF9j9Sg#r4fWDjm1Imb<}ptx&H37Myi3wTyQi9B5<!@liG&v{7V8!1m6$MUgkE-(vv3=)UFHT-Cfr3!)6){QptsP+Rvp>{n|tXtqEfzKUl($=z}lY$lPZ<edTKcc8u-u!`CL-+c1<pAUER8Sc+00c1-IqldUK!5&-<S@KrT*du}ZRjDLg0)yc-*m8?&L*+IysE`geEdS0*ZYeqGAGk&>2tpFrQpdR?ZCu3#FF2qvAiuym9!@WjpscddJJc-ngq{f$t9M6aRre=h=2b#_=5t{2FmP{V++V9Uklga9NvLzRZ(VUM^WC+$T!pQ+6jzM<VEn5VX1}?(!jbS^x)G=37wzSf8+6BrTUwYHQ&!#z3!;zU_b?f@PqyzF%rP%wB9<-l?{#$JzlMo`l88+?q;NXF!>GF9Bf_F&=5?m$edr+G4PRVpQi=c^PIlfbPXMB{ew&T-#Av%f>>`m-tSt?3G)-;5K--S`J6yQc^#PqGsQuU2awCr85H_GbZct0etLQ_3)28``YhjekP^;OVms$AMHjv_E?_Ur^m>p0F~#zE~Px?>u$!6qAn6Y&ycSa%E!AsnjEb>?ruWnO=INhbEZMevCy><tVM^o1daH#zN>?U^qMD5zKt=;&k>U+Z)hsa9x|twyea6-z{(d=DNFLxZU#&?m+2>?7^1hmROMNgy$b+DJnbK&}mq=KAPt?;eE&T){DdtK<{Jg*IuAPEw5aA?<3wmT^REZXkk!p_p)trSe%>-xPJF01Xm_K+hJhtn1hmRTh+-I^XTE1V;eKu;!8ks1PcC8;41@X-Sq;k7j>sWv`y5*iwS8SeZ?QC@M4Z5|s)Pf`oh@U<-9hY?563+8=9nLJYwl$Ww(4zP{z5`=R1B+^(x;4<#<e(2C?1*f=14XqK~_)GstSfnbB-05K1d9~;p*VVrIbPW?3kP2nL?HyM*{iS>%wivI#bzTQ89--%F4Uw|yNhw|`^E^BqN9Gc`#2rBRwvc7k#YWJ5{hz^3d3A(C-kwlo1qWY4ZzK=7Q>v5BqLB^7Hd(nHAJxvf8kW4*8o%@1GWx=Qlx#Gr@Q6<~B7<U+_o1aqC&FZF<^9$D>(SOkVeWeD-m<g6=Az5VES9_)y-Uah}0n=7brN+JwGv%HalSuIIWxdfDE^cNR|ImM`$EC)Dbl@-3#ZYq84&W0Gao{C7dL(tP!7MoH97#koe{dvuJnZ5J3!`LP2W3GvQy7G79U>Ix#}w^{e~94ChIp1|xW)KmbZxNJpdz|+1bp#fuR|L53L9c2bG`UBrLT{P)w{PEVl|+|6jWTJ`$;D8cX-l0=0U-a0;l5xH<`UAsg1_;VZ?0pcYj;|W{7=^-CaT%?9ciukVzM#Cmm%Q6~jRTeBK}&+?NJO>ZY6NUnS)Rkc4hyjm}r^RP0^_J@vbds^l@c05c%#C&nVIO6tD$HoyarV67)Hp(%(l(0c*YV;E1S5IWLxW%1oe$Da9Z?Stw4#(OaOUgwd#2Id`7Fxz@#Tf+QiZN=DW{F&`&W&qvwRDO?NV50#7wOSOT_@%~Eo5Eg0KdMbtyDSW-9hK{4`Uk@J9a~}qVW`O27H<Fl#zKC+5A2UX8rwH$)$0niy;Q9V$<RN*D`oY5tT<w6KuAB037f6;4nOJdga2LCOe6DQfW$jNvr0YWP!B9|p4CniGbm;%Ey%(H@_%Xtf1f;^H%Ul!&??{YilLQwBtNssicQ(B+V>EyW`uM<m9*I{Eejabp%Q}*RMtT&SVyNg@S6vKh6aJ=xy&mV%MR&rOp^-Y0%^}u*ayj-wBTqQnWN%YHj&)~GP^H?w+6zT%S}Jo|K3Y&j0*?~B;4?do>Y^OQlBw*UhcX8hIL9kjuxRFR>(LotB?L^q_E+Bs(mle#gWYf;Xg}WK~r6uUIY|<^D1&KV$g+y!P?jWQ4ZU~h)9=g%a;ktR|(YPu6c)(8O}`;SUaU{9TuJgL?aj<#o+eODpJ>GrYTa<+ln?EU8Le{L#fw_NM*4Rshk=C%}{$bQ&EakyiC5S9hEf1Rpe+0NE#JVQ6fjl*_03*w;IH{`FDH~G)K?5DsBWC@suM79YBTXzD4O-_U3^TT4Sz82VQpI5EANe=kYIDE4nF}REU8-9*~7Lhs0m7!n5l?cVZHF(K53zfv9eG3*uIb@$#uNua}WKwZMQKo&v)p7njrQln56U_dpgg7#wzSu+?}`vh-Q0DQ=zosDIBfNGs%j5!x@BkD#{=QvEhhEi7w6g^3=5;JvPxOwMB@Y_ze;&p><+j~fyc-3cN^DRYTTTua0J(j<xmO}eHSTNq2fcrzib)PR9Wp`FW)b(+(nv4b^UFEZ2zA89ZIt@dda39|eUEr0#=_k(7D))d8ASIz6oTmnB|W~(<)RVh(0URG4fbm0}S!_Tx7l#Lvyn+4)SnbsPSZ`#-#$QJCoOhj!!ml0lZG^hlk9{7(RW<Z~`1t7N#g~ZW{ZfbbmC$;eyzVZKVATqz30KMe2-xa;Glv5UuP!ap@?(oC1<nBq~OK4Epg~Yu+RU^I*E#s-p%sAfX)DeB0pj!Y?_pnQ~I!+x5|KxEid>#~0$_ZlwJ!6M)1)E4@Oy``ALLWq0_aQYZZs&umf)W7TL0@{f5vJvgjJTaA%z=gRXfPs`S`gC1r^YgCl*K2UT^l;kqf?2-a<f3<@29LK7-3mw`+}Rog!y72sG=RB9m_X?ccHkbUj5OtCei9M9$@HD5G=P>(WNit6g;(at^pwWzZ${bh7x&)W_gy8+VY*wX!1Wk=W||F2mZ0wb{vsCcCn~?*yKNKi3-apMKj9dS?*<d`YHDq9c_yRZwWhW3yaIfP8l|QRjaeeRu_e}4f`tnid1rt9Mq3wtk%50++%pn5;7_4Qnz_E*QAHl6D{uzw&qIeir=XHqwJ|w;>B+Y^JVx7_t&66dImB?pJ9}i|L_E>y=7F{-IWK5&2aNQ-_Gl_4gI?_j-<2KRx*60(Ma5nGz$P_yfmCOvLXuBTYw1kP!|Lna{+!IBc}c)<Uh*`3#Caq^miX(oQwu02s}=p-Of*l>5ivOz1L?p&~$E8_MAQsn72FjrdtDY>m1xD_njcUFS9%<=poeQHjhkviA-XYkqH@h=Z3`<(y-;=c4h=n1(ItNfT^1=A~2<ZL#MEpAZ1l&B+xLCZ$y^VV^ZjGA9L?}Y=AvbhT8hl!6hC9Zb3?uhsVQXpi-G)vuGSuq#MA0Kc;Pyhp(fG|8@6b3?~6F@>|Z_hh9!w)})}-vi+H}As&YT_QcS^8N#E7-A9fu2C-@u1pHs~HC~C#H?<0xId(DbVszKfj)TOIq{zQs*PpY)d|}lO4(OqFs+!x!Td$m2jP7Y;I1mzi`PslhU$4gb3sWq4a5XP?N%j@-zJo>{P5jh73C5FI2mY_TvJZSgIi)!cM%o(nZT(8+VZ>Ag+o2iSigvv?DOBxZt(Y4DJux@#L1cmDpm9*?2N8+<c@#CZ4_xApVNHqCbmusWaZ0Rp^4&g&)agg)35@z9wfsKonVzMsU8TP!yz~bq2S`$?Kd@!q;a}u%O~JwZAKsX7>VaMe?S9n+hH6ZmR%%mC%BeAVS=-bYr=Q)f!NOl$V{ZRt>+#<hDSU={wAVqNu^fuA9B;T4hyUJg@!)1CyLhIxINx769$>lO$)r;Gkv)ZI0Xs?0N~aL3x|7}nD!AvRcM}4&ZV3e)0a=CbFA5HjQS)0uEDogpn4#yKVC|!5JE{Vb8@^Vtm^!(7wfHD4e<UBH@o)JUCtdfRI&U?q{?S~XtfLMje||e1NSeaVxMjD7<|l@CNEpy1WO{~3aB#rz8VEBR_}oxIL@5XR=pnDi>*&^afYS#YhH7vkSN-&W{5MI_^nhv;@rlM5$I!A9J^(~4txrUQz_k>je1t*Q7t{oJ9{5dfj+$PNGUClq$uquJ`Hr7xYB}P__=f}>LR9B29KYsw0G7t{5IwZBQH%E}a|=uTLab@S;`#zXA;;<C)>hOGsyJl8pz{yI4<~JdJs-n0>Skbx#@sclasDEuAXLtgPu@!9W~|oQUa%RER63*{G3v_UPL7wNfV45AzcR_M=AijKiB}NbaM4DCRPD)vg1V4sz}^7Zxb119cZt{{qZTDKnvO_^W8ECf;wVv|c&tU5+BNi+dt<DP9rv<ymSr^ln!dY1c1(RZwnIe*cN@tJkdQ$1j-xEuu!g{aiSl=Np}`xE)yTo5AO79DaDWd8qG_(4GM*sbRn)pd50b@l63MujEXq*F5x?M2*Mim75890G`FCh<ZtZ=h6P^tSF|`6DNrQCbK;ARha>e64e5*Bu9)yoTzt|xQO2+X*LJQZ9!iM2xf&eYqYM73QY|bI64X+P7-f~?`#$GEXth$j&>Tn4!L!(4aycX(J-m3~7IySSe=sMP7vu$BG#j1rYf?=EjEiTK4$9j^G|Efh3z6C-B<LS(O^qN=0CjtLT>TE&<GC<xNE+ob)+)@5WrwpRv6xi@B1S;8rr`32!_C86}1!{r-cW`;J0{iqv65{q35!IhHoC53bg8aUT67GLi6d{ABiX|Z1bw61I_<q}NRL7umGP0Ys6yQV2Z`)teI}AOk!#*6<fd<lksgOm&55EttMl;CL%)`9+?RWaOIf7rsW1^mvEjPC;$cr4apt4b%A=1SyT3M6{x0!!*i=lYy5V2H?LTu$Q0lA|Agrkc(XkKMSur|x|5{Hkq197YX>NLD>>jd<*z4k}w8b3m1u_e|(yGiu4b>`f(?d)}OXW=5DBg4;Z*(1z%8Zo?Tuc7&^fU{Kqt_ez9ByDw36y$iKCdhUDkv{=~Z!@!dm)SlkIBA|q44`FS`@Q`5v;sv>-o#cvVRuFRbF&P*+<z<%89}(fIj2l@WOK4VoZiVY6BuscVdcgaCi&X`QH$#pk3hTu3M|2wbVMK>orb7@LOx>X$buM{Up528pCAxY!3UJk{vXUg`49+TgxaatTT|e1;Ljm-eXvD${MI|n7GH0i(68Cvjl>cG$I(q3ghg^WfR~c$mjrKo%pwvL<V*Yc1YE6Nz;yI|w?UXLl;HR@&eDG^gabUk)2|5iN-sNA1XkbVw%1y@JNAYSpAjE=2GBING)S+a>xDaeAT(kq-wFVuO3c;~sju63B!^>^O}-vl%2yB@0Tc1{*19go{rpFjuUwgyuh#SBt7$e{1;Ko!UfSVk8U$4ggo^V|xxab<FPK2uGsj4;tG=S3Ju)J%UmV|VK|{i{kk12BMvIqzDUspw-JbwGQOg0TWOBdY3p_eKT~cL5qUm5HzIt7FJ@+mW4@LoTfu4tzZVDAtm=acz@uk9~fwg$KAMZDRRQ)rOhB7NB-S~s6NUR`0n2o(*ZeF6P36nh(u7G?IwG@)f6?%jQ`qrzRs<40poJ3Q)U5Z3#3g9+ogv52928&cCdCzc5Amv$D;sh+V)q4Dp?e)cgU)Nl9E5WZnEtv70$y)GMbAdx>Y6BVX@OG9sKXm+LXI70t;gd(O*8UAx(<iQ-Bd_AuQW7DgYq7p!)U-fT2(!&m78>y5Qh#IPRrpNigxO`gN>vU5?2(kkfhJJV>(g=Pd^dAeB<MI1A9CK#8aGKDuf3S)d&&E$9h-)41hOO}ea<0w6*K*>j70EpS7ozrjcC2Rk?3b4sat~|N?-}vD;_q=8~En4f1`KFv)UUk)YLiAbg6pni!c5HV8R)aC%|U}QjRcl5Kp%LVh1YDP-Lq-@K+9cK78H-Nb=GP6Ectn$gVxDvc1A+&>xq2XFd`Mc4=!p2AZ!txOZsf+p-cS=Y-U1kSLw%kv2KNTG_=r-^s1Odkzk@Ve;;)N}aI|d^47N_ty*)?pNGuSaC}w8_~$O0{G!@2-8Q@jAcD=dsymGi8rbsdQi*<`Ki1F9bVv1qxgv-)T0!}E@$b)?Ek9K;hV^3gsGh1LXN6T#t{aHMgmY{DeA=HQ!Q+{Kcbe6z~<URy=auIqCtAIK`+sm1Y%I+2#Bjn;vWPB$jvlyM~F0T<oRCej(^Hi_8s-x33(;b`wPKQ3#!d<*DRFCb%UMozqo^7v#tk~#8JGjM6b($COMc!p#b|TvyZ64QT>>Emx!*bvWqpBP9&Q=)s~s(W4`6Yf=n{^CH0^imxq>`nX!-jSlht&ST~y;`Y7f(N9d+b^3m-5^%$;Oh?7>DG0DRYx^Xz44dSRPY_0XN%AQtW?e8K}R6nSwLQS7~HC&|u-_%>i827p9WIR0_^b{{-<-bX6@Sj^Av>VU;*^)*iVIf?<U-H0F<H9kfWj|Iytv`msgsHXlLjh{%ji+DH%GtTLv<eQYXN+@Q)vt^)b6_8(G+ti#lf=U^_b4`#NT=T^v7ldfI5Awi>pgauCC8z-zDTyDBOzanqTbF}cqp~p$ewORW8ZvBS7qtsNUgmP1xH6a-2wSv*uH}|FdRp;!Skp?=0n-fqg_I_0SmfAOL&jOdpo!6jv3u?xA><05n*Re?9Ymo7V_2H#VYYJSW5&&);<uvF0_A*){%nU5{`Ab|GC+rQf@2!ZPP`XyLz8Pfj2IXC7y5DkBFruX+Wr+zvr`}!+Ju1+1l_FEDt6u+-to4V43m#)I<i*LdwNK4npYSl1hoarEzo?kNfoQ96nd)4~sP4o$oov?$AYA@qHs<W*NeUMM6o#PjvMxP&41ayB!n-3F^k?x++K$I_y@cn4qG?ZdrAXKN_!mZNED0_rZ%aTReYl1m6JU<i{=U4&uLgCh<%=RDq1q;@6wPdq`Bq0&@_ZWN^qsTc~^k`g%3*l8Wexsx3U>=j-qNc@KZ1**uxrg(H(5nr1oBj~Szq>5tqIjOitpwD7(5s^MXxNmhZ@4}YivE>u`~iA@5VU?pHfQzhp^tZ@wGj}QfR7q$}vFJ`kIv|RwEljYuUgGR$ZVRTs40u>v(Y3gSg_@;^t8yR`1@W?)J;_6cX(2z&AeoINFbssfndM<VgJ;>7D{6US46pmjY=3`vI%t9BGo*LtO!p<jHL*qEH3~w*rtxRPv%sl$X8UAaDZNB07*X1lHcAKe?J+MW^lrSg)5zBn-%w`A<FES`4Ou2X9TEP0Z${Ht?<l+V8oyntSJ0~}h%-OEr(aR~XlA+Ti8sxnZ`Z6vW2RH&1l|lf;ut4X;`>ISN2=owK>Dp@sV_ahV3MVr<!P`>X?`+Faz&{6&%_r6*3fq5viIKF^nVD@ChHLAb1|)(93Abw%E<=f&&N8cLmitLB)~~Uc{~pOnCW%SS?3kE};s*lqgyiW}RcS&=)g(5@Zmj$=uz_mQLsa~?-B-lT)qN@m0eBcwLPe>x!21X|tx&pfjVyfuiaP%B>x3o6f$jcA@-KUzS_KV@vlgyJ%og<|O-nN=b*GG>0a%?sXudAyWClW1@ckHNn1|~Ah&L>t@UnrbD^#jZT*qI;h6hPGhwekYj|0<%kIf^K7TUH{iJ<K`#@Q{ju`NH`y&zrqK*f;|G(>kp@6PSW_u7io?mi;PO;c;Z>-H{a3KQ_q%02v_^{D=xjWSM)G`_Y+P)-Tz&Q_Pm9}|6?kX5`9{L{-6<>Mv0qjogl#J*&WrzO@5Op?^XyiJmA^}9$XiSRml@4dL^>5fhQbXLjZLAi}S^pYwH91jTa2#XRLyIw8!o3F&!i)IkkXZ*!sYmE&Oag-<>+{Z^*1YzjE^+V+Y+ExLWd-(!n0j#7EioXejl}=#RDx;yV_HMRP>H?oy=*KX#QIu~s8#$C$r*zamMlzH+q3R$bXawgI7&Oj@gKDtvF3qmYkmn@$js`f<9UVx<$43o}`4$Bz(ugI=WZwA1-_-5g_4w5YY<a*+<!VuB5qdZ7TLdAE*!<HI2dsrD+s&E~M$f3;iKXYgqyN_g#o|T69$RdzycH>P^lCRDluP?T_E1YW%z>X)M(3GJAR^v;cTL#WR0k23Tkl)Uo;7u=wa9ni5F~wb59uu@M_YJE+kiqA9#tDr&F~Qgq=yhidq?g!mds4{jhaU}Z4Rcutmn~1RFaMZ`|!2BuLFxc3wI#$gk4IIovc8=^vT{1Kb?x(<zEZ=L1|)fgbm*bZD%nFZT&Cjnpub<hs3cEFV4ittXQ@M6yZ<YPQZw0IB$JWx;I^N`gboIo<e%cx%QB_Y3fE_jW05THOad|f2g$W^{TzwU)mH;WH^^4ev7sqQHM2CqNWFNHA9IB(#@VihQ<!D?pcA-GP280T%&kE7UOb+r%sR6ftfX#(HMYVsQppb8y8Q7kZ(?F$(_}i9R&*1=g&MCjO|?L1{@&BdtCVEXIu&zA$?!uqb<endFmQ?p`eOnAhTn1`5TKR{+5>7Wn$uU#_v%2-wy<00&l}NfvU&)V<c4yNLp>+%qUzy2e9G)5Ww(P)HD$H-jPWWQi1{dx(Yca2ddsP)8HMo`JrDSSj|s9WH{c+=}<X~XM4H6UqGrx_tff*qnu&YSvOVvvQr23XMA2myXb=9w}Fxr2J!REgJcOMk401GxQ=!BfFxrDoJ{Hxwi8C_BUlj=ma8TD=L<RqUcwL>yLCpYb{M_6f`}q-)O0!a<-#=PdY?XobQid`=<+#G$E`<mk#;%*St*WFktY`IMIu`8NT2+ul!{gi)Ax~SK%f)9_@09|xqSkaK<w#m3g2|n^1<)2VBJErd{mWksBMN5LLorZ*kmn<oACuEDG|iD5Q_S<f`Tm+ElVvUkZS6vW&xmoEr{j=-dnbQfU+GMw)^lRlv9^uED6htnoi(mTgp)tNB$51%FTnz*;Lx;Jkg{J#bMm0q^cptkK|O-`DsA%ad%I_gOmtOet3{;zKc2wy*cVk8h5f1Xcq8{PLU0-J7kL%^~-(GmC*W1!pMdbrxEme8jqCeOgyTb7@#oq7Ny`5J4<gNy?O#QMnZx?dTa!ETaY*u;f|yKw^BQ@lVuPAZadCLs?;_W+ab)55TuYzBD}Wj!h|+jgcO9yU%Z0NA5ZBz#C9+jX)PKnHYOk_gQYeS{k7@=Rmh$(&%$q$18A(zc)X;}mt>0sLBHc<OzbEIP&?k(NGR-yZ<<T68P8F|H59+9fJiL{5K7?=Hh%|(XOJj%-Yz2h9F%$vvemnIMI?=k^$NOg9mJNly8tOo;`>_+V`rFj#7CW}AOK&Fi_>?NWPwqORDt>NFj1BV9wju(5*i9=_ste&S8p|-l?BBy`z*i!xY66w(Y#T7B*#?xh<YzQMAM7-jn*Fo@i#p8jlvW}<e<eq0qQnI2n>~Vl9Ha^gvPW)t;-%j2%?GHw{mQc^xU!=`%sHKvYB6IWVAoga((zgGFKe?ggxhN<WMq0BBDO{Wdo~0)PlLgr#?O?QPJ`Sq`aS9Z}~T}GN88SJmVfU;f}9ZGNfVyQ=78y$ukgM2-25eKa(=Af&d%H4JAkas4D5liHHS`uND+4LySOArM$=#S>Y5bGjdyc!s&&Uwt-hhq_nN?M9T}=cWvZ8O`jTI7|N-;@mAzgYJjy0ds<;g4lJZ_hDEbE))@=!K|-@lYH2KjhF*v{e7ivPW2B?V<cG#X+kRBh)AlYXa%majh-I|KrAlz_5C~lZ<2V&NsQd^VnCR-e1j~7$zCa-88N(U{YCTfjSa4wZAS9U_ljE$#k_Dd;P}is7Q1!d)-XOyg7Odg~##Wj&TZ$F-{f;exbPZl_D+$u&vA7g=8+sj@g{J=41^jq4rk4bP3u9r@G9Si-(8!oByrML!-QWdu&6eIPMtYdgp(fqF1@T=0nqTqWj`X*X5wujAfn!B-*9=FhyNjVVH1;1X<NDcpN|l>RJr>U?msaW2B+&snrdn!k1$dFEJJ)(0wl;74bIk=@MQ-G&?H|o(p8El{rhv~8MS-m<ynvqRF51AUMm)pV6;vof&G-HVrJ4N@0vuSCN>StP4Cqed!AY2gVaBZ{-tfuf-)8XgiUbGRXT@+R0+Kia1#shof`-(gh}OFzJx>#-^|hZ+ZS>j{9;^Om5oyPp#F*S{N5fmeM?Yd)^$<rLk&1gxmS&ny$GsTRYI-UN*_A0S)8|;8$jlNyT+?2tL3<1}uQX!j5mk8g4AwoAbw%#tK(4we#7K=>Kj{=mkUgZI@1v0sPh)1~<z8G0R5R-wlr0or&|~)BrY~k;?`N+dudc->hxIPI#P?7Yc2V(1s~ZTaA;PMReuur;>V_lrC+G!$WZ8R62e%47*K~501JDxq$OxJCcp-USM3Us(YF(y!9Leht0ZBj!g%`ixE5DKwl~+ntOwK<EP1PnYZ-E(+^)@D2qmbDf(=2F>v-KJwe0abCr^bJ73|7mEQ1yU~0O`W1Rb4|4C9g-eCp>uL*g>wHX@d>DG3_%;AfV6z2|G9Wi{64(P8#`{#Ilrw?o}O^8w5$O;uk<fsu&hhwDE1bD@xMNaX#ezd!zFSVUivKH&O&XW;E}KL^i%<yJ;|MH!xa}rUM?dgw6O15C+Wq*oQe(2Ekg^w@~DXJ(oX0js73=gHmPOXTg`U`Xm4tuOKr{?&4^-=95yc8fD*f-{^BhR(#YFw2|(v=P<zeN#}8o$MTTCYQ7~8^z#)5_cixqxUa1DW1Ie7`gePLQq0YnbiVQml&V5A65s-<qk}2{+<*AGv}>YZXv)VKC&NLzkdHuc(`5pzVYy1r`ls|#q9E15K12)-+)O15^sFobzGk@+p=IAa02~Ez?fEO4^Q>>YsB=hP6|>GD_0kdqd%P*fW2VOIUrtg4EnxT0r{kD{Mc|EOox}{#rolocUZAivh%gvcv<$LAB!#0QSm&d-hT?N+#fuU14%@_{xrDBv0sq0RTtnVY^Ofe`z(xNAX<5#d^DRV8mfmu)LD<jpJAA^p3WQ(pKJV~DMLd->LqORmV5bT691<@&txUcoaX%VF9(8U!6IpFFFeAh`>+{}ljLn!SoLIsHe^F$m3#P~<^;mJom97Rchs}O@xEXb>JTdmShC8PYQujRu+hb<r_V<uz<Exx4IFd6nY0<B<KrMq`gA25U^7tJlZeR^?Ivmh(0-|a}Ur%oQeYQXtHBpQRJZzD$-);=G)P3HZZHOvZeSY2fe>aGvp9%N*<B`SVCe2P>4$DMgEI*fDk|{<gBlJg#VLsIM@tg8OBTXKj(<~RRuKc>G$$IP4CUD=iZS1?V;LUYW*HWfSu%&B^R&uR>z-)f(VQ`HpH5y$xPXVe6>k@E?w*;Hz>u(MXK>8Ob-@KiXNmLRY)1eC>ny4yBg=>TdCrvz!6i{12hkZCmBDxp@pM3h2_bP(2ssNht9VrL-De2FF!zwB1&RP2npy*qYYGiQ3<QN-Zn|Sx--}0O368-oIW24L9p@aq53F)&wmK=G>tr?)<INi^QaPK;8$0uPUD^RdXm0(ZhdjqG2!{e61qvg!%$xyhoz5L!O{BMbKxG_c;txiwN{MFh}7_S9L4RG?_$dE2?UtD%diA@})UVI8L26ql@RYaS5-U_!|^5?n@8Ky|kaxw0<wqT#SLl~<T)<7h$Rk1Ytd6Ivd)mn%Wq6yfU=MP!h?Cm)-BuEM=(^fwE9&%YpiZg>7&rV_0J>H|^kaxhd9n@KmZ(iuI&+R`7X)JONTr)pWsZ<J_sgw`&0vCjR8X!Oo9D*1Q7FQlaKy-c)1v&8L2z_9mP?e7?%|Ay|wt|%cl$@uy|CiB;*2`CKBNTfEXyv}vqfHUgSTsVAWLleJR<m1<A>VRZ7^w6tp`MbKQg<`A{fL+4PeWqt;iG0(xSnS1<De`aq>&{VlmP4S?XlX>W3nsJUW6i<*tX=p4dconp8$e5sG1#1L&M-fiF-y5PBY-+8VrEu*i+Bh#B>tW`$R2`1o0tR*x7}DD9SY-kQJ-GY+<#|M;}0JnB#KgJ*Nfe37%hc803*y@Ob}Q&6%;=w_bm1kXV^C+V~|wr(6P6Q6(Mgd@?rCWxEWg4(4gG!r+zuAEJ!5H^T5xISSt24NV!SOW($*fzf2Xv>D~CZs(fO!i_yjS=)pNp&=;^fG2iqgp(a|i?z~ci_HUk)cFJJ5wBW5$MwboOJEo)R|Qyi6y(T_h4F|N!dbQJm^EX>N2S|`&b*52xMPLOehT}fS&s;E3uT8}N`IXmq<SRiI&7%A0?T0+#!AIg4|V=Ade*oiP%-r@6cem${0e3BtxBfoB!Ym=KI1TLYt9h(qhAoFH(8GCE1<~%7yeH~f?O;jh;q2T2A4q@oIntzu{fcFN%SY60XVzG0ZLhq(VtRGcMFOBZg;-U`zbW`N-NMrZ;pr?mRbkXrE?qe((<hfpbHYkPJoc0@#_CaN8%0r9PnTQhBts4I$ntpRToMKWrUyMPD}@jJNB_^d2L3~Mj<5OKg^H1>=eBx#cgp@L^&{nGUPIc8Vm-qgD9LVk6fsI{VZF{&*163zXk}pOVK(k?Bis{0nkx#mDJlH39uQl9>fAs>4ORyM^Ul)(7}lOXhty!_*N^JlO_JJzgz%TLGd>oK7yf+C>Mb?zE=5WFn{4QJY9X<l6_9biH-WAt`d-FGANvc_93f|_>Al*p5=69k*U7mGZ-IXa(NvfdrI$!Ua@Tj6&nOePJbhK=LF=3XieKDcS>&|5|P7KkKD?p5B<U5+$VGbH^{2H3*fM$yR?|4qy)tg5hr+4;<q|<y^EEb2iCwGzhRM6jV5{R%>!40#UpWWNCh*@>?`o7uN#C!19tp)WMaT_n-xLM2i4IkiCwJsVtOKm4SJIhYZX^LG&k5<0i*Vjr=!t0d_6Y^Z$}?&&d2D5F3>RaP6zxb6?yfn)#$fRfiAXQ0>7w~8xxa`q&nXyabjLOvRb?3^1EeUBin%kPL%iOd`1CS0*aO}OX5abw;45i*jKAM3<Am~)Hgl&)?Xvn?*>DpD_s4VqV#6oTATwP(4>t+nO=WLR>IUzxoDFhRrbH)HZKNstl_*jK;MvJuE|*oq$^tcj{Dde3|5S-hHt?Q3&~g#5<fF(po2<Y<n-|p+k`=3yZL_U|CzAmaPYXplpjkyf`CShCaF2<5(RXzrGYITDGv(|6Y}!qW6zF77_9nn%nIhelgw4K%vQxSMtJV|w`rv7Jcl6vS}Tz>xllr7tl9f6q4!KpTgLMytv+t!P6ai&JM(_)-Hs?@Xl$MHL_3|NDtZY%;4=Cu!s<3!oD<rrIjKrSuah)s>oLSVzT45G$813+;7sp*tYBzxyaSX}R^p<3$(us~cGSO4g%;@6jWmE)eaHh2be5Ieg(w9X*U|EGTD~Nw<+{?#15eRC7~In#9W(tOtSlt3zkab3(0iR6{ji&aGn<G0J!8Gt2#(gEX7C3)+(ez1vj5rqY_;j7M2lgH6asN%?99H2*2{e$Z3d#hg1ND@tE0#_(WjDS1GNk6jh@XX^`6+ie*}6%0IYn^+}Uae(D3d9aW~8leQF2s(8eJRki)gkGL0ZMLy_V1A#pHjVlXI3{ibYNX528a&oT!9*LO?f5nkj|fO)RaNi;(Dz@sL-_E|Ou5oUB?p7vp-_Wt{EB*iG3ZZZT4lIj)Cx+Q?be?llSK~-^FBa#_^xY)IFRpP2KYu;lMBp340b8{wbb2J~YgR6ZY3OZ$J!8UGYTbR+H^zO|LyOB&kQ*LQj9$2*L_6N0V<P)e5>`^l$2N7H=;qY-ELa$_3OH3GyDl-Q8`>~F1>5%He!K*WS`#*RK33`$hOABfOSW}!5m$YdAAtbu1vVs|))`6y_r<7HU9$^UF0CXFeY^O|jU^UY??y;n6X}IkN&-PP5O{DOoO^Ugh>iDuO)mh3CeR;LFVz^d1L^uxW44FLht5fk4Dt0CU_o?q1{M+Eqd_<~_WMY$J4FhI&ij)2(x#N;tz;K+eNVLtHY-r*}43iRal-<&tx(TS6H?aZBRs<w!2)f!o8Gq5rz~RZvz~8TR4F130POp#z@7oLlkmkk(plnu$M&N|V&?10Qvc6FFo=}L#1;xE*jDAb}6<im18-)55-NP$s?2b*sdofnpe9sDJ-Dur4EFm)}p0`pw?2dYkaf!kOdLlScakawwLeK5}UZlOw?b+V0vLyYomrEwqUSSJDNqoyrdn?2Jx=Hg84bR>{@2kCVAbLxe@j0)j;2D#%&|SF&RkJ0OosgETFvIw6nv?-%VgIi?T4{1SE@lyuO<b*Mcs@CSZN&s3nMr-fEr<5mUy3YC*O(@}PGbC!O=vd-Qegn|-pKz^SnCPruM~mfpaq3s#0yldjCy)dE4g)El9B;XYO#EJp5rH}W6nU=^Nyi1Xt&??g?Cu4hJn7v^Sz`uwY2lSV#*k&>!1---#SW-KeE7Qwyw=(J&dam`#cR0ITs*FL+U?qsD^+((q=j&wiN1WVvD)C5TtyyB-oiJcTT19o1>-@Ru$WCsjcbY0#R+}gEE{aroqPTH#zat4ph0MHzLZph#%nXQ#Ltdn5>8Ag+hgX&lwFCPLY?BH`F1>01oHyj(<tc07GciMV1?j4wc1?Qs|s=g1~%!!$#NlzMJej$g%JB6p-)9y%=Zfn&Sd+o@H3MF+#XSFsB$8O?4oz6#{<>U+No@j|S3s_6dGpIEE8{m8*i5D>(Sxnj0?>xP!yqR1o3O!^<#XikM2j)Kor?xf>&TpnAdk0u%Z|*CC75R4iswz>eRt_N6b2Q5JWbf?nEiVC9Qmlu!|7w<!HP^pa<U`$s0MO_*n$W`r{|u6Hcp&{pHESygji7mEaI>{lJ7RBe76a)?+&vBetEnr^jA1{B3(`9&7slzmYkpz*wO*3lg5y_B*~Jtn*5t=<68V*kyeU-B8~eEuIKhxdGIo}0r87-^%Io2iiK>_L_%7%b|<_=t4}t2;>ron)^^YLN3*6AO_z<Dyo`JWHi!DxI<Az8x^}@6$Me0sKhcsI}2=p(K{T8nT4?<19tssl%V`h5XO$_(65eKFl*p)@FQXQ7Nwb<RT0)piGI@-(riPMQVrR)mb3M)UymNKhvh-*VedzQ4VMS3<`KYNzReBAz^Fmxvj$>SR_LzGj(m-q8Yda4{r5sOY`#1B7cEAgP|Q@mAykoiJHL{4tV6k-h&T5D65bs{l^Eoq7xsVBR&yQv{?U;m5TKo<j<8zwe(<^6@ES{#!%ns6%mlcAb+J~)blb_1-oWzB7%-<WxMXl)gXF}FW!nW#>fz2H(ru2^+`F^qh&wu=qV?QfPRiFCl8$-xdnQwRmpvYrJ$;lYnoS|l&W9ixuj&nRK&H4G1olV3P4}QbaLDVQpHo1`L|aj4Gt8l+kB;f1^xV;5bA(6khoBx`*4o{#d_9FK`@oz!T#n9S>-th+gI4d3%Zx(N6TE>io1PRa4^xz5UNjeg<w2!yz|($2Cu;YGmX>1r>CeWPCk85F7ME$b8F?|CmrSXRpP5S4~rKjNyx{;8Zc|b)wZCuvn~L|>%7_2Fr!Nkxm*wt^g!!A^}8@>(*j4B`2SN5H?4lb|7;`vdHL(8D3qGWMq#idp;Tlu52>WQA$jD25zuFPu0TXRpMg(Hu+4h`78P5C<|52x+M`A$Dft>(fk=`W(KpIzFBd4Hh}J|y?Kw-5z8Co35s!1*RerH<BPoN!rd6KC`il~yfAaz}Xxd&r1xs*f(9a;CIjnVV0Z$GZ8aCRBmNmlF!O@x`7n0vZ-YHLV0*c(AR46XT2Da%S%(#T%LLW6oiXP6<I;`p@v`mPPV-jkx2|y4#TYS!3%3WA~BBTarAHe8Q0{EqBfy{~~m~L0L?LwN2xbb+eIbMSV9YLks7RcnxTX6*%-rN!Hoq}w5(`4v|H~Ke3<xUT8;tlSQKo)7$$|umQ3#I*J&k{KT7~|}zAbQDoRXCG7vty8ZhK5^mS7v!X>559Ha==#EM4(RHYdHxM34Vz#0YEdM5)x)FOSJK`4F6}wVg8d<4m(oUFV4Ry?qpg)e&Whmtyop~rr*XkPygnKiRI!h;290>Va^NN6>?zpcE9ydsWl(0ZQ#xg1@Cf!<3`sO#C+S`!D@R{w=n9Zl6W(SBaB`8L*x9LTI!nv#dySKSd?P?5Ps?CdQZnx-!V4CjP?rLPLYv=kW$_(kAx9+`k<00nW_PaGvex($Q=AjP~XB>y!nEj>YSF>)_fPHz(DFB&drN^^fY*Pj9d6I?yTXEa-5QA!m7k0D-jt<-1EVTh6j@o0{vOE^G)_@3Ckh&2Q)#BxTCLKSsQcMXWWIMQ@zFp;)1+9y+L^8XqLt$GX|y-`n=hv6MX|*cms<D0?Biq4==&M|6E#Wnu`||P*cez8eI3Ne=tt_U3y+KwRh*4)|RH;I^z_)pt^e%*a(J2bBi<EFoWoyc-^7#ddl?PVAlk#0^<$mwIz28zOfc6$s<@KQBDQ<bzav80Nx8vldq)&8{kJ$+RHIx?%L!F*VW?)i+Ms)MgJ3h|AleqxTsf^cxS~%WjoMpe3$J)C5K4VWxViPu`1&2?lE;=#`mk$9E`9!;*Q3!v@BGOQ;i=L{MR6rGr|5dMcTFk_U|51a;6%mU}^n-rH)A}Q!Zm}?g01iTDb{9h{rE<?IAwFe5zJ{uyTd`PZZHO%b?uQNBuap2Rc)G4{@7zbe8(N70`re)WLi~thO3DF4+RWSSD3<PiR@Zy#jSOg|7R59Bmr8hYMLRToz7#O|yA+Z_*zV%J?lktOSKc*-?`-m|E+Ywz@`*E|^aR6+sZR3Qdo)TmVeVo;6{xAi$@qlkV&!k|!qVn)mbQd=-+NtaS4W)yVzs$0nmq5Dym;{=OTWl;RQ(=gSD`9%PgzkC6QL7|+^$i&x6ttOALQN>k+*P=ZWY#8Ft@J}i_;98-y{D)yrDpc>%NXtHuWf3`1hcn6MKDr>XgbL+o+v7pgl?7hMYf2U+aQ-+MS(N24z!bok6t2Ib|^zSuiZZKrayn-L19#Hi|TKlX+4Q<Gvy05U7#ufnE9=47Px1$n-F}E0JG-$|Z+b1YR^RoH@{g)KoG!A#j=xn*%{&}Kp)c`iU){$gbU1m7;Cxd+22R*ssof<5lv<p}C$(^01z7$Zur*s$k=w!>UKqJ0v)xTEqPvddt22FEt=<=xEcY119wDjEz973%1&BB3^Qz-ur@%Pn!^oqO23#16hH_v`rS`HjYdxx-Zil^7@zwso8gEe?^QjW1$6JgCJ`@$nY4W7+v_7Vx?r?x-_>bbp1y3t5(L}6@^t@1_dnM|I$0`Q(8^J`hCm`>CaF?@lnYrdZsj;y(J(e9uf{4H+4#CSZ{KbM4~0aFX3fa5!W*&pop{2raIc`p#ZD;Y8=<Sf1N?jSSO;zNnW#7j+dQ}gcN9E9=o-KEr8X4vXT=Z`M=X$B`ApMajI2!e0^4$1HItBp9fPdVTi(E@eZkdo;*YBs4UWMZRkm+B{aeEJwTf?mm&Jonp?H^?-+ZS#Dh5;C_^DjkmxwdG|ClPMLiNb0KY9G2ozo(99`hn4#Tm15ZMG{e-_$Iv}GJ*U2$CFemf_GRLAY%(05r(NH}WRq(&I9qf^j7HNGHVD=@CQqaW)N{=`6d*Jn(r>^i><mT-c(k9nbbjCo@0#qibyOahw@HMF(Hq+W1vX&7ZW5@v4}h8p-Vhj$_o8;3J@dK?=v+#Y)-QCYe>6a2Wt`d=uzcR*&UDv=$ByLHZ^WRx6pDf`t4|B@8qkoQ%WI>5`DsDOl7-~XdO~C{Qr}?D&oM)g7t+jgPCq8gao(-BSspEN=a{#$O&Vpy6J*;Ed5t%y$&S$i5mZa?e{9JghW5D5Wojud2fJj5oW)n$2TZ*_`j$K&E$*FxSi=L)nH~lgl?!<{{ec!>kr<iXcBQ{vga@+4Q(+K|70EL5Y`KO<Nr|swWn1(EQG9SjaG)87*P)T2&=9?_ji`4kd=VGX*jm#aX7LEHf3;$2uYsZq-N9_6Zw7!Ctdd_)V2p2m%IWl^?hXA;(1FR^pgVTe|G02mtshN_aBc$H(MecDtv@(ynTPq6dg8xR=K2KFr9|<-gn-c8%_AJ_1GfYRg|u*Q#BDP++M*Dc%BWe8w^cZ|yaCepXD*p50B-i3hl`np2B%Wl1J$9I^)FdJdzDKt3rQF;ZOPJAh@1rE2{W;ag~M7mTmBGqG(RW%z-#2*>vx=U{Rmi9n7Ocqi~j<*j4jU&plPqL(<LUHrkLcYwvz_SVg!FLe&N7A^MfdJ|6i3l{pf-6DqBNHi~CM3t0rDiY>4ge^_9Z7$`_|Bet@$5D6IYg-O~T2GUDPoxkXZB01gz5d6AY<_ygOX>kvAaF}m+4zO5~pb@U=GJfH>#suE^?^;r>JH1wt)C}UK_kKpN!6EB<}EK7r-Xm8IGqG*jX2YPHa;);5IlL~dG8#0r(h*C48`b`T73RKdmzOVEN4_G5R`EZmK5<A9<XTJMB6RTSGFIFWOF<K8*$?mRyJl>6jP$@vnMdMX3P;OJ#yvRA)qIKVKGH}r#YSMba(*F#hQouVC8nt;$M9tx>qMnJ*S1L>JkAv%8xr2VezjzEqibuR0nx;A9skp4mSi}k{4*}A`Nf8n+t+p7wmWKkRatAlR{ERn>qg2J%i<kvR3G7*`dkk;QF$?+m+fcQ<2dIs}5KzFtOG7t4nh*Whzvel9tn$2PWsgl?#D7SGc>_i{xNW!zzQcvR%QM9gE9AwG<|%b5!@LLSc_guH=d!H3*Lq!ByYd59>em8E3U^`hhad}>!6~lP4C)6eLTe}Ys+nAR{adiE9o|)gRnX<ga@ag1+(`>}yGcxtRyU?l&Pb^Ga9C4F`j}?S<7$Zw{B!!}AA4+YEB%N&u#)Coo=$t@UHbD)pxR;jHNOA7wwY8dKk4CvMV!B8s8($uiSND=*J77CbOOqflQM2K0pe3qnxjPZCC3o>iZD{hoK3y;ci=D;|IMUDGe>j38np;_U-oBR_Y^ky!1D{WJes9eOr2+1J>B@1Sqmb~!fSz@${?21WD<w#Dvu>@4vtJXra?$%z*1DXL?W@U&3EgYP%@Xu7`X*4(b+S+&r1i`-q>mH&Od<zQZ?t%^jLhs)Y#q+(Nu|?`xQbXG`}8~aec|_XzyG-`D=o6QpIcSoi0{y_3EN#itW;aG4B@<EF$^h#OO3Pr!LTxg41d&?jKk>ezri-YPbc%j0hH85ocxgf-pv4Ytsdeg$;u*hTT1)@6Q4IsVSP+6lM8v(Uch^;^xuCHm()({z(}t>1yS8WAj{Mr+3`1&Xj|Ja`+Z57{Ne?cc5;9T(RC1x{>V;x2%qC^ryIz`>vx6jgf1-{zlGvuC<_C4#grxLM7^W4T!RnRqxUQ&daAcvzpgfH7}VJ)P5T*S$k7n0Ju`yI#S;ZEckM4!z~aJm+nwrmIrG!I69$2tVDgb*f>~wY6q?>kA$+-0Pk|4&i~@rcb#h5@A=0$$Mp1{3f<L02Ey!0!el`#7xLz$NcBVw1e?Wsfr=-1?Dj;vWbmzeXrsiA(6f#Kpo17dl&S&o3QS&GoHHQ!NSf0O{xSAr9d=}S%&6I}r)Y8k@jMgW8!L4~k5Lv3YUs*8Y}`oQvo$|-Ox-Ypm}R`Xes!d!jv8(eP8i%LG|KUrz$I-SQ}422#7Ew3<`!L8L{YpNJy!pf351atS$1hzOW?M6QYy{y`X@aC-K%!y;~Qu(EI0E5&1i1?8yL4szxb)@8#h9ETGgbV)!xXD<L5~O27w*<k*PW!YnltUBRB>J`gYPTwtln&S0f0{0<&^7gVK72vXo3L0IhCTzH?I?^$iY7sHUxTBvK)lr&x@Y)|Sf*0Yi3kGM-s!9OM_M(DGU(lBod!ru4s&lWZT{l&r}U7tNe&=?$+#dE$({U(ZJv!vX%@5HQ3%+6MsNVA+3fXv!tgH~fk8c8QbMSU6KEBz*&TFiAG+lU3jw<plPLltiFWZLrUsw8~%l*zk>b&UFU0>LWts($euR3MZ8hq)peCWZ(J&_`5m+lgEL*Zv9CD;gJ~IBnY*gH)p~b@=h){lW@J#C@x9yGS)a4l3^Ha5^>rnSD^4<R#9^r1$70JKCxShVOCRWOMnQ_W}`uEO<#m!$4L#i=PL=K!YDIBnG5t7G1oP2!W;uVf>&db|AdOUi91mADk)Y4&CYN1WM}xX;(m0eBJ8GcoW5c+{YKZ^c}2Nxi$1rZ*Qab@O<9!qP`6_x6}gMi&{~mNGMLhG=C4y+33#H?xI#K2NA?6WCs?mY5;>^Vl>hE7h`Q^)f%NxcMvRLDQJp`V6pw7ukYLGCveLrvC^%~@)W{=eeg=b9jxd+Vg#yne^!4FfC;`&=BbsPlSFn<ORf!OTFnE5S7S*CRbt999AU;&QB&fvj(Ynyn6NO4Wk-a_JjHX|ZcM$SFdKEC)7jjm2YOe_j11P<dF!E${lL*Id3k9D6TiDbXEzoMb+j_e*TOuLyz~|fZ&^}@5Sl^GzrVmh4@53LvblN)T71(7TyKgfshte34s9`mmuf4cif8D_r6+^Qy6Z|EW%=OgP3z0#LH8f-vW3Z&;92!K*2)WFSxD?S(N2Xds=I?PRC70Z>0qcsz#uV4kDw4JU#!|Jz3SN;!cl?cSn;9ImX=_6H34OCWceHPJyd+V{`v!f?^)7JT4{&^`0C$YAWK1^k+-m_*vX%n^1&odVVJLc{Slu-;9U^(Zyc3OPl>*Vgxtf~@q_nHv5ccV@fQ{vsHchEBe9z~t8p#T^7%hOJ5VoYWSB=neY^ewiS{TXuS=XO~yphu51sKp8DI>>=+$_NYxm)%O64z;iCU<b92IAZ!P~ol~?KjsPZZk{U{5+Qb@b;YtB3o+tk&d5_${xL(cHyAS;4D(Wo<4fEE~%4*k9vKVqA80Qn%zJW?lhD_#T%Ghi;CVJ$6XcKE*@R2NHS;>F$G?iO4qV-Ja1M~<TQU1a{4|E)gM+D%;?A-u~_ERYP0Zf$|danF@K)TS1IdsJq7O$Z`Zzru|h%}N_<o>CzX$w_+bM*`JGc@WTc&k>r=pI(4&#hjW$Br3OO95M`<Z<|IH~GZ;hd{hDBP2VL&u8fjcUw2KP3ztMVnn6@o))Rjm}+N`NhT@sf?ATr*!#g-LFp8ARdZDda~ZE`%tfPmN;jVu@CkT`$(BF3ejr*W3_MecT`M)n_vefjPqh?0iY1u(dA6$fGC#B6iSCS+@@bRajJ^6Y8H>46temLMI4QAUMxO0qfJm*)MFpzqzzCX!BEn0o4SVra<(D0HR~hzj1v88U|he;4r85&T8A2qZGcJ5W|oj62pld3rXsf5oj(2qwDQ!#W2att$m*bov^f6Ac3{2sL2es5btjXNil=@`goAdu$di9I?Vs?@pxw0o+%^KOo35AyrrfzHXu|vR$o(jl2_~TmU_s5vs@G2!Qh!Pj-*&)Y%4uJMmpuHJ}@gLgi^u8@T(q_QL0Q@0Oey@_*#31Y;3;V>_0F1p&)KVJP>n!+s!eJL(U6s!iY!3Pa8ZggLgv+2lQhr%^x1~NFQRXQ`KolEy23UoIsBSY6;&<Y9pY{rep<XMBF$csW5+N69UV)vD{#r)m5^M!%GtHED-S&6f6jg5j5E@#paLJ`?(Wgp-Mex(&+YX!vI-r#1KWY4kDFYfeICQ*ytegwcDNH(+-&ik{93=gZt2)^-PXR8dKP7Z;B=;eIGn_C-fCSGqyVII=&9ZQ}9u-kVqczH+{&=`OMXtx~f3F5tUvN&Muo~BJqiZ{7|DDFaM!g;xof4^49-dG><nNYT7C+@fUI){Df+f&F7&ACx<s0Bvcjocr~}Pt0`ZYvNYEss$*I{V$!Aza~>a++Q8ukiTnOQALSSqk6{au6a5&_1%zPG3IoIg56fNUVgZ=)#bSYj;ZE4H*K3#WLv>pkh7Rl%>2MMr!~VcUQI!$DWh&U(Q{>&xBH%>ukca8cTCc+y9rCQ&d$#>6S~=-_`BS%MR~?KalK;DA!1X;;$J71-mqUjCX8=WVA`-tgo!DSBRzp)>4`WYss!Ic;Z9n8doHev{R5ylJl$lBjy76Z$8lWjEJOu?fpRfhI%eHfHXzM;WEMY@w6<_pHfTj}c!5r+T0bj}o`!ED7LI0$L8^e@~B_%7p1*i3iL{&XdE%wfz2DmI@RaI1n{vpk#x(80k22~^6mnGD;1M9wX7OvC~Ph7vEtayoysQ-fc^OemTWN?lxT43I+6?L8oxM>8j$Q2aOlCD*C4LE;^R2Y<C5LN~@BO=-;#6Oz+py6i-(kf_0^f*Odg!Z9Zq+Vn^I(GqZCm~Z()GzFsHi`P+Drt70aq~VYZ*oc*1cTtAMy!#jjCw2yEy5l=30%2yR;w1I;7Gs65TdX;00g5KeU0UWJVI`1!DJ`tiyF+VJ=5!Ph3MG3j9hk!ot{8a$=3j|>GDHU7SLdDu455&Ofa~V@)ZBnDzI^mGszZkXy@V&1M2QWPP~r}DH!2Bne^x|<{4l=ajq&>AuGs;#jc=7S!a5SVaf7AN_sj24uuhLdlw4B-KH?)QMz;p2xfYcInL=~0&IgK8pk7<(XKj_gEkdgoE}tp0v#8yDRp^zRWVEiQT*d(uI~lyu3;pmDM=AXDe{D2sTTjML1GyBe7I)-4rqgwK5!aKQ}Sz?mE}xaQ*uYJt+`K_#=x>uRm};JU(kP^EHWN6mB{VFf(A`ka-VDFs{#)5wCR#g;CJ>eOhiN@vxK)AF`07<^$mawPD9wG70Fde(o}>Cd(H)dV4U8~Y{b{OCZ1=g4sjjQX&bDf&rk%Q1{ARoOD3<`?hF4JR`@+XOAj2A4AKouS8tS1dwcWld_2!HeN4H#J|J?cdbx&q%{(tNKtL?o8B>BoHKA8Ez8WkAP7v9hb*nWg{K%R?IlM-~vJ;;_rk$iFaBb7C06~C6%_*_Zfdo^S80|h4UCuesnaK?HO#GC<7t-Ww1%52nes8zhfj#E$9>ZfLydoVoq~%Atr3Zgt$76p6I&wx2s@CX$sAkye2CG1)Ttwl}II*OUQ!J-RBEe*GcJa_^aDtlQs3e_AOE#bYnHwNbu&0s*3Ud*;d^@1Ro}sNbKEUrm%6X3H1C~E&)_~|)3LB=9WJ<T76g^M!kq~-&PvrQg27ua}JU2sM*nwxq!gitMj8`mm0kzHs+560c`+^Nvz&GEk9jq~pvH{7OqEC+aVH7FQW%c;v&v;jUVF60LOeE3B>q~aY@iugIjeSJ@4UaXXsry;AzCa<~0*pdcgeONepY5B$D<7o=G_fsHJGECcT23Z4Jh|`Zwdg(71;+zg&2-A<cYWY81$K_bIbjA@nW~=b49gykZH|ae;SD$D{xHciBBW&1`Zs_pe#C2{RY4Oi3HI;TFW+&<r5^Qy)RU(HBp$ucH##q*%q!<qG05ORQnTTEp?>ZBISPeA__(Vb^JP8yGlEGU?}Q*DS;IQHQF`+;o-@~~AxY5>x%64dlt6U=FC@m#O;n+<g5E@Ni6?s73v4dv559M7;!LZ6Gjw@mgD<lkY{G<zY-tj&N1!;Rd(w_)c<o*NWA<HAg+pqan~Oex$O>zXbj}rPbO~?+_^7C84V5GVnOa5S#>~tKBxFZ##Z7-fNC-AvFTl;Yz7_;DMe{o+f<rQjj@h~w5!2$7ICtPI>Qzg!Neb-sp=OX?gnCNhQ1U6>O1)VDfGLRf%HPM-zaBM;a1}}2u{j4rK*|S*oti?FLry-D39JRjCd^ckrmU{`^d~|_6Bb`IFJa#!W`sgH<xU@+FYz$CR%p{T?_0DAZ@B0P0;D?tOh!3^>?-rmJ>{zzz7Q(`LM%OxU>3}Vm4|~#1vzn&nY?vCN7|XQU-PL=V(p4|9RV}cp5ZqqhnI}-NnQY_73|?vE_dBG*MkGgJ1-o-juB)aI|K}F=?Wvkrp*(-Go9^`Q`$Yr4_4Q;vm|#@MS|!tO*PuUWKpOX0NP%l*%jJz+6BLSdVx{sS(6)K+W6A2-b$+k2pU)FSTcR+I0&F;ZqNh4hMW!J_l;#&#qtL_xPi+UR-nUM4UL$+^RXdF0<{)+8ir}NJhNyxhlpNE$U?i^JtZRr^0sog$W<6%+{y7%@7bX)XN3bRU~G)wj>E8=wkkpBY2o}LZj&@F)fF=CGR`8i;o#9<YztqJhSuHzIwSGqQ9hP8Iio$&_nkbi(gyoE@<yNLkgrcNhasfXkHKTDLO_OtBYqXINC?^wz#nTntk0WQxFfQv37?;bA1NU4-hsPZ1B3TB@h{^XF#zz2*U11!I5ZI|;~c>N;`#PtigNDQFq)*mCVL%^Qh0~AOwvv9$(G_+IT`WGbGoc%H?*FqGqAln-ezET?r_BMTvT*Q?j$n`c8&IR0-!jo0abT-duvF`+#*M>939_g1ewz*E6!Pm?}@|*n_^7=rl~7}_!7}+t$|A%TfR<7j7Pf<drT5s$+9SpG7QIpaDMf%=VrW$%m44%vGl<aV>&+mO}V5+q>G|Ef%)USH3Q~Vdw6%*b7QU+C8e${8%*?u8UPC+D_Li7_VO0~w@!BHgCzxkzE4cxZqg+jjd!3_2qJz6xOu0qSl)<7P1Q-XM;@~Vh0)czqwX`GVVJF&_rd#OVUBI3_h+qe8}YivzVh0a;)X5zcQF$sGmG9&wU@?0mLcw1!re!Xc*2P786{R`Wzf_XA&K`<_v&*Y2r^v-j6Go41p7uW8ia#Ko7BNVctcFFIAG;%gFHQ5aR;PdpRUMJBd3iQ^M*p;K;5~2`)Y7kI6k}LNwI8&JZflb8Nx15jKb-X!R<}Upb?Cqv)f@Ovnk4kU;87oG>xhkNt!os)7^fK4bOHQ)qtm*h|Dx_Mi!?jqWkK1Folk?r+UNg8+p!vwbYMhHapB&!pKmL(;q&rmMkK>X!P%ni#=>9x3GH4&SoY$a^^jzoLh_ARlLLj^0+lejQ(8kQS3hAwspNZ;3L5Mi6@}xO0UsD1kc1h!q_G+%P-MW@p8R~oyOR{&;x6H0+v`41gYEG!_kuPHqmp>UovXSw)2HuBjGH_S@9?W(|dH~vN1oUnU0+IsEU5}`<h!F5a4oLNvYkTn8->C;Utdo%v@d<>m@CK=rr38g6`b-)S$oWgShK{DTXA$=kG44mz40r&GK8z14O)#H`=vbh7VizJ;u$!YXuzR_&?)yO6&$7A9^*_6HC0rCFIy881wuTsE+q$xI@z=ln;;0DsHNttfEtOQL<0uAh#!4UOtZiAh{XKSds-J3oJ5t_;z<`fJ<((TTAxwH{w?(f^8L;GgdWC2rHi*@~#uKIBS`pKH%e?NGlOK#x=@{x&|ufgp80>E#b^rCHWT_BYSOdyv$#K+HwPjumFGo03v1?pOFE496Wfg+%7l&O+>6{l56K-RNLh6b(8z~jCYi3`5o>7gFzxr%WnUh%Cg^~u59h~!p)wG1oz-o`3e1t&HNqkF#q#x=46A(`Ro?u{1xberc%c#apSlkIvPCmK7t2d{x};Jpz@jl5~b=mkF1;rPqOOR(C|UfI?;h<&|ir>5!RV&hWlfjouGy<G%^m%MVL^ybQ$Oi65IRX7Iiz2$JcTiXdHJ1(7@{=#GN5QZo%2_TuKJSc3tuEnDPs?#=t3wl1U<m;=@b06J?xL=pZ$^5QMq8Ewo%H&3-P~0y}LMlzihqMQz&)mZjBauZ42>*EcElugXj!Puio*L!_Bw+>OrfmWn@1$*48mB|$&x4_O+rKHW6@Q5V%rw-hYt7LbF6_9~5YPl)7Ztyi|BeD!ry48DD4yjwAg`cpC+2_U(Ciz7xMjTTmf5Cw1=sA}*Cd4SM<(}aSD(?br*cOGvQ>?)B35pMwQh`|>(2|7So9$GzHa30dp1g=t+I*yvsQU}4uj4W-(=-!6;Zwl(Y$a}Z6+EALaOgw;&GaBiUgnF$fj`?jW<bGji4SmXb4&wc>l<OXz1i?I~rt1XeH7w5=v1-rdIlckJwd(4w$Ox;kpvgXVw-<Yu0<dr_ABI4i*h$uEkNsm7)Mkh#<eX9c9nnC&?DzoN!99S4_I5;GfKkw7ig8tK(?N%8$=*qW@(c(<<KH-LV;E0*YZMFGv1vK}q(P5^(UUUj^k4yxzwTKZdsgIa>B=|*6CPy?0KMcHYVD1XS;nsRhP|NDiNCG>Q5neOQx@SR(^CNQP`OTf#>gDWu<j?0zcjAEf<Q4co&FE>0TAP&)+YDeT!T+`?F*Bh(N`D1?@lB{r!jMFqF}%(5bltV;Tk(z0(8MFy(;}?({rRVE$B@RR_>FRAF03M4+WZrt)NYc*ge+2t=v~N3NM;=K7J#FaJaHlS8LNDjWu=@|D@n7ZMTaruZI@@QD70F>A-)1J{>i!?&S=|7JdpqP@*%{hM*(LJsy4@wgNA`+dM$7Coge&*0r^{+*LF__*=%bT;|NxHHQd*F;=5gp6_b=T$OHhfyp7E^L2nI2dR7rNjpbBvlb(HhGRRXAs6&p%)j8R(iI|J9nEC^Y8pE%!4k;c$1hCf*enh7<O?hfU2XzU{2X*RYi1pax!ix;Zco+M^*nqo00+T^Q4R%0VWXM8;3B%Ak{;NdPJZyptX#LJTH&??b50gdVHpXli+`Y*jc7n+V#8)h(k(UzfW&ACzDPlZnYn#zp|9aOsn6?**i^ftjJ`O-<o}KbR_mEiOPD;uRElmWJ8e9ZI`m%*z>V*+qjzHixp~?qmIUW*!*l>43MwXC%Z4;FvZ&nrCz2;h1q-&&k)SlWh-Q+FKlncg@mh$qWXNjI->1)4%s4eGSgBAb*s!sKFlMNZJLek$_ETVvEy~%MO)?txt%n2ghqXSUO?<AKX|SV4au$i!2AJSK_%@0wfehZ;&Dp>~I)~&PqbvO*scS+y>CKd4Q*v5$Dd!pd=!+GC1Tv+Er%r!}^ytWyBlD@5rzr0!4!+uEotp7VVyoi^(IjRJ-Cyj|D6USimDAEObjmqrY+A7?hXVg~(79#!$fI7P{*Mc{>>p=V_s>0N!P{y<ab{5{ju<2pR11<E3|@CX7`9BH`7#rTxIHdM-wXuHeK$OP+wb|*8w8;S3DZChE0m>wP+gAwf{`0hSl3lb9N@SJQ~)pqWAew|1t4v<cd&e1Y78f<j<|+p#GzZ9UJYSX>agcIOd9DjS$vRl-{5~TAdsg}H8m8;-!O8PlS?RES6=I0Zq?HCVM0~?tgdhO)cfaPz}%22?pZZc!!w4y%+o8BvcjJ%xSu#>2^1faO82=Txh3gRM8#6<i;^<2cUBQxaMm>Z0w`EZ<UC^}ol`CS3U7AwVJTFt18Ypw4wJM3Drc;J-PCc-VVW=ejxS=RvnA!>wB&uV<oJ3&F(8rZ@#f&@Ny@HO!8R&Mp|2ggvHqWRAu-H)1t{1bh47GIHYWk?V$yp4trkSwA;Jj-IsZyxcB;G%2t1FF!WEOCU<nyJwQ!C=5h?>N6Il_;m@^Bu!B^s%{kuB7psLma3D3m^P6h71I;5#h$#NxJ5e0TEv*JP~*iv}3_{8BEw|g_&GiHLaEB1dxOH_QDS#}9y=xAu&g4-*#?3Kl|TSn=_8A?oVwm;gBZ$);<I-apt=tQ>L+JmHpkEkwEEDO|yoj?qQs7byreru?=f1aqgKyzRO@xc|qiK!>s=$Q+&gok%Ll^|6G28uf_uk=;<5t9-yqRu|LKm}wx;UMdhPs_56jBD{sjKcP|-7~yYmZp7x9br!xj13E%)Myjtd=0|x+lOkD+}-^$jMAvgqcnUR@A+gLQZJOiAf!z7M%HyfjquG`m^>hI=Fgg)*iNv%Fq)Hi;u=+Y{4VaelRU<(aFS+*02<hR#EV8XF|~EkE8o7yETK4f^5}n$vt^D=(BoYDUBs|%pkKe^zR5mS>8R$OA_KU1Y_A=n1OSP5p8%Mi_|nns2D6f1T6QT)(UXw^`ZB9pee}#0?ZkW8&yzn>dsdYs=rFB%x$HZ8bwia7`Fvnwxv8ZtujNU^;Tlun+xF@evz^$fP@v4abc2?mNf9}BL(HNWrw$ASOjnQ_o6v55g(us?P~4i8*oc!zOxxfVnEPim;$LGLvPd{A@in4@faumTh_S%~x@Tx5Y9ql6#{VzSzqwYx;^t9=KXnh73_1Ad3w{A+=y{O3OW4!V?*=Io-R(XyCQ3v)LGE)k*?42I#&#xL2;ltW{WH1Q$1$|n6|aAmIhqN(4k;RAy0nDdg^irbSQ@bNb45xRs~CRmjgQk8UpRF|K>vz|5VkJa0zQrb2`mfbuF2_th{71Wem9IEa>VCFSH6+ilJVwscN}Sl*Z)%#vO~VpzNxWN?I!@_&6;Hn3P7aS=s%XrYCp@=jn-N&I>F<t`uXPO$azk@1@&01P0mb$p?{nTk%BN#JFgg_At<*r^0@qV(IZ-^k)w_l@%{YXq@6{8yGY_GIcko3<GyR@NcdK`A394YgvM>D-~f-gG-LdU_&CX5o&Lh;k!f%*CkhZycUEsX%a*6xE2+xqIvN_F>;u+Tj$E=V@P)t#J!y*qYgAXcBu_F?DAz5l$*W4??4d3@LB9@c<p?U*3T8AOrI!&A;U<Crvz$XgC}iot#gIC(y7j~_rCVmND!FB@UJwb_{bTShHKT%XB%I(vflo`Ub{jDXHQ_12L6|GJg^6P9<}e&x{OEte2%+gGfBEOUDnYEm1+<?u#)<6a!IFwDMtpGE-uoD~C({60g!xc>7JzV}12<iwKMUF>W_{rvW6TW%TJ=aQJpgN{+MKH@vb(Uqy#>Isc8uybq?X@i1myP|W)zG;(lY}yDe!7-TTpLwE4#ZlEx#m*P=cGl|No``Py)#Utpc|KQo{LD`omeFwD74%`J()4|6`@n`i$?@(nu|R7-w|*;+*t7e3Dihq3A+gI=dTOq0^MB{I~2<BGHFk=D8FVAl&CpxR0CsPE@qS!Gm_7Od6(%PMT(|brME*qe8$ab5f<^=LAlojI`_Z`_a4%4TUI^gj|GGQ5h<{Mb>E4E^lwp04yUP{5iS3212|>(<KVuQ<qiRemLLT2&;S8^iAkADD9GsUQAnqoN*nEuXQ^VnC`BT2M#g^2@Rou2~9vlcEG$nZ_AFi)87*QJCL9;p@BoGyQ`|Iy3)9A`bZnl5YlO%?#p+?5uT0v9%qB%&jl4ExEs|}vVEs}Z?^=$p6?ttQN~?WSpIc0l83){Q45Q9fA5$kaQv<fT;oeDBJ0P|eaI~`aYl|9dafnpI;G`@5k9Ek79Rvve2X<-u2B<DQvZH0$fZ@$&Jc8AeC^;iEBdc*@Lt2`7VaZqs*D$j8eOCj<&a1u?n-wEg8w1*Is68?Ry@D|TI6$>Fgi4c231egJOIN2M~8k~VLDbsM8w3wc&LwcB7|NYQb)VHv|Kk=l?4k_Aen=dSPLPNB9V4Nno%GTiBBZ<B@bbIA0vg#jCzE`>>sr6y+Ums<VakAkQsrQ#AcELWy8pP&#gZfhl(xILuZH_Jz*bi5s!7}_qGe9j0>$@*0>t?K?DbfQUwT&Tk6e*g5b@EnkVYs(uT$cf+HXzCMugvV{j+9jY%UD;*GQpAPy=H3~&%;p4vp0CTSU($Y+112x1kXlIhc2IoHkUp1LI3cwpR1W#LP0+>M9Rg%A~W=X*?aN#nNLpxRTp2vPdeAI=bUh$Rt_g5Sqzv>|C9Kv6(|@5b8zwOau~!VDN|m%7(oikTgyaa(H$T^d9{M6|^Q#J!(OyId}pdpVtoL;_=g%?1*JV8E57hTgSI5B*WPCgMs&F%&(xt1E0Qubb&9tJh~;PaCf*o{B3AT~~Qmbz9sCCzn}RCJmDZw?UMLRB<zxNX8_)7!%z`%tXf^%1ES#%iu(%jZ#ls`~jck>&13Voc?q46)c_Y&Z8du+8RwIDQ}P6mg8cgcdzQK`4}D?(Mtz&e=~;k>AFy58c}|E1Y_-DSsnH*e-95HaZMB+n!<$#(gO#?G-fKQ3PgcK%?%}<X!NiK>xf4XqDI2rfn~S^FpUOtFXqDIO<Bh}93Lr!aWGEiaz~7c*EI2rmrqzZQ<N8jzO+ng{)gFz&4*vFfA;x&_l6=urI_(|NeCm&xTJJ5?emgi%!uzNSATi$p+lVxKXj+F5xVz6=UQ;aeVBBGtcGzqWMLQ?PUtDDb3QoD8C6DQx60n;TBukcmc7|fS}jaGczBQwfyrU=*dzRmQo>W#cjw1=!mGCUn9FXrhRY_W4h*4{^DQnE`R4n~-?O3cH+<76p3(ny*dJ-r$THSRM)(q97N{{UcC^vs!C<7nfAm#3FQ_pVm>8RVLWF-p8F`oWUd(4QPh)*h+J{{wKil=IjF!IkcwaxP9TWVXoozq18u=t`jmADrj7`5S*r>jz9*?Gwd#K~_yv0&p;KdT&32c6ACouf|n+g%W$*U2kKdF1sB{t0Aa5z-f;0x7`(1t=Gck8;3_dE_68txFwtGP68-7Lo*@9Vjq3^l(cbrq(@79NVjnVILgWMqc=%cXv}#yjdr^nVsg{*jY8fpAt`N|fxB$Ohxz&qT?f{Nw8(10Y5*fLj`kJT|)2XgO^qi?l;S1V}@0;7~vW2HAtsgigH_q0<Om#`tww3OOY@?UQiM8Y#3@Qu&^(^yj|^5u~hd>8#XWef#9B^KJF75C(jST;{VSAcQg+7}we^ur2P(1shG1Q?PAUTB~gdr^CIDVhI%8)pM%PMb(w8Kix|xK*CAfiAsP<z)4)}Uiu~g((v3;Q?vw1U)^KCwmNAij!m&Jt(zj2)!ZzX7DhT<j860C&bwf_YfJJ!h;gm0FIl8F%|9_P=7?`<)a~X96$76nOm4(gorwu0ELhq(k>Ae5{4l)N1*0sQS1`@duxF7j*1ZpPAB<bN7!1NFMRqNp0y^&9NAc)Q1|R?_NCazm5DI|_4PQV8;t1gOrCE`qiFiE}_!tfZKwL~oCj5WQ2k`?_hgBoP#SY~0H0J?P*5^`D;%2#bqG+wtsW_K`^kC6>c(|SrgmipoWVo5(>Rb$K5_Q=<Gy*JgnS;xmyLc+@t)P$_#mF6&_#M;nVm2Bq(`^=ILRCo|V7ey@_7zNHi!rpy^h)wE{3zoDN5Yi&FV6;R@I9FHr33Rg=VMq*BRfhLgRF-&G?;j@jICW#s~=V6^;Uu!2qdkPj~&+Ol;^9EFijbpV|4Kx1$FeV4|_|>3Z3~fxm%OUmNj;9_sE}na$X7Dv#;gFdQy`t(baB7Q*4ZCe2%v&7Qdr@k7*bR48<K`nz5!tMv@!U?y8}_m(CaUuF5*Sv))swd(_uLc_X&SB0!3YeLh!!@1fBT!@9fazh9*ftCZB4x)yACFQSw8yFAi9COWK}IX=xM$G&g@0Ei1EjUKgiNa@pFE$^M+kCa7rGk;LjD>Bb-?JvKV>RM};<iD$BWO$G6sv1%{4F^jsQ$y6m4{E3VpYaH42e%7i?+UF<L%1T&rzuLLip=#I!;L?kws2-?PiG{QHeOM?A%+yocr~Q%x=5dktKn;|&p#K>u`BR5_O|goxFfw&N#N>p(Ni-8Kdk#vu`s8(10qTyGZAu>OX*b80gWyJfs*k>6gN$p2oowUDv(K}*+X$HHhl40ke81-i-GI3rY((Tav1J+aUPt8+t5Up={flxoObC8gL&Ak?t=D$|J23%I2|j4Ga@c5OjOk^K^vt{|LKrM2y6XZ^gDEG;e=Dl_Z}tw^pDY>lrPE%tk7eHeB_;t*l2xH<3E=bzWqs&H4-Uq=g$~rbvxtN>ThS2o<(XFCs8^`9fd^TyQMK^wR*Ia_av`Uk5soAja1I3U)}Txln*5&vy?0{DgC!~`kU^gq(mZ|($=5P{*044{Xq&O+Du}nPpAK8l=WeJe-HVr+DRmn{3JRha~a>#uWu<*A}1EQI^lfJp}V`6($y?7vl?-Vv~wb#I)%|rXr-BaDdn5*<|M0GmH4~!_)ejnGa?}oYqR&L%jl4-PO86+G@Dg^oIrOkLRn*Uu}j$<)%c*pzgcGvT?A5b(GdwV>6fF?sbpCMdtAX~pi9)Pn7?xDQ6E6F?CyyrXeg)pQX5>QQ_7jS-HOW*R-e4KTdZA-(bnd3i<|cZb?NePH?h}R{!<6B=xFO^+d*RaoZDAZ`B0#qMB%U#qi_$3D`{-b&$viOp<?2}C3UXl+wS$ShTRE_FCQzqOtY$_C{Uis`DzaAjhbb29Rvpxw?_*L>*9a+k}CYxd;DwmXxU(xcr6>AS7mxfN535k3-xxS*H=}Q*0gR5%@#D6s^V5T2Oi87Rd@S)Y`K_b^LT<-j~*k2(Wsf*`(w#mNcs7=s_KyYJdRey<qpOw9up5819bshmOx!<dJOz91s?HIOrgQ%Ryp6l^t;4KQ4PWLb~`;@&;@l>F&5x~2^<dd6uhT-^o<V#VV-QpbX8&QXM+A*U;?f2sN`6RsQ~~400g5z02mw`Nd)3xG#HD+G?JSS^a03`iH<}{<CTC&i02@l!59ggQGgL3Ab`OJ0RXuTpp`@G6Dt@$31y<{@Ba^S(f!Fg(Q9~%w2%8hyLz1mZ=`Zq0+PD>zY2$B$21&~HkCSmCT;dj@aZTF#uG$wKaE<ir=WS|86E}Ge54c1wN(lYE0B~Y|6$Lwx7AXO&XD0cSv}}iv~Fy?&@}DHft9$TW(n9vx@CRSMi%kDSAf%2a;hliA&6V>*;mDfg*NB|cZ!t2?`#K408IeVyk0yxzBfhRAr({9W}&1oxuBu3>R{EQ&@y#O@~+vV+8_pD;=`NeXv<F>tnyF_MOgGYD^Vo><ya|+^OK(^IXkNs+(q6WrIBerfcaQ9F%>Tuv5=jGPxWYZu}|`PX+$^vYla*DgAz2?XJVrQjc6Ehjk+dt;_|*aKEV`$>YldQlK>hk=2a952V>V)fMpG#vm_Gkw$#%ZnzErank+FdK-}C+nTWDNARZQUomnX1MJdn&7Jh2PwWc%)CgYT%%h2#6DG{pC57d=s%G+xzanq}!2Ay!|X^p3l3Gpd~2kVE09K53XT2(J2nN`YR!d!omrl6F{=Z8f{_=GMno+d)0L@oJmEI$cW^sXvqZ)yF6S7o9;SpKP+kWqP11FOYLuQsT!70j82iHyVe&T|t}Ip7J4iaeZ$`PlMxsOM&R!968L;z{dkUOVnRH&1s`I=`-ee0_S^UBR`PDLJwy5~~^}IMF1y`x_b#3ZN>!-x#!p!SydlFMF8h$iugS1xpJAK%7)6f7MN0Krw1Z(0$eve<fyDMZ527XRMh*fTNQYug}yKSBkm>fcCi+7o={HQocmqqVCkt@e*$2kW7#&hFIT_8(e)W;As~>v*m%5u<;OhZc<=swdM@{nrlOprFA(`Zm{~8W0LaMg2Dc@Fy1>(#mX`-HW3K!bCWQpI3uY3<W#$U_ji^Xw2LiGr3?V~3T!%YBw=3P4O9#CUKmp}8K{qcqkRtIh_uMd0)ViryW-OafGYPwEewG$LyTfU`2cj?Ip!<lNZyGIq;*tA{eajjMTRrkI7Xi0<X{0bPARWJuqp<GUMON~mC9?q78(a2rd#Vkj~wWD8)Mr6MkFsn*UkwQM|Xk`SM(?UaP`l5f4}M8z?+qpKa62P`0%;Hi?=^AKcx1rZZ=zcZ?q&}-oXaAHE{=G&7;^MA+-l8(#B=IX!2q%e-Q?sW|q?Ac(=qL>-P2Ia|T~cR4T6*lpqTRW2i8f5{F`)Cx*N}!N&wJP4nU<^2rb;XwKk)1oavDAvP_?8}jd;2BZ9`?~(b&yzg9~I9He(U*ur418JkbTZoin0CVu%g|L$M&uXJ?p;j6nm5CH*H~I?OY0wi9e2>AuKjxtGreD7~WfnCW)J~sCW{y-f`t$N#Bp%Hc9Rdgov#c2nh|zbj@BQ~hB&DdI>p1^u+C6WDDlaxIGd6;jpltnR%OGn^AC#LSlOg_B{bvLx0Swv#=;V_4TV`pqS~le$=_iTtU3H^Mq2?lPFRXN8nkn*fRg2n)46zF|rs+0fT{fEH)8s$D`!SX$8W0ha%Q?atnq4es@+R{hhLW1OgBoHGH1TTMg5YB~Xp>oZWM^aM!~sp(kG5fbiZmliqaX}WuS8m+53`z2P78u15Mu&xvDDG{B*Qp{isgsYrNRCI*Ja9Ol|de+D~h7Wq5w7V82JTWT)J8-sVA9gQil~U0B@yW5>aJk@WRhb)x8P%CaD&G``e@>_wKkwbrek1u&VJ6b;TNim)1})Q^<v7Ovn?!1$wZ6XG|vO$<q~oP?u+|Nd(Vmx^S*rNgd%z1Fc0#>;l<x>J=2z5%?JhDYYa4QHMoO>DZM%-ZVEr1|~G=C-J`%rlXdKOb^lk%eLngJoy7wzy_uxx*4FnKqEBARAp;B|LPUj-cLAR#47RE$!zF_c+@mM&R(mf-W4_GiN1I!wkc|igsy`jU~T+>!Bn1cyG(g@q{v0p5qzGUtYeR=vt7RVpIn!5&E`B(7>{fd8nhBnn|ago`S#Orvi&q6NgFK>VHhQGCnH@T#lNONV?#~C#XcW8VmZ>;acENdVF{OJFN!_L|K+4iWNP9}1CxS5=?wTA{P19ykuT9}sE<WQ)PCQ8hJ6Xx^PBFYdht!-MuL>*xq}oQ2fv+A2n6wi;3ZN52*J4kt@F&xk+@q$Wn5);X%3zF%q40o6Z+_ZUG6O^NIk^=&zL3?etYI%=LYzAbu3(G5=&bgTuOaVG!T5}VNZ%UMS&SlStHPv^v*c!oD)l@5Hns`@NO0crC8J!)suzsT{tl(_UOPSTh$$TJVP1XGZ$oZJ>w>U6vlL*r8~{Xpsm|TU{&-e(^ve59K_IJk|tycgkN!>!5M{jhasddJ`5aC9q~fc^|<c-0pccE6c_~T&{x%U2L+&Ll!DdVwmy)BTeA$Te-q3jNW8G*OiT3<AilHHR^H!haBY?lbS~?sXqb1<gG*43bPGnec9NW!eszk#-!U-8`eE6-FqQ-MJ-ay$lA(8-g4LwO4q=Uge3GLhAx9lQ<bxu{A+1W!iNuRjSj82{D9?8t(75mPiRThfVcX5zmtZqH!r)!v9S(LWAFn6W16|d>K&7gh=o;Y-DGTSuz@%cYGQ(tThWD^`YYsWD=~LLnRG=swrhQ<_iWz#`_F5^HEett!rT`JjPgmcV8Rn?Q=RKr4F(#IpW=yvn>?H(U6OSTdP7Z$EN)bvx08A^GrN(}8C^syLDg5r4>>;W?t8Bo>e!6LrY>S*CVtI?hc}N*CgG#;^GKaO}vpxHdO3O7jk0tQE*e&le)r452vTa0?Sjf_l-gK~P9Z1gdjRA4$(}tF@fw@$GR$>fYuO0p8?v6TjsGFT-Y@JlW#wJeFW`}v4>TSMy+IYx)fntRN2HwaD+Zz6RX;YZmpCFv1*vXY_B!e8@7j=0po2y6rmTeeYDX0RMnnQeAMyK`FQ2Bsg($xn=N>Z5fm>W6c!elF-MgGmss}!VAR5kJlekGAl4LH1%3_WlW_Zjg7BYEsd%#$)uT!upCf*K}=!(Y*!jU9<_i;V-(Yzy<gBVXP3Yt0z34>f%tZbon23)!6wz;QJN%)p<%&SqtVaPDZ@k)-qeC}B;y#kI9ZwNX%aY=d=D4kKAdNd7sLlpt8o<=r$?b=*HS0LajzZTQ6{0m4uo$jN11X(Y5@5nyZv1zDyccNkaPkxG<%p}Pc4tih@FIjPiaE44DbeBhkGLLFwyPrmfVD3d#AB_zW*@HUvv|C$ckUst&MBwTG$1rY@ptRt%6Ul4z<`@mPtTg~@OQ#TzLd(>zW?3N&$r}no=X>(mU-RWB_K744xTLfAC<(o@FsI*NX7-B&Xj?|-sFk`^yjS*6aFZn)YpJGYoQ$vJH%eeYz!Zu#R!>poho+t|z&^2L!<1}m1M2JOpO+UFJX+l{w)PSNcws2kbo@wCns`DW%DBpARZ~O}epGltD#2=92i3kh!Xf_nvM9v{}gMz)d^s=6}sF~yW4yK98SjD6z3rIxUc0f;dDHsQJS;~}3I_)}8G=8n0%9|%p*Ftk(lg9&^IG?4hhQXTnEI*%{A>ivv<`0+t5fQy3)P`Ir6fIQnn#>f<Hd11N{SaG>l%zi8;@UcswG2dv{cD>ZveCN^8;AfGE$bU2k)1?v$s$g@a_~CCl&|at-j2OJk`4H%JM>`OlnhOXnL4NQvl=@<!86P-f#PhQI9v~i$h=|D((Xf_=7C+S$?e7j#jyEe!c08-vH4QA0mlMS@rcQiS8fp$;h!OJ3Jl2$)ef{hWBCR=xk$|-5Lmz{e(?c72D0xqM@i_Q;R(9}n00~*aT^M`m?72Boo1BzQR3P=^wCjHzaE7MW*AN~kE1Wg@+c9;<=B)Rxke1F4fptx0Z;YF*2^&SZkZdn*Rws@Mi_XC>qkVxFbwuIw1cNCC#KkJi8c8)(t`oxRPya;U8F%nK5@pDVH-JJWw#mfsV#4n1Kya@8>&aMy#Iz>I`ww0D!O{<2?V?%A!hhJE!24>a`h(LG!ZOXZw^ObEt9cRp4II|gXmA+7p)p_5;3X-Id59+c)c7aRkKkuo7w=C$0ly0m<acg8VJF=G;OpIRyZizhXY4@F}J?m)U;6L35<=JAAzH_U*hPyyV<wVL|;e}THNR7brKK>%{e{_O2OfXQF#`p4u=pV%xiQ(7KK;%W2*u%4W`RUb2Nw{wUc^WDTv3>ZtC<I7-Bwp_h_~aFBgczGGa;GQ8vvDu{qauQzgT|PQn!550cgGnpKC9hQv4-fkovGkYk@q)1}evt|_GLPtYmWc5<6Tb9`zLJJ~Q&4Z^P~1GY--DK+0QCuXC-h!~Z)RO*?ne1i(XuQ?Tcn02MS4uT+u!53(>`&K9J)aXm0(<CE%cASfL+6sdbQMhf=LYIYWa9v+|df{<PmrjXcsp;IN{e*>0akbGNfZdoDn1`00547~Zg0cSV8f4hbjy`5+<lP+hM=4WB1_)-fRqb6m%B)+)iReLPR?)04SULug(C1$T&7kfv?naA9fv&A$a5MhX(ONzuLJX~wMMsYX-nN8YLm?pCkwiHI(20GoPGb8$sO`FLg2>M-Q{jb5f4M9WEbEHNcJ(A@YD51@oV0%RV2rNH8CTSeX`UQK7oOyFs%bzY_*u^m)-2INI`XP4@b8qL_c%1=OMtL1figEKF)zXKvkGIYs(KKiW}5yjV(reoBs7eb8vU)5o_P&-_Gc6rCgW^A^GJC;ECgGoHZn*C{SBKg=iyHRsl*D*I#}_NZhok1W!z{lk69T~P+*PN7{Na7=8+BKPicWt2{Bi-_dw5!t>X{>5NSTEK}<nkxl8xWEgwRIU3XK&@jn7#ME5J4q?kQk^fWc*irH%+klx0qZT!g&QZ!?+o;y!^u#YY!xRqg5x69X&;yWiPKiu<*paurKwY)DD0x}BrDDoV@U*yI~x;*21Yg7Np!_q7IIzC943N(9BL{9u#gD3bswHL<Y?v4ZL!gWCi-FEKO2&kD+PJ{L`am0?p@voK2;UiR5IOar=aO_%EGgrBG6J`t7e_WxLN^VwFS}tUumh{&<Z7Qx_Lv4-I+7FHD{c<=dM@?L+W?~2h@cF@HUQ5PRkK1U7U5PgS2<Z`!>lHH<Y%KrBw^`q2Y--S6gy(4(l5v7f>Lt<FSPL`ni3CZkIo^OQG_))ghF0Hmt<9vLLRhP?eW1xwt34t|NMI*#5!QT;o+;_poHXV-dl@uk5|&8fwy2aU%gEl7pJVfVvlmqY|5&#ct*y^G6v!OwNx!rIy1us%4xZ+VCO*{-WGaAISSJCHy0sJA8-uMboxsU7dF&q|YZ&gq_KW{TYdenl?u||juYlZCW=Ps+v16`-fSPs<YWNJd_JlLq9Xrqcq9YYI=1TA_Xs7YAta6MQWXn}TuF-WNcD?hI;lq?tQ1>pB`+xA6jG1I*Gw<XgGlZrqNq8k4QeC8>kqpEu(Olp!8$_t*uqMSKafQ*u@o8eujEBIu@+(AKm|sIS09nr3gMmL&vo0Agv10aK(W-t%>#eG)NnPN-&6ijcc>{y!Yjs11C+ZhKMRd&LG=f7Ohd4oqQmGW<a6UqzEZiT=J+qCIx4uu-sP=+ISD-#|ddm8!;tld<KIBvsjUd_DoHX;RbO-{xm#9htwcV;7Ohl-Da(Kuo6J$vpXaa$_n*2_I=#A-y<}7~#MMqLbpnH5*3Xr^G>IAd*%-u+%i(Tb}m;WmKWpHt{J-dWJaPhuiFGjRwwyPm|GNwSltvXX+Z9SyR4>*EZ8>gx_&WA<6O{>U|9k2Wp>6oYxaJzK{Y9IPr&1G*VAvE*rg?h$QuRhzfo%fs-SGVA+mQgXjKMYfiJOT-qm@`&o49Pv%GjB%2sIh^p)c9$`<A7bZJ>TIIOb@p-{nS&=r2iL=^cwwc*LgZ?DX`N~&w~n}eAE;-VFRVZKFv1K7`*yFC(swt?bntee5;_&Axsu_+%|Ru2#4m7R!rmpgn%0ikxrD32tZUY8A|sPnCxK>!V&Sg?ixS~Z-7n#!ruadX#T}WlDlu-^xjR+-r(*zb|?o}LzWJIoYcib2Na1XA|Z9zVqCN$pCBkDq|)po!y79zl6he4zLrY7Qs}J+8FWG?TLK7i{93}Q_in(k!nJkfksj~d{sw^KVq;hNg|K2d+@JLEQJHLY$F@JkC*XN3P#D4oxKN%mudKvLpe?Q2ZylJW2-{Zi!64^Bn1nm^o-5=)THrry!_XNrsYcLib2?RXQB|gxJrNAhntyjq8QUEZF0issO%a1jt^{8e<TE(-55BZM1sV>Qw$f7F?ktG*cji5}cCQoi+yKnLTEw2Kc4DJtDQ?ZWQ9uKW{aToLi+bnB$h0p7BwTk{X)mL$I*c{AU4rYq*R<x$rwL=MA0~XW@l2zP^)}ijySYld6Q4Nre8^dfU&LdlfRC_y80_cs9|px@&g&fh&oe2Cgif<GVnZ^AHIK>)kc9qI*?r44DPgIWueGJ<Pbi6g5H#AvPEbx>*eLx4j!nef@Dr^&SXWM;7omr`P=7V${07-d3>jSjSvS5G540d2V75gm_%|13je7xjExcg7CYV%mCO&8aSYLFk%eAWK-jN47(RjgSyIb3(>Y5~}7BUS6VIjQP+eB@KVi44~B2zuJt!V_>%Z300@1$rCgBpJlu~jNkczRvu7Cz0>S`*FVi(Fx${d9wnXM<;I03==-;!IoC&8Lpshh>Vup44F$X3wf-7@<UR)#JyeS>&^!>Ay#)Jy<U!@T)|67`!lOJq7r`G2wmis0lhL1P~tka+p;_USrkW$=VMa@)V`q5!0FvcDKwWm)<U&E1YIy3f|!;sKAN`H0^f*57<2<Sgdt5uYE`=B@)m<!Ta2q9t;$3VAjl-rrOGIGh^P$eW+3E)Ct6tjUh%$g_KniQuK>)>FG6jmVYI0r6Be0b}dDjuFDQmtcP|XN4ui+v^mFgd#^k3$m3e^VU7v_b^>0`w05oB=?G|OQ_!N|eo?@sW~t&TOC_-^wg16#(~`6Q34veN>g&N;)sOwsW9@J*NFXU;vqGjze-wO@$3nEgkG(Hy2ZI+VfXZB$81fflp{mcL`j*c{YA=CAzMSy#5xA%tjc>VJlp}~Pky&TK*;033&J~E7f>Jn2P!+z4UKOG~Q9E;xfNRvlKuewTHlD$N02%N-Q{0WE!uxc~O@AYdFbHYrxu#z2IkGX-@fF8@J+Sqv+hhl~W!@7v%AK`pR{j}Dxqua}(hKLOQLZoH{)?)Dq3_X-3&0A_PSt8`wB1J}sDTg|tT&N!<UwIKda;Rh8++gORA-Cp-P%@f3u+jEcL{58W3H@A;Vh9lL1}e@(>kiXnwonfEb=SBc>m4AHxAXzh&h!PzS*PKxT{AGk;W8tPEbCW-INIjTRUI{-aQE;ordpfg~`(qBTUm7_KY(_n|W3^WaBmo;%x^#PxNj&TWeO+TQEo(5hb-!G(T3D?9Q8v;02#|z4hIZ72-O#GG5j!*jpPLmm9E{Bq}<C%Y@}>_F}NpE%#EMfR!3j!4oju5!6)LI=&o1VU$#z-l&&&38Pi7L_4r&oKITE>dh*d66ufv7GzO+k#lL;my3C%ShGSgioo6sC-WsSC=Y9)SRqOao@)jM<Pr=3{FFOK3>>s<E}=@@x)t4po7dW1e_4l=6D81X)|@TUPHX{DShp>E;`dWD8=PzJDVGK03QJeUrsumQx2u-PcrFTo5S29I$>>E)RXQLk^!wsgC@#&0Nr=$2kf`{fSXVpjYy(}@uz`Mnhzr;`5SN~qL0py|?Z22teG{1F2V8(lTfA?@XU8#9hQS{z3V$6|psrS4QTj!89lIkWN>k&Ydf3;V&M8nn<7Qgj=SPd02DDn0COYO`rDz%v&v<<-iwdYi-#2hp!@Ja1M-!&F%p6AsZL~1D2|gI6JE*UIRXlWN?f|wG?wEar-Aq-<+}*(z;U@|dF+r+CCl_xA<6{*6{9iz}Ahq6#<v=Y+(f4YrI>v*&P<VnRiK~%{Z9?pv8pTNZaRzG;oC0X9%FbT~fW$G_c^M#l&&gCu#w>NJW<qNpuN+CEr_D#xbOxO8-M=cb?jm7wqSqI8Jg|>cbN`oUyzwKIb5Tjc7!omjJ`A}XR+K(}mh<x*x}V_ZkE3(AQAToY<MYhX&#5T8@(K$@sFWN!9SbTGOUK{R_VfRDxv^GNLH_T#CB)R{lQGnYN(O`F=clgH&InA}8N$T@S|QTULNc3Xh`J8*99A~~oTR<ET#H4Wmh3GCTCuk=o=WE!{W?w$+M6M1CcUVVFtOm}dk7y)!*pqg1$6u<8Wue-Rz%JWjaif{QdHtA3ZM9LwAf(l*xL2YLLj~uvdHWf7NJh;C|P+;7;^!ogPC;qU%Zj!0bF$+GO45WkQsq8uDom%hX?>=C<O3R-Y`ptJQ7dQh{!hl?uo><r>GQ`za=}KdyUW8<T>~JVR946|CXN@{|FYYRG1rfv{fd7HWqCiG59U@qCujTuTNa2&nEdTB`0x|ljA<{$!>~Hxgm2G!wLNWvZAAp=~Ym}oWO+LV54$FI?YS89$=4-W8wY?t>d*VjZm2UYA9!|fi~KTb)z*@Tt|ha<!P!t(aw;u&v0}5&^6d}OlPuhkT7$d-NCNszs-srWuBIPfVuX=phu@>qx8UWwa)+rr8jzXa!52{;4YBc0`%xGmP<I*qvLv0obklqqZ53LyL`ofK3&YNNcCJ7KR2keJjCsZCZ!>4vz-S0>`gIg2;*GGC`m$$B9Gd~M-KB=9HPnrgBTrVUDT<$AyqllQ`GET)A3DaR!;%UH~S)jxLnepaR74IyO2?w?I3yA#7awTMOb8IZp*W9!N<HEk8wymtz&uwjh2hlEOq@Wt@LK_PHtX(KPRob?)c)i0>LU227UwsQ{6$wH|>#nB9f;HJDb~{Do7f!b`r%R565X^&HpZnZ13MN;ky?#R9(hZR+M0#oM%$Pe2kl8sTM%)1YA_pR?Bav=Kyx_OvL<eJGgM0U6VCpc(%Aup>+?SY_eid^dvamM5J)?KX8rBy;<<6?;=`gDP)Y^@OturiR?4c+*Vc7+pD$S1wN<~T_neQE36wD%TlsyT?R}*W`@NC&-uGCzZJp*X=(fP6)V*3WdsH^l5*T>mcf9YU{{6e_?c!O%5n{be2>e?&|{P%jp+BQ8}9E%3g}i7`e65Q-);7Rj#k$0dJ%JGs0Zf7o-Av(A=9BI`JCOEQDBgj{g4LURg=L6h%vHXh~)uKit-S*IMN4BqrpiS5zVV&#E;LGLtS4)!D;S25*12^g&<9^_DSph5I-yqL4j!w$6dpXC(?S(cb`AyGgMM!3C^}ny3Ntr?q9Dh<=h(3GmiLrV~vpH0LVyD{H>Kz8h~QS#fF3N6$>6s1%ww|2)BD1-{X^``U#QWmU_(MUrr33^rde5E0FvhlyR%el7+_08nK(}hJWosY9tZ13op2{sx(M?3QVov?BO<EJlg8OqT8KPzG!fkhTGcukP5K!<Zf|lTmB)3AHUZ=x@_jEY3F~ooU#B@cC(!C+>;e*3D7|zD3Q!7GygpxHt5j>JGfy5j*y_FPW2s(K(M%aFheVN^vWw2&y*w)>1UIOuSt4)g`-zB!y32q(s^%e6CN+GM|*gN9VQdts-JHtP|VW2x+sdyhq)w;Gnvw5!4x(|zjt6yR|vQTCI+pKWTh!c8+xg=y1td|s7kCO=)z0gR7pAv^(d4Yz1C0p9n?{2=sB*90BMGXtunt8qCO^N9>MYkYitN03$F9${ASt_v|=ZY|DbdPOl@rY*v-N2T?&RD$r9l8?02;VZtFEk4_X`)I!NPlefv@q+Er0tho#}^g~cTfI@jM$XNA~>v|9W8!~*wEg=jJblr`$PSSyaD5C$MlG6J*{WIXCnweBmU?aJVAkXd``%M}17+GTo(r0cdHVKCyL5D_xnu;gs9-Gt-S+yyI&LYNe17=UaHbUY##h;y8TZgu89_NzUZS)9C)Yd9pW{wF04Xw@|Gj@kJ9ug4p|3s6qX7}^Xn7vzfi1yGTpRuzmu|8VKdO?%u4M0Lc4qB`aP13t|3<&o)Z*{Sr|8tC%W*2t;50$x#cn>~e(EWRsmSa@!J=_X+6V8j~80w;4QLDmkwQ*=Hi^fUd*Je1qWu@#2~uvTnP{rL&M_%g%%w8b$~L##~yO<o6ES1|Jp>{Zyc`Jv}C_fUPHJTT<=W}!kp4e0tr)~4WZpuy(1Xo);$_(FFyWI?ZJ#eG}Tr=+dwlb$@AUx3figWyH-x$wZo_CK_*Q+&i#a?K$KdWT&-Bj>9kt3f}xC<=kV_m}I@#mh9CfO%;jTfM=So7;u-9sdR8K>}S<4swAsQys2%WGK4^251cAEo5-8-7!}zpdbHVl;dnf1h(HKTK{p9dXbj9K469*5Ls9^+v2nvg!>Z1eN>=$zxdWgN13fQtQ+Js@sx9j9@zCu&!Gf0GFft;4)wRZwkFW6l$QmPAYFbR7n%`EJXuVUM)MZK{OICwg+1P|`r;x-V*bZ4c(utv$bgVw-rO8QzwGZMoFZao_(0AA+i>Df0q2&?uug>_m_H!YFC2OTXv|2cR|Ic?OGARc_|6BE{-p%rf@@S(${J92bf{E9pn|C82-ju)VXFuWXZ;G#krD^eNe+7n_12N4-H)>JayIl3@Th0#<=v92g8_AY2l?w#MnQC?&edfq;jd5j{gasU6v#5Ro*4QLehWvXKfVUvj1_aB?@4+xH1sw^0ah^)Q%K!0fV%P*-1I&J`|q{eQgL-;>9QV-yv&u;BNln60#h+qMC8ZNuh_0&t5Fl;KLKt~=})-5CR&2FZ4|z%aW1Q*jn))c)&D3Z(mEiH74{jkX8AIqEE=xNlP^Z66Es`0{5B64VV$m;LC3{6g{A0lPOZjXG4^ULd|g-Cf!l1}a}#*QrVW9u7&Xt~n|3Y;@>;8xO}5AULf@pl6|*AFhucGan9gyEn7wV*bZl4I#eDhK`dw_!I0=6dDI!lh2r3T)?4^*eapu62E6S=JDl;RdFSJIQOML}(+QoIe4fH81%wgHvL>K7?vFsv@9tg!nQf064!PT*kx)bm5>`MSf1DzW~5ns7$XGLE|v}4S;(8h*fV$*4F8kLN9D;w({fDO(u5gHIr7gA>u{Yx(Bmw|z%xa(F2hn_6HX+OXEeRv&X^5GxsS^7as%)#Mu)CUmO)X!{KR_<`73zlh8^+SB7-#+=X!5nh=!mXxdkW|o*HBH2_lrS*x44bhuV?#0IJLe^n78S3ozBZ;cj&L--i-fl2=3Rb^=f}#@a-&n2zp>&0&t^b_4!bZx$gOrSL>GG=e}En41+p~Kb&G+rI7jqK%;*EY_haCLRV<YV<shec%$Hh`sPOKTI)@9)ALy11mNAC;PYgPTnXj)10Iim>alYQf7w}>E{j_sv!(Q}DQg6NxjVpksuM7wXLJH4z%PkV0u{N{eLinCbAuP3(Hup@$2NZyw@dw-KC+h*@`%b0;(wPTz1oc!dV47RAN@^WYv_~*lmAX(0ki;NeLIZ@c6aebsP}5S90quu|(Lww)X}o++`%ZN#Hbkcgq1y_x3I3sYf801$m{nx%FP~(;_5ij6rknn98<?d@M@u6_XU%H!mz7ZuwN!v8zEpp$!x!=(dcwctdjD>H)57paz6sIzwUzq}nim*A{CJLS@HSu4E-d3@n=s3e(1^09|IjxKP1@SJV!3Na=q+RAk;EmOEcYdoOo{g14htOZ-3468ZAHbk$KGbd4n2Y{)q6kpXO$1vl!@o7gpn$}0tzcIR#_A+UZ`wFc!2MTiZ`Q30C=2Y{E5UCQm8n<4c}YnC}qvq>;Er5saf>DP!Z*x?O0wg$IjOg#sT|mRVs}{4iV#|zP^<bCsW;@GQG@zZ3kC5GRihQ3C_&*)tzn-SqixUxMGcJv>Drs%kIl%5fCsKmf2VNvX!rfKBd!E{R_aPx7K9S0%UsvnrYbA>ZDR0>%wTI)`H&9HWvrEkey49QH>+-rMGR~zrWYp>E&4zmg7YXaw8UH&{9ZGNmb=ub=rdD)>Pz7EDl(y%luE^W7OmOCSuOI<j74E306-3ss}B^qtM8Gc)5D7l?@CyD?zyN<D4ySm(rD^p>^|`L}L2)n>LdZhJJO-=JfJt>KFef0>>XA99x(>5}&VBe*KTox}*(vdMM`4HMl%0t>S<#jDjxhY~>YVjzd8lLiI+3D>@&kCIS}P4wP9@_Q*-EPeO{;mC(ne-x9wBBZKJ~eaW0%7DaNN@&c_6#<&4eiHI!b1Ta-%Lw-p0#YtY#uuSfM)@UJCu|E1Z0AdYm2JF9ga{3-#DO%=sFp3MuzB-jGsqi*O5?G`V@47J>glZPe#i?lFy`scgPPjpWT2Q#x6jHy(;E8cr-34DCSp3#0z^moyer(VO-a!WAv*%1ddrE*BO3cFn3Kb;A|20C0g}`$jNyHGqd3~7KO^Bh7FN$sFejQf3OydhZ>8pi3AL*-T1#76g4kC<8EG%D0tA-sQMqV=w?g~;>r`c^!)ynr#f-Hd|;--?9e+A|A77k{BE1~8X)Ar;RYjrC!WJ1jkkp6J_@P$cXS7<uNthYoh+h>-&*<LX3Fe|^F0gNvJr&}jry%PbQFMiHjbSz1%<PQ-i6%-6QVQw=+zQ5e6Ic_AX!{r=8ntyur$*(<ngkDTeJ)(U)`@<4a07WE@cuiPu!sIlLlcq2Zt6)+ugI!V8DjP4;-ig}6jwLn?Faa#Grzk^hvd)fCY9Ww>8dT$=k|`&0RI3Iuu(*tzuLCa<T88cgaKKH<{5Nu7zXLrj$Pz5uu~6ekkz1v4O)Oy*(1^C9q>JMf_mFzK&4-eNJ2#r9YJRK|N>^KAHi#t}arU=*Klq1XOM&|b&E_d{Sx;(DiqY&9Ns`yim^Yq(FOd69SGBnq6?tu_G{vA=xSs?UVs@2vUi1?zDHwLH#GpAeAVYHAZj*v;7%_?x2M<)RVgdo4Bq;J4ig^kPnr8dDxUCul20^1Mkz~Ui%7~tZ$OfTtHA7j7qH6FL2o5bN>2Fe^5Q!?h1@yJnjE(Ub-ld2bRLb3P&p%SaG^;p3UHDEZngrXVRtA>l1Qvr$U<<EjcC>OxW0eHGTj6uqEaQC&>Ob!Lh}|2PH2Qw)r}H?s>Lqd1PXbtVow_m`#RL~Qv!<tfWl>EwF&G|0A3fvl4x7BE4&TJZV)JmYYa%dM<8$0g)b-y;&Z~KFyh`=mQ46$?-_h!a`HT>Q=YgB;ZGVZ}cXVJO9CW56@`yE6nqzU#U!ux%GyOYtl`g!JT_6|~<dRZ)vw;Nk-AxTlc7`)Gy~lHIQh=wm7yyCFuJGm(x%Fvs=vr^7ID#d*vj5-sA;pBr)Q{JbQy#^fB!*FtxZ;S%H#a_S%b6EtkVk$MV-M$!n~!C}VT0uL#%y8|Nt+B9ppXCLyE0jlOx@W9gW{o!p#rjV6$sW`=N6viWm?Z{{XDA<(GK8c{Z=Z>7@<GTFl6^Sf4Q;F0c16;kr4A|Fr(DNYwyRhB9iM!*}+w7-L?XIR`sdlqf*w3CVz>yC$tZ~OtN=WoAI81EfU&rsJ@u!6p9rZ1s5P|2Of%Ga(sm5Ae_SNY-`gUvEPcl%bqwX<`O<D{a!wyV-0>KD*=%%zb9|q*r9B@?fEnliU{b@9#I^ATq=X#I*b=ih^~wyp|y~z_JXjkU+u&5er60WwXiKC{$>v78LGX_#+o&iGYZlAYg?Ac!e4Jkx*453{yuZMLH6<G67w=s#e}$jK($t)W&#>0CKQJ$SqMv!v6sPX1W@h=x(QMn=WHT`>HBmrCx)i|3oD6wk7!|~@n+LFFy)w~g@Tken^%GWP&ut>n<K0MZ8|tIqpTolfWEY|p;In3h-mU`e+cXzBUPrL-FK>2*An}Y1%?^yVOQ9?_cKCKJ%$pLna=c79m?u?u?;>3{u$K(g0etSmFIyIt1=b(RGVI#fN)(CT2^%fm%e>rZ@^{Cka^E>R+H57bKp|!yBTds5}FGb(Q(OFt0Mm7*j1d{E!2?a%h%)<>>KEgy#1KO7tKIyP-`#3r;ZJq?^m&!N})hkJ{kntJk$o(0eae#28qXBB|C$29QL%xP$~q42NLQIKx^H2=nIRQv2WggA*m4_&X9`B4KlRi?|Vg7?lHO|*V{dhi&Sc9$i^o~&af#pEP%}f*{_tRsB$|5qLqWN!e+gUY1Jp>(%cxJbhwyKQdGH8LtdhXDqva=))`ZHu?Rus=h9HqA~-;;l74zjrQcDYpG<vQf`aHWA0YUusYwP@SK&@}<hMo93o2Z?$_H^ziTJSfs#la!umla50FnJtu4xhbslkDaO2cYI+%tkb>RzhTq}~Re1;2TK-ZsHmc;=5PMjm;w-R%urRzq$>oAfOv=WZuQBS75oo_P;8x}c8j*|2svIYjWLej#~zd7SZv1)<cP!`y&Sesz}}4CL~q-V-KKx7N^{qH$==pN=3j^bTMJVoxEs?7|ElTD$4DksQ|HWzrjl82~*;-!*JtY!Iq9S$hLr8a;7+ZR?ueQ(UT@&dq2_;r5wS%_K%kfZ6CRrq<b$Rb*Y`tk}-F=7B5}%8oTIZ(hgRwygMUn#i^RtY(iQyOr&?Fa6XSxj<KOIuK42CjtSUkubz=cXt}5noJ=bFvCJGrW||Tch=M6C<f;w4t{f$x&TP_ZJYS;63y#FKBIum^$)PU>R5$aNy{V`8t#>pjYWN@ndreAbELKC=f!;rvC`TRN)VFbXzaO9PIt!EKt36r7J%lpyO!$S-QDJ~Z`pa&oU+bXeYarngI}5Le65IXNcqEGFrf3D%h24bsA;84+cG=Y!;X{D3W!yZwT^1I$vfU_XulU`mkp!t5v)g~Ly*+rpI9wrgCB#vo7ltt*TarT@3J~9uHji_=RBw$7I&rgKV;O|tp?MXu6ol-qHGcTJZc4P#u*w`H*SR?T}jEY8Omm-J0G*k>Fr+P>%hvOy@_m1ljj>}Cm&pHpsAti3SP9^8gZDZ{=rM7{{|QrTy(L9Shpp`3;kbmQgtfGU7|?p)ccXkz_v48YR;O^EI_}S-wmyzi#biy(k5O@(On_054PU~jZN{=T_ZX}LJK|yESSAXsC^42Hsz^R<JZ&FgX88earJNd<pw4SFDR27SiaVA)JcximceWi#E}>Ek~#cDDHv_b4WBZK-yM>klSJvNrjb-p*0pw;9zhn#f@jeJ84k40g{Eqbfg-aFG^Uq35K#uiMLK4K(oBZtb28FZ%IuMBL-!{!d{LVUPN?LFb}1!T+6Jf?K5zhydq6=fVXB)s1+eCBub<7<AOd@kh$NaP8$G$zn{MZ(x@MqVMMr+c#^*#5@W;Y(0KwR(y1Qq^^L@?ijXp_t`rA(A@kTnqdp!Mcb}4y~baf?5W%WE(RVZ6<6Z<Vxih4&`3D5zl>S<#$Pgmr~k7P<<3#g5$DF)%Vwk`p@Izu^Oc?bGw9tS9+52ZlM^0f=(?$*MyD0GS7sJYfOYGEOGHP31%T8~kaG|8XWw5<V>gy-~#S~VHrm^E!30YWi*KPbTQzNs&Aw<F}HBQhdwSCmjKO5=Mrup*VpRNHGcKZ7diXcQ<`g*m`YMCShMs!#n!8ficeaAn8Na1ift_B&6G70<J=zh02ac7^E)!wc3a=#J8F)e+6;i&6b1&`tD7XmWldRJ9ngw8a?8B5VOrNfnBi;;1-D2Wt<Grj_A{(_-OruxOqkZt*PUQo`sygJ|Q)UN7d7O|tSC_@ec(a|TvhGt^25^;lEmql0hQ1ThP1=LCzbaF<tE0*W38Ly(z}K%dM_K}yf$v^X@UPz|AAZd34mC_D)wKw5Y!E%rf9N`nEb)NJgaW@*O5oJnU-k_clcUa!mir6H6&@-m548iQ>&JrD@}cG1VVRwKZYm(#SSBgmaP4+O7$4sQjp{E^0?2JVLf0=aa0`R=+pk`eAy;tzG-o=R$5MmV1EMoI8@?T)yVc>heNm%<H;sJSbzYpR&pWq(}RJ9b0$#1vkkX(+vp22+P-Z3^L9z|!ti2w-L4?q%cij1&xls1yE8Rg?!iNowFcXOM6vHp7h32Gqwl#Wc^3(L#L-8M;pFzCN%JZTY}=KB+u+oJeHOFvMxI7|T$xyxM2+V&Z;L4nEyi71It@MkWR*vaBW|ji*rYd@>LI#G9?d5`;N*Is`LZD(uawe)qd$9;Y+_`36Bk{|A+`P>1wAu5Xu~p<e6glQIN|EbawNqP>kbP3Dn=8=V7x09-64ftmH&_*SV3kSK$>13@x4E@j^%<H<@tVfXS)ZmnIXAu8x%T*O-xAGnr3*vdYt;e$Z&UbKV3A@O^oY#+D0Nl6&3ibssnb%#JF1V5!1HfR~xaYGElM!(!9c%TJ)&2MB#DX!GOs^5MBpP3lG^mXRczy)MSn!ZOJ^&91=nd5Z)f7nEo9WaZLeS@0|@pLJOi$j?PZfnm0J5tu_n~8QM8SIF&+`oO2@VBSzs;X20w_&&`*00tUtAi3*J;Pg0ARFSy1lZcs`xWW3#9rgXeiO~x5hrreT&O$QuY}oW>Q05alCRux8jLT1VLeZ*2+49ZOB7_DWrc1)KBcJ_vcKo7PUKI(LQV=>(^9!N<;2#XYB?gzL1NQyR{YI>2~n!qf-83n*xxY}Fi<t>G!GHiizlTd4$SV%sL3o%9Ko5i=A4}r&U~Dm#^f-?vGFYYo;)*A{w88!6zn6}2~$`zEm4Y*58h|SS|>GxfWXX^tDbJeTL>}I9Zc5#!CJNW#Tn^4Vsx16=n((bgo+obwI$?serT6kzv!0Z(Cxs{-iN$P5$lG$Qck>jUKF^3vok8+QMG9^FZduwc{yY3vS09|CtNrSHd<<cHQv-oDBvmOW|8Rp8v-}6JnG(T*rCu7YyJXBsZUJU<8~@_`3J|$-WXBAkl=-;&N%XS55F{+1{&)66p<m8$>;u0G+onR&KXGovRa*B$qN(8sXyPzZsi1{(DvhjPtv92hu}idd*+f{X+o7_V*d(L5-n=a7%0^}xabi=B=LNUtO3F-C%d?+T6vFuGvH9#`2K+}W3|~n*)nG|FwYC&nPP>}^Y78f9(#Cin=*Tp?(4r9>ctkbE`g1V>H{?qk&-c9rd!jPpgQP-K3@Tbl}uypA}&T<r{VqG)sZ}Qph!v(OMGjEpIis>D!BUJz$}qN5%Q6hO85wL7XL1Vd#vG6d8SE}ksb8SQN1z(p8kUo8t=F=Co-YxgkdFDSGe@5lo3+b#l0Ff2d+y9bxMz2SxLYat=O!lcaYBF?-ox_b2&<wZWH*Uz37YYX;~i4y<DY55XZ)7{5>mA{y<|jTQ8b@?Wwlcery7U46F#MD{R1ACyG{IJdG<y#AC27ei7m*4Oc3K?rgQ_ja&!gt{f|YS9bO>BO^=;;}Le5RF{wod2Ll-zGt`vG&#jG5knqwaK6vac;TGA{5jzGK%EE1XxDektD9#RU4&KssyKEbl^Nzf5_4-9n1OxHr1(z^>xv&Xlv1_aT)d(0f#4}YXs8oY;iuk6A$OafuG}RO0tnBNkGxUw68>*bldz4qy$|=tSFRnjd(vtbh$b8}$SFo{bmg{+?#mvW7@CeZFM!;w`ssula<*9e5|RdvbfQN(Axni+W}Y>@x>gJsyFIeb&51>qn31+Ar3U3;SXYk!K$9<o{exQ$EW3`_0Hh*JcnU7sc-Mby2+kgmWq0Y~qDZ{P#MNUznhKi1;^wc@6rN#PZX`a^HW22`a>cL3;H%;ECX|*mCEJ>@rEa0pfP+Co^crn;6s!qtxO$3@_`ki5jZ7S**IN^)N*f91IJZEv&AG&UNp6`LZ_9Rpa1QaIaHO<cCCGgjSIN)|sD|VM^i=?L$%Hs>Ot`5~@PPx_)nw4}Sh}vS{4tnYR#ZgDrPsO9n1O$A5heu0-Kf}xrU1{&_w#J4RyV)-#vpbMM$0=6MXc;O@HVcUAp3jjsTj^SGiUOC7>7<wYF{$t;`BONRu{!|g-B}{OvrR_)l2lXx1lo*H1Cx{N~)Y^IihZz%;&2q>NlNgqVxvyPTdKZkU9!<WKEXN+aQN*fxGFSXO`%x1qh2#rQAg6A3D&ORSX(e8~cxZT|3lD$RNh}xm(79eMAoiHYd(*ENddyMqFq&98uE)GPPR;sg6t~lq<vT7CfYFW$>9M`->vIN<XygKa+tQa8I*eGJaz#0q1*hBT2_N6Z*_v8r$Y=y>M!f)`zc6ROYslnPAGJ+>kvhQ~0?m<9YsJnvehL6!HRio-H2+K2rsgdp6Pb4b0M*(B?mrsl--Wu2U!?r;w<jv~lKJeIa~G$OE3rF}yonGZ7W`QR=YjO89o-A+e+|TW+cvGt@#MrZ(cZm~#7}4hRwVQ&)2Q_AWc(CDU@Yf72`3ei4-migs0}vte2zCW=6`RgUD9g0FEA-B1Av6{*@Y=~m%Xx=UaXW$oJuOw*@WsT7RKMOTWAuHR6r^!7Og4H&3$QYfUIp~j)~j-!Oi6VDl?Xw}?Bv%II?L^+w@jnucz;grUF_C*_IG_1P%6jfzI;KRzVE#5%^YbLoh5pCJgP5w{Y;L@P`xcwp9L274t&_Q3XMHjCq^OPvTKjebSx>7?8ZvaV=lXT-JiCds#ZP0=)4S<IX8Wna!Dy*o7R`>L)UyAP#zxVL}zyLa$N@vihUtIx)=mgj9WZ0md9WdI00d5jpp+H#jK$J!k+K!CNF(b7F*1>l~4n@rgu?Xm#Khx%QK<u8vnIwi#w5OxcDESAicpl{f3_<G<1jIxb5MQMbVCjnR{nz|zKYfCkYCd;d8m;25Nmr=93kh?f(>UuO-iUv?LFt8r9n#C~PkhLV?AyS<*n)zX%T~HgrMK&M^g{#=uXB%xgIHYkXm5kwU%IKovlxpe%FDVb?ZNdF^Vo(lb$O;vmyI9HJ9!Be-(&sl=d<r}iB2Fxq>b7t6qvPi@bAd$;pFIPS*N@8m3*eT;|HT;d*(`$-?H-uY%|O!@dfCxntXb5oRs!Itk(9ls>){S9LBkGP=J*L-d*Kz+3f!SILpw^c&$l~s{5~=bsUK((6)Jb>YPkgIm|l$lK!A>cB_yM>;TXV#&E$Bl?`<9XH#&T2~`(zgVet8alR{!pt$0~z;e$j)b(HDIw4b>95RDHzQ~z+x$(k<%sT^3R@5)t8eD-O)tmECejR(IFiGOSqTAdcG!L*k3F3h$D^D%_8G+Yy*iJ?mgv<t_;exV7gu8}nd5Y&kYBx`+5?AxUeHw_P1N2ZCSpp|~O*x5Ex&@aXSGZ|b==y1ik}~xC*;wm$O`yRb#2D=ZJ6(utOxmCS86i`u(_^lLBl>;{*mj>Rfffh}Y9D_ru1d*`TK_`WtM8bL2zE8%q?0E&%`sXdGz-2@VjLt{qtV-#&Z36)x(#>bXT?0NKWx6ikyLQQQx<(2i{R0hd%sSM0mR+PItgH3Ld>MT)R)*ne^HC%Se>-Uk>_LM?QXT#vAlACa;#&ArtN7o54c!Tk7^~nAOQ%ZX80<KScz$XK>_IF&bn?`poYsiG?KR!>$?Lgq4t7I8-;r{+hficL3C=2#R{t-0=v#?EMI5<S2>OFpmaQ@TubS;`I(r7ZNlj@qG+b+^^6PQ2H@yO6YEDj-9O=dkOJoQXn|Vy`swb|^vK&xH#6x(*D+!-#L|j=Zvo^8WUHkH%RSIB`4Hoc-j1jOIwu#&YcRh)oiiwC$^coS<heQmfM59rsN{3q!=mJ}NCs@g%~?OcHSRfWGLyaMoyUW`<o&UY-!Q3#jlQs5wA5kz;LZ2U>vG4So?P~0t2gwO>uvD7c9fRRDCJYc9~B!>28l{EFCNwZgkV_*TNH__7UOG!I|(3H7MMpQA5ad`8toNQ6kR)HmO~1YLBF@>xb1bB3J3tm{3;Xa`%H^IN6l~usvvoH?ANney|M(h&)1UvAVPKIoV`MoD)QFuQnd#+j`$#Z7u|x|T&E7K^v8b63#o7;jtdg93nH5B`yIhx2Ta|JdC%=Z0@8zX*su~c&q`)k6=_|bM@ZCW8KPAX6UJO-u<l?HSkk}eRO$so-Y`<rz|C5Tnsn<;^=SF4rJnMDBgqBgWgOZ4Y}??spu+ltgUmfrw`k6O2rZ{{<|e$$PWi2BrZL6D0{cBU9<O_k{t6>_DD89Q*5rbWKgsKJ^ho!?NQUl^;Gtb~J34Khtu^~}+9n1)o}%@S;PmX2D>UikqAl8V0qSvf&A?8}F&Hn>TueJ8cWo}!62@oFulWxlbK1p}fM7klq>7;BM-PeP4gs!qu{1!RBZSw6xI7SJQ>Byc>rC>$v$%U@)R}LTN~4gGL9VX9zX1JN!HxL=;G*Q+5NZ}<r8UW_8b5JD#wyJH&pylvP_r!vN7F#Ig0D(~R@0}{$zNWfUkYq{GevU@I({=W0e1N7BN+3ml23ZNjdCys4}X&PU_<(UTqRzLNB4j$QyLJ<0A6py2nY6{Mts2?4Im#pYR?dNwtT}+jZ%f9L>YFFN4~d7MpEG^wa8{nF%S!U&g$|d>Rxm1|EhxAlI%qY@zt6xj1<{oMf7&0Zqt-l5mV<f$S~KH(F69>XJ{bCc*Ph!^Xpgr{b}jcR8#7-&Z~-IE9IV6MI;i1A|R4EmJ99ipeMVegPw}Ic11DUN02ELeGI)H)VQDNIkwdUc`IxH_}w{XSG0gA{z8TVn2M(ZjfQRay`F0atPLn??NZFBXcPEmzI*lpgG`5zAcTpZ$gY(WtgD`DE{>l2y^lwHqb<81HQT@cQ50Y>T#C_b7R=mlA`sGT*OFp-?_Zc(9(v#J=mFsWxhs6#Vu@+9^d<`@L#{M`PpK?vA*v4P98Xe9kod1w9B+o*{ngpImIjML|7{O-ZjI`uNHju`SnxW!JcQ?j+Lqj#@R<8TeC?CBLm*TrRJiR5z<Dc)?Qmy6n!C53`+5bSX{g9O^6<4md0H2G`jem~Po!*%0oK0QUx_ABKv2w)j*@Z#;;03pLsB`lDe{q<`w)hV0RXO5Uoh!96;>jYYpA%7hG#{`-n`MO&J(La6qpvzU&~7j0yPwdJiN;wf&Gb?)P?EA&ImSceqNxe8cDYx!;f`AKU|5iD+)c%G&RoM17||kbpo5(KNA=k&cO%)K3q6uHw*!vLM3gTZ(;>z-RS%Wp<wj!_}Fc%W~xeK17_DTuEAA$j{#DojI+nGMa?}mRf+vHR>Ue*gQ+{?WO%mNtm^PPeuVlNzaQFmgv3*QFD~N#a;@1!_lJn&78$gGV#XzUo1<RY6}5rKJ!X($1c(Sa-Dp4cdYmCW^}@+Nr%v!;*9;yKMyYMpEXNKIH6&A&&6ZV{Ie}Ucd3Nv>=ho9Y2kk(Mc0!0oo;z9`;AD-Fu~3-2FIulJ!28J^$9(efP~L|Vspo^384jXB1n1v^C}}LKoIA!+d>Sz=7JIs4BeYq15VCDbaGkj+zIZ7$Qea`jc)f<iM3&^wWIC5Dwh5dn3BThF=RzNc1I3IvA(QvE6AG>7o&&^U<<l?*k!k*fB~S@FIiUEdw<Th6t2h1<kxR0zT}$mDQb0hPiVCJ<=m<cZAtEQ(1Mm>xlm&;=FAi{rhuf*{qOl~wgCzG;pk5XjM#BjrbfNuEtIjdhLOWTw-z$EKq{5C+g>~}pg-qUHa`dPJ&Y<*r_2r^k3SdADt@GtIK(y)`;8HLd!A|Ok6myQVKA3W62C*3e(hx3{#SMhc<M#0)eK&;LC%IWqxc&o$jGTLJz>qU?3{XR1V#dclgT-oy7#g&3jHKB0#W9@R8W)9bN$%6)A}Hx&#cZqp*fuKkuoW$gD_GV$F3YEIhXtX1GoMkpTb)-;&RSzEv&G4rh`1V-F6Uzpy-HZWPyylBY0Ujs#iP_?=D;Muw{jEJBq!-TLPgc-l;*?Gh;CBa5cJ`oH|AdufQ-C7#yo0akG=<ioCg^9UK}p2ME$^5C7|UVn215jVL()j#zFb$*+;<~82@D;_JqL)E7T&xZO!5T{y{Z#mT3qo?iv&u2)#-qtZx~f^2zq948h4>2q%W@bjJ<-){*^6+KoPcx|whyt;Js$B5rwTuI|^GQw01~2(-H213%;OIklNF!Tp9Nj4wx}J&2}f`W_iW(J>LgA-)tnEe}wSu6@uCdOMs(5erYg&@ICjPbzHu$t<Huw3V2KSx8q=ejYFuhG^Rhex@Ju7cyDxTxJh~4t?uV>ISFM*iADlY9N)&tA0-gH?pJTiC-r@$(k#JtMzCsf^bU3GGJU;OX+b6A$}3>Au~f{>XHb%mxa9}5I_0gN6dM;ep8!{JGjwfOXaf-*+8A^<lidc51CGG_Fb=DJesl*;_Zjqh}#PNAaWo9(8Ss!uy!@3I8qY}{cNfo@+xIOrYV2nHt_OIJfD~O7576DM9qvlSKfckb2K|VXjSn_^_?ATsY*cm3<>_L-0nY4n`F9ug^@UR&5t{D+d_IV>3tD&>3;4A1&`JUMZw$`w1b*tJjvbe`$YPAZER*vTA1en3~U1jB*^wEOtrP&B%`yAu1)rBBtK-Bg&`Fai)mnLW$YLvoq){4P#}tcV5ArR_3oMHBvT9=<}AJR!wBpgg_7W1#S9rH1zQqu?Sc2+w^MgsXYdBc;x?w*#N&9YSe#<5?&;axwhvU>7yR|#_ZQkT4>Ec(Y3d>-ehKaom|uC4gKC54#h6*f==`)8J!a?+=n(#6L)=&}1^{=y5PLlrFQPQ@|0b$=2!wd<H|)Gjbz5d&offWj^*eegcO#bau?3W-wZqyiAv=SqLqcLiYjl>cVt*t{UFZ5s?fu4;DJ26BVP8&4zBeil%A=bsSjifX>#EID*xC6!c2CZU*e|?#Qi6TjS!kASJ-Xllc}t}O)AKtST{YURf9Hxtr^lTIbfbTPW$#Sx4mI0Mt7PJj{P3$Rq++kQOh{@;wa<kNqB8|6JPcWB>C4$Apj$WH2{oMU)<{*tqebu)#c`T?$SQ%~{iwF}8nM&c>c;9yAz;<rFy>~>glF`%s?9<6R+t%FWD9%~ae1A^CVQ2|cp{eVji{#-Px#x{I$ok)#L#QBqA}t&m}x^c5pol%&~>n#fnIwNMM$cq4Cjx}e|`%$|3OSx3;ZripS&zi$-wgDU<r^FsO`v6FqAME#4LmEZm-ET#CJaOl`P>qleE8sA3_jjuyrVz`ZvB=nhRwfjH3>jx!u$P1yEQ5N!4|b`&Z`C%cX@Cd*>|4pYfdVNBu+TMJeta+=_A1lwdr7X}Is<{s7#O(BhA?^H1cx9m$8dBWJvGQad=(Z8E2`bNmQI9c*w~(~w&z^ih^me7z!-0=iCV2g0$kDqJ1se<S;3Qzn3>CBtY8FqAia{Fa!6V`-L>L6!m9N5-{}Kw!QF<?!UL{AZX?{W`w%6N09(F6$UW#!NY_W=lrxW()8$b3z8F+i3lrp#9~!y!#Ek<H6eW`TqU8t+^d2sdQVf7=YTDHeESFq-BIDznXD1RtoE!%pA+1gOoZD7PJM?S*qp6F|mr~rZ*1%T>hcb$nik&@%&udl2tUHs|A4-ut6bfxdok<wB^A_EC$+9xV1>ogN_tDNB4k--ZND@E5gqU%XZ7rDwF{jpEy&>b~unVBV0&dEy8!q$%A3u<4mt5p@hy4x(GV>tf0FCW$}V1Z`EEvYUe6#l5fVMP_icag!KW(T1=R6ta#FH^S9ChkcRa#1#q|aY~0EK5hskYge#{>g-(diRTU=~>mwu##81wPBQa#-Igol<hL06)+p?rc%Vh-`wZo{2pnqx?lk~}p=9Psm`F`QyvV-6x;?%DTw^SDO7e|k5GX@kwgO$F%1CN#>f7r94*RZL)-ROF9I8&H$9W=dvI7|n-d!vmjsC~SDq_b?_=$yih0w$CwaNh{=Zdp^aBu$er<Q`b#XQfNYEJh=OTr#wj6ii@=X2gJG{;Dr?XPM3H@}rO`md7_r=tVtBS}Dt?26Ur6ShG3OG&I?69lY4twz-wY<gNR`KtA#Xdkgivr`l2^*egOLf7hDj_wU$(s0%eLuF@XfSkSB=WIZ2#*fb0Bz`A$;Njq53Mf!5I9Zpg+0#KCtQ=0tfJ~(su9RPd$!tXX^44H#=sL}tJ;sHDKqM_v>azunc<~5i{DZ@)1kO@K6P_s_0IJ2Lj7quK1`DUmJOuikpQQ&mlrb>1_CCjv`F{Y4|(5y^-2^uELKMF9;V<3Eq%jhe1OT|8A6K~2mk!K+<1{FKJU7mJ?jMXSuTw?PEmvjlF>9^Jk27owk*EVa}v-~`Rl=_Bk;o8?dB7hkAJAxRUwk-oMMWI>mci4RF8kLPh`asnb{Q%Xhs@6g->h2t3cHIk>=um6}3AX3ay=mmb&AYg?<Juv9)k=p_nx=v7bE0;}j|{JzQf{aSi%rl~4&l-PDGI+WS|LLW1u8p`9C^d!^QRb~WB<+-8d!lYc2;`&UFIda1cG*kRHS)KSx>{w1(7n5O&S1_m@QW<13l}gUmck1Q_{Jozf8{J1OxrfsB@F90QSr&#7UqER61*ESU^=JS`a5m9E|6*kpsm*+8qcvkhc1YCstuN>TPDLDlMCjg?$|55@>PEg@7PM(c~axDTH(BMk-T^9&a1fHF+KXjp&jMCIFx<U+#S%d?c;okG4axxTx4Ui~wvQI7TFz7S}hx(2PMky}2E5wPW8)=j=lK*CdXzEcNe;LjsQ@!QmEosgv_%&LcdoQ-!8B5)o&V4O7}a2^C~OQyvGiKLDJ#Qi4|U7HbxG8|lVeI@{;mbaX;2x|0I^61q-Aw7p&tx(bjfzJxH;0Z2@J#_1f0G$M1b-SPOWPU$zvCA2{)9@N8V^hMY}6NizOEglr%?V0_taOsIQrMGp~Um24$qEW`XEObk(djcYHLmszZjp=QQ%9>FTf8)fUv+d(L?HC{`Q8DbrSl9sOjBpYsEa$e+r82=<f+^6Cdd^ZXko@(97CJhj@(V^J4T(-PyHR^|Arj$U<#}2`FpK+=1~Gs{W4*iUK_)v15otAGVGNh+TAI9bd1{_)bf(%N%JQh}uPoi?HJZKve4^Kii~KC2@UBkHECKd3x}1GTH5oDj;bGbmL%l(ty@&BNqQggf1Ulri3`5U2R5Vqfv2X@p;-@nz!8CAt{ZWXdd^fS2>cp_B4g^ryQo6LpnU5Yv_b%dWgj=zY1V)oDM+JzjiQ}QBv4}c+N4o#MInz^BmsFdwb%@dlVqf?rIrbIBxf>9YAgL5!cx}6C>s`c9g`>?$uRp1u$27+Bq{`?hK17=IB;kzQw|23^9<~S>>18YXS?4{|*53RUQ5c#>izO40)`N~bf$)u|dTfQ2DID<V1+3@63Q(L8IC!7TB8d`OR7h6$0ZQ}FhBgS!uib*DATHh(TO<@f>!B~i!CcMq3v5eBRkHy9S3}97*=~Oxk&IrXw80IL8K^U@{pz98)rsP#M^9ZS&%W#9qOBrQD{!s_6=8nc!SRPwtU&k5$~oJXiav`>RU8D0E&P;`OCrxl9UuOb`-(BS{66Yqcf;FO_UOqy6C*YtASspO`>t__W3Ql=u^AV1&7~TsT8n{}A$gpH!D-`mte`Y+{H0>fVxw^E*NAE-%dvhCOR%EBibnH+n9hiDAGGf0NyqP!!aUlI!|5<#C>0tE$St64ERG;!^=AHy`AAk>%*6F(sVxycY9gp|T4_+TiV4BE9RzRq&rJ*_-9qW;h=o_3s<Bbl&I!q2>)t!96yu?|Zy;lZe8`>$GDS0M9OtZRF8tT11d2w!!^*-GlNh)>F8>1yD9M9Vqms0pRV-`;^1B}tFWxddR?U=~WmO=_k4Le><7Vsfu}`}R%U-%uCnuwI6;CRV?a3mE+%Ez=U_izb_n{M>2*E65uZ+n4C*@txd6k%D{pM}?VxiqRVk*T{SY+(gNHpLkq*xkrl!lDn(-Tczfk&37ML6L29||F!*psp|dR3{1mF%4fG`-(crI5!NH(d6Q0RF#>-QhfU$WrEjs5Y7`DpUnVql@B?wmk8vuq0P|2)IEB(gsql>2nNjYXUSq8<VG=_?}gIfnn)<p)vh_>fUKROkgb9#tn8)+gBdGMi;l2AGY8W?Z4%Ld+EInw$l9j(iL_M-SNGz|Jd-tpHb6???tJ;1e+2DK#Ao?@d<D3PQDNEFrVuHn&wUr0{2vPu_jm)6fqwDZO_8YLguCw2aupWI`i6@1F2F=J24*>D2SUABc?b(i#_Oa2U?PQ3amhIwG;~<zBJ#WO&;HG7~;S^uHXROsCCW1acLTm0kZB;hZbm;8p6q-wTm{u19+=P8MB@HFF@$N%|;vxc{0tMmw}xEC<ietmWR&B7O`DPfuzjG1h_7o)Hl1^6@dkO8@|jC2euWG7wQ{qR7G%HTPeFclA=om84981TU!SDaIk>CMpa6<gw!*foTO!BpZJsbx-T%}(N$u2tXMK`og<%jzy7x!)lFczxn8v0V8(gKew><yT5b+(<&^D;%A=$t^R1N98TChC?h3>4KOX1q4>kMtZq`Sn1JN53%;{VtUSwPl5LCc3Ny6#Zss-~n_5y(_#Ip03Oh8ZbAk1}?ZXiMfU}TL}EGZIhYPLq6xXf5^K}RcBd@LS)Oo)B2+_1JrUJ8}r&Q|G|*-p4@=O93u3<%68gP^4_1p_ob%;NM)`o!@96kxbTKVAjn9OKUB=yDBURXhKZ_xn4zw)_q2(M_yjo!j3s#w6p=c+#w>C{9Z9&gQL#1JK6}ByMZ;?*_-EhEcu~f#`>RwJ_(`ZS{a;Y^wZEWdZO%8Rl;h({T(ex5Vzgz;Fhx*YN0QE#6O_FI11l6=5f_$qy{|WDDohF46MoV*%nrN}D(r&69f=BV)#=ZoXHoRtnDy)ELiTy4UZA34vvoPuKd0AQ9ga2Ab|SJhwo%EY3@Vc!lhn+=IjI*yZaJ3aRIk_f9y_MrrTT-$L@ZpHTCB`;Lx*Q8;Ev%n$bDQ*_$oVBY-d45$G8w*=5pyN?td37(9&-uLSQ*_=lYP98WI-fHb0d-nra)#gv|3%yB{m~F%T{*lG5!gEb*#NWVl^=je7U5|;h@D=yzVlMmr`d86*Hud1(8!wte272;Mc^yu5*3$!!%>W~qpnQcrP`TCvy0fNCl7)r~EzFVPRGlIxpf4fE3?W$jjzBPK`n^@K{4B8u%UHqAz7|RgO|P@1Ux3p`IwD`}w|-RVUI0)7#DyGp;qwBol?#WA@Pc0e(g9H!h?#QAK=@B(Afc8Vl8ge=RYW1g8_tTGYibX(5>{V=Y>txC8Zx-62q9S_pd(FSJEnvgTR5;rW{wCX1={vk!J?5)ArVlczVO50$PYRSfOGQk0JGD1d3mg)eIuK-L|z$-rYQaP0jJT?%(`h8lE_iGPA~3dCN+H2;(_j$4&U8b9??4Lx2O4;A^*1qe@O?D8P<Fnc~EpY?+6UY`d4knHCWy1GxTPFB(+LS%9t2f#B6?WdkzRO#EZ@qRWmvfwRcex!Q2+iU`E}iYqjpGBq2<sVb>X8`UToGRXuQ<s1#`SyW1F><Z`LH=J5Vi?+s#bK4rNoxGXxEiZ-k+WT59nD~a&jgQXx1nZYwZx&>7#RwnERp1PtJnkniaSzC?ihOx!8X@UtDlFVYTQ~~dBR`BD$gC~e(Ss!X}6);i)XP=U-wkaIUblWbF8{ev$%>>MBO%}M;gYAP|p4@bR>NU#48Ya^4CIEAQ0W%QNoUuj1ihV=)qQ7a;uIIl>0J`2PN^`rhrRl@pEh?){TbcNT_|StndLw5cRUmWtdez@pkepNKVkI;gC{6Im?&uI+^<B!(0mITCIlziXCUny@1Y?0&gwzgQ%3PHMF6ef_x+=wk;3I&7e9t4Y5=R>)s{Lm7ft$j&2q}PxA%rIWV=_J+0FJC)FN*?k3kwgLmiKfFvFo#bbJV;66-pZ#{sC*4SSwspnyt5`34eLSF2r7qRVWP67vm&=w&ZsBjYU&OGrWG?vEo&#7ibGG&1!(MC_lvT-BQS;jKkQ(C~T*KPLTQi4byiL6jv{1Kcoo+AZz(q$o?7_@Em@T@Wy}cu^L}#c1XI1V-D6m$O}C!g%&QY7M7IlVt?(Ti4Fs+fm8A!Zmh@7I8{*4r3zz7k<~snxzPKuP{v+mG!EjvUlH7bJI;DIHpJzbdm9oxol)$`M{Rnu!io$bT;?5L5Rv*Tb@Xc=#0@~CB#SVT<X0@5Lf{>)o9cy#OV4#5&P1v{XN_Ud1g@h%Pay~O&O~V)E3Xp(*oLK^)o8H0tK)vMjzx^asrf2_i)VCT?DoDcO)yLeguWOrT7(@`4zR<p;Bb@TRPj3wI*L|?NP@AxV4UunRnB7zAdGsx1srVu@<rjG2r68g7|<qbeX^J+AN3?bl9fyTJooYQ1!Nx!eeOg&3fWD_**oELCSDIk;rs20agn{Z?!<xX6nT-L<CQ37$U_q^!uJ4Qgkj8?3%|nTkgQ7%kqL?-HHQN`x&4}qLJyi~da`!uG8?~3T#pp1RX6y+OjH85Vea#QkgCZK+{gr2VNp4Z04o$jCLPj+jA-rbr_+!J4>Acb>$gU~n-5WalH%z0>e5<KNKmNnkOT9xh%^^QaKv7w!|hfTa348|ds^8OUINrQqForcgE^8-^=`ZcsWnzUhzW<Pw($jR9->E7@FMMTaSV(}qK(|I4d01SA8~Qfv<G`f42B*x>LgpcRT8+?Ns=r~o|cq^_y_(GS>1C7e%<V=!zcK)I8<axZ78n#!VvskMJmd$J@k$%*M-{hiomM0?e}!bvl;>?C7r-{(`|boecyB{3&CLA0R&`gTDU-)3dPZgwvH$JxXjkv9kBAZ;PR%VJ{0Z0l4f-kDs)|U6R)@)U;ho;#AtJpC7G!s)z{&S1M@;+s&|m25k(OK;UMzNcR4HA=sG-imz$Xuq$7s06&x9F<(W+%J+p@EgosjPkaSu5C5dPO^u>jX!%W<tjk&m2vTd4sx!t$`#4!ao*Mh+yBi7M^R_qlJChwzkTK~?!Cxt<207Jlf!B@WLw@e5cTA;xZe9rs3-OH38l{+3ZWc@22B3WYqXRqLDRzVP{{f#(}Q)=pUTWJY(o#88)ZFpA#_zuld0;WCCj1t_U3q!^r>ptpq(Z#e*y*a-MmeLEDD@6mbl+AUyMx@2MJtTzap&*QwOnVVt5@E7rgKHYkn5{EuIYC?SDaF7&$>Ob1nq>ckmp1)8ixk=@v**KFI?o_5hzrub$*-gza<MKL9)3K)*YEAZy8bJWE-4ag?eQ>pbXMUfm6F5dC_>=fWXB8nbUDCm-eshj+RHzmI^tYyWFGt(#ItLqoq{xCL*sm1KN^_^d5OuQ+<BOj@uX#d=g~gSosCes-gJBsM5@%KIc+Im^HwFk1(iiFlhCV8g!KMsB4N($R}SfBLi84=bTmTz6kkc&98FH8im}Q1GpRBgX@_(%y^j|ligkDGI*<lb1ePoH<aIlbjazkWL^WG3WmD$L(W&`rO^|!N(i;b6#Cdq-^?U~<6b&T9KkSbyki;Ki9=!`kC%4D`@?M?31t$aR)S?9E_WqD|-nkGFjOy-2sh)H#xm#R&eM*tiy@lJbrewb*4Qj*!>VK8Z4^fw;y0`JBt!ebL+i_F~X>?&pbM><VfaQVZc?J_sc=8*qNn~1s^7m;#5teXy874rM8HQJm6!p5{6V*w9?Deh1MT)=$tT=_Mhh18fwgl{JB+THrh!`}q(}!?~<FPpy7+%{6=fHZ~{8WyJH^50y$3QF@hk097IEs#861Wl15Nl?zHI{}&^QTv#)Yr_?D`!k_tRk)9Ai+yd)L>U`RV~nVFjUWB8S~>hAJ^kR9!=1j{f_8|0)rjezwO+0;_pHZy4H&h&{JLIeUC3r=e>tj3A-<F4hsF^NEUz`TY?6RPmP%i2k}b-jRGaE7!v;ZM91DN@z+1WecFb56~t3XKljUj!2R4VO#44gEdVMO`uS{U0T>fFCnnS)K(ShYBEacX$p`6J!k@T~6YrlY2aUpXN+^=V-!=DtsR}u#gz8(TEr`Hd33!gk>X~Q$9R#^r)WDNq^8Ow==iu;B*%*|)JN0RYvvrB*j9XrNz^GrPuEF^|apPGrd0f;kYv~k&is76Z5Ormv*uxRIA|tJ7ptjYpq#;VoihqGdVIslij#*Vl&YhqV5Im(9#E5(5-a-|s+pSyM@th&{hicwQj;$0e+wOx*w2(BbPNT04tR`$jL3n}5#8t!Uh_droY%VzaW=z^EzYP<O`zt8(R)i+K`<lxfp6(;0++wU@J9?3^Q*Ql4_|166yx6y;XO2c;gxHFxHYGn&DfKL3KDM{#)p-b=`cUov+(zAjM^SAs>oL?`<h-bxAhpnB>||aMAl6A*-Ycy-&e3`l9!y`@&~`RZ{cs95Zp3pO_f!=;6Q4B_Ac(N|i|IGpi9NO*tKRHG2&qpkhL;BWPNv2533DMEF<Hk+uQw};2q`?K0#LKtJRseP28}v#hg`dFSqbKFVlL!57yU}ec^$N$A!2Ov&vIioYjHK3@A?gyXJ{&~GCb>pd6Hx4*2v63GtIRl4sj@;_st~gYxYFUK?NQrD{jNsN%@HguuNqw14zvXT}-QBeh4?+gwP7IEL9@h@O8w&Hs_16eFu>F$oBkL^XWsNOc<_Dl$CUo@~eI*Z7&1yWA03viJ-Z`NJ~VSVP`PtM;1^AsP8x=Bb&oP|0ol>zZ`NzD6lpel-_x~67&rU!L(Z&x7m0vii6jxof`m;5CYFre8Pr-EdtO^9B|m7Q#2LSiAje95e)q5*cD3w8$W}1GWkL|1U+k0+#gylV(+GEDglrsVWa>>3|^QKAsL{nyglyqzh7B~GK=hCM0_+YRpBm&6N@s>4Mnd&fV)~e?w@rdX*a~KwW7)bmD^h@13e-~Qrg@Kl@b6>ONLV<1tHW2uS?IG2PM$&h-YCY#pzoY*U36zs2bj)>jubejgM9B9s*xFyWF~9rGr@N{ezDr9G8hfM76O!hhIXu9@VD}Z`&hj0aU;wAThed?;~X^d-k_xni^_?7%C|1Zs4)-E*!PSFo}x{QZpQJk04RBjWkk`JVQDAR}W<M(pJ5b6lQ;jIJ^{HCW-E`{!fuH%Vsq5QdCRxp`Zm75iTzrzyo6Nv?R@j*I{ey^Lb|;m-0Oa=%`F_SAz_SF(C3_$>pnYfmUqxlC!f@A#e9!*S{6(!2W?3|1p5Ib)5W?ZeY1;O@O|XqAwg>4#Q^F5vyRMEdH|*1df#w+p3q+ca259K-{$ZOic=J4@#TDhe-{vTCszxgh~g(;Cx^0l>}mKHBjH>8wIHGa6G(_MpgD^x;oCt^K1`qbdmZr=jDeJXS*2;+R>oC6$B4~Zl|*(c|&FQnB6SQ_t*Pad3#&jPv<s)krmvh2@#f39E_-|hX&fI`GwtV5=k|Z3jroW7|icT5p)_nZ7~fdQht4nlITy0_V^Vh?z@|mbQ`R<Q4P+~vj&l6wf014rLV15h)jaWMJ9J5R@kcV%XF91>>j?NQ!U~LSX3=obp)m)L=}8I<vD>bVVuA<U8Q<fx`dSCcNCXfX~rE0xN9D?V>#7~0)b)cq)Q;o3Qh%~K$xXYZ*k2fdXRU$piP>%v_wNh2^?8Y;8ll^y%{t{9R;lmQ;1uk_uc<mO)e0J<n|Ofwd_<eM3Z^Wo*G($!p%Ai`3uG{Zr|bkjFRPyvFXx2DcaZT6nZxK{01}Mo0O4KUn1b9?Dq~U+5wA?u;LoU_l5wr!_nUB8#!Prunbqe7Pj()|I(O*`}rJRtA~;>v#cwZsKGm^d#j`hnK`5Iql<&z6))2vmLZk))m~t-uv7}Q{iEpBqYi1yNO4Wwg&RTjdN`Yxs+9>IMlY$nB*TIO27rm#w=`w53IC}DB8c9HWnHs~Q48`KfOKrGhLy9h6M-J4wqL&ufZCCD$2;4o-Ai8mEIkXp6zGsAiXxu8W3=;01CtX)iVAyyiVy@yd{i(#hOne#(}@ZOl?PJ}D0-}$GAWp&<5#{@<eZUCfePD4*I;2GlmXbo6ajWErBuGa%Z{m#*}aO6YhCMd#<iUu>0%qz@3&EdtYzdQ34bxHk3k2-d=QriQm%tLQdeR1qvVVbj)Bfqz|jGp&2Z+spn}cOM$8f4MNN{tgF$Cg0&WPKw(c#1d@>0LbYNx|G=cITM;*dsh?v+MIi<0~g9(8wZ1><V;<Yz-|J9<rodNO2t^Rm}78|d;cFM9yPo#mobQMyN$1Oo;V2-(vyknuz+9{u2y%6;BL_Vn4xz{z!=d_?~7B6&$ynOeaCMz#r*p4;Nv`j#9lyRavXRdgmA1`$r*%W=r`L^r?9VaF47%#Ue!Sl*kDY!0{82@01@xrd}LNo(<K67&fP-BH*=-1SE*TqT<ve3_s{;pq$hoAElypFxBAeYyDrb)*NZ9@7iC-f&^jNSN0q(RHvN||Tar6rGi*UN5fS#>K6v)-}YCVG!n{}Y3DPgc~e-X))PbYtJ6gW2O8e{~N-nt={IJ?Rxxh&n_nBvVNOQeMPeLpQh`dz!?kgtR#6Ge`=W7YLBw1c7@Ym)^V&o|)K~35SVuLQ3r$CI=qcsSR=iTAWmhc%!XOP0XcfQ~_&Wd)$?S$TWm?nQO+R&Ceg|U2giO86Fi!0gJ%u>sDIYeNl3WdRRo`>!>Kuz=70MJp0bc>|te*lD)tybi`&e0yd(H^r90)=*g-H;ShEHk6p4%KW6MOh$PZsq8tKfrwQQmyiS$<F&lrWUE_6W`q;(Y{PzLKtLLEFT2HC#7`-RngRf5tPh#oh?zbx#@YG7s$2NfIpK>VQs5LDLbl8UHAE%RUy>C>qS@dcN<<dH6t40qL05-;nU@j}ODX+qq<RX6JGP-G)QW}?tVEnRQf+N^O`*3|_T|f3I592y63Eu?&#AE%u2aS=$^CDRY-^Ud6I2i4Je`3a;o^dC}xEN*sQ=$Vj&^CnCRc&NkqQlR92(@oaqHn(6M@L_JzO42z?UG{YAYo*PzlTbs7Iv*oP{EXUB>(#^Q4-o^zSUxshIE>1ajz_d{PPP?%%CItU<>!*^P?ik02JdJYsxpiSi4nm*)D-(IhY8j^)f4b=iQ=-g11E7;b`lX3EKBL&UL30&xanV6>7xpw?vsYF@(ZRI<UKs?i$=glVVhj6|SZ1u7r45{?oJsdPx-Mgc#_f`<!*wFQTaL{FvWg+UK|W#SLt5j`riJU(j}Pum1r$T}vpUbG9L}oSROGtUZmtDG}t?uIcdVH2o5<a%W3bs4leO7ZV5`Awm)pa7#l@LgcAaiL4t*SzQCoY^O6(z<C3BR$CHhz)R)Ny#(Q{$PK<F-~)O%BdA1ly~0-&e1JJA^Nto&PU3IS+2f)@mY@W7nWFSqbckH+swACn>o`xps;0;{<*i-wX+fXUK`4B9N+X}vCw|pK*E!|oGKRxq>?fI<Ama#QpqztrM3Ii{iV7xM5Gfoa198VmX0Yz%d$B2ZKwIZTIF)!hXX<*Gg7po|krB>(*Os9UJ`_44i*+;0yT-#%JzWf!9)&b-lEZDd$Qq~6DEb=B5?TJpSFWzBEhb%WR<!!%)QMgNw0~TB4PzzwKAZXJr%(Xt%tA}d@!7Bak6rncPx42}a-?RbKoF4pV<S<zKwVTxl&lbaI;(NQN(n7K3icWdw_Md67lMq-Pc@}UWVA$7k|)Z@wO}au)Rr#~WO=Fnk8X)1&^x2@&g66<wV_ae@{2!_itnt2n)wa;9qJg#yZ@*Z<!!?^PuNjg&$x~XU>?+RuxpP|i=c7pM$LRWH2zl$sndo%P&}bwB=)j@VvDcG0kf^6>c|F4Pv!gX(}WAyBD3<z*c07_tSF9ugQ(t81(Adp%XbO#C!jK)pq5=>hN%J@PV2wGheK<5R4uqx_Bar~Sd7<5H`XtrGS&|U;_$BvQc=7XG7)fW+dyrv313p6z~#3ruluGGaP1qDs1M)iF~VnI8j-?s$F_(8J7IRP2(Rj}<^9!|n1kUU<Wwv}j{^zRk?828HT6)^Q`HwJ4UpnR0%xa{+gJmJA~A3eH3;-|xauCZC((m1!ZhEKC`UU)xlHDppyW<b+!eQ9>tAgNTrmI_d8RM{YA&4t1o*!Ix`eEQLeNr}rK?-6U!dPzX_CFAp}}-bx=KZ~KP<mn@r0Vx@;H2Z0YOnOE=qJLyD(uCwXk>qUp$}e<vl2gSl>f(>w{HlJ5lfJcSQ5IBWeu5GlxEzv;Nl)-5Mmm-fLfRlm;RA^)2M78t|RK!r(@90a9&P&yH9}VujNVuJ4|%cI4|Ez*f$qvwe$gIYiZ3i9%X%T#$vp%9O=3S=;&730#^eLdxMefc45>MV>{3xpfPtC1S~Hi+%1n;o+(%>^MG-83#?^ncfT~NPp={YP(>Z!-1c{8$qfqQ}}UyeEkJvvz#ceb(Yrk;D%gaF^OkauYx|5;?8PC22EJc-WSmF?9%Fi0e>}tH&Lz5ZK*|F+CkfYaWIF=AP<7=!^0<*hxjL0G$aTQP0l5U>=fo`vobR7iW$XvQe#L4$?fCe8Y`^jNT~5;9+v7^avn-%uB47QHptR(B{d83B`}$hi4gx`N7BQAG9%n)KMI9MxCtE)w4__Nu_cuIOCNeGXiX@0As?pkMnG$S_fb!iIceHsai-*nAURInfr`t(G){k6Kby~R8R#w^#A=?w#M!r^7JM6dc;wzEAy0)BMKaH?3eES}h9QPiPjG<*Z!%@Ql30Ke95>h5{A-Xm^Ut)*sv08)qA4XUc-1Om+U0Dt-lPKXoM~aKE6$LCE+I!+!?%!_U|RPP5q<tqSrg&oKA*tOR#U(5Ev82wNw`^eCWr2ScG(J-(gc<wG!?r1IoZ^J1X4Ot*2vETsTszU*E=^47(Om8iatn3OnW7q)ghdGaducfP=7}QRUGags>--p9~@%sj+#<Xq!rJU$G5zB!TP$A%vL(F=Y-;d0t-0)r7_P#UCgM9iH(DkgQ37+(jB`xV4Mt+$FX!M?oqxSP6Tjl^B6(<4)G6;9E_+qKI3ZJG<^*SkO#rreP+dFIg-X=V|}}`tiHK``baUFav?$mIo}V972d7z5|$90q40PjZJmfsD^y)Wmm`ixY8n4K`GE_plA<HG#TVdpL*?%S9MxseGRwlktRcArgr5VtDuW$6thQ$b$*TM@w?Kpc%3V@as4A$G`7xujqg)ics)w>v<jAbR@(P%BBWw-DC5aK<uWx{smOxil@J4a0;W<c*0vDyvjo6Qn2vMS^`|Xxesc#P6i{^6#_8BOnoT)>J{L)Nnp5Z{;dWe@63I#8t%aX}+eDJ`CG#~F~Cc8;))~{o|Cm0tY8e}sxSkufFN9bR?#7#T^q3!|9iud(I^czq*&~HQe8;GW{6Hin><^<Og&{jw6T!3V)kBGXpl)RQ3Nl&il51=5U;S&}i7W>L7Jh*>VLt@btzI0XA!L>*~^5<$eaNB{glo%mS{F}+QCbCyo1%M@dG!#hE=v)IjrfDH(XET+DD!yZV9qo4MDNiXuJ5RGjDzWJ_Bh)EMwO7Zo<U(0dxd+nt)l|J^^)hS@N4~-GbeLun$M@O2>w)1-d7ylC`rwIH=HO1`ZAyx$DRI+=cGVnd<?D!4OqnuyPHw?)%eD#RI!oXf*Bv?Sn+2b&ni1swD}Y^ulY7#z10u&o`EXH(cY@qLC?h$RmtriAn9+Kyl`;GJE)QU?sKJYPm==G4xmaCb0Abr)%BS!?r9`pTne3n-@ydx-D$GW<l+C~}A2A|4y+Do%O57F))+2RaW-Js(eKz^yaQiS>&`9Tg9Avs)4q_Cn=-%66OL&Din)ysykSO@V1_QXx{l492y?QcYlvLiCM^948O)(5#j92DK=v-7l=&MwsISdi1;}9e{tV_CVq;xs1;$4!?;b{Yn<OXMP2P^m==%~eDTgC}#-SPC-d56HDWcIk>E=~Ie`OkOA;IHL92VxQrI=DMqgniHv^Y0*Z6t06r2w$Fn!;0IXJ?LPh3mbt4)aR3xAP2eeCv;p_I#4v}L$iIMLzr9;zdsQtIWTb`IXlDl#!UlHRuUGZDDfZm6_MKfvwetS13_dX{1UlX(}_PLu-({%HCHi_*aiLjtVmL`Yq0|zB|&olPOB|HR`ofGASh){ntDKK6;pg?bznYzPeFXcs5m;b)<tNqPe<73xZQuKXOtQp(egr&4^ot#Mu(%C&sr&%yl82QuOMQuBMa5H>4Z8+Y8oCA$&ye<8x-azY)d0Vt^eN*j{_2#ndv6Vz%)5OLZFTr=uE!Nkr!P#Z*%yd$ApfV-OnNNGj#e1gqTO&l3Y4y!K9L0qhJr(((p|?=|uS-x|bHk5eDt#7}}Xx1pXM7TYQIshRAkC1yj2&GjI+2${eH%-|3HU1p))h4g!jC>w6ZoBrY-svQXen;FVw^Ibed1MH5{R@||`9e9o^(UZFihOV-qh{0i~4<D%{45k!K*4ugaDRClgbH~GtCX-m+S0_;pv=}yx_AQx*v??Mqw#z-(2mBQT6d^=7AQMy8I<ywTAA=ua-dJT<CX!iC4HbNAdhldLB){(oTVaSdXj3ik#ttteH?Z;+kHmK6tk83T^ZzkC3X1b$u#dQ7rM7%-5d_A1x0w@m_S?yJLvC=FFKucaj=U!Nsl^QAg$#KW2MdT3uPbmJEM<h1^-W>P##cp4Y=YlB7mqS4`=H!{01{1qTUc^x@&B0jDPJJo-NF)6Wlea1jFM?@E&o})dxIYWW-<S&T)`>0R87fXtO`*!rN-e;HTK*MLCvW;|i<GsC+1hdpUhx&U^Rj6c?F%Vq5y4xoE1DQjH)C2Er`y?lLpZ}R0@vc~RT@7mcC6DBRMk{oqV_z0l>ofZKqWSiJ?r(Z?Ln`ERVUCd0SQ9v+4U<SZLcZppziOrqIj+{q8W;=>ng79K~>_j22Zi|*-v%u4B9o6k0$akiGHqUP;q<T8PD|JdOW`@K|k?HZDi&URLSIU_+c{r+(cyD@r*fq;V(Xc=Esu_(nyX6$EiJjRXP}i5^)6?dOL#AX!d;IMrK{@uZO66J_2!qCwQ<1G~Qdrtg}uR-ccB1xe)^N)`dHnE*xUBMYf$y=mJL;66hfqiw$P0>fdTfGEQBSfKtl!ex1@s7ikZR)vE$_9YqtZsaSQx6Ac|+RFx=-cn4v~R1Zvxb7TwO=M0CrZB*5k!60EgrODo?keFlhkux4ASpyXPT(Y${t#r^(k&B%a*XMW&<ukvsVip<X+b-x%i=@AmNiD+nOaQzxY#BWuMG(q3n;Tno7zi+IJ^(S@bLK|`-~-DI%0_-@SZeg+S^cPYuZ9f{XW+BB=vE2V;Cm=!l;>V6pJ6R{F4uGKD-^PRPm?{hHRRpJ2j%=wZ{c8Y^fwA$PZ=TZpfSH}fdC2<!e<5t;UaXxNljoAW1#?SRKM*;FKYc&kR>6JURK+eFBw9MdtXNG&JU<Rb>{ZI8t8tL642iBjoW_*t76>kAeV%0Vm<3=ML1cQJk;>|Hj(N18mE8|<qqV@#2xcfd#)iT^aVB#YfI>$AK&r}UU|iFpiqAznRfD2i<d~UY>dt+^mLY;c|zRPE&kC2wwU$maOa}b77)ff(FX$@dRA%bxg|Z0C6$A;vVE_QEhJtM2vu2yftgEAcn-T4&`kY21>oIHTVvrZIV01L2YWNYhe1-G7WXa0G0pUz=hskv;(D_a>L$UbCKgq*RRbm^WV=n#O02g7G51XA&X=M!Z2G@iU7=+_bSNl4lPR>tSQP{BnK))6{mPx6#+$HVR3utNv-uvrLCKQspQ^@xlj~ChkqZDVO(;z8r^b9RoK(DsLmDlN!{@8-G@f!XJ(Xr9h04x1_=q+uaNU4m<R<R7I7l6aP<75Lm7GB~iRy$BUHN(w(v6D6Z~pMLgU@^qGc1$3ZjK99%eTVaZutBKXZ$dw*=UC?2a?0VLa_?cm7vRJyT6rRZ8z5R0lD~!%@XIed0UwO%wz!DNgbJ%gPub$vI6Xux)wq|3W^8G!*)y00AVx3s{dWg4agi(Hc>QhtykbkDJ+l)eaFDyuF7m_H)<gYf}A2^nxjGD9=Akoq4S$9?z{4W_S+WN;SZDieF0d0dA^P04;Mn@Ya@D8-QVaJ*@<lMlTe?ha^y$xWO1@b3MeHjH-#bJzA2Pqyh8~Bg^rhAJfU=c<Br`$4M#0%3QolvMJiHr+{`9Gq+%iYTp(&n2M}U!0jj1d9AOc`7zM;VpqEOxwPPa=L148MG_;0}5LM|?n%PT0l&`iAoa&xZ2J7$NAs9riX|5(h1C0w+dz4#T7og8AzW^m9bgo~$5H}ZQzL}NA<J_+dF6R23fLlL=Z<$9&d6auzj7Np)lX)C^N}<8qq(ac~7U?;}iWgsuh|&9W$>{b;J!?>KLA_w}c<~`wGFT$DjF0-^Ocf^LJG;&m*##a>1~4Z~iDZm64tIY|(cPJ&$sO`c1^&lmz&(?Dj}=?y*Pgn!Sp98T<LJc&0~VDFTYR~hhql){9Wm^I3XJ{ey9hzK8)Y`gR@R3?8Bs*l$B4H53F}$5jPC{Vk`xy(Tk}SYT1391Ri5N!2U0OeMpDm#)36{utY&i0Ip>D>K+|XkQc0-1)pVq;rEiPhg?!WXUeKz+2Cr#s5Ki;{%o&N#j0pN*7wIOHN>eNBlm$HaG;m95>;+;F&6EgbN_23QAhWV0(gz9Dses+nyd6^WKt_keP*`HA03@;Mn*_Op3=W~xv0eiUdXy~1bO|xl>%{lF@bc57POZzXK$Ik3R6m~qtaiXXNb>|RGs2(ZVvU|kAll(KtT)mSl&tO|t}7Rgj2`?74urzHv}FGZ0_r@^sbHBe?88xgd+46)HK0x&@Bkt(Q*4bv<PDGat~R_hP`OCTECT7&LiG|?Hs(G-PTU@cRL=8+8Fmkz(|uFVTKkPvVx_1E8oBY&De&N+(TJ~V3fV%FxXYCeS*!tY5<d!eYU$WBX5ob=5iZB#o{j8#m#S;k>4;5NdX=rF*S^;gKrgOpzuA-jz2xJ$O6Foz%0hinw>0%4v@_X^9K)-OW=jEIeE5`89F4uuO~I86H@%@RUi)_>NQilu25zG`_s|y*7JM;@-~gv@=C5&BNP>v7;K8>kdDKj81@){>$<GYKfWiOe_G-LH?{yiae5~Mex|~=zGTH-pb-|Y9a4xh7HbeDz2lB{PxJ+pVO~*<YuB4s<s;o>OKLBlr+T7{iNy8R`0K^~+%oCE?GuRh@D^kK_g`FR4WDXBA68P+J&F2`y_7c_Z?oB%*x;Jf-zHKi3U-}Ov<^kvd>H(9b^tDc>L1gI8?Ceh5wVU8|f3MT&NEQl@eN+uu>cdoXcdo5&N7W8*+}dEYwT+Gzf{nx6(?;}O-QZwqLfIx3y*ccl;X<ydNn?v>%`VK*E*SVeqkNy%y+md)ZQ2}a83!s()b0ei>O{-CB5JdC@-S-I0!5F+CyF)o@%C#qYi;wE-*%ehqB5LlDau)FO1*ucGz$T0T5LTSBP3HFRMRZmx>!#SY^q%2Mi`kSL18Fcm+M30;VlNirDE*ITr;-Tl(4V6kGV*BkR)uMZF~<NK-O;aFtJb7bgBy<8}agfXy~X?+a#MBEokBoOY0$PO`xi36(|@M8VW?vP#{9{_J+|tNGMx(Y~2~$yHyGj45-#cssUJz2MyK?$2)bwZs+rFp5ef_Q+kT-#H2X8X=I`%)UF{OTkN+Jq_CT`KQZCit0XPAw2>4^Ql}GTLTZQxDFbJ!Qk|H<6%`c|dgPs@e6~t)lkMQX=1nOmnJ=63Ba$$J?iPHDsditbCPcN;D$HG}sM0$Cb<&tj6$e{8=N`Vc(_6)xOYX^q69kZ4<hs(L_%KzaXA|(8teuL3G-(LXXr>yu7^TJ`k^piTt>P-_9M@Vmd~isZ&|Xzl;E2#sK(m0MpqZ!$?(*L!blBa{efxc$)FbSs6Uql4l=0tta7u^#vZ<R(ZKjCJB%|(UZ!5!S<7}9er>@UBKSLJh=QDS*zlFtn?YJ8xw96e`NBQyJ+=%-?0wDwl_A{bMlla2YMmwRpz==L0eqIS8h(rR|P>D7~BGV)T+Q=%9snie-!>1DE5w$C%!hx!oN-bLvj_eCnR+Z>jG$v6)DmzIOQk)<Ii95i6nL@c(kS0n6w}Z>LLO@72YT1mUR+&1Lr&HCa;*|=kEdK+sa|U4tSGH>7G>Tjp7}a8tCQiuI9Xhts;Yi@lcF3rk+Cm>{tvDKmWjum?hMi)|?iR}|JGX`m%SE4NFAv9AobgE*smJ)3C5rFu<gYIVO4#pa#?kj4jD)9V8igZ^H&yqs02AR5K2rjZMuEs+Vf*<^9}ix)>@TFx+tMyOQIIMW1O^A&V&J}CTW`xdCq?)8km1kQ>pW6pPxdVHb3emj%_cELcyp9DOcQ6{H3|pIfvKuWqv>F&s{hHfJ2>YZ`n_Re@TLZoExMB(T7U7w1RSEkMfcM&AI!h^k&2nZzKNm@A_G4T4WmdU63JybF_&(&t*QRISIIT_S!2b?#>NK4UV|8oT?lR_Q6;Ux7#tqNL6(F>nwZRr?Iwnii=wLHN>x?v0uv)xhksIsolTMvu@{tDP-0`<VJ+c^I5Zm+_^n}2XcQ=&Y!qV^Mw2=;8jbXrW!LUG?i>zhLv1$Fw)L1iw8izZ8A6jGs#6Ww*C-N}P^})3O_U9HbaaFw8$7@f4;bJ`0}fbtAcD#hlSrLdM5+Z-HcKJ^4~kHCbl4WinR8m=+?|&F*j04gkqfd`NjexKu%zJc4;5&z?jK4nrX`w>NkSjk+1YdiB9{5$-C!H-(pkg5g+_n*R_;4|1~Pjw7KRJ!(@;(qcRq7=E{>N=+?e3acvM9JHcH*w#|^zXDGg~GggHxR*%hA2bl$ZZS<WWPV7#GOjGfx>c$(xfn+LDvv`2q<T|gI>abXZY@2=I1|4o$v7Z835V?|a;Kp+>43n)V`jLU`nBla1G!}J$hA5ouL_7NX{K!v3qY_h5J656bNQ-ACdaql8pGSEhH@MH6_iEO&_h{SlgZZ~851uk&0BW+AVHW@jMv$JP^dvq%-WXn%W5|`tn6UB}vSADrlv?ZeC<D~lxb1aCt1M#gR$`Z}@8?K?ySIgwc;c#Mm?nyY&W8K+bLo^=G)S!e(jI`oe!i5O|wMNmB*lq;yYVb}Nk^WJQM$=jM6tt0DOBoSHr|vL538|Fvy`<8`cGIDp)V+k0Hhew1-)ooMTEc(y!6)gA&Oz#&zRRAJ&VK&L2B%L(8Ji;+A18en>GbxT(9ahqOZjNK_;FJD5?XkY#wcBMkwV$*se2UMgFT=8Ik}~GcQcLO{mwO4GoBei9~$F>58X`*uOYQ4@K0$d*we&>#DaodxFE5yu(2SCSPT@5!o+nsS|y?15+Eu0XhiSvutx}FBhldqxa1fj`Jw}np>;4*1qjT0sF3kL`Q=z!pOlfYZ}OZlPRV7W_QNO@hg={L&~@wVMm1uewJ-{UEpsiBptGGUd)TuqlZ9ohhqM!hc7dS+|8v;O&m{$nG|LxT`a+KHx@UyWL+=~>4~vPdzY{rU35=1Rcb(u1ys<DRKUys)7z4%RjWBU^vIbbMoB=4`=<xq_MRXeC;*Tz=n71?uTvQNt39N|EBsJ^_q4Q++bn?v^<42(HDWw0b_-FC8I`+jlffUcZ_(CLUA6#o)!Zt^E{^oxa*>)i7E?8f%#xTX%GUR4`to9~O_!K!HJLSyl7{ge5w`%z_^cCN_P!)T)aU)wB2yIKlhjBg;jD0+&&H}Ltl0discFLsQ$LP*7I+YWhJFJA*`7Ht<0HaU<ARv<oq~TyJ5=o*kkQ6_VlOAL8hdK=jJ~bkry~u=f$#v(dI4Z%!{skLTEu_Z!DK-{DkBZ@bmwkY;vnAe=IzG#?R1y-A62*cw1*pUc%DN|51<n3QfJ3P9w}|~ED+DO2PWj~6?zRSTrZwNFvJ6*#XjIB`4DSL-@p`KWw*#O~fD&-xMsE-~m8Y|u34e6CQPT*C9rImP&kHVoD-RIF(+%{Y?|JD4pLn=4dLu|aCL`Jb%!~g&(f;;I7z9x3{$Tk2Lb1+J>zj}Xg|zy2vO{dOswP-^UF>47l&DTrryJp9uOSJX$hT1qN$TrX@AeFZ0bZc0exD&zous)=Xd)8EW$5VHbZk#E#5m`nmJUPEn}s4Fnr0^$Z6pPGv`k5ZNQ4yUVd?>w;5$pd*_FIRizigs<9fyFcW(&~CStebNg=D7M*82O@K|rS)8ypQ+M12xbjUej8jei5(EOgcPe=f3eiSp0F72R=ax2cVdqJ3Su;~#lgSk_74Wes8`cP|b-ww2$pRAR1$TwKs8m3?rM<KgfbPR^@6$zwaVVy5rh&n-g7lG7?OLquH?0lbES~UCkaSX{U0R_+$16BzwG34=LD>di<+dE<>4bkrm{Aqh)`kZ<SM&K4K#3I(P7xH)Q$C;A5Xw{HW<)Gl#D-L}Vn}AAXFmpho>=AuG&2E-6S9UBsm2&--s4pMo@)6xWp`%wbHlY9$n`j6jnb~z2<p5`88RXrJeQv7nZMK^0buh$H_p%(L4yMJ$(i6G0i9iVQWZHlsn5osckc}4~eNFT9LVtQKdVYX-V%?yqmc@*K(bjgGy`&HbyYoyPkE*q}P5CDo8%eqHhAt@-j}eF;1MvC)&vg^+Y)gK?;4dt4w(HXJQphH0rs1`~)vQU#HwQ4hP`s<n_<-D?1*nlIR?n+MAgs+F7gr#BVAJ4K!2q|rY7eqb5`B}>9imiRVw)jeXy99iPoKydQgY?%g~<N4#iCkdC0$zVET$5Yw=rKat|_Qi#@Nnwa$Ed@1`&j)1Q=cCr9LgUi1BunuTot=mF}ApG#jtAIcJ3+cXIhz;OCuBn(Z*aw>uGm!p<azyIl_VhYpMmjG3ezJ6LR8lZ{)SAIX}egZQ_=eGV`>UJ&eQ^RV<o*|2svx&Y^?>~H+2cqP+BM@E7u&B@vFD5~+M!41fZ^OR+}J~Jox8R3*EfHFm7dJWPp^v7YKq1FGP0cbcS+jS3o5fsj#y#l3}Pea15d$AK$^{`e*Y|65T_QB^(LRdZYK?ckMkEY2pvi&fA5+BE0;c#0wK57kT&M>e4m}p~PAC(?KmXEHZ!<(spwd=vJFHlpH9!*2<E5U~Av6J!myRsYz@uT%=Dwi-5KTJ{3wc;wZN`g<W1?VovA)R;ATigWgV>0S#09Zd5=;i_ZmYErGsGss^sZ1OEmoWSeQgTT~N{tszBXQ~egdCHxS5iQrSx@Y8Jb^^~_Gi9`&~<DOdO}(@6E)G!-F&nR^M3*tR$2Mjs}*?^SWv;vB$W0HF&ulfb9qASx>#92pYu$ySlNh5*O^O)^g!(qG<q3gh@ED>`}ZsESP09{(EvxU-@PMh+F4x>rjWZrDz3X2QJ#?VX>7WicK#73gVbz!&U_FguTM|eVmCEXv`u<G{!3v~(j4qAe~hnrY^5)@ZB)O-$7&faL3$q&+`5CemV;nD8Y5c79tm~I9F%lyfhI6^7p#sK(!<tMF7uaO^|jPb<0hyg6rov@0IhP+3f%M^pbE=s3_DMkw%Sgl?w$LQE|G47{g5i&F0ulNPw}GV8L-w2RFqH~S~o}SnI?}3L{k2wFj}<)vZzR&+VX#)On>aiY?%Ix?)Yy-wz5ookyz*pkFZm7PYOzujS`j@0+-aX_TRc9Yr|ZwP^cI1V|XasWh-Cwu&Y&{rOXcE%~t06@MrRXH%6p!ZQG~@C{a>vIDN`T3R`888+ye7DNR4-F93<tFp|@lt@9eogfw!E+6?M80ttD~tTevZ0c~W=6_i7fnf)ebd{3PK15+6$pSrHa<x{>bnT*UtvxIRpD(AURt$yXP%b{Q<IhhnMdz2Q@9G};sSt{9K%gP#S%2FYO6iwZwhVJU5-Z2wUM+s!kKO7ZB%1Pq*Csk=qN?3p)fGv5%o=B@0Tlx4}p5lgqy`8@O@wOyHwxA`AJ`@8m3RFw6U)0}r4ZCaMfmVLmQeNR9FA2lsuN1+Z7mz|3hS+na%~pU<!CwdxfyRz#FbR#sqV|WwwDOoB{<9mF1mp$k-NKbGQHLmHBD=(C@_hAGdeJdxK2l(-cZmBvJn5leQ+TPz3^SK!Y|d*42JMA%d>1xPq8M*@65>el^8`7E%2$!v)?`3cIvpU;;I@Vn$y27DO2+~RkQ$Bc-(AUXZiQIX*pv}Mwl?C%kv4;~)|i?(!jDorgP8+{a_zBk@W5Mr3D1(`1~am0nrxh{up5t<0E8QdB?;S~cEF-otoEA(BooO4>d5QVV)PI;XQWW&Dzr|dEjoH<*SzsmaLg*T(4~n9=Ul;b7KZjT+$?!>>i_~{{YEsgUwUXqH#6!~$ZZdgBdI9Qfed-kwQE1_dbm<|tb<HqR-;=A4_Mz!mGo`$k*rMT?ohCBRj}Ce*T@lvQ0`kF9tmaJ8w8h62xd0_OkM9Ny80Khv8X@ki6P*QR_?}gN~ZpSJat7N*gj>R5vSvBS(8%o(|STvYpNm4=cLY-YnYXl-y1zPvZ?5}sPzFHwf>xOj|XEl0JuPdOX0Z-_2-yH<gq0=b5as;(O2S*Q*mVFNjj1urJssIC{Tc9#8VQMr(xouJ5oQ12G0*RxSdtjIWn7Wg|z^xSs1Z*+~NPSvFF0-nU7+}Oq#>WqzEd!izvkul!OwN9)tyKk;YQR8!o7@957LXYk-A&8P}uBCK(98HR}$VdO(6Ar$=LJ)?vj~pdHFdIJSZYcT!RQRE}hgk0dsM#5R|W@+Eb`rIzUq1O*dln_!tE6p|laWN|hZ%y^coBhXDf!mA~VOFiJ)<Z)XK2z9emd#Q-leOr{p;ySk@i^*hwGfqTB;Wz>RC4T-Z9htqBacb4k@8Yh{lnJ+M`rI?pW#w^1X)tF+-NmK&;&ICxNq_hsV-}Ne=-lDyG)x&#<c$s6L&7EMj~5wSHFbiB*$sFD#QGgL$ZeOqVd1xN;}J!?JE`^gsK-?9OOc&z!Ibv3C14(>>9z(QQAfPyLY*CSL}FG268WRRd1qLeZgc6YVu%OtDB%oNfZ6XzWI$q_DnMD&uCXazx&AzpK94sdf_U_O0H42$;gOdhp3qZZ1n~q+gLv_HgLoFh|C4$r9}d!{E=r>ICKAF!XqNgyPalugTN6)cRmnJkqrA-nw`Suq9||vnC#)rbg5C3*WGQsDK&wbnNFz3vUCmysZDM`r7oR^CDx}~9&mJvJ$i?A-O_f^0-_ZVXh9J+_C9ry3!&CL2EQl`p<xOOJjkxH$&GgI3fwMoo&G~U@iVIv9L<0S_C#fzC`T}EJvI>XP#u!w0zHP-8YhmIZ>c?wm$Ot|(c3P3ctKvIaPG<bCY^j08E|I72q%q=rBxIp9^L(6$gdyTz(?M6Rvlp6pjr+xGbO5IRE>rh1=o&|4=y!d=|G}DghbVPt%aECrduZ3`qtXnd*(Ap@EX=sIpg8+h@xWCOXsUXFIPibU+#&R6B+>49JixecrHQ5kgjua8oQ~P_(WEs2`bbKKUU=;NmcdhnT$gjI5O#<DWVA#k=WV~a@^*X)Oi;;fAl&k^lfIQ7s)%31&TZR$>WRAimb@9w*uv{!CE$oqF^Yr#QLCRC6z25=FS<{}!`6J4H+(}*hU`_Z$dfy0|L-2O1hT?hRGW(4Wn}$HhU^kXy=fQr65%?lo6+i!1BHR;fdo#uq1iQBLv?_Dd=i#f%IzuL4PlWGZiLnAk3fIp!G&6zIwrXkJY?zsvJ6~TLulY+QyLvBAFu!;T1ph?QFh+k6^A4ZNex=8V;^k{m61-t9j6saTyzKD8Y<#AC{^OYOeEA$g?q~~aGG2ZmZ)P2dw7U;ym^=BDi^4n2lSU-!m-HgS>px|#{I_%QbVxTLBcx*&?VwxQ6%-rgV&4kJBPdgQiDJi*V6FGL)zOGeC6VQ{sF{XE^fwO05q`QX4(s{z%PKd%~w!Li8*G~{jFqpsJ%@G3q^kmm-(HixXU5_Hj<#^D%`RrzYrFmh6oMhK5LozM@9`KB`!|>h7xd^x=D^YBNgn)$i^FvdQ3OPLccCIGbCqL({IE+GQU%+bIDn$F6>306CpU?QxG(9gVJ=q$UI&eo;}yOpUZ@F(+oLY4EJWc1G#%D3^e<Y<|8p)7~wP)D`GWb>6|Ul6jZLm$Po*hw>b%>z2BzqQmT^Z$v=WFWmmiL%9E&+y-RmzHU0WEAh1?P=@byfaJi#Dd2hqUPK1?!gg8R?Onf5+TfB;d6_&}0Me$1vTMpn~(!Lp=DGpzPj9MOPK;eshXaC=6N3P-x7a1R*Cwau4J5P3+^oUvd?=kVFmLMXrH7kP)vxccgXL*N6ax-+0VvA5QysZEpQYehrM1E+H7qq|&O9Qrd(QC^ZB9hwj{Ww!wY$^{G7hT;&8uTMq0OeHRBGtiHY0Xo^Zk*~ZdyO258%TO=>L$%4W8rgp<~H-lrhr7f=A$n&LdycCut9Qj?B?vP@=(zbi#*h{e{9YH&r$hLhc5Y}?a^x;Uozx(FUOCREh!b#Rv<#t7u}zyXcwvR_9I>p{P|5=n5~Nf$4pL5XL%YQw<;6k*zpcsi+#WzpTV<C663k>3%Mv*ht1i{K+B3YA@d?_ZsZ2FV<?ezq9P}VPD@cubt#YhN4!>&e;9Bsd>B0kBY+%UeHN+I^LlMl)frDZu*ZE#R*m;jimafXlhSWCjU&nLL$zHET^V}KR_5|vRXa}F+z{xMhcwg*c&52^j+#pf5q9Z_i-m1&|G3BI>ljvSgu;`IbAL8N@)6zfhL0dB1{sR|6N%lcNoMMv#NIg=le4-qWV;p{*biT>LctXx9X*fFEKt51UzF7pI1_Z<Wu93gQ%>xaJYYoNHndQKTr7P|0{rwM;Oc_~A~T#(k%fnUCYoPR9UhaUhvwol=Oh@siH7s=8Hx|(nj9=$Cy?zSs6a%FT--2b@kyM1hw{|cFJaromGOc`4J-YLY#4N4<WI&zB87PnC+LxrE|zt?zf{c~-8|jk%DYlgqEUtVrv_GvW+ME?2h0(VK?dO;$v@`uV~j-_)r%Cw=+t=;qWE%{9e5Le9<j(j7rZHu5ipPVn-IW?FK*$wNX#S|?e!H!O!Qj0eFuJi^0rzcilG<kCqtSDvQt!G4hZILoiHcBo>Cx|73*N-*>9c50uPg@gYpx)Lwiv;c>wL|Sy`&Q0!CBb$go;RjHx=4b|-V5K-!&(Wb2?XvS-NoV(utKhh`XVW@1{xOWs^PTWxk?AtvpA@`gO%DK1KXpHJx_me-!&tXq3)s5=UGjfF8BSyunyjj3xeA?k5qsQ@lQJj|)|J5_X3C#6j*Xq~s`uf?%K>MW*6W*q6MYOb%*xqpvUm7zu~uxTyLDY{WK>F6I=yGTc*zzGh#t%3o&S<*Ap>Wb*`f7G50fo=FA16}sF*ydM~p@XwuBXO4Xb*|*e!?4Rt97qB*)CNqHM3jaHh^&`Y>F63<KOn)LL2H8>C95=3wY!#b-4=GVnKOpSUbja;>~vE$hhKNn?CO74Ulij9>O>?G$z33TK2zP*nWY&}WhY-qi^|X$1p`5Q=k&_rb>n!r$;h^rvFPe!F}Iass)pc)rEj88u0<S21i;$B{L=X*|G;ZsT)#-4tB$A9C&F$B`p7_dfQ;?JDq$VSPwbpwnTviyI=r&$jJ{wt+bo+Y{^6mKK5jgXqUi?=`>}$A6NkUG1@g0lfdMIVS|FE9CD$?sz4Ot+djJV2U7&6e1a}nDec&>i9Z1&$BCA4iGu8xaQul`>%S%5&ttP3|T^3(;MFs9+J!I(sgV$(zxMp!$K_mzz#EG+fANE6$Dk4J<G6SK{TR!zH8gLomFsKibxKekQE%gEI_rQWT1JA-TtZbham+APu3VOSrzxg>sceqAZCpC<6WiAxfZ#>gU0nDAs&<K7x-UkK#IaW0I*t4_H#Hi`6{o|3VbExG@fC|Uv(vAkW=7PwTi@X+v&`0b@6rvj#u^gDAn?F4KzHC_TMzzm-J)2DHfSuTdOcbUE`}VlB9^+<V!e9#|z<uU-Bt390D?8M>22v!Y--MCK=MnvX4n?B3ndJ%hpR0e$m^4Ay9_7Av1gebIp*n=*|F_M+N|CP>M%2?0xlYPv1UeR=6GqvjKzT`p1{0m=k7KYA6kWG6o8F2RF80NR$3sYX!<GN#gPRsKf1i=Fj>IESG(s#^`7@$5-q)9n{Zi6hTGy(C9Kr3_=Li&+QYjh~+h12U_}^;Em<hI4-_GnBn*`YqCHyba#?9rjH$Ko*QmiHF{;%o^NUA2ZnOP6i6%Ne2=;m}wqx~I)pk8SN=kDqE%dw4&PH|}gMv8I<hn=OOZP(X~H61>H>FMC&*UTfBWQWv5gr%>+?RyH{v=kDM#m{9iuh73oKsQBpK}Zq|;?pZLP<X5Mz}4u1h0VS()oF?ZCM3D!yG0T)xLczFUw3{)Qvxty_N`TEy<j%$=FEl`lWD8tfv_P={FA1x$tn<ZDNijit{a27Z2d1oY_YM1D&$dZv!xhrfGCi@PL|y|#egd4KMeKywg%DohbuxQF(DH~JjlhEFuJkWy2e(+IlK}IuUSA%zR8Yimf(T&w-w?FK7XPKUA4^2lDC^^=x(aeConAAoGeHW*QWZS7WR8;J!P8O?Vl&<vjKyi5)-B5m8)vJuGjd(7$Jh!$X`~2WTwl)paVgy&lzkUE3(v~x`z}|CViwhqOzc+=JEH`+K%P_-|+#+0%S9Z%1NrgJWEZ1Fz--I1PPh<-fr`xSQWuJZS8;VYT%I|!yXAsf>nY%_lk&&%PKDQ@Qn>V?w(i<jg>Bmno2zs%fntZXzeT#zM;3U1NkP@--v0vNd;`s+!8r+y9yPRdJ+BQ4JTz3>18?#bpG~IAZuDkHFk;Nbgy&5prQ>b8xmqo<*zEO0J?%Ely;xw;A`A2ZcgPEZlEGHIb8m$ql$$4JZaZ7@TRvw&-Wv~mG5Ls`GIc@jh+Flr`^2{XGZpfo6L72QLG05tXVf&aaN7gp1jCphfI+%=Inq3vnoAitpgaP@4i53j20>`DQ)0!r{7H0hIM4l!T45Gk08sc$C`pQkWQ|1^eeLoZGgkBjsfnmB_&k_p{Vdhnn1|QMS5@(*7<kufIr69uydr8V^F9U+AMZ!hzP0WD*SK+*<3xi)`TN^q1mdnBwh@!hJa@+pRbSdJdPUIgvG%bj9#|1!`<1|%la&9i#G9b1j%^ta3W|MD-4p@?8!iisxqwzAqz`TiUj|=x04BbrxI;-i>@x;6?eBv3bMNZ;njj5Fsiog0f!PXdM18r{)ElKH4;mI(aq0A3#P%>*?6DW{B6}@UR)&aV`T4`v;QXJd(nlHpTcczR`}wLO<_aa48NA`4c+idIJwv~({SG%tBCUZG@h1G-|>)8c0sATk_;6V1FO;D($?x*`}Y#iVkR=ju;IfE_BD9{qB%i&rZwWDZ(?&qOyDL^u*+V_V<mB80d=5gS?E)6&yE!Le37-Q^~1okZwx#e8gR9(n#Xb8HeC&M8~NQ3RSn!uOfY#UQA7FV8cTrPgd0RN?Y0&*>8)c^3s1Fc%y?pdmmFd6zg{_V5U%`%LqzHL6l!bx!T$b{8kh=KiUHZCfRN|bH4FEEYB}J6FgTd>#N?vcIGMz#w^4qklFt4RT1`IWq?U7g@gK&WyA;QVpKqeC@JBI(oh>N4vPZl#)5Wk900h687)|x#+Ats6BjP6%uVG}r1>Dy^(70!``JKPBVjvU`Z%gP3?pt4r!nYO%pS2cQdOEfx5|Hhm7}C-2Wt1GP9?sUa@BXPpF2GLOESa$?STYzb8Pke#k>h;fITHe^<j$O=-b1GZSX3Y&MEtC#QSia?G;d2)N0-P+MDgmXhdNi_*IXMgD-^RWEk!f(g&$1m&<lK;F$GmC46Xux5JXVCc}Z|%-7Bj`N&ueD!c-6vnhvV@BzW#2>IqQ#_hdF4ptcl*5p9M_^BmmLuwPz$9pU3>J4Ny=h3zp(ozq_f9V!i;9jV!llSchX0(!OP1b^$OE+PDCc)yMdyb!Sx`^6bw|E;)&U`+k+@klyvMXTUy%cQG1z~szI)|`jdy?jU{oLK-aA{IUOli$zXES`=3=gujZ6H2o3s=PiZ2nB;rjIpN1N>d7@QG2l8EK!8aK}s$7=EwmI*oeb9e<&d_CXpbhmW8DsNc7$XLmCGfIyvl|$vR$yCq#+Qh0HXbFbL1du1*l5#W$|}a^6Bupdg~alkz$;`|Yn{^Iz^~)t3a}IL;*i#wqN!vaEe2k#SZ1kE~#}zGBQ^gG4k>YI#`Ea2Lx{yHD2X4$EZ?UuW~7`>E632@CM5xo{l8rO`&-8#rnzNd;6Xvb$W8Kra5_XOqDpa$qzD6a2=}Tk=+*MY>e;VM|?D*?jJKf49;n-~KoOiR;wtI0SDBJwGB*MQ)^r?KBuIF;%&ObHv$g_+zh0vqqgxssNAyDiU-jSZacze^|nSTb<pSSN*Z5BmZx-cy6lN%J((c^TCBtRqJvG9~j5-0YZtPNP;9oxHi@KI%of@mAchXP9%JKFR$PN1bm-4BL4HDL43vGrE=>16_BGpBDdx3@C6DZ&>w~&x+CS^pcjdjQ}8PcP~-kXMmhoN_pBRHZCol!GuixuLA;ln*p}x0CAj1?9=u~<tYPM?Dhu`+8~4ahIg5FK`u@k9BVy}tttdxiv5AY%9I&1u89Rp3Pd@DUKHM#$AwoRvti<BQqHsk5J{G-jEUa{jTbW`ymszr3#xUgxI*gCmUMiTxSj?ilg=<QX9g!@FY%WjTLLjk~$ph9cSjmEd#+`s#G{Ql!KYpy>atJsFlGP;VPa&A#1QPljJIBDS!2`ju-{I~iF=n3Qw`TGnX9g|71vP_k&_T1HusytV5yvMKu3b0csiT4|S4`w-WxF^hFH?BGyR;2ZZDjNTWZim^Y;0y(+r*#6wrR);<|viG89IdnRmVSM7ov0=^~_*_i1VU};tP3u$;M#xs$tSwoETwX+54*O;&^%ol7g#%SW2X9@6Ci-si$h~y-=PZ3qM}H?TL#Z;nQ2ycC+D`0zAQAY&x|jlmjhb31hFNJ!-<@Xi-zJ)HRflWm>p%@O}(5K0B#Yw0cfVg;5aqS@rJpol@pb9hYa6#q+n>?+e_>VgFVHh6cvOy+Gc7Xa%5C*GpU{{}=eJ#fhF(47hd~DAtf;{fnzTve~DXVewy$AuLjwaTo+8ZS}o2$mW-+kp_0bn5&SbHw*_B?p#p3?5~|nBBt>AYSp6HjvA}xxPu871yVSc`4(rR^ZDH36rwLk$u!!`biIPg2gU-Btrmbt+YR$zX?}T3(<6j6FGGCHrAPGfw_wqR)^7*kXTVySwvCu)LRCT17@di2@pez4+=ySL5tfgsG{#uCplowAGgTPy^kl}x7SXRgAcO^9=u!w%n&dHMB2lZfm5kJU$BK~XTG;T0c(yuRWlV5H`HW(#0jUiQ-iIkj7Q_UPIg`E_jMKkm%ARhP=u7xGfZsNSlA`x0e5IZo2edrwu_A>Qx#ly?FJ(k#vFOy|vk@82hJ?Qv3XsRxZTmlX!C19dAtj$SpSNivqKZ@mC9iiRPwMw_7#hKF|3*|%5>rsoxNYUUyEO8<DCY)Ax40E8UhG03;<MS=wlbjjzTA4md5jyCH@#_28}<6V$4=j=uY+dBk|@o>1Qf;_?Tk~>;FE-Cv^>mwt?PNgcKqY>8_R)8L4lxW>X#GMA~gZr`ilTJZ0k@Nx_Cfa$jN!IjbOA%+yNT-ht+K^&EGCEop|!0>mf-58lTUL5q&vJFX5D|k);(ZALKmsA;7r%_LF5<NrT`q>*Fb`2YRc5f(wk})r@Th!c2k5A)Jqmt<SH40xd7Jxx_@>vwf8~U0p}Z1sJw~pB|<<BbvVrPeFL0y<0Hc_Pfl7jg|w{=k;5V<vB6i4p^k}vBOk8G6~LgzovbtP(?UBn%enC2($zs!yPAd+0oTu#}f6Ggqq6;!6V7;z14*ggVltS{v|`8(jBJ#?+S|F$^#}53oXmCGk5NjTa~Z=MN)d)gZ%|{zsA0eiXC~*pDH=v5!|&{_9y)Wze2vAT!OA@0a|;UktU?c#UEX@q*iJeX*_NUDwSb&7#f9rv}ctj7e!V)_gjoNx;?36mz(q~XYX)eGlMNKoa}E(@)L3VC=TwW@H}N?Mn%J-i-sD*XnGHe@=jutH#GJ_Z~Fh+Tg?7>(?yqpUg}ge>eCNJDK+)*`E-gkvJH;B_JRB%gwXq%#L+gD|4Dbr>&s19^Ip9r^``VfhJ}ns;(}rEk2)~Q<w=Hg%1$K1DHS<1L>WhIa4IG{=9Cu%2pz6Xp}}9`ta31!9blo^x5xA|iV~QaLb^Luc}JLV2_~H_iX2kb)|1;<aHn5y^FinJs*d0zxW4i{fA(3FuNmHIe3MngJRJ}+ajk_R{E7wXV{q*x1vrQq|E|R;AvZIO2wWH4yyR??C_P<in~c@!bj}M6NvwVC_C<f_TZmD0eyV?_;5`s$EDl)Y5cknU=-&Z=8fqS{M#2t65=XZTrmje;lQ5lGM^V#-RLLIbJhKk#7Cw?d!J&5MZh{#O(Qux8{pW7t@9MMR+(nqrI$3Wr9N$m+^Ri4<Oe^PuR(1&;@qCk~MhM7SfoGtg$hLSAXLM?v4HB5kvyQ$mFjI|Zx&yUvdnp@UO!Q(Al)GmppRlmd!wI{zebBZk>fP=E7CU5V8(Pueq2^OAVWgEMokJJDz4PFzl~gu`Zb5s+(C+$FyxfjwH#U?}zZ$ya!~(QW*D6$@pB`oW!SFmcqLe^Jb-Ifi^Y26E4`@!II<a*F7~<~bh!o$x3|Ljq&IJSLXjs|G<!v2JrN$agY#^r_<T%6EXKyO5D~g(yFp)T;<%5`U&k?$_>o#Sz7(g&<a-1}Wxet`n${hsy!cLqGt@4peGG_a@6&qj%^qMFV{+PO#cElU<PHO6?$08or93{v4uaE^mdxe^@f#_ZVW?In2dyrg)OAS`lmU=4HC>p7l`PZA%D%dA0w;&)%Z6R#*NB9HK_~itLME7&Q!sdlc?hwVAFw^->V_!I_%w-j_y!1kW^Y^PT87UDL9wg?;d+Bun6+J|%5b?kGz3&Atg({Lo&!8;RmwzM7Ve*MWO6Av$eo4M1ae*5%PFKp-9_Y1X{3LxXaDSLi4ZmT(xx0}6FjYoO8YN@v53~guplcEOVJTh<lItd;gB4ilnwhl;YO~@Fat<h~Y&xHGhC+1e_2j5awYH7M#2TuTkqc4<Y{kX|LL-Azo-`<=SC@W4tAM~@%(!o(`FwDI5Bb8=lLdAg)>xXHje~cQw_)1!EQ0I31~=77Jg}M)x;TvAT?SE?DiLp#e8{^luGydiREP4}1D?CGtHXkm?Nwq4&y7rYlHppRRh#fBRFyD$i1R^FvpeOH@;+~lx4westc;K4Z9JeBB@r|v{og#2cj_~n-)=c9g-$Ye8x{$LC?)YZ3={l4+ai7c^tSjF;DaS|YFL6PcoKOU90v*`v6J$G6+Csy|DiK04bW8sse*w@_97&%yofpqhDQ^Xn+4&YEO1dOOHi+(!$fk~4cng7I1K^G!eKP72{T>hWzAyM^s7uwOTK!tMD{|}#72<0RTEZ#7oCB!ru*&d{cr@J+bjtU%~Vb$<|}Xo{dD|k0tl6$VF{P(y_PzNDP&ISP*J!+gARRaR-F3IK=QFa-<9eUaFBoA8e|)sSsvX025iC_Y|Sdql)h98(*gw4s^Im-)ngK5(PIVWcK{A0)g)pV<8eUfit&EVHdR>griT$k)03hXdA_to-~#lVh`aNL2Z*SAv!g_~8XIH%JE}}QGUxNqmNmO_3x++o3k%K#!p~Iyz&v=DPb9bV%nVB-KB4(KYIh-J&09rYOi*xWRkYR(<tuFH-U_6U$Wl({W4%QM)J#{9GO4ag@`rJ=vwn)FFa-caRD2{@W`qm_2>eC_ii6lUxvxz0K}cBv6P*eOR0)+Z<V3RsrAQ9Ot{FchSC}3TiKb-LTt3`-1BpeXL{`Kb)>yKFCt^Go5d_C<^gNFT6$o5P?9)*&K?bsjpBbAAWg}42Hhq7PW1Q?Wfx)B;4{Uzfx3~tJxf-d1()RFfvCSdI%H&A}Gt8)b7wNyA`w!nqOTD_2@QQhaYh_}Gv-2V31(qX1BZoBL+K(N6P*!Tnn>LyVf(mD)VK^<^Gw5`bg5ux?pBF1VSu*9SWT;G^XQnEFC~QP2@Tk5-Cgg!e_WX#XggMuXn;wlOLizwEag+c-e`#G{><|Z3q`tf1r8%uL2Z;-2VX7fN&fMZt779Y%j!ivPx3l_c#)T?yNMd#2dpPafE>XaD{&OAgUDbv8<1G4pQMkc1E_L5lFon~Rdw&L65NKPXVnHxDDG?cniVQSb!{J#4#7o`aO?>Tat)ke(7}CrGe-9r)SnfY4*Br`yDKi&eau(5nE<Z6UqS}5048z^MdUo+_V4P5{P>Y?4DdbOpyb>bVpVsBV8bE`przxdO%*6B$(Y^mWSVtp!ZZXVf+5yY9gmla6C)Ziz14O%GWhr>{NI>L#;!#p$m<pXlxw-CPzhng~PfjZsbwLBvU{a+Iseto9gJ8aM_S~xAWb=ZuxF#h~?eQF~%y|Y8Q1vD<$Rwko@F$b%`D#W4#`I#B1XLSQSp>I!fs=&jh9PB|na2kz!Jm=!L3c`E5tSVG60sS}7{^_<rby%lKBCAym>4j-??G!Tk83!GOIF*Rxhy)Jw3mC_)6wi!9q(%!EbKB40GgGTt#FKhjOIl)c8BmdDUJ%{oVI5Ow>HG8g}Tqr_yhshWm-))a9Xp5zxV;78#HF*4Q9hEimEWS=D)P>ZxOe8Osw8y#YPhgMHjD69Puj8>!R1Od{Pg`hMzdL20<yq=qY)k_myBwdjU&kiOIIwQsu*<@d%r*cu+P-Cc7f1Y1xK^O^=#m9aF>F{Pn)z6H)DhRB=11*T6d9uaI=uU5cwvEpT;0hCK-91DyJ}DV}$)De`zzjjX9vyJVY!MmpJgGWcI*FVt=hO|IrihU>#@mf566=VhUDbTbY&c;9rT1RF^;{V=0#n)j#%!lW%m4<xEV{Wl}bMz}4(`;<%Hod^kz_txR7MTP$TsLErZ;40*JFZHq7c^aci{I(US4!%(x77EEV!d{0;L_9!lhja^AG>eiSn=gU^*;72S6^#kh<(lvW0FQniQ8vfxEnvAL$IVAN$T#f?GYrwd9rJ_`rCEqOQOlf;p;J`A3m*wEE4sQ8z8!cfFkQ?V>s4*gO*|*{N1;XOV0EYIFCaL*ICO#-7BCz|vS-2aS?A*Cu12BEV9)Z`tJ{peZ$4W!<hfLk<FX!>Y4e;-EIC{NN*s#@yqpTI5O$E?jr0a}f7a`;W3_=CJk7~hYQ0{Rt}(!1q=p5O^{OiDv}-_Ozn+<?2YFJhZiEOyMDN)mNixo8R`e=?BFhUEj!Tu0nT{zT&Wtp%!5|v&B>?!N3z%SO#90yTQ@|qWA=6jAfI>+qX0<yNk?K4E)j^RsnPNx+DTN{#7wBO*b!+bVCX`#w&t#s|$IN`#T8&u^Y}q~?VVia<O}Fwm_y@h;&Fd3lHi#rxj(>v<6>~%^l{~4-$X;qNUoyBYYiF7`zYX`?ys_Mj%aU#_UZ^E#KwYIk|7$U{4Gm1$5`sO}*iwq(O#pz)AJ7cwdks|$7v-gpu|ESvu^toqO}0X-uP3g-Lc{KE!V#&C?Kz?Dg;I(2Yq}tl)IH<6uPH30-L&%J)-k3zBGA2+KP~p2JrB0m($!d936(D-A%m(TxP2A+PnT?w)DW(U0E^iyp^|tEu+J%;>WYVOYm}{ql97hzOBz4Z))d`=WH!8b_LU)?W`bQnAq9)RKn7dph^%$x+?%3J&rYn$mtnUV(aYs%&O~{JdbgyyXC`bNQa}s~yU{P&1u7-m=%|>aiBqyTvop73mQGgb&HSIxC(?njC9b&eg5S7vG7+~pbYs~5f1rVg2vwRB#{{`o+*h7{3V1M1__f{kv{$KS?Ou-z)i7ZC+oYa<UoN2@)Gm-4lp~@$wi0^2GdmvPcH%x0h<+zc)O{tQM3<os`D7X!yUIawodtM}(8oe$mGxbi#yTibouz#<tO<>XO1(VNmyfnQG$$o{S}3+`?Q|jSZ-0Uj%0KEDVvl;)o5vLmIMD0W-FpUMI@B)>c53h`gC0PjL4aHuxNPkx_M%QG6UM0Q&dCf`^{m5&=a>Gxx3vQOA!Z&n))YGum{-g#Ss%4T))!K4GXLqFwa)tle6s8#nEn8&f(-KY^LKH6M3)G7vAo@HeE7pN=`3RiUw!C{4_x%2sWM*HkVzz;_ud%)H?n&~IsDPHHx}$rt-TjZi9SsnIn*E<JV1|MzqJR;rgfAHn(!J=^xh1)4HJSq@Q!2$eT_mwz`4t5Fe!~p{vI^*eVt=L3XQi;q|O11AW_$Fvgg3Q??Nf$3$*eEQY>UmK%IVmGg+-nFu2Xt?RiFFap+1?n?oZNayA>HeNUT`o@n2ZOSvx9#?)F3i9-j3deaU}vqxx@>$b5~#(+Bkc<snsVip}{#I4>Ue9IzHUiLAwI~lPn!gNSTLX_8G6~e<@5M~Zg<Y^C<%_B7^dI(OU;-bV-VNVw?7bb9<_3=?awpTO{6%N2O42*FKBp3y*;s$_*QX(BFU#1Z0L_&+5c{htI11;u@Sq*L@Z3YZh31i9*=<X1Ea`>!ie(eJ)*c^1f_r_Wt8acJn)cl<-Jz<xG%7vh$vxEeRZJ|kBcRuU_I12g%NPG`UBLMDyo*{fvBpSzDG_FzuV!$o<)%`Hl+yylv%CEO(-YhefocQ*TTK*bd1FX{E%u8-Z{w#o7evq`I0O|jC?R6MCnA1>!UHB(w5(w?6+mb4AJ%+_PG(YZCRk7H~;_-m$&)+1}(c_(bs_?6bOMrB>SfKEiFn(S^fHPo(GLS&L;Vd|&$T7<@)rmid-|jB*1|Yo!p*EiN$KO+#-8c}GN;VGTOt}abul=o$ndcz^pT(rUyY@nwS_gGDzWC<0RQR*2JVZlSSB;HEJAvl&L00G89}_?%2ih<je>3bW7hjM~0s5_)v1v2>>}ed$rH*Ud6i!H?nLZ@$Y=@H(qlS5sGE6_i&Tw$vG!4{i$!Bx<C%J((&@M8ahGzP!1462~_EcB%Fg=?Op$pu}1KpR+3*J@kPhH9KPe5vMS)6Ls#m8?Bh_^2e>6IzG3{dto&8j^lc>Wo@UWMG%LRvgf;jdR11awiwrlW!=S`x*B#@-W%q1JU=O1f+j9i$`Nk_Jt7szWfdK)s1?E_<vI7D^^|UOdfttKLdpCtuiSRDxwnv_^eiyBXIv`VA`x0zXCwyoplWWzJ;Ar>q^K&$l%y&8W{lOj?TAzVdE+uW*wW86JHvHApo?7`^T^cCIvzi8S@g2#ipV22irPj7)2BYw#$-+06uxJQoYUI^_E#7qL9pg%ex`idl3Rb`oX4mEx2N0ek?Z%6fGwtLERKe%Fcv(!S}#8lVkNJH#qP^CV&m&3J5hSLY)@nFN^K?lR7>Uj#;@8YhweG58r(OP-;MVIkV~CA`l$!JYYrc0*Lm(1zd+1Uk~=P4IMA7pO4j8BUZcVXh6DyG$6YAsM)2)xgDqrAsz9R4Up!3G41$@;=y5mDtMI|FsTu4Kcu|aouNj@BVF3PaFBCU==}pZ+N!H<zL6BD$4J5!cPv_?6FWHv3lr)!M(NSfNEFSHcVT}D|gSF!^J8iXb>hmM973HzsLdGYf=!^k))z2*DJp2fO;KUzLf4)7vbUq>2K=!VO8{+{f%%WrV##ydisWJXma#f%IFej8n=Lz4nA+PH8zUul%&B6Sr8?9hZMZ25dHquiJxzmDXDS#mN(<j%1<`rcJYtiF7D%XmN~fZs)#L5ocs)D=pPQqH{NUYanM~3<ZhOb^qBBQ1Ut!5t+Jb%q0<h`{>8GiB`HAujtkBRjT6yayTpxf*YWU0WMmBk{~DyZU+{ftpBp?!wfeoYfC(phEty{h9~OXuweayhc!{F@b}<401{kR78S7s;jG&D;EkGG>j5ThawJvmms?=;sG1BI*y1m*i8DK**ogc_#YmE3euSC)qPKvqc_mkhm3c2-*^6ovQ#zb#WAKM+B!y4>;JpvB@*JkF_52sKmcn(Cg^#u#h6G1fskP4O{L5`y`v?2qnR<{KJ1*VPi+xYhr>@9Fzpr-@c-fTsxYAy<S*fAPtkkg6rE4t|p%(1zqx&<7Mh6Zy%!Rn9#oC6{Ssl&1;AdQFiZ!m)Mtj7CbC$l^v*Pt9<v`N%JssSsqa3B5Z?XV6!={a}mm&b6&LdjMzmY7D(ZkyD>z1kXtigfic_IIe|>ERnu(Qqg7&9k2(C7589)kWy|5A&4;R#x1<WjkCmK`*I=b*FEisZI{yRdDXTARf@kfzH#oJ(cEU7l--$Be7dlQ-wAluyceG^EnB=cwpqW#sB1lSDImFq*X%)WDBD7yyuYgMx4=yoK?+<=NMW?9Q*J@dWO9i@r-U$`9XKsXfOfJj67~k577jjCLn%9ME#(Wn+2UJ8$=nrhWzZQ$hY-idi)s&<FXY~3sY9niyrdpr{b$XZ1FNwao$>0-*HSkB2n0j;J{`CCpk$bRFkzoO**AwkZ3y|#{0`w4biR>8rsxAKwMtX2y!#SfDuSon?M6XF&H}$+Ed*AipDOuX_l9;CGjzSmykd%5dS#%Paa&w-DY^$t~Khj7f0d}{$DpfW=mf+dTE|?h*bgZTdc;WNd1lJl)hkAPARpiKP{eXiOLeB9h0X@8YJm5Wtji}u0_^$)d7ovp0grDFu1grQW(5)cY!Aqc&;;JE|B!g!-_AwtE335AYjJx8EHT5R|~r39mWI3<BSFZf6-ju&1!1Ex~f)H)OH!ac|uVS_J(x|cfcYnPsvnKSex&-o?*rTAm{)r{F=|0<BVdS&OYy4=(qn<eqCUo`}&9_Z+$$GYwQ1EiHv^&W!CFj{_h?MhI{#5P~WQUF(+4G)_f2=j)Reh{!8~eu2}qWq}aEqfR_HJ5Uhspoi5M5b@nMtq%l0~`P$N_F|8zTvWQU5fCGW+9<Z^QdEBU8mWBlucAO{=R4;GKzEX{cxj>7e(W=MbK*UCEbn?+T`NG5hl*q*Ni3V$OQ7GLe;yUGAm>Q&q<JuL3VX6K4-Rg7QMI5*q8xPid22qYo6ut=Mh@d^)i()U~BuvxYqb1EBubG;Q$nztKA%w4N^GPNEp}tq#e*JTPx{ftP?o6u+nvEEKJb2<RayqQG+9=$ESwe+}Sj!5}oDwIxwYbe2RE1J4{Q$LPyr&>T>fZDp32EUmj4wnkAaEwv)fIWJvgw$@rgT)c<`~ke>_9LZ*J&Zq>wSm$?*^N+C|1}1-GCU{iQF2%*iVYm_x18RmId@g!CESAVpxrCNYXhqv?1@CCsM(7WS_sy@|q=8z)8_nF`A5dL%_$P92VuhaglCL1Ov+ZVbTqGy`#JXbEoh02fOrIVw4u$<Rn+Li0le*@Y^@Z)41X;RFhEIHti%Q61sgBX`2deEXaa0fv)^(%Z_OWEZ;%huK!hT{a{sApISwLwn?W}K-wnbpPhS0!Gf07x^Jsl+bbE&8^KqKY!12^-Bw&#u1b~6&;4qzQ)UwI)htBheYJZp5p#9G&y=>+jr|bEz?GSM5uZ*ptz->g<T_bcgaptLv$c8uYKmZpFsTzL<Q854OXEAd26^`RW~l%|PSYK~w``cq3>oj%)tjJde=|tcH}Xqg*3DV_pogdS)shMg!BRYfdmPoPpGf?FAbNjD(^9p`_*8d)8ukanwvqJX6w7jm<0;QjxN{fj>fIxs#rXy(85EP|tny@%le|rPWy5CoT&*bd5^Ds0z3W>T__ZA5)bU)O%+#*~j3BDOmOWjYHbLVh->?<=0&)6Lh`^k3RrR(csgARk1ZHw@y4K;_;Nmpu6jM0W+5B;19dI~{<0?XggLNtX=6j9p6GV)9VndGUIi>-cFRAsNLc6FMpftakzBOc0Mw}k21WK`z0t=s5Yl(m{xorN$AO+8L(2#u6swihxGk_BTk1>nN|D#_hw>qTE@)L_!d1M+~8*x%$hyz?a6fPTPk{8Eg6SMx7r!My7(Z&9p`%`RGquZ1XegXi-_m869p^W6{WKVUxlpiD8!rkxy?0$viJW0^{2Q*hZ6(}=0DF(C0opR^t<qr0u67f^gt~v=lsM=hZI{sn!jClX3+uT`q#}zxm)r`kZN#;2)d{rpfGn`aN1>*a-U|CU<hVVp38v#HlbJIF^a84U$bsq2k_|DPhjJrc+6a#AZu|b`)FGfA+;y;7MY!id)4<@eK#NgGnfMK&89~9nR&)M9pvyGY`m)#&g8I6Z2iDOrQ#(S6eWBd>;_j!Xn<dmp>N2^jp7){k2@^BIVI15-zIbjJi+eaokYVGW)7T0XfDwGZVUwKyH`52`fBR2b9B!!;-(BDvSU>>H(TbnRS4>C6&gHkA&YO?dx8j3pk6TghcT5Gk+UJIi~v_5)$;&=$(DFb152PbEc;$;14SF0+4-Vw%yt#<CvthD3d^&kt)FA++H-dD>GDJ<Sw@iK6AF`PEoyDm!R(vc)|_MJhDPXl!zcbbLi3jA@tq8>_{3}N_0%C(>QE&~P6DZn5)QZT6}1^L2+H5@mXQ1xn>MSgU-Q=2`ur|c5)0^0r49VzH)z@?Rzp+km<k%JL>$_qy;%^sojZG7S%46IQ|)&35jC`E;KY(-Rv)Sy)Q7?HwCSsk?hwUG%9BBOfuelr0a!y%kN>cYXqyI7)_-HaJkA@ya(H?)Qp)jEp-(NeU~D&(5piG>6Z-c&hT#jK_B#FPnwATs^AsUlMgY)&P;&dxFbjc-pZon<ZK6{GC+0t?td(P1~1laoY9ecqDoLcce;h1HzYhDp>Tw%`8@W7HBhuSMXcaJ)hh-XaJ9Xro*>THckJ>5u07%*Ly{{5^Z-#$`y*=?y<~pD`_coViR?KL-iE3vVlqdM}u&m^sZ*AGcZ8$2}Izi*-r;<4?kUPz{fHZl9R6-)$;~VI{i0^30H8=-h*_#w3=yEjpMt0h9t;@skg)dmgG8<%b5iKayidmwkVgqzYlJW^Sv5?!kB0njV`eEp}Bgh+uI**0hR9i@W*^hAq6iVi4}lCf!)s78c3!)|V0@he=aMEpa42_dAqVJ(STtlz*8nU(7h6&ypAihuUOaKnfJB$Cf$^9D+rZl4J&-7Ftsx$pX1kL+s|>M@i7SNPicH{7_BCgF+82Mvy{CE9@$FAjLs^tg3A_?nt3#xl`_Da$oM7SLV_l_TU=)xggQcFaAj8LuLyhG~~1xmxZkAh`4K7Wl3Vj*LHcS^lE}H)Rdd642426_|St9(lvBxfO!x*Qh|=l;CK$r;8;iKvI>c#dNg~iXOWGwA4>-iF4<6~u<>u-L*c^8=aRtgxgg9wjjKjh74@#c7Br1ybWB$>097pxo77t4dFXOl4)L2F2&~yoc$KKDIZ<G5mEiau{Jf$lwfqoG`<dx%>uR~$eFIu+;>-Lju(q>J9ui_rfr19z(US%|%(6jG=ti?-yQ~f#TA?8sZr_gjzDLP=i1Gl!9rfMEfBa{I402e&XP#7^MdG0u)hi(PgxH>NAHwRx8lyNauXTL9T7We7jf^ReoPmg02!7STOWR`gRZlw^{nB0uQN)Ol9=`{nq*czx1#X$=6h7t5W69-orJzgZU5u>P>lK>uR1eoPw{=_wl*KQwdB14CJOC5*PjwyaUEFx+M7fL+mQyBj35zJFU@PmsR1ax~vIs=$*A|CH{~FTYa)IcGVo+qs&})K#Tx>5m00chA$Lz;^c?4s7*2fAW<@Gx1^cF$E$}P*X;@tk*cIj4P$=j;P&#T`XcIhzt>)5tQGJv-EgFB!}AJC94NXBNu@36FCox$sa^+qhfz$Hp$zI%mms?OHr<o#!@6qrJ#p4<W2pMEkY>l0q*Pb~M!Qo{pN$;%Hp-g1uxM&TXIGd9ll&$$%;<!B}M$!+_m5*|JOgW;w}Lb;<9#7`7aZ?9&D0bYKHwr>Qqabz+p-?0T2q4T?@3zG&k0~BRtkJz~htZr0^aalke(2xQyJ`INO%rDko*oq0_F^);k;H@4d5+edG#+WAXIL6~(ek5&aQS<a4B;>EVyO9;g;QP6?QJASW$9iZRefI-DLobu-KuM&nqS<<jm@=)X2{=2@C0GmxsLTA6V@MYyV{*>XpI;UEalQe9(d@mb%$x~4jVd*p{P+908q{7_F{_Ovi5B{KGHFcUUP27<JjXyHRC!$H65<z=4LKsKMHto`lO7>7IDL-BM#t$`V)%o;6Dd{gw&M#Ud6lp?`%S16NeDHnf`3*^s+a0;B7JYF>;etCik+Z_oJGlPqqQAUO<~#S<xR3@nf{t7*An22A516}UO>pruVs;w&-6a9lO{res+S)k4v>UxJdlnsl%A4FkC#xo1Mro|6)-@r2XM85(OIgdcMM@<SiL>HZjITqJ1t_~8Q!PCBnt2I!1w)e!)%-#Oc(L3(NH~JkvH?6ydKfB-TGU^6jusw4LelFpp*8q_H9BsDPHto0ya7bLqCB+wO?ac6{M{(X&mC}!8Ch50cYLCI8%XROgxKBq~)W)n)TJohWre3$%3CaAWDh`bOET}ILR!6t6Ro}v~pe|yduOx`_U|ymGe=N;5kueqJxkF0Pw1ze`io6J(Kh2%9Q5M=t_dNTVRJ$6>F8MM%{YBjCUa3;x8zTBBzQ;zUJ%g@fYYaC%m!@u03<xz)=6W($5Dp?`1}*g)H}hRPUmzNGp@dm4todNom|wTSagA>a@O&bG1@oP~HGo5Vsh`2yg3<<!OQoaX(Pp<X&A57C#a`v~|~r{f>CYGtKtp(kbs{xq^E}Te+9b4hS`+&$dA{y5JVKow^SY{EpGQTD1He_*OF;m+&bsthw5umU{jpl&Y=)Arld~ds1jf(7<daBWKVFiB``HYm-BHaBqn)*9-zP9|~5K#gXYY?aYqbpV`H+yapkZaF$ss)O2ER7<%0;EM@#mVyt#;cL^_3S>SSJ4lcu%aYhWqizXynXcQH)CY~R9GpqXs=;7D;Lmm4E@^~;TCoRuWI8}5(&QQUOy-GGHRD*odSlL`|R>%CPL*?Q#0@<{)%!=S!wp*H>^1tK<OM74pghoWs8kwrXm3Lz#(p_Xo-JVqCs{aQSk9{OwCJE97Bmx$Mb!sQ*z;O`(WxNAtSe1E^mo(;ZOwgmkJK{UyvGx<(S)Jx{Ijume2Ok4m(BBZ)j=*RecOns>46%Or<{-8J(kfyCT+Nk)2SfxztcJ~~TSfDaT}&-x<L`|!-i3|X*(Bo1nX#$K>WP|dJ&y;`rc#W_AyG2+(|tPC^!0JXW5DYG?RFFB4>Bs{GFs-%4A6@Dl^#lTkx;(xLlh&#6sVTaPvxm5)=Ld64AaTGq@7P%$-9s?>-tV~a1bP-_U)z>IY9QY?Cxv%l0u5~G!~*mwPMPWE1tziAo!Y&#mlGVVj*g3c1ZHdE`fK<pDAV?CyhR!A*z#DI%4x@sAJ<>Dagdr=EXiSAoFw!L=iJ;QR3)h9v9jJh>0^_@Sf<xUp|iao7;Gk>;k)P-pWIWxh=od2j_ATr|3Z}Lv?xilbIn;)9XRAxXcUD`lc?XQM{|ki|z$B)|~Q+!;(3cN>qc9R<c?oYrOc`h$e#q^Sea{qAT0%Ifq@$Sp1kF7}V{m=3r|UQ(ETmhb`B|2=x#CROy&7l)?fPe0FBMIy0$1B8nl`lSO1M6`%+8(iN~M8Zc|(a|4QA$m!j{KmhpEY{N^#u2c)_(6Y9L#Ffojr$!k57=EXL{SGdf2~aHG^EIn;r@-$deeeTcgW^-}64p3+%YvF{QwVf<`?aC;nO)?nf3LHGdFHI`f)g3cA?l)QGU!^_82k!K1$$HWrZw_(R8+FGtgV~{hR4i#`s3|VuRvTwm91De40N%!d!-uEu~-$i#e0&-NYre9Uyt<GC9%*VZg#^eoo6vo32`lS@VdCMN!SdnA7fQ(^VMGDKVVQ7-{TOYpt${R{_%n3=gxxrzeAb;Jn!Zo-5E^ri<xCWb#olMqqrW9>v(=E_;aS<j1dNi+E7kYD|pAqMfst~Webm7KC8?n<$z_(<+mu*+>TvcGT^RD$RN9fRqYajsUy|xdu*@~f7!502vI=?zaC~s)aPR?FD#igKpTJj7$_LNWCE)=dIo0q!v+d_@vXK5+d>VQo944C`pKH(I(^8201^8V8&ko@AZYJwt34|j4u$5Fh?(6e|1n~}Z7CJmI*Gnb)AL)i{SZOfO$QH&_#)9j_>>nkdInOD&)$}vu?Zsw^3+pc-9S9IN%RO<1R9ecL>z)&MhTpr18~!xQwt0~EXPw^H=%`RM)qH;hQzV1r0D(Sz~5g0h-V&fU`Z}vm0<aK(S&MPpo5xMZB$5d(u%n-JFRjSHcpiI6hY!|MS4Q`-4bO~saff!)M;jG#XxQ))+3c}as&~1j|qD^hn}f+9^gyu$h1@igO?O4wRV|4z6{e`L>-SiozK9Bnh_!)Ch6rSspdG{>F7eY{%uxwmtdDSJNMC{fW9q}=(l^+T7_T2pFfk6?kHKZ>bm-HSt6CaLw*1=(@E>R1&~WAOGxl=V!1T%tLac(|9li=`>q{BosbjLd;w-xK_f@)phtz{2S2!=UU2Bxp^)03nTho5Ys~M$T-p_tVBY*=a=ZhL$eM&E4pe}wyvqwY-{gds7q`TW?S(;uky;ri^xnmEyi?ieVn1T?#U+B;Uzf^(6bm4?`X<y6v4hsg_<XdlYCbuWpoTD1;$?^>`*eJ|-xhcVNC{UoygbPx&<B?K%H9a^NC9w~Cd;fxw~`KusC{T#331W91L7B{&M`+G)J=d&0f`Y*cE|b_J3KA&G{6iieGGT8${s-&mz7Z7I&`&AaHoB?Gl_bo8PZ+}l`Dry`-}+rsV;I5KwVIRnz!|$=(6d=3xP8afD$R#?O*%1wcs3b%Z(OQWfg@61Zx@>lH$c*aV*r2qT!`Jvb*Mx@5!Ntt}08|zu4wfFWNd5Bh3YD#a(vfc*2~dhQdmUge4^7I{8WV3;onVc6q)3Yw7XruO;JS3oi$aIu@1A<vr8bEafG@4;*umWM7+E>Jah=$e8f^^}GzW9z6tWGu{}7zEn}&`aYM1Qb~^%Q`9nh3SAd0%OG2nadVF#phhD#0asNQ2pcmDC_&5TjKF|<Zf-EVd0IN{B4Kltuomk=gB>uDDT2R@7%1pEml%?nZUPt0Gw;&)5v?e%_3e}qbPaYC5%f}C^vxSH^ieCmzWWYx99=`Z2Ou`DbD8wGwf$r}ZTGRx{x`;obVN)H(+`(>_E$ooK(`cSwtiWwbeaBk|7Pd1xew#w@@UhDQGudx8`)}<H$+8N)>vxvgGdnB$puit@iH5=Lgyy%7a{c7?`aS^BKyWFPC`Cd`&JzdD&>HXz$koXV^B+tv~Khatx8UuDiG#5Kj)Xsj*1V_jPM21doE2GA~;+#?O50D9B|3$tLOt)8A!NICEnR?fMsQ_6rBFl$#}#LyUfl<f_$e2&`DHTpiC4SZ}CG|NJt(-9`LFK7j@=IR}>rwcOdI}0LHMVa~<CK*lfTpyDjB;h~=(jt|Pl4#U9QC_KN0*xGzc6zhjBl&BRLHQWoFC5$tVgD*rmJJv#g^0lcs+9}Knzxlc6;%?D%1j|`Z08d^0eGGtBXSSH;74%d?K?d?CT<Vi8~eqxD>%0%O588BDgIEzVqt0;vZQN+l%RbCTpy8`uLYmUs7ylN+ALIE=wjrsmY7U{EPPD)}BY>fsSPuoy|M2UnDfG9c>Jd6g)zSd?|2WTMsi_#~OZ(paXj-4bPdb$eWF&214FEVSpnsE_U*yrt*51RjvBMFR;A_Vp+lj#_!_DWOLN#&A}K4MM;lQrJ`eC{;^+)IC;YT)KUu=s+9(;!Z_Kn*UMkNqaJP|r^f`LY`lXNUUc8EzP2E!S%)aqsMC@l`Z7yVdpt6K2%ZhP#(tEKkgJ`T=z;a6!miUb`P=!)@q=jB^TH2Gt-O1FZ%BM9SlWXC7Q?#i&@9Grmq4To3in_B@9q5jdU@U2M^6rW{N1a#j!0ZE5<u98`U}XN*Q{_5OYcWwc%Ki7eo#(|ff;-3jk*ERXG<6Wn+?pu44ce=Pet@a}P!AZK^}6@!J3NO%dIkPZxeqKqQPsAmQJa+7N8(v;<yS@0M~mi9msZGF$*zP_PypfOQJK~~Y%*2b*ML8)_`w3N*Kwog@QbIt@cJn6#VHSrs2%d@g#lfOUP$S;OL*Ypv7-P82l`QbFuPD3NQx~-yTE9`Bml!!&+fs6>`&mj+Bi4HGTK>EyAY4kZ?O5lM@-bk9c?-T^C-Q+7!H(MNW-0YG*nuB+go9^=9AAFP2MJOA>5q?{^CDWGDEB%f<nR-=)Cg4?AsSwj_#OnjZ2=P6nM?;AyLh*DC_W)Wm7tA5rey3;CG4co_NY4apc3?LtWY&hkp#*vCfE1Nc4hmRSzA`7ly>mbW)gi@|YbM6FiPsR%F;|V@IIm1ykvLhu8HgV?K1sLRL`yoJ*TeZR_dcAi?#{VXUQ~#MDS#iEDZy4kLhy|Kd)5d#Sx)Jxh|kl<Hnd*nQBrLv0dL_emW7zh`4-m(eY!Mce!XE-gW0wUvSpGu;>fP${{`=Qwv$&^^)0vNat?o$(9HUYERAG3cYz9C)Ii9PKi^JQ9vG<MOHom>UA{bJc<2EUpl)g|DwbuewVj}~2`<D>co^{MWP53q&y?nsG`{JpGp|u@noL_odUJ#oI5MtV{V(~9g<T=qQ|yiTk9&8dQ}Dwst_d9;XP4q%_Y_^eot<cm_!=7a%P=_+G{{AX7vCirj2r>_27MhJP)m|R4l|9T)ih|pq=Qg}wPi)hO61sg=w@bS4c!6G0mlJBk?l-cA%h0VWhC1xfIVE5KJ*5z7FiJ?nn8wSWGuHddgL_ijGhinI0l#4f*9t7;6PxhBq}1K#u78KsJBUwb6Jkqt~{eROx`;|A}B&7ESSxOLq*zsRPWOd6T%5KLPe_e-f-d!9lIEgEbSp$CnGYf=?qxl>>`A*x<on`H_#poqp4=N2@xBILu`;x_vIvk0%)znl=oV1DmTOg%2e!vgmhRKT_2sIc?E)hgJ;eehqeu>2%8BWG~xgWh(tt!ROmot4*zuOs}f2w5akexjwj57T3T)=EuWC#Bjz^^iy#Ub1T|Ki>56EL+<z#~BnmEgDvdNoqf_DVfdGL3Xb_%fq1=ZJ3Ck1O6W`fi;${!QBX$gxLWI&C6Eb5H0ss(5e8B@O!OZ{~!Rg|4gLKq+ts(M)6^meLD_@;+zk)c#2q+<Iff95*kB?NsgzZWb^}88IgEL7GhC2}&*$LUlzVxw<r#eFVn;g@;UuaAm$svNGU^u7>i64#jK^_*M00f9-*9JO-Mb#|1<50(0V=P-9pL|r<I(QzAf;yOhve*IyaP=X--zhYc1NHMI%wvUxDU)A0o8X^&h`7?xst}qjX0%WRfk5bi5KLSVb-=g=)^xHhg?swNBqB3;g;mo;bRjZ;IAJKtc_=fSL)yI++d-j+PtK3<yNIghuOx)DbTDS^B#4W|$VDVR#X^N#@OVmQBt8BYUWeV36^kO6ZRH}gKtgtji`fuiEHS=L2(dvb&f-2N7ST99{(Xd)gv!D>Gp5H^m_{SeS#d;yX1QF>%b1JJw{<TUnJPAkAi=?K%nz$)D)b;&ho8zq&HqD=ELXMgL?!;s1Rch}e_Tfv;gO9H(h0Z*j{3xH;zt$wj_a^6C=g$~)ulyn)li4fa{L}4Xrw%|ZsxNO776;K98=t|hz$x1*$FXCg9}Wt3E~9aBitszOIU~(L>w?!#r>h0n@!XWJ@@q*vcw&B+uuA04Hff|i2mX~GsG(5g*hQAmjc%biy4rnmlh_3GYN~t>DXaTck-2Jqn9?OF*%GP6R`p@WEC=2g)<YS)rf*fb%Q(;+#y_60v(KogA+T^S&_x`f6Su{`(7D56zB=#ejuh0GphaW;Tl?YU+au<I9F;HvD~rH$jNNVYKlFgLwbEHGAt*8fg-%8g92haHv6)Oryfnu#VO)sZ2$qnqmKJb@e?ZKGSXKWLi~-+q@1Yz7+;kME5w<6Plc4X_G|c<=s!#vBw`G6cQT^*w8(nq(yt{`J!C$?G7%P(CNYWb@UVl|(S(=~hB&CnUj;`bxe>EN!b~Gcp3zi82nmx}7^tA3=~zMPaYNj?yJ+Wx*}vYKe+p{OnE4(tr=}CypqL1EEHWR9^p{@S(KUf_5yec4d!{kq<u1<$L`&qg%K5ua6=YzGUnGglRK49}(&7=Kn~<4mBUq444$b{$MN)~%OpzMB#>P`NYf|9^YrLgg>O+(##}M0czYe;yzv6sPikUeo!%%2wmmp>q;AKjPWXdjfdCcrXc#ITzGNDD(*pBeH$J5R`XhRfy*$k-$$_O5`0x@MQXD=e<v|l^^Z2D_hxxA2}JVutxcuI&IK9G(n1DyQ~oN{kWP@YM<GEXj>?}p;5JvZj`8jiZ&D6t@+2tgSl(lGZKY|g~gELct}AzG6lL)72)4(*w`YfOY?{|8EWF7pRG(tX!U2}x&CVi4(uxWN<7iArI|ae4zD#2FK!MrbK7gno#qO#@vACCLgIET&Kwy#JCU3JDbYqh#Nm<V^Mi#ZmXhSBJu%HeRTh**ugBNf2?bB^SdG44xSXf#MB^kt6fJkE9qg2-eppE2AJaFL}tsV_E!~N0=z`r(&Q)Ml2KTY$_3CK1b6EZ7i_zF38v)@<BZ7|Cl4CNdL+n*QgQ5%(jgoDudIjzEy@pkHcd>hSh}kA2xmc()OY%@DZ-CU!bNSV0*38D?IAu(*07$1W{1SG3Dw#bCHlfFhU{I&<;Q5{7RTCf=6{YmJA0)(7yuvzJU^MLU>oo5s5eE5=0TAH2WarP&`ALpP%0@d{w=V*n-ni3!kY%T!q9MvW<jdr&!KK`3d2Wlsp=G5QdquA`lrT<c~53N*G?1i-nX4lW2wE5r>0jk;>R04%fAC9YhgoipAT7^&0b@HIBfR9jlYhjE44qsHjNHv^v!X$t={Wu*V;n`fVj<+Qy>WqDfjtOhoiXs_em&rJ;D$lkgyD@FYmYevg=vu?`-IucMh*h>~GUFhiNl8GO2&jNPsuh{6d?Wgzwr!7vRIQF)=UCYXhx=x+|^s0+Esw}=SORfa_|TBJYBg2~A8os3XuVaa7fnW<K3tW%L7pMvHcDh&>Y5)dJXO!6%J5p>8jc6sI<lIUy^GYhc`C88fX(@WKS^)QWps3dJoY|IG?v$O#K6a|XG$TU$TEdt0q6yZmdpPGk_!*XC;2#v#Viea#bWDKAH0000$0LG?z;YhW{;y{zox)wm!XMTUmar|Yh3&a9Nhj+`0DdCLpEBwxME&0$0*1fltN8xwJwVNjl@weN*>1B2s!bh&F{q#(6=SnJC#d31984Zw6pti8fXa^eyV$;i9sNz7(&z}enwM4<29gnVQPEj3CWhCI2yA@F4c&1gc<hNo~tFl7kn>r-{pOEek+<CakYQPG*g*O>5<OQpup-L7p)Y#)43}pIupK_6J=>8aW-}f0kNfWyB58X)5z|aST5;5{qEumppoS9S^c-4r|u0A-z>{wG;SL+peMOBSZwxi#hI6GmYHzASop)jxPHozmltO9=PC=RB`8TdoBtPl@=z~q@1j6&?FdJbG9ws$a;eXJ7Y|CvCPHm0Ah$t(pRvL_;2SAHpTHKa0M88x$NnU9TNl``RH3$e=xj+2Uqrw+kV!<j=+qHeA|eSt>zmBgj&0?3s=Dv14$h5<~2s#6M!%=?b;7;ti`&tlowM|MIh@WRhbzwK)nDu7$W<Ah?ebRh0934Upsi%UNT{azqtoOLF3mfTPedS&3??3tQKWA>fkH#fn*a`+hW;Hn|_k<i%*?S4Fg5%x)Wo7kxXO3nF#9O`HRsCap!&vs{RZkeFKL;~*MPPhODP)#I1`XY@zw3ezo?O4>VL5*SINIhIQBXco8C<v25uFrNRWY4t7x@vcnQS>z`a|AECgCyXTcfL;2;CmGmiz+!!M5+0BraDvR@+;{tDX*wAKFhS}i&aS8*QGzQ$C%&329Bk0>MAA3e(C3TNz##<#0RSaA7e5BggA{7ys^VuAn8vxu=(JPJOyYJx;^nCY(`}uK_a(=4@<@>1vxlyepGBmZTe$tz~qVEjmq@g>utqD0==-8mEAyvg>Q^}!WmEpm}2pKb+qPK+cehE0DUr)FTsd|$1sL?t3xNbn(Uj1UhvF2f)QA&_LwSOfAt*0^TjGLm>=9IP}>ID%3=bF0p=TuL2%h$yD>QdA*;zCjYfs!w`WK(%n&eTbU>wT!}|jKe-Ieqsm-C?;n@Zj<!b-Z;5@IQ{lz8(87)8m)RFheo;WG(FH;=1rNg1>gw1FKv)8Urtr;4|ZZzz9G#l_KUB%boYD-E^^4-5x(@;lET{$u|dc8hbm;LQeLvHNX5D|yibX?=~6_KDWE`;on<ujrY@j=8GL7?=V1XZO2QtzfP(ScYgo`ZUiMxLY5v0&aRqaB9p?AZv^tER&%63??BWh2r=$`XtSD?O`f`xc<1i2?B&9PyMsI0}NZKnBuC1Po2GZ@5qTjCNALA5ZiIL`eiW1PeA8y9oa87d&wWit5WcAWt@@#9u#t7wvUvDPpY-|2QQJ>93(4BF4iia1W$?ILt`0Tn@@ic}E#-*r!I1C#ff5jE)~&9^N6Wclru-=$s^@Q^*+$b-blgk`Lq|Xb9PE6%~|G<rzB0CZIja3sLOMA3oiMe~cJ3*`LZ6k_eQFVkW3|+M&jc8nIWcp?vzby$}t6n^%DVzRtWgB~U+&yFVZj%_+znh+_DzPy!DGVcKvyw&<zJCrvMIF(z8Q@`6XDxx=V|h|Gipjm?TCbDN~w8jN^u)7zKQ#fvb}80Z7dw*;^BHU9E0NqdfQMLM7buODvXV!^CxlF)}mhV9UMF?|<_OJ2P5#>5Q^E#IZT4MuV4TtBZ;nZRjp*$80!??Lwa>J<%wH=xWSBOvYtr;0_3dOI=c0g{kbRpG7PjNNMEV$=vAi;;<v)lI=?jFv`|@Kbd|9*AtJfToQ&olq3q_b2(N#DN%NcZ6}K<q5qGQfcF$Ne~j-4m}RzM{dygzbV4u7lp$<S4$&eU`&IOc<Oq1ZZ@1eqS|;p+hiRJta{2;85F~5Fd)T-R+8T>M&s06=4yh-0EWG(Lm8uL{{h57QgNHX8KeVm;Okzmx6h^k9X;pidh*~~>q-2j(^?WHpa}xiEoG$5`q;7?UE=``vyOoifs9f(ox2y}yw=j85r2qrQ3NUzfC)Ary6)^7a*FqD(55u_fN?@lJaDh4n99YMYR%Uh&6Ai2+RSKwN&tRw+mFh`U@r<9MJK<aH^&Jx`i&y;m;%LfEZ{bd!4~1hxe%60xT53Nkk0~GdDsoSVVHqDGLO^v*q$o6$c1KDZO5RJFd~<w-C?|Au5z*KZ3PJgC_J`c9J?0)`5JtY+g-BiyZ$whrqFs$yn%b|BU*oh51gfDt<lDERBwRqPj_;e=ypj*%#KuN4PfoqHd02o_y>?>79>Ry9YA}Ivj%7p99rohE@E65FlC>o?=7~1_h?6cs%v$8?>MTPZwT(Dv2fJ(N^6|jxqtfyc3W!5N~AwcAHXF=2QbfEDWs2HHv>D=58HwSz*HawiorsCk9E{wn-!tI&Nm~y_B1;G6nT*YojO&H=;2~c0EH-ec<qGB(-#i=Th4J_@_RE#cjv<MhK3j;i&HCdL`no#(ZFJQ2Y9uV_4o4BNW@=8U@%dd{kV(DNu7e@*bMZ2ET`bA@z7`QxL@)JiQB6cO1R`&NR6-(Mwl8^Ok(dE8_+G%_;M8wjpz<Dr&W_$uL)|2nZVmj2joS0%CWYXWssJ^S_vD_aKetV2I+HNm6m8|(5u=CM|xH!h@ylbmG)x(I){(d4x_O!QK!rnerV32qr$uXiY_;<Eq+<Qg898$Oy$Q5oVp5CjuVuknrtaeg1_@v3eBee$<#g)lP_K}AeHDA{&1#u<_Mvz0tjK(ltdkNKhJ0PITerU8I9|`0S*_u_XD5<WVLCCGyN0bJ=?FAUx1k+sy1Fgx~N#(-NgG6W#TJ*#Wg}q6j#9PB5N>{zk)7H2Vpy-x>~rC?6qkyg!BCB5xt93TjIdr9{jt&kRGS!`&1OtUh+%B5`TPgLMld*yC=WkDF4;d`H?xu^Y}$wTLB}|gA&l21Oz_gQu^PTH!Q!_Xfj30X5g^<4UYi}Vm;|Yp~n8k=M*@4MSbP%c&~g9I_?AF>7F+=k5Ri!QV=8%-ouqaLwD;wz-o_$WSdbvc`#dmJp;p;GuV$+&#kI(_qmkfFd%%rLZ$?)cE+#G>wA8+yyn+M_A-3;ce$|+Le^|yyK7Hur0cqox7r{DWDm`84~kt7hWHaiv3B$Y0l|EIwS?nDW{iSnUB^#@s1E|{_i6bI^C@<^4?D1LK47l+^SXvWH*c!|5^Qn3kxU3g?`Tbml4@HG4lI1wzj2^!R%;;aTHC*4or1@9fKGUHGph`h8xS-L1jVsks(KBbs{?gc;MZy^jup|UxCL*H?YmDYai4JmpAe@CZMV<lv_YfOXWBD~rIZ>|q|eZT@7PAbth`*ZMF(LM8R%$V)cN(@KWTy`_Sa2f#^V+Mr_)s1-I$otqldl32h~G-T?z_WnWk2n?~>^K(p-pNUci&o*v|W`SOWVc$gG5r@|s$lVqCIz`>ZiEFlg)z>^no%Vk@_VOxHSa3l6c*@OpKCS6#va7SdlQtTA>9-UZ-wMf*-!ivSA$c6M3onCGCs!mjYh`+pOFJ0dT|67zfQ{ipE?A~$c1rp1gu*nNjG&uoIF?5I0;2ipk5n!*DSZtS2GToo!3s&iyM;<qB%briP+>Gqad)-Pk0qOUInio*7aj597dg7hXjW%whQ*DPHji#kMsR_`m{vI>n($}kA893Jc|o9N{W7U?hNMEdMs4RzqRtUJU>C8UWHr0Q4oXqf*zBV~Uv5iIUbV&Ch(BZ!7kU6d-{2&Gdx-Y(;?uKbYbl{%@@F1&9j>%c$LQmq;8*5-*7Lb$Hp4B`xRlS}0n%`19`Lh=_Ehz}|H%p#H#b|LPRCDs1$79GtU)YV)+u(;O6O@B~H;FTsFgcq`LTPZsAPBspbGo-`g?ES{$B$Gx)L*_&^1-UNJq6CH`{?ilUW3bo)>v9FSu+%`!`1tE0?Otyj%@e~Fro`2c5AuyqU{h;ZA>bb<LK{clFf+JDw-C}E;p+o;hY#7Jq)sKpCSeUxzw3DK*9uTC3AFgfLr)VNJ;N=E0UVeRq5gB4O=Y7WszC?=_Is09b{rqd@oOA7WKb_hUc92csc1|V(LQL2sFj*q))%D57JTDJ5EiY)6OIC#V3m8?2MO~k9c6zh`S`9>+|l~qzS66Q5!d_7ulG%M?JVxaSh{P$Z;fa(OVSYAvB^~Vcb)PX0hbMla>0FaZKD9%Y0Ks6;D{kgZu#3WmL#u>bQ3sn$F<Ed<cn~#QSwz$vQK6!$?Z-fYg%0=L_K#kGd@L7gafYbxFU^;xSEK8_c6yr3Wc_)p+$sn^72!4i7GaQZX2}y_X{eG^1TaYz5{c|_z0M&+E0`VUf1TA3`(3F`}?y6n#icCe(mx@ZO5aAS#Nb^LKDW|vZNDb$e@&UWM>p@TVtcQhhYbDM1@*BS{jQ2uX;yd5ww6~pmaLoZzy|r={&p7*yr?(9h)i799DBZey}^2XEWVb(b+s=V5n$L$Y@+Yq;~+)vN|v@I&p?l$LB3OIt*nNe-w;s3gr|ThK(HZN$Yfx!8=8%`R52XhMy#Gu=fhE71%T7Z>R?sm4Oc!M}*@eBTPjz{!oTgj7`vZN4{PAtd5F^l4i|0(tM>k3^d;P(9_98xEYE$j8?F$W+NxO?=zm&CK^I^eVP;1i8&RDf{9>9=x4N0<0}<)QoBb)ce1si8j<FkddVl-Gmq8*I*v;t0Mq@^2_m^10rPm#(D0hk-2T3%;H!-FjJH}RzW)p$B4Ek$S0MZgwSP=!16XTzy@<>3rJg8_#K|C$A!{%N47w>6tOF&g&?$HXF@$9zSlLRUbRWS~YEL}csvi@R$BUMjrK^v={3CIgN-+5Rgtx3)s~i307t#0DUZ;g^!9#$(TmZ<x)@qE&lGi=(Tp6(B-=T{9Gr<hQNm@+wM%GCgnZGJr`}DkL6({f-qzD)d-?aMABMvhs>>kc|*5mV!_}v}pfk6jtVQ@CC<pJ9g8Bzd`yeLxty~liEt^^WQsrHMR9ol+gBwPNgC$DTcfJ%uDnOYEIu~YKtV9jAj)ak1x`|ZzjdS*$*J_j4f>g)IXENqD@y+Sh*Wus}3igE$P{0*UE*dsouE;C!pm<l{CAfd0c3YY4LG0}U7+ew_wx0wW^-v~r3%Ez!|qa7Yvs)IB@dJ1}k3wH$mIlXr6u*Ecv9*Y-C69B|tyEO2z;isLf(&j>zn1YmyrOjvduw*5%3xv~}p&}#)PeC&>MUsaI=e>ej-A4REU5?I2bVY@i_Q6Bd+od4UHk#tx><)OXb|LIpMN{t7jM6-6<ps&`Yq(14K+n>H6s;mTL>~g4Ms!cQl`kEvv?Evj8|+)G)W-2P9!o0oYcS~C?72S>*lA%*RKuqd{`e(zCY9|h3#Vs_pKrLol1YOEo;*#o!UBNNN&7$9qFdM~FE}3{s&796@#njHu7>#k9U0D`7x3eUv+S`#oHNKE%NF99Mgif4DQv*m7BUI)H0GRlfGDlg<8ySE!SM@-rvJg0DLT?&D5f_80FK}d_=!>iF_#c@fqqD){h&`DfaW06DC90(U35Uy-;Yhe)~+;q2>=Aa&#eE7a=Dx^rZmSPEkGqt0h?1;2$XULDq2a$B`i&K85_u~0Wjsl$f^S|nOn)vJ98k0gnt21dS997og!+~p&cp6@EGpj18ZhFaxG2x7pQ7`uaxZlr7Jc%uiJ|+&)VAWkswzc3jpib9&E)z7{=4#MCSm~y>+lWpGt&HVZuVMWPSSw_&D<f%e}@g6ZD-0jDDOPVG8pEjI@CG(xwJvfc*P)l3_*xaRdQSk+hFwI)gv<35vk_2Fc`$4~mXoRBR?VNIyNt%1p@V8wzd&ma@d`zw+NdTpSU^8zI))<7zcmz$ZfH2@fL`-Ys8=1<_-;YhT#0utjm;+Y~|@*>Q-_TVk34GQzX|SJf7ahPWz3RVFFACXO=t=&zIpf)fmO`QZ3K-PDiEoaGcw>`pfioHei_d!k{7dyl;JA@%$(a-b;hLLf`9f1)3>&)hs;Ktwir*(q(;+Sq{D8eov6Zl|}X^I`Lu_ip|Ni<}J@HK5ioo@ut?6n~{0FY89iCdqr+Ek6hlGkDGHDsfLhk;*G~3oNzOC;S}bDv&#}t3<YAFl>q9yHB0;7jd9;dh#e2kDKu}&DkpS9^y4@G+dI&SN2AYd@|bk^{AgNjmo;ykuw)00pBTjZOY#_Vs79Oq1&7g^r(Zg_Rwexe>bMZ^d?*5*2VaKi0T5M0EZUHx|&7aUuJ;Y>_A<vR8JItx*Kj%>Jg0z=zaJei9+KLl{X0Iug*e9IVY@w{kcDxNjQkBWKd8oPN3}`8iresEByv=C^Zwg-#f!6{h@2{4r*jOXDz@ze<wX2W57z+d3At)ooi#h*%y!(OaM}*0FytXUlJH@7aRcVl(Xc$cQQ&2?mm)FKUw-la-pq<vJ{+~C#GIi@+6}S@vkS7L}2;5XdWWI&_sYWyI|TT7s?fW9Vm_#8V9Cll=HDk=2A}=?Qi<Y6UyFo$^bY<!TF9l%`8o!+#01Bg5b{3zx4KAB~1sRCt;$9soiaoZLue1Q4SkC=uPn{py0>*?(|d?K&bIZyCn2SbG&^Fs?h+ZhUkfIW>7mjTLv!@<(9KFP|mGHp@h2Cp85o)I-cDy=PfuQ)<+`l31J3`sO@rS9KzG`7G|9|X^xTqw`mHS#DXiT$V7W-mHtTOh-vmLenS(MQL#bx;UW_h+c1EWYHi%-t9CzVy(JK&cq`D9E=SisI&kU!4N69PD*h#8?}dufhHZ>ex$xbJU*%W5qd~8cN7z6a`7AHPOO>!+1Ru#~zxbqC<20ugIgw7-OR8fheOT@vY+knV0Z+9DdGxfL_}$$sC$`R9Hx*h47U6qLz-`|Z$&BT?V?JhK_3Vnm`kMnhy?DW;5UfSa$>1D_Mf{vRB+M6q?zwxjNnSq|X%szTs1#8A@kB6(Tm;LN=!b1(TKP#(xr<i^vU~1Y#1SUqR=S8y0Rg11jo@!%_{WIL^Rt**ngHgt)FkeIU6`mW%B3e#ZZo3fWCSt})!g<=;_h}<dY*<ynT4&tK7_8sD@_wUYq!{7Sq{52e8>aZm?+Wul7o3DEm3s-<E_=wU<W>a_TsLdx<qrLfVq&<ei(ZKT|XF1zpL%WGfHW@iKQ?}e&Y)m5HD`YjD3AUNV2;M*6wd(2Q9e#0)~4mP!?W_V33p2nHgd0SY<4-O<)t}!cN8|BK?>@u4(&Bj4A5i{+56m)jJa&6JLxQ)Atvz!S$>InfI-+o|>A<c3Tx6VFXn_`C^p6z|7gR4<HCg>w&v9avR2XlPK$<k&^{^I*7u(1{OkarA?M&zW&*EGJ)vq;BvUd;cq+^u<H}Xk?=3Wc3%!*M_qRG%pN22h&j><{X@LCZ5Qnw5k6;*IIqODoBRZ@%p!>O1IBXaR(fz|^o(FcSH1wb<U-+$11jy1NP_gT0iOL(uKT|UBrZ2qn*L}4{_GP6J)>Upu+8)H(v4<@3fP?E0Ui)Sc{p7=@^>p{IxT_3=L2)9!%qcSIoaVv=q`ly0ZOo6>hYv{96XCZfodu!XGWsjaMR$ZUsY{-8>gIlRlLAW+`rlp(Th7&S!^*D+<o$b?<ZER9m!8Lc7?hm0x4{meR|NNteBwbyUjY`pj<++O5^zP%dU8PbP;#yM}P?#sk~b_m7Zb9VT8for`F?U+<GB-=Fa@$9r|?xJus;{rivYfd%qjLj(&<%7B?8~(dMT?Fzd}_!Qh!{ZQnQ+?{P5_DOa=O{bVL$Y74mIyRz@nDkj}}pcpMWnuLaIfer1mD!dU`dJFaL6pMM;o6@K%+WDyaRMy2_ZUYvP7$<K2StI2N&IDcztbUc9uv*Y5$!C0+h#XC8xeymo65jfgi(rgz3IHX7mcKe~86+<&*!Um5ARo32;|M&F%WXevwat@Nx7^7q8qu}7ia0b2H&@He?)AqaAUA_)15FPQL53EiK0wINz(7pYwIA`H9<M+%p%Z;vAanv}*{zJLPi~H`!ibKE3CphyqtDHP)^>6Q^wlNPSKm9M+?0ju45)rX;Fc-4f(|TpL^RpXHJ=V_!nYc!B0<K3GUxzOVs;WA+ZZ({wv8?~-3UAY%hV^d-L%~TDL+XH0f!b#xkTJX2ip^8wGUJ=UbIM(A&e4&Kw@SjQn5c!1xB`(*2Sm;P%2))^(1Pq@e4bGDA76oWlD)wX*dD9vtd>ynnRTipH6Os1?dg$-g=Yx{PxM${CJ5+!YVWhgEo#`(Te={z?yfS+Lqho9IGZW^D*C%o8rPM31UT$<XnH#NQKS;I7q@F?s#UIsHAau+~_ki9nt^O@b}MVqn&v8wZgL)IwhXQiwG+CLIW+5{ec2}mfIaL2$#_k*DyOO39kk1=*VNrXyS}3Q`+Qt%T&$`cYf=%pzz!Ti@2y=cP&zs$J+V40{C&<yz%kC1|uk&f+y2@)^U$pDc?5xJwa5{S35gyBl};1giqqWi+-uY-6ioI(F&1(yz~ok8L;7qPunfovKK@=Yk11Y+no!;4Im)<T(%lWiaI_J#sEvYzfu@w$kwP07_dZrf+)|5U{ihgk=bb@aC_JQST>Ec0Rk_0wPMet2xabQ1wGcV2WdI5ATVK!>q8`lUs}*Id+I|cB0OYcCOTySUsh08N}cnqD%dhUp`2x9pFajnIf{^VYOJLy)e1z%2B-TsG1l)WjqJW+j`<wvrXpo4|9hZ+?*Q0_Fd!S5?6RM-A{NhxCYcq8XG1??$mxpeE7{b1MYqhP0_NEC(T`7$xh0{T1zH_3=r3CqqkrOLv+Gsq_@6eTT=FFkdVSzR8fQMcq-UWQtpRe_a3R%i419U2nqxY8fYb8|AzUzxwuauh>{ho8$Ll3Hy+kPmfd9u&m#EWrtro=HxN8yO!9#}g_SG6>f>qv_sZ0S&grL$I92*jyGri#{fr<$P$EV-W{yecPhhp6cL9T5d7hDp?{07ms1x&`$hzaOnE3^fMc_R?7?cC&zxY})rO0N@lIkY{jvW_@JJ6;#ojP3EZsftXnev<$Y?#PW{1PnzAGn!Fa`}ylONS$b7C7n7v5i@TP$qrtwQ|;EzM^aO60n@8A#@DTDx@F!lzJ^$_CM(LqapDe4_NO8-ALFa#ETQwBXA-G1EKbu_#oB2eLO(2#-?KXh_VK!zP=3-52i;^fcWeYxoE|>@;1|k_?ttRI#KOCFqVCi11w-sEyCh=CJA<5O5A1H+t<jO<Qkuz*{Y3N!n?$Xp3cp6~xVH0R%XdLQ0&S7tPg_Z2^`E}Hq)I9Qj28gL6e<tE6>|T7?~=?-Nn6wT&l@BFBLF4<swxvs{Urrd4|L0qKO}359cXi=bReyXPYrT{IufJLH!C9op3vIj5-3w>R~Ox|^D|m;WdATcYdpL1Qo<%Jg|YZ+ct{(;K~v7JLneHwt5>uTZ73-ZY7`9|D3{AaAxx0$k(q{)LWdv=1yh*M#)sE$081E(RG4)mxPRx3P)lK<i4Z#kY5*{-Nnfmu{ELAQ{NxVmt;a9@f&xAnP13q~iDg7rPZmLt+T~Y{2+WZM1zymuExDS^(Uu$7L$oV{J`v0x=b}9RP?1-Qn9U%CV|!jI%Rs^bUsKln%2^6F5=fmE_~ewubz!AAa&v>&&lF%g(n@5+n`9g$x{%v~kU~xuQyqd?=>%hVp>m-7Z!I(s9KYV~j$ZMEu05oD!DuW!%)`UXfS?%^4vhN6-8r{V<oCwyQ&#}9a=y-nEOLrwCX${X7CvIwCvJDh!<fjR9XwdGKp2_K==2quN*c8oYHI|RX}vg&(7$2|Msp)gju>d{w(=TkW2KJIPFN#G1c7Mq?&Mb|rl+7xeEz>s!bUPc{p7AVx89gB@CCdKa3<*f^dg`!Ogj25^Dc*px$+-8_$z`#ba_b+O8)^nYI|TTB;Zkp8j5V;s9GAaFq}O3OvXt^s+Eu<xBq}BRbIQ~h*A{4g;q}>HJ;&Ls_%{?$D)Pv0Z^JndV#>hV+j`@p#!zX@iFfDUQV-k$ZSAa8@fI2NyHaDEjl%^jHE9dWKjZ<r>o5@6&_~^Ai-tm%o!L?8uXW$k*u`pb-4yKq8qC`KB@^`no~KBz{kvS!Y`VPW*9k?LM}lWHJWMjCg2&f^)rrie%GQjot=Q=Wf8PwyrHd1c4q0nt>5|s`y<4`JQYU{=A*{)mJEfi0w`#6%Q|~TH7T=6!1wl}8bL9|AHSPi&&X<I<4ZXsd@!1|3TaJCGO0&VTI%VEqnmM^JF*358a?O)q#FS84=Wo`RocMB{anHthlkcrqlC!bDO+q{USd_<m>%k+NKqn+BFK^@i(pU&00h9KK%ol`=TD+mT945{5C9v9GLb|U2QQRL*-1(;a!AFpgk+hsIO(})>?mdtE*HpoBvShOXYqB3wa?b?d^cvEHxGSlGrRQpnU?-s`Is*5+SzYb&pvU>=W8Bqj?qlli1{m?t*>yscDVL`QSCPC;odW!W<|XHu4z=o#{z*7pdr4jhB@&RAqpX56cG^_v)Tc)->;(5bj+c#w}~XIx2#jw<+xfsFTe4j%xdkA6R*W3Ajt%t8%k^cx?kw6xY|{6gjA249IP<N!y?9WYp)S>k~GFySqZyaxijpWfNaBIW9sg6Jdgt6H#V_SY!)<jdc`NvgY3JSe%pcI+$<J|y)_7l7+!TTV0?|`n`Rq(c`MXi*EO*FfBw5CgtI=~U>_2Ujb=~_*^C=%|EfqF-ti(o5{Y~OnBEPSMFAINF{2)H<lN+=0$M$y?@3McV=6fTI(5~uz4pjHR0*!AwBR&r95sWQOhS?C`|sbsyJJDFb7M0v0Xc)oY^qB&R9xa=s}j=+F$C$}y6#dN-YrwWM@1GiM{H(*dgeg`0S<sZTY*5PDtyj(*mzJ-u0y?{EQ164On|Utlu+=&(BK~s87%aQpkA^hnegNR9-@L7{*LbtBvJV;y-^I4Zcysk(hlg7pgXUnZhN3%qXw!e(-|5xuuvp{KGJb|j-4#)kR{jj2tJrV)0_(R*`aY?92u(+$w`1oF30@z&;ru(64*E%JwhH4TxDl+1Z3A}zb7XPx8bPB1sTY=;VR1se3hfbsTEYUDFo!hvvyt~ezFm*Z^J=B?*O$!8Rjz@a^-?2Y3ngBhFO5jHuG4O1N>^(l{831%amW-kN^}U@J$keA2?Q8m=ieU=FPd@euizci9>P=NS9vckvIi2&IqZR%SQXnbUPfA)|w&ituxf)1y63Kfhfa5PH;s&#LQg@F(<SD19t^s0>*h^U#x}~9HnHAs!QK%ddbYF80Sy|vJEd^dqla|lkV0p)~qse8rZ<sA-R_n(g4(uL3`|k`Gm5?wX%K)I;wHdXitz48aFzG|9>dHmk2Rj4|mcO#Rz#%%dS~7rUfsh1;M|7ha`J)f%OAqF#=k?h#@iXj%pjsz%wveX2u0NG>(Vw{2WaAr~(Q|@V1cfVMb|@y=kYU%FRZ}KhZPrwDd{^^a1JtKLQfEkN*!w*VdOQ=&rlZvy^<UU3BQtOmI^Vu80E)A`V2rK$$o&0rE4F%;_fhO#o96GPbGw4;p|xcr$ZNb%m&|v=qv@zs9`kuHQH8e(;fck@-;&LYMHLG$7x9#gb7`<(DQIp==&rWAVY4{4O0jyFP?4HU}?{ReIUXdoz&#J2HQCm;O$2<k%tE@kNi^O*L%z7BYOx&%UhCxzl$W+Fy@TqJU*tmUZpRM|~tR|Bi8nvk+e7MWZ0XC5}QGQgL~XqT>`DcHx0EIs0gpCc3JoDA*)FDdWc{8$*`zHI}Eu-*nk{+<6Q};@2&bq?G-VZY~FG_f*4=&>ym)vbp4Qgz??kHCyNqRNT(FtA$WHR|GJ&gY9OMz|bZUfI`Bd&))6qL5A_Qe8^YlVtEH?00}XTeLQhO(wFC)(;@bu7mfEeyI=EpK)ejStZI6gmQs>TG@E5j%K*ggP7u%D-nmBEuVr)W_*}bxiXC^qbB7KA1ONoO=PDV+?9{zQvi;w+mhFdxTK2MBB=%BFgy~5$l44$J<l$;^Q>WlJ>0hJn4TJSLjc?Ac7doZ=*tMQGTY25BrQeu#-Q!E7j`vmKY*?@k$I&z#siO&Np1_xIG#Vm_spfc+;<oqsq-oxh?3{WF-#&EMs{y+i%b|<86jR&RUAOlQQa~g4o{QX+^VZk<UdMOW(S`;`GcC~tg~iey*`pMF9vgQ#stcY0`~%wfOptGAyWnlDaIKm%!JG?RMyn_!==>MIrBtflMb&tF%m0V(EhSg}qj;bDO32Yc=lb1)5xVP^@;T*?lI;{bDmHZK)Qj#x2RX98d=kQk+-&lMde42~J7?FA@A2icboXHAyPs=H0mKA@?q%rkxjX47?}xbS$L%@aellvjBF#+5BzV!EAv;Izecz61=NP>sT%evycWx)yso0O5qnIU>6r|qE|CYesA#ZmN#zsLH9R)X((I1_2l=BG{Adu*dS@NTxG$3KJ64qM&GIk45nuWLbkFoW^OFtjIu8YPrBp>P1G9T^MRm(uU7NyM0Sitvh>0aZ)XXu#sZij^EI66{l<_I~*&v#*5NG-d=2;ZG5<Nj2ijK?RVDM!~bpi|g}WCfs5eam6^TS{$UFvW=8-6Mxdy#++u(H%N(i-EBnX#>;lEIa8ETQ#<pB2`sMquZU`UqgS=J4?aWnfSwavYh->g5K{L>P3?Ly!}o7cL!fHV>zi~xO5MlL+1z#9FPY#m+OZ)Igi~@AG@D&P~cK;|NSv@ba7fJlH$0r5xQ&r9r(Qm7n>|9npqSP6cY3^VN5|3%A|8fTry<1a6v*uDFNPDmd1Miog*RuMZ~9RZ;06CYLcKJLx$o4?@Cw&p$&D2ypwo$7^u==pGss|EP3S=MUv|RQ53V;P~K0>CQ_w<CKLZK5amOW7--qYZD3om9y&60EEUUIYg(I)gEFB+Ds)~HiAALXsxan0@wLvbiY`^DI#o3F1w>Or`Xo)2r{eMK#S`(YWhswIv&<<gF=Dr|me6V^q8{ei&D?mnGffakE!o#q(H(YaHgLG+PCZRbFivD5K!<IHl8K24%;Vx~DLW^-J$XkOrem#Ux*U3eKznVh$?B|H5sOJWo5+S~Scdbm_S$R~LOuK0umE%RG|@oW>?EQW=UNU$sHb<06XM+vcbGz3p>Tw%odGD8+fM}4lpr7>Uj*t}3A3zhC8;tM8Q3Hc`#_IeFc8M;#?wQ4u0hurzXGy=Lngomo*knY2Emdlb4`v1L}TG-EVFT<0jkmCxe&;e;NeuyNYeYOPil?1_*|Nz2_O3wG4%Esm88=Vq0O2zgRKp%Vx2W-X9frLhC!;vyeO_GDI6$-=t1E?f(93Xeb6Dm#dE8YXMrU!nP>(K?ZcnX<MX*RB20zbm1SzxDvHQqv0z}Vs_NV8;!$fc4bvv8lgesTvm#_cH;b_bIIl$!1}G*XEI<%(vDGG+oyQsz4iNYV1XRWR-X0M00Hrk5r4w1GgM7n3DkG0cLx6<{ifHrT*3*NwTZjgcG&w$^|Bs(4iJIc~tlF>_Q6`&wt@|zXh?7=&b0N8#NVR#if1{XV&#0CreI7;hdhjp1<@kD~i*QfPDhVNzuz$150#59xf2EpXgsI5I{v~%XQ_QJb?x4%I+OS2W?9CF##Wrl%wb8tVy{xxoPtr=b%v~yXD{s^CXtJ8}7NpD)PU{GPmN`lrASMluOVe|$!~;fhjm-<PpVP(sw&E@~LG1PB<?+l4gP9&QXo%P~r9^Fli8c~ULP9g!J16U2UN<#g%W*sd#g0G;2!r|Na3Z##3=782!#~w>gqS%>CR06^VTYNKVKFl{qW1n`J2QNt`EgL}(p(6@356{n5~2s&%(z(02~oE0Q)z^$)`$m5$I{u3DlhwjK&-<)ar<(1Vqu`Yrq2Xn_T#^>MI4EvoT^ey3zafBl+29hvU+jwWQv*>4mz1i<pIKk<|;>a7Kx8d>Tpx%-8UC`2yc*S6=BDmBx12n(@a&<Ktvf$!!#Pcxnq$@-$fF$B#6soO;n{flkUHIS+h~u%E2?lmu1bWsw`!H(L<^xbLy)(ChxnM846vq;biAbBgkflb*iXiX&TE~Iy<LndPMAE7uviR*G>^=D=rfAveC4<&bC)|6#}D_31y{EF2P}D8U*Uj#Ggj_P$V4FvJ_&2k!a8a&B>pg9VY063A;K;pTH~vn31UDmWtLB0P|1)93YX+BQkkBp2Zjv$ITDq0mxJiO@$;mDHw}b2!bI*q+!ND0SpWVf&>7~1Fe91`b>BWy!R2b5OE3<Pd0+`FPYGsUe+*Tyf?4iy&$F9=5S#~7DI*>Ets@Ku!On-ml8+fsXmqMB#9aVK-j)ZU3Os9UiY_EkiW#2*m9w3$qNjmMF2bOX#S+L^I#z437y5%X{IBt&o<W}F5p<bX8pGvR+{gjFf=w+p@FjtkTWd;16jXd1*0KM$<|@IcpHEQi+R!_vnBD6D{`bY?m7S%x2#!jUO+OrT2QE$2!#wJmL-{mH^^SOy%c_udfC(F%>nm3@F%unE)*xh<TB>!gqHV8cixNJp%vCqitcA9$f%e|cziRc3l?TlExfkNplvJ}mbtsi?f9!TGNks_zc-$dz*cGvb+$VzH7N>#z2E`}({kbx6~4d(fVIq|=9#YJs*OQe+3vhd2<j16L+4Ld`6d$<ccBCCR9t|X^DI}kTtgOvcxYCC@<5E$^Zh&$jSYYm{zx13bT1@pwu(00O?;Mv^)-;JA&d;Xh?j&)K1{kuEf;oVY?hsT6B<eEp6Rg-#FHZO@3@A!@TpC<Mw}hr7ot!}4*TGgHe-6k&(i3TH-*(t87+UQtz$ji=c#p4rBi03oCZP_;6}$I+@0U{ZP*oAoS(5kd~X0>;%Du@9x&T<7kSt`<x;E^{p|w#srOuA7<@XPlZXX6BwP<Mx?LX7INP^@rFW@|oXEqOY>Ds?&sv^=bJ~ZJr+Q}UHRhyk-TS<)07q=y>4>_FK|j#_R*o)5TzVP|?ZGU`SaYf%HYanZprR**X^sL*$Bq{ZVzyS(uTc2k76LFk6|TBVC*ZbtJyM9vV^0Nn?33RmNUc-twUZxZSCmpkF6fnVBL}i5F?`%UV8F;g)JT}dT_72O(jSIAR)8m-Zp+(;>)kNeXDwT}@Srp#dPTH`p>e<+c3+ZWuG(k{=^*=vf5i8P!lpC9GA4T{+6C(^ndBIgwUFjIIu1pNz$r_Y-@nkmFP$ElP<*bIJ2jF2%n68JX#0!t;1@`N5l+>IT-h0S6f&_y;j;Di{#a7mM~)JfMFyWcsZ@6Hn^KXjtn%q-YXj*Y@3u*)xH@%Dq^OwE%>mr*uKj^NRsgTH3cmWv*@X95#V9|Ml`*M@rW9J&@t$NEYG|@+4a#H7J9CRO+JhP~@TDTH%8BybVrS7cf9tVSPMWy0<x4e`Lv+P&KjU64OxRCky(CopiW%NnBMW1%!;v^wCeL7ht~L8^{yDV?FE1VsTMQw;EQ4NFdc3>4&V{`XLOxrrD@d9ZZ3^<SDshEGkMi&r@43ke4REfeEn6Lujx_!-R@TD0bUid7^QB4(cQ%gyzgeVHFTWcSl6`Yo7=9VK@E8q?Y}+`KrVdXk$%&I{ERna9sZ6;^Z*QTAhdcN>b$zpAPy0E>@cE|#I3N5}?v*dLjzJxphmqH8LS-v~ygf4qQ}5ozvZ%E#le<l|fSH+F16=6Z_`k4zc?H>hO+b>o9}0rDY`{2R8V9A5?>_>}@cPj)4Y}wr2$^Yp=zyj>$B1_dz&uLxhO$0M^@o$TGY$YB0((!}-NVB9-fN__e8Sq=f>OlciGWUl!=N!=Mb|WjGB4>n6}{y#K0+wKWkQG`mOo!-MBC}WNqPA-yP&@J)QgFMr;KS%PF;;DJZ<R2*9mXXMgn4GqDke?Al6fjaRuLPyx>wbSITlc;pau{`B8xla#raUc%7JZSY8c1myFCr{5z0b%OnTmDamde%2y|mg7~!`J8B2*g#cuF`V9z$un3B4R>HEm1sUBxgw4i(mDjG%^AGme;&|rR+p<<Rv-g`4f;)!QnETsUe}aY06s?3*83>FM_MIk0wO=PN+nr=%Of3)Dvc#!*{1Sj=3Tg3WP-bT15*;KQ^_v?NPMhpS%?x0pi~QN}^0=kwj&vezkv=@<0&$Gj#vLj1X!km#TbhmFsHl7=JfP2J!l^JX#B~tamkFLtG`xI68o9n!8P|50GJh*qk~#FjreUj*t3+{W3Dk+wI9F9og#DB(eKuBcqVJNM3>jyS@A?bz#G17r0zH6k7ks-X;^!>H8ErfI(8Y~|p9m$LP2Tq}Q*}D;k}rcnxPal8<5MF+sL4t4@*Zb<uvW>)!ye;Fy%*Q{;|VLF_&iXPk|%=127J1W^dvD;u9{!QCteFh*vcn^)^%B3k<~)ZAEay%Fb}n9vIEb{oQ6%~2lyas{`?J8Nw<kLSOsqm)Z;hCnEM!kz=znC7$<;IyrP7J?)a$v(!He#``~3KzdtcG-H9yA_1Wj$`_ZsdCaa>n89*3uYYn+fd_I(>m2OoHEqWuvf~yDq6-d@(a%)<p(l_}oF#5x7@XhM(;#El+c_<GAsx?eyHR<e3HIRhfmg~<;Kn|V(zGf|aR<xt1{$~Sr@L_{A9#Za+4)uw1A;@6SA@kb+#r6{)f@~rj5h6|jL-O05PG2V^4Bl|z@``RVA3m^SN}iZT+G|1)W*B5acf@o}3y8s%rN_WT-0BHV4B&sr#F`14RAF&&3LClo-nTkq^A|Vm2CyjK73n&kXc`w39wx+jRNHn~T;Gcg^PG>WPwg}LV-&ob4N_6>QM-^puJIXMW8eB;oDqD1xEt+%(wqK%fAW&AFWNs`zT*BF++Z}t;Q3AprP+Qv!ST`;Ux@gTG7)NyZu}(GkY)W9&(6o;p%0K|h+%cB--9Elvh35KHN#8rCQ~_Fre(TQ7s~#{XbY-8xZZb~X5#H&pt3-DA5J0Blb(^uF7k7>d2dZ1z3er3VIyv?@lZbZy_0zMjsO%1IYGu`)AX9pR$XFpM9yoDmH+PDI7}yGwquOeG6(5jX4~@@GELP|xGk!D2NoP4vIK&Pk{-bh^6j&iVg=cfhevZQLUEpCCR4g3BAS)T-5=0GA>6dCE14V$L1OgJDA3n}CGIw>2+~0gEttD-<D+9dV0{!1qP;aCJDB}zF-ylW$3pSSg+*uZsyD4(^B`Av^=0n`Is%jl%XF^%&N5^QYgH`c1zQQ^4fu>|RXD{US<gzD-<F{-HINARVz$*o?>8##y*pg|{w}n5XOlX(bRI&w^rR1-U;y%hyJJDZ4LfT{3YF^eAwIaL-LBE%U_X4phSx1T{i6z|8=Th&o0>=xq(;+V_Lycf56Z2R(UpEm+C=2^H>evyA{7Qu{U(TU(7_ZYJ5pqZ9?!8N)sCESB13#FX7AB!mgk3Uy*P7nyXV_RSno=sK?-N)PwaR)Z{-KFyS&~EnSo+ioL;%P*4&`b<8wur=>klIYUf#!B1M#VorcQ2?I4C|+rm$6#KuQ!JiXV6yxxcwbUb%~I!U7;x>r%dC-Sz!N%4d`&M*}rx!-X3DW~c0#fX^`*{w;D&q^}O3MU~F!5@^!WVwT5>|sG495#TnV+^*kDrz;SzeGo)tQWVhx+HBUP?vI54pCS!FM>&$hD21--_|D(@DSscA8K}I%d=+!FRC1|>Ga++lmM6`SF!&5!q9nE$@6G>cSjo|QE6jzo2TF&N}5BHy@vdewJ_;pRaab6oj_SbKjAy*^F?EJT;ej~R3!?YZA)YT^g>m<Qt3l|LUfF5ZnX;Y$R(r!<k(+K$#Xu7>ORs&HSVSN3Y-IRl0%$u8$EaRbSbU^nO-WkBC8OnSIa?7Thkom`W>ooJ30?cqk%tEBXuu}+&!E<k1s7Q0jA6G*A&R*=4rkSiw8F8xveU84gqI68toU^F&L3E53Ke=*#KKyV$N=}rNQM`%2xdzUYwl;<&M^gEhlrPoA=94&deX~9Fr%<m@bhR;uHUnP-d@!veS_yWXodO%aGX<%wiHCGHcN#LmQM=iT;ts#M0GD!)6*wCu*B)(b}yN!|3q1aPrhTSC|lmOu4=GQPw0WF9&NPAXML`KleAzOWLB|D4UuwUu2Tf*8CGm4%wnvQqbYh5yog(MTb#jv(e9FSXo}qI#}b>3`2cqq8}OzPdH!x{sGzJ5qdxUc4J{%9Kj1xN4eAQRmdprkMIYi*cYz^Gm9^MmN9OS-wfN=)V8_f8E8F!pPa`#DTgL{@|E<4*Pvu9ic3a}9oVyrX*~0Q$z}x3f4}P)RlJF7yCAqbH%(~;g}JIL-b!`jSeAmhk7u&<D+d12LREbrDNstN)f4@|jD`S3<OHg&=qpoN%PUT#tIl6?q4jY*>4Fa@tQSMlOV?V#x@Km>4_wYJ^nbs{{vWQpU$6$dIWso}Q<2onSxy~nx$mW^yD%XHQ`u(G(fc>LJxFH8CA|)Y|KKvfL_S#Ue~3lI9c|*7hY26Vq6W(nbSp9(obHsPA6n6>i8FZQu=Q{Tu&G70mLKo_D^BfFbW}|fUz{OBru;2)wjWfu7c_)B`{aY>>mBj8dv%_UR@9@5`n0@;4t4amyP#L!K(sy9J<Ea5b@a{DCaR`1NmA1A;Ws2H3%4m5wE4Jl9hkzj1b;dD7mzkvM;F8{)gP8mINx7U+0;XQV3vyZ2)q0A*KBf&RUj-f(kvGUWl;=X3-{4=c7CdMF;@Z19XmTVyrkfdwt*DtfARtn_>wz?-xv`qH>P;AlsBoW%l!{MtHAX|YR5)?NuOVhIIXXvLQ*jb)5YASv30f}i~|G&=w1gm6g}%wx^)lpXk4oBf(@Z*zBk*I4)F5zz{!S4BB>(_5wcV0%r$@Cb>tudcf&UEcMd4yP!qV6K1yo+`i~E$!!t6!J=(c3nYNke)lxS|D9_3lEJkJn)s+~mvJ9W6W!x9x8qdVrFV!so9q9Bf_+DE$I(Wdw-(?}3P=~j(uA+AK=}<7kC}CN~yrV1s)n{(^z?JAjhFXD2NADE90_C%~A|~B+a30rwC+K8b1mX=H`g?8SJqzY;qn+GAzZiIaKyrfN`)U`O0FvuEC#I>!sV&Cwn?9>Li&}mL44~AUhzyCACNwmOY)Rpe6#vwRV=VTRTL}KB3gOWFiDx3k$03oBQR0-GYuLn6!2zPWtu7HDW`cTLMul~93(%#4PaF-ZrJ?Xauyj}t{@+J5A#jC)xwm%C#FA2SFL0h8KZ<~D{1n|<@V=HnS>bCVnn=?yQIxFgz8{a(({f3}GJf(sQI$I5f2+AQZ<~hq0ff&Wb%zypGq;LBKC=A&dt9!a`f_cHM;@vkyEfZ6x9&;PMKt@gGSyIi@tVh&uYDBc5yG)hRO_Q~sC2P8CH<-z;{;y5+)PIvqVb4KwcKL)Py+yyEB&yt^rB4c)KX?M&TeQN-yI>gwd0J*$TTO)4_G+x?v&>Qs2t6h`tR8QYtC{H_KTDj?Vq+3R*<T`j0+3{^>lOMn#Z*02^^U7vI8F>MI9U_Tgzhy(5_bN@HZ+8+ju@3;}P+t!Y3k8{7FdB7QJPTE1jV7Y8p^q0cRNbQ$ogHDE=OwCIBeL`8?3Q+ZqYWF{Ot(ci<$6<JA~Irq7?kzE&_>Pp^UL>Et^YYLHcAiw|Mg3Iy`bMf!ldE4n}*u-7jgz^3~cLo}~8-iG7eZnVQ!2a=2l!9%@Bru<;k)}g9ZhjtaQqD&AB5eyNW!ZVRgeNg<g$q<RbqgJZ7Uiwn*hY{fvTGqe-XsTf6L!3)?DsJ<IGyU)r$Xky__geEjaX+5A7Rn)0JO|xH+3I=kQ!Y{De}owWU&+HaU}dEi^2l3J(Wv2lrhHjIkU%j?j<-c|HD=<hU&(ez!_W%c19f4N;nJ}+LitB$Z9_zW>0^vD=XmZ{tD(}WLMHrKjSTqQPE*3P-Cw4!R;Pir+E7*RAjkHnbs-dnZME)R9s_7bbBI8&w`z~aqz;N52eee`M2Qi_DaY<qI;1io$HLOc9p4GfoKEclv($R1_cSQ?*sWo;J*A&-{K~nMTi@VjXoU{XdkCFFM~=4v?*71Q6}<6w=S8I_Q{Vf6zJ?dffNU2MG-Xkl5<8s`J%uucM(lftY`fb6#gjBgLTQ2g$I$C8%5g&fy8?(;(HTdgywLJ{=Yj;?a}E7TY1-a~7YO8oxbIpRKp#k%_ZS<y8!pbWukbi{W6kFs3r%3hVa!4lk+jMty~H5oJ^@nt-4}gqBnpqx4-fc?zPdw)zQXVX``Hp=Tl|_DrU-4)!A=FJ*~$jQ0wnf){8*iQ6^O-rAi}I^5iZid+*4^jQzlB!i)Wa*b7tb(hnPjOf#`}tadMsj%@|E{r{QxnY`L?ona^x?&#Gy5Ew|SKjO7ItB_$T=M%k0i$o{2TvXBKi1y8&x1sHo~&;k8%lLG9NV`-OrH`Ri^@_$(qm=td6t!gQm&x}i^$L)7#^qK75D*1$zP{2XtSIn_`?$Ecin@0jMmhn??#I{^GUn}%e2YdIA?Xwb@gDL-d$)69A>(ON#d|;3U_wfr_30T1>XCjnzu4^Z6cP6Ys_rtF#`#^OZo6iS)bCFMoq~-FE`dXRGTjYdQC=AqLtFI_rw-C5ljGYkD5_@q-oMAAvpDeTyMi2b!tzowDBmE};0HeYy9I`Ms0cO$($JUfpFD6>9W#trzcallUs_rscH4$NJsR1t(9u(tCDD=4=2Na}M@d-uhEjsXjlhQc~Vc2nw4;RS&_C|VL2LE9o9Z*|lI-@)T27LyQU>WLHJ`TB8rL80<w43NNdc)*`S4bL=wl84&uZainSWx)aiOC?vBGIe-w@36OLtB-DG1l7<)t>3x8xh3%Rh)qjo=6P0b;J`B#GtkXkwvV-3>P5iA6R`&ATD;~yBcwMQB1fDCQ;gtXbsvk3KKGn@h92gGA1+x{{{ib;`4>5v{u1rTghPfz?Nb_kLphbNYRu%)MN+jg{=E7K$hO@u1Wf0fOTAMb;ul;9bb%Bh8Y9J4>r_v33i@35D%?C#*g8CN1hJl9MCY_Fo8XTm)sPOz#6iRh3fdi7|z6^51<i92#_O_<()j~snVTWX3)R92jq)re_A$Zb(r0K0~K<xJb|s=SI3WqjY5nYvVMkAJpk<RsHqi)ED(@_mgyuMC;Jo{{KtEb>MZIbPM#(MU@ty?<66Th<wn@rBFJ)cv6^xWyamhE_dr54_C_Ym8bEc?a9VN<LQ|_T4pveM40PN}-!YS=E{tgaxsB<Lu;d|{@PRQ9t&*I?w2}gki~3Jun=yz((5%{&)Bw44t&ypC&(QDObi6Njh{PnVt<O<);CO{+kb#b3+NrPZaS}QT8Le0(%5q1^kG`QC8Guw!KA$wlCLCu#Dh%?XP>0G8JR(wxV>w_DRivp`S@So<mWpd~Xk3S%HA$st<&&fL2eBjRhNwnYoZR5`9zi0+a-xPPk{1$IHsE&aEBFJg$rK=C*|v$!NJI~86*?U~+0w)+{g~Ad_=#-33KF8?(ITYK<~4+nM^c4gP%CI<$CRx13$`}y>KhLGUS>OJjT&zOLeqDj&h+8~gq=Be8g{PD4};vIavn=cjgwMKl-;*BJ2{uMe%8#lj44w7nj%%EmUd30a|(|SU&k=eKEin*oe@4c%$to1Mc*TaA`H?u^eUZ@3qb*=e({eW!woDLv0&`Slpt-=(Zg^F_~;=`l9!oM{X%7|S$i?C)8TsRo`6g%koIj7;_)pqigB6bvZSOuvh=Hf#Tm})uQYahfjT*_+-BlFeu9)7Ny%7<E2jiW#S=JDpFZ>jDj9rG8|<*^FniYvaUmnC3T^zE(Jw13v)d}Di7dxbLPsL{_y43<4s}}we((~&-HJDd7KJ<m7qVp0A(^dx%P827x(qa?;XP~#nDZq~M+)@N?#P<nOjN1!q@p2!8xsZ%X4f2I)7iYKo#Io&lY|1<yEIj5zvD3%ZX46Aiiw?mjJ(CkO|lgoW5E6zFUuv>YPy}|skCa#mf+fc<4MKTuQc;DF5e<x4(=ctTsv_<3+NcqQG17)9x2apgub#6>ZQ=ZndEeEBSX2$${ONZ+*jT)stnq86Wmk#AE-U8MTi3&&rN42ZAFtvx5ZhLC-ZgG8Wl$(>5{iMEeU_+-qXH(Kvjx90F0=G(l;gHX7{gob`Hz~)oLz+#T}9RW&rh~>s%0XOZPcrZnV#IQ;+cnV^pcOZMA(E1MjQt_76dawK{Hq$fmmYM<uZ#XnExjSLEkzJq<D34?_s0=Ajrze0|IG7}u3zjA8d-cc}oBqnLC=W~gO&BAc1*=Yy3OCOOK_z0vdjVOb!)02D8r`n({ySUM#|<g>njfs$!Ws<asBdtuUvjS3?VoXElow$qUvs#)OC_oR9hU`s!(^~nZDF;(822Bg4%i`^8BP0#-MqBppgYP32z7cGB}Oaa!4Tu2qwzM742sn?;K)A1^ix!_umiLU&jw{8OL=s3dQg5Q5O%;XW=4H0~7EP84*2uvuh!K2S*l+UGyC37nvpfMp|W>~KB&`&R&UG*e!Ns0KmZ}d?d^1;1d1{<&msx<raH4Er@Pc7R7H@u7l^7?dBwBeoF&YCmwEj1^sdYliZ&Uc4^LLgE}i4TJY;IXR*BPFHjfE`G}bhPs(vNJ=i+ys<U$kG64pjG`*{$E!6F<E;Mys}=A$nnVPXl4sFyP1o6YzzTRlAxb-F=Q=TQT=tBxObwxbqd=DiitNPv{Xp8=ihII{T<H5xPA?IDv+fJf5xIX9rn|+JdmpkL3Q$}=$9`01_+Pz@X<X(oAA@G#eUOpXT@fYMgAkE3<HIZuxzM3L=ze2dH}L5#IEEYUj%^JGiQ#8)8(c&41^%RC$pN`ZNybUb@V!2xKIPQ*{3F-xJQc*lsx=vnQe}o2-abNDtNvGt`qMS&h$@0^{PNXbP+ns^4q4TF{)u8fYNB3hm(J*0)qZ{5wx)oA*k@=vL#lZS=aGCdt~InwXAP?H!87TPL6pobqzNG<|1yq3<RnSrXeIaRJ^KvlN^teUa}^@Qg@s^&$Q1ATSQWy(Wip>FU-<S<Eza7ba=EsZ_I@Q)wWpdPvF`+M9IS`5un%Vz@6^JhWyIRJ;rXY_G1t^C$IqpE>G!-rEUN$3cV3t*R@CUU(!fTloJzjYmRz9%ZtM!N2Q!ws&PU{&LE_!3?L(=+I}aV3~LzDN8pULKDOKwm7)zL%uz)TPZ&mBj}@Vu0%h8|q*`@lO?IN~i8R7MAJ-}9;+sLc1Kszooj@#?-BO8j(!du{vng{*fL;luj%*b?<<_E<lRK-t#e@n%irg|$;KKssb0qMDV6U;2pGI;Ipo3B(wWr9&M^hD7TLfpj2?4V%#1}j>cNxqH%na!<OOMfbj(C3_1b6(d>k(ufuRKY4>P`GNhk1iD;%&D;ivf<0%590@igK?cag?BU2c;AzjoAMjU6#lLWDMYpEgSQIt$y|+RX~6!Bf*i06^2f?GM(g+uhx>44opp~6)_G3YWg-o$!CRQE$z)U&TK-yS0pxg3JytQ8>%kp$WWbLL-72S?QIr+2mxTql8~pag>EOVp6ZP6XcUOpiCToGRvGf6GR)dd=!m)WQIg-4^&qU!xKl%`Foawo9TzlUY@I^SgV{H0e&0?Ac8c419wK2ugI-j)Zr#=<6jaQ%4#cv9wN*tCbEP1brJKs(w5UQ{TZUY8{bUa8TnuRF>r4)8w>zN=(a|-fhe+Z7;@E3W(UT^7tl8{s?sxjkRopQ2rrGkrViRkC((kgKHFdNWCD#B_PS+HW9m{qij}vrkR(AEgBQDO4%>WLMsAkmTrG-bx-qJTCJi<Ql?<{`Kq@UZ&(6&I>tXdpzZMp;^SPvTDRV~w?C~~$~ij8ihbwun^BJ}f6M1$D8c0Md%igx%r`qLWW<C%$qa-rFL>;=<mW6XYW9&&ADA7O6I3oTu9E@WsX2)*R}?seXjB*kE>F$<|+KCtcwW>)<c2%*L!WX`P=95aZuV)!QVX*F{6)Nz>&E+UsUStCe=pwke3s`WfXe#Sc{JtKBst+-IAob*6Q{-f@ZTUAhwq(rFymz*S4k6>w*Bq(tCQz+%UW43Tr<&OjhiOdpkWIW1{+Pvg##vi_If0(Jq@ixaDyUH6TClE>dDSxP-qh0~DiKJzG^1OmCLDCCgA_V65i5eQ)imm9I!qG=_nuaDRZyL+#G$nnhq_yVZCe(pb7jv;x3!)o5#I&ha-a|dz?q=xBLUs}`jIC&lxuTM{Ubwtn?)p1xDbJ~D*0KmF<9Qvt`CPc@!#@M}nh$bVv1T0p(?6p!%O*i+Y#R_Sl9d`TB+g}68_05GN~KN~HB9K|y!IOe;%fDnUo7Mb_R?(<trDGGp2$CLyG*V&hx*VNFQ9WJASaU{%~NigA><aeto_>|E#fEAIo@7lI*ZYMMgX&pOK1oWITGX*1piTVBfY8Gz=s*8-R;*5C?G0p7i1y{gH+(->frSJrBnitdDcj7g9iVioZB?ma%Z@YS(4L~uDOTVaFezOznG75I<O)7a4g3Kz#y25feuD-x*&dP1M`pfP6%kA4yPJWN5Rd~7xt1qXTt3T9H}`LEfGj`i7Z^UPae8=G&07uEQbQ*iUb~_;mkPIDboVsBpF#|U_j$L&{&lB2?z+Hx0xHN;s%=>mS^1=aCBV0$J4vQh=kFQ3R47s1G~^oh3wn_171+kv~ZWj)F+^DG{FuG;3>#VBy-D^ZN^)K*x-Klj0f-vX~LiFR=*Ju1cSZ;*a#8Wp`PC2yruJHTXd#jlh3d;xe@wG1F^Y@2lAqLN)-ga*vJcK&afMEDHiZH!fQME&2&}ag{B}Ql$ERW|G(t0bH-HNEzKP0hEd2M`Ay(U`s2upBQ0h0wTu9pkULttX%<v8SHt>4mqDiD)cOeCBRx5|G*gUB_q7Ao*5}LT{;S(-<qBlTSh2A!EDFB=Q_vT`m>DErXUn?2bGFdWS3ZYbf@d5%N!O>nE&S;Lgp!a(k>sc8dkyCWLPU%XY-yRXpnr4h1r0jOT+@14JG0k7268P}Ji;mnLgE^M(KSIIfbv9Igs>)EPmcb0nb1B%j1$YTEn*GcxlIRL<x)g7#E_5rD;9M-Fx8rk0~bp&BjN*bagv@9q2fY1iDLgIhD}mZ%F3D*!}410BvaVeRs9%@P^zuh47%G|CJ=mi%(_d=YcAOO<v4Q*El}D+6Q!3u>zU-xONJ;HfXrJJmy66Tani+ry7M1(+xe(xnUPNBC2zz***K&@HiK6ACk==3QZ#Xd8spMH%>}oLb7$*D;n)$K-{8m@tuH;pWEzMoOd%6;1*U>%<LV~6TG73~SDlvd263@t!H_&{^cP0fO6>Mm&FYy08m`wPk^Fy)!3WbQ6i$b$AO^+;wjQE9IyMLcBW)PVxO*@l#WO<uf5b-wv&Yn<rhrV-$Y2(|e;l_s;fQ}6eDL)T$s}^sz#nWOYG@iD5m62Bp9m-HcqmEPT-eHgt9sO%YzKD&266FXqQ@-~vtlEynz%tHP$%oLtvbZ_qXKPir1EBv#p;e4N1Wx-5G$h!mOl;g9c6HXJ)5y5G1I;(c<xVGiS`-;%$>F&+?G93y?xB}tN8(8HV(B0RS`GYg+>0j?sztcacUC7e60FV4sBxRgmzroqUfSBsTwpUN^%=ZyGk&Q<cPG>@I9p*8yFDH`e9k%7KxoTjZGmU5J&O?>L4xBX*`cgHge5Df*O!1W{HptZc^x!_mG=&CyoXU{Wq<T_Y!n3qGaw;6IuM-9gYoBtFQNq=5a?Pq~<9h@Pon4O6+qG&EV(QpBBc(M$}`xyy(iz`IwQoa<124+#=8Rv6=5Tvj+BINmLkyvDO;n#^VyZgrdO84az!5ZxcrOXm|m5B-Q7V^bHR5gPa{srZyh5eMNV)H#|Csr}=bjR6EpTB@N(s`VZafzX4ecNnbE6=>YSfFjUU>w3Qh965@gY^9-gooP%Hg>9F<IW;h(-U>6;4amXl6S>MrQ3EqvKa+(o^Fv0dV&J_v3_s_8+dI?lh3@f5q#UYM3t0tC(Ku%a!5=c$ak$@;Kw=I7!{i;j!r1!!i0T7IUD3~TQ#Sj8v4Z!Ls+U)Yb=v9&4JKV}cEQ$&vK*V6RB;;!nj->5U(Jcuu$_ulXMMg=aydNva{4^<53JFZ_EuKb!^e=eF0vCea9k*dw?w-%nZr=TT#s+Ay(gQOP=9|P7kj2@fkKsAm!XBq6Gipb@%9Ma!8qj;}3ybnYR~nU(aI(k#AE}6<;|A>0Wr|Lh#`X3;fIKepK#`6MEXc+-W&uTj)x}yw5%FxS2V&pZgnJPB4kym^+7&0M&ql6N6}f__SU#lX9!Lin(WV{f8_*W?b%~lIRQ@LJf$IO*J*?rETdqU~u+*k)WDI~2JY3<x^wQ$G9HXyCQULu0cL+vWuP#BdJo{yDJujNNq(xG_X+@eMj5Wc6BBMlYi>Q)Lo*s+A!g)9x>IzopELv!^B8#XNFihuA)$)~nzFM)U`IhH5d*U;-LO(Tl!<!!U<OM#X1A?@{y}pS;_~nbD>j3ZmoirY=L|Xp~u<U;c`5iLns_dM)E+Yi`m9Y(do?=t4p4BgX#P_Ws+k;3?KS=7MMho6U$Gm>$4zEyp`!GgqIaa**XBpQp=gMrtvUo%uI_hQ@daQ@K04V@5%mA$P=?Xt&2=z18-7@eRBS50lipfvGNP~rsN%M;-9;wL8iy%HUhKxiC4;i?Q^=`7H6*hnqSnq2Hj%HHj2^6HquNLMBb)7-Eu)QmiRU85^VRd51D{-L{a6J=%qqsf3mOo5k$(lE<XZry}E8V<CKZ4-7f70wN#ZC@fH3})$CeD}b_~kn(#C(Lsn^{(uFEWsibX}&ngaG|zBt;@Y<N<2hh|4(3VMQh&h~N<Zl6MaP9RK<G71wR|H4`=pXLC>LX?tdjb<%QDh?M`!B-;?AT%KOlJ3PDf|B%ui)jVK_Dt;KsF(%fGwG$(<1~@>m<oNMzhd!P51djC_`)9=wIXx)B4TZ6Dssm9&xH@!)KPGI!tw&ftYGatSEX#9v{-8`}OW1NasF(Ix(N%rDO4nWm@VVI(7WL&=o5i`aMy#Q{Gl_TMoCmP7P<;@|<s#Lbig({`42cn52P?Iy&r1PzC<n9qZ5zTXRnU2Ki4rpPWfmx3)Q=w*)2$xV(NZ7*pZa7flzDY|u9?7Kf>{Zz+zeW_3I%6io3!h_9$43Cdv@<Fym+b(1i+ILoVH@os*8iz$|3BJ#pC;GUX7#3OslRIIen@Zd25}nyj2f_$kECg?OfnC)wsn}=dy16<$g@!9oO>CL5HtUZ&gg_{=H2H#hSRke6mbtR2lV#W{!_!B9Rsq%YFZbdr^n@kLgeOhS6Cd_e?`&K7?oIIwDl~5SgyE;PBq;Hb>?>#o5NE5D>ids0++zb7M8U=wXP3vZyg&mBShuhni{-F<~q1Aw$Fl5A;&3u@97Zem1znK1gbGpZd7SG*Km%X8eFRQeC42^PPttp=N+Mah!?2D;896IX$jwFRIk+u-jQi2yETr2h`fOu{e)lzd#ue9MGk>!j=BZh(}<)_RJM7T<zqxYVOB@<*{Pt<~05+?m#4C$Q=Yjgo)cU8OcbNC6f!Vt9gJ?R}{Q?44?Mun#-)NY2#~6z*mlg1zyYCRjAS}OXF7ts?FK1V0p&gTXmHwLpyLdk$ECYMUR)+0jUe25U&H4LTAO;f$-*@#=j%P8X(Ap={M+7_J_lSfQoWd-$3%V4##v|QY+$aj-)n1jpBaRlg6jDWy@UGd0}-RtL%XpaLTjiGyk%B3QmC#tZobF0WgLT%8?-xXAQZcv9x+<B|7~?VJ0_&j?(*s0>!TN8n6z0ZggpRt>93C+!H~jYK;)B3o|k^a1K&LAuLLe`iT=}p&#@R-yT(B68=U=qrogJ_FEGOJq9G%`03EYXO){1#2NmeSdIwcf1%O~N+@wgNWjE}e~}hMra>+@OG_lQP{bDgMi3C4pp3@S*P8>21@vyT>%1_k@&ZyZ6AC1{aZx46ss=4a_G2A2kUhpVH|p_4-Z6q-3!${@#v!=Ka)O7#mm(&l3J;WisRd6lVMzSyD{XMn1sVjvubgeuwZ1IZLlLFbvWKE!RrJjp;Y@}siOAB7Wir>x{&#hM^0>WS1nubls)k8@ov0{<;oDG_(<x#lHod3ElkD>-7=ekEUI6bhqFvb1ykh<c0owSD^8RyGPRpDl2F4p{p@hy7_AHyhKLY^nB+1$w;I-p3_aL=_@sv$gF=1Gj!-NEG*oGn^d}?rwX%ZB8jHb1gr*Xt^Qv*lU5ds=1xt%@i3;Nz|*avu25=q&kSaf4T2q*9+3IV$Wo_n05;>|hTIi#gUBUzVf?b1q^!;}l#e#5j`?>r#wLNVlq(P-zWkEk;UbzV^Z2mI4(s1{JnS39vjDK5W>Ywl0I{Sn-X@Lm=1fhg6^eZi^P#z`L{l~xZvd++~84Gw#0l%gOx^5yKa<(dQK<g>2{(Rk`|A}(hEZ8FfalR=-Y1HW4U19?I?UlCHo#pdx^-S3Yn*+NN^>lgMmv%MBNwA%4g-F^>~49bRgt#(dh5({UVU^%CAkXZfB3l~HvuRNhwr0v~&d?!OOn&TxK6i0l5QJ%W|sIGa_m(anVJc1IC>`DY;_%YdH7|4TGLQ0wvgDw$+Sc7`v3dO~~kqh!k0uBwEU)nKIc%+fKlq8?<ISf4+lAscCrzV*p6jjj_a{2uKWF)R#0X`;;utctjrr1Sh0vCK|Z#0Xra_a!7<8`3zJ+@ut@TXrfl(>tBvDgs}j4)`unK_KSGc5e3^-52RotP5#SbO=jxSr(DOoa%8BNFh5>lp+{Bo7Yejl)gVXD!uElRgY_q2)j&vtQH|1j|AuIY(y6RtjB6>2oFM^}$rv>c^NBT2?qDoDOttgKHyTSy>ATf-spc>JvazGPX-y<0lLt8%DUGBJfHTOjoB+>A*RdTgtV&URkuqiN<V(I_OuSqVzjkK}3N`JQUz?zGJWJKs`iz3ho;gx&L99ce<beHs==a1Knj_9tcVTC@^{OLU@afPN=7goexJQ!j@XcTH2_Qy9iZpM$ACe`6fJ&0^7u~TBtkxda5A-u8zJBsjMEsJz0nd0`ok6t~GYX^rGB`YB}T(EEXnF*Myq9d>)f6{pr}Qe5cb0O=h7=6%c`id6dkUm~&3b$8hb$m=zX@Se9drQ1c@a8^ZLNLzU}WDX0wCD83rA2Z89jU2|qJlp7XfY&UeI0{&5${zkNGKnA8L#V1{#{^d9qlM;rAT<!o{R?KYJM0H%O(k3cIY$`LO(WT<^E7$pgPUfq>obv<gQ<U_IY+_p}Q|wo#hnuRvFIK9!PN(hX4p#ds)afx5*acAXQdOA9N0w5-4eJvwuu$k+G_fR15Io8N$;2Lzu&D4c;tZM6Uk6jFJ=;$gXA{uG>g1kEMv@`QW=^np4*a?(-g1)|@{821Fz+EVg->;Z6_iZOIZ{{d6tRK-0r&*EVnGEu-Zp7`H)Pf1;e|JnE{?6?QmH8RxH=Zay@az>H45jXeB0#k9Hpj^k!8t%>+_<q#$znYG@;oOzD80q)T;$*MA>dBPK6Kw>e^ydZ&{l2qNljO)T*~vAA}-=mR{BFFR(b+X>9fDy&pEn16%r|4;4+X%rWw|6907KY(6A!jb}uO{oHOzLllhgA+qRy_Af%7cj-Dic>`=4yBxa0k&=1jJr}OeRiq5?MFe==gj0yIc32FO*1y?m#$og5anlG>Xi`Xhm4(imzp?~+D5GvNw{+C5fwl=Ju2|*OQ>+~X8qLW)o#suDXuwrf^Yt0PMW3L99x2bHI%>u88@iSrp!~AJA9ah72Ysw2WjxQ5f#tb45|Hk0XsBpbK!KsNIh3XzL~JQ!!_B&CD;VC3WZfmo<KV{q>fsEgiEh?-yX%OnkDFK9=#skjk%IPpa%W#CT)lf3%UyMC?!9?dj%|OCWCAQkSbFrkmihVTWq(YNF3OiHfuj>7uI*!QbO$St174<&o)KL4Xsq<#ynmnHC360Qqwy981ekE781-9`o=Rl$a6Q4{6A{%$H{51i05#~^^6(pd5x7(gWpJ;3y6_!C@56s1mh+>yX%c`y^!!+s*^qUBAD)~Wb#>N`EW-aUvxv}!J9iGWAG{DJ)wBfSdscFPl@=OvHn@mrt+H8nch?gsu2*DHa}D(*&_-$!s8ZOzg67;j{tf`exwiiK5baZ}0)ku7UY$}<oT4xQds~BT<)bH!i4~y|sU3GL%sUZ8Eh@x|GL?WN;zH5}%b6vN7VD3ileA;7)(o&vp=vSgIlo)5EujQ|EN}`I)wwELULDAGO)8^P!pFB}>6K)G*`m<f#s*f+^~2uPP^7;gsdQwfb{gVX(d=uj1{MQmo)B2tCc9eXrePE8Cbw?2w>YM#{!H2DrKQnQ<OnG0dyGXx+oDxz3TE!D8XjZt@s*6Dsw;H{M@+^lP&PJnFaG2pniZFJ3?7uHhRFjDq9=C7naq;M;7H63?R<043;sEypxw63c`Ecd$_5!BLkSfzPHHmInoU)!&u*AlozNr-KQak47`B8a7ydDIod00ct~o$gt$me$2TBN7GU!GG&S!g3k3d+Ez=daZA3f!;JE1c*SeZgMu)S~l=Ogm8<l<;9SPEK&@@6h9aXl5oFmyM6fxT!OY(}EBBqiIB_vF$IpC!#oK^@u)ZVwv2=WaV^a_3WfN%9Q07}~-iBCM2$e6p?8-&I%dZz1EY>)tpg4>wiMG8q{~@aQm37Q0G1Y+iata<PIzx+5xu9#WjN&RX6UYZZ`LF=b660hkVgtZ)1eZu-=|i~2Dd3^&kC3r2hDH^WDt=-D*F;Dy$8YVoA6@11%qLHj&_s>RsS130ail{A49g-}kN1*TT!mA{ox6khYa`}0hNx2sj+eIxC`8tmIaW2Bl0-KBQ?dN$G%IRbJbN1^%NfyY2W^c!AYSXt?Tr6ZJ#<XGR#ujJ;c0cqiQ2MW03hGDV;Pb2V?_P_XPA(dc*J~R;5=@zUt#IlS2S8>ude$4d#q}cW6A`e9zjRu&4>Z1`Bq>TS&5b{``CjnIIMRo3m5jBocYKxVVh+ySSuKZ!daY}5T!u}Q;#DEVW<LpL^DtLcyR`dpBwREQ!wQFz$M@x?DtA7N3GRmHhupkR-*{RMdoAR){*p0>2D&0?P#{`OuB|*zzF+hsJa*7Byzyqz8VI6L?upernBQ#HHp156QKR%n`^M3aZN(uqYFj7y~mHyP2(a%A=N-pCUyQs`U>vo>;jYP(LTn_eL0q0@+Tuz_@VGFqyWJcElj*S=40f0vTP(o#{qKcp+I$<`xr4xE4%6H#J8AtG2ODr@Df#&N9<jaRbP~bHN+KAdi0*^XLI_lh*XLXX(ZdjlrfDwgf>^`6v+p(?<vb|g}pbhlId|4hg)OidpI!_ZU*61Kr$;gqp&6zf6X+Dr^J1rc|fa{+Ci_?*+yGdNn<D?ID4wp<c3IBaZU?KM5<HcTd0Qm^R?zk%+-^Apxkh-1IRWZhAfsE-t=&i~&I&#K1=8`WA6~b~<oP^Xu^UjQmrli~bTvGVyb{d|D=L)#I=xb#9kvkUhYb>N|54&3kh_BT0loQ18irxd0o!V3GI&Q^qkN-`94+ZEy)Huu=r$ianW#Gt%NJ<8k7y)}RK;AQ)DNsB9c_!8xj2oUO#gO6CH<lV9m2c68ieidNjaXXdrX51P!!gAym%PhV!;bPjY8Uc!Yhg|M3qIkLatLaR`w)U6TuTs~2SpMOSteL{hPGl${3picerVxsNZXXavV;<KJVN7>sQJnzq{|`{k_1B&O7F=JiOv@s>{}$k5W#@c5mGzvK(zF|qrIE~{XGr7O2iX&P?`DyHT=mfz!|)n2*Cd3K4Z&Yf^ZVtdKQ)>ljZ(x3zLBpkZDGl$cj0s-w<{Q;MW=B_sr0exSsErIu~iq7$C^IVP9y(nlP`$=yAd4y;{dFh^K1cpQB!*Xb;HcNh);8U=^uZD!Qrkye+hG0Z@8N4Bt|yn5_E7Sns!*!9yR51LUm}K#&^~d5W3{KW3=9qzEf|?ElI(@&?j+t}#f8cuRGq=!Qx=O>`158q|Gh9vc-%nyJnr_Fv&h87W&=@?cq2>sSU}hu}bvP0Zz+%*wqW_Qjkiw9ALX>QN!KOAs?fuxXd#zPHsH{!LEq|J*!@T<h>H9B`ry2xkGHKH|}Gjz4HRaUt&Po{Tz!DLvWzynxbiXWlZ^RYpmE^>VQEYEco~JQzYNyNw4<7DlEdQ{!7+ZDZ~bD6uW5q;6;EIql?eLA}^92Sr0hNL_}~*xc1>4eyCV{6pu%<NW9$Z4Hrr`{GThQ|3CwN`ub*88e%{_KW&vL%g2{;D#KRs~sscCAKo9oFws~d|}*#6A`Y)h)-+vyi@%L@9|+m(O!j@=IbhXi*BVd6L0ZJEz*I;1i+SuP4a0fBO(VvGU`qBO`!|ixVWk_Pn@`n>d*uUKENkMKR2MDH1{^?5USdJYf2rsr+~Sjg~}L*`eWL280BI*P6|KQkA$P8yu;M*VQ#a!6-lUim#EeodSD)bT}8}VY*KN2u-|*ntkPtLyLzgiqQqymr)?gdtAIaCj0U5eUXfMsP+DwVFHP%*+vnQ_L-e^$09o4qMbKN1SAB9@tLBwEd8Hm%cKOK9adY4RL!n6OMD%PyO3<OLucjuq?@e`GK@<WSqOXc(GNK%usBg=vR2GZF+EUp7o&a;(;aIWh4Gp@|Q}D{m<{s91CFX!2;s<SuiH&b(8|`m!njVV`M8n$t1hrzZbV~!6!olApuU~~lFUK4zVkkTw7q)CHsn$^WNQt_7Tit-e0cT#X&BYa^Xp<##pJB=@>m$^b#x^Fo+SfC0^2a4uk*4ir@>=gwT^m0r2R{jTX>+rCyM+7j$%s>sT=futJ1vo||FK=$B7)&se!y>tfyR`vwSd!+6+y=aHp~ZKM_8Fav{FpgIFW*|cNxWBHFUT$>(O$ozQ(5{zu$G9h`s6zrMue*=QD;l4P3F)@g~}ui&S9b5ZFu;%bQ^RU)&|MBHS69_`Z`GM=8EzwPMUb>|E*BTq=PO?bqBLS%2jhGb2eA7j&ng6W=VyNvCSXy-#nLx34)W++tY}#pXep$-JzqTYMA0Kn){|$iN2{F!HcVyM8-PE?igwv!$#WSs7T<)TKPV2d)n|(zUXm{2$=;-+)odz;5<vtnvGWp^~V51W-YS9i*qCW??r4k;w@bW_w9`+$H!v*(g2?tSrb8lU(JZBTnJqIdKMC%;2BB-7Qh0aS};0`NK&c9tzhu4j3_kSo_y^^n!DE;f^X4J&EQe{H4z`NY?S0n>`dDP4ZFdWMzq{M7Kk1-$P?OZtadWXU5hxx*5`-ckiHsk#R1F*yl7GUI-e6A?0_TNA`wyZDiCB@!TOA0E__y(`Xg2-zBRCNC({K5P2x`2Mm%E?@Aw5AiJy8P$TK);lZ|@AH&EQ$_~V->}=BPB@jJXL4djy-p|54pFe(-)yYh{6&_!6PNAkTTdnBmpqzbG&K?gFT5!T3PlnD6gAD;1ZaGkOvYQUf1A6k#I3c{4QfMszp25Sc35@Y?TxBAiCHzo-GQB=Yn=XYNHeg4ZmhHk2Rex`X=fD2sH^)g549vjVU1l#|FeqK?W^Q6N2`r8oOIvGi)rhJ|-2}O3SCOo!9p!uP0Me+ydW8f^HwvAcM>DVi@H)FZ+Ugy`Q41)STq2N&8pxB^lp!%NkQRC+LV-K|Y{@^=aYtd;4c?+8wQFv|!4IX+0Z5O2+NU}ld~DfthdO`GlEeP<o)XO~BGn@SW{#kH?!nr_WvwoCYd(;=@3u^oBLi;#nfTBB$HL@amm4qI?I3uXyEE>RT^~hAXai_OlrFL#B%O#-FVtiVotXUK*WnO7q1X}_Pf_a&jjE_~k4~%cuMs7B+9Mbn@Kn-15_)r>62aV1ZEH;ttqz6a9{!ce3R~2zX9)*rLvI)uLL>v?y<u&TH>akN3CM5sqf^Ap)iW+Np2`12NO1DMYdPAp;)zpyfII}%S#hugz!EtYP-Qn7V&XI4A+1xQ$dZM8&h0g$Ear<FzfIJ|NxN8ib||vt3wsb7sD`ZF3rFe*_OJ8IBhp9e^wSgh?z)xz%{}NTo#=PbZ5;kQnC2GU8(;wjXGf}4k-LC01-H~4lR0au3K~ccsiAWT%m;5LT18nR;0d&2sAXo=Q5Gmgd|dwzp=PU<4E_I)j`QmPBZ3gB5F@fcXHDBNk_y(e1lY(r({qV-<b53lTp_b++fcCWLg|j<td$1u3!i&!RbsvtB8Rva5D6Y3p95<em=&mHzY;Z#(9ADM+YGQ%SW^kdL?;O@n$I75P1bk{@LfDRhQPlQC9QfRe?h}ztxim%@;8!CQ29kogvGT5zfP2X0pwVq-7*{EA(zSR=W=nKy2Id)K23!9Ry2??i$?+w9dH8K4URW<p13PuffT?JglzT_8FZ{XUul(2NKJk7(+*nth}o_N3Mu1Gof#Gd!YP-JSJMuiu+n3JRxSU=PMxVWLnv$%2?=M|d2Y!_a0Q(#PR@kIKn=&<W>Xv)J^@r60s2f}4mdDxn*)GR7NB$HufWwB(>jf<1qr(e6mf%!+gYc;t-=S+8N}&jp9qmMNtvlh$xU*qLq-$=ECJF0(E!*0P6y^SG^)&$*dwE*tR7ASwMT+zG??e?<E>^mq8j5Q<A5|AP^Nyg@G$ojD_X6lzDcH|E;~?sS1%GIXrdfK)!Eo^HtJ52eaUK+)m&6}|K;|DU@$aZ*Iu<wDA$~uKnv58vdr7kTglLCwDaY}x$3EE-ShWQb0T@vJJv|wd#`wcBIF4nXyfK8A0NvsDW*K4KjHC<qMMAlr<>w!896E&&Q@&$gHY2dtrnZqqpjK|Tdin}Nsd`NP58L7)APu?{1!WLBenfV6B#M3`d{Dw@@Ea<k6ukG@;Y=!G2jiO=^vw={3Q%twEiTs*;=2e7j{cLnX-H7Q^Kv%IkVj{nz@e%AX2Z)><$=M+Nq8^%hqi>jQP|LYbnKo<8{^<13*fLi}3PY8}2Dt88u;oBw4qj-dGn$wI`Gg^7x-#nz~Tcg~AJ^CUm+jwRBSzvFWlbyHxql<Kc>h3Wf*8C-g_btqBFoxn(3Dzn-|4ZZ#neU)S}qR&Tqdim`02Y%_LspPh}ShVW`aYQ3;mS(aHE&vTjudevf*r^x~l0>(WlQHfG>!^g?v$H-J_*ofG`;RAH)=DIF;ZH$qSWy~A`qNxg2ig@`U#x_{yss+auOU)e1c@U~tP9?}NXPY5nfTfIdl)wv~PHM)U?+#DRT$wTfHsEAl`ltO-!=l3%^;WkTgV^?t4C#oEvs!N|(1sGkRL1HO5Qx;Dss;==-rKEo{#2Z%Z;UfQ1@yqdqrebwKmY;(&vGQ<s>EO(N`JLlBK_FD+b^-HH`U@;K1M3e;d{xPlBw*DGs50sJLdt$6(4Ol{R5rN#|cstq>{&!M1W2eltm0dDLyQUqADh7z|@?}$H%K&M6XRDy8!JU(DFiCOmXUpZVq&!m=#2185tlLKxigTM7qN>*`I_YpAr$KV#H&KX9P>{9;Ug$p`J17o*Hb)JPoUrB{Ok<9S)jO)YE%b1{sdUHpOhQ#t$pBfnea}xm-4kw`Ga5oOKAvIGNlf+byGO+C*^_xspE;1t}FIHGDOKbAt0xqKA+2B<pxenq-64I;6PA7DxCtXu%t_*yh9f?Yt4Za2S3(*ag5AQu8U{dkQ+-HWH~2!HbLDGz_R|HH=88R2bSZil7LyFaRVRk%;5bcrX-@#vmGq{geSml1)zqN(7~dT#V)@98v%RgA5da1Oo#I0{~C}h4B-yVMftZh21u<J*qs*+C;o1$!*k1-8N&VDpeiWk>`%K%yrZ!$6tgdS7h~k&1X7!d%ew}BekAjrX~ZI9Na+oPGcU}0W2gKF_!ZC-FBfG&gSl6?+UQ1<IluYd+ivn<Qh8Q_%=s{5n%0THDkJpNK(IYh;-2k!^Z*VM#lHyw6QjgQ?wz$)6?D8m27>C?sHzDw(CcOc}0l+Sx1tsM>PB`X*8X)kW}-wDEOHC4r{DRK|ok0r}&k??;$yQqr(bR0P_)c!!!vM=Qw0a&2!R%0})!|Dtw$TK0C`YUPt>zKkVg81iapmEfn$yh2D%aO8{QW)<|p~xAX@9#KI+ck4W1|P%OOTVq*EBRoNbR;Km-E7(VI>{#}STkX9@^DG40=De{n+D0#+d!aj-50+TUC+&#N{w6|$~xV-Pc#b=W_&(<Dje}GoNBX_gcR`SKhdbQ?mC2!iP>o!KYfO56N)HU6{iVkU%-_}#cMusB(EWcmQRwGta6kG@Am0)&bI%F_(;bw;$(e_qs1jDrMaglI)7%Y@*XsR24KE%8X(Duo^pCr8KQkTJo9s!+t$4z8)3j}r41V9C^f`3Adv1k1;tr2J-B@yxL2vx8QF>!(T89HCHdfqKU-g79>0RS?z*D30crI;ucL6dWxp4|KAm2T?e>Rhvn==n@rFJy$)oPy_KU*3#kJvj--rU4531hGX{Q8QQIxiCM$gsXa_R&H{xgA~8J5b?mZW)gsp{l^+C)6%ZtV39&&I@vAyl_YPI2}v`r1*<<^sDvdScY)Rmtcq$trjN*|Nss~JP5@WL3l>FjBMt3YL`+!n-cJK0oW>Qpv*VT8#3lmhkNNy2X7DBKeuLTCWiTO~utZZyBWT>xlPi`R6br%lfxPNeE4{&mpV%cgZ%zwbOq{4h^Ft230AtPNjUn8^U}YL*ML#XrBh+LK8-MS++R2{q{fp`mXoWngaB!7dmfY9mwhUe-an@jv!2bm*;<_OvX)Q5RF#V(5FF_Zn9F$9}po>r<pCabGY}<E}%*13O%eD@0{OUna^f^ZV^^K!-TnE70B1lRX6SI81sIfhLXGYmb{2$Vw>uqd`b(g<@^?*?*ybn}!!{tCEGCbP6tFQ*-xnUiTK_+a}(Zxl~$<>NG5J$Ck5=&l67wfLxHdqPmgjk|A3(b#lvT`DZ;Rf{9oHN{LW`3)1W{T=SMO_%62?FJ<Ia&3TgeC!s)lEhyRl}DN9@H&}do?Qs5X&3#{`1+&ln2WGSoe*oolmXSyCBz_gewrqWQ~IQTWiACMvIVuL$cco>6F|LRplgdDwpFJC@7$?o@e0=Hu_A=lOexk7o??8d}NxDp9G*#e;gW|t{o6of{mz#N{*Y$eyJ03Z1hG8x2}=YhII=4wbe=L)Y<;^*OzNcAC3xwD#ZP_uG>74`YZqojVa>ndcr*x6js=!udi?|5Tm+QPYkQ{8JJVyw0?0vl_i|vFR5m~xp_I}W<-IzE5BpmGqE^pS(WwQAn?qWe}jAyv9?2Mc+v6aq`U@j{&zKToU8bsB1N&x1)3<>Rr#>GY?vh^xi{Z8<OO|!PEUfrh&3X>{ST2sn|5b3fF~svhjgih){-^PB8ZgzNw#G*fy)&7k)RK`Mp_qY8sWw%9fxRc&!e1zWNU;a>oz4@<S`61r<$z{FRYTO=^P>C`mGDV*fa{hCSgmm_Je{m?vIN!p85r~8+JGH5RM-Y5(c3Q(v+}2kGK}3G+4<kUzw_nF(`HvK`(_mF?%TLttbP&0^c98k#;|X03bC2`$|95;%?cSRogi(io$R^nBvtz$SR*}9qX5wp--OKWvT7{PiovItsqqQQ9xUE-ESJ^Gb!?46-?o76K7h?>w8kk9oNS9RTn)tnbYwG!%<XFO<j&5+CbM@9+fgl<3rBLR?gV9H}s~w=$~p?>-dMyD5113X`rTGssaNWaP_4@65PxcmG|Lo!b(?X-pxZIz8~OA7*Z)NVYe@Z@8XBaQjnSZhz8JXB;dipgX!qy5yxA=6rlsz$2DCAjM}sz96ET+IFX5-kt<8Qq6pP}Hn4HZljP0vcIhZQOwA-ASk`nPN-*Zs;_qU0*!q#H2O7yMcm<>ibpXcLb+`Hy$N!KtT6yiQ=}p8IHIjX<bTBrO)6VL;Bf3$Y+pi&?%|yiqN9UyqCWu}rXxhF3#iGN$@~HqqMbO`9TM@b{Lrx^!i>&V5=>CMRnT~fHn$CMWedFfeWI9WD${0=my9T&)7Lli*15(Kv&Q_#=WtAP-!j5h(W4yKzw`7>EgkXcoSU}DncTwPKDj#T2BpiG-*RnPi;~VwnnL_9Eg6GhGBppm@R7O-!wcE`vk$Yn=Y|MHhH+v=#Rmm6o267sD89*7XfhgsvHYGBsAyCGa7!RQ|3I)+qiZJd-psY!bzzbNpxL^Y7qt2<J#PMx(WmrO`h3ce5*vg}6@rP&Z5i5K4#LAnheqNDEesJ0^P55?0$f7SFW5MW#d>UP5wdg^J*xbT}f;fwp@Q>53YZ^>@XCn8&q3|fLi#p1Ga-OsyXyH~W7SYTB?QUI)$zT;`OiIn}4CzM>djaEiOA&!by$hZrrkI-LlH1&qAzq!;T}QjnEfhC&<M+BE4S12-^ruHu*_1yk*Wt-y^b_GA3Q+CkUmSI<B6N7QW}Ze8`OT-ga-CYU;NXF28fln707&3@an$6lM21?9`E7E`a=xG08{+G+3V&XEL@uJ6!k8;8CrpG*5597wljjhwz~!XryZLr7BcEy;>Su;nIaeo`!(+aJGyqV*tGb7Fhv-@lG@GZyt@de7o96SYCzH!Z-nOX~+Ae2M1O0*$Gq~>vbh#d^qgd>=y&k+~K0(5N7&_uYjKk-M$?A&!XW=YZjn|uMyyh+3e!(%x3H-;?iE1$6sw5n2qlbYRPuf?)PO8t#WKLz80CCM(`5c@&?Hp!q8IGYx7gQfp?v6^hnM6O4v%MC&JtBMo0|o5y5OQKRGsrk1F7PlQNy~_<iXg7usRIbYmep?C+9K>;<3c1e5{ccI%w%{fuQN^cGw3+ylo+`6U0Fqs+QQMek8VDv1P?|MkxDQrJd~2k{8$+9+{+-vf_9sW97093l1?-vks{`nI({Vz`AZ1otzYSvjKnD(Bml<wz%|}b1WL^Ufhb{_%+176O9;2O{CdP%wym(|J`_P9vY*yDX{m`BAL-K;go{6;WYt|I7->M%3!oUEP_=_K>@)^M&kWrHnMb}?F>n84zJLqXC}8lF2yLJWMEi1RV}xh~K--$7LeOtbR(`N^o4Ph*uV2-IO&tzZaPAqW?<(k}cbS?$=uwFv&<t?-(<{1h(Q21kEYmj@0VdBMX${KMp*P3~p7(qgQLmZi(`&fU=?sW*&Il6A`*$+w*XQzVl)&7jvwf!^VB#jv5Rx(>3f{thh-9w44CB7?$wFTN*nYt}SSJh@2Ybj<WP;!=kQtgiW#yooiIBk418=OwqApQwh6Lr^G|h`;k9mkE*uQGL_oYU0K9hVIY7h{m?72N7Ye>~l-$b17<Z`XD0k^s}$r7rM$hUA3Xn0vPn>H|bv)ec;M=7A6hRv1l-JlOG5)`Uv$lxcTzz9F0cX8K^Ne<QZ4rwb&wT-GQQt8lJBUxq?tQwpSoW+ABUEqJ*j*{(AXQ17l++0T=c9>^kDQT#$6V)BNnCsSTkEOURL~JtQe{uShg&DRDU806OkgX>FlF2>O<<D$-|4eOb+frg@83|8u=?j>rBxf;rk9eFn{&JhO$*6~mOq+ZG(d=9j)+k^?^A#$_1at>qIDSW;M`A>JNUw1U`+3DLbpD4B9|qpsgN=hsVF<wt?qkFs!-9K+NH)_}@e$=eM{knBL~HE-m4fgw^b9${r_z(Qz~KK56f*Y%$pki}b7h}<-S@L-ahT}p{>trVO!AB&r&YLU{-3D-jL<530e$k2W<3ez&(6y-$bwrjcQEZza6m@vN`EiQ)ah-MSwU~=U?|o~OfUOS#?ZKmsV3Jb`$c7Y8JXR88+%mM1oP9A|B0KNaesGoohA%HCD0!FL^Rved@cyCJN{7L&nvXw(mle2iSs*hd;^T}Q8ThjVA5`*y0}(NUL#cKfI4tYk#k5PsNgcTBygvM@7AWg4d@ugVWK1Ry35?0i@SPo<q+piQKdx%cpCG&t=Mfm*s1;*=Ek@yyxB*EvYOktQ51nYTm6T<pJM>;r2~s~Z(78NEue|Gq0-35UO?prMHN%e=>N244%&N0iS=wC&?%>Y@+$ctleK1B_`|4?XDdQaB*o*+o1B<mlJgx7R@~~LY?JLFr{RE(+NU&*Z_3$i$1q{^i*edWY1hGPW=p@$lfi&sMJRGMySf>H%fsAe+bd#J>?K(R<H<*4vi1S8z}i^#9SKIef!08fre^~MS2Su~yta6cK)gzVyiqS~;r4A|1+A5`_RP$ye1wxiGuNT3HytBd7BdNWX`f15UqcMNt1Pt$=2)lok3~m8r_aG;B5bqCpDUrgCt9U$&S5M%hICk~AxI%N^oJmtP*@kkzUbsH$ra!r9NR9zji3)=^SSN&tyFfFy7rLT><(BC*GAe${qAW0#dC&YBv^i9jT+sD-g48I0|PRc<&sU~D`UcG4><QjHmnhP-ZgdTNS?ZdUR85$O<~Y6j+w*-OA`@1Zgj&$2OiHw)^OfNT2<pm9D?)`7!F|}yaLZPMVn-Uh^ONytq?r#cggdfB)P7!you)y)6gjG^IESY+K4X7p}vzVLkf*f#bAOkTVGz$R67wTfMy0b@Jn{@ac-B4h@%vMI(*nsrb83_1OFHET@3Nc(vQyuKY+rUB(#IRot}GX-5KIa4MqVR?oIr7j{DK;zS$X*O2a2Z%aIWz(P?zSp6Uk3otXAG5t?XXLsAF0j8_B@NUhR*gjq_h1I-r{az7r21S*SV$5>s)=0Yo4MD`$9yl}0_-jw_lz>{1ob57a(AQHU)6Fh$c5gbj#hOcvTM%gt4x_|Mm0HqAFot>io$Uh{&Wfi~$$z=a$nA~A~lAJs?On<bkeoe-jV43jz9NyL+6HetL*miHpeF&V(stCMlqgKt6wyoSYaLSH5NgX{j+iI~ji6B71QxI|7fhVhK#d|HmGzkP+Z}8s%Io#zNA`g2#syJDoR_ShyU%r$D*3*s|Q1-59YV)gxd%SfzXN)fsdhOtMn~-#?tQHU`3)ElewDq{s_v$=oS^ZpHs`8DArO|L9(Q%X;El=*fqW&wOD8po`u1m{Sz8v2(d2(S=_c%rjFh0K{*dA++T*R%zVc0Gf$pJLl6Sb0EI5^D_BewS|;&e~vZ7!3#niS1;%5Ku6QEhybbnhd1*H$8`hLOTDnC3UDoMXB;NxxktHFN>I1}JGK77HjkqOX&=wg^Kc<=32KE2WHN<zE9FMU}mMgwAn>oSc6b`o3PgJ9Js9A&C-(9om$JSM+uM!%x=(Vijt_PXs4VcP(!p1V6kC3xdS3K)qx!%6M{R_@ZjZ_zGX8xqTOPXeiADoL<1x7#D}pVKSa5(E40U&5U6P=!X?^0>5AgO|ny9tCr>!;~T{R7cJlOAewZQK&u#mh2}WC0NC50g9i1IJ2l5cDmw0K>=SLCB^^yvrv?T+jB6&ZdIsrjznf-lkWY*eh$RE+c-Ym~&ttF%x^fj}qyaS8fQTG_E?uq(DwN51!!^hszGgamx_^voHz5fyP5IRYWkaAYcza-WT#NI4(m{|s8Hh#^7Yxx(Bv~Awyng0Ov0?HjHDGb^8g8dfE-9cm&DU;5b6>faT><KCL3g{XQfTC+i0)_IcbMKD@S}_<FCxW-?41&Jqqeza^8?gu?x`Oy6v>lult+`!H<%vS{cj=Kk?mhH4(1VfVrC$)#FOrfd+H{Z8(GlAABsdrVsW8$?rnqlL3g2wMZ(?*0ckPq{x$+i-=bmS=qPWloE@LraTsI>x>z{jF;nonKQrDA?+vEkTwwaO%Rjrhx-ZeHj@;WX<W(T<GHhX)0gz4+SkzyVkyD0{$ingGeIa+TR0KRHO0FO-LAP>_KzUYwLIJhXUVslN^gM^8_$f5}A~F>*SmnfIBEAXmUaHX|_0LjppT`l`IEDVEaYJ3s{PrLRZ_ARF0FGnU`0*PC5C7;cO-E0%z79n8mN{9Ov$Q5iK6Z{2trW3eTChSDpTq4&!zKXvS&NbljCrjY&4k30^;gf0K)-fBYnu82bknv33VyAVU(FSFZVhKEHhFa9;tNAL9gXA!Vj@d9(%@a-7ug8r!mTYK?731~!O0Zzpkxa6by&fIof7c6;<u=*=v_R|cfV1#I7DYKCFJ!e^Rvjyv=t(?n2RWp6VVP)?rfJONL4Fgsx(~K9?78D4l^Mn3{^V~4((*mRxq;-%5J!Dr(EAc&Ko965q|cbR^wZChPKO&agXd3osS>$L_|_#kc--BIDa~d6W2{Ub}r8~wm^Ga<M<I&O=x>8!^-XzH;>sn@N#TN7P#mk<ldtm??se-a}~Rq)k`<sv96!<RLwKf&`D;uxA=UpYF(MQl@%JXY_jYbu)Fb<*WK<s$e+^a_MtEYKdqquT#ZrLldOGn(8!-_1Sh4}{GazDPs>hxXRAZ1Fd7&N;?kbEP$Nw!CqvXhP!bkl8g>ntfI-WOdN|QqCLRrg*lIB8=A%gKA7REf!~~wY#HCKhL?}tw9xm1g_MF$Kglt!mh8Ywn!M3>Uj&^A?I>RzXYM4BZzGy^7v4*qUPPAk$>T4)895Aap1nljLVPXM7TLp?Q320IHW~>5!Y=Uw*L45>ckcsFzE`HJk_d;b_IJ8U);W+yOvO-4;6vCv>B`$DN_=FNr9AA}+IBH2Jw>8-7v?M14+ND(2f~C6pmXqU~x2!n~l-RE?-E71eWzNe_kA66W-^m2!Jr4Zl2joKPX5QGp>?g=u*5B5q<TE#pX{6K95vo)Q02NrvJ+ppo$5*+0NO7%w1E$?z4wYq%11k^s5OF7HjxbJdr)<vi{010*57JRX_Q7_z30&w}p3d$H^;Pjmj4H@Uucp|-Ja_thhEHT+b-`wu9Z2^6oO?$<!rnjCZ@|QLsj>5!#2-o}5}M4$F%D8v#@nEt?CR4tK;L#f=kOSTlrmv3KL(^!_#Cea;7mYDzKe{ndLtzpvF=7nQ*O|eTOBkT$SNs}!aR_%g4&Rm7gaq{>N`o>-$cF9C?P_^N3o+Sv|*d#mPrcEe7LIV8n$orGs9EY#KGV0ojxRlqW3(0;tw)Vaf;f0C)c%$ylg%~kkE9&KR1k>LQ{l5UWT{Ec_#6&M*8@1c#s!0vbZMASqfK~Mp{rtV8vaq)$f&|kZ4L9KSlTGk9(CNtZ0U}p{haVLIRK#QQOdWe1Xntfq&DnWa{Y^mo=0-+cLO!2PMW)uOpu6nTAHUBIT<C>MBfPW;*Vy(r#-iD`H&Tiv>irFiiLFbtVR~Or~7I%<5oyPhgq|d%zbD!5IHgvk~m<{wt9iq_7&OqjWwl?Zo}JqYO%pr&`M0;Mc!k+i0p>0P*)$*XA`F!a-jmpo@{o60xx&LD7)Ru*KZ~RfJh!pj8EPC~WEUZfR{Ws%St&`c@8(gSK9BSsK`lwq>cti{}ce&1X_OeDfJ&4Fn1p{e9KpEK8&7xEchFMuQ@rd8}(rt=GTZJ(9@GFi9(ZJMF1hF^e4$4}160@BOi&*$9Yqx<-~`Lihrx$#C(=&&gWesuD)Q?sp%a`!dl)y%SQoNq97b7#|_&#|F-nKiIq=HDjX+3T;y}nuvug%IfKY-1LeKabc*iat==Th4&Vf^9QGu0X(#2Jt#O0SBV-TrwXL0e2YxiQ8v;6Z|I0C&Fn*dW~aa#D_(xn>N&gciy6wC9N#o)ZyQC{5<Ur5798TkPF(?P?CU7GLu|n*&CYg(;OAHlc7ThofE06)A-WA$a?5IJX%6$UT2qV{^X8J$O;mw%0zeaq>V_j?(iVQJ5fUoV!YyP8+d6<+sv~vgBut4&4LI(Ios9X7uieC*B|r;@gR}lsC(Ikik(>T&FH_LEKxVv4bQF{f8wiakmtPTx0)^}l4=ss!#eVMcs1#D|tDL9C0AX)=M7)~~%9hp|r*XVmlI_+wWe^;HbX6zt>O+($a^JW`&~RCU5bkJocPpkj4r1uDpo0KvX6(lz`27d0b{epPSe^0`o&MYYs%M>cjrA=--=Xli8)f;7)=JK?h$6LjHopCay_mnUrUaz=AxO|spVUJUHQ5JE+KmApT;;wheVYJY0+Vj^9!v#cVo-z?I%NnT*Ym{=pA>$Hxra7=Zj5?B$o5?#PQi-GEZV!TMm3{b2c01{Op6Jyv2y<nq+s}4np4^{uM<FfjC;{hr~oB(HrB|^`jAJrn`$0au_;4`zVmGw)!(LxIVN##4l650dxW_SC<boKkHrZsfgsUQLhas#9fLgsK~^^Y2h!JzGLWZe;s|-=FpWmC&Gg9{fdE1CbBN<9SgBFusT(thJjEimATThVvH*3SZpOJmp3)=ol&VQgdAS6l>@CE{Ez8FLHPF+@CCUyL>;3OM<uh$OMV`x3hSGWJPUc6+RiP#sr%1{DMdh8St#NrBsLCllZ47MsK7uJVg1pD*{p+?c{J;g!cGX4V8%`{;I^lwn@|JOzlaXPNG$k;1#8Q)ulG{=7y-2jYJ~KT>{Z7tfYDFI2!>dSrW#x((BsPW)De_`4oYN^e$w&p1S(eE4P5=kwGdWz6Ab}r$g}^SM`A}R;i}Efc))|C;t%00&_>WL>lf8bOJ)0HhG!$<Iq>MMB#kz_I6YyHCY(i!uNun;0?<k6Tea>*Lid((#76#&XA9llHiV;x(Zlf#d0-zvlh!heZ-#6gF)}A=S4X*NBiFv$bVeA5>K+hw#TJZ$>f-RlEfZ{hGf#CD-IO9-?)Cb$hd<qG6fC71j^cO(NKfvN%lQL2#p$(^GQQN2Rjzz}?SxOLR`~p*xLj9Z~g~O~?7yP27Fz?k=k&%&yEoIqBoAh$WEcjvhUyvEC!RcIQ!(FLPX&8OK`tj1lg4;@~+k@c~*2l{yT;Z?~uDya8=8sAtTjYWs5@JurkJhifLY0&U3{cBeK)o;*Bs?Mc`W#tSG5P;Q`~|iQPKbHu4FikF{nPIR;W)3Ayk-3eE{wwFJ0(s}3R*||00cQG!2b4X=s^f(kyS|YCJcg;un6R>^{Fl5p{``W7jh!ooyVMsE!A8U$Sn?^Z{TJMM_JqrhPWbAC#@bkB{#{35)Pv!KiF+Vb<BWCQ)Cl00V}Wl1+ZBRxV;O#-+rK3#>j#ocl#D~0(M+${LU?XKqImzcMOQ~+uX7=fMA<k?9L7rUrA9$(PeV3<o7If1F=Yivr}*JB*y6hzRnw>my+SH=q5Ae%}R*Qb1bs63EXeR92n2cr^>VzT8?@$VCiqA8j51U6@SyfG0U)FC|mp;cvX!8p&7nWJ1|l~FTaJj($5B>^_^dS05faPM;s)0MN={R4HKaiz)WzTn0=??<q4Oy7_S8bxIl7XC2kz5`Alsoeao6k3>6QItXxzR2U^cS<bU+v5*-<jrU}N$TmDQ|1hiSK5XfGNOT|N%igX3A0qM7iv%<^2K6|8X!{JM_zC?QH;tm*AMU!zL2qa|@dIgIyviXU%qhXBBiPRXBmt_I0+CiZ2(#iz2UxnXAzqv@G6UMZZlhl#tFl2Rw+EoB3z|kpp>xQYOfaY#}J_2Vp4qP<JU~my`n-)G*#Yjiw?x9KmAy_cO4U9?HL7n0%eSls)wG**i^#8+AYfp&1Me~AglL*{|Jg?f>uIpo4r*J$&sI+;iBP8Io8wZCn|0g$?4RW+!F#@hukxLS)wtiYkKpCs0Ehi@+8|a-okX)N}<AElurbk6%o#VElg|U&5fd{5uHxUgv=x8_ia0fEh_Fi*fB_j%QPDawd^o>arvsQyu(Z&QusA}eDU;-@}5dHeF3ILi-ph<m)!<3)7-4=>o{Uzw(pz|Yf<Hj<aO*_5NL5pFOh$QBCr*fN~XYVSxzi%9_fe4`{^;@<YWX!<yXl1FD!I&!|1gZ2!+!8VVFqpE%%hLQjGoFg2@LBDodP9Vw9&9&Yhyc&FVJT<=l!>A^Q%`q$<E+yqu8IILV8z?_9nM^_VdRsai6);?tNUV%_6|1;19>Z6!lf|PpptGbVk^@w2$qS-50gG`h13s?^BRz7`CR=`u$<khdnPi%`unwpWAHYa2T5FU1{V#ZL8HNU*K0+F*`0D?V}G>1j9h))`%_r<9t4&Wq<PO#;{!Gu6Wmp-qiA<B(B1PW`UZoW3s`akplX%7q-)UJ?s*h2OJNTnpw1P}fzpMDNI`}t?nwnBv4ST(Or%pg6{CX5fX8w7g29PDut$+c1U?k&-Zs+|?VEOAc{4Ub#?Q7p`b*$ph`D}q6wktCe|<bXUxe`HGd>&3bRfB)m-7maJ|j0iKfiEf2cAeHmnUtZdzMOb1^z`S8=f;*tVM5X0&hm7^C=OUmuwyv1q%-dUL;jL{{t0`hZQH|Nt`^Xl_B)l1hS9tkjNk;1p&6_gf#%Q+Wfzz0}0&R7pTfkZY#7XS}HOemm&ag?GktZ5aRy{e1q2st?cg2(*1lr1d{%5eFy<}0CoU)0H7O}$w-poPV1s?J?YFIrGNP5s4Zo14?FM8Pi&x!E{oB3Mi`;buS+rd25@KAwsbj@KG~0U0f7H<1_urcy3&G!60Y_QTC53sx}{u`k$P}7m_FNEnkRhlxPViwOtof=wW*+LcoCRt(?8aks7RSCHTY8vHd0suBFP?nJZDLawX*OKmow6cbPRjpa8#B~!iMGZO$$@Ncbc4Si}W*%`oidI{IkA{d%kZibJmEj)uG*};5py59cFU#?gj~cyhy?^^pE9pRYZ5yE4D=Lov6Es{CJl-Omk019;GKgHny8QeGhdr4+R*j=y7Ju<!I|%b=jhw9QDij!v+Wv6fOc#0<Vbr1Qp7aQlUPD8tstFStNyICvhaWB`B>%ed?X~iA@+i-ldvXc0V?$+_LY2Txy}*JT(uw!F&+}jod@=<@?$gpGA^K+s)K$y_KR>BSA0j4$imO^J)wb9|7O0xN#iCb?e8WP7H0vB8V0%W7_}dL76#*GP5tP`AbB0WKzrBJGG^&2b!*Nd9OdV0#=N9w!J|>=zOJGkQnj!*?xOt+TT94Uu(Myme1z~TscZtY&t*pPFGZZFQrsd&iZRjJ3^n|Y_Ujm?ezzWj7g}ZduBDD0D~X^3=D^bgyP9yGS&fvA&MXLV9FECR79r06-zY`0Y?A`1^@sENB{!R1ROX&Y<OnIhG92RlnxsnZ74glFz?^ByzLlEC)yWkNgBl^@KsWcN^11QXED838>YQg00M8|?1nLa>YPip-Z+gO{nif_pzOHtq~MNFU_Tr{Ny~`$j(hR3mL*h2;Loz@<cyOxuk@A9`b({XBZdU&2&MUZac^c&P4a|Z5S&rN#M_NXiIv`K(>LbcTKBYehSbk@#4O)7bCJqM;Au60@VjJtT6VgN8cwop&$&JXT+M9)vHUOz=n^<~k|~0f^E}2Knblp{7!d!9RK^Ts;?9Zpw6-S~Nq}NwdZ8x0>8BxK@8V_*!yJk8he#TEs=317PZN(dtk9m=NOOYR>8wCJ*{Q%quGMOl6cXt@wQ;&gP|hqC1Ok{%&0(gzvh;P5*jqR^1>1Jmn3X8s>{po7m<ybM?wzFWzD$DEr!^>sBWF_4@O-5q2VwStT~>HqPgu$hHj<Bi4Oow0;^zBu$(3stuEJ@Hf?Il+XlzuPnW&y-OSS&R+bwSI56zH0xcSAY8WAxw<nlqyczs&{q{;Dzun`U{W~*5B;Tl+R^?RX9-E|*t^&D(`Onhs`$3_I?*M$PCpq6A4cF>`HDK@{&v~O%Gg!bXGYKv+pp7UyUdsem!w+c>5U3N0Ek@rry7b@^fE7DbN!Lo`L%}uXOD@MH_LDtPCu*cxkyX}GI`9(zIoa&qZx3i}W@nG@V6082_s912O?ebdFbDCfhIxgZ33$UGq6Qm{Js2Tsy-^c@MD(rbmDJQFvezaU%^cE>LvRYuxO|Eh(GX~_rY8<f7!qKHfz5B!!tT<}G3n0FwUbpcaU|Pbj1+5m_Vn3f>j)*iswvh!vNvo*~SDaC@9lsy|fKRmA2RWZfb`8ePYiX@8>L1M|R40Zyq((>|jr<<JCM85pLGq-VSi2E0GmYwUKEJOSNJyBJf6tSx>!nI~fX@j+_K4I$rp_%FIxYU>LQPzD?P>8u$R#0Zq4W65-8pl1coKP`HzoIc6gTCMq4&$ej*bb!-`qDOq07e`EQ(Zy^}WFXcjP*{Li*LWf^7f*HG^awJjTqJ1!YJcV_a@%QW-`84+B$YDwYR-ktD9XqMgc95oPoT%+oJ%by=D4nyTGcu5Sqg-ezOSl{ga*w@P6lxNHm<D^Wr0Yqq>!KXQXtJ5XZq3<|)z?00Oeo<z0u;bt`k#NY<~!jg=XZAszq7rBFsMhwFgqS$mPrLV&zFNdek9O?y^Lmg~<VJ9l0xi1NDr)6{&@D&5NiXgnC1)2uN7Xit5xrs3WElL`I72&N=hd6$PIb2l~7Uig7#@%vGy03wN>s{yyOqJ<Pxd=AvjF3+57Tk}CUqvrf-(NUbbhA4-1cb9LEJ|8|j7o~le1ClfvVYM%HyGm&YGqQ-zQk>s#SAT;)FJ?9*UJso<Uk)Y?7#u=?PvmqAGFMLaM~)MnN~HKapZJRT3gnjCC_o*8WKW5IoTBdNk<*;9}Cqx1c!E6i4)fC_Jt0+=D2D-hnN12lJkj&+raroYH!E+4LzC4Z>@z29Y0#_VvbgfpUTc@$k0PB1S+{D;aU#4Ft?9g1E5+Uh9%V3GGN{#g+&8gYNZRMhb+FxE%QXj&fQCjF|FywIhc91A0x!n6o9Z1^3}Njf_1spp(}-o%RCo6Ao}o7L#Mjum0wH$sRE-bSI(zIyUre_vj}SI$e|}PhsYxX$eaJ5l-1-|?5BGHknJ#X<eLT|Ld&P-EiF0!WnVP&r6l@CnIZ`I*|eQRN%l9)<EK{uD)#hH6Xyvv--3<0+kO}MRU32kiXqOK+Pt-MVT{yTpj4%`U{IAB25J(q=-R<jv&QLe2SvB??CYrZ+;dt!2HBtjilD*@cFb;<5yhE{Hm}>LDWo{z#qFbn_a4=P`A|rk+EH!xku=BB7JX*A*RlYdTnr8)7R~e+%wbnlh-c?wPgR;EV~rlF3M|tEp|Zjng5dK~dQ<7BSPkx8M*G;d)=$?3EiXOKHU*&@{ZyPC4NLizclUox((^aI^VV*a43P81W|<o)NPKr%!QN%5J&Il96w1s=@w8-{k{}()I<3YfpmqW?yKq(4lrC;=p1u(Y2gj(cS&_~w2!v9Txu39k907p0|J6V+)HYrg{}OJx<N~Hxa%c=;Y*nF9M}=&)3IJ;_;WBrviZNXH>T@*I7-7(1gm7>T$VId+t~Z3%UGDI7(@1VJU-7J1*i_^MsgPt@5*UA-TjRus+#&0R3@M3Y%`*i#nF7Pw4fFm&ZuXk(naya|mU015v*+?JsvpqEQfcE29AJO)1Ply|*lLMoryk8+D5;N6rCtI44Wq=1j3A5!QB2^*w60TTB)U|-NBhQi3d4Km3Ux*hGTC20e8N7O`3C~opHC_(g?snx8NCTC*aQqjyt$KZ{)~!N*`cYeYn*z3VpSEd3IIO$9G%<fDF~N?#CNMCljW5pApE447&7@<DkOj2R(1;X{_{&$RY-<JQ)%~5yCop6oX!!5EBC4D3Xdy^<EL}s<$KGHFX$Vflc5XEn6^rV>b)USNRR>FZ(}fwA<C(9O;%9)0*ry()i1UTan#CMyg?*Q8b+n(B;f04wl=&|#=6TRLDJx__i_}Pv9Q_HDq3lZ6`Gv<j5J&zeG?pB8jD#~`8kAfFelEtE5o|?Lp%h$&^aX_PK8F4UgaEc@iHX_jgn_lr(C|B_wER-$8EVUjrDdZwh_6$U0pnn=QgUiak)wdG}P@E=Tcv6F36CLDU04qHv3Bu85=0`ezWy{yJ`A6R6E_|I239@*b?+EVY@J+iojij3~NGVGTMrvr(6tVwfnlk%vyJ!&s)H9g+*JC7{6|wd9sJ~7|sU`C#iQ0Dkbu7G)bBfkW`o|>H6+n^RQ-P(TD$}a9$@DU>Q9A@lqZyz}h22s=rKPw2zy0i6|^oZTQ-4X}FN6h+F4YfZ4pwwsNoK2&^Nv%7|{Qd@K>O`0q5LqD8A#5vAAsU(qm;qhjaj&LQ2Wu~xoMKoH*}5=GHfoQ|&ntsImq+0yHqs9k5A$Yll)S}`~`Q`!m0zVeoCHwuWK$G7|mo7%p6Vd}ge@UpyIIbkShSkhKh1x9cCi{P%JTA^^305D7=Yd1M*HD2?k@W3OnRIAC&I_5BaCFo^aO4+<qqE1V#O<SWPuUM(X(nak)6I}WT)RVrM8k_0abl)ln7&0fks{El)8&d1sdxzED)%P*m5MCzs*+e9h2->+WG(O4-ij&?;=`R$y94mw<@-iSI9T2o*_1bF|;cXCCpO7;|T>52Q162B%p#U?WN&kH9AnS<wOpQB~6a>wmck7B0p%dmVQrh+tS{G!|m51A)sW+tEWK~u54Xg>&=W0+9&Bt#c$UclT!8~)s6itp;z`RZK(|(t`JTeWw0?xsgzge4tB#FHW>rQC7P-E}=E)L_>0d4fOzZ2V896Hh&psXFaJH6B5Y$|z^RyM(Jr$-=Ol)z(MWG9&nsU`Z<0MpBVw=H2I4>B*gci@y$d7fw91mWSdIxd75ZJWh4b$2rTwA^QFGmj<)63g7(HcMWkKDfDBVKC6IHRZ#0zkPmRZLj2$MXG28R2O3;G^DHzz^Oqy{*?(noH-FTuD=TL(78epD6uQpb9z1`d(`u`aZ$6L1ZACh1MZSDd~)0bBo8a24hYYC&v0QJG_@BG0t@lExDq4-D2jZ&AfmOTe+i|Qpymgh-P}#E4?stK+MM20zIx%q$%j)3KBh_!10r?iRSV1v9L{^r(OT?ckk_w;ZX2jM`6sF{f)AoitqWF5VP3=Q8Jb(EQ{v7ihc%zus+r^MX-NW~<DcLZrR4oK&7CXmAVHL3dsUmEqj#=e<?EmgZtXbn?IQB~!K;lMMVMhmpg9(3frm)ru&dfiI1t5mUgQjl^o6D2|JOg;ppP7=fvPHbSp7x16pU2;{&A4o!xY|9ph(#Dj7h=bKGRUb!GbOyFAPvs9<D)_iz-Sis9e#KvP15~nt2jHscSQV>+rEQ%-Ap);%yt(rCY;r{}|CdVFD9@I55Ih8wM1|18@5>EB{JN9>!nqY1+kybryquJe24XPSk?g2#RY9?RQV-^L63wJGiT*DwKD|bLuy&AY*qVD-roxk-?b^Fy#wG38xc+tsODtJ+ns@_b4SjNJjf}lRV0jb1qw8CbRL=L+Ww2Fn4<?$0j)A!UFCW7#8M9Gy}Ru*S{wDSfGNwsZr#=8uZ*FI(95-fb3;w`g)(lpZ_XGRX+j)y!>$}yUoD-KA!5v!cYTtC6Pu-`pA0TyeG?PP0OUOqk0E-U12Cn^Um$X)ynxORH1-dJr5g1ccN3E<AUV`cGB&QXtF|;gcv?YB262Y_-SuI8(gb?KDc*)%pFg#%5cB%0_J;W)dwb#MIJ;ggG<z~y|O)V(M1k@pQVCWQA*f2!JfWO5D__aV|WvLFjWTnk9+gPY`F{t-zdIx0%gyIEu)lgQDxK5@7Zi0C;8_!S)nr6Z3M(h0g^mMZM5U(<BNI{0_k#g?ujD8u%}8J`oXDf8-U+n4a0c}iATNWy~{2OUKi2TxTCx-BdHxp_2ie`-T;<1YPpKXVNL3@MhTsdi<r9A=Vws@GW&H+Oh>f(SCbGC{%;Kfxsa$1cwuoj6XlkIhs~g?YY4Jk(`LZ2D^l5}%zCTPc@x$$Q2!J(74Nm`nB*<IqvmF`92{n66cI=Q28<YUFOOhrnwzB{^0$V@yt{b}LDQ!qnYD9a7M2=!i8Vn~O9m&Z7*f7zD!(cJVDr+ue#UCKJ=Rcwd2-nLiX}EEQu+3{_oj~w$_hS~;p=sRTktaHC0P31Amhb7@uK>$qN3JpRV+>iPR^4K)=oA~F+u77{FJ6tyFp+D;kwnqV+TK1(hQhh-e1dJ5&jgUcBsHMILp2K)r3_-s1wBhMC@-es&t(1Y&rU~MF4@X+1TavTh4^Ygu5QM+uPnFs(T%tE3jp_&w+G}&Ir)0m_3dk?K((+DHOgSeMpdXUi~_{MGcb`+F3(Z2=HKiyz)NDn2Rc02f?p+=CbL7_!P^tdbLMZti#t=@NG|U`cj`ur+se4e5mE&LkWm-cw#~u1;bLaP_Ibo9A_zqN+q1;#`z#$VOnzg4y6`muvNk&#+xTc5S`X@ivT?`FY<@r))>wTEih<e3BS=176zw3n*|cIrMSekiPKEuO<78SDpS|#l5u+e0GgS*F?%+?CK~M|UdT#-fH&Dp*72RY`=A213!q1aVBGe$dgJMxa9&ozz<7ljz&#m?DzK}5cZu{v370~8pCs_b!uVgNNwX+AsW2=_K4bZWx9w26Fhn||M)g!TYutxCtZz6WTH8~dVyjbIF<Q|I&a3FJ(7!=?m+?fLlqFR^4;H#Z43~B!R!~|;0_^r70#X=Vjce&?D`uncv-p4-7FNaD;((?fb5;_D`4`=8%OWW-HzR48t=+=W4PM#g4_;enl(J2GDd$*1juS2uSR)i~)j8UD3hxTA1!R4%e!un&`%m4x{UjWDST&-k0b%xaf~mKi#DQ-$D@>YSOJ`P@f4Li>VY`~fzds~p1&|gD7ZH4If}o`Emt8EL{7=E-w^?fj^JS8<yM%={@H-~mbMdr?)vXOU2I8LjX=_aCcfB@EU7>=77A`PhDN4zL6|cvoj_6`onO3R>XCrp8-|83qhQqRZbaTS@VMGg#-8b;tCr3Lg)xwQ!E1OSMJfIym7I#lB>F^sK{y$D^G=`C$Zfgz)fouu9|EC*K%G?tM=00i(N^e0z`bdH^LV~2()|D_Zcnu@sIC3fx%*oIdeBas1jZMEb=Z3fFZkB+Kf)f70=?U?ljkQ<y!I@P6us%9c?ftaP+O`~0A?FD{P?4?eqf<uCyq&9h3O~P2PMdoS#Nyw4_AM=<cE47qycm(P-+y`m!{O{TdxNad2O0Y^WVt1EJr%+BPE6cih`?J5or0-ow1vgNOv)tpG_qh(IZ$K!A}0r@l;C+eWkQo=s9%+2V}V;a!9S$bvTO@vEL(9I0Xp)BA5MfZj(HiU(Sp+B{MHZZKK)jNLVIDi;CVmB{Wb&1)%$IegJ=z?MhdPHLBWh%5eaGxCmr7PKuX!wlfROn41a+damf?{D)Zcyw+a9%EV>izYM&w&x{AyL#38=q$F{EI0irQD76Vec*B+<tN(8lLlVf<ajyum}`oT1n8MVLTnOE7VEsOIm6f1i(+Y<z|>*qI4myzZ2%A#VL5j+Vq%(AKwOAPeLSlmq!&s?vO{0YN*Ct;xxn4=0CU2M?FFo<`VU_+PYt>`92_D~kQx1KzS`8rVNc?XC{14Q9^RTB2wIKHi%@6sLb>Zoi@{l&XYLcDvFRihMT5}n8lld<Khy6oFg<-34};}i$iaeR$7+rP>N3Z;xmp*bXJN0}@dk^aN#b)UGFmjmYYrySu+8ArR=-XC(rQ4DZ7S}ZMn6wrmU2c6ubSXooWMu&vi*oihbWuRJHKg;;GYX0H};nh6VuG8nUWI<x=GICK8=5FLi0(X}OqK)PvMpnXz)F8b1763KZIM+5iwXqi-zH`$~SNmD31SgED;RgQrnri36loPWW2-iG(fNHa{tWU0`XWeS5V-R3hRU;aVmV$U~r?j^wmtkX6ZWM-E7evM$z9ZmqXPzFln6#|x?eA0;Vmr}YhQ;t;kp?GarwGAq!{35v#D0HhFeh|v#4&d6g!cMq+M;9o6WIY9c%{ycXQvQ8idy!*g;m^j73^myqT)vP1^Wi^<zWB<RsBta8+nrwwY7lHYh+&;rH_Z)(Tx{4#2SLlq7>)yH-LLH-?emX`(Vf{ATANQfg1{<KCJpr@aa^0df*0^o?91TptZ?dGJ97zNkMM0X*=Ol)rH(6AVos0wp+0EKU9vFy~Ujyh+MrTkl6{EPTJCo9$_Zt9mPc&;0{~a`z;Sz&@)O9IR|tyN;|@aN}ZvlEe-_7K`<d#*$5l=8dM%;WNZnyXqacF+pyq*2dpn;fLKgh9pyF+#MsIaKT9}63vvF$wWAEa)g>5x(JpaA`%L6=ov`_rM)Fkygo-K3m}+(>fwHAwu)G23hcyukNTuF0*;?BoD8bW>q44V0(hWu?$)+6Hl>yv&(-F;i+i}IgA0ufmLA(nRP7xzKHGLB;)mu>p?R2YIJc#IMls2wfL(vmFu6*jPd94t%xkF&T@?IPcHcv7M<_ONvccrc0BD4?vM!N9}f$rgH5(Di%$V;m5_W?CPxyvRn>O_@^j7fz6wQyzJY^$ObrVmV`+S3-HlNrjhHb^+T3&dl4?3OK2Be3@F#X5r?_a&Ybf##AID~~5glVdQ<;E5>qP6C5{vg9pbw?S69mL{1kc?7$cBS2=}3{iLRR1^);Dt`$9V*h-XPU`=UASY#a!mpP(S4AK%C0rslKkS<!H=Ij0v)6p39^T<CuDDLx2Vn(W;_XoOC9?3EXu|SNML=9lvTrEKPDnq2Ni{e43S~K`OF5+!>e1WCpCDbEL-l2-T90n(rL|&IJNLlpvtqE<P$4gsXcGiv{eZ4RXiUGts#pf@#4T@QSTxNEwnE*tYli!1I7C8B=2?-0mY7d&HFH`gL{7njcjooy&~aff`5UMKd4Q>;Jgx){vcuZKDwt#XYYmjBIr<_cyjgQCasE--Lu;H7qH-Myyr8(&cHNmPsU_^3(S@ankSJ^IxMSJPtnRI$3ybp+(CsS=;7TZCkFO-x*ELEJxs%hM)>HS=n#X`)_W1hz>nb=G*la~*IQwh?6>-Msk&Yf*=u=`j?eV*7cm`_EfSG>zMFcn6--L9>9QIq*TBq%2Y$>wUB2|3@P2SQ#lGZf8)}p82`L4e4PV8Laj_K0d&^fNb#XRGn%gGw@@OmOPhs;O9Qgsv^n=4%<J?<&Xs6R5a6uDQS-EQJXQNv@QTvRMNl#|*;JQcPll{r_b7tj|`xdJRQ1J<~S0aQy__ARMEYJR_ps^*i{%|r~?3~te;kB{PES6Zqhjpx|obr<7#0v`ZGEZkXSD{^3<)#xr{fVF57k#*^b=HS~#wr2C7*IA>cQJiPz`Bzk(Z|ltVBAU@7Jfh-}xO4_0cxSN6&yrBMuoj~dB?_U4Dmh+*TI4yKp+s9Gfi}8e&PoB2SCV|uBfvS1OBp8*^Jj<|9wgL0UN3PFwimz41(HKYUM{VvIR5F0e0XyBF=ul0GFRfC4pzb6tTn)R{@BdbDdLA@O)||1K`5t=_?zImt!N}KpjS?9e85EcdhO3*!p;*Y>+fy-VT>=%qEa!QYT*1DsZW+G|6Gq{UDv1tvkBdtL4yzZF9mpKB|ylU`d4lKhLim*<Km#S$%inOnf6TU85nXQvl7Tx4eY6`FJEwjL4HJkph~k<k&<bvi?6Ug3J-|V4#C-ANK+o`uj70Wu7aE8#IBM$F^~)K36PgMiSb&3^YnS_tq0P6znN2n^VP5m!*$0@ONfHL>uLl-M=FpV7Q<pyXR1bWZI1wrswQ+>Fj8-F>s@5NCAo9RG@H0YVqb<@9>#88Mt@x|F4qEH(RTqTQ*yCSfu$<l7N%iPLJ%&K`2km^($gGR4Rw7wgC2^jmHS@I1jL9In{8G|{)zL5YnS4LS}p#iT}wDJxZkY?%)pw+N@!3~8mSiTeh>?^B$YLjnJAh42#5#|4z!6!%a2Gw7`6qdoRzf?KFc=G`b7L3&4i<h1=fBxJS=6=z5`9){8CJto;8nIkPl@ZT%mhrvyFi+c7wkS`nvxgg5-e`5iKj{e_-Uq-`js%1ND5@CI+fMt5Q;8>b#`x<|`KKZR%2bCB2_`v0kz84Ew|uqAqkv?)?E-P9HCqs#ODy*q6kDosr$QO2ACoZz_Stlea~z%xngyR*|<y?i7})1w2GLD@QL`Ts8-fZ#yjc_7&^`Qi9Ewy`R}$MAisIg4F5!A#F)%xlp9QN|L3aDVxZ*e99=pLR9_oCO@6jR;a^7p@il1%(1~#>-r2(-tADw+6FEdhdy)UU{!5DD=~S!0;VZa@_&J+SnqDe8ODbmCZM8p``&^yQANZd+-iTEW{y%SRVeHhL~{|YC*}GwCMkr>PCvHE|9MZJsXaYp7)KD3+FC|7b;7@$>ud=r2*oH*$bqP;l&s=q1*HqFD;E%T6>fUS2rh{x#-zsoBb#&IeV$M48xB@77~DmSj_Z8h5Znk87z}-$&HNQk+dq9KUFem>6qq%-z`LRGN}iJ~kCKow4&l`V+KB;YxpK1_*uGQ&=fQ*QG^jJ+*&32Pi)b&8u#|*4ZheMpIqV4M$>OApMDRX8d$Ma|M&qQ@F(suk&Wecx(`oi*r$&HCI>*V3Fw6#Cw>WAfP4O@Yp@MkpUPx^2u#rh5G)lxes^JDT^r<Bx{9+rI*Y*vFCDM7t*VXR?R@Cb041Z1vWa{xFBnwR?2Fi?3+D0wHGb7MKjMLvKFC$8<$zfWPvE;9A$U{=`*EPe4ZWDlq2wfkEY#GV0t`49y<7;)Dy&PghD;Lahld^>03AWYl%K}dwAbDtRzmmurq>u~Sx4=MBz{pvru%91D5xz2~f=KJC7qoW%1>Zl5V5CxnQ1WBSVjUkvp>msg0na9N_O{Qxh5sp@G~F?}j*pN@(VhiU<T48)5(a<muN7FOlw~I$9{1AI;*JCQgNFON9;Tim#nzD~LN>JF4N&T;mN_%f2I1a#%|!w%QpuT>w73PMmf{%59(rsh1O05kMgwf2AV4z@u8#Y8>&>%->RzTNkt3KVw9*;u)3|x!mU?En21`qW7&DnG+~~)VKNK&j%#t$MT<?_%AEdQN&2T>drz#f@WuD`m(yjjTU{w$xDh-wcEyaH$=C>|wkge5&ew0hdu|wN3-3vYh%_%^+l>bCHPkIx{`-fVPaTsqx%0Ce0!j`fBtxpfIXjeud4$3cLBrDoT0p54d`z+^l#WvPyPVK=}!`$eAXk-vWlM66^)U+0JV$Ft@A3ZLbU0fhut!aU|%bqkds7Y}1g$SwXH`v>&jgZ%nQPoF>s&+lZ#vRpjEKJTw2<&v7YvT-wgV+sx@peaoXn~Ve1XFwwygiomo6s4EId){41Zk3_-T?86b8Z~6><cta0HTgABXC&<l>X<3=kO2Rw|X@6xUwbOvzhOfQl^wrDatZ61qubS)mG)^t>tF%iath7=eHrW0KAuwa{%7#aY$qj%=dcC?2hBM8Jk@bve2}QG_tS2#VmaR!62Y;mE#MV6b(^X`prNXyd%HX)=;YO#bzHlUS1gWmEZA;ORx|q$#^hsMp#n#;=^{4_DAIF;pK(@E@$@TYx9lCu(I_&+1XG1bhl5be4un0U7Ld<y<?JzDfJ*s-426>tionCtpQRH1PBG<V3Gt;mdS}w<pUB0<*eIixA7ex4u-9%`Re_;V4_G*Lp$tsK6}i5P}D`GtR>6}@YQ)W1^T{4LrzrlAaF?Nci>$DDF8S2n(2#acQgG|=<2Sm;NvK>ab70{>myU1a4(L=4ck04PCFE+SFNzY!<!ylGD0Za1bIDE-wY5t-W}?s7*t39peHpdxwJ@VYNTd89Il}fSuC3CR#8y!rMp<|DmuCvljfYME}fOT^5G@?Jsmzl6b<YL_C4<x^5@?g6kKL7D>-$<pNy?|_pbd*u6a_c)+Bx><!=9+joHH}JQ2+H?<_N+&8gKNc#w0MaJwmEQ7X+^Ez{Wq1MWx9MqoTp<SkBQQ$q06Chf22^PcrBcB!G^$5>aJtFiu)WQR=@X$u!6Hr5gWClsd*N6KPBGFeQ!d*qe1lp>6PxN@f6K3H<I8pLV_SQDfI!eDO|%_8SJrjJ}OTJjMvO@sx}3sewnNCtwlrHN77A7(73+U(g1G`pbW&+gRPOF>zXC>f|IBB2fKi#j{ayh)5YRJ|7*>c!QEJWoPq)&u}{V58A5F57geRv}8mXFS{n-S}ov0xjigNc?c@0)!%FtSS}i*H5;T*OZWn6qAsF@+4&Z3nk>ptc>}Go*+J|_t6_y#b@%c>^-n_83>G}(!PYjTS$GEYXTt@F|EZ&@>|SikQmt0o}XBB_L$L1`mfP6y_s7Knz}ul#4aW+265?vNUc~p9HCsrHO$2|)y0Y_n~pH8?!pmlR>~5CSn>UcDuyr>ed+v`jS`p6YCuY}ifHf0ETic|PfpfyXP)8lnQCG3#_pnwQE;VSvQye0_-@YMdU8bk7$<*Q@3Gd=>+ielLQ$qFulU(8Sl^bRA2FAUK@XrI&Nf|F!>7m%`lTUB+A5U_K-2+S&O~W)=sF2VFNui(74p{`5;-bQczlydE>Q13xL54E#<)M+x8n3Lo)FkIBd`j(@M|x_iaJ1kKuLhOt6#q~0oc)qb#az!Soy|EJw3wV%tjRJ#q)Z5gN=>;P>_vKXW3B{xk@_KxJL;74s-Fa#XCtv5x9WW2HcC(*&OuXs7-{odRz$5F$oChEe27f9+4Qy;dU)txT_n(SzC3Dvqvb34#rh_Acq+Lz-eBY_I9%FUOK{Nkiku#MceNRVa*WBnY%aD7|w}@&|CwQP3I;E(jgIhE^Xdk>W=K___EQJqq=1myLdqz*Z8w(>jZ>%n8oyC;AWl+DJ+;4&xI4lL2|4)o!{iaG2=#*zAV3K`jN!@LL?XYLBP(=QjnW9%#hDI5LBc!&xQTj2=uP0$SyT1)@8!<ESyGDcj35%ozN^`dU6*s^@2<oJ)Y(8TTs1d)vsNI-&|$;YbjS)_Lr5I*(c;gFpwcmPXk%Z)xIEu+}*X9$QSsHA2AOLR&j12Jz4v`s>D#ASIGfFmL;Jw|2>y~UYv^A>p-!w5MvBGA&_eAV&J>(gR}1JM@`{Id?KgFY{vYlb)RFXw3Je&)IYHn2)#+^E`Zc66UXQBb|gfxCF)IJOpZf2_1r2D)(o3Ic*qEvhUTEL#%I^mlyUa4-`}_>qtQZGYK#QX3mb9HKXY}NdCe$`^toUhrHAC?`<R|h%x=|Di$2&8b2d7xegA%_69Z<;L149>MwZ>B1ht%2Nm{+Hf*H8;QH39J7ufr;F`F<^3VhXEyU{A+r<|Oe29Lu~*Ryu>Q|^wAi9k~e;IT8DD{K1Lxi&g#k8lgC%{;xs%TfrX^+86CdxX#f8b{hHJs0%O%pYI>=SwYdq++<w9@BKJ(k-0RC1g{<NAW$UrbK3C*Y}05KwR+<r2W@uG*t{V;@PTdfq)Ut3&C)yK(}J^j95L9YcaG}HsQL2lx`rnA3I$d5r=vk7;+`nTO$?pgr!07(z2)jpF)WMD2M_mXsafG)bXtU@M++`0|)UJsVjZD6RtNxPa!)L>R3l$5Pa7`n5l`nir>mA&8ZpX%EXByV|zs+l|M;6<_xw(@A!4ie*{GwQ(HMyw4`$pD7b!7i;PvLq~!J_1I^7Q9Z6J)BH7~V#zw|$mXu;8KlCEjBTPo&7kFmaF18#E0(=6+WDauwTD)pT#u%hto-|DW=385gfDK`|@Fj`I{j{ilf`I<vaIX~i>-6G-7&@6d+l7gV(Lc4v0g6msM`b*H1vMfKBRr+9%>G-=NOx(%bh1uQZc$?u{Kptg(0Iq8R=CCET=5Y@CSpAlLTfNgiJ2sLlfW2533Ta&=mC2)+}xvHL~*iy$7CM+VhuT0lKVK<b;#cF^Xd>hN9uBODK!celvN&oO~`%koDeYz3s^Teev`QVkP$oyxN-k~ype~<yPhsdWm+49{flruK~|lCkGh=P1r*dUANH9N<k{Z4ZgoG4YBl-6pQ<BOuyb08QgxemP-b@^YUma$?UOc2myWo)T2+EaNtJyga|U%uf{cC|@c)W453eFoF&&Lu`vYJ#q3Gp?Cmo>n(xao`99<;({KydOs80ryzp8_M+Gp-Fjy_ogSD;+D+!St_33r!evPyc~Opxw1{!ChVibe!NreZ)K#Z9qfOZA-3Zj3xcYiAaH>O|eAp}@Ue#_Fl?L$yE<;4#*=FKP{EwRv=j2^+7lI|BQDJtkTgqzb=fD-nxzdQbhUijI;}?d?X%^-A#q?UUsRY>Q?}naXhP^(DeYU1tRa5({4GM;=gkGgstN#d@k7QpcxaQs4~*5olQg1$VADn@boias>+zY#mgE5r8pu&<G*O{Y)s#i~w2>Mp}W0yv3}VKN+}y!ISWTRGQtTQU2=z+jjx+s~Be9VEl7iN+8Wyt>y^OJH3!>8ZPAlTZwNF*A_}qOnpLMzzYuQyD0!jyn*+IbaGvOPb~WUw3~cuJ7q!yl7F+>`Y><N3Cz!4-l=P^mHU(2{IM>tTfY&bg^8?cP0Ulv%~k5OlFx~+9R(X?#sk{Pyd+2PkhVF@z%%g7I6sss$MZNGtwXdhDtpy+*N3%q_t(t+Kf_`4GtIaCEKvO<?UkdLL2gO7a!Z+H%4|YOI;#1a6WKhP&=5%iDFP}2+np2;TJ68CFTEFTn~3m#-|~KNy_2E{3vC5vvF=^6=Gmi5soo(wg2{Ktp*GkM)bBxs{Mz%{et9rzLV<WbFzd-O?y{(7b%bjVg<bMQuUEXLX&)3Nf-P@0%2CzMXF(x29QxesGt!L_3HJC^$ci>cj$09pCZ(Af4TkicPsLhp49K4uF*ASpEV*<r@FA64J3$z#EvA<7nwqJZQoJ~D8;lJn0cGweqtVD%O`Fu5k#5w@&qucvv78lo%-vlQm=I$)EW7Fi;U**`t6l}0VBS-=3%THMruA5Mb-68Orlv^9tT-9Y`)O&<3bk>JD4BU}yftM*P2OjuS!!;&7c-|)@OQO|YE!2Yhn*U=s&C=7fnvgDWu>a)dDYRKYId5oXQhfd=@My$D;gJ?86L&RG)5y$j0(tZ^r^Gt^2oST9oOVBSytM%kLssHy9$~63E62@oL-kkWSb$&Nz&Yj(ZQ*vVJZqKTF8VLZME&rN2@TMPv@fpj7&YdNd+e&P0QhMKCbNo;hIv2hQ*u}%~YkR&5G=tEJh#~dY+;|-AIRjc_r;@Rl|sIJh<81RF2~;oD|}8+(!m~=KOpzpN_{fx6g&Xfr9xZl<v%M`I{qj6g@48^1$rMh!wb?Q{9v@kI9*Hw=<nFq*-!7Mx!06gcUZBM3^G|Ea<viw7slG7#=CAY3V$CRHZRIvJ{p?(y@?6W{HN=Mx@AeK4cs~(t+#jW=TAEmib<s9`8Y!Sms3lmJG##EF>McVKEen&#+&<f6eDV`gB<^^H1Ucf*btld*>P^=!g&`1KHK%KTD4$w^&1We(Mig)1l?eaOxnckvG21T$B)`3rb63`>>kRG|_(R{y=0jE=UH#@83{pn-;Tqbl*0qzdNnM&nB4RF@FvbWQ1Dz{|;YA?caMPe>tx>PsFTfb{<<;Ffl)rokj&POMWS%5j<OsQcF}!I#KG;G2N8Q$dARpXfeI_!pB@?N8jN3a{m0>F7q^1DeDrUUqv7~fcPjXx2pl9i(0q%#peN7v+7=_ER@~x>y_-D%3oM_JrJEa?2Q%)N$Y#G9w&|r#h%sg+p&@8HHb=*^#DRK?BoR#rfU+xlEe{>5|00F1;?h?{kR{~<t+Zn4pFg8nK~>;OpmV3kRmtAH>s>Vo@$zw!}cZ2yj+%_Q<hge?^>3@4C`S<GQrMZgAErA15B=~iL&fo`J^IQ*XhDQV(Xnf_@Z<x+xIXcFPfLpr+@7na2t<Sd9)2hrFG%n<Fj5olt#q#Au}}$$23jN2~I>(ikmx46SNwO-47*T<T{LcPOKzRQ#F!8mfDrNuIsuk3T^0h>)m!YKd)DIeDA%R7@G?84Zn}8+>Wu74#aHrJ&Kz!_WUWjBq~I-r4sths<>ZyT$P#SF)@i)^zPG1uHN$F!;+PQR2!Ss;~*DTcB+yOUX=;me7|-$D}PEUlGrUHC4-a1#DpOyffsp8?0Y)~qYPE`sonw_Vo{YD!ZDkXQW}g97!13mQeP#ZLboK=R!7xIV&&-x`{fA}(U#1~VqyV9VWbV9CBk%ILKzJ+FD%NtFH%jL64m+eS2h=xjZ|_GAaO~DrfH!WNs**U*LFK~uXmavX=1G7hNNBSYR4YOd!IpI9OO$6?HL_(g~q+ZqHmddq9Sv>f|JdqlQE|-G7)E<W4y5Eok#?LX|jumh(z!`8#^$&o`jvw)$w*i9p<7~9cKlDpMtTOf3gz=p$Stor7i@mo^DenlD5#whvovLT6p=%alj?iGt!U;mZ}~t!6?vSVP~i^Tg^;-Ke+uz$i4ZdFvh<kHn&Y3y8e^SFJJ#U^yOBUl;x{MZF&`A<HUx)ECj{Rzp*DaCJ?{a?aeVt?RC~z2*=m>?oY!A%}NH7y+4=og?74dpvx5h=M06^tr3>1?`=&KKgiA*Whtd`5BWUIjjFLUE~bXZiN-~@N*6mN##gmw<y`|-77Z07uFPUSZ6;SY%r)!fXhqE0EN|tu4>^M3<eyH{P8wC28`G57Rkn2hk;}120t#C2kIxx}l_A273wtN`^_CV2>EnBnY>v{uO}e{72{}qQk^Wwi8iurO`y%#0^nn4>ew>_gExTuhB>l1fdcghsJ93UOPU|qPjByfu+ug4b<?4S1U%6a{s(<xx68R&P9*uDLdBwgNTz^1f+ik*oAB|gjZ}0vPnse?hXj&jJ5Q0XK_`u=0e?5bYIe%P@rPFK&d!OS20?^}&FMan{YWT;MSZu7d1F`3scqSM#<`=}~=5^wH#dlGx4n^rqH1V;kTX^-B2+b1eGi1^fUQuEJ&FOOa5OI{y7!hK_#6<xQ99q*b7{A0k=9@A8G9DQ%)A)Hf=4E`j-`|g+L(jPO*hBg8GBNX=!9a|b#Y~)}6e~0|Aka)8b3mlm?q;?`#sOP`V`IdN5IzVO`U8bR@InGbiT{1`xw~(7fACd-DrVb?p$dT{KiDtBA-b;kSUSr_cc`#zY?B81*EM9aA;NXqN5%Gjc5cAucFCKmc+C5;=a08Rb0hRNgbOjY2tjhxV3Gj7bAUk)r-TPHXc#(h4Dyn2f(S4|iE+#zTnRuBp<}$fACUHfr~-RO`Mv{bK?qUU3_f_rt~LP!f0i%$PR=Y_`pZgT`k2WmV`rGmFpuxOgpVahd4gl&*BRu<n3Pz?2Lniq01?^>^y;HBfe66<(<8tpK*zD@&}l^0<<ah<+8KH<zV0T*`SNYs{I_k}Udo2feYq-|&8DKw%}xzxj*y6m)1%=KzNh$(uOI*Q+ERv;<jPKYm{xR{guJy0ugZ$?YKx+9oOiRs;<_|68j|DzFV?_x@ZXa#E@Ric?2IDTy^(tsH*rbEO}`@9w@nnQux*=cbEAaBOtM7yc~@~+m7Dyl{H<7J9QPrGtO>HTMiVi)-Cb^q&<1v1RK$c7N{VI#eNt_+x00=KyRT{(i;6HR52{3{#F?kz1P~AalP~}j7?DTB@o+dAjb>R8i2W47Mv;~sh?YeT!oew?qksrA5;$Xk0T>_{3^W7)PxA*$p(zUe*RqPaLG^Y5U>rcAwbH*KGV9ZLH*-0yMm6@biR^b_MY946y+JSg%AffyO}>l~Ai&dLatYwfzey0Qv(hFqh1D~r%Na5*8UO0CY0t1W{lRT82q~(?HdF{3vZfVz+yaBI=1t5I;l{bw;I@}ZFpr{1{v|m?`Qm8xM&%nl5l?!(=|u<{XD%7@#Js>Ztt-JfLtvLw!#x;@@`bN*0WqkICI+)-Q_nfW3R|!dK6!JrNm~uUcGoJ|-Qk?u(twu%(r<yY4=r=?7c+POiui?#AVo}Fdkg#&Q9O?`!XsdO{1nQ%CQXkluv((5V1H*!pV%YsWWOdr*5zHm9BMI{@D;MC&Z}%ZE=5~_O#qaHr}Cz{g}9PCa!C=H^dJ=JRa^#(F0n#%i?b;yKVtmrlc%kEtS`17u|1l>MTO5o<epGx#93IS8Qi35!c-%w-+Ac=XUi6>o1w&ZC-Z!@XnPoyo5*`)X2({1AA01OlDF!+NDWwP?GE;uQRw{04ZT2#fszz1dH61CqVH0c1Gu4vg|rKzEN)QDKcsd|o#acn87#L;_hxn8hIFC#j9|ZuxG>5x**_Vwm)@%qCV@?E=5;>mDYS(mWf{F5B#6s!FLu0+cEZh)h{>8>0pdDg>*zywXvkFUwi>H>G`DFoQf)Jt6E+3L7b%-Xw3z2LOJKIR$}LW#<t2q74OY<KfkXV2BTXasEk#?{46E+Rg(m`*_+3EUsHO<~JCzF1L~Kh(JKXH7NPxQ4Rz%UJ=t>z7o}^NWW^$B1u?Sgqr&`WTpi1Pe0M95p#?r3N&6Vv~uO3*9Nb)NJ+eEEiS*Yf-O{XA_Tda;YkP$Q+xhpcTcG@E*j)J5x6Hn4ApvqsL5?K^z(41n(h`#D_I&+=(^J1*+ip#f(ox=&A!N&O@6gVraUf~Q*iG}g!1b&qx*azK!Ffu)FT#Bd|kfesNOCj(gJ%Y4RVx_MPTn2)jhv;hkd@dFyIqHMvcq>$SyRCqNXo;HAaEOdp?L?ZM4$o?l^G*q_saR49=&Q^Ce%udR@lxBjw{Mrteg^1)3>d3b5cGL1@=9#(9Istjez7+79f}zt{ufK{)0%^$ihbEZ&&_GDLeN4Xq&LMc2R%p2<ZIqZ$L~weZ611!!S&W?Kyr1wZSY|usiK6l_8`9<bl#j~KY0mTK|yf4I3?;wjj|e?u&ZDE>dO~8(=f002p~P(4FhHAnJB?FgAMNNU4;lB$+OSFFQIy~v_l+5TTjwKZG@hYq0?93gafUI6Ag_Es=Tg)pk7k5BX0OCH1+Z5g_^}y#0m08D`DuL2^H+Pq*PRVPY)XVB9aTqx4Zs9aA{E^m%;<HQ6!!MYSTHwCfdpE6jF6-5}EE)L%FfPJ0Gt(D)4;^HI%i+rcjF=m3OIChwuV2mTAfL)W{3snP77wk@|INdf{@meenPiZ||QTfLOskGZTKhg39>u=tHVi&X+USuzX5%96NOapm+YK=V3^6T4`buVl+<7?yr3B?fip_4@){!)MMKaC+vuMggFs6Z69$hjY$0vYWtm$;xo&D)iw)1)2w33qoTDva-uPW;-EEYu{#umX(I|uXw-g7bpv1G+@UOE8==*?-<}$pgtaa=lqPHM$xO%x+cz_&EkmL-z`<sXU$jiBrH793Go9eY;1*q3#wB5`mn9yI7g>z5o{1w})fUMK^lA0elEg(F>$(#_uJ5V&tbHNL{%T6QgYv7@H-c>F<@hmrX~?uz)6igyoz+ZW6g>pZY8YU}p<e40vwC-{ri1s#NJB20jw-T&zm+kh>6Iv+=)Co@D5C4&CKVEtd3Y$t7F$Tm*3<<M15pNcpCUgW5g{lbIp~nr*+Qv~^^)k<BKKM)m@@;bSBEn>32@(o28g*E=>0+-jMX0xq9sKJgrC(v&^$pOnq}Mbp@qJHqOjuwI>5n44nrzISh0mAUbCPSYh6!y(;upQOoHK?mkh#9!ZX!DPE}2}J~wL4hLxTGJxbPQtVS(IMbVxj+}&e5Z95jI#Z*O%Mn3ze&wWsTAQ%4o52A=n)>tpf&)|bUDDUT}c=V#b!f<9!K8$b-t}SJc^eiAPE+|?#wCqjDNW})zwvVCu2fIk=U9}{Rk|dC5Vam4~jMyqOXM>Q;>WpCM_Asf72m<^wJWy3;h9<g91r_=~dcD^bU~yrcrOecK+AI{wxl5VnpVYdeI-wW~fwmmL5E^`Nc8pflfuQBD?NkW)M&-%E<fow4h<R!AU_~<HrkRg2gnfRwb%AI&2x1^X>jV=nW(uNR`@+e~(NT&gf}^lO4|<5WDt|li<oQjR71LgZY-*J}CemzNFE?!xe!g#t{1h)FH}j}^|MCzwYtAs%txk1xUJ7N52=;g!h&)YhRUc(gS%cEJg_)?Vc#O)5Hu4U+VzC4|N`y1YduWPV56u)9GR6ag0cvG$;tMfB9hD0Ln77at7$Ntkl|1(65wNdR1Ml{5{VKx+=Ii<EY1jG{>QR&t>3-KKUv1dM$ErOAG6z;#G+x+e7I8B@zhy2SYSRd;V4A$UK0tJuN}QOceGw0rHW>x9E=a==*jGzyt?*c-NMRmGOkss+VGKLcr-D{byn|pXdp%C*y1_Kq_JkJisnoMN)o~<3x5XPI(a4TbK5+8LG?9juFtS)`H^JW_xxEyE%huUW%iy<Km9@jw(M{z(;kmz5JFsdK00AS+rB*nv;g<Jd?AGY$0MnA?X&+}%&6RaNl9`ul1Q8I+w{4eXLsh<)R>Z;Ksw!{xPB~2jma(2@DfOdAcO=P=Y@T4k5WfFe_^Ep8fZnF%0J=Uqh0d3gnQ|n+8r-Jr0+nJ`E7<4Z?MP1FD<uR-B$rYCV5H2<E#TAu&ukqRsDdt_i_xo>o3N0zF=n!qwlbo%MYOvlvK8!@!9R$bA#V9WoE0H7db(l385L~^!;x=QrW@wi7;KF;NYFT#!XM}FH05av`(f2pUeH6MK*1^{9uzT}fHA8bF-tu6QaJcTEUE33>>RE`a39%<L7N8<7SJCkk*reZiYz4LcO>R1{aWR5!foE@TAcW1a@iJVUO0YA-deM-hnhU=c*Je(W#=omCn+4VEa0sQD1$_h=^}9Fuv9*0X=cbnCdc7gXHIJf=q8sWvQX$bE~4_yrTtIgOa`#dIV^|${Op}9zF;-NPCSxJT{H607+<YbtEG5&nCjOS{!|t2*yEb-S!$*#`UGRPc`O3kJZ&3rG+qghUT2qE_$WxP!TGwdk@u=H*KMBEV39_X+h!_dteA?-#-?MfgR^dl2_t`=Ub^!4V@vjR?xumRW<@v0eG@i)r!_JqH9EwLGam96;>X;?TKn)NNBHaLD~40tVK(Uk!e^gFqCsG_Ksxn6CZT{5%3z&a?TCEi21&&O4IWTeE=+S*S~1vJpLU+-LNt)-G=?+%gyL#t?B+l@`gA5P-ePm%m9cjm$PS!s2x5!k-TU;lV=jg(<g~2ZJDEGahbrzVoiXoGyj-q0NWVlZtCs@gTx~|Lxxnnoqr)5IQEmM9GC-%VIsN0uH@UD}oZTa^33D3B$>2sAn2umDL28px8<kU@0PYiF8$PuA74@qh6u&_7We(LqvGpYcRlEe`U`p<k`n9nfwQ0{D<*dlirv_hY{!lsaq!TMLK0Iq%6LjFpC^_z<oVNj(vmy7kx4#G#6>K17M=W3gh7TewB63mBD2s6?#UuixEJFty8@m($7@Ba)2dD6C;Wd2f{q)HMxT3^e#|t?#+@~ep(5}>$Ns6llB5-M~u5faGtq*h*2~x)%hU#ynG;a=ImjJao;yv>`wZ_Vi{Oq%K%cy|gjh+iAXCw_ZLYu(9KL>q#Tf%P-&XE*z2@SQQn)wkfgaH;?IVtxaiSmXeEs{%*=r<5<46s!XqrL-gq1srwYHm$J4_D+0r>1N`)c{Yw3X!u_m+0gQq^lJGsgOx6>CLO5lP!E6?EaNfK5<I2-d^sEDjuk-$NTzBK2*bw_^&A(a0Ghd{#$YvT-8&cg+Zx(SRM8ni@ml?^=6_p|9K>~XFL=pWP86;>Ekh)-g>M*xKrDf!_K}1;eorc98mOwuMtC-x;Qxhmx7!5zRw<O+8Y|&?S^IW{aI)XViT)r2bqY4%leyJ4jW|<89zd$v`hkyq8fe>+*zG`@U$0|Q_p2Sa+58jI>sQQIgONuFFzTjI5W7{-8QS)bNGLK4l?bHPYbA2?f$3VO-XR^fj>1H_r}cwL~$rF{858z<O<>*8eEg}g42qrH#t1?V}eW6QSyg3iam8tj6)moyAeF#A<{_aGkslQWNP?MQA8ZPv-xDmu0bSw6yL<a1)x~q>|O33^68Q&jnFU!sw1nQrKcjiCu#6`ZkUM=+wyfrqK{YnKP2nq_|3+#4AJp??Bb@F39A<3X2F&)nGL%#gPZ)a2T<-@>e{kc9oAKp{~A3&F7ax^Q5S<lP=BDGB~;itP-*-z=rT(9IJ8_0lTr<LusI)7d>N&EW|N7)#Y(9vsPpK-lMf2?i)}c{O<`3xjz_J(NRMZDtY8PCmiC^b*(GM01`tws9Qd#oI43pI^(`0xJR$A^b&+0Vs;;xR$1vkmuKc_B<7D+E*C-J)vvqV?IY?tut)KcwA}<3I0{OzwV+NsJLOYHiH8%2%MD9`#%%>JMp<f!pGCn{z&Uf;G{H(rNARhKcUoH@__k(Kt5|!a?S<>M<QNf4{A`U7m<x6g!c91>1#<g_@3EX^Q9jpr>1N5@;*e3Y1R*JHoMh4Nh*kT*Oiz{Gwhu~j9TE9W!VnCi`>O%ymeaka=(3Ge8ZDOQGOzHgIQu1++jAEKmVSg(dU(q!WGS8a$eqGV@5~K>T5omz+VfK5R%rRYQo|pYk&w8#6O^FN;e{DgBZ}A3-B}sJu?^D4aM0)^!mtP4z1hGovXOf(j!&gcE-4y?&j~;x(n2qWHhJ58}*8bE{&OC7|MLWsS_3{$5DhY;tE=0X;GHB_Anf`@z0AG>LV-?9A#Z#=~U@6iNt0hu11v<}F;}kSP`3Eb4fI|Be{qo?xxQvjeC}WpLgE+huL>Q$NV&R}V^jrTbc1y$5SXHG=aeH%VWVrwJItpyH>sZTf%sYC_0(gwS{@@8tYmST7v5K`l)&zA1@5GwY!LOPl>>30Nnvo%dhwPA}K%9{upc94wuuT*ZIAeKo6zr7+P6DKxGW>B0fMMs3(9&T&;t2&1hMh~6eu^c?E4mM>TyawqZ6hY|7MMc=%^N4t;69!(396(zpO_3Yc})1o&Umu2{E5{LBrlPjFjoFnPGWs(+>z1J^a-(qx!}&3su}ek2u>PDtU>tKz&@4;Oli3LiVM>wOM+BX#g=7IF3KbXN`3u~>Cy<Qj0Y<_%ee+rWE?#JHQU)fvD*fvT}O^4?0GF<o${*;`I?=fCwDP0#`Cst9K*-1u<{{rnryVoCh^FO8)Tw&(cW3D9YFo+NpJF5T)=^Rtv93jK!)e4d25Q6&1U83UB34I0f3Uqw5Co%7EN2p*&96KqkA{Y-5c#}xIUVLb0Y(DXZ(`JdH58eZ5;y9F${)Vye^j2rLq=PbY5=VY8pPtW4X^E0?eWb3dy)9GIzt=O#ej0xJ|9RQY(e#ddxzBw$o9&6F~bD$W?icbEUnLv8(NGy_M<$S8vQA^8eP&;-D!E5d+{TN^T}!0X#}Jy&?ZhZXT&t_$dERt@;c$j-6gl&(qx>XZbi2N3xhT)sY)$7R;<)73|7BJKAUYf^;#1aRcLqLmbvzv!fGdndjz?avH`9S7%f;Ki31N74a}9Cfhta(Z7-NS~(((yj>6)M%qZ;KZ!Rp8~i6IrL4Er8+P|0@lQ=z(s8ns-y^EWv$ZWqlf@%$U#~lfG=uuc1BgS^ZP~qip8(Rm>Ch@5(?=0i^yNC755@>5^4+dO47dyFG>8pUm+)&C1GDRtS}jgYiVKrC#*QhR5Q(9>4BMZ-oxhobcy;y$F|br@ZtACpFFJehyK-Bf#vqC)no_z+mw`T3IVNiSn4~I#P2QpyVV#k*7uDCcj(X%^iK<JP6QiwHh<qh@PT1%oQhn&KI6L{tzN}S4%Lr)lWhZw2pEyXCtyoWjn}Axje@K(pU8lL^e4zjcU#|_7?C#_8W*s73F8^i`dH_G)(a*a1a>9ZPbR~}@k^}dqQdCDwOO#+6kj^*gi%Y_=2x|>OxLW#{39{iGXya9HhuQ7-1!42&*&wjptD8+!e{1^(t88Z@N5A2T`|#<KR9KzSFl;xh!Fue>K2oT*tzx}d_(rHf;aj_GgY>K<2ZZu9bex{vAu6<o{yIjEbQ9~CAzja@?6y$+Ybvs)^*=<WZm%xh&qX4Sp_6+!uoEo>&@;!7A4!<1*Gp)2T@QTfojFI#RN6_C0|q<5L!w{H3dPh09?}~l1Uhrxu7(lBF0s!`xNKVxR>71Hvp%ess3Qp9Ti=%tIkT4eumR%&EiEhdhxxF4xPw0Yjf2sLP+vJe6sPv_BoQHPW<Oy7^tI2Sfc#GDW*|T`Fl+lVhDp+8U3B4(3{s7nLDBjbe$Jqn0N}v=3W@@%|9n+YOg+4yIAh;~IB*{;8p8RsT$>XB12=P`hYpJV*E}2`yDS70;NteTr;`VKl~LS<lu@jx$Abg^2nt1>^?YtAqiE%a)-;)96x|ycMZ_@$6qgn8fMV7BiM}wE8jL5UjkF753g?11if$exJW%XYrwAwKdr$76#rH{zIfD@|7%BUMemeDRN}44c6ailq6gAj_OFoeYy-%&F?lu&)!(~@bwSG9h@4{&SI@Ep^iqRIVKHWmm%HXGhFYdiwQ*7%9<nCV>I}?)LJB26~|8)r`r9-%)HX5Dh?+bw_Yu2?&YvuwNEC?h}J7EbJ-5Ol_*<DEzN+HDyQhGqwqe8Jc9v#%aVue;hCw~vz6p2H}8DU6I;Lzei46*G_h>E*y!knvU4`b>#7XVV=T3Kb#adK0I-Uk>INg_tKd+)J<oNFrn_pDiXJ_<RqD37*COaeTw->-Vb-<Owf0k}puq(fU0$3QL(l^BQL|1fq6CR)fYs-oE4Z~;|GDZ%o~j>sBbK_Oo)R@^xu{(bwGlhmmSPpshY;)=ww)dFu02gy18Y+T>lo~_V1Kpq*3gW7JrC5f%>av(FYk!-=9aFV3VG$P>x>AXK9F!DA&5_?E>so(qcPrhY$M0w|vdo811&1NQAx)t^-lV5)(i&PshC3_a?@04G53YbPM9^(2A#21@}V+#ZFP&v`L**GP0?dwm7FTsR+Myg*amZ*@LU}_Z@nU?SG<8Ju{M*f_L?2`F%sn26<iT*y2?K30}t0h*1l{m$Us<JxAXhVHU1>-TLyZ;=ec7}bRgCGexE(wu@biEB$ej)X+!2yXUKGkSA5An78h?ArspWcH`p@z&DkQ~H=TmOWgsX%8_QVQ$IeX^p5G)%6Pq=_yW;ucVV{~8P_s*-ojjG^#=aEUJ`TX{b?QFoOQO`0{Gy)!^2vzmN`>1Q+KG_Yf`8{f#vimRGp${ly3Ca&%g@)jg_{O{%yeJ}!20*H>gfR=J9>`A9i<n$5JWD;dW==Ut#7em~gFLc{b9k`)AQhk1hyQ3S9;N--UDo{J^#H*VDaCRB{TJ(?d6^Zq)=tX0Npc~C$RFF75TXn=tkqm&8n$%Qz!3!G(d`nCJD@_#8jB7WJ;A0z1tu^^9xbV|D8r_z=DjZa+uNs=2b=r{lKxJ^N#P@8Ct6^9X69-F)3s;YXsAsCKM~JVcvxs}e;yn~DnI+2eqq8P<Lgc=B!F%X6+;w<K7dH?B5gk2o->YOgJ7OJ+b#ii~_Kpxp*crSL8~5<sE0}QzR~v-u2Nm@2tOOjU?!OvFjFaM`2XSot7+*BWE2nN;WXNQngWiA8T}3xE(2t=#%aS%VQM!9gJ>?Wvej-G$p<;~w;UU?bfv_Z&;X^~V!I=VcRa$jcS|m6uNGXT;bZB=@>A1UZ?j$Ovuw=mj>`n6ZE6`$8Qr=Er(hQRK9<S`l&Ke-x&BCgREO5Bu*u;U3EoHlbc=@l*4uYyd_tuLWMrmJ;>DfV>!nv`uJ0~J-6T7vz%+dh%E41GVU-_tGPToo0tu?_lt?~Hx)1a$@%0vC&ayKfBpHKSf(`+$-m`7vyuE2wW@TpV`7Tyf%shL?7(JiV&N2#bMq=}skL3-2pYTw-Y&J$I%W`B4(c-I8Ec$~^`zyN+_WQZtEFxQt+l5b7JMQ|QesGY<0cl@1|REcR$!I4pp9AWCsY~MM*C-B`>04zdD*eepDLzv4}LZe!YO5Q6hKxy4Rz)AWx7B1z{WwGO)IaG0%34GsA89DIxX6hBa_XcWXPH)2i*6afKbA(U=LqhjV#i{{5w`inXicC+*H%FK;=6e-MOnxlzX=8Tk+KQ10b^3JvRN;<LwIT-S7>dyRQy?u_!ge$709kT6op#g3Ws`}_l&wmXg&_1&T}}H_OPWs+<M|^3YF{Mke#T>-T3nL_I$wS>=U)fZ;6vUt7DB|Xq0$t5DP?PJ*}Mb`4IK5xN4gOeW|AnV&c&=?*GzR;1_q~hzwYR9+09D(qA9RTPAZM!f!bsj#)1m`0vcbIHD80^t@Bu5x7Xw|vWeB<&87EE9?Jna{ldMn482A=R31qD2I%6TRb(+Io<vSko7Dq2A?j7QCF6B-%Y24E1mb->EIIW_*knkP+9hVU<*d`4+}1JZ7$7P3@N#0}<<!3pO?<dyCYGCUGZYjOzdJywx$h=!LNUoNUwu~!lqJA(neyU_W^T9>)1jU<NvGUFSqeYtA1D)^WRbMsWmd{W8%NzxaDOdGEwd2_@Wf^9VzHxehwr%e#niNw5szukX$QFtSW{K1<pMAQ<o>_L!>Kzo6rpsd<1lU~846{Ol+#NTPQdrpEi~Gi7WE2`cDQZX_ggq5L%Mjuua)wB#vTMSS3>@i(P&J>!xbv3u*n^+uF<v(cvUG2rpLi~E~5`ESr=-Q)XzXCjfTu0U0-3HeZC*no&3B84=VuGOSpK(62ty2h7;mnu4qBS-|0B2fXilzBo=3_StIPF8fT7+9<*BQEF{@bq!j1lv#(e>;jzW!n7eZ3oU1TI10C6}XGc6TQs%Bq&R7saj;M}1^x#FhR?)777DZ|41NhoRo&Oor??+#z&D4H4F}U^Q8x-344)k*`#QJfTqXC5}?cC0Q<l$q+y5kjT9Hz%k6NQJyd+bRLmxoHRJVMIC77XwDVvhb-X_p+0!Ykt!=D^U{)rL&T)L`orv4%F`2_^H7-3%(Pt5kYGEgZ)_x<N`;34+2^aP}fGUrX0NPGqkW`^-D2Lpz9i=3lO3s6ikaZ0HmMtKp;Yt}<cY_}%e*d?3F&+c0qkUNuoiz63=uu~jZy;55py<vqg>T|vc7c-_RiZ>!mh0@PT+7hb*o<77oUD(tVYf$aD~8orM)iDKgquoKHC0M)C7dHEXaTxzly%wHk8TGJD1{BVN4RGpE>-5MZ2ZpE3zQ~0Zd`b9{5TeA%NID)h&EI={<plJgZL|ilmNu;H&k^!C11Jz{PG{s}YLIKC<>24oY$f(XKt%{#h7B@JdENf&I#n6D`O@)z&6(C_&{2YS>5!7C=zh88MPtRNSBZ7Sl<oJVta6d}g)25Nga=<?8m8vd;LzohG!V(%ndQ<CvOeCBFFz@YUvXxbPe(lY|;xxwy{j9@{j{P*ms;J*lt9-2UKaEQ{DXG3wWo1hAxXfEGA*)_QU?U>!fa=vq#q5O~laog}GyOLZN$76V^EfE2Ww#33yp$8ni@RxOEVPHKdm(+3MATBO#bEr22QwkVieTs@QM{#q(BKVlC9;Pfh(){@jxVxR9`H0p_}Z}Ac9n$4R<HKALiHeGONT5bk59K*_eY3E%)iN`=L>~mxL<UaVx%xT>sSySlM!<$9q2=oxi#AumFfs3y!*dRoxeqG3ga3}G~=n^wnd%no&G2Qom$R7+{_`*c*i)y6o6~-q3tR!0>}pWn<ngGE}=?w2`Uj6z4}umg-kZn9_|jZbl54wjTOcrvlLdp*cC*KlmQynLP5%@ZJWa;=K873Ru#Rr3}0<ja70O1wUHI17pCOd94tj4JJ^$gOj&6+a!pR}j7Q*nsJ0UNeri>6ZaZwZSA(po0{C;AW;ala#Kmb&J3rQBzi)HhPjbl~eE-Z>ui1wxDCh*T>-5&R3h8KH=+f3rLOBHJ{Ut-n8^UvDRy9_o(Pr<(4pA~OMy_K#ESabrx~7T1ItI`DUR55(T6e0#D2^6D4zdK27m8i-EAO;S&;%k8W+<r9i1-${d_H9O$<Y`I2;Iiaf^;aF!skA=`InX92K%JN&~9492+=7c6N-$fGOKVNK{31LTR(pYgThyvaA#imLFrKuBzqDEvc9_f1S!ECIG*;PfYTdLQjknjb;=GLo8lZi&sq`OB=#=_)i-H3+ypU}_(%omC`Q)Ve?}Fg=k1^aPs4#TW}r0#2>azg5;jN<I)6J3d@qAN8(22W`B+X>+>{d*`U1}{7;n-NdNfM#=Xutypw?U)TRmt^p#bojqXZ9Lg0o#pXbO*6k1aOH_xgcRhp@Mp`al=UMXu}S9YUGtCkT0EFn&resG0QXde)=S_rc*EUy#2DJt9KP-KF&fEd&QYE@uqz?`-IFkvazEIahj9F-YdApo~f|{#QiI{B&n*p75jU)M_`MR;MPaQ3?OccrP-tq6)r)ZD8ua$9XoH@V)bZa_vp5gqf5<-E62rZ`iJ?)(Gej{|9z-e$-fW=vApCy_MmY3E9<?&5Xdzbdo-^w};Bjc;N)!o<WL*4DIp4XwrmRCO;3DX{Wk8DcgXV%Q(ry!EQB3+Zr%)v|Ll6#$-5LrUu+e3bf!iOOMSoMP1669yN5w2{i*W#`un2O7=D^e0%@bLV^pm))Nwq@xsfW8hgg37@_MG+fF>lp8)WQnV`ZVgs{d)E9^*R5WWnf+G9scTf%u64Tug$_&!+iTAGQ6D#D)Yhge^Bhj$;)oyKVK9GI+beh0~-&v#8}EbRA^XM79Reqcw>b8)iA(2}p`xpOf!$nd%WcqI{2VTM^yHT>okiS_Glv@bB>#aL5n(fdWQq}!rAjktm0T7W@6(Sf-WKNr(mQtms#tIoh6a!%%q8C-1*cwxX5Te2=LxbNVc0~qr?mONI?ykGk!ts@}rDdF(2d0g|W*PdivDp9b=b_nVkM8lnb=?>o?^b@nAsvDH;{%`U3uJhzbYl<j-z|*zJvrMl1q9Y*pWnUx?+zCEMnKZFLqMB7zPg$v1@|e0_YJ1_TUrJn89^mnrYp>03N*Y>m?mVPY218o7W`KrZmBLEI*Q3F{sjM3O*5zKHstd@Afu3mw;xf~W?*vCl)k90&Tb*n@g>7%n6|JGSbb1+?h>~*4nzu+7A1-{fTgh^0beqq7&ldt%C11&4Av719R#=C^;{GAKJ|b#Ru;+P9t%P#mB^mfTi~5kqg95pD1%bT<C5MgsAI&)`O@L&I-A2j>jaYCaeYcyZRVW*@W+J9oQ|haUnu20$Y43rgmsh@*bD^A-z`;TTqOJPV9M`g+4j()W74S>BY&)+Y()9+7ID}I1e19)vf0K8~Q>*A8UKXvZbEX6Elxg_E<<#24j}|RI_>8BMflE&YmbIh-M{mEuNro5^F&Fd@2eXPV%m?b=bD$ouDSb$F*d-DXLBe8!lzDU|P*+P5Z9kTS&3V90J676^*w%D9p{iU&bHA}ZFE+8<rp7aDTs+!@4^x4rLt@f5VT;ta>!AJr(5?r@p2o9oZ2n%K@*R`p1J+XvcE>we69&O6jj%2fsP6Pa=##-xI(vkGT7e5h;vC4RO8&bjP*^}hip9PY7DRJ@F(X!xpAsHWN5l=W2sG0-`svrMt0q%1yF+-0J%e2oymC~_sn+b&8CWwhQ2bm1)ND)IO@tI@TN1gV=Hl+1={Z9aRVFExY8mt)=?6U$NNm7@r(dDV{`B=3j){Y-v(neW_?t3)%u#vvbFMU&vPUyE>^6Ci`IQnV)i}^*O^ze2B25TToFMtP#0WX!E&u54@$+WZJpkJH!cuupn)hBLISWb9hPVLM8*ufcCtj$VXU1gvyZVtAn2(UV8x{SijU22urOxu}$M0F20~J6Y(gBT%44cl0l6ios#OnJW@7DBXCuJcjL_C!V*vm0BS~z6d@}P;!)(sIID*6X}lW<Ey1W9jg(Wf)nl^gCk$rH#?lOo#bfA=NuftC)ZTYUs|_%B`ETOF~cM}FuEZRuWoWQFWMG3<$?4U}{gm`MOE3;&-%w)kMgJ~L(KGC3yOUPd0~eWO)eZC0<W<l!ZZBLNszs13R~Wt7E-CN$oR1*=BsPS1K?gW%IZ+2Yten_u~T@^|C^{2o%WMwfmdo1qN-KP4<nqRjR8!*??XQrnu(VMkHo%7&3bz7*FXKI{;`ldbu;_!JkGGJ;if7{5{m7oW-TpG*5H?L40a_K92s_)!L#??;~pv^_O+2;zMh=m#A%u#ipc7x6PKLl9Oj38%O0Gm&;{O`35hWhIqQS`LbhI|C%7ZNP&{^Y<BmF{e9lhQ;6l!4>~_IyY;Y6Eh|x03?$vJr^Ez3S7h-Ym_I!L9*i_FTgv!`!XY7TyO<WW)ij``_Y{R&F(Gm=j4N|U(n}WGKo>RmHKBE+9kmVR50M8v%U#VYS`?0kmq}p!l6LIhbc-5VuWdMAwx;+1ycqS^yW!7#9140iu>j-c8_0{2#hp_YbfT$AXg6w8+nn)vQgXSA&~^msh5toM@Xbauey;{XQ;$+Nk&*4)KuIYPMR%3gdDgK#?)d~#yd72UZ|C*5Z_`+HmIPe-#b$Ewr5n^)wdQMTO~fw8ZCT$Ha!*%_ZJNK_DsE0l+K{j@5T8jBPHMca)alo?O*_4Sk7Q!Y_jb`l$4wl`7ZT5Jty9x-AH$4iRNM{di$P96Oq!z<DQ~%cv}ltvC<z{2PeZQ9hn4O!6114!+^3OXVeg4T6HaF$wDXX%MUn9nJmjHM<S1@&Pd*1SlWLeLO?aUh|m@%`TwCf^!B6datr${J~70Qp|*JN2@dltj)-TY3E&*Vq6~^e-3vTbjB8+W)vZz!UWz5gF!)?<1$qz5#UG5RTKgzY%dm89UdoyCAZd{q2+*mhBLr)G258Uy4sgtX6JrMo9puko&@MB`N$NyhJ7b@zfzN^oOPe^zt5)#!dCk#CDg<OUDzJh|w~sm1J|`TAu!EL>C?V2fn+`4Ly?-EJ^oI!Xfi&fs0}kQ~Ekm^9qyH)pdu4Q&fI%3g{x{)V1Zm6@j#R4QmD31(vam;q>Pe<7#7t&=+&4}xKz2<j?BIs?<A+yCxSu)zQ^Q0XFJ__>o9w^9W3eXRbpobMr)$b)1>3=SI|d7%y1=%=Y=fZZPD5*=>q$VIqm9U!%4lW_TS?i``aU9hVx`ELYm_p8jaeqV8cPO?tFP-Qt*_<Uwa9Jeh($tm@AFeB+Bu5ffvA~2yS77YYv>Y7B9YIjI1LNBt;!hW<qy4xPH8%SlO$zqL2KMId<umQw?cCRq+77>Xw~7N!ZyW8drh6qn4Fc;3L7KK1JtE^#`35sHka4y#SPt19k{OsV2Hh8P~=#Qppfk)ECp#`NM+Z`Re+IXx0CuK&qtDn%R9_)X1LPk2FuQ9bCT;FbjrV<yRo@Fw&>WdHT0$bq9ExhS9~J%t=y-HJ3~y57chy@(b_>JH3Sal;Wc8MAb!~>N^fOJ??M}oh*2hjKK=B2GeM>60Ot_Ur!rtE>-bZjW)<x6_N9pCkjA|Wq8wj&|2(RYD(XcN7M@aUGp==_;ye0rh8Wgo9Wcj|0D5wAa?UZsglx@ZV>b=HAr7+WOl@rd>4y>hC-@P%HW@iEjrX{KNei%3xeE^@i7rvf5{P2R9bd29e<1}=calea5e1^)k?uX?joLp?JunEs9^~PrfG`U8cPSF`xYmkDgxIlEyQZ*sWLt@B=-CM?GZ|B3W-VtdHaXAqEvIvU^bhe`V?f*_(oHw+4X1kpDjG5@(7{pNsF)~4uSXjQQUo4i^=cP8*_PV^vZQB|KTz*Ff1rHt`xS#_<n1DNde-Oa%Wi4rVp4ETXdDK8o{_j3*19ym>LbGS$hPPk>IecZK$X`uK*)lzB`8aS#UxxHBT!w?{U0UHxLDU$-H@>!%t;7<UN(f5O)T_itC6rFW^<R`ZLfpuo^hT+_W9OoFAekQYt8eR!g1lW#%vt;88=H$X6hN6MQ<jB0mse)7S3KIz6&$pgjFPvEV@9rNA)8dMUDajytza&a{4y33(8^eZTFfQs5Mw#DK-=DK%i1?)Hf8~=j&9>#~s0~ZP&c<E0XXyn*GgcP5Y~XA5xZK0Wb8PNN(|v)pej`+)#{u4{9n&+)Ri&nKz<>Oi;7i8yO)SDAMObG<OP(#x4iaRn-GkktFV0?ald@HX&u}aH_NM->q$RRD`iC0A8~%cVki2s?BShePqHRarUR2O-Yq9brZP&6L5AUNt{oC7q4DW?iI65Pzgr?kJ}jo@;>R=$E1Vxquin{Kr;|k(}$B`H(z!mFL>)tL>e9<Nz}<TvQ-=(v;Klv%Vf%!$^275cO8$?oQ%AVnbah8kQ<EhL<VM_z^kvctUK8CyM-{m_0~3tR3h>=Z{HaHlGti4)ydn(DpB@~yBDg-N-^Iz1oBO#UhN6{B}*CG;Y*xuEEWGh&aY7S59ZCp#cqk!6Km9_4A4@zCMNhi<kOE-`40|r3PgWhz8B20mLyq7ur0rT0cowbUndo!Cut(*)|$U^^p)F3LsD5k4zr_EA3_jQW%qG0pvB0=JW>-W{=gTvR@U0OpX(x<U^pFCDGH(7ATdZjHQ#xwG~smXCIHh6mMw|q*~H&nkkpvG{b&bveW01*BTN5IEb()D#*xd0{EkG&(<ic$y|xU5FMgT~E7NWPf2_4pxF--*K<549Sou1X!3xeBu}bsR8LB8anfh==n7aP!;xIL0JNf)MaJ5JFRD@;HbAklB-!_e3wC;OS(?J3%kKwu@mR=Yvw@>B1uTXhILZGh7^)6*?1vkRSKa2;wkCK{{X02F){d!`XKH3WPkv@&2&dbBtfc`#kUg^{!frE1_5Vgi}$P@n)W+&MR=AR9vQt;%pecdWrSPiGRsnKDULUNG%Em%7wl)ASj%}=uG9v)z`CTtm6KDmt?DmA~|>4BUNaaz3!YN2DG4*n%5R!>(&1ukI25Qa^q{hRIjId9jU!SQ$!5vZqEH|T|hn}3A{gh+@`IY5TvE`^FRx0glDHUP!$>urOX)MuLZcl(LvfCqkgNe3ig%fABIDCXNtTE$Y#)6dF32pR;0Xx|>78N(>3s^Hf7NiK1FrY2h!l&cAZEcDA0OaD4%^D<jAfusafPfNRcxk}oFPrON;f2YMN-t=X7SjUL!cYW{vtx>d8Zfi`f=yHly=el*YWMsO`&bG*fYi=?pP|N{OU-%$KJ)B8!xz9@%n>1TgyvOaQPRGF92h@!oV8zrsPbm*4mBg1hL`mmyJa~@Nb1Ky)1_j{vjubxG7hNcxtS(g#IYAo<ZS<tKvO0JMVKc*eu>-<F>p2PnAnK~}N@}9Tjdc@9fKuN>vE;`BfLGBUg4jTnMZ$2YbnR1I)N5(mfVtO{X)sDIlkfu30;qjT$2!wSroXSozxl;fsuU)xVA}yV=n#jj0#!GteN;~hrjgzsrmPGK?>RnZ`;_ZSH&PQ#k{_GI{$m4GgF0@-%uIzrPC?3rm)w^Kl=HxPbN{ro+kP#$4NmSOkcwpwHv??jv23*s&{pI0DVM+?(Yo7ksLU@s8Y}FT9K3c8n=!Dz8nAN>*bjkRd(K7$)^Nlzi7#rmv;6$SkOIW6mAi$84Ja@7YDb+&nWyk4x;zI-S#-5kxDh8?n_-^VAMs48*+v@A%rK(bJ%!IEI*+YU>!%or*Nxlc_vr97=SbTQ@;Z6k%5QRv0T&D0VngKZO$UHc!Y|u^uW}9U>})NxTw!3Y@9qK1WgOo2&4zUqEEykrJeG!7h!5oR!_or(Ln~bO%$&|jVNy8JrZ;=iJ}1<k8KEKKpH+I58orj`S&qLhdu~>?VA2#6hB|T;yoPN<$qNln`-(W&RgE78QDAoZMH3O7UI7prg>PNuMt+P|Hu6f+Cry?e%JtY##xga>d(YadX`d@?Ah|J9{d}tEO|i|F(9~(J#(9Tr$0I33K|Cm3u(&Rr&=jQi>!G;&*vEr*528N;Xp&xNP~(2FW)}s&DkwdH)Y0|UlHIo!<+G`o&x?eCVMe)&9nPcDk_9QHa`PY<vDlFp3kTo<*@7*8+X@Y3#)7vWMF10r$adY1-BJG=0w4X#Y@A9h1>@I~2@O0fiY2j6m5eUl6qMYsicoZF1^Ff%P)Kwq?ahuJA5J}b?klSsJ$;M7yLjb8Q~d}Pj;QDgw&QA<OeQ{oOj6NB$<3&hYy*JGcbSzCeDlmgRW;HTtQ-^aS?WVFNZkZ0sw7O_Mj(_<ah<Woe9)ybSI7CjLXS>5hHkxtuetZmrAH*MF$<Nx1DK=}#SK(3T@ISFxH#gji;aM)u8|)b^ph7~i)IbhFdJD3aAo?}rY*<@n@|*P>WR?EDWO0w8(g!Y9B>^v^p}(c%dlGb(-b*dpg%pkHMNGRMeCK$r*$(NKR&jZJGn{Gu6h~Y2C^4suta1|n%2}GGiY3tUIX!dZi7<GB0`eP=>CJ57M*C~ysd?qIW9HLL>(oQSRj#3tYlgeCc?Dg<JFqBQZp$yE{jM`v#LE%J>04p3D@WE+jq`{v1nuF-jQV5&zn)BD@!Sw#!xzhwAiTCpS<Imor!ZOmS2rlG$)A41Po4jqwCEeW?%K;j?g`6gVpq&RAMAsGjv~#ygV0O%9NTlTM+^k=Cz;AVL|Zkqs-($zC;w~oX2u3JG(O4L+Q#aTZs~OIP+QzC-_o`d??X3iGj(6L8-d<DQY?rKV2}AqM?cn=_pv_LQLymcxr@0ukcAs^R}Ud)X!^vKZ;9CD;bC-%<RqfD=?34g|}yVL5)@_`*8)~{bt&_Y!Ma5NNjESdGi_g6Jd|;i=uaSY5b6f^dDA;S_S9<@lZxU{O~~VBU;GhtMp846>Op`M5MOWnZn`FK3kv!0ZtBvPqTp7^2|aJNx0VEK-*;7#-=?-2*OANO6Q_6gFD#@%R&&D+~r$rv9?UyeGBji?z}}Hp_iVGCUm0fwuMEaEoS>Og>|}-(}*V>Q&)}DbW@o~mq3X7_cUZ?qj#!Z(VQO_Vnq+Z2}o8q*3w&Q>WfUP?1WTf3P=B2;Rtc6lMAf3M#Y*I?;65Wm?WljO@vhh*o>n~mLp5SG4@O=$5(F{QTC1L&j%Ew`*eAmEuxq{ap`{{Ay5FR4#429&gvd=-I2jR6ps*Ukh`(Yuz(OCh+ROTYG+Iqb{H&VUh0Sh*`nQyKCXh1XNC}o199TIv%I%ijvKsie9;9hK?e!1CXh~7r@~%wOyl$K1>4e1;+vEtG~>8yk;O5|!biYA=4T0wk`k%@T!zqCCC+eG*h;*3rgN|{O&}_n(HQX(@n>ZvyU1nSvIhH;qairf;i5QJmgkloGB6ByW)`!)q4oFyDI`G-X#fhT#{t;%^|byLTNO2yhOu9W`4H!Gi(RLdYjr8uKq}@r#jK=Oz@|RJx+lc&{qWnp$LZ)(a4vyfz(=A2-Z>5Yjz%jDG11z;-vl#6qEljHB6Y51g8v?yFCIQ^-hOeo6+oYmlm{c<W}9qx;Z*7+4y7I|R-F#Pex#eTgZnbioB_=@F-SQ6h2|J|aFsZDP(nQ47Qw3zNHfGsK5lgeIdkXXOY*XtOlQQBMX~>JArJ8}_MuwY>mYaK5Jb6r19QayKE7rFaTPzRHuY%-2_33=K|wrKC(*9Zw$`~a&?Y|ecBs|9Q;(YBaV27yfvgCg>uBTTB+P$oI=jC%FWBtP#ixLvS1~SNj)Obw4EP(MSS?DtCHx%$r5ng^#c_XtST1k6766O2MWnFbB|f2VbwXgvxqQJI8as7pA(RqHO*1T)5gYq{Z~|B_K`T`i+^KDJB`NxLGdBblR+7DbBp0kIO6vMFojtxu3)T;Nx6E%jTbUTiQ6DsV6&3Bq?D>-5t%JqAX)CJW_;>DAe2JTPXn2>Rw3^V}*IvM8e}x`YriU>cJ}Z#AvYY+HapF^1P~+r#)a$f*2rX&T8f_r{8Nm;eI=ij5?j7dYF?E%fb(oE8-iouTCLk_4uIK*h*h|z?yuJ^ndEM>>5{8~60p$&<DHz5=5QoYCZo4ic{Zwl24*1?YE{GXR`%m~usB(tX<<w$JB65S_6f*Cu)wQj|Lm>jYNY9mh++T$oOtt^cEo83y2^PR4yn`pOXp3L{8>QVjfZW2xUNTewE29673RObg%P|(2*Y}8#<MY*wW=GeDOle71|6J^eT0QuELKOxAT+<}kB+vLI3NLj<b?hcytBhxnh?M>Cwf;GIS`s%4iUnYIyyIzp=*X6YDZTK@l4Mul8Vh+V)Y@oOD3V^W`x_H>Q`!mn@uRLzl!_{3#c}~Lcqy;UJ<W=QoesqC&Wxdfd*%spT8MjoLP6@$0xvJ6ENv4Z7kN9lFk|Tn72OIG1k&-OarQF!T!<R@17;2;>W_?v4{MSGa7#;wf>&1*44O5P<mV;S2_=c;LM`}%X5UTMZuh}h<0L^cw+K|oOw+lacHB6lfdeo`Hy|O0KjT&#-)OIe9-=l13=0Q!CG_!8)|-y59StWXSCWC##cLQ+QUKEAz?`z*5oh6>a#q*F!*6U65>r|gTn;y)=(*dAU;C*G=I#f=bo|QIT=V(RDfoQsQtHMn35sIGB@E(lNMf}{Q0{XfxB!jDxbT(<z$Hp{HB3`pq5s#u3NZ3CfLPENd`y(S_%A_v`P|E5Ce+7lo=T!@gOb8dL*d~hfQ*us{kkkS-qd!5{Yj5lQn*%gxsT%{`ZYONNDVC`Y*7_gve{s8jN0|JS=f;qA#-gzVBT~q!j5BvGyE6yh(E?Ejm`z}MFZ4|MlMu74bt%(z=cT?iKYiGazx#1QiP+qNkr2YPTJ6YxY<BRrf+Nh0W}`CXeOya(I$n4c-myx=pr@!lAcB=@g4q;QT&nZ(WFV+sA&q8Al70O27EBoU4a4vai6zr(C6<7xxfLzF1Lb>ZmZw7>P9c<uO3y^3;t?=Qhomu2%=X+Qbuk%%G>9mV`A1k!d@sbVMDCxS9W1jo4x_$zSVdGSGASi@IU+IZ^du=>YPzJf~4KoW0z%n^aMP~TpfT-6~6dnF}G|CRK+9pkiz#WvF4Dxu@SH?F&(A*VRZ<bNvy5g%!|Fd-}MWjzHQ|qbMpTBSeRI>0=5q(2s98;?49%|-mTXL-CEiDMLN4rrO%|<IxU6_sCP%<qV+b7%#<PjWxc89S*nH`7mEGkEUSol;NnsIIC{nSged~y!Sx-i1sn6=I4iGcfz&v#@g&VO>6|a(WIWsoJ!t3VHO-j(LKwY>hXXG?qzfzf4{2x_J1cS*z<la3e47vP)DIvC5F?o`ApGFq{&c=}Nmzy2th>_7xmlvA9+DtGVi2<u$|*!LAR(t0WpQb>Z7EPlX=>fDlu3L*vT!+kz~+rmV#0gRnbi3esKBaVj^wym^~x#}EnQ8I`j%Eb`{U~kKQ0q}=(#8(M}byCk_co(rsYnq9^Z8Vd6cVfXrz8qi**ueFk;1{@{!JRJ@tLD?9n9jzi5q_Ce(F5+ftu@;;S0!;nS&{6B|SkxPLsTA>kmT{0Pjc8IngCbIRP#*08XMqq*(+z*x;O+?5tgg_ep~jrOapu(7UQo!O$-XIc=ggtP;9gxNe?2rhg6f0@xbV5*X^R%b+Bv~Ep991!9)2476oO@pVY^ca_2-eb0flSrsJ$3r~f_W_q&pSAQQyBJUrk~ukD+A;#mD(o`StLq2C)52R=)qiQV02za1${{*tne+i~bk>lWoxf2CsKAcz@I*MkTAp&E+?sGicDUwY*e(tjT-YFMHC`l?`osc{XDu7|voBa2upY4<^|GksD3gwa>hL;=MB$EbTfQ#~DLY`w3yEoCMcRNFwP=u6j}hozK!{-)HKBzuH6jd+aAWwDwHrt@i6c5P<AM$<sYhCM?b;6xgKJ^~9jGcQe6o-65eDCkffy~?-JSOO6NjM+bPpF(e$ophONlG@&&5H7$h-m3zT0x|mUCb1nkQ~-56kRC)|D+?nms0~w?TD|4B18(@jL(*fBG6}$l<9Z1S>uw_SAp<qQ4jPSboF}17EZufZ_FbJ8z?oW|^7~80$on1n@hMK$xQO^WmH_Gq=juUFDc2Up@fzEM3r^c@Tx33z8gLF0F_PqpJaKt^TBO+2=JPy3D+#sGwqiFkH>W!JwK+G^L?rN1g!>U}Irm%Yf@D?oD;N^-INH7Ysn^>+B#%hp1^+9U{#-tXlbC6kEz39K}(yaC92%;6mR^Yhc){8&x{f)I1}D4^UE5Ju795TPuc^G3R$8CX0pJvOOSt2^N)%fwdVHSYdN<Q8#l!ru*4?eN1eHhjmDF;dMB^Wb%h-k?-RFQ5p{?;nhQ0>rF7fwFd)&jzdX1Fw*|-1-)%Gaf+`mKJj&9M|@$R64s{Q1NgY<Xy3hU$4FH`tyFb5|0b02z;tii($oWwm=v)7m)#O$6htHjBEA^$4;cn0Y32;X4iuLw?2bPmp_}j5_+L4LOF77OAGrqfWRUT6V<#*qH{OjthoHlq<Oq?it$%C0V5|2PRboaXF?n!7yIQV8zFz>5#7*kvDuC31yHF$&Fob9d4kMO0u8qT{fR(tJU!6D#7w!@8IX9~RI1Us7bhaqM;1SJT2K&5<R|mp72u&#6Dsh~J#1c7kkEnJ_-{G!U2>aPfr&~8FV``lxfyfO>-gXmaOM*CuF(3p|KCjAgN8P?HoqAb@HJJBmn4($WS>QHC3V;vzwd16UZ)p$8+1?=|!azvXZHe8Du<kKu*Q2<6ZNYiM+kCt5a^;+rz5g+FhJoC%(7MxvS>3_5blt?hd;bu-dt9!u4M(?xSpiKL=rf_l3RAT_e5lJVKLz?d*bQ;F4hn~QvX$^hR>V3k?b|THz4N_|LG<?Twda=10{N&_*~ECK0Sf&d8Wu{`<;!|A6kS6axzqfKksKRYfUgFnOno;nn&Zl5$>A6i$;&wkV5o-i%Y542s>WzYc1wzMcQ~}Z+zhj5hH$x~G?xmQ;=icon6a+RQ*C3?J97|G_N7BhF+K2k(U*P+>4m5nu;qubL&FO2SQPIJ*ijXQ@KHQV$_`kBidsoTy*s|^_4pN)2`kmRE=(b;ZLm=i;#SXdVmcEfKHIvFU9*kj(f65)rYU^wW=EuPI8nK)P;~g<NY}3OVtqwJee9BFf|aw&fx$nz%ReNWT$CQ%8m`Yi);-GJcCh&_U9CCJVoFgGIC(+c-_XP+m!$NXh5A?u(>oP_M1V_zuuOF~-c&o+{ce$ldO2SpG_h1-TVyV?L$ZoLGZd+OCkna(9VX0@yNr01_7q7J0qIeeMlh3p)<NST#NH}FRGgk3E84H7A@lA}H+4yhY6!Pb(nByDjRg*E6U0)KrX#^pcICyV97Bf}xh?A%i@<nMG8Uo+(uqF-YeXV*IC(xCje2)U)4J)Dx-2#>uKcbLND4>kkn@)XA)j}S=n>dbQA3EsHADsbNR22ojN&Pg540m$b9!*8!^d~{cMKK_A*@Rz-3+(1sl28;$e8m>@E4+QssM8J$wRQ4fuLR%J2q(}Cp-)f7EV%SYfjrxXagU|lMK_5b3g>3#VrB@reP_FyQHSeWY;qMo$|r}*65cW)YZ$b`db&X-zh19@29x`+$<<IY9pE|e)zqvHwZbyU0$3nO~!Oh$mKM;ku@VC9UY&T(mZ$}+a`QFYtn@G3xT=^Gxe$Is(5{TANV7E(_y!aF}CZ-)q6I<OW#0$O(tLza~zf=+UsW-Z0NWYad(VJ6#0KYYGgKx5aDE*rdoK0<bB8W;QD#HecoLjBR|3OH0;dFuWCFL2A_X41-is%gaGNPt|89IG{{cjl?h3^X&cZON@feSD#>yc7#WSdR7@M5{P5U_(DhD|pQYYT)&kLVpaoj~UGOoJ4BMjSAqcN@U1bXhpdekEg>f?pB#dCIi(^ZY!wI@PKsTdPMYjuf%TItkw$IgI{#qMPgBzSDmLy3^$Uw|~8L7f0#L8pVx4Z|X3lrczB(m9JH#4vChU9H#f7PT$WQ0H*J4<|bs7pL=(2Y?L2#9>BDAqc8pr*>(RB3O}cIhdO<n6yotTMkdxN0Y*qGo#ej1hECR3aJMSO>Y4AbfdaEnyp_2BdS8i0FjA9cX6TM|=}MmdyWQ8Kn%C2L}^h@<g?<%qY~x<J^VQ7f5INf!7nu&ZHyU@JwcvVEFBs6tlTO>cipkm!VT~x7SmKAJ@D){6~UdhsDnz*I6Mj1)|*c>sm*`UIJP0KZlu-T`-GTLH!l!Dx7>kc@WsO8YN378xrryPC6__=QxeC*5nY6?@AF<U?mgHC6ExvV(6Yglio<$8a7-LZE^r5*_pzCQQ?J|Mir_~ga(blCk-a|z56VUtb{47M5hUld1{W7I>NG872a7z!GuXui~%eejn<WtteK+NB@A<e0*lZuA6_L^oU@TopsdR;9qNs22@C&}Py*2LCo(u`z|+NL0mpzM7L?81ZX>aL=yf#bil(eV&hXqMzrr&+hOT18=LIa^L)_{QWwn-NNCmLBetYQx_o|msVWYmMoVQV5dAX9j-i4=rpD9q?<aVqC0rP`b40~N6bA#z?uI`<+`$b18X+!eEs13oxq*y1xh*k#6XduZng-W6A(ZkR?&152PNLDy|qz5x4xus+*|CLT`3Q_w66}%kwibl4XduCj<B;waG8Ljp4WsnLp$s3%hrmmU9;S&V-6HdQ(=qvD%sHIXMeE(m?LoFOvfM(pmz(M0FV&!lg>FT#MFtz?UqUDSyIx__&^Sp#PkO+_3kf*%Hw=oU>RT9nEM86A2p`^dlSZ#&Zo^ma94ZPii2-E*Om;~)^C%0}N`7*My*C--D`VL<4$vtTSV8I<|PEASA2~^l5iPV)zet0C0+NJhnPz**B)zsasgc{r2&H2vusPZ~046r1T!_1-a>q7)N2<7RcX5ha@UnjgP3we@(8|T`KB*7jw2Ml(6McYScn)HQI$j-jkIwLzQB8CVNtoJnT0BDZG%+5gI2ycpG!qGcwEfU;&v=_!VT)qPA@dt-CQ>ri{u|f?kRS{5t)QSlJg%^7w0{hDalcYXT8`JjsqE;S%Y-d}o;e$C9a@5b0NWrtx+yk*B90w<6<Yn|C0K}(hxMW6fihGAU&e<CrIay)OHh8t*6!LhV)A1{kM&+)Gz5o!W2gk00RdMI{Gr|~+%G&8-NTo>jio-FSa?`7)Ob0OXOMY&6EQZ`QJ$Qyq^BRBKhcGkJhpCjEF#8CGyAQ5J5q=*}(05Hwo^gs)5a)bYOI9}+PDdH-L>Xl~9}+1%M>7<ojpn^Y;xpB9jQz|@6^d7?9>UQ>N=Vy<;3YpMJb7`PsKI|^7#Uf=ZK?uK-zI7eL84FvpHT*_4M{8}iq4yH>v?7CbY%fZb2;$%i5*n8q>F0fwL~G<hNCHCHl8Y#m608u(U!ZQ$6X?Dk(9hHO<!9X+U3?Y)qkECCbA|O2jKS2s~;u=JxGtXU}sM_D#K?0xpt-1JVx(I{eud<vVI-ui2R=cj1$N9?$db{5BW7HLJkMTU*z@dR?-$8M(Jfjoi-CoGG-j{zSHomeWv5y!;b?mlFH(dS&4pVU^N|vP}FEE_^$Rs55KT{wn)5jK8@16$-Cw#D-VuKBS4sDj;}xtM@y)POoV;@?#$-{O_Aa=`u?EL3AH#qM@g$6qk2&@c5$g-kuQLGL+?A&c?sDD0`IGxz1O-aoxr&K4HNaq`e2sKod!~iGqsK52lGh;XBl#ho7=^<Bpf+nDsr;wMm^c394{86)v*?%fqOmZ@vLM&i4X}6&f_EdytbIQ4aZsdA%<;?WrdSvq|pyAo#kRWxTc7UumLqNE)&w8$(H;&EIbG`WxMpXu=qkd;lMT!uz(SqXlo}yHwP{DGUl=#_bEmc(B<;)8q8cok^R-d;p?%G9@!s}QcTB$Wy2`<^CC)HXJ651?~?w50_g+iNU80P5neDE)iOh9`7)vgOmd#&<$O*PFe#w!y=%}R1w402xKGjKGMvXnILV`fgn*X|7N`~lwvIoIN+D(b(dU}n<=%LNAG3!)`VZ5rL>uD>h&fD%H<q43$0l7?x}g_LR#IgMyCB1XmlYvi`pXKYJ!6N%>W4O<W?EJ<IAXveO32mAl4Kt(0gp8kj7sWq!cYrX5uTI4cNkn*2YV#0Lo$>rj*AU-^+{}d+eZ_*@*4os!)CPpVNw^xAPCR807CTG+{@{@<h^|h)}F20W5W%)6lmpw8IE|iqj!r2)0qgJj^j6FqbAlqulIW^r_M6WT>bj2_no(~r$RJ}guE;S-DTRyq$*HXtTeLH+fRWy^H_=ghxtt}V++#v_J-nr?}1c1KWd9BW^uT4ULneE#nq2Z^@Ccm>EyXehZ9DmoE(}5dhj^)Re6toAl_hts$mJN?5IhVq?kQ?%#+~*ky5P<SR0m#6Gi5rX28S|5aWf5qx94h+1XPYmyTSCd}pGIO7wO4BCupN&)M+cCP*Z$OF=;yr_sI6#A_?{=>maQTy0$FqM3ykP2q{|<te(Bmuh##Vnnc!C2J;;)Z$GB&w{EHrZOC&U`AUR+wG*rubvrJYucfSpJ)Zrx@d7M+TjxG&l#zuC3_2y6Wl|o9s<i-wxUWZZtySPZ)C2xTSHUCGY#oAWU)H9t<yceOnVPApkk;cUvlS5AzN=Eur%AaIhD0PoHAx?3lbYbwFVLrbGcC!!&G$RGO!!1p3sHDREh@Hky>FkYEZfDw_MrJQ*2am)Y4#4A#)JSiAR|F?@#)Ml{P7oBo_&aE=`2dQT-H;STGd{a~#d!DA!uiYd;oGtU#9U)?-1{bVZkp6l%sRnkMcx_8r8*xnK<eC>Zw07?utaJ%>ZTo_yDylLP03<f5OHJeLa*oqR7a|Cz7$TN$>YHB3GxeJ}0jSEUHDFwIg>myhzMi5M5O3(g5eIo9zYapoJ>9nQG^3T1KSq%+H(xO&<u;(EtWso<*l30z$l;7WXmAQD*Cu9~eP$ODqId_40<RCwaJuKvpN#sy2gJsbD2T?RXV>X>x{^BjKlS%1z5PS-Xi#Rk~@JveE?D3W42la^f?C-w<Bq}{ULh45JPgVSvmU0E-(RZ`T=8FA#Jtx1J=277s+&_^mP{{wS2jo)b?y@JWi(?6XIA=pWIkbdDn-MlEm5wJK`wG(u5zpF}kN-hNT(SBB#0YH&am~=PNMyCW=VE=Ca)lH0+!?Ys`Q^HiB*(ePC93s_twPi0vz?JN%Y4L7gEMZ<@0N?q1(Jmk&z8no~(+fU}Uv|&DrjJ{hGm0e$h_76lsuV>4Z2?2l|Clgz=1tQ7A__4oJ^*B0OAH%JZ04-YG|WYU{H&Wc$U<{l6m8WzEY^P~Mj+1<8v4s8&bEAgRU*`V{_sO)?BsS8aqsmY;LIsPUU#QmzpzJBUfa9MpRj%+$H<&SwUHqoz|EM_26u+0Thj!jDf|z+0Hcxj{3;fsf(CMEYG7HU271M$SPy#ZLL*H|Q*E9zNarc_MqE}D$+^<ks7PUf2M64gkXiXZ0ByXbg5%vl>o%!$BLS|_+q9xby+i@O39XAgJUa(vO2WcvvTK<z1o6<OHgQR;GW<#Kdl#Og2OY-F4=4%8n@9}gASGy{xf~KgUQMtjoD@<C^|l(K<Ks~#n7m^c3c28ISbta{)A5G!{>AuQ{VsX!aD5q0#6zg5^EFq+HIx(XJtbK(udo`RWflQZN6U3wfrDn)QCu={(P3>TbXPw{12cug4O<5n(gAKezh&;P6O;o?E@3ZZ8+@`~p8fykiJtFWMw~v7CGCh#8Bb@RpJ?<3!ZvqX%&XK1(>jV<Y8JQO=c>Y}W{1m-*<jEHSPQet*Qh&8ZJ+F|Q(o$G;;1S;JQ3pQ3nnW~IcU}R3^fiRZ_%22=BW#MSZ+S(pj)^u8}z?74T&iTIkRqWN_9P$V^?qW4tkM^=(%>R0A31mbXjL3hsur(^nKqg(b|Ojw%lRe7^vO|)`Y8MdepUZm|e<u68q9BbZ+E-_~cA!{pT?=`S6xUF%f?})(&US#gwAxf@#QcTQ|JPc6QBlf-cLENx+D#xcDU`<r{C6<1KmNm2}qfA{f(RVxj5bbBb%aICc9l9A=nuTKB{mc`*;6X^bK+S4XB}%O8?H%ML}fqJAKNi)VWYBE{zNhZst@x7Wfj$x$(vAgZ}TdQi8u#Pq5C%3q3kv(K=_c!6VfYc-pf_9gHvizlz@>LP4JNrt+e`2gE9n9)vrtBfafCrq`Zs6ioH29G_;(x-ft>W5f9Y4#s&=b!GxvXTHqLHx0`FoK}VJ9@Q*R_fKrTKOTK4pBfa2Sz&Fhw8z8Yn@(l;#3Cv)%ik&wNX*EF1P>MbYeLV^=(L|4L+X|?Ag`%J|YbJszV(1YqxR$n8>9V>8|@YQWHT@@7N{d^|t3FE<^;hsssx5zFhfPu1CcvWcC9eg#;m|?cbJt7+uy4<g;V?hbxGBHsbvZ#N&B0h{t^KN=XK8pcPacwId3mB}-@P^ctDObE~2hFjAhlXj;4;!yPaZ6Fvpc*v;kp{H$FekB~m19UKZ-4A^K@Y2B+Wfq$$tF=jJ!UjMp#TK3lp4ZqNI^2E$HIUTmw201~hg+PVF-7a*oD}F-&XE=VK`1yipBX?LgnpJnC*WmkSGB4S%0FZa(CWL2v46NS37AAf-#M_I8tiTkxjkzXR1_13J)yX%Te^hwT!CvT%IBk!H6yFOvA_2LrnCf<l1bbm@lon2rh$)KY(C0}49>;*66L1gEbWnV+opxwKPkylINlZw?cI($OU0Z-?V7}l0d?8RZzGycqIiwLI80J@bw})rZvgE7@b4A4R0B*>2h8iSXTA(%}KCi=dT{Z0l_0A6d&j8HY^|~CtM~6dT7zdXmi(MMt;951%L_I!TD9(fUnVwYa!yzn53-2gl=k^Cc8QC_0LOkqWcC7u|O#`a-o0xQhpfOkBwUaE-nByZ_<qem`Abi#XrNGcRQBML<!4D7%EY&uW`u$go7l?0YJXg@x9GmitA5F|GKg~C2x=P;sysV++WVG(D5suDjD}12#PDQboBsigi(P(Qq$&0-#MV=JxKkp`oPd=bf9ZD5D-a<9DWN=7`(#TEP3j=gjbPT+R?0GB%f$W8B#g}Ml8nbZG9q#p@DX6*^0|eiH4r+N1uTyB|UWVa`mH1Muo=_5)@#w0g?B>9X>aB60(eIrY_Z~|lV4dmgVv0_gwboKfDRBoR0e(IWn>V))Za;IVq4n!g!{{S5d|HRO46zy?9xv-)CZ4T>xS`RgVdzucGQu$HSHy_Qa&WLAHb|Kxa?T_k{qx9(e(i5*kkVS;$AABtD}30bvuxCYlrk~x$0U1UxZ&mh-3G@cuR9@(1=W{k*NiNTy}qg<Xia{bwdpE(m#LX*8$z|V6fmT=A$0PJr_b#o2>q+V5UP0v3Sq4`n2ljCN<;2+mBwpsM&SrGoOQ&;%N@$sUJ=GR&vvNE(}}mSWm&UWgjny_!TP|#Q4UKS!6rrL{bIbqYu?6?9&Uy{Y^dfx<GqT8!jFr<Kq!8{7fijDM16xfa(+;Tt49~Hlhgk>#He!R8LW#JgKlTYO{NPf#(F#e$e{+^y-7$Hn$!?-nagKSDR`M?*TNhrU(SDU;636DwruPD)=Z;|v$L$K_ssP!ud+QQqcxIK01SD7>4GYeUQd|IU54_d5DM|9P4e43r*IwN=}q^&bKT=)@!`63aU4mi-NC@U2u`0<pzX#XOPN0lsq22|hiU-^eeeq?mDobCH(4VZ&>uHABOc+WYz|O}00Tgs=?O_sRogW{2o`7>LJH%iJVPfro}THHR#cgQ%262P7t*cThx4P&#Q2nA6*opNfFW*tsw!Tk+C)+3z57LivLvc1qTG_6R8<^exUzXf`6Rjx8gzqfdJRA2(GUTry|(HrX+$4-3=Rg#c&!^d&o*r;0Gv5k_fk^LwG%l1l%A|jR!=I$En<oV$;FfkdZhkH5n2XuU|h*g(x*BkypBH*tnrw0(OrI|mat0aD>9I<Q6_2=;}e1!SZOqpiy9}YU`WdI3FC#M73Yk5F<4_o=WY;U>W4RRA)L_P=vHE7)H1+!5n8o&W$?-yJUrJfPs#hZqh^_@P`g|%iwy6~`IZ!>Eo%(y`+*1~F%-odVUZnC3F#n&=L${f1E+>oFlMfJxgB}9dXgw(42Gq@Ud<`M*c6#CYIWDz#!JCS?7X2@Eg{G)+QFUg$tMa{fn}{iB((+f6_Jxt>eWGmii7Wuk`uu~iJ<{^QQ~3S6%ogLGmBDbykQr8;QHgRe6piXu%eRd2@BdU;nnc`PATx0LF$@7XEPpZ;;#Sq`^)h#3|}4Yf*L#Zfa5`tsMAg=1y%Wn#pq0@cusXD4Y=BTE{t_DmuS%sb|#!D7U;?wIQTyzyBM}0ENu?hl}KJ{9-)(-rk9|!!osl35P&A4z0$B`fU3bR>4w&D;SEKIL^>mMsj+T9>F!+6qUPcd@$mkO8}GlcfRN}RMSR)`GTkF<uxqL;hK|5t43S{+rt<~2uCJd$bM<BbEo-2r+<UO%<JfeWfM$W8oMI_PT(mc@;V5k@jY$lEIYkY}+dmV6UDotika9y<orP@0K%B3V?RUCe4TwMbs~zYD9UzSi8j{}p41~}F=!-&D{Zv#NJ6Xz#j8%3+6o(po&_r=>&<8V%MQ3)AX_%o9z;VVF(hI(SFGA`IdXD=)8reH@9P&?ioi?Y+-U1Q2ve{FiC8Y|x4I)uvx+H2^HEtB}J`ZDetw@Y0OBZzir{+0YkV$`fnt!fz{p#ddhIy<YKpZkG&ea$Prrl$PoHz>^h^A~<@S#l1_IO`J4<A+mO``;77!L63n<`2<r95Czq?!)ciZMclq(nw9RvZ4Ku_+DaJP;70Pmf{r*@>(bJxXX$5j(eRD4A#d76eVn0gbED6}g2)1=`pvTWq8%(^Wq*6fFOUi?eAc0VO0Mlc<UP{#Xx^eEy{3k?jcR_FD5I-SUnG`f9-JuP-?BJAHV!oZ7D2+ivdt_X#fc+faJV%;S@`1Amwq>xtvp0)orq>zHOeM6Cq!AMlvhFN0~JV}0+5(Ym+o!iI0Ri1s?1%R}0Ox?IbeMvj4}48X*k8knDA(E1D*?oyL%O&J@UlQu1VF+7&;hyxW((NR>UfjdIqxd|ms3Y%fL6cbA77nvDULx6-~SCXVXe?H!i2sC8*q^`6E*`hti2>n<yIFW%mc-QzhcK7|6QUh7U;c}NU3q>U=JO}YpbB^8afi_Y5yyt!WLx|J;81rG5Wk1KQQ?gNkb+<z=n#ND{?WQ|=XV}^Kq~aK|n454nQX@&3fV=>6_sl_1eX`ki;JVID@GF5ShU}*jOFQSgKf0s8qOFBj5oha9)dPuQUh$fXZiu>2P8AJryDx85bnG{hr0e@!^p2|5ML`TuVp5Xr50ubc#vkS>q^CAg;?UV?X;U&zUPN|Ll5ZqkoRCKp4aq4VXxcg~>z}!1DbxdkmoWcHR1FuM_`(gdEmST~^+~l2*WtPfSSEvTQP3O_iVIR=U$jLzd}c7HN`!lDhki!Gh5II3(NJS-a!Y9l?B3ZZwK1A#Py-C69i#jh*$NYm%?b{ecY=k#{KHl+i->%EumCe;P8hz&olz0`KhE+;v#-;xz;p7e+MxT(6!k46Rsi|VpHt92a5|i)JZwQu5kc1SI?s0T*$gX-OXD&L3)w>9ZK#q1E3d6t1G(JJ$N}jL<j`|bhm)0OrrEMl<1Az>%hcj-N;Y8Td}NKp@WvFdScF0xF|C+z7s(bz1i+$SiRXM+`4dvVJxY~}IOk_h;~=1%?NR5*rEGn;ny|({);C$_fbP?b7GNfg_n|tZ|IGSMGlkCpw@PG!9m3kr{9DE>DU_JXC;Rz95=&))EUYY^K?bO_DLQ_RXFfQ>AT29pGcBpo%!n#}e<&PQJgv2;ju6r_t0rUMyM!3mx+x;wsPNb1!7I-l4AqB!$|~|m`cn!HM)ZgDaG$w`{ucjBW<|@)b?>Yc8=PlH**#2<HvC^nXd?T;tt(L(r44~fN}JPwUs##?+a2_#-gH*TE~gs(1S|yCXL^}KUN1;x?LcHDsx*2F5?_Ky_<#H!3IU1O9ouiku?cR0-dk?kv32fn+KI>@PKxlH-Y|EV#r^VO>8q?Eigiq5k^sO>&YI)IA*fJZ>EdNl49>H)w)yRUseOqv*=JB=Y`Sg{a%J>WC&cVoQTRWthSh1AT3?x6VGFEiny3m`Nb}nyj#Hre5`{+`ueRCQ-v7%J0_~3X`2}eQ5IUI><W7(%#p(q{ey+hgSJmkl9{G~ijL<nkr%K)cHX{)31R+pw6+9RCIZ)+xn>xyVch^X)>x1CdH+V~rwRw!Q#K5g1WI!b#l?nR-qut?{S9xClZc4CT3Z_tDvB<d~d&<{@jFg`XqNOyYjCE*9tN~*y+Z#)R{&5bJ2#-w*e{Dy6RhhAcHbnFO8l9y$HKY-C;^G$xbdOfmI2-o9RA~inu*a-+gK+Da*Enc1Nc&G6Zfy=uHs*NqR(ufO{2JOZ`a}W4BIY+JC&zFT5|5c7tkL`lta#;W2IpTy(CuqWd#(0;5Y-1=Pv26fv;$q((cKMg8afp~^2CAw=w(yOphXE1*L!8$OJXaD7T9~A8O#CHFk(nCkB}5@<JgiSzfMiE&}d7(D^U}#(}3BayzZafaZNZc5uA}Ey$;=c8Q^G7VGd;tyUk2Hsw~=GInAfik*uXZf9G5=KX(d-ll9sI+aTq2mZv5L%=z%8S28Pjr%entscippS`${5-Psi4Wd;!ujvbA*pCDx}gS8r!mtHE_SFkOLVpM`ti}-CGslqP_*}UgRs_%tRs3Ok^le)=<F^;m~5KkVaozRpk`j1(@>)D*)J_DK63yQ;bQG%vjtk*B=41#WE@`=m|n=~sKg&YF8kh@GI5<@PiB5gnkSOxcRHxK<ptO7GSBeO60sC2_OB$}lZlnAxPyGjJ99AFGOKoRly+M)Ma%e*=lFj34eY0R6qwTt_2g5*FpUCNMYS^N}~P=gJg%ldG#B~&6T4_e@o%e`<mlXW$0z0!^GJPmjb<Iw;afcP1JKe5zE27U5sY?CISf#gP4#%M@m?n0?Vt+mA%7LAO4yTj=H>4~aXm?lMtP6hn16aS718IYQTlrRje{%(MNiieeJdT1A};{mijPPpG>VL$Rsw4ot%w0l;r&rQz`_Q!vkJWH5x(i9gzq8WDcmPVcS>DdEa+)BhNP#|+btIft-s8qs9d3&|><1D?+Pl6!%azd1}8KX~iwV>$|yL24X!0yRuFhdrGQB`Zp+@NK(sF=#K>J!m<uqam2Uh`prTE0tCC{#G{JypZ{N<<qhcPwxjOeanjUp}Y4nr(tc_Px|{fIu>V@Onj67z{NSnM%-d)L%}63Unw({qyHv+S6Jz@A!DHQl@OV8TU@?cZni!_NqvI3+3cKFeiGs2A`b*KqY})n<IJ_G4LL36Zu_$awP}k@PMD3x8GfZD?K9jXj-S8^x?uhcwWeW`rab(fE)TS=3S(1p}t{8u+@ccf{i1~GC`|n9?)Hw5?=4JxBr9t*D{W37dsrXnHm4XAUYe<$p|wZ4^Khy2Lk;8j|M0(Yz^xsU~klZ#cBB_a}MMYXkHC&N>vg=ZT<Z%2dro$W5MH9ZoU^sp^v#Tso+CKFk&XMY_IBVpe-93g#cM0ZVg5it>o!DkCmO(EinTV&1v*X^(Fi;Y&Ond<{WT{Nm`F4@J-m_0-zZ^y+@b5v(W0!kLLtUKN&oF<GsjzctRhs(jcdO0(q%2lr&q!o>Wg3t;S4L2jYrH5ORF`)q^!JUlU%dz1cdatmKN(vDQ%#Fo%fJFUDI`-|;x?!8L%B=#)ZKT5>gZW4QylGVnQA^qX7-HC{0luQHep*=dgVB&@!3TXHf8XK3?iEOb$YDW?}}Op+XUxIrk}^#@M6_F&ZqF;Q_$0=m?SOaha$njy!XiAG1d`Nv-)03+RJVvmv#to-G(FaW6TFjhnMeA+G8DMNkF#u1pHCD1UY3K$S5I;p+EW?oE%Lr|RYm7IViEj8d)TH3GgwttJH<ra&p-4>@w!dv+pn@rvBYZHjNo7C9Lef70qw-z{s8h#B!2iu<vW9|*!mHe4{kMB=q5flpA{?&HzF+-EDho9R|EHHqU2*tb4`g4JgnccqACnc1EZdH~s?+~lM7~8yvK}|nhh>RZ!+@91vp#y<xno!Q1+AvgYl~_tzRckUH3ZV|F7ii$IZ`RYd6j+81W6N+sY<ue@M`>B?6Knpf2aX>*msr~<Z^*F4P&h|-ATnt_2#G-%ybLYzUioBBa(E1n&m|*gfBhn}{-T9d-%+B`1AOeafOZ<Q@WZbaM}nnEU?AwG)M&2h5O++G2(|FlrHR(dNekMcz=At2r~hR?=pcBfg4t;tcMxv(#jS5c1m;b!@kk`SOXzg$nY8j6fsksF>Lqn~`IQcSoA%H8F>cg`2LLB*0rO@O(-%2suH^~twwwqF&shAWjXlVYPhuZVH#n7Rj@XzAXZEAzg&;pxn>L7|vhuHGO*<gK8=jh!Vm0rP;8r4<z7EnH)96*8A`9RkZ#o{jgg|5-b8iY8nQ&*@II7fNYs4xIhuaz{&7p`<*GP5*XH9s71W=&l1Zrd?P)J7nnS_F#EVL6wL{?;Ip8ulrfAfRmt1X}y%*wk0!&T$(-pbJKwZW!bp9jT4wfhK&L)1IT(N-A#*Bw*91cZm%+c4n%#-mZ^&JiJK8GzBHZNsV<CS>F-dy)!AdG&Dra$!+5S5b@MXlcPEt{&ae(u{czLc$mtcv*HITp#bL-FUWuj{MqeTEU+hT_bqax#dQM2&c<ix~_G1Aa0ID*~=>;jCF?2d+~Y-032{|$Z<wuWggWip}2)r^`v(F^E`?I$*V4{N9DK)%=u2+auI<S@?HG3WPgsi`M5j9>ZikjDQ$hNSZ=sCa)yUqEt{A#8s?ZR2-`#9c)jAz0ET{Wr-WxTsc}>!!_G+=#k%jp8@a?8OPw6&(l}#`g@_>vhhB@mZFE4r&PE*>>9Py1u#{XxoA@RP%*mhHT%7lpwi<<v@*u_ll&~{FzOLUGEM8HyghY1OPyJ;9?-RRvM1^-9yDyW-tl*o~i;7M@9wxw&6c-l31{M3SNL<!<@`2A{*t}S+2`ge17ul*gwZBK|_Xfhl?0dP<N5tGD%2y?+w>tHTC9NZf|B$P_Ry?OaLx_;B%x^@kaR~DGl5+$7+B?$PJ5?KF^{Q?H9=vZO3&&aO6WD{P?7Xhj>rYTIO;|T$F#HGKu7Z*=Cg7RqUjjFP)EXL&zVlgVBU;NAtaMrRWbQddIuv;_@DH*bz$dHH9>6EMyqaH^=uW%K_fP#Lum1uZAsn-faLBXxDR(>FxVD!KjBm|~@o-ZT8pzLGVHhS~^)xPP_W02?PJw^~dw>`MxKbup#<B;4Ldh9ROw(;qr7S`i+-T8%?I|{B+)cx`OLu~os!<zdgWVN9MTQWf0>Yspx7kU%$fZncN!%qeCT3w-V#9_bW(Wm#+c5x2AeE~1OpBz;+xL{fi(mefouUv6<l5A($f7-$k1+F*(4a>jT263FWKkX)WS)3YC;_c4f6Z=S_AE0LyG)6om$c{mXMHv+9*8Fi*8V<00%200E$JG>aIwsxbr80c!tjt$1E%Z$YPKt8D!{kqs|r~}l;i8%#$0m2_?@79QOPm#tbrN}Xu;d=LvOjoJmq$e%Pq>jFq(~YOJzLcd@`;)I*}+~i7s#kB_1rJz_<;2I~7vY0O(<FM8ZPho{*tXiQq<JlYKgG>BL)9j2)1ElH!`&*Rb4@W!NVvz}lymPt=9PFh^(II*CE?bKC*&_vLgBsI-=8gFNUOs;Fb!V$74i84G8E2}$V46~#Oqsd~bz0hZ%SGyQ|uc3WnC&P1(aua2J_>{RFA->#Q|9qpV=L?bDDsD)dLqGS&HTMq5J@mj&9VM(bVL$pMuOi&lP%bEN6KlKK(-Z9Fw6d%spk{=LoPiA^snSq5W?B$xV5vdbvEkZsH7+r7W&Jsfn1iz0!L1LsP&JYEUug))tYXL{*F@n|+|NUXFEtskt<}#NtechT@Ne8NJKnAeVH3gNNsF1NMY=V{7eE*^TZ<3riHxdeR*^Hrz-Y~90xGBgii?sHoyXC|M*c;?H8;O0r5QPrOx4TDTE$5Z#bV`M?+0?sZ2_Wt!=e$7Bk{^9wvk)Yh1kQEwfxEsok#($yr@FL-&*mj0@J4!ni@EQ*6<5B1Yd(rL;g6EaQLKf{`ImAO03~b|O0SFp;Y-R_4T_F39P_iOMn@U=G=V`!kw=rg%Mlbwjkrav`3N%@fi#)~wIEyDpP2s$r>mgmLC*m$zm2=5WlY4eJMTi_Dth^Ka)Drq%-j1Yj~yc9Ao@5WC2H65q{%y1MeiwBG1zhx?Fl(8(1y#gUt@lR0GR3ZFj0$+xoMA+)a|;mi=vGcmR<dMcRMrTNdg=<Pt5LNCvQ7lV5kDeSFNC^I7=V-M-){Iu#ZbcH_Kp?ze9wbI@1-{&^}cf^A{V<t%%PCG!!_A3PcSlKGIcf*xWtBR$Yqluv?+c7g;R<pED9Q+O~A~#7O9e6I(Yi40Mw|-^S|C(mAjlOtw9vp-sI*b8t6TcKlt{+Z?<h{h$P{b%r&9@rB>SfzMzGyt*((C})S<!H2SEAV^o_f8HBnkWa!aIKN@&snCIK0q5RRUJeM0a6|qc_JavYvys;&k$WCG7y&YJ^RnnWHhp%@3^E=~@*gdF8PBD#cYWri4x3FF)&e>f??6>=t_YElNMNSw_oo1U{8!#Hz@FGHGRv9I^Ub3uK$(3;63Wo*FR@5yeAf_O^$Bkp!^TD1v6nWt!BrhNXgwpM2@7w)3Z^UsPrsf-bMBC<MS(!0pMm7{9!Zw7&1vq}s(I<Lcu{%$)DabW%JC=q2aIcoTHu&Cxx;=b`i{hn0$jC2J`FO|HA8fw8jQ((0%Yy(_J7g)KBL%c830ER9yyUT84btoOcGJS!Ig`z8Jg&Bp=@z#j;}~!znU$y1uQvYJ4t3Fkuhr)u3nVRCes+DDh*g867niRxvBcARfMDK)?zkWl&TLJ#uy&RR<H8KnqL;##RN|9=!m8$@#n7w?w5Wryq{{z3b-*YO3Kp6e5Z~>Jq<--UVl|PLR!Uz+ZA2=04z*F>P}c<$Lebpzq2y6gA$Ai+s8kZS)%dY2?I!%bgokqIMpuGJbof9U?%BQJEQ_PwMnNa3mo%OY7Z;_7e!^O2P8JR!&A@qlY=vWWo#Mj{Tta&`3TuiGKiVQ<BK5CH6@Zzs2b0-qq_f#>Hff2OdiG&7W0Xj57A!r&isAUlUMkpo_rJC4K^j7<4^X=9s+Wx99-BysFD;5{8dr)mQ`mE&F88oB{1+2yHJGx5e#STCX$(!khY!<?I5iB^v>&eJtq)_GFuAf3K;+n0Rs@d@<4WJEVqGQqov9FflDMPR-fJ=Q1J1gWMF7H=)usdZ;c_^uF*{TRo%!UT1#e4T7^W@Tbd47#R&2EppkXFF}Uvy%b2xZ2CCmK2?{v8J(_$VW}H1TKzUf^lsvYc5K@6KG1Us}>lK(N+$VDS4d8O<`5e*I>e+V&IUxub6!YQ&$r?RnWyDjw?~sD!g*%8)h%ALI*{otkVL-U9xqXWY;xqRI#zK+|=O6b&u+|}hZnZaT(Q6D}@!u$P($=zvOPt&33{H|{#Kc16#MKUE4>@6dG!;C?zjk6VVPmmrSx0b_!6hE%lp(HEy-H4OXrC}E9cO%kSWqgZzJz7?*g@+j?FRV-C8hEpaUj8upz7;sql;nI0KB_lt97;U;$EN4I}v8y$F|ofUCvFohQ?^u)bVTM0KuVI)v)Kw@*NEE(kAJ5msYOeO|&Hfk8LR<ogoH7a=c)56aOOofSeDfRx;*@@+j;HJRFC{PhH5&+@gpKoT6=5d4)u9Uz!)_Y9V>4{n4quX2eL`tRzOfhlO7?*p1&psCxIU<x(}~BIu$3v80*)U>1p#wHyPFTqqp@MP}L`bjQqUju`z-FN7mHtpPp(-%Wp?DB=mZ9eD#BC~~nui$^%A1xL#l@W!EQasX86vc6g<ki)jr!>pogbQ9osERGWsgbT#0k-rHNr2EZ%CY10C*`*05mZ*nGI}c|!FwHJBf}CG#(b(exEx4BEm1FzZlm=j%3;0dz8KXURGQ++b@KDPn-3Rl@D<pXh2a<`*gn=)sg*YlexWmUH(=`RyK27p(@WO>i3vBntCc$*aRkRaWmr}MxB-D4B!J_+^#W5f(9*`$Gz*2MHg;J_Dn3`v_CkC;6aHD{WFThy!RK*zw+DC#XgAGtR`KuX0MJg!G0KQP`bzq}dGZwwe$<NlVeW3<eho{&)XA5(@(8nSBRRHPxw0&>kTEiVVhmPELZD3>l+?=%OnRdA&oNL^E!KuRRvTQG!yFwHg-;TodxdhMaV;jvA)kJQ!tddEjuuWtLdKzw?{YbOHemEZm3Q`a-Or-t3C<C5ZE1Q3xx<{oPAQ;i!Omp-|>ywA(j*+F54#r$mgHc)-cJFPQGS^6p0jfLGGQQ_SErd{=+bSmM1SpQByx*eEFa;1ekm2V)Gyzp9sVTgn!pT;jI0cj#0hgzDd;nzte*j%(L88bKsV{sgwKZ8J3TelukPvB;qRnI}i9|e-wJMEVBO?@5(!iW0ArA+X7~x^$V{$WE4Pm%w=bY1bVt_y9ko`S$pj2Ly23F;QM21n{dzI`@1cyc@VJYdN6|+M?#6k`amq>>W1{g3Qad~to?Pf<^DN=A;-VBRD!KsPT?YbF7^TB5Lx}(Dr9ba#Tfw1le_sM<l7drd*zfcGK*Wsb|7y9=O_djAU6e`ir`=Lv0Jy>`2m&=^@b9XIkXH2#X*n6ATaO0$TOwl_#6&mZ5arB><XzIV6%JBmi2W##uDJj{C+jb{TqpME?pN<AB4P<<b$T;BQFp?p`rQmsS2tX~2i-XS+B`zyxMgku=P;ek&B4hbY=AIiIJiv?tKyw6DN?ws_m`rGAw3?MZG+d+~A9L!?kVwUGOO069M3hd~bz!{acKNz(&vQa`gu@wGNfJS+j1DDu&h3Lvl4??yJ9g&-2mX-B_&n@lQ$`L7uWJXGc2{&ebz0p`w;wc`Ml_{4wF662r}E+2fF0@eK~r#$rd>gr69+r(G)*qDq`6_C;d5T18L0?N13P67;E1e6vLZ&X2+eLiNK=Z62WO<yF~zJRHO7?D%qooVyrg?}1OT`qTM|?|HhEwzC#P~oS{~(<K$L@sR;RiVTx(M<d)$pEVIP0mof+A4mH|ZZ9=DJuj~QxJ!~gEF7**fII8&T#+G^Cq=<TyVtPJ0vbDEeiGK1j|6Vz3fV$$Kk4(HlACP@VGhd~jb2+<$0cRsM>va>Mhi0ktibmBx_S<I8&Mxh`TEEX1hY#A0%5@u#|;+eW76?%$Z79fb#7-#*(FQ1i_@QfMkchd2si%w?y!Kw|cX5rIcaZN4O1Pv7Dw+o-6{v!DuMVEm9iS^?I%ZgTeFLJxN2A*pUk<ehu;gy-Y1OGI2j7-bKDq>ou`xf^eh%Vm)wPW)^(XT{p*-~xNY&U-|rV{cz5uDE*9}oiFmN@9I^`H;>Q17MQ>Ox^<G4a8#SUxl_*bNi8ElrIm;Z^s+an_xHdrS`Xgqwzt_<@PW56a^yt<s)U?}5i{L8z)GfM7})x_(<0qI^|##KG>t&Dv8s-S@Y7U+<g@GNqYP*-1eWS}j+{!(KX^fnJ!z0B{$&-6>4L>~qRBJvzJWfn<FOI>FjvRr=8C!a}3pCxLyn%bH1hG<tm0M+QP2`V)NM{XI~cS<ubv;)KJth&=*|gDQY*3=(e8vdKTLPeD18>Lt_9ziV;;T6u}iN=Jjge@dYk<A=ajQwi66_5vq0@K*o&gpv_neuuX|y{Nj4d*(4i*fm^mCh39&_TWJ?35O$!BxV>J1k0(cd7pToQb7fZE*_i$v^QHmWab?JataJWy6_r~;R)&P9Nwj8-Q)|R>olr6H7v5k?D8fV>(BaFlv*{Sx%DESfD#=gn=Y8}6FT+ZmxoEe%_3{>O`q^71Al)l6Cq{HO6^S9P*1H61%_3mweG7*5xRPJ2#oVJDd}ZC6)v`wS|PYrVSSdz80s?L1fHMECu`jeo&uD;1DJTmPzJDvt>96RwH`7rvT{AhjY_XB3@45@W_gWp<1(>uKL~#G)p7=DlEow!KJ0;hP~T_D1Kk}%#HUmf+|&tEb%#utun?5%)|Ye3|I0c3Jm$5;9???`&u#GagC(NHQRGwWNJecIjJT_uMzaF3c2|FMq?E1FBh||tB(^CL8{QM^OkrP#c&&D-CF9E#plg%`QXj^pr5LcWylo>`f1DiaxhOnEr0E<0Z;}e!+aQJo`lV$LiZ3Q0h>Kijf7p{?&f&as3K*5|FUp&4;rwQ;0Rk6+8U~w*I|MB+mzm>ttkaVw6YG!yCFeL?8#Hg1tOAqsKJ#*<c-}lYTDu5i67E+V?dA(gkjkv1+9bXoK6}lE8vSLry0l3KEK@v(E?=BbdX*rBlS=Ql8wq~aB};v3s0(!!9`_V?4>1`nHv)&5)>QibZiNnZBz(EN&9siJPk+ej*6p^iH^YjEWloW8b=y-kju|kxTJ8)O2tv~IX(AKlvjof2Z$$ZLVBM8MD+dWfgwx}?u_nRYVNqCA;p#OSJng-xdo{L7_kt}+5$ELzvs(P4?0A(zq=1Ln9*S#;%n81FOIXZ)E|SGOB$T4{N7-w2`dc9d8Ae%bZPsev9Tsx619#L~v<ez+$GI+v;uusFN1s~YKAjKjR%g!Kwt=-U0WmP@4dd(K7dPo8{+LeoAX)}*7X&p&U1%nYoAHxRu!z`jMlHsjG*QVjh{u2vMW%16ZrHVVfN2)<{xVzQOl+c6=P7CI{a@;|xCXy~+C|Job&c9_d);_!FvXj3lh{u+JrLgn`=3UdRIF*^f}5tTHv2lOtk8$sl#9q`(F-+n8-+$sV5m7f=6*tclZNXnt0i=2ThgcFNjodt<-T^hY#&cI0kc|KY#2{xXR&N0nwqEvfa|{plHztaAeh*ai0BA@%1)>FQhX;-(%xPtbi<`~Q^w^JFQ$)<f(>}9Jj^iR9eQE*$9{kF1esTxx;x004&y3OGk9|^d(93TfBqSWgE?VbBlY3bG9_0YW>tfBhrwAtu&dRcypz)rio13TJ2+Q9D2+e6Fn^5Z)FTv<Q{2~l48dWvNrMI%Vy@m>025m=*@x&MJnf+odBm@ZI<WJm=;_>^@_+?eCB5bYx2|{jrIsD#!;n^b<wrPD(+RazwUSekY~slkN?I8l@T5TWS{l5x#;Bqklb`a|2qm<jeVug&BP(r{FcMoxy=!-Ah^5ZHl|F?nV<&Zxh)OaQ)OAWj{zUa6S*sBdbvon_QRA;5yesujLtuKQuGbw@f(NifO?fG#zc_4bPPGN=`*k=5c11k9{W}KTBI3<R5iEyk>oLif_WjBHWmxx<QGo&4c$B6Y?)Bp(N>$CcYL|x~i<{)R0L(1EQJ7O}hSFnikA36TCEx@Y_NFE|l<+Eq_m}k2idv9G;U7G!wQ32F<f$sp453Fd+<@{wZR4U$=u|oqFks3FU{c-93J7r)r8s2_l_)_FuQJR8poC>J+Lq!k;d(-~sRg}^<@Ck@;kiL;E6eJ!H0RYwmpapyX4At1{SaNP76$K;4Y&PqPSo?6Oa7{*&&ua=6yk6<+&WV?P@lZ*J)A_tODEJ{*vV1gj@$zcwf|BC=bj>urxcSqQ4HeS!WE98Ob8el<+zB|s0x7Q;DJ4uSyQnD?<&=B#8GVc3g=w4j+6%eOQAgs4zaR%1$#9cWRqto!-`Z&!(ttOWcVns&M0utO%5g}zI2YPrhYWM_ieM#A2cnaK900s;9_VuONqfHPojoNr_*B;!9+R|`5&eo=j0s((X?tyO8i%Q-d$(G0$waVFG$KEbh<p6OUt%yQfxHeuzW`7f!?isuEC%aFzP+n9hiSpm8`>8TfvKjVebUM*uWah^{}`Qu3YLj&}auVrfL3(UnPa%Ie>Q$@XWzPkz}JOAJ$vo%&6jqWZ|kSw{00}jFsBL`^u(e!^$u2%|<eklHYwaxP5d2_)bsVYzc$O=ol#;G>a?hvC7Io-;ZW-McXB@h#izxD10ZEyc4Sg!J^<T6uMSgr2=;=ufZB+dT`B$4_IGbED?(s@ae$|5gEi!k;D+UBL-%h2g}!6e*j^X++67jEg4X5Od!+c<Bnx8Ve6OjKM+xZYy4n5Vi2Z!)4#C&SZnhE%~b#Y4E+awT`qx>=R|85d6--1Kng9W1&%5)$*hcOi<q51u5$SiuN=ylE%R{d_Gcq;ixm9Sd_E;nOq)H-D?LUbHL`9K0!7SU4{sc(*Gsv(?6AU2BC%Q<fvj`$Vy$_cipR^Fk8YU=fj`C@zMY>Z?>ogRsB4Xc332}owP#UBLKbOKJ7(c%_6EeVCqHHEADn_n9(10`l*K#Zz;}=JABLtagp^rBZmd0?o>2k#s5!P*pZz5Wt2SCKwXfyJ3FjbmR?qQ<18u6IhcH*|iwTImeAky>A25`R#E`q;ajMr@c{CZtlxB<U8SfHJQgR?)j)s{Kf;2Jo$W*#R@7&zxf>gCiq=&~fzZMz}`%a-Zj7kWoxz;UjsRYD(VZLb3<91~vBDmTuwZHvFCb&?oafE{kWa-d)`x|M?==?`pupomrKBiB}{?JMTvOga>+s<pJ1U&n8pIDx;A5!*qex+p16nB1NGFRwb5KhpJb8|v|f|+XEDe!v&b^SK|`|vjyfRkf>FY!zEDusu0#}A=!LR;W4`O?GQgnD?!84^?#9m`6lro^d$vM!b%B)q`Y;i@md$M0|ra$;bKiE_-Kx~K~7VVK%*!M&9`Ca9EE0tJf_kiLQpkogGAlA-h217(9-6nwEGFgJ1G0ED1j)uJVThqYkx3PK0GH0n%?5mmsl`xos)eidDX{F!2_HeQ%d@)*&%C}_rE-i{bV9@ADt#b(9q*W`BmL>Cf{bCUe%uOysQ^9`N^yt8Hj3J}H|>j*g@7EJt9UEz&Do66c~A#5$7tvH<od%v-@2rfUyl74#hp*}&3OK*zG7i83mDb5P~ATRy82E>c=Ze!jqp%M@mV*G<dqEjS9Xjk`MW&L!`l~4%VXX0gijzaUUJiQvqNgALc9_BE@_>_t53{W8{p%ta=*C0SBpLkf0tB{KR)5MfaP8^5?&$Ri*o^&M#^ZJnRsOp_~sQ0(bh+S>Ph~CLFF%H#9PT~^sf0mc#k87&|S@}6}KqSrHc+z%t@Uv2Y$|J@?GI9Zo4jC%fYVw7JlN(@mLSZzSxUp84xy{R!*q}*=AsR2O&Jhr1kjIn!&pOi*FAI?iYlENh7_o)cSWS^(C;ZnV!S3xe*fPp&&WA>QSbl*A8EqTT*fzMivLSmWhy}DS$8Hf6_3frn{Yxy@rx-K+;+cX5njw4_5Xe7U8mI1Mem1EnTIkx6hP14Orh4MQk5e>@tpa`C_<)oMn$ANb$B^bklE=IX>bpv<y)#k?HNn`pM+g<5oY<PbK}x|oI%|^!w$!SEh|>~VR8xcf=dDZ<P49?f&yKc7OM$}|s1^XLGucua>SKDljL$o)H@}fg)dp7Vpc44|9!zvS=Mzmg4kYV1;Y0@HIUl;TCSte?Y7vS!8C1am+=Tol;aFK2LMX{~7#CFCY?$SSa>Zh@cP${AESI#B^&^@Xlc#bPWp-#GRksHj13MNg77a+TBqESa0DA*)0DxzH?a@m{&KBMI)38OrNdc+DNU-HmBatvSkEgAJJLP~^sFStlpTfVt^`;!P8!Fm1gl&2`XCii~34-dbEJU}BJz~^`t{~tDebYC+DwwFnArND8e+6;^zuL8Kk;P>jD15ax8xA5(n9>qWq-^LCipPajBEVB=H&>L(j~X9=BVj~v#)+7~J<TDuUK^Litj!(kujGKs5jO=19Cz?+g^3{n7N&r}Q*Zw&pX&G|q^*TA+i?BLYCu8tJl~7qv}|L)-SG(XHG<p&3u+Cv+FpMvT<N1p$#kYB+p;PfjM5yZNPGmTLQlVri~u$MzgMZ!I#@u7fCVV;mvw*$|AfgFOtpl$E|(7N*;dLoHUd@-{{8*09=p&-fkN|TenSyyu*rklL|ZVaKitF8EK`ma1sqL;%?a`Ro-sl)Se*|Kg$7@U2X-dOG%yo(eHi?R=!(m_ZO!QYhqX%s%$aPqM$II*-w^(1f|=G3&!BKvNdb2Rx?a(#g_mjwm~-`mQ(_K2@uXuvT&Vg?Rgs0Dd_L0!u0LtDy2%GAc2q-jcK25lxYY*%0$59<`@=xDpwDyBkvswKM}{?6HbdY`fu#uFin1E(T)e6GUuzWR3Tz~Syx-p!Q-C&n62!A=<<9Cl!13yjN(2ZNVfX+gQ~@mk7&tj5kY%o$Iv{q&Sd?7ri|O(eVUjQUhTl$|3Nv1&1%(t@7hsausr9xar%;Ij`PUy5sQBc%Zj)2ueC_Ya0=c{uQx802CJecY-d~tbYJTLZ-7zDRBoCFe_>5#cNE9;>7YdX~yg;_lrpiEJ*cqw()N*7A<8WPv9N>OTJY9!U8Sdmq*c!=`LQ6%LcW0$JJ^?M)JRi@1a>9W`SeZZUoE-42F@s;kfx&4yWQlX0U}R;@cW#$-{zlav+aj@m-v$-OxCZpD!G2)kL6W-Q8T)DRTdpSYvf{>E<DZ|$Ga_t>%S<QFWs6k}JR5xhAfe)&Zd-*iycux9MN5@L8_|6IW}d2Om!q=?%&lf1!~Hf-5`ieqoOqt4DADcWiJ<p#F?aC1KyY(yre>W4D%$4sg13;8XMf{dmx-fsr^Zek%)uLg-!@QAfWl+Mu^$nb!)GHZAP3u9(LjCLEQYO7yVy6BqkbFZjU*4W;YS`%PlmX$Rs3Ey-1}rrB$DwuvI{jWfxnD&R#y&X)lpQqBC-l}BF#Laf2bOSkc^)vp=fjQBc_ZW1zr<pLOSV9F{`u%Zd_a-^gtj5BkiR9r9hudfgy>>LnKbVpbm885bAe%L%4q>!xbA#;3eO&xI6)VvyZDh{utl)Ft*8pXU&p7mpgL86xi6}jUC7A@=@HqI3J{Xbm+6FQa%x^WYb{d1mY-G3kn^;^Tw+R*y9`RP~XA$!tl8ggsDvk+!i35HWK_PVk>ONrA+%I8R_Q%PDKW0<iv)t4c+3>$F}iDb@8J7DeovG07{^W1!=(Hl1F7=m7w`yaHe*tY4A5)28BANyhxD}v`IbhhL$wUxUZ2@Eh(ix-7?6s+0WC#C%dVe>?ZF|@1w3JpU#b0WpV^#0UP~Qz(VaOhev$plg1}=Y_6DIK!^l5&e#U1WI}bRwj750&?f(=orUwz)`@#{X`VP)8k82us91ICtf}CLnJL;Xjna=J3EI{Y=WI+$g#!YC=DqzJQRK|qODd){w1ui_2D)T+q$*qL4Fh=&x5~K2D4JWMANvMX*BTJ$(pvG(YM9K1`e<-aqyz1FY|1+-t>A8I=_#-cptZ9uqe|B5170H7gb^U>JF55((R-xXZ^?t2Z|9n~|F`EH8e26M@xU2wZoQP606en(VGCt9&O%oYQN?%+!HNL+l4`9+i&@R-YrsLnHX%Hf8|<iH_vHE_VE{$0Rn^los90;7)5;KJN1L`RC3xD~(dageFckj;!+EG({ch*#KO8S+`-@X-h?OR2PLNl3Zw5XQA}sCL@xx^#t|=x1`!;}tZ|qr_od-p!HI3a#A*BT9weW>NJc5MGgI6f5<xh9*(H5(3ym2pLcf$Tw?$9pU^NF2)cG93&$C84RMrmZpzb3|^_066A9ZG^;Zk^@Ia3c4X!11$m)9c>?%4{C+TloIWIWm)klLXo@#4V}b2ne>o(K4CA7O*{Pi)l&yXteap;D0Bu%rEEKxKnvc5|!1W-0|?d+UY_k!hI_czx}U#s7J;t;rroR;5nV4QiiGW)-wRf&+d(usk)!Q3t5h-ex<OFU8;V%4wo$c#BNDT?uTzH4l-3Bi1bNdseKV_N%_e+5z7JeP_Pp!+Kq$f4UpI<>-8OPCUW@b6LC&BLv{}BJDi;4Gi!zrDl;$*RJcr*L-<gID{B@Ncoyk>UuY@`1Xvx2QPm@|9yju2Tr|6z4_0n!9(4V&@}Cz^c}rL>GCtxM_qk;0e}kV}QmSWy{J<2`0n1D|j{4bL^oHj0JjqpUYGUjCK*bwdadsw{$VE5hd;8$>=-qGwzxX_D?mF*BP^aliyPg47t8n2Llb#->YWD;=ei)iQR)RZ8t$gxt?%qsY##wyBb)jyE7}#ZouIMhl>Te~trAZ{9;)Ghv3ji7!Om_0F)_L~!{LgZhV&;!l7@!SKP!V`9f<VvOCp{SsKIJ(ilkp5EHF4d?d%>PCK+5aRwYw<Yf&GdJitKX0>e|BjWjpf6-Q&06-=v#}JVC$nJ?^|qa4uo@vx?jmGmDzGJ=_Tj%9m{zy1$FTnT<No=C8U%1!O<e$>RrZ&U8q^JTqihMWf%;)d1XsRCyaZudpraJmH|LbJ2>V1d8|You_lb4)3F)4KVvjsep<jWCKXrcSuhpfXsEt{_&qAk>4}LNYPEets*0aM?<%`v4ydcK}reGAdIS~2Dd)<=YprC2!TP(2sor${j7ly=vE91!RxR(wrviU-%8sQ`-hR!&C39)+dom)2dG_P=4VYjs$meg6)}TKbRL0S-)*U<80Yh7{!#q;yF00Q^zeI5?G>u<O9hu-MaN^OfsVcaT8mrKJ3Zw>5*xVRs=7WnG{I^`6z<8-L3-?HTow@E=bP6A<4HsL9>&VXNZbpieTAp$X10}$Z(ELZE>llMylw=LL%g<CL7oSW21w0cfrCB&U}{&D^%oeV!OScI3PruiWX#pMNtkfw<Z7}eGAxusMAVH8OCKQD+THt6vA3Q{XV|syWAz|Gf7yPX1{qYOK|x4(V}{@kFM|P7LFc>_EMhmv*-$@f0OfAb9*lDLRwrS~UB4uL=Ad?l;S+l|1M7oH*QFd5ixdf<q$n2aNqOCD1+P;#`5ui7TgYNvkvEUW=-)6rcJ_JTE-$L0Vg$<n4sXqE%9U~Co$8!P4w40qA9T$k^RSKr3L2;+r&l{PcxB0=;oO=TBkLtUA}EC1Bl2-%;)_1`m!x}%#BRVQi|Tf7srHOI%gh|tXNbZ*rWT(!IglF+gN3_jv?)&oaVg-QEY&H0w}&ttIv<<xADV7Gt=kc*`s)4u)(k9ZN6o$Mt7o84M15e_FnKcJFh3S?*Y&#?ZZYQ$Vh6SX*GZ7{#~r3|Dw3F1hiQEE1DafCcbVDK1!+IY>Hg(Vfm=b0ZOdEAN{SHI{tw(I8~ooqi7<KQ$hIxL3<-#xryo<%BN7;)W0v$om&5xMaF-GB6j{awYM&7yy=qxBN(b$3IT4qnT^CI$LP45=Fh|5-Bl_f;SiXri#?Zp0GE*?1eqJOM_!$C1Ns;u=Z-=k8x_v7*y0xtwOnh$Z52O(v`UDdfd`^Wp7)^Auy=;Gv>Dy&q)}lM=Bbz#@%FhsAR}WW@=UC3kd4~t;#8PJw6TTxv%(b64lGHVgJn9k&fX#NUJ}bYxv41OBp)}D7J}IT_=OGgf4#(Qm1)Xbb9x~osvjp^|K(-#nwLU#1oFatZphMX_?}397(XXUSidQ2%1OG2kqGjXivYFFw6T%vr8VppBd<tQQ|1e+~H9)ZVc|M9*(yv!44#=PI5zJCUM1o$VFNcT3Q_)t%2#i+*3#)G`s#h>aB=!B5A(#HCI&?mZ!^OIqcs0mTO#@(0i32mI`orBauRUuN!RMjoFoKy03EYV6=r`PjxpU_VCa#fzEoLT_(D7>U*b3>($C2ia#hkGXx5CG#Ne-OYpNBX*6jFk)7qE<|qr{fxT3ewuXk&+-+eNtuQ0Kbs5}=MsaP>Sl7*-5Kw&^(9BnglX?-+BneVJV`R{_6|X^@vy<aWeo;N}E9Jhjf!HRJMFFA<te4_3W8cGM%k)dQFip)m-h8@JU;d_LB27KdrfZxu8S0fFlD^jY7YN-C5`{ko=sjC86-ezn#=^(1z3X2V-;r^IAHa4r?sb6n~}7?MT7d^k{Jm3WpdmEBi!kYikfq@S;L!F#w6B2N4g3Sqzl#`o{5*+us57AB&O{;qY02A%jB42=WXP%pj*;igPzI30f!xcq&tc9_>$kV37#KJMo=tgJ4zDzF5|iHC@s#r2Bt<vA-&>RnSqtPHrx<IGx7Pt{t3kRj6?!UGiiwehv@oENy2dqUs@OxQaf><v%BQAEs95cD!Z9m`vZD0CD^WIb{=1Du6pPAFu>HqYPAhdtDAR?a_B#<4-&Dd>c87(5Yrj)YJ!9h4Qj35K93gNZd`1=Mg*M31%o)dpz>xFWSY;m7?>$UC|L&yg-YHJq@HPdXL_O$b&@5djhaXKY1|qD}R|4j+Fn!4o&Sd6@cahz+S7bY(-p4!}$>%9;Ipxf;B{&)HYsuF71_mjgK0unke&?!1d~CVTKeyGh9d$|y;Y^BCE@oKu8RkL#S4y^8#D8ftSa#u86Z+sj^tgGYZgrOD~SG=UC%>xKB*4sicigg-&5SlLM-=GCPI3`0}7%15H*DS_)vI%Oi^AxUV=t?@5Ev`AXn*6^K#Duy@(`b42+U3BcKVx+T(ljKnRjbLDm0BgeI7>AUWD7KcEUivI061jzn+a;MO3dGoh<zO#}QK@3_m#?qdeotaG+ZhlZwRh54Z#-ybfUKR5;kM#nChX&{;+7LwV``3D##qlqo{$<%Au##*l-x!w3I3RD^yY40+Yyb}h47n_(+WcA>jKJ3Tq0CTM)=o2SYAN@SSTX|5_ZMGTY;!03SI}zf<*tfV8m2@?DezAWtmBga1zELOADac+&P&ZYs*OroVas_#Kg4ALV|AXqp7+F)*4`Zic`1sN=^G9#X7Guuhb%7tyP$XO__27T^KNQO2h6h@8G{A*%u1Of>Cv<E)XPty7~~mne7}8q&k_uj^Ibxdsjx*YFsPV)20f!qqQq-S}X}eP*-GY<vASxkR+tGPS~s|w?XWBpRA@+CoL)$cx(X1{4X+h&qyg;oiWs>bJ&KGk7=5}#xP{h(Qerr2hs8_OK!c$dBJ~RC%?5;tC2nlH)7PuY=2g_DMy_FDmGGiK-S9eHWXl)T-DyKFf{*|&5{R{koi{H7+NZl!zHyqG6tT&?z6$LYTufldzH|OmpT|%JYV|St5=noqrKO9XdIhMBoWAZ5Z@I&)(~6CAiDe0jXK%Q-{ceQ_Le@a-Nt}$_y8HIcn35Jz)=Ku|Ja<wnUm!=R&mrOsEU!(MDwlh+rJc>bforNH&_8g)Kpx91GyKbP|ga1=t&=-XoaL@Cw3o62WyuITiXIR$Uk5I%Kw^QjEGVgAI^DpV0sD>VeUhS#nz19D*^Ktra4Zrz>B+9cdm9aj0v7%BQ(sg*XSkUg!pJhdf6k%Xj8au&#VLEBy1YrJU6mSJF$^`fQ%K8M&&^#BrubakGq4xjSc=@ql_v&O_i*GPsn?JFx=`GmR${SUaG~{8Bt+E-ZQ}*O2eXz_q4u={U_zEeXAf=gO1W(-g-jYvSOZ%##vp42u80yA!Yw>;?%b6d*K4GED}$;jI782H_%qR)|nO*iEw3#6kO(+MPSS;Ri8%And@BARZz3r)q<6_ENj8^3RoTh&6E^WlAlFtc$UWn=JTe=@n!`b=~hk3sjz1B@>fUNvLn<sT@WVjsZbkh^BigGp}wX({;#e9tivhSJ?~|<abBL)SyL$?$1PzI*7UvxH$+UZa~eESgn5}k*)B2-Un#wec;mVn&!S&)vO%|eA^(aU7{dn-+ZRi$4;)r$_zkIu^F9bW;jk(#gg2D^i{YC_HfFyHCdQt_zG@eDeDHgnoKsy|nYe1Wpr_iUiYPZA9FKKD=S)C?o+A+plc+XpJfqHd@4V|R7~8vxzOh+lx+MM`O0B7aXNGx>*DcGaHoZs~!A<kDk#G3>_~;Xm(00ta2VHC)j71?PB-w_&>#&uZroWx09LsWL`_Qz8*aJrPz91WP1@yL96oIz=^lx|$_|n~ybqwGxl9^B|`l{;+5-|ho;o-S(`zg#Sj*k#uwH#F$obt}(>;<Qf@l0+l;<br*4SGM)T}@K?zYNtpB^k!dn4XxKfQk$UNQnZ2L9saI+Y>Yybycob<!6&(Gqn)tCD0C?5&>#pR1GO`OH%0k|Hsv55X54%)k3)uLI!NVKobSB223U?rA&z&d!-ayslxq2+yKD<xd4^Tx(x;GvRU_1hBrp(N{3G|su>FwTe)8Ck+GAQs>Cf`ezkB=RPh(Rpf!!xq9@txc~ge0Nq0!qn2j-+Nb4VCIz#$(#TA!0k7<5)H;o1hWfU3`dWM8y*6>yvVq)6%6`hp|nnGfVHDrWXk7ur##A2y*16!-zGzjTdl`c|Z<|}m{G-^ttMpnIlB^r8AKmjo<h@b+60tNsG!~h5g2O1C-GROdtP$pPhkbpq}uOgdYbD}!CrO~;WrSVxt)D2OOL8wiDZ$==F-p&c|@bG|mkiY^6NDx-88zfLsY3S~HMbRA?77jF?BD2<AUB|D?Jo8Xpxe_VD!6Fyylw+xuDJ3dcb;|N7?35#y{{_!pmi>*c$f$C~y;4?Yrn5U>#I?A@8xo32<0Z<~;VNTvTJe^zok(caDyqwL(Alx~*z<Xv=52iL5t5|y_NHX5Z~0hrHeE&r8n5F%nnWcnEVta&k5_hnnc89~hQxW&)T|Dly8C!hv0I!X(O|stAQ3w&7dysIHL_}1$z1bBN>o>an)V-U`FF#!ay>)7e1~$3{RvAhdCZj{<<R9Qqa+=Z+rZ|i8I}LYik@h7y)5b!eTI~uMya@ImB-qs><&_sjE|(+%=W8NbC5IfXQGlteY&*ua&>uh$I+mg7JlqbE1D+O5SxOAEA&yba#W%VEG809e6rN1IeE8ArD9Hxt!cV}M3%)WI~~_+4k{|`=ot2)D}!fq*)@5b^mizI_Zza6+ft`_tg=#-xkPWdp*$XzvT|Q<=}E^64-hl?K*N9l0)|9M2w<T`jTXfN2MPrMgD~S^Fn|~b4jSa~tVR)w1{zQR3kn4T7BJv|GH$6)gb=asTAFsJ`7gR7$*{nMLycyQ>o%-5*58dI{8ZoH-B3yQLyk09KeqeqH0}oFlnkn}oN>YCr|OERX2?at@zF;sp%{ljdrp;`{_g0`WO|&R4$rNzG*_w_TOO^9cpAFf$4bk!bw-0lF6ND8#V)s3rS0;i^>n+<I+dhssdYc*u`_BjRD6$WCFpsxPaDswsC1%?@Tk<bthEwy006V001yr&OT+P?P*kIcA*em{zy}kQ8HSF7N+EF}GztR;KmZ6}0K_m2NC6yz3`H740|14BH~*ncKm24Xg6+U@B2>$;ZUY&DG{Bd5kZ9&uG1@vFC7`zHcAZJm_VL?&?0&$&*&sv3Y8JIn-t)Yi*b(zXl=J8K4VkL9CL3M>55JLjsRK>?W-};>=!qJ0<LjyUql#T^bRLBq&6Rr7`3*bSbfmCyYERtxo~HJ_mmk)uJ^hA$&qoG(jXt5>bfyE(-=B!zJKde3h0X^A!w-15`D`WHW(6=--1(EXR@_+xFq^^kEQK)F09+KMtIJ7Rs<Nr%Pd9ODr>9vC+riboQK?zYvU^?IBZz^l9@f)f;AvA^6;iJ(%6VTpA7X7H<u&FMdL!CBR~FL0L}5Og67<EH6|ZdcqcR6+Ja=&ul8Td&_}_fF=Dp?}(3v)l3<OHxsc;T>t$DI)Fsy1gy9Yo!X`<>I)ZaWHwgtCguVyRnMcdsD_kG&ES94p6(w{`kmN=gy>*~0iGa#zMg}aDJ!=uRbxMYqD!1`q~qtc>Q6u`-1v-Nxv=rtQtq**T9w&?uF3^^2(SL^Lhyemit4~VDH@$(D-4#^qxQb@B|;my_cn%%iGw-U>-c5j4sL^F83V#LB!B4?$TJFa9Z0av6uSNVqiMEy~9@$$4s<p01u=KNiN3J9hh{AB~)E~|1_(qyh@aA_XX!|!4-EXK7r*jaUkQg~X2&wi0}O}xVTlAW2F_Vx8yDLQiEL`QO%qCEbPY_SysMTVG0?y*}XLNf$PbTd$wQDi6g`&M#B$V%qa$RRbnPzaP=ZIV*{?>WDqfGBA*ehj6S65`$BS%sss%%{WZv)k3Wk@;TNVPl7EWd30rc=bc%hRah9v6+8YY%@93&&jui|5ZDoNw)mDKDmQ@54gT<?>+_vtKkWr?Oh^BI)Fs0t)?}zoa~<)oF_u%8l2fPZOUD$I5WB-oP6fLKZ|wL5~Cus)FO!VxN3Jf6*dTi)zj<_z7c<dNnLivD^<a0sy9|b_)3f?-neH;^$&Y<c%-n;e+Bg3V~M$l(rNe@01qE_+r5>J7T=Q6uFZ{KNUKc3!EA++jUIaHv95b@W_Kl@HChy}KS0IG<J}Njg54_&M6cPW*KKbpe_kg!EFWhOlTOb{Pi!!q@>gxUo#_iiZzJMGY#LTAGg4kI7hro@)$u{wU>+TZk4?rD(*&#Y=vhuP#AX@rP8s#vx6~ae3eD)HcZ=E2hBF_{2n`dB3!7HxAGfze@scF-l-dwd$bq0L_?0PvB=0zm)K$TjD=sxr033lJ7l+e~m4GbfsAcz(Z@n^Q@B%ZUI0%`G`SuHtbkobEj4nv3XQXsG{Za`uF+Kkw2CS`Fhy07tAp2{A2ySqK3l_qm;rOJ+x4d<-2&Kna(3Im9pmFDWCZtD>Y%wX{(8sEUD}v{>SRmQ;xUj;wV%dx}S>v2BMQT?|VpqXm$9JWtrK@E4!22;oZeSWg33uLpsPvA8LnVLw4jB5c=z$n%MT4`jlkiw19ZceuiJd>Kro)a8uP5bPouwWyU1}Tq3FBhEa!S_{_dEaufui4>4|~svKtu+eRRM22H8P9HhDIvAV|?$-bS;eGw};@QWDVu{uOPUx#W^$-!>`Au&T^&F24hb|;8YI3nMEKVQK4;6MX@Ao3*rp}FT3}w_T#$iv!7qIqOdBO_56^R@z%G0-dH4zU{kBh=YI2P<%nQWI}Icku{8eW%YWDxj+>$9&>^>|Fk)vPrj4_2u<xBTP4-Y}Y@jU|U*hxf+vs<JR!^J&8V}1Nv@a`<;#`-5^cm}dhxB)dD9;}1w8x>AKvApFOoe@7QlibcMp&l39@#Wm$|h`Vheis=-fahpY*Bn+Dz0#VMzrGB@QL2affs}%nX5)aVI{)b(DO)eepU#e<*-I4dbUeU!Pk|digYM!Q3xY@7JSu(;uafBV}KY}3i&pVbZ{#U6om~r?0jl9qP|KfL(M^-+0JBeswSW5TW&|m;Y#IRFa!lIl0L)mc2>so{Jo(7(TfckY*By=Oj_z$Dbt06wVH2*6qdsUFuNT9vdQp_s>%Clx%k2tuAf(`f$2{*0je;<AQ-89eXh1c9SMgkRnvTfblM{8H&_YK8Z!+*g|JN-&H>=_=}&X}(Sz6GP+ehqgAnjg-n)TE<)-Pnhn)2|5bv>skH$vg#1hJFWBhD<Ul<I1q{jXI&f|}bb<;5Yb~itl4reMv;&f=_(_~v`mr<e5?6NM6|0b(o@mRdUtc%d%3azl2F1j@(OhKRgEG>j=*n4Qx(=rGFn=g$v<+3FrjQ}@Bx#v=0k9W03c}|#&lh9$?kjAdk7v#_l$%4kmkewq;oJgYFYy6&*(o~&YZJo1x&QB`>PcFLllEN7Mk1i{}8QYb#4(icCWRo$N|7Xwi?OTH&SOUcCHg&RY!nV&aySf_P5>}2h^0Mg-+$K-vZT!X-i8Wxf_&x@4*VRvE!}I3Gt{qUi$*dP_Y~7{z7ke^xv&S-{T$j=kZ=ScJSQ(Xo%dbj)YjP4>DfXPqM!L&vMZIU|fwUt+b9;dnu9<v;X5pX)Vx4RmIg#x$p#8+@X5iaqn`0%c*ZTu$o8Q^Z$3+<5z~D$mKCRq_RB(}CR0y~_cm&m=t&%VhP!7p*D^m@Z#-Pi7EgywTCjqMCjQ&Sup=K_rB>3aiV}VDkoxKIMKDeYbEqobYJ?(z`aoOt^TIIUxdqUQ^5d=HcaTB@s+sK!8@<vw-yNUOU`QS)3IJAW4fnP^mWDD%2m0MaPbcZg7)lL~Z_CdLiVUY!mziFIfACNlhH&W8=(2{{F?7pB)gXrVd4%GO4+aFrPC>{Y?EJXBA?h7EqfYKrmrhd&nuSGd}UR%24Xkv?bWyE;tc9Cj>9rtkSjng50_U@ng^7U_0C2_^BX*=-|2YH>XP4ut2C8PElrsRJ8`7eBf0iralYp4m;=Rp|tD&(N^=}Qe&YRA4I2&s0M&b&qPb97R!G97hT<&#j&69XjJS~5prIn4*%KvFVbadbX(cBhk$>^48d%9&fa`GVr=J>?v5CNl-C;5(g|`DWksw@XK;l>@N5J26Wzm;&fhmBK24QKx;m8oaV`o_btpu3&yFPj35)?&L6@#ve*@qNfRHb6~HDhANz8Sl<H8grXgFBlBvIEkHymod*7@xl})1+B@vQ^6h1V)cC9gL;;$~QZxR>>P&Uc{jJS(8-FBpQWAB@!OsF_2Z!_l+dTY__IePs=e+L+aHL<gfwH<>xYGWsYQju2qje1VgFh-Nvvmu)fP27y5Ae6Xk=ir|=>vSMJ3CW*U08dbN<QMezhC8xSwAjWlY8|j9goS+;|doif$F44oy6zW55*is87k{#bpgO1P@on9yLLb+DblLD+Gl1kKSf!}qS(hBc`f#v;<yesAVNR(5P9b1?0kEqU+5UU<=;1evmR3tsXjs@CYIVsLluxq4;yW)r@LI~zB4v2NP;MX&|UMTccF1AjM3#N<F&{>_6w-mR?^C&jQ=PV6CTN;ST=1&K~50df@%`{rtffOmXH5Kd>4){P}A6p6w0~KXPnf#Gv*tJAu<oi?I(f%o?@l<1D9gKNI4qEu{gBL8o#>kx&pR<h!+2Z8RieL#F>uTUtCHvWjdjSn)FS_1g8Hd`%SGs)uSYxGDwwD&Q$U&$>2U)nH@gL`;5YFWsiT~HcH=$^^of*Zz`ylfWgMp6<a#Cr9r|DP{x!}^~|QH6X2~N6Al=_&GM@;o6P6(nCAYO&l@TexMf6GU%Gs9@Vbn#pZkx7(vNKglf(0@GlndWl7)ES`e|XDANlYa?SSxaU^<reM(-<>^KW5%b!`t&2I|h2&>w2w|C-Yz&tYm3e1fGwc#=wkuXEdq$6ntmzU4kTna**UdnhU4ay4D{Go$2drHT+pq}3r)0W955NrTWZ(xHuu<{o>YDohFpESRmzYMFRW!8cVEJyD>5g+18@ksZ)8ej7y>m0vt&VB;**a*BT<rpRaEQ}=c1i#o$(bhVv3*E>s|q@DJ3Q{8+n#Nu%!T8Q~Z8-{xI%hALIwa!2m6~g}X1DrD^3_lmZpcga5p@iOX^N|{~#J7WbVOo)xWFDMaV<!BSKaJ@?Ydv4m-8o20W(2d0q{_(F$y-Qbfzo%R9%XtY<J`mSJ2uskNZ5bVhJvtUhDUE<aUUNyK(IY2JR@h6gH&9s%qXB-_4(UAXbtfVr-P7zP)qf)uL;f>@s5J*y>Q2_F!7aZM|q7yNq+8umz}(fA;u+1`#RjQz$oNZmsdTV0$cm2)p6VpgrKHxbJpz}bfUY5V}zj18#T`k0tNn4v}<*fAMEc)Lta;CxsS}7<J)^s;Xy-dlSCYcylw;bQTW&(%P>sQWL8X(jqn8x*I@}cC2_}C;r)<CBB8HkSq!V^2JI$GCtv?pChn8($?<$T0Y#)B?lIXZf{lEUm!{ltRlDf*goYu9cA|lz1Vc1!;=y4!MsAd=tN#?41(-F>dHVHS6yKsq5>83E0h^t98$1QH!RtUXW!+RmmPHLfjSlE#sBHlni4I4(ZhU6f(EO_W9ScCJ^tmnsnp395tm<)w7oHbJpw!2~k2mT<jZMSfw`r)x1PQA4+Cs@4HaPcK5A(2y_llL%)H=sPTp!z2G6T>2+1NA)CoDxFbKKO*46&s0@QC14FKT4?nb{KILPJ`lB5^*6{j#`B@|ah&*s;Q%6aJ?%et<T!H@|dTnj#9Q3*$|Yu<luCGsEmc(Q{8^;#xmAg{1YqeN9?3rnK!yGIS5&r!X-!S9?<la0T<NtR<XZCc+(eOfQHjExu;h9vj-T2J;*=FL3-_ZX#j&iCY0>mgsk2bSe@Yg#DT)8H^PTziHvXf@`f;v_9K7THqWAu3$Z^Bd{@B?Ysv7E3iC3T8@kFu(gOA)<Q18{~juWW&4EYBx5yJ!h&9}Y;4r$x&>>LL=&|`a{e8%mYq>~jX3J(eB39lu1@W#@9KfaO|>tH^dcnU?k$_~91F0Hp20jkR4@a!+g2mEQJJ&Kqp#(fdmNakhWf{Z)1jSL>J*ilj44o4I#TS_zLbCFT`AjIKNA;KlVqJH%P=kkU!t5Ub*y;ozpuX10|1KIU%Z}mi*n(9_0(6_n`1GdjwpjI5Vf-~0XfOoEtb{mw*~2rmim)hgZtXVAuS?6LmBxBNd5&gnV?45RaTt4VGZx$H)KAh{QS;I8`fr_3)(Ig>VS}BnN<r9<x7r;@QaNkr6&iKZy9wMv;?&3XJ@}dfbLAVBeR8>%|~OgKY!^-$uM3e+cmCNb_WumvlPm(z%BJaU+nU+*CL?=SMeByt#Edg`M7hmpT+_#u?7tl_RNW{XPH(=G0tE{kb|0W^AnEgky&S%^-Op;O=uIxD50U!G^jQ~knjJ+b-_d1)REoyjfnL~U^$?y8}M#Cp=KS=ErLFi2jcI_@jThNIDlTExkvrp-1cSwKA>J<E#&%w<wc)y;77ao=KctO%ZE>2z7RZrKOIO$7orJ4Lj#<BKH?VJ2O9(mtUTs-4k|<#q>e9(6>8`r4GLAm4gFK7Yuyv)bG`Fx18ukV=&``w+pxJ@IprH}kDW=G$DZLmm_DBb_sD|IlaQo8MJdH(6mVTe^#MNqtLtIH(Io300=6IM64<!U%Ayan9#O>&Z;ECbRU_IbSTR~V>c?~z<Gs!U8~^;kIe{l+oS-hv$*cmhh|AzKG=NIbX3*ULL%S<K8F2-J3|lh{D|Tbkn{j*^g^UgapqztD$|<OcjPR`cK=}XF?F{gc#rg$rZsT}6n8g}2a74IDdf}dQr2>N<`{>u2xpQm-BSA^(Ty1f`3LU9?h|w5_o2Sayv+hN=7F93<OeebE?si!~m8HetRNO;{Wkk!VQL$R$dIz4Iqtm{y#hh28)PT%hh+nCbmXf;|StF}Mu!hn;^6A#14v4v)M~vsU-eM`4LGVO1Cn@?i30v?sE2K>)R+e*p$qSWseQ|Tv)<z!P;0w&v5(=@L`J9}}ij2Wpn@vQH`=CYSm`x)8LIcq6Yh$FU4-KnCb{^|5KLB0Z2w3@f*b2j&utOEr6(nJ-B_R*>;Z<`<!Zxa&3bSSL>Wd7qER84)|3autOs&pF0cawQa^IZnX}$4haXVZ}hgbiyPtC_=^rAk55NIY9lklU^9rdfY4_sLkCD>rCPXH6XHU_7@lOP4JeZJ-(HB{M!tjdZdPEq~ji7Cy)DD%fK6SlquoXZMeXv3_Y_x)@&M)``oP^<eP!n8fOU1VegAr?0mjuX=)7TpCKqy318?HYQTAmz0P?^UUz7wwaUcTJHpgWC99qsd-s(h55lfd(L4e$nsDbq_35jWH&8!QPv0`<+VAnM4S{RMR*!dEHwyu+#UTqUWuOj2P3b=I5%>2ivP^`k{;)ey4|L0HSj`CfSX??|#zj&n8+93^SnV5Ti%0sJHHm1&=pA8G4?inn6)>z0S#nW)I!YO4kAL-%Gr}DR}vb?~!8E8j0XU8j7klF1f|@S&+ukGErj*8gW&7ZN}AiEGr2!r#28(sZulbchRz-O3=sQzelg?+0`3evpGE{e2)WwK3NV^K(({dm#q-*w4$g(ttHp>DZYbzBS#vEY3?I7(Ceb%it<fp22E;iPlwq;>p7jSj)v6pRLEfyErhbwM@8VbtI-SoIl^L3BJDKi5?%Ux&0T%+cM3q1SLCohV9%;~Y{@{WY%9(Ogi)mi#v@e4S8e}58|^y3J9E&!StHmTto73oa8f3giKxE$%Iw-{73DLS5q}ks68I!LnIDDxoqz_0n}y}C6SyP`a*u==TH&lcTMeM^Sv%rZrkCdA`d;*zMU%}|%eV;gbI{^|pVqAhfQ1nyL6H+Jd9jm;Zrw>{-ZK6DlaVb9p<h(0a~3u6q6P(<4TxUKj%h&$PeOv3e%3?6WX@6k1Rii*FD-bJL=7)taRR9o_hUs?sFvgFQ%qe@SOUL9evUw`e;i<!U;3gO?mDzt{t_ppWQ~ngr7$!hQ(grFC5o>DP#FDRa04Rj#i@YQt0X53AdE$+#I**5ze;$Di7$D}@O!0-gDaF0*@-ooPH872oC(a?kzCVxifpr(fsmHcvQuktJ(#&IE43M+ZrufItgI!dzI569A*2oPXjiKxWtNqs!v>H3{ltH(lbMK$Jth0}vhAo0$zI<ylNa~NT+#zLLT4ZJMtX}h%&jRDCtJ*kgHtw;gaIr>Hn5Ma9lMQ^dFc$EhaZBCWVwxjC{lY?Z;&vcgb0X|Eon4|a%H<{IgUDQWNvk|-dt|TachbKVJfsVKG<knYVJrXp%s~Iosci4iod}um~7v<>m&Ts9Kx2txyiuzLn9IeG^84&-y$wO^qc694RB<1tB}(jr>72dC=~ih30GI9wfv(Dlr4N}u}9-#gvBmUbCFqVb`{OzP!&4;O?1E_SP%r7qk^ker9`2W5B*!oVLsZRud`gSgIIF|J4bG+S@8slER(=sf1=ITD9?Mmbzty-Mi2*BC<^~63huQtQBjI@*cp$cP)t?t=R3xysFIromium-UuNtpf|PFvWx27u#_Nt7Hbq?uXWD;2cXs`wC$8W=sa5F2LW0&av-FfO-Za_=XR2xfnlnP{7%&X)IYmtZ9FLD1Xzn?Q-Kx_`gCE2ebAU)*Bo=!nE}ecdV7S?goJ)O1k@Oxa|0PlIq8fg2Bo5bSoJ3m%f!Oa3FlgY|E>^UM*$O7^e@G1F0)x=5d24=0QWvC2Y=9}XvT1Z*(af43Q+@j{$-B*e#1p>={y#$1VJm~Wg%fzFN*<nh%6_o)rQHU<pdTHF710aew4@Ae@eoqUz&Q3sq_|pw#7-UzT+ulm@6V>=Y?=xc+(<r^SLXJ}34)b^)kg}w3fUd`&Y8u~n^~X=U%7Za(H-H*e$Soa$WJ1eLcjRW?7@+@JO?lKxZrHVhpaw^A^wUrRYD$6T9=tMC>iHoOPJXKmzfEz)sW9{J11K(Z?8;;pf$CvTy3NUxS~bQ;Ci9XmX@-yT?Y(=GL~~Rc;Am|`b9I>6fL!iV~(`%{|b5qD@D+Gxs5*47nh`Hn|T|bP0`QQMm_Z?TPE(>JZEs5KBTUv8p;ydS9gg)()RJCC|GrGIC6=xxwBBTML!5fFh{XRw$xHO!;x7*P$UaeUfwT|ToBPU&sX#so}y>)5hOcoac(Nmpm?7ihtJV=&iQb}Y*N$uk>nr{LGHpIetv30!1$g3mV^40#2D;^FF18QEbE*Oh>JeYLVl3Zgd!acau7M?uEW8j7U*4?=gRm@;rsbN2C-KqpaJZmcSlO>zEL>ciYQE;*dWXr9j^FljMceahfQoBr78U!SxRprpc?bVokkkzJ+IFoQ)K;wsrf(s%yxubD(C{`8T|c%MA23&jCi6Y1~3){7$-P^$vDlIC%8Lcq=)*#VNLeBVY*Y;ywn%zh4WWCROj9r-UM0C5`qvrBTwOI3_keowgJE*>A^f9vh~XY@#O+5i#juo;LOgTDGycMze*Me=tI{V8?X^gw#6jS;zoAg6_l3=@4swaJWy#XwZBSgSZa)D5L>8Xg(V)RSUZ)^jiuH67a{DDj>Gwhb)Z=J<A45IqhnLo2e<|U0F-?AA&F9|_K754L#lL@i*xGv&hqbjN_Ng{b*V?9MDz|U#)A4Pny4PYG{{OK!p3To$pCwsFPb9>q6$s8tTpf-wRqsyblZh~ue>9+?u2^udJBS-NcRUj!N2AH?9At82A5cqe%t^x3%b;B^Oi6k+mfEGR6I>QUU~~rFi^>Oh@mC!2-?YoJ<@S|e^o8Bfk2Rme)}d%K50Q}^BTK9Ye^kmpibN2g~0hc2Sgm@kDorV@TG;0ZF(F6QAMrL{?2aTx{34ZHCEhy2crcfNWnMeQD{B0oUUgxui`|4^aHt8Oy!HSeV{;z$lpw(TktT?%6*kXF$7#akeZ+0I0$;)^TcIL)G4UAWI=W*iz>lt^be7{yXb1v#wTvPXg5Kval~<jkSFo$Lzy-u18|G(NMF;=^J7R2hr>Zd8O8ndKbWLD+A!RfIiuP-dx5?vYa~@ky^XzL6z$&h(o1m#Gp<gkqgwN6^e!8IBq&tmJf5w<B9Zv#g}`Do^+?lnrU|E_IiQ*@c7N6=QZpg?gauYeVNB3GP8{up8^vn5d>QcDzY<II5?6VI?#2jGU#d&P`ri$?Xx9b}s1jCTVtMWQCF=|lLd+nw`p^>fs$G3(Jq~$Wr-X_?<RGm^DW=%u+~YJ4H^`trgxJ`i)^5Fr-639Ci^V+>GehYvl^RrS^@x<72g)L3EYsRH7h!#qv3*tQgT5iFds2l4Z_ajghgu~KifJ0~#14Lmp`xttjz=6&1lE3^3t{7oEh&UR>&=y*+e@iUT=TDyi&}8ktCU;x*Kg-1F@Qh05&c{GIcEqjlZRWh!1md*eQT=K+Atp}U-vl0sO1bkQ8TD*YGVhh%&>s(WcBhj?_l+^sMS!5PfI6=qb|lG)J+@6LziT7o*Qq;)DDZ-VDO!k7rb3QLhe173&!GCLD8*L>mo$@w)o=ZG*H<GnL00Al-d$eMp7`3Y(@d6Tb4apTd7K=r{De8*AH@Q2G=cELXrO<MX;6GCz*y_*ILcEeWgUS#{|ojHro3J2<b0Hguj;q=tvP{i@Vbsbaj{~bJhT?VCnoyjw<Z+&*t$aag5Ct`PF_y^k9fjf0?rDEt`W_>7`rDnty?1J_1e+EzHR8-Gte+MlrR}1906wQ&%f&{p(K_$wl$YKFnCm-mgSah9TWvaj7DOaP@mpAlDaqq2+Pa9s=!PukP!Z`z4NC`sgt04qv1h+9VbMLM)sPQdC!GVuCbOSz?DP#tU@4hegIy!V*R@kVU;lyQ(?*Wrd^`YbsKnoFiP#e<BD6v(JJ}_+{{|P2MyGx4J>w`;f$}z$oMHG}!lsYCjdFtw6v0k(9d<I0Z-A)vOG|b-=6YB=MFu=0VhvYxm0H>3S#tRIzc7HWUK<%9D%CCz)-V1Ci&V<OQzJ5qKvou$1;=ZB%KujiC#ZgHw9OkY^i<;va?dkoBWQV;IZ_8ypLAHK<}v16+p>g!pn*`**Xm9{V9u_|m=IJTo0b)qHY#!te{sVP`&IuK>b#%!-u$t(XjNLShLAq%y#`LvvPWCimOvRvs@2gYIy)ymLZ8aTT(>qyWCLCAi+-oUVn)&KyMkOifVwd>QAap^$YCUAfz}&C8o~LzCP146ZcK2mk;8",557485),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",47618},{"Guards",16821},{"Convoy",11461},{"Atlas",25206},{"Heist",44655},{"Showroom",20155},{"Yard",14136},{"Market",33938},{"Gang",35085},{"Perks",14500},{"Aurora",9288},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",24388},{"Region",57655},{"Dynamics",27658},{"Geometry",149141},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",99767},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",89382},{"Mix",24138},{"Display",29408},{"Force",31563},{"Cops",25333},{"Teller",19676},{"Life",49895},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",114361},{"Radio",14955},{"Guns",39183},{"Boom",14919},{"Lamps",6068},{"Roll",6068},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",92446},{"Skies",13849},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10349},{"CabinData",56666},{"Cabin",43780},{"Chase",50296},{"Rivals",3109},{"Career",67473},{"Phone",67502},{"Rise",10341},{"Works",39053},{"Auction",20758},{"RoomsData",44333},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
touch=y.touch==true,h=num("h"),car=type(y.car)=="string"and y.car:sub(1,20)or "",foot=y.foot==true,n=#Players:GetPlayers()})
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
G.autoBudget={}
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
local R=module("Region")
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
elseif key=="tune"then G.tune=not G.tune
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
versionTag.Text="NYD R92"versionTag.Parent=hud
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
if G.yard then G.safe("yard",G.yard.frame,os.clock(),camera.CFrame.Position)end
if G.convoy then G.safe("convoy",G.convoy.tick,math.min(delta,.12),walker,garage or trial.active or G.story and G.story.on)end
if walker.x>R.origin+2750 or G.airport.active then G.safe("airport",G.airport.tick,walker,math.min(delta,.12))if G.liberty then G.safe("airport gates",G.liberty.tick,walker.x-R.origin,walker.z,math.min(delta,.1))end end
if G.ride and not G.rideDone then G.safe("ride",G.ride.tick,math.min(delta,.1))end G.rideDone=false
G.safe("street",streetTick,math.min(delta,.06))
hullTick(street.on and not garage and not G.limbo)
if street.on then
G.autoQualityStep(G.autoBudget,G.quality,false,delta)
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
light.rainTick(camera,G.limbo and player:GetAttribute("InParking")or player:GetAttribute("InApartment")and player:GetAttribute("InApartment")~="beach")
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
light.rainTick(camera,garage and G.studio or adaptation>.36)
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
local cam=CAM()
pcall(function()
channel:FireServer("perf",{fps=math.floor(n/sum+.5),low=math.floor(1/math.max(slow,1e-3)+.5),mem=math.floor(mem),
q=G.quality,touch=input.TouchEnabled,h=cam and math.floor(cam.ViewportSize.Y)or 0,car=spec and spec.asset or "",
foot=player:GetAttribute("OnFoot")==true})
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
guard("homes92",function() 
local V=Vector3.new local X=R.origin local pr=H.profile[me]local Rooms=module("Rooms")local E=H.estate or H.atelier.estate local S=H.atelier.aurora local t0=os.clock()
while not(workspace:FindFirstChild("NYDHall_house")and G.estate)and os.clock()-t0<60 do wait_(.5)end wait_(1)
local ids={"brick","kyoto","duplex","cedar","manor"}local function flat(id)return R.flatBy[({brick="lot72",kyoto="lot58",duplex="lot31"})[id]or id]end
local function solidIn(cf,size,skip)local n=0 local first for _,p in ipairs(workspace:GetPartBoundsInBox(cf,size))do if p.CanCollide and not p:IsDescendantOf(player.Character)and not p:IsA("Seat")then n+=1 first=first or p:GetFullName()end end return n,first end
for _,id in ipairs(ids)do local f=flat(id)assert(f and f.id==id,"no home "..id)
local model=workspace:FindFirstChild("NYDApartment_"..id)local room=model and model:FindFirstChild("Room_"..f.room)assert(room,"not built "..id)
local ch=player.Character player:SetAttribute("OnFoot",true)me:SetAttribute("Wanted",0)player:SetAttribute("Wanted",0)G.limbo=false
local at=Rooms.mark(f.room,f.base,"in")local hits,what=solidIn(CFrame.new(at.Position),V(2.6,4.6,2.6))assert(hits==0,id..": he arrives inside of "..tostring(what))local hits2,what2=solidIn(CFrame.new(Rooms.mark(f.room,f.base,"bylift").Position),V(2.6,4.6,2.6))assert(hits2==0,id..": from the lift into "..tostring(what2))
player:SetAttribute("InApartment",id)player:SetAttribute("InParking",false)ch:PivotTo(CFrame.new(at.Position))live_(1.6)local t1=os.clock()while(room:GetAttribute("Baked")or 0)==0 and os.clock()-t1<60 do wait_(.5)end
local rp=RaycastParams.new()rp.FilterDescendantsInstances={ch}local floor_=workspace:Raycast(ch.HumanoidRootPart.Position,V(0,-8,0),rp)local seats=0 for _,p in ipairs(model:GetDescendants())do if p:IsA("Seat")then seats+=1 end end
local L=game:GetService("Lighting")report("HOMES92",id,"baked",room:GetAttribute("Baked"),"stands",ch.HumanoidRootPart.Position.Y-f.base.Position.Y,"floor",floor_ and floor_.Instance.Name,"seats",seats,"roof",model:FindFirstChild("ProximityPrompt",true)~=nil,"ambient",math.floor(L.Ambient.R*255+.5),math.floor(L.OutdoorAmbient.R*255+.5),"hour",string.format("%.1f",L.ClockTime))assert((room:GetAttribute("Baked")or 0)>=4 and floor_ and seats>=4)assert(L.Ambient.R>.8,"the room is lit like the street")
local free=0 for _,x in ipairs({-14,-6,0,6,14})do local a=(f.base*CFrame.new(at.Position.X*0+x,2.4,-9)).Position local n=solidIn(CFrame.new(a),V(2,3,2))if n==0 then free+=1 end end report("HOMES92",id,"free places by the window",free,"of 5")assert(free>=2)
player:SetAttribute("InApartment",false)live_(.3)assert(L.Ambient.R<.8 or not(player:GetAttribute("InApartment")),"the light of the room stays outside")
local out=(f.door*CFrame.new(0,3.6,-7))ch:PivotTo(out)for _=1,20 do frames(3)task.wait(.05)end local n3,w3=solidIn(out,V(2.6,4.6,2.6))assert(n3==0,id..": outside he stands in "..tostring(w3))
if f.villa then 
local yard=workspace:FindFirstChild("NYDPortal_"..id)assert(yard and yard:FindFirstChild("Room_"..f.outer),"no house")local t2=os.clock()while(yard["Room_"..f.outer]:GetAttribute("Baked")or 0)==0 and os.clock()-t2<40 do wait_(.5)end live_(1.5)
local p,yaw=module("Estate").curb(R,f.gate)player:SetAttribute("OnFoot",false)player:SetAttribute("NoCar",false)index=1 spawn()place({x=p.X,y=0,z=p.Z,yaw=yaw})v.speed=0 v.cool=0 flow.enabled=false frames(6)local s0=v.serial down={}down[Enum.KeyCode.W]=true local x0,z0=v.x,v.z local far=0 for i=1,150 do frames(1,1/30)far=math.sqrt((v.x-x0)^2+(v.z-z0)^2)if far>85 then break end end down={}flow.enabled=true
report("HOMES92",id,"drives out",math.floor(far),"studs, blows",v.serial-s0,"baked outside",yard["Room_"..f.outer]:GetAttribute("Baked"))assert(far>60 and v.serial==s0,"the way out is blocked")
place({x=(f.base*CFrame.new(0,0,60)).Position.X-12,y=0,z=(f.base*CFrame.new(0,0,60)).Position.Z,yaw=math.atan2(-f.base.ZVector.X,f.base.ZVector.Z)})player:SetAttribute("OnFoot",true)live_(.3)
end end
local P=module("Perks")assert(P.byId.duplex and P.byId.duplex.flat=="duplex")local tt=os.clock()while not H.atelier.perks.has(me,"duplex")and os.clock()-tt<20 do pr.boss=true H.atelier.perks.check(me)wait_(.5)end assert(pr.owned.duplex,"the owner does not have it")for _,f in ipairs(module("Rise").ladder(R))do assert(f.id~="duplex","on the ladder")end
assert(S,"no restaurant")local d=R.aurora local ch=player.Character local function at_(cf)ch:PivotTo(cf)for _=1,10 do frames(2)task.wait(.05)end end local door=S.model:FindFirstChild("AuroraDoor")assert(door)report("HOMES92 aurora seats",S.seats)assert(S.seats>=40)
player:SetAttribute("InStore",false)player:SetAttribute("OnFoot",true)at_(door.CFrame*CFrame.new(0,0,4))me:SetAttribute("Wanted",2)player:SetAttribute("Wanted",2)assert(not S.enter(me),"with stars into a restaurant")me:SetAttribute("Wanted",0)player:SetAttribute("Wanted",0)
assert(S.enter(me))live_(1.6)assert(S.here(me)and ch.HumanoidRootPart.Position.Y>170)local room=S.model:FindFirstChild("Room_room_aurora")or G.aurora.room local t3=os.clock()while(room:GetAttribute("Baked")or 0)==0 and os.clock()-t3<60 do wait_(.5)end report("HOMES92 aurora baked",room:GetAttribute("Baked"),"ambient",math.floor(game:GetService("Lighting").Ambient.R*255+.5),"jazz",game:GetService("SoundService"):FindFirstChild("AuroraJazz")~=nil)assert(room.Parent and game:GetService("Lighting").Ambient.R>.8)
local c0=pr.cash pr.cash=5000 local bar=Rooms.mark(d.room,d.base,"bar").Position at_(CFrame.new(bar+V(0,0,-6)))local h=ch:FindFirstChildOfClass("Humanoid")h.Health=40 assert(S.dine(me)==true and pr.cash==5000-module("Aurora").DINNER and h.Health==h.MaxHealth)assert(S.dine(me)=="full"and pr.cash==5000-150)h.Health=50 S.tick()S.tick()assert(h.Health>51,"wounds do not heal")assert(S.treat(me)=="alone")
S.leave(me)live_(.8)assert(not S.here(me)and ch.HumanoidRootPart.Position.Y<12 and not game:GetService("SoundService"):FindFirstChild("AuroraJazz"))local n4,w4=solidIn(CFrame.new(ch.HumanoidRootPart.Position),V(2.4,4.4,2.4))report("HOMES92 aurora out at",ch.HumanoidRootPart.Position.Y,w4)pr.cash=c0
local shot,pics=shooter()VIEW=Vector2.new(844,390)assert(G.perks.open("duplex"))live_(1)shot("phone_duplex")G.perks.close()_G.DUMP=table.concat(pics,"\n")player:SetAttribute("OnFoot",false)report("HOMES92 PASS")
end)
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
