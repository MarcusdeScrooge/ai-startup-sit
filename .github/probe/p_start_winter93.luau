local PART={start=true,winter93=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#BpnT0A0MxYts?$|kRIrYQxDEWEe-*n^`bPcCCL}gHtW*SD+Rlr~;Rp2O!p$c)#RIC?B%>wJv#+>BNwj(qRrMvLxVV%;0spz&!iI=Mc6WC+h2C0h!t|%~r`nwk2WbVJ1)~KZY{DRm!7$pSIg^wU;<D9VOlulywhYF#Z|i5+TbW@MMcg7gq9lO}<Z7{OF@AmLycSoC-{#M<>u(694tU@K6A2}d_&`YmB$Or)N+Tu<lsYJ(L@kxUgqbu<854%7W4bVHP_^34t60S|gC!c@3D0AUmf5s*R?T9oYt^^bjLp=HzFM^z4I}T&w#(z|wQ$Du(wCaCmh_NWJMp!cM73*^vdXPgv`Z&_tj%h#*BE0-mWTC0f*${&>a@q1r940Z%OGIjgAogOLCyAxFaimUwbyxCdoScA$~0qb=U@H$vNWSuRHJkjwYct)9@2Yp{;Xj%YmBvAHA{9gO*Ndg)~Lo=+j~FDwqm=HHV>p)g!RoRre$oki)CLiI<bncee20zY1JBA{gd3h?yJ+<S*zGLcfQ=JuM;h{Z1wCd+xd8dbKN2eg%L_5NEpBa4lGb2QNlnegpvoPsf3aRN)<4nM17``vb0th_@GomX+$Xl115tBqag!B$At|l%PMwXq_z1n+bcw6(F++uPmS+=Z01@ml14Ey_76Y4uUQrEE!rcG_?U*#S+C8u+I+L76lN)nQWoNaog(Hev*6D%CB(H_oAT$Y)~xf@Hq#bUt8u2&R*N;JGv~ipV;a`5tm5o*RxQpK)1>86YAwy2$2$(zne^6DEL%&_f!9+VEZ_yxG+i)YGBQ&KhXw{C0|WKgW0>C2Bl&8nU}pXdYgX#{_czrh<Rz-;-k82M*S#evXFBt}EJX;{h5SBtFYUgqQrBx#Rhwy;PTD13G8k80FXAkb^i-mTg0E~lOfrq)*`h7t{=L4=HQcLn{(I|RTp!c2cI_r*itW{(Wmu+_@XgmPqqlWHu`-1gxTguX$@5GGYph+YEf~(1i{+wSM6~34&-Ogt5lN;_$j3RZ%fPd_kK*E{q4o}q-4`M?*H&qy#@ecCtav&j*Nwd9w~BwASF$(BZ@N+3JPw_)_s_=6VDH@gDB|N6(n)U{d4`#xn#k=#w(&Qjt_gjeG_r*p-+014GLcW;^3pTmyq*css6s9ha&fZ3sqWE6{I-yTi{8fBolU57d|N0SH^;-?*?bkwX77y&&PjpDV4${!364~?5x<Nr!RI8d^Ewr7A>ZrFQu`u`X~v?Ek8}=7`|RSY@toMi>HS*l;#svyuV%5mRl}<1Z5d?q^W*usVofc6s$FU`rqzyg57gJU^=Zxab*(vPTBfzGH`5y5i=`%g))Z0aOw%-1lFWD3$8RUS6nx)$-6l&aNhOBe26ofeO`Pk*2l4UFI8n`F3(+=Ftl51bnmApZmK<@EYSkEmL|R!WoXt~=xa!-+jXte7C^ApVh_gnYtF<|s(Ix4%IFa>rAzj#~Mm26i+}4RqjXk3GX?F3`oY^gs6t{H^>M8d2Ev?#qy)rv}_8+2B`}q2fLg}p*%^D6db#AIpcUN_IX?cqKLOrxVO<|v^iR8Y{^W1lS<VinzQKi{DQI6e*zeeTRaBfy6+{b0-b+!{y-<&l?rwV)bI2DEkjZY6bUbo0jr3neA4xF8F`|J+9m|~d<u4L_2Fih8+xnM3DzF=fB+Rf~(BKj4K1*0({y1Cv*UKBSk<UP*EP4}PeJ$&psBi`19eB3h3Pw2z!3?lbJzRC^zxZxdsgnu*4ST@IZc#D)2RdHU|v4lM{cAJNa@#EpfVOD!IhFsHOC?VOE$=f#Fn@nUiNs)WH$k#o_!X-lk<1ZRAFy2Cj2FGK-P{C+qWWIyO##;dKoX)|~_&n@FARhh*cHu^R{@FsRuXp3-3vs3|42?VtEoeXq2$XoQcTl|aQ(JSTI@gN9V0b#sQ@w9Q5LM%vk!NErWMGu6ph5~FD5)^L2vRVqkirV{03|pWfz4BA8Bc4qOlJ(k7Sqsx!?Hm`NT=bO{;gmIBv@etDOiC4O0=NF0uD+{kAji|O0b}Wf)togwd-}oHq$1}uFbU8JZY$8U@~ys=i55|`4TFH1E`?X0tJ+CfB{OVP;x<Oia-e!Oe|1ANdzSoN+p=)0ZJI4L<c2OC`~JrCKQxbD5ao8f>H-1DlmC0_007e@y=Ms*INvA+!l6W$bO5r=JR&r;&&nVl$|_m(9o!G;NIAc9tewl*pW;=^Z)bzyYiOr0CtP4<fQVcAoc?UxgQpg`T=&}#imT8)GT@{%0*XYe03GowBm}x$B?EA$FcGxPkFp;g!*dkty;UQ78sB+J+IUnc4_S*o0QOn>55^OMQD>`hCjpC%g~i!Yq2{m#@1Sz(&bELXrc24Rut3P|G%X4hTT?6Y0Y2R4J@opFU=S9;_HcBwsT)(%wC8_Zcj*4<Ud@ZDI!PiMK+pg(!;T$6FZTwrjS)F#g?JU^1+!%EN5LY3#B^IHdactjBl1*n`x#!R&D--IvLjbKa4(>YcVK>>W#%N%@>SJgUK+MmM;&ntu;TP{(akPN^{n#R<*_U2F}mdr#9rCje`@;={#@ycxN+;9h|`ZA$~@lvq3phaojei#ul+T-X7U-zR>0#*g5ER<I`{RA{)v6Y?0#}I&V`cb_1F5tn~4vH%r+<*WNUmX{}hj_P)ldy+W1FSZ4ZKotHK#R)`X!;E64X>lJ!hiM9_HskI2vYA41W;)t>uRfv;+LSFBH*-81j35T;m1H<g*q$nsVxNZ|^!i*U{*t_>!_Z=77B-gR<`JID{^b8&^gi*0Ux(^=84Hv&|ZsRs~jY*Lnio80pSCwUZ8;}oiGkGW*&r$*IEduO_JOfo##Ec41%4*w)`~rRn=Q*7I;>M(~Q$Cf!XlxD-L1;SMn~)MmE{c^)hlVkesgT<S2XY?rjgecZ*c=|B<YKj@)`Gal4)kog<?W?nv1~EqI|jJ##CaX#vsswq*E6zyt@wuhbQcYt!oa~b6zknxL|X=mit<+6L_C`fgJW_T-u4N*2C(nU44HHx3w*P2!q7&Dh>Kazx<!$HA;#V`rZ;&Kd<sLC|5XQ4$i0zea&Qo<+}q5n=iE9Qqlj5}bWlFb4O%9nkcSAs!D<Y*i6iT__TpT1j<Jh$94bIC@Kih8HX8(k36E7jwntuVk*i6&SWCrd3<D!yo2iz|1>=&9Ul-ZJ?jy2!I%BtmBbyM8X<i3I9`f;x#+-WUjvzLjNVlO#ws<|x^$eSi!`U9ov*s*w@6A@~YGSp`S?kPVjb&P`OUV<RrLCS?Xx*B3sA+d%)mE(KOLf**(^hMmVV!+n>x9H8Uu9uSIhC9iutx7i%CLn630n&(ni!6Xg->?IFQeMkSku?qS~Ur0YOlSzezqE4iK~gXmy9+^SgzZeVD~E+S(D<E=oZ1x=4JI>TCw%M)pXWhwbeAMT5DFbREjM|ueIpC7sXf0cKrB<i)<XUO2xn!*kX5I$kEt&TL?5QRJ$WNukjYDkMl5O=B#4(>WlAdJ29=8rd2M~6hbKjBa|qcbG;Lr*24DEI$N79t{29a)*G^cRO?QJ_>d(SHghpZs=uG-4Y5a$Ye*~^%NC4X*;jil_`!%02P&nodVL3K8n%|^6Dm+AP!geoTr0E@CS2gs5f~UjaYaVI0-#W$2mys#|7vebs=oTZhA&M?I={}D%#!7-V!>ESb=5LEk>x8-TI+?Z8o*U!STGigMMSGsGdsC(>zZs`Fw4alI%6lYf2r-PlyvhJV_<Z2bXZ+SN)Hc@PT0LX-_!Y!`mXaOeDfz6IhXvI;~cD?ZsZ)vWr?iwD>g|q@cOxC5Z~aU$SINI<_81^q!33QhB$_Mn+{`=g3?kW9{|Ne=xV9Pd3UhR>q@atHe$!U#tUiawBPDUnI8(}d7%!-*n8M14&i3mHq#7Enoiix$<~cIT;qb+4en_|{nB^eVDEi~!l(P|K=D7JkA+Z)*KL_rYF4qXq3yMw?_j_cY~1+9q*m&eTz-C5am7%QePP1}3>zLD|A8YiWuDd8Z6kGaTxEmPfuV}UI^Rk0T(x>EJS)axHRhhiUIcT4NkCUc00AZPV=d(C$jAsqfecV1(}?6DkMm_vyhF}G)P+nEtGCkn_4P|k+xB9yXgjmN^I}Y9Q+rzTi+YE0bzWPFrgLqYty<UXYgK>A?2?c1m01s}I@q^1o4UTOS!UU8P@|Z|Gf!DY%X_y;Up{`e?sCyrYdO=)T2+<Sx>Ri`E))=jD;Hm~`E?^o(+Qi0gmhA4K81i1C1`*Os1zQsLJKg3fmUe7>ib!q7quBimg~eAn^`=$5JWd*Xt2TAAZpYqV&@J+mkhdP#4l{9%y1Gzmg$Ygjmcpo>LG~M5%+uuP5<pdj9@m$eGx}oM`Y(e8wY_vAke3eW5?JX5C{YU^$ur4Wx(Z#+8gBmece(ay-^HlC?0~4pE;AKJ{>fPTS$TlApl`2@%S+7<X#<f$`hk-*6zZumBM{R*YQ*oY{@O$&^apJRvrgMu2Hh-Ox{L>nIjIb%S<qo;%6JhZ8O?5HW*4z38k^YJ^!hE8I)&|qd0w@_nOzdvI8l$nwT7VJ4lbq&|rcOdeY@_eV8FAl=P}#YcsyA7ilD#oTnzb_eI^-$i3z{9DQLyqM7yK0$(32MA=#wqwKO6m5{cGWNR>;7L#*Hi+LrDDo*$v_#Zj3lu*sfO6+_5(cT{tDRO|H1{E7ngbh@{10qZhcrXGA7@+fWAvbL=NZ1<9{vx(TXY@9nLGPii`RW_-h@%JbgAxcKknmtby*NJ>BM+IQPshxSq$WUt4yG9b5+x9nLZE@kgc1czC`}@ayl(?Ip(c9*@*y?tM<LDFLr&ry!i|3&hLNZFd}iFljazislFED=I2(EoEu#dHbz+==Kp+l+=yx1Ro$!I5PM9P>acaWg1H>qH9=MH&TjI%87Rcr{zRpxp6qNz^!9Tq-H#|CigJAG6c{J36^kH7TgLVhE2#~Bm-w1NpbHn=Z{}jICID$O&+vX{8qXL|CaZ(l3oLq;&M+wJ~>}p{#w)Mi<y_c>JVy~pzHh*)!bw>JEa?bf+e?IMwt5&r|z_BxDXMZETvpai+-~<AGaC!)aU`4VwsF9ZmKMgk2$Tdhx1oPn<BmX#vAqQV$ZuW=Q*jP!el`Z6GgsU}j6kBJde6|INB$}G7+T-SNG{5~PgnN=idN~@s6p6l%`$GW$WKM7s9|E|zi7Ein+9s+Es28iwW>aFtZ9II6b1kRNi2!gD0T3ssYL09puG<#VxAzy?5*&@)kKNaCI_{f38|3rx;W9=Vt?CWb`6bn|x{Wf^4qGFm!U3b9^}b-iT&DY36ymO}_I0*nA9-r_R%aQ>_I#WRw~*H;uDM>4jcc?@Z5?r@zhYqre)yM^Xie{Zdp&U!b~ay<F(ujdVvoi!O>uVZ*F`SW`4XJj49hewhI$9g*p8g;alU4?{-yRYi!YKrij?NMEo5LUm1-*$4O=oyGng!cFB!!YS1$MU4Hq$0)7nJ>SXQwX4w!H&_`<;iECvCCWvoTWGNnjlp!5M&YY80C%!Q&r355_!GOOL3X&AG&YK*JZ8fIy&H(#w{*kannYSr~#tg);!5~>8HQv@Xjs8BLN2>~TOF!}#{R;ePoxwKhd*XL=sdv~_i=HKT1t#x1CTDv{G=ARlXTSEb$0;KtkvOs==4>5$};+zx!sNaD4Iw84<imEgrF{DCPJggYI+#se3oM2xqu8ABsh^ot}&TVmVdz$9nB1TY|ofMg;B~FlF0tZSIBupHI;z>+&aKZ^AI2RPn5<{Dwk@PL-9XD%-9hY+lJnvOi9d>S^Wlla9wzJyO;%P5JC}H{wDW8g#95r22Cx>E>5W)z0^AL_-$k*m`QwLtM123#r*JXFUz--3u6erTdcfPYPNijwJ-MQc+oQ0jh7uVQ(bs5EQ+mMjDr0+oq`GSNCgunyS2_EcmazY>fOi3}`WkM(sPACBd4wR<XfCmx)p-)0Wz8ymK4u_}2Px#49%P1GdHp?)kfuaAnd)3ERTPp8FZMGQ04o+ERs7wnW_Q=PHUByY8$z&A&Nh1*v5C{bNzB|d5q|t+n6}(;+AMxD5LXk4$9L~urI~#BNN=Sacl%H<z5UfD#f(T$hi4%k!1cDT}K`N{FwjMIOv;g|uOFp0PT~5#z!F3?e$ZmkIXiAU>aPx0okYKg>Mq+683hW`rFVojM-Z-VKLU4Pd7g+?rT-&>BfEsuhbyO}1a+#j0vMO;CYD^y6vlu#Fa(mR_z;%8lbcfzkDss`ZH}_#m_KzFMmR43=WaD0Db3c*Qnlz<zUlVRypWe-$VcdHH+8}+pHps_)d<}hoUemi>GtAz7TL{O<=y;kbq3`N=TPMfudLb>YDC8wODoeq~kk>^`MQZcu9xEce>+qiMQxTf%yp<)zYP5;-g4azZ@)PPfp5bK$gKg#n7&JI63P|AqB`#Ct1S}}Q#^ix|X{{AU(sC^cTy3snXa)3s^gfk>1YSUWmOZAnUUlF3S`*4RyVqkGc1wpTv&4@z?OJ_``uucr8jaRy`WUL%snKXO7+)X9aT>>Q{5l7Jo*Fash24@tcjr{{w+`rywij&=zSMGN!Cqdf9zP7#;f9g(uzw*L8{dYJQ=2a2VPDuDINuTf-$Drdy1yVPZJpD8mM<@kh0#g5?7TMK*?3wqR|?%0`>E9U(k`lPVTBv~gft#gzLaf=tiJfFYs-;EHHD;H=qrD|EUw)#>aaCRhRupHY0Wmp4YD{7qHy+4KvL$J$?BhDDIyZ*dJ=~s;!rl|rMO9)7j68KBD?cLnIcIfGT9%Esy%v<I4Kn<;<cj4tFrp0+iKGSoE~2MPX+SPgLd&A9v+xwAwgSe3)c{q#|Mz}zQGW-BF3%r^^oU0-gz)Ifj}M|uxSxeG_W4rpm0w)50b|m`Hn5E(5fiahKJ5k@lEv-d8B^fLHh6#FDddislVtsn-?vtiw=_aq8~@j*~I@UrSl43qc0E-;^~hSk!z*}YFk`*;=C+8OyNsQ^kC_mYL69Xdhh^t9`W;`KHP?eNm)1>UW4oUw|zeQH|0KLb<r6@-f=ol6vOdC#s(KR4DQ2qHeqFMaev;^w@&xEiEG$AXnIwP&3iE!k93WPsae$~$=;xL^6$d+C7EP{T?QH?n<HZ*B&Gbiyfdp8lb+gwV@eJ9R&#2qJ$Bwi*J)ujIxXz16SW#guG$_7%@)NK17`@Fvz?c|AxqS3l&o4(f2D9+MWJMRTJ}y^DWt9Q@>F$BCKV_`BC<o>6JhDR@K8&smg3nHDY1G<J1Iuay4X_{(y_9Hl-+fey*V3jleq#zj-g^3VQea(t$rKyZINoL@zt_=v8UMQt5IDsYHdcfTQ~nk5z0djF7jne5fKrQjq@OW({&L|-^bTdUQ_ClJ2djc+#2Ug(y!aMa$dA*OKMNm$$dF)0i439lv3=KJ?qQ>000001mi#$Bp{Uv#ZviT*xU!yWsK4Y&ZLuA5`-a^G6p$g$iTn=00e*l06;f{oDP-I3Q*lTbVVw|wtB3g)L2m|{yUBL5C3F|ovt5YJnj>^&wX7)(O)uJ1merWunGmVv~&{v0JqDQJ4jpBvB%x@6{k*>W8JT+YwnO~4P*3HBHg~<<4d%5KF?V!8!nnH+YT`HZGlVSxaUv}A0tlq5gu2*i%RfAGxaU%3e4dv0^{Ke@qC0^{EWr%d@)x>s~(E}G#F|5uzVtbL@|@pegt#)%hzPRk~z%$s%**fy?|A{mX}f;__xN$+*M)Rn95Q@X?Z}B7N@-qF2si3lLMjwM66=f9cWS$0iYNT{5DQPlb-)rE?V0Ur+z;_nHjIs5M{3i;`4h;8y(a~p`VWKt+xRwo7?dmy!GFN@H-J7<PJ!;DhTuXGVYe6hb%^@13lhxub+&>e0i3vT`TP%eOhglS-?xejm$4Z47?36<;ogz2}zE_4Yvu)J)v}G6_Qlh(d|w`3+%}<2s+wu1K|ye)w})2w%j`y`6fu&hfYtsEcstsQt4s#acl>3vaYUr+zc7=3lOOv7MaJkoHjqB<HDQaP<P$Aeb=MZRILL;5Kz$85d#u7a_+N7eHuf50CWY^@=?s)ZMZ0+i&uZ|Gd<Z2y!>FSz<RKNp_eD9&+ylU6+a%n;h@y37fGh~`<PjLZw|ySL-k*W*!RsaPu0#NjrTz%>dkdE`#g^JYUVv{a%I%+CpcHz%G4VAxL`Mz8gO$9(U(hqn9c#31+<MP8+fw_YA3wZj#d=pS_UQ4Ip+bDwLSIpucajW%-(MH8}UAq%e<M;I1eyx?}dS*E{vh`xb=Z-aOcZ&sq5UPuy3E62(m4<D6f#e`4EX*HS}|Q<gY}X7=bbK-xBOMSo3gRYw~(iNqQkauIarGr1-g8M2>UKI!G&Ip(dQ3ZUsPEl`c%+R3OgxFLb3m8|TtUCgar(DAt%up%j6NVZSi%7%w9*+7#Te>gCGOJV$C81ZUHKgZ9HBIf3nfh?t`1wB7|nP1Q+wc$A>z^wy3KYD~D|+;l$;Ro%Oi{e|Asamy*>$C^VArzrh7+MhTf5s_gsJcgP?_#S_SNDN(T$RK02ica}XS3IR5ELCZNI&7YInRqM<1EI}#!6PD};84g;i?)^)H9A|d5j{8Z!buZ~QbyLWP<grV(ikP>rn7V5u7T62S74Qq6@)l{#q~<ANKU8hp-C>4K8?^=%F_{rGF8GAY{SbX{GJpua?IAKqJx(g0O+|;K0smZ@^ov%YnjUz=izy=ncjVWF}aCD9>{aEwlM-Ri$0Q$_EW29{hr&Bc3s6Rxrl+*sBdYtg!-EJA^4{c!C>I7`1A7Xm7GK6PN`|p+sPXVOqP*k%aZrQMI;+Wlmpckj%`}>+)GGiCJN9ejJh*iiAg>bIgSwf!BqmDI+$~9>7%G6x=OQ?eZw+yA2MmeUMtWX_~#?q+vs6;TFDi6OZyy(4ZU+f*s(|S&}4ZoCYNhpvpmLT9|O@x)x>y;SZO5>NdZ`qmnqbp-VDC!V~NX_Q{#T#odcOZx?XdWU^nkQFUUi1k7`q;l=qyKFk6&PU}lbQ+NW}B(M%o50&#kT{Z$tHqW}*z8P1{|(517el>VE;>a8i9+FWU<B~>qxfXEC;0}fh!wEST6paZ`QJ7G0!lmbf{%!kQ@gOG28lByx_rw~@fGs*FRFUqYdWpe8N9f-i=XcMKKF5W`kJfdJi>EC~#sX<Lss1KkeoYS5Q*FS@T-7p0`7r^~T;^1`t_hg}!ZN^VsO$5!ge{FLp$C6XyJPZ>9XS}KeKTzvqad*7m=+Pg1ViPc(&(3;nxk&AK<Q$L&{hY^Pl3a_JM@*qD5x~MCB@3>EDovF<J-8zPMAC^VL&;wf0WNZEkb#s}*G60_^{N`{A4)ByuK|U#xwjoKPpS$q_f4{=Zp^WpK@T_VmkqyW&etW8#TO9M!}HzE^{Y6nE!YBa$T!}EY@v(vv5gj%4D--X23elswhL@QP^8XY2Y^k+Xz(WgC~v}XK7JTGEHFy+TDQZP38;%&4Gy!~bwP>1)#m_G5g`GDHU}A;fIsaRNNt&>vaw^7Dym(Y6}xCK{mC_i=n39}3y#6y^q>4XDyW*R(t8zsNPQCkT?pEZ{f)cN-7Wz(FX~QN2%m>YoMzN;4H5=a1kmwvaSoz7P3mS~r(%GKlv0BixjEBv9~mmDUC}_{elxz@U1gNBe&KWkyNbat-TV6p8iaDXl`^I{9I9E3J-|3O+O}sF)+i<{fX^20qH>c(W{+bOSPvNC`u$6nDL|_E7F*md?AsF(Ng65Wz|#TN)dEoaOziq>;=0~^3*yN_HTLeFv|m#buXG-{J-Y{hlw#Y+Eo|yFfL3Byp;Yl5fXaJpw;|!!e5ktiU{#f1@_?(X9|ax7OnXmusYyb1>r6}A*EVakNnF=<Vc!l+`fL?>1F>Qt{EaG*A~uZZB&k^-RuxLosijiBMlC8WC3fsla&a~$fcZl*KsA`a`LG%a1Edd&D)FYMdG`SA0he5S28qc9mR@&auWgr924B*>jWX7W9~2HisMN^zPlR;qPdNNft+4Q$o4(B~GMUTA%O5=aBx;6z+$QCrEaSx!6FRQmAz&tzeEscDvp=h1<O{1dRt1O^osUDy74;pEIt0*~Kl3yoC%9s<z0Bl{CyB!XN0-NE#>#e9@mTXwd`Lv|@!AcW`KF7hVdqoyISzw*6naN3Xz1TlQ79V;L_Zug%~Pa;gf2;mlFTt~|GhB2{JjX@YkV$(@ZRa0mguqxJg)vs<S|2Y;Mn?6EINzFt#<U(#nQ4lMB|+)NYt16>qH=Gsn&Vah}hy$7mXNPOGPnz%;OB$OKidf%YMngx!sDNk;M4xow3X5Wct(D;~V+lfSj$R@ppL%(t(heW!LGbqAM!1p|`$cot;eII-p(GSLnXu`T=4c)EWwC*r~VR{d$mtIC>ChZM`SW;kw>1#7Bt&Hq(N6N|z^RH768~DUXz6Plw6fuBumW<tZWWvoW@}KdsKaDsLBA^^mgKhsBe2ub@Qnq%jSV!3QP3?6in-yF`VC=Ho{LUwUwu3BT3S=!Ghp*5Es_cJE9v6duJb`DhNNyM$4b`74;P@Wr&SIbCQY^Wz^2XQ3pAl5F>>ttqd)7RCQ%#T1zXBUsM21i1(duRX$PGk3eI;--Ifyz5j`Ln5Oz0X6!CT2w#LUl9A1m|4S7NHiH9siXqmW_aTL->&Ib+PGV-U*)~9E{C;qSyr|A_+B$-KjS+92|#|qpD1Sy^Pa|<*PYR#b1b1<ebR|FZX{kuyM#{XHHxHrMT;bCOD|F(I^m42z@{n`xNd8@E;<f)4R3v0q|U-@sfp|GjiVlvTKvjc>XGQH;d#W~U5>Y<c5myY#}ix!i9)zlB9<pD4_y)q#gCL6#2$|T39QWcDgpk1W$%i}+){<CQ>1kIY`rX^3Rq$SR9}<0ce4E_(6|#=MZ!vHl5Nl&0LDmq_W7_jv&uYDW)VfS=E*H^0IpoF_6XX`WIT$IZDuUbp}z%amipZ>f&~JhRiIi{7NP75@NcJ0z%9Jls4ELk=H9!Kt`f$9_33mvo7pQIu<UvhD&g(BnT#ebkd&fs>t+rMr&al(Hl*yT-4R}`@VLS>uPZT-1wGYGZxZG(Ty_(o*hWg;_|2v^#PeF+s=z8?ZXjsAb0&Ekj8KSYbo?_?5%tq0;#&f~KV1=kW8XN(TdsLfy(yc)bdHj*!4`3pAhj9)la9lX1HEbl<$l<o7sWXmzMi$EO$e$|d-djbWPq^l(3rGT{{}haSf^X9)VS}pslGwnoR3q~9c4ycPebi((4#`}t3d_a=gN33^)Gs7vW;dh9Y&P)t*Gv`-@ciw#Y-sOlFS9+bgcLk(@A`K6lBY&dw2k_!*G%J%*#OqYV2PB{;vWh_#Kw}Tv%Y2RN*oij%gjtKU7S6x!~?6$w!E@I%Z2}6u9FXjDckT@#`bg0#Z{<#Zqm~wE`&gve9+%N+ncW`K;*FH1vUYu)x`F`4u!+mfvO;rOXAq3B3@F<*bhNU8Cs+1Mi%Bc*qH^F6R<Vs4+gMpgo`uhLfdk`mUU6_5n?R9y$hdV;czH5c4VuT_-6mBMX<*Cx(}GN*Z}KHP2&D+l#2lt0T*DC-KsNPzpmmVO1%!=_;sPeB)KhnBQK<3?KnQ{lmJQUCY&Z2u<w44Q$hosFl<B1(UUZnp7d0!@#bKgUEf|Vy@w<ufn3A8dwG+mR5PGPKr&W2KxS}$R<iO`XfTATw9HdRYoI;S)}1zhml|G_z&nF+i$OublE4oFZ4lO9*&m;5aQwEr7EpBM;wjMf`-(w-W2fB24+!$GtLKwmP9@&XC1}$bpnw%sJxs6Ihh}OLDQ<V?MCRo2T2n}uvl!NS8K_O%Uj`CmNOl-N6P^9^EUP&bbJnceeq*yq46AJIsGw((Bz-{nin?z|NKYS%NGlP1gVg(+8TeCtDJ}yBpaZ?TIBpRi+;*Y8|*)+EpH?^?EsrXbpdfhZzSgIEQ6-rt^a#`*TH+;i<K^A@Y}DDQI6+LO?%;kIRI^qU*5V)MBuF+rRrTG5ZgC-CsrWs0Wx*@LED1eFLyxOUXnk`?ubE*U^f+woD4OIG-@Umb~L?Wf(RD8r5&RpB(zb`w8^GB@yKRVAIG02Hl1V#fn9Ku{A+9k0Tf#5QpE^Jj>eY=o%8pC1PFL=b2P17Xe0=swapb2y>J4W)J9V<;W_k1Dvy@n?L+>23OgMgLk5w1NDUVxqCF)PCS}#X|7M38CqHz+6cj)FHy>qD_ww0v_bo)lON5o!tt8qZ8wBp70J1XYiG&#_|LF~z$_Y=m+Od>6kXLxhWgr9eiqF|%AIoE!s<w_dAW+q@k^ZA$kSeb)8-45M;Ik5b?m6%}W~EaSc0!}VCkbHUG<<LY3#%!?y<`*58`ga5-U_PaPnz_GQ!UW$!AizIs2oyr)9J#q>q*JC!677$BwV`fWS4sjPgbD-==fa5Q@32H1(MX<Cg(L;n-F58ACZiT_<1i$TgZHUv78)CvZ%~vBLLJ`u1G*~CrKe#<Qxdn1)bm<M9J|ArNS?vG;vyKD<z$gwlzvS0DQ%y+j$J;IHOZ|Xqhr*Koqr#zMQE@D!$jLjr@YCLKH_<o58hb+}U19gIINc?i8U^2^+a1&_PFV;&fq&Q48{eU`hUs$~jITqlMfCGB9NAOj|%m#%E1P(y2>&2Z|V{C7MGMOTfY$wo~Sy&AxZvIdTZ=jwD_MN26PjU9<7HG~N4lEu=fW16+umBuzxMjt*xpqFgBWhO)#Re+bR4?t$Kj-P(-s0fDAQer1yfyxjQ|L;`DDNi9V8oARY;rmlE0_lGK0j^>U-C|Q;M3$Z*@b}xI9pB|N`75uo=t~DSyJIEn$UkJ)WBs3vCW%E|d$blUJJ=jPGdy&>IC;e-_QgW^cygB>DP(%#TQ<fu7`7Yt#-bH|pP(r89iu5I$lmNa$;R|S{`r5xK&gh<!3{g)8oWJBfgEUWYxn?|gIli^nstjvhvxJ6AOXGw1QMFN;Q~)oDJC|?A<9y&+{5kcg)J67=aLvX8`M^0JAT#htCK3Rw;&T-iJ?fLnJ$YOtN=G5+b>^);$KZEc3WPZYW_a=eVt{>q11Ym{`x#UVnu(!^>h-qL(OM<UJTgvlk@v+h$X`hEf?;G3Z*6X<&J|zl)e!9el-d64%#>*1^)d))wE%6~W+D>Am7?qzc3VSjw2V*lt5^*jR(^#~`I(Vx%kfy60yE`U_0epFSp+znLtrcwFe*~u1dHm@Tz4YtyoiQcV2e0xH|D-PwD?N9s%FN8BmUj%23&zafI7+V$~=O-{)@DoxnT~c10*(3d|PNrV`Ik_vD>?C99c0c>gKdGi3n3H^;=SLdxmzhcpidKwR$vp0U<rRiQ=<cF=u1H$N*xUJMRg*(i+yn-*8|ZS}o!^bY#Ecnotkot}yd#Dq%&NT|K;kF*Xu8`U61Zjs4x5Py7{7sAbTNSon~JG^ejwrC#GWixOY8B;4p-yqR?&y+$){T8AZh?Cjb=6d#zat#FuJN_TLtKqv5#QFjiEpo5G`I;^V6(|?ICrDzjUR{a&Fj^l#d#eF)d^_1!<r8jUVQpQ;}IXGnr?vvCcr^ERE*5dbM>{GGP)n!Nt)zHHWLKC0y!5gEr1l5gG1`k?NGTzU(U=gqxMpG}cl=@|_72?RWBc@8J%?t()PLD0z@r2=*ZT4AV`IH7uhu)uF7(`p)l6bsLgOHXEk(THUF?_8fi5D}(aDZoOE`150F99LBfNFgKbV^c{z?CFOV8wZ}tA$3JzFh9ni0orDE|e32L@NY^q?>bof9!lB2jv5BeHrIlL$IjV-sfFCnx@3IZ6R3!f-%MyG%U>NVB||<`R!I~ALSMcoWF^GLu1G~xjY{t)urzrw090gJz4MtCkvBGPZQssn-(_~!Q>~ZxL*)%AUJ<kB#|-C{J8yO<?ZGSTipu*^RC3sB)7b0=lCl6vWg5;lXN09b)s2SG$t1iw9Ic1)I|tvvj(aVuDbY3iOmZ+%xj_^&kX6LK%{9juPE;%jU$JqIFC-d>6v_ZDQ1}?i$|COvdI*`ll652bjw6KouZ8OP#Ffl%3)TtK3I$vVOS#ENyBfVjq}Psjz}PO??k6lK{Q1(lL|AkAk-aYd}m3iT@Fc5{V^Vag~e#gbVM|1?5wl{4Kn<3(WCG*#R9gn^T?L;<lbc(0jNF?Tis0=XJO^xUyhrY!mKP*$*(G*(PJ9H#0V1TorDKym~8ss;$VPs=+*khlYNsk$IDFyxKMb2G>CuKB{;&c5xm68317Cgd<;?VO5dSF3w+{3{^v-Z1A_;4l!1jh0^230iCm+`f8Aj_t*jRBJ;Mh!-cuqPy$_lxnHxQ|ckg#jo_{k8?FH_!KE}1Z?-GcQcM?0rBB)e_7kHfTU&84T{;UcU98kCj61I8N3K67)gUSj{Iall70-=e`2q34;WU|)`!)UOtnCo;dL;q%wHojP2f18-iX^jSnWs4b3#@+e!$j59?@nC)Nl)KUdB8yNe8iwjH!`r=#3@CyT<q&BmwK9|n;M#<py;?MjL83zp69^I)Ji+(@#duIeZzGmBA#<h^n8gjOR8o7fw1A=#I>kKaa*ayl(IGGhEHaAzGbgsRxG=bdQ_b|c&xUb5mk8V>KLf770KMDV`D%n`=-yzOEfoF=S}PE+nga-#I4<&|2rMSTZAZN&ih1cSn6B90u5GWZoC%D%uA>KyW<|c1<|f3NpZtyC#^4C1Ss$zQcLAjoFu%sDffuLUf>J6zx2*LZyFDwWi;*xyJ7v=WL?<nHou*OdbXEu}b&a^%t{w=V&!2FPS$D(a0J+Dsn!@?Zq3cexXnN0ryz{zjHoMJ`yV(3V+@FVd7GI3kRSK1&Q{4p(H(QbI?#gLX{o^)hc;JHEg;4iOx6wmhP6Fkq4njThC>A}0jHjSRIHit@XZqHBgN=u0QN$lxVLV5mMJoDADMlyxeB1y)vUw>OfrwV^20rk>g!FexG7}X)l76%@XHe`ik7I6&rbbyIxdn5bXnDCn7!6?IVUKiwJEA_8yH~>Dd68eISk4<E@J9n>g}MTIzi$vM$UqQy?1@-r4^h-F<3b`s#HAZ_6T5fsZn2fG0mXY+T?(T?6(6{x`$$=DjvEm{ne56c5!1lXQ~zF~Qumr2h`E)Ver`8EpP<eHmFoR6g<w>!uk%JoGY7r!MC5OMpxI0ZGLo<Uf|b#dA$l*@X;*6vw$=3hI5*-Shx-*)zl%B0j$Z>Q5rqBSkMTtjr1ukNN79yJ3NZLoR#1?WoH@gohkwI3UOq6233D$>=Ap~w74#&QR*8>tnDY-9(_MO{Y^)foo<YRQE--{<XfZvHCv%n^RgZ`&;1y$@B(oyU2O7mrxrO=H5%Nr<q~{te{~$G<^MvaZP7U83=2-$vz-J}+&KxDM+fR~XX?C?`IWq)vpH$}y&8wC`_%IoVE(7v#01f-(7=7=~AQj;_LO0@W+;N4@*bS+U#pV@t)V?c2ifIiT)Q3%5_iptdTUT1Wm%*=E*x1;MMZf=Q;%uDR8l%}W#Ww5J9@)9a$D9CgB>VV;d@p4VfzL@^8w4Z{u(2Q6o^dWG85vXxk___gN>Gynz1{4RfU5uu&gvTX`milIpmdp=<532{C^MzjM?>gwezlPb@`4WVLS|o+dP?pkh|ZhO)5cIXQv1NYMcmya=9#9WQw5?#9aT&H&F5VPPZSHDeT>-n1k}x3IK|QwD6o0gu*_~X2s@2lQ!mR!VU8J<x#L^wcY%_wg`B1ny>p<aqI_cwe5+K`G6)oQ=j(vDCI9Cvs*aCZAExEqHj32^;OZRqx4z3!hKKIl^%ojyIEEvN`3N{LYYT^2$TtklsPIgO%b$QLtMn&!%*INhB(<{1=nIY19Q#SF3k1JfEI#h3W_a=DQPu9NuHnVr(A7TM(j(p{Bt6$O8>F*}DDhXlwO}zrmm3R#fG20>9cFmkumufG&kyc2Fk%Yz#z>e8LidCKoEvLWs-(-bn+wn~&<mhH&5=uL=)$T3Q3Vm=R4O71&6_ZiFtNAN?w_Lx!k_Wl`lSi#wk(km$yVeW)Eh!X2n=A@QU4zkzGgp*nb9D=wxm#}Rc;`x1uQV-H2<0gZ-y9r$POwXMr690PFn6PEXizW;NAhMU}=K7JaL?qTiG8|%rJfWe-B8I?=Z;Aq>PDm8p%Q8FX2m0V}{RKw=*onXQCaLD?0%R2V+Acgye-(!;+rBrb)%N!2+cu<xsER4kFc=k~oNF+X(P!)R8%ZDIAuPD6-)v!cV-KmU?OfP)!dB*i=ESGY4pn!a1bMXQjD)VJBewOIEDLMjeF4DC7d~TuUm;^r~FI&Cf@lU}Kb_Cchu>p{PDzVT(!Wq?7iASoR+&o6vgIz6l45NIBOx`&ht(gmk(11RNvt`Quy6g;qfww`lFESkC|fNR8ndP2yOR-%680ta=q<>0v;g+df8W&CVuq0BG;ODe7f_5VKUB(vo$GQx9rG7ZJK#vYBaJ9v&bU&Bdg;ZxW84NTrg!-q%->s-VY1=0=ynCgtv7sf}fuFb%Mab5Vj+O*$rsXA~5E-2Y}kth=1*ak&BpQ2+w0tfN5}7x<<4RK>AY>k`B%T6~v>C8G1bUMgi=CsPCO%rtbImpKsZ)gBGcZhlxhvSh(k5NR-gXEP@_9*Ph3?Jd={1^ZTLh#O5lQTs%Zbp4|{4W&O=dqk|(%IE2Pms|+)nV@v6|DNQ)Nr{(Hn0W7RB8l26)e;{R6lWoSBopr&R;`>$!X7MnQgGI3sMhG3aA$4M!QYw*vZKeMwH9Su0O=}oC1oG|X&_%+ByIT#jJo>;Dr;@<@TZhE__Ks;rW;~vTmkt6*Ueb8+WKm|a4iC`Rv<FIL1YrNJwE?h09lYY<6_Kl-Wm0)p&yhdv~+?*!q@p>Df@-7M+em6Er_#^7zU04iB`M?(y-X|1#!c0e5svFnDFfD=hW}`mcX#3)T-_Z&iXCkc}Br#T#ury@E|1-VU!pyCeYR(dP$^b1=upCb|sEc$D5xvGIy=eksq7o=3&7qE$+mXcph2ovl6LUc<x5B7HzHW7rWLnsz8uV072<QtaF^uy$|~MwL4q7GdRqP6J*@&pcCkn<OI4mCs2tJCL2f7>471#I-fN|?|9$=fl<5^i4Dc|PCH<bTmybYhh*J1AalGHI?W8C(|WNJs|cTwlH+OK=D;(1N|)GSz>8Q@F)+KwH`aQw{#d=_p({mRDL8SNdb4iUY4*O55>l8ZTpH0ls%(Dd0eSVpj1jKt$hrWa->%ZQ@AQE;m?o|QwUdN4(;`4jBSIladT3hk-%GdX8k8FY<;vOV*zTb;jd)N7K4sdS5*Fp5v$@yyb}cRn{(6M7HN5d+pLE&*RC7DE<dG)_DLD)BiDH0Q$d6!Q(&SHn0r;Tx^S7MHBJ=a>a*KNhZK!n4e7jz6jnRh#jZ-eX%yOyLxsX)ydkH_Av@A&|E><<;Vj1{_f=HovmIDz(X1rq-*dKu9)_G7Uy~<oDC2zsb4t7WE;7B4nv+PI{-)2pv`hA6nE=?dQ7#QV-jmRRldnjfS)b-^vcf5ckj;3-kYXfp_RJaBghgLMOXlyq^lLNQY;7hfI`e(rVv=Nbug?8n;DFb9#y)5By4L<z6Kruh&d`)uw(Qty{1`X)GCGO^Og^bucH-nrIL+DFWy{EBQKTAz)KS`;h0&qh~$@Y)J1N(}lW+Z=N-w6fF;YrP4O55u*LUM4eS86V2nw?wP>9YkAXnb0*<rIpvXL3q%z<~M|DdIG!PS4P;RlebCV_(cXUd&is)6xz8l}2MSY~YedW@Hu-+!Lc8cpMNqezI-~;a?>bMes#n5D>nSYmxXVQGq4M4iOPKh%H`nD%}$M<e!Xg<itqv2ouDr$8JXrnj<;vvO;)c0Sijgok=ldxk5CfbR%XI+JcsxvPRk!-I|M+DRlRjj{)(LG?7?ECp)~I&ISO&*sb*l7=toIGcZ`?JWo0tLA|}Wj}o~xFJKuDk;-a?u=*3+AMV>Uf<)X;#Nc6f)v@7xHuqA;<k5ySu~?tH*kDQV$meKt0|C^S0ik}f*4UBtA1=<UD4JZ3?j`%)yGoZBzC^K+xTYZxNckF-y?n9K<*bWYRRh*SP0F-l%07m&rpcsXv^g0^#{B(H9%3MD6vDI?g`JLj0WkD%SQm5T{WXgBPl3)80%W4r7<HgPk(zE{UZARJSZfU0HOGsWA#7|t$Uo#26_X4ZA7tjSViDG&b4R?r&n;>>dT&umAeqJjerKtUA36Z>SQmZ%@6G>bX&zP1n?4T9{AxxtEC7)Wh&xysfM`xo$OIDPl;vm+PwJKdI%FWDGoxYu!vCXD_9s3p78u)aFWYAO)F)rkB(5FRz);#|=BBH_?Cj(z{?`7{IqB9tY6e4qv(bu#P%wqQ%$>nq90yvryy_~Sbp{jCPx{ui)PX%@zbD7hKzGZ+@4j4cD`unJpy}h>ZFBjfwKli19!H8&POwETFSmTsbwAy>HWE7j$01Nhd@m_XR`9Eh*4Yh|9-JGREJSFkmzhj_5f6Yptgh3`&n!$I{CI`0?I4k$xDr~XW{IZ;>oSOfEFjBZ&~*2a_p}-V>zsDVP_!}pz?%W1=KZUA0p40}k92zbu}LN5I8*r)V#g4YV+M9KTjHO@e{SJ%1j(x-@;zmNij^nvRyF6KqDT4!f(W1yjhT6dpl=eJ<<S_d1}He-I&k;m$GrqR8BnsmS3pp(j^|W;1N#!e>CUq&V4NAoM$7<&7$rNZugjY~#u05^s+rc9YxbNDnc`bGS0-cQc-}K{W^)$BGa9bY)Z>J2pqoSl9^e5{F&m;mM(p{+V#N*?5vDztcbHF}P{Rh%JhZ-)HZQQLz<JP13Ev}NT`Eu2@^tlN4+FQ`kTB~cSwGOwzQBRx%;6f8vo>2z1cur$A{!~IZokh+1xNs2O;<*BZpAk_2xhV^pU{kO;xa%R&?>9_cY|7>#cfME=P%l%>e&2wpeJ106W_PfjO4C8T9>U6xO{y5Obg+!8{7L2@nC-#`ql}fV&KreOI~GJ_5ja-$Rr*kZRPHMapj(b&tQ=DN1I6#U`>tlGei*r)7g%&v1MG*@o2u+<1?95Dqc^-;P1`Z?{tYzInA#0-vktfwoq7r)Q_k;RmiGw^bB+ahBC9u1)Zni^g%-zjAmlz*>L-Vsnq?xuDOH;of<S!NW&;W1ma|t7MR$|<`R_S9$;-srPDuD-Ig%<VR8gPef{oJ)im=~5&Wsbewdb^LWS7-*=Uw>zKEtr%%r{L?Tv~o)3=->DQG{Yov0CA^4#P^DiYtsENZaCP;Gx}5n8C;2|d3GmF~lK4A)OTzq=j-WC!3WvQR<!{RdF50f=ROrb5DBUNNOj_uW{<=o*}PSfi#6#AlA<7Tcm`Co}cB$D0(G%0roSs;ar~Pi}%GkO~e`4N0Ut-)4|e-1Us62kX_Pjps1s2F|{|8(H7537&8b1jcHU%$DcTCnai|EKrDpdw-(wMgot)u^Qa<nqeu6=a|EUZaq@e3M*15;DX*PGK8F??P`T4f~w{?DB^I0a0fUQKJMacmR9<14vji~YBXSqLW*lKQfAV`@;48Adjv2U?UE&9asgd+6BWc$c$xxOemYKTr4H=%XYA5=+Nm8=w+rtNtOEtL&XzspX;0+c2D>yy7KPqrSim;hvA4=)5|#(Vy-WERgv^{S5lmspg~ad8rTl^c<yf0sMvy0G&h7`H>Sz<Vk`H)MRbwVp>330XJAYkPXy(+r7%?l%d!YcO=`=PD2Tz~LcBQE!Cc^NWz*|)_Dii>~WuS8rs46jQ0&gc3qu0_IRDT5*8m@mHDbl#n59uB%vFH0wSs@<S4VJhRg5k;!wQ7L3+w-M1xp+jM<%^4c)j{fx?vTvB2<L*DDR`pdf%wHtzXXh$gRVmABeUkhL(t?1Be|=ajJG6!SVSJj6q28D&U2SGuCs6!Q$7rEW<`vGq?kNi7&J8>>cL=rGh2H`+jy24!H?;Ug-fJh?U2kvlPDCKNJnk&4u#R<gh<iA%y6raWP<VlZF2cj23`g2W=_{sF;);I7H?NWsqyC+wrtDBY459?w*+}@m!DAuCX$+6+FVqv67!(pJXTa|_Ci`X5KJNlG0q3X0{zldk-^2@P-mW-eA}CUk5xbv=?h=PepB(EXT)hnzyhfG5**q0Y`!_d=4$&wvllg*!c8@NHgnv3wD(x^?J!j0e>^N3l_(cfn*7eC)~RiW1?+%(j<Sx0>}oV<sM+;hW7PK+ZzZyqZjl94f5&gb9-7I&p!Mtd>Wwlp<7Sq^KZsB?NM=yvMRwBYzB0{g>Q~ja>gvBK9Uo9Egt1U-8=wV?o{n-_F7{jaLFAro+bqV5doqZrwvSkEV2|Lnzje#r8i|B|_1E%3gO-v^7^9hvWN#euCmNkC7_XE&0+Mp+RD2rT)kpi20EM0?6o8zrWw`&gs;S{Sgrg(OVDv{FVvJRI|8t7WCt<0KYS6HO$Rw~)DlCnv)$)BcoAagUf*k5AvRIhQ2}z|XwA<vMqF(riWHo@7RiT$afh?p+oqlY)fM*<j>~wxAxkP9Kpai+2e6{hmd(IjfAD6s!IWU5{-(|r2elujd9JA#ZkvK}tJUjDr53@zZrBDOFXx?r(;fbsT&mxk_Rk%XLv~G3_nnvqA1h0|;^i%BLwJC$J#|GD=@xv__b_gu7a1!JG@wcJ_*u;d`iZ6n-2`Rm(If}EX8nV)l)VSujfpt@|0Pv-_rnCyTN@MJygD&wiTdA9o*PR!{P0jlQ8@Ava&7OgH3_>uV`Y?EuShEIW3_?d&Y;LJJk?k#-bHN3zc4NtcNf5Pk&BrZJq<27UFNricb~+cdAT*j1f%AN5I-}!;m%iays<)kw7#({0IW!Qp2I2QdB=aj1RxZkLynquF;bhc3`ITIXgslk7$HNb44I<@`*mBAKoo+aSMj437Ng8xn2LqlD4A+RLjcc8*oSK}ma`AGWFS1R$B}Xq_QWQ2AsiqLl1XxLlBUU}rScaYDIs_v&^#Ulas3sPHxX@4v6N<{Rk500X@xsc^;_<g!bYL&GhX#x9Rgw>XccYiYub~gxce=6eh^T3cqV%CeVk4DXy7xLBx3cM!rcgTxSfKZ&r}l<@x&89B{z4VD;QD=E%ps!<F~t~05k+I{1w)SzoH6SZCQETxUOS=Q@u%b_G%G3bfK75wf2MltXyySmFdH-~`pKBO<Y_<4LTGHPyRg|o?5|G3@z*yetI-`}O<4L%_A#l((aR-(-?R=eG)D25VMX(SulV(^Uq#P(JK%|)Ad5cSH>r*>5w2s?+X^Eb^fudp{c}Z`x2KS3tqvn}Oh@DYzcG__&RL6A(SRF3L#K^)nxJ;rv1^^f0y~E#w;)_}AMk2cLebS<ZIXX@-h6<2M$lAI?4NThX3nT5fCN_wQ41vza~h(lA%YlsXT>ljedj_@y3UpAoiWN5I{NNNtas3l-V3h}M4?-qEzLAuh7iFJz;Y#~uHGDc{a{Cwqa_C=lt^3T>Cc7@1sejxu-rmkgaHx6xOy1#OPkAXeG3WM=!1dvLk%v<@&Qc^IYR`_aKe}OK*6<LFu$`-d&H#&jcFRfJi!CPAT;h7HjMd>H1xy1?xR9n@Jk6{CWI2c%;S)06m7FsF+p}cs)4QKO;NU?@>v0`kUpc>r)__DZ`h}CfjnBuvWPrz0SEe&f%$JXQNYPLfV6_DG5GkN(uJYE$QwJPbc6j$Z6sWB^*HsLOl?~?zCa52462YCIvn@H5sB^hgrcCoGqftc^~D34UF?bYh6U_*065Wx4rh0XXv}jmp)|!n6YWt;u9vXRlnZeSSb_`gT-BM_ug>6()){+ZKoWofk%IbRX`P$T3k7)^7E8AtN82LK3WWGKs+w(z7<XbT$wxbf4jDTkcX;49McWW2JcUJPcPIn|$U3Ra+A?6_h(T${P_RaXF^hl|A33MHNbWhdh&p;}DzvMrQ@3r8oM<LFBS=BJF!{Fy_5X$`m2VK$q3*V4%(Y5>0YcIlXai*0_l`oG2l&njDgfer_WPu&H_-$}3J%4%8l8H@&LUIPN|4-!ouriDBc?hGbpMhu1-1q`mc{~XVfmdf7j4|d9F`M=pvHNnyR7KR5-)}4MU@ETMy4hCV#$_9lG8m0FFT8f`*##Kyub=|2c+V(-fH08ODAI*bVT)Ds(50=gZ;LrhPm3~Wb@4oi?@_gn>w#%7iOO$E=WaDxo8T2J$+R%P#2w3GY)Y)-%MaQ62{xau|~4H_aUbw2P}rpBTJrz{x#Ba^c}$K^ha|P(@Da$ON5!U4~u}-{CXEk>QEyEgo{B;*q{}lNt95JOdKBXit`2_$UI8a#&3*Eq4macAMy6;PhL{I*oHBfOJw_($4(pE`G7&hg)(F9NTrC<DB!h&jOaK&;nQ1zi~#s{sGMG)%+E#EFcUJ|bKvwxvUqba6RS8a&2qFyW3VpLaLQqnl&Hj(JKt0#T)#2LtzU-or|rfK7M2oc#{g(CPk^F~!*3p?&b5ip_)>cLOi&jW3Lc2>vJZ!nu@RXdk3IZE`0}P5BhEQBaln&;-|a?s!Nz#3evZ#31yF;3t_A+?#N+1xZ1C1tppB&~&D@k+zE-MyeP`{xVfsUaOF>u*Ih{1e1zMdi5NdBmRQYOx8lKC^Lj=vdgz;Q%H$zKwv6(hF5xK$BykTK3epu;Q?`W6fQ+MNF+8rmennYCI#jr&vrjV#=k-+R8Lte=-A%4Z7CJLk4BBtwc{*(z#jDkP3k)9g*#wa#lBj=JvcFR$K-E<b64NN(mw3Bu3cYzRrhQgWJPB?_Ys*qME7pUKh5l*cu(;4r~CE79Yin$|8DK4}z^^$3?xDF!ZJo+vfZcM_*p)lke^m#oMZvHFNc26CbXS;L9#E1c;gOJ>uSb~KE1@=%StlD@Y4F1%B1{=@@dKe4MJ(C`tWhQxm4>Sk}!i@%IM;&n{QuBG5u%=TsCF=N1l*?dJI+%y&I6yw~{I3?x_-lIt_KqKInEtWYz(C&4!x|V%kcpKkfhFbkSz)UmNajXvl=Yds_&*z8lcpRTJ;Tj?yVHEKH|4-#T*gOdX;lC5H7GimhprzLuIkd-+L}j`{d#IfdtD?!xo4Fc^4}GJRH6@;X%^j_F%j>n*``{AyV-@y)R@-Gz#Kj}c6KTXtA&1fOq%g-j>dGJ|G<j989j@;l?u3np?h8wA9p9hgu_aBVCuq<Lk7pDBV)(grJoXy0ouEAE*=Y+LRda2k~#!w9F#XG9)&X*uWp3aDQc3v&Xy=rAD@|B|JDX~Wv~J~D}#(=e4-6h1jJ^yS3Hd|e?_~x%-Nm7b|=m3L6(rsCG%f9U5mJ9&IdmW8J*_RSkof-MGZdnue4!OIVz-JL_ZtX%a6Re#^xpba?b**qZ%~oKUV8=14a|Xiq#E^w9A#;Wrf+Q^s3CD7kR5YiDA)2*Xp^=e`#l9Xl`<4XjDY>08QNy&ip~<21VcQ-!9U|zhmKCccmbyFTFX(-~nB`dl9%aWMLcVFOSla^+8bIs4?24*oOwv_LmC{7#w2S@|hqUakk?f;G5cUC_biQ<7u@45V4;x;eiv1^F#**m|!RzRlxjJTL^mv)LIN@Pp7hjYB-H$dAuNGh*50PIftWHO~$IP=Kq>?FBxB^kQP?XHJHLtUo~oGi{U9Bo{1D6P%=|EK0}%Lj$S%{xN<!?_zGH}*HW5X6U}Dy4<?s+xYDY{oA3r|;_R8EvH+;2c)UZ7H}jVyfNHj(u^*dXJEX>NQOw2^_~itkBhk#~*o#}}2Wg={hII8fUdPbAZ)=22mo@(Rn{DlKZAJP}z+bUJ5Ixy(Q4;2Ch7hh2+<tLJSD<H7w$|%o63$O;MH!xp_rIxbU>=Z`)9hd)y(XN9`4?8^dW!w_8_^6`Gn^fKK*(=;GKyyKv^Bx>aonJqr>qGB(`j8RdUuSN;<L>7)nF`x-IX$p7Qcq>WfOW})0=+;TxAU=iTm{fUaHTv8s@|lCph)z(w>*zR21kC`jKb_)?)FHE0JsKfB|KafO@gi*gS{N(aIZbjEH}IiZ^3m(kcnX0j|d6%o@Y`=3c62_G`%sby#2G$#&1<N|gG#oY@>6(ya$rzIU$oqQ5s;v3n;)fdD1{$j5AU^Y|uVk6Psl1>7w)c#Z@HrH<dZR*TF3<cWdthPZUglxf@D$(GQK2liXvEneHfUKWY>))EYxm62YLn`dBd$96m4S`BXvQv4P+Zq-wDN)qif!pAerd@0rNoyg;DBxNvB#b5Q)rVRk)_sJb2>udOhwlJBeOBDiJ;!wQcT?Rr4mt*?h_kFm`oC8Vem`Ap0YVwDaG~$v(=T%UCTw<uIl|v<<hB6!JDMelZ_-0aEOKNrl_}Gx#x{iJs-9!clW#xwelaSp-BZ586s#tGaGK8fudTBD=-(-^7MKB4(ihrwPAA-L$8lY6d%ff?&<Ii-$>~|m+;~Q1KW|F?v^YeMVp`BEY=n{~sI7p}tev*Zxme!~zHKv_y+V*<=<sNU7nP-XpgYU%sZyGlBqN>^^dX}Ul8s^+c&yaH-ibAv_Q3E$r^60l$rQ!nF@SCa!!E1giZrgHCIVpFE08gKB7lb`Za+pnykBE3h&r#uYos&=M3mc1Y&~$`6y#f+aJ4tkfRu<Na28CPDI&nJGBd^yPs>^eja$hJ?!=ddK1~pEDz=w~+K)m+dsMA5!6a<>sE(6*GEWEWXi}hRfvc2bL+?1=4uG+icjfa2NyIY#|x$&*GPQx1-zbk=JgK3Zf9;*~6`J3B{&GYpeh8h*}_81zi5#NgjZfC$CCpbQ~AmZbPOx)c>^Y#vJwQxn+(c9IdjAW8(-ni}!oxeJtEmwdo?Dj)bf$<p`VwTQiJVz2b)C$9Lx}@S!H3~LINxHz2)F-<`Q5Do6e{6G$EBo?J0C$Ri)+!m|A@sp}rzC7CpBgj7zjcW=gGb2PIdD#*`O(yKxD|QiX=0@<H3!klSXK~*3mjFY;dMCU0R8$DHocK!+Q5%5r+DAHL{XxdOtgK*?dPP9K`$oyQ7^%Bm-kF_cVj<3sq7B70Z5hv3GHc>OKkbomD(BmgGk_4564ddC<*_Q?-*}JWHNU#6_Tbt3GI^@q}2{9TAg#@JFEmY!)ZU*_+z#RE#v!|=PjMidw3<ALlKb%$|;2ksK`l>!bLN#+gq2Rmn+1a-9IBMAE9~%@$x;sP7s<2D2jNy6%uNw7%2XVsS{*R8t=p1l2sPIVrJ$Q(X$TU%yUw3CypnEwE`2MJ3REk@zhKUL{g;{um*X2I1Wa+$6;!$piXV<^u}v(7@12SZS7hKne2yzM46=rLr&<KME!t_{4f#CCjEWIJlL?B!AC$8cxj|n`rDa|(#ifx7Z(A{22!R!ij5nOwj>L9@0l?D)d*J|J~3%E1wh`KFi_di^T|4MPr3i;(ZfY{G_6g9vB&z6fB{rIWWaNUfAoJ-n}B7l@m75Rb(*>4w~z%ihS^vHQY(DYn^tDJC5YKuFC-A*#wvo06NymEEz<$ss0C<(u?LI&iUgWH+4CT!P0<c)0?2qLRlwqy0ca5&Fj_fEl*xLxu)~O15`oW3#~}s7dDj#b40V6RMoQ7kf-6Lj!S58F8)UX9nA)EyAJKv<S-X4?-lxP6Y%RHqF3ppa0nT$ptkFQbcoW7gN$RdKM?xn-7N1$2K=HR~VsuC&%$BBv3g1(Im53G022_TBBaT@U39lKEE>InEJCm=6zSnsk_xM%JbrBE}*|fzK7Ve4s2%{JZ{%-xAXMuRi5MWD&VcPyG!!AyG@y*o#x2PpL@0A|T|8BZT%MyTI;oSV~30u;aZ0ZR8>%L^j3$wZT0Ac>t1SW_FOt3E=ow4KEMCRMCFH9Suv!{2ks1Z%8)O32&ContLUQx}$go1y*HbcTGemOC_(S1QFt)a}H6H^`mXjD%G7gS?Z6h^_$<3B7Rz@5tI=}+K8v*Xjz#t8Skuk@vN5~fp#E~s{06ynZiNU-Wi;9pBTb<YFwNxZ1U=Q!M&)_lA|kRjS)DHciK<#qg&b4xKc$nvtUnOHje#EdHCg}Lfw2xW}VTV(rlJQs19V~^j{A3IUyfl+R7ud&0cU?IxBU&M2a$e$ZkbGXz&{{~%7O%nro?8a5qiMRy%=nbe%p`zs%B{kG=rAP&kk#S%BbXceBIRbFe0e}IUv7QPx2kFVzZh%+hjxe%i?PK=u>NW$Vd1O_&3C@i990W42)((U+_jzm5Rgm!WS&wBI3oQc?nJl~Kw}y`h9FF9PKPSdK5G0`7$-+9v?KR!asER;TIz0oSYT6Xz6sN7TiI79fp*G1sk69CQUI~3%sd(Po#fIh~&DVgfcXM2!tefi|1ITXKTy$UswmA(Vf2|ZN{5a6L=g4`!on{-Shv5QXovP1p+GpCuvEtck9`k|09vvH*G*Y9@@3A_-D%ZcyqqQc|7gePVonk9|KacbsjN_{6l2Dt(PloDQil{p}8lcxX2c|+^(Th0mUwKcl1*{i}KLdyZtVxl|++pbZ9AQP2W=d53G{VRFif#fTU#4m_?cWmh*vZRaiN-OCU+EYGq!@?Tye0dxi=-7QBm}m4<_h!!HoEn+jpc!0fs>{(f$sMKvQFM#=vR@2un;rugs8hO9upVZZ_%GAg~Q^SkqE4}?(V!KQ9j}sJ^Nrp#0LH1gLQg7Bh0hRnA=M7{fHvH(=~?cd2t$7`oGxjbgrCtJrL~@Bef3If%7HV9_bjf?oe5l@;+TE;LuPdiG?tmT+&)0yON#olJB<^onh^<1Pxf)+A&$C+fnLQ)rC(^L3@I@)&ERtjm+vE!2z@0eU0wfal0lyVPOpBU8kLwIl^@w57@@Wdb6H+EW2ohp+{c6M<<hjG!CV{0w1rB?f7fjjf(4N$`OhvFy?S8V-jwPZUO}k&w!A5A$N{bOe><r)Cw7alTnTdO1CUw(JK@42VyTan`vj=uMu&-mi+KF?Y3?KPx`8g$o|KZsEwT$a83nU!31v-2%xqNM)SQ@Z!8KnjkQY6dXs#eFeIh`o!mNi+T>F21kb%h4hfERA-#qaMC&+17UZA0$&zE<h1LvwMVfjSNz@u2KA<dNg(GrS)RdV3tzo?rECgkOm*{)Ta5cHI_5aT0rv<+g*y_uRGH9dAmrC@W*BB6W&T;P5ND`ez-Em!{UPWklC4O^(1BiqwOa_wUC#1&iq)>@^EpNLG!$-p*|2CC1UWVCDpe)L<hvC|Evy!G|3GcB?*5T;+eKwD^nWzxRrYyU)w!^g<xB$c^PH^g4>Hs&izY_NVJju9bmaM2lLtPxXpe!+PqNa=#1p-*J)v8q*!6-4uDsAn2*?Yw_LMERrJSjFb;4dV}4D|~)xa!#f25wrkOoWGt98mhhgH;?pQm0jh5Bd)PN5ntT=y=BHv^AX;(d0C8SSjk)eaA<fGknS?KYMr}!3;Vwg?7PzhRYu|{X`@!wd*u+weKgei*Dtke!4Dlh;o8koad0Sw9#j{SzTx^8H0@Oq;z7=G3}o^2GE($Dz`@?9)roa2rzCR$#x9HSNj`Dzm#fnjwb<R=t6t4Y!oa#`N@<t-N_S*D+UaGRm-Ts&~VvX=nec@YKR9kU24`g=0pO9xjf+JJA`yH8P-NhiHm=L9@DXBh9`I9h<4^+YgJNo%D*HXPC?H1Tm~^ffa=y1T(E0f%6hYD5_=WMV4Krkij;1Uvh;=<LRN%xelgrvuUQ1c6H`Zd>X5TT>SWB|24Tt1g7S4LqWIR(Jy_SAXWoo))5!Ky@?I9}Ul?t<x)V*^tm9t>EF{`7&}RABTp+?jRi4QuRpDp-8J?`k?<5X6{|{^LSjP+^LE(cFkMO%wbKoRlYEgKBQR|JX_M*ve-<Hz7`h#UCfs=xsEChootQ)mrh!G|kdk7q}+>c%Gb_=?es)XZ}O-=O2tK(3HJh!Ggj(@8DA|}&AR0MeG%&Ww;&p*0~Kq>(lOuBz^TWn@Y8raTVHEErbnPJGrmU?T@<lvTdnIVo@CqPZ?_52+D?4l|<O&6NUC1IyE2kI@{i#yclk?w!f+`FO`$9s4XLM)j;ou-+E=2F9LrrP~@`8K>mmv`6G5|_tagt{BU_BqU`mfk!sbm_Jw1zuK>#NHyZZ&6siQ|zD7jZfO~=t2^;4q-9~(EqG;#r*KDC->|-A;;Adw@7w`q`kVdZEbsq?c6EULw4vc-HZ`Zm?sJ-F!@T^(CiNTr+TXG2QLV`!J~J2gqkKD1xsq1LPi%VJR79}R4I{-pBy*D=iXC?i#?d5i31Z0jiTVnc~U;#rB~YOBhzgZ$GYGn^vRwU3i-va3g3SqR&sm)Lo5>jeRI-=jld)Cy8XuW_s>ax0VF@q(xe-t3+X9MO0R?me4#3JtlnNiFQIpK$9DJ=;rxxgeHR1^ANtXn_<r))<%+^MzK4tXTE<a0gbOZk0P)DUg~y&i<$aAn)||em>-+3FXd<FgO;O}^vwKVH<g&=-^kd>Ut^PK#1df08*m35tCJDY>+WT(zA^Ul{t$;}W^S50-5Z>fPmv1rK;9llgH{~SPGv8oUAbzBV0$LC~HA~=f#yK#|P&2HDkXvddD`vu~Dz2)kD*ERF=|OzQG?9#J?YZCO+YR&s;{-6|!NErc2Z6t0_@ld5_Lfp)OUAzIM(G)5n1vXA0WSkM14jeZgrQU_%~FTcQ9-5nVQ5%)u1iyg?cBngh>mE+^}enfc5S^wGKr`i4~3vdje7)+CqTGjTtStto~vunMhPyv<))5QskhZF`?{BZalD}A$2AoSci;8pXO)+YX6(BaDk6dzz}*aEx(_g}rJHdv*e3uQkig>BQt4CnNp4d5a$h7w;pie+RUcVpp6>+>(HUkd61YFRZXPxAFucNWJYjX-xeFG8Mteay_mRmju73Z)OGEhz6)90IzyPPXmfas%ELatQAYPk`&X;nVVH2^U^F!A<@4jo@y1kzA)SOOD#DA;vhhRQ7qx<NnPerQZl<LtGBii-tnp~re@eu+<=|%1mCO&<7EY25Nsv9hO#<WE*tn}<C6Nkf9%9Sg&8J_d6C%1d)e*HM|R;K-?`ZCO>>Si@xnoLC`yIOW}T@;$-i(>tTqvl>+FW~j4eY?6J^A}cjwaj{Pe<UZ|@4qg);~}~YV~Plb@feDTY@Z_#b2SX*sc5notJ`-$Ne~5j=~NuC>Jfg3E|MR|l$a5yD}`R8aI9>RB%OrKPG?W|5tXEFE~E`oKa^Trx~<B~Th#(Z`vZP1iKOAr-m)90ekx0TA70)yf&@qJ!>GKn#K;-k8P#pOCpnzim$$cnoD||qx0ieDjQ#<~N{S(;5_1Jb;za~iAS=V43Xmj)`nx}dAE#ZF`)&OyouXata<i?bj&+a5?e<9rAM|&xDtvqpiKJt!n~^nE7^DtzfJ_Bd58{9zkn;CO`I&Wem7u4JAD`lA{)p4$2)ci+(8Rnd5J>zuAkLFWB+_-#wm*@PK_WHn#+9QdnLee@i^)9T=ySW4C@e`(Eb%eo<7;JYL{8Fq`a}#lUgSu2#%&ToqI|bFvs_qdDJlb+wsln2f#%c7Km!d@Yye!iV3N9K-*mf2Wb$Z89kr71uPB!3D+-QGe}e57M-WK_c#%FaeD_Iy2qXbM1wC|)VOWN)R4QlnTI{tfo~uCuSX*cUmd93~EOgl7fDe`&e0!D8IxC&p<*IcYIkn(h@wiAx70Ye%wVJ{5tk6NorvMB15JNF&G|bjQ1gvE=+Y1^R7&C9MQV@9)1I(6zLk}%Hg*y#K1|}5=kTkLhK>|}I88h^tM5Bri#1WCU3M)i<qtGLntk5Wir6@9mNYaG*tPezC5FA611D-ZGG9fVT&K^IHC89o%_<cU3=?i(*{yNsouKi|HqC=C~I*YYTXE@7Q>vYDQ*4w7DhB<4wjKdgPooQU|ww!fYrn#)^HZEIjIon};HLPuRvzfj*XE$pZr*T))R$uMfF1wf8?#+19?A6<~H{&dKGtQaQId4{LT-IUdxQn~3+jNJs4c|{O@0}whaHloA+1zP*v-d5=8h4q^_-0!78xtLx5m>|I_sICbWSzCW8T$<o5w|F+&kpD!@Z-2+1H6DODlu017udb%%99GHcILAMD?|k@<cs~u-j!CN#=5ONqF0D-L_J0*(&V{Q4_K@iAp{mGaFD?T?lVLSA2<sq-Q&RW1^AY7HA)p-RV2c`^8Lw0$@eG6?-Y(k+}kv+>onO1rrd<fHmz-3z1pqWJB)$XdvD?tXAmQmq#4^;&Th8znGwN6N<0L0QsLi75{4X->}t-xN0UE!occ9A7&^MFu!;z&gQm)nnk?k66G8v>=pKv1DW=+Xae>jTmOn%Dy6WG@uuQwOt7HXwl&4*glZ4~=BrQSGNlH$io#_|((MpD5DTbiUM;e*Pi*nye<+v^-^z<kCyO+{`NxV47@&L~C>sNNEBn|Tz{)tHa|Ep=W>lSA?>$XbBxurUDeQB;!n90ywL5(GcVP1Mb5E+&`tWu?qKWPj-r!>3xCS8@y0Ko;*1_~0;p~Fs$lI3}GG=(Xx9pgOn&h@s*lX^Hl%W8DgC(aFNJxR%u^r@*Fm7}Y8_4~_3`8s?2)USf7yM7*_$VHzDx1XtF@*JEh<zXAU6e}#TQb~lfN6N8h%s1>~(~(M1ZL!C**42d-o}!%2IIio1=Eg*a#|VwA|HDMeV(d0w%|B3NnE2RS{|yl%HXNj*L`6|6gq31sUY?KRN40Bl_i|YsrqRW^e?CcAc0i8J0smI`q4)_u_<~3!dR^a(lygG1C_<~7Ed?NahibLbv2?7xf6;MI$NXA1IboonffhG}DhCAxLMm`bPDPSG!w*S@AM)P|2Qcy9sa}Wx=^B^2**)Eg+Z!^1Pz>X6#bT|3F;>ZUPS+LJ7dw?$=cn=mBr7cyj7bjVILYBM2F>I4@YI~3+A-YO4QefxF_D6?&U-?f#kd$8qJDk8PL;XUo-3%!@9C;MvkWmjR_5{0t|MtBrD9JWk%ba^%l&*Gzo??Hi@K*L-O5Gz6)g&cU$PWIPLo9X6B3D3(JF;~f9WU`#^k2jGu52a9CeZGMP=EuxJd#-kFeuaU{_{%x>q^><dg2+dnO!`qdn5A+(jz+WaVJGN^4uE-N8S3>*R#2rI%vlr?^M8#HSbmKcr%lzLt2<r$Qg{P#&Ue4Bt@5qM^_ACmyY<mr`g7QM#h29#80k{<7TX08c2$g{qL2Q;2zq@|B}N7#;Ztvrv-1ko+mEY(^0g`Bo{;VM>BxwW}{n#u{f6wL$1bg+ifH%UItsm()27C1KB`%W4_xoM(r#&kaUcQGyBCau|2O<qR+`%P{6FOz6Pc4Vx<}K!G&=<>`G+7?y14B}GuAnFd%G2C~6vm9nuxL9oU)TObdjO>uLGlwjEDI@Oz9+diO|Wf?75?7c9qPh#T&@?}MVH8!Ks;IvF<u*KZHSMwuK6n&&EZh(}0!$C@vARTnit1w74SK~JCLDE8rL=mG^(1&(4Y{rrwO0(<QKc7*==bO_bKj4W!0V|j1S|LI4%XckH_64ZKyOit;l3G?y-sM!w(xTed>j}wv;<|W|^!(&`33&qal(F(96i(%Tn_$O&F&e@-8<q!^PBKfpp0KPDB72u$my<YQSIXp1l(;?lN5K)`1%eo)6v|P!07&(n!}r1-^eYICsOreqkdM?*$RbOy^Zk?8obPkK&-wHJPjqZ-Iyz@$x{S7-@|1>#&Uh+oU}S6=8cxg5p2B2U^C**zkB*EH1rQLDNr9oK&?C}QXr4j;kx)pc$}})&n}LDB$R?n{1dM^!WDE@)CML5tn1FQ#$7Qr`!2yS{7@KB;3?Pi*)@5WI@Zkj-x-G*<fP{_&K4f5EXkfC<1Q@8`Z5NrgiUX#1cI8+^n3Pl*nMjcZ7MGLO7OfULh~R>iS0qsS3a;3_^j1!EwN5jwZk3}$J9KKelGUv;C-t(+Dmlg6Ex9hX<hl^q?ge8PAz3c>m#%nC&qxH4D7`2kzN{oIaW3{LJq9Z*2uVt<wp=p-4Oo<}53G{iuo5-l@1+7-8+acQjbM6|de^Qz(!P`4{>!6ah{6|R*IBEWU&?92wK~<<I=0nb8mA&Sq?UNT^_E-)R3#+$ZAk(`QsUrvIFyp-1ATIc7bSN`G<i%&9*;ULkqA^yNj;S3g(4N31W|?^(BoFqC}hdWAHQ1iQYHTHl*yAk*4*^JrcBCRZtFn~;)sM)6{70#ozD|`iIJ$~Ee^l+l+Ro7uUsnm7g|16{aRbGzqq(1|HWl#xN5HPb6^I*_~;nnfsqU7@Sq1Q%N+RDWz1s1=}zm6U7%go7n^Ks-A4uq4-ChHBQQ)r0Sldj1vJc{VXFqaEr7vjBhVrOA7Zeq)o=zaP8b2-989o*0Ui8?9BKe<I5Iv)d~7m2vg;4=@W5z%BLb7LQu=zwiCX;zwW!v8ltY3ip$a#Jp9+y;=cLt<oG6MT9Q5K)k?$K#np%QXdrC;zp`dWr6^ufiP85oTD&3#>#^r+I0!0<StQRB{BcbHK9fc?xL}j$=#t-n2m-~d{Pvj-y_5-x6Uj8H`q*FmrtJ1}HYU%z#oDlr4s>(q>{G-IUfA(0VF41#%q0;a`104J?IpD#vG_X{#tVo4~MZDZ{fTd+JZiaTj2rM?p7>Qcy8yKz&(E-&Oc=|?*vlMj7U6s+2)jLfd#i5)yA&UFSw}&oNhT0R1>PnW07#Jhd;LPXzKI=ned~UNIWoz}v>av0w8RreZE=xL{t6++~A*=wbwpOf=S*&?T+8LX1iz}IeLkgmDw6CC2lpq{e_)+C}@h+az{iBPX?~;}x5heun(a1a3T6{4lA-Q88HAaH54)!E5Tv{XPSUMGaN0MaJa0bh+qnz}}9%Mvg%V>-hQmt&<8Ir>=d|hi?8N-i;qC68ERJ(2kXEtQ{aTja6#GKCM3JIL+>l9a<eJACv(+fk1u#Mkvi=y-joWrOT7AwMJ1OOBi0D~|9BtS?el1PMd@lX|hRAft%$xr2@*eFR;G^Y?^MwtPD0T37n0t5i2qfKaqC}N?4Tu{Z`7&?$X?F_J2TP~}tUvlT=Vc<@#G>Z%EmOz@=pw@U^%{8lhDozc=hlQ0I|I^2J^6za1wRrJ{(ob1bzG&(wF#5>!%w8hacxPH;cjRUtg*@Ev(1bQ9irX?WY(ktaN4}7TXvC1%-dh$o*SnK!zD9DJ!Jf0=X$y>EM9A7a&?l$oIw2~=3Wx*Q2_r}{Ot1BAh_&j#e)KTVU5bz58Hm^-aLGF?YX^p%Jj4?gllAcG#@fEhLHIl76yZn$!UdWbcS}MJR2Cp<lO!w;Y$Lpl@_q9zCdLLepvzb24S)@oa&@IIGhvJZQLFh|93?^^lr)q@VS@RN0@<h2=AW%}K8Px{?j1R5uB~$!(<TdM=BY_}g;mfMm9R!gviw_f(CgCW#D`)$UGa}1!TXm>fOag`N(wF9DilowGfEs5xo(GZ0dXj+ARiM*;kfyPbw}o>L6x2HlD)Ob=|seQNtNrF0x?!IO<TzB0M-})u@dw;YbJ==FBVs^JPycf%J5XEGv?(HQ`r0J*~Ui2m-b}!jT8?DZna{m`y*wsInAWXlC8sE&f!^|<~er@V>?^3ZQrZ}Ill%_FK19CK0OtJpOdl;VYwbgt_h-akoK{Ha8}AvlNma6jg17BI?7DycojWL-eTFl0H*J_`C}&^pzxN6{Y`U#st#IhGm4kNukVyR(gheOIvFLm7`SK)J*flV*$Bkz7)W>WQYsrWJEq$c?qVOZ4MU;G9Zg90vb?bB3~JqHcVuUy!~LCD!#WbNxQpbbv08|~!uzQtbK%P8ivX!U@vfc@x_pN~h2#tK<dImyWQ=yoY=qAvIjxcom@Hv>@pkCsKhy-P!ytzA125G|ccLN~(LO<0aOa5JTZfkbR76v57Rcc0n(J?IJFBqdB#iHClBgWJkeSg0h3i5{KxRbe6-*hix#dspo<1XRXcv8GZIqfokZ4Q>YBH1wpNP9m@^Yj<B#9NV7{VFiRlFE-HUfA2QNZ{hp;Sw{xIn^O!t@jHV{N+Bc>&xyC1_<T&x;DBrg#)rC4rhcTaCWZ^=bv8mtU~F8EFQ@b6t1C>x}ZaEr!$8+PZOsh9ryUtOaS2JkLDeoZ_#DZxUMh{~TuD#s7zuUq55zNAu>)yWu`y`C_zgIdH52mIBNFfN<t%Y(w0(Uf}_ga<m$3tLHl^_({0I&KVAo3EdU|F@RX?MilIVvrL|6OIUOP`GXzphf;<|a}?6&6G%lE3$ujV5Y{qSnxoarMx@>gS}!-d;IS)cljkJrL-vVJ$EYN#;LO@IOs;&DPVy;uW|{L3G1EYjYEbxdt4c}_$B}fR&6|VlKQ9QWdPBTwqRGMlWN6U$-t}!>v}iW%d|XSXg+U%2TDw>m3h4R81vCw3&hM^8kAi-faBIG%B49>omOixDVK2kyI7P^W*=1kpiw%H$!zE4WsxFBe19aUaz<8;`+7&Iv_K$RlwMWFw6F-eatTJJ6W~C@i9S@uV>1Nb!e2_p9SO((^$uJJGT@E8sAsXw<U^d~Z9(Guyk<}p#eaCh@=9fCj)I-1yo>U+cvw*TyV1ft+qpF0$x(<{&;WMRY1OmdBK*&6p)=_a*o~y)Yn#Fj@8l6z&>H}qyQ3g`}M#8<R>NPi+tj+l|CouuY`@ID3^^U}&A9Q4>@gcw%dNW=6F#L-dRXJf+p%R2Eb|{MK=B7q-i5k-1qny+~PeW?haIa2LMR7lU`z)HcirT=9Ff==u5Q+eSq4Fk;GtFZ6#0=K$AQ}iFeu$b~(A1``<RaPCYN2&`i}p#9)_}2){#|o%p=bakdD>}46zzAyr;_^l_Ft<NUV-}KlpFZ68f=oyM^{F#y~8+J$*F16**{1NMBQfp3Z8v@i0+I7KA1+TeQK;AMA$K+ieC=!5}?t!+yQAPQjw165uu9xL!W>KcdN8GN~+Nejacx8{h4D+YKVx!r41=yx&W@V{R55*oHj-h+=W!7P8WoT8v1mU`A|~ZZ12E%5ir_IFT>TY6)cCWbG@L(1Xz<Pdu9%g6|ztb*`88K;g{yFEb=pkY0V3&kBeVaq2>DY?BKzNegE_1f)<+@0YccEXb{*9DBPJam_fK<?~}6Cp?o+{$exb@JtQRSfiJKTP6a_|*i?gB)pX!}gf?wQq?;tx`WTKWSJu!eaj}|lG7+F`&K;u{C*d$;gUXAb8V=ePcLM~Y1sg-``!ZqTZG#x}Uy-E4V6$?!L0uc=m$Yz2ynG4F+b;`5MGps!dTfLMb?8pMmEc;W&;_mxap*H?5+OA(c1E39O7Ej=5=0sV=>|qDUkW}$JXG>f)exP}x5K8~%*MF0fq}A=phL-rP4rh7{ILB1jfbSD`<(3lu)YAbf>`m##e8TjmdRc|dVurP*eyn02~+*+!!|xp$x4^kQUXwHqqM@V^P3wSOUV+Ei_7cOeW}#6wSMAi*&h8X&6?Lpzq}L%7;46>v}1j8cTcHz8Xw9G@y;nzcD{HBx|4dQ$KPWrl0wL7<|HZF!%{3<F@~-e+q8#lt=$PX(O4xw$9pNOO%R`!ac4EUlP+F4(llw{6AgX*rjxjdD6#r#B`mQ5KZUFp=X=LTHeVi5F-9pB%9GorDWM-w(-NU-Gx#|fdR_N7jCg@H4%f=%8kdwOD1<cFEV-Cb8>4CLas`nTfLMv2u^WabQj1r#kAF2_<S`p91~@Upt74!gfNV*KF90msX#+ci-(B$~2c!{#1T=-I1jOKx2OqV(b7`e&wkXbWf=0yhjYv{ZtvvTfQG_mldjOy&i;bu5fyK&<55gW6O-yFoE3?V4F-v=ESoGWU`qcy7CtTQw00dBRNfIR&;u9`yjc7t0ESiYk%0Vl@MKx-tP0wUAHe04Mz8AElB_WUox94^x{MvO1m{Oea0usE1=4Psdj+DjNtP9E*KGKBI(d`awiHegQ)ZL|MR>H6aDP%ZAcVlmP69L_?DfY{z7uJXxQok*JIBN?~w|HlL2YnIp&9;s4<91vpyL1vaBUg4!M2*~Wp*@}cExzn#lRw2K0^>4@@LsTL+NP&;MaiGTGLS8Tgy9e3kTM8Vs+I*hPtWfq95>qg`K*G<88}9ka({l34=D3Hr*q}#l*5-PKQIbJTtvat%8B5bNl$`}a=)6?@FZ_Q4?t|TLlD_qJYw%^s_ECUbY#huSSKha{~}FPE{Uxt5&~cjmP9K3-vYj#SJRsAvQTwPp(yD<Xsn6C>+L@>Iydi@noU#>BC&*=pxD@<PCIP-`4Jux-E=nW*oG>QCNeVE=iM?-t70=QEhpxQKfu{{d_7MqSW2QP)v#heR_2LXBdj8kgW~#b#li}C=(#Z+M&o&+%)_r!Pn;;VZ#q(cJj5&=4b*2x&zXOi$du)8@lSXeq~fdTI+oTRfIk-lTf8Gg+mB?}I*Bn^4;t;QdcWqd-*~l$=?npGq`HPM0CYR8Z@1sgl*$zlsaQ6S@fpe0*3>z$V=nykNvdkA#a0C_-r51eOwlij3@;fQ#S}cr&|!@f`==M%cc}y30K{ubOqpkc6Q~9HL+YuRK%wnvZg@0Ya*2o0kPPf0X!24&=&~Y@gJ4dek7yi<wDWdK_WS4>#P&p$<wKu*`U**OW<QM&+%tt}Z2*<lLcuE|T^G2+IWQiu_5$~H*xj;1NlBNUd0fSyl?cz+;V3=bBq^`6EJ+r_HA4#mO16c}GXIXj$Z|5MgbIY5jNk<dSzejV<+^f(&u(6rVC9ANE2Q$0QoA{By#3#}`xl3(9_J?{$>i$tHF7bWEb_Bfw*Jp@N5pc>oEQsp{IaEZse{g?eLYe68s&E2`??iVw1={Xt6|Q1-pnNAp>Ta5UvG|gD&A8{xm97kvV;JvA<7F=LdjOV<c^<e2{+x3phieX&=k4K5vx0<N^%mExpJA4DnUZS@D#PU8`i6waBVzY9x~z}Op;!k$_{bO#}J87#BOX?244(+5GKT$r3i?ehihU8MNq=)6>uRg?_@q!7VTE}5K3g(&xs43x2FTo-h~dK(;XB6%sCPBY>fLM&Ebxw`ct^xJVT5T(3Uf4YF4sC1_HXNOcA-jnpAObo05f`p1b|`S9z`ABZLk9tB^FDwq_trhs1P)I}Vw5la!8un6BtyO%)Bim|^Dtm&81lb~2^j4|tjAADdS4fLTveD^k!6QYj}XE``RSjENDY4=b3RS29V_zAQYDVa+Z%3A@Rfk@|!)$Y0F9+H8TPD}-kk_M$@Em8d~OU^L0rRIbIweT|wdW_}0$il%pbnj7ROLO@3{1FqP9=+$iln#MdiVEvYn2vVZK)nB^F89t%^oLsi<2r<~)&na!)<XVt(0ADMg3X5MKpt2ESe!g`e-SR*T30wl{C5JX0ZYyTKXdHBjrheI75YK#UMeQM#sccuDwEv-rr+Abf9YHP?FTohjB5*WF3Xlw?uK28ikf0nKNeX@-rhF~s!osGE_LYnQ9HdjLxaEm;5=r*>IA4!H%6ydLmlprz-FWCOLbx_`9Yr+~(tlmUPs2m!O7m%{hv8bc@ZPLO3<&1P=bz8$BiG1g133Pa808=!g;3{2AMEZNCs%MTKzABynti#ES{kra)BkzrWa6N8zssSzGx8K+4BYuLTb!a*GFtZtRocUKoW@t;wC5&82}prbV?E;Gdb<!T8sEep=o!U7tiH<XmHuW#T0J31mavDYwXb>9(S-Hhc7b6k_ftKt_ArGk^%3T-EBdk6B<e~I<!XIb0(J)<uIfpuoKH?m2dh;VH7oifrBl<8iYKX-tsNvSl<BAUw?tO@E|>`Zmgw%oIGh%-&EWVTeNkheNB_O!nWw8GQ@{)yD@9F8ybztVC>isW?Xy790yI1Y0GWpKH8CK(Zh9!aKc6nCG+WK$_XRWB<XNA3GK|jq?^nblU2+)votYF&>m6<Aw9l5a)4EZ)-pB9*wm!hURDevE1rB6IL*RQ{QSb4Mjr|3O=qDm?e2PFnDDvKVV19Qww>qI(ZSM5Y29=UWcv`{$AOFRo(^(^YnISI#S5n?=5D!x*M@vRH)MBIZF>hn%Dw9P4MFo`jjm#zkM}|mypzbfj_+p&26x~a0sG9$B%>_N6vQY!oPMj#Vg9v;J8o_PAe|)})*8*bF$wbm><Yo1iIILlGrnE$t0zH)Y>V?08Abj>qeh{9h$9R?8dOe%MwT`^&BNKNt!1dk4pL-f{?>WW|49-DM(~II{4Sh+xr@RGm`U0WAGC=7|<ay2V7lBqoAOMB}z<s&@^%OSL6ErshvtTQPR`<c-$MRn!Dwupweu*Y1xf;64KSovTWH6&&?VBK)1W=Ine00k(G$^z{VcbrS>ix%l=8br=<)Y}Dlnb3$lVtrH!w*O2GCC>}4H;OGO|$+O$L_Gl;IkmZAF31LZ6O{S;L-6Zx}-{(NWS5sSQ{}L{Es^wj7OOsRdoU@8Jv8p_gAMFo_X0>(X+^|#jGyhV`bwZ=d!Vy-fnnT5aI9rj~EO#-CjE5KkrTL9XI1f&yaiHH_^Sl^u`sXg^vO*GDuBWw@pKq-GPf-&{(HcovAGiMRmH&k)pBBqi46?o?eSjZ7qw-AYLO=8UGqnA|*^vUj|zX6%TqpD)&zxkmM<WQ}lQ(Bf59hI{Xq2VUORV9MMCz4_4s&sKJAm59-0IEFt)?Q}1n-{vPEYpM^!}S49X0#5SwCBD!K=f!M1=Cx=G+8#K57#B=}`!OCUK0Xv66nJdh1IjLycc`q)@l&)I+9a-6eg_u>s6f|Fjys11dViZwnPo<{wF(tt%h44RN<vCzog-ly+2`dv*#p$e-0>eW-p#bli>+4W8Z9Ra2+EE?X2h_9x2p#uQgSl~gWF_!?bUkjF-n>GVf`Q`O@yCH0j$WDX2PRrgq`xbrFiVjZLi^Mc@tSiSnLW<^$E(43d38y*Q>KY^*@Gl&XV2fZ^z?bzu6@78PgZq}X3bne04(T|d1yIpk0>-;sW`#$c95_ARzl73%6`oP?d+IUPI(;6H+YF#{Owg?xEN6S)Uf&W&G?DlJ;Wdlhm#^q8d?dwm`=P*@~z`0p^E3)QH1D`l7p_PugD}yC;AbH5;n!(nOX*k!qx+EBgsa#gpr^wl6PE{`!vH*#*sD_=E`iRMlYC#&OxvXBGA)OW43EiK%DUvusE&WYAn~mV_U8jAbiYS86<BoEb_7P>bvMbH-+#lp)(h|m<4<4h24iKD?_t-vT5L&%}uyPKdH&o?g&T61@Ud0!17srkrCYS3@KD7O$qC)yxg1Pzs6=RGnH^V?L8m8m_@z;9)YaEydbI4ouYmNv%nc<*S6x^8gkeH|6vmYG`W)LR7b<DqC|GUy&Nv&>nZp6r%Qy8{9UytC0Ht~O?hJ1ip4LL99XGkkt!vgYy0+|i7!eqZ4eQ1HQ0>c7kACB@XW%~Ic)f-)w_#snKW^!NZi((5KRt~>tqlebz>ak+f2VsH}}-+Zk!$U<(dA3r8*RyjR@E4!c63ivW{y^V<9>f>w*f!z>p5dam@K@2U$i{Jvx_Wn(_hl5uaG}<8&dFM!Wdi`}=Rlu)VG43|eJOcjX}^TB5k@Ivon)9hSogW*JyE2?#5s7!(7458EUYp_x<|xX8f{v4EiJfC_hoEA5xH)at=p1Bs@hY=PJ6J@X6K&M!>NqPSg<v>k|9bxOuUp|rT$Y<Q-<)cN~MlPb=3a0F=*XfmtxPz&x0U|!xfA6auqOB};wx9Aq3e8A(Kw&n}JGDdrmEVo(Xqd=2_<1&1ykl}R3^G<cihg*RO_cE!xBy@efY8*f}0W*rw%XN__``dfiK+|DJzd#uOP^kr8Y-rR^I_SC1lCm;C^p*R1#N<K^V+UULCU`X})Adisu+fj5+Qknz*GMp-7!{x@%z9_pM6q&VY|j4cA1{+8o_~%_^mgU0a~AggFli-N*7tr8BA^ctn}IL(0RuHGbRliHz1;IHSkFpW@bQaooXrvJs3I7c(>@weYSVS|<!zz5bVgS<QWvDSC6Pkb09T&C+ZdMxh%+N38_+--S^tzbBlS~f4a>qaH;M0A?-3x*z#8i?*Y;{#wg`ZlTw<0&sbygv_dAKJ0HJEIIq83msv{XS60c)nGLE%3f%mZD+f7nU4LyJ1A%&_%Wcpfm#V#a;Fvq6H7Xwf;YNh!)&x8<z?P-%U+9>j&{nB<J*EUxwGeWMiAXWuwO%XI$D%6X~F!<YyIyCbv9Rkhoj{F%PfEN#8s)W#)7>o53_Qj)=VM#l`z`eko>`7?yGzRmGk#Xu%BiR;!HOPh@YX(odBG#O3h)E&E)0=nOtS}Qk;*HkaFG%Wxwg72pYaOk5>CFP0sknN35V;Q{FzkDOOIR)G5Xy;{r-A=q9G)~4C(N1<Cc+F2&XE4gNbIlP#n<J>%N3I))?#9=<ge4=){s+1wQ_Y<XVH8qsYI1KnQvpujkOE1z%*S~rK3sO{ZqS*)2k@ac#85Wg0`tH?x-Go0a<F*!xueYcK*L=|30X)<5C>qql_M);-&4>JO*}4k{Vm`>a}}2`rbi1#DRbx40VF^$AzyADb{#-0tQ!|iRh;opdBp8$ZdL1N_@XfQyj$j&m!+g1fNk?gsqg5-Z>s^js3EHZMGM3%0y<#J((YS6&3K1Ta(&rL^xi(y4S@Z@Ei1zaXssDs?$9o9pLr0>Z)a|Qn13t+Xa*uM$?PNszl^G7mXSWa?1p^3o!!p+7eCV;i?JcFLL37V7i{YIJ#Fag}#T<H!&emk}&;fYL9$hsWjQwQSdwqy!IVZeIA`YqD6(+E+3k5D@~Jo0ZH=tND#7E^0Ih(a1})!_}u7@Zo@kKCM>L#$1L~^*SKL=!1h_d<iYG}t=GXQB9(3iX!*7CS9Fx_+0t1#ScjRMd4(`78-PbgJ>`g9RRVlO*o2c=3y#I={LYcJTsF0kPC$%NIPWb=Q?QswhNDs(3K%(RC~in7F<gJ5lxPnu-~u1^{S(s(|D)BrsmPiwLx(TszB$%48<y`jyepz00Ea~Q!WPj5eFX{9YMl6kRt~2Th+~DoEFf-?A+zFNau%_^P8+}07Ay<a($}Zux1LHv;R5-1r4g6PIsXSgv^%PW2lTn+`SX)(NClU8{M<$}fhtP45Ibg>4~|Xwxn)X*2VfbRgz;Y}FQG2@zXGelvsFpYap<9$2_8!zA+Tm1eI}(>qVo~xEd*Q}>Il=A;Q089f#RaexGNQrKC?8%;CzQ~ZqIXg;T3%Pv97FPaQkQ2>zSay*%Q}0Lv=AK>C$GW<%l7*BG!mX0LfgL9m{4FNU;N6K@|@`U#X;#O2!pFM6;OXYQt;x1|AX!D&bX--@hNw=4!PfFW<J3|LMy&xkN5uL+>o|nF!F{qnT|_A-~$c{49tG_77)y91<!G1zuxS({=Jb=@^1|vjL3*_H{I^TsaE;J$WZhtP)$<Pz#OXb<aoehpu?^v*;zPl^lWp@M)&%3eNFJ&)>`QaKJj#rcHG1-Y(fT8Y8aI^5BeM<LG$w;j3VnRID)cfZ_i)TZe0OfU!8(t9ECzli3xQcX#b;0z`tYA1~7pV%OvP1B@_rL>rcU9gyHUfiEAFXo&-DU5;a!YvZEYH24R6$!~=4zAsVP>kd!~11~Zi7+n5Z-9VU3xJexi$V3NX^Y~3*i|H5yW4#M}7@3nf56I3J(Rav@0`QNgeC8ZRGLIAji5D^;iilsCzV=)t-Qyo<PEL9bo2VmaNKI2!oXS*?M+~X3J*#))E8C`E%&b;yi>Nf|js_u9cDnqRtWO7j!#JNXz{p2Gy6gmOP*CWMlgElObMogWBQ^F2qST2r&vnrpM~}T%9yn7V@hd4glQlu<BlmxObyFN9WcPlS!0@GpFB3;v6ZU*(^57wM?0du?YW}#C_YM?e;w|Fo$9K4+R{ofdlP$iOA1e?iGgLByhAf_hQD#U}MwQFaQ)WM4<i6r&wf)?BxW6=sn_33@X)UoNNX?48Zj7r}*3Lf&A6%Psi#sQH1+;lj36mX-B~Fi0iqLJ%)khUsD8Ly2<v99)JBZWMHj@LfNit}(+BR1mRGF$t9e`axNyqc@&c`YDlw(Si9NP)fk%$mxu3e0YF7*L1vd|$(_jcL&<p^V^`fLz$Pa8#V(m!4=(+(Lyr0T(W45oB$`AqCDmmz2rI$8GFHZr2$7@`3QUfajQ<wT0kq}JZOWKy(O33-PFanHW@-*8e0BYm?|K=oBpK6C|01Sm*UF%tf8jQYe6b~8MkY#?gQ*baSHX<gI<cbVeA*Mrz;MVVo@HD-hoA+&8$;sRx|aZLQTlQ7^5iaH?j(LwzL^QCCnXV2lQ2Bsf~e_snUd?^UEbzBhSZJC)iG$61nP6DNgt}7YaZhl}BzU&)C=*yPKYTJ}0G~^*E<A48x2e#zBhR-&nyz?i3j&K`nsb(l4*`mIYA4R<yGs+B!3I$wBucrsF57$bhPa-mgae^=?+FI5Jl2pM=R_sO|MzRYch31pdiKb9#%}IIQ_M^m?vtv1<P2qM13%;3S!xW$E<v$2gApyfqX;0-rOH!h;?7O4Xhe~ANzy8UfJhT?dqLhTtcMx;vvB?#CW+I7w$_T*AE)I^+;PiTj0-C;|0W2>A^DT$MTab$Sk~|hw@%t^AX8&*1?5{beyofOB1sio^(7CEFlzetZ|C7Zo<J5HtnK5i~{leHT;NI~ZSWlV~jj1T1sF<&yLn)E`UFC+<d<KNIBR1rA3}f=3oxSp>CV?4yeidigP=Wn>W1LY`A1(5xaf^)@>Q?|>4}wKDN#V`xZ%)<0Ms;4K8l4KC(UAzCgJs^?%AiH5st&FeLv|FefQ<$t!sFnQRnU6DZx7v{49N9!g3<qL>}$vvDEbjxt9ZUjn<dFgGz}(FcW?_4Ypycmfw3n<<X^DJF6_^f^RRrf!BlEt#UJi7(<vl&1S5V-c_%VUVHb#n7u3<1b!qCL!pF#tG1m1v)H_%Lw>kL?6JGcu6kRr?4!B&V#Wu))O#A}w<T`D+ok-?w3=mh91T$gj1vOQ@DiJy(fnksFhv)--W$&0Z9sS4+M-to>_wsV#1Mg!g>i^3rL@gq&6Up2~5l*8xUm!<3;y)IVtZhD<|Gyo%nUlyzFA-&^{Kz0Sj5$iAq35-lHw=LbI0>Mw^9T3&2$4N>8?LBAQS@t@2`scVvAEBDywu)B9*_>*&u^g2FGRRwIAQHQ^k;gBtGG{FFFV>6co3eL=zMefIT}oEigDqPw2Dxc_~4`BUn6+&eue?aKB%^#nWg>~bz|t^2tx~xu@VHZdj?l$XKkSO)hJIyP`POV#F)((W4WGbU8o;!w31$NxoVx0ZUBTD+~JNy*LF2s!qQ&SmvE56<cXDBiK=5)0IYS&k-XJL06<D;13>q3;Q2(g>~0GD0T37u6Zn%^+vueOj42ZKtIRKO3(jB>BzP8>T1#y~xnAwamkO1(U0`Z_qk2I_2r9TPns}NzqJ~SOH*q6nR=djse>yWP{n^LmQ^WVq0SoV7woPS{-wKD(&<d;cCt#q3C%(LaI2mF+ID0T;R97amz;Pb$Ao7BKP?lCqX2O8KJhci+<6Mz6ksy%R1~WVFg+5Fsf(;exf})-oTe3^_y!;1n4_Ww$yQE}W_7oh-KT1kB7EAm6!F$BF(IKU^Z$tJ$wfjE)N4j6|w6l$p<U!S({Bm)rV;u&Bm=x5^;VPL{OVko!{PI;pt_>V-?k2^e73JE+3GFq2aLp9Vkm!%{TfN+D0c^ttPNPLOUU)}GF|`ZdaoZBt1>Hb^?IHdNkj?o&{Ade2Y;*Q}`6)vAq)i|V2`ud_0wI+k`?xIHIU9M{gpVUUSV?0UMq4-*1@N=XGx;9@4<dHtN5VG2PsqKcYT$&#00k5dKgZ{#KbH3zZM$<EY7f-daO2r9D8X0<U1ewERa0DHu__m37|BzuAlw>}AQ6nb-VC7zVV|Nz;>qrjan)3AV#}Iace|Iszbr<9V&9aNK0aX9^O?AYaP}c^(%S=wYMm3FyyK!16A3v*gR5l14U?C(^e2t4p|nP!uzk$(AFyMq4y#K#_w1o%Fck9rGbtu>!>D$uXo#PPe_BA9YE%-Dq=2ni8GwMou6O+SVCGK%Y_eF0UbS3t9@f}~tCJ85iERNAMi<%w)!8IbQrgM^<q@VpUK(&<427deg$kigLOkpvkId_Z3<#<b94Pg1t~}%X{PEs9WM$COGgmyeGnxtdgT2}h5Ck0Fxya39k`_ku=4Xc4fGUXX#(CYLR}#<nKhUx`i>1|QR>vR+5!k<aX|A48tdRDYUvM1Hvofz#00bdpe2PFf9j%#OXs@$BrdPvmxCdS-%esf=|EOMVIg?3VDDn>M7yh`r`h>^rG2;g8Z4F<210h&5O>vXXX2+bJ0vJcP=m_esJRtdpf!K)%nD@{0PV<PhAyr(?Hx8h-p`L4~t+qmCeQ=Exm(;U1ogyK@ldal<44(3NfCqLiedAwWCL6IgX${3l2{QjpKNki;<q!d<1~vj<ky1~O740rq!njRTH_jDaf{Zv8x>#yBO`8x<lz~{=d9$0hBu}pN_!>O}dVQkXcPw#U(-NF~4RLHNL|Z6lT=n(hel7_{T>r)ipqq|M)^3y<aIF!9!~1C1X9li??~0ZuwRzc>^G-3w8Nd}5n1hfxRXz0NEw>j0eQ#fC3xk5CNCFPP48!8wXc|V=jwhuFIbKQaNPl@!Jajf(%r;L>65>A&k8Yoa5<)Bkro$lQ_u`Znk6!q;4#)uejh$0e!BbLC4^yA((hf7FAkH~=Rd4SB$Da<B*3-{QvCDz}yOIis?<Z9fjmHv0O4v&hv!j^3gP4_0+*ECI3=t_3oG+BtHh7h{jZu&PWuJORS)R@FDT_gvotun!ROL_s?|mXm{8XSI_WfH`MVj^j<^f2IChO*>Ub&I98+VRV+ER!O>z7q%+!kzbRO?%h@(>C=ckA8|1K4=I{>Sp7U-wY(!;#5hEcl+w5+$Fj`h%^`+5RqI&B5b0j>7SR3aPJ`(|ql@`x>~5iq6)7-MQGfY}oE;Ut~qC1Iy`JB(2-?aLD;vLJY-Y5$7CkRV5;fwjmCM>i-<y9Oy^xfQ%LS+?mCZ*^bD0f+l62bEeTQFTqq)UwNpUCVie8{{Py{_l(%taj&N{+}=V@q<n_b6M#3*w!Vvvm5K4P`LAsR4n!r}cuU5H9@VuyQeqa2Ae^j={W#Zd<WzyPFnd~2noof_XmN5i2Xt=5tMc>I2&piTc<fR=w2!j-y89!6$$?1m_-&Wm%Ii+OJ)-=eRHOqmY-;L_q>$mBpa|#ou?<74{L0v-ZE`lKs^H(3!Y;~m_f$B4F&mEOJ8GEDwI8d*K52L;Y@-HF5FjT~q90l$3UUsCXnF2gqpVo`n7iiB0=NbGtHM3=Q$xv$AX6a>$AY$XO9U+0>-cSM)>lvj@w>>F<*TX|B46-fd^L5<^3oKQzLQud(cDx<@5JnkUqm1p8=T~Mt*UmH?6s!;9peo#J0uM+ImK5{>%6G)GWF&Z2++WumDIX);akJo3s96`ZGVP0!~`$E@EAzBnSf|Yfi1g-8VOofLL+y1SJWoD^)NpbzpIoE7jq{>AYd&CH}2JB?d?-{4(J(yBC_7AbRa_+g;mfayyctoziP6-NUPZ(HNo-!9+Qb6_@`4EPCWmxDa$B&R3u`tnn1Dl#-BQ!Ks;P|5fYNn%Z^0HY|;z>Gak*b2LwZlO=x~D3Y6O=gW$Jg`J}<dSjnQIt8L^<0YJISEML7z>9iYckm>WlWiEY$d%G6Dr4$e~@NnNt*W|-_wNiE$?r_nT9tz;K-^a)636t!!Da4})2La%EXkx5nh4!wHl9zI9r{^nTHCqnGQMw!<EP*!}AHu8lLJY+g-t6+gPY~dfBT1`(f(eh48!MVGV2^|q$Oxs`jrcW2`NnpJ{>2!&4i$wO6l+l?I(d7b1#05O9D*g4^6tnVH|JJsj*>L!QSy#~F0xEla}_mO{PvxHfqty3a5gmiH`@t5YTie)WshO+=)#8VMlA+n9-uIL>dc!=+QMh1(I(G~<gN{EE^f&aH4(OTb1h*fG&X_Lgd`NQ0$*@U%L<XUw*1!=OQ{c*mjIjS4@ecP##zy`F7DJje0YZBO0o;JSW0s)_H-}mN@1jMp<&#eZuKp~UVU(Z_IpR>j#<xWsOY*YB*%Yna`iQCaG1<cX%DtGkuhVFGa^20g7c_1(p!6u8-~7phFwm;G70vwLbYlqdK!U`^^U}?T7(TEVjn>|c=1ZocrH34yvzl4^M)cmm8LAt`@T*Y+{?(#L2X-0C?^6mX-7c{L%}^kc-?iIcKTopKEycZuORnRG_m<`ThBh|rCf;|3$25i?7H+T*@m?=!T1U(?$8xCXqbMFon*+A?$w?ue4guQpUxEmz>v!RX7XHNXx~XzN%_=8I4<4jHfa>ozePJw?AN4%QUsZnh+YfelW%wXa!up>4)NaL&u){X$6XRb^$Og~nw#b^jXclQf(f<xQoEw4UV6lAIn`a#u#04R1BV}i2*^sVweU9tSyygTA?6ON!)FlVSpSsFOjNBtIF`GAvxlKAJm21FFjhpOajfBGFxcSnzcJwlSi{#!%1>>e^SKX!is8(C%8h5`76R7Qt_{gD{)mg$I_(NoTA%;T>_W=~=&CuY^Wsen;ggD@q(igpMbWQ$CA&0Zj}aVW+amC+r%(2PC}Lf{7NwK4U|5u$WN2J79c7AjLS@lnRD#KnuG$h2sc?S7Xz1G+y0x;pH(x(VkjtnMcGLCyd<(VCAh}_R-)DNu>N`0Wt7vq8_;ZsOT_DB{k?F6wF+lk`OIIE~R9ZsKmFwC;f#9<UW3o_&yfkZ_3%KhO=&Z{eCiosaJ_Fi`9x|M4;mXVL+>@q27!z2F@`8w6@x>A8pqTCV`>pa4JXr?lz)uzCQV=@_NIcT{6Vy@bZ+%!ZKjSHTqm7Obyc+P_eum=5X}qhyRD7UxTGnJadtN1wXH9cpn7BE4)?TLe?0c&NXKoXaD{p970LxUrfDtMMJ>-%|1*Bb;g{lP9^<{4>KLxW%p9uwwE^+(?o>2yKc2o<wlpCqtfrzZcH8^82PP$ck3+8%(nr}*P5MmKCLsXI?BEi~2Yj)iTIuNuq-_{hyIL%BM>P#VN^t$Qc#%C-VP~=APH%Yu2pV5{!V2RUn5mK&{1rb;BkKOI=3Edv0C{ZFTpS3LIpQDSwugmYp@p5==S(?Q8K27m^&uZ8xNh#O|_#=*Op67M^XJJ{l#zq^R6)U57{NCQ^K1dBHy20uYPm~9BEF8(!>;CFP&svrEcISl0QBzB$(RS^QPM%NYZp%%7u7|u9(2=HV4@rwuP<IylPedW1{~+d#aehhw1Pluh%y+UdRZy%>Sni)VG{GG~A>i1x0I0?J+=0&^cejGoGTX$|u{BmX4tFKBi0P7)y6*xIe-_nOpnNF)LJVliRHJUvHUwC}dI3io#)3466GZ6Qq+5<<p#azSQ1zi<gp`oAwn(mpEttZ~@BqTGEF9>bV#B3Iv3kE*VV|`lRJ*18Ms&ztZ7OmAD7Jv;Y?94IsN{&SkrgEbGx6z(K^XW)0#i8B$~!O#bkWBogw)E55|(4hN!M!~XVSTA0#G9rW@#1Df9c<D>cXq4yd<GKddzTCW7xLnI^v1Hp+3esPl_I(i&H*B6mFCF8x%(qj9egsUWw9A4nL%M{{`5dWrItEj@o1ozJqS|KQ@W5Ao%ua!*eFL3TfynEybcDaT)VB7!A@Sd-KtDM`5q#8Y~fbJB6y+6sb9HN?$B0B+s169Z+a)z+6|*QYIplvjM6Wxte;{XMG0p^7&GS1lTc$wKdq3=k5I!rs&Hyh8gE{Fr`ytFsK*yOvxw_ATqBL*Xc-;-nxB;Vnat&8C=L<ArUmTI!#|{*feb(8gVoqPbNz>mnYLdUWvxy<+upYzI?^T<v@SycF!K&A&b=knJMQuReWAS{Xe%%v0=!|=WQ#+n9CT=Z!<qy&Fa>AaJ-cr&v6)go+TqOZhFKpJ`zRj-KPgT0l;90i-iGc*xFR9P@)<dB=nYo0cmC4SKgh!S}AqfO=Pur5#ZeO9E8l5LH)x>O3sp%BL4#k!<g7huE)Bh8k75fCkqd+rYO$L5yBi%xLyjkmf)$o#!!#4LXoZ7-~x=-T}MHw9)#(d^-alKugmC~+FUtwwcJOUy}4GcD<b4Fz&<VxvMk{3O}&&JLlQl}O3=iQc>7S`BYT9GM-a1Ift*Q<|G(IS*<{O*`ea)qttQ(%KH=y<J>Gc$yLG{3KOMe!v|~jV048!TB{19xt$eTWZ4WDl-dqVEVi;u7e_*nyPf>(yCK49`$Q;eR;R@tL633;2V4IQiX(m<$*K4<q@x`X9T&}Qwko;@EM>p$cuC8&LNB$RxlNy<|Dx@GCG_1##i{*}4Pk0dGqR;5ueM#o2(hS74#D>{o>G-(CuzMU{4g#2vg65OmvZH6MKQx_Ap--k3SCB}E1r9?f7`5dvu*M4ZW)F3RGIS{8>Wk)Q<01-wguxE>hVcTIK?la;3gpZf!s!_NCYNsJYo@JUztVtis{Q_xu-dV&YVgS68*tzA#`;DELT;*5ldRTlQnG9Yk_E2JBT<EG;5rOg?5l6Ua}D9X{2YRk&4+{?Dw|pnblQ=q{L!)qxNvUttwPj&5@#CYAbn*+#u^t`Uc??5AT-h$<RibOWEJlqSnr(JMskO`lemuLl>eg&gD_WGlj1FBZy;CiybTbQ^v1Yvj600q*{78^cnGwl>L8KV-J@qqbBpOJo4edtnjN}8NOgDaloYa;k`bMcK9c5t>oBQ|IgQ>`@xi!WW>HVy&5m1bN%XDUwD+K!Dqx>t-DhojE6wk}&)%Z`_N8eGl~|!-jbmge(tYw<q9|M#$+OqK0w~-74)osA6yg7)({!wL|B4Hk4dqpPuzV0VO-RqoR79m~sm!sko_+r&xAl$Pz}P}1+i*p!EP;)pygZm`#IuWJ)TO5u{V*bM7vW!+J)qshuH!&N%6;#3yrtpBefX1DI&Bk?_6njEe*V=Ma7fuQoF1o78Hr1+Gxl(3bIMrUd{ZiBG)QY|zzay`g29qh3<NTeSWhnC>BP?h0`DcGl!7NHI&WB@4gw&MqC7xiPXGbpRx8I6w-Mx=N{fBw`?j6uGou{+G_5b74r)v;Sr`!j_i$bFi~!qDpjiuAylhI#;zG$t-r%aa3Ify|XRN4=J~jE);%)V=l|zgPtNVaiaihW^!@i4g?$Kde{GmF4{4}2G!;U(7TwkhrR(&wAMHcCgv|vUI>Q9iba&;CHa4`NtwEPX%9%{#603qAFO@8c7+NOjdG9KoW1)PR>N6KtFMvejGFY)2CZcMEB2yp(nk9>5=diB<rF5v(i1=n12PV`*Xj+hdh6-QM|n=%Vb$k#g2taS}c<G9PbbYMzKeF?I=T&Qe-uop^DM`M@r?}|hSy<-$@K1C{F8tt`8cK#YR#OJXAtN&U_eadZPgjYp#lE&BjTCW!58!MvG=){Pg*W08CJIG2Gb#hC3kF8MbkQkY?Q%7yzM%B{^*SRW7DAS5)t*;!K#@#UD0#XR<%{Z86o$0`XG6tjfu!1=cb71jc9k^~c#;hZK`Jl(li#mA{xvLO+zq=DS2kODug41X4^psLmC8AMfm^^P^7kw%UfU2)NVsnH~Q<}>AX1Z@um8c@(f^HVkmKDPUom?M&KPv_m^>w1u1jWaC+%C(>AvC^>PBJ4`_H%e-$m@W`jJloO(kLlu_lMd{cjdZ6c^3lo=`HJR2d&x>x=GxeYFT``Ev<NT$MXGIP)>Hq0CD<3_sMS5OFsX^#^*2siUOw>{UIe+n6WP#^t2X^HR#f8j5B3Tz+iBrGzOE=Xty#)|D#X~2Eja>sr?&ZWb*1Ipc|sG9CUU?C8c{DLxhQ<%rOZ%O)s6?f0b$M)(?qN&HcoDcBWdKb{fQr-3~Zp@cvaZRPOfmh2lk7GhKTpp=?WR{CBK0nR5wLbwn+iY(rz^mYNNEY3I&MZQ?e8@~?X`EO+LkH9%djoXnOw*lDZcs&s;l@r42YlF|lmoQN`C!NdzN-dp*R%M}faoA$<Fs$-aNcER2zO4Dq?RRrR?o3*r)H_DZ79B^<joXfz8CD!a3ycCfA1)EE@dt(z!B~4cH)W#t#l4Gw$+}g+U3g8~#&7fP*`m?+%BU5(G2i2+y+Tr3OS(mM*M;8s@enfr>a1m}C$J_w{y^yAe+Vuvxb3KX<K#E3*2wVUL|KA5g$5_9!VIPz;X;PMt_5*o!qsa7E!vxyw=crNbt=8^@pZ;+xyOxvT4N?BKIHQG$lM9Nezsv|`_CXM4C<P2mMfo|3szTHH!eB>aalvq;spX3TsGY%!?IRBRT9;o0fnQK}R_jjROGZZqII<YGULRU9BLWpq`(Z$uVOsePFZ%(BA^wJ=TVvLD0UWjAkh0W2=}vJiYPHBIO%sngG$l#6EpdVEf{{Rc_@8GU4o^nR3P+|UB|>2@X?4(3g|#5e8%!|HmZTdL$(j&0CSE|%|Du2^J$4o@%bn~gL?z}$^bZUfs{m-CI9d$7%n_FDCODJQE<wkVrzh}WR0@})``OfwMg6c9U69J5SG2bt_e3XU!;EbwXMSXeC_S6jFfanO#%=7b9M!FUyQ>8y#43o4>L*-~ZpPRq5k2=~&4ww1_2<{HA^`%%L5^Li!;Bv)<e#EE-S8>ks#VfjK=>7(kA%%DK`lt(#)?=3Kyd?(pmeYl`s8Me41fIAJ0XY}m$fp{fN;2hs*43zL!9~F4K#<3a{~JbsM_gh1yZjYP}Me(ekh_1Qp<hH32FjNY9Z|0M5YSD4Id>s$oyh&ikO6Q8)0kur$Sae$e{;dD~m98oKmj!Z#<FJBFnS&DQSUAxFVe)I@%->W<SJ`9OQa+l=-_#Q)=uYAq;@QvTGRLY#lO{z(Ac~jg@-va<2b~@<*}}55AS$!I=S^=loy{(fLQD*lw}uinZ*6AXf~N=V3lc?3O@#W+H!rD`(HwB01)tVvXwTJ-}4Z3z?>s;uz#6YOw+eFwM(h%~8_>#+f!w9HZ%Ko;)nd1!cz57-i)K8y_7srrcN`lPH#=z5NNY;SYL81}UJ%zv$aQY;jeP;a_?Nomp(uJRObqi4$!v$zcp{<v0(Ds|%mr&+@A70}1K<!c#FbkX$;@TX7SMaz0wj&cIkaOS)_&Cwf@ne|;u9<YhX(&*SOCW@@&=lIwLLn`HkDH4C%jYP=vNs>%;fRFN1>@r@Q%jO0Wl1UsOY^;O8CDMATcH`GS#P|i*4Ka+EryO%$SM8pt;{T{%#yh}E~FqTEXLxI5Jz0L~X!y8!QCumOgW9%7ZLdGi*u_-K0-=GNeF?qZ=OZO0770G@6mOtqL0bBtDg=MxcPqNqs9Q%&wG1?6c6+@GNUU&6mZbmEzxL|pap?0o%J84DRE9%X$dmk%x48m#c^0xdu#JM>X!`Ezgl9Xu)9)4R?`!v9oyo{6IWp?1P&b!2P7B`S@)ELNfT^3DcfyAOHu5`#wKtx1o?nfjEsZ?|q@D)|V98YnA%@05fhEX~buItB>{Guc&LBy1w;&CWlPmPv@;9{FqhYsH#w->Ouz!bpC)nTtgu2p8k<shTsvmKxec^w0sN_!uU9vbfwt4xvLY%0cFV6;ZyQvFlW=`2h&J?11X(%h*dZKN)~8OyrQ%O0zO!uQ-N<5fR~GAj;yOFiT(eiS|9JdSVEGSn4x_m#2EF^JOhoXAcA80$*_la-$ym(bIxS&kP=;&xiN+-sb&j?IR*#w(4rcJigKj+c=rY6P>%gv&v>6fQJQ1};H!y_?hYZ@Y3hP!Dv939uqbOA_$D^2+VnH?EP+W?>OX6sD8IY+gl@<oTC=>_%K3-mJCfHzCOQm?jBq!`y2SJ|x?~(70uy#q*`?tnxg)qQwT|3Ia?`0#64=Ahph=^XHp&Rh0^rFm-hMYwdx;6+8BQ-#UX72g8^$Jk#tk64%a%@3U7(@1?*dg>)PS3wwUWiEtv*zz2W7+Nft13QCjJjNA>J`<OKtHMVy`n7QIB@^b9Cmg&ZXvs{1drvyzK8#8@qoZ#Tq2jn)Q=y}L=&}m9VmSr!?nyi;r3_hJF=fP1^*a`Lp%>)#RQ*DHA)Kh_)?ARO3kq&ooiXUrijR1+;jQU?Qgp=M+o0_oOg9}$48Iwo6qzi~$z?iQyK&ts;$pC=wvLBPMwOFE(^#21K?0RBBfmUD{oh}sD!}natB;j*pT?|aY95juUqa@PaLYNh2=1~Q2oc1KN!Cp)_#04);R7gf|a7vxHCU7F<W@_bH1}<lsff)&2!)HOZqfih|JRehXCr|Dqd_aW>#4l=vMhNwuRvIN8eJ8CUSxG2bl=|J*iYXA<$PW%1a&X_D4@wlO6Xi6cSZl-TTQ&L0*m9m-tnjg#aogp~CnNk-D>s!UcFj%*aH?Obe$F`)1LL(9AW+d<2xM=&ozoeO;~A@A>CB~9W~hzMBa3*+Nf{aT14@Qqapijxev<t4(*aiGx1#79=;!QA@Uw3&L&|4rJKdlK!a?OZG#JOkhEz+)Z}Dkm2L+1V1fM(2^G|f^aBNLpE!ssU-qv=e68n_)gH5iYuHCLZ?lol-Tg<0Tq`%kTmul^SNFfKklahdg37dput}7^~D*kGzORs0rJ|@%TFy7}0R*Pqc$80ek#i6N+Bb}HgU^+BLrZea|Nv;IBjiW(Vo=y<dRe#Cc=B-epXBe*kwu*Tu?~G!&E9R_N#b%=R;P4Eg9w>{IU)MiU9JlsPKv9UN9VPpynVXCeTxc*Q`j@LiEW-WKMRoHrkkd3f7grvixaI<X5nN_V|Bf)aIucJ&NqeYMelXh2AZ+(#5iAxo{pwH&*Yw34OI&CNFyGEYf6>rm;Ffc<@Yev=Luj44?JkZe!=Tyu>nCRj-X^MEAjrCS1WhsHNY*mO97q{BXvlnWcx-9J7b7qNV^z3m(S8dx0(`SXsE*ZkdrM$Ssiyr&3}zt*<iLtv`6<>W;4Z!Ofs|<Osz8|U@{uW_<X(k`B;@1X75PX{{YUwHV7rY+?G2GKbvHWJBD<|iV{Q066i}8btwkbbOb}X3VB(kvawivMMO)?g)>iKaUb)uziX!Re><r+_<VwyRTq=`#HR0&7v(?zOL<i6#bvCdALQ!Bk3@1O!8S8`8SM7)y@Gx-{>lHklDfL27i16@zkbxde$r4t0T^OywP1A~lUF?Rc>p>P(lx2@Tt@1j}{3IrAK69;QPbV>Ns{Blwgt@1LbZ@~gnhJGrQqe*b`>&ycl|B1sIG3Sya*53~pLJr#&wzBJ-#OKW1qhyQS@jFwE5%pmw_UiOp(B<U+E{h3@KDCJqU1Ip+=l?wcy<U(5)qORvc3HjFsPE_v2IN&Q19fAvoo5HGny<*Q4am^DHN(?i*LD2p_riOQ9n9di!ii~=gZHC{k<&;gVvz)hgyZHVpaqp!Q(-=VOS)mM^VnqT6kDzxlMmYt(Pn#arZ;gls!Rb62iwes#-^(ve-{~R(<pI8Eq(J&@xSZDkQ}~_;X*jsFg2MNA^mh98t2K%njC;e>yWQib23({Zv*xpVt)ovR+%nP}a373EXxg7=eKt^+i3TE;GOqC5Tr2ZD#HJmhC3B@=C)WAXeHgA&R=7Nt7I5UVx>biV8VnTp^pNLT11j)bOXnAsYk1ps#RNtH2uwa5|vmd(L$$gxBtKI&0eFMPM(Yd|7NFC&(Gczou~&?O(7bu(_^-Co^{Q6y7BHV*Mt3`%Td9b0X4PwHYUth<`;;R>~16tSNKwJI<Tw3NQMjiYB0iL^Mc?c&p!T*x$N+j8)%nr{NF<lc9YyEXW5cN(W9`wjZ+qo563dyPv0G#xHKDsj=JnTI4o7u@djA={hSvPW_~0`7gudTqV+%FG<#)osCWVP6ntQVZEibISp-*<^UO!k;d253^VDJxoA9l6=W)?)dlICP%CV7rp!edKz1(BG}}-AYXGig|9_nZQ`VS#5|my?TmJYb^L@Ah9)FD>`rDzKW*pZ_7`YRty5V;WPDU#$un!e3wBxmAg=8ksTXc6+6&UQrlJSi2<8Vmn$c=|m2RFz_`@BH6xe`nV<m^a-ypFnkZY^if7~Hi<M~3&Z1%U1JP?y>rlOXWW<cIV&T8OFW&^J3etOO*I)-*in1_pN^KMcS%v9oX<Cq7|uOHxzV-B$~>dm)7kFs{S1u{}&|3Jy1A(L&XEVmuy$h`P$-WCJY?#V=I+N@d1GXiO+m;0i-`1?RtP|JvDBo51UzW$s+mz|wcd5T%r#CM9fZD0U-#CavWu&PGZG5-9w2>yMAl-YuVSU&_A;-8gC7>)UriQb)nk?@geVpdcFMxV(pOt}qMWU&l7=xBbqFVFW9UB!;qFHZh9LyW$wM5iboJ(4`rc1yfG>Iwni8i^pJ_?tGR!QBZ?_6V+a4f{%h3{ApB50bqTwg7pPiML5}8Q8;R3Ck(R-<zr;6rPmIBkIQ5SszXzOqyi^t1ZvaO`>$W{319$422RIF?_2-#<+lCNah>hK5u@BR?>JUqUS+!PCqNztJ1hX<m!pe^fCb7!5}TH||E%pqh=tujxj1c8w-gv4s9bM8xDML_7>xAEPr>^-z1q620hZ^c%pioC!EcTqcD~s{Q-BxYH?F$nK~L;y<;$_AO9~#_a9AKq&6<`86w)5!F)-sLUew<bHD+lGfcJOpIiWjsFL%N7o?4ku#DHSZLaML@my`W#Weo({7kd$7geuKRjj7!M6acTJQ`W@X5GIcPu)@sCLk6DEE=uKp&=(xQB^kQU<U2e_<Ih1Gq!;uTg;I+~=j*<RAxQYqy=W&FhF~}G(FZKzcy-z;fa3)oa8-cU>q9t*7smx(sYd{Gm^0P=&|&^=Xm3D(U~s!W%^dLaCs$?msubDi!=o0>{>@=pU08RX#mB1(&`_l+>h$k=FYqo+>JyOBNsCZ2t|7KSANn>Qb{mvkS63-e6}eso)g`${E<Re!Yf9EGLi40DluH>q*qkZ4x+Gs~sj2y)!}2&qcy-w2D#4@{VAEPQD6sEikQbw7Bvz{}ND)u>@<pTwykw5*v9K3aU}V7V?H4i6_&@Ryk?3*Pr2Uy1gChYp9s==T$^dc9+7;4l&2WeOjFOI=@>RccUyPHHq+esrC=9z*?NfmitJa>do{EAfLl)2+Z4qdA2WuPLyOY6w$^`Y3F^nx=qv7>9429rpZg4<~y_{_Xig0B|OQ065bHMBH3cMEZR(yk@Aq6uzM}>73;fQ0tM*aV)yW8*o?|9$$H3hwRi&QI~x?%nA1Lf-=Nu-oAiB!4St;f*5@p8NzodvH{Wdu(IUj!nfQU-%(q)o~nz;KC4%us@cona`@kTIZ;7YNkqV4V!(zz7V6=Y^i0JF=t6ER)`}IM8{?5BsEBIbMG1%b1P6$4&J@O==|3l0-=oe}5lVVt-1VPKpQ!VyEv*LHcMdRXDZR>xLI9EYB-M4NJb6^SG+#rsuWWON!_J%EnV?06gw=&Trj%#q>9i^XB`@H!#7z<i6W;ZaMsOUPLM@F$eB0O_#@*>+0rSf`SgioMP<X-HW~JT!sWjNbp(X`_}Wk{(Aku!wxcL1T{3kb7jT4{LH!M_wLMpW=z(TODRq6F-etA<bU#d(&jcHV!+4Fcw;lhncHQ&ARg$Dft8SPJ1~clZA-;aw-US58qJI3zsuUm%t=wx_GWo3Lo$A)jQ#dbefe|M`Z{TjY(-@-UgV$AZdZ|4>hb@rdaLC#FxO!S9<mp>d(n(TB*pRre{>uV&+dI9?mg0CtK8-~_GlS(YL-WGjyTyNHJz8uq)AK@H%;1?jZ&Z(cY7>-vUI`pqMuIgr>Se9tv(ui1s&WcElj``vNPaBiG2!vRyyl(KYqIwz2QqM)Es5CQkT_dQ<*=bO)tG19{tg_ynH*od9#|QyNs`W7Aq7`kpKcIPM8o0IRK=956(v80g_^cNCCN(;;}m<)lgqOm9>Y>d|32G3P)c@bE^f}3u@rdfeJxje!;z<u2$|l&U@~==g>A2RrtS?LSK!%HFDM{l$k^73+8lQwYKdyYt*u2$@)&7Z)AoW<R^ND<P$$^g})aA8Z;*M!1e33Fq4?cOpu@lhJWRp?pDiY@<m=;yJ?cF)sW#kI939~<^~yau5aa99H~XggOHhLS>|0v+nj5MdcO5FIs>}3`suScuW320+QxPu0Y>qCtOV6H*Y8|o&cECE<-5#TXQUSH@A+=!uqCy~9_K1apCz-4S$@50t7ktDF=K-nh^X40fZgmWNpHw&1!sNlR#`eV*Br!2D@%r2usv0nYOA!B){<oww9UlO3fa}W()@N82nt*XryS78?^koH@3eJo|4S+<1LVqb?`mIe^f7z*=Iqkr=}25ZTaVZ8@7?MdS|6)ECC^kurw@mi!b3C$h-j{hHOo#o5_vEe`N-p$y+<Mn1VIo4O{Q()p!sr`M2rRVgkLG-q45j>QH^5&t<23}cM~HhJ=Jkg=Mxz{{8F;qbrerjDRn|gDZg@dqEbLq$3xB!hK>}p!v@3y5F*?_(lS&4A$=oxvyc-Rj}jc-Gv^zHQb-TGL5CXhPR}#CP1161r{`%4?SNw#ev$<Vx=M<nmV;sn1UpcvoZbxzNpNqhC5nKFDXO~dQRyRNxKKI);qSgf+qnY-L=h%TF+}CJP^Ya>ntav=3SwYmDrIL*<r-FJ)!Q<%FdO@7*LZ{Z-mJ!qnaOcaF$1E9Ec29<ozkIkqlRyX*0GP_I$?^luCiEm1I4vtw5Y`D0>y&SuN_$VU1F;rQ+xGX>5c6=Z|1I!GSl8J|HpgS&RJfyv#UQjj6bf&#r3<~eH4F~rWO#jm9E~je?Mow;`g{Z@iunkTcp=&@1)(-)^fhquN!;xayXn??fvW%n)&IOC7sRO)tegwd(nXhE<2Yc7H>YD_%|C3$9qgcVfb<BS37O3-PHHx%P0M6t>vfpm(p|EEjH&YHLaKP)3>_XvhLcbOIH_5lk&R^mA9LFg?eZ*IdiJNuSefbuk)rjO4K7eoJYfc-aEg$;N>SLZeE@)v$p6?v&r~+oO>3Nc@MAZ>K@J)u-=W$So_tbw%SYdt&Fo|mblb*iQHfy7u|it!!uUvF4JlLHy+1+RQ<1E(H(Na01?g#FL4tZ-*B|nG<$@jIgzpC>oxBUwe-$g_itFJP=IzD34^I}2UfWc^N)L$X(3T3G%`_K(x=2pwlWzp3_}V((6&tyq)82va=RFfJmn?2X`8T3BDtw<6Z~mGw_x8EKk*}tFf96b6NK}w&dYX@G|#%n&?xLY#(0x5&%dm2dAV?4dD=~Z?V?@&I|;%;-zA4saiQLH6&gtNdw0iGe#NJS!VT@icUg+c-S@1A29Cg<@y4mN(_CK`xEC5Y!i4#yuwUg{uH^xDhehL*l24Mxa~$W&wd}Ul$Z_eo?4$$>FL*whw2r$v{@+?_2J_Wf{<m7^+hy6DpSJTut3UR*tLi>l=0ND*|6pyqo+V-5S=0P575hVxlwwaZX4vIPwwy?kxVNZT+|yP}dO49Uumwe$%%AVz7FC=E5`E6DW1Bo6NehuA38V7Fp<RBfzA+~d?bz5LO@k|qbB@KveLCB6;zfFNl&?^Qyx?m|WpKwmw%}?tY3-eIbwN4mVna{nJ?o)I>u4F73O(*9f6mjf9=b^G8)=&*nqXVhFk%K@552LP-&9RV%-UW4GJjw?U3(KdeU25+!M!$2Fw$6}Lg0gaSB{v-CkO&{Qixt8x>cmW{M3AJzD~Ozi7q;(vd~JJAS+R+RMW%Grju0KoAk;?GS;KDn_pKyZT&iNhb^6z^S>(=EDK3Mm?V*O@L`2X%3L@pO{u58tdQ%c6N0uG$3-MDQ5s4Np}MKv&iC%Jji5jw@}ZUXG*P_s-5al+iWT#t!X?N@CP@3n1i3gr8fO&eh(~^p&WZrg03w1NwqvtKD^yL)Qey@Q8W^zwjZAb7f*wrRK!XRc5;#y`ApiqnLNFtn7yvU?_6Q0U9*f7bVs<<MJUgnVgIQr53vX6!>`>}byJ((r6PGOs#{>!xJb!aeWJIto&s;Z1Nea%!Q*cPO3zbD~@J=bW=wj@sNU~HX0Tjxy&n#S;l_}140dDOR+MGZ^azKf_U939(KR<<upJzA441dO!dfrp4t*usTr(LBP<ENqU13Sjr|GSrIC#$KO82f97A%bWDd%+MXU<a9f3R7zJ(kAn(HTpTP@!)ueKUPTctw-h{+-AC{;INgoZm5%F7V5dAkKMH8#g;>In%}D}he~B!p;9Rc5lf(#IDMxs$8pT8%FFTYtoF)Rwq?$(UuGPhTBFgLtMQ;RpCws}EcBBQ`;>g6I;QEtm^>4-K|5rAVOS!>lk#{l>{c-(63r4;Dm9io;pZbt1IhapQ#+MKomLX5ly>TbsZvWNb1X;GVGqrDO?SJG?D^|&swQtXo7A^4hi;W`zFWyaBEA?mW_*M0l-?&MA1+0eYLZA8Fl5j$mc`QYY*KopS1x3rYFzcOTH4;*<*F0RP*6G>fJp-SHwwehBDoVVVR%6WC?Gk(4J!HQ0~V{*@@L5`%lzdlm<)wmg(|(WY{l!`rqTVSrM&jXGRl1-hao~6St5NW9CEOrqXtR?0tsNuPqtlzHYR#f=BG|ieJk1LN_9-x2?VjN+B<~uar}II96=D=Fu_z*_MD?snLd{#KY6%MzOqAbgP{C~o{2jJ<b^`{C*_{PDrS;nxJg{2G~2KH!<|SvFWcv-T}qzqZ^OTKd>fyCugug*>5y2VQg~M<8zvcp*<5G}cQ{ElG!!sYqXZH%XrV?A9mLS#haxgCB6EUOQVNOt)$)W=%lg?Lr{m}%+)wS4r=+;bNgdw_Be$b=XuC*Jg&3%`PfSisq-cIB2~TaA;`zdq4hj`I?UU%(sWVBulDN!jD>QLBb?D9dvQsF)c})zX8}w17TzWcYC&XpSQB<~yYbnu2@s!9B2+dFy@Y*W7qXL>FD_Mpr%`hBKOkBiX-rg(EPVM#RF3DsNOn^D1;Lgw#<Dt&ou`|BdqjzphsF6NW%8Mpiu*y-c8daaGa8V<Tm%J^Q&duR`P`gQ1*sXwNUu$1Jog~pV{`Pj-($;09cH;R7ts>9voV3`is9`B?Ew;OH-jppaKesxoCek)cx4<iV0k;!f_ZDAt)yA}Hll0QnE${7aKRb)Zp-SKa8ZWZ57wJtE#(QeD4o<@)ixZtF8wIo)Lmv5ZDZ7;|=az@*yN9JZCPJQ+5{r~K`>iLH2;8mL7VDKDU>?+2uh#c=*LEk?a(A|>$78EAZ~yPTr4DENZoS)KZYyoLk|=2$N=x36q#HUP<2&^~M_+pubE-=M#bn}f6-G+cW|1QYO6P8rKe_j2w~xK9(2era8Jlxn*`DQcwR6jwi=X2$K7BXjyyl!ga0Z7oYrSEz^Z&#y?`-*{9oONfG=Q91K&0ozwYSJ^rEja#6qP=<VFb~Np82X=F?{6tceqyX0&W?*!5{B(Icsh*DO|M3F15gl5(6|7g$Yi~JZhKg{jcM#+}O!pKUaK*5*TC3@y+(JG)ekSy=<|Vhlg97tt8lnLsI8^#+H-st&{>r5zZ!~FoAJIG$#<qvvxUWC;8l2jwE}2dFj9PK7V&+T(hos+IlH*8Q-5Z3tC8K65`n@5sR`|EY{!0ELK<lW(z81ZmWZyeIyl<zUv8|To}r!`%^ugQd$^V<bOtcPN_BFYegcO`MgxV!QLq;jC#I9cg6rARl=CN=+gGi{5qD+y<M7~@4*Vg!DBLcN7F!b+$ERsNu|DfNuSclOP%dFf>%@uu^q3@hKU>p=-|Md2+)BsNp)lc%sD`Y89);i$dtqeD@5{mq$%sTm>$zNdP(av*WGc)7>P<P1j^LvjYe6AXS7{tT#{zUm}y?TV4Ym(pasjcA@dlSr?$(b;mLs1HYju!E|vozOQAMr44U}a`<s|$x}+-vOYy2ZCArbFkEvqr?Ru%)<zB(m8#Vn*N<G@$m%dU*+qkm1t{wCrBTr0H+QrUoo2JfJ7j}c*>OM7>$z;J|uCx{AzF~4vC=cdyF&opePn)#zal^rljaCc{Eo={kDbKR`!7jQ-qZHCe_0#OM-i!0Rn#=y;_67-)O}l6#uC6?{6o;(t<G07pwJE+xiaEB4#Tv~}o=P5%tEOvzE2UM(<XH+T^BPJ4sf0Y6)SP6a^f3_B_Qs~^l0upvaNIl8A~^^ubwm#p3}68un2iAXXK%5JV5Ej&Uc#xxN?45aJT3%+CJl@jVuKx|Z17Vu(HDYxo3<-(Q6mL{3S!8S2jI@&L`L}0z??=1SqRiYjrPk#BL|ad#^_NBrIb|T=%{fdV+xBabd6jt60GB8+5j;oaGSu=2-2|w1b52xO-GT78{_CCN3QbtXi_JnXP78{9?xhrNjw;Av^VIgk^3YGg+@fBlxd`?S6`gLdkkSV^F%UNL}r>yV>3E;yq{GF5<)1ISeG?(9n!YC;8kaXAoo|(`V-fm8?4;b{6=p^@W>iwBX73+sr-nZx;9T0_UY{M2#5XUqF?{3<D!sQ>V&f+K^B)Nl$nUaT-LhobBsos%S0S;*$wi6@!TaN2!On<0hDgvoRCb(NVXlMe4<xtCILn#M7^8x7k7V$uwsE}Hi<|^gF@tb{C70-LA_1wsK#FFp~;%hXl%VZg5q_<3O2wP;RYIFU?GGPv}=WtoRrQ=;Kaj7IWM7y7pZM`F(i&v=ptY9bhP_zqBaDgg&|RtrcX6W`tegHKMoQ@2_nbO(veyWxjQyp^R{g!IQpTBJhuupj1_+N%5GMuQbBF2sJuEmKX2xX<usLsSuD4-tQ@nrxL+N`UvMvKKtW*`O;@*FeW@CiJnnzpzB)<e+O^c2<~mir*v0aOMAAvV-#jA-4KU|ioLX?bpUD*mS7!#Jf+I2w9LQ{?xpFI)|1u;)2kAH46WC2j(VFa@4|&F^%s=7|E%+mTL~6O!iPmj(+E}MtJA2Zc)Ho2*X9KaWx4NBl^3}<AxTUtem09-HKQ>v{kIM06-d3zpX3lbG*weYLMsJP&LZL*+JT!>FQX5V;D&?N~mismn$^3S>+UogcADGZ_stL-&6^;+Zg-&62KmKXvR5;E+0kWy6bT|4fqX8g*0Fyuf7#fgBMDmbKB9i6d2Q&i<(T5PEqzEOFiD-_(Fw!8Si~<8AFat2a004R%Z%=9bxIUU>pmgbV9Mj@pc-S&gi;TA-IS;wAKJ;9evsXytL*wK>e*rOdU!GKa)4Qdt2SxOyV5Ox+dz>W=L51Wa#^E2sgY#K<FAx)NP<?kHAZx^<MFKmoecvFG(x<gR4KM99m}fw@G(vmgn48`5-{>U8?nnxfS1V3Z3ngc;BijiDjti~1s3DmyoLhX$RzRmLKO7;_A#veIHnamAsM{SAy@rzsWpn@9`!TN$ULc9-WZq)P{3cWAJEh53zd4Da)ShPcF#MMmH`cX)@;KXFg`Y^mpNu>(@c!<p27^o`k68k<n&e?s7*SS~<L%X3f*V4l@K3(v{e*ViAP9NOM;vbrTK26%V>87qT3ae(7~5xoXvwk=?vq9YPm9aq^HQ?=QLyD3DT4DuEz}eunm`_+4GJKD43{+gITH9_A1hw8=GC3!V8J8c%GZf^^F9S@(?%k||JU&`hJUuB(k}5$@0pA}AV%(hU@SI)WkYowTNU`Ka|b8($PH#<0JFXsW0%FZtbk(l-5igQHAt){(&Z|ix1grYSEG<^0pJg^!4qT!6dR9ue9P_jBlohJUp8v@U;c4Uq8%G(E2bo-6&`$?63V=p=k+o3_k;3G9SKdv^Eg(MB;1M=rjYneMq@OEsAfMVBIa?4hq=W*X)lkDxV$Xg4_G!#b_Qn8B`p9h2$O?c{%6ejE!c9PvN<G$A)3i)@>$hqn#<r~TOv{DBe9B@NmA(=*C)Fadot2P^FbVHwZH+up@m(1m0Y;%VIav?lo!c27egC7dwVSokYRrO#*e$ajuqur+`8|Td-$LY>y7rgKWymCrm0riUSF)M%E$eg5S{snl93l5uq*(yN#O4>5pQ{C3u!9M9!bA;Bisw2T7FP?H-`3P(fIgw=2H}Zs+;W6mt=2k$SDH6I#$1FNw+lWHB^uZV7_YI(>hNWW%!aeq=_;b)?C$g=hFT-v??vw`F}i5JOgcA`eK(UQ4qVECdH|ZC|yJC8#i*CzwtgCm34PD_$lhwf&?aag)o@lBK|9KPl0+rrr+A#?+4B}qD=dj5dvkQ-V((94VW?;L?``3BXr$(#l}NRLx;hmm691Oom}JQ?X<iO?1l~?F2@NegN7{WgbfB}8#&{%p&u?FyXd@7uSAO+fiV~>I8riWNmsXpP#o*+ct24bmcxMaN$R(IR>YbYK(YWPgU)HS97M)Sv$FmQry=~GM&S()24VW&uqzTwS+&A+Z$=Llu|Y^2fjx2|DJBjq-~dzN-&3Frd0B(XkZ<L&3^`1s3-#|Y3roit^69qN!y=>vghLyETx2fh*JYX-iis~%olpP9XdT%UMyCEuuc{9ieV0|XNY_Q0OC{Y0_kv;Zk%*JcE0lB4g4&7^N3r8Z0pJjXWH3hcyZylAf5^MLFmO&hPgO@h)QUxV<&P}9@gYQh*Furs7T%v`ee)od#QEYWdbgbt1sUKbeyfUtHY^MQIY11^{Xy<O11hzu7xnzze_f4?hO;?9xa(Mh6~6Ofu=c$X_SC%aJ26!>Zva(voUXb)?CQhTPlwA9yVDBPSMAxNMtdn|g9;FJLQFbndM#J3_d?_9HOak=W~Nb8v4l>%{7D`VHACKK)Ebd<G{Svtb1bs4HEoaDEiw(unXy*#neRqroZeVcO}Lvl2!mY5S3jlzx;Ew>$roAiFtJ>(<&zwhu#><9DU(3}%Tb*SYosf*>~Oi{*r_Agp&z_FF#~1(((a^5k1tmIKuov+!ec-k^?hdkwhES^^?bWuv5+Y^tXO1%Z)$~psVZt80mu5pnlKmjt~y?aVE1y-VzKdr1#<mz@7i=LT&s)RJ~0k_Mjd}4J{W|3NXrO}F$P%P8+h_6QNu?-I~rYuj_GwiSu-|(n^x_@gX0IahnKzFc694(yrr|tHs`dg0aXVQ1|W_;6Y3oEE(L3ZLc^9(^b=fqrHd~}-f*8CN0yeh{9n6H)k}C6edZrlAlI!IEq8_-xTJ|PFu~t#kA1G&&x@x9>YBaTq91(DSio*f-sYm8ks%m`gwJRb{JYzp7)ECs%``gaE!NlOCi=&)<|O_8`UDo*j2b{Sh$+VBdb}3XaOzr*R3+6KY<IL089k4jLu|(&atF)()|VMgW|9?iCm~0-jf-?BdfR-v00q4!q8q?cg%*#5S&SR5horC08?3kR7`vd~`+MvM`g<5R1wSO9@x_X`%ksw!ma45w6~=08uGQu8fB%EEts%@<>sT1(x_y>B0KdP(I4})O(D0Q<AV6FjSLIexeLn0h?dv9|&tV>pxtNzNS;C84N4*DXaZepp`5k~!v@+-bW<@_GAp#ZQ%m-l?_FC5c!!?Q80y~M!L2N9(m)#H5aZki*<vw2BMU5{SmxO=0cvGVwjMy*k{oQud{tkTU@$!l5TW$5+CUZKg+l9>F#k0dIffrnXK?yHN>Tlo@P@JhX0VLCd5^6ehJ5_XxzZ0c>pnrwjQQ?~1S2c3R6+(U|Fht|yO+jG2>5(`B`+wqC;zDMW=1H6~gKs>I$dzT>`Y)qagYBLyNxwYCNofdsD7T+;v#D4qu~;@)EGEfgNK|D;jmMpr2bB{iMgM&*K(&7=BQQU6ry7zHq4same#NfTY+nF@HIOgxz*Z^gEgBBylo{?=>E^{dJkjxq6i(8h<NsAOPJz!a1Q!$0RBAcF3xrXdb374rA5htxIC7>qX`OonhiFT5o5>jcZ<BypbCQ2)^?ng6Kldr(hgOb!s&fZ2I7GQ!jcI-`8L$(-N%pGQ!&%Dn<yQBH!!nXv+hsn%yG5+enHWW&!=eI-)@>fIuib`h&=MI*+zw)iGra4;f-wguCYQ(Fr$GLs%w7UrU|#O}zbJgHj2-KAR_clphFJ9rFzDLh4o6CCe8y^-^o++35Ar50$f>GU_Kd`!sYk?NY;RnFSp{en^YMUui6GZ*l-vR)K064vy^4aW)6=!7R)1bI!6a%_zSSqdK}^`&JOUD`ART>a^}n)eo=2C-;m%*c&*S<=n-&uos-E85=`w=<etL0GsY?lTAU7C3S&?y_4--FfPmDas#HO=QO#JWX>&w?slm|}VwCZvCZ4P{R*s<;+F4r?*gvLep!_|3rPqtVIhB}5YM8b5>?<wNNzLc}LH=*OZ&`N#f`@75!;cybkZZDc+jCP{pWM<_F2v_y}Bn-2U@zl)cYHMk~pX%BwS31$-h3XV5p#|=rW8w5V4MASl@x%?$6=n_w#!B2nq_+e!TIwx8VC_SV?(7q_EZcyT+llfxl#b58m@}SE4>b0IADN^>mE+|zO4hrkWP<s2lWqrbm~a=*hM;vA9qbV9sYZ;D*yl{KDz(3S2pkU0HuWctH+@yK;-Zne<sV=cI+Cc&@FFtKtS(#ywHs(0RyU|t8~Ynq?LS>&(5g=XaMl3aLa>||4Hc&;obYVi6xU%+2<7NaxYNsaa^vBU-blu2HJua3Ey0yX!|^_7JBPGH*=oHY*K6Lmf0|)k&WIwhTpf*39?+;O)y2TZ#YY(Q9}2ueHlqXTL`Lw+DN}t(fs<?shi6v>iZS{I`?IZBkC%=jdc2MK3!(!wG>ba&ig~yk1)nrrdwS7B>;!ilAY<olT3<O>j)VIZ)T)mQcmUcUr_XJb2oo-FDRSyf-n7?y^H;2^-#d_X)F9ivWp6WlL~1%D&+XONm<)B)DLehlfULm{{8C!YXGz!{voqEx*4eNpFUd)1vi92{FG+#1;{qO6LAE1mb_OPL3$`qj2=8GfU6E`7t)Ber*0qV9*v)VyaIFfs8l(<OS2U3AOBuy=HhKbQvglrrrAJ5ACd}MuB61KO;6^sh-H$O!qCW&dL~S!yj*Xj>9Gh9dn8p#HAFvw;xEw^Wf%ou}aNGa6le2~TNH=JWTiHOllg-y<H?3`>km~v@f|v?b0-=Ie_`}pujrgRUo=@bU0Tn;KQJ2;!4W+|xB__@gS&^*&gUAP*gV`3U%yacXP{E`b=AXn>53TV4#IHmS6*0H)XzOe7W8Xx^6q-Ak&iSS!yQi|bO{)7*y~IX5tCP;M%Fp15onBIjT)>X!VnAsi5h&fd94+leZ)1*547~xROLM%zTP=I#tL8+2x?}TraKq@mbnWe(n66_|N4c8jN4=$^UQ(1%`zK1B-d;OX4hipl1yATzxKY|wb9?_2|4@d5t?NNqobSx?_cmo6^&C0ohou#!O&X28cBmh0shxhQ<Y+<aRbys*kYBz_m1p)P`OBDZciu6VDF|XM1Aoh4GUx4QrmjP@`6ndRn=EZ@e!!)}0v)1$eBR7);-!b|rP{)>lX@lEfVZ|C#6XCScS+UfP)hQnN!#c@C@09Jd)dT8#m(H7MC7<i3sRoNM+wM}(1}Wc{J69~PJM6>@5LWOZ8}-u?j$0y)I1&A-1`U*JB31qHNrZkG2Nz=Gu$gVHOnh`q>4kwsLLihM5p=fgaa0If_Tuugkr`Q%UPn!wW<%+GwWCy6;KlLhK^?SZCW4aj<Vu9e%*cCB{#o(MD`SWF1g}qi&#1y$;Adsz%Cc0D*=2t7wH-|_n}96?}}-$?@=4o9wSBNhj|phM$N;7@Bga@KCCnJ7JHW;z#5$QOEAg++PwqXCpwuOI)PUdL~<tOJT<Le*GbbaL6zMK*J<~kiZ+0G+Epl%u*fa^c0zNgy3TZY3NBVjHa@RAj!g}V6x(N}>(<=k1!k0(R?MHeSDTnYb2N{UqV7sr02h)d`p1Cl1h{qeBQpCO%o@pU=xFwSH{-VH;h=zZa-!pKGP_bB-*&tl^3DAmpJe*uojo+M6DsM&!g&hrM_26tJf@Q7TxftQ3UC!oDdboMi+Aj=2OmCzZ6W<+PvMM5;Ck#-E3zh<D>4{nU<O-TAJ?(nq#w2Kq?}$F9DG*U#m4j<?CXg|Ojm$$BAC0^LbVJgQ^JKTgFn{8%S`I+q6*IbOgz-lKdiqGf3@34-&+e^>&0tFqc4Zr{!}y0B>MHME~Wf}{OQnjwj*6BXHt+fm^JF4vAy<3y1J|YTB~oJSP5uzJFt==8yfD)=};H`L=BmcP)Oe406@v26uA}>y3JQWr~r<siUU1`UmCS0)e~7qK`4+nzRKxEJJI8}1_zjbsSqGfrrI?1WVuqp#2b6VF@4*F0Zk-Xb}kSH2gn<^!|Z7wJe-&*MJPcSNmznmq9uBFu}DNoCLJG1s{<D!+Dz$7K;A=X1zH^BuC;bB{Z=>C?Je>;+=(j2=}Ucl;+F~kWe@?<gube(43FRH=4`o94HlJ25UEgg9QCk5i3ZSyHk%$~`O0lvtyHw<^Q<i<E9WcV%0<N922klvb}w?UM&_ec^`F4qVQlt{INpRq^UF-kcxAEEh!A`0LC?dQR>x%kW4Hbc5kPTZc<HY9PFD0&Gapu7n^Gs4WRgi!-<uxMn<Pl_-0w_D^5^D>v|{0C5gwwAp2Qw<t^6UU$~a=zKJuUPPR2_=*-mJ9Fu}UdekfnhAWz0tOM?3)J@(7jDzA|pNSCmUOge2>@4k%iz}UqYviNUMXc@w`_;w{v7tX>a_(X(ZeDoF`n9tQku|G+eShV|@oW@niZ&9juO{4x>V6(`!?Kqt6E&i1lCZgLcF>lCRIK$i1XrrZ7{c>0#0M86ExKPNFR?G$5=!@*nx)7y*{r07)LM#R8N+CNnl0fq+(s+PafNb74DF@&-!Fk+oQL_9p%oWOTsqTN6%q{Il+T34XsxV%6R-%-{((O;6r2?|d?z0(8)j*dCKWK~=IetgrYgoy0z>0mZFM|Dix1CWIj6VFPpc5WFD?%(nk}SD|&9W@~8m71BvN=3ywL?EMUBY+w9XDVHO8$~~H#0t5uAEfM)y(OOyWCLsUUHBp>_+O2dgVtNs_xMM(;Ns1w?w7(nHu%gc16v?&cLFNS#768rxO$}X_{8beMik-2U75}EX1~Fo&~)l9?n7hQS$ocK_4_b=n}-&VmWD_h&<wYkx4&c7I3YkgHm^7!n9Qmf~{TdGf{g_uuDh*o=}VVq|95}ndZ~Siq@~5-SnP7h-^T$k5>MPf&4*-43*#fbdO=doPn?C&3f8AiMtCE5T4uqoCE#Ec^!!c_g#><eXW9ehbjP?(cCFZPN#8X(=!<Zw(TMzM_P%0_X*+7-0%B&Z<O?dSw3f<vD)A0XutLoRc9-KG9X3p4I>q^lpEuQH#mMMy{^-Rn?i7wlO^^8&6g4RL{w;fF)?oynRevn=jl^9(-P$~<B17e=`pThH{*3LOMw@5fv)Cm!yJ)L?VGbE?9K3cRU33O<2fEn@*0g-<SCZS<Iwt9LojZzvV;_bZ^N#=5htL(W+2UE9f`-HhDUMkw#oG68gFn=hE!d=N)fI)Enl22E}Vc8l>-lo^y`iwP_s7RA$O3`1cf@3&zlRN*m%7lPj4w$t%EppNl#rs8Z!63O_qOPx;2b=ca)ltZy;mPQy*f2vp^F@QgP9wU9fs?h?k7w2bqgF>VCI-3<|Sr9s~TlCP3*Sy|klTR(j(NCzz$k@}yG$#AaDM_RMp;dW*MpGqcyeRNy(|&xm%|LX9qCu2z%xJ77;*7?iW4N^5eBkTgTs{Xe;sCk#|g<qcfTYZ51k@&Yv3X%g<bmBmcOUlktRb&9w-%AuV;PB3|>D8e;c;J571EaA`7)QVi~%;jvejaUX0fCrj-#&;`KFvogaN$d5_Hri>9(7q9}%wbkj5ZJ0U*IV9d@iI-<e**lYC1!OktDqd~o!|D=FzM85-d6<liFMEq>N7SB^$+u;d4t79k|mV706q^#&|<`1t5}4`m-krnS!X<~unBNUSBucBwzfeMsj3Js`{q21#F;G;>-mfFth)k2^8ljvT78^O>`{`~JtK0{szsCKNVo#EBjVbA6Wfj-Bcj9KY>8RBvWDQPA`pVcJyuM^-AkCn&M5z>E>6cOUh-T`Q}{*wcPX?+u>oFBkW5{xy}q}!<tug|x(S|4x~2Ib!}SxuhTC^-TFlU#mtOr5cBF+6|1cVWl-S4&J^XUg{rJ-vTxZj65)tE-uCkZBE9jT}Yp>E$nc8>6_lu&H|A?6NC!+EE#AG=rv3{yOLDoi$&X!#Fu$O0nHYplhL#ep$inFTMf@>Ios}BrzdWl`axk`Bn{IKVg@_EC9IpgOwDX76+>3w$gl-HAD6&sOS4*wdzH$Ww>3<ng+yqM}|5{zus1<RO!391ehDkF;akTUl_lXz3^VyUqtz&k^^pUe=#XpR9*pW<Uct4CeKFi0Wo)kQVsi0`sS0bUPyCaL5M86B<=m0pfvuo4W`?J%e!K*_2u%Ly^p6-#Ny)Ht<pLSpsJPLP>tJHeE7g5;>YGwcHtS6%6$jh~+2k8y{{k4b$ECyc)ntTF}JkWm2jLTBDI;ZL3PKE&TkX`kq%yIvien?V!@Z4>&?5J(vDU$5QFaX~@|TB)Ig*x+guJRhkykIwlysaTC3_OdwU=z4)OxCJH2^kHSZv@If&DxJh<aEWz!PXncQ;t~|SfC!%QH`$;8TbNV~aE~SD3_R0xj0E--OdEoe!`Z)%bMgC9(&OrA5RZMofM#ot07F8SXQ^6G&u&)5ra?O>$Dj9scL;|30W^*l8+Q<(H%ryz&=MWj2_PwHzP4#B{vR1h<Ur$L_ai;n^2xE>HHkC@F8Qok{5|}?St{X0T3KwbLBLcW%!n>Lq-VT`jin_hOTU5+`?;?=Sz#IHl_O1zp?SoakbDx4s+S!zvc!76MX7)t?hD-l+%uYL=_k+k&5Cj|X3G$#d)_PKg<UjdkeOd+_2bhO_tfEg*fUJN@#J~`iSso#G>;||(0QeSJY~T<vyOYv=m2oFm;O3IgSKq=U(jhg_1mkli^`skR%PIxkOKRalp`3$ZiD;`6-^lyTgp7g%zVUQPhJOnL~}`V9N<X8jbS<Gn316w=L3+wV3u>_OpMJd8fYMZ!x}E<@m63Cu#ilkV|6!}NYy(5SahjD)2P>L^yGsFzzq8V3N>e^JEw+!-vze)$GfJ>E~!v40LWI7yZDlKa4;52q+QADC%Lc@ALxn~et<d8w;kCP;WaOipP3bxt${kDA2Gm-a5mPa0>n0TR@7C2Lw=@1&Lj9#zYmT2^poJljvsqCNf}HEg+NDMw(&_LP%3=!F;n|HX7(P10q2VfMpDoVxR};zg;f*$KS!k|o?Z6sU|}~*2bRYmZkx-G%+e{DX(CJP;m-;^9(geXE7YWs_UOB3og#0~sG9*z%S*#7bR$2Ef_7>j*<U|Up*{#qNh9A;F$`1G%APpbSle*t<)CA#&v3a8PNuUaH3?i$E2dh&Yv;sD%i!!Bwp$4P1EaFhm8Z8ObSWfc5w6oIPtu8crD>(;FJfr{aiw_S5*_SVt5(*6D<~a3V9iVa%Weow1Q<)Ibj^*AveCtMZiDm64j5w+AuYp6PCW9w$qT&gMyO?wNSc;c$0z!1xp?~lB|MrXMU;S376+5yGJW!JPZAzwwEyVmiM&qKu)K?}q(~jJ;yAzLY)?BfyGA}{DmY}_A%{?}OHXdOL(EB&-=y8lU;~6%e2j<6OYyhh(MeaObY!x1SE`|s{nVpS@$$KRoN;w$i#~&_`e~tSeOqY=XL3443Uoqg*CEE$yGymrd<O05X}S<jwqdTrnJ0uFfUjaY`)JT|z3q;FE6A$;v3Jyu<qnH#Ds!Rtb_O_S4CAQtbQ&8J53tx`1-a%f0z56U`sb3}EZm~yC(e-+c-PcqTQrD~l57Kr$JUunM!Ibx=2KeM6CD}KW|Z}F-JP0RKD)*)d{R8&Y2Z3)7(E5{7y`2@+l#yiffcU+w>tKJKpH=_4kKtnG^Hhag_NO_MCA~B>WGlM{qZg`1DY`HH{XQa8wcEh69~%%YDCUv^LSNMb3PddZ`6CjEQ9Z!`?fLnuz31zPwK)2KeN^Ba!M0oPcz+RfmstIR&`NiBG=u_#F`~^G(SpyWJAyxMOEXUlLm&`;fhWP!x;G+8)RzPON-Vo?I&+^m?{!ISJ`wgftcgADVR~pv1SKQe#2bKtj|=?#@Cbgw#}iy61lF>et2kJ=uF6r{rLynK`d_+BVy}H;JX432#Ld1T95)vo-$u>h&lD23JvDU9Ygw{<3VFBd#r0icj#y-$K9EbgG?vi6dUeVqv&|f&2w(2fGP;PY<+=WGvqYNVnu7mInI#ZtiN;GT>hNF$IK(f#*bq4u-QYXyz~c(n%p0<Ny~1XWTY^#D&-N6HCOJ1C;G!$$(o<5>1z94;H_#3P7tT5)?MX$Cg*RaxBe0v<lWY6zf}*8-fLHsJjflc=D#1LyfE{QSXvNa*m`jnYeCmwC=@x$<l0Dgz*nP2yc^d8FOEK*M%F`lP)hQ>DXhJ?fKhb%hqXSg93%icg501faFOi<JzZ`=IOZClAU8Lk>lcLXznCX6et4C0@CIJSdsn{FvF?|a$vxmCq3To?fVz@^@JF{KvpEWfoqS6;mW_$<%{S(0P)aAHWR42Zot;+(%)blKbc<o3DUW@oXAXQ5)aLCoGZgj(2Y!!c=nm|nsg$Zb?IfQ1{2~MbJL9t>FEC|^|NPyuA+8gzjne~A2KG9bT0}#|9#N{>1bQvNmle)V>)UQZT%mTmF_EW&v3J(%Wsh!c{M<6m>Rv~S9H)90AA@0OAn?i8&_GNWJC6V|6qQ#?7UletD7m9$CH=v)jyEWO`iFx$r^+v#nY!9=i|Jw!|DFWeOA>)VFi0Vg6ib!?@?JS0%OXS-g||~%)bcy0+EjhW@*wz#(H8yOi*hC1^*vgJOj`HT;XMcXjBAH!dRV(4CtQ0uAsdu#I|BrWjxNl4-U>X5yF(f(SuF7G=k8@)Mc|M}@Q&4xkK!ZKT9xbB75*{Ny44_(8h1NKA2fOLL&Sni9@q#>2hvgE)ZhwFm`+4cpCfmmjo>^xMr#DAYq2Il=z540mk?s;Y6f!%5Zhl6U|NNj3pM1mSSN69T0%j(1o=`pqP}T)0K-;5CWAFc%V7EG-GbF2D-qRtvrJy92VJ{OdHOVV*jK5jht<X?LSW{6x}WcEoQrt{&GRLXl;M^!c;9I)Mu6kFuq!A&6vcTg?$LxutWFcNe7u@&h8w1-ft6=ISTbxK3N%1jV4~WF`vo5FBhLZRK+rj|tDXqEW8*nw|3*lsDl5rtxg=zP$e<A%*s?(ow-*TiW{^<vnq(90@#E%DKJ6E4?dB<$ke~*vI6QMT0G*ICLAb{}x8a;p7W?ulr!<|G>?&Pv^6);|{q*H0ErV2H@=O-;hI(kP3Ee?5BtPRZ49wVt2e4GwznPgoV8C#&G33brFgOtK-LBy^NUG<iB`dsCg~qt(_UWb+4VYKbFMS$Mnt0tlGuRjRivu9Rhe-}NwM(WUo<znAxS8BPW^BS;|Cur}nKoGd!3#d1`0PlUVGB6}cL({M%$oE-!eb}Q9~71`it?fb4)*r}Z^5MwaS^GG4f8x2W{k*_(Jk5Vt1-1@lY*WH-#f78%CA4<W7}=Q0;MsfttoE{xK1s(H#SCp8$CYS;tl1fp?H-_NC)*`DiO4=um$Qgr0qGY+SrMW_dUEW7{aF&H_u`(>FEO~V%8HnVUx5Ql(A{fC?$v^<!NO)lIig6nEm)V>L(=pzi1N9(0vTfhKm6%&XiMQK^l$&nEas?i&vr3HV-Uu@|)RNm$?W>uz3q<XDi}{{rHgjeKY;c*#KCiV*{H28WMw+H}Be9&Nr=3JI!%?i^sI|)d@2ET(8tF%eiWWrC~^^)XKq$uuphA3!VWQR5T6<y!Y2D#l?`z37ajny<WPPHKtn0dQr}Ff6S2%$)Iz4>?L<aWTZf`i0KZ^mbOI0J*IRDY(TSQzNS@LDV>062$kE3cCMIaWNe9^+IqB~8g8l27#m4JRYwNu_}<0dVHfc>r&A6Wg(rr{fKyzZQTX7z#hWvx8q^G%X5^dO-nyq!1<`XdidI=NuB4<=J#`Wuv=?fY4e9&z+h+TBIHfqydTs<L@GT}7iCY(MB~;FIzivcG*4cs&Fy4Vrx+_-s*b1%VNSL&**3_2CVVhlUphxu+7P>1ItXz|O@`Z?!xweGE5J?5nz2UTj4<AQg<G>G~tMIqZwVQ5ut5#JLr{y@rrFy5R2?u*uSvaM8v_9FE59>9aK<(;{=R*iPH-|*;8uMNPyBZ*iO-Qs$d~UA~+^6~rpW|%K;+$qfCU#|h?AttDGq&V+V*3z+pf10MhFfdVVqc4O>&l)~>O_TDfG940HUuG`-hg_jTM<<lqd{$kDS2`bc;oVi*VJgG7bn!)%JWXQWVoCq1)6-*%wHbMtj;rMMr9^BB2CTM;_DKghJ}Y(X1y-hc$5Sk)FbawemAsoUOY{T#YKfk4YS>~^*jV{09K;qE8Xb6+-UsT18}5?I4TybJ+<LxrZ;~_a63~iX*70h&abw+nlW!^XCTd({5AonHl@3^Fv}mXONn~_=^Cukvog<1x#kg#41o}dwZ#F4+7yY`>yiv`m1?HvjB8*N=ht-tvYtUCwkmXQn7|lU%PTR|4pGpkGynbdyM=rB7Fby=DCkQxI0WD_-r<wL#gtAL7BN`41$`3|+$+wDor=A$cOG2|kIk@2u+(zdKc~i7!X~<`-9SoF))h3zXf3-hg-i{0mu2Nrzl(2+4_mbx=dhHow9kkj0q9T-%X!R6RzyaC18sy}Qn^K?l%<JxRNpS3zz=%`E%Gav__U8v2EVwzqEt>AAJWDUsBlgK#7r=G>mJHpHt8wU45WoO5MSW}`s5X=QwPNSi0dL(oln9%t(3mE4DoU@u!TrKmySGA8tH)TV#_~k-yPJ)2%-m4wLa1kZ0B>7FpRt17wdtL_qh)ERmll_@n(5yIl0r&PE*FJX;iv|7`vOUu_d^<sIO?EprDUYb^seWv0}+SfuGiNE0F8ruk?Dui$6-P^(0p{xF1n`+o9vDtguA0M4kwUkw2=q+nWen8#M06I_uT9lkb&lBW27u=%C&%1?|<4Dg~YH$6Pc4XY*l}HFr#WZWXDjgJP@N#bkRPvi2gUeHdv5DWE8V5`o4>IWKo?YDbPw0M_&?@74j_)!llACp+~dq6CqJJ>^7>z0Nt=w72r|qTy`4GIbG`&V%0XIQDm$SF**F;Gy0yhbX5dJbK($!$?P8H1TSXC4L~>%i5ersOGz(Y_iibR(f(BtGgj;%#QK%=xrxFgdq8Fa~j?*t^>GSAM?gf+G;nKvJ7ClF9@cyv4~Q)fp$bddUE<5F#+GnqqQ{ESl`~g$=$p>(vEzS2$qG%<1vki|G#Sg&i(|j61%e3q1C1PMR6@bFe_~hiXqb5YDfsdfQcbYsr|1{xEtIaUb|R_rt@@WPXBtWAm4VJ3qL3LS$k9}r!vvDay%dVHQE3T^laJ&D0dL(t)5NVO6mG=5%ux_FwOaF)%iZiO%I}uI_If#bY{Cg*va6wR~}oiv4i{^+Blr+0jZ9RlwyYd>o->4XuqHB%ExduG1H==^h$(siW+*lH3~IwAh|e<fm74rHTq@_nKNDOaHP;-cLD`ka`Gb#OwT0aN^#$9Bod*`CV&U=p+%?0g9CcbR^I7hkg3KPqW{KG@G#7f&E^1|OTH5twGI9zZ-QLc(zx6MR=6Os*Q{*yeRcE-yAN8YfJjcnKJGlWnZ|m1K}?eTs*|Q*;`Mr&`4skLsnv`Bkwl{m&KHenEYLFn=oVo`vAoMnl1BUP+Cb(ljF}de4oI+iN=Wg14S*$n#((?ZSDA&)%TnmW%NCRQ4;3slyTr$bwsdDGb5`JVhwm{Yxfrq<lb0pk^A=|qH1RnD=RdziK98BS%*44=Rf_K2StvD9K+~Fuv+H{rW(<nC^wyk<#o*B3FXe2M#^s-UA`x}_V9yqz_<GMq23v?GbGR1Wg*;=tEd}T9w~CfsXIW#XqJFdrNtDgIBUShsc4Zt9lwq~(A>R)UZsl0OPl_H4GUV~`AmlM-N9shNB5HRGMb1)#b>gQZnUy%-#sHY#(dPFaAx9jvM$xRu_i2$G6AG#e)j?=f^?mvBNGnI<;0v8E|3$kMEt`O~Qv~M?AR@EUl|bMNDz6<-fmEuZXbndMB)H~z>MRp6rZCi^n?V$qYn1mExzB0AbWhU5A;(4G2kG%=u2~UGrvI8QYAJtxyJ_Hy+ICTsaEL0)kCWlC7>7FkBt+H8p&9LC_d30jB}unuD0p%Yi_=$dIxVoP2yswFmnBkManWTx&2bl9;7}0-?bAt@HAEin)ot8Ehr4yA^+fvc*2tVZQGSJ@k6=s(P*CITWY@ksCKIJu?WdBkIY^{L{R4@QP|T9{%-hQU$GVJg26iZtfV%q(HbAms@9EAWSEH{UXuRw(X$@m{c`kys!6I3nQ~)T6{F1QYfsSrx4FZ4ie%4M>$*1TQihnadMPBbi5wZeFHI?UP{<I1$Su@r%)ewIDwG*HUpa_azNqET3p1(SFUig=Rs~OGbc8N~`0$0@2GmOFil|)47KkWJU8GXUQiW!wj?X>Q+Xj!+x^+ZgHoYKJPSWD?k^7Ww;r2#T<EKA(`*fm1Y{$@{N2g-TK(FlY*EFWjshb?ltZ_0<pLB1roj^D!zY&ec8^S;G9c*oFD&>Zm`XF0$c{ySELI#0b2p#k=v6doyiYSdc2DiY^o9@QyaoGaA)G>UkYN_Qu<j-~kE@F^H)%{eHt4nm`Xm%<LuWaidd61T^S3sl(?O&*6tL7Mx>uCp<Tf+3ZwPwDuotje(J@~Vevn?}VRD5j_#!#}@;soA@~ss#pD{Xl1ri_8zzuT)NO3vyMej0x4rF<1?;TaAkdqB1JWZ*tcFqGNxoz}x0zn|~Nom_?H2x?f7&I8)TR`0tYFVW@w8bh~h{G7o6f1DjCiEAN+3f0BWCbz<%Yf<}03kQ;{P7y`4rO1XN3whXa*qwQXsR1Mt`0XxC-_K+fi$HrHxAHr*{F`aaR)3)QWx~;Cs$Hz`prfn4I@a+CaFP|co6h~pAsx7lLp{;hZHA4NU#*c}0?ywfaEqbX9mx!&}&Dd!>dl}2D*UfDvKhbmYq7Fde_*QiigmR#^+KXvv?=N;PETihh^(<!$>|x7$?qqm6^+GkW2j)s<Z!%EKGGG+U=3rf5t-{u{^U>8&WXe2QQG5vAO28cQPl=i1762G5>J0Dv@zX0_O3L@RSAllZgMu>dZ~N|`2?v2<{{`3-a2eV{aCkyx1Hl$O#k_sLbzMM5H0D_U1K6DHBTCeTJ#z}NinL?marlZ?*t7~3a=I%vSQ$t`udqP&bhW}ED-q@)sKM`#Lm>tAa4^CC$eLn8d}KSioa?2~TU4@N<6F;+vu9>QnUrmrp?OVJD?7-JT*Ea#6&%L$KTSSo?i-IgDwPb0Fg9trr<9C0;dw^N#!zSJ&!Z5;;lMx_`{X|78V9kHPn;(X9yXI@)<DE06X0JDqa(91CFLJ|k;lMKs&)kG9{CGHm>tefg0Bp15E@+JH)B$5U`%dN!`}n$i+s~%#TVF)z0Fl9$FX~Gk(G-(4$B1=Mnny=jcn0trmI<8_!4-`Fgh0*RE7%bW?ON%1kwssJ#XMDk&?Yh{HZEexQZ6vZ45?2iT=zMY9Vux_n<Z)P~qV&&@dCsw{%vo*TZ0dt{|1Cx-}Q`&cyt-W4M|)*BsywM@;3)<m|Yc#yVkKE>dxgex1EMfTqB2A2D>Pv&uMFpmLqJLsGAq#B7bj{Qzvxw2B^I&uvB^7qRhF9E;F~;Q5+YFpY<tA*CfTu@86mllBgNk+ubwSfFilAgBEYL2L{wkF0(Jy3>N?Rsz66D0AGqAvJ_gVJ+&!W17Ehnx<sN<r>~DgNh`Jxg5J~&Q9Qsk(xSPhq{GOs*kPv<`=4=v%%uQ(c(sUgr4RLS{+CZYbxcQTa!~(NFIq{P1ul1=<1A8ANyuZA<Wp*&J52M!<sA9GEzIqUb$5Q_J2du2&*M|Cz~tziQRmE@^^v3H;g1CZJ{*sco=k_Qp837_7-B^JIG*!$v3p_->IiOyC53@s^4&Z(>t#J0AN~7=}LH+po0pj%uzYCWbRT^L82aX%<dPO;~_egfUM$7ENO*UoZ~X9d}#yZDE5vi`D<1qLttFzfwY^_*}${gkbaT+Wl`K<xWS!l8mEz}Jaa13bhm?QE2s7mwFS*a#>rGbW?xiZ5O^4C1%?*AV~nKyMSmGIthGK509KA-O!y$}gD{Lb1SM0SC1}fpC^U34$5Ub+0T#07ypQZQ+SdB$(0A)*K!pza`FbkhSy>|7;e0fv{$d=iHp2k^M~gX@hDTPbAKyDww(#3ZH49%QA~>+-Gfu}V4r>GmfOYHvReLs^c{b#yC*Vbv)%kzXw(<9gk%9y-v(5VtRMnQ@KE)+tZPP{PbN}&Zd_u$l=kLt^XfiJD^mUGLN$Tpp{5;(T7L%<(Gq0ZCB1yIS);O|<;d6w9*^%kywzh?5Huu^MkJ)Vr(_o3Cpqw5R?s-*zB-c}U=+(K*uKPteW)IIxb1;j)o3>?guZ6mn`4cc8x4kJ`V0AQ_wtK8*+ElD=Vh~8k%aO#1z={9PnIcnC48?-zKdnu;j>hvg8M_87?;D}jg@UWr779MO^$KvYEp94~7XxWby-vP|l6X1COaT;dfxq*GFHnp${>O&tAc&MLyTzctYfQ9_Xr0-9eH%8R3owfAAueXj`0#j46qxH0oNcP4&$`G-hEnN-6@)*#$>kJGPML&HNq?;lrye|L23nhB08kG2zy@?mAC*gmCrADCSly$_#T^PxU<;_cgO!$(RH{371pRS_pcM15d_KekH7IA-540Mtcz6uoWeaxyjJMelweY5Iw^^e0CyES^OB1{j_47PuWJWIE)1NC9j|48KiM^zH3s-5#?)=r`K4+w|e|=V>+0wdwk&L=X^wYp4-I{(wo5Hvd$=8zhJcRnqu|w;9)!}YqQ_Cqr=>Yrbfr{G}YodD>H7~#_LMBz}k;*<{a2+Ttw~9oNMg>QUo^Kx~3mpqMw59A8Q8UGB)?o~=)-sH8jjD=ndVDL2A*ARAFmK7Cu}G4G>emg)^tTTAWy8SKw5Kg>VEsJ+0)OP}vyrX#Tc_4mfrjSJp<B{&yv!wIOu3P;5C0her5R12P;WSAQ={8e5_8lI5_m<wfl`vAQ~(>ap8~4y_b-Dr^n9{0>U{$KqjVYCS4EalX2W|f!lZ!qY#H^L4e#HW1=_jTGB1G%0leTN9L!(ULjS3T1Kh7)rrzp&^XdBxmsTgUAmUcqg(q);ytlt<I;*HpZdnhqB(%5{dCfX(AP0J!cC`l661>Fe>c%~in~*DgV8DikhfAsVx0)cJYOLnOE4Ewmyg^=rSN(9nQxY%SHt^sVw}DsG=Wbb3OX>wBtu9QCl%gOc&Ix0q_`B_OoVo446gMPXFk0(!5ZXPkIC8LJGh^M}61n9CUqBxs{-Dyf3Kjyv102leYQ#MqqF5Hh1EAk1SP^U;ffSvLPp|+Ved2I{Mu7%0ia*dC3@1u_es53LCkSRFDV3xL?;yVW9trRtE2=Q0!22H{-IsHhaEega*(@&Q-q<r#k~$V*cNHi8rw{^44e?i2T)W?lL?k>*_Hs=76YdO-;)?Yv)VA~@sp8DdNk>GjafQdS6HP1^QtYFyJF$DVx4VS~Og-H>AYqRm7-f_qKs7czMN}iziEeNPZgk0>i)%<$UAA+&RemLeGIOQ2xBpM)Fm#k+7)+nd+#LfKM&gCg)1o`7h@mD>Nv_(=8kgU2dD>dzd=V$_0wiA8f}78(SqNOVDGL+8N~9??`^vmS-UcW+YmsxQgXlpZ0Evj}=K>(wM#6d0x;=n&HWN_8Ie_4uOt7=Xj9<)HW}ubWil3sqZT*8Llh>N~0KjNf)3*hFKHv?5B_Ieat#`0_ZZZ-wN*Bj*z#kde+6*mdvYPdEpg)LOAj<L?^Fnq5*<YR^8j0gGKjW6KqSku+in$nOO%Ho6P+DxbIUa$?=Ou?zXmAvPo2R3?_B_3iZuw^DhLb|!VHOZDK|<kmL2gt|8qcO&6&1@}0Eg8bcxzwQ(jj{B$?{M<(Mf_>hK^sQU*8ezfk{y{kT=Jc5_Y8f8yr!a3ZR0Cchj6E$Wud(rqk3Dh&lECw?Bk>)3I^+Y?ce#y~b<@$;Scz*?gdA#rg3BCqH5NB(g|pLl}_&#BbSAi<JB<$fBmxsu4L-ph2bS&Mksu2`x=HVaqwd@oPfBuqHj*5hQv!I=jvuU8S5b`?Lt{+Ov_fV9^`@LTs}ZKFIqIB7o*mInZb6M0B9Mq<qVydbG>J07`X81w#!+coVjm3UGVUQ1tOLKxbIK`P-?~0R@OjlGjXA!F-^<by+<8qhb$JW!`~NGpu_!&<Y`ELNN`GHg>5~%SGP;4E(+u7*NAP!;d2{(nw5WIHYrWEK$ZUL+k-&PCF7slsHj4Kom${6#f4~DH18VoKW@ag|v2xZxm1yBb1=A3ii1mF=;qeu@~Vm1!JtKC_#@E<UR=uRCo4)9&v_{u}Gk~V0!6f?jn5tLM+}Gr;Wb1!kfd`1RP}pG)keP5TU{+PKkdU0VCxP1@Jw1o4MtA;~oXiLPBN<2o*F0%<29`FXSQ7?vhjW;Z|8lb=O2x(pay~`ao!c2^)Unj?K$fFNO!sqN*#5hf%8>OJcDP!PQb>MoM5^w1$@WE1$=JA2>X^eG(mE6RkB`$wIOQ5Bx$NB=2C!5sj@3s4dpJP_>XN5{mAgfLrALpj2?B5ucMR4wyTEc4y3YYp06LTGPJP8EC2ucGM6oO)RD)Y(zAz5ZMj^A;$^N<2(gNJAVw<o?$%O2r?zWT&!X~x+tv>;VgJ$BL$}4Ei^4WKNZ2#s>&1NRkclMylxJAU!@YQ8pkt%f?m$V><<L1dVaCL0)JE`7Zp%n1=mI?GjNuxtOlq~VR6T@Yq>{onN&rCK!rTvkY;(n<pqd~@J~8WBV#op0#7joXEU?q>jCcF#~sieElfkiKUoUvqn2npJ`m(LqJS^6X~<wqf|I$1tjkK=&y=vmd|NuaM)Fg<rb-j7cqe5I%TOY+;B<2?#ki#0NeSPNKr@erQ5<K)+Q9hyV*Gbnix&__9oPq|J*gxUmXWP=wuh|C=W`chcBte?93H9WrHlNI01$dODg%K6pQxaqxD3U$ycQi_<UB7-Wu)pn#I6pEEqw4{H9DumvyuaQAlLaQ?k8c#(xK!uyQUP&a54v7cEg37g<ZU|3l8PI|1bfKD*a*|4xiNzM2oo%<9|Lff?gX39qnwicN;kpdt{}ontW9?SC#WH<00i<ny2(RAnFxESfjQUIEj{WaGxR2BE35^UAvS+RuI1HL?cC_e6GNFTz_^vAU$;Fz`W>Zd+`N42sE;v5>kcRIq%#$-3@B9c7F6ys_yjU2cIMr`A$ix)K?Ii%J~BFGotNvKIK?wLnINc16{@55xBtnB*4g4%q(3T#QM+3_B+_P`g<!X0#_4lpbwI4mT+X;xtxQlTqjXU(r-|N+B#f@{n_Pok4YIh4Py9IA-R~15(jtZ<m=tb(gF#e$llupEeoa*6O#6E+h{9V0XRQ{XoAbB3_(CkzK8LRhpVDl0Co3BPhnK$MruoWz`?WKAjc2Z4+#NfbDGyHjNoEQV3k`nBlh$Y)McrN*ikACZB0*QhnF7?i;{n0?(>fuA2f2!`6}RG*Y@A*Ck0%_#T+Uvw>!btySL<=@6xe#<4WTdl|+W<0C?V{DKRdgg{@hZ^VuIxfD%7=PXymA45a@7mkwJvUQOu*W;VH;Aspwy83p$EB@+yx{!rZQAZv^+<1T5Fs(NA0EA^(?n$-CL&W&#i{PZtmP`!zocUW@%0Hwols1`!1;`bvI2VHJrPS+whb7nbmj{d!i3TVY>1NPsb@9l?HL^-cILZLZI47lJCaFv`DwqSE@7QWq#1hnoK9`;7-##Y?uKl$;I_k967#yuWtD=(l27{Li-&C))3+dK-3R{$AX<Z`=sIL2SeJCz^Ep{PFN0alaV0uqw>i{`~-H!9<-=f*U?>;`~J2!&Ijds^N?iK=_nBiAKntDVHhp(KiqYs-Xf!2n2PQX~G8lLkO%HHnw#W5Y^6ABp6ELIbw)ThvI<u0_c0`yc0o@Ivb#PYFCZ5gLlve!)MfWv9%xS7(j)pP%?Z^_6Q7gZ4#drnunF{ma%;UqU0<C%A0@XkAuakbheyVeY_t!H_g!9(wMAlQVals~7oquGbS#CXO6Z)PP0y;k;p|xPE=C8a+492wVI%#pVtZ8&eL|63-`>u0G)_5OCYM(PCqA+7;cJ(gL`AGJLdW^ldpPcK^o-1PgqOxO-a6XRBPrz~e5fzakRyfBqr}AyUKSz|9*CPp#q@-USMsOc)ML)J57>h_L1*fi@05D*VZNTHI?|z&LV+Mm7el2^%BNkpSgHm1VYvY)Mo#a%lIe_KKh&vVoRVN6TI3d5tR+Xg!z0JgL0*V)%>78O?6+_6zaM>xQ0%xl+}iWTDe-9SEM>>@{C6SO=88DM}!VHc1P@ERUG0dtFF%bKt;<)FpO1`sr+L>O60gJzl_?;aD-ScQ6uDkd4KwU`W2<#~^G>?+<i$x4i#{2?gKGY;`!A#?Qt=EOC3$4-}zvkGwKAS~qnn=YxkwV^tA;A7Ezf9>D%r3l`>M`o#ND`?cpI4ohk*#j=P_-SWa(F@#Tv$nkuHW_+PE2d8pPYA|s9jTY&B1mKJf1joLyB`{*K?^XP7pczs+zVr^X$DroBv&?%i0>CKo4%o90x|Akz7b*}mzw(-i#0RG3?W^yv(zcI649&0LB7|8fWOd!hhRN()cqfqxM`NXOuF1jgMV0qpJv3oi?ZPV^MIAvGnt{!_%5q3Bv>k$Fc^Abzo}nCos}EJ6tHA~wCWGd8seU$HBXzz)u<ItE&57tnnMHg~G_MS45c8AyqGt^NS^MhL`hoi6@2kkgju>j(39sraYED7blq8Sat~IxuZ!)>A0<Vt}1t%Y9WGILAYtsotr0f3~V+DK*eL5_-Th`{&`A_LmtK2uRNzM{TX8mdh35|^MVf!+Qy2_NbxGCL5S~}p-lToFQEpc?dx=vSc-#EU-)HW|tB{$=TI=&a5;qOKiR<o*_961`YMm-yt`qWYBhovA76bZkJ!5UzzklVvVR<8bheql8=Hyfoatf#+0BPlL%pqW)e)x}WhI?iSgGEcBEe;qCnw1Pzr7g#kBoD(aWjC)-O`&I~Pv8|?Fvl-Ei<4F#+qhP{kl#9H5-{sZ^uJ7HT;Crwfr6=C48G`~-%1^_#&ToqPp4d`7B=d1hNVi03%qW2S*HU&Qhi5a@2uAN#A%53cod$*pf8wIXmXp3P)X|4japaQ0(lGQ^2*|mh62-RIhmX7E)Q@AH;6-FGXd`!s0czVg9v%QEuje-%##!;X5@96XyUf?I#OG=`II5gz^8if@{-i%yI#CIdu<C8#Cn;x)E7;9S;kpu#@1T?YNWH?Mbf*>mBonmeKlMV}T%*hklVS?fn68}_nl|#PlWt;tijK8fV&Nn<qJ0u-*CWouu#)Mg@cp}aqaIu<^D@UHJ#uY;4Q@9_c;l`uSBOqER;ve{k-tIsb;*=MP(pQ4R44@{OgCx5Q58U~pUi)BE53{iDiP3%C^O~|GQ+HcXx}#SF9pL^t1lJ&?=)#(#_Khnl~8$eVBlV}s`VWM)Y_{6dBU9mBWJKdQes`om39$zX*bRK;fb*xDjZ17WR26dX4&~4a{HEvYLF@$Ow-zYg^G(Jl&|D%QOd*7Qczk0ZhkRiqj7@Jf!Tn%M6D^cvq5hI8jIW8+5(X3I+Qpzi9qx^Iwx&Yoy7cc(uK`i+m3Lx#iL6h1H%=+m#M%#e1CPk;lMPE3XPNaR(R(LvOc8H>Yf8YlWCjCLsc8K(;mk{NExQ5JBme^;6B&GAYZ*!Fn$ew;zaz}6Vl`=LTgfq0<Ug>Y0MsYuCDPxLTQDa8*gd-M;Zd?H^s$&X}g!~)bbPo_C?TG2EPh7$#%n3z5GF_jG&WPxp)ygm~-Oji2>osfU>ywuHlKnD9Zm&urr(tT}79I1sw)_4XXs_3u{B{m>3iLZ4-QH>qg=8)?9Op?U<~&k|r-nL1ek%==}o)z`-!mf!JcpXk4r;ay(L=seBT!nrf2;bec~PJYr<*C-gwnl9)_S<KSC^(`M&rtmCxO#z%<G;H*;US8#=K>CUvNkNp%WIu;wxg!YiR;@xRX#V?-ZLM0MQNM*{pJe(~|5zLV-2Am|i|NJ8ayk`-#2N6b{sKCJ*@*bpDObk4&c)4Cer8lRxG88YTkQ^1^mk_ysh4I$z=|=@ewPYhz5~k+Hg^a-FFxMz&c%XR+hlNKv(H#%dAG~{5SCSoU+J*#=JC1iH6W{3N|I`u`Ay+=x4pL-efy|^nXNKcGw>#jIj!a)-P#NqN%ZzY>b6oDEI(N~lLpTnai8?L>aPyvb8fQ4>J-sQNR0Ol#uCq?*cAN4IefHqr9Cw@QWkufv6XYMaNospurpm-5WO<n8n6b03Fiy#9okzpgfAuZt^DmsZuAqm?a^r6p1<3bSrYegCI%?#PM66YUF8M4pbD6RtGXAI6j60nMj+_Y0(<ggoq3B#3qn2^(jhQiuoH>~Imo-i!SE(#PH0Oo8zLyrdCCdL+m-dL8*I%9HxPL)WyOl4XRhDf4pExhg0hdoU;?y&O&w5O%ojZNHU2vfKjMYmOroCsiYC(GiGN_e%0pbn>jRPHN9R`TAVphT_7)BwK;_6JMM))R0Mmh|}@?YDvG|?t&ToJ8N#gX~eW;_&-5aG*mB+gb?ocJk3^f$I!PRPC_GG-`m3ERF#lXFyMDe^PEhPda`{~}>zTfe#F^R(c8$ZFH_=&pcF<FP*thELle<~nY>sc{Eajun2!?R<8(C6-t56yUz)a*Cr;4;qy#trbo)rr+%ZaKQypJBd1O@O-aFw&PB-fN{b8UlZvQswIxess_O0P7tdFOZT!w5;-IYlZ9Kemf^JulGo&OQ*$Ey{p*)wI7NA+R<XqITM8j+rSI2PMTjYvHBoQ0xg=J0PBBKy7Qv@Zb7$NkTTUw`_a6n-)~_>z_tQ_?uRV~H_@n5mfB|1C3h4AWwCNDyJ{j>fnfW#qw9&0JohB_Uj&MK|qE1!sXqgFrp~sUff&Dp5Kb1Xb^l_e8HI%w|a&BD+3i%tzqVYA-H2;ZEB6DMTffL%wVordfM(?`SaTVS?-(6bd2n24d*2`W8qoVXFJ8yYD|LnIv%7IJo)!u>AJ!Tw!hhhrJ6|8Tr=;gDUatd-&h(ROI(tCl|D!&58#w2kg;14knlik6<BdYQhvhyS3`YL0ssJz|yJw;KGcY^eMU5T%ay15kB@l{s;*+$2<Y+`I5^Nz5HB?w0qJJicrXf!nz{uMv;4rUmK38S;WOBprEl{D1^6cO}Dc%Krv1+MdBk{U1MGRN!kj=Wk_%6ubHh$;Rr?~DJyJs}qv4|mn}A14@t4ktpfR%9CI<Vd9V?rEn0Cy<i-_DjEz3G>x!GfAg6954!}k{L+2WmMSRF9BH$3VsD9-0tT1nke)_!N=Wv*R7&U6d-WHJI}xIWT4l2o9MVOR(F{mQ@;~|Or5QjcTpuD^gQi`;K1%osGC8V-UQv+GE5bZmA+~c#ONeFk11M^LUhaI`*M!49`|b&$c^&JS`JzhC`Z>>wN~-0>Q+xOJ~S97qVoAvO~|0WAXuc6F^WGBPX%<x;>B6Ic=2)31i#=M8NZ;eYy5F`wTAjP!$<X^V~F`DafDOqkN%LmO2Y(`08i_!V$gF_6aH45@$~Z1mrqj$+eLPwJsdn_?iOOXv9LniF6Ml(tI366{vhW;YS(du<5G0cKyry3^mc|pxc!vZasjn5gOksJu3Nw~s<eVA!-&jV%(D1`SgdR};*-CVZ!Rbh6LS7Hn&*c}-dOq&=HK~b+F}$qSPUYQpHEf9+A{@Z9R5zC3RCO|P(;OtDAphG(0Ux|<rkL5v=ehp&s``6s`MN2jp<V{O1Ey#y@rlcM!53}kKuZ~>(u!=O9(Rim4$e1Jmw8}_@iq8y@TF$t~SUQ=ReLDDSILsmy?p0Gn{cwIj@m-6jS=;Jmr{f2jD)I0W!-l+x7JOji9HmTF+zSKat4E=Rr^ly^YBTaBIJt5+O_(ElaMnG=#KhuJ@L{`6z3FFf&xdH=fUVX)wq>?zjsbs=s=A59n>jVQs$GzZUi$`){`8mUN)#Wabt}yLrt(gWuHfLC@pHV9eH(#8Qu>T$ViuUuJU3zE;1nekm;;xOY(O7?^9Km10O_$;ku*X_lxd+DVpUflD-n(W+BQr7M80@dj?f5P)3U&FbxnV;`1-=}2{Y$$gFL8f=R^L1nt#A*8I;3%$Z2BN^UG!JMpuYrLMH>US6X4HRJ3jywJNS}l}l9=KYa_wGWz0fv5Z3rn(5S{bnc!l!ntdKFw;wPY6RMssW>X<S+iDyyTsu8jCinWYw}qw?2((I%GY8sQfrZYj_O6!4cSzo|B#7VP-6|MGJ+pCq&^L@9V{%ZW@4K!^sYmwKqD(u~%IzaQ&}wtx9y=~M!V02)*)OElm1QTdZTH#f%%dU-m^7uXr?_>Lyk8x=&K=c0y1OStA?^D&sZ8ZaFb@%^h}`gqEABZ}IErs)sd0K<@*_$G?@Q=B|lOQSi28R&##dT#wPNytiQQ<wxOCK^vaNPdnl`ge?L|3~Or$K*QsDT!Zku_{)N;fByX?>PrK>syzlW+5JXW?tG6^s;{#wAl?BuEie84m8M(DGN0^mT+wqErWbTB+!jhs>7I#9o(p$>@>R|-Dj5)HGum%UrQ$V>nJ=`3m~d{lLFzu6Y8tw%Do9N0$cZ6nnw@5CbEo}sjimQ@Uz=yHM%G6dmF9yp$9p|F&F{5A(q&~g;FxJ{h>ojLGDPPKbxMuSrLEgTV`Ly2|@fQpd-2e_sYa8FEMkv1uPjixV0kTPV$H%3Y(@-?Bnk@YJ?!PhuwjRrl!&{B$6hq)}!oM%mFwCcaGh}gT%5@L4dkC65cC%*6hb#MSeHITjl1#;N1NjJpQz<OqC3k^WQjz!~_9FyPQ-_fFNQH21nL5e!<IE(vv`;#qoo+eV6D?nYdqJeXwQ>I@17zged?Ig|mf4j&-OQu)XgEW@H?SAK<Olxs$B%2&{uF(`$v*FT!(`6c2d6S~9L6^&01k!++~0Sw@lsAm^!pW>rvgv8ZOBT*8PDN6WTdViUC7-lWk?6T+ug?JPA<ds)zm>469R&MLIrCy%7E2+}3;&6Wt1@j^%mlJ4lKf}O6igdp(nEF+s0OK}-VYwkssC;c~CkA|}k^0~IVsp`kTxkAuek|e@7^r`eMIbrr#>ji6cn-n>;^{?zVQ%M@5jY=Dy<KVwaDB4uQU>rn-U^2}n9NoX8=!WmO$2<H?uppa)9mIjfLX>wx#JP3q3__d<fXnh<fq>-2g8A;#@S5)p=8Ila$Y5jw_+H87=O?g|8z1-JVkak>AGwyCN4;$|A`F7LX$nQd2k>+$u-2q4ZuNHuxWP1ch8Z!-)O@p?bO0zf*ZxsEuWU_y@^UV4ug5SMC-Fc|Ze)9H<;Xh6awot4uK5}cJcr<<V$nq=2fiLzRSzqdAy!{Yt2!YokD}~Njll;xv$uNPBy(`uz4EWA7W3++Nslc(xxq?M##puPsle0LETUqLlr1x8cIi^&$On1<>Ja()_CDVu(fvz*)Z<8OdgcU9qlfbgFH?^~eNd=+a>rVwr^3Fip9v+je=*|`pXY{gz$LAz^WU4HpDd7-np%D0L94pfuiWH%R(CAcTv$Fju)qNg*TFDfmIs@&!LlB^j|`=p0&kAk|7~`5E@U51TM8KhZP`BWs7NnC4kU)+oXGD}y<HpMzRCZQn`$YU64jG1*Se^&EiVi;H_GhDQ2{NdUm~j791@zny+vapOz5Kgk=f{YUsxiE3&)H-f29yI{5CwZXuunAhrL>CYbgURl`#V&I1<u9H%cZ>;Sg-yj3X%kUbn=zyK_nf3p8_ro5@rJ0gPVE@d?6@s4Wt0@Qm_?S}yCU?VPSZwt&!fZc5k~*3*ue1z|zH{h<M!RDV)^;Z1355uI9c?Bwbg4CM^zsONb;iV{ah)4ZrN34lW1Rs_lk?>Qy!)xKn%#d>m&h@`UOpQDHphunD1^<rEkO#*L54NmcT64!G@J;MhfMKwCfxNs_ryQmn+f+Z`-JwY_UO@CcQ;*T1qk*R8vtGcey@vrOrrqV~jp@>~5d&*j{bJhf;!33w=5O(qYf?``ARG@8YM=Lk+NZ>0)z1%rvlG#D@H-H?=gWD<pYey$FvwssC^0gm_LMZ5|f%scZbelr@-bP8Y!=scKK<#t&rP*Tv_)U+LfD%~66FMGVzfH$K5<X0Ts_cazlBR873c;@0!DLMCq$qknfKH!6-oFt=Mk^-MWy?^1<lQimG<yS;vW&O3;NGe)JqSCT298Mko(cRh$U|$vMcN><aHr4fNW%;Qg9BW4>+oj!uP-j9l$SgdC9n_53yB|jq^nzGE3H5~LE__BhasWU3T@9?k_>%&T`B$7RS2IN3^ZX2iF>f8#d^(Jpi4$)sM5L5Tkd-X5w^jGCi~dCx%b03z3$iIkaW_e732MdWTp?ZV%oj|xoT$LBuscAB$|0VaZir5R$6HMe9I!Sg}ep?I#D+f5^V-&)6f&iGhJX{JQSO2W%0t8VC#Q^Ape3<N?boIc7cr)vA$-XoL6G|ka1C4B6k?~Jd}G9ngNR}@*2$OURX(w0n<SE?bQLc;0%GpYbZ%L`TxwXbrTmP8pHdY;6%seUA|;<Y6#m{m~jpc-usZW5n|`=HJsOon_eKKU@8l!rG}FP3@GXos$KnXSK&|9$kiU(K_d61+;!5nSBYG6J=sW;d3qgro9Ce;#vq>1ftJDubY$8~i48s-3UJ|h5;l-~gI(_eK^vvEsbyxnAQk)`K@4RsrtwFhi!b#NypG~EhGTjDJ|#(Qyr`aOS~CUr(FtB`;Hyhq5D=&<U_*SvB-Avt5mdD$p;!=pPA)=ANDAcW2c<X(Ai!6nX%SNKW9R3i2$FUf3JByPK%N>5Y5YzHS^llf4$_+tZex+8y%pgxcWErt2<?n&Th7*iMJNerfmFg=QoUjWXyD8Z4m2q%0W3sH+eF==UaNHeFY~sXYklZ`+Xr&5#B0BUU>{h2Q#wss1Qt7}ma!oHhqM-x|04o=d!R4Qd_Mgk@CJph;hyQm)rEb2!CH)tcs`~ZfZbWG8B5?diLbZ@+B9m$hJ%`475p?4o$h?1Vzj*~(dWBa2XV^^%-Y*JY*=bL=MYuWLAlGCYR^n~a|nN~_^y;iBqo0z7cXo$`DKCMOGkBN4$%^fJ7R`F{h$j=fyfMd6YzdQV6^@QMeulmGGSqX<!LLFfH69#o6KW&>wPP}#4U0loFuCMY)697Y*}o4#96^Qh(Yb<z?VXz*q2{3VYS1PAJBs?be#!xA3ad6u@Uk;DKO->Bg*bH2rjU=^WVdBl8Z=xH2O|#FC!`I3>;OT+Y&DfD0RNgx|roEK<U@%S(tJ<uM6a;IEM*r-%*oNVtXS*bd2Ch5rY`F{EDUZBZ7xUpXK0z1>_Wss=TsKAxA|#Qcm8>WKr!KM&P*+6u|eDL{36SA3E6Ok47FOTT@#;=r+}9C(;4JuX_Z>ww2HXJ;&okuirYo*5R+EF#{Mt+fYdjbF7Amhp(8+c3Aj)nRE+R^RLMSOJJ1(8Vb3b92!TgNb-F9zv!4NIX1X+G~k*75nLRw!`^`>OxBUR6A7#tJeC~^_0uo77`qnw&)`j=rFXP4!sURX$7u*Q-1DMU!a$iCbfCSmB?VJjS!VHS!Y!7{1sjuyk&VH~aOb)DSm$64ZrLMuI74I}oz|a-E)A(eBw*Utv`_P67d<>Hra2UhF6cTzTN6QW4S2IIJ9{tubc_?z&$J{j-CX`0r^&w(aEh+&t^`Y~J_F9H6!nPfGH98lTwdAU*F4H}s{MekHo?XK1R!fK=i;u$kyoA~wBQH02_dYU3Dua}mz&b#LDT%08!Xk8_pjg}yY#OVIaHiDfHcsL$Y_~~x)rF|+TN*ddSbV@0Auqu{M;yOx*}_}q6}_OM=u|5=B7to#pq+ZynWZlMq<OQPI*AIjMTqMa$rrdxzbrba`sKOW@Hm9ah(nZTk}vJs?aLw*|NK*txEsPaMd%JPUBjDitOO>^XX@D32X}s&lS+}fIF#``?7bdTkXTOk>bv6=^8vr#*if@T%B$D<mu6-!VJFRotc(&Lmwxn^bh8rQlB4$P_<-7CF!Hh{;U!n_4A_HkKcn6AfWaNfHXR2?0IB=Yy(>Dd?WX6!~^0Vf0^{H=2f)oYDt7=%m|cAtd3ka012mw{!o$^G@hT3-2sf}%}=6hYXD@n7{R!Z2CLnc5iAyFiZRn!{R;z*)duY;J(V^OyZ(JTyUoL`l(h#+k(j*O9JFsp8&1#ZWddt^Q?b}`)?|-@#C7R4P}NzQ`;x-6q~&1#yxZbcdMZ)0q%ff{dHF;zAj{VSMFhXYI)ex%z$y{9U0AANpxM<*3B3Fv>ywEq{IywRKc+qew7Yji3MNJ=M->G%{Hq^7Vpj@nDYTuE3*vyQF%vNg(kgD$?+N%0PdQZ6g_;5LK09Grko+;<3r{S@TJ@CQ#Vc(K9tbjB`i&HWFPn#-zm9=#{sL4U&6t5Wz5j8+66kV8*hz9>A2sUJ@CY9ml6r`h0@}NaGI+-baqpHW?;hlVFE`Q_v+-I>%T3YAgPP?cJ%XA^i<P)A6u@;G;iE+8o$0Je#-~>y4?y2Fr?7`JC^kM3Lf%vji8Pq{galv(G~&b@eE1)=CT7NUB9_wOl}=k3e*sq=9ssnDV9~**8D69#-6RJEmRa7`I~oJ)=)i6&V21X60|=pn3X+T32bQ(~8<?73V*_UbeJ6=qHTxw*&x83X5uRdM@pK|WovzjdtJ#_SGdXKf8|MV<o1y7v22t$*7%Uh*w*`ah?{Vr-=rXc!M|>#wC{LPoF;wpge6>apcsVMtA&Kcvh9}6D#p)}0ecO6Ge;b+=@HR#`^;9{~j*AnS$3*-4^wMqF{m0D_nT-Af4%HYB@swjMGzG#b<to_B!-v<zXbOy&_kHr!^uPB;MBxl=U4H!>!R$o{rAYdQxNup}HP>(Qpe24S^B`_8dxG{&CU0=4z(K7&+%Jin`gK8fez8~H$@PT-MifG5F4}1s`rViMAkDVjeJkD0qtZZIk#LwmntBK0tU(UYudMyQX_#QlFNM9H@yCR6J-r<atOCtRqr3_qd_^qwQ}05T>*)El1vak3(FmKEeU4@fh)Bq+3q7N%6^zssEM}iVTQTwxNjL781>3LI+D+)@YbcjjRx7^1g&~36bzGEGaBG|&z)N;tfK2BDx4{I4KH=#0p{`b5?#*=a&(^#7OB_a&-&Gl{!>YOOd6Ow=u7wpTam8_*1o098e4b+^kR!lMdu@X~+myHsXcO$UZ<&rj0AOa9M+XM_j)Ovj48lnBFwHm=;>!VwnGH@JD)WwPEqg#^B?D^fx%bfJFhost!`K83NT8|8imQGzoGtfah}j02hptj5;+*I*nqWFl<g&g=A}Bp;`=mq2${`v%gu@|ZG&(5l{hqp?MejL|DDg5ORt=KFOwFyS0%o=*R?oF}(-opQF+r_ldwWHvqCW$rwB*Ftf}zzm8#cC`eR7^M(;;KOb}dEIYY+e?{L#Ylzss;>rjyJ>8qH9me%Cx<4-i(EeMeZtH-egOlci^Sv{Gj#dXkEtb0N`!-0kwnvcP7nTz$A+p|S9C2+}Lv=~w1#t==~KpFKcnDhT;=SnwYV#33JG*=>Me8?3()CWd9V7o5d<)HF(v`mqnN#<fJTfXXwJ_lyqiL_h$L?N=VsQK!r1#ucCOM~lT0*#W!Dx?_6Fum@Uem{B0W4+^=Vz2(#4a2veU{|#>)Z<jKqY$*%(Qtd4vZdoA`dU5ra*rJg!FngdwP#ye_Jq9h$5qc812}k`4Nv{c_?Re~prWga_u=)F@(PEO6*$BF7_p@JB`V7|I4{HPy>kK*r(JU%5*3<UXIyk;)D1n9miDhr8Ro=NdneVgql5rp#{rop#ZJwwvQP9_C(pZ>)>}>#bAB?T(M5fJiX1GXkzKLHvUG#l1Z!R@}hd<0;VedqzDLAigXRFQ_jP`x5@MZ9c0U(K}Y8`5VWs<xveS+ZR<<e53fGxB^WOQK8kcYd_<|?Lk2hjON^e-oeeMd-jsnnT=89l#dI2~)itmDNRNW?S8^0SmpzVjQ{U^K1Jr;<qxS+`%9u+C$0V196a)AmwrP~cr-_(IWeVlAF6!2MI^xsb%1uDT&fz&6+6uOxvr>+%ygA^ntV?~0N9ltrMD`0*lJmsK@+H}Z-m7pokghNzW9(kRWNqSoRvn4hK;+Ns5v4tZv*aBB8@hSZQIKjOBq;TQXJ6Tzn|N3BQ|ZxZU^k5kw6eS>ur)|(;f^`q^j13B=y#%JM)W7xVwec>;({S%?l|H~R)h4I*wimpTr+Hzpl8hGZp#!G8Ah}f%q$Q<FYB<k0t3|o|oZ5k~#tvS3+;QaW|v~2QmsR>3$T&CixH|mivg|OgH^6EStAjX^f_*}jYt5xYcaUAH|!c6a7<lL(vY|7}I(Ad$Zk+7FuTFjxnOQl!04(8$Do@U>f`v}9?AywBCR$3kyVdPKa%I~t7p`oKd9@Fi0BG<vL_0{iXw2|P~x-geqElNRq9U`nef9~rt4rV}TOKPDDnchjF>7{}{5EHWwJ#jc%@G(6Rm_(Eop*JMPyR->4+{yE^4cE5{fUg~l`8J8=Xqu>tKU~hWrE@U$r)O83_fzQ)ZhDsv!aC;U6FBD{UBUn*gK!A6R$^}Wb9M}4JbZE{cA<vftM!~VK#2cQ<w%1H!G|@yEPt^p9+BwA4(Y}NOG6j<v2<JhFRMVydVP@q*UwQpHY@AgCFWbUS!WE_rJ$i&RO;N+EKgGwoav}2$aF+d45>S4Nd*~E_8zHus6M_qw4uY|(hfMI;{tqo^rl|zSEll1Y;gfVqnZI6d4k?d#N&Tp@$zf@bPCzQQA#F$3ZTlk<qUa;9#Cq_MAe^8iP<R=arWHjdSCwvb*hZNM1o)pn6n(=ej=&MZQ~e^_QCW-ia^@`WwJ{Bv^8Rq=CGo`UiV>-W>-##CpB5dhHSsR;BGKwriz%lTIy8Xf^(Ee)or=|^Bj8Gq>jZnJ)@+5Ihj}Jh78$%m_E>8yDr1fG+>_vsQ|OjV(g;q%Q7GF$aTt8M8AJS8aK8^bvZRm*`QnL?`D+AY$rvd79)?bVI{8$x517mQUoY1__F!HMo?zYrjg+~*1yVf9Sea;^wg_m{24A!BDqN%hOV8g7I7et-)<)uQ(G215~H$at!`D@QJ)InirO@NP`TcxC2+geQ}{@Sl4yyVb7Uqir>A*67~}RS9_yzf>TvccB=!XsZ4M(!^<%zJ@F9mcM-UhlJE%Ur23N|Y*4M%`7e^e$$k@|t?*<WYrcJlJ$zpftZ(bn-#;voScC4nY2J!e9Tp&7NZ;I|@xr-Zn`m+NaFmcn8`dSc5!}tfqe^zexi0h6qmo*X4I4@!(d$7HfeF>@%R@pyA1q~NBx_m}4wolc!iQLAl(N=kqC7(I2PM%{bTVQokN{1S%x-sJ<8=*wt@OU`A@_12Q9uF;q&EpE=Xy`;8EG=15WstE|mqy8x74M{a^-prSF-se{Gah3UUt$(7Cim{352-u+3{AzXd2M3ZN!lX$QfnH?$xZ8NC$rNjUf95Hj>n@MzBu`3bHw8{r-e;E@Z>kL)}%oLmD-aG^jPJVA43!cdGT}Cg0K^GbUMUg^vAnPKMP*Wy_5mkBzw&8p2T1)X1LLFTt}NW>(lo)Cw~nzUq6~7$1sufVwn~jmg=YIWP-eSO7quK`yoK$0MeG5y;|8S%-M@HYgEl%HXj$`n{LeB_E^(fuyqQSTeU<i?}-!Fj^QISM(U&K3Vcfc%@+`88MDj>xi3x_9GCxBkdQvEosb;fu9@#IB<Kg5@wy<EQ}YPHOD%Rmc&q()``;(pk*=!7@?qPB6K2&;T07TWuo>9Z1Cw+sR&an;w@t&ljRO)^U7W8-U+6l68#682qQMm(D}q5_hEZ)Y<X`OvT7DUtHWhQ5mKVS8xg&sHbqOr&|C^y<P^$oVEEuUGV=mm#g4ck-TWPjz1t8j}vr(O9Jjp~TE&#^&#;(0JwYxUw?7sb0E|`?`Bz@6RA_M4jw}RF<gI&lg8o{&e<Tq!)g28+HCbo7fTru=5wKBMEIWblWPCdX(MjZI}#x;!st^cWu`L1U%sTdhY2dy|`>`dno=>R}O&3Ql~{%?x<Hz6@qJ?<Ie-GC+c0+mTR&jO|}y6uUXrC2Q`Svc<FgkZr0`lYCn{?ZO(J+B48o;`yXZ02il&O4Vb!QCsbsbG@D2;A4zg^DdC${>mq$mA8{RR{vTEri(CCYJ&k=u*lqE6kOUB|lR%FSm0UMTc3C58kKOL7LBT3)Y4{?o{qBKY71!eYPs4;g%d?XetD=QnuP8SuOO*nP)7(0SjQXHL|<vQ&b31{(<dQDZ+lh626j|X8PHT0bTv<Y`nL$nMmj5PyKs93s&}iWQ<Pls*RXl?^*G-cZn4?GJb#`qK6X~@L=Vt<sZi6^36MY6$VRrZ~3ERpa)Q%Kw8Ay1`SK1NmO95_ws|uMz3p)F)vYuDSk7fTSbh^KOp3KBGQl>QEcSpZNQoqvDYiFgEK#Y2o_>ufOSjrnxdUp)C$~{WpJXoN8ybybRt@>H|d#3lLMFAR6?6|YZU>vti%DGk-9QPl1~Uq2<3Si;T-5dEca5ye2cjk7y<m!&&ttca#t1)=UW-lCF7P;byI#qd02pS@PibFawhu4;0b#)So-{?$I!4fCA^eI$6{b0IJunSq&6U%q#I0HP=k|E7VDctYg@*(_m`_eYS?PsTf$cdwWW>+-yE-mQl*gj6I*}dYr(K7{vB&#Me{dD-@x;DNlL^Ji$C6Ojmxf{WOorYXjRbl!^5*udINp!y$}L#BakDlo&6FZo3*KfXMIA6Rm0O3hHk3bqp1)Q{E~CI+PWE<P0)bc`<RZ{0||d7;bn^zGY)$EZHa;a#ezU~?^fz^KYW)?y!6v@o7hP39jUlV4z!d29Qa9RhQ%H~@8SJ>O|wSH{1~L9U3#e`nu!gm66)(Jv3MzaDyqWqRrb9o@p~8gy=ikfGX7dckqMN{ViveZ#t9nSIZ~^xJAFQgW^mODkN2m0N0wO%Poa9HIQ~Ht`)UY9HmPz7D}tV$n5fCLmWy1-H>2g_K&Rc*syQ9^x_%M-1}a<0cI>7a-_HPNF*U`iNQ-Q>V{kA;3Jld;4NzW@^h$F%&gSG}Fp`JwQ_qF)TVTbqihE7#6(!^2Bp|_2MUwzLScY!It3l_UpU`u5bY7jV!kzn3p>Mg2Lb*4r)xGugY)@-<@FI@DGZ|h(bXMJtN=<@rW1|gyg{q9<)+@F<+)CN8B1*NpE9hp#CK8S3**73T%J#+l%B@`BxsJ4flTf{$>7G=XX6Cor8qJ;n0B<3n^al3u!8mBkjBPk5{S;+1M%>X;-hp{K_d#fpKV?*>2d;b=s*yp*4typW^z(*9$CO?}`Vi;a2!bpnAt?mV*O3PqcuW;R21*XXFUsV37=c5kNUG|_tYsfs7NHs0UEx*yJhWj1){AQ>&se$0iKD2T4NtmRfjA!f^@aDG8;SIy*9y7!s@d>QM9CeA2}MWl=bONFgsU6CfLtw=9w<A~A~L$czyT~GdfF$V2r?@UK8#%Rn_=$nCtwcuw<7MLt*JyokosPYgasw{3Km!_7)<eZTSU24?U15%#}2Vy#MYov4et<*1Bv7x3ctey$`^6mnkOfZ5MA12sO5qMCCDc5;=PNsrT3M3(e-W6=E%3!1DU@NQk1iFm!EazM!*ALsE9vKmMSU_Lws5FXTYQ|hFCI+?!epe3NgG8TNUjpU{|oSf?FUWxYG}718iKwk01`*y3jakoEcQiO#|TA?)<AR#D8Op<pbg538+Q9Z!neu_&giDhSa6vFgLdGzhl<ZP$o%;4BlAOv?_DqbcT?t=^p^>r>0JOeQ*CgKN>^17pbgZ3x}9Ixs~n**hI1EQ6<+(W~$|~DqD+bsuc7p%|-FWgQ~zI0$|P$W{NoYL}D?6>3bPQ?feQyJ%d{><~SCQPB~J6XgiQcz2Fgxc_F3r@+JHG->xRmVzsT-QWV=0&87=|S-HlBy?940qU{QJL7v-J5X*-Ei>Bp73^DK2pfz|;(O6`3>68{{bYnO*C`ZNS(E^T%3cVp;zfvG$4ca7FExb)3X~Y0b{U6i#7!u1v?HQxYMjEmaaZew!q7v}-D;Ssx!%r$_W`2x3&;`Kwi*J=3$%qpf^W(Ag%!Xh=K&%5&R6bcBC-JUBZhah?&ElIBH<wjLZ!fj{vI9LQ4K;s`erw0phB<JFVlyjPqw9;tKS~GCw=ELC<u~ysZD~mA5pD5@rrpZFH_v)(?&(J%ff$yTa<nK0YcN&z7O-&8jEm%=VdREn63x&PQo3F;`#21|$PS~`>#7P{0%}syOrafs`W`hLvq7g9qbaiOPE-rDWm+VrfRq~u&VcN^A|b96V6M^_S^3{MC$=V7C2TR=azH3ZnVo)-P02!usVxUtnQIIRYWBN#NXIxNP!KI|1lVj7R-VJB7SVZDCia@44}yM_bMjTTv>kCR)}A{7hy&eeSb9KdEE7N7MbVeVz1|UZm>ecxau6!&IT(`>evEQ)xYK6>cyKbMTdUo!zpD{AgKIqbcBpv3>%0@PC0M-8e++#96KBLDR9DNwwtw@g?p{*-w<NEA8+Rszf7kznZWr_OvTN3Jsyz9?@K;*CP)B|0xnMZQ+1&hSHMzQuz88v~5qlwASdHat|A*s8{%}IaVL*(dJR-Oj0<X{)L@@p-%(JrF$1+Kl?KgDJyo&F(Gb`}nA^wR6I4eZ0Wc?7|*a)fU5D4u9s{=!btY_{B;)FId61BUb^87Mn979AAbWTV<D-^L9U91+tf(s^`vBvz3aF0(fhkhfagNzyIf@dHtDwNkto;as4`YDOni__92N40@jw%n#Nl5R-z94130>5-KyA#EfegWD!4Q)}0zV=o&T@q2BGDTQaH5|nV9A`bGQN%I}hzT}le-$T@X<s7ABKpihlD;2spKUXrB=fA4Y+|Gq6Je~pbE2TX9tED`SL({w#kUUOIo_Lroc5ISqE_2-3ZpC@QYc2lyq@8u$zg8a!*HnT#JFo?*?bs;l6jy!^fv)QirCeg{%i$yAl)6_%kU~Y~PEpR585gKSm$kSwz_0MSWJPdgOnR1wkepFsqps&6F20eL;Y%;c6h#bTTEqN`kCIN~_xWuVzJ7U<irJV>cD$)wKD_KBq*@HX>$IuyyJUufp9&>Lr!sATXDl_8JliF|@lZsPwH|gU(<=iHY&>NHf<8>!18FQ`U@5*8cM09r#TZ^rv3To?MSX+^{=kG+7+sg(2v}&qZC^`APiAg+i`8Vx^C5Uh_AZOJqTP18qs+R}^5OFc%7U#rp7^`l1xwzsgrqyj{%&6HDXh~wxzcrl0j`oUMMPc$_A+x~F(WeTOTn1dq&<5m1}bNJ@E;>+wviITp1`azL{gWY_&B<V-6G}cS%k=5xyR|I-Qo_U40}wBI)dFz^={qVkSa4^i$ofdfV=k55sPOSK&WOA)6a+^zP;0$-09B6T^_1J`K_&8-4quwRHN6NACpUzU%<d@X=j)5h)g(<Gg_!SE(@9m{x;cL6j_F6Y{iSPxgnYF{L6<NbX<K1M575rkmrVmPqfKRA?j}sJk@H|%_=DUVS`(kRXNhaO72A4A%wO{+SrIK@^aPvpXQj=4idF<^!qiIO-FtC{0i-jKJu&5XA6%>KxP|{m#Os3e*^amWauD%Fsd6vXr;DCGT2^;iN<gf>gTBBB!GFhN4}*P#uZ#3CL-vPryv%!p1*Sp0!5PnQf-Z7phK*Q+0#Vsq5zPJVJ?e%BXCwDN~-*a=j31+grMuoP*sW~I~<y6xFaU<>U$LG8%iCij?gR+KF32bwf32<4DOM5t{$A*IAzj~CZJL%S!ZCZS%QtBmHUg2t2PFxcxAU*a~PU}l2Z=_8PlBDLg)IXdkjaG%nyuE$_O*SGZ*}eb^*P_@887_aN?(aghp1~IWReXsFF=9*mT9DVL}SP2#0hr1d#bZ9#?b8!mH|iN8`JnN)HT7cd7VGoR^^-N#({fGRh~odc%s&u7#Kji1B66@TK87#RJKXiKqf0fh)q^T%}4ovjZdt+JO;y>Vc4D%q=pBYwS=nuLH!1K~Lic8F_r&OiO+Keuz33oL@VZjDJp75QL>>H<4`%U<2Vye_%PrCZYWaU53wh)&K$hih^CWlzcw12eK7U<7s6`$9xVF^>dwEr7Bot!Mk};)N9@=uirv($2icN?Z|-<c?(m8`LP?0|E-AQeX&7&LA(A!II#W{q1jS}>u=$nfZ`t9OW$9DIfYSae!$U%Vm3(1bBXfl7J--*UCX=O=^oZ5IzC@*=twMv${!$H7{dOGf)%e1NP!PUpZ?JHVkxQyl1%vIQ+2!Iq$||n&G}ZCIs)65k@h{*;V9NBZeF|-#v7<BNmvphW>>+X{Sd$)SUKtHimNd*c+jAssf$<~=Z{rqdvfbe(ea?vpy!DBp>bwBUyI-i^uG>v$^iv^y?>-gjSFcBX@j5H<DRl#yz$sfOwY#5l|3!IYScoBl30(tk5qopP;_c}4QP&!vWYc)hJu<7g-BE+^NF(x-?YInAyPFC(6zteS(6rfizVwEMDTEl`U^^&+M(898yx5eu$^%HdqxpyRrV&|uKLGW)1oW<6r+XBw#__an;tQ$ID9GwwF5*kd^kxqU@h%?bx^T0zC(_tLCA}oOVcLjB4E;<ERT=2%%JMg4|G^)OhSOV&`k(g_nl(o$`H8QL3c;Nac8>t;HgkwH6vy2En_qmi{fX!XGmwlRF#EHC>>HO(0fCx#}|Vm<SOYsL;00>s2$iiA@N6%qKNYrzxF;AK_7!g?~kw)o5gxuHI?f-4OR%gG*1JWI^VeZRq^Cv^JbnQibIHID{W8C-9Fi1Lh;Srx*e}PJSnZno?fOTrgh2J9=<G@3#k^{&%PMvGJGuf8cG0?>+~X(NO@odQ+ya=8p+PQz_BP8&GgZOpZg1a9k%m6i8*K;d(kUg%o8)_o{9BH>q3?EpO<1vS6|nqn8}0iJ6VG<<OGb>2+;p!tq_~HLXK!id)*K-Uo}y*FrW&OSrAs6|GF7S&YQiLs!io4NrFXE^*Yu;))l+vQ!on#DT92hhuW{MfiCU)=sI^2rWlurpC*bbG3WFy&fpBZooLo5#rv@)f<r2#oR&#00b98piZ}10H?o839xyd@81c}XqSkK)R{_UiU4UwZ-UAkTNWCi4h|n351%`>dlszoXzU_Pm^PJh@3B}(%uE);}3AITU+#UBlcoTe>g(BnGC^8~LjJ8CYu*aN_R4_rA8Letgmozt!k$p9|X5Kmd?N}hy>u}vMFpTNlPN{5w#)i&6=}SwJg>-Jiw4^eQM1#<2NN%Gb4S@L>E@e@xw_Du`yjlFWm;sp0eLt{fG=ePNwLV0IREr08L}h<0_CgAUsUh6j0q6D=Gt2piI?l123A4&i**@=!u*B_VdM&+Hc+7$zbx;hm0;?H-Zka<Mjco&+yB$5I^-#t5e=l%`vy^M;{i9Vdu%VDA00a*J^ZpGsOEx*8MhRT!w{UiUnCW5+&+p>t_<W^DdR$ZOjFak`1%dcjuei)%7@jT*Md1l%(tWAKRMll3dTg}T&lk#l0(@^|%m;&X;4LI%V>)@RTuDw5?tvGNx7x?(2QTI~#!4!t3;_w(?h?UsC8vl=%{0CBUp$K*$I!w7s&Gzplf?=4SgBR<s?<WeyL{%LY2{iBlgRwC6%-fa&%Y8+LW?}pvkw_nPxe7m+eaMr9tcVLfQ4o-GZUs(g^R0_vqr*m83Dw+Uh%;=cm9pR^h)Pp=VXoX{2zcAfvfvy!poWYz(iD`=DI=wyfS@B3S9snhf2I#N5i+qM_hGtcjg3B`5VITrHvzF-=@I8mzTB%u}IMX7gJG>04*M2JT6O_ZmM`DSLVDZ5h+BMBZ47|b&v95wT$#A?WQ{f>Bz|TXVel(`q?ZKWoK6KWnxoD#ckr@XruV$Hw`5^apKp(wcVDL>k&E0qntzU&T?Z+I@`!(&ANT@q|jkZsz&hQO2xYAL55&ZvI~vIgwPNUgke0a@!Mf6*WrvsJ$&V$F)H3&s;_<8z45?&$oL1P#B>u)X6R%)YZncRgWL1>xXe7eMTJsn5amh*x_diFtHo}Ou>++`oR&kEfqAb&&B1w3WajP>;zB|+RKtwF`gw3Gh>in2SUQgbp&xsk4Wz)3ESWweje*2IJg1Z30xx-z_}Ixm_@=_2!E;Im$};ewDrsYjnMOE-lhF=wE>;a!rUb+};=gCIBpPQhu;GS2-tnXur}!R@CVuQ`OwShZvNyI+Jp>MG-u2K1&P@_)RtWg=@n;ZsUdrH;du9^NElxKomKCbyxok%cYvAEuSz3_kWODXc<73vQz@tpZ2kAg`1eJg_o^P1%1;JuQ*O#3`jdmQ!N{p|U<-Y5#VH}0wROJdR+cRNu>?%@^o2e}mc*|<*DiqO%l^t`rSOK|V`|-2iGO6_mc$6gzo;8vUfPqFTh!4hjVD{3uMpXN1v1^kLzT|(j@bG-bb`tp>R<=VElRMx9hOhos&ucT6xgJv0TvieSJ@uC}Fl2$x4w!YH)nJ9>0*GG|zdI)&^Z-rZ!j}-75+(rPeaFcQH<fAFV$BPod2OgZ>Teo1)?lk)PREsg7}&V}oQ!I;Vb2At>`)GwL#A1VE<Q#>m`VqQ>NeG_X=`S|KsI$S2dQJZJTaP0_?F@LslrxM;3?gq&s?9I$O1tIxf2=bTZGsqFGRmFjBq5_BP`MqiLe2x53sUlph6A)@!%nVn0*sIXsos`49b<kAPj@jTZ26UQ4@KyY>AGo<ZCRW{ymfH_S&?-q+D24chKpcQQ_JMCz_P}EUQmH&DcI1I!mt{W)Z8;b6V=MiqRbyEVxc>Csk~-D+b*_>xzkdj?Z$%06KAC0mZCuOGktQ=&b8BivUe4fCnIP&u66r0S{N%VAbH<gG>}<m5+C4!v&pWVFy$jVWZDrF<Vun!Lu3me~-@310q1W)PH-~K+Jh&=)fe1xuNTfKFRw(`RE;*<Rx<ZA<*JRe)+g1=pgQrqoxy6o%V?x?u5gdxANJy-t9YzrL7HES0ac!KQjbmY1n~S%^-SF8$@ou(2mbBhhHR6)}s&S8T4fH_`(;<Dz)wr5tn~9l0;8~cSOR7I9E!TYerm6i9(Gic7f9q^+(e(|82bY%<fZBV(S1q8qkA&&tn{dO3<Rc5iNNf=6sVkwr(ZdI9cY<*_a(MW+Fbfxjp<NIC7;A>i!5YfepCtMBO);Fy5bwih#?ccelqepE89?MFpHTJ~$15M}M&E(xhqnCe1ibplW+Kq8__6+@Kf2eO)OWH9g{c4f!j6?6KS&zKNeX<VD2KLppfRfkCKNaitUiFZibC;3G>4WCg)izS+587nQW^=EDrc-Si)<AdC>#2QbHpwUj8rWrhQK`Vd^wKM@J0j8w6kF6_5hnj8itw41k!xq5}adlmouG0GmeLqEHrIj9vuO7(LCu46U99A#d1%-->v4#cL2uL91?8~`Z8tOo!ggr*Ka4i9YA=H3SV7KkT|THvEYA=V`TF)eL~#f?9@$y8;(shLg{tDxydA*7P_r%kYwPax-p-A1}ygAzj;Z3@tQ^#qM(sVuwpBT=VMwJaw0T#$7)l>}vjs3T@-RUOcv3(XK(fx8SY9Yn0vA!cXV#WO~5FhW5-52r8p9fwIyLtRZWn-0U0ch@S^Gw6xekRVF5I0jj*g<S>mgxzLXB8e#S@vnlN{F^Vktxu|L@XBMJAA`ULN9em?y*i=8&c5b_GAi2wtCb-^%oNFrAm)R`cI>VFy3M`T4lgGRRK%$rx?*aYbR^^}ox58%ck1GzJ$3FJZx~juhN|2vpr~~d@w58()I>2h5&!XlmIqCWak)@@nyhwBvkYy!e-<KQz=r=^hyHVc7!wi3WX8A1`h5wUj3c!P5{M-5MzOpm<b0@zi!dkU6t;zy3o>C~Rv?N7h#645hznvG{J!s2(c0NUP!(2aW`Y|fM4i<Xsb-7)BwKQOaSP3$QNjxeu&N+%Nf~_pn%r*?heXnrQ&?dGLavZBRM%NO?z8HH#g75#A}TeR)D$%SG<Q6v<VF|Dp^V$N5yK;>wkEQiOEMbVBUI>FG$AH*YBNhgM9u<MzVi_6TGtqGgP=#@TIkE<m1yJ}uqdO4rc}tmz{m_xu+?ch62~|dmE!=ZZ=fS-?uOA1#tS#f3jH)1P}YF$Liv`7fge~#L?v^Xj*+N5tdiok{F(32F*unvoOpFW46K1*xTQjj(sMrWExPauupZ=x$qFEh1{hz_WHL)z$^jq>r!V^n?XH@nQ?3MKyb?hz5aqkgSMQd}os;n-i-WsNS))p~a@e*$AdV&_DX43IP%VMys#y4_E8WBAD4=i#zu~~pFM_QFtbKs{rZGW$;`-~*-_Vq<Svm=fqb%s=eDVtxzB;%f$4e4j(c5HzP?gnF2NY#e+7T7g#2m2S(+j8+hmNXq*Egk7HN-VCRRCPe%4WK#?8;eZfLc7@E83XX&^PD!ciTxv_UY>0Ls-2)b_nAN{#O0E*u5w>F^ZEkL>vNmBG~1e;dK~^oUi^nb4IStL`3R=GM)bprQ#N4d$2KMkPVY6TrJ$xroiW3*w0a5gz5w!A3HAvu`9bnVC@=|K6%y(-GW)5T5!YcK%r%mQ)=4(@N0U|KO6STw~V3dxU;Ew$;^Q~);b}C#SHlJ6aO-N<8<%w{d&Dz&hIDPq5`M0S8b&zQw9iRjaqZdPSp$`ZTXGho_o-;_Izoeu{oq;o;NKRfGJ$GEF}-PV(Wq#`M?N+V;V>kumaQe#cnsTFYUE8n3W7G|8#Q$2nfQ`Wy`6ej6BhT1moAhATWS>z2)+^+;CFVN$oB6#j4ylt|a}Ngf<=F<HY=7mkBJmLe@0fLQ)OJw5;T6$-GdeAE`g8#-BO%&uDcd!Ne<R^S`3V+Md)sd|1Kn#M#C&og7bjPcxo&KXC?Gu!GGm@@&0uHJnxAfB?O~DPRwOub8|SLBPgOW63kosXLd`jvQF<pHs#uJJ?OtKa~(qWXxu)knaG)>K>p*GBLYNAI}gkBP*1(3G1gGJ)&4oF_S)Nrr9_V^u#8`op)l70B=F2<MQ-$baFqI)iDS0f3fMdi41};_n$Rt6n+)|HGTg?PaHAdY>_P8xgF-O((YW<sPePCHdW)`lmnxDGz`v$&uoM9um*Z3hnfx{Gpf4AKf`j*zq`M<oJcqtdmI|!u3(Y)b-L42j;=?RRJC>Hky9$p<o3wAHoAp^gO--<HVGtg#5XsQV25kA>Kx9Kv*VLqYMw>@3=A&8!+5(yIgsmg4c@}jlXztxMog{k6s7HWAMTcXM~T9KsL4107nZ-Vjmw-y59l`o^8Bs$NHHttfz%Rfe<vsdG3Za7a9u@UK~@cI`tWcz2NEQzAkT0>(h&~2v5K~LEwd=$!U;W4oDH>@>pt=WmRTmmjhKy5V*JniZ^SG%(bbP9n(^{yR4tqvuLMR2PnQ&4|I18!pP$*WfU%%6px%xsz4#pfGXhJcczS@%G-+;FPztozK0k^FQ?M1_Z*?cjBgXg?A)+vWGw2X(*8#hoKpoxz-~q$|AP|aLdLP3+5%rn8NF1we+Sv5ucIV3)Q3)k_edp!etl@ZQkH0qa4~`@Ut=R2LubVHi&0G(BozuMj``G?`dPT{x6nD3Zo^8GyR(N5BF40?=29pytLy7WC6KD0+|MyA%WQulO>JutrAE8f}k^+-^RuWJUKb^fN$%!a-Qi!3}#^m-BaFm_TYxRMCg9tCQhxIfarC%|ZfE(e2XbcF^*5l|MK!8C~GJ@g**NZKtxx=-~PCcm0_+fnE0Z54fCn(h(_@javPQ!x{YP^uc4?17Zssh-^3Xl{W7B5P}(dp+Qv7}I?xU)k`cDtLrTWRHj2PIY>Zspl44|Y9{6f$SZ+iag|r{3r9R^N+D`PeJ{@O`&4#pT)GJt-6=DIzP^%H^Sy55s%)dABf+z62Y(QoA=0rgP_Fijw(qq_5bTG|%^C%9EYX4}W-T{mkbWJN+isKn*WJvtJ~|PU)?`%A>|nT54Q79$7MVuy=|3oLz1rhZHZVeC6e|tv=khZd0(jNpP#21VJhCJ?^V_Mke0YkK7=kZFTR@!3}PhfcDnH*=Y2Yc;>po(7}gn-;y#@a9{%oApF-?D%onaGNuHYDg0J0#Y_=>rfiE$8ExRe2?3r0#mHuJ7nSMpfTWmdmY1X=8xCiyxJjOM+Zu;w?ZDV}VF^p1kVI$3VN#Zs#RDw$Zn4+_83jmiOShhrs{jg*TcykGvb&sHOtBo%>V>vaL>IdQv_YPY7XUI%G;xd?Xazrt6eOO1w>cyRlu-K{M1y4$Uh-i;0n<`a?UG7`+%B+3>0Ih*CEk)Jx2aXq&S|GBrBYLoR@z3*6$4x=!8Q`5U6Ps0)j7cOvu-Zs>ErQCPXwMH#jK?I%uOP5_jx8mf)e?v6$Bs!v|tzk*|_0e=LC{*<ARMCtuLg^p5s6=3+3uNu_uWpY79f+u7=Y{C*@FkS@%{vyA|`y2#OH|Hd(gAEBdG${E6ug1Vx{nVcF7azk*IOHUYs-ch{?T*=Y*M!wHhF4mLqqXM#YX?CESP{_I`r*Q51Xe0B9o>8;qK|5sz`)r@I%jc<4Ft=QI;tucTE0TY~$5zdJd25e@Sk^umM;H2CAq_&rfl`yG!GS|cYcG{!WJ6QlDHpmXX`iIB$@G`gJ{IzNdb||j9le5&^Z!7Jxp(!9axn}(C8Oxai!S6bMr>(929+_6F0|$RY=1#xfjM*(qtU&h<M0nsB?10VPnW&ALABtjeUr^Fxg915cs&m(Q_%Hp=ua`Zq^Qz~)y3XorbH%lK+H-4ZwO3P2ZSKBS*ZA{mja}F7@wK1nf2~;K4u7?^`@ht?-u=fmYkyU*>+tmISl^D)8Dg`R!a_{&-~+A$S*zU}1V_?NVeEHklVdAsm)5tKOk!hNNN9!j5cVAAC#HnytQ->rHz*Q`MA%2QhT<fbE7}Vf2^a<dwl_>(u9j?xdy8U;l^IiC-4h(iSg4*Gz2u7LUyQN)?ui{qoS#`0YN}8~6xm%=|Jqgyo)r}mi9(_jRS9c2L_U7M*Re)H2|e;^eXaFm_d6&SiuJ-0&FIb5V9llD&I9S!>7W;IC%(wh>uk2Ox2sj(5N~={YLD5%liG}}|M#=S_aa*KUy@r)F}8DiPo8uV<XW%prWCZGN4oSJKlYpD2rVI*sZwQByCa?~);H3Hbg^V6&{Z2I4hsW9Jj;2}jK-P6x%REbvzw8>^v{oaD~d%7dFhKY9p^oo@$9B@x_aNEaxN#MH=S#b|F@g#7;8A1Y4OK(Y&D#YV>y{#%VmFM@YUE%=h-`I(cRa&$1tS;tpswp+X3boa;6JNlNlsI8*qBKZwxCLJkRrLbiF?*XXDl0i)ZV2Kf9^D*R$&;y%k2C&q)m9FdMLq0V^<%Ea&&UX>aGUWAUuf8;fhj@cgO8pZ^=TUaoI(7b$W1Q<7S<q@@0q^Ir^qroYv?S<7}ioAH*vURy7<cXqNqr!Ah}I?J=Wv8eTEt=2zl7g1|kFSeP(o82~zbJrX>w%l{9=7?j>(e^Y`o4xM3wo>1drB%D@iGN;AGp-gt1DNCTb-OcL))!8ZdMDLba~TB+kJsP5dioga?iI0UURx}(v+29pvtA*x_)1EACU}urrOs)43(@v=7p~$Rf005e-s;%-j_sQ%N43jEZqntf>A{>X9g`>5sbS=%)^?ms*rhXeD<lidRcMDc8i_s@%m4LCqG6aEQM8AY!jv64wumC9jz-z3^m!cJJWQp0MvK(8iTO(hPK_DgE;=viQeL);SCCVB>2y#kdOfhit}U`&nt9N_q4knC+iaH1%v3S=*jb4ydoz+j;lbVMZH@>F7WV`S15TVkpaew%2Be^mUt{e!tsle6K7l|1)AE`oB1-nkFp*lSb$2P&ovz)k^j6Q8YR~g<_qtkJJ&(S|7hBtT)m@Y+tc178HKPFl06<UxlRy9*7LW(T;b1@>kqFcD1M41$vlaI25=)UQI$v~Sp1*<^Ln6_Y2qI7K6s_z=-+apAn<qXmb#x>M<q!aAq*W2_O_F7rNpsyHmglg+KXpbsw84)RYwVxWGWi@kM$+Qix!oe8Wyq2A3x&Nl+=um-L;DD>foqQ7qMzuU%O?!IX2!`aO<_6fgmsuXS7_?gxyDhTPTY#<Xz24}<|)CfD3XL6`KZSq5!3~0*;ZJTY&L1)1TwIOrT(L{=f{kRrJMX(sHwf2d^hkFfg;?_0^#0dS7Q4rXXaF}mutw6Ksh@*aWC)n5|5eF(5{h6n9cP7ED6XIayQF@neOiJlEW$j|1;26Y%tgzqRc(8<MGnWrFWv0lV<+O=zM=TS0clxArujaDYJ2inypR;=7lCQ2iH#DzmHXRX_rfl38tUM^>}k!2TAX0qfSGFC3GnWhiU1#lh~<*kt86AMLupOxHFFF3@)}X#Bl|!c7VhD4g)iK;Q&vordt*J!qYOh`K%;JoK#&000eH*al4ZpMi~|t#X>mmoq9skUea!LBf&q4;+<F!UTuJEwsZ!R*^CP$3jab1;eU{4OQ)9Z;tWpGkb><%bEoDc1WnviMbe^b>6SL=b&PqKow%Z^{W#xxHqaBpmB>tX(9lHTGd!wF)PelR_Xly~o;ATNp%1>V-3_F4w^I5R%Mx&Va$J+r1+P%*;+v1wIU18o^yQgA6VM4r&)UUmVbm-SeX_g`$^XU3hHXB5xnId4%rWpl2;Q@b(TT887gmV;AoJt6RtCLxNW-J$;5c&ab<_$K3IPnJ4P2nSnc!LSU}Gh{I!Mah`hnHAvE5W&`+?*A{8ltBNG9dE(>)gLgZTksp`ja=pD+|5+m8_)UbzE^$6~SoQoCA#LOnIyqBFzSj9JAA0<MHgf}b>@=uy<{$onm1Mk39_G?bv?rMYm{V`Eo0`ceBHLlZfr3udiJq|u6s9OE%^uGe~m_2$()cs-zeZfQhA#E9atK5@82KP2n|v=fN^zYfPUz4`@Gig(O5jAr;b@L#+`H1MM-y}SBmPIN`l>eaJ@LnFi@rP@F&`pk?4kg!XO%vWTLU+f5$gT6c;K`wS<-IyJ>b)??&c0vQ5!Ku$iqS2>DU66k5!XOE=l5nfT@`kW0z3(?Qj#`R_rmeMzusZ9zqhiUBEQmZ+13E7u=6Kn-MmKY<9^ewqm3!THqPdsfjMCzi`Nf8V@Ho5K{a@hyIWlv{lyRSn7`SRfPTy+*1^V=kcS$^13yvL+tz$as9jAzmg0bgiPZCQ;`nL8F+Z2nqAT+OscDF*s_mC3Z5?a2g<7v(Zh_qsi*}ykT;CrlFls>CyG)kO4Lt19@8^jmoOnAd;htO2Ir-D_!VCNt-r|0pH)PD3N|Lylm#-@e<bjPni9P>zd>^$>MMTmS#Z>2|KK{NcSlF>8~M*UV#G}FK`=&ancLBQexFyETQfpF0m4r9qkY+|JAQRR$HYq!LL@X~v}S&q8tS`)aWEd})Gpgaiyknr`{XGR@s5Cw<;Gaje1y9dz{UOqmHUKjJoq}}=$qYg%scTgvc_GQ~M-frc4s7#4l(9b1_wJbflLBjn3Gy?M7qJhk&b(&3e8H6}0+lG0!Fn-Bq75lDD5ecA#P%rSKMA5UR7wt^Iz`jtD%{UteeO&<BA;v&A)LfoKR}HhYV%yhLlqrIhRck|?*yb<!F$o`S><GoX4hN?QXY7UMHDO1x#f?8(o^<_18Sf>?81<d%JDBo*pdpmgo`%osdy;j8^h?B8Zj^=G#K@p0erJk+tZUpetnU*!vPo4OFp{E*LmC|-P7#0~I=u5CD`|c2bbn8%lUD?Tdm=rPTTlN43EkN}b&lS5fpOoF?`z4L1ucg-Du8)pW*B|6T>P^HJIu{PytsJpPXFnsFA0G{;KZ0|E|OVmM5!gv%|UDEZoxo;6&bDwn9$H_Whx1j5TOt=6?~M!ZND5;V_gLozR3E_L_IFz31Q<Rl>sa?)A$~t?S+Sd(%cn&@=uJnKdA|>1Z)CjytdW$)+Zj9&trx5@iMGqDTQPknA|3CS!t?kDO*~J)e)T%Az4R7Z_tF?JRXtZh70yrs*nCe<FY8!q*U1&h3(0Nq;8VMPbf*U3YMcJ7m30nX8^L=KSk_b5q6%NOG7zg(R59bZ^ULqkTIPg8{MJ4H+l58;6J)sla7|>A;F|!bvNk$b;D8u-_2Py-V_m0k60A)T-!5VwRsOoOPW%5NI4`vGV-7;!_q#H>g(YsRUq#&y2&9gvZOm18J7afk^s+Ju>=VO0Vg%Z3^184NHo;bKv*G-%`o48xDT~1mnJxY!W`<Sz3DUR=P`_CNN@~IuN8R`3VENdjiK%w7nLBdPv+S4k~J6@G=J01@tK@Kw?|~?5Uxriq5YKBFuW!)d(V;fMlyo!nwQMbd2gEGlAlM7nO0#~WWr|lGu`-W>42bxCx&&%4E-fv&};w-%iXBVp1c`uu$t*zBL*?<4q0(oBBJ`+7Jdi}LP+Q>?3dhFB+X<p_3o!*sbnJOZS1iGDd(`Z<IQ#U|L-trnr$x%g~Y$f3;CIn(_74{Wes3E2z6^lKQRtvr1c&9J3D$;d}=c)sBT$vliqX&mp2;9f-QvzI}-j)Joy`@caQf2P#z0PHBM2QScVDSB7)VwyN7TLAs&7RsV5K@)hwC}RGco>#=QXs&k*FPBA~xQeNbU<^9_-;iJf1#xGf@wp3{q1XrTG<tVkj@8K2mlR0=IvLpea<zFR|td>ctSj&q>{s$;(UUm!_9wD|y79u`fbCN1O|fUDbdv6jmz5hGjIa+NAZPD?3hCq|dq&}Mrop>(PoX?#UQvuGZr!63{3cmfO`tliaK4zSTu`#L!b{f{J~`m2<Xd|TBU_pHhjys9TSh9MlRG@YofCf6$X6m9@_>CMqO8O`#;NznbO(dEd(P-_xE10{InV()7MH1NNH6V?<ZT|&a(A`sKbQ^%5#ug+I+G6e)a6e><RT^CSZAnVjpxipW-9=CVe#P*Iv4=ptR%LWH3&$DBcP8rzkkjxfaHFUk)a53+{v2m?>wW6a@-b5>f8baA*1!|_aj5tZrI&z7@BPT=Nj|I9q^~aoRiO4zRDnt20&S0=@;Cc4+erezgT@(cMI%VdQaJwPVP|#lk-3Rqwpbc8yni0!zTlXiT_RyvE_v@)g&OOwkvf_Y244RGs!rD{7)IdntVudb(rA8E4HPy<fMa7&)+ZzGV4DQq#(5N0ZX-o&h6+9qzzdu=QH3%h@!+r^4GX}1aaL!=Y309mx&~kkJoMZcPh6^HPWEBt^cQ+gm2MRoQ55qdP5{!LBhE$Q0-drtBBWGs8n3sQc0=u7{J-*S{Z!T=utT0Q@XO?}X4PXBWmeh%SXOh0Nf%CmD{nKV`;SrHR;965J$k?(e2o_d$>FSy4*<eH%lVxQ`lsd8yPCeC+4Xn$VM*{Lkpq+{f2Ip%^b)$iL9#%GrF$KrtDFoH7uvKh{VMMPEUawi<D<QZ3rWNyURV#*vO@n-Y_^5`v8{vsop2=VE>B*=qf6MvyFI_(hZPoa`p`bY4yN6&VNTH#Sl(=$49d4RC55se64WMGCRUvS!yTTA$Cf}x^tG<^26CztmifAaE0Bv#GU#KTmfQB+(5kBDjYuUbYg3%+f$6z=Y^!vfK!Z8$cRBNp+y4%92fIE=lgcdQ>P=o^f=+;;=z#AJ!9T@<+3E9TtOIFte2S`{<riyry(7a`ua{t2x+0PBLA>0TA^9BsDV(t>hxiK1#AoPRhN`!RYp8n8NKkp_j!_$b0h(b64?gD4@WAoPfM@!MCDWTNOP;b4D{;l=}t(90`ECvsA<CYgij!@_w>e4R#&-f;7;<KC?`36)ZSj^F*7-L9%hW4kDjLb(`15(Ul=PW5eH@#;J!e3seE21#e&mp96k&8qn7l+dVlZfXZ+5}6vw&nyMoGm~Wpf9B^b+J&2Yn|t$z_0I#%C|!N)4c_tZAdFWf_lP<h%w#pYvSV^GDdCn2DTC}XUSK(<vz)@r@rJ*uYxBMyYj@ZD9k5l*)^sQ^7JH^L}N?5>7V&zJvP&EUrFrPFmaQ^*|>Orz9W3W=tO5^NM)A+qLQZmg#!7lVC#@CATqDy7<HZcxX5PR;g+<n@=Uw%9T}@ofV~2+Q7Hr~8!|Nr%!tb!TEJj&N1-zqHt>|2B8K)b&FmR16R<9Qj!V+gbH|==M~t-~>3jAP66B&S5pUNo_&2bQv??^RKvyw;qS-I5ViJ>kmqwCsSelF7cqv`0hig<;BdaMgZAJIK=7bjor$oUQB7-Eg_l;scM7*_p@*2tjnT7HNftA;9T?p7y<^My;ZW(pPQ9~a9rh{;m^7E%Ye*f7wJiQGtYvNzg;gYP5bU>XU3m<Am*r5`IxXLanF33(3SBECxyn|M|X8tPuG7J7K8#jfa{d#r`eG2fuGMJt}(-t+X@Rnbl(fddK{s^#JwPS35<>)k=983cK77atjZ|jWEn-z64BBCW8k3*6g$;*RSC-X^MH-Lkt{>zmMKg5-V_07q((={fM(AAm<#c7JX->j+05QU_6JAJ}!KJ=uMkP_7Snv&ZBWg?$TXJJ9|k)9Ff;oAhUNf}LBHn>gdL9>14vX42iU+nbWPEYj;X&({X`?lxC-8=`__TrPrF&H3L<mE4Lpi75CMZqI;66f%q@7kL%g14|`S90Ic{FO41MO0ccwNRrt(?mLcO7Cci<q)5bRxEL5xE@=ac@-vot{*l43G7o|f`4OW7Tn15(v@m_u=2o2h701^8vO7adkREH7w$~ZLu3?OMTRWeZJ+8Gqb1v@%@il2QU`vL6#|z7?8J1dSDLVhcl)kF46Ii57X_fD;!T8>MZ=%X085UwLqPAOL^lALB`TZMpdrP;@UV-hIOhtWztgEG^w$MDf~UW%gEkdMmKWWHF8;)8w8Z8=`A`cItBe+RoK9|2{03uRIXvekB=leSv|2_#o~af+958bjMkGR_IVQ{>wrL{Mn7Phx_h5;=aP;VcAQkTXk)z7u{|8F&Q}qw5^v4Q%`#Mk~{D>H|g;5+BYa(fFSe{n>q?P_#$GAgCNaLo=R%oyo5($uq6E%|q+jaR0<8W&XyRZSf9$ikrHYSz+o?XnOa@B#qyYFeGRB_8(3ndaxTP{yUVgr1GY#u+03jD>H6@00cI5gySiY$&1CpKrs+pUZpo=b)UI#$6a7kUm9U*o<mdkif8XkARh8#Ni65<qUv@>}P?1RN>$fL;T9{%`q30HP}9CVCceT{x5lXHJ;OTD*3)F$~}^@m#5TUY}Hfh5L%K0j>4YyPa*+y~0E%>(~m+LOML^IvRIDz_RE8G`}|xjo={av?ezXxL)DHneUDxeBws^vRW7AW{JezS@$fV;Aw0Emikt_hXhIt>_A$p9?Vt+!!b$9^O0o}sM7Ne(Q!>fk#U-y4yZc|mrW;mo{x=;1)RgZe?07s7uL9VJJVLH0<_^b@yHXnxD|?tmkAI0hSqfQ9w*aXE)xlH3=79=%B^4SZbrt7I-oDBksGNvUJ#4_->+tnv%Xn)Sj@OtMU|BNt*R%E{MMB0`Y0o2Z!)fXxhAlh7R^KQ@4VaiiUZ1az~(N(2NKxyPBG&U8GGbl+KPE|aAZBVY$G+voLOTVIc%zIf>VML{5+_VY8*l+or@5N2>C*HWJiX$?@t2ul9*kaZb5oER7(T^NV46+eHw~*9WQgXI&-ODOu@eqK5Ldz98q*1R8fOd?Xjohl&F<JBBG>S8vyNoXvZ2>Ln+d_dl0J@eV^Ym5<u430Z9a51AW?+&OnYRM8O8*1;DmIGW>ZIYUE@`zTY|1k)%sV41gGJ&@S5M`_v3J73JU1h=fbx*b(rNFZB|>Vr>s}n!YhyULI@1ReBrsj-#3hTaABP=BBHr^%Rx(nv=+|KbMt?PUk_uvo4`7`zRmkA9DV{Q5w^J0{)MgC5CF~`?$w=&cc^D=fU-!fEefo>$8`Pp}6|egr(7?O_%=ML#bpWH*plg@b<*WA2`n)g76on!HpyDzuUhW%VsIkC~M~IH&`(3Er}{|{=`5g4RAVRr<-4L81@uIF!H1dK)=>v+5#XQR(bFRe^1V_;xF4`q{Thnibe{oZxde@<$#+j6EgNDL|Z7pB6gnbrzmH2Pidgn^!oTBdMkQTIRNZycnu-sO$X#4Yw?UvSsXa4Ph|@3+tzz>CFUmIaE@$BWcaDRuv+I*M7p1zXYdGGqWXCQCDNHaziZ3aq3|oz%5n)+#bG_pdH8Khd3m3@5gUrvH&W(jIXph1i%SFxKA?h_Nf15Y6MA+eM6AtajDEVq)|AkIpz4~vxMOiZll?K<n10>)QTmN2#3YKgO|y8BrjD{DT)W@qDCeEW;#}2FflGXc33^v1mgU(RT$7;zuX{rMy=Nyn<h;UUrALN+BeBHz`(@&o%c1B$!F$a1&eh7I7vylGLvzR93-mMm9odeQb;lz6=G|LQ!d%QR0cSaD&Axz2O+)%WmsmT7nM@2wZFx0G^R*7CkiV$FBn~jyPCqH3l&Ii8%m6dt87Ql6-xAErBF$`Uf=a`32!iYrlkn&%ar1_!=13mD_4?0sVndG!JRxv!X@ucEgYL`a7gJqXxQ^|(RYvk5M=H(MWO{+OL;p)ol4!4QjRE%R*ZdC8uEC~jRS08>dQ;Y*yL_jDI;jLeDLpK&4@2Bj!w}|-2WJa-V$oBe5pzF6@Y&(eW?>or7MTgO4RQNgIN$fyL+g_WO_+9UXO0>|U2P>!6(;F5gr^Su|4o+1P1s#KxIPNzr%4_8nW<goc=KkZnIfrz*))Hrfkfo;l6PtAL1@ne8{>X3BXNqCF0qsx_OYteP`JaI)UXGIji8y%jiK%V+*us1R>Rju{Ma8+<%n&#r8zvQ1ogqyD@BrRo1dB~8e>WHhAC-XXBt)b_Pq^7R>|I$V^kiX5<?#B96J_D)-B)nCL$4B-09g?x~-<rVn^W}rj=Mm6YTgL8tPy5hd@Vj)Grb&M=4N^Edn~{B#9P5zim{Tv_DOXV)u(df!QfQd`#PEZm`aGHlgdV8vJaaPVp!)W>jE*)AQ>C)s=Fn@%qMmS4q;yA-YL?Mf48uy7jiZ1LNcX0;`lCzkTY$Oss<m^A4idHH!oQflA#Ijc<pgkR|@njw}_Cpuv%ODlV{*DVaIsmXbS=FIpwzcYI%$p_AB0<g$nh8hyo0fG?=)(s_rQVAN%Eh#1Hn>yEAgJShM*wYA#_6yE?O-#5#gUl8~k;ORrgT6_>G34shE-+;Kdlr}_?>;Dm~!sq1rk@Yr`$2UBEN{#KwzS+Sb`dVhcj0SP?5Igk7=Gx%FnvQ1bDo|yD-pmw+(;foeEG>EzDc;Ncscv6(-gBu|u;^nMy`n_*Rdt7S#-1oc`*~p319|gnd0PycF&d9N!_vD|Hr)&wxXoW0nVDLq!L>|JN`tgrh0%(&otFB{#^H@py;1rsa>v1;npzHD1X5Ck*z}ESSc*a;l>1OPY3MAL95E)m-spf0t1}reP-DwSB5gRUyQy-47St~jHJ6JLnioS8lkr9~5m?+;f7H*J@%U8Bd5J4qWM|N)DlNe=LC4QnQtpObiEmomDhb%WQxhR*-!Mu_gdbo=mFl5;2C$1BKX~CT6X^YsoEYt{-7@n8mJfw~x)&7JS`Qyo>TywxchFMq8^aV!@<0#+P^iv`d1ivldS#e}DZD#oVIGGCOwBD+jY|?72aR7$xW{(%&2|fka<EZRDJF%0Zk8y93tOs(*Hxzt3XS&64Cw5=Nd$uagH!HT3de7n`>N^!8sD>H1iMs%GVx;>nk-P${fNJKq}q4)20)`mGmH{Lxl}*!2H^0fgC5fDSm0{i%)(s<I<S#9AXLjWR^&)9Omx>p)_7Lw)RB!Qc2pQ=B$(|h!xRx%Ds=*4OA)5EiZgrKj-zgw(yrID7#L3@6^?1JhcQ<q3F#>h*a4=eP#ykvZSPx~7_7%SOtBM`|A<FZa~2`Yx-LK=V?0}?A;wC0bc;5r-b(dyK$1GCv_di_?}~d`S>PH9*&E71YgR<StcR(5iE#CRH6;@GDb0kVomwJ)4kBrB47h(<xDhFk8wpp@#y83uIYL4P-Xp#&Fq#e{q9zQ8LQcO$NRv`SQQp6Qr1gi{vaHpSCcUCt=~-Hu6>D9w-&JEgIudzQ1nHx;8MHhoDZ{z+k@dqT7~;#sIsiw5b;b{#k@WHO*`K8Yg^d#gsI<FOCVu)O<o>Cz7waZ|4l8=SHJdy`+(8>9_=JbIJ;QHJYaS#=x^D?K7br!g7-`WnS&B=<$htDGhrg}dqj+t%Qku9Q|FJH9*4+V$gX!(3hqQm&KlW63%vtW<#zra?FN*FEUQ62pp>eef8gI`?2E2G;gYWib#WdWf#KI2!G`0EhU&r2<h^=+|t)#@o^qZ=8aORa^?cbGWvkyUFXI#03_b6yW1Km4N;ID{C5K)KB1jYNzzY=H=K=dXw-Gu1~4J`pe5L`z6<^i6-`LPbpE`~1aQHqra$gG*XC~wbPGE?OcDlNmdfgzr5dQi5__sqPL|3#9V!*yxpkZsek4@lOw#y1xdYSM>dQ`f-OD$wK6XYo~WsFH%{6v-wy&VmaK%Uip6t&0|G3KuWWB(ZXTb8Izz5LR-+tx7yXIzKQMKk*9eRhFx>b&LlhtP<HdbJe3u8#rK<aN@TPah#`g3Mc(k`$>)MMFT(~cWQ|-El6&}4&~62Fc*Ta?L1Op#>i0Q2q$Q^E<_x4n}xDJK9*OVzYonCbK1J=>;uiD$C=ScGUEJN(J};$hs;OL?}lcT)c$Oh4FADZGPW(i%MlQkG*kfX5nx>jS72~uiSJT2@8C=DUm#bcqT4tN#j%5RceNx8z{~f#ELXl3xg@f;{eUfb0=O;@;BUrgyxEQwMrQUjXJ@!LHat_k_f9Af{9M70W~*17h!;F2aWgRk!5yA}g@9Nke-%SkUBrRpBgMM+*xg*S%H_z#RYF&+_IyJM8T4xZ%ut=)U;*p7j~X$J^`UfP*j|sY1p3H6z{*Antqr?l{fap*=O@{8P=osGL;-uXku51vaF~Qnt}R44`I0&szhR)zY$3bP?X@I(K+a?m;eqy>g3vrIGj%0KH@u+E%&Y;)rThhjPziFA=+*IsQoJPq#yS0_)u8>MS|t6p;|$r~Hb($IJu&Zv%IN+%{Xb3{@_-=dZ086f*)flIvP@KpOqly^;U_3+_N*KV5lGXTq?Y+1Ql+$sNIVGfR(yey<2ab~#2nDL){zE@TkBI5F-js;t`jr^*4+{6@Q0=WIqV~pkpdKVppkC0glx>F3#rn5bUgi2D$ls|8Qie7P6&(AUNEBrG`kUQ?-SxXK&`WL4AvC|jfKeHcMe7aAoi{VQVd3K0WX_DW$<Buvs&zf;4(^_vec8_fL3xchCpnFS**epj2=izMc-c>YYVP|_Vgi!Z98<*^ABLOeyq6&0jPS7kZ$ste%*`OryLc~p>xhvuKWgr^+Qtin}}+4>lfmmX^Xof*yBooe_~}T;s_3guVG03o*pMNQo>Utsasp|`N+~3V->^}MD~{BIFHel8<zivm(bKxl4s1kk!D*tjhRUR2$?y{Xzl<GfZX6Er{tS`o=g0{_d@>DA`h$@gDzPGHs7Jck-8KsVisIIBAz^+J-9fAkzsX7Q6wLZTn8fi&N{mjL;tXEq4D9i)uNk_*Y4wj^U$#>J0DzjNwe;->a*L&TBceMe;N`J-|fK#8*>s(pv+W)?skCRN^N@0KfJ;>T2|~ELQ5(O7a32XXp~J5ubk-FsVF$>QyiCBG!LV@TnC76&VHiI=@o>~h!Pj}xy<OC&T!DWDZg+Jy`Rc&dZZ9j_xWonpOvrmI;ZzgO5KWvDKmWwI#%G*@n{>(l(M1maa&j3=6oJPTIpOjZy}v>5@?Ttm_H=g*3>36t5Bg#^7@T$qXQmli>6&EqyjmtMyC)B%VU1zzN4}0W4T_Modmt>zs^E1R58pQBt0P^1*qR6KGK*d*jer~YIM91dUfwdV;g<u&0->U=*SGhHnK@{O^cocL+gx_kWc1SsGv+AD|XuWNmMnx2t->>Znvd5JZA9jj63CfSK#ujQ0-rr`Idc!9Q_+6^aptpBnSEL3}OFj&m6Rj*P<CvCoQ!VLkO?M5N6v>hC4{FUlLdUw+#1pvHPzL)X$gz(Q{`S!X7=t)1pW#p|iPr$U_`^kPRq*PKIk|F|{)<uwR_K-=BLOj6!nt=)}sWBcb1fI+R&D<mS{N^st*UlM!^fmOyOOQ+yk{!vI$6ZL1_CNS+Kj!=lL%f03h?gQ?rX52f!#+g*g%+#5!6fK7a14mASQ2uWH6^8-tnb}U6fv&55lSv%9R_$p(pr;;tNv#Z2tC0fkE)EH!dfp0*txr7}|5yf-=9r{VCCf0;~%&THHeiw%qdN`Ks&AQG1%Y91UNgva>6q-#<B)gP3`D8ll!%ag^|3Kk1(R)wN!8Oa+PNwchmaORNF|$d=#eRzOs+`<#P+|R2DtWuE!jWD*<cC<G4HAhAR0{>)R7OxK9+$(s?5j?;*eil=!ssmBsEQ1pE-iHHni<B1ySra`LRJP1bR$kb2wT0`_UQ-wJ@FVd@he|I@{#nzfz$4r&9Ea|!vDi{t!>TnDfe@g4z#dfY<yPBr_?PRQQXY*G-7jU%o8y9vy?`9vNF5WZ}4Oh=n&2vwKN&Tt6e*>v79(n(6i*(nve9vr;+Ixoic7&QX0=PQmW<JS+31Ou>9iNAg0}5R}VvLwL$xmxxqjL`95VcWO->92<`*uw@BIg4fan2Xw{q#L@Bc!_f^Z=ni<igr<y^+-AL&zIw;s;*e~=XrRSE=Hzk^wFrU9qHpkSQBb&@1M&;>U`b#RWlfg{Lpu7o^H5TC7ZoTt`McuL#RdxY|g(=0*ct>#glqV*3-=RxR7TSo`D#zod(@F?tvL3VJB062g3gvrxK{KMs{H|6VnZsrx)zBOOPtO6KAr0jiqO}a0)Inog;XTuG4yKhm=c@I{jU7KBjO0FpIa=?Bx5+qt!VisR*G>Ek7C%L?T3sEgnivae8Q+_ZMWdI$QEINAd5BLzo;<v6&v_g7u!iozkkLwbaoCrRk}Op8dv~3kU!-H*cQ(zmk!HH8?HjO<1*xth;RXr^c95+fI@G|Wu5oIpyOl@D&SFr0*lY5KXNNoVG>w=GBl(*29!QpWJo&tS%BIEry4ca&7%pnH<T$LQ2(|XOM-dMnt-+q}z!WI==mRBxpmq295KKh#+=Nwio${gCGkxUZ*Wk6oO1pqG`mq-a7npQOOPbr4{?@OIE$5;WridX)<-q1Su?}o-Rk5%b#sN8yJVTTcylgtnbbhMgSd(6tmTu3i9sMzGmA+Deqmz0??&MsWk;sx_;r%gmJss1(!t+loh&fWoo85?cBl_ckaat%L(BeCAovRc<ne1wsox}`{>d)$i*H0S$xEd~u5N?5l8&I09FuR~|-sfB+J?>gpX_LO6O|7x;lJFz1>n>?L7SOC+O8OjY1Hxh@htOoYQUxekB!_WVq9#QPvqa-VdlvVir=VrT&^{l>pr$eg5<4y(DvB&)ibnWY2Kqs4omdxKCg<z-ACKrkW&)8vkauILZxTP(jtW*QqnT-dnqZ@yw_8p!3P7kR)erDuRF=c2d_n5;3dwp;%-(Q>_Fmo&+vlRasw>CGmGMIMlK<_E1v|2So~bGn<-Jb3m3CR_{dq6ooRKs1-lYZN5bt};z|{=C&^=w%dfLLAyqtBqmOU#vVAb@Ja>jqD$vE#nJNH{ai7#Lin8CiB1=96}niXViR$BPy<al&oo`9|Q6U4}}>3~P2stDlZ*58U1Y)KU8I+<ijRPwRikqP^;cI9f@ep3>yEBwtB-;nQw6RaY&*GN3o^d}XwPMQak6X7Rw4(ZQMuxA9~4P7jC`4vQsvbO^F5H~v7GHCm}E$1WNxJr>fZm1krAm+ijy5SsTC*%HGN;q?Dt=UIvNVtb5asC%=n{^xMXmq&8I}Nr_J*@)(eT-A?qHY;waSWVg$fzxpSqXn@BaB8Pbs!4qn7rJ+j+fAr$8E<CKNM86?*iGEP5+Wtge4)_x<h}rz6!?67PSn7^2F#jA6DkM5PXN_yDhg+GDoIR*%ru6k}>Y7`>HPRc&NNS8|oWl2WYNK8zji&V4KWp4DsP&j3_Nr)Rj^^%t&^^<$lKHQ;_$M%8le55f8lPXQ_pZ?SGv|dkM%SwfL~IB*ht52kZ6I3X9-UYJEhF)9!MjS1p+pmMJ<%l<-WryC?+$<F9aD`vQf7GL!4S>h@?7`$%l_!L-`m2~<zdN~$fQ<Eo2knrVDM-a<cFkaGo~$S4<~B5%u_y=A0X8r_81ZjMa9@Wac1!%o)Kz>y*053fKn44SwhXo~=}sgBB8Pw{43DUEwL9Wam*&OlAU_5&U(eyhDwbZpXOKSi4$wIkr=t{um2;L>pjZhRqs99787ja|@u8=X^K<DTKQE9Okk;d=1+69orto|#9m3w4Yi8r|JMJ)VK2PR}lIo|Bx7f4D!7Gad$-!xpB>8TM45{0>o=lzgw}+6AECS1~7*Q`Shza(Zi}^;{f?opi6dDvUC3BKj9}>O+qG0uP8)lsPsXjE-1=l0()xye44q6u&AJk_3kA9$HlyP&+#7qNv$q@Tu>UeZJq+xflI*adP;FE^r&0ga=OW23miI-dk2)v~^sL<fCa-SfHZ^S%uuINAs<(vj?3jsP=ZI$PGk#Fbpbu0*QBv78^1!zhO)xRhBHg+^;iYW_qD1%TsMr;8=(wWCdTn72r#9TrktCxzTT7YBu%AWDHggb=`}x@|TH&eX=TKy+9(~RB+x1SS0WX<aJ4~+_9|QR=v>@jJd;#O&f9#eZ#<qg&(8=MG(cu6y5L<SlOcp%|ctcl&rAbKaFy5Hpxt;P|z2&Fyzfm*uO$mo1z%n*T1he=s@sL{t><cv5Xqe)Ji=LY&=%Tu}Y_~zEPB3^6CGp14F>--T~V|b%E9ULD#p0fz|r-ykJkCS%W1iDdmeCKK~3V#fW6h?6Yrvlr=q5Wr`nJ28$H{oS@R!*w@XyS+lp#PFi}OF!!KZD3fY?=^b^a)*cyos#=?QF2xZtow#&fi0>mdWIo4)0-};N4$H@bx3_3VjGHtYFc1-vXO<)xgh0=;4P+nP!Lm((kxaKY`BK8N`J>WomgfJ93%dHeeL*3xKHqKYRv4|?L`E20I@*-2E+4C13J2|be$@{xN{hR(CR4f*vwJ`1r|lA#H!g-t9z9ARU%SOdmfM3JQHJzhc}=lp{4|l<j<Lf>iF^jExiU_su8*8Vi)XuFa_aD)QC9COc|K3!!Mz2IWd`!O{1)9Qx4>u7$eQL7uD<q;S>&p5NJ{h_#h$(4cK+4Y1t9^$I_0T4Ux*{=*<}4<vcjqhFj`Fp0OO}ZtF!p}OcZ2ef~4tn)ggZ@Ishv#0t*uH_-Zoa-~6H&46MOM)QCTKE|fsVA$TC;z~5YebKOScsV$43{+*j(huLGFhs{K?dpgcT{?)I`QQEeeKWMG=jdcMyMllq?be-7I@m}FQRoc6_=-b7>4NB7P)ejr>Ve~qU{E-Z;a-*C0>@Ie?2M#p_XFE@F!nV;Eu5*Zmbuc;WZx;OA7vg_HL|KOjmgGmP0u*RBtfcyd9g^RN0!fhT44OBdKhK*~Qor&Y%2#}gU-6vr&oxT6i3-bHy#Nq#6{yk3EJ6XpYm-E=R-6gOfj{AVIJJraFF{)5#4-V(OD?3s6*)v`$2B*0pV{RFSs?y-8YYsgPp9=M2m<&aEBw5*r`EhtRU*(5f3BOTyqCd-Jj@3CM>(3_L^-1e226()u>Uj~q_rT(XMuToT~>}sm1eW4KD<{sZ#nEz?zj~;$yC%cC$M<E4Eefm4jglTN-dt>+Cc-;Gy*Y?S2zmVo;DkyG6g)p*sg*LC-~~12g2J>wGndCAe?1{KB*D+hF`97)$Mat%D5byfz&mry_ZYguIjugF)%K}_tJRHa6^kdhJ$W^EQkA%LP?WUMNS)3QLRJ^ATZ2pppeFyZA>ev$JS_)rR$OgVh=$!%LINNul1#EZ^3a7=awlqKUjDHH2Q94SzCqTvG{3=gCR}$M9C-&hWPGQ6r|3QB?tG$$V4kgEdTor#Kt`8c403UK3{Id%S%|W*mf0z7IZ@;?35x1r^0~vpJXKo7r4)<9+fRk(K5|S+cVUZm|-IF)a7uIIcR)r;rvyDA(1jFs*m}6%&%(PSE3>g_FLF50dHIplQP1r1u#`bTUl3<RylavxwgB$Op5j;|K*Pg&gNI+RlIW?W)P)vT0Js_o%G-BpbSL-$KF=EDJP1#e9%8UW|8?*>){Efg@2!J0%e7cDzrZbPNY?pmfM4*7vX<K2TZ96fhiH}yU_nx@EIS)SI)oDW}7@I?8s@0oDsjQrUUQ9UbthiyO3FW%xoffFQ}9|lDn!@h|^-5$oKN^{GIqIRfS4T!VM}hMz&n!O+^Jbo(3%BD<XC`#I1B8quc*AB&e4d)*k#0UkxbbixyU_QsVcXNFbuPbVoEQ7x&e`<PO2U(%J>0;mTSNB6rYhQi=m6NpTHD0zhi*Lf)%DKoZ?vTpO35&AWoNfOIXG;?iHUcQ(}i8`_Z1<MO_7h(z?Z-&#&qDf;;G>KDFc$WZEH$!d%tAj`X~XByku(6EkGYy^fja-KAQLWZYDUv|yCD)(m1JfGFJhNIw>Ut6wzK~FYAz|IRd8`$+vs<M4&NQXV%bj8)z;qo#u!9bR319=7*JOLnYR%JDykfxuaeK@T_@qw3i6x!}c^F~edU503pjuwl2vBnKWo^~TcWV-HB>l|I2QtDPY41DTCf#i$;3zqtn!5a?<LX`PEa6u+(C=Jgm`7#JMlLAsrqDjHC&GL^<Y!q5`Ix3vCzd8jpkuwg~ULI)>kdYra!+0WWh&iyyw@1QKtB<WRA#us(6K`(ot=l`t26W()Jk;du5sM+Om9j#eEyK&=(_QS<kJ=wfduQ3Y4Iy{_=y&17zUp2NyK-`x01)BpVq>^TS#^={b`y8xQz;63fPz0ZaJ{?$t93f$${5=WhvMC^(m6w*9`y_ykPnxomZdZQLWD`^?tl`;fYzUtL&0r~&%jbvPVoCEY-+UXM}!@BQjJEaMH?-bj!k!8Ldsta0i0c;gJJA7HegqCx{g}eO^KDj?{EIUjQ%nwqkv{?76Jr8hjxj`u_G*B%>oH92u-$+@=(ze%-z#zazoU6H)P{>J^FIU><fN|>FXhZx+MNesq;6l2OUK6G=h%hVQ9Who+1`G;4DNvF<LZ<`4k)*rFOXK@>n;~#+H}<Nq?mbh&4x7^&SZmFr1Z-M9v191XWNUu;vRb*TgHNGgM)ak>B(gPNbp7?r;BNM^}2yef?J%?p2Tvbffby`h@QklK^gfU$2GsOi7aiSyAu^^eQ6Xjs=TL|MjrwZ{#+SQ4gn^D`ZPQNXXkQaL-y}$9DNha7;T6Yb{9!Ywd(ZXW{Hm==tnp^kpyiI|*;HSR)<Fhu#5X%<99GDFS9oW?S5Dcb!j)2gdlEpb#ySB;*IU-D<@Uz87C=<X>fEtbPnD*vRA1fv%e7+-MLY2u8bySv(xVbU8X%Vrr~&?ml$Rt$z{VvP~VPv*y_#Uv`IfPHqiRWnlFGD$$8=1L^sqqNohwKeTvTM8pc^LBAa=bqPQj<w~BDG|U0g3OvscP1;?*;;n)`u8@!h=|TKB%H$nwuP9AjF%UEncACrpZ#!&gOJ{+^B(2+3`TpN66#`_dDicH$4C&cbNIGS%^?M{JCE^5X0cBEmo_&Tw=is0{DsOZ3Gvv%{sTR7~J1Q~mytzAWQMj^V*bx&hZ%?q=@nSM_O$;8$$1Py9k*JUSsIUWum=5ws;5~u0Q>>e(obsPp@^2UYL6<&pR!m}GYNM3Rg4UgzU%Y@7LD0e!ISyfKP;vU$Q5={r#LRbDd@}5v*>V&oXxGt&jI-?mJ5B-TX)^iJ+N2o(LsYg3F%%Q5BZT&~get?T&g{Tin&m00<dVaPX&-o_c@Nr~DP|71l}Qn&LCQ5bJ=-Hh#|V)rX2yJ%x!z~)NcN+#ooIM35`{*?Uzc6+Cte0$$Rh4F-$LVN<jIdKB=Cbw<4IaX%&1)@^D@G{6A_C9w27DaxH1YBm9w*^k?%Do0Rrig4|xnIfKcsmcj!gE!Qp-#oWN%JP}fO(5Gom9TrQSL)RuoSLSo15NBIym`!+h8wRiIpfo-{w^rfI~`@G25EMgda;}8|Og^pq^xwNO5rotB53ymTTev`DbGE$+dxJC6VB3(2Cy^kacz->^t=#megIxQj`0S%73+@QF2a!V&a9hjOjP4myZxe+J%R_!UnXZE5DFEzj?5*gT0?KN%nFkaQg77Dj6S+*=r9ejwev*<{~|3n4wvn<*ua_C1;CX8c0W7;A~(LGA|O1n%H=?!If4j(j3Lm`+b;oDG5E7*!BOI^{;me%EED#`nHRYcOq;r8lWl6fs+&DltPrXUGvBbyb%r_Mn6N#T(M?BCskMa7^vlD=i4h$L1#93GZq49F7r21tQ5pckoEF;@kbTOp1FF)AE+ANIs5ZWS8iZ9Gxh`X^~r5dv}pGy=CuZZ#R}tH->3s6aXM1ioZd2bHy$jZ%J{=u#^MXX=A2+*l*C*ySRND{8+WxTKd)E0T3jhd=zd4QLJCl?_OoOU2#S-y^&%ta_>NM<s#6_E0L1H1sr|r6#uL^~1JH!IF|a*m46e6e{=FtQU_KSGNV@ol+id4T}|`5WZxP@l;@dL;*HN)d0m2qf30co=VS9c+sYlMmi+2&_gAwKm1nCK{DqHboQ7~;xTO&TI4giLO{ALY#BjN-VM)0UfAVLq$L_bS-b-WDN7eE5{*}N9sxK82Ioqy5&Q7vrYi0Jj*?PDCDrU9B`Hi<Mt!7NpsS}O`CW^1oKhi473D&fzNo}As;Z9C;$8^eBhj6XT~i61S^>&?ycIbhanu0-jGj7HhlC?S3WM-KgXp7yW?;S2<MXDAeJDO7GaIR_Z?Bh9rj$~Ov~m;KzCl(8Ky?KsJ^?ZTWdYDBYZk*B<6%UL^LbdxJQNRa-ne!zXEARX%Z-g2dTlV~WIn@LmyWVfb*c;o;@5uj4(?u;>kT0Co*ydoT@ELCb+;Ki2IE3a_9~C{85j0KcTdzj4YLWl=&Ow}%~9Uo*!`T*t2sT)wuKWY?bh7|L{U5xbC@5)Igqm$5W{he_QLMCxzN3{Ul+zCUu$Q^>}L1ZDd%Qb2l$2+3YCX~^&p1>^EIo%a1=5%V6q5#pMliyt-Gh}L4iuSRk+)(F}_;tB~#UGw%f6V9p5;%!a-S{EWX)S#clnZ!<m1FQ8OgBirZ_NR-r@4K6y}8MPL+(PI6w=cTgFO&&|)6Mt*0ofe&ULHx@JOuo-);bToQL?Qi??t@F($)1o?Oz9YnJ0Oqlc^7idvd2lkC41_UbU)z1&%ME%A8UPTGE|rBUpIVqMR3L1STQg<s+rAd!*aXB_wodDGI6;2hwhU!}OcRMK;66h#T0$o8iyiBwL-Gt(ua!=D`*BCjQ~961yXVk-8M<}fr_p_9j2gWge4Z>i$huN*WY$adC!rDZrwp0dZ>}<j*&U-@hBuo0`iYqIzI$VJtg9gDsoLYmX_vhzbk-E((AixW9P6Xh<7--CS2r!k;CyC1zUOm&?o{8r)*MX+a__`ybv$l1;u^NX_Q+;t>+>}mjLkF5{3d(9{HiYYW}~+UUE?%=Ee9BhoFh5C=E8(}jl|^6Hh*{IzBsk->%V0TTlWOLaqB*kiBrhB8TQBUiDD-CzY5<fZ${e)laF8Pzgq6>7;4+bHrnqRI^)>9b$anJ{Ab&4LGO$k|Cr4lWL&*gA&RR));>-^u^f>uuCf4Xpo)S@wIP>BLB;b4B>>RjgohFm{M_&EwA)&dqE&c<`_D?Z-%3i-L+7&7wp_!w-~A|3g~j0oix86w694vZO?T@GK_vn>n0O2y3>Z2-T4RjPo9kBhF*iD^RRY^n_t-VR3mqvyOaoA~_)wxGY`Ncz@O`}TwrhuI+x&f5C$0s&i|#&2T*e6rbM5<9-)1lc5KQ~+uLKJyQMDFR9;$$I48jADDgy-efL#wL+gE33FoCIOKYke@gcs%>*ec6a7ioI_T5QRv(P$*PAbe1wMP!+UjX)ge2qZ<CFCOWgS{Rj~dpYLNx<rd4BC@23)xxMMBxJ<Y)Uu33{XG&{A|ggPcU7Wm^f8H2<dWRe%g9B(h)mvv3hqh?wtUGNvz7WriA3s6=}aFTw%xR{I*qMWd0M9fnm~;J$nxqj62<g7$Xy}1v9S>rLV8hL`!J__k&xG=W14cxYr-ZViA2LSUDD(}B$s~LBu%6Zr$Mz>-6;PpnWYO7Oa}~10th5H@L+1NF(6G!0ElpHXaFN3lEgG52hBaJhf(Sulc8&`69ODh#PplT*3LP{?e|*P;3oUF97j54F;cHlQp6$RfEMS?FO-jOoFE{fP^L7wx~CYhZLr;8I5LEB=&YSO$d;(oU@T-&(t;c{dDvoMuv{EuXiSKn_LQfrY-%)$uURhHCTw%46vzgb)Fpu!)g}gF*}*;(!!Qnyg^?(}&3h^Bx-=-s<!3_!MEY!WbVF)nNF&=P+h_XNU`!H$h%QkFgZ{X$?ouZ`dAscY+U_LNFMnFS(DA_%Y%G4R^Cf|v+d$3y?V`37n=W@#juo~(ZEJRK&|80M!>(8%iecLbBjr;GC5x`lo4-5d(;wFFT&z${aq9u0LiY{(KaX>)#8&$~D+UA!<3Io)8WD*jB8g0%hH)VK0hpk2x8-7bB-gWvVWf-%UdOewNDFO%%bKM)uehOylG$u$=bJl9V(B{$DA02RG<w@Zp{D3)RUr>t<WMJ#cPuGt0Oc}88`?p?cU6Lo^H(RC6X|Cdt>?~&2E}$5isoE;1X?Vz9QRPeo*q}Usu`2aqC{lDE+t<^1}2EtG&ry@8bgb1tA0!S?OaeiM-fFyR2Q~TxSARttC604Gt7LruM9~Bx)Q~_NY5s;h#{DQP|_|^4wGFOR)9nCU+G<;)I|DW?3(HV@?E4gBz#PCjlL3fRIeSxLkGo&vv)$}E%S#@qUK{y$vCZ>JETeBQb-*})2Uo@*02l;Cu3-uGy%j}$cY05poAP&$lQwsDw=bdwf*hdreG4eeg#hcIu(}J7rVmytKe?s{dgKk!!?X{9wJ~5HR14KsyE0!&1#_0gfx}>*l=K^R?2(Bi=P~@t=gt<l>kBu;9#rJU%olrb$60hR)<pIBLjF=?<IhJl0%O?jY^&dRLeF@<tZSHn!jMpM<ap}G60go0{Sy6@=c(OS$vY>n&-6PMW<<OOQ(VVOT-7|wdf<rxMNV%MJ>(H!Ui+ZxD}06J2M#L!%VX8y*Pi)?~NQ1mvB5J5=&I0Rj&qZbP&rSJG>y$<q<VC;0D8#ta8#|sq@})FL`9rN(bo)`}w7`x|$2PtzDCj$qys0hRP4Y@SR(KK-b}Yi=z1d9_qyDOsBz@<c-X~mkx5>O1gid;D`Q1J_lU6&sHrNmX&m2R2>st+%>MSI`WWr(_-B2OiC$&t%zg&y6V#I8*^nBK;Z9$T4nN6YkmkhiptXaDEHoLzE3MWBImxx>iVDv8$Uq>YkD)2r}3ME4dwR78choSmiCeYWjKF5#A_y1IpYEUa<wP%0HJV*9~eRQoTl34(R<rKJgxiW^`5w8RrzdvQJ|pgX$Vj5i7i}dhh{+nB1voNy$FP6>yc>BiQ&+0w-$W*7tfYp{>KebSwBDEv^bFfV<AUKtJ(t7rI&B7^k35EKhCu}uheR}nm_r<vEqR)WDDLvp@s^6`(>p1nAbh%0(TVuXpo!n1#;n!1^Iy*0Fj*K539M|PUsK}azIgacsYP!*&MyG>II+cREVEJq9S+3!fu!;7eZ7Ng#l2AV~(K&hdkTk=f7$D5dzWbVK0Xcl2<^4(4#!VdEI-dxtXg;nm?(r$0Xz$TG2rlh-F1se>dJ1A`94+C{FF706~ttu~;!p9uW8BNtIc^cBc8#s98M!zHN39hIxZlZS}ndXTR(KNbQ9`H5+y7Ip63@3&e9wq>wr5v3jaQX{v;Zqzg+`QtsDDOYQj2j{>UA_!oz(-LZ_>1gU!M{_G&bcky<SEorrs36k8`?`Vd%JZ;A-V|%rJKyP=AC)26ykHt|~ktiL!h%P^n=-gNRSADH7T_YZ&?zOQ7OX?>hTsDQy&w#sz5rPVcY<o2*Pl4RXFGddLojT)``zZ6kv>5tHGhg3f;#Prw)dW*WX8s<&rBbKt`1GJx@+-n<5s}>Zx>h;M`pF{tOJ$ip{zUUrW$Q=>gY4i{dih>@cgf&BsPx6*n+Vyf%(L*?)~~glOKg<5kbo66Dlg(GiHzi>lj6#-kuv(5NzWDKt#@2Y7o_72*ziE>fs?Zv59KXthiz_LE90JzjZ;r%F+A3#&s&wE<)Qva35@&`h2o@DYb1>RQw@P3^AHp~->HzJ<orV2$@I%fQ4Z~GbZN&^;t;X8CUGerm4CbIVf?~BafDM#AC)ybgqPUonmbgf8X3QZeFNo?k6e8{htL4?GVnVZHKX1tqLhIJrZqL112E`PCRbAZ?SEo=>b?YCurzo^iXEcv*?3Cd_5%JxIyQBhT#P-j%OE4_PrU;yOdDbs4()h?-3R*eU>YEG_VJ#}MHMcH!i|l9CsW25{QRL}(sl301#C$K0M{5fe5qaOW!d#A@bZ^}xil%hLzrr=!Q=jPz$T8$3#2A9S-X?D@o<P>$X|H5>jz$t>OUIEEhU$ECigyUg=vv>MEl@prAHGo%p7|8r$L(tJ>@XV*Ot})NfBetEmI)FET!C945wTS%UpP_-lJA5w!0wq?6el8-<a?In`ENV=!LIo0*QMQqkjBFzJy!{hAG+D2bHv9tIn|GCbM}oPA4);DlXe1c`W4~pt1D3h#p4k*YiRa3SJZyUkJ)%cfY~iHVFf-Ck{#YF%t2Fkys`lXH|^)qc}+w-H)nxVc^vqQhhmP==Guc=6cz^*4+Nc)^gppsEVc!25U=FAG${7c*G$5Io5YLclFpds_h_4rk0|_8R7Pn-Y05gWK=sgMFIy9!Z-oIe|4f(d=_-%K$>vp%2P@ewm}4zWm-PIzM)A9&?Uj6nBT(Flo-6)CowM^#dSQ@{h57D8CFj~T<z>U8h~DRp(){45v|PpI&fMC6E@mMu#2J5Gdh1D5k}wffGCz;Wmt3+Gzy6}0;kB5gkFw<SvA%Ig}sB+1agit?fewMM=#i#6ysJO<LG5Gr~r>a3uk!K@K06<NMHk;AJKThHli&aO?KI9jKx(+Bd_cf@P5l^rA8-|je`VQEQbIAS9*^3HEn#vp9YVAXk!ab6cv6+9~W8mA7)RABb~Vz?l%I>*&_&oy)$RuYe1-2QQSKc^M8(--VGO`#oXE@h=v{R-}pMjYJ1*oFk0v4mID>vBZBy7J}Qac{S6?Kz(9+yYHx^fp;gq>eyGG3daDwCRgU!@zap}cgY|j|Y=#K&7D1W)!pryEY9r<fRGtex_W;qe0#J;&A%?~<Eh~x*jW!PMO4g_uPu+=v8i?2oLRy9NzLRNL%TRw@d|HAD|1HmhS%t-p#z3f0W>)K_0w>+|Z6u36sjP$&jZQ?z#YTs790?tu0vuvTjm}afyQ;Z`;B{4l1Dm?4u@Y#Zs~SO+ajt42z$)DptHeMfPOM@T34_C`;!CXJ(qB|8rayUbV?njYxN5BS$r=6$JI?R@VpysD*GV?5YEsXai8h4O)ogBtY#v$PF=Cm$%*O>kq~TC+UyRo8d8hs_B*nm4%5ZWR1&~4CN&p%K6_LUw-Ai$K{VUpN2ik0I`Iyd@hTp2~pB$4KN{aNY-69rq0egxdKo{0F8ugK`ODjooEzqTz`%*A5H#kCH!`jM3xzIWc*l4to!zxs1`I$H=Y5xEZ8g~Is&^uknwrVw#Iw^Kf(X5f(i?gfR*zIRtP0F2sAFPKDA4G7V+@ayzA1}CVkp*TeiVht9(F}JGp=FvpRIa02MHE5^CGy#y*kN{3XE`JP-Q0Rcdod|<1A@1eaEZ?Fr0-j4!a(X!CyeNoWWbwn6ccaE`zM-k`@N0a0g&=EJTtVQn$SzqcSePGtv^Bh!E}Qk#r=I+`D~ZME3Z7%)P0$ESSWZo)kgJA0P;zU6>43mqtPpILL1<0_@TU1DO$BM4_k~4M7<e$AuJ=F5yfdOyr49e9zfX~>#aQEg<UzZc?H!kYcZP8`r;47nkWpwJ%{WR5u8#&HhR|)2*cu*;ZmdWpc~XUn_GxgT&y!K%k_at(d58I@#shiV)J~QMvX{N-P%F8e=YxwNZcMR1)}ZYmJ<t51xTlom?jiZt`K?bOdrG&6vzg%ivg8^5<Wpbp=T!j-P8GHV4&2N(#{uxr%y$ia#^e6umA=-g0c%JIV{!j{;lL=r|FCBn0#4LoB+;l0|!uSM<omK<^%It>8b)GqDbRpUtKp?C-FF?Wqay7PfOJ@q(7E(m#7X~MmWcW3J(~a!o=eN%S;}m*pt(ccqB+paY1i^a0_0RAa0E$L}${QwEvY+0$Eyf2#=@V*Nr}e<jF&3JK|qw&<l{g#K-&_&g46}RIu3jQfuzMjD5<){Oy_oP!<XsQPmb+E!pu2w<vo~OFD|Y1!(DM)&>`-i2KSTIp7iDH;=y|O>xVen1{6%8hyBSahJglc=7^Mi?_;xukiG(Fk{ViFN;O)!Xcep);-roWXURFd)|yX7Ns3Ody2+s^Vm+mv~wOwBX&0dJiweH%S99OVS|%as`z*dmnX*=0cKg?vd|B#j1I_z!Vv#}oIIQglJIL8Cb8g0a0T?<^<jZMD1{rG8$O#P!n=}3k_~Gy2nQ6waU#<%>)qd$ynPso)y@D>WC|%2nmF+bJ0MfYiKeUL<zYi@H(jj(0KSzbKrf2p`SrHG@;4XYf6`o9v(p<2ko8;9XB+R9Vvm%69L4Xv_d-x+voZre3Fv(XKP)g6mrenWH+wN0l9evR*FQ5eL3>SY#ykmv)p|#U*5kILi4=#IV7Y;~vL+ld-t#DkDbTTk8A10aXvyOkV4oN~`m@Y$MRKs*yIfSh0elX+j(dv0Q02Yl?h}b@Pu&Pvibn@XpMk%U0qj4bbi^E`(Mc_K3pLI=kDxxiBXe7GtC<}Mf<{jKzGb8AYe^k36E|{?x9>+BM$HP@@B7dE%z%$B7Exa38kcm=@3kOrxP+k0oHuad7$bGaQVMzLf@s``l4Np)bEZfto#`_q#wI{w_7U#QN^>bt+2~7-rfzZ?iXhPFAaYkMUrLJf>KfEasRCuj9_FQCd!Fi75~~hfbTKJ|45W-~<Iz%pa{d{tK2)9!oHv`$9BeRn4-==peEH(Z!zz>Jf;1JNDm;H*tb*+FftF#kz$$*M9vrI1-Gq_O7l}a_5ZMl+Da({*v9YqO5O$8;1e?V1Rji8g(_I?QUMfPHv`Q*F7Bjhp8l&;dMi`+<G!X&<8p`q|H*x!A`8A=n8W~~ibc})*+LR3^V`8@B#51GkU7eWKX0lVyl>0Z}UR8@Q5Zki~b^WxOzOXESqZI$&ELnB#XgdN2d_Z7DvMVlwebBauKNp?CvG<xYDyV=IA~Oc0j^k&`J`#UM8Rnua13{!TtrbWlKgvbkORRPiH9$F7ZD`_i5iYYc2n`fZK9dY?VCx!)cYW3;r@wvx6O}mvU$DG?UqKmY)Km){0C@AQIhzqOiBcFq^-E}Ro)R857<*hop$~1zNUQ?7z{3oz8I$<GQJXnFP!>Jdb}jWps9Fm*)*b&q{5RK%#z9{%XR4$jZ169HSQ6`^EJ1T`$?zy-QyxMRMuep_{{0&eq4_Do5b5RPLj)_gdQ_YcralU)uZBb{hr>GjW<|*2Ksh-*VHAiQrmTyj>5oJ~MX?F2=Rs}~6+7k4nzapyCfqI|xFC!n730&-uWh?9pf-RaCxmdD9~hR9Fy1>SE}!JrCb>od5}E47xjU~w3aVmoI<zkKRq?2O9Pm{d&V;fI$CpRJab*5qLI>D>p_g~4w-Oc2`ikZZG)GlmPSA0(HV!%PCmC|T$QF3ZRXkeex}v=QP1Qu8KtANgui&frm!+`gcuI!cJsGbQO^u4X62bnBGdu~JY6cc?9is?sVnQ`j;>%F7_dfSm+-Z1t09&M*K=PXaaECKOJgX-?3WzoCBBk;xzz7b_;)&~P4=Ki*JluR3qOe@ROxy##^JWe%mCt1xFcTwYMXYMlR?3PLGUxqgoEzL7MFr3mTr9bXK@0;M;hj<|<4J(4D_F3_O6NG&i!SkW{3P3P06^j+g3RX*hQo$I)Q8A$vJ_`>*disk_$Z^JM19Jj=K`ooc=spO=b*1p1LAV=X@=n|OW1T(6S<UhlCDB;EkqL#iJy&3R`^e5bgDBhk^0srv$G{-tprI3n~%qplS9DwkeU}R(fbkOWD<0u!KcA-<^?jze$$43cf%79axm+k*;u$nEJjBepU4M74`U%8obNe}onpgpg0Y{EJ>J+Rr>4{KxQKg7hCrfEIr#XMZv_K?%zSlv*EW2#Dg>e0($Jn&2|2$g&i-<W>w`{&SWJlKlsrlft#KrQXH4xGYIh*!ej3X;i=R@H2<~1sTM5W|B|ie6s@z(r9rnf+D{Q!c-e1a*W~IQX3Urdoa#=$b5!|ai$5zL?h^(R_0&xCRnDY}D6ckbt5q>}*FtIEQgxetC+z;3H7TE%n^f`c7liJ}LWEs+#6LeU2pWN#YUz_ZpP$Cs%Ud}W#Kc-F!)E22C_12wY4gRf$nsR-C3Myh^j@AzJz35`NfAdt)4E5IRfPuZff(q3!3W*Sz-iP>AEPlhodsU@*gwqcX>lbb|0vwc#rY1orUrpiY;;Lm$Z=LT8>;Uqw1e^Rq2M8n-;qAg(9d2l>d4}ir;ahBWsvDBQME*N8_`cs=^4qs!a-*gox^>+<I~f7ZF>P1^ci0}O3R%yAuN{keQoqh?2DowGxC?4LAq+A>bB<z&`A6g@Nk<vivVrIV?1-w>!UF?JdvQkGfXhOvQJn1Zo1J&p>Vo7PhyDsUaXnBP(6wMH7D|`Gl%>v$2K8KmFs)ISAZfUzW_Sok)@Y(d@bRcO#f7r$i3djPiV&V{J$cuek_OHq-db^<mi}l9dC?Y5Lvfl6By;kkS}3H7YM)bkcWYXEPkfC%HaH5)cpwJJ5Xxa0Kq;3;cdaN;r{|l;9^Ma(_%DP5N)PboaDEVLQ;Z-ZQ4;K<sd{_yvOI&MqxNBw^68DHhPehg5ax%wj8t#zdLmD7L%Zc#Rb8<YSA+2$HsOB>=a7~Y;LBMoAz+Y|h}gXT4fli;YLzAp^c`ToV~NBaL{+7o?1n$AYgwoZya8o|%#qR^g2|U`%k;;Km9Zr>4|$A#Fz8PsQ<ywde|-<9cY=D!;&HWNgQ$G8K{B|H$+dea*ZW&K(|EUk%M`s`T{L(j9*c7eK1FUuaVjBkGz1oE7N!DWmA$VkRV5|1ug{Tzg=d@{80gy+;&51zw_ROY3wEl2j7?bln422lBQ<n>7+J5htOVne8lz*;$t<V%_(}=(eBX?Ybrm=MDl`ywnWkPdqKkA99i)E~F`0BU2@YEuYuEsHnjvH5Pf{OO9CbZAef#+Kp(9fN^z=Xxkauza^@%?WO0;naSfA#IzX%3YzU&f3P%~b6@@Q+gBZcy($$B2*0);>NhUt?SiUE5zNN0AHb>Fl=5`k{Tg82J~WnuoiCodeoabevM;iY9zBk`f%fmm10c$FLI7FS6h3iN7rtLuCA?#3@Zm%dOYdZVH<hRkNfN2s&(AptY{?&SSX1N3oTD%rmE{X~&vM$GCj;jU%@a29*R`k+Oj<uDn44#vjXF|GB>*?EK{VwJK<!5Fy^^>$|Y_Xw#w-=kQkAPvy=R|s#ubKa}7O|gEa;s{;U83+#Qh+9HozSzn3$h7<wOw2DA7sUUayt$T#%0mPIaT{D!&r~3pNRh>jw$N2Wo+4+wqcl%Z8i~S>nr;aT9c7oG@nTLD42m#G-`s@5_JgPlL&vCO7(%OB!YHp)T0cFE56M1-Y4*2?Sj}KKHJ=@k*7e1CgUa}3!@~*&4z4j0$++x`{eU(y!kk>`Jo(j@$6%hTqdUWR<AZ`u$Btb+|IhA1f*q_Aw7+#wH#bUhEB!|#+z(Lr7;CJ<Iw<?y&{BV)XFJm??&+1@*AZ5bFU8?GQRUiG)zLxYD*KUxgaIB5c?f+UmVub2L~q-o{?QKJ8+67<*8hb(#vK!Q)m)`=qjs<bG*!rAKyrBmT|Y`ynR&E7e$*v<{~a@VXz7c5Rwt7CR}&`5U?z3Hb0tEt<y#YPL`Hr^-BM>}JwJeI5_wtGDjgtxICjysqsb4N!!|vY%|m&Htf{kz!#>cYfldapjqQUZ0>a}x{%2_0#2eooACfxRb<imQoKzJU`Npq$9~y1nrb*JtH$P5(N16au2kZq4B)4FQpyG*-Xo9(MbhSlRde!dgm=@t`wx1>|^^*i8`<sFd26HMuj>i6F-fMc(9{kCb!+hdSLTz}p1(0vIV15Ui)9D@8nXTmxeZl%#_c}Knpx<<95Y#p9+im2f-{*I=q(hJ>olezrI_30@Aki3eQh{7FZ~d6hv4;ea?bW<tKa3LuIyyN;W7o_Mrn>}>a+o^Vg;yCL-~!Q83CIKL<c1Fj8#++-tI+6;V!P%ag6miKrh|=c{26JB=z1h|Ml@r0N0l)vsPJBP@=j?rhs$EwA!iL1HBEhI%iB1S%N(z|o;?1qDo8wnk8L`FY+`~3;)oEyK{Z>;Ps|_cuWcB(ZmR9r>x_oW6W?+K{+T)M84Xinw$M;0>1S$BW@fI~K0hw3(1;xh_~6jVD~+1@>j<LIV*!1MJZ0|n`6;{bY-&9L31;hn@(d{F1E*HqePh8|Z<&n((ia_;Gm&x1+|h2`zK*qN3at#T8;%1OJ;k!tP9)1Ag-c&t#RQ5E!fCzfVAqnYVZ9ayz)&CchB)>f2D|X^QdLJim*Lba`G9~K8CE#hiz4Vl@5=T{eh5)Wftoe6FSCIe`GX1*{lGseym&#r;nAYBiYmjeGF7er-dx$$4IHHl+%+Gs%dx-Y$~<T?cUhh1L1p6@wz@Vvc5&}x^yjaY{{!hO!uqkd*R4tfdqY%u`^FB2s;YMFy!|YpDK^6_#Rq&5%=aJYSFJ1l=910w<Gc9W;3i6e7Hlk&6`5<#LIpk`4Pun<fpeqNy)Crec=%c&ntM`XdKcBtO%rgZEDf=<qqvfZ1vN=!Ang~fq-{Z2PkXtf4o<PadMU%OnZV1E01vA6F`DC9yJ>$>Q`ZMsAuf_ZDn)@V8O(l@5rFr{0HY0`mF^XZU~N}Mg_I8P7CW6D3lCdCHKW=}6_M%AarK?f=zwI{fSXuR)b8+hU^1{Lmj`&0y7_7e9WlS|5neHKfO-)kCB4fSvz%#kU08-*Y(ocM4xZ9$xs>DSvZ~FAe%Or$mx!2OJG59q7VA)uHaHVeAA&KVw3v`;6Mi6^ZaFY2{suZq!*BUZALzt93TD|YxDs@thD<O<8y(2<q>PAoX;bB=h8rybAdPYwDWQN`l+|tn&Xnx1Z%}PY+i-VKcH!s0o?ez?7m&fw$YA84($8@zDtdU0uNUHxO%(`gB(032#m5UzoOl^ywAnRw>ebBs_o*Kj@Gy<71SOw~h-X~ozbZ*=cuB$vJM?v-{9MT8SVgX<(&vHjGxFKgRD^-_4M161=E6Kxbsf`Mqex2*L5C_3Z4?;ks3-;MU#@0v7g|i#=#44_)@_0dAR-XqOz?(yu5#O&IYnqo<r`F&Uy&&h62hxwNTJUMK!#0zf=wcGN9j*JoShm%^#aDheT@9c$kOqR*ORjL0vww18devJDF9sze3G)p%*BPcOzDs;&B5p5s|1!V8+LvR^>pi?$_TkN^JQ>#8Xm!*utGL5GxXr^4^W_Wbtim40Dr#44Y;JhFc6KQ+4whG<MzL+ySz5rcmCUm5%Jfsat`*|^Y<o^l{Dw<bSG$Gd7QMjVIQt?MG#_C3Y@y&%KcK!WSuR8I1V#Um>mCUbJ=HX?b<bAv2;pbJBvm?Mh-OPS>^&4r0CMrMTk;;Ji&nn&gZz93c5?T9IVt2d6)S|#Dje)s|nQ?%K4p;_OqYffXI2BRW*yZvqm;_n#50saJw2eVNt1@6bpfH{_Q4wJ4O){@+4keKjbY!3`t^RDr*@nbgI4BC7-B^UF&qrAVRb_N=DA*<zye7?HtT}4K(QlA^VsCR6!NtbuDBAGiAfMHUzeOWK7zKXNM}KMykbdEF$p27w-M3Q@rHJc4%miQ9Z%0L7c-e#?hb(Lsf|u8+l<|tB|!%PTyoVVbc^X)`XiTo^6qFrDWibAl1A@?14L)R0m8%#gxa+OTL-G?J=Hfi74572opS!qa|T?>ZCu>c7^B5z~_n&nZm3qmrOX5o#LI1-vE8MlY7mHMfS4nzm>=!&aLyL?-jlNF9)}};MgoXuuXHc-~mGIV*%6vXME}&<Y}X_4Lj}>iCIV*RXX2vO=U*A5kbNB19R3va6%S&mp#xKJhDRO*FoR6^`%Y^>F0BLh;ZQn??Wb@SNy{86KM-T!HH|L=Ckhs;xToAi?G7fF%z~mY{H;2!;2>@hp5<{m8JR`)Cx^Iq(GQv&_)6*N86UwYoiS0HH<n$I_Xv1I=!-l)#r;tKV-n4S8#OJ=DY`Pi=B`cx_5Pgsb7nr1u1uvQH$`x|BkZlDeTEsCPYm4<tRkTyICobP0ER|#u%)c-=1Ty5dR=o&5N5KDJGi66)P;s;loZ2_!ZB^d5<;6di>O~%fcgKzYY!|EJZE~f8*AlO8d#odR**}b!8%D(&U-40HUgU=1bt(S+EmElIDBEEqZT!)ue)j=oGB{X)9il^JGq8>%b8^3t=!9%+XD19g(`bG_#A5#(f&F2Nw)rdDVll5tdfe{{D^!*a@U%Ww@o>7^{K+1>x)XS&r=~+K1_881?#n)DDFM5Ri-km)0H}hM544V6htvdnS(u0DO+vZ4Y+J14c*!5k;xkIWac<NWE&<lC|08G~WxhE(YnhW<3ZQZrzcomQX_U!}Ui>K-BKzhodFd5;zm4f@Jg=3SROo*T6>8|3O{`RjE^`P>VX9+{&Lap~);j+xYFr%>8;WDh<Sc2WM7$moi~cG7+tqQ~q2P5LF&$?(rjQWA0^cc2c_b(Wcr#HW1eo<qkleN~{@LGIz8KgclQ^xO+q_Y;K)c82>TJwz3T})qe|jPdBMBDE3>AIV)qEb7&(lOA~D<9q1;o-Ss<owwLI!+%CcpQS;q@`mk=TO9hqfM1xqNtp-qtOO~Ktb+FoJ)28ZNZ)u7p0jsF$3KLxUj#TLX(t6A)^WSOMB6&lgo!2&D8Vqa*!Qp+XO2JE_tEPlnz9=ORX^$U9mBYpD8Q{)y@~zhREuVYv-A3^dO7n9()0wLuK^{_RJkRU%IiQFMYLVlV-JGW%f3^q~cq|A13|T2`^I4tdN15q_sOdc2!bL%`UH~t{p$JesdMn6PM4(sh%on|Tsoj8a<Ofe=&{OUYCZw!cFz;|iWmes4yvM$Iz@E=pqhn*u|55k%x=I{WvTfL~!lZKQxj1iWiesS=wS_qDeG!MTTdd}}vJS<M+W>Z~vOfsbU_cHwwuEcj!*l}glO<601b93^6(+iZ39NYwnqix!NX`vq-{y57z(WWv6&eWwk|#n=BW69SBi=gV#3r!e+AF)nqrkeD9?K<Qy)m_7GneOeh)B_|wR{!W(1EFFCkf{Z#@TV+h@kDte;08Va8#uhhCx+OrDW<gR_49<5H6S+WFCIcr>o<{)yHmdv4TnRCAtgJ9M0zQ7W4m(>^k8YsZY92Ei@J?7!|+C?z(BiUc=di*D~VAmPInJhs4f8|J&LGPI*CpKxDmw)H%~cxybq+zJ8R16Q13EzC*AJ@s7&~mO-6Rw9Cl(STVdR2`%_n3Mi1Lxvg60QGEA>r~t6>^dM8`Htr5F{BbbBSSrf@XOa(jlfv6og00%{6g{mAl<&Z%c*%tw=7UV5v<CigWdzg~jSnB}z`nDaE%(7hk|fZF=`lWm0qdO$sC16yYn8kA&+|}%eQf+@wYLQTwbE_%Zg43ARY?1&F>50%cU6Al-n9$bI;`-5d^|jb|4pDOno)l1dc(?O7oo3*s}c=>yw%?vz%_xB|BxaiqZUrYV$PpWaWjBBQ7Gr4gVmebGbrTdRIzl?S0WiMthU*|0l@bci)HRYlext`6zTqdOU%WsQ1QA{<XL%_#@F7I4E@wgNss2*Yf+YXnWVNykw|3sN7P#v@>Pjq)aeE8CBj*9MkN@i07L+%k{ZlIWe5Jd*m3cH^SiDqYWR6$R8*{jk&=uNUO>s<gjWD<=lSRu+AI_#Bij`Wb8%3t()=|LSit@1lFd`<Z%Neye`FqQ9O)?qlZ;DDAOzWQlFkSE77ttKzUAH)_mVv%eG$}NPU|2y#IkmD`Omx`hSNt?O3E%4$L@aBZ4}h2?kysfrTS!{yWO)J_fg8J&(;BXlDG>XK~!2H%0T|2N$M#sEtU#Mz419O-Fd=h^M4R?4I;186LqjW6dBLNT^A&e2o>cv%ZxV;VSJ@SAP-BV7(JNWw)(LFcvtf}ncu%Cp&-BlW#hBQ^=-uBXmpQFmR!gKcs_VRAEW?OP*l<Y1kMu#$h_<LGk}aUNEsmD1LRYZ5d~b$^A_F!tnR(U6Lir^MEDYs^q;mF<1|TWaqYne`KL$efMH!Q(Ezmhi_2p5^s#=9+ont%Oz)g|foU~{SReOut86*{yDn4p1FvS-gR;H6*g2;$(*^~~mak@vN-;0qQwlI<P+z3BRkTkYeF7)z)$>4HHXY?zUxgk$hTjSf3A=-C)_qgG0lAXuib@cM@<2Tbi%K|8nn(kYVR5!7eP{sK#aXyV1Ac{kxx{4xl_X%)b#iBAmNu~y*8WJe`V4(z@b8Qiq`Chxd>`tMIcTqMn9OVU{DUvnOO{zCh#iFzbadYL@6i@(XnMpjK5f1cw@PfBF=%zK^aZKh)@yvO`07D)Pt^}aW!Z`fWDHn(;jGZl3_vep2%$7`6E#4aI8tDj6-B)Bd_hduemzR}F0Jv44YuvJPOUZ*P`(M**EtfKq&BiF(K_L0R^O<oZX5cvRmg6k5-`i$xnM+8QSn*#qvV=6@HtEb<_{nTw)vB9oj%&DYX=zU0C2_P6l}-z396Fiy_Nrc`$$;!v8c|cr+-2Mq^WlvpP9bd8_Zk*n%Gn&KM-qdIsiZs0N@I}%*MyMVBtiS$<#wN0t8TCxB?u5$QX)^HYUCd;`dTh@|=TADW#NB66^}2-q8jC0IJ{y9s)Z8M*{!Nu0F9!7@cb|&zjx;tPPPr8+|iBN<Kg|ndwYi*XF@x(rVqls?7Yi&+a}`e{)x4G!ilCZc=4^I8{f2gwCfiE%V&I@4DT)x8_Z$k&rT;&Bs&aYH%~%o|#M?87i{&EZLtoJJVUj9SMnfI}#NY<|X-*rDr$hDYnmNyv_}djnH;=+#;wh)oSI<@9f_A>+QKZwZ4Andh3Q3r@Fx8@>{&Q*Wdlk8*`sF{tM|}rBCOgx;7OS9ZXtQ^TXrT+AG`c=HqOsA|X$_s3bfRXXC+SbTXEUB4T4*)<wrtsib5kgLzD|)-;`aHJ=&(-ZHR*Kn8fLv?T^GusBu(Q#LVC6DI5<g(2mz6;Z!88532pnR-9Af2up;XKw3f|H<FEwPmLNv*UH<?a2tSg&LEQymPrMq}E8M(x)PGbtu|i?yH~vy?5UqH-E*>Zq4I%-&$uL|F^BI&aiWK(^bvx^Ql#tPq&gD<H@PBEi{=<CIUqUr(0?_?#%vX+;v}UZ9iMvBR^|5;`gIPGmqDQQyVAizFsVJes{*2zE44<!h#Zl<&paO3+bl)L`-z9>Y}=QHkYeIjf5y}#EDlmIUDEaO}hBm*!>;PyX_}lYwGW+-&Vb+<<6bD57j5t>Gg6vQ5*~_+F;vLvcr_dZ0s477H*$`{Y@BRt`vL5pA3fPb8#W<rctUs8%zTwfubW(T_5WrFIASrwW%~8&Mux;SeVQDP;5Az>r+*{wqMNe6ZQ=s3yc-P+Dudt9p=4F8>p-1mz`3|$b2%KjzomcCD(akhRxW(Q^du;;<xt3rQs)(D69z!PD4gnbL^EcIv3^=GKKCpDR$eCV%HKWq!a*Ypjd@cN~A=WLJDP?NKuL@6~a`H*<@_Gha4dzft`r|xQ+EoHkdaR9_f;2xjwwk{MMLR+c~FjR1g7~n1m2GVJQ?I_+MQ28=gJ@s6AS{fMgBXksaGn03JtkfzVLF>)V=g{vY$E%G{2QPyyP9j4gFA7);FJwl*t%_cAX3_K%$0q*9epO;}fjMJgt9X%}pM-08j9kN6-=@xa>a>~9UXrLb?Wm))wIs2deFmBjm3EwhuQ*Yj@M?>Ix11T9_GSDI-SPZr;{zrM$L>*{;V?<gA~5+_2+a4L+9YNA;-vti?PUng!~jvPL)xhf1-O@o=OnX2q>72AKJzcvdW6gDtTvC&kQ_1@aApS|B~0H~z(hr)`mE_gw`VCrV$YhvfJSDEYTJ-0b4+wIoh-Y`9q$KvWtR2=rY*lrsq>NRiF{6iB2Hl&;;$Y8o`mh>Nvb#Yl0_qWZa-MyWvn=N93`0-p=5m)C!QC)oI@|x}BWAEnU`|14o^S1#EB#P?VR8^+_#ZQ~JrZ;Pvx!PyIM}?7lS`e|3kbs-fyd!q<{-Qe5?`770UHsNimR*|Yd^{Ez6cr}1YKPOdf9kjG-Rs<!W`Y9-0aQoB1}O*z3Jh6@#)L{ph#@89DzU&S9UmnYlc&Ssqa;+>7}=<xq*3jZ+nVq8dt-KgtFEfC)Xu%tt)xQ;q-QCpdAICvb6-7Ivuz`Wbkkc@)}>M*vH0}8*QU-1TXTF)x$abep|$BW(-S!!Ke3fDAK^D8CP`&34Bi_|Lb4>@Y-Q_v=e1qGWa+{>6}bS~OZQ^?ZU63xo23U92*~>nQTKZ%+{9hgP*`Z5|Mzv%n=Nb2@0BzfizTKpe-*P%W!uZT^-?8{$M2<KZn^(|nPqP4X-X3lRY=7=rF4E{T%B?~6;luk8`~;RDgI5<Q1O7%!I26H2}uYE$wV@dye3~ZBc#DMV3qZ`8*5g+Y=5Q~J~$o}L>~_)0?7J&rUEvk;{sv>s!gcj8m;ks8rPw*hr6t&+WLwN4cYx7#jYJG#*QB;q!`5%aL~|>4hjz=``rh0bZ~3@^tR!2DjFj*c9V|BJitg2M>9_``PF4{{@HuWsUhSfI2M<QL~X<>TdG=aCu3*Gh)dQ)MJ2Jy{2OGUVhcG}L$&#IA}k8-bY5MP4@|pQm7e9|ueCN^<_9KE`SQ)FHk=Llo;9q&W#4wshEicfvq=&am&HWtWm67)h<tqIR!87$I-JcXv$i*T&&Tt*R?J_KjoiF^mpGk@+xfM2CfUnM6&4i@77!>p?IB>?k7a9q4vd~AzqAoHBh$Hj_%E#;<Mv~2%Fkv3ywz&<C5lc&g@Mt(hxaB3G_cGHExxJx*_-dF{=43O-+ZUv+ng;oQx!Wme^npTF`YFzU-$c2aZ226t(};fc=~(2t^N9cI&%6hx86p*me1MlHCyk$cN-lw@%!}=?|c(CalLuU=j^8WljprBX1n{o+vL;J>|WmVmiW2vjraMOLsANaa?pUp;oci~I52h#NxE7{Ao!G#R6Hy!MGPS-a6qrO;#onhFfvu=x_~~}^RGWu#e}tbRTdCD8?Gd1I!jTRYa{Xb%T1=5_y`T`kn-FFPAUnolLib|3rXVCBUN0O&kPI+kM!|a7@7<XACHv#$!sP%BV8E{qO_?fI+s*Q(-pOnARrwSFLP$x5XneD88xC16p961edk18M{L{2+w?pe-t8iH;<u*UP`RBU5x=2!YFbzoHPio_GPL_4GiGLEGcU^BHVc(Pu?iDGj7AUaVdP<XfEbNTI4ULrR4f$LAT)hcfcU7;paP?)5DP(kj8rU$mR1Lf8Zi+C2MeP@6UvC9M3aL<8GTTS!YVm(pg@T#7KaD*c-RNFJmiMO<bfv$0S>rKs=-GlhlNUnU=_4b9;|~&DVir2EctL^0pLR^kdQ}(F^`au$iqkkLL~Aa8eL!}mXiwT!UTFa8BHLI2*e1&kp(8Qzz!Heh&EV7<NyL-!gPU92~<!}M%2iI2_T|G9-xO2gy=yu8ciG_14a;cjRJ@)jH5&(#8FWt2+<%6;G}X6uFIhWfei}_FozL~D-=R(xB(JMNueNu2`;dhC_r5m$^qxPIMSt=dMO7XQHceLp`t?L;!NnAKqwJ`@Ce`}0MCR1P6DWCaIOg&0grR2l(EjItup}t0@JbpBqR+<V?v1}NFlZI0YoH>l1Pvx2HB7z8OMw=3Wy8{3;;$50007QVhmb)R^uheC~cO3Rr5ClK%E0DY2f;%i2>4$&e%#Hz|azsiJG>uZ$g#vDh-E|0u-#i_<?fZ;t9_ROiZ)ru@WOawfg6c5xmvRQio^WD?!lEm2JtaeVPDZYt_;7^anWbNv1ljqtRgfv7WzH!IQ-0u6_-GWyC&3wP_lLY%iXAf|t2fcOkoLH6Z{>`&fe&0+2B^*xt-d?1S|ve2U6B9`MaAv<Ok0X_xf&_;3vt9L<M3*Z$ZYh`z4{27@YHW%N?b7-JUv{o<H8|IXdB34)`Bw~t0xk{Lt4^^gUxJz@I=p$d5pPNP|q(NTh&1g;`tr|^y^X&5pB>dMDROm79MqBVpJ=Pp@jm%D<hAOZh7-8{epq<lPmTIpuP3f#+_QWM`okw6D<US{UpQjH$VW|`j;Gg<SMT9)pJAhhf=AZVlwO$b=C%8Wi+I=r7{&~BHCqsy{d?t3#OA`c|IEsS7r@whY0pIdHuVJ$jr$f7(_<twouChsBE*paMff9I*q0pPqMJ+XNN&TlIlePO<ZN8J>lJFNddspL2n8`dm3?;Lot8A2_)g8(Ki2dW8K@Fn=+YA^N2uzjCj^jxkzU~A_9Px>a0W6ai#1hiN~JJ#uqOVkxP?DDm%k<np#Wh=t*6hGgW&fxgice3oO9+QM{5nT$>#9!4v0%+LD$j2>sa8NArrr_I{S%$&{{K;*QX_vG!mi|IcL6svDh@$@&)7{PEdFKDJi7LMf8bTnI`*9+a1jiS-8oT!j%u=-IX3G2M@Q2cy!*D-yrZfg7mDf~ZTZ@f)hG0rh(o-ZsKF;m5&}wX4v!{M{AaxD>D}c$XhOtzx+oWEhDXwrE=?|JzG&PFWUl@3qNeL%HgA<rca#%EA8FG4|3^$g|v4A$mIHYAwv{j#-D&ioUJL*r@J1M&<h%vSBQod0>)E;<C1eG(}p9er+go~S!dd%R5e4>!&nr@PUmnx*|cH@U*BCF6}giA>%3+!xJOd-W=HZ159)N$f6$8*qHd^*K?%+xLyY{<m<G}w0@OT%BGmw^Nj%cT7_0gt!4hggIgprZgdrtGqCkk#a<=0Utu7R|HmzOl)*OGdQZ(p4E+Kf}xiUK}RTFvY09ce)ui$p>tEt_2xSL8e3Gaqxg|()KQ{^ih(xBQ>!Aq8QR1jYZ;;1-e$rI)Svq%nx0&jO^@j?=jCkm0yAYwvh$+q;8R4mt9rq+ly!id9*%*Mh)Z}F-dIy<xmP%3mTp&7Q4r-6ob~0eq2<=D*YP?s)Ex~o5YavF@oQed%}*`9JpONdjvd&(f%q{?OUkN^bC(mL^hVSvEwby-wog>Bw;WE4=RufkP#Pk>b7$lt^XNhSmktBNlzB>guC||5f29C=I&uwx@RC`nBdjg5ecT&?Cs^9?Ss1&LJwqLcS!+=#y!w@#Ghyl6?RiqWe~Msy=NW0p`Y`LgkdN4-r_O*j&2k1?X=E4p1;ou_6#%4fDjj|{9l$Zdbn#eAkzSAT7a__h7(Dwe>et;;tnY(Xj%I+3p}?toZ6y?!;&kt;eujd7j}hWMuwb4iO9t&xx?r@1@jq{4Ty6{*R|BGpR~9mK;cR762t<JAvQ+D<|+-$V*qta+~u_3R#ai+A=L)-I(hlEOQll`!nTSJPC<zsPG*U00oTuU@LGP1ihA6%HU@kkHn4Jn%YM_BxDO2~UtFId5j<A0<u9<vPxp4v)L5h1T3qgig&fmDo65;G_kcW(dKspd>p<dIOlssK1EQ6EM2wf3JUamB(4Rk!oiUFlAFQwdCC#6Yt^It3viCirq}U^u?3-MjZAuSw2tKV2Pnmcp1=#<9e>CXM_`20hWG1NAu%PmsZT%A;V3((_fObdwl;&k_;=ad<+{8s=*$Bl5M+hE69qIda1@dAkEEtO$$(o+v(D%#N-FcjuQ%%f3r<&w})9C0}-?B!J$$7GNm9;BMOd-UD1748-z346k^TQkP0PzrD&ib5sg(2JzGWqd78BNpM4|WVwh-#=sU>4W4{;zYrsgV|D1J7&SY5)15SQ{_^_^+kF%mVKj*<|?RJdHsmv$p+8B@AqPW9X0R*RSJ>kdFTh)J}ARG?+OBN2~ABdMk~{swvt0wAi1a4ysRjlvj6un1R;?OaBTb(RZ`a7><QNkE2UOZWS;3+~#$9VCgX=6t~G32#}1bkrrhx<+1gOo-u82D=Gz<C~yZ(@N<&0gpjFn)ai!Vv1xQOHN!|X`pGUiaCcyKFrx_$gJ=p#C1RPQJl%rRWv06o(g6x#FVs%ZwJCt%s*vt-xCb5~oiVCt<a+C;?EGF9EdT3H*QL5;hR55jI;lyVotmk_Tv+io{DkDk?47~BHb$Y!ID)PDVFJ@aP-`D>k1C^``j$%!XynU`)5HMI4i=7{ba5uh5d5LNHCo#`P|Jam6O_ByMpm)HW4C^}M5S4dU(dyfkG^Ds;S#<cB2|P;OZt*%>Qe#i<+2sjn~dN~n5!;@F2D>#OyVmV^SK5f%kj1yqwy!;9hITTVMr+VQOhEj+zpJf;OfMEXNHRkSWE_6?78SjY6geIX`Aq5u1A(jM{14G_-~-$#JOjMvJ|CpkBazZW@r>qgUGL}xw8VRA+q`b>OxGGj&>3KiUsCCgry(rj3&ru{sFlXd$Dais~lDtx!s0a&|sA!qV|$1VlufW$&rH`g5#@4kg?hdTz3+OZ4Ayg4FCon9e{d#--yu#PU70LF`=7cflLyiY-H(mZ=tp50N*k<l&qDD%nS4lafKCHn_edD0ALcyswkoY4D*bY^=qN1X;R93Z&{MTJXRugw~J42nrSFz<4h?u8_<|2Z5{~x3DMcts6vEh4CEu}*%n^?h_qTC3=7|O^>O+q<UCw_g~3kjaPMl7Ll1DDaa}(r8TJ?7g~{QyeFgt1TDO?7DKa%?^_X7k7VI!4JO#H{=FRIWnw9!gK`nlZZ){x#Q0#pEHLs1ujAc+&sY@6+H6=x~BR2#d`Cy6D5hsb$G%@KuKr5v1{^JASscrF#`APgT+Dzi~YkDYr*s@px%c3X^k|GWy9CB6{O$fjl<`-oL^s!WGmDJVqYw551CU_~(AVNS=EsiuT5Kh-iIYQQ>^FDx{H&t(-rQ(tTANV<i@w|oW%+$tgTc^Mq)CF3rYqr9u)Mp6Cw8pfOIjNU?gof&&DZAEdza?5kXd=m;P?vjt1i8@J|Mv<=P7DA5g6%FnG!Yd-_7%)+u^iaine?e4)F^4Fr<k@4P>Rb2B};6uE(=ih`qzdam&Hnl>0gyW>5gQsADd;QNyL$i(#E9K>pxs0R@NoqXw1(V4gHwa=fk=Hxg-vl#t8xAKaLzlo+Cg+UK(rXB7Vj;n_nO07oRHm(MRLUkQn|%-epix->8ht3gDBySuKKqLY!6DiyY@ybIbXLVN!!|kC*eJD$&g3GgbUw-;^*+V{v4&L^*oWsB%Ic#Mb$R^D-+NscO)#$`fQeML|AHNeR-%O0Fb4C$3ZLOq^#FXde>5pcZQWYu=C1lrYLQF*xJFUUp2z3_k8IKq7#@%I<}^SLLIEWQ&A;%Q{k`;S1<PuP^j}F<Q61LNyK{0FLL_`SPwy7kU=Lr8>iPHb#ScZIL}$Mq2r8hA;z7r7h^M=JRg6tc0wr|IOB=s&@nj05I-fatVwV4Y|r^nA{(AFOziaxd2V2HQ*kciS&f>q6$H_s4I@klalRb$K}69U0_=1Pwo>O8xpebjvxtb_lz9MIj-p#Tqa1U^=@a)I4Mn37$5z*4Z?B{PPyWnlgz*cmj~HB$^mxH*cW&;bvk3>pK|F$2)db5uq3Jq9St|P2;iQt8_6Q<?`-p`X@Ne#h+`Z1R-<toloymFWS@blJ6W-x&PSc!zN{JXUF%pV8SR;NP^boXSa{*naRTom;HpJBphFI6^pyPVB_e)H6nz9tm=dT}GbI?zokqR%fGhq0phaCEV0y>a0x&!ercN8+&Y7xsGO}7dE39qrt(~O#5aUV&kAzG{0-G1a+fPErHG-E3tnK@OHU}bkw#>i{txT}!;Ro3!!r3wPL>069t(%=njmnXD>2+7rQbVV|f@#s0pDqp*e{SrceU*fP#?KjAurY60Wcvhp1r7NORn^Mv*!1feiUvc>xKpyPI9~*TPbYq5p4*@P$_aV)6V;(_$Xr8YU<9Q4Y$>vf`~TS(IRz(8^nB%t3cz|zzKu#^8s!-}5ky0NjY5M0rrD!)icxCKfBt5d0%YPy9q2Z%B+X4r#vZvR-bzzr;ZG0-#Xfs<A5V`%!od_(kCir<u-x#OB_03Mu*fbaqW<$YzX5=f7hBwzrJl`Uv~7!(s>)*)#quw5X@=O^-62~PKN!Le>ydG>Epb5N-?AX|HU(wKig%lWVyUjL8=)4k?euEk7r~7~{^YToAOV3gcb7YObNV?!6ZFe#O{190LeYjH3nv!rofH&~5`4&rj7{^hnkLjjrMMbx*;d7cu@olYO(3mGeJ%Pn6v5V&t$wSv=h+ju+n3gKL40bEkd8501K96fG*CC?yjDRyZFK-*j;iGO1G=<VLoR6>n=_d=e_9fhNOl}2BZStKUnBn&4EatV!jX=j$me8~BpO(8wloy#ZFm=yjfkif5tUcOTqPVEF$gn9Amr_ETd#gc7bBs?Lk?^;K|4mEVB8k(dHxT9O1U6bvrY?w)1|<!fGd}RhFO3iB_hO(f?*OC`f-_*@5E&d$UF{jX(*L#5j4zjgaG3i+4{27dbC?v`uZC$@g^c`-6RW%OdjhE4+W<$-JrG*R5Ca2j&7OS=n0;^XEjl+5&qyHR|BYZ27L^uWw<V!^2MrULnNEaeJ7l>id`y0)MgD^R_{nnZW-_Iu@Z~Jh@L@>@Nv>+A{Rg;>lDy{k@yRtiPn#Pb6`o94TYLR9V{b=v-mq<#1|b^f8VV4+K^duT!+xlcfp3bv5K_B&qID6yAU!<PUGQe#Q%a^84I?ex5eK38Lm<`3;3VMF<OGELg=T!IdbYW1wT$YmGqapqxy1x9r{NFya?I|V?X)2ig{$<4PW}Yq;;szc0i#dVZFOcho~nF-n`oO69=l#J|lL*F<%xeJ}(~%3~=tQJRAGhEgkdbgF}*?&p4pDTW(Ob3Gde0aUTq~S|0tvACyE-1*YfGOvb<?_Zg7dkaLmb)Bg2N-$j2h^79rb(j-GJ@lfc*Dg9}GPwVQb4S^<7KJFcfK6*_utiqdIF1|fm1ZVgUwZ^2QZC(~OozhHE`ki`#&ZbJllMG-)NTkaJ^yTrxYWoBP7Fx#(hU}<;r^MFaIMlJEZ>Hvx4gX7C0|ptr^k<ko@2ex&d4l=1!NyVx2oxk};9!{7s##WubsXUqiX@EZfl#fH=DA8{78CZt%WoHZTQzMC?O`p>{VFyVS@em(=kWkG2rmyBuFD9O-VzzVqIR)hu6#ZpaasLA$l%y%LwUpkZ0jr`kXx_KhzzSiyF!8RFKuqt1^Z#7ePBosPP$ffPMT+G(2W6m!CvR_JP#!I;`WKzSc)FQbobW9BPafFSPbqFE@_uton#8OC=rqAA(GdnrJSk`0=C1SRP}9^Rj3$td(ycdo%HN{yKQ@7S!|8`VOkWcx8wvJt{;x;LyQi^UA5(43d5@6`$U61dRo7EAT0~A(Q+&{SFtean6ThTyzszc<VSoZKch}c$b)aMvwjgK--SFmYp%lJ{A5CXMi|0~J`8^PpWc8t&XznJOzBK0IWgW&khIAe$`+JDR<<TiDT8l)l-fnx(6Z11<x~jwZ`C-|`OFCdxC?5-05K_wDh9xKo!$`s;B2cn+7>OmeNVEZbP3SC=)y8O?-@uc%sbo@M%-bityPL)wGQmI;~C(3%tuN9zs}A=FHoZpTtD0=<K<7A&r~^9o6?cx1PXNvL7{QIk#tlZvhWTkw2&_}zY<DASbFEWMvP3|U#bG1im7z`tEsS47`S(?Z}!auR42vXyq;LN!BQi<u~~4LaOWwS!?<_C0YnC9Y1*Qh#O%3nj}wi2wL8Vt@J*%2o*MO9o(5pis}+K3c+BCNnQOO>s&t2`a=EGLUizY5>^-^Hf&NQ`p4rmDC{5CX%BH9ZWvO|0g0J0TcDw~#1E|alvF;(ZW*@t|x76+w3>5Kj&v!88dW01xfNSfB<%mTw0lAYaet@8ynES<{kN$%RlK7C0)W(YJtVsO+u&WjL2^nWiKiX896Vf3Lwkl~Uvr5K{f9JTGOmdY4^!KB<jIVkQMAB1iT>9KBl;5O>py<*wK22zGQikg1rjty7XVdfgwGW5UdIZ%fOGVX_p4`OE^h-hQ51tn<JHTk{O~XSuEwy5iBBTng2tvK6d<t1Gp5dY7MZujxe~N#DEl`<m^Iz84p>yq+ZbDi<b?2_JAw%bk@Y@e4cYm0&uf$)PQkfj7#Sq4!R&=ljg{?a@?SXD@7csAp3b7wwd5IO#97ZGKoWP0|5G}O}Sb{PnsQ3wD;z^xQNRaMjAVzU(KK7G|a68iy{!MGgPXiVWdjHfNJJ-#t_Np;-y(`RcU;73ue+>`ov4&^yXwcEU-lp3c-i-G7qCGke&Xw&)Q6`C2)T7TyTmnGZrmgH$$Oxg<zj3sc&8td0pcq_V)V<1|f^1WyUh_(@P*iK*wQt2S#||Q@MT4qELC>ZV7YPcWo2Eq}F{bA@l~;}JrH&L_(Q$Pcw2+J5Gi)ZP(t6k-dTN2@L;CFU5aGr002Q<bCIfYajApIJo>{SfCfR`Gi+9NkaJd@VMpacVKjye`b``cs&Sgv2j`EjCXE%46mZE^*hvUiFC*|EqHD;xLla8bq54qhli$uQM-eQxAKwEJsVt+qMggc#1-L@yhX`*g2m}94PZ<1729N}odZ?wnMEoB5I!)C?}fBq$+$3<5%D&GL{ke@x^6I+YXb`y5TEUKAo;B9FUh5z#4-^8F%Ai?0|c*dXCmw|u0!`aD56gIk(VPbng=KE8BT5@o8dxiZAkWMs;DVJ=86OitRN#kKB1hc|?(#c~he)?ij$ytnn+f0qw#AQmjgJ{B5yll+X^RK(eifsr)AWR-dHC2x|oXn3bBTXs2Gic9%TUm@iP<Dqgk$t2li9azaO@gpAp*nn<(<6g}%*IxC6qCr@53S>Xv9wi7*Q#t0ke)SVNS&8Iw{qL^%jRQBm;hpu<CCO<{!E#XR4k0P9!(Pt1u46RcxGkuWAIz-<)M+v0TVr-@*0A1%>xb0$T4aL>e&s_B5|N1?M<*47j|WUDu{JZ66D{H82#mSzRs+>;ca+C2&M0rC-U3fHXc(m^G;}bK~kU1jN?eoGOYI=`6M3=i{Ri8QU~fqWEkQbOtKAC4%b<&payQ|`Vp*b)Y!n&2bHPZD9vfQMKQ+N=h7Xi?1?H6IoW7)4YtK~f*FW0>MYVZ6sY~-**&iDPY6#gvXCi!0gD^pa%m{bPMcO{fo;P-5-u4i-wnj~L*a}E+ktl8SxKRv=l~p4yd%r%6<rg8PzZz+MWN+A7ZsLoJwrlRC3aGgXYSni#Q=apXllWLU1L})^Sk<@zzL#^mn-AIrFW=EQ>mVbsBbGfW6P$*p~S5y6{S^AJ-xQ@d;d{4BEq|oBEqUiFIjQ~IhA%8i^)0Ma=JX9`-<2kFY_VzxtA$&?{U9*@SpjxeK4BiPc&7kv;b%d6G$Eioq+sW!&iI%#2-Mbf|N2I<2w|9=SPsFlh<i-cVig31w1Xu4(Wgv81ZLj7j!{F6a@KiCbVZNxKdzr@iteGacr-nY>2*=GDUb+c{!Hx2-+K!%)2csV$j)T;|A<fn(uQoklirYXVidXH7%M1^$k@>lqK$1bZW1%d8M<e7l-}CN;mV#m}c6-f(<s{-D}Mz%LcPCiUfOK`pLe3Ds%ohKu@|t491Y5TSJ+rtRdEO5FWq0mkHG+krM|Efi9<c(N<j`35k}~k4_qAqcr-(kY&kP7IAb1GIS){|9p1}Tg7sq_wa@g&7J7vE+~vq`Qnx{?}!yd$?_6xnj(^v#-XH~qHqMImu7ZBoFg~#0et!InD0aMY09Ek|GIMHo>>8Tu<X4mR-Q%ryEIqGW|h|Hpc(oOvH99gcSk_Ez-zia!4M#S9O~+CQ<<jM@jxLoG(em3x2z#V@SFEzda8~Yap1P{cEIzvVypcf@YN;b3VnYx%nOCnkYQNyE?3HgbVWecHcQ`Oin2W;zF=nHZHuyIbo25K_jRwp32)%VPV#ut7@9&&V^mN_dz+dl&%CyZpV;ep4Ub?P1Gm7U@w`tHdS+E-d$rimx<b9W4)KoA8a+c$+^aE^;jT08rKc~BS0BBLYGX8*P+tLY6m-=eEC{q2b{_9lP&g<(G(X-}O3mCNpiH5G-oWdZ9_EVZ#zxv{#5hwamyx8NZDlBr$~TF5a>#k{vD_E*8g5m)G7R!$$lQ2?O{w-KyPm}w3EMFmHBvWregBspkV##+c}vcG)_8HGRq?K|kZshHzPt(~m)F<A^t6ZNFETH6u;SejwYOns%k58h)W6JM23gfKt#F(T+^YY;dci~geZ0dL5ZzRp0Shaq5HR5qdRd^dpu4X;ID5~)V@?Y{tNX|&rv*{n;QbbzZBW%$bKCx?4sf`KZuM##+VP;*tx<PHRm0HmcVZar$e-e;wSV7~$CJbKOb*9yW$e+l4E7&xT0}p#_&mO0VQr`*e72b;L9fbe)aO2K%aL&fclzTeT;^0~a&H5aZHbcRPl=mPQii3>P1Rue#XgP9ViOL&i$qq~Q!7BhRjW-PlqGsyf-OSEafbUybv3@pGFkC5<MQ2{#)-(Szox~~>qcJCjhpo{Q=1THNXwQfY{ld{qh9KDg&VP70M}y&3t8@sS12_AR1X+oQRuF@C=)Msf&Q*=U49`_{%OmGc$63JWri1+wW*b~dv6pd+Fw}(=nTV+Yka0df#7@CZFE}D?X3FoYSFFxR9aFU0}C1GtDi?~RTS;9soP?oajmkHSc|1n(0T;+0a#y=Bxu;0x?;WVl_YS=^bln!$pJK2`z0MPWApdsF)(t<7`Q$VoWHzWv2E(RvFR+_l^X&3-!c`{nC%iuzQRt$$@zd#3XrH=-jJSJ1th)vFvAoDc?Dn<fzL0c&>ZAppV7`v*GgSm7Z}m0N;Y?^(aDpFYDszMA=Ust*iSM~Xv5&bW(Fpy?5kS(ekR1)O)jQ%HWS7Fm9JT$Uj=X=0IY>bE%JtZQ6w~*bVbhB;}Hn3JB|}Fa1LURbZaG~o9K4}!JhZa70dcUQi2^{xPmnmf$-rEJl5572M9oTV@w5rfVj}F>NbVb9%p4XfLOpsTGdvEk*mgfd5O)VD;QQTZ%e3KQ*3RuqPD2I<t@}?oyboi^@1dAo^4!_kxe7!#d-$7ZLXhNjIZy@rOjL>6_L;`0P7GzQm(NJXy`@68h{8{L<!wTq0({0S$*_Nipw;Fv=Bb+x$cH)n82$Yplzt?!Gc|p;0GoRRlB$}Ic<ys7vCbGvw7n1VmVKosxlEcMO59;DV`VFr^eEPz4G?KPFo?pM?1^rYeOH09g(>hQGZPzQOeviVM=nSdTsm5=aDlQ=I=!PN7MuN<Tr`dpc#Irq=YnRE71AUN9>^)R~-S-hUAD@uE#>0e~2+8HaNekYwo<lGL|6+SQbP|tDFlD7WTvv*qZR#KmFRe?c(A6ma{t$$%vtTF_V6eu+YXrZKq;P5@2rGiIahs46s+?ARQnHa^YRD*Df4De$0axhEl9_VL&NkB_rs(H}MOUQpTrzHhADbr&<T353ue2>_u6YNhhVq=L1O9Dz44MsH)fddbn|kI|&AiXt@=*C0iOwJhOOhrAhGIzbZdZnzbmZtJq2Fng6W8&F2GNrCVkno%klN-TCo)-*^3^kt2O}mf2}_j9_H7yUbXi3~XAQ$)G%Oy(CO!|NJkv^2suX?aE#o@ZYn(>Cfj7WMP>pWH_ttT^25YUsZ_(Ki>l&#ibRigiNX<@32U@G?FQB6WubcDQcK1f<;MxB6veWMb{iAlu0?et<(<}0gB+{DA{4#XXM~xh6|LQ^<arfTtQM~KPxGS;n%c_=)$d?TCX9RH-(`-g8HgF|NDlp{WD54SE3b{pw$AVcm20W>`f}Z#8LEE?6@W?dMC(<Wk^ZAw-~$F;-?h`V}}?xg{wkSaOQy_fN?Tvo%xP)cv!F{%pa9|M$fixdQi&i!GkaKk79d@Uw4N~j>Fw4$hU3mHW`{J_IYz1r~iUlz02)8SO)J7qP;>3uyS02GUSeC!FOZasq_Pt`C1K}-$uRpdm3xsdYL_1RIWPcAFpMI&m+V=sTWY6^mOt#A8G23idO_3{&HT^ym(*pICqHxGW6FBy!ld|vqa_4UmSP_&rdb3xA1n2UY#<7&*uHv9RFem)0EsD$eVYZX80Vf#NAazfa;vT5=@2om_73m(B8P<7at;ABDgZ~z7vl!diAc9L5}8;#~r2~a+UA7x}am7GT=MU+d5mOvw}qT*6bU-t4tLk2~G}EM@QF*$W#jiXLGk7#M~W|eJ?fFtgABZe)9aI_YRk{1ERU!xz9BuC-g@*e^8pQx6tlZP&$N}KDFqLZ92g?<h2McGuH~m4yRZC2HLl|VYuQIxcoZb3ymp%q<epMQVj0!@>og0Pgc*|2*>6M;C;JUUk#Vn&&kQKwHJ7}nYCD=>lJ6;#87aFb9V}2G04S{0EymUc^<l$do^=$wI$G=#|Saz_H9)*csBE0_=pN)V5C@eJxrAKIEzWK-9OQnOe(wti9yak?t3^akUopQS**x)8+Yi_CM-EFor=RX@eTOQQyXbmN-6iiC3Cw8bV)|u;>>O8GvOurA)#g_P5ct+cMPuWVy#Ir`?YqLe8>u)BDZ<x+m@*YS$hSHdx4r9TH$xBq*yS<T{B+NV0BLmrD3f4qiTr<Hi*uheg_+LYcR@UsW(bTmafeS8^niu!RkiLeVd?)Qylg~pnjQgJ&@9(GO)DNYl2*BErHpNOmPImjggG9MNFOI8oRqZ-_l#a9qO);c1seJBj|C8F=t{&@!nXJjm`NO_OUw&v|G^1o~#1Yloh8D0$P4>A>5YX0%x^f5DR~tQIB)oROnkVLCgTYuB6Qx<pjDyo~?I*xWaNaq_J+{=AC<2B~d13a`cJQiNAi%*3!ex+J_{q|1wt6XF|Gsbd;inN9odF6O){Hzr;vgFVa8~Hx43W&#hfb=Tt>k4%;xN$~xvm1J(jqEGo(mEq}&n3OyEQV0Uc;QCg54$GFB;K}4cF{)t_9%?fjo17v{!x={!T44@_HY0Jn>&JF;a6NvzZ0FVG-a#vSp5f5oy&b~}TUv<8)W4AXr<V_!;-mSKq)b^m{(t<0T^fGnD;<mj49YlA0A7+lu=)02VAbD)2x|Aoc9OjpWya#&`H9R$h_=eGVSm9k3(NH%No+N*SJNB^Bqaqgb95U9SQjH15pTka=v?XuLfJ$4Pp}b~ta$#w1SHwz6Y_l%`?<y*&WqEJoy?2)F2)opp{_2@Umbh>)swM@wpT!kn<=(w4$os~`%_58Zl}c4<m{;oBBC$K67D7A;`<Bwp-p&P0+he1-F->Vpg5%sc@9mwpc0<hdHEqv*e_!$4Mn^-c`1<`L_<;qqsX`$=jL$zlj%u$zq2Y0spTw+L`w5M;5c)#9RI6CXY6#Q}nqo}wY5s}Lq~cD*45i5(h7!2_gLN>W*oRDr1iAAekez=B^bmE>*~AQEVy0aYFwR;HbqoWNL6}$wE)K#D?9Ut9gPA&z3;;i}hqxDqDWb02ON{77Vez@HjI6sWP#Ryn`A!=QI)V#RhFgwT!l9WO)3eL}Hraz7TnGOWEYjVsWFfPoWZ<T-I<cAvaad*~LWb@oAZ4VjmbkD%T!sBGOEiMdbl!qoVyCy3K-tYl2rB{o7oPA(NDxh8mjySa=(^7lPT~6s88}oL>^eGt1W$zn+EwzHOhSfRj8<#kFAqU%k&)7>14IkBt$~6*H3RX?9>~Ncq8s6a>Mcmx5TxbD7&d9dE3aaoy=laPg@%W`sDo;1od<)`2w;d|IFkfPirS<D!yrRq?2wW~W=Ld2<ieydi~&>^P?H%H>yAP~pB+fff;bK>k~Zhq>@{PS$rw!{TUMFwbu4=<d?k3i1y)x>(rOXUU4qs~kY&$2?L}&g$#vKk!@Mh+TesMsRb^vYqM!Gypa~zHiYz|Zl45-<?n7F5BE!0pe--4pI=O^hYHW@Dz9Ayg2b_26s$o^w_$+MuX0+u&0Ric~?`Q<^^yLooAqujb!$BBOKL?GOdOj?*Qe=_O{AV8gO|I<st7@DMNuf{XXMK2Uz_ouql0_c+B=b-dz82s6d1SA>kXz#y@Xr+3r%T+(kSq&3zYmaTt(-{aUcEI>q%8X98v3whqDo-!zozi*K+bI7XW=LjbB<HurGS-xkl!)D6@`VMq^vL3@YpX+Z=VK^XZ$u^zSv_XFLCReeF}^5$z7TodEx7O0BhW`l4>2lu^;9rCN;w{3Re4=bVaGcaXfjhyS35WsFNdb*aZEOlBb%Jd-xFOk9n&%>+0r^8nPvU@a>t6HYzQywrj1u<qKiu4cnI-RHa+kUBVkS?J_Wy^2bi*aJY&H1^mZ4I;I7fZNR<D3$EnjM`u(2C$Vh6&=a>K?BbN<vw>vz{!h25hdg}c^Ffw+d2?NWgtH-)FaB0$^bv@xB75NS9p8VCu8S7Q23hW*Ad7-TB8^sI>NN$2<v}J;3`w(<A&fmZgcZC#;CaUUV*{fw@<jje=0g!1L5r}lQG8|5s4^xEn0T+wGBL2ZH3B%Gvm^Qd91^@3i}(FQhuNWD2xCUWrvW9Es}vE`I2HzGvlcaJ6Alh_uVrm<OQ?z^^Hx7VwE-pKRtMj1mB^*LB&E$SaZ?~Bf$hIfHzJNwvHQ^Wq(mIl!_D`?MiJ=Ir3^l4570?$q=Uabb^?>jvLDv8BFccTPai6y-%*Y;V=HClR1%J;GW$s-pTA6!$TOe~ga=3q1%3X4*eI1-_=w?Ai5`h*cxbl&#8fD3fJ@#0yvMpDkYb1d?$CUo@$kq?TntVuo6rBG8s!6TjFC|@bQz4)Ki>`rVxfS9?oEfHTQF3$Vfg0=>uQO1Iqy_rkdbEHq#CHlc7%?CPZB(20b2@r8^Ld*mOc6{52P$Y)S!5s*Y!W<)~|(ZKwb=P%ihMTBxKgV9kM$gm7qT4O#-<fOYT|7aF-OgX9C)+z{d~tR}u&vhDw3Y@^YUrKX&RO-gcb8^};h)e3+ibgr-G@H6DK&a@5CURH9#PE4rOui6fQrFch}KScdnYwXkJrYCRcR9^z??NVxu*c+upQc~<cV4qiF!Iu2~H`Wb_-N6^q=At4})`e9rA-T~9Aw+CBdNZr0yh2BA!;bolmH-)>VSI8}7lgQSuQ67%}|124MWO4GTpnZ5@Xjdp$+G}tEQW{*Cu!mYy*@1)cKM-?7$dd3Oge`G`xTFAoO`xOwNzEK`1+ns_hy}J44h9Bi-dVofl!yIxJFlUIDlq(YZkOkf5Q7%|VRBrw!>pXKVXD_yK-=t2_M!1?6dY=PxS|Qea=;)DV^P`{hQZO{7Xw7!N4`abf4?F+UngP&35dw&VD}K6d@o=j`?veRe{6vIPhS20r~1<VpA|C`D5W%mPHF!IrJII=tAosV=fMk!1uz@FO8P%!-QX3k$sdRZ{m(POZO~)j6na%9(d$LSiX`JKKVYI)MFtX8tJO@s-#o+k4GV+4Z{HK@+xZL5x5*Szi1!&`ADK`b)X^w6DDtziK}|HIrRh^y!TlU=*4q%?di9gK9{$&UJ^5T#pv--Rk?jM(0<~{1)pWA=Ru4s6gc|%2%zKe8OPax&3h(qg*?9L=;E+?zMAfzKDwoz-H0oI^n^Rf0Etk;@PUT4724xcNmd6ci@`JV_t(iAlJ97>-5nQ@8Pe>mwy^^2MSOAKqBz1>e+_p?Vm~A|ok^S~AR<m$2)WprObr-SsD|045l~)PUBIdZ<5|pSWJj2;3-9Z%vm$KZ4-cF(&D|-pLKzvM%{jSK$^})WH<Nw~(HbdB65|>>r*;`5C#YqeSUok07X)g|ly6UFz7A6lKZ!Z*JH`t4F)-@*EAfRG$zmM=V;-`E~A2)-Iu6iy{_?6(Gg2l+?{F&Yth>F7m)9~mVy9k!U!#@)z=<X0H3*r|BPSx#jtS$h)_#oCrgq+dtE$9Jp-w%{@mISz=Vsh9_$cD87NN#cW%m{ZMK>T`z>M0ESbw2z&E*UuYN-ifHZ6x^eaO^IERhvzrR1uARW8uur5-CCqMqk7yYPGkxppoK`6y|~T4w{A<efG)nzLoFf7LYm)p!j7A%kfCEJ3$ok4={Lv>!Q#7SW=jRd;&CSO7!!Icek5NUo=og5<@_Ov|I}j!5NdI>^`NVy4Pahi?z(y(S*o!^+7QS<3%uxu70q6SecIEmPLQZ9RGMc$MQbv#YkDD=wpUmh#AdKDy>AUi@Qt+$)J>Ci`QOl!y>ut3lQ)r!Ny*UPAO-`3p%Klg~+rTdZ#nr1l>B>^K1bxE&3q#jfOhE9<`+RES3cC%Q(~yAOWy|@cSIN$i-9Gs+HG0*??Th6WROL(GQ{HNprCYv2C#Fx}&nB7PU6>Y;%kXxdO|d{vVD6^fdeP5ktdy<I6(KsIuoeO4+tN>a|x;0%Z%jZkgZhC@xK!xAxc7Dtn(Aw5qnLsJi9aD>-4|ah;2{=J;?_4)NiLVK9Jk4z`hEiYL(ss&4IAP<L<n;xe3+thH3_rt^NS(YN*Wqj4G-)-?K>75#e2S!dlm7OBe`CCo-9FSoG^uBL0m4}nced}r}^_h&&Mp%XVvL9IeF7dY{E=f)9~yD8<nW&xn!q)Mv+*$C}SC?l&*9xGd<*cp-j-)%<(!i*570?XCVnaV3DYPnN?=1ehk1em=3g3P^*y%JxA8n}OEg@ivy7bA5o3^ttlNXN%0u7U==3t8BZK5X;fJJxPGp0bS2$qQt=)#>SNpDMNBHY2rR(kv_++g2!#E!LFvo}0WNDV{NG+{GQ=#n<giJJ(qyn+-3k{Ns|42@&gYtfo^gEvPk_lTJdg*wa9RGWIFHpXFG1dl`>%`YK<bE>-%epebQy;Xa8Qw^eGhu~>;ZKz1w&f1G?ptLo&cG`_JtaWX@v${c!a`JPAccBWTl*6pK64d$uS`<D!c6kmuLT-Xnh;>M@vz4_*JL8}JOzV$7#TlKiwAmrxD-rw3i{D}va<$w$lcE?;=XI{nTVbc$9_~He~?b2shhxX-MJ_xq;MU`-yMgqS-i`9GqqFIl>>ak?x<EO-l`V*>AM_XciYIwA6>RcNsns6DE3Yz-NSkC0TUATQ^O83%Kn-&qfl93gbb!@>QZS<ks9@Jg>fcST3d+d0GWZGco4;a;BMbLZBuwl41yys$kpi6xKsOY_3%nlgov38-;EU%>-O0Kmv0>f=7#?K7M5#wL7KDuLwk$EJ33?XA)6?6zNeDPqmi0IBM4ik#2<5Z#Goa`Ta>!e0s2AV_DA@eqUe*2spn-E+*zEYG1lo*^s+kR4C0rIC9Qte1%sh3cF>2d%nZMni*uj?$D6Ezq|-m%cgL9l6!TVf9|MAOoAtk2xF8dEnE*Jm3bfgmX;d%pVY<+(^*8ziG2IUstO4-L@gk%Lx}-!CeWWB>{O%cogH1wNE$4wOh}s7mony1{2(B<^p$Oo;r7>kLGtd(lNtXB;KclZt8Ii?-*B3?XNEie)|B%no7oT#-f(%EcWa`FzdR?d1}De?DRNb+WAVj}0ljBz!R2vBR5Mbm#qGu$;#3a+SN+6N^lsAFioHuRO7w3kx=~xak^Od)b%q6p+!OZOt5Dy%eiLYjX9Q7?_Tt=dZKq)W{IE-=gL6N$UFG*bbMQU*%9DVk+=lHwKm95^Nbs>j(f@+fakOodpN6c9gym88b&DxN1dbb+k_ji{BtJsVhjN87YVXT{L>~L&;_Tr<4}syk{RMH*6?5+i`3mT{rU;2@gN67l$H#r>ki)E43rRU3Ejk1?Pwaz~2yd-u=5a!HPQD9s(c=z?-`FfZY}d_W>C{@ibs}mD3$ULyN9^5a1FS1ftolbPauPwMu?V16XM$Z+pPP)ab0p&LtuEsW!3Zau!mq&~sPz2yEFn3&I>rg$ywt$YJx}AWIMPQd$h<|5a_xN+Nk8+K_<*;`GeuDimtVY4O@Isb|p@wrg-NZAH+NT@3=4^`3z)AsC&@4iSYkZA_m}B|OWvWDc12{2Ce9;^ALL(8?a}%~BAuEf$^CC)d3ZHHHf#sE*TPMeuOksLm+BMW%Sb)0;~pX%2`tx38MIPGYk1`zPB-tmZi?v5spjd$M+Ec`?-OB0}4Aj$Ski3Cz(ob82=cjE24IZWG2>+Sn`xX=!|<2!<=xk?YAdq(S<8*U$XH+p<vr6w1B$2n%{QEs$A(k*=s0RJI%(FV6%<FRP{q#A;^KsKq=a!gUrd`>p`BjhdrCcT45=bDx1*e^}6P5yVj7y&=f}WsMV^H!6S<CwW|bRZRm)6&*xQ$Spq4ewjk=?+~@MIO1Ogf^Jg;;%c%f)Ra!(>cwQ|x7${X20LV7ZSSC!Ju*rbx<B8+8sMooh|wmIb%so7#7h8I^j}~AUjSVIj*7#J`ZC(S;UyOWz|tQU;cn<eObqikNNCx~g6hK)3lan9{2)g}-6Ck1S=jc_+R+B%1L#De!LdW5!6CvZYzg^92qA;#2J*n27#u!hq9I^BXva=pJWRv*iHaWr;)xK%urU+a@YAS>N5(D$;!s8`XobK{a*7_T5l-TV4WSDT#AKLax;Um1!Q~bt(EVCuXbHTCt%ztKQ$^t;n--S2AQ2-5F)@dbg>;Vg6GMuJA$#@d7(Ci>0(LM_S!fBaF*=(s#88z7F33K6ui(aA`IZP&W3$bp_wZ9)EaDUH7p9V7?E|B3v<w|@Fid0!A0aCG78t+77VD=Ph1iJQ@0WCo2${_iVG#mK2)QrQ&@j$nLIgtsi-`trbMSJ;=jW}!1&8sA`9hOTm=mNC^Asi-w=oT$4+vKxYzG@0S_32g%wrM44x?ubK~ujIK4B8B_8{_L3rE->p$*6Lc}&7~U=Y6?5x9#lLy&h{h;^)Y0fXMC5*#US0wDqf#YmLql3Y@2Qn+Xmj5Kj(OpKCrAV9fvM3<PS4)=mOW)B<jmw>u-=>nXnNV`6>gP*(Dy00tLlXfL%-hlC(k$Iley46~sEd)fUIZMx(4FqFUD!_{0&0riLS<)?4shv;)By)CPD(m28ElD#Ma&M8mFVY5`OaDa4C8~c-6sPO){-fyQJdj~l9RRCctKS)JW)E}^>bk+Lb5)i%7DdUeg~4M9Zw#>a!b#*oxbR%GQ)B1^HFo<rpEBwzZn)xa-O{{LDBu_9n?cq3w>{k^(^nutfsF;?9>ulP5<t}kYL)X)ts>8yl2=pRJecm9Rv~48J;}9;IEUJzVhJz%zR)0sKyJb9w5iV=5VdcdY&(ku0|zU7*@;0x8CI71Aqggp6*Y{FQ*&Jmap(aVaoO;BSn$}#s$6KdfYf@KOO$l-74HUaE*3q&qyZF1|EJ^1i1n=z>6qFoNAn3noyrP!67AuAPb<+@yrBlqow==FNyzrc*`0>2B}@8mT(-;aQ9FNS6_j(rD+PgM-PCsGFFH)2bc=}0tX7BzgC5^s^AgBO<4D9d-&>$ui?I(Kb}m&4@qee%V@S=P(ji+?F(bWBY0NSF@v6!N^x_&a_!F)h(YZ@M7bIbPO%K2)a(Z1lH<2Mo&3B^f0A^xX`8dCZZRpg;mv|_JoIw`FI%NEi2O5OYrHzeEbuwba<Yl#P*M}18ue^8qqy&_ynS=O`7Pncb$Yrg(pDZLV8<}vtI;s#PPEG(L3j5KZ@#u#2wq0IP*lQ1MY%xA}RfPAy{xC*~9W&zur=IL~C=WUC34A)wf1x;19DL1g<$dWn<Y-rLF9@+{Ne(v$q*vOcNqGzC(IED)^~iFYQe&;*HxpdqNpV3qx4apHFgcek=E6Zu#72rhREV3bx{N@WP&(&)%l61FqRrZhSi7QC)Mpfd124x_+mM@lFPs4EqEJs*;H{+WM*nlj#YHA4fWH_>kN_QfDA8)myO%GksL(SPV*c|*qy>WSm6+#94dZs>(#$TgKC=kU@DmH?L<7K*04i%4AHT0#F)L>}>noQaGY0SV-UCW=W#OX}3Kc@{Dnpq@7L)N#I7?=H^SMJ|7!QZ;7n}6`iOs5kDIC@<0N$X6Jvcdj8;4i7A~m~<(w_rZxYCU~1^n-bh1d<eeBDh%2S?|VnTLNcW7wEDhU_J>8Z=XDU3QNdK2+%^AWgt{dQ~|3j=ZH|6$ap28+fmIK5T|7u)tFG8d_^Qaueip7O`;89O2Dj4)<E;zy@TuxqWu*c+q3U@eDHAkfq1rFjNz{!0-M9V=LaGbY86tTkQlUTY*$Apuilg(Y(@TKt{;+&;3+aTruQad*vAr5T#){CK=C+G>!QMK5Of9;3G-N!8AvIT;$i+T*wKt)iki*D?$4*`^<D-rbEg(1Fqcyzp_j;p)A3?QY&??I->}3yYts|8kY4IqwDX5o$HA0#^CTWA8-Cc0Q^Px1yB3D0;ZNL)?O@el4Od5PAV3dDyy3-8*5h*dF~GzNHwsEiek@HM<W81|LYrDGU}xyKnN~mBcqnk6Ida+SA#nWcoT7Wo3ekf#1}NaNuvNhECw_PfpD$hGp{U6IqQQdc2a8wVl<p-Qy0`G>r^&ht69@(VMLyn%^N(Z+nG2h4umZ?q=0dIF@qS`uJNF3VzOm;XGZ<YCk-n|Rof;=&ydeT%=!)_(FtmiG>&W!9^xHEX!#48g9o~v%n%FthC+&gt87BX0?aONF2ugy>{g$!H>~c<p(KCSy(M3SGAN+92bNE_vO+{n#MyZb`#-eBDOA4(uKu16>+Mpuzd(fAPf@m%JM^>wLUEM;)xxkRxS)sWJOu)Fiy6bO>eTow_c8!@Wz^Xs59LB#O2UCeTZ<J@*3ArORmN|jipGvBQ3Q?$hBy@_PB*mf?WEcGQi~?QEGNw+ntHt&1=czQ5QPb>TOOEf*uYivnq%p!L+#80=x+#Uohq{|PTslluw)zk59xP=(X<c_2;uJ2lVJx=q)u+J(Vo^9^cmxE_NhmzlMjfs+bZGwL)u&e2YO^|J@DgTCj>_0^0~_6qF*xZOf*A1&#$!<3qrye=GguN4<*sv`wJU5zJ@+rU}%u81p8ZdO9lN{E^nJC_F>?uIFv$^xDEf4p=qOf&HU!31^lc#$v4Qca9Paak{)eB{Gtw;z>Im>I+6jvF*Zm_8alm%1qS#8vEvwzL&wc<+-b6u2#Sg?60@}y-HEEFQG`Qf7$@9!Sf|bC$uzcG{r+S8TYisRJ=Q7>aB-9z+IvSlF%;I-B8zPxgtK!=w>h{1Lf<Thi!->KNfaMoEV=`0ih)+aq$gSukKM~KH7hR`zax=$lTj9>!kwJCc`5;73EGS|y_~M3IJ^HVoy1yar1ewJF|Ig3qm72T)NS?Jp~E2J+s(<LP+xIxA~XavS_VF-h&E1JwQvP$1^nb?T*<BypXYvZ@R|IXv<dY$%=TkoukkB5Lq0+(%qxroL!Vs*q#xb9QN7H}*R+f}{xkA!&i;F_f=H8#c!Q5_vD`OpSl4#LQK)Wx+pQvM+{?ZIV@pXls?+LLb#pNM0Xq&f@JWp&zB7PC3_JyUEs|%SNUe?-UjpFGPtm7z^Hlz@v6zTdC;+DAM-RXia{um#Y*`VxdE<Wo0zv>q06_p90Vek_dM04g@aBby>+G?NTn!_9N9?F6IY0qGiZ!E<aa|?k!QsBB?>Ub0j0jECF+;c@rw}=1mw5E_^6^>j0SbUs0Ab34VQJ_9o)W!Vct+ocXxVOhp`D8WOBD{Ih;d=)Ycv^7#Zc3;Q8$q(pmIPkFNk2ok%L1Q$ajZ{8j6BNFba)v+@?K@TyqQBro}x8_lB7Tv8AWv4r}mmL?)ExAwCEHR^#w3G!)cCS3HNXhH8{&>TWTKYJqdHaK5Qqz%&no__Ps`lMrjr@AjzMz_?hR>He8H3eV+1)D)7DRv*^V67j1G+++Jx!TTc|z6iW#a|l$H<RQ#NbI27c-IS6Lf$yxrF~&0np^Sh)qZov&YSRHl+A0B8wF;*{>h`9q^8IT~NqE@D7P)mZOCs@j5Q`cj)jS2{61(dUg4iEeZv9F<JV0no?1tV2f%HJKMn=yV@H)q_1N6#D#18{6r-(;S-u-D;aRf{7xB8}7Aay7pX*dRw@Ga%fD=T+NV26fN`xz;;VM;ZmW4!0!*u%enn36O~%i6xkL`A29vE-<Te4D^7v)N;AgW0jLl+d1W%?O;J4<pZr_-ra(*i>qLULLyzrA;3IYuql$j(CEhS;fTSN8U|)HMMxc@OH|?Xnsf0L~K(ZXS~=?Zkl?jiM>|E_j~B!4nA&HSipX|hL<8vr8BXPM@gDL|2SVY^})_};@VH@rEDk(zRW-D(|)*>v6l@u2{*J<bP?WwMgFxT-bsxnlCJv{^B;tFT|6;k--d?p4+KY6^)8Uc<nS=S1G;hu|7!nNq$cL^@nqJLf^)>>Jjwi)zqdxRC+L)#!zS!>m3nq@1He<6=qqY05>Xq^rn4rjO0VC~&AAPXM^zWU^NKjJL9pIuS5P15&&_RFQ_4|IS&a|nPW5SmxsUn2*$j=PJI61Q#5|H%;8b4M>8#l!Km-B-3xgfIC=3h(TloO=AbR3s3GBEj9x>$zf^=%9qSz(IoA2qzaLnF>8x<uCHcB}b!=ZhH{+yV#5|e)?GnTqb+_3sj_M>wjy7mDXQj#a7Js~ks(5rvYCthT-<mHY@%u9|}U`3k)iuM9veh=$%@lmE_VR2CFnwo4JOnOhpO4pMBysM>+R{vjzS!OC2)nnu?wa4oir6mU&2#+*^rXBq%F>C+^&Sad%CC-r5(Qh?Q5t<LOG>7_DmN>9xN5lOII2R4Co)I<&f9(mEe>p(d@W4p-k6*u5(}GvGRCAj-0m8)J1(O@qh_0NT@LE4fU;^WfLlk!^Ud0GAVF;~JD9e*%NX-Bvvd{>o7$+f-o_!!=bP6OxLsRz19J_|(qj&M2^^|W5X$fij*DSGnP-ibvC*nZ`OuwELfG*G*-nzU+O|DvxH5p&x*}snq^J36){we#0**9VzmlBAO{ck{|u@Mplf@*3omBSK&L%Y^)w=}>rA|*k;)$d}#s-UZ%IFMHLi~HJPegP6ch<Xs|lE)(=|7^~%j{pH}LU7njG2r}pXwZ4;^ap6L9ABdR;o_;yAt|HJiKz9+qXO?pt2Ay#AmmB%vXJ&nF}kFgUUoppzu+q7$Tg0~GX{}~AF!Kr1A_C0hlTtdZoab#4nM$~5#K%tr+}qBY~vr)w?Tkioy+cgLGBPhj4%ME(n2UObsNIef1TWrVi^&~PK=4Lol%mst)C(EDm97h&4inTqCse2kby8b05t$O09U2CC@vjw&P7=41^buRU)OZ-;t^?04qhV9`Q}K}NW;NEPji9)zs_ou^HF}7au^R<GMJ>SWB0>`BN9<e9{<+;>nG1M0TvZ#suVEP0p>N?JwDDU?pU2ea`WFf|K{U;i}TfVw)5Ccz965tBV_{9`vo(ZK&8=n84NwsQvvMht61~r`!CuOK&5{ARDsK3z!Yn9oiq89)1b*piH<nTzXNIL6R3++XEWy?XVuBg)6~d-9}Qz?O^lp#nM#i5z+cnqDU$!eMu`6nq>@5?lX1{%tB^XfT!HYYp*EW=Ye5JBVJOTYgAgIaNqXYgXvjp;Fhe9GDNK#RFb8u4w0T~JllhusU_t7KVIc}MH-|4oBt5Voqjyh`yk4;u4Fpwh5%F3&snuH0bf^M7Xcr{04t|fucEsR6o>?rW_RPD?IOMsE0`{r;iykpdwCHD7^qRqmcjRQL3FT<9RD<|*g0IWasZW~Ej!;$zD}wW&Ivt3RMl&x(i+X`=5N`3#io_GswW1ad>#6=?a$k!2J5b(n!c{!GM-?)ST~cWbP%tDrWBe3?TpYFp4*~+uqTF?KVIv6<A!L8*RaDkYtRt5c5PqQX092wbWW_yjS_AZhv(w<DgtYxL$w*QT!_0i^$4t}b2r{T`B{C_=slyNJ0|W1ERImqM84>~ND1Gtd$lsi^?Iv`QEny&7IFm|pEw;E}RLvqN*TUqH;SfD6Ev+U?X<e6d@}l&%W#TfC!onca<02$Z>PjMG^6=XX4$?*MU2H`?;EQDri4L7|v4NPhtmNSuQx-qVOi>NuBAadk7w|DsO8e8r>!`=a;rbG91Ib_r?H_;4T3-m5=0elAyubus2to4s;>N@`Y%|lJXygbpYLSxlC)>v8R*>$=Ff&|uo;{IGmYbS3Mc&OhRn7Is07Q{t*`FSNeV&mp^@gOw6yU?)!rCg(z^lWMJIZNeo(fD!L-T?yo4u3TS-&gZsHGh{PQD<>d`8G1HHboX;qMe83h}yOR8R_pH3*aMW#ve(j!D|cW8X~H_wBKvZ+;Y3kd@F)7ar}yYaLH}wDlMh7^<6!Q`nxy$jLm2pu*o%`IO`cA6+pkv!V*G8CO{c;dq09k5#3;s$&aEltI^V<>UKBH2|ibrRDo`L0k_aWuv@?+YtN?Vo?BeXz0N^HI+F>4lIyr_I!$msNWuSTwsoqTh>!z;}ok{ali{g(3nnEEj=7=CSmyVCKjf*T6?pc&r9LZ{RVrS!(k|BS<G+|z^%AN#T8dNGo;zT2tc$6IA;#O<7wnfl`bV$v{dR-2;2L|K9iQVa|7ipaOf1fOv;ak18`j0FghU?P^#HmA*mnGXgqv540bRtY60bHZsTS8Z1Tj&V4T2CO9ALbXy}ORJaA!VDUUw<f0I~4Aet61LkIYQO9B~043G!Is$`mqi~B$-@ph}w*8nT#lK>EtkQxMCekqo%AGqZ6Hb$zw{lFbw#R#bXDv!GsGhHE4PEr7`3uP<3H{+~2oFp2oOk=4*_$)Bq!AF0dsAAKjK_MPsP!2%z4~e5RMW@Rr4=;+ZZdANLC(00uGH<L%7@{uFvk24>%};|V;Ak32Bgc512Hk`i$ho0e@6Qx#@2`xqi#c`TVoF8SY?hHfZnS((OOShho~C1A_jmQGK&)a5<E?_CgkFQt9Y5^GS`B3JP7ZE1Kwx!k9WalJn7ftmRCB;r=Ao2#fZdfl#gB|f%8ldA)|h(@H`A7sG1{Dw7CGS_3r@eWZ%FYgh)I6JEC%?0DBw*Af?w=gX!$h0E(%2u)YIVD*AM`$Jw2nc7i`6Ova^#jmdfiw%2g2JQ{f;!VPUY|d72Wsz7g}>!IXAzAnm@bV~A+!M2YG##|n6SECNY8Oy9!`S)%*qov=qfxht%BD&Or(<GK&e7Pk^a<z~1l@_g9N!EX3f5wt3Ur~33?UA|@+jLiXB(C{TY0BeZb7ywwXVC@gUVh<Y`fo~lcj;5Oh@V`wun_!W-uFbTVo%6f^nX;Ewc5g0i$t@?t52XJe{f82B0z(2k0uSoa908KRgh-*PG8-SJ5oU-S(Ua0l#p9OAa{IzHY}xWuRfDsEhN!GPjG|jrJvv&-Lkw>G%HAes5d$&DG>8fk9ShSc7z_r3aSg{vJUMSHUiN$=BBSuk24;-n@hfjU!vA08`g)Y>98n?C8#fZ)Jmi!;49hSO!$de9=)UtG6P1~C#t8FdKXRlbB?=usfug@vbz+b|^^AGSnUga_giol9VNBtnP#}_R;2<JFA`vM7=}I8I{zPAQa1cRm0}F05IJj1F-~frdbYSTaI6MO<0E3B2r^bX*n$nCeeGKoQk<1ylWI7j$%;df26X+a=&o_Cm@*d}5k_qfU4#Xrrc_zfEBC=QkK%y-?Yagr-W63eXucf^bOIJR&_TTY<0tQ2NomK)QLV3C|F)hG{f(&>1U#YYf;%D<dz4xKZhX@Nq98aaccuoikK!7*^TMG;|UWy+9h(m*8fN1(lDODUL>ynk%K|<5$<&~z5;+$22ga-|7{I8Nyn5I^mRLXiKo(>6-1s+W3oODiUKSFdRIUPWFs1gQ^Xu4#8U_fMncWmUJ)#L7+oO8}u-plD=yyKIqbsD1S8rLIyC)oNE)InMa$LOp42MG=mhWa?FGWvfTc|x+f>+F>ZpJZ#}K!t{3V#ft>;@=z01`4qgBFQ?`2DZUez<`K@ga!_gLn26pOei1$0~mlv)ml8E!GVCRa6YEkVhBhCzgD_~Db>gU4gS61N>TI@RDeu)Ot0k9j8xk2;IM!L2ZaB`lHZH#Q#dJ=R+1usfNvx*ji5Ri9w<Oa!0)Wc6L!7}Bpf;Ce*id5)F-a(35g3jTcdM%Jp)5W650#jZ=EXeRj)ib<Fi-3i7BKM*XS7+H>2z#_bM`G&X`|26qIJ;yQY1p>EAe2o=T<>^Jolhv~j86NR73jp_#bMeo;Q=3z-V@xb)0B6`1Pjr_SrQyHt`gzK^1PDr0_q@hVQb(G}DC0$5Z<<<etCmgE@ebmpUCn5>U?WAvG4Bi6F^5plx4>g>ZM5f{;?El_6~^lpL<H)+rXYHsuJ^7@;5v6>pXw7hYci4%9cOeR8<y4ewpa&AzD%ivHIx6+KQv8y;tvhmRsi68p>P%4gPN32>;=%eVQ_A<^Nx-G*!_t9PJ6wxv!G-1~Zh~XF(|JqI!E~$)eoYY?LjK=ftVp_dlnsGK~EApHy9#32^#BIG%mGe6jdh>-}oFb{<goQ_mg;!iGmq-}MG2$#8kw76=`aP+u?cqe7pc1ze`lJrpN?o`198LQ|u}QBpiWNs#9~PH8^WR;a3U;RS5yCvZr!!&a0SnfgE!nX&=q_j1(2bwTCqs-)Gq|^_G`@S|JBMooNrj15vyv1a&)cEH>bYw(9~G4;#yBwJSdyG^p2IjVKMnP@5tK!dLKyZWpVu!`%xGcuEQ!MxAW5U^jKj&Wi|4vAF#LMITzN*x4~zmcienbz7WsnFf-S*;W+Q<SI<B1M%fGG|FU#VT>w?L!DZ5;Dx$abuPZwz8beTA;s;bHzI`uXUYAgwc)!e(-Tc!9qE;){I+>-bN3{0fZ844r+?gWK|WdZP@$nbgUb+qS=tvxG6>blNLM^Sz|beC#`Z((4iVsWoM{CqmMlC_$1QUUv)yM7eCIV?ZAr~N+9y>y!kx#@NKUbh#sXU`ffZ=mCfv-o{l=_4DPi;XALp7fc_yQis)50_0c?CIKX<SbTp^k+@ITLeUfjRQsj0=lIInWOkqZO4Pf@xkHHIB96UI8ObM%l6Dh$KE3#jj_@=^?lgfGHhfl(7}fFr}tnx1CiV`QiyQ?kcb*g6eE`x`j#~jGeXx87M={gEI)wB?g>%B?ks!Vm0vM(kvW(@-r7nLvb>6m1II~GHMZPa@;X2I^*q}Gt;<odfpHO0Wh`fyKUr3dsje$~@&t2Dr@R@b#<PrF8Vyd5NQTYwI3ZJ^=?p%VOs%YOM)=_5XK^@68MfuddO>CCV&YUTY&27{@~=tzHMw9cqMt}4EYR{St*VoL^`G1`6ppCo2#y-%#}YP!bdWwI-(hpL5x*&;QiVApA~6jnYQ|th{w|jAOM#90RQd@R{2wz^;2V?9IWJjHEZ@4$#0{Ig>TGP7vFSRQ!{4NqY<v^9b9cr^@w3^##=;!M^OCU<UYs>IK`)alMeD45WSoj!s_5^V^P@PSiyj=Sd((BLt;$)So&Qvtd9spY9Bm|V$yD3k_$}wgbAF!Q)A(=&R-}&<3YR=>%oFWNOd>8XZZ&N5<Jl`YXNmn8CHpU0`_bZ-A{wO{Ck-k|7tQ#9UlbjdqN@Q-XKjf8x<<d5EEBmpp?1@CKaMRUnJ_RK)VZp<K^htIw8_zO+bg|1+1P+<e|LJ8bB>%0)6Eqr8l{ZtoVqo{Ho3ui5|?1EEd9nQfru?#u5eDQJQUTo(&**^&H05!Re06#8X6j&#wwhw0<j9r?pftov|BjKRh9)eo6W{@%F4*7G_KOT3QFTBO#}4rLWDryT)%JGqM~v&Cp6=``GN5;42WSb%P7dJ9OsG+IctCs0vjCCDvxkYLk|xi3`kDbbv-l7yotSsNggeM)_Y`R%nW9DggcOV6)@Z#Q+{k*^U%r3B;8M-oIoun(6ygP34fAh{_DD~>!Q4~es`KY5wHTBSVlREl3W)qXU)tf=1x%;E_cc=&(mbm+2vuEr>m-}B+$B0uPw@Dn<t?h#(}VjPoQi9t6EVB1>Kq!m9vdwo5=-cEu$a>v8tjfw<?!VZc(a=LOlxQocvT2s%jaSij%y|D-Cl+;?{hqA0A9c;X!M89#BF1D$OHm;?xA@40qce<y4d(9yo;uG+LS&cs$-F%QhTmK`b*tS>^#{t{>L=aHP#q)}<f^ZhXVxP;RG7<4u63)bgm8pPv=OmZ|t|O40SbZA$e$`%TU$r9|UD`aflC{@#=C;Eh~6mZA*ly@MFLhF$HwEl1Eb8Elj(^GI2t3(E!MA8);Q&S8_L|1P2y^2i?t+cjs&@1>oUKCREuD81-kU)nO7|60G)T-0jKlQgqLBVqX2J)N8+p%pb--=fjO$4>#2v8Ys)Yn{m^fC9rn04ySsN@X(XKu?n-*B-<}i&cwI<fPar%2HApMHm<W5D)+W00000OJ6DtXxv)@I=96;pNii&TG5XXv;+N(x5Gf9g9J&0qodDYD(Ds*B$C&kTE@4j5Fq@I$$tSBJ0rI!uE@RzQv-vJo1Y@m@Nf;o2R7~#JtqAngK&-T0V3%<ig{BtCVhxs(uc1}UtlI`0u|=<X@U@*HFUF4J*bVRw>{tp)0F%C$ecgDz}~U&#5fxQW16!tuL(~0goO*0l8*JYV=!Vb!@+a<_jD1rD;e1y2ui||_uZAW2d=6n*3-gd#^hdha&5u$uu_J;khgN-EEUKcpHY1Fp8^PZKx^&#bW_@g+q$76KrDjPxkw6X#_%(%i7)Fv3H-RVTq_|-+;e`q6h<;0DdYmh_*}tgQ%7E|YiUER{!cNR@@q~vP6gQivk(cWKm-e}*#=0vgoh9tli;q&*;Gn6bZ=Xr#;s*;R^C5t@oI_%P=&lvcE33X6>&C`4AykH0f26IwW-Wfxuqvn(lFx7et^+EjOm)jVaJvLXxY|Yp}1+SeV8GMOa0{YL}=kZKfH!x#mZ*;swioRb>BS#l|XrnJMwC;P7z~vJSPuUNQ=VvtS1*iQa#0YJi3T+Pzd3g;pa4TeUg<a_%ctpZ<TRJ7WfAyspHXQ=Gx~S;|eGtm!Z~9Z14R!ZN{s59gD6FQ;;*u3uH|fkeH8h7LOpzE!mZJ)Cok}SH!QADn;2+u_JJAn!p&lGh)WTvpTM<lZa%?*H3s><RBb1<O%a!k|Iw4Q;7QOVK&3(`<j&K08OHZeG;bH>Eqxr5hxKRV%a%Us3rL-e@*v<BNeV>ctk}SD*nO>0-aT|JScgBFwBkQuBX&oIEnsV5bsG^tctIITwCRV{-5OE&|A3%GBOPMNyg);@~-H+?BdC&p&2u%YZMySn=XuoP6coxJv`bOBzcONAM!yb24AU1u>FP$i484qI#3p7^+Bpu1CrBvfW56Im<(t1u7r_{VzoL>Z<gJpT^qF^bvhpYe1zwL6g}ttpKf}10vZRax6F*Uzn1e?Faxvx-ga`+T|d9<zJ@UTd-{x;o3~U@Z;*u{;R$}(svOHV5krf}u&OM|1t1u-1xaQM#l~HnumW>3%!@7OPu(T}Urj`r__Hx$5k9qeus!zj*?+8}HUl1aYvxuerC_yxzky}K%UvJoXlG7p@+Y#-RE9nX9w6hN_(@KC_$y6qke<<`&WXN$f^oIavfWQb2wj@!kS(H}QyKQbMjhVis0Mx+-T)@1oK?u1Y`E|YCC(IL%?k!RVhS%mH%%jmJYm3NkLPUk!XXKKr$%gp@0_ERDCEUQm}SJ<RP8D?Xs7tooDzE?p00I-JQ%!u9#9r*Owg{S&{HNqBy=|yOEqM!mp};Mgi1%I7u@x$Zjwu^rm-@XJES|hH5<9dAND$Q1@o&21+PA~Mh>m^zZz@k%m)ncHLRQ1Uq>dop<h1-_{t-KZ7hPUUZN_v_agkBV#PZ!?~VUQNwQo#F}`nQe-NQisFBNQMMIvDPYdkW!wMA{6!uU(g}gU1q@z&fu69TxP}-41m=WsAFfo2^x?>ixq~&<*mf=T80Lj*}x4=+R%~U0O=!0GnZpnlV8<6b6)PXKhx&68zthPXz^wR0(uCX6v1PAcHl%yDfnt)zTV##E69=%Y|`&EiD-$Hd)_lRZe<Zq1i&g)D9>u_@(aC`W%BSPYPsl_hK>>o(pUcbr=+XJrk+|TN@!avOn>PiAqnZJV{#zC-wT<7U+^S&PK*TI#^B?!X?dU`8slg2TG0EWl-KE(!3KhV1)XM&uV5Ch+21yYz98|;yZTU`nwYeiN?xW;G*6eWv?7eiCd#ouc)zcpmc>ZF8BsR(kGi(L;g+?yjULH^YYJZCO8Z)hMhJxs`K0J;8<K+h5Zh@KSUo|!{~sE}BWPys>=Dxv0c$yW=*A#1U*h@m<?gyj+P{pV24*)ab=2%htt9!5j{gqM9n%LY|_Oxd68MJ2IJ#X=#&UE)0u-6#lI2|<s?pBFPh#;T6^Q9H44jMAlVu*>2gq;fZs_Ngfl$2R%ag&=0wJv6*QNVNJB=M-(RC817#TdzuuI#TnZpD|GCi$hEyB~o8e4Z;b#gZn)K?~P9$-E0kWm>IzVIEbMq7%=Mbn5_Obm8&m)!-8gZ%e#w<IkloQ)WvaRw#S{rwCi_avea3eHe01U4aj-@#|GSI$XK>Xc$%061{s!)+~2(bhL_GCC44bsko;aRnO|#|BHEdvKFfk<{~=-auh@<?Q{1U0=RdvY)*+Lw6f3T4eb^r^+STk!tK@JVUV$$(G?wvw#=T&@{lur>%SGy35mdzv4MkEpShcXYvZ}GH20iT^mW4q_*KmfUg?`ckPg!Pp=by5VE)A>4JEQal#=**a{@0eUYuFhQ(6un_OZh`VSYK{IKAla^#G%gYp)m?hrkY1z)Jn0&1dW8fy$Bp5=E^%+J}(ri9~ydgk7$x|VOqpA{l!{nI9QC;S&8z+&dzL2$_6PhM=9&N&J6@2KPJVEh?sxXB^5rrEQSQS#uW=n)V!YX8ggU-YCnc#Mw=0Is%p`8pVt$tZ@cyKb$6vUK;b<7I1`wFAlaWe2u;71!iU-IuG~S#EzX-=OgYa#MOK?oghqy^fNNg|6^xKYV7wXU7Kw1A=B(@j;=CoN&JI!1rz0Z_u+O)yW)eBzIR$$l=}o!kf0Gbss++P12jNBL2ZPnc&!P_624eb@c)WBBq)3a!8_r(mF+A`1qP!|V3+;BB*%s*V{*z{LDmUZ@4Z)cKG?O$EV3U2e^CP$F!R<xjt)xmZYq+Zq$Qcq$U$k<m{_ZCf$EcTbPLgDgNO5p>zJ~$AN~EmJV*}<8e>vR&EgTjsJ?XsJlSSt|b%RSpYaw?WSVcf<fyri~9!Gt70(Fy~tnwZ)y?)@q=cB)?tla?`b%cAFtN<ZVuQtnu;+Ty6N{MkHLJod=#(NWWDgppb-DfJ!s#aq+Qq5~9)(5DgPnJ#&nqu`nSa|AG3?-?nM9^WU*%}7~6LmJ`1JF|6y<c+r_`Jz32xL}7xRt(&7R@Z&at(+&1}h90N>gM?NUk^8=pZddGHH7>Eu5;%VGadz?B*JH|36$GN7<!U4dAby^KIbVO_I4I<_cW}0(iW<d~T6fDv(~*LYt&fc}OKW8-7~o9Tk@xf)VrAK{SfpalM_44^!VH*ISK7H&HdZH$D||EOv|F6u3WBJlVx;N!^qTql(^Y3v9YN)FX<eh19KTJ)toTav0IAmM2KMb0hA2XNL`0trLc*6Q2Ya6Sv%bw?<TY`zju16W}xz(#8q^BA((0L-dpwV>rsJF(8Hi6`rF}BGkCsDl5NK@V#EX2_qa|nrC=tC1q`yF!-9%UsNR|9I^JIXfLyZne(fp3w|;6PHzF0?;UK#K^$my+~12O0n1f^swBxgoSlNGPmtP%CuZR?-HOQ@&vU>lufq;kv6X~Cu2iT|=7cwqmghw?F&!X`X$G=jJyLHn8z+tK$e-5<BCV&AjLhgd3PHX_naao6d`<UL^o8!C7<M*I<PPZW{Ain4Jq^2!GPX2snw2)$0{C2<f%V`3TpkqCScjC#FzTiDP>COw=h!NR0RFgGeON9QU<Cta>&7!|ivmgo7zC<BVTjvf9m83tGp`7;<h@=B<B*Vm>Bx$NYmjTeT4}Hef>{tk@RQAWygj`#ex=hS1BD5SwE?}Ngf@m8`6GrnFx!$xFfS7(Pqufl2Wcbi4w*a4L(tP=v$NwkM0E8nMw<v02=}q4t(XCi+WF)O&bNaO+k&Z)3Io`8g|R*-4;3$hun#4=eD{z$LtEerrh$ekUdFgVH2(7_Rl049NG*uiu9yvg4%oW71W6=lZ2V=(ZX{Ng?lFE1+AkNZld5I|>9@xQeTgKc0Jf_8c_JOA1+at4NY%k)69VqC4uexXm;%jJ^$Q0kA4uuDM<AsHisxqlz!B(kUV-Jir$}$Th`-_d-;rN?J|5^rka!i!YpY?$z|mZA!SR%G>8V^tZMbAdU>7Thf?3Yk6*JJNX#nd~iuEb!y-!epzeOv;uSR+BfEFADG*PFY84e>@Tt#e-^Z3_=md+#cu)ryJA|E6}HxDf9fmm4F;q>S@8$JTvPS6~<xX%lY<lxWO7aAsl&8T@v!t{598-aiy*mv<JeRywrBO30WPHk3r6`=$hg2?y*ceIpNCNmdR9N8NREdZ$P@r2=7wKN&SXLy#rLt!LF8olByS}Vbjn<gwCb-*v(7k!fqD9Y>o`xxWd1gcOgTAN$C#|}Au|3uTMu=)!j1d0^VjV`w4vzRf8II2Y5gD$}g$-x0%0={|1>n{^nJqH%mr18^f#O7Kvpi58l7lfHSBbm7eo>vpj6aY%f)H8$P0RT}r2)E|RE8c&L9GH~V35;{Ot2_w^j9CXC>n-FD<pau55Sed6JbT@$P*~{wcmsaD%~M;8<=h2mL;J{{#r0ThCom_lo~q*xm0DfsaV&^v(KR^YB}bRhXii^Z8mn19)iRYC%+8KZrG(TFyQD~UJi$!9FbhW&2i_^CoDY*`W=MeDc17eACg*9R;eqouq8IB)>!zs_JcO;A+!QxPZI*y;?2oj>^ij^J8~6_@L-mNO`9X;YO-=kgE`v}94QH1~dkM%|R?BYKth}PWF9UuZU$!hX(OZp8ULZAe+cA-J37$$o;2BVs5@xm9d`L`ITUC|m9^fw?um#e*xlH96|Kf=>caaNP-nK$0c?M6}F{f0~mQU%uyj0M;i)$&Yk&m{8a-UiEP0A_y-nbD<S(<ipUn#V))5xlO+F}NX#OfXatj&V^`<hzIJbzz!-(!%AQ!~RGOp#tNROHq5H>2`DITlJhU5awMJ7pQv+`B#8?Ny)xg9X{cvmdT_M`>r4@{YShf-q%2ZUKVPNtLVlPCtWvb<3>o1*~?&&tMYOI8s-5(=J;-Ms8>z40yoLyA=ZnjqS~w5q{g^i12ZwermUgV%_NQZ=dWk-w-U{zep&6VoF5xq%98gfiuE}Bl?84KM2$h2I_XC2rX7;m$iyH8Q0=I=eDc<bVAIjxU9Zd>9q$tYGKPPt*0E6Fjvx1B16cbQbg1z)RNb~L?^<oLY4b61e+aS%vr@~9|vF6RAS<W9<xQ+d4ec8X@J>)ImYvQQ@gI1v+q*1w6>x-z+zH(U<lX+G;lfQue6U~9SQN{6Y>wYt$)*?O^BUi<uFhZzUADmc*{0;RB8Fk2ai2Tu+vQRSWNR_mcb^pvVlQ^lOZr54u@`r+@h<so2GJuTbc<hf2uJEuti|k%YZuf><W~C`?@DV?~FR-Ba@g*mqMVf<D%AKw&&}K8H#x2gbxd_vlxF3JmH`<CIvAgEs%@7<u;5)pM0vOXRhP570;7ZQDx$`fhqkhsWncW4u1TzW~%od@Y4b+SALm9tey$AE=pU1G#3}Q=JMO>*Sa}p@=dZ_QrbhOw#h|)r`qsTM2Y&u@}LRW3&`sjY=V1grJ^{ljO-CQm~k3TgTe<@rF2f<wxDD6xQBFpCn=+60!mA)J~W8$I_I^bpqn+y8wsPos0m;iwXJO#V{YmCwJV_}D6HVCRj3}~rCcVc#sP|!UU)$URi^E;EUx0Kr%vzJnBG#`#fW9Q6QzrBVg!@vmUUOJA9Nv=s5{}QMu0>*`8hOp?wHgGx0Qn|W&YHr<7R;HBEL`$<y+oC8&O1xbut06I;LJa>LVDc2!O-we~bV%kyO)p8esoKfKRre@kyr9H#3=#_);zE%sb13)9HDCt(5e%)0qB7*nSjN!9%$opmxg%ER>*fWX_C{*J$=X$it0!!TZHir-%n3VC)qYx830r6l!1VN?zIaSGT)}gIom$JLp=a)(68dg7;)USFHAmXK%(1-TfTVBfPHiKE{r*jRrl%R{su1@FT<80eu9^nDd~9B|Bz4B4r;ARA5_d<8<{M-Rn^aDnZpUgajd}5k!D#xar=TK}_#UE>odZD+U=LJ>^6$<!k;P)`CgN%ZydAFrC9h)@y_X1inVe&KrJmz=x3TT@4~9zPP&0KT(>f5^iPX6JP@Q<MydcyYKv*xhuYNAGty<J1s{SXd8(n`oLa;xm2(G=j(Zpm}JQkgmiFq-^aVZ93hY}B_)Vu)mH~gUhc*d^koIH!NkLjA$m`TUHRm!=G~bQ;`8iX1+lR;44k9{(7SGP!;O91O~22EH{>=xpyob#WeaJ^lkCKmo&u65@PXk`z?ROW793<cc5`1r<lN-?Ze7U$g>m|Q@3uM&*diM-V;AenUJU>~6IZtb0$kGLgm+$|ODY$_lZO-*AwRu4&cF2?(EDbaq53Wwb9H7Z2_(~%X2X8dRB<rns;gy{BpitG$N>Q4ASJ!uC1-e!<ka*=pHF*X-cqa;V^WJWgiMlq^O6vZ&nrK$wbWX~7Y>&^?(EdTchB|rCrIp2I3DumHXNec9R<g5<S||Yt(`Jg^6@0unsy`>t4hG+H9$oqXE8Bu11$~Y+6>*iCF+4o=XX?-1f?Seav7A;nQt*4^khIF6`p1e<S~3U1FM&=fu3b4F^;sbnnnRnoD3p{V`AeP9>e}9R^NtL<FDA1y1SRk^<6FShAeRNHNcQcpye<<^-?{+O~N!~StNtWUW01F7Li=;dAdBt!AE;S|0#ts_Y0ti5b(eOLHixU5GVtmcq*3MO@NEHqCSm9`R*qY@0NQHq&^8@DD?EGWH6@qbww1sgZqw*$&Cgb6~@G*GGZ4Z)Z95xi70o2xsNE%)hB+ejJS@_wt=o14_0UNT^VIO0cVSzkWL6~V<7>z3hoIQUVI`Xdya^MZOKzeREqXSCtGDgrsv+}I)&*cK$Wl9+tVC9ZN4QzDh(*;VHKB2umCEyK}3~*YbXSdszUzJy*bN_jff^G=744gvfvWr+nJu5p6vl49hmfh)vq9Lj$X0(TVk?|HX3BIa?FwsImdKLQp@eqIr!u)kOm3|wrZ1;E!r_$I59qneF%VORNJ(wq+vMYGISp9mZhw-eQo#9f8~R-EmhjHlgUNfY37p;LFFMKk!gXgjERf!*_U)ZtpJi##sd9C4RLvK37%gDeFfBRdokpiX^_W;<i@#cX2M;Tct^w;%jSPjO~bTtazCl)hoU2QSB_J0iYjBl#LxX<igyRAZfgdqHQR>GppWZv`B87F5n-_t^!svlh7ktFAwcf>gq!&Av(GM?n7dmdXF2srdiQp4k}id^<`Q&({vkMy<I=|65OAL@NiB8Q*>q_#47RDN8dN3{p;V1vjMu460SQBtSQn(ZfOK$t>5cU|yeg}<FH)t;eN!>U`la*pcR_k<h^9u$rwzjsoC1v-DiwaGeAqei2X_xc;Y3r(P81ALz+sK)SaJ}X;YHo^GosgS1Kl&gOD2Jf?#Qrv`0LcbK7HwqX7%DE1GJjZ21`$S$_>UUs0u|i^s66C4Yvb~@wxGKk*|_CiD*|DSsLNfO@vPMmFU`zDp{BLXrL2Of8$aJ{b3F>G60kF^aC7iVV9DqI=guye7fH**&rgzOSMRx*HuX_<!Cmb@XMFTi@pcJcnOu&!y2877gGaNY<JF{U#%nZIBWWC$2Jp;OohAO&KVygcgFy8SySZlIJ5tO)0hC<C^$^~E1b?ty;b2%T};O!8`ww35fqNqJ<z0tvPM>(WxxsRbeHp*P==6<ytRN*0g~mHsh4n3*o7PYQumOW)jf?Jw4*a{Y_(?Lc`txQI`(dUeq!MmMqn6`g;(L3+%qRzKadDq0<z-BFsj?4DL{1BI3=K@LcN~z1t-L=4q+lxk-ID9Y^tl-JGf^OgK$C+hWlym7Ic;RMq+8|n>UGsd@S5-Jc_*NmB`w?d$UBT_L8T<u{5jZEU#aTC^Jj*_hpx3!=!Ss1zb%bWP5(V_n({L2cs=Mq%^w76Va;q9ohil;W6K&-p@vBLFX&a(Dw{s@Ec1cl|u>-RQ{7a_hNJ84u`0Fh3A<J1UUBgB{|X?MCRI@U)$PD9QPby<YB4H`0|Gr(=Qt1*u517J_B;T<1&MK!qY7Zhnn1yy^(i?5pe<HbdkB)vW_bAYSrRIZ~|IKd{J$jV$cjL-i+e2@~QzLq7%rcV!@rNC|Q$w{)?yXGI6OG%VC9L2@NdCGDTq=y19-tceY9jiTKT&d5^&$-YiQD<jP+6sl5>h*Y8EK=vFQjJg(@)NDSSvZGxx;I5skBA7ft9i1<{W5$*Yyk{0?fpBF+4Qz0>@$jTUmz-xSec5AN67F1Ml0)`G1%{9eR%d{1GU&=Y0wL49}G?41b=F6v#dsnBQpdtNDZw;n26i`r(c$8Rr(VvZjttS!Y_YQy-T{jM80WRGnl&uXFZij_W$wFGl8hMQwA?!(`gc{7Lms2?2OIuMld9yJAzhA5AaYba<r|!}R>u6Tya#>B20sfB#o7Rj?7Cm8|fP5&8-3Dql#sc`GRTYhv5`X-nl(luK&>i%l|IZK=MeR!cY|mbO^MZW-a158n+K!w2LGxWIB+HsM2Q8m#af|X#u$YVUA}=pv`CDxHEzt8%G)rOWCbP9I9jyDLQBJyT#q4jgQ<S9UJ*8#-;K4V~!3GEs2&EBsio$ROlw#ZRAO5hNK~;&ZZUS`Pp+C&hx+5RMc5ko$1?)$VuwkMqLyx(lQ4B@c4v9YvRXC#!W07g_U^T*f5NBrv9Kx#6!4tiYpL1fpljsrtyQh8_%lW8mPX|ZDcx-kRTvlN=6ruB4Yz({pZW?X++UY(J5lxw4${Tj0TMsosg|RY+&5rt?EMxTPh%&s?HX*#TfbmkG_3{WA)cF$^1)aa>0(75b{&V%Fht|OCzImE$^<ZnmO~5wP$eX3ody64UxkUuM(Z*O|ty$BZf=)ilnbt_Ak9kMNs<|e;Xk#b3z@PTi{-f(NeQy)7D;UqAgO%P5nCDq0y)nO?!%UVp7l*QwGNik_Bjb*goC<QWSwzBF0gfa0W;%VbkoR8-8NLh_P6)&~Qb}ixyTKEXg^49;s>#6ta17xyY!s|HT&f!jp=c0~I}Q$XBC&9=SHg$J)bCoxNF3GPloAd_LN>YOO>cFG;1XCRU0toc9_QR&r4W9)wx?sB@67Igo%<_6_l`G?J?A>EcL)cpK<yuy0Y(zoxISQ&A;D5uIpIxE+$&2KdERF{DG(iwrvdEib@mP!u)wXNBF<(+^xobAoj>plAF`SKQ2;%GpmtjdTnMek7cuEt4o$V?q*GXOQw%?LgH$kpRMuo0)8+iMO%-rWhJlndOaBuPYBMLo6E&c1_{ANCiWT?$D&ugG$VYJt&&g0yKZiu+k$?b{=(Uan|I<Ex5=qiDU@lTDQ4NRm=t0g0=<_4%5dEqp^vV}~&cY6FXqgKn*6<px0hrUo$enr$ftFiDa&LDMPw+_HMlLxSYgm(*vmWG33wf{5VMwGS$j3z>U5C!!3Jp{u88X6&{vqIV+ON*zQx&U3hmyO6tdNsn={86D^%@SVk7+K9Nw$b>aqcI>D+-s4S2N%j8UngX+$ZNw69yVZpcC3g>Z7{%YZ-e+AC%VHmt@W3MwdX;j&Z&i0mbD0O1Q^_dMhOlL9G^(GeCuWA)TumD|$Kpz~PYK<eHK}YHN<Jq)?o3fcISTwp)Fy&FOEBeAf05QJ)8613ZJhMQ-6vszR3lh9(Sya;VMLMy)RRe2GjC;;ebgvvIkyU4&v&hyXA^X8uUREA{H<No;!Jb#E~37+(V23#(P$Np+j7$ID^bl58S@>Uf(Ld$<09|E($tBoGFZ6oWPn3F<m{`pP>42GNq_nY50~W=5$G#C?RUD@X`Q=0?frs!SqKNQFFnhoix2@3z^Rsn$GoP+cJa^_lurQZ18#8IDgPu2f0<h;qfaf$a=Rhv1jC7{KPiYDUR=w+!m9PXyX&KkiQoiwSIi^rT`zZ3J=@O&~fX-oU1Fbk2y))6v>UnX!1I1g`;{(!3P9#&V0Qy*l@4vF~o~@Lp`Amym+=57+Ib)N6?xIdxy;_+;7)9;PZ2i`pCW(({~TjK{$=qq67*P{SU7f-{PWehxcx{){q^S&ljxuykyFI7jNdkQzl!jB?C%!aIm4g#{Ek6{RxBd(4iXD!1wP%dKQT#6<~t`^tvr8jmG_Oe`MnGhau&DnyY!`-wLpSXyfO0<|qY^l6Y<5ZZ=xpK$kCb2{*j&^92-&6r2P5t~*Kj~<)W<Hb30B;hrgceyeP_-yiAqha+4UJ#9fKngz%$1dO-i|Gc1S^g^!bftsWBp_DGd<}0xem7{MZ=g=4Q@`T`OsMH%IOQUAbGXum4F(I&5R7kZl#T50owCsay2+I3rH7m)JE*yIyGr_fHsX_~TSh02&ll>TE2My#)B)5!RT-nW&OC&0;D2T2;V`_suzF*UpCUgBwi(7f^&p|Azp0NUKxQSxuyKrAZy?t;v~3ml-#!EY0g3oIEmYgh-SGy!wnGOtM<N%OA7Tp12yq@5W;9>(vY&WPjU%&F=R%e+1YgK8rA#KQ8#cf5xX(@x@Iu=UwuF6SWEsG_OP_TC=s-}3(ND)4gLTy@bSN-ZVC)9cY_P!Ps|+h;yBe48BV02VWxf*s1-vz}ciY^{E&<5((2eJTt?>5D7KjzPt{^DL85Dt@Whrq96Wg5R>f%6GPW%;89&|r}OT6?G;6{6%&Oe?P0Z6E3`MuV$w~&$>w_&q5BP8`tC7sS+RKEv;bAd{8=F1U?J7Ss6W6>avkW$5MVdU!Y_zu}iKp(3IDMcxH;UrmBhhgSehle!qJHNZ+v8+OW?aLX!%CuJo_|p3UTK4G_^X`-RmV+fQWqx97rGer!Nw5fh5BS6Wz98|vC#Xc$N~SLgd;aCr$3Q9%-ufe{j#=MWMrTMQGeuIsje1Ry`7$_IQtV=mkrsl8^Ppy9T271wq7-1+6@WYyI30VvMK7i*ok+IWk3~(HMRaxq_CW9kPS9m>+j}W3iu*+hPE{VSd~%>r!?PX%Isg(^z(GoJw*=O>Fq(i~o(qMxCoD|pzgpIUesa$mh^G`Akh_#8-)uBMqiK0Pgns$MVJXWcj3Q#<(V}D*lla4h128rsGZ54hO!fd2$Fq)mC`Ag9l#L<u6+dT`jg>}fpF4uL$Peo73XoNBqSy@@-0pUBTZ~jsO(7axq9M4c;%r$*l(SHd3Kj<o#rlEkgT$Hg%hEl4S}Jb^nlin1h+WjHMpR*ENYS*~Ar~kDa8B1S8W7NNr*A#seA<$k6f~a<aIkQ=3rc~+jv!_YfNPmwW=Ml5{vp<%`|a*!tP^bTQah3&@YyKM9kiqW(|@~9gbPAq)ZkbnZlIuI%fen$*=+XC<QPCOR4kS)+3=;OVkmY^oZ{<>DzYdD8G!}D*HA;u8HbPn#J)d4CMK>E0kBLI1=VOKN4L-{btyT@X`wBVjvOZnS08ok@K_c-dSmy|7c~+*%VZ<cRVasAD6?0VLd}9<SHG%#J~-Hv?5MZCCY77$p2#ifR0R(W=_<8-X-#sEvEybr{98-`jaNxAuDRB>MoU_oKiz6Xj6{D`y{4!jN-M;46GOwClC>NA1XBTgdCVR+zEah9)@{6g+aAiY0~GNnJ>utLmSQ>WC;hm)oYBV_Vmjj2D@yL);-hKcVv9(1#4Uq~Ax9H|P4wvcIw5)CpoFA2nuG!a!5Oc<VhdYYFOLtOxPBJEFnzEPSh#oLN(ft-o@)oYhfdUiv@6zm`>X`BV0`CS=ebiQeyCE$>ufGqM&AW5#;Q;#Tlt(#j#=ehb6$hi*4L^{0p9@-`mYY}7@3&28T?ZhK#dwPuWD?8t_2Aldk@3igrObkDLo#Wb{W{9*B7juMMXP^TVqhVhRRk9KI=Ufi8=Ox@`_2HWnVJ^VUpv<oh60vUWU!57*l!w{M*tXMKTm&Iw&Zrl({_0M#seJh~xS;<n+Nc`zpHm^|_y0i^GY8@&kDNfd%2swXH!bXE3<j5dL6xJ@5`mJ?;pwca|$Z;54#n1yRnu<@d}W0|L16r3znFj4pBOtSpc3y{ykSk=ULkpxXZ#_CN_{N=+xa<CG<$SYkqzX(uhHGH}{IlJd*FWF;nYeP<pdoV>@1>V*zhV85_pzc2U3#9s`xGH8@p@~M7xG9l<z$!7HghWnfUCne(xL2#aIQQ{%HuSb|ev88h03!4y*p%S^K_AA)xD9k2|I|!Z*gNz_zRi*_5sJ>nX<@$TDL9G@Wj^E7v2Fw24A`*noTzSiCWL;OFU~hVi7?f+hFB&M7bCm!t@w?Bbj6zZ`hzV;}VFqAE%+`K&sBD=id^r-YwbSycdsDLy((c@_n7IW|$)qIPXR{3p^dKtEI)WX5%&NxX6gD{R1N*_U?gQ`1W`))m2i4ce!Ea0kxGU~PHL2!$c2vNXm{xKfukIRwH26CVKj$YEJ2@!Qqdpm9O<k{Edk&PwGHqim)xluMRiHGoVDi>e1nY<u=gTq+(k|?xA}O#0in)7jrYeu*UsyAn+5;hdPB*zNH%J|&><hH<YusRby7Hd|aW*$lg49N(z<OP4yA>N5@T)+mh$!EJV5AdMc(hhV*wmJ010RZAR7PFXG3+)#=1L)mz}TMo$pfD?V9N6QKba4a69`@;ee0LV38~Of<kq{Pt_PHeoRNW>;-&ofuiI&&k1|e)l#M57$n*<a_00kk>TFg|JoiU*I0v_i(?#YHmF>YhcrE7S?kOCwk;G$t2R#9Qc2wL}a>ZEhgK&lQ5QHd?9=@VXhQ9sLwWl}ghF3@S1o2~pqLY$caK4Q~A@;P5>w<sM3`NX$kq)hSK<iGukqROZCY>PX`D?cOMhc}ca?Z&iO2k1z-Lhrul{;UN?4U>^<3#aDtH}E!IMI+eW&j36{MC8~BI3dk0P=*1txa!Z8c7mHe-yFw`hD1-#&_Sg$Q-`pjbBer)pYSGUi}8GtJW0fz;nGyAaN0RVGK{C&QW>c9$a+?axsA!x*1XCbI!Z`4M??20-y(2_7i}0s8<%82G+vI?n>=|tR}8p{`+&wj$aiV9`0twZ5k?_$RBl`1P;b%_~4l-^O(kX`OZ6E83m-4li24z1ugfx!l<h09lC>h_f-(hc`>cGEG-AZQkk8yojJ?Q4a@Z4Xe^6|A2z1PD7nco21_G%ld!9?Cp^av{6mRf+<F<`Yvc#SiK|1>mR&ScKdQ;GqyS;TLZ%PY>nL-W8(o2}I*e`t>Koy~JnqyV@jGr*t~tKhp<USIS{=3y@rXaoMrkAEMyh0yfrPa=1Qi&ZnE;d_J**(^q3v$KLbGEIh42TX2@!w1=K|k%I-_c6!i4!frv@KVkV+0{M*RCJGDL}|==yZ*7>*luZUceG*t$DVg$)?(qsW3}Ane*$aRuhfK+F#`lI0Ia_2->iG!n<42kt}qe8kY_c}ZdH<}_icV4*dC*~&mh16)gT@n6<f$b}ixWmL>y!(AIZ^NP(78Y2LSbij3iY)ZtuE(<Fmf;o(r{n@wM@ig!jR+_@%Ts!}LcBU<_W!_7u3y%?SN66|)q?@c{U~IzNlByS&bTmsBno8NfSBz@x=`fuH!$GKS?6~ka02g5mb_0^6$)2?djuPJx)yucJl33DTNKWDyieJO7FbGRM;Ipt%Lm53lYwKrbxnNjT;&kOv8Q5fnmZ<o2CZbQSMT5Ae5*?Z`c>;=wU24!W4iG6T$u-<U0cfSZgAI2~oV#X%t+Vvh1JGIH_6LF&{5P3hp81cj55!WjS{V?Qv@tOKBp!%~hZjPrsY0&xQU)2euJ=4eOzZ?u<rH8^Z(tOq>9TV4k{|ykm3p^fp#+G2OYWt{`F=Jv{Ues(^Z%@I7fMW;c+3UWZ9{5*ZXWBQrrR))#S%j#SSKGd*KU8c@blNzUyjrhth0F2(oAa=-Lz(+C1wTK%Cb$!d^TKrk}PWza!2C`iFCAZEHq<8*+|Nz6gaA!W9KJ6P3VqP1Opy4xwrpz5A3!<3eNIqF&V4EX=OFd{?!$9=U8Di%5x1O=TLZ@n~FH_U4bKx#J6K?8jWXP)F-;$HKtf&s=nFAGY$3KvyoVnXz;iK;U>&O;eG)HIi{Qt@v}xG>ZaF+TL0h2aL*l695w|Zi;n-_uIjy(2`05d$Qb}Q0i}lzA&oiEM{!*>&b-c7enk7j8mS;xfMdKI_t->DlPtx71Gr5^8-nUs%ggNko?_Ij`#TD_;M5Zjev3-aX&6J<km(+z)#yy)MLH3nPAQ(Pwb{m6A57x(@{lZ6A?+YM-FA^f#)p^1-s0RM3Bve1_QyLAco^fW#d})q>ggnlb@E;=pAD)DbnBM2xRr`dFAo=o2N$bU2JWILWxE1uwai&OU(l78b6*PD^aGo~sfPv5%#m`Dy@SgvKlC*A`h?4{;KM4)&)nS7h^8XdaHH`T<3N4_T5Du9OF*QjIr-g36QSR38*i^xSNd&t&8)plXcD$IHgQJ>WP0XGV63er<sUz0+kOpL&O)ypl-Ev%2B2*G4(GSsjBi%1o6Yp&BtYN3A#aPad(OuubZ_A*cnSb}R9Rt!xmbgYFk2FAboAH7+-SQ9IdfmVq+w+)u1zh|!qPRBx#A}nXOlusKC4Qb04tj$V{3eq1i|}bd4h9y-#`<aLu=MTYc_y{yJlo-VRezKF@Gd3nY@I^28@Z_NxJs`H&Wlc8w)1*1>l^<sgoBp8Fg|HKco4Vfb9!vG&wa%GqiNw-esQQS5!BNM65U@UXVvMAl7$1+%XBylS?C=fGs(?=@^}6Pk0{>o)(#7=7}$m#Dz3QX2CSAvMps=DTffiJx-6j!3U5BUNxDjW|jY#ieS(+M?2Xxkp?#+YGi=@N>`~RH)2N(o{pXBcUb|Y98Fx6ZY<gH*BO&@KyLIy%|VcS(ai+p(+#rNQG|7WSaUdXbw4B{?tCx^QPM9`rc6!-V#*ka*{?@-Grf0V6DFjxwM-WQ)cTN2KrD*n=aMD}w-RZ{MD#ve*p_f<AwEl#XgxM%x4UH`xJE-eNHc*~{scfb2@sq9gk8GM05t(ov)U)e`dKaMd&ZCTo5F~B`D4D`EnU+df7zHc%NUhf&$6LePGI)U-ffp3E{*ptb~OoB^x4W*?u=rroEl<IO|-x85Gqs-pG2h{z7IP}sKnm_IKKY)ZocgLN><<QPivOI!qv}y(zo2CW4h#2?AAP<2+dQ--dWJAS?B3TH4~*HL;&Lk!3HTgUU;&_>|lF2x5%Q68dCV@Lq!5J7j`Fw!+dK3u~k5f9tD$L7>%U*!3_uiQfbD)Msi#pYO1{{e=$%|!Ub0YK}I~t87rHXg<-$S_bN$|X+s7gz==mh(fx*{M?(%KJPwI^HmC)!KNO9U!G+2eXpuy!Za1ot&7w+4B0}zu$oUuuPUnLnxz#2DS?lJ07eGyh^eI@brk4nhd`lyEgef#`9$7HuZ;G^^`l5wucH#~2_xqoY25;)npbm<XJj`fTTv<vM-pY&8ptkitO>Yh}uU{H%;OL^{vuYBEQx2f89(&!GUQfg`HCDC$Gyzp<rHW(gP1gQ0B9L?wgL{VMLcjZm*nl&cM_?dE;CE2VUvO*T%RYN##B^=F-DZ}G3qQd>L>e^v%pfTh)RpKZr+evaY{tYlfGE}<*Fo*Rc4t{ZWkK%+M0^e+Nvg6{&245jLx%n&JEQ7i*NiT~>{PoW<~*iBteiAIw%;XN?LUvxK)a5*^NX_PiB4dTf{Ky7nSMdkdQjs;3$qB*mCG}VZU!@XmGl9^9Gf$3C4Xl?-g_mfYmQ7PVD-$aA4ZPm>HsZ$5+w}sWr@xbrp+%l1_A&jA*R{P>D{wFEC+%Cb(7mHXWaNrvAKmW+$&L;JDSrN`mOL%rX)x&;*bVg^|g<<OV0t(nC4vp{g`&@9)EX^uz(u_jX~1{C8vU1>6m7ppzF*{3sLFGnq$DUEB7|*c#3f*a#9qRk(*gG?8^blu*4rMzzR(pz~RqR_q%KVG{PYB+ILNQX`dkBw-GHZNlIjk)KNo&Cf8LIFcbwK`vKAc`~f6JkzAQ5urn1iGfn_F6UFEOE_IApnZqW<%2*`;G(ij50;(uXwvhEM>C735-K=R*?Z7bY$O!^~Lp6-stZtT#C6p1>0bntQ@th6@V9%Bjb2XVdOq~mmmfXmJQ3!&h<K917!^g+$H0Po&1qV-SLZQ>hG$|M`3lFD`FY;@+ET4Rl*X_dhe(*sT`?=iTUD(a=--E9ow)MFCZsg?NH{5oIyRoHQmJ<4NPs+&9(yjca(a8ug&*0*(f<NphqhrVWpp^gdvHSR3%ZD*0c)v_TC*gyi;9PX~Qo1iV_prSJj8D2d>G553P`-Z{9+&51Vsv<N*an6wMbfCQ>cTCZQrQ9#5D|(H1?e<f6GXcbG5}g&o=$5L6OLrVLPSw9wvtW@035fi!8(2*2Fet&5P3jXrE)c6$`s^+gPBqkb#2*;X-vMRh6e<XUXxwy<N46frPrrJFV-awo}S8Qq$O&CV3jGij9Ho)tP)X_imC~KGv`Le^zFhHw@I=0JwrqvR0PT`N>P*2oEj1ws+OtJph0P3%+CB!oezKyi6e1fJ-JW0m=cTQft1e{3k9?^uv!D<;KN?6YDS2!L3!J>T-b8Ew50+G5HQtLS`XncL8e%IUO<w{G-m_{sXmBEK=PPOC2!QI!Wfwi3d$?O0=?2jCtW_@1OyKWZo(n50ba)}$Ak?7gQGO-{0nhGGZdg=W7r!gl23F_CN#87ASO-0RKYv~RC;124$5h>d0^Nu%#3Oyh>jRYfU2T8$>^}(y_NkgI{EBgd=T>E=jX3sj50#$ZlB*B?1%FGN_Gk3KU{uM@<aLDz2@HU6nZzuywA=4@1y_Y$Gc&{9-H&~ySV?JpFhd`cwawug%LV*625o%-In{EgDuMDe@-%t@U`d-x^oe-$Nshsr8eB}-nj0&93wx^h};b-Z)CX2?rke7;m76Y?X?F*^wjU$42kPZ4x0uC%>~J#Sl+zMi$}8CR(08k-LRSu7{yGtOUjmVE;>3w9{@NO*{t6-`<W6coSzrBqiFeP3-geO2Sb9gP)moymPUX{vFECBsVW*9JKK7cN=hB*cDeoip!??@nGHl#96+#eprN8)jL*;Gd;gZO`#F^A{ajqx57ouj((!u{Mg|M=!1(y6gH0V+T`^Tp0D}RTqdY04cSWNurn?M8vb-^DOxZUxX<xs<L0=y5gQwokRhVBC->DIOG++NO{YV*6xT!LI?>VLn?t65{>~KaDi&5vjAH4bOB;9-O{6YWs(ZLt4Q7~j0iPA_W6U6BuRPjA1Y!dXOkx(EoG8qyiL{&GAfPi|CXl!IMC{M(N#(^=N>{9QtS$KFjI$HDw4hfCKW?XCxIOiB;u8Z~MV_8_P)ncN}izO7R43rRr;wx~E;fV>jp>@pv;2sFHFXTeb{ds?k&Fc`do82#j->ms}|C(WQ2EykbkVmrPP;~3@-Cgo}?!BQeWW1UAUAxT0#QTTU@WytB!GNwyUi>1y_`{%m`_ZxcWquj&?YJ5uvg=pyBuh~AjW7QJzRWy4WGH%`$@IhLn)xk!+&RN$pTJDsibO44uX|^W`@jA<b{XlM$++H*ijE=4o`#}-ZzumV??bNT!+(JN7BF!$8IZfYnWJy?iHV7YiG|&6e~6Gc_m7_Sgyh@T3lSYQ219K&8_h<-!}|{uMbKen$B!X1gM52=D-38J7#K*NPee%A6}U}9uv|@q<gG)5<lVw%A~YHa1p*rghzCsuLgSFxD1gvp9uP>@L1ICHh7kzgh@f$J+aHe+<hdV@jfA?zE)5<HQ3f*AWHPtgl!QVY&`t&V(?NGiOsGcRz|1Tx5QvyqV9Xp8DjpgZys2PPC6H-q2?0e2hKOfgKqz#IcrZkl1V@gr-#?Vj31lQ9_Pu53_N|N!C*13{|2YTYM@+>gGhrFdn`@O7X>8riDc`{9Q*U}*7VD+pQkR_=9Zqa~UDx%R{^ekG>2SQS$}g3xH4^DP+ZgCWX%Gd+4mjYz%1k1$!cHdDO$$*%5Er9QX?i9EOdjqK+69|nct}jAjL=9%NWo;_##8k(M?PE;2>}811}GpRq9P$78UoTlK9dNN`@OKfP09BDHjDlKdfdiV9T{ugsJim;gNjmVZx<1(6oOWg_eP!Eq9zMeh$mrQyK_}F#7YqfppA}<iL$n;f5+RX8ZhFt%mZ3FDXg^oiY*iEMyaq@&C+PPZXDJft9fy<%}YhiHchd0V;QP&$iCw;nO;mCcz$5svxCi^m+g-w<ZgfIQF7#993BZ8szIr6TS(L5a5k-ymXvXW9aW=7n)8Fy;fN6QhkB8hYCS2B=(RC7HYAZn%aJh#A?lrH9*|1BsL$Ql`J1xt$WwR9MX0;fq{E*w7MUw-SxleR;px_~nK^A<ZWoieb*WHTJg<CFbxpCp3SsW!bzQ41pwg^?yeJ7}tLwTXjJYaft}BWF{WgKPyyJ6EBTOf3BH=O0FcWoBrdq(1Osb>JPTB$}ZKg2&uqK3&xv}!sb%`cALTNZquJJ5U7)2tjl4eC6S1Kmcgm3|JJ3BxTQ&psaqS8o8Nt#KSnj%<(l(MLF7CTBJ0s;jj^I;ey9ubH{B7rc>qAX4Q^x}#UNRWf104WxdB1(v3G{X!61PBIT1cN~W0#V56pNX%^EZW5I1PllR21-skxJ<5<U1pZp5Q}=7W=nv7wnGVjD^H#ZR2XfUJI=Gla{GN|U*RLd<xP3sVFybJ!xoMZ37tNM^<vdy2s_z*h=;N~!6VIDc)@b>h08_D?CdO;`9}dgug8JNG8u}V6K1sSX&j;5PJAIPo7~BRW5Pn~B9Y=mA_hpQxTst5AYW>IKs`rLW96^GRKX?3go-n{Wd2d4Y2e6pnD=#sj*Z@H-<`0@qYl4=*a|QoEI=SAK{}QLNn4owMD1@{=YQtB45nxtgz-oULU-L)u`3Kw_hhSGl~Wj|w1z$z0^pJ|Ewyfyu;!7c2__Mh^4qzQzN&W{aPk3UsU)>TpczNmD>S~@lA5pa=tVFk=g?6VzP*PG(P-IVU&trjuIB#}y%0%ETYk#Bcl{;Gc?saCIXib*m$M}1m4Sfo=frZW^IjAv^HViGt#WWS(52@>Jks)8*%j9F1E^vEOs%$BnZ}^sP}$^cFFk^Bj)bUHSs4ya*k>g3HqxYI?sW%*n#PDhLM+wnv<U42MJ%$M^1->o6gp)~bsm;0FB7l5m{IiME7U0p#=mPm4tY&OTCbt5dCZNO_x23R+{e%|JfbMZCCZ^CKl8~87pzN7KQFj4W#}*-WuqVKUP4>^kP^S57;#B7h15a3A^$s(M%0MJ2SA|3M}ftA%9*|-?L<yRz&7ZcWqoMAEYXR=7`z{DX!+Hi;YD3{+ST8E!IP(=+(0T(?iDvBX}y{FEui4yWKM9<A)G1sgA`~{B0*u@B~-`HS`@&bsLv82(24Xj#q6`3cO+ybo2%Se<<9TeS&X__g#h)2W|AbNN(Tq($>lC~1CnsnMj9R-8yQ%X5w*gdP%<^(N-hM$BM`QNb_cFe6Bb7ZVg3)UTf;n0X4-syT;oo<a!2J87J;=Bib@zNG~!c6#Fm?dm1AZGQ1<KqCF?&2C~r1F0{u4&Kuw~G*yWZV!>PmN2PU{B%!e9*1}8=SU$HZ_m{EpQBE|oYbTxWlQg5Ci*>;b;X$wF)JVEt-KG1>WujgHqd5>~&L7Xj}|1!*;%dEVd#TF$7-Js#~W&mffUWp-cP&7$%rK{pK_c-K@l%nVtb_HR(8)?NdiK*qC5*_@{HeN7+=Xt;c%l0T|zr@n2<{zx#9hMRvzV9f~2Z_1ABfEHODJlT>-xfRJawE&g<p6+dtic4;+2N9Ig^=P)y0a6t2_gEwg2Qs4Y>cg9$Whn{c}N*TKBgj|8tFa_Lh|7^;OlZ`+qkmURqN=o<$4KErG35%FR|#ivLm5&(wOy=E&=<87~Hd*{<*|=ibjWY9~<Fuv|$8Rszk3Gv)k%k>=)b>NQp9H#~GjxTa)_I!COBb(jidM3^fSB+R73|llb}b^asJ`EVn1)i0hbdP3#rWUjPyMQJU^E$P!~4vOb+>2M#h_VrBAd51cXIa<L$;DP2@Q0-|6he|!Y_a8f-N9z<*t*+Dvi;lL~53F9R12ENZpx}ZV>Nr=A3_}kQnJb^u$cU~2CpToqY?LJLc-*>L_)fYs;WGf*zepM$B$coMFNFGS)ei9~(C2JFrX+}EdZ{-XE2I%7(vEsK%OtPK;)Pi_q(He7fJ50333^Z_dSzR!CX}#}r2_C%$T_v|yRpC_U&7sLAkEKA`jcb6@VvVbVE}N6%pk;uk;k9J_W01Yt<9Q^)^C~|&p9)<b%%d;CD}1^Jp2PIg(n1%#F3pAP7m*RTWhNQWmhKSdVp2tw6qywk6YWVxEl9_!Xz+6>xEtF^h=^U-I*EO+XTG7Y0Y{i+yqcE6a25i-y#^kI1*tz!3WlvFDRj)5>}w8siuwo&%2)DTn^`5}sO_aW3{J#KsQ$#_zRSmYre-su44tH5Tm|IK$PoF1^2SrnD&@DeWPRIQ66*ZA>E<|+jN%vyt=n!h2gTYn$rF4HHXG~#4fGVt(fe*+u|o*dq;uKVZaM4r)Ku=_cu>EKjgnwB$grBDBM9}%GMMXM6+|;8`-=tK)m-30K>@)at6-P9gm1d25M~k5i(ZQ2d#*Zl))=g!Rozo%<y&`>;wyS33A@=H&-RH4N+g=vf|WBN6Ag0QbX062<#ZFuaD6H~PMC(Ni15Yc?Tq=xr%|GUvSeQ~q=w4zPk=IEidle$T7KLV@Jj?mj8*GZ4ILB8@svGt@qU8yJkf&-<Hxt|OttW{6RjGG`Dh3_z_95B>+*?y54AqpwPe1WnWb!^qw$L&V^`rVv6YrJ1S}2y0`}&BbBVVe@THG_%Zr*Be?QE3pQYdbOVDZjJ;a%3&soB;LT=FWjSo!<k8Pc57J=V8{|Vx$b=fR=PQe_sY{;0(b&j*J-(CGv4czX>(NN-62S8A52t4o-=e=D?!Aus)=QR(?)eQ)MD!u#)gnb_hq??fC_+UV&4-MsffQ%c!SB3D=vf`seCkR~2>;%9;@<Dyr5(02fY(wN<qK6VK#T1G>h8oHLP^nm#)Ki?$GK?q#NR`MZ(6}uGh7Z^Nj2y6bFVb3C)+4H1YF)%O<5|dR3wo@Z2HWJvLC(yCuGOxEET}Ml;q0k=wkdYy$!HF^xyW7Djj`YgjjfGUF(T>yA=kVI3Hgr-)IWu65z<8o7rUT~NEtTZ_-Bx`@&JkZv!&tT5y0b<ATCu^aj&fP#8SbDv>6?8=-wFI?W&m6u1p3BqT=>efx<Vg@kXxRM6X#Z$1e?l`C-FN$Wqjg(s}tIlkgi;m9fe}A?;+FAEke$^VGIbnS61>>|kE!HAYjMwI!UnYVeEaQ!4ba_wS~$NofpcV{7S~kEcOLxFjsiOX(6lxo3P3_u|0i23U{hy8=2>$#D42A|gSj0sag&@~$g$&j>II5-$zn+xFgI-+~34;L3FgI49=x<SUp_A%t@j(HR`mfjsLFKxqhKDgl$Qvc^%WlnyDt7<M~~*pHAGuYTxGFtAPwkhJ>Sd|7%ay<hb<Dc`&sN;(K?nBr<h9l3zJQq`YG<;vJXT-_*)hj{&oi2h*196&WUW_vOM3n1s|MNdi9AMDo34wxi|==I;WY4t8a?1*6#B-Vw4;<iOJ2Z-0c|LOf={GHp!l(oQIk$iIVPV$VFxg_A7z=ewOAH~#zZXY5G7$27>TYb?2dmD|Te1%tF-&RLSjvGCf;EacO_EI&Uj~L`e4|I5tDDTg!RR+6s$-x3Q)92Rv>4ZtZW8xj=%q~5$IcX<@0?v@C?47?Y+4YQGm*86(<~GYPVX5*{we+jG{U%xcV^;5{gk@@n{%uy8>#fWraL79fom8uq2uNP6;;j&3VD%Zc@mykVfW-XPtzLWFRkxo+{c5-3D{+xQT^<I=K^D>mWe>vgHX_plv!yfb(QEw0dIp`k1W$0FKBkm|iDp!?%>rWaEgm+O!9uaWsZ`}f?gC7X<{Fy5&9{dMZ!402LhCt-177y5b(44y7A=uw!6J;MvPg(etjJ{bn#MLwCzLTat2KXR%A7xzY*&8_7gVC#B5c{&L(nEV3MkD?lHrgA`Zx>uC<uX$*f%7L5s0D+_BZhE7%ZC5@JksX82kV@Aed8<#X~nJlB-pA$&BHY0j43xJq3Vr2>cWF^nN!1i>h*PKVf(ESeOsHjcm}H7Yhc_cUy*V$Mff4fGz+(9W&>Z;F=b2;v=ldL1ZKc^V<~5k5wvxRujiE#+@8svEI~SaX;&&YQm9rX*K?R>eq<_Hw{l!;`bFXA|U6O=>#Zq)Ip^HU{W-#nX~=e$?>$U=iY(F7;}UVLQh^ZAsA0H>#torg{&Vvp{1X_w@wb9Ep148QANoA(s=M7byP#~;5LAS<$GEbA5`?)X*`(m@s;saldBLie%}@p%pn$2mhdbW_m;I|v-gH5Pb(cUf;pwb!aY=PufeB;$HHBLRRn#C*5Y1WHO*B>j8cDYfIKyAZ_v%qD;h3*_qM8H@5UGd#LIx5@be{o`M};i`AP~1qS9fjc4EuhG#q$p^*LiOtv@s+_~m%w)qNLaU4N`YX2321U9U-?xR(Ls`kwS3(E&@<qw14b+AfmpOBc{LTj?rLt}hek`^dBl=n6aP{c|e>n7ei=utC5`xv9$6758B!jfJ13t?)}~LZW8=z`LpX(7bZQO7dPP)?_6~DnrLyEFTz-Q;E~4ypblEL6yr12bui9@B)l0G^nl$GQMTDi(%ju$+lOLM>ByXF}n4{=nw?qtXijQQDXoATxin-SOE`cb0jjCC&w3dX~-HfVXGtoM}*T;mwermy8onMyUi2xp8wz@sHq2$N$`3Zj}NQ<k(~Z^hVt<r24&@E&&J)<nWmG$`*eR^>$_0@8VQZgNgnNJCyNqs#~QI!3{niQIHpfi`nVm!;5azEl~ky1zRu8>Tnj?YJBczUt~RDhlY?eGX-Z+yv=qKZ7%2w{P|TKCgPZ?Y3VnXtYi>;U73s0Xyo~W~er18tU-qdlbK3}(ZhGxN|3qvIy^*C(^&czYsj@1RM;1>4=$#!0@G7s<3@A|K?%FjiR(S*9t9RWjH#rDQf+DH{e4@_M6S|hxVtiO^x$rKATzxCb=ALSaP4plJgs_35Wv6f}Tp8dk)rU!t^&r>-g)#zpZWOBEMF;P!CmM6o<x)H8B!>DjyMg`Gr;CzXn!{}4&GO_O+_qjba_230r`0z=<QTMOb?%~WdahptiJKR^p#97H<qPg|6;bd|T2gM5pg_cT1$k#Os?Mm1>C9gf*$i06=7<gTOCmgPOX{PG69myb>-Xdcb0xFKgnRDz=ENN3(AqVy4vfVkCyu_VYW8OI>kD69X^>uYCXBr*PfkYzs!)*)Q5whab|N$)bO;rc(oER7bx|dgH1GZAW!$kaBhFRop{?{_G<T`*O0#j+pkX30J9t-;7f6Gt!&d4bCWmG;EOh}ZM6@R?jD3E1-cEC==6A(=s!DICG90*m*-{RtBIhuYGG}~RC)NPqCB$rH`@=Muzn#IX+3T|!<>t{GS-@hdIvLPaxr!OxJB8>!a$(D!UnT$_A#lPuokDfnN$7?u#|hSbD=2qnu*?+tpMpu6S%4;SOs$@0_06!NU*ISMFJO+iHV4IeaOWGkEfR5mM^8F3_){AwU=#z)_~b=;6Dm^~7ZSF1B~p=vmp01^lV3o2eNCaezDAEr6>lz%P9*GkFwQl_sub(ZoYbK&=9M{vn+l5Zu0c_QY41-?V1b!Om_2*AJtZI62vf)EO2+Ir*4S1an#WrG)zmKSr9K?Jk?xp@luYl%eelvm|D2Lb!?dAe?UI!&E!uXg)JwL|i=5J9)^p`sg!{mBNNuBFCl4kUA>_$t!^!A+XF|VHBjNdYKfNQL>f`yL3JXqW_j`1sO0|HkV3^1FyfkZ{HkS-@xXw2$4KLVHJ)r0eg$$~3Q^0NSflue1^U~Kc^M~Ifd)P>US7U^F!}G<1+*>$?88hKZ$XMu%y`T~`Ra`4%_9Zzp4KZEKMNQ>OJOY9SeVYQfmd;lp0A?j|R$B#ruWo%I8~QAl8bSVCmNU|Q4(f*r3=#3V@HDBt=H2=EAp?FgMKM}tc5$kgmbE051CuVsQLb9MDyrD{a(wEdclLxmLdkNU@<sG2)8lo&$H;53?<8`oo#Vq9Eac-8-yxR>Ergns$!`^#A7)}^DW)e*i$5Ild1T?gK$}XS4rN&ycF77^+X)?INg`$_6vTfQDJY`^sSa2~-dcb<<!D@s_r&!WI#tH<Ax0;}?PKOZWZE$Tefi_;2^hetnjrxGvV4c`Ak^>E4Tx;A80SP0Ime{;#0fb(XCcp!#R7%@oPHLJJ>|$U+R=^oCHcTB<xf@{iNzvKhVK$rimaB6j2d}K=rqW@doOzZ=i3K(`941TwZ*1G=_b_DipRky3OA0~b9#ZQW^Hm-#kivm6&0h+HGlbpUAGA84VU@;;(SA%kaU(}6l=-))Qx<Q;VCjg2}D<N&`}{5ot9-IyS0Bq3l7;0m!qWoA1nUvPYwui3JjY?I;Xp9k9t#?y`k@iDo=(!N|7Vgi*%D;GT>C4Jkbd}F~Y-bVn+BX6I^tf+$`alNjWNcCC)EjuJP{1bBz7~eNxru3{l1KCd2YV)(Uk*eOQ06>*+8M1lr*Yb=s+X%b7v%t}qQk_pO!2+OH-;Hj(x{jAnf!y1uu<d^{o=E&rf#qQ9fC;c~(MqLgonrKv<W?nSotIubicnjnse;9<w5=8>m~jw76(dhn$YMzn${?f;pnHvCOnl8<({QPTEdYwhc{kjzA*aU?SkvN~HDsStx&_!TruJtC-DMbQQGsmEJQ>4cy=;Yo^oQG_~=lNIBo)P<pvv>>H~WYCz%c}%7t?5K4DYSMR-+SS()H5fRfi5cbVH^C0~LyQ+V1m!Btm^PrF7GEVf=x1EpBc<H8;@*M;Sv7X%TRqNh5`jWsf(!%Pop~3Qv;7l{ZKeE#tF|*cpu+*w6`uk9z1gxY2J9pHn<Tqw=y{|x+Yc5o5PaXUUn<xPc<E;6hg6T*6J=VS1;@U^5NlsK!qksMadziyTBb${adj(?0%A)GKJA{N;xgZy;|ac(=P{7{)Sal=`pXFZylFG#28Ouw0Rr40(AK~iR`jsUKu5-WOGX3S>GH}5v=amh4SP+jl<sM|Af9PO$**{DNR9+FfZ*VFM=&8W#j=JKsLM!v=DC1M`HzA}pmh;9luRiId!5fYl0^WTM_2uqSR6!hO6Yc~_3+DLRHptIX;c}S!vA)Lf81w-D<V|>W8M!Fkl_zE@hd>+h(5PHU+-TcG|+3V6FYO+HmM+>y}NNr-7FuVHcpwvTQUSnf{BGU1|Q$k#>l9=202QPdoMwL|LNnM21{5g9-xz;F<iq5o7|g>4X30T?dUKirK3To`jrTPk{GQb7=$LVlk<ofPpnT_p*rIm<#SUAc83s8!`lZUc?(3m-;WL9`2GDAVvKPq`ejtGOVEsI{uJFPVQ(uRK)$Fv0$CmJCqGh-YgwLY65>QzF7^xB4YSga<auAW=|*95*P2yc2@Nyxu20IiPAM{#CFJv6cBZl34b~F?28z;8OU=7k1)wE|sLg^>(o0@6K|(MEbH2T&uqSrOmmOsIjtU#G%AZ*cG1VGq2>R-vQxq%$NSqjZIt<6e)T|aa^ZEI&hv!3t9+!g0$g)D|etsbi8z^kxgR6UiA|$*&mCCkg3>Zn8J$Zxc64(&{-lbwJ`qGzLncw?0jskt!2`kN;0g-Md!4f-K_R!n{QT=^DisWqyW4_1a(E3Q3eHKdYg{>^%LDIIoMseAqbce;%00A~*)bd1bE6F1EZkoe&pJ(G8;zvl4O90;Zz?%3VKZpUJ1i*-<SOB8U%B5TxfVHBepEHo_MnT?ZAD&+xNFRS<le}PF;)qG4Ej``HLZVyw16c`2Vj@1UOMP_>VALimCav5vf0?Q`#eNE8f9W7xNB4WW!57O|iIVDsLKbLBshrRW3t;n1rC9dMIIhzK=9Q^2{#Y!CcL)T4w%H)}4Rk~{C1L&{ld8oN4_tA8Ig7BIaZWA}_tNbf=g*eq5zsqW^rfLHP?Ox!h=>DGfM>;rsu@%}w%uh3hO^z#<2aYLhw0gd>e+_8vy>*Ekj@8^7n!P6hcPj2^!e8yg6ta*?v^KCnidr+Xpm+);>)p~zwYJ7Yw%u9g__UMn!%Z4lDi#^;MR%ut2qz4kGCCm#BHq51-fN^U*PmQby|T$`51nj0eG&H*nW7!{;Z<>AmkmAmK9dDx5jD&229YM1&MxoiHRb7b?3$<WFveB@T2i=OSo{KX~JVgK(tr94W)x&q6Uj~jdn&$zq==nap_>FY-+@_=z~Noc=dsmO-i!%Aw*o8<Q=VV>5fwP;=|P4mqMaEsR1dJ#ltRAWmgWp9Sd}mlR?J!`!a3YkK&u+RS2&bB~2{Q_<EN*ZsKtjWEjC6NL)mnsdWUa4@_DAIS+2$<~ya;RCuWahf21?euQecn7&mR=Fs+&w>d(>?zzX*e9-|qPOd}$7`K@WG+rn_f}dL=QP#5jgWs2`8ka9Xy%8?px^YWx21TG-6Br*a_NLSsu|TzG)ut)qe(0%01>krbFu1k^sGwCDAqmj;Pw<?_qcDI*v-Dvhfodgm&J;kU%Sa7uF8GgoJ`jwaw2|p4+Ah6H0;^1cRJUFalKdRCaSf5jSb_{ye@BWJ%Z?Ms{ene=z{LxN<)#FaJd>d?v%l7Z;!ZHx!)bAbp}EX-qka4pjk>E|dfowBw*^AKq%Ps1f5g{GVd&glGFW`N`-cC-jf1=0CK(po(kLt?@7YLZi?9z^N;3sN{t<YLv&yCl9kQmw`F^M9oT%1-wZ6Qx-Y+V;X<qnQtu+?_51bH3yO+U+!}zAhiuJ_v;Vqk(pH8ezz^P3v7o!8XFyQk5dp!a$l9iYhgdPNqfJuh`hQkqiK%!A&3CRkfEEu>fTH)?xoUk*M87n5QB2W8uf6CtJ+)8#7Kr&1_lUDJ(8n3IC^^k-bJpsKW<tyIqGZ@i3X6hdXm}ovD7!$qY;KmE(ao}>HPX?fL4$ti(?%~KJiL_8Aw-xUHmD!MqLWuoSR$`}bXAYO7znKsIuFa+iD~4E-XVS(RWnx?^56WEuR7ip<g3qNNEqmN*07WJWXPacDI?%v~CEnJ(-PnKbzYdr5a@+=!35V?8K+b;h%FFW<Qzs?|Ev{?Ri}xe-5?*rdXAq>WhRsw$ik)OOQZlRaKgrRufXCbz|4Fzrs<>0>C*B_J%@iqPfHd?hn3;r#OV5a4(~m!ooP8^m`a;YlOt<Pp7j{SND|9YK?8x~QsVAa(c+blCX7Gz?589j%8J5K$LCW!$aS8p8eUp5R$BEEeQ1<lx4E9_c?Y#oDFeIa8+f^a<7d@J6jrd?lwPO5{0GSHIBk$7K$$&ic1>7YI9Ht6Y-vCs4S6uxGR6GH|#W*o?nS~>LINV5eY`8|1@U>hySQ2?Yk`~A>D2=!N0N|kM7j&v#yB*ReFa#m}Qy+AbI1JGOs9#WL{<I?2={0`NpzJsrY!wbZ28DR(3UhwCJFSHTuaYj$RlXJB)Mn2acJ}OB6~?FPs{EJstYAAqF-BQ7xBwOr4Z8v)w~Vo&r>ss#HN$QYK(bUH9JZp`TeK`HQ5k3>rC<5W0EF=9J9$Up(o*M1W;Wm?Ez;JI2<aoP!AF&izYQP^(o6%!{P*#!52&Q#Y0sd5zJXQk*f^rwTsx(pGrgtMt_GAwys5xEbg<?vq_L)@sZx+@J;tdS|D$>3sA#oA0%;d1b8T(cCr&J;JjdHPVHsP+&dC%@C=AE|R`ro6GaZx=N;38Ya2R3ulJZ(Nfk@(9a-f<e0For9>on1?lY@!(XtI4XUuPB)U7i>I{0y>z3oGZPEq5U4>q+MzT{4kf79GU?1a6z@V4eFU188Fa+9k3?ElY+XM*%}v20<jiL<{3F6+r>kRkldx3-?ow;uFFkYvK|$tc9myw~5?sg}tn~cu3c8MTlU|HzGHT_jq9jQ4FlYsx8oI1Mq<J2V(b!tlxf*;cG{gXRiKv?Is<18Bci`c-SvhP~X?dn+IAzTGJ%ue|VF;PG6HjVi;@ZcBgE-B|_(l45D)Z<v}MXA9FdD<b5A~-3!(^A|qlU7=$p#S$6gTtAiO%Filk*H<LG;yC@IF<V#VVmWj_P$iqjK3t%?!Sw#ksw<eg};w39*H8_^q7N$UF{~O2K=W+^&T`ozf@>lzOVw*r0;b*c=hH;dWR6x-KPbqf+TGOgWm~iC06=`HugXVcEJzGvqw)it=wOF+owU|YMqq_C201-^^7ieCVKB2H=8%a0|y73l-#hM@=Oi|P7`JpwQa4dEX8W3@Ce4t+^{XgTw3hs;i3q8Y3W~c_Thf!ZAj@u!Oyh$`lt9)h|e_Ow-z*_9WM#UqOeedh(sk;G<n^`NVUMp>;<g-BS7*9*@gKGv8UX?UoVYk8q46PT<J9n$}stj2_lX#hW%Jh2dnmfUL_oi2KbSQ^v&Ej1cb4D&9i*{zoPc@@sB;;R5wp(3TBm@YJb7~&Y2Zgg7|4&e{{BJq+a}8UuZ-C|#bDdTS(BcL*p1?oQ8m8bldYJ9r4^v(=W=k0gn=M*KNRZGEf$rO4+g8w;>9S9BuP@#o<nol@qa06GV;!E3ze)#%%p#UoicEJmNZ*Kjfd0aqEoDEI&3Bi=%NW!C9x$G|Bs0n%N?lz$3os|o6u7O8;h`C-qCVvSjs(Dmv=%Yw*e}WaVV#cwbBam@n!q3bzRt|mRDWCxm!`l=X$?uEP3^G8^R$EI8AyZlgpwG?=@w!`2$Y`WcU<_!LjQaV3qV7I!({=v%nFQW?bQfS5q(PRhGvwF1l^dt&Xdq473Xh}8)K*`=X#dyRGxTR`tq@L1Mx>m5_z01s61`(&98i<=A-`3#NMVbcIsZx9G0O3B+ur<SQpRtkV9{bVuONX^*V&nbUtc&5~TU`Nt-;;SO-NvLJ$AdS`z~Sx*}l6IrGW*wO`yy2_wpRAT{ARvB6(Fh!AAYI_pD4TNUQZRO$*qrC30wcxG?=G2jAD5*E|WZAVUd5pFwFw3k35&{fFzN3uUrU5X<i&0!pemUEb<!uW~|;D((^lxT=%SO7RUx{QV%UhGf!i4T-~)98&INKutSN0VgQDCDisB|~a~Vz^+5i&~orBcFVXI_3y&krmG|Vq2L@pkDY&V<8EPF^ekASB}$-^{d7dM!FlOsiXqxX}j9#IQthGDU%mS2g;m0p2g{$1a1C*RTL6<3qk-BWh9Cn8w3?$=U^7nXQBrV5oEw9lcS_F!+eija>0&MtxnaDtt50^9fJzN-|Wv~PSXnH62VNuKhM`~`WWRO`+QA$o!XNrg(&p@tMP#N`Ki1+e*N2D-uf??f@|#uGKp4)&nC)c^cYaFV6_c;Z}|9GHw}fyYN5n_zigr^Vr<x16lxwSuZzZkrm6B9H3YdP0u<1A97ro79;FcTgxco8Ge_5t<OQHIc?hQ%v<HFUoxn&_UhtxIa*=Y2&sW~x1!)5a@V)_#(Z`?O0zRJ+W6F|b9IOTKuuLZ~t)(;zst)dnYdH5*sH1+5XT>&6Gb8XN3ZVsyHCc@^7FEP($KOG9yNEy-td0Vu42QoOz;43+5=>eB7Bjq)F-;qhZmz6V$pD7Y$y7H_Xf!%6Net-o-<P70G14J;m3Hy~x`l|m+%&2w7*)uorc}$_T^l(dCXQfvn`|6hM986WQgL#7IXTY>bv)fxaf;QBGLh~IEMbbM44~=m{Z$643~CH95WgqRYlZRAS>z*`eQ{xY%W?BX9T5*$spvW!GP}RJ$rkL6q?M<!zrr}4*O0%3TuX-AlV3y7jlKSgri5Y0e-Lkx8!HZwF;$(IOv_!-gdZgVV`VVd!wie0WRIkMT|H_+9wQi3026e5Tmp|KzD@z9=YLFBW~)tRR?@w$H!keWFhxLILx|b<<hGgJD*Q#B8m;iiF?=ju+*@)K;3Ys^u&LsaM2wo!EE8kpBr&#UH#^%jOnuRT`W3)eSLXyTI*IbK77CB>F4mgw7{sb1zNHVI^R$p&i4tR9<_1icEl9FlH_5OiPUsJtbWLJw>w~uoO|ax3T@GxB2l5`-lJ{`qf&P%DMd~x=E<a2qu4fYFO0f)|Lc%XlAcPDsY$&1K1dfG6$9hXJ>wzpr@Ue6}tP&ad(Eat9l>7@6W3P{F8D(3xt{*Vf?w<3xv}lwSUl|#g{VVW~Z#(YFe0?^hTQxPh_3=F);{PYA{5C4Q8`UGhgD;zO;CK^I;bxz3bPScGrIwJUzkTvb`3YI_*OfUK(<q$06#X_{2d0&y86@ucGzcoXF(9}B!_Io7riO>u<H4TDy9etE8}`Emsc*X`5jThy*@!!NM(fZ*XPyA(=d;X%CdMFuC<eTU30)fH=G2Xw;O&_ZZj}@!FY0y-$Ait@aB?0F^~e<Z1rR8ce}EJ;Eh#eO{a#IN@?v})LT{fS?bb@q7R9%+|Lp=jF}}U|G~YP|K^0_<ZKkdn{_^VVs|x<?^!S{_bWVC}z#Vl^&;CeFR5^Nux29xjIZDKrRx50%3_+RVbd}Vvd)iS?&2d(pNc{_C0Hjd?su=-4*?Oc%K)C3#sJ@?8VLn}0*~-HdxH%jc%HYzuG)nE{C*PEd`HBncUh;2~fE7nE4f%vO7DlNsTUYzo3^OE&r_w<zY|wUy1vD^1cvD~%wR`U*d{)Jty{+2)akY(uQO`jMdeVBZVXINW(%U&pz|B>8TJaa~`<SB!2F^o{f|~V&aku{%l_i8|p-#;tQoOei6=EL?chO=eB^RI4o)J{FML<t4JPC?dVZYtjzO?O#EII_%{i)KacWcon$|u@E>wg_za#G9{t+0A~X1@#|^o-OwQw*i8jYks(Q=jn~;ko}=j@X6f&(OIBde#=FR<MD`ri+9KR}%-t=;rBaP^BU)E5>|p96DP_OdW1F*+0hLcM`kkL0D%<$5G3{4nk|RMonQiLL9e5F><|;UV11ek_~q1-h56_1*Y~=pQOYr<~`9yQaGQHK}3=v6&u#K?e3%j+NdJ|tv2PEd3W<`f!%&*OK&WMeqjH=0YT9f@G8NAYiXPrNU1cZqmM4?^;RRF{-xgxy>d&Q@3~Oqtw4dH*AYHI&64S1TR}F_SZ6w;gQlr`BBAL)szMyk!mgVjwXJLOnspQ#N?W##icT0k<Tp{5$UE?GoD({5m4~bobr>V8%>xWfUyTk~!MHM%2=X|bf%M^wW_su5*p&$ABAiL;?9CU!C#nunYKW=FD2W6oL!6MK9v@;)(T!@G_o)Hfu@JbfVGGFOLESid_fdv%at2j<^ot2>*R7B?SPs$Dq0+d7&LQ+4^~VfZZ6%d~Cb&saK8NyV71&EDcMA!|rV0e*>23D%MPXIG;!~-D0cMlVW09>F-jOY+CLcDf&xhKBmfQ9kaB(!11elpL_@O>b`>=>VsCeOI5A;_n^~wu=SIIy&)I*58N36i=IMm`R=WY8>{*%swG5R}lKF)wg1sm*^_jzK`y9@?(s9M{DLj*(s%Yn4e@s?qj10+T(Sklc{O9MrFQ$Fb|v13<s*Pp#2$3-I&eHe<fVAmO1QOf#jg<{r!$!Lna10VHDJ5q%9T}i!dMSwEq9Ki>N)c}O62jJI4Vzzgy;;OpfnuKk&s-65O;uMOl(LC<AL_urzhF$j=U@rEvt!Y0Qpf?C$I=_zQ0Oo4`-XgE8K6XMzM?2p<RPwmxds?8zx|^P!HdS`0xXUlBa-GRMFENLEo~r1Y(*11SY{3O}pKQbyp*q^RgME=Z(3l=(EvjlADS!sEAIKhlLSCts@+6<D&-`LFsn_Dntszy&xEZ8N%v@vE2lDI$xuy`PUa$o$YUf_5fj>({=<J@QLueV3hC~w1|A}OMi;4rO#E~1BSFlV1=eq8d(n>E`sBs804M@VN<SomG*t?I?A=7TD>2lGaD`Ex7RpRQk?Fh`1eAwEmG=tc%)oYAN%dJ3(N}$C;gO#MEx?1rLq*fjdz4-et<7%ap9(n!|>YK#?GIv52rp!a43B00?MZDs~S-*13IU}msN~#(vow%vuA)L4%XO3N<rbS348X5h8W08rAnhlcvfU40YY_l{vS60gVPf(gI6>V37_?^=3ORG$3j}gn}-Rz3yv&KD;U1b#McduNL2$(OAAk^BJBtD8C?iP}{jm)MBQ+J3YOR)qBRpMs_x56f^Hz;ySkG-7KV(}q<BXNZ<_py0eSm&5pJuA*jwmfY?#=)EBilD|Ajt4p5ZLq17K^nNWZ=SgNVgdw_e&t(Tk%)Q_?|?e*JCYF8CeiY=Q^5N~<YplnU<SZAiQ?^7wDpKuGnx;$gJA91`9OKXW(V$D6LCQOOHD$(>wOM0r8VEQ%*~+)4+4JB+iz37empN~OMf>67WIjUp019gCBA|X|CHxXLG38n3ITQJ-kM{3BV_&!x_LFM7*ft_`8e7OXAwOW7rglEHm&oe0*vN3@uCAsXCzF0!e=3yq#S?SGx?%g=GsEc$c2W~3|1(wb?C?y^90C+P8l6c)1o$_OgY0fO5R4*{1XM{S`jU=`Vzm|DH`DklfY)BP@3{{kL1@l1xArf<iN4_+XUZN?}<@(XM!>?=jl8_npFJ9xEw32*HEaMei_UWV=TEXaLd3Wyx#$}h?-(rfUq#h0^w;+T^=$w&X`o2QV%jeBIuP&Mwk0~kyYX&<(|sr^0)-r{Xb3Opa<)Es)x4*gFV>0C6u#Q4{~C=VksK!CzZ|Srsod6%-0=ko6Id`9(FF~h0EWm%4rg-YoU_yEDglkPGH>%5s#CikSD!w2nS2aUTF`h8@k%ZR%R`r6Mi_jWt~7l3V#b7dLg)%h!)TW3|Q@ujs(A)9U|a-6v{C{ld{Kib%BRUH_{r8M(iY7Fl~QoD)U#`$yu-;iE1~2X3|!qz_Q?TN)?C7-fo!V6%3x}JH35fjNP!fb9=7NtYb_&EnH+6XG5sHMQwHr4(!OCLjr19Z;Bz+XTI8HE?noTFjNiJGb6z&FpsVyumTXM3?m?n%IgU5XdbGK$jx$wL){>S-Ph`oO5AD8{5z9}0DkRMNvY>IL9w&rEHaFeSR@`ga$eG0@luJ$vcn2$BXEl1wo43hHkV=QVhy4CuL3l7EWh>z-1*_A>>qg}6cGS-52+XE*#+Jq_7+Pxw~nM|aI4X<?Y5CDT+SDJR=|aT7k-T1bDbt#C>d6R+k&m%YjN(vf;9f}sQwOUHnf<-JK!~8U^3XiiDG2mKjLJ){Uzvvdb#Xx9?XuBDI7-m>kEfWQEv?N^1DYC$Kcf`Jxe1q0h1$ayHnq!9$#$TAV}c;aC+hZM((?@(UxlJxG0u|KwqS96;u`cC7_vx8ks#q%OP8!jnkZ0l{0Szg@wg0=KDDhROpae-Zz%{m4?V8({s$m%G?1hRc80Ou1j>|kr^dHQ$oz-s@x$*L=lqKG{!1JhQqZ53(8ybW5U!r6V(_{K$Ezj831n_a#rL7%X_Hpq%p~}?2YCl6sx2lRNd)$Tx%__yL}0w+XdbPU$x>Rsg_&G`+E)q-xz3J)Vdf^NTfbI@T)jsT1roZ{&P{@oRpjpli3@F0~@_54q(^Gi;q{y2KYV+nncoh2E3Gnp3$UH&t_Eli<;8?p%i0Oj?A5dsnW0o<j=C=&Q0|<lHH-`vl&U?m`l~E*vwWb<(sT~aem&eyUQW8+^8z}7$P7)<ei%^gr$as2-nrrN@Z19A~z8=@1|z#_<FfOb(*weG7ATIg%xa<@otRgOn?E_7R1K>_;=P~9_T9iJY~#DG<WgW=rlnO@sI%fP@bH~MIGA={g2v>i^)=pkb)JgtOcEF;o~8?nyK!cg^_s#yeYUXPJe~~*UvFz+>B*I1%<csP7;h|H>3JCTFp}0PR&WF@^fRHOTDDh2ET*{N47+E8}nTpL<{u@%Tk;9dE5II<{UUh*Ki+QbIYXbJnec6Mj^@}(<0yTsH?9QgI{5>O<c5?4v!m#FCt)QI=AvJNs7n?hwa4hH&JERJN0G6o)-LUf9g<U5xcOS_A^^@*y1GW7~;K$6ZVWy2@8=;;~p8i*zICtMkMU)>Q0`@%g*t+Vg@JPm$8Rz+oP-^$e$3{Ot6+slm{Sy%Rl>zK=X_G(qaCP5jn-gKg3KFn0&^pn6fECG}&f68^;soTM`(k^`Vi0Vg&2E^nw{gDB?|1=OK;Y%fpBrsRD^i4_F1kegvXR5ITTybe$3~jPED_k~$|jCW8<WkA}UI53sH07lggK-hyk7BqCCPHs8s}_3dGQKZgCgU{<^ejChGtPa2Fmi1w8)vil4`7^iO{^+xYZ4H-uvl^2>L;sl`c@g@!M9>C(wJ}|yZUX<;Hg+v3G=s>Pp9|F<?F?!*?8@rCRTh?J&{1qG7Su7LaoG)$sXWe*W(34GD<li;FfwUD_-E4R;wPs)5>-~&Quj!0XXj5Bnt=_v=lDlx0E7Zi6bIM$*J@aM90jV%uUWWCTPO>7QIZ%*Rxi?5A{OP)uvpm!6bUjs`?yj+K0>%8~U98?C#f;LTG>+IV>*VJB*EdI|BmBHFVv9LM1!W}7N~ngr1$9I}-Am@n!Gu!v!u1kuDwqV0(m-jbsyOV%VkvOPeAaY{3-i<j3{f8%89iMnkA@(?bhFlRMa!_B0ZFIl>2@CERAxD%*Pq6&sj(^k@hX6piS~f9-8qw(19d`?x4oDElJpUBDg@Adv8xUivh?xW%a1Se=sTdNz-R+I>gnlDO2A&!o{eb#N$SqJ#8PC3E(8F|>7cVad7=Rul#SU|jO4BG^${+)u>oboMj>r~e7!PDn;&wBeH+)e@n^@ji6agNbc_I2y{shQSmluRs0q^8Pi-1B{2CA%;|JN4xhbjSzI=-Z5XKk|G5i9x0Kfo@0HsoiVi*~N4ULf&HZfXnG_hVmKnVtfbt7Y2?-)P()ntZ#X-psEx3ZeGr^535S?X$@EOYTHTgU8|reluftxF$h|1Tg=otO*H4gs}ECk!n&wGl=q2o%d}sdx>nHLBJcxUhKdvPqHWtrGj7K1!^F@l5Z-R8@!qn$@97rBbFEz+@=a0je%8EG$+96IrTx6o~-jqk14HRUit`Gl5h+-iNdyksb+2gq>Q}GHJRWM->iP>wa}_?_QZDHcym|r7*3B%%y{2>|$E4TA0t{rkr)UV_PjWt%C^DI#mZ8hiY9e6`6{J;;lSa8(~UDNEPOZT&8*gl;)Hv!B{XoX--N3oJbfGg5U$dybKccNFow$p{SRU0s$gZr~+B<i9D}_#B=IYBZL^4SR;~wOzFK46*8Sj006A23IQo0S*vh)aFzlW?4nb#i3~+D5hz(D!#?Z8KA$Q81HfU!*>KjyfwNf`j>Cop!zMVFODP)qfEv^o89KNcHt)B#imknSR!#2ZTz9`VUR`c&jahk<GuNG6>$cVJ&DEyN+nW2aIri(S)6d6MXLjD^ZvN|ynd(BG#QYCO^velC&~IePYE3n+YO*U=b9C8ALdRVWmgfE5&cwI<tE&6&UT0+YoK(b@E6Zu;%1U<!7G}P(ExM;mhWqKBy&bx&pUKXRti5^nyVbhw@f(}-)P|0~i0PX1YE4eVVoYRA!A=4Qb@_cAZZChsUS4$0%jvioThr<Cf41xOZQ0ISw|?JU&c^n3$nCprb8p|6{_HkW6P<I;WxsQd$!@#x9UZ!}dS*JyPgIxKj;&vf-L8&z-{WzfP^g78#O?XGNAI|1h5x+cx|-{@&>G}OAT=GOH%*a}7@+%lc!D0h`B~P_=61y^NW92lMI%z7d5H$A3EE2bs;+!#OUND(bK-raW=Ma;xaZ=9s1XwWqO(fhED6w`i=$23b+IR)Rt($jIj%ud87E}Z|GSIN?C1^T|56cf@NA%o_gPqrraJ-al4O{T8g#a-OjF}0)D;Xg2=A65%ptkooy{ZVG~gv@QSj1Yt@ssWAg4Ag1y=H^sRJk>nV^LJ;_~(&1@bx|%+8z=8RIoFf(k-Xyk1TH)|eprDiK!!p*k#|C>=yL^5GhQfZHoXoZAT${<9Jhzw{%_w}NKiQtgw&23gv&J`|MkenfVV1Z~dikQT)u{M~?cRpZZ7V^13QVh>SdjqjeM-qY@0Hq9;;(ZEB)#2PC8q&>U;UTm50j_Av~CofUIHL5|{t)#o#wv4j?Enwx~;^BD(5nT8>peIin4T|KI=oBdyzZhO3WhDjOTAgOku;T%ZHXkJRm<YYw;<Vpl&&I$TXedm9pWL_Mwc&`zRiA(_{neHmi_x14HX5qqgvowMjwFHTA2)OfyXk);>{wfnEycyLBz8Uc_yhOJ!8?WmMmxq|#hABCyX6P+5(38suWJEX);`@@7g==eAS=JG-zjw{B!7o?GEGB;7*V)%e{IQ(%JvfS6IKw{Q)3r`r4;`pvaKR1AKce}_PYO7OBgh%X-J)}<G;rGmJiL|$8V2jEb1Zv#FxeT`jIZCSW0PI;Xu>&QCd6%o{~b-zhBA)nW7@@7LGWAiq9ywff=2W{wRt%Bt+BY#6r<}WTI)K?TPp@@Z|1I0v{qDiqXxn(+w6nAR<Ot)<@uMvVaWRTrqc(mJ+R+NFS|PJJ^<ldmCO+GV>w`l~NDqFrVR-jmieSqM%qusAPy}u*yxH6@?2?fBTPu>nLi=+@Kc@ErV1RSk7qYE^n=gFhCTGr+A<F2@n+&yA*G;fYBY&<DHCwP3Td0-9sd#<&dgxzeK52I7Hi^2#b#?rGK*^PnTN-$#v$&DnW{DK}y~$&%N!)=o^5KfK(W;5nUBX>p~IIr6Il)_Y_b#j=_f``!=0X^U>rp->eojw1s)9O|^xwCsi1s<hH(3o*^t_R17J|6_l~hB^SMdyXdo4=rw3*#QGl<_a8~lgi0k@hr)ot817%!7=t-HV+l}=n5V`m^VL)|x`Zb!wo-GL$WuWJHWhW<S(S7*pu-7F7B#GI`FGktz)HWU{vd<|<A!Mso+Ek_3OC<F(HE@Fjpt;xCX)Tc=u{kCo5*~Xv{oefO7W2$81}v(kD`*ia~cJP-_iIe-n##obYRaJ6fOeqx~Aldl*I9!Z2O=Sn&7YVf4xZx16YPt7bi{1ORK3QM_bnyAFjDL3NZ<X5uGDdQ<(~;72u3MacGS;KR}_;jJHZLsB$|0TdT(=g3uz+S;`d=$v+Kk#cEN(yHm8xL+;rEnYPXVOR{}tU(J+qK{pNhwHk_+M9ci0pakdwi$3Y$mnIRiYP&(|cpyaBa;->_fwX7)ql4GrjxRSPKDP<YsFJsV?34*cuKG8wF^4W_W?2n6p;rwXndiE>;0avNl`gH8XbqtPRg2)P)G5{!>cYhP&T#tS+soKskd9`-JRx5MmeDhIVdKMTrL16$%BzlEHuFOwKaaeD;2>{YJ@49rGp4a}DmK5`{rPO?3W#Lv4==04iTd+;2kX6UoNg{05u)6(V4KbMeKOyim+|}wIx6XNZB#As4GWdT5-_E|3h|>HhzmTb6iL4@wHu+-@!>!H<H7MR+|3XC3&AFDb153c70_W?b&8R}S@oNm9ZiZ416|NuEOorDqgb<*lVc=wO9~E8l8!|<Lt%OD*7*j&UKmRG4JgL?j4YSUCTaPyFvJ5uE48FXbPoC}BHY*jPaE?FsMx^6SisHo2;m8$UF{i#GRC_0<!emd!yMhq5#+T6-O*Y}k%R*h{w&!`zJB((8{-!q&dyi#EH-i-ZPyzct_v42`y>Jn@{1aDKziVW`&m?;HKfU^`yoFdA>21ysnu=a=SusWQuII@hJ?iR!%V`9icF0^1@A`RnCn5LDwMYG3DMKe&eC>oJ3gz^&|@7n+B#IWH-|sz)AtpZuK&zq_>^N7c$PY>gmU+Cc6CEi(@M&Hz{i(Sb$3D)HN}L{4gm^rfVa)pqfY|?tutA55%y-5f(a-;9xzwx2!aBT!R!bmh-1ZY%p{=21)0qq9&?m1#wCWROxF{O`lU<$mnsk`(3`3*e-SbbWDeXrYxpR-8#LRdRKo0+q|TPVVd(`7gUS4zO|?G2<?rS}7dsH+dHqU$>NpX$8=TpM;oe@flyi-Dg5Q=-8ArzrlcJ21dbbJv3TI^#JRq{cbF8jSa|G=Tw;QRBuNen8^#J;jpWZx6bOsR_sM%3z0-C*<0z8Pcx&hUKp2UnCnnglVgL4s&s80=RRF1dmm!|ka{`p?Oh=oJEugi+N2gA1qp$ZJ-bU8AFZ><Pd*Ml6n^57x-Z=?8-?c{ee5_4tD;kAk+W<c3g^|e#!Umkw=&l)A>XT*F2NGq!3xKxb?#segJ)sl^>U@criGsnZlJ4ae^4tFzm{ab*kfx#HBM|RhybqvWIhybc!Zp|Z)Ochpnb>is7^ColeC7m#osk5%`m+GQbM}+6tp75HgipFPLp&>Fyr6W}2RYlQ-sw^QG*4RoklY74mIXfLmkxtjoHd?4Ph>&Hlq*(X}p;D7a#bc;c;A<etGq(UcGN&YYN7A&V4WB6#B3Ptt*tz^dSJD%+`}pjLF$Zrm*SKFgf?C2Y^?h;4Jb?w)icW`EG^dTVy1YLP^%ZAn0_!fM>~3xm5U^k2EWV{H^t+B_&?IGp*)uk0)i~k-eu5u3A`kMjnUQb`L&DeR!`v9jP`nUq!Xk|>t6F3!$v}-;vM$TTKmo9Ss%Bs^G8T!zHBj~%_P|h%0A8{WPO<53v@RYj%aM7FDi**8Su0~tfj(NF#FoQiL6Zb`LEUPpRBeqK;W5=NVQL21T$KSpVk1NhI101<^rxD<YIF(O9lulX<m7kS*6J!)VWT-uhfivlRm%+MZx1S=i=k67kL(j7Rw;WZvEc4YodPn+W$G2j*b&`{Vzx`8LgM3-cipARV7*e>X?aRlSc3uq@cRPrq%Nk_uL~pbJ_%r8X3ryO`4S_eTqLOrq%unAiy^$*W`8RUx@W-oB-+bDCEgiH)3jv9<a9=*4K)ec3?K(*wbx}X9*4vO=3zvw`-CWi&hgda;SWe~*sB+jE(Qwf`m4_7mBNj)bw+U)Mxtfdz6CFRR2xOaE(f_~EwU{bG%NRI(tOY6)bg4mf_bUJ%nzuzojYw1f>%0J3MZfvd<z~}XAPWG&1XIJAbJt%Kqo8W{B&CvYIDfX$~$H*XAB#Ph3_+#i%8T6QOPCRzQMibe?dKEmC<dCXLZuK@h%?ji>qESJ-{tmNfYi_o6e_BGFuZbI5Pr2(Ey2s_PN?lC-!En?TjtFMt*7~mf9KI>LtOWK7)Tf-9~7bqdGAY-MeoZC(-0tQ575nfP7hZVK%j$NHLHH*A@pl9aXc%fp@h-hv}Fhe6Y;lIlaA-C&D6?f-d*eknk!hD<|>=Zj-aixujAk5eV@!N^nl$)>>qk3fiUkAz6f|TXP0#m(Mp>V$+FqSBpTcEbg*^xX>_;+nu{1%i=3q7%{4C2$)hOeyWYz24Ia(9WMjchM|@d1hzr0thSN5Xg~P7hVrBDN&|ej31a0`u`#Ey!_<7NbY8y=IS-g|`(yq{0!E7jI^<~ZpcpS+z39}cQtuph$bhF=#Uzw65Lp9*#!PrMh0)FP_d+G@1AvA8it%r#5$^Jd!TcZVtFCa_zylo}>PhBbji`A?%(5K-7cs)%&ebg2zqz{w>mudh-*yw|w*>)$m>w8><jWe)S}8<ZumE_9&Zb~p1@%q-Sho8=`vR{yuWeiOk)TW#RBgb5yD0ijCe%=uW8#Nfee0YU=+{(fMCXtff9;sCy*jy~-1RgQZNHKaOPC?-VVOt-KBMy)FfXmSC^={yf~^K1IkFq%RJ?H{@I6A)CaQ4YhxrLnEF1*tDm!4V{W}9AxpGco$u&FdvDMxdd18VJ+u#|9YBr)5)xn}vl3o!d`JF|-WzU&rq?@LLNMy=U9Ull)ig*vG6lgYneKDM@IQ1%5fZJr6Dh9?<#rW;6eRwuLk|cNtoZH})<z+d{&5qoT=Uu>4R<G|awiUUY@{FnBXR3;0HuRv|*Ca!2`Ni0i<xTfsYRjQ@|0G?Ici%meh2?+P6?y7`JT=D=>_{Qwu8Z1LGbFBN@I^Qt(C0)S35$*D6$S>}oJ7~`!LgV>FG5-zN-utBP|-#reTEHsDBI*zv4BZKdYaKF*@YWWoJEo68;s`iOwA{4e`lNGt~e<8HaDFGtf43>6z1L$gWHVK$Z=txEb~q_=chp=0t5Uhe(!yfK$N-01)mpOcyzPn^R8(VX1zF*RNzPii5FNp_52oVPt~p=xmV(u>Ee6SDqFpYyr>0?uTNFsoIGwoSXBCrxE}O)D6NLGow;>~WW?f8jUM~PnAM~apbp#z)N6TgVapfyBT5FsT*}1(ks`rKl7H1hF)xfI(@3?UkU_@_j(Bf}JSS#1u^FLtp~GjV9Q8UwPHc`GKFPSw6u>n$$!rf9ddN9=^9B3IoHjY5V9^ROZ`&0`EnNRy5mX%T3J4Qb16QML<%D(A3;HKJK0}a9HWRQUfxb=U`*BXhS{6bDQoMhQftY`pe}yxj91?m0fH;_%QG5L=$Eg^83n2j=uewWA%ugidnr{s2A(ir8z6t+pd_3(LCL+Mfv7D1dJ9SXZ!y+z!CQc!3t?e3kT{;PYT4WZO=G`KjvY@+|EG#D84lUrcz^JHT?)}s;0j3*%afhHU8L<#L*I)B98jQ#QD$%4D8-O>JbkG>HBGfVF0_YvkQ7L6gDJ4?2(ggJrc>!$!aRF7na*y8@-E8PY5qgwV$R*(B6Wel{xr#Ppw<uE$vSI)m1R!w0r6hro0t$dGK$#F@f-I)!lz92b`H)X!uIlTuJ^h#j5N>~kJ$on9@#+snMIRG+tI&gqm}*oP2h-^ggP7FxI#E%H5`8ONRQaBhJ@RuL41bV>lnezEQ9=uSvrnyDqI*y3ehJ&vWhdD|J_+g7rx8XP%18|5<5L!PtgAm`qRnQ$S9zmTK<y^lj)bc?ODy;=3@UzNGNblXoiSrdIuEHcT~Z9U`jl%IPdqfj9dXNXc>~arPTe1+Y=aw#k<tTUY+|0UjE$Cp1DVzq#m{=F=vh4(rx02uNPIC#QMykzYdQL=X;CTeg2HC_0Rve}U2RBM&&dh-P990>hUw!WDw&Fr*cF`f5&Y~GR%W!K5e=mj$F~ZGGbVSg6=P-xkwGC154OyoL>1&%6stqDxJe^xCRzIZk$vTOQkguRA>YIwRh$9prpzP85DDb*?lUdKl21vkPWg!)wltzdBBI+ZDxw(oQuKF%qZXA|*y1KT&E=!9zMAI_M{OHUM)ZizTNGnQsxFb${YA}$?@Yz4k?W-sD^^##&H7<>I;@;5Y|vQB))oYHN<ND^1*0yZSV~AJ9+I*1&5&c(oRMlLF%%YKG1lzzlfU+}l6nb+D4b9XO+%z!f}v1Q81+A7OsqNy*&*S!pPLM_CY_KpIHhf(^?m^c;ChQlbMO)svvG#g+TW&*I}}r1tdTmysD!a$H|5zOipdv<Cfe3t{!!*BZE7k=qn9O?M3jZQyLrdK7>@+|;SNkW)~G4N@R%$6(#fQSr!HDQJvPo$fX)T!!oG5r*w#f7YDnV@Vbnw^iatuYxh~SevME!P(snZx=cPz-DWTBpT>DaVnLqsUBai5%WNF>F)3~xv6zMIQlg6^C{xL)?)m+tl(k)@L(yivhm;IP$AqhC1%21T74GFD8;}I5vUmDNer|3bH&nTAH#N$}GA`y*v1ZPGTXN&efCW>2xqm;+c@}kFzmWA}$IK)=PF&FVY!&*to>^_%TBMJF`xgaHC=6*&LrczlIBhiLb5F$@Wpr9(6iHs_qjbutT_Ba)>sd*CNgeqb-MX8~Y6|wSk(ndN@zhb<MTf%pVeB6xir;ysx*>J_zT`z}pRkXNK2Aw4QYJ{s#W-`a9@#ax^5Ygla^)fQyvL2b4#=U+#W#ts5rJ~A`5!!4>#mAg7Cb1odAq|VanU^k6$8>c_57}`1O^~SCxFPNgNorX1suRn1Su#Va^Akw;cQ$5AuLwg?7kW;vcrz!O>CciGGt-#Nqr9|N6;DFK_HdgL@hRjt7adk9l%IX^?rM{YOB?A-4O`b_DyD0btmCTARrFcZJS1y`OszC6g~Tb{$gui~azm|~qOSc?GPMrTkf>~_=%JB%Jy;-gl06!Xf|+2X<V1<A0%8$9L{6VjMLjY2e_|5d8xaLGlk#+*bhb83t*-o2JBlh45oz1-(ixd}>_HQE9#b>TLP!mbh*na(HDt<@b!D=aH5j8*dt)`7Abwovj45eTO^|R?F|x}njVV{HBqqh0_gG{YH6sg-o{3HHo)CBP=7t9`qTdjyM3|acd3=R?(Cb9=B%$~%z70&pC5q=c<mILg(BoZ2jel0BHLI;gY9cF{64#sMrYnkF@H^3T>Lnash-9SkAi)o18f5Kdo|U=c#+1w!RW&*k!;sNeb<bF-iD`$dy}ti^TS7DuHF7r>Cm1u91?}}${feFRNSG8dCyi8_-fo-iSPW?gd>U^!(=m&wXO26OO!}8UvoLE*ttUIE#MZF*cuCBMjovqDBSudpXROMBsx&THWbSBYe|wRKb>fg^(P{f%GP4$jJ{x;{@mtJi#v+GWTL1=Ri2NYx%eHXBYH%VXWt9Gs$%`&3&SoAd1By<lq)YD3-Xvp|2{1??h~jaeYGPzNWP=S7N(-gqa1;)Uf)gQ$q#*zX00dAnG(;dE2;IbaX4{JmD*IEP#DibHW_w@0CD293tb9;3fGZ%cDy&>v6AzKnBXL?cEhg!T4aWn+Ce9CDB!7A7iglvq)APlkCDFI6V3E{8@{W*TOjde84K(UUt`*P;U{Lttn~7o@<omQYg0f+;EhEX0PFc})h0+a9E1HUW6*d%f;3NJ9tI&D%dOyS?gl)gXTeHd6omBT%X%1*D%yWzMQd<BqZx-#Csx222s*lB#SPx_$e_cYjouJ!#dxw69S9Nr9ZREA4+MVRJJ0chNdx{1xL^QYJFK}KP6CRhANBpk*cAW8;m3a)&XEfH{1;`p}xKl~`Ge!AWAiI<JOhG&rC{690c0$!SwmA7bm=F0glT&Ju^i|jUM|@v7e{S!^T>S6Rota9^JHufPpWPHe)uw>1RC#zSVMY%Z&!zbfPd=5wIKsMIKDvh7ojW0vj3dn!&2_qC)iNp?8*7&Z{AB=KU9ULy@O3y#Ij)|y(p&q(nqn-Ny-Si$H`*VrQDj9|zJf<Da3IJUJNdm-?IHl0symI}oUf-Z(}&~Y1at&gv#ZcE2aso5>#)fce+>`=l(?A+q<O^6;ISmlA%B%p%?u#tUc*#m`{1w62H4BYAw>f#PnJ02e-i*HJv+S4c3SkWDw36SYP@IA1-c)T;6z{<dzDF{jsCl4L+)X#>!JK|=H}r<g%*<y&@64@XL!J=QD<#e407cT8k;NJqss^j8egb`#$S6=nl1((;gOjK1J8H~a}lqOaizQE!M&_z{bLx%B<71t2+BMXTwcUJ;6z!IsB*6rAhD?ml=(EyMKSj@7|WQ@a@wL7H{HRdM*>0q5%rB%j|P%WqE*zb#I&2<RcDYptu29(;Gw^$b5vI@ZaYk9AhYZjd>mcYWIcR_XPyPiUT<Xx<f>WmX466V0y4GTBT4O5tewHEOZ<Axn`RyhoPJj}12TAlHFTspxo#w<l|WN|c;dA73n-URxfb$j=w#3_+1WO63q!5zflX9|6OL|0Qc1sR>OgfjHoPe4nPA&Q9pj2Z>(g@6bVy4@uPq~UqOlBEk%9(xOi$^Q8kSASm}G$RFRTB0EztSjP1M{td5;+@vvMZ7A%>uru-&5OVP-@|R@I@VOeu5`Y>v$7Q-yIVFpsWTxv{L2k<3|!SQT}y6gvx=sIunEc?W)L>zCcvu~KFx3%MPNq5Dg#K{zxLv}s&xivMCBFQ?l`Q?Eg~OA1{#>j>R~7r@1YIdc=ZKJ%$GTeB0<D~9-GjaTsYhXS`a56c7REte<H%tTR%*8OVF7!hBV=>*a*n-GD^r<T^{dt5dBXR96?>6`(*{E)5-KqUh|U|Lt;lmPOC3T0WRKsSDSq2J9{l5i7QGYdxAV-Jj@R+K^05j*W2fd0O=$O~VcO5nqB%*wPsySih{kMkZD-;e$y4ibQ8Ql}mnK~7o;OMDl;N#aw^+ObV#o4s>UiU&CAp@0k(^PrQkxvj%u*QUP&C*=bN_KmP!Bua=Ar)w*FnbDjEzb;AT4w52i_<*~6v!J&JAP8}?1;7OiPE*!8o63^f-~R4CJDt{30T7fuZxKA&u;Uva{qQ0z;LTi8QwivZ$6Z?T*bs%Zdk#0!J!+?)gVvLW+Bw>#424u{J?Z$HVhp%%hkQD8JXg*(TQcPdDQb3`^|I!p9!Hl+J{N>;zZBT~`v`(~fA?*)#QprRV*(QPVe)wmGPDU(?7;iOs-O$;y^cVrpHQ=CVsCSk=YR_nW~z@m`{568Z%(ey4njf)+cVYED<ZO{Xhr&e=|cj1n-|<<YE;}~MUiYCl5%HOkD`*wLWElPYk7rth@2Pi1kmo8(52oQU<wCN#|Eix6Jp0<FWD`r3XpmTnWcX}*A3mktL$mg=<s<4c-=n(B<{#Xib5{vZ0tobv;Uy;6>aaPFGgVkkgt!nyXcWZS_Y2K+2GaHi&MgpdSCp+*h}XA;#q+I=&?>^z5eVMUn<W5Ki|DO-YIB5o@O&yy&X0>y}s7!>isLFiz1tNSK~XigeBmD+C+WXY+j?>zw8#_KJ^dVz9?>EC7PaaHGxkwRV|(WF8G5rfOa6fHrHsq>z+smqIgF~pJsFQ;<u5PV&)9)&k~N7-uZ;c{KuA%NF&56yqTux=%smF+5F$tU~a1PkFi2C>{M%m<JDfit=_`O_6QbotdA{D#&kWbfkL|aQ&9e)ZWG;^Z2UylG(oLxMj?`YH75Fy;<C+u2C$|y?HxXQcSHwG^aBW;%-dUh32G7AzHEc?gazjOkLf;BJjV<9Ia!G}_P_AI+sM5B%O&B;xeFSP^C+}QBm-YLNnj@EK9@z;R^>LUMa3<>>MzbiiyM&wAq#=`y^qyY=|7bIatP&(Cf5O|5(N=u-~-H#fVjHDvvUF2LUs!bs4NJ`7b)F0NtBFEirU15@BcsPa8)(e6ks=W-63!l^ao?E!1@QSlk&Y4lXA_*egf6l(?r&R($^c7QN$QwfyYUFZp=%6UWJx-02dq9Vf;%bzOwVPrT<p>V_A!{8MxC83e8mjU6Tyb_~zNq&7Bs4GNPkb79H1x&pqkyJP{C<rOq~PX{x?-E?0?8&g;6~=9p`M8DM7T;~gPt%L(-0f0bUiq1GdtNE8FDCR*A(Fe7{}al3>yln!t|wb^Y@Vta!d&zB!lz|;ob(I#!`9pK$`O9LlJlhm`A`E3?bNiS6V^-s5-&-wC<Tm22Do<yn@ozNL~Tl;ky<u+t22DRXNv%M%5&>u>Bl0P7*06%ate|Vmp?`tdSu75E;VK4_?A0)s+I32TL3RJ#3Ffbr8rR=EWxmOcD*Nw6ka9%P&yNo&lkXV^E(6^ihXS{B~_u$?_-kxfaH<v`{q9EEH5oXf`O!72kbO6W@{vb%Q4fgENe;M$y+)XtqwI*W!GTNN<lBPywvD9KS8h;>Ld(xLz`Uy(`8QKd~-Mb*>WShkdl_n3N$`n2=aU|*MwL1kkW+x{!D?17EIZK^PREu3Hjuc&ht96Ci{gY}$kv0+RaX{u?YoK|l)%4BnaqrK>bGZy;17xN`T1wozMk?eXh|Sa%z70Pf)8=u@;Nn~?Hy)BwrXO!wCx%df(mk5DnIVi@1iZU;>(%Z7=-wd!UhGV59iFRg3zcGkf3*M<(mOI(dSVHHoH5k(PYH?n8?9mca!SWN)g^BWEDL0!aPKQ8j!bVlqCK&DcRYq^BhJ%Y1hD9Z75-J&LR!cAeD8G&vS-Qxwp>!f%5pNAOj4C>gBf<{$}+e@K3HBXTTcZbE<AW@#Lq$>{so6J`4RNlLj;2Yo<}nKPOxLdC7vOk22!JYBU~m=g(^nwBAE*b5UsyS0lKMx?u{4Jk$dL!<SINIJ0BU3UUdeTe-sz%MIKC58DY$Tc{p*R&==$ijp6H_JbY{;i3XOu?rhp6Y-I5AA^q``xel$OGAOeFG&6}{?!}qly2*tUViQPqLZU~;OHYe0;a8TAa>L8Bq@JYFq$+ed@+IRTHU?Si=Fn79T5KsE&O1U%yiKjyEb986nH6BVetZC`K;<GkmYP9iyr*lL9+y+l67FhXLtvTfTk$X~vH2<gzrHvv{X#Di`CwjddO%{(U)42ufW^eg0@*!5@J{@Bd^Q>zq0G7Om0vxhH}OGkz>?h80EjgM>cFx*f15Umnz`v*&lvCk0ymho3Y*hWePG;Alkf1TSs4ZCnZ8op`GjXdJ=}^gzlF}{xPUgmoQ=j$XHaP;#jt_ot>^8|S`3zAZuj8(J}EMP5t*9570(fJL1s)>VVbIgO%Kp^EF2bQ?d$R6#1-VpJKIofogO&Ubseyz<nay|(%PwE5G6<?^LiLw_Kqr*jl1F(#ZFN$_UZ{2!_K2X%lA+4K>d<tg3O4<9{;fW32Q-~Ge4Uih@CAU?P(?DChk8B=3t&S)r?|QmNO`s&G?a_-*tN5S=Wm~Hja5DIs45rLTC?MdgXIkU_`mPAv9cF+FDUlG0{Z2Tr%#^;=4Hk1Pzy7%2`5DL==Ux>8wMt9kiJ$r*5SKJL86R%c9R$sQgEtIUFZAoUC3k33=<2^G~HnXBSDH8mVuRxrZ}52~oJvvM*U(mz-B6LwqkE0}Fu;7j?o#L9A>jp)dYz-YM~7V%6_spX9|^7Cy2%WRf;0;gU|aIN2jM=dDGFkL``ISjV%P8@p!Y1=GBYBF^NX|FxR0xN9wMH?)2kET?ZWeBByRymTRpMFI4Ktjxuej4Vp-Dtg%>6#aQMC1RkJoo9`YynC@Gu>4e#DYeDNG|$PVxxr3L@Ub(2MQ=BR6)sG{ptV9H=!M^Ap`#?7`_duuW~})e4ojLLo``EvKhA0!;a#LR8s|pg8DAhB1lYKtM>9uXZ>bwWzJe@PB~ZB#RB3`;^i{=*LK8_nC>kDnK}&Rr7h&+%Ro0@+8GpM5i`6&Y+-nUp1*5QM@Xe){Yvkut8gzR;p#<}Salp3FDEW?ML6yqTo0zdCclK!rF*BSFLc=B5x(%+yScVJD1Dt7lmY#28ios}NO<Ny5U4*)Lr1k_*$h9SOr1ZE@JBFpKU#3t<yFLLmchV;i!9mY8rhzTDIJ=#q_(Z{}9z^;2c@>^Sjf>iZ-rFp5@a9MVIi~NB5)>EXU)l?!0`m$F8D8>li9wT=j+R)rxjcp`O2;LsXEvg=pOn+Nvm@5*8ETP2IuHG(%Zqo<_c9(X5K?a)kJz7S5W)Oe+wjaIz04<L9`%t#DGE`Ammp^Kt+pfmCKc=5u`kZfj+Jr{Pp;iT8d$1e&7aPhmp_sHEq1^<Hz*byLr^|c9z&jT(_-zId=*}I$I^1+;9HF$u-A$?0@wjUm8Vq74nvoDtP!nmu(~BgM9SJ&>Bl9)QIp$0wV~Dlu2#B?j?A&zLVvJV|Ls1seXdLP0fMlQ0LWhsLHou44yAVX?h^XqH^8+a?0R|!`k64B3A7#$1C<FmG8$kQSuJIr)mR(f2CxpmQ+Xs5<VPXNU7;OOtSthLRU(%mNEWme;d0g;1cT8r+pZ^KoCOtP%0-0J!+>OX4aXNg2b_i)wF1Kk3W{E-2{K4Zt_dd&klLrb<xc3Pc{INcyfV-k+$Ch)4eGe`)0_hT-fOH7g78v5@j_45@2kxG(_89D=g>F&pWjf3H^<6)Qd`CQp{8*KIP0VtZT@;}-8z{FY1|My1AIqp*<N#L`SQ9l1K8JVe=2wrs7Tmx^Eanue@oehQ+EPTjcw+|VWD4;>_RG5ffjz>X5po>!u!W<#Cv}?05X?MAx7PYsQ=<P5EXOvGA`N&^E;`ObfksGPbQS}i};+!fBWXk;pmYtk-trpbmo5Xmv@}Ong6TWqP~u^N$pyr3_OT^F}T#eGGE2nMp^vml5Irj{|&HOy^RRB7%g%%seE*ne*DywO{;M&3;)utMGg}UA=SvpRZii%h_@~Ul--|_4itWPplFkz-%;tYybJzkB^Ey4%6rK|?acVvuBa`c`X^U`3@(3FvULA~`6A;jBb8r$t#P2g;FNM-$D|QCt;qkiEZOC+l8NT_ihe4K|B`Ul#(@y9qObNKyAgqXq6@;KiJ?A);=|?F3e;tda7`6&2K-$xBVHAKx3zri{AKM)K-}~%PVNf5YAk2Vt%Aj*Z5D{Xq4D$@9$>@%09aE=mvjk>o+G94H`Ap<TW|7tg#@-%8U3<ezzHwKVB#hJjSQSOLO}o*Mg5B6HR_Z*-W7khe~p{m0b&>dkpLT34eO#ivz9VxBLfv9#@x(|riGb}3>-&%PBg$Zr)ZhokduAE`9KHMK{Vji4Q#yyIrEj!P?7Ft1S6BlGrZCG1=J;glK^cL;DjJ(FdWKdfzzCtE?xG2p^Ax;g+K9mPFt60QKNeTRe5XGG(3R2!Os;(?AJ{ICrXNu9^<65330mkzr0P0!R>HAA)X2*Ik4bX{~pQ<XY7)#5*;*cFah-WeGsq$4z5~!jvY?|uu%6_#sYAb{i}5%prVi^vdeLDJgD_gymfTCa(+(Twh{jut>`o(@w?#7`szIcLft3PqdcIO=d{{;N063Fp!G$NowG>S`lFkf8cGvNmX+eG{}nMi!u7?5qDjgFO8;M`{oc;_=>)=$#PTCG69vE<pDc#f|4TV=Or(nzqpF{1{d-i8^MLaaxS8mFmzg3kU|IJsfj@%xJJuL1UpwmO_T9N6if>5u6poMjBAfi(cX+&|F_{?FTZrS_e`{Le6iD>BX@&Gh;KX10^3^}k-3gc^-G`-x@)!HBKUXWxqsnhPBg55or4)0B;>qPhvn?BjwK4bh8efMxo^)<^0;Dqlr}krD0Ac`R03NBFx-26GTMW938k0hFc2nbaBvWj0$_qD@r4s$GOZ=olA`Cyis_AU1Aa=E)|J1RLd6Xw6t^Qsr9|1Tcoza?NaA+wBo|F91;ph-K2?duU(HoZ1jJQ(E#OG>B9u*^%><D`Tcq*i(&{RxN!b3qq4^w42gtf&rHE4-BkxYy?7iD8iN&b^J4f~B^B)ybE9`Ux<pkF0+Wznok5=9hzd`Y=OUeckBoT9EiI2?KjNjFV)6D7dr!V=Msg{lUf67q+nlB$muAyb4|as@3M$|cH}32!F)ZLq6J0M5uAH?PzlZK$&}x8M4tdSaYrt|6>3m7<9C01SX4f!Hjott%BXqI3}#wMu5zQC=h}#|u-nh~Xj0UD}j~LKLeEF99{24m}lK)BrAVdFn!dp{jgn8s$=r#tfabszjcDtvEg+B}G^QbV4SZ7@A)s(*3kEk*I2*n_}Zn(NmtSSef6kO5hRKqgp97mW)}`|C2B*i&5wZP((Dkf|M6BSxqpt-=~6;xRN40Kf=IFigJ`egct&mQDj5{5eY?tNK#Ocqyw;+;mlz(P-(+=Xb+Zy_<=9P7AveJU=|Oe7C~cz2(%J0l)FIY5Zl$o%m(=Bm`yR-y}csd=?^YZe8<-GO6(K)WO=q|wJo=paTBapVJGX~zy`R}ja&Rz>Oj85s68OonCA~Ynf7`qwP}{==UYZP$BU4!__%JK+Wc<pPHwD+EoV0~i0cveLF7k^NnQ`hZLS^8m_V9N1Ta%HK`-s=|0wTzH1EO}#-H(oe1W7zpw)Ix2(U{bxhvC<XzDS4)4qFy5|2+VuPM~$NM-u4c>JOR!jmrv-Y8ZryON3G<e&$%6EO(+fFdAF`co={Qpj4R43-|Tw{N^`{BD{u7oy#}coaZPXi_b~V>|sH^lF_}S$>Z<=XcF_Wpm_tLOFM=`OG(`5Nwtm1WK^{MOIHPbbM*z-sWU)Y_Z;ucL3kK)_?2~C)ujbU%_CYUbcSyD})uEL)N-AE5z;?k6MW)+JsRu-u~3lY*zmDni%0+jrF2D)U9y3ojm(`7zZys??b<)e$mhXrwXJTMh)u4xTLi%QD9_0wR{u)EQP}-2hY#Trj=O>FR<3AZ$ICNbcS$+y#m0;YOp{>Jn;k)WSA0*6#u^b2P(n?5c`Ru&1|Y=a)Hh7&msSJpwIPP*WOrQSyW8N-{&t4SA!O@VY2Q5{PN8~lL{Fu#e9GW1VEWub=xIsg#oQLLJ@DG2<YbXV15pqLCNlGeZAREcSdOeWb^$tnIwz)NcLwWGhGE>fe|V9dDDTXL6_ijNN<E;f#HCnkuz@60;|DkLL-cRF7XkiPOv2;CuEkT$Uff&P%v%GaR@j!r>8MOZfpwMs^V8mw-5Wu*U^kO!}oHT(N>Ux4(-@=o_UG*sZ1blzR0F;FX2ezb^Ob4f+O(Ybs@*e*gms?HUP2IxE=WJZpO&E2&fxx6J?{!!kVY9M+yTg)B7H9!4zdbVITk;Qi}?(<Q>9a?4&n=v5clbngFu(+9~tWW5N%y>+Zsk4t}iFyY=;QY|;D_yy1!x?}r<_!|65;@|5M14Z+U^mXFb&n^p||m_?7H4AEa<sz2kzu*j%yCSnU(CL|mX2B8vYy=6GEABjOr`{WnT)g8;I+W6w#aD?5CXnfEts?4Yh8gHDT?7x;__k>os4=BuM`$y={0>}Ycp)U!FGPTuA9XQtXcJ<`56Jv!kQu+NzWe1XZMp@EkewyTHZmtkA6$Zrh4%z+~;87+^+M^4aoiOG_azOxvc<_dqdtYSDu%yDgnkjd(kl}p#b6vB5GwSO`4<Ar+6D1OpE7|Xg-#Kc1`1{Y!v;aLWv_IufZBChX?rSCoKmuO$t?G)A_~Z*ErJ{6skq(YP@Hx0gJ~QY&_XSWti;V@#P*c`){I?1d4_2g*`QZYT$d3ViH0uHgnPFjJ9*O1)%!Pikm30(!CbcL}1JBfn%ui}j`GmIuXx;ljz{5~4z&=y^6@VlWtx+H<8xRjBHhncU-~r)%ce}cExc^LOL15|FGRF*0&~VGQzqn_dTb|6K8J#Rw26`%qw9u;GIfh6)#zBG~4DNL)30Rq&fn;_}_H$LAg@OUleGq|MIjpi{o!Fc&Og#V=-BcX_ogB?Plhj9M+DvDX$O4-(?UsfA9wGhzU;V!lKmbqxRRHXgS(jtCT>tnHMrLnsX6=_Qy=9!=(S54+>;LEEjvTi?dVfz=-;FFg^5ppPp~HV?=II}&<O#c(Veh`fmK`951VbBr=$%E&Fp8e&;i4`Ve}2m{g$j|8OG^SRSg4Fb(f~0Q@ANpm_?V;c=sjqGFQ8I!Tyk+}Q|e@mhi+cx7i~gc31Ry#oING$KMayL!u^HrFv9gHDwLPnXis(7-aK%k@EijtQRu@WIt5m@!B&7x#~|oxlS3&LSQ+3L4?{zl-dnaJyP#+pm<gcgyL9+FRb3b4m@q&R%u9tNopk{lfv^#{7p&U`7YQMtiEx0&Wgf?aGL1SV>3bYIbgW^OJEyZk-%rE1J>`2(7(bq=x^k|z{BM=rtt#iUZ1;Tr)m8POGDBU@CxVoyGR>4pQYs7wQXzyPQIZ2W4l~ARau0HNGzn8AL_*9Fhln9XBoGNC5D}3eBS})|?a8Dld8g@krM^^ID^Q%Jh1_A}=-%S-V6L3F+d2nzO%%Ys(~(NeX{{_6lcI7Cq8PA`7fIcSw8?-TDnt{AJKB)c$cSEa6RAEMTu%Ri&~V#DnalJ~Y9Go@iz>(e7)T@WXLNH#8O!;GZ)xW;{Q8dsTV9Cc`+SdZ?k6YebtmdpOBoUjt5pQdx1#FBp$dFJDl*$O^VxI-w9~7%zX!-jv0rVpMX2a@l)JH&ua#0+lD_s?cYBY^g$m(_NU@RTIYK_oa0t$kj^8wvWedJ9(t0{fVTiDXUHg`<;M@#V)8F=Bmnr1gbJ$?K-{D}C7{N$Q<6stT8x^nCOfVQ&)k3A}QMnVvEd@LaT_XUcd1l2(bl*jrnNOX%GhAn|&xiRJaY%3+@W7|c)ggs}4xxV~D*oCymQ?#P10?+wbtW8i)};c`!aA<^(N6t`<f1UjDy5vPU=_3%3bYqJqP?UWPb7in_@9B$Hb$bdd^$3*SJC|2xrq=TM}rOLJgSxOkzg#20U4Bh7*cD(_OPE2{+dlQVqRiKPDUimIp;|Wmd-0b>9l&GkZzhN2|bk!E<X>t=ZcBI2I1ju5rm;$R)J`jME1kO8yCPBiO(Tz9`V@C1KK@imBU;x^D2tIc|})6Q+CYBDl*A&k`VE+WD@hfT>el{3q&jkIU7s`srEb-fN6iMC{d)}^8igG;Qo**r?JIS3J7@%J8RVB!E|vQ*F{7Dx=}=cDahI5mbIwtd2kKj!^VI%OBA%Sgp&ot@LGmxK6S<$wz0~Y&PZt(pS+{s3(>j<%(ZFWc|$NU6mqYpklcUqQ~*JN@zd^@Nqrp7Es6?&UguybMzhJ6fe3Il7y(CoR)MCv8H>HyG0CNA&NgtbIU-&sIer52!oWVkPZA@;3}Us&ukjuo{H*4n^i-kd;1iN;HF^~6n$uuiQ<oWwt&nlSc5?M9bU1}Ebi)v%TL8HPC)_Q>!B+g{a>?aaMKgC?`6t2+RA)aEK~-QMwd^#$PWz#7C0q_8@VR|%0UQcp9}1XM3UMlt1*<T~%eCP!BIP!#?`(v)P5?ZQ{{eP}JyM+tr74uS2hL8%l6YAtN`VzF3n4Swj1I_fvoIku^&HIL;GkM1Y|8Gz<e~X1=*RS6$=v~xIp6eG{Lk(1x5r88+)CiJMyzt3(FJ-;Atv)$n7-P{2tGXh{lh^LC)G2nzQ@b06{Ox^fMj;mVedD~lc9`tUg^bt5$!j06s2-PVUFeRBWw}p1RPBWHxvSqkGr2PMDWbE2;qmuH8I(Et-SsFGFbpy-K*gv<FzR8FWnh>!5rhA%r6g1F<X}TcjXBNfU4bx0?H#|gN)7%k?6b)2Jgy{fDM0^$u=P4YtZwJI5mh#{@gJ5*ZPS~1y|)|K+}5qC9D{nVT^@<)yx;jo^sBv0O+$3`zYkQ3Ovhrffh_cC7or#VI*hb1*@@|!Fg#B8f8G33k0W6fJV_<jeXzizp83eV9f%Ma3eL9b<RY^Imy5FdqysQKB1g|9XDCebh$ZCU}b^ud|#<hxgkyI(43-bksygDvUO|PonUutn!jQYVX%jE5#o%R$0-^l4+gAY$}&|Jeo!{g2DZFG&mubah7_b1P;|;U_y2!_z9ME$N9!xCf-A%bNSOt}Gn;o%gr(3dy8=x1#sQ+=%2^B>nB+(HZ!3akI3QXrct4jaE+{3+y9;Pr=pw|7U5KQfF#sEFa<bAJ&&)^@HJT#t+RYNHpz7^ITR?(t6>F|qg4lusYed+jV3vu>M=n!$fvY%SHhtO;XJJz9K?1<D$~vqcDkr%c(=5#-Gh8mjRb+t`uL##FYM4@BmPeg)*a7Xkv`FLKVID1Z`Ij~(DzKp2g-_y}DIjuRffh#GKf;i6i?|*~-@pMt94K4~Kx`T@Um}e`kNw;<&haE}Lo3DwR!LZ(b3twcUsv<T<z&WmO^y!l3rqpeh`7{G+0)k%W`Q?m`dBKR=!&BxugHKmz`utSvBJCt=8F70%P%%GL$m^e%0OY<$puuR>Yf}>38fndM0WtTsDLQI(98p}&rI*0mqJx1-8b-W*P?!XD7Nw&OCk}n*>PzeilQhQ!F4lv0D1s$09gon7KR}B=_1X+u<*J-mzong2XxM-b7az^k>aOzoR6jvhTD{yZ@qUk*gC|p>(UX8gdsgoJ2iVl(l_p$gRV)MLq^|^fc@Yu0RZ=<&DNmEg%TYC!m6lAZ=B8u5+XrY!R?aqr9=2RYvh?I<Is>bXdQi-e*v@N7$)gUW7nc{t$${bES5Me70bH}BPvpyH3V(M0e+Z8bQAq)Jf5x7(PD&bn$gTnmf5C6meFQ6H>BCL@bk?DdR#(xB!B5W7Cv!J3p}FeNDSoLn23SC@B1{y13rkv68G_gpkD~mEt^af+&;n%>^|KlWhU$bn5x%WcET2>?mxi)l<#C!)aSPZ{6dixzd*KcZS^%jgY;Z|j2AprmsU2a+B(M6`{db15vCNj(^msqJ+)5{CUOO}T1`}S9p6Y=YyBfc@dgSc7wR2&j#(^RF0re7h*IPtv|oOCg$G4%@wHhcmSgMAf1e-{#VH2l$Rcf7wBsNyr^+u1(|Iw?m8_Y{@&ZrQl0-?)7<$)_u->4P^*nE~*MI-sJE{^_ZtsTnwh{o8DdlNc+-GQwPFhms$cB41*V7(yt*u<;=VTwQFD~|`*6sXc|NN`!y%a^ig(#>qD~mQsp+;*HF%TdklgEP+aVQ!@U~10?Loou9Y!nhhLJ&nfM-XvjM1({F8BvfVNrnT8sFc3L5W!*;cf=O@B_E6gd~p=)HmdbT5;>h9W))j;6th0TlJcOkGxC_FU6UsQ8thA~oxHQQ?!yy-nA&OgKR&(d#eZ(*RbH|lh5``QqaEG79>)l{N{;_+*}DWmaw4Wyb;x;}=zu?Ho~NNR#7w@2YTFn=E8!mXD*>5zUXUthX$3<<K`-7+iA6Hd;CCpxq<B)cZno1ldbiVU`m6@{7+}Koyk)Uq$9K|(ty~i&X@%-wTOH)%^D)}nZ|8SSye@fFenx`jHOJhyOxd><eMTMb3lMxI2-{P30ET3le0rEqg<G{k2(2Ag6?CAGW6!*3YZFo+#=ZS%GSPBG&c8k4;+6LS0DdAZYI>o32K>0@Q(O^U3BiQW1~jFXAchAiU~JQO4k)TjVmV?YScbMmOh2g!sQ(GjSrZT)A>Zt0FL^eBS2Kzc+GRCii|Y^d9npX=v>Rf!ex(VZ;5{Ye+(5(we)K{kN*4W?MwphFvMdo-u883(@J`zjS(BJ=H2j^qep_4%Q1uA_w;rpx0d+?76hnL#C?3EMI((O1^O7Kav<XGN=43*NqUZAPAlLn0KeVBU0SK*7Y^EFezXrW?!dn7FQ=-#&VDFKWy~s}HU!#zZI|3S-cLhX)<#XZzg}P(o)zKnPIyCA)jgNCXzGSo)1C*e1ZX-yMI|H9^|0}>JXdv!KDMTTi`=Jx+ek$huwDaWgN5wN6_&jR;qz(z|N1O(~HKn0-7#>6@dW6jBms1rCFsMsRqO+2gz=6Qimo|bQ0eDXFwHAot2UAt#i4uzTwCGGYz;LUZm_QkF1!MJG{_~2FEvFi|qW=lAK_c{wN4dT@<>4MC)Aa{PUV~;9;~qa1+Ihww&^1wESiJ0n>N_Wf>0c}SiSa#@Sh!G+Kn5}prQJ#b;>x2z-FPi_WimTeP2$xq!;YM8^kJYYlqzHusImp=shO{3_Jc4H04u1a`DAiv?ijwN*ea*N@EWbkj5>J_BH*2IvI>apN(*{oHNsY@u2i8)=}<XQg4~LICVF4DT5=+jV#3cOy<UAUHVoF0ZbzJ`HJ9d`SVFx&t|3}+#7vD^`yzyhICnJ&h1#`8?1Jk|hl=m{h@%Y(yJ#?TED&bW(mLus<U=8u(mHvF>LV`?BPT98oN*mx3?-_*Mx6nEQw9}I9p+m*3S|tKnIUL)wQEufDArKKuEgTh^ysGvwQ?jYl-6r;j!7I%vQ1??-q9J*WrN2icY2v$!`-WVGc!{t8@9m3=Uf-?`rs@R6Rp{Q8u!#<ROnD_i=(Kp+AThvR^se1F^Kq4FoX!>u#_#qpT15$IB0@X{F<#<3QCU-UP03(7~F}i2Rd}Dp&$UBOcYVjpg#Bp%F+2be<xlKX`$JDGEHp!XKz4AlfsT>voxAbCW5<3Sq;|6c7Fr#5{_EZ1rz})1UW^ML`f3iql=3QpX9(>Z8)$kL?W7I@bHF+N@HjjksNA}ur?j}aD$2mJEKf)l3(Kxv{JC?AvyTF#f^L_UV?8(uBQN96iifTi-~GV3;Pn^R3vs9#(Gu;X*H+@F8qh01vkETOvz885=iW+l=2e<8Dwsy(9tHd9N=zc#6VC{f{FgfkuNn2u-g!(t|BusPAn0s5DTPz^<sjWKk;`ulQ%pNxXBY-Qma}Lo6du|W)*v&=sIFCh|KmMiy$Oj^sXkn-+oQUoj~Fj6MfhvGF2i-OR=*;l>ajsO_lmHU$xeP8pGGg_P_2TX&q?&OLg$P&?--^KSSn_p!V&?JTV0#WI{V^L-hKMRwZ!dIls`Ko=%jWge-e%x#KwK7#&z?Qa;<9#_%sgDAdi7VM(LC&KRYmq5s3=!m-vclkHKm!ncEXcVep=Y}&};Zp(L7Zq%_3bJkFArIuI{J5BrA$!KQ#ck#hcOf{xj-p_<TQJp7?4COq*{ubegnSjzwmN^CcV(9C!xMqLmJsrI>^aVnUHQ2t`%igob^juO#Jw3s(lSQE)?=Q|kg_@(#?)oe{W4QXc-C+&pD867DVdVO9ike?<Hapa2`OrloWE?T_a2;e!GS9uo>!Fb}q|lmFDjY5Xi~(Uj87zCnGsKAt#Gm^`jT377I7ojd0*5E;s-J$B<T;HS*kMD?Qm&jYgaph;jv7f02S!CyLYbH{jVa#x?2m-LE+x)Aa|ShHZTo*00=B!d>I*lUG=Lui`^pW=b=I!J9kxb0sLGrh9ibTb(t?!>I<<-l;Zc=qyOk7_hM|nRXi^=w_^;?kxG#1zmBWv=`z@cTI+W&DgO!QLW}4#{`|pL9e4-YHH05y)3j9QP(o~?YGk0euoLwwRaaV7Tzmm=TXQn?B;aIt=5<}E<(yB{q9#QrdWBVBd1UUN3<ClXpL|C%NZ^p_Je%v`UaNzLbghLTA=53A;RNSaAKwNZr&b3AZ8%P)@vc?2k8hl~#kF4ZE-2&F0oX4%K+^+#}e9X0P_^b}gf(A~5h{{P@8wTDZzIa|%)keAnz(<h{Mkfj3=LgGDo+s2g_rmwaX}*ZgNB4$~u_?Kv8ZUs5|Lg5iGL6jv>Ep=3q=s3|=RIWhu^>sykJ7ewE%PM$0+k4LKFFOcxAp??z84JACPhPHb{YoW?f?i5GtAUSGHuPg0&P9%A?2@=vm2wkl2@Ed2K;u7Hh7`5hTy<yFyR7{E&gOS;Sxj)RUa(dOC2-t(<}*3?zu4NJcSQ=eppk7JI%mzqV><+G+Yxyo#OT4X<I>>3{9zWA-XV#Cbm-|>$|;c=Z6>uQ%7%g##?g%sHUz^fx`a7xpj6_LR^-rzJK~x%@4@Nu&*;#BO`$S?6mA;_I%UvE!7B=d&Db5&z(EHS$P@u+8&0uzXhRPuYsBu^djp_1j@hs!6c>ci0<4m^NsU1yDwi(G#i60^ujdW0a$R1<sh`LG$-ZFn`*YpCSsxCF)Iwk0f|XNbK88cSpfJD(tToAb*q3b0I=5c9b6AAXgnF5+Zj_gu~5Nie4#FG6p~L2I=zq9N@H96e*8Xh)Dks1zb{B4>rw1kY;8mvsg)&i2_BfHm_RlU*B=yB8p2<1@dc<MH$F5Cyy%ESc-iUB(w$W@f<0Go|Mc?}oNIzNVr*`Q6SEw$$n6#~XD`%%c9sVN4UQ?^5wll6V`Mmlmhs5zD>#m!e8Moe%3KSy&kmbnWs&I~0N*W)WxsdSh>@pf#epZ8NJ*dWOAIjeurYpt){1`+p}TTCx5cVxwI%HS2|58j+7hu)bNOf}vm7N=w#>^Eu+9X3?julAyZn(;QNDXjV2-wyBD~A@fvzd(6rzcI=*S4{{rO?bJm-hQv>Jh=NMd26oReKRmRKIob5i=k+}Q|yA5K-gWP7b+$=rmc5`{l(yHPGMZCcC+?T`z9WJVZ9k235^I?D|hzC{@&!QH?5dV_Tv3p;qiK?6xqbDLqNX4(BIgZKyWrf~1b=Hn|v;^BH?(WiyP;&@RAQvq0t{qGkDo;ha7ZH(OmlwBS@Qx$AC`hxD$h<Wt9+{~gS=-Uu_WVadp%Y4cWYo75=6Ou^@r_7Xq;?0bS^L#j1Q38b|IPMJpkly0Kr4gcI;qs=JG#}iYO6J`CTOrjqrabNzYwq!X_q%?fO2~WjkVx~8OPQLr8^p0sIPDE=e-X0y>jW_2?eiDPjK8K0JZkU4s-RN@8H%)}FmBp1dqkw~a|e8qn$kSLVjb%L0lD?<DO=dnfSjPd%FJr2Si(FH`s^aRRk?WOjc^bSy+xip_~dB!eL2TqFD{myj!jR~v>N)@o-SN4(Y(s{feEx`6iZDrYCM65lOXt@F|vz)Q>~*z_ayn{@W;#HR^!6TS$mT)?e^MM)k8MOd2Ke{>RRUPO-@d3>^a@V=0k9E0_Vt$chJi^OjzTl6!F2k0VXtjhy~$WcN<{;X}eDYVTu&~(+t*8*1W5fL*eYAya}$?Px+US=i$2sLyUM;K>GuTWdF1Ko_n=iHqYMD$NEE4l&jwI-$i&&v!ln{*c8<ciA(AQtinE1kIl<ITwPL$A@C9>Mxr0h47e|bl&}zT$1B+cId+|!IbIcMhgy0+s-DH!JdTPb>(ew4=*-R`-c2Y6f@(vXA=TLpCFo$+QNvi(`}Wq|`M13iemroz)yG0)JPo9!*$@bhi;yc@G%YZ(-61fK*{t&4CM7+9USco}7I^C~Dez6HZSI!mbbcTvE~`KspM!5#^$ttY)C2)!(gEtWh#o4?QY8li&2RCP^q|rfFruncRox-2xJ5Q4B_+A_5=qE<j{~moV({V#0to`Y0jdET5*1n@L7@|yKOs?o*Ry7fOyLxZLPLThKAuEv>g2HiUfN7e-nsa}(3ib>MSt)2F%Y(kuC9%mN|Ef}L9UaN9g@iAQ{2E{=Y{%+iHWUL(XI64dB|uRpR3hLTXmEuU{O(ljf%|KFNLahS|D4jSPUaXB}3&dDM1)$yHsja2&G~sw#jZ*6O)i;64KFeA!oq3rZt%4hq|rKgGTzQxWW~o1Fft)W*Q6^5s?-E?M`l^rrMmN;QeP6CJM`?494OCgv&;TD)glZA<=APL>6)+%D86ak|}6KDNxRFssa?Mwg)(CqkYgPJqsai-n_!RZ16sn{wn9jWprf>p~xWsanUqK!$Sd81JZGDQu@W%2&AO6CZ(i2DJ=yhB5mO4aMHA0k@9d(Fws?LoHVUrfRLmJB?C3gN&rD|I4g3R%eIO@4%Il01hP<}LI;%55oNUNI0uWRH5eBQDx-@ODNr4%xs*VZ0Jw06p$xQ>fZ+m!F>*ODu}igGTCQcS=Hk|^rWOzGK_;OB4G<ozbeKzowos>GpsgV1R{C#l`n9NMGRIh0TBborO}fYn1rRP2q+}{6QIg8M{!|eLO{L%|X<7~gfxlR4B74<Dyj(E3mj*(CM{{CeRb7G-1Ao%R6xThjZuj--RLf{IhU!iv^Fe_$ixx~aI8C9^Nzw<9oXU=It<>#B?em0;J-#!;=2u^2Pt9J+t5uyN*2xt9CUfS2*<ySB@tHGCRLpk8p31QsFApo0t(6K<or*pl>`yC*yU8`e)%9#O$<(^5b()2C8(q%9NP(b{y3MGmB{~*~#z^Z@Lg>S}Z`~5agLmZ4M%8Yn6BQClL1^Y;>*wlDR%ffpiSZs)DO2n_u~F4ee;@VP?&@Bc-j(rcqrgnxq`T3T6{@;^{A5jqf9@*$dk_rPg1EK1tk~KWekOhX|6{gT;})7qXFthOrR39<-_2`P=B7Wh1m&eNIKo3eqs)ry{^}0o91_iBAd3y-G<-b&tswR$8fmwJS>i5R+MDoMaoMvXD<`6Y&jJS}x+0(2MEaRxO5Js=(4(btxnt#U>8jjpOQmCFm8L2;+{CUp>V3#b$++*<Wg}i(Ikq^$BNJnFh?r@$UsI!kG}E(+oTjCuUCV)hlyE3n16Ho&T1yZK<-}3PaTI_H4dqT6fJDO9sn)c#mQd8LwzNhBb1EU1If{-4jSDH(`uqA&UC&3-g^DvTo9UZBop~x;)|f~kF_AEn?Jw6=)MvSIiMc<kl7}^H|NLF)V!EcM?Brui8Fn-yN(XbMY^hZZ3B{l*l|3gg5iPnI<Ht^_>RUyJs?G49xqUMkL*!n`v_F;C`?Ir`n>jPZs>8~e{3ULs@O8V-+P?e#@0qR0*mdQnzT!70Uil}-$?4k{cecwNlR7Gl@DKByfx*j<?aMq{<@SA1<pbHX)@R&4vCG-6#N}R@dOhPVYyO$?kf{@jDyB1K2w_01)uYfcl_}<g;Xn+r>je^$+sjK&uW0sN%~BhcSC=-ghBY;-d0_r)F=x7PDJYYHfk}Ot&&$p9y}OkuKHFrw+Uf3&+RYX!_bXH8EH#sTJj#gA79V+~ZMMGX%ln*}nw@#;DodaZwkaPI6YcGHrmWjnZsM*=PTmL)2hv?n>q^AMh`zqPbmUJ|+a@$J%?ij^xg#q)py7Tb%>#q=+J#CPS1QJIWff_sayCQClekhIkMQvGKS@E!B%|7;D_1{IKNImk6ETmbahKxaqT(eA3r!mFnQBp`D#&voNF+>@)n^m(j((9avE7;K^7h9^H``>Zh{+Z%_wizS>@Dxk%Ox8rC&|y5D_%-_Z&j+wv?@PQ8%3H+5F*ZDAW@(2uwev27hoC`t}Q$&P6GED*=jw_M??>crDY(R)p9INawaAS$kXM_kv)VG<~*J~=Tk(~Bm>hC9v)5Qn7uYS85$_g38wQLOuUFOa+G9L@4sLGXg4t*sPlmwQQ4#7is&0)19->)Nd-!a`GAn+6vt+34n;=e!hyJO+J{C!7dR2Rpf~_<w5H{xT^P8SnBYJKQ-Sh86EjrG1*Oh8$#_0p(UW;nFVjR(f|9^WCZny8;bt-k@w!>st7=sZ>TtOZ-l0QE-4>$z4o#F)2i2iLD18%PiU0w8bXt<(#o|S;Yzl5=wp+~u%?;8%3XPKu@2!orHiEk8KoS>K$UYTP`?GqW^f=DbQc4~?=^kiRZgjMgS&sw~#(^SCCdq~akz5)Hhr3H_F6{!+B<L?iBq@neBMQ)yb~P0dk(OC^3(A2m+cX}GjDQkHqc|K64+$L(o)HI0pXfOUv%z*X@pB=RE*A#9JV{SR&cm$etR@D8E+>E_kzgBX0Ff5~A%<X3+#Sm)O&U2G8X*(u*}0mVt)dY~1A;P28m8k$Mo3abLNYv}YXuFcaB1n1&cLZ+Qv0Ata#NSBLaQsn#LmQ(6j|r<f_5?W#(aK1f7MsJtIL;W{^GlTl%A**ma1Oc06OD902~|=N(2&lL?oy|I@bq;;tJBrjReK;EE-Zl9R!Uu2pB+M00>58009A2QWUuM4pXD1HN3Kf2)j5WMns!SH&nkKnuT-vhJcRnAF`_&h!M8N2`;6p{#DhY(F!9@%=Fd5<H|<l;P?f%^7veiaQ0|Z@E2(D8+z)G#E*K4%DQ?SM~@Ov1*KJ;r=#bZsd9|9fC+0JlInJ13nBL5uPnfYK-RL_b?tUfZbWG#GvN|~JYtl{7l2*V7>NP5kS?@QB43a@iZO=F><kzJ3K1_<A*uiM<y#1%4r=B0d6NGNa}FN0zay7Q&Rhu^YR-X#*14yD=^`vsC`dind6u4uz{!g^C7M_XR>JRDLA|gNVQBFBt3<)z*}Y1H@FAd19crcxxO`jRe0NzJ<kFbl6%rn?(V87%oM6S;t!=DK2vu29_i=>Oi4e5r$oK8S;=xX|g*>(Dh_22@oo7Ls@N1aP6snOTD4Z+aR49mVb1zyL%3A*-D|7`1j>PUUxHq48oFe?PURX_p$qH(hd+Fn+|8xf9+CZ`+o!f&rp9Oq#AcdDRYE=zN<-w_@qD%6oEx>NI&}kw=mR0_^DQodygS?1M(X6NQZ3e`J2MT13wwL6l6^2bJVQwvyJK(m~+5i}+Aq#2?jDiw&B(ISF<${?6WEF9hJqe4Ee8|-{m7&&!hr!piCu62y1pyK`&{M%c_LGv!9;`siray^`2+*uni=3aHdhJK6+saO(O8>Kxo2)>-*T>W+0(F&K+l}&AN8X-oTanN^iD`N@V8Qsu@<n}43CU4hlX3N@JYjbW-82J+FP~5?s4Ms8xZN--s~wZs!6H4~P@;UyEdl1(YVosdTofRJUUL}`OXMj~<RfF~$EJ{L<pt9+KlzqXj&jBInNx;iVilnU#tvaM7B`zvZwoX6$JrN;_8zy;N={S?g&*y92JSbBaYu5Wl}P0G;vrML=XLQArKwY=KpUaL?kgl^{BP2YyiNv3fVttfLf`Ee4^_oYuJ$Re<g`&EU=~zS#{t86_`4Ib@8Pum+SCvPKq~@Fk`+)2uu2-_@WY?3r3##(8DFLMUn&(-vPx;l+jt5xz}>1b^4B)_9nXrEl8|VjoSR6pV%!S+=!DOW%qI015-8}>YB!#q4@1U!Z3FUR=hd@CwU_VQU1?He2PP$!%t0*WXnLN2{hRP-lq;z>kYy2r5)`PhoBeQ`n$cnSnfo<IGddo1J=^j_``D?hF4ti48B4$hK`;3fUBpqFk74g}+IS@vJqo%!q*_qYWJ;^HzN58HqoTL9>t!KBtN-B?!2M)iRntbBM>x*Z0hB%Ej>ZbFi@X=ns?oXxPK4jZg~<R^L^Jx4C0KRWGB&DBmunReo><Q#<!Wv~j`htjN4WmSM~<g=G06rpMCH!C!$m2VsDO4yS(7DOd<j-VD-<S3Kk)ne_%%^<5a5WcE)@>i_u;8(Jb-}_J>(yejls;>%x{5Z2a4_x!qBQhO#<v^Wn%Var5e!9ciG{W0)*zS0z^3QkQ2;Fy2FAqwR(O)D`sI7^zsqj!o>MRl(4R?&Csc^JP{%0p7h!JtR|R|<O*>1Ty*5Mp0cr`o!%0Ip?zCBqFyV^t7%%^klK#E+|u8KMDb?}_KssAW!_m2l2pBxP<X9Fq(eKQDwuk@f`_buKbw0#BFBrZmekmVUp|B|rN5p^A;Jr|fHJB$JPRM2gT*FXREE?vGks{K4HzOEGt(#0Y*`0O`Es)H$=_@VA!oqYemIAGp8K?ml&yg3EOxBr{SiQ@Y5r!8S?4cdeS5@-aNyGhD)Grs4U{b>0W*6d{G4ckjSh=YZ&|beml=>J`4$l;#>+P}N<j*t!m-ApX&-B_GN^ZD2-2g&SkyS;dU=R|c0dWYx*DR`PvCR%TiN%}g3gbqD7>^Ol}h4EbjN6_-e17ub}o<TpF}F8^LsWC8RV1!iL;h7LhJ{P98gMO^L&P>nBgO&=*7zqGfc=;@M>l94wyPDDlrqwDr<nUV+d1)U`XI27q9A$dYkuc3toK#w3IrIMz@{YZQ8cgDpb^#Nj;!d4VqKKbpU~{;w@`PlITctBUH}~AaQ~sMKEYvDGna&W}&0reu!|p_)#JD5CoJ)J13(&6*rMOSo4f~<gorC>cwR;!QCy(H(N|5)E=dkU?Rh@Kqnpmd|B=Ohh|&-b-}*ykT&0*V?=RyQ!YP>G#5}!1I)X@e_=N|+dl3@g@}E(=;fsY_=HOd9KvyuPEli)=fI`Yw3b;ddB{(V@L6SOJyDX0^D-EC#9kOT$2k{SpmqdN<xKS{)=dIiTitU#dbE03wSCBVk&8hthciQ<(i)IU%Z)IHCI@DKJz(_ZHSNo7fiiBvSYjwZ;HEvyC;*P<r#m+Awwod@&7<i%WQ!)Q3nP0AiV$uos`5nYhV79|3w<QIg>48g$OzYWCU8>+WgN={p}lbs1o+4OgF?cyBuRW*I9A&t89>`voo1BVnxB3plMET2iF`KT2q6gFvlnOo{3DCBjq)4ewv(YO0Hj+WZMuP91mr0+l5d*mMnb#j_bphE)5uoh@sU#&3fU|(U)U5I7n70M03p~_&Gca|Z5GWajwGc@V^ccdnJ0PSFhxSieIKeu%V6FjtV&#S*8_fF+NkufUBp+<RRs^Kx-eLABMnq~j|?);hegIFAVO8^Te#&@+s3Z+a~xE}^1lu8u<|5DitylJ;K-;km*{zP5&**)q?lwvi6MYwh3_XvBX9;IJd;}YvlXwr$%XK&7R#bQVGQU)wiuwe%X;REnV-&eD(s737oU|WSo&F)#0}=ac6W5rBd}Q!GEv#s>ZA_Wr&ZK5I-|J|X$Ks}*J@yZpYIs|5sf6`j&zLBDi`?T%rwj6`(;bSEi3o6;P%mNt`&KJNTNFv$#6neFl!W^`|-GcSj9Hsxr13cJ7l~=<4vuaxQvjowh%m=3&+5_K!Y9(@4(LyGRhhF4L)!!NCm=C%QqXjfQ3%X5WB&%gazbfnIcuZ-aLWwz;B|dQ4Xp+4IkWZ3~_``JM-dJ_7y4nIV?*I8(we#;J09~Z`dU^{52?)Ytb!8o^jt6AF=vX)28YI{*-x5Nx?ARNPy1BkwMy)TK-y+D>zr|oNZBYd%e>mKJKvP>Q7G^Y-(gi<TYhm`29ROIfNr~3kx#46Z}8h)=hk!!AImig$}WFnP{n}*zM}5YPP0rmdqL2Z^?e(AEpT0*Aaa>)jE{!TdCdsr}G>(C#R*jt%7-yZ|W%wf1O9+hAwd^76Wi#jFcq*X$5i=!%ujwTlM90;(4VX)LIKzvlJdpC$8^c`Vb41fFYPi97G*OeL&@tW1C8GfMLAFttkWw{W*TPq6fX3hI$Sx3l=y#iW0LM?ia(~y5%AWqX-C+A75itZGS|^-)Fob<onS@q&M!z=@rG%3p*JAFa!KcXy>14g+Q$C_<+hBHt4{{)$uQ-ha{sGC~zCFqcLrYJC$J&MQgdP9xS*9iP|37mNM)O%(9Xai+2IvwQHvK7{jH85_>?U!!&2?eA{u)HnfEEC1N;`_e{HCUGk*<36#2V!Rifwc5{or=@H>8S&ym~59BY;FV+C%CmWwYp35#fhriZQcAUX>3DCGDBC2qMP2E<TiG9RwADYmlXZ{ifI>uQz;3rtNO<Xb%F;ehQC{QT7tn0%A8agA+<P3k#dorJ^U<|5`%n(|t89caIL-;)MV6V34-m5n<GaCSFG`M?ecr_#p#;k(V3vrtzw>HXplV-oQ-kV2-wG^<x>N)5sW1fwzUM4kQuUgd%OPtHrm^b`5yO*T>CUFt7!{D2z`tqxP#8oWrkP2xBPT1WV08nomJJW3mgX_Ec8b{e<DLgu)0%J-+2=o~~h=vEtp={8Qm@y)|<IMJtP__+TwL6?1u!TE(UWaQ07W@BeXt%t=a(p9(|0r0iJ<6PHxe=$QjJ&-RfuBnLpO%x422h+&(pTUxE}m+}@RgWFMP5-0sO4Fv_l|+J7r5qpqCBy$^auXj@eCgQMUm1t)^$eFOdaq|>U!t=Of)38q!y*P@n|yiCutO=6-rsrVxW2n6+L>Un|BZ%VeU+B`VU`dyTsEU)r)ccO6gJ`o0)~IVIXoO3Z{v>PRJ(m)sPcyPUcJgl-@)RdHS$2#yFCe=S%IzZd>cHU$$}0)Rv|g_9AY%`#dCWxi5)Nsf43Kqk@(0Cw7&pUu-}?tR9C3ArN5obC9TQIwU;}=LGfZet-29aZu7%5vioOD>4et*Dqa=a<p4c2hGu1j{@`6?NFb16iTg6!8BaIY`??G2SpsH(!?hWHitz#ceXQKW<UI8fEuD(l~Ncjvk%IUt6y%f6%_^7kKRPW)}8>YR28z3mBc6(ZgSM@)J|6`^Z=lwLP1@N64^B@<6TSLv%+_-PiCyAS8Tz5W<dfkquxRavVAY>?JpZHFMNLR^-=J<s{X_1Lye1KhGh}--JtLX;}nEep$mFg_O3X?b78cfs1n3!TzFW!E%OhpL<aS+4J;(QWewvD7Mu~n0>TxJ2r7U^i5yw3^I8h~o%LS82!u&5Q2hl6vcC}3RXUz6%vNgAc<J^8kwX#DhB}6RKnV6%wBPC*Z0UJ?yy6nYGgit^+@XF^)s7a5-gP}8uLE#x#RgEY7yuFy;H&4ib&T*pdYSnX4{H?~qKUNc+XW-l`efYxwo`YbvY)WoY#yX&4HUaB)aN5zSeQ;N;kvDZ5yV2lNuW%WHD0i<x8wQHf$hB^S~5|x^0I&QkivZI=U|k0UWmohqHqV(oqyGN{H=y-P4yfaihdP}Ol9RL)w3>iME%(PkI5+}umu@kPX&wqmkX^89jQ1JJe3rf;nU-cYIDi!<M{lR&Vdkr=NW~BN7InIHcHYUKoyjHf{Q6^2m%<SB@SINqxs3YY1f|W8_b%?Goa9?bCx28HcxVTA?tFON_>stO1=wq9ltlY{-Ho}9w=}>ni#kWiLgD+KuL(g^@XrrvZg01&)&FUB9)MnEZz?Wa)_p{Q1n0U1<=L18G<<kf?AEx%r$45APtP{s<EEa#sLE{wuusW2z^?|ptRUbjT@+dgkT$CvZ04<ln9MmxzHh;15L0%y!Xamp=zE!4Tj{Ul!(-Af<1(|D;>MQ9Q&n7TbxzWZo8-yUKwY~n$5jip_iop?cBIlZYbh8sUB5dTPzC!a3o$-r0On|A~-Yk97L|HGC&tzH4b;0d?GY+{xsOh=Pf()hK1ljHN+BVsxC<p1)&YIg24bAq6|hVLAxm6s3~_9rJ;7?7P_&qnP2u;isPtc$f6J9yX*(~7%=6P1o9NovA(#_dR4xk9lMosqP^`*DyL~X8vD|-uW1Ekkk05senL0TDCvyqCx6Q!gUExi`&{RSknP2<l@lA>w=wfVtkJ$6&&GWOBRR_HD`(DPxW~;Cs$gNQ8lb)*2KXwqQ80%5YQMeD2cwrO@X8S;{bsKFfB3h}yyq=n99}T4pNk13Xxg}KK{nBvMW=jZduK@7s+HV7I`dV)vdkLt53-Jj-}5bEE$-!XFy1jZV;$u>6>?K~jY(%42OAQ?s6=TSPC{=YEOw#76z0cJxCJu=6PDi3O)JVMa$`fn$+XDRU3dD59ab=4QAFFGOr~3le0a@9Eaijq#c*=7#C3d0Z0w|udb3)TLsA}$SuDT?tT#l>%si-J65B0b1x!q&WFO7L%7BE4X<DmyTa_{ro!*w1Ef%JP0H%e!{fkHEx9c+(vBn%v2FT6$ex7zzT{uF10=yf6%eyu)-NkC8#GsGZu_!0QV*gPSZyTQ?*LkN@bF)^ou)$_8=>q2~-pog<<FjAGy@wd~aI+XyCc~tRy-qnnQe7k7KJKVN#sc*9bs_PP&&_gHC^AJ<Kal+AW_!A%p*da11`id_bl!(>alQ!KLTl5%tKQ>X;wvK&+sG7<><%t>2LAi2>{)gU4T$f<PBk-K)>&0M^>{u|Wbd&r6Qp3zd<k`1B{u3~2b}PgE)lj2#$OZhVO-zovFkJBqAt$iZ|^=gIeTuXtm`teoQ{QCC-uq&^-$0EwMi6NYrb|8tC4ycNmA9CM<eMms6FvhxK%~LqnCEPWe+d!qP7L7KPZ6E(jOvBY@$v;Larz<co5to$k5n>Rthfo5bGzB<v0gI<I7-=>Xw|WfPU2qVAHWpx{Qo2(9P-;K?`-h?l{->+xW;wrs4%tE;!VfpfAMun#iKP_)>-L2VARPF(1Mm|C4W;(1BZ_JQ&g`n)8*Pyp{HLZ`J09)>z5HCjR?a!#UPKV{N8O6qNyp9UpQbHPd?cVRFqMg?JKnrAXXSm+*jB<HTsylQOYY>1gm$Ei-B_$6R%4i9x_K8~22}Z1mr^sDekZdYEnr@Rc)M7hptl(`97ItY(kXhAJ5ftA$$-3w^>UY8jZL1kcPhm9<A-GWcjlgU`2|j&dqqx_*aHb{7s#+V;#J4wt-Nszg~QiBRZ6zFP#^HydMk^=x$B%i1XR1y!_6eU0q{5Bo6c)_mGgLFo;$#cpeHK!6srS?39{+XM>g44MfUb4tlvp4oAVmZqox4w+^2^15lp#7UqU6s$JG+*a$HU#UBYytA_)l=58$4evzQg2fQ>ncF{8G|tTwhjk52a>xQ+3>s>{ROc5cWuFE{@M}`op<28(o?D|#SK1^ATb5OAf~)Q4lQ0fZbf|X_s?gAm{PCu#fkGZTxev}VOVtF0u^3#f0Y2SFZ7ewe5JxFh#)1Ouwe_{c!Xv5oIO=>CvdK<?VfV^$G86EMwRnl~TTeQoP(6EcJtT#TA`b`K@}Cc$$*?RC40{~^M8Q3{pD#>^O#^m4z_>Ew-Vi@X(M$dtmS0=bOa%vBgSI=JWauN0@Hk}qpqjY<7t1g4^YY(px7=sp#3`bdA6ir=(C?qQrl6QRoxDoWwQE)x@nFO>1BU<@!V6jEh)69z2t2?57>kX;d--C_Ur8fC98A#g1@8M17LBO=n?V>S3q@^Vmz2DIUFmr_m05tNIsNd`E0EDKOo$Tk55?{2rdRYG9=c40$oeTSyUzD(%m3@OsHbrgnM;xZ_KOug&P!;>>C3#d^(;q>@+cp|i*&U|6KgGk0DNlQCsP|GFv#sM`#Hka{_tTq-(Q0oCr?7z7y@ycTYEb&Z*kV{gkRulD+2!17@y13P@vM?-uKu#U(051c_*)Db&}#~vWsdo@Ts(!jc!F^#pMN!Z0kJ3;%*B9Fe;oCk?}0sInKaG=~0ppi5seMlTnX&TuctQdfHlsMx;zT`Sx50caVur8Jc_8ga8@1V2xKs(7nwm@?;7b$t>YPMR|y<oxszTT5tC)^7S}|VbVm)`*$cMBNobQ&kVXqCP;>=P5-UQt;@OLXsu`Ccb*St6I1G~MU-Lg5{%Ozi!KXi5G&~`D=>Zaf$&7nWf4_|KtXo=wF@Iz*2ZNZPsFKDO>Yo!XgtKsaV%rr@~{*vOi%{1(NIWZnQ6sZ>Xnfajk#D+QHwQ1Cl`yB8luQ@W$%l8AdZ#<txAj;ScgOhU^;kD8wGJU{^97uq@(LBXc9oFTW3Z{?Dh6>F7B=Y3P7j#eLgIzue+IDg9){@f3Y@>YYeiR1yKoS{Fp&{Hv-^M@)x)C+KFL*Sc^}^B?$1l#-jJZzDS4FGMBPjuxeF@DH51ejE6Mhy7!>bqs=qc??eP5DU4kaWu^%|79}KZ@I3@d=m5B|IYasD51gSjwbj3P&Df8upa=1bDWD2kY6t-E4}|YSgsUfEMWjWa^u`vHwVxATTY`6Tdeyo4KS+;j_{K`6xje@I$Mpl#UpL<*X73uX;VI4LKq4n+A_*S$Nk6;?Oek1XWO1xOBgoG8)RN;BOLaqSa^L=_Nyzcgv?g};_1=(w45BI;Vr}y`?;xl?X*zF*H6g#kO&?C(=KF#fm{q*2cs*tiup`M~^H|A?2P0ISI&yv!FIiXz)dq7=DrV-0zE^sZ54j#lo1*lPXx&qbPo_t7$<%M8q371#25$KjqrlqznIFrTcfFK(nC_74jK>Pj!dGLtB3ghbja-e4v;?dK5hngt(>lzGveT>UE`ic=eaN2v-bLK7MGnPOieFhty?lJln3uA`8?O=YXI9*dE<WjF$6_uF7u5!%)abQV&cOsB&m!js>A8F4b*1k#j2LP;4^CT(+AD=vyj^SaqFwZxNT>6w9QdWHpL}r!n<FP8*n1~?woxw3Um9r*L36^YsQNz9^fL0B6RE7d!O4%o-3OlV+2}IAsf{;k1}+_%Uw%Ho{9a3Mw|T3oh;+jk`gnod-fYK35}+DB=@ndTqs~LBQGph2Z453ZwQhlMC9|d9CFPC9C)|Q|YpI$HNq>1YoW-UB03lpVKpM=$nXZi}AXJJi%59@|tsC}vCZ~>3Gs@Xs(*O?Q&S`K?EH49QHSgc`&7I9G8SS4R4+?eeXNdH49q>X4P7jZVFr7plZ9~mRK_t9HfH(cw3&4(LT7JlNy0c4PTknE$UwhVD%|ofRkXZ+wTecu8DO#1Ls??9-m{xExbvA>G2pHISa|%Nq{Auj*&UPTiOa-D=MweDW_1UdOzl=44(<+$>p58%UA|6uwXyv34&gq9fXzs^YRwEla@}FrB$Qpe<w1fTD4FJm%B?jZ1_l#Amslply3;EV16tYIP#lD}(V-oroD`lxNI!RNnFP#)1#Ndn)#fa=fDJ^SURbQ$iR0k(nU68>rA3WMbJehAeFgMZAbqd~8>P)e3lNRz;<aUZkB{vQQe?~^QpeB@S_tBCZNbw{{p@^x*CU~W60kfpKAepp7vTDbTNmYn*&YL0h$($W&q{PcSzYku}owH_mmxC!wv_p@wn~^b3t=ZHRt?qq@pqAcK?7?u3iW@r46gX=Ot;XO*ynccIiu;NQ#nP7zs3Bk$pHdm>1{)ia7u59eRK8j61*}9%CzE+x?|*)9sU&Hp5LQ9ely%JQvF_&cZh-bY#i4x8^-hDdjhCJYjbm{iA|-}NtSepeVW`G@oTxV{zH&=3PNuA#lElbV{P2*2vzMR-B|F8BSn3O`L8Dd)PqSc#Gq6vFPNY%*Aly{b9T3_SJmaVd*voTe6v+B63*bHC)Y!D1tsq+k^%oSkTv|bb)U3y=f0M)5O3y-sLq0_WrZuWXqV*rEcsC!#sc6_%he54keVA<s86a}RPzAz-8gL@M8HhSW^C1^tkV*4<ox*Hn!#J}o!2b@GYQ|u25bpi8I6ESUTS&pJ%cotQIXUbu?=#N!K|*SSC=0d$dZv4k>?3|H2^~fsP2nvdtZ|YjAzkSaP;h@?odN*Ci~<qtT$VWh#aYrCL7UGAZJ>I^VRuGbE5lZ}Wx%GTA;W@aT7XKbK63}h)R1(q&N>h`aYEs;-xE(bglO%Yg%QNgPbH7Wga^(JGbH@QH)cfr^{8cc_J2_ZhyYU1&0F0M5#Cfdqbwh?Z|c2grB42$82UF=En6W?w@kJObmm6SM8a&zIwek@%9B{owMbAzFjh`pTT7tG-qiYW_k$S_lyec)x@N#Pidee?LM=v7Nek|bFur6xg(`i`d7Z4JsR!}-G}$w1b7OnRS>``pF5ZgAoMyzs9%Y>oo3t8U7GIKtA&<{JVNH5~vOHs}X@&NpSxLCwQ2)|-c*KW73Bs`B7VdXl%pZTQOiyp;Qa`nnwUZ)@Ba#_nMk&jGzR=9z!S~{_DaI2?K-!SOs|1ZoZUJu1mPWi8(k~<3_c*FO?HKT7rWQ_|Q~+XWNEx#B|86&1#b(-Kw$$W<hmBU^Q?+Ghs}$CD7Jj;@vNeZXO7uL8baQYIyy8;B*?-poCE~th$BP-BMvEX1Db5`FNn+OXDZ&_)h4C|lKyLgsdaI{{Aw>?6Gxy>Kc+YDrHBq<J?UVA4OhQkJ(b9n(jSO1~)8j?d;Q0^s{1|R2Cv~)|e{@Cfr?5c8TnF?bo1#vzyIcd)aU!la^ll;D6tb%`a~OTD$u#|38dN#kUnA7oxmF0_HAJ4@#Zxw@65dELJ>c7`lro)<06o>kakAlAYu&|&{3996rNNp=RE!MWZ>_dk{Z<Wqy-5&F1b=(d4iu)!libp2Hq0C!!<k~<)=22#uz{c>MVz^4ED%#9<QZsWj<04!I)-CjFD`l1(am!mCFk$Aa4iImi=61AldQV#pJIB|Pe`=a=y1OgIrc!dH^ewf2q3_aT_^rrYC>L;DI=v2<~B)Fq^zC2;X`JV($ix+`kyF>r#KUsbmOsD@W-z)6v0KFXom4goB=FPf~J%UrV5*KNkiAs!nU6(B0H->3GielK;TePpum(*J4^ySbqzGJRy$q^_1T%|GgJO%7!bLEmjg}~*tQGb#$@ED!xS;jv_7p3Y{`Yk6M&mff+=H^eA%y*%9{G@zi&{;V-;OE%JZD^Qn6`tJuXUrSJxh^01XIYYP=?}h7F+?mJhu^`RZ`rqWetk^hzx^L-WyVwR(DT@$ssQ+u2C{^Dq7re1O3}i=j-S?T%jmOG?CfrdOy8i|Ugm6f{h3?_pyR3k(z^Qy<!T8uEgW67PHOq#+z)$X_d)lKZl!oY90CtDj6Z9-n5Xkb6K$d{H|=tiRWTP;=taQSn&bp@$>>T74sM^k5RNridC#HoVjG?FAp2Ake2)R$EdzmFYfc>w?pL9#=x)9r-J+l~abc$QL829;lH>d)T~?a0|Sz!$3fgo?N<<#%3vN_$;&{Jz>z2D`8x!>*G%(H%b2F+-5fbFu4qA5y4-?q<_izCINrOS(hZz1Cv5Jd~Xpx3NpayKWBTeA_^Ycwa{shS*Vt{6sU9~EM@kJ@{H-VXI-c^q8KW{$EdLg%n*%mq^or72vYjjk$!d)qtZV&efM1dYD<ATle-IiUcpTcwda*{0Yh$w{1T|(H^=cP_0aGwUj>QZ&}flN;Ta6nCP$jaesuw%%uCZM%jx`>IBCFYAie9yv%Lk;rhz>C<NNj#P_^iA%J-5HoyEA?t3G)3$Ymy}Lwm<FHgm&0A~;uy`XN$7{r>2hyOl5I39G@B-dkObwIY{J)3wR;&sc3rmP`krIxY**uy7gJxS#m9QGO5^kvQzam>59Il<H(32!SS0JJ-jK$-jZH8oz_>`lDX>s-+1b8t8^Zwl(LA{>T{3E${Eyp_rHLoFAj{x9FWCsn-;M#DvtxZH|QT#?G(2sL}rTj5wb=m*jpOn?-fN2JW9uE58CdG5ci#;=#aESQdb`Hl8@Q6d6wlI3K4cFj{)O`9h>rnpiKl8*t}1GJ4;l2c`e@xb?z~d2x~CvPzW)C_`R5xI7Rsl``)^q8G=FVmvnnjJI<dZl!(2J=XpMaIXRr6=ADt1JZE;YvuL??2Yd*XrdxB?%7Vo5{1<aF(lJyi?wVy5j^2k!j@{=7b^nmyp5nR2=+5uW?-FsT;(x%CK6GY0S-mdA0bJ=rGBH*!DJF_ggokA?c^H>eXPDF&fJumArRf3NN9VW6Dj0=MbfD?vez5h9YV+Vfacc(7_C-sTm}vB=teuep@xa?#W^t(OrJJSGpA#gCOx5bj((Wl&lnBMJ~4H7jZDiB=hhg?c=j2xIp#9(0k4n?8+loex)1n`CVFW9$N<a<xqYP6OxgJuP?*eRAmWAEz+=}#m1v}dOW>UBOCNMMEqX1-VA3K>AoAMpzxKVpKp??5J^|T+-NZi^`PAu92q}d%a7Tx5Ixd#ME?{vJ+XC<G;_nJjfstS*NNRF>0<ZLkxx>&m<PscV7Lgr7k7}%(4rt`zaw={U%TcA%njoi0O6vuby0`&jqWE0ONbCH|(oZvX)Zg=le_F2*2v6Kj5YC)G0uDOyM}{Gv;wMv3bkl<42OP@)jX(_78dS{6IT0wKos8;?fEt6Z7W(8@^mt%)O0Y&Ixi<p%TOjHI$yhP?KfaP=MKA>X0--j`=N;)#UAYIaWJIU3DBgy(>V}f2BG2z?LuwL%q>%X7{!#LI_cVEey!8cWS43{*L|Ekekceb!Cp9%c0{9_nPr(aXL~8(3riI0=^}Ii#kORe(hy*`}5_xM*`C5{cK}qFlAkiX*16ba%U_K-dA44$C!bukwCJ02Ec}E6M2D7JvydP!xZf#0zf~ij7A0xMX#afMfN8kv`i<Ni$)7`U>j1q-DUA~G{sxUtoP;xy$Oqo1IK@g=QAV?au_yFOKH!~TUvTB_tLSn&;<{XZp$w)}+S*fGKcDJLWA&Nvvn3R1TOgDWy*K2B@)N7*<n+5zpHqs{{z0Ig`Q@YhAXD6_OQ-%F<5auUwb`fovUT*szO15oElpKaaZkLpILNw`mWTnL%Y@&m;Y6fwFt8Hx&<di}M)7DSIc?<<9q@St5x7cgOCQBZc+X%u>LLjigegduW%C6j!9GE@ZA0OI4qCYy&sf!^8qA>;(ZZs$v!+Y_`QuNhJ2~_|aZY+7aXeK<+?rf(Vl}cWvUxc%2l^s_mzW!3#dR^p4EqlzG45;)v`QVAl=C{oZ_Dn2{(&TynAXI!8_k9LJ8xAa+pu7$TK8QULA(m#IRKEh8`S}<@v@QosjPsGG+=tqTMsgl1lZvovuR>lA8#mXE^!Dve!wIh*^<6y=a+WDA!<JAXqz=j6Q!5VT-TF=@_(Gy*LPqrbf90m3kws&rO#Sz|k6iK94bCGB2jl!46<OoH8OH~NxQa0qTYR2O;EhznS$&3X#u9J3;4idIK85I<-+buybXN_U;i22#K|M=I%k|yoXqOj|AQ`IfO7ec?Dvzywlmz!fRmME^-tm;KoO(P3b6JUH5@DSlLkSGF(^GXWXnNxGc()ykhlK7A4f#Ez%y{vje0X5ULg?Xbza#=2T7zO98%PAfAc#L(5D~zs`pbeIPQVlS?pOB;{10I4R}fVoC4L2hnR1woo&K;-O#uh)&hZ(CCF{?Q)dmvf9`N?88QwT}u5W3jv6;~a46cBqf$1>wdhDsdEBw2stU&CYtibnJ<<0su34;KwI^`}811h|HLV2PsCWXB6^%1g?KaM5hC~z+tpHtjyu)S_EqzCIs#32_bND8tqP4$U<7Ew@7ml**Jc6p`A+OJPZn*Cy0Y6x3echXl-KXti8I-4IlM7+ibss!%ILA73o)e#y7l|6fvey~p8miVe9Uhn>WIV3C2hA?P(9<D+?V#*yD{m@nA^f-xNEelU0B$XvU-pe+%t+LadhV1_@ybv&QXl<oEY0x4Vnt<i+2O9+Mn*u9f<njX37BLl}(g1!wr&KL-Fn1ka=dbu(Xyz)5O)yhtC7Dqi9bL+tq-0byc(T$<g#+gFl}hI_l@Tk!0A~I}rLob4VRCJu?$FxVh-7p=3>ZiT!<V5CQsTuaBm?qfdKxX%M#MSHwU_1t?pg)<gSI{B;l+y8YRbISG$YCoCr09yvU_-*mB2O@J4=R4Mcmu^0l0RfY%U&fp?Gek3T$f(Wf7-I)P@#Ol&kA|J!(T#_-ah%&EfhVotMlv;D#$%NdlgoldhlKz4go8IcN{(#m8j!g2rgp4ExX?I=83G5=>$iA|9QAim}9!BJ1a=;h}M(+G33-7al>kBDEQh(`cv5_IPseKB9%1I}3bJwij(xdG?P2ode6exQWH2^~bs6#uUt#q8j#^P)h+lJx=7e&I{N8S>+IqpH_>K>%66D5vRb3GoNEqz_4h@NN}2D=ydF^g$ul->1j?=t)e2*i2%p+WrGAAnvop!onI58O3{SCXR=#QS)M>8hyXgj#3oFzFoieQabw+eFce4i8KKQkc_fJObiyb$gb(qr@{Eo6nH1tQ>cVy9xTK5nqDENIe~(#K+eASP+DAMw8AKQ?hmhv8+IQyip$&Cly&yI8^{<tYw(k+c5Nu8tEaH8$+(eRlA(xX06%9ay@)E%4sn4XnTpapMl-;0^13T;s6Rv6aZoPnW{EOXcMf<{qowEH%(}bgftW1M}1T+wG&at5ercnFKE3O)OL6zIjm>H;>Cbpmkn=r9(nb?@tb+toxuo@J^wZd|)4~<up#o=UtPi+u0s!{?bxn@QB=|()E=H_gFVGTfcC%ju8mWgIq(r^b^8NJr8bUeiJlSmRUO>fjNV2Zi}Pq+95E23m@B*M`QECR=TV+qL1Cwcd8k-$e=&^Jyo(SSJ!sHFMl7PF0&Nu|X!(4!Ci)RE5v=7NI;6U~w@;`b+7i|CefL1)%}1~3qj0vh3vdL+1R<bnT5u*YV7yxhV<S>$<MNia}Nes-z54R(uRdml&!x7Vb)5DEQdftHE7BH6X4IL^kX^B~luPN}U=$H1Sw%so-@1|}qFm37F*j*{Lu-p!wapku*Z5jFNURFWcz1l*U`fZ#6~7U`VZVTa~g@Pf22)}jx?0kAsN^z&M6wKxEVHU{nl7PM@vgX-*K=U2q*gc?(^Kh7N~hcY}wcPunp=mB`skF`6P`tvopXxp`UnUG@io*k_T8rnZO<^a_8CAFqoc0<d?MAYGVWnmfsi%WE<;y*PCUzj7}pYKI1HGLT6NsB#64^vw&VESOUDkvjvGI@Q7Q<^P!%;kgxe|9?EyxeaaDRnblcrp%?{lr9|&{>!b(PTq%SAs(2eIhp{qd1!)CZhE`e^hq9n8!rpX)6`}x8KX+=zRC3m|s%%i%V?@ncO+7H<qU^)i61`=M#ID_lr9hBD3h&sy>S3Vs{gh-9Q`aX$aieYK2NG(?-N@8|mllEPFAbJQcTr=a=*#zZtZ$O`roR>bLr_qI>{Tz*Dq^sgHP=e{G1`$<A(F>W@ySazNg2-n;vHy|#cQilC%+c{5Bn9vSPI4y=3J!c4<$?B8}xTI?2GqzM~S&yPqiYnE~0%72}z3?bym)WmC8BnC-?dUyuwF#3nHRpUjkK|Sn}l!}AE^l6q~%PP$X5}nk1eLf)W0@|JRuSw<*q8tKlt_CwG!ZNv%Z!9PJTS*~W1>!pu@63d<*s0K`d8vHTI?EuLMt~!zmE+>WlU4{Ld%k~ou>C!AZPj;y_uRLF6zl+c(UlapF_p!NrA{~*xPW?oVie_<vcRud)>32CHHWsLz;x2XUREf9-*NQ{DBblNO}^#A(KC^cZGqc(U~02}JSF{5ObC%uEvSKWOim!R)c{>xq>vOg9CJ?cNQ!W_)FdZb2NpZtx2-M@&^aTmJV91EW)nhDYcM?~w%~5WCaF;1S5XafzQ(8Q6OqrAqX><FT47?s*jg|P2q?>Tw2twBhj`J{xgoUoni;uf!l2;-5}N5TXz8(&i{DRX1iTvT2J#McRs7UNkv2U86)yqDE29D#LI8!jwzZtCX4)=p^C3an-ocxSz<9T59vh%|*(`{7voe%Dbx(U5*CUvGDNDc_$kufq8tTcTx>VFu*^@fFv&zBfaM=i?f01RDoSZzA<L(_Xj^_Z6<HAQk-~O~+o>UaXi_jb`w8^XoJ%J)NkwgtqxMhhF;(;~^rxG&ZHIf_whTDHYdM0834pe&UEH~vgk=?2H=p5#^`?*XP>=!1RD6?Il<0}$xQhvTRZ`1I9o8~sosQ!)OaaO{TY_$N2e66*TtN=h-cNDh7ZYaxnt;I5fDKUA-3EiIpGNUCDwl)Su0_I>f2?9)*ZH-<92vKLrgRfZ}COHDAR+Pg35eo|(2sc;$o4W|#$R6lF802%CD`3lLHF-c*HndsxbRand!!&=PL9VSypv#df9lzdroZ_w<%n%zZx}N<&iEuBH*hF^CfksDYy4Otd{C>}ZBhVDrKUUHFaR%C*oXiXXk8G9Jx!?c*LC_)=hKgI$98k@%oOK@f=MW5X9_%<4*G$NJBC^bhdb*tU&*jun9*zVy+$P+?=)H@f6g{?&OI0aF^PAnp*8c4h96n5B!~wYD()f7UZEuOKrcCkskxaW$QYVH5g25*G$J>`+4~pm<Yp#XBbyIwY9%7lorx>PS@%|Lcs-1oy2%e)p5&1K0TV{8r`Nz1u8!nJ1u(G_;Y2lIepCAO%dBC8v0NDt?jz~dr>?CR?|9nE8P^kyTGi#B9!FkOhVfCgCkXoz$0WJ6v@6JZdf|g8X^6~kIIzOfhHwBkwg~aofI3jl?A2sV*=Ohc&|7-~9)!XHowEnGHJOCUmW2x<83<>T-=5HdoIbk`(`bWWgK-!f*VK_9dq&Do+=5Go;9L5X*LE}?u$-g|qkIg?200l4j+qr!;7|I9PU)_Kf32Q#??_bQ!d#v4DyNyK;4-S_aCVKEJ<yTafFGBjY$pT{YrcIp~NR8){%$D?jnua|ND*ma86S=ecn1PhKvjG-&ij#pBaGl1LLBB>EC0^(Ha_H);c10|8(?~I+38s0nH{y!|*s?2Y@Forjr&EsU&Ly@5fnvAkQS%~~G9Z~(nl6%wma|_e!D7`fUN_&7zmbp6iwv21`HRCa^?~ok34p&(HDU%MsUH$^Gro%v+UF)Cdx4O?1DX&olR<)d@bf8y!?K;+4#gn6n2(IV8H$RQUj(&kFrv}ltN-b=SF9<WDfafN_4e+CJqCDAni2wO&$&-}6A%BFfY8qx3eOkXFF>_;k&5UGEl6%*Z5stl&iDD0=fNVR(Hh=QuDXpMrizF$H5X>&+CoE;M1wuKjlOd6W1QjCF$MzyX@_E(90Qn$_7s^1fi#zsF42#D!KykAsiExF*JWDWR@kxmyCtAv6x07(0f(6khpN&z+3h<y7`fC)ZwV?*Q0Z3CBCfZTHtR}9#VkKnrEp+yHmfS~@-SN6FF%2d4~$M#l_=;W;Up@`9(XC4e#bUR#O6PwlgDRyzZ^jEI4Nb>N1qw$7f1n=H8WMOSB;4$5BVAQ8CR741_zAA0!rWXCqN);Mr{BL01RLPAre(M0)UX4uYi8zH+MEMf&QsQTjneyq?S9q>Z-_Hqy6;$`R?xSosr+0HU*#ILx2z<P#ApzcmiMo9QdN2A6@=KaOage2VIEL3Xg_{k9z(2<lp&~(oaulK}iBkFym<CbebrGb2|?gqUcF4Vml@6SY@b6IO&Vg`@KRqtA!1ptWbW1*I}4L{-($O+1(f&SL?KHLI?j4N*Et>Xb^FuQAr#QXG#?q-+Ok#*=Pr_$_Ixq@{)h+8qt2FvBpL}oz_lfPwJx%DjL!wG-|CAHX7h3BXIH-Bo4r!A=VkOl%7x<iM}uuL0ztcgTNdO78H~Okh^e^a3y>&twBYlvAD1yazR2<fsx2u8U<8Us7{HUl}@C~i9}9d^eB0<N(v)IQkNfPoiGxKO!@&vX=|O7N~u;7L1z(5R8d=K2WJs=DW)!#2@FUavS9S8E|#uP8jWTG0~Q{O4z(HwqPbr`Zb*%83!Qnu@_1O9sr&wbh71}EHzttSS#w7&;{aLL!h<Y|q?gbR>rAXh#t~ZRsHWl)!ZE&_)H;NYv7Hf=sqY>PpYkx)YAbqUUwvmXf~d(I7qQJ}ZQBZGmw!Pj5fw;Ll!-#TFs^e<hSxi*+;ubULgO+nL-pk)cDb!(FV!j*c_DqfxRDdJ=)p$?szbq?K|vb*vzklDXetbNe{A0|(9HCNkGh|zbuva7+XwS-(%^XZVY(<jmG}%aQP@;P^K3(F=#oG71w-m41ihnWKnG1Q!f8W{)=^WO6Gagb9fc0gS6Pe~d*eFspXsya1l^{AVo5|`B!sM&W1%zr-j70~&=wvG3uavlOuI0S2mXv0_8$Cby}Bt@@P5%n!+vU)x?qewkY7MtM82WIhKOPt`fYHXh)gE4KGN!>yN7O0clBFJD<h>f29JwL-JL=xtIOEV`rhl9I?a=5tmC-2fM6q6pN{+R%sEN79>;fhi{F4*h)24tK0M9CI6BM8(_WlFo%yHk=R3&6Zrya@r9URweCjwo(82A&ey{<@Ny9Xps(-pQF_&ED!ljeJt}E}Iu{M}k8BX$WC@vaFN@?R6D(KU13)pyo#dXOONpK6d*m$DeY&M(c9*C^r0AoS27gAAp8iPdhqBP7N!U%yNDmV~GssLd~OlhRdg<rFCbsGYU<wjuNVx(@8aIwaizIQv+1OB_L_gT+?Z81s17s6Cu{$~pU!FMQWb05Ex(M|9~vj##4i`DUTuWFL+-AC#++ztLfjj>lj;y!i$@Kjf-qL7T$y~~c^J8yn>ejgqjz)m3-gIW#|QuX@1ZO@MGEo+Au$ha99eJ5Ux#(UtG`E48-o!ImX;mb~~C<Es@m_S81m8BLX09zgo5m#D((~Z$j&PW0U0e-0qcT<?$sx=ldm;D~>+MlnPx!Zh`er>GQ3e}nm7ch7*Xe?ZcZVfE<;5J-MT}^N0ycOCyL&WJKwEs`EPOLreX6*IUuIHj*KQ-3g8q<D(b^kiAX;r$?a4uqVKkYUWPm7;d_jnNMN|vVXq&1Z{z36_p@;GjDHx=iLySrQ6CK2-PMihmb6TK&Wu2k{nPskx1YGQ&T@%&-AG<6@<Zm~od45%Jh-14aFmVSMm>PLm#FPC=b^nDR8;=1$_2ubf|xC?7Dy^GsKn-z*09qPtJ!a~5Ju16x&p^I@dcL_j68P`$rrF836dX?^@6{*1csOy$zgNX<rzwym*)V-C64Dw~9u05Y0JssQA-B$jxT<PY7F+%G9)J`mPDy2&&BXzGz*$_gH&er+z>o-~Hbnf#1+dh0w(x-C5Zul+T#Ek?VASmFFVA~iY9-WO%+r2}F^ZP}~lSVmXe|`Vyo~>2lo>%wn<I%x2vX4c=hLMn2xVkh2h3QwN`4t?~NAF1Hj6{mV+7FXwVWOG<;f%TNGemtnEw9C%BZiqmzh9DcmFv^CkR_dPqsH$-Al8KXym6jG)+5Fiqq7aOJ~n%vy{mK%jGV3__2pg@F3SdVF)7_2_AP%r`c9S0-d5E&<3S?*o<$H2z7p(udb;=cYJLz0ctIMXMN;MMwWmYTx1|eVhJa|z!ELppujkP|5Q$1BqAd;)l7578Qa3%^JHX+#fOGN-UGr*s*b?KtySMv(*>n!RxQN&S*6%v;s+o?5)k?%|FmWr5>TXfkD0+o$zbPV*cGN)Qq9j5Q2C(3Q3i^Tu01bdNfVGXKg@KtHV~khqcj>qm>P{&CkO+i_?r1*#ue2D3FCg55NcRpwfG|4L<le|KxqUINL(`GoN}5^+L+9NH5}%s^A>w0e3L7q%=poP%x8>6t4|P43&Al52x&U#NSYTu64b_;)A>wW#uBJ84A>uMWTWhX&H8cLju!CRxhjfqyeYQ@k?mLTfV|30QOyM@rdQ?>vKR&ax&sY9huQOWt5WatmJ|B!1I(H>5{#Q@TCe~y!UJrPGdd-8`dlqux2;ga3#TkVkYlUy0NssRJ-HfeLIoU7B{bqpVix9Sa^1Y39Qc!${@%?>#c<;r!85hsG2i}^)y$%+~97|XI6MV>7>yuxj^cQJmKm&q<&P0_#lX=ic2#Btg*h!>#w6NYAHGd#7K#){x5}%uxvshH-ol|B37oxi9w*rQ$&>&ENga-*cphPAS2d+W_QH1*B!NG%+&q_;IR7ilK#IU|MAr;(x;6nHzWYg7&->VdEv~B=ZBY@_{Kd*1Xe)ahR6v&7{tWAQv`+#`a-EJnsRm1N<Ahh-FVoitNeGc^45;+&)O82z|35xUxR<^i9_%q`9RpjYg-92-h*i(x|)gSz30|BmuDmtmF%9vK&9q$he_15XmrB<kK^HdjgU-h6nm=|H4Qij^Wx^$AOq>?8TM&P@3oG5vq$Y%FXp@TD8%I&f}KG1cLgwGv)6wasqFMhogq(k>ptagG`z=sbqI4j)E2WO=(-&rdm{eKCqvww{rTh2J4OeX)6Bl|m=>}MraRtk->Mm{2;RZdHt{O6a{DyPH9lE_1J?l4k*zI)?ef(SC0FG5k^fXD->@o<6-n_Jr+VV!O>SvFyGk~&iwnNSIJC-r8kF?#f_a6q`(EGDIuK!5t8brybqSLxJ2caKQwle%~3AKh!1g!SD)TD?j>{U1$iM|5*J{_h9=d>7x@w-U;?eEIM&+bKgA89tL=WyDg=is*Tvqh@m0fHiBy>Ml+w@2;QLH~l#`tJwSIcTOL2LNGFGm2(nt8mS~k>EOjTr<F`%t&x;Cur7&6V8sYo%AD9rkziEJv(|6<E>1@y?dY!BNW@Agwob}~6h=8MroteBp=wQ?xOGXAw$ahy^benZsMHr3I-3Cz01bmM02~}B5{V=dfjCXGDAM-?LP?WK52VCEJs?scAp{Kt${0W*00S@>K!5<hMDp1jqj%8A6V<p@Ur+t&rEyyz6MXaqX=}AS57?v*u>Hl@upmjSmDVawF&7U$M6Ew5&vopX%Na&p1Q*zbE*jlfMP?PwoMk_deIC@TjOa2U9*t#e;p$X1w9v*V^~s__P+neOX9;*3S_w=uqs1|qdTqoY^w-02&+vNa>3~OG@Oo#xN%Br}59COjf?#(9PV*2&4zhY;IS}VNt<>Ip9VFbU!U}J}1j>6%$pT(I2p5|2a!&_X?5$$O$TJ~6qOJLC_Qbb({B=NRwN5nGi2+9U0>(so<<0jCUyauA54Hv~^VKO|=b?pfS|I~~t)H+#)egL26VHnB#jDSRX~m!5NMBcrT?*~|UQoIdwz#*}p9(QJWC%q*OBauC>55Aj9m?FVL68?hs0f>_7vjjLa)K5>FQ|s*Mq{6l`KQ;67jiu3p~>(eF{dvS_4KbM`vh%%tuU6UVt_fO_0ge%v56^Qjz|OTOvxu<G^w;w_-^KMG0^<o8~jLWXrikV_NCz9UK+$_ogL_yqg~4|OQ6YHv0hI-$Up>XsBT9tb0~#Dr|O_Fj19gVn3kh2z`h(clipo&FX$PN=xu!u4~W$VZWKHr!#`4m)e%$piaihQ(R$c7o4y>BuyVEhj{Zh*M&a(waYa?~A)p7r+PJUH?*h-f+RE=k=k3fKdkyauk$xXfvLRKreZ{oOGz#%Cps69#-bJ{<HVY+zhdO8gTvkaSz0yiJvwJ=8(6+iugW<8k;q3S7ou@ykzc@&s=;X9aH(mfr=KYv~!3)F#HcW&?t!~4CR!JLmhLS3B=Oz|f1||QR#r^1^+-pNTrfQ=wItw6Lh>;we1tV&<zf?vuqOFbMX5O_Sbu6pJY`P<PU_=%FM*;t4D3+k6z8P?kT-<0FuT>uAcBia|uSX}Wk^<cH-4?_Mtxg=R#Hfd+|MZAho(O)|SGqU`%WAG@#BvAHsNpTWQ)CYOp`~dPEvN)O#&{tIGIB@K-f<1Sf&}`>`FUiQZ;(M6N}Ri;{dg(#+XEq#(mo9N!26hN6o&vkWg->=Ffpt84?B43{V^}z+NJl%c)OnzE>EGN;}jQk>e$G7(UGJd=YSx^diCKM_=v!f76L%3u`<u8y|?Z@)8pd`!(!K-5;whvXr(<bLYJ;gzij8DZ_x%_VgXzU$vDJmRN-CBCdw}j^C^Di0R31C#F5r+jIHSKaVH3VwO<sKQ{97VF@uIyKc!fNrym<j=;wnD=KP!^s8;>1%%R=d=iyRLu(be0Gc0k6lz<)mOG#??f}kFg50rLaj4Q?KSX0^<G!w;uHiQj5NSivq)V=`74O98`Zu<T1>DSF+jFL!K;?5etUB12%T$nNy7ZL~=$>h%$@1~XdCYU`7R1!)Z!|02b=S(ZfC@9=KPB;fRyl7cwX+dOQ33}oKVgu<zeJ#&DIM1UV`C6<u4t?lHan)Q(QEgAYqQwwuhn&E)fYiw8?q6cRTOp!AYv_5?P8GUv$kK@1(1aw0X)2n%$sR(*-tE2J#gXq6VK~fVB#j5qjQjfe-)(|}0OjrW4M`PpTSBb&4s;d;oJD2ad49BeYv$8Ku8Kbp_o3P#SIAu#TE+6k!@#Vn2kHgXAny$nZ;Tv37vT_uWlSp<Z$U~p01B?n0I-`*zE%J@G)x(&O9LgBLZHyZr%g<dN5?%d?&k;C;jW6rc8@DNcH=OnX|2VN_LYmAy_qg@rpJ}7RBi^uvC@=kqrSYfN&S3g6ZBivQ-Q9Sz-%g@ZpupnPc`+{8RYMt0^OaEj=@|ebwqS+S3yCQV(A0dSJ{G3=TnJx=q<<&Gpo*X57%v`xTIIFEHkdPzcq)VZv7#D>gcQf7dd_b-?sI{&dAAO=2hjCRR>PlCwfCa7w%TOVspGrl1aQ11O-KF_64RT`F|&Oy&QT#@$LxN)!<rHSr1L#&6Z->OyHt|4Ek~yEu*NnVKj#XhH?vfIBShRSs-*>X2*3!_bG{>%U%t@O&zR~+;SX<3%;FMORDGn0f^3?loRI>@a5ho-vy?W?VF6vBe>EF#91wEXr{XN)npeu1I+Wpl^^A7dG2f^?+p=){1imF;*>U=f}1O`61e<cXnc8@jF@2IxNzvpG;K~l1Q~cY55N&q)gVE#bZ>1TV$iMu>){xET!`j@&PU3w)CPk$QvW8Ton=_hfv}eo(T)q<vZR@HF7+o1bcy3VdV-Z1@R3p|4hK@9Y}dD|oTbEhDHd9l&y}|@v-&;v`8Y4EmRi3~wr&ykhTDf8L<<?+mKRVDHkc<ecow}eNOt9ewy5z)M{4{NZkM|*0UH*N;5NlqHEdV4!J|0tHrS*_o@dC?o)9$2ld4T>3z15QH>a%vhLzp{A>a3D%#{gx_=lN*sg+sWAJJWA@v5%-Dx<A7O5jbvq1Gnp^H$o{*r?7LGl<US;SYhKDxP~ocp9YGk9Mbe9{}&anw)NKl&Z@n<DROZw9FbSj92XZ>7V--To+o4b^&p<=i>q8nH1zJWm92Ph=&M&UmaR4925Ffhcj;eVS2D$;N%dEa*|}zmc}Nn_IB)aClIBZg|c8^`wY+pUNNDA)CG)ui~3%;P0J$0hXOx*mVO+a=t9eD$urf=sr=V;<Z+<r{M7h*x=Q<)k|C(B+!lR}b&RlCuSb88s`dOk!z_Lyf^4aQ^SAy26aKvwLZptqal_(k0VrjTfM_QI?w4vhtVzT69`{H=<Yg;K;#?Z7Yz4ZXY@5O1U@cNth*H_mnh>%T2$_E(BK**b@pkM0cUMKVD5R*UV8=Z!7V4TyH%Ntw^jx8!k}K@=v?LSjsBd56x+nK&-E2R*Q`1EimpVLyEgqeq8%8>rajQKy@oyww6H~kg4rn9;b!ew!`w@~6*}5^}#h*#5SeF>fZc&7^-6(-VgUdRj=eMa4VAWVeL+J99N=bG%X@JE`<Y^=YODT}9rTOCVY~bE`_@2iYNbO&UFL}!qEU@Zp4d<m&bMat;>!iY-7~3SHl!Yw&HP07e$X6?gWFxFIC%aljnEkMJo+8l>$CgH(>pj(`fPN)Y>A5#r+djO)KmrRL`f=h<8AZ`89*!18dgM~!w~&5{up2Vx&d252?zJnGo?FUo9A<nVveNf<-6Lo|Rl|p+1PqRA?WX<IC#kRUb=Pd-;k0uX_$k$Z;940Y+Y%!f!F245!<aZ<ck;S;;<xe*m6Eg+@eY3Z#wVj`Czl{)0VXJbpo-0RMJa&-h4-Ect0vsOXWx^HiM}Oa@qN`E5aJE#-^YZ*FuPS!cU=5zv>=zG=6RHe_SNz!X~$X?|Kn=@yG(CiCqyI@C^7xn*)ZT^zZC%Iuh?9XH!vL7dVve1)T^;FvUG%{5>j-tfgRRQijwM;81+E$I^s|bY6XAc<9n)n<cFaJ`B`%lPBX6L-qNjjEn3cGz!QF}29Hq+-8MGMdF)838M8X`y{9!0%_dMaqg5<d(U+3@*$^3yZ<{G1`vWHj2+tlvmBVaY>P5L8P<T6~)*$6VrsO%H!Fcp$z`?)+(~KJ0O^k66`5&%KKpG&-5t?8o4#LFyud^i<_$2{ev~9)taKg5yU|wy)a0>VEk1Lq?Bi^9@;g#|#dl;O7wg*d>K!XQ5odP|Vjbe&_GA>q2Mz(y=mRComL)jq?u9n9mGTvIRR=bQVJRgXTji%K%<>)5JNV8&z9AQ$j>i?;&*v_IhLojQc;o=Ave)6PhOSZk%BR%Ys>}U|kOp&LFGS(8UPGrSM%pzbQl9|N_z1%C;pf~!TP;kv?!f&tX{%L*pQD{v21&f*cKj86+nc(81>If=Ga1HKhJ;4q9t}U9+PyVAGIWTV*8F`Dh3HzZ3SA?{A47Tm2u=>{4`~4X@P<4rPK%Uh^-7N-sdaPtB0vdtJ8XY8=<Qy&=TTNHu54d{OSyci>vNEi3ugT-nlqZ8?dTm8TC#=e!yv^&P3sTIBo|SJ@65r$Elsl|C2airfxQM-%gsxCWz$z9haSKd?xB~^AkhzhbHg|*y8|;aQ0Vv%Oo<eQ3GfAt|YC0h|=X$jKE+j0;<h6rbQFd+#20@2s;W{);aT*0EKQ3x|nC5E<*Ud);qAz~6Z)0i%&#SCI@bZj1+SRlemEWk}KY-c-SSG84<->fwr>R!F`a=_rO`2z)^y=IGKp|Juk`16)7*Irj)Yc&F&OLJvP7_tA{Q2m3b{Xy-@q>xT@^UICDwd{7VuHAcpQ_a&(iIZm83QRc0kjDI&(qfdzDnR$mWppmB8fMF1@M`9%1vpp19lay5;pLw&5K&D`vrV>LAZZ}QGam1R`)Oo7^U?uJNjdMq37o*;ta0MkUlrr&QeGxFs=nCo65J`-!`-r5Z~bZg=5B6t5X0C2QTZg{Y8EVPIOC|D53VwkUfP#d`!4EQ>ES_94fe$E7l$!kBqPf)WW}Y1sno`0>TxuBePkp`k^SS&^h>qpF*uX%8MhC{UYR-7#*~+`V%wC^~WQusc#DWWb#WSSjh<@Q#VEau%LI}c-O1T7?IYV0HNNa*)-)?(jXelHP{+mg0f1#8huAxT7ejn+$&OgEmWp$*@L3jMZ_CI;9(S6QL+|@;0}nLUbNyG20<FNeRepGZ?CvNp8*vQ5FOajvN)Nv4`&R(O>l<BkjRa;=%6t0A*<Rn(U}6TVd3b_nQJ?aMkUbRgPt4djhU=^uZj)52f?BHwr&zyKO6nf^goklPwen8EAHlf>%EX}H&YC87x;*%59_p3{ShSVQfcRdKNOVjdRAnBQ^ji0xu%jY`dJeo#NvH4%zswD(kn5v2nnD;YE#4P1SHoJeN?cTq1T-G+)Cqu!y8t7)2U8doi$cxOGp$rrn5NkF`DaHdI>|fmRDA-N^8PCsgjg)kC%G+1p^?<V_dJ)`6UIDJUOduS9^ej)~=c2`i`Dmtx*jiKmd~jo`shPI1=nClNzbO&!<+nCf*=(@%AF<@qhpu)N@IqHo-!#;hHvzcYNmRw}uc5SYoG~5i?MLz1S4(%VCH!hS1s<-_?q9(Pmfq#rrlom?ndm56WP`SX49wv1Lf;K>|+lqacYZY31+;kRtCKi1~PM%>Th?6RZi0ulO&F8<T$~!&Kk@hAtpU8q7l3Zw84*<h$%5H(EinJzNjw2e}7G|6rXf+Ox1-mdnF_N3Y2~*lP7i_RJ)=ruXrfQ>H8+Z`4yjHZq8;$7fO5Dk60|J>^v1)!3Q~Ee#0IPh((*;Mgw7T$O_cA`w!r+o=#IcDJ<2HoY*>X}Us1-a`BeQ)vOt#69HRaQmVYgp-+#;$nybwiuQna?a*7W}g~@O*DTWTgM}$sTyWptO4-l$raYErOpE=R)wY}9rG~I(cCP>lsyd3JFLkoui4iCCgvOv-MzrO9ZTm@0oJG5Qa4LDxn@7j?YsDKAeDMq6ga02D9Ii+L%>ORf7PQ=!T{h0`y$sMtMLc<X^o4sjPJwl=H<w|Y+<aL=HnrH40zq0m?5BpB_+5gR!|s3D9IqOw(4t#Dv`4%`|8-HXSCM>{jW!vGN>4mvAzdse53;CCGh057Oz3djUlDUvR2C$n9G!<E}`L;NOJ|w4#={hfZ$UnoRph`-u(q-Sb(?3(ZwU3i-|NjLt@M^q*rVF>zejo<Q6E#><AG03}#E8i+Guo*DO{HnsgisxEa~`Y*KVKBeJ9OGIFRco@IHUzQpS|k+pbe5cxOAjD0va>B_48wV*kFc!4B3u6&=7jkGDCI4b$jnVc$JOa#{l4ewIDOS>aAa_?7JYug!4k4%kBoIIH-l|Uj=?qZ&!255{a0Uhvu6bTM&y!Jp&LkKXy4QRt-4~JMlv9*ADG-Kk=8n6_Ef2@jMRqjhI6phBBajVA$6F(Wk(u^Z#XPgzHNn;;As31UY#0BE0B%?+r%c(r8G7Qx4n)zjJJM1zvd5b*orOcOAn6WPjlVyaT9Stv?e~_QTqd0#%G7=);zd;%5RZy))@vKI)WWj8-2s0^U@fb-cd~=V%Xb2cBE*xJX%tYbs1r`}86V&aQ>fA+=)gL~2mW|6=-5<nI9LD((kt?F;;y8yAV23<QEn1*UXFf1Yw;Q?FS@Olt+dc87D-Wn|r<gh8<JfM?=sMf6oE^)oEtHy^w<+8O4WT4xd!PNTFXNH_>Q7yM1vsX+S0Uti1ITP;R2UiIqLtFx1T4S24$Um|ba$G@i~=w!Lbam4d5Y+3fsa^a{k7tmmOsH0P%h;OmLw5B5@)IUo;%kEA4GAfzog{i05afQROi=fVY-q_HgI86u?ZYZVR-1M_Yk~PJo1m+P8{g{ZY(EYsd#1|v8_B4D3C&+$g59mYYgOgvQw~!lT*=7YUkmm<V{d0d#P%=^<rSfuM|vgGwo*{aTe;fd1$=IaM>mtmiD$J0h&2Oq6N{5LOI^FSd?rr*wI~RyFv0_SsN(5SYx?`O!-KK><c0vS=qPSJlXMtJ7c}Ip+V&LW#@S?=O<*#Do(!3j(2U)l`|Nhr{u)NFw;;H0}`$~)R~X_6nx^sP<mFDYXfgrY|UM<uGW;)X}`eXj?IBv=2^<gk?xBm7iI;<3>Hr!k%%0?RW`9@?04XvrBCMc`;eg%GP&?xX&L&w!p?kkee80}`_Qq^B%ag#&txmzUl%DB<Vsw9_g9hc$o<*%TwXE3(QyXqg9~7SHnyErsb3>-CN4%jpsBBu@X8;#1bVI*&b^B5i=teX9O5hHO^bI9EHri^T8?y&ozb8J86<os<%&WRE^6egir=E!baM*W&6^|oa(GBF#J?U}f1%srNDMI#X%9a<_<cyVI<c$0Z@q7PG0PD5Q994{=Q{5q1SPzJdqQR$vFt*hbn<+>SN!m+c)!6TQg<E0Du_9@f@~ZfhNn0WC^%+E*YYvnYm>#%+O`stiFHC+!506rU^ltPHv#0OxIl7rNkCoJksjj0+iy!-AWeK}YE0-@gjH?9ibp7cWs#XO2ZhB=w!zU0lWSlnh!wY`vsb5RIT-;6DRT#aXHfy^Rmc+fUV&xljuo<k2qi9IB>uQGl&K^m02{vDbkGECfNy}jS(K!xl0823F*ym>L6>nI;)ZK3E2S;nx$zhIQrw_2Qx_8}v^y902qMqDKPU(f(jyI>#lolZ=3I&arW+c~;p=zaMD2Dd#1Lbbq|5#V_hFMuFr$L`Wxju_@`eFa1rbn+vD&D*#$gN%J3p$ZNKsXvGZJb=6^*VI>><L~rK*6&In$b8?5B8AfU6HXMa_8oTg|<F{38<(rSYt85d^*ZA}xbc{^KTmz*`*R%qU;67_>)WM1Xx)p1SQAw;eUzG6Zer8hCEwCc=KJL^2{9?66+;f-^*2fi2px3MwPm0v%&miqCe)PT#mRNrkvu*q4ov67>Hlf#p;Kj6@DK4HM#j9?`&Dg!LDWO^FEO<GmEjsn}HL_Yu)iXf8YMx%BFXsZVWt7m#<Z0R|_H|4l0`fnB?cgfCng{)AXR(C7ouV<PpiiSUWn`hzfJ#AJkcRSv1*FTW&k;3IndABIoPvuMMo6)0*C7rrHnBdu3EBt980BNi26H4?659akJ+tC@_g-_!N~qx_?BbQ7#^-`2e+94J;<fl+B@^KwrujJgmY7%SZ+KONeqVXOP_5oy^xz=3ok-1r{1-#G;}ftSYuRngS=NgzJYJU;3X_x@@Oo>LsV4V31_XHw8R1A=?Cdjreww?nO;FV)(M-j_-AQ-@=Z?o6TU7gE<J$uhAvk@pLlrcUX_QZODwV6~izC=Yg>9o)UG#5L#MyOyY<$b3r2uK4}PmL~Ka!^R0p>a!)ZpMB(mh+Xi0K6AQAIvF;}63AQy*4%}T)J(?8#KyF<HJ`(H9o$yaTfM~PwU0kT^olUJ)b6O*?TL%ZNY~)_X(5QJexle3b_Ery6Eo1%u9_>*C#bH*`^~t~t#Hb%xC-b`RU4{9aG#spemQT`BW(die}|&M0ozTgCkG4`CrHnP7iPXoBCo6!EZ9eX=Qe-eRK~7F(s48#XAXl{7y6fG-38MOgjhSLl!br6ez&8R%#ju)%!?7I&6yZS4;X8;5~RD~#|_y}7uur)krPdT;E+7+-squ@y}#Jk!uRDkZYSQJclGvK1`)=lH_v07{Ei#@W{#`!K~AM_-ZFD0r>*jSBrFLTwC41cZGVz|>I<WU|Atxx%6^vI6im7v^g4F<0cElv1oLurw%T%z1_Hje_Qeh=a1rc1(09Bx0AhY#j|sB8+JR8PQ6iwGXa0{O#ko+r1nCEaF9$&Lq@9>FU5s`ns56ukqU+ZhDna6ESzvPIh~Kgv5JXLc`zZC+Mi}S0UW$CCDrP$B3<>8+zvPEOB1))PKoYl2hSXPJ!W+Hp+KB@KB*Hl$*>yL%$eqk^p@7c{R68!UamUz%4_2DT4ImU*c9l<xHK9+e*yOO5h^2*np6|h=Ly3aqgTCUuk0d|gr*llHf^x%!Ye8=>h!-HPTD>-F&pCx?#(4E}^3HMQl!wqrOs}do`RbEF*OWR(=zy`X((q<&^J#K;9b<d`Bx4#Z*3<ooOi^f>2BA6ZnbYj4!Mx`NfG+48R0G|2v4w#hI8%Mj2?aPyLgO;00H7l-b+iXk$1J!wm(EcXdgiaSy;JqScS<nr*iiZlVsCg7=xjLogjkZP<q~Pl$Qp2h;)IA}L-d0MB;a{@fuhYT@V5fydeHH1TPj=(ohKq*$TChp&5hi!`NbH4y<ve2VOg<_!}w$W>bNbcciaj>+EC+>Uh9)nuVk#w1K{8)Z1YUo7V|9<xG?x!l$UrQ9xpIr2`*4XUjwG2+<?|<TTiC6rgAf!t#!N|Olm4$IX73#$%BP{7U5!eK?96P<u1$peP2yO+ABMy6^NpbC=E((X1Ch^l<{15{72|fD?!eLZLv{$hWA5bP<Bx<J)sI)(BOkV571~6)M-*v9fqN$&Q7yT0+X4ZBU!{HRacqTaBB(RQ8JCh^ObLrB-@e`#bkrYaH7vI4j<CK+i~S=!75Cb_3!@Tb9@{<VLSM%RM^&&J^%X5@3%6lN_4(oYlYNeZGhuUH84^-n@w440^3^4OC0~lV)c>^o$z8M7!*8<7DV5ZZi2@V-9%OBT0j)uFAQKYGq>uU6`OQh^^d?apQ3{eH~l8A5d*v!L!=|k0ZYtauqDa|?@-f&>7J6#%|6{{JES6Jka2FfH5acrV}H$7t#BNcKQr+|?oCfy#M(Vj-0+Yx(RBE-o;P!#<iM{w$`(01BZ8w6y~z`;P$*iIix3sTb|(h9%os->?K)0a$4~^PAE3^;4m1PGuOy(LvuP2cz-hj|)_4@NUpcZ>&67R0SeI!(evu!KC@RDXW`|}~54FjJv$G>VHbkI7?ITtPP*SqnxG6@ox|p&&h!It@54cwmr<|>dTvS#qKz3~iH*1C8F4l=uCxq$s%wrd4@DXMWiLh3bKN1f9ZK$bynBPBybr~s4@Ab(~B6#vo(Uo_E7!d4}feb^^ImPxr1kn;0YTL}9kqTdIe@;Xej8`fV8r^C(zc0y@o(m-?d#EvUNBv4?H<P~n=E@x5zJ|Iv>sW~9on*_N(BlC%i<p3xYO4u2<{-csf*4~Nh~9Z7qrpu7;_$W2WG0_?29wgI7#t>GQV}y%TXpP=3^_rG+@13qB0P2gkhJsAFq@yiKgJl)KDA}%Q3nNplFnEE1@$!>-wXocbBWfl>I?&cymMju0s-H|pu(6wy9R!YDNLYSjt{+-%gUCsSmtyGl&~^c%z;vQhHgam<DKwT;fe+?0<x~e@qF=ta(ImfZ?e(yZWC~Al>n)wytL<lUQOfqXKrj7{cfHxCNBI4#u+ri=xC4mBTfCw#_<S-c@kF?7dN7WzxIO;LCHO85V|&Ms{%?C{Zi$)XyqI;E)zg&+$3>T3|IS`@y1PkZ9D~hELQkgj+C6ULtkA$OZ@^Q@f{9^3JcY4qb`RNgxbth&Jjk!HkNGQKeX8__n>Z^?aUzP-QFbh6^ru;Y>FG6MvO$Q$|+{r2a2dS^mdRf6}dgkWx3)CX)yi8)ovh*X2OjldeQDzWeTEe|JHY(YzdX&4&5ePZ5*%5lOjf0eU+U|^VUgNQhJ(%eL+?X$p&rBwzq<<N$k9_Jg0=O0b?*@hSf4JmUtg=jEQMA$kSkoLK0z0fVO~Z*uj`N8tA1FfZ!F}mO;uQJwJ-*F1*6qs`W6_t~iJG4&s@bJsa~iyoeckNAkkH^Zs1VtJ;MQL{C|*`Ow{bIu0(A3rT?R;G?^g5cbtY!>^w&arnyoGkA5#HOz=q^rAuiO<d3>4=`;u=RPn#8|<=1HS_9zyWtOaDKnM|!L;J)n6`}(Nws&frN2h4vJi`8$I8;epbdk}v@VYhp2KfP!3UpXwFvE%lN<O+s5_P+#E1j}GJL72vJWNP2XI2l|Dd45Lt-dOve6ONskRa~l4u;R>pS3jVTj@@7(u{^oOf}ye=LPv(!w?Ld_T3?fDW6;@=GxT9)ojN`U&e$pC?sYJG9*G<<pHjR+aj_fG{R9!;%gzm<bi;t{~8#%j0CpCJWZQEe`RAK%!HrnX-c>J^y-rLBu0Yf+<D8U>!rFgr@$0li(O0|7>=bmNd_A>@7pPm~qxNrGytgYj`rA7HLBn(c>NUDn&z@kXJ2{#8?C9_bWq+-G_>2mC5#L&S7jI-n7u|Ab~xNagEBs(?bqZ90%LYKkBam?*4*LhjF4tAxhg(1~qY%<BRNDaR9=hxzZ!pYkx9K)#;5Ly`5x2m?fejse=T$iX*}W;si0cG(e=s3mOc+kk^k=e0dd|!yOE!(*=>h^%&7CCk?zUV$nhkn)xEM2a~4yrqwKs3q~x(4zZLK<gQgN4xf!i>Uz9U4aNvk*yb8=X(NJqr*6tG-gv)M!4;fg0{9Xf2cDeS9T1Jnq!U8a%?}5-{hizVgQ3erQW^DTawT?mE3j;8ZY6OC21p|<!MQ{U5^|L5E{7B(WdK}y5B<OiEPis+eJ)+~VUy>&C=PN3g7M~MeXW#2;cO#vGcnV-(jm<El8?3N@Ga$ZkB8QA)s>roF=*wQW&qBT1|K3meA*+~D}ez2<g9|k?vpDIqq5gcHCSVfrWyXTym{2sqX9KyJ;`yPMIS?_LyIpf{P4*rcHU?hCd69Fh*!#C;TVU^NOp|IAjv9^6be;N24)%tjuZrd0#~)Y;*7aO=U^LtO4-(~xyRT${`6Fz3${U`t^gNKSm^+%t3prZ;U}Y~X;triXPULnyLlaM^tIIx(E*KimRW2t+JVNcIAP5y166j@|AFKaL7z>=c1i=i!4y=M1}F=zA(PX_6tEbjoWRetB{-Nm%JEI%2wu>hn(mI%ja}-X!dkn24vJRzR4HoYv)}Y|d-CD<=*J*zBuf(-4Bh+pIA#u}3N9w`uMZCQ|7g%cMZ$U)NiUNJ!p2KDEvpWHRAXrBurkf&EgaB~oK;J*%)?0LtZT#i0{iIlhQ@jSJo&wwG($vV2&V3sceS-tGj3QE1q+;7NXGJE^q|G{@z82A1io%Y%~iDF&xcXNo08V>CPd9}JO{yJQ^O}y8Whicc}xi#br}D(7i~7s+nVV4tF<g@V(sB00q~}8$T2MqXhx&`53GN}lu01af`g{7n8Mm*stPR-Yd)K~g6MG-DT*?KI*ytDVWyX^-F_LAq>^iisNM0X!}19QS*(C)JOc>L4<tth0^aHJ=9dQ5zNPL`RGMs7y?3DN!-UhJEiMw_-0Vpeov?DaEhun3_b_!x5oM-$4j6|#+iGeQ2BO)S0hx{7$mS$$z&+}%e_Egob}N-cPDa)C7-l<7B+%`*;ElQx$+%#y;tM?&lxQGAmPQz1UvaX%$z74`9*q}-h=$Ri9HE8afj7d>!zqXst|nLP%FW_CteA{16erv0L@fV;0LPF+1>?5TBtpc87UA?SL-k|_na!yF(ET}{>c|<!bc6pMNjZZkA6pm^;!{!spz0dLowdWmF!c)_@|x#%|8rJPC^8*|UZm$*%4zTA8BRYoy@U-paGX(jZIXDM&R@1=fb<+f(5HZmONb_ayVO!>i_!9)c=|&?kv2X|rgAPWBkf%i7&$M1T%boH8m9wU-X&ZZYe?LT$87z-CGL2G#=A5z=oWjg^quj<U7p-BAVzZmo5+VT1IR&sP1GYg2#Z<(G$V~q)WI4Jqx$WkSUpTL(%Qp?RiU233WJ7OA|-K4+#&($dm1Oc;{9cJ{aU$RDOyVl;TN#On;J&6kAi^IKLNfLVH*V>Y7nBw7f}b?jQQZulyqWI2MsBji2EHJI-98O57S%{CaNwjKLPed-P5trJ@q^mvCwfYndsAuv}VUo2YEa3zr9C+FXYrumw}xSq!60YxTLeApTZ8LZjzlzn);dOcp{36s*c=YgXeaEt5YnQDcy2e{zUzX_!|=teueP5Lx4wJlfY8uK$=T$^KoHPaW0eNpHMi?7LKy3S11j5j^C8+%Saab43{RU#ZCxNA2&&!N+ppCl!?|)b{a>fpUHwZP~FD!C(1xJT~ASpw_i`6<wc_u$CM>_1ig}7C!V}CO)P>g2(wn@8BCmob(V%m-&cWz)mJ|_A6Kxd_S$XEiNYb4Yyv4*_!y5Jtnv3M*?5+IQx<LdJFP~W+(ZN?09I8w(CAKr5E^hKHrF0a$mt4Oc<|AWi{fV>5&FW@yqjUE605ZDFoOaR-ttJ|+}h25aEvI(+btsRtXqRd+S7BTGU`(4RnI%_^2f`~NN3U)>LFgzQ~Vh7I9R->@zAhYHuD4wByX}m#eUsG-4E|*0c^mZfn~jxo@C+n@-DrxsZzPxuBh797L#hZ3{$0rt>|ZN<4&$K4fF+fjf`m^dIH?{MHu{IVwZYXMPk~AX{ohwrW)Q<f#0TGtc8UM2IOMXO-+OzA_Wb83`nH<pKL?BEZN}a9K%CRl?<PbA7FlmPqC;?AG>ojN!ke5JgW*ReT@kKf@eJH)&up_gwv|@uRj~1pD_g4=LBW$_0~ckd{(<gZ`8_SQYI)*L!4q>nM_!ws#w}@Q%}6qhMT>G0lWh_t_LG!_hsp9bc+z|jf~OtE^ab|)U84DIxgo|A$bY;z(DuFVb@N=02W{6{c}X~o1aB=P7))bVV7%lwc-{;kpq=O6~C6|WCr>$Fv+VG#?1YnPVaIZe`>DPX(rNu*Fb3j9}M6tNzjy&-dWtdRF1GO)tMrM`Aga6@e3?#_6nf{lMClNv^MAziO-VQHUZ>eDjK-!Ms&#%!wOQkN4Dv3=cE_xQLSBnxwcJVf6#ld%$^cwzK%xoE>T_~4B*!sSA5ZsV@KVro)w&Eo}{i9!Y=f%AEh~BsRrM5Lum_+!H!Mg(kwqDn2T4J6DI}}e-JuB0P^n{5s)!{tIhuR(?5ucvh8ZJSYY;veya>5x?D<iwzf2BC*m^9gPR5JA|2Wv%s33Vk%BZCq+!s2Zfjl&HR*lgI|2U1DR^{0b?!s<gY`oo8sya}0$^=cO2u;Gg>OfrC@pk*YQ@roF=fy)^G5K>hzCTNTg`TTV~{*h(c%GNmwju6PynDGG1RxHW%__&`G@LP6f>fr0~0ngc*z1~Bt-wj?Sfp~G5(wOv|}DR-#5HNX7T9wSrk|kFMvl2QSp-6Z(YW#5bMG*NsvdVZvAmY;1p#;KCv$fjKYSuwe|p|PZ!2(aM5Ai750Ttu)3-jo1CijxXsBGL->Fmv?<#-5K3M4!$%{7Z=N_+0mJO>qpcPt#-lJ9_4^QpCd|z*5uoVkLxN3fM)<Rr%bKC&*G-BO9z!tAuG*}s5B#7Ck~vzMe9iYS)*;{Y;Pf>Z#I2~xio3=b_fmEsOKK6O<=&!s-7M30<U3J0?HdyN(y<-w$qxWbTC?Z2c+^ub+@B}s5QRx~KcQ7weK1atB%TZ?jc)2#-mAm32C1O11azybjm1opap}r)j4Rb3H21iZMU^CDmO?G>uH8Z80;@_2lyPb${q1L!5>q#jP-D;KbRS;eM{;<!Hm+C#?<pOY`th4v2H=;x{`We!rvy$zoIOz_;gcTtf_=?rJ9<j8mu{t(lVmyPN*!Q-XEJcrkh!E;G{8JyWBu|U)d4p_(bEOM_9*ZOKl=oDww-VX1zmGWy^a-@)=Luzd#k)i#-Mf+W?on7BCq1^gb+PVmsYXMtOFAKC}bb|V<&i|9*g0LfD_roh~>lv=pF#b40)`%;s-P+{j5EsJkKk(v%<MKEHt|e4A}I4NmR}hM&8`@!Qx&qlAVgP*s#<$K$GH~w~{UX{*H8qq3FKeSp+CVXhEAD(f&0W$l{i9w8Vi+*(@EAcz+c#9jZABygP5Jf1$jiZ)e2V$ZK5!GJY9CrKTU7LQwTDocC?hRGl@$SN;QWki}nJ6MzP{_Wg?qW8DP9{M=M8@VXdhVtDz%0$)_7i=2w0y4kV>mjpo3DFmC@e-_RZR+*V9JEzcu(2KAyR}I+*tniyJNuG*C!{Z_aQ6B6B4mwZ!N$G>-T6%QB?q=EM9O)`JHX!pS6>ftgEXI?xvt$DkpmRcRM9uBo(>fjP2LVXDQ|M2`1&fHol)qN^X<X<x{J|@bpUKm!{};bj(<YDWfj4*6HNKGA#byWxY8$9bQiCY1aiA!Z1GqviyuNxgEZOsWM;$v$CzPq<-aun&HJ5v;qt;nK;+E0*bRd$lrJ#WSn(R_iVUJJei#MiIbXi}9K;O|{stL`#^WxjeLQVtv41k6?iv%cVp_J9#)+jQ)5)jPCVfK-tv%dxV0Eml0jPyq>FByX+OirIj(0CM&xG-u6s)7h@hQc7hl=)g%gG%JedUFK5!S&ve;cn5h*u)JStlDpT*U>}Ua}Y4`Pj)X)j1Maq@NI~>Mnzx?1qg8#h%FP$wM$<pK-z4w&L!D;BpzU1x~Vk4^i(<I@_JsA4mbAab-5e1_zokfu=U?#b-QrI?o4MAw^ltLowTu}dRk)IikgAv>C~qioWIp3<{6Q0{Ds5)!x@BF1niyQom7zN8t{rJ5~kZ|%`-()^5p!FoB$F7APh0H9@zQ;gRWWZ0)GFOecRISOhlRlE5ZaNGl#tBa&d1c0lkXXHqZ<Xik7u)2Po5|jEOQuPah_e7C^5T#Ib~^uxGRAGIZ>I>uoB~(8IM>2=Upod(SBf`3L!bNjwCf&sK5I=YHt^5GJ4)bO5S;S>mR^_ubG>dt%bd6W{o2DRgYGt!s%pw>;BugQ>S@Kci0!fy|S1f-Z)qVQ?FTV#^_yAQ%7Xy2<Ug!e8qgZde9hE;x;P<%rYk8VR=4f@kP6p=I9&FWZmf<Y8(Q^WuSPL@Ti_k3mbX3xuI{d#uHRa6#^n-o9xB`h9U~?wLaL5i8#hkYJ2yBSYDsQNcbfy^QYzpF=Hq4+-$imP|7JY%Hzcuw0L)YX$+i7v8WHLfJuNG;afjQUF`>WiAKU_JnV^NqQy|#b^s@(|a2J&XkWdu`;>@@VKT(TAILA7k)$sYSL}Uo8teMrKU+yYh&<TQ<0zIxEiVZ%GX2(=foV$<#RGsD{uk0gPmn#1THcZ{0_C|FN$>~lvhiFv>*}EpBPjP>m)3OxQi0IHZtQ`aDL>qkq8leR4hul{!*p-h(d2E&r1|k^)w4SS?J3v!F6B;V20)!c9!9XdT@XNtKf}vRVs{EiwAFD4@Np6apf@ZEz<-*Y3fhY<F=fq`0%_vjjQ6{d&X4ZF4oZCn*hbmW65~Mq5hPAK)=>B_4!`~v&~_nZy6YyS|>&I)4n7-lz@H86uBNspTOgNJKLxf?kP&i{S`_)TUzg+Wt{r7MjFo-sKs`QYc&1>)K5O_${3u!#qyOYH;K()`#z&72`x8lC4l|lgeA0sVpjRpj?h8I6sqTj*lqRwAfH%+g3?nR2Nw*_CVn~|9u26VE5DHZON;z3)dv;_kb{{JkuZb(A;9#F8-88wFlf?hxeUggsHrAKerzfNAdIp?xQH|s+Qx(}?}-9f#dFI3nDT}z>6OUTG+%r59NSr1d{--%A~rn{8Suc4LxBK9O5%wo{mN~l!AAuXX}CyB(s**TR)a##CL_(qIpud(cYR+$cDe4=zQhhqKBjAOKSKn3!f$2jb8M7cVk~Yt2ITV3G^43h!mudjcK+u$IH=Qax;QM&Ybq?A?^<w+6m<dcW<6xzLXveIA}}4AUuQrJp~sz)H>VmDCJ5(R0Nd;o#ZODz1WquC0|SeiQ|{EWN!zmE;x(!s=!XUFd0UcCkh)Y_yFvTBy<x}$K2r*O-Q?a@E%BtEkAze`*lBkbY;cg&6HfQ1Wdje?7n$k~t>R}o^dEd;g4^HUe~mR^pWS1K@pVh!>=vHYHV=7IK>MzW2>U#c%|D}VW8$n<mXSfwh!f=!Y8ct}ra5eoiY{75Zn`+K2y2=Pj^tw=)=ZUIoNj%I(BW&w$lh5odg`PiD(QeB6~7Tkx@fYCTn2~M9Ht~Ks$Fsz82Qc4NFK_?^Vw#`f+bLi>`@TRY_><BRp^!r>RgH<D(ANG&oC&EPCg`=iKHRMi=TB_V#3K;=;JWEttB!@Gl;wRfGqL^)c(nZVsce15WGhG_IDfmb(7rYHIZI>Hk-$(+5&|6bStBt##Qa-sAGLsk+zjdqA4heo;)Nql7WrWsb||bYNwZf&4GsxaS4sL$0-Svdicn$t{}8m@j_GERK<_PDMWtO;<?x1h1uBbz`;WdvXb~}4Pnyx?6-wYT=q+bOfu$67C%hVOSTgpV1kO=<JCkuGs51=<Wc-&;qlyo$I@e*=0xYDHuQX)sb1X_qzo)6J(Tw;4gIS*rj2q7ys|)v+|-lDO$nR8#maomFh(-xPTXkgxuraMwa5KX?iRT(75o64#9rp?$7*QBv`qmeC?eyV<;AAh47$sR4#4&U#hC~HdQc5X^_qfliX1SPO2Fwn*w%9Y&-AyxJgfO?PHbn8@A5d{VRPwqRl}xYz!D0b1+|Y1Sb9poB4GYAWFGPd?d}%cz&?kuIF$VtgYS=!z0JI%;m2-;J)^m-h9p*okN`Fg@R#_hwYESwXhg;{IsHeZ_oIO7f+UrS155fz`oda}N%>HNPV|-vnrgkPcx2R4l!XXrjPnQ4*c5Ml)Ha+HRe(_6OfFK=^Hhngi1_)V>as<OC}Me6=rIwP-ZKTPFNRy~n!%A-oE~`MM6FNgDn&8r%9;`s2Q4$;aM3EHk|SqISVI_Qa^irLqv!y8SJzsA6>+S{)f~e(Fz>QU>tgJd<VF=F8$`mMs{kOe)6HVM_C_3Tx9j_2fu+Yb#11jl2<Jj(!Lm75?A&4y18S4zA@}iRT21-)uu)ghy^HywjsnOE6bK<=&wuA~gKFMYt3}O>k$E7z@H2J5fnEvVLHz=nIs_%WfDHK$6Pm_koZ6EVU=nC|vv}dOWW#oI8;g56ozH_Zde$GDPZ2%D)s&6w{c*yIbC7>z^V{QflYqMa$)Sf0Y&Fm;{RSfbN%cFAMQaY2AfK*>Su^n&V&)s+^AiBWNf6!PfI2N52HJzXZDq_aHcQQcHarj@&yi9B&RGSb_wdW_s}mUUVh~PKw#RX$wC4olz1?*Ii`6ul03}2sw;l$`!2M6$dXPhWp8;#aM(=8OIL&*rNW+PO=0Ddc)9J)Mztr@ha3S{qAcAL(B4B9Zd9rMdA~Mp}^|pxHXteL(6(O63f4Hl*>h4otNk1(1EBQxJ>~uKdaz0cf(}6vZ2_Y?!OVt(z3ld}se8=t>sNarcOqE9a@!9BtLKwtK`*S!RYwJX?>v0NkohykqfIHci<wP5=(*ArEUvXu-j11Ji#xzM{ZoMdyAz~gz)Pp`IF3rIzWrv6lX}^k0CX2uf2o}a7SQz6RAjZ;rwV|uJYMe2??mt17={U6OBz;Ax+a%{*hX7&X<gNL2L#8e(cwLy~0Lur7kuS<Yf|bpe%Pgr6OFCfFq7Ziu3*+q5qzpWN6_0>^ovhZ9`Gw1Ymbn*3V&t;$hr1-_>6&A<a*~3&-HMhvvzuYQLoojcdSq*&0-g?&s%YOMjtv&>Xo*S05~Q8|y+z;EPy+ZyeAC<EHz2rc`f(~&k$5qvMb>@&bJYSL)UYHh1BSr*a~SX5MWCYiF=<%4zH^{}%_FBD{DMLBN8PJeP81kFO&0p|YL;=SI_`5sMy)4)09&cwGdNji5@tcU3O%7JG)QN}m!+RS7bND?tr$d)7g?ZsQ_6PZ)t+p8wg<B<N9567DygD6U9&>G!#LBF7B{K3jkM-+<rpIDzH{M?3@7EAmfqWUd*D|AvF_&>l)-v|8`Nv!@Pl;*v<=&S778IA9?iM*XqYoauDwT?g_vhkEs!6qfKj6lk#AQCKJ-_m7+}!J;I^zmW(6*rp{pA6839P6rr7a|HE7So@S45AhyJwOsg(`(birjRx}U9BG18Tt^q1Ca7xn{Jb1{NsL*Qn0$6kh`$ksg~GBFVGbYBO9$a8NN+d}MMyxv_UzXGguM)e`$8vgEHT!Yb9eC)^`bR1fp0>h0NA8^DfAd!0aSR<%0hUc2;TCOF>M(G^~9bMmP1=U?Lj0K1$?ei_HU|ADF3>EBGJ}~HRs?mgxMua=r@_cy&opUGo$>`1j`;YYuSkdEvgWr~&aa{SXGg)e;-LNQqEeo7Y-2#&x;HHHQcv@MLVBz*#dEKrr<i(o)0n&URExmH!Hq`X@(k!v*SHMX$NMZxL=M59;&Qk4(&pAtJwQ@q$kCLO2kq{LlMu{dEqIijuwN{Fi9l0}KRJvw{obqr9F(EV>I#v7i1DI=eQBplzSi<e2Rz5H=hAZLrQ>4FT@#T=x%tk->#taQ!PfnYNd_-z=E^3u%n4W+3<iRJR&-^}~`vJWCe$38}EyJIs;@S)6Zd5oSuOcLgBQlSu%^w2^r@yI+&g#(yW;Ql<#Bu4u^1*b!e%2tES9X2_5$v3@?>V$bQCG=gB-jVJD>T~+ZtVSVX)X=DkEuh9Uj$|h7z%|^G86(;!U2UfmyAG3C2p$7dC}(Wk$Oui78(wyh6yZhVY}#q8OcqT1j;QlzKf^gYiyW|8TK(;-kBTXbigjuY||I=xEd>ge*~N6r%0pY7fSs~QaW@%XB)$Z@oY0X40C$*d0{Fg`R&ss?!M<PRSuS{EdVpTWIZ*X^1vW>zTmp?IZdd0{Pzixj)D~Q^V4b*^7?jRa&us%k%>~gX21^^syQt-;tIFlOIl*}f%M9(v0`xI+e?376mUuoj1XPj+8FkuZlzj<B{A78wJ6U)%BxO=a=`)*4Uy0AtM`ZGQu?KJJ>?wi#p@{(fON8=_i&j1vMxFnS9hAxn|x8t(y*^2;S|;SgbzIkdaIzBm_BB>#Q>*gHJ*24OJ8UZREnvd*tHsrBI}z*Bhle5ga8{ta0YH&lzy(rJ<43KfI#(Y{%om2hqt^VdH1xXxP`oRPmv`6;t)$@KQB<g=bcn{$9+{^uPcGM>oddSg~~_Tj41P!iw_vcS=q~;-8h%M)O{`kq>!CmQV$}){A%ttRxFJx$ZC=q%`fj$lC;*$HE4S^_<o850@U3yw*tyIM2AEvT`)^nFsE@aw>wL}O-9-cq7n~4LqoptS>I9r4)|}A<~);hso%EnZ#w^ig9~zkT;1utgt=xylN~sOkyHbz&)+w8C_XP06#a~I?Om)sxUkLLdsMw9RjfV!i*Fe?r1UR^<9glO|6!eW4~?NZ<&RE|WKmtCwnKUeM$_~(Xlm&;%i1)&BJ-Iv^Q6_AxZ(agXO4$u(rokBpw_6P7_YT`eqGLN=xzatudEKSxvZ7#XR@?Sj~{PgO$^mq;|MCas`k*H9CQ(5krm-Q(aPP^N~vrIl+#AB3WHOrL%V)eDAwCZR6J0}BQZ?@wM}Qkz<ECRr46?-JPv^zHxLPLnjK<x)$0-S6b-O4QUAdk<Jvq~zYs}|*4Zqd2N2=ne@S@G3hyBa&yDA_J=FGIvJLynH$uB1qSF&SeC0gBSSgn>R<Tr=SL5U0omPhu6;6Ngsi_-Zj1{=SAq?Y<Tcq1Hl~`dDGgH}nlIg8L;F|Y>PPcXlB(1;);!YT&b4yowH2WAnBP;p}A9NKm#I1k6>0s_Az>ylgVz4>;EQ^BhES%w@R^1WYJNW4XwU}$Bj_{3E>ePx#&O5(rNrRqGQ9ALj381A;wMy0tk!+QwL#}g2e$W`qQR41B5eV9lRO=F(6&zygaJ{rr>Q`@_3~HjYED57Y!guWx$CBT(?JRo7Snzu0&sns`mxcVw2<zA4_Ix9_z2&Yf!;*Plfm-anlz6GV(>y}nJl<E<4X80Lu(IV7IJEcFxpo3kU80$-CjO@;aH=nPZH~KXs7sLd-G9s<F`p{+LVQI<`Scb6bWvS0oP`y#Kk5DtXvRPeBA7)W#sW8pyvhBQPrp@bb%~d#=-N^go2e~vH?~OZs`MH**SF^~c2&wFVY8)4R*qN^+NNGxmL<$_e4r6JV-J8rAYtsvVQtkPq^d^X_oUrACpZ=0iCISm&+0>0F>jJ+so2g&O1!+>K%}7zQCla;8dOjbuENV4nSs*NiUQWps%C!zyevVA;x7n^6MDPNN>Z9_ZA!7c>vDUL&91hT0SK$?QL7aIdb<zu52?pILVgLeKsu}_Es+Gjj*!8d2)#xFG1$rftOHEjUe0;&j<=v?-B`tfZV;e4MlRp;ZD&X=mKcuJLv@V8maG!v{j}Brd;TLwhZK5nkHroid8vDKZ_IqNN2+kganZ-AcE^h2)TX+rtE5mK1Q#I{Nf&+~cY-NoXH#J2D>iDq9VRxRjw+&=sZy|C_ptefP$InN@yuz215)MAB<R6wUDu=cOyk*KT(aMK>7g3Zxp8rU5$A8?E-}K(Z761WNhO%p0M?V$c`q+JT?#o|DQy$q15IP}q$qnCKmS!4f;p(eRT|rBxE_YlPv`sAt>N5WL6UeR<!miCAJLM*R|*O&rOB%{bgJMNU{yWz%c3{2<lCzRYEL@c4xX*cL-&|S=4F>&`7oLf7b@!y7~;+6@V&=pAq`ZBWxZN~C3-2yQSs5evro^?K}hVB5Fbb6{boAd=X=;Lu63~E3W8qXKW>X4`>zag38R!?Xhm{nhxT;cOOoQZ*W#};8mbZxP|lf4BRSJa$;Rlie+6PnCtF%Mec-_#PnQ5mpEq6&3jw>2ra!W%EMjoCRvtF%9F}ONpaKu12+)GEacn&|4-HsV;$Ee}$9Y*>mq%*SuS8po^Im7-;F~RgVugil^V`7qobsa2qSKwd6dlW;&jY1#vN5_gDdMItCN~#)a6{28t*{A}JV_rR&yg}G^FPl6ac)*qyknd*9Fn*vKaz<xN&H{&X;IDAa69TY=^bd&DQ$Bfyfq6F6M_d=UqSKDC09?Nr&CoeT3O3L8@@pFACf%h<EOK2t6KoneOu2I16*g!KWeZjX(MUT^Rt#lG#evAa!YH2ic8}<1dL8!rx(%i%n;bBnc&3}=#4=mFY(>SXUU>!I+qYc=Abob#our$X!$$E4(OiV_S!8O#;l04G!Y5?6`P9ixf!kaflG|{^l~M5$fTfzAvx}7bLgKAo%1(Vh~c{jfQ9Tnz`%WgObYXSBIYIz8Ykd5CE>M^rktQzOu#hsC3F@r)Ec6WLblFICVY;ao8I9l^8R~USU>J`N96q9lQ%vzxs5JJF4SwA!c$A~lv@F4OHsIsvC=vW+~S36=++Y;m9ZYVw;#_z6s$v(7H1i4%X=krWmkFYD(1Z<NYHk10TK{}**7F?{;QQkd1RDG;H(P;L0?MzOZVo27}y2|2`nl}t>*UH>Lv(d@CO)MUP`~mxXKH&YKLM<ZAQb!=OD2V34-%AAZd54wP$Ol>uEm<HfRM`*g1*NraWQ{liSP@`5$%ldv}upfb4n1K|!_Xi}(7P+j^ip=&Vpsr2u^znJpuIux;kkpomanfpy^aKa+wPcM`J6+w}6vR98W>g9<Dop_ZzqtB63cES8Uu@lef;U~?@lFaY%k{uK1kr3IB<p(_BGC+0y*JZwcrmMJkO34IgDQDU{|$*PP&aGcS&nsfTT^UQ0?Sq_U%3b*~~?7-a#S#{;Mtow#W|14~*shT%Pi3v^H;5pJhS_<l_Jg7DPd@n&N4`$aK!x`}|_Gsn<y9zN6T2b4UN0q5VG%4<_XVQarQ(is2`Sv2l5lSNKCREc?o`~BGu}}!oY{FFy=sv+8UO9+l$JT^9@+gV5XpX*Uo|V4E*T`BF{U6qK69N9ZptMWE2@Ff1?Kk|jHg!A-`_}no0DPkn9HbYfz7CnF^GqTdSiSsasxC*;`aCLxbG}AIU;c_1VS0phyS3L^r7t5+IAoz*!f2yj;g%9V$HI83Rpk;_SK|CwNvA26Adh(VCNP6^Fa+x(>yZj?Mp2#L#BpH0^yND--D)tGIBsp~6V9)lg4h6c5pj<P&P*`kX=|443A2ru|JLF^h9vt0$12|YmB%kNe^2{p!qE3vg<f^B%p*E6thzKxCW%%RKu9R0k6&3g<R!?0`Hlw!8vp`7p3=2*sLA^?RvjS|uuQ?_LI(MDTXq18w&!8PBV9+0Q3&tX15b>L4v8~0?r(iKNM8n3R;5rNZ|&(>Eyj=zlFXKnef|tzJZ}(m(t<OEq@r(&H@HlqJVsif1U9s-6Bvl5R=gUJth7&zJ36n=g(W0qFd!dzA61J>r#xjR%-!vPau(vJm|{2FQyj9lnXmM(*VP{?Oe?gtf*6o6(KBc$BnZ`jDo3qfp3L#`4W+E#!%!r2mqgl5?3lUzErZrFl)UNT@cUUEQwjio9-+l7foYSJ#VG4_L^Qg{&c>#g+ByPDwR$r>+Iybdi~zy_I#m&Ce12-J8KO5EF_-(7XM^UnFXM_rjC#NuQ5~|qm#J^AG4EL!Te+B1Ms&P@3vzI_-9O{ChUG8f*2FzhAa<;|-<!Y=?HMzYW@&_KG1PDb$BRJ!*%vfyYs-Z)L!8;~srbHagw_8z1y>&Uh)BT|ECv}tJ8(_~w~{&OG7Uu;;ZTiKfm`k7+UTL`JIZ7gFcj<Iu#XxBB2~x8LIzD=+VI{~<)vy#k-d^qh@rrr;Fn}I^e*+YLMsMx*gN&@AgAPwLVP37I1C0o`m~?fo*N!Wt93*;AObNbj}aoNTk}P9@ergK0%Od`4dLInfaS^j8gB;X*hRt4iSyNPhe9KkiI4z`P$(tfH-58Y9qe+lU%a7EXOe{m8*Q<q6(eW;mDfxB*MduHm|k@q!ErN&t`p@lsCyB3z+klnP`Wf5$C)n(KGtl>@aci5Ez6AyV`#>CfaMfaM0w7DkEJ(J^pOOq3_vQgxs`W#uc<e1Xd8qxjO<=gx7~lfuJ{&^1MJRfpIm)GU?P!9Yx|ZeUTv(sm1-kjWzU<8S@MVPS*S%Ah7aJ)t(H^-N*;~`hjW%f63{fXwxm?zJOj4{mR}jx_BefE<I&8Ww!CH6pBl~7@u~Gb_Knic2>oPu2N`-{)X}|@Y|a_i;A^LvH?C0`!QI<wm-Y_}_~m2W=ie^m`=pr1W7s@%*<RE`Q8M+grDxeAqkq3NYQf`2LQf?%4(gWUbU;rp{$#^S)Z|+o*I!Z}3<={&=@r>XOy_xJp^O=WXoV>~_A`m}<daLbVpdy=|G<(zxZ2)_0F+M-1sCK7r}LmWfO~F?>t03B9>!gDRwcpN>QlY`=$_)xvGiWf2>`7Sy6t-z`a3Axl73ak)kZ1s<Gsx13BiQflk@JZd22sIReNdZaG^L<wjli`8>`bYn=25ebKz~Sa3&&mySGf3?(;?F1c&edMB~5RgNdt#3zx;6AyXZoObU)X^qtcS0zge^K@1DC`rdIgBM+Pl<?4L!>-(VE_9pshG%%~1y!*0MM^(AjV-@hu>1ll-`d`R%c)8N`mv=7({CzLf_OOQO>*we85j8z!AL#U8694|+2jv;IwGz|iV`dXu8Wq7p5A9ZNKyqn#h>ta)X+Ct9Za2?N!$aQ>6V~;P*To2Y=9D^>xrVfWFx(aHoRgz}B*hr~2xMR93Nuv=+O`VWje!wC%CpAzk7YSF_H?(Xyq9~G&nZ9-7Rf30Uz^f?_eV{Y^v42Z_JJ5a6zHf{Qmt7k`3k9EEhvT00j<%{kL3VDREYKzVAI-YO@VilU`|_$NTdey#2vzoGTtK50`3qSy9{LuYpNrGA}*B~BeNDudM(y8H#;k}j=Gl)=7)INtiXi+flSCz)j_DLQUHzkz-+>l6hXpTPOvufcY2c*)XlX(vWN@i%g3RS>C5&g1JhLexgtm*=|-%oIh^rYA#(tmdLoD8sp8T+NEU$DTay=ScYa{;QVa#kBkmkaKRdjLqafu(g$}XYIxio}pgs|9F))XMX=*YXIYKAdO7X}ZhK|J*hJ2O0Mzp!Mji#~OY$4;CRNCxAFfA%e<Ud;?^~Y<q(|ZyPpue~gvKrZpTTjnBSg5cu!tF;1J+Esm8^Ztxtq}q>qs*U0OL8j7%KmI9Zf1GH&B~EyA;t~d1~X8h{jf;YlDE18wZ|{a-vT8cSB|Kkd=|<?U!bNKC29=B+-4eRmj8@ZRC~HU5Q2Z(-C8Qt@&x3bkZQW4X1Q`eH!|K$8-#3EBLnQ(YaCEqVOXkr#%m1crrX>QczyxVkZv)n?bS0G5BkH7FMcZ0kON#X97w!u&mu9$R~;xi{jfi7`g%fGD^iMlX64<GQM&#pSY{TjG#@2oFtC}J>P6`X^u!?ZjjixmwDu9qOG`7_={A#CNem?cJUk$fTc1kZ5GSzX%E(O%$<2~5^cF4wdPw!+!b;VY1<08>B`6-pj{lOvvLxkE#FQ31Q$If|bFVYbT-)XU%I_lu{zlIssG8Ez75b-x5l7WDzP~`W&Z6>GW1ZK`Hio&+XRe`PmTsh6A32nba1R<9WDXwjLz1+>b0O&QS_@Fqr%Zr>z923O$`uEaxxS9K+5p_#o^sF>L#)(`v0;IigbR)`o5t#hv%X~QD0&Txq77<C>SEK39}c1P4O%v`tW`w;(gk=<@SKed1Wfd8NX;}Ks{ImFo*a&*N4S2u$qk!n2CHzWQYqU+!#WVB$B_Z36JvR@>AD*jq}Y;ia1>$cD8o10QaRmi0I66jhF=ttm5wikiy;ygy5gw~(XKGH`p5?~oI^<b1mRWEObh^?d^oKN6X`VIU?LrZ{&EKS6XPzEWK`X7?6S7qOdU2@Y7cN}pg910T=z0zr8qGhGgv9liXaHc<q*`;Q$U(2)wIDA<D5j#RYJ>QnRB;QG}6?EB9yEU_C~uMWC8*x{9n<kmgJjHTmXz%(bm|EW%rwk@7wF~7+IL?<J5p6zi|c){vDG+V2Ph~I5%H6(PwNs#($p48R#HGiptW&h;RNw!BDpy6CsS>yc|^(c5<qh_p4+@$KpVN;)Y>uAj}@|jrSt9-^YBzBo171CHbsZ+OW~=m@y2^S(>juD%<Ni?(sl&r~O~G=NPta!K$GNy)?*~xR2gQe2-65OFO7dW&U7bO7%1j_uwREqu~en<wl?uLiLrRCCGh5yz%&Vvj#1yjMVu)ILB{^X=EH`Kp~MzsN%|{3gkiMmF5c@0|M{?uFZhqz3ycZV@`*@Gy~Bq$qlZ9vAK`=2`irSEnq2{ei-e8pymP-Sx4usyn9FTL6|-jS+w%1X2;%x-;a{9D%pG2RCAFl%z~b1$ky6`+~lo*yQmyQqwfoFICX`fR|($K%{>t!h1<NTmDAV)V9!<OR+-S;Cys-*0<!OEyu{p3R$XI^NVZG2Z*m?y*ayB_ATMlWMUYFIo7!096>Ux%S)QtDR9fu1t#oMVs?N^%ioe$yS}c1j!P`BOC0k8W^#?MZHRhqq^0Gw5YevQ$6?X(4EJ^amJ5W0Z@>XEo?Ec8$`jOj!MIlj>g*kBfjAuyc=7WonFj`D?5e8OFX2#BS(6_$j)0!{_Yjsp4oq^Cn&nGd9X81*sO*YJ9LmZjJR&8|g6M))m56RdS5Lj$zzuR#;b{yshzI!?ApN6O>o0+%8LB5yNnp5{~9QllG?;wzz%chEtLaI|HFXSCdzXKe$@GtSWvYX{ue<dW~0V?H0B{?vOC^?WM3=9kmz<|6LwpnD=$MC@()ZTseMi<o=&1tcJu+~}wzyQh2%*>Simq<c(@SqzE@=`fL0!so{0+0<6*UPmNw_RO9qy-m7@90?O@-@*rmTEF0n)s*&yD;#|3n|#9)ktd<XB+l4Z+N$8F~3F?CS6;q7RTB+WJ0AXqM2;S=IhDWwUt73>+;m8dQ=|FB1$x#%_?4KQGwMp8gh|IRApP^hobGB>1R#@h17r=BB&G;5L0R})L^H<EMQ<@VCX~WDF!E3SNV1-lm1$DG8|1NDsRR^<9`$oungG%1`E$aVFAR20<a(g1_wSwQp%9vz^qLOlTks?0fLW6ubD<q;_`9L1%9yPg?Yft8fST+Iu;8~<UE{|(VRzQc_a&w#>rUdWKd``;Q?{+NEn_+gN6d02<+k`!x8}tEFeBUq>c>aWeyV}FnAQeuz~q1l?NF#)By}2mrKIlCourQ!W=CNOlV*{9~ln^4wja3BWAPkZsj{2BIdz^#-q^zv3Vh?*T5qJjf}-l2bCh11|OW)d+3XP+V1M7m%oU&P~De3-%4D*{(0_*YaRAqFE0J#)AZZ*U#)A-hnxQFzEUw0FInBamp0?y;di<(%*SQVTf6)h`}4Uou3f`i>{MNTSI5p@+P^wc6MG#hKd-jc#Y}g+{&e?W$82uC_SD7tOI@2!6CF7ZSO4N&M)bu*{L8z%bZuu&U8$aa$cTro$gH@wIgfSM;`+^%{GKb@7kZ-aUh4Nht7CRDCim$j>%X!mHnJz)-63Z7t0OWdqp#)OT%X((Fhp=+0|W%2=$gFx4#HAIuD0r}ZsdC)J_L=N*nJ^NXXkgW>4bE#H%inO`4+SBEU!B~3%9)SR<Bt=t+1Oy9Z{m!i}+mAJAOaS>cw~vjwRFH4(Pa)0?cA$POJkom}?+r>=-XbS9p0@$hLQ?Z7JodZX&WL&&ILOUzcDwHYIfMv0#xQDV512;a$?3@OZ(s$*GiWzg4SD)%KWb*|+0XvYQhjN`!iy>ViY<;$rc^%^`Jo*xluQuwNB06i~}<^RwekDif5f>m<(`Kpbe`93m~f%X7q>*X*Yd2f#*ic<tP8Bz@IX9M5P7L35!K>zu@;X#AD8UQZp8L@L4NmJ;biC&$Z&$(9;N`Xo45d$dw`sKs_!IS+QlD^4<(jZSq*$EYv2ig>EEy!(Ausfurpd;gje>0v}m!V=`*K(%xn9Qu^EIF!^&Y+c{jwpRLJ>D|Zw^l4|aJ~`8*ul$@?E002h!G+CYeLUXt-d4v{ed3pi(6KoOvltEMvB1%)yJ`GPeBXbqcl3q!O*t(}Oujtq<*5NNv-09UMgw9M;-Wh4=JCMB!P4=t3y_3i7JMe2j}N@d>pUVO)<vlYHb6WU78J=g9*5%MoQ;j<*_fE%3%q#ja!~*)d_WWtm#0(rEZs{4$bv|y8V7;9b0QX43$hc7mlhdj5#Oh~n0?#Ng9Z=-lTgWZdCX>5a{Lhj*J!>$yl9Jz6mY3Ip;C)wLxzuMf#<UOczsKwjB<Tm+GV@Z=9biXHAcrNZr2jCx`hylc^l7?=D>k<bTBs|ZD8~<prhlN5EMt~{-VWMNeUxFjZs7UydZ^~qLkfVV6i$Umcqlr2?#{{w?98Aa!HTT1WLa@3gi;og{J1;<SHi5rtQM8x>cp;%*DYCoUl|@d#ExI(N=9&FGYrDLP!D;pArfGB+_G-nT;L)@mDvhq?>Q4La;409Wj-vudYwaHW*FArSkrwm7d8r;bhFfpW7Fi8ttMgM!6a#N>PbMYCJ708AelzD3c5}8HprRzBq-NASf{)d6ldW1F29#NJ(g4)hg;W3_!|VC^6A!DBr1*Y%>@vZ7Ws@NgklpW{5TNm+ZtT3+03#+DHOLl*R0iU-_2wf<8(}!W4)ZdP!=fS7qNd`uB#Qh$CI4quFFM5&M<Pj_Iw}@TPsDW_*9^s=1~{-^C__wa=Y=#y`g~-IbAhJ;N-v^!A+pLu6Oid@u<9l%@B{N1YlX4;?HTDbd!^NAJ1xgoWalb4F6?L-%!+zrA}A)fq?}R8%MtBoz%RB0v-hga{BIP$EbwBtU?`pa2FE2`Uf(0)Z$KDi}y0Km$B@5IKmbU=YE82#^6BR6wAL2@nJ(R7ijTAs~Sm6ae7>ilhRXNU#Yga1h}D!h;790TM_9ih3Y{1P}p1Dk4B22t|VaD(zPO?T*Z97By9cN|}wt$%@~0xx%f_xzA|axm~vFIp4Z&vr44JoO&I-YtVsgBR?JVL3dW)ttDP}d-`k4&4+%1$j(`ElDz90&(mJaRKD2J@z`?7?^%cSWw@XxSLNN2<Ld8ajCaVqqxg6zUF~l80S1ziUQp~9#>(25w@G_k`KWGtm=;l~COuAyI1Au}L*c<<9uge<*&re5s@%;93cYakqwBizTik9IO2$NYtd(1-v+JWTChla;f!RyO#l%R@!j~NJYBgI-n|$BilC5|+yVrO`+EKNR8DI6QB${Bp9*5mCp33Hk*jcmo*?$pY;)Tp<C(%!oq8yi@UER~~6=7B|8`Yz#*KJJA)O}@DrHRg1Hg=M!iwW`64d>Ts+Ma8248}BkQ197&-j;A>!_cjFoh!ZTwNBb#`uLKA(R*y}t;0r#ZEjYr++R~_t8*~7ed^q)YZs)G-cHwbJS}A1<!$#U(h2u#_-UlQ)?eK3!!^z5&$Erj#$Fydzng1EIIfi<V$w(jZFPth{7lpB;}gLr^nMES?j%0l50zt9!C0>~m-Vz4cUL>LK@1CFF@KLB@%gQ@riRR^OBdCBa$u^(9uB^=?Mro`IYoEW1$6<L1<gGVKpdxm1{Peu`nuH14W;YtM30x(p457(H}O~=48{XSWc4hSW1+zOx(Sp>%kG*zv^{oSmOakIU|-kGJj<khnVMx``QAlx^>t(xSR4R(0Fgid1u~HkVa@wosGh}#NK(^Rd>@XAs8~5oC@EOMWbDJ-bVdkOAE0=}m6Dv+*f^eE!~!0mbh~?&j(Lg{1kRa9*hQQsBl2KE35%`Aa39NnxU;~!umGTdXTkGOSn?8Q_Jvfv!pplCdsLA~6k3r(-vN|as5EsdrLijzBtZxBKmZsT6ba=4c{ChoftuDG6e7yg%a0?(P$i&gppJ6L5k&|F20#D+06+jFP#olNiPZf@zBvwTUv>i?jjc3c;EeILmc^0kPL8v_!ZuD5!5w<_nMgDOW>d&bABz0((@V95s;1n)z_ON*X;(I>jcEt!uE9qEJQWXBXHKIHP^PvuiMp>q3uVnrvq+7Pz-I9Kz~eB0)*V*>vw~f+jw+3HgNqoyA2Yy$^~0KSy;0Q0hD{tsAwrB+>^*4~pJjg0{6jsF!fr=HbGkT&Old?tqkliQuehmaqN5th+lWl@KCh(-74%8+{Q=<20A1kwtlhr4R3*EGi;@Hv0?Nv(q@Fy=u3qg~=tFcG8KCGj6O5E%q``4`DrrB49u?%LBgeWVhfm}Mx>A#4q-Cct<TZ)AG@jfXK7x8wcZ?3Y)p{@BWWe>&{j}@kuroGZ03Tkdudd_@1tPP`9s%m1Z&M2`3mG=t(Y6qyO%Y#Ug6F1OUP`$^$K(UePOgyo33*$pzG=%&aK5NU@sb*SEus^7*mJ2V)X2y+Z|eMJmcyctEQEyvPLH}#6r``vuIK=WyMiTX3Hceu+*y_6Q=v1Sg>GbBiCa9{yP-^P($8!44+bG!!_iI|Z@!+c5zoc51_yQN7ET<x%fm!ghR-s(C$-TGAWC2i*^iM}AeyeZz$y5+Q}$L)umL4Vr0+k}_0ja3>?X&W{SV%m23E&yI_}s*?-CWYi34#|8Iddtj0}Y{>TT!%&2vrJjY<xW5LVUqqs0p!d=3@HS}1&qai8T`*}Sh<ZEZu`tqIvZ%%nEZs%6lu8+zbmPoRL^Hn1$;`DtiC>ADK(u7+F$_UGH{V-1k}k@{$`J`O)=#KpYvwd)1Ina))JQqwxW4!g2Mi3kD5bB|5-b4@3^K5U=;dw8;eB=9)l+Lz6@S6{UM1W`_2yQC>R@RH%FkX(0FvCs`vITV}v9zIgL@&eLb#P4NpDu$NfbX2Pmz3;}cF6;VMUe()x|K3dbB#{qy;s(t}j`M&l3F|ee>AIFYs;ZqPf?+PuqqaAAUos4=QP_3$V`Ia{g^v7){0+0)ODN%@wt%bnnR_5Iv`qXZ5K1I6iTN{-j2(o!J}ToqVWSvwiy<FNzc>u_>4`2>&_BgeX+!Zk%Ox`js9q`RFz1GWDo6eTw|DLWd!XveqVm1~dfJl6dDQXYu9yZ%R4|{Y)8A1c1iEAU(upk+J2iqNtSnzdE!8F&Pt(=2%E#?KeJQDt#&T&Bf^4byhC8p>WI~vx969(H{GwV>=dz@R|6=&rVzcl)8*=4RdSd-JSOW4oO8{T<3piBJ9k~*PK&O-s+oYJ0ngI#Z)+ry$$KZ17>wJ6iiMv2$Ocmxat`PyVjmvYY0+?lhMxW0n3IChm15=yhice#}cys5<Q!S1s!wj4Iu1Jh08C#W4YYn&TmlZjYA)=<NvLHm#!;9TAn?Uk^;;Of49T_ebu+c~2vkMDwW0co%Yc$?q-VsUYz+Zbdi~l5rHEm&{{(^!TWk!4IJH1P|qpHomsIc$ltH%PQy7YOIxjpMi2qVQ9!3=Yfgn%U%-Z<G(7u#8nKDHcR^%xV;-!aL4=h<)!Rm{e;Y$;WwC22<NvMpvSWD|A)g1Mu@AwiSdH|z9mJnx2(snO|0$tKw;XL14o^>~?rjJtY=iUe};FvkH@rhNS!bE}L0)l>nvkw-U#jqc<`brodFRW3+X*NKNAoH3I~b@Of|%Jv*Uz`}Gu<-+A?SfOG62MV3aT_8pdfk6Clf3qE7@G+gCqWCERvIlF6z(8VDEBgeF0!r~y{>vn!8Qkl*F?d!aqrRnm^-MdK>W76LIpF);lu;TZks<c)?ct_<519mmO^ePZZ~fOE06hyJoy|yQzan5QU$oVoMKh$e;zMpk7)^!Qy#9Ws0=oy~)jn9R*T(oe-1RuRyJOVoEDY*{nC^|hNaA*I)F7!bUzS!CmFAenDbmiHwo${tx5DpvkLsL7Sh&iW<VP(x%uG}ACpOt=`?jM!1>6#R1O}a=1+6f*%_|Je?nxGZ+wlprp;AB@h6>`KX<kdiC~xT7yiu?Z79Z?kq=7<F1H==6p5C;!C_Lp)8*?62CU1_B70G3yitZ+fs0Vo_7I|{3HR-_Pibiygd^vi|S%?*j$nB|Dx_v6YJ!&EnAK_GfJfy1MBt!W`eKH4Y#`>vJ9Qyi6qMH&X$t4G!aTZ|wYW>J5#*Q=oe~qhNhSl+Bz6;R<J4m{h8aak*t19wy^0NA~$nl8BsTe}^e1VK9*ARpuNf2ykV7@bCGBXvhX3d~h;Kzb`N(tqM0~lB#)ZB^|#oE;~HV|7m?33sAF>kzK(>1gK_YD1FQn4j%kx)fXbPhsdcMJOa3YE1PAVUlpLCll;r`@MRS)}EQ%!s}=LycTaL5DH5f7SkX&2lp-j-=(&rpMU+e*E+ixBpRr^ZfR77;YRH>OI%Lcjm2D$@WRvk+IZT7qdI1wMQhwilTT$jyE)0Q)d+oI2>a2XDdKRywpQUMEkATlmVn=?F*$P>mom^j3(M%WTS!8L*rUEI`tU@3|~PW=<itMqIdx)7LZtI$!@e@9P0jL=P%rfincy_X`uaQ7%(8bn84}+67v^T+XaL#LoH$s&=DC0v|Cw_*&<Vbo{iE-HG=NkE$Nw?e(I&{wTPBW$4>BXWk*JSq1qt5`QxM;l>#XC>>fn?bu&xcmaNM5<S%*^cD4C;=zLZKEE18C^*G4XMPtn!M`j%0rKRv{y93Hh&rk{p$6}oydeBjFY7W0IUYubVk7hG$r1ag0c8Gf71>(js6GILBaGUL@Zg*EkP*Hyf1<mkv;2CySpq{CaS@b3QO*Qn8NGzf_rbJ<QcWx|)Cgs1taJ(fTdILVa6gu#bP@b%vqMO&27xlJeq~|g_C&Lj-eqo*#$J9^V61AVDJxdqezy9K^xT+B~l1txTR4NTz>W=e45M7#iTevF1GH*r=3EDrM`t<kRB#OBop$OWf!eP^6iH&s13A$+FY2BmWJ_z#ryygf|z?L&CAI{hCmp^o%doI6Aft`{}VxdrdY;JMNhdRlhP?v3GjwC|TJP#}gqC$E@xIRo#v>x|6Mv$t0Lt!veq(+-qQh@0TDPVKsm-@OZ*+K6iXo}O>gz)?r06<$?zB`I>oBHLgEDzPx>}9A3m|Adt9&rq*g(99jHO3c&7%v2Y#AvTQgMvoF`&OQ4uib^)u-DzWk*NSE+OO0MRt43o1+XOMNq^)Z+prk-zGX9*5<r?`rLL<nq$O_-pDdsmUk(PPBP^A)s3|N1g-2DM^X8iD-q(E(1RAaZuEbfj+<#}Om^bH&&4L$OVAQtBa~uF;oI88mF@_P*ntIoLT<ixzX@Wau4fF9sJVJgSUoNSa52p3Nif0N{?z%QoZGG~5W9EhRfY4VWS3(#7>?|nt6g!BMXp|H?lC76jkI#oHe;f<)_{4?e7JfWoU+!Y7UFWNXgcNcI^RGPlU{vCBg$KUabq|u$%S_m~gV2$CT(so|inqR)aQmYNJ%2HIZbS}=m+WcPS-w&MYEGG+?LbHROFMXp#2-e5?}Ckk<rZ#JxW<x8YdX4p51FE5BokzwKX;&!=iY&7wy=dFO(*inH0{q^Is5m$Nmnz}Ftv7q4Qw+te>b+g_T;Z{1;g7EQyOVgTgk$o9<ay6Y;e1fV1e*rvX(8tt&Bx|fSx|*<MYnt+CrkvNRX@s#3=Wt&Gs!5|Hl9ctUrC4;DW+wu9PgJplRr8?jb^{x=oJ7Bad;@6#?bwDQ56;bK%I_hZxQ)ty^IZb;&G3vJ?><F`0a7fUDVMk8Pgmf%#1{j2<O6&C~~+G%p+QDk$LE8WO_JDl93+qJi-A*g+8?-FE=ykHvB`KN<NW@Q*7{ma2;h{uBrD0%5S--S01Q;e1Rdq0UP|$)sK1!6IQv7h=5i7{>GX!`1Zj9N#G|yJc~*%?50Dp$buP1?*BMLu}+5&;ZO~AQ~azBnE<S%mNt=K<mDV7y|Dnm|>2Zx#!KtmY}{UFk{<LG!JqfRKkZta{_suj)o*r8ZHa~0-M<;HTg0aXWBmZC;)rtR<LU|)y@Eqb6KbUwk$QC!R*7eYP^^Hg&<~AsTgLu0t@#=w{5&#=)3n$fwOlrQ0x3x#zc)~==SA?R||4~1^ShNE;#A~j^vu#f)NxML!Nn;y-?#i!iO4QW&IVy5gX$Byp^WU{DNpFCFu`o#kSfkj(0Zk^pBv|d#ELy<)0L_R;g4jqWcQ7W}QPEU+U}3*TW(z0iWvgyd2cWno&2B`9!WW@;%f;6m}2RuXR?4O9RYZa00wSztcnHbP^Qj;HtUOl<dVogUqDFBz}7pz4J(p69o$5t#sc>MjfMU+zoo>(sBK+lr+W6)r(Kw_eP_m2&P|=<VzdqI7wvEeNGP!-6GZY49F%2ch@fg5BfJ+Ch%xzR^o4%7U8KL9FiQeaIkrNG^PqnhKrVu6@=(Jax6ipr<@7abpj=E*;W-BmI0S;k`8JOq4}6ZK5)yxPoT78aOjJ|v||vh`QoJTCjPEimiGJJWlChcxpcT@{T;Z@6^pc{A&Vq*OWP1)4bu1|ugNBJGTy_6%G<z(Z*csyde~4F)mUhYBx_ekclgZGFu4at<kf)s0K@A1T(h#}(n3V1B(*+Hhe3%3mJcT&sv7>ist~iD&fA@ca4)Ou>a8LumcRs|V499!JT;<Fb{f^U7*YGr^&!3GhP<7z(BVmEp*W)6ro?Qqd_5`*tU^q$i%b{c@-w!@Cjtpp^me~wg%88mwa!fzMi)4=p;rhH$7H<BROMvV(u)W1yK6!R<cQo0Ga}qbv2)6Sa4J4mj}-$BM>q+zIAMlON>D9Y525Cw^jM!+l6H=RI!w<Lbb|M4qHErO)Gn^Z8N2zvOuozafLx=7Q!HaJra_FgpAjOZVF!7*vD8lEdZAIlnob}TE*b|C+qh6iG$!RjO+7YRNlN!>$#%+hCpN4I+vtsCCw$9=-5U+!*n{`+m{T{E*<AyT{LAKjg$oCm{MOiVwR6@rI>-u7f<LmlnPo8mZR9fN!mL2tMFGy#7DveS<runOEENejy9VfB=m>_9HYsvroX;}i^N1G!*g&pwn|w?lq<5B~!=*o1hArC&vH>&~vV6A#ahq;&gL9KCuc^4Ide7Voc5GtbNR%Micy*aETgwPySE9jGviQ(9Mapgn)&Fs0-8r%Amo%2hD@YbsZv?P*;kmnm0y(rxeT{@AbY57qp80yl>`?nfnm5^9RpS%Avik1O;}N@;TY#88@^2e-cy}E~-Z9Ou&1|Nh?yUOBy&>CG1W)GUVbQGaB&|r~eE2bS1N$4_y6HquiO5vUzv8MC3&_Qi6C{&u!3P^yi#Gw(1r8}Df~hXO1F$V{QMIcRtUXFu^Tl_<6*BL|H8)rw13%}47-99gVfAom>L_W6C_Zffm<YAm)F|YTs#9JN8+k~Bt{r)Jp;Iogt^qbfM-_sO(TOLr4l2|kNj``wOZ3<K%7b`Mz9%}Zb;%%=A5OtEMgoy%H;TOSUxDs+gS5W8oy^5{)PqU7=J`JZWHr8|J=9xo#|U^|JcDKzHcKbg1OE~nwd{(C2&>3V&XTMv%#tU8bV?O|Bw~PJvu>l=fPiPVe2E%chq0^beverbgETf^6}Te!CyFhHS4$3Xo^Lo16ef|!0`SyG0*sXUqMwW=2!ur1&5NH4PDH<YFM0MfAQeg3u*<O8xB5<4zPz}d#$P^ct21C$!5o6qWe{y66#I=D%QMe+Z`PsY799OG`jy4=+%*U(L~(sZ!r{uL7PD;8{~(b-p@ui4<n6RRdRkhk&=aepz><p}n2@sf{)(Fhye4H9KPnkttqt)6u?5ff0JA?GM#B4(@&hi$q(HdugiQNj;HGT**7^kWujf|xIk<vejuU-BVn$Hj6s@bV@p>T9meckgO8)lpN&5i3VD5hK9m<BjRLtHd8-Ll)Qzmus!(pAioAJiRg9<d~H4Rz+3a(Pbpi}7CEEypA%tEO}Gb1>rfH&>t3{+%kLk?hai;O>{PZIsD>}Eb%7B$R9@6-XjR>P6CuZ=US9nNv`$?u4$)CEb==eB&ZY?Aycj-q;Db1T${7qU_I=OE8t@e}cJ2YB9(BTQpdsUjOiFV9laY+Wnh>t_3Rvi#e68o(?v%|RF5bUIiz3%A?(=<8@4fsRp3vi684f+!RveyA+4<Ev$MhjAsJO%GlCP@L%oLQ!BFm-@m9F6bZ$r_f|GS|*l7*MxZG*+_8+RN8qklTqX@%q4z++im*!1RJ$V7BoMp>i3oPKw>4gKX<?T1wICs`l_$b=bJ`5NpeCW7DWnHK(#NuXD-+{UT)fp=fqdR@jf&5EGIcd&9VgKS8~Jg+D>jH0F1ZTP#uAr2dRd<>&6D8N+2~5cY2Kat7AEvD_`}ja^6x?a?CSf+u<(~;Bt)9fdDs8S__*f6*kPug9ID2IYEL(ENL;8&|?GU=f?Fv?^9wCbCV`O9@2qxjWD}pkXX{~dtH;PtUNQ<F}I!x1e@Ql{kJR;N|gaIjOMw<u`;f!ZczQses>RJWKv3XS+ZN*xMLa?FSXB)x+azES|GXtQ8eDzd=LgVZ`f4!XI+xi{S`+t8IV9@E=DIn#-hUZ=Yk3(OL@5SxVKDr)v9y~L~?#mO)C1wQoTQ)Z4tC4Q>_UfZnKn)^@0S`5J0`?YQSEdOsG1*nnIslzd%-dFG4h2f-+)ogXR&cNecn66H}5wRV3Jb$vhs!wPs+Fxe7q{&}a#kbRtHxngMJTz;k}D8oSe6xUC$~h!D6kr2PL!Hmmfjq!UXgZl%17cG@Q7otw&tsL&|cKt)`<;b{cHV^ud5qFu7d@_HzV$m4h%YA^qaZiL^gQ&LJ&%mhw5g@dOQQ3e01jO6+D?PRy+gO{zl0ruw!T;42@GG(~s<mi|1d7Y3cM7z1v*CY@}7nq7rhX|*G=BffARcZWi%Ba8_Q{qKCNr~5#Qncat-iWTZRO6HP{EY%F(J-OHoGMgiPns4`UD+St0&vtic%*7u9T+PFUhrd}^<f>|Gp594-~%?OM?N{<<WVSQn4ZvQ4r3YY(4a6K=!$TXy18%2#9+0$I(}{FC6F^2XS-6hL6m6c?WRW}ibZQ8yw~6=lFqYL(5=fvG+-7-lm&iVDXvPJGxlC>()}37dC*UbQ($}7!!jnTZ@D3sY^w_h<-Aq&dly}+A9TW{R|PzjRsiv<iWB2W$UPP*&JgKi>Ch5IXv6$GZ;a5^9ZL!V&aCSL?B9O?bo>GOreMn4?C%GtO@*E8GG&vwSOC;H0;bn=uZ3{lJensX0~3B)$^=y<TF>WP_j$Ey{y=Omq$_;IJV-yB80b!`N(9^GP=H%>D?zH`%Rhjw$@7%YZGj4WH7+4q<Z}fF0Ow@CvRI&X7(Yt2K%h7XR5)$0us8np3!!PN<1$v79)I&8nVu5kmf@q>RM_Iw$mJFQhxsIAk`jEzdU_Uuy5)s{yr-hX<R02=!{Q)g0og%J*e#BGB2IuT5;lD5d&1JC5om46!truZ@?7NKX!Vw|IVorTv9>}&r;+QY&dHp%PtR~%X++ff61t_r&lU=ffb{Y=duV)Xv&qDC3yxhsO*g8w|7bb_2J%n~FoJ?wp2yRK<$?t0+r^!;>a6+DQ1%T2jYW+CW*vCyM^$pcn;Rr=Kbis?G{x7&<iohN#`Lp+@Cj{FWaqa&ti9^OP9%AGZ5bif?7L@f;J*YWY+>wrdPh;3;WVh!5ny~y=FtuTfD+JTjW(nTJiqB?YV({C4w<1mVJeq=wz=qq8$Tt{8R7!1!+PS3kW^)a8=}@9I_n|HxuS8>0)f*%yFlmIN^chMiH0>9ZNqY#5YA|e2J0;WF;0Xs4)5g1?En~4qHY=(d>V;x))>D$0Q@Q{&l@03(ln|Ch|WD-D?k^$bj={%;)<!Y$1b)xNO6%?(gfRaW5rj4QRR<VrwUa2e#d+jr(cM5;;{>NMMahonXHDDTxUc&XlId0vM3y9oK>|u*U!La<lq0&_@XOy0#WWC%^`(sFQx#R9~zK`G=gpRsmoBI@MePc&sF^Zx2a-w!Y7zpJ|Vvtqb2EVB-SWgM4s{7tp_eO!;8UI3<uCSTaK?lY(NLSz?nMu5ix5ohwSD!F`hvxjQszI=%#?TCazv%<EnJDcL5Ium1n(x#W1lf!a~)bYp+(usgqF6F`Qy<$fmxU9qnA(-h^bDInUZl1>YsLO>Uktu=IEO%~!UOTFX&v(X6EwD(K?;#Hu8uFg*+T<A<OcjE<(Y{E#tpQF{X};PK^OlN#c_txxo_^AIlhgy;1W@j9Hvb5S}7LkJUVD%H^z%a4ppKxyO<J0MPgB`Wx)o?_Xxy4BhGEuPBL0vBdkN@&QX1aPQ^_Ncvla@Y%Gw6a#V+CJaEz-wij;}TQCKcLY77HKi+Xkg@Au-9r<va7)>kF4=9puq*Po33&WEkKpb`TNIYPbIRwfp<GB`N-mdJwW-WuipTPfJ4HP?e{HgG1&WaPGrEn^&j}MQOuAXwwNn_MJY~*U>j>bcp%PG8B8r_=wJko^`w#_C?NoSYYLmW=$V?i6AFkWruqRpa&@-h86DzK-0}&-7rFXP^1+$YUBTQO%#ph5a*XVsI9nT`>Y_HuPZQ7kRw|@k<ew2tvmLrt)hx(?)-f}EfSOkPvs$WX5>ehM0AC2OM!;>>c8O}oPGYw<@<G3dxsMxj(V+NtcHSp@O8gZDvdv9yFSH2r-e^Qr&X74&GYNG%@crNlbqj$h*CsQ3K(v^ko=7T4Lyb1u3pF)0iU;NO)Npr`i+)xM?nF?<>>Rp5zl$LijL4*d<dnK*f7_(3h%Qr%7Cu24lfwan5f6tqNhyDzC9(P_z~Rqn^-L_#5X{c(Vy`Gd-H?FYLH%*HK|6#vQeKYI>QBDGX|+Si45wIT_7r4T`8vZALOJstJf-zW9K)Xmi43T3aPBusNImTUx?6m;(+jNH!DFsUBpNBV>veHD*MqrBa7<QEB+<{#|AA%8K2M>K1{C^`%$){>X|AN3We=#~B~~BpTq1FuA<27(3Q|~3c#A*GM0A|e)0^-v1NQ{HnxhsQSP6Nb6qLeba!y8+_dOcPb)J$ClT|>^3n+r4U%p4?Sh%SeW!!Nha$I#1&A7gWW@j)f;YtP(R!)JgeNrwHL#wz&GY+Moun-dg-b6dnbJv9}<ULM5_X{+Qec3MI<2u8t0bPy*!SP@JUfx8cmOUtWJae&51-xejkMW^ii#2!CHu3kt6I!)?gs_-QV(Dsj>$5>(W_Npl-#$vjCi?E1G$i&2$Eq;ysdt(tq@$yddVb%GMGGekmY8SBrjsS28sQUC?((5_z3fg3<XsvjL%=p?I4rAjfC}Cx3eE*0U#{0CUeU*30i{ye<arGOwK|PLB5cu;O`V3Lx(~EgAr0}kt$zJ+wJDlv!V<{OFL=8quk1fke~O2#$|eOeR(>eE!2T^8v%a4UpHSPfA=Ace{0VHrobbwH<N{{Hu>X0K<V+mFjOM%&MVc93GLh);zrhNTH^ugG(G24fCw3@-ky)@hbD*E-bEqUXL=L8@pMDD>`oN+g;OteFx>P{FGgKMY7c1=WP5h;QEg(H*{z31+MY%-+JcW=)jbg(K5qRH#gn%vc%>s!f-&|4XtB{gt7$v4)_9&I^t8p++xSPuk7rWEgj*?|NkDw+aKdB?{2&5T(Mf?f!-@se?1@9g~1fp2>4l+`T!9DU3BCblJL?I;R=&irKf;V(^XBUemAxp+;?Kh_oBd=eprbPl79U-mOJA~ZVHE-UWK_7Tx>Js1tWrBk-mNPa5IiQ<C9OShMiJj@MTq2^yT1J-Wt}^w9`|_)>S?2P6Xk3dYrKVOk1z`aN92!EuYKWaYI87>aC<N0>kSeNx@(ZX!fL`h-JmQ~*?hTN&T-Tlb(w#@u;jJT)QAKSBjsyL8Mj};!=D`;4Ut4F!#@bAZy~mC}0@G~i8gFf0Q19At#=p_FVTSRh^WNMOaWmbuC$Z`+3*N$lSYm32Hk!>x0@<lB)eIY%#YMkH*=TG<F1&XVIa&wU6GsdB^%w0N4~jFyp{V?LMZwKOVCl$2ZqmOpK<^Vv>o&Xfhq(m&?xX=05lXScYai7}c`I?XPm=ek$a1^rpuJZ}+Wq*}R5C)MdH~F;@<@$WT{22q%26~AS2`j>aXA?OdC=t<vxdjk5f%ag0u!b2q7ze*MqF*picO})!hOxQl@An8!lzbkjt6?X2pB(c)oeOPe(%2ll#r&Yiw&64i?vSK28V*3&e+o-pCX8{oF4F!TKr9dy+_Car)p9RX*{Vo&&#oIubCplLU>D%0Zm*@TbBY~u89Fy@8bw6Sou?zs0xx?fq}QS1@Db22_8N#2F~2;)k8Vt>1wp~jtIwSDHH9?iq7rK-y!cfD&m-TV8qGlUz-|3bKr0*H*)^d=7^uKDSEBiz!zsF6!>ubC4k|dmL!%NjTCk19meYKY)2+=du*gXU|Np|QYGfTJL@m2La<p6uV~(V`vOnlPq_hk9Lx=>j9^0sz@#r*FMW{PZ!pBRxtrgKA~sPz`Bhs7xDISWQK$aq!sb3V)@{rFt#G?JuXSat*~!voam=mjEQT<3TEh+tj`8{Itn^O_I0RlnXxwQs)uM<5UjEpbK{e@*B+fzaqIWF)e7&F}IF3Xnp@XBWEWZR>EeBvec4X=DZ28C++F9l|wW1cc+Bjyn__l0~4PysGiEis}Q@M#fa%7yL{d#ZS6MwuyRH=WZc_tc9Z<y3)L55Ceqf8HdzlxZQRAsEtAUL?p+ncZ=$u<2g<#^bunx_VC#?n%n8yy(B#3)!yo9wqWvkn@0NCT5Hcn2IwY*-sgIrT#Se7=Ir4eJDR-h&i&n6RQ?!&q~10<Y-3_Y71w7$L&@M4w^r(_srB9~jJ1WZW1cDI@@H^M`^p+YyGQ7l<RC5!wLy<(Y`ipLRV1x%46-8lJAqt!P`y&}-n#RSa1iTg8GgEb?9ux9wp^Xxvd5abpaA3RYlmfg2NsIPoKw?4V$rX$R)bDJ~mb0S2MPh)n3+Cuc?&qy@&+MYGi5BS3o-iH_q3_G<k*Q8oaULUN@KHVBvw6-P!Sp}2{Qc1Ki=aWYlf*m0rd%hQ~Zk-*H4#6BEzDqP|XiwEhcB*rx7hIq(&_Jj-k_+Asoh}-W>Wff;YyvpssBQiNwM89F#^BI(Kri|fICi^+XZWn*O;Q2H^g+co%aFxoY@}!BQ9|`Do{ZnmxK0F#I&@;sTnF8@S)e#K4`H3B#!f#54pSRP3u&o<Ez|#)PxxfG?s>>YqpQ0genDMYkAmz5VS(-SU^%yLoPq0u(UuEKeXd>&TR2?>quy|jNMyqKqK@ghF5EZwa30^=v5G_?22+=YirAA>&ChJe?JKHpl`dBhqBr5JbuS^`G_GnR%p}blf<fSx|#M1+DF*OsC7FgzSX+?>YO`FQPH|~U`L4Wd#7&+qn$N{8A)P!J|^jCTbi%dB2xG^Dl=(U61cG75kuR_Yw{+Nzpe?>H=lorT=0JrBKH0k{vPzn?LxYA)${8w!=tYB@&s+CDLg<oW&ZX&wZ6$+3@)T!|A7A%5`VkW8as<3CUB`q9_NtV0i_0So-`|$b}{MS0So^)6j0|4Q|LrJ#!>G%>ujOY+u18_gJE_@WEF_!l?7*xgg6*Q@bfokG3P(ybueXEjA|F@!kNCw(As}zCId!MM(x#A`UjS3I_ky@G-Xf2a(XycaXBIw$Sh+7{r<eaG(gZgxh(j|{%pZ{zhCC--{3|X6F0%bRJ5qJ^8o78uvujhpnFA@sp*5z)6bcnvx{2ptJ|Hrg@+BOEpMgQAZ(@63g;hMDB#)l1KX|^M?eOv5yLk5&(X+2R1L0wZf@}knae8KGOVo>$r1^^q_?BN7z0f|$&9>4hcD0LJ*F_jX;=5*wJg<B=cAa9j5lmLu0Iwl5H40dTywqm<cTc1bCJZBHlwXHXVADK6sImhYde{`iIDjZJ0!E_T61eC_(gy7Ndu<Fugn7*`W%}Z${=<-h#p|sJWX80e2O|<@k#ScS7`vG$8q_rESKiX~xQNz+xQ)Xm)NcsN9TL`WJi!wT5zH+Dvsa;!!>I&xFO`)N*kRX#kb%*RHMss3`nt*`~uvWz&4-g4l+VD$C)6oXoU=GwbwPhN~iK1|H?rDDcm_t8_WQ>Yz>rx3!KDeRVnU;P=A0X#xTB@-O$Z&sgaE6cfts<v42wz-s{+h0jjp53>m~aZHX1n5+@E$dg{IBGhUgIaZ0iS>k1j^WC%7(sW2%>qo6=NQ102JbhgD4ytPVo2-`^P1>vR9?V`%dBt`9CO|Z}_GDwOy&~={1v5jpnWB#%~A#CAaAQfMM(~NVeo$+L6od^t76>J3YpiVH>&=MVrCzx7Nisl1v7mbT%EHYRVuF;Wm=-gu{+(<fG@DgumC-sUITC9%%Xa#XKS7c^&+%(_Jj0(!7s{s{ZAFp_f%sYB>xw(v8W08rq4;q4N!b=OgpF&_|U}0IC0ac;zhylG66;a@PU_1Q=F=40()plj5y&AzGXd7;X(i!(1{N;R6A2{$a=)sv$XaCCRR$kLcQ&&B;j7d6NDyfl8&n0^%U#k7Y7}3kYD+|E@1+d+it`987U+O!!G7uV^NKkgK>nK1P(^{m1AEk*@_xIPu0Tgw$g+lxUq<K-3+qWu<Qfd4!n5&S6C@PR<a9Slh+e!#H(MNqG-5_#mjf{h`(ZOCj@9ps*qnB!PY3ZI4ywxOv5wH<>tz=hs-py@Rhx4gFS9m)zm0pls+sYEnAsiTVQK|96PuL9#@>!f*!i4>VxH-LzXT=CTyd=E{o!AYx0$ZgO7VTaG5x`eV8NnZeZ-u$N!a5?>$bFMtDmfH62i&==Ra7SsRZAh$wHOuXW5vZof}q0NUJ4=E3+xo0@!l^BJ6Cit2I{G#{Yrm-o)%H=mUAU%3WfzDWePUi8=5egJA32<PTo2^u5LK6!`pBRH9GbNA1pUYFIc4S*pg`7Q}K<qLl;^oWw)j0$@N$zL<L)C;C7;?9TXh?dMBQE)OZ*(A3q@Rz!;d=5VbYw+1cnG>)q|{=|7rQ7kG`PWH%Uybj2)4+l8dA$qwiaQ(Q`%>lbI!E-CLIOA;{P)$fi=jHf6x`dl}UR%31%z_`LQ@Wplc24Q&WOVI<t6-0(+Exdh5EAG%NP(=&#CoD?35^CGK_axf-MW5UbF0XX(T&s!hPO-~lz&^aVd@pzbjX9;+fJwo$<y5Dowmn?BYXO887U{G4W>xk8t7cU-H-a|t(e$1sf&l_5j$6NB1#tC~$R0ir0Z5SWZ3ad46>)jd7P_MEn}GEzpA&#e+!_n2PoEOrJ^mf&_hj9pff5D||R1t&-vOBZNAF$*<#$?>#gBf(57Pq0q+r%Mq~hq9eB&YUrhY%f={c_qk{N_#>v0YAbxp6_LsCf`@&?rNsMIrD_P<D&d?Eyn39?~bMQ?F=FJnr-V~b*4u~&&2X`)4Enyu!tSdCP(zsS-bdJqsT~;xzUe+F34rr&Y?}m0_#<|8o(bBG?Xd}c09dVHdW3B7N>BbfMQ~+C|CDgLp9IH<*`}_r1OP<lQ9H#Rw4q3Q;`Y(jS8g?EtBsw`#~jAoQWWVcC0E>H6a&M^YYF{k&uJ|fT);z5%?}y?HwE%{%F#{l`q!dvFr<w`7ep(T++ZijOKXYqhTKstH?Rzd{kTWtWol4fQre3a<Y~1jn}#9OIOR}jA<MX|HcZ19uT|KyY~iDxBG6m!8Y}yZmonEPZB-yi)|)#Bl>c)_-{fDS#qu^W}M<HEDIum4GL%8+b-8Nr0Hc!+%Ch!$D}?{FjORcv|q@le2)Ohd>#1$vahWwqh4!{wX;9p67bl0wfubd*?hj9mT4Rtu>+t(Vx7e^K0ELTvL4t`NM_A}F3s%~5sbhiEhvJNmbDD=(-VWv&qipmDcWrIie!7hT9MR033dq3TM(@je_GHB_C8{%N&Ox7*;4rXL_Ux5)3sF;TsnIHXBIXa?Y-vZd*ym>CaK=~Tw{1E(ktM@D44>5!xKQjyx1L-vud!mB6DxE3}?N*QSs4Jn$bcmt3GWuJ>SCGSc+8#$_&5^q1?qbB`+obwHg_%`3Z3PO8}T=D^G%}D74AuFLG9$5V`-I?03!P4JHMbOJ16FG2Hcyu=lCl1Bh&KBohnGb-BI@iL}8#;{;b?&NYn)(Uq#p;JmRD>sXfRS0B;a9Xmn^4p&QHx<>QVGB=7{jaJxW!H{xS&_<{cfbEp#hh#Lu%<5h~&o^03hGA4IF4@|dq@0UfH3*YD)xRED^5`|Qk_(g996xF_fp0vgFzD>F??LBxrH0cCnGhQiivsn=ffd@X;R>dny#Ys6^3$fGasUXkAB$jA7wqvTo>6>WBPL4dEW&?Hj|<3tg_^GtMmUjysk4c!8+y=T56>u*Hone=z?ixQ%>0g*s8FQ<B7qxa)=SL}&DMgxG|?6cR+v`<Kwi42(<&w3B?12YV*FYFuq3iB)UDk)aQ|zw^1_iUpHHfR23j;AG(cJdFiPt!`T-dFLCMW2wq8R(2CEQ7aM@T?&-o7(Yu++3=l>s6fnzGqcX&ewp=@e66zCdU>Bd9im$Y00a(wiKfks?pcgj#l%1*cqiNtN<*=cs6wK8*$;`h7s|Fpwp7$#S{Szzvkdt3_K4rnOyKdFc3_dlYG!a_agFvBncU>$NQTfMv~=JMLoOOZfd8}6buFf4(jK!?~1k9jz}CT6hQJPm3>H+)@C0whfjykG#_%G>e*HKEifSnym=Tgtwx#)Y}dY`}*8oZ{^1{9LecHEl-@s=i9_N+OU$sJz<GS2?B|>lUmUa<jl`^$Bz6S@am(x<Ugp;*T5eFRn!vq$3oj*fCwasEAj2D-|z}cB=CPi^kqtg0Kk2OHvrvc(B?$Laeg%0~WeQ8DDJ!C`_tOWz*3Oj2e*@p|aIro}VBg>Rlnvg)s@c5mHv$i!Br4$iKiW@uH2iHAhC)^m3()lU*d<h*mY_TPCQk%ghSs65t8|Pp75UHJ7BgWMyN1c$7u&1`_&!88Ct0W{5-#tN*af!b~lkHW8IB%_XUnl2QhTX4AN6B~@&~%_WHFpaDyM7xAu0X2m#uxd}<pjH_9tZqH0vD#~UI;&M3b0QSgVsjTdFete>T5^w#G>f9KtEN=?`3(YWE$(8R@Zk%zF>D*R+kB@@x<j-eY%mToa!-TgkR9Dyj4Z^e2qkKIPabpyJ34sR;&w2dgn~#yIUb>^vq+(u0aQdm`L`HmerCEPR7D(J`+-PN9ByJ~&(T%ovOTbNxC6-N4G&m$92=QyK(F&l$K^H%T8^{nxFav-8!Bju(7!wpW3c24kpc~|4(S6Tirb`Bo0COJw5;jbMwouAjyx`?GKp{w+{Y8iu3OV#@{@Rd7!+XXQ#q;7(!+&~ENRLgrXLw+3IWxe-TB;^T%6W4_y|)5=u4@MYi!!>U8bR^wid*;nXfec||KP%dGg}-jyJeZ5J-GnNCgOkr<I-VIM)97FN(8<b^Kumt-^P+b7qTc|tWE{4JR9CkxMXM=fCLA!X#t3?HcIG6+A~W45>ycC?Fb?%CJ?F$MoSRcIT=!XJH&oT3K@2pVP_;O2lh_sBQQ=PEG?}DFCgv)moh}EAchX@@E5|4%S6mSOq<6`b8-0a_4!abDw8K9KKUf78OkL|sM}-sJ%UeER}u{-Ul6WRZ>;J!k@rwsP66qPyly1<qgnTYGMilNA^~aIQ8CdT^Y_kimZU*Y=Y4!_7vjx^i?!uDP6)TA`+D;4+Y)R^8zT=eXcR^aq{I*ug0zixL%1eJz09(rmyVvMA3fr0XSqM~Ll0N}CXKEUB@ImVwiMVgVj>5dwl%kMULa_d3672+R>o+E6b`&uO=0EL4Mhy_=onSR09qkk{d?r4fF$YI&_W(JLJ4qKc4gf)sDBOL#MZ_(1OZ*7{x0c`nGNPH20F~S-0k_mu`L+7F2r9(92sR!G+3Io|K*Fo7gpBX>m5+}69gS-4(xGGt#w3=AfwZvwNeM9LqE)IjAT(;Q)VD$&EEG3@c{YhT$Ji02BR3K2DHW?n#i*W|Io83;B*9mU!2)O4T17jn+~01KP?r$bo>!v%N5|rSlFIYc!q(h;<`BC*)G^HA@VqZ;fKMG(mYl`%y%-@am~iglM{FU&}@VaI@n!z%R{n8U5GXyCAO53JIWs@Cf@tBR^~vYiVvq8ng1*;#Dl>g5LO&qY{LgQn;Ea8qZtlPLN4)O4hE66p>etYGAmKatU?WisJTYJ;ZltLoS*=-6AtW6Cd>$Xd+7iO!r;PjDFz0YQnAZZejCXf+Pg3V;uucox&Iq78BVn4L9#S+`z<Oxq((KlaMfn1(dxAfd(~EgWj_c(;B`d#&QZO_dGiV$DB!4$mO~(zUYnPfn>GDMAj~dO!5A?yZD9ie5Zpp~yV9+gMa9lO-4v>ru^-{+Qx<+8Godz*>gdiI?4SeVetCEm^k7B(;KLYkP7<*R1X+eJtTbaxm35%Te}H5>woOA4Aiy-Pg36z%A@fNF#GooXo>=LoBOLm>>I`1mcgpB3H~@oazJQ;H0+Q9brgjKr&c5+|+hH<V?rSUG#6$E^fGck=fuP1?<OB62++};&8P;_@2$+5+0nfYGj^Mp;hz9$|dDaUofp0l_oRMwGp>HZv{zj$t{UpVc1$3GO%DxFpJMd_RstwG*%i<Y0GWmS%EIK}8Wk1d-TLd9HI32)U`~tOb$BH-JKt%48Qp!kgNlOM|IwG=(fF?8qVg#ZDdj$Ny6UPAI!)L1yT)5BQQpoN~A9FKpR?S@3miWQ6?Y{Yc`}HP_d)AupssH9vw~g&uerCs!ZJAVdE7K*+G&|iaKjt)bb2BB1%*2hXAd@MPU}xHcZdG;ErT-Uny3YM+YIUzc`0Mc)%9>amD0bS+p86^MKIye;!q@rS^E-yD`>bQgu%A;qlqh!u49Ef0Wr7WnK<N3soWdxmF4`>%BoN7Kr`yiIUE)RL+r>`A#uKLB)yM1FwbgCD+UY!>M$903t-O`NVi1Y&WTKi3om1D}u-`j|5Rv{TWQAbgc6RP!`R6wMT&{Bv7+DDfN4EF%n@iX9pO;y{0Wu3<$SmN2%mM_ES-?cB@Md7A&AzSq|2lbfr3iwT?L|pB^5=D-VF9NJ2`tOKHcyr{*R{#3<QXOp!jC{_==Nu2*RH+wWd9|=M7%1l$9}1_oGQ0iwLu~f$MQ9^|MzzF>1#tu$DQh(_`!s>K7+e&h1?JkREYGdGPUnFOMa{C%en931in8Ju`2C_AGPLA+J1j5PWVP@h+P&c_|q>myl*2{U2Ss(_Y2*+ef-{9tAh`cPzbQV0t`k07FZyG11Llgpn!zI7=Qx^m>j?XNCON8M567XxlOwdP$q8kpL$Qa00JNYW8zi<8K5s+^{#O*lR%zJ=FR_JuQ~s8chThn-$M4e-M8N^;uq~+r%<_bZ{LF-ah^DO%Dh`Qsn=KWJ8KVU^#SEhU97*-ebfA9eG%X@<@sDS-DhX_TXw(|=pLcyDucb>V+bVz@n6lA$ijHvuoKM1q=FRZpo3`oDutCwZlYebiPATqvh|>-m2SQ<@$P~4hVAfWQ%zlCFT=)w*;w`YDG-)C$v5<eyj)ez|EKSGC68ZcM;vD-r_+bbuI@btX-y46NlWy%0R{pXAPkra->vpbo%ga}>gVkesjIiIAHUrPA<F!@WsrLuivLW{<#+45GiS{kS@;cEfBz6|+gQSvF%U+5ODNlTxjC;hgvj^%p58zATs#UwgzzFddA~pk1R^7e)(nwMCcmsz(vX($Gkk^+nELM>f`ZmDY=@u_zV{|9_nqPK`llOt$?{{ojpa<~%5Xb&yQ}@$w{=V%WD-%#qNI?MSr`g6kuB*7!%be!DSr4`5}cA#Kok^-Nzfq*HT8oYXvNRDr{C(9A-CmS>>k7^%?@-q!2C)ik!QF{pFfNy)_aWS+po!L^KGp*FU8O$DQ~K_k+SvUZPrHO0d3kPQse!^g#=v4KgGTV^Re~_<E|fZOj{?XjeL!D+jDo+f`@hb`yY7`cF?^!IRRIF6Lk0#>QU9WxAi_`W#$Lr(&gPLxnCVub#Pc+pHuj)Ut3+v+IAoRD`s^~_k75fTLKsI&75#k_Z3d?DwSMS*S+KpO=iCQF}TS8JDfx?>L4gc%H0q`tHNY^tD6|75-Pv@wn8ekW=Bq`dfO32`h)pcCz^x27ysac)P+86EkbBOgH{RGqp@P6qvI52zo#5NboVqzy6+y;u*Ao^@Q?^(coJoe@H%Mba@&?DFkn!)NaXW839?vtpN9n!A|R541rahXh_7kNWY$E~08*MqY5-Z8C!!!RBM=Fp<|2TU5ZfegUK|{FH_t;6TccR2Srn;BldPnSkP{dc9Ud$bnPqW655(tLh(MvSpxGq=Pm&NL0#LI<>Tak+3?x)ao6TmU76(u^XrK%h6d5#92a;HeLpGv~EG!np<PDNtT8V-|kx*9>5nUZrC>6}&;1E;mbbu}@91)pXi%>|ZjL-9U9uD3Z9S_GV#IpFlyIc1xG(0OZ5J8mMQ%8)CNYP$@0|~|lJ@Jhd3rY|&Y)c}%5yN2B!4w1={ME;bkA<gGiE%SoESVT7Q+%KpmE-9nT4>aQ3P8q`Pg*48LPJbxVZ;VcuEgqcai~hCGC`>hlv08u8A}6Wp&@Eec{n=ya4@t*&>%=oDrAYAPNqgDpGyM^M8x~X32_3eV2~6IXdEy=MQZ5llWyzF+g2f;!uBGO{nh=+KKpV@__fpY5oUQ4Z0&7BCi?u@H}!>Z+1aUcevd(xySZPd-2AcYWqn~)2!;7Q_ghCSs3=S`yNTPkuxWyh^4?06NaX2*?0y};f2o;ilxE#CsLB<HIJ*y@wQprkSD$8yCvqj+o+E3mi~K94Kzh&AFyBh~l3Pm78q^X_O%nh`{tB!D86gso@p17F@+9w_cN2mlJuHy$y1x4k3`Rc$;*iN|Hv~@nwMYKh_e)*NANPcM6Uuubl$GP>e@L@Bk6_@rZxE>&g`117yASiFeyYn%BN28Ih0bgn3DRA<kLRBI1(CaJNjRQveMo$>^;{GL2!ew@h|_1NPU85n>pyS%+}qyw)YWaPZaZJ6uewcF0q6ejKKs4$cDFjatN+WFxU<uxHSb4KUf{lrhi~^f)Kxnb!E06lM5H(l_`zkH@Ei<=3G#B2(biwYNg|SdZDtq<qfud^BSxg#Mh26Z@)*)z1LBYQrc-C_AM^I+?*6t_W5^yq9$)sDHi-qf(bPS<+Y}Ka78;m{TbU#4_;r=t`s(URi9>hiZvEgwnmq$HR8}2fWzCHRk;GfD4^G=Y5>W~_Tj|$dQ(en3Ucl8<VHTxqBX4gZ*oQ-1Y!;^zaXJ;&8(AHS5|&EJL>$$DpddsL6l7@^>E9+#;`kk}r2b5~)c1OIo1t~z!u{5s@Oy6te3e@@SKB&I94f%5hgk>%#3Kw30vlu^-D}voASC<TUO%=^qHZB4OS~?`t-C8AAXnep)!{zfgw1-lX*yGQ-Lrq~HobNGWrc4g$8mzXXzmw@$qjQ0Wim;jXjMIiPPy4TT@r^l`%}mcyL(%%f-hfniZYp5F@kZ-G@Zyy1}0G?u%iovEs8)Mr6)2e<5dNhpX*HsY5jJ9;hd2G1#i5)`I~eZ!@fshwvZFlVyEHhT}aP82Xp!5^WWz<y(I@IdwXFWSkf=5e(G%dUcY^Ht*t?(jp2Bx`ol<ryq>Sux2ThUFazuC?Hr6^ry?P%3xTT6ol<rgwuRZN+1HYHGlotdiinjh1%1BNE7zI-^TWqhA?&76eO6rz2VRFw%F1k2CX}h~e)es7SK-PPA+<7Z`|EC(U|-4yklmTTGv^w64{>R2BPsw0APlSxB`{?9jtv-sFHU%3L_h(O0zfFwwx1~i1z6xsBE)sd`qa6T^Rrh05zfC0pL_VUKMU_gg=&L>LUd>i3>{GlQx-}bgufkkOC~;HfV6dn{nT-5f9;z-3IRD}sYog=mSx-h^kHKRx%s}w^xZY~q{QVl0;(`k*jI(m{X+iNR3Rq7fLSc+6P~|qIsa|CzGl|kPHs>aKg?%5{^qU>0<@*yz6}8ZFiaQ<EFf_JRCcfG;JW7wevkL*FK>s=TV28sY0k^^S+-k;BHj1iv82vkn^5{`I_;I-?#~QT(4k8yL5zF;cjsS+IJfhc3A4@KSTj?5?!Er7aw!K68ie@{QsdS}MU2S-XHU4FpeM|Jx$Kl~&fotoulK5az1h53Gxvwipb88|cD|&5RC3tZ<J*HG;l6_;6bYSi#qykLagdoDKY*fd4eka*N6~K!ClV)#>>Dxv>X69Gex>$PW7Y_%X00Z=P;Xh>v>K%vOC_!*Rnt`0;jFtENwXG9y7#}ZxpAh}<-7x#`^S5#G7Xs*bkCt?a&5X2CkLVCt4EcG+ukWCqHXmyJ*Vla%|L;W+n1jqWEuFIQzU1Y5eB20Uj$MpnsA{fe7qVezi0yLCuzoFsYI`-f=yxLR;hQBU$vM~m;Mv<h=a_GF|Ez%L&|%N(|Q%Ay^b#1RGC7}R+U(8U?L8p{B&KD1js@taS@IvB)z60^-H4NbC277xqIE?WY?CpnS)Gyvr@DIRlE}Z`HQ^sZU)$}pM=RoDbD{Qkj4O!Fg)k*U3(usL)vA(<|HVrI-t<N0ugTv_17M@vgbl~`Jhv6UTv5A%#YV&fA5`>KbP*<Q+r^br>5;a!tgpw<izp2y6=bns@ylX9#_FQh;})bOj^z6g}Fq}5e5t(FKd_FL1+KXgyB|xOm}zlBZ>vvCS=WuNI5I=K|e%cGs{KB^<zoM2oZBqVZmTyMMY)P;E*ex$N74bKn6;qP?`c4{)5dC8P=lI-Eu{+ofMFgKU?jW+HCsMYaqu(^H59^AL&xG``}5h^4x3hIZfG^vd^k_!l7?f@d0A3?K0D*Zel=*Qa_X+bCJgPC;3IlD5>|apOl!Hf_N!IZ}5?74U|GGdsOISB65nMNLl>!SRoz=;SdlIlZthp`_0+;Dk>@zBH9aK#4UriDA~8`>mbXUFY%{DvJ+>z{3q$DN{A06Bqb0~(!|6B^w@>LTw;WWxT@)@>3uW#56zPLI8Z$3^Vrg1q5<coI<!X#l?avmUT@nTiykr<RZr?4?6`RP>YE&lLNSvS3#pMzASIxiz)F>oCyIbMh?b#?MkRra#7bOc>dGu_wb?aROU2<EAc&>{A*Bb|2T4JzUn5%Cf%pkzneaRbLK*ebWo;;^Amg8A-u-~9DwDNjd5qOF{@1ze9Lb*}EyoK|4hbwPJ?7dJS`aa6z{7r=P?@kFJv_wcnXWz(L-9cnix#+A)jJ0}dr-4-WKw!pnYbW%9S@1oVN5&;Y9t3M;$aU9HM_D()Y$r9L@*+h0wI$PiqZQ)MXf$6P|K*Mc}$34Jm3bMR7V3y!oadGv3V*H38HNvxvmEfqPY1U>Cs%3s;KdZqP3@viq!0p@*mACELkiHisD9fEN|tqbRH}fmP|=O>RDA}^zg8<B6c3K!t>$LBs^dbno6cd6CWOpMx$BTf#5(qi;@HjrvoveFbXP5GmZ-l&DK3FvskU8I4MFaT{0}jjzq+9pcY&_DN|aoE>QFm5)v&c3n-Jt()egJ8qIT&xw`vsP#`Ms?3u+MjEHT==CNr~fv7wZo`TqHn5B1uDK(ZA$=^93R%+IGRj(WQI3-(#Gajtco+_}EUPp~pLK<&JdImk>1ZH8V=6}}pSaY0qIGtt(M5eWlaW>mSYppep>^V9X78^&DX$UHVdT}77+PW28Sfm4|N|u$eXe{elED@TAu?n9-C_45?OtHAkIXajJ1Y<BBi3towL$+@1NQb0MCD>HCE)<`vC<H*4>L}9zJ<rpu9fOe4XAU}BU-sD!4G#lPeBuNX+*)vmA<~hDK**pJeU2$`Su!-PRuv;i2qaEhrUdER7ah(6rt#6Mpazn{!`NIL;DfW*4hvN1p~r&=xU#v{pkp1<LPMu3SY<I~O4$@b<Z6is5-&bf)r*#Irv?PefZobu8bxS49SPC#8l4pvJRDAhlyFop{l-L;X(BJ&=ww@sI*#*5%=N*8XaXc5LKKk{q61HEa<fuJ?X~IzLCCl_UI(9>*x5waNe+}CK5O^e2ZtglvUNHU2U47DB!-29JuEQP!Xh6oF)FawR1`QgTomMVP?@edrwlbVb$3MRIZ`kpFp52)K7<T}OiTM*7+7o|MoQWkwAzEMhq%;3Mm(%dd{`tX!zOT8;7+I0N#;asQOk+eqLdS<C2E#uJ8L_gv??iQ?JCX&Y$8qzw&YrtK5b0I20U#L6te_}nV~4bo6UwHBzKadYO6tTKq_TgnZ`u4AmcYwF6F=`Sdb92LM^y#c2fjJiKB<?QL{sjOYyOY5mDoEu!v~TvH@d)r9f3wKn|OkN>(06<XlL&$ZQZnrj7O+IW#O&riq#ET8_sajKopUiWLo3j1xRipu$pRtx88hMKV%y?Rz((0&2d8#svA`tO=rr2^gKk5o@59MO!X3#8`>QuncQ4#^zcVD%?yauS?Ac$qZGgVKOQdVq9prBn1nI#^a(%O-k~)XjZ0Fu~;gr$|Hx~<ZvE$Pw`9WU73<aa&Ur}spe@|h!awik429K4hVXvBdw?y%^xt79?c*JWUO9PI-S=T1dB$6c^W4@P}^1)2Nex;VIVC~W&(@F@_?j|3+Ks<+lgRTIWfjgC$+JhRL&(eeKbd$(0LL1xIh}grb5u-g#Zb(S4lDuagb^4iC_`xvVt(k;>xkDe2nhym}5CCG-Lw+u)~8*Ljx2NiVX-v38W$-(<yk5qA4genu^9ES5v}&t(!Nw-!XN$nNW45gQ*pRccR@-wJl`Q3eoK>w=aZ&n**}WsI=B8PE-T{C<3!E02~|=4&>o@G#n4~Jn=rX;Rw{r&jiFsDIQZ{8ALMFD53z#01QAN01yCdl%l4kHm5ehVSX+kn{Fz#_c49Ti?`W^q7`y?=HdFH5Cgb3K*F@N*w~2+lS<x(A36oIljZ*Z5+7pG4DL+uETlvQRN7A}q`uEnYC4|%CW+#7K1;uc%;>aECsHgsyYC~zjT%<*e<E;ByC$;o6;m}0ADt1l<}VTKRbT&JvK*o7N{gR}?B|DM(9Y6j4sz}=8xQpRaX6qQ>7C+pk;A!|KZeJ5Q_RkH>>dl$d{v&zS6a*6=cyzp+dJ<z(&80I)9Zu$2$sl`p#k~7XN=_pNro6iYgiUblIG@Q9bjUFkH|J|f^Y}8?8u_%2_<?Dm;MjMfyzX~IuUrs+(kj+Si+I&A@$UzM5rR2xD-n1a0Cr>eD5`?u$Noh2qh}E(Gu{3aQDHiZc(t%;`QcC_d~-|#b~Ek6N#se-8jydgXAF&$|RK5Iwc9toywLLP}c$iTaLXNG}B?tlRogl>vioBKsLU<4~pr0DdDgg962YW4=Ds#FQ&y80`D_AHMv@s>?w+KA!LSmhUNAm&<r1l?y1WPF!ubEZ{?3v5>_8Aut<s_Ec<aCAS#ff;bWK$Oc##n8x4hi4?JOW`a9wSnqzP%STqt@p&0_oTdLaIytWE;B!-nPxQ$%d!MC6|u#O(f;X(#oa0t=Hcbap7KW2FZiw?jExDa8XB1AR!i_aC^C~P&lzm#TKkzzcsZ#kG|xOlCPwElmD&Z=4|CCmC%iKQt!1Bf<pY38-8DluP4G*hNc(-qN9jE<$$4;Z9bZeq?g#TqnbJm!-dR5LUBiR^_9x?3hPZQ5Jj*K+@HuRwoDYJsog&z!yd(1z44(;s$?M-ncjp~>Y1+`8MJ8_0W^r9-})wPGPFXQKV~crvfm#3`04=|{zSZJ<IlBBX~?e`T$Q8}A$GWdU*LH<(&q1~5v&bn6)1wKzpxGntQ22tKq*!UMW&Nm&(}6)j=d80ORi02e%kQPoRhZV25FKz+}Ab)2BT*&Msc6qMRaL3}2rVbhDbhMfE|#Wn5NGy-03Qx9+qkL63df4htJFM$&*+^zONK>XHmjhUDL(eBe~l0DU9Z01F*E38(oq?HciVO{3kY8$IzA3uKFvt+~8$LmX=D`x$~j7J#qbCP{VLn*Umqy2PQ5aF@nmqr;t_n3}Eskj5;MhJIHk+h*}`-!g`>uWuQ^*DY*1RJ=n{E0RHk~%b{`<D+mNKzpDqaF`OfmGVD2DKxueKB7A4>xKoq#pP~LF*CdE;!5!mj%nh2g1I$oxD1WWrr`9svmeyi3)o!*CG;0q9v$K6zg^ez)`-lZ!{^p>BukANYI>Uy&;mk#?AIWx%=NTEd-c}fE#Ny1fy}a*~nJb6BHFT@%r+z$FW_u_l<)b?P9T!G^<&kAV>lLiBMuq_)L@-Z1(id#rwVTw8|E*i!?j0Cj*-EFN63wDOX>iUh~oir^>KUzdQjvGiGe2cL%NvHGC4qW{4@B5EWB}pdl5)Q&I?*s(x%hFOQOSMbunq;$pJ-puLDr6hV9s=0-=VZbdp!^BayfIY#5d@a<%7$^_54MjaolCZg^+f9JyA$Qdfrh`)!?2q(D$G^WOxHHj4jGM~dbwh6kRnnG&VEr>73RExs?uO@!{LlR*i9$U^8Tf`cPr!ZeLJL82HG~3Ma;xUBNR)LIlXr$~a5Eb)Z2>5}f=mOaFex=OqLypL}U{Bs0bzzM;PZay}|FY&L!bDg<P%G0>IpBLh(JMr(ueUIt?-2&7m|#Zw(-1=&k?Z<{^!0{r2XRDX$}>iVC&`rilM0TF-NIIT;?{|+wpqAvPZZvII1fxu6sfV&sIXCFIb+fD@!K@Mh?k-}M5socF$7rqreczN&v7brfr@xp#~n3fXX9`e&fzcsT0<ZK1jpCKe@w&K0l?Z%>VuBdLB|Hw@{q@fhzlbCMnYpKaa$A4pM=BsI>ynwyY^-SXbxVXaRnN(2ayYHNbTGGw*@lDP=5Z|EIz#QXZeuDx@NI-Bgto_1nxZuIF&CLacfVq2hnwRE$VB0vKqKUHUJqEbNY&PN<~ZBUb>Gh-4CS19o*ffXog~8POsfnSuF=IDH1GUG#~T|q=p4T|E#+CIYyfiebJ~W(KL<#G%^z4^8N$~1PiY*{&)s3_tRJZNK=1ai$_cN0+rQ)lt)WAs95Pl`%L@rqPOiAIn1v&r&bUC(y+FvXE>a=G6X{G%Mj?Ne>>dpp(m*>@M`-mRtJgZmA+`YJq|h609F`fncmB>yO<#7xRc(wwdDK)jKH;zwAfRY;U;$#D(j%=sd_RQC&M<E4HbU4!~RJ-3;9t7u4emCvMGx>c$J&lUc_3GS+8m{5-U%O6W<&;&19?lL!xHFGnZ^Xmoi9eqUq(oF{CJ&)?QQy04bRrX|y%iB?c7}m6|0TZl^|nCpD--7ebQU(Mm=Grn8NS#_8eg|B3rrOq0k^3WH2(znwS}OUYHwtfd10k8d2#GO@l|EJZ#$08CtFR*zj&GP}x=E~V((=5O@`5l4q)oFTz&hPa9C6KGti2Hm&<h4f*tuj;j4KHienp+E`J7$}D>$xf@f0FugMVTHBTc1xDsmw{zF741pIsbSlRyMI9T75Ki%h#*f2r>@%>yIJxZxxyn-93dx5BS<EJ&N`v}`#X+G1H0>CRv5VR)-KmbB{S>@s+X430>$+w`ux86fz67X!fTzB6Gpo(EGm}9JUk`CG4Ejk^>%&@I8;~lEj_^s6xCUDG#wT-_yI9V^4vfv9QDmTz3M4JT2KL<`Dk1?Vq{54Z%QhOOy}?7>RuM$gylPhrhe;3*#Nx0Q6(M&+Z>~W{1%si^xOgl_bN*QsOoNMjr%#uPQLgp&6B-+q^&|%RBCO@wTof#f{t&7=c)B!;t@=9v5jnu+PnxwZ(`+UA%`Zz&KLhgTB0iK*SfQzVOfTeq?n`v;Ot<f9-+e=&mW874us6y)Z4E(!L%fR9zwGfvol!Wf<6OU-8>z#O6i>Jz}s6j3T%Ob5th2jEp1p(Ql4Rlg2soK<1K7&LaDGZl=sM-G~RvHvEF|pyKZ%LgQ!fB?|o@-`zta9+FwZ9dmG7OCJRmMbjG#xBoSE|CH{e8di{VHGK8%5gA_1!5*|(xNH}z-J@7NV5Ab?QI1iTnkj%2f=6P70gbOL*1@X^^E+-6C?9E(vs-Q#U7~U0Tuxi3WE|fLbQ<Upi4KGiwT9V`uHsBiJ$#a;8v6~8HW|dDNuJ#b4YbmL*W+7tn<A=KTSCI$z#nYF?XTxO|Hlw%@KLiS@9q&_wjtQ*ZlnE?HPBJWwN>`f(r7i(lS?`%@hUFdG+z{c3y<dea+zxyh^)rWQh0?uK3OtIU-&;A0J^m03+XaWE(Canrn^O6YDK62`8d`IY^==3u5Pu9G5*-<xcu%o@NjQw?FsV+is!BGqIuxDlRe@j4d}t4$#$P4p`qC)~9`|`qV>z?sp|T<J{O#FBuxdEv$qs_?vWik9rp?4S7x=^OIoPf9qFun}A}}9j#pY?EpQA{|{rE%h9qTgY)z5&RpDB=5VmR=)p9oxh0xFk@TyCI<p$0{>ZMFZ>2*9m-5xo~PlaqCw8l)d159Z`VIBd&z)G8TY1H`kX^jyY=h3UP`6cUf<k_RRcr12wyBibAOWFqbs#)HigwlT=sMAW%>Q@D={vGp3z(1X^fdl<(n5{!a!2?B3vJ^QarI`foIj#UV5P9-&X@nA1W6vOO6^*7i)N#SLW{S+~XyYxYZ^Eds@OQGS3M)?dy&=bEkp%_AKnS8HS5UQ-|sek$hDews(HvQp4AXnM%RSf!0)A5fm=yQpGtmt6&-!(XhM^G^zF)V`AH5WHN3VPE$jAQsO(}S$4isFA2j^rF&lM@p}g9#~`@zv|m{X_KetvLIdh%QAutSWq@S9-HnNtpTbR+?geDkNBpuNu4|UBBA%9GcU+ZHt+PJplk6h=7UDv#lrkf=`9=o>${r=6lemMDk&UTq6(oe!G(%9}n0_u3fjZ5BZK0yFDZeAP%p0?Gp=G^cW;fEV+3ZsR0erNi^qQXvc5L9&6BHVuAo7IY3g5h)s~1HmxKyJqV?{>*_$dsv&qKtswrpqr58O%|h^Oz(0_Mu!|$$JJ0)qB2L{U*G5W1Ma-uW`%fDOkmDJJK54`xw<{ML1gNPr1%4+5{Obv}ctT$Li<Us<Y5~Sk6vQl`@L%QA%9#6w?nxh*7Z<4-Z1T5gH!e!AOMi+H3{!-iD%KcfYp=~6;{If|L_tasHzWx9-l9Yv(&TV{RG$dbin)mSa+UgW5-BI6o6a}6T4;Y1cnWo4|1|j&ZwstTgr_3xxiB^rSF}tIvM35Z^EQ^NTWX2?TY5#GmoOa2yqRyfZ6Ywe44~$#Z4uU0ja!nVE&&348TpvjrdNDzY5!5sY#y2dPUV=!*q!l<0u`hH;#tVl&WVS)@>ETBj>O}*zV_wu8sL^&Znc%?f4jpY&u82Mg6O2t`EB*bULFFGMC`V)tG&Bi?{A#X%YWj`?`X2@j3pM);;e3_q0j~vfV_+NTI{2q;Qh_|wE{^IHkuF;L3dQVD^{NW6dj?wAwOV3P&x4p(7F&vdxswYEHvg!FN`d)3GnIwGiCo0HDpfZV3BZvUbO-2=5ne5A!nqc`Kb;;Fu;%*eC!Jr*!V6!t4N;*S9aKn&yc#WUIluxbmB^sDgc003s82DD{p5dOBHeg8<G~K4`TFvxiTNkFH)w=n`bi8t+;={3W~u>DNT1^<fTtslPvan$~_MwIb`7716+R}BrKc8CHazBkIK>Pyt+A~?={IKAGtI1R3PFew4ho8JAdXWQe+S9nRwsOe*H(F%|w89$gL#-jdc&i7qthWkqcGmOX`!&fkXpG>pd}^x^0sXszz*+aE`XVqyz69w6C-GjuQn$C{z<)&|X0wzU~@%;nS=QVvOqHmi2u?zAP>L&&n4yTPu~T9O<gO9#m3S?I}1{^wPS(13u0lu!4~l_p#5Vg*(f-kjwCEZbUt(oDN)mqEdSwj^Gn6=2SZW#ii*`$c=FRmNNoDrz7(n+^RIl!-%u;TNYke7d|cWC6e|WZNsd+t27?^o8d`w9HFv6AiVGv@X7j9WW(!j+Dfz%nDol$iFTtDcNK0fc;|{-`awA%G9vC4-V;`0Id}ny)~vT-?K~TqU4XDOF^EFp-1(Ub`JjI+Y%`~e82pP?Z>kde3)IA)vCOEjF*oPewDTO(He4Z>Yk&Rp4uPe!Nb<@7(#&9~FRMr>IfJh-UAx9>f<0riu*(NbL1CyESb@FK_!=xLX|=^dq<Yz5aHElE_;4>trd${%bxM^%^3km{=&fp)0OJ^wsxv02ZeQW5{{Q3~(i%RSiVA&Q<$uRCr!54)4j!y`nVpCdQCyuS?WYN-q48{dCcH<j0q@7*lL_tU@2@kDed<jrNni_d|8!NWh)zjwK>|_sSJy%4?yl+8T_>6{VwAYN3xAtIogtdLkR&hZwd5aI&NUH(aeP>iECj4T9$>Hmb$aixTEc+=vJ|JLI7<yPr)`kvlgACHnp|guAey=K&!n5vmm-gCQX~O+>ti>{o<fs<wq`2$aTDv}sMyp_K;Si}IprzVf|TQ#$aVL_s<NRs{6)B+Be6hK-oqLkKLsO*0ibCPZksHSA<WSZ%bIrkAF}eGC#UXm@Eqnn&kAoWZ_2U>cdPp1RM@-(DjmU04FM$;o&k=GZj3johb~v{O`{{qLs|Y>UXZiAE}Rn2<@srR^NT0PP`x5o*X|#$21K6he|BrPEryV?s*kyfWLt@^3bCWhcI5{4d2zP5g!!w)dO5b{Tf|sQiI*esiB<uCnFDy<;|nE4%5Ni|h;RIIUntb25CcWvVjv7<Xvev@&%K8CDror-J$QSYn1Ec@AKa+|`H(s@s@$%B#qSUhd?-8HLfI=porC_oRD)pqISkz^H8lzJ2ojn3_JB5>snLB)Jv<WyP8ZGtc+SzaJXt+;fzj_Ll!U7ZO6*a_v`27k!_JAjh=K*Ym^%cmLeo|!>d)iq&GgLd%JQVxSq3~2{2Vais8#Sr0f&S$O{QEX#+D%(jURy{J<t}5nIQroYLoq7Jd<D$i?Z`_J*tW#D*Xje9)77Iy_kyrl%P`vQ`Z7APyu0cgpT!6&W8ohMkygMe}ggB<A%i&g@f1vVZAG#1ue72zddp#zXBOSX2vBFRI*^sUq(KyDaf0xX#op|>!n-cmSth<dIb`3xH}dUNPDC-K2pQ<eIz}V(oK>k>?2_>A|1w;o&5ki78CXSDvmap^;5(oVgavn2S^|m=y^;mO7VfPe}O1l<fkcl#tX~*F=;6-+5QEG2T7iZ4X!5bVEgt!Ai9pFHywjZdS?(0JQtPD!XR-cf1k!sCeehLeo%5G7LrZM`xZ~+Q)ylGx&7jsDHpKsVTQ73m6<ild>YE)@)<+p(9tuR5|5_BFG7_i{6YiQ*_JN&52YJ$7*txbKn~S__uvjeX#XM1kV>{!EVMEnOQUMoIR-}4DQll+X`2v2C`g4k*_-YsTGd*-xYPgpaMWc(Gl<WXS8*gv>R12JoNGg4AH5Kq4cVr{A+GCg!lnhy4ZG;~u>>-YJFnt->ce~sd!E(e28w0cSx)6usq&d<=Tl7hrl-NrGaLHX0!MPW%Jo1#;t7JB9j6l|hWhPU<?SUG7pJtjGL|0G+cUH}LhT}P?>Sqq$c$?#WO}bd!g{3Sz&8MfMYb@YmRwXK7Y|Kfa5Liur|e0ZKqP_Lg*UsXQLY`@MpoK0RIO^<jf#C(Lgj#>pm-?2P7jsrk|A`6<kIyaAnt-%2rLl1-O;(WqC-H?NSSr~!<8wR72--+x>U8p?7*yTA@s&xF7_6zRr~!r@{Uf(qg~7Fn<9jy-rp(M%0EABrDpv(wicGpZx)t=A3H{-DII2`|ERk|zaW`xH2n};1Y_Yy7-rBpU{d=%=!g1?5KT44IBYF(v%w}ptOPR;3Gnm~AT;aJoVeAuiy}GjUlL*c&U;M}Ey{=|7RAyb<vRgA1j7iY@aYT6lRy%X*N=iOh(xOm0TyU+6tw}RTAn+|0XCeqEpi_tV`d^s&y5-Bv??z5nXMKO&onxC;-3K5omgaMHe9}7DFb_Lys}{X8>~qVn)XL1!>%XWt`&~Yk$#-=N9SlfOTPws`_$95PYLzl1s%E=xJ{+AckTXY59P&ZF)Sp46&zEoxc(@eU0|3VMi5jDPQ_!W|9YK}?4urCY%S;U^aEqgRUssTIPfn|QcmHS(i4CO8+L6@wUFCKn3WS#e1&S7ccEcCGv)t$`oIoz(?UkKWqZy9E>3f<q_)?E1Z!ibs!<e7VM1tdxeEZE;!gd|BJ>)68p*okjb=bOHmF)Yy_VCNxexQ?SgJ)ak{8YAsBKo}7Rh34c}#MfOSctkgZx8Rv^IK6Y(q1eO1dOC^dI@-2<qWRkJi79J+qLw?JDyW!dQB(Tdp~Y>R1nD6ir<2^ne``NJyO*zy0h?*q6#FpInc|@4gtH&X@h*ZSimFLX&d<q_TMY@LA5<v?u~z-but0s0nL77tl-}7mBPdjg{TO_j*Xo%fZE(Ocn?`RyU1f=dfY(5n-tZs(Q%#sSFK)B$#ORbw0-SDjb`2+ToCb4mlO5H4_on*=4)|(z3@f(Yc0KpEc;KND_g#6GF8E-QWWJA^8@`q+_6zjv=dVt0B{OatU5e8a<ue)9B%NaXui*M4}eCY<JY1l^RH@o1VeqXk2Se+P_2hS|P?cIfW?3CU{F}`towrNu4D7wfg`QGRRd!Ahg4hY;0qM{6{jb%ULOCrx$bv{&<Oa!T9h^b1N$a39q00r{Yh_3EpOSFg(ALD*YI7A{6F0n;R-}fs4u+K+^|;6()-b;Ugr=c2=eB8qje9Vm2lrW^1BA($=dUf)6v9INnzV-A1XMPzFN#taf>*{YIEU_AjGo9@Fyw(8ha}j9;8DZl9SOPXV&zn`04?{FW(wj~2n@pgx;>Ah&?4`{*2aA?+n66u}_cDwv7yUFRBmO9IhI*wG=KC|1Pw%v7?5Fo%UBL=nf_G#p8>Nm{iQdJktIupvS$$m-%)sg^?yCmt%B4(EGBuBdZ4jj!T3JMQ{eDQcjR{y?T>89<w~CzD%d^tdi3;jAO~mhW9Z4|scUDfQ1%J#?r(HYKR?wa%}xtYPl~p2p*WYnJ?k=waO3QG!EQRbYcyVqq2<%oQr?p8$o+UZ4Bo#msAruyrdF(Aj_y+;Fgv3+_cIj1X;?u8Yxw4Z+YB=%>w(!(!k+t7$A_cpuW1C8#s9ZRRV30Q!q0CHBD?mwP}pRK>qhm%RXbZyqMS4@yriMbOYHoqjuPA6NT`f9D0{Lo~PrAaMNsl^t_S3uD7ssqp+tTch<;S;ts+iDKI~5OMF0`Vc%a6%r*5>E*3@iXmGJ(a9Dqy0ZiU9_;byOqBWCQ&`yC*eq6PQk1twhF(Lz$KO#%h-So_UAAIO)uHkOJ=+AJ?Tx71D0NufYpj~**nD+=8@kvkl@q{$|FT7~L7@H<7}JTQ4|0v^;~w0vzACB15G^>CwI_NE)P#}e7IjeGO=c7Lo0AE>%h@OfwEmj$d-e)KK$S}cuB@p088gnFlS&T{R<%~Cq)<^*X6NcZwhTJ$ww&@8{9B6&8))#LO|sb`xgbBaMns~)t}8pMYtRXRDQa%U$$5Sjk$X<_kwhL5MlbO(gFh1x%%9Jb5Bm|m5s-uQ+Ia8}F;}aS<1mzgQ9`nV*AWn@sCTJ;PNWNUi2>k{h{~fVN?li>^3c-FAzoy;&|tPLXp(0`zy-5tqNI@1JXuI$=674rq2n2Q;)xWa6w=}~($UKc3AIo`+N#6;)>Q&067Qb`J<)wfEcwugD^%qkuG*tvyn|i$v6=&F(T4|6b`9QO`UZ&Iv9H8BA?VULDUADRr6cGG$>pU$9rICgG}!5cy6tHBnowi&jyRp`60#Sp<zm4dMB)YynN_qz(c<N5oLFr@MNRqI>|7hrYyz-?@L343{j(90eE=@0B<VzbL%7bI7NG38JVB>1+*wGWSjaL5qghqrK@ipCm6-)0iok8+{+DmFBn!eKM8HIG@O$O?n61-Tc*5wW57Y!jWY!F2P9)OEele;{Docx_<{C;N)S9k0wslC||CSQ`M8fyP93yB$^yXOjM*A#k!Q|u$SHtQe9r5DQQ|ADVUjgZ^R^kk{75AZH^+a;WVRh>0)6wP~$hT6Z3~%6(tPXuc+)_sR@9ZO+V!MYFXWekOIz6<t;9@VU$J2TUt@Nly#z+h3cB1tq-UVZ#_+rcZ<i!9Y2b;7?F{g!>6Vzq0E(&o;4ds$F8|Y4U|0L5u6&tdip{a5VkDhwK<oO>7p^Pa#DzD=6Bw>ah{S_q5Tj3w<adP53$i_FhG&WtDrd7A3xuF^wW9`sDh*EdEgjTqlDUuwmTh%tXFY=E!IKtuxdFD{gT1V51*HAUE01nGJQ=_z?y_V3G_1fB$j8f1ygewcz1AIQ<+;qEi)7A7m3%%D<%MG0&CC}dwKp}}iFi~adjL}*(p0EOM{8@l3Kc%K+dgvUiJDfi%ilL*I-O?Ubm&aTZBYjIaO=?i@Dp&u+lEw(8Qfa@at0KH}VjFbOUk`O`dPM?3m#&)+r$x_M=o6~(Ahx}X4EKTJ58Y=#hqCJ(=u7pxjQdRTd36^sO6iGRd1#cab~eT$?2QzdX8kAUqoeSSVK|63=~-d#Gx|AZQqVaoT&&O#;M9Gm@iud>xPry)o2iPukV(N~C!Qnt$VJs$;T#*Oscv0<y&~}<xgT1fXk_AVF49>hU3dwz!!lm0*Ee8x4ct@)V3az5e&B)opIife@K<Q=CNJg?6<>U%F1kdUL@vRadG5)j3C$*w-|uFL5q_FCc>(ch7Y}=Pm!bP##W8ouQ@pAs{O6Gq>Cv$3e8lG(zcGcq0XUcOF1hVG*H}3YshA}lnKY56|Ja-rzbb*SAy+Ga&F%r@@!1HHP?QBqZ|NMGtVvm|cTsrUg+*o*kZ>>AjZ*7D=nd;2Ij!MbP@TJB`b`w-kDTw6q?2+}E~33cRv@{iMum$G&>9?c(gk>pdlr&1<iBAidhU&-N}OkaD4;W<9^w&Ux>uDZ3xcq@y|@;r{K?Pf{RPV0VwBMqCMCzvo7Q#02=~E=kHhu2wOop4nnLlR4yEl1qhKU4zg^5|UC1jO`L=t#P9ib&o};2*P^mTUKECcg*z!W#dKf`lt`Dy<azPXAuSZ=4#Ymqu1)NnaH}#q)k5&OBBRWiQ81|F{dzO}9KmIorTJYU>E%o>3pD>I$N$DvRQYZbv&v)>*89+fe$K`GILOPFBoi5-<fow6$VG<%5SPg$*0BxVy*^;O&j~@~zO>u#dm8yfY>!q~@Ht8qLxc(kAZMU$5;g1iN=`uH*@lnGx+miAyJ>sDEN#ZH=P8P%y0Ce{%#mMyOFjN;yPjDx_L`=9XpK|eC4?lV?-uErV{!i}1(p5btGIH{-jRT->U7U#gP>UOZ@aQJnJ?y^l^EjyX{#BA6{C%xIZc|$+4Nn+OAlo1xy73>V&F$9UZ7F8(GWu&_kgIW;yA-!K{b*Mopri`sj`Q$gI}HF?!h4Qx>=u9VH1DNMnNp>-1WLWlWz;o1B0(pLB6ZgiWnQsi#RESRe*OEVfL$PHZodlHcnFJ%(Fi)wk!o<<(p9Mk1_L_7P3LyUBd8#nNlGYElQJbLWN2OIGwtwsI`y1cm|?{#u5ZHSye>a=f+*641^r0_g_IN%4oaBJ*Yq1}We&TU6tXf*1_8e+6l2_%pemV@JMqkCQ$tKhh!<;{kiMvn3g2WGx9Qr#s>$R(XU^cok1)!m*MHwxu~1l8Ik}qz$j)>~_rZv1>{sv&CCU_l99BlN(XygO6^G+MI}EV;F!`ZHD3#2_g0s$0n;Izc@P~ebU@Z;{TaQ6fA{Gs*_K0#qWZj@khG%lylSa_+<mSGrC=}<KFQ!Vnc?(w@Kn_NwHJI_HTpT`uzCEJ1Y4fI1e@4-8o^^7X1kg#<+`mVVmdF{6qbEs~M82-3zZr4_VdpbP>;(W@HOLOhe?LN^6!Zz48fpUCvdhYP5v920YoYWUHznSQ=DUqXab1(REUv`&-0Y0@G<M~Pd$9Eh`e6RyQUVn{6HLgoOyLJ}l8M<Tp}8TKb23>DCYBK$(V^)qAGBf?J27Fd8dro}i(E<&fpt!*$|_JwgOcnCAE+Wmbjfqu0?^}iO*;@E617oU$N%8E+L_hHwSK;^N)V@QZV+^2OLX_UDAvVkq5;z|m}f=cppLi4!&?3rON<^MWFiEgm~IpN2b7im%AYbDHSlWC*^gPX>8t%~=!M@VL<@vFGSW^WQqadX#MK>kQ$*2F_QkxFy~=>_(cr>rYa#biD7oV^`~l)1=3re~WV9VNLpsdy<j;lG%rVX6IifZp0!9f9$oThaM9uf{F3X944wEyff#{iK3hsl?vuj0G(didaH%GY1s5Mcen?p>_JZmi`p#Mhm5sQH`2a%WKTK;jydoQ>2ZSdUxkElP3S`mZ~4u!^t-&Ssd6bHpRy~SiXUn9j&&4ci$1ds5L$=-%4__LGzplR$3(&<8qd+C_BqYDD0)wK}He5*c~wZ!F=K6M(zbcBZ_8L(+S>SdB`;VnkjpeCi4yR76gBmB>zMdY6=m;k_58-aP3<O;!4-qu3c35Ri5F<ED;O61ESG&R~_qk3_Q$tP#PSp;(e1~rxF#;jL+c+;%RrmC2@2#jf-6G;48Fws_`v+HWs!$Y1TNza++XI!IXVMKZL1!?oZQda!u)+IhIw`9L5vY6kH0ALm1i^KQJ7SOZX%a4d7D&ctDbyuzFqEVoLA9hrGcyo@)D(AsP527M1^&A0uwU}nq7ndw53tpQvo0nNPj=~pz+CTqX-wml|HWnU#b59^ToZa*PqdEtNh)Mjs>IlUW+=G*Ow|m)I$uwoi@X3gXRAfXoj)mI!*pou;6P2%9B$L6u9GlPJ(!iY>fM%2e*8utav)ub+N1@1}#`S<KQif{>ZxIp~wQDUU8#o@(r2iF_2qJYP{RM-H6iE&*EW=h2KP)@#!q&(EIJ&K2^0q52Z9v@y>jv{_XbNcpti-Qg__o?7Tj<)^!ph;?elL!)ViEUn7iCpd5R2ornj+X(U!geXWg2MkJBaE<C*`gC7Xa?fkONyMPq$&=B)3tO^2)shI%S`8I6M<Ca;nr&2n?ReIhbzGD%Hl!Y6TKdxnX9O@a+K3R20<YA3Rl_?crl;CbYoLS&<;3*8<1&Nl<CX*?0u8Aq~SiLW7gNpm4;3<01wmZos5#W;A9msQ!Je_-5X!_DuJX7^0YraNJPT=Fv&ZW=1>st7ex>m@u*B7R6`lX+7m;lDp3sIi5!saZJI)A12z+v(7jIekYS@-NwTK+Hx{DS%ZS`-~m~ICxqLFMnG;!^dkA4!h5J$mFl<zMV0velIY&(Lt0EENUT+=6hXfPf(L^?X+c$!SuFx#LO1Y;P}qc-Rl9=4<~NRub)T5x=hFVG5wJosT2nEJ+n~F&E*nuL8Ma2=a8e_`b!myo?SV6qyoNHhfS6&-<5ait#L?IlYs4>CYc|_arAStCA8wKmG|~;q8Q-M6sB!tm+3LJ!)U$G%Xr>s%@CT439w|T6Vbw#ovONKKIBx4Ya^hI>hkKq}+JKLzS%Byn2g7_>FV)&Dl@Jj&ZK6Kxtp3Di$6+!`q%kah`9IMd#Zm*f9g@;i$E$2#kM)!QqrO(=h%C@{iIQ^@Vih!^QygdaG7UH=Rn|AHSG(;T^MYMF*SZdulUJ`2wc9$B?gDac(4vvvoc6@-%p*b`pM9p7e=AZ+eDbDw(0G?9S0do|#@(sFE=mhZlK?}11iX@2L6xGRyZI+n!8b29#LS&w?!GZHU@p;Pz|@4s42ppl$u82GRVwiu7EVu+>cuLl%09Y-tPoAaPbW{bCIng9#5rJl8)Oo_6@QZd^Js<xco}Jr1NJT<dQ619eE5eXkD-!~6##()+ZURa;fPh*z5kJBxhNMb=yJGzvDk`l9D3DqBa=L}>3hUBEPI?lr!FAr!HIthk(*g}d3t;B2=WfoZK?(y5_sw~y?O^BhBv0b{jN<Exvb#V@0svTK9xVZ@Dr{+m7f^PK6Dhdt!Uey#RYM{n1JzYYR_VBP^J^{30`MA0%jq4cNi2%vr5se5U9h14&2LK&xsrR@qtle#D*}B(E2m|(@eErm|ui<iQcV^X1N-$O(T2?Xa+mWF1f8iT=%@U;FH4ZZ{rhkkSFr@{cMJz=?={$DyrSB?@ztn_p|BtqMaoE#|aEsX0B2K)ts;O8)pA5hxyhrYM4#a)%;hay(kMb_imMQRpLXB#rg2q_HINCF;`89`k#WpB#N**^i56M-Wj2A8%K}NrW3+m(ly-w|2Yrzl>x81JW`sTV;p$ZM$taYG0mBJ+u(*KfdTAs3QORf6I;mhb84-8>1REch1Hy;jSJY=f!|hEviQ#61V!MRK_8!CB+dA%(zx9>&eN;}y4m&6<l1t>$*Y#r%$=wan;U5b*BoRQkJq8Fe>pp6`UrrYw9*)=VClC$47~b1Vyc&(<<TZaJ6KzW_$%{?Rcp5H04qO{VQPI}Ey&zzmCHLXgh>ihN>kMsInh6yu*K8;i#jgto2~ibtRf~<03#{j#{e2^0slZWif3UR`X3M|#2FL<8RYM(yE_HZmOVw2ZlDz9V?v{)5<vTtXJZ_UCec-U??h4B&VN7T)`FOCy9KG>UvbmXvdr#30-=qFB9AAyNnjiebkB>GX1sar!s1m<D?23OIWCzlRFPN72uR-$N!U3X5F)!>MummstCMX1yF5tXwg}_i3F40r?;yBB)V(a<r9#NCVn!q!IX>5N6*=U~>t#}6C_3g(Kiw@=6`;F39j?cyjG5ft&$!PU9!x&7uIG&@iKH-tTsm9W&uQtBbii)QR&_9FMuh||6yV^#0Ty;05HrK-{${;^&AwKUYTctPqpA7|SP@{nWn=BM)Mg)8w?tAqi7WwdG&a`2qRfdf$7`$l)gHGNzCh}cLxM!NA19Nbn8{O(gW}O8#=rs&iOWTyzEqNu+uSy2vJ(>9)=L0dXf4^>W;=My>a{4u>+KD!|C?C{!yq(g1M3Z3ypaJrW~ab&*RHD!0Okap2uf5;WZ2_bT7r$YZXg(xrn+F~3v3Q$X-om|*Pjp2699)1HcT(3^{&r`CvIdV)jqW%imw&$9%y<iU|Y?NMHj)nkikE(oTQZJU0|N&qkbpn3FE85x|XI$WQA58Kr6YEA^J_M7tGyZXt!%T7YCPDdXPofw?Mp*sNBjq+hIbde45KXjF{LoK0DyL%LQi;y}-%o#Up5%KBq<eqNJWEt7RnShW)(^2!JzMqkAXBIt7N0jG10Py)B@cG#VQfccQQLOQV926T$7;Eb-+1sD77L=`x0iiSq8@Fh`6&hp#Rlmg6W1I9<vPb&KAIu6&932DOkfO4F(Wv2yD&id`C!mW8aheQB|*U&*kG8@x*2A`?_CEjl*z*CJ~RqXW3W!51;v<G`E;9iAXiP!wW3k(|APz+oy{DSBVqZJ~)vRtF?ec0H`M$dJsAq0F3uj^;YMU=SN}!l)6Y$iJ&74K5A9XT5q)S+J3EK|*+1=+qNeF?aSzO=p&!&OiXgN%$!;0K$cSNmh_v_P=~$4NPCZ%huD71)jD+h5~0-ruwqMs}ry4R#(%T^wr9TtzL^>KL3tHvR1)DrDfQ8U<ly~x%`Pv<KVj+^mx~O$g1cIHTs|$Y=~s{-nAwq{73yQyv-DqNCo-XwY@|Y{d#6%?w>?Y`2JECw?v|>XM1wr@-5iuP57OFmt_f8U{OtSZ#YADvQT_BZT6;P+N8%#gnU_WCn2T5m}4LUrLv+`^fc=+GbBum<92W|-=}TI&b3AdE*tTnNkv?dBT%k81`Ur|;ITcQn@R%kv=Pe{=rkx;-f9Bs1V=GUAW~VmE|VTa3)q@kP)M-Y%F0^&>M<SO5{Ag!qJDKgpXUSk#q@!Ksu3MikDy=S2*}8}Ex)A;T1ZQlKyFkeFdxc#E7&rBWp$aft&-bh5-#!ygQqsZkJtobQeqkn8yt_K(MiC@$!9Tq=Qs2&d3w#v|22ijICa;k#~e5=nDdtn5wlx@YctiEM7}NXHeFA|wfYBT*19!8_#c@&e@!i5yy+UC%%-41&aS5s^eI>P)j%d#u@E5tg{vI3h^6{!A_nZiVSWuH)8e(pOJzC_zg_Hpk!CxLX8cM*p$|o%*fMKN-w3d=I0fO?$M?f4hVHDdV*eGod`Wo7Cs0KS<P*8;(^yQ9#Fqa3l8Vn?5Jf>KzJZnh-&z+N%1Tra+BkFw=93~tdVmxJ4|Y>!SYp401^nWC62y_%(?K*Ok2C#CyNVg7h3xsZ=J3U7nAR7<IDrvTbv+3`jcQDLeU4dpA=^yqGBfH_!hm%z637i6fA{qdE0TB7_KDD?^CmyaUp+P@fE2*o5kYIXrSL*jNxD$ghkb~`qMiQlo?<Nv`ba~(AfG4l8h=Fw&HG5tWC1Vvj}rl#0kCGHT2)n&ZaB&($E1aW(D8DV8zm_fViJta<7?6Xl<5Gy`fwx@(5Ge5N40kS(oq2=h&Y?{O-^>8`ZN14ROb9xh`r1iMbdx;`=NJS@BVtk1W5td(z?Mt6AL)t3YsE339kbM`h0uU^W49&Nt9Pc>LD?r$t1Yc#5B={W*q|XfrXUT#+AE_tl^oW5?ITb9k?3qhE{2jc@d>_{vgE{WTdD(i7FI#P`u_1r6uMaM72wt_k|xzEXpuwE#Wj%k^0wQK-5$s7c9QH(Ll2)!UU8g^Csc=X5=g$!Y=pK@B;hE+mW!2D}wY1F^@)NfH&FP&Yqr}2tBsTXcGr}_R{#YdKlkiP-#5#a-E6Ndn7I>&Qqj%w4DOHbQb0a<I%{p%_Fu<@v?Gmt~hT(&*@u-Yizh5q2tN+J79FcMnUkyO?XlLsn@vglfKuTSO`n16Tki1S@zw;u|WB{d~pJuB+|r(ql4**Eht%VeQ)R9mSZMEr*GgrQ6jr{;Xtpv6rbQ$0Ng08=VRLLuu&#jsF>!$ET+M-bA%&;yGRX>tO9BU?sA1@<w&9EOq8N`%cD;3jsou@R?-Pv=oz!>v<}2FSF5OtqEM~#8rE2+ST_?5KHCvuA!L#5P>Crf^bnX!-mAS4z~|*+#Yj8VVKYVD3zgC>$?PkkfudEv2-mkVBq^+uy@F|;S|D-qr>x$AG8s4q*V?(KSoX}3UKu^^+sBQjw4NG>$_zDhs-WNXQMpWQ7JYuz<C7)4Wn>`;)|&o6uQ`qf49ADYW)J>MktvRC&8Io)P*6=({-pN2<?aD(u~u$SisXwJ-K>xnholeu;-}2S?Omr?zgFOj2Wh3oYIhxU$P-(50U+PsKpOzMoF}&nC-laeV|b)Q29~rOvd~=a5d46%0;iMh1iT^-kaX`BJX#U|*P96_5ej^@NUGCai(fRX9M|ZDj4F;8WVE|42hJSEF>43Ys3fIkdd#NTS!eixdJ?BVbRb?!zrbuP1n(r72c<;j6;09piWsb3V%lZor7iGgb2!k}LB)V4u~>ZubFY$4WmHC)OSVvDDr?7NPVo{H)x@6ZNw{5{G)l@+F+A}%50O`-lxa=nVko<h?=aojO;ofuPz}R8y`JF|M-w(Q#-8@8@t`EapNz$AfipL2O|w9s23JwMT7OclY=L|qzn{7aw23&h6+DK#A)__LTDiF4`__*vx#IGvJGj0USG>sCh(dufCiQ>GgnQxKC}7P1nk2th@%JYX2L*Y@=UD6Rso#t*RTC`ndx|LV#MLz0`6<4hLe2yh$Kw6SkEq6r#FiB^^fv=5D*oVV^gfRaC}yPC%T*^lJNFwcBndS6yJ?DwcF{nQpadi8N)78QLlAJ}>ER*4I33iZ3j!;XxczfDi>35s_AacS-bWOtRA0Q|JPFSA1!yLrI(d`%?ZjRKb`%s@EfK2w>rrtb(H1jB6gqy1uyFQb?z=R5|0#4+xH-_X^YvVA9e`*nSqE^F<Wi(0J%*cZp%XZu`$`C1lEy`;wAWL9AHYsVW)4I7W*YS2A=&aUB11-VL$Ui#oloP<=gJ1>T3FcmEgIz%eAp24quI|^23H|u_VCaUu($?l8-)7^-OqC4w{wH=N{9RQ!vD%be!H1fG2?)DBLpcYXxwSLhI4+W0GbEX<+RMd%{MI^Ozka#yFv<ou>AA7rSsNKM_}ABynoAZhL-a^3y4@C60K-HSek#Oy4FM^$&8<K|JPT|`?<qy|40!FjtDi5-VP>GWUGxSsak~N45X1i)3dkW?YvtZ`q%?i8|64OdCM6TZyY>Mba%aNQB~-p8!+WgwXk+5CCKeTdoZX1U$94h#PyR3t%G9;Qe$X>0hjALON@Um3%n4pL=mTy5*<5o+H@w7$ubBqfAl<=0MltE0a|tMAS}kn7ICFs>QmY7zo}pV5yPvEjX$-DQ!<A<2XIrCPD^5gD;Z|AwAO(BQS05FTh^5toH|5~=QJq#(|P7dl|AJLE00L1Kt%|h0v!_HE=P7FyT169-ZW@N#eV{|o_#v@_CX`@*v}9)g5oar9G?t7`S$6}WvuOQ#t5*IcX~KU4ps&AG&v}4dX^KoR!{hWhgKz1be}K?YSC(oI%+XT&IqRb>a2Ju%32|B+~aZDCWLcFQAsS_op!u=;Drr8G2|JX%k#G6AujJ-`G?q6^RBH#T9GV?o9~zc*lxqKH&Ij#kY+S|jo(YrIa?5qM~;$18hQ6KiN@DqxsDoh^IMB;J;o9;cf<c!#5JNn=C1<cRFf0v@x(zuy*(#-1H2IO=<>B)m8vAxOqNtVl=6pnL{Jsc)iOB-1gPH|yLQ~s%%<}6l$*jlC=SAan&h8_WV57&zZC=(DuND%;+Vzws7N79@QwxTua_2{QH3MdiOpr?-)kz&R9GyN(<udVwHgTyi<_fLG}h)mCC&whJ%^4r_6oWukOPn*(1qDYT1?1dN)K_8wJkFN(D2QgbzQ72%90-M+y~q8wgoSs1pzb-TyF^HK7ALLmP4^xRqPDF#xBa#igOlC#~`4qi6V$>P|2rOv8)&Di#%-l-cm0n%7PlvjHnBN7wd_5r^53mI#R?_1sJ4%)kXR<m?roGx<yco7t5j<dmJhyv3pfW#geYGEUpi_rx$}x|1;FYjB>kjIL6e}E{F+*cT}gbh9-UFvgUq~*$3s`yoLV>85}~&R(As|_vcWeUFMk(zH}-A`#@n$zdj;3v_<5Jb|*D&XKFdnnxjT8m-|~cfW%RA;67O=ZN$+GM&f7K3Kr50ilaB89QFF>a{s-EJB{_rMKn4_@9QeY2RPz37(x_jSfRAz;7$yo4G<x&`sk9$S5g26?50ki#|S0~UgUggVKzX)vjxpAT0<t@f1ym;Ewx{ytpt}6xpl%xw<dI=V%-G<T^j17TgGEJoz6s^tqTn)a_@1>-bMzz88+H?&^ybt46_<~ck9i>f5;K37;<IwGY|{@GAU7r?tDg#s^*+c2y~9pQ@VY~L8n=U*ts(Ivr4x{ll#%{Mh2CdI75m^99j6FEiTOaDY-`8M;eZ`lAY%vg3#y-tmRa!$fPP4Vr*O{_>9lNcyTSP!=h|yr4i>V2%*_p%Nn;U-@83*%9XtY7khX^I`ZjXE~YG4(vaB_&&+miz`)J8Ngh*OP1ko0n)*Jnn6zYJeyu`i5j~nYszA*+Fi3BQ{nohE^5l;3xXLbBx(wup)QD0yrUs}SSIt|#H~@4cAAR*~*r!+Hni--a!h8LgP*}K+MZ8=+0AMoxmz#!(Ouf@5I2jk?A#T>-Ii@dOc?JS?f;!>QAP6q@^U(t52zoj+Ll{`(ZXGsLTl`8Nu8H=ztL9F7{}S;2xrY8@QGFTc2F^QodB@PuXSYMk-ME4FVGOL?giORb9MZUfKFRSzmdwvcmB=zKtIVg8s%Q$$^oiU$IbY8c<3{_qjr2c;Sg;LzP_F2qY$Otxet<S2id>^K@Fu&~onN>iWE;q*i}kKiy{M4F%`&5qYkcEz?2eiSDr{-30>vtG(;>_b_G2QWdNl<<APEYW(-Zj>d)GpgchE{$sUyWTF{j2bVv7ImTsk-Zgk`z>LN+~*{R3IT{H9Y`5g23S@nRF0L4iFBxXZO&fDD057*G^*Mh_zf5#h&zLk3(dlhO=th~h7U0>wwGS#TO&pFPwJJUlIgzl~w{!$nWCT*qQ<z1|k(o@|t;ZN0zELmjBhnWjQ5*8sJ5E|>KOsIXiynJGR>xtA9!PMT2iD&b?Nhf*i|?^-0@9dgN4i%8QUK^oe0XW<;<&QYG(&v1D#uoJZzmyN((==C8qZ<+sBeTSL$7A3g#hDt{k3xaXJ#|c3zsazyF2z#OVFX2{B9QBfjC6(r?zO$$+&@!*5kkg||xMJoXPp|-+Rrlg+2?W%Bh^wcTu3qI`oeeW7w<8%E-=&{BqSKq^!jC+&$Xw%vQ%=LE7Wa3CWNYb(ttPlCFIg$QP9*urG*Sv*j>ydsu9Z6wZH>8W9=}T&d7v<2*g-|FY06;xwnv6)aaCs4R^a$<4hIO9_0MA4TUb`PFMs06WfT<mF$@bVDP%ZnHe3w`Z1fR|Qe{%j@`CDut?Y2Rr;0W~=w)JM;VHi3TFydey|c6t&{smM_;BS(gUaehr}a~HvZf5@-pk%vK9TKa#CEg{xphcq=s8G)OY$SBiA&6$uY+D03{k2oGnQiR7<_^A-n+!n7(|n~OswEj2BZS<Y|*ug{*z8F%yizmO`5L>xcGmK^i{96HP!q6I+xF9<=`Mg>vB-?7|se(ViR<#^E#fY!Es9odBiKV6E${`Z9t5~s{FST2MgJo0hkO$htI6VTFvXadAKt9<}}{%ta@9cBNa6kVe5ls7eu{|Hg=OTIN&bCRM7Xaf29l)^^Vh%;KA{%N!Sbk#CS3UbV&d4MGBZ8Y>P6VWbc@4*21rdg)6*e2ql-zFeJ}!fcj2)X?ucrpeOJOSz3*mLD;npCIlJe^3l@O8O!~^mb>H_oNDAyTfs1~lJZ8y&*=#){6$G{2p&Z~LAdG3&Wa&m^KI}ALMWnEDuB-08_{jjm!v@5-&;m_uIs_A9HU6*o%zmYwR7N!il=~6`cGO|(hg8O61}ZsV*7mjDXu2ZoN2Ij`3{1(8KmE7+hf}mt7n9LJi}$By93WWu#2C}Su90LQ(qwPiYPOdo(f8+Am$-u!#<c?P}6M{SQ+pBw%Su=Yps;u(2fQBp$tIhV%aF<Erc;@0~(OuIekcIG;yjcNg<xMlg*S!#pO+p37C9;WRU(MA8UcRz#J6N^l;dfv)4fQ>g$}+v-d4sR4W$9_hcKh6wGobFqCVJkgy6cT-L{)CqC~Zc!cP2=P+Dzk}Kb)+evVs>4ZcH03X2O=JoKrjMt<h{0s9@B6Zw$bX)8CQxk3TaD7*5QZXVwa%J557fJp0TNH2=xN{V7Lf7ubx;6*o*lid3i4O$U4O|oV;_ejeX7MH8G;;T&nAMbO`U<WlS{aj@|8nFWHJFr@wFf$dWz-b4+$=<iY`><FJ@o;y1_F<M9Tt4e`XtR^X8mWs&arq4Ki%Y2ST@StXbH9}L#>lH*$;VxRi!Nl&dTAcjkcQV$9q+AnkVMnUb)SUQCLnUx!7=f#=6S~M2x^{#DiJeDs447Ru1W^(qB{vF^J!>b+#Xf$Ow#_rs%3EcGp{yF>zcK(&rW!WhmbG?MNJ$#DHlu61xb{RIYjco)H$}KV1@|g@KyP0&FMvylNpEzmP#2rFai{9(A-N5^E}TpiVT?KHl+lZShTSvt1JD4(Y^)uV^?cZ|&#7x?1u9juY_o`a#wb1^zqb#I7?ELmrGgZvVhOu8~20q6jHOaE)-3MQJZJ9p9G@-J0nLu1EjNwWA`EQPs(#L7zxQn1pHb>>#YqMnp3^^*Q;seBKP-;Pi<m@)4rlnH}i95p{lK9c`#P%&-8!<=<;GE$|j#DcUeq?0kT@aAr@50>CPmy2Q~Ng*mG9&M}NCyR$j{nu4@uWBE<a?k!zN$VMSm#tfmW9a=z;{2hYz?WNN$AqgxMMD_V)N2a;46WOdS)!DQ#U`~u?j^Pu9yFISTcF`c&ehg>JYRhcqT;8}acyyf^r^UFD)!Bqt7}+zakT9;(%iTI{GtSqeky+;QK-w5PB@odZfi~u}Fq*lPVSwI&LEjeFBw&hn;HuD^{3<EZ1Gv3sIq&z8C!4>sM@N}K)SB2;WNKpm-e)fA7kjl8lQb#=kz&)ZVn6NSl@$kYp_Z{V_ec&&f;rUyQ*(++JM7>LwLS<1t@?x)o?f@PeR%J^gfwf_0^-rOY#ah-S@@{?z~ICshAQc=v@iqRLz$+~O4tgK?{MtqjN8N^4I7$I?FR`$C<Hh=;$o~LI%*7krR4rhE^t)-PO#P#sO=`5xknS%0;n9sA@_#!XrFJg?##dC?YDQ1&^n1fy5>74A|m`eR|TgiVyp{{E6Afjn7)sT1oVR<uGH!S=VgHIK;FWDn=L)(Qo=9lvmW7WhSdl=f)03(iXFPEWl&m8h-3%!7+w0l^+b-<$m!(zQ^gIQsKJ^{9ld#-8lchK&ppP<yN!pkbgD5>bfrBpo0qp}M0r0}C_rpenN5@eugpubk-+vunVVCIhTUU{*cXV=W9~k&GF0m{aq=oy3Bi$~;U`ITI+xyG=;BV!ND+J@56VA12pD&VGAqrz6*sMN(9;`cgnC-b)`GiPKn$;l$4tUpp<l)&!J(PF7#iq!Y?1Ti{-&Ak04bqEDs*^YYNxPg%=ufQ_diHGoK1WPLz#14ctrexhGx~}90`2yT;RWGYW=JAdSnVn!0ikeWEDA2wQC#J(Ae}?{Vl0?-_RXWi2}*oG6I9LMPs8SYx@=D?QUwz5l=aOvvmMa1O@^vCZ}<iw`qyfan!3{vW81zTapd;IG^6GP}a85KOns&k2tcyZ@`SprqOYDTM0hN)%^qCI{VXzCuc~m4`7w>lHu;W0PGS^Vr9GkuWx!1c%E9t#JsdwVWjS8ssDJKmsbSRiq@gIh6SKOHBjBQTEtJg3F687&QNvk)8jICIdp2-dIro2G{#{3C4Y?x9w%OMc$iY0)+Z)_BCUx&92F`X%u)!s+5fu+_dE3b*9Bhd)OwiZ#&oqvJ<SX{Nc@|s02@bxiQeU0W~<!P`;E~$gk98{flaG4^Bxm`$DADktX58;@&2O6XHR#sPF;IIIU>i-aaJj6%ji_Px9NJ3!bQIA571XKhI{QNsYo3AX%8?T(JqtRig1+9ZrDE**0x^>Z4dO8+%Olw+Wl9ZOTUD9g%1x45$oOK@+O0(O3N~^k6gJi6c`Vny^Sl5M#iZMJ^TZn1Kon&_k3~Brx3|pJAmG-vo32g9t!$!?dThT4=Ua=5%l~6!D%GuANpyr3xfhjEyvj#D(n$Y)Fygk9?jST>H|CAlvPLGkfb*EH6_t7vp&r+kNIIHE|)kodobWQ8%(W2ZdtiJ0G7FCLWp$5*KM)3BU0%7MWo7%*`IBXbY=a)*bYwS#EPMo{A+XiozhFU`|*(>9n(Tu)GX`mjE@Bx)^quc<pK-?UEHu%Y<>gv*r-GHp($acH;xyfT};cL{E)?_fBb?<Sfagxw9>;m!>+=h+2Zn8O=U@~tiAgxy+h%(m^qg&-Q3$$OBYUF6rd~7r;daxV4It?4}tbfg8D*kN_R_KcnsFgPH3}T4E!7l&|oD&?Xn9rjn#+XhYnj#elUm>5ory#Jvbb0<8E-oN;bse1%Cs?K2pMc9cz64-*~&CDSH34<x{rQqDe<Qnjcj(L?Ba#N$iJ8Jbp(n7f^yKZlA__`#3jw+=o|?RY#tfF6{eUG}*y2le`H|2UV`>+o{(y(xjs0QpF{_s*f~mO?4IW3<p8UO>;ixdkuHsovcaSTdL5BW>$u{e{dwtSpY&^0ng4JF#g6QC$*SsfI=^C)IH*I=|)Z|raRxvu4r{o%WGJTSO^ywdfTNlghcd+D0LD-_(jP8A^R9m(8X5mjDc{77Nm%}aM^Y9MG!3H@D=)EI_H4#Nr@Uu>nWwg=x-se33AyJvbfgrEqv+Ir5a+SvXu_yF%8yWWpyT(!thgE5mKgsV)y+zAK!h85VX~>S>S;hjr~6yZh!`nO7q=r!fJ*LW=CV4hX68jMFn*YgypM7X;q26ZxVfMX+(8^ycH(c7~gCVBrH$%QXF<WdCM`j<f)YVchEsGGAk)LVzM4$&AW)~9|huk$cc?4WsKBH-!N`+2i!I|Va1CJjIqir%1ZF|{V78~K)*w=8%vbo0!km<#2;C^C;U41;P=6#lu3Qp$)gFwhuDHU<a)}a*QacpXq+$06t^klXE^;L#(ziuYF`_ovW0zmMbq@VHFuscWvWeumJ!ozG%8?8NjSdEX0Y1O#1OEK0WQ7~{Bho{wS{3H2Sy<9w=nn+@G^TGZA`g6Qkd#@HvdCG;ifYW1k&*=<i&mqpu;0u?3A0V)vFuW)mMt(Ad>h@6+7tDRXj>EYMJ{IAO7SVb8x>k7vDb#XpEhU;D5AszHg`(ZR6t`fjt(wvN;wF9wEekqGKYI#d|)_Ft^7r23?@^+DQFM)&atUw!nhp6L&fTXv$%3){{1g3U5qb1K$+=*i)`zv#bDK3-!aNm83}e&(#mUqJkK^>kUiuDX!~LO;4|^oy*%Ie}|l-<_wk!dIxHX)Ms60W!Zbqf(UBrxE9Hs-Qxa29Tv*JsAsC`4fMt9xL&m|p_%jLNl0=K*)ixI1V%^t<x?Xtov<MkAB0(ZD8Pbp6jUZ%1p6nt9!3byxZb2^C83S49NK}>{+>$P`Nq~jceitxSbP)Beh7MCiG-`fpsntH0idw@N<*i6rSr;SjNO7H&vI2CUZ%slDa_7OhT{rap^iahoFrAtH2*$G0(ZU}y@qpd9$;P~wP?L^JtL&%WnLUUdNnCRjqJ_M2l<sfv9;)+$_;UsI`iu1n!&%i4z)tp%3CS3R0r?Gu<;F|iOlyp5usXt=8~>=csRZAI}4m&YTTmMi?{*Tl|srqT5wujoG?G4@UIN&bZx}lGgatmO0Xj>OSk>Khp}}^Za-Ho$-D&r8&?6hMW#0QdRltiRY$-F-6o%6!663=DXr2E%sIok9NvYLtVt*B8IwU!0QDHx4;T})p3JPb=${jRcaUYSJA43(6~xkuuZj#xDmsO5YX6hq?ZPn3X_unGWf~uX;7%2=E5`t7+1V$hVZ1<HBa&Jc>7RlJT@aJ%30#1JBc-fO_Fj6Ar&y<YOXvbje%0xW^&h9;LGQ;1H|Q#!GF#|Nwr0+Dwqo9P>ZDfBQ*38vTTj_&+o=z9>B$m;VKYWashp}T@|c1Hr30>bA8+7GvSY@_j3BX*B%OM#3(Gkd<*XL@hj_?!09_u!T}mw)O|iU|?qUj2ya@C+z4mUbzmxv{kLV2(dX-o=3DokSzUK(Eeb~)rW3LPW7&6NZe<JiV9ZaJyuIpC3MY<0pSu#JzumYkXg+<D9{DQ|M@no4~BhcpN@0vEOE|=~gR=1!@%r%Rn3z7wvDJ2XN=o=a|xfG<RFKaTdcTx2wcQRsxQmx^*=VeU^n|VZ20W*Z-&Ovcc5+{vG6$|MWMY03y$p_NH@KihS*CEfS1jeJs?s$LrHOj>3XyVN_Mr>TzS~HI}MY{zXR-Xud8;S8xP*C>f)1RmOMR?)ElsKZLh&liiDmlrg%W4@IXU869#7*dRfq+Zn%M>)bIPNhcngYPQY6<o77NA=sEbI+v(PC<^GD1Vs=eSABI4gJ-lc?fboRPupWL!Tc!}V20zT8w_j^<!?uv(Wn8WnrUNQBC|Fi|!~8W0Q%iXw!-F<Oczl9Er<`Hpa!L!wmcAXVxd0;4*cyrQpk-7junA8dUJ5^O>WvS%g)b>?1Ij~7&4SwU6q3L|pR80VPx@VG`kPY2l~BLgc8XK}yy{5YLUHxt4=m3j_rQI{1T@&nlr)}5nMP>C5uG(?y}Sz<O}XH}f*G~B?sQU@|<iaYbBaZnbCiyn4X_on=M_F*d`+4Urwn!7|l6_&obm9u(-J%ojrB$bqib%=CbOF5Hr<N9&S67Ps&`BGbPKN)dNQz+e;h}eZO(hV3-%{OZ>W&w@VaRF2p2cxHxO{J`+oJO_H{x!wB(l#e2_zDIB2YE2ou``oXD0rYr^k|9j#WhY*yT1TJ7K%Ec=EZj2rqagIl|WF*Ah>bvK=m#?U5v@i#h9XUkT0-_)R+Z(hq>{kr#ZH0>b0hTTuw`7z(#pojrgFO!zH!np6wNf?WH)<5G5B*4A)@LDt5*?@&sp00k&b1gw=P7oImj1E()2^E^5r|OMca!o2)i%#v#`$=6vxWM|jUQhB`-TgdvSltPpCgf~$Uha2a)77ltQ{dQ=s4wQThGiQhnUi%WeKNl|`HsE+!Zk1~D5OT|s#sLoyr1o5T7>`OtjUkXNX<hO@|&!8yrs{iaM0GN;FOLg-;p&{r2()3ts7dM4d(xlu9`V&d<IIj}<_NGyJdmM+!#?ZH^A_YutVc4R`-!S;5*BkR5K4-<6echild0{ATBr8~ei@uD^%E0Hq@n^sc&l4KLj3CsmNg8Rt;Klnq$CREqYux(1<cMw(g3mAfS8NA@S%){6WVg%~D*<M=pgm2iaO>nnRZS43U8V!1v(&u)q>(7rkw|Qq2qU6|gVPNbhGr5yde6Nb38;G^Cb@sd+7fIiS>BU%*^bU2gCBB2j&y@Bd}%0eVoB7JtctgpY@obWmKJ0%x?uxDV*-iYQ{*%04I0O{$wsk>+RNT4=}gD{@5~`m0}ULL%@i0TVzihJRu5}1-k5-ooQ#;%4lE<~SDMJT@8ki#_~IH1tT@xFCARi0T|#!A=GgP1exHq4c|C`S6R8D#&`a6Lb1`2@Di>}{S4KjHYyLKzo}&x$zp5$I2Mn|L8!$pkzJio`*asDiQ<^E^Ttb_d5^H{Ha{UrV7X7X5XORGc2|+hrs`qNOwSCh5(S%M&jEd?s3j0XCF;BKf?#&Y{05lK>jXn4~e-^mHl?^K(r{2xvYnkq>TT3gkUf$9|n)#xS((ee2d2OZPoD?$b1ykP{RDWmbB)x-pwQZTT?E!}kr4|Qaw6lNjr}%d#Gq7>61YNHHWH_1?OMfBAcM=#;Q=e+>&H!PCXQIJP#g|MwjL(}-n0YP4Q3_0d76MBp$yeJ)r><QKtN+@%ZZhDZy7EG5SOnsXNm@AVgUMZ20kgHc*^BXp-QZOj2~?%j<s>Jbz((N%<SkcvY^s)k=KNWjjbh<dPay9>o=*Qq=z?2a@*2ZS(8>t-2kds-*er{U_a|KA2RKUVPuv^?WF}oKBXtyDeDPB@>g6g}d#xY!OkDQn3kZnFnsym5ihXz-wbNsLFHB)X<$_qdfSvBIu+tMmd;NsTa5!KEB&0Nous@Zs&?}uuDtTM<yo71eC+=re_j8PWpYzMFvNkYBwtqh(I^R00_o_SORnIGZo!jm%J9s#-2Vjo_8H8ikj4}@!1uVYNG^kD&6^1x$kh6twyRL%FaJzAw&;VJu8VTKAPz@GMfJtgUW7?K)nn6t8bYg_p3H<TpULnGpW_a@q_HNLj?}plLgOa-_?<P-tTFsAc99U$eUMK0mRFhua9B3m6VNlfA@epYksI?LmD;vXOstG={n|d^D$j~T2M$C-;@D*KJu{9$?T_x{(UY4;dVKfo#OB&y&bNE2B#1dT5ECV>k2Y}3WVAvD0yfLEf{hu&9zz>-Z3Z<rrNPjeY{1~0%61;ZITc`Y0xE!wpxhR!3!7|j!VP|(XsDDK~wm^wdq`VJ|;&i*_R04bM|07aB?PX<1OCtr#&O|?3E}W63af(XWO={67LPHU=D$kunBCNqE8srTRbZ6ZRkGSX}?dmUDW!@vDe7g=3mmTq~u=#GCYxqu#s{$#4x7HgO{n46R2oD6=P$9Mp5P7bc9iehymb!@YX<G{z%k%64#~6x1p9`4_u)z7qD4Wk233RnGb1Qy<16J5~5nm?!XJ@8|MPdk<Q^ATwzXG(Pi>S}X5v{d{0lI;<53ul{&+%5M)9e4L(j)$*lKADlH5vs+D-S1|=OQaenQhW$=OAdZpM?P{0F2I)H8i%{FO>vpWLh-vXO`7!*{jDX>mu8&^27t5AE=M9f9{^xH|olGI%4<IqT0_sq?_zruq5EA#U$_J8f`TI0)vlLP4f?{DH`=~+R@syF9Q>w3lEHs$ie_Q`hY=gBvI6%(R(6iOKCi7wBrVwm3b^{r@S^bVYt_^g@F|&r-NJyH!T3gNI{vFe2TK7f0~^)ksV8vW-H!kDCtaM?oG}M%(jxEW4;$W!cGUsxiUY#oylq3m7L+_*JX{NNwWi0JQ#Ii)HAS5BeZ_52TlaW`Gn;(-D)kSLN$*=8%;DMgKq@NLlZ-mfBZzee#?FcfrfR|_jT)^<&QE~Ym`(Ig{d$JZT=nu#Tsc?pdkjX?`!udA=5;yMz(@wQ(wnb`wTTh0iV=?3nk$$MeHIBSPjms)1LW-Uf66vsR#h8QL`X%mwE^sTGlbZ@+Vkvwt((#4w)K}(!d8OMwEtpfFW`e&ZO!nDyN25%+2?N#!TtkjwquVN-eTis9PMt{5h5a5aW?RI^!VvyM|z$fbvtl36YK|r|jgpE@hy-v+vs3C`Oa-@|XUh>H~IkQKC9QSM{mxaJO?^yG7Y7fX-|w@uRCM8Y`AZjp})+AC)Ms%SQh*J<f+kSg&`*P-!m2DH|wQ_s|!rBndQzGDQZ+QjFID`a9^F{Fts0j4V?fyg`M2-L#l*%w<ZUK`2*{C^iDMMeC`_PQTE=bo&ws)D$3xRYKdMb7)|V0-jFV)tUR3%1Q=(_Hte*U9`wA5|s{;(pZN?Ey}IO24__q&uA1;*>0|ii8WEASUE7gOL8MNMxc7|(g8LFZcV_I^-Y_hItWFJ)yG&<22(#Vd&a_m0o~>1%TWTgVH0F2i!6Da&jTbp6pxe~8d6YTzwys5b@(<Gz`+rkL8j!igW;#G63rEul=r#csJC%e5TL3_EeC)6QUoheHBjjjy9Ex`BJ}5w@b{P*XwwkdJXCr%xz>DsZh!GC%yB|cj9kfVoEs_HvZ<ek+5|JFfjCsJgqXItLiEW<y%PywJLJ$pqiZOH7V%k2?*W)yLj%V^I01X(!K_*3h~dM5Q`WUTP~Lh3HiBH4UVv%?4b&RyIjmCU4`e#5re@RV@DCT&BT;P>FJIv?0cqC6oRIgrIW~|yHbIjIPVQ5yaH*QR&?H2ITt_Ps5GVZW>W$5q$q=}M&TU78ogpt~$84TS>5z-u*y8DMT!MRlcfv^C<cnKYef2O=O)3>gIX*-)Ru^jt@YHeCvP*TUcj0Ps0~)HHhr#m81yXv%N&%&jZy21^D?Mz9j>qJ(cceXpLa9gtFM=>|p0y<Wctxzv?V?ZK7CB0g>4+u-H5d{v7;Q?wR~H*OcG)hIa!8Ilz2Obox6IW_O{;@wrpyR~2#&~DHPF7nT!=tX*7jNG&L(~eDlNi<1qdK6GAzdmwhuREK37_nR&IV@UA3w#kloj5pmPVRG4eDUcV!Gmlw*j=2vI(QDF_mtE}c?v<L18xKE@ert8yGYl?39|;@vVI4IkwS7TY|K+ubV4u3POv*hUC*1+Qe!g6~o^8Ja?Z)@054iGmdJ#{lUVE!?T6&{cic9=fCpm=*hD(@N>iJ(nBZB=J>7UF#>XZwv<J-X(>q@8Jc{fm<Q3bjLRE;MeF36IDY_mIAJP^~Wx;H7x&$^T>>IdX&*N&-+7I_=Uq`p_@!R{)@xW+^E;Z6S7r3NBs#eA`4Skwtbs!`>!C)JY(;Y@>+)&&-4+GNNnX}O|MGg8MbQbEHIC}_zvje(&ic}u2UJGz|-IeCiXs+CqdCesKV?GFS5W!2)|2lQGSd*FcoS%;C7fa2!0N_CE`H=892{E(ZJ#mfd)kgA}6*+%<N~O*(REr-5lGo_MuIhG_lXOgMW?j$S~hOIIUkb=xY=-<rM;{j2XG2D!#9d82{}ss)F>oT`+H1wtafDW#6(KQ#8EToja-t&yC2tV7|i^Os<s5@a;{Pd+rDtT_@udgLxf7R{aG?$}@kJN5Hmsx-Qe+$h2>7YI;S=aL)6RK)g^&AReNz2)VtXYa(yVBgE;47|Oi%OSBE}XZRt&&yzAQt*8fsOyo3f=%Nw&#4LHWL<_)f>kNQ!wlAC`>P1BBvvD6m#)-X<=}i=0lgTu_%3td+dpUtkO~Wy;b_W9K;keVon1^-Dd$*-lHZZ+BVw3h`I|RBXY;@yS!Zt>Lh@XxwVOLWEX0n&B_mhGePH^D{OT&<ZqPHtCZY?#+G8dBtf}H;xiM*O1CrMt0l4sJE(@F3x`qj>TI@__`1&jH<msEEs<?v@;s`peYF@JPSC^xvBK6KO_Mc=H@yb2yd75VM>E`TYzXQqLBT-*$u6Z9_Ih{yDpMHTKXfqsuJTSHx{>R^7ZVDos(Lg3NldfHsY1Qr&<=2AAf*afsbMF}Ml+coATm0l<~gQF*(W!BCJ`g{<d*8&p@D8EVi&!rhOh&s;y6LQJp{1t-TN&G*-yhjKh^%vm_?%|UF{r!~Mq@-*JIU1Z_M#D-FU)y@xScYuE2ynVjv0Ud)VM4px`$@55&{>h^Gty|F?fa=IQF%$?sq}(x`5|i}%qRx?PF9`=z9GJz6E>V9h`o7JaB~0&C7)?L9}ft8iXG`O=oqeB@79qgE|z4h)WPQTl-2clw5q9nWR;9sG#y4j_sI+W6H|YYeD=*Jl~N=glc)CU4~-9iu`v<bTw<*;=OImM%7=7c9t@x4eUW_NF+7(C*Www;^r%qZMyMqD)&&X~<;NK^kAKB9mqWtQy@&F%jDS$pI-Hb;FBcLUE32Yu(-Y?|Vvv9VJ6Rc=HWjv9MKpFq)%BGd7)P7Id3&BrSpB~b!2?>vuaBe<Bl1rLssahG9p67iYkckr^ZgZJEXfET(@f3Dz}?KjZize<TU`qL5dR{h#{enSu*!8+VNSYFX^o$1<K&iH;jR_@o5G2EDq}ulEDJSJN$CK{xx+G)9js}AOh6o(EYEsae@ZC=oj1w6JrNyt63}vExboa+i=Fmr>R<c_NLPj{Ju+{Mb5f9c;jEc_Tz%{Fo5>ed+bUB#lx15maxl-CJXL;XmU!OqI>6@*+TR8AfsAVfzd+#B0#~o;%O)WnDZ6D;v<}ri;_bgAVoAGo%mU18U9>ptM}`MXLw;kI2q$ng10HAW{0Td^)TRPp(yk0)L;7)t!%VzQBje=<hSJ^cH`!h`y%PmaIW(-&$ftes<HJjzZy~1N0uDYZFPXHd3NeSXG>GbKv6+MPBo4~ao8U@<`E)H7!~NJ#dJ*D{ELa=p4V0>5DJwjI^aaqyO$zw+&gkKm0mVk3Joz{yys*|lldRlNn1+(>Z~<7XjsX+<G!>tGvW7O}yt{{WBXzm_GH<IR(R^;WY#c!vck&$!buTfz`z>7h&}V=o;WvYYZ0j60(VzDmI?gbm{1(^_pRQT4yo==ynH<h1Tj&ec%LN}VA(pa6D;PC}X}X0uNYLOwwj^gk{^3GzWtIk!Pxoaeg{_V)YIijnV)e-yJwA+Bjf%`0Asl4!K7~>oi}4ui#7{0Z!js5fiYZLPVnz}Le8lJRghpyT_9U{g;b#?71~qPlBv?H;Xm6+r`^)q~D$qoev~U9b+i!)HwwDf{Z}0!?b=)Mu%<a(4^!xojn#&y3Ol|3HM&v?`l<nsBwC^%RBDR=89W`5E&aw^T#q-{SFx)`UbC{n33Yg1vZ5!=F9n*SCW1v=i)s~bEoX{0?*lytO;=x@G_iZ2pFUQnWB^BlXv>%7yn0@M8Q?rV)>E0{oM=+Y1P*rp{kBtw<DIe~RL6X|ciRc!NqKzRC{CwoL5$s5r-J!rlx%5hbEpgyX`@QTZ`Q)tb2rq<5Z#|(~Dj<VppODf7R?(Kl_grNUc=RlDd2{$BlkF-lid>g4hl-2n(1C5~1&As(93Y<Q#b-gM&@XkMNI_3Mis1|KXIGT)XVRB9bO1WoztEFKPzYO;83H3G^of1-Qf4$qB&fHbDJ7elW&-zJ-F^4c^7_KipbL~APuPmwjSaP9K=-50WD=Ws0O~<<f$Zp_U<n!y3k%r&W<b4>_|JqQ34d0YFVPoK|Jn>PSKT`=doAI?X}#!078gGhO5Tkg#L6~cgAc=d{1RTZz?@yU+XQAyjS#cHVyAy_saN9mB>ZVNAow5b6=cV@T-THtgUa-90&Debi6W(8EIM|ZRtIo>GtXZ&c=DPV<0Q)TZ3iA3O+W{xNpma8&y$~f>ggs79|AhfC=x88!}vx6a7IDSCDTeJ`Ik@vB2i&Sd02F;P$8vmorptrT}p#@>=f}k6p8$<Z9IvP32?4mFri~2oHIbs>T8N~9hyUq{caaM#3Z~&RGs}q<z$>t5F#?nHk!o)*d1C}x{z8RfeS*_c@K-;xMivnoYLT8ttE_cY|1G$hj?OZ+jyUYnPFdXVz4Pjz9%S^W#F$GBlbbcTA`$7wb6O%2;R{aE3_DCBvPmrKR(9UiUH<|N?s&NU%0x*aq#n0YH=vT%D{-@3R^?wDEk*OB*esIIVyL|vG#6(oXcCS%0%H(Y@a~pT8ij_G3#k{#o=R&ys{-s0}q?UG66ERCKjlh^^S%@%!#^2&A#Fe6-Q4V+!4o%Hh;RIEE8JHEk=ife>h?qBi*<lLvkccH;e${sPi#wiKlG55VrB_V+Fw)MY-bAZF&~LY|_&xY~l3(#z}ZE4<IEm`wh|Cc&d5P&)7#IN5ABSC^dZHCU4C|&nj>;JTz-QHp)jYWRL^lSTpIm%f{xWZ7v^eoL71&dRfcg(<tKep(>4(T=^tGG~C>qlhNZ5c&{-QS`5TJw%if|l;d+9U)wQ$HjQK>zFo4-3ZoFQxB)?YqD{8l(A)G_t^$ism-onhq^K1H2SkgML_>Y}emEXLi=L+#n=;~z%A_656MQjovs!7LfFn?T?zp&QrCK~$v@gt;gl=u_4ZxB*vtQ;+-?d0QVd?13%Guuq`?U<VR*?#XzrU?j1=osm-4-4jXHVjRt=Mq%^(_warw6_4)2nU3NKZ4{1|uw5;Q6Jb1z>3tX+D+O0YF?}PTp#GAsa8vkczT|HUWVvTO@TgtSW=?MF)|r)(To^54vqocUe@u(J2^6stK4mY^0C!_#1JePL6zC{#eR333b%idq9gLYyK|lkxrII{U!11m)UU|>dRcK_!Dog+8GWoB&JDc7E9>?-H>IW0n7c!(lHCzsyJW#d#GG$PJ1=ETx@r?B+;`Y^;uA6Jg}n|4S`Dnehc>B(lX8t>8CN2lFN(LXOV#mQ-O}Cgu}cy+#xB8UJ7R~=p>{QB|wXVx{_-}H1+VH(l>9$Vk9V+grAjCB$nA5t?%+DaD`ZG{=-9ao<VxXlnCj9-K7x)9e9n(;7#5e)QE@KbppgvJmF&v*}>;KC>Tt9yExx7`QX=ltORq*7EnjxTl_HV!xGms|I+(*ti|u==>+HefmtN_2BlQkaZ)0NX90_va)AO=+;K100Yl<Ju$}1y{UuTn5grL9oXzDlSUL3ocN=QN*FL9wp#);Kv?DDQE?6*fySuAo+L0ey{EsxoYq;D}Hq2c!wx3p$!H?`BKyvFX3YxzN<tyo|^bL&+KZfpc7@4O1V=VJm_;(`821H_*lM*!SvaTmNrB%1ILzY0=CS+351gp+4CyV;3ZE3ba;|iP$Q5<|<EE+MKTq-HKFh>bDXw||YctMHMSn8kRNFJ?%ph$>xKF?0h29U^Qt~>frAEJnQdO<?Jd9A!Oqaf=P^unD+L&TlYQrjUmB(2d^cE){_EJP}$S1FYg`)(Tr`>`>0E9{~e@n9~Eo5m!Ew+Xdh)R{gz0P`Uu2&zwwLoeWR<n%)NgdO9QFk*?MVDg0?`k_4kfv?5PDH=KoQjm-f5I$XSIZjzf5whZsi(Pds7cfslawx?VG!ps$ohJ?ij9pYQ(&$zP8oTx-mmp)(dbZUnW#9?VG~jcq{S%#r+?Q+4&nX{4L%w>Fg?C;7Nm)a;zS+q5^FP6Ycwzr&&?Q|=+D4LdyyA^dB@P31S;0@_ph`@Y(iR$X;HOzh7VT|g=u-ys4PuzGSI(oU19qJh<?FW699YxgLysJ*SI93?2cs(zR(7ctjV|{bJN`Fe5cMqz05ydPekPM~KI$+=DT}}A`3c2Uh&w`)gsdggfo|dU#+;MeMsfjlB<NmvvB1`aAgRC9PHW+nnWnevGnTK+QUk6eu6x*~xk3pIDPI^oSlm5nYwIp?;gB7{NvP{CPNEK;>04}UKp|Q!P!C^Fpy5kFhS=Q6&lE#yP@oByg{7sp^ZCK%n8<hFp0UJ$6ncPMQr%G3>BZ3j>|M)&a43*(Ybp23l=+ro8wq`hI*VoyILM8h0}fLtvy0O;2LeQr{}?oz`-6*5sm*mRdq5B1Glqn)Q)WJ(s*tc9X{bHmgOybv;rQ;4khkaYBf=r3imq9x7i$v*?>5*$!OAb0=EZU*XsptpTtq5q<g{we%d{7aEM$hFm6y?*X4IX(|7nE=t@UqmGi3(U+UNV(Xurb%6Lh23mV*16<q*Z`>@zSQBYbDOcL>NNUZ=Sij@m%-$@M={y%|^beKCV|au8a&4(40aINB$r;0hpRfA5Tjv*EC2i;(Y>{wQIdU0R<+{I6U&B-L9TIkA~+yE-v_W1|6%ccoZ7>tDPgEZ2=$O4&JX5D_kGB+2Op>i<FZ#$ZspOzVzx`Eg-LGC_6;{g@H_;P(;r!S(6xRU1=8vpiBNw@J+Mv|S<9)+Ekc&u=9!uJOTQLY)^-pt6eWNY=jRHvM`!l3RHtHYCeN2kCGYxTn8Nu6VS*5M!|#1^>2sc)9Wf;k4lDt$=WK-O(SY9W1*t$VT_#-Z7!uZ}Ru`Hmn$M|IpPPf`!H}yj4@Tpn26j$jl8$<r#n>1<M5~YJw+18o6(wu29^{y#Kgg<;_6(nu|Ax)!))xdW`9{XQ=}6@qY}*D-?Wjpi69C58%DCUS>~{=y_R^_;HPQWOp0a*&Jc-OC1UJpy|cO0u}D02)Iv_*<BLo0kZ(9%Py<W0j;8Eu#UvUYOT{1HR>)&X_phR%g-`lnKdL0D)%0xNFCH)rLyXvNE<F>DaZ{5*->LmVMfTG%+j$fAY4{0(99}QeVaxxlU-W!ZW)8Lu;&{2CYHPR${Gdvuq;8(v@`1Qx-i#A9&}tTG3f<u$lsA1|6duuz_+t_0HWMXpv^QE?ui|ddV<7Wkd#Eh@i48$ox0}xBHLW)AbD3>kCH9mr+-L{gO|Da{~@(!AXS~j>{J2hOd`0R*HTcFPFD3AfM*D<xE(_emL4~+;8t!OM@9|gNI)a}7Lqd3L{9A?!xFZcWUR?HXJAG*Ha9;-T<+$eXXR5F@H9(3^kh1~xgoDz#O_p}xvHLL%^5fv(wthz>g!6rKI$C;Cq_6&!LcOb&!43i8$7Vk=riWNBp@VgE9XTG?phIaKwC}_!hep{BQC&kUnpaO23O+Ces3D(-cd}uFzqk;=@rU6`_fevM?~;>ef)nyV_M7mYqn@OpG<iJRkQbv<9DIb+<u3V2kEhqo^xX$!oXkIx9<Cme5);nQG2Qd?rGBNLwwqv)V`NTCN<@Y($uJ*1%AMrNw*-=wNy0q=|Ip_l=D;ngnZEh`p^-oW49%zYTZKR*{U6NH<=bhfSe*4`bq8YNf*5prF4>L#m*Wy0Au!2<n{4=gTBCC35HHe05N*%L77Z=ThtC9a`^&)^Q1?Aj{4`_2AcaK!^E!e4{~uM9H6=lfZZn*IC(W#UhaLy_7Sa}V;YQ-6Hg7VE9b6KT~N}=3QTd+hrJDeMRuf0>bTbF`RJlmo(4_0T!F%_HHbw0R8FycsEykI8sx{~LwMJ_bHT23&reDQ;4IJhw|b%dk4sJ($~xtzTJVN^c~)i@^0W_}%53(D6gyl1vKFhjO7+p&VVrFEL|uA8b$c(BK5}@!?&FyL>kOIf6CRHzxPLd~X>XO0nq5ny<Ny7Tg+|upN<x0ey?(icRb`$7Odf))Sl=WAuq6ZB$%+E(j0)e!w{&2YV{yCW`4<tk3AU6_obw3AVC=mE=XIL!=bfZN39@rhK`VI@cRqL;rho!ZbE_DRD`z^_big__)?pIx6c2eyb1mK$<LLMkQ*oU%88_i%(ihHrxzSc)4|S%8Jgq!qu{J2pwX;+nXi^Bn|2@~0rBk#DOfk~T$2)Ufc6{Foex?^G;fh94!KAV%GV?b8i6`D##W)yLY)yiBmF0(>R}D|%Uj3CKpx@9xdP3ew@AXYzrd4^m#+z)>7qJ_aQZ*B3Oe`917C%dd$sf`3n&=cIu*<;LSt()8xm0Vo5Dq2pcI1gy^jvI%t{>R3@@D$k=dO_d5ogBQZm#wjY8>p0nHdxX%p1Qk+%xi(?8J85w1Tm0cN3X)?Ip2rnp<5Uax@r+j>FIclSR|^jTIDYT73|f0d+;zK)SrHG|GJ`Tyx!4NH9_X-F`fts^XTnlV*!560xx8NmJA!>F&G;8d8sGmot4^hm-cbYJh`Y(nL<K;SJK!6rqVZ7Urjwa4!CV^=Ie3#x*E=Gcd;Gb{;G1fY?s#P7(08NP*2<4;5&&0%Z;6NMxIF?J^UNh}YLBaJp5>ov<Yv-RwYbULP#bU~A$h5VaD<z6dowbpGJrJ{}Dl%(>_QJ~kPH4JJoBS_M35z@V2$3qf!D@)$tX5-%pJP+311I@)gqu&f<>jYljuqz*8hYW}K#IHghKS&^WGe=a@^+Z{9Io(%LbZ#v856sL!=FN}pHSZ6EPIP>}*MGP=+^q0ul*&x;n`tLnVj_Qsd_#MvRTUAU{=LR8ifa5rT|L4?WNs36LfURaunZ*SQo1<bldZ24+05~<M9m<SNV2xag*?}vI=e?;DrkKrRnL3sG+<2MY@m83t+$SG)b(z|mc`2*zuS4C%B!mZ^M1<2jy>c$LSqjPuOm@4eS=BfYg5Tmq<6F>jAlZNbioz0vw+HW>pCA+qNijC*<gQ8lyrvRR;;!y}msV_{Q#3eY^(B*}WA>|?yk^_cvJ##qid9o`-@m0n_IuE3eX<#aKmtP1*h0V>830;yOQ)tEt~BZw*wuv@8I^qy$1k5&Cw`kIBEF0a$b;i|@mccXH)XUGo)H(AM^R-|w7~U16ISs$m{p*CCvEYT#A8h9MP3!<!s8Eok~@FzYXL4Fp81b1^qSszutF%|HG>z*gFoxkJg$cuef9yc&V;Ci+gcSJd0a`9NWi$;p5kqnA1bXHF{(XMgV2$-z@i(~;C?t<fX!zDOuksI4$$?!zA)F9rczu<Y|NmirvP`CNmj*JD2`>6-Q;F%wbC<yk6dG!2~90Nr&T5Tgw7sfPN#8gO?b6H%<gDELZPUXn)@FD$l)YeT|}q&dlgJivyz{lrQumYC`&2~PXnh<{2_R!CS00NzF8~(LW4J<@4IrZbW#x)H3J=drwJi3=kzS+rEH^SbRV1tP#%)qj&`!CK{T6u(u;wNEnFUWLDUs#2oo8E@+47DP8Qf?FY2Q|5vDP9|7Kk-@KKaTAq~%M;^BPLVbbksu!kx>H<Mez&>$0{nwWCkSYXKnY~ZSOk?|<3qlWQ!Su%2Vo48c%m#n=BD^FazL7_$0fXUV!&K5VdLwm$MdfK|g_F37!f!42M7jCvX{CL{G1U-TVS}6-`r6fc<VR|YDu0?9DY^O&UjW|PzPpYWxS*FpseJ>tmYXe_oPNEv%tZAM|@S=)X7-$Un91OOx`h!K)>#%t*ZWVENu!%f4qn`>d_h$JQR=`*>InC58AU9Gq4?;<!5Zyi_68uQB@dL)4HyNXghyz9wk2i2mD%R6>Vpx!*THUr7-35j6xAw`GQ&XQrCny7CGzUV|xRNf+Qzncooxz#fR|9xu4zeM}=3tbzt6urt40$?&91zH@G7SL6OYtjnr;YgrBWs~)?(Oh7265)`FC*&Q0!IAKC<YE;>;bbW>u2{45{#n@Qy1{a)RpBrZ>fJjZ<obqy+NTm)|dN;m#_0&1d}U=Krg(=&dQ9Y$eJv7#jiR^KcInxbC?-z*2cN0NBiVGcN3k|tS=P_ZOB*zX!J9*H@t;Fd<yLA$jL2E0a3}b4w|b_y0m*%+1nFxf}^9o^Ct3jfU~7pUa-#`h8N;)GJK0m#5;6ZG^$~v?o`f<7Rz;w?ga4#KcF2-tP5*-A^(0H5Qz-T{LwY>^Tk#itbTF=K;fB}3b5I2B=fhRjK0Z;P}`cZ?zOLrAH0rkt1NtuP#h1=%CMTeD0h?-Bk>Kt*5WkC+ZmbKOb;yqXwZXT7-(&nyFjs5IkgsF;UthEve8wnS7Y`?O@6T<HeP1XiAtv@>#Uf)&#tg`7p!L?u(U{IO*gJs@0{yRe}wLwv~KmZ{fB3==kjMDc$(G~mv*;1i&#nQqG5j>$U>oBEYVg`u9ggq!yg3Q4*Pt^EyTMj+GjoahswtO>+nrw4VThTbeHG4a;(*O)BXNI;z3Oi!I{*N@HLn;5akU?id_c92_Km<>sL(1wb{H?VVp?WBr#wNZ1fmUlHhr~7#)~iLlUm<NRF4vMbRCzK0))^>%WE^4P_&rATo-V*6hX^9+ZJK$yqK}RepRR(EF&Dw}yN22yo4GTIrV(AAIQ|L=oO$r47Q$F2>}Wiz0K)CwY*+FoNR8NyWesd%*g7tzK!Wh{Jnco8t-LxM1M;z6Ut3r=KM?AaS+ms5&@ksYsVRa16x2wv7{@0c}RzB0Px$f%f2U_%;jH=}=GVZSi2*Ou8P}PfJ`}vFtOo+56gG+w3g*kNfV^@Ho=!C1VXga1e|AAOCnM*scl7Bu^#-6Vw6!ai1qAq+{2<VE<#zR|VwXv$*1xAs}O{e=bel)bn+e;2$nEST-4&<?fViMtAHB*k$b&5<$T&=DkWVz{i%AHDXUAg~R^_3ebwp{3RK-EilUf3j;9(sUo7t#c@alFA$*xfS_MvU3Y7&fVJKFX*BrK0_c!C`2yk*p33p_Wwiub$o)T5B^soTO&Ui>2sNh_&xsc2$>X34q$1csO44(4Y7&mP_m`TIb_blSOAPy0eERo?tS+SJjBCQ%z3(phFFV&2liZKL<h(>^SQQ$p_)MiwpC!)}%Tq$n?n;-i@7V7jxj#suiKzy!l_<bDJ9!N1BbdMzs65Lwv#oV!Zo+{}c(w#eLGMhBYsG<p1bw~?D+B`ftj*9y8!vyCsdW=tG>1FO-))#f^>@2keJqOFkv*5n_n|p8ognB6raS<U87=Kq&GqHD+yD41(3CDyZC|64*s>7pKyR0Z{oFFKG0RPIZg{EF?q%-rk`*9f6bV3MPJ@IzO8=Z)gW;Ig#2#O!p_?uMSi2aT^?9mGu|-Yu2H4QHY83MNS;IBy>9nqnbYkGzHL96YZYf!OQT$Fn<eVJwMFD>ABAxtpEiLQd-Z(v5i*tlR#bmMX=+F>Z`hOpD1X_;_QF21H_RA38KSJnX5b~cG;(0Aq_7%(?_ZLptP26qg2_VBYjYY9g<K95I*@}WI%zr+BWPL6Pi*}a0G^}dGH#9WagABloTY5w7RvFfbeKaic7nfvSYMSZ8!kya>hsLF2Uhgaq63~$Oj0Bxck!AU}kS!PLdz5nPb9`Vx5&0RW*<eW?hrMZ}KY#)W*;w=N0h+=CX(q()lS#z$UZ5!f5Pg};(bBLDT5`TWtq@YjP+a4`m!0%HSOliTw4iklbhk_AZ%JRBs29s@`5k~;dP3+xAM*i>WqYy|ftWS2KM9QuCo)p~Nzxyq7C%PDi>f~;L72D~Z4~684(NoboZ=W*??lBRvxN<v$5Fifzku}e%qA1tnr|sURgN;gvXo0k*t;M|SqiYWP|_)<>;YfdhSrsIV0&pHuj-QuJ|OMUJq4RM(Xs>d1ocL^(7`=ftqVrto2)A%O}U#kNP&)URsG{)j}0_66L-FLY9|e?kvSfuqvIwGo8TVE1;HfE!YP7dTZ|e+3c1XdXCtlfJs=cii_Rnnz<v=~H7#3=nRd3CMijo{6OkJ*%ucX@cegww>z9rQLx6f4t@T)DP#FTWaqL+bqO(;<p>qS;C*cY)1zuVQk9}}s`+W2WB0x9c+6X+QR3;Kk5i0ssHPR(N#1nqVpUPiuG0UZ6s}4BZ#-+~F{RVrRMKLcTU^QX`i0skg7>KiEGp7Qi<35=*SO1U2pIJI~HGe^S%Z}rc$l*TTj;$#|d>gECAhru&Gcgl;8RY7$WBPmx^6rD4VHB6Rn)MyK#wB0W74A(6+@xf$Nr>mj;Fc^E#}XiSf`T#={8)*Ge$}?IiQKV_E9kta)I&L1Rt{fS(e?2AGsB=xn}eg50R|OG)Jg@^=ZoSdYMgu?AJQMFA1d;~alyhqJRcmgNm6H{$;a5;$}=!;Q-tEP9i?uua3}+{XON@J1R;h#fnvU)^Wk@nfu2FfG1XablCvX?K#XLh-%<3=*B~sNxO~5uHP-#2nx3iC<!nWY#ogKaynv-R`9pP46Dt`|?s5h#4wPV3hY)<_PVo~tNq#bt5}V*H{s19mI*%Z}b`2W1>u|VM4Wc>&2~!NN=Z6HV?a46MGQWg8*NC<tdhxo@%4Iq6da<rnPDt-g8Sri_?Tvr->UWcU882ZN_R&VrfcB7tz&M{rs{&a;K>NrM5~3=6rNY?MO!}Io9t4u_7Rsq=Iu;u4I>G;sZ(g{`DtKYxus&sYO^~tKJ+wUJFEU-U0b57~%|TUhwWIY@hYA`Xy_hgYaqJ6wNY1>bmvMaDZB1TnNaq8|H|7kmmb?xzUD+1mYqib9Eo-Umhie1vEE`E4Kh}sJ{q07cvbYWv(nbeZBy&zf0Umo&z#7mP4iE_xIcGb&e3PZ}%r12vBqTI{nxUS#a092Q4XPa0xp+7RW?tY4Cg+6d_k8B}1ge)nN%193ZI|F+Rv9$PdVGCuXKdK56=tSr^WG<FBpngOr+tu?=qiD#)8i${(a~G%4hwU<S||9drz?c;Lm#2*O^w^SS_R{U2HjfwX}-2nLK7{;?fn%cw$BmMvbK%y<}TFi-H=2#LE=L>NJATr7+HCzC0vm`%XmL4W~hdlP_3o~W*x$DM()VQ2zo&m2Z6qN4enqvhC{_HvrUz#$OVj2IaNC-76qv$d`VcN#ROXIE&lHB%sD{xOw|;#VZy}X_<6-36+atoT?<(FJbK3%pGx*5yxNZ6?EO(_G<t*f2#V4Z+hXE-x{qFY>&!IuvoTTnnJNRE%+c%c&tQjj8!uCfbFm1qc#+aH-LckFwceHs$35OUJ)Lj>P;WvVz2-<p<?dt6hkgR9pUI;d3fRHfy8N|=9iLrF>01e=rwo6KgCI2o!F@Go@EqfK24^cJ<K+^}fZ6$%O4^HEKvtpLGGqhpNI(~opiBqobBZ#SkJ?;Vo}y{1tVH)cccU@D)B6(?a5h0>St!GgZK4AwsG)+b5^Nah-VbLvjT(&>6EIUsN;>(1nqD_U+j2%%(-v%pOz<Q&=Ro;kzE)4x<EMnJO?@`bBoVPwziDhsx-~T#Fqxd4Wl>9i2<vD9m+y4W8=$ho&SA1DlAOlKrc7fE$r}(UG<j$l@m{*;n(o^rTJ`Wn>Uksg3!si3yj2)asS&D`W&zJd_t$zZxqFi4<e(X^7U~(-Xyg6?r&6x$50s8G&Wn<{MBWJT9diECX_R}Eq8^TP<UjKCmwo_jLi3x&i<#KtXo$YddPYTcP=GzhLkLG>o&GTd8!;oe{cbtX=`%(>o(yphy$41fmjN5+-GLa@Gv;mrv4@PYa3luYkf@?||8L=u8_-tB)e=UUDNWMEWqMcX)(U|Lhu4y}*UG@s*ULaREOc|<=ogi0Zi{*k8273VM?!DeZZQ323n^cBW4w)#jZRu>xv@)|U~(>Sg*LiDt(#8x&oTQ<LsnBA^i)(KnTi~-B3{BC7*|+oxg$&<5k-+L4R1O&`_dw=#E|!u)obtF0U|XeQ>9)|N*Q4WC_k===ZZGys>H)vaJ)_cKtmYkJ;b0R(^NYyUG`is5bqFlEdh5Q^hHCpT43c9{BLiic@1w?kY={M3QSPTsL{_Kyr=e(k($T_UB{Ybv?7KXuo=ZE?WV21?;+%e4Kn>(1HjLd@xk*VFX45MJBm`IAV!N|_;qaDs2WYK1)f%i<P5ki`DWskUHa3WrKJ!6b4=Oh*dCJSbJV&o8t}WPB%$G$^j1vGf6ooEgs&BTNYy{6F!jIBbdegekl*$R^3rC??b8*;f`qj1r=4Ug(B>k%3UHD;8S_}T3RMS(P6JqF&Hbd1zb1O5Soy*g2q-p+nRBSlXa?}cPJ;Dq*xfIuOm}E4n-2NOV*D)*R)hgyHbW7b-A6|T$v&V!)&RxHxfZrn8gtyh#eT9YglqS;IJEs`N#L){d+^Ec%D3135YCA`+Cr9UM6gmjoSn&v!Z+)n81C_En#;lIvfn5?<WF_|$tLdLE`8wbP%wzTzK$S+ni!C8W$eebTBljL@~%joWGl9)`1gPSMvnY4FT}1SJaB=-mF-j}a+Zb<49iF2ad<q_b(DWp8b&CxQWlCp#swD#3!V+80V_R>(R3^rnP5TQUhM=TpLV(AWLZf8K!Xom3GxPN)Y#6yz(e8A9WzSlx9bNY92$jZLG13vgURls)7#+)X}rV{pW<NU&t8Z~l^5>R<k%CbhTfbWRc?Mk)YpK~N^6)EX%&EAOBQc|&=QhMp5z(cabq*Is*uspVk)qin>miul9TIY3)|{*o?gxO7fx<#Ex?F}!jm>(!=mkkpev-<>tuWrd$V+iyz6ZN0r6(<Nxdx{@P61nsf@P3KUW=(C&`-AT5#k(OH5KbV-bnsr_xyD9gd~bRD2!FP!zNHkfA!voy8Mjp5lo=vv~KO5;&p_ivjGE9fZ^l09^DH;qFQ<^N)aw7gdKOq@2M6psyUb`Osams>Ah(Io1KkCdu8dW@ikDWijUpR8e_bc=jJImLen}da;dua<~f1MjofpRsSn3MHbw;^mD8mD*&+;-}+EFndFO}6}>n#G)vja8<Fo$I*+GNN8uI*H2y*&Gn=pJ6g#?pO)Gf!_ORDOOyC*e&e9GqIWCkYRfy^YI3!$U8d#>x;oKp`5M{waj!m>;bT&?{T8tR9^q`Y>>Xw}(J!qnX!pm)F_~rl2svSWZSa4&uN<32PR0y`x;PmiByJbf_o0Eb$EP*%hqeTJmklBfw3@)@B3PWL59{VxV+<@UEaf?wy1H=4<ki;-{*=92awt~qyx0O+}2Wau0G!Q+`bdZ*!QOv15*MUU;9(vki7edUVZ@&3Qsd}#bzbSXG{YWO9biG=#Dp=iF;ao2uhRtO;dE7S%?RHmJnTXH%vq1E41iD>8K1R??il_|$@X^(9G%<u?2ySr7MnYp?->@(KTS<FB{~N?BN@gSw&-RV+Z)5!1wg~RJgYWL%v{O<`l86YOTB;f3>R0N`wga*QAp}4D=X2~iDYJCxEUCw$k<z^*gbx0TOreCaBeR75|8&NWJL#nGz1Z^k{oB_cS^BfDoKU{|&nVmZX-lU5JYQGngxj=fyZPvwuw8V2+~3<TrJUPRJ`UN3a?1DmMJRo0I3d;Nzq@}i`s<8z-0nfcI($RX!vrCJ9%ujS=N_a!UDvK3k;DXj4xPUF{^+BTj1tCw&-u-k)nl=0-C9W-Q9(c)X(MeTZ6gk(foN=euA1Szwmw25dJ$2QFrIMQX040*YKY0XRzE;GpwDw0<z%{EUXaD7!^9Q#w(H6?>$5?zvAYZe<nsZ6s8)FzWT*;4Sv5*HpIegV&Sj6jytRh#5B8eW8k9^VjQNApO(ZbM+c79Zfk2=P)jU3_e@iu*uTEWcwY!#Vs(PlIpzG<KH}~mN)sw7RgOw!{t+uV~=%B>y+N;`VpZB^{+vIW17^|h)#H@Wxv65atCe;MwQF$g)>J^DU_9U~Jn8~P&D+7Ue8AjcWei92lC$WtB8I1v}9T8V-h<OA70)*9R{u@0Dg;Wr0RS?XS->bG0on$R$50>@KayuCrup_=D9oE`)lam(RL}JV(+>jX6q`H)*x1H76trg8@Eyd@%rhJD$`&FatN>sErHW=hyr{?6>5&tgnRkhw0=8Vw$<WVI+ACh~3A`Z&498(42YWttqso0WCMw8JdYMOYaV;!nxl|{9zMcne+kOd3<M{Kjj;$z7Ygl?NfwWuH4{lSu$D~PMdqgjn=mHJel7_aM^({(wOnJSi*RH?1l*xL58OSxQlLzif+h+V~-ea_qUrcN3&sYEo4g=2#0kYswf_GWqGs09hxPzOjALZO5*st%R~s@79Q>7+!Fs=G;vK513_i3LTIX_*d*YA$J?Psb(Xa;YIMp-XhRT$oFek5Fb8lxeMU5+SX*s|Kfiy>be*xer9tG8`ev1GTc+$QhNU%4A&cmFZN*9*desL`c)is!^?jtC?m2!k}~MLjrE0Ul317Yumv^Zli)K1KA3)tbsrqQuTa%aF#jamO}GuUDg<_S<0}vDF&C&<-#};S!t4LOS)~U2A`|8b=bhMYlee0-)Q4P)Y|K3v!7ey6ULLt#@tUr;{+s0x}B47u%7nxiTk^1!m9b$zmt;YktN>MuKRROb%T&jVr3F0loJ~9YZe~2{XV+(O2Qto+F0^q$<!)ol09QbeheoLW4noGY)0p@(kp3-j`}zyuw~U+gUjs#&zrSK?1u7H6`0)#;BMcI@Tv5c-|^wb=kGr@6T6e&e<l4y4#3hSu$B>d`)_MMjo|-@t|qh_+RuIvAbh?5U40mwEhM3D!`J^Vmr}W2Eqs5=v2Lh{B#1CX7orYP6mf`bzy0V7y+gB+q9WB~giCk6eAmogONLq5tr?{G*tBMt%`OI$Az?5X))+HpVKHn3H=%+C92+#pKAx?hYOrtt!o)-Q@IeJd#l!>ziTyzF<a`}#LIoZOt0pm~{#wF3y(b#?V9$1vyN#_)iy?c8lSD}{_c{1nB@nuaq-|sKqjU$UyMJ^O^%~Z99wD8}a17YhixL&F;f{)NMhYUa2`Qpg8&X7BBpW^1a2O0O>SO~-b)&LKt08KL5Vex1%4m~6JtwEDA!-H26cQ1-Qc|a4LI*=$)Y=nIl*ygMq{*r#DB1VqOKI<F3xznYm12EhK&I(BwyUH>VZ^R5VDpKpQ_J91T~ZpS+SI8UyQy&4)C_M|`|>onivqH97bb&JiIJAy+Ry2>Grj2@WkvPlf!h$(>%)DBTwKVIk&(eHQ%BHcSYl+`!=uBV9pAO5Z>QVu@CSeP#s{f0=o-+c=cxZ6Srq5v=V<HEE?6OT(|goW|Im?*8nLMq|4S3+7+iqpNNT5g*wA9Q)FwOhh_XVV=uf_VDII<Dv1}TdKKInUUu;O-lrXyZocH4h9i9BXJwo~J0sX0S95sy3?uIyGP4t|-Su)RO2;XUxFSq~Yq_cbaQb;Ag|Fq!$bf=6@#@J0MEL0GZ(4Ru+JvUO>F*1Z4rT;z&BR~I>5*R2PWMsGt4>-dfAsCNg1*NOe$5A2{=OT=YO;;a2VD@JfasMJsJ<fK2Nh8w?U#+tM!bUWNLY7h`oo$s4gNu#}4l*)!F;o~Xp+G@1VPeB!p;{}5O061}3K2j+Jh&>L2Ou?~MO<txm9j{>*1e<#*{S&wvz!>t)j*)&0d*3ZV$gsAMw`-UF1ng<ZabCKV+46_q8g+3^GoIV^L`Lc4*9F@r-N|c>p9<6-Vxl(&#+UW{HE+Q<mdR&(h<II=siX~!qCH4{e%#{N1eNV6+;PioNgnL$XnQi3lGK_<Fhlr$Q`-fo+0`4d8`egdq2JXop-1q+$ZOZvLXH0vi&)na{D=LhR?(4m{cxwI-ldh7df_n^yu%D`{9g{_It58PU+og>b(CZ&+W(0k0Z+%C8X2;BYf}gXmN+{^5HghhcS@n@?-fSp=R$3+P$lgJA#c~mv^D06G0SVLljkHkl-*8SrBQMn6>H58}1qfG-Bl80h9OEK%h;;HW!)*HubSem`)8&3Jse`hKc5mz@$+oD87PDiHhb4e+hpTK3}?tXR0s(YZhAa;c>@mpv6|13`T=a*62EmHubg0qatNo1m|JtUjLV=t$r+qgTVy|Mp5VZs_0bfunhk{YCL5m@pKr?0Uacw2hjuA0|pQQC!m0hY{2`1l0f8RHDGQy8+`QWnx$3?hD|-Y)0tCbA&giJY#`DA@SZ_yJf~K*SV<98g9gm4K`{i>kB045h}wotUvxxgd~RcMW-W0WtYv5wk6o*2OyG(O6fjJD2td=Iqv6Nk7!)d~P(g)=h>c{J077l5YDgZ8gyw=-rxNwaNIoCRlksHgq{By|HaIpSJ}XH`54}Oy@3ExK{_{l*-#fFnwvWD*UO{@)C~XgJL$9O?C_jA?XuETZPibsT&W_cyG;v_*(&MDfwBjbAl;Hf>vbL<nCu29qj1eG`y6zmca)8vzSVxLPd6iRb0+D88aIw3uXE%<v5%C{o)R>P&p-r?%0SwSKwEMv_v48+Hj$ql#2THV;hN^-`g(K5}*^Y{aXgf425kwV_1w|kPA6EuKuz_<~IGUx$_3?nL$QKNVrE$436DCZspu+i3`KV+p3?G`~0?bwEkl<on;9M0bprC_<X4w^NtWU?H-mlqs3L<<sNQeMJhldA;!-KIb&F2H7;iG{7mWoCK3mYsM%v+ZWL(ynh$k1qTXuJ+i1lO6fqr!n4AB_&B8w_|Xo{Pd~xBmnWlfh7c?_mRm2bY8ex-5@&fOt69rjn^F%mjrF=3;RwOvrFP8t=o$RdKO+V6KgY2^G?<D^mf(1qcyEg@+0UC_Zk=mJTL^^6B7!tjh(L4v@`7>9DR##e$XLWGoA2>Vdgj8ycJshlN6AW4R#8Yl9)=uskXk%m>G^vFNA(VKO{06bPV=YnK(}SRC*I%6rc(6%gl&%4HLYTm%9Stb-0P1x3_4OhgnEQpD~(A{NqNRvbI`G0^>*odN%LS&IBsjPAhI{cr%nbC*NDBj7%_UtH$K7{+7#zLEd9@wM#vBD^1v-3`LY(L2SdW)`A^WIhyklne$nW?vP5`{2$4$SI$Df6Ld){8qyCrm^3~Z}%7JtSHCc|M*X0q3A}cJ8IgUr|hNCH{vTN1?ERQ#<<g2lXyM9(q@E(u1lwskB357CzfqWJxiVDJ5@haG+Jb`W4{-ta~T?p=<}r+>t|~&5Lti$@40-R?fu|`^WQ=VCxbCYxm(e)ow|RA1Z2a=1m+p#^LK4D)O#=T{nUK&<p6oI`x^pp(x%Pda6+e|r~v^NCNklJZ$5WP8FtU@h25&I)J5fFa3T1yIBWzGAst1nfk1UaW4DWLGhvgep;oQZ?1rPcIMQ`J#-in2kB&@x3-`Gvt2i~@e->EC&1@vtW<u0Wwm~PiNgHXA)=~t-;8w#Dl3~$&I3}1TIADz*LJEaZDBa!+(&s)t`1;$E)crq}aaWGWgT8+~cYedLNF?HRc1_LHiPXA=s38`!a(d^IC$@W%`gs?<r3zvbpDcQ_)<o@#(5Kkc`g0Nxs5LdCn|xYVAdloEu8Q3NgvQ;Qw9r)#<_)9evkTLti&|UU-u=M%tEl~owK!XX&Dtcj7NKHlbX`fiwQBF(c94>Bs>-Xjj>Cx_C9V1}xTq{ZpY=GNoJ(gbcBi)OoL~0)q@VfN<ZC;bWkS$JcQCr2yzSb}wjXJ?2=~p6(xWvSg7fi{ayB!Ra$$V$IIL~UaH8oBXHz7D%sw?9Z2x79^Z`@w1k0+j9wfIrbh2M}YuLRXK<Kc+<#3i$fwp?M;DQLViEIP$p-Hjbqpe2M9B#~56qNcX+t@|asU5Y>%I<U;^bXs)TdPE|kFJypV<yzvLa6a4<>RnTQp$%bvJHbo!J^7A)VhmdFEowA2`!7%W>r=fdTY{TQ+YKumP>f(?VMC<+rz1~Z%t~I1#6H}a|1;!Z4W7Tjas)3Ft)|SkK>z~v{^bYi$tv?j)l)LiCT~eN7`CRCaPLMc><%{Xk1gRmUK-JByG^ZSQOY@)v9{x#Ir2p!uT4TGz$+u3`eRAWw%L1B6;@8ELA7V*(!-rnkZ|n>NyT45^;{Bi9T_4;wTP><66c^lT=N<N+jL~C(Ac-ZTF<9Syc^7(nyj`tn^0(xt>ZClco(3)ncKvp;_#tLx{vHF<lsr%}7&~3E52hP$E_pS_Ub1m0=t+s$HoKF}L|uk~Y%RkS5|1t4It|zDOP#8Lmm97?h|>I*RKgbp-6#8dG)EWldwZHVbPUci9fs7IR@R&u=<k%jc&s@|@ILexwva`aXX)T@N$L=-m!qob$n^G&Xzeo`@Xbzl8I~!qGr}k0>T0ln<KXeLsnRKVQR%=cj-X#s}dgo_->5D=Q^@-0s>+<626(aGUBjd)3g@ta`a{?&G?U*vlBDblG%zhg23a00$hv>hvFlKV8c?HAryC5dFsari>4x<iNhC(WSr1GCG&t?@^D@8Fy@#Fgku-HEhoJ8?A$mIFGOmg|HTS%`V%Y{&UyC7H-q$JhCCE6xjGR69E7K0Fyuf7#=1Q3FPr;IGkotnCS=PL5PzJ5JmK0DI!lH9mGP8Fra|U02Cky5CC@UxtUR{K$gtFA}A-syz^ufPTOS4-S4%y@8I#Q7K`?4Hhb>K4w`&hp=IO)9hmU`b;+{tCA_4(<B9RTf)FRQ{1nmvN0@H{1A=94H8A~HP?2{%N(_nPoXs`H;>JPggRSf-4G7mesFY$piqUtIm~242uGBKFTH@0Aa!Y(elk;A&U@VBpV8mAAG<yX|5E_&yjgkT@s%51qr(+!Kv@t!cDFN9m(NQCEt$ma^b^#bwLDD_Shx5s7cGTmve=xKwXSN>Hx6Q+_61PnVS1^AVPq_c5=ShH8ye1*!y08MsUKlz>2WN71tC^*p#q5{3zbjYf@h^JV;os!VPUH$RK_rrvCURC9>oG*<*Ry^yK?@d$Hbf*oGxijxnihUddcdd?3Pc;hzO%<@A$)AOXo>P}c$T3-vmTy8V8QO<AxTFZE0lwHERurylW=47qwDQLOc_RQn%+|oloi1ffi>0JBpf0}2pNdS&*!yN*<}^j`rAccr_r~7&vOWbR(*xr{V8Qc_fj0VsET?3Rc6;d4+?}?>A=Zt?OZEpbgoTTZ_u`u@()eo@gwjW3^vGhiQB7cNw4j;UZ21OqhbBRvB?;40Mz}q+#m^k>Y*n!o9hFSf*6xrO$(K_tL>oALY7l`HUj#Bw10)9D_yRyQDfvJcE|a4bfX<209q^+`1}ydze)oK!I-E!h$1YO2(CTUVb5kYM5f&@u8o=80i}#>>T^(0l>6v?Ns{5-++o!aVpKND(8~SB<-<+MZTcg^+|VB&%<Ym-Yc!~2x2m@d`~A*|jjdfz38pmUF?VhtbHiR|R&j)|RNvfnJIMW)k<B2ke7b}{kFhI?|LZrB&V3HpIL>;K;PnW|+r-=}Bcf4E{LdR#1p|(>KM#w1+C>&dV>}-%8wHf7qwaWi{gknmr<}fDokCO>vfG2)pw`l%0jIWn&hq8+>1};WEcfw06RbyS+!E4(i@kPm%!QTi?`hlhbbGBO!plB`ncxfL#7#*@otWCSrT5u!FXg?EYirLYu+VqaE;{m^><}orsObXio|M<KVTKXgeLA1<L<^b#;ry4-??(nbs^%F~T5-{dl$@?eP2D~>05P?30u<Kj$0NfELUUXnU0#QUz0Po~0Z}Zo{a$OFAk$=nroav}Y9>0f59DML&MH_?$&-XAFNI-OtcK>%W;no0zAb};v%+m1pK<($c6qm{E+P_90M_nl&o)knud$Jn_Xn=-%r2mPf|_ta8`G?MXlY5cF0`N&n`62Qw4Eq1qie&i0FRp_Io4xTZE7+3!S6rw1fEo6%)Fuwie$$;4r1q#tk_-@w*|p2-eN^zqhLC)W95#-!@Nded{%9VZ(X&8V^<8oyvv~bzb(u+{b=}o$w&XD=aPIrg<hztFYI<nV>6*kMM0ha_nf4h_)3c-^sd(4p<xRyG1<;S%_xg07d8#*EvA6+_j?CDCSCM|2)2e`ih(czfEPHo??<17>4IEZWabo_;6U(cxcsIo;N?)K&I<7l-O<bioeJ>(Q%t9T`AapC-<PeNny8W?_=D0=L^kBLcA`#)glwCcCeTn2w5;^812a7X<tcT*1uV3JvSY}wg{3-Ev7SZ1H?=EqC1^Ha)k*dk$1NrG3`FfHAnp=r7Ic9%66spKqf3y}@xdoFpOWUf17Tz(owEc9-;KWNVO^yrXK8t_l(AaYklDUH*_i^JISU`0%~{sC36CiaNiIs$<>&ENQ!66+JaMK^%&Z}_LY|0{wmD!2fHnj9NVecs#}jwP1JDOW{N85f)>#_8JW5Z87RO25lF(XV-#67c7ZVO>|7)SR#n)PcU^B-yH+C*b^zz^fNm+)k_>TH;goErwGZKk^`(xLOpi!vEi)eBdwi^|<tB*G-!lshc8x?JkZ&aGFoUv<O&REV79L1BV$kn?a$?!TOW3Y=_ek<ZedFJqpx0<ra6*;PFlcQb(+c}_XYhXRwL$|!~QQD{S(P?@R6g%{{G;LYfY!1+x5Jy{HXWj^hU;&ZqXjg?cP~;-^eT6Ka$R@Zhxv+t@&{t!9x>2SbD-bEhjaAa0!=(XRd-{-qV~?{-Q|lXPv!a_KA3exwK^i>+9IvS79*>pM#Qlla)qPHkeoEu$x3Mqsa0z>-yw7iZ{1E@~2UfTc(Js0hv`r@cR3sPqm}>4(>d*$x<DlRtxC4E~c?b4Ku?louQFKD$goL-i)eguH`$8IVseblWc<ehST)%6{U5P)1C`~49`w!O5CZ)mtdhsjV?5_o@Xr`UDj{+71##F+Mx}@rlsZeO$fX1D18MH>SfiOgRC5g9JH0LE0AVPlbosAaFZTfm)<;s8&r^K;#50tdgscjGCy}W9ot!>5MiH{VGI`5_`2n0vupbyUx^8<;;YY<PnPa%MoKV{#=d=VcEM0hLiDG7dNsY{8+<=tii0QJNK714zn2Eq4XM58YJeTo@cJcsQ7>*yVX(nFM4Hfi{&N3q<<3bw1fD*XB*rfGw_ZVOIN!?7aNkI1&J@r7LGnLE~p1jZp5!qO*Qrdscc4N7f=^4A8h?BNzl{z-*AXz)7^`*RS5h<m{U>+QbuE0X+8c0?dfD-*SkeX)gT>*fy(6BmK!1nCAkp~2@C-*?TM!(WJ*x4PygN<Lr8k9{$?pDsH_OI)I-#9r!WU|1kZEX0JK;eGGP?^9QnVrN34c^Yr2!oDt2`;g5r!3w3*m<X{HlCvipkt$uE%jyN!E$+ykC3}ihp|>(8S2&n;DT7t>V>;+)@;yxBM-3VQTt2U6v!E6h7NF53%(fXW?mdR&+S}ONu^e^aUF`6%rJ2(M>#<HDNkj&ZsrtG+^@Zjt754{53SFAv&D#VX!~HKka_6+=NCfLCorv?f*D@h<=H+8*3ty;pDG{i@g#QR$X%tuZ7u;gc)Aa2I+aNJ)t}77L-wAoNa%RIscY%Dit|-<`BbVLcGbPA*5)Hs*t~AT=&3n&9zCf2D?+-9_x#Y4uD9_ws^jIS&>kxKWr2X4Cs}#26HE0xG^g3+S0zvry*cIWk0WgXf!{kvAv(CgygrqWsCbjn}E2}lgh#;w9&oO>-1L%x14|-pM(7!gKA)+Sdg@#OXNrz;EhRDl(%I^8vL5eQahaE3s1>l3~*7sc$Mb~W|wU<6v9aivLnk*xA=wGwL{qWIuSF>;5w_o%P|MT!7pY3cO9t6$+w}6;fhJ%bKD8Eow+dFS5L2$%l%;HgV=dbmreY<TQ@qNOQWA0S3#v9Z2Oyw0Fs}!|H*Uin$27fak4A=NTxccG+w$*582o%_ABqm-y&E#Z4du}PHJcxgJ<Y{26-=`M3iAHwDVm)?>=2LNbcn7x{Oyjf$4AXk;<iwE$`-1_Ff4)m(&#an|!;S|u+XC>VI5M`$@2Pjsw&x=R0t7gHy%ONFJGb1H=+Di33`epMsmiRZd;Ue0!VPmi&sA$y5MQrYFp2-F*9znO(8_SomuSV3Wi4!X`pVOk#aCp|_E<L-n0p1^PM{;tr}}_k=N)0@;FA?~dw`*9A&TTEQ=Rs$!?u!TY;R~t7}pBQP|y1u<x;9G$89|K;cO`tm!lr6puvy2F(ZcIlUh`C)e|_B4%2^?nvh|F6|mM&gp#pTRw--B%x?4zatLJ|(5W!#*&sh_Euo5|R3%x>EDEG-Q^S^EYKERx$kXJnX3)5rC=ziYPh{}@oP$rGc_Z(_uAL5vnd<2p12sawZHLn$fTbykY^`?+8l-p&Ppv&syDz8_=UVN^GV)<ymD<(@#udF^XpTdjZy|9lJMA_GD@A60_z<zDyCNN;<!i}(`Cip%7}s#<TwLW_K_UcxT=Q1cG;&s=ag0qg7A+bfuWc%ndCimN6RQ!8b)sj{mxIs_b_7Hd>GNq{D->+Q%|viQ%)Pa}u0@8z0xLDOWPicPQ<`Jv!<0M98VlC-Q=Sqd7v}yf<;-(S-$f_(Zs4K+8Fau!rdA1_`Mt#@(5LSk5<l~SD(?9!@L`ZONF~L(l;b&*6g5(DowekS0Lb>F32{-~f<O3)+Se+rD4zpUyxsuV#gcNJ{ai!J8<(%_;A1gQY-C_rho!1UCl?S0akAzlBvMay{+$5)1^zWnM1de_dT}onh*!N}Op`M`4t)P*RlEfzcU1FH$0eVsLdSPFomqIlUUnzT0^TqDplC$Pk9i^TPRO?t42jMB*6GM!;hG>dOIXJG%2rSOPxEZgN<)pV#GfgdBbSML6ef%SLESgRJST@+<}cfUZLn!?gERu$m1qdP{ax{Am@Rasg#-D`cB4u>jmNIa4J5Gfl!+m0&~*%=Q?aHcON@6%FIqo$t8PMgy|-UuQh{SA1C*UI9TY~>{CG4ClrB5IaKM@sQ`Gz0-bB>%Zw<MqvM@H%gqaLSVGe602oS)g;ArnQ9zk`B^a{Iz7xW2mbnst`mD0J`)x05#R*M(=UT!(gNwE(>Io%JJXopY#nt%7FkI&{`LOAol2>>~%?GGq6FhI5cHVynejHR)Fg~y<bDkFrKaEq;5GAOaV&5Ngs^nk9~$KWat==DC~SVmUIa>EmB@a3@$t}__F42_fY4Ce2F;`I_5j2I_HO8z*M{`)`u`RBM&oV-(5ln_sWidT-yOlK`0-eQPNlOD$l!E~4%js|2jS4}QOQzO)8LMa8RA)K3oeEWmp2;1mWn-t@xXfw~?5asSJ9&Z1ltkha}r9KBZWV!2*bdptqR`uc;_j*<bvM;f{uhTxHds^vS2#QIKm)`PWBxkLTmF50o?pab+n+sE(*K<!sfJDDXqRQ15XF;B7bHdaa20BJ%kBeXYLMIb1bPU+B+q5NE0|3~;upN{&dvRt3$H;2>GA>7%)-bYP#G!67&~5gRRs7|JUDs4|`z>`D4-osLcKY9E{TS1-27QpK%}=;r=SBdR-Jz}*IbWAIcM=1P7QB3Uz#q5qr9iM`O3pn8P^?Gf3a)-HK&$B23!r1Zh$+fF@K@_9djP71-@cn;lw>SZ`$At&UX?I$&msI6O$e_Vw09qpah1cWI{M8lwi%Qavd8SdmhYM(*FzXd;RKRJlEq8_ohcKvT8kra&&T*oSm>S=q?fs=%ibqIv2mWT&2ZTl(TiaB#L~uA1!QmN@<On?AcbXF^-DUo4CLmKmIQJ-9&L`N2tV+;ML}U;%zIlK6+ZSW|AR2lC=cnU#;YGdf7UH+#!V^mNs>jkg=r8u20bW-lj{mY_2kglNEE3ZElT;wA|Dph-<;*_I*+p~yptf%k+Yn`qf(j~{J;Fu0_Enbexf<c#r@o#i4noyM4hj|jrofA(J@rw4KonGDoN#y63cyYKC7}UYm=S^r*RLM-BtsW6l=k7R200y(z+)*f-n8Jz~o;&u8MfkZ4iovmEfBm3HnwcJm;JR|59$Ms)>ZUX|O1qp8dLAM<o5O#R?@%<olZ^&HO9%NWN>n<U3{;D@2CkC*4I!^r?hd);;d@ztfu8>izvZxxL45&znoK+4{+GV6T`6*AU+t-F(yZ;BtE(R7d<met-(cLj<9l8WhbnwufCZ!Vr~q_nAC*E#dL3cwVtgjh<<agQS`@6X<ffFL9}N)+!Pp)iSND761uo<Lc?STNx8Do0|99A&X5uzKtHT$=?gv!)FlKboi;$0kNLSnRK8|>mztvRqx}q%&5Gfk@eZ{i@0S4AsjED^%De2K2%A14qy|#F)K@`#49VJR=EwM*qi=y+Vv0e8tj<`qqTb<n644F0A{m4fVC%jL`g^73C>ZB?bHLH&Q!)cw3-=!J2%R%rS^^EO+<hLI9iM{rDU@C<T#K1_l@6kqa3I1hiB09kHwsauFJE~F_@nl_HKz@go03@%cXIu?oXe7OjN~i8vU%7*gl=cuplYoTaZ}ZE@@M3ke!c~6+;Dx)b{_w^|9|xrKf7z8Gm^ktY*xBUwiFyICh1|dmBQyCO2**1OI?X_U}tgg_ds(rzq76xOcNRr00=l5sFb#cq*ML@f+bH-<@j))eK?02a@G16%+4(8MDevG0B@XKi5FvF^Tbam*PMMO4&SHDok5!tludg#zVhqFY>$Q7}M>WE$7W@A?01|ey+)(AaEd-JEgN0_E9wcT0Y^^#7dNkhal`%UieJSfHt=#qu~B%#UB~M4PkVV1LLs6Am(imau8FvJVwh62K+$aW$*(Q#?Xqkq-FUTnZj*c^sy3}_+RZMiNadhljI&Kww;BU?~Jib&-z>lKGqLe(oLhJTglctd>>jO|K2S<C%)Eo%K?R~=oPsM6f3FMd!y!2x!4d1H;{Z*N0v4d6iciz;j5_yAzcY^)K$3Ax?J0MGRtSu-W03a7qq#+^q9WvT#%i>&jiaBu<n;{$_iukP?{+_sI|Q;;2zZZ5~q=obm@e(tlL@b3l+9L|E{WSg%;X>(4uNTp&o)-<UlO!5mKu6ehV*<^_&k3-CK*4#cSvg(&F#~3IBnyr3vV&+_Xx(`F@S2Mph+~`EXmo1+ZN{J&sY=Qm|o@nI~CsaM9*+tsbm?9sK#Y14CP%iOJjcU~gq)@8){w;!nyn&E_Hl2lKp+29<0<*lFb(NTxY%O?~R&n4Eg+tTrLgMIbm$7%(LO=!IXETGd53ty^4NxGKMxhH1x$S|T?H&pC$Uf&7!IT9!l~jZ{}5!Py7(9?=YU6WTx_wo5qV!{rAN(Svc8T#K9rHb)yj-Bnldy@?gq;}6IQ?YK@w_XT+42ksZOVU7f@>dfAxmKy6!YK{;r-K^c&p13%M7SJdOqOYAMZ@fl>KgIxh43xRs?tZ^KE6N06Uaft+_zzdAcuO|N$sxrrePGEf_wn0~{McoFvfgVF%=7AxHMAC_5X5cB7_9n*tHI3?k~i!4v?kItrIRR|+F(voVYq>g@16AdpFoK81_(R~cL9jt#l#4<RMi%ldx&^<dZb-#d6UhpUxyZRVDtVP0~eB<0y!D6Vt@5J#tLMM^bjBzX{t%cVlewU*%pgxI*88+M?a=4a47?-R~jpRfw<r9a=5V$s0;_S@(GBrTT(eA9#6Q<Zi-hILN!apQ`W)G<?X$V;y)M01L6h}822@JkKj-}1{JY)U~N|;6V10R7CloLoEdTqKtd?=S<5X@U`%HMR#siThks&@UHpI8q6CnFu3o)oxm<2cr=5P>9_9l^XmRhrDkIQ7{15;#9xjyxkKUsM2m}#N)LtIeJZqDv*q2Q>-%H(0#5~k3B3Gb6QF#dxfqKcv_OY4oz;h%F@4p=*cuTE<A0w=FEee>;Bd*^1pM7LoN9>JGz>A(kL{%H~nmQpq5dGr}#4!wviCY@oa|d&$awh<t<RJUq5x~_HN};HB7F|qH3Z-S`CJdTsJtgq~w3g694jy=yu7r!yW0DpVsw=R@9@BW@BSk$VALu@tk2&=g1G3gR%Co)+rI-iTH^C<~x7;2pE6#)`8A;^p=XvlGad8AM-E6l?HIB&#CLo#1BM=!;9tJ6so9^YX_5kFwG5zdp4fGlYDNWZ*oN@oej+h-cro&4UY`ie(1;!$Z&5u@X2qF%=My|7+LA<2eOdXb6?05zYPl`@c8Yu-X*0LlStZn=_F(l{vfz4?4hS&V2m|eA#C=Zk$fw3`p8l_d38UvEB1g}KO!@5VI{;)(xD_9BmqCc1eybdr*xS}vq6+FgbDKbc@jUr*h)VzYJS?ApNo5m%E+p3-S8p_w$EQFuX*ln1MtApNntZO(YQ{up?{uzV^{k5dklbi1LMdmA2dij<b!)(NZVesxk_!Pjc2B9QJM89&%xr7yM4Qy|{97S340G|Xl0GjP=mA~6riY<suP8K`hp;a6U@~>@q=B8k>oR2<TT63|~V9I`w1d6oMPuXm8GiK!hAutGJHlMVZT^r*Fk`IuU3sm06%anP%dKAoy(2hF3i2wMG6f}(!KQi0E53=#!TiAJ5OqIz%CqY^^p{}1UJr?@<9d0W?J+k2_z%W6aU!1%I3U(bu^@=C>RcOLy-sQC?!Pp9J?RO4Rs{ZMW!w~*-7Du!#P<M3ymDVh3b%ug&<!+%OEvfaaS#B@X(LO5x1^HzcnN(9KvoRSE#C<&8CVwj~hQr<7iiqbABXEVNR>{;-8hn)RqsxcV%e5qba7ZXHya`_Re~FV5<6yUllHn=BBqE|fY4GydJGSQGy+o^^PT!?t#(H1eoJlDJT(;-pjla8q1-@J=7OR9br*u;IK$X8Cc6{;UDt#@cSu2~7167RSM$l0asOkRIL)zjiN+#}s`Ypkt?=Y3>lmKe5@q~RQ@#DO=r0?f)d&M-%dN`S90^wXqrxbXjuV93ff}~D}mucOAv7tnY{F$(xDn?zC8VCB(&_k-Z?TJeY@IoUG9JpIO1yX^32uwcyqDI$BlDIHCNpl4)rE}d*uVhQ3eF9E$aK~PO=#MttqimD#S#!itPbi2nRz2oxO!$x~vXyjFH@4wmMH$WDmU%&8VG&73p!jgrmh?uBN8!>+X??>d*O4z9jp6_%)0`P0by=D%hIHAK$XU}-CBiIa2*xB-A7Mt3VXrFO{dZ?$V%m7b-#i`7>e#qZ6Wo8g0f7Qk6$?i+EHMKNrL1-|tLk`t!o1{>o{BiR#Woc*gR8Wm)~eH`z#*9deF6!~2OJO&LsEnjjYbgQ8HjZbmvZ6354=f6%(Sm!@o%`KxiWrl#KTMhZT=&N|A;a#msB-Il7tCBUte$#(%E=-9it0AT1ZARIjj!NV-Kio(FB(<CJLY3bKuQ0Y22-<k%OSJtDEmJH#hB-b@X0Lmqt8M4va|Bev73e$2-LRXs}0RV@`&kfpIv{Q05qH9(D9)Nn0wQ9vOh@geUZlN7RHunlE8eRi!8za_^9&A5o}*-bPIX1+8(uZ0f>s#B=HqVpl1X4)o=%PM2&*b&(P?XYH>dKIwT0Pr`ZQ@|)lX-T5^F9p>b7U&G$Vs@=0AVdC<gdCxlhh|SIjJFiUV8D`-Y=^h5(x~$po!1|S8gQqv<`}}(v4?tj~4VKDg$R((#Y|_CJZ{EVSxpBcK(JsSLPl*r(C^382LDCRiRO`G66~*8`m<%{|^me|+igb4D9LQrNoZG?M<pB<tNe34#t({<S-|S$lNq5ORIovIfnCsMA%dc8^0n6K^K0IluTt4ix^`&Wf!*nZDusVZcw@{uTOdUfXLfYuecO+yI?eZ{jgc=r%6+HNyV+9~ppbXNVK%_Q>t1}Dd%sn`FAscafLsB+5(K`(e*;$@0-gAa@w(F<Xq&Jkv@)+&9R@uXiC!M@QEokCW2rDlkLxiFuG#bZAe+9L@hMQYrd9x3-D`3%-I8q0`Za$am9E~E|`@jJJb6Z=QThK4l6A_UnD-0B~Rmw-1IG%G>V<em7zA-(r!lH`i7jao7nhFS|8P9$TJ=pP=)d6ewoTY`zj!AK^7&7UFktnsVh*vqf2ZY*!QNr&~JWZ(kG(kECm$PZxq*bKMZIsp5p4>Lm=L`5m#%T;|ubwd9$o5K+#r<ynC%O{OuZfUUe_pl#%c8^-7+0S_=api_XubM;v65?8T^m<s^kQVV!dms-&ljsq&PI30LF*$u)umT8@_X9P;n3O9owW4vqLViHQNRd}-<aG0W+Mb8je5D6DGNSfe13;D$Ur73IxX)$A1;dB5wvQ1gP@vM#4srhykNP6P(uBcu!EYCYw0?K@RkTyQ*-1Qcc~rfhl5e5d-$e-N5J=$IKAvfyY(XpU)UDuI$<nksBzogJ<2`dadtJLoZn}32}h@|QHyMCcXF-J$sEBjs3-mR1G<drUv78uk>fC<MhQ9?x?ip^ds4V1t(}Nf)(lYaT4X#+2SZpL{arAG^p_b)rEnGz3JU*qvG;k$Yl>Fqe`|&g7nK#36DtRf>zmj@>xA{Rh)P3tc;`+7s3bxV7wm2oG)Pdtrx8)1x0KZF+dOI7ZlLy}0#_>}8)B9viGyL@>#{{C#HKL(10lV~zuS`MM=}n`S9E(e14lcm2730wHizpObr=u=p^nMmU>7z8$=b6o#Ki?Jv(Iq4w2F=t&_m%QldJBqgFLzh3ZOCF%W{Ng+`!)~8CFdqiFgrD<}5?|rlD^}{gF8%dXo3Fi~+89+zt@sC{!6@snu(HFI+YLi;@cJ4s8N2ASHK$h}-n5%CQZjdr_RzluPjS(c#;t>U@0p(LZM$58sKVza7_De1?#M{*5*){T6^YPtat_k5fF8U*$B8kX0U%<l2HT6RYAx9}GBmW&i36eUO&rO6mi=9%O8&mCRY8ZR(&Jv@<jgOOV;wh2$0OP!9Xr-84t#(xcQ^3%Vpxl}t^dqn&k73sM}Vj%){fPhPBFFKDd30eg{`Z*M0Cy1AD!66wRuS#FTjWY$~tJb^Uf4C)|7l#OS;ODeIg^$CBEmG}g_BtlK9viU}ZCh@=c1XG|Zz<eVkQA4Wf6PQ>@NO0cZZ{7;&I5c)*zBj|=^xDy1ky$WS6vNY}WuIB^m_3A~MF-EkH@oo2{3YUc!sOs$-hm878*I5Ij=uJQm9(ec!eA^Vnr$EzN0lG#Sy#RIVA({gR1vUTrrT<Us77;lXkPY4GPhyV&;{xhs<k8qbzvRdVsK%ga2LHia+iS}31LAB=qmo+4-TaR8m9OY4J9u7tois*-omiVor<x%^6pq^1GkIjnKChaYoMd5jAzeJbA7g-)O4Ap_8jk!t^Xu)L71Pq>^To*W-aPGEVcrFIt1MCWi&tF<xbl$zyRc?8ItCRPE7%T&q>nxX@;Mp+vGYvL1edZ(?ggZSP@x25#7m)n`zemh;k6_pu8c_#KK8Go>iz_1eI*aw)ZEXO<)^)SIj4t(sOR3C<s@BEbBQt3DtS^Z6sPRFr1QrL6vN3qqJd-7--~?C0kh;xR}kD+B%=VGQxzEbD~ruQ#0O*7DScEBs@5ao~#Bd8B|D~w8lR3<U1*YjX!E-rzjfM)?zc{A5T0k&U&)35;jJ9<|DYxa&%RIajzx>&Xdip%Y~-?wD&1_a{163MA&T9BhMjxB5SNmSh*#&rV&=Q)JGTNPT7T+ahj83;MZ=KvGwVyPL75^%s(ShXs%VGen_W>*%Q%UXK<@LqPaO=)mKTOXrFp<;=Dr{7TW7;-pHn*9a4LWCqMHzNHQQ~b^hpr@zW~Avi!+xyP#PJlU9_7<GtgW%t7z571ACc*d_vFUt5&IAzC$fHKkzp(SV{{0Qvgd-5pCSL7h$0_=eDJQVE4}GtZ_Hr>=O6LHW3}-7rI?WH0&rODj-jG^WSFmg_lUEzD)hAH7U3(C6FOQl(rjQAPhF$6kiDrarMMQ6^8MDwG`odMxulhSKE-kx7RKG$JMkCC;kGg3_UbKu3lmvrO=RFvD;{OyKDW*rr$#|Ipc0q|pZj`9dbx(cq=+fNulZixkltoB$9LRFM-k9MAsOvZ|1UJD!i2IFhHRFerQS!TPmj$bsPcbq?)PW0b{Yk;XP@lBiBdz$(WF&d7ggR8x(I^wWXo#e_@{#}$<JAq(+@6oF{@|LKSB%8}^D`cJ)#m!lIGdspzv`*ohwcJrw(=Iwybft-0Aa>WIfWTxdj%Gb)AHqGw9OdHwBQenv%QkWx@>Qe)@>Xi+2GzH?s65*}55!<HiLcPD*BcoNf_rMbB=}IxsS=+UflO<uN6>t@jN6FJrbB+c_MuGv*7m6Ix#1fAbO65v6%#@DTck&&DWP>+e&+UrkiY>yZlxNG_SYH4DDs%)Pn--hG)s(rU&;)#l9ZS0Gk1cvdv^%+-_*D*9@BFJzJn;L&4kMmsTdsgzzaMpSZ7&uJoP27HFooN&GS{q!C>5WAbBX4l0+!;B_f+{5H2so#y%_>8*tpj^DjW2HHjD=38y*8Ty5`O14OK!$!aETw%;dCg%>;7VKk`xPxJbsWHCBl~u30M#7f_!Qf~YW0Xele^bcQU@;gg%24<7rI)r^hZ+xX~6zFu<mlG{smg-eZwvC_^{CVJ%Nt$9+oq)U|eK2RxmnBKs-<Q=Vh#!tDw<gv$kR>+7qDayV*Qy@(7E$1uCIoiaRqB>IHCi`|Z!N8N;<!E6aqYRd0{U=tFti;_ZIifLw7OZ4hE5KE$F2y7=mlN#*5T4bv59A<rpnKC!xUT~!!adI+A2Sv1Qn8b#CH3loaaV_55R0JQa&>i5>u>T9QMW1&FU@J>^u4g1$3#Y*T#?eRO<;UGxRxyiMQ(`A_D_JKxg1-N@h-mo<FH2*3uJy=a|Wx*848Qhp4`4V45k+tkKM?4B%i?NF%j31eHFF@_fwGTgZzF@>W;a})8^5g+^~3Q$CLh<%9{cKXEgS+@>dM-+;G7SaWiMqWKNuP;;Vd-OPtNMu46<{Z05mvoFbDrR?-)4nV`I1yQe90u#QStzod7@aHCkD==p)^)R<8-S*!#?VpO_;XlZ+yEmc@vD?LXv3=~@D&0!myZ6v->&8)mUu_+skE*V9Gaj}bGtqroAWvunkb!=T^bZ`q#fZ_U#NmLq1lGykRaP7ayC*AVDFg6G!{RIy|q_O;2&J)%ln60*K^vDDwXfY5L%T`}bH?`}wR2q-GzEWr?qfiH~grZiPwPR#8qz2eP8jiJtN!7E4wEC;My3#C)4roO!!wRy$!x5`0=aE27Qt2_N6*AKDfS6R-15Om~o_~?RQSM~o>fQ#*lqV{D!eMfS1@GGRra&eqNo*peDIHCC>4JmsLnKsoKF(^w;dyX&OBH1>q{r8!mysk4Tz{94rg2_8H4-sMpfdVP4Cl?amFL3_4g4e3y)!nr>Q&GJ!YUMBVt`4SPm{kC>Y256+u3fV!jX8FNLKGll-fFd!l>qpAr00y4v}Vm-~TARghsw}4YxPWx#T~)Rqfirk5@{9U=>KsNhVaC?m8knE^-oD)N+XJNPUO{NBoy5>=;zyaSaRc1Zo1Jz$m3Ic|arkq~wPE7Y{po;eb#Ar2yT=!f42xF#tBDMr!3wTGC0LnS;WS00wC5h)6g546|>W;58(ia;!v>7VaG7%q+7w98?0tEBEkdl!{_eKvipM#;AE4NcVn{@okRD_4dj|N-4Fayx{CzYR)Fp1$Iu<bP!fr2x?GvN8%7oaK)l=B73sFiH~FRvb*t?I*q71J}&dj&Btv`$KUy3WdyupjTqGV;q3QLVur1}->R5)A!0v-wbsB_9@0VP%*KjLgmE5-`T7a0-3BIW!hppWJH2MwqfZ>WsUWaU_6~qSX@Tbfn2~RrXaR70lU7u|l=LV^&+Gu=8SE+@ZD>@H47q}AR{mx1`*>N@LMnB-E?<*G>7jRVL+sN-Ara9z^CWI6YF}lV1pPE2ux$hCvzLf>1#nYm6ha+5H$f1`dkMHW%hOHd<~BWku@~mbA2TP^Hz;staT<z{h%(i86(j`tY;Fwqc&~pcq=(R8lHMT%`EPzRyi{2`tyBBBnt%@K^5*&7I^A-1%VTJ|F1Tp+!e*g7>_ui3<n)=*tCZwMWBmdNbTRL|EU8|x<`LDXMf!VD)d+I@y9Gl_>KlfKffU6awij$6McQ8PJ|Z)qs^33gy!X&k;8t~UFMnFuK`Ub#VyJI?LWW#uNB}Y~CYy62=5XqeBt%n^?@fliv2550T%3n6FeN}a9TLFHYIznYze|L6+?{E&|6>QjLEwmFs?8o16LlnQSFoWon{Qwa!%=27iZ(ci4Vft;gUjAJ?50R43HWL-=l<qvZFbFxna)*iIixR6M~~Jz`N_1CGz!6SDMI#t*cMN@#n4{E>{`c<QYSUOe(ZZ{n2=dkzvNXUjf{XHl4GSVIiZPwaXmIc>#LCs%$$l3jUV<9dY<Xcej9`!aH;GqPB_nSaNUSQb*dKC>2qAL+Ej%WBa#qDvYURD<U#b@aoQC)CZVbrdE{C5oV$3)tt@yl2_2T$CRCj&GNz}3wzQC*!B(haVn1=<^dkjBzu+tZbUYc9I9!S>9)rw`cW8QRfjJMbenRIg!QtLS1$vi{-7Le{E>jTeX+r${i|(Vt4%>&TRdq&w3RfzmYJzyjvyhvo#<O&MOwXpd7DzZW=-Bi^rB)0ZyIRh>q;kkryJ&r{$ujit?jv(L*?eT5TG3DzNH#zLD6Zao!qQFeE)L7hxSx+9%Kj#$>rDdj`|wL%jUw`60|(Z50{90)TcJU`LQ?I9)k=KRl%?$m3kYN4ASRTHiCKOtip=oys0n#KKP6CXDeyG19XFfwfSG~JfXKD)fevm<cx(MR5xIKVJ|?tfu$kLLWitMxUar>(Zs7GO4x&)yAj&5`n&YBBqB~KGA%RfvCwI4h1o)c<;|z5-f?Ehna*JglO*<WDk((X!#K*}-?s>>vd?pA*c8_e1-GzM=Ft3rV9GJ3|)ff^Ssx%X&z?}xDxUbfPcf6~s*#u^~#_^<=*V2gf_%RaAnL*hR6RnM|qIhb7+;zVR=}>n<&&7sKl&VP1^X1@1v)o<8O@h?;Kf^?*aD*bHb}EX0E&)yHo*PwxL0zn-CfQ+vJi(RJ4gK1pN!^_RJj?6vS#)re?5X62h;a3rEdQx-a~SM!TeghJd7xn3<70=@<oyOYzP&ZXF|J<xap#6A2sX#0T00a#Tg=&Ot`&#Sn2ks(2RaQ}V*n*X!fqQ4mOcsCPkI{*ds(;%Z!)>zKHT@c>StJ>Ir=7$Vq(B$tf9fR8EORfXf9l@JXz-pt`7yC%l&YjtU-NPteY_UP<zO2#!a$Fj}3$&MYhM<gmA~D611F^vG^l6T17OjY_`7L;C;1H?~#~{W$85vr|7KkLXr&f^!3h%UMyp_kajO*xS-XS88XZi`!xUIi@#2KxIq%S=i?M0e&&!<Wq(N-!-N_!;n^_vP+EgA5X*+1{M4ylHcuqN1@Wg7x;y5Epw_)uAMn84Uv0vKKLuPvgBTyrMk;qn_Ym7E)<~BINl?u1hDAULdqbTjkwW1{WomN{Pv1%><Z2}-zBqZGdIbOkqUj@}JDKOiPnX3oj+V{LwWGx9AQ-`ibEvCD6ljmL^XIU7r&NN-<-=a@;O$1~j!L~~{tu_zcDNuQ)8qp%Gt3&=nq3&qpgwq{Gf%AuOJZUTVVi4?%6q1Jxo3_L+9$;KE=3VC`aVxTwI!I$mjE!VM>KxjUNt%+wLJU$)wIH7zprQrMH;`NG0}bD3e-G91|%c;o6y4bf+{GD#iK`A*q`yZs9FR%-%UJATFtp}@&dt^sX(TMKzxTCzR6U`5Moqz;UocYQx2+6U65I8O5u13g$NdQePkIiaw-4F9tJevnHB}Nltw$+ECVz;14G&LS_AR)OgtaMYg7sb=Hi8p=`jsnDv^~iW|ClIfLik%_5rNk#CC|<)**81>L&Khim10j4q?|5>-+}~o<+x5NQeG*AVvWE^vui$>zI|Lg;BH1h=aPI$jK2kn{QmqB(oFDp<^xzjRam1X6^4d4tmWNlt(S!MG6J8%9yeJqRkgs@sVMhW9TH`6{3X6@qFNL=vFdTyf!%a>~{LMYjXzNf3kpUYy}h;3f!4X9Yc#jLg^P{Pk}@<d{Co%_g#POkT<^bHTUfUxOt0w*!*=e9AsA;3lgd(&~mtR+)4sq86vO491Y#lmvOiiljxPH&WJbp;V~6+gp{!;c98WSs{iLG*~y%|l0g>`fUf&7x*vXq8l|4D{<!9UfR9yiL@sjHh}>W2`8I7Xew>>?5mEtwlFc9~G~Y$+ZE}@QD)U{>jvU=7foY3!b{1T2c`{RR6IxbEaHedvpF^ce@Jes6BKlBd`QyQQvP(|kAcB#NqS3*Cr|YDH++MmYgB4KB&vd7}Yfg5S)qYX!XQ#Tw-T+$XTGWU+W^b|SU&hzGH&&h6)+0;izVm0&AvBE#0FJ>5y(^o;0{RaMzQ|B<jf6z&`ZOJLQUlNh6s{ras99v7(};Ylw4HZ;@jaNij(P|RzdLUj>~3u%03+~;SwWACTx%55x#hnh!=18=jJ*VSjNwD(V}TA7lk8Z;m+xe%m(}>O1dgLsqq%TFz~;6?tA_!R%YbUkggU@7qntODg!<*WQ-a4fIv#}o`>WqNQS*Y1#wEo?*KOwT{Hj=Np#{fJ8FGhF)w))ycQL;s)UNMy*YwO1C3<r80gaP_?CQb+Qmnu0-8n2lW6HN3bfVH1*Via%<56!7GE^%-WLo2H8PI+-q&AkO;|2p1ZQ}&f+=Zmm{TX4;Ap!J_fp|+}^rOEp_0HS_qGjw%m=$5>QwTDvl#yt*G9)0@`F^UbuZK})2LUAZR8#kvjDU^*RECvTwP~?l0s!)K&A=V5<o+kvWoGc_5;BJmh?25gpI!|B+JuEppISUVp|J1VaM%GcfdBa!X>B3Zb_+@tsVY|tTdGzbGOY-6iryhY7H1t%kYF2x@iwLo^EW=#6^wY4BziKaF9R3r(E$06&sv$@rC``miXiCN;+p5YY-1_9ygyNXvWbGc83IT+I_`mg*jBO=F+Qa;@w(5!2-U<8^x2|mg%tKJPm4Yz<CJy(G1npC;DVTg6K?gTlX#%!rI9vs5k40JD1FZJ<Y5dNQ0vw*{ylJJLIQ_4YBlWvHjv5U%~vY)cmUa5$1T~TBLxW!832{K4)E-P^n*DMYe|~)%)SK2)U2~+%7cbsiz}A@T&OZZGwU$4Z=x1=(uBpqKq(=|Zoqb*@-+*WcN8Zfi-S!M*&z^ek^S7j;AT!hs>ru&OeEq#s;f)@zItN%n$KT}y9O?P@gBrj<Dk5CtV>J9cmr8A>gyiTp$$3oLj;bPGu}|`4=Zn0X68Z5a3Da+1YON@A<FU})Oe*nOHE)p&vu-b26zS5(=K=N4vKjS0L3Gki^WaBp^nFEaN_LC;7$*r92?eWZ@F1s!b6gs^`3V{0mZOuew4ABQf9k7Pz#*kcQb8NpVGaF$q+UpX?Z~GEJ6W)GOEg!L4j@+x=syZ$CcW5?E|SW0NVNzVA@kd-zXe?SA<#n56=R_R?!YK;$kbFWAv4V6iX;A99gkbJf=nTH4`w+4D%yp6%B@kNz^7?i}njzP7^R@18FBzU{J`7P`NKMDu7^n363GI(bS4c)Rj28=i*2hI$Ihn!dK6DFp`Xz1bGHk&*sXku4a`rYw(BCk<2w_5L^;sE?{Y(dOw1WNLH~|2&k^)vk+0ZtCFR}OdUh>Iuer5Am9)Ec!RrKgr<%qEzvnF+R}pj2>{bx$;n>y5~uHuDi<^_M*q*EHnR!%=xtq>a7S#@`4y?Do6k>BN4E8pRP~b>)-YtnAC+m%1jK*tuBU+hfEovC1S}j-Kf>3Ax&ur^Cgz_IrB_4X`ZdyX`4D}Og+YI_JOny2m{>e|0hI5-?9YAV`XZkyNU&(Mr)4AWmiH7bWHe+-N`W$MFCR*GJrP|H8!o*whIEm@VZo_VnC+c2K=A`*_=yG%&8O6x!Zm2XoQZC!VnUj3y7S?;{%*adt^X*yLDq{3v>msH{xts*Tdfa>z~!FBU>mg@j@QtX?mXb~5@LNA*a*uzI+pOOaGa302qKx#0k2aX$M|AKfQ7837JUnyt{jB1xR{A83&^8;nDK@1z<}Z7)6!|#w1wnNYzi@N^T+)}&eZiG^!w5q%(C3{$i8Ko6_Q~H@;jQ@!Pr#ljAbkvI}?%uj7wA>cSjGd25ltR2!wo9x2>PvzbFHj85u%jeQQn$T^qv7!o3CW8;ey>!w9+SIQEh6Px0|xRHJG{#AyXB`tWT4sG$qe#x+4rSc+{c^;tG#mx7*8qX-2P&Ldtz!k0ZoOYzkoQwS4=@G`Cfu|j=+iiy^NdIpnCSPnUm34ILd5HwbDIEhGBtwx@l00lo-Bp%n>e=H%99@J2*JG%B1sN_+pHtYS=Mxnr9^r2#{d4f?!EEMaX6V%L_X#bfR0T4|gBScKlZ5mQC68fqVFVXgNx=nR4PQKK{XKYoqxjee5MyXJH_2B2(a|@!TH`6DO#%Ti?oh+6%g2slf|6<T0)W6thfc32UClEx}2FXAW)VW8R9UiTf{&nkghOWEsccB-p+T+Njb2SOniwPO*qkc$@3I=G<L^p4TXjUrOnBN)cvg^-|hqs_4mAo8J-r@PbLC^X~^%3P<h}-5!hjPgfVGjbbeR)*(96$wvfIA8uY@AKel}9h0!%eKUhAbYwki|ipaW4QY^yS*BN6${*X+I4N2f#uIV?`6-;Y6mTuaMPIvnPBTm6d;(Q?^wmRuDgKglmHBGtKo6T$b1%PVa7^r-NRwZ~iRSexx@W1jO39W_vRkl9{GFk#-CvCTLhY`!`sWVq^*2y%EdOwF@@AbcoZ&cHgm&Q4#2EL^g(mZU1NL)?_Y8>1uPvj>2~Uw3<*&yU8X<fMUvr-&ZH3cI@Rp`(FwQA&sn^rBp$0n~%kyH}Ck%86#V235b}73Rb=!nuu6tOF^!{WhB)=;g!8MD(sCR-m^_`O+E$=4(ap@4l23n?T0!=C|odwtH+0QpM9F^^$_c%YH|w`cUVt3Lgz7nc@<{^V354L^uCD!DhgR|Za)^|2E(YK71U3(vQPc-UL8zR;gAcP!ha++q!Pk>Sc0_Goxe^5g6E}=cIRyHXaa}0BanHd%TMu@1)B$R&MiM(&pc6n*b+D_?C=cfr`om4(3h=fgBl-~Qb*y^N~yldC$C)Bo`-{}Ha`PX^s5*@i7JY^73|h>!=%BpJxhoj+Skxwtkj|#Jo1EIu%r9q_IsS;r~dZnSvzD|E(L&7b~PAx0A#iH81pJ<wMV?+-yhy(XRILb0FU5%BB`1guonub5U?V4*s7`3*|={1>}pj&&RTBN#eqqMO>I2*b-$b~5ZK#EnjZ~=bECh6ZwF@qj~Y{NMGH3!f%nDW`qHj9TBQzXfUelJNMSQZCV6*~5u~T0P(3o_GGTF}ZNG-JxvWg755+97KLMalK!?>HvFep{QJj7_IN1ay3mI~j2FY_Bf~&+*9D;=dC|CQV*nZnaOWLoo7ljY$IJzBHk3VQ;IT*HpLfiP|svdG*;bu12XYQYra(}+%nky#_e*zv!#;%Xo_Wy>J#v+K+yPv&02T(f#NMr|sksA7zd9hPS$VHo&OW(RmFP>x#CsCf=^#|+@hnY(+0X~P*;xv}s=sau!^-Jue<&7aflxduVh!~25y(+=289v|)%?M2C4Ll4uQCkzlcF-=o>&^y*(TFZZ@z!W0h*|s!t@{E?zGSeufrFKi{eaw@lRysHfB60v%l*G@g#qb;`ad{Dn{`OzO;uKD_<BZmBJE${mL5~Y(-}bYC+>3CgVZ7SO)$gw8U74s6S{DvuGrXtGM7wH5At_y6Qv9LijnnC1+x+8s0*P7gHE%$3u3Cs+1cMSDQe(P-;NMr9P}!qy6wcx2J%cvCFkbd^?>bW|2UQ1CfCz3JZlM%TB%q_ek1f*eQqA?H8ax!E7P-x_<hW$P9g9Dk5!ci6Pus*hwL9yi+T6%OvtDEf)3t<0AVG(aT?Mo_Lu)$kck2lm4K;vNg0K5KuBF;=qu_=`QTZkiLl1f(e#@An>ZQxzYFWxAFmVx+k!JK$3v}TLW*<7toL$K&T=h{pD3Sh%j0!X#EO#R%)EMO$}o|Z;V~<9_N(Xz-urOJWOJ#+wpi7$5oE=-UGn$H<Aq2Ha^+=r)#DiYX1t6jh|$j+Z1-g4ge4RzMx|0s$md3tZ_z?i3zfv*ZHVVzo?UHsm8*%eh#99hOw=oALKeqI_ZozI%mi;orhAsv*LE!ISQSb~h`KIc0UMxAM!65O9+w)qEX(4EY~ewnGN>*C>loQ{?kcJ5C7ax=b2hbPa5DocCG9s~k;Xm0s6TNFb{T3j?p79{t%o)DiCVs*3O%5rTr;cuU;VJj@p2Bi;52xv6~E1!lg_v4&hbjY(&59cO0P$H>|HIJP?IS9;O>x74?huaql2kXyosttnxYCH>eJ41cvsTH^vfx#WqfBxV3_aa<DN%PTc^B`G#*al@y$`j1a1^jS7JjrZg8(T9^)3+1+W6Ai=j>q$jzvH&DqlQ0tgBgKe}rt-oac5hy4y9J$Z)topS8Nvy&$}fvx~{<@nhS&Fv%lxTnyqG?Zw;Aw=~(EEnFo7rZDwPp&Nk1+Z}|be-Fj3+apyH#<#<PO)48ScOKIvsAa6TcsC4Domcei70N3<v@q$8)n^TgOm~^(clnGD=&I%r=7S7mch9Ijd_n!iUe2()&O%N91isu4FE;u6%n<#=Bh@ea}@jG_OEwj(*X`Y1MP_e!LrvTN^sgVagB|&K7b9w`t6uIt(>j3ED4WBdapGs)%i50>-atNivIe0TMxD?oiQ;2;{w@MF(5wZ2_diEKN=`h$98}P4plpWyADuVh=5{m$A#c?bi4`DDSf!F{sr|o7ca^9rtLYDM<jKCPA{P(`<wp<R!0n5s^ve73-Uk0vOka&FA56#fsV@MT@dQ};p_JKJ)O&c1-|gknt%)`5BhV?q_5P{IMzPe>=CFL34B3isoD;{YNE0%Txs1As9TNmX4YbrABZr)zys2H%<A=9=RzSje5?Q7M-9Q9g?vhe32r!`Dqq(l^$AoO#kgoBwP_<@j7}|a_-T-SvSOYbs}|ArqzpqyEY53RWY8<JNR_T~a3pD0qFx)dqy%5Oszm~6)|$i?;pxMnfIk6mfI16b;7P2R=)6WNWw=I_yb2G!dXK%f2UPO;TZ50dV%E7MdT)RfzNwc`1!|aDgY*K!B@})B?wWyUSkRwhNZInn0%)h*aiLXERV^q_BAx%&jzY(ckaNz<JtoFi0B03IUaZ#!IWx>m$#kW&bb*Kg!(1`=H3QbG%BvRYUBT<Zr~vZ}UpHHTr`&@b%Y^CsmqC>hvHwmYjt|ZYxyf3@S*i!*t-L(iLQmpanWaA;&)x|Hj1fdgTy@Z3=i+n0mcnD4%{ziCo@#Ds1i9um5a2vTRpBnZG0p|Fc9F|R43#b7=-R?dx~fTYwS~-Zo-WxeGH~EcjKBPRi9{;Ob<xDXH19KBXeU~c3SqL(X5A%8XLQ$@%zZvQ<$z>f<}ou}jF_)%FV0qq;cASj$yVdtgtvlyTyY=|!x0{IBC}})Y_EjiRjWZv-+`pSQM2fsJ2z*fCGUMVH9PdzqF_hm9uedOEc5k39dtZaRgGuUVzp3D=g)zPTT{+X<zKxe2%IhcdKVLt34eL{{f<<E)KOqdVm+w--GL=sE<`}Ow;M%~qkmx~7zG+u)nANp!=wu5C}%lp&r_KDN3q{)!ZzmJ%JJ=ioP&1G4#?4uZ>G(Zn$5K&G}8O*^F|>xP5FU>mnk-g!!m0BV+d}b?U$*s6(N8X(k!X!H5sQIV^p9_6Tp1wy2q8L+&L8`ma@k$kb}kri}MA<6(5#v(;((XI<gQYX$Fl-8uJa@!~gdlwz76kV9uHD4l}Fs6x)S@mxg|-Me1JVQ#qB~gLfhT1&~>!z(+8fo@%skvok1}kSS&wXQ;hb1>dvCYz12DQY|rasld5MgJB~|?AfruleLF8Uz5;tUwby$+&rG=-V$Ywf+3OW<sg58<UxvOj=^?ATm>{-6H)MCV&BcNA%esJ!S1yIsrFm@3K{Gjt2z<tgW`}@+j@+ri_ZpSSFwY19AhqmFYXmA!)ltawbg1I77jFBv>MpN2f(Ed%z%@;^7Md6ieKI{F&e5X-;v-iK(`g87K94eH@PjhB$77CVGkWPD|M{;K;wvbpj3YOW>fvBQOP|RJTFcSjI-oQjqZWb$IO`0CQ(c3eTzHIPF(~msivHUd{N)egVwTMnIc7A_4>XKHcQN5o?>$NXRp|ic5Z+7-2fwJC9hk4DJGehTQsF{&#{UWQj~i#?eYlE8y00>b)XC$M0ncJzF;?Vq4{bt7YA+zB%-qZIUB-jRHg_RbuKWe74H{0Vl7OfQ4=N|1(xg!yBN#0xJ-%Q{s_$=*<WfzNCo(9T$+2XqqD+DmR2W-i;DbVp9cR}GkiJOf{<9MA&L?E4nrL|&uYDO!!jNL0pK8M9W?m;+ohrUPGGjDX+GhaLZFas^%6&gJ&Nqq1nISTQirV4!f=L-zm$z&8>E;eIRGEhf}<v$<*4TrK9U&MTKIgz|Fm3R`3p|XPsfx+hJFF%5O8QgQK2B;>{kM2X`f}428W15s4PFAmzQfiIVJ(5RtUhkm*-eWV?EZ@W6mKp+SE+}U~UKRcGlFv_4rMt)!g|{hzHS(QX(SQV7aj#R6vpeGXN#ZB}-k_*yb}}?Xf1xte+a#eonYu))>-RR8wZ8$gmuAOTuMtYursS=2B*Fq#QeF?8TQy4fxw7VEEbCo@Js5TDvf6Ot5B>ArI&1*J&|v$8}-V1S?uI;N8Z6FDjB$-xLQnmWLD=@V`f_`Nu@3RS8fH{^c|<Lby5@wCR_8%UTWPTK|uRj^lchxZZPEtq)X@_h*x<fWhZ0N3Xe74WI7qpwz9aP9@U^mDFDAxb_T8$8!SKYbVEmwd?`jKRO9y<{WP!&)#bYDmJRXpymNjL8^Fi&d3IDDF1<!Qa;l%Q3A<Ryxzz}xM};%*SO7}$P7tL!&#bj|62OIMU&%QFo9w>d-28BFh~b0!jkI!p40F1BS6{&##dLqJA*+#$ZM|7vY1=2SI6Up7=UT#Yvg>cYzQCr#Map}GKHE3SKIGsMD$fM$bG+l+*vEZiT|5Ph-Al6BH-j}c||p?nD{wJ8Uu1X^^$9R#J0#4Blk&tt8DBb;<=r2A-a8#!c*ZLQZhZ8V=x;F`A||^!!XTP91=p21X3>Qu16Xg2E*f@)fbUg{i3@<{$d#oROGbcuv}*jC4;YpAup~rB~xy45c4m=)ko`QV#~Oww8k33OARs;MM(hy!!B;7%Gg`O{RM-bx#)(#j!qub0vxU4Z-~xXw&kxsQre9cSCZgl60XR8tSz6n#P}^be$%&2@U!lP+Ek&`*KL;*w*Fk_$nTH})Q(4Pc+(-+yHw8kav}xrqO;}4A7WBG){~vyN%UnHfYq4xAzHPyX=^eq$V69;@sgLO1I}!1wB)OgjMS0|7Nqat4*LS#pA%=^UxEWH@kH;lsOAV*wHx>~M}FB#N0@l`JsKQ(uh$N9qn1n}^V?@+6DuiO<AmbQ>=7eQ1Qe1w$hHlFF;1Sj9rgK@3{n`6+ceNFhBOI~31KIIvFwryz+i2z6o*Q{!}#|Q)zEi?ZsPQhvUU5abdN{~=jJNo$+^z`GPa`dpHRQB)0nu1XZ^NBcNi`1s>|Glo5Pz}LJZgKeCv*-A7?jEFEa;eC=B^1imgj~f<SeJnG^O9L%1RF$vo%`xU?)W_Pq{nh*JwNxS@aQf&2$bfx*HKi-aOEWg6C1csBv7E0N613{i@tme|!WKr)6d&}=Lg3eY}A@S@-fG!Syx2Vhad`mZ8h1aivCiW=+*wZ6aDhkgY9@#q@^Q`i(4rORsERg_{;PMG_m9;zqqbG{7RLIkvC43Ku=0U^?D6B_KcUw&>|Bkw?(?V%o+#u6sZJzCt-rs2liT*t7mK@`8PJj^(Xe^y@BQAeqtO&8797~tj`2nU;-E1Ivl?Q-7dVtA{PKQ(#NXx*p@R=eexw6kqemiLYl(@(tQ8wHPXcOgA05_}1a<~_O_GQ89+o-`&L+S}i>{EOW()piui3Ngqh`QHQ%)N9jGO>nHTeeBW7hY#}uE%?5VUsLEZbRVyP9N6G<1n&k$MRFR)!7x8bfvrsb-g7-ZX$)nqx3C5tC^fEJ9NK@ad;*L^Ipx`^CJX0(wcGRME<#%<ZE3iboTHappww)qsUe?Y@lrFDA|uCRLB4(BJpL!hDo0qzL#1W+DgZ`a?HL@eLB~VmsmMwS842vr^BC2ieB8Sj!UL_~1uAt2<dji|#+W~?Q-{yPS%Oa3sad3T^xF>CmgsGzmznUaG|CVJG5V^qPi>}!(?b!=0E(S|^%}%6DD?>vit(WV&87iGr|`EIdPrf_+Z%^-OOYl#F{t$7E!N?^;i$bM3Xm3&@xe)Vw_gU0fBB(|uCRKOT#+%{VNK!L<Eb=q0V$$gNVk0c<wGRusA2HmfNtgz_~S_l?QiYiX(EhMKWfcR1(2KKZ#QJKoGxC)9Uter$owXF_Fa;YbzKi?OtyFAW)~YG5cBds`0xv)uf4Nk9nNUP-C5eJ^PuSRJ4&SNJ)t&NU>Jks8-OabOUAS#@`RQvfnT$HhyEZzNh5uym2mmg8>x_J(G=h8{f5YHr-XIQ^MM=Q2`P|1!GdRP_|i}Bd#Oe|?qt<dF6k^ge=<V!O`;r^K)W212jK_8Z;Jj7Xqy6qDJX~nDsqhwZ9d@7h#Sd+*K<Z5%2n{qUQ@SBp;We5&LB&S>GP)t&4$Y!<Jw9pRt>p<bc-ECDx^bk%nvhue(>($5KDq+Pmc@|)S#0v5I9!11*0vPIje?*0{O6YCk6iwA<pY6g>@9!15#XWA`W33sP7<!C7q@C1Oo8R4XC6w<^KU4zy^HZO4<xS{_o1rcV>aM=G9^iBxtT?o#pcwzX=YyyU<313NY?$UCqYNNby7O*L>ZEx>m5<Fzm^6<PM@5NiwZ~wOY^3v_u5EMFOfR6*H1S#3cbS4nbvlJeZ5Xva1bpfn89MyS^{?*1#O54e$zT+aLH)8mWCd7+}_G%%>}Tr&$htHwFn*uPMO`gOF?s-c00tFtSIHTuOET-y_}sTYtl;5nq}LwthHyw)-{l57aMh&SWGZ$CK$T_P^D7f`{M_WpC05zOCzs^qc_LOGm=J{!l2*P_YkYN&PTPR)m2sSm~^+%m$VCVLO#b4`xCjj<V0i9Q7zMH^M`L>}O1S6Q&$Oi%gv)<aR3WP(8Ae!!Pv&$3KXvMNe^><k4p-k9tScN;apuhzwa4`-GqlzX%X@H5+!#*v|BrDwKP^^-d-|cA|&5JFl3K&tor;{ER{p0uUVD`lW8(%A*v{vuBrHuzUR#1!ZZ~A!OIKLN~D%%+*6JaM?!l&$GA#p$?(I0)Au>4v6$>Z~4x`Xij<NZ_j%?X0$FYfQAW{GgW@_j#IofqX0xcvFix_m7C>iJls6uJ)%Az^dOI8*9FSS=t|wcIrj`3!xIG}P0=p-DOvO-9VQm8e^xGnwHZAF*2o}&%$aBK8a*kzMBek<eqPd&dACv#l9?eZC`VI1tA6}1j9v_+6`T_*e?WX<l#_cG6iWw^)8bmdfR4$$ihU8=dn;)&KYJ1m;Q7p0UY&W~yS^;Q?G>_Vri+9yPq*6~$f*Uv`yRQ~&->itgQA_5Qm05r&k*{?WlmI(XU25|cRh5HwayF<gVb=xU=hF5qD16>p)2aKP$z4a=5_XjQ*8p%TcL?`hzDFog>5RcLuT0L#+uHA?hn^Xt<<>$77BX&X($1lI5`Fb-x)$5@YpYonoS9y_BJNuY&zsi{nCV7c_%I;v@@hZzoPUyEkpjZvw@l)>KKht^Jx;qTMmztH0)a0YBY>&f=K4$>@h(7z?;At;$;i`b3gJx!i4i{MAmua<!UO(K@H_38d2>cXPWA?6?wGw3291!YEila1WZ)Xb+<i8Y>}zIr|@EM)$A4yTIiN#)Z+1`-ooFse6$v>^0wjLK6X2B*G7j+H#E5i4nc;9!~{X`bYk2^tcvTM)Gb`%9xd@*Rbeqd9_5x%83`bwwfa@aoMl|BYb9k;j1UmTUM<PgPcW-lFaxY!w~&-jiyDB!csZqjfEH^62Zmm?0PAk0$=}U6<GB61sx5UX&H?qAe6#3wICXC-c?K$xb=X1xM8b6;oj>vysP(%E6iDnP+TFn&BD)0;h=;34M(Lbef(?^zG_k8Xb#a%Ag!vzIhAadsmYG-r^IUmPZuOLjE?9==ORoZL+e(=YdUj!)6bX_5a?ME++!y9Y4h>VQ&)0CH(MeTZ2O-3mri(K(^CQv7-eoT`1(f*Nv$Pj@Tf;o<CrY2T%6@a5Nfcbh%Ywd`j4Y3rLrxzNGfn2|S>xI|Lz|NO2I8NfHf+YOsy=87RWexdt(W2=q#`Kb0R?ZzooQNOiIOxktOLfnI3muju?HLxM7qu*QN19ecfXmA<egHPuT>6+gFF;`4|142DmX2}dRWMG5TqS-CxTcAew!#yJ5eT`!4mY3k^@1Tfq=s>M2v4_*dd`>m4+8gxJNDk*r}Q`#n$D!vScLGij28Vl=$7W-=qhyc&@RnYAwgP(-K;QKP_uds4<Jh$SyH$Z>auq)M*u@Gz7x@3}cfH01vJI3ihD+goW$f9hD^dw%_bq;_<9nHdD*)<dv1nW}J+^N?kKT#|)7^17Y_SJL}0UD^`3pJwUY)m4GzocMjFXSju6BAET3BGH1$|W@0;#K^>y#!mKWkQZHo%K0xgjg{V#!S(f;M&Uvf#Md;^ncgK+*aH*V7Irlqz=_D@o*Ti+hy*(|_sEs<$BXvr|=kb@x3HVf~6&NGt|1kn<Ad137<PnbA<sf+SE2>mN`0yD6XfDD@3XYg`WUynYf&wfw14X)6w?-jGnTPBtD3zC{(3d)E+nwI%Y%Mm`a|#SxEv0`5_w{z-fol29vXDzU50*6$O%SpZbYVDzl3K$ImO-pEfxb~9u_tYlaTT6N(mSHjUT@9r25ud%l_sJy8ox!1LR8w~ixNOZqaqfR_o=HKRfH6sZb*qm5}(<*#(BJpaLGvy2N;$da8Z^=O0%W4y&G>qL##BKes?9S_(700sPz)^oskG?hJR-YrLCntLy6mv!5r+yho1D?%>vSsW<aGGr*xMgQ$4@Toas|i!z#Ed1lCQ+K1h9wCx`t8cB!CVvm7ywHgK8&DlYP_)}`o`|6we7O(UE_d*{fgd&z>87Aw-LAac4mJHKkGv+{Uk3Y7&|3FL-If_Ub4$}5Jewl!48Gd?7&S7}urX)@vUFTmkSEb{yEww!z;L6-{LAT|%X;M&sTwK>>{pLdtAh@cHq{!FHcqk?G+d>41qD#c$gC;FGem5G3~A8u1K#G2O4qbmrYA(w~=<_-<Mm#{lXtWJiVG9^+BA~S@a^oUXQ)vAi04OH9O*bZp_Z%-eN?<c9VAUz4K`WGnXvGmi8y=&A;oM99!aYQUm$U7jA@-6H9Sdu`n;NTl|3Wfo?iG~`k0LIlrc#=RPfG%=ry{JeILJbpllw2=9I}W2~m|J^09MmhgxX98Pc5PW`R5@sR7Y&3ik1Uju1QmeG0OJ<BVhqRymuEkqX(x!aa0Jp^1s_DJbD5`7N<nBhj)9rvjFs|Su5meqsTEv5?)H#;mI_5^99mi<>kAK!T)Ml^w2N?5Z6EDInBab2@dz8(lu6D9lwQSiR4;RH&Uw*M&L=!)CW8RoSM;7x)hKD>S&bjq=E(%ujQ;-;D?HEEX)HnLR_z>P`vzw4OyB^gcHxb!VU3$A2db5}50dNl2XIGqWJa`~t_kAX6gL*1ck**-L=cGgFqCZ*VZfCSynnq+KI!Q{U#}1)Zitnuz#hQ^2ZG&#;E5kyzHmE71apu8&3yi7re7&$50Jg@uY1#dX$LPodj)P$TdTJoBuD4dox2uIc3D8ckHPM`o<)X)FkKb>7HIv@7_Pv2wfzDtvV%sc*BysQM%i6C^$E$AyLA%RbAgPo4UIx`w*5}~z5wvlTXwkp8rvaej-@wizM|d4OTbms((;O<8C|wpNVkTa6_u(ECyuk-MD~2*u~7U2A?#ND(sRS?i2KWip*g|oqY~VFs5wYDLz?Ne8*o&3bs|zx$a;i#g*At3pn{xgv+XOMOixIuFdK@z<*@;A(Z3~wF;`25oz}{dFYSG><TJd)R`Su0$Zcr-ak5g^E?w7n%{wP6SdqA&ROdVO`4&=XOhd9F%v}ejH+fOa-3Ewgvs9Dfu|SaH)rwd9y`v0=30^?}+mBde<CGo@0OIJHmY}Q`{fFuRG259>u-^xDK?wwqs!^h(BEL6ICchcJq@Q}(R9WHk!(Tzo<;t90=?f0CkFLV?D@B)zI!7w=kpvRFEJ3(Y8(<a>i`;hTz1A4I|Is-dX#$8}rAdTn{Bav`kz8V!3sDZ8i`r(Ybv_)16OpFHRiKkqm!j4+V>aAT1p~F>8U!#woBQnEFD$up<tucrzFZs6=1UlQ^Sot<Fq%*dQV16yr4miq(!$y59}C~auBm)cEdhY(qpk@@#m>VqgY$Om25oha>T2RKzR@f#J`HlNVVU1MI-wo+!gBHk%uXcpu>*6wA{On*h;r7Z=)T8=EdY{%3JoqqT)dU&T=<t(YfY(~2OC@^pK-ckfK4{6)M3nQ`A<#_t+SI4u1AVDPY7h#$K#Iz^E})L&dwrz&A(Zx@CnYPvEYf}3#e&l`8BWH@V9Rg0)P?P#+zo$q5RkI=f&2KRgulozFxDLK*yL#Hp|>DLlg-W31T3c4{xQa1@wRkb~UR}x)>W|whKX?EHxi{z{h=9E?H^??@ZOVjc@&!f>*N4=UN53i_@^%cY=323J*g_Kq+7{bZR+M4x|0bF@A5hR=tvc#_FaA9SW|d$ge?sQ;?xv6?W5QT&uKAs2I6vitNJZB0aEd7bRj?C-UU9oN!=&{0u_`P-arick@s*9gUn@f+N|z^}Q(1Z6c?qSc<+`6P^-s_2g@r4OG;nheuCpHVc7oc=_uizY4AB=5Hn&;~!*<RZaLl0<7uAp6v|>apY$i;v^9I&x8}yhcKb0ovnN5C{SPlu%tYvFNPHGV1FTIub{4xN`JU$bJyJ49?_5)(vooRtU1vp?$x5TPWBSR=vHZ{*2A+k6KO-bNRQ*GX4(QBzw6YS2PW4tSrU#4mn01se{_4i0(@GKK>P<)e`zvo@q_<-PjJ9S{P~muNJzl_y}G_cXBInL*Y*VSIgX6A=^Cmv#+`SnGh8}7rlbbC1Mejf5`#F!Bo8rr9V%NpR^d<%JQ_JwYd@y2T&A$p$mLKIe?AZs>n*hABs_ZF{5)H3`_B|}fg_??phbcw;2}OlB>mQKWd>oPid7g=fZBal^2=3256Nm+I|{XYxirC_J51uB5U3Uv&TuubQ|y3<BNk<#EwI2TNKh5xE9I^c$H|!tqwrc`P(Ihml#0|r%jnFej|xil*L6r2h$>7DGUGZxvIz{(HFV>MwwN^sWNVrHV!t_aNyM8cOaK5T4W5wUDd5_{Am#4uD9^q|nGN=cs61ZpI9yY-S9QGP3RoN-W&-7QMn@3Pa7llJ^?Qs>AQ{bxT(Zo0*~Z?yFE^Q;PRQyWEk~*%GagG?LUxV_EX@}ve)4<O34ejl^q3CIQ-X8(SdVYwfR!ZFYE*MbRp6g?{p@Wi98@=AqxpE`acP&Fu;sa>4Ptk><O)*U+WmB^vn2z7hbf4=0=aV9Kkx03MM2;Ndd|4UNZZ1Q<9J1@V?HKT-ojAMmKiN6-P8+#0lUxKTMegbHrcGran_h%goSqOM60?*{c(RL$dK4nc-{jBsTG7fGD#*JGOkixlpUFelFGvmG&II`G8o^$#viFH26z^k&p-KoCe+~23F@2jK?zo!oj09mOyKTD@gJ*r2BLV#tEg*t7tl8t)lE>%OSyE6g5hZ1V*A1|FShgEzTE4#9Q;B)rzp~XjoRVJr*A+69`s(kH*6Pa&h4n<d_W+y7SH}6Q6VJ1z0kY|oT{XjpNw}xhEy|uh=<$eGy%_BF9lJAsB>*g9(q=Be#durB`)=8f1unRm9xZIdh(tm0a&V&@vrrj*tx*@x&>@XhM`ikuBT}rs(%v8Ql2QcDp_d`J%(Px<TGFgoWs_o9?sxSs8x|DuMxhZ8Z+{yNoD7TLh^GbUbm~Q>lY3Q6ySidRD^<xDzO3)bHfrQKd<V*aCedgfkN+793wWfY?qIGrH-bvHvL!=fhKlXCG*I(B}!D{$Yn&6ladj8-tg-*MXk2%yJpM57EoHaGyj%-W3<+r%BVBaYhXmq!C{htcuJTs-NeNm1dg|ZF8vg4zFx;OxRg8a3@Xye!)PN?t@HR*eebdKI|S_FxrE2BJWO;FMZtDpqqj@cNt2a83j*2rNW>Xu1Hl~DJDKZpJIter;)UhX(E<?$08kQ9b#^@SJ4_fxE0n;felAUxU!-LKAnuamdkus~^?UwjuKa5#6C$>U-;*2{sgerM`DqtbN~OSm&WQR<Cl6PL^CQlcb1t<rwAw`ruF7e=yqAi~yf~x&)m{RR;vU-x9r=;~LeCe_w{$2|Y3$P#5nh8WO0IXF%<Nb4s1Q0-omFxho6KcZQ2vq*s-T>fmrO^m1CX>sYJ*?5KE+TnAZmKtu*K7R8p3zUkj$|pYkg_nLb5?B;lm<Ww_0Bo?LU6?VMKnK=7fPFyNC~L0)v>8ho(Y?l3W-yAG`-yshc=iVsXH>c3jV88qgOtjgC(@N>uDPkmde0Rie;3L>EC(tov&ef(>A<__7wR4l!t;N<kcOHQRi6pesAiPv@$c$FN}x7fTRtrZ*d>hWaQFm6Hh^xKKLSnA%|q`$56et8tf4#S1W4)(fG;Nm4;<ZcF(u!o;z~X=_xP9O}U%-jZWL?3x_`dsv=o@y5ng(!g8DCdc1fYc#Y-%*g@N+qfaX#iS$+L-{+O!X-mvOj!vtnpvfuYV~`>N;O`Esn*>F4ZT+k_J=&QKqE%Z{EYRq8Bu$liVzp-fA#p7^AMMy&u}V~xGFS^F&zFYeqn_poX8Gd!|kvq@}Ofp`LW|blUJj6RW+fyP|Ebb46(4pqj8ua3_=KiuiwV0y!jF1kXqg0ShNwvuokuzOw%qu^8S^V{Dj!_hlu4L_&LV0t1zgACwASk;%2kC`9p9%4y~d|akT$@P6sDyc=X4BY{{C%0WPEhlQ<0V6zdoHi<LECa{xvh{o))|+ofx<s|przDsj24$~R#Ex#JAI`{2FEt>tkXnS|p_`Y9ZVCPb@gKjI?#eQ#($Decgwb*91J2@9r`B72Jii&O`qlZSTt?!wrBP=FGYMbUhj+TDlVO9k%?vI}kM(#P|4N~&TDOxojP4pzVe3g6thw$rzuWqfN)4xc^!xJCdbk97?-0W~$?)&Z)M<OVemOVY`#fcGKiFa6_TY$kt)X{36Bdx)YOLEH+&d07NMk)Bc1(O>xdOf0y?zw^q#E=ei6O-zYp<UfT1uI_c2g_0{Hz=nHl=whYP51^T%ds~PYJm8HRJnF1gF1Qe7k!4Q+d-BmjvxAewPl9oQy!nx8C={_5_7=PhC(Rl?b_$@5*BRVHtEtZN#Xa@5bhqolvXK#iF>D%3031<uLR@z+)E>eMjGv%&JV6%^Lu`0>pCat+4ob#n=sdq0DUdOR=*+`GrF0S;%&OiJ_+=|B#KLobH{%LJO|U2L!Tt-k86_Vh9x7nG!F$hcZ-D>T9fGR23A%F@?i0SJpUAuF&D}l=fq&fV^bFJRe>C;-uZ{bz!Cyq(tf$;c<`n4VQ?Q$T4B6m{atWel4kAE!zz4p7g$U9RzKmrFsFX<TGw-O-oV-=w*7k0#xN-ymEwLKBD1&#G1uBQzAo`&|odQ=|eH~|EQtcKMAD@u2JqpO}&Ji3g4#@VTRHoUc3nv9_iT|8ZFEf-;%gtHag7VlfO;HIM!g`yei)!00tIv6DY0_6ve3jyY2wiXJdyy3bKOoWp7u8+@OoRlBe>mjHh@NE}61UMR(5P@29!Rp;ef4aZ7yqdu)h#{Hs6XQ+gCEHYT8@e38>%s{+M|g&FNO4H$Fy-D_$peDVJefY<UJP`iA^&6RIUd2xO5Uanw*IA$I+c)Ysh#k*?>UM8<XU{((KL;|BE>}wTEEs!BAUXG}WpQe8z{qx6p!h^f0qQqgFkA-9P|(mQE3ilm)t&h32xo_6NobP)3Qk!GOZOUWwFv6&eLegziOPT=LFGKek!gOW=yI!jsE`VUa%a6<~jBHjB~{JvKi7_3<*2p=ku8Eye)4TFB^$tu#ML=bHGn8nSO5Hx1Zh0o(#f9a%a2fU4$A(zsVq#{p5uIt}0u&Cv#V0GNw-!Q86L1N`HWje%TYNw?HEJ>WhyjW>s{6UjcZxS2$zgbEeM0F9AkVkf6DN{4W$Gz6?!0<N<$9wm-jPkPCl-Hif3>MIAa?;EL7oEGErHCj|bX&}i24!rC#o9Y|MiJ0V2$vfj|T4`?vU#Nx!%_Y%{rR7+LPX!_K?^G)Y{ZkC#$ikEZ9=0`D7Gs)hGo}w^#a?|W3O<KwViSE$x*-WJgER`1KhDc4EnC$(4wEECX+AYW9?N&xGOong3y(B3N0UiW(8%iSa<Ooi(~I9zp7*-~FIf{9FXgd_w{)hX5L*^BzoS0y`nfy^)&Hc)reBWM{&>+|V|ZSsrrJXCc2=&zJ=&o2Bro|0IPzj!n@b87yCEYRmzDkgsYISgB!nnENH{Q8SB4Fke^9{O6I#p9695f{tPgNR3PnzRnw(F%*{S2Fp7rVuhT}Oo=sPv${aVYiha|8CQV$G;nZ&#%PT(L@8@Qo;RMS7+jZ;ium5ahF`n1poK+KSL@4n^j<x#poo}~xkfZ(9|TrK=$Mu(Jqw-(teR@Okys#ob1_0)|cAGb7%wMGdXYYVVwsYj!I9%cjW*Xo(ES`cH7JYs|CuApx6*yimE^Y%q(x#StESd^gL>-QAdnx1(@%T45H$q>6|IwP9wMa(2p9jQ9Hby^M3My>XYd_P^3Oe2;wWX6~rD`XZFq|2p6&KDFr`ObHij!JJd5E4?T(%3dfrY1subI>()>ub`HOq%OLk99^`!*wvSM%aR=Mm5rKNgcm0UAh~A5x$wtU=ciWiGv+PE(BsJ$o0k2(oGOa>TE4u0G=Cetl6=oWm#~7>fG@@!lSi`_)ff;Tl7#p@*@uDp%JVQ^*+C=$(hy80+;TG2qWYyd3>pU^M`>GDG^sVQ<ZH#)FfXK9&azZESAsJfmv%Mxb|>Bmz9ro<bO!+q%uXN+1jo3*;#Cgo*T7;>mY>(kFxl67ug)dXRs2{HoM{@FhSB(qSBb;B~X=eJmC4C0OVqf8-azN&;ca#Rvtp|;MBSIL9u<yntNV_{2i|ZZ$&w8Y=gTtZ+Hak`l>XDT_1!`m##z-Xv=!Gf$O-z)>0`&UX2%wVbQ{aD^D9*lU`I!AjqZt)eKPx>@0XS`vo{&6ZGp(vq)mVJG4aILS201c~Q3A>qPwAt~dsjg*Z%FCqzTF@*W=XxlxO<xt%mBdpLZvktcM05;!{OS(?`?O<BjalOIRW2hIBuPVSl_HCEb?T^)?Fe>iCYt6nX4TZST6Vm}#+u<zA6$m&ZPmR`AQfW{L&Qrx@x<Kj`KJf3$Q>Od^gd(Y%=jC39FYi$S_lzhaf%*Ay^tg`!>zAL|Fq16rUydjiTt}Ym&&Hzm8ESd`Fl@^E0s*UOL%lu>_YRJqMGs+*uLkWCTlvCmV<%z=KFhxNvP4|yXO;xEwHQY+caA;4;mI{&-IzR7*qfvRJ0eSDM=gvkPLaEweNQh<3d{$$WU(r$MEOJM%aq&yTU?H#<{69b0h4`@XaN*ttg&W3dsz5;0R1cPj*7qM*vY{T3gx($!pXVWle7vIQ1A`vrRTL~(F%O}rC*%}s=Vw5ny7OuDjj@(EXN*MxPpOI4+61k!ly<Asgcl`?%0v)8@yU7IipZ)Faorw-z-D&&8rYu7A*L}CHNzkVOHreHq?Q4~%!ulxamhRJk@7%IWiFCiQT}kb?+q&j1j`dH%~x>x1@4QFmj-56vWbk;)=J^2rtf@EWdlQVL^ao-y4ne~o0m3-`ZPT%@bf;3d$3-D#iH5i<^3X4Fg|1eXy@v8s`%j&r}yJ$)q12%o_Se1F8nOaWQlemVxDvbN+3vhAV)!u;@|`~nI#qlzG~GF43p4C0OVI%-FVFAIXd;xU`kYC`*5+QIPB4)*Dg4y+bB@wa0JA%tLBh!Ifh`uAUZraVxZs#!igzlG62XwDOkwC?;IY-XYxXKMf|&H3xuElyh>Or8Tq=Q9EO>|dO3AFAUtZ2`~7jwM5vqy2^;e*RGi(AqTS6}R1s|Bpp@n#l?qa`TIXR3z0EZzyqHl#{IrZU9<?I(!6{IJ7e03BFdfBHw*;t%)#3(ceVyE9V+ffbBftaADa*letF)UaF-J0wO8_;z1O$Ki4Z$hLfu{Mc3;<RtftCu(ng(g!PeRs&MkN@+QYJ(0KptBk3i2d%62vipKt~&$uEdNY+EaSa(x?&Ok(<F1R0)l>U`jqAW8#K?*;+Ob0t8FRb{AtWc6+dQR=JzH)C_RQ=qTo;9yo>}y(CU|?ZZ!+V@n!KiKm$;$NIwKNS`{!T4|Il<E>^Ds>sFC@LIn#T@jx|ebj`|@LeT>a?4?i;8y$G@Fi?(t=4F&jlyd10%ta!MqSP)i$^(|=|?{o6sOO~9aJ_50+XY%JyW~3b^OaUMwwGTd3XV#Cpd!HyZHY4Pl*NUk+oAqVrgQYOygyn^!CxQ@o3!=gpr*s$rl9aV$4)YTVQ?sFc<5Jf76-i*A_6(=I+A+`xfbi$Bi$ahQOxg@qd*(J@ZW=-ysA=E{JH{=v_@fBx;-w-3y_M5F>QYNzGi_fqx)j=9Rxt2m~L?!D2M}_6JxCcZXp`rH-%Ss9VAFh<)_3e^Cr`yjCU-LF=-{=CD^0Qj~b5Elu?mYE79<2kDgd)bY9VVuIQVzm1VUHjK`=`o@)4*bEi%V<il*44rVCM{6<yE#Zlw7s@de4Yw1ko2#Y!AkY1bgA>2X68!sk{2<Eywx@~jYgPWai%(npA4`~x*W#mfaY$SbzSYvh3KrQeA>J_#rsce?4qvE%tufwrC5=%UUC1`HseLl3(T$k66VmUsR-)Z}qqpp531B~wN-%{;OB7nz91qbZ!f=Ie26{>p!EQ0A!xk@bF@Bh7<_tAHI2`XjUbVz)_>ZCy2*~nJ%P9+|aY6=JAJH4LHtC%rx<X|91QaeWKPZ55@5AAJ_F0bQ)>rqn{AmMe+C4yD*>y4V@@+;((sJcr|CLOd3kXGV{vUV6#&)wWGNs5Gq1wx16%FdJBqy~B7%j)i3Q1mP*z)@HmxZmxWEAVcksWiVMNk?T6JxUa0mCoN2Y^?()Nnb5(phxzhz{hdh39!YJodV@h{K=F-IHZ40@GR|UU^!oMFtKzMf?8-zbeEqElb=uQ(;=*0k`R0)1<(^-tF;*Gt8q#z=#H)?Kd=O{_A_$-3mF8&s;Wj1#$wUug77e@KF&{udfd4QX9kk0I@y%g_Lc*;DwaXG^ikk)NA4P=07x-{_YA87>t-Zf27j{d*!qDMX1~6_n-7-EW_?gX<u7T`hMJ-9yDw!z4g5Ho_iRzbYjCxG&s+GQ!v0(b$?28Q60~f28q7ppFabJlvzzeU&Fb$6k*uHm3q)imd@axj%?!QVb3KQ;FiFbh17lXtWdSY$hCg)p7zZ4pVuTWf1jWWDgO+RQ8@OSMf8XwXe`Ku5V7(Zm%Nrl#qUV+w9l+e88EqYE-CZ-0WyBEF;vTLPzKh>pwKB-Hpf@_m+rM~&mqp{quH51aN+)!>hcW3)@aqYfIctPQ=K@5%<mxkh0BoVV95ZWp!1WD8vaL{d%wW>HFz_mN*`?*GELavE4{=Qtb@u|zZ*fu3;5mQa>!TQda{(;U1yHQ>B)TJvx{+M6?U<{=<@p^Fx>1wz8uW+1f70C>ul`HlHH%N>eDICne-f;NRQ*HeC{W{>#8#&B!+%YODSla&ebPOc~d-&DO`<Gsk@y`sLDqWhVph)+iNJt-LnYd=4fl^!QW{Gpi3aCGEPaWb9Hskzme95hl#VM#;SC+DgpDh0w-7OBC5F=O1wzhKxj8w2oU-8CT1V;XEughuF8AK11QjSb;{UViW@cH`(z;OytT*2WW{Ei1?HGpUVMX*Mh`da^F_qo141HBhLnleVbZ5yFao!UnX_~GE<`F)yC7i+Ew2p@#(y<+8a0yY#OvLD0#P%n_k0SyxR==IVj{*xu>)_}HyNiNY2UOr&{%I%hBp#<s6sd|{Vvfct9+oiB<h5oeQe2i6a={zNn#qpnSP1TD<KU;d2Vd`u(5iAgGPFysKf#HP|iin3QE&huw0@JT)Da}x)}j@%)9y3l{iUFs6f5dVt1zeG@!-JbMDlB+Q-Jo$;3*2h5&Uf5z{H&4-6gr4cHz9#T&vW?^O@EXyeW%xce`hxL7ZY>y5|}sX=<o-CX83GEvfP7WL&YI*-0KmEV4KKceNZJPWaD*SWzsh3|;}Ui84vruI#KQu5A}fZu@lj38!3ErEeC8?Mm{SRN;i$pn+&<sFjybfX--x*~HW%R7OHhN)$7S)^R5z{feS<ZF)ik0rR5!z}t648n<Q?pz;$NWZ4pDEfXz94Etgpnb&>fJ~iylyMW)*~b4PM(RtK8yxhT<%Sr=14NjlGZeiE;`W!9o3ZjQyG?S<6cCqr>D)DNs*|{iH?J~eL)_bXEK4RI(a4u%qSzC+i5hv>3l92eeCVZ=N<1nkL&J5G5dsE-kE8gMkeY-~dKBgBR(PT?z`$!tVrX4aT@F*bTte#p7{n_HFH?-z9GKEIFXSu*p`&pJq$^rVo7+3aTpzT^sw{?b(cKVy9t*<|mZ|7~JxHU6iQ0s0RqIpl(P-j84d*(@^B?2g{45ChLdOUYaw4jwxbfNWsJVgIiYNjFR*t(SicVJlfBiFZCooM-C7|BOA<}&(=Eeqfel@8>Au^ESiZpp^*9A^nR9^|o1kD+p1(WPdZrtK2?cgpk->37Um*Y>7nm}Y?-LQ$xf@Te?WOq+=+wJCyM$1%r&qgW*LtC4{9Btv2$Ekte?}}Lh|HcJ+?~gNhC?4J&lSu{)ZSvglgJL5O{0#oCQ)^ss$OLYq@Egdzpc1z$p@kUr7;`1La(u9Z=YoKKE|DOYy)jR+c8Kc*?%XMqYz0^m20Rh%9S4mrnwlVPle>)IIArFR>%#z<{Vx4}Y(^fAfYfu+OucOIS`@YzlxF;COFU78uHgzH=lP63rpDlGbw+@=AU=EnyOcM#5GFG+voR~|3O1xobGL)9dq0P9L12YjQA>qV>~1K<LNDFNAz^H1RbyrqNa#5Y@2jN!Qp+7B7dmO0^#)YEq1^}$<DTe0#2N!iQlx=nX-54rCNV-2G%IjOT$hPHJX7aGwQl0H)2`i_jqf|R)g&``fFOERXc(s<GV#~vGvU%OeP)Yen7;cCX8kU-yrBHo(WZ?A(XB1|m|)AFqw0t}T4VK{%7=gJlVp&~?}@ctF7JigF5Z??_K%%u@w^mG)x1td3@xF@Rb@|+FQcmBI8m)tQSYN=ol>lz{bo=|6&kDgL0O9u-q5rFsv4h3LfNQ+EYDzsW?kBWI0%9Ppy!l=1+|Qh-PO{+=%}4bOBP>Rb;hEBtTL<#0#GH}bLW{4=J%jAjqM;lUDHBLZeQ(eIIGOrcqGfntLdP<RaesVGHz?Hg^n&w|0Q-57tY*~kNU4hpAbD?rl)kP`rfpzY!5&_z3I+$D3kWeuqe`pzQwrNs;)|*abKU7)!pe>pKkiJrUjB#W0F3iS@R~0$M<(u{*<u!3~qFfpMs5<16Xa<a?#~m{2~Nn?Do>q*D|4J!|W3cZ3-&o7D-7r(2?1@DNORr^R|x1KUm+&YX2bNzhbr)ku<5))}0x<SE%KIxlGe?5&*eD&JC47a6&Op{JEQPj^BkOjpD8d^lNV<x=f@ZDdn~tMMBiF#6r#Nmz++4N`B0!yCslIE@725x_Si<D%qxS%A$lrHCE}uJs2DFAZd6C9}*RUlpMs;45cuFmL5*LC14GQd~5;3;c;N=hS90<k5)}Ai%9vVL;4sV8h60zC+>FS!ghrzT>q9#oC%=aYVh&-awIau@tX%s^bvE-8rxw*hetrbE9p3KfXgGPfD2ofDAYf+aN~t&R~{*<wFaNDn1%XszkIpRY8!^v%Vzh;ra&_!Rn*%2GP<N1fz<3=1$QKqjbrO9GWma{>}a%5loqedG$2n^v)}DiM>8T^5Qc6P#bl34jm5=419=L`@M$J96{IP>zF7)Hn8n+a98{Lh-d`HkI&_VqIKcV37yQK_64-fSu_J9NY+{*MuM7SkoH>;zGbyqXSt2itEZM}077<pg#2*~3atNyoV)6e(Ujnj}OqOp#l%Vq>S5-1r1+s*F5g2yzj;d;6TvEoT4TH$bUQrC*DmuwfMK6?rVluIYK~=V=WDS=3k%hkHxBN@pLv>ZCqDp6mbu!NJ>ZEp=7sUVoFhTA-Rs2Eh<9Tr9SsJ|nWmzJjmpuhZ`_(ub*nkx*7$;Dk&}d15tHq$T2*l<9hJQ63crLK^H<`gsnZ+3=37QjJyW)+6vOo(7ZNu6${Z-Ql$z6x5EpOgR6;&9|pGhKZ6}k>9V3)VU^Dyy)xw>Qpl1!J0ZiB=S&d3C#bj<UI=%^kR673*kg@he~Ef))1c^$e!BD38djF-ZQ*<8wHS{_*%X-^(N90fEKug;&hLi`yB7p6r4<T{}BY)U0%7@8??XCDyjC3*)L2^edeP?<Mj$t{7lIS8Cw$%Y<OR?!se5anSuw!nM-N{Vn&73qCHNkQ@JLqMb%K|ZuSSseb~3%+qteq&;<5io`RJmSu{)iJ^aV^0^(jnUo@D|$b81yc(zH8qdOU%^jN8nwIHU&bd`)yw!s=k^LXj|aH+Q43iVRlcZDs$fCggdKZVzdDb_De!8Y0oOaObCW6nkqO&nBE$<VXC*V{ZV;F=soSY?i2Lt+io=+d+pqLk)J@<5?>|i73e6=x{0BDJcEp6Aja_4M5YU$OWB%l~#O8^Ft~99ZL7$?g$aa8e_w?Ns%WqT)RtPFo(Ol|fA%fgiuJv!#p>7+0FAD*`D>A>S4lCovvKHHlxdO4$v7f;vCL8olzGqX$qx5zkA8t^2-{}aY+CL!KP{2m_t1T~bD{n`VBbg>Fh^`lJubjieRxlFP8En29*YwmVfTdjfm&vEA&f6uQ=!7!x-}!@dSHeK2t+X@2N!mTk=tnP3W$}Q}AfOo@ES+yBWhqj{A)o`F8a?3>>Yr9hrILPds3o=}U-PIA?4Kb<?m(XWS8fFa&`pg)K@9gKb#vltFvY?!azku*;}nVohK%?vzZ<&w#6qBh7>Xg;9DvFX^?LaV>xhCUYRX<k|8j&F0+@1pSjh<cOZF>;@6uL&%T)x@(SaD)+(!?Fh$?A^g&uHa6PA4-#~cNYrToe67Y1p`)IaU3{Zf7Ri4nxJi4k(QpVJe$JjVsr=xlf{J4lEftilhKdtUn1=Hno9BqF$!fbz((fMQMEM%r1bK1|k}3%3uJ1*1$GonlK`@6o_Azt-wmFIiGm&wg{t?J$-y8T<4sFO}OHB@fhW)^4u}S>tO}5&VRxpu9~ILF{@zV|z0p*i=YY*ku7|XmyWOq#O3<3393-W}&4aSHv{-w-YQzfj|X=^YP+@?omA3hL#{t4CAr!<SnUP8EbYzY+^5=+gh>^596Hf+WWU?GI8k9%~YY6KoJ^y9U=;k28=e}NpQ{7gd;aHiXxP%09y`s_MI@ug?F$RI0Q?6q}`_UCbdJQ5P)Ou<fJ*AwtVuzHIsXDj=?1GH6fjId_=Y4n*xe}sagOQ!>75)ELK(C{{$BcZJAGiIQRX7IC;q&%j(b?x$XQc>PX6d9<3?&&D>?DYX{tN|HfMwrnN4!{wBqeP9Qu)I;=vxt7?S`=cHa<RTMYntBn(_Jc@NZMag5Rg=RD=n$WZYCURRjHz6#7A?pI1u>Bm1Ajnvz<Qwg4!j%*_0|^v=353=N8FxNj1!<EYkDMdoMF(;k)0FQwi;Uq;)w(i5h5IVH+5!#=X9B;<<Kv|ujS14aW%L=OYAm>x#;BLHQGs^KaQOA^XgbHv1I)RlMO<RIS*qmCDtNB^cBdp!PGFYJb?`TR>7%+b&$vcGoW7T1@MXoao+QvkHOmY{t_pF)Vf|(KJWl$8<8|M{0iE%mlO~j6(B1tS74!Rwh(6TZgwLH$2XPf#>$9+mR~GhWxX@?1-9*A+by+dth5$kR5OgEG=a)riZUCTP2#HNFP>T(fS;eRs0~Z}YiMV88AciNT+xo~S#atAlow87RW{Kb+ChyH#K&Tmj>*O(unuQmWmiP@Ps|RZKDRwQ~tLpLyth8#`d>^<eG0SRiwf|p%-8M%kP)-SOSA6aFt0QwFvmTR3{0Bb73!*Hcpnc<!3##?V&urg9ZhBJ`4TQ{+7=9lr8vID@EyCe{L^mU)`0TD3>AKB8<dcj>M%0Ge)0`S{EMY_uE|W8xXwEqAiZ=#@R}`m&{_Q*z9n8Zy1!9E@^~S!yO6p_+-yX{h_xRpdzhNbf0uS?E`!!*j5v5oW>Wkkc`AV}?95IY-HJWv(`IN^*Ol4ZB8EY&29%+$KFHrK4$EqwM9W!QfNk>^%L!~Jc_4D&a;ICiCS?AYdGIAwZ*o>m{!7k~qX@*?V#AAupLZP6AZK3#<H8OG(^4jsZgXA3*K-_KiMbIOiJ9u%&w8T)L{vbl33^m=a1|^FS0C*bdKy>Xrv_#ok9|q;OUl>icaB+rQf*Zqzhg5#Wc8Uqkbbv>dFdmoS${G0USS_S%DBxVSNcHLlK-8xP{LerI_g^`C&0HAi(q8(ybJLybgg5VB?j)Aq_Cg~l>Z`-vIYKG^q*U0<1ovg)OzQP<FCS9f_i_&GEgq-pdo5P!_qTJ8Jz=u@5`KQD#E%tYB=hL)Pta{qr1qu}$6bjM-?FccKPfh2t+q2UG2GxqDv5b9tvJn^<FNWpRF&301=HL!$9q=^P#oMoB}yrohGm`6!l9bnAK=Gjej5rl&e#W5q$_dS0g>FI?AShbwJ$VbRx!qa2VkgP^~+`9p@I1fE2)R>`wX13q#g5A0LMwb19P_j638}L#QZ-?@qMtLgOQ8h33H1Q1&2_zroiAr<wY09u!0Ig9Ci2!_*2-kj&~yrY+sIcxkz&iYJ~UF(Z#duq*?;lg3V0ldzJB@u4wKDKie%?fD(8gY8a$iJ7~3$b1|on!wGTSJa(QLd_k>;-ixH_-*;?ZkK+=iMzqtlkX(fYoqJ*_Ny0dsD2Zn}hn2h3$P1@s(YlcySRZO4q)ksFBGSe#&cNU#RW5Xq#C(trch1UKO<&j+u$dI#PQVf5zZL7|XgsCj*wRu?V&<f|NOsFEE?cL+4g4Bqe;*MU-{{M_31~*O5RL(%m>Je`gs{<!EKf)^hGO-21;*<Zsnfg;N1MUwu9`%aV43BUK8)>E!4P9)1s0a2W^dX{oZto<Z&0zx*N>`C8;LohI#>`2ea@Cm1)=B3or<l6?QZhbF9M?k=&Y=AK7O!p!g*QPWJkEhs8UU-JlQ;d0dEJ$57aa;Tn$v8mCf`76K%>PxE6Z35h-JLroS=lulr=6)n+m;Y}W%+GD(0iR83;C-XkjY1vFa5ppyM$eOM6nQ6HjuJT5ZW7j3W~hTls4yz<9xdEq&9;u@rrCFm|}G3=aGdg+8WNqhbi(bb}p5D_kRvnt$x)+i!MAhxo~hkPKFY>>$e9XQ0=%ZX=0x})dL*<ME?<==#+WM$6mdlw)xm+nJwv~J1ipL@|70Xntxuz&;mLaj?D8bB-SXO+Yh3^)t=UViO6WHT(g)LjlnG>YjCmv4u)oH!L*JjzRZ%dWiA*Xj<I(psLWT^z$Lf=((W2h-WfJUqGXZ&6#?&yHxgXajgOtM$6q*REEivILI9Az+i#e&R$>?Zi^CD&#jm*`_*Uvn4Oq5nQ`ER0fAKAGDe*5=e_rf{qETw+no+dy1|pRV79Ba*l{p%he3V=A@r3&*lDLztGq3wf$@78bQm-1~yx06!IM)KiG*!0IEz;<9uUOI!u&fOahX~2hq^n75^s~e$*uwX~_E|7IC3`s_Dih@V1c#)U~Bhp8O*-va!JXGZKyw@g(GA7a^gPdh)9wGX;+BpesX&ybT2B#+YTVi5m!h5Kj-Pqbs+sLl(!T#96^Cs{@ML2q{e9kT`8H%pryuW|#r}L0*DC<ot(3ohZ5AA#&l<yA1{O8)2)zMVP_V(5Sfno72}|b$*KnS}0mYWp{V)OzABX5y=OG62TZ_BFwy90-*wM0`=V!r^lt0DyadmRKi^0t+HAuL6pjBy931OOXyE2wH9(#T$Qdbc1$}zVeYs(eOCGIu(}YX3Ay*%(w=itA)1J$X?dwPevP%(?f)FLl=VW1uJNr-8`G+(xT7|-^G<(@uQ&GkPA4m?!xgUh#*g<qPK(aRjs4E(92c$Ams3eq$qtG&m`a?oc~MdV(qvVWMxE{jJbS%Hk;>^B^>(L8#-0s=<df}Rpt|8Nr^KcDB($apC?d(R<DR~!k2g|Wh@o|Nx>xU~va21Xgg_A!swbB*3Lk?pbRctN12=+`i*MbjUnYNx-W}?8IagC_uewG$?>=?2-8B`;&GEn#RkKi0nY^8zvp>Qfu@U*xhmVfAA?%O~Wm6kzvIU%EZ&OQ2cQ(DHC&eg9S*epT48?3X)nnD=$<<Fg+kSndtT9pYzWy+6du_e$o~_^*t2<Sp4?l|_AY#M^14?K@I6mMMON27n21&NDL0{9@ne)!vQ|wVAIb~`VdoDW+hFa0&L^+eF-miXn4(n`ZB46<#br_na*5ZFO4`(dvexvRVwfN~!N()<;TkgvDDeshWO***WZBq<eO6mN}!>@fWHnrzDx3I(OQdn8HnkdaS*fEU48UG({GL<fx))J`YYbrCEkoX+&bPU7TNY2^RC#Gyv<%%Q6tQ7OcCwKW<w7SUc;&L(KMq*{PWG*e&_MO(D+=N0cb~Ys6)A3_(?-b1g864n1>LAggEJdQ~i8A#z_n)t-#YlW39m}1VrUk95@^4jE3UxMBTBD^{Mj5Z2(Pbd81WGm##QL2Noqj*1B@ebktj$$4D&&B+ZZL!?Lo)C!P|zB5O1^B5$5XFtM_Y3<R@hJaB|BJ>CyxgEfDlKOpicS(q`S(Tw|R2PNKQ^#Hw;X0l?L06IyLh)EFfzy+2lZ=PKT7u0j>lxb$9O0Q|E3FIe~7FTmWfm6V_TvZKI8tbjumYr99ab1T}1+su9Zug&TP)8Gg!h8I4LMmTpePG(YaEq?b-D=IQM!t<hg>LU4TuLcsU?Pt)z}=>D!BSL&ZWrYMf-pQ`;Y=j_O7bE59?Or9Jk)qw)Uc?-}VQiE19i~(36A>?w6^mDm35ofNI|LfB|pgD4{E7J#`TUl8_KF0X{AC-2r0^~8w81`KhL?S~?@-)TCj42tQ)3IMq+imPCsTSwAT5r?q{wY48AA|ePR>Q^cs-%+2$01M-)b1Su(7LZzE5vwt8%r2fHp;1ul7)M(6_I+tg{E8y<O2dDI_z~yM8pV@76AQskqj8H0fh(=59KYv=mu$U!9xvIMd}w!aIHPW=oAsIP!2&4sY6-}F2F!dB=V;m%2{_vRJ7xxBVG*d2o%T$P?$bo+QEPX)8hpTV0@?@)&dP;$450m#s(!|5F>>PXn;@w>Ek1Md|((F)EWT?HcT^2@WBnF{H}-64h7S}Wj&Qh`K$FJ63lgv(!w|=5_KrKxRVo%^K`Ck1LV?5E-o(TOswdb6)rF=B9;{^n3ff{vJygJx%x3zmsV_~Q0XS|(|TW7Det;EfKtTXnDt7hKmGk)zwTWsS&#MmGyPoRgOq9ZK%pTKBH}@!W1JvUdd!dMG0>G?s_QzXc>;y%l)3Jsmq_iM`?ARSUAKsvi@1A3YVqHcL7{l<lq&8g#qtBBNGYaP3RsqNt76>j(5Y%kXCnoutL93h*g~T0hB3R^+d<2wm)c47H*O#CEtU8_?Knv!LKavt%2q(SK{BU9ZD@@RwHv3R^TLLLkc5Oy$!4~PE1S`@ahs9jZ2sN1*4<i4PO-p4jaE^^H5D1<s1hU0|4P)NeA4b?6v{I~Na4bt5jad!Zh87|jDj-tbFXE{aP~}7apIba(z(Vo)fdJY=ir6O62l<wy{cZc<|>MY3~UCKFk>Q3@Y6Y?{g)prl`+=MhCY2P@rUC+HPQ!S&N<`!PnENFb@l#x;il93aP*GV`_*%Pm4D|~4<_fFUvlRJh)&>Y>gAvpPPdS9So_*p*M*pa;%FXT(Ua{`Hq9DoIV!CG@tO_7^twWI_T~8S?tQ&!e2+o&KH5^cY)f6e|M48xsn0p-(|3}>Sg#*#Tt<KI0&=(FpdM0cu;s8E^BqT<ulfJ*{M~%=ju3*3c_n8B(+~Hp%_eeI56uU?^6_;nZ#(a>?XEfIoUl6;wkU?~-*u&*+x28+SfzwmmNTxkl<d)pU%yADtYZkHfUZOOKpcp1R)rURFN11)b<T8(*<+5*nNmYF*W<feg+w9}*$Nddzu*hfyueR{E!NK~wlJ~YtGK$AugS@mxi~TMMk*Js!{XxFOste*Ke6exi4y%#G{-&1(eEfZlhX(vmhCFk{q=av;i^xolsJ+R3==3)HF?wda&{TasANsmR%e%%tNOnx3se*bdUJk}D!u9GLF@bUaHY8c<%V!XQt4KiT$fDmFGlC6d`y&AmZJT~!$J6IG0d1^rsPNEG3Eo^V#NbpqAQdMz4)T#8s)c{+O=R&Q>)im<-_cm(L`k8CdTBNCMz<Uf?;{^s<1ue`?xd<3(Kd(#?SMT&xudRPbJcB^gb=TL(iiV=n*0<V!e1GmdXcCFa!)yBjvF4J${%R9Uea-Vnhhdi0)_)5hLctwg}1m7cMRn`{Wn)G5Io|7RhZNO3xt(R49@~;M8Uo;cT?Kzd|7r&sPqyuvoBQF@mB>)x;#h>ai#@pMT_i<)MZ7B}YerwP~#^+rhLLHA-`LZE?)5n^VGh0hMrG)Vd^Rlvkr=Sr!RZz`5&MmP~=Icyc<X%H7HRoX3{e>9nJd1$)n>PK!u0^NB7JeQLE(z)fc*6u&ywnfH5pOJ%wwgwA2?!OSY9Xk^wX)<vS|S;TSmQE^W1{iXCtD*sa3_I*!T>!h%(Uh$mqDGj0N5(UuLX)v2yXoaFSH+E>t#&43fJ{3Ff!76@Z@pSLM@;M&QcT2}g%c=j+<B=*nmZCad{iVB8vt)8Sc*05_Qk?%Uad@L>lF*5!7pa&+O5GJ?VQJAZv{DT)lG^e}X3LwV77jBwc=CfDPo7GDTY54cS0@HCvh}JZxm+jCbVlmQNojh&#9Dr#q_*DZlvwAvl#Hch%w^I|xc|MEGcUW2o|Y@@%}feM;+RZ+$ts>$djl1m$IQn+);t1@7?H-$jHYg$$y~eWx=EUAcV#T&eqqR{@=3>Roj!fcozUt;O0(#Gl#k?6Xcw4JWj37WYn1<GPO`(AGf_GwU%5>zpPWELhKK3Vq3Bq2%Ko=hUU~1?)s4&;=9fq5<fKnT-bmyF#RMV)HRZZ#t!B(Xox3wAsRyVu`HCe46akYk02~^S2*lxdFc^%cX&R{?q(O*NijTwyBbKN<24oNnIpPR2hL8aQ8H_YY01LV7Aq6UM`KxY!)_x5fH#uIpn>Sa(m?r%~cNGKoq`0+?3z^%ncwi3mpa=3;_|6!?>{#B80f+A5@8aziy~hhkyBbRU6<yj@V?1O8k-!Vd`m1e(uXQfJHQxdg{1WeB4)~md?oVKF+)I$f(6x0p&lo2AfNI1rm4yc@+KUwAA}F|LPqo5IO2x7U9Q2*@O3I}iABvYEG<&_oV3~f&s0*HhCY~%xEpYSSmERi0UgBR*%^4_29P$7={8ad&a}PrPFwhTW=yZa<O84)%e(`VdNK2wJ<sx*c@wIANre)%2+kts4u1HqL-6x66Xxr#?odi})@f7UQkot8A#p4p_t-qIyh_UMZB38<<egN<1azc9Bml&=(kzsQ)Ja&lY)#rf6@LF<|z93kQH+>T|52R{4Vzk=b=YI{0W<-{sl2QZ9Wu&{kg2PLGV{G%Gx!IJBqvG{$3zNfcSat+FpIKe@TU4GJAdGd25r{;v?1MxfZB(jg-U;s0P}y7=J&@`SE93|{aIx{A`9KjA&?m({^=+HNr;QX)>D;!t2#L`_Fa~QMagzW2c2qFTk+L>YJu4BP=nTu^Kx}%fQhq-f%P98(A$ezZ{AaL3UKpCWgVV#YxV4qdw>cK5!hM%rvC*}8W{`{$@qMGRP2;MP0_NND!YVIoHuu0Po^c=soA@>i8ZygShp0sS*ky!uu3tT<2a!C}XWiKf_yyb*hNsYRntfb2RbF)sXncMLfq1J;zn?)$<_z?HLI~6GuuaMKFx3$74F+xF<wml@X)=(@LMDW{)dA6*oC*xI3qjWjx^8$Sz)LFUds$%30f+cno`KKK-?r_yB3W$bLoaOqg|HTXXhR_3T*%%ag{ej4&<2|0U8WNn1FI_BUR<bg<U}Q^zd>>%24kDYO{q9uwB6=<huI~q=O6uA7cK<ph=`LnP?;&u$?=p#V1lKV{1}FV#Y%c<yLY>Au*4fEz%xOkbd6ksQrfhsDqcN(C7_fVZzLm9o#6OXFRXnc7><6o9|MdG?8u@6FH2*cq?gRzMD&k#w-R&})Xf%W`yU$~stC-0ThePFJKiox0^4G|64&u})H!I-Wa&Nh6AhCdt5`zU0YHli<Dl3EiKlZXr(?Hv50fB8R=+3Q@pY2pNkJ(kNHav0N3qH$MS@FlCEJv22-lo_shCkDOCD5zs(@R?!|?e5+jau#d^nI6b+25Niyc(K;gf`OoF}-^Sps68P~PuG=$Q(GWMgVfe}f%FYqueYo0=g+?_lbw4Lv7wcTbStVM`3F%G+lBL#~*<Ct2Qu!S{#A137VDD1;d1E`WbWtc=BWE7IR<u<KR$NqVFPyw-sl65|>y2}g_Vx}PEjA7HRNoVys*VLP|zLl?ZEL>^WNmCI8<BZqsx6$er0KZiSIOfjNNUE()8Ma<LMb5w)SvLzGNjDCvkVth0}tZA12?WjI5S7VU_Ppz>KtmCV=i~fwZU6}MsceQmt^MxeeQw5moCZEjZNv2z-pg_SQ`YJ3t8Feo-gTR?&L+|X2%3N<qqKuRQOhnza^hiq_x=(KMjt83|CwJ5fyXt@txL`yCN)Ks#h6UfVuw<`%D)g2`1;Tj9RA+kW)Y$R()5yLhtn~Lk0yY{9uE{%{ibPdBopBcZ#lwv1`ks!#>(hBfWwJ*;k&L%}`eSORV*<r$l0f6e3;w@szg=ngUHK-E9coEGVUnDWbR>^vvAm|}_*Db>m9P=wZxAOZ>MiJ&HFWg&eHX1!l@qIGw5FDUm>(A*UACTvuO#3>q`6o7V~^(g{XsPCrD`&c{c7UVzImF}f{8H@n%`8&JSRPj5azb;?F$XVQ<fG;Q(fOhByl@QP3~l#V=IgY1^zR&Pl#Y5#HEufq_25<zM49tF<b%aU64xB4{Z`D>R&@GD`bm0po^JaP!F9EaQx<vKpfOqhCBj3x>b?w(>GcmDwqc05rDkU1m@BLGqWC)LOJ8p<Ur;4lLCPhwz1{{LX={A10sJ-;E&sK&4PhHunalX?S?u&L;xP%<gC#}VHj3?WaBn>9YKX-3N#cnI2{_b(9QbKDcAPvlwD*Ebo01AwbI>$<M1D?5xya6i;7UOD2u5pu-Evqn6Q{uB!1X~ScWGgQsTWRo734X#F|-zqa}eQF%(!<7@Ig0EPP>9<k+4V1rhJr5l1x+*?6x}bNl6z2Iu7|T|i+%7^h9Cvj!VtK*a*B^kLQ)XY!QJcSe4W1yJdplxsK<SL4f|RqLM8KGqnGDvM>Ly$f7brjm(;6^7e-_|Z{g8@_J!3JS93UX_z6EZ3Xr&o5m4GISvh(z@U$Aunz`(;K~ZH+x7MDhEx<n*A<%!Ojt-h*HaL^=fvDTHENcIzii-s#YD`SK83#J_<q8;u*v%X#L4!VsCYOCxU1pxwuA*kOGWjFQyD%#S4W)o2HZTs8v*u$x7S53^d_tEJV-iHAh^HAXKXuO5yKkpmJeTdK6*x0XLE$my{gd(%mk+@y=nuwiKJC80bOwdZp5r!1&yRO5}xsS*3a1$-=kX2dKHp-@D^hb-&GN4_h9;;|uUGf#$@hCSrxBOXIHPLqu8?nJ?<aNJJYS{v?tSTFacYm>)E<b%=hCp;45h<niwghpA(|>4M%EhZAcA=+M1G!D!0@;M{TNfLNLyQg2<6BCC-Zf_lG05S70*R`66Pb`F=w0BN_V^#@rnJbD+=dADhMI7tocrJqJv88h`WIpOhUh1e#y-oywsAkjaf2a$$aQe1BvK&nZ};3C(fh^uM3-%=xVDrqakdIu!m)n3CCMKZh~vhGU>C|2DwC0QH}g`Xio2Xko{xwTw;*1mGo_SXN);9Ey{u?Lyc@0SW6D107m3$n(kT`;7mZQnZ(0tIy#VYj-6SkbyX5W&{3{4nHE6p(5shd3?5X#onX=dQZ%3S3DK%pyjdOZjvzQ-ap<OV)!W2<RVarMuZx)9n4(gF$H{%tFGy*OLk3Ul4SDeX4Z=c<5acSL5eS5f<>npw!?8UowRs7X_I80VT)7#1WgHDX%H->u^YP{XW&l;0#VXYrDAefWoPMq23KxqB&BaFzLfSChaG@*Gy%F!lY-fIWVl*0`$7UR*7}<ZbI=_J2coo5z{TSQh>2A&-P9nmOB>-A7{vqcqd96Fe?_G%9Au;T&k<>Q_;TAQ5cF*5l%FyNC3@FMFv%ntB0OW+E^>Py1T)AeR3v0`5-63z(iG=b@sC3Gd8X;3hN$FCI&os(Fr}B{C+}fU#)$}!!=H!Y(+UNVj7a69JH3AW{eEYl95g~`qZC!36(sY`LL8qxgn5RT<uq<Wu^AZ2tl)fJ@LYF_r-{inclC~TN}gu4a(bv<r#%8sm<$Z4v(W+2v6x(w<m&^HA?X}XiQ?FWsAy>KQ+x!ahp=k8b8+avjxE`E)XdP^FyKV$R$6ai!mfCo}I9*Q}3^-?)CfNRMAK3=gpC_N4Ps}Gp)E8QJpNQG+c&a|6;1jI7M?X3tDvcVBhC@jpF3RiHZ8w^(>&!-iS<gR<4W0`rV;h6B<2=)E6&Pb@kpD+0!AM=A?6cCrCf4PiO|_cPF5(s^kc_<iyAIgmR?GhYMbLy>}Iw-wb>{3D(WukUbHsloJO|SPC7gJ=)@ULe>f-Ck0*rg^AQFn$3`x62xl7Rgbgn-tBF_)C)wY*UE<%U{WXvpG)qMljTDnnlLu?UM!*L)i(wc_ybhJJ4s2?nHpfOHz81qJHmc^x|v6E0tF?w(KTsnvP+pGGMqAjHFfs#33YC<s|~k^vk#Urk$owd*7hfeILg8*Q%!_XTJV~)$a_(err8Ljww+hLa7fj5Nek_UyoAOe6CD`aE%GkCAcrrG`*|-Ab{Z*;xuVqP;|0IKxnR}h0K0(v)%rD8uXy1z%P$nY0EQ59u`S$i(Rqm?;^}}y>hKKkPT?**5iK-qhgH8Jld}_{nYf6l_L@vYw^#EW=**)?LI;tLnUccRhrB?8zb&DSt?&Euser$6UGjX4D}RE5(&z`AypzcO5x!fm;IYLk7HUW1VXfDYpDQ-z4r9}*sm~QhD7R#3Ek<aM-m1DAIKY|;TJ<H5O@?5^UeJQ7f?v!utp<RVp!QZGv@mSUfC)#li)h+L@D7BEjm7z%p3w<7nW|$>;uQ_s7zh6K^+<yL5^{ECCI5!JLppE-&a!Nz4|!a<yrDy-(h~~b`0E@KV=w$S)BC0H>`8cSOrfGMTzJE);mg%!X=)EdoUzFuKRiy>y{SfK0eq1Z=Ir2-I}(ZycV7QUoJ~7cNpdi+!Wwu%iNJTW%2gu?h;Dm*ob)UbV4AkjuM{ses_z~xcTxpi3j9n`LlE*TNp0Y+4On%&8#WsZG}cdxep?v~D#~%WQ~)%(z_is18nfoTfUCdJVEESIo)M6`O>t~+UQo;sfQjzw;C^$ss;&m9P=`^Mm|!GquiEJlUMSnDKesQ+%KtEfKP;wu*v#QnCx*YXXk|?w0lK^QKU0$1n$)Ixd+_2ltqf@CT{mJ=z=4bJpVkn&=@Dw~ncMk1lo8;$-h@7yZW%^z8PXA;PW{y?l>~-Lov5#Fu3Z_0e&tJ4-eh7q_G&4+=S?EJ${q)}f27L=t-j^fXG?R0CxB)S)vFUZj~r)`ToDCz2SF}I$B1I~itT-96^qpiAyqj1r~}@ih_2hOu{(HX2@H5`UmyK82z(f)Ih3?ncT?4<IOjMb#w8#Hiy8r%fPN6{&rkDPhAmj5!|+LMU1{(^;M>uB?xJF912o=A-hd>+c#c|7;o6_1zx{86a3!rz8(Qz<Cqv3DT%I7vJ+SIdY)4%aU;Tm0NuxHM?s&avStf2AoD*gosebR#95Z(x1sAtn<ZGf93dEIFDGa!HJSHeB5tyKiKJT`e);PJtbEH(V0}B5|8t(+@ZY|_lcNdarP+ut5IM2&ZebC_7B^$8W&5uE<eZFJbvHX)j(`S1HJh$EqI2SwP?BawC-uKzzpQuhoBL1mqp=Wu-g&Q%G#ei$TCh)qmSof3VwLDS2dPDVA$}dB~pa*)_k1;M-hd#C668r$|)ph`@_6kZa9roedl0&(}G6r!4+3I!_JFkzBtrOV+lb(1~)sNV04t-*_e-v7D@NHMkh~_Z;DuTq-Ofccto52skqg2Z*;s!g%8?|YAi8zMQUDHWx>~|kXJmBjL@d_wtZAIjc9$-=<MKs&`RkB{E97FYBsQxtWJHB9qY&uK`WS(fgLt+?+XlK9XNlw$2CHp8A5+rH4`84H|7pP_ve*vC4X|9>pX?OEVB!9Y*hH;?QV;=Oel_W)I+2CwQSiZCJlACT2BfS_3^sMwjY1!;{kt~k(ixB-SpP>Z4f)ZFdH5KBaGVWF7Wv8^I4Q>|VzxK(8@7XbB*GYcBJ#as(TlzJKSikR}!#vE6%NGZDh}KJCMPH`*p#`G~#y!{+RK!gP9dJfE7{ztZI)+Lt9dccwuna15Mo<Nt;9O6vY{4N29_4syX0CT<KpQGaOA`fvAXNpb9;z(UZAeHFw;t2=2Z-i?EcP7iX~`ht{3QKDy?oQ&2hSWK@DPeIq0TOUQ1_NN9}Z)9wAF2H{*z5vfVv$J@34a+T*4d_W+6)mE$mlRJ`NWL=F%t-2x$a~krm|d;ueZ;UA!GNzh)`qyz3EYM`6((X!l)Mn@nFbP>0ciob!p<+bX=6+Hq<BV(cil*fIR|Qzr8im@8J**^rUJlq^fl)^q7#zhpuTtVk_E>=p+4Mp}=JAHOry!HgD*(13VWj(X=SA!-1Pm>p=CET>b0Sude#4K{%#NY5TIn5X$(tT7^Xn#flQqKp&6>Bx^A6vd~|2p-e`zYN%*igln_6s7PIJJh8&Q7}Nru^JO&k00d8kJ3j&q#fOih8%x8=Y#ZrP9X<1mlo~+7WPx)XwMj`^Ja;IhUPdeiVwYwxuCoL@U1*Du>k%YG~K_#e)K+gs6El>`7((+5e^!IQ~~x1U4Grk2qipT0Fz}$;94F}!@W%R2Aa)CftVi$-v@E!pM+!xf8s>3eON|dRllY%hnq!d#wvy}(X;|y)6h>T=_Q~;u=lX1jXcuhW*veuiUEKf-^?AfHIBRb(xpmDJ&a=qSi>;3q8s^w?C%C;lG6H6YMkO-x)0>!KW8*n9i;j(8APO|X!nh|C0qKS#y$tbo!j=5D2_9=an@K03@DR|pB*uNDGdnZ!_YSxori9ieQQ;MZ|x5h2Q{Q7@+68ZW=j+)0`4X_kU^Q8*Ci5ZAE>{SFgbSd7L}p^{~R}$aUyuTMM2|?xUC1l2Llid$kv~2C0-Lz&Z<dBFC$z=zJ@mUkXvrg{%N{8HSYr^dji!u1x=T}LOqac8;!WdK^}rrhVi*P7GHkEG``1emFIgxVLR!FFf}>(q8pK!ih;JJn^?Xv9c<O?qcOH$`GB~zO4IMe5aFjp2jz<A4y16u_qG-8yoAO815FV;qaPP%UyHKqVi3V8bMtCw5wm<C8}<hsgAXIM<h=UvUMZ<PhUgVJK7?$?q1r4t4X{O3X2*k0@ASoL70tmE^^VRnpV`WsgL@C%t?Pz3I>ryE$Il))pDyAMq7z(c?S{Xl7MBGq!cZ1D989Z3#OKmmoxLzb5oP!Hh>qI^F&73Lw?xLB<f9RemY=pGxfHOCKyd%c%SL`=3Y1QYWZDm3LqMiSWlrgM$?%BG#QXw;@e$mKq)k}~W0X<RNjkv}hHE8T;gJ?4i$mGCRlp`vRAU7KXgC&NNMSzw;v8i#NOT<)I8MV7m`Ux9JP`Aj=Ma`37EM6V0;+88z8EVG3dDDx6f;K*so434cLnMMN=O!E?ss%huXCbNTSU_qkK8aC<Y4z|`b4}(jyMZe(_$4A0cdqcq~tlCVc3DuXVG45-D`N$?UyBteeA4C5<zX$0frTOPmjPgHS@@TXn$dGfEjV$iX^vTvt!wI8Iu+4@m;uxf$R<|{}CyXlUj8*g_y4Hga>PfTap9z9g-!MovwJqi5|`AH8rUa0JgY5l~7;Y(dzx_){Aa|jfaI9rJ6zAP8}+P^kpj{9ClIEbx^E{qY5*M)GAUJt3}mEzoO~rD^cB2C|K$xD{dPVl1U&sZ6jB&=-F;9&l`60L1E(|HRRU{tPGQs%1ycVjc{1@g*qM4!?FIlMHUJ)Qi4}0fv(m5#Qe3+2UY_V{WJRiHJ(<*uBcL>9B{&6sEj@b<z$AZDd{kF%<%q;_L}Mgz+l@1eGPMP6L=ejicA<v8!n!^;lITS7cQA+K4$~Z$`<58(o{GNK73R@X+(K;VLdBn`wS!ePEM}HzPXq@P07bRKB6thf1X*G0alx=p1lw?{yf;i1;W$M_%=N-1_a*CLfB5KX}6rqD+stryzD>};36Z4mm^OW%onQ{7y@#x`ymxe$Q>OIWA{9<3-sR3dx=CJy-znEI4l+Rz3W2B;?-I<NegbLTMBHu{bSj0@@Ar3PoJA``wJ>Q$Mn}N`hT=+me*>&b?**weby53Ec&b=xD22(@6h|AbhB=4o5I->(rH)_U(0=IIeQ;n$-(*Vd1fq6zxY4@-EOF6K0j1??)tk-9V={F>HqK_63k9782I1IZ3{-d)^uml*K8O7pGwWgkK}CV{fbUwDzwQ|f$VaGr(n!Y9l=|X77Vw$Dti1<W5f;4VEq0nu3s@XJPR$J)dCS&(GqZo8e2T4H7<=w2<!He#1%)tn)qNd1tD&oU^bf%ur?cUq%fc%;92Ga<Y7t*#>sfY1G1+;b>4vD47yTVDYWcouzJ~0k9LFy8a*WhD|v)+46u-qTS{(Wa)t#O<*muDn7Cl&Cx8aM-w$Q=EydkcR(|CYK7wx1sN7)Sb!JNRQ=Y?-=qco)T2~O1@+msCL_B60r5F#oE9<()k%0d0mNGhi(W2Xr-O3VU!4V|dHKP-M1o!(7$0RS@@SkMXDn7#70UTSYir}T`P1RoAjMX+oS31BH9>1B3ZmbZ|gxiRUaTaJ>$w+>QV3DYN;|_r(qI~+4q#!Q$8l+-7wUS|!k%~jM`hSDzq&pwZF^hPFv2c}#qe)M|BoTs?cR@&N%yQ!1oYM1jPeH=n%SOW328@<MBo(VTGBL7Z#JnO?g}{h+0piUXAbf1UR6(EXZe7{z=2Z)drq&x(35hl381)z7<WB^~i*<EOef63>`K}05e}K+b=%h!Skh7VB2bxXT8WaY8$gwkA<<7j=*C2FN=!gDQ|D2qM=(WBuE1FCUZupme9v!$p-g@)F>|y+eT3QU{n3=LDftE8j!eZj>JVie}q(9Y6;FQ<iovZiIRNJGdqL~Oi-WahzW!_&WUD}6?%<Ud%wd`5SqYFN4C#+;t)V#_RnNOt^rm*hAY8pHy;_N`e!DIB6&xH@ylXqPZc872*nl1R?oY~fH$fVP>77Kt?NbF>`1JdYnp`DJtZZ}7;(q=sy%<((}8X;vfg9c|I^95-%vxoQ?(s_n<av5>g1&f0aW(E>V{o$Wh%ccDgrqGLZL^U|LM&}0pmE@d5ML9EvMmwn}B@HPpMYnB|AI3uc_N3S%m4H7tBTH?daE!Na)ZHwQ_wbG4h!Fs>O5gCu_&Z+s_j-$q>{jcPb|qI^=yRthfg(_>c7MvxrBbc&c(cMQ4_$tM<)KN-lnxAwlo0cVyqjYIV(ItNzhd^g)bKmHZ3XV9%d>!t?Y<BGu6~WlPE95y3%*RJE1x>-gxX|!gRYsf5NJ`6VLTcAZC-xp?bmvgIP$5o&z>L$z;PQ6=jiy<KCM$ds4+~a$ca=g#s;E(6yHS!Jbwg`3XGz0w*~88bwErpu}IOtVddbBScj``;u1k?_iTTirF!JVDSFEt&cuOJJVWG_gfOHTK4G4oDt2Xkf(TnL`)q{p&}~Z4#K&wmCaq=&@^@*g4aC}CLjf%PTf(Xt^LB}hnGtwmH<GtWw;7nGJlxD_usbfN-OO>_HKb-Ui2B<X+R(nI0effq#<1`bgWcQe>4&QEI%?)%eSAr7EmkPT6h2t8t57?H)E)P8z!$pubAtb#+(Mlu1-!5o-I6VytvZB4L6p)vXX`INKJDA$o}5kG^O<-#N+78==43W8mn(G%?XUwE7TPNMQ131zjXtfLZMVsL$?<^qizvr5U^&GQEgfj1%QXA<w36=9t<?g=1#g@tN&pbzVgH}Xzo?6owb{r!1^UL_I)pW@Rp6=>iD*q#Irto5O|#Dss@GRI4A!to{*h*ld7egIb`0#nQih%oa{ZV@IY#ytJ#ZKNUiNmRT|OY2v~C7dVk;a?p<_g@s{zHe7U}}tu>t!~nza<zhaK|Mb$s^e_cnqaqGJ(dhG*7>Zv*h;@C%T<K&7I=4-{ESah@*Kb~naqaMK?cR-kge-8Fm8qyPn?tAmF-G2F4Xd-;nC_`Fe`!KqY+tx)6Mp8i{3kAf?|<+aI09?%Rf!p5;*qw^RCS!DbRoOHF4EXfeDm!(4qR<geQC=ta*DTG8zF6$PCshxOdnu9jjrJTcpOYVHJ<dv3w5w<9rcNN;vm2Mg<B_=ieL<k73!JFy?!rW;JHNeGXoL<&dN8NoiyR<kf_RTp%X%F>Jbf%{2#|g7)`StDqTW<!w&{VqmO4-cYcHB>T7sE9`XD3E@f4N>$7Ei644Tk=-8U#qMyLJ4({e2d5cd5b(c-Y)2&N7_FY*o;pw+9H`zMu3zR5-a4KhSI(-J-PAO*32Yox1H$oLaSeP<%49zuLPIO7d~b3vHLNt5b7S=AM|dK+cmDXP{>;#2Jd_&1EY2Om_0^h5!aoj-H2XfGsKUMeW|~5tlMOe+R#qWVS1xq|$Ol1zl9haWg)zoioG-nj(+uIF8Ejb1$#Fg`!R6o0+Ysnw^V@!l7#pDSYP=xA~cwZ~kBv{vh2V`K^d%#GzHU7-jLiX}gW;%mMe?Cs3)P9P3Ppr7wKg$@_wDB%(PFXlB|9Myu0|S+*YO_qBPSQJ6Y2K-bn`MfcN>K*~v)q{7Y_68->uYzyt%&=apQ`c?~eQZW)aysolz!r@CgcnmjqZ=9gga(ZB;QdY_wMQWlW&B}Qq+av1naZJ`4gO3oH=baFlm5=d}sF6|Rwgl2$z`y2^B?<u1gZz?9$2}^}Yv77(WLhWdDYqbV%JqY`KQt?eN44NGaP7hN2Eb|JcO<SE$*L1u)uHy>rBZCV*Z@?iIgLH$YCMT(Q4hs0sfV9Sb?W9kqnYuAyFH@FAOAk=^|Sj1jbQr2w0$goR1qaG;jBXKHW5_}{<p8gXF_ga`ObLQkxD3S5X%J2w|pLbRm<>-(2cE^jIapUGKoj6VMu@?8xB0f!3#+P>Zm(uU}ElbrpPBPW<<mggaJG#_XdJSRAL~SR*N}Nx@~{IOT@MXouU2jY$9{E%c@GG<dB#DO!gCnW`OV+Kp`lteaXD%w0Mc^U)0W<cm?2bk=!u-?Gk3VHOeBgW%4%BC4+J60<oIG71|?u53%TB{CHKFpdKzP7;o10dE%6!FnpM9asB9Ax6R5$O2(-!u_iw-g5T03H3bkwRMv`8H>&DL%M<(O|J-IM?|##w$sT@bQ#9=x?@DnpEn9XlJ6kW*9Vwme#bcl_=o*YK32}Cx7|2qa(QiC{KllF(Cb6*MEC<HA_WU}1MNAg$q=p9nV(>i8Z+A+P@-DUZ9~pAbFh=;0#L**c5MFo*J*@{=Zne*zvrdc2Qex4Lg&We4p@$KsBi|LvC7K_|4{|Q`)9N>7xr`rdT4XM!^Kn=%AG1e-)GD@-8Jw*B`0@x@*BCxF^r&DN$tos8hwy~^5l5S3_TDt|K^rs5Yoiqz;8)Ft+_17&0u4;ve6^WmfcT;>`&4B_k&S299Vpj8DM2@PNu<}tkIo~Iv+P`7*RmT9r*1_J+>;=uo+L_e0z0tNCqj2)Fx7wuh64~;Vb)_qLku~h2#b?GABEbWLvomiq;8M<Il{XZCDS9G8BZra%b>IsYygGG(|4f5g-)l?BD?}fq0TOi%2V(cWK1h<?=3H?!@k1#arOb%J>^p+X7vXTgm#f4-K%|O{z>$d)h#TD9ZX8D`CxexXrZEGcyJiTzMkWbS~}Dui83KpxevH`;Y9-D>dJQ(reDaiv9)r#p@YNw-(_^K1kcN9{4vg1KqkI2=!HZ3UEJ*-%s{$fnY><q8%gk(62=y%+{NJl+6!3Tnd~mYtP0%Ywy<kve4q~?<(Y0}C;O<q;j=p_VQy`H8pf?H?oDMn2}+T{3v0$nyV@4e*RKECpO^}zijskX6FFN~F*dk>KSwzVN?nPx;v=vYqR*(ZOZv;Xc1Jpac-0kvh%@Mc{z!&~50kCygFytXi>1KAIe?Jt5HG~0>aoE<Q~ez)>A@4$d1%tYZMJpaclRA>*6@<ktm~(^foZJ5HenJBk5Z-V(JO*6RPeW3EFPJX>Ym|`d`n4Fg8^G`oGcvEVAtG#-}j6nAOc@4zC#eAwO+FfTB$TkD@yoUyp-Vo5c;}tfHoBei5H)spyn<O?mcgo3|iLrtf`32NM&-^cC{)DEn-@(r~LSW?Drp07~n4F+FSbOiE_8By~U*6;b%zjGi(ZT{>6d*ocV6wwvz+r>k80JMmD%>-M}E-7H&_$gJrY@{-*KH<9V2jO%l$^iQ*Pz7UP6FJ_c>z{tbM8O2@4)NsRxognl4b*G>LW)OMH<;_u|Be?mWuJ-Izb?boi<uPf%0_k2JTn2$f5_#9HXE5@7KtwFtAE(3(nvuePmYZeM<jT2$kKZ}d#4qX7NBf`9TH-!ns2QB+W+i0W{wdR|`V6D@7K)oPp^0V|SU15?gl|_kmJ!~Qt$NI798a{)ADstOI9Inmz8K7Q@J>DQn1qK+elR~6Kju(tu&zvV6I6_BU(pk+*AFA-0m93~dRZH^1<}4TH?Z!nL-ZR3xr$N9DvTn32uah`ZwR+F@E&w}G?GGp{1_2eTwQc;|P9kl`gnJ(=@NJ7V>4%B`)omXGIK(`-P<3<Y)8v55Q_iD2ok)w_a5elt{FVVd*s`P*a2aT^KT;%mRWP<KIjg_u3wEWyAV^_KUXeHhovqhDbnDumVq4kaZ0(f7rYml~3eEw0akhpAPL|;~KS5bD0nSgV=GhJP#k3bU<x~<ZrMSl^bD9hxtsh+&`+~_EKN?iEU@QaIFWmwGhI0Z)WBgj?_g@3%8hdh+NmVUeu8*fSJaq62Em<p%Dx<<IgWu0+lQrgyWa+gQBp})nF+~YwiUFnfip=QU;1<p(g?*<hR&o%sZJ)N~5i7RDoIRa3ERkfqN{Mn(Apsm2hzIgO>EiMjl3uM9x-=V6K%wpb@uzlWTS*;LW8?yDx4Xh7pag_8w#=>Ew*R+k+B+*VOS`$>zIYXE<_v`ETgv4{wPrJ@3Q~J%d+G2ssi5sV=_7U%IOCsVYfVv!uePuKib;SFcQBlG`awhUt1z|N5A@v6u(tn3OO(zjGc|-QulH@@iN!MswrtK_;ODkEe51Y)4nO0VC4JbF!xvp5js;81s(jYP=12^JJZ-w2F*j$_F#4b#L6n1rT$iwe8#qa^p773iNqMQz7R8%n>4uAZ1&aE81dgQm#;WWrN5Na!>4IKUL{o~m>CZvBB$#PFm-2F@dkAQLn(O!r!O;ZxFhf20dclz)Xo=wejj+99khUl#KxYGr+DK*AZ?kHuvh25WdN{;K-G$_Y+jITh4w{Oe*7fp%4DYF=`OJh9P`v<o2LYEFy)TfHfnGgp2O?+lbyMmK%n&#SaX}hcUh>ug3`5yeCa(o`WDrv?C7>Y?EgGO(W8lbz2^>aGbU+4O3tw40SpM;K@8m~b&X9_YjTsQZDCA6&HK#${=0-~-NvsiOPq8QjFY3K`qlEBa5C>J|kl0$wFH-XvU=M2)G?sAS6Y>w=RE6PV<Wtm*;-L)mOnN1W^^n<~dccdK2Nv=N51QI#(s*B3_e@eiLS3raM3h{trw)w}+QcjT!sTrK2vu1QX8FH<u)_(eYJY`9F^azL$MaX-P=sZgjl*yloBfVs=$8HR6jwYqZn`a2aZ!cdujy4i%dS5)jcc$))XuPMxrtDlJD86EkO=x_Vw&9+G?t60hDpx$XN>9>2-Xya=mD%zQsb$-s!6ui$i{ZAxyZqX0RAeoeS1-QJNfW$nbb5H%qDeI=*Xb~?RYg6Y2}-8dHT8+nMHr=GbCKNEX^q73(QZTrD|z^(sN?_Xi7%z?LcW0I~V@)q(~)G+s+}>0p__L-d3efdb<(URAMSOen~>F(3y`#{=KA0yaX*z3ObG)c>XD#Cu#6A6VvH(fVPrkZb`13;|hd;wnl`MT2lSp!t8*;naVdhx!R2UxZDmxpDm0z!{;c<n6%yPoo)_Bfu#Uqrw$&*Z<e$`>>w${ui9&KaQ7o}TH=c5Bj_?$*Nwms;Yw=(9q3~Dw7w7L;S+DBS?YztLQ-MQ*exH9JOGU9wnKz!)1W#ny=`A-c~CkcZ8ZRJAZ1i(02lfMZGk8pLv)g`T7Sl~cEWo`f&VbNMPq@qJeBb1ydx?UkZI5prF6qs!3I{bST!z*ZZhND*vJo47j&Y>T(7}MW@m}@u$qx@v=sw~Q6k>ai0H@kx=p>gX^FT9xDD)hgf!Fq?jJ<cGPVyg<N;Y0z$h`~mZFb8)&HY5F!i8>X+l63ZjO0Wda7V+porG9fD}C*rB5WZlos{*&P}K1Td_j#koA7M8Gr}>V91mhoarzvICbdkw3Rk{$TZGr7XPliOT2+0RGWTtJt*lxJg_oik5cR*>yp@)Ce2Wm_+BZ@`m13^`eXiy5#;JkG-|48Rh~w+6b$d4fK=~=T2Y$gPJ%l;fR84nTCfEXtv?3H#F8gQMQ1q&T73vA4eYe$gf{PBJ=F+ns>GxN4%9DlNXYdWoLl`dp>&+oAeTb{@Jw6SxDcxm%53(Rw)B`Uje<-7KH@9e90=$ZrWCYW1byqf=ZxD-Wd~t89u+5orD^xi?46q!+5q5x!%+;wRRIM+s+97UHQ+hv+*W|>)?v}*!09Pi@R^%-9C=kZiamXVN2xhmi(lXa*jx3a6JURVngsR>JWv67t~)M%;B&Aw`q@6=Kp@BUgH!^6eiO>y-svz5xV~qcEK?dmAq&LE<Gc!>FiK$=*{7pZWK{PN4jzXpr-*XK($H|Gf5C}Jz7O!%qjTQ73TD)8h||AeuL{WC7Sa7UBk;*JEwH75Fw+)vsqh+}k#`JW#4ULrafKvgO1Ovm!fQA(M_TU(qw98Y%H{9x^b^5f@+I3*sz3+|Avf`c=OZ`fCN#PNnszvz;^xg}omj3aow>>g)FooCXV6MxjHPgX7hLQTAwqYyOvv;G?TEgy!|-1d`~|Xb<F6@9(1hd`<{06z759$#e3kf$CGEI65Cz`>O5K7Kx8HQmR<3~GZlirwIP}pLTa~j$On!%q5(oW=83hR<JHZT1e14QQB*AJ}NBFn2*f0bLCWc1%FQF(F^!Q4}JXM0~TnZ4==fZ#CpvD-GG;7Uk0kAmC#C6ag5UQ>fb<|n`?4dWzoV7v4wJ1nmmy4Rz8R&@*+wR0x1x6g>;kY{OnZsln=#e1<-6bDJa}hNyi7qIJz-plnU+<{B-1;G)5=?BY!4J!!>ms5~5-4&altu*vv&Qw-I8SdZqJ6>&frwa$_9B-8yU;bOZI+1Rnn88ztHJ{09J7qgfk7U#F*89OgZQS_1mC|KV?XnIuC)}!xh}{io}_(Nj<_xYbPK~}9mK2!8-=xnKe$~g)u)l$Mxb-lsElFfV7*xCY$;xrNuv-W^LuLmkC_ILXlX7>%3&e1)Mya?or&RiK&Kuo<lOb@TLALS4*n3uu*)bOA72X3yeJyD)uBzV5w6)Cn|Id?Vr&%|XxP>4t+%|3ZrN^-4~2it`cFK1F_3j+TSh*V652A7Iot-v@kiNDs(E|33$`i%t7+6576o6txjB;TVN12+<~G0d8d84kRakvVK-P#J9lX#nL4JP@0MX(4zMVpblbIY?B2;msg@c=76-sOE+41Z9U#k08abOP4PX<u%WE?h6)41M%XA7@I=5VS5Jpk8fgS7r8cBmFu(>RnTXlXY<;nfMv@jT1<@@=T=+q7R!eovkZKq^%=2LxroFY~5$e7cT3zcN6W^Sy@5W{AN76gbMMhH!8%ITy1tR{^%z6E1-xIS{>oi;|%Hq+@`(6Yv((O~Yh0hTY1r082EgBg7c2Vw_|{MD~|64+QF+{kJeTQPy8-0C5Br2z%>x$PeCm#V*{=HU##pV|nQ*OuY>A^(t;SKiVFa8zscvUsq?f^sv~x&kK0Rw69nks^%5tI21IT*A%t*DA^5<(_oWTikB7U^D<9V&hEDE7*=8gn7<Y8;`7CI(~bsZ!}k{`giXt%<w^2xr%RB-D5koyH7ETzog*iO5FeJUo3f|~@zbEPNgcx10f>2b3-Nt2Y?mIV0S~@iIc}t~V^D>I4uHFOS^ScIUeKb`wYNB#u|dcVq5`IwE8|5Jb=o{r!(2GL=gaQeOIt(n+6KXi;Zs?a$Q^C1P9=~@nhXb^c`}o0Ivgq^s~$CL4^}mh1tlVYc$NQhhMOHQA1{{UuG<|3(@llfws(!!%N6dMOiU0J$!x4#?!a^1#GAZX9UOlU#Yqy{Yz#~daUYgaa#vbc2p%LDcOpnR<M`#DwM9;<bOC5VC7XvL4pRm)A+ySX?-+VJwoY-)mj1P6@bO9#C_T`2R6;Eb^3IN&>_@#voTcRiSqbb-%{);XRSh4xhcl12n|Nu|kTbQ|)C7TTh0!-I6&<#gPeg%l6TJMiR81UdGM2ez=t7;&m{67+_YiQ-<Ze6*Vh061J~|(AxY!Mu#j!L#pAzI00-Fl(07Ml(=%maq!Dmyt%QQT-H%sJ<t(WhlWbSL^_X|M`ee5<kl2}rRkF~AQ?ZQ9aeBBi6)nLxxG}v?EnK~wU?%%8B#2N%<I_o!62~fUCKW~?DVp`JAhr7|1J$chdTLO5vf<T+N>67$JF3>dTwA{BwU*-cn<^~x}sjn*pgX3kG!Au{N-k3%0@`RWpq`oiGZUm>ztq@aDKLlVJV6Xm2ao!vlyY2JZofJF|U2=*uHLmTPaol+fFP1s~Caoy+@B-YfA5Dkh#E9k0v0a<0nO9LquR<+BQnoG)suXV*y<(HkU%cQeYv_CD>Q3COD<Q`j{56YC{QDa*06<}hMEvs#RR^@s<f>VvTwZ4v2F-<BL?`y-!g%p&$c0CN<;v!31UBLlgYJWIE;0q+^dW32)D5ltC{%YH%4{zV#SHkU7be7}7xDxdVfSNcY=ct^gv73Xaj3au&Qt1%Qm85~3-|vu7D{A}%1~cfQ3Jy?$J(;a=v8p$oZ8pF8%UX%>3aiS@3#Q9QzuL&6_b;&nGcvLa#dLEfhO#IVRl86#p&;doN1NG5KR;J+P)22?R43n09fj^j$4`mPXlAOr;*30Qlj3g%(yGvHDRs-jpCcKiZpiotuaR4J32ErV7q)+#f4)sYa)ZuBGt~2jnVDDPhk>P3S)Ljx85b*&f_D42gQ*sp*R7f7gzDH2ZbX&1-8S$7>9t0lkHdIa(70_`03-0V7Yi>vO%i_lWgP2t<}0lkT&rUW)CbQM(L~QDrno(ml9gI_P02Sgc^2_x@a&di)Rh>KRf8xi}>@wVnKf!fiV^Y>mY@PLB{f|*97zx(C_0kn|y@cVOT<{I!sH*f^l4|LLOA9Oq^eI_jw~gnpv0&j2#w_C5<yCt{vB+xs|WK@qAtkJQxsBe{~~gX)#Q(?%IH7pG}3gOt-`rMa_k^uQvAS6iC5Sc~*_5)G&|_6Z4JCF~yxQe+}WAZ?kZ!YRDs2jja<VcmqZi9DUKi5q8>OE=GG3CJ}2a7CVQ5QiK&T@#x+Y#3JPOXGr~KEBT5mXnAOXVSr5vW!mNT=s1hUVje#fV<SVo?xa2{$>~(|Gs)?EZL?f-wI#st2^W6;e&%S>cEhVVKC=4)KHrQ{cY#E3z>Ee)?G77PdBxxW6pJrvK|M^0vGUsDfcE6+7dytV9C-}~O%h~sZS9R+TttC%&uznf_Uq14e?a=r06YcxHtapTORp@1H6I}4dg5k8!~V;=*9D)A9u9lVkYHSoNuZXs#fxX?B!bgR^=U<K8$N{eCFD=ehf-~}$T2T_dw%i4#O;h9AoGYXlRp{LZK3sh5eB(|C*Umr;B7sTdGvkFCa*jU2q9B>-{;6Di7ep`W9xiQf#4XRBKT+YSl7QkRFA?Gz14^-B!wkq=<UP2<R`%x2e624<~lE|(Ml(&UctHu4e~_V8HaQYAjF_FKqOlzz*L0qLejqYCJ1==Umke8&zf;?z}MreeLbg4r;)f;s_}RNF`o*7RB449;I#9T0ShWu9)%3?aLy%<q^cx|`zQ{p-S+&awv(<pt5L)IY@&uQ8S88%MC}2*Ndki!5+9)|Vx?X}t(~5OtS2ThMH(ewe(;q72D!4yzWW<}V@kJqYguUmMNNX#<l$TYF^L80H9B!<%TnTUox3!k=W9uGtE!+Sv^Qg=>}-2#I#ilSyEHUf{@6q7RXw9(y#lu_S_tutRZ*7EYE$^<>RX|RKKK?RG!9Qx*JSSM?3Yd^^!I5zd7lJ9a;S&u07}u11i-O*d~CW%?`R0<N?-DOEPo3Az|DR^IT7$N#6$c^{G5WMq(pL)Nd3A|JUQLOj!4?N>(J<^!XOWI`k0EkO~4D+j8-q@$LwHzAh%|p_;EgO$@Q@fYQS8Iiw{*9m}n2Zb5{#gATgP*B~reu(##RdqB}VYW1g1xhuWD<tXBjp&!%6Fuy@d;uo^Oncd!9ov@?OHCO!1A;iJe#a{!iA|15-XMm)oSYwN`3CUN3H=mgOXCh%y1-q^50>(HNg>L^pUnx$dl0B`f92M&!fiFz9BhLF@s^w7jvRw!bG5x{_aT@pc4S*cR|&N%P_NV0qnqscmXF9~G5w{2$V{+gJ}ywy^I+Mz%$4%WyFPiGI4R+B+19ORP}Y}j>jE>=tFMSf3l@B5<OBv<V=J~an3B)22Tb+?q#%^Jy$s<E<hT(IILWyEcnZ03iQC++v(yrH@LVQA7KN8dfJtmg`YSQ0<f<17$R{%aqk@cX6#QJAx9S8BnmX(nQQvbd)t8pYMZ&VRPoAsk&q%Aj<(_Nm%r=KamCWoXm#<|9P#Z#T;8W@nKc&D&BtSpFNPb<F~;P^A>uRW7)-i>7rMP1_bwC2g%+gnR9FHn>gHQUoLjKD0hk6Pw!$!kJ2HjI}U8jv?rb6%<`jV)L@Ep@P^R2f@+KO(ulaZG2@te=GH$MuMh$cAi=<sSArDHA*R-C|`%5{VF;s98Y8ual<dK0t+3jIl;=uvl5bViZP+q{|o$vw{jNdz|o=zvDp!z2dl`%$S98xGZ4(l&8j3pnR7BSs9=@?vm$(LphE2vm7NY$i2g-Ykr4n8CuC8Tae3M}te^*>d_dMl>n~5;8f-sSF(rx>#})SyiaowmOt657)k~NaV~8B?jUKGNPa9HGp|ee+u{XB<T7`EJVkiPcqfC|9OvXGd`%oV{r2iA?8f4q3`cDof9Z9v@L+@OqV=-VJRMcTTg}VU6>11z1_b|$W30F;DMttAv))0X=uf&+6jA;zxTZs{=t>8uQgQQ9l4D9F;GaV311W0rPKzD(g!FZ}M))SXsr#(8pd}x(iwUE_gxf}IV!AY0F0(+pl^gaFYLc8mKcq5d`9_s&Hbv9ifY5Xj;rQ-STM90n=^1v{>)FZ+ACNH|DwsB}VgY%IZr#hZ1UujKKZNmN}lC{%unREx2YQXT^xrIv?xNu}i?5<9dx8m$sCX@gS4{_FIag6vtj}~>51jSK@%y=UA>L#v3Ff>NT@y7^T6|5H5Zi!^C2EGv_+IF~EdP{^@25k&=?d3|r2SN~^h|ctZ;Q+s?tk7LK<h~{q?Pt=vA%-vS6S;^6jb}=idj}@ui)OMjEwUhkCZ1Kn#pH}&;W0}ZD9Iehp}L!M&6oB?xaxX}E?MStQ)Ol1h*!4sWzQR85{_PKXX*Tq#+<PM8#tFN6p7AsB}8)u#;DrI-ffovVgzM@a!KwqE<_7_sa?<wIU-A`9HjY9U*5=UfuNfU7H~p*N*@s(R-q^Z-O~?IlF&UlAI(6Z?{2#|{19S!(H<}{XGsIJWH+9WU<WXz0kCSt$*MTe+^*TaDF$kH#^za%1^uq0D>bS<P43rp@nP-F(cGJuD~Z(()2j&C1cs9*`rmsK;9RV<(|1ki1}YDH>_Jp9q2Rkvb|DMgBfr84^T^HG&m)JVwI=O2a7&_DE-T<;-ujV%nxe6-p|`eA_0wPOr*FN?-!s?FA+Ab$9e(Q1p|nKFOY*+|hfqNEF^-r|0z00rDZQs*`_P<GAsKOrHIlYXl`F_kD3{)Ad0@6vclitgm<VyQQK@hvutxDxv{7m*qrMor$oeqo1;>S!K*H1d=!@7Q1dbm?`B#$);5wR9u&Ta7j1LMZQSVToi`9gSNbTZKkv<|S-SY%<dVXe3e5Z*J6hd>)B~0_UExPBvy0|;2(!XX@TE_R+HC6;<WPEJ7w%oYIm!4;S-0rm>Kp_EU1E$rir2R~No(N4AolVJl`LE8xkWck94=I)780z+VKFkkzg6*fr<6s`Ndl6I#Few@%T-hi(-2gZ_o#kr_W(E35HTJ;8=S)+QGH~^ZJ=0?ft+ctl7eF!VHN(&yo-P|~05h(Yk^101E>o(d_TL-q@Lc?;jS$PZ=tm+yxae+ZRlK#iN^iRB4aW`QiloET52>bQZ{Zbu(xnIL8m(Dq>&&=Lwj}&ai(nQhbw&JUKw={b$xMeWX(<WYAGi35iWs3uc9KZsD|<8{_E#fr&cMPt_OU!g>2xp_ea?vV!TU$&Q}!}z6tB|T3U0{Cx+yVJ*dXw}71LQ_M8I(jVx;L2p<lt}SagGR?IJT7f@lo&q2yH$M^3;lQlBH?zSv<ak-e#=1HgT{vu^_Pxxe{(_N&>43Q$6Q(0p3<FZ?JMAwrgMsBhzpCZZ3u+VYI#zyEGEQj$9PU_RIT5cw1Er8M2ltZ~ow&Jl<)eliHci|EEJAv$(gfjVY*-Hb?}jMe)cH2PB&wn5|Qy+%c>Y4jXH3=pa@^Vj@hdVJ6X08)F0py>$^^C1fc8|;%<7*35K7Xia5*c~ozoa4-~ZYikgWZerwhrH8CHfe2+Ys!~H%S(d<s|+{Q$LFys>MP5n=hpx8_IoVYc6V4xM`jILrg+VyNF;Qm!{12#IF+IzrDR##Jv7@Gi;_MtbUNVLGdfEZ)CCT_XF_Dlxf5WHOkX&hB_oo@VUYpiEt4_q*<<VxihwKG;9T2VNxXisYN$Q9SY`BftlSdGmmPSuDzsvrJMSqH1k5YQ+;pE~OC$h$!l^p=BU83YpWC}?!h4)C-UH$<KG+1DPTo@hGS=twRm46P`iJ3aw$T5W0Slg?CMYBqXaQ+6lJTDL%S9{vnCHPzicRZi-I#Tl$TDkjl(|47($%&lbyWLba{iK6+l)T0@Qp=w#rFnhV3!}KB8N|t1Y9~Au&}UET|zZ2q7-qP5#wQzoQXx5X;+Ff6o#8EsHI{yu^kB5jQtiC3r10slV{w!XT>EJo^a}QKF^~BZi!u*r-?4;N|?N?ClnDzzP?)0OXg9RdPjFA|G#`!U;3j6HTS^8|6|8*9M@jpEj~NhMaiq46|K}&6Zsj-Ivpn4UJ)}K&#M~=b{fn)m5kvw-2`Ki?ul@lt{584y=LAe6{lb}#k>9Da`((NQ>bN>y47&X#d|u}DwTRc*DmG;!-B>OsI%r7tQF%z9C`O8J;M*Od3kir79|$Gtx!{^*Qcmo2904gdNf04lb`9hnR0>RZZ~`C{W1NC{vVz?O}yz?zpqVI`Zfx03i`9eIV^Z~7={#}3T|df?O)}*+f2Sd5ubKyE%#25#?$VR@ptb`X*dT>4=GkePgzehkI_SqzBX*H6vJrjmd$#0JmefG+I6{>*Lc4lirl6)YZkx}FjXV{2XOQ(r<~Et5|6R}uChO51K8V6e$xQHZh9Aj$Z?VZJbB<mW~P{}3xUp&Uy--^hXKr|h!B=9r0W&^|0sZ`mza<yHY%jcr-P|4Pe%b<{;4!>NY5ZLuM`?LB5CMQ`6K6K1U-K*=$FRereMrF(-4S)7aSf0bqb#`mtvKNppv`v3l6Fct`;McOKZ&iHGhAuN_mgy6=^gM$?UkqbEH|?7R&CTYv$!+`29u?*GHw<q`(aG>29dIg8yhwZY&uaJ{}Sf_YEE$+}hG}&up90h35G4<>_OlPj$hc0R95pR(m?gG8XvnQuF$^RV4OwG!9bsI2)&M{<c*>f7Tjz4n)M_0`fm`6oNN_Jh1t%-;Iyo*evQE))O&y?+tUa`9TsY?$IJWr%@14MktwthB-2BtP!;NfaNWQgP6PWkrx&W)Y2;*dUgj0w8R7m<iid%0&b!4k+U#q5w4~y@%{F~r^#Z0)BLVFS6?djKRYT&;jr!%dQYmviCdiT3B3FiNaD4gQuy|)Ra20J#uHs8!;X?wT4lT1Q<a`9R9V`Mi@pM8Pdp1GoLSEt3Q8ZVqiku@%gpe7%NBP6NXQo$A}aJGed7924(p)31!}Yk58xLD5KZqO9EwuqzZ;Sh`^%FMDNzk!QlWE%#;pkcb+l=f1Mh{R8_RBi+#`_+vVq?a=<!<y31!a(!MpcNRn%-+&}0jdQRt~z&@jHeI3i#9@YyC+wk(*B@eRZhq6m98MTMcwlF%eFA`RPi=6YRkD)(gzaTXs&4yBZ`MwE!%=x<3hNT4*(Gj|KpHs&%pf~%WIz7&Di*Atdm>qSTSyVs#j_eM$mXw>7f6?<#eV_%-J!_2!u<eD^v@|5Ac1EciV)#{!aK5w<(gC6>F90t*b&mqflxRz9j_;9sfUS><m54n*MhxP<_R0;Loz@{fIGWV+v#W?uc8cHCasE%;g##p^pQ#I-h>{JPlRZld7sWyWsyq^g7;PD|H{bQBdDhA-x)jJa-EYggeP501?7(|*>I+FNsrs#?xKW;_39E!kL2p53MbyT)VX!Rh_j=rH(riKb<E!wu~Didl^QrMOwFvwI;!SGt_!DwHOr-UI%EjoAdj|P{7S=0GvLwobu%&XeRL1Amnk7%V2A0@?pax@Vj)$?`<$VCwpvdDqE{Hm~O#uKA#YsntYfMN^W%$cXCp)^7}Y_(db%I<><+2o$Q=VJu(ljzbXHdKLftnccu9uFAkX}P*i*dB2VzIn&+xFr~$rVLrGDFYV*qk<VCBnp41CSjYUL@;j2sp<KPqfPqy!o&F=bN?AhT|D7ieQ6snuE<Evg`{)a`=XH#o6x4)LG=MTGNJpG+nMZRpp4wYLCiG7MUL46P{0FHl<h>}9&_V>_vv^axPrup#}s6(2nf8;0Q4qi|Ey+Ve@Y-Sh&DifXvoiXd32jwbzO=81kZcXIM%ZmF&w@il6zn9qD<kyZg7I~A646ABKon`ChY?^4DcQ@w&J4cj^-P=SrR(Nc(T&bLJAcJu8hb{NsCw_acO!Eyz0-X6tOujR0giJP-OMga08&qibo*IX?k3*QUS6Ma%OfI-{Z$}91@JGKokKEcbmOqt(MUfWs$ra>t`*b7eWWtMI&zLF+{#wQ)pT`9p$Xsqe^!KgXnL)k_SXIqChzPDMLN$$s6ZR)V5Y`>c+p|#CB2VaK%TuqhF^1VPGYs*(w*q6g_(B?vTDUX2paJ5owcRSxNv3j->9v#5`+*u7}WWY7BC7ed{RT3K^n|`TDkcvoD`-j^B6=T(!A$Ccl4jDecKc=l=*%*jP7WvWyQXbks&Ax4(4Cc(9jCt8FwKU*Juc_cbxzL~;^{kgKhbKmMhC0O2MWmySRdj7U5}PCApF1mb-yIiM&{Q+*#jMT7V8#NT`@ZY`>xHR6z^H)V*t*y|7zjLkLP#?=?MdDM7)6ay6@QLV+Iyl+bL1Wiq7xosnYA(#He3ojfUuIiG(ra^CMyy3)J+0HTRdu&F=djRKF2^wMXA}KNcoF7Y;ZtxZQ*}j=&P9+d|GFA4I4^)t!Z(E)@><RCb==1n=3I+ElZpTRi0!lZNsRPIg1d|wS_ap~l3^l0e0SL$7A7wK{b`HoTJD0`y_`M$$iK;G@YSwFJOQ+>gQ3pu1=U&hy=>6s}w8NZJ=mQC2-OY^?!L7V3$&-Ovjp07&P#9xQj+8m0#7GGOnUlM`((2ic1e|XrJp>2Ugf!KVaQwM-$P|H2@!dK@v1iqOXrw@|6|w4>qLq7w^8%nXZI}qi-zjqMKs91NniSFTZgQ@i014X6(Oeb-s38t0083k;OB#tVZaO3Ia9P6c;>;r`ekRJ3rA^Na1<3K0Lvrsm1&Hhpup<2%%5el<Gq`Nv97y376{t%<E+;_2c0nF|m^hXtovRRkv^`yxBiJ%D9QRn<=!%_)0ujg2OUx2Y)4NM+;mX9v-8P*t79awGy_=-vQu|fwR8)y6q8VCd|BAU_^|+Nl|LGFAl8AxM7Om2eN94svxKUQwLYAU=*G<9(Ua~%b;tvRrw<wTrk&P#-20|#@0(g-~yBw31b9~q|(jmc#sS3|N7j(IM#GaFb;*Q-v_!K>_Q1K*u;=Ss{K8;QOSKSXF>n+5ngoCok+HvVm3S6Iy#ToxQC6;J)Ktsr_2kOBkO`h0!unI%20G)LuP9hO_g*W#N%6ceYhY5^?j3<rT-*iz~kL_E=R2L+6B#<IO+8Jsj);4Wei3lK1<?*5)$b}SN>UZAb=ZH9wE%Kwx_qv;}ifOVIXqtgEV&ynvvWlxHr;r+iz>YW;8P?KIo!=C~ArrBOiW|)~$0O&CLk?au!=M|dHNn-NkC3I6sB`*a4b*=<p|k$XOI)lCn~zt)Hp(%SI7!^J)4y3uVZ2pTH>h1My;)^;0o3Z_3j1;O_Vh)m*L@a_5?_wbVfl&9;U+VE{SGh&)|0Zxi@3}jkHZy{K!-t}?F^G6!4;7jJECzYSD%QmvTX!15KNK6H^qkl6l`~PWL92I1@cflvS<>|rAgyOrwkmv%V!j{44ZX2*)ZT2zf5r@kW@_Ou+wYeF6GBE0PTwY2!urIDvHH}aYhEgm*PA(G=&c-J_;v(V#J_fbHi~qiJ)Ky44DK8=Eox%wYcMCtvvI?964$s6FVovPtk3Zt>RB&@uc*8JUmp+thJnu6~{?E#VzI1Sa<gD-wyjnac6?Ynw4a^>h$#<i-iS7z7xNd{l5ZyY+l{jzDRDc4L~=IFqMMkm}7GcSbgfsNv=#ZMrA}C&|R7G?X!n9#};XDHHlu8HJkcAVoi0v3uuQhQ}8*<`=2B-o+rDMq~Tuf-VEI<opo&({+vAD#*fS=fUU@|00yM9hB#S%7ZhtG3pm87F1b1l4N(lyA0K!UTvBdoyZE&pKs@lcyUC)=5V-Pby&C&5LvkTTcELNW`^KfJGGhjCJ05sE_8$mWiO6IR0)$z`yxm>?w%5fi@HWP9)(x(-1c5a>E9~>iMQtQ^DR|Io&^!^|4#&JMsF8s^*AbXVsOpq0S6+8WBPjIi^Bhxn!ET5T)2q3dKvRQCJoX2x9Txu|%AIZ;iS>mIIYM#H?;l_?L*dl978Ljr&X9`CksNq=k?M9~aBjToQ+xp$BK8A0$OspvdoNdCIe><r9AuTaoKNrn$V>VbwB*d_tEO57A8zyW*8BS^`@mx<p+gL2D`RsRn>wn@TykJfeuy2fqSIYyV*_Rt*;0an&}>j{Ryw=0l@?z@BD&27yv>iqv~t6c0L*A@_aoB9OiQaz$Bhq7vEx^n8AT)$<xLp;w}}l|2$NN;a}-@2A|Q(;Rtiu;o2XjK0!G51Nk{i3TOGUwe!#T_VgUGE0;)4iQpS4I_3X~rD;PWyL8YBr!Hy|cg<belf@e3>Js4(=3d%7fI3M~H`BEnxsN>C-PZa+lk>%3Z%dh}%tm-V!qG6_n=oPBc(gy$nS&Xmy1F&UQNp9MO^=HN0enMPlP~=m5$)#=m$#off<+WoD=r~T>;hg13rQ&g2NRD9a8O8##MMQ(McW9(6KYaV_MQ;W7e;q}4>w&}CKo2}~6UNv=Y~h+>BBmM)OiS_vC_n%<1Z-_aVy(Jj5@ASr;G<p+P2y=(5!p~RT~Lk05K!uqMSuaw{uCbt$^A?Tq=@_sbrGd(P24Y|bYa@yR7$I<s6=^54b!X&eDa?Toq+ADcQh&I&n!t-2E|erzg#L9qwZLtR(;wTKk+EFnl%WXFPWUk5t)Z+dUJ%du>B@_PnVsoRb9-XE5?`J2dYm|PE%i@eToGxxGO&hIF<S%W6H62K;=PvOvotO?TIKFVy@e&erMLJelw)RTxT~!#1=JaBIx^1jX-!J2#fBbhP5+ALiQ1!yrjaF@lxo?qna!dnTMqCkqNX>lZ!o!o1kw=K4(AruxHYYE`{wl0ev!w&tKZQlsqsn;VA!-0}YZYiQl-JlEV|07bl*DM0lmU0^WK%U0RvglIsi}kpvTCANybgLT%Ns4YK4<vBLf!#U>51UNBH&*1K85eU8__+-O|sb@2<UH|+r}538wB{BXr`viK}zBZBF*S_<T4IxTA<Y=twf@ATNBpelO}DZ!rjN4#*7N6r{9HDm;|1Ial6dayR4zh5EYt+6ab>JQ=Hvt&SlAf4oc-{-NSwTo>=>Cp`5Bg&Q>l)nPzSh0f;9N3ZHQ;&^-cWhTjyjE&1P1q;VL5;jh6G)<<O`Cf=q;g2TM3o#ZA$UlC3>{jHxQ#(P=cv>Cm;P0nDSGrIDco@rgN=|!G+RD}*j_YG<O}Hdn^7(WZwA}e)rmjvlv(oInXB~*{XL6Vd@Ig;z<mM(q%`jb8lKpdZgNiC5k)Y#Fe~}0v>7x4;t}fmjDqMni)9%*tiqY6O9f7J86vc?abizCLFf$=@HYYVgjnO8HFxGIQeyeZzwJ#ANYoX?VUMYj6sGKQ1+$cxNZ4=2j}U8+rUlZ)o#$uIPjY1`{J#ReAu@=0qmxAwHjVw1m9g<V6MS*Cqctlw%Npka6>8DxeJH{{R;8cd`3SxVK2b;9w@=z>2f8!JY<=rvHIIPq`YPx+D}oD>ZingJ%-Du>k)zGvMbYkz$YI8Bo{&@p&i|iD&<?_Hz0_`vJYQtGzm&fsw}3AcGhxI3lqrjs2#tz{Y%^p@CWZl{1W1py`YEiV(+eYY2t-k@bt|~ACg+-UViy~<#s=#_sh`3?p1E8p;ODMXcy~2Fd33v4qlOM1_9D;YP=fYE521dZBI7d<rYuhYUD9kWiTzp@Cg0Q0q0J1wSFY@14@xBkvQy;ScmrK_^J@lM=}lExIZND`n8!3W-<A!+)lLQ<`+XP;?*p7l?Ts<BK~bkUY7_BtSuFYZQm3MD($8$VE5-z7VB)9St6vZ4_(kFh*4XalKsy{Sg%-5Q17LapW2d&-_ZNct{jQ(ngsP}(!^u*T&wkI2f(uBbJ)aj+Ghk%0>_MT7h|zt8;SY+#m*gYchEBF$;`Dko?%MR*&_reNByR=5IhspccqMM=!SsaB;aTN-v(PHqiXlR11>AST08LTRG~tR(#%F_6G&ZegME!=&`;oJ*5+lQ!C?wxi5q~=qgtyiT2)=*0YNWkB?58r`{mM_`lTtu8eWpt?bP=X5?#91?c!9`VSV9d!hg!^oE^5Vb?brwvJM=oXDQMq(X|Cj70jNYNna`@I`xt^PV$rO^NW*~Nk3{mMo+!sPsj`3*ctz2>8`Rt`JH3TeHIfHoG}IH)zif<fO10#wLn8!?lvzan&j~FoCCx_o+pE}mWHfkNF(6`_-W8pnTzdDLNuf!>pa#gYt8GU}(RCZbCO=iiH)fjT7m?iXwVs(#zF7CF7UU~gdE-FCvnijSMfqGtklr5wkCcmnzLi~Y;32>0JyUI~gA}z>&fbHRIu!u_j+955B#J_Oa^Rf#>V5o?JH94>kRU><oVO}03qT@V?}cYqto{GFV^R2$He*$FugNc@vHz0MvDS$S6kx)DVLj;dfMX#4M*}<Q+41hy;e?OZi~$Zkf|CS)7U&D<l*6g@6D)0~D}Y6;Vb~DYhY1mE5yd;ubh3u%H<N;(ff4ip`KYZI_3stPX~N)Xs&JU3FdzaTm&1cx?I6fQKf?h@N1YAkvOeZ5f0F%MBE9dZixMh`U8&%?6l{UjLNzN^cm1*Zc=;c>#TZ7N=q`ZbtyEU*OP^~^RSu^U-c=mU)Y710YfQv`g1SwTP^top(V8iQ4gZixYO+`tUe9TuM4Z~C&GqdE1_M|#(Lyu4@il2ji%3aJZY3Cjj7p=50#vez3&q&mJ%Ep)zYO2bIu#y9oyLPTi#(4A?|y46USlLsXgf|WJ=RLQk};`JT`Y)vP~h~O|8vX_>2W@Gy=b7&j}+usmUdVgYRpz|I}i`ok+3el_e}_o2@(2@vAczCIbNZ{(-z>Kn%ch@A9x2OYS||w;SMr9@M!KhbSCviOZ!{BP=;Ak+VNxN6u`bwRZLz*lh;`}3ET^9|DBDV<9hg0y7tT#@mbR^_fTKqTKse^2ja_#rwN>))r$r_$KdqTfwklPU;2sNo+6u=5|E|GB*kM}>rlZ2oD5{Z#aRhp)b=HvuPz6+yYB7wvy@kk!B65yTz+RAq&sBzg#B<=TyO@59qtlJ&-m7pCo<~wNsk>t(1}cR+(DReBGahw;YP4>=5HCJe)m??GPGF2?aQ1!AW?{bC5WRjl7P@_szeGXP|ZU9_JWoTfU^v!!Xn{a=bpTT?aYVpFG^-STmPqeIOLtVhQ)bFU;gD{s1X|MC%|L{%bBi_Zj>j|ZeF=F$&~;d1Bq@(m!RpvQTkmJnlKmy%_zj+<PxR8#y<!8ncrC3EUXpuo{W1y3hSfXaglDGy7VlTaqW0?X9m9B1TX#w248LuITreHC94RZ{}>+2Rm`+!7gFj7>C)M>-vV!Hd#f?{-{=wy5t*kDHh4PVDK>3tD?=Xp3opZBtVw*Kea0}9lR+CdJNd_K+{z~6&q91ys78Dc;D7jdb>kXca!Ey*_|Ekw;tBg;(e)I*<2#!S*h72_w?lkBlqz91t`8M1jRYZTDx-j?gJowKfN*!8+aLd59=Hews<{+Ra7Ca{jl@IvR-x4QF#UrHi9I6hXbTVOb}yJN$RBCAd%~stw=W!tQ**KP7QXV>Yw_-=!Dz7PO*1uj5aI(unbCGVS~_IL>@~81((-Pk3#sn|EHb^O=QN@Bbv1geqx__O=)Gkmu-Y$!5CxUhs^ChNtP37k&)moXm8=8EN$ASGK4iA?vjEYZX)Oig!cHwzo1zrJD3mc>&B2tGw~8So@X4;I5h2Usr|zct3}YM|5Cx>=ebShq>t!Gat0GO)5z<!EIgL{p5#;8uBez#8WEs6UvmqAvAB>=)<5tUXeL+AQ$yZwTbs$^^Ypdpw8GD~A&EIUM^>Cg8X$S@HwL7n$0msMj`qs4G?vIi?C{pk|+65i=iqW<v1+pWNzLYk;F1Rl{fK=m_AD5pCvoTc0{v+w|v6X0$rGPS_&4w~as0@VX_@2&^V6@ojm{abiS7#ZNm$Ivfnqq@W+-wE^Fq*Lc`LrxXvZE@EZ+N|C3p^Y8tFj<STvi>NNy|}3rn;oSLJR0nXxm310q5o@lTmpQJdMkqS^~&qW=_(qy{WPdYmgv!UWn9|v@`5wB5)#fD1EERG0!Wud1p9_*;W3^;giq0O(DSkB@N7H@gAzMB>*@GQ|!}ps1Bq%ZFYsW_<58!+E%NlN=^)U)WM3vgjfMn0iSW4AVR3yVsVaS5N~IXNraf?{xi<@GE4EI4QYs2g!X#Q<i#8HI7uV|=w=P=u6pXh=*ZCeZzia%eo4?-stDCd9PCUpBAj)q$&MT81{ZUa5*zxDks-&l%z+;d7VYN)j7elga07{w4s1&eogANFy7>^G2zY>%6oJ|5)+G7VM~z}O?}E9J{S?^bH~_^RmoY~E%G^#CE+<YWvSWkd0jtI9nrVKp$dYvVQ9{@5Js9}}?6iD9k|~Wh5U+dIi`;AeMUrIxrm}Cw;|C<krFyup5)k+Z4iEb)NWCv_sbj3%qeZ!eNHV8dK64dQ+#C|TkO5RwIS@J|^~1E`!P00Sm+tBb8<z;_*-rw1fm>`6$o&N~FX`5Cvz!S@H#FQJssxc}wJ~CLf`9mE39eZU7II=T+i+=YeySI=ZDE;_`m+U77T*J6qhd20vXm0aYtC1O^-EzG_m<kP$l&q&lLoxy2cTQfB{<jt-XX*{@t9NJv#|La1|~0-+d%I#h&E1ISFsh=n!$(BU<oJX)a{uc$lpH-4c9Cm-HkQ>MInaEE1A^RiLcAcjq(5`;vRO(K3VB3JDK&r_oYc1$iy6b5zF6)m)Go1O486I!tp(>8`A+CNnb;T|EA*u6LtE%3*+HzrwB@vTrd@9u%xF041dTQP`kN52AWw3%7WPOP%@L<3QL>(xGoF@5d%w$Y=q6cZY!y%DQ^uw`|PQmNf;|=U*<Ntk)=M^tznzLTeiIw(Dqx|=g+xPjOgAE1qUEBKj19dhiRNX5v<2wMaYLuZ<~^E!E_NNUc0HuO&&j-6LA=49OUC^U4d-if{@|C{3kwJ^uiE10mLgGOg!ARFjq*7fy8JTMUlX~LLYpVX;YT$kAn7{hXSTwI1br9gE`5CX3`<qM!GN(`mdw^7bTa<@)Si_f{aPaQMCh)qB@Uw!IGNcw?@h48+7S1%y=4Zv?Hy4!^+D*tj6*`JZnRckpK_nIUK@Zxw-0e;}$8SSjRZBH3&?}3`4t1>I3gr$nkKPH3nqsX?Y??F$Cqc&bbg3xX&N~r(NWO1iGfme?a#=MtRZJz{~Vz9F8|U#$55wXRQZGj$~<(0)?+IzRki`=2UG>II_CYV6~aHB{zwKu)(F=$-5ydT0E@S?=koDNF+0(irwXy;7AAM;4~oAdZO$#f1B%EXZHvjjNF?Sa-c)WtIm&$X;p)gj5A}{BE9$+&_M4R!64hdfc8&m+}q4gn;r}0RK_fM98{%Y1UvDsYn%s7ZM?}10tm3;@oUh{s3n2NhT<rh)4n)uG!#SuNVW{(pmPykO3EKFH(bCG)OK=^GuQ%nRb%%LSA#(VD_Pb)ac~+_*0|v}{Ca;&SJS(eqNOelY1|o(5|{qpRc~~cE7GyXf6a9R+%_y`ax~E)8&Oo!=sZ;K^jL<76;5J!fQoIROs>cBE)7IPjZFSBA*L(qMiPZr8%|_{kSLC-2`siU`EgUss9JGp(%B9ah{CW8U`5*bOEv;13c*5X_LX7}4lo)zZ_G*`Y>2pChfX>vo%QDayHkfC0wXP|OD`f~DwPQs_Lw>7S}(O=Q%)R9x?B-m3AFc9Qzi_3{IQ}i1RWf`4m*V}i2n$L8;>B>w*gY_R$ZS9i;w6}d;vJ*UE&pfFkw3a1)cWl@jTd}$@C||P-^!55thin@a;!Q9gm3<(MU?(OO?H2o*qMML@ysT0B9DuTgGR%-LggJr?hXEztP5awWSV+NfY=2M=>sn#LW1kZS6L{CE$gfdLH0@5~-=LJs}_vzC|Y@ciUEc0tc^A|2anouP+;kqG8Azq*F#tMyQAduM<Krlv%;+nKtA@wkUYr;kEl>@A&l1H~04>CBy(Hr<W(k*`g0wvW-UeG_n)oZAc0@8RZ;aXe`CjL{UqNjHa}9h*{n)h+rgflkCWUAgxog3je45m@{+P-2<h0PG>Mned7)IYy`2I(o1DZk@PB~?uK*h`WFlGS%BI9SKuPVjR|V7j@`5p5M#^_IEL4H%bUtVwzIhZLdS|B96KBs_l+xYIK6+C8#WG>|H_^f2kNu33jmXJ6Y8dlIK*rdv4C^MB4=!s1O-dz#&|KVBM0d`Wp_4^LCf8e)RyiH&lr;v%`$5Nb7;JUu^u`x+6c<w{ecrMhFFXb9n>kjHKm6_Qthc{TT}h>IRw0)iy8%IduopzeJ$Oc#>o8H$2nRWW+E61+VC4yE}Q0gPc1MU_eD;%<%Kw6f0xyz-5M(JK(&+iII)MdXHc(aSd1nWe4}9FRwAJBArNY-;bk`Np7LMe$~JWn;C_WT;#WeTwuE#Yr=sb_-+1V}0jXcp`ey*}-gV6pBuy97)<M~|RdlH%l%dD!z~PdA3|W%V&{25MI%V5uOGb7QDtFPS63{S4SJ~y=i~CuWoiX8DKlnmD$G`oi9()EbH%1%?UMs#!gFC=WG^`>)MNt7}<CbP=RsiBs({PJ>UCJ?8?~EX6ha;NjGBQ|~X>PE#$9p7-s^9!@RQeF#Vnh9sprsLUUWcq%K`I-n6l6YYXym~1yP);vl3!?b8#Rk~arw0fawJ@Jvr;{DdSexXqUHE8Ke(fqfq48(bCLSYE(lf}=Pw-ed(kf`=rPb*`ZX$He~Bm*qV&ArcMSy$>Fg_wmSY|e`|^%4rs-GZc>x=lS%0LdsRu4Nb{NQ0;~5%udujLur}~h!da*XTvd+wtoyFtNV3dW$BiIiz$^|v{7ONgR3@lsHN_hBzjfu%`-84;3+`|xK5opR)w-VXS&ozk+rNMs6JWV8sOSmS$|0mAR5}}HFe)I7EnblxPBxV0eR8ddiYNJ|GSw09=AtS(S08Z+63DM-f`LiFPV*9b>&nUymJNV*oh_i^#+@z=!vx<QZ#5|)w!9^wm@eey(Gs8!>e7ls#+wjl)v-4q;_6Nj@IWNdWCoItezTGn(DR(8!zVhqQBK`V}gt}BZw$hdtP40JjQB@-c`b5k3`*Decr}R$xfz%SNsD2t@ScQg%T@RgQUOsrmSo-NDKX@msx#GPPeFg=*@*ta-wTey0xW<`GbnkTf5bw*YU<@2_=E}o~@3;98vnFtzoyeJ(1ZR<gWXz20?~pu}G~REPL+i(9`f!29PA1f$B|Y1Md8NI><rcqbW+S^7HXkG?&Mi_<BP)0T$&qF^6ub`cb}~W1=TWALVDuAQE$twui;#e<Ev-g@m-WvsEhdc(QVM(tTvc>Tdhk~`TMlj|q00H08e?X#t;;ybaR3Woq3if`jL*A;mJAk#hMh%Kd!}q^O;@&>sKGr#%hT%=6-9l{CvQ&rkJ#n2G!=?P$U^4jd5fPdv~S~9M>kZ90HDVG0C}`l)JVq5C1FK_Hq(%CX-JGQ>0Y?(GO@qJbU6S65sY9VW7VWMS8roLVUbX$A_!9YYv5|i*R`h5<R^v>OFg3at0oCf0NLQGZJI{q07zOws&LBQ8*5YaA_b)glKom)hO;*`M3V6AH`Gg%K5P;{@Z*=DAL4cYL1^gpj8@33gRz4W70cyQ0;j!#b@0oP!Sp^-?9EykqIv6ZI{ZMWY<-5fOx`py!anWJj5Y{4iDoUHzHdGPCR-?c!@%>ZM$q<7s^B>Ma(yN}#%=IuuCSV@XmE0ipg!!O2{(N-;Zki3mKr)&CYYgRMR*p3PrqrpBsuq@{R$sqT4>o*s`!bYWoStcA5_itM5^ME1^6RY6^}ZR4R0>&qg<hRn4^TBI-jn6(%rv)v@F0k<)xOt1_!g!S)c^dG|Z*wqty4@0!~S862f)0RSsT+T!a=AI8#aP$@4&U{T$>5m-Aro8d2mEl?cxzmab2XI|`DAO(fMc6<%l*W4#qS;2r*?lWnZ4@9X-GVz-bVJVLk>&-UKz1bS9FjrxwyVVaL6m^w}oD{JnkwvD8}UhKefn}?>hI)XDrwv@VN!r^np#DTU__fQ%w0K(u;F5n7NYbjWGhViG50|m&Hw02IGRGv@_tXm8`Q7POo{JNtVqNFMXZ3ei$iXCi(Pw*vHOslRRgd$?<xvh~S`(1(SDsY;%QDdV6>pD#$p*@DJ7joy^BBqAw%gpj(#aU3zo(K|sA8E^{UL&3m`iP2je+Y-u2)>C7aVHvrG+y7Kd|D^^9U%eVF%`k_9$wtLu&OsX(F~enI+&!4<Sw%KLJ&NT@K!s;n*fv~Pm~x4xzV>3r2-X(Cv2uFWcFs~p~XPRnC3adz|={8Q<@MqVJS<omCI><%g;K8qZc6h7;-)!dsSS4toKSeon}aVpuHA*u8Nu)t8-?&K)pJ%s9?o%VjfJAXiz7M?IorCs7cm{_8x^Cvr+gNahn9mx0DML3G2OeFPqlC;m!s)-6gm2o?x-j$Dz^zg>(1F0Y9Zw_(ZOCC=Y1I3I*^^z;F(Fb-H4l;ISSQ<wSzDF7TWUTM*#3iL_s@t8CN9nObRD4)pzSbQFNAFegXc+*r8FgSQm0BAwf_a6p(}jR3^ae8H1u_SOHfiBKakuOCI5ru<BQizYa=WfM@&3{XUUrAMA9dvFEP(i6`rxlbtC7HH;f3Jt?|{vUw5NToiNwVu9)V8ANa8eWx+;GDap#|Ug!G4#Qjj_0=iAS6C30FLOzPso}0**^2`?{CW*WS-yU+uvd7%gpUg?#cVe57}x<dD{Wh`dcwty*?siD(N0CE}X{u&ZuNBEW290%tQ@`?-Pi93*84b<BKD$B*0=d#4<0Ti;m%ZI<4(D`4k^L9|aA|dPaj;a-Hu=KAiRP%P2(*C+#A#G1mzzmQ@C%`wy69BKzjUm$RvZd`O4vXQRW1BvpO57J56?VxmA3Re*K}sL87b1PQ>am=A94DxA*C`5!u?LjHyvHZB75bpNV(ug1Wt+rY>#d<nfnva&pqJ67|_|L{adQ*h8ux|5S41ov!+qjz?p(0c>xD@s>eAFXbOM#Z=iMB;6*S+#Ox6V!-gIH~kX4CgIxhYH#QdDEo;1!XxaD*ZYdP^`mDITx}`8VlPBA2er=S{o^toZGSr5bl+kA1OtPf+9+oZkyq_jvyt+3mCg$CGgeX{1g`Jis<}(FqU2!p$7-}BMX!PG>#r>^Ylxux(LW=bW61CrlePCw_7%|4uzbrfh-0WdX9`ykrR0h{7YR!=K336n1SdEV-T~L2VcPSPam@500*f{y7R&Mqev|o!`L@hIf`~rJ00oj3do*<Cf9FqB({$G^Ab2ha;ZW@0IEwSTFF0wek%1ES%Kkqp1cDH!mw;!5FZLuT@(n6B90L{y9IOZ(V2ATLoAr!kr3&aJ`v00bSw>ERufEc@h))lDTwF)FRG%AU_!@S8Oj$t*n1yHb08aCCT{+FOd1$7W)!Uyyd}U65P*_wpN0qk*!txgM|T*|JmiqDJ!2%!_(ZWnV78C-&Lybh%3$X2+@UJ7K|0fxlzX8oAg}?bke}v|F`Ga8saZ^c??=Bg<18uQcBcEK;x2FqK*uolzU@7S{n83&OWh)jfwxWV%F#N4;J<8`z*RdX(`@=)10!Wp^N+fm#a6U3xCJK<yeMXphx&4QVoj@bJpV74hmtU)B>no`Q00zU^D^vhcS6tSc#8tT+p)P2s`ATW*l~s$%&73oNtI)N%E$S$TZwp1QM3Vizi^LSLWa9&;gtC37P+v3tHwD#T6}r_CZ|>;$DK^m3{BWv%YNxkAX$Znb-Y#1dJQ05euO8#3c$t*9BHnee6iJN(0Rq?=!)ZmvV}*UG6DfTkuKqM-@2g6u<dU?15c`C>w~T4GNqc?o8m#v2(Y&LbW3hgbQVlt1PTrfs!;_hU&v?x;v$2*Scl9EWS%h9c>e>*t1fM6oQSyL&a~=KTDequ6VglUl<2bF@8;d;lN?c3Jhrfaz_l4>5FC1{HKjr!>_7{bYUQl6hnB!04ALQt8hE4)%abB{vyv}mz3LnT9=#x6_sGc%BN+dxzl@Mrt)_-wn`8T#9#tNcigY-TlaI#G=r5Viz_{D@mVBcVRzj>%Qqb;aN|^LAru><TPG%?ZMG%qKxkB2|<$!(<vQ=LiWyTIhEjIqN8H%H~(suzH#Xacy&jGex(O)w$EE1M314)P-;!u43dxlVfAlocCCAYQC_>e+s`ZAk<JSsZ-@T_KgEj2k4{Bbpe>lrW!&`qR<sP&{L5ySsyzd7p(uMa<y_bTAF#niAmv^^;#iZSZsR>?V7(!K^FSw#Wh#d2;)F5-Q=9VBUO3PRE@;XX-LFU<}UL4T3pvFe!zdgdo<fXZd-@-o0-8WO)wINcGFE@aF|{gFUV6Odv-qedC_;i^vGaH%fAiGjY&%8W0>bPXU%wTM-lWK*Air0b41Vt*`6dwQYd?;-T9FCT&lweW2(0!c0;$4DOIV3z~yO|tBorUnwEZ1p)bKhT7?r?j3X7)J0ka);<?_&EIhg*!Kk+fhM)j&lXgE~%jk*-%kp9yn87-{EN_Ju%D^J-=D<Pk=EoKZ!Z!j17!eC?ux;esjJId#be?46Co+Hi@n6mAr%foAc@S1}UFDH7zrU<7}Z~mfMiz9mE=7gB}wkUF6<$#eNk(hr1cR<)zrvG@HX`5`UyMm{%ckVx|yf7;J8S6L7Db3(06(kiSBt2aLX*_zB9RsCO7;+mDQFDyRvLfvSfE?;8t9*_lHif*}f&mjL#8qbg8!IxsUcGc}d|@?eN@l$^&<v(y{m0MqBAGRc%uO35f?ZgSdhCME>~jsTqingA-mo9fx0EebP%!{t4;^xs1W5XqC|GFxs{%Pc)zd;VUsd)sZTF5lBlrX-vTaWa(59qX5rwcDk0&ZIjkH}rJ2R09NOudif#iQSv8vuS3xzK8yCPhYq6X4jqT>ON|hB`rFcbDPi4TUp@8B_iZP=G|L;+63L-qMLjm&SY5})kLd7AXvd576rl)9t@$Nyu0T)Q7Xk85*D=%r#-DilLsq2s}l+lhD4LV7Ex&r(L>Z8ls~1dZ{;y{so+VhxXUOiG!{G*1Fo}=JealnwpE6p8|=NR@v`+tQI%zfiKyL-O8VYy^LZH)1VDfjwbW-?#(+I?Ov7{rDb78)Q=JjExndq3RY|jCrugwy|Ca45drHHCD|uIkK@JyP7Y$0Lz^V!~3mWyP5~309#~R>$rh66y=}-?W385dba#okhp=qNUMNyh*Ld`}|Y&^U?Q>2+t1*XmNY%muHCd3g?6)@PHUQ@ZIUx}yXWlot`Qmm3DX*R9EA*C`?MLOt-BG1%{*FfJReoN+}25kQ-zVtC3TF;{U@E2MOa-}H$$NVEvlN#nolX3r;R+pG9RGtlPC=r$H&c?DCq!2x=J)@#rS+QJhEARgjH)d+%WY>)`r^u;{Z@b_TG{HIp*G6|ED)Ydu>f4W-sS>HUz!(%5IBysXhEu%{2zhbZcX}`|I~;rgd)eSXO`)c**=1wLzTZ^)`x$bURJC7{Jfx!#=}G;p)jb07&8+kV>=*SJ&}huNY>|t`#WfDtus|Ig9&8m)$xh3?q<U+h<GKK_RWgRKtkYVXM@eh5U=So0k_^QHkw}=ONR9&a1CkPw@VcG<@)dU_LX13C@>(g}M)_QPekI$pA2|IPjmU3@G3ZfXyI80HA^}oN@=*-Uw4{wO{^b7B8Rk6{IPH!Y4}ib3ZgM(;XsB_$rsXk(Sj*|6x%=|EA9WLz%jDE~2{~L`EYxC7CH$~d(s<$cLid@#_->>K1XdGyhgq91ix_zyDVPJlL}v(+Ga?CMJ6h`eUd(rYD;nNZrDp)=b$cu|<_g*$sQOGJp!kXO!-6`TyEdG=lELoOHja5p24U-teI^)Gd)6d<D|oGAB>W2L+Vz+VCvD5MR5Es5stO@)?#-_X4Xp|^1d+~k8-NNq`mD$PJG+5Qw|LHjdy;$+o})Pz*&yd$jp$&CT(jCBV|8pACoxb1rL#}%;q_ii^=u~AyaZcpNUj|7-jtaC0)&ZL%3X0D+Qd=!Xu_H*EEGPz8kPjkMT#yFj1nMTuy*u;=w3^c+*h+ij5<a;kTbuPbuxpOlKus`M)ag2N0T{hLiz1q+f~{luEO+1K&!%_1_ijYc1v3k{~1Nl{V3+qh}5EAxTLp!##H{cPAlptQogWFd<F2M{7y<@{(_~#N31NgZAIpY^@jGr+rz-LJMgDiBG5987;`G3F2}wlYgFxDC>PKN>Nce=S;}>>6m&z!jCMD#zUpUxvNBJ#bK4d@()P}DR=i#n{pCrTU6F%VB%8WtVWQgV=*4W<xx&BNxE???<{7}mz0+=<JvVZp)jNQIq8~_YFwX+iB##I8a~Ml;QT-g|VM6kQ+aWSbR-$;)Wy(*M^vOP%S)|ClyI+wsU4Xu5^aW{-qm)A_9?WkWuY{(x{r|;8Ee$SQZ#q{v<M|oqQzWj!%U(>y%hu;lYz;vi0M1~&6ga`F*E;hs%Yz6jkqki%w_|H0UbY0APJWd#HGw~{hYsT?8GDJRfsyMw?r@k56EEX=Haxh~(Mb*BiHOYnZ{l~p7HrKb&2(UXjaL^GzF`IP<$nrCJ>g=GLM!brKCv;lu|MpIo$N*VUR8o;S=cn@X`EX+*k>wbwtE}BCLK=t$#*$cg)Q)4beDZ$&Yz2?$|F7<C=ex(M)=vrIzD7MA4IkOrdKzBzh)0K4DR|{!3tW`Cc>B28Vt~mw&kjj2)=s<v++s;y@{&i(Em95B()m(dr^6g_g-(6o+>zQ+I5XC>1#I53-?35&BJ_XA?iB(KwJ1Wg4#08TGm>Gb-ps2@2(DaTee2VKU}rV5aQ;|2~6y@86{O_Xc@1GwOP3G+UD=IZPs>#=zI^g>MoEkmlr977K)`cZcYj7kPBUw8+Ew!4iX>O#Ig;n1|j>vx4hR?h+PCjWOb=*8(Z<Sb^!v#;T5vCpciZ`Yh<`rKoowv4&&q2zA-B!b7P2MRGw~gAz4oC_;#89YV@5t2tg>!bbDL%=#Cz;Gs;~Fb36_pI(n>bu-PQr_Q{<8z3fU9F)zBZyNuPiKl8F0#GJP3eV5?rlNetLT!hF59n}-;EQ}O5lY@g^Jx-)EVRpZB$)OFCHm-uI5sp2b&O~SK-jgE`pXOJrslLWnL43vj{<MUdP3K1&wM}MzD%3ZWeu~2Iz=I)P<=Ty=@;7QxRzef_7FU_9NsQIk(MugLz!+Oc>Pj(zJZQlDDPvKjFvum_kb9>#t)vvZT5M{tskB^<x)vNE6bSB>yuEu6@j^$~HyGX+lc<IJOBoI3@vUz#6sRmfT<BI$4;holxicQ712B{(!p8Fj@uW@oCO|Vx3;P3W89vlp3BJj+_A`Fb{LpwS5rk&cjAsjQ(wc~q6&o0a!@74R-L8PWT^U;01la23_y;YH+8*o&DKf$yMqn_C8Sopd-xIcwBoB!@={Fhyp9%a75uZ0Pq_aP;zXK^grQ{5V+Tj5?msURxon|9)<dL*3O=;(AcP|9NPm+PXJ~Qb<?@_4Xiz>wXq;$=8#5!9`Bf&!o?tL+M$q6OjW9KuB5<YOjPx&P1vL)~L4p`n^VMs`_i-NgH{8?*y<`v89FY!0JKx3Bd+-ikWo(*otg${;trBgfBxn|kUg)$OcgIsVcfj|7__@m6z#Ohq>5p?pYWhzE58-yTmz%u~VTyh7K6<kIsNTb|8U^`W)((3ftC3zUy0=>4zlM<TCLbowNZU0O~{^k|%MERWJyX?ThD;|xA0E-EmF0@e=LJ5u@8c^S3$t}Qh+Yy^7Lw^o2ic)WIFe><nBcC_f=|Q7+`w2zb^1IlYKlSsEm4c`2!e?HUEINPwM6YfBp=Ndm`m)@4m7w91S-jsK*!LB!S_tdTCM?uQO^Y0R@$G<0h}ft+%0?h+w}{L!EKSsMtP+kq{(yI)Mt7}>+SRmDmS|{m5S<)oQj6gcU?)%%@M4!b!Mr<eLS-AWF&)7KZ&VTgT{zTPM}RG~M$e_b9J89Q22$Z_aGDN|l+7yl(E6y0o#ARd-s#@P-fK<2CaH^%1w%yleTPN<wKL7Zva=vhi2w7pag=W8timIooZ0@#T}f05BFdGL^#$L~!1kD9U7JD5)m#bbv?T0yON??hSgG9{X`vT<l1UoG4B;e2u!0A+?*gkh;Oa{@L{b$Jneuvyf;qBBLnY#P0ed-G5p}BXy0X?6Q;I-ykt2{8C`FSAO%+ko#u#Mel`(y;eUM3M;MAxsTFC=BRjT+z7^?74+ovvOOD|6@jUM%QW1u&WN*3H2%B$_Ac5ohY;G0kcNl`~{Q*1|qkE9XCGBtD9T``81yQ-*%g%Y;YAEY!o!W)jAS{;1=2Hfs)g#Er#LHr1Xs;9u_{?w==r^8nJfwv%4$e7X6+=57T1cmE;y<>WwLV<5MWpqZ99hXT(&hF5gZLuDC96))S?7ef0iA`|JVM<S0gixYxBuy)F2?GNXqp&CW43f2fZW0~)cK_rczI7n9@X?qd7g^p#YN5C*?L0uNP_rYvPP72L#Q{2F^V!F;kn+#HZKwzsmt>SED;NGQX+V2+)Z0BKw52x%wp9AOY+aHy<v^T{%{8YrqF5jrMASl^anIHdzZCb-BM!gixKNjnsJm=}0(>8l%j&c64k^|j?xaneMABvIl&-7>)mhwt#xSwoNX@+|`Niv8IT%JzTOfZQiD@m6&zow}gO;-+2CC834UeJN3eHgjtEGe_Tx%;+VO|<oyAN{g^;Q!}+zRYLBleIh=s}9T<y1%=^bmdI9~9OG3YexwBoFZ^D5^X3tGBO;_AxfDF~*bXq@nR&2x+kKfYzXw<pIqg6EdHu8@>#o*dX6=r3v-Dm7ZvpYBQltDWtrv-<_Is>&?H?k?%0t=S{W(I)1t34L3Fy(xpPTRS?va7P{t58^q~66>3ua-ntvpS<YIPC$RS%Wwg{Nqtv8D5hwBA8sr?gEz7AD)VN^?GRo~ax**Jq&#Vgx1xa>N(c7D!SPl(eO&avQ4Z0Qw&3l};M`sBK>W~X3-Bw2LNl*ohaR4<3e444O<hcy|n?bp@^7j2rXZdDF=)el9PvPnZ7W)8_ySV3OcM0P<ImM)h8Icwb5;kc;XrR4hX|~Zl0?MjZv!Go#u0dM>90KYPAKjvXDf(LMDC{zVMk6g-a?ibXMJ^)<ps_S7u){7lJPkmPaotO`;~JI-m+#}p3za}0`Q<gWafp7Y|8brk%YRr>ckzlVKN=aVPpduKP+j+nBy$us``|FqpkFda<x?Q9Mx!FVp_qu|4ax)vaf@k~Arerat6i_X#Pfl>0(k^Wo&W75w{L&Tl50)Zjcb6O&@6oI!IZYeLZCciL#8}ea{g)35rpj+U*jP<?A+g@Z<v9@YzP6N5JYHmgi;n7ar20<rw94NqN5K4dJ51C8QAwa_Pa*_-{fo^K%{;2Wqj}A)s%L|hkXcyraq`oa2NujdV3o->dN}*3$$%QN6nRMqwUbED+wB7Ie=UJxI2%Ni|oN*o0?5rI)v4dr`k<sdpo)cf!?pNf9}pCBb71R(PZdjA4Ph^r?l=nSR1a~EZ9Bqjs|Vb%Igwu^u?2~+ZX|&7j;zxg2@FT6g6<$%1vZf7*U0>%tp{vcy~jf&qqE#yC6-&)&w!nV5A9kr0)+pYBVtX&q2cO4tTm7>1lN_USxlvfLni*9n}7(K~pn=N7imi&1j8WNTxck=2MmqXXP(71N7(?%IR5<z`Hu++Q6Mn89<QkME!FN)yB3o=B+;MY~vvzvzZ!3x2ehLzebR-m_>Ppfk5T7uX!Ac{sxnJph0=35zxK9a0%uv2%}sFxH!<*Ci{6#7d@pN1B4coE+@M0byoIl)YnMgk*H1X{S>iRDw6az;S7xeTc@-8b_D$TKb0%<M{R2uI*8^F)x99Jy9E+c4!LS4LIC?F1=Ob@I#%&|(6`R&onB&-(@GQqU78FgLF^)-Y=0)w7B=>BjsRkQAGmYDE?U$RKkf-N9yVs@^aiOA<&QCCssiYzi2~ZJo}N|zB2-ryQ(~Pq7^h*)S{6F#;bzs$pU=ASCmiNz8$hey1#-O%>i@#IYHx<Owz&elu;I}2weV9>4@d}+r?icv3PH?_(pw-j<2JR7ItmQvy5IauT)8f>v@sAyq#g{dn_GAF75-D!V|TJ})BlWYfO8_uN0gGd2HcRRIliGlXqdJhR?{c9F<h=@mB>0S5+c1_8**vR5Oph`bugs*+*-4=@i-Y7ONLK=uv{@kZ7R##)}=2$e<t^1JB<R~({<ew@ZwN5`%t&D=GF`q+mk&esA4x}@!smvd{|4-aRHX|cLsv{VN_gXmjTdPmA`8KogwHq&zGs=U|&o2?2#cKEoh>}d4Mn(l$r-^?+g%v>l$!4dhih2fF<FXa4r*|`yV8XEHM4?q`b2(U%|G+tmnx2CIqgMI@rVy*Oqo5pd@ue38<VG52sz9-&F4N#fjUjRL)S;viT7y*NR09^OL~pqBBOiMl<D`tPf2$fHQb*q%9(S_3_QYhzF007u-BdX~#JROIAeE#?adoDnlSkCt=*9nVo+-pfjTCpB9qverwPqf353hde(UDk`Z7_vj+p_6Qzh-J}W<H(SeQJ^)2=eG{vkuw8|nl*Af#*Oi7&!PV&kk($j^Z*^f<2T~fkf^a}1jPsosG8LvTsIBl13rQw0KP<Qqg_W+OdM$2frPq#?CFgI#cAkK?`EItkET?(no5i>?pPEfgpg%wGL1PCiaO69_U?zUUbEQbjGJgBP-X(D=A84fXK8x(&8Ag1+1*$!r?D!t{|DXDirnHVt`hEf^O#xI#cb?B(L4!OY6sXXWoZaKR?zMbdM=5gwr{0|4$7nWw<@6OA$V~Q!Q!9$Iap3;o3#-+I_4^xW&^Y=hgfV<Vzws{b?W?<S>Nos(0Ih4xw!B@#wgk4_-mfnnql(Jb<1e~@ALT`+P@kF*5B1;%IA@(MNEbpgTR$w!SDB7pSUIlyY07y6i1fBw_@^mOWAdM&;08j#*3J(n+3?v9r-rzs_3g{4OjAVO_*6XXMue<;3y|=m1Ei%cJQc96S?#TCK76K%|Dl`Fn0&N0#0<Qmo4h$S7iOsoJ;e5v;4$8h-!<BrMGlm(p8UAf78Rhz45;3D#uE+dA>dTwnnjH@Vvxm|#zpCU~gQj+7=&PHx(%8J7olLTlCLpTuF{-iW5ABa##L04ASk)>NO6dKbeSGWa_7rDN)w0fvcx>39+G9hRW9hMxIW?($YBr`LRVM2Y*3^8;T!iiP4yY^|1P?ID(MFx@srKNT+h<(UTfWAW1@0sOI-{NK=os^xuCZnBdOcoa_VDmb4t4F$c%TAqGkYw63Y-qaQDCf)rU_Y2Rwe=dP0;TIAJDr!^y&!rSm!cb#okHvmz8O>C*>b^xXuZbi!Mo@?qpzPOF>$Jbm+{$2j$SAE}%!os^GlMZCs66^9xDli`PH1m+s6BLpaoCsgEuHGGw%{%U=~<4u*sa<fct5N+-`$bz^b@@|4mD$*43Ms*(}1kV9o@RGbJhDvm}7YE&=-@@(~$OOrTC-<52mj_x%&d2VjomJVn>UKR(iaX>X1w|3Nm-<)PXha~Trw(*DD4uS>&bM-3e=AIi~j@V3J2nTAvIR|Qe%ca^(ERJPGDAg!!HL+;pO#r@>dff0DxUu27vB9tCPD6b=8Xp!ux_22XFS`kfZVex=PJYX4Zr2G4_fq9@F69V$wzpDC+%u`xh5|vs0;>k#0m2T*G7oG<*_SOgJBfRO0UuiB!Ew^b4p`AKalE)eU!R=Bb`i;jp@G2)K|$NCW=-tRkOOOC0r@lav9`KCsttmg@6|swq)vKw6NuF;5flgx2XFIQbb^UNVa0$!rFvKqt;*o{e34gsK{bAro-?c9zZJCY!!K!!8PoKVZ3mpL_q$sHDPyhqlS?hxs#R8<JnnH_*=%i*lSnjEiXQaxn~~Ks>MS&g&9-p#9OIVT_~G(@cs%`R6!Ej%=1ufi`AGWIwKEw*&G4@B)!&EQv%2_mZ5?u&YCgQt%&AG?Ik4Pv^zQ7He4~#sKkLm<F27}On=ZfRXCvs`%i7$lKFX46v%U?6tbEM-ksM#2cklSGz2<LaPj0y`pXY685(3I}$+|xJV4F7)n8{N1ia%-FA~qy5ZvAXFn^ni`*J(gQSOfE3Z+G*kVbku(@hj_QJ9TUuram|tJW+WuS+fUBmzEo7fE?bKahuKrJ!reRoyV<{e4qAg)Ui~E&VO#H>FSbh%r5%Ybi12TGWN>|5TXc)5~`UlT}wh;ChP>IKno4P!iliXkzf=P7NFRewtz>1CfqY=Q=QWFbIMXq?~=r&hdnpBN$C$HMet}}l9Dwuo%oWvx{-ba={`<ZQb>87pVwrJ7jDukLz0Ue<Sy?$_U0WNC!cI8OcNwoomo1jkTU&<$cTENTa}+tdinD>hKtOab?vbs<Fi?lEIl4`WgI7pFu_dtM8$-1=(@vUoN?Hp8mh*z@$k^WA!0)V2Xa`P3daJC2afXrMbxJ!)6|hbeab135i7Z2JTj1@A&0{OVbWZzNyA`7M`Ky4sZgMxltLT;5%JtOjU0;(5qBbtSg@jVr;%4NV0Lhrbg_Ws;t&m91|38Pgh}jOr?z*sx%5(-nOlRNz1MH5bk1CEcgnb|yZX=8VF8SjL6`ob|JAtT*NF$|F10O|D`VD7vrKg98Fq33-2v(h7gZm7SDmVUSG_g+m(E9LqmstB8}V%{yV<(wm#xfns9Jwfoj;4#W%Ii1F;uJ`v;EG;ZWA}+WJsVQ8wyBM?U+$m_O)SU%Ci&n$t52)9U{uODIVq3A;-)ZoU!A&`PrYTT_#as_r3vLnL|*I%9yn)gi*efH}8=oQ3%`c1l?sy8>FwUZdJ9NVQl$k`uK1&lF6_=<33%p+8I<wGYvpp5_e@qv(o7u5i-y&I}NCT)swL@{ZJ3i(2-e{_gm*9M5FQix3K_ws8Avr9+ax+^S?yuWBWWfn9JI2%>px<c{a0M&0-^>jnhy9+d8Sb?9c3dyL2e+`r@2n9Pl^<dF0wpQ|olEcXwJ%ZEo&<5@P1$U)4t<fgJjszV$kZPEgd+Be|QVH|;Mk<Q`Y|wvv^&Tle_~HHZEs5B<8klv;7$I~^d2gWkvDF2y`txNzZu;=ln>CXx#Y5-ub(nh^3q_jJMUqaw1_s?c0WVDLghhXUvgWCIkap->z}iKtN20&xI=F;OrqL^P&26!k!{Kv5qJ9FPHeuz)_>wYtlu?3+%7L_zUjw2inhMIsRcJ~^l6$J3vuGJbqL9SRVsp84>(uL@1B02;R{I3baTC?cWtNx2P(HadB?cK&*YTUEB3{5bu6G|H78Q~t|dtul&!Y)w#YRkkM2CX;8mt~L>b+c^YZWhuJ!s;LnLH8W>POPsw{3THh*9b*j+g$KvQag^Dlw&_w`V)uM@^?ew>C5b=osylrI`2<1V6aUluv`O7IUZjUF-{EPH2oEA+w_4oZeW%gvB#BGJ*ihZ5`bGj`QPqKiu@U$@M3BM2fc5a;I1wm?5CgPw@NgVd5EIOxf`|hlV?A&XL8O8UC~yS$;Gm!`&O|NncxdoY6UR{=5Clx9izC5gI35|O;X$#<#|49?Q-H<91k~C(6$T_wzyKH(6cPdgC|gv1riZ?B{Y8=_iTHWXk2cmOQPug8+&_hI%dkP1JvL^ms_Mzk_xWos`QspU%GtEnx&HRLvt;`)YdYg5UDDpWkv{4;vzbO`Dyv5Hv(bLW%q&IiHIu7TT_L+>C%2|fQES`ntlP55sBtm)ds7WVHa@Tk9!9B)2JT+A88CyxJ}yiEV1W#qs?T&&M&(F{O9#h-<3QQG8(hZSt@%3*4Djzm<N@(Xkl%aENjbTCx~na!cUMlfSR|XVHxkdB;d|EKy8asr&k{$@8fFWKT#CN9Y0Z#PDjYCKL}<Y>!nBZR?vhDzQMV*L(zDu9mEndvb(2flpv$x0Ui1{K5-?4F%h{RDuB}_l^c!;h$u(ZOtdx{bqk4Q*Sv$6=jcfG|i-yx^R54M@u;oL|;g+NpVfEKXdJ+_E<WsZ^dRjiZX%~$)O@U_hY8OkjX_jUxu$lr85toUH%gGCD7nlk-sg}i}nld}76t@aU<lF_~C#q;B&QcpEdK$8_dv<nb-ugH>Js-E~-aWhP)}D>yY|^4EGz}r4W#L|2avp0Q;}2}cx*Uv5%c^K#G)qYIL{PMjy%i~_#LArWrVfFs`Oltnt~Fh{dpl*?xOvW*>n_OeH*;>O-mW5@6x6YIXU*PYxtb3sY;a7OmD(DkvZ-k3OI$L&%ch*njVrD;t~giQxnmoVTB37Gn|tUrofoVWcC2*95%dBRQ2-PWk4@z9fIuJ;^`z7I0s7Q3?gw?kap#m+qmi>?a!&bP8kE_`*WiKC{l5eZZLNGxP7k8ob<}mk%8cbfW_0l*-&}U*f+aC%H~7rtfeoIzrZh=<Hi8GH79cCIlzEpfk==vg@_~;C>)5j$O#T{K#qQawPqA%5nDT!FHX@cl^q2$r3VU08)*4t)C<@TCD-Fc?V!Ewf=#^R_=Z?H42A&8i;829BY2=^_{<V#EmW*6trC_{@xBsa5;@|f>WZ#HQ|FRe&GC*KZEP<~<st~NS25T+fl9%s_940!y!+FZeU1-_l+_@K<Z7?s^nK3p}8$UXEZ7+2=?5h;i2o6~}r=Ni0me!`icwYIq$E}D_-w?JvqMj?2H<J%^cboz`u0uWgaFftLG3^!@R?59-b@!>TOF&nilpRDQEd7(e1yIs;lwZ94aLU__38yuPtry^|6;6kDdS?*k<4#(i01ooWf0wxSa(fs9bi$fbrY+h%md(looNPmjhRX>Y;TUb&$2ejsl<0C_t1NU=-gy-ZqY_qv7>#&{B*vT7#H2rKy;kudg2PBIF+`LTd0GUmq7B1}y8OJ5hpQQiw>~=9jS50>|K_xORg{3p{B)ADEP9_wyXFpu7LU`y5Hj-fQpnxz-aVzOx!KUIU#bb4W(IEKK|G@8K5{l&?YE9)<}OuJ2c$ObC*vY<mDvbyc7xHs^&bH$$jz`1*Ko?k=c~jZUQAkpNtSVf-%+!I=WKsnO?k3NbPBmRSFrj+7m+V=LHMQ9tzQ^CzPUoy1$rY?G>)E-eCi7ZH@k}Byxho8$|{QE290XX|3lUD13-wx9f~@mh~HU%bP$PxXKFoRU{#=*-W;%hhcjb)bcX{;NwjX=E~@wmFaLCZP*`f9Ue1fVqO9Vi1ZWC^EoR_fD-ruc=MbPemEDH5M3B{sMZaAoQFfcByW-JA0_Mf+rDXB5z}Q^~)cB|$97kMLa90w}r|fQ0R2k`9cczM2*u?_T<-;o8H>9X6yZ8zgoW-YKRZ&K-jUjGdOF|yz(QQ`PP<`)NhZUHb-5jxBYXcOY{*27^+j6lNe5VZB9j=TmtcVGiaP6o~soV)7TW4TdI=dsX9K0q^qI2d^OyaEYMaez4)Xe(<Ds`M#Fs)C7M(8SZn_)*gV`{b?H7@iZKm-WSU?^})C1l8TBd!HyQTQ}t`{or26ehDZjOad5WZ$(>Mb^IPX7~jS2}g`r|CUIqxW*!Zd|B~2Z+G`29#$X1iz}oA$J0xT0Q?Ln8T;?f3`_L(_uGz2y%cKm>IGmT;$Ur9tH@cv$ta}-WMVSn9H>%slmR@p3fx-!DU4M#?0kb_H&u7?C9Qegp8rp?GV@$+>K30)KVx+-S7tqu3OUEbo=`|tni4;UP?7t*>~Oq-90~)n9~|Zw5^3u3Nh?Z9%M6gtXYa8^oGBVeKzuUNCJXbof-fpR6~*q92QG)<HROGsoTM}y6wpw1sTOqCD8U|s=ZgavG_{CgB0=>a@^;q+n`8CIdBgpT>_FH&iaQp=S|*8h(KsTr{v&tDXU!i6kyTxfHv?2e90uFCzGvT#wI>TWTK{P+6sWH*SIvCQ3x^qJXXjJQu|a<Jb*#7;e8Djl+*7V6)1%*V>TfIi%?$<+KXBRj^|yqH>UOka?}9ZB^FmMH&PtFJUGng;TXbC^+hkfJ9&|%DMZLpseu{_AC~is&n13Opfjs6=c>8-uxV^WnBongAw^wo_04W+HbFk#4ym@5~u{zdJe=ygY+D6bfukEQ6oZB}q1S5vUi;7TAm|l@X&_}-8rP+ZOx7W9d&`|qD5(CmgAFB_+iIFyeI9&&OZbp;I6e85|W0;Dc!0!j<7{cY(wg|z2LfvX7Z*-0$M}P@IPY*f|p>x+kj+uCp?(kM-h45I#lgg?S^m=nOyPHMD1B-p&xwA{dO<?{g;nK`z0nB@?WnTrk+!tyX>T39`tEq4fvJZ4L#AhGSUXhl=`@pa+Z<oKR$Yis;u7qti(2iZE@MfZBFnI0zfR<Ly+q&i_@B{a2$@?I~i)_9R=&>5uw<rqMy$>8H^OS3cAJ9n$>><evZT2_HpvRx>WJ#A78azI&y;JY%7g(AMedU^UwIsR@vjhkCnw)WnQeq83o!92sNRHX=(8!*f$fYCh8d>JLMz-=>PG`pwjUfnd^annLl5o5Kg1B8h*fXk-Kzv4gpY;gm5yxiLlME>TP-wWE^ntEtAVKqI%~?wlP4;nSA>BTJHtq{?1&l;4{?X;hrNsd-(?h;HS#c&dlduZIdsIOysP~iNBR3uj9kY6Jf&|kld;X3rMhNdH4I-g8P@ceyGxXVlz;1}H>D0J;p#qyp5e*)s4!~0)HjZgIuD{OcE>dC(kPG<dy(ET|jXmYX*4DYj4;Fht*$!946exDitr5&rVG&tjQ4<#K!eRuy@)#oQ0ZJI8(9`Edf7MFq)SyeOBM;$BRZ`A5fkeqBl|ny0kqjat$@vh(8*zmv9>{bPjAXMs-8f4_H&O_55)aU(3GEg&esTsE`#m3Q3rOm{w>(Yw3V|*fB=(?)gv^w=+u31PVxmo$>Wuk9R?MqXKvkvqZC0gV(^sJBGXll!-!{H-Fjm<rD;P|`%iGqOXRWEp+dL5Yu%&n?E-0MDDM8`ngAAnIl6R4oQ<ID{lgCF2W~-h+jY9RdQs8ZKd;tjgWF{;`cg^FV3=G21lz2Vu<DW9IZOv?J1SwBPb%6N#O{LnGtPRv%zx)SXcUFJ_GhG2|mr)tgJnL4o78bFRH@KMp1G(VNLWwY*?f}D;uQw}HPrb~EO;0%D(O;4<h<r6uB8W1=g4y2zmyZPC0bT1?iLgh-rcC6hNS{E!5gKjxSM2f<#p2S@B7wcm>2cI-mK}FZTyrsA@-R$=@Nwg{4ghoJ&k7~;53G2WcF5<g6vis#8t7`29s)>rY?X@16hi@<CWn&OvoY9H%9!=eEIHwm?A@XYHXCcIvQ~cZ9xCGsIE&;TB(6DMpz7Q0Iwf$v4wxC|dfM+?xaTV>;Dn<_PQNKQKag6j>HVxbIJ7X!A3}fy=mxJTl8VI$gYQX6tzUX8RZu9}fr=@rvPWi?15TQX!MDQaL-|wun;{FL9eY1QvCUlsTLu$pRp$|f8TE;|4z$p0gV!9E2CNtGb7-SUKIaF4&J4teF#?PYzVHTlM>Jl7EhGj$NMSwCMbYlQ=bXMNBk0DR=-+EoE636Ig))mG6B9qT#d{urwHqryLCmlT;?7g=kEp_QTqk2uNWYe~TDIisEcrr1w`tWoKdz<t*_e!+R=EPTv!Ht)|C-!{2t3P+aSy9`#<q<wm?9eMV*?g<9HH@dj}O=tLnFp%&p+KsO95|@j1`8)fmA@S3M?vsH|+awyu{gp*rqw$lKQDpp?6ey8v(&s#L8J(pX*#OQQpnV#N~Uk<NJMPbizq=u?1nX69))0r9>z2hs2q}niUc<#?`R#_E_E#1}GB$sU4(8b~fO`n6eg&)mGJfoG%wv2z1d_1zl-*mRBb$Iz2FVpCV(Ot_wjf`QHPo03F?9y%E6VMoGG7_scRchRaA~si>1GxlILJ;4T+2wYZ`|URF-BD8!k38^HoD*^*WR8Ybys^Wbo?51`TO_)T**Yj8|);b^oe)ZrrT@Kk$bYSF%kw2jrx%}&l6o;ZxJ1V`?b^nTPWglGEb>%UOsQBhdR9MSl|cDmizvN6aR2e^HVQH>f>1&l&UfXZUU9A?n{kNemX;c9T_tJ<fU**q>|ffWOl+#MLHV?U&u-E7eKzjI?elC*GR;8xcEOl`3Lj~LMa`L<X5mj#Eq^nW2_uR}slIbSM&C*|sGB?*>=^M`^f*?60uhgQ&8Jz8Qwx5S%bnYwPG0`=d}bw8dzPKkjV6$!@AAq-Wt{;@NT`6MxLVVI5D!dc|d0r*OPIruf1sFB8q7*^UjfFV-elDt6xYi3R|12#5va=8s`yNm>-;6O1l?<9nfbS=@Vz=j}PYk?V{KKwwiD+4ppb)!EYz0A<btX_zr6^=;*@2l<-lPQKp!=N4GLd&$G50t}4f{ct*H2%F&!F^8NL2YXid^!(F?jZxXe(1%-=1KPUPN7%}w@KW21V2ycX29r+W`ZQh$+RSGf_PX362uNI%gUcg;dIH20Y0Of1&Mgtf}6v->4qkh+6%c!rJ&Ei`;+cqKd9j`rcRYnhw?D9jAJ+mf9n*X)+CqNSJ3$leC(^Aov}l1+(q*pk6Ka2xV>=OXUE3#71wks>HOo_x(kG$Of}s}I2S7^r;&!(2vIry0pH8-*Vc6i^l%M#KERORKYjQu65$P&9r|pQ^lwI%EG?mqK0iqC(=vb#pEv5PP3X$sFT(yuzL`kPGjI^2rcfH&)`Im75#RcC8!{rtceCX1;TzKdPA7v85Fs!Dg16NM3U>Jov{SG3tNn&o)Qk0nW>HRy`P06A+J7SEbbq)69Q06=PJaOd3Q6n2#RBn~B~zk-OACQ`u+IVFh8d{Y_Ev~r*?7ihPIjJy5#^vZa(n5YIEm`Z3Otz0{RcVKtg|Bv;x7m1h9RhW5<%=;H!?yrLg+ydP1n;{K89_QH|kT281!+Qy(jHD&^bM0_=c=*9-3c=pYSPktAT6RoINTG4hwHk@fh_%?g$rxz)2SQbtePKROjk+W>6ZBD7X*j*W>7eq*BN&15<Pad<Z>XO~+ZAaf7#^8^|h+c;j3<Ux8-&fE5Q0D2)JpwKO}S2K*z=CTQmk{Q`6BtSCK61n$=jc`#P+ff&~>8?5Q%`~{S*^=jXf{`6YcoCEw04kEhyz|$Oos`$FCzPLKvI1&X=+_CjJ8GC`wrmCQ1x_@V7#6~Uc3@SJn2=pP<)c;2wD8M*o-YE#KWgDQ7z3n0~GZ!_TUWA&nFg^)5-`3kGjk^F-avb~RoA&0aHzmfQ$mYBR@4$@lJYPz_EFvsj5z1Lm^c;IQj~Ch5TU=AzOltVEMQy)Q1;<bmo!-=V6g3{_%7wc)!+oMDM`z%nL}TU1BtrmCKBm}|IGt3SC!p;bMsCuZZ###s>{aRT8GN$_LZ}7y*020&_5<@@f?}UFDH~2DX4-L>2v6sxZvxdehF&Dk&&l)$&j{PbI4_b#Z&}^=W2&vQcz}4xyW)sUjv;=iHHl}7r-mEx+uDA+eGZJuDofs8_Sl6X_NdCy;w2}2c-0ITCyneai_qPcea17?Kkcsv=#|2+pR+#r5TG5exRrMwrNH|xuLvx|d`G5urxb?1<}TIjhNVb+v><u{DmGXEfU`47{Lguv=m(ZSli%$o&AjT@M!@GQ{+k+bZ($O}?wT#Gx=|B1dk?%(-;1Zc0qvO`ZQs~2*Aver!5%XE1v`-rV759T42~pijQ<bZnuMW$)()DHfrB{){WK5Iu|2F9(;~g=q;u;%n5ns<g!fi=2~2RcwW#{062mjl&N%@h(j6yx9LU(zCSDIyVz(2MGQfY9wttB+#`>`T1GoG%Y@=gt2fYTo39V|~uqDflfo{+1Iqt(p@19L_ok9{H4Jt+GCg7x5dA(g#vYKWS759q$SXdLh+=z)rwehRP#scA1l1t{?jweoxvT)O^99uF+&BBqv!uwl1GY2Ie6sh_Bf1Kw72@MdmL9V6b8YrLCt&&9Pd*w$PZ@9=i98-C)&Zo=36DLp?8-}$#c{i)zx`xBb#czuhLk3m*<{i3Bt1F}_1V6|>do2ZKj(wm1RG>xKwkWCRo(2icK(OQzt<E2AaEY^BD;qZQ?+De@h<ShUtNi=mfvmvgRlI45o1Mnp>G=}3XEgRC<yS&{D7~^G=f`Sr@|`vSP#x>b75knZo7pOLp&G8-us`czIQG=M%vDJL0Ny(ext|LS$^M|0&q!S?{Rlf|)G_|WW9&zW^X6Q-v*-&zLaq>lB;YN+o<F22QzA~|L^yvNs9L1zxHx@CvLl)eD;64z94IoqBu;WMdL(xpD<lcxQ~VA8vUn#yRx}Q^H_QLjij03tQQx+Y7TAL^qQL;$-EdejW-4Plx45|HB*+qd5(O5*^zMp3U^|5@W0sYmz+ydWZ(Dn8A6$^Y@<1=D;)pcuW$~w)({bx@F`tFUzguK~h~3ZmH_{KMpQw7_WXll7!5|qSDT)D(+{QATd;sa*x~n8fB08c6B<L^IKVCW`wJ;fj0hu^R%h(pNZt@L3H?<jQr=_0n@*4&c>8dNu5{@U}{D;#v06Krt_FOtS#_YGW895^!Bbb&Jh!_$U`CMB`!Y4+P4h@Se^)z=9aSkrW>q|>OKI2GaXghxx5i+JIMMcO#6aF@YaPiHXlqhdf{n5>|=bn9gE&O^PbGRwUIm_Kh#!E6N!0&Ds6%M0tXaFKbrnM^BT&Bs%CLhm5Z6R7)N>PDGZh5_B`Suug&!lRI^8^_&4yAl9iINZi;v?7s1o56B7FVNrv9myM%P+^Pd*JK&>XntWbDR$iNzXKk;YV^6HBPAHdhgYQIt+M!=3%oYUBL|U1FRb^t$KH6+r3r<FqPeo*kt~4r4Lu!hFh=<hC&W`sn>}6lsbGry&#@TuNtS<Dn|}auOC4C|L?VFr>N69@-TVda)_rN{kpiqjc%8hPrbz)3q^5RZJB{#7-;QXHY9mf9}_0$ljA~GORT_Tuj^6&lxpoPNS*zve0ijy3X9VjLhfUv!mI(bMlZhrfbuPnx#m5ztr*+Adl|!0^dRxyu-Ljg5)FiSJ<?!8ilx1@FwxVmoPrbSn;Rn`<6UVN-<6((<zTxcW&VH_f=`B^Wd4(%PO(K3X5SsA7VV~!njaVqA?_D=$@TT;S$W(GRK<>gEHsf4SQka^n6<|YQ7~aaF+*P?U1OHd63AU|O5N}FYuWXucB|{!vrLUo4`R`4!hTVT1aKl+qo*C96^jUf`aUQVb&zCQOqM`b3J{NqloNOLp|7el<8O8n%Z8ZPgydRGg+Rta?@6LH>6vS?$3+rpC{iLZ0%MUb_^-uUU-GLucI}(YV1VFlyo+I2bl1Eoil^#ZHhwd+#`Lx?-oz6Wy;hRvl6Mx@Q{K%anhtZCe>~xGht)yPpb=YZOoF4dpgD?YxRs7y#;cTihFQ?U1!wsRp=iJ;x#3ak_6LM`Q-(Dmn}oU|`ItMA^fB~tl+5CO3;@Nbhil@*OIM6LpN6Z)Gs=SgiqTqKI56(nc!621=uxE%!I^)W;KBbqV_FpfThLA=RFsN*omO>UR#lBfn@iFTyQ+z8XiHahY8+4LcVWiqQ>ri*r@v`G$1|HpKHOB*=G)%W;QB2YghI+Y(Z|whDUjlrr9*R<FdZP==}M-PTyoL=ng*A@gHNJ7%I8>hHk{A$3Aj@<hNjZ6yZfE>t@%%}9}@CVU`d8xC3tb*EMDE@;C@~u^2h<}q;axQ9kqZ=AuWD*uT4n`YA7+(JehHFetPjdG+c3ERRni@WCB5pjItj(MW^+zGxNMe97nvu0HCx^Lyj=U1S;K6eJm9FTeJU0#cBDoQACjv)}oyhZvXl47fcg?s)Asj;a2{%q?s!vcN;=QgM^Ka@9DUxfm4U(8%r5_ZdaIZLDYC~w?QZlfA*)Se4fqAV<VPtp)ncBV%i~66nI($!H+7!x_YR{EDH^rIE_5C&IQo_w$uDyO4S0g;`rE8bLP4gn+)KFnBs-Y(mO5+UTZV{E>>aos#Ln09{3fgx{oBT-;7ccAlHKe1<1_g^d8Y`gai{siS-F_Q9z7)%`x=Ii;v6xU;P_?s4`Kq!1-J$x2avkLwaliY}Ri~TzQoSN;Q%4L}-Em;K)fKCX2U5kr8Fq9%_dxs6C_XgaXX9RQl*<L4bs#5W_8w4XhN`M^Z~A6|QR!`$0qT=n@hH(3pO=rH56#`?#osYp}krlqt<Pzd#oci>qR_;a<X0`g8Be8BTAjoo=fa5hOjtL!h<=9BpN3IXI2q?H9Nc%`j;K2rYv9y1;K(g2aoJszuYbJP71PHM|D5iON4>)CFeHFb`;A7*CTi&$3w(?)rNUh%193sM$gzH}N@9-nwRJq69;V3N|xQVD-?+<xO(&fyAUQo1E_sX)RR6pX`ktSG>D?PPg7PfM$<Wj1O#aF(AgP>3crV+@bPV#kWu4*ai~@BgntrQ%AuDTOuDEa(PMr<BpKy#atOECcqJ~e&Rm$lm18{2l^GJQFt=}71xIzHbg3~F$xpBQp~r0z><HbVRVh4g)NG*srTW!FwfYmotj8w!Ppi<P_Aj;z(4al#pGR>?lIk9GWr=Djj6Ua`Sv9%Z0V><tcQ3fq1?WslS`f>IrKA;Yy*xsjC{iNMM6Ue=@FIn37v=QGg3~>qsm&lsYj(S1%SiMcnU7HE3%yfPrA(y!t0z6W?_xrx?RXp9|?)K4EKyjDqXKJ&~xy9{+tl%l=L*gYrCBrSG^&Ov-v%^h3KKM4)bi@@}u<CZ`eUAV$6<>rBPz>;1t14LACV{J|1>~U6>e5EFiEUI&%$y_rz^5^OO$!d(suKdf`C@fMj5kIFDf<6)u5m)CCd=Yw|6yxm*co$=1(sh@+ms<MSMD0fk6O4d)71K<C#@hd$W=7us=7BIq38>djQS&Q$W?Qx6QnfCNEcZvF)P`s;hIq8^gyPy2TCY`>48aSV8<FNFF{x0_Yicgalze~54#_X79W8^B54sU^6eBhyOa%cjIrcS|7RjX!qGB>FSb1mRO>W@)nm8m6e5PW6@_Z4&fhJ&(2Xu!JtOpVh6a<^US;1k%c*XkUXBBQ^4O5#fhdRgXK_RxeABIYNwhbmCH|op@2bnjo9lW{06ELzV`Rqq1ZTyFF90$M2DJ0g11*5_R9|vc@+S<kv!tfpC9xV?`dYHsv(u!N~o&gxB;?xAcRY_IWdynORVcggC$#B^u&7{j?-~0SpgI4+waF{1vX{WhNLwf|!d8b~JqMsDx~KI6H#J*X)*U?|x>lcFU!brM#f1l<=WQN;T5-YGijyXD^tLgc-FDB_BFL0}j|3liL;hFA9++ZBluMErCa`{s9W)&VQIRy75%xg`?o;Ifj^<0)`dSY7WF@CI$5bJBr*D;unBKG_1gS@}F-##n#q{I!QyDpbL04tti!Si$(OBsY<ro@{_SVpz;V3r68_4O+HJlgr#}hHzkF9*kuH=Owp&!i5I~7g{L?`0P5q^E{->icuT5KP0wjAbj=?EE3GfMeQ+d1JRDTDH;ED5u09Cac-J!;D`2o5;-fyodV%JusbaZ&olbF~EY#IXl;$(6oPg5Y9OFW1Zu{YT?TuB*mKL(=g8w}D%H&^H<MKI{Fm&x9JnsN!O0ciX<j1Y5HVicHJ6TNc=U@ZE;zQQ_<%vsF(veyeLGwec)tWCkLm-qJltFMora{;nzp`?ndfiEe$_3KX{y*&Q>!E^bgH(g$l!4vwsV#*BU3nR*a9LXzE%`!upwbULwt-2+$DhB)To%aHJSzb&{{d78AY;{n<%@b99Bt2#wS>I$OB^g~t5oR-n$7t?RYmDf_DY|avE)?MC^7^P{*WfE5K=*cub5Y<Cz3PsW)V-vkxxVhPGwXa2L7l~=qN`Vp{+({RLBcgF<r)h2v}B3?hK$H&KG}Txj@zmp5{!Iwuy$i+E=~+(kK?48hpt4psF38iK(42)*20Q(Rq)ol`4B|VZd9~S^FbdMq<yThUU9D%!H%-*|JpQ?D@J{%HUMq&gT?YzoQ#UmH#8dAZztH1oi(<>bYmzg<2-#(OxOW;gb}GX+?oi78Xf00*HSBUs8mWs#ArXGP+1OKm`Gs?GGE>=^ob8GG#&Pa4X=EHyr=(Ee^z8X<&G(jCs_Uy!Et17oW-^rvp+V(v*E(->w>g&4-M^UthO0ei<JkwnkSEQSv(nO8WwS<OPUSE-!1ing@DgxjWE(YhR?<Ll3gXu0k<1w=)X8XG9)Ia+!*L6(!-Qw?;d11m|{Oqe74G7Z;8Y4e#*O8_7Du?osYHyodFeL%z&W^IrzIV$zF_7IkAg4o0;^<*02wWBVlk1IAM;D<CNvv*ocI8YC+Q0Kd%nXB5Djs8|En$uww5H~R6(3A{qW{uqtPQ72W#hOY$&I1h+2Bh|xICW{l*1z$avf|VezbrUg$_$Ay87L<4jM-A4y8H|}4-ur*n+Xc}X2v8*(0x#Y<vBbWH0rwOrVpF)N8afHAA=F|e_Gne0!vaa5L=lKr{b(4`XZ3VMhE#k0ymxUoN+@Ka^p%tLWjC-V9Ck%+V)w##C?OhYiytSB5ihRIVMyChOZKQlm%t6Bgnis4kvFE?P2UI-oBzEcI~8_%25y)MjBLPfSpFLb*#OuT)a6?$E;>|gCg^LU@J0J~9brVmMfk2tiG^)+bf7{*hXhQfBN90rF}R*E96_@>kQ9#41%xB?6V66UeSY1NR0ChyXd#DE8<o^CZsPE%Zi(;^-+wM6)q%n}CkHlbp;m5kfEb>T&q#f<{@Otioe&vB!OVKPH!|bve|By?U**rM=IxsY!et4iy}YcNjBmp>1*bvcY4TeaQ?gqcvz(!lGhml|he*XlL4!D!)a;12D@YCyRTsaJwc|IEO2n#uRXB=TMMZG1EXMG)e@L=|OE?GvI>7s^sdubb@aL`fhk@7>DZ!czH9Rl-Gy_e-Yof57smN%A*LQT2kuA9-b|YFDeSyBR2*{m!Q12~#!<PdXy7;|QeiZ!CS%hl*&!v_=oSM|}A$~6+2Sf4!F1|rL@Tq6y%Mie;BfYX5nsS{sH(_KN0YV&2YG7fgRVUM3e8<K$MrHJn_;2Q=AJ_;V%D&bPtJ5%fRLYiHs3dtt;&xapmt-}4yv?qvz87|8ks&Y#O}r7cQD}*?g7|$ji`oeA+`awO{{sesjm8ij3)ZbsO_K*wYl~IeU^FLF^-+~-)^vg^IT@{4tJ*f&yo;==Bv166E0kN4w>7nu)UpRmK?UMiMv=8#k!HIQ^IF_BWTnu&5ia+d`Mr~Q3r}{f_xdBy=Utk>!2>S@Za=Q4Z(Zi>mQ3vrp<k@2j6HFCjJgc&dz^>Kyt1A=J-D5M87eIII0;q#+bpr2fI1yb|HJ|-chGL^6aPvp3)K}-es$=tn%9KJo(=TQJEbF4_}2$K1fLXI{W<MkCj)!S%AoNeA*8eHlOo1~zzP-s^Ztx)?GR*ZQy&ZK&aM4_w{KMjk8Nu)-pWbPVhG@DEhc%(kpu<S)Qd|q>b=^zCb>0S1Q*oR_BRQUt38Y4p<Hq|<fHYMxFeurH8JJ(Gl139_son|Tq^Z5MmHtPt@g*H%xCMZsQ|bJErFS>yMN@pSu$x{myVG9{NjQ5VoqXxj#G#R-Bta8?gGQ)0JGRERWq&nH)g5B2?)8kx{<E6VvZToC8`;VQwsdGs@n;Cq^aNsZw{fGBi`5%3w_%>cWnqAgNeymZhslNWJhgzu!Ctp-n97z3}E2n91xX9*AKtan9vELi-Xym5rLKe6tEzMR`$z=p1hegTNXaNk-z7qw#X14Q(t3+u2B2yME#HSHmVq&QCzXv*T=RR*0~4@u0RnTAe<^O*}zxw%s@-mi?AKEaMZfUd>8+;iK-LKRwO+_rA6vA<s0^5o6>p;?PFs`?6qj5q-KfN$G>$HvXb1#n9?NhNH&3i$z}biKtTUeLXu20LX_&xRC{P5^PjDm_Jj3+>{0t}*+&K1hFS4^euoU(nd#l6dfX5-V;M0bV>e_&B4d0l-me!i48-FBKx}v0Ust;j)k>++iw@7&8S4h#7<2fh)Qc3&9C}7NQB`53^&0=Cu6s*;lI}6pk3@3J8J)Cf6wrf{xAII8HO$HP=JStasZYqM(nX>yH3>e)&=Yzf7qum1b2a5~#)_BGHC?d+sAmqDMdK}HM}h=!KCSl-hSto;R9??|(0Ut2EJ|}^|D>Jfa|R3XGQ2Us#W050tQPz52jsBCEg#RBrBK&Q@O}EO!AjubGH2EwO8ITe{Ly2lT$Iiy_I3m-yp_@{Yh|d~fKKY0_!b>ZmMZIv(^t8#kwB8Rf9t!AyN|L}mP|;}b*K^=>`O|_a28Yc?w#?2NQLM1Opi3)!*iz>EjI_+mm9y@nffgyb>zAUW{G8L=+GuxhA@ruQk}PXSKU4>JPe0<YH=g8Ma-1Wl*4uDoAmtO{3g_ChQ9dCrCp(IK(^vN>x^%@U#6?JxNK>tnVfc3oUL*yWOEt6Rgm_!TdkZyu1qRxeyi2NeCYd5xt_7BXWbUOA*bHT`>yX!>->&rn)TXigNLlgy1W#aM+JF#7%mF`HwQdDtMF#M0T>ByU9jm10w847@T01y{L~3z#d5eQ!D*~#HXL^x!$D=AHnLu3hGZjqteW#<Hb8Bxo0e2!kMa;kRHTkJ!@voJ7Qwv9-}mnBikNzgO_>TVWMS&^oY|dKRvESYy6me-gE_ao?51aTsTpXILrVwk04)&B_%;eeyv&7eJFfmqxa?wm@6>n7ia2`M(V|!J$|wfGL7~dry<-JMoH-5EfzAMoO8g^~(0)~-qx>pkrKHDLJoSyOumA;wP}ON9qzZwO*XUc#9aRx;XC(z9NdjELl+Dn_8;D&wD8VESgBM}I{jXdT>1xT|%SVDiZyZBh`mxV|4I3Z=*JDNX2HSCi>x8D7b|=<u)u%kPwVtc_ni~U3oBFO?)P-4cG)7>+$L%-exg(4HU^0>46$x9UtZd6+4>+93UbCWzh=MiFsxqbWJ?n?T4Q*%U2%x+U{pRx?759<aBMkBd^XvMT&YFsWX_Zie;X)ObNDoh$q2_P!zH`U(>(GI=Q$Vc?3s<T8^k&~-o7`b_X4Zb&qSypW^9IaxQ=?m8Ai|!H01b*)?zLm{2(ZNbipb|y;HVdYqs}6>^Gi@1xrZ-w5rXv6o~t?mj#d6O3aq)+3>bFw$RgXsb6XK1-ag-%ms>+?U@DY&!0h7i(U9LVvZNuTS9yKzmJmbrPNerF6nzxWh|G0ugv>x4(zsyA2}QR>X~`<WZ$J^p(pfH3Y=pgQX?1%3kN3ySE&7vlQfLG!7!8P+2~-ObBpOdZa5bdm#2UkB0^3!YfMynLt=zc=#ovq(3P89!!8`X3eAW_=_`*WzAg+r^87W7U5%+l7&|Q&x5%%=sGeMn~Hil6^?7Ru?y5So0Q>SC&@nir5iod+M^+msozt$2bD)a|qgb4(|5+6i09$7)|R2fBkI+-F7Zb*C(>5Kf$^g}_86kWp2Mb1Tnq-e+zE_BsggxhrM55kRC4+SVO2^}3EmiQ*!ZO~z59F-SV!D$@UaC<Vna!j(Y!RiYXIIR8x8|;Y$sydojk<aFxdbljWs$@b|Y=tcM35<`9n~2BE6LW=u2BPN4O`vfWdY4wvIDKc3=<^zMk%c5Ju$$#U#^=3TO)roo_bR`t;()&~$nOxwMa7N8=zx&TDBH?(Px!?!T4q(n^9B(cQ0i&_G^c2^lc*KK`0a^nkAx44%7V%v8XsX=$G)-9eIej9BYflP|KVpbM^I3GAgU8zCtV`V@axq}goF(w$8=^K^nF4)SGjYy2DZXyEb?ipS`0A&of<t_F%FbX8ms9sWZWm*O$PC|_w<V_<0@W7{=}h!u3s`-aB2T+WswZ_CK$LenRkXF!{#y8P}m0rpdM_QL(HE%+y?5ZfMLA{!23NYxprJ8*MWONbXX7x1+#&M%xd%=x2@o9C`Q-o)52;Q99%1_-&SC_(wa0*xrH1L%{N{xnRQw+aOoK^9=K&PT5&>$>x)lW{IS+j<@wF<o#f>n&bGQSr&G2j?+2SBkxM+o&OGen+1@WcvZXtshiLHhQ#<_VJ1$*EN{h_ka)wgovy-SGe!v{=4B+oNS5>+NHa+*lzK_Hv8+E)^TINZu*<Hz^T+*E+j;oiEB>7Up&*|!3egBf^^_<|eepelQw&tWvn$dmQL5|TJ+-CoW0uUv1NkASVRyE)0&sH4Mip!Qh#xRKkZ3m&Cp*DaFlBWNOAIt52uE&meVeiop-E`MqE<5gvn6SB;i#=@?W?jok4WtS`D7P?o#X6-6&#Dg~eFV_fM|xhSn|OuwffzQq5y^@ML=OKC_QyapCK$LaR8KM&OwLpjfZP|yh7;<;;SD?kv!ek&0~@+ijwrFkl4M{FO|l*`0?3usne{?=Y?Zx36(7kwbQ4aY9{QL=FbF=PHFB`Va;5|VJ*$h;z`n(b$`w$*Y<7gl!<5#-aonK5L`sn2UE|a2?hr(8?+;jW^r+d)bKY4-aH5BcsYL$$Lcu)2yog>YLt{DN6hPF%q<9L+3<WSL(dL)L=*36Cee24gqeL)``&ia1!TMykM<IL56~9G#0eXUav?cxdaudH*V^AU7Ymg`(x;9?V5z)I<@&K2+9<A0fn?Vw{8|@d>-n`v2vYf6aW-{a5E$S~rib50kt6LA?X#+xoM<`&}Cp1q~VecV6`*(?2Z-5vhINJFb%w@>^<?e(i?$h2tt+CyB3T4^Br;3eeI5!y<+qY004vNy9H&D_4TallHx+F{|q^X?GpKS3}gX@Xv(+i;}nN&}}6NCd_p0My}paiRQyb0l{lZvH%x(aHI6k-)qVWvmJKO(_>-P|JcSICD9qz9%%Av3sOCW$Uk9Iaz-NJ-nBcfHf%hG_>F($|PvAR{#ZSFy>J%U7`BA4CC3Y$p7w<WgL5skLB*M6NN=RAu^CjUJ{+pSs@o*J`R<QbkEu1rdD-;QKDK>zIJ&2=I5(`E<lwH@9vN6FMWXJUO@xt3Vh;J{FP)_-SH{2<>SL_yZ%ts)B?g>4?G|Pbp&=rMWlAlo*)!Y6KoOG*04KJy)04Ms(!J^j0cs%Fm!@9>w<uXc_q`3=+TsT5Xx^%$pJ~1f<Bn^ENqfZ5WotWeT~dPYo%0bLdgvRyQpn1a;ta!pTSg!Rt`%s}qW{dWFQwmg&nsnfdgeaw{8y9t^~n5Eh_g<g~-m^n{ur_*~pb`%qcX4zS;AGoEK7`5Hs?dUpLt>DGadPKM0#bv9=Q6xB&xq9@*Rd1pnbH#RS!CIvQCeg=i^in#ZwrguCcw0a#Pio#N$cMR{fky4c1Rx^%#G<pWvxzbpF1f-5p7boZJDMxd{ZH9)SE;;9v&fY;Mk#mKp?qu*(41sjmL#pTlTZ#<@z?>9-+L-D_%Kc4QC{)<?v(&>mUFhlf%w?rVwK*lc9MM_+e}bvLc!ZUK3R6CDFb$}xhr-z+oU0#goho1t2D5?0Nw=YvX)izkSbQtdg0=lP;!71LhVxdpA<Whn|2wYq8-~1xfm;5t|KA~Ilvovji5iBo_*1d#O2Bu1tvg`;5zPr+J<CCe3&88lrO;(A+l@|jRopEi0u$Twav^+q6(nJ41Dq@PX2yFHF3!YCM+NNer;WqWtZ3TEHim+*-8PXo-0;F8gWZC;-EDRourmjPsQbc}a73@vBui)(wz@0qGI#~6+DCa|DBPX8=V=rj&OvEa<tm~(4YZ<m)aW6qE@6tnQ1*D|FC{SH_M#Xv=<&SsVWf`S<<)YvnMq`haSx_gdAKAc2uh_or?YQOfu@`PgL*<6Z8L^B<#5+4)?->HYH&qho1`A+y%=Ts%kywm4%8^>&Hri}A%!iX5VB>(bhwmUB_bD3IM&fe5%O>{TNCgFh4K9juH_)Ex3*x|z;UuN_9(W-`gM&FBH6_{{gA9)FtY{;ZIn@82|wd{B~h0v$rGyUzWAm5(cxJZgF_7}1mwvt{-Syf3xOCqYsF=(V*R#ZWH`9hw$id_f)cEg;pmHQB-L800t)IfV2`;GupTGy!vUJAaLw-oxizXJ1O601CJ#khL)y#D`yX!F6kW7P!tWcqmNhAWt$_&yR!lQ=-h4$OZ`^gWM+e!X15kDr83RO|=^_&rGB^`^#);%?9{*W6TE;eM44uEHMm5&NAwo_1uSb{uY)a!(DWkyT4+cTS8AV%d>w=UX4!{uV=cWP?T3!Dz)I@g`xw{p?bk|jFS!F)fg$2>iu@KQn*75nJRs@NPKii)g<;R@<oOiw><(m-gPi$nz#gCZ!Og^$oK|(*yLRJ7jOkwFJwVHv-vgk@{N*z{D9-sCd)n_;$+&oF>Y6Od>ku0BQBC4?7(W#hbxQ90oD1HAdv<IdDh2x^qJj&pt#)FS-$~1~EgIlZ11!Qn3%oz*V?l%he13|Gz7kfH2a{*L+%}MMW$A=<EeX2D4&yuK%>@*5B#JJXeZvINXZ3K4Sqlp+6BRs;KQ{4&0jGqs;9SQ$tQ9A>_=1bZ%V_-@^h+;!1R-#`A3<TbOF|^@$EnoBaVkf!W)My3Ajb&5z>q0tNM}=AkTSECOyGfb`?Fv^ZII7@VG7vY|SlMVbN)X$DHZ!9;>Dhiroiru^;POeg<j26Yt{w#QQb)aU-p84Eq)FKVuprlP$2`13n@E^Ol@Z0arFKP97AckR0o`Ne%SO__Sa@l46i~rPf{{ZmNQ^KPR~!cglu-n05i*QLY=WiELU<d`S&V&DdW9|<gDw%o76N^6`A)mgYzwXL1TUq(7Fc&0sY3*UCsrg(NgYTwz--c|i$5gU@um;XtvbBQ3L9<G{xb60V=jPJWRJsB)tdli%Din!1VoPk4H*>5Qd3BK;jR<rNfwNn@Rxk)UO9wH<Y+O5nL<*TAwT(Z2b@mN@Jg#P{8Z8QJ-YgjUWyqV*l?L>Vfu(Km&U8;6;nm*W%vCHbM=zmJUu-rbD-Q%bGKjpMRkDHBdb-;n?wU)ml-HjmFKV{dDlDL?8ZP6d6m&TWqv=UT;3>aG!lllox*VpCg!QsOnR1wE0PR<jjPSSl>2uMccEY&>B|bwgAUWe!|zrOuqc}i->R<02`S>0b<8ApY>ws6%iPmW6i<JGJS7o^R`{pkCY@`kO@r~)gG0HyB5`^%|L5(^fU2ml<_8ir6val;!|ZI`QniE3tKyz(3*^b{EBKB#9WQK6YIq3V0K9d3H@KQoHhh7QJ0jqh#&PFNf+M~m4Dego_6a$bdtF`-2PY*K1;DIhB5{2nlOte80HoBN@&Gn7QvEKMo~C#}Wiu;@Bck2GC4Z!qf88+sG8ItYI|&+~O{0|h-se3TJ<~n8>$J5rq!w7Z1F+Fsm9U>7Hkv~x&rc|^@;}-+IHLj(Kx@PD7mDT#fJ7V<SkXXXgbdHx6c>Ym+BhR88yNAQVL!nEkz!`PE{qiW(C~W8)tA7&+A{$0G8FbMuQlB+Ful0Lqz6V<9DHmPlxn;j9x6&o?uURYXZpWwhPtI$M&$8q7$988vprwyNKxLG#F6Q0mY|S+<muI#1-qG|m8du%h&4KVLWPfqOdy`z8((!&1xGQF30s2Je{Wg+jr*1H1wgQi(!|_U7;lKSZTo_*PZGf(@*%AXYFSTBCg3|3+-fQ8QFhzd*0YE^hy9KoRTSxoxDJfT3KBI(+-QuVC@Cl>4lfkm;y7rPT#J21%sfdxmOLH9oyjZ&(08ga7?JRl7mHrGfDb9dqVXMRmj$BBKSxiCPvhB*=VYZX!~FJ|z`!CYQ=hh>h}xA`cEP8k+WK0&Dw~8=jm@<#E3n$YKIF|KedXZ+0Gst+D}dR8!X*V2*V&%Gra=yUUJgk%|KmDrU)-pfwz;mJOJ;(J=jHV;GRCy1Qh*eVPbF!yk-GH1-g#u66ZN>}J|AsPICf`G%*on6<nBj3jVOyBdb|M9q)W<Ns9{ICn8WhLOuQ}f9I#;Z!M-43B1<CQHetI%bueo5e*`Dpz(rnPG4wUE)m7zJ!Y{3$Cf)*u9;*3S95cvLeLPXn#|&Pu%zzqgxR$Nek<hWK=_aMR+j0g(u40;6wteJ1Bi)|l8tjj_VWS0iB@rwBMXfBjN}!+Cv_Po<bx7_QrOaRrstiAQSk?YIDoHRKh@eRfz{a+WaJwq-qS@PTQl;*??2voJd<7(h!xOHv#tkDMOT@=4O1Pg!Y~*`!=WGx3nTsL7CXb~GorVaySP4U$NXLE>5)c!p^I0mDFM|Zl>5DMk9iv>SRqG=)Y2;z~vX7U8Xp7jT{g%@)0;5Kp<GHh&0vx)dO9Bym@vMF6Llx7B{n(v8j>-H>P?mm4eO!X5KDzE#9Qk`5>+0i@8SA5k=2oPlA|=!s5sPEu7dl;~4pdM|(zR(lTKEt}hMqQ>=P|b`@0R<>>cb<FoV?;O1$*g1=+rZ|5l0Q@ZtvwRUY=<0C<Ecos+v(_QlWZhs9Z^rwirvGFY{)~>7ocXMUmMaxRKz<QS|dYMhVWtGnDyPc9V=q-OFVr;@QLm?(ls)#?3O~v0I$_V>H+Cxz-(b`9I@IL&#jQUg*u>?%0WrKIzOZyS>Q35ls-ERh)$=_-Fcb)P+y_m{pRSZ1Fl0SXFq0_}qqY$Z3d}O{hIk<U^>rE1FS1rP_eMOc5r+bqyAqX!K34Gz=CpX_~O02+mu(BaC$>hBN(0w+*SJaIK#_b?}VwRk)Gnv4Q@;3d(!Yt<m9DN1;?!zNv~^*%B99b^dJDX|EP9)d5tcP@$o0y_QopDQ|~RD#RroE&!VWn?7m}4>!(n5NOF7Pt4NP@qDu(da3>UuE4F$Y#!D7+r^N8llGxT-^1*9(L0_ejsvxI&)pG)Ww4#@H-lp`cWP6-K+bMplTT5yMktXXsIS25D;-^y%T1MEgA9VWkb08SmiV7A9SRHqnbZ1{{3wJwdnU|ST7Az(a7^oB1|_0#TAnSCM@uHB)}&q7Cx9j+lvX+GmbIlJ22VC>9dbw&Cqh)}^Kjv+ha^r~Ma-#D6zgYdls2v7{EdBf+=f0T-ZFlw8y;Iz|Ex%tCvU)dC6sR4B)=nbEmC=PmjjHheZ*G{tjfu8`j$+rT<LBJpgEp%l!=VtAXn<$FHE!zhgB}8UkK*D_zczdN)Ms|v3tnVTm#N-T>i8CUmNs=%Z9c};xXAn6r*<6B?JTjI}x>pF96(|W5p$o<zVrS(jOKFG0)dp7poGcNGbt5KhRvFp<tkUmVA_*!5sB`qy#9K9@X;%qN0C-_9s`;f7lw^bA5V#Y>@L^#3xO3Jv?K0sbR)zyqi;VXoc1_ilpC<bQ90;WsP|IkA(KNLeAI-=orl*Mm%KHImr@ucc6mx?og?x4aN+wmtE++)U2WgSb`q8(il_4%KNz}f_=P5*@2?U_f+fNL|7?4oD?TTe4KIF?0Ja?2gy|tQ(uII6w#~7ApQY}6!{r^@BlSR8YcCQR5Bu>_#}n)jA`R#l`NhplY7u?qztVHeMO222L@sisNxNtbME0iQBo5u=Lxkwd^g@Ops-FHk@1#g_c^2p4J3w@71*UWQNpxSD$9Wkri)9K{yvw5lrW+Kh37Fj#EXEZ#qdpZIW?qBbHxTOv3JiB!8mX_8tAi=OgB({Z-4~bLgni*v9s>OEhXG`n$*7nv4sFo4UWk!)}f|Acg&H(;;!AnvhGCaf}~Ua5j8-re0y=zwJduX2%0RSmA5KyY@!i8eUt@DkGz@=tb>^3QYN2YUO}{QJNga2ksqSA4*#PJ-{s+J-O(QoDij>rg7>aOK?!+77SjLPOO_3lsL0bQ7fWhJk<pWA_K>RcJag#W3S-m2aF0;tme;5Yp=)&5N5lX1!0jcc{1(n^xAEZ&AN30OfHiYpHqy3?*^<r?^{DEQl0W$l{w^43*mStP$Ptd>`50I3I$ojQa33#vgDx^(?E=Y2k}H2U`~OvdGL;5{dmKLSc_jkS5ZOmWNzl{G<xVJ(HSMo`Y6UYYjyo*m=yic$AkS>DoCbu>4f~>@<s@c())DmYDlKZS^xc#CZ<Tj;YSlkCr)qPlsxCrRuSQ?hZ(;p=4HquvxK<;)n(>-Go2<_3^+lEQ38j+g3AHocu{ClDgl_H^9!s-hAR>qoFdJUsx|AM6lgt$zgrjkW=m0bQPBfDb#Ys`~pZ+f;Go&e?u_MW!Wab5TWaA@y%dE_s99u?xh}=bR!(>t&F%$@v2Vevdf&V&MYQjsL36~rq3hdX%kC`f_TDmiVn+y2ld^k`RP0PzVG6yR@O6qPVu1-LFLsrOIcKEW(5hc%?KoT|FPHQ6BQY-=SA%j3|<7qhKMIY8I3<6@NGdO*YLyCP}etKwa0Q>r|x~uijgG4U(FuseF54Te5M0}TXSKspRM&Q-9yrtT;S~i^$wWv&oD>hbG@J4__d`$WMv)Ys#5&KEU)FN2q4^g6n#qCwwpoM&b;#*gC3<BMe&rxy$IB>1tZ%f~k?PBe^DkM6UPqn02NI(Rp775s)XGQp!^&t@AvE&;z*V||FgMKcg3Q#Vy3u)sJ7mK>nk&So-V&?X{w5<OR#2NM8+~)587@HNMPFm^cSsov@RUUdzko9cR;HXnR@F>>Uir`;JP%bpEqdA~puy15SZut%!&=4N>Xs9^sWXFyitWI^xfs0~Q+8b15aZ@oLwX#qhr+Va6xtXG#{6<fm+DvkBzsyXEbS;QOYi1*=p+>r!8MYTH9>AB8ektiH4v%jYAc%v8gzuMyl~3e81o3}rYj7P^qbAt?A!+CpO3b}Rgrg{SvPeR0Zw}0iQ6K0F((j;v@g-bKU54@q(iRyYYIO(z#b*#AnZD&28w4kE>ZMoa2u5Lc9F3cf3gx@URO9!-ejXnL3~!pKdv_3@jjuHaB#&#DRX!Lfei#`JC2l}ybX_zXBUHt6((=?bKshudp_2`}%d99{O|s?mwm2BxqYeq0Bs@keC?Nw%P_dHEJHUbc)NI8Ea@9ptnm!0hG*SmKz*XXcdAc(w=BX9f9QZ=c2n67lc9n&3vg4Kr+Qw{xxL2MG2H!AK?at*$m8&v82k+N4xb|cltr^T`4ciMCpuYXDsZ0BI!k6~?<4><!*phHc{YwJo#Hw*QduDn<>w^iv;K}NJB#c#fmj`V_js9;O*h^F-a6rAN|APSfY0Q3vht2qZy-fDi%_y~9IM)DpZT3}>6mh)%A4Nh0NYD;-L)e|;n95N<T|f({XWJP5BEU3nXg?L$FonVsurBynO@ii(a5CpQ+BgQDTA<<Rb#g)|eS(T9I=}$~!Jp-50*KhdMXX?nCV8yQhM!mANUbMdQFD70WZSXcVF7>V?m{N#h%Idv4z<*#gs4X`=K+XK>-ArD#RQ-KrA6eEO8`Jzzn>vM`8Zrt15F&?>vX4PoZNfyiEmQ6EZyfjJ!8Hhjc(zGj(vyG19{wThZv|eM+zV=xltC#{x#(w25l2y;McMLFH=mWWxS9p*lk_s1~w9+GMe1=MV*uT?`k^Q#NpSDqQaoir~n^9Q-S7*hiy)zq3g0*uP!ut@dJ$Yfo)c_<S}nLHx|Jw^7>SgF6vJVUoxojISbf8on8W62O1<WyZh&}V3gm2>fuTx1ho2+WLZ89p=f?&l^*2I99eD^EcTz%lRS8zRY0I-51wuBmiEsT>)N$=XxT!S7F-HTw8xa|=M?2A06sT1Nhzc{Y0Q$gG??sb&Vr__jcY!_81JIRB4_6yP7n`^@^W2Qx=1W?lZz4&dKS6a1-zM3>Nei^jOsPl)GW7R3oNuF4cjG2fRAPxL!3WUln&ymN_Yieghj#t-3)2VT6pm9v0{J`EF$0mSGSmLg485Xk~aZRl{91d0t!T_DGQ$PYH7yQBAI2KW92H%q41J|bpHoA<}e#+!y!t)HEj+eR~%D;yb9tOW~{=w@8jOZD8j{>7KQ7|c`KdUr6kt40??U=VO3b(`G$+Pgl4d>4|Iugd{SWkW)W>p@eEy&5-M;WDpT|*IDRfZ{k{$Y3ioat#wjFTpBOmiN6up0w$GZ6uGA%Vjr`Z~9@RXaO6c*dUb6L1Sz?}l@=L#v=zt_KZ34z1@t6Wiy>!3|qaw*gwU!!h$D%ob5u#?=#|E!$Hdlv;##3oi^CzhNRxz;>@97~gSJnN41eS4?MW=chYw;~j(V9rNKu4lt@hfO$N@{cnHD2>M{YXt$<|}NC-gd=zRYr#;KuygcU+2z%8FwpHRn!+b_7RE`52NF*Ztv6vMh<3OyGsnx0Kxt%Fu*ytDYG`MBuPvP8?lh2<oinzo5*i)A6S8x9<P{#k%(-}WacbM%e7L)jmhE3XU@IF*G|mVeW{d$d@Z!r|Jij#Psw?!&x0jC`L7TAloEz2*`D)X(g}GSvYar6o@;?mI0v?rG)ahmtqK#q`CjnEF>rlg?jT;7+0ofljwKvN%-iy52eB@g`Po!Ako`2PBJcH+Hb`9&$9-U!UZ8WH=Myvj&=8+?8-wA*GH{-gPWV{y92J4@{S1+X!dt{S)<bdXyHbI5>54TW&_Pu&oI>IG(ht6<6^j*UjS>?$fZ33$YKAg@NFA?O*~)JfbwUURu*gzMrMKIeJL^#oO$pdr+T4f$Y8jrYH8DHjhR0?o$+5n43uPyxK=pCGB)JzjlepLexnBqW*sVhLlzed&2JZd{xJByCDKOxVrrxeg`OnYGpxW=Z;->UKXw-u1C!qNRg%0L@Fz_9s+bjgXXZxwWv2`<o3fDyEFC#d=Fsu8pQIYUI@m^ZPlxWSBh^NN+d39m2%MdQNCtZ%sC-90AP31bafu@RjncH|KKRn9T*HDlJidb@%IN)X-2+2rFv4i__#m$fcJxWiQOZ<T7Vn5n$u9e`!u-u#|*%X;If~+&B65UySU#2wZVn*oc+wtU>{*NINRPTAxjjGFEGKy~8FJ<r;plLk0Lc%e$0dYWc9ciIAJbbP>tsRx~Hxg?P7Jss;*LnFqR73@kaS}On(1O|ld{2a*3qRvxgZp#Hol;x!9_2LtB&v*|B^M~q$o}$VyJsB04F=Jp1P+pS1bJXOjJ!lD-S#xmxIf%4v^?}yVlu34S{we0uGBb6;N{YsQmTTh<Ol;g$+70?J5u@u#v=p{;UE`a1cAv>?nLPL>sC-jsr=C=s@b@$QEHooN~s?K#Wd-FM#z{&{-JEONKRqPi^y=M0hd_>=_U`)26GaMh-=oWqgHUiFWwE@yg|k9d$dwRk;DTK3I$nE2(oN?TU>F;ZbPI`w%jc_<VaHT|F?Hpo1Q4%{vbl7I~Sn3%xT^XUC%O`ORzeH2M>XEZ;Y&hu7{$rPFpu6-2X=Ce=IUCe1E<3K;j6No&NXMRZe8wakdq?>o>#@&CR?hC%xeRo<%=U3zvP@I;RekJ=k!ue~C9ajN0*M=wJ_bv|)54cf}c`Fj|kxcqKvCwm-OFJj*q}hZvwymal-ltqz9Q<{Dki`@X>hsv-HejWnY)nQ%tKK+MzN<bk~56YNsB!=#`Kwql`{-PSJ=2V59i-Q#N7%=tM!rl2l(SBgi#5qe>@PQ5f>%<=jqu@GRG+@Px#%AzD%{`W@i*|vF}?bHCJJfQpJjp}{Zvt9Q(L&b`m7{SPj^5gL0<V~zzvy0d8-fx48vBFF6KbMkd5S{LqxRuBF{uHwokC`4ww&lW}4g3OQ>|aRXA~^3PVHsZe7!M7!Mq(cpD4(;PG0}x%gNzUhl9Lq<*GMqcnV<-bL;zc(3ayA$KXFeCy=FmADx;=9S;xpK#kNUor+@D&s~}<AWqmzEvVHF;mksKrCX7!@fIH~%t1WdZg~&pf5oD>u`FBo+Uvt1)2Bit}pHw*V1_zlptFH&2F_U;{*d=(bhTN)=4UI2c)Nf(>9w&=3s;S(=chs3pbJZIUVgs{Tuv;Psq8d~-o7d1eB^Dyz7QX*sOhC#-?O82_(DVt$p0rq!y)i96<vN5HLUPa7oDsK%9Q?^I-WqOOHGu!S;^*-eGoWO*LMN-|!g41mfEC$K-U{VlsqCpxD8WRO_y+|6X+j|8*GO_OR-_p9(6$0MSW@XZ_y~1y2`WJX*flD_09t4G9QE+s0hBlR1cmx{h`@8YcsK~~%`jt(;<1J2(0U_sBENZ>*pXE7{G<^1#G(n1<2h%arCY5k07jXnur9nY>!1*34VN$96p~Zh<iB-!;U0hi3BV0*aFZ7aCKLkhb6UJo{!Ic&Bf~ABz!>5r#n}bLej1DM1niIIOb#qLj7q84H|D3$VD=Inp}dV7d^*&VC7ahV?Zuqi$1>#+f+_2|F}WRI9_m`7DOHzy=K``8GUd4kl6=+iI%|9xSX6bzAtjEg5q=?QLo})gxrFyniMe=z4${rAfoNkG{~g2=iD&>!ZF=Ofef>HYD;UJ~4GVRU(Y7dr7{Si3SSog}dhaY;8h!a$kY_OU%l^vED;Wpu@q{KBbo7EtYm3T%i4zzJSkwx_o>BbN(fv-V2heB}&AwprgPdHG9_p|LDJN#eIlvO!PWvhv3RlWG-<24Uo~*y%(P!@=q8?f#U{}7J1O(o9yvC0f@p50x9;~o8jSq97T&t0950KdP|8PecxDbgnw7ppH1)^BG$0DX#yJ?`rw8=$w+G-i56B|W)?7$bS;FgWW$g%%&!M!tqP+utQsT7Zy4aLDTq`an<me#wOg0x}TVviL}O93{ol{7GsbHIQtLxg0mM4!r`xVgJ<G@7Z~E<LR&!}sK{MlG0JUo&efdy89T`!S=GeJ~)0f&qm9hX9EHos5tO;n>zG+3$RG4F4#lI2&Yo1qcf&ndHRi|B%!hH8X*^neTg&e<~$qg|;Dv90kf+`uqD!H%N&1d>oZ;$AVqKdGUAtzb)%-K68K8zM}@)p*pM9NH1#*f|npBTNd*;Dt^=7-~CatL0vsc|2x2F1lgHa7c>8CT*|{s#e*P97xb@;afM~(s5sMR;DZ;x*e~fdMpTw%wBxvLWp?GJ>=ej#TG9t5-giBlll|@a=%^pv>rVdQ8t6Z%b#mLZ3kgb#NXe7`B_}{hY?wThbp{$u(f07dvS*{=ItMTQ(;7sMZQ<+b&6WLq-X|%|n5&}{3h|kLg)gcTX3K`(`Cib(30=<(ZYxrvhoJ$+I*fj*r+S+9bdn3A&-1u%YmQ4r3Bo}%RW|!klv^}eLNHO)=Cs-beL%tM_awC{BP%~!dyke`E=PA~Xs6wjcD4Dt9%wXIwmA4^O8vLZb>&OL>DV?=N6xZimUmXb!RV2Naa{#BU+lsd-_M-?sSKA7ZDoS$DfO|c+!@?N12Z&zeb6w@H~`CFJmO#Pf{)C|_I%2*SMA-4!&q2Zp1}f5dN5-dp8Q&2n60KV5yt%5IxjkWS-4tk6m3SmLXELeWl@aA3$p;H(`diVhlO{S3fZPE$k~p*L9HBdb!Y8V9M5e{QI4{)hjPRDa?Qa>_r@w=J92B}(OV_WDM=rOqr3Eu>!@_w_6h)VFaR7hKpc<>1oCh^m_*^4eN^GaP6*S3$in6@X&^F$AqmQ$3}uY51{j!un%M>e+`+mQty#i8i=^oJ<L}p>EVf<)H^@78_6|!!>7az_O^!h}LSKrx)EBpMF0N5~fU2NcV_5O3Xv{wlbY~Rk1@Y|WgMQ(9)*}9}MEyc<)^C~?mW_v1`HkTfEsi&P%+lP#1kA9=CF`QwZT)XmlvaO-=E)<R281`_@&4wkeVzku=oS*rEIiEJtr>RIO+wz9Zc_)LnoT@gu((#Q^Z^{8Yz81Y|5jp{^4l4OYPlOj)V$8Iy}AL(7_5A~abYK^>1^v}-f4sMkRl$$;;8%V__6!`)j_ElUEsy@W0R1sjOwodY$yEzRAU0uGa@acNRc$I*)dI`DiP0b{elUahm9f<-3D-2=B_MU(5cV({s_N&+a`Fn?63W>!qOiX^xN4&zwlt)UB)uxhBKA}+KMpKew4qqdYJkvaIb*~*u$^`>GR^C?69?Cyz)aqo@p3|9U39PtALMsbyY<ZlOg$3M>;u=MWdJ>AuId+q#Kmx0oJvmK_EO-!udb=!#8h4?Ys|239It?8Il5p$KPm61Y5_2y@XtjH?r$C&1(0}nCfNnA!iY3I0zp?AN9%Y)ghS{9-9`nXU1Ses*r_oP#Qq1AiZWx%%pD-XJCCl7$O^aet*r>`s@*y9ZYt(ow;j*=mJ}K-tEPOl%`a2IyL8!1P}YhBkP)EcED*Ew9&qdHdPB7d%1wMj05HS8VX`5Y-q>UsqCC!iN9ZLStw)2)hww27S@?@FmV*T9`|KXzIL;9lgXF&LeV4v7QA_(@4)*4K-M8p`@x@y=13GS5VXblIR5E`QQD~Maku<kub8zDSJ=@Ukrs~71QInL4W%wiCXW!D@-p)Ew81?%MC|2<k_hg)I?Z8J(pmVS3!2c~<ie*0eJsWzvgjKvZ4*X%F+3Ow8*3EMi>!3@>zVExKyy<cs2^Jou<i&FZ<3=#3IQx1Ak{hd8G>>extFk?yExK+>H`F&g@<5cYb97=_I%JZZPYCtLge`rO#2N{ffUVFbeYgR)%^5G-V&BJj*n5*_<Mb&y4QXAoAmhbFiV%Vk)I)q_Z+|IM}Hi>An%Udy-kt^Xc)=|YHXQ?hG*k(LYHKE-ocuc@Wu}HO4v6PfM%pz^qO{387!+_|4|T2@s?X+z=Mmn7>rkKgR|(f+nEF&8Tel1_=|+uf?n)ruiGS}lPK6eEddu0r@(fEiC{J)Q9j5o-Wt2`N-rTx!^9tXkr}0?U(QrK#+&1)kmyE(*ck%ccvAz81J_*{)Zr7}g|J|&X-w?H>1dkFN|`T50xNEH=5A>Z*Yc|mDg$Zqs-lm@P_rWA08%@8wvUwH8mIT^eC1ax`UW1PDorYNP<PmAuwrNB<QJ=A_5;iIe4J=2W&LLrC9BLSeXbe^ZAN71>&ah1wSn0+e2#pB*$OV#eK?Ni%MPCwcjh<(v&4=B-o}6tK*OfypOLKEvQ>ms4twCmC%u<*oqteV<aC5|*#T6`BDv9-Ba5X4fc5n)?fomxSI!g<e0cQ)rv`6+z)h~D+PY~dfXlbmN!R|OJIH?rG%GWC3`mwJ75}2F;>fNeLd<gc9KflGGML0o1@G5~F~%?_SmqZ4LGMRm5MrD1X^2D28MjU!lm|4K)hFS?Efe)=i1DW}F<x(aooE=6(Pt2kl_Tv?Hkqh<h6l2j79PogBT@)3X?g$*jq$|O?Z(LiYjny7V~{=Qyb`XoY+&S5QVo(TSXUCGfwWybSJ@p&e!L}Qnu{V8get3~-n|}LAQExl+6i}fPpojp>xYCSMcpbQ{IP)elo8rb@JsLtpYMctV=%enZ7)Nu3g*-U?`O~l=%U;d&50sL7@t%XH=8tDMvH?Vrbo8nwrxnJ62RoS*y}=zXf4i0OBO)X7IfYSfL!fGr-8zoCT%+a-C9e^Hqu%BxQ=*{Ecw-XIjuQ^oflsQV7GskiSAq{C6zNsE+`0Xun#9HEpYmF_Jec<X|d6g*2QZmP@IQVk5#4CdYd0@JT{J_p8@H6fSG586hrwK(@d%0{>{20Tub#e*g!!mszL{?!WV%)-4yR9EquuFl5#exIGn8zjdC&;&2&d~Z&%8S)4ik-S@yvR3b8j|H+`84jg)|Uq8A!q!?|3&^c=K~VV+rA(9hU&y_Z9vhYGWLn<-L5)jZfFUd$vh2Geu<*5OOd`!-_3AHj6qsqV4XL~B<+4A6u|SVWstB*5*Fy>U|O_LbKcmE#zZQGNFm1;}LHwJRrWAGFdf>ADlC#e|+BHf;IRqTy4c)D1n5<jB7_Q^R_$5z|JXTTP)P!`Ho*`Pq&<h$V#)%`%r=NkA=#JquJ}oMMb6G@DPhwPL8n0Mm5Jf2`U!votZM>}LDNl%rTx4eG432w!&B#cfnDV!&1eubv=@BARGhMznxki9Vo+c-9CN!mzh7+go*N8b5avBfXj7ZxCgqeb_N#zxT|mDU0_?q|VCB=}rRK7V!vYYlaO#_{QuPE#{fg?=5>>LW?QFCo_XA9Ys^+9XLBHDRvSL_}{5bv9Bc`{PXkUAbD&c+IJewB)B10Yl#aeq~(;h2Bpu@bZ)}DdUA!Crzf(L1!`1-)5D`1HjU4LbZaY&Q$0rE+{0KSmJ94he3ed$TUY-~&}!ex391M%_}7Mk+;D<5T`~B{X`l;O_1bg;HuCP)7$JGS%|pR+Vw`PqNrqT-nb_7tmpQfMS23J<2Pz?Y?sg-rzh2fy57`lgwf|(5gW7M5ZS#t48($iut6rnuv<V>c>ZEh7)H7#mLeg6-(d+Cb-Rr<u+&t~6t;HduTP*r1+(m(#X=af>6eo?QrlFop(I;E)RI+{whmv+bMWk&p_6xSr0yzYnk4!}IJNX=z3jcjWjV6)7?K)i<lU`2AH24O|OZ)pXq@)Tm+uQYh`2W3==qTGc`p}`&*XK{1DI7l4W8m%G^tY>VE-2`l7D)x@Z0}!<d*|Aan0D{R1>U=aP7b6_n>Cg=CO<wIIDPa;VLKt6w*xKV%WvM8M)Dl5pfvf!;UbDdOQ32?(afi$Lo7JB*z7F@&3l8{Xq{&gAurM3a{gVLBL|B=Xe!R2yu4EqEhHTq3#frv?dY+i0uDptyYJ-6AP@uL51biadjE^FcA`3HYCFWEVniW=#jZpAUgFjvM!P3Tf(l_{Qa@VW5?b?G)}V06ENcj^sMOU&df!H}M354R$f(XuybA(G@_V9Kcff%jqLIbJU_Aj*(U^(WJ0ndz>NkWfC#tYIzf2l&a}z0IEtY^)7+bOq6j6-%6`Z;njmSkaIw=#IzdWt?Amuwk(13kCk?Qdl&4X<YOPCRF^3J1I0Nw>DGlG*yb10|x$lFeeFR_m1Sym*?pRy~>v}iF@*FC&a8H!%OU{`hYw&8rEhLn43d;`47|IDfV*+tS#p6>2p9|J$S_APZKQ1<hd>Rki+6fHrZQ0MOEV~^tS(;=JJr8>WW-db|6Pdn54ne?GsN)wBKX6R#yq!sH5BG^6kQ4R%$V{#}I(tTRIa2`EaenRRM%c_toZG?oRX5vWO3?Mf+dtTKx(A1p4vnLjeiu<!zEE8#I1dpNUPRC37E<U>|0myrFK@|gSgT^uChHbIZp$>seJcz)7jioqBkMq6P8Ju?8<^u#|FhRypvIY~x*z#pI4bHUZST$6NQBJ#wtr4IG3QJ`$-M#<l_`f~yoOYv#e<tPyW(D^}Lxxdj&F9*2xH)+fHQ4S1$7F=-TtH7ykZeF;obQYgRqOPVx_)kz-N1_SzlxeyDdOX7mYx}L)2&aO5ePL<HLRTg?p+)`-f4UNL?|NZvV>Vxkq!URo*~WPvRtBR4Fl4DM<{zxsz2h++HCo>j}f8#TO3X%GI%R&ng%9goFA|B7y<dva>41#$V@(TczxwHcq%yM1`iffg@)IN9s6WZn|M<b33H*KF4(aGX*UdJC-Yyfi<y8<rIZ-Tfg2iw=m96!;@GobwMXnng{WUFP_&0ac)6$Hon@MZoHc=sVe>-{c8bm=nDNC~qiL1(Y>pA^a|vSFL5-#A-rSizdZS{5FdjU&EXtV>Sw<8BHY3<4W1Af;op6d>KGyU?(?ARVnh+|VM(UaK0nkUXiC8;I1lvQ2rpo6;CT!})m(P<>mjN$10Wkz|Iui?2G4=?w(cbdslU%GF2`n|kWp)t#bx`h34ViA?c?N{ddL7U+wcLXvOc(5riLZdqA4W|?i0AW2Nk$Eu;s@pyL*JM)>c34O;&<iq1SlD1uR}1%f5u+qhKBmHh_Wd;I5ImDlfLBI^SAwjnkir4PFjE`87j)hvoRZ|?!y!&nbARV%>u3NZPp(Mac1!TVi^474wSzFO<nj9h4aH0LSh|Sh1jW<@8=<Zvo5nnm@ovIa4l1$B*Ytby-fD1XFl$%<?leRzCeRiK>`do%tFjH(;Y<>C)Ae}Qr&^7O5>%_IT4|v*~CX<4qC=Xi2mw#(U{>v_oQ&b$(#AuwSJH!(7u|xIH|JKX|qZs0nsY>6SIvCw?-h)UC+A2>8Wgp&y%*j0BoZ)w;kOCa$LYoNWb=gXt;lbFdUetkL(xN!~_7MtAU)h2XqOEETtB+j!+VcjHG;FqgyFs4w+NO@Gv8y`~`pNo~bhBizHRq1d9tp#y#LR1enrDf$Fi;Q4|=RIvHzLkEejNXZnbrEU)Jvoo-HmdT<0fv3v^FYuIQi0dC`bI6C)%fHv&r7va4r_``fy968+<9c4DWJYExahV}i3@L<*%<cm54<q7v1SgXEaUt2+;H*O0p0OdZ|`;*eR&rb|05mbOU-&Du?uzUrjNF5#pkn`czLy*sMjE^kMXRA+v6t77O#jkbjvTtTJAsir)8uY45t??lCu;9p10PG+ksHbOpjNC>}K+0t&goXMMWFjrxfm?4qUi7WEB24YX;3b%`4sD0pL~skLAFLP=8#CR^#W)_hjU@*XSrL|jg(sZjABUg0-#u<uY^d;Mh_iSq-^n6!*dvQh;U&*EN!h2Lk<{7r9rCfQ*h=R{rD7JQ9R-(bwDQ6l9%cqsgHWbpQ?Olv`(YK1P(Qhw`{ilchY8QzOG*4F!K5q56(v_-ujb=DGqOXc?}$DGp!Dl+PH?dnl-UG`2hH*sXQDn}Io;P%b~))|60vcEM7SflnN<`DO{=S!bn~KiieA`p0y@O<5GOUZqqdM!tyHZPsx&P!2m2jJRwu{-cJ`YyKWO9j<36D08HD*=%m;b$ae-pfsNF{~?F73a?E&nv61~sahIY10MoF4y?fWjzSs^{5ON>QNg`{6t^!w>t?n~aq+tP{Q4!mTAHj>C>vwmTe-8RN`1LV39^(ogsP{A+{ztAS55RG22CHpj3x`HQ<{Ab`d9!OAt?V<c_Ai7CsBsnd%oTEcGBX6o*+(#b8BslsTud)AV!{qF(>OV3CbIWsahLTb+G-v*eBO<jwV%9ABGpxt*G43-|Ypwa2s1Qz8xDWFTOc#`tFO@hdu_bBB+qaTF>FUD1mXY|+ykwh)9DCH*W{*`{dyB!%Fq`V77i)g9cE!uEdjr40%^ACfN62Ov#X(VS{}9+~$?cKzr6(TcW<iZabRCNiH#}>_XCeZm`>e(RT-rG1(WS6JE%oS9Y_@j_xGHcPLPsdb8ZA@s&DfXI1?^|FcVvwce>Mq6>e0~4X@Fe~DK$nag>yb9k6SHFaE}+mvMRGDTA9*(^_S%GBIy7|Xd?4w0#Xcerg2wqjP;Ys1cWTk-aa5c@-gov$N+IT2yZVx<+^nW+y_a1dQd3lAq%R1Hx(FTOSV@zHZkqyW+I{3#EG5vDdU@nX!>d~zXJl&bkGQl$a67`3zZw;ZUT5j$uYtm2Au&2b6U7?fUD#7JZ)e5=M{42tgqKQNLs>#(hL;{Hdu|>mq6-bOUJO_`Q)Pqp%HMh=rgo0O*~T;GK~jjE~CXy=u6n;py&DyRTJCW8Pi<M2vmq%H6uV4KRfJ~Ue9%^-yvkzE;=lTVSxIKJ6Rxa;Q75MfSD$NFBFx}25vW_N`Cdc@Tr0)_cRBEJ&%&!`vibzL`a!!{Tj`ZwM0fbDrjUTmy@OAsO%1xOE*bHgV-6v_<({`c4&#-56P0qT2|w|f=g@3odaoFqm?;O=A|hX4GpwMf>E}^5}_`bMQx`C=^!WfUl{=cIwBX9M=}W=Xpe74+kjAp1IliiPL5G!Ladf4$9Cv@9707wCSMt5Ncn($8A3klQw2>Jn9pGzfbbI%sylE49l#~900*z1PBPm&f-4y+bC<9xv$#1_!?h)73mUJk2zboQB0nA{EFVI0_GR8Q#Ll@1PuuU~jeg@wFrX4YUkDdKY%=HxeC&(o1s>StCH5QhTy13SJkJ9?*6Zk2jGAXB;U8guhW~}O3-A*V(EbZgPMGa;prG$)zuvEQ2W&C{EF=(Wf{;UFh?Tj6|0v0&%H&0p2DiTKmSj;iPM4DqP0`|COSl)YW%JrL9=2pvAgozK&Ne;E)tv**_d|<Km~0=N?)<39-Ezc#gPJM3^c=7f7yx>8$;*}ugz7cPS;ZxJ7TYIz5mWrBe~r)c6=Q%;KWyR5gnWKmq9o6bE4T>wLSx|Z^an|X&=AJYW2u3~AL7&)1)}NB<pZK4a58MGAvv!;R6K>)pk?K2-eSPtgYHuO3t5DU9n^$eI-Hgv@uYDuocCA^gY-vI`F0dmx(CJjdQV}Z_3|NhC@UEJ7bZ<S#IdsvrtKUQmYthZ1xskZw?;8FPMqgJdJsXTWiipKk0=6DPXF$OE!wCO-Hf6qjxKJ_e>Ms4i2V*gba-uyK$&T;wo@Rt!p7=<ER;1*@52I`(eT=0qZDK|$ILy6sRCPJ5gA=Y<;G8Bq`oF<-Qe<b6{d~MVGP^|(C;)<qYHO|WiWd&D>WC5o3=$^sQM5r0fVdVgPs0yOmiu`XJFKO5S+Fm4mc%~@tstxMMa|^H}nozvYR3ZD<iSPILiW0U4|xtyBjeGUwGz(ujQN}I9wS5xDNwBKylvcY4XN8g|s3zg?XwpTd}Mi?}>*<268f)>Mh@`@dlDsJk9H=4Ml6tr1Ch&=*r|ni6+u3M?xT;gE;pMG4m1q=lq#j&3R>2BN!DQ1*$@Rvz%f0#IcR)U@txYn~&N3@C=pn%uT=9a7AEbTQL|ap=7>Pbtu!bmmVW^khoykYj70RbvU~ZcZyZ|>2vN75hP~O4h%ke4>Yi8;+jb5E#BSNQK@Ka?WGak2*up9qOTkG*gSZfjAk_iLQ1nraHWT{N+8`4bkIFuZp+crZyw}U?A_e;JldIZ<+b$;DCs*c%(;!qC(;9+f`l$RM*R4Z@wWyL&zNahH(-dCh&P-Q*TVb7-tZQ^vJzKBI%=$^R0=v*ozf*#CcrGomxOmj1g_Rap4E4NoZ2LyY<{R*<7lQkDS6l#BO1C<!!1OhG^h#3h%^;kLP_)b*t@nTy4H6TEts<t7oZ!Vw4bCUy=X&+397YSrQwnQr4Gr!TVY&nQ1r1BmlZt&`C17Zw#;<vT;_^AaTSXG1PI)hN-9PALjMUMXyJ<a_&!lh`U^9NlS<=>`$kb@K+IvVW<129NqrIA5`rZP=qgLPqhAz%E=i%o^f>ojZ(g&GtqT%PK^?ap(4?OY^0iNzlN^cU2bC04ck~L9ZXX-(ZKRB{wDTsGet_5FKI(CqE69oLhn9NOX91$jxMh1IpEaeo7ESA2g5)a_mPCDC^frY^nuaqYRs=Cf%z@JvxTcs&yL9io%@RCo5C*EC#&X2mIK?NqbO;qR14tC<YvTxN2d5ddL|SM7W7}1V>z7&WiD^`(!?zR&E%<uuKW7F3!algKy-y-()gqVM>ki*5_cmEbj*LA)yu!@A5wrBnL(Rh^1e2Ps5mvC}(+Z};l<T2iGtVT+J=;7$*H%D7j^xiVm%Z7-%3*;Sx!{}^E{6h2hGEUAL}>q~o8<=U?&0-a%x2J9GZ?yDRsngqL4%=4)ya@X0HKA#6Rsf6OxIm3j}2~9vVcT$#sud}htWW_dU3u0u%v}pk7cp@2mOvC6p`M6<kYsQCrXGH5uQq!1qT@7gYt$;J?^UmxEUr1aW1{x!v9$ZkIwIX8~;9IKsn-p^HWWkkK(WaIKj`0w^L`@u&n}_Z;X;-Cycms(Ruj{PUo*|VMBd=+v80FimN{NrGszPOC0&v;@C%>Ek}?rzMaB39Z`J~Jiqi?ug<eye|FFTVK|p*s6)&)3DEG9Y_@yT{nEha=76`fhj{5AM(^P<v>oFWhGwW%RG@Fx*}v`>zjPWDFA|SSgyINj5!MBk@9}1pjKCE*xEKXn&uW3Ks_Azqm&FDz`?E0b?4?uI3mRL?aHTPLJMy7xn8&k80GG_hSkSCdj;Ca)3Ec$z4@p`0a8z@*R*(k-y+~PawM5!*iLBXu@$f-H0FqJ-vY>=1XbFS@h!3baAx0LMKm4W8cV_qxHFoJZFQQJh0Nx$j7*i-bIj6?Enj&;ytGF9s9uUJAzC&1O-;SVP|97MV^EG1P!MA1vp?<>xhPDEnVTsE!Bx8u1WRu`ye3Ej#8k-+@v^I?_n51wZuK^!S?CnCJuGPziq^8|T=BCgYZGdTg^d{5>DN9~Dr!^^ymoK$*lF*~Yg<bsp8<!(L_xGQ(TyhyLG}p+dppZH;y!&Ejxo3S%3-cw4OlD*Yhm1)f29R}FN(j;;c2wq*<Ut8Cg_)VC-L+CuZ}t=V0)4;-#FBta5jC$}II1-$&}Q_3nn9v^RB&p*B%PlenHS<V9uE3OoDi?;pKxU&unqwQW4iEki1S1cmH1vmo_BAS3g_k0b1g(T19irk(kY<9oh2+l=K25Vb1}HJl)#+GCVx~8c_*IX&WT*WCmNw8hNq&s8^p>^pzV?|I;ZDc&lQBR;wbL=;DM9Yo<KnwAV8}fWLyD>1hG(?meBYohZg|TCW+oS0o|(rws(@zUl5rtXQ5`w6q;jR6a48>bMcpL*p}<NobovrxV}f&+!!&jX$!bs<N+HBy@q7gm3~=1z&5Z%O{w;P6Z}DNmR5E|TR1rCK@^yV@f7-M$n9}i38DILA{BW-?|#+Wxt%jQSY-otTS&`H3V%s;3=4XU@h$bC+<dz_S>i_mMZcJIS9XFC=rTEFVMjvY&Zpm;RP-?rDReMSJy|gUn8CgQC&83RfKs|gy0QA_;ee0W;Ib|7X0{B`&Ri&M`^OC5(^-Px!IWhA`8h)eM`KK^N_fIT1l-2j7ifA7L10fA96JmGUX%*KjAI2#cBr5Rnl+m}BeP)LcPJMVrSIbm*`D3t1Y%=%lOLUB8ACO+dR|E+Ra+vvFTxwnKIi<<orq(RHL(0I#)xJjfAh2Q4XpUuY9LHl5rU7dd(0%?FKLwdbe}B;s+@X?BZxNY^Vtp<CYDh;z*3UvNrRAD0E{S<Y@<Cf1eu|*F)ZEINu}V?8E6cq4E)q00CY$fl@f402s^;PR<L>(6LSXoy9<@x8Ay4i#`OB%gR_GNVG6D?sbUfMxrihQQe`&z?_VI?D<5CzlhK<8|E}jQV`2rbhIlFRZ8^02qEa)dhdM|rJc!ETXj4}94TZ+3MCf!NISw#=`z|=&mNvDU=NBI*^l}4F?)EPb7$fZ`8$kXSw6!x=jk>k0uee+nV(#?Wk9wxBRnloIaL=}bet?+-;wFnXidg7B%O0t=nnV92`_L)pqsnHvow#%#zH%&fh#QG5jI%zQ_K_?&@6K!%FlxxbkJ^xBq;vPM6e4UlUQqQ_W&6RB;rLwr0s&B9Q-21Epxi4qU~@P<WM;IR?ySjDh8RJde|S_%r>O`JmvFt^j8<ll3Znx`v~Ku@UG?)zq(EEbQz8*Nqub0<siA&-*#ejJ>)<M+jubY=QTU~9C%&vjSO{RIQOjV;@mvgvBF$Q`ZBh}Lr=}Wcn(ddUbw^7|4;TNUpR-m4Mi(apZgB-@>Qg1HPYcmBdEwbRS0lr-MxmS~q=2%Ypq{h_*~@5^{!&Q<%NFT^?#+3WFgfxbUqrFa;K>f;bT~)v*<e-7IgB~{?rz=2I4-+Z)ur%VPa$)p{hb3r9qY`600ozfKu~~~P*5Qjx<GK;0`ad9lE4iIdxf#+c4l%4qVBE-8nFn>^b8Oe!aU}43}RiFVk{S4TAA*1^NSr0tW%qLfA|6SqziT1_W>7{8}g``L=snc<b9Z*4YtLr5wyW_CJrXZqk;!jt^yuZ?N(ItYS(ULKnet9`B~NhM40)qXP(4L$;F~z$oQ>(hs2V9_`wO$cy@@bdK~Nqdv)~QRo{_I7{A{hIsm11eimRmz81@S%<n=h<D1lH*D259aS1ro7(q;NVE*9)xoHLCj}NdGXtN#VzWPjJ3r!?c*#&OGwp{3=OYAQOKL<q-RR}8t4n^6}AIHtQsbQ3l3&AfDap>96#C(RB&R+tB>h%Vap63Bqk^Qss_p;`g?u>QNVO@Mm*luZVoS^I=o%|k>*^dI<-*PjR**5jQ(OU^6h0HSW!S?+o*xe8JGL|7^LivtJo(g(Qkx2OSzA;(%X+0TEhQ}O}?Y|kzF{SVJ**(@H4HxIJI>xd_K9+ZhnO1dJ({_ro>BqLQWK;ZRjjUz^*;!C(@6pj{PimoZJId>eE{Y%<FPv&3byd!Ab98~8#-l!!O_xIA)5VCy7-{i~+56+x2GOiYJ5*e4S*z_iJX}JL{nZXjTYo#@Ae@L^74)1L`mJvGN*#T7mP{3Ni~+yfvy`lY_=1YQQ7OJfWbQh$JnK$(S6l+-OsRdntH1bmh;??+!_$j6U|r0GT97}vFg{=l$=ZtU%4A|hjVzI8luGdA;9!|%Rhe;-&#n1z$T63nsea8JN5nUsw%J5QIxabjP4`?4<n#>6S{)Sxep?ib!j`N<86C9yeH49ZRKCoa8D{scUi96My9hj`IO8Zu^I_W0$6!RU9_yR^S@xH4{ybMzMTxI*T?p}!P#jL^dj}-1u(ZriiF@SMC%8PtJ-dus;t8c+0!TNd`d%<BGj=f799ya&!Q^4VdU4u&oBr#&6hk-p6O41XT?ub8Ck6&`oWREq(+X9@KO=C-%7PG*I81rlM(W+qBs7{EHkNtiV#S47yXOg0Jo|o;WPC$_51338kN<|A4%U%*;IA0B8vqd=CgC1JA>2Lv5mJ-Pq;Fg~bdu_DL0_1Ow@sNU@kiVAQ;@O2DEm(zt|^w)6;-p8AfR&5rNpGp@+Ry5X#|8XTFxH@6Z0U%vPeTX>ShBR?HImE6790Ko(#1fE9&?cXD8JcDQen_+z>9Fe%Av{RPPQ?ySQWBHLgCzU$Y-jYk}f#aT@YyjNZC8&I1vP75O}wO@S;^tizEGJKx6Bmc{H-vc`yP21P_g;;=SrsEyBks|N@nn$`^*gE+G%V;hAPZn$Xc{(W*jl+B1hxhkm2E)h+;02CYTYw<=?9~yIlL6y8`xZwMhQiDlkcwBIICe1?+Y~<15v0~muBc2fQprWXk8xfI|MK#7_CE^87fl!5(n3A|pG{Bt<Bt^+4eCofWLDRMvbE*B{x+z-@1sFFu5;LJ$Ws(aJFwj;DRjyz8xhycrxN4m@>A~rjZ|!J2s!OSM5zQyoXpwUU$BKcbr>lq2A_hG6BNztDltz&zI~xhz;u`>iSMTCtZy%3Q#z05o?>O+W<X#6=W9i1nvewnT{}K=|Jp8$K3U;o^k|p`zec?zrmhV6s2S0tWyB=UM<CWDVJki%U?N9bG3&Y)6h44<K2RvII*j9aAR@SJBxrgyKe+y94YzFnBAI}Jet<V8EpwUWQCTLj`;w!uQuy6i>pcC+G?ywASu_x4l>MHVon3cLbBS+AsUFmC7KsfzqD!rsyR@wTP2%?=;(ZX8>eJNT$@yw%s?CfzPb=Ps2pqapU>2KI6Q6?wStRB;zx<Xg|%~_KSLn;R1xZRnADmm8KRQN~zgsk2B?HgYslf1aVHi5Yn2FhkeV@SP}%4ZHzvTA}qzqL@&-mDk15|Ew|Ul^+H6+olz`D*pWjC=bGzU)0_-j}GjK;n@IMAs634^!MUmheRFC~NRV;lkMeq@Bsyk|jsX9i1(vc}Sld{yZV7(YMmNH<M~y%17ZX9<`T~rmMGGYB85M1+Ra&2dAtn#wr@1Mb=Iiz*dSC<U$0tMtRIOZ>JfZDM(kgdESpGQ~<bK5@0<Jf)*+@?NZu7X-iuZT%TMh-v~Pg$3q10&+nz;DEEE%0T(17dl2SyJ@deM6W{%@qR1m<IbYH4EWFk3BT4PuyETQQ&%ZGDJ1UdVMlT)Wjjdx@F37z;oiNSnOj)39AwQ`vp2O>wv{uv69rI`R2QQ5>H*<BR<@^af&M5i)k7D!|VsV<QTkKP&{RQY7mGoix<7?u(uUrGo<MC13h$uo0tts?!Ts%>F0#us7ccly@6vpCWGUWZC9o#t;5<)GYlm;N;KDME|c7NAO5Wi`f1tw+;_!kdjgjDfq^df%N+8gtMRUZ&GC)>b6%zi%ixb*=M>OOLYzU>+M$52oLD~)#+H)t=H`xeKA<d!5*L`Ut<sRsKW$*~o6vhK6Cd1lsWMSiK|8&gl*yHkeulN})6bGUNJx~k6M{c7(nRCqrtZ<Kw@@9kryRs!Dd`R(uP>IA02JIjICN>Vz%=SVax`i?0*{Og35;7e*5h=InFbr}}^qM@Cfp6jm`W;5ij+XtMMlRa#OoZ3Q^A~*vT_dkNZxBu|ORJ3K<lk(K!1k2RPzqQ(ka6lS+%BC}5Q?awn4`jG`((-1|l#T38sKxFo7ihw>1<FuhK?3saP8#ZKpMCIuemS~R#tQ&(Ls0_;FrUKxf@X#eGO84*HEu_U9^=i}nxZ<kqroc!5xYROZvo*ia*L<~FX`m?q{J%r6AYN-%633bAc4;jNZLpuAwNbGr5mO1p4re`kN`$HsVop%I{8El04R|hB3i<5T;;f0U>I|!2qT4NB$G@sr8L>SC8L1$S5?JzT@Z`_jsUO#9a|%G_%>5pw>|waLzvl7-%IG8`(N|(S9iCgLx#@k;=g{Gas4}66LrvyKqG{*I9)_cP@pEhU+=1F=l93xsvrMZSG&2J)%jbE2|e<!L&qJNJw|rl$m;g_e#5Ab;d^)L<a9wcmJBH)L20Entvk5;4jDy6Js7@Ax7F>!RIl8o*96bx@cOU<z3K>$@&*Mg;=x4qJ!is&4&!%ps=XaGfBQAz=xHjy@B4-xUBl$wx3RtdB}WL;;k)*7!q+EngvSsS6A2zDAk4j;&aY0PLg@Yxc79an82?{%=BUxV2=l#;?El{K``)<wr-S_|a>p67*`I^`{x<m?eEX}pF%`aMR_G4)6tNqL2nI}|fgy!tWIG?<165-gRV9P4hH`dzQVI&2pwJ$v3!~!XDvPb6ns(~C*X90Tx1HuuZQJ$^TGO^(s^yEM(yZJ?vNIqgD_2RgmIOf}v6L(sZ6;H(U2!f8GZ%<Q%HV{=xrV4gD&>+ANd=fz1X5axq;+gu%A#^|EDi7)BJ*e=ZKo@n1Tzy>uvwSY@gZ=con+~uqQaWRNkK#7<WLfI|Gg)K5c0<d*Lz+0^}@)R@6q{rb_^`l%TzIg#z=02vw@2NTek$)1@=<fUDI`qWMm5tt_b%t$z<xj_HmCVd%veC=7W>$R(IEQZH#s)bhbJcLweXx`?boEu70_eE3sroL@u+M0tSkR2ntli!vP8h3P%Q{<MO%Q&bHqTB|@{VgoaYJwQieB3#KLYn!JlKyZ1_4(zLEBo&>lwO=WW`8N{V-MkZij+q4tc{^<k+%?|3WGOFWNE`_kX!y7h3Ga{0dBq_88Ara|-ez5~5RJWQ8BMWyIi2*c3)y9~Fl-+qMYzAtl?G9b;shH~CaqJk<-abI%)^yQ><RtiN5{oB0KIOZJxOiO&6GP_O0f^EUv%O>tpI;wp73Hhduqx90iLiSz2It@JvjPI4owiA!tx$2o$m=CdLaUrX=7(E?fDP<hlqZ%^>z}B})!s`siRW6PuIp3HJuB$)az%RfjEOUJ6;0a(r?{3t8i4%O8hn*+jL|Ei?ESShuxg^RG_NCtToNfJsKUCQIs4uSZjXcOrtq;vggx=JNHGa6)SepvZlt3`pne>)+-N>)g!!f2l-JRV(l|nK`S?Y)A;O+Skrb^_SjU+~>>q~F0>|x?=Xt}A$7ih851%6`R6`Y0ywghGrgnWX+x~Wdjbb}MB5lg%)*2mOjn(G8=yqJxFhcDgcQ(PZ;@NvfZKeM!&`Hqc;q;_v&}B~OJs3*#uMLnR6o#X&lB2`$p8Ev|jM`>){jTJDp!&<;DP`yjb|zn3Q6XE*Yyd4bHX#~|!Y%q%KWR-()2ZUIyO1o0$veCY8?C%5`v3$ro;iW$=Ib4A=bOrsL533<BqO`96D5wmlO$CJ%6XNc;tjpl>uymK+l|H$zljHdP3G<t51{u2;0f<G2JdPrz>TZg-Fh)E=`xU-($j)n4WZ3w^1{0t!=2<<6*>y}8fY$(9Yn9%)0jw^L;wVFqM*lfQE~c|;lHkJZaruVH@Mk@NmR-vSQtW+8G3x7MX>D!5&OMKdO#jUdy%C=60Vy!nv@y$Bea2mBaJ$N#&c8(P8n5<d$%0dCDaBUJu~ZL!yq148ioqB9<&YZX47X{v*f@uN;KHrPaCtmWnld+ax0)?$}-Yy{W#{JL0u}4W&E*m7HiiI&!rc^JVr-FjM>V($igoRnA-r1C~7qSJ`0GPbR`SJu*v)$hOZj=?}d(EPJ|Guh&>ethqkh+*$^O1%7fc<RlYm|3(w;NFZ1xUTKQyCwQoK}1dg0;Wp0*d9;~z3d{NOR-Jv5<nfI7=6s|8=O<7ug;~!%Y?{RN{{Tqbb7m1{Z5N{u{0~KUy?iT$F)rUi%@d~$WA<u~jjS9q<D-~Y6_8qg4H^t0&D?T_clU#DqIk~(;d>^2*2^0$PaD`IJmV&Ypmx5~qX5apM#;ILPj+Bw4iodU6u?3+Amn6IcfzXQ~OFKmMyvtI?RH67lqC&HV`KBs+?M4zhKeF}XuJy$7e<FdKjFJT}7dpu6nH+&WzqVAqsP53RGE_2oX>1)g_eH|!d`VD;Zl9(i01nzEp=yelUC*1CiUCjwNnN6)IH0hGe^+P9r%wZ-Dq>k`tX^f>ShZy#E`5&RDV}NivPk%cnQ1y20iO|tCEW2;`-=tkEGTWZgn(8HE;NPamL)VELzOZb^%ZV<`%VdP2&DcWzxBS4$;nsvf=(1f%7ff<`A0NzyF|M2bw#oi2IRrz9G5<Xv#CKP8icRl$6e*Ce;uTTgX?fzelrI~;p_A{9XFaiRDV+-$mG`YC%RE$5#Hb+937Kea(j>Os%*<JZe&yaJ%k2|r#+a$K@&DWrU)7>`XfKtNMm=&CUzv}@LPJIdyO?{K(~(_G=0{;A5FXO=1jG(Vrd6-ffgPwi9LPqt3ewvfitiOoWAzR+E~wG!=+y-k}pK5sQ!hmzKrzc$V6>P3Xjz<hiJeYbYgO*1K!~ze^@g3We|mIu@%a!n*7tydB#3}ub){z*k%%cKR5NA5*gaz{_XmF<*zaXEdk>xAi_O^|4MM*+P}t>H&2hNz;<52r|svN$DLg{L7>JqNOC_Txg<uANseMmQnJZw@|INcMNyf_f*x}gld<TENguBnCg~s12QE?k6bVWhfI0cmriGG|{~=hhuKZd+zCfEl!o8zD{L$XY{BBy4oaw6sB95;wHWPMIzn0-UpeG=cZbEWxYKID>-hoa)T|#F2YT`Bg*v67b_j!R%kE3Xnz)#VrfkYF3TS@bvc%>EVe!OZ`ijgX}^^(IV(GNiQ-W0Ck%pw=g6us(Tvw#ja<bs+f++bCh#PxkPx}}rrTR+H!%W)9#tgu{xQMWH;a0VOlpB&)df~m+?1Ik~k1{aZvT|s(Ftr~;zdr1Mbs`&_Ff-db<Bk)+j1YD&C2`iE%<`}Ce7~=eOU-M(1D)zJ_6D*T5qGclJ;qx3M;1PaWW_;&!R)?{hD<&zv#T6Cb3k>U$sIH*kah9CV+z}P6T0&!uuFQtQ3AtUxazqQ?Nn$AO<Kpy#?p7&?7P#5TVABnJ6y*<W_S(>61*`hTcADhvVn~lLVs=K7vcKeaY|fcO+Q06xlQl@2tP3d3N9v%Cw>h!#GvSP@fmnh!G-%3v!2XVEf*S}$ND)<-o6;Jmb0D08T3Iyv?GR{>T+si<e?8KsR4Bmcs7tZk$lH7*hP8DsaCT0tR77*+o4+Q|M9MMxu4MD56_?;x^DCS52&gC`6T4uRhgf@Xt9g~uPsMYp3H%&uyWr>Y^w5s#+nuu&a@79asf831r5*b;9l46qjwV|G&T0`>Oi&$#Ib<^48`M+_gugHiRnFxPQ3V^0bzjOT+nqt&(%@TDyq2RVrcK*=k;^Df8{;q`hh9!<QSMKs^+7Px>STM%cnaU&7-Cy<l#FQ)dJVq6`%g`K^wzWmB-ykYm!y!UwLkPmH4Bq%V(?j&qk?)2SG{}*YQOy1sER+aJgh@n)1uxDF+$~AHHk~~{^)6tr+Fwh<E528`VHJvQ+<wcH0Jj#x@nTL6?U^t6k1zV@US{pY7l)n(yW(B|9!^aRiB-{9+CzF5(Nroq?!rwSwgjIANs<<A9@(^hVTz|v9VV#;sS1mPLIA4(b3M@e{RlebYE=tT+D#EP7$*UU|JOA36NyS&-%b%Nzy{Vz>!?9fJ5r`Qziw%x+8FHb^;a;O|)e$uu^eoqg?wKt6|;grnrDQf{wkK8A^pl8m;f$!%xvRs(7J4Bb6=*g}Qtt>S#{!VAIk_qpPk}^tAX191Z0pTdLVV8THa7f877l>VFwORBs5jHTCqjwT0M>(nI5`rGgc82bK(+qacV{x48yMB$pj1^>NeX!8M1T&Na0}ixfoxjr+9yXj;4U)m=!=QjTIW`2I!ic}v~28RqsV-XbV_JS!q8tHYlfRlIS`#DFQSKJ`DMfl}PAAf(Bha@Wyjz{dzakHU%EfV7U~g$6kqDW#q>k3kRY=31FfsquAK^<!v)*o6#QL~*{zz7!qe1c#X3&cF4vzHLOv=M>|1a+(tf3)-ig7U%#Aw(lffr-u_hz4TcdSFR25>5Zm>!v!nI*SkupeH`LPB6$XXm(Xj_tlU?cJ|o+z)Q4G>Qvf*+Mo2Q|e$042^0)MO#FcE1ELpDI`ObA^IDn+X`0BH5XZT_(Kr9&%X5Q_^4Kj(Hyu`q={R@|_$r6STd!xRq!jrw{)!0UPSh-q@W%QErKvAtcN5$@OQUBXQ5W5mV2Q7nep3zI=FGgbo;4=vS>fA1R0KBF8RBzb3o*?B1*piDxlAe+W`k4hIh$9O|tI|jW4&X&~2NB0ff+(578n$*U6;Q{5b``F5c&K8VXhs8;D_CdtgJ#^$plf(+yY2@Cv%J7Z6!N+$;n!y{%_4abj?26Gnwq+SbQ9<ch7}Z6afwA45xGFT%;f1sy7q>GGxWgp_y&SBB%Q1*JgEAP(1{@>F&Xx@P9}cQ-{Hm148gEcN29-Ej#qIZQza7*OAxwb9SOSZ)xoh^VEFNj3$Xp+Jb(1#2b86(s@P_b(HO`u<5jB^e}@fF328cA!>lZCodhY*`3#le7_TJ>9zz|1FJlUt>t9&P>wcqL*CMYzrk_7c^^*OmFNl<+VRQsJytcs)c=F3oWUkl>zEj|AIE!N9zRYqD8~^ZB5xAni8&D)WA@230Eb9aRuE0y!7M`}ijPgY0(4ax}4*f%^r^$RA;TPPk+X6-B&;JRlLxkX)+xIZ&5qYUsryNR!_A)D{;t#lDz(l?reBAJqMI2LlkPF!0NwAu?hPxqHa@dA@=G&ds?*}&(vQns@4}$swKv`OV^PSgWX7MQ+FeXBH{!KwIkeFl@4H$jzwVuNCy;BPJPg^lseFG5|v%*G#!BtC&P=|fR({@1!t*<vm|7&B6-IrfOi4lsgwASixm4M?Z_-O#Vp#dj6&F;%|Qke9l)JNAu)-i<UTc&p&;G01u0}`uhMt8sZNfsVO>y1<y^Cj4$TsI5-&0mZIuCHTG6I*B$-xzxjO~S4zYcaOx&Tq76_%U>{Cg>h%&25cxjcz^Hba>N79v7WBgApAEH$`?A8D#&wZ~vdPdCIrO98wY4C%VEk*I*)9<gysQ1zV}U3I^hD?-ctYOt4zn$qD2&yJ8Nt5o$Qri%nC9@%0WZd2|qI{Xxx3{Ucy|b+Boea7a0XVbx&h{Oe}grPy|!?a9#dfq`)VyG@mJ!Ddjc7&B;Yt>ngtc9$-{mnFLMMDEdD)bz#qy+y=T*h?S^9ox_*Iv>{Ae0tCOwwP|7hr4e*D$4U@4q5h2#@c9$T7L<_qro6NYNsR~#bo+Q;I&xh&ct2$1g#L9in^52<UkyRPo@c}S@9pa<a{cCdH^f90#Xbq80NCu(InTzj2nMzj>9OE+OwJRE<G_rVy0@E??E^_$}N<ma1DDI1qSHHG%|jDwKFS2^YQ<&0FtzBWYkG@IL?j@1VVo1yQtTtGvY?d0nEug8e2p!jamp{>N1};oj$tJgX@$Y)M4M0=_fa;kRpkn*#=C7-q5Kun)9qY1H7Nn)PPEz3Qh@et&>Y>1w1C#G6ga)fl<1ZaU!*uqK}F>bzi3pUSKa?HX8QVfRrkdtN7Ox*3i8kRmv?csJ-Mj0tq8BrDYbtuif+y_(!5h$`A^)=ejmV6edD4i48dI5psg=ux^oYt{YI|CZT89JNmAi%lTJ}+YxYuBHjv}F>S@g<n6aTbUg+j$An^U$zV3;n7|Vi5>|!KGCiZIP@BTJ=H*xQz@M6Z1qFa)lY*H%s_b(TuY?2#S6EM{&}7jSiNbFZzO=QsCok>uwx#$bFx3{8W-5Hw_+f2{3nIxed7QX>rH_|p0rd3)>L%GWNWgB0s10a)=1b$;t!@ro^2<*iOp*t^FW48QZO_^RTIm03Cw-m*dy!R*teW#40jx|VQg-i5G9!PJL`0cGvcIAz3fiUv0X_pV16Kpnq`E{Y%6M215C0O;Lb?T=)JdIiG#*gE2csllnkElS(+DmL9vd{IrFJWw506Skgk3n0ga;3%3r~dUVV*a7n@L}>i>grDgo16C>Y}oybeElIIE{Uq;ixN80drO2=CY~oNP{hh+P*PsEc&jppsO?z-_qxV^`c+;gqIaj;sS<=s#XpM`z+V$B+7C##*kWpQK515ix(_RH<50kn^N7hiwM_>X>6?P)Q$*>LLJ)Jpo}P#&(h%={d`wJ;p1a>!PoCOcJ2O2Of=P_a#WvAQq>BCBfbNPEJ$Pmz~)lnQZJ1;91E459WyUWH(iAVna2gVqmOmc4QV^t3>Q<JBsR-jBqpP2nx<*O0KsCKLTZMK?O2dH9gPWZ=zUS3+k0YiCMYIf>1<FYOLRr#Ku0*48i^Sv6H0vKw#eY^Rsuetp=%4w3_KpYt%&WinL$8-9VaIJfJoDMr}+3DVDvdb<NJT#sQ?q0u$V0P2sjm37=dg$00>~&a5gCKkw5~N3zhG!hYk3Jv&U9|$47_y(}3L@Fegy)(B*66age_|Har?iF~08TA-Dhqm`yZ5rosV3g^B`X9tJ`%-QiZanDCbA9pGZZh1Bur{EWRp1`Xi&SfYGSGnYBxh9H9r^2O&+1q+a&`<$)-4}}wDQ>MU#_o<uHy%6jq(J`7P3=POYg1~0<x?!A;Ba|#DjQyN@dW6p>ee>UAhBVU1@H@tThCb!XfBI88zsR&F%lPb+`yF<}NMV0RIG_CX7(Y4(CTaIGQ#$ECcL|$Le(jS|3FCY4z1U3IyJge(-Z$(i(vLGfXUJ0W>wg^C;cUw79VO459&PsLkj8JP^WUFF_s1B}$4DVnLIp*I3H5mtIr``OQ7J{6c4mM5kC{4s8={YXH1@ajhdn<|=WqJX?y%n*PC2RENGUr*jJ`K#Y{?Wx2q8B&W@G7#&n;!g89g=!wzFgGZ_1J~m5~2Q{&w1sUp6+Gdh>Tvb}7C6<v-}0NS#Li@5kNz?j126-jey9cE33#rOiy4-Fx~apWps}L?0d%EGR&56RM-2eMS@P*2)?xNSIW(kTSS{)9nH|?ak+{nL29s!De<F+5{S|G353j<QE-uli9)O{6TBBT!-}EH>3}`>}jO6Yjz$=`8A}f4I!^>B70)L=qRghgUko1br@Ny=!cQrg5Kba5XOq9@pf!noTH2=6phyoDvhPlNYP@EoQLxmU9lq{iS?@abhK|RK`}8Glj4V^O(rHUBkbp-b}@S2B1`;)vFG-5&C?)%+>Z@PDQQpIg?GGC`Uc;&rfnySX-B;6Imj&^jgtJ|_x&32bZLU7WrJejD9;81Cxk*f<|DiIYEL8i|H0PS0YmCVp2guC98^bC&_Og`?0_<rl{@$6f*-3TS(Rng_34krAIS%EeJT#GyQ)7GM(8U3)Rr(3&PUaiY4zBOZJ|aZ2q~2uJ3hzfyi>kNJ#v)JJoh6%|M@1QP|}^=-`(Gjsf^7%<$q8A`BB10AA~<4k0!_;Vbh*GV<o=B$PdzX86W@8iMsQg3_bpn8X}WPlc*(eE=vS@+Qz8X_JNvAIwFJdF3xM-$PlR(>h1DMmPy26P(MUmdtDYavHxyiHNIFeG(2?ut|M<-e2{YL!SzU-MqQc9vMAWz)#}1#!_^H2A8hpTA=QsadpwWX`)Iq6VPe9(2$(d|PJf6=wVcl*T#$N!u=d`1v4U6w6J*PBK-CWuU~s|4whFN!5tnaU=XHxZTg|OWU6R(1t&NnG*W_Sk<rfIW<JK}jqWIy0aJItu7l;EQd4oV8$w8oxa383$+dVgKQxD}G<psK4YOkQon|t5n3sTrkxT3R}&U#lo7GQfT)1l&DaeDNcshtfdORby@ST7U?mko`w;Q7F3G}&luH=@$PY6rtKI<P_Yd_q1Nw*w&X?HrrVofJ!GJ+J9;GAA-=nxwEvGVdWGgMqQn;k5d3p-m<bm?||%buv{v)lDoISlGx2N*3_`nwnlx8obA^B^OIxl#nG7=I8v}bU}NPB@;)0Q139VARcaOX5uDRCWLWebcEWrma(EtXgfmF<U^Y<*a1)<%yN*VixeGoQ6*<VLN+<4<Mtx$l{#9R@_9Gdj>etvZ+F9m>@3-Nq94AYtA<3CDtSn1M3c4qQ+>lv<LU~v_ac4&{M!`*si0L^ES9*F<;C!PK@sc@k_UI_3WG^#Us)m;E2AusfT&niD}<>kE0n1)6?Ta%5eZZ~mQXKO)h>~QOKY~a!AetMhwTo_9byfE^z#l~?m_n;RCQ~FFf|nF0CLxjIwiqSk_f{#3WWl~R3HpXLDHzp0tr<;mV8_wN<^_CiUm<bL?O%s6HL}Z6xu4XP$KAO16^<XEChXk0D&r1E5x2vvG|R*(Y>l>U0CEZ;RnL_)ne`=jok6H(~e;ESWtOH6(sUZm1Ha^T4U!MmkS64YM>`0k=i&o^mSEdu~i!)1Hr26mTf#6k4NHU+o(+>i?D*!w-N!=4V)21sT&G)*cIXNP>%V-vTCBX_bijzrnxoSunW^PQHaW{?7ypwvaZ(QAiZn1z0P~+JQ57`szB;cQJ`RbP@rImqzi-6a8YP>*bd@h=Bk>E)E-~ksQ`dXC86HKO0s&IM<SaeHnX<6+9IeAl1Nm!wj!!%Buj-gY_V&xj|;1+r?m<ysFnvy1=3YD%KETAC|0bM#fVg})+}W3sOJ0l_<&d*uF!>9w>U0qqKpg-464#lKc7#l>IH&bO=5{cjw0cVsv%RYC2>9~jxt?B`p%O6zu9^1>ilzBWv_yoXe(C*vZBy>s5TX=QMKBP-ouOtRfG|t(h%XfcDdZzP*<bUMGM8fuWLqx#fY#PB1la)(x;+qqhhAwZB&JM-_~a8E~QU$T<m`CW4FOzmI4h*#oE2w?>X0_<T8G9=7U}82X7VSVsU9JQZ(;05w62I&qg$%?bUQNwmb{<VX;X3EF1oM?+CeSLf4KsLf}60W?8d9v@0WB9ow4ZlIq3Pwb+J_S6-D9*)XMsbHsvWpN{{$X=L7C`PN-8oSMB|x<CE*Dkc?18id{!`|Ky3Esj;y)LAZR%#Nwm!GQx-wY^*>Dhm9Tv8y3c<$KaeKG#UL`?kk3CzB^L`p)+5QsLlDMcC=SYZ})lB-p=SoIG9p>#AORTc52FcF=ylbQul1CX*4TKUjq04?2C{{>fMTlX3egCyU?P970j)yJ|^|C{M-U1e}=Cv(Nl(f+_gY<iZ^v5l$x)qOb}^P1sSDRGqW=qRkf9W1GizaG@@b4nj7ax@nuusQFe4_KDP%L|k<#6R?SG&zUwGX+$SL@MzU-G@8eRm$aFt$Wo}RMar_Qu4SWnG9+we8D(wDct;XP4T*S!&ck~n%Cfi@FW3d$siO#f?y(a#G@q7%!fvExIv{gKP}++Y*P%FADF2N~91P1qw%LObA0iwX_AY56va4nqkBkfq45?NR9_xX!z`~PJnUnhgdz0FlW@EF6rjdDPZbGeOS(as^3l@CUijX$-+FVU)2&qw4`&cCPqhX3>LvtKe3{=%j3Kk$pz`$T(LdAszi(x`VQqm&Zyqj-p^1EA;nke+!9;}q;d673zD1%~1kNc4~)?u@?kt$r;O(a9#8mP0dDK~^3FUyfdmBxxJg+#>z2-k9ORFX;};eV`=A#CIf&-%v_xBKaVk|cd9ACe^fq(tW+Nm2!c*bhPsifyhL4_t++6hy>Z;#xP_gxF|LR*$lv)oxzzn?6?~PtJ3>@$QGFZMq9y(A>7|Wj)H0pdy$?eIf*4QX$n370rWbm)1g84OJ9Gs0v|Vv=({RQAiR_1SQyD1Nk2P!PzWZe@CaR<_!C49Q}~}BXPFpG(N^*Bx?|T8}i4i22QdxXptKsJGP=%R5SG6I85xc+sT`F-C^g*6W%D4fHcnLbV}M1-95o{z6a8gt$yv>oa`=ROE|?#I@yjBIwy0&mHc1@d~qFiobS!o{wbZziut(1qk^LSYH*|Dc|O@=O|)A)lyZGW+4HyMKAfo7=p7j3h{bI-4HI#gz2GPt0$8RVU=JRML>p-^;>j8%ld{I0hKL|N?T2VD_BCCeS0iYRxY|2}wUMelD#2xvcD1WL2@l4f@~W8hK-Tj%Xgv73BYYPfbM?4i2&tLc$z&=gBDJRZu-XO<Dn9It?Bb$MlBgq6*Y*(`MBGLm0&Bzwg2lE9VJ)_HL^`sDWhtP%%5$yfs-CJ@tyv-u)y$<WC-cZ^HrjAngmS4q?1qg*ND+|zY^ycXY(|`Erw9w8cDBP|XlNWZ8@WxUk%3fXpa3CcRH?KMF=$(ZAyLeTL>WgYlyN$2s6%tE4Ozy~pr}j1VTnST1zD;HL=mhksPxy#EgAs;0QvyaKmZ&Z638U-a5NYSk|a;`J#=CT)Cv$q)G#5CLO=we3^U9?V}t+(05FgM0D@RmFb;d}J|kuUCZEFlNAm^+@EMmx>11?6+ik-NYYqA4W=n0PtaNCv+5h%-LZN-$(pZx1@i!ls41Nd7T9cq1;ljhjvWmr7#gQ?lFLok)p=tpdszVB`2PUv(m^?I0sz92Xe5La1MQA6jOk3(x594Z4y~|xC-Z}~+OrO-jSSz(5J~3RIydPw%lqTh%wc6p7HuI-I4gw_VaMs1!38|_oj;VZdeNke<P+&YU#=5Eif$jh~0?kF4Te9OoskMQwf%4;qn{0%w{XLE&a<XvYi<1J|74))IwX;Uj_4y|OxdPK_Lho{^i4pZ_5nRaJaA-d89;1N{MZ(8(UUf)z&M0!Sh*%=C8sJVWW_L_Bv4wlwVsLF(T(07Tss=!)&makMRk-lIj~=c-8Pf(w(n%!5du_#mgerB~s|~Mn?Wdl-8!u49fe*6`bnu|noH(9SWK{YhSSlxkt2_zeL|R6rGw%O&E8){LoE~`-!|%VO@F#GIcG3sI1>T^-tZu!E^8Ali>>Mj0aFG;U6b%e7$?(xY-TDxd+1-*aPR4U3Wy4i5yt?AB!Zqt?Lttik$g^bIIag?bVw9>}avP~KdB~$QbHE42qi*r*C>G?dpy_^_Y18A|-4NWykv@s#h>^ux=FC1@Gmj_TxWnzCZuhoc6QBVw3|V&=M{wwWfI;Mw)od#brIzy_)r}P^10l%mhWcnl#8<@pQk<PzKs=t0rJ|+da{3#W^Rdo}@LLfk8@YUblrN8|y~QeFtxR>Ub^{Hriuv3~)ywjcc$@f8D6n|0aHQm%ZtqQs*#th1OdgP!IAP=Jv9(K_TNcMS91FQO!jrri;&G*mLAh9pMRH4X?!bIDZ2BSLSWmnI>cU&LKfIzbX+mop07BR>wXuOZq@n=mVwD)t>c({mRH|M*ga}od{0MJH#^UX;_{kaUU2Hn?1-REgK>$EY1+0TP7K<$wdI5kjS4+rt=opNt0!^k9qn=JJ9K<RZbdJ@9%YxaGq4Su1iDh@G%jS<BzOe;<Beg*%v<!)0o&~zJt0F?Gw?QzML<ktYk)W9OiMYgXLf3=A3a0GG;F}HFt8zL@6iDpJJ;13sftnF>Wx;p~oVm!w+w?i79^;w^vh;D`9*CGdLyK@BdgHwx3sZEgSr0$jCr#F8M-wQa)n7OA(G7z{A%NpR#4F0T%lKyBvn*3!jbXM`Nu@bQAb>0HbKm=w`Ku$cw=rKKD$)o8U1TE%aq0KfK$%(C>$a^AO(p-JapL=&==5Xki*4IsvdFC=XCM#Cf5OoIi2zWz_@fcy?fMpZ75OzYSX~8eqe9|&eEDzFE3jw<_?%0oorf~#q!kGyhv@@p&%E%;46wLBy<_PZ_1#M28i-RXrz|2Uo)rFS$vfceBSJx#b3@Ju6aP@*1lE(3U8A-Rvp`jG5+6}O1csv~vVhy3YL{FiNI&`c<+{G%+FW?wDm*@vJL&&!m0n!Pzq0dcGyfh`n=MEMwNiQYN`&$J&!*0i0^JXqcBAT{ci|Sc&_zAu#T7|i2{LfAgu3|^d9Q2kcXpVC4vMf<KX`*KmaO)$B>lSW|I!69AEJW9ErG`2Q8!6}<fy2-D^s0{c{FT40NkQeWR=-^1<$fs%B@dQf@Q=+ST4JpJo468${k?2dhB58&b&)G%UA_csTsy6I|V8VNJU`<^@drvyU=CwGhUeq?=at9ou~E`*O$xj-<GSqR~8KQryz;0ART2vK)K%Fy*bFchr~b(DYcSLJ^}EM#CwUHf<y509UXRGN;7&>>4nSa_9}A+k*Iiu`$|`0T>S*JYlE7?00s7dgTu$6nQHJv^`B?9Za$0PO_)%@?S#H>QmY0S{Y3;($hVjPGP(p|IAj@-cnSa}Vprrnpul0lJ}p*Y<E2N+=&JX_uxI2QICM*Q<Zt4?Uq;DXV?yrD>(9VRG}T@C$j;N&!5|rbF_y=)0t&ZbpSaxvbzc*z1i|z$WA79ow;vL`egn`3k6(&>41hm65e|&qeg&zTE(JsB;5Kw%0+x@P1~3e(txT0Fl4p?U1e)g*2CSyTE0k!iAm38?hhbV{O)Ai0J*0%V-~U6O8voD4PNPuOk9q0omzu0`Mn&ebF5f~b?S1J1g_rTyR`wc;{*<0c;Ia0{wk;p7J}scVCOhlis9PbyRtWKzNAtR0$Jej+LHkod)XHNcuYYMi#s`6Z5#?zhJ=H>q2zjU;9&rz_a9X0J9u_2M6eC=z_VLcSiX*IQ#coKZ$$JJO3u`)(>mNm-1SanHv^Sy3?>>jn?E^zU-gkR-cG}CF%VtW~hGnr&zA2XSOH|a<rYWr#4EX$Dx0#IlnYD(91c-{2&gZJpBoX;@nmxrC18$}#6Fzz}ihG5SqvOvp`-*Fk0%9n?o;b*E6EWXDU~Qnna>cO7?TehD?+ff<$x_$D&RIvEQHKIMY0~c`bzW4UHew7G3RkQR0FYbxCIMxyVG<wbG$%L|_Gjq|YuzP?eeHo!*KA@W;q-V04pcVwccP!WQ-i=}`YUH-slOXwp@lo&Bnl^2p@e5x!h!IY-VGVX<>Uv~Jl+2TnnP$!AerrXton<wjpWDjoga;&24bPns0)i==MAcy_&p8Y%qP))IFPfax@m3x2xJ!VIM!2Y<+`}ws{Fc$E3bv35XTJ^cw9xuuW5~PQT4<Z-hn=dk&Q}+%HVaVyRR%*>u9fUU>}|qpS8wUX*Wd<d~Zvk!1A%?zR*}O&Y8HK00o1&$$4{*nk&f6U%|(lOpml3W)5qqOIE{p;Esgtn6+pj@uBKlD)Xa#8mb}Rkn_DLYcCyHC7x<Fk@;94Wg#ml7pZv}^lAI&lAu?afv&F}7qwu8O7$X53C`gxKlj_asxBF$Q4snlMP1~{g;+cvJD$5svMMO2QH7WW!)_y(#fak)AyoCzWa`gIIQtqtn=~Cm3XfYaMH?Iki1$PE8R%HntW0zq>Vct~1Zo+GkI0Zx?Z>mdcRn1zy~ACO@w5gN@`ze<)9W@$U*@!?QcJD}#B1n*F4Mv}MOaTvtH2r_O@s5AG9R?iermU~UQDx#i!gu5V!J$6{3k*>`oMD6ZK|~^=sRt)1r?TZh+*=t2)yvW5V?TuFEVN3|KV{J63^;Cq)es6hIaW?R)N{-E49nU;cM#G?12*#<EJTL?(K}Gx6kN@o^TK=mJG0U)Ev}~4wGXT6y!4jCgC=J;6O-Wrz%5?PlO#1vcY(*C4O}eDl-Whk}}4c&M3?TU1`djPu&W>y>t!g+mtjs#D1rcqHgB_TqtCF`6)RHDkB50gJtur@Vm7Mj*!<Li3L|J*f-S2;c%Z}p}1m^6%V}&wUkbY2jJFff--yBnQpxc-70F|SSHSI!u1mZxRMEHRMo_SoV%smo0M)|fFpk!@%=Hmpd>Dc014m$wZs*S%XX#Q6Jn*CzSRcdX#}*R&N;$jy4=rOGBEpmV-AM(h}|~>CsFDlB~A3mS3T}A0{jcxgNLNCsjjywujL1^2EE9}P<y0CA98|J_>d|_kUtJYJ}>qdcdH>>5{98&<QmshJ*skrp+M)s@>(KiN<AO5iT#Cn0%bgiaU_xnlf!m_O?Ux}%>=oSgKhu~F&Fu)L#$e*kx+Jrd?7!ECWX2@^ykXIp|<V#DBZ;J%E?&gqVDCC!0@PQscg}{&fv%L#V6VZ-|32-fOZ%S`Y`t({8MdeaH?k9A*Gc|MpE|NFv?ySeB3*1Ao+apv(3fkc{NhlJ|}6Mt;lOvH_F2aWe7_>^>^l(!<{+OlEB_1xv-5uE*(|_Ldppw-M8g@yE})D(m2F2{z_;&v}1|P1_H|<YCyrd5mx*?jv?OQvKgUbI6%g@Oz6WI9QKj1@r*G@GG5;qi)4XeAF~L35qVnleOyh^WaM7@@B9WqOrR)wy$49Vq5oRg;P#FW1*&XhZUj8!J8G+fSI?-Bcv+9jNt~G|o;o^;Ss0|e(k6G>)zy4_Z{TAffdk|*E-517aGcF;11<tX*KIBBND44+@Jdjm^Y46j`b|*d5v22MV16C~`9*0pCoA}&;w0972t_cMz5T>~i#>3GiGEFgTEbBKX1G2ue$O42CsN%?Dwv?w>WM9HMR}|`?J5sIY^p;*rb(ssrcUfpsdJ@g`tzI*r9;jtI<+OW<D*u9k3xv`?12LQs_3?c+H7|AEzP)l*~HwEF9kJqg7*Li6RT|Yk%>*J5Wwph76*ubE)daRP_Xv;SR3&C!X<(}UyE+i^d&Y{C11+4&pobH%Ck>8J%rfZXuz41$3ZK9{_IKVq{CL3FnkHeY7KQI4Y;!~okk8?bcDGM8T&``I-TR0^R`H9?nPe^+ziCYdkXphxNYnpsTpw&K&3#H(<!4p^FVs?0VH@D6m%alLBz@^gr+S367(&Lg7Bm<1>q_dhT9cdHgH7{lt3S;*Fu2YBas?Fr8>C2zjM~wJOs)t)3@2XKPkS1Na|rCd?Q&IRJW|VwN*&js1v!S6=X_Qf{zA3uwYQc*|oA`73x<`oN(TlDU_gTCa6E5rohAqc$tBI#yzaFmynwN-FI}b-s?Lr-wA_89X1NSV8{x8%5LU(fsrAIl#U2*upv=iArK1$jiX3s6P+sSNfzNt_o8rhv3eznd#Q`DM<Hby<-R@2GoDFw=^~k>ftTh&=<Xrl-T@C)3`KnFbk)*LIPIEC4myTnP*`*D_j4<%N-|DV?!qFdG%5jf_+64hrm>S2g*_bo{NZGpa<htUA6f3E!M{XUmI{6zlxY)pWPueU6ZOeX_<HM9ke9E;wgC(U3<A~IC`5aJ$uf^>H{hcO9P@v4&xeuM9IdrK-E88F77yCWmxx&c4g6S$g3fnG+5rIDzKRS8=o%Lyrj8uyAY48lY>OIulE0fbdf|h_oN~ug59k2%6Bs|6klK1e!E#C%gXMTT#U31P2=DIEQPt-RcCvC>fyA{?Hn=1Dc<a<3Du@jjcX(C#GK<mI>pMPp(r>^hjZeHBgYXYw!5!efo-96M4NcVe8faC6)CoDoyK^?FF?45rlR%R4H>mlSxz$<<k&DExRw{V+-!%N0Ns(vLS$GHbtQA!Mn~0#W#jfbXN*LZr{Q;X7`;1**If{}UCFlHb7LT^N4P_eU8>u&z3>1jz(F(=LR_5ix7x*pWsTxwfNnixzNSDP0$i@QfV_zJzgDp&5Y7=p~kAwI*pc;fVe!V<u<wTHB>F||k#tM!T603<74b_>e<eI8d<q~ty2gQ3yoq9$N{||ZoO{zcz>YCpgzN?|DOdSLL{|ORJc8Kc9E-4ZtT0YXr;IqOA<Q_(J2idW{xroZ?b`h-`VV>_&6TVS7-AYrQOJ43u)|>wAZ2Bjjqs(nqH?Mp>4kX)#Ztp!kD7_@KAQJ<bj5|lp_U;ctB9^9ck>)?4exCY%x}?J?mf<`j&{%M~=niKnXrg{Mr%S&aA7!oW*l)-X4J71#tG$|)Uzl*7c}~K?1wi>Sq)rIM^nPav^o`!P#W>icRP`9VAe1Me>4`Xlwsus9_+g9qZqd;<JLuxTZB1b9|G2rf^I^W>Ra-;vnWjA0q%t@u-a~f$Znc5gO9otz7cNlM>wmRpV)a`D)#T)HSCg>cAq%>)D0g+m0*MK__5(U9>BZMPI!mn|U8dN`QNaF*M9$Zyzcs{Y#D&h$!JREYS8e#*fhQFzqp0EFPy=waAz-e!B=?F(5y2HgNpRnON?d4QEn5P`D?X$Z8n8tv(b7c~lo*ORr`T+xpBYARR3>Ofj|BQ#QOvp)PC4bIn%eo=4NC$FK&Jg)(vAvU;kI!IXCElZyY118TT3_UX_qZt@VAWYxP8%&k&39);qN9SSOI3%QwWpTj@aT|v(w%X{QR85<RvA<1k@reU&D8@BH*DURZM6A+@OLBI1bHXmYeg1)>kjjb2uR8q13{q&L^zY&EclMMz$%uwXG#n^S0~silE}3LWo@NH^J}DP}U1TO3kA@3!=;V2Z;3(l9lU($bjFM^{v*bc4Zt4k#P{WSWbvAk_gLNxL>j*{PB`G9qwriGQdj~8qQ|fWd`Gb<<#T0+!whaKTB08DaN{tO5$E@vTLpGKc)CD3!2j9U$~jX5HrZ%mkeOW&{+3{6gA5R;40X-D;TtjQ3ISxL-_Q;)b|LVMAf{PrJBY#?q&v=4;^1Ut~MT&55Ab@0!n^&vU0-x10GI@yNT3Iby3%<-BcRic6O7#upK|hF-jImkdOCFaY|AVDJYc|W_V!yLf&sSU~>|NZ37{rbHUyo6?vbdl=sI%#bn&8IEnT1dNJITDsdCr^kZ|Vj$B@|s&FRz+0gKadY1mqBe(_`PN%_}7`jB0!i6BX?rh1^{oORqVEP!$T@e{P%bHlAE=$E5Uhp=Otbqd>FBBYn$n<TBgl>LS#a+d>iEoaxPT`(Cw|mw1)UPYG>PdA0n?P0pj36}Og!Vd=0RTV_x1MT*`XS!4?*)7h!zr0s=pf)`VK<vDIAk2QQ&aj6b87b9Vw)lx*c4LreEvMQgb&Vi#kkSTGaC`i7~1vpsC|D#g9HLq5K6NA(#?sqr|RT8Dt_%RV*~1R<r>4jKQ(g49r~XdUF3|r+uyUfA@{$+_#><5{Gq-3?nP}^Tv$cn=?~nKvVJmZJ*8=&m0IK2?$~iGp)|OI|FmnSiJ)UZ5j++9rQUK_xyqGib!v&Jmad*kvT$kqKh=W4J6%<MQ`9=L^><vv&`Jv*&<L~op=|fB)uf~uA=E}V3GCK`nnpbU!Jvnhb>xYz%K>)&=Cz=qHI;cTT?a!$okl#1JfmS5by^Gily~XsJj;eUPW%dzvzy>N9u4=_K-uT=x=(g>?xn2b0?GvvuIJ#MrprhPr!ntbyj|X49kLow<IG1Mf&dJv)IX&vY|ghzzJZ82nDOR+#c7VGx=bSy&@@ZINJPRD3K+wwSgoY2Z0aBJ9VtLQMzG~eV3PMJA}_c&;7wqu5Hf#ScnT0p#i&#`djFitb!|{z;DyoaJ|HSN@KU4@cv&w3FOdxXH}^f8fw{oTqDi7fzROW?6`6-XN@M^pxIm^vg%UDHmO~FV{~#@T&6pfF`5K{MGx(I51N>IHZx~U=#!6#Z&899%^fDm=6l6U}dG79HMc1Z`x)|8t0Xdm-sILX1o_+ixDz<JmEgv=qM491K(6x-q?D6sy>1Z!GyCn}`Sv{v=kz32@ZC37e7kAhmG5AayA)VBC$=bwNX%yUq@<xBiF_@i@e^m58ET1=lo7DPkOtsitdRfhJcvx?xBAy)3k-%(YHlBsp6y9bORWuR2k5bm{nMhQH`6Yx%<Z_bie$pBHx-3J%z{FE(*1IYLJ*Ne0{imU^^K(3D=b`F&q;Y6ywflq<TxTa)-u^?~Q<DKEq-cPy8XsRW5>WdxHa$a3xD<o&5??8^5nt}koat;g8#$KyrpBV1oIf+~Ut{xZTLRpD;%)GEMtJ1_Q4!=0<Pbl$L!bOkH<y*df&q_S*RT$fg&mCW_+Byqnct!Sy)g7l1uC+XQ5N<PhdniSh(T6%_mCMC>ZxAA=w3XP^H;{V^EhT^S+DHW5f2B&lRw1qkR{fxXC3NnV!RbO4@wA%3+n|vAN8O{ugIUIJJL~($4S%?SG_ad{J>VhB5-#gmmaFav}8kG8tC<>zhyuA8N{x3nKbFCaY!1K0F^`0jSYz0xv9Z13t7C@RCj@jAoYDu?8Z7l5L^g>HHQrY8l~Yy#TjKNyMz3ZJ@ius09|9K=-Y_$4t4%S53!fJ-6JRBZ~csv9xR0G^BZp|#qN|qO5@9)S*q%U7!fj%yW67>j=K^~_RV6V>3K#p(>(KY>C1DHa*u|lTe$I-uvlAe$;MZzNnV&|g9Szk8z}Zw1-VpmwjHOBzKM134@|Nei*)g_pf5Go>Bgjr2K^gsMJ07TYf1N!!vR+UL6L%;GJFy7e^Bc^aT~eMV@cCroCLWxG^%P%&jU4OHT|AfXYpbK|4EM{Njh<h2uT$+n(ddAJwRD@Es#d?h=M`fLPQYzsrV)hSS}Z!fKfqeP)I4ng|H>(eE54GB8Dan^bj2!^Zw96XH}xfO@Y^EmO)cJ0PZ21hq1RinL@V)De4^Let~Hk>A{yr)h`KTsE|h{tVE_`W@IwO-C4jI#3O69ah(~<r~)}PBsY<pa!RappxP;H`IfR?F$9}vl0^V6sUjB|;f_S%J$AJYl-Xf@Y2^+aWC}q_M+WGJV4woeezVL#6?qH%Z-q%Qz~Jnte*gYVvT-QwDZk~M`_M~{UMDHYY1uBw)gu9Sf_;9YgY(5x#O_KO9h*vnlY&)J^WAz5neU|v=^UG?X>6j`AGK$4lmz8pugAY|#C##u2lW{VcP6jf$Io6E6dT)PV|Zr(qG`8*BOYQ6^s7lM4HavqhNEqEVsSxBr-~idEeXaxvwYrNR-5}nV?ctK5MJ6EQ?`mFT2#hVr9QtrY?p1&@FP@ZPLB7Tobm2ECWGLV2ci7n#>5ru9(p_+aun$N*RUk->A7>PVw@7(JNYUfM&R_LKVLNck^TIZ^-N^u)(-2hnVIwlhC?)!)!)m!I`f`%T~n%r{}()*dWSX-1icUxd?s-9nT^fZc6ZE%XEq%b-I<M`PXzOU-S2BQeEsF(>QC#IUN;^E^>Utx8auKae^wTU_r2ZX{bne;_^n%<`CVxeK*R4us8YGjB&$FKJBhSc$SPcQC#fD(Sk0mDm;|gW=wqKUtT+F&f(sI;Yb}8<1VWTE^w7_b+!nhBLuTRxr&TQ5{S8Q+ZA+97fVH{%6V`@F*X<u!bst_|>@KK#VVg-bMSpFkvapk>*)6K*iP}3TSi6=mX^0W%9!k6hB$*9>8@ynwa?k+Nkdi+kc5`!fN(f@0NE}+IemYP7<q{2eK-DDT6Z3eMp>301Ade{4j0lH7=L&2*UVGOwj0brB^9ybMOmL1O<Hl*p8AGdrj-Oy)1CcSVp9D1_LgZWcQoA!?rU}2!LHDz~ZO$p`g^4~O)_{U~eO;mmF6Ov3nl+GW{4-kryfunq)6U&*Js9R-!YuLB_0SsicS}`==3MgAL#h04GxqF-7xA}ZgsLLurkr(hWaP(8C}xo*3;k;DQFHq5k%BiX)@tmkJsB&YLGljRi{y>lh*xB1T(`*3S!+$#5ea*&o6#~1N>mRNTaczUAwB!v7=&hwdznDXG97;{cyIDL79WmHwnPTzH<CsdBH0Td2bwmlEhEE332JyDvKvcX$+4bgK>Tyzj4Tj%y1Dvu+_$_C7Gv+qs&w>>k+@hP%1}8;I1o>ldbPC$K8%R)@8E52<@Zb)>^pYEC<$aEjpU63-?Qa%UB(mmR*8x`a<#Y=LWit;Bf$z|i;oYm4Z})u9W7ZIM0F<H=m4t?FYp&C!(U9UuvRRDx{(e`bcx`HMyViPOUtV~AQK%FE2^%j30c?4Y$h<pk_=fiCxQzmE_)Y`g()@v*GO*q?Fbczw=?d8d0x#9$-Bc+pMr9^$$gvACQ(A}q5RWFtz)E??b(Ryt-vPkv7?eMJlf<TdG|;%F`$3MvV+Sz7|7oH2nwa;P@sR9kQZ2Mm(T7yQxaBb1tvtE^K=blTlfEp0QGm}#%5yBLI&z~qyofP^2G5!={<R+>I$*%a?63VpHytI`a{0=)!+}qG?zdrj$cy0BuBqj`S#RR+oIZnmb^ILEMqnxIrmHGR&GdH>1^}!s}jcEIz%ir7n3a)Oz_;n31QTtj%RCD2Ct2Ey~IV`+U*=Gj64nJn=JtcY{NVgIunj~xp4_Kzzh@3#C2w+bolIa$Y<XoE%b*URmjJmk4=nNrHfqi8UgDr09PdEEfR9G6h(S`wMnGDImnBy@O-Sk-leloWr!v_iA>bl7kn>=C|p6rlZ9B6CkU=6`8gr7F;{ns!vi+l@tjk59NBDaAMUO9vAHx_Ib)T$1+#o5s!@wqNm8JKSqr@8fz1<mnwthu?Sd~g#IazRng1yR9R3m*7{CXku#F#pK1K*C&oi~P*gvhz;@~NV4fvq0?uZoMK{tN+a6)zFN~bF}17(NLIDi&7b5J!e)jJ5-oXjG_b?Hm{qYQYv`Vv3Vmuq@M@s+@~Z5*W^QwXm-zky#7ihy3!I|p6aBr#_P@B*(uD-%xKZZANP0%?#XqT>kX;)%)0P_h+g_Lq3A(^4O>@u&b?P4j(4qrb0@Hb!vv6(gYH;`ix{fL|3mgI}*_;a8`D)hILkDqv|91m55c-4Ig14^Red2Y8D~$bNDKdR<;F3fjvca=T=5U<4XpQt|vefD~!bj<-uxFROvmztd{Xb7>~T7jMs_1KMRm0wu1Rp~RyChVDI2D3N0nv@BqISm`^XQh}*JbQ^onnDkkT9QWhm$e-Ll9neq)<0J+@K_Jrf4iF42J?+t#Fk2X9>EzgI+C}tsNHTZz5!!yk*Ey<!EDAS?ru^qpzG$zNTPn{ab{K4!%G>B67ngV{xv;1c*=);h2SnCqt*yU4a;5OFzs_gD3@GWfkXup27~$oHMqY=)`NJ8dDkjUb0&;~<&%+wn#lZfbxMfaU&8^R<iLf`t$}_2HSq^bROvk^}z-K@xj$BuvHN_`PlI?}6QWS8HHj96sKt?YR5+-zs=4`|v<3xN&LOV8Y5_Np`V!iL}ZyY%GDZW=va4UIP<>6JJ^uN&3`W;@glc;NVrS(>1l@m$bey*d0tmrcS0JZ0Vd_E60dIvk_-spwem=o<mWtl5J=U!l}v7u#Vf7~JE7|0y>U^=)qu;S)Nwo1toQpnZg^B!E1m((x;SvA1z+QKW_)<*ySX~B1PDUnc?_Q0e1eC0QKhfY5AnotdWq&^1;`l=@^>ja$GE(+%>+6uZNbEq<yWFTsk%N1u(Xp~g+?-LVFjyNHA#mFkqh{n?@K&#;p1o--ATus8IHP)l(mOw-1{U{%pr`D3JNGPDzxDrFCMk!1i&r(m(e-iZJbDGZxR=$Uj9QjPf5gt2@VUUUasY}GCW}iF%v^hqBhihwBs1dT@275JI^`6FIb_Tz|Rb1cX5;(Fb*$l5+g;;Sz*#F?~ID4LMHBxaUWS58!7(Nb0678a?j442_8{R1k5fE7rY1j2;E8?j5%Jp?wQY1&qLllGnWp=5da0J=p-i7XURZ95%{fQ_)sNOIDe9T8!V-U~MeRrav8=vD#EobagKM0xg{iEApb!1{ddJ;a?+5aQ<{!E6^E##9{iu~je05Ln9QiGs08`g#OQH+IrK>hEORH_T8QboQ`z0=$VLVBu<)x>Ez-((yPv+)%FVMY4W%HWj)58N`(?TxKQ6tN22?H_ClsV78dObcSH!kmMQ!G!7>?w118&dE<t5z4{w1Zh^Qx@f>IdbQs!W$?i+(g(b}87IjK5Zt3YrJmErKVs1x^pLB*_Sf6-P>39xj{5>^iA`<3YYJEUvE~KU!kztVC0I3m2hx`n)6cbzEruN;?DP@jqqx%t3&r6eqV3`N4&{d`Dje;K-}WZ!4u#=86D8PPvOAu1z`IRtro0HNXN`YdsC<&I22jlJ>0s*E=dV4P;fv9J0GWgo<V$SnawlE`jo!Ld%h;AHlI4DP4uzEwK9;UU!jW_-EfoS?q5X+3kPhBL1f1;H)1p5+A$6~F`h!V5@~4Una1v5ZZypgkF7BkF?cI#|vv{-5)a($*mi={3a~XJ+J3I*eM3vt+RhGOspG5Q|4a1_kEC@A8NKW1*wF$f+unMH<h8b@c9upXG<1M!iy7%QZtL=jN`&HjX`kv=Q7{O<oI9W!^|9-JF&wf5rwbqci?f9KSMMIos)b9(Tf|fBJdJmOjk>YEyJT209tF0z_VjRUkc=JBb7R|0d6C;kqcxd>4gZ^Xa!n;42H(+*y5ox7u`MNl}6Mdx$lnDM1>~Nu=YLOrk*j)o`a&i8g4}5fqaE%Z&*itw|yuN6Rg%G_MPw@X9j0R2N;^A>&CW@tC?54rbI_aCLm2YIU7snC&h)RvG#<t>x*@)btoR&=Lhv__a$M+!X{ya}j`=l8E%b4$Z$;`P8EQ2$Z#JBd&-?28%IME^AUQb)uu^i^EK^QdOAJ#kd&~Q3)PHUT*semBeViGqy)j`~v4!g1+2(!yr`4{ircB#qhAL3?+DKQ}i1u)y<=nZBDq?<(ezWcJH7saa}P+$_FD{%z>GA?@p8c*z%Vr5&b<+&TaD%lJI8ZDbTX)3}zR53(RpNURvnW@b?+prGj<;jHJ2}+_6=|7hY94F?NVXm+oR?um{8E#UzEviTxN<+I?xMIEF&>GE}4gLAm6~APXj%sEvZwRZ0Qk0uio^EA<EM#W`9UNnm=gZg*%vTTT;!wNuA@-c^<t;?>a4rjzQ&}G@K)}et>B6bJ^u<Ti^%8lFFe#-;{Q3W{e^fO%8nbgDE>X<>>e;uJv6Moy!Jq@&&S^AN6Z4;e3@G@n<tb-}y4b{3R)g?hfWiuu%7VM&S;#(w;OF2Urax+dN%^sE&twS=RjME8ra5Lt|6r4FhA1x%6h3e`h)i=~hk@L=shnP`C4D+_q<SgU;JM$MY8<lzo=8axhmIatd1pRoGNmHL_SC#Ti&6{fvi)NsnO|g8oYp_TG%bc+Iy!2qT%5{-tWmARN@Ylrtkc_kvT%PFyCgxRqxU})_xRPZi3?&C-vo?%x3ONSmMZmt${w+_qtrD(Vn1I>99SSD#rnHHEX&-;keC6AQh|8L!$J^2|0Nt)KC%rs(A~?2yT#0s^+Ntu`YVXQR9yy6pPPh$ubhKZwe(UX-jQ-V+3HsMM9>Ml>OYZo%bav|*cTdU;tb@%aU`QE@L@?O1UCdGiLRr840IYDSmpz~2AFt@^&bh+lIw9e?(pw$^DvMeV+0oiYo~%*R8WP4#eF?vr#&~x?b-p*nv_LpebB&+s(18sLGS48Ym}mRPeNar6d%7O!QaPPp+osqK4Kq62nPcrYR=G+<=WfgZ`NJ&{pd^)A??<a3A4LKrdX?HH-&(PH>V)Ixgbmd4}D1}&@|fhMm0T;DA05>6gW7-zTwwrGCgWOnQ3n^oo6vjy4FcL&aMy0_TEdC_AK(i+CFx&K_9Y$fzpTHRzID}xGH}U5{A-*pc5Mh>}}^X3H^-Jeh3|tqSjqvl+|(KPkJoe1!VD`Zzm|eXo#x55Vf4XH~l}1nVpyu$~jxpJUZ3J8po#=!<q!S#^1BN@AabEO=jA%pB{0z&p*{zC(&WmXL8j8%>2>*1kyrFBpBPdWcQ4;)|}{f9RE`O5k@%P!qC$<sezRirGdsUEU5LWeUoJg5$3d?+)tfZQ=mYlK66szbshBQbwE-CL3re6AUt?Ndt~GsTZ*?!D!|5JfR<zevxVq(MbY8!NK0kNE_On9?Zoe24UDmYFT#IWRj>L3kyH(kENw_xif{oTU?2VgME4hS+Me{i52OVt%z#N_Z5?<Al=lpR>m3c-scTIgo0s$<J9@VcnS_=d`Q>W<C#jl&Q>(q0gAUca;PDXLy*~)z@tGO5i#mp^21@GV5Qk?TWKC@4vFJLt*W-qdb{dm}tD`cqo%Ti_akBCdy;|Zqr`xG{38SMCKul?{gaWh?suq$_W6ju?B&9JYy#HaR#lXs0m-UFC;*|G=p3EZ3e_;6r!!!7=*KXvEq7}2#_YF2AsMU{o2Z2Ox_nk_h-23F(2OPAfe3ZL<n-vyK995<D!HkHDP$&)>n+{8Y3%{T`5(Q-p!BOA3pg;k=%~ERxLbr-k{vpzYVa#*r3zuQgVrnNg?;f>m2+PeWz{g^wrrvO~5h_>JdH&D^<;J<o*#zzj&9Bu8w!z-h1fjs?m+EiR?{bmlFn3R)GnZI~{BR5xRYD9cw>B{}E{x22so9aU4`4P3?vPz91agW9qL+!YBzEaGE4?V~QCd<aop?-eVr5}=$>E_6L`#T0@%IU8g_U{Iid_-#EJ$4ZUhR>XJX?R*u``IgTkXkl*}8uf`vDWexm38+5<cN{=1L<SQ3R*+SKPh%R)*6bGdqYk%!{VQCL9oygw(qI|4=<)3hOoIl3F_XnP7cF#~u3ls%epcv)>!?cSkW+&l6y`&jKVBY({}8p%HPgG6}jlQ=kH+5C$E52evmzH|%6rsyzecdM?;xa&bzM2JZR^ZCM=zPuuPQms;Y3Dh3d4n5^{+oNADFug4K#H&h(KRs>Oydpzl+X6O#Is%8nCLX>^8E3*qzIB1hW@xxvZ-~qt(p?Vx|w6{gcen*yimk_nl#xJw3P&<Fyxo?-jKavnF`xD5Zu1d&E)=5_Nd|)(T5(V=H0@jKamUb;fasX$nUEDVq$K#qLW}Nx-6Km>&*DCY4%unEQ-gXL0W;jFChsRrCB?wNi4Q17T2Bnr(-hj}4b#Lx~Ge-sldqz<ZNiE*_)U}Lu*eqzHz&)4bu?s<Zj{c8R=5>R`W`0AVnIA8eG=1`7$@A5c!fwXM7pcgPPmvpWu~H+q!6clhXlc885s8%e|DB|Hp=ZOdJRtwmPz;MXxoIqkT;c*yW?)aN5z@f&N@%z#JGLcqQ%EFq+bklp@z6YAoWpe&g@zhy6dC@|S!g}aSA@TL2$dZLP6V)wcDN`6yHKLiU>Hs>?m^_`)57LgADpn<vlbkb0zH|WqfpXAsT&J^LJ;yyCVn!=+FI)ZjSmnB0}j=~RS7vFl-0K4+D2>|EN_ZW_5GIi5^5)Vy|1ZIvyTOBI734(-UP}Rs6L(-(@Pn!K(R0Z@rE&#6*8v9ujrd<H+GiS`lP0ckrD~d)eP-4A*2+b`2}-#DE$^>g6|qwSh(oFW`LyLcTrk_R{z0sE^f9YsB+}gV^U0YNh|G65@tZhSW{&iOT5U<$ZM3%WgChAxfX#jBKI&#`zJhdPCu5dq4;yMQ?N6IS6i=p7gH^<5n|zZbuScQSnyTxrAcSV00~=_3S7g$3?S}=!AY2g=KP9|!SK1KA4hn1=n1FJXLU#^Vw5;b6u_~7f(~y=5lwJK8c0oy(D!meIaOV$u&nyu#7Nt~B<90i01dxXr@b3Gu%|fca-O(HXK6+}bcl=*tsYAqOoQBWat{wzL}nKI!-?(nj?rT%i%O%EuhEMoX1wg7FjeGW1l5#0h1ffP>v1lKUtnU?2q<(sZIYFjF2NLp88vj+Th#c$$rr!64weqP3w!O?>RMnDUkcf!iVxLb7t{af_y&SCOhRkh8(C>~=EkI$7Nr7^|NS!E!O-Aq%}Jbv04;E<j8LMz9Y~ItNUr^0ZEX_Jk%l`&0SzcgW#rd=5Lh)uWmBmNv+vK~sv5J)D-KuX!Hns=oU)5M&AVDd+1Kbx>%xl1DGbl5ZEJ<pwB9iip)Q%KmK$zw@_M>&!nhm9%<}9&yZq1_qz~jJ1n3=9uyYfGXklpS&MTi!tjuzdtX;D9f{^Gt{8}54?=(W@Z#=d;8sqoecxB#ZH>9H>B=GQ8BL(1NM&u?ZvXN46O+yFjhOKEnb)eQBF)%9uaby3J%bCmaWOz&8`-L}*F{5n7#>&sQzPV2azINB=1wgBUn2B>&cDubjX>nzt_Ko(9E+Dd6Gc2(p0quH22ROS)qn+HDhr~urT|~i9{?+Qf!Va$chJ;YYap3!+*vY|&x%o+#6|~S)P%w??ED)L&1P?&^aIZ_OOjMbZVO)G-9&~p2l#VAQ6X7oGt190=rLhtPn~w{kR`BNLf-uUnSP}4l%P2yhes>ATsrL%^kAOLIW?G=3uWGVdkZ0101go&2^D(B5cU&A>fS_c<CF>9@;$TDumpec+Ef!^ZMTwOm!C-tw%f1c1l4oa_*ZG*=Mez)*c%8(&!|SoswkS8mMju>7ZaCR<z9{@ETppcZ3d>>We7uAeQ>Y7U5c217{;QW|Q2B}#Or{?^ee1~?1k@)%cA9Q?k<5W?g`y-u@L;>$S44L0_9qjqTP83gJ<j@Wc}b3E9w>m8u$#Xq!KDk#&Q!6nBE`q91}O)SemZzI-ML&n(OSd(vn_4+4~ydmbwu|!F?r<BoDDA$jG46e-{L?mcdTIyw6ccsdlG<Q;Z8a{^sfTGB*LYM$JEVpu&pB^BTf%?B<QiJp&3g|o6CkMwKMkLokD;UBFSk&Q2sHp0=Q|}(~)K}wvGvOG0kL()_w>>BO%l(wG~rAUNvNnjOUI;pu<4F*Vvg)_GzxTk9My8#xG#Ga0zjV4-(MaMxL5n+jfA}i|j>QV>C1x#m^HQ)dl?sIG|UJ&8`1OL&uPYkCtz0XJi?b^obtOoyeL%lTu+biw7L%LEfQT;*WjIa%MWH4G4S+#@?AOGEjW<>>b8dIV7vkl!ad@r2NQ63V<qKN@&thwu-eY;V!)!=7Zz+f-L&*$w{M2z}<&MPYK`C^iv`H<hBARz&J;B6k)?Ut?7MXw;ne9`4J%~h}TzmKOV(jR+clLeM48$%K5zof`Cf^!;Rr`-#T<!_Q!wI!cZhI4e;jPl%Pi5zH(7jL^omX0x}iAn6f#b(`I_^z18<B6w$plWJi%8<Z|n_wg8{1n=n?=^Gv8-t6pY>IjaNi(^^PKm#LQnW)@jmM<3xi9LO6|CP_9(+<e)t6lb~`iuz&6vGXHrQ0suFS)7dlkKpEondMOwq<vM9Dbj-dz?EGoFg#27fO5DX^14SEZNRu>C<SAA$muTV1vGNd<OmsuNnv!3&m5o|qde=Ff`UCSx~i8E*XXyPG=Y$MGHK;>>(PEW7C9!egJc>k$86axCs4lSK<%|sB7z`IMo(Svg!>Vr(4T)pJhu*t9iVze+S5_(aV18QWY7qf6xX4&Q66qrGP?+_xxH=ar##54K~MpL=wetRDMM4>MTzT%6DMi_4TLnJsqSSTW^OvkWo&{`XhIi|aPE_Y04bNUYN)b*Z#c1qwHFQ`zRz(v=RKDNi3wQ}c=&2OKNva+T)8CLrM4bDFi5mmKN|ZYfm1+&E!>jIx=o6Bbk|)a{tG%BeK+_vKL~+O+Zz%*bfe(mG(%JNqD#MM0>D->UplYy*3@(DqHyEP<<Yhyg8Yzh3cynY;}~FV^kN14X=3x1Urhc%!_cd?&v7l1a20sN%2@`@Fp(nCh$k^=KsX8aOWtveSgK@A6P_jZCBI3yZ24|KQJ_ZzoQ1mLmJklAS67x2<{UQc&%#0Mh3irAAou))j8;D`W4u693zfEwmefK)zEuz@I)Qj$`@);PZ6#O*4%07U%d8lr>?=^@fUo~+B6YlksEOf(ebwfw9c~FC>L}Fl!(vtje2EZn@oOpTG5J%9<1(7~-<=#_I%cNG#%Lw$esg!+-2Z;~S6V!&FIL~WdS*d-?6!nujd#$0^dP-~&47n@2)&`u+wn>=QB7fudq%Tz=wkVhn+tzcEw{}m>K>GUiD&eq-JRF(5pipD4>7B0P{#htsR=faSxj%ud1OMJ?uVia{cdu4S=1cS9oo`5943W106N01sy#Fa0%{_ngV;S)eF1`Q*eu2yI+hfFz^Pe3u=3YwW1XqyMj<+jj_F1f*dm0#R5*N{4yU8}{DsCFbsKwJ{+4FkW7Jnfm4HYk#nVaX%s?U1osn&pvz!avG^L$=2JiYz&a#7;+40M==V-A(H-I3VBi{&8Ke7EFY;@a(PU*ElB6Rr5m0!mi3O+7K{1{`_Nvi7{@FSFtqQ%VTFX+tWAT$V+AN-Jj-ND?-=6y);8wT|1I|(#za4D%#>=#G0REgoSuRyPk*g*zOj^ej3zXNWpS&_d!TV1Sz)y3K_<eo^fLCp#OT79c$=FuEB;ELUJxnxZ~)=3LNk=O@PWO4Lx3p7mUgu!f-Fzh~C^yuVf=r|J>jbBtS#>9+3R~J7eb<8s-&F4>F9^2VxVdql=XV3eef<}ui0i{hCxww%>tDnPO3(r*@hO}M^Wm0y1`$Zy`hz3Kv74GpFfl6oC-=vdaAZll`OhkT2M$F}Jxo93BP)xuW@5ZKgtXt%7Ft(6laMH=fN_SEF)_ljcBCeRUQoeN`R%K(;sR3=vfvz-p)afFS5*`%qd}G+sE|@Tof8j-kK|8{_Af!Ao2vR@oA_EBWae`(ZuMLG)6SLy$v1fP}HB9u&kjaD6sdLR(#x4ns(I*%3`;^u7$myMbO(RO0-cizMYktPh?N8aTz3^R=&f9)uNNi2Eol(E_Kt&We8e3KK1UH=!m(~tGV4S{KV&xdE)f3th#8wrh`c(auH7dmK9%OdcW0H~y7}@ZBs?2CW+=0bED_r!>Wz#|Db||h>1-a-}9~zFGIpiS{x?oix5cO@nh^T&}7D<v*fvNP$Q3r3HgF8N5`-TDrZ3-JeU~v8f^j;!IKhh?>|K@@1p0O?FgyUc#l|HX-o#@6=et$N{TWz8!W`|6b#6jH1o*C5~d!`)#%}l|_fhq<zu7W1t<VH(WMshHK8g@XJ`dDvw3V~iA_=)86V>U8!&`|V&^nK?$KDomld1O^H;PS20Nn?`}P(+oBNHG|-6wF6e;7E-=6fx8LMCSlSJ*hMvHAy}NDqb>l#*NSyJu2^4Gr0^Q!I*}+*FL4xS1(Tpza(+fO`V`9sk!GYqJ&BQ13@hlYuR!4pgc5;#n%e2#Z~v$Y?V!r7U7Q`!<m$yBZGn+Oz#7k>Qk1{D91H-kXb1x;k_Zit{#8Tc(yc6o>G>0Q$zCd`w1e8Jqmq$^u}F>Q%gbwq9watxWXn?E-Yj`hcbtY0<jBtUY#A=@fTc#=}DEbv|uNI)u=sj4-o0UlWe;xpgpN|wi08Oox2%E&n^UR7rg@-X{W3suzHmC<g?O+X1J{o&-^T)F;MYDPYSX!)fr}4X=bXb0<URnVR&dd?r<ES4Dl)HH@e;?R0~f8+*98u__tt1^Py=zMG0!xG_*@WXxQRip^K~N0;1!5Z^1W9l0(xYF-*P=yzGXo)J=H$d6Na$ZADJ;H$hiP%lK;=1BZn>1Aj%W6WIU#UiyS2%B`}XVIL&F0A*u6yan%o9Bh>J1-bVG2p$*6?*(J@d*iPtzQAiG)bDan?uulWg%sW!{L<zN{PBWk1+U=^87AosjOF2T)N8e^PYP&6@MXl+qWbkSw-@q}_SVX0dzZ@6)XQFLn^b$3DX1lZ4m<7j9QX51n)jS}_NE(O?Y#rhYpRSddOdBJG1(yQ%A1LrrEJ<TwGhIN<C|4DCNPWmzwSTGf|EEt{*W@q)g9vb^m1$!6fW5XRHW#R+f(#XWD>fDGb263_#m551qr0G5%XSz|Dy-%@8quyAwOhV1j`nWo}M21x*rhzDVG4eDYLu<JVz=Q(%iJ`IcunFqcL##8a?a=ih+*D^S#iU*0u9BRzWdNuX}uCO3!S@=BCQVK}36h5ga*AxU3;HA5PT4S|14?9WwfgHtp&a9_av=@nb%J+@4CWbWVF=xLQn^UE9w=C!z{x$nvya@9{*_Z^Ch@eT;JH6(R=VUc}F_gp3W#oV=GHC_Y*0;>7a#VzP)z4jSNIo_FAvL@h8hNL_3dzv%B-+<LKTHYa$*5*$5r4d4T!edl|dsi!yiQCx;`w#&TGgVS{<!_AXS7YX^)vo}2#JlMAN32sS-Wxa4E?pxIS#P`gtN>niA{-ov}$_8%ru{Sq}cq``JOw>nA5s;b+w?%iEA$n^K;SB~8+N|q3#nBWH*%XYvzSR6e&EGAURNu940CHFpMK3MX41=p2KOa31Rm3wRle!n?sfAR;1sVqy;~d;o>i(jtg`dYFVO;t(tE{@;KQ^6;SyHSXE}9MvT{^0=e?us{XMqqDM9^+LuR*IcZ$&Rvw@>?JH)zc_@LFeEHu#Wywwq7Oop#==AXI!I<!h6Xc8PK`?nh^r6?+2FqVkuNSRb%EC#lhN<@Lx}Id7NJP}8Z4dXj)Qs@6>Jjg6n(f#QD&h<PyAk3g6nMEWR8VzDfYBoysu$--X?e^6h@dds-{2T;#S**)ZDhzeAxZ}$mkJ@le9=@$R9ML;`qN92W15OeA!g%%;D!3~!pbh+(c7y)z7GH^sb@k&^ud2v9nA-66w`>J?HGj%C;oazsi=B1fu{&H6alN!KMZ-<QXdIm2n;LEFdk9fFNHa<@(HGQK-x$i)S+=)<VLAH?H6f3#ipB1iJrep{#{K76qxWQALML=31zaz;A(q)q3Uw7<x3wq0vt?oa0kRn$v%8GKU5$G#ki7Q_UnR4pcz<%A)Q!Yy|ALU#pXPqA9tdt4}RK1Iq3B>AMXA_3{t*Ck?o=b=mOk4|6F#w<^3<v1Tcy#^>^*Yt;zx`v@;A7-^zEXVz<-9dVhkyl?;H%J)c8}~TFzXOO@GQ)Ot)8pd<T-fq)$QVi`paUh<)LlM-TtdcFwvY4pigrt7JhuL^I(-mT==ypkX1hJ8x)EU&yg0Z!cL&~b2IkxlaX@!^=wweBa0VRNzA?57F;z6B{aSO>LCC{M&8P(j7FY^*j%7)dZ2X{`*@XU+=Wh<-TxiUaO(4dnchZTGk5Fg3beFHL>Wk>6zPi7%LOxFf+h&vO3;`=OEBAe7(9rrGFy9?AKw@OVp8xLTL+V*fPgxxXEgJ3aw`^`L{(w#C5^8IzPH75yRrNvuehXbx|_D4(hM4<UOqGhTW^THd^+qaV`QAMH#CLA+(;@p%P?jUa3HIQi^sAR6gduE6RI$8aDuyjV5y)8#p<O%N5<tE7v2c_#P*)t)?uz-m@^@`9FxQoy$r-1+2TfX<=$)G=v*M`57@0Q0qnJFA@Yi5mzh^;fOe6e6!iGtFkYvHHw2Y7ErgP{P6!e42o~-^t4PG-a8rqR`Ws?n#)^3S7I#pAkksLk&kD0gO8Yy{o8$<@+S#K^dII2CJd=kalhJEr#od*6)3-d#Ml~bl2$<N!T8r+rNWugrzXXN=cu7%7s9B~-SbBjx4PaM?G@q;`cEpO0X8vvbCxcpk?ow`5u}b6HU$Nz6LGN#C-LdQ?0-n0yo}#`mvru4GC8)yQJmuvBysiD+(8seMI2^Gy0G+q71*|rxx`7d36lno)aNg%@r>W45wa}UawNRGLtd(Nqq7l>C>peLGfES6uHTo`gI~jQfgp@>Oc{D~?&Vx$cGo=9}f^9en;_G-<#kL#(g@Emv%Fc=rSQ#$)obKM7++*`F0&d|Ts<WUm@R3LQV$%{^Qp#(jUeBMeksnNE2YTqxUQJ?z6~^wrMQB0JMTd$$Sa0ybm$6|(5nk+%jF9^FKP<e5(Cpl$iwsOfecnjAlc+2%Ys2gbg7kC751U|o`MDHt`id6|kWk5;5L`2<f2ego-hE!{u6Oe@#TCs9oumzkP<YD<IuLzDb0IQoUju=kI`P)yd&=}^u+9?{0!uN)w;IEf{*iL1w1`MZx`>K_=oDWc=tGZsmoFxs4V)zzvDXG;KB|-s2d8;NADzS0ir|S4f9P?GT-2{Bvh&-<`*jFp<gcL9P!91^d%UaVY=w*c3}I^M2>eym%n4z-zLU<IbR53VX_X(n`+bnwXt2M*ksYxBly{S<hOxydh_(KI#>ZT1Cr30#e<=IUX>K;W;(?1>dkB4PJ}Qx)K3oxek4~bMWiYx4(oTo?1Dz?>LuOAqyGs4O3giYqsv=V@RvQi-lGy?zS=_0*S69aDUjY?@IgDe$rPz$2M_y#TaV@g_I^5>j!lb`U8Txa!ZWrDx|A%Ec119*At6FZ<7zgv+1yIlit%B`Ilnb!u(i4b7HwKLLiqc*uLGomkjzvFzZ>(?@lhsFS(>AZ)IeP*y!P9Wz`S;A=9EuBm*f%3I@W4VvdNB3B?f7nYd0ydQO$B&mRBA$q!;jNcgM>H`A>@Yz7two;*j~XTI#rQFg+@eIuJP;x_p@&E^iSD~FrVuGWe^J?8vD@eKH%@vFO)UZF`NHsFWMieje51_>_^|S;-|Ok%3&W?p?CpRB1DLuJJjUk8>+k6)T)UF0GZB~LE(1n1Qok1IBjJQW^FYBO2JsR`+zc+6maTOLS*u?I{6I#QRJmn^Ky8tLCLT-&u|n;hRg{LO64S`vfHVRZ-G8}$e99{ngI0_c7)z|j_6l2V^Q`kzqYF9xN&E&Mm~5B_9)joJ?(b{`efe@VbS{S!G|vtuJ9o~`P#3a;@%6O1p$5uvl{%&!GiQR8X-;qdL6tQJyCGHfG2CqQHOOCfbE8_7*X4=*+FM7Wr6%{VPqVrx93S`tICZ|#WtEXAE<iPBu`gR#Thcj+zsX1w0ev;a+E7F-_KwpAJDmQImvgfi~<;1&;0tAO-wal@}nqXoD8t}<^5RiHKA+D>-cx2YAjWmP;X@x$ROeP(A#3Ts43Lch<9*4u`Q@~ms*z@wnh>35kUGh`}D^TyH8YBGk=y|QSf%HjXJkaFC1f80wvl8ESLBvJEs+*u^qQdQ4-m|PDJ4_2lZw2^oh6!Z-a|%ex9hEe6Td8;{ozM{olf55sKHhc~y4=i{+H3HSqb@p8LY3lncBoW$Mdjm>PWpr@q9|=QSAnl2SmHWz3-$LEi&?5P`H(Ty#c?MpHmGNZE1!qX4C7Wz9MlpwM`s-^it~J&aMJ*nalX`OzoDYqA@EluWeV!pZaMH`*Nv>|@|{5)>gO0Ou2=KpPzI3)+!c%<EFnL3vJEzg++Rk=n&lsI|kv+j#{$)8+|}9+cO$B0{53$O_*;pG1l`u>po(j*hLDpI{&pDhM&*lPmz^wMP6<j%9>0NP2lD^T=LK?A`ip1M1~>p1Zvmr*R3X2OCzfM+m}S*p(}2D_PwC$(qzKsmE|mrW}8<?{fD(HK*nWg7mugmg&EI?wu2`*biuSdYG_kPRPD_MUebOh%vVpj~_3Ds}&es6$p(fC83$e;4;M%FJ5X=Ew~4w;sX;Q!uby0gA#`Sz_{>@2(l{L5MEZJQqx`9@od|FPGzhgN3hf&f42afbhkW!avR@=DJ1Dh<z<uw!7+B;pn=iYKS4oNtdUq(fwl>#YLmQzO@C%!y*w{_MIry7GOBP*mqNRQ1Og>;H+MPM@4-T43JHY05t*7vwdLa(!b41$JQKo^NevKJ%FQJcDc}(Gh-3bk2>MQI*9O(0-tnsRJ$o5SFgHjTare`o3NGJ*Z9>)&9t(#zLxcPZVw;~M6@f|j-ZSVpcl!unZ<skWgo`tV@iHf(wu#;!$gYFKaCCuO?`W)9_(P1P|Nn$k0KKnv?B9_sLaJ<GmKM)7fUKGxh0WmGeyFb$OjW*Q&n5>bJh@`!2lPU|Gqocw0F>J+BJ)I`$Ssj{lns9r@RTM3O`_444msL4l39vh#H9c#;aI7}A+!FTM;FDLNQw>%6>%%@H2cJhVp5tN&rtMhk9?xY*7*%RGP<~;q<@p!&8TCI$XnD&Gwk`M{gw(;vZ=lodKL~d!hdjcR7Sxk#)@2f_iY!e3h!S$ng}7kp1zV+K7e2e8wo+A>dZw)T0L1grmpu!j;o```%bUG#ghI>m*r3i=nbC}E)H`PMaM*jx3h|pCq6;1vc!B`NcZm!dJg{2lX9du==z~K#I+ra%Q*}sR!~Xq?wAHeNEV5riqWS$6sZ(5s0s4}wP6LNDkxTrmOM!@MYUYxc9t~@qExt{Qh5R3cL5J*>R{&%?{YMstL*RdZeRQIya5rAHGiSM|HXY3z)rYW^a*~@h5glYBo=G?8<2=8b;=sBn&1hNIQ#=$o{DNc`_`87<3L(MQ%RJGRggYzV8)f2_ZF|8`YcK<a35Fpgr%1A3Ok6Oy&OcBP?7Lu^03>5QP{MCV+u)!L)B<uO<97<RLzE1OA`OT{LjyBrCaI_Y^-@#uG21r|EmRJ$U%L7eQh&m4gL(BbirEM-=&_MfV!Jf#$!zY<(HIf19AG2WAnj!jBv}G32S?F;HVY<Y)Pul9GR=wW&!EGs?O`~>F7lX&vo>8D52U@J>Bpuvlbi8LdC%8%HZx*li3XDDbFn6eVA5LEhr(GYL+7V68*>4SnrK*=Am37<J2wB<o})#J}=9M3WuGR?f!{QP)#|HPs8FbPYvpQv{Uuu|BL=VvAOH<o$Jec{t`&k>90xfN$E2&ft<05+G~XXP#h!=hP1qPhPlL+3#(JVIo+|QbedLsv~7l=_}v0jR_hX^a6|}!MZ7M^3tB&dtu|dGY*QF~aCY}Ke<uX^r?)jxC(080%_$_144W^XkL(wK|MOz3+SM9yV<Y8>t>2+Ab@VIr@1adHQG+oao`|stdKW{{FF}<ZnsqG<<W6x{_g#b(YU8)DxFEZA_N<_FdQgES&WgLzfN}F=x#e2Ge+ijq*2*?k<$}!WbH5FNti7t2b6MJo$m$C#PyQa;0186l@HLdj|I=9w{4q4+DN$ujiX04mY8Sw@T0-3!MB&y+W%UAHx`NWQn)%1e8q>3NDv+zy8;Ji!ERzL~&xxn3_w)oE1fRrv@rEas^Lv6ul0iZ3VxulOf+RWyj-?o=C{;=N6>wdvFK6iZI62V_BV%ldJnRs`WB4sePTt81QmrOrZ{zBAe2j7c>e#iK+PD$Bqu2ZZOia-X!s7An##P%ZA=OArIH}G)p)FU{1TKN}n3z;GY(vP~Ai6~di6{!LCQh!p>VZoqBOAB0;Svxn?wZOTP4(7~!0J&1(@+qb*qc?Bz)Uw|K6FNq8Zc%VD#*?~&jV$3owe6;yYV||U|L{DJu=n2A8SJ0+@X%)7m7U^eLlaej?%UH0s}`hifFxzqB@y)0E$yq{`YYBQ;?`7q>+vEaw#;IGg8~nb6-7&z;#19+gkJ>du|tz(BN7n%4+}uF!kfg$veP7<pIA2XBk!!62#|F@H^$?{p&e3ik%?HQL}O<$jNRe2#<p@1<^b7`y@Xdu5s*iQb<hXk@j;V*55olL5ex{JWAq9V(#MSog8XlI(MHSe1CRXv*#o9VY$BR!AVsFadY7+eYLO%e7TMS<k7`m#rX83JrW}&G(w9>=YFw6?~LqbHr$H@=<B3W#%_;7GPI+BWR*4w?4UfDSl~~*U{k>yB(i!ejK`T;SRevu+Gx0~=?bCf`lNQ!^YuA_W|Y~f%mor5W`c%BnB)FN@Lf&vx6|>7)c=L-%dQ2X*#Q}S=?itg_>VVKL>yB%2VY^q2UusNd4=D$1vVblIT6_+U|E!!P?1N?6lUW%POS*Olut2o<}VKSwPd0?mLj*2Gb&M%6U^Y5gcSd3cb;JH0&k66@%wv$(#RD+a4n@xm`6A1Qm~{YSs7t?#0zjNw6n}3d_~|Y!_Os}Fd^0^O#R$mC=o&NNA`H_Ikb{(2NK~cWbgz%<-i_y2D0=+*d8kG8CD|sXsFIe3{;cE@MX{Njm9j<kqEg)y&_NTm^70+wetjpX)3*L7>c$vQ^;Yrih^^<7LFQ28)*4)4fW2<kW1Kc;B%~p5p#4|0TpTU20-b3z>i%rZ5@;wcG;s%YE!$d(r98lLuZn&_V}QG9l>1{2V$2A{#+%$>*-b&$lyFRG_0I4SfQ+pNd;*{+sw^einE{0rb-y*uYD*b*C||Ru;QgL5jPaNQ7?eAO8}h&FJ`AZenacc%!&4Wq+!OQZ%)r0)z=*_s8r=~@gWnoHe7!LV!u?YnJ#Q0$qJl1IN;jXa%4iW$_CqvpeI3B_jIP$Lf%E`d>4A970om&nSroSffWdOIz0f{7}C;hf&_-k_;{$Hll{}tHmU~0C9$OKHBD%_BwYlGS{NDkvx=RAC?g&50sv@D9wT=M|FawcGD3DrVO+~{AKU?x8nAMP5RW@~#BR@Iv?;r`5r2&P@b+T}L`>A;PPC_wZw+2HEALn`%!_t8P#=)>Ov+OKNS_{W5z4lPG!gHH0}Z9%cpD&a(b13jxXUANBZ&GHNv(z=_7bnFDQj6OpEqy0=QLwm*rW0S!Vk#`GhyaO>?k;0`r`Pn>=br?$RE?@Yv=1k#?oeoHMR`Gm>i*I<rXR!F#1PqeprZ(`JEFKGD5|}&8+HY(9-BaMjMF?j-2h&^XQP<v-48sYNKA^M^KueDZqc3fR3QBVY>ZtTKN)Vi$*A=D|F>k2~a^Fc*({Hv*tXixZ?&&1<@6r5^ywPjSvzvtr7gXSl-II_2Q-EPjoX?ED%TP`U4VYeD;kIgdHrv<4bo1X>}!|usQ~S$X&fMZbnd3OUh%8=o5=OtXk^e1f>*Ew+tq*r{4IC3mf@mrFLecnK)qRTEf8Jj$SL^%<X|~)@S<HV3|JzbLyF+_M~!35|b0c*4e|Za|UD4LPHtB$Eyaqnrp3iHUaY~&5fxambNem@4_l*^7mS%-9U)l4A^VnAikhG`<?*VPn{Epf@M!i8HF<iM+176+SJ&{pvt*=o64T&T7IXK0Slbvnud*sXO7_|#gbrq>9IEHl*>1UxA7p93LaK^s797j<DvzyB9^6;jPZ)Gd~&mZpCg(D@hKz%G3&QIa!g-=5u!vGQAzw{hsWi&Hgxe+KZd=5fi$or*|EAyPup*j37gCZswmjXsSF4Z9+);i72Od%<A^H4yah}MxZ}o^12-~S$zttX2~5=~kofY7iXKGJlrKeJfJN&k`1V2>a?WI<Ym5yPfC7XX6b+cz-lh%5ACakW<!(_WQ0rxSn_hrm>FX%GS<k$!q}9k?_EV%X#YaKRo$9+FZ>$2hojE<=PvNkQAwqrV-*gu<=bnFSx>A8GuByi5IlD=boU{mrA%#RaL=r?jN6(C_$Xnibp*=`(s5_NX%^%2lP!q~XHr|KsKLe`M0JaJU;g8*#S2Og&)e^GSCmquy5tE!@7|!vfs*Nr;#Fe!SaRhvqxt*{DO>*FW0%HY37$D%wEqBg~I-u!lBn3KyS+QjVuU)Agy50gNbl_D>-WmA#R0><#R2g}-su=N~A~kjvsqbX!Y?yX!{TF9ykY&~IW!osBwJ`1b8R^#c>Qo)^?oTWOZpgzwo+lExGMf5d6Ig%>qWCq{i0#$hJ~ZI<n0AY&(lkJq?e{mtdP7^M`T?|pMj<>zi9e&r(3+yYP_6)ra#P?`w%ry7A;ZGE2^UJI`07o;xJnRg<`DnMjKSNIL&ws;Cv9M37_?aO_R_<DT50J;^^$6_!u@Ho&1zS{U3GX1q-oX-!3hyp<c0eug;tTUX3x(elp2_e)~^v1uZ58tzn~4XvLOWH&gpy?m_&xhI!{7wI<+j+1z~B)3(UMnS6Lz_3@I>-CDV}+n{9sRABTQq`x$X*74D*#aEg@M?9eSiUgXQp9Rb`;$ds)03yP*qw|J<P2(Gob`4Xx()=c?;>Df@jZX|G_9-xF4;Rk00R<Lq5Q(I1OIX@E#0a_h6f&n`E((i=)CASo3siyQr4Q04JOXzVW>)2zATs8`J`rf3n(g4tHsu-G%n1o>tj>UC!tWYV%5I^-Qd2^2Q&lcX$zPO1D%9u%}i8o#;$b>^S=?7pW7+~7)!Wew<S;(l4UD3S=&z6f*A@oU^)N=+LH%35gbEuxW4bE_-bZG#X#6(RVc*Lc}v4D+eY#*t*w26EWAe;Ft&T3J45{}DCQ?-A3y*^9`1WF<}*M|dj)G$JdEXD7fCpx-gqA+Dh91M}4h3zPW1G0Eb5ySx0wD#qea~#s)RPP7|HTMZdF(&Pl3g?9SFA6@dsjVkUNL*dmp+TE3xo<#{)$rk#mfuYicFxGcGy(E9;&^XFEOTxl7@J_}83SWm>5i!sq>CVL&$%fO@LCN{S@CsN@jTbnVgDh$We1`3KbGjYhZZ(s@Do3_+r+oEl9jD!l%I(1xgcHTwB~jRwKp~I?#a6_la7?TedR$;`Il=r*X-0V1LDe}5oSuDR3Y?~%va-dcqVi(wQjjgRVrBvZw}9tQf%HMYg)s3SJ?3{JRk`6Qj1gWdHofO)9&%b<(vbZ37^3>P|Fg;QJUCS;5%b0w^Hl5<S~DTcmgXS&gn4HSG7r?xO*%Bj0f&UGDAQSvwjW;r(w};twK1;WmM|eQv<j?>zt;k2?F2KGvh8j6XIYjNdlBHu^CVhaLxpZV{@lKaZ^O_ZeX0Y`L%Uh5AdIe13YK@faNQjW{_`|m|=RFOb3fZqUSALxI=GtiJTCo1E9Cs<2n7p2=nZ~f-bZ)`OB$m-tV`|ZH=E`oi+oZ`sObT>KX;@&A?wX&?uCO;mG2A@Q)q-jIa7H?0izMT?k!%jDqYv?hT=?u~#wU39*LMxKC9pf$$<;<KC%C?+>ZiBl$e+%12E=6E9_Y(U7%c%gG7PliNypEl@A1&>28?GHq;r2hLrl^2#w0Oe(-tKEz8kg6tFFj&9MZ9upRN%`ABW5mFeL%vs<X@A2AJ;nzg-XQTUZ>AM8E^h5+adnz`lh)0V0hK1jvHP7#r4|kXu)U8G@C`UU#k27F^7v0sSe0e<o9l_wiJ16Ma*RZ;7l=k=u&zT#6kvP>48FVOaIHEe(EhMhwrhTEXC~u-i#S=B}1>PxM2|jYz#Qiw@JjnD(LKmtq*ps2INVQV0M*t~Rd+r?1kn*A+pi_-WB*udX>C5L72&u3()#zLnjY|MGOhziINP<b^5dO9jS0&Bdeo|)i-h3AbXNyvhZwyvF*JlBd3Vj!KB9lp4=?KPhEFxN*v2zDV3HAC*wlE-jeXbc~3ZX{QNhR~cTL~g7AX68_*y;~4mPgaaA+E}(J0`}#phEc|rsGW^kSZtNhH0xs&l8reNH0hgJ^cyy?1T|4I!d^wiwUGGn{tOl=Sx#KaBD8TDV7$k=r>!i5di@W0Gy4EAPHsMa!)bV`7hKH0rHd17BK_}XC3I6Czu?($xP`)pttQ9+^b^Qj`;h{+mGmYwQu#C_3(>4_#{QfX&o#m6`I!WyXy(kGN~68uwxfNW`}_4$k{*<%Y4)S_vd>ZNsmwRr_^;FcEx4AtPwpfq=Oh3<tZ40xaAkv49j}~gu!%NUm#h;rQ-=!J53r^i_-W3jm(vL1i97s5?m;O8<<YA;exUL`v!tbZ23Rcf^av66%2T5B_k&5d}Mz0pw0p^!!Y?mXetMsLuZ$AH_%<~MG04g+-_TJb~OU9cXEtsf_A7KwL&c`U{wDHsApMDA;uY+TIh30-{cT~@(>wwH_kHHaFDaVSmm^6V6EH3zeHlOpnP1uat0OG_gQ%g(Z=^28>8FJ5z!|;iy@iPX2&0z5Tat*#81I3909!o;$uySb=hVLuSCu?3iuNFk&+7U{gulNFnGxmyRf)dA*76D&?|i32{r!AU;u}j{Sccue>RLFS8|i3CE^~hIo2cqt9|NDvAj-Z@g=A#t2r3jQ|g?Ay}E95)Sde{;!$pNbhb9h41~Le=5@lJ8P-@zclqW%q(yE<j^#EwsGAXL&Zn$6X%F8u)-IgOl>U>Yt`_mBPPkPAE^&@HYZ4j{1b*0PQWhnLqB6^{Rtw+U!pEMO@hSrKe`&|C2@Z{Gc>Fs;lNJ$O8l4X2&*j!I%&R&Ay9J*cl(aY_)p*%}$Qy3}ERZahJA(r!FR{OMl9WD283X7uVX_#Gu5Wg{(56B}<2I1({?UAj#~yS7P?9_H=xEUGt|mI_wpJsC;#D&-7!eW1sK8i1YuDQd>}xFMEWao+Y$fl-Omvu8v}dZVH<_}mYhx7dZgRwvD6M+z7N1qO!Cp`;?+e+J%y&T$-h%-4v8dCjAgf{!&Rk)_HVncW3gv$RE1S&#RtA#|fW9n)xkHT%mSZd`g-U_CN5Au{&8l#B#mb>#xg64Kp`>^$yFf7sr)$O<+=<6Zz&g*GW;@wuTQ+>(ADOotKqir-`H$FL+2`2sXz!z%e#+@&&$KGV>`W0YtA1C0^v<4Y+P0pNr?Q2n&PZmnMw}%u1!XY(K@5#5#tk8errdGiHZItLR<ESRn~B0<H@`jS_UU$&&-;FnJSG@J_zOOQyML^hUGfe1pwl_-Y0$Q%*CY|aHsT&wQisxVxO*z5SwSUmZGBgngcUkNORRZ9Z1whVwj|U|^bGQo8ug-fz8us@4h7E)ew3!`J;HX`7=RLjBWGje;7@#o&8=)VFsoKlB6TRH`_e)P5)UCW7wmC+1p>fc&30?h9rGSP=#OLoM7Up0AW0Y(tQ3qTB>-{$ySlFh>=yDG4c-;+gA~8V2sl(oxNDUB&&c^mT`Z07Mm=qxCGB_!a%>Y$lB2t*Rd0stXu1|*#Hq|vwCV&^bY?9|W+leP?Fro+*wX>XIb)e_ui+C5Ba4S`2K-pi%WdWol6`b~@uQDGx`%#NMVcl==8wxfiUci)S|(Vq@G(d|N<@ZnT>&ev*73g*sZ5eDvFNPw<1gX?@Y-;{>=EyQkq9aUEMWm!1^`Um%LF3>Srbphape}({J#^iqWiC1z1)Hm(!VFyTXy14|LIP62^f63I4v{!-)yPf38AvJ&x@OpStJ+%uj&w91cbsnp%*VNmfSf91v!7w7RldK-)b7<#3gQs5(IdIm)-{e37SVHJq(DiHXu=6ALpZ$^VBC<!x>si$#+h4+)(;o0#`#ko-*QIj5}ItVGkC@F}+!)G#0oFZdvR0NY+K&MdU#>>;xJlyIN>WU5w~w2INjc4E9TlfY=dNsUA~wg*x&aNGmCo9{3z;GuGtJ3~>5D2ZH936Xs)I7`)ISb6B!#*(oicqzwP*vzK46f>w803+T#2-we|!mYFkVQZ;3skfzqS+fCrD2bVo112WywK|f?4vUJa)dvwT77h9TcNuG3Xkb}_nD%o&P0n5#@t!&A^a4xzS5I)ngw_?!$gpcV|kguQ85rgNKR;fZn4$%ixH3lT<6W!j}#I%QdL{3}><2i2!drD->i8t`)i0mux;(MZ-JhZSa7yS;QiOZ~|js~Py*E!|Gk|ovy|F>cL%?0&dWZu&@7_>OCt0{PzsIhHHsNZJdnEaMWeq0!ATlz!6hH8K8*tvg_pgRTsal4v%8K6WXhTC(o*;oo}e04P}^2U}ed$11;+l$*~0a!R>2BS@y*adI3XYeuijm<f+##3OrBbuknj@z@9D>qT1y_wJj#Eh>@7FX4GI^Q`+_KpLTHNaOC_su{XBTS{YcL}Q<2bSZ2X^=P+e6j^kuRpM`S7B>okHqq}YYoSUq-DS;STgc(T6-favwW-eMtM+hiNCr0N97?A?>EA$)IlbaQXwE54`o8hFx{mbkC14Kg@z7ghW$x6c`CdxXp{FRM&g`Z8!Ac9V4|)%&nWVQPGg8=j6wtZjd1&KOZI?lr$Gnmz_TyzK|3;=RP_iTEBi>qkJY4bzynPKg`qv;p8K4<)lNZbH!qt0dGlG&MYt7HqFb9*kgJHJxI@7MZoAFM0e%%+h<q7bO~?J>ZPigzjxRScr1-c1qZ6&F^MDqYbMc^@?23Wm_4EohX!6_Xxu{+2a#w`eGH)3Ya+yu1*K{^Kss|gL{ij!@=hPTiCq)hk5ut(M%8>$1MEN}@N)!h2EV3Opk&7chjBWv21v_+J0L>><*UUc*vFyu^<}aqy#4H4Q@}gQAiZ=o1ZkT<9y1PEXbJahh&VKlB*wsRx{SVH=D5nGlVZ%#bqebjrpdS1klD^_KHnk3tjUqL4qR&!z?V2%R@O>)c8icoO7>Oj^3grN{?O}pr6?7*vx428_bNL(lKwS~5*~irD#hLQ|Q9g*ZHWJ*zFbP4W=tcMF@doOkYHtAM`0knJW;<kJ+%{D*E^nK?-&5gIO!!&nra5IHDJfB^WE8VI14Hx$rO`KOwiR7C0r{c8Q0Y}OtG!UZ)>lA+Scqz>0+hDH`UD6G22tE!-wxQXdvi#rvMyqh$1p}*4zM~DCKAodQ@WYLexs6;e6)|LO&*s+D8Y(;OrL$o25z*Yw(s7$*E31ulT=G@4;`Bmi`Ota&jdx4Q6Z4m30}_Xqz5^f^AcJ9PtB4QMLNZu)rP{USzL*&nRpOxF=GP%Vw?sELKZvo%5+rCxO1wi6(i+PlD|$iH~AcS-|L6|Gv^kx$E(qL8}YMj?ggK@BYKRZO$sq4?*1-qnPBr}CfIA<yG?zw^PmlL`ux4pzCqB$AgN}^VOv-W<<v#tFL)p$qJ3SVMGzK?02P4yIyXo5E*@zkC<AxM70EDc)e!~wrZ~jQ$)ur!NF9Qn@6t$F_Ur~Z|4kAo!$3NvpwyuW1)PyH3T1`1b>;o&<$5hm-yK^rUFH3DsS!J5nG?6P3T?g7_!~!Y?_A0XRdVqjP>NPm-A!uI(}3jKpoB%X6ve(|m5Hp*DjEQ1r8AC#SZk%-zZgjk)n2rP-$wi}5vp}m_FT2YNUwm~)CvNtF6>f{X}%S@se*^jmMWFgR`*FX<7*PcfSSMQ%Nwpwcy|pArl??!zIN>5`X5(;1X=6OQBWreAwq%$O~S$xOGEf*Y`=()2we<vLQ3Mssmu=eDv@x6D<VKa85wT1P=kshECrMkF$uJou|+VA0K_$ncjqM{WUX}=j>(101nzb#<aYcOOE+8*K;yVs#9gFS5-?i$<W5|>D}^>QhDO;Hlt02RD$tvm{)Dkl-_UQWfeRvd$il~cT)J@JBt|oh8!czBB72yRlc$$vB3okZ(Zq5`NRC%bJ8#RzAZ$S7s2*BR8lc%<P)vKEIr{|bAYviJ%n?QOi~*FxLk^xaNVRIW;x3kf{Hh!klL8r^W;MZ38G=7GkhRJq%i6}uwQ8!<O~|$>nKYHTNe3>9un&gB8)*hVQDKR%N7#L2AcB(d-KX>L9MMdDz>ANHNrgWRI}K!9*&veU(?z3&fCof~{;YKq+u`VoT60oYT$3D+-y=<Yl1rHt;L$7y7-8Lq_Gm6lOfe>UVz=Q~Tqq8>c|^42>|>7nDmhEO%k9<;v?JeTPqY6xJ*wFgC;={xt+10Q55{cp#kxw?96zSc6$_KnvWj4j9)Fovmq}l%4bS9gCz@{l?B!{-N0jG4Uk$2jd*83Vx)8FUb%<p?c42$V7Q|^AQ|#MY(JK&jV*jXs+PjB=v7y-)IhRUotQa@p41cT_h_iU51-?=u+rzH7$8~Hwp(U}tu_{pa&uG}cZyJS7I3(i(MIr&u4H(2@n+LqkAdaa02*VhEQ-Xi{Bk<UIcM<vD`+Oph6ClAMo@s`t2ZmSC?hl+cs88B!+DOKgDEtNX=P=kfVS#q-%vc1#`R2W~r5VwAv=XKFB9kBU5=ci8DrQz-MCo!zP9-eO>jZNBk>4r?@rdKrt4TCQUFB)r;?cCN>qP-~Ga!-50=ceJQ-a&Vm`TqV7V9B#e$Z9Ak&cq-eBJE|G^^|HCI!S0a4eD4_KN*PXZgA&pFx3MsTm!}Vnhvn;eVqU*F{s9%PQXQU6$O)F>S%CR`*P^Nig5OydY`S4Ag@wbZCf_xKdCz`_3au1U1s@Xi>YHzc&$p=%tH<0VPLNm+HJbC>@Dz2~<g^7YgBXTPkpXLWIo}eIhnUa#Cr3!A)B&(B(vl1<0G#)0`{h>7iOlb#fhz1%Q1GtO?A!)ZD>Vf$?<PNJSz-eaRqCGN_QP&&5c8kif8q7MX*7eK)J4*<2;=(K4l8#&yC?_yfdHZHGfU0t4f)8HzxyCsWE+nZ3cJ@?2e5SY1my&HGagDPfjyf^jMc)c!6Ple8vastp8@0)rOU9Bc=sANxGfBi<9szx4B@3M<ZV`S&3l(<(bMTiT$TARn<kyO9ii$dtr~@O%tCloKvZ;69z0=Yr;iS*IJDg3_JGCP5?vaI9#WwxS-vM&Q&yBv^RA8u4h=D1X3Gn<uAb#H15g^rg7Ze9r+nx=sl63KSMGW1E8s(C17KP`a2qCN>II!NYbR6k-xtselV9APbu-FIA*E1->Y}N7s_VS4L_P$gK?{B10X5+S(5+vRne4Hv1Lb&_|zkA^g{e)o)Ggcwal$mqvmC`?RBSIf}g4Rusgx3a(lmPs2ZP7yng;!a>Q+)Bjd6DCvKOa>Lx+IGQB3g^VRN>2QoLfN36Xk;faa{)WCPc96N46Xa6r=Ll?q6@U+dbzu6+!8Q%=9eV>{x6>ej3%b4d=th%AYrRxj=MQNUU$|OB$?SUzCY2%PG@pYnA8|@4>AQq7=lSZFE4vu&zwAoPG5%edKDRtitb%oa%z1KANhJ`zG0>6IV+6+jh%-o@y6$q<HP{mxV2O}H&E^yXKn{T&6I~?cy;+r^ZDjZ|IpLg+tyd^iQM}qdnFT$!DSxTy^Z1JeSpiqQ`oZ@@o!cKSNUU9H>fvXUWzaGJ&MmfHk(BgYt9eau(KY|dlA#?eVL|^2=FZnVRIKBzS<9fkjLC2i1a^E^3DuFa08afx(+`W@8%+S$W&J0Rr6w1JhX&{#Y0(=$z2MTn_%7v&EeL&9Aq-?0s%9K3QhvheGuwi<7=OCefG?UxyY1`u^t1{ed?@~*kYA|6Pwt1HtEgTE<`Y;m0y6kC>otK}O_0dF?mY1%S{+sfsTWhW``rj`I2m`eFm^N7AL6rTc5WJt5L(_;8<YLPGDtd>=Y%D&>S<#2Mm9v73@<g&eihCw%dYu;qC~GrP~@kzt{_iTG=bKRrjbWt;$;ah<tJn`20ROv^_0_5i<F-K;bu#({#Yu(I^63Tk|r7ns0n+3`<*o&@_Bz20bugnRZPYv^8vLL|8rd<^HRlnAlx$_)ecVV0~SBsF=N+SpOT;SgxUaRhunZ?PC!JKORA}C>IhhEip8iy@_UWevZ>HF_laK;J&|b1%w#j=`|qF^FOwRGixrKremGsK3~?os&!s;q84Ui}y~S#9^$$gDhB#4&+iM`;Q=oGhGRSQdtS^}5Hc43-ag*2sF}XDMRz2k`rulM6FzCB?;5Ix6wy258av-(wpNj0fpL7&@UgZGCASl8METK`p7|&DvOd1U%WV|smgG+Gu7Ha&2Vq(lGO(f_DgK)KuoyA>DxuEh*E>Gt`<P#CWE$dj>$p&_NyM0WN{UKrGuUWK@69&EYW}Lg}!-gJ(U3<r3;GqsUYBcbG6p}5kh!#g1<y%_do5)#DhwMGIAp483lGRF)rl!p9^RM?;1887g9ZfllBq9zf+z(4N+cARt-o_c;ek0rK;HL)kAf&M#k+=xVd{m!s&14w9B`$Yae8uf#h~cMGpy3>WY^&ja6B-ET_P^36zsIUa|07YpTpg$1^X(M|q!$?hr41qvVks#(eeIzD>LslExJMO*QL@nkpfD|!9RPpO<fMcx{1RA(H1cDnE(*va!b}v20Qqxuh(r}Knr+Pc;%=Z;-Cr+=vhDgZyGX5NtMsuNKS*K#$_t<O-`={TB@s08{>~*TVjS?%0|}Wz1w<p@Ig8NvxQPu0Gh#E8U<Pi&Uvir#$%bMdeSaGriV7zeZziGYWy0w1F;oD!|JqUr`LP|Y+A|nObEkN&g0<~x@q%OpR}Kgqt+ei@Lun6miNmc>5K>hEZ%2=iwv^bA3&3_ERYLhmR_dj_VP{taQpwn)co{_@9<&<0#+b=1z7)%l!cK)rgNrEhuYa6rP!w*{7oNgabm}j)TlG;#ybgqK`iUGHhFW*vmYcD2JFkBPPBMiZth`V9V4MV*1+|}erX@Z+g+iu&KaL9NBD|kI$G4|Y1zqx$Ngu@@z*P>}yFFZ0Kc}O`u|a`e02UaHgNkq|zDW}jhji_iu5^5`D}64&OV|2OEf!Z{*-MFBmQRmA5iMLLwU5XxQnu3*=q$k!{%^O9Cw2JCz;Xrw(SW(?3)oq+ce*3e$jfu$lWi39cg+||o(S-(%u9`d>&44bxKVez_k`tGGzWZr$f}VSHQXSDa)cP4p1V+zSJR%LO{zzd30R3HAAoMl`Q4#TAT>V~aAPet;T9-S_(|GPiQTa8wo5wAOMIsMGGliujWgpEiy98jCreEASLhz+w5Y*_Q~{t*pNBz7jgRxeyoeJXuslhf$I<#fVqINEfjVJ-g&df1inH!5#{lcTzocO&{@L41*#=SExycH?b5xS?0FQE?f}19Ieu*g6-6q)wl#IEA1H{M~ka){f8;!?zs!@soL!1%^|9Ooe;Hcep0ts+>qD~5SA1;*=j2-=>d3L7rznRQh8_!umx;MCvhso0DXNG@w2FfyIV0jDT^<G2f8Fvm?FM&eV3E}4#i^G>8;b^P$RdlVMw8p&&_CjD(Rx=R(P4xShflCzs)M4ij&mc|0>mQIvB+kvUq*k1pU#M%>O(w8_C_Vup-EheT$71{%cow<cGR1SZWtT%<L2D2LJ#8OJEvDRAGDqHtGSkf}<*h6=pc+4KJh;$>O-+p-2!yGQQoIwUZJZDua%{ba+(!aaP~b~{ZbO2sBAh-#Z)4EU!nfhZt+U7++M?CQ{L<&_Y#7E$d5FbZNaDc(XoV)j&z`R-Vi>N+D-A%>qkk??UW43qU#=--$IG;yMZ(M-UWFsS!??Td31EG7ibGt~7VWlk{1y+}zxE$L1WyC-o|9tCqyc7^e*buahA`U(E*;>UDId}^OmR<Zex{$u8zPCDpNq>gQ~^vQ4W3^c&QdY6FQ$-&2MKk7p<g@X;s_pKh)yxK_30uVU#e0&D|27iVEm13{o+B&^6iGt#?On_X8N)#nl$CBaS)jek{O5>!G?V_%Pd8MK-_<2j4KjzzU>O)x6#zt>n_!K46Sz}bjYxqea0t5qkgkelo1)3-$1}BHf6dP@TesVC_;kkJ|=58Rmu>4PPIN~%>wu4r>0yRH5u4$-Phs8SHz=?f>=EZAVOKh<%qV#9|rmtEVt^AcX|0857r}=L@g2Cme-e6&myKX+~sa3K<25NzZNJC8{$;O*YVzhQGmW-b|Q%><ra!T0Mh<*lY&tPvUDO>T`Pq%svyPLeJuL`v%J@3p&@<bBZx!+@YV1c1zYN?-2J~UJ%%^?ujYhA=#XeHTh?uuc-FQRUupjOv|QeO&;~0K{R4S*kRp^8vfMxgdeD{}_~5ayp^*G)=MGcuA<t1dHXb4CD-?C!IAzZEaaJq1%BdGO0aB4qXL-H?bK0FvRk^{aSi1SXe0ouc!g%C=Jpd4Q2J%7-mSu!2ZR&!BXB&g(VtNzXl?($~oNo5u&Ac7%)^&PZog6Z>M1CY3l^8TLGm*+lFcHzvqhcNNTUobAW-z-1q#WNOsp<yvx)4nPFoqP<OgiV91lBGG0e(Z67p!C(*tXLz)xu&^m!+`_+88^}ZcAOY@KkS^jQkZvdPt5@l)O=UuMEJ4qpez(-^DOcA^3y6<gw7Ke^(}y+$Mnuz}X)HxveAlQYu9ALHVyyILNpi*l1ON>sfGoX7Qlz0-~DNdibWt*e0aU@y04wS_248PwCUp?oP*|a#>zyk;ikSv*~1lfuq&4tP8Q$5E_4kNBi;0B0TywtAALUNzW?(y7fG9C=tGAnQP+p-%Q3U?vxiBLwq#x3DvL?wlHFTHVJ2iP)_4>Ui89UM!`;Tbm<||+NQ_$Ex!f^M4hvjMy*}_H)1+8+>lc@ySoB7i<TYQ#Ee_3wV_6`YTaN6;(DQ944!Irw`hQABLGVK9wJBRiFid}zasI&_>aCkW)g@f(g{&y6ylvl6u!vv<+H!|;>bR0XYWI7*h}>|JK!cW+)crLL&<Z{`%O-6MrxMwjZz-(_weQOgCv2t*#UBck~Qn`(yH?>asmn&1G}LsRzUO|1X}m(EJpB7hSUM@im&m+YQB~bvQt#K-ov*oFbk!YUs^yL@lP#SbR`%K8)FTfM)4WWg5>7F@sU!>BxOpnduQ9r<$mI@_|7oU!~(qntO7niyh*cFO!M_a#*RGZVjt6TGJGoA*^YLA_M;SwW&zKKQ0U{~R$xH|oge+-siuVriZ;-zn$w)voKzK?JZ4or_*^8gSdNd1IXjo?a=BdQ#MnqsE@&XY#f9Wk(LgCn{PeUu_TKPp$*8|>=!j(YGe^?{>rDENFGwY6Rk3)?X@RQ9;J`jA6()dCT>wpxNdxhCr~$OcQ=wu`0O7$-DitIYd^W~fb>Z0Ek2&|EkrV<oDNN>c;Fy!ffgLC#k4cfd245oG2K*g_^GVBQfNdECLQE*&JM#X161IJF73kP5;2|);0~GMxnUj+RU`#*;{%|P?Q~S4oWq=0STLvC@0UY3?sl0axMvy_qwE{Tc+K6c)qQOs?;sGwe>=U&WrZD+Lb}mtNAOa8+xgv1C)Ltr((>Kus9dSqwG(f`LiU2~~1%Uu23@}V44lG4U)ZBF!TF0q=w*aWv(6JD&E1tPZW%4M$TLG-JisVfw5+|upqJ)SpMyOz-;ZGnSCXUi3*}qZCq+FLUgM=k88#({yV0@C_F}LJ**Pg_ne@_P!B!J#Yf6uaGe_A_+uKO{!)*5sckjBN1;5R8D_j>#2@!P*SU%1GK5;DVg?som6Z2aC?z9wBZgfMeJd3NvrdG~XzBfrORw%E==*W~mFKRW-Lu%(mlIP!act@V89uH9?0<8<z|=3Hwqb~gxFa_i`lpI>}uZn4|amUiv$z4XZ4p0|tc95%Om%={i=aQ_(PH*XkW{I)O3`2IP=2sv&n@+~lOMA!}4<$r7+rF+@#;!7DF_p|dy>0acPaw$uD{o;dBBgs}V5iLU%0E58>G-ILJ4E&`=W&0%iRY78t4*aman3lFnonDoW)-j(SSVo#un<nG=)VHQ7g2UlxRZRy8lP-RkCbqaY8mq;~Fs0oH-Ak_DWB*BsY_by%B1jg3g9!>EG{_=GuQBA2YYbiEch2K$2^+=;KFE>3LD}Eliw-s!AAYxt(4RMiu>UzmMEH*`;fs(vy6k`Pxs2?wH3;4Px99KK+l%dGbI9)hwQTMsbRMO<i|{2s=Nu(;P(p9+IhO6-gYB&!M(H{>Y@o|@*=&BO1<g*FgnO0E2?XjWmT{(rg$k@QGq4UO@yys*ii3!qs6afBBq(V}DKQD5`5`euC}WYthChe~;oiZGQv%P9raLqmpp5dtEFc@vVS^V0359sMY80-_H-Aqn*R%@PXm$i!JLHcq*V}8Cu02Q0+roYg^QctTSI|;eRZV|JDxHwI(ZK9(oJ2UtCL}Bb3MT9X53&m0+&A~v&CU9Lb9W%YV}b+|qur$_idxEJVv<jm!ZyjK>g-OPA+_Lq%x;WHJ0h@ff%!p6Be_$WbM9WycJ3Ia6)4lCB=p^y8H$VUAGq6s930Es9+4)f^NkNQI{$0((OqaZttJviDB?bi?Kh3@rFwHMVnZv}7*LdRd97MlHD&Zq?mVZ5AF{Em%`=<pjcD~YeBE*hy0<lBm@UG@ca~@hS)vfc5Q#*(61$%Yb(hHI<`CFO>2v4Sr{#O%H8)XBNI<PLy$Up7P&cuy6lMdlu&|IYG(fjb5&hb@);My5k!9wGV7p3DA3%VFBy&%ZvPr%|dHEX5Dv}9>At=%*-kNK74oY4I*-2dH-DEpUOc&iSE^KI$H)$C~W?yN)ZSvZ++RkNyQizCRJ3x_@u8vj{j%1AItTu=`HdNJAkLfWZB1}w-EL3>R(Oz6s=!Jh)rD@L5hsQ;QT2xqMNL*Z04dw*wL-NRc^x~xhi314-6jW8JGIk`rbf`f5wj)izQ4>g!I;#|h?PBaoI|6+?XqXquqH_vX{Kq^Z`d21?CQ0414A(uw&a)A%ls7g=W+w<^B-(hldNEpQXR~Tq&St*7bQ4s~kG4tQS=%6HS)xt`Yg@0z=1vAzw-(eZ={C<BN<t^YN~;>$*Y1OaMR(mjR)LfPP1-;dn6<H0`qs?s`^d2+w$ewh1ZTs_J`<C0jN0XxuSr<OVS#u65i!>@aYP$4bD3n8UZDBlGA<K|D5e7j8hwm5<H8TErCRNlG48RykZ<T?ayLD7^SBxf^%F0<T}WhJpol?UJ3K)ABdY6bX?T|AM?wlsY_Wx2m8Bme(jnXwY+*?jP^<+TC`1?@g)Xx}Q6A9hwhIjk^;NYP(ohAc5?vm-I<N~ajRrF(CIg3el6-B{wdiwUTo{?D>#oUJlBCaB{9442+)oYAU#e);`;vV<Zyqgg+59^8{8)TOF2ikoYYsAH#BYk6>u~K)DZg}6>}NNdkI$SNHj_hDWPKpjg|Q#Vr6GgyaoFN}4;ZT*R5oRk%KBnTKs@?;aRFh(kP$&a@mK|E0-}{8_;XLu_tBZvFMZ95mGcYB=B@{pNem~nHTlmuE|u@sp0RT-D(c(%afLJJz6=+-Z+#b~cg??D5YJ*Tw@x|^2ZMQTZ`kqQ^el!0<J|IuiTZ0lasD_b#xog*E_QqAZR2apjUL}g*voGA_O+1=ZC6&gt@8UBli+GJvNg^v^tD`}*gmy}q!06F^Bj&t^#9T<{Wc+5t4o=IQD48X;95g;oG|nUv37jnLNPEfFs7_({fX<E{Cqyl5Nkekb0#`8x*z?ixl~$h1$hs{l*2nYCTDuS4>1c;r5v0I1LI|ybIE*W^2;S^bThOQ$KDu5+<AxxA<-=IUl_?p`KmdeQl+Eft&=4R6(JXZISPe1((!r{yUX2bnV06GRchCU9zqVG(5fzP$CAnL-|1kj4zgi!M6Zp93~!hN!~!r?!ZasI`zpYLo0D3gs};pM{jz;=Z<-c^$IJ4uo1W=eDn=Q)Q~(mdKm@}$CIj7?hn=o352k+=vlNAy9Sm$I14b<nmhsyQ5Iz}?OJl4qZ6Ugs%N3F&p4!TdFh;rGqTBf9#3q%Xu}eAC$v`dj(I4gz$dslFrVFqO^O~2P7kE54bF>=O1tX7GH&7X|my)`zV0aRfCJ@M~ZYl`BYz|7isn~VX8z77=<kh=f8e^4B_F~l~2fZS$rD~eHYJqCNk_3o3!Kh8fYZowB7Q;Y1HyN*^ZCaO$qr$KRrixToLqr#ebq8V{4RbU#sON$j*|c;h*kC<-(ojnjDzr&5xgNA+sxaY!Q;?Bh6KLh5C-I>SH#wE&8YU*Fuymrl=Kk>9qZA4wkmwvN{fK!uoC@Q3CP?S9G1AI1r=(F;n+=6A9Yhoy8_qR3pNfz8c4Tzb!P?C0TG2EWqu2@x!m<f0!>|iyW6li-uxX_cVs0aK#_Vf1F&_^s(ySnr2^2+fu#)9+2~4H(a;PMv{?_L1-2_a887aHPxwxv<5fA!DE_Uy^28cqZk&&eyNM8>mko4)hYWX2#dx~$ld{5=^y!>zF79T@>Eg`}zbig8^42?n0I`-I?L;ho9)r-UodGM=jFH3hr+*p5f?;F;#_b(6^tq20Ls@bs`AED?v;t&Z7&(OAGDvSn3V}>xR*H$K>R|(?A_Gh&w$KprHG07{9c0<3@Qt6O#WD%MMrTkp`!DCy4WOm<<&|Cb6ubX6@CWl(uM<9MslDutkUOL8M*RHB_m_2p7VFLgvHjF$rv@9e4{G_!%XNJ0)G#pt2X=ePO5iO_sysF%qHpaN4_qO(%b8vQ8u3e}Ed1|E*00000gFpZn93&eF#L;Ll7G`lIC?6!^2a}17L<+-&s5C@X5Y0G-0cj9%00;&!&?Ep$oKv}@K6F$pjUX%9R;ib(bfg0;L{wb_wb-f-W<ant_keID6J$pm)dd0<HG)rpxf;`fNHl)}c}BPlHuv~-$;sViID(<>nb}B*F0Kv)bGK3WyK(0<o@GKH(D%LoEk=Zy@t00P%Q+KpYsUb!wkFf*3EITdD5pYd=ktVqYu5si9S`$Ui84_|<aUdq>Va6nXUh%)4>U8x3uTS}epPK#I^J_>Wj7mN*=$gJ*D*}#{RIRpu}itiR6qA12zfITqsCLR>c&qWj@@>*ElTHbFhaP``gvSAQ~S??xHEdVEu`serUJx{(hVvAXOveog$)dct<`R$0Dkpfc_1yMbJrV&AgX^LhrkkGal2Hs2#1W&HVXB$LBI(@r29xm#E%L_8>M^lFnj1hI9Wc?T_cw820$u6EV6(=%D-61<nG6=-uu$oTa{bwpUVJ&Nw|l<tGa^dc8SD0$Y$L;Tn(r4Ylyf61)I~o-t4M`Gmi|r?@5W5#(yhP7oDKUG5`)7T1&L*og0~~KyJO^G>_{CHaqavm9Y!>Agr@wxNrTq1ua|Wi*27ohk)l<pkxW-a-le9-g6Kq6}q&B{MLbXN&{O(z6?Si)FgaB?`fW}W~cPB+&^SO*JEtSG})r(?evu$8BwKQ%!LTH)0$6dOs{lDS8kwkcuNttOFAqwEHt0N3qQNGP84`J%->3hbh|2$+aJt(l35>}z`+&348#KVq}4T!qG!W3>>HgmuvpacFU+WS+C+BcI-<u_tCgLy^XlP-ZHx*1@4aH0^Oq*vw!Vk(&3zZ_G}m$jbSme{<DKx6(DU_TDUKqjjspJryTiagpWiSjgq_zp;6G1NR6-EXQgz0Q97I@~6$%lgsXXuoa8fX(TK>CA**pO?{Vw!46B})vyns<w3bdP;a(PJY9jq2kSr?&mx*&fwV)><#A%vrom)aDi%g^vYS;Yg4yy$*@b79xG7sG4$0mf^;363)~!9T7bGsODnR!#KIHP8v)2u@O$b^BM>qzKjWF=mh+gg1+u+?`aof;LCqUjqyJC<;i@0tW_ekmw47=Ko~0Ra%enH1PKqUAy@bAX?;ExngGsH4mY)gJ(+sDpH!brd<$srS9uziz29+#FG|gWmS`z-9&Orp2w)OGOVHTOC*GCuqrb5Dv{R=UhuJ=g6BIj!DM;V1W&9xkg2`-s;XnHfpvHCzlLj%fs`zQVa=$b>!oArW1-F!pz)X%b~r**W5ws6th<1Rb`KdC)@04=0*PIT59o042k%UYwCtNIMEn_Q1AHg`j8HjQYV4FcA=9!C(c=|5u_8f=K#VOjwdCOZ3-hK7sdv9MxMqSadq~kVwCft}3hs&B9NELu22`b0S|6=mL4EH++j2E>V+rmEXpc=nIRVkAaA5HY{UKiYTl{bPx!7sR5&ndD)U}!G(e~$ulJu0Ft4I_m;RCk9yz9&;fXiczweXw0%htSu2P|M3x$qBk{e*=;FKSCJeT$T?1Y1PY31COCk810Atjnizgz~zTo#o9fwf5y;AX;dY!jXWg{wjJ@h+cmjPE7g0-46qmbgs(d8EyiQ!*4@TZ7dZm(=Ao~`!KQ)-q>^PT<!U#NdbQ=yna1*^{Z|J4sP(ANZgcl)(UM)Gm^gocCfAs=Mgu`t=`@OGsAvO17Iayr$TJ(eYuZW)Ie$>tmnu%;b3n!`tp2%jddzXT5NIgTig2Ig8FKVUT!VU5{dA#I7_6XptO#}X)WH57R=WZ7ReQ096|H2)kC!!;;jQ=!R%4}U7HxfQ)5&)cZZLvZpy>N_64l;`x<7XlSF~W!o9R1glQ91;zVU=!>ScGliYdG*!Jb~@XPX(il%<OHG`xSkyI;%vO@%FR*Q!XUJx;rU`sbZA)V*cjF%B!2_|ae^73MmC<g#{SsYx=UJT~?-~!|+30}h)c%r8}zMJ}4=f~kCJzS~v6YIDbDq2h>y0H0ub=4)%dqqnkfoQ;jNR)bVE^FG+Gb<Epu2763@y+lnzDy6w8zmHI6usd2J97!SyaBq+#n&YIjB%Swrm}J@O6KC`o7r9O_mFa)1bLgaC6jJvN<h@(&SV??(#52Ya~&hp8ul5;a?}B}sBxL?s^x{}A_9hi4Px<Xvn^(84*Ue~SL)8s<+))b+sjQT$~qJ)=t?`<K&Q}bpbI$SLYT?Ur3SX0%g~|yKc+wz1V;S1JGZz|?pyQO@g0<*{Kg9DUxx>%tI8{iS7cY7bc86H8Z%K&_U`FC93^7hMXUR?(F~>m7pOY3WA#c&SBS{s^-)<WpyK^;fwT7CA&WYiV8vxtIYwv`jnQK8K|Ciw_4sK#be4JtFs~eE_7!S$0`qi~v>xH-A&Qv(s%(>s7lbF-;{V;3u_RlauUPhoWUI7k+d{>78eS+5Sg11dRz792^y#1&L417L>CIDvrryi`Wzb(7!jzW*68F4^OfqKT%*RYPO+4kuI3?SBbhI<z(&+w$k#)@plNowl0mp-ek?Q%sL{q-`t@evbUXCGQrm<#Tsgzf5DMC+6eQfy*KYsw7GeH^YX`7p8jytC!t_72@4kCl(Y|}xYGqE`-m+U|Pm3uKpRTX&PN?cORhB0vxm{-Z5mh%r8P}(ViNjpWgIN&v+_F2qiGgPT-kJZ*914uyH8`HR0Obf~0*+HwvZPHVz6Qj@LK7eC0lAIA3rNJf^f%z=kjcF8dJR-QMA9=+_PuU81nxPSMb46;~_zEcpIzF~+n#*kYe!dXHyM-)r-35!Vgl$k(-UFL`K<OWm?*4~2GL^=0c&5o;nwQKtnZP9oL~+OfmkovI{F66?H`tR_h#VxgA;C_Qh~Q8w&GNU>$8$}_r-?krKX)+cBKhac=fypOg{M>qM4YxdO`wepf{V<`lX~$})bjrmmv`ADc?H6hzj8wF18>$%DJjnv?$Uu!8@R0n^l|el=rbp<v@2|gC*bGw63_|S_Yp~AK0?{@cSa+$DNQx>bhcO<ZO~e_hH|2#!v9jo{yYh1D5%fyA@-s3*mOKK**CJ9x!&#|-Cy2joBA@(Nk70Q{aUQ=L*6Jo__$gVmO-a&eIIQSjlR$V*7w;J`}@)n`#$#LawHOi>kY_mcb8QNbm?qXK^y1#0f}EDP#KqmpY)u;&594`XQg7&#KyS>U6QmliX0WfA34~&La{1`EyRMQbuk0Yt*pvnbWvw=O=NFc81>9qe%BZAfHzHR8t_04BbSJZ{!*0LQizpy--=vhMe&xmalu!=osDrgHLZgeVPp$(FiX9^3iiwx2fLe>;CtT|u{*vswgOuU#Q{G8Z$Sg{^F70xi;~Y%k)7@0o+<>5xFv~VD2u~tW5rl6%8d8lg9yFXD^y(oQWi@vUnu!3`|lZ<>nawI*8<*abSviD69c#ddjtm2O4j>(&@i9vQ@sdzI9OYgmn`(&b9OV>_qubEm3Ud?X}~oMyjfJJ@A6t`^?)%p?0Q%PCjMt~>!GS9hrF`2F8CmMbU69&wxJt_DIl^t77&bpo0%;qc{kLJN~|Cc&Ij`|+*m=emoXR^NJ^R0EO7&Rx<M6^-p|z3FEd6c^v1Y|4Lx=^(l~yXx#6CEwpsJ7!Uwy${N3gZb(gaCfa7a8!(%Wn$huiO0$PVCO#N*6i~{*t*~eTqUV|BI4v&%j+sgwsD2Bz9dWk-OOyW<%XlY)Z=p?@(Ep;Rw1!uqaXe-#<A!st8kfmBxgZLRb{`1ED@a`HWu%^}uBfhp(2oojBmLQ+ogxp81@>hJ-Hs^L|&p5>fj)etDP9eh<PjAtIr3vy*ZXz5^4l;|!Mj+VbLL^z`ygWXtt{)!xWNF$gkL2jx$t>ySUKz&US2OOa{LGPR)`Hz!TJqNho<>i>roy`Ld`Lr}r_3vw2zxjyiWd?bxKF!Nju&CfIx5@R6Vi_|Pu@I=w|q?H#>emWM;*;1YohZ1FYhS8K{qAN%Xt!lTDIt*0yaoLEA@YwIx6U)f*rnLR3m0plpA+R`Go5ewzPsLNM5<X49OBT|F#ivYSQa$I2uVaOez_nWPkIS@N%g(8j>>{Clh4sa{Hj}48^Q~t7})Rd>HTia?UPY_KL#Bu6YM8bp^~VFo9@&;wy`gHn?xCUCtHSQ6jOrQ56%rX+w7yig+j$a~*^7tG}am>p3?YA<}G(?8*=c3w=!gl7g9(QR12)3$W<=`IYo7&>Acr@NslRGtcDqp<x$r@76T@XovvdWWUW8_`27m_NgVj;Bh%50=S&|sa@e@d$?Fe7PyN<!RG9oih|gM9Xw1cPP%#9RdrfXFa^|W)M1P?j-?O=Sb^j?v=ewU{V-~^E2B-8;X9H1Jq;fs6ilJY>JU%XZFT5SfrEO9-gM6+XDe$H&hc=UT2U10|J_71o(J!EAPkLjY)jvE=A!e}mCZ~>*vKc-N$dVe3IiGijXY;o#sA)V<7WVr-WfywBO8Or<$nR}VCbO=KB9l{v`EulK0y~9QBrgSb5f7;l6|>u`mLB%CTxwpJcTXNkFG#KC^~k(;}bZ(>-;D@&x5)Nn^hRip0W&(d4-_4+wT;Ye+m8n__!#HJd$8Vum%Bp8r1sy1Sou@!UVMbnXe(iN!L8DBe8zk0}m@T-?fFI=jnS$ia}}^a>xg);319jH7gr&ivxuQJ8I2{*3U47?lo9JY0=8!g04?Voaz$?Hcmaj^eB&jM>3(XRAcZzWCLH2$y#!qAq2g~uAXd{y-lm-o;-nBLP@lu>#IwbX*vP(@*US7gYA*qrP4bJ3V#3t%2&>oKsrW9uE8;oR|5lj9BNv~r$642u2{dE13)#$*(ecM)f`!G&Pn<ZFSl!euAq{PfSdhy8Wn{5p5Z>5@Fnkh>qPfst1;G1*)%n!2t*IU^h=JB9G`}1+rDK5a6MX@U`;7+#KX+>T6{dENi1k+p@dZW8+_(<n#ce5_{8e-j2vm@&w=#|_7J$lfY5tN$NLC#+1~}FMI=ceiq8VWk%|8gykRo8mcbz4J|MMU`~yND$JDOStbz-738(hXzcT&9slo+qR8t06Qg=!yT!la^T+M;A%XDC?s|!cl_Jku1zo{&_%o1v*Bg=0;YMIN~8YAGTpXV>H_iP;t)%DX+s7u8J(RG-s%RGd?PU!phpX#Y3ciDzz=yUEZ{GR@JC|rUSf<xb5=*c9|j6?y4X(Hyhb;pRi^3dJ%3<DQ;YkR4Dbjs3Y97c}h${8nyd1#uc7%d`LjG@W7-7<(+6OumxB2cI&ToWcrg!hIV-&H(!!zf`orB>A*qlvU?iDQKU#?0G%Nv$mCsmyaIqmu(QTW?NI3>V?e&dH!7|C?G-bm+`hqo5kccOm|xEA28tHZQ#qR1s$ffuT;N=OH$SFAnk=OjtHqiur|hO?!K`BF+Z4hbWrPQK*<5a@I5ms_f7|<ZGQ4Hp+7nE)c1tJnb?lBL>)NAz$jV!_BQI%XTOsM@;8R8)-&&E7UX>*FSBbS6pEp<{6g1NdFFT7fI`Z)c#GCu`WImk9~v=dynSt5&$vK0cB9cnu7(iB5zsk5^_XZvLWcY={U9vl8nDCTlz-_gY%A<4alR5*_o*Sk`4N?#~>=)bqBEyJyyOE5x@E$cpZH6+dueNf{&J%=;15WC$y}ozd5Ju>+oyek%dsTP0otnIr*{VoO$_ztFcq=yKWpcw~DeV9$>RGEMjNVhBjDc&f`7JCa-pI?Qv@-<Y<fvgs0_(6~7lgA|q}^hWFuzqN)G1Ze9-h*Fh76@6${|P`&5z%g&)n&_yG)*<v6ZH-%mSgmnm}{}|B9s&EChdCOTG@=`%WRO~xN{NVz>M@!1~KE{L%BL-#49ItN$0E89?CSM=<1)Md>{<LTG_Lg``!Y;m0#}&XwUl|RET?+qpv?)@VvG#4aNBEuxvs+ZFMy^7|2P^}I@rknkFY7_V+R03X>Y2yr1trQkA2%t}mGnr!)|%h|DRn_gXc;SAVi@2?DSm5w%-jkg1DXQE=n|Ye3AlWYeW$vLCr4)wL2QM=S02-<_!wIm@@iu4hCW49?E&MC!*2S+`|%Q(jzVLyW-oKk<Hg#;PU@5Zm-<WVc!j_riv4EfR{L(-bi(0}(|pmexRo1&<~$f6c6g30bel`jt`x_~mNCnKpn+v)|6y-@e4DuS2)S$3)LV+x$%)G&S+1ANOo=9$X_h$Ny%Sjw(99{N!ro?^Klccmg7*F7Ou<e0V<+CLghHx>#(1oXta9RNu|;Kx;7PtGH}B{r5yRs*@lO*Q%1{Q~joGu%QFF~$4*#!e6m|1Ia}mKmhFD(Cu~Wl=ad3YZD&27+$Nu5Ow7zGE+Y8>mn^*z?rwy)>6lI%o2~IEe?M{~v<%HZ*TnDB)8b8^Lov)Gs&G^@!_f@_*%hw={_^BWH1?cr#YuvP8QC0?w(j2c}lS;{mjxk@)MNigN7YE4^Pe_ju#%%AsZCmi~*X%7`c@TxgUPUyyaa?7fDZH*ss&XGbO%3H%Q{_yQ57=s#c}U=O)Z_NHH^<e~0n0d&l49ytb!bg^d?NS77QlB;Y<LB}64z~&bFPkF%8&=()}3M!3DEzyflO{SoJdE_oRS>1dIJDd;7~1ubKH4HWZ^5NgCHilLW@JB9!l`JE|_NpQcUo|=J68TR<6Cx!I*`VT;7NPMQ|cjY`{WBf%1Rd9(mOI<dCA3!Fe=&6yl^Y%3<2|3#qe9UnClo3TU-^jn6c|h^1DZXi7aac!t!_GYKmi=GFbrU@gS*>Z33QK+ItcVKy02gx<q5BS?t>3v%J0st)C?RM@1Egd$R?blo^ALUlV~mqM`suGn46!z-#F2@01Ag>>>5{8~7oXZY&_i{Cl}_^mwAFDv@M9wM_S>N$7a&jtjg#Iz4kU?S1(*9eC$1jx!GO@@Fv+=uCAg*5cEqt8}hXS%YLQS03=URc;ma|M<gF$indLF^W;7MooIdFm?-Bd@d}clFYrX?8)nTDfPG;Mp6JsH^1NuArRc;;He<^s6d$U8S6^Yq6D0c|tuENPkfI!s4S)Av7KOIJd+W>f^)SJQ+JLiIu;v0=zB(=Tax&>;pi#iXTHPIw=z4^M@#<%6SMnK`7%zE>kAZ%55b6;ZiXn?S1~?<nkUphhC~qphwGqTFEkAG*3Xsy(U}lh{;(GPEBD(U4<FK4A!x(8cE4n;YMon6iX~}fMF2Kp45A9GvGu<N#KD*x!8?%pG@|YBfT03!s0R!zg}J<S_W+_z@gZc`EAXCEdg>MN0w+roP~&#qV@0NuZdY!0Ts)3EVVcy<fx;!n|UZ<bLPe;N&}`<Vkgy>0Ayl`cD(>c1aF<74=9%ZgBEhi#99-Pb4B5SMQX|GF6NDE-YsM*)77XhCSPP6DzzF^#qTGX4zaAVPMtqNPu>eVbunm80#ugcTes=MHH=K6#JLOttPsc(KQ$?<M$tT_ir#Hs_uHq5fI0<@uB)ejjOgE$;mG>e)(qPyY6X9d;53(#ULPe^B2n*Ka8nD)mW+?{E+H6)rQDZ$(@_(qaeaUShObxA)L_%63@pGWu!1(h_V9X}qm`vC1ePFgD_o`K4ewJ!e|+sDlisUHqbaSQB82m@K9wG?767YAsVl?TJMklVY<k>RzOk^gkm0fa=w*|67yv!d_?vtzwkHL*VMSm~$NjUH`7d%_^yAj+z3+}ZzU%9DS3Z@@2sL^h4@sE*=gfU43k#7)XL2Bq<V($REV}-sJ9WC|c8R&tMV7M*bOz~MQYLTyOHR2vvA}O1o#v*OpL3oCGFtNmkY@H|GMAXFKO%?DY%N$LD7b(4|C_JVnVn2M@_MrAL1yz}<ORt;x2nFm@qt^?ya%Hl^{E(toQto0%nFA#r=7gBiBS?bGhhJDc-eR5Fk~`S$gV6dFkK9}2pgwYJF_|}dy?;J#j~|+#=IjUen<SW7?TPOp6TB)Qte*3k~enM;AgdDY|8v6<{^1RzlV0-87Vj_^L1}Xwz=ScB|de$%#<a7X*dz*LJ#;dvbY|z84v&Kx3CQg>WjcE5M`mkxB^6}en|11oG8o`2z?%IyfsdD%zwG`E)Nl6m`l`^MPaMDV*q?tmMdXFevcbe>|kQMBmTlfC;|~Q4-~NuHrcVS3}Xgn(UmQvl@?MVFc2fDU%hq59|*Ke=mB5*3l*T|RI6u(eb#AQIYfs}O<6$;gS~m~W>oMT#_aW-uupndJ4eDSc&R)M6bOm-6rgKSAP&=KLs)Vg0P}N3?leENOi|iwZ#xu*&z=LB*1ZDYV(IQZ^MsXFjj{1e%Jm8!GFiM?r35jTibhRhjW7kYX=!BJP(d8Whbf*7g}Kz2rpZeGE3lG`u$zJ|cj{1eEmG;%4Krg7I|VMkCqC%5r6{3fc4ZHk!&-fdc3M6*YJ?bomF16`p4FX(lc|bNeF~`rgwqt^S}6v0`A&v016;g@Zk}(qns1Af1H^)8Gmav9d1LTPFF>ZGbFn@2qU+p4p;+)Qsh3;bV$k?{55*)tM}XLs_FYs=9a~pDsv@Ydg^apdZV;IMN*iJa6lhP<NC|tDEDz2xvG+C>D<UXdl2ms<tFea%xnchv`#%4*M2-0Aj3Zob@lfEO)VpBiKF}3Gz>ep*NO3I<XnaE74V(7x4UkE2cf~$^k=sZhksL%6n%QP&RW1RP=Egk1;bLbbMcFGg0uwzr3EzUi&rFPqMXoHrf$pcl<QKJy{HU19r6Z#M@$#w#1u10%(E6RE%N(P+hWkLIxh?7|sBk@%4|Jyy@sWAeP$;D^A#`AcjLlb)NSm>rCI@8H8P-cguM!MF_mbBp_c8GB_{|M`+muLk%pVyU1?9y_xA)SFGpc}+;%m(A4M{|i9qzcE9T&XZ0FP~-tnK_0Nid@RC3(9%UV5j4lG$B0H(-;f>z4Kb<TB}c4-1>N)-ZF5QV7hS{t#aF_^{HmrwF>dVg}ES-E`07&Fip(>RHp21lObQGHhVrzUqZuQb1iAJ>6fc=bC;wXjgltf+O5M6jhgZ7P5uNQBcpm%cQO#>zW)2#mj39vQDTQR+O0(bbzd+6`#C`V;jJI_JbgcT4H+zU#$@fw8pw6;T+GJz{8eo*%5a|H*ES7T_6U`K<7<VD}*$?dYl|ZESv;mzOIrr5OVizH9owt^7`P4kizC914iCvR{6T5y7-F$yOL65QC}ky346mD;RgHp?voDtt{q{5kQ$6e4ds)gKdcDklM!eEf4z3J6!rj(+dTUE&g0af=NTLB?-=|BF|*~lS*$Fw^l<hV(6`iO80b}0Kq+hAG6Epjg{GAhViov7Of@aZ-`tBstyfc;O<~+4fFmM_pp6>!s9K4~c!cViVh>YZ51Yi&((15N!wL}`lUzOQ`bu|yxJ_rbnx!*c^=4s-Vj=i76h|3?8;uS&V+up^O6hHe1pL$E&n$20ZM}8iU<Fh3M4yJtvzt?x|CSqQ`k+b}|JiNFpyX8l1yU)yp@|DFc&wqS+d{=t{+Fayoho&g_(`2w>Bt4!cBW!ANBViA=vT8V(N@GjO%%AK8r0^KmZFPJz8BPe2aUCO`KS@Ag@iyp{#>w@Nk}k8O*G1{1m?HtsfEM*E2z2~;<<sj$1YSr4y;^TA8yH!Y?U?}1aahuPG$~yWE6~S<+~4M6kQ$Z{R)Y{>%k-8W5#Oza6N*K$%16j+mR4b&V3<X4t+*ucQhRkl|T;+%R=MXpt8X5Jf?ZoN^MILF2rFHLm(=Cf)m<Gw1HBB-F$#p;RDlXoDV37fl%E{Qvj>(Hd!`Y4I-EYiRfs~-{^T<y>(SHi}D0oF{t~E2|qZJKm!X)9R*_}>+W0(&sT0{FYqMYM{hd|%Nyyc?(r1E*`@sek`7)%RH6IwRj6{f2{&6Prtyw?5Cp-hswZH~Je|nlk7T|NEhZZyd<?>uwk}L`WrFG+;2mh#b8DcCgi1l<&DV{PFI$VnM&TxiM@_Y%Q40*g)4Z4NM0>1St4R-eO<Nq0q$H=u)2his!mPbu2oUP-{h;U`@7`AOZU?uUj>-|qZ&B{GC>`{(A>?>irV8G``9@R;WTSGiDs>0A)-(5)Rvm@iNRK9Y0E&C;onx)%X>M<FF#a5kopr%I+h5QVwpvf4qPtG5Q|B=wDGa8YFlh2m!ae^RDK%qA_p;7twy*`p5|AUN8ocLfpOJ$zgTHCDaxPj>xm;MZ^@wxwEEZ4lh{3^N;t8S`Tgm482@d;cebYGuV_&A#ij8{sQ{$V056`7M3(N8mn`5z_S6LL(%>qLZOu(RPb6lCy*Wk49H>bcYp#ZWen0c&58d8@Q!l^I2l?xw(flbOBJFZ%=gJH6i2`E{FG4<B##{AL}^*wo~97{vn?Y<5Kn!eegajn$|pybF|AXAC{ovISZyL}FjVqN~faVVbqp+*9^m_C;qTpIG^Ybvo`-M8?P8jsW+PwH|M0=jnZEhV8p6W67ni$!Qk9oR)IW_sA*6*+Cl7jTgmQ*1+1i+UY3WDe!FDYVl9ia3oRXq&;tmkmyrQ!wyoneg;Z65u#bG2C+|j^UVS4P_yZGL6nLE-OB=`)<md*9Q+uvODk%p0qY2Ni1asZpT%ya89UaUcHvrGqYbngN>F}WuaqhBdY>*^lv5#i>HKoK3P_OuA7_bvdx^j)<P_o^2}#dU;1vG%qihlzS$t5rxI0MRqK3>*SE4~K;1g{p^Vc?@JsPc9?V3haU|hJ_krIIE*6tO;(85-R;q$4${^%6LNe&O>|T&@Y@H+QUT71D)2^d~3M>pjRu=qIX!#3U8IU!66xj7eFc=)Be%h3yfe&7!L`AMDlw`w8bO`=}?spMD+XMcQb(ifD7tjLL&2Rn-A}r^?Dlh$n$;=~P`Z_jp;xL*3n%-II>)6Y|FsIk}-=T@Bonn@b@QpVYTK!T`62F{=!PcJI><IQlj1av~!PvoPx$n#*;hOofi`P=2&xYZS1Yx~f=Ep1|`WaRnC>o-Y6VTYx85Lo(MBc{RcubsTu$;(^xsaD!N5Wjq)U|{VlX={6#@`oU_<Gw|(UavUH%Oy-W_4MX{AH$0%Koa!#6kYl*l|+WMyATWn4Nb0+;T*I2iY6_X8A|+C6<=Xrmh@a!2ZHegh18xr>O&H?>5(#h+zU}W=f7XgB|eXh;w!lxRY^qL?#E)J(6eP{WfcK|3@UlDCCG_*H}-#LeYVdOF7+)HAAW{A{;VTusq$&w-96KYhbvxH`c0UD9+NIiRr^!Pb&T)OQ;y>R2G<H^`V^>d#1M>YiI|q&_3k56mcfxOF7NbbB^F=oI$A^f~qZ=c_~6%J`*ovs{Mlbo^WL>*nFtuu*N{01R*Cg_d}w8a|kSp{85Foi4H}?T(hB&l=@cC7q>I5u6A&0_D23I7#JREDj`RJFlNFJ4R*Ba(}W{KnPhH$KXlFUbIy1boYY7Omh)jCkot3S>sHPcg^2G|@X1j6fY|RIJ#{WgmjbGsUiw#Xg7~CXz(A?7!7Y-ND!KD5A_s&6HHqS?1L1u+%s{NP@%RUN8B?=;WXpUz19NK#&rBUgk0gxd``FjW&JU`{fY;wYs26ocP&p-y(0R3uaGd4~$Xk@g^ix_{=)?wStf+{Km}}Vb>=f%r9y=(IC5ZChS~_&{gGU9onEC@mNb;d&x%f!XiTCdQ3*+Yz(rJ42$a?!GmcNpfJ}!abiZfoBlQ>Xy!mqun0(<|e0!K)F)HNYVqSxgmbt;IRTN1Fstk?|GJCK7$yM<)aTofb>VG8_7DuTpnn(3M5cC6A84r628{$6FQHL+<}thDMyXvcVV)!IK#!0`ZkOC4Z)xapj)>T^ir;wRQ8pol*)aUB6J6^}l2U;aiOhp|_7B{c2PJ{Dwz(Z6_vMUv{0bOGO86_xi~V*yI1a3*Ku@lMXC{FN5QahE^y9h3y9Bg1I4E2)9buZu3i2LCc{oRP{7a}SBRHjK!LeaniE%ZC_0YyeKx-ngVfWDKF91R+@`CX_QXQY5wB7uTWObrJv&#uDeUeDSI{Vz0#z9{<8V9A-zkwq*C@uP!)1IL68;#<QY}dKKMho?U3mKYp(OjFIW_9a-f5Vy#PLOFPn0a!f<^9<pP2)+pjyC^*|~BN;a*WTs2l=_Ii>D6z1vk^BcjUdWRNw_;Xy8Hmk}iX_5QAS21UzIj7%CW|bamo6R(G-^!T`#ze08sSnNrX{q*hj0Uec9x6&X)#P1PNSu@Ri<Q%H8iP8OAqw;gb;P2O>WhiWXGJRcog_Yu0!67gHYL;z*WD2a$1fRXf~Y-SD$0c;G?m{BoOHkU&m_7h*g5<?qDj}wSY>;E<lqCXbm(WPK^mS&J_f6xVmx;jZ8?_;gxTODP@H_f?RqXSdAI@=QP4(feIT<-xL*qx%r-weWlvt5I&p5=S<q|X;ri$p97EM5*yjRr>=^z>;_!EJL9-KQB-@=l!dVAXw6<G(+?soFPM7dpl+AwYZgam(rI3{LhX6ySs~|;FWAXg51S%lYr7^2WH7J8oj|A5QJ_cFSo+@vS=m9jg#0`KqJu0TP>gC7Oq7n$0}b@W3$$*0PSO!OLIpuwGwx4K89(V)dM)0Z5G?nsIk{AE$=)y`?G4Ce(5k1pJ2{aj8P<!ygWXmJU`k(dj$l?q!@TG?XC!~4+Oup*<j1k~GoCRDW6T&s;ccc(oA-;YIgX`4HNe;STC^?Uz$V@n`Hylidub-Wb5-K#`olh7kt%J-3#6PaaSV9l2qx!lqV3<JB@dy6_h&|turIYzhmcdasA<1(X2re`K0fk*VFd~=X1_fVJ^ay?G{Kd#ov=+TF=e)#S|p6tLU2>_IWDB!3#b?{F7EqLRrT8|=ZIHo<ZSPj(zE><O`{6ot2)4eX-!RfK(vh+sa6WU?c#KY3M5pdnnp1&z6q02U_51Q|2(5Yu~=z}@0>c!+y>+~p(*S5d<M%5dS+9in{cOE<51C}qg0V3&skicHNkQk?<p~CIVrl4PztliJwU1O+3<;%u7Nb_Q#MIQi7G3<2Q?5%%uMnlMzjr~n_Pa{7EXii;&K=fbrhb{Lx+F8)h@>Mn}_eH4kH$?tT*}0P!*7rtV}m9HF0|f7Md3Or9pehAZWz^7=XHZfYn7y_?ME*<QEwHPYB>v!*Grp=T(XZh)%99i(zB=Y{StOIBb&u4sFAd0?=tRIgFZdIX6<<MIF3Q<PfE*P?x1*`!j=H5yI-}*Gb}=LL?pD4V!<^0Ov_wfSFnMSwQ@X0r8cE084iWAHL?_#M37%w&u9T-GD3pRlAJ)yWlbxV1}>`0z&++G`chZ+aZ~|{YDOfNWKkjmyjrk`O#<CRN8_3Zfgj~%76dC-eeIb9PJs<;H8r~EM4Piw!8o?B|JE#VxIIEJ9gyM2ea`2^OqL|#P^sF`}qcPp-v}w!=#PU3VpR)Ik+O~KAc=YTFU**z9G%Dg80GxjO{W?3y<3dOG``vbl6NT&W@9t{m-zqm0wl$%j+Dr-#P4HXxVr_IXsHue>k3@4OQi$H!OPK>c85*<49G3=D<WO%4D)hgTN%1O9yeXTg7_d1%PI6rwzKOY$EaNO`CBh4q9jrsSTfxGhJz7NEinV%T=l3UC)W@q)GwlK?XVV<-pX7;)RpGGhkU?fVT*8xWQaC0;%4HM=kEyB!x-o{ENNKZG+~40+Jxc6eZxPB_Ja(m<!v<q(QuI&>k+x;S^ER&<sye`behbNqh0OJg|}mV&nroR7jRExvybia>~A7;m4($(G(gxEq=k!Qc0hUl{MFdJIO%8=s04hYrMw9`}t*-^Hg;`K1(=K(R)s27bi;u#XLc6EPt$LQW`m}bwNncx1WnxUOnZq$=CSJLAj9&3eF}mq~xHHtTfWI=tO%FLm^@`&Q0rGnJ{%Ea&EYMi@t**xMAY_R42B8xYe&tqCsEkm?2AjYZ>&HHzYafq($^<kSw;{fp&H*Uk%DJ$f}nVqRna=hdEq_2lPs~2?6M(X1F&(35>a_9|NT1&bne)AZC|yWn_aDU;Auob=56QgMs&)Q)5o@5H%CV_AOaMZ0F9}SUxcTCZ1&DLHQojkVWIR?K&|FJR$Wdm|wZ|ct)>q62K)SnCnOOIG<!ZU#;^tv;Yce{dDuo>5(Z+H}joni6jHpAj1ljw?!`_P*Z~j6!-9B@-3x;-VUY$R3hiA*WeDHh94C4M0Y>s>ABbexF2@|wDP%^VG)KbiU4cKU5Gxvi{5i?8P*<i=OI&GhW@b)L`;TYqZh&#`F0{dsOI~ibQxo)Co21q*V}u1ziH9G9=D}4fBAamA8DI9gGA{T6|d;=gi5lMTOjG3mZfWh`xr&87?_6`u);l4@a_9j@cI!lRw3`n0QB2)Jj{5RdM5w~e3egq->{3mQ8V0#kdVBK`pg**Yr=r-1TCoqM5yr}C)kivbx7A8c=p)U?LDwJa$C^Hb?WYxpxMt<kth?y@o)(-2a#v{em9}M1NLY>*A@GOK$k&wY<NJ;v(md(Mf5ID9}{)348bXg3!x)3cstnFn*7{z_VNOcH^iefOtV(vSQn3Awheu?FjC(6NaBLTjw7qau08k_s3?E%cX5yG7LDphvgKXk{^X|YzdcZzX}3*6=6=rwFVwxq@WKeb8gj#oYgma-wd7?-dWQZ^N>e)|*mxIlIXVHIZBBhUeO5!<Q*`|+IdPqGt*L8;S&uf^0QG3FW?=eq<c?d?<Y|Xqy<;wMiE%SW(0mjjGv;C{PO#EJQbok_qo3jkhrr_8A)V&sLV2_y?t}V~R{T<fbcTQ2S*%_ed(1at=%diPK?v91Q-IF20>)$l=wi}73bl80Dn2n)jh8r?_$uuEXE$<2t=nx_qiIgFg12sPeCwdJp)RksKWfY3cA@?XIv#7^FzoQZ>k|xsK~Yh<jl{ty9R3E6DVMMC+CQ%7&cy>lz!e@1Tym_hqXC2iep1)W%e4oPA2w<auFtW2%MMDZc~PPSJjmnN+vKrSn3h_Ea!gS+3+%w^CJahs^Zb9U;#@xpMZ|KdH7#<que*+Uc2eC?2@oaHXHp<<u1ixLL{Lwoc?siFG1%tUFZlbz)TyZ!)QNyjD2XY#s3?@`5=Hm`JRdDH%i~$qw58T2i(6w|anWbNlzM$MdUMq1mg%{+)uX~z*m3YXbIix$5PbZK2ow)928#N2pp9?av93+oQE7wCb-VB~Dxd_u5%He=D-ES)fG4OEN;uxu0%oY5qc4u0{a&X>yJ7$MKWdKu$Vbs?FkpD28F868+lU}acY!6v9eh7}VtGJ)zl8%3&gbsYx*e6(j;Wh$XGvb^nVpmhpaqyZ!_KjoT4JJY+v0yS4EJ|~$t}Gl3LQ36RAFn>i2{oeiebSd^yQ(P3l;TptfzDi8`vA7TxN-(SHq&*uJ_JMQ3Sv-QfXtq#oX7c-FAn?naGp+2IYP_<7cD^>3m`evY2)|?EYAM60r^nhjhu5^Sd0iat`LTQ=5~9?{sLGWd?wc)-=GR<FBw%yEu<^d4$Xg@Imv&q<RDC2BG3&JbxrFp#szpC-QJFrv~;p;y{<=iybTsy!d(Bs;w>Ef>ICH1;ubB#^@;VI4jk7-2>;dt?Pg^rGM07WG;iQ1^B3)-R=znKI%$WbiVTy>~uX)AOyLT<SB2r8MdiPJ~rUJj-?K+YC72{MF^8<mITzQt0q3|7r&x8YBiX%GtMs0mglPD@G+@R*(m9u>v0Hz>M2ny?(b@C4Z6RhNKVS2FtK8Kf?zmi3MXna8mFAijwiu1xachNlh<<(?8Fsf|6QKoi`O8cq#tz~s_v?|I68-P5w(JLMyhO}FVPr5<XwiZIP<0T9keGF?OczzzlmDp{$vd%W2=+*1))w47X9Q-XNK!tG~Opf>X{&BK*g01@m;$h&!okcj~#<D+Z-bnE4`)bAa9mfCak;^>St~$P`tzfDR^eX=3hg;N0xqOl6Fhh2NR@~nzA>BfkGeU0dtBwk;$vr32Ck-!~x=d<wLjGcyyFYz=wL!M*>PrLN<vKw<_i@n_L0y_-kPbkqIK}shmO`gS`N@3~S1RRl!CPCvJ_&$O^<uyt0?-z6ndxWInkcNxfft7>#CA=z{Y4poPGWp?OwKvz+-#yU0<{5z32B<X$Ml8w`0ALx>Epjvt8mlEo+nltJoY9u^LmN(;;fMvSEb`Ohk1d5;;;>&`sLW(dU)&X=Vz$Y|sCh_x!DCxCGKHh1U=Cu*Q*mUDj$uyV$X0ctBmGrnqAgBBTQLsN`nyz-+jj%LY~pMG>l<~|J+K`Cl0=9Hw9omPE^ZAQSjf?~a6sGq_uX$X;-&)E<xtKBMOO#;QnSbmn1*$i>DQ{w!T9rl*6+KDJ6rt9hb50$>ulfwZ{f{)&7)`TPJw;qv|%PFddp)CwBwIKk6k-RbUf&gYj;uwptZ1zHV5EyBIaS+AfVhz*}C`k$H+#}I52wxbG-C(kmkC64$sKms787LS=cv*rYKBBBSpQH8J8#+s=1QjQq;tmv|5-ID8jcIuT^D09EvKKs@A@{u6fd0PDeu3>qmp|R7Ig!x%vM|JIdH7TJ1yHBha;p%?x!+*FXyS7gWZ??^GBlxlIUeaj*gn(L$XG<jY%XZlCF#?0WE|pVWU)sN#A!5^!zdcxG6eC@!jSl_)Q*c5)Y34^>o3Zm@>)F;ZP<ff+{^rJOd_3|jDxxYb^Teo!C^3V)A)*7XC=Gqk;p;~El^hwe_}mnnv3C@|7a}QIi;lx7*3g`RJcOeI-d7ZZXn}qqGk6#k<BD=mXB}IC{IVx)Q0Y^V*Qv*`Dkm5P;rO&M@#fI)6pfsLlcb$oNOH2-q3ACeM65IIphEemYfFSuC{b>X=10(DAtZ`bx7o)&R>{IOuxOG&mjMm`r#|0X0*<ghpc%Xm>pi8%FamnZ*)I#CHkKM-hZL$;%AFVoV8^b`D3sDxB#yiLR3l1^Pidai6eBL;twLu=oGZ~E@^*~EBN;Z_vtm7GFR=!|Go$1lclDI^g2u}wAUu1%^hKzJOxPBNXLeODKRElXDzUf9n%S@3<wXB1{PySc&R9lst1N5(UHtbq>lvfdAOe7T@p5Atp!^?(e{Azy~e49Rp+e<j)IR&g~cQNb}H^^u8zcRcj<2~?Q8t&zxIVtneP!j?KE|D6~7b)1d3eai363w7ct2!V?5C<4<Fm32fl=97=s&MW9ZMF5B6H$J!=u=ieG7>1m-q6bDePhGS!zkh;`bwmY_9mT$&!S6w*vkg8B~I)XL0Y8h11sGKtxt(bZq1`PiGf&e9+?`T^@IN(R^o!*XPVnW#Ke@5^MsO1=pg6>_P<)6LSk_sUPiOs&{0C8(rbie~fck=6&yQhFYkQsZR8t7Du#UE;x&8ih80pgsY$NB_-bNBi$in7FGgQ}IWH@z^drVXt&{NFqwLuZ9fbH3e&cB=mhL$+bD4TQ_|WYM^<tl-2FgZtxMqaZ+Q*3X$;s;bF8j!qpp?#_E1Tu)>q@eB#zZX2NMzk^376L!-5s5p9;$m4U{X2b-*bvKT&MndysG(BrWGW?#o^MU5DciB_}$aT_Qlo=v!Jau+&YwlmPzUQh{wWR-3B_~6Yn_~x$*32Q;vW%-nsy_P)LC^=Z#v|`Qv3M;z_a|G`)8t#cS9-sJ*B;SV?zLQP`JSK%uX&9}eJjo62e{OT3(8JrZLu9v`B1HhwlR&n-4$|S3c@A@FQ8EfSOYAV7bEK(%-#liDJKD{&lNKJv15n4ljF%6<9a$C!EYJU)-P`d}h&!P0&SkHIJCja^VYcH3FzUbrr^tp}h`vujh2^_fM^Y^9lqRBZEVr=xNnJe>jBJVlXj3xG;!p)C)>ltC34kotrDXGhNSDaC#3Cm>wk$bB8!;ajrKo3d?0z>;ZPaEBX~+Oq4qCPZOm4OqPu3V5o5LC-jkyz~xBLpNzsYngu~yl>|1vAg?J$tE`Ro->qjrX%>zW6-EX9=hHlD@G!=;n=WBJHHy#x103n5xUEq9QPwEQ<6O1KClafB?#LtGy(OM+5>xh*&Z71-D|SFuK{psZY^W&Fi3Ny7@E7PC4CkKogU9GhqfQ^#46cur<OjU25)R+u5aCH7l(6tW)2y!6eHEykR18FVr}?3ooBF8xJmg5;GIG*qB`Dug8OyBFy0<LxGGQg9Shs4-0P4><4yFpPIfPwh5`)h+;?aV}F3P1>FcW*N}HKa{n&a;oNfLO{RT<Ds!i50$a|Pcm&Jh8_4lNF~egF$ATPSu0ZVda6-vF_a_l9xRPXWn%E>RZCs+Tk~+qf#9I@)X&GAi$#2fQ(H!jra+<buRdycJEnpk^;iNMQ7zv<x}GRFvq-xRI=&2WXocO&Z_^9x2fX2guxwA;Ipu>wA4(K-eH>!VvL=ZnO>*HCJ+K_iN<SmG7)%biWY|)&2p<*Hhye*0rHk~nWj5n;P9alN;u}@)qW%W0F!8DHTYz1wVU9EnO**GjQ@EIIZfP+rEF26RUcSJ&KAq>+Y9JB6vPJR-Sc88*P%ZGf7qJNA`e3{Td(Xj9@w5!`vS<Pfdc*(PEd}MIGo!BX|4k!6h?1Tbupb?Ww^!f+5x_qj&Z5jW5aACt^dW0JfVN(gSY{wk3ru9d;AoU5UaDms7dcJs7#<>-<*bIK){c>HSvA+>TQ)-ooXE>uvQksBM5!7-g*3!{WmZifEt#p2CbRcT$Ujm<%di_H_9+P7QpO37rM^<Bg!W+aT872OM!{BJsvBGa>_9r}+A~lt;;N3WS&OCQ>&8m-?L(}KRrhKHL|O3&Ms-BzGLS3^HN4+x^RbIRVIzozC9sMQ@N88HEaY5w=X#lEM`q%11PjDSE~ZS=APph7xO@-!A<(E3C8Cb<&NvNOpA)e&ehm<EO0607@rRl84u=njD|BtM6*ASJfYZT4J2y^{Kf(a5_vu_h11;$CvI0#0pLw`0^UKbs70aEW0BVKd7>O>}q-i%HwDoW_knoQB`C-mEyLR`S%crbSFz4N}vN8z_U`v%EiW0m)rL9W@gN_o&f^dt(82r{5IRFf#5jT;m*{r_Cgfk4`-ex0Jpk>im=!m1-vMpzXObF{1i3v&!8PVJ8Am&tq9*ag@U|_WWUASouW)9FMkP8olPxY<i;co-6xK?%!#~`+*OlX8si|atJna3c_&9DpjcI+$LIr|X*Q>3t%_A2@!w$$rQpoSKt*2&Ta&x54bm9msvx&u9mDNwOrMFshON>x6u%3-jdI3;NP*n-BzhhTKbrPua3C!TSLjo1W({Dm%eMA=@khpqxOBtRm@>Hwruuy8sbM|#d&wr_q+pQdU}ZV7Fa6c6q>+My9PfW~1Y!4_LXcx{)Sn2f$M!7^%{RVEp58u`oklANd|`hP5v7>{i_GTBNu-@=*^mnS{ZyKfm>%61|U6=nr66%W|}nnwi^C-}~7iI}pfD>WY$M9*m*44k=rp-mk1SE&UfvW7(0Sa8(gx)9W1u*z1gpb3hb>n38rgDAc5BSxl^z#_tG5aL8Q*=utNoXbn_T%t4Ee=Exi&(6xyIaZ??3WyMTt%1tVqNV?E7qi5`)2OlRFR1j8>=C|D1#s&vc=py1U<qVCkU7wy^fF92qpqR@QJn=Eh>1jJRFd5Q)9hN23DDnAIFf{66`&BH%2v}PEpI;h9o@S>=MHYAN0@dDzH})axh6VQO|cR=yh#f5`-ZA_sV)m6(iVd17sUSCmo(j1k<$wZ2}x2Z=y`3pZR`1rL=}q73Duwe&m+%cc>-RKR!k^NdQ$0(@UC`khUMBK6xSn|DjO<$XlobcE$qWk94z>5B$qdLcZUO^8xHfa6-b=5K`G1Odih?KJYxqTvj~U;A_J1ckGib+lT(`rH@4lPD~O=AMI4Eep!G;9<d{1X{eoH@(lkUfLs*gR)0mB>M=BCW^xEJyAcLqg=l;4ArPqmKtVb`ud!E$Qe??n$yjI{`!(3$e9SX-E5V8W)3oGY(TUh$zJ~eRgR%}V8Mivu+AG3V)jd^}Ub+79`pK`~WnJm-eA?$Jb0{fGSIV|5bR@-}psf<lgL5SS<0a&9NB<|`5kr}kMx}$(fdE@_rIP;C7@c2VqnqIE;=eG2#6Eo6?BZvVLQ8ZlYes+5tFSN;%P_(5S5Sgh|xIxC4*2a{D#a3?yelcIy)dN$y-pq5$E<)T89XQE3_+OiZAa{;nfBsXP!DC+r9UVF0y6Ye|oz)!~87=qT!B;A)zJxy}AA+DP4`j7r=5WDb$V7PCtc)ufkqIj^E8l0}3S0h%Jl-Ks%auxV3taK65Ym5L6tAf^JjPU%o1vk|g`ONe3XhA{WuTmP)0f@k)(^Q1HIG<u$%14fxoltrt6*3Xi?}j~HzI@tGd>!TT`z>=lKu{cw0?7M`LhmNIbv>TdJs4CYIGUT6Vg|YF-k+8B^iqd%D^LI(;_B5UdBhHh4!Q{g<f})VI{vaK@awYs+8tCF+KnOanb&l=@ZV%d*E~&u)jp#6Y5!kQP4%PctaKH6{>Cp0TDOYLt0<Nnm()Hf=#d`&pdhRGoJ;f&&ZfA5L(0Ur(cWK!$1Q~+vu?ng1WfnYwRS*{D2e~ki1~VX`0^d<SRKJHJ!U_zzN{@^%EOj!Okd=a7UEtA{bq60EX;Y6sKBQooaGui`iNSyfr%c3{;}31M6VXs)$kZch5Nq-^{6XC=1haI}Ww<<fw|L9eh42Ziv$pahOIC6jR(~E?T1W6zG7!v*Z>&h$-Wv4T|sg5TeWaxZoS)qSleWaZxlNYiM07Mhg!OZCJ^S+Vv#BGu%2-e{P-p6~(W=vlz$1?W(-ai`bU{?-9)x%TA|pMa%~%kktK{&_owb!RF+41uTGXgCaBJ-llTog{%h~`R^T9Z?k)MTi^LfSo{Vp_tgkE!e4JPC0ueU5KbV>Qg5GlM10*7nDL@12|GNN(gk&l?au3SZAWE3aNaD7mSTkAv&2@FkD<0#8>E=xUE$lA)aQIFNIDPy2poHb`MaX`b@w;Sww>F#Mx>)Hi3#R07l|n*jMWp>3Ov(CCL=>%FbAx?a8V_nX#Ua`bT$u8SO<AtBU}Rv8)+qxBHK(YedO8RIt~2kKINk05a?s<SMT;dBsauRs2X>jm5xt#;=+c508YeqU_M1Re1f-hBXV;u?z*H;ix;4pzFG9YRXmm(cWp<@nhpxztd8FA>Ugf@?<YRr#MjrkM%NubjmN{2rc6cAD#?45w-X1r$v9AzuYuSNu8wd<gH8mN7~pEo|72Is0m=7N=bRP=;9ouz+(NVCU>>)``hJ074P3=hsiQU94;n>Ozql}|;bW6ySndrK&iAge#dpU7(uZVuA`+S>b}&0~jeqf;e~7J&>om}ia)Z%N|2`&CC%b$|_n2HFz8?k}pDu&$G0^<+1kL#s((Yu0fQz*2<0phvq040Y=RicIy>owyaq)gaiT>@In38dk&yrX{fRIm}k)mY+`qf2Db@mSlpf@r;QaA}CKj|Cq*9BhBqYo%~U|PJ@&KXnh2MabVN!g-&B_CLaad&@YF|H`<CN^{~uz9`Oinx$rA{3tDKAlW+zrXJ)`eOePM|^!Ea?XK%@qw`Grp|gPU|lYpRA%GsuN<hn?rD<NgeethxLDUPrcK&VNdmfs<{0<cf8G%oHT}WY2rPf`9${$?c0AWYIRof*9_SY!Yxhe;D)#e??gcd)AU1c<h0hC!P2_Mz3NMfXNV`R4fRW89gW!KE1C6refMkR`T}3S+OL10ox~V-rDna~mZ*x?krX&NiBAAjTBSh8&;%`cT+rnvbWabx4Qh;iIm3K7KLK49is!@rgj{LZz060}XJ~2C#cF1F8N8SjEIPhG4(Nq!Eeb8}qq=s(VivYfq>wk<xf?icOYEd!$(#2{%8%>nT3bSc`!}zb@@vqW>RL4C}t4XlBoJnE;M<t`jTmz+B{iEItB&JrW$;A@`@=Ox8_BntokX^mHI7?~Um?h<O7@TJM-#^oebipg38h;+wnL_$?`kJb~xXl*|&;0#IOi6N?uewI19j&sQ#Na4rJ~L?CkA<!itrrdSL9|j)w|fA?Pa3j46(?eT1asZe3yl$V^Rcb^zr*@s+B6#oS4k$jUt;Ta%i_%c@Kb|32(<-qvMlZVrm&MUZMy(*d<!==<d`Xa*2>j0270@kzv%$QFvi*%=9?IA-py>%OuDPWO3{3E(R8)zSK?pQq`r6+HCV0O(iHL0dCH2btxUN>d?vx8ri~Q$%D1XmV?iZT6P1V+@dTfl9H-l>1ikpIV^|un5UiNUgs#SfV6-)hn%SZIJy%h}1>Je5tNH~6xsyj!OGj-PQoE(yaW};-GE!*AmJvq$mt)*203adi-4O~nSy*jostixZh5g9-9ZikZtB469<R8eBKx+kQblgfWp-^9tM<FKDA_W;FzZmobXbBhS$2@2(t?^3b&MX5^ZMU{S*M1yO7VhU6zK<8$&)A1S7-{lVybm%zxx@6yLvgvr>>oP?f^{vw;OJif!#aoDI^LkmJ*NNFtqyr`2Xl;ECtb*txbou4YT$R-ru(nmF*?sVY#!Tx-p2aTjE#VTp;Qe^idx$v$Au2gtTOiMt^k3C@GBx(W0@L6k%qXCiDg4Vv-7eir(=HLwpx)73zwB-<~fpWrOt5eeB2N?MML>6Nrqw}-vaN@S5z<LA3f{z;mlw4=WYzTy&gP@^%NzjSE)gnW93@`faBzhjn~`WojUHH@*rVkUc_n@F8-?rV~gQ+6$c7ML&%XFqjc<`y0ttE6^`;1S})g+gNkfrNF<ob7mP8agyk}9p*mRVOWuR+rg%{}AOZqT2@GfuDSECB{*U_jNwTuXKhJ^w+eZqKZP5EfXoKu`Bl-ULoXOe`MHNrIm2nX=uI@ydwG?>~spFNLGP(g1FLHQ*ulGD`%c+-PatPZchtvi|F<8`Ziknz3kvJbTvGmH?B@jD)muij|(~9Kzz)aKvw`u)(K$=C`5a)6NvRPELB0xKeAzvQSUqZCz@5i0d44!O4FspTqKAjyR-XxXQjmV`SqL`qNks-$)XX%e&x}nD~!zY+C6qQy1Y_-}*o^UR#(2@AUSR2d%{DQl2EK<G^`#}phR5idvoaZ5`qar}k-WW14rXFqBK_K}~T<(a=<fc6+6fGEfzNwRT^;SuWPbZ1zVe<E+B-tYP2V`~kAo!Q<D|oBmC*n{MmD)JC>eWf`kBU^NV|!?XrDazid0-J?B|0GNXl>z3N?^L{O}C*zdgt-1EEKk6f+fn<{G?GapA^T1w$9NKyG-qKN3I^a;6hwUeIE8-vsneL6S^*~n5|rUv&+-6Vzjwr7tOMR^wn341AXx_Z+alDgqNsTULfu%J2qHwEOmJ9hMReArQ5*R3K`?1m1kmX^vnQJIT0m-An6SEdm^I6?29WbP78>jEpl;BX1_G|KkbqOvJGj&T<e-aMi@tnw&E+W>O>Hmavhp~UlKyTK?{NWf-irc-{K1>Xo1F#@R&DrQ;?e<dv_yf$lB)}vYEyJtEnSkwXRh(wPXK1`QtMAz3Nqpq^|ReOSld1t`4<hp_IUFhi^vpw&;#PG&pjWI!e|yEmSXVu!0GZPSP3UO6#y&^jR|^4bbE?8DtC!iZyy#P}nIs$dWm^CL_A3Jxlo{wJJ_2(0k6tLW7~R{|YW``FRDT&_-v^4`~T?hVOtZNH1hkNk5|Px{$`q!v($;7Yyq^KaMH@p0d^+V+|xsC3&!vyeS+-0Ii$sc#uy61CG$U+z2Jd^5#?RIM;fX4_*TM?N$;gNRv+{<=E^;W3_oKF?o?&Stl@_R3EqzZ40}z$t#xcjxSIAOU*Z@{Q=zG!sZ+8wCJU#q_l}3!ygSxS>ApLkZv#{)Ur)SbB)vel^ko1rZEBIpQcOAkkRyzE(-PWqA6kVP9+YcQ46f)6g?}#&hv5r$3{9c?3ETehCDBeUwsqg0I&4gU`FU3UP*-Spt2ZA=8R_R#KPe~^nCu^l63I?uNTAZ^c_xN*32Rq2mk${R^GX2BDM;-8#;T^A#`K7_PQxh39>#*f6*e!CDUlcGS2_1{~{vfsNG@2o5s<kOt3(%FssqU`{wG=6-A~1Brk0&al&nWVa<?fnUcSa07Ya)=w)~tvP>Afauli8IiILc1+qP{7MC9a7k!f#enR>x6}d<Vi%Vex$3;NXOkE#BZ4M9ABVu@QWS{rlXxOP)KLB1)y&yyAWCrr8_Y6jKz(Udk<4HNfv_XXh1Souyierv7mU1~`c7PONTIR=GuZVg+?zE;xn}YuHI?EVhuJbUx59E;xp6quhKcPhW;r@GY*P(Eae9)D>s34t$RNj?v3hlgichzq9Mc%QYUyvA!5NCPNfYPZkn&lv_v7e<#;)-FyKOS}I&7%4GXWXZ4Ij(}JBI#$a{72Z&ZF#c)qw)fv$wEJJM<9SPhdD97D*}Ym0u(WOt(P^Cjy>x+6r6a?Ejp;6Q09p>Nj#;TgW$ZXn5Rol-flsJ1H;F+T~@D#^A}}Ev{3`-(d7F-bOwRL5X%M~n6cAHJKRP{yyCd!iwBHJmA?e%i^omc$`tE`aJfZJG1$Oxg8))hw#KdiS$G+NPHS}Trlum%2UeU1G}9(>4UVl<3L$8M%JSgFylm{}nXwl3P+fQ3+VFCQaQ}?*PFh|mYHn2@WL6=zt@4eI6R?`B4aCv{lRK{(auj9fv#_&(x`|iGWb&1mAke?!nYUuH@b2qU=J2t7w&JD68uZ+!<M?r1Y)UQz(B_3)35jDN=5EBTlFL|f9fhjIMAM^%eAb-*P(U9x{wGfA-W5f4C)P()dl3qvu6e3!lQA`Ug}7TrI;~fl9nTSc6b72UD5K34P+jiS=(7>8aotlja3&tfNPx?P#Y3#$zRynBHs^XH455p3YB9JpxRjh0vS0ug@`uSzj`+HqxJYu~F^~i$8u_ou>rwVBqLV1dWdibH#|S67Sg*6`mr=$3EPu9_F{D51FS}X%t68VgZ%CV=xxC5-)n{!a#|B*^vo3u%M~*neMU37DYt$#?37>=79p*W1!*M6EM1ZrjWi2yJ&8U=^HefssH?@S2`m-#RB;4S4#QB163>pgzAcOGse5#*o$fWR!-Oz@`$tJzD0?~gjL)wqr>j0-jbAyV`i&C}2(&<NT&^J)uO$LG;Yrx-!6{c>zG#Wu*Wg!T$^UOJ@C=}vgUpsCy%H9jE>Z_du0QC?Lk0m}~U4bnGXeZutDEw0d5S)hT<OdP)d7jvzrGQkQ^0!RRgB(uJ+RgU|G#9ayR1lR5WI+`v+W7DcwTRFU=&83S@%kf}EJKqV{V**)nvPYtpu>r!k>@Vx(-V_Wi#z^VH}KjGt!wRsS)dTpY;7Y+<a4y&Tf0(X|6tr?jHKYN`q1zCvnIYoKXvka8KZHU?jAT<`NsLiTl8o^Lf6<>l``x@L$f*71%vFxQu&`C()@9m9)u>1?Jd@&#`Op%ZOq#qH3wq@tPB$3j`kgo3ukQ{3u4w#2ZB`viMbml=Q`7!)>tNSH6S~NF-}t?JHsOtb|kmbH2)wJC}_k{rxN?w!!8aVqN`2Ud#vwMQq8g##Lqk`1MaJR!EoUY4|lSF_=haX3d1Y(n(}=9!XtOSS84JpFaFgagJ=wlT##xj*T}hLQN3I~`%O66g|Pd<#k#Z`JhMIqm~Y)Nza%#}I$9GlEHlv;=99y)8F98%V^LP|+YAE7O4z*#n%mFlf<MbxIfb`vPMf$KQZ2T^$B`vM%t6uMhL74S31KY((4*x&McsHFFg#=pM)qdvI?kBo*#hlyks6-!IuJx|I}8jLM}uco5CH@VR3C}NtIF;gcAsJnUsGe{t#bCChHZ$9C9a>IL|Ayhc~Li45AadNh4WOBP8%Tz;Uq&i=l4FVokp1!b&cGWU*ktf<0qeY`T7xC+)d1GJFY&h#@uMM!H%*zfrwu9E%00D3`-;>(=e&mTXhi(N_m=H_$xA03$+9mARnu4%2Ys9h8`1nPVps*@fN9=qHembozldPef1>F_~d{)=mRA;r}#e*zH6N>_o*RpO8f9r<BbIvJz}Ecb%Q2G(%?()8Db?kigHg_b&OTVc-g4qU|pm_%o7Ul{(x$bf;b6w>*U(9vynqI>vJZti3*BH*C_~dGKK{E$NM37)*yyoOM6}aT(6EH8?~ToFtg&MOpN~$kZ#Iq1Jgo0kRO#6YF&J<5pWN3dysu2$F>YfV9M9>ELFmPQyc*Ids1~(5AS6dwXRsE2H&G{K%?55*)U2eb@8rU{be#_O{7w#winn2F%^exKXrNrBUz|^vbd%i*Np&gJsjY+Y6XG^teYh-Q{eal1;l>#U8Zb{g<rcsKBV`@*R=&PiWaZIKu6To5Z4i@PaubCy9958m^893Qk`vMd#R6pmPNsj2fBse=){wEj>6Z`BUPglOZ_)pC(Qy$jYJJG2G{4Y3?NYx?b*T|s21<L0#PG`<MP%zY1T-5K!t5kS|<;aO8|Z`r5ig*DZ&MwiD~v@cJJs<t!uT(2rvWJx=2N}^<?MR$r-sw!ViJ<dF%2ql_cY&>~#<nDITqU(hDQ##^AyMXLP)<X}E4@(!$PbW24D-rk51oVBs0ri8qv{m0c>MJejP)Y*29~2SND*ubiZWdcx*3lg3U}M+OWC-)mUJYno&JReO1^0>Yo$2={g>cD(W;C<92LN#nac21r5KTY`ee`d>_9ju4^sr}&;XCi>D7IXJO%1u~1hkBKhSGq>|V^t11Do2sHYJQ!Y~W0Z+g#%JvKI6b2^UMBhBDf*E6X4#24_vTjX8Q+QE`N~*2E*JA1|9i5YNd&D1DFHn<a${qtTwxH*ueU;%gHI({ig}0r=8j2)U(po2hCOUSPS<^)Nm%UKg!U{)=O^IkyOAf-AVh8|Gkoj-i$<F3d){ify3N9Ty`vWry<e+0lWV)Hwou9J%n9qf&Aum<iR2uQyN4$eVjoj_(vwuPI%FY|<5D!6&*ZU&D7Zno^u%b$)urM#WG^%?6gJ-kK6^Em-l7JAp4fXBZl(4mi}sW~LBf61U>}e#rK0bR&T?u(JWZ?otl8>ucY?Qc^_>RIBx&>8vg}M)mukjc!Ai3To_aQ)yqDD}EvSbfnS31`1sZ6Q3NFvytNTJMAyNp&c}M-&Y(xMvx~OA1K@gs-k_p?U+x!^)%k;rwhe2zR4yWPP20H--K0j79F(GU6pF%!@OM&$+tK`2EAiR3oiO71m4#Ma(0y{zX7oL3Jy?(!)SpZM<GeMTjFwQKV@+Dp~kBv^q@D%8D9_xLZFB79rD2EyT17kIMO6E2j!N_CAs@Hjfqk|bexQl8`gDmk}0s`YV_!69YiuTc}%_@4pq(r&m%Q(IX9u^<;CmEEJ#1TthB<^Ju^hh<@d47V(pT2x2DEw<>KVD)14K!up{YrrUUFOdptM-ka=$qmDVDv)C7t~(VqNJZ96Gn#qd;201Vb|A!3ckF<bDKN!l3XwIRf{=O!XZYczOqpG&#$ByG)MMO3%6g-kD{FcD1I^4q})XH+C<~BRdvbYXcCBwz^o8+#u`l&nMofzoNB$IsC|#`+|$&?eCRs0LV?8WEm3$YB!$lvy6o&DT6(T@qGSPM1p}Fv=p{GHf7~sBoDc<q5Cgq1A4Cl$O%?T>YUcM-J>5;x6r0VnXjNB|28kWy(C@ELSq7b~xTbSg<c1I@x5oknakBCQH67L#MABTV+)4cp)m3r&VuI4qP<>(o=x4l>5JBdM6DA|E)-_O5n5R*9^07exnNul>AJk%VFTr~&suJH4%zz$zd5DutRyb`j1Rn%<w^GRt2r2o06wPX5oO-j(>7|9`B33o2R|h-JUl#sp@U3mBYrYEJscDJN4^MOOX)R~KdqKfdl9rn=EQVv^Y=SfsUvh!8#KMep%$Ib~*@7#cC7sY6M>2tOFTc#DrdisSB7(0Hpfrlj!v@y3c8*|h<}0=gUHMR`1u2fnEH{wvA@U9}Tm%V;ZjuFT7d<wDpzi4-(JXMfE?-MsH)=8WTCbu77pD$-6`22{)N76^$z!#dpGk!R6j=)`G011X_CKx4r!&qU2$sVK8-yUB%O8791q5n8B{981wBA__K32+JTccoy!EmvvhI1hZa-C|hOXnGXE@FTu%IT|esCm)Smj_c&0rq-xg-M{(qRh$UT!Icyp@3k{j)~OY`4lyC2euWyVkGDF47h}C8!o{cp|?eZ^QZu~e+>c)=opy2j{~<yM(WT|Dq2VlY}hyO2@S5<%e#o}$2|^^Y<&z3^i()1-x-{y)rJ<C0}auh`dr8s$t7S!gO@6ZmGjv;N08eBDo=4W5H+BgDp2CI9twQhx0cq78mytm0m@?V8z|LTzvy8sC<Y=UcgBdcm=rY;!#Jk_P?ZTlvRUxtFD|bu(g^_Q8<Ua`-%A<c2bgh4VamZCIfWCQy{3g%73aJk8V1vB9Eotna(^6@SSAIvPVrTU4w<UH;HPhkNzib%0dY6TP?g8PxYQsh=9pLaT0B)g_z-HowM98fLzF6+#bir%ilR-n{q+B8AK`KWDDiS_GBk5(6A<8I+m=(C4hrw2$mnM0TAu=Lox+t7T0`T?<+DnipFh1kt2hdKsh4s1YEVHj+t-~mDZ94AsN=BsyD!X8_EH#c6SRkntl7cp#ZD9y>K#$Z+YyZecqT+Ob6%T`<Wkm^c6-^a9HFZU(sK*AR)M}N_&<G3orY8l^RgpuPOQ)?$FT2Sv>kBe3t$iDaj|N~k_?%Bt%^cgZyfH*FQ(vSoUD^4x&kVFI78X+9R0m=+Lqp;*lx)p?*w9sY_TAEj_Pnjg{=!lV+JK3yqlY$Sf(TuncD8X`JLb~loDhy@sHo+56NqQhBmkILLU4&0PX<`tj9jPg0koXBY9|HWItiO?0spLX9-qs9q<<(yiGKtxUDVJ<yRAHBL?=k=4FBS9wA2qtwfKqS<VMu59vpcEBQ=!5F0E0NX=Y|b+5k{fs|JF&~pY&n=eA6M|{Yv-+6pE7_O2^$JlV^$JM|r$ZKJ6T1W!f!;X~0fyNnu&LI@aRk(}33Ywl<%m2RGehMGz6&91=x|AGv{YE&~f7+<6NvNeAmNKSf6<a-slVwmbdSDvgF4bqjF<dFSD=7z?Pcw09?NtlDv>hG+_({mrLZlN$_+`)}c#LI;A^!wdxG<%s^iv-T5OH(P!J2>3smA;>&}@BUm<B&3rv)#qA|`V<W1HfX1+am&43SDc<nt18Ts15$v;!FbKOzE}FHn3%_%M}E6f;SyJGp`BL0CO*<aXv)_dmP03ZS$hYsOKiEC-Web(R9FC(5e%x&4I0NMH4l4Fcw+ix1JHdcEmDhnsr{Q7rao%s2ISRIEB3{qKXaZ0nr`F-=fQpw&EHqjdIZ-n>Dt(>AlgUEp~}TsUyL9{&dO44}I*Iy6!96hL7$uwLDMuTGKUS#n5AJH++Nx95Z)PFj!Qai284gJHkAD!Wfbh&T;j;}EEW0Omfl;<6PPv}Ldkc|;aja=;`~jF&7ZRzYs@gT*B7vb;El5Ik1+*CO4acT;{;oq*_w`;nr?KTdvb!LWzw$nB#{@ce{*?;$GjGH9En`@%fNxU^rOV^>v%kY!l;WCf#DeiyfJxBp60QuHt?=x9PQdtXOHD~NEvXGs}e0@ypRKn&doqfY82p$qTV&8>i?*Om2%CTJ{hE+s~S7e?ns{E?7*6sptMPMnfEcaGZ^@h406jCht>XGnGVLMAn7IPnfE#LEgTnU`_09O)dNe>jzt4Da^Cj*_?M*8%H!;c`cVV1|Zn`fq`UKHN*}jtUV19T=@NcS}XTXcaX5_JO~F2wU**><-+V#61PticRN2?`u6<>ef2t4cv%y)IEQbSd9ikbTi`ER{$6=G;5VH5VvS4!LkVlCSB7d*7nAE236#o5nB0|tJO?ob8ZEY!wu;GkfiaPMLMS1BWDSFOdl$~bMiWya@+HUFG18#b66^&TVipjxRF0swZp~!QigJ_aqqD4S*PY2)LiRGWPRhw)2TAs8sF)A7i5YzHG#HjOM_<&DWGQz+krG(O--LR#ubE^R_Y^tnCN8goMZ^@ViZmw8ZE&ozJ3q2N*26@YDO9VS15KOsQgJoO^6(r!bh+Q%r6r6LFW`=wWzW9l^Lf)Tp5qkcUe1fkCt1+Q(64g=3<+HA+BxXl21waDOJW=hrferk5>#(smL1Hyf%aE{K$z=wR}P{72;YPC>llTGGo6u8`gj)MBj(WqDE5Q2_d97J~~k_rmy6vgJO0ktfB={kO%|_8_Z*!yWPN#ckRibqp7^JlzRh}#<$wY*lgxWz_=)f23Xmku?Qj}6Ov1ESe5k6sZ>6$A{Zo{pVLN3B)6}{1}p~}I7ADBB^#ka>yE8o=Z$=VlF-Ku=Pd0T)IVQQ1{eKkLvjlv4zYHI<S%hZ=Wi5;2wex+24CV4hZRTgk~qW*T|gHPa2`7?K~AjfHV)A}@Tu(S1DaywkQ2EeQhy@khJu2>Dh@}mjY~}fFUikHa{Px{77=Ft`5aSWgQ;XAU=ks$qr{(2u-!&r%`r++cLA?KI|tMd98cho1EDz(Ce@Z9cJ(>55R?l}Y$u>}6cfs4b>PIF2BV{QG}$4vI(oF%7wgv{G4&q`soix*o4gRkgH&u?hw!XsRVy^cG%als)h|idk|vM^sQ(aaA?1bfu>6PUQ;dF)NwsvB>;JcC901VFJj_J?rpa{?u<4i~WMa&a#;6I38A2i7j6?M7o|r^_I95OD`>0ipmh})Dusg}M^7lA}E^eB(i-G^qkhDyWkkM`KLo0`qCdg=^#pRK<dU!jTs85N;#x-!S>8QWROi#ZR*f3aj^ie>wzGvK$r^uYkLW?(HUxKN@0+l`%fAnj}cNz)QGryvJh1RWFvQk&bD+HBI8ZDg1)kv&Y)gYx(-3hO{Np4BvTW)Q0U=TFDZub!KmvJq6E=j>rMzvA<6c&Sd@3<MFR0O%zcU`U-Y7HmDVwAxQWvm~*B}8GaB9yjmfi1_J$-54ym84f%)fOl={K{@L*s8VP%?d|voM4xsOmx<PCXSzjZr~wb+a_@UorD~tec>ANsB}t+q$R`9sxfx?P7T3+H>lXb5jjNuvlP#waZ>SsdJYWxc4uEsXTjsfM+c@L#x%;n*G13fn6ln@q<T73KjBA2^fN}DsWdzkOfw=*z+i&C%y#}FRR7*m7(;5PILI2T%20O&j|ZLISHwon=4*=#YrnX)C4<cJ%HhtCG>c@yz-Ny<W#Sk_>)WVfAjavYwpvkQLp<5nf_rtZKkO>jDR615RE|-5CVy3EywGCWBBY*`df^?>D+%NjoJznQjD*VfE8*4e6n1g<_uUjn7oKQ9(Y-H<%l}XzfBE2$*?N{!wQ~lIWay)X9Oli>Q4Hci@4L-X|KGGNyNpoqbbL}o_6|YKGo_L~Oy(gsk)b;PVh(={uD{W=^kicNAM%bd;KyAk9TWW_t{{VMM^K^7o^R+e>vi9Hh_&Y<&>B6#V>5_!?+6Lc=DDCzVT{#{BYdwe+>3PKrOlQ)$+%*Mv%7df56`eT8BWXpR?8?4oSFm+O1ZS^6uG|M7F4XBdNKUKKhc`=RaY|6VEeMs99BUC2x$jKf@#SkTT=8%dhFZw?b&=aiq=yaLs4<bY2;%f(4EAap9uJpm9t!FX@i*D?xaAUV_Z?sjKLMt3gpjrLB}i}Y%3Fl2p@g|JZ0F~=mBdTbQ5cCjBdeefJ8gs73rNbvUuwUmJLf%n$D-^=;48;QcJQL9gc0F$4u~6c_7rMQ%G8+V{4uv9R)7ebI)rEn>M{k`fYu2cL{=W2?@OrXd2ZU6~d-W9(PcYZ`lGq3L%8g3~#_iC`BhV#V3ZJ0POv^D?CnNN@fi$35n&-iGA`V1N7|te&p`zh58eRVdoc=?l&o;>iinqZ13Q+)Oz1!N$6?!Syx|RD4QJ7hhE(#Vw*2R3OFCEMFJ*_FsJ3@wZczd+T&q82_3ZbkKvJmUPQhaO6c^aDW+NSK&YGTwR2j;)XT1(5XtT~Y_y$?V~sg*)S^@kAQ*arNe7$&tI5=(p3Z<VD+i@n<X)c)F*H;6+|mCH;p3c5&xz>;bh{>}0PJ?dYAmrO2W0yD#Wyy5VlnDIa$hw8Bcn9*R2kYwT!%V_-ikl9v@r7qOrxQI%C;#Y!J5B7tTs~$sXN3Pw)J0USEvFIXA}<4d=YK&u3AGHr!l^mZpxh>_6@8dDl`_+=(C3}Ek$Gdr)%%ORs56@$puT7CdwvmsQP`d*9NLoo09g%;d`d<l#f+0%~K|zz$(jc@a38npq<adh#8q`aWou;y@ccy6BCi`X<8FL-RgBg(v7s^3l3k~>obaBA<J-7y8~D`db4s@hdZw>wqB+*qBr_-ASF8@P%%Mn>EJ@!Zd>tN@U~2^5EH-IEO8e(!maY3=@?0N(m&SEuRkjo*?@A(k(Q$m3VnI<Y&!B0TjZ))>mQa60;7sp;}Xq#(kn+>DQv=Dzazomp3Y2ZaJ5(nf?E+OnxlVWr&|iyqWSeD?gtXi_6EzI_=7e78vq^Mvv2P+><b~8wQHVO*D!jK?9&(c7^v7IBhsVzGdYnb<+hR$PthQ5-xR4B(BUlti4BHcn1b&7B8=UY%?mDSYDP_r;_RvET)dM4DFR55FAx!Z0<L0jsZ{L=$L5JJje-~mxIai3`l~e#$zXLoG~|me)iE_g%Iqamlvd&ooMTTK#%<%@;SLPxY0hIp1ML^8+bFm8E#S*7#|}zp@DQrLD7UcY*#qZ^@Sfv3tBj!@e*7r6sy^SchK_Q??0KogEJI&s;m{_9;P+i6M9hmtsCC+h4&#W>())zR@Q#y;v=4BiUT`Hg@FAl)Sa6+)k4D|8iuuQPqbL>Goew9wJtrJOGI|?_-QN(=DKke$;K)M+{I7tDdnkJk^jqc;Jppd9#>TRS#y1QSEENq~B&nH453lYcF|PuZsr{I`2rYP`8g0<5bPa{FY>}!fiT1NQ=~)XI5DVljQEI?!#Es`{?K+5}c#=mv9>tvaN!}Mu6UKySdcf)<u7^wri_vaoCBb>Eu93Pg`?g>&UYjm+L94^Gt45w&`~iL^dYqaWb9A0vB;HU;TCH$g7WZ<K5HAU5&k@5jYapDI=!i*r%&N2G9;A=X6?XG!J^0B3E^`t$ShAorkwH{fE^?hWIMgS3y(}5@7Z4)KTw$v3iJ$oP<+`L!$*N_6U`Nh^em*DcbpXYXCL1sg;ZM6`TF)!c!9*LL8Qp}W%oW)$%GhkY%)i2wP*RYVycR(~dB8zc&)<Ce*y=)$h39$|r2WymBgDy^PIj;!!tqYUV6pM6i@-lpQKW8AFNf^M`GlhJVH^hO|1%MAJ9rMqm(keRZ{$j>M~cWTk&i?LzR5~Uw5ln|76^;GrgF$)0e}<rBS@d0W3Mv{Uw9yOAsscALg5@x-Kaf)Y`Wg7Y&Gq7dld$~@O-A8UHR>W8#`I>dKI+du@kKOsku-P(=zg!3=W#%1uXLJr)t2_OsYQSS4YSgcvEZt&S?)ZPsWJb5Y`WUV1(t108X4XearIjI$D_^q8L8-H6>SP(%zsB(3v}N*d5@|e>uOdi^E>GDCNN_mD6><%TZ-}z`P}JsZ?^IF0dJU67O^$8-+{zF>(?U9S0-2=y9XF?sFJ__kxc9Xo#@Yl^!7%ZR{HgmkvbW*M2J<(oBqc;*<!OQAB6#i8oKf5-)w`2~J#mTeZg%LPhT;uRX&>nZ0xNPxL!X_9W<TGb+wUqrP2}Y$&cTpA1+DEWDM>*gpm|fB8hwWCSR6;)0+>rMOGdIUqmg&H@?G3@CHZETUR%<+M%3m@tIoY_+SlN31tM+Ja3+gr{oLUo8=l1a(fF#gx~vv!ih51|kmjdq^>^vfcgDNgyqzX<$3vZQ%d|m8LzrxX^7qVgXN{yb#^ho-Z>PQG9Os(o71Yx-|i5rf|s4_V3r*u+>~6osQ@l?w_cG?B~F|aD;E576V0$SFig8U)C_%gOQ>%Bw2lb2$g{G6^1*(C`#^zvA1=SajI<#!r-C~OZ9;OdGa`wodZi}^h#0p9WU^fk1b~$(xHc2=cUL5wD0U(VYs#6xms|b%uE|rxN**aDT(8qxWO8#;0fD-_J)j|p-CkX2R3UVj4aE{!-|O~pQ*vv&zKQlIy_X!`()|NOCK4AuZnf;T878>euIp+0)tR%gS^r+XqpVQ@eC?Z)fIUZ1hDWstgti^Oy?<abHYO!c_+1!cL>n=p+NwxumbfQ9IjvpzQWFOIZem%e`=mzlRP&DrpO3lHNf$<Dgo!1a7Bkn>n&VY6X3?v%(Tfah?bmqPE{<F&ywJXWq5XqTrg3LHDIm{lFQM+D@tgHJNm8yp^9^9Hr@KPVkNR)W5Y9b|HM03I-WPzD|;72Or6Q}bP>NpKXT(c3ON+rqry9v5#}`bpIdm_;d*X$_Ztk=pA8MRn%@taQGUH_j@ud6vRB&5@$FGKP(>k<MWWh&&9V5ytj-3%ylz?s%`CGAGPKDws=<0f@x7ln;<<I5ht=3ke4>k1%fz5qMfFf|s;DhsbVB|xpb8P8&m;*pMU~?>Ne9PGtIGkWTZ1!Zl}p-@6*w%G!qlXgN!v;bn;hJtjwUa;|Cnq(bNzfE&XUybqOGDH%t8zzP|kOoBGVmZB*(p(n*qn=VOFImwjxr)UN!iq#tAy4HGeC%deU;vBp5i_eT&Xz%WWeqy?06azL^N&pXUxV(a4mb{nd>_|7!28Nkbqt+!#)DsOSo15T&BrmRHM(oxn`BsN_WD&Tg*-VcC^r8kXoZZ{yu%4TwnS**~46Wy&o<$;jU53ZGaVXM;^JTxdkw`{1q^7$A&~8oIO;9H#3$!NZgO8op(v)DiX~g_1+INlH@RvvB>uX)X%rO?{^?p#(sq4`^2A&*{LqI&%6QUOKR$E(+(_fSy7nkTC~RL7~yI9dy9#c{~vZ%Jmoyb=y#ED>1$BCD82LsS9*dJ_~~wG`n1qjetu@@G!t;`<_X5-os_mhaCy}_t2~w?!58z^(%jF=YT5prbFFy%+k!^jVKvOJ6d|>+$}5IA4v=32{jxgCnUKFrwc4_ns)&!wCv2lwuJ$4=tKe+d?d_QKSaGfQmPnkZ9on7C9+wEa;pM&BstCf<BKVN(nRdola+?Shei{hk6b1p-e+X`ePT2``%Z*-lzh`&MCF(Hp$z93Bg}m!$}@06-lv3;<DoYL4f-;{Cx{0mKIB6dXwJ(0zI(eZljCvSK<K_8V#|-a#Kvw6kt;H*p;!^`6f%}*o*{3c@Q`EW6NfEVXPc&M9;)yat2NSNON&mdb|(eX{VeR=ie{yP0H7afE3hG1EC42(AU$hzqcxn=9pT?vz|Cn{<D}kY?2W*Tg>8p#KDBt)zr(*CQXnq_b6y5kv*SWA_eB}1N^}Q(iNw%PN@Heh^qEz<64-ia4g;W#pnodbKJd_&h3OxK4^8mDw|v!V`DJ^Lx+1U5<xs4H1pmSDvd9gm9J;OYD%<Ob-h{wFCR9IrJhdsKJ1MkR$xbproQSWEcLqFCzl@Gy=z;_?vU%DJzomsu^5vG(7n7|8dW3pbxOrXA6=Bsg4QQ$}5^0r>Ag@C9M)$+qJ}BG!O7j?!m@p`#xpx_qMjA@h6@&B;61};lkoQ($BY-$vgu`!=OXa~>Shzbu*Ig(^uy9LS-Vtf))E$tz=e6PZs6!hXaZsR?bvw{_#fiWtcq_IDp0W3mct*nRyOI+~CRtQCG)uQ5xBP%R@o=I_iMgTnrcG#JuPs#>kL78{4X6Q|HJhWN<QO`&oxcC)E~quV9G04g9N}o=sMu05bu)E0;~eEc)pC91gRt?|EA01BeFG-3dCY@dmj*?Kgo4FD9a?Lq^uY)>EHg=3a&icC-rvi!#K`S`6(`TfkEWQ*L{yS1IRWjr1_ZfTPMq&7);T1`w{pEc%E62fiU-l@Aj3(K3l-3;k_3(tB0lhYprcS)*w>IeE*bT!or^AZ4GHs+af~XPhHLjq3Z#-iL;^yNNz3sdwqBpky{R_?VN_I~S})27S+RXB?^t8*wf$%g{m~N1^}TObSag8^H84Hy-88V~*}<<zqYOqb^{fItZWUtvMjd+5lkc6PZbrmKnz0CCz}HPFU2{!HXkwXvhc?*|N2skhaDdVm1%0yk;qI5mQ>u3E;hG1;@b!o_AnfBogomTM^tBW6{OZN+3DHA*HHme%uTRJ(HmnNQd<a_PzWi44*^cUFvhIhH(&NY=z9hDLg*1iqy(g5p^IDRK+!|s5ML=A{WAymyViI;YK_N-}?LJ*GLfR%j{Af!R$g>A8Z+#`fi|NpVEo##ft~=I_l}};}Y7W6a%1{X?ai7w|<%MzMMBi!1WsoeK`j`cietYp&Uvy+$Y=+odvWyYFcxeqRZq_Lp+zEvsWQN_MSfvfqgfzaOh6@?Zn+%1eryEo}4wgw0>$VH&FAw~VF|yJE{upO4V0A$ag7_0)z8vEzxgFtS2b`Ys!cTE;gXX}9Xg&(FZWyNHEc+O605)UbP>LXn?K?Xyx%pRlFaRqTmT@Azhlnr5dbdgPnQ4nA<-cIpj&cP+_S7><^a+i)eIi<NMw7<@<h>p$1K*hK$MuUWn=7u4vYb>X%8UO<$%-Ou{p6WSglKk=BNd?`E$H?y;xhtRK8DMzVU!KB+Ya%B=NaoPDe2t9?JjeI2M49apAT#OA>RTE;w$b}e~WKD{WFwby($KB0@sm{KmbIB7&v)4&OU2(^kI24M8|p83G@9aX6F;rUW}gupuOWf#*|@Wtf~O7ufEEb*}PP+9kc9@)_^oh)Ms<FtE|L0vCET#iw<5FlEyjqu=3%gh9NSROGpoku2-_0BRrf&D-B}L@Wg*?Z2I<xVg6iYo$z>^t|+Pw{Kx<W!uZ&eQ7XolCC_JmvBuqJ6rFAosnAJ`S%g-hJx%^D_&(u+aid3XuR(>TyS2dd(2}I9bL1-IJO<A6QkUY28HE(*%Zb4Gmh@F@3d4DsnABsCW#R79!j+&b;ZlH#K^0_Z;aFwK)1I#K2{B2Z(+SnjqMEh&fLe+O8Qv_2KHn+fsWDLuAcl*xKo`y|uv8a2#+FlV_sptgtTEq)GO6A}Z;KKf>siGq9T9$nldD{h7BZQ3;n8j3sLIMqhypoIzw)3(?X!|)Eg{m(^)^z;-j^6*+K_~%SAp*s5}E>!*R(+=s}jwv0NTKf?nWr6rAD&n2Cv$3y7Fy>szKCj@O-BKMllzgkP9i8z{suwT;^`7LK+JWctoIf{)u*d4NAYMZ}gggKz&}mT}9?l;8Z8gvaCp{U@nE6pa9^Ht3Is8g^&u3()D`EZ5ueF>3)9|J$k9_hm!d#C8TBt6o_y-w<RnFBx|c*;!PeenuF_(7DPlRK$WQ4Z$?W>o57jQ9^FNElIe~f%i7bMCC33c6*04c<pLDEC7k*I&=q-Kniy92g*nZ&p<rRv@m&z36Xn&SIz1J|<lxQN00uZ2Pd5ibuW`jQGZ<2c6zb6CXcwPz+Iy|22rO>nBP@sq9^gK!K9TziTzf--98Z&)RSvXrBcjh4YvOutpPgJf58Ykpl=Rdez2`-sn`aCo!9Nj0?uA{+d;GL<p|up7v-{Q8*2Fy|LA9ONr$Z#hdcHZ(;t62fXFXhfj#Y}xbstxjJ@kkLI9a?)=)|;*MzL5wBnzuzh5lRPk$|=1Eey)Q>d$(wMVS||Q~efM;W7V!S(q4wH`_2WAu(c9N(6`UR-x?u?=Oks!#4KH74^>rReSqdG}I=?2$(-D2cHutF}^_u)<F&jyL5rClY_3MZQ~+w$d?+6C#_Ju)-1Ve7x<oEUH@KWrxRwz6ZP&nTHIly(lbtvbb$EXi{=Zq))JO8hEIT*=n8raKy6(-vfAp52qW7O#5(VQGYqd6rKd=T+@huAVtGgu7f(?NU9{&6yDZ~|ACOFg99Tj0O(`HZGI=?XkC_X{Zw&bRS``_V-S#`9LbvJxBbH)jZOCp{tm=}a<^a=X#30v2!(L!&d;HX9;K#$2Oa5U@jtMtzen%!1A@+sH^sJq08ayLR_{gy*lB9{H0FL`%sl)7|D04U6j{<A<MfYhr1CS(5pg8R;JDK)CObrFNo^-ZxEDza_WLHi))ioD1j&13RYJqRYY>nEIB$Pc-_Ov}VzeU<0Zi1suqa;@6kcCkr^D<l0^)qZNdSI=}7mi`=vsQl>Kd!3mKIdWIkuZTEjbtj@-yD~R*Ges#qDuj&IM1>T9^5rugv1CVLsU`d^b}1n$kZB=>nbZ!ibxegnL|zmFb&?(If#u$G=}j9HOC#)7?Rk8$u?a~8Wa@y;O^SRe596a$=MSP%D^@^mCvK!=vsjUPPa+%61z#`hU-gN)v^90C+>ka=To;S&K`Ur7H%pU8i*IJr}z!S%*o~d2T0s3h7cVF;r<q<%=kR4V~eXU60Pa>X9K~3HV8)n9vp~JE#amyHW1<6UCgmeU%x0B#H}d;37Kg9<m#2O0!m7R(BqPBuGwXXV=%K@j?mPkFyH*8qV7(Br^Rd_tZ0{)ZgjwVt`;7o#TEEdvqxMJo~QIW5?PPZO`vlOIIHeVn1$~oy80*|Va@`QK4eJeJEV=Frxtn^ywp#YEP(kSHid9wC~B=r7e@JHn!mnMXfB-j@Bc1Dfe6T}G~W6e;hcAB!z9vWih*au6f|cc!oX?@dDYZ0BwH?EPE_#Y77I;GDHM*`skenr4^n1?k=jw1T9^r)*RIg1bo#<MRN25+(RpBan`ne=@;U2xIP}Oob!pd46@N92u)&<cVVm5R^xzHe@1pis_1E>6wbE4d+3&Nh^u!C;@b0ZNG_d{CW?I1TZx)qnsISck*3n$M2%uK#%?+b|@2;DLyLZ{GbOmHkvQh1GfKbgfj>yzCqboPEgAy|?YMjvN83{EgIU5bJTJd=mMqcN|<dK^~r&9KT@{DO2m<SOwfj@E(yyWm8o`2hJhHdDe>r@#12Bi7Np-=xOo5Aj+3JOi$8Z4qe06+r4VE(TDB>u0Df)?&#WII{~;-d#e93&7<y8hf5_fI&<?-!{|)5NUMo1?KyXNdFD1aN?HG7)@RbIGquV)G+7e<|@)H+x?(BWXWGr)gd)4q_b(Tn8)F$*Dpqsc;Kv09oJ4NS-L7rVV<<?EAUI<{{<=Up89>%TgC^LwIZVvbPmnxkE6IW+l(Ofd(4<H|iQ^CVESC%u6Kb(ORyN&PAA385Np4wqqlvWOuY%!-&Y4L$gWQb<RzrlONE_&Hnf^GQZ0Nl+o}V+q*5k&mEZ!{jK{zUMB;?kdl}vAuMDup1>`MbTPU*X1PytpZ=V0^^SUK^c+|MiW5xO!CT=IB?510S-+oHWMiKx`}$HgCE}c&1_%!%jAMYFoBvkCHqKC$=m_3YOr85!FOlWtqLMyF(u+<&rTOj8q;4PMMBc)zlcQL~F^$VnS<DYGWVjTn1u6{bR#5T%#C7OxJ5eP@+l!-Vi9mRWWc#q04z23*NT<PfAKNg|<SWGsaNr_~U&?U6gH=(Uip~sk!Kd(yQxV|<fAPz*O)*%LWSC76+@kN~DZWv#pk3Kk25S|*B#P3<lcKLlRzzK#MCwPI^kdp6o^M#I^_R)G@Kv<$mGqcnTO?%%3#_vatXL>1t+tt%N*+B(Io}fzO1j_xb<HC8&tJ6DKWKjda&NMV04E{k-Wq?F&H^5+3;6s0_p}`ON8Zbux7ODd;fk8~mYiXf9~jOWQhG1IRV#klCX%cE4d-|?5%2t&=-XLS19^imRk9t4?UhV@)5b5N+{WO1Tmwq^)GI^qOopfpERsb7Nsc?dChGC&@jWs#^^3Zi0<XXerlo4!SYw?Ln49p8^?Wt$CrSvrH*MM}sj@dAIdwl67KaCm3IV7BtOCmdyiZ+gmehl+mBq*r!56)%dQLMORX3>xQM>5UNm`39mMM8hFsBO1blKN<cm27hvD>9vOY5M%1p$yYTE4XCU50bv$PV1X>ETq6rj3KmW}4CdORYjw0c}LPEC=qcIVS}UjLL%MIGhF;4jBY!4>Alk6N_b9HZK6^TVVjw^Y&O;6lEMdz_4(cR47Y17juI`EA58cs7XJDjatw)E3>FfCTbX6TxlX229rU=?QujiMXU;gVK!r{oUGVgH<UhEv!Oovk+5J<F+)!J`*#q==Kbwo2i>_CGc2rLw^F)y{~j}2ynj1d;_`d!kK&?RkCUc!lN9N4E77-kU+k9s7D=SIWi6BF^84LiT>0K{TRw`6QDUk5zLiko!ivNz{+fdgPAINdLU&1w>(avPz!5Gbu9QHB?;Cb(zZLh|y@^CxB$S7giiF)V{_<~o&q8tcPsV<h{a%T`>?{+P5(oMF3!C3xZ0Eh)la@qTp-3FM;%kxY^Omq<OUrY373o@h_sr{dxAl81N+>Uhl(jthmDg~gb6J5AN?yPB9)Gv5NTMV<Y_Io1C;usLLXlF!4EOm?B(V~=rN`G^aogD4i|)-=NHRHMWM{WdvLx#oWrAU0QJ#~$otg_035BtGU^-xhqzO@N$TF5Xf~9Y*73o7pT4_z`L*rX0t*TBFW2(Ej(Z;osO_ee@P0vf|wCgoiC?aFqGoIG#hRrc=a9WdG43)mt%r!HY3<#+~7Yy>*MT=ZahsC}>5wAgDR5X~N&6GN)SuvZ~tY8|EL3x{)sQ4rZi4(0>69Z$8i2}!L0}w!@Ykgybs<e4d&_$c#Nb}Nl3KR_ElLCc)by>c1b72wZ=51sM<gzl;S{6$!G8hO%CrFDxL=^)PRY#}U$9M3(Z2xyGdT(Cn+M0Rrv2WC@bl#C^=$M-Jup$X=n)|6h2C_n+p9les_Ml(_hUw=seKeLfMqQtD&6p;k69eh8B5P(!L4<uxFR;$8smHa=7~i+vt@PdR&-L@@Shpeb8I+-VooPI(YbsO|6kEf@&~4?SFijoxZ4Vnzj0}gv*=#5<9FBWj@>hIJvD*~v&5tkOV#V{u4cqrZ4r#l;Ab}N{!2Wvd%qQc{IfSzo19cN6n}P|;Rp1vvE)b{-#*75F*{W%}cTcG+mamHHB^DMI6m#u`R#m}b)-WSnu_7wCM|)Ha5oyxyqa?cK@iYY!*b_afl3w1)(r)KG9*=~fXsDy+hf<$KweH<kF)uYeYhx=5M#<JJGFs@h&RRTKM9xX3g?q2~7>kMzwuybWeiRiOTBf4h<!=m)nZ&|q63;t6^qzFRK~pWsk~@^L3e-=O>hu=J6Y0__qBbg>IvAy_0)0oMCyFuk>E@Mgs!Bb!*P5X>ohDdOnogt?)vTLy&r)`~Ky9i6P*W8>=G?e)?->>@ii2t!WjZUy@q$fr&DVd=qy{P@nKrCAHW#j1pr_P7JGRVNRmBMNsp@v0x{xAFo$33<MMTx3Qf(I#`^=4p1A#-MrAs*`;Am3%+#(w@QqZ(MOVa+xsHzFX;j{)15fUmaI8<10XwA*fTYq1`2OIM@<_X>07*q<t(S3>|&`t;1@|&84fcOYa-(RRXwiM%wqE=_0sMYA&TWdN`BV7Of-w_g1b8Iq(yuEov*?OVAbz;&-W(nEIL@9*{3DOd7eD3wSw{Zca|GT>)L8r4|^8Dy;&rYW&A2&&TvcOkQNz%oVMp7h69#5qCm>&~N=uA_ZlLgCSvBcL=dz9+fCbhJ|5sV09WAX63@!JLM;lYKCVvG~fq>RmGBY8$z%j=!)PN%a$ZEQ%|RAcIp?JI}86l^9$bDAIO9vU#AIW^eyu(2{i5Dhe7K{}v-1z7+C9yH(qb4?_WDUkq~64t{;)c^nuN{IRUG3Iq*j2~4aM*W%dyBGptN^sv{LCSKzK!FVCy1xiS#6;1tNa(`q)hzY_7?gFj)Ph-X!(J1(W8}9(r%=70bmkGO2oS0dKN$Bl`s!$`)=Nmd#bm-!90spR+1>m#<YJ^MBxMiQ3-*HC8jZ)dO-MAsmc^!Gt0{|)jwWfuRdI(k__HbrkOZ5MSfJ%gwW^pccN3=o5+2K`i0T<90`icEkN{2KDndeHwKJ%*PG?E4Smg}UDQ3>V;Ra}+lzR=blsqDtHD}q5NkG<@fguBJNc%W8I5wWe-iAnQRm;5bn<u~m`~0%82H4=Yjz*5`%}H&bZ()3@BCqS6oT#;H+SygNB)Q=upM~q1g`uFeJPN#VL}8-nd}GZ}$R{SQ?{qrf+`35T`=>_sj*h9lisWBfd{rPw9LyO-RfDpFr4>u#gGlb=X0!3=x&-O3WeB^Wd&k$0ncsSI^%Z6RW0vtf2i<cIzB}h$g#8+_<c&&gObikejF^3Ot29iu4uwc{%<7}Pd_DH@^NAW)y95c&@h)bMkZL>s@<V^Q{<(_^*$+q{2!R9CCn8Ccmc)`Y(ghp{oroiv%a=mn0T2iPC|n{65Xd9}DMT%3F7u<ao=b`9h|=ogLe0#ilvR)gQ5U*Yv%w>wv4;6^(Mh66F98flivt%}>)}D-fiyi>7VlHGE)G7pQOaTzwaet;ba*&3y7cA3F6s`nw%L0bYi6)&whpW!A|?hSO`VU4DKajePGxzNVq$L0(1kfM+5^)x19Q!4is|aDm_}DGR_WTDU_!OuQ*-3)(fLW}{;_)<ziXE9#op(dT{8bV=a8MdUw-Tuess^h7Z=9mu+U+D{`$T3U-yt7_cQ;K@A$RLeoj9B^UII!(LLzz{eHi6$;)pw#9_PUs1W%@2V?yBnjQDMzg+xce}vmFpSRsRzkBTGvgLk^-qAt$4?fBLcpb}bCnfhjUI+yGHwTd}vU9K7`+dvq_YOV@;X8*C?(@ceFv@lKqU7f|GCRi&xiNh1q<ap^_`6STOK-?g%E-PPLZPLD51$ug!aquXFJm|Fggm;B3qmJ(-#<#}@I7!){=0<x`|?3%F84vlVBO>BpvSlvHZ${*@65j2c4|7}gFf=#z25l1@sk(}?%md@4fS}MOd=8}3<89PjRzYKA`BXV!Wc|zDn{c(q;mrZMm`mhcXTX`kjF+tMjxQz`VY7uJPIZ>PiAVMAmbMeCfp^i7?n;ZO-!hZE5`RRA~8|=Ve^550V@xNx7<9c(TvzfF^q~}%C<$)Yo-!i9jl|lOc*wy8j?;C8bpK!%UwU#<r-2Rgco$ru=TC?Wsd*0L(bdt3zD{I<{P^w+Fq5FkzDhfEC_4kL5$1EDS@&gP~uVt$x2Bjf%fc3K()H}{{7q?TYe|_YWa6$W?Z#F0L1iIi+~D(;WJ6{@#FYjFG=LM(8c(_?jW60U{55)qs1Mjt13g?zvNNex_2Lvx>r@&6$jTYx<?S@_0WZ248b_U^pRm`<8*BD#!q^}c&n*iOLt`$<L1Vx+SlvqT_r(rm_O<jqO*C(R!#6>oeu+JAC1XVf!G8|9*Y30A0p-azne{XW`}oLFWM;LaMp#x;VeYv85o5-i9%zGKu9U!Lg(QdV-Mq{lBo1IS+<e@1fT%pU;rE-k_n{oXe<)RvM^7?JtTsNQ%cSSX|X~`7DFnCg&1)F8Uq-BfdLqqO#@Zpod@=M0g>MjExNJ(6G|uD;RbwQUY1=6aFvbuF9#3pZnUt*6{RFADR-CEQrUZ6Nv!P5ZdBqglopa2cpp=XlBxzMisDVejJb625!-%}^GKF;wv_=IB9v7HZ7E!tSxA*M;b}j41G|Lf740Xanq9#784nhy)`tja0Ho??p=gV$cNa&+8C1zjMYx49wBlJ0)DUK9;dsSqthboZn-HoOfZ3l>7jLJPRu61<cv6Hd2mQ-?8RIjrq}JyI2?bYi=S7U%cxj*iwm~b}(%YR?2~>j)0XiiTT8k$-21w~)3L<ICmy1B+biP_>8#Af9v&;$~gK5jv*hv`Hz5;d<qr5E*X}87QrM5!zqXY}u>bm>P*auel`)7QFF>ap|iG(LgN4v3m8M0ZJrc36_M-sY~p2?^E!+T}(8AKwY0On`$)x><{P;maZLPdem#i}G7uy5TyQwH-yO=Lu0naP5B9XI!_vcG+b`RDrzkU2+nUU6ko(K)Wu#k!*E#J`^iVJ-jhcXl8^d0iX|zj5vGOB{m0jtx`BH^WNyi@;>O3gB@knnZ6DB(-Fs84$#z?}#ey?42Th#CTh+@sBE8rTNtxKSCC)9JK)|JQzs$Yk!ebn>p%>M2j5$RN*Do-|u$##K=mH<ugF?3!MhNr{Fr@_a7Lo`{6C8sQvM_3{f1EN=5k7*)`#fs!Tt6AB|!BQ-x2QcbrO<fb+Oh@>%;;rQc8-aMXoIP1A?(T&_c5`Yg6ETT}`0$>TWie%Gffu#s%yyXn#4%DqN+nK-~3ghcmygmvA7W~CM-LZDoFT7Kf>Eq~QmmKeaiY!H8W@b7@<gm79_yCPK&d4eZ8wov5+8DZ&-%%y%E{U_Spo(O}oYN6;23y&4)nY@0joEk`*_}hN2RSG?>^hmP<f636UR4s_mlt7+QLMgV_0QvgeJn<f+4ggK4^7=l3lTDpx;uw#F!Q<T?x1ag#_~l*mJcE_VdN9Q*4ZbW@c%%K<&P8Qa+@94Z*oQz_tBtMfi8m4{vVQfd({bGrK5T3N;(H?0n_Ak_|JdpGzB_n>mRw{~VFKg;)EmxbU6e#&6R1x>GMB~7Psxs9&Vu!~h<Cv=eq~f5Ki5SWQ)0WYf55l1jrmZ2aciBb#J)i}=w=e!9K9&aL4m~`X`@g}<Avtzhk>@gTAz3UeY}tGV~)W|Y7k|(hqlsCU0e8jO1X=Y>EwzZ>k)wi^&bFXz!xLXUZO8u1}qU6;hWPU9P4WXU-U(N*TvXr-tfr;rmRWCNdHarjXt%7nQV>HL(TnEW0sv<309a}N<%DFik2()Nc2;o>7TQ0JzeTpC?KL?k9V`(`TY{2<=w(Y2N-`CTdB|=3k}{qpMy{bF+{QY;g`)6w89QD^+40iR4nLZ<2|EuYM$SrCtKSu(;6dMACu|22R?uj<lPxWQrO~^eWtqOb}Vis_>-`YY^mijiWl%J0LGfJzIuRNyhLhK%#~)OEJt8>&0JoCvLVgXzfz8xr3v}3gwxIMUA5fb$ql}iG{rG`7MVjDZQNayg7AY*qmd>;sNPkd$a+ciUnSkeq$1Bn8~}J&o@$)+RuQQpfCejVer0Qv>2h1rg=FQSG%=$w8g<6SyVME`wx=_j#V<DyF&tB2+jRyEJ94WSZ)tBKu&)=*AZfnG(Y2Fd)+iG=p;QH47=4n+j&e5rl~9V8Ov2MYyR<)@FoKOJ%$2x;CD%0>oBR2})+RfM$8YYm(99Y`ZJ=q^K#>$c)~yTr6Q8s37{CZqrCpGSkpceHcl*qXlD#ep()|Z437X8~)OSg^@ntFqRDYBZI_;7w0sR^h{U7y!1ZV<JeuQ`u<qV2nLvKMg!W+O(J5iqRZ4r$ip%)T9Ou2ICsfW%tpk6=)W9NvrAM$OWUnxn7d|LOew==mo=IVcce3`&v``4T$*mXpC6YT-FMexFj=<w6o2@wFqw&7lBG9K7Nmdj#w2H&yD$*={?PZSn;Vd0?Uu!Ijn>&%bQPW(|tH?;Z~Bzp?Z3Jsk&j`+NwGp);dDc_pP2)w9SUW{mwo18<S^EZT;?f$@v$?Pr{CeZZ%COog8$$10K6Gpl^7-=EHWl?EGrOcfWT81n?fgM#Ye*n}Db#ys^q6O^Ic7}S#B3QK_ZTdJU2x#;IqdQiXKHqhwM!z0RGjiqMkys^I_V07|L)mQz`RCv_^RF|#Bl?MCJvUPbxI(NJXuLaD>iMGK#Pd3j4^U&Xu9%g+=W8&YN;yJ58(D1U8GIC{@IlhXcGo-n7ktE>f%e{BeoL^j8XrNqA0Ys12XE>CnW8JaKTLb237QOC(y_Je$UPlf9hs%t6<&hU)BTS7E0iKJXoSQtTu%YD<e=@_9cpZadFAB>RTJ`fr%~st`w@Sn8;|^4>pOCU3yCn5qfIkl9|nU;dISHPxAu{yryfMo{3P{SwXC^@gad84wxT8qJHA@5N0pZQxAjUdCr14(^TbieD7Cpe#rmozV-{kSuCx8$;xl>&X(gK?r-~N$(Q=oiG^Mlj&#MbcR^E52O!V+qx-d4uNhbQc<2z|&PM+b66p|`3zrfkjD*+VV^z(cH6rJd@J5tL!pFmO~rnzb(Ter<g$V;=-cxPX0BRhZJCi2a5H_0vi)VnZG;9}Bf0K~A3h1;^js7$mG8peNt=U!fwl;>V-3TBL<r8L+9wfOU2@C8)~qgLDtS5RsJ3Z+nV?6d*hZ6ovH8bl9!um*nxGX~8kvEz~0&czsOf$~Ug_faKeU*ye5$Jt&~C<0V>LU%2<<s?20Ey?5P4DhQ!r4x#1{appf3tjBi;%u6t+`hquHB6R?bU0iAKl(5vr88X&hBXS|g@EDO?JEW(K+1jkZmg#sUJ!var|yU#2vV4xTf39`Lb;6qmO!T#Rv*PhN=@CcLT6jk-h;$!OQKRs?m2_qRX<rd-!9;8eON_Fz;NjBJj9jaCv0-El1C@Cwh51XaC%ap(IBJ@$y3lhl^z49vKnpeS6!)bZow^T43ya*{x^FMN5mOhzovH^A)!j&!%t<4)0%M<_qg%d+UKp@0Q>!%m>VaT-fF}RfUw+WNyhf~jvy-*D^D!}(lB{?(-3XE7@dS=K@@8C6dpme;?3wg1dyK^T%1bHvvU%Mb3zy6B0+l?HcR*2tbUcDzfE22w<@*K@x`&yE-2@bS|Cj}w76)z0~0`siw0IbOG5Sn^O9NNKGsuH3v=y!@MF>IFBEh~71ZhZTe&G9R1K{UuRz)N26sNC>I^IMQ>G~{5+GjS%&2*SI9jCFD@&!#3dCyj4Bl<xB_t^$l8sC{c@o(7Wnfbp!Vo8wS)&ZwNiRLQ$CFLv1y^8iI}7aey;w?Ot^ou@Bs?~(p!EN>(4rnJ$r&eQ?rUWwCN>qXH&2ErDSdKZTzaO3CVM>yd|7<u6%Bp}_4YwPBhtKAggRHwQd*e5kV~(5Lx+-P<C@}IzaGWwGHKQuH{*JN(lDyMYM5$yfx3fBrSZ<xooi`=^RrgS{(HfzM<2|n3cxk{bif^h9!g)G2S~(y!71m?SRFL92}xP0dr3=F8TpC`DZ2-k;W!q2hM8dyR7(SmhY3cgi~PaDM5zn`+@UX(fiNWg2P@$(dm#CwlDsx7K4&uuh>17Gc0`TkJhvOoi<q6-PIY15PPcEx)l8<&x;f2+4kT;DW4AsV#)sRQAzqEPA!bN=8cf&40o|Juk+_ggQ3%UNU=ciAp2*JACJUjGm$F!a=&#+}a<piS?y9Bp_Lwj<Z6KT<!7;(I-3>}NiyH?i5xY~~&nJ7)%`bpHO$nytq<`VII8FN+kf7lEXb+VV!x4#H2_&Kwfl!B`O#jiP2~{^97~+mYSD>_CY|ntno;0FDrpph(FEai4D}DX~(&K%$cien0iTg}}ysz9N;p2VHe)2vdN_n4X;QyrFQ-uTlrnDBUy>;mcMaV#X!ouZ8Y2@z{zcO)Hk|-}X2p~9p=7XzS<C-)?RqztclnD!6>rgT#DWqHBvMa`CSxnuEI}Py8kDgL+X7-=XnYm^>s8sz(#~Mfm$Pfi7wpLa%XY-(Tculg-^1)%Z7w$`nZgZ}XZunPEB3gKbYG(zV$!Q|*b0*b((A@^Cfv7MIZQ@+Zr>@<BAqo3L^j>~A#;4#JV`m5594W*|WzBql-%53_n5}+ZC7lF|)Sr<+^Ga_-V(c8<UVk|GDk2+>B0A7-aka+?VBZ8X(`%TvL-D1LTXU&(KHVlzze8r+Z()tDz9_9?WP={f@j_@S8krxqDhQ0wfTsE_I1KM5O1{ZQ(;E_*Zv*aj5m3Y+09~aX#qDsJvQ7FDwmkZ=2*2ar7c`w8o0HmpE;8O>Cm8L_$$85S)$os%B^O#yO9;SO*rYG!Lo;rGbS=y2XC-~#!NT6WTD~EnKot_9Xe@`5`=}*F4L0+77gp!(^J6tGCpr`%^M)+EFVfi~rwI&QNR%{xF4KsW{*_>DH!6+AMZKRPK8E5FDX`(e#fN?dB4`o;^2gF}rl!#<0_Y@k-oigh^oB6n6gNV;*=v!x`5#ReUdN8>1dpRSU?m4Ez=0NEODK)Kl@DwnD7YjF=_s3T?n@!m>~KXlUbPA{go?Zm=T3cvGW+VxsIi|oV5LeI%v&;rDimy41Rq&3u|6GhyupJ!$J@O;n{wd|Js@HYK!>s^+B8~5XxC>fjx`(uZ_7OK4>6Jx2$w8xBhXz;OLM3Z5C#O26~zXlpUK|w0$ut_{Z`<FZ^n*@4(JEU+lQLN>purjoB29fDPUq&75)MY8*0ZWYY^#g+nPwYQ*JZZ)ke}+t_oHE1R}zob@)Vs_F*k6!VoG8DZ<58xB>l2T0fbk4O7SaXTs15NiNf_vru?T!F;UY)_@(`CzS|-=(JG<mU!$1yNQfk$tg%*qE@+&FA09zqx<Nq`;m{BX4=3Ra&erRjzFg7kP#USYYp<s119>hm>~3{{hQnY-*=^O7`bgFghNPxSr8^HPO7%j0+3TM+3czZUYc!1sRK51$nMzJlAyXD+K_;(0`NBE2|7_TJMovq4bTYP`}A*?+(s&r(y&Y)%Is=Cjxz{PlK1UDwCseLpy3&KLkkOfI_Liw>g^V81i?x{QDd2iY&nX15i?O{<bKrR$Yexn=XEPsoCg5NykN;Hp{SsT{ER%QdOS>--ev?I(y(uAe}0(H3#MSLOT(>8>paUECWv==b@9c!M3rq8()v+Xo+yE?fu1=-%Th4!r8Ut_h`B4MWHGqT@L=Y#Y2gj8a|O`d=i2O-n}TFlj-aiX(V8suh7Eccc>hSQpPyt%Y~mSUe;{)%KbQwa?R#;F-$zbe2Tle{{-8xSWfTJ$X>_M4?0Xy<KLZ06LM2!?W&S<Qo@$n*!kqc4>~O0Hd+7D-gI&aj@XDxH?JDGaN69*@7}lk<)YzI)w6<`=!=OAvH<&TE;sim36xC+-%;cHfYvuMqGrLCu^HF%DGC}o$@{!q_;f+`)5z`@bjFXK)q%+g<cK}LlFSfZ^Y#LHjTcAGfB6UrK-Jn;cm)pti-nQlEjRpWw#;yo&?8ZLUy<Y2=9%VP@k;8*~8%NAqfYPn(?iZ1K5p?}#Nf3}F9&*YSwtIFCvvxPzeWw5<Pm$Kpc0O)kX|b{u30KN=e8qcB7Kw4Snf}J~gwVCiy2P@%oaiih01w`6xUWXL06Zq({iI|!&*62X&-PZ7@!_9T!j)*>;$jIgqxluu(jrfh<11+!-ix}!0J_g4T}45K8LG=+8^&92=b(C?AGv;WD`-4EUf9FpPq>h6S_gvs2@fPP$&{2-C0SnI>y_0SgQeNT8$}<+uj*57)K3w;X?Iwfv0#pYsAkrM*Z|2?&`fBDtyYnOsCRWV;(>rb(bHGx%~_23-_&<j8G#hR-!B>}rg87}3>6B|+b&P_#FTq$l?S8gVWgf+H^KH%y?w~qkhG%mXi&`?mk9&y_9X9EiZr+_gMKrQEI=@kKP)#<e1;xv)e&be|H=ksix`OVrX}ish+H{H+Gpiv1ah%dgqkNqjGnpj{Ypr=4;`%lHpuc9Z!z)O*=oxt)>dBqlM>{IP8(DD>Kv=QU|(@|sctdX;IG8FD+>q!S^YiSTLZ5_9-tWpKp31cQ7icpFZq<solY{=_)7k22N<6JW>?B09~h>gmHIly&HmkFHDy`5XiY1G_cS9)NeAp8a77{w0LR!5yh;Y4IqRQItNUOkG*E&zd^_O_@m=k}LcE<S<OM!cS(6{EI^+sZZu7kw-X#-Ixdzz81)}PD0Gq{CZbujIDi4|Q466D2tt+J2KLc%0cAM!&OU~Fe*0y_t*y=rLAG~&_U;E!xJqIK|SP9f5K(;h=KAX`c37=In;K?IT>6EDj7zdxN<|zjw%kGEqa2xJwUA_?D=X3!tb*T^aZ<N4A;IQTNU?LdfBy)GCLB8YmetexK-FR9fiT<JC2~Z>hM*&#2^H3phNk2$04wy)ooWcS&EoUtyxY0J%Oi?3`-Dmj5G>Q@R(!p|Fr9Q$6z*<m7cEr{L)zSnfS7z>+nTFnJBH{-?hTTm_=j<c=FA<2qv^2k_ylv?gVz}8vo#83tBTmP3TRs2IP+5MR${j6`X;t44tBUeeH&k$ih2XT}fM-JfVKr3{K*ihLRWyRt`jTVmNt!Ae4e$>-4C=+Vht$%fWE$vx8pQ68KvpgxL3DnZmD9$s<=?#sO=Ka@ntWm$)xh?4>vUyg=1GzQeEbB8TEhwPLQ&bD<VDN}iStC>j#lUcAQWMA^e@o`fN?C(_GLhTHNiWpBSB>*NFs(JGcoq*3>MRJYy7f*EgO~kTa)oVVUy`31gO<;hQiRnx@L~+(PS1tF}PTidWFYgk`3pQ)88AtLW*{P;5ypkdBmH~`FzYW1AFTNntCEyBu!F(B>XRMCYblCRF4k%Z?IHtcq4XM09p?s0*>(`{fh-CEJ&d8$dg^t;HoqwWSkDQiX0dzP=`5P*Bj)*>CiG9d(HepVSI~0PzGt49K+EPjjUpIXOQ%LoA%tWzOZ7kTJb9F4=Tb74q&#TeR{)*eeDTGl1H7#VuCxZ`;=WrCn+|pL^adCMJ`#(1{hRWiv2|0H&r@<rEEg=c{zV)qLG=X-KcJ&M#pF_P@!8!xtmkJWbr2;(5fFTfJ)EC;HX+Ew{8FNUZ3|e5WKT`QI*TIO7bgQmBZ4n!R^*1GsRB`$nJ-4BRlHf;rD+=yg~SCRsAC$STe>b3t7e|jB(DsjqRL+yd>tKLinXL(PFlk<7?4B!IV&?FzauO^JoY*KAa}36SYA(LLjW<T7ZeE>##r%JyG3c4eu<5!)&d|C~sj<u{Fx07RTs9F91Y*1~3bbqF7uN6bwV%4LGrw8EmpwouV#2tR2JzCFq0G6J*9c$jvJdP;jsZ2&U-kUT%4ZZ$#}sye!K>71T~@8_QJzYRiFl&j@|ORo@onlJ{`2mtUI%Cq2x}3Q6q_I%}@4gqW6O^9Lp@7B0t-g8gBh8-+u%IG%*zbQxoHAPC<%E9P-VmpXp;{Chx3St^WSLA0%Ttu9^SWBJH;jEKB`l{PHEUe$IOtWkQl83jfllL^!#Y@P(FA`pt=snA<#d2ur6GG-HPM!Bb4&Bz&e=&n2^vC)%=tbCAUlq$&hl8of{)UV(rK`#w3=$Z7;v0DYAQDSg}&F320MCw|@;#edgvb4Nz+cP-q)}8y%!2#6(8ZCqtiwSprEr>oqMJ_XbrQ4dyz;s_1ZdWZeEJ<af&I&&NIhALgn+j!cV6hAj2Lc;CY5g?zsr|p>j3c^COo~N<1`~}QJyQwH&*Kg@M=T0oS4>J#=n+ByJbttyne^0<{E74lACZ=98o|%AY6_#8!xW{*{CbIumK8@Xg|dN8#mx7{d2}RTPHMFL2%GB1nzGG0!2+GLCvE>WaJ9oR{PDC)Nsesp6{nF#EV{H17|!vS{$@+=)qVu-mav5p!de|&s!POsqsbBn2SZ(0S5#t%M=wlWwW?Gd<JK@o>GuuB2QHm;aWgG3ls>qbNwPQ}?fVoy_9ts?5e0$DnmqZQDF|)5l50|lJ<E`KhEyG3r~(BWk)Twk8-}6W)sg18{at^T%EqZ=oa9v!hjx)8L{$~i0du9|f=aGOBS@uLH4-Qm-7U;TMkDsH^~z-e{sQ%a7m~~SzTi7tEzpzziS8D>m*Q<QRLq07N--zyv|lUb<!_i2&OheE>~pEY>Vfjl`ctE=$8~WCE`}W6lf@Lf1LpovD0_<8n{_83L}vLSk7wJ99(=7b0t;z^O(p~Dqk6IS5yh_^@U}}guVz)@rU2^ooVbWE0MbMgAiW2v6uoekm*dXzoHdSoT1}62UWM{3dgqUDBPETdzD!7bv`=ig48!fg-ew!hAL%qJ71;IUv58}yG@Lzq0Z~3;psQX}@Fa%$jd|MYwJVAZ7Kv^B1Fk+*j$8ygZ3a{Gjc^v80VSa?OBiUdDcR}hx13Z2uU9@_j0Mm)5DHH|NmBp0UE;H&pY4oq;i~dP;_!zR!tIuASpr1V0qDiE1>k_a1IDEqz!l8E=wYy`Xf0FA^M!u*1jzB0_;oVy&ME(7<lYu6lvVbU#f7UZ92OifG8B50O9qDxEK!E*;K!&Mu|7N-krQo<jOgAwjf^Bp(~vPLm2ptM>0*vyp0_~1RmRzujCeqlr;7&kL=yi3yp$v@x#xrE^fU!>UTM6w`aNVHj0*R>>yKh?(!9$q|9ae7pH;-+fue=j+|}w$*ovJMjIV^TwZmWCys1N}UTU4NAc9?(J7MJW;2{sY9ZMk#XI?q*+5!-kzO9v}Ik2TYaKA`(WCw2bo}{_VKeUrx&66S2y%a3sr7}h52AQZcR6{KQCj@D|Q~1{Kah-cGj|3WH6Pb9sU~wlxK$q`BNf2(0MM2?Ps$LTi3{NGmZ*HeA^tpI>j^QwiZP3O8p7$fTLy0fiQTpA@@U#QBq)r@ArJ?xc*=4M;UH3^x>(?G&tW`vyWME-4?QlK}gdi&K;seNB#333Gnh9bjCl{M>xlqUx3W#iVwxXc-=80Q+a{V#e60KiOy)Rp()40vQeil!zb1SfBhf1j%!hOV7(ONtSYBI+p^1!)vVVv>Uf95>(6pu^Re#4XC<{e@}(sEJRC(wLKG`t+^>E4TU&BF8~$**qS?t1LBZ^Fq-ZK{qVMB{&#hwrPG4XJ=f+IRidF3`bfWUY>{71@`eB?*3W^oqPyWRXh1oA{t>E_*RcI@523F^_~SKn+?t!|}=Z<DMT@`Vk!IXQ|Cz)uMp-j3H+l{KZpgaaih25mjYmxQY)X2+MR!BYfZ>%N=<oT%ShTuY+|?i=vLO>b9HqAn-B+Jym04t1qySdDkH$b15kmi@CKp$#P*RY|pf{Azz5Flff42N(S*cLof3=)`6VG0i1B*ctBvLKU%Ig&e^Y2;~rFOA-aI6UtkS_`YE7^+|q3GVM$S@q8eR+>C(8Wgr5~B0_@@)+p#B_%a=gAr=qZX$ud2{{Z*C~RS@?m#B?vz0JV&-bw&<^e^aC0!OUxzI(TZe7a5lrf;IW<`}<I{2!-H%+^rI0B2nQT%XTb^f3-n3D~0RLCRxeYeu>k|K~eAcuIxq6ByWNn$?Zl{e0M~?y~*Yh5L!r@Sh<}5{TabjDST=Ze54VYg0MeEe8muO0VwJO>is!_`3vM&SUYUsmd#`DOx%uGw=jD+hc1!{m7IHs@P!@+$)E%Cf_C@t?b6$XQ>=*w$x+>L)!c~CvF+{R<}{~h3Jx<i>Tt|RCLkCzM{2Oc-rq@@$A2f6D*#jG!dNlZJD_qUgm-{khIB0_Mx%c)r=}nBhSP^!Jj^cA+q^L1NCy*pZ2H#ey$ecJQ6VMAZ0|iny^&d?nqDY`5r7@kBbU01AT7r{J9x8kXy2Xy7j{oYgmR&kgoGv1(jsfZt~0#>#X_7=2R&chnOtuEYyYC{AM*)p6grdGJFPlSPF60|si(sOut@x^1wG9~Iq264%qGFu+KWg>K!e{+J(G!F@_%pkAmyG_YFK1n0P781$E;mK<Htuq#m@~^hOj5Ghf6~(q41VA`bXsMN9+CrjOIX&m#O)60BTCeXq&c^45A04uht66S#jucj+~Ql++l^WELQ?@?BW1ntU&*=C7Fh1%IcMbmj}E8S9%4kG@bYy7A2}wx{t_M10CWi65(R*-?C++%#mdQ-vAnAA{)^k^Hc?qYy>z~&TBQrV8{MXjS2c-3kL^ssk8dgET-G`P-n*V0qWonK=H1gUMVC}LgdxQ#LmjOMKf%>(Mpi+(a~UrFvz1=2HbL*wj{|-qUaYjyt_-{l*HM3-4l<6H>~JUNk6<S$!&cY@Y-MHkYXM0A#0zUinLT~#*RbNd5xfRusJ5r!mz)^qd+9kW>Rw*Xlf6dV=I0fqP8%;D6LLQE&KTvA&V4gB3hF}RDd>pj7GZIMh{4olt57Vzd>)_9a`kKB^M6T*zP}kQ{)9YXmIP!<wD{0eLMF!dpu&M=3*r#e<{H*$%*n#1*jqC^GzNLKG0+IWoM0Oh<qb$)4-``bi2L_TH^O8-?tn%=`0E1pr7ni3sOkxdRr|Vvr&Y~A%FxAd6(&PMkq^%bqA!PuUPH4lx#W|6x(eGgN2`isv+eO8d1OfI;kzymvpy6>cnS&J_k_Us~ka(6G>2Vw~s2Y9;k2>3U-d;S{S<tgpnJIX?75W4NNmY2$^Vjy0?mkVI<qY0xBQwR%)QXSakyAjHrD!Nc4n;3qi;r>F;6_8|}2U`pdo$KXu(%O+;;PkXGLtgf0LvJeEU?dS%BYa)n1YR0t5L8VQdZ-_82&6%KFmnqFzbS!q3u^pMT_tP@<^T7Wy|XMh;#E0Ce^>NCXCOjZgxL|fX<ypDMeN}c}***Eb?ED9<)xc%mpffse^$?0Ye0NU>Oq@E8>%fZ6)J-W&U8TNAn4a2l5{^+<R@Clodp0j(%scm-7wAp*6rlp42Eb;7FU3avybYG#}ucU_>dv5@nJlJ#yyT7?UTAb4B@n_Qow3HzXDw=w^XkHygBl-|Vo<f?uk?0G(VfDe^#rfw=9Xbt2CTK;rFo8m=o2insc&B!u??6X@pT$T5qaHHbIbT!GKS5torhwJz)!iPtUY*>PnV&b(T`<6fh9}_6^397ox*2D3a+gkj8Ihy0S%S$<dLjtIWS-f&X*hZ}TN>s!{#5+;ACXTnqYj-?k#Wx-@6eOvQtpU*nDvfwszRL=!9{~pWuJh}z<4H>M3Ih*dKBj%k*R*CUZz*n5_(9HNkWw!qDritkD+%bX-mPiUUn^~3PG8*MBu5EMHkfS6NT9oij!}xY;s;&NTSgx@AveFn#3Z?<rj^12k(i<f#gBiqzSJpeg0kp2&s_^#gvO$BORLMU`i!CogVoDd1g26BlAQ;!ayF+UHCOh2H&FBcPnPNRo#HS`^%^;01uR3r-8$SkjL&xuQTj^i<D(#F>TQvG-DdP#bLWa(*V4z+{*=|I|yc#4*02WY_?tyXNIzKIVH!li2<i^jfoe&K@@gbm)rk_9igBQR)@7Pc+iX#BW?GZ#TqiUWEzk{k+dXEN~GRPwgbt#=JQi3y;LRzmO%Mz;OBuZI|l~!?Tqr#%#S>KS=#!k@kGA{sl|lX3v>Wif&6voQ#VH6=Vok(dj%k^G+7wXJ~-|(sipynY7ZMi7Md1T&XsL2HIlP6Cfq?f98<i?9HGQl*h5@R2ur?CBR&9HTboQ|Sr9C@5$!K37v<Xxi6^xE0LWg5A#3w&DV_6#D;L_5zAc79CV+h7CO;`NJ+nqCX%t&|4aPlZ+>!uTFH0W_h@iY7{8<&oLr_@v-`kqG25T>i0NqaF8Z0Q6aDJd_@DsCreNdlm4g6J5+rt>{^ce^PZTt>`_6vF>BcTsF>+VgPYN%Nz=J~SB_(Ea$`_+`*RE2v1$i`iUV(wVGe7rMPRP&;Hp9jDyumtcu1M6H#j9%G|rw<A#@xPo4+#;@0&_^^!hgZq_m?>kirJOQLM++X?CMARgJuODXy9_&0+>LkhSB3@lT{q;z5+BF{PAZNViX)VBYe{*tQWqr}ylnY*;uA`?!NAX@GGRJB!HuBLparRnl#qIYIUpM62MBb%x>}hyT_L{$@)mOnAKr`v`cUDi)$6^SP;}1A#(_Bp<_OewKOt5=%bfdU1X4|z6S51tQ5w79bfZWO@4CQe12?!8O3)6d*`-k(s?5rd2=6$8gU53U6N^?U-=|<gX6@|lj2zA8=4a2lcEx;a7|FXZye*Fhfoc?M_=WVY<`Czp9~S*Kmhmfh$y9F8Lm&!MO5b5c@^{@f&ik)hOILvE-ObxwNU%79$e9UqR2mJPlnQO&1ycWio0)cSi3W)aR;ZmtSb*~4%s{5~Hf(NQ!%vmKap0EFOX&yGne{p3h<)QVq$Q<?8oZ`l>7K}H#Y*&8pO`)|wXg)gXw&V69ClfmtteVFjhJTJt?~VEjMt4R2`^hQmL@{g^t&pIe1Lo*F8{C#Xs+jjyY^G)P0Ubnwqf%QCCjW`YSln%U#MQ03Q9QmHt!~V8`A9c?&t^9!acPH$wwBY6lo!#mqfYKUnP=_MI6gCzs%qe_3%VM#sz8x0EJ`gY><VO;SW>dl+e_z1~b!_0!Q!1BG67aW#B1^*{&nPYb?ec)}s~W5&X{Mdpw+l4@B&_6Sc5mAAa=pzR815dLquwie}gt5hcy1s|JS@hK?F+G0DQAS<QM6)49~0%`=k1{%EI^8x(F6(A>#(wMqe&Cl2FGotaH#B@=;nOsU#nAq{y5F1$BDHXMZU#4U402^hCU*z-Q<MlDY=Lzt(a@DcL4TTz=+zQtrBVMqw1L9>?k09r>?f-JJ)(E>--qLSLt?`jqt))4*>6FvoFr$pZdy#*Pxg&|t9xnDFoZ*5cA-zmm`K2r<sXN7_bw}QuRA7?fr;cwrb`Gcn3OT5teLm`2s6>B0v7Jl<upr@;W^;EicL10xovtx2Tg>=D+7}LaH7oGNkrlg<MrUX;K&Ik3os|gh@fTXZxdV2x6;8vGuduk@UsMT#Ksg<3pRyh>bU&{V4Ma_ndP>hd%i=@Zg=?tfLp$T|?z?rZ}5C}W84urVa0V`8a9lE8lsWUi<Yvpxn9g!06u_Qsxh}9gMI4Zu@`OL?q1>o><dFEHGx&y3bjCJ1Jj7qwyblKs%{QFgKL!Y=rxYht=rlXF2bk3{3ZWVx6rQ=9LWb)flRh<pD$}|-&^)P?-EILu3=Dgxhh6fuEgG_>(e^xC{(t0Tgcc<hu$bm9H0u{knlMW0E;|E~G-U5kF`f#X;4)9^fxr2NaM8tJjEFU!hgUWE@hi{!oN<J?Z8~MMmjz{*~V%W_@1D3WZ?rGPL5NDx>oOY4Q#t-gg{JDe1{Ig18$!NBPE_TE4bf&k;;Ivw*OG6(U=T4-`Fehu4Ly|7ebAtt^`~{VP#jA)`m|1N3XGWD-Yl)FTyEu~B9ASRuEB+Cv=!Fjw0BuCD2qgN&nuO{N!*iN>Egz<W?<gKgbhO0)shkZf5yKdOz0w>_vJ>#bg~L}NIe2+L#;P@Qu93opzc!WT;yPVRBzQPA0`qpbsoe^e<7z4Zm`c>P;sFA(v(s%TjR14P9V%H=?%gZ!Kg1`6TG%{e`4jLGprx6t(VJbgati!B(Vi=Rm^Y+TD-)w&9(()u7MiLn!|D-gKpePM^ltqriI>PZc=VEzLg;DQkSyqH@RXAIF)B}>UMUq{Z}7=BowR<o<oqzCU2CmToW?F1<$Wt>FzZ)Ra*yJ|I@rWot%8Yh-`G}4J#jcGtAW{gW7EO~2qN~U>ftg3_5miA17U@C^LQ=Yt0p2?4PT#a)8a_EYUony6L*hT_rXhlQo1&mIJ5uDan(zcl%F;Ki&p3)w?in%1VHpCbP~tAP5c}c5T-DT0fa<xsQ6|SYs|E@F(!y@dV=B~gSQS}f0-CTgiZh{KydZ$7)QOWCL6}6HU2OZXaR&B8IwEvZbVMBH4!Cv-43XB2E>hlf5fJ!5MoE*k`s;1HGnr+L<Lg&)F6SX)`5VfIp7->T_fk!WtI-Iy(Ef?{*s7T_;4o(=i>al7Dk+;Yh9jF0iikI_y90wb;<H4{}w*>m7r<ud1A3yMsTOQV|Te#4@4FP9RlQe;a%r!-BpN>aNt)b&**mCsy$<>PJb>9^tfz?y*4ip32XruX~BfBK?SMc%~7klKlqL#-Ji1#yRWU+1TQu76_f5E>8n(4B8A?SMDY|r=dFYwalAo-O#tCZEp9*<f=1o5q!4+mA#TakK}FUDDlnJY5QsO=09dYt6GexE7U&H4y$cM$N{sR>@-x>WIWN=um4Gx8xRb#$XL(zXwen=XPNw^lI7P|`&5Prpmhv=*an<EklQv;z4^on0tJN1feD!vqqX)mX=I50tgVTVIo9)^n<{6Q!<yu$WLWU!Y<<!$!hW;h3_;S6!`8#98A#5OK(F)5-hA+3O?yFR*&gE0p+Q%-QHoV^68X_PG^Nsl#I=KM8ebA##3aq1wL)`pARy`Y(IX!mo*ts>F2EbSji;C?oJdUV&Y#Dq)AO%Y1-m4#4D+F%q5=`N9>rQSKVU967gbxTj@w?^sy?6-x$zPn+Q#k(JCS+do7?*6)0ds|*B(=nC9$*by-ti`nJMD9>lTr!qZmno5yf)H3^M%JZ+LP2BMq`o(Ua^@R$DY0}@J-oBwC80}`yd?Mn|p$7I#Fw@GjaBf65UYx$--Rv&mNnUU<zY|iwj`zE^7_mTp)XdAcl&0AaS0DTuJa>HPp#`ydiv<)I7TUFA>mH)r-mDCKI=EQ@ue8@P!edHeNhM(fN2lg1qY0OJT^74>Lt*Kpslkcf;;StI0$-@jfce0iR8#1Js8Um{6%>eAc6U;4}NVa({~Ykt(7Wb6Wx$wbjJj^tR8$uKk4_v3Ikv7L(#Eh|5(UfcXX1k}~qXt;0yGimWPeg@Ps6*>9ROCsY#ZyT+5=1mWHtFyJg9^84Zo^$s`>YEB&(CfoJ$%q2D^5F4ziJ1Il{i6D&BrG%DsMUkOp%7QVX!QB}YAI+`u7>DV<*b#oAC%kZkg*COm#r@U_SFRN%DDw~k7r7J?ZtdwZSYrP0>}d(^rY0-p5`X^n<O)C527q#<Z0n~!1MbYSwKnKT#R(>KZt&1h`J=Fru^=}#>3IDcnSV?s{;0s3?7gXo^{lEQo>^JR$ui^1!hbKDv+UhYmx-lc$lJ@9t670so8e@HaqV8Kz0yEJFwqvncqB>OdN{&}lX_5&YqJeAuI7djVyIimxn2#k#&m(mRIwHYTS{ZYHLB@9aBN$W9QR<E=F0|)fEBpt*D-K`#SO0Tek7YeM!cUgYrdO79~SQ$as>z6@kt#HLrU5p2W|VS?119}c;bpVWH29ph=KT@94ik|i5X1If%0ru;N`iXn=o95Fqjc%U)FjxHE?`Fw4->3`!GV18?9dF1^l~cqA+qJj!a+2L<YfARNXX>$@^8?uVW$%?$w6LoF^b%FJBh=VayrjQ|NMzDVx!P$PG+*th5(9uVzMhr^~n!g?R2+2C+y&>1Q9U+D&&@?#2NvqyrRA@XX`4-L#OC<Glnd_zu!YK0e0>S(xr}9za!B%bD^cfw^I4!XWa!B5Wq02ExQCbFG!BoV3jJk^Bm$TC&m~hwknGJ9?tO8(srjrV4E<wul*i*hc@Asz)L6|J!PcWa8Ac;p_r3k-$qww%cw?l8XZ|tl!z;6)09U@e83&2ebf=38CJa@9GoGZ%C91qVG!C&`7s|cul;_06D5aw$jd&L#!m@_ct9S1VJdcF%C?S<$qwQL+w8>n({4i2EyV1bFiV$^>dx@;Fg_Dol?p%b_$rQZsa8jMIno?s=<+pBkZap(RtQ&c%w5NB2_=g`b##_7LF>2wqo=5oO)!~7YLJh%fJdY5*e?U507!$W|%kC98!Jd8MAleTxOJ_mrsJSO$mf|CDo1;OhR2~DA6UL86YoGYBV#k1Hj3?@=)YEGFR=4x=Okcg~?wci%!+9PIbVtjDR|IxoNUi=jaa+2+5!!_MAyHw<>Ky_(B;HBCoPZv39Xw61Av|D|Z5+U6cSiDgcTj%y>BTp0M$4&AInP+7^W52v{qU$QBO|6mWrgaq6`5-Y0Bwn22pLD~qn+S?N881|};e*hiu<)Mwg_Icm^fr$U6{wrGP<ztDBW41}?soeSdxo0FbRUqP3#lrvQn@|v{XlM(}s0tVz0rAoJ}W5a5UgoJku=!<Az(kC?85z&m3IBNYgo+u)$T?d+bA@8}v@f~9!!F!O5*}+O06XVD(M9<R|-o0}C!vQ!oY*l@k5`M?Cy6f18>*fR0fN4Ao_41LB$zirgqx+Bm^A&zERw%uN)N~+(BD<uT+SQNQ5L@c>htnXhltwbjE72`=FK~t%s&L60-gOgrhne?*C);sgKAFw5A!$Vfa8B+rCEp<l#pS3Ln>P4aN4Oy}VcGetyX_@YV?!XnS?$KB?C~`e0}Od8N$>I(z82F4pQ=i#v0;!^<d0u`PgY*J{dV{p>U$L+g>o6|J5GdJaEl7jh97@NlGOl}{OItwtn(2G?G7v!F{(UL4lIOj23x6mMX9_w2&7<`z}Nyp$+f!Xlru<lLy8}a@o%{&>ZoZ3VKWq}&%lO$2bTAo7m@NkuKe~mrm9Wi3G1Qc&%PHW*3TVxQoE1KmtLI=X!t^)I+zm*6?^s~is`{u>|OYB5?=Sv0jxd^1PLX~-s^1n3PHsV9Rx)=y2gQx$vYMe9&duOM+td5txaO6??9oSG)uE21>@(GuzS`b&AD)lV3WOwD<G04GO-|CgL3t7UQXKk1yQ%KY}tayQ}F~Ch2QTF5r3;)Hv>msqNDwaj6VP)c5gMch1Je3h`^==A`Tq~b7>|Okfx8H`FfyNb4w|MAJTWDZ31Hus4RWk5PmEEmk5Krek?A1k~jh3y&kK`ywwH0qOa7q^;>lV`yRld0{I(3YFt*p(^d)`t#w+>g~uk8pfHoK53Z1)42Ko8Wcuap!=`{RizUs_N(d3Cl=nCcQZ>6}f>~2uGez+nnc4B{yk{ds#FBBe6|x>#=(<9NEm?u^p)lpDXNf7f##X;9YQYL2(Ic~aTka=wQf^hT32z~leOp^Z2gvrGiNC%MZ5Nfo$Hsl((tl?(W23;CCKW`lN(YH6y1LSeKKAo;YC|F--YIu8Zc6q<SZuR8=41fMKz`xis1S%6Q=7{u(DTUdv!M|Ka>L9$DWDP5SQQ*K7f9ugNO(jyQHfBJn3cLJr<=%$lOyFwIC;GQM9OX=E}DN)8w?Di5tD~D+2o7GN;WqAyu4A?BB(;f$7Q4$MdXqrx^?kQbf2tM)`_n4|B2SL$s9>(>?Df+Pz|(7I8_?NAb9ma`@5c+>%K;PGw=p}i$ga;s|8Uc+$kuBEf;a+wFoDF!jy-vm{wP!s9ejrqStbms=rYULC4$Llwunri+>30AFSP?MI0KWsfPhkcWMK~O%VshEnC%nFC<$C*F;9A==*ve>tO6zOQI;Td0blpw^ed3e3+N$aTT+iH5r7O>StcOu#)uAJ$pmFfBFcW!Sg1{`hQr`SDHfpz{q=rhakLH)pq0!a$=i4OJwQ63?swD$z8d{<@~R@S;?mdRtyrjE)5(3q~Vw1`|kTLw64N|c6uKY=(v=MXaxZP1*V1;r@rbwg}m={K(080V^a;Z%iqS06VSP`7*6F(Bc7fHss|%r8NrQl5oJ-}DyFQLzP@K<;Q$&${WI_HGjefqG!G>L`r6Ph`4dQYF|Y}GcB4)cGvnj=f5`b110|6Z1b1;^`&Sh+;4GP5@3(q>Lzy>c4x&H!c`~=z4j)$aZL~j~A0C((iSMZblgM;-S0=6)8X6Jng_pFeSRHTO;sYU!ORgY?!bVTl`u<La8OGD8g*{Y6p2L3Mk0+(%3s+<Z!295uWYBSyk5<P(uJWfynf^*pHHlL_5>L*}Sa*fV*s$czpJ;6=B7_jtV^ZA9gRFw+72Wfm-q}at^ynRd`B<v#!0-58iND!2DE-BQ&4|JWKK+3WTWaMx34Y>Z`bQS=tAj&tTc2S}K~*+a5^Necj-e7_&xv3Sd$8d|XioRC`eJ0BBk|R6NH$$}ny29O!*;#po#YHTgHe=lmnldad@8x1Ah~+Zv$US)4Rc*LNuzR#<6;k9PXp4C%pcKP|7ASDX!H72DW$;M2HQ~W+}6Zk-}}k)uVrWSM?QFT(}%Df$><S>%G70xRr(WyM`vZ32Be7WSLu-to|AF4o0*V_WczE>jiOu!D-s70hNvG3k;LJa>rqc1*E{_D!IJ8%@|GNN;D8#x;?zC}fk$!xlP)J?(=_3VeiZH&q3qizxVk|M+Y=c1_n(7zGidQY#(A|b9@bV)uG-g0Lvn&~9)n>wp>xQN%YxnAuhYx+tfej)%$0!e=4{qtZCyu5^$bkZ*5!URS99xA@KrwI(tQ>2$|)wRUuK9||9*cIW}qz1KL}5d;b4LQ2sxjO?_F3ZiSujn^ddy+BFy}m9*9@;yo4enN}unTn*HT2O8UKhQk~hs(QZ``2L1T|Km6z)=w88T*0jON2fH&btu9tIpc1~_`V#bmY+ryVyCHrM!_<`KL^tN_JM6bPb`U|;@7~Tf$voZn1)!@#i~1^?q}IHVwc+OE$!W=Gj$l<2LH9eW=#z>kGnM^to-z1po#Zs}Je<r*9|agqsiG@!{q_80({142R0IE`^kXmt7RgmljgBmgGoS>(HsOcXh13ZO+srB^=~Tb{$9iz-0Y8p|`DvY|HM$+*g;!I(oF^29z<?5B){1;7IVY>Pi(P=}>p#lXLa>;EP<WL<nO1U1DHW5JyVMZ^jSnxHfqnhq$R7eb31KT;z)FDE=Aw4K-dPgjb%~6TZ`0^|RADxp+#P2?F}N`M4cr=IIrDIcYpAPZEByfwy*U`AS{rAH4$bd)ocvf6ehk|VF&?-M>QtfEtig0Mh&Aw=aaZY}SrV{$f%<7$C7!lUTfy`>SUI|rxpP9Q1jO9+s!jqJs-hNi7c?51ain~8ad%<;c1KPLsn7>dk_irQEnTa&heOgcg?WEGoQ-f8LwJUbZ33V@GNh^x5O3r>)PKFB@3$_Ofrf>KJT<&^NMEsx`R~fdO{mL3L*yffrE$>U=hZe?1)e6%3`=v`xhaLTeuiDR2l)~-uBUbfwU{NBXbdp;2hfebSLEfLRTgsHavQ?=RDF?09i7#=)~6=GLn;7pJ2FF)RS13%AUI5;%$q=;Dno@jAf>XjC3hbquFliY_oP4x8PDWe6H++;kXy-$UQt5Tka>M-s7Hc*ehQ5yYnKv0*f1YX39>U)>7kUm(g?*$vmAnQGwM&48pa9aL!PAs%>=%NR(dGU9=zxai4m{}BUsi*VWQ1S+kvMEgP{XO>ku$!+8`j${v@pPhDZWPqsa{}q=tWtB21z<$D@!vTl@6~4+6Xbh_iKX$wp2Oh5?U%jyl{^p{b<cJ}3O{tdZQOhZr*Z1$=ocEojhYCfu2XV}b}QFGeP7nBA2oJVM1b!(zpoZYTE2w4_s+qQds$Y)V;TMXx-MAwiXA?Et>NWSIatw#?iWi}8iSX<8RdUAQ5YFECs*RWXyQ%ec(ghW5?NqGvHlTB;9SO0F}2Fz3Hu+Uu57OfnS-Mn__V@9Loc7fD&DYJ3TX9U4QR!QtEG*Ue^qO;wX#)C0DjRYG^@$dX8H8UaA<YQ!V=2gNA|&@p-m)A{a$4_Q#dGaXJ;`u!-mYdQc;N0pkeGsb46`m+PIIjM(ln6J=tksh4Am7`xk)Lh(Mb&w0l_?BypJRYjzg8$4}Z1<p?;%;zJaTiU1V=|QnZ$k$l0vslg@ejR1O*osx=vQfdtDbJ`kP_c(3KZ*h8=f2#0=C6Qko?@)d`y@14LDTvlQBK~+rQYVnxr74(@2!JxEnaup2)N`QLs2PZD0thdm-zp!1??G<Th}xC;V#@H9aAiPlSFy|4?GaBB|&y?>NtW6OB?!Ox98~B~oHi|9c9$qD7wQ=2Nv37PcdwO3ID5x#uWQlBGUxXj79dM0~=6_O80P!n^XNqMbQR#&pVz9&ORrAp%1dV#mIL1@8E<8j6NHXVTBGonUAt?Q+?zo16P{2a65JE<t>T`e&#PX<7L8P<e~EEU5a!^jKvcijHO6w%e7;pC(A@$MnT$s0v%cd>))jSBD}NgkWQV3SK*H9GxF7+zgN=av{O3u`*FF7<HKCSjK<#y{3CzH(D}mg~Tc}r_2RXssi}OG%!)wMv2vsRF|YEc{QnT+N`8Wbj6^Wmb?Os;$WGf&!pK)OYQKWdEaW~Gkqm-MUi<YIg0UPrg9(g!Vh}-Lspj_KY}bDQ8lra{C5uQ+&k^?-waV~<FT611Ny{9Lj15n5(Pb2-g4UDYWv^~Bb0rE3+CS8C@wDt0BCg#JC4mlG~c?lLVSU;qi))-J3ex?P*nW=JOPg*p^fkCLkvXjh*AFxE4L+0M7l;)_*~=B=^_+lNDiriK+Go^-!)gTG;9@J4~FZ>9z7P|6@<Y}VfTLIJ$?stadvpyk8zX&z$Zo3cMdEkZX!7$jQzCB?xH&{Ow(N>yX}FSS3`$27%W`=f$us;9NI5(fmFzuPVVUBUa@gLr!~&&YDG(~kI^Z-2+m-70Kg6B%RAfz)|KNgmo+ZCAVpr5v7Cr<^ZV61hF$nW9zez|BX3Y>J?kZ?O&f`zRxTH@_0;*_@a@u`S$HE^z#v|q%(l%BZdOlJ1S-?>dv^@NMP@+&<~2{1PuBnLz1b!H+({Kk$kPMoQrG!iz}2HzrL4~Zc#4|-;zXCYVP3w&AKh`T^hg+Pa&`p$G$YfPEXxIT9;NH84|<|+EQ77_xRP}4($QjvtivY%!cnKTkgAn)Eb5409-Hr%2>jy;nBEYv_WIZ4SWGj4dQ6|B1MYwCSBYeR`7xdcn8&L#fx`(h&DBZ$YzXRc4%BrrDAd2T;4rgqu7a%<=aLA=%xR&n!<f=r@#Oy@vBadWe{)X2T}}*{O6i$vtGVfuA#^@2&cD)e72X0QZ2S_FD#fM{GSkG*_8<3|`clUiX0|p%5?yBe7sZ$WTL26aLOAA+kes^putDGnb?%5?E%euiG;=6vh`@&OkB*?<n%M@7y8P9&%YcFW^cKSXY}+u^FVSf*1W-BxGMP@%@#_zoZn_(&X#l+(mH>3_wm*9C>qqs4X~)YM6SljZuI->kL}FQ~&>VL+YSD{g`N>adqKP_50Uun5OiuEMLFjPgU=m6o9<M>?3m&LrP~d`={&8x>uJfW0`n-H4aU6Sw9Uo@*JJE!BY<s^<NkpX2^X^Yd1xRpea4cd;qmWv5s=)(z_1bVk7?#B%zFSg!Heeyn5-|@)wlYKP<OvrN^X-(sEE)-V1p55quO`@x<d0+*|5SI`qHmYa>g<n>y?LU|Jd~C}b<$Ta7c6PC$%_<qgIuSWG`qlCV=J>8EQ7^M=!ivguq$^gx&vpp=aSWPrMX%6`{UMgj3e^SfSE_b7FA2$M#EPvmNar<kXbB^;9eYjI*oCtffCc-bDC0`lBcxhLhVTx&@E6L<(6<G=H5PK8HLy%0lMxo*Quy1&)k)+Td7jlDD}=psdurwYaS=W63`c`TmdQk(Hks#cdH-jcos*>EgcHg*mz#Y{=|)g=H$n%zT<BHcblOATkeMdMeJto4UL}J;ZQUDY<Y&5cWV1ncL<bR7cX-)hsZZWopL2z>3fG}*9M|!NdHaBt81PRe#hoL48D@f>q<is+R-5fYtuw45S#qnYn5>58bLXLpF|*wv)Oirk@_~qKJSO-%|TZ@&s<jsA&njEz3umbN^~+|ZU?Fj?@6xK*9mfFthCEkkJo?#^{s=XLuK}fewV>;>#6Vf430IA(a3^wQT@oFG8%)N^=IMkpz3x`$rd}=$fO#RlO4`BgM;A}oj${(sw`KskV^~S>Jr}K#S?)D3h;x#W0|{=OBE@+dzVB~hF;kL-Gvs7!o}?Y&;T=%db-e9+l%X(z^%HB_Y#b6c;y(NWO?0pVG-^cY}f*O4`O_6y8uD#ruk;PTRiT`{s8y!Hxz77Wc|R#Tn?B@v=$H~L+my?F4|!>&P{^HK01Mb!veC8dx~HrZhhT?I<FDl#b!2d(z@V|d(yDZBL6fq%2T_XyXhk0mK6PZS8iG|UxcR^^Jr|isRs&?84sZ_Ew(lGv_`_xKI|?um1Q6MLmjaV0=ft!<@l4_NeAKu{#cr<my@l+CB6*2`iwbH0<vU%5&2^;m;9K0{o3!$NwU8WVtIX52)^$^hd>G)u*NI)4TSh&?HR8HwzislAPkf5==6lRNCe5)OpTRQB+_LhAy*j)+oIG^Hsi8}J!XwTRyr?^${Vu1n^>t?K<at@MZEKPx~A5~!LF3+z9N1Up4(V~?>eTsrt(z=n!0ruMkbP{v0e`}95`i+fSIaTVy3MhWvsChKOoM$;D0}}flfA_>Bf_>tz+ZELZ5^YSP(eUM7)>dY_fZE`FR<Jprb9;f+z0JCCQ~A8V&7o)K@?I#Atz&>+)C+U3}Vl#ilxhdiI3oHE6lCC_U+>v&^E;Bs#{|4j8L6+_b~MBxoV~4m@|I8WVE6$L5hC)it$t!NZq8-sOi$D~Botd5kwA?w<~)prlL*v0rlJ&4*4-X3S9lE_H;6!oEx07v?l_qq5n`-4F*jV*ikg8|Y<V5f>hu<*yRxtZV>{Tn5^j`2FO&?QS`%)@&yjTsrn<1i}ke0k{TJCal2t<cqOAIJJ!Oek<@7u(V!w5f|I;OkWLtB1qZW6&K3TUWKLF;i9;V2pr%TKHsySSp6E5+l|GKc!CVwC(hI(4;^&MH_M`IkeU{SwM^VRL+rTfmS9l@A5x`!4d!;Uuua3BaW93!?)YAz5hI|kLy>YY+Tzfaf`3>jFBc2FOI+w&plYm(A)u^r8`X{zRP}LE)j>{3ik!p;lattbjxZYr%c`{#*_sbvox-BTry%2trjhxhZ69gXLKc>;<ThKfHhY7qL>He$;O8Pr`8dptQBhL^9&XS={E<c^=X@ED71f}D`_6)uGfmVh`9yyu>a|yhvusqK6<uH&qmhl;9B60+T6~E>r<vVq<~&Nhd0OWNuPZfsWvT7-fBm!9d_#|7Pr32-1!gV6A<>COMC&acr{*q&dMdmwhTfJENwb9>ngc^0-rk}8!$K<|46d_ZWpr;W88_&K<jY<Rg0aji3pU`UqWw4RD>!qX4cDbgjKsr#?u{$W$AKo0c5*C&^x%8g{V)?-vDsnAOXK{%DDS@Xn2&2p#53y-s|H%?2A|7<tMM%0+Nz!|I5C2NgfWNOlp_F7*cYGlAmWEJ89@5%(_>4Jh7+{XP|<NJVM%jnI2THsS@$Rq2xsp7GbbhRR|xq5-my4@M>_k#o>l7rlk^4xDV)LGn(hJ_imHNJdWMqkC4rJ790K<OJ3BA<L9(+*R5sB?WJ`xD(w{6pB!`)FLUyw%1_V2+q-ihuh|hBL;mLumSk=rR8va0R2w{~Y5!XOfxKtHD3}QO@XzAmaf>%BS>IOYhY`^G?Y8twm9X=Wc3HCLKlah!yl&}sPCvWexSr7((-os8kri54op&JKIEeY+@WzsVR9K;|p>RY#*uv1+|-TI65fUSaV${JW62t1N)X$@~5zksZ<ydbjr+|IsqBxI@SXHy%P>Q%vdY`LmOb1FduITC2y(R55?;)!l+nemEw;b5#vm&09`!tR%C>ZJ7;OW!ZcQzA|_!xMf77ZXknCE>z~s6%|=1T<@ilV0=#&U#wJa%(hlP2c3RaHP<Dw}O~fG}-&Q@M5iZ#WoAP!^4<b2)s(hXPw@783IS|*WuB_We>Zrv<X*tJirPrv-flIJ(QZ54r}AERnJ~$eCLhcz5ku<-?V1*7|>XZ-nUjEW&jmH2F}x5ptYd~g7-U>W3C)Dh_kt0>kbnW_oKsS-xT^6$g44D4O(iU5nPDu7~c0gBU~2|4r87O^B&?&z2u`qHb`p415RWg!}+}t$<qFY91O`5*3hfyCvhdbmqTWEmGeoLgXcnlr{bNYz|k(F`RRi8#O;2Fn;du;F&9aaZ7>tMnzY-$X9@(c?aC8l2*ss!)S;fev24+k=VcgI><RWnLNGj?t-L0N^D}uG=hju>K6GGzR}W#AqOHvuhzxP|Hg60U{50_agpv2%YQ68M#%dDAJ$TthoIB$!Kc-!xmf>YwY#igB=6(8M6W8lf0Hqei0G`tbgOOct?BYkNeauZBhEvbjfD%uZ-mRYO6Hk*ooi@XpK7+bQj%N_ww@@U(oViS(IbyThiKX($dy=nS3U1^1hi2JA>xg7msxCC<&18CeyeoflM!x}v%_#o+wl=(||KZ-a-VFrJIZ~naiA|1IQjVSMyGt9iG>rDyJ^3LTKA9-nE$xzEA0^)JvpaBi<jMuBbz<y(1$_8t6uv7eDU)y4r6(O+=%g-Zqt5XULENZ&y|pv{;<D;I>8ylF`TS(|lxJPZ3g(&`$)aSccRbmLv22{IdYJ-fUIA8Z2YIoP_)*=NlCKvMyJH8YX~>T?yVlj;HCoi2cnv{xMr*Z`5Ko*t8$YoqshNnGU~oo21PV`RRw95+1WTO=gY|~1_*kv8KrbT(Uc|l<XG=@0=0b}KWA((*AP>8so$}1rfsm3eoHtfaju@#!`W&*hF`|wd)dY9c$RZWlo;}90Q-1%qOQUF$fY1t}gjTN~L3!apet}+-^J(+!l-l>ihMwrIsZCw#Pj>Ctg^UdH(DS@<+QLL2E|%}kCV|t1Ro&uKln}g>WOMu2!A?e?E`kj8t#7a5Sv_+|1?#z}QQ0MOOzFT}&#u2)*xTL^MzncD>gy&w7~LFyWDR=hK1`zi;vU=@=&9h;<*JQ(b61DEnMwZ7pvVA-8$;ELm<AnIy57U(n5X<WK-5@3zk$YhR+nE<+k>aeSdaqUu%siQhDU&<EJP4HaRo<Kp$w9$(PmiUoy&i<te3?gb}6b2i#3}Sh0|X)#Z7bN#j56AT`;c*c<&wG#UwoDQnnt%0g=koM29lf4r$ab8Ra#7&joF4w63)=IfOr5l0BG)Y+7R}C)7>_{RYt_4(v)?8;yTfd4m`tf4YmZj*Mx=l8j+p7&VFlVC2F*=-J37lwr~uXTB2KqLD?X*N909QtXyD@iVA@>?FuB+6qmWzuX6(bKu6)d}uOPDvICiA1Nbd)0!FH2NrrqN9j-Ux8GY!Kk^lCF%qgkE*eP3c0B9pkG!kY_5okphuEa@N=)RQtw9_m)A*>>iSKcBUAf;LL)KaHCD|wrJJXV5zIW)>i-8GU&)J{9G(lg4lA*QjAB82(AXo;u6zHmNRlQgY5s5R0peei^a7drZ3umBt)t}xo1^yuYU*=(BklHO!D3{jfvk8OKOs7Yy-HnEOqF#SD5r%m3m03!>dN^9vsvWE|Yt>>ZX3)2xr^ue2UuSClfN2Z#=Q7V84N={28-YWBxqO$8ZfKrC%lAK!61=pVfRtMKHP&kw-yR0n9sJ{Zo)a}9aHb-0x)d}MCj~Y>?&3!|9yg5-oetD9+B(g9JYFc7?L|JJmZR=^ZfB1W-d=fmia(z?@zg-<p?RpY`_}MoahK3<cLbt%FP5C}9-WYBfb)s6N6voFikx%vZ>-l;wq$10@r;=5At?I$x4$ZV@74KDQF4Q<!tAE=tcz&KI}W*&%x37nz5V7*1~qXo_`z$=K(5R3D#9k4-GE4L&5^DXi%a9vxPbY(X?D-EhOp(WdhYJ_Z5b)iuJKSnrox{?%?A^UFMfd3J*-k_e*Q@Sx0hASG+Wy#h)L$jY@#kqjy2ru{yv@)@VE*k(m@RPrurG7D1<}Qw8CveTdMMDf%BxyRh9JvucBHZzOd1<4-h!OM}i*xB%&Z>+3&drAnd2eLd5qwrBKHpn=mKE5*+Mg+@yfMmLm@2$zKvzR2W?@V7c(h<PP_;0Fj=D6pU9JNLBL+@9E<@8pAKrc_t#Mi2r7w_iFt*ZQ3SU*?8WDYq{L}R&;fj^MmptM+n;(Km4f#zXyjLF^GGFXnV5U`K+o_&-*q+Zk<p_wE-!-!GCZ|I^XCUu?>b(a>(d<^Q{IC+bUR)vEo`l-jzoH`~lx?Tz%7Tft$;n_*FvL>nGD`B)qu>SDaBi$Pl6apRPpVP{a44q_SN;d9L!<2T?&GsJZx*Wmn5U!SxedJUQXv`!mD#BH>pR)RlCL=~IJ<t*sQzwu;%!5e#tP4%xKNB)26*AtO*89mTiiW+w~yVKcWH-7&XCX|D6LJHDMis_nfkG5aA5rKq&zBA0$t_vE{g4yJ9kTVXO13Ml=%|GyoI?tgc#U&EuSsN9%v_4+xZb);li!dSuJztj%N_H79BJ9YfhWCr^t=r#%i*G_bHE>JmVL8GxVyd}o)NN4=Dl_-rn!15=5f;}%{HefS0DFb!#Y~WDmA8%Zu=`%13N?hT{5`3IuvA)?MTj=-=a0E+T-~)qZxNHusmf*M0_C0V{m=Yk)b}$d{-4LzohAGFLCX*ae%|+TQrxXq)XmGN1uo@Lw=8f9%YetALmcX8);f+4h=Z^_ii7$m>t^u#Jy7+I#B+7DE&cd#hClD?mDyRLx=VSS7V!U8mA-fs>)}!&nddT~N5Z&N~8jhS8CQ}tRO0)_BYZx*!bq$~5Oujn)S<1ZWo}Sy2fF<_x>dTBxVe3>Fv4%j@G7s8Y+~^GP)&Q3)OTTX+E}SWIlB^Jb!h+q|mFhg6pLdagz+r)$M_j;40>Wf`8ni#uyucE9E_#HzLN+(2-70|eR8Oay3}jwI0<uxOOyRN3p_qf0P`}nFhY=W2H9*aPenu&>ZxoBJ`kTDK*o6pPj|wDqFe?(Qa9vf`csLd_Nyvm-K=hT6YNAL&4V)J*4av%k=}HTZ1o;x<yTMI?!2xru?D%l+=P$~h)Z|UQgL_(z#9P-zympl*Z(?*(YI$8id41aOc)^jHDPwt0q(%xRIAjt8(+zD=22l04(HJ5N!@n*_-*D*UuxwkIgrPM`jFYO)kD^f;u%`%c`ezCGp$zVpIp$aB<PUr3;|LSTn4dDw6;Dy84xl}*qKo)i!22i}w5YQ;bi9dT<fvyN2m1?n3ewNg@IYRFA3}ed1b9!aIcZ;WZP=2uAx1JcK+1m+9D_0MY2Vd%Z2}jVkIx$G^qd{WbinA<KTNfLa39HXLkn?lm0(SrHgIRGfo0yI5x73t{jY5<rYp_x@1nX2#yWHWIt6wosy;z&2?AkFg~06mgU{{`@m2ATcT{8C36-VS$G)WiA+tj1IWGm0sxAGh82o+eb;u*801$w&lmy+7BY=LpcX{o$+R2JIKT6O6<+BCwx8r=x(_zD8NC>K@Agrtc-zc@RfVy;uos97_r`sEs2cvh0UR`$#$d}?!LsQ!4nze~01tl-0lp)W@d3k_b&f1JUfcS*wD}12%XD;rDfbla24i_N*^}(a*TUIK7i5B33$fqdLV^g@Ar25m!5Sz|TmDN6!!Klu9wZhcM`~KL#xWZI8)PMmGOqISDI|%v#{@q~N56JZj^{>mRqZ7Og6x0B8(|npb=V$G|`JQO*Gtcn#TP=k0Pu@L%O1nql6ZS><Btk&9=|e{k#cm9Im^JVBRb|}$h$ImrKQs4Y+OCH=`Jq|K7i*F<(syBLx=eckwNJw*<hXia`UoB)V9;s;CP>C(XZ`AB0Z<BJ&%kzDa_&PKRqHZ?ogKyLFd83ueYcQ$5xJHI8hN@6#FvelIG^S@m(}uw8`5HOiAOTg?7}TAZ?*R@BGk;CK!cziYR$p{C<Gti?Wg#|BYQRrXA6_kn%#y+i!?J%qksuik3^achgsPor-j`Th%FtsSjvZdRFHmNvD8Ria^w+sRHhsa8RX@JGK#{B0??)eVO}-{f~s}3R&n2S*;IzvRBX7FLRP|MDuW8YJ5|>j$=5`+DEHqcGha9DGOD96Rr{+3bzc-~tWIf-*-Rm4ST;bOsC0lHFYv5sQkPsZiwEZt8*85BX|#)tby`gaSt$-%DEtn&TWVg7Vl)Cjmq@8K3W(a^djt;lccDO2!JXRF2tJ7)H6cFK0B3pt07ADtKf{wx`U;$G4>I2a+sjQtNt~)!u<~0TV#pzd1G2`Fg-&L87ve!{&X>J*lzP|A@k#pPA%do;!4$fjV$9|A0|p)WL)!bw;~+)Ds!8|G@A2$CFgn}UTHEBh`>h%rNDAZp+)d4m1T16T+<Cq^qTy)$X~0Mun+#=WTjJiD&X&|alX%1snk3|YK3vdf6Yp_o#y!WhXXJ~b;qZ%cQjHX(=%j(JVHI^&&aEJLRb*%u#DQed!cWvX^glyx3E<8$&PVlhn}kbiDX%hwpgxZ6>R=9nkmlnhIsruTT!2{fOwEx#Th59$Wp)J)b+KEc)h;Ci(E};D2NooWg#JI{OK$vSIR_CK;InkcQc&0UYQ^Cw(a-XNfchRzDQr;`Tqk869<yZdjYA%sSkw!h{mKITVPT;6V(3_TvPQaVMAN>h4&GY=-PwyfE~9mpm5efG+)FT<k`K;xht^}bb&Cexn;uW|l?sqC9y;Kr3B3ihuK+Q|IaluvSV&(X95^gJvcXYz+;!iPA#SiD!6*S4ebruf-55oq!nfM`PdN)e*fOg7O=})e|3%ee+7UiNhi>__eXQ?Ib#8W+bS~(hqLy}0OG{8dX-6o!yd(%?`t>yefBRsS#t$dGg;B2A_Y9yiNZ4N7N{pbYv14kD0De+RM~sfpertnboCBCj50pgIQy91_ASrLD^Fre&P2VOj0RwyOnI{lz21eLJZ~%mHm-15`^$ZT{|HW~ky>*ueZ}M1pp9Urs-zYQe)n=#`)+X~I=e;zAT?_+Fdf2-HQ_?#0K-p`hziiP)pfh!Y(A`{p|HNpj8$6F)>eOUnsW5|t%gI`DcMbmt5ubAKTVjgo1mI>`DNU;WlVhoF8I$uck1UU(^buquJ>JZY(-3TNz@e}$rp-6VJPcoEZ!;Hb$4B?bK4x4gb9P987DPo!o)}Z3B4yb|NW?-`xfGCt)iBu5t4J|kr#{F)$k^6h?9z%ehB+xm|6_Z3I&}!i&N9jluVB+JPLj<IUz|$0QT#%9W%dO;3I|-gaX{GC_3t>F0{Z@>(j?`ZTv3g95We??Q(nsfG;H58x8hr|Pz0vtye!KoM*2=vKA=dt@j;Q6q-7s-;x`^BQRcItp^0+|tqS!>MjqmqwtQ-E(M##;0~cS<&QCCUiybMt_*2SHp#a-y!?>R)uI@4AB@yo9I8d5xf%$jDukZ}5S?}^OLLW%VnXsEao3fWZuBJd5==syMX^W7hu8UJ85WF8ZYZQ@J>Cr^poLhI{bWlhlpHC3LGg4CMU_IuIxuIHd|7-wYgy7l+4=xEHD``MZBIY$0gce5`jFA8;m>D6gwT1qjk}~jzOCX3fn9qJRl^O_@T0xf&A<WyV-r0GQFPl=z<O2GEbY?I}{G@YrO_zq<z1%$vq$Xf(5(QjYRaJ{$P}1uLj;|V@<_pHl3LW^2YJ^d{CDvvI^0)od#;&~50bMaZMNIG(L85~2O+iAa&Zdw`QC1MHZ$}9oVoWy6pd`fC=svYO#enA15i*yyh3X@vw(&v&Bcg3wFAFs2nz)CbYu4066d<xI`j6422?{mTb^Y|r16@BIi|tNVlp+m4Jk8O6;$J~<LCI77^q#UOYEz0wv$0ChJ$#|N?XVK>hakN#%^ddMK}W>vRRF(ab4|1@O3;&21xum&LYdMbo%S>o1YhfIW#I{wNx&OeU>gtU{y<8P3u%$~EOFjTxls6M`oqD0)kklh)Io4aQ0zyUUK>YF#~2(7T*7VnQ<DD6wQJ9@+tCpT5wPj(DJS<HHdHe%s@7H`(NGc*c@~lH6=Gh8Liq}TZ{54LM^b^GiCYiGJ=oAx<7ze?I;&X%3T}nzCs2&ev#aU>379u7Bint!=a{f-UA^7(LNT|$n41%q?%<<b%y9`2dVZC>Ft=SSiTN||pKYGJ^!i}xd-mA@z}4zw2Lid;H7~9L&{*2uW}jytIrOl*fcjWrVNt`0i<v>q%W0N1KN_vY4}D}TGhUCBY%~hN&12-Bu{=6}d7KwzM{N>=IvVbEYJ;|VbK90-c5gW;aL<UPYzP{79rcf(VT=t@H?$W|DOXIv*%II!ZiHw9=6=c0(Yl*@IPzP0wS{fw=;+9Hnh)o^AzpZcjGlmcG_L*|0&uCf-%WI-$)_~%dN#zQ5Yu8IuSZ=yg>9Mv7Om@t^x(>5bWHBm?UIAolkbaE8*o}<RMB+Kvf43Zc^Kek>ouF&ODf|{+(uCt?jv152p&(`=s{S~P}x!l9Q})$^~a{Brz*r^Y`kI-IEwluj$XM{{5I;WFJy6xdw=t03uq7dj?WIyjKfiHdG=`?fq<tQ*QmWL3b63U%@=@ODqT{VBgG6UTdBvI4&q(f$D?<YF~N6C9unIy3xOyAj2Mg0DVr{Pn-8Vkl#yXzs-dZW27#@H%&)O-`!bwIsk3q+gJaJ?(~(6tj#G$1WEb^D?c_E^EP~V^p2=oNHCVYS{;-vno=Wr`8!;{v81hlMOGTbL(3e;UPCKW<in4AyuOlPK9{K`J&Hbtq+|}reKqrNa?B0AXwAEG^anNzwi^Wnc+=6vI?w^Gtmp*jL0^6dVo03y^*%Zf&DggFqf?^)p>iIyF{}q4Zzjg;1=7zI~EE*P-$oJ~TRE_~cIk#2VE-A7YEkl6l*_u@p=!q@Yf=HhDR}l+PTx`=DunT~07d$wUzqq5dN25-SiQ~JD(iC{o$v_Q-u(%^|%UQ)IHjp}L_$Og<mvR$`ykZ$jP*(a`t_{+=u0(8Cb2#H`=%<d0tzS(tM$CK0n$?XZKDnG;c%5{2rqPZd$(jUMvrFA|?7xz*lobEf;{<~*;X+@+%-l5hc?lhoDvUZ+HQ@_2jQVZF+LQN^co-6@{r#7o*&Oa{m?*IH#o0T)Eal~z5DZ6cv<eyY{}OnH%@|00R$xT1;@1rZPG>xmKnu(c&sYSePGUog?$zpM<dcZ}tb$6YMORyj&~x}P5z!hV^{bjoD9Dr>gTJ{SClJ`s?!!6$E8uPDh=iXMR>zB*rpqH2FdkX7-Fg4<Ckp}6nq_+Kr0fB3bXo3O>09-`d>xr`KaTQ4jm$<l+?KbNqj3(%B(I2wAsk0;Y`L*z@a5S^X`7Hf`Eb0Vg(G<qrX6SVjIbttQS^uWE<F{7?cFUDvch$V2u;0nj~!5}ehvZK%e<(H!|7iu70gFwt#D?IB1vf1GUwd#+RcMoxW4=fL8>uxu1d=;1A0$?-K*ghSNo|go^+o<qY7y`kmM*1msK+{CIPDalryjO*}A0Lm=(La3;u|BBcT5kQx)vy)6SilUd+gA(6<HdX<9@sbDLC=L=UqTGO7Y*PFQf415(k@Zd4{#{?4^(C;i~T`ikwt081^xBSMNqbL1^jGS4YaNm|rNYwOOH3>tmH5=@M<%B5;%SMS(ovZ=k<^DEJiV3HPXMc;`7=CxN`-(cUdz5!S`NSiMZ@-5#${)=K`ISH1qTN{hLF^0r+F7-?krhmG>c5_cvzZ^fJw&Pg8N6~3`1#w@Qajt!K$-w4dN=^HNiZ{c(J>iK~CZFeg(XksEAC^`LKAgtWvgl9{GWu5u5u*!)`1sDF10NEXg1<*y?q8bE<f6%+4O}OO%vd*FMedc<Ak|GBs*nMAMClk_k={np4+}3w>nn_^j!&8Qk@0{M*JOn#sPb#R2H+jA_I6<26n^&&ORP}2S2Vd#6q%v5n2ZFtw3!zR_BY@keXZW8`ic6XS`j(ramwtF7e>4aF(j3e_3(gDx)H7j6Op-r6QtHe*1o-9;W-3yIHi;eRN9}u1=N=Sx`Z$f8GxyvkOLTdk+ElZFG;BOu84?45rIMmb`|pg=m6{ho<R>tJ%+Gaq6m+u8)(9Y(O5HGAY)F4sX9dPE$)H<1T_0$T>0#8tUGW*W2|~X(LOAUL^6_w_8nkF96lqRIkjzIF>EG0m{fp(P(%b<1rH+jATl0bWJRSIsCuC2`GlF^hux4x8)V{@jl&p1K?7E+)xCG9*XS0R>NADdg^#5Pk494QK?VW=1{m}EEVz@Y8N9yeKa@!=B6Twf;iGyDmKae<IMmBc0t6sXTm%g~*o^@uJ08V%2(OZgW`@3SaSRXJy2vA)h(bJY1P$t1Xt4K3C=-q_{BLQ5zIZd?V)ipdi1Hp%Ydws~goShR9rT$%9(dOgdY0zdsa{Cxh;b|;9HAQ~6URWP&`+3K0N@ljBmd$_5KXV&;!DbTkj~X4;vwg#wTrPPPB{H6cEr>jvY`=`j|T@-3b$YMh>t%SOGjy_i+O<q_>tGiUR4$qLt^bkZU_`HJqvdsTUN?gwf5d#jDdqfVicRWfJqQJER;BOe&`~pzHF(On1@_izjm4?rKP8a=Rks6P{Y2!4g?P?=!jS~56;BsZwt1&>rVW)J|l6MKJkQL5QBpk?C<#C2z#>1a_J=uqeGd&5!Ni<bSMp8Jx)iLCJfCBi`N9w#UnJQtRfZ$F2WrPGxL5f3e#u=l3JbELv(k<<w*P$+qZ;7jKwV&BAn&9OPIe`lmx*%m2oWi6_II250N!~=%C1E*oQS#WSu8Qeytf8o?s50NxCgAw1UNRKP(ImP)4yO(im<z_zJ=9DiemFwffAw*`=27h#={_afgu`$h4loX&ioF;wGpQDxcVbl?Y>eA%cOytO@0Jo<&$_zTD!^)PwRc`7hfC)KnaqAT6Sb><yeFKE4y^5GhnJPZ%{8X<-<h1s_t!^Ya}~T5-^(C2Wp4J**K!?f|E?7;`x~Gc{~YD1-t!FsMj@%ZP9oxitKp#j6?XjvZ951=~Phwuz_zjPLmz@-Yzsz|}`$7XUut$wcA?72aE^LG8`B!zV}=a-*J8KA@DtkQwaiWAwsMwQ=ZuR+28pV4Nr~d?F%AAxa=hgl;XKw4Lc6Rvmd_%6y6!*(y<SW+TBJB>^d)-HsDhP5-4JAImsJ#NLX6Jx?0aV<-W2QHt(9jhXI@i5>qJWQjr+QkkfzvPQ&;z_5FkGkX$H7Qxvgf--Tz(Jp+IDrRjz7a2cKy>T56F}$`zB6>kECP9h54s)rLc>-03usWkWheD_mN0Z5{19QX)AXpSA2ZQ5O6EqPSdXoTx0^%Sb2qPTGzzkx<5N8|_DG?EoAZey~<B)=XE@C#*aH7p;E4+H$qKkbRbCW-<Uo;BMJ0#)nFkNptifKeMkL*J5ltnE3lLC@~>Y(R$;F&6Wl`;K7YcA;U?jUUp;lWDT)ce@u;AdfsQqB<D>>*hxWi(1oP}oD36KK(J!tHvaIlW*}3G1L+Z~>q&Ohe(mHreilAV)*omS+CAYOX>4Kn6CTmiM9kN&;aVEyuV~jC9+Q_8X>$`5k^0ilOXOlE@d<PUUxsTK=#D-X-y2L_E}w1Xud?hYNu>OsMDnY==#y)YGX!CCTi26EXu1TJrBX4&1Y;0}%QU-j*qTG6&K1wZwh%S5~eu0y~l(n-W2?5?ewmK4YT*{IE(QBw3<Gb^H@$>K<P{Deg%9-)8gO;l&jY^J~)ItR0%Wj9^_KP7NH)G)Nj^YM#Ok{9@vK=2XhY(=AP%<l2at9HTAwtAkVw;T+Z9j`C0P8c27vi90f)k3?(;-9|O`i*h$vjU-o>Mp$jNYKVr~)lB56fCNanJ9_h2kU(J~hVC%|L>7fsxkDtHa7y@T&50_<Laz^6{JTPmQZ#&gPeQadKuu5wQPqSfm;MLuS4SW{xtw>=E$FsUMJgu7dFYOaw1IlH>$2Mu|F~q3L=U!9${1N(MR#eu?<fabF;Jo>6COQ(Q7#df65E6R%UM(kh48LQzgYUS-LL*RaNTuvrj%A-i_W>nn=6LPvkUF5X5<SL6e4Go*gcI#NUtNL?R6kII#9h*r$s1>EDR;=h(q~8nL$=nsg`!Bb%-_^WziwBM2RK94>&l$OqgJc&~t3rP!=yL-v1smqc{mbXDd36pM_UeI<lfb<4qye*7p^Jm>SHQR<MSg*a3~tK6d2L&dFlBS&qkCPP(kg2X1%=j>u4#OoI*j&e|+ZjBlW*TQXAO=SC+Rrz>jxgerltv%=6aE6tTtntWCi9a5~KE2oRj3EJgCuhHcnZy7wJ1cCZ}B3}=Qo^dp?X6()YKO0zw`xRq(hT2~vb^}-|deKN2k}p;NVbJ4<iLsBS<Pc0ZIfAvjrfUD8DS;5)GLb)92XJ8}FqKwgN87)TDdH2N%btv4F@T7$J-SfS$zBpjYF0J2|Gtxldn<m^=t7y__r2T&7*UYbB*&7AsJ%mp^(WwdhsOD5Ju@^AX+89h9Ebw5f3xY@_mQ6UCs}DQN5gRVhWss5qT%L5#-sRI;`*(`_U=at{4`J)gA-0I7i<N(P5}&LMN#kH7iL7L63A3kO<|!pF*_{o&)EL_@7JI_f&;WlXpw227(>R$r>zSzk*Ir6)%PAqY33?V>UFsc9IN!~`4cvE4h-?3AdS^A4a`yA00ed9P^_gApH#=sR&!IQPU4j)DV2?-syw^*6$AQags}}Ec=odZh$Y}1maL;4YV9oI2}mIY4Z(%wj50b5;@Ux3Y8+TFTrB)aA^xz^fzO;J>tqm{+D@2CGaPXhG5eu16|;kY)6Nayh~GSgWTcTKgN%iDBp8O1xI>+@Xq6~5s;1lb3zcbjSb}9#4!jvEuXRhFTsgf&=<+>%GT;Qt<!F9<!-wE%0|TAAf{3JwZ(eVoI}xCJQNcb0*xXOf^0(Xf%julK+vxKx`JTbB`DVZ1KuE-JhbX?EO7!Co7>BnMvHYAK4SxFR{s&{)A#4JsXbnaIjQ-ny!WO;sL3t?n00EKHN@%9@?YQ~jAKh1>iND}|jakxTZ=qWPk%g1wk;6guG{JAc{t^lT<avwge1NJo8HsD7R0h*5AZPQxC&7ZN9~kNIAnS!60Lc9YM7osxflJ=FKq(}HKPUnK5IDFPMP7-x9_oOUBc6WHZr%TAssZRKKeOV3!{zc}V@mf4=^!eZ$d#f_4jJPudLH#?C3o>u61*QLAhT#?dIce{$r)y?q#T=K!0q9$2b2~#PQKGrkGgyy1;-T;a}UofrY*h^h1v_|-AmiU9ch06i~t=%?S#nRsC`J*f@_b&d40<TiN~f+E)y3RBaAaP8@;>gAaK6q^mH&`cCBQL85{WR5*L7b+xm&tVF7J{le<mKybP5V&=qNuitvzsB}ovlr)(-gJSdXLBSE0zFD0Q3Slggv(whgROB|{yF{Y;9%N67p#2dWQ3~7m9nc1Dn-}kA}d5-~&tH~Z)isp*<b<URFHl(wqJnDurPS)-EdW;1P%>jWa93BS$-~+-E^LKuPpXeW*>3I!NUr3<C6KY}<Wpw68rKNLDFt+JKPZV{>!m-E-3r9Mqn+T5nSSmUxm&d(J-a6d6Du%UfMH3s)U&f%hz+c5&%#_v00$#SqZ1<|MX+nT8`cYSDTNH=B`G9!;`39p)I7Xuhum=%owm?4rz@7`6cFH!^yADbx4`9{2rgKF>6HxyNa<{f(&_nW{Mvk4_?O7!X8@i=PB+)&#aM<EN$7Fk+5|85X#>{CuG;#4YZZx&8<i&fV=G0^~%6gPcmksrbEFWj~G}$xVdrbwXZp1wBYtyZVC-kV6U3*Y!YhyQhhPjumeO!5eX-su20>B+KS=Ufg<U_^TWe0jJfUpxqd=C{j@h?Rq>+OTJ7b-&|fC^V*;)l`9ygxrPYhmwo$_#v;`_@PLA~#9~<7&AbBk}ZBVtsw&x67e)3=CxNXx<h>U*MfFku9)NfFJxFRXh&6l`?p>)xY*@W3Im!FqkF)O|$@Z{2aa{3EYC4jde=z$y@7WN{&M@q*i^h_#S@|9`R6y;(R4BTM$s~jxufP$80T{<!{kF3h{+eR?@u6v?>y$8GhX?j`|b_;xigSu5w1a`bIm7MtbwIm!VBGoD%l@QJp5yrT`N%r76ib7|Pe_E#FC+QKR=ousKkB&Lp*NOmfA0pbpYo<SEF{3;ph?qY(M1@q4=@M~)UwSsK4_MpFYh(fI>vx5<`SL;iFNksc_wD$psReYKCBz&gjh4GX&kc58hVcMmf&{HnH^wcVjMt;WWTVqbIY+<!x)@KNmJ=UFBPBdfME$PokbEJNWYtR%4+_#Pq`u3Gt?-)gP6!<V?90KQ0aEaz4@Wh~ZjsYAgX`V|vSdnP#4WDojUT$MP>PUT9w6|AayZAXo1Lmt5h<p7Ry9j|@jy+ru9oBi;T<`bty(`|+L=8UNV4X)zK%=dk}*an_Z1i1r%q8LG`pD1WyP9hcXxqm|`6S3_cDiU|O(U|W>w(#sYfc(x-tjKtCX^k~b=BzU!?>MAL9s*^hM)$v0*<|t`02oB<02T=i^zr-?n%ul{F|6@j`Bx4pl?HlEfTqz>A`#6*oLFAOj6pX3wH|&>z+4#7k{^M$rJqtb9+|-RwJ5jY!WGDqmcWS3oJf_`Q<Z~XLb)qCsXku?l3ApGbfG5SA2Ln1ur^nN_X5$l`S2nUW8(44>>R9_C8$93Uuz{|gS&hBK#Lpm!1}K+1w84=_9La&+g-)ra=XejB#&)|Pq<b&Df5N@L1G~yH|h6<ckAxLZ9B2nIONXcw~6Q8g2a2qf{_J@ak9cnSnU*9!>}Lc!YgAFh|p{y7QesefvF_MlRhP)ujDH?w9qjX8ONkQNIb>MOwV~<4q-iKnre1iZjYHY0~YwCJXg!ilPYVVn6lQF={WK#Msec=>#&fs8+i)|p2nf4o1`>uL*DPaI!vxFId8H!syI~cB`XT{tRpRvdo-+i?ItqW<qQH8>A)PegziYZm`SjNDRJOD9c4Gs;l%A)Y^?|`c)%0q=1UuvIYo1Ye(|#@CWuMc_Neq4M-nUw^{q*WpM#eeCV@6}OFt76hu0^#J@W1yyUl;DrN7LKzop)D0#sFmYIM2}z`t1qb-JgYE`+Tb!Y7qmY3yKku<ixx`IBgAsrR3=y~D8hSd1p#GBlE<2;PT|dfKXiv2o1QQ)o-c#KP4ABYKTPh{f7{1h@}D`1)|wNo-dsf<mE+%h(1RR8DJ@zdu$oE!~_^2KD0fONtD(FPh>x-xc)b904|Dq&fu^tBCXvvH%8e0he#eatjgin5*;q%=@1UlrSepPhLC9O-mE{I`4;YSpY9{f~q=gz*IPvg^kecXbZ}Db1&YINbTKD8egC2Pg{Mp-K~I}9mMu0D%CRGS}C*9+W|@BVjF0v@v0*1fJGO2L#;UdWncbug9VlzWrxajQjv?lHjY)}O3o%O*C8Movm^a3n(#9)Gs$EhJ46AkwWN=m9>yEl<(~BS4*;=5D6`+=-j!rqo0sq_$@qNmTmVwC$}Qv1ta<{diHddB*f6>SL1}~{_vVIXbKA(bIN^d|QgKf?1(26#R5}oCs!oU#b%jJ;PETA(suqPoX-|vd?(EJQH`iqS>^WV?#I%n7#k6zJ(VB+bYIGGNgVmoIwWl?+vpDwEK@xPM4Nb~#9bwV7UVdw=@;vQQg%fT-)*%gG#jKitOtba5*f7f5!bfB<L#doVzt1*n&^?l*z@0B^xI`>M2WFDbwJ}ivmHiNqNaju{eIUv95~*MxXwS$3snv%{qe=z&7tI8Mps^24ElQk2x5jBAwDecOZq~5OE|gH^!?2r_gemQjd%(4w&uO=R4Ow0y_^=9nCD0PFtCh-s5~-zqw!M2(>{*4F<Tt#d0^1ZT?Vq4Wj!Ex?dx(jEPm=i2Y{*-fhyx24I1r`CI?DS~8p@vyLp%6z4UA{UcS_>Q_z2GCQaaim{SG2NTk{T4k*jFA6EGV~l4$|0*yI5v6iD;+V_K8gTg7QZlFF5>AukRzB>2=y1rt?h2y3Bw6ZsT38-bgJh>6NxLupzMZ7Xhp@m9eHj_*QW@DgYvExE7+e#EsrJ*b9D7PwoZh49ow_#$x^v4Q8QcAH?f>yxl)unBH4G+aC3Ad**2s_0pObMN4Yi{4NGMx(YTm?b?}m+zIrO7&+EvofB;1?Spg>onR62x0$flQ;}Wn7X53QHKL6q%}Y*hIKryTw=x>wE)H}Bz`Q4y<x-s2xXtXe7F|eP7_p0DiMB}=1|6E>*v1&OmVd4NLtM?Y6w)t04kzP6d*uVvK-tFbRq6`hfWYgfiY!DDN{-^m67*o_X2ht)VLx69swQ!RPiYZ)5Z~QMzRO}ak^F^B~zJ8$072hHQR0x{xVTqZQF}|=LnhL6r;flmX+&^@#~hkeUoOSRuqY7I*W*tuBcK)B$1-7Tw%wgMDF@bQGGTd_q1K3Ra9tZQXGX|977<Nv==q3-wgS4i^z0&F%2ZzHdCBOHc2>h6q1l&$y5W!T41=X61|>{M?8Gjjy)~pkRQiWF3>`Dhc;7)OKoNTB9hWgqVUSoxk(i-o~kS?BW*$W641RPvnkgU(va{qMUb$aox|y8UHz9Jq1VeUvdrSNzcOBfEAfN9Fz?idYML3hY@%JKVwq@F5ABqx4oU5sVyTwdgAU_*r=dlnMx|VmrKCIG{vMt~L!NG#5dHI(qMnwE?~@${H3U?OOC{54yCJcRVj5MhXJLjd*@+!KI#H#0Xg=*!aKxU<Yc7xRGhz?xm<NqUxgYCH#|eeZ7+Sq_eszi3b$#ZD`HE#EqUyvmQe}@iQ*8L@=*eHFn)1o^NO9zWqbY9eijXrsYn#muDb9V>mF9DTV!?4vj0lNd^KMu_UL!=;s)Vv`s=|e;4yQ%E%c<X{X(O`o99Gjq8s#Vv@08WY1x9t9PvnDIGi7LoND+}2&6UrD{cJ?RFK}ufBDEruQNE#Jb*emiEOdD$X2eNfdUza{%RZ2Z8E!8Ikw`C77Shg_E*o)?B2^3_O*iW)TxHr!^sAndPgcGqQzzrnN1|0pxSq%{B5V}hoLcA9ul0*}PyVLd@<^rvJ1rj>V-j;Q&dMlDS~C*uq|BL;IKMjodMb`z<g<HJ_lKnkx9jQ(3)h*s3*BcfQ!kMsll)RuImuTsTtlR2Ek|u?q*#epHORt*ENp8SCsJ*bdSijEI{DOkYB7FkLo%G#heEU>39hqKd5vzS=2KD^%Of#7m3_akg;5WgG4)fm6mv%1BdWK?9TRy-LSt78Q$><&h}+LlPmf4Xwfefeev+!kDV<3Eo<=mbY34;q<er)s9Ty9=X>^$;ubGC%BpP2TW-+_<4$br`nvpR@MJ7`YyGr%)<OvQX&dycVtvn{u6D?{oIl3uJrgV>6GeW);MU1$wDW<K?XUM8jUn-&!N#uECQd)M$pej%1o{Z2kWQ|NnoljiDgbIfWc|l-7fQ5_6Km=5TFpv!rXsmfy017Z%aHw!W1_~T1Fl-=UgAKsY!32g4N(>S}2nq^_1_svKFroE;fo#Aa7%U;Qf#Ds_Vwgi3HUNb~1>PDqp&|@$IEW(y2@Dd4GEAUAzy}lnXz+l-gh_~ifJFqa0TevYK*EHm1^`SA9(1sS89{>wHifW!xDP$Q9uhckfB**^aA3g>J5XSl5C#BX0RSHy0*JSO2Ntl*OKiY_02U~wY7Pq`zl@M;M27|d7{P)HD40M31`cRhFjPTNFcVw?M=(NUK%p8A3xNv@2dN-J7w8iW6)IS;009DrsmoG#a2_QUCQJV_Yz<#lU$Qnx%u$fp7#WpcHO}7LA}P-+%9>`C@w<h7qv}64-R7$1t2Mr6yH0b*7d_*tl7G)MO?RTp=$ayB;_Q$MH<e6eap@cM&a|dM{YH#cg#Tz*4+|x|$j2YcGYmSdD*W`}ijVtl>XD+Qig-ds@hDK$%)IKyh>EtqTve)w<wRx#h?c0d4KC~J5%d7VL;(yEhKT_&Nf<_glCiP}B*BLh9v6uVM+WhD7%Bx)DFk96o<RTuA^-po0Ag;055Q=VVi}O~;D(s5xtaIQUKIp6tl4%gpx@~#3Juvy5bD#kNIZW-6}(r*=!!9-AP%MU1cglZ&8#K`bBcT&5P2NVwZ4LlOJIoP9oia=r;jz+A+xFyP6Uu}u|nP@UX3DE2*X7qr{E&Wt4xQ#CX4xjI?x0X2|jf!<_^?{p-iNAQ=9(xR7!oBBAt7rA9D+#1092b!qu0$+5r*Vob_QQ!ryfh+=yh-7Zp{OqZf6@J>I*E4Z*7O9+39Dvxu^dux$}Vq;OdgYMmcSTaZR$9Exokbm;*g^r*D^4aU%@b<V9{wIjD9n6QsrqY;@-&jgjayizi>nTEhK9fRohHyW<#Jy1q`;--RJRl6_qT|u+N3tEw0=2IKW$&&px^mni-yk^4uH_v20h1J6G%X7qT_l@+1a#!81eAvo87=QTF6d`719Zwvk0hs#)gs<>}JP!kaaAnzfrPq?l``fueWMUS>imm=SMlek@V<FcN@~@Ay!@4^-L_gG?z#>RGr(}LJ-3uqBk2?AF!vzo-&)d%GhiD$vnA6P9w)pWP;}`t`qd2Kc4IMoM{2_SFTGN1?rK%9N;XFX!I$pR=Z3_ynML|ZO2B5JBIRi5$R98@P@yq^yacH;&npOXw3K<{r1mKGxy?mP2t3cQ;cSm+u0y;3@8OYeukP{&qV&5~(0&~!U`xgd7h-Tbz7nL5|uR=2{7xf4aZghWX5QOznk$EyJryvW`3VC67B~}92rhOzy1GX@GknEf}B9LgM>h&kyA5cf*xrz75^CY$_+?pV)Ck%OQAkzw%iMSqZ#B=I<qiya<VmA?wZ8gh4lNefWNShl)hk@WRvE|x#gL_WX)+b@(OG<lJ!mY|gScq3M`QzBe7L98R8i4F6CLYRWAoV$-W9|8ItY!hZCYvVpK(%9+%|6oj2~*=X#jzfkAYOm$t>2MwZU(qMR+|!)0quaK7ac!cN;jOun%$C;z>%F7KW6M=Ia_mIi^p$EBmy|g()5s+eN>2DnkW03Z_3=ck9>J9AuH$c0cy_Q;!;LZ)kk3SYh`c95m%X*iYt>4Q%2?x1jCO(F{I~UTeL}(Oq^pEO(Y2GxF8O!0J4lE&FFV@^v#$h+`sA5J{w(<pTo*N)?;)zaN62QV~lcTB9|DB@=U+6kPgSUl}lE4qn0uYiN*qK>>~yG&JOW63oa;DpqFj8jI1gAhwk%^Vnbrt_=eG)l*%XRsd~KSS{&g$TiMURMu*#ye{pR$%EPC{BxlgdXx}_+*wrAClu-8)Y@g*SY=vaowXeap)s?xF&C)C+w;G5^<G`CoPZnZ$|LEf?ED18Jn@o!LSndOPr1m!-`hbLYGWMc#z_cTl@j=pPMDlmp3`c{|G9c_RbtBPgXPQt(WB48RB-<Fc{4S8i18^MQb(MNU;))`KN&u*4-!J%NOYEz}WpOJm?{Sc%^K=R3RiNqbR++wpV{;Prx8RSKr+O-lR{qQ!go*WI3^X*Su<|3F;hf?sN}<#7VL)G#57fAGnI++Z%B;esIXv_=+`il}5!3N0TkqR+9DqX~5OCS*wiv|M8KrXx6V`mbL|{qRXbCB9Bb3x|BtxPRSaQF9#-Y9Yd21VQVYN{k0PEd?3%?M*`Jx}NQ#%wXe**?2Op#`%a^-@=@9X0T!_fel5?G$$hbXDtmDKk{OAwzyAmM9!i^`D$r+v3zfs*L*9}=w0Z4=Xoo6==|MTv+3RWpY)x7-eEwC1mSo1Q&hl7OO58J4qL5p|dW8O+S*WTDhSwu;Qee)C#2X?l5dZ>=Gja{xIznjsh5<tB`zS?~yK4M?)ef^9IPUk82uS-cu_$j+jkZ3Ok@;{=2mqqL{Dx%?yczdqtJYftyWT?rnT<UQ!Witqt-ZAicz<S`8cAqwth>9?sa?`#sczK><GAaxdjz^giG9hI6RkOdBoU3=gd?7+tj+%oOzE+@i|?_^PfeT7k3i{j13gwqjEl9w?>7{ipMfpX##8~-a#1iYNG;!3NuLvE>&<C${7kzt}}ycOmkvW47b;yTBfhU5?hsuK*TIIM$=`8JaVoTCbFZWTXI;M%(F3r11i!=|8sgcCH_=Bs)Ci@R^Y3%h09I;&qmaK&#T$Rh7+X3lvB-NL`EIC1NWJZzW@ih)N+2Eu5;Xe0g@P-0Vf_O_1AGMyGf5gK<?FzRlnI_&cr_f~(XZ7(%CkEmZ7@p$1Kc#b$)v$ZODK$j9>mth5zIy0T!(8MYx=8c)FKmhZFGdYF5_-ZqTiAT&#_i~inDF0`ISC2SEO(|nK{RcFz?JUN^?`&|^Um+PbW_8kP)TBy|4^28=EqppMfN~b4yi+?Js6f#wv|bv>xDZ@WeLFW&T(lf$g3^ZTMJSgXPUuaGwO^049ObU>Uv}Zc%g@!?z}nMSWxwd$0aKX^$0*Z{xU`?LD!f7o@chisDM|rOTCbO_FmX+^cW2v2H&4jpbWL=9_=2UQ?wCoQkccL@*P;#$$idZ7BOo$wx?#qg7#cJzFyw!poj~;TS|BJq7%NQ5Y*i?Z7IW+L|2-d|I0&*h<lt#EsyrecR=Wyfxw#cFd(e}c*@)~HnNW@5tKv^&On4YsjnsW<I3gBDt0pAPo+fI0)Xvs@dg6Vg_B5ciUl69M(I82p!<RkE7eM;Y01#L@lw<@ehy|$LyLF!u&MkiZ`I#=ue-ZE8;}9MN$O!G~)XjH>c=_o!y~x^z7UKD2q`V+Q#c))kIXN+8=9J`<A%$Ifaj=i#rWe4^p@T49|73S4_-eR!HoN{aMRk@bBLn}BZw2BT&6)F4kOxFrp*~FAkDQ->rl%eEkfBG972u8Fvb>Pi44`rKSPV6ec?Z*EqTQ!vByfFy@=Nr6N+#*QdH%U4ifR}r2840|`Qa*|p)F1cuioQT5TWEBe86(76S~;hSIDPQHB_*pyR}(8;dN3%qUMLTu(Ir5%>5q=_|{Pymm;6(HMqp_tN<Ts1!-m`xtk`pwSwbf{U%tA+M_7}Book5FvPZW-C-&1?jMm#x^hX&)flp3XrP_d)|+HPDJk@RcFY%z2sjgcJkTKnZuGL5GB;@Q=r+rmja?uth7Ss=`DZAgDM9m|!b1Ay?iRf_knK~TTI@qvU>OnNr>EbNVVHUVk`PpQN%G?m_a_tTB)Y*790lbS12i&ZdhI7Sz~EnK)Z!#UO*C-!sl7BeM}76E7viDRoB2pw6_SG=kC)72fLLauQ@>HhYe01PwgBk!0Ro@0f<%y^`NI+Bp%FJN0So}QTmq?q0IvzYr6OA!q2h)d(8@6x`6A1C#{jl`dIn|wYzx$$DLE_596*EMYxFz|UPh0kK4}jSC28za5yqnb`W_Un@bSjNM_B?Eu^(Dr(aG6R1{B<y4F8y?%yWG@W&P{7Fb<AoBGq<E!~D{X$t9_7R}sn{$DFK+MA-l(5e<^obTgBDKq^-QjkL;#cwrS5G)xDbTmBCtV_`uqATR{YB#*XjW5_U!M6X9&70(iS{g4b7_DAHDU5N^d@_OJCu{5eG&)~%3g;sz$R#=Q6iU3~|fXl+j(V$Z}(p&9)%Bz%&CVKU6-WF6~MN7_9JpXSSARc}wF^qEvRCGMXO}&@^(I9Q17|KQa>l%cdP_o@K=tiT*`|a%%!-%>94QHs?{e!;n^T7|)AYyZvYJh3rI5U}lp`Ra}x4(=WLC(aQfBKWFx+i{3_-|C@+p<zUcfN%`4AT|FIE=#BiJm>bIYFG#mAhVoEFnT_aBr5ehO9j`VVx13{%pw_hAN@^qGKKUBMu?!xL)^w1`r^7;UV&cTY%@YzPkuTQ1e+pg4}uxNb(Yz-2=^14Fl?RM^;bf*#2*oQ-=XLlS~5jdR+PyiN_VBz)hOeJ!2pf<@RrFKZdhta`FELZ+3-%M_~mFZ^rQqkbou;?H5%3iMAl`XKA|4ltfeOf(2cS?VZgB9+-hH6xG6kjmgF+`TvbXfK@#$d8^fhB~G(E{7Fa;{e$pNH{dj_nDBj1|JP%}wvvOan|Vi&PnlzHEdtLyV04}L1B4Ck43-Qk16gMlwf9y7k`JYTND`iY)v?1U2s<=G0iY4d3l`Yf3qBp<a5G|QCh(On%|W0<6yAfjqn+V}s}cWI4)!U(pAFF<CS3^xlG@CxeCz$sI^hAuNR0safe7!d5^9+t2*X*VV?UnST4{P2Rhww_T5&pZWbTf15D~t}l&)EwXKrV7yVSGoH$4)PE<TVdX5bApGZ4(^Yuo3YLnJh#AX0YCeER9cn*}q!CL)JH#tv+UNLqi`U3xw@CA_O0;>M;7565qV=5cAxKA=G&6P8U1<-Zrb2XI%e9)=jaq0V3$0m%?cs!Uf@peBDgKx42_6$H^U<xfd2g8~5P6?tQ3wND-~<Fe5&bgDp*Z?LH%(DjYDYB2n8t9*2km?$XHd{rt$aia$5rE!=qddArfxJCD)W3<lSGI986?Jbk5KPCuh<PVZ~hU_6p9kg?V@F|rY`s-ojdJ1YrD<i5KkT!=_eLGx6r>Q02+C*dk6lLlxz^GdOad9z-2+gnnQVehCJ*vKG-6Fw`UiZ_D)#Jh3bnr_D`4~^iD*CDGmAJ&~w9DJ*Dl6avKLF^>S4wUt_u8yZrKQ6<Ehysx0u>6t<YN%s-t2ohC9kP!Q<Q%|Ax2UXjZ;q%01f?@{3FC@sxZBvZF2PI2DG>-H7bkl+URJ`@cLEpIX0RR9u$#O8h!yu0e9OB%!V4rgLEV<#g4NL`AkCP!72_VgEYva=W%>LCWG3Hl1RhxISynABaAHV6UNi!D)M#CDoA?9aqwlL1q-lyxbLe<f)Ly#rr-7NplQmy*PSoRk&I}RQ*`i<n&r!X<*4g%Yi`}i+lAYuoR|kvT^k_jP}@e}$mD*2@r6N245LE;C+JxPO)#2sfi4}G>Z31CMh&6U7adzk9{o-~&1JQscO8|3gBReXF)<ed5|^K;j(!e5u*p{en<71?d;mjh0WdXlXOr|Pdxv^rKj#2UBF0EPSQT=O%+io+21<XO`xp<}GwJl75-sxJsfQUys20hI{e)O7d{iC`N<Z|s45IUj_9j2?&duIbYqYYVP0bySKpy~%6v6a>;#IKLuNI9)O7q}Ck60y9$2Y1`bc$VwVnH8Zatg9-g+7ms_-HX90kc|T2$xiJ1_i4U_HwR@wI#SlGu?9Lzl_Gz@%EvIY2}j23>q`J8?QDKTwa9X>(*9f88)M^veUd8b!JBb25DQoI&e;Fv{x-1N1~1<2;qdTKJA_N$wnHhJwIPEQBY?45t^H_Z)bpc30*rwK+E?($m_jZI`4~vCs}jK#0f7Znrz=DUcB>)L$i%108@JsOy|60z%8)`f8hE##HqCs_CjOoVv;EB-%o7joKp>dRKr1fPsHK)e?LI|d{R!RglVn;@7Yd``sD#*o4Ya5fyVUW4P{=|F%pyI#~a!49X*q|6xopGa~3~-GYGdwq6e)cTy=oAcj!G{8w`u>Tf%QJkNmqhULOB;yCGX?Fa6N40{=nW3R!WJyQPZe5Da$Hx%)8u+xQh4tpHEXL21)X-<hhhc$LFuHRV^(UjcNN7OtenVW%E70Sg!|u1_AC%=)dJ#L-jqm7?`~Wf;%_IO?7Y3&6-M5)FbxuJ;&p1bTEA37)FGgx@!fV4Vijn%Hy5WvJo*xLS1Mp1tUK8U&6lAo!_}TgWT~*1P4w{`H4nXMFMmBYVwC;XmeM{gbTJ!uG#tE|I=>uGnfJ3&_nx-94DYAPiR~h*R2dF9_iI`uaCHf*Tvz2<t4&IvT`R3b4;7v1*uB<frQ<fjwGWp+&FP;s)JZQUM6z7T1JKOdtY7r%<d=6Hjo6)W;8`RmNt8ISBim^}pS+)WMendcIk#D-ihe>v-S*hUb!x%aA&;mbg|2dSBpmg9}3{d#o!YKMWUlA1Dx30~370rYZp6K1UYE8s$F8&7^^;G>9S{6IzMRaIn*=-jW>}71JhC@@T7t=F2bPh!`w-?f?=ql?(y;fu@<?4Y2&U=PP`lMm@BsOTa)T+|-fYU6S9OG}PfQujN$Fp7!d<v+W2TFEpsIQh60zJYnW!$$&p*ghl<>TsNjhv&EL*YCB!~ajU}ls<Hc3nps_PIACf1`}hNNr(h@nFL`ZgvX*@9{*~i$PPF`k{!Zwsa^8mq0LCJ6GGfVzy=wZqJ>;l1-injOycn#opv+T5f~7mEOpdl0fmpgQFv9h4oX0ACAOxzUBJqM>W+$a7)htNiD%27?1haGo!K-+L{r~=HEOP|^O!RBHC~S0=HcXiajD=MilP@EMX0S4x(t!rleWf(L9OjT7U+R-qvA@66W|Zv^A)!i|>mbzqNQj2VHEXbmiwU*is5@AP_TM<sFusN!;f+versMa4FG3Wgjb5F|NxQ|i{KH4ISOc2>m@P#BPvdm_uPcz&+zV7)+mF+rej`AdXxMMWZQK6PR>D5^r>j6jGal0HfGD<^A<mozty@YdlT4Y2lxgo(11XpOFRu?FmIC4e!vfFw_LEVg1!)EaFZwfN=g7V9+fD5pqxS;|({t(0?IimY`@yN%xrtfE2>U@f!RfvHZwTz&@osky#x_A1-2}I@>5tC2$$5keAdvSwN@kY)CMX>sP&UF}#%`TTqwx0rF}6Nv>2;}PSv1BmxuUCOT-vRvmJxX^Mi~_F{ad=%xbPYJ<-Pln5zV8KQM0Gx96#TMapAP=4kLVbs*L-huFd1xH09{p26}~cL=}Sx)vp|ef2C6g22%{E<J~=8kkoquXgj(?=WQ`CRufrZnq?PRVyi-`s@?AF{u=s|uGtAbjl>t@$#U}32ztL~sFq0b^Y-`n-yM9-jHTolF5N@t&^d&|gM7$Xu5)TUb~k<O{^_Z}o!<WYW9I1Myr{^DW5-6=kAdI2gzn@2gVDA1<q5j)zKxyabM2zT4U7c$WP#Q2P(j1Pg9KD09wI<~LX$b21iwwdQ$)r#mH$Bphy`zESn3K<-DoS5b7x+4*Y6v4Tkvsuk@-y!LU%0TKj|Rff5pY7LX|&~WQ4M1c#XveU-G+j=<NCs!q^<NJl5!CGw;oS{NIuJqr3EXk|W3N$c`_1<nF0q!?%#(bM|G0&Yiy7&i;Cw5e}-Vs;W0#Fe2mMG0xCf2rbfrsi46l4TUs>g5|jhjZbKp1Ph|6v5!V!dYWL9{G^N@A8dx~Qa;a#KgrVZSo4=|P$Z@7k2GUFu-#7$pP@e_W69?T<GZtKw$MRP+|IeFg-|+|(G>#5cCg)S5g6Jc7)(Sw`t04#9%L9_%ZF@f-a!Ze=`fCcENOJ4FV8vQdt@JK;dpPe`!Uxe@-}K!)XXp|oo1`5Svf>@SBgA)d*>Quzn0Ch<8$r)CwAN$78-V$k|0ztK?3hW*a|w^!611z@zyX-g@#=fP*t(yl@bI^EQ?doi<GInpBL2%heGj-aVl3OVw`1{Yqk_NLrWyhMMYI@HLFbKsZc5s3OcRIgrefXsbI`qVr!jQ6}lP<n)(w!lS8@`Nz_Kg#>QGUBpbVx2c=!iIb}tJ*mdkhXH_H74YrZlV2w069Ia$qmWEjv3m2@pl7xhYM1lc^ZH5yG35m<YVrwfqDZ4FsOWH+KEk?39oV7BQRB2W#NyR3bj3mP<EW>G4Yh^MU(T%+_jKQ2OQ7Tk2OOdFhVXekQr=`a`iAINaJB&f<Y{kUWp>{HuSZ+TdrWw&7LcRynPMGCIO{feC8L&khc0rd|Fb>A+#xp~Eu0ehdqyvZCfE}Lwq8Aq73Dwf`fM6~(G&CRps6vnDLLe3e79P`tCcVG<T4OFgj~+DPW6!+(hSCTrCAZG;!`KB8OV-c@l8L#XNYI=VCORrP^gYOfg*ZSipe)x#SvF&1#>Sx6qIKN|2TQ7fBA1xHCi%7+NLw}MhAlJ->#Q|)ZZ4>|1W2_etS2W5pay^*2Y4WW)nF~az`)|URms!AHlR>+LIT=#UDxBfo(a+LU@F|EE~ZkAnt+~*2L{Hfs=l=@?b0Z#6lzlFAYd`pLE|;3!C~To03aGHmRbs?<}pWvhX&sOF;UF#?ExVJKqm}k(LfaH9PjW;rQ{)TOn`uf2`Ka6)-!{)TZry*$71fp%(Sn&Ztok!fkN;-7r7_rt*`gJj_<Ca3&>*PqCK+52)Z5_2br7oP!>EH_{HhCCdWIpS@5<}aC1^HrvTihQ4<h!{)^vI>eTO|V!XZO|HJook}LmByw80l<mjMt{qDgC-M#FV^7-U%lI;__DK>QJ(~Isw2RX98d=kQk+-x#sde42~J7?FA@A2icy9YJj{ajBKL?i~#y$l^bcPHKC{SbHkxCPe*X}U`;7b4Du=$g?pJa$?71WuGQndHitx=$2&Oa9QTEMg?5`Cwo?7*l0LKcW~4<y0nS{tBe5V*|ZXd1z%$$<!DKk~GSOABFBJN2YF@zIT$JCJM1;kLgJw3^x08$k_K}W!uOt$fD8cuA6ph34R5(OmgTg1wELjRd#;Cg7GK@)fxsf;Y6tiTe2pW#F`e&Qn4wD%GcOhRI>I}-KXs1>XY&#N}NMD;b%}JJulJ!$4{L=J@I=+W!RG_lTE(X{T8~!MJv6zj@*oddbEF=m}5V6B<XWVqSi0F<@kD~lW<GTC<!5B|7I2il-N!GIyFNHPZs-+{9&G$Q@4ykmo1fH3P{<TCy&J}WSEt)fVrS=VK3`#*;2F;E_0U3UCP_69FnSj%TZ<trF}Y_WsZ@Bh{Uns(cG|h61m2v1=&x@Vt!lUEGI>*H?570NnI{8Lxl?L7&NUwjdFo95iBA?Gq!h5*1fz=YK=!P4#$?j3FmV8*3f_$XG6i*ZSYU6o(?m|$>gc$GQ==98;ZH<fZF?u?ac6X=Jia>!dMzWN`)yP5TFO=#zHZtvUQw?N_c9OWSD3!G^<f%_T_MxhF#+J)eFX1OS&fKvX}qDrV(kV#-xZQIGoIk4a=&9Cr{I~D1auTqT<21bml5Yb|#6BN%}ZR^X{9Ie8d}MN=eu;H<46K(=bv5+B6KqRQTqONhE#8swiTSDru_d45j<6UdD7(EcNj0R8=)8imH_TL63-{OsTE*P~LZTI@WAB**Q}PvPnS~n2Vi~Bt0NzF$-;83u`5avlJ{5)3T7Xy3SU0HFD7krLxi`k7y33H4<N~a#bRpS!pD5iD=H`%*oeI3=uR!gk6=SM_?2dlUOy;pb%r6N=4GyV3{yMf&>T>tuT03RUEtV@16z*6Af3>4ihNBqdnFFkH>;wUJ#Ei9b7<);CUS7J9yKBg!m9-fa8JwrUr)#igew;!2xvd4G-}g#0_**Ff5A)kN+Gn1axrNV4^G!&P532Lj%VE3|N3IAKak_GBzp?-wh7orsx1=!vx_MfICf7gNzOy=BYFqW{L2g+`#bz<afZ10SqBsaszV&plt9kaNq+CumENRB!I949&h`jdvpM@lSA4&@X)}<Zwkl<fsXjO#QZjMF$^^)nM=~mGN9;1iC^=3Ae5(F%3}80j4X~#s~%Nl=|&*RqunCs64@P5X6KE;ND8O1A8~3FlW0oq$@Un9^o{jo5ry_eOvGvw?Y5Nl#;gXhR)etKxB0A6i+HwaD5x@62#4wC8vChrvo0tEf<bB#5o}>5rYm40F&ANk(}TdfY=8HK?g5<$RG>YxQ>j#1#oCR<Wp_I`I1_?KX>~tZszY6%nE~2NW?ml3(;^FHdT{Mt)BzBQbq>OAu@^ji({p~`&r05%3)f*Kp6la3<aZ3!jY(`xs!`TIt|P-Ak8%eC<QAia&L{N10Wx1s5+LEZ@Xe4qsDE<#THW6S4H1P2tieP83J?GT1mK|yfk4x3Hs74bW)9!ERrwtyxid3Q<{e^z`aQSs-7))<sFxUeC`?qGL2mLN?diPBHcbu2_UC{1@4Y8)^3`q)If+DblU~0|D*NMvY8CjBt25_AvNq-@*|%`xyMC_ebkE~%3SJ<MGjP~*cYA__3_lZER!A9|c#o-}D5S{H^UdcIG>Qyp0q<C)v-~1us!$<Dv?&sID3z5azvh~Q?LVw|s-{T=TLoWhs2tfra^lp3E|*I+-LuD9GFT=wDEhT#7MdclK<Q;CIkt=?&^t&u9nV%OmG?Pe${gp$lIbio_4ny;X2*71=B&0Sm&=86@nDcd#3o8b80Ye2Z2sb6a=o}3?A+9V8s_0RIGhc8l&v)brG%)Y7n(8?Pz2*Z03aTai30+8I2=tv9L@86)PaYTjg18gB$b#v#X}U#D8h&%1{eT=fk4mz02ywpKUW&KTJPPl5SOs!y3n~y7lC+!=V~to!!PBB{4K5i%^8iklBIn0z%ZpiOzo8Dr9|iu&X+kkM7j*Uy!a$UcmIqeMrsU(m?uohti#s&tYn)S)6z1bTj+^jk^h-Yx)gMILL8x8OulC6dg^5!Y1UP?PMuX#WA=K~=nZ<f?{HK|^qzw@ul5<&*_$&k=;VkW@V`wv!fl!yqkA+r3mdS4t!c96*;z2~QyeLTvT>v_WrN&-H&9WC4ZY5Z5xBm;*m(fS_>sR0@~XR5JI?a0qB&_CsNOZ#kZ9^u!I_G0j(V2l&(Uik%OXj?nad;}+*rLk&hn+a;_^K*Yr4Bs*ZUi*VzJW|=VM~$GLrdZ7i5s9dFDSqn{>Nm<@o#1rKOJ*a<~);!by4`%E?K$fa%qTVi;qsjN>R9#v=YgxEBV%30G1OMJS!I6H7Nn3i8h3+=P87A#5Mk`69#G=^GvCFbX4!%p3AX-0C8s#39X-IJz;LnZ>!4rX`ru^n{Q?9g*=1YO3d5holo-KxCkGFot3=pJPrOHeVL<85Q9vOtj^&Ej_}m(*Vdo1V##Y%g#B@4!}?4>_fG|6kF}UrU)`8;C`?r2;m${V0aW-K0L#PNW2QW5o_&>{Mmd(AC~ft-W24AgQ8>X%yU#u0m{9(wDj)ORu;Ignpq(~@EL9X`erXDSv|MVb(VzWpzp(d4D$?OYckclEs*bz?4fEpgRqmMm%xt4BZ_bQ?g4)#p+HxNO!0z<l&$E1H1KUC$7W}tdM;W`7#)zCO#6GB;xPB;ig+dFj9h$u$v+=s{fR^*x5j9zUi<Ao=rrCwL}=%#A{9>S>&CV9M%d{Iuuy18iDN&Qf{jJzsP0S{jksPZ6iir5TPKs=cBm-<=L|Xr?#>n#dmJcGK*utYqbzGb)O-8}P^ySmWBEj3cu$<%fSV<1S#g?MSOcJRgHt$Isq`e-4*N7QJOcA2wHH3P^dc%P&FRyR9dqtd>%LFT5Jz}=(la=1bwhff?NoU1Eml+i#7JML8g78CkG+E%PHO2WQR7A-kAYtVa6Vm>WA0m=WYvL0m>7DjUg?bzA1eE=Ss>m)TU)NNjpE^m5B};5Ukrhp78+Yni{ZLiuhfan;<`}W!_c&hq`R~!$siZJ@Mg?o_lv=MmR#KdgeLkmV;?DW4k}HDs~R%coCr7Ti$p3|y%X>yE*Q@6O8QBBjB*m-GlQxsTy`d&RA>wzDHC&(UE49tc#wxC+Dv*tA)XR2G<Mf3rN^X1Q80>kC%<J$kx;HB($5@1X-DCeT6v2mCw_fW+PXW@Ms{A7A6Y<Ej?q~RVUbr!TLTk?X+pWcf}lq2cb6K9I`Tb54Q%c%ShjYdTAU}#yX-OB8j_yNZcm|I8lIxkNJEZa70yfM>L0-bnv2>imiL*#l2S0U0kWOd?WrL`N5vqwBUBVDVfA+PYd|FIgdv}W>&6Xk?9g2GBh<J7LNI^}sDCf~L=`^BMu9Z(Sr;JUh1q~w@z}6jD{?Xnu7bzhygxE0R&Q1~KxW`6EaoeQvI|BIZV<h-FkTr&DeJ8zeT`iqjE%zoz(y5?;@w3bhULm2tvP;_b4zp9s8I%gAsej0FTy{9JjB&UTE{I(QBA#IS0sUsRBOsdRzXGZ6nLS1-W)}>l9HB8a?#cy?taw+N=mBrUw$!t4U(m>%LrzapB0OIg{W*#zb;1{;QtmOh+Vf$aUJJ0a(EzBQ*WXh-ac}&VvAQc52yyTN#5Nxv5x2Fwl)^f?*bI0u%aEoc7r>XjqFYL@F=_pShaP;aMI)j?f-A#J0=sz1H`K}lW#ddJU%8gMWs<u*;UYlI|B}SFBD*6n?M*%Vjfe~D9^~MnIK^8O~3+(06OmRikqt~G6{?-m;c_M4u8txdY5d~l;GrYr`}Njx|JrBXtcmbBofjl-%d{g^9oubC*%H3`9l%Xc{BlVV8g3oxD5v=Nn&KwMH17D>dhWnC3F8|?BPjl4=5-xBVMV<@v?O9EIO)M=}^g)Z4I}Pn-&6=4F{I=EWN)IMmwhuv(qD410l#u^>zNf006d8W;pwsj+FO~Q^d0Cw4NWdQa7TT1D5v*@GhOUFP)L?3vqC=w_l~2g?2o#W@ucC46O64iYce$vX)U+uR)-Zr~HQaA-{a@*6{Y{W3COSV_2W8YCA<`m6w;XyaMe4*;RZ6|Dwtd5vI)uZ1{3egU_EHyBn9AqBj^KBR+GeZy3MTfl>5c-+k-9F|Si7RXb_zW_hF+6FPPDA*e*U<JH_h)1Qvj;=<DuPmx@RG<GkhWExJngK=sI+pZUmvI)~<y1Bj?2x=N+AxJ@pn^*q%-Whl7BGtue0;L;OZ{W4cH-QQxeotXpOZ^d-Ln1@7JK%m?xs=digIXF%R3zr`QE?Mx=p&jxA~wSJV*!Ab8j*ZNrFk>$b2aSzL}>lOd@0@sJ66tfN8l5hFfHW4s)TCid@=NTf-6jw$|((Kg8srV0i{Tts2~&WPTRWOw7xH#Ei#Z9$yiA%YqXU&{vN0WwJj!^YiHe7YHQtPvkF`VEI_K4sQ}|P%F`b(PPHs*{D*loyazeyq%#`RVP%*4<5ZA?psU;&13aG5+)2z!=OM)VE5jx1IF%Y+z}dK5*5%rSiS&<f1<jG*utXmai9>7k<i$-J2b>GJ5sa{_^5)f{b6a23?6QwMBXR4+P`?gRI;mfmDUz!)z%=rUP22jc^2I4Ren*VLx$CWSN-TTj$Q+&#>>*VSYtcz8Muxl=%=d*t1+9X)&|D`q&7w<9Txn8`E?E%&;s<?FirHUBhTDp`>yr!?V<02hh|=Hn0!W7ryXC7As#QzxL|8)6%^KiH3hJ}Eo{a8ryy46;C{oLV-1#1K5WpE*!#f3abKhM&W^5In%-zx^aO<6=3N`#3<Ub+v3LL|68zEJOv4)Uv(5niFo*UZ*q&DM22lYd?RHJZdgK!?idmesuPJ?-l-bdExuD;=n5wup`x)Q-K293%Lxc}PSU}asq;5t;&p>crx8MqpEFwiO*$)FMt-~AnSL!q(@r&lN`dN85NlE;#R*n{X~AvUUzbS}~T`dmpXsR)!+)M9U?t~SMUQ}>8UEBACCpH=Yliemk6+V3@RUW28Z!_Jgp>9_)KLLL&FPa|V<4uz0$vi^-A>2d>X$^rL`>(gl?W`>T1nP%*b$w&;CE?2(@@B_DsYyGmz;s)weM#fj@KoIN&)wkPV6oRf?_>54$Y~HYL13sBaRebL8bw7Ct?NJ_fl}=RyFa@1{$W~TJ`J*qxK5@+95kpWMRAy+-=dO>Fu+MDfUzJ4O3HKMJQ&X8peJbsqG*DdtlIU0&HOeJfsO2-2hTN%K;_&tjzU*H!&1>z-#dRrs#tKtBL>Oi;k(G$THGylBPWFFve4{a5D7>O0+F?xb+!P1<+OL8Q=|&ypGdftREO+C2;EU1<_b*_0HqG6yS*EU!Om9=c>ClI%uFWr#pt_ep{JZRsjAEgt&3yo6KIobLP6m!gSeY+yobI!{7)u|qlN`M`$@0AA)-^dMtbreBI)T~mIHj0^?M2kZf=P>lu*v$YJ(-g{J7h2CWeo?{<7pgPn~YoN(IoCrlVwKDZ6;+Oc73#VU`LSv;Yzvm1__8_)(i@uIakdOQc5JqVdqk7*VYw-=w*-t5iSun!nLBALl^gKZ8o2tlBrx%KQZW+wO*vy`q_0FlZwekJaRZa$BExmC@%Y!IYGy<4nD5Xaqh!Isz?mhq8x$;(Za05mY`zuElP)WYO=T*tSzSW%SK`%HySA?e#RPKj1sCsJOc5wI>|d)QTqtDuN{RDX0}bfSAa?Tz~vyVUu8r96J$aUPY{q3Y~e8(bukBc*XxDK4yqwE<|n7<A^Nv)8JqkJ#77ihGC|G^V-Y1vfcPPhg5v(ZGz`omE`ZEgGfxN#P6Cx5wBDv5Qm3$q%FHY~92#Uy)fsFrL?gCLB}X}eN6>tRgM4WcJq-<Y`@U?{UDnix<iD)-J@rQgAW*#O6ljzz%_z_2#fMQx7f#a;gLdHspoV&VcH)i^Oh&p8tTf<1yz6~Rqh_2~y;&{QO@u8##$o&w(0>8*uZfMdWX9e$Kz1pUARy&>T+pacj({;K$Rq@s^;|2nvr0JY5jm{K)1DXJj<%6e%#$Qgv`$%<^V!K|sJ}odb!86Dz;RT=z)j>BZ*dtvAF{v8PME*oBGiIj5PvWwjQBsGbG^bIDnbDlv(}URIg}4AtrKf}eel0g;8+PO-|ThsXlK$9ET3?GixoUoFRi6RJ8y!FU|KD9x<D2in{-33xE)yAxndw^WSm`x8Fn?#Mq}5~uY0R|%$Vz>+8-))`-ylk=6`>Ey2%>EK~-T<zz8qb0nRN8Rh3`T^ac!DY@0W#r=@VQ9ZH1Zu9t6#DNls*^ZCc)tZmy(;W)Ho#CWqGNdP0P3Fj-?j9F7X;P?DKJf#t$jlimLDE710FTVU0&y&K+DvU!hLo&pf=>X;T-vN&(<`mn+;0=V7pA>c>#7FNG$Rs}P=dc-c%a;B>c^|wXoQC0$gR09s@hdzXjU;zV4~(I^|5TH%wUi6VX?-}?ZJmkIcrqq6mEH<+W1wR4<M0Sh#;8^-4M;j451`Lo!P7%#>XsTYccep=8(QT-rl{2*BNVRc)SMfNy=d`sM~eGinis7q!2G0XEFau_Rmwl1PIM7TcF=1|EduT+I3HC<I$pZJAU@Ne_8EjS4Dmam`38LOtDSk4K-T^pse-H8PbX&4I+p5ABUlIupvMI~YU*S_Q=HLyxd>(=SCHQ<uYT~NFIaeRog?I(Qr$tf@L=-0HMHeKQ7l5~n&&ZAy2qD=%MEVhA7Z9Xw{t{O@x=hZ%$6>*%HYVCy_n9d4V9ce6l1C%RP`Wz7k}a!f$67h<tWAqnc7rURR5AiFIoH84N<qoYt#ai+WrukjO7MZi55GsVvs-7N06pdRiGkcKm`AZh~w**y4-=N(wgz8f0<BqaP|A{*HMPSz!8Ax^3q)$gMf9)E!UP;tElfKg<ZvoQeRV+;pBo|u<k26d?ZD|uOK`iDrJ<$GSKa|xQ^%mF>3BV?IiPbOJ;|bPGva`;RQ-D6x|C5MXNXE5mgp+BFO2Vs=wYJTCG}0ca=DaIC>Q}E>*k6a;p36P6BKOfV5Q*8=Nnu`rriYTd|PAs9Kual>kH_)rBuC^HxuzxuOU0+FPf~cel1ir2gDLOF1*Xnmv0~v~zW?tsnQ&cL$QWJqmq!!DgHsX_TJw{fGZaH8rPW^4PQj<4n8rKx>BJx_%}fk){sHreESXmb^ZRp-AcIVPeAj<!V%>x!qx~g2RJPIx=3x*(GcQ@W}ChXcKsGH;Qu8ev+xmLYE{1fpB49+USkO3?9GuM6BaG1j)miw~3ER-j<q>%icxw*zOulyNn0!n0lyO2CIYx8ld6P$4Vji-%iDn8Bl3PU=%Z!lvRtPe>DHazKdnPGW5)6?NcG(kc2|PxYi|LUs1@+qC`<ZEjy@XrZg9H;d2^{N!#$-h<9YFHadG<uncvBbN5?4!iOe)ZAf~^oA(uqY`tBAkIa*@<Y4rrOipq~i$GJsvIC@4v6<IMDIz(@Y+V2tvX|ui)JI7!Gjmb4ISA>|A4ts~;}D!$((BKB$YC93w7kuw6p&@m$?OEy3IC9MoR<hLluZ`CPt{K}7Y)UK!$jt7tz<H<CO8tF<A=AeV^XM`1j43BzrEqTtik|Z8>`h6XdBq=Dkq2pxdh)sL|PSF(`5t*ngS2qy7z!8d)|8nK88R{dc*78lM_Xz2LoZRqO6rg0vZOc{r)#oWLZJQ$liIH`jMgG-rhQKMrc?({W<(|n}WNgRttzOi!m9uL)kGd*<8;|i>K%6wn}v+7NdsCpnR*`BJ;WMg7MdC36x=VYH4iQreCl5Wu7#BF@ASdD*)i5jUeD#bB-7VyBvh=ak3_u7<<xR1571{>xe<<{T6!h^YqBeWQmW0Xx8&gqfCvl%~g`AkH&SiX{nk9NWq~SPFyFB^@>^gDa@!t$J;fKOBS*Gi=x9{C*<1FAG9dH)|qS(K}jzARg^lD$M$k`=QVWZ{F!+CMq|;?gc3AJAY|Bmp(Amdecj0LvpgW{rM>X;%gK2zXbS*=lw<;e#5ph?2#m6I<8EFl=`|VnZ8o*<R1Nt~Gd(~rxTV%-;wrd?VJm<-*P?pH1_U<1nrOi<U0{v>M70Unq=gzDMTbKs-;)VVDl7rn7(oWj@$^FUZQTwf5|Td!j~7(5d{eSW+0>~;^}6t_Jw4ECrlNW_JHjut{253HuvrFaWw?(Av>00|3Kk))T$yEB100*7$epUL9EO6M`a*z_A6bpBg&*RalwVlcL-H`~eAg|hM5EON=fLdX73a8=4&v0wfLP8s@<co3B#YH23J4o(N__uW8?s2E#J|+(LJ)aw>1#KBzOQ`vvsI(Z%PL218P(rXv+l6apk{P04|<baMx>3okLvcilH(qIgZSbNiTyNQMEblrP1_XmErbW={%-@lY5QL@4sZ~)F*6icpO98FCI#M?J4MjUrca`IF<9up_-%9j{O)_j$-sT|jI@+?FQtr@4l86FLS5eYarEKu2{L0KXa#-h>#I)FP@^e#s5935Ce7&M82;~OUiKyaH35SYHa;BC&jd3py8(yP2o}sUL2+m!DF{3Yg*P?F1C>*9`pNO})95hg<;b|=4-+U^+DqyoMW*K<iK9q#Go-JG*hHYJe2*+;eiKU`e<WJ#M}s>(T@bNxKn~Us!<}XxWq9q&?MTZWG_`j67>vQG`O#5~j=o!e7)1D{oOI`6zb+ylVn=LN5!t^!`l0scfVe7(O{RHLi$Sf=yn00UqNykMxGLAs25|iSSS1m!X$}UmeQVF(<oZBcgP0YQn~YpCs-c`~h~%~;k<T58U>9^mHZY)kYdK=!7uBV4auQ)s0(4(n$eWy<Q7F8g_a*`>BD3lPyBqF}IP`<2gftv<{VW}*eWp@*)FVx44Uy-Mvy{&m#0cwpyKc1Ao;zslhOZ(i*d*wU>+M=+n_*gspfFqxvRUUxj!dpizCYnnxuDJYu05o`Bf9aiR3CrlW1)i?M1+mz@_hdkkMw~JA3{If+sf_v4gOF0rpEWsgo%?Y&Wx!$P;_iJ7g+Tn@g`P^QKu*nE3AVGx0YM!4hHqxlByX3L#mx$JAWGoL0eZBx1ohb-YIJ%A$wDk8!PHR$QP<UB0r#pH%ARLbXQ~5ds2DFYS2gk*SJqfd~|>|5K=J9E-jtSChfyvfuSOoPRxbEb6kEh^galB!~RVpuc3M{4B*p;f3#MdDV$MGH=b_hBd<54ytl2SlI?YJia&iLQ<Tcbi$My^7AGpf-j(2oJj$m;5wgJQo0OyWX4Rv4NDIg007drMqqFQxd_yivX(+r8Eys(r=<VA^?Rr65u*OmnJjMP&FGjfX0y2dYR0Ah68AMlV@mnJ}I=;G%3$bq98vMRM`ydbl3N`6tx0|{fQegs0F*H@5kJ>%cz72>!m-SVqrd=wQV2WIQkL5VqTLv)5KCJ=<vWpzi5_8@ZJ%(`T@3a#hcN{gCU(yRHk@LnT&4ZCESwBxUYNrZ9n#Q%qolxakbm(g>H`Gg}$bS8KpoVL09<Wr)MovHL2K0@M@WOA}>IhD+gJB=#fG<cMW2JpVrJ3yrCU6OBdA@ezK5PYNVi+$GdLhjO=9!J-GuHc=Rl|E!VUx^OFl9cUA}rbY+Aj!r(zPg`C);6!BSC34oS-EW1BN#E+E*V|BjQ_@0S;@ZlBvm&ZI((V{bqi<1@chIWWLCl-c2TE4xO8IlW8RgV)2`tmJJnfQe3c5yesFGd&}W%oJ?b$z6<b_O@s;<l6e#dAx;iaz`kFRLNy<?s_&!WW^;{#!bq6^f@Y&DABeUEHWfe$Rh1~B-SYf!trhpWH1U2X4m1t7beAs(9eNoM7-yQqW+ByZxx)$XC$eWPXQ5t*@<u?SQD6nFq|5YIhD#z)mZVpW^s^eaE4<oWFHBYKTn-aTcTQng-?XK;2@b4+(K4y$w7AyZ-C0;LKQ=&t<CTt_O;3-x;-xuX|ESMpQu5fsZ<dym<gB0M>i!IHmBI$yU*=3oXQPH$&&;XDN#0X2VFX5iTu5XjC(NSD9}fsLzFj3&Zyja(Gcy&E2@aK!#!+#P8a+}$xy%iN26(*6ZUfhx!V!GZ0nM4&O?t3G0oo*CIyxJbFepZZp<+;}2p0=m33pekw6MYKP|=7qaQ2wY+LDCKRrcP$n5$OahAVZv**qp*-fUSkE+`=3{i2G!prLD~8h%wIbs?TAtn1;d*Ppw47?GK0F0Fj+&ZpwpODc*#<=qSWf69Gpl;l=jMAw&WQA9f;n**1A`MCk5z%NmdQT$N6=V)2LK00Oez-0O)caP)rV-G{gA09zTeZEmo6qN&-CMG9~_N!KaHj61X?mH@s(zY;VKpsz&ZwIR=qc5~6*?~D%W-B{f&O(Z3>&;-ZUAqY~&hk}Qgvnd5XQ!AMD>D2!>seNb%D*YCISzYrXPZQ}Go;d7=@jA+Vcp2bK1}*Ot{JQ_uNCC}Cwqi3`+G>p44_&uJp8@k;2e-PO-vOKq%9lcnE{CteL?j=Op4G3qAGqwe^Cn`h!G-5G|;l5mTft4RecrLauTI^u9hwCz>gS_GO>FNfJ~|_Tr`|zYd&KRIgZo;5GT6ES03b&U7}k~@u2+>3NBlM!Yxq85&M>@*asy>n$JrV)gaq`*58KNU8C41yg>=M1t%$uzniArbZAb|gyWM{-5<TZ3HW3S8YVgnF8NCJsv2f69E?4NpkqG9zA%s{#+o@DT{Y?}j|r=y)mp@nr@u$9;_kH8jFJ_^I}{eX3C72`MyI-%a8nCp!<MgrO6;xYC5!-=Lu9!f$~x0f6K|#I0r!$Ip^<D!><Qrk(<$N6SF=||FUK*6SB8YSrX{xU<^*6f_em`MB2qjM{t9vA1D#U7MKtT{v<3^;5i^7c^C$vvuK0c<z9<7z<iyaKw+P?@i@DK3DlV!>_BC>%z9VsYV9nz?*p$-2uwzRFL|dwz90aq1io>`a9MQIOT~VI?V}Za1TN`aIwBo&h3!=~tRbt~{hw9h;#dWB<$r0m~#~O`tHZzf81Y%gmuwomk9gC12s)BgPL-o5Dny8hbDju}3WdZ-RL)Ahas%4ER1(pfW&fdZsGngs<&9<m|SYmYC){_gG6;;|tqDr-?s1ghHsqQM|XPO$(Btp6m9YJZ_9*10YO8>+F`o7nJR4uzPM&f^UTZkX528vzHniz}TM;(){{F|b4+!#fQJjjj`*h^6JNK(+M^L989AwjG8S5L*H5)w^$qN1wWjVe+IpNYFr3Gs&Ji&VHwJ9hh_jH|h2)?Ca1?*a$UGkGtmGg+O;qogpW`q*_Y$bDT9R0f1Mt#LQ)YQ{;vrFy@frylF1Y|Y-v<=n$YXml0qn3(r&(H_D=QoqJa(MgKF`8i`-75Q~FI$7w3NTOV{fNL7rMykq}Apj7!qEW@ZfQ69`R`tYcZo59_#18n;9~X~?43he6tNJGZJQ&Xj>_z;769_moZg-mVm8u{B*7)F#9ZryE>t|U=<8!Th6;ehzB!1yKKeF+Jcl@ZKK@JGw55FLkNhLoAap7FmO1!_g6w19n^%a9G6~C(AVWap3W^_X7vw&NWqnATeaZhc#(iKa!`#w&|CEDVXJFTW((Y=q~oWO~Ig-a`)G6X-=ZGe=Jot1Wdzfqb>e(WPsmT6Lz=a;Jd=c3q?-(R07$ZF@k$Kzj+jI@KCcP1FvNbR4KoKDAig6T+Kl260X@#ga_f~UN0k<VnfZIsB|UX&Is&VIzCBp)#j0t+lacK_nyfc#V(8DK!p<((QFZ9-5ro9Iuu<I@d4$XC)l_kixW5S`N<#HUtZ@@f%|V95o^BvCtd7Dy_9kFFq(eGxm`EPQ9x?Ow7+r?we<g+|xm4ZZ7iVV@J?oWwyz1SfZHAtKw{YH5gI+y4bkKvtrdqAap)1#`)UBsFi+n1~%@beb54KnfIq=`O|(H8t}fx~G=+m)j>i>35z#$R=H|zEz+=yeCiar}dCHES!Lvzgo4qjwyE|N22WX(T0(>NJEJGM>2;_{M>{KNrm9?Eu!dy<4_geUvNQI7R^WeJ@~!TjqIl)7BqlO2`^fEp;hr&l=W-hr33YnoY_hz4o$w-{77eNe-dmJKSKOKx)ltXkwA}s6lj@^GFr<L7s@cz8C-;?ERYh2Ek#4c)7KI=4PdjHb04q43`GA~o3`bgKs4Lp)lZ}H;AD~}3&@IvnWQFEWMYT}zbDpO79w>ZOA<dXVMoL&fI#0R$C>C>4o^}(@*?G$FgBE8Ha+s%Aak$C9r?{it9jzTQBDL=m|3lFC37uD@i?%v8pIYw7+_lXVct;D5o~$jB7k=3V0aqR6V`%G;lu}#sAG0w11@@%S-r)vbLfNeT(?-*hy{98!`rSQV@sxr!E4ai+tdXKEVP^B3z+{iudGer;lGmct2v$0iIiB1)*w*LXgQICjbNN*-y#yOEx&P>Ca~*qt3c6!Z3t1l<e?BzhwhNlz|c`;=-Zv1Os?$H5<ii4)QgPTcj@CwlrS!d2-wCjT?$$CA;tvA3@FX((;)y-nLzgT9f~hM32IxYd+9Ifo(?)M2?g9{xbL-7lMd=UjBY`7NJA;-#7Amh8S|fwCGP~mscC+IRs#<5n4WxhZ&k@KtArq9e2iN%rgjDq_>2cJmnr9IH;TBdos=#hQ1q2sLMsu1Y&*;ob%;-n&>wYvx3f=Lx<rpqT&27QNAhFlYIAa*Ne)b;nx*dHv4ULYUJM+rc>ONbUDRr(ISj~AV{k#9$q&j3!n>>=>&3pZLo4J0%!v})y^iNNV;1<ExI|-ysXj<{rF~O0`i5A;{I22()-D23Z1XpgrX~oh)fWRl=Vb3qU=3U92d&Rj;Gj?_&T9224h0GE0rYQrFmStoEVY3yf2mK^96Ve;o&jb)`3-!-T#G0{YtX2vAP^_cR|W5sfs`*yq`gn&9SVl#u!BDV44OHNJ@RKj_<y?{97sQPf1CR$oaSY+_xrt5C4pKaW~j1KDwd%8{si=exK-bt@n9H@NX!I!88_i*7Y0xEstY$cU5OKN)6*8LXZ>dP03w9C9{dQ8u?Xy4<qkWDLotYE7R~31cH#Nk>rF}cAG@MzOfg`5g<G3iCp-I3qaOuZ3P#C9?LR?$3%%D9Oc7lXWbZOT>s(UU;Jw5*V!&^5-6cWX+NFW|jF?9$t;Vpj1i`+1Rvsu`;!%=r93?L;(nUxlmm)e4B3>;ze(*ff%lL9A*Gec5MHHd!*fD&P^yZlWFHu|<AE*iTvz`K7rMu|P>Qw7HQvcK>4<$OWx(Xdn7l4%sxn+2nQdg0uI&D=IRg6~(t3RtgCOZzSU$1agT4V1AHgKGqHPfV-sj7eqUJ}DC1L!aaW~^p{N9_OwKPf=}1?uIfEjWyb=9q#^s<485y1nxkp=F<!dtAO;MzW_1#%Z3>r-Z8Coce0VNT>xCbE#h(OZZP?4#+*M*o{*O;*Ri*JR=h;)mzhY+np5|GzFjUR{&Iu>%;<5;9Ug3S*COx<<zl(jVHmkEhM7|+aS%Mem_R?(^v%W67jqPe*sO%v!oiV>KY!h+Qabr4^5J+j@XALk+DHpVtlk;gzi;XV?3m0vQf<D%8><<g9x?MASohH|A%z9&~n9Ev~#@VHabd@f9Ja~H@_Y&rX1G%oIY8}){QeU1|$uPh9Hpj8foeQ_w<OKaSjltN~#8vWV*m>8Njhpvg^*JjP@7+c^J2AzOeEL({3ZK-0S$Qa@l*V;~n~}DeHmUHNNG^;TvDY+U4LIRk-6diW2aSvhhZJ#oZ<KaDV>yghp`Mb}p<FnYtQ?Jga$wAT+~kd32mJy3(IxlDR0QVn*yiXf+Jni;X+TsLLb-aou0Qz2uOr?gpGXv~#kl*^Q9QCo34dvqjO*QPAlq_F}b|jMc`na0GM=AAp_`vAU@jSzDYGsakOC3BRZo4WkttmVLjj$w$2voybHE=#%myD7*x=!(Db@u$59t3QDJ`ppo$GU!Ocf;T_2`%P*trBMS^04kkSOHJexwuESuH;Pb$jHkfN0Eo%!~;3E@%_=A2FQpWNdY9edU-1%v3RM&BMu9b*WkoiIW2Q9z+=#dyH{5Phi9NlOAQ>6yCZ@{6{(7>#oREIpYutj20Vs&s?q%ML=Q6WbTAeKcj;ZKF9Xfv>?ld-Jx>Bzf*RihVAK%m&X>fRGn%;Q}HH>PwFhdtKquMNys|K+Ub!_#=)o@t;l2k@o@u<KZnWb0}_+BHMUL+gKZ$QcXIqH}krCxHx}#<9iAqN(U{&|a+yW&S^3L@Zp_)G_^;R<$q!2PM@dG4;Fd(1dSW(Y<ntL`L~~w!L$Hg>UE2&rSG)Ab7}s2qoBZec1|yHUXgGDv`etCsv59QEHICQHYFD+-2f-QbuRK!%bBvadcU2*=m$@B?65OV8L2f-NT1DclxJXC*Y(J9-}AqD!(Ns*^!sU;V;kkKT=;n%Vn7eJ3L^i5TIb2gS>DCz?3z;EJ7ze+@K8Ku{Zm`sdlOg_-~cKe9(I3guf^`hEdsEWui1%YF`O5=~-M0_3mYTOOJIy`q))roGEXOz=fr>3R>wGO>*B?2HeRZr!<Vo#v1>nF{yNhV#q0GD-1sw9h=Y)ogqR#su4P!^3LJl9dVfF19=;+PmaB3U=$BWJ$(i5(YEe6gkV@OQtf=zYi&^!aerdqzJe3qK#x6Z8f%p;iHnN(0uY~I@^YCvG>C(qBX;JSM&P7$el0DO{ysJNlTj^OI45;d69G^AoVaM={XJvQ^Q;t+Z5?NNs=*HWbXc-~bu_6sjZ=Ku-kzBim=4Z}0owEUVp5L&%_S}|KJfj?LGsB-4i?;$?II{&S|XkD>yIMr9VCDS;KkE#?odEQkcWmGHVYTG6@NQ1+qk&$o;soYw;Y?aR6I><fhY@E`=<EkjxieJ{x<4IV9~T9c_G|RBkimns=tUx=nk#ho*FT=^&(qvI<<`7F!EqUL?yh6M4MG7I>3JfXs)VUY`_;agT-Q3vh(noXv^~C_4~FtfP!EIB8<Gp$I@&B%<Dw9q#w1@Vg6EiV6a*t)G<#8eXz5y3Kq94E6HgplZQeWx9r$^5f*rD7_<18DMgTh5|oZ&2jDU9NC=+&V3tmt5N7cCfJ54hljD-~m;2ZeHe%Z!rT7W-ZV2M19W!lW^+Pz`I4&aq!V}8S{@;nMaGd1luy9u}Ec<@PQDLf3N!}_DHaB^-G2}7lc-HT6v>729R!n>gP=AQf30VN#f1Bw^gh^91Bf}?%)m+##L>XG=Mfs?c!KWEgtVZ6Ciqkj*o|{>{fe0kT+AP}npHj6@6LZ6=$n14K>Dw^_vM0UIaeQQ)+)eScc^5k4qvxylh9qpB(w(G!Vp6yhz@K`y<J}vhp#fdn(Y#rou-HvBq{Ht&vkku7DtM%Rqv3*sT>okazB}Durmk$ntj)0%(9M%Ijc@fkQIo)g$-|@zbnjCdW{rrn57<H|PagQlupGKSyxty<`#5o}Pe>L!z#t)i2LYpdVqYJx7iiftI-by7v<UiiK~PF)5s?t5#7g|etQ$2Kc>=f;U>M&|HtaumGWVX&k-lyMV>1Y1m^xxtnHJ)M?et?9XzYagBbL!0+Fvt!V<Sw&qGQlv-~q&Ofm3KX?TEQ3xD{b%zBfnE$QGuM^VqbCuo$=(w25#?$&j&6=8u;^5*?};&Y#IDNkI)Yw6Q1fU&{$*sW{2)lck@`fk3yCPq5_d;Kwsxnh*p)O0XnzQp~ei>}2dkWRSW0bY&zA4@xjq(mA!x9S^@h#3Os4d<4VEc6CF8psTX0107xfhBz|8p*$^rRJmdxrKQ7)<RrcC_Lvmu*a^*t%AJmC*?`(rhSL}jgDrfzMEx0_Ts%f5l$T2~p=ZA9Hrf`@h#{vpAWd^ZZezx&!~OV_mubgKe+P$kgw4cAOa;jJPt18w9fM7(rPLOs{41<@cr=HiQmsFf9pkc}+nI_<i_c!%%Zv6P44CewxgNA48RYLoyCLq&OB*EzCWJtJj2emUal@?t4jIwjfdZ|btC-*e#3W#TtPk(8==MDh`-h)aFHCL#Nmh6L`sZhNTJ+|xUFG?0A8I`eA_;4v-8<7|R7>zyCYeWX86X4}K&jj<LD!AUG?zC`mRU;;*@!!w@YA>6FSj&?CPEz>z9{B>kfg>X0glBf>YShs02;zWW_xfWoi!v)Ul6PrACz_9b3K4r2)^0|bP=A^Q6<s_(>P{fd7pw(bPUcQ=51cKemf{S6i@khaf16)WOzU#2Bs<H7{u2A&yC6I5)GAj_6ez@_|($|B-J?kAsVqft=YvAXQ6L*FE*m9z+1*>racW8pNtLke`Bh<-Pc3&K!Fd-s~E2<G~yqS_n>8Z9kHbNeQDIFM|Ap5Z=D8k@EAe2qb)mKtBq6FxUOC9<Ygu?f%&<@p2Ig9FZNpKq|YT-Zc;+rnJW=CSJr>V&`Pn{vIm_R87huX6?!PWS<C!{d~0#EW*R8={PwUz&d$-mXG5#Ft<;)=_v&MR>cJ5Odf_SAF&(nP^%4?z*n~Urs`uhKeuicvXnljU8RC_qK>5-3-9|_H&dV$9Jk&c3X&y$Yn3M+rZn4Xjr=scn)5}96cODwi=jn}PQ`4A7*mc0PGA6yf%SAq_%Q@?7F3m3z&5_KUmv}*n`+f`VdZx4vslaZZMEdYm5I?9mS02Z@=Q?4q;`m>8Ub<jQHI1ZCh8|X=H2_1Vs?bBs5XWCj|LQ^@)vb~fV-;HUC^@KP)aPJhq0*C23Gh$=qLi*VWk&wh*W8isXZ+8to{5Dd(5(l3>%@(mv-sVnKJ2d*7e?X=Zo5d*j9NCt0b`>!D<zi7<T?A|mIkB+D#5a%E>l32k%-4vT-gMzxAx19olAl6As|FiTE4kR3|N32sWm}@GO|dLc4<9DoM;Wb(|Vp4t(6DHBfgY_H1Kp`VxpCXOKB*jt7+2Nj@o@NhR0#8j7rrPT!?p~GT8J+8YxTK@%Grt*sKbhg0*GDdDv$yO77_u<~wudR?K)K;3dUr{tSp0Zb6K8EefzhrAfbOI?D?w4GS|*;L-9A{OX(xoix~MS3d*%Awo)`$N!w!e$ezKEVV^Zb>=&1mq@e!fM6<RdB}<}v)NMmGT#2^%{=>*+MSU>MN7}e>Vse{<rw2N5RW&0f<~Cb!i2E~!%>@;@mi3dger0V|GRE?iXxux7vQ`?X)fv4T7|jRXXvu(I+JJ+6(G(#YI&+g4wkQam-K;Ys;BQ8#u`TJ&Pn3z!e9|`UkMa44$`zPdDae9rNzOD1Kr%A<fd_F_2tG;;ZHAj7kb{S$DZGH$8L*&$2t3&f|AhC%n?o%-ty?ANwv?RL{#=;A+PptggwU1`t`s%c;rLMfad&9>i)1EizP4_&rK&hS<h?mNf5FkQyUCajsA~{?es`Pl6TOXcmwpH^<MbLW1l%zrxf8R!{T?BNtO)M9W&eK5ZoIwv^V>KuX<iDnrZh(UENKenjlT9ZRr6@=09dDJ*wu2?fH6Dx0$;|EmObNT<>OG-LR%VlTy}zP3baq_{ubA^2<_LGbjL`wBMTKA>Edfu>7cfyXUIXn@wP(c?D`8<M%OC*sn#V5r3#9rd*lUS&4tTF5x<nKUK>?TxppEmUzCt{?EV6Kzaju>J!G$S~s?jW<<>0Sn_6pK66!7^dI3_(87O$8B6wc`Yo`;;ps>!$k1QRM%cT!cWLDNwxltDi_5|6$+|@9S!vd7C77#hT<XTLBaxu)EBsmtH+SZjj~pj%F}Z9+W|zutQ1-C6?bWCNkqK3I&8c(nY!P+X<@M3$JZ)$?pbmn_=j`>KBVgJ(i4`jC3|ghHjNd@yH&9@S?U(h40_D_wt)B6-!x7)o;@7E%-fzISizI^-MG?X)gpncA$TmEPY^6Zq7IO*9N6tx!`BOa<bAK&{z9v9mh<}itQdJ<Y`mti7$<!~y`gCf?^bKXd&PRX6Eb<w{WH-0!Cw3sdh#M7fHu25wAdeL3lrg6y2#NZho#1Sj`1;PWc|S*t!=b0hfCQU-yf$4nlyHzFv_j;_izx**tUQ28Ou&3fF827IPdK2JGD@<M33sWW0fpwLAI||Za6E(Nm}Al&P*Q;q5e<WC2pf0o(qHxapD&_SLB|v<&kJ=NATf5Qf-@}fTmp7L3He)ZpIrji^-&BllXN?03p_jC_v({9Etk@;qRIO{zcj-%p$h+`&0v#illA+J;hU=~Tq{x2;1WYqw|veuYT;_Gg}b!Z89si7J7l1?%;x>7wIKkkS`j1!n<vAtMig@hZ?<F%>_-)`3}Sna|Dft&Y@7xDtSv(g>2f1NRP1>5;22N_=%6u^^q@>?8Rkta&OUE=Y2r}#J!avgMeQ894sJM59I-oBR*T1#Iw?=mmCI9Me3n#dErAay{gJ2>g9bH>iw=bo^|?TcYVFiIZ!ZcC=XJ_i5H5CS!^~S>0ca}$*4oKjMmMgd$bxTzh9wc8&3fw`&o*?tOoPCy6b6Dprz+-Obwf*`F~zRcr8*ThgRsrg$9oMW$w!wCB~{T*?#FYPuCsDHO1iO&X63D;DjrNsT=5H3)f4eMff&&{74p87NW+7dyi17hb;iOzwhBoC5G|KE+a(&Y3G4vZF-?+-xnhm1RYst3qY!y3csoB~P;PVF$ml6p*_Oz3F&US(<wg#IB^&aB##0r;Fg7;@!#XRX&9SR#M1RS0lAHPA<u7aj?HIU0!1_F8^C+H#F0)WD3XuLv&+9SbQ>>$4KZ4l@KJmj&Vm~TSfIfV*WdwN7A-@X{W`-0mk7JW?{WWp3ucYIy$Xo|bk=iwpc@blyhvszM){2PG&eIahIHL|?ej7K}2?^6+HQk0|JM)AIRP)G?3&?tp!Fg*icKNEUK9D*_NcbpOuR69(sFZIl89gr2%{|crfgLCP2bQevqWBHWKP7@<o)~0-G=jE|RKgX$I(S;1d?*&I`hc*mVcHg<hTbBBGhX&`!+osv5l;7<I`@t2ZG(ROG5c=$ilb*6l(~$oy^(z-Ud#?>-$)R8TDA{%D$w;5$zcef?<Hd!Yg-6B`AQ`8Ch3V9^-4$mPe}hZf_)I4<H$oFG7s-0n>C-vg44gIjqOl?z&(iL=g01J#gwhaC@;0OdQ*Yh17Xr>Dm-&x5O%B$v)!fYGK@*NYgOGonx^o<GLDG0gvAE?l14L340JRrOl*5rdp))pJj$BVM2T<iL7ppGRm&*EaxxCT_*IDf(qVAtU(8r5y9JU8+Ocsk$|H?uu+9f9PzjoJ<=NOfWvRFb6~cQ55{B-yKqcpxYraciw#zK17~1@%c*<TjKkp~c&6Cn@1^4an-Chr?#@+B1<H1vJmEy2H+B9bW#Ju8?I`epWNmE`RQ{G-g5^xZUgnm_3YjdydZvJn7{fvB*^447=xsoC5mz?%_7p5I%tU~5B${G**6kQO7T!dej^f3UN1YG#jKR0(*et41J6QbBhsQ+LBK`PzfFWege14GVAb`~3?gL%p_`3!jMe@(WhDaSYY=->;^Kn-fuv7{Zw5;<HEhIQ#8w4$mHfWBZ-R_yCB7aO4?*^}L6qC%(FZMc#7ll5g7tbU{acua-FtzDLxb`xU@oU++^s_Itgi|DMfqQO;zX~YC`Bu<E8R%6|xsff`qauicQXzYEN<L&D$^#mSq0es2E?`Mu_Fl-UYjXh+V5_Auh*Uk^7A#X{1{FEKQfS>OVs=58*an$#m+i%9ByjdTi!$IzeUZ&w+!G&b~zIX_a1%*vY8BTNwiN3A{fmp3%*hqXnm--wNfnZ&07?LdW61Mn3q=_ZVI!1IPS^O>{q9QiZ90yH0L0oe)5EmFDyUlT>4d@g`9x^`YG=sJ?6%x-MBPB5ua};fWOMC$K6E`*HlbwRPO={srRucyH7fq|5mBM0g{h>n`-Q(~Ic0oqDXK$7yCK=coX@3jUi}l0feFK-jQ>es{;ydXYOI!N$CFGPR^HdR5<`_m1<)`T8{0k2%O>}?x3dHrp;>==F9Z&&A@eVMPDf3Py>1pUbQK;nUGEeCS(LXIc%_=dgLpjzvSmzK}3)}JW`w|a)hp1DPwi<eO8?Zx0Ekdibz6e&xB#j}OjsH5*gxq@UoB1D+?zdl%b@Wm(pC8JXyF%|lqA{N9WoBdGEm$(fA9mbWEJIljLiN3d=#s;{L^_c9u$^sz(QFTO$2QQ;KFx&~-l7&!M;_4k|4AnXVa_F*Q@6R`$6x)oF~b?qA#9=AUC<!xx4}_YpgIIVFdYau{G35fzcUgl4shP8$D1di^7?kz$(L0^<rt?}PNEIZ<PV-rRTKcc;2ocv=vAV#TPk?@Mzph4O-kVm6|IG}rnV~e<&pVkOG)J$BO1NokF0zuC>rl{{d6o|x<!nuEsHd0Z>yCkWvR?r`M`^XSe}}&))lSp1154Z7y-C}zs?{|VC*179a5*JNq|&i%OPl!PQQ5FI-wXMb`ZCV%;X}K3>6H9T8A&WDq1%e+?KERkI_Ya{^OGCxCVn6O{!m~v&E#PqCx(kinf~{hH|T==~`B!jX-dU9r$27s^PZq_3={4kE+l7sEX8}%Ckuf0`iYf+X%T|%)P)2mZ7%}AGX_viY6AHFw8dq%^i>%5);!g=`&r%&5JR@@@MHP9&f5o%U(M9tpG<zq>+pxplmOYji|k712`R|58mU>)D%pgLAf|o%%>PGV>vjvhcD)86H9V#RMTYjGk-Fie&~&a@hv}mFZ$1!SqORO1&ZQVxu<;E|5j>J1XBbn)w;~y_ren)gRwam$!0R$nH`L)o!^P@lN`0hk*pHLlW}1^w^7Xe6Ckkz*dq(M-hwx^Y8Hv}Rt?M<<bb<O74_l?%ncA*T%QKKM9mBh93nnc@%(=gL!w`lf|a#w!kG2&?%Aq<!p5Coff8m#w&YqbIEX@LvVqEA6{LB<GSZ7|-&;J;&S-39*taC(b~G6uNFM;r*U*%(K9>~-HB-)lXr9$WE%=3{?M4!A(7w2JDAH5Q6`VIYu9wg+HraVlQAW{KYFAiH;`|k)l?l%5n|NNMF)%iNjnK!dJj~6ckjn}yE*AtUoI)0=NC#-H6hF{jeh4hmOsdA6O7XTUg8*Wek>Hm9wH%JimTMGCZ96N8;bBthxuE+>(FlOfIsd)0rFN2UmSd`jrFx}z{0)JT@pe;B%1CRhWyuD5lBH?DtObw5uX;u0P}0~<64uGVMhKe1g+;pjkei_y)iD;ySds?W>A|HVQwozjsK~yd(h&A%h1wO9JW{t+ygAn9C5?OnV7<`1U+q5#5IyI7Hu=4;BPIE9BW}f4>6aUJ92oPUC3{e?yiPstntl={gRomUlqI=$(qhS?>=KEP9Zk6~YvU-nV~#8Ns%i~y9~^l6?3=n0Y%W4Hi08NR=_{*$9Sa@8@r{(_i$zs(Xq(2oCS(pRdI*DCz!SW$*nn%;i28kU)&3=Ee9zym+hZC@?aga!?%j;>|B3$Nj`*#z@vF^w@~T{fQ+BInnRT4_S)qckttYZ+s+s-Y*2T0pBc>>2o`#|eMFibCHKeJ4;i@Xb%q<qvu6Zfe;&M5#2(B?bJv+G|9!&|cgi!cI*98DpJ+pVg&Sq+}5<srjhGQy(FEfwgp_~Z5gk%WeDkL!^8Hj_V(^xuoO>J#J<Jy5KP@oqOnYF_P^pr)~j6dd!b?I7@&Cpjj?%(qB!}GiVc#B98peI-Dk^6s14k?njKkj+hZ<`QoYE!EBpa*)m`>)nBiwUc1)Ra3}hWIR*30EQVGi+>?j^d6QkAPZaXr@wFCICtQlglUOmp09OQiWSe4cANIhu%tpRvmW>ABU?;eCE>SrX;+S!`3EEK=zA8LE!@!622V`(YJIv0_4EBxUq(%#oBFawH|~=HqWE}tXV7j(<YA$l@{A{&gH2z2vg%#8zf$NXb#OqODr{8Tm$rw$>_-!S(k=$>e!x*0T*IWUQ@~fNTJ*WURn%T)X0FGI%<*bX50UnPvZDm>etutN%{yMpOd!J=0n9{9Jm&6&Beyw@AdJY_eGItp!BtR1OLlCl0gvjJ&WbQX2z{xGpok&C<TTU=YD3#bmx%VWh8&*;qnxT+7vY=CI}y;)n_9q2J)R<yH(2FuVMOn@Tg{poBf8+&!UEaG7n7UyvDJY;x3&V`w>?q!3LjF0n9$gCVsCdiB>Q+B^A98kOTeO_@{_>dBn5z@MwPcLVR=!p6bjxfr+yF`#PHxRk+6_s>P^LNfB`VniL81KPmaQpZAGli8leofTQ7lHCu1ZM0R^W?feViM`7?908V!q$fq)Nl}P`INomcq4F`y*$!GD4IGLazQpQOy_jrnJ>ti_+Q~l4$0h#VpG{LB&%7g*P#u`U|1xydR3AJ-Ft6$&PF>NEHNuj(_3`$!Vmm@6>l%9XGD5j!2X7!_?j=-d#!sC8zs&Im+HO#ZeC}aM8;)QD5s&w6oFHFiab0`c^c^S2aelv%RlLISyw+j-0jUa;(;96)55DhT})ZFfG7EFh>ORxzcW&pQ?sn}YFddqoGVX{Xy(qR1)18F6CgDJZpW}}nCMAlBBkIMsqHU-=@jHou`j%%PVq_C74ZnkkkUh3(|*FX*L2zuhQXFdss*%&FJ!|>{j#HeZEA`cb|Kt~~1^~@JwGD0*i?YuMI(NaF#!>?d2G<=618={q%=*7;nQ?|$tvTIS`tV7Kq|N3GGi`Z)(hy5V&$r((fnoO5gE~v6#c1~AppuyH@2;XvVPqUsR_6kTQ9QTqd5ZFC}R3vaFip{+{qwP$rR&Q(}>`b7|ZAh)oM1_$_E>7q3M+o|XqXGe7UGy5r3q}fy@>KEF<@N^Pcq89}ts0$ynV^$RyK>nR$hT7Mw%-vz{;t_G#DuY9?f|BzISJ@qV`$^rR94l*r8Cs2AHqVN*e@VBs6^L})~4ZwlmydOr>L)HcKb9Coj-%hR0(}Vj&?F(n^}M~>JdFqHSKD82cSszEmS)SA)z|L5<<3h5k<6pHoA%s?)GTz_(qE2Kkx>$q}fj4@M4JM0YYP4V-nISAX)hQ%u-M+k!q(_V9FDMCTpAZ(3ABz)z$J$Wf+d2^*9hVH#E<}D?+YwR1V4Nfy8Zbm<#KeyV;Q}H~%KRdor+W_6zLsRj#~p!9)~=?3@Ptiq|P5C!3Gx8hDeoNd#*zWbq_v9O;n!L7qNbFdhfSLuHnJJOWDvpOl|urG<u$_y7sAevQ24->PDMN-QhNdwAk-#-6ZN@kJ)9G<@?z3Gy(jhCEAi(efD`-Dr_b*^o<XYSHPz)jroJ*!zwl{d|7nNQH}PSgOolbM-!);Gwsg<8ZyqeSh9WgI5Ql=$r+?<C+ycS3g<F(Y;QM0gI4!c{bgimM|1#ZwLxZE@a>Og-himjD=zrQcK^d+xlRo3-#QS#i*s4&CmYI#OMtAi~Kf|*V6=cc>o*7ST>)pj2?JSS9TdYwTTg1(*<&2rE!I?rF99@n1yoxFnDZp64z@w!bLxnU4S)WS?)0m!5`}xX?fjf++tM$RGC~6nV*<RV_v;3Q>U#^p?Cib!$=0sAxkLOj>UH7F%I+M_C+KbIma#}hd=RB3k@<RlF#cUnhz2GOFoW~7G;Wkq=ChAK(7D5k;qhYV->66*?r0|6lU<k<)o7}39n~>=!nb6cE}CL^cpeLxA0tUBYSY`lF(-H&N&6dh#NG#<5$rnr~HXgUJ0(KVmM$$Y)4!-Z{?;NTOcz?wjQ4Ej4Wh~7>?Dq(bB@o{J6+k8ZAY@Cy?3Dyy?w6(F@U2iXPL9T5pvnjK4b!_MfX;lvQ=b5wcL-Dpz46ED=(LjMPY5VzWt}`zw#EM43qLzK?kVzTsP@)lR;K=O(C&>!+T|RKt_(K^-~pjKqi71P0P!3lIcA;5MQ1k242m91|!p1*Vf=keP?A0aFAn7^i^WBA%$BoQSgq@g%V%v6ED*AkIg0mENM#I_i#~-+etr>e3;hP0ylq23}#iZ8WS3CZj8sP-gFI^FF&=xZh;dr8f5MTnPLWABrEHbWs@NhJ$hkbttMN9Xlhh#v~ioIBQ4&&M%r3_BD*0`a#oJ?Z-ZrqUn~RUYPxqrhdN&yH;+eh&7d_JzS-ue7RW(yC-BsZD%2$Ap$ziGISHGEKiO{nBrOQAZ~=J=AT)UaTDUtJNuQP`%J1WBoK8x2+Xv+;IuA=+-1^nRG<ohEz+=eE#^HKE}!zag@c0((~8PkiS=Vj0X9*vEFINl4bD?ezYnmN9S|QYi~}^%w?1jWO%)CwHZ)0#F%9fIjh>?%j`_=x{~iMx-XMVS4I6^J&p6n>Bksz-Bm0bzx<x0%?S=m*V)AnmvP6K$sa=2Wf+aNLNC6mR%}ny(?CLWXrDC>R|HwK-wS$gn3i844E_LL)S~&bN<H*b)kvIs~0lvB(1_y-H%srGgT*C_#BQ1INoT9<)6X5=yq5kJ+2+-9VHuw#6l9|9gT2SxYAtXUKVVOPg#5EkYK-UEe@2v*bgwi+7SEmmN<--6v{znKx4mG70ezr7wO^TM)e)lu2B7P%;()~P3eH(1(Yr4;iBy(N9!HhEu(=jZ?AFy$My}NWXtE%Ryse#eX>MQ&oFHfk4dE<IdjZq4%LQ^AzZ2r;~ix5Z%t20J-%2^5XqW;qULr?h(DB$wuG9g+lK$?660|bIHQ{GtZn>lK|c6IL?_2_L@>9{bEcR?UUeEaIyxmUU9-Ej&hx%w^V8Pj7O%B>I@ncpT!`}7qSphVq=i8PC${e&)7U3-z2Bp%vjEXDLiE7#%q0Qc@1kbWIdh!e6-GtemSh3#%kVUY+b%a*`u)(i{@>zbU<FuGU{4?eWSeL|IH%grr(+ug{S2s7kB!Y2p`8V(i$G^wSk4XUt9f$j)pfq|J*y`*ILgx;Ohm}qu4TDTMDaFoQa_?ASwS=rDCSODU41b3$}D-hnjw%Na{3QbjgFioKfo@iM>O+J^w$){mj<a6$r^bsZ&j;SC|_v-&B#_LFeXlF$N;JmP)1i8eTdBF|}MyA}j_iWRcTdRwKT+9(0fHebUO(gt9U)6B$hE*fH|D1)7(ZcpBVWU7cX8HXZ-ZLnc4^l++3L(yL(f6udWz9j`-%R~)QNg_=3e{bKn?yBS(2Hr(UTGrI=MBL6v4Nm)GFFLaIvdzuc$?$f<QiB5jGXCi$Y3ub7iz&He$U7KwOT(Szb=J}c{%gx(2EnT@##PhKT#uBs;>t8us@?Xrh^E?@+$w80uJ{>t5lt<7f(4&kD|i%-#N_St%KHmK*XR6e+M$D3Un}au-I~GLOt7Vsfm%%8epv(KB~j!h*{oEc<uutO}vS^`cvR$)qs=)-bK|Q`W1bp?RA;#J6@l3TZeM>&jH3)L+&WttZJR8XyXV5mwnSJKbSE2)O>8Gh;(>4pJRu0E^-if0K+_~rdG3=)pM#lQ6PwfJK7okJ{*ocKg^nCvazsrB`OXbvk#eIdLIP8j)aVscyT@1h??D(GL|``9R$u?%(XhlE3Wg7H(u6=y=jHMPX}j-^*Q!JYUvu7G3M;A7amhI(6E~vX|AKyA3JW+IJbj=VBL=Tv_Nd=nv}uijiZq6_!)uXoh?W;T$KNmEB@LSi_VfPfER|OE>vS5al-^Ip_Et|ASV*FZ8UlyWg5Zg?f2G%RhYvVLfz1q^-_-ZKTA9)w(ti8vqN`l)_#9uiHkIO5bO7U1eVm@rwnKK)?pSzlFD<Qf=&#AoNPg4pW)Lo7di2})z`pG8Lk~h>_Yf$9WtuB0KDv&&_xJyteJU*xean7Y>}uI)SWxgvNNSpQ4w&pj&gB-TgFVYoX}b6nwnxq@~xb}wonKkj9B_61rZkY)L<EiQiIDBebi#g0Ij3^SI)zwS226z+zNXvVicx4>UEXJZQ69YH~0$d8T5tMSi!G*8V^v(ne6HC)BUP)ygHrvWHtlrZ=W6u&vH0D_5y|seJA;Y-t&`>m2it89#9J55pvkz+>9TK=!j$x_C#DJ>d`(hV-soG)}YymIYi96DYZNu;z$3#{RG14?Gk-vwE0X!S9C$<p(FU{+_)2}v~d|T;u?Up{zA6S%}t#q+Xd*KAA)u^h17@}MeKKOApY@@*r3c=BNXX}-y<9$t|q}Z!INPAOLj=WKSDpW{<8Wp3co$bbs&I2gyhX+fCs^wF9%XXEY>eY_sdCwyTANainX<qgG*rgeY79v#RxCyLn=vC2`dP7jkUnb>QS2z4ZPzvmafSTxPRzzsHaxv3~K>sY>=#1WF<R5XhYTd_Yf=@x#fceTFjyqeB>x^q|!(tGBjYcDUfDz(c5=qen3H_bHJS+Od7W5`+NfX?VmuB>wu7RpzFm!*05~{968l^R7%xEMg{na42;>m{IJ$jrIMo5iotw`dIq^^ggv^K^}(?}u_VOb=c&?TN8EIHwJ-cT?U=SvkCE0jl+uVf4F6=kYszE6$<>JN)^L9tcM(q*2~W96gZqz3$D4WKRbujD=w}&JMv{d`%*nWQ&{>j&4FEzq_O*%AFsY&h2ptX}6XyL%XY9JPgcYeKhgc3SVA5%Ji=olIXG4a=*zEX{p!~;1c;v0K{gROUa{{5?gy7JB66jklpbqeQlpohdS1R6v%OgR*bp$~Yv+x#cs*;@sq+OZ9B?6JK*H#L$;fo5G(Z;Fh$)SgAz#AEKvhs^L*v(C7ruUoi;)dI8k#tGl-F#O)QWF+h&nqVda<*ZM>|`DMr2W4d&(RRs05aHJ2(?%Of`A`LUfYCkNYN31tkDFBLAX?kIQz#_!I~pVNAzD&zxx-90HFBJ!vB!*5ZTc4fM5&kg=-LgQsoK*p?#ZxmgCu>wls=V1^ZWGRbOX!xUT_q=Rd_jy9PG%ofB3PgH)P>ZZH(&Emq$tH3(;Nr24UH`+Nf~dRy;-2}vthy!{@0!NfmN#=c$!IuBDi0lKkg^a`O0_Jj9hm6!(EB7P-Ol=TS=UcF498#aK6@e8etEkZkZFK4KVX%=3$#@JC1yO6-fz@afh6cQBv2eIhBI9q%g3$rD|nH;IIyj`9#G>EKy&jcGU^41}PjsqS*G>2_#oIy|K*kp@UuVq{DzPO`AKalZ~0$RQWYFGqPM|;1W^EL6yWw72|_UAM0S2{ijizJ4L7QW+-I}9!Q;xSFJ4sB;$EH&8|pRBV@wy{v@hHRo%#;YK<-VTi&6;LfM!sj4MLSQ%p<xPnWYSU;%Ow;vXmB*4AA^JYNXTpRI)9lBFGW5b<a1ccqfu2sjLF}z<(uucdpD0w8Bz~@A<W-|v!gsnKfztr^aeSx0-BP`fI5k%FDT=}DJGNd)2+Zj51L@ed)^gXtesR|zN*#8QxGOm6pGRMz9&=X?<DA)T)mc;yFb^F&FVNVcxFh5nL)58Zs50-Hj#Dy{Qc$G;yNeF6>WY{buM&M9W=@%lZf)GTy6lHznt_+zT~))SWxIZ5Lq<=#lPrhpy|8^VWn)zjb7G!suxPGw?H+ZZ7GfU2PKEw6=o8-D(sX!9vqli)V)Y-Sl&$L%A@q(u{v?o2Vap~u71xrNzL)fCporbi@1!s0A!UP{F@V&sJR4LO*fteBzw%qw&fpA|1Pje-5oL^sw`ga`f(Phlf3cX1wdRK>g*KCOhDRO!VTxnd+ZxB3s$j+-<>A{Qt4IqDOcldHq#T=piL}p3CH%BA37(!fc`nqchZft@2UA-XP-@PYh4V&!0!xbtFdHBDY06oF{seOdF{lzEf<=mmR)rGW$p`^hT);nR0jD%br&*?$gdR+6!R<{3za?b^r!YVbD;A{Nx?O^Wks9+(RdrBcj2=Jj*6c9oV&t857y-G_*4(<6@2fL{M-^ta>$V_#EBKZ{%-;~I;YtKRIB3iB#lVQ-r$j(O_z7r82K-K0BzG-?^5%h}v`p;b&<rb@%gyMMUlz`?bmpgKsmqOdjenlJy&Vh+e8S;j2m5vMpp?$<H!mkv?uw|%o61qLcbKOiCQfledY7ek9SZk~n@1?6fiILNI#*3Bv#^-P@kndScMR2;CpVr47^oyR*2X_r-n+R6jv|Z;*}RAen_nMh5{MIEM)>d4*tN<esO>Q&8Zdz~WJDqjs^pH4<7mlk3H*Ypibw%*06#iJd9w1h2f2(MA)L@$6hc)A8=z=MBb&|YYlW6hOn4Q>g--p1K}31W4auO}Ul$2kIdp&=R+?GA<&k*SVV#kbaiRfbG#Luo=Z&3c;h%d6Hi&p7-uG9y+F4quHi*{VSyJd%!G;rrIu&OQt-X5xqo%}OZY4$J9RFF)zuqQ0gY30ZxEBAjI5nBm7Nw3o13?rmjKPS6S4tgX#|3ZTRkz;@d*cP1#>THDX%@SteY&=fr=7nKzHhZ*c8%m^GEC{N_HK#VXHT68IuPN7z+5RhL@K%XQFhW4BLdTAYdK(FLzSwV9we0CaXZHRYQ}d2azG7)WIq+)7)sfDU!q!?Z04EHfQpNH(g|Ue(W6W8lcuCT44RZeqn2cJ>hC^8iP*u#bG{;xtL0%)8d0xO&Pey13?*~bKx}sl<qtani*8Fpz-814klhFtX&~sy8;^P3gB+`zBDoef4r2nClRO+&DdrHk*kQ2ELYdeb&b(gzDc+9#Wq#a(He7zCB(0jt*ezTXFEgxmR!QL|MoefLrYdJkQYuYu<=YBX15g=X@oHQxKeIIBxR%tTutZ8MQi6Ykox52nGA63w3TMOVMy|yRIL>oc7^5J6T;5>K0Z6<<H&_kvQ&rIFJ5GWKJW7>xu&B^GnDSYvk?UBmEIMS<%V94&bkSuI^xI;<`CtrKCahf(1-S!0Lh?cdg**?hIblSb3!N)XmYzQq8O3F`IS7n|^R)7FLXPjZuB5vVMh)9?nXPs4+8Mk~?Vwb???|Jsb7pwB5^T${wrF&f5k*!@?<duMT_r%|LfjB{1I%E^bgfWC`R^Fuw7wum39Us5aJk+VjqqWe{2$(+W&N7&kw*blzJR#BFsYIejgVnfbqo<OG5m(vw+@<&5%kDzx=ZXnLr_Jh@*fI?2iMsi^gw#A+cZ+ZL(mOJ0pJ^JR6rH0uD=vC4Y(XHRUU!d2fCbu2UTtr!Tb8a9x6H8Jh2ytbeCex8(5iRgfC9}(h5+I&<S?ZM3k<>>Ut&ZRYaLKWu%Nqb>gYY*<<Cx^?RRGcW#xBN)HO8Dp>&>T)HhxbYL(q*k=9AvD6CCE!q^!OteT~Kwe^l5ID~ThEHEw`L8~t{66Vz4rd!y$$A)>Ph+0ZsF_DIp96ASoX>J)4Rb}RoG>qpyvJ8UV?H}cP_olx2L8msUotk<UhOz;6WP!anlxp-kjq5>aQpzRAw`lWV%YLaSukybQ}30iO|2MLwD=ByHysbs-Zhqo`@5;{)?60~E%vlqY6BCa=w&Xn3n2pyoo%T{{k`6d3Zhw^n!ZLK)S3ZrM)XnJeJh}YgH3(ZKJa1PJTSkCLG;mlWo8_hShQsh`cj>|Wq2k?EEw(97{0VML=Vv~?O&Swn9^l<P5}&q{Wx?1nv$u=v#$csFH&wL5?6VRGZy8nwU2?T71^?tF58JG@RY1>`OuVnOVs!k{e<e01wBTiZvR`})t&=Q3r_F{fKV#hos9LGgFmr({wQ<{-}|nr`*;SSXk>u9N6TkjYzI>D%fI&?Jhs&E@7v-jK?|Fh!snUK!0XOO3Y*;{5XBqu8!#wfCesrE0*w!W3}oHC91KTG^4t~KL*ni?@Ifa@GtmI@2Gr5kj`vsEG4FKzkH=@<k8p-XDJyoJ!V$b~vkrO|<udU^_^E)ugeB%l*~L{pvl69IdyB!CI^gS&prgwlVZ?<M4Fh`y9K}xJaIUW;fAiK&V0C7&C1-o>sS4mTQoM63k^;WYiw{$atiA-KyPjJ~j|+OFW#)6{i>(VR`VFtu>u_C4k0AH)uqV>I9(*@m0tSj6^~$<9WXSMCA-N14$M>8p-~W3DFwru*PY*;ticL%5Xkl7Ry>@>Q8<NgIXNQRV%Cg`6MV|PY7F#x(3)UYhU6glX5(+0y-KYDV`~heb)|NlXxxE80poJAx#c7S=V-!Z)yE3vwIyxPevKFQz&2_!vsK86KpaRcMX!#?NA)MOp3|VTiX8xmTuXYU5njtJxs8<j^2WJbOZB!yH3-ApL>J-(+*5Uqj>RQ`W=kbfTs&qhPsoFxU&x;}~Yc-8w)ll|7omBkdt{n+cg8BX2K8zWGbW9lru*sp;-z0B|-8_^@JyD#Gsu$$S^U^56k7xsua8GC(`hjRlngUz$#_S))0RO5R$ksPHLyISW3{cYC$S;oIVDuFa=Pf+9cNwN1_V@4^e%PC6v5iGDY-sPB`;+s}@({EQxw!|22KTu>Gc}jsBZZS)ktvfyrYg42wz1Z3?IfysX^DN<E&^cMze)(F(fi-7g@jZKR>*!1WD+iJ(4$vJBqq*x1VTYDQ+4fp^_1xDtTR}xZDLP>Uu3$b4t~<kU?tLuE9c&g2<<owww{{B%*bxp0x)PhTN;TrbSiPv=8yD%fuehQfoEs~^g@WUb>MhBi{{fNCGW>il_SU%f(_^oK4M#R$wfo&Z&rG*Yfzji9qy_aIDdb%AXT5FHvOM8n}m;F?V1B6iHJx=`3#F{mW;uS9jb%bgU@Wq31)5u@wtUJ$(E<&?)XKx5qBd#2VyfbwuR{_g;o*+!QRt49bi;$$?V~)x3-6eLv<PRyUC<lSh+&sQQ2q3v&6J+OYq|nQebX2a_1e^t1V$wT5f84Sf@LcY4<cs=xB=V*U3HFtV7S5b($L9>3IwfOEhOiR#l655V3{Q2m#2PS>NHR8m~#CSA04>1`Gk>@YrmTYDh)lP>CsPkh7-bpe$gij8>yJ@35#g?xRT$WQtsWF8P5pYG%OXLX+B1(1%QLS%GHs$+ZQ2@6kE?grg3C-1${_?J%=VN`7nv-M&~T+5HxF#{iEYv<0gnMsVN1AH(7n{t1OlFTyoYz)?#&>YMp^>~JCbA3+cEtQ$IyTW$7S<<))(u2JdNYWpYRDes6VBe?*62Ei2O#B)-!p*jQI5v@MVhK69I?>&r;b1Q$+v(KR2xPJ#W3K3d65`gP~zSJ;-!;(9Pxs3DovY(%=3uE|etZf5xIY@bhl>j@fzVzS>U&zTp3dAnxyz4+mrqYLWD>oKZCLQq@K=Hqq(7#f4B73TEr2ksNI>SKdcwGaPM?xeDyorGxqMnrC2BA~1y1YWZnt$3VP<(Bw!Io#>4p)@5aoYy5dbwitOhT;&^)r(1KL$3;P^uRzH*abpbCmm&p$(=PGQ!l(QNI}sQXd)Mkcb%FGy%Xr>C-xA7Gm1T59rLWD0}B4;k{U4`NfM~I7Ga?#e@vIAVW?EkUduko~d|}Ue#}djdmF!Hc5twMTi3xZ%(wShchcsfpq)*NE$yy@(T**T(N)`)vJsjp@kuDbx7$Z%kC!_#1lA2h1)T_9e@p*$7{nK>%`jPN&o8wJ`~b#r~z<v3?RvnSOktohPx-dI3jQW9t|7f$u3ZP_<1CP3@GhYX2+1PPv6P3<|1Ed8-lK<gc;pnP|f9O(yPL}7?%ky6U2_+iTw@d=_pB>^`KkAC1WIv$9)gNZ^%jznFpjtJZR{!!WLP@UJ<D2q7-1Uaja)4+_2=z89%`kI~kVG-rUb1pdf>EZkfEOGfyWPLSy)@D9c0yVt7Y}?ZB4XBJp-{IKv0)5t)_+zLEpeG!@wB?`#3GU`a#(px>OVWm1>2=d^H##WHhp+rK7Z<~Vv}WE;!0h)Qaf#BLb)Gn?@HsI-*-=w_zowbu!Q5)$ZZB8IYj<~1n{S{WkSPP_#v=^CJRlw3pF0|M?;fo6B?L`GXKw$<*&+NPaa!mC*8lo7o<KZbAp$k>cqAK)RRII<BxCkSH1#6wV%ef|!WAt|AZ2hQJtHd4sZj2sw9yCJSC5kQEPcA5Z*5GrKJ)Yg-V`D8tmMcjWyVa{i^>;nT~YB6my0E3K?Agwab>SQwLg_tiz-9g*=utx1sh*Q&H&S=|iHL&ln1;0QsC;dOeCz%Czn0g0%(h`|*;Cdf;9DL?bIvrSTp3E;}4f9l^R)(u;`P9}6?fRclFSPx5$M;`s4L6D*2WGcw%b0(2UKaiTh-MKk@OcJh_cvRhk!qeX#fh(uOWyDugD7ekg@t9-N8j!c5PM%d6&`X6{=T<^V$=}cTOl1LoRDjN)(x2H&ro#=!XIks=-l_C0LUN*3Ev}jP2pCyno}}f$sZfM>5<UlJd%xF?@_Bhze+slO=JmqsU*AR7uBt2LCB1}#SL0SvKo^TCjgsXrXd&-IikqOZ%Sema>5N>=%-OQ2Q$h(ClLPuT`Aw;5QWaA=DhBNd+g{TW->6c#S_z9Xt;BkCd)ieF$5gL4lz#j=aI0ol&nGfKg^HPM=nrPy~fhE1N~7RmzyGdQ%ixmILL?nXWnan!O%LQGp#VlERX*@Xhs3_Cx&5DzD5y^`=O~6Z36;cUuQR|DC|HVbb+~|aGC3dU7z|$R@zS)CCRG8*7B|E;I&&O*0{p@QW&DAKnws7*)bGr)pqjxHI?-WVFV24M5?Sz6NBJ>qHu<)EYC-1)5r$!6V`82JXXzA(y^B%h0k0zSi_bCH+x$muF*D}1&0f}-cR}^_9Rj&I)2x-gw*!<ZyCY7FaPaAx`x-%t6?14GCZItCtFOGpwe{1Mu!E`boE=~S;Xtz@_-@%*2+Lkne|jk<|9qH5rhve*qq+P)1}5Dr{KxrYj{&#DDqLJXWELwiDdVBu=nlbn|nmw8dku-gc`E0VvBvt`7;T9RR=6-VmrPC0ZxIR2@zP>m{6I=!NLTBmAN{#h>YhuWd^>_+X7I;%Vu>`j&9+2)sg8p)hFDpin9%Z!*-v!BhCa@=d`j3YR!fDV|asEn(Spp+D6Q9Qm8E4$8LB~A1I<u({I5f8NnK{+^hKz0a@>qep@nN&;#a=o|aoG??4PsXG^iP8P)+xYZUW}HQyLQb3PG)A399dW8HjeI+&`p;@Osme6WN)+e;ev6qjGbx)PYhxfLnPz)wSy!uUOWW%ao1-+p%aKm$^U%ccf)>x8!137}HsMXi>i1>|`kxF7YuzgTo8Sp{VNoWyZmketjy$S_D~flJ8`Q-B>MTn=y(S8efs{o9{%?3%pUBr}7A_|%A=;$}XC>4CZ6BXq~Wj0e$NsZJ47*L?pGb{(tB$T1GuS^@GxJ~&P^EO*EKCNP&Yx_o@2mDz3u*#5vRpc^br<ue`BaSG4Xt3;wiV}S)MF#bizC&e~-mw=G;!!>utwE&)h07X_~{BIov)iNW09qb+y{{z%~vT9D_<W{~+rc32-eWJjn{e}ks2JO&)y+zj;GWib9D}JVah$<QYXZ3YAvwm2p(nXXHtFh2LyroqI8gi;uS1&@f3GB3(5AXRwoamc?Qs4SS2)&zD>jlxxhtL&uOo_GDF&`~SfeQF*zd&{G2cgJD&FFZLNtSdi(D6<?erpL_?yXTi_rRWY9%an)RcXHgd_Dm-ZIUw}cRBz()NJ>an@U6Fc^#M7g0=Wmt0s^#AEp{pA<PdzK<M3DN-3pGWsxtVY$*U#fYOElivWTEKqGY3wOIVDzTR{~8SuO3wFyOk>@nMvf4)EI@3hxjtY%IcudP8ku9-XMa~rHvE-@0j!AwFUFB;t3R}A}GecVQDmp-9lM%LYBT@2;Ov)-w!y%%(pB&ibFih|nZ{kzoVbcy6@mW(Sh-8v*koynG`Pux-VcP);&dPJAhX=D8&1O^jd?Uie5loN_|YTj1sPYn<>ICKP<1W?iR4JQ)^aWXxGsbDL$%xQHJNP?RLWeuV49_&S>Uy8z5^4w`!mi?INa$|j#WYY@e25a?6EV@8aL6;(`H(POlTGj1}wc}}3YN<wskA#tKy88vruh;Wh5fv&SgOG(}z<TiSoGdXzCoOXfQe@v0Dqq-_)v|M))CKIZRombQFUHep#zxF9-SXcsD25f^tRmy$W7by@!AuOpv)N1WzgV)GGQDcn&Rm^hLMQuppFf5Mr1!$M>SAE%nj)p+<N9qPv;NjIx2?77xG;JwajE7`Bb4!LpVLlrYHQs+yH@*iCMlIZi|frYTWxz##Et=|PIW52dp2hi>lEWydI!OIx2Q;1u&D6t{(qI9Q{I_=osD7QxYl^EAK0}xuK<Gtps)wCJvaq`I4yNhK%kRy;GFno`jtn%zprqfc7BnSe+xX?;o_X}YvP+Xi)r;HU3t~J>)GG2y;=RQ{@IG9BdU*g_ScWz=}rTW52(~TW;KEWV*mgQ4i1V5C3CravIU6o#1GU!iIo|qiS3{xBxX2cBoG-O02ly30uTVd<vyG`TN826`xk;qC_T}d(Cft6Q|JdD?v|1wVJv`8nZr|n*tfp?L~S?-A|zBj@Tvqo;2QSw>K9^nQ~rKHS5ZBf1-A<$keyVdN9Ugey;tZ`!8`;+o3=XGTy5ZtHzl~k2%#Vp<oHbO%CNB<cS=r*v^#QNf0CMhE)9vB8iu?&1Y83TSyLUUUr`8yFX6>%N_04C9GdgOyYyu3+QTOJw8DO?XoMgHuvPy#JT}UUL~xk`W8-GY!f+#_2D$5S0r^5mD)<Nzze79RLX$CTjC4NYpY@%0Mtid~38;FDkgU1=k+GbWwm>b5v&qWwQ_tg)@zA${2y&Y?5>I`o@QS?mRNmsT8j2<p?H7j7_18T+9EBp~?xF`Q5TJY%aNrie!pzKKxiDEGO#hZBYjI?taKdPHT{oCyRx#{sIXJ8sq@qvwx>dTo&1k}M_O+^*HUiUJWkn{Jg{D()uu1*e8YTV1Ov{9<J!u7sBrF{spE7%)L0K84Qx#Su<Wj>%f+rT;*tjfJ0!j#J<RTzXeM4q81YqpMU_J7?H()fnK;0^=;9G0WUz)oJv@~is-J$d>8kU%Pb~J!rV7#SscR3{agB-3$lSB5{ltY&Gs2@S)i$93Ad{pI`@^l|2(S)&uMu#y)|HZGpxpi0XD&fS!6-wSA7uY6ZND8H)Pq}qW$q<kGv;t}tpscJMtHO6lR~A5Dyjmx#DZKE1by{6Hyn_T}xiaX17ZY&I#efKatW<}=6><QFDq#3c;8-2ClTjk0vzjnR8mrp?vPSbMq*v(cvL(&g=fc;kiD=oIOHuH&FWKpNCIWT(4if*F?7(Xk!nRiW&L6Q$Eypwu_1Q2lHlgOP+zc81DW#E{>|kSi($qNatJa0JSSKoj&~DeJNgZ==@Dr5+8DwJx`JY%WvPymfn<x3aOauQut(c#pW@<)Z=fW2MA{o()coZ7EzU|z)sDnoX$xW7fUAvnm#5uFUGc<AyKe$J;_;;^&TpO?>iP=|JqOmzGWr<GTM5^Wq)&W&X>JdV7hoN|=@psaWB7One1>6o&Co$QuuNM^3f%M#hIA!RNWPorFQg*T4WJS&%wQFzYE><GCc9CkF0im7iU<RTm7KpkZ2=j8Z$AH)3Qs!)S3BL4M+P+hW42BrXJfkW3pC8X*?P~yKf;T}(hr26%3194~>f<@{1#efz=?1$<=gsOk?w>iW^Ib?OvluCc`J*rO0f-oV9l3?*oL=YD5RfDut$0Lvm&}_IJ`Uc0D+=ib!D)8>f<(0_J;b#RaxR!a`cnDXzr=$M*@Yk~fw+>tO|R738yCBiJ`28{)P=}ilL_SUOi)J%;wD;+Yg0t?b!mTPZLI%;HeP(Ixv)BlGn7@zVkX@?Fh9MZC31JuVsu|n+xXu<hgIidla}RY?*$VxeqKrrka9IhsQB+{*;p^`Gy6DD*s>5I4C^J3qV`PU!OfwyhPWRyg`fCToT9L4$}(9eJ_@CU0p+Xy=6?4pPK`LRv#fTF&!0EVn8$&rm(!To4`qYr)|{|Bu*u>#50cPa10x&nXV=0hGxh<vrR>Tq6c25kV*|jB-{!QO@w;sKn$Z-}*TbTo9>lDCANa^bWmWyR>4O$g+vqy&Jpl7=1js7K1xUXv%T1|TF0+!f_3i|o;Lf8;0OTUD^VqmI8Cfals;U2_1>%#scEOJ%1RK{p+s#h7b977tO))y;s8g=2X-4Ogbu>L<D2!(wGKd#!2+f1e%$yy?RumtBwsOOedPDIC6FRyROq_QZ?!TwR7T91*a9V*ZhcPF)JhgIUwl~sY8&>IM9pl<|qpVcnp<U00sul*Aqum++FW0s|+E1L-np~@+{m=vqFJavVv>!L^uW-~`T79g<%^Kl?#)4<CmDYWF7(+=LjEQ+LgEkQZs=%`>hR-F>W8k>H#JiLdIf4Jx>U6S$OZ{>1p+LM&$Tl_UDpsv*$UKC(uMCyAALA+#UHQe-Q+ZHE?|7L0{YSq8$XDp|7cF)72ukbEsYM1==U;L=lC$O}D=c}Wqi9)N;Q7*&&AN((7UmeIN2qU+t3b<P``<|)w)Y9N$jsnoSp3$^#TbzFa{P1(5ZBrd0k4D+g|E}V7NCLJCLHMRhM{c@Vw4u2?RP$b?DG9m^-_Hdr)a`;j*OR8(6vaD!n5P**iWeG>5eZ<lj;=PB3T^^piyW7n)@~g%xRCqicbk-0@lM(XhmT1HIoDYTSjmwol7lc85Bj|=00vBiYe=VnM~s^+mP2v(u8yR58q3JnWw&BAxmAap0eRkK&!z2kfis(azbttCa_M@c#F86kO4gjK+oN6GH1>9uD%kNY2O%9k_cylOz(_9)HTZ;s-VDppdW^SZ%*%0syi0d(c}kDX|8vn8g0C~jWTh<9r|noG7a6&(!|mR<<ezVV5ushOzG_kkyU~!l6nO{jr+eymC+``6E8a4i#PyD6TE!RIMzw1y%Kc&ovCf2&qj`7CwsDa{`wq1)4t1nMzQESP=#pWJKehD6LK#Jvi5rvCaCH)a3<+Ir7nVO=43#a#f@3gT$dfhZaf}Rqn%$izN5Gr8UDTRHC~PdVQKN2K;_<!eKBb`i_J5enCN)z@Cbx@d`w|okT3kQ6+$eQtv%My*E)hrWyVG>?PbIZkxzyeSbN~76b{4QYn2G|y-pi+OC(-(7<nxFx88u^Dn?f2z;%3ZrX1c#908vtNEw|+dNYR6qg-(S1nPq-M_Y85W@w}YGDz+Y6F_L|`IHtDGPkH#bD4n~Gw=~U29Rc`G&un?h|De(uf=fpF6<v{=|PIH?v^8xeAvPx6TQq|wj2N}j26nbm@*7m0cUgw3di*|Zm{&!Prb{>5<BNtZ~!{+>=Zx*rGHy&jW91{R_51R-dWI|BKNDgk<jjM$0G{FakEwWe!*;l-CV6R+I_+fpMoY}5`tv=Gvg5bB0cCG)?nhHMq&xH|Cwd5J1*VZelH}cEbigEkZMvg&=)d`>1sc4Jh*pMAdm<~-JtdH9R*wepQpm3)%}F(%ar^xBga#0_rnw@fkk|eaZA2sS#TVI&Mapq=bp6l`mB)mm$c4fGZK#xDwRHDA~P;0`1Bu3Ia7n%3yqi%)?=@_H-;#T=Q*`Y>mmS-e7>#XB9V>w*J_x-yXfs5cRCsdoOm6x)B3Tza@vGHgTRCM7i{dLLIEq+eCSz{tGV(aK;aiz#&pOsAUxl+W|~~k040wZDNU*`u#4$_q8k^(bcsiYm}}%p6EL}-zdR!E%6)7j&4U6>4nhrlYNUdYswi|3Q%Kr-wsC-wU}u&R0u9YZYjxE0wEu3Ba4+0R!Jc;L&#b_HCNz*5ECu$V3X;@p%cKnpx)5Q6hRrxC&L1}P6Q*CVVMUee2dmn_rhD{j0#*i0>-l^xNp<a}t8m(Ka3c;AmPP@OiPcT)s<+UA${4*7rN&qf&M{7`Wf5dCTs}zG)^Dp{nuI^Z_>w^hKU~hJfz>9}6uhb@2=O-OH1Pq8`#=0XVzplv1T2lMn^j$EH>RZMqDfP7!>jn;5zC4ws-rw(G<(}KGA=wd?G$+#(#RIdJJnfO$TMXw{c%e*GrqZQF~VF43hzL&Zc2fTfphQ{6)2zI236RR-?D$TD$@`R@|o>r^UzNIz?raRPc^+Y!Hz*jqJ#x4b`~ng8F0glH|NjD<7g_N9Ho>jtHOROx!`|`e_LG3zU)A%Jm?!i*S0PzSA;n_Qev`C3;-*(xh!zN7_Aaay+VNLf!_vgEtX&xJU@hp8bG8*985V~sEfG~Rk9p@g#g%|Xxj&BK09`O{Lb@yt@zaeO~t96M;&TMhzpIuNTw|@=8lEzN>{gbeZc%QLd$9X0?z<O60iJz9<{Dpg_;YGM;+24as?Tqx+S0)MVTDC33b<CDUOBM3!PkTo&oVYN1dHjPFUDYN##B|8LeaZ{Ia(r-UN^@#5c2|iQ^3@>pTMhFyV=-2OL$9&iWR98)!m)&o!|@ojqfhyQqnWmK;}xP%y#3)>+eS#9bt@eFuREk3mreIFO%?9|xJ02(KA_p6U!)7_i$~h7ra|an-qhjF&>RanWMHuSA4c`fRbke#l))JK$sB3u*y>xue+pJtWrtA)6Hsh|os-!b!#*n|l8BrzmF@s7ZshEjEpp&P2oH$YCzLiTZ*y$3>jImX3<DzofBfynJi{k78Ii6N*r@fXTo-6g<wW<Joe>6-ys9OY{hJ$MH|hxp#@;KRJ(>8woJRffsJk4NKWtr0RmCZh#HO5%T430{3(AtN$(Hn+WTRmb)`UuvXZM<*zWrqT<-BkzZcP@)y%{b9;Z#Ql9CR=iG)-%#-PzA_Oo{E#@$2<NKa*3>+Adly?B(18}Arvrj{`Y5YlnBNs=>_YyI#x}$}5FhK(u$!7Uq9d*G!x~umFKJ8K^?z7vC0S&umY}I-WU;CXc=MN9nz}<t?PL69n(wQW7rK>9(ew6ImK`SCpvFZ|J;Jw#vY53;2)^Zff^^a@d#tTGPLN=DckUz2-UqCGDm9Re|`<70)Yddl7#!`&yR8LM}=#|8bpQ<Sr;R^E6bAbnIZ>_v5g<fZVF84@9VqaUQI?gL|mHsxRXxC$K=tVnx65|eqVLGd-bw(apw=4qu%0f-i#V+hcsTBnyAm1oW;&kp4<HC~ozYL0|A|*}yDCZEPAC$IXN(y;n(gO`^pi018ea$>c^L4PvyY#)t4Ya_cF%0FLLYg-;7rIEZ0>G*i)Co$eVWcKeMxPB9fHflHb`rX6vQM9CQzCQiG5CNA9FGY%<d|_xgUUY_p51t7vx<MBt4D4Oz+((m6X8%i5+769k;m5@fGv*d;`hm7<ntfLl-6Q;MCPy)6{Oiu?9WOcUDvOdk;T@Tz*b&sUSW$5twf{ItvWN@(xvO$c<Bucv$NnS%~9=~Kh?FP;nHa3`2mrJ_k65E#!*`(4CFqsz3#QRNYP>DDp{GUlu3XIQqVFXYv!VCGJ`a^l(~GD;Iq?YcAHe^kS_E9pnZcC4v<k;Q%7c25EIHP=!9MKSVVvytyeQLP+fSbr%SObrxU}2)6LqdoyTl7C3(LJS!cBa>&%Y%OHidS9PtVw8j_3{(f+_NF$@SpTot-E^wr(M5W8tA<+C7Sy<Pgs(s8hIv#^h#2hY#q#6WIu-C7_;Wvsy}Nw-m8vv8isUx>@zvOS^%cP*U@o@z$QA2|J}BTHx7tY`!B>KzRDKy2$HSPb29KjWfMLl5-|{5Si`kV1zqY#hZCH*W6woDp!fD(JP#d=FrzGe@Q~f|H3`bsHw^qnUjmWH$MvM2(q$&tm9JY2q*<UL+i+3haMW)bCPG3Adr!19YUSFtSmAe@|C`K~HmznMi#nlq9vhDHVxJdhuOT5GNJdpLa_R1-AeEQmP6OT<^5H{wQ$?<e8?E?x`7Ntop1kEMdH_#9`^14-g*uW^7sOOiL@);zz7)Q%Wuf)0vz!Cd^V!z?;c|qYE(a_N6i=dwVIcZ*?ybcK}WHmoPmheG>rB*Jxzlyg*1A`nH4`<u(R3TkZX?b-|*^$8PnZR4{3R!%NyY>!qZ#Dyb8TGYNaAk3V6-TZhwvpqy^Cmn&)x)e{=f%Qj-3F*oWBH^ZVwzP@dsopUp{i`}l$GhY6se1N~>g<(r!cuXrQfa!{Ij;5m))!N43ifbp!1(ErNGV9Y~K)9OPe^<5Z9z{o?7Qb3D*|pn6U{u@Pjm)qPDo56~9ERayR91V?4c3Pt|2J-!D-0iu3OZ)4v75gYz++W(Jw(e1E3Uy=N#GmLB}olDYQKj%Z=bqh{a}d?|HW`xlN(?ykN?L-09^v_JA~YKeqz+a&9y`T7Frg<?dmj4lbDDfb4#ure$=fz(ek=Qi7mr!xTk!0h*|!u8hz1Pt4T!1Ym#5VQX*UB_2kas&}Ye7zE9u?-+L3>xL2ZmuR$mWR>d3VCrxv<OX_m@0>G~rIyZ*q0IFXpmA;KK#Sik9YlxhhsLWtJ@3+T&FM%9bD5i8AF2)74u@6web9msQ7nWeWSPf9S7mL4zy-gt=kF-+FBlr4<!yH`Dm~9QpXijZ)3bj(U6%@JUN<zy3Y70zISz(pVwS&2-nb%DRER%&8b6Q80t`)K&=W{RRTTQ=8jz5MFoY?YB1T=}O9k~z;LfUk4(sro@!f^iFLJvir1{9=?pzo|cyJqq|#CP=x$wtJ&@6H^itz3kZHG@6rpRY2qc5nYFbcc_^aPv^#8bOI966;1k{qEM0vhd5>G-$Vmh;RPtdVNu10(*`mD&jkR3u)|QOB3odSEOijv>t-T3m@7~+2xgKjNBaTkN6l3k|~oPC%&Y$Lb)*CH#f{=BD4XvKiMx_5IS@lAlxp#yWDBP-c(MLj&p&~(j$H^!gx9jeV4*8<<#OxVN(3}(~=GH59Y;u2Z)^V<r(G;COrAO=orPwAG3H<w@Id><p{PGc@$3~x0v1DW+fUW3^%U|00AAYsYTcpUl2gl>`KsQ5l9r+wy+|hLrQZ6L|59vuO#u|#}m=HnpCh1Eea)zQm9~UfZ-vTwei4VX*JFyPUiXdz@0ebC#U~V_cj@DcwgXwjtg6%8D4Y|7=O@66oJ72un5|#B`S%)FO=g#?Ej&&OW&ycQh2EknA63Z0VsUT^dU9QhsULff;ruJRm2<#H}@`cG>EAf$o2V3;I7o%{y-}Dl9;6Hx|pJb?lp+;2B<mgn$h#+N5hA{YNCzy9Z9;T_a~5|KL`ca-?{ZW=(goppkgzn^iHOi{pQ-J$*V3tSVUSMTyET=jsY<OIk3zYNF&{&{b=XFfehbnvOO$YAFihS^=sBnpG;5%ReZTb{V{Q=9qAr}`=qyOm5h6bTw(tqrVlL2nc~u8OS=^CLe@kG!35c<bM$CMg-4&26}Vw*oXa_-Zejw%0XU4!R)a~1AIPgyp9XS=9i)Lo3_b=sFoK&qj7p9NEdM?!_@|I0Pkg<19NL5HEJn(Mpy(2wsON0vj_VBCXHQrBfn^s&aDScqpxljeYI4}BjL9Q=A`0uk1q?F6lqrx2r_BIcM{4?GXZI?OsMLCBmq&PmJx#CfbaKE9X5;6>on!iO^Q5GLO{~T>0md)NZs0#@Hea*R2b1I)mqouxQDj&(PPr#AL0dzB$YtmJEIv^`!4)G<KjLwD!N)<{X5Ee?vpT@S?80%Sg-6X?WJTu<n90$jWq{XFjpcRS9!O|sSr^!;)#Xtfzu>#@Jb^&ei5Eae4$FDj35-~*SujhEYiHLP5?2~m;@Q1oIKGl|IzH%e>YJ^cVApWN@CxU<)cgORB#u1lZ<hnr@O2&F+C^{r3h^9ZX^w0p!(K`!5Je81So8?shfB!<4K~l$))pwRhJsut<o0}a3#WW7Re}B7pUvXQ0e>136;v*$jes~C@qJ(O4Q=N6xT0R4K&zaHdy+&rJPPhE2LajwT*GgwhT**6ibrXA?`yY)SC#xXt|;TnNRUTTe{x#yJ%yzk#Ed<0%U&N>Nur#Of2QU)f?Q%i+QMCv@l~$yYN8R{|AZkS7fE#pFRXgA5JOln*lb&U3(=m6Zz>%__VhQ5EV>HHo8a1n`m;lG{Ek)~S6&nE;M}a1qhofMi0}#6x^Cb;6+wMG99QFvZvl;2bn^s3W}b@Utm%apmIUrXXo79694F!#E_~WlmGS=|^O9xyJzpGdYQr=Zy2CECm;-~Q+MUPrO_5~CtMJi_ucOncg_fyZf`oVTix<1k7lVKmJFOX2aeG08iZ)H;PJW$Yi!$W-u{WjZ)_`dV6gLBpH+Z;}w1qIB_O>D(Do7tF@is`yt$j7nDsj~15bl_cGU=(bNP(IxO}%A>sb^|zL;Z7(gb1(yAE{fjy-U;uOxo)(W!DcDlX1zTx(Lu*%u1aM?m90tBNU=QNPFks-Xc!WFcsm`C|PlY$MWIPOyv+4Ik{jEJmML@TMDs1PO|FNMFCrYujxbB9-j22G8gF!;@Er~yNS;eu-*ccC1k0Vs@}HVMQLqTRT-56OxEII_!BVoZeNa4Dl=kAn00>hL=$w6fj9<GROUH<lgAq4tVjYzBsPZMRfdb2ntF3U;#vw+;(|G?GM)mK;!cI`@-8T+CktT0tX>wMS=6$k9egLX5)|OIg19xk^Xm?%nBfBIk-2dLx~*(HyA!}=HX~`jFk`<bOi{b+O7|{_KOx{!PU16J0Bz74?i^{_+YBoFUo>zRU+c9UI$9Xt87*72O{0d6Hcjg#Avsm)>hB7wHmDe9(d(Qb_^U*ejda*JidZRAU;SvX#zV}Jb}Uv=+8qM?`jBHNyj+c`^fVMFqY%2-W*Qc!;)LS<rZ;oIB!s-1!S(V-IdV&z0OT#)BHDFc!IIBjtJC>zpm`}@Bq5`*3X~Iy`l=$@_Q#7s&d##R+vg|j8~>-_9C;F9d3-gJ)xabB3eW`HT;klf#w#Y=b3@9Enu&5dp=Z0gD4}1JvKo+P438tYGeNba^~>g4eE4(8<F8r8PWn%!?Jf-q9QaE|=OOo0>Ad|LJqAsk8nv~T6nA~`X`66Fs|9;`6pbu6@k+TA2hEI?;Z?O68@ZmOvPQvJIK}R9j}*ZTMtpDt$TQzky)-pf&zkFPhWycz4cZyZGcS?L9DdTn#gAt;k}!s++u@K92!08A|MYC7cH)HV+?O~FRyh)sKGJJOpux!-EhQWVzZeloqF5Zz%;a3b_;+XwyX{-*u#B4-jx*m;P(mA=I3dz!huF$Ku(H7e^dA<h{ZHG8wlzWuy?RB1zTHT^(3Md)@4O0}M9)jfIdpeGiA>-8Z%f}%D_<*9euZGzFGug5;ZXMPz3V7+uq=JuOKx9W|Ei??L5#T<-s09KPAw{owkLCtmFmkqRTi6;B5c{-$jQ=?Aow;1+*qe6ps}61)tg&(z&|NPT{cHz+*S!0DFl7v0w+qG@63)jq2R`HzS4*BkNshUhI=#l^jSaRe$a!$74mx}2e}43Aki}?h=sUZ4Gq*JBi-wl!Jg8jbEKuF3@-sJ;sPl|$pLZlTXFy%I9yb0)R3aYcOPrSXhnhQN2;!byDtXE&P0sm29UYi>m&97TDl=HyruJ#mum*MP$Bht-`77c?o|60=T|8IoXu=cbZD!epS*=elvhy}nrY_n6wO$zy+h#4fk+0HyEyR?_PQj!@GbsStTe)WR2-w52Ym?lGefJ{U<iRjUP!Sz)Q1OMPf8-&4zqp(f%nx68?N_~kc#adK$sZ)_?t7g8q$`MeB(-}>jPtjf+8K!>4BkXU}3QfO?AxpE=N-!FUNJbXC`U*SJ~bS8e;@Br_MGN$pRkfBUUeT^$YO1p{_sQN^@>)v<svDh&|$1Tb?bo4<Wj+_6SUWASvrp-BOb<13MFxU4~bShi9qY*2KU3dztl5?HYUTmJBs$?^h0&F#3xOp}>K1B-*;%Gb2zKu?7bE1vdTD&=?cHJ+Ltq9@=wLW1D=jRjLstui**)?i%V&f$2xg4B%bQf1FO|W?7${q>t_vt&XQ@v&2Rmjka3i%S#5{V!jN2Uw&AaVO@foZS+Eb!JdByYN70bfBNp(e2S$-cVT7W5%_ju2k2NyaMN#@HNta$S29&}03sYaP@FbAIC)jyz;MFlru|Z`68BIDUzl3xe!!~VMFbP_Q4#Vk{XFuM{qDrT26gu;f(yLKeAF<257{kR&;`fChtbUo95O5<UZ!M(`ukX_X)ZZDyksz7-_(^z_XLjzL~g87PY7bGz<F4}QKYPAAi3>4hX;F4Iw{m|wi41H#RQq$d61T&_M)!2%^&K;``#j+%bNcEDxeG;8gydo#a$FB=pEHZ3V4S>+4(IIILY5h(02~VWR!>JhNhjNqHP`6#i0&Aw>g+Cdc6@IurdOPUNl(FoUE<j*aNngS^;sgPY;HW4#imRh(Zc}8ibgC;^-)Q-`XWuJHvb2$2}0^G6i9mo%G9b16qYB$^(0Q#6)>3%dsf|;tw+-1|XGsYqC|hwV;Hg8)C$<uBAp8qa?d^yd{lc=PiQ>)dM*zR{j`?q%`9hkofsH($netZ^d{8WxDB;RgHZ_FNl3BSZmt!R0*r0-rv6!f);lO^DFp8oZ|2aB}I+^IsE)Qc(=&1z2=#h_-)%|J53Z){YPBM6s`{N3E1pX6zH8?rNz)7k)aZ<PUn(EOdW0phK}WFROqDS1s`2F{HYAb3!L^4EwvHsz0;P+fhtuLsT4_ap;GIQ4^r+iZ0Z;lJbPmT129|u=tTb@YkizkOP9aA{?$1^W^Y2r9e^wf=4zXG2_9kzz8R4U<q@un?J53xe<5F?$PLz^P{<Kq%?2+yCw$PZRK+`7#g*KJ`%IXjPJ(+ZyN=L!eIH|gogysEhS^&w%uI*}c%%$3`byYxpi3>K7Z$j~kx>Dw%~xH@fPUW^mY{9rRNK=7OS1y0n@F)Pm4jCWseWD8cvY|;3Llvb?#(Tn#xl{9F7O^~D!47>Xq|{;O`cqFs8Do^E;ix>n$V!IhX<qhsikA);_eLqHHREXE9{gW4eDWmV@a4}eS8wa)I1nx<}u-Wn^Azw#Jg6@2vi8yMY&(givQ?9VA3k@@;qq51#oTa?<99WtA`lnDaLyd5cn$#I3bj}s%Bx5uS-gCvaczX<|6lctIWVs{r0Q;2U4U2*D-y1f-N`^pA{eB0n8F=msl|S?RD0XjRK70F9$>*G3>lF0cP}8u&rWRU1Gx&)|TyZ9+=7ID}>pQrYOAt(%a~)Xn;Q!Lm;z7dNx#;QvnRxG12>%W;`6G*^P-+Nm#0LMNN98PRWzI6f!D;6hG$<tU$I~@$+iyu&@>7voG&#?dq+po3IYvxzsw)gQ#EumTLto;n%LTMGpYEf+T3%qjpvQ$aYhlqg#%fVKgf&d)Ae*Y+VZ<_<oheO!dG=_=pWVkFymH47U2+AsHa%UJ^N6N*d(Bq2#vBfwFlzT&)+#YoS0<e_tWC+zZ`VCfS(kXY_O$K`@QM2st~U$l=<FF=={)7*x>!OPn)t+Bl9iFE!O_7I*;}zzjl?fAo6wwwsjZ<W>Cj=dO<u24K{iNvaz#zaogbdn$lOtjP?X|3yA#czDRo<Yf=D>R%FKqilu@FnI0@V%7|C!8T86b`^+QRWa#Ra4su?lLw|ZNrhwliIVYJ)WwXP7pp9v?3e>Z08NKT*-Y9NaBJiP`KJ6#J<Pa1qatP-c4H=9eMtT|z(31qAsbJMHqkfI>?aJ03)9|sh{-agzPTB^5jZZE7$(|kPkH)cL-sNpf113fhh#NagH06p#L3p<PL^V%$t16=dRP6CI8PI(fn-79BT@%P$p83yNJb~cyh8$hYLxq|fHYb^iw=NJZN-IDcb_8GrN;m9O46h+Rc7bYQrYJ0v&FgIAZqrrRktO`E>9Enwv}(PAUg`056dGI#@Kb2Wt=aWf4vhYf1{7&8v%IoY-N-aTu~06DBIv7C@&M^0PJc7$X6@cax?5lH*FgG;%67c;{3MrCks0~&9w!*$(B1qRIf$tOoEuTja6aLOeJJgV>4%ax>GxgSyH!b)_mZZwHt_39vR#Y4~ZWo(rb7N(AZV>@O_*+J`+w9idrA()h#gNXZ>MV90|Vo^!#;v8`iF87_od86zgU`kjB|4(ZxOnQq=F&<d2bjMPe`w-+?}2PR!<ZuPvH-$JUc2bdXhjmYzy(vgdJyi3dD|ln2h9aH&`V+H)NMhl-4kg@Wn*>9LMr73#D30r$?B$I?D8Lu<>z`s#E%4QO!a5c5WRq?qk$V@Ej%(q{`je0`_xr_PS7jXb{ZFy-y~{Dg*j`#<TaC|f6pji-xXu8A&F7nl-=QUmodbv2YOk2B5ugc>8>z^5oRq>$VxlCX7pp5fWqj(tW@JnL6ucT{(XCQKFOr&WGGeK`r2F+?>=^T+TjDxJ|pTk(Al)vGl1G&rIYsuR%{F4@0K^P$w3N*7+5%K3%+Qqe|cpm1mzn0{oR&-LI^yHEv|oRv7TX={42nIoX?a%YuDX<Hjqp`2%$OH4N|(#ToxY+FH1m-VKMjPDZVmr%AjOH|s(xA%PVG-4t(49wh;EoNiS4pH}yMg)zX*hcA<*kbSFlo<8RZUIY;WdZ15{-)bwzht!1)r$Nc0+fl(S(U=7&FLx3t0@l?g|Q92!7pqwx7M-yfsFPP(&73HOy+2U_^;N+abyqw5h^6O*6kfLZO}d8GBoWn*=UPxlx4PT<cn`RpK&2N{4}qT%{8n>Ms`ueSi&#1P)5es%tQ={IO%HFp~&9iBtl1TJNhec(BLF@uZ-IS2;)Dt65sXXNujSCT?J``Fp0+HC7SqU(~R>Hk?`#GeK~g%h5IP7hbJnz$Y1lTx&5>OaEZ+j$&>^X!1BQNIRrca13Hn28btta#yR}||G)0l>z$DR+x`O}Yxnj4+G&x$eTcB{#t$76(}>v^I&CR69>9coa4u+-z9o?|$rSm$*}pabnfU)l|Dgn@0hj@T0h|w|+Q*aVmjwReR{w{k0gMJTG^~A(iRuQ9r?ejPn3trLLDNh$8wB({jxHDrip{d0{-f<||M_TVE3_)g_}$$OSm<FH_O+^uQIp9?C`h>=SM%#`nTgHDt*5f9`?z}VP0x{eYIE5@|4R8OQ|HMja(S!sIvmkV-XCFhVqS;+YxLa=qM6$?!+ticD%@yYgt(rv5`_Vq!r)CY>)i5FsA!Wcky0Kd3q6HSE{tKMpHMbd_UnIiT)HO=%VoIAN}bL}_4A=jWqv=Ibx&z(S(r@cGpk9`?@ur^%`%LlF_QU+Wt%N?J{g5^KAevR(Bb$uH$vl(+-^1-%LD7B45q|mUUky!{+H;8S_t+^kL|gnY^`QkhW31EuW1!c3TYY?@ALopTt1u(e~<e&_C<)Fady8K_c=cqI|P3vP1w%pEnrEpr|l(4#&7<2Ip1$0{fCGPE*RxN5}||)BoJJrpY^aTmTWDnlME5mS2!NwMB&MQNT98R)bSq}ElWVeg~Ng30FVaFcJQ}V9zyvUo)LjmegXqVMf0eDG(3(05EMpm79<1-79=|?K0LT@CG_PaGkolqO5e#GWJc_ZI8KQU-?EiojLel2I-QiqLpitFwJu?AvFw|wrg*$Fi6mwel}8Fh!LHzf3l<9jyvCG^c)F>EP@rvf76$X$W(kZ?&aNcu8#<;1<5RYC$gP2<o{aKjnuyNIqIpYyYVk~%3dey22D^NQd2sGAAT$nX(te$LkIhQ#a!?>jZNt<9VkPN;=~X{6JMDg?ZQHhO+YsEgx8?0WlO=@S+fOu<*qR4ju0HPT&FO%YtU@?xkaxlMh%RVE1y?8`UkN4Gsg|o#Qh7c=<RyFiY*K6U)X=CV)f<$0+S2-Zq9**H8fVBIpK7Njoj{U#%7`RB=mX@%4FXWURbaijuPEm-M?{Pj`?mUQ-njfhM)%na<Mt*=juIIOY_H9GK8(MXJ*PHjw&R-KaWi!yM-PTDYJ8AAuH2UAnl?Nd*m@)q&8nzpwSzs8*ODiKOv1A))0ifX>uEH)QQfS^#=}RtG6KD;Cq?;5O<N9){wK^|FcZlG(nCTVs&nhIiSifjrPn%nc6*1_S2RHdC$#q?VO5ZE<+|=|o>d6RC4|!CCnblS+1(vyd~!y}Z0OR=CQ_%fP+ky39TXs4N34DAAtB9%uYEaq4BI*CC#7`TQSOuy!rg6k=%d_M=$)%ksJ2rcA@aG5^TDQGuOx0mFt24E0m4uASn}p(<`DY--SzltBg#-n`itxnx??`FomIt)LrH@OUTCP$`?Wv;hK%vGwse29qt{~hgOM|g2A+S>v^P}cW5^dP@_}T<S<P!bQtuo@8E!YcsN9W9jLyEHP{%FSd7aKw-*v0eB^0dSS9=DzK}|c|y(46qIrOGxQ<_I!RrFiS4WI??J&$wKXn^<T^EsmsTCysqevEMHCT-am^VCy5zobuW;JkUGU#*j6cjESH?a#H{_uQ*al~timF$M`EI+v*cBx~BP9+a>#R8Mte<K*o@-uc=?aqHSFOou{AudF~IR_|zAIu8_j!K$76>WDUUg0?Y)QrKUi6(1v$6nzvM1ED(4OHIxmcduqxHANGuDe6N(1~gMml+QdViFCqD48XA0l}?4!jPv4(quL-zc|wx;Bl`sLA=;1s63zr{!lVqWScxzUEOg1RpQz~Dg^_02OB3g#nW$)_56lukdLI~BmW4i&A}N!s-73~?kk`3La_?e!A%!gN3vQa%9|2c}>2m`&g$5;o>Bgui+^5@AglH`Ncl9*6MDOBHO6!8ni8ugo&%x0VMfXTflvr>^4#&cPyP*xUA{EQ0OrB3s@_P<hH^n%Di(cA3pr9^CAd+sN6b;P82DQ=R@8JMTh(FTMhBs9`ieXe<zo=8PD*50H-DP~->5fJz-ICXLI;{?8KcA3&JN7=-o>SGE$?Tgl-~z-&Lx};?^XC@};=<!W$=v*;oEc;ZUr)M9?}phV^b~K{bHdO%i{@c*()~Xa(yrcI_2$Y=560I|GF6J{j0rdVO2t$b6K~NHVllz2lJz<wrK?s?@wSLm#bQJU>#|on+1j~UCA?2ooeJF9S&uKF=cq(_hi?P~b1(oD79tRc<KcKX9?r5DQTqY(00$Bio`{zP&H?i%Fva1FGYn8-fB_g77z{K311*a1BvQ2=YaXyJ87A>7@2f28{xL$dSx>%q{%2Cy6vp(KdP52fX>7;(IjUR|r4om$%9<TA?m{NK++*Ea0UAB`8ftwI7f6Y(EqpO8g_-<Lxf1zy7xP#hjU@i#Jnjn{cg7pk_G%qqr)}qe-<h&Qnh(Lrp<tLm1MN<zo6QHx8aB12qkQ7TI#cvQ-wG)h$#%IV*FIa~!FoidgnGJDqu>QxEC%>e@CTDLQPqrVR2<;LA53i``7G-Y?m8~Fv9A6MsaaPId1t-JkmRY18><EDY%QfOV^OXL+l~uP7uTyns)iOqvb91)_~5=>E1?t+724=*Fgww$UcE5(^?IN9pxO5|LQ66y$+&MA$h7_aU!iJDo-RtRW&m|i8OJg_H(2f-ZN)EP|DX;Xo-vOB38k%ucLcBa@@XF%`^Ohg@=B!5ksu-WfzJI$^Odfl)%+MNb0TR45*>Dr)Gwz%A1sqZAIdfQqnM=l3{WNg!$%ECW6l)js<gXR^M3(}N}FkT@#r>i(iDOI?_^GxVy;yu!c8*&yE@0M#{DHj<zz118^-&uz2pEQSQR09I>T$1i-QgtxBwBB#;N~We~An@RR3}lqp03+$R;49P&l4*yLjZQuOL^;ojDtTWQ8`Q@RdUy*T}nfK-s?;$$Dl8fLSM4I$-{z%gs|~?i?&p{%0&>&y9Lmx&qS|kWW*^A3S^6vKd$mw;W8J=DFStM{*JbnbP>;oBsA9oRny7_;4fOT{d!!JyreC1qhm{bZs;c>^IXyW7XdUc|Nsh$cO9e-utOi7de3$-%;BV$AdC$07NHA;0LQs_>eRaL!?qEQOt}9NV;m(;}yn-GN0W5lN2;!E@eE7N_A^+sJw2qI0x(vWdqGq70+LWfjWRwh+qKJ7eH=@rVyIcAdOO^x*FhzL?dM>vdt)2HNueL@%yM{^2`F?PPQkEtqYmZs81iH$~Xm8PcguAS=9zqfxw2P^v%SM7Xw(+X%;^-*-fHIwu-wfgz}fF>$QKdG|zO5$Eg~v`H-lA#A6-22?sWGK0fczJ3(4cgghY&5kdG`YxFTG(?Y0?Xqp8GleCXSdb7fCAu8Y#!3qW;x-$!b!MpF*_1x~Qyl$eyMKQ^6MUr-)c1yxo90I?#jV}>uvl00y9w6=xT9Ll9PmOLcxbM=-X%Ees%>F`r*A2aleAp~Wm|<rx1e7C-m6${ad-!at7a=ckPpfjB(_HgIl4d?0(5NC6cY{R9Vkk;<ic8NnSvH57DU#?PG-XF<YW~+Vj}Jd&GQTZvIzf%`yI&#__uUGOm%029)^{-vWy#Dy22pt-(Li>`@leUg&~h>&B1LqX$O{@&L_%UglPG2CZ>u<S+;0r~m)Tf2K~t4t;jp9J!$tiCuWR(D*wY11;z3sfRvEQMx!8<gC8csZJ9Qr=m8b@}T|xP$1VuSD<&-Z9=V#(}IU4P6&wGr`JKToy{dSVSttwtb=IpsN0}z4@3?ct;(HcyI!WH`RSo_Y3*O)AWfvZRa(|rSu9_2#|*@d_z^?A9KMsw`o9$i=`0q#faCqH&{$Z6m86)v7)iD6G`bV6*9qa^6dosPA7aS6v#VrkZB^M-v@BYj*HPOG4ug<JwdN=a<|EQ;ZU?=23%+|M1Hp2}gZEK72=Qjet+mP(Rq4?^T;?7qut;n>hB8n=+DC{3S>GIkvD*G!xDXwMW0k%)o8qMl@<fLtR3R`CV1AIdoz?|90VZfB=pQl_nY8AU^5e@^1W*?D@8gT_1Lp;b!-<Xi2+lL#>o@BfPRlH)AA3S(iu85-+oEF@ESK2H(*9}^x982?zedU;(~(nCAo>=PCbm~FU0GOP%CuaEhfhW^nadzE9KH-U1sgOKN2<~nvY<VJ%YrVwI?l*%jXQ}O2Mju2P~WZt=WOn~ar%z@8iP?iY6beMe<f(4=+KHoEP(7lQA!bCyiDOQs&N+H9FHN5)&k0vX^Q9*o#&FnayMy_lL#YQN=Za<$~#=b4e%e&TDtLcn%fZWj4!foub><PM4K#n}V-2f5UiUUxu@COL$?=s`w`!e_ATGH-d(QN<AFgalH=h71EWO`{jcxY+f#%f#$D-1Ib+ME%;yM20@VV;vw6+g`rw%M3cx-);lakTTBUeKXEBY9W+oI-+7guQ@u0d>Nvp6Ayq(>(|f`v*GV9wSX)(`YTr0X$bO?^`HmNrj>+IBbVxwAODYlKDND?Cs6a%A%Lw3a}@Kn=L{=+i;QMf12Scwv6_;KUT(n{-s=Ps&!PkKBe#De(ROLszL<(M6?^KhaWY=-uAKQa->T`|BXpVx|{WWBC4Y7mROsYa>Tp<dg_d&?QwM&OW$@^)N*fB4j;v{n;^6E@GMA_sT7etcw=WJV#8`;k?H3DMNvHgo@NEU_Kmik@a}Ob&;6}852En=%Ect{bX!m#sL+V19$9j}j8_cjPsj;h3Zt@4g3&RNGI!U(K2+uG&c?A*9jV9+fV-(%u}Ec|p|R*<Tv{ObhLgqgqoA_jk~7$<+awIHjx%*4!jgHYe^p-qfshBRvEc4Y)?!yeUS>u+-W-}?d(E`R-9daEhB~<6jY=MeuAy5t#B<63tTp&2RecqjLu_vSi0xo0UpvQ_bt*XPX24>31t~bDWD*B^ppe~IPC>rO_?)UHr}Na$wtlFdgnl8lDm%BG>^AX1RvFU!f9+<s1ofN;h?<<1HJOiBBMydnb`zDo8a~d*`jt)qnc?4!XC`+J7ERf@X^}&qK;NiIZOcDu7}iF&8*;8L0tu)D4szXygOHQ>2t7^x<*_{T8(uj#*087w(KuR2I>-|CQ<I-zf78~dmWmNOFmr%L!|VG=(g;pEIq9a}jyY`1xKW4Z6#4g2m^YST;^KG>Ut82sB>&Pui7ud1WlqU?#Lny@uAhS;Y=<v#xO2D(qM27k@SKSevR*#(6XzE0KzHpSVB<lMC`l<>;mhuMYzl5L&FK@KZ&bF*G2bj~`W-5Ld6dP{QG%@J>WpTm=iPt~{ow#PW+-n4BzifZ9KECyIzLlM_4zHoH$|M~(|K4;!>FPi`2`N8V4I~S{%E}A@cm3(LGE5RR`idWLYtb5nC{Pb34Q~kB8(&iFQM2V3-$xEYIPU$^$}8O4uyYBr!&vW`A1$=ze|%^>BFp(BJ9sX8GXaN<WmmhL18A)#kx6rX)I}`Vc6;n7lX#t<>zX7fW%VGMZ4T(%N1(mQb&I^Vqwo>#pYpPwDKnRw4uP9Qk~WRcf#sq>}V8)?_fR*0QhK`C6?w#J1Ez4)lX21Elkh4S(A?L4LENgQS;CCuh`8ym4=|H+N}ta_#&>bq>Ikf9Q@M<w9nu4*47Zmx47!&;L37fL(~jUzV?oHskz$m!8AGqi$YW=_qg@(2VH8V=Ejz5u&GoG%aW-9Gf6=U;+u}VaMRe9GAL1XFikP&)rK-7Q#r<&ME={}|JWhz`?cBI5{-aa`ag^dgO?2i-4<TOc{fi;@F^s5Yf&*yQWu+XaTN%E33u#77f7??TtuV2!_lNdWSx#U(?;Egzq*G3=4`<3(CU+WCm>qp0O`^gcTijOSzm+3ZhcJhQe(&>7dysE#>_~CUk)u+E?$uuhO<72fbiF3=ro55*Ty75H&K+^6_sBnrGmjqEjE);3hTU<A0A(1HV6duTMb{Gn7=s2>T`DpuciV(%Q>;jm;q&fz>BPC(l2#!!KtKu#sx5o(t3ay&MCD&zI6nIo)V%8(XYV#I_)l**D1t%k@Y!2glJrtf8E1(S^7cxN~`y>-S*#s=DSvMB%~tSf%Fl)88oz4SZD^^kb-Z*0oJOosQ050DQ_)HO;2gYEEyAFJ9E8ozAvT7+D3pbRk#V}k0VKKIoo(hq715AXlr174J3rQqtSH@vQs&hNLlyd1K3U=Lk{!+K=0*zb5T7!VqOfT_3*J}#T|plfeD*2T{erGm(e3s47svdFVc>~wTi7IF1(FJm(-cBA4teGZD^M?iwgwP2k^^oB3PG4(+?24gU5PEK%|<}43T3IXaw+}%qd<0p!Y-SVaxkKaE@AN3Ni>4r7ok<V2e`a3rCt4#un{rnbo){Nj1?`5pX$ay{uGFuLrC|DQ89IbZLQTFa3-2%qqHZ_*mIc!D8i7=z9fSx)zVG!<LBcGr05in`Zb3VHK@P%c8#`XF8c*o-m_?E(E6l=<D|-p6qn8uZar0tWWLKHVcrRVAN<HkH;gy2W27lK2U>yL?i;Y7!7uZy(STHAV`+X1g0y!O|>Mi{pcQS5&&-gva)8xt{zG!1ln>i_v_^6#SEBu8lExH=B;U+qFx$V(o?$uTg<)}1&!x>+I43XZ(a3blTizrrI_(PYJo{$6ujd=7{snVqj8j{?+TD?O$Om);v<>(l}VtH^D;&ijo*==i~(6b7S^34D2nzXS~M`><zL_hGC`mVz=v;i=jpT6O+y9jPWM525O(1awpABYZM{t2W4mI`4#Wx28i}-j16y`um5CSuipN~tsf;@8U;;HJGrGeCo}#Rhcz`3*sYQS4;CUz+6NlXBfW8hBXqUo9=_N&A@donH_V3ke^OP?zzsiMDr2}n_<Tz>-Ia`2YTjY78x}jCxtD{+msDEok0Rm%cmUBJLoi{JYiA$<B+ynl-0k_Ze`9cjp=T6f8j2{KSsO`GJWzdg6$j!7QU6f-zes|jhLY%ac4ghMAPr;!JGY{xLsy+S-Z^6^mNqvad#8ah%y;#=E#R=7%J|!;lx~<qPQbM>l32C$<#J+4DU~E>KKk<7`npFuIlLEC?b@38Nhd>@qEnx%|?J(f(x9VP+9(mOj#L{E&`GD-B-58baHqh!Gn*jk}7QUE4>wJmCs_x8cF_DDgcGe#zt-7zmb5^*y^Ta)j34`i^Fc3lBeXX;{P$b53DNc>jm*VxjQjbpqd1qqx-0~3bb1WMC^9K-(1-e!P(_Kqpzajz9XiJj4AJUt#BA2Z_6^kfJ*ydQ07@ael=);a`<=uAapVyY-Tn_l2W(3Y<sQB&}|1WL-y&(|Pp-|_`h7dLSe1Bt}h3%<_BS_$3Kn2h-gM|dLG?!-*2O*eA5>DH^(_D@|Ms9@u)E1+_#pNJHU_vmGM$SK&8@O)(Mr%sp3~Lw{aGU+(cid#&T!P6-0JtkzUN4mFq_~iSYm^{@!>$7YURXnVS7yxMTS*i+y@}99U08g0oXfn+^9;0s?m*Di$t2rwyf9cVe=7;*$Q1~fY|c}O)KDDXv+VWg&tb)ckBX}W?C%NaLWq(A1d~e>3Jv8On(ri%l*i`+FUBv|<HH-z0v}Uje0ZM}YW~Qjo>6nV$Ymtw%#x0aLgcb5t+~@_pHPWoEhF>_s#F{aCs5vm2>)Oq=yWP8n=L(1K$sya{A{sJ6jWgRGoRUoo@jY=3;O#P)>et&&{~Isl-?bS&iM-}It!g;dwN8WMt0>rsuY5euhSN%kDiOg6;R`ef<@S5!-ldfIh7={c7c*Yj{my#bf!oNhSRl8#$-q$=!-`*#j#^+SYC=XNdN`MXE`D-32=db@Nf@-ve|B&5GuFoCoc#>CzX{SoTZnT<(tK^`_MC8jpP-CrK1~&D61S7j9Oljj}FDfULmodx~p}oHz*l#*ValtVYQ^$`SFx!(#U;T6jPDJy<nF*xdvPA@m0#NO}Ft91{b>4z?*`@jL(=#ARia845!~WMn&Yj(?{fQ0;BNk2wbg?%;fgp0j3++3haR8gZxZVm6aKsOPzoj<0zNZz^*v$`wao)HGTM+UmY5cC<OjS1sQm(EQngQ2Y~~Dc8CNJm1vO&h|OFfXo7ixP~A)dB?lQxIDZ`W7g9z{5*C3s5c`$8P!`Z1y{dWjjN3^WDV?0G;ce513R$?t#LhrKdXh;ECN6hPt|fP;6gKLHHZTxcB--$L8dLLx`WNTWq8BC*@ff!zuP*}D*weIixO(5I*j~ZHKhR-YQQaW;@LN;w0ROoliYWPA%_bM;4LGOl=y`?III$x4472hEjisu&GVcOq{Q?-ivg?~k-W9c;Il`O3?0s5Rh~*qLd~qsL4(Yi~Kv(DxBzTZNZtR8?c&ow$d7+11#f~D;;C;~>D#aQXKB{-CODx2>0Z1G@ys_$#P{Eq=ro9HuW{cdT6~Mg<K!AY7b<cW_+UVw+yng)9P2%vw{eVH~4b#uD=7YkamkfwWfFYT^+OHxjk=*9@zm6~C4?%VK<IECuo13yQ1BsJ#u$7`Az`{+;4f*Eei`HQ;VT*_){LF+D<ZnrzCa3eL-X36Tg5$pjl|pC=F5LH(IYBsJ(<Ub@HodtvsxJe*Y4nFrgwF(I9lRT3@7<^3-;~htZ~mu>_=x~)iDpaVz9;4#etF&pJw#*{Eggj}6=N9pnTq%h*IIeH*4Y=)???b)dUEp2F>yjR*0n=-$2S-U8I21Z?-=wC3nT#gk?0x`^1Nyu&=c4#U>|n3Zj6vFEy(UG;!(%fU)&GqgC}<|RGu3pMp2VKJTshp0FTA8O+YPV=4=Z|0<QL>ME-D<6_E&i>#TO2Yyrue3Wf$cx^iYR9LZVscCa{oLiMddvhOqzl+uJFo#zSJulCk`^_6*OJVQoGr5?_W(h$Yu^#}+@ieNofFC^<J#mQ}vy*O^~zf-BP`+>r$=~sBjIL9rWA-0?9N_Mdk8JQlr$uSu8?L^`Upw^|xt4<fL(<lVSxiS&-0F|Sz!J!LAq)=9IW|OdY#duv%?mr6G`Lj`8brwcn+?2f#!U;skCdT1lWuv$u7VHeX+bk>+>^M(RF7vHSFAXtrZub6|Qrp2=<**&9#x1HR3E>&rhB=vaZtPUcBDamo;)Th9uv!6<b?1nCtow*n5q<$dHJ2!iTyo>+IOQ-{Qa)$_y%si?g3Uzo9}q1!strY2`;CtC@vomd`98gIu^t{z;C>vn$-WuzLk7vPe1%F>CtN9HH6$q6jbaRPznfg`BckE!WZsMyTG7}(n_G-)4%=4&XueTs7IvjrTow-$z$W>;H5t_}ReZ`$<J2PJ_q6WnRHeHlBzWuo@y60sOERzN_pk|v#@S<ZTXQC5>VU|Fpg`3TVEI4{URbN4-x6j8pwg!Tp0zV7=EbNdGn4Mo6L~IOfGZkjO&{<`7Psu~M4;blL^2&Bsou$ru)I80c5^|Cgk*X^Cey0`0(HD$IS}s~_e>T|I7kh~Jd*=AA@H76gX@muet98KQoUww8ckL5qP)PY@JT#1!ujMSX8llhp@6q}lZ{7?8-E3+zLP^CRc#=`WP)ES-rFKq6QW+Bt^l+*lLF@iR!<y3ZTi`ka%wURg$Pyq*_^E;1zori(dA3RHrbqvgM^6kTd0)QdlP@^2u+nHmbTXN-lH#aeKfzw`pF+1UGs4L7#zC+i{t@AFXp{YwDPoG+;ViGR_k0x+5`@D#ZuouqeGP|x6-=vKC{`>t*HT+R9L3+nrCdjTU=73*Y-;s7|ns!#p4(L-6Zh?5*a<0rTmUi#Zwk&G3ncAgzs{is5~2UK{3{*6>eWdm7aO5aV&eL%$|bdN9@piMS|W6kDxy6BwVilk~qv?xt$c>95|{IL}o!6=s7LH_Gs(pbDJsrsNpJ7bsuo&z|#8x%S}@`AXmhxA(4bv<;>e~Yn~f%@E^`(ro_vCGQ?tjFaZwwO5IXo9+y&)E~ieJf9ZvIA2=cD)W^L;^aK#)oH*o%^?-u|krC$B_E2GU<aNyneAUtbfR5^VYNS3(@f)OcEG#J!%HAJA(q*g~j)&N6oBa*lkla@;^1XlEX?o5lO{>q3T9i$xBk2Sdt7)pJsz-phC&Q+#{!Lgv=lttVOFW+N1NEFXZjYhKL0*12(hwq!9#P&If6*x+w--p=7=YG&?NSHAbTUmryS-ARphnK@ga)-@%iBU}6tgg2TX>ZB>1V5sfD$S3j0X(p!=2Q$FuQeZlKURBIa)0v%7tqr5&97+9e#z`P>5|(KvEwh1D<vfT%|bgNaz4P|0dK+=yZ1)dDDn$b$xq)gacTrUq(!AU>TcM=Q&BD&B~I^&cf#9du!^9xy->Izi>K4J+~9`BA=HCC(T%?2qg=wv;|?I0Yw=PV&NFfQy{`go$y70DAHVphs$x4PDTHTp%V;uBIPi-?GK?Rt5;DYC+I>#FyIJ#)_Z3VpEE2RcI+)!oZ~P6y{`JM#3EX}*f%*WRPY{3ll)j0colu2L!0Aee+(y1*C-S@$7jWG&}B0T$*1U>gdiX(faRfd>@;nO#8-tt9f)cL%VshRYz1)B7~&{Z%)6x*2v(S2n(6*Hu`>Mep1m>KF}Y;AzPobn{Mc0gk2Ov$jCU*6eH8|OjVm`VIfX>W-Uw;V{cosldo;{8jdBlzRQQIeCADpdWm6lVv&0{mmjZ)x>@KmP;C|WWt$lPccIg^0Y}_M%@d7)CM5kDq_Iy#DS|1~hcKF72Guz*u*itv_n!8(KxB*2*x29|jy-Dgn5rpRmD2su%ilFGY@y>uJP>*;{YX*_V10F^^yQjR9L+9x?YM+YX^Ezyslz#|+;~aIHc-|OeTMbBNX%PnO7JIj4()<t<7Jj_OLX~6YZrj2)%V~o#-tky0G2@)=8xHLquoO=WIhN{eSwE2O!;<>=A86saGjB30F_D%;!@=zR>pwkclMQialKSUSuR6n@hds;X*JKcw_6w72Lt&^QM**zYHrzh8`n0X!M|eiKo}moqo+%n=^7Cozuo3R9%V~^<(GD#Iy@#X$v%`2j5=<=fh`m>&Jt6+lh6W{WKla(>Mn-2O^JVs3qrJ{M6L$Pefd?I<bd_;kQv4|hu<D_-_t1`aETe4yzo%iAND+-gz-j#-@PmY57F->Iw+g$@LLQ*dVLmqqYYVgTyD&IUnU?HWC<UwY!N|ktc~LXK2DIO8vDN<Zlo=-;{kR2~TOzBvonenU<Bg=`3$t-MY8e2(Vv?h+@joodud3ud5rRg^TD@mVG1bOr4%rWh;)I9ww@0a4;I8}AJ7@4xCH-q2`m(XE%$B|t#e!{fwMr%orxqqj_Q`WIB%^XP#O1pWCxq3W`8vBxvWVt`Kt2mD<ONbUYehN0WNQS*+7;S{wYG;k=}L8c>nj6z(vjbd5`9p(CtkKd@*1<k^c@u>oiuJ*#l$0MPJMBNid<~8Pj&5lY)~Cyh}X_q^K_i{B|x?GuBIf207ocV#H<pbT_{XqbDUkxQaLs{biPwFSEmD3FkBadt!tm3MXOpf<)Q*Bol@P5z>lQcOigY8_P=6{Z-e*3EN&&y%==3IF{8}I;%jK{Cyj2(=^`}cSod>hT4b6gi?xRP>d|>Lb5KfNFchLD&+^Gjj1nX#i^j6--o&3EcrY$Cm_6IW`hlS)N(j9J@!q)^vnFzk{EjtKn}^=)$0_NlQe3H_)D{M9l&TN6X{2-woXF4sCpvjkXUL)pD*47fEJaklrhG?<yUYgRdM8#D)WHd0fD<+#Msm8c2+mTZy~y8}MwCDhJhVqO<QOdRjB^(1wynoALF=J#WtLU22Rr1v8p26mK#0dp={Kp18i$dROg|*9I+CutWxxfnERN&@xEV&0)}ImI+ygyAUvu-Ohjs%!PxyZNl-Q<(C)VDM&U;^>3*uHRJ?nz%HDj3+S4917dwhUaRmUgcyf$cwkLM>yzwVnr@01h`GC~R^r-&5Dqr}99VPp&JhxdQ<hU}5jAxVFs49X%dwPa`59e(uLawmw41PwpXB4x`)tp(78OB`oP&bO0H{R4FrM$+N@Fjfw@fui{Z3@-b-zYP`VZ{oDuqL0EULT*KURb5mkBw|AnGdtp$8MFPF0x#Y8YQ(Exvs~+G>8F{iOF+VdD`2Fwad&D^G|z_~BFsY&3N14p*4ivJfIu_ba~hs9*irvh2tu6t=tB3_c)P~Acct_6k?JX30HY}xCZl1KB1oN-m{O*t{OSQ%nQ=BPv;l?kuQPSo#*gVfmwqM*0YymF48~w}Ry*W6iVTcGTuTa>{JeE5g62B`XTj*zE*Z+&!@!k!P)y0PVE-BtoV+k`O-dxj=9}xN{>uSB8@ynA=qM<b6HUG?^yR^_jc?YWu6WUS?s|c>q^8NuMkJq8+V!Y-Ub2`&;ve@cK_ytZERHcZ)RZf<5;~kUDDF7N6%&-NlqIzy#vy+Cv-B6aqE2;``R|8W4NG&eZ>;QW%Z|bi1J!Oz+TejXelQDPAcx?<oQQD%Dt$ezKcH3Pb8ZOqYcC&yac;eEYR6aC><#oV&-(w8S}9=ayR0Z72Fnix_a5zuvp%oMwCwmufO+Rk^*cs8fkvYaAc+;!;Zi#i*A4y2FHSlH3cVcZBq!vH;|BnZkW>$N)o;8Fb{eOKUiy)Y^6zVN2JK3ToR|9dsd9j53S}l??O&+10^_SNoWZL>Bse9newnw(ko>vZDaWxo4@5|g&}0vW12ZdSjx&pmQ`(2zWDi8{-4Tv{AcTyH!F!f!0na(EZ1M5ynqhR1@TbM#@tuStO7q6(%GP)Vs%N1luT!HmMX$SO7!r3D<Zh9JaZ+}WamaWtn-@r1=i*a9kXMZWnByn2nA*4%SUwf?Y3V=`sj>obD5o7dMYxwY)eMCQIvlZv-(?@}7h9IV-oi3zScB`-L7Z_^3^dJv7@KZ}{?v2G`b4Xt>W))Q`AymE+Xrr#0C`j9jN#JVOH?ZRG|wK0q(v!PF1l=cIopdEZBZ{biA5dw-dV6Dyj0r7y|xI;>O8gOUPJ9Q<<Jh!zO-uA-6v%c=b}Q-B-2qDj;j^WS_Peb)i^On7W(P)h0{E<20|}wTG!YjgpJ6uF%zX${@25Nys??ei~0x3;!uiPs3;=hI4<eJ>QR>{hQ_o3lI3;02S|FwB;#7xQUfHZQOQFLCjZRsI-}{QJV7to@aAy0Sn#Z<X!OJ~pHD5^J-aR;5n5u=$X#Jwn`wCH9N4AtTK2KsJ=}oY{yTCl^W0CfK$h@M0X>SQ=+$3P=@0|*-{44=p$u3}Ka5PD6B>1n@t?VGB}*jUx83s|EgoeGe!4oJU{BWDgIpH01c-v~Q@B_17~815v_4EEd?H?@h%rVa+QT>aX9v`hFk4V8fbETrr)EP(mr9Uov`UW?O@Z=wc1LTy+v!B-QDm)R_$oubQkn!3>QRj+%6YXx#p;rnmdXpF{9#29&KF`xbz{i>{uy=BSBZPV&@S~R1C*E<4S=&W7YH_1VaCFvE4n9+Bv5tI#DA;!T(=rTFl`P>)PBv%2Q<lHz1^hZ!DCev2F>$H0`U^gkK+Wcpcb}3^I%g8-aTim(MpiirdXXc9P%x27`Mx4{zS&;c*4x{ap=3PFfw2vx*7#|uBgN~`o=u7pz;Pfeuv|#jh6tcpup+$Du<N10nMbEw)>~dxB#WD)phUi1-7I;px}yNE;!HJO;K3_>w-Ca0%8AzHant?99|028f$Bb+fIVH7?HsQOg)@D*9fP8D~>EcCB_egG64%r;o2dZ@)Y#H9ji<tFAl^6je*C6V~hM!mM4aLdCFLQOl7($cr+-B{5f{XrwDJ9jNRDi&MarwDeNa6XZwhEC(!*0C#l!uQiRlW8526R(8=apOOq!d$HxUwkF?vIcaH<+nXQOCTn(JzHN-LjWULHyE>>UEqgM2D;dV4gxt#+<)^fV6`;lgt48|q}_&ZAxYucF82BqO<_XLW*ZB`BFm2ua?g*uFOGc@ogawa2<EYZt0Nje|j@#Zm#8zCm18f06qO~M4>EVjbH9!VSV)6g^fycCar$WKV$99#Po%y9I3{l1~Ee1+I5Tx4J2uZmE0`yWL>ip6~y{?My$Z-F`!lk*Gv0L4fflBZwFlzr8}21YB{M(J`ZZL1r;i?97w{6|<FG|H7p<-NuDD{Oz5fKZuB2!3T`YuODn(;JV0K=D(k8@^uz)+i_Mwg8|I)7^J(Uf3|N%-DL~gzep@V$<l*xBV$HHTM8eMJ5&{U_Ckp0S(BB{Xws)Zv8j#(p%UxG_qTTG)e~CX&y50zB^ot25uU0Q-(*&dPdE|s+>2D5-btkR*?_`msIiK(TwrN`3S%SpPg3<Hdf&!*QKDIsRCr<70oo_IaAolbl>Vu3TO!QoJ9PB(!i8w2HriSHBj(vX}C5z_jMOA0*@NL;2Yvp8o<+#9kX0Od2njdoo>Zay9&x^rwztwY00M^nIk_F4C|no5S@YgED0GC(iq>Z5+MajE6phlOKOP^8io7f17_9OL~6b4oYl^$fy%D?dgR473++yG#B>ES>St-yqXM5`_)!%$wg<^UsS@Z32}RTrW<5C@_86ZGOCzoxQnL4Zaj{aNC=pu}6-LrY;i<1{XO%lb@Bgh)bCVtVS&sVrIlL;R9>u#3yNp2;rTazk#R7U9!STH2)E~)<EIVbszBLpT0o>g4jb#dQ3<)SM!@2b$e8dMU7dEz8)O!@Yq|hQ}2^1szFZ1TZo#JBX|1C!AF0D!uxo}A#(fWplB|u1Lj18Zv%Y!Fv>meRrUY^-n{cgi)uaQVCl@C^OeS$5`v0^|$Nansmw=L%_v8QFEsjgcHj0MXAiSMS^5xrr6jeCekOQzMt8$N-F7RO&Tlq<08It&&aW4EoG=3CPTk(<{%%-aPn#|$*Gh{g+=QZPW^5uyYulMZjl1GXb>SeFy&9A(THRgYyS5jbCn+v<%hq<dRbRRmwFb=gd2l&r!1IMmbiLipx1m<=b(AdPnt&W&ls@L6g1BAR?tG2wkdGb(vTS~+p;cs*ZgVs~G>0w8=WkMV+0YsLf}`gAiQ2>l64sCxAWN1LAXLZ&@&0w`S~P@$AJO#j_Z@oug673Mr^#^7NYF_KgkZd<9CjA(-*=Q3mm+EV1PtohdC9_IxpSfLgBiOu`pb<t%Cdf*Ci!^WRB*nP0_yU=X3$t<7zLCQSQivs-469`1@Bu#)*mf1Y@?pL{K5+%O^;g(TwARR@a8RbfpFQ2Dm!ZivKw}!iLbV`peNnmCbB^sI-Q<&R>c1Tri5>0^=%UH=TmSMDsuH`1_Dm98McXVE3@{yaHVgX1XNSUZ9Ob<~<Lc|Jxkk4OcU@)1|_4xLi%H@x~Y#IwA>`C6vG{4WtxCc^du7Oepi|LAOWJ~}i;u&Mce#fbVS%SqTvyV1t0V|4JX4DOs!1sRE$R8tPGJ+{2QnZe;_pm^t1lD(Cf53;zNmBI?i~)<7Ztd|2lBY5a3`UoKD1x4To<uD+Nu+-8v12O?BpYkP@?f}+cm5rMdwkj#E-KZu`8Of#p&omqH%(1EA{W7^zl+EkxD`<Wh-jsYiR5E&LS)XUcc5pvGA#Z;uyJ!4*93VPT#7+H`iOBTs!zs~q~Wm_e0MiuAF>nfbRh(xc1LR%!1l^l28kK@#MWRR`m%h5e8&LMOi-)MnR?U#x=;)x@`dO;9)O)t78-=6I8U{-%cM~D7jAFxX;J>a@t76@#8MRbwGk=gm3yMKTv&p%5JGMib3z$T8=NHQ9#L7`e29M*L!YxlOt*VR8di#y1aEekvbOe4m;}*q#(*PJ9z>P?Vj+MdceS%KYj`YbXj1e3Q$ZL;{s}<(&*OOl@M<ynY%e??$e2)f`v<#ge)2t|Oi^5{Erw_jZ&8Sam&y0KHh_y`Y{s<P9=hGlEYw}dO4q;k4cUh{?AE&+H=LRhen&`&=vRmI3&+)Ri=mc3C1uI)XE&7Jx=}bp)mG8~Snby;&A;O!9=!5*ys(FDuZ>#%To&Sd6Qf7Q8U<}2vE!)fu4d~pRCFmBm8Ts7${Q6NJ0ss;4MCZlHZZKmmH(2H7*ldhM_HorA0<}pdV8ETW`)KhP$U`DrkDz0$WJ}g&z;-5R2YkiVQiFT>dNm?M`nzfgRTtzYS|E{cXc3^@0b2w$e96Sa5I*c_yG%xg7s5+Q$<mEG_NJaQ}&{wI*F*@ulbgI{2+y|N>?rn+cJ`1(*~=Q0=J5hlh8##?zNHdQTjGg4|qN$G#%w@qjp4<!-<gSa?ve62myVau@)e~<>Oy?rU^*v)Mc1RrL0G?3nV*2q~ZANpUOUMX&bFyr<gU(v#41#6q5}V?em#f+frdz$*?kyA{{6NwF$%r6r#1+jCaD%i+^?KB5R~x0Xu##z*`N%Le&ZCUh4ptnO{ml6M#0xtmw;#C&{yzl`&7@voyl>^otIXEg??J#BnyFdVIjB#wLxV-&R#89M!Nj4JQ=Ppfo6OvK<*PQSUpvlyYt^iSl8$^e#JhFX<2%i}nwq3Lzb>qSHsB$PgzV3y;adE?&ECdQlgMkuezDDs&lyo*hGu*KQoK>T`mbFlWxn5iGBf7BY1;@X_cCPrVE)(lW-?SW50yk-&&J0S4rpj&_e7W)w*qx@)@s8q=Es{y(}`g(1(8JaoJa1Z7z)yGcwr;aYsK0O5-F*t8A04aqE2oVF<M0V0EDT!cWmkdY9pk-8?c$wvO)sT|l;4Y~B~T|HO3#9=@yK0$vOi2^<3Rf3318(F)ANZjk%A|WBT%kR_C6VpwU%K>>h&WuR;=+yDLc`1cFup?|%DL^>BTF8z1oYGYbJ|-!e<Z07n8p<Tsb)@Tiro>B^Gk{RF3L+oigA#3<;d!7W45QWEII=PhL6eM7jm{1PMPz!jkcZ^C9f|=3V%$E_|2-Cg)iYZ#&RbW-JrtIhe>e}yEJfBp&#IO`F4<sEQSpTcNjQ2SlsF~3RZoj%a}|4x7AlQs6DL3KKLmZfXO%%v@0G<tG?O6(TIQbwri;&Q>HIL#B3*-Q$w1hWYMnAJk_3_qmb^-ANpLv9FOMkic8t1xWH*;X3bA-Dm+;qCf7;F9OfIQ#NJ$4V_A;uJOJ)v8?$!W_g^Qi=L+-u7VjpgAQkA5jnW=J7>H5}K9Q!v&=b*TFV6h;XAxN0qSS{9SlYyoT+jQgJfWt-AS?2O?XccaMlx?LW)k3YtCzmWSS>HI7eCI$ybKOnW$mD^2vXgEDnI9#+bTUon1hefUzL6eF&-v8ykOzZd7}-#rHkL7?Iytai2s{IcVVz$vg%kE^3k!ay@lM?N_GZLvHL(OmT;6EhI=RczbX96LAtC_*5bTNgW=Rc$2uy(}x5WbNNEjC_3to1l8`-*MkrveLkq*Pju7?KznQPMF{Iv7%p5_@5<I+^8t!_=qeSFu3m;#i9rMV22DtSj22UyY@yVl^FYf@xhASv}K3`{FL;kH&GHG%ZoX-uvya=+4(&C6v|4-pxY<|dvDq%`lbL_7N(9uy3p0Ap^0H52;0)j3VPzDVwL5YdJb|0s)CkM@MqNGL2F<y(j7Ghps;fX!)v4Ly~$pFU(Hqtl=>rbj^~G{fU~R0X|#ytl>%Yo}C3n+0M3+O|QNSlPU={6!a(Hk=ikr+~dM1bNUr1@_-RmnkfT?~3<wxGu6>@vm1oUGj$l)+ybtN{qN4+<;**D`bGE!-ntvzjjwfq>3IAeHslAJcKoOs$aE6{C-fGg-UD|O14LV?DG^Rll4Hd9rnmPy(u9%%3JHRN>ulht_iBqvf+F&32$g|1(9g-tSMR5$2Edf_)Fffi1k$y5{IWC2uC=H^s`i;08w?OKsAPf^&P`-SQFOc3I@&>0uV3Rfg)GO8UwWcATnQQd@)2=5?M5^&bMjcs0}HX*ZkaiRs+7YV{8KKHY${?n_euy@LD-HUjIV|@khetKOc~w-MW+O-$&w%tdO~~7)@Ve4t&Cr7Vs^|dQGcH(sTX64bxG+KAnUQ=GV)5RNQNU${gE!rAtW1R@QX%y$@O2T{VUUikC2b+h;$_$bmXf6E|afM*rjv58d#@n1kM~TwV-j5HlEG93<`Qt_j)~Wg%PoUR-B@WKUgjA$WE=^8ly?huPjhKoM`s)Fz~saYcI5+rYVo0J!`Ydo2A!8zWV4PdwFY8^n?ps1JqJ(ZUgbIv(JcLX%|3jN8-w^+h$0&%U#@(D0E%X7cJM!subb2M8o}C@4iV2&LedPXJ)1?{JMq8#3W!0q@x%LQd`QZkwH2i<JD3nbYAe|Fd_ci@r7pEeDJj8)kONe-bbzXNvZD9A0Y>0%RftMqgC5sHQ_W5+-0l@L7d8BOx3HlH(uS>#bO(vx%>$Z*rKDl1?Ndi6Xkl%EHy{EP6>uQ;Z7j6kDc4#Hg}LYJ<%221YTx1<{&Fnf0unFj;}pmJ{!%+gGb_C=&wmKC0B9UC90O_cW6iQ;8ayL56Xh^$VjaAogwg@f1AXD)^}xv}_Bpm}6Ank~WW(t#VZs-kOucW1cc7eVRtjs2h}BvKjl<?!;@WSGSQ)o-wk!04%#iP_&f1uAmQ>Go-Wcf1>}c9U^8FGWbdUpoT-Gr4WJ~rcr144a9c%fFakN;!h^i8&bcoP#o)uWicW07lHjr{;z%fcl6|3TM^RUpb)aUPTopikgqW~om_K-!l}&NL(uPT_N#{^TP)<o!jZ*kL4sD|Xc`IDYs}-~se*6!L=<MQgr-F@f!<?dpi4o!+Y0+bWGSHtllS9W6zoxv6(<R07u}uF!EnK*nq9d+>w<D!e;;sY5Kxk~sLi;z8n6gSTGHY0n~VOKOaaIFO<vYZz$8i_+&B-6yU4TvP$qx|MvKF~-eU%XNd!_1ImhiTF=a}QBBIYcW!pi6bcxgD7ny6<3TJ?t0_w3>BR^{pHCphoSAlAMjphdMUHE~g?P^(}V^5*cEWe;#Pqaqvq^M!&+A}Vb5-F2Ru>5+Q>#9wMK^Eqy33gUu!>3^3oln8JdCc}J3CViYrZDx{%pu-QnVHMb?Un~;*vGO5YyXv?nU1r|MrH29MYPjo-+5?nEG4E8SSi|PI>$g<bgN;qSG0}gcPJKM(l*EMPjlK0N&#e}Wd{Q(;1oNBJB~8X`c^N3bsjfpg~z*KK~vR;8yeP9Y|`Wp>|7qWtX_}sYe(@$M+dzvXX8Gda)#M@2&J^qp=jHd%EXXsOWa&+ch^|DZAsv-;I@Qa(A!p6y3hvdv)UGy<2Yf>L?Vk`QuXvj^i$`SQT;9l4HCjBVSEYlUBQ*!x31$_lP_{jaxq_Ba4t{8$d*4Bgh=f?Bk!Nzb$LR9ya^^`#oakE8my^!sK3VoH@=HqAfnMD@m=a<u|Ie%y8Pox7&X>$REtFn<Lv=q1Y;|io0^5ju+rPNmwTI9h+3Ucld(~^A6HqmF|md)S6iC>DIgS|8=0oc;n-ztbNb!h!v41zaGUk1S-oPMB*(ruqU=}P#cit6Q80c_bi35ZaOMi7rj57+1f$=@EBRgVItkJq7GulWj8)7__VARR%wWisJ$JL(F#e@^(v8|h?SUi4^A%6J!KwUaPhyvN83q1~-rS!bG8n5;^Po^Xq{&Lvk}OVTqm{ZJPrUiLRBYJwJ#lqpK{M5HuDVFBxUnQC3gx*=k1=ESmp+X}RrojAD`Z!M+A_<h^cngkzDl+Yp`%6(hKlsi<RfB(L|u@3efnKu5#)^ZQJj_u5ENG-srN+R<F)3}ERtZ74{*9!{dI>FUtnsPv0%gaMQs1TpZy|5M?l4@%9p}@dl=(A$t0RBs7_^>VPc6xSjLVGfxRw#gx&BZErqFQon6^Vt)8>6{8U<QcdA3MjCxhi_6)A<0Y{b^Oblvh#_$;~Q87lK{%b>h!)}#AnAu9Z!&R42M3y+^Djl7L$Q&;jOcp*_KjGjd6PfU`9Rn{UJ+3hzBcf&yil%EH+vZ^MXBRvdgk@uuC1L4k*K@vj6iWVD<mB-uq+8f?^(qc^Cm$P_a|gD0D?@TfanwMhzn6{Y7fI0@Y>gA8%SZFg9x*PU3+`1tb*}N_;^a223&yyjkg>Q{#+i*tTqF7yagAd*pWsTb1J{@kaCJT+NJW-~TxRQ)S6n9SB-cE+(>TXFZvE;9dES#io$V>y&*Cy2P`H=<QR9(*$*fh_rOX7U0A5bD2a5Y2oY0^Y0U^@@cxoE31`nGg`)9wkFirO#_`ob!c3(-76oRM7h<l8V7BjH}_R1mnk69^OOewCRmwX_-j~2ooCY?Yc#8Ap`yZ(VHZ_&HQ%Eg^ncd)@uTs6Q`hY}RWY5`LeaEKMf&kE9ajf#^fFk$ass?V5r5BG@TO-wzKjd@VJLjcbFoz_B3wzc<>Z}L53;qhJvNZ8K{xj-6;(jq}b|MXikZZDZadJg@Z!<Qx4`N|QxPx}W@2n@LOPxTL{U6lyD0YUHLe#$iN<FFB*Ps|;hl!+DOL%V6eScF$WYpb1MJN!2^5hOpMjm;h-vzD*bYmWXWZark|gLvB#7bi~w;ZGJux<BjsooCO*)gHAV6u(7GA2|Y7GY@Sz)fttxvoplpn#xg4KmLjdB!S*7sl^QNThMCimL*Z-)T@&MA+&85Z<-%dzZB;qo#%RD@`#Z<hm5|ZqK-~GIFC*H%u2lg<oOOCs>2QLkDdIDBwVZAW+a*l429>K(0CX7MBIU=DQuV~E94enhi#jWh)Y-1`jbH7uZ%Ds-7qGCOq-4eA~BnTu;dPM&Q0VEyP{0Ep&pZ~j(NpUj)&<$eqk`Y=HU(B11dT-6uxqiZ^SbEaev|Q2zwACHj55{mHFBUK%?hXc(IpNvPQ((az+%5L5vbehQ){;pO8brg2|)Ny0I7$J98P#goU?lrmQV$<_K~0O&5?isALC@P}YUH*f=S`jl#P(Bk%xsr}dVCBx&y`-FbKOKftL=aNg_>(p`0$aPO!XQ(3?_1cD4K1RBY$z8XB6=d!Kp59__D?azJdlxaXLaA_uqEMz);6>Fqa*Ues_IYyf6MWPhXJffVt*l*}Ax)lNgqGs6>lEw;?DEIf}yp4hs;`~qFiVHYJQi87^klMh<wPG5%?Eq53@B79X*)Xu5Ef4PBfnTtkJzEuP?hZEA;ima=F(s`O2vH^p6U&^|A3UT$9{>Ehg3!S))X|`|Mcor!uy1m2>#x6yV%Hc<&<NRQf)@E%&fXb9eD8bZAWAy$Wzs!AU1bcJ*p~1DI&m~QuGl^rhZ+=4+mJX6z+ytcHjEMB)$yd*{Ey{VHEp84$tiH%#U-({n!0=WbA*y)?V4d|Jd$#$@aBGEXo!ckAb<USHcYo48E%*lf0g5Ueb*ZX)@=U#<TNV@|LC7~wQf9>8WMg_CEE90^1TsL@{k)f+BPkQ7Q)ygZoQN*w;OTGJk3dz%Da0c2BMUJsFRMd7OoMb<-I;2e=mzVq-&ev%!d`qi=Gj;2dBWO&prGL2`+lZ4UHY$1n(e?T9GseS@h81$ITXC>JFO?29PsXJ3f*p?%A(6>UXYk6cU|tu{T%%JEbn6+J!2{%SI4w&CGInL@28Y9k8Wk`41?GPo|ZIKPWr|?<lDDw%><a#`3@pyJ>is1rfQ?;GYokSg^sw3$@U<sDTbta=k;_h~j7I-YJB%O{N_otW~N~mLDpt;y$^Cdv~#<nEc=<?#h@Qx8*^eX+P#4Ty0qlRH|vA_EcA~ysw-%wVyNhf1F-7O`fo(chOAy4$YUnMRvo+dq}8-hQdL!J9%+_{BDE7u$7{?_yTi8&K9qAwXR^VQC*TVt8@i|6CY?#^oZxtUTuLbK;=E+0#xOe@o8xbyC!fO07U<i%|ju4bn$SEy^xz&WzU8z$VKdtQqF5O1N*Xc9|zjFnO>HLDcAQ9^iCNxx&q|E+jZ5bSA0*sCp5u4Pqm1@9D)%a)YGt7Tlgk0Xh?+S@UV4%Sy(j%)-od)PM0kA5vxo2Y%c@#nndpoa?aI-R1GdISQ<k=u*3DdokN8_bs~-r1B_lCg9<B<t_vzM6NJfj6FQ)Rv^E(C13s+?oCky*#}tpm3Cum%&K~W)f}I5EdsBA06H!|6_c}Hs+fBzS*@ppuKma2_32hT{(U?PjTBBV;zu-E-pXb!jD+$-Zk&qi8hEg4E)II!vj28&r(EKJL?-`@JkSoy`VxOd=$#gHed-emDn>bOz7l%0(r%mudV((%SK#{@gOS+9nQ%h!CHmm{WwpcG`JC{kunkhYb72}*iTL^V^0+r2C_thafokpW(cqP&2v5`{KA%2S|QHN+B%w<RTsRJgc0=G6q{SQC(R{nprdYO}uj%NT6*SL}vT>=LY-plV96gbxVPK0r@m~6y9=0^Z~COFANee1TLkRGPT93U6(J4xjCDjm@G15^^FuV6`(UY11dEA4M+tu+`|=|!}M;fq+kHC#!=e7gOH6cc~X&5vvVO@|LE)N~-*=Q3CXXUs*v#sewTJfDiBu!o(te3+@TN?1b8n8*eObM|vuqUUdah<u9#CJV+w^QFmD#}~^^U)ec)n>>TH@ht}|oS1Giik?I+e#mXcE^QbA)B!^=OIRhjntKh~sc#X{2*lwg|G8F2kJn_3;wmN4;)wN3?yNufIOkv5##@^C#bT$uImYXjBkT<rF-xW7G;KLfBtV7y=V&s^q6qSho|&Q(Gs1Sr@py^E^U*ROSq1Cw3!B63X^1$w>{z8#H8rdFuKGora4Jvp*LO5h@{B|7n6^=|@h1b)Tm|R~PeSw1bR9x@7L$FGLe?~0EPZGTHtjqIjK`0n-!{HS&$N;xphTJ)9{yjhtKZZ1?t>$7=2VJ<fWQr3^~kQt0~&Mrf(#UDp_%`-wJ01|j^6Z6R66kJ-Eku$vslvQ-JK)>KPIQ$#is?gk!22_HP$ta`aN3kQo;PN^b|T0Y@#fZ??!Hy|C32h5{!D%1!amGsEf*Hw~}y*#F2gYfK3o*lAGcoRXKanh-Xy*3kK>r*Fir0xT#qlDK7vCS3$aQJe)<1jqQ&W(pahw2X^5enlVZd;(8b??ef)Qc?15~V<RSId;ZvH+y>cnAoJ}2Yb4-nn&N^@d32M**@g&$V7*`9ZPr!gd})Y#|ET=B)|hBjHIX$-@S4TMLQHl+N|_R<!+}3ihR7i<m@8cgbt}z+SL2U~P43ThxI55nK~}+f)qsTN%A~GJeu7#8D{^acA!$u!+^Gz0!lQ7+aV5NR(v8nL>s2ZWGH;?T;pFnhx3UE%-oWu7R?&F%0j(1NJ=e6JLR<FLW(ii&rCi*I4Dat6p_I}s(-`RcOa-cCK*StD#g3E<sSoy^rHzT0d_S#%XwE;mCaJJ0N~ACs1Mt7T!HHvR7wjALXxEzXLY_$MOX#!(cDV(~;A;LF3dJh2o4+87fuX$$a}sO)3p8kX@U>A|6QWF<Ip78oPij}jIEFFXEi<DLb_oENYln}!A9aM*BZ6lk%M$Jnd3TD-{d>i@5tQ4<gS+hda`%214-@%S(p`kKqXIY>iUi&5I#6E9veMS5Pz}rHuIs}L-s}QZC&xsRe&A}F9g9JA-e3(x%EQHg3SoyipcFIn)z%2A`pM*g#S}`0T81n&kpmwEr%_i8Ge<W>=M8TNK;%q1!u99Gb?EMHLAjdQLj<z@mwUXTD+xlNLq_xI2{NWf_O~-w7S|l%W{jRV^>3F8Sl3sBLaCK`peW-4yAn`Y@lb5Kp4?gB`A%9X7VY=uH7rU;mF74j2VNEOeRNtdaUi2S;-TEWtz03SF({d@$Yh;vmJJl}t(YGuUkqM~iceh+4P!*+|IklE!~kCyTe>rpyDMw^Yea;Sxowo1-hhoSOJ8&*T9P$sc1)qf;HdP<0U`&cSq;zD|F@ChGZ%nA2Kq2cTJDyKCXeNPW-719u-igbHqxDyO*sTn^Y3J50Aq=CiL&}ZXRZprQ0pP-zfkzgFO5*0wsXK269hDuVacgdIdDw9gpkxhWuP&o)&=K|rngQnS;+Yy7;s&j#kj+-OsXhUNOAxM8}@#_6=R?qE}!svvCagzMiOZ->LEa^{L&4Rv=f!He7pcYXgasRBr?x5&Kpw`F4j_|)8E1udmFKQsQI2UHS&(%qgF|B4Fj2pC<06*t4W5TO<%tblYD*=YD~)4xr?B^F4S9oX^>P6asT>)Vm|T@5|^0D758m7HU9a63yn58y>J9lnhKg3VKzC8?VSOI?-8Y#h9Xi}2@4-E{jT2&Q#ogSCzIQ{7r;V|zFifKdN}8R0T1d9mo;!4g9a6Vz<!d@iDT2r88C&ZG6!YtZc<2h?DImHU(VMpn6;3TAEz!xVF3`QHz5<Y%cS*OE#VG7vspvPt<$rZBsgI{4n~A%+<OyUTEEbxOV?0+Ea`9}0o*X_>Nj@x_nEE+u87x@p*D=z1d32v=^b;9Bji-Au5OOMeSI6mh4ryb5|s~s{ad`VX@PB<C*Nm{v>Smv*k{hLfcboJjKT;GxszLTDO5mQ0Nm|CLo83;cx#|c&P~?~Jy#61ZfTcxoNpU-M^a{GbNx2f2vAzpiefVRnhW$I>gr4t5N_N#+wE{$|FB8d-JS?9xOhfMix$0JX}1PSfa>S$@G+`SGE!*j{Pf?Gvwsgjc0rY0CtW;}WholEmmO%9cL=h7rj{kM2O*?{wKq{EBIz_2x6f@M+k5YvY8#1A>m@{6$<al|Gh`_EONpzu{W!eXU|5xid)<D2#u1Srlgpw(3X9~S(m8_NQKK|CnxLY>3??F@<ZL>aN5|$b4p+^BMN9sV7gC~&EIiovXShw!JNjvI0KpdI2tN$=lCc^HP9CbpcIZqypBKprEWV36g@gxK#0zc^I!GE3-doPGK8{`AQj@*dEYrlunijC6ipe&wkt1lq$)G1er&)faFMT+577@1IiZr<pa0|3s9%9i7sDqExA~gQSG3eL<iWxb&i0<NcNnr=@31VKH59`T=43Uk}`RlH8nbQCffz(GHkKC-(86$XL@{c?uFL*#7H6u&yuC>B^XWxG_VA4$BI}vU!GB_Qg_cJ#rDr^+R%(2O^J1Es^A0J2aqBE9wQ0d$q0ku8zi-p1E{Lkjc+*-C2hJLN4P_KCCYf)E*Nsp{rH2TFIAn#@=qJ3BO7xM@vcLL1s*Kb5S_aqx$l1|AC?0ArXIWPkc|5LXm#>|9w){iOAGgO9EHtL)8SK4K$0D|gDju89Sel7NGZh#9bv;OUF+qh@7B~;9Y6@gO}(&CwpID|wBqWwDqrxRGnU0)G00TTX#eovGbHyDWaTg^WSj@s{SP&;Dh&Ru;aA;FO*FADd}UBfNRhZe7LeWF5V8aV_&rku4;7ei2nyguH`cn!|-*1!SM|8@IPnk;^@V{CT&2|vI1)b`YBmH=9T*5c}{LanE)-L!R6EQjC1EyU1%Qpd?re~6+Lr?<8>q~t$76oR`2H8BSH2@txnlF3f#sphPw4&il8R=KQ#V_N>DH5h3)Lfa>KZ?GA5xbrQL&MSCY_|dD!eOqg?*p0(TCfO(Ic0YWy$J%dmu|)r^Q=m|Z+;}I}8Af|7=h)a@zY!hdI0dt*X|w3CAUq{7uUpFaf|!}6Bz|XJQgn<>m|-YO@((T0sXaDKy!DR8ib-Q{wgSy71{Gbd)leerF9jWz5QnX*FdO!8snQcILBpPP37OXGTVdE9Bqf|WY>pTXHiUpg=X{W_{F*wUf2tkBH1ngGlauiv%}66iZHeN9j(E*A$@u@;)%L-X+3k^Elf(tP+qbk>8arK*{eUeonFa=sDP@BMOn|9{p@xGJ>2<~bOKGc46_`PNf|z@#VH7aMh0yBzCeTYdk3#c75f<Lyb-`qUo(Q)SdwnApI8j6)El)<0`Z{#*(_rd82spXbfjwH7^U(8+%n_dI%w(;*nbNo-a2`8}(d@dD9W}kkacn1s&pe7IS~F*Y>m-Id!n|)SJt_Jub5~Z9of)`@03L=qHakjvMZk+*mK&&KFTu7BAM_GzO<%ynkr?t)+)c-RKT_Rz1Z)+voc!w3y*LwgFOEY2VQp(RIiW|-f_i=7EX)kFi~>e(OG^owyWnIHtzC>?lE^tZ2^()ay9IT`y5_>2<gCiwzpK6hBp^5Lm~OT7VX;D}b6VNHq>^n8q9NIA^r<7)V#}EkWMVK#KOtj)EHe#z#(Sk@)-)HXOr}L?jI}pWi?g;%GzadwR6^6T6IoTb20Ksj1$hI82qL!+YjAx`x+pc{bv4Yr(oOOEG~gHHqXF{pu?Gtd+(bn;rS_;zx`vjQTdUBavHF&YUb$QQiLjOQ^61vUc>dF6*R*6BaS+|H2n2}yre4&E>4Oq82K<jaQnR(Es~&dp(WPuuG$MlOH;7=8u@eC_l!-R7C4_=Z;@Ma~u2hqg5M+*7D4>7cpucg-RIlfmU)BvrPkvfx>JTK(Ju1VCKuYS5^S3oz)7!K~2&XzGypc8x{n=Qnrak6W2S80YPu{?CvQV(>Ze#bWra=qwsjO>GM518%pvw3NLW_!xIc1aTgfe@2T7Z)D7M@f`KN8w3XFEN^lDETBHo+2P{AziC?wPcq`uZ&lW+io*3TZiSms6oKE>KSI{P(6NttnEw3~%QP8qPD%-^ng-_!QH2I@IS}*(Hp1d??qnQz!V;Jg_VyqR+w--Xo9FzYBn^<Pff>QI2b-S4?T82jc#xZrzhattbngH#<=8sCjMXnqtPxtiEliZ;KIZweWFdW6=X`P!rM>au<mNe%E=ZrTP9}@IJ7u>SW0w=G6xRQDW>Qt1;sd@)QKV73dsxBoG_E7{ww0(MG{tuoi4?ry@N9?P^e`RB|z1>F*Chz~Y9oEzD5|pB;A;J{zz>OMHMej6+|W-&H-$wHAgv7LY1nTZ0)y3*Ppl<_e>_rDMZ?bM?J+y@m`n5*wsoW-ENfp;Ub5;D)6o4d?|b-&4x!vCuln6ZWdMF=ijecpGxhu`gSQFvy{rAZ7c^LYl;>GS!1itEbqhgPt8J+#O$L^%%(|@#(Dfj@fEa4!B~$yn1^Gn7V8b!$}A`&**m8>)!w+(FKJ_zBT)MW3A(`5c0Vo`t`Vq+PdOsuY%DINyQvf4J(M!xC3yu%s*zYghoUc*D!T>vE~Y>6PLXNal4)|Bb*KvbPx|u9D1R<cW&e`b~7B*`%XGChQ>dZix3wndKT_+3a69DUL6B;>keeKEpMYof*n2t^7J}_1X_Iv$5-xQ1q#m`Fm%_(S3MEsSl~*Q64gtM^^lg>Ezlv~;*;Bd!z*s{GzpAWe$sZZYxB{3A}~xffVrQMaoN{G6Ho&J&G=>fu_-snN21>f2kJdPKY_vu+G3-t>%lO?6owg-wm)&Q09qm}cc1at1!YvlSyIy_lp5VC9_;cQVf>;U(dYnmY;;L<lE5VV{eP_o0<waDp0i{aj%{V&-ddIDgd2)aSH2gR>WP}w>02f&W5v2tX8d&TKMY14*Y<w6UyHz78Olli>hhisTaN?hK-I8Z$p@JdD1*BpQ@j@p%SrN&p<-b&GIjhM5diU-Cj4$?5y9WpAPkh#*mb+O)<s#h<~=v$h@}R|ML49()CB1+eA6V}dJ(snDHP~pw-cFw-VfRd)O9+akdnKsAAhJ#K17hc39frZRd)!fW4y^KOAF&XBN47A_wJY9G~T|e+6Qw>InXU|C<d4ylZaeo#k7^D;oCxy2!^pRO56BBa!%Smv#sXT{T#7%5hdFHwHIDytZ&-M6h)`HmZ9&E08~6!NsXxqza%b&G(|N?u;cBRVwRT9k!}h*bPI$K8FOb9K(fH^z`afhZVd%Rx(HVlsn6vRp{^n2zrt2@4+)^G`vl0y*tC#UzOX`}pZpwZ21swS7u5gI@|*Lc@%1-aKC<#`!*Iu-?A|oAd)#hQg=33<Db}3)Mx5w7N@rHX{nv3*Kmz0(p>TkPA!N`~YfkGizCr^1%G3kwA`>*_@v$UfqXK+5l%8yCcxKrKO#Ip;u1RHR{Mswt0g5aq0@LgQg9gXrwaMN9%E|9)39#TCM^_Hi>ipU$n&I>;d$((i4P@%|>4tb^ON6H*@?K)oDZmIO30c6ft!$xML!WQ)Q*XpBB%a0?mv~jB_1>SGG@NgVpD#4<lKL5dCtH44Ja6flc2<B8q(RYG->db8qeeOu6|H%LQAo*j35Fu)8@XUKoEjLV?|1rgMsM|FiL-RhFJiG;U3fcY;4&1+aUT#|##o4`s<>(D@og;vGEByNWcU_ba92@dzj6>DNxZ-u?#|u#f7R0<!J?1jHK6j&Yx(dE%(fC^8I*kbYsK{!CH`Y%>nVZmdKSJULP5a?)QbX7J}oAklEM~N;{#7Hg9HX^r0lRA>snc3wJ$fp>Z7Bi1-YMI9`Ad28gu2f6(b${gospwrQr|!Z<n!_aV{Z~do7}^HazoZO$mos_>G7pj>IK*uC5?q=P<bq2O2_M@h51nOR#*n;h1<rjiU&%IpkHpUPe^R0YjX5W8s15Dt05Z0{Hk37<9vK@gn``JA?hUqj%XRNS9eAv*S}F*pMen^B`jsd@@7u3nZ5x+LWuMJB;h5d7s7WH`oja#~veWFc#0)LFa)E)q5P{19!?^Bk_!ZkaLGlfM;QyhOkv3V_mxwRpj1F3H*qBMb;<&J>S~qj3siolHRk$rc?<b$bcgNA|9LdbFdo1Ivppxu115(?#^CRc^+1vdALKZnQAk~nVe~+2RwAV&P<_?L@yg3nDHM_YF7?GkoM{&A{jcDh9i}@^HKifpb8`=o5{h3=3=<^{Bs0kjgSv$c+fc+1ry6eF_j>B5>crIR1V3R-Au(#HTCR~WrJR9&-+?0HC{16KozW!`ve4P&80?*tt88dJqW#l&@#iqpF$a|>CS)I1DXkPKFb(YC(s~TdtcWn#=^yxofMLvCIw42(3u%JIiNl8dk+TeH$vR+6|>*C|HAk`(tyT0U6FWxjK7ag5_NeR1<rVh$In<G*>+<mehMD|ANIzSFkwg}qy!uWTS$tsZ~3-@ceE;?25MJ$)#W>;F<;CwoJodJ?aRvZdZ9i{%vrZf!7%dbTeSb)Bas9eTBKql-F5vd|5AACpu11ULhfWICo;9#AEZ82g2JoEDE!5(pu%bkA;U`v<MP;x>UdWO%YDkXo5QG!Vr~KQOA6~X;qIX*C5M*ZKf^nV2;z}%90r@EW}Y3%X7>nDTdw`t@vBLY^?<>m6^q($d-fo2;<#*2b(UYXUB6p4oOJ@aMX>&Wk>agi3oQAM1_$1dKvBV1qMQpAu!@~7po;}ufO`lEi4LB`+kM9HbC~YRWcqe%DG}OQZ8Is->=!B6nlfQbygU#>G{0F46&m>_>EDzs(~v8NP*=rJy9#i}!KX$z*9X_F!tUf2n>0=P?eO>{KlF+6D(!V)Uqvk|%M^r76TA2mx}eM70>K)EMM5WqAb1RNv_}B$He21SLoJ?WdRS6ZiO8XqH-{N|nVhRoK1lElDVi#Y>}*@vABShx+Eyl&dSPnO$^%_6rL-6hw~{(HwIGOF3HUUze4=f!$<E)i6wznqv@ODjGIou`oCMcsBZg$8e*`wFpfHft0mQy|WF!+c(rMmhEp)sf3WM^@E12?7)f{DWR1;Z`j&mh1P_2!oTc5BZr&+?5D`sl<k(eydX}zaFT{chx4)pcuq!!I#w18Blg1YD&hcA0XyP)xw*qK}>s>ssP33p`f{MI^=LyIh{R#lv|hd$;}t29!nF^%CFRckP^?-<HX87m*u_*4C*68nAU**P{UHH#CX29cs-mM&4l0sULBp?e8uvK7}e6%Ni^n|n*tv~I!(%05Yu==%0#GISG;@5{huxjC@x8ItcoAHuMA$n3j$)z{=?y{zfAD;)h2-4iw@^b1a_`rejUW4R_Y<(?S{KBRX>sC0#Lm){U!bR^0V_Job^Dh#xq;rlS+=7t%S8}s)FBba#Gy(C4FI&<Jq1?Y;=-^%ay|5+7Axbc$I6NSBZxC?*r2HTdpZJjZSP5h98gR*AgUhM?wGI#2iuYmXeP4diLVR57FeA4;Nb8Qx&RnL%&l4yoWYyyqznjuzQ;yc5zF={)O(!5rcRZE&%)b2FF#rtGMvL(%f3n|v+1l(#-?$E@~AU^LXJ8QPP<_fNwvYzvc*VkVfVRlrVW1`mp1`ccvX2jwhl9%;&+*=ipT#SUYLkqhjpE%@^F;gFctR2JtY1;P{T_6|21_WViPK4o9rOnYKYIFQ8ahX#XcCftdOxF)Bg%Yazgsep#AGD%4FNX+1H6s_b)Zh7T9H43te(h-b>i@~ESF7rq^Xt!I_O>6Z?;3oXF3m(=#f*h{S%6CioIg5g7R>`PB?I|!5s|+oG%QAVl8J_KY2>^qTByIcnCwnDe4mi|;v{xOmVK}g#%dwUG16@jE%XNl{Wcz9+!TEKLNetpwhvoC`vQH9H<MTiGY#ZK=HCH7Ul7`%6<~Cw^t#wvZn2ImP%f}g=A-oT7N#JUzP}?lBRQkY;MBiaaLQ@U*-S|mp6B;Ms9Fkg^iJv0OS^&uu`K;Cma!6bk8ll5%yi3`>!{3(qAq>~zM0cK(MoVM+QaOlJ<25(dR0<W=RkRl%jFqs<aEp5YGmnLS<spqxv6JRzUczrEML8krV~=A6Q6yS_n%pcBKl`hqc~8%vRHw903)alqLm$+Uj<qZAZjcK(?Q2FMyg*x&Y^-2A4q1Ss^>n8>l@+XcH>@ZHWfjKYNlGUR~6nSuG00nAgjQL^af*F=r~*Z3Uv*z!<TF7zx7zthg&Cu5JzO%6ELK#$372?V5^Qg3!s`ymu(;T7tQ00nA5j!&8OIuPF3v#U<-PLgs_8Dj%p<H^+ZC}&nI$5^rAm@JmnGfC`|G<#R>oc@tx*&aF~%(b26+*i$(-L;2RleDaqa|E1^=aqV(C%Qo<-<pQR5?hw@#WmC49S3loVAiP#>EVm+@MRPxIh13$^NP;!v)!a>0mSP*L%SFdGucP_Mwqvq}`O>rDB=5kTeQgLhvb+9+cUSd<-T~cIRlH^u;RcUl#gJp=wcVo1JMUJfN<D63t!gKBB5c@TmLyc*S9<wmuIZz}F&gX`hLHPis(S99Fm&T`{6VWX~=0JSa^rhUMGWyE0FqaabupJ-jL-NvH<|5jDgsaSJQyl9bA)u^uhk{lYH3piGY%pMBXk~sR&U%Dr71Yiw5k016N!V@GdIKv0{E=@!B!|a!mq`hrO9DK`>^M>v`wkRxA-zT@nI-A$S{Ts^a}J!oF_>rtK^w|=SO;z*A@Rs6Q6AHy(zgM7M%a@)kCr*WPf+DXB>YNM@cS2qTx^T}z*U~!ZWJ)cgg$LLaq&?#`m-Sbd&$BdMI<ng)0)8zjp&n!pN-rNmFBH>kR!~1_{^Me1b3;$bF2hb4tI=jr_bYmG4meJbr9)5JXh87ImcI+y<>?V0t#okWFqCux<I6YI*U&7=U+B@tnevKKZ1>M7b5Dgy~if$(|yQf7JSnZ*G8o5cN*TJcdH8}j65R{A!_<1sN}4_2nkJ4ZekV$EUddS2s<%O-}4PLK9I;XeMyaq5`eE}5^DEpX&#V`Ey51${xnl(8@l+cXl*$)5MO$b#+e_v?a?sKTg_tF-lqq>Rqtx<z^QfQ0DK66?{{!gwr8T|jyTG-d{8e9iWho~XxbNYf}HmPWk$f_*%;gOIsicAMn9`SxJ>W#o}kP}_S1^Y9{7xx(8^?n@4!Af8?*92Xr^X!GBSQ}qA^z!ZJ;$r3=*ntJ7Yj<!v5~GI%FG+!aA^<M$uF0mM<klZKj2(&j)j;rMm1YR=y8;egw_r^vs|NAaI27=Rc%?s#208fRSh3t&u3poTb-jM`bz;RE7a6N>C0t;E-w?Sb!hcZ(}!&{h=Ik#1&;{A(6_3jo~{_Gl;puQ+ve~Gc0on6xo}0Mzo(#(`f^YF@|%Dan=CX0M`JQ$7tJnSV3_;wODFtTdK8Gr&7M1GTKP(g3lFYTQV6MolSv`2~4My2wV>YME{Etpb6kM2pF8E;s8;P13=-??W&wqHg`oHp=+AvuW6e0*7o$+Avh8e5@HcBnL3lmC5do=UX;e?{BKGpTiG%`l#N*)DTcX97+L2%x)V|=lwRy&+nl@L9f5EHLXAmdSsfEbjfk5srJa;xg*U{vqP3gpCM#R!mTK=Q5m;(f(=zR97a!DO@hM90_qOaM#lJ!+mTfCpUFD`gZ5kc88#A-D1ujV)q>*J5WrvI2(zpEmE#vg*Bp-eKS+XTbqNMNHB+(R&ER;kq%L7DXN~LZB3~8f!keNyB$!xIa!`VnWr<^j?byJ2q3_SlVuXK0k?k+`0;XM&|g$1QcxtuLY7wQkh1jK<j&EWvV(Xx_$_V<x-P8&Bealp+cd^z)DU$>DhsjuE&rE{k)r;}_z1?@mvXaHd&#c)lS?-}YuiI9-<La*516-49_CPGX)ZH?42Cr|hgqA7*m5-hGjQ$%li!OGuYD|5~he8Izeg<Zmef3%W12lP1-Kd3;}bDr{9UAgg8b#KJ4j}J?;LO>_g31wCIStO8z1j9~BZim_MY%ryJD}J45tN7k~oih#p>NEOdFtBG~R>IHn0~#mwe>S>2@Od<LKqp)Uf`I1<o-i;pG_nrtc--YM=;84R$-i@^Hl2*i$9{IpjMd{)Hi0-3bF=wB83?9RN#F9b)%a7km3HknGOI*osI10V9nN|~{$(B^mGGi6f?bSc^eg0e!e&o*J<sn)))x`v1eCg0D3nosJerLGj)G7F%%w*oQH^g!FZzz6o5p-?nx>ePm~fPUN;0L*%WS|438}Mr#0xJ0US$Bh`1N=~Y;Pt(#)rYBqaYJwU(N+HGaIQZ;yuj5>WxGl--=Cal}uapN~L=r-|j@&HpVvWrV4u(gaahUcKc7$Bx=EXBqAatY=wAOrdf2tu?u_5akr|joE@j^raqg>W=l=gZaG<6=IPPDUw$wh$9&1*U8lO2@00&&m8q`tG?S$FPiIu^rv8@W<}KZQWNDApc8e-yi0sMq8aef7zMO;6vqb8DMb&-Dm-1qfJ*+gkM@<6=2mqr%02CM!2nE7;FcJwRVVEZS0dQK><L2!A#D?hQNWkWz{`yi!a6kuUqQ8%ayhJ87QprDse3A$UIcLI-$tJCj<F3bO<dmSs(fK5|s)|sFGpprfD_McA-KKhVs{Dj2JQo9AFwu#(XlLdLw~?qrb$vH#!~~)Rc%ab0*UQT)1NeTHW;I%VB0^axgBf<)0VGjSa|@!8boC&Bflq3|IVyw~a2kXfpCfYlw^w5{Nt!=82_2b2gL3{5zNW`Qr()-j*_k<_33-IKLatZ>umFf|cS&C1DXEG&j)A9=oWIMH;-%Kurw3#)x4VPifO`>)s-^H&c&@lN+I<C~EKP{IPs5+`8w%GN<4-@W{~1Ll<EJ-u<smX^Vp-@A-koQ?-Vq|D#kdxN>SJ!bw!-+mG^61r^4G2^yo_0OLF*qp`(_3)ax7QlQ$Om}6=vhoYUMD~Oz$@sY-(6(Q=x&C?=K$!&)DK=c{J$@)v#$4%~||-sSmhnV=cL`1yYZ?d5~l9Sj3=QMB6SX^lS7YeT1<>qSIrVUwfOdK;J}=WScrk&+Z-PUa2EUg4+@6r<4M%S;urmMuWU`9UDzqEn8TE;079=(BnsWE-hJ1F9`KjOXs9xP_NCbvk1sqX81w;pLN|5NCU^0j1>RWIMG5HSdB1Yar56pg5TR?uv<ty7Z*m2pTJ12_-}ih1n!XV+f{pp5xY?1YsE!S)ML1Y^p^vKq#kFU@f=nMl!o7UA(xM9jrs4ZeuU|r8vNT5pM-9U<~eb}Pt2jqUP|HF_`8o2VydTcdeRJVF0&;CRfVdUyi=ECo#$2LEHL+^U5PPm4r(5Hu{zz(_7nbBag0WZrPe}-1hiIUa<p%bqr#5oqdmuALuDcW^DJO0&GeY=T{iTc_8<Kx!@q%;omJcT`wyn0s17(W-O=uK#&Me2cRWe-zPjAR)6oJp`J^TD1SAr&VZe;d7{WcAT%YkdBkqk@-d(O9%|E%;8<Tw|tylTcON>3JqjY|}K_OIZkKVvd3z{!-quApX$kfpFz|TGD195HW1!d3vUA#|&60n#I3L{Frol>OjF!K)d8?rm~0I%OEtmk{Z9h4_{P^vpr5Lh3ZRLl9DI7&^))V#`Cf?yhwU+upb<4!6+OvKi>L|qL5jm-m6*ojcu*bSNrA~qoT*|l16&`1oH>Y>=4ty@9_4mocF0hK&+C7lyF^ZVBA7#0+MA}V$X#3634oiB^aWsYU6JbCGZ^>zvrJ4j^3218pY4Cl%y#QrM&@DsX8(+!=r<!yc|5_;7axL78{$&E-8{K)q;-MS}EBPFy+V1W<0SB%Pp>D-zy%Bt_rV=j?`5N_QRdMkCb0|-L?H%%-phzKa<T`-D|XaNvGTb$nFtd`H~^u;57mXoZXia>f^yA%R~HZXjrFt%)~exr%I5ci-xAqufpf1o9$S(I|x6aY1As4~>^_h(~gc>8=<T{L8AK0qT$HjWwEt0njtM^{p#w>|&&KB!$pFvo){kS0lP^Vj;~L0qLKwZW&Xk`7)9gk14v3(MBfoio=DhQ$2+Bnw*s$dupjGA@hMK?GG7xc5o^5`M;m+wtwwYr6*{<k<l>5OK*G<)WFI5Iv5?Z{!JcKXR?X#TXPX6_;X-8R#)w6L@{<KW<dN3P`0(E&6qZRIp3?%rU%XTZVo;{@}GA<Ulb-VGaPIq5^Y*4RJn#x>?xw(o@jRs1wD(c9}@NqLAdg{`py6r!JW0)54kJ39DitvzjHFfGR>_02%6!f-}bR7?RA{Ie4m!2>}5N%V0^|=m?XzMDI!1RqEN`wMJq_uRM1w-Tnq)oK1`~K@^!eCg#C2&rR>ILLY*q%G4qp3it4NA2}YfGH%U1be-YozoF%jw)I@{It`qa<g^upU;2Dg1f&%XAVSLAZs*`&Vm#~kA>Hep1_PXw-Jj`2wbnlGdd|O4*|FV$wfiMdgA5_yu7+tto;(<eRUcGtqi?O)(9Ty}%tQE>^N2y(hEM48=yBs<4Fj*MMu0*nd)d8hR)dC^HS&qCoK-qnF?z+UNaKjaN1y|a9PqN-rB4b_z|3u_U;ZSjEgq<4!!+jo6^1>xt4;E}NZ`y1V+ZkILiw4xahTHi$nblz#CCM33r>VDKzw>^#T@bCUpYER4fX-PQa?)!_1(fT&<#b7#6jNr(>h9G>Z{E}@;}dIxTP)scfq5;N4hMv^J7;Tt|=QH7%iNA&lfs)&_#-oud*=d{GIZTV1pkrw?gUOrpp{bAKnDL?w!dQnoZ?Ug^7IQH7opI37A8tIVHiBTa}p*C$Y7$RFy9p0kyG@`e7BBc9py04WENa7Pcgfy8LNPmrZyjWAJ%{lVkn5po&g%<gUE^sPd$pyQ3<V5^us6A&4&RI;+<w&ys7n#sEfqZ<R%{A@@1?iX->?fyJ_iV3cj8{%R554nzePpDEj6Dk@orERvV<-luB-a3U1?4J6rQk{I{Z7MCCYyv3F4x$@wOC2NA?1j1X8f_adpsR9@V+}{Y!LN7H6oKNHUp~6(S601Z#0N+~u<vh+>%SN<JvQX&6Ix=BO)^~J&C)Vn|vGv=-Q70xn=SHhCY28C~7a);u@%zL0vB&ww`p6thDE3j=#EC(AJBcb8X>g0{MQNpNF?AI2*%^H6IA{{sM9awnRxK>iVg{|w=?biv850%QX8z<q<`!)7>qdGMCXX<hy~QVF^4H~62x4=1go^vYU)1qeEzmqZ{>u)odP<M}ksG(9bo32#(p4cbF<*g`8D{TTzZ~5)X*$>5j`CEMz^ndRU*cF=xb5_^lNF(#r4^Vrh3t2YQQp-3aE%_^1IXerd<`$VbOf?dCU!bFFr&pYv2G!h&;@>Baln=iKK$bEZLG@q7?%oy{iWB?85#S`>2SCQ2@i^N(p*SYq59THvp^|~wfhVzFj&#|lr#8fPt;0C<<m2E9r7ErBA;>X6PxSQq^|hu#*1ZVc8b0dmm)((`pG^SxF^zwRWUnw#^^+W(h#%z<|e)dP1Y=s@Hv5eq$W)gdI$c%2qcIvTt0+6!!P)gL6S5JBaZ!nNVPX%KLFl!uhw%HZ}994gQWZ>cAN~j15Qfqu`<N39NS;0BzTIm%Wr_}_zrm;uj%Ox%9))=DZ~}OztI6!nIvmy11_@579oPx78hHSq$Ub$Bc~=p>O)3rPhVcYyG;768`cVsgo${P&hMQY3_}<+U8D)EZ#CZ!zYNCp47E@cyCJvmphu2xtt)p~8%88|_v(yYMLr03342}L?Z2Bx&*)1pBA2?0CrexUPg~`MtW`9`2?VTUkxV$Lwu{FpDomG;fx^r;Z8<LjDMuNguLG&$1Gk#UE`|;FJ8nOPEKZ-CXQ+{=jbF+_J6KjxMHRd(YJKJJH%h*F0h9Ey<_1Zvw8k>n_|KScXoe|V-p>3i_Q-WfJ}{ax4PN|w^gZc*Atk93kXy5Bj|T`L1&9V!<4jNRzb+2jb-vo&E!)V&mXwmugPmmV0v2Xk$BzB-rv37jxh$XR;jMk0<0u4}sjj_)7}k-Q=CQVqeYex%bDa4uEcM<%yiQt{iBr6+_w}+G?L69H>rqe!c*g-F3TO8Ow6AS{@KPx@AtJK^fJg>2ThWUuW-U<s`ENjGK+y1Zse~72GM`73=9MHxw8sQQk^OD<-!Q>nquWQl7C=z|he<=-bBE_?vyjO*ataQ}FpK!(KhtlTeaRXBo?d~%7sF-TP}7&;JtNBQ=A@gK*$2X!)w-xCYwh3|NVac4>Ki&NXPtFRC?G4v#6i%(6irh*>oE#FtQ^TmU7ix21yVTBUMFVY+rg|J<RWy5gKYZ1yIKeROCD22t6>ByrAUiImn4At9%Jfu1NN)SMM?xziBzbs3{5u`*d#N0W%RFV&Y$8nQKj?~%`wA_ddJzv%iJ<04xt{zGy({kRBv3x1iPh;1;x6nrHyhui=omdqx&6q*8a<g0wCZ-CK6!1SN2skiGW($y;W|yN(A%*L%ewbs){ET#|Vy;>!UK@y<uz4>lP|V`NBm1&|xgCA&hqbX^3&MT%qtIxsd0tm9Bu0!DSm5#1zecv!tY>cXBTnzVmSA8&5bY@75MB>Qi8xtqC5Xo6D`@cW!l4j_gM2^SX+XPQcn_!}20<)I-gL<)@Ni@}4|1oX|=@th1{ESdbp4$;hN3E}l2Hz)!`EeS4nc-c~1#p&q3GfX}&Cu`5H9xK(Ui@9*@-4#ce~8xyEFg-~_#_Fp&;cVOi;Xpwh^Mf`(|T^Gp_|K?E|7=iQJ)xj5>rz<~>eYiMHS!N3?R*M!UHBAazO$u?YQjDan82Fno*}+3%`TU^p^gL-R)x33FL}}&gQ7zDZ(Gy1ey-36F$3tY;TwVh&?@<vusUH6zwqI^co?<smg3-VvAbWWe!xKps-l(vtNV4<zqu?fXU#>soi7zV1KT9DbBC)mCReGBngKaPZEYp?l-e8=yEM12WI16RikVW&Nww!D#<QgcQT4}-kZd_q!=r-Onz-MaQHn7HED>j)7uskWIu!9$%FTtq@MHPU?rr}9}Ac2aT?n=gqyiivVrjL^dgv%s%OwUephLWqAv(xOFKwP>*bIqLP4y)A^W%r9TNOdSLG?50hCfVmEbYgs%kwphW@0bvFn!lNz4CjMg)76(p2!40m!t8L9J__%F{Dy|Y6S-hE$nP@}Nf_>8t#mzi>&dcYGU#x;CpHB+z(2x*K?aRnQqDK9u0`qZi7Wv|P9lsufu{aly|mB&%1$p~{tMKi7MCS?W6<W7c2<p8pbMM$WPW%J#)Y4>hkbPqTjIm<gW<><wV8XJW90&nwR+>LxGF8p<?P0TLk-nsNDx;ETU>fGIt7$9y%j|)Zh<)keg#SqTQvh(Ak|<(7CaTbXW$2&XkKe|$@9Ihh2{y5`+8_lhs^-5Z_eynro^!p;Uq07)6+yku!`PR?w=RzHl6}bIw_)L`YKe|>E{@2YfaYrs>INYw($putzQepSmJp<3jK6eTM!ROpJ-&PrG^JA!k7))u@piz+B_)Ut;bk#l+(6emLDyQ@<l^RR;b?6xrB)PwPcPebhna1g>86(G5u&FF?ze;m!cV7v}*Xt%nl`eA_=1?ISfl@&}U|v1Yb-xGvVoGFsSubur;LH*JM_D#wfnfPiaq%8G;UN?EGZS9HL>qpluDyT28Cvg5yeN)$AA{KW_wd^W;~XnWCz4W=DrLJtDTg9XP;*M||p5D>kMw7tNHyYkmBVJiQ`^FTP1PZ&1$-*{o8tx5vIE#uvQWSSiZ+$7g^Zf(g?Y>m0zfO0Dl5*y3^Foy-3Rfjo~1ibLzoy7shE<MpU7Ei*(;r<2L|)~Az}?47w5gH@-LsthZfIVz-1OnwlAwh^08Qh&w?zn10Jg2bb)#v74D@hvXzISTo*LyW8^_9x)){z!qmYrdjdN09%oum#b-Vo3v-sG%-d$FqTlCx14cz#m17{L8NG;6)T9;7ij6)dy(k6Jz=+<_cs%46*&yRV=}>qS;LzU)j}SJGk%b#=W-JT6xe{)tlqF`q1wis_&0_0%x-<gzbLEcTpi%R#yTlSSk76s9KdE5>*T2fbB40;%?dY;CTq<)8J&yh1r|TXIHABVY!Eik`NnY>g^Px!}bNz^Tae`<e?0)moX3r?Ov2k=B23yO|Jf3LmDD5Kw;9^gW{++gP`NSJet#;p@smfIqsdcN1<rI)D#B*4}fry(Q&Q34>h4_BWZ(Pl7gpDUyD>o9YZ%d1d4$!699RL%Umw7FQ8pN48c{RPITnT^qn0XQEv}#k{pr4dEh6r^3g7uMgTFh(0Mh!*n}bXXK@Z`nG=2Xe(W2{06^Y-8K7csqayr<%(NjtExkXR2ZD+J;sHThe|(D%@v}vu)ma&gT~p!S>txVVR3P6IYbH2=ou=cQa$+^oq9$u|_3w~XJc}<BCz{zq(G9E5<Lx4-l7kCf&N4AV-UQ3X-g{c2*IIFS=@_weh{aH$Bs||rjR5apMUon;REnVfO7d0JE}le0$;J{-=1rPF+6cuQFYA&RF0wek1S;^CjOAPvxg?4QZ~UH9&8?3PAr~aUlmyT%DgH3&<V}S^8Ai0J+u~1qPQ{3ppJB=ZD)BVcMz|eNd`_nTI8sKG5=Pbx{{azj6)XU)i6a7uA{0}R-#5fm0OITh2q-W*9QQ6_TR|LhTiw%=q_%KuydkltER7fInoY@CsxGjlnfQ9v|7@CoCX{xoyvTue%U0QF*6OQuEMkHoTN>)LgH@=*-HsfN2FA7%DbRTNXy1pm`ncc}UbSmp1zt@(`eNSVva^M_zEujVSKX5DEj&>kR0`3O3J%UBn8~91IIP>N+dkHVC;HX-0=f1V9!UU*`YnsdV=CRGGk|*goWW4}8z4S+$)biZ62)+|+%Gtl+%+id_Oc0g_(8hAUVlO&F)AnH`6;+*Cv}RT!mprbS(j{P^9T5WmeX#ng-DUv$C#i1<Duy`NSTq+fwe?|8A}<vxgKLKi4AnqRft9F@Zf*ArgnE7LoId?0vEgk?d6xK=Ehoq9W869xb+o}%KntEOZL*Y8aALY6orqtFg^N(1z<T#5lFC)sTtSQ*pTe{-Of{`;Agq20%m^F-6n|7sSCT;her33hq00?Q;GmU{Do_j=L89`szcfVec){PIcQTeHf&sW17$>e^PoR@g7R}XsTLXM(!0HzUK%F)id`biCiwX~p#S1EJ?a~+6fAWIz)}Vt38o7)f^jr9>KBnEe?BO6+H+)khM&B*GP*h#+d7f`*6q8;G#(=!j$wo!fAA;?kVpJ5J9ynFOzS&guJK7?W(5Kv@_QmZCy4fuS(jHIt$fiDuO?c4qt2w)La<cr-r;+m?<q6mah1(sCcM=j0~d|6(hLtaU0sHVgr4$E#{SsY>V`L`<sR%+vc5Dca4`TpKm%W}6D)XP>k`b1E%ieFDPS;wt$HQko1?GGr#n*3?3gh{w<6nu^cGs806(T`nYx!<8B*b)<cNR!;r(0jBZ?fG!cSwfcx42GZfl0RZFOP_4Mg2wIs6dTI7Ml5`acj~@c9Gc!hnGRLxib%Ay=%*q=RD!G`8!_<Qh|UVp4UF>OrTDrdmS#CEG&@zZUpv{G(V|BQHr}Ofm_p9_dLZsbKnKL@B}%@9DqO?nBtxRqA?O8#db;Zcu3et2kMEA4NMsqbeJM9I5^9a7x__TXJ`Ds{N<^)m5gsiOhbU1I(4301|Whqx)GAYX;Da7kbbzCLn@5%Mk=7Q7@d<5m>KH=hxe6o2P#uz4<XK0saZ4){elvTAu5<^$@E=FVeny={e=Jk+R_*<s(%<Tia3ek6#5ICOV3#Fv*r!&tderX$|jmoh-vDn;K2=2^Wja{TIZKE-vOS6JX?SuRes+6<^wpQjbwQWoWjwx~*QEP=HBW4;9bN-cQM_V)3d<SDRL;ZAxw5*cY0f&4f9Ch=)Xkq9h;$<|btu&k`w^P{yqhFQ2?BC(8VQl=v_nnX~hMbD;6rnfaoVl^f*abcok0@&LP1XoANQSWrb5|Hj`D;8Lj5Z|N`9nev&t@tIC5NnT!N)B7)wXi4Bg#rUdGc}<M4DHVQj9<2^8Y}nG+TObCT5H+tV7N0ROi6N`p%!UQX^$go-!GuQ#A@;@HKnj4TwvC$H%Rc}lm_h*&u5<TT?suVt1{F<Sn@O4F7dA0&ha2A`6n@EzLo6E3`kZW3ic#!VuTtksg8HR+_n;e9=nGpsC_><x7}hM}=JikJ7x17CjBNL9wR~@c%`Qm#yvc_m&nxa_azILDAA)(^F)WnKNE~deWJcF_9k=`x;XV&-gh#LuFhFXmM_1dhpf+3><9W~cmH0eQw?D+T)!+`|^4tbZI0f0Bt-y`wspN8F10N+RB!Q{ZTC52mZC5Ol>y9FQ1(&hq!`6mwZ#Jmzm>lx>J$(q<wsbuvuR?Fa$oEwd(TOIED2GL>M}xcEtxB@^B6r_|OJJA*8A#Vf4^ZjmW7xp{O8;XtJ9hDX(3{|;_2>&CHL#}D{SE+r2@lc_?S<02lJ>2&PLsvxca(7h^5~Q&^;#+~S=2RlQ2d(uW9P(@BizMqm$bdywj0E_#66BU5eiN}Aa8j3qCYiZvVC&HM?O+qr7egr%lHN4A=QQp4hIi)8QBYL*==YD^jN`LSdJB<dDAP2PQs~Y)Sz$d@KtA~p*5_ZQZ`%F;)H8<QoP05es<afFIfy@0R=l9$P6jDC^T|tskVi!Vby(KM79r;y8@r1ngP+oGpT^cyIdpM;TFJ(1SYrItSFiQ-3JO2^vc*HSwNfbEJF6!moC^$kSA$W04bD}o23Z_M>|+rwCJ$f&um&+gOswP{7@^-b_fK%Bw0CaAO@gS7~05fjX{qHCMwUujJzZ*bE>M5E*dMRAQFnnOXOI`>4ZA#=M^P8Ym{5m70<+Dus8f`6uOJwR~HP0<YN3u;8*mBhCy~9hnb!amqJxkrGn;2Q~Y?G9!8>V<LrwD_5+DC({jR4GM5!5<m+Rz9zHC-<5s}Ww2VBZfuJe2szloPEHA4h=bfRa>s)~g=&MB{02-KGdQ(BS57iIo!Wr$O*&?eOn)W^}kQVG*XA!;##<6(|=E+5o3ezcSjRcgUEWk0oe6`sXm=-=GT{FL&>A7z{ZAvFW*7tf|r%D?x*EK~0dT^X=1DuVNE=mPf4?3rVo}M%JADr+NE{K_n8&P4@gla3(PE04Q;e32i!+fhppwu%;VjvcoNlwUSu;93P_DKMxJ6j1}FyC*a9V*N?P^1U7JM<kx^SnYW4hJainh+Nsm+Flu+vq1{+&o(-(nr->Y7(w^DDX%RVR*_k2*x9civ{oHg2qvaw=nN^d`J)yS}@4z@pNYt`O~sCUL#_O7H=V)_suoY&(6vzJi@thu=}WqWx}oHV14JdmN;VGWnE(SqTN^;8L8K<3%ZCbbIPFS^IBZ=sFnW!&<aN{KI6r|?3p&}%`T+$?e&COTjICV*RZy<gh5{x@z6&B`bPm)S&KAwEpG#a**Ru@-OV2g@tHJ+e0t1wYlJi{KQL7!*3O8Pr7zf2TVrzuo1Y12u;naHtH%CAa!<CnbG90iY?EzPpcEOI0EkA&gP^+h7O)c@MPA$&-T)BQYtd%nI@c=>)~u5}$bU9TY5x#un*G49kuGNTwQG1gu7aXk;0Whc63b$2q!}5CUo@q|eG_vK*zWAmrnSYXN_?SSue<9)`aNVPxGECEVhh>3WW@&GTpRcocv(-YZIe*b+c4Eo*qn2=-K8dMeL%APuj|DuJ0jT7=HM8JO1QCAk;VOOCPVI?iiipR8)vq~#cucXB901xO*1j040KsE^*i#Pcmv(P@7bG77zzVgCTb>IC{Ocpc715LpBMx>GxIF!8CiDX!Y!a7yoHzc76AMGRr#v7u7E&k0m}zLcG@3UoHF~Dv7ONlrLW+J_VH0_yFO77RQgvBy0)JEY1#aG!k5Sb7QMtH$jZnu5l`;w)Q|{Kxz^C!lc}<lJ&QGTiKi&!>El+2q3&j8fyybkK_7$lp}lW{(SckJPcgU@m>l5-&-&+Ef7IR8Q4KVdza;Qz&ucmBki9ad-_mQNy}00c<xuWTkWCRA?4RNW#t)WcxntCV4{gdehO$$@-|%YdF&k1wdG|^IV9PGarc8rB$S})_UBvU8Z_bsLDl~uC|LcA5YqN+^An6z24*@yRQcwh}o=OxZti%==-vNw_LGUvdT7iQ{%eSzT*r9EGo_5j;Di$aw<N+R;i&L2r^L6se;?~H~aNxwa3|fIrz059%{An8cSCFS^pTr!6GODa+jOY9Xi6_53w)RbX`KfVh(1LaMbiKTZ$;Re2mBzY3losGwEtWlz%e`sV))ugLw0NBpqYpjy8s?sMuxVRSvA5Lo!bQ96t(`b~EA-Qga7Pxk(h(z^H)3o<%9jyR(36o4u9(<U;qNfS9y)F=_&7g6TLy&Z&yug=<COrBQVkZiN8YQSpulix96Otw(?WP8Z$vcU_27E3SrL?`I|PVCWJ07b?3*5dW9^PIN)2n)cUIR}gEJW*@-vm#&N;-?j!V=KD+<j>!%|>ct=694F|kszK6G1=6?x$scErfRY{kro{wsF2PAa;eK0gj<HSo`ru-acIZjr_;-hf4I=ECH_<?kshZE^<6Ak_5t{toRau$X?Yxm}f&Jz=9Xrq8Ya(9U9<!>T`hb<=@>$>xGXEV%`j|KVwC^d_K9$)uL(a9{O>nb&^vZ90+?{NnS+=eqKmAS^AaHFM=^$m}V<>H;{io?of2)vw7CzK<kA1DSz6(IxyHY<QryX&D;ZbF*9;ew-W~>B|WCBw&GxoYl%nc{q-8rtf_dS}_f};3pNz%-p5DT~LCJkUuiGk*=t2^(r$|1To%@QAuBXG?D1tsZ9`Yn04MXb~D67x#l<*p|R<PBJv7aG^ETgwqMzdi;>!j9HxHMvfq#C0(mC*7RnAv_FZb!O1|!98bimM$e=c9LzpN*U@ni7ysOkyIXUw>#NP=FGF#+eV%jUbEFKwt$cy4|F@1+PPwCiQ9+jxg-~?7)vKjP{m6tp?rXu-WvoA3<xzX^5J?-U`Yr-cf-dGkWwOc5RL<iHO;Lg}pny2Y!y^A`x<t%4Tpb!X3E{3!Cx5qm<)e|HUF312#4$pG!>w|r=M!#m<T}eCu2IxF)tOjY-bW*(0F#!eUA5?|AS6l%&yVe9nzr#2`9<2a$USdOU8t)h^*Xi#TUQR^VmVOO`k@30wEtw~E3#U;fc7zq7GQP^Fu^CzGkku`@&B!QE3%>yd*^&pl8%m_J>G}P8U#U$!=@~$}R+0E#!J*SsfQdvlYue(P^t{fh8AGWZIwyS@e0Iu6G!U#7%}%{hBowZp9q7I}AyH?fkyRe(T?6X2!XWP2nenFaX?J+;FGW(PjX2Z4)#n|w8xE9NPbXq8pPg^7R=s;cc7WP3DM}yDpij$o%r_jCOU;S^OMRpEPy(LPhT7c-pQFu=-j|4Z^in)<t<!AHA!h%?Ja2-eYM_5Fwdl^8Qy)JR5}T#;6rS*okmwp-sP_@T0`i?g6^No9S5El{?h}O?g0%bP{Z2S&$O56uWVV5tEJTQ396}`yChqPJ0$D0_&Xg;^olajKk4^YfbRb@*GbkrK>!2p+?5&Ju??Y&BAXw&y?};}!t5z}afz+S+z+Gfx*ec?oh}7(!6X@Y?08%NIgU|+S3IG)@^eVU>cU^ehRSuwyOn?np3?97{&2WD&T?(IdkxWwm>H{*ue7P$!q<2>W9rhqnvj*<^Pc1F@4YViFTODDOd5)=3;Uj;^Yrq>&0k4{#43skiFdwxf;Nrsu=RGM=zfs~DEW^neYDV7ti0y`9mfW;D_CJjB2I7+Zc3?Q2%#DG3)uz>V&@>9(rL^YOHT3eTStrC45@bGjoL8t>TLog=Ilt*b8bERkCNO&1=hdecW(&J-O({=4MNMz-bw*wJ)L49aefA60poxFCtb<^R@0foJ49Bbn=UFJ9+86p@k7%|Ve}0-P;{jBe>}HAw!~`I>K9zoqE@%Ge1h_k$*Y7a0QXo9;wXrPDUqTGob#b`=FU2hLeP@wDnHzfU?S^Ua{b(qS!H(0^g(Sqn^=zS*A)`DZvy4zV3PX{j#|%J@bXF%Lc-pY!)CHKNZn8mX(YeZBPZ{&@#Lr%-+6>7Lc^~eC+`g|rhkko;X#wD?nu7cvR1%Q?z^{QLNay~bK`}^zoVWo;6b8H=xXdX!4Dv@s!X~rznFBiNDlsz`QoebQWW*gn_d7gbDso8YAbmYSWD58W>kvB=i2dEMXO~s>KxkrMBcWJG@-F`mZTN8<gFpjW)zMvmZ)*g_Bx@ax8>Z~b?#c=y(a%Lv9>$m)=du|bU35GlZMhmVA$LLCh_EGKX2YGEp`QF=83-_!rf;nvT>BE`PwZ}<W4_ve))n`%R0Z@i8lk$boGw2o=%Oclw%aVe0#))^I89|zcKK_cqhuodccoOB$R8{+`5OZLx{+^*={T*b*QkP=EXw<MEO!T8F?!E^a6414<b)JH4}2X2&XXAFRy!EL+Ol`Ux=7~E>v<Me^r&`L6aE1KHRbG+Zi;+wGJS*l+4rC&<tSjIA-4?{U{#6a37x>&xkhYekmAe6)132>wAe_5<8;D-j`~EArXg=p0?=>@RLYaG2!pmuYrUa-tQBj2u*1GYP<XpYj{1EnV6u&fgW*bar44e_j8CS~c%4Dun?>;r>o&^@UG4&H6X{ucifU3CX=`i|(hiOnPlBO{fnb%ijyNeyKRgo~8Y0$x>-*r5PHk088<CnRt;sJ)3A)>Wkz+(re}p+n#mRY)ZCyh9YaUFmk-D<o@EdKRseVqF69VC`oOhq5JJ;6g6B$!}utD43+zpg#Nh0d-Rz&{t-~b+{zu7(n6;9)`u`}20C8Fv5=^j;h!?=U$aASTGzxe>%C}$c%??^`<zIOTst%|LsphDJir2s+o!m!mM6h(mKSd1#U<7bMIGknDm#A<`oc7R^GHe#iXZvNF?N#Mnf)Gv?h`IQl1R8iCobQ)v@(I0I>JOZi5n{C2qwDeC+k1FNI+cPP3L->QkUBr{kkV%voJz=AXzeMl^QI_$>IpN2SxPY>3#5<f&#*G{9Aa@xARE-B5a+7SWXV11BA9N*T0{o;y5g>Ds9K9kbRd>@?G03pQsS$}we9(;!F@#TuSr}r}Ffgkm@WTm7EY#vBPM~th17pV=A{}v}G=o(@d6q+o>3m8XL@H|nE{kFosp?;Ybwg7V_k@aqdc`Y}Xf!_Vuyr>Clc(Cl>9x(M|E@r~3~+=P)=<k>Vg$zPh)6<aIovuVDAizaR^?oi5G?xg$h^|KKuZ#^vbF`#fJ7_lFS2r;YM<Dyz7$+>G{LN(A6Q?TRvZ_4pQj?g@6k>fj8*feqgY62k3~x_(x5L?N^UB6r3+zNowVC`g#+zxKwfe1uhU?hI<WUF*t`j%Q?pry{Vwl*Yr<SppXaD1ArVbm>5y!0EZ42V^73YMHeAt~dECrkU_$TG*rR5p+_vCC&kO@~%4>kRy#dIOi%}9p*WC_Me|GhA7y)aaT$FlxZN?VP)0QS8vaISR(1{kHS}_YTTr|hXoj|fb-(KYjIak`-s=Zx%D{EAjPP}&-C;w~lJyuQG-_!+$3d8xKQGp_qus6leG(C@?EqtH<kgd8B^_o2=C~3>PpMdf?0Y_4Ef2tz4cOsY>qgC)Z`@qBZg0}f*yv$$DFWz%l@x`T|`R;%?TQR`c;^8XefjBhLl)TJYasmWaKIaBXyhO_$7VxsI1u~H&DHpHUT>0;*ORHC_H}E~oWSE-z%NEO5LXT=c28q;wT_iEtW8WYbRf`?s1_pC|7izO=ud@d@4(VF40owxQ#FCbqavl9SEg}BF;1SKZ+|uxcXnn~z&97_?x!@7N{M=KpSGcIf#DNn60s+fi*6NrgWMqe87I3a!7yI-eW@iumI_K4*F>r-ng?^9D^v5GFdBXC;3wBj)1~GLMI3w|GpKpuJ|Da$2FIP>TkM@iq;u685lk=CR^~>b!V9lQV-kJ`+#zP&lV{y~W&ruO3vDoR=1#|`cV3o9z;pffSr2vRck4g6I>f<s?S#jI}%Yif+{GP9qPr>H*@I+clc%<PlN%y$}D^pcyZt@88X?`GWf3|VMJW&G{V(gtJ;<Lj${v#8_i2?0#1%(_89^!>-Q8&!t4YQ{PtF~((O^OU(gQukMFQ+E<Wm*cO#~$5BTF|z|Rd0N+V>OKU)|0k@3>~HoHCtd?SfgGEnyiQJye1@W5^I5>md~jjh(d9((PJ$eAW2Vkd&R{&5CwkBBDtri{7ENp-CGt}9&mkgB8%;MAX4wK9IZH|uQXjHY^oD${#u<;T+ceue=d<<w+{|$s2X-jeO?5Av(8uo`B0R4STDGbAbd-&Ac_#X3sKaN6T(_rwqy^Ym{K$)iq?C`L=p7sJBs)9NbbQ_>f4OrM3Dcr??^y^(i2ZX1f=NL!E6jqT{(753V$uEn#eFl^51+7W7K!Rue)E2XH~P@z8LQX!5BT=_aK<zf2oI%#vblI2Ef2zomOa!k#>36gEy6B0t)lE#pmecueC$Q$E`y~+13b&{6{b<YS*LF>X6Y9Kh(oyIAqLzLq-RvD@Mp9#A3Xb`6FCd1wiacyIv~hY7KTxLh7!c3~@1<t5a-{^Ba>$bJ2aWWYko|gG9={-}eWvQuj!-7$fkvFUEUpq0c9lK<{AIh#ojbHE|)Krv?IH&Jf`=$Q?h=8l!{?HW<3bs6}v@;}gA60y9c=1cLq-#?73P_)%@;<iA40X>}Y|S4-Q?^R$G4L?srq+BP#=x!{m!9-~0AIf?xbWc!q=s<j_eQ3IJRNPESUEfOAGm%iwrnYNSbWnso(sPv4Eo<zBB%(yGMt%7ay3n;p@O(CzMnT08GlV+(jpt4$aXNu`1f5BiLSr_jg0~W?yJLOg9$Il`-rP7uK0hSUTViI6@8GAKx2Jf7Ii~QB8hr2@(5H0SWtP<lGKq2Ivk_|rsmoPF484k3nG+~RJpRI3xc<8?d8$N5XYul?amq%eHbFoH3#nM<fVMH~o%{g;8O==y~X$$1ijgQ*cvN4t1^zzmdnJF8iNk&U4YuBzP97+0jqjh-Tbm}1x7&Q>*%f+S)+(4f8pR8rbsJQY;Bwt1|pg<=2aJ$wklW#whFR2n>O8zaBbId!#3kIVWPaH5=;ES1X%yEK2aIK1+2f-%;+3eCTWz#83mSthnIsm%4>D17CEP0@<1p8Vb^*<*{E{_0lV)YoaZ+{=Kddp-7b{UObiJ#F(oYnEe8<0;Kg2<Y<*zj8-dnjn5m?q)HC2UiIx!#7;7*!-}@Z0mmkMCTZA^INFVzm_HF!Z1kd)f;F1_QFe4L_|C=h0=A=v#;LV0JPIj-DtfDY_(SJE;;x`Ig|>9pqd9(n=*9VA}yO`m)6+p9JpM^=2r-cu(3kZSiN?I$DAyT%~PA?<&Q2z(Iz8VJJpQMFrI`3NrmKolzp55X3wCzhuAj{rpe%DH6nh9`w$oBG@TJ5n5sZoS^s^1^eruZ~6D{-Di3QhM=D<cJ%H69pG2?xxYmVHGcs3`&ZV&o&71;BNU?DRvIWUo-LAHAflmvkK_1-gipLPer+{?U!Tm`9s%i0*e8M6Zstw6kT*{{_lV-SKQ0%ONfU)CQKWz90(?yo5KPB>BSmSPNfq0~v@E))G4z(`8_^+J-mJZ{s@<uM&tSK@S<UvleoTI9>m+5OVWsW88i+*buhoe%nAyM-GrhaCGQ}sHWTS6(2Qez)-W}t8rcIa&8@}}(j!}gsCZ0lhFIPuR+`hf{r#<H&x<C`djLfWXX!9A?5iluMkZtWv?I6is&^YtxZFJOM|B5N-aP4GCQR1h4Mo~K5OBfrTS-?UUDK5W%|JDaT3V`OW*)psioZou-x-86z0FAQ&#FtlRU+@@B?T(W8Je<VQWGUIU*$l%cbMv(~UK1$D9P5ruxBrXeD->cwtjOvYC9yHLw%_JkyJ<Wrm`-MXsdE#xc!ML^TqB`_79V&Hn%)0ll)`REDfs+5Z<2nMk<eJQVZ8J_D_@m&y&QD+*;2p@x^dyrC#XkX&z_oQ)LD~->5NzkbP#Y2)lvGgW*mF!Bn~a=!*N2{6_=jW>NhtH3U&%(w@`>XGGV;^Q|E>Qm$AzfrGTg2GtKQ1nql;{S_gUWP3(EA>Avrs^K`w7A&Q!&m&yo7vruzljXZlPc!KJ}90ZM;7(Y;$w!;;bWo<jHxCeT16jaOc?h4nTEv|(|aZf`0NtYdzZq}yw7>$&L+Wqf*Sm%4>BeOo6(enxFRz=SYD%W|6Xo(b8dfDDS?!inMPo|gprHy(u2hrh6IIAJ8(~VKG#poDPujbHQbF43LSOX_o`?*d=d4XabeE6bDY@AGDMgqPe?@X8rX0W#l6i*x@LT1cr?M7H4sTBVI1=<s!Sm^?BbZ?(*?eL803xp@8zPLNBA%-l*9nv-QgfdRM0JSiqR7?#*FEPvBIK~RdK4hWP8+qNhlCR99B}MNpu=oi%^^cB+2@%+JuDVU`!<~o!d@Uiu*_i3t+0Yc*gRKY#*KxNgR5d=j>NkWA`pT_EW(;Iy+KRCdh-}y_%Zn3q32)+$V`xp=x{;j%Dt-qP;#nGGustlobjhxMh@8Aym?n=^;;7Y}K(vwiTHX<4KVT9;@1x7|9vCH&4sh{J0rZdb{o(WQ-C?!(M%M(bO@meAz!fHFg*vX}irwXR#ZC~Pu~#_+h*zS{?f%{q3u^H@{(L&F$fm_d?|RUffr_mOS5F%W$W|qV>Pi1?H&`N0!xJZGT3_BGw(r=;^OXT$Hmc_G5a0zO23%i>wi;H4oh0%6FJvI9P!VuVr@|$!+Cj!9k7)&mkOBu>IQRoF3b`Q=&N2T2OL93e{hLZ+BQ$S#RxSiJ8u?B01gLtrD>z=a?g2ol+zvvZyo^I*gj;=(Et_oPBefiw_Mj_*l(#mJ1n8B4MttD_@xIovZ4&HWsg<$vMZe8bFM~-oT$64?*Ca}y^wdrTfeP_$c@luuWe_}V!X3uSGp7xQg*Z`0Vet^9l^pfckzc#xk?=ARn*}?PLHa|6UiaFv-VD?tBw<QK)JKEjNsI;XcJFmCn+Z$vA{S-Ook^CRZ6n}o!10?xyUs4MXpA0n#|pqzA0&3Ed{VE8<0;O~xK~E2v=<f$S)9A)j1p0_98c9`lLj6J^@z?GnFIL4wzt@IE0P>M<dtxvkREG?82cff46_r7n~k+w4WIP`vKO@?v`WA<5nSg*0Rs}ogAc{vehgoC=Q7_k@IZT*U<)u-3~_fzj4|nj?&zKPgn<iN7sNSEtI$v`ZlSOCqlnDVOfB=SSE7r@iA89VJ~H2gdO&~g-l^s0T?;Q!YuIEe`KRUNMv65EA8yfwW&smt(4dHCIMB)P<_3vrArUy*wgYE+#GmPjy*4H?@N$gs6p11p3e7siH3hX7a%F`|bsOc7+UbyGOg%=99!v1!ek&zp44l`#<LfTa9Lm3A_W(rnZr!mZ+})m@&UuR7nu}_UKnehVBRC5D6E3*LzKGOW>^UA=@v8U&mH<BO4!5!!Wm9I|C+a{oIwEojHq*{<&U^F)Mba{VbBLLK8`G_js3Vt@b~ZO(WEPH$*U#)xc41f;AOJt6P`tFwgRp3=-4Ut%QNXfVly^%TAyOAwv=ecKMS1>-g--^EjUGcdMxEFkT)JY=(7YPrhPgt%3sm3Ze2bt5h;0wBY~>I`a+Y<s`yTT4hDSK+*5I)Zq3c?gDYe)r%ne|v*spN3-9_8b!15%P??;WDN){gD+C3n$mbHtm>#$K2@l>nTS@HZe@eOqcx~<NmQ!)qc-_Tv!f#zw#O+WN)%V6E^wu+vG)fr3M{*|Z^!59<CVaF(oYn!kbbSyuQqcLix25HDu*8}WC&FP0qH7L{3$+2|(x(EZuBObyleDC<7Ie!?47Hd4-%_8_d{!f@D?l+0Ukl48Pc#;|R;{d#>ow&7CL(qVmSXH#m9I+9EljOu|#oL-vbPN#qDGYm$yv&2}s)T2d($ea(y&%Nj0#-wn13>yx?K{(kcIJ5)WhQN-B0$lV1SoJ_%FO_mszBBcuUnKQ9Al7?7ZGbpq(P5_Lr=BN=P%SB1ENWf9%V_UQUXq5Vl54pt9fbitjukB{<YqZB*db@q?+L{41}0*($AmBfHRj;s>?nKpNlA&gTlL|Y;<6Lzm-|xJPdy#P;;WE`wHp>5?^Yqd|=K_lqhd0k~&w6<s0SIQiDNgm{Bx2ay51iI1RqvW0-vkd*80Fog?wZ46o#{sSQqP|Gz%G=is4-typlP;Y?QXJThz}=zY+v!;TCVqU$h)@3~pSBxt|W;fe!on*U5~cKZ|3Qt^zE76qh*&@4q!DIq17NkBSX8{<SNj1;zKDsoa@u3(uaEm^k1T@2h01tWU~^pphV5G81(?@$}}xXIdM$$9Y^Wp;bpUa>J|n8C>w$4ne6hi+`0yu(y#)@RUDTW}ffI&8gp4PHtN4YjL}QDYU^3zIVQJfrtkU}^^djBhJHAL=B+bztLKlO=_9IFxOuakumZpDPdj{lIq--!~k2g}m_5!C%W5V0lV!^HLauMu!fCsrg#nANzc^`qngy9c^S1yWbs*YEVw7?7+&wf`(d%&#7~j6fhPQ1PhPxn|FUjU}5E*xrT&J$!|`n$Y5RrjFC4lM#Bp9b>K&L3<50F+>4bJV(<>*;Dw5GUc3cE;c5<m%X)&w_~3ceyXs2WYwC@dLh~Mi3F)O;3{L^Ot76?YPr(|wJT4=GXa-hAjN&uturdW(giC^)U-@ILLu71j<~eQo@-4U0(&4FOZY;~Jn`rnCdt_%G+>uGUY7d~wT1cp^YpTmfH`X+R*&^`{C#RVx^L)0JpcAi$I=5R|7DP;=_aZy@`vJs?l~UJ(9p=@e+^L@7#yPHQ-I!!~HS;`T*#kr2HZjLVv<|U6Q^2AU@$gf|y7`E93(e)WkrA)`Qcukbt}m2rR<PgoYTZ2QA@=V78KDNHU7b^pIFQa7Pdw(1eW3`kgnjM)8FPockp&Vk&#Jm~XSf!74C!96F>6^_Q-;L3JU%uva8mzAXD_7`mXw2T?4)8>iIMZ7W_4E+=+4mCoyl8)Xm4OBy&yJ3XqXgTJd}qcb;BFoH2d3kWFjZ3aE>OZI&cVUa{eeJG{(Ot0W744*N}~;voBluAa?(uO1G+(PAEvZ2gPm~+0d3Zu$6YT^STpJlySwI8$dc894`O@h#4BN>nu1|@&W<wIO)}LG&Px0N}3gBP{olL0falhqTi=xyVYD*?|uHas!k&&!K|o6NdR$Z2sy3EG7O68u>$N;zFXP(+r4T(=3UKo@9qa1e>7vi<8r#T%t+&R{$2NkC_-rof+)PwW;N|+A?=eTt}$C-B?p8J+^x|2pUE{fyBY>X)ASz99C1Ej1M1-NK2@3hEYd;-kzsIk)sdXQPknVxRkbEc+4FZCIW^N~26<J{0)L^^05t&+DA3s<99hw|7$kb-am5!E!wz`wG-MBY8S?N|d@NA)q=b<^HKeO}YisTjn?=mxp8=;_!WfYFizYv*C9bzV5b2g)Jdoa#Z*lwn=!lC#LM~ma!st~(xB5&m9U>b*h~Tq=Fu4vOLs0^{8g~5xy+r_T?m92Nnr@YdrnQA0>$3QIk#K5~8>~eB{m2?>blQ3%EGSl``E$PqaApO$0BL*yWD>(4I7&tJ#!X-}q|$6|43lJMvGk!S6;Q6Q`bhjBs=#7+>#OM7lUh_?Rzf2Ttu}UM?QM|KoD-p@kk3t1BL82D2NX^B7G`^;fdE!TZQHFNW|_Y;?1Xhc{#!D$P0sGL2Fwni+Ly!=6Zg0Hz{4!kQ%WD{#hLOJm!OrBfqD#|?s$4~VOr@Rv|YdELx|8VL}T7$nc^UfG_TlwK^M*NV(<LK3t5^;9T1Lt8L|A~G=vr~FL4~=LWvJmK5QA+uI{VvNESR~8w5W{32sb=fz)tINKLGv(+<gLDy{;n{2J{J@ae7!CeBS1mb7vuM312<_MZ24mm!SL8RCh?jKP|M7Jn8r$IIe2XxIKhH+N@lW57Pe<QjF8(UeBqE`;ML5hY5D;n4tqqr1@exbyt)@?sqv;H9W>x9bNyxWiI|wS2I(?I{w8QC0(2rTxN$?G~cl;3rvnYKc})ksa|UpGICL{CGm4KBxL`g?u8}1~11JvrTqwj+rH=3&yB^iakB46<e5ai-Ew2gop{6>+GhzJfk74m4xc+7m7`q$Mw9OaT`bKD{O$6U4do9&m26Qw-)X*wbB-|!$Go*gHEexY93yOpwJysy={RjCL;$aYCKHU%efHK6yLx=e+a(YFt=mhGcqL0)=y0?p~g@=fSd$;X(qe$j42CM$IZI^U0T1#*k)F0OyBI4YpFVwRk<xHdRy@==F!kj%<Y%H`o>!Lk!TZy?D#(ye8(AiiWc-hbJe-sDdEI5i)$oV3zNMnoX|h#jH%kndlHzIiv;HkLY4{To)p;e;T=D%3D#Qr++jY0$K<GC8<5|;R0T{h)2euhof`Qbs+Sjd8eN<$8AlwI0G6A{wha&-%;8UFOKR<uRYk!$DfON35nAcJYL{rMLgvx;YA!`cUp2%kpF&iYbu;}UFr{iDTJlu&kx4J$Hp?=d9gym%WKw|6hkKmY94A1GLJ>5m5p2o%aBbL%N`kTUD`b&v%3$@^hTk^;a4O)xH2^x3sIyVJ6UAc3l=ZW|vakuYODa_|Cf~lj2@_-6ke|?H(U^gJdc3~k<L(4_)oTsOZJ-yZe@r@iXyL^UJ~7O7BFm;iRRD*Eo}gM;yTAL%$u3xnd(gx}5dGpJE-)l}uR2kwkFafj5r{4dtFYSW(7!>3pbDn!BAh3V(e;s#MIZY0jzM7%NdPFY@a(GV`6I;OdeDz$$;S~}iHi*8jq4odI43w>ByX{+EUv;NPLgoXRn;+bs&$E-Ss?z|;$du3Um}OLqxYtpF%IT0C}sBNWeg~?HiJF@43oAR-REB!zu@|H&yG6c#>3YTzxS{mgK)_U3Au$Vm@D@rM3zDeHlUsML*N^Eaxw48bN0ORo~qId{L?>rXtxUmryZv~S9Nd6(+ZRERZp2p+mhv;cW2URs~^X`*4Pqk>abj*sv_b5`@+Xjzo6@p8>#&<nQQj-e7gk3z}DB;oF2>gEz02)H{BFM){dEh%ylF%07h0b6QCz;*4lgl!VB5mJ7to9@ca)~E&wb5EdT>SnE(M$B#OGMR@HTvm$q%EDwV51F})8JAyvh*@@MjTrIL+nO@ofG{`5%$1w=bl(`P+lQreWrPrAR^dAFg$Gq!4s$wYd@F(xF^cr0MS3iFr-%?wQ=MSYcwHL*yEZXeVklq;HS-mtvRrYQY9V6}YZit9eUHS%?e`3o~(LA&8lXv1(csieQVcYDOMml<zrPn^gbOqy2pfO9h(cq(NED-;Bu-E(Di_d2GK8iFXOBJI#7rRCB%1Yw96MR8U#A|ir%VxUBiQyc;Xgb+mt5)vXXf*~a$fryAmt>z=!a@t?gu#uwl4J*XAsdZ5n&Zy=Y3H>O<P=<g7IwOHKyG0lMUb}YzNziUZwr+No2{u>l4O;@hD$^CcK{j&Q2GI%CEMr@@Xr6W%{ne-XO;wciMQt!U(k7Z<14)(P${kXv;qznAV22k-?3hG8vnxXW#-PD2H(o(gCzwWB$sP$f=fWl1Ruic2o})WuO=+d6PoS?ubiB4C#$`<5p#6g%q{|1OM<j`a0iLvwwDe48yT@f*%j0($l5LW3<VG`hqT)%^_^_Es^u0T{<9c-tL%#jggCFDuOXg(Qxb8KhE_idczAOa>Z?lp4$KgY{qBZ|KNnIlwyq7jUSDhW51LEf|dr=t8Cvs>7<AX{iN?ffdU1&VhzluvmQL<v9VN`1Fj>KF4Ab#&+HQn_MGIsT}XPN~;tP-c2q8PyO*ZlEHKY}fH*~#@#wf=&UtvGl(UsrcjB{z%LNs_Kzq3Sc{!IT17*H%&$-wrRV41j2SM!LQ~4KV6coPi8QFz(1^zpM4$n`KCv829NjO$>MRBrKvCq{Q-lS-DrYAU$xg(g|4{)BN@W@IvSJ*p5^qDRbvy?zt@%bdCCxBvnE-(x(0>^_cW1;dC&#jSJQ=$o#7hkd2rf2~RK==!8zP=t3Hwt}Hs0<M?Q!!PWx#3(p5ybx{%`Qf!0TEi4@`Npy5n+Z0(@pY$lk|Cf=lCZ4^+daz(wx{HM=2#!1;$R0`{lsELHOUWXx3e{lLCK1SH&VoqXxuhrJLjklYsJNBLaL^mxw~R!ujimbP40c`U4s80G{wjB5RD&MAK@|5zH4;QR$3@tH6NAvmpo2Nd*@;)fiC_AcxF<q1V9DMHNl;KSPM}C5@R(IY%9#f<zt0@O=zJ@(LS5KGxX_oqFj4$9B{7JOYyqs3WeQV(?)JNv0aF`3frsC(fZ;T3FCrhL7p?x_SUI|5gHK;WaJs$V+Xylz9a}cxE{Z8&c^xk!kz&TwM7^25QRqRc`G0-G#F1~wQ<#%S5|G)njR3Z1JFcs$q){E=wU=_TG$|rNE2l9|cE&A{;UuO@mf`53)ECs?H)>ZnA`e%7IDx1lJht((BL~yAQ93}xtwgv}LP|t2<`%9E>uN`;u>dG}JM71AXQN9(BPHbKe)j*(UCq12BeE!T;xO&(m)BqbURX`zPn>6Ivv*jcZD@x7!zt_&nc!Oe$xsXaLF<P7#NJ4js~$+8R(dfZROE}^Z*Dm{8b;rhpvqY0Z5wLEAVu5f5W1G^I*~K+LGb1sgoIZ4bdHwJ<oWKUR)_<6iii~X#U?YykZ0)qM8*}=*-Rl<Kw8ujic+8EDav3Cm=s1F`4U>wZxzl5@hjx{8QN$C#`yMSU|iCXU@^5-Mwt~5XAd2)XjCFG+1nu=n{wU4&FC(-HW$wf-iWHJ(#-?A?2DoKTcM1Kxi_3i!c!?Zo5@d9OgpsU2YzNW-&D>mW8Lt9qCCH}RLG%D{mvyq=U<}NROz^LgWL3r9(5uf4dZDJFjHVG=ds~4rw9e8qUOp2%H$RU+JdjHSEQ=00Q=n@LV)o!Fzi_N5At(#&*>fR7#X7167a?h@nXK<#_omrKCQ>Y!1BR>g<DGY*pzqz&j2(qgR|ubG_-#xiE5wdNY2;>c$&_2_GnlkM3($YzF%p40gtja0!_03Ha><OP)(9HPzj(j|9_W2MyDZKmt47NX9-$YV#O?5YkmN90C521=`0XHvlLcUzhJ(B0Yd|2#5Ag_T$TA<(Tux_DhZpIIR#aUTj3Tg%s#KU*gD1k!isLX{=_mdTvRcw!ekozy*_fKSkW60F=nX46%Gr&u{wA>V{=qH-8*weBiCjJi*B9YuZU!7S_E-K<!woErM{k92hH`yL<}3N20ilKIz-P@j6Gs}96LlqFPFW+xwF^M?638Ua^0<?IA|FQeU41eOi(D>6nnnmLm8}gIQ;NSPd;^77Bn|9)Em|?l6-CT2F;=!9fK~sB1^~aOtd1;bT~5nE4(S;kf$vxz1vjUR8n}ivclx){gyx8D#AKlsC5y=%&FbSJjLnu&6s$)qg~G~<Ef*bpJ~tKvp8PMx_-M?MoDDIUd7s5BpD?ed9S}2D>6&6^}J42<mrfT>R#c=SbthM<qWA3#$(+u{YO-WI1THK67fYce@3p>nHBRQL=`_rt4_+cX~hv7C`e#%C<F{p;Nj6?A;N=&g#ZFT285A-fIN7x;BG}83=9Mq7I1)qg#rc;7&uVKwCEg85X4N?(P{o;6>$t0jG@7!$8uTxl2BhYigt0|SCz21>4hjlfqEJGRL@a0cr~5K6ehikT_!EUsnKMLJ}gLs82!XWNncg08bW%LpJg@eSSeLnWaw_>F*^f@pQv;;PE!Ga1OQXQ01OJB3ZtQ*WHM+CGN%XB;D?kBmxPXk6~Y5izzhfq0YN|jL;zrTh~y9yfDn=sIXnbtm)HN<zi#{It!T`nkX8Xl3V7S5laM?3YC)>I@WqhnxJghC@ZU{j_3h}lN8EkF!nB_&T`p1RV*SGMv`5LU5``M3;^w{6Q9bTO=0*@Dv(YPRda<z+6QgZ%g<zK-a=$k_M52>;PY<SiL%M%}bAUa%uP9d@nC=T3R^rHJEAvf7M?h>8C?)48!Y7<!J{@^uw4WitaN@R?+gg>7wGzRK)cm1uo%6IQLs;X{J|BKCz?p8vqT1w7t6!G$<4zpN>2a3B4GF8<EGVoPvD>0qcBuUWxTPf0>hY)E2b7>Sd#4!@LALy!RL*y-95;9`!nF|VM_=<a3(e0Z-i~qU-Ogl5dYk@I#NmjV&ewDt<HDA)8QasQ$Pg8wpt<n_r)8d~Y~FvBH@g%gP~q0FC3UA{i<An^nbnWE!e?l=%fGHP@90?+SZuFgGIUQJnxEquW(|GGCdGX*9P@Zy#cUYS9ER~V!e<t=HHQyyVP2cYM&ZLb-L|CVV|EoHKs*Bqr83Jl_-_ymdX@~JbRzP*Ge$u!X9K$Mc@GRLv9p)UAJEgUvqbAv4y&ppO?<D?duwWU>{rUg0i_&)OS?Q139o(}R-5qUTUs&vAODS&cKJG{9}P|*;S5l+AAJ~wDFxF_JF_T{&cn2Rj{}0`wmjQwkx9lPv7$4f=-OVcL>jhC2|={A+?KOvO5V>IedCVQo!!rH(3l7#_LOkVajOV*SJ0p=6o0koPkp?DsPZ&9O%Azj9&lQ-ow1!N|GxHb=~z$DLZ6o^c8uGt0b4kVPMRL8w70K^8|i4}hrE!DHY0a~+<xqC|MQ52*!+$Q3m!SlWYTJpf1a2iFe_Eb4;VoL0pfSD+`n&uq%jlphXA_zj0e`NnVzr-b11*f!NHTgR@BTMb5mTYIbeoS2v-$bei(S3(TnCsDHG!y&LXWIXGzbUDoWPIl&8@(Mu>?G#(^EwXqL95b4bM{kgO60;_Y-<LhQgd?TLK!D!Rw{(^(j3Hf<Vw{D3KTo4ZwD9WkpWN4IdRmZqd#4*qNzI&SH=^WsL=*S+L0w$2OuzJ+|-!Z3P0lE$#>^IDZVfTc~QriL%+Bx(=^A=9xx(zZf<Fa&oSRd8n?54YS4_Nuuk$=iypQs+ih#5ow+M5maW8Jq|31!p0+Wz2{&5fr&{54#9A<E!#2sUK5kl5R#GOfLE%`u86m08n}rGSes*epR4wuIl(o`~_mhILt#<ErPHxoFX|KMVvh4r(rt*1M{fVXPT>B;xf1Z=JYrnnL&6(3FzAXF;wtfNzKV1yF2@!(lTPOG7!TCfv{!d%TW)p%8=qyV4c{Jjpj|PT6hgNg(AqsSy*t&Gota3_x|tUD1v2F-ynYh<V{jgTqMhqU8};%A4e9zSQr|1b2^bysAXvCf-n8u8qm}ynXG-1{;Jw$-L|R5aJa$!&`R$dJTZBs>*3OW8WjStml_hr3VvmQzEH%ylJ_-j)x-J(FCb+0ixb9y?y#-(iKeKLHFn(c;hv{{McH@@5Htc5TBr$rvdTBugaqqIHwJGAjDE8)ibxo7M<NbNNu(jtf5;^)!JXqdIP7<PXe{z|F6ovWpwA-03x6OGfpj5;aZQ+lCG107;mw7)f7!ChfAT|iW<<~vam)~5L{2ZIUwhc`O6`L+RLA1==d=E!uA=@5u$TU8%P&jw{Jy$4Q30YOE+f}yDtcENci*0^JbRklq8i-^hi4S-3G&zOFAGAC>Nc7o0;4;k6(@1@mv{RmUCc#)ZWMVL5mG}!^(>@B{xX$Nd?bqTEJ|RFMKo>{^m3!&yet1=UU{0?BKsqh5F_rwJR%z9caFRs^*9lEa?}3)RR}_$nd(QJb8ODerF#R79>YMU(ATu09Xk|kT?qs3@ncnNP7^PtzX7=S6>`pp9%BhTltN%cE=kBH`2YyzmSZrD+Gj?NXkHq~xxvTUmtsB7_o%Wlg=vWS&SG*|>}%v8vDM2&{{>XoOXf11vPn2BJN;FOm;oO~sTE*%RKog;)5j{Jy<5+2)>pI;<GE@SQek<7<FBMVueDcSg@`J}3B}R6Y1P^rEC9$9;<>&dtlLzI_l%Ct(>{Q9iz5!{REpr~q}zB)?=Kw>S*jhX&t`%2Pl8Me^3*s*TIRSlfqSPX3G?gepFEF0zzeyn6T0b7$*Ca_nhs^j?a+mvVeZP_)l#RQ%{o5b<naQ&Y7v9+1%TwrgICrsUnPOck8>6$_BM9H(^qnc>G#h2HssAEqS2m@abMo@(jKAInsJIS!6sp%w_cgCC|+I_g}?~Kob%{h4=_MtJ#54E+{&hU=_<0@^EnqSLVS(rTrlnkI5^e3TAu{nFR6~%fXwvzlW3BQTk}d@0y4W~P1e0&uNkVTm(aw{0+9w|S5AXP@@YSjC)whwVXGmu9S{fS{$sZBHW$7&1SM5l8DP`&0J?jzkue{AIx~~>c}wh}dq>=s-AW$52J@>N<*Hy@KC$l_ciNlvuFg-%iRh}o8EC-}loxhJWl<=qCuAdqWSLsDi#Y7eK`Kkh1Tn7OC)T!d$qwZBuldc4OEMOd%)=GK-F!wZ5XMrJcw412hylmF#@cFXU3%S+9gD-2nXZHdL#N`XW^+yXlwScWh1l@y<0U^|2U9<&+P+bDXbUOty@Wok4)e_b>^Be;o$A;D?f=6ztM<O_>c_k*s$Uo}2Mo`lrR|E|%4b?yFLicPg9<fY1aGix)Gjl2z`C-Xu*!S8Inr>LRKzQ2xHZ@%1=nn59DKVMrwM@9-!=gyN_dPzX$SWJK|ZL^f164`X%o1B#53(&w#A2%<LO(b$?=HGYyp8=j2FQsVUpqT>U%aGc%a;9s@on5wb3hsO@GMmR7i>8H$TmqFygWLLO;ubVj+4!Kvbu@N!n6B3Tdhcq2Qc^mjtd-+bJs}Tq{|A%P&%i)3JJekkn?C6t8+iq;t59@koC;Od<-ksbwHF(h1&ao?fH1!TXDCp6)gChwAa&!VLhN<OQ^~_C(R<P}*B<?*^fcA~c7qNA94o6#+;*6&*T(*OfLe7XCdh<x!lp$e<=Gdu2bb<ewa@JHDtR;se?a8m##iGiS2h4D^--gy?ougT!K3Pxc7>$r{SXi&Z(Uw1Wwc<s)F08jAL=r1a?oHXThPA%k4p{pOxW8!IGqmlJgp;WGwa@{eIVbU>}W{zJ!Y15QSG4}i5aYmS!@fyJlHbVY|I_2=Cw>lS`GQdU}*U%?@UgH)j2Z5vwVG;Fu{<JoMe^1*2Cc}Mvw{#NHwxwB6$<|1r0J^hi;-~Ynglx7Y}x!xE4vicK9F>Gn&;sjQ9pqLA9>;OmGt5C+<>vy4;F-8g0(MaNDl9%WWu6P{z5c*A4NW502N>Y%_73xTSTfeO@<02H!()r9Bkprw@qK;dFf0O^V2sGmovz=hF5GP9=_q<GI54<)n+Zr_DUVulfBH6Ji0Mq93HIMcFMa6I%#A7oOrL=v1VJGNYFye(L(nrNib|iYZE~J~`wmAafU6MZPn7X`K0nR_nnHR~$DFK%~v4S6ttwuak&d&TG58W?#U*&gQ0~=FRi=ty5e>fy<%Bh9F{ASouhZZ_rMg6Za*8}W{<)+^$meLGTc$QtJRVR)8vuXX|L&zrwcG0fc3tPbZ_M=O@Bj2V?!EpvB(y)_tVotk<-BxU(s0IZmREpwVa2_u+z=iUPn$7BS5vIXx&0jiwbAe@a(Z6$f3A}hF;w_HOs6^Iwg~_2l>wLlG?XuokTu1U7zjF>TQS6}n8{Ljz%JaSl?f6g07p@5aup70&ujLQ>%7FGkCAwi+4?dyzz~Pmlqu042N9B$zuNw=c&U8*ByXLurlG?YcInL+DlIE2}gy2N03py-|uYu|*MI<yfa&+L(u0!IG79=<V>*`PoX?X)@z;jkb_fi;5_r1Z+rA46+#2a4SQT{BJV0D>`Yjz5>B4{g`nb&%pTHIuq+;+Ght9@$8mjc34cdhW9y<ikk(k<~U6APj35Q3C;qZ<A<*hGBlex@uqyP7%&&H|faG#D7E(>ywaI`()kt*2cTzDN)3?Ik0)s6CeK28a8Itc~qQ(=S<B8wdG&IvyyMR2-T*XHb$;pz@vO(Y+<1ih@WcNm2<C`7P|}$3#45Mu0dUiXmVBAi`yGCrHL6b1fB4HzSPIs`Nc4vTZpHx(+6Vv=IA$NXejcmaqpyo-gBJS4dvT;lZk<T=Jh=*@1^HA`%7h!BO1p9m!>31j4b?89#?W$Zc2i>M_v!5>lIN+Y;IbC8b-iO~RG=a>0k(j`I(u_AZ|9R1a~Qj`gd@kBqm7Z?mEd3A$t3gX7Zij16+f0=D2B(_%W-*432T`7I6VWF|`8g`VIM*XNGr!V0p*x>;uinaHD{nCKsKxlTXP>qp23^01M@r7sy^7y&x}|4U6InVv8{??N%_$closNhH_J*xK8|!1tYX9L@FBe&S4VZ4t?N|MEnw;mjum&S%~ZnJLQs3!k?wNFcy+*zGK>zXKAK#K;d&yY3om;m41$alO2e;%g!?E`U-op}bOdg{v#0TJOy;X79m*6pjZo>@azgH<ZTHrKn1SC*ae>Fa^eJxWI)<-(4EbsuJh=tFW%TrmJC-yEqR^-GC(AK-LcOxxf~}h45W^#vv;T%8Y1dX!ok~M9U<Oi-yHW^@g5Al(6hc-ps>^wIeuRT*mk(eco~wW{h8UFO`S_>K+yo23qYFa=c&94(H$_jmZDCk`m0J^;fnDZpH!HZIbl5z5*#mQ{%Wn1?TVF7ITXn#<VeM+=qU{OcqZQS1KJq;<lzCj=%!kcy^Z-Ot!@eRF)K71JR0N!9n-gdxT_w$)L6u8xFqiJ{M%bDabw-Ibf*{wy#on>&P?XQ>WkK%2iBrWQ!0A@w0u9yT+1SLeW33APY2;*J)ue;G%upWrDeS#0H$N(fZTq9jQErlcM2VCD@NEdCQas($#UTDRxt(+bOqJLPD}m7th*?@aD-RZ;)Ti8V@<^Rql4DT!yF+M8kjAo>3G7rnLs?<8WHv!IPcjNzKOviZQ(zMGzRiDJ;?#vwoB==TRkRn%JQ(WN26}y0o!efEC!FAp(xYYzH{M<3((}1dF&>F$8TRavfn|oRhRdVx`D7(Aam?74}y0id{ZxwAt1>OGYNND3st=6-(=E7?W6{1`<}_&cU$OSMxik4|E=*ey7`YNH4!Hc;VgW5QHpmjEjcyCpr)l;YL4YCQ+8}9lehQ96j5=Bl}hZ1a)$0m1Pjv=`>=UGqK61q_I~?axva3(}4KjS;DiM=axJmly|AA=OZ!^ylwaeQx4e`QtiH^9koiZ>=AuZZ8C45wb!g%R5Sx2fsJL&dyx)<ib!OT5RC{p>7nI;fsBsuL0gef20?g!Pe2zuwPomp@kOU*Zwi>>O5y}Okta1%$MaF{ZgK$ryPckgP%bw@FQj*Dzb9~e`~)A0-x8I4>9&p71xEC38Gc~N1KD4yIKR<`&n&!taSCwP2w`F&m4V;-q6FJ)IuRNq+B~M}IrK#s2sK|u@ld-lHJxWrs)l&{pO0FuJ;%J;o$of#1Dzm81Eb)C9VyCLhjQWDIp+TKyl=Vab8&FyDQI?u`1n&mX^TuBuxvyQB;dcUKOsIAxpG<H+(B-p$6z3_K8rOJ7gzE+JWP^_)P91&z1#8S>#iZbq5N3!vv1JVdb-s0tyi<jt?n~=1mMVSAR^ZS><K%i@dZF1VNZ`58&6}gdZenI&W7e4nBE5<J_oeSlc`#c%5eAJE^X@!44BIm7Dl%d=X{uh>AP0R4@9VUoZOMiTudl+5g7D-_^s<PVnlUlTWs#+i{FJM6setkt&x@kp_Q>ocfMn=bpaKdi7NeO!>vtW8PXb#ta~}IRBE|1iL5(Z7soRQR5=$MaNxl2WO?&t@E67Dp?zR#EUne~UzxP8UmC2e1L_{=mGSagPyR~w7M|eDDciRuJ`ZmfLdrqz3jMkU0EkGRz7Q1aWl_d%fCVPmQc}y)bVp9*Mapii!xMQTNg_g!tt}S*djm!Gl?T%Op+P#@c$T)AxT8oV&#V>fvnp8Y;Z00JRdH7?NwX-DR!B=P{3e-ESz%Tnt$(!yC3egDgyAumg!u(Q^_-PcjWnl(Hi!9!4*uFwgID1&lw<p8zOAE|jxK~qnQS154h2UPe`3?XF>I6-4Z{8X7uDNf-2RS=Q2GkcU<^H}^2(~-6N0lo@RZ5JozD6vncV#sVA3uM0c2U(7*e0rVSQ}2ekxxu8zNzSh++Fe>+loOfmSNIvk$dNd9gkZ*tlMkkF~kUEa=zMyqi}xq>UwDRsfQPGlmfa2Kha@qi~d(uH70lhbO|dNB=n2If;!{5@3Rm+WXL(F{rez>0|(ArU}WmNrWS_&f*323#D~N0i;9e_gSMSdsnNjA=Co;X<`QGc2038TUQ(JCjosnHYz9LL^Z86jj@V=*YP=ce9Loo&&R4I5;fy?4lT&FqvlccARyR#*)4Dx)<0c5rWgf=YQ|}`qF#+Nw9f>!gt4?V8nOf|(GI?(;NEsjVu$I>u!^GpkrKM4elSGnNAqXhtG0G2jxKFZF_;m^9iSfU%^;(-U8Se3JOWfvwW?k<t2PuAgJA)?5be{PPHc$kqG<)YEd)W+UK?1cTL1t6",563797),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",47618},{"Guards",16821},{"Convoy",11461},{"Atlas",25206},{"Heist",44655},{"Showroom",20155},{"Yard",14136},{"Market",33938},{"Gang",35085},{"Perks",14514},{"Aurora",9288},{"Winter",15044},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",24388},{"Region",57655},{"Dynamics",27658},{"Geometry",153159},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",100057},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",89424},{"Mix",24144},{"Display",29414},{"Force",31563},{"Cops",25333},{"Teller",19676},{"Life",49895},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",114361},{"Radio",14955},{"Guns",39183},{"Boom",14919},{"Lamps",6068},{"Roll",6068},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",92446},{"Skies",16472},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10349},{"CabinData",56666},{"Cabin",46343},{"Chase",50296},{"Rivals",3109},{"Career",67473},{"Phone",67502},{"Rise",10341},{"Works",39145},{"Auction",20758},{"RoomsData",44402},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
touch=y.touch==true,h=num("h"),car=type(y.car)=="string"and y.car:sub(1,20)or "",foot=y.foot==true,x=type(y.x)=="number"and y.x==y.x and math.clamp(y.x,-20000,20000)or 0,z=type(y.z)=="number"and y.z==y.z and math.clamp(y.z,-20000,20000)or 0,n=#Players:GetPlayers(),part=(function()local o={}if type(y.part)=="table"then for _,k in ipairs({"tex","mesh","inst","lua","snd","phy","script","gui"})do local w=y.part[k]if type(w)=="number"and w==w then o[k]=math.floor(math.clamp(w,0,100000))end end end return o end)()})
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
versionTag.Text="NYD R95"versionTag.Parent=hud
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
if G.woods then G.safe("woods",G.woods,camera.CFrame.Position,os.clock())end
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
foot=player:GetAttribute("OnFoot")==true,part=part,x=math.floor((camera.CFrame.Position.X-R.origin)/100+.5)*100,z=math.floor(camera.CFrame.Position.Z/100+.5)*100})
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
guard("winter93",function() 
local V=Vector3.new local W=module("Winter")local S=H.atelier.winter local ch=player.Character local t0=os.clock()
assert(W.weeks(os.time({year=2026,month=12,day=27,hour=12}))and W.weeks(os.time({year=2027,month=1,day=14,hour=12}))and not W.weeks(os.time({year=2027,month=1,day=16,hour=12}))and not W.weeks(os.time({year=2026,month=7,day=4,hour=12})),"wrong weeks")
report("WINTER93 season",G.winter,S~=nil,G.snow~=nil)assert(G.winter and S and G.snow,"no winter")
local shelf=REAL:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets")
while not G.treeKit(true)and os.clock()-t0<70 do wait_(1)end
local src=shelf:FindFirstChild("r93_plane_snow")for _,p in ipairs(src and src:GetDescendants()or{})do if p:IsA("MeshPart")then local sa=p:FindFirstChildOfClass("SurfaceAppearance")local a,b,c=p.CFrame:ToOrientation()report("WINTER93 import",p.Name,tostring(p.Size),tostring(p.Position),string.format("%.2f %.2f %.2f",a,b,c),sa and sa.AlphaMode.Name or "no surface",p.TextureID,p.RenderFidelity.Name,p.DoubleSided)end end
while not G.snow.ready and os.clock()-t0<90 do wait_(1)end assert(G.snow.ready,"no big tree")
assert(G.treeKit(true),"the trees have not come")
do local m=Instance.new("Model")m.Parent=workspace for _,h in ipairs({8,30})do for id=0,8 do local p=G.shoot(m,CFrame.new(0,0,0),h,id,3)local sa=p:FindFirstChildOfClass("SurfaceAppearance")assert(sa and sa.AlphaMode==Enum.AlphaMode.Transparency,"white cards instead of leaves")local low=p.Position.Y-p.Size.Y/2 assert(low<0 and low>-h*.08 and p.Position.Y+p.Size.Y/2>h*.85 and p.Position.Y+p.Size.Y/2<h*1.4,string.format("a tree of %d stands from %.1f to %.1f",h,low,p.Position.Y+p.Size.Y/2))end end m:Destroy()local sa=G.snow.tree:FindFirstChildOfClass("SurfaceAppearance")assert(sa and sa.AlphaMode==Enum.AlphaMode.Transparency,"the big tree is not cut out")end
local foot=W.tree(R)local star=G.snow.star assert(math.abs(foot:PointToObjectSpace(star.Position).Y-(1.0258*W.TALL+W.RISE))<.1 and G.snow.tree.Position.Y-G.snow.tree.Size.Y/2>.8,"the tree stands in the ground")report("WINTER93 star",tostring(foot:PointToObjectSpace(star.Position)),"tree",tostring(foot:PointToObjectSpace(G.snow.tree.Position)))
local x=shelf:FindFirstChild("r93_xmas")for _,p in ipairs(x:GetDescendants())do if p:IsA("MeshPart")then report("WINTER93 xmas import",p.Name,tostring(p.Size),tostring(p.Position))end end
local function at_(cf)ch:PivotTo(cf)for _=1,10 do frames(2)task.wait(.05)end end
player:SetAttribute("InParking",nil)player:SetAttribute("InApartment",nil)footAction()wait_(1.5)if not street.on then footAction()wait_(1.5)end report("WINTER93 on foot",street.on)
at_(foot*CFrame.new(-25,3.5,23))local r=ch.HumanoidRootPart
local count,ballsOf,snow,grass=0,0,0,0 local t1=os.clock()
while os.clock()-t1<25 do frames(6,1/20)task.wait(.1)end
for _,p in ipairs(workspace:GetDescendants())do if p:IsA("MeshPart")and p.Name=="Tree"then count+=1 elseif p:IsA("BasePart")then if p.Material==Enum.Material.LeafyGrass and p:IsA("Part")and p.Shape==Enum.PartType.Ball then ballsOf+=1 elseif p.Material==Enum.Material.Snow then snow+=1 elseif p.Material==Enum.Material.Grass then grass+=1 if grass<9 then report("WINTER93 grass",p:GetFullName(),tostring(p.Size))end end end end
report("WINTER93 trees",count,"old round crowns left",ballsOf,"snow",snow,"grass",grass)report("WINTER93 exchanged",G.grown)assert(count>12 and snow>0 and ballsOf<count,"the city has not changed")
do local q0=G.quality local one for _,p in ipairs(workspace:GetDescendants())do if p:IsA("MeshPart")and p.Name=="Tree"and p.Size.Y>20 and p.Transparency==0 and not p:FindFirstAncestor("NYDWood")then one=p break end end assert(one,"no light tree")
local clock_=os.clock()+100 for _,q in ipairs({4,3,2,1})do G.quality=q clock_+=1 G.woods(one.Position,clock_)local full,shade=0,0 for _,p in ipairs(workspace.NYDWood:GetChildren())do if p.Position.Y>-500 then full+=1 end end report("WINTER93 trees near the camera",G.woodNear,"of",G.woodAll,"level",q,"full ones",full)assert(full==G.woodNear and full<=({0,8,15,24})[q]and(q==1)==(full==0)and(one.Transparency==1)==(q>1),"wrong trees near the camera")end
G.quality=4 clock_+=1 G.woods(one.Position,clock_)clock_+=1 G.woods(one.Position+V(0,0,1200),clock_)assert(one.Transparency==0,"a tree is gone after one has passed")G.quality=q0 end
local pr=H.profile[me]pr.life.gift=nil local day=os.time({year=2026,month=12,day=27,hour=12})local cash=pr.cash
assert(S.gift(me,day)==2500 and S.gift(me,day)=="late"and pr.cash==cash+2500,"first present")assert(S.gift(me,day+86400)==5000 and S.gift(me,day+3*86400)==2500,"the row of days")
assert(S.gift(me,os.time({year=2027,month=1,day=1,hour=12}))==20270,"New Year")for i=2,9 do S.gift(me,os.time({year=2027,month=1,day=i,hour=12}))end assert(pr.life.gift.n==9,"row "..pr.life.gift.n)
at_(foot*CFrame.new(0,3.5,70))assert(S.gift(me,day)=="far","a present from afar")pr.life.gift=nil pr.cash=cash
for i=1,8 do frames(2,1/20)task.wait(.05)end report("WINTER93 button",G.snow.button.Visible,tostring(G.snow.button.Position),tostring(G.snow.button.Size))assert(G.snow.button.Visible,"no button at the tree")
local id=S.throw(me,V(0,.1,-1))assert(type(id)=="number"and S.throw(me,V(0,.1,-1))==false,"no pause between throws")assert(not S.throw(me,V(0,0,0)),"empty direction")
local t2=os.clock()while S.balls[id]and os.clock()-t2<6 do task.wait(.05)frames(1,1/20)end assert(not S.balls[id],"a snowball flies for ever")report("WINTER93 snowball",string.format("%.1f s",os.clock()-t2))
G.snow.splash()assert(#G.snow.patches==7)for i=1,40 do frames(1,1/20)end assert(#G.snow.patches==0,"snow stays on the screen")
at_(foot*CFrame.new(0,3.5,420))for i=1,8 do frames(2,1/20)task.wait(.05)end assert(not G.snow.button.Visible,"the button is there far from the tree")
task.wait(.5)assert(not S.throw(me,V(0,.1,-1)),"a snowball in the middle of the city")
G.snow.midnight()report("WINTER93 snowfall",G.light.snow,workspace:FindFirstChild("NYDSnow")~=nil,"rain",G.light.rain)assert(G.light.rain==0,"rain in winter")report("WINTER93 PASS")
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
