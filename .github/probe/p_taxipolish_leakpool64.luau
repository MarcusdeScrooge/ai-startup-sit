local PART={taxipolish=true,leakpool64=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#Bpf1WE0MxYts?$|kRIrYQxDEWEe-*n^`bPcCCL}gHtW*SD+Rlr~;Rp2O!p$c)#RIC?B%>wJv#+>BNwj(qRrMvLxVV%;0spz&!iI=Mc6WC+h2C0h!t|%~r`nwk2WbVJ1)~KZY{DRm!7$pSIg^wU;<D9VOlulywhYF#Z|i5+TbW@MMcg7gq9lO}<Z7{OF@AmLycSoC-{#M<>u(694tU@K6A2}d_&`YmB$Or)N+Tu<lsYJ(L@kxUgqbu<854%7W4bVHP_^34t60S|gC!c@3D0AUmf5s*R?T9oYt^^bjLp=HzFM^z4I}T&w#(z|wQ$Du(wCaCmh_NWJMp!cM73*^vdXPgv`Z&_tj%h#*BE0-mWTC0f*${&>a@q1r940Z%OGIjgAogOLCyAxFaimUwbyxCdoScA$~0qb=U@H$vNWSuRHJkjwYct)9@2Yp{;Xj%YmBvAHA{9gO*Ndg)~Lo=+j~FDwqm=HHV>p)g!RoRre$oki)CLiI<bncee20zY1JBA{gd3h?yJ+<S*zGLcfQ=JuM;h{Z1wCd+xd8dbKN2eg%L_5NEpBa4lGb2QNlnegpvoPsf3aRN)<4nM17``vb0th_@GomX+$Xl115tBqag!B$At|l%PMwXq_z1n+bcw6(F++uPmS+=Z01@ml14Ey_76Y4uUQrEE!rcG_?U*#S+C8u+I+L76lN)nQWoNaog(Hev*6D%CB(H_oAT$Y)~xf@Hq#bUt8u2&R*N;JGv~ipV;a`5tm5o*RxQpK)1>86YAwy2$2$(zne^6DEL%&_f!9+VEZ_yxG+i)YGBQ&KhXw{C0|WKgW0>C2Bl&8nU}pXdYgX#{_czrh<Rz-;-k82M*S#evXFBt}EJX;{h5SBtFYUgqQrBx#Rhwy;PTD13G8k80FXAkb^i-mTg0E~lOfrq)*`h7t{=L4=HQcLn{(I|RTp!c2cI_r*itW{(Wmu+_@XgmPqqlWHu`-1gxTguX$@5GGYph+YEf~(1i{+wSM6~34&-Ogt5lN;_$j3RZ%fPd_kK*E{q4o}q-4`M?*H&qy#@ecCtav&j*Nwd9w~BwASF$(BZ@N+3JPw_)_s_=6VDH@gDB|N6(n)U{d4`#xn#k=#w(&Qjt_gjeG_r*p-+014GLcW;^3pTmyq*css6s9ha&fZ3sqWE6{I-yTi{8fBolU57d|N0SH^;-?*?bkwX77y&&PjpDV4${!364~?5x<Nr!RI8d^Ewr7A>ZrFQu`u`X~v?Ek8}=7`|RSY@toMi>HS*l;#svyuV%5mRl}<1Z5d?q^W*usVofc6s$FU`rqzyg57gJU^=Zxab*(vPTBfzGH`5y5i=`%g))Z0aOw%-1lFWD3$8RUS6nx)$-6l&aNhOBe26ofeO`Pk*2l4UFI8n`F3(+=Ftl51bnmApZmK<@EYSkEmL|R!WoXt~=xa!-+jXte7C^ApVh_gnYtF<|s(Ix4%IFa>rAzj#~Mm26i+}4RqjXk3GX?F3`oY^gs6t{H^>M8d2Ev?#qy)rv}_8+2B`}q2fLg}p*%^D6db#AIpcUN_IX?cqKLOrxVO<|v^iR8Y{^W1lS<VinzQKi{DQI6e*zeeTRaBfy6+{b0-b+!{y-<&l?rwV)bI2DEkjZY6bUbo0jr3neA4xF8F`|J+9m|~d<u4L_2Fih8+xnM3DzF=fB+Rf~(BKj4K1*0({y1Cv*UKBSk<UP*EP4}PeJ$&psBi`19eB3h3Pw2z!3?lbJzRC^zxZxdsgnu*4ST@IZc#D)2RdHU|v4lM{cAJNa@#EpfVOD!IhFsHOC?VOE$=f#Fn@nUiNs)WH$k#o_!X-lk<1ZRAFy2Cj2FGK-P{C+qWWIyO##;dKoX)|~_&n@FARhh*cHu^R{@FsRuXp3-3vs3|42?VtEoeXq2$XoQcTl|aQ(JSTI@gN9V0b#sQ@w9Q5LM%vk!NErWMGu6ph5~FD5)^L2vRVqkirV{03|pWfz4BA8Bc4qOlJ(k7Sqsx!?Hm`NT=bO{;gmIBv@etDOiC4O0=NF0uD+{kAji|O0b}Wf)togwd-}oHq$1}uFbU8JZY$8U@~ys=i55|`4TFH1E`?X0tJ+CfB{OVP;x<Oia-e!Oe|1ANdzSoN+p=)0ZJI4L<c2OC`~JrCKQxbD5ao8f>H-1DlmC0_007e@y=Ms*INvA+!l6W$bO5r=JR&r;&&nVl$|_m(9o!G;NIAc9tewl*pW;=^Z)bzyYiOr0CtP4<fQVcAoc?UxgQpg`T=&}#imT8)GT@{%0*XYe03GowBm}x$B?EA$FcGxPkFp;g!*dkty;UQ78sB+J+IUnc4_S*o0QOn>55^OMQD>`hCjpC%g~i!Yq2{m#@1Sz(&bELXrc24Rut3P|G%X4hTT?6Y0Y2R4J@opFU=S9;_HcBwsT)(%wC8_Zcj*4<Ud@ZDI!PiMK+pg(!;T$6FZTwrjS)F#g?JU^1+!%EN5LY3#B^IHdactjBl1*n`x#!R&D--IvLjbKa4(>YcVK>>W#%N%@>SJgUK+MmM;&ntu;TP{(akPN^{n#R<*_U2F}mdr#9rCje`@;={#@ycxN+;9h|`ZA$~@lvq3phaojei#ul+T-X7U-zR>0#*g5ER<I`{RA{)v6Y?0#}I&V`cb_1F5tn~4vH%r+<*WNUmX{}hj_P)ldy+W1FSZ4ZKotHK#R)`X!;E64X>lJ!hiM9_HskI2vYA41W;)t>uRfv;+LSFBH*-81j35T;m1H<g*q$nsVxNZ|^!i*U{*t_>!_Z=77B-gR<`JID{^b8&^gi*0Ux(^=84Hv&|ZsRs~jY*Lnio80pSCwUZ8;}oiGkGW*&r$*IEduO_JOfo##Ec41%4*w)`~rRn=Q*7I;>M(~Q$Cf!XlxD-L1;SMn~)MmE{c^)hlVkesgT<S2XY?rjgecZ*c=|B<YKj@)`Gal4)kog<?W?nv1~EqI|jJ##CaX#vsswq*E6zyt@wuhbQcYt!oa~b6zknxL|X=mit<+6L_C`fgJW_T-u4N*2C(nU44HHx3w*P2!q7&Dh>Kazx<!$HA;#V`rZ;&Kd<sLC|5XQ4$i0zea&Qo<+}q5n=iE9Qqlj5}bWlFb4O%9nkcSAs!D<Y*i6iT__TpT1j<Jh$94bIC@Kih8HX8(k36E7jwntuVk*i6&SWCrd3<D!yo2iz|1>=&9Ul-ZJ?jy2!I%BtmBbyM8X<i3I9`f;x#+-WUjvzLjNVlO#ws<|x^$eSi!`U9ov*s*w@6A@~YGSp`S?kPVjb&P`OUV<RrLCS?Xx*B3sA+d%)mE(KOLf**(^hMmVV!+n>x9H8Uu9uSIhC9iutx7i%CLn630n&(ni!6Xg->?IFQeMkSku?qS~Ur0YOlSzezqE4iK~gXmy9+^SgzZeVD~E+S(D<E=oZ1x=4JI>TCw%M)pXWhwbeAMT5DFbREjM|ueIpC7sXf0cKrB<i)<XUO2xn!*kX5I$kEt&TL?5QRJ$WNukjYDkMl5O=B#4(>WlAdJ29=8rd2M~6hbKjBa|qcbG;Lr*24DEI$N79t{29a)*G^cRO?QJ_>d(SHghpZs=uG-4Y5a$Ye*~^%NC4X*;jil_`!%02P&nodVL3K8n%|^6Dm+AP!geoTr0E@CS2gs5f~UjaYaVI0-#W$2mys#|7vebs=oTZhA&M?I={}D%#!7-V!>ESb=5LEk>x8-TI+?Z8o*U!STGigMMSGsGdsC(>zZs`Fw4alI%6lYf2r-PlyvhJV_<Z2bXZ+SN)Hc@PT0LX-_!Y!`mXaOeDfz6IhXvI;~cD?ZsZ)vWr?iwD>g|q@cOxC5Z~aU$SINI<_81^q!33QhB$_Mn+{`=g3?kW9{|Ne=xV9Pd3UhR>q@atHe$!U#tUiawBPDUnI8(}d7%!-*n8M14&i3mHq#7Enoiix$<~cIT;qb+4en_|{nB^eVDEi~!l(P|K=D7JkA+Z)*KL_rYF4qXq3yMw?_j_cY~1+9q*m&eTz-C5am7%QePP1}3>zLD|A8YiWuDd8Z6kGaTxEmPfuV}UI^Rk0T(x>EJS)axHRhhiUIcT4NkCUc00AZPV=d(C$jAsqfecV1(}?6DkMm_vyhF}G)P+nEtGCkn_4P|k+xB9yXgjmN^I}Y9Q+rzTi+YE0bzWPFrgLqYty<UXYgK>A?2?c1m01s}I@q^1o4UTOS!UU8P@|Z|Gf!DY%X_y;Up{`e?sCyrYdO=)T2+<Sx>Ri`E))=jD;Hm~`E?^o(+Qi0gmhA4K81i1C1`*Os1zQsLJKg3fmUe7>ib!q7quBimg~eAn^`=$5JWd*Xt2TAAZpYqV&@J+mkhdP#4l{9%y1Gzmg$Ygjmcpo>LG~M5%+uuP5<pdj9@m$eGx}oM`Y(e8wY_vAke3eW5?JX5C{YU^$ur4Wx(Z#+8gBmece(ay-^HlC?0~4pE;AKJ{>fPTS$TlApl`2@%S+7<X#<f$`hk-*6zZumBM{R*YQ*oY{@O$&^apJRvrgMu2Hh-Ox{L>nIjIb%S<qo;%6JhZ8O?5HW*4z38k^YJ^!hE8I)&|qd0w@_nOzdvI8l$nwT7VJ4lbq&|rcOdeY@_eV8FAl=P}#YcsyA7ilD#oTnzb_eI^-$i3z{9DQLyqM7yK0$(32MA=#wqwKO6m5{cGWNR>;7L#*Hi+LrDDo*$v_#Zj3lu*sfO6+_5(cT{tDRO|H1{E7ngbh@{10qZhcrXGA7@+fWAvbL=NZ1<9{vx(TXY@9nLGPii`RW_-h@%JbgAxcKknmtby*NJ>BM+IQPshxSq$WUt4yG9b5+x9nLZE@kgc1czC`}@ayl(?Ip(c9*@*y?tM<LDFLr&ry!i|3&hLNZFd}iFljazislFED=I2(EoEu#dHbz+==Kp+l+=yx1Ro$!I5PM9P>acaWg1H>qH9=MH&TjI%87Rcr{zRpxp6qNz^!9Tq-H#|CigJAG6c{J36^kH7TgLVhE2#~Bm-w1NpbHn=Z{}jICID$O&+vX{8qXL|CaZ(l3oLq;&M+wJ~>}p{#w)Mi<y_c>JVy~pzHh*)!bw>JEa?bf+e?IMwt5&r|z_BxDXMZETvpai+-~<AGaC!)aU`4VwsF9ZmKMgk2$Tdhx1oPn<BmX#vAqQV$ZuW=Q*jP!el`Z6GgsU}j6kBJde6|INB$}G7+T-SNG{5~PgnN=idN~@s6p6l%`$GW$WKM7s9|E|zi7Ein+9s+Es28iwW>aFtZ9II6b1kRNi2!gD0T3ssYL09puG<#VxAzy?5*&@)kKNaCI_{f38|3rx;W9=Vt?CWb`6bn|x{Wf^4qGFm!U3b9^}b-iT&DY36ymO}_I0*nA9-r_R%aQ>_I#WRw~*H;uDM>4jcc?@Z5?r@zhYqre)yM^Xie{Zdp&U!b~ay<F(ujdVvoi!O>uVZ*F`SW`4XJj49hewhI$9g*p8g;alU4?{-yRYi!YKrij?NMEo5LUm1-*$4O=oyGng!cFB!!YS1$MU4Hq$0)7nJ>SXQwX4w!H&_`<;iECvCCWvoTWGNnjlp!5M&YY80C%!Q&r355_!GOOL3X&AG&YK*JZ8fIy&H(#w{*kannYSr~#tg);!5~>8HQv@Xjs8BLN2>~TOF!}#{R;ePoxwKhd*XL=sdv~_i=HKT1t#x1CTDv{G=ARlXTSEb$0;KtkvOs==4>5$};+zx!sNaD4Iw84<imEgrF{DCPJggYI+#se3oM2xqu8ABsh^ot}&TVmVdz$9nB1TY|ofMg;B~FlF0tZSIBupHI;z>+&aKZ^AI2RPn5<{Dwk@PL-9XD%-9hY+lJnvOi9d>S^Wlla9wzJyO;%P5JC}H{wDW8g#95r22Cx>E>5W)z0^AL_-$k*m`QwLtM123#r*JXFUz--3u6erTdcfPYPNijwJ-MQc+oQ0jh7uVQ(bs5EQ+mMjDr0+oq`GSNCgunyS2_EcmazY>fOi3}`WkM(sPACBd4wR<XfCmx)p-)0Wz8ymK4u_}2Px#49%P1GdHp?)kfuaAnd)3ERTPp8FZMGQ04o+ERs7wnW_Q=PHUByY8$z&A&Nh1*v5C{bNzB|d5q|t+n6}(;+AMxD5LXk4$9L~urI~#BNN=Sacl%H<z5UfD#f(T$hi4%k!1cDT}K`N{FwjMIOv;g|uOFp0PT~5#z!F3?e$ZmkIXiAU>aPx0okYKg>Mq+683hW`rFVojM-Z-VKLU4Pd7g+?rT-&>BfEsuhbyO}1a+#j0vMO;CYD^y6vlu#Fa(mR_z;%8lbcfzkDss`ZH}_#m_KzFMmR43=WaD0Db3c*Qnlz<zUlVRypWe-$VcdHH+8}+pHps_)d<}hoUemi>GtAz7TL{O<=y;kbq3`N=TPMfudLb>YDC8wODoeq~kk>^`MQZcu9xEce>+qiMQxTf%yp<)zYP5;-g4azZ@)PPfp5bK$gKg#n7&JI63P|AqB`#Ct1S}}Q#^ix|X{{AU(sC^cTy3snXa)3s^gfk>1YSUWmOZAnUUlF3S`*4RyVqkGc1wpTv&4@z?OJ_``uucr8jaRy`WUL%snKXO7+)X9aT>>Q{5l7Jo*Fash24@tcjr{{w+`rywij&=zSMGN!Cqdf9zP7#;f9g(uzw*L8{dYJQ=2a2VPDuDINuTf-$Drdy1yVPZJpD8mM<@kh0#g5?7TMK*?3wqR|?%0`>E9U(k`lPVTBv~gft#gzLaf=tiJfFYs-;EHHD;H=qrD|EUw)#>aaCRhRupHY0Wmp4YD{7qHy+4KvL$J$?BhDDIyZ*dJ=~s;!rl|rMO9)7j68KBD?cLnIcIfGT9%Esy%v<I4Kn<;<cj4tFrp0+iKGSoE~2MPX+SPgLd&A9v+xwAwgSe3)c{q#|Mz}zQGW-BF3%r^^oU0-gz)Ifj}M|uxSxeG_W4rpm0w)50b|m`Hn5E(5fiahKJ5k@lEv-d8B^fLHh6#FDddislVtsn-?vtiw=_aq8~@j*~I@UrSl43qc0E-;^~hSk!z*}YFk`*;=C+8OyNsQ^kC_mYL69Xdhh^t9`W;`KHP?eNm)1>UW4oUw|zeQH|0KLb<r6@-f=ol6vOdC#s(KR4DQ2qHeqFMaev;^w@&xEiEG$AXnIwP&3iE!k93WPsae$~$=;xL^6$d+C7EP{T?QH?n<HZ*B&Gbiyfdp8lb+gwV@eJ9R&#2qJ$Bwi*J)ujIxXz16SW#guG$_7%@)NK17`@Fvz?c|AxqS3l&o4(f2D9+MWJMRTJ}y^DWt9Q@>F$BCKV_`BC<o>6JhDR@K8&smg3nHDY1G<J1Iuay4X_{(y_9Hl-+fey*V3jleq#zj-g^3VQea(t$rKyZINoL@zt_=v8UMQt5IDsYHdcfTQ~nk5z0djF7jne5fKrQjq@OW({&L|-^bTdUQ_ClJ2djc+#2Ug(y!aMa$dA*OKMNm$$dF)0i439lv3=KJ?qQ>000001mi#$Bp{Uv#ZviT*xU!yWsK4Y&ZLuA5`-a^G6p$g$iTn=00e*l06;f{oDP-I3Q*lTbVVw|wtB3g)L2m|{yUBL5C3F|ovt5YJnj>^&wX7)(O)uJ1merWunGmVv~&{v0JqDQJ4jpBvB%x@6{k*>W8JT+YwnO~4P*3HBHg~<<4d%5KF?V!8!nnH+YT`HZGlVSxaUv}A0tlq5gu2*i%RfAGxaU%3e4dv0^{Ke@qC0^{EWr%d@)x>s~(E}G#F|5uzVtbL@|@pegt#)%hzPRk~z%$s%**fy?|A{mX}f;__xN$+*M)Rn95Q@X?Z}B7N@-qF2si3lLMjwM66=f9cWS$0iYNT{5DQPlb-)rE?V0Ur+z;_nHjIs5M{3i;`4h;8y(a~p`VWKt+xRwo7?dmy!GFN@H-J7<PJ!;DhTuXGVYe6hb%^@13lhxub+&>e0i3vT`TP%eOhglS-?xejm$4Z47?36<;ogz2}zE_4Yvu)J)v}G6_Qlh(d|w`3+%}<2s+wu1K|ye)w})2w%j`y`6fu&hfYtsEcstsQt4s#acl>3vaYUr+zc7=3lOOv7MaJkoHjqB<HDQaP<P$Aeb=MZRILL;5Kz$85d#u7a_+N7eHuf50CWY^@=?s)ZMZ0+i&uZ|Gd<Z2y!>FSz<RKNp_eD9&+ylU6+a%n;h@y37fGh~`<PjLZw|ySL-k*W*!RsaPu0#NjrTz%>dkdE`#g^JYUVv{a%I%+CpcHz%G4VAxL`Mz8gO$9(U(hqn9c#31+<MP8+fw_YA3wZj#d=pS_UQ4Ip+bDwLSIpucajW%-(MH8}UAq%e<M;I1eyx?}dS*E{vh`xb=Z-aOcZ&sq5UPuy3E62(m4<D6f#e`4EX*HS}|Q<gY}X7=bbK-xBOMSo3gRYw~(iNqQkauIarGr1-g8M2>UKI!G&Ip(dQ3ZUsPEl`c%+R3OgxFLb3m8|TtUCgar(DAt%up%j6NVZSi%7%w9*+7#Te>gCGOJV$C81ZUHKgZ9HBIf3nfh?t`1wB7|nP1Q+wc$A>z^wy3KYD~D|+;l$;Ro%Oi{e|Asamy*>$C^VArzrh7+MhTf5s_gsJcgP?_#S_SNDN(T$RK02ica}XS3IR5ELCZNI&7YInRqM<1EI}#!6PD};84g;i?)^)H9A|d5j{8Z!buZ~QbyLWP<grV(ikP>rn7V5u7T62S74Qq6@)l{#q~<ANKU8hp-C>4K8?^=%F_{rGF8GAY{SbX{GJpua?IAKqJx(g0O+|;K0smZ@^ov%YnjUz=izy=ncjVWF}aCD9>{aEwlM-Ri$0Q$_EW29{hr&Bc3s6Rxrl+*sBdYtg!-EJA^4{c!C>I7`1A7Xm7GK6PN`|p+sPXVOqP*k%aZrQMI;+Wlmpckj%`}>+)GGiCJN9ejJh*iiAg>bIgSwf!BqmDI+$~9>7%G6x=OQ?eZw+yA2MmeUMtWX_~#?q+vs6;TFDi6OZyy(4ZU+f*s(|S&}4ZoCYNhpvpmLT9|O@x)x>y;SZO5>NdZ`qmnqbp-VDC!V~NX_Q{#T#odcOZx?XdWU^nkQFUUi1k7`q;l=qyKFk6&PU}lbQ+NW}B(M%o50&#kT{Z$tHqW}*z8P1{|(517el>VE;>a8i9+FWU<B~>qxfXEC;0}fh!wEST6paZ`QJ7G0!lmbf{%!kQ@gOG28lByx_rw~@fGs*FRFUqYdWpe8N9f-i=XcMKKF5W`kJfdJi>EC~#sX<Lss1KkeoYS5Q*FS@T-7p0`7r^~T;^1`t_hg}!ZN^VsO$5!ge{FLp$C6XyJPZ>9XS}KeKTzvqad*7m=+Pg1ViPc(&(3;nxk&AK<Q$L&{hY^Pl3a_JM@*qD5x~MCB@3>EDovF<J-8zPMAC^VL&;wf0WNZEkb#s}*G60_^{N`{A4)ByuK|U#xwjoKPpS$q_f4{=Zp^WpK@T_VmkqyW&etW8#TO9M!}HzE^{Y6nE!YBa$T!}EY@v(vv5gj%4D--X23elswhL@QP^8XY2Y^k+Xz(WgC~v}XK7JTGEHFy+TDQZP38;%&4Gy!~bwP>1)#m_G5g`GDHU}A;fIsaRNNt&>vaw^7Dym(Y6}xCK{mC_i=n39}3y#6y^q>4XDyW*R(t8zsNPQCkT?pEZ{f)cN-7Wz(FX~QN2%m>YoMzN;4H5=a1kmwvaSoz7P3mS~r(%GKlv0BixjEBv9~mmDUC}_{elxz@U1gNBe&KWkyNbat-TV6p8iaDXl`^I{9I9E3J-|3O+O}sF)+i<{fX^20qH>c(W{+bOSPvNC`u$6nDL|_E7F*md?AsF(Ng65Wz|#TN)dEoaOziq>;=0~^3*yN_HTLeFv|m#buXG-{J-Y{hlw#Y+Eo|yFfL3Byp;Yl5fXaJpw;|!!e5ktiU{#f1@_?(X9|ax7OnXmusYyb1>r6}A*EVakNnF=<Vc!l+`fL?>1F>Qt{EaG*A~uZZB&k^-RuxLosijiBMlC8WC3fsla&a~$fcZl*KsA`a`LG%a1Edd&D)FYMdG`SA0he5S28qc9mR@&auWgr924B*>jWX7W9~2HisMN^zPlR;qPdNNft+4Q$o4(B~GMUTA%O5=aBx;6z+$QCrEaSx!6FRQmAz&tzeEscDvp=h1<O{1dRt1O^osUDy74;pEIt0*~Kl3yoC%9s<z0Bl{CyB!XN0-NE#>#e9@mTXwd`Lv|@!AcW`KF7hVdqoyISzw*6naN3Xz1TlQ79V;L_Zug%~Pa;gf2;mlFTt~|GhB2{JjX@YkV$(@ZRa0mguqxJg)vs<S|2Y;Mn?6EINzFt#<U(#nQ4lMB|+)NYt16>qH=Gsn&Vah}hy$7mXNPOGPnz%;OB$OKidf%YMngx!sDNk;M4xow3X5Wct(D;~V+lfSj$R@ppL%(t(heW!LGbqAM!1p|`$cot;eII-p(GSLnXu`T=4c)EWwC*r~VR{d$mtIC>ChZM`SW;kw>1#7Bt&Hq(N6N|z^RH768~DUXz6Plw6fuBumW<tZWWvoW@}KdsKaDsLBA^^mgKhsBe2ub@Qnq%jSV!3QP3?6in-yF`VC=Ho{LUwUwu3BT3S=!Ghp*5Es_cJE9v6duJb`DhNNyM$4b`74;P@Wr&SIbCQY^Wz^2XQ3pAl5F>>ttqd)7RCQ%#T1zXBUsM21i1(duRX$PGk3eI;--Ifyz5j`Ln5Oz0X6!CT2w#LUl9A1m|4S7NHiH9siXqmW_aTL->&Ib+PGV-U*)~9E{C;qSyr|A_+B$-KjS+92|#|qpD1Sy^Pa|<*PYR#b1b1<ebR|FZX{kuyM#{XHHxHrMT;bCOD|F(I^m42z@{n`xNd8@E;<f)4R3v0q|U-@sfp|GjiVlvTKvjc>XGQH;d#W~U5>Y<c5myY#}ix!i9)zlB9<pD4_y)q#gCL6#2$|T39QWcDgpk1W$%i}+){<CQ>1kIY`rX^3Rq$SR9}<0ce4E_(6|#=MZ!vHl5Nl&0LDmq_W7_jv&uYDW)VfS=E*H^0IpoF_6XX`WIT$IZDuUbp}z%amipZ>f&~JhRiIi{7NP75@NcJ0z%9Jls4ELk=H9!Kt`f$9_33mvo7pQIu<UvhD&g(BnT#ebkd&fs>t+rMr&al(Hl*yT-4R}`@VLS>uPZT-1wGYGZxZG(Ty_(o*hWg;_|2v^#PeF+s=z8?ZXjsAb0&Ekj8KSYbo?_?5%tq0;#&f~KV1=kW8XN(TdsLfy(yc)bdHj*!4`3pAhj9)la9lX1HEbl<$l<o7sWXmzMi$EO$e$|d-djbWPq^l(3rGT{{}haSf^X9)VS}pslGwnoR3q~9c4ycPebi((4#`}t3d_a=gN33^)Gs7vW;dh9Y&P)t*Gv`-@ciw#Y-sOlFS9+bgcLk(@A`K6lBY&dw2k_!*G%J%*#OqYV2PB{;vWh_#Kw}Tv%Y2RN*oij%gjtKU7S6x!~?6$w!E@I%Z2}6u9FXjDckT@#`bg0#Z{<#Zqm~wE`&gve9+%N+ncW`K;*FH1vUYu)x`F`4u!+mfvO;rOXAq3B3@F<*bhNU8Cs+1Mi%Bc*qH^F6R<Vs4+gMpgo`uhLfdk`mUU6_5n?R9y$hdV;czH5c4VuT_-6mBMX<*Cx(}GN*Z}KHP2&D+l#2lt0T*DC-KsNPzpmmVO1%!=_;sPeB)KhnBQK<3?KnQ{lmJQUCY&Z2u<w44Q$hosFl<B1(UUZnp7d0!@#bKgUEf|Vy@w<ufn3A8dwG+mR5PGPKr&W2KxS}$R<iO`XfTATw9HdRYoI;S)}1zhml|G_z&nF+i$OublE4oFZ4lO9*&m;5aQwEr7EpBM;wjMf`-(w-W2fB24+!$GtLKwmP9@&XC1}$bpnw%sJxs6Ihh}OLDQ<V?MCRo2T2n}uvl!NS8K_O%Uj`CmNOl-N6P^9^EUP&bbJnceeq*yq46AJIsGw((Bz-{nin?z|NKYS%NGlP1gVg(+8TeCtDJ}yBpaZ?TIBpRi+;*Y8|*)+EpH?^?EsrXbpdfhZzSgIEQ6-rt^a#`*TH+;i<K^A@Y}DDQI6+LO?%;kIRI^qU*5V)MBuF+rRrTG5ZgC-CsrWs0Wx*@LED1eFLyxOUXnk`?ubE*U^f+woD4OIG-@Umb~L?Wf(RD8r5&RpB(zb`w8^GB@yKRVAIG02Hl1V#fn9Ku{A+9k0Tf#5QpE^Jj>eY=o%8pC1PFL=b2P17Xe0=swapb2y>J4W)J9V<;W_k1Dvy@n?L+>23OgMgLk5w1NDUVxqCF)PCS}#X|7M38CqHz+6cj)FHy>qD_ww0v_bo)lON5o!tt8qZ8wBp70J1XYiG&#_|LF~z$_Y=m+Od>6kXLxhWgr9eiqF|%AIoE!s<w_dAW+q@k^ZA$kSeb)8-45M;Ik5b?m6%}W~EaSc0!}VCkbHUG<<LY3#%!?y<`*58`ga5-U_PaPnz_GQ!UW$!AizIs2oyr)9J#q>q*JC!677$BwV`fWS4sjPgbD-==fa5Q@32H1(MX<Cg(L;n-F58ACZiT_<1i$TgZHUv78)CvZ%~vBLLJ`u1G*~CrKe#<Qxdn1)bm<M9J|ArNS?vG;vyKD<z$gwlzvS0DQ%y+j$J;IHOZ|Xqhr*Koqr#zMQE@D!$jLjr@YCLKH_<o58hb+}U19gIINc?i8U^2^+a1&_PFV;&fq&Q48{eU`hUs$~jITqlMfCGB9NAOj|%m#%E1P(y2>&2Z|V{C7MGMOTfY$wo~Sy&AxZvIdTZ=jwD_MN26PjU9<7HG~N4lEu=fW16+umBuzxMjt*xpqFgBWhO)#Re+bR4?t$Kj-P(-s0fDAQer1yfyxjQ|L;`DDNi9V8oARY;rmlE0_lGK0j^>U-C|Q;M3$Z*@b}xI9pB|N`75uo=t~DSyJIEn$UkJ)WBs3vCW%E|d$blUJJ=jPGdy&>IC;e-_QgW^cygB>DP(%#TQ<fu7`7Yt#-bH|pP(r89iu5I$lmNa$;R|S{`r5xK&gh<!3{g)8oWJBfgEUWYxn?|gIli^nstjvhvxJ6AOXGw1QMFN;Q~)oDJC|?A<9y&+{5kcg)J67=aLvX8`M^0JAT#htCK3Rw;&T-iJ?fLnJ$YOtN=G5+b>^);$KZEc3WPZYW_a=eVt{>q11Ym{`x#UVnu(!^>h-qL(OM<UJTgvlk@v+h$X`hEf?;G3Z*6X<&J|zl)e!9el-d64%#>*1^)d))wE%6~W+D>Am7?qzc3VSjw2V*lt5^*jR(^#~`I(Vx%kfy60yE`U_0epFSp+znLtrcwFe*~u1dHm@Tz4YtyoiQcV2e0xH|D-PwD?N9s%FN8BmUj%23&zafI7+V$~=O-{)@DoxnT~c10*(3d|PNrV`Ik_vD>?C99c0c>gKdGi3n3H^;=SLdxmzhcpidKwR$vp0U<rRiQ=<cF=u1H$N*xUJMRg*(i+yn-*8|ZS}o!^bY#Ecnotkot}yd#Dq%&NT|K;kF*Xu8`U61Zjs4x5Py7{7sAbTNSon~JG^ejwrC#GWixOY8B;4p-yqR?&y+$){T8AZh?Cjb=6d#zat#FuJN_TLtKqv5#QFjiEpo5G`I;^V6(|?ICrDzjUR{a&Fj^l#d#eF)d^_1!<r8jUVQpQ;}IXGnr?vvCcr^ERE*5dbM>{GGP)n!Nt)zHHWLKC0y!5gEr1l5gG1`k?NGTzU(U=gqxMpG}cl=@|_72?RWBc@8J%?t()PLD0z@r2=*ZT4AV`IH7uhu)uF7(`p)l6bsLgOHXEk(THUF?_8fi5D}(aDZoOE`150F99LBfNFgKbV^c{z?CFOV8wZ}tA$3JzFh9ni0orDE|e32L@NY^q?>bof9!lB2jv5BeHrIlL$IjV-sfFCnx@3IZ6R3!f-%MyG%U>NVB||<`R!I~ALSMcoWF^GLu1G~xjY{t)urzrw090gJz4MtCkvBGPZQssn-(_~!Q>~ZxL*)%AUJ<kB#|-C{J8yO<?ZGSTipu*^RC3sB)7b0=lCl6vWg5;lXN09b)s2SG$t1iw9Ic1)I|tvvj(aVuDbY3iOmZ+%xj_^&kX6LK%{9juPE;%jU$JqIFC-d>6v_ZDQ1}?i$|COvdI*`ll652bjw6KouZ8OP#Ffl%3)TtK3I$vVOS#ENyBfVjq}Psjz}PO??k6lK{Q1(lL|AkAk-aYd}m3iT@Fc5{V^Vag~e#gbVM|1?5wl{4Kn<3(WCG*#R9gn^T?L;<lbc(0jNF?Tis0=XJO^xUyhrY!mKP*$*(G*(PJ9H#0V1TorDKym~8ss;$VPs=+*khlYNsk$IDFyxKMb2G>CuKB{;&c5xm68317Cgd<;?VO5dSF3w+{3{^v-Z1A_;4l!1jh0^230iCm+`f8Aj_t*jRBJ;Mh!-cuqPy$_lxnHxQ|ckg#jo_{k8?FH_!KE}1Z?-GcQcM?0rBB)e_7kHfTU&84T{;UcU98kCj61I8N3K67)gUSj{Iall70-=e`2q34;WU|)`!)UOtnCo;dL;q%wHojP2f18-iX^jSnWs4b3#@+e!$j59?@nC)Nl)KUdB8yNe8iwjH!`r=#3@CyT<q&BmwK9|n;M#<py;?MjL83zp69^I)Ji+(@#duIeZzGmBA#<h^n8gjOR8o7fw1A=#I>kKaa*ayl(IGGhEHaAzGbgsRxG=bdQ_b|c&xUb5mk8V>KLf770KMDV`D%n`=-yzOEfoF=S}PE+nga-#I4<&|2rMSTZAZN&ih1cSn6B90u5GWZoC%D%uA>KyW<|c1<|f3NpZtyC#^4C1Ss$zQcLAjoFu%sDffuLUf>J6zx2*LZyFDwWi;*xyJ7v=WL?<nHou*OdbXEu}b&a^%t{w=V&!2FPS$D(a0J+Dsn!@?Zq3cexXnN0ryz{zjHoMJ`yV(3V+@FVd7GI3kRSK1&Q{4p(H(QbI?#gLX{o^)hc;JHEg;4iOx6wmhP6Fkq4njThC>A}0jHjSRIHit@XZqHBgN=u0QN$lxVLV5mMJoDADMlyxeB1y)vUw>OfrwV^20rk>g!FexG7}X)l76%@XHe`ik7I6&rbbyIxdn5bXnDCn7!6?IVUKiwJEA_8yH~>Dd68eISk4<E@J9n>g}MTIzi$vM$UqQy?1@-r4^h-F<3b`s#HAZ_6T5fsZn2fG0mXY+T?(T?6(6{x`$$=DjvEm{ne56c5!1lXQ~zF~Qumr2h`E)Ver`8EpP<eHmFoR6g<w>!uk%JoGY7r!MC5OMpxI0ZGLo<Uf|b#dA$l*@X;*6vw$=3hI5*-Shx-*)zl%B0j$Z>Q5rqBSkMTtjr1ukNN79yJ3NZLoR#1?WoH@gohkwI3UOq6233D$>=Ap~w74#&QR*8>tnDY-9(_MO{Y^)foo<YRQE--{<XfZvHCv%n^RgZ`&;1y$@B(oyU2O7mrxrO=H5%Nr<q~{te{~$G<^MvaZP7U83=2-$vz-J}+&KxDM+fR~XX?C?`IWq)vpH$}y&8wC`_%IoVE(7v#01f-(7=7=~AQj;_LO0@W+;N4@*bS+U#pV@t)V?c2ifIiT)Q3%5_iptdTUT1Wm%*=E*x1;MMZf=Q;%uDR8l%}W#Ww5J9@)9a$D9CgB>VV;d@p4VfzL@^8w4Z{u(2Q6o^dWG85vXxk___gN>Gynz1{4RfU5uu&gvTX`milIpmdp=<532{C^MzjM?>gwezlPb@`4WVLS|o+dP?pkh|ZhO)5cIXQv1NYMcmya=9#9WQw5?#9aT&H&F5VPPZSHDeT>-n1k}x3IK|QwD6o0gu*_~X2s@2lQ!mR!VU8J<x#L^wcY%_wg`B1ny>p<aqI_cwe5+K`G6)oQ=j(vDCI9Cvs*aCZAExEqHj32^;OZRqx4z3!hKKIl^%ojyIEEvN`3N{LYYT^2$TtklsPIgO%b$QLtMn&!%*INhB(<{1=nIY19Q#SF3k1JfEI#h3W_a=DQPu9NuHnVr(A7TM(j(p{Bt6$O8>F*}DDhXlwO}zrmm3R#fG20>9cFmkumufG&kyc2Fk%Yz#z>e8LidCKoEvLWs-(-bn+wn~&<mhH&5=uL=)$T3Q3Vm=R4O71&6_ZiFtNAN?w_Lx!k_Wl`lSi#wk(km$yVeW)Eh!X2n=A@QU4zkzGgp*nb9D=wxm#}Rc;`x1uQV-H2<0gZ-y9r$POwXMr690PFn6PEXizW;NAhMU}=K7JaL?qTiG8|%rJfWe-B8I?=Z;Aq>PDm8p%Q8FX2m0V}{RKw=*onXQCaLD?0%R2V+Acgye-(!;+rBrb)%N!2+cu<xsER4kFc=k~oNF+X(P!)R8%ZDIAuPD6-)v!cV-KmU?OfP)!dB*i=ESGY4pn!a1bMXQjD)VJBewOIEDLMjeF4DC7d~TuUm;^r~FI&Cf@lU}Kb_Cchu>p{PDzVT(!Wq?7iASoR+&o6vgIz6l45NIBOx`&ht(gmk(11RNvt`Quy6g;qfww`lFESkC|fNR8ndP2yOR-%680ta=q<>0v;g+df8W&CVuq0BG;ODe7f_5VKUB(vo$GQx9rG7ZJK#vYBaJ9v&bU&Bdg;ZxW84NTrg!-q%->s-VY1=0=ynCgtv7sf}fuFb%Mab5Vj+O*$rsXA~5E-2Y}kth=1*ak&BpQ2+w0tfN5}7x<<4RK>AY>k`B%T6~v>C8G1bUMgi=CsPCO%rtbImpKsZ)gBGcZhlxhvSh(k5NR-gXEP@_9*Ph3?Jd={1^ZTLh#O5lQTs%Zbp4|{4W&O=dqk|(%IE2Pms|+)nV@v6|DNQ)Nr{(Hn0W7RB8l26)e;{R6lWoSBopr&R;`>$!X7MnQgGI3sMhG3aA$4M!QYw*vZKeMwH9Su0O=}oC1oG|X&_%+ByIT#jJo>;Dr;@<@TZhE__Ks;rW;~vTmkt6*Ueb8+WKm|a4iC`Rv<FIL1YrNJwE?h09lYY<6_Kl-Wm0)p&yhdv~+?*!q@p>Df@-7M+em6Er_#^7zU04iB`M?(y-X|1#!c0e5svFnDFfD=hW}`mcX#3)T-_Z&iXCkc}Br#T#ury@E|1-VU!pyCeYR(dP$^b1=upCb|sEc$D5xvGIy=eksq7o=3&7qE$+mXcph2ovl6LUc<x5B7HzHW7rWLnsz8uV072<QtaF^uy$|~MwL4q7GdRqP6J*@&pcCkn<OI4mCs2tJCL2f7>471#I-fN|?|9$=fl<5^i4Dc|PCH<bTmybYhh*J1AalGHI?W8C(|WNJs|cTwlH+OK=D;(1N|)GSz>8Q@F)+KwH`aQw{#d=_p({mRDL8SNdb4iUY4*O55>l8ZTpH0ls%(Dd0eSVpj1jKt$hrWa->%ZQ@AQE;m?o|QwUdN4(;`4jBSIladT3hk-%GdX8k8FY<;vOV*zTb;jd)N7K4sdS5*Fp5v$@yyb}cRn{(6M7HN5d+pLE&*RC7DE<dG)_DLD)BiDH0Q$d6!Q(&SHn0r;Tx^S7MHBJ=a>a*KNhZK!n4e7jz6jnRh#jZ-eX%yOyLxsX)ydkH_Av@A&|E><<;Vj1{_f=HovmIDz(X1rq-*dKu9)_G7Uy~<oDC2zsb4t7WE;7B4nv+PI{-)2pv`hA6nE=?dQ7#QV-jmRRldnjfS)b-^vcf5ckj;3-kYXfp_RJaBghgLMOXlyq^lLNQY;7hfI`e(rVv=Nbug?8n;DFb9#y)5By4L<z6Kruh&d`)uw(Qty{1`X)GCGO^Og^bucH-nrIL+DFWy{EBQKTAz)KS`;h0&qh~$@Y)J1N(}lW+Z=N-w6fF;YrP4O55u*LUM4eS86V2nw?wP>9YkAXnb0*<rIpvXL3q%z<~M|DdIG!PS4P;RlebCV_(cXUd&is)6xz8l}2MSY~YedW@Hu-+!Lc8cpMNqezI-~;a?>bMes#n5D>nSYmxXVQGq4M4iOPKh%H`nD%}$M<e!Xg<itqv2ouDr$8JXrnj<;vvO;)c0Sijgok=ldxk5CfbR%XI+JcsxvPRk!-I|M+DRlRjj{)(LG?7?ECp)~I&ISO&*sb*l7=toIGcZ`?JWo0tLA|}Wj}o~xFJKuDk;-a?u=*3+AMV>Uf<)X;#Nc6f)v@7xHuqA;<k5ySu~?tH*kDQV$meKt0|C^S0ik}f*4UBtA1=<UD4JZ3?j`%)yGoZBzC^K+xTYZxNckF-y?n9K<*bWYRRh*SP0F-l%07m&rpcsXv^g0^#{B(H9%3MD6vDI?g`JLj0WkD%SQm5T{WXgBPl3)80%W4r7<HgPk(zE{UZARJSZfU0HOGsWA#7|t$Uo#26_X4ZA7tjSViDG&b4R?r&n;>>dT&umAeqJjerKtUA36Z>SQmZ%@6G>bX&zP1n?4T9{AxxtEC7)Wh&xysfM`xo$OIDPl;vm+PwJKdI%FWDGoxYu!vCXD_9s3p78u)aFWYAO)F)rkB(5FRz);#|=BBH_?Cj(z{?`7{IqB9tY6e4qv(bu#P%wqQ%$>nq90yvryy_~Sbp{jCPx{ui)PX%@zbD7hKzGZ+@4j4cD`unJpy}h>ZFBjfwKli19!H8&POwETFSmTsbwAy>HWE7j$01Nhd@m_XR`9Eh*4Yh|9-JGREJSFkmzhj_5f6Yptgh3`&n!$I{CI`0?I4k$xDr~XW{IZ;>oSOfEFjBZ&~*2a_p}-V>zsDVP_!}pz?%W1=KZUA0p40}k92zbu}LN5I8*r)V#g4YV+M9KTjHO@e{SJ%1j(x-@;zmNij^nvRyF6KqDT4!f(W1yjhT6dpl=eJ<<S_d1}He-I&k;m$GrqR8BnsmS3pp(j^|W;1N#!e>CUq&V4NAoM$7<&7$rNZugjY~#u05^s+rc9YxbNDnc`bGS0-cQc-}K{W^)$BGa9bY)Z>J2pqoSl9^e5{F&m;mM(p{+V#N*?5vDztcbHF}P{Rh%JhZ-)HZQQLz<JP13Ev}NT`Eu2@^tlN4+FQ`kTB~cSwGOwzQBRx%;6f8vo>2z1cur$A{!~IZokh+1xNs2O;<*BZpAk_2xhV^pU{kO;xa%R&?>9_cY|7>#cfME=P%l%>e&2wpeJ106W_PfjO4C8T9>U6xO{y5Obg+!8{7L2@nC-#`ql}fV&KreOI~GJ_5ja-$Rr*kZRPHMapj(b&tQ=DN1I6#U`>tlGei*r)7g%&v1MG*@o2u+<1?95Dqc^-;P1`Z?{tYzInA#0-vktfwoq7r)Q_k;RmiGw^bB+ahBC9u1)Zni^g%-zjAmlz*>L-Vsnq?xuDOH;of<S!NW&;W1ma|t7MR$|<`R_S9$;-srPDuD-Ig%<VR8gPef{oJ)im=~5&Wsbewdb^LWS7-*=Uw>zKEtr%%r{L?Tv~o)3=->DQG{Yov0CA^4#P^DiYtsENZaCP;Gx}5n8C;2|d3GmF~lK4A)OTzq=j-WC!3WvQR<!{RdF50f=ROrb5DBUNNOj_uW{<=o*}PSfi#6#AlA<7Tcm`Co}cB$D0(G%0roSs;ar~Pi}%GkO~e`4N0Ut-)4|e-1Us62kX_Pjps1s2F|{|8(H7537&8b1jcHU%$DcTCnai|EKrDpdw-(wMgot)u^Qa<nqeu6=a|EUZaq@e3M*15;DX*PGK8F??P`T4f~w{?DB^I0a0fUQKJMacmR9<14vji~YBXSqLW*lKQfAV`@;48Adjv2U?UE&9asgd+6BWc$c$xxOemYKTr4H=%XYA5=+Nm8=w+rtNtOEtL&XzspX;0+c2D>yy7KPqrSim;hvA4=)5|#(Vy-WERgv^{S5lmspg~ad8rTl^c<yf0sMvy0G&h7`H>Sz<Vk`H)MRbwVp>330XJAYkPXy(+r7%?l%d!YcO=`=PD2Tz~LcBQE!Cc^NWz*|)_Dii>~WuS8rs46jQ0&gc3qu0_IRDT5*8m@mHDbl#n59uB%vFH0wSs@<S4VJhRg5k;!wQ7L3+w-M1xp+jM<%^4c)j{fx?vTvB2<L*DDR`pdf%wHtzXXh$gRVmABeUkhL(t?1Be|=ajJG6!SVSJj6q28D&U2SGuCs6!Q$7rEW<`vGq?kNi7&J8>>cL=rGh2H`+jy24!H?;Ug-fJh?U2kvlPDCKNJnk&4u#R<gh<iA%y6raWP<VlZF2cj23`g2W=_{sF;);I7H?NWsqyC+wrtDBY459?w*+}@m!DAuCX$+6+FVqv67!(pJXTa|_Ci`X5KJNlG0q3X0{zldk-^2@P-mW-eA}CUk5xbv=?h=PepB(EXT)hnzyhfG5**q0Y`!_d=4$&wvllg*!c8@NHgnv3wD(x^?J!j0e>^N3l_(cfn*7eC)~RiW1?+%(j<Sx0>}oV<sM+;hW7PK+ZzZyqZjl94f5&gb9-7I&p!Mtd>Wwlp<7Sq^KZsB?NM=yvMRwBYzB0{g>Q~ja>gvBK9Uo9Egt1U-8=wV?o{n-_F7{jaLFAro+bqV5doqZrwvSkEV2|Lnzje#r8i|B|_1E%3gO-v^7^9hvWN#euCmNkC7_XE&0+Mp+RD2rT)kpi20EM0?6o8zrWw`&gs;S{Sgrg(OVDv{FVvJRI|8t7WCt<0KYS6HO$Rw~)DlCnv)$)BcoAagUf*k5AvRIhQ2}z|XwA<vMqF(riWHo@7RiT$afh?p+oqlY)fM*<j>~wxAxkP9Kpai+2e6{hmd(IjfAD6s!IWU5{-(|r2elujd9JA#ZkvK}tJUjDr53@zZrBDOFXx?r(;fbsT&mxk_Rk%XLv~G3_nnvqA1h0|;^i%BLwJC$J#|GD=@xv__b_gu7a1!JG@wcJ_*u;d`iZ6n-2`Rm(If}EX8nV)l)VSujfpt@|0Pv-_rnCyTN@MJygD&wiTdA9o*PR!{P0jlQ8@Ava&7OgH3_>uV`Y?EuShEIW3_?d&Y;LJJk?k#-bHN3zc4NtcNf5Pk&BrZJq<27UFNricb~+cdAT*j1f%AN5I-}!;m%iays<)kw7#({0IW!Qp2I2QdB=aj1RxZkLynquF;bhc3`ITIXgslk7$HNb44I<@`*mBAKoo+aSMj437Ng8xn2LqlD4A+RLjcc8*oSK}ma`AGWFS1R$B}Xq_QWQ2AsiqLl1XxLlBUU}rScaYDIs_v&^#Ulas3sPHxX@4v6N<{Rk500X@xsc^;_<g!bYL&GhX#x9Rgw>XccYiYub~gxce=6eh^T3cqV%CeVk4DXy7xLBx3cM!rcgTxSfKZ&r}l<@x&89B{z4VD;QD=E%ps!<F~t~05k+I{1w)SzoH6SZCQETxUOS=Q@u%b_G%G3bfK75wf2MltXyySmFdH-~`pKBO<Y_<4LTGHPyRg|o?5|G3@z*yetI-`}O<4L%_A#l((aR-(-?R=eG)D25VMX(SulV(^Uq#P(JK%|)Ad5cSH>r*>5w2s?+X^Eb^fudp{c}Z`x2KS3tqvn}Oh@DYzcG__&RL6A(SRF3L#K^)nxJ;rv1^^f0y~E#w;)_}AMk2cLebS<ZIXX@-h6<2M$lAI?4NThX3nT5fCN_wQ41vza~h(lA%YlsXT>ljedj_@y3UpAoiWN5I{NNNtas3l-V3h}M4?-qEzLAuh7iFJz;Y#~uHGDc{a{Cwqa_C=lt^3T>Cc7@1sejxu-rmkgaHx6xOy1#OPkAXeG3WM=!1dvLk%v<@&Qc^IYR`_aKe}OK*6<LFu$`-d&H#&jcFRfJi!CPAT;h7HjMd>H1xy1?xR9n@Jk6{CWI2c%;S)06m7FsF+p}cs)4QKO;NU?@>v0`kUpc>r)__DZ`h}CfjnBuvWPrz0SEe&f%$JXQNYPLfV6_DG5GkN(uJYE$QwJPbc6j$Z6sWB^*HsLOl?~?zCa52462YCIvn@H5sB^hgrcCoGqftc^~D34UF?bYh6U_*065Wx4rh0XXv}jmp)|!n6YWt;u9vXRlnZeSSb_`gT-BM_ug>6()){+ZKoWofk%IbRX`P$T3k7)^7E8AtN82LK3WWGKs+w(z7<XbT$wxbf4jDTkcX;49McWW2JcUJPcPIn|$U3Ra+A?6_h(T${P_RaXF^hl|A33MHNbWhdh&p;}DzvMrQ@3r8oM<LFBS=BJF!{Fy_5X$`m2VK$q3*V4%(Y5>0YcIlXai*0_l`oG2l&njDgfer_WPu&H_-$}3J%4%8l8H@&LUIPN|4-!ouriDBc?hGbpMhu1-1q`mc{~XVfmdf7j4|d9F`M=pvHNnyR7KR5-)}4MU@ETMy4hCV#$_9lG8m0FFT8f`*##Kyub=|2c+V(-fH08ODAI*bVT)Ds(50=gZ;LrhPm3~Wb@4oi?@_gn>w#%7iOO$E=WaDxo8T2J$+R%P#2w3GY)Y)-%MaQ62{xau|~4H_aUbw2P}rpBTJrz{x#Ba^c}$K^ha|P(@Da$ON5!U4~u}-{CXEk>QEyEgo{B;*q{}lNt95JOdKBXit`2_$UI8a#&3*Eq4macAMy6;PhL{I*oHBfOJw_($4(pE`G7&hg)(F9NTrC<DB!h&jOaK&;nQ1zi~#s{sGMG)%+E#EFcUJ|bKvwxvUqba6RS8a&2qFyW3VpLaLQqnl&Hj(JKt0#T)#2LtzU-or|rfK7M2oc#{g(CPk^F~!*3p?&b5ip_)>cLOi&jW3Lc2>vJZ!nu@RXdk3IZE`0}P5BhEQBaln&;-|a?s!Nz#3evZ#31yF;3t_A+?#N+1xZ1C1tppB&~&D@k+zE-MyeP`{xVfsUaOF>u*Ih{1e1zMdi5NdBmRQYOx8lKC^Lj=vdgz;Q%H$zKwv6(hF5xK$BykTK3epu;Q?`W6fQ+MNF+8rmennYCI#jr&vrjV#=k-+R8Lte=-A%4Z7CJLk4BBtwc{*(z#jDkP3k)9g*#wa#lBj=JvcFR$K-E<b64NN(mw3Bu3cYzRrhQgWJPB?_Ys*qME7pUKh5l*cu(;4r~CE79Yin$|8DK4}z^^$3?xDF!ZJo+vfZcM_*p)lke^m#oMZvHFNc26CbXS;L9#E1c;gOJ>uSb~KE1@=%StlD@Y4F1%B1{=@@dKe4MJ(C`tWhQxm4>Sk}!i@%IM;&n{QuBG5u%=TsCF=N1l*?dJI+%y&I6yw~{I3?x_-lIt_KqKInEtWYz(C&4!x|V%kcpKkfhFbkSz)UmNajXvl=Yds_&*z8lcpRTJ;Tj?yVHEKH|4-#T*gOdX;lC5H7GimhprzLuIkd-+L}j`{d#IfdtD?!xo4Fc^4}GJRH6@;X%^j_F%j>n*``{AyV-@y)R@-Gz#Kj}c6KTXtA&1fOq%g-j>dGJ|G<j989j@;l?u3np?h8wA9p9hgu_aBVCuq<Lk7pDBV)(grJoXy0ouEAE*=Y+LRda2k~#!w9F#XG9)&X*uWp3aDQc3v&Xy=rAD@|B|JDX~Wv~J~D}#(=e4-6h1jJ^yS3Hd|e?_~x%-Nm7b|=m3L6(rsCG%f9U5mJ9&IdmW8J*_RSkof-MGZdnue4!OIVz-JL_ZtX%a6Re#^xpba?b**qZ%~oKUV8=14a|Xiq#E^w9A#;Wrf+Q^s3CD7kR5YiDA)2*Xp^=e`#l9Xl`<4XjDY>08QNy&ip~<21VcQ-!9U|zhmKCccmbyFTFX(-~nB`dl9%aWMLcVFOSla^+8bIs4?24*oOwv_LmC{7#w2S@|hqUakk?f;G5cUC_biQ<7u@45V4;x;eiv1^F#**m|!RzRlxjJTL^mv)LIN@Pp7hjYB-H$dAuNGh*50PIftWHO~$IP=Kq>?FBxB^kQP?XHJHLtUo~oGi{U9Bo{1D6P%=|EK0}%Lj$S%{xN<!?_zGH}*HW5X6U}Dy4<?s+xYDY{oA3r|;_R8EvH+;2c)UZ7H}jVyfNHj(u^*dXJEX>NQOw2^_~itkBhk#~*o#}}2Wg={hII8fUdPbAZ)=22mo@(Rn{DlKZAJP}z+bUJ5Ixy(Q4;2Ch7hh2+<tLJSD<H7w$|%o63$O;MH!xp_rIxbU>=Z`)9hd)y(XN9`4?8^dW!w_8_^6`Gn^fKK*(=;GKyyKv^Bx>aonJqr>qGB(`j8RdUuSN;<L>7)nF`x-IX$p7Qcq>WfOW})0=+;TxAU=iTm{fUaHTv8s@|lCph)z(w>*zR21kC`jKb_)?)FHE0JsKfB|KafO@gi*gS{N(aIZbjEH}IiZ^3m(kcnX0j|d6%o@Y`=3c62_G`%sby#2G$#&1<N|gG#oY@>6(ya$rzIU$oqQ5s;v3n;)fdD1{$j5AU^Y|uVk6Psl1>7w)c#Z@HrH<dZR*TF3<cWdthPZUglxf@D$(GQK2liXvEneHfUKWY>))EYxm62YLn`dBd$96m4S`BXvQv4P+Zq-wDN)qif!pAerd@0rNoyg;DBxNvB#b5Q)rVRk)_sJb2>udOhwlJBeOBDiJ;!wQcT?Rr4mt*?h_kFm`oC8Vem`Ap0YVwDaG~$v(=T%UCTw<uIl|v<<hB6!JDMelZ_-0aEOKNrl_}Gx#x{iJs-9!clW#xwelaSp-BZ586s#tGaGK8fudTBD=-(-^7MKB4(ihrwPAA-L$8lY6d%ff?&<Ii-$>~|m+;~Q1KW|F?v^YeMVp`BEY=n{~sI7p}tev*Zxme!~zHKv_y+V*<=<sNU7nP-XpgYU%sZyGlBqN>^^dX}Ul8s^+c&yaH-ibAv_Q3E$r^60l$rQ!nF@SCa!!E1giZrgHCIVpFE08gKB7lb`Za+pnykBE3h&r#uYos&=M3mc1Y&~$`6y#f+aJ4tkfRu<Na28CPDI&nJGBd^yPs>^eja$hJ?!=ddK1~pEDz=w~+K)m+dsMA5!6a<>sE(6*GEWEWXi}hRfvc2bL+?1=4uG+icjfa2NyIY#|x$&*GPQx1-zbk=JgK3Zf9;*~6`J3B{&GYpeh8h*}_81zi5#NgjZfC$CCpbQ~AmZbPOx)c>^Y#vJwQxn+(c9IdjAW8(-ni}!oxeJtEmwdo?Dj)bf$<p`VwTQiJVz2b)C$9Lx}@S!H3~LINxHz2)F-<`Q5Do6e{6G$EBo?J0C$Ri)+!m|A@sp}rzC7CpBgj7zjcW=gGb2PIdD#*`O(yKxD|QiX=0@<H3!klSXK~*3mjFY;dMCU0R8$DHocK!+Q5%5r+DAHL{XxdOtgK*?dPP9K`$oyQ7^%Bm-kF_cVj<3sq7B70Z5hv3GHc>OKkbomD(BmgGk_4564ddC<*_Q?-*}JWHNU#6_Tbt3GI^@q}2{9TAg#@JFEmY!)ZU*_+z#RE#v!|=PjMidw3<ALlKb%$|;2ksK`l>!bLN#+gq2Rmn+1a-9IBMAE9~%@$x;sP7s<2D2jNy6%uNw7%2XVsS{*R8t=p1l2sPIVrJ$Q(X$TU%yUw3CypnEwE`2MJ3REk@zhKUL{g;{um*X2I1Wa+$6;!$piXV<^u}v(7@12SZS7hKne2yzM46=rLr&<KME!t_{4f#CCjEWIJlL?B!AC$8cxj|n`rDa|(#ifx7Z(A{22!R!ij5nOwj>L9@0l?D)d*J|J~3%E1wh`KFi_di^T|4MPr3i;(ZfY{G_6g9vB&z6fB{rIWWaNUfAoJ-n}B7l@m75Rb(*>4w~z%ihS^vHQY(DYn^tDJC5YKuFC-A*#wvo06NymEEz<$ss0C<(u?LI&iUgWH+4CT!P0<c)0?2qLRlwqy0ca5&Fj_fEl*xLxu)~O15`oW3#~}s7dDj#b40V6RMoQ7kf-6Lj!S58F8)UX9nA)EyAJKv<S-X4?-lxP6Y%RHqF3ppa0nT$ptkFQbcoW7gN$RdKM?xn-7N1$2K=HR~VsuC&%$BBv3g1(Im53G022_TBBaT@U39lKEE>InEJCm=6zSnsk_xM%JbrBE}*|fzK7Ve4s2%{JZ{%-xAXMuRi5MWD&VcPyG!!AyG@y*o#x2PpL@0A|T|8BZT%MyTI;oSV~30u;aZ0ZR8>%L^j3$wZT0Ac>t1SW_FOt3E=ow4KEMCRMCFH9Suv!{2ks1Z%8)O32&ContLUQx}$go1y*HbcTGemOC_(S1QFt)a}H6H^`mXjD%G7gS?Z6h^_$<3B7Rz@5tI=}+K8v*Xjz#t8Skuk@vN5~fp#E~s{06ynZiNU-Wi;9pBTb<YFwNxZ1U=Q!M&)_lA|kRjS)DHciK<#qg&b4xKc$nvtUnOHje#EdHCg}Lfw2xW}VTV(rlJQs19V~^j{A3IUyfl+R7ud&0cU?IxBU&M2a$e$ZkbGXz&{{~%7O%nro?8a5qiMRy%=nbe%p`zs%B{kG=rAP&kk#S%BbXceBIRbFe0e}IUv7QPx2kFVzZh%+hjxe%i?PK=u>NW$Vd1O_&3C@i990W42)((U+_jzm5Rgm!WS&wBI3oQc?nJl~Kw}y`h9FF9PKPSdK5G0`7$-+9v?KR!asER;TIz0oSYT6Xz6sN7TiI79fp*G1sk69CQUI~3%sd(Po#fIh~&DVgfcXM2!tefi|1ITXKTy$UswmA(Vf2|ZN{5a6L=g4`!on{-Shv5QXovP1p+GpCuvEtck9`k|09vvH*G*Y9@@3A_-D%ZcyqqQc|7gePVonk9|KacbsjN_{6l2Dt(PloDQil{p}8lcxX2c|+^(Th0mUwKcl1*{i}KLdyZtVxl|++pbZ9AQP2W=d53G{VRFif#fTU#4m_?cWmh*vZRaiN-OCU+EYGq!@?Tye0dxi=-7QBm}m4<_h!!HoEn+jpc!0fs>{(f$sMKvQFM#=vR@2un;rugs8hO9upVZZ_%GAg~Q^SkqE4}?(V!KQ9j}sJ^Nrp#0LH1gLQg7Bh0hRnA=M7{fHvH(=~?cd2t$7`oGxjbgrCtJrL~@Bef3If%7HV9_bjf?oe5l@;+TE;LuPdiG?tmT+&)0yON#olJB<^onh^<1Pxf)+A&$C+fnLQ)rC(^L3@I@)&ERtjm+vE!2z@0eU0wfal0lyVPOpBU8kLwIl^@w57@@Wdb6H+EW2ohp+{c6M<<hjG!CV{0w1rB?f7fjjf(4N$`OhvFy?S8V-jwPZUO}k&w!A5A$N{bOe><r)Cw7alTnTdO1CUw(JK@42VyTan`vj=uMu&-mi+KF?Y3?KPx`8g$o|KZsEwT$a83nU!31v-2%xqNM)SQ@Z!8KnjkQY6dXs#eFeIh`o!mNi+T>F21kb%h4hfERA-#qaMC&+17UZA0$&zE<h1LvwMVfjSNz@u2KA<dNg(GrS)RdV3tzo?rECgkOm*{)Ta5cHI_5aT0rv<+g*y_uRGH9dAmrC@W*BB6W&T;P5ND`ez-Em!{UPWklC4O^(1BiqwOa_wUC#1&iq)>@^EpNLG!$-p*|2CC1UWVCDpe)L<hvC|Evy!G|3GcB?*5T;+eKwD^nWzxRrYyU)w!^g<xB$c^PH^g4>Hs&izY_NVJju9bmaM2lLtPxXpe!+PqNa=#1p-*J)v8q*!6-4uDsAn2*?Yw_LMERrJSjFb;4dV}4D|~)xa!#f25wrkOoWGt98mhhgH;?pQm0jh5Bd)PN5ntT=y=BHv^AX;(d0C8SSjk)eaA<fGknS?KYMr}!3;Vwg?7PzhRYu|{X`@!wd*u+weKgei*Dtke!4Dlh;o8koad0Sw9#j{SzTx^8H0@Oq;z7=G3}o^2GE($Dz`@?9)roa2rzCR$#x9HSNj`Dzm#fnjwb<R=t6t4Y!oa#`N@<t-N_S*D+UaGRm-Ts&~VvX=nec@YKR9kU24`g=0pO9xjf+JJA`yH8P-NhiHm=L9@DXBh9`I9h<4^+YgJNo%D*HXPC?H1Tm~^ffa=y1T(E0f%6hYD5_=WMV4Krkij;1Uvh;=<LRN%xelgrvuUQ1c6H`Zd>X5TT>SWB|24Tt1g7S4LqWIR(Jy_SAXWoo))5!Ky@?I9}Ul?t<x)V*^tm9t>EF{`7&}RABTp+?jRi4QuRpDp-8J?`k?<5X6{|{^LSjP+^LE(cFkMO%wbKoRlYEgKBQR|JX_M*ve-<Hz7`h#UCfs=xsEChootQ)mrh!G|kdk7q}+>c%Gb_=?es)XZ}O-=O2tK(3HJh!Ggj(@8DA|}&AR0MeG%&Ww;&p*0~Kq>(lOuBz^TWn@Y8raTVHEErbnPJGrmU?T@<lvTdnIVo@CqPZ?_52+D?4l|<O&6NUC1IyE2kI@{i#yclk?w!f+`FO`$9s4XLM)j;ou-+E=2F9LrrP~@`8K>mmv`6G5|_tagt{BU_BqU`mfk!sbm_Jw1zuK>#NHyZZ&6siQ|zD7jZfO~=t2^;4q-9~(EqG;#r*KDC->|-A;;Adw@7w`q`kVdZEbsq?c6EULw4vc-HZ`Zm?sJ-F!@T^(CiNTr+TXG2QLV`!J~J2gqkKD1xsq1LPi%VJR79}R4I{-pBy*D=iXC?i#?d5i31Z0jiTVnc~U;#rB~YOBhzgZ$GYGn^vRwU3i-va3g3SqR&sm)Lo5>jeRI-=jld)Cy8XuW_s>ax0VF@q(xe-t3+X9MO0R?me4#3JtlnNiFQIpK$9DJ=;rxxgeHR1^ANtXn_<r))<%+^MzK4tXTE<a0gbOZk0P)DUg~y&i<$aAn)||em>-+3FXd<FgO;O}^vwKVH<g&=-^kd>Ut^PK#1df08*m35tCJDY>+WT(zA^Ul{t$;}W^S50-5Z>fPmv1rK;9llgH{~SPGv8oUAbzBV0$LC~HA~=f#yK#|P&2HDkXvddD`vu~Dz2)kD*ERF=|OzQG?9#J?YZCO+YR&s;{-6|!NErc2Z6t0_@ld5_Lfp)OUAzIM(G)5n1vXA0WSkM14jeZgrQU_%~FTcQ9-5nVQ5%)u1iyg?cBngh>mE+^}enfc5S^wGKr`i4~3vdje7)+CqTGjTtStto~vunMhPyv<))5QskhZF`?{BZalD}A$2AoSci;8pXO)+YX6(BaDk6dzz}*aEx(_g}rJHdv*e3uQkig>BQt4CnNp4d5a$h7w;pie+RUcVpp6>+>(HUkd61YFRZXPxAFucNWJYjX-xeFG8Mteay_mRmju73Z)OGEhz6)90IzyPPXmfas%ELatQAYPk`&X;nVVH2^U^F!A<@4jo@y1kzA)SOOD#DA;vhhRQ7qx<NnPerQZl<LtGBii-tnp~re@eu+<=|%1mCO&<7EY25Nsv9hO#<WE*tn}<C6Nkf9%9Sg&8J_d6C%1d)e*HM|R;K-?`ZCO>>Si@xnoLC`yIOW}T@;$-i(>tTqvl>+FW~j4eY?6J^A}cjwaj{Pe<UZ|@4qg);~}~YV~Plb@feDTY@Z_#b2SX*sc5notJ`-$Ne~5j=~NuC>Jfg3E|MR|l$a5yD}`R8aI9>RB%OrKPG?W|5tXEFE~E`oKa^Trx~<B~Th#(Z`vZP1iKOAr-m)90ekx0TA70)yf&@qJ!>GKn#K;-k8P#pOCpnzim$$cnoD||qx0ieDjQ#<~N{S(;5_1Jb;za~iAS=V43Xmj)`nx}dAE#ZF`)&OyouXata<i?bj&+a5?e<9rAM|&xDtvqpiKJt!n~^nE7^DtzfJ_Bd58{9zkn;CO`I&Wem7u4JAD`lA{)p4$2)ci+(8Rnd5J>zuAkLFWB+_-#wm*@PK_WHn#+9QdnLee@i^)9T=ySW4C@e`(Eb%eo<7;JYL{8Fq`a}#lUgSu2#%&ToqI|bFvs_qdDJlb+wsln2f#%c7Km!d@Yye!iV3N9K-*mf2Wb$Z89kr71uPB!3D+-QGe}e57M-WK_c#%FaeD_Iy2qXbM1wC|)VOWN)R4QlnTI{tfo~uCuSX*cUmd93~EOgl7fDe`&e0!D8IxC&p<*IcYIkn(h@wiAx70Ye%wVJ{5tk6NorvMB15JNF&G|bjQ1gvE=+Y1^R7&C9MQV@9)1I(6zLk}%Hg*y#K1|}5=kTkLhK>|}I88h^tM5Bri#1WCU3M)i<qtGLntk5Wir6@9mNYaG*tPezC5FA611D-ZGG9fVT&K^IHC89o%_<cU3=?i(*{yNsouKi|HqC=C~I*YYTXE@7Q>vYDQ*4w7DhB<4wjKdgPooQU|ww!fYrn#)^HZEIjIon};HLPuRvzfj*XE$pZr*T))R$uMfF1wf8?#+19?A6<~H{&dKGtQaQId4{LT-IUdxQn~3+jNJs4c|{O@0}whaHloA+1zP*v-d5=8h4q^_-0!78xtLx5m>|I_sICbWSzCW8T$<o5w|F+&kpD!@Z-2+1H6DODlu017udb%%99GHcILAMD?|k@<cs~u-j!CN#=5ONqF0D-L_J0*(&V{Q4_K@iAp{mGaFD?T?lVLSA2<sq-Q&RW1^AY7HA)p-RV2c`^8Lw0$@eG6?-Y(k+}kv+>onO1rrd<fHmz-3z1pqWJB)$XdvD?tXAmQmq#4^;&Th8znGwN6N<0L0QsLi75{4X->}t-xN0UE!occ9A7&^MFu!;z&gQm)nnk?k66G8v>=pKv1DW=+Xae>jTmOn%Dy6WG@uuQwOt7HXwl&4*glZ4~=BrQSGNlH$io#_|((MpD5DTbiUM;e*Pi*nye<+v^-^z<kCyO+{`NxV47@&L~C>sNNEBn|Tz{)tHa|Ep=W>lSA?>$XbBxurUDeQB;!n90ywL5(GcVP1Mb5E+&`tWu?qKWPj-r!>3xCS8@y0Ko;*1_~0;p~Fs$lI3}GG=(Xx9pgOn&h@s*lX^Hl%W8DgC(aFNJxR%u^r@*Fm7}Y8_4~_3`8s?2)USf7yM7*_$VHzDx1XtF@*JEh<zXAU6e}#TQb~lfN6N8h%s1>~(~(M1ZL!C**42d-o}!%2IIio1=Eg*a#|VwA|HDMeV(d0w%|B3NnE2RS{|yl%HXNj*L`6|6gq31sUY?KRN40Bl_i|YsrqRW^e?CcAc0i8J0smI`q4)_u_<~3!dR^a(lygG1C_<~7Ed?NahibLbv2?7xf6;MI$NXA1IboonffhG}DhCAxLMm`bPDPSG!w*S@AM)P|2Qcy9sa}Wx=^B^2**)Eg+Z!^1Pz>X6#bT|3F;>ZUPS+LJ7dw?$=cn=mBr7cyj7bjVILYBM2F>I4@YI~3+A-YO4QefxF_D6?&U-?f#kd$8qJDk8PL;XUo-3%!@9C;MvkWmjR_5{0t|MtBrD9JWk%ba^%l&*Gzo??Hi@K*L-O5Gz6)g&cU$PWIPLo9X6B3D3(JF;~f9WU`#^k2jGu52a9CeZGMP=EuxJd#-kFeuaU{_{%x>q^><dg2+dnO!`qdn5A+(jz+WaVJGN^4uE-N8S3>*R#2rI%vlr?^M8#HSbmKcr%lzLt2<r$Qg{P#&Ue4Bt@5qM^_ACmyY<mr`g7QM#h29#80k{<7TX08c2$g{qL2Q;2zq@|B}N7#;Ztvrv-1ko+mEY(^0g`Bo{;VM>BxwW}{n#u{f6wL$1bg+ifH%UItsm()27C1KB`%W4_xoM(r#&kaUcQGyBCau|2O<qR+`%P{6FOz6Pc4Vx<}K!G&=<>`G+7?y14B}GuAnFd%G2C~6vm9nuxL9oU)TObdjO>uLGlwjEDI@Oz9+diO|Wf?75?7c9qPh#T&@?}MVH8!Ks;IvF<u*KZHSMwuK6n&&EZh(}0!$C@vARTnit1w74SK~JCLDE8rL=mG^(1&(4Y{rrwO0(<QKc7*==bO_bKj4W!0V|j1S|LI4%XckH_64ZKyOit;l3G?y-sM!w(xTed>j}wv;<|W|^!(&`33&qal(F(96i(%Tn_$O&F&e@-8<q!^PBKfpp0KPDB72u$my<YQSIXp1l(;?lN5K)`1%eo)6v|P!07&(n!}r1-^eYICsOreqkdM?*$RbOy^Zk?8obPkK&-wHJPjqZ-Iyz@$x{S7-@|1>#&Uh+oU}S6=8cxg5p2B2U^C**zkB*EH1rQLDNr9oK&?C}QXr4j;kx)pc$}})&n}LDB$R?n{1dM^!WDE@)CML5tn1FQ#$7Qr`!2yS{7@KB;3?Pi*)@5WI@Zkj-x-G*<fP{_&K4f5EXkfC<1Q@8`Z5NrgiUX#1cI8+^n3Pl*nMjcZ7MGLO7OfULh~R>iS0qsS3a;3_^j1!EwN5jwZk3}$J9KKelGUv;C-t(+Dmlg6Ex9hX<hl^q?ge8PAz3c>m#%nC&qxH4D7`2kzN{oIaW3{LJq9Z*2uVt<wp=p-4Oo<}53G{iuo5-l@1+7-8+acQjbM6|de^Qz(!P`4{>!6ah{6|R*IBEWU&?92wK~<<I=0nb8mA&Sq?UNT^_E-)R3#+$ZAk(`QsUrvIFyp-1ATIc7bSN`G<i%&9*;ULkqA^yNj;S3g(4N31W|?^(BoFqC}hdWAHQ1iQYHTHl*yAk*4*^JrcBCRZtFn~;)sM)6{70#ozD|`iIJ$~Ee^l+l+Ro7uUsnm7g|16{aRbGzqq(1|HWl#xN5HPb6^I*_~;nnfsqU7@Sq1Q%N+RDWz1s1=}zm6U7%go7n^Ks-A4uq4-ChHBQQ)r0Sldj1vJc{VXFqaEr7vjBhVrOA7Zeq)o=zaP8b2-989o*0Ui8?9BKe<I5Iv)d~7m2vg;4=@W5z%BLb7LQu=zwiCX;zwW!v8ltY3ip$a#Jp9+y;=cLt<oG6MT9Q5K)k?$K#np%QXdrC;zp`dWr6^ufiP85oTD&3#>#^r+I0!0<StQRB{BcbHK9fc?xL}j$=#t-n2m-~d{Pvj-y_5-x6Uj8H`q*FmrtJ1}HYU%z#oDlr4s>(q>{G-IUfA(0VF41#%q0;a`104J?IpD#vG_X{#tVo4~MZDZ{fTd+JZiaTj2rM?p7>Qcy8yKz&(E-&Oc=|?*vlMj7U6s+2)jLfd#i5)yA&UFSw}&oNhT0R1>PnW07#Jhd;LPXzKI=ned~UNIWoz}v>av0w8RreZE=xL{t6++~A*=wbwpOf=S*&?T+8LX1iz}IeLkgmDw6CC2lpq{e_)+C}@h+az{iBPX?~;}x5heun(a1a3T6{4lA-Q88HAaH54)!E5Tv{XPSUMGaN0MaJa0bh+qnz}}9%Mvg%V>-hQmt&<8Ir>=d|hi?8N-i;qC68ERJ(2kXEtQ{aTja6#GKCM3JIL+>l9a<eJACv(+fk1u#Mkvi=y-joWrOT7AwMJ1OOBi0D~|9BtS?el1PMd@lX|hRAft%$xr2@*eFR;G^Y?^MwtPD0T37n0t5i2qfKaqC}N?4Tu{Z`7&?$X?F_J2TP~}tUvlT=Vc<@#G>Z%EmOz@=pw@U^%{8lhDozc=hlQ0I|I^2J^6za1wRrJ{(ob1bzG&(wF#5>!%w8hacxPH;cjRUtg*@Ev(1bQ9irX?WY(ktaN4}7TXvC1%-dh$o*SnK!zD9DJ!Jf0=X$y>EM9A7a&?l$oIw2~=3Wx*Q2_r}{Ot1BAh_&j#e)KTVU5bz58Hm^-aLGF?YX^p%Jj4?gllAcG#@fEhLHIl76yZn$!UdWbcS}MJR2Cp<lO!w;Y$Lpl@_q9zCdLLepvzb24S)@oa&@IIGhvJZQLFh|93?^^lr)q@VS@RN0@<h2=AW%}K8Px{?j1R5uB~$!(<TdM=BY_}g;mfMm9R!gviw_f(CgCW#D`)$UGa}1!TXm>fOag`N(wF9DilowGfEs5xo(GZ0dXj+ARiM*;kfyPbw}o>L6x2HlD)Ob=|seQNtNrF0x?!IO<TzB0M-})u@dw;YbJ==FBVs^JPycf%J5XEGv?(HQ`r0J*~Ui2m-b}!jT8?DZna{m`y*wsInAWXlC8sE&f!^|<~er@V>?^3ZQrZ}Ill%_FK19CK0OtJpOdl;VYwbgt_h-akoK{Ha8}AvlNma6jg17BI?7DycojWL-eTFl0H*J_`C}&^pzxN6{Y`U#st#IhGm4kNukVyR(gheOIvFLm7`SK)J*flV*$Bkz7)W>WQYsrWJEq$c?qVOZ4MU;G9Zg90vb?bB3~JqHcVuUy!~LCD!#WbNxQpbbv08|~!uzQtbK%P8ivX!U@vfc@x_pN~h2#tK<dImyWQ=yoY=qAvIjxcom@Hv>@pkCsKhy-P!ytzA125G|ccLN~(LO<0aOa5JTZfkbR76v57Rcc0n(J?IJFBqdB#iHClBgWJkeSg0h3i5{KxRbe6-*hix#dspo<1XRXcv8GZIqfokZ4Q>YBH1wpNP9m@^Yj<B#9NV7{VFiRlFE-HUfA2QNZ{hp;Sw{xIn^O!t@jHV{N+Bc>&xyC1_<T&x;DBrg#)rC4rhcTaCWZ^=bv8mtU~F8EFQ@b6t1C>x}ZaEr!$8+PZOsh9ryUtOaS2JkLDeoZ_#DZxUMh{~TuD#s7zuUq55zNAu>)yWu`y`C_zgIdH52mIBNFfN<t%Y(w0(Uf}_ga<m$3tLHl^_({0I&KVAo3EdU|F@RX?MilIVvrL|6OIUOP`GXzphf;<|a}?6&6G%lE3$ujV5Y{qSnxoarMx@>gS}!-d;IS)cljkJrL-vVJ$EYN#;LO@IOs;&DPVy;uW|{L3G1EYjYEbxdt4c}_$B}fR&6|VlKQ9QWdPBTwqRGMlWN6U$-t}!>v}iW%d|XSXg+U%2TDw>m3h4R81vCw3&hM^8kAi-faBIG%B49>omOixDVK2kyI7P^W*=1kpiw%H$!zE4WsxFBe19aUaz<8;`+7&Iv_K$RlwMWFw6F-eatTJJ6W~C@i9S@uV>1Nb!e2_p9SO((^$uJJGT@E8sAsXw<U^d~Z9(Guyk<}p#eaCh@=9fCj)I-1yo>U+cvw*TyV1ft+qpF0$x(<{&;WMRY1OmdBK*&6p)=_a*o~y)Yn#Fj@8l6z&>H}qyQ3g`}M#8<R>NPi+tj+l|CouuY`@ID3^^U}&A9Q4>@gcw%dNW=6F#L-dRXJf+p%R2Eb|{MK=B7q-i5k-1qny+~PeW?haIa2LMR7lU`z)HcirT=9Ff==u5Q+eSq4Fk;GtFZ6#0=K$AQ}iFeu$b~(A1``<RaPCYN2&`i}p#9)_}2){#|o%p=bakdD>}46zzAyr;_^l_Ft<NUV-}KlpFZ68f=oyM^{F#y~8+J$*F16**{1NMBQfp3Z8v@i0+I7KA1+TeQK;AMA$K+ieC=!5}?t!+yQAPQjw165uu9xL!W>KcdN8GN~+Nejacx8{h4D+YKVx!r41=yx&W@V{R55*oHj-h+=W!7P8WoT8v1mU`A|~ZZ12E%5ir_IFT>TY6)cCWbG@L(1Xz<Pdu9%g6|ztb*`88K;g{yFEb=pkY0V3&kBeVaq2>DY?BKzNegE_1f)<+@0YccEXb{*9DBPJam_fK<?~}6Cp?o+{$exb@JtQRSfiJKTP6a_|*i?gB)pX!}gf?wQq?;tx`WTKWSJu!eaj}|lG7+F`&K;u{C*d$;gUXAb8V=ePcLM~Y1sg-``!ZqTZG#x}Uy-E4V6$?!L0uc=m$Yz2ynG4F+b;`5MGps!dTfLMb?8pMmEc;W&;_mxap*H?5+OA(c1E39O7Ej=5=0sV=>|qDUkW}$JXG>f)exP}x5K8~%*MF0fq}A=phL-rP4rh7{ILB1jfbSD`<(3lu)YAbf>`m##e8TjmdRc|dVurP*eyn02~+*+!!|xp$x4^kQUXwHqqM@V^P3wSOUV+Ei_7cOeW}#6wSMAi*&h8X&6?Lpzq}L%7;46>v}1j8cTcHz8Xw9G@y;nzcD{HBx|4dQ$KPWrl0wL7<|HZF!%{3<F@~-e+q8#lt=$PX(O4xw$9pNOO%R`!ac4EUlP+F4(llw{6AgX*rjxjdD6#r#B`mQ5KZUFp=X=LTHeVi5F-9pB%9GorDWM-w(-NU-Gx#|fdR_N7jCg@H4%f=%8kdwOD1<cFEV-Cb8>4CLas`nTfLMv2u^WabQj1r#kAF2_<S`p91~@Upt74!gfNV*KF90msX#+ci-(B$~2c!{#1T=-I1jOKx2OqV(b7`e&wkXbWf=0yhjYv{ZtvvTfQG_mldjOy&i;bu5fyK&<55gW6O-yFoE3?V4F-v=ESoGWU`qcy7CtTQw00dBRNfIR&;u9`yjc7t0ESiYk%0Vl@MKx-tP0wUAHe04Mz8AElB_WUox94^x{MvO1m{Oea0usE1=4Psdj+DjNtP9E*KGKBI(d`awiHegQ)ZL|MR>H6aDP%ZAcVlmP69L_?DfY{z7uJXxQok*JIBN?~w|HlL2YnIp&9;s4<91vpyL1vaBUg4!M2*~Wp*@}cExzn#lRw2K0^>4@@LsTL+NP&;MaiGTGLS8Tgy9e3kTM8Vs+I*hPtWfq95>qg`K*G<88}9ka({l34=D3Hr*q}#l*5-PKQIbJTtvat%8B5bNl$`}a=)6?@FZ_Q4?t|TLlD_qJYw%^s_ECUbY#huSSKha{~}FPE{Uxt5&~cjmP9K3-vYj#SJRsAvQTwPp(yD<Xsn6C>+L@>Iydi@noU#>BC&*=pxD@<PCIP-`4Jux-E=nW*oG>QCNeVE=iM?-t70=QEhpxQKfu{{d_7MqSW2QP)v#heR_2LXBdj8kgW~#b#li}C=(#Z+M&o&+%)_r!Pn;;VZ#q(cJj5&=4b*2x&zXOi$du)8@lSXeq~fdTI+oTRfIk-lTf8Gg+mB?}I*Bn^4;t;QdcWqd-*~l$=?npGq`HPM0CYR8Z@1sgl*$zlsaQ6S@fpe0*3>z$V=nykNvdkA#a0C_-r51eOwlij3@;fQ#S}cr&|!@f`==M%cc}y30K{ubOqpkc6Q~9HL+YuRK%wnvZg@0Ya*2o0kPPf0X!24&=&~Y@gJ4dek7yi<wDWdK_WS4>#P&p$<wKu*`U**OW<QM&+%tt}Z2*<lLcuE|T^G2+IWQiu_5$~H*xj;1NlBNUd0fSyl?cz+;V3=bBq^`6EJ+r_HA4#mO16c}GXIXj$Z|5MgbIY5jNk<dSzejV<+^f(&u(6rVC9ANE2Q$0QoA{By#3#}`xl3(9_J?{$>i$tHF7bWEb_Bfw*Jp@N5pc>oEQsp{IaEZse{g?eLYe68s&E2`??iVw1={Xt6|Q1-pnNAp>Ta5UvG|gD&A8{xm97kvV;JvA<7F=LdjOV<c^<e2{+x3phieX&=k4K5vx0<N^%mExpJA4DnUZS@D#PU8`i6waBVzY9x~z}Op;!k$_{bO#}J87#BOX?244(+5GKT$r3i?ehihU8MNq=)6>uRg?_@q!7VTE}5K3g(&xs43x2FTo-h~dK(;XB6%sCPBY>fLM&Ebxw`ct^xJVT5T(3Uf4YF4sC1_HXNOcA-jnpAObo05f`p1b|`S9z`ABZLk9tB^FDwq_trhs1P)I}Vw5la!8un6BtyO%)Bim|^Dtm&81lb~2^j4|tjAADdS4fLTveD^k!6QYj}XE``RSjENDY4=b3RS29V_zAQYDVa+Z%3A@Rfk@|!)$Y0F9+H8TPD}-kk_M$@Em8d~OU^L0rRIbIweT|wdW_}0$il%pbnj7ROLO@3{1FqP9=+$iln#MdiVEvYn2vVZK)nB^F89t%^oLsi<2r<~)&na!)<XVt(0ADMg3X5MKpt2ESe!g`e-SR*T30wl{C5JX0ZYyTKXdHBjrheI75YK#UMeQM#sccuDwEv-rr+Abf9YHP?FTohjB5*WF3Xlw?uK28ikf0nKNeX@-rhF~s!osGE_LYnQ9HdjLxaEm;5=r*>IA4!H%6ydLmlprz-FWCOLbx_`9Yr+~(tlmUPs2m!O7m%{hv8bc@ZPLO3<&1P=bz8$BiG1g133Pa808=!g;3{2AMEZNCs%MTKzABynti#ES{kra)BkzrWa6N8zssSzGx8K+4BYuLTb!a*GFtZtRocUKoW@t;wC5&82}prbV?E;Gdb<!T8sEep=o!U7tiH<XmHuW#T0J31mavDYwXb>9(S-Hhc7b6k_ftKt_ArGk^%3T-EBdk6B<e~I<!XIb0(J)<uIfpuoKH?m2dh;VH7oifrBl<8iYKX-tsNvSl<BAUw?tO@E|>`Zmgw%oIGh%-&EWVTeNkheNB_O!nWw8GQ@{)yD@9F8ybztVC>isW?Xy790yI1Y0GWpKH8CK(Zh9!aKc6nCG+WK$_XRWB<XNA3GK|jq?^nblU2+)votYF&>m6<Aw9l5a)4EZ)-pB9*wm!hURDevE1rB6IL*RQ{QSb4Mjr|3O=qDm?e2PFnDDvKVV19Qww>qI(ZSM5Y29=UWcv`{$AOFRo(^(^YnISI#S5n?=5D!x*M@vRH)MBIZF>hn%Dw9P4MFo`jjm#zkM}|mypzbfj_+p&26x~a0sG9$B%>_N6vQY!oPMj#Vg9v;J8o_PAe|)})*8*bF$wbm><Yo1iIILlGrnE$t0zH)Y>V?08Abj>qeh{9h$9R?8dOe%MwT`^&BNKNt!1dk4pL-f{?>WW|49-DM(~II{4Sh+xr@RGm`U0WAGC=7|<ay2V7lBqoAOMB}z<s&@^%OSL6ErshvtTQPR`<c-$MRn!Dwupweu*Y1xf;64KSovTWH6&&?VBK)1W=Ine00k(G$^z{VcbrS>ix%l=8br=<)Y}Dlnb3$lVtrH!w*O2GCC>}4H;OGO|$+O$L_Gl;IkmZAF31LZ6O{S;L-6Zx}-{(NWS5sSQ{}L{Es^wj7OOsRdoU@8Jv8p_gAMFo_X0>(X+^|#jGyhV`bwZ=d!Vy-fnnT5aI9rj~EO#-CjE5KkrTL9XI1f&yaiHH_^Sl^u`sXg^vO*GDuBWw@pKq-GPf-&{(HcovAGiMRmH&k)pBBqi46?o?eSjZ7qw-AYLO=8UGqnA|*^vUj|zX6%TqpD)&zxkmM<WQ}lQ(Bf59hI{Xq2VUORV9MMCz4_4s&sKJAm59-0IEFt)?Q}1n-{vPEYpM^!}S49X0#5SwCBD!K=f!M1=Cx=G+8#K57#B=}`!OCUK0Xv66nJdh1IjLycc`q)@l&)I+9a-6eg_u>s6f|Fjys11dViZwnPo<{wF(tt%h44RN<vCzog-ly+2`dv*#p$e-0>eW-p#bli>+4W8Z9Ra2+EE?X2h_9x2p#uQgSl~gWF_!?bUkjF-n>GVf`Q`O@yCH0j$WDX2PRrgq`xbrFiVjZLi^Mc@tSiSnLW<^$E(43d38y*Q>KY^*@Gl&XV2fZ^z?bzu6@78PgZq}X3bne04(T|d1yIpk0>-;sW`#$c95_ARzl73%6`oP?d+IUPI(;6H+YF#{Owg?xEN6S)Uf&W&G?DlJ;Wdlhm#^q8d?dwm`=P*@~z`0p^E3)QH1D`l7p_PugD}yC;AbH5;n!(nOX*k!qx+EBgsa#gpr^wl6PE{`!vH*#*sD_=E`iRMlYC#&OxvXBGA)OW43EiK%DUvusE&WYAn~mV_U8jAbiYS86<BoEb_7P>bvMbH-+#lp)(h|m<4<4h24iKD?_t-vT5L&%}uyPKdH&o?g&T61@Ud0!17srkrCYS3@KD7O$qC)yxg1Pzs6=RGnH^V?L8m8m_@z;9)YaEydbI4ouYmNv%nc<*S6x^8gkeH|6vmYG`W)LR7b<DqC|GUy&Nv&>nZp6r%Qy8{9UytC0Ht~O?hJ1ip4LL99XGkkt!vgYy0+|i7!eqZ4eQ1HQ0>c7kACB@XW%~Ic)f-)w_#snKW^!NZi((5KRt~>tqlebz>ak+f2VsH}}-+Zk!$U<(dA3r8*RyjR@E4!c63ivW{y^V<9>f>w*f!z>p5dam@K@2U$i{Jvx_Wn(_hl5uaG}<8&dFM!Wdi`}=Rlu)VG43|eJOcjX}^TB5k@Ivon)9hSogW*JyE2?#5s7!(7458EUYp_x<|xX8f{v4EiJfC_hoEA5xH)at=p1Bs@hY=PJ6J@X6K&M!>NqPSg<v>k|9bxOuUp|rT$Y<Q-<)cN~MlPb=3a0F=*XfmtxPz&x0U|!xfA6auqOB};wx9Aq3e8A(Kw&n}JGDdrmEVo(Xqd=2_<1&1ykl}R3^G<cihg*RO_cE!xBy@efY8*f}0W*rw%XN__``dfiK+|DJzd#uOP^kr8Y-rR^I_SC1lCm;C^p*R1#N<K^V+UULCU`X})Adisu+fj5+Qknz*GMp-7!{x@%z9_pM6q&VY|j4cA1{+8o_~%_^mgU0a~AggFli-N*7tr8BA^ctn}IL(0RuHGbRliHz1;IHSkFpW@bQaooXrvJs3I7c(>@weYSVS|<!zz5bVgS<QWvDSC6Pkb09T&C+ZdMxh%+N38_+--S^tzbBlS~f4a>qaH;M0A?-3x*z#8i?*Y;{#wg`ZlTw<0&sbygv_dAKJ0HJEIIq83msv{XS60c)nGLE%3f%mZD+f7nU4LyJ1A%&_%Wcpfm#V#a;Fvq6H7Xwf;YNh!)&x8<z?P-%U+9>j&{nB<J*EUxwGeWMiAXWuwO%XI$D%6X~F!<YyIyCbv9Rkhoj{F%PfEN#8s)W#)7>o53_Qj)=VM#l`z`eko>`7?yGzRmGk#Xu%BiR;!HOPh@YX(odBG#O3h)E&E)0=nOtS}Qk;*HkaFG%Wxwg72pYaOk5>CFP0sknN35V;Q{FzkDOOIR)G5Xy;{r-A=q9G)~4C(N1<Cc+F2&XE4gNbIlP#n<J>%N3I))?#9=<ge4=){s+1wQ_Y<XVH8qsYI1KnQvpujkOE1z%*S~rK3sO{ZqS*)2k@ac#85Wg0`tH?x-Go0a<F*!xueYcK*L=|30X)<5C>qql_M);-&4>JO*}4k{Vm`>a}}2`rbi1#DRbx40VF^$AzyADb{#-0tQ!|iRh;opdBp8$ZdL1N_@XfQyj$j&m!+g1fNk?gsqg5-Z>s^js3EHZMGM3%0y<#J((YS6&3K1Ta(&rL^xi(y4S@Z@Ei1zaXssDs?$9o9pLr0>Z)a|Qn13t+Xa*uM$?PNszl^G7mXSWa?1p^3o!!p+7eCV;i?JcFLL37V7i{YIJ#Fag}#T<H!&emk}&;fYL9$hsWjQwQSdwqy!IVZeIA`YqD6(+E+3k5D@~Jo0ZH=tND#7E^0Ih(a1})!_}u7@Zo@kKCM>L#$1L~^*SKL=!1h_d<iYG}t=GXQB9(3iX!*7CS9Fx_+0t1#ScjRMd4(`78-PbgJ>`g9RRVlO*o2c=3y#I={LYcJTsF0kPC$%NIPWb=Q?QswhNDs(3K%(RC~in7F<gJ5lxPnu-~u1^{S(s(|D)BrsmPiwLx(TszB$%48<y`jyepz00Ea~Q!WPj5eFX{9YMl6kRt~2Th+~DoEFf-?A+zFNau%_^P8+}07Ay<a($}Zux1LHv;R5-1r4g6PIsXSgv^%PW2lTn+`SX)(NClU8{M<$}fhtP45Ibg>4~|Xwxn)X*2VfbRgz;Y}FQG2@zXGelvsFpYap<9$2_8!zA+Tm1eI}(>qVo~xEd*Q}>Il=A;Q089f#RaexGNQrKC?8%;CzQ~ZqIXg;T3%Pv97FPaQkQ2>zSay*%Q}0Lv=AK>C$GW<%l7*BG!mX0LfgL9m{4FNU;N6K@|@`U#X;#O2!pFM6;OXYQt;x1|AX!D&bX--@hNw=4!PfFW<J3|LMy&xkN5uL+>o|nF!F{qnT|_A-~$c{49tG_77)y91<!G1zuxS({=Jb=@^1|vjL3*_H{I^TsaE;J$WZhtP)$<Pz#OXb<aoehpu?^v*;zPl^lWp@M)&%3eNFJ&)>`QaKJj#rcHG1-Y(fT8Y8aI^5BeM<LG$w;j3VnRID)cfZ_i)TZe0OfU!8(t9ECzli3xQcX#b;0z`tYA1~7pV%OvP1B@_rL>rcU9gyHUfiEAFXo&-DU5;a!YvZEYH24R6$!~=4zAsVP>kd!~11~Zi7+n5Z-9VU3xJexi$V3NX^Y~3*i|H5yW4#M}7@3nf56I3J(Rav@0`QNgeC8ZRGLIAji5D^;iilsCzV=)t-Qyo<PEL9bo2VmaNKI2!oXS*?M+~X3J*#))E8C`E%&b;yi>Nf|js_u9cDnqRtWO7j!#JNXz{p2Gy6gmOP*CWMlgElObMogWBQ^F2qST2r&vnrpM~}T%9yn7V@hd4glQlu<BlmxObyFN9WcPlS!0@GpFB3;v6ZU*(^57wM?0du?YW}#C_YM?e;w|Fo$9K4+R{ofdlP$iOA1e?iGgLByhAf_hQD#U}MwQFaQ)WM4<i6r&wf)?BxW6=sn_33@X)UoNNX?48Zj7r}*3Lf&A6%Psi#sQH1+;lj36mX-B~Fi0iqLJ%)khUsD8Ly2<v99)JBZWMHj@LfNit}(+BR1mRGF$t9e`axNyqc@&c`YDlw(Si9NP)fk%$mxu3e0YF7*L1vd|$(_jcL&<p^V^`fLz$Pa8#V(m!4=(+(Lyr0T(W45oB$`AqCDmmz2rI$8GFHZr2$7@`3QUfajQ<wT0kq}JZOWKy(O33-PFanHW@-*8e0BYm?|K=oBpK6C|01Sm*UF%tf8jQYe6b~8MkY#?gQ*baSHX<gI<cbVeA*Mrz;MVVo@HD-hoA+&8$;sRx|aZLQTlQ7^5iaH?j(LwzL^QCCnXV2lQ2Bsf~e_snUd?^UEbzBhSZJC)iG$61nP6DNgt}7YaZhl}BzU&)C=*yPKYTJ}0G~^*E<A48x2e#zBhR-&nyz?i3j&K`nsb(l4*`mIYA4R<yGs+B!3I$wBucrsF57$bhPa-mgae^=?+FI5Jl2pM=R_sO|MzRYch31pdiKb9#%}IIQ_M^m?vtv1<P2qM13%;3S!xW$E<v$2gApyfqX;0-rOH!h;?7O4Xhe~ANzy8UfJhT?dqLhTtcMx;vvB?#CW+I7w$_T*AE)I^+;PiTj0-C;|0W2>A^DT$MTab$Sk~|hw@%t^AX8&*1?5{beyofOB1sio^(7CEFlzetZ|C7Zo<J5HtnK5i~{leHT;NI~ZSWlV~jj1T1sF<&yLn)E`UFC+<d<KNIBR1rA3}f=3oxSp>CV?4yeidigP=Wn>W1LY`A1(5xaf^)@>Q?|>4}wKDN#V`xZ%)<0Ms;4K8l4KC(UAzCgJs^?%AiH5st&FeLv|FefQ<$t!sFnQRnU6DZx7v{49N9!g3<qL>}$vvDEbjxt9ZUjn<dFgGz}(FcW?_4Ypycmfw3n<<X^DJF6_^f^RRrf!BlEt#UJi7(<vl&1S5V-c_%VUVHb#n7u3<1b!qCL!pF#tG1m1v)H_%Lw>kL?6JGcu6kRr?4!B&V#Wu))O#A}w<T`D+ok-?w3=mh91T$gj1vOQ@DiJy(fnksFhv)--W$&0Z9sS4+M-to>_wsV#1Mg!g>i^3rL@gq&6Up2~5l*8xUm!<3;y)IVtZhD<|Gyo%nUlyzFA-&^{Kz0Sj5$iAq35-lHw=LbI0>Mw^9T3&2$4N>8?LBAQS@t@2`scVvAEBDywu)B9*_>*&u^g2FGRRwIAQHQ^k;gBtGG{FFFV>6co3eL=zMefIT}oEigDqPw2Dxc_~4`BUn6+&eue?aKB%^#nWg>~bz|t^2tx~xu@VHZdj?l$XKkSO)hJIyP`POV#F)((W4WGbU8o;!w31$NxoVx0ZUBTD+~JNy*LF2s!qQ&SmvE56<cXDBiK=5)0IYS&k-XJL06<D;13>q3;Q2(g>~0GD0T37u6Zn%^+vueOj42ZKtIRKO3(jB>BzP8>T1#y~xnAwamkO1(U0`Z_qk2I_2r9TPns}NzqJ~SOH*q6nR=djse>yWP{n^LmQ^WVq0SoV7woPS{-wKD(&<d;cCt#q3C%(LaI2mF+ID0T;R97amz;Pb$Ao7BKP?lCqX2O8KJhci+<6Mz6ksy%R1~WVFg+5Fsf(;exf})-oTe3^_y!;1n4_Ww$yQE}W_7oh-KT1kB7EAm6!F$BF(IKU^Z$tJ$wfjE)N4j6|w6l$p<U!S({Bm)rV;u&Bm=x5^;VPL{OVko!{PI;pt_>V-?k2^e73JE+3GFq2aLp9Vkm!%{TfN+D0c^ttPNPLOUU)}GF|`ZdaoZBt1>Hb^?IHdNkj?o&{Ade2Y;*Q}`6)vAq)i|V2`ud_0wI+k`?xIHIU9M{gpVUUSV?0UMq4-*1@N=XGx;9@4<dHtN5VG2PsqKcYT$&#00k5dKgZ{#KbH3zZM$<EY7f-daO2r9D8X0<U1ewERa0DHu__m37|BzuAlw>}AQ6nb-VC7zVV|Nz;>qrjan)3AV#}Iace|Iszbr<9V&9aNK0aX9^O?AYaP}c^(%S=wYMm3FyyK!16A3v*gR5l14U?C(^e2t4p|nP!uzk$(AFyMq4y#K#_w1o%Fck9rGbtu>!>D$uXo#PPe_BA9YE%-Dq=2ni8GwMou6O+SVCGK%Y_eF0UbS3t9@f}~tCJ85iERNAMi<%w)!8IbQrgM^<q@VpUK(&<427deg$kigLOkpvkId_Z3<#<b94Pg1t~}%X{PEs9WM$COGgmyeGnxtdgT2}h5Ck0Fxya39k`_ku=4Xc4fGUXX#(CYLR}#<nKhUx`i>1|QR>vR+5!k<aX|A48tdRDYUvM1Hvofz#00bdpe2PFf9j%#OXs@$BrdPvmxCdS-%esf=|EOMVIg?3VDDn>M7yh`r`h>^rG2;g8Z4F<210h&5O>vXXX2+bJ0vJcP=m_esJRtdpf!K)%nD@{0PV<PhAyr(?Hx8h-p`L4~t+qmCeQ=Exm(;U1ogyK@ldal<44(3NfCqLiedAwWCL6IgX${3l2{QjpKNki;<q!d<1~vj<ky1~O740rq!njRTH_jDaf{Zv8x>#yBO`8x<lz~{=d9$0hBu}pN_!>O}dVQkXcPw#U(-NF~4RLHNL|Z6lT=n(hel7_{T>r)ipqq|M)^3y<aIF!9!~1C1X9li??~0ZuwRzc>^G-3w8Nd}5n1hfxRXz0NEw>j0eQ#fC3xk5CNCFPP48!8wXc|V=jwhuFIbKQaNPl@!Jajf(%r;L>65>A&k8Yoa5<)Bkro$lQ_u`Znk6!q;4#)uejh$0e!BbLC4^yA((hf7FAkH~=Rd4SB$Da<B*3-{QvCDz}yOIis?<Z9fjmHv0O4v&hv!j^3gP4_0+*ECI3=t_3oG+BtHh7h{jZu&PWuJORS)R@FDT_gvotun!ROL_s?|mXm{8XSI_WfH`MVj^j<^f2IChO*>Ub&I98+VRV+ER!O>z7q%+!kzbRO?%h@(>C=ckA8|1K4=I{>Sp7U-wY(!;#5hEcl+w5+$Fj`h%^`+5RqI&B5b0j>7SR3aPJ`(|ql@`x>~5iq6)7-MQGfY}oE;Ut~qC1Iy`JB(2-?aLD;vLJY-Y5$7CkRV5;fwjmCM>i-<y9Oy^xfQ%LS+?mCZ*^bD0f+l62bEeTQFTqq)UwNpUCVie8{{Py{_l(%taj&N{+}=V@q<n_b6M#3*w!Vvvm5K4P`LAsR4n!r}cuU5H9@VuyQeqa2Ae^j={W#Zd<WzyPFnd~2noof_XmN5i2Xt=5tMc>I2&piTc<fR=w2!j-y89!6$$?1m_-&Wm%Ii+OJ)-=eRHOqmY-;L_q>$mBpa|#ou?<74{L0v-ZE`lKs^H(3!Y;~m_f$B4F&mEOJ8GEDwI8d*K52L;Y@-HF5FjT~q90l$3UUsCXnF2gqpVo`n7iiB0=NbGtHM3=Q$xv$AX6a>$AY$XO9U+0>-cSM)>lvj@w>>F<*TX|B46-fd^L5<^3oKQzLQud(cDx<@5JnkUqm1p8=T~Mt*UmH?6s!;9peo#J0uM+ImK5{>%6G)GWF&Z2++WumDIX);akJo3s96`ZGVP0!~`$E@EAzBnSf|Yfi1g-8VOofLL+y1SJWoD^)NpbzpIoE7jq{>AYd&CH}2JB?d?-{4(J(yBC_7AbRa_+g;mfayyctoziP6-NUPZ(HNo-!9+Qb6_@`4EPCWmxDa$B&R3u`tnn1Dl#-BQ!Ks;P|5fYNn%Z^0HY|;z>Gak*b2LwZlO=x~D3Y6O=gW$Jg`J}<dSjnQIt8L^<0YJISEML7z>9iYckm>WlWiEY$d%G6Dr4$e~@NnNt*W|-_wNiE$?r_nT9tz;K-^a)636t!!Da4})2La%EXkx5nh4!wHl9zI9r{^nTHCqnGQMw!<EP*!}AHu8lLJY+g-t6+gPY~dfBT1`(f(eh48!MVGV2^|q$Oxs`jrcW2`NnpJ{>2!&4i$wO6l+l?I(d7b1#05O9D*g4^6tnVH|JJsj*>L!QSy#~F0xEla}_mO{PvxHfqty3a5gmiH`@t5YTie)WshO+=)#8VMlA+n9-uIL>dc!=+QMh1(I(G~<gN{EE^f&aH4(OTb1h*fG&X_Lgd`NQ0$*@U%L<XUw*1!=OQ{c*mjIjS4@ecP##zy`F7DJje0YZBO0o;JSW0s)_H-}mN@1jMp<&#eZuKp~UVU(Z_IpR>j#<xWsOY*YB*%Yna`iQCaG1<cX%DtGkuhVFGa^20g7c_1(p!6u8-~7phFwm;G70vwLbYlqdK!U`^^U}?T7(TEVjn>|c=1ZocrH34yvzl4^M)cmm8LAt`@T*Y+{?(#L2X-0C?^6mX-7c{L%}^kc-?iIcKTopKEycZuORnRG_m<`ThBh|rCf;|3$25i?7H+T*@m?=!T1U(?$8xCXqbMFon*+A?$w?ue4guQpUxEmz>v!RX7XHNXx~XzN%_=8I4<4jHfa>ozePJw?AN4%QUsZnh+YfelW%wXa!up>4)NaL&u){X$6XRb^$Og~nw#b^jXclQf(f<xQoEw4UV6lAIn`a#u#04R1BV}i2*^sVweU9tSyygTA?6ON!)FlVSpSsFOjNBtIF`GAvxlKAJm21FFjhpOajfBGFxcSnzcJwlSi{#!%1>>e^SKX!is8(C%8h5`76R7Qt_{gD{)mg$I_(NoTA%;T>_W=~=&CuY^Wsen;ggD@q(igpMbWQ$CA&0Zj}aVW+amC+r%(2PC}Lf{7NwK4U|5u$WN2J79c7AjLS@lnRD#KnuG$h2sc?S7Xz1G+y0x;pH(x(VkjtnMcGLCyd<(VCAh}_R-)DNu>N`0Wt7vq8_;ZsOT_DB{k?F6wF+lk`OIIE~R9ZsKmFwC;f#9<UW3o_&yfkZ_3%KhO=&Z{eCiosaJ_Fi`9x|M4;mXVL+>@q27!z2F@`8w6@x>A8pqTCV`>pa4JXr?lz)uzCQV=@_NIcT{6Vy@bZ+%!ZKjSHTqm7Obyc+P_eum=5X}qhyRD7UxTGnJadtN1wXH9cpn7BE4)?TLe?0c&NXKoXaD{p970LxUrfDtMMJ>-%|1*Bb;g{lP9^<{4>KLxW%p9uwwE^+(?o>2yKc2o<wlpCqtfrzZcH8^82PP$ck3+8%(nr}*P5MmKCLsXI?BEi~2Yj)iTIuNuq-_{hyIL%BM>P#VN^t$Qc#%C-VP~=APH%Yu2pV5{!V2RUn5mK&{1rb;BkKOI=3Edv0C{ZFTpS3LIpQDSwugmYp@p5==S(?Q8K27m^&uZ8xNh#O|_#=*Op67M^XJJ{l#zq^R6)U57{NCQ^K1dBHy20uYPm~9BEF8(!>;CFP&svrEcISl0QBzB$(RS^QPM%NYZp%%7u7|u9(2=HV4@rwuP<IylPedW1{~+d#aehhw1Pluh%y+UdRZy%>Sni)VG{GG~A>i1x0I0?J+=0&^cejGoGTX$|u{BmX4tFKBi0P7)y6*xIe-_nOpnNF)LJVliRHJUvHUwC}dI3io#)3466GZ6Qq+5<<p#azSQ1zi<gp`oAwn(mpEttZ~@BqTGEF9>bV#B3Iv3kE*VV|`lRJ*18Ms&ztZ7OmAD7Jv;Y?94IsN{&SkrgEbGx6z(K^XW)0#i8B$~!O#bkWBogw)E55|(4hN!M!~XVSTA0#G9rW@#1Df9c<D>cXq4yd<GKddzTCW7xLnI^v1Hp+3esPl_I(i&H*B6mFCF8x%(qj9egsUWw9A4nL%M{{`5dWrItEj@o1ozJqS|KQ@W5Ao%ua!*eFL3TfynEybcDaT)VB7!A@Sd-KtDM`5q#8Y~fbJB6y+6sb9HN?$B0B+s169Z+a)z+6|*QYIplvjM6Wxte;{XMG0p^7&GS1lTc$wKdq3=k5I!rs&Hyh8gE{Fr`ytFsK*yOvxw_ATqBL*Xc-;-nxB;Vnat&8C=L<ArUmTI!#|{*feb(8gVoqPbNz>mnYLdUWvxy<+upYzI?^T<v@SycF!K&A&b=knJMQuReWAS{Xe%%v0=!|=WQ#+n9CT=Z!<qy&Fa>AaJ-cr&v6)go+TqOZhFKpJ`zRj-KPgT0l;90i-iGc*xFR9P@)<dB=nYo0cmC4SKgh!S}AqfO=Pur5#ZeO9E8l5LH)x>O3sp%BL4#k!<g7huE)Bh8k75fCkqd+rYO$L5yBi%xLyjkmf)$o#!!#4LXoZ7-~x=-T}MHw9)#(d^-alKugmC~+FUtwwcJOUy}4GcD<b4Fz&<VxvMk{3O}&&JLlQl}O3=iQc>7S`BYT9GM-a1Ift*Q<|G(IS*<{O*`ea)qttQ(%KH=y<J>Gc$yLG{3KOMe!v|~jV048!TB{19xt$eTWZ4WDl-dqVEVi;u7e_*nyPf>(yCK49`$Q;eR;R@tL633;2V4IQiX(m<$*K4<q@x`X9T&}Qwko;@EM>p$cuC8&LNB$RxlNy<|Dx@GCG_1##i{*}4Pk0dGqR;5ueM#o2(hS74#D>{o>G-(CuzMU{4g#2vg65OmvZH6MKQx_Ap--k3SCB}E1r9?f7`5dvu*M4ZW)F3RGIS{8>Wk)Q<01-wguxE>hVcTIK?la;3gpZf!s!_NCYNsJYo@JUztVtis{Q_xu-dV&YVgS68*tzA#`;DELT;*5ldRTlQnG9Yk_E2JBT<EG;5rOg?5l6Ua}D9X{2YRk&4+{?Dw|pnblQ=q{L!)qxNvUttwPj&5@#CYAbn*+#u^t`Uc??5AT-h$<RibOWEJlqSnr(JMskO`lemuLl>eg&gD_WGlj1FBZy;CiybTbQ^v1Yvj600q*{78^cnGwl>L8KV-J@qqbBpOJo4edtnjN}8NOgDaloYa;k`bMcK9c5t>oBQ|IgQ>`@xi!WW>HVy&5m1bN%XDUwD+K!Dqx>t-DhojE6wk}&)%Z`_N8eGl~|!-jbmge(tYw<q9|M#$+OqK0w~-74)osA6yg7)({!wL|B4Hk4dqpPuzV0VO-RqoR79m~sm!sko_+r&xAl$Pz}P}1+i*p!EP;)pygZm`#IuWJ)TO5u{V*bM7vW!+J)qshuH!&N%6;#3yrtpBefX1DI&Bk?_6njEe*V=Ma7fuQoF1o78Hr1+Gxl(3bIMrUd{ZiBG)QY|zzay`g29qh3<NTeSWhnC>BP?h0`DcGl!7NHI&WB@4gw&MqC7xiPXGbpRx8I6w-Mx=N{fBw`?j6uGou{+G_5b74r)v;Sr`!j_i$bFi~!qDpjiuAylhI#;zG$t-r%aa3Ify|XRN4=J~jE);%)V=l|zgPtNVaiaihW^!@i4g?$Kde{GmF4{4}2G!;U(7TwkhrR(&wAMHcCgv|vUI>Q9iba&;CHa4`NtwEPX%9%{#603qAFO@8c7+NOjdG9KoW1)PR>N6KtFMvejGFY)2CZcMEB2yp(nk9>5=diB<rF5v(i1=n12PV`*Xj+hdh6-QM|n=%Vb$k#g2taS}c<G9PbbYMzKeF?I=T&Qe-uop^DM`M@r?}|hSy<-$@K1C{F8tt`8cK#YR#OJXAtN&U_eadZPgjYp#lE&BjTCW!58!MvG=){Pg*W08CJIG2Gb#hC3kF8MbkQkY?Q%7yzM%B{^*SRW7DAS5)t*;!K#@#UD0#XR<%{Z86o$0`XG6tjfu!1=cb71jc9k^~c#;hZK`Jl(li#mA{xvLO+zq=DS2kODug41X4^psLmC8AMfm^^P^7kw%UfU2)NVsnH~Q<}>AX1Z@um8c@(f^HVkmKDPUom?M&KPv_m^>w1u1jWaC+%C(>AvC^>PBJ4`_H%e-$m@W`jJloO(kLlu_lMd{cjdZ6c^3lo=`HJR2d&x>x=GxeYFT``Ev<NT$MXGIP)>Hq0CD<3_sMS5OFsX^#^*2siUOw>{UIe+n6WP#^t2X^HR#f8j5B3Tz+iBrGzOE=Xty#)|D#X~2Eja>sr?&ZWb*1Ipc|sG9CUU?C8c{DLxhQ<%rOZ%O)s6?f0b$M)(?qN&HcoDcBWdKb{fQr-3~Zp@cvaZRPOfmh2lk7GhKTpp=?WR{CBK0nR5wLbwn+iY(rz^mYNNEY3I&MZQ?e8@~?X`EO+LkH9%djoXnOw*lDZcs&s;l@r42YlF|lmoQN`C!NdzN-dp*R%M}faoA$<Fs$-aNcER2zO4Dq?RRrR?o3*r)H_DZ79B^<joXfz8CD!a3ycCfA1)EE@dt(z!B~4cH)W#t#l4Gw$+}g+U3g8~#&7fP*`m?+%BU5(G2i2+y+Tr3OS(mM*M;8s@enfr>a1m}C$J_w{y^yAe+Vuvxb3KX<K#E3*2wVUL|KA5g$5_9!VIPz;X;PMt_5*o!qsa7E!vxyw=crNbt=8^@pZ;+xyOxvT4N?BKIHQG$lM9Nezsv|`_CXM4C<P2mMfo|3szTHH!eB>aalvq;spX3TsGY%!?IRBRT9;o0fnQK}R_jjROGZZqII<YGULRU9BLWpq`(Z$uVOsePFZ%(BA^wJ=TVvLD0UWjAkh0W2=}vJiYPHBIO%sngG$l#6EpdVEf{{Rc_@8GU4o^nR3P+|UB|>2@X?4(3g|#5e8%!|HmZTdL$(j&0CSE|%|Du2^J$4o@%bn~gL?z}$^bZUfs{m-CI9d$7%n_FDCODJQE<wkVrzh}WR0@})``OfwMg6c9U69J5SG2bt_e3XU!;EbwXMSXeC_S6jFfanO#%=7b9M!FUyQ>8y#43o4>L*-~ZpPRq5k2=~&4ww1_2<{HA^`%%L5^Li!;Bv)<e#EE-S8>ks#VfjK=>7(kA%%DK`lt(#)?=3Kyd?(pmeYl`s8Me41fIAJ0XY}m$fp{fN;2hs*43zL!9~F4K#<3a{~JbsM_gh1yZjYP}Me(ekh_1Qp<hH32FjNY9Z|0M5YSD4Id>s$oyh&ikO6Q8)0kur$Sae$e{;dD~m98oKmj!Z#<FJBFnS&DQSUAxFVe)I@%->W<SJ`9OQa+l=-_#Q)=uYAq;@QvTGRLY#lO{z(Ac~jg@-va<2b~@<*}}55AS$!I=S^=loy{(fLQD*lw}uinZ*6AXf~N=V3lc?3O@#W+H!rD`(HwB01)tVvXwTJ-}4Z3z?>s;uz#6YOw+eFwM(h%~8_>#+f!w9HZ%Ko;)nd1!cz57-i)K8y_7srrcN`lPH#=z5NNY;SYL81}UJ%zv$aQY;jeP;a_?Nomp(uJRObqi4$!v$zcp{<v0(Ds|%mr&+@A70}1K<!c#FbkX$;@TX7SMaz0wj&cIkaOS)_&Cwf@ne|;u9<YhX(&*SOCW@@&=lIwLLn`HkDH4C%jYP=vNs>%;fRFN1>@r@Q%jO0Wl1UsOY^;O8CDMATcH`GS#P|i*4Ka+EryO%$SM8pt;{T{%#yh}E~FqTEXLxI5Jz0L~X!y8!QCumOgW9%7ZLdGi*u_-K0-=GNeF?qZ=OZO0770G@6mOtqL0bBtDg=MxcPqNqs9Q%&wG1?6c6+@GNUU&6mZbmEzxL|pap?0o%J84DRE9%X$dmk%x48m#c^0xdu#JM>X!`Ezgl9Xu)9)4R?`!v9oyo{6IWp?1P&b!2P7B`S@)ELNfT^3DcfyAOHu5`#wKtx1o?nfjEsZ?|q@D)|V98YnA%@05fhEX~buItB>{Guc&LBy1w;&CWlPmPv@;9{FqhYsH#w->Ouz!bpC)nTtgu2p8k<shTsvmKxec^w0sN_!uU9vbfwt4xvLY%0cFV6;ZyQvFlW=`2h&J?11X(%h*dZKN)~8OyrQ%O0zO!uQ-N<5fR~GAj;yOFiT(eiS|9JdSVEGSn4x_m#2EF^JOhoXAcA80$*_la-$ym(bIxS&kP=;&xiN+-sb&j?IR*#w(4rcJigKj+c=rY6P>%gv&v>6fQJQ1};H!y_?hYZ@Y3hP!Dv939uqbOA_$D^2+VnH?EP+W?>OX6sD8IY+gl@<oTC=>_%K3-mJCfHzCOQm?jBq!`y2SJ|x?~(70uy#q*`?tnxg)qQwT|3Ia?`0#64=Ahph=^XHp&Rh0^rFm-hMYwdx;6+8BQ-#UX72g8^$Jk#tk64%a%@3U7(@1?*dg>)PS3wwUWiEtv*zz2W7+Nft13QCjJjNA>J`<OKtHMVy`n7QIB@^b9Cmg&ZXvs{1drvyzK8#8@qoZ#Tq2jn)Q=y}L=&}m9VmSr!?nyi;r3_hJF=fP1^*a`Lp%>)#RQ*DHA)Kh_)?ARO3kq&ooiXUrijR1+;jQU?Qgp=M+o0_oOg9}$48Iwo6qzi~$z?iQyK&ts;$pC=wvLBPMwOFE(^#21K?0RBBfmUD{oh}sD!}natB;j*pT?|aY95juUqa@PaLYNh2=1~Q2oc1KN!Cp)_#04);R7gf|a7vxHCU7F<W@_bH1}<lsff)&2!)HOZqfih|JRehXCr|Dqd_aW>#4l=vMhNwuRvIN8eJ8CUSxG2bl=|J*iYXA<$PW%1a&X_D4@wlO6Xi6cSZl-TTQ&L0*m9m-tnjg#aogp~CnNk-D>s!UcFj%*aH?Obe$F`)1LL(9AW+d<2xM=&ozoeO;~A@A>CB~9W~hzMBa3*+Nf{aT14@Qqapijxev<t4(*aiGx1#79=;!QA@Uw3&L&|4rJKdlK!a?OZG#JOkhEz+)Z}Dkm2L+1V1fM(2^G|f^aBNLpE!ssU-qv=e68n_)gH5iYuHCLZ?lol-Tg<0Tq`%kTmul^SNFfKklahdg37dput}7^~D*kGzORs0rJ|@%TFy7}0R*Pqc$80ek#i6N+Bb}HgU^+BLrZea|Nv;IBjiW(Vo=y<dRe#Cc=B-epXBe*kwu*Tu?~G!&E9R_N#b%=R;P4Eg9w>{IU)MiU9JlsPKv9UN9VPpynVXCeTxc*Q`j@LiEW-WKMRoHrkkd3f7grvixaI<X5nN_V|Bf)aIucJ&NqeYMelXh2AZ+(#5iAxo{pwH&*Yw34OI&CNFyGEYf6>rm;Ffc<@Yev=Luj44?JkZe!=Tyu>nCRj-X^MEAjrCS1WhsHNY*mO97q{BXvlnWcx-9J7b7qNV^z3m(S8dx0(`SXsE*ZkdrM$Ssiyr&3}zt*<iLtv`6<>W;4Z!Ofs|<Osz8|U@{uW_<X(k`B;@1X75PX{{YUwHV7rY+?G2GKbvHWJBD<|iV{Q066i}8btwkbbOb}X3VB(kvawivMMO)?g)>iKaUb)uziX!Re><r+_<VwyRTq=`#HR0&7v(?zOL<i6#bvCdALQ!Bk3@1O!8S8`8SM7)y@Gx-{>lHklDfL27i16@zkbxde$r4t0T^OywP1A~lUF?Rc>p>P(lx2@Tt@1j}{3IrAK69;QPbV>Ns{Blwgt@1LbZ@~gnhJGrQqe*b`>&ycl|B1sIG3Sya*53~pLJr#&wzBJ-#OKW1qhyQS@jFwE5%pmw_UiOp(B<U+E{h3@KDCJqU1Ip+=l?wcy<U(5)qORvc3HjFsPE_v2IN&Q19fAvoo5HGny<*Q4am^DHN(?i*LD2p_riOQ9n9di!ii~=gZHC{k<&;gVvz)hgyZHVpaqp!Q(-=VOS)mM^VnqT6kDzxlMmYt(Pn#arZ;gls!Rb62iwes#-^(ve-{~R(<pI8Eq(J&@xSZDkQ}~_;X*jsFg2MNA^mh98t2K%njC;e>yWQib23({Zv*xpVt)ovR+%nP}a373EXxg7=eKt^+i3TE;GOqC5Tr2ZD#HJmhC3B@=C)WAXeHgA&R=7Nt7I5UVx>biV8VnTp^pNLT11j)bOXnAsYk1ps#RNtH2uwa5|vmd(L$$gxBtKI&0eFMPM(Yd|7NFC&(Gczou~&?O(7bu(_^-Co^{Q6y7BHV*Mt3`%Td9b0X4PwHYUth<`;;R>~16tSNKwJI<Tw3NQMjiYB0iL^Mc?c&p!T*x$N+j8)%nr{NF<lc9YyEXW5cN(W9`wjZ+qo563dyPv0G#xHKDsj=JnTI4o7u@djA={hSvPW_~0`7gudTqV+%FG<#)osCWVP6ntQVZEibISp-*<^UO!k;d253^VDJxoA9l6=W)?)dlICP%CV7rp!edKz1(BG}}-AYXGig|9_nZQ`VS#5|my?TmJYb^L@Ah9)FD>`rDzKW*pZ_7`YRty5V;WPDU#$un!e3wBxmAg=8ksTXc6+6&UQrlJSi2<8Vmn$c=|m2RFz_`@BH6xe`nV<m^a-ypFnkZY^if7~Hi<M~3&Z1%U1JP?y>rlOXWW<cIV&T8OFW&^J3etOO*I)-*in1_pN^KMcS%v9oX<Cq7|uOHxzV-B$~>dm)7kFs{S1u{}&|3Jy1A(L&XEVmuy$h`P$-WCJY?#V=I+N@d1GXiO+m;0i-`1?RtP|JvDBo51UzW$s+mz|wcd5T%r#CM9fZD0U-#CavWu&PGZG5-9w2>yMAl-YuVSU&_A;-8gC7>)UriQb)nk?@geVpdcFMxV(pOt}qMWU&l7=xBbqFVFW9UB!;qFHZh9LyW$wM5iboJ(4`rc1yfG>Iwni8i^pJ_?tGR!QBZ?_6V+a4f{%h3{ApB50bqTwg7pPiML5}8Q8;R3Ck(R-<zr;6rPmIBkIQ5SszXzOqyi^t1ZvaO`>$W{319$422RIF?_2-#<+lCNah>hK5u@BR?>JUqUS+!PCqNztJ1hX<m!pe^fCb7!5}TH||E%pqh=tujxj1c8w-gv4s9bM8xDML_7>xAEPr>^-z1q620hZ^c%pioC!EcTqcD~s{Q-BxYH?F$nK~L;y<;$_AO9~#_a9AKq&6<`86w)5!F)-sLUew<bHD+lGfcJOpIiWjsFL%N7o?4ku#DHSZLaML@my`W#Weo({7kd$7geuKRjj7!M6acTJQ`W@X5GIcPu)@sCLk6DEE=uKp&=(xQB^kQU<U2e_<Ih1Gq!;uTg;I+~=j*<RAxQYqy=W&FhF~}G(FZKzcy-z;fa3)oa8-cU>q9t*7smx(sYd{Gm^0P=&|&^=Xm3D(U~s!W%^dLaCs$?msubDi!=o0>{>@=pU08RX#mB1(&`_l+>h$k=FYqo+>JyOBNsCZ2t|7KSANn>Qb{mvkS63-e6}eso)g`${E<Re!Yf9EGLi40DluH>q*qkZ4x+Gs~sj2y)!}2&qcy-w2D#4@{VAEPQD6sEikQbw7Bvz{}ND)u>@<pTwykw5*v9K3aU}V7V?H4i6_&@Ryk?3*Pr2Uy1gChYp9s==T$^dc9+7;4l&2WeOjFOI=@>RccUyPHHq+esrC=9z*?NfmitJa>do{EAfLl)2+Z4qdA2WuPLyOY6w$^`Y3F^nx=qv7>9429rpZg4<~y_{_Xig0B|OQ065bHMBH3cMEZR(yk@Aq6uzM}>73;fQ0tM*aV)yW8*o?|9$$H3hwRi&QI~x?%nA1Lf-=Nu-oAiB!4St;f*5@p8NzodvH{Wdu(IUj!nfQU-%(q)o~nz;KC4%us@cona`@kTIZ;7YNkqV4V!(zz7V6=Y^i0JF=t6ER)`}IM8{?5BsEBIbMG1%b1P6$4&J@O==|3l0-=oe}5lVVt-1VPKpQ!VyEv*LHcMdRXDZR>xLI9EYB-M4NJb6^SG+#rsuWWON!_J%EnV?06gw=&Trj%#q>9i^XB`@H!#7z<i6W;ZaMsOUPLM@F$eB0O_#@*>+0rSf`SgioMP<X-HW~JT!sWjNbp(X`_}Wk{(Aku!wxcL1T{3kb7jT4{LH!M_wLMpW=z(TODRq6F-etA<bU#d(&jcHV!+4Fcw;lhncHQ&ARg$Dft8SPJ1~clZA-;aw-US58qJI3zsuUm%t=wx_GWo3Lo$A)jQ#dbefe|M`Z{TjY(-@-UgV$AZdZ|4>hb@rdaLC#FxO!S9<mp>d(n(TB*pRre{>uV&+dI9?mg0CtK8-~_GlS(YL-WGjyTyNHJz8uq)AK@H%;1?jZ&Z(cY7>-vUI`pqMuIgr>Se9tv(ui1s&WcElj``vNPaBiG2!vRyyl(KYqIwz2QqM)Es5CQkT_dQ<*=bO)tG19{tg_ynH*od9#|QyNs`W7Aq7`kpKcIPM8o0IRK=956(v80g_^cNCCN(;;}m<)lgqOm9>Y>d|32G3P)c@bE^f}3u@rdfeJxje!;z<u2$|l&U@~==g>A2RrtS?LSK!%HFDM{l$k^73+8lQwYKdyYt*u2$@)&7Z)AoW<R^ND<P$$^g})aA8Z;*M!1e33Fq4?cOpu@lhJWRp?pDiY@<m=;yJ?cF)sW#kI939~<^~yau5aa99H~XggOHhLS>|0v+nj5MdcO5FIs>}3`suScuW320+QxPu0Y>qCtOV6H*Y8|o&cECE<-5#TXQUSH@A+=!uqCy~9_K1apCz-4S$@50t7ktDF=K-nh^X40fZgmWNpHw&1!sNlR#`eV*Br!2D@%r2usv0nYOA!B){<oww9UlO3fa}W()@N82nt*XryS78?^koH@3eJo|4S+<1LVqb?`mIe^f7z*=Iqkr=}25ZTaVZ8@7?MdS|6)ECC^kurw@mi!b3C$h-j{hHOo#o5_vEe`N-p$y+<Mn1VIo4O{Q()p!sr`M2rRVgkLG-q45j>QH^5&t<23}cM~HhJ=Jkg=Mxz{{8F;qbrerjDRn|gDZg@dqEbLq$3xB!hK>}p!v@3y5F*?_(lS&4A$=oxvyc-Rj}jc-Gv^zHQb-TGL5CXhPR}#CP1161r{`%4?SNw#ev$<Vx=M<nmV;sn1UpcvoZbxzNpNqhC5nKFDXO~dQRyRNxKKI);qSgf+qnY-L=h%TF+}CJP^Ya>ntav=3SwYmDrIL*<r-FJ)!Q<%FdO@7*LZ{Z-mJ!qnaOcaF$1E9Ec29<ozkIkqlRyX*0GP_I$?^luCiEm1I4vtw5Y`D0>y&SuN_$VU1F;rQ+xGX>5c6=Z|1I!GSl8J|HpgS&RJfyv#UQjj6bf&#r3<~eH4F~rWO#jm9E~je?Mow;`g{Z@iunkTcp=&@1)(-)^fhquN!;xayXn??fvW%n)&IOC7sRO)tegwd(nXhE<2Yc7H>YD_%|C3$9qgcVfb<BS37O3-PHHx%P0M6t>vfpm(p|EEjH&YHLaKP)3>_XvhLcbOIH_5lk&R^mA9LFg?eZ*IdiJNuSefbuk)rjO4K7eoJYfc-aEg$;N>SLZeE@)v$p6?v&r~+oO>3Nc@MAZ>K@J)u-=W$So_tbw%SYdt&Fo|mblb*iQHfy7u|it!!uUvF4JlLHy+1+RQ<1E(H(Na01?g#FL4tZ-*B|nG<$@jIgzpC>oxBUwe-$g_itFJP=IzD34^I}2UfWc^N)L$X(3T3G%`_K(x=2pwlWzp3_}V((6&tyq)82va=RFfJmn?2X`8T3BDtw<6Z~mGw_x8EKk*}tFf96b6NK}w&dYX@G|#%n&?xLY#(0x5&%dm2dAV?4dD=~Z?V?@&I|;%;-zA4saiQLH6&gtNdw0iGe#NJS!VT@icUg+c-S@1A29Cg<@y4mN(_CK`xEC5Y!i4#yuwUg{uH^xDhehL*l24Mxa~$W&wd}Ul$Z_eo?4$$>FL*whw2r$v{@+?_2J_Wf{<m7^+hy6DpSJTut3UR*tLi>l=0ND*|6pyqo+V-5S=0P575hVxlwwaZX4vIPwwy?kxVNZT+|yP}dO49Uumwe$%%AVz7FC=E5`E6DW1Bo6NehuA38V7Fp<RBfzA+~d?bz5LO@k|qbB@KveLCB6;zfFNl&?^Qyx?m|WpKwmw%}?tY3-eIbwN4mVna{nJ?o)I>u4F73O(*9f6mjf9=b^G8)=&*nqXVhFk%K@552LP-&9RV%-UW4GJjw?U3(KdeU25+!M!$2Fw$6}Lg0gaSB{v-CkO&{Qixt8x>cmW{M3AJzD~Ozi7q;(vd~JJAS+R+RMW%Grju0KoAk;?GS;KDn_pKyZT&iNhb^6z^S>(=EDK3Mm?V*O@L`2X%3L@pO{u58tdQ%c6N0uG$3-MDQ5s4Np}MKv&iC%Jji5jw@}ZUXG*P_s-5al+iWT#t!X?N@CP@3n1i3gr8fO&eh(~^p&WZrg03w1NwqvtKD^yL)Qey@Q8W^zwjZAb7f*wrRK!XRc5;#y`ApiqnLNFtn7yvU?_6Q0U9*f7bVs<<MJUgnVgIQr53vX6!>`>}byJ((r6PGOs#{>!xJb!aeWJIto&s;Z1Nea%!Q*cPO3zbD~@J=bW=wj@sNU~HX0Tjxy&n#S;l_}140dDOR+MGZ^azKf_U939(KR<<upJzA441dO!dfrp4t*usTr(LBP<ENqU13Sjr|GSrIC#$KO82f97A%bWDd%+MXU<a9f3R7zJ(kAn(HTpTP@!)ueKUPTctw-h{+-AC{;INgoZm5%F7V5dAkKMH8#g;>In%}D}he~B!p;9Rc5lf(#IDMxs$8pT8%FFTYtoF)Rwq?$(UuGPhTBFgLtMQ;RpCws}EcBBQ`;>g6I;QEtm^>4-K|5rAVOS!>lk#{l>{c-(63r4;Dm9io;pZbt1IhapQ#+MKomLX5ly>TbsZvWNb1X;GVGqrDO?SJG?D^|&swQtXo7A^4hi;W`zFWyaBEA?mW_*M0l-?&MA1+0eYLZA8Fl5j$mc`QYY*KopS1x3rYFzcOTH4;*<*F0RP*6G>fJp-SHwwehBDoVVVR%6WC?Gk(4J!HQ0~V{*@@L5`%lzdlm<)wmg(|(WY{l!`rqTVSrM&jXGRl1-hao~6St5NW9CEOrqXtR?0tsNuPqtlzHYR#f=BG|ieJk1LN_9-x2?VjN+B<~uar}II96=D=Fu_z*_MD?snLd{#KY6%MzOqAbgP{C~o{2jJ<b^`{C*_{PDrS;nxJg{2G~2KH!<|SvFWcv-T}qzqZ^OTKd>fyCugug*>5y2VQg~M<8zvcp*<5G}cQ{ElG!!sYqXZH%XrV?A9mLS#haxgCB6EUOQVNOt)$)W=%lg?Lr{m}%+)wS4r=+;bNgdw_Be$b=XuC*Jg&3%`PfSisq-cIB2~TaA;`zdq4hj`I?UU%(sWVBulDN!jD>QLBb?D9dvQsF)c})zX8}w17TzWcYC&XpSQB<~yYbnu2@s!9B2+dFy@Y*W7qXL>FD_Mpr%`hBKOkBiX-rg(EPVM#RF3DsNOn^D1;Lgw#<Dt&ou`|BdqjzphsF6NW%8Mpiu*y-c8daaGa8V<Tm%J^Q&duR`P`gQ1*sXwNUu$1Jog~pV{`Pj-($;09cH;R7ts>9voV3`is9`B?Ew;OH-jppaKesxoCek)cx4<iV0k;!f_ZDAt)yA}Hll0QnE${7aKRb)Zp-SKa8ZWZ57wJtE#(QeD4o<@)ixZtF8wIo)Lmv5ZDZ7;|=az@*yN9JZCPJQ+5{r~K`>iLH2;8mL7VDKDU>?+2uh#c=*LEk?a(A|>$78EAZ~yPTr4DENZoS)KZYyoLk|=2$N=x36q#HUP<2&^~M_+pubE-=M#bn}f6-G+cW|1QYO6P8rKe_j2w~xK9(2era8Jlxn*`DQcwR6jwi=X2$K7BXjyyl!ga0Z7oYrSEz^Z&#y?`-*{9oONfG=Q91K&0ozwYSJ^rEja#6qP=<VFb~Np82X=F?{6tceqyX0&W?*!5{B(Icsh*DO|M3F15gl5(6|7g$Yi~JZhKg{jcM#+}O!pKUaK*5*TC3@y+(JG)ekSy=<|Vhlg97tt8lnLsI8^#+H-st&{>r5zZ!~FoAJIG$#<qvvxUWC;8l2jwE}2dFj9PK7V&+T(hos+IlH*8Q-5Z3tC8K65`n@5sR`|EY{!0ELK<lW(z81ZmWZyeIyl<zUv8|To}r!`%^ugQd$^V<bOtcPN_BFYegcO`MgxV!QLq;jC#I9cg6rARl=CN=+gGi{5qD+y<M7~@4*Vg!DBLcN7F!b+$ERsNu|DfNuSclOP%dFf>%@uu^q3@hKU>p=-|Md2+)BsNp)lc%sD`Y89);i$dtqeD@5{mq$%sTm>$zNdP(av*WGc)7>P<P1j^LvjYe6AXS7{tT#{zUm}y?TV4Ym(pasjcA@dlSr?$(b;mLs1HYju!E|vozOQAMr44U}a`<s|$x}+-vOYy2ZCArbFkEvqr?Ru%)<zB(m8#Vn*N<G@$m%dU*+qkm1t{wCrBTr0H+QrUoo2JfJ7j}c*>OM7>$z;J|uCx{AzF~4vC=cdyF&opePn)#zal^rljaCc{Eo={kDbKR`!7jQ-qZHCe_0#OM-i!0Rn#=y;_67-)O}l6#uC6?{6o;(t<G07pwJE+xiaEB4#Tv~}o=P5%tEOvzE2UM(<XH+T^BPJ4sf0Y6)SP6a^f3_B_Qs~^l0upvaNIl8A~^^ubwm#p3}68un2iAXXK%5JV5Ej&Uc#xxN?45aJT3%+CJl@jVuKx|Z17Vu(HDYxo3<-(Q6mL{3S!8S2jI@&L`L}0z??=1SqRiYjrPk#BL|ad#^_NBrIb|T=%{fdV+xBabd6jt60GB8+5j;oaGSu=2-2|w1b52xO-GT78{_CCN3QbtXi_JnXP78{9?xhrNjw;Av^VIgk^3YGg+@fBlxd`?S6`gLdkkSV^F%UNL}r>yV>3E;yq{GF5<)1ISeG?(9n!YC;8kaXAoo|(`V-fm8?4;b{6=p^@W>iwBX73+sr-nZx;9T0_UY{M2#5XUqF?{3<D!sQ>V&f+K^B)Nl$nUaT-LhobBsos%S0S;*$wi6@!TaN2!On<0hDgvoRCb(NVXlMe4<xtCILn#M7^8x7k7V$uwsE}Hi<|^gF@tb{C70-LA_1wsK#FFp~;%hXl%VZg5q_<3O2wP;RYIFU?GGPv}=WtoRrQ=;Kaj7IWM7y7pZM`F(i&v=ptY9bhP_zqBaDgg&|RtrcX6W`tegHKMoQ@2_nbO(veyWxjQyp^R{g!IQpTBJhuupj1_+N%5GMuQbBF2sJuEmKX2xX<usLsSuD4-tQ@nrxL+N`UvMvKKtW*`O;@*FeW@CiJnnzpzB)<e+O^c2<~mir*v0aOMAAvV-#jA-4KU|ioLX?bpUD*mS7!#Jf+I2w9LQ{?xpFI)|1u;)2kAH46WC2j(VFa@4|&F^%s=7|E%+mTL~6O!iPmj(+E}MtJA2Zc)Ho2*X9KaWx4NBl^3}<AxTUtem09-HKQ>v{kIM06-d3zpX3lbG*weYLMsJP&LZL*+JT!>FQX5V;D&?N~mismn$^3S>+UogcADGZ_stL-&6^;+Zg-&62KmKXvR5;E+0kWy6bT|4fqX8g*0Fyuf7#fgBMDmbKB9i6d2Q&i<(T5PEqzEOFiD-_(Fw!8Si~<8AFat2a004R%Z%=9bxIUU>pmgbV9Mj@pc-S&gi;TA-IS;wAKJ;9evsXytL*wK>e*rOdU!GKa)4Qdt2SxOyV5Ox+dz>W=L51Wa#^E2sgY#K<FAx)NP<?kHAZx^<MFKmoecvFG(x<gR4KM99m}fw@G(vmgn48`5-{>U8?nnxfS1V3Z3ngc;BijiDjti~1s3DmyoLhX$RzRmLKO7;_A#veIHnamAsM{SAy@rzsWpn@9`!TN$ULc9-WZq)P{3cWAJEh53zd4Da)ShPcF#MMmH`cX)@;KXFg`Y^mpNu>(@c!<p27^o`k68k<n&e?s7*SS~<L%X3f*V4l@K3(v{e*ViAP9NOM;vbrTK26%V>87qT3ae(7~5xoXvwk=?vq9YPm9aq^HQ?=QLyD3DT4DuEz}eunm`_+4GJKD43{+gITH9_A1hw8=GC3!V8J8c%GZf^^F9S@(?%k||JU&`hJUuB(k}5$@0pA}AV%(hU@SI)WkYowTNU`Ka|b8($PH#<0JFXsW0%FZtbk(l-5igQHAt){(&Z|ix1grYSEG<^0pJg^!4qT!6dR9ue9P_jBlohJUp8v@U;c4Uq8%G(E2bo-6&`$?63V=p=k+o3_k;3G9SKdv^Eg(MB;1M=rjYneMq@OEsAfMVBIa?4hq=W*X)lkDxV$Xg4_G!#b_Qn8B`p9h2$O?c{%6ejE!c9PvN<G$A)3i)@>$hqn#<r~TOv{DBe9B@NmA(=*C)Fadot2P^FbVHwZH+up@m(1m0Y;%VIav?lo!c27egC7dwVSokYRrO#*e$ajuqur+`8|Td-$LY>y7rgKWymCrm0riUSF)M%E$eg5S{snl93l5uq*(yN#O4>5pQ{C3u!9M9!bA;Bisw2T7FP?H-`3P(fIgw=2H}Zs+;W6mt=2k$SDH6I#$1FNw+lWHB^uZV7_YI(>hNWW%!aeq=_;b)?C$g=hFT-v??vw`F}i5JOgcA`eK(UQ4qVECdH|ZC|yJC8#i*CzwtgCm34PD_$lhwf&?aag)o@lBK|9KPl0+rrr+A#?+4B}qD=dj5dvkQ-V((94VW?;L?``3BXr$(#l}NRLx;hmm691Oom}JQ?X<iO?1l~?F2@NegN7{WgbfB}8#&{%p&u?FyXd@7uSAO+fiV~>I8riWNmsXpP#o*+ct24bmcxMaN$R(IR>YbYK(YWPgU)HS97M)Sv$FmQry=~GM&S()24VW&uqzTwS+&A+Z$=Llu|Y^2fjx2|DJBjq-~dzN-&3Frd0B(XkZ<L&3^`1s3-#|Y3roit^69qN!y=>vghLyETx2fh*JYX-iis~%olpP9XdT%UMyCEuuc{9ieV0|XNY_Q0OC{Y0_kv;Zk%*JcE0lB4g4&7^N3r8Z0pJjXWH3hcyZylAf5^MLFmO&hPgO@h)QUxV<&P}9@gYQh*Furs7T%v`ee)od#QEYWdbgbt1sUKbeyfUtHY^MQIY11^{Xy<O11hzu7xnzze_f4?hO;?9xa(Mh6~6Ofu=c$X_SC%aJ26!>Zva(voUXb)?CQhTPlwA9yVDBPSMAxNMtdn|g9;FJLQFbndM#J3_d?_9HOak=W~Nb8v4l>%{7D`VHACKK)Ebd<G{Svtb1bs4HEoaDEiw(unXy*#neRqroZeVcO}Lvl2!mY5S3jlzx;Ew>$roAiFtJ>(<&zwhu#><9DU(3}%Tb*SYosf*>~Oi{*r_Agp&z_FF#~1(((a^5k1tmIKuov+!ec-k^?hdkwhES^^?bWuv5+Y^tXO1%Z)$~psVZt80mu5pnlKmjt~y?aVE1y-VzKdr1#<mz@7i=LT&s)RJ~0k_Mjd}4J{W|3NXrO}F$P%P8+h_6QNu?-I~rYuj_GwiSu-|(n^x_@gX0IahnKzFc694(yrr|tHs`dg0aXVQ1|W_;6Y3oEE(L3ZLc^9(^b=fqrHd~}-f*8CN0yeh{9n6H)k}C6edZrlAlI!IEq8_-xTJ|PFu~t#kA1G&&x@x9>YBaTq91(DSio*f-sYm8ks%m`gwJRb{JYzp7)ECs%``gaE!NlOCi=&)<|O_8`UDo*j2b{Sh$+VBdb}3XaOzr*R3+6KY<IL089k4jLu|(&atF)()|VMgW|9?iCm~0-jf-?BdfR-v00q4!q8q?cg%*#5S&SR5horC08?3kR7`vd~`+MvM`g<5R1wSO9@x_X`%ksw!ma45w6~=08uGQu8fB%EEts%@<>sT1(x_y>B0KdP(I4})O(D0Q<AV6FjSLIexeLn0h?dv9|&tV>pxtNzNS;C84N4*DXaZepp`5k~!v@+-bW<@_GAp#ZQ%m-l?_FC5c!!?Q80y~M!L2N9(m)#H5aZki*<vw2BMU5{SmxO=0cvGVwjMy*k{oQud{tkTU@$!l5TW$5+CUZKg+l9>F#k0dIffrnXK?yHN>Tlo@P@JhX0VLCd5^6ehJ5_XxzZ0c>pnrwjQQ?~1S2c3R6+(U|Fht|yO+jG2>5(`B`+wqC;zDMW=1H6~gKs>I$dzT>`Y)qagYBLyNxwYCNofdsD7T+;v#D4qu~;@)EGEfgNK|D;jmMpr2bB{iMgM&*K(&7=BQQU6ry7zHq4same#NfTY+nF@HIOgxz*Z^gEgBBylo{?=>E^{dJkjxq6i(8h<NsAOPJz!a1Q!$0RBAcF3xrXdb374rA5htxIC7>qX`OonhiFT5o5>jcZ<BypbCQ2)^?ng6Kldr(hgOb!s&fZ2I7GQ!jcI-`8L$(-N%pGQ!&%Dn<yQBH!!nXv+hsn%yG5+enHWW&!=eI-)@>fIuib`h&=MI*+zw)iGra4;f-wguCYQ(Fr$GLs%w7UrU|#O}zbJgHj2-KAR_clphFJ9rFzDLh4o6CCe8y^-^o++35Ar50$f>GU_Kd`!sYk?NY;RnFSp{en^YMUui6GZ*l-vR)K064vy^4aW)6=!7R)1bI!6a%_zSSqdK}^`&JOUD`ART>a^}n)eo=2C-;m%*c&*S<=n-&uos-E85=`w=<etL0GsY?lTAU7C3S&?y_4--FfPmDas#HO=QO#JWX>&w?slm|}VwCZvCZ4P{R*s<;+F4r?*gvLep!_|3rPqtVIhB}5YM8b5>?<wNNzLc}LH=*OZ&`N#f`@75!;cybkZZDc+jCP{pWM<_F2v_y}Bn-2U@zl)cYHMk~pX%BwS31$-h3XV5p#|=rW8w5V4MASl@x%?$6=n_w#!B2nq_+e!TIwx8VC_SV?(7q_EZcyT+llfxl#b58m@}SE4>b0IADN^>mE+|zO4hrkWP<s2lWqrbm~a=*hM;vA9qbV9sYZ;D*yl{KDz(3S2pkU0HuWctH+@yK;-Zne<sV=cI+Cc&@FFtKtS(#ywHs(0RyU|t8~Ynq?LS>&(5g=XaMl3aLa>||4Hc&;obYVi6xU%+2<7NaxYNsaa^vBU-blu2HJua3Ey0yX!|^_7JBPGH*=oHY*K6Lmf0|)k&WIwhTpf*39?+;O)y2TZ#YY(Q9}2ueHlqXTL`Lw+DN}t(fs<?shi6v>iZS{I`?IZBkC%=jdc2MK3!(!wG>ba&ig~yk1)nrrdwS7B>;!ilAY<olT3<O>j)VIZ)T)mQcmUcUr_XJb2oo-FDRSyf-n7?y^H;2^-#d_X)F9ivWp6WlL~1%D&+XONm<)B)DLehlfULm{{8C!YXGz!{voqEx*4eNpFUd)1vi92{FG+#1;{qO6LAE1mb_OPL3$`qj2=8GfU6E`7t)Ber*0qV9*v)VyaIFfs8l(<OS2U3AOBuy=HhKbQvglrrrAJ5ACd}MuB61KO;6^sh-H$O!qCW&dL~S!yj*Xj>9Gh9dn8p#HAFvw;xEw^Wf%ou}aNGa6le2~TNH=JWTiHOllg-y<H?3`>km~v@f|v?b0-=Ie_`}pujrgRUo=@bU0Tn;KQJ2;!4W+|xB__@gS&^*&gUAP*gV`3U%yacXP{E`b=AXn>53TV4#IHmS6*0H)XzOe7W8Xx^6q-Ak&iSS!yQi|bO{)7*y~IX5tCP;M%Fp15onBIjT)>X!VnAsi5h&fd94+leZ)1*547~xROLM%zTP=I#tL8+2x?}TraKq@mbnWe(n66_|N4c8jN4=$^UQ(1%`zK1B-d;OX4hipl1yATzxKY|wb9?_2|4@d5t?NNqobSx?_cmo6^&C0ohou#!O&X28cBmh0shxhQ<Y+<aRbys*kYBz_m1p)P`OBDZciu6VDF|XM1Aoh4GUx4QrmjP@`6ndRn=EZ@e!!)}0v)1$eBR7);-!b|rP{)>lX@lEfVZ|C#6XCScS+UfP)hQnN!#c@C@09Jd)dT8#m(H7MC7<i3sRoNM+wM}(1}Wc{J69~PJM6>@5LWOZ8}-u?j$0y)I1&A-1`U*JB31qHNrZkG2Nz=Gu$gVHOnh`q>4kwsLLihM5p=fgaa0If_Tuugkr`Q%UPn!wW<%+GwWCy6;KlLhK^?SZCW4aj<Vu9e%*cCB{#o(MD`SWF1g}qi&#1y$;Adsz%Cc0D*=2t7wH-|_n}96?}}-$?@=4o9wSBNhj|phM$N;7@Bga@KCCnJ7JHW;z#5$QOEAg++PwqXCpwuOI)PUdL~<tOJT<Le*GbbaL6zMK*J<~kiZ+0G+Epl%u*fa^c0zNgy3TZY3NBVjHa@RAj!g}V6x(N}>(<=k1!k0(R?MHeSDTnYb2N{UqV7sr02h)d`p1Cl1h{qeBQpCO%o@pU=xFwSH{-VH;h=zZa-!pKGP_bB-*&tl^3DAmpJe*uojo+M6DsM&!g&hrM_26tJf@Q7TxftQ3UC!oDdboMi+Aj=2OmCzZ6W<+PvMM5;Ck#-E3zh<D>4{nU<O-TAJ?(nq#w2Kq?}$F9DG*U#m4j<?CXg|Ojm$$BAC0^LbVJgQ^JKTgFn{8%S`I+q6*IbOgz-lKdiqGf3@34-&+e^>&0tFqc4Zr{!}y0B>MHME~Wf}{OQnjwj*6BXHt+fm^JF4vAy<3y1J|YTB~oJSP5uzJFt==8yfD)=};H`L=BmcP)Oe406@v26uA}>y3JQWr~r<siUU1`UmCS0)e~7qK`4+nzRKxEJJI8}1_zjbsSqGfrrI?1WVuqp#2b6VF@4*F0Zk-Xb}kSH2gn<^!|Z7wJe-&*MJPcSNmznmq9uBFu}DNoCLJG1s{<D!+Dz$7K;A=X1zH^BuC;bB{Z=>C?Je>;+=(j2=}Ucl;+F~kWe@?<gube(43FRH=4`o94HlJ25UEgg9QCk5i3ZSyHk%$~`O0lvtyHw<^Q<i<E9WcV%0<N922klvb}w?UM&_ec^`F4qVQlt{INpRq^UF-kcxAEEh!A`0LC?dQR>x%kW4Hbc5kPTZc<HY9PFD0&Gapu7n^Gs4WRgi!-<uxMn<Pl_-0w_D^5^D>v|{0C5gwwAp2Qw<t^6UU$~a=zKJuUPPR2_=*-mJ9Fu}UdekfnhAWz0tOM?3)J@(7jDzA|pNSCmUOge2>@4k%iz}UqYviNUMXc@w`_;w{v7tX>a_(X(ZeDoF`n9tQku|G+eShV|@oW@niZ&9juO{4x>V6(`!?Kqt6E&i1lCZgLcF>lCRIK$i1XrrZ7{c>0#0M86ExKPNFR?G$5=!@*nx)7y*{r07)LM#R8N+CNnl0fq+(s+PafNb74DF@&-!Fk+oQL_9p%oWOTsqTN6%q{Il+T34XsxV%6R-%-{((O;6r2?|d?z0(8)j*dCKWK~=IetgrYgoy0z>0mZFM|Dix1CWIj6VFPpc5WFD?%(nk}SD|&9W@~8m71BvN=3ywL?EMUBY+w9XDVHO8$~~H#0t5uAEfM)y(OOyWCLsUUHBp>_+O2dgVtNs_xMM(;Ns1w?w7(nHu%gc16v?&cLFNS#768rxO$}X_{8beMik-2U75}EX1~Fo&~)l9?n7hQS$ocK_4_b=n}-&VmWD_h&<wYkx4&c7I3YkgHm^7!n9Qmf~{TdGf{g_uuDh*o=}VVq|95}ndZ~Siq@~5-SnP7h-^T$k5>MPf&4*-43*#fbdO=doPn?C&3f8AiMtCE5T4uqoCE#Ec^!!c_g#><eXW9ehbjP?(cCFZPN#8X(=!<Zw(TMzM_P%0_X*+7-0%B&Z<O?dSw3f<vD)A0XutLoRc9-KG9X3p4I>q^lpEuQH#mMMy{^-Rn?i7wlO^^8&6g4RL{w;fF)?oynRevn=jl^9(-P$~<B17e=`pThH{*3LOMw@5fv)Cm!yJ)L?VGbE?9K3cRU33O<2fEn@*0g-<SCZS<Iwt9LojZzvV;_bZ^N#=5htL(W+2UE9f`-HhDUMkw#oG68gFn=hE!d=N)fI)Enl22E}Vc8l>-lo^y`iwP_s7RA$O3`1cf@3&zlRN*m%7lPj4w$t%EppNl#rs8Z!63O_qOPx;2b=ca)ltZy;mPQy*f2vp^F@QgP9wU9fs?h?k7w2bqgF>VCI-3<|Sr9s~TlCP3*Sy|klTR(j(NCzz$k@}yG$#AaDM_RMp;dW*MpGqcyeRNy(|&xm%|LX9qCu2z%xJ77;*7?iW4N^5eBkTgTs{Xe;sCk#|g<qcfTYZ51k@&Yv3X%g<bmBmcOUlktRb&9w-%AuV;PB3|>D8e;c;J571EaA`7)QVi~%;jvejaUX0fCrj-#&;`KFvogaN$d5_Hri>9(7q9}%wbkj5ZJ0U*IV9d@iI-<e**lYC1!OktDqd~o!|D=FzM85-d6<liFMEq>N7SB^$+u;d4t79k|mV706q^#&|<`1t5}4`m-krnS!X<~unBNUSBucBwzfeMsj3Js`{q21#F;G;>-mfFth)k2^8ljvT78^O>`{`~JtK0{szsCKNVo#EBjVbA6Wfj-Bcj9KY>8RBvWDQPA`pVcJyuM^-AkCn&M5z>E>6cOUh-T`Q}{*wcPX?+u>oFBkW5{xy}q}!<tug|x(S|4x~2Ib!}SxuhTC^-TFlU#mtOr5cBF+6|1cVWl-S4&J^XUg{rJ-vTxZj65)tE-uCkZBE9jT}Yp>E$nc8>6_lu&H|A?6NC!+EE#AG=rv3{yOLDoi$&X!#Fu$O0nHYplhL#ep$inFTMf@>Ios}BrzdWl`axk`Bn{IKVg@_EC9IpgOwDX76+>3w$gl-HAD6&sOS4*wdzH$Ww>3<ng+yqM}|5{zus1<RO!391ehDkF;akTUl_lXz3^VyUqtz&k^^pUe=#XpR9*pW<Uct4CeKFi0Wo)kQVsi0`sS0bUPyCaL5M86B<=m0pfvuo4W`?J%e!K*_2u%Ly^p6-#Ny)Ht<pLSpsJPLP>tJHeE7g5;>YGwcHtS6%6$jh~+2k8y{{k4b$ECyc)ntTF}JkWm2jLTBDI;ZL3PKE&TkX`kq%yIvien?V!@Z4>&?5J(vDU$5QFaX~@|TB)Ig*x+guJRhkykIwlysaTC3_OdwU=z4)OxCJH2^kHSZv@If&DxJh<aEWz!PXncQ;t~|SfC!%QH`$;8TbNV~aE~SD3_R0xj0E--OdEoe!`Z)%bMgC9(&OrA5RZMofM#ot07F8SXQ^6G&u&)5ra?O>$Dj9scL;|30W^*l8+Q<(H%ryz&=MWj2_PwHzP4#B{vR1h<Ur$L_ai;n^2xE>HHkC@F8Qok{5|}?St{X0T3KwbLBLcW%!n>Lq-VT`jin_hOTU5+`?;?=Sz#IHl_O1zp?SoakbDx4s+S!zvc!76MX7)t?hD-l+%uYL=_k+k&5Cj|X3G$#d)_PKg<UjdkeOd+_2bhO_tfEg*fUJN@#J~`iSso#G>;||(0QeSJY~T<vyOYv=m2oFm;O3IgSKq=U(jhg_1mkli^`skR%PIxkOKRalp`3$ZiD;`6-^lyTgp7g%zVUQPhJOnL~}`V9N<X8jbS<Gn316w=L3+wV3u>_OpMJd8fYMZ!x}E<@m63Cu#ilkV|6!}NYy(5SahjD)2P>L^yGsFzzq8V3N>e^JEw+!-vze)$GfJ>E~!v40LWI7yZDlKa4;52q+QADC%Lc@ALxn~et<d8w;kCP;WaOipP3bxt${kDA2Gm-a5mPa0>n0TR@7C2Lw=@1&Lj9#zYmT2^poJljvsqCNf}HEg+NDMw(&_LP%3=!F;n|HX7(P10q2VfMpDoVxR};zg;f*$KS!k|o?Z6sU|}~*2bRYmZkx-G%+e{DX(CJP;m-;^9(geXE7YWs_UOB3og#0~sG9*z%S*#7bR$2Ef_7>j*<U|Up*{#qNh9A;F$`1G%APpbSle*t<)CA#&v3a8PNuUaH3?i$E2dh&Yv;sD%i!!Bwp$4P1EaFhm8Z8ObSWfc5w6oIPtu8crD>(;FJfr{aiw_S5*_SVt5(*6D<~a3V9iVa%Weow1Q<)Ibj^*AveCtMZiDm64j5w+AuYp6PCW9w$qT&gMyO?wNSc;c$0z!1xp?~lB|MrXMU;S376+5yGJW!JPZAzwwEyVmiM&qKu)K?}q(~jJ;yAzLY)?BfyGA}{DmY}_A%{?}OHXdOL(EB&-=y8lU;~6%e2j<6OYyhh(MeaObY!x1SE`|s{nVpS@$$KRoN;w$i#~&_`e~tSeOqY=XL3443Uoqg*CEE$yGymrd<O05X}S<jwqdTrnJ0uFfUjaY`)JT|z3q;FE6A$;v3Jyu<qnH#Ds!Rtb_O_S4CAQtbQ&8J53tx`1-a%f0z56U`sb3}EZm~yC(e-+c-PcqTQrD~l57Kr$JUunM!Ibx=2KeM6CD}KW|Z}F-JP0RKD)*)d{R8&Y2Z3)7(E5{7y`2@+l#yiffcU+w>tKJKpH=_4kKtnG^Hhag_NO_MCA~B>WGlM{qZg`1DY`HH{XQa8wcEh69~%%YDCUv^LSNMb3PddZ`6CjEQ9Z!`?fLnuz31zPwK)2KeN^Ba!M0oPcz+RfmstIR&`NiBG=u_#F`~^G(SpyWJAyxMOEXUlLm&`;fhWP!x;G+8)RzPON-Vo?I&+^m?{!ISJ`wgftcgADVR~pv1SKQe#2bKtj|=?#@Cbgw#}iy61lF>et2kJ=uF6r{rLynK`d_+BVy}H;JX432#Ld1T95)vo-$u>h&lD23JvDU9Ygw{<3VFBd#r0icj#y-$K9EbgG?vi6dUeVqv&|f&2w(2fGP;PY<+=WGvqYNVnu7mInI#ZtiN;GT>hNF$IK(f#*bq4u-QYXyz~c(n%p0<Ny~1XWTY^#D&-N6HCOJ1C;G!$$(o<5>1z94;H_#3P7tT5)?MX$Cg*RaxBe0v<lWY6zf}*8-fLHsJjflc=D#1LyfE{QSXvNa*m`jnYeCmwC=@x$<l0Dgz*nP2yc^d8FOEK*M%F`lP)hQ>DXhJ?fKhb%hqXSg93%icg501faFOi<JzZ`=IOZClAU8Lk>lcLXznCX6et4C0@CIJSdsn{FvF?|a$vxmCq3To?fVz@^@JF{KvpEWfoqS6;mW_$<%{S(0P)aAHWR42Zot;+(%)blKbc<o3DUW@oXAXQ5)aLCoGZgj(2Y!!c=nm|nsg$Zb?IfQ1{2~MbJL9t>FEC|^|NPyuA+8gzjne~A2KG9bT0}#|9#N{>1bQvNmle)V>)UQZT%mTmF_EW&v3J(%Wsh!c{M<6m>Rv~S9H)90AA@0OAn?i8&_GNWJC6V|6qQ#?7UletD7m9$CH=v)jyEWO`iFx$r^+v#nY!9=i|Jw!|DFWeOA>)VFi0Vg6ib!?@?JS0%OXS-g||~%)bcy0+EjhW@*wz#(H8yOi*hC1^*vgJOj`HT;XMcXjBAH!dRV(4CtQ0uAsdu#I|BrWjxNl4-U>X5yF(f(SuF7G=k8@)Mc|M}@Q&4xkK!ZKT9xbB75*{Ny44_(8h1NKA2fOLL&Sni9@q#>2hvgE)ZhwFm`+4cpCfmmjo>^xMr#DAYq2Il=z540mk?s;Y6f!%5Zhl6U|NNj3pM1mSSN69T0%j(1o=`pqP}T)0K-;5CWAFc%V7EG-GbF2D-qRtvrJy92VJ{OdHOVV*jK5jht<X?LSW{6x}WcEoQrt{&GRLXl;M^!c;9I)Mu6kFuq!A&6vcTg?$LxutWFcNe7u@&h8w1-ft6=ISTbxK3N%1jV4~WF`vo5FBhLZRK+rj|tDXqEW8*nw|3*lsDl5rtxg=zP$e<A%*s?(ow-*TiW{^<vnq(90@#E%DKJ6E4?dB<$ke~*vI6QMT0G*ICLAb{}x8a;p7W?ulr!<|G>?&Pv^6);|{q*H0ErV2H@=O-;hI(kP3Ee?5BtPRZ49wVt2e4GwznPgoV8C#&G33brFgOtK-LBy^NUG<iB`dsCg~qt(_UWb+4VYKbFMS$Mnt0tlGuRjRivu9Rhe-}NwM(WUo<znAxS8BPW^BS;|Cur}nKoGd!3#d1`0PlUVGB6}cL({M%$oE-!eb}Q9~71`it?fb4)*r}Z^5MwaS^GG4f8x2W{k*_(Jk5Vt1-1@lY*WH-#f78%CA4<W7}=Q0;MsfttoE{xK1s(H#SCp8$CYS;tl1fp?H-_NC)*`DiO4=um$Qgr0qGY+SrMW_dUEW7{aF&H_u`(>FEO~V%8HnVUx5Ql(A{fC?$v^<!NO)lIig6nEm)V>L(=pzi1N9(0vTfhKm6%&XiMQK^l$&nEas?i&vr3HV-Uu@|)RNm$?W>uz3q<XDi}{{rHgjeKY;c*#KCiV*{H28WMw+H}Be9&Nr=3JI!%?i^sI|)d@2ET(8tF%eiWWrC~^^)XKq$uuphA3!VWQR5T6<y!Y2D#l?`z37ajny<WPPHKtn0dQr}Ff6S2%$)Iz4>?L<aWTZf`i0KZ^mbOI0J*IRDY(TSQzNS@LDV>062$kE3cCMIaWNe9^+IqB~8g8l27#m4JRYwNu_}<0dVHfc>r&A6Wg(rr{fKyzZQTX7z#hWvx8q^G%X5^dO-nyq!1<`XdidI=NuB4<=J#`Wuv=?fY4e9&z+h+TBIHfqydTs<L@GT}7iCY(MB~;FIzivcG*4cs&Fy4Vrx+_-s*b1%VNSL&**3_2CVVhlUphxu+7P>1ItXz|O@`Z?!xweGE5J?5nz2UTj4<AQg<G>G~tMIqZwVQ5ut5#JLr{y@rrFy5R2?u*uSvaM8v_9FE59>9aK<(;{=R*iPH-|*;8uMNPyBZ*iO-Qs$d~UA~+^6~rpW|%K;+$qfCU#|h?AttDGq&V+V*3z+pf10MhFfdVVqc4O>&l)~>O_TDfG940HUuG`-hg_jTM<<lqd{$kDS2`bc;oVi*VJgG7bn!)%JWXQWVoCq1)6-*%wHbMtj;rMMr9^BB2CTM;_DKghJ}Y(X1y-hc$5Sk)FbawemAsoUOY{T#YKfk4YS>~^*jV{09K;qE8Xb6+-UsT18}5?I4TybJ+<LxrZ;~_a63~iX*70h&abw+nlW!^XCTd({5AonHl@3^Fv}mXONn~_=^Cukvog<1x#kg#41o}dwZ#F4+7yY`>yiv`m1?HvjB8*N=ht-tvYtUCwkmXQn7|lU%PTR|4pGpkGynbdyM=rB7Fby=DCkQxI0WD_-r<wL#gtAL7BN`41$`3|+$+wDor=A$cOG2|kIk@2u+(zdKc~i7!X~<`-9SoF))h3zXf3-hg-i{0mu2Nrzl(2+4_mbx=dhHow9kkj0q9T-%X!R6RzyaC18sy}Qn^K?l%<JxRNpS3zz=%`E%Gav__U8v2EVwzqEt>AAJWDUsBlgK#7r=G>mJHpHt8wU45WoO5MSW}`s5X=QwPNSi0dL(oln9%t(3mE4DoU@u!TrKmySGA8tH)TV#_~k-yPJ)2%-m4wLa1kZ0B>7FpRt17wdtL_qh)ERmll_@n(5yIl0r&PE*FJX;iv|7`vOUu_d^<sIO?EprDUYb^seWv0}+SfuGiNE0F8ruk?Dui$6-P^(0p{xF1n`+o9vDtguA0M4kwUkw2=q+nWen8#M06I_uT9lkb&lBW27u=%C&%1?|<4Dg~YH$6Pc4XY*l}HFr#WZWXDjgJP@N#bkRPvi2gUeHdv5DWE8V5`o4>IWKo?YDbPw0M_&?@74j_)!llACp+~dq6CqJJ>^7>z0Nt=w72r|qTy`4GIbG`&V%0XIQDm$SF**F;Gy0yhbX5dJbK($!$?P8H1TSXC4L~>%i5ersOGz(Y_iibR(f(BtGgj;%#QK%=xrxFgdq8Fa~j?*t^>GSAM?gf+G;nKvJ7ClF9@cyv4~Q)fp$bddUE<5F#+GnqqQ{ESl`~g$=$p>(vEzS2$qG%<1vki|G#Sg&i(|j61%e3q1C1PMR6@bFe_~hiXqb5YDfsdfQcbYsr|1{xEtIaUb|R_rt@@WPXBtWAm4VJ3qL3LS$k9}r!vvDay%dVHQE3T^laJ&D0dL(t)5NVO6mG=5%ux_FwOaF)%iZiO%I}uI_If#bY{Cg*va6wR~}oiv4i{^+Blr+0jZ9RlwyYd>o->4XuqHB%ExduG1H==^h$(siW+*lH3~IwAh|e<fm74rHTq@_nKNDOaHP;-cLD`ka`Gb#OwT0aN^#$9Bod*`CV&U=p+%?0g9CcbR^I7hkg3KPqW{KG@G#7f&E^1|OTH5twGI9zZ-QLc(zx6MR=6Os*Q{*yeRcE-yAN8YfJjcnKJGlWnZ|m1K}?eTs*|Q*;`Mr&`4skLsnv`Bkwl{m&KHenEYLFn=oVo`vAoMnl1BUP+Cb(ljF}de4oI+iN=Wg14S*$n#((?ZSDA&)%TnmW%NCRQ4;3slyTr$bwsdDGb5`JVhwm{Yxfrq<lb0pk^A=|qH1RnD=RdziK98BS%*44=Rf_K2StvD9K+~Fuv+H{rW(<nC^wyk<#o*B3FXe2M#^s-UA`x}_V9yqz_<GMq23v?GbGR1Wg*;=tEd}T9w~CfsXIW#XqJFdrNtDgIBUShsc4Zt9lwq~(A>R)UZsl0OPl_H4GUV~`AmlM-N9shNB5HRGMb1)#b>gQZnUy%-#sHY#(dPFaAx9jvM$xRu_i2$G6AG#e)j?=f^?mvBNGnI<;0v8E|3$kMEt`O~Qv~M?AR@EUl|bMNDz6<-fmEuZXbndMB)H~z>MRp6rZCi^n?V$qYn1mExzB0AbWhU5A;(4G2kG%=u2~UGrvI8QYAJtxyJ_Hy+ICTsaEL0)kCWlC7>7FkBt+H8p&9LC_d30jB}unuD0p%Yi_=$dIxVoP2yswFmnBkManWTx&2bl9;7}0-?bAt@HAEin)ot8Ehr4yA^+fvc*2tVZQGSJ@k6=s(P*CITWY@ksCKIJu?WdBkIY^{L{R4@QP|T9{%-hQU$GVJg26iZtfV%q(HbAms@9EAWSEH{UXuRw(X$@m{c`kys!6I3nQ~)T6{F1QYfsSrx4FZ4ie%4M>$*1TQihnadMPBbi5wZeFHI?UP{<I1$Su@r%)ewIDwG*HUpa_azNqET3p1(SFUig=Rs~OGbc8N~`0$0@2GmOFil|)47KkWJU8GXUQiW!wj?X>Q+Xj!+x^+ZgHoYKJPSWD?k^7Ww;r2#T<EKA(`*fm1Y{$@{N2g-TK(FlY*EFWjshb?ltZ_0<pLB1roj^D!zY&ec8^S;G9c*oFD&>Zm`XF0$c{ySELI#0b2p#k=v6doyiYSdc2DiY^o9@QyaoGaA)G>UkYN_Qu<j-~kE@F^H)%{eHt4nm`Xm%<LuWaidd61T^S3sl(?O&*6tL7Mx>uCp<Tf+3ZwPwDuotje(J@~Vevn?}VRD5j_#!#}@;soA@~ss#pD{Xl1ri_8zzuT)NO3vyMej0x4rF<1?;TaAkdqB1JWZ*tcFqGNxoz}x0zn|~Nom_?H2x?f7&I8)TR`0tYFVW@w8bh~h{G7o6f1DjCiEAN+3f0BWCbz<%Yf<}03kQ;{P7y`4rO1XN3whXa*qwQXsR1Mt`0XxC-_K+fi$HrHxAHr*{F`aaR)3)QWx~;Cs$Hz`prfn4I@a+CaFP|co6h~pAsx7lLp{;hZHA4NU#*c}0?ywfaEqbX9mx!&}&Dd!>dl}2D*UfDvKhbmYq7Fde_*QiigmR#^+KXvv?=N;PETihh^(<!$>|x7$?qqm6^+GkW2j)s<Z!%EKGGG+U=3rf5t-{u{^U>8&WXe2QQG5vAO28cQPl=i1762G5>J0Dv@zX0_O3L@RSAllZgMu>dZ~N|`2?v2<{{`3-a2eV{aCkyx1Hl$O#k_sLbzMM5H0D_U1K6DHBTCeTJ#z}NinL?marlZ?*t7~3a=I%vSQ$t`udqP&bhW}ED-q@)sKM`#Lm>tAa4^CC$eLn8d}KSioa?2~TU4@N<6F;+vu9>QnUrmrp?OVJD?7-JT*Ea#6&%L$KTSSo?i-IgDwPb0Fg9trr<9C0;dw^N#!zSJ&!Z5;;lMx_`{X|78V9kHPn;(X9yXI@)<DE06X0JDqa(91CFLJ|k;lMKs&)kG9{CGHm>tefg0Bp15E@+JH)B$5U`%dN!`}n$i+s~%#TVF)z0Fl9$FX~Gk(G-(4$B1=Mnny=jcn0trmI<8_!4-`Fgh0*RE7%bW?ON%1kwssJ#XMDk&?Yh{HZEexQZ6vZ45?2iT=zMY9Vux_n<Z)P~qV&&@dCsw{%vo*TZ0dt{|1Cx-}Q`&cyt-W4M|)*BsywM@;3)<m|Yc#yVkKE>dxgex1EMfTqB2A2D>Pv&uMFpmLqJLsGAq#B7bj{Qzvxw2B^I&uvB^7qRhF9E;F~;Q5+YFpY<tA*CfTu@86mllBgNk+ubwSfFilAgBEYL2L{wkF0(Jy3>N?Rsz66D0AGqAvJ_gVJ+&!W17Ehnx<sN<r>~DgNh`Jxg5J~&Q9Qsk(xSPhq{GOs*kPv<`=4=v%%uQ(c(sUgr4RLS{+CZYbxcQTa!~(NFIq{P1ul1=<1A8ANyuZA<Wp*&J52M!<sA9GEzIqUb$5Q_J2du2&*M|Cz~tziQRmE@^^v3H;g1CZJ{*sco=k_Qp837_7-B^JIG*!$v3p_->IiOyC53@s^4&Z(>t#J0AN~7=}LH+po0pj%uzYCWbRT^L82aX%<dPO;~_egfUM$7ENO*UoZ~X9d}#yZDE5vi`D<1qLttFzfwY^_*}${gkbaT+Wl`K<xWS!l8mEz}Jaa13bhm?QE2s7mwFS*a#>rGbW?xiZ5O^4C1%?*AV~nKyMSmGIthGK509KA-O!y$}gD{Lb1SM0SC1}fpC^U34$5Ub+0T#07ypQZQ+SdB$(0A)*K!pza`FbkhSy>|7;e0fv{$d=iHp2k^M~gX@hDTPbAKyDww(#3ZH49%QA~>+-Gfu}V4r>GmfOYHvReLs^c{b#yC*Vbv)%kzXw(<9gk%9y-v(5VtRMnQ@KE)+tZPP{PbN}&Zd_u$l=kLt^XfiJD^mUGLN$Tpp{5;(T7L%<(Gq0ZCB1yIS);O|<;d6w9*^%kywzh?5Huu^MkJ)Vr(_o3Cpqw5R?s-*zB-c}U=+(K*uKPteW)IIxb1;j)o3>?guZ6mn`4cc8x4kJ`V0AQ_wtK8*+ElD=Vh~8k%aO#1z={9PnIcnC48?-zKdnu;j>hvg8M_87?;D}jg@UWr779MO^$KvYEp94~7XxWby-vP|l6X1COaT;dfxq*GFHnp${>O&tAc&MLyTzctYfQ9_Xr0-9eH%8R3owfAAueXj`0#j46qxH0oNcP4&$`G-hEnN-6@)*#$>kJGPML&HNq?;lrye|L23nhB08kG2zy@?mAC*gmCrADCSly$_#T^PxU<;_cgO!$(RH{371pRS_pcM15d_KekH7IA-540Mtcz6uoWeaxyjJMelweY5Iw^^e0CyES^OB1{j_47PuWJWIE)1NC9j|48KiM^zH3s-5#?)=r`K4+w|e|=V>+0wdwk&L=X^wYp4-I{(wo5Hvd$=8zhJcRnqu|w;9)!}YqQ_Cqr=>Yrbfr{G}YodD>H7~#_LMBz}k;*<{a2+Ttw~9oNMg>QUo^Kx~3mpqMw59A8Q8UGB)?o~=)-sH8jjD=ndVDL2A*ARAFmK7Cu}G4G>emg)^tTTAWy8SKw5Kg>VEsJ+0)OP}vyrX#Tc_4mfrjSJp<B{&yv!wIOu3P;5C0her5R12P;WSAQ={8e5_8lI5_m<wfl`vAQ~(>ap8~4y_b-Dr^n9{0>U{$KqjVYCS4EalX2W|f!lZ!qY#H^L4e#HW1=_jTGB1G%0leTN9L!(ULjS3T1Kh7)rrzp&^XdBxmsTgUAmUcqg(q);ytlt<I;*HpZdnhqB(%5{dCfX(AP0J!cC`l661>Fe>c%~in~*DgV8DikhfAsVx0)cJYOLnOE4Ewmyg^=rSN(9nQxY%SHt^sVw}DsG=Wbb3OX>wBtu9QCl%gOc&Ix0q_`B_OoVo446gMPXFk0(!5ZXPkIC8LJGh^M}61n9CUqBxs{-Dyf3Kjyv102leYQ#MqqF5Hh1EAk1SP^U;ffSvLPp|+Ved2I{Mu7%0ia*dC3@1u_es53LCkSRFDV3xL?;yVW9trRtE2=Q0!22H{-IsHhaEega*(@&Q-q<r#k~$V*cNHi8rw{^44e?i2T)W?lL?k>*_Hs=76YdO-;)?Yv)VA~@sp8DdNk>GjafQdS6HP1^QtYFyJF$DVx4VS~Og-H>AYqRm7-f_qKs7czMN}iziEeNPZgk0>i)%<$UAA+&RemLeGIOQ2xBpM)Fm#k+7)+nd+#LfKM&gCg)1o`7h@mD>Nv_(=8kgU2dD>dzd=V$_0wiA8f}78(SqNOVDGL+8N~9??`^vmS-UcW+YmsxQgXlpZ0Evj}=K>(wM#6d0x;=n&HWN_8Ie_4uOt7=Xj9<)HW}ubWil3sqZT*8Llh>N~0KjNf)3*hFKHv?5B_Ieat#`0_ZZZ-wN*Bj*z#kde+6*mdvYPdEpg)LOAj<L?^Fnq5*<YR^8j0gGKjW6KqSku+in$nOO%Ho6P+DxbIUa$?=Ou?zXmAvPo2R3?_B_3iZuw^DhLb|!VHOZDK|<kmL2gt|8qcO&6&1@}0Eg8bcxzwQ(jj{B$?{M<(Mf_>hK^sQU*8ezfk{y{kT=Jc5_Y8f8yr!a3ZR0Cchj6E$Wud(rqk3Dh&lECw?Bk>)3I^+Y?ce#y~b<@$;Scz*?gdA#rg3BCqH5NB(g|pLl}_&#BbSAi<JB<$fBmxsu4L-ph2bS&Mksu2`x=HVaqwd@oPfBuqHj*5hQv!I=jvuU8S5b`?Lt{+Ov_fV9^`@LTs}ZKFIqIB7o*mInZb6M0B9Mq<qVydbG>J07`X81w#!+coVjm3UGVUQ1tOLKxbIK`P-?~0R@OjlGjXA!F-^<by+<8qhb$JW!`~NGpu_!&<Y`ELNN`GHg>5~%SGP;4E(+u7*NAP!;d2{(nw5WIHYrWEK$ZUL+k-&PCF7slsHj4Kom${6#f4~DH18VoKW@ag|v2xZxm1yBb1=A3ii1mF=;qeu@~Vm1!JtKC_#@E<UR=uRCo4)9&v_{u}Gk~V0!6f?jn5tLM+}Gr;Wb1!kfd`1RP}pG)keP5TU{+PKkdU0VCxP1@Jw1o4MtA;~oXiLPBN<2o*F0%<29`FXSQ7?vhjW;Z|8lb=O2x(pay~`ao!c2^)Unj?K$fFNO!sqN*#5hf%8>OJcDP!PQb>MoM5^w1$@WE1$=JA2>X^eG(mE6RkB`$wIOQ5Bx$NB=2C!5sj@3s4dpJP_>XN5{mAgfLrALpj2?B5ucMR4wyTEc4y3YYp06LTGPJP8EC2ucGM6oO)RD)Y(zAz5ZMj^A;$^N<2(gNJAVw<o?$%O2r?zWT&!X~x+tv>;VgJ$BL$}4Ei^4WKNZ2#s>&1NRkclMylxJAU!@YQ8pkt%f?m$V><<L1dVaCL0)JE`7Zp%n1=mI?GjNuxtOlq~VR6T@Yq>{onN&rCK!rTvkY;(n<pqd~@J~8WBV#op0#7joXEU?q>jCcF#~sieElfkiKUoUvqn2npJ`m(LqJS^6X~<wqf|I$1tjkK=&y=vmd|NuaM)Fg<rb-j7cqe5I%TOY+;B<2?#ki#0NeSPNKr@erQ5<K)+Q9hyV*Gbnix&__9oPq|J*gxUmXWP=wuh|C=W`chcBte?93H9WrHlNI01$dODg%K6pQxaqxD3U$ycQi_<UB7-Wu)pn#I6pEEqw4{H9DumvyuaQAlLaQ?k8c#(xK!uyQUP&a54v7cEg37g<ZU|3l8PI|1bfKD*a*|4xiNzM2oo%<9|Lff?gX39qnwicN;kpdt{}ontW9?SC#WH<00i<ny2(RAnFxESfjQUIEj{WaGxR2BE35^UAvS+RuI1HL?cC_e6GNFTz_^vAU$;Fz`W>Zd+`N42sE;v5>kcRIq%#$-3@B9c7F6ys_yjU2cIMr`A$ix)K?Ii%J~BFGotNvKIK?wLnINc16{@55xBtnB*4g4%q(3T#QM+3_B+_P`g<!X0#_4lpbwI4mT+X;xtxQlTqjXU(r-|N+B#f@{n_Pok4YIh4Py9IA-R~15(jtZ<m=tb(gF#e$llupEeoa*6O#6E+h{9V0XRQ{XoAbB3_(CkzK8LRhpVDl0Co3BPhnK$MruoWz`?WKAjc2Z4+#NfbDGyHjNoEQV3k`nBlh$Y)McrN*ikACZB0*QhnF7?i;{n0?(>fuA2f2!`6}RG*Y@A*Ck0%_#T+Uvw>!btySL<=@6xe#<4WTdl|+W<0C?V{DKRdgg{@hZ^VuIxfD%7=PXymA45a@7mkwJvUQOu*W;VH;Aspwy83p$EB@+yx{!rZQAZv^+<1T5Fs(NA0EA^(?n$-CL&W&#i{PZtmP`!zocUW@%0Hwols1`!1;`bvI2VHJrPS+whb7nbmj{d!i3TVY>1NPsb@9l?HL^-cILZLZI47lJCaFv`DwqSE@7QWq#1hnoK9`;7-##Y?uKl$;I_k967#yuWtD=(l27{Li-&C))3+dK-3R{$AX<Z`=sIL2SeJCz^Ep{PFN0alaV0uqw>i{`~-H!9<-=f*U?>;`~J2!&Ijds^N?iK=_nBiAKntDVHhp(KiqYs-Xf!2n2PQX~G8lLkO%HHnw#W5Y^6ABp6ELIbw)ThvI<u0_c0`yc0o@Ivb#PYFCZ5gLlve!)MfWv9%xS7(j)pP%?Z^_6Q7gZ4#drnunF{ma%;UqU0<C%A0@XkAuakbheyVeY_t!H_g!9(wMAlQVals~7oquGbS#CXO6Z)PP0y;k;p|xPE=C8a+492wVI%#pVtZ8&eL|63-`>u0G)_5OCYM(PCqA+7;cJ(gL`AGJLdW^ldpPcK^o-1PgqOxO-a6XRBPrz~e5fzakRyfBqr}AyUKSz|9*CPp#q@-USMsOc)ML)J57>h_L1*fi@05D*VZNTHI?|z&LV+Mm7el2^%BNkpSgHm1VYvY)Mo#a%lIe_KKh&vVoRVN6TI3d5tR+Xg!z0JgL0*V)%>78O?6+_6zaM>xQ0%xl+}iWTDe-9SEM>>@{C6SO=88DM}!VHc1P@ERUG0dtFF%bKt;<)FpO1`sr+L>O60gJzl_?;aD-ScQ6uDkd4KwU`W2<#~^G>?+<i$x4i#{2?gKGY;`!A#?Qt=EOC3$4-}zvkGwKAS~qnn=YxkwV^tA;A7Ezf9>D%r3l`>M`o#ND`?cpI4ohk*#j=P_-SWa(F@#Tv$nkuHW_+PE2d8pPYA|s9jTY&B1mKJf1joLyB`{*K?^XP7pczs+zVr^X$DroBv&?%i0>CKo4%o90x|Akz7b*}mzw(-i#0RG3?W^yv(zcI649&0LB7|8fWOd!hhRN()cqfqxM`NXOuF1jgMV0qpJv3oi?ZPV^MIAvGnt{!_%5q3Bv>k$Fc^Abzo}nCos}EJ6tHA~wCWGd8seU$HBXzz)u<ItE&57tnnMHg~G_MS45c8AyqGt^NS^MhL`hoi6@2kkgju>j(39sraYED7blq8Sat~IxuZ!)>A0<Vt}1t%Y9WGILAYtsotr0f3~V+DK*eL5_-Th`{&`A_LmtK2uRNzM{TX8mdh35|^MVf!+Qy2_NbxGCL5S~}p-lToFQEpc?dx=vSc-#EU-)HW|tB{$=TI=&a5;qOKiR<o*_961`YMm-yt`qWYBhovA76bZkJ!5UzzklVvVR<8bheql8=Hyfoatf#+0BPlL%pqW)e)x}WhI?iSgGEcBEe;qCnw1Pzr7g#kBoD(aWjC)-O`&I~Pv8|?Fvl-Ei<4F#+qhP{kl#9H5-{sZ^uJ7HT;Crwfr6=C48G`~-%1^_#&ToqPp4d`7B=d1hNVi03%qW2S*HU&Qhi5a@2uAN#A%53cod$*pf8wIXmXp3P)X|4japaQ0(lGQ^2*|mh62-RIhmX7E)Q@AH;6-FGXd`!s0czVg9v%QEuje-%##!;X5@96XyUf?I#OG=`II5gz^8if@{-i%yI#CIdu<C8#Cn;x)E7;9S;kpu#@1T?YNWH?Mbf*>mBonmeKlMV}T%*hklVS?fn68}_nl|#PlWt;tijK8fV&Nn<qJ0u-*CWouu#)Mg@cp}aqaIu<^D@UHJ#uY;4Q@9_c;l`uSBOqER;ve{k-tIsb;*=MP(pQ4R44@{OgCx5Q58U~pUi)BE53{iDiP3%C^O~|GQ+HcXx}#SF9pL^t1lJ&?=)#(#_Khnl~8$eVBlV}s`VWM)Y_{6dBU9mBWJKdQes`om39$zX*bRK;fb*xDjZ17WR26dX4&~4a{HEvYLF@$Ow-zYg^G(Jl&|D%QOd*7Qczk0ZhkRiqj7@Jf!Tn%M6D^cvq5hI8jIW8+5(X3I+Qpzi9qx^Iwx&Yoy7cc(uK`i+m3Lx#iL6h1H%=+m#M%#e1CPk;lMPE3XPNaR(R(LvOc8H>Yf8YlWCjCLsc8K(;mk{NExQ5JBme^;6B&GAYZ*!Fn$ew;zaz}6Vl`=LTgfq0<Ug>Y0MsYuCDPxLTQDa8*gd-M;Zd?H^s$&X}g!~)bbPo_C?TG2EPh7$#%n3z5GF_jG&WPxp)ygm~-Oji2>osfU>ywuHlKnD9Zm&urr(tT}79I1sw)_4XXs_3u{B{m>3iLZ4-QH>qg=8)?9Op?U<~&k|r-nL1ek%==}o)z`-!mf!JcpXk4r;ay(L=seBT!nrf2;bec~PJYr<*C-gwnl9)_S<KSC^(`M&rtmCxO#z%<G;H*;US8#=K>CUvNkNp%WIu;wxg!YiR;@xRX#V?-ZLM0MQNM*{pJe(~|5zLV-2Am|i|NJ8ayk`-#2N6b{sKCJ*@*bpDObk4&c)4Cer8lRxG88YTkQ^1^mk_ysh4I$z=|=@ewPYhz5~k+Hg^a-FFxMz&c%XR+hlNKv(H#%dAG~{5SCSoU+J*#=JC1iH6W{3N|I`u`Ay+=x4pL-efy|^nXNKcGw>#jIj!a)-P#NqN%ZzY>b6oDEI(N~lLpTnai8?L>aPyvb8fQ4>J-sQNR0Ol#uCq?*cAN4IefHqr9Cw@QWkufv6XYMaNospurpm-5WO<n8n6b03Fiy#9okzpgfAuZt^DmsZuAqm?a^r6p1<3bSrYegCI%?#PM66YUF8M4pbD6RtGXAI6j60nMj+_Y0(<ggoq3B#3qn2^(jhQiuoH>~Imo-i!SE(#PH0Oo8zLyrdCCdL+m-dL8*I%9HxPL)WyOl4XRhDf4pExhg0hdoU;?y&O&w5O%ojZNHU2vfKjMYmOroCsiYC(GiGN_e%0pbn>jRPHN9R`TAVphT_7)BwK;_6JMM))R0Mmh|}@?YDvG|?t&ToJ8N#gX~eW;_&-5aG*mB+gb?ocJk3^f$I!PRPC_GG-`m3ERF#lXFyMDe^PEhPda`{~}>zTfe#F^R(c8$ZFH_=&pcF<FP*thELle<~nY>sc{Eajun2!?R<8(C6-t56yUz)a*Cr;4;qy#trbo)rr+%ZaKQypJBd1O@O-aFw&PB-fN{b8UlZvQswIxess_O0P7tdFOZT!w5;-IYlZ9Kemf^JulGo&OQ*$Ey{p*)wI7NA+R<XqITM8j+rSI2PMTjYvHBoQ0xg=J0PBBKy7Qv@Zb7$NkTTUw`_a6n-)~_>z_tQ_?uRV~H_@n5mfB|1C3h4AWwCNDyJ{j>fnfW#qw9&0JohB_Uj&MK|qE1!sXqgFrp~sUff&Dp5Kb1Xb^l_e8HI%w|a&BD+3i%tzqVYA-H2;ZEB6DMTffL%wVordfM(?`SaTVS?-(6bd2n24d*2`W8qoVXFJ8yYD|LnIv%7IJo)!u>AJ!Tw!hhhrJ6|8Tr=;gDUatd-&h(ROI(tCl|D!&58#w2kg;14knlik6<BdYQhvhyS3`YL0ssJz|yJw;KGcY^eMU5T%ay15kB@l{s;*+$2<Y+`I5^Nz5HB?w0qJJicrXf!nz{uMv;4rUmK38S;WOBprEl{D1^6cO}Dc%Krv1+MdBk{U1MGRN!kj=Wk_%6ubHh$;Rr?~DJyJs}qv4|mn}A14@t4ktpfR%9CI<Vd9V?rEn0Cy<i-_DjEz3G>x!GfAg6954!}k{L+2WmMSRF9BH$3VsD9-0tT1nke)_!N=Wv*R7&U6d-WHJI}xIWT4l2o9MVOR(F{mQ@;~|Or5QjcTpuD^gQi`;K1%osGC8V-UQv+GE5bZmA+~c#ONeFk11M^LUhaI`*M!49`|b&$c^&JS`JzhC`Z>>wN~-0>Q+xOJ~S97qVoAvO~|0WAXuc6F^WGBPX%<x;>B6Ic=2)31i#=M8NZ;eYy5F`wTAjP!$<X^V~F`DafDOqkN%LmO2Y(`08i_!V$gF_6aH45@$~Z1mrqj$+eLPwJsdn_?iOOXv9LniF6Ml(tI366{vhW;YS(du<5G0cKyry3^mc|pxc!vZasjn5gOksJu3Nw~s<eVA!-&jV%(D1`SgdR};*-CVZ!Rbh6LS7Hn&*c}-dOq&=HK~b+F}$qSPUYQpHEf9+A{@Z9R5zC3RCO|P(;OtDAphG(0Ux|<rkL5v=ehp&s``6s`MN2jp<V{O1Ey#y@rlcM!53}kKuZ~>(u!=O9(Rim4$e1Jmw8}_@iq8y@TF$t~SUQ=ReLDDSILsmy?p0Gn{cwIj@m-6jS=;Jmr{f2jD)I0W!-l+x7JOji9HmTF+zSKat4E=Rr^ly^YBTaBIJt5+O_(ElaMnG=#KhuJ@L{`6z3FFf&xdH=fUVX)wq>?zjsbs=s=A59n>jVQs$GzZUi$`){`8mUN)#Wabt}yLrt(gWuHfLC@pHV9eH(#8Qu>T$ViuUuJU3zE;1nekm;;xOY(O7?^9Km10O_$;ku*X_lxd+DVpUflD-n(W+BQr7M80@dj?f5P)3U&FbxnV;`1-=}2{Y$$gFL8f=R^L1nt#A*8I;3%$Z2BN^UG!JMpuYrLMH>US6X4HRJ3jywJNS}l}l9=KYa_wGWz0fv5Z3rn(5S{bnc!l!ntdKFw;wPY6RMssW>X<S+iDyyTsu8jCinWYw}qw?2((I%GY8sQfrZYj_O6!4cSzo|B#7VP-6|MGJ+pCq&^L@9V{%ZW@4K!^sYmwKqD(u~%IzaQ&}wtx9y=~M!V02)*)OElm1QTdZTH#f%%dU-m^7uXr?_>Lyk8x=&K=c0y1OStA?^D&sZ8ZaFb@%^h}`gqEABZ}IErs)sd0K<@*_$G?@Q=B|lOQSi28R&##dT#wPNytiQQ<wxOCK^vaNPdnl`ge?L|3~Or$K*QsDT!Zku_{)N;fByX?>PrK>syzlW+5JXW?tG6^s;{#wAl?BuEie84m8M(DGN0^mT+wqErWbTB+!jhs>7I#9o(p$>@>R|-Dj5)HGum%UrQ$V>nJ=`3m~d{lLFzu6Y8tw%Do9N0$cZ6nnw@5CbEo}sjimQ@Uz=yHM%G6dmF9yp$9p|F&F{5A(q&~g;FxJ{h>ojLGDPPKbxMuSrLEgTV`Ly2|@fQpd-2e_sYa8FEMkv1uPjixV0kTPV$H%3Y(@-?Bnk@YJ?!PhuwjRrl!&{B$6hq)}!oM%mFwCcaGh}gT%5@L4dkC65cC%*6hb#MSeHITjl1#;N1NjJpQz<OqC3k^WQjz!~_9FyPQ-_fFNQH21nL5e!<IE(vv`;#qoo+eV6D?nYdqJeXwQ>I@17zged?Ig|mf4j&-OQu)XgEW@H?SAK<Olxs$B%2&{uF(`$v*FT!(`6c2d6S~9L6^&01k!++~0Sw@lsAm^!pW>rvgv8ZOBT*8PDN6WTdViUC7-lWk?6T+ug?JPA<ds)zm>469R&MLIrCy%7E2+}3;&6Wt1@j^%mlJ4lKf}O6igdp(nEF+s0OK}-VYwkssC;c~CkA|}k^0~IVsp`kTxkAuek|e@7^r`eMIbrr#>ji6cn-n>;^{?zVQ%M@5jY=Dy<KVwaDB4uQU>rn-U^2}n9NoX8=!WmO$2<H?uppa)9mIjfLX>wx#JP3q3__d<fXnh<fq>-2g8A;#@S5)p=8Ila$Y5jw_+H87=O?g|8z1-JVkak>AGwyCN4;$|A`F7LX$nQd2k>+$u-2q4ZuNHuxWP1ch8Z!-)O@p?bO0zf*ZxsEuWU_y@^UV4ug5SMC-Fc|Ze)9H<;Xh6awot4uK5}cJcr<<V$nq=2fiLzRSzqdAy!{Yt2!YokD}~Njll;xv$uNPBy(`uz4EWA7W3++Nslc(xxq?M##puPsle0LETUqLlr1x8cIi^&$On1<>Ja()_CDVu(fvz*)Z<8OdgcU9qlfbgFH?^~eNd=+a>rVwr^3Fip9v+je=*|`pXY{gz$LAz^WU4HpDd7-np%D0L94pfuiWH%R(CAcTv$Fju)qNg*TFDfmIs@&!LlB^j|`=p0&kAk|7~`5E@U51TM8KhZP`BWs7NnC4kU)+oXGD}y<HpMzRCZQn`$YU64jG1*Se^&EiVi;H_GhDQ2{NdUm~j791@zny+vapOz5Kgk=f{YUsxiE3&)H-f29yI{5CwZXuunAhrL>CYbgURl`#V&I1<u9H%cZ>;Sg-yj3X%kUbn=zyK_nf3p8_ro5@rJ0gPVE@d?6@s4Wt0@Qm_?S}yCU?VPSZwt&!fZc5k~*3*ue1z|zH{h<M!RDV)^;Z1355uI9c?Bwbg4CM^zsONb;iV{ah)4ZrN34lW1Rs_lk?>Qy!)xKn%#d>m&h@`UOpQDHphunD1^<rEkO#*L54NmcT64!G@J;MhfMKwCfxNs_ryQmn+f+Z`-JwY_UO@CcQ;*T1qk*R8vtGcey@vrOrrqV~jp@>~5d&*j{bJhf;!33w=5O(qYf?``ARG@8YM=Lk+NZ>0)z1%rvlG#D@H-H?=gWD<pYey$FvwssC^0gm_LMZ5|f%scZbelr@-bP8Y!=scKK<#t&rP*Tv_)U+LfD%~66FMGVzfH$K5<X0Ts_cazlBR873c;@0!DLMCq$qknfKH!6-oFt=Mk^-MWy?^1<lQimG<yS;vW&O3;NGe)JqSCT298Mko(cRh$U|$vMcN><aHr4fNW%;Qg9BW4>+oj!uP-j9l$SgdC9n_53yB|jq^nzGE3H5~LE__BhasWU3T@9?k_>%&T`B$7RS2IN3^ZX2iF>f8#d^(Jpi4$)sM5L5Tkd-X5w^jGCi~dCx%b03z3$iIkaW_e732MdWTp?ZV%oj|xoT$LBuscAB$|0VaZir5R$6HMe9I!Sg}ep?I#D+f5^V-&)6f&iGhJX{JQSO2W%0t8VC#Q^Ape3<N?boIc7cr)vA$-XoL6G|ka1C4B6k?~Jd}G9ngNR}@*2$OURX(w0n<SE?bQLc;0%GpYbZ%L`TxwXbrTmP8pHdY;6%seUA|;<Y6#m{m~jpc-usZW5n|`=HJsOon_eKKU@8l!rG}FP3@GXos$KnXSK&|9$kiU(K_d61+;!5nSBYG6J=sW;d3qgro9Ce;#vq>1ftJDubY$8~i48s-3UJ|h5;l-~gI(_eK^vvEsbyxnAQk)`K@4RsrtwFhi!b#NypG~EhGTjDJ|#(Qyr`aOS~CUr(FtB`;Hyhq5D=&<U_*SvB-Avt5mdD$p;!=pPA)=ANDAcW2c<X(Ai!6nX%SNKW9R3i2$FUf3JByPK%N>5Y5YzHS^llf4$_+tZex+8y%pgxcWErt2<?n&Th7*iMJNerfmFg=QoUjWXyD8Z4m2q%0W3sH+eF==UaNHeFY~sXYklZ`+Xr&5#B0BUU>{h2Q#wss1Qt7}ma!oHhqM-x|04o=d!R4Qd_Mgk@CJph;hyQm)rEb2!CH)tcs`~ZfZbWG8B5?diLbZ@+B9m$hJ%`475p?4o$h?1Vzj*~(dWBa2XV^^%-Y*JY*=bL=MYuWLAlGCYR^n~a|nN~_^y;iBqo0z7cXo$`DKCMOGkBN4$%^fJ7R`F{h$j=fyfMd6YzdQV6^@QMeulmGGSqX<!LLFfH69#o6KW&>wPP}#4U0loFuCMY)697Y*}o4#96^Qh(Yb<z?VXz*q2{3VYS1PAJBs?be#!xA3ad6u@Uk;DKO->Bg*bH2rjU=^WVdBl8Z=xH2O|#FC!`I3>;OT+Y&DfD0RNgx|roEK<U@%S(tJ<uM6a;IEM*r-%*oNVtXS*bd2Ch5rY`F{EDUZBZ7xUpXK0z1>_Wss=TsKAxA|#Qcm8>WKr!KM&P*+6u|eDL{36SA3E6Ok47FOTT@#;=r+}9C(;4JuX_Z>ww2HXJ;&okuirYo*5R+EF#{Mt+fYdjbF7Amhp(8+c3Aj)nRE+R^RLMSOJJ1(8Vb3b92!TgNb-F9zv!4NIX1X+G~k*75nLRw!`^`>OxBUR6A7#tJeC~^_0uo77`qnw&)`j=rFXP4!sURX$7u*Q-1DMU!a$iCbfCSmB?VJjS!VHS!Y!7{1sjuyk&VH~aOb)DSm$64ZrLMuI74I}oz|a-E)A(eBw*Utv`_P67d<>Hra2UhF6cTzTN6QW4S2IIJ9{tubc_?z&$J{j-CX`0r^&w(aEh+&t^`Y~J_F9H6!nPfGH98lTwdAU*F4H}s{MekHo?XK1R!fK=i;u$kyoA~wBQH02_dYU3Dua}mz&b#LDT%08!Xk8_pjg}yY#OVIaHiDfHcsL$Y_~~x)rF|+TN*ddSbV@0Auqu{M;yOx*}_}q6}_OM=u|5=B7to#pq+ZynWZlMq<OQPI*AIjMTqMa$rrdxzbrba`sKOW@Hm9ah(nZTk}vJs?aLw*|NK*txEsPaMd%JPUBjDitOO>^XX@D32X}s&lS+}fIF#``?7bdTkXTOk>bv6=^8vr#*if@T%B$D<mu6-!VJFRotc(&Lmwxn^bh8rQlB4$P_<-7CF!Hh{;U!n_4A_HkKcn6AfWaNfHXR2?0IB=Yy(>Dd?WX6!~^0Vf0^{H=2f)oYDt7=%m|cAtd3ka012mw{!o$^G@hT3-2sf}%}=6hYXD@n7{R!Z2CLnc5iAyFiZRn!{R;z*)duY;J(V^OyZ(JTyUoL`l(h#+k(j*O9JFsp8&1#ZWddt^Q?b}`)?|-@#C7R4P}NzQ`;x-6q~&1#yxZbcdMZ)0q%ff{dHF;zAj{VSMFhXYI)ex%z$y{9U0AANpxM<*3B3Fv>ywEq{IywRKc+qew7Yji3MNJ=M->G%{Hq^7Vpj@nDYTuE3*vyQF%vNg(kgD$?+N%0PdQZ6g_;5LK09Grko+;<3r{S@TJ@CQ#Vc(K9tbjB`i&HWFPn#-zm9=#{sL4U&6t5Wz5j8+66kV8*hz9>A2sUJ@CY9ml6r`h0@}NaGI+-baqpHW?;hlVFE`Q_v+-I>%T3YAgPP?cJ%XA^i<P)A6u@;G;iE+8o$0Je#-~>y4?y2Fr?7`JC^kM3Lf%vji8Pq{galv(G~&b@eE1)=CT7NUB9_wOl}=k3e*sq=9ssnDV9~**8D69#-6RJEmRa7`I~oJ)=)i6&V21X60|=pn3X+T32bQ(~8<?73V*_UbeJ6=qHTxw*&x83X5uRdM@pK|WovzjdtJ#_SGdXKf8|MV<o1y7v22t$*7%Uh*w*`ah?{Vr-=rXc!M|>#wC{LPoF;wpge6>apcsVMtA&Kcvh9}6D#p)}0ecO6Ge;b+=@HR#`^;9{~j*AnS$3*-4^wMqF{m0D_nT-Af4%HYB@swjMGzG#b<to_B!-v<zXbOy&_kHr!^uPB;MBxl=U4H!>!R$o{rAYdQxNup}HP>(Qpe24S^B`_8dxG{&CU0=4z(K7&+%Jin`gK8fez8~H$@PT-MifG5F4}1s`rViMAkDVjeJkD0qtZZIk#LwmntBK0tU(UYudMyQX_#QlFNM9H@yCR6J-r<atOCtRqr3_qd_^qwQ}05T>*)El1vak3(FmKEeU4@fh)Bq+3q7N%6^zssEM}iVTQTwxNjL781>3LI+D+)@YbcjjRx7^1g&~36bzGEGaBG|&z)N;tfK2BDx4{I4KH=#0p{`b5?#*=a&(^#7OB_a&-&Gl{!>YOOd6Ow=u7wpTam8_*1o098e4b+^kR!lMdu@X~+myHsXcO$UZ<&rj0AOa9M+XM_j)Ovj48lnBFwHm=;>!VwnGH@JD)WwPEqg#^B?D^fx%bfJFhost!`K83NT8|8imQGzoGtfah}j02hptj5;+*I*nqWFl<g&g=A}Bp;`=mq2${`v%gu@|ZG&(5l{hqp?MejL|DDg5ORt=KFOwFyS0%o=*R?oF}(-opQF+r_ldwWHvqCW$rwB*Ftf}zzm8#cC`eR7^M(;;KOb}dEIYY+e?{L#Ylzss;>rjyJ>8qH9me%Cx<4-i(EeMeZtH-egOlci^Sv{Gj#dXkEtb0N`!-0kwnvcP7nTz$A+p|S9C2+}Lv=~w1#t==~KpFKcnDhT;=SnwYV#33JG*=>Me8?3()CWd9V7o5d<)HF(v`mqnN#<fJTfXXwJ_lyqiL_h$L?N=VsQK!r1#ucCOM~lT0*#W!Dx?_6Fum@Uem{B0W4+^=Vz2(#4a2veU{|#>)Z<jKqY$*%(Qtd4vZdoA`dU5ra*rJg!FngdwP#ye_Jq9h$5qc812}k`4Nv{c_?Re~prWga_u=)F@(PEO6*$BF7_p@JB`V7|I4{HPy>kK*r(JU%5*3<UXIyk;)D1n9miDhr8Ro=NdneVgql5rp#{rop#ZJwwvQP9_C(pZ>)>}>#bAB?T(M5fJiX1GXkzKLHvUG#l1Z!R@}hd<0;VedqzDLAigXRFQ_jP`x5@MZ9c0U(K}Y8`5VWs<xveS+ZR<<e53fGxB^WOQK8kcYd_<|?Lk2hjON^e-oeeMd-jsnnT=89l#dI2~)itmDNRNW?S8^0SmpzVjQ{U^K1Jr;<qxS+`%9u+C$0V196a)AmwrP~cr-_(IWeVlAF6!2MI^xsb%1uDT&fz&6+6uOxvr>+%ygA^ntV?~0N9ltrMD`0*lJmsK@+H}Z-m7pokghNzW9(kRWNqSoRvn4hK;+Ns5v4tZv*aBB8@hSZQIKjOBq;TQXJ6Tzn|N3BQ|ZxZU^k5kw6eS>ur)|(;f^`q^j13B=y#%JM)W7xVwec>;({S%?l|H~R)h4I*wimpTr+Hzpl8hGZp#!G8Ah}f%q$Q<FYB<k0t3|o|oZ5k~#tvS3+;QaW|v~2QmsR>3$T&CixH|mivg|OgH^6EStAjX^f_*}jYt5xYcaUAH|!c6a7<lL(vY|7}I(Ad$Zk+7FuTFjxnOQl!04(8$Do@U>f`v}9?AywBCR$3kyVdPKa%I~t7p`oKd9@Fi0BG<vL_0{iXw2|P~x-geqElNRq9U`nef9~rt4rV}TOKPDDnchjF>7{}{5EHWwJ#jc%@G(6Rm_(Eop*JMPyR->4+{yE^4cE5{fUg~l`8J8=Xqu>tKU~hWrE@U$r)O83_fzQ)ZhDsv!aC;U6FBD{UBUn*gK!A6R$^}Wb9M}4JbZE{cA<vftM!~VK#2cQ<w%1H!G|@yEPt^p9+BwA4(Y}NOG6j<v2<JhFRMVydVP@q*UwQpHY@AgCFWbUS!WE_rJ$i&RO;N+EKgGwoav}2$aF+d45>S4Nd*~E_8zHus6M_qw4uY|(hfMI;{tqo^rl|zSEll1Y;gfVqnZI6d4k?d#N&Tp@$zf@bPCzQQA#F$3ZTlk<qUa;9#Cq_MAe^8iP<R=arWHjdSCwvb*hZNM1o)pn6n(=ej=&MZQ~e^_QCW-ia^@`WwJ{Bv^8Rq=CGo`UiV>-W>-##CpB5dhHSsR;BGKwriz%lTIy8Xf^(Ee)or=|^Bj8Gq>jZnJ)@+5Ihj}Jh78$%m_E>8yDr1fG+>_vsQ|OjV(g;q%Q7GF$aTt8M8AJS8aK8^bvZRm*`QnL?`D+AY$rvd79)?bVI{8$x517mQUoY1__F!HMo?zYrjg+~*1yVf9Sea;^wg_m{24A!BDqN%hOV8g7I7et-)<)uQ(G215~H$at!`D@QJ)InirO@NP`TcxC2+geQ}{@Sl4yyVb7Uqir>A*67~}RS9_yzf>TvccB=!XsZ4M(!^<%zJ@F9mcM-UhlJE%Ur23N|Y*4M%`7e^e$$k@|t?*<WYrcJlJ$zpftZ(bn-#;voScC4nY2J!e9Tp&7NZ;I|@xr-Zn`m+NaFmcn8`dSc5!}tfqe^zexi0h6qmo*X4I4@!(d$7HfeF>@%R@pyA1q~NBx_m}4wolc!iQLAl(N=kqC7(I2PM%{bTVQokN{1S%x-sJ<8=*wt@OU`A@_12Q9uF;q&EpE=Xy`;8EG=15WstE|mqy8x74M{a^-prSF-se{Gah3UUt$(7Cim{352-u+3{AzXd2M3ZN!lX$QfnH?$xZ8NC$rNjUf95Hj>n@MzBu`3bHw8{r-e;E@Z>kL)}%oLmD-aG^jPJVA43!cdGT}Cg0K^GbUMUg^vAnPKMP*Wy_5mkBzw&8p2T1)X1LLFTt}NW>(lo)Cw~nzUq6~7$1sufVwn~jmg=YIWP-eSO7quK`yoK$0MeG5y;|8S%-M@HYgEl%HXj$`n{LeB_E^(fuyqQSTeU<i?}-!Fj^QISM(U&K3Vcfc%@+`88MDj>xi3x_9GCxBkdQvEosb;fu9@#IB<Kg5@wy<EQ}YPHOD%Rmc&q()``;(pk*=!7@?qPB6K2&;T07TWuo>9Z1Cw+sR&an;w@t&ljRO)^U7W8-U+6l68#682qQMm(D}q5_hEZ)Y<X`OvT7DUtHWhQ5mKVS8xg&sHbqOr&|C^y<P^$oVEEuUGV=mm#g4ck-TWPjz1t8j}vr(O9Jjp~TE&#^&#;(0JwYxUw?7sb0E|`?`Bz@6RA_M4jw}RF<gI&lg8o{&e<Tq!)g28+HCbo7fTru=5wKBMEIWblWPCdX(MjZI}#x;!st^cWu`L1U%sTdhY2dy|`>`dno=>R}O&3Ql~{%?x<Hz6@qJ?<Ie-GC+c0+mTR&jO|}y6uUXrC2Q`Svc<FgkZr0`lYCn{?ZO(J+B48o;`yXZ02il&O4Vb!QCsbsbG@D2;A4zg^DdC${>mq$mA8{RR{vTEri(CCYJ&k=u*lqE6kOUB|lR%FSm0UMTc3C58kKOL7LBT3)Y4{?o{qBKY71!eYPs4;g%d?XetD=QnuP8SuOO*nP)7(0SjQXHL|<vQ&b31{(<dQDZ+lh626j|X8PHT0bTv<Y`nL$nMmj5PyKs93s&}iWQ<Pls*RXl?^*G-cZn4?GJb#`qK6X~@L=Vt<sZi6^36MY6$VRrZ~3ERpa)Q%Kw8Ay1`SK1NmO95_ws|uMz3p)F)vYuDSk7fTSbh^KOp3KBGQl>QEcSpZNQoqvDYiFgEK#Y2o_>ufOSjrnxdUp)C$~{WpJXoN8ybybRt@>H|d#3lLMFAR6?6|YZU>vti%DGk-9QPl1~Uq2<3Si;T-5dEca5ye2cjk7y<m!&&ttca#t1)=UW-lCF7P;byI#qd02pS@PibFawhu4;0b#)So-{?$I!4fCA^eI$6{b0IJunSq&6U%q#I0HP=k|E7VDctYg@*(_m`_eYS?PsTf$cdwWW>+-yE-mQl*gj6I*}dYr(K7{vB&#Me{dD-@x;DNlL^Ji$C6Ojmxf{WOorYXjRbl!^5*udINp!y$}L#BakDlo&6FZo3*KfXMIA6Rm0O3hHk3bqp1)Q{E~CI+PWE<P0)bc`<RZ{0||d7;bn^zGY)$EZHa;a#ezU~?^fz^KYW)?y!6v@o7hP39jUlV4z!d29Qa9RhQ%H~@8SJ>O|wSH{1~L9U3#e`nu!gm66)(Jv3MzaDyqWqRrb9o@p~8gy=ikfGX7dckqMN{ViveZ#t9nSIZ~^xJAFQgW^mODkN2m0N0wO%Poa9HIQ~Ht`)UY9HmPz7D}tV$n5fCLmWy1-H>2g_K&Rc*syQ9^x_%M-1}a<0cI>7a-_HPNF*U`iNQ-Q>V{kA;3Jld;4NzW@^h$F%&gSG}Fp`JwQ_qF)TVTbqihE7#6(!^2Bp|_2MUwzLScY!It3l_UpU`u5bY7jV!kzn3p>Mg2Lb*4r)xGugY)@-<@FI@DGZ|h(bXMJtN=<@rW1|gyg{q9<)+@F<+)CN8B1*NpE9hp#CK8S3**73T%J#+l%B@`BxsJ4flTf{$>7G=XX6Cor8qJ;n0B<3n^al3u!8mBkjBPk5{S;+1M%>X;-hp{K_d#fpKV?*>2d;b=s*yp*4typW^z(*9$CO?}`Vi;a2!bpnAt?mV*O3PqcuW;R21*XXFUsV37=c5kNUG|_tYsfs7NHs0UEx*yJhWj1){AQ>&se$0iKD2T4NtmRfjA!f^@aDG8;SIy*9y7!s@d>QM9CeA2}MWl=bONFgsU6CfLtw=9w<A~A~L$czyT~GdfF$V2r?@UK8#%Rn_=$nCtwcuw<7MLt*JyokosPYgasw{3Km!_7)<eZTSU24?U15%#}2Vy#MYov4et<*1Bv7x3ctey$`^6mnkOfZ5MA12sO5qMCCDc5;=PNsrT3M3(e-W6=E%3!1DU@NQk1iFm!EazM!*ALsE9vKmMSU_Lws5FXTYQ|hFCI+?!epe3NgG8TNUjpU{|oSf?FUWxYG}718iKwk01`*y3jakoEcQiO#|TA?)<AR#D8Op<pbg538+Q9Z!neu_&giDhSa6vFgLdGzhl<ZP$o%;4BlAOv?_DqbcT?t=^p^>r>0JOeQ*CgKN>^17pbgZ3x}9Ixs~n**hI1EQ6<+(W~$|~DqD+bsuc7p%|-FWgQ~zI0$|P$W{NoYL}D?6>3bPQ?feQyJ%d{><~SCQPB~J6XgiQcz2Fgxc_F3r@+JHG->xRmVzsT-QWV=0&87=|S-HlBy?940qU{QJL7v-J5X*-Ei>Bp73^DK2pfz|;(O6`3>68{{bYnO*C`ZNS(E^T%3cVp;zfvG$4ca7FExb)3X~Y0b{U6i#7!u1v?HQxYMjEmaaZew!q7v}-D;Ssx!%r$_W`2x3&;`Kwi*J=3$%qpf^W(Ag%!Xh=K&%5&R6bcBC-JUBZhah?&ElIBH<wjLZ!fj{vI9LQ4K;s`erw0phB<JFVlyjPqw9;tKS~GCw=ELC<u~ysZD~mA5pD5@rrpZFH_v)(?&(J%ff$yTa<nK0YcN&z7O-&8jEm%=VdREn63x&PQo3F;`#21|$PS~`>#7P{0%}syOrafs`W`hLvq7g9qbaiOPE-rDWm+VrfRq~u&VcN^A|b96V6M^_S^3{MC$=V7C2TR=azH3ZnVo)-P02!usVxUtnQIIRYWBN#NXIxNP!KI|1lVj7R-VJB7SVZDCia@44}yM_bMjTTv>kCR)}A{7hy&eeSb9KdEE7N7MbVeVz1|UZm>ecxau6!&IT(`>evEQ)xYK6>cyKbMTdUo!zpD{AgKIqbcBpv3>%0@PC0M-8e++#96KBLDR9DNwwtw@g?p{*-w<NEA8+Rszf7kznZWr_OvTN3Jsyz9?@K;*CP)B|0xnMZQ+1&hSHMzQuz88v~5qlwASdHat|A*s8{%}IaVL*(dJR-Oj0<X{)L@@p-%(JrF$1+Kl?KgDJyo&F(Gb`}nA^wR6I4eZ0Wc?7|*a)fU5D4u9s{=!btY_{B;)FId61BUb^87Mn979AAbWTV<D-^L9U91+tf(s^`vBvz3aF0(fhkhfagNzyIf@dHtDwNkto;as4`YDOni__92N40@jw%n#Nl5R-z94130>5-KyA#EfegWD!4Q)}0zV=o&T@q2BGDTQaH5|nV9A`bGQN%I}hzT}le-$T@X<s7ABKpihlD;2spKUXrB=fA4Y+|Gq6Je~pbE2TX9tED`SL({w#kUUOIo_Lroc5ISqE_2-3ZpC@QYc2lyq@8u$zg8a!*HnT#JFo?*?bs;l6jy!^fv)QirCeg{%i$yAl)6_%kU~Y~PEpR585gKSm$kSwz_0MSWJPdgOnR1wkepFsqps&6F20eL;Y%;c6h#bTTEqN`kCIN~_xWuVzJ7U<irJV>cD$)wKD_KBq*@HX>$IuyyJUufp9&>Lr!sATXDl_8JliF|@lZsPwH|gU(<=iHY&>NHf<8>!18FQ`U@5*8cM09r#TZ^rv3To?MSX+^{=kG+7+sg(2v}&qZC^`APiAg+i`8Vx^C5Uh_AZOJqTP18qs+R}^5OFc%7U#rp7^`l1xwzsgrqyj{%&6HDXh~wxzcrl0j`oUMMPc$_A+x~F(WeTOTn1dq&<5m1}bNJ@E;>+wviITp1`azL{gWY_&B<V-6G}cS%k=5xyR|I-Qo_U40}wBI)dFz^={qVkSa4^i$ofdfV=k55sPOSK&WOA)6a+^zP;0$-09B6T^_1J`K_&8-4quwRHN6NACpUzU%<d@X=j)5h)g(<Gg_!SE(@9m{x;cL6j_F6Y{iSPxgnYF{L6<NbX<K1M575rkmrVmPqfKRA?j}sJk@H|%_=DUVS`(kRXNhaO72A4A%wO{+SrIK@^aPvpXQj=4idF<^!qiIO-FtC{0i-jKJu&5XA6%>KxP|{m#Os3e*^amWauD%Fsd6vXr;DCGT2^;iN<gf>gTBBB!GFhN4}*P#uZ#3CL-vPryv%!p1*Sp0!5PnQf-Z7phK*Q+0#Vsq5zPJVJ?e%BXCwDN~-*a=j31+grMuoP*sW~I~<y6xFaU<>U$LG8%iCij?gR+KF32bwf32<4DOM5t{$A*IAzj~CZJL%S!ZCZS%QtBmHUg2t2PFxcxAU*a~PU}l2Z=_8PlBDLg)IXdkjaG%nyuE$_O*SGZ*}eb^*P_@887_aN?(aghp1~IWReXsFF=9*mT9DVL}SP2#0hr1d#bZ9#?b8!mH|iN8`JnN)HT7cd7VGoR^^-N#({fGRh~odc%s&u7#Kji1B66@TK87#RJKXiKqf0fh)q^T%}4ovjZdt+JO;y>Vc4D%q=pBYwS=nuLH!1K~Lic8F_r&OiO+Keuz33oL@VZjDJp75QL>>H<4`%U<2Vye_%PrCZYWaU53wh)&K$hih^CWlzcw12eK7U<7s6`$9xVF^>dwEr7Bot!Mk};)N9@=uirv($2icN?Z|-<c?(m8`LP?0|E-AQeX&7&LA(A!II#W{q1jS}>u=$nfZ`t9OW$9DIfYSae!$U%Vm3(1bBXfl7J--*UCX=O=^oZ5IzC@*=twMv${!$H7{dOGf)%e1NP!PUpZ?JHVkxQyl1%vIQ+2!Iq$||n&G}ZCIs)65k@h{*;V9NBZeF|-#v7<BNmvphW>>+X{Sd$)SUKtHimNd*c+jAssf$<~=Z{rqdvfbe(ea?vpy!DBp>bwBUyI-i^uG>v$^iv^y?>-gjSFcBX@j5H<DRl#yz$sfOwY#5l|3!IYScoBl30(tk5qopP;_c}4QP&!vWYc)hJu<7g-BE+^NF(x-?YInAyPFC(6zteS(6rfizVwEMDTEl`U^^&+M(898yx5eu$^%HdqxpyRrV&|uKLGW)1oW<6r+XBw#__an;tQ$ID9GwwF5*kd^kxqU@h%?bx^T0zC(_tLCA}oOVcLjB4E;<ERT=2%%JMg4|G^)OhSOV&`k(g_nl(o$`H8QL3c;Nac8>t;HgkwH6vy2En_qmi{fX!XGmwlRF#EHC>>HO(0fCx#}|Vm<SOYsL;00>s2$iiA@N6%qKNYrzxF;AK_7!g?~kw)o5gxuHI?f-4OR%gG*1JWI^VeZRq^Cv^JbnQibIHID{W8C-9Fi1Lh;Srx*e}PJSnZno?fOTrgh2J9=<G@3#k^{&%PMvGJGuf8cG0?>+~X(NO@odQ+ya=8p+PQz_BP8&GgZOpZg1a9k%m6i8*K;d(kUg%o8)_o{9BH>q3?EpO<1vS6|nqn8}0iJ6VG<<OGb>2+;p!tq_~HLXK!id)*K-Uo}y*FrW&OSrAs6|GF7S&YQiLs!io4NrFXE^*Yu;))l+vQ!on#DT92hhuW{MfiCU)=sI^2rWlurpC*bbG3WFy&fpBZooLo5#rv@)f<r2#oR&#00b98piZ}10H?o839xyd@81c}XqSkK)R{_UiU4UwZ-UAkTNWCi4h|n351%`>dlszoXzU_Pm^PJh@3B}(%uE);}3AITU+#UBlcoTe>g(BnGC^8~LjJ8CYu*aN_R4_rA8Letgmozt!k$p9|X5Kmd?N}hy>u}vMFpTNlPN{5w#)i&6=}SwJg>-Jiw4^eQM1#<2NN%Gb4S@L>E@e@xw_Du`yjlFWm;sp0eLt{fG=ePNwLV0IREr08L}h<0_CgAUsUh6j0q6D=Gt2piI?l123A4&i**@=!u*B_VdM&+Hc+7$zbx;hm0;?H-Zka<Mjco&+yB$5I^-#t5e=l%`vy^M;{i9Vdu%VDA00a*J^ZpGsOEx*8MhRT!w{UiUnCW5+&+p>t_<W^DdR$ZOjFak`1%dcjuei)%7@jT*Md1l%(tWAKRMll3dTg}T&lk#l0(@^|%m;&X;4LI%V>)@RTuDw5?tvGNx7x?(2QTI~#!4!t3;_w(?h?UsC8vl=%{0CBUp$K*$I!w7s&Gzplf?=4SgBR<s?<WeyL{%LY2{iBlgRwC6%-fa&%Y8+LW?}pvkw_nPxe7m+eaMr9tcVLfQ4o-GZUs(g^R0_vqr*m83Dw+Uh%;=cm9pR^h)Pp=VXoX{2zcAfvfvy!poWYz(iD`=DI=wyfS@B3S9snhf2I#N5i+qM_hGtcjg3B`5VITrHvzF-=@I8mzTB%u}IMX7gJG>04*M2JT6O_ZmM`DSLVDZ5h+BMBZ47|b&v95wT$#A?WQ{f>Bz|TXVel(`q?ZKWoK6KWnxoD#ckr@XruV$Hw`5^apKp(wcVDL>k&E0qntzU&T?Z+I@`!(&ANT@q|jkZsz&hQO2xYAL55&ZvI~vIgwPNUgke0a@!Mf6*WrvsJ$&V$F)H3&s;_<8z45?&$oL1P#B>u)X6R%)YZncRgWL1>xXe7eMTJsn5amh*x_diFtHo}Ou>++`oR&kEfqAb&&B1w3WajP>;zB|+RKtwF`gw3Gh>in2SUQgbp&xsk4Wz)3ESWweje*2IJg1Z30xx-z_}Ixm_@=_2!E;Im$};ewDrsYjnMOE-lhF=wE>;a!rUb+};=gCIBpPQhu;GS2-tnXur}!R@CVuQ`OwShZvNyI+Jp>MG-u2K1&P@_)RtWg=@n;ZsUdrH;du9^NElxKomKCbyxok%cYvAEuSz3_kWODXc<73vQz@tpZ2kAg`1eJg_o^P1%1;JuQ*O#3`jdmQ!N{p|U<-Y5#VH}0wROJdR+cRNu>?%@^o2e}mc*|<*DiqO%l^t`rSOK|V`|-2iGO6_mc$6gzo;8vUfPqFTh!4hjVD{3uMpXN1v1^kLzT|(j@bG-bb`tp>R<=VElRMx9hOhos&ucT6xgJv0TvieSJ@uC}Fl2$x4w!YH)nJ9>0*GG|zdI)&^Z-rZ!j}-75+(rPeaFcQH<fAFV$BPod2OgZ>Teo1)?lk)PREsg7}&V}oQ!I;Vb2At>`)GwL#A1VE<Q#>m`VqQ>NeG_X=`S|KsI$S2dQJZJTaP0_?F@LslrxM;3?gq&s?9I$O1tIxf2=bTZGsqFGRmFjBq5_BP`MqiLe2x53sUlph6A)@!%nVn0*sIXsos`49b<kAPj@jTZ26UQ4@KyY>AGo<ZCRW{ymfH_S&?-q+D24chKpcQQ_JMCz_P}EUQmH&DcI1I!mt{W)Z8;b6V=MiqRbyEVxc>Csk~-D+b*_>xzkdj?Z$%06KAC0mZCuOGktQ=&b8BivUe4fCnIP&u66r0S{N%VAbH<gG>}<m5+C4!v&pWVFy$jVWZDrF<Vun!Lu3me~-@310q1W)PH-~K+Jh&=)fe1xuNTfKFRw(`RE;*<Rx<ZA<*JRe)+g1=pgQrqoxy6o%V?x?u5gdxANJy-t9YzrL7HES0ac!KQjbmY1n~S%^-SF8$@ou(2mbBhhHR6)}s&S8T4fH_`(;<Dz)wr5tn~9l0;8~cSOR7I9E!TYerm6i9(Gic7f9q^+(e(|82bY%<fZBV(S1q8qkA&&tn{dO3<Rc5iNNf=6sVkwr(ZdI9cY<*_a(MW+Fbfxjp<NIC7;A>i!5YfepCtMBO);Fy5bwih#?ccelqepE89?MFpHTJ~$15M}M&E(xhqnCe1ibplW+Kq8__6+@Kf2eO)OWH9g{c4f!j6?6KS&zKNeX<VD2KLppfRfkCKNaitUiFZibC;3G>4WCg)izS+587nQW^=EDrc-Si)<AdC>#2QbHpwUj8rWrhQK`Vd^wKM@J0j8w6kF6_5hnj8itw41k!xq5}adlmouG0GmeLqEHrIj9vuO7(LCu46U99A#d1%-->v4#cL2uL91?8~`Z8tOo!ggr*Ka4i9YA=H3SV7KkT|THvEYA=V`TF)eL~#f?9@$y8;(shLg{tDxydA*7P_r%kYwPax-p-A1}ygAzj;Z3@tQ^#qM(sVuwpBT=VMwJaw0T#$7)l>}vjs3T@-RUOcv3(XK(fx8SY9Yn0vA!cXV#WO~5FhW5-52r8p9fwIyLtRZWn-0U0ch@S^Gw6xekRVF5I0jj*g<S>mgxzLXB8e#S@vnlN{F^Vktxu|L@XBMJAA`ULN9em?y*i=8&c5b_GAi2wtCb-^%oNFrAm)R`cI>VFy3M`T4lgGRRK%$rx?*aYbR^^}ox58%ck1GzJ$3FJZx~juhN|2vpr~~d@w58()I>2h5&!XlmIqCWak)@@nyhwBvkYy!e-<KQz=r=^hyHVc7!wi3WX8A1`h5wUj3c!P5{M-5MzOpm<b0@zi!dkU6t;zy3o>C~Rv?N7h#645hznvG{J!s2(c0NUP!(2aW`Y|fM4i<Xsb-7)BwKQOaSP3$QNjxeu&N+%Nf~_pn%r*?heXnrQ&?dGLavZBRM%NO?z8HH#g75#A}TeR)D$%SG<Q6v<VF|Dp^V$N5yK;>wkEQiOEMbVBUI>FG$AH*YBNhgM9u<MzVi_6TGtqGgP=#@TIkE<m1yJ}uqdO4rc}tmz{m_xu+?ch62~|dmE!=ZZ=fS-?uOA1#tS#f3jH)1P}YF$Liv`7fge~#L?v^Xj*+N5tdiok{F(32F*unvoOpFW46K1*xTQjj(sMrWExPauupZ=x$qFEh1{hz_WHL)z$^jq>r!V^n?XH@nQ?3MKyb?hz5aqkgSMQd}os;n-i-WsNS))p~a@e*$AdV&_DX43IP%VMys#y4_E8WBAD4=i#zu~~pFM_QFtbKs{rZGW$;`-~*-_Vq<Svm=fqb%s=eDVtxzB;%f$4e4j(c5HzP?gnF2NY#e+7T7g#2m2S(+j8+hmNXq*Egk7HN-VCRRCPe%4WK#?8;eZfLc7@E83XX&^PD!ciTxv_UY>0Ls-2)b_nAN{#O0E*u5w>F^ZEkL>vNmBG~1e;dK~^oUi^nb4IStL`3R=GM)bprQ#N4d$2KMkPVY6TrJ$xroiW3*w0a5gz5w!A3HAvu`9bnVC@=|K6%y(-GW)5T5!YcK%r%mQ)=4(@N0U|KO6STw~V3dxU;Ew$;^Q~);b}C#SHlJ6aO-N<8<%w{d&Dz&hIDPq5`M0S8b&zQw9iRjaqZdPSp$`ZTXGho_o-;_Izoeu{oq;o;NKRfGJ$GEF}-PV(Wq#`M?N+V;V>kumaQe#cnsTFYUE8n3W7G|8#Q$2nfQ`Wy`6ej6BhT1moAhATWS>z2)+^+;CFVN$oB6#j4ylt|a}Ngf<=F<HY=7mkBJmLe@0fLQ)OJw5;T6$-GdeAE`g8#-BO%&uDcd!Ne<R^S`3V+Md)sd|1Kn#M#C&og7bjPcxo&KXC?Gu!GGm@@&0uHJnxAfB?O~DPRwOub8|SLBPgOW63kosXLd`jvQF<pHs#uJJ?OtKa~(qWXxu)knaG)>K>p*GBLYNAI}gkBP*1(3G1gGJ)&4oF_S)Nrr9_V^u#8`op)l70B=F2<MQ-$baFqI)iDS0f3fMdi41};_n$Rt6n+)|HGTg?PaHAdY>_P8xgF-O((YW<sPePCHdW)`lmnxDGz`v$&uoM9um*Z3hnfx{Gpf4AKf`j*zq`M<oJcqtdmI|!u3(Y)b-L42j;=?RRJC>Hky9$p<o3wAHoAp^gO--<HVGtg#5XsQV25kA>Kx9Kv*VLqYMw>@3=A&8!+5(yIgsmg4c@}jlXztxMog{k6s7HWAMTcXM~T9KsL4107nZ-Vjmw-y59l`o^8Bs$NHHttfz%Rfe<vsdG3Za7a9u@UK~@cI`tWcz2NEQzAkT0>(h&~2v5K~LEwd=$!U;W4oDH>@>pt=WmRTmmjhKy5V*JniZ^SG%(bbP9n(^{yR4tqvuLMR2PnQ&4|I18!pP$*WfU%%6px%xsz4#pfGXhJcczS@%G-+;FPztozK0k^FQ?M1_Z*?cjBgXg?A)+vWGw2X>*8#hoKpoxz-~q$|AP|aLdLP3+5%rn8NF1we+Sv5ucIV3)Q3)k_edp!etl@ZQkH0qa4~`@Ut=R2LubVHi&0G(BozuMj``G?`dPT{x6nD3Zo^8GyR(N5BF40?=29pytLy7WC6KD0+|MyA%WQulO>JutrAE8f}k^+-^RuWJUKb^fN$%!a-Qi!3}#^m-BaFm_TYxRMCg9tCQhxIfarC%|ZfE(e2XbcF^*5l|MK!8C~GJ@g**NZKtxx=-~PCcm0_+fnE0Z54fCn(h(_@javPQ!x{YP^uc4?17Zssh-^3Xl{W7B5P}(dp+Qv7}I?xU)k`cDtLrTWRHj2PIY>Zspl44|Y9{6f$SZ+iag|r{3r9R^N+D`PeJ{@O`&4#pT)GJt-6=DIzP^%H^Sy55s%)dABf+z62Y(QoA=0rgP_Fijw(qq_5bTG|%^C%9EYX4}W-T{mkbWJN+isKn*WJvtJ~|PU)?`%A>|nT54Q79$7MVuy=|3oLz1rhZHZVeC6e|tv=khZd0(jNpP#21VJhCJ?^V_Mke0YkK7=kZFTR@!3}PhfcDnH*=Y2Yc;>po(7}gn-;y#@a9{%oApF-?D%onaGNuHYDg0J0#Y_=>rfiE$8ExRe2?3r0#mHuJ7nSMpfTWmdmY1X=8xCiyxJjOM+Zu;w?ZDV}VF^p1kVI$3VN#Zs#RDw$Zn4+_83jmiOShhrs{jg*TcykGvb&sHOtBo%>V>vaL>IdQv_YPY7XUI%G;xd?Xazrt6eOO1w>cyRlu-K{M1y4$Uh-i;0n<`a?UG7`+%B+3>0Ih*CEk)Jx2aXq&S|GBrBYLoR@z3*6$4x=!8Q`5U6Ps0)j7cOvu-Zs>ErQCPXwMH#jK?I%uOP5_jx8mf)e?v6$Bs!v|tzk*|_0e=LC{*<ARMCtuLg^p5s6=3+3uNu_uWpY79f+u7=Y{C*@FkS@%{vyA|`y2#OH|Hd(gAEBdG${E6ug1Vx{nVcF7azk*IOHUYs-ch{?T*=Y*M!wHhF4mLqqXM#YX?CESP{_I`r*Q51Xe0B9o>8;qK|5sz`)r@I%jc<4Ft=QI;tucTE0TY~$5zdJd25e@Sk^umM;H2CAq_&rfl`yG!GS|cYcG{!WJ6QlDHpmXX`iIB$@G`gJ{IzNdb||j9le5&^Z!7Jxp(!9axn}(C8Oxai!S6bMr>(929+_6F0|$RY=1#xfjM*(qtU&h<M0nsB?10VPnW&ALABtjeUr^Fxg915Iox9G%f9ZFAz3h3NS3U35byi=SE3Vbko?A<+y_#ZbbN98n#-Cqn?7DW3ul-E_YsDIO_^Ykm|E1pb?mxC!`>T3gho@J^`gWAg5Sz6W7Gi=2A8;MWTJ7E-IFfb>W4}Y299v1dw7$h;5*yP(LMya~u;(y8F(piA<(MG2L6Jx#!amxqXedr{xuU&*k$_<UV0**l<!Z^6xVI>lSeY^P)jh$HjD_mC(Mzs){>2!(@1EF^#QB+3p{5E&M3LP^^{;KU;8{^2ktifeQI)WUL*(Q4dmU>Ol+Yuu*4J83cE5vSp;#|0(Tv_)4c1&b?mUowoep{dcjAj2z0PJkd%Ifo4e_RTrS_ODJgLpt`hP!Ld@rI!|0TJ_6k|KL_vA?@L9X@cZc0H5dZbIw@ngSPj?fa4nJQIAwL9X;VtpfBNEb_H0$sIX;;=9v#Iu|i&1jrCoNM1|Ji8hBOaJ_+x1w0Yke9wV({bLT8P9Gir>plpD(7-Cdegb~_<y^(j<JTLnHGOs$5zAXIF^&?wOsaB249WMbe_GV7TtZVdkj+w&`KbeyB%PjA!oXPG?_sXv;n7w`^GYOp6Au*dVf;R#;d&-&(`sNc2j$=XV*=7D~vjylNiQfHeeeAR$v}k&hL5C-p*ym;#s3N7T1d5`BRHO|2J;ET;Jj@QsVNbB(-KqN&PM7zZm{Zf2(z~mhE;n<1K%^wq9!Q>|}jTTRgvYmS=ZkQR~rKt$)@oqSmxtY%_;9yKNfht~qjSx#w8T5yzUN?P;bqd);+yrM@Rit9I8D|Gb)JTrGYEFvsQVc4xM%FPtLvPO7oyG71zPufKcs^fA`mD`L^Swpe6m(|5CHy+UO1m6Z5Q@FKNJozwOfqV4T2T*W*7B861E)v@y(+c#5=YL|=Lq{~^;gE?I~CQq(Y!^lmo?KqjROK0p>NEVo@&<<@h5`8R||Lc`R!!S9bXb&lcDLZs*5k*cNjj~he^EkSBm`eGK7O8C$^Op{s8Z*9KbY9Y>ylfY*AgA=w>7Z2fdSHiLTV%a7^Pqo2>m_ft*({lvsbcQ2vl3VKW+a2cgS*q)91#{Q?g<nIoH&6%35o;^NI@UJ#@caOKZcck0)Yai<uy%2l<bvZBDGZO?ozBfUAtZBt)4H{p6B82b+xv79(|23wzl)CyBw4$taP{8HKPFl06<UxlRy9*7LW(T;b1@>kqFcD1MD8Cvk=bh5?hihI$(4oPlbZWB9Z7<1kq1L6ixF+e}u~7jVL}pb#){H<@x}rs8tbpPLc(lNpsbqlIOU=KXpnwzQT`9Yfzxl68RjjPSWDqxxFHjWyq2A3x&Nm+!ytiL;HxYfoqcBqNnJc(<cnIX2r=Z4PZIzgmsuXUueqIxyDhTPTUIVXz2T6<~hNvD3Syn`N+o~9n=MD*;ZPVY&U6Q1v2o4r2?e0@5c;^r5pWPsHrEM{5G&G0!7@;0^#1|T4MVvXXbFQmuuILKuJ40F<$fa5|5cP(5{VIn9cnFED1;zayQk2neGnpl0!QJ|1;3nbuic^qRc(8V~1(x@^_+@lV<+O?0o+?S0ZB6kQot-DYJEmnypR;^Ma?JgTqemzmHXhX_u>x38$aN^}so<1xbIkQB6YxCA29B$F%IZQ|y$4kt86AMMiEWs52Vr3@%?7;&KK3c9_F_haoe1;XqHTraKk;3e+;Ud{%NuoK#&000KADaoNcoMhuG^#X>mmoq9rRFKI`0BgH?O;+<F!UTv~%wsa1Z+l&hkh5kYc@IRnuOQ%kEaRyG(kYahDxufPBf+p@!Mbe^b>6Rw+I*xgmP+U>5{W#xxHqevdN@VVL(9q=Y8Q!W&)I<K`0|;^Bo;ATNAq(HvE)Jx0u~M2B%M!CaIbxI21+P%*^39J{9gWRPbn{F>6YB&-&$`8`Fm9HIKv`ZB$^QjplWjh2xxeHf%o%t<2o74s=tQ#73oDTPAo}sRE`wA%M8l(Ta6EGMI@Jmt3ZVwm23}C!?C=bEuwx}XIY<g`{p{-7m~Sd!`+@U*erq%?B$MU2*F6^X!Q230q0kY_PcsxD@5d4yuABqN<7Kh{s$H$HLOmsJ(LKZ0#H`{F0<J<OfuEdE^eSq0<UKQFM$*p1G)Pe8rMWokXJc0f{doHxqlp~S1yk1~($I=Zj`5g3*K2tMd-G~GI37?wXL&>;Vnp$%K5<+kA2N0UIueNgUq{C?y{rNe$2(@5MsxTX_$S{X8u-zK-d}yQCc2ww_43)lp%G${Q*9s?ePG4{RM@3O<|{(RFJlDDL0_JaATPVIZp@C`x>N6aJE1Ml;MHd%(MVIHE=a%DVUUDdNx0Qvc|+!v-WQu1M=eIf)7D!=*q!y=;aD;x76hWI0j*4kIl63IrJK1{4|s{@%DwJ9(cIH-Mrm=%{A0sGc%0wt&M)--9R0at$hgl%8Lrwer|-3ZlRmxUyIP&B1;>uB+A$sVj#I=2!r1e&FNq~1om=~gZK6e7D4N%MyIY~+eMpIN2`%3U@-)W>L|!q*eBhfc@IB@&N}p6T8l_*KAuY2J7UGL`CcI%eL};qsQvoYqu#*s))ARX9YJZB7|Mq(&V^Kp8y5nCUj(Mj%cAj~sDnwePx6&iApc#Hu$!MDhqkgL=nrUDebXM-!AYkzTsBcZ;K-lREhqYuRRx#4`sBp@rwOe9Ac<DXASw`KIt_fVzmI8WoQ=WtXNcj5fwxf<Uh$2LQ`HxfC-GgZfFCSk=uZwwP)NXx@Q3s>RJE#*z`?B3La<}q5RA$93=;@NgN|qkoAQArn8Up!lp@EFkI?blK4+1o*ZNt1<SifYmkA2t1hy)Nqs2BKAqR6wRjdmtrU|%S?%{ZHbzODf65M!Vl)?9X?tEO36vDw#D$`pr{RlA{1Z1a}<FbR`3c7)<(hl5juGxkFBT46`B;>JH)Ub_CHjQ0{`jQULV9hh=I&?MApPs8Z-J<2*l%uB>LH_Ae8B4m&!em_M(tZV!k*7u40*`z8WFp^TmA&m|Zrxbt_9p3UG>$JXib$=<;$uok%L6M%xt)~D53GM7Ybzbkgf^px-?`uiT0xgF)6~KICW{f_vTo_t{CCtqsUc`9sPXBbQFKK~7cw)?KF4C+uBG(e=&cQWwbHPBsiW#mbOlWAeWhw_sh>#F73qDH1ZEp^$v96*EUu3<^L_HF*31JH(l@S)2>G&Se_QHonY3`Oj`B03v|I`Fm95#V6UfXSZ*C!s6&#}Vx@fy~#DTT5PTy7KCuQXL`DO;|@>a0$SkgTJkKWIYEypPCm#07gS)n|XAQCSpfQmWV*#rDaBQa8=wC-O<M>dMiTi$vk^GXPrcUn6#}NITEXrJ)?LC|y&+H{zor$f!<`jqhOJn>_kk@F(4^Pe;r1D#4^7yBqZXx?w4S?&d5TZ;FVhM=V--F76qx-@J#UB~Ph4q!<z(8F|pwVQC*p_4RR7Dv);>-Q<uLS=OD5jJttlQGn;ISi%H?V3Vq12KY=DBpPaJAgqwaX7KMn+=p_PTN9jMVIK9<e)^2^^BP7oR5*sl*NS`zg}e{h#!!Ebi$c)XCx2{$$r=m{+P`V%a42Wc?IbdE5Lczq$9_s{AYPL*d(TOGBN@qd%}r+LygSWs3DBd)Os_C3GGR0OnU4Imj6l%B6T@0$h8~kIU^WPa<#SYK54{;~Sk3gVk%ORkhpf0R5mEha3x5O#B_#A0_ET;wlV&ohdiU3{RC19MH}+V9lyg|z@y0qE0C-q6&9*QKh2-Dlh5U@k>FsCLvj(sxgt|qfpBN8i()y46nH{|=PPG{vRJW{|Nv}GC${P)3!InaVT?zjpo;(iIyGQ&1D3ArE8mA~uEW-qELBZ<Z-$OWr5D!0;)D?(}ZWc`jDxxk{;~oKnW(e|F5zt|wK4@WYQ;5jg#4a#g+!~QXr_+llG|+sQRwNUfj8N=ODupyyLm8mrzFQ|kzQLp&^K+p?)v@6HFOei5!ubF=4~tKuh8A)Sz}aoO*vsXVi;=BsS(R!dr^OVsGe*~JXlFZ>&^uL*G=D|JSu~N-pp@l*Ist|c*6?aC2iV|J`=Xr1{znp3{Z&dx)~)Id{;bL$Uey#F!w@2@v`$o36KoZH7dL?W^ycWAjLh=lB<OzC$Z}+1s5=RuffT%Qu{X8>8r<JN32TayF(F}c5s2yJsbkH^SEnm@nF4|z3KdN`uL~+KkbP<?U7E*bkJ~$~Vtc2ehbEf;WrG7v=-IJNrwr_NO6H5LI=WtNz?k>n*tmYZTG7)eZ=;n$6`^dh5;ap_Mx1169l7M-k;@_P#{*p*`D2c^MC2TLm7)J3XGGXGa6Nl^zeI3`P6~oroiy`F*xZn)DCqBj?gRao&<3q<&DdqQrTY_6Tj<pK`yJII>mF)RS+T$%2u<ezVeKhoY9OU-(LxvDQX`75nrda#qG->f?G1pa2KQ<Ws8kP|G_Hf;3my=`-=8eE8ibz8VPB829Rt@$IDfF~L@&=DXgj{1&#|pJ!v&Et@(KuzzZ;H-0|n3Bhhd$qgvUN&L#oJ0@2-~Sku$Skz{@``fx%DF9zSX9Cl{D(R+y{jGnBy6hOd7GOX^6zGj-qD!29Bt{)Mx)@`%VFc&(`rWNg_K1Pm)Xb@fbqZ7?E?$-=TDOdVnfr=RMF1MA|<D*-tq&`!?<gZnk5ywN~C6Dupln40799D?dr+A22YFrrrnuWeTNx{zDH(~5aFs}%#pra`Vld{oEX4fI4S!{jgc_+-?UzvaC9mo6ZMHfwyJp`aY^y+tr{q|lH^O1wFut~bq{hv7N322e56dLeMuU1<m|nQznCRo_#92^}^i#Wa*o0JeDdFVqt&Ktq|b3LkL(wQS!x!RV3rV=#aV`u$*A;aG|}y7g8U9d2P%z<o$@N{bk1C_@2$bZaab;Eiphjtl_egzUdKCadd$10yUZQ$=S<Xx=hEx&PsU?B}N0kZ}Zpc>{)GF^7rc>==!Q5c<LUCPF%Imw)J~pFfk90X3pxd?B0!hk-Nt&Ux$JqptL6m{5u{)XUyS_f~#EYfY?A7K4nrappylgDCWex@wpIXMCGB@mtP}zyWm<EavnmnlYw61OBNbMkXY!0V!v(b4v=Ko8vPE;V-Y#8BrMMClOM>$VH@*OT=lZNyPIHeS)Q2TXS*{&Ke*K(wA~fT`VcZwdgtN;@5XY<=ZX(>23kgPNbGEK|OII0-0|3HT7{08Kby*3tNfTv*at@a-U?{uP^yKSiuvCWqImXEap>Mc8#|Od2*6VBC;jk^cQ`yj-~0iUlKcRn8?ZDoLszL-w_UBbfPgb#Inl(Q%O@6LxKESuyxoM5cw-PlDbYmE^4#xyCtEkyrx}vjSMRkU|#{4R0@Ta4NVPVX2j(VEpD*gQRo>ATY1V$5kz~KX!eZ81YVcE<dU=s-LXfwBL-WL^geru1i9Rnh~4#z{TrA_S`|83z^j;l(d-vjF_Fo=OOhlUHqB)>9+j@;!!<3dk=GQN#-e*)d%}ytDW%{GlR={1`$jPj5#3rqdHrR8%tHBuz{>U8F9htV`2VJ4w_KfZsi6-57ecsN`T3&{!2kRkUf%|oIPt&eut`>D9l*|z#Sb+l>`<9P++`OP8)U1At49-X?x3w*bAOqBnFjxsji177zrH+%J_-0=8%z(-w1pa0dCRZP^!+1;e+1~Q+EKRua&#I`4nzs~31CiGWW3;xf>}{2BYwN+abiePBfLC_buyjAbptqP+P_@+@k3l$*x8(1`(0xa6S}I2P&`f1^qV!AETTwix2sRw=0i_92`NDxUsJLzP)6jtbQUT|KI|EB{=T0eHnq{TWrN$K9yHr$F7`18`^8S*`}C|{f%Xx>y?=Xd+>PgeZBKmi9D@O9MZEk42D)@OR1`ckC*mCL`L4YQBX|p2_Db#_jlUujS%^wYQVTVfGo47sr}Pe&SdQ`eXvGrF4EM3cGOt3?=lWp-kib6WD)=|5%z}$NFI}m|2P+SZWVj&Ct-}w`v8MoZbm7hfb%>0DRb<Gb-S(-DF<LUZ+DvgWDs|u|Um<Wg#7<1NdZ`IhyxVsy#K3A*e^CHhD&8WrEM5HD46u|~O9b>zDs%&oS)#HT4H{Dn3@>{`#W|}0`Z=A7B!6A7D|q@#x@c2zV0rOf=;BYj21;!H%ZFN!vC3$1$EoBt#WNW8mBS-vLPGzAPpf70=9wzd!vQmgVM-z-nq$KJ5t}A5jhXBGcF&gBg`<xy2vXrrA33V5{(qnZzp8)AN`I`Nv9AL;!jFhSQy9g8u_lt%w&iKnPg?1}b&NZNgfwo-Y=s7oA&~%yI8iY<uw9q0FpjpyunQaT>(S)|Y-3vK@7YC6Dpwu&yZfG2N*A}xwNN7AwB_<tBsRh~$ma25QGs8aS;3b=nL|Tfr^w<Qabk03yxq#!;kjfGpkoz$a-iox@ip%2vd6&UkJiOByb+VZDFNixSbi4{OaPH$AJ8kn&HpW51R$zn?nKW5*M*0&;N*leS&M6D8-@W66VH`u&+AhaSa4ra8ql_0y4$IZx>uMeWF1?vSx5&)T}N{lgjg0mK=XS8(TE&Goo;gTfYxg-ocZZE!dKj=FROK;+$=G<J8RDp6uibJz*67Jdq|+fKpmj9>Ves+FdUOec|KA$0abeL5FOVv6f#cZ>417?aoKbt&-2*GvVe2A|HnhO@xm<@Z)e(SRe(19CLVbL7q>z&@i5^*-_V*)-s42N%Vi=Vj$xsAO}X{U-Ob3TPzSVRHF6^r#0z2t|NGS#<kmL}4~rN#t5AiKzm@gGk-jyhU7u&f?3s*<F4qLC)}ncy{5zR8zH&g>7O=U?@PPz2y<N;WBx8>pm|8L49FDBdEpMbIGB;~%M-Cg6P4JYU1dj($Qay(VWpNP#5kg+*j@gk3_x(xmy(F{CrW;5vhiZuc0Fta*cpt+euA|GGt<GFB7*p`K$7ju=6eEuAgHqIBs(tK<I0dy5=!hukYXhL&&)BhsYgmf3ZVzJBqVM*5Mk<gsJ0OWDY=ED((jCYV0a4gsyaw17NQOU;0*#!k(f4a^I+An`i2)D;4cbMwd7hfVrlR~CH6r0l95TW+vZh|bSFG)UPSZDr%S&TzxJqxM-Z4}&VXN_L%iMI;w3?z4Uvm-}_GhwE(dj%0c-AD=Wgp~2{X@<lC`w}*PQd>$v&2vheINH2&sq3#=RCgN6A%T>V14$IF%(~4ny@rl+H~ogdnlC*<R*?n2;QC;`2**<LlFMLG`Ml({dW6TW7#Z48fERA{RRuBy(Lj4%%2#@v;a<L>~tec4#S>;C`O)C0qECSY+C@N!zwSn;P1&fR`g|C{Is|SThR!C@onPEqMUGZ1wzIig=mWfSi;V;^%Ui-?kf%Sn%<93L~ngh3I~9F4c8Dtp6P%bWG|laDT@hb^;D+BecO6ZuFPEW4QG)}i4Z^4M_21yM5No(^9&wAOH@B?phP;e<9BWOIuyS`O<69Xs(7f!xevc>F)!~^H)2Ea`bNt9ESbk6y14vc(E?NuGYO&xd_vETgp0MgjL}zj*qRa=5L8{W7k4ZUX!1X18`G~lKT5w5g_uOqwrLhG($rD5g=_cA9Ob<8Se&Z*DR7DJFhTFg#IihF!)r1;;B`-^zxVA#N1Ruftn|pRZ-kZ@f4@u|b2=3LCwPz9-nm*?^rjqcbZGAQTY-Lt|03IwvhG-9-`u_HNtlcICEP4$J=r%<scA_6=MrznFq4S^sV%Q2V7}HN74i=in8X2|+UX}HloA#GhZ$hbI|F6a{ab>0R-~DYO;CAQ4tJ3KMiL%9C2rsF)Evp<w_g9bPHbo~fhPnGE{!nUW6*uN{9>vr3)`_BS7jtW<VdC2noKY7cHn=>NfPY!tueq_{hHtD*)`a7tqNgGQ7_6GbeHc`PzMzQn5Bp1^<jv6Y8b+p@!)I$Pb?}5G-B?D2tGR;+AJ)?-;kN$wjpj$3+Id2dT4zTp$XfLZRV&UsjFV%RDmR|hVazU|F6mN+=RVr2iM2J{4~jtA2YSf9B<yNG*cv1Fq`J>G>`}`FYzvIJqYdDVq=^QW+ZO$(j}IX#y(b+8VWyHlN$D*un|1dxiQo|fIEvL)oS?Kh#UJOsvI#4w={<*m7qSjdZlQxZF8k&iefB@-Y_Mt>rA5x-@dmY$ST>}a!i#6sA9;2onyyB$*Sf1-b5sVi#t7ANw?J$QtT(Z!?Y61Xkr|nLqip-eh}zrj{HRi%OM4-u|+`VoFvgA=%<ZpllD)OqKJMmC@?!2h>vM@$_>`}&L&hHR)e1%)L}d-#*7N=Z+d=xpt@2HHD13l|0+ouIYbwUubAH99k<@??!cU!fk2h!$G1;in2B{TVZVduyJnHVBT!}cL}Tr+G_u4$+L5Iq5;Qn6&x#8+G9@#Itfk}z@<pp;{EqMIGISF8h`B6cL8Gs@N$>@AT{7=*BaFIi4iN*nVcpR+fF}i@rncrb0tFg?<ojlw^9urhLp^<nu@(;^B|#tq<QotdpVEd1<oZ8?mGC(^KeFCN^7w|QPbp(N**7~fh+fOgFQY+D9%6^y*jyWVu*T6$T?MLa(3_dUaN0w_o27{!MZ$ZTKGp5Zp7&hU3KsepqgNDBy{hhz&e#)WXg?p=bs%s4THY2zGe*XvXIR>9)mAq{1Go80BQsOW6mXU4iP9jot7NpIw$q|MvoX9;N^g{(MeaDbsHT?Vi$Ka$A)CJA8ctDY3FST%4h)@%B}dGJr#CvFVdYE%2I|=I5u^=gbvG3*&=U2_q~_$Jg!5u(#$>!{CIS}o>W|uUHXbk4GB0t>7TFE@R81>bOwjQumXzNxSK^x%UnN1?chp1x?Hh!W65#-tQDr^!o&k2z;|*T8`((X8k|(3RYp2XS!SbQrPxl7JwbtQdmU>)N;}2TO_r@?~NgfEq02HblF`t<rQ?CqTVG4K0ESSe(0aLk!QseRj$HDQ73HPxbeY0I5Q66kmD#b-1pqnL#;c83i;dRxtK|!NEnE{=3ZxV5&|8UCvlEV3|=DsSrfZq4)7{RWMpiKN&h9(1QIzQqr9#i}7z5$S^@eHHHP%hOEya71ebdZO19ZR@cH?we;fevis4TS1)jTJc(3={9Vku{zwoqA-Wi5(Tj83}g#$}mL)i%Xq=YAJ+it?JC)+i}!ernKutBL>FPNQGk@>|x9mNkaO{gLHuDDO895UEBNCCI;)V4pZy|<uBsV)SN{KyN(D@$QaL-X^62B9^ax(s<%=-9gw6>Dz1=>k-OraRu;I1LiUDo(3%yIG3#L}Um{#TU`>exeo8apXs5QwpMywR90Ts36>dZd<VM0(wDFCyMvjn>f%k~74veP5h^dJJqL9;X5t5|TV3haoA8GwzHY{s(q)D&nR(h6}X2n}q?03}|kB&qh6+!w@+XO8SO4@KPePsRc35MV@u@1o5V4d-UXC!@G`s`=vKw;wy0V?e-g^8cu5psX(>qWYWpTmk?ZOtanFz%p534X%Ed(ZG&)0zj#k?vc9%>_zPAx2vCOqMbdF|w-6@8NGN_h??*t(+$A$A7GgpLKVDVrF{#=^^dk_Rl>P9&?tvw_zid#EYUkgzwV!Kq#(uLC4!Ok^!%t*!a7BSuqXwDY39aKMieu{MWHJCSq&dek&<)vHhm%6`XlxnEQ9-+3Z6Q*cn%D;XMkP&_H($6!<G55=7LYGePk_`BwrB1Q5LmO*dgWLc>dd00fs&zj=r!aDJ?Vv5TR}dX!=%0y1kRFUs39m&{Zxgi6b>MPP`hn;w)!^F5RA<bRbU=WtybIb_>(?1PfE{qfC(gq-xD7}GVdwF>lj^jUm$9IB)sIz_Sxj+5X*!}7LWyw;+{n!?4)GfAx6-y9oMAB2^haH|rJ@Xim+#ZSBfdzIztY#ri(2&)8k&Rq4V(gqG#C7k%JK^*5Pox({!)qYT8d(i;UkUL#sObe15utPbtB+P}BYdeobm}z7bIl>V%+Y1p#-DacgkB{Y1=kG(ahB<BBI{SfU@^RW|B$+tBu4oxT;~~={=Xa%9CAELHN``-Mm5kLE;Bth8C5<Y8egs}u!W9@?S>n5u%{%xK{1>PdspvM&LUHV1-9ar01Mu>^F3T@pi!6!kc|TxFo<Oe4L-02-8gI5^g^`&(&DkMb92?J6Z+j;c1V2~squJ_JCt?d8Q`}69fgp#+!a^Wc$zR2hRTptU@{wTOJ$5(OsB$?nah1>&t3BV4LI%CsKQmOPZ?M36?njN7W_>9A7`E3VE`dI>545tMLTkh6Sid5U%lSz*oz<Z9b)vvtZON8Q6dWd@lWPm1oP4E@#%CBPG+U9~cY9fq9gv$diSVHPPC;l+%dEN*(+w}EGc#*Iaw+#hA*ck|B=+ijp%iZk0OMT0X*JOPs1`|o+dV_}cbg-?PoJ3gqB6RFPXCXq4Lu+dbk;e7nCzJ6oh&DkA`|BOw(tvzT6<OwMFi5cR#Izzh}2TrAQBgZxD{VQ$#IM(JuwYvTz90Q#O?Z0MT{nqD(eKA0dsdmb@-!cfE@M-WkdnS9cWB9S|FQd(}k*ZA32`>l*(&ddImSzsuRMZv=@xg0kYkQ+xrOd9Z>7+9E0nM0>(n*>Yanp0El^40u_U)w}8iHQ1bXNz_}LtL2#K8r!4JBZ@?=#8A%{E(=3*71w#)crK0y2$Fv1kpgrvn!}bnc>HGs2T0hn<LI730Mx>j4O<(t-?Nd$#bm%1KDp&r&VErL!{U#!{y7h(lr`qD~5$tj$z@J#zig*ME<7+r1f2YUE8IkZRlGMdke12qMj8O%!1tELOInHBr<tEGj;UzTdDd`zA+eoujPRGn70EEmOWHc9mBS3EOl2iI-pUoxy@4b-zX~6@lj6qjcft~Nr;Ygi|6)_7}j|fj5Zx2o!Lu6RFq$rLLN7jMJerKKS#87|Ow`}Zid$rh2$g}%6!g=VZ%FYiiyVR_6So`elV=Yq`#6JxQiFbS9g2tRgCQxQ7KzASDx2iV1)(@}X8!Z?62BDS8!ljI-ur<mipjS@x>=YEt`V@}KEX~94F1G{3H)lUl=JX0eFrtbJ`&?#pPBR>|Y|1a3hu%-+H$75_seArf%FoKzzRu}=D5Y*f!<3=E1sxOkbbPdpW=h-8__(c$w|PDfAy-<io41foISI5!f#nYg&Na2kl~t&)lDyu=xAB07Fh$c|3R8g`R-;oy!=jiEa^Gm|@>p&!%}#>S^{=xq7^)cN4w9abkOJiQh=(*L3hylUjT#+a2z}lA(YTF1^JZ}oJ9K0Qu#Lwgx~4@>!l8A>CFC>n6e>`r$BLb*{3NQHUIfvWC--e>P98IOch;Tqy(@5eR;c!`Yrf0ALPr0F3HpP)A(DgqJ44uh)n^V`-fPhe&`C?}iXnu{VhFQsC&L}2*Ds0H|1E?2yXgLF6Y6J7K=j-*4Pld>;i)LniqYBJJ>(&dJ;)Z6KPS_*vzXeM7wi{j-tW&|2V)_*dURst(~;0`LLKTX9ddK(5E|G`naPMcT}vP~>Mp*G#V~-a^|ocwi6=(}&ah}&#9zG7=3we};fLybvF$EGHur`jIlvO%Fh`95ZA6k*!TG_`OdCs4pjqN1yv)vNS^O(8)>Fxr*V$EKv=R;GU}_99z`!sd*j&O6rikLX{|@aWRU2!-KIT<18^4Rg3q2f5_GaBC|K&cU@1&3ETnf#mCYD{woP08!_2H(Wr+=Vun&`c&=ir)UY?D*>BU4s%@tD~p<6@uUTvc9aIH<6GDV4lMSK&yn9`Zvh&<4pw2C9XEZ<G;K6mQC5UiMWdTkMrVH(_*^Zd64EPnQ<Db<GT8!`<DkJRvKC209U^AB3&mZ29zq|DJe^n)sD3Ao)o8;lOG4&1RU9E#d#+I<0MG`IP&)N(Wn5Fg8A`<x{E_jwo(s@-(8kH0B8y{9Q^TJz1Gu>Nj|D5p)P=9<`bb;?=I5*jP)PD#%&#Y|RIH;?u}<j7}N1EGZ4oG9uM-?JU=7Ay|CzZ4lGlVE2Zhwc4P4(cEC*gLt2^8M3^y3k2^2=vt&~{RaCd0(8}!52BRWj{BnJZOyD`(o@YK;bx@t79A99G3*z5lG1Za$TuZQOqid)Po86H&XG-K5To++F8w8y*U4ZebWq*|$u$;mZMWX}!lG_jiYmK+!h$J9XuLykeaaIPyYJ8?Ckt;xYZb@irfVexX0ngjagm*_VukX(dO<V7WPYz!jm%+ZB5i06fT#BW&ya@V4AEAGP0FCLTj9NFIS13qopaUjh{BGa5Ju8IGdP;}!@J2ieZmiI6Y3`Z47Q)5SXx~jRn3M4wH)7D$D)y!zcDq}k9mksAx~bsZqL2Vdssv6!I05PxH#;ajuIA9^n16?j$fp)?mITk<dJ5&s_hHdrv*vZA>jrJ13Q?lA3D^)rLNInsJoRf$<AU>f7omChi8W~^fZl_3nO`+^d3l-cs%*MzR9Y^?Yh`e+!!uuU2+_*r3kflxknKLAFaur@8A?D_vj-fKcRK^`Vc0fdEA6mb&c|&*)x6Q;@9A{!%Dk=H2Sd@3m2GjNlTjBm;BbRj4kKV38shvN#(%yoLC2JaH&|b7{>uQNS;HK0$y%9&2)aM;aHPimzHkNtd0H{Zk4`MfuoapMecMi&4tL4V&nZWbUmHZzvKBQ7Kj}w%$wbad1L6~fpJ<WA@JfmaGk3-L6Pignw@kDjq1<phSzTz{<s=0j1X>tgd0$rtuVWwaNg%!BR%d~S80>JpG}>y@RG12uj?*pI2O>XU3U7MYXib!C5O;tx)KE_StN&XSE43G3$sMyLvt3(qNkv1#Lzw;=b+Ov1`<0i94d+|V~$4nSO)q)Y@JvaTqfu1cN~xCL1qS#Kah80sBaQK)sBi*E2Eidftp~WowplKQVKw*DAf;eF)GW&sC+^0^a{y(Pt4wMfc9SA4%_ddy{aq6=gN3R_LBeYjR!lje!i(H6y?26yOnlb>HT>x;GB^+^xmZe;t=n8%)r$QzR*2c)q2{(oV=WMx|TgFI$+iGmU6;>sR=pnKRfqZK#4D46PUrioCVVLg_;#)?N(aY<>Yv9V4jAp_mjlPvgv?FrK$+vq}Jbx71>f0=sKC?N>uW(-H{3VvF6Iv+<sFMtt<S^72lBWgi}~0wbw{I)$}JSW}PGllM~@5a}4RvPOxVL;tgF)>hcvtjj~q)_aJU`+A_%Yc{}GL+_*|1e_W_Mu0Z6$xw_>XWKG8ZyOgYQ%v$qD>XUE}A#r{eZ5wkN>DcJF$8|ckR6VT&0DTRo?4oWNWf2UFWyq*4RI?I(YhxIVMs^?y)iHUwyzZCqr^ju_H$N0qv+n}gmreheSA<<cvUNdzx4sI-lPzjlg!06wHy>8!xe$DZ#dlk-P%=lRP?;9UO_DM0tNW^6;PI%uJ{#&AV+Uxi3mYWJ<Y2qZY7F<`VvHy)QoN9oc$m?bgv<Sm%cnH&AC())J0c!<&CgN`8QcFlhxQVXNNVw6<w=S&t`64grxg~#rPTU}8mHamK(AUNYb;ZAjws<7ad%M&1V&%sy!Jf`2W2MLf7R`?B=(Wm=7VXqy%VUOnw3;rM8{PX(=^lgfV_o%vLL4lK#|cdLPge=IUCDJvoyL1v)vq-e&L6g0f(KetB)r`!V6x3WEe7WL(mohNK+k^p`MP-wo)4Ra5~^3C7gkhg6#)9MEq8JrRdnK$v#D!#A-*t%UwH--N2RO5Zv!V{y46XnH$@n`8GPIx&}JKYgf#fp2PLv@h2J%+B`FlU>52aKQy|#gL*sz$(^2E;5;We8~<{D9%noZRKpgg>N@PHLirt{Fe&+7&!r1M!LLeADyOWKl;!l+O3S%85UX^rbyXN;u0-@N=+uWC`-L4at0;3eT^Jo%0VId)b9ha_;3>W;l_Uv_>>gTS8BjYu>!Mh*$>2lZC;PnLtaC5=cG2YU4_)9kHVF@f;0?6?4*gqJzG&;X9LY!1s<1#$53&lmSC{5nUuO?GRZ#8iT#*}y^k5iN_yiJhixx9vV1C1xM5-)Vc)4F^#LVnMQ`V;1ropig2gnM(dMm(}<hWp_S97D^!qhDF$YdC-9O}9kW92Us2fJid$a;Z9xT)a05wJ+$6Y%SjV7X#hy{&qqC0KKZ6__^U9(sg<4+}p?1BxJu4=K9gBe1eh5t@azbSPP2yDu5#;B1naOrfAJXkpHqo3Qr^Rc%Kxw7-8}ZP0<>q5LC!6~r=Xo~f039N2oSkYkljVSS@0UCF2aR|f_GtGffXgX#jS|AVe?2?MM3?RmkTKC=c(R8q<pIeh*ZREm+3HM3{m{3vUBrpgpQvJ4h02ylX?v9Yh4TeD_wpPjVyzF_WyYM~_6_R>4*My)+E@>I1p^IQ@~XgcxIc>&)?Y{-0$2@8lyYaA9I58iLljxcU&HlQLRB+D#GG6;d5XB)^ix`Sn#0wbAjZ}O#uW%Ea+*(~k<7Z=p(^Y(&5V12%u)~zsFwTO%`x^##sT3tR?yA&GQ_x!3KT9g)dV^yYfMa=Gg&QIGVE^k~6mpposK)z;+%`CSEJ46{$yz-i2%lK&`w;jfgj}r13uybXcOkE#2iI&fH!Q`mJL!&Icukd`Hf(LgC8kZU9bNMa0TW*2Rq9JRVC0u>kJLbsM#vvimH;TRXhVA^Tr3*p=hU=75^?VUW(zC((#bkw5FF>?9834vlMXk=_^_eKh#so>T*R4bTu;>6*UIZ*I;_;<q#=rSRF&J2bjYuN?+*~Muj6?81#(`gR0q(jDjZ<3|gZeu+!49*JJrA1`Y4>zI5BaNKmrH3|HUHpR=_}TS;26ayfax}|qvLvo_pG#c;i7L710R&6xu+j$)WhiMH1Z=kw8~94>9afR^d20_6r63I<b>5mGhEIg3+v$JtiLSqb6>>&gb-y75iF@6tqLg6?y!>T3wKC<9|e*it}|%fIDejRQb~Q~JAkkF7JkKZ#y@M6Y$hs{x$*))%vGSKky!`@gx4k##acNNj1&HZ^WoGg23~^nkrT@VfG)X^hAVOrp^j^A*?nP`53)df=V_Qoa-B}=qaX<IL#^;*Yfr85MpZ>%OZ-_k(ehpf8}c$6@Q-pddlPa-9~dwl7Qp_~Xpq)|AfEyA?sZu?CRLivQvLAWa^B{!OS<DM>?DJzXP&^~dKuE|zBzEr{VBD0erX2{Op_dB9xve-v_0J{LS;(u{9?NbE}Y=2Ll1;^LzQ62Nkcfx5c*O}+#9}J%~iM0RVm|ga0aPsruHsZdAq9Pro=#8hOeY?HNy=p_81Pj0a+aGBZVeSQWZI6P(`&8J%GS4uYn*LH`|z|q%K>dNtUjC8;Bo**sKZsdAw4Wwyg!nJ)AAm+<dU`0?_EYnPp8CipT1wEe?j5@Es+gFc{*yt0<H@OG^&!8zU2~7_t2CHxL{1pxcGLT=;ys6_=N=z+&4~2wKpCN+?r`Ae{;W;(wCWBwXM=mv~gRG)31mD{aqEQ)7mS$WxcYMdqOSv4!(j4TnU^sHi^X^D)1wabJm=IM{DtzXZH-i<p!MvlhTr6%A!wNm}LLZO7W~`Z6irm;66}R8X5=omcVBahO4r%4v1T6n4^ocY`vN0vvl=@1~q6=JG-R@T^7VPp*e&oEH9lx(SpOI;zm_95|O&Ra$Njl2(NOF&!|aCIqHLu<t_uXTfKD6k9p}Mw@N&q_88eEpkTuvX&0KlX>Be#qL68=`pj3;Ju(y?nv&cQXx)@Z6d#yfAe?Zr&JXxH3>hc#2DF9kvCNp;CLFckgt!}-4M4Dg^X_g*N~uIVpx0dJA5^ulrOYUu}X>Gdn$p5s?;6Ps9fAv0+Txg`)X?!h=wa`L5N&JuSqEmm?XtD6bS&SwF`N#0trcQTXAj7f_Ci+)&tVDV2X=>&EDBi`)z1LPLIp`#vu~X+kR^~S*7UXi>qJwmLWl@izTaJhJY;ZvfgQIYeB<07PAo;+Q@m*{0Rw9AAQ+1x2oKmHM4wH*BXwJSAK1|{sp~khCn+n+-zXiKdH*}ogp3ec+wSDUx&-f!~_Fbstx2BVDJQhyjhjifI^yniuU2O2Hgi<+EHkBN17TX(RUf5M><-3^2H=K6nWZ>43X)&ORaNsaZ2f1<uGum4;7L#0xTHyDT8l3AP7<B_rNWgtf4eKujI=h+&%?lHHjt#PbJGgI<XOG)#<2k?EdN$nMBSwSbKe>K|n@+;0)`Dup!KWP2L^}ORPS&%7nlrn@_yCt+#H^9UIVrU-D3svqvnRyjJ=Ob+!yIi%)m4S3hchDD9nP`!<B!d86Nj6Z@)rJ?xd!X#zlmuZxZ8CPmdn!uw6!kxiv2@Bs?`*ueGj0<6~QkgINNGaQ_E!%F82fqK+4I3UnmRxO*({0kA2(76Lji~(JLR)&Jx7(N3_St-Hqqp-<n)sGQ&?4%kUp^7#dE*+oleF-VQ8Uk>32?xXI*Vuwx&FMO3WoIQefuFzm?=pI1PDTUT*eoOpf)4Exkz+?#zJdi3U=W&OALXH<r<l8^)8vMz_io0<?Rxa((AgLK4Aa*`0(D9Fl~U(%UJp8m<Y@#Q%fryUO+G~|GQe4YdSbM167wlI3Z-`V$>p(cqKzFd{geJm84zlYuIfD!CSW)#ABoHcnh2_(K48rkTCRy#NN1qJAS1u&Gn`06kKNz?$BwS?n)~{%GT5siALwT1Ve|ptDJBox_`Y5X?U|A$$Fri~2=r7$zC8;Tm;S3^(ecP_B7+`IH&Doyevpv2TkxK>#*Xdrk>Gec4%J$c4#wIEi_VhSALx16$LQ-`?mr1{WwAs$mJdAx$bi*{D^mo_k<7NZ-TpeC6i?syoM0hZmL$XvaJ$utA$%{s*2urg$gF-GR<M!7p#xnt<=hA$L=cR24YPPSgmpQ3vS4bg<lH{=oLhepz-5~{OlQrrLB8k?4W8U;qH19D|5c|G*9Ow_ZH1@|;(uuIvxtZa<te`(EOirrGRifbCux`y(h4k|Ax7F=e#KjjJ+2@j4eCMUag^yDtzJ<~onjy;5%x5h0o-<2XiL`uiAmbqRk{7YTNMK2R#hfMEEv)=RY+=OuJ!jwPzvG%+5$>a-#q&ah0ei2dmwLf?Pu`J)KV6@wRaRT)_HSx+)y}Web^x;T;86r+VR3<W=#w}$j3dvW`n4Y{7PX53^5(#N8o(|XQx;<PdVW~Q}T~4`U5U~bXH8lz;s3_&4Q^rH($IUD}vy{DRLabmZ0MFu~QrvEX17eQhYM3o!N2}XV9+Eg&1dB13PX4&S^3^rM0CQAVXAU6=D<<pd*CtyM!u}RGry@b(&>T*2pEph-p6XqInOrHz{Tua4Sg>XIjcPIX#<4M8^msQ*4I$u5jIF?nw5du^ni5FCq$!#$PYH;wN4PzmP@TYu`e{&B&9FD=6>)nc_*cNX)3cO6FyRyAvT61+<Bg_;_U$oGNE$rV-z38vz1obRTjIXn;`Zad+rNz0KiXIyk{*8Bo_reh>;9U|cVjNz|5qF+yUG+mHPaG`luBo3(fI5`k^0k@QYM-TJ)9*eq-qeZ?UvxrL5mE$OtUnWVxN5(teV4StifvocbltGGqwS43Jg1HF$V3czhpc<3S@k~%FS904sHce$Xrc5*8xKRqxtGfnfKdGiq``Bv>I!%z023@<gnO(ZhdQSCKtbueDl#g+<ZU9yZUMjd>Ju(Q#T$p1tI@Utx1D01jWP$rDaen!P2Nl`sY_)2q`5$O$OcMcykOhX}<DB-suOe@$GPfA_U&4#VZ%PPtD?W#i3kHhWlT$1rxV$In|ex@L4X(O8{gs09x`AOlC1gyWigGJq-IFi0)s)!`2I2<09V+_g?_zp;fHINsnS1}g_FSkOB1Tj*Wc^~$~D&8s@<L!8&)cPlBY!L$D2511cN^Ug~>#P5~eW*Y=^8~(RRREQBn2l0?9nqyK1!vX=Dco2^w%Fyy7T0ROAYVx@Un`PzO@}}HxD9BH-<1t$oJ+;s*WDw$W~_Rt@JA(q!uC)qk2Lf&pQR?YXZ6FjOTm(oJ<xIkFBB^G*sK?i7gx6hqn%P7ZVihSq7c4hknyO%07L;cMpXdCAEQgWbe&4i5O~q1lSVouu+T##t3Ui!&OtKg3v~98P?}<D7Fy^txk5m?Ti6mou)G`2L|)kCO{66>g0i>+hbc=JS|plRbshmY2L|U#tP%V0#Z6V}{u(8vKqb}eAtfnHSw`JRv!JU_N%C6@=QyPyNfqTnmcFROGpec_rR81-zDJ^;j$OM8d|Cned&CtvAaT?I0F0hGR)>TmLJEWMK!fO`fo5R6(&O`{i+w0QBQqPRtZ%QEQl^wrinMYQ*}g$m2S9ZNCO!c(0c8PBS+f}47!M;_oX^8j=An3a^TxG%Ig5GASZ-|G&})P7eulFy9c7{FR2dA!ul?p7+`TT>8$jeeKUC<u98U7;ZZmca#)X>fRUYdzF6@Qwo~U^mW)pPLR~uuRqrAPb`#Gamb9$I<3nx(8t-A||qIf9gFh7QKAZIZkhT|ITh23#;p?hb)E{sXO*3OLC&F-&L&dsn6@C_>zDh~zgK@JDzYgU8dC}e8DWD)W{1F7L#cTd@a0+n*BaJOA!e6`q1rmER&w_^)CzHw}YgR(qXe6z2L+xj_&Gye{wW=L)ox7ReSLWhuj@*wM`sv<CoL?=0~>N}_m#^>f|Oe4QD*uV!fj~j~_cG!%)RyrEJqxQFb`PTVnlW9?%Gv5(nHURV3MtS@8usk>!O$Nf4v9Iku@8t$P1{wemkS>*lDxX@IE>s|FkXtil?AyK;;@AYlShh~<bT~nN-L?#6fJ_sKE8spuGFn0=?~5Jlr9<)zR<D&#dHZok%~ScGzPsnpeHprS->1=iXN(%X8+@KDI>@?GZ)Da>^(Ubb^QR1%*>A2ghuIyYU4}QB{Q8NQ^uBvzb*!r(>8aY|$7z?nDRkBp<Ive%7#!=P)Z=SfVplgU$KZTsJ-+92eeP7>yw)5|26FGjYIQtrHsTt#!uH5!X6y4c8;s2}%={*Mzx=8$_GY8E2VLVde=P?XiJT)jz2?G%dX2>7&NhE{<i0qy@9V#13|sdEy>aV4l8IBux*7Jz@QGq3`M(O^DsM*H2$PRr>%Us=>=<g>#x~mT8am_Hymfl<G5lxSZb9#i8~+#>-|Rug)oT@^xGH4r;{+7T5$WP83!nz7D5z8$a(NU~JfBbk03A+vC?Ubm{q9b?traO+g*UkWtaSUWq$E9bE<0_@HH`b+k0MoA9A2;pF}Wb|Z~xYGx2_OWB7lR5$MC^`q2r@9#^}7cZgn4XqqABiuswB;UGuxpkpjdt07Z)rB}&4U`^^a7#~W|Ec8Ipk-<NgbTEM&L?$bHrgoL^FeXDOXm;wl<{q|Ra1(c{-izyFPz&Qrt0Z5er0(-!&2bArrGc=gM)UzMIj1a;La}R8l<*JJ`J%25>WYlOh5?v5JDA6La%)&+>4s-;PBFz_%^iC~|%Fw+Wb7)<nMG_HN(!^?ER2333VrptxMxy>6i7XKjqnx`c(KY&*L@9Df?&)RZB40!%??MH4r372PWR2NMeWOGo^`>;Dj}F^zT3MaO)~Y<M(*aGOMgU}a^%#j_dL87hklfhV2o^$mQC#~lr+bl**QH~ca>{GMCLoDK!!=#f<US;qe%d5Wqz$J*wO8FJ|1FuN3ldBR3`_zDBslP3YOpaNO-cZWaBXM+BO;Q-G$aSjJ*$UN>K~J#Yp)Xm98bjbo5$A9ImhkyTG-$w`?efMI%Y9auTfIOA>x1*=glvak8hkHAfZsEG`YH`7_e=y-C;N~gmLJsojS;tsMKIAWKq(B95s0|*kWO@TpVO*Oo*QLl&7q0YBY+kSuWWoY;&j-$Of0xC4m^#CI({J!9EnjFb<D}ktn{+dnxU@G$_gCXF~%-`fPM`LuzD5Bikq2XZqM+OcH^JE>Q=A{<yF1QYSrmyX^nk?j+MMe_FlJ@xc;oEPk%@C4rvXK+XK^qP7*AE_YLo6}CQYYj$tYTYqZ9u2><8VcQ5J<x>eIi>}X`zdPmAAJ*?&tWZsH>j9xc_YM04k8-TEcKbam1_TM?KmZ^b5s4!*iA<h`aUlBv-OI(+BG&`x!yt(e-Oe>Jkp{P+%Ysv!qlQDj$}Dnc?}s~T%F-u>RZ#H)8fCbLMy7~pt3n=F<WNr<e=J$l0Oc}@Fxm;f`Km-4r>-WMljx@<PR~sd4TS6}6zy1g3c4t=71yDLy`C3oRWXyuMu}vBY)Z9E2B#9&G`L`4G(rp8rhZHI+gVV4j#3IqLN9z^xHUB%t0FylGsyY3XH7}QcO{C+NS9u>nnJRIbgEtC4C}petbj)4zmi)a(nxw@>`x5><h`Ip<a|tZ4ZRVCRJSd}BL>9>uy$evT&9jE;?8?d@^P}8KTH%Mv*;Rjvs1K|*J0U~Cu1&^G%@5rlo5jjV1*1@$n3|$FFNCzwffDq$zVvi`(juA3IUtfD|Y4gtKe$Y`%xQGhBib?A0p6)D)4Y&)EneJ%{tI%hBTFaEIMKoR^+|-idPOOR@x?ON(@B{{5F@+r5tgRi+56|tgTWZQv<k`_kIlf_`^*Gjewj6Fku_ILg^5Cl|N_YBOn5!A^=EZ0slEG^Cno0SU^dArRRhJqf<1lOQ(zjCPD+{p$HP>++|SYq8H8DVVybAn~MIPn)#gJVXT_(J%4{r4@ZuSlh7Oj2}^4uRbUNvI)oJ>yM6%D%OeUUaG%4}Y&mJLtn}V<pFBF$N-uS#`}tWswVF)ameoy%@&lKzhQp6wc%GwwqU*Rmi|YKp58xscO~>Iu<X!gfkp;iElIY(s`0<Y-KLnE8dsj<#7nIB}N)Hn}?s`_SIymgQDP~%9v$7OHHsUBAyP9tIwcN4`1Nc8fqoVv&8bE|7g|hmNl-r%PzE30=k$t{Jb$+M_1D~LXb$T<=Z20X!)AIIL8c7QOmiCeYVK{$1#Oo&2SmOcxGPO1FfFN;*m>EIjA0pIc<hR>HJ+0^D^_akA)%t9BSD=*a=_+IHNm#kkhh`}PCrxWodl8;yixFv0kKv=-PBr*6Z=O+Z{=p4VRi8ZwDRJTfav?`dtG5RxYcG2(WMI<aU(D?~uQqGRnm_r<A?4$Z<rX|ap$AKT`=zG)$k#pTLU*ixG)T|-0$JgY1Nn|xM=PCW53IRqCqxhiC!k16ynMl0S&rVZiiMf`RM^iTTa`OY!fwDV7a=O1!~j^xGv`nakJ9b2@_*_3Q3BKIv6RCPlb0jP(yKgydBt67<e1iyhK|+PWeIf~+Idh9h{Z*$4?ErvkcHe8mzH(`KmcaEF}Rqf7l@nWq$+H{x6??es6n0|KX1DX!9qhT7yn+fQ@`>6s_l!P$_@2&)^~KrRnl__dYC!rydKq|F;k3-qy<Y=YU&43%W?eo&x)eK__xE!?wF6+gsXb_0qwBiyYqpl_G((*`9ON>eYC*4p10qh=X<p>pjW!`lXFr-N6I=-F_fBLG?xO%H@2&NRv*iU?ugY^_c~aEKlRB7X?p?Thrpeoj6oYjHop$~Q$P;##fT!kGiNwte`GzT7KHw)4a>KfkRm})YN8Xe8M=$#a`7oUIC{{l{K{~&h$L-%JgfY&USkpTrJ{&FeAD=-mO9eGK(>&T-oG!scVyr$oAv4hC!+pU4cWVH`D-QD6#`1UNMJ>amKXa_B7^bLh`0jeNcsI@rRPnl(>q)xC(@yUF?yi=VI=Jav+|a-VH=AskQj}RO|U0(JdV}r&sTBZ(x7Bef*?;vq0k!C1p<r?Gljq+dx*-d@6^hr<jw-`Wcm@MD2MWGbg|=AqR?1eD{(E4!iT%-VSZ6hadgwAZ|F5Ug<I@%r8`uqij2R9eFJi+LN4k(S2zcAA^0^NHKA`6QPzS2vzj$E1Mn0n(<+hr?SD$W>pllBST*xUiUmZCt=mj-djS7K8?$nnT*RKT%ODf=r@jL$rU79W9Ce(5-4l8_Q5ujn`#AsQVhb>cqDw`|7%1Ni{ykAK>AHO50JfyTfeVd9Z1rsRvg~>ldHGAhT$&W$Axt&b;BkLCU=zpX1(K85tldfEcql}$CosI8+lF6|_#ge{Ek)KmlRH0b1+~byMf>vK(t`*xtPQmOr?Gm3p7!X=YwODYNr*8gF4G``mXdB<466)=WnOq%?@?DQ+g&L3>|Bf5@0h6n&4Hp3>BCpDn3@x#mI_AR5V;LTb=lZ56|Z9Bm|<Zia|LOf3^KzgGRQ@8NSS+J7}M|eb{Kcq^Fgx|{0r2|5tIeq{e*OtBwWaz_&D*STjEK=u}r$o+Rgf7Mo$$xjwW&Lz>7T~`-;NQ`G)xWb@p4Vc^xDhy7jgdlAC)lP%}w2*fk3OQ9$u$zwboe>9b{&Rzr~NTFR44Lh>o)P1woEP48Hb6b`_J@gsoG)QJ-FDQM4u4B^JBr*tc5fe2WZY<WC=Ly;7tOM=HTzp<w&F?hvKa+WxX=zOXZ^Z1)Gte$|l+Sy5BhQjV*QRJ~AYPnfEa0(YwH|E!{i$=3&6nCH!2H*04D;9iW_{zxj3W-nvPKzahe)fWgIF>aEy8x*v^c;KQ`ALG04w6+U#^x@@(ZXd{@htWh4)Leqovcuizz4WH>fyvTW?wLy?6koki?foZU)w44{T9$lu}-jwgBV(@fdCs<at`;kZ+*a@M1_CA<`x`pDsagke_8ck<xh$&#hKWxwgUZmBMIugY0|#KgpgQK$QzRKXOF$!jRn++zq?Bu%{$!OICRL>*1XwZypGRJXDa?j2=UQ;R1&>A8ek{E5guRF{t)9rr=Y3-P>Cn>RweYR9OE7TMI<2uSN_V-3=!flf-<{BGv6bt%goiOJ{NlK0fJ`@pipr`3yob~Rz5Z~Qh42!Ors{Ax&s9@5V0AQv?}R+C)2W)N&UF+X#o=fxIP=RN}3gqfkYL}tj0|QO{D3Aku3hGvKmS{x-uOX*&WYu#5zEQI+7h~I!z_pRmoR^v8z%HZPrz(Rj4Ihl?qjMbX5`ot9Y|m#l8(mu}V}dj1Q}ZH?gWqfKj!${=@-}1=U{TDze%yXXp{ku+R6CWu-P?r#ZDMN<LpG+7M3Hv$+|vcw~Rah@JLQ9v8fqhD*79F<QS@nf|ww6w7NV!_i?BKni_3foN1#L@t+fF2&{cuRx;|$@7@z%XF4J{3d1h<W6cFTBJ+&7LnKsSSrjwU05~Im`A!wS|rJpiJE3E(VB_5Yz&1BD=$~&LeXJxMx)(4u%QYHpb3nmRgdt{xD4TpZtrkxudJEalEQmR<{BAaoZYI$ZolW%rtAdy!8&~K350^m9S!9M@;YlyIUvia=%C<Ftl<t3O4G?B`#L(RMBzm!(a-h94!4^c%MtnS=GJrC%W0XL5WKO3o3w@}b#KZOhE@kZDO|541LB0Mo_K5CKh%Wd?`;$hz?7)rq1go$C0}xVH!84e{Rze&UK{+N-QTO#XuCMR^6ulL-QPW6L%|4Dn<?M~s82DL(ALE|o?gi^Gy!MB9_pq_SXDc7*pk>F>Xo4j>N4ic=$w|pWmMzqNS@7sa^<}-?ApcF*HM94fFsG)7kx15K_LL|Ie1?}5S5bCz`HIXT#L92gP!7pE)di0X(Co~u}-zD8we&&n<JC*(a{oz-SZKeH9~@DeGdY-wfJu$arbByh?WocTr7YWprcCCn@~XcLhP}FeHcqnU>nSy3#bQ5`3Q1_-W%!fw$862f>K<Tc3%iQeJW|n)mn|i1~AzP%r1`Tu+-1{w<aH(rZ0BK<V#L*CXAmo6rkWDl{Dy^56$mOstS=5MKX_n>$=CC%wsC8->c8eS}L29{vhtV#5=YO?K>t$E%4|RCXNRzQ}RH>P)<X}BPluk4SFZS4LP&K_BGOQI#Zm|ZkLP}B(ItwJU;!tH@XrhPhOdA3I94nFH+`7{`7C0nePNe!D=U%TDL=4_DK`^+kPs5iYjb$tBw%7WY;5HMe#YaZWO5&LrcP0OJ<-_?K_WVfk%X&d;Eu##C`7cJl2}{=)>6KE`&dT;f2duTqVnViPyKpm`m3^7aO?~hV(MC?z<+D#jAuZ_-6GSG=2EwSv022%Xa!woqJ>&(VYt51#${mE}z(k4V<*7;=^0;oE%pem}L={1wLYBG$1Dwk30h8=5PvBfnCc;iRC^*DWms}g$4FNDSU9=@Yy6$&^4Z+Y*-gTIiLuJ6P`j@>HfCl?ZZ&0_5_GDQ%cEf;)Gk+0T~BvI{p58r%blDD3k`U_+t71dhs03Yq<4+z_}FoM|o+(a{n;kJ=lRT+gjHYYqI>SD0q+E7lKlo6&m<SAn!Z+;n`G_BuIaB>BaCN$-EO^zRk)63fF5h@k$UN)q5GW6x#?*#0b5R<)*XD`jE(Iuk%1ATSpR@5u~4hl^(|c_B;sEpJ>0;NCV~X@}kuT&~u1A?imt9mDL4ze=Kr8<s)n<9$g@P<{wK2u>FX_5_6QEPO8`~q;d8<ruqqe&27wEy@Vu4*mL3smyN|fcIrq?xe<BZyFcP>YQ~to{y(Nq1U}-}h(e-kP^Qzq*S?%!7Cbd`{s7Qp43tEcL>Q|Jf}%&1ASzd|^CD?*Mm<9!ErCokZ@BYT+RH%2MpHPN8kEyygg}FZ)m_mHQ_`TUYv3zNB}k8Z_->ZnbgI8ZtRi&L=A=v#bTRVTM@t0Bxu&rCk$E;gaW-8uaKro_#GJYq^QGgjTP7_9>QR7#4*fk43ZmBsLWXf8tNmD&1gHXk6IME3C<tK$vK_!wmQ5<<2Z=&T*a7~RY*NPu!76G`cX>E_tqOJ2Dkbw+oa9z4)W$OuW5guUXaERoC_|Ur#QnSFSA-UFWMr|^F^XPj*f!ma2^^1;%BY%GbYko_5uSP_T;G6$Rn5a7+@2-W1*jGD`e*?Z#r*%0$*RMn?I<|l1A(a|yI{G-1F|A~y6Bt^-fK>%;6hSp&KS&kj-M_2O#B&Sn2CZ6gqiZVRs@mmDHnM&vEo(KIN@Nmp^8s}xD4qaHc&+QY%;iqtrOty^%=jM-ui)SRK|#WL9%{*1>~nuI}LOS;7xbtWX8%Q$YBoGFTKUNl<?kR>{$tgUX>-2*ah$+?-{vfFzWw?Eav=1S^Qw{UFwWdwPNO24;%zB?_4Wc2R%HZshWte&Al*WNxp?LgyzsClSbi6^pGw*LMi3I`wvHiT5yqXGWG|x6s*tcfp|h2`ar9`?GZ^Z4r}F`R6`acb8=9IQPw%6v@S-an-ZlFmFlnOK;0xT57(RZFgPRzal5R>gfKuQ2G?(0C|z<uEo($p0>T|&0K#oY^F2tWbJAg(Fb72>HQS4`X!Zh?s0tT#D0b{Z1z9^y;A=aaA$=K+B2V?>h&jLnQD8gCULM}yN*r|7H;F9JRabr63Knl=Q^?{^$=4B)o#ibBc!HWJi*li!ssVU~WRs;rrCtTRoU}D(r)2f+DQX2{np^ao2##)i<Vld*W*~gnG0tmqBveQaWeQ^d<S>5~r{Ng^*uQEb)!)SR9X<~KS-sz*xUYW~3YGN)Mu2`67pq@;U@`6r;$~JNioyoWustk(YU8M=e6G#`vxS&V*lGl~Qi@2~G2VZ2ZZzIe*pM#A#gI*0V;H!E;*_GsO#)0^>4HU8Iw!eKbcv=jC>ezW0I)$K7=7+cJ8aNOeF%w@<#Z+k8z~RPM<5;b<Z>GHI&imy&q1l$2mSvIh(h5{vm;;Gb1J7bc}jVcWEJ3LA)o<~xZ23(!v8j-Q$K47sl`4Spe+f)N)mt&d_4Ba0igrxBElWL6CNiEM<)_Z4Gt+UpcT8>HoV0fe$9|WKR=+2<v(J9Wt#DQN>P~@i{OB6!)y5z8whjX{(J)BO)`XPI#<X=(5K}Hv`CeMf?tUi7+mbk*CBar#7V1SaH=g0{aMwh^ULDsFsH0u=tPLcgqTjqqvX(fM>3hl<er0i2SRKow&b(?m78Sn_cFehfUQ@e5#V9vwo|oXQT@5XrW(Titvk}xOg>#lIB{7ZIb<<``_)(A>OhMORaPPh(VrR<euAN(FeD;E4hRZnmcgL88!W_dbUL^2E@Y+892#p?9a2H|Bf&vIzdw4)z5Mu^BoB&CQYmBWrZ@A!?4<DKNhDHl-2rRx&ozXeg9}ua5tDMXb|!B}k3$2Tr^{xjw`K<n{`(bpzK&BMh-!Qvf?xRo8xY~EJPiWmejHf8xEY9aP$X=13t9nd3IrFgUe@H;`F3D0gg+(V<kw|@3IP#v7tK)RhSD2ndVUk#60_6%fD|U`*K32%``ISHX)GoKZVKXsi@Y-q3Fwb$$Q8KV_ULrTa*q0Xv3Qg2by!@$5%mneui6)4kPe#j6@$+|JU^*ADzL5zNfOLXxvmu+91z$`apeX~6f&&hW`f`BpgUF<B<DCZSHP+3fx>{U2~)99x>=?yeyKFb=OTpZjXFwQ!)>*JLkO}i53GU@M7}vLm^sfrFg$9*c)IoQU6&O%a1#0UlJm3-NW18Zc5@n{(-fellfTshqAG%cPOaTv)!Jv`>+Z1xQdmF)aj1q+EXx4OxjepOMS(g!-#qs4USPz3FC0*MfIo-xqgb0_1{sMGU>{A@+l!a=8XO(937eD8<1{tQHOS#GJKSZYeq)Cd>4F>DF4wN=ik-+BjQ6ks|5-YRw4MN8(P9k|gS2GCW;Ad(MWk@3G-<H!0Q+4_B<?7xD(x&c{Apdu3S9sVC@f@zm+llyzHwV-KU}N~E+Ku$+x&x}FB+P{=%M=TdpNy2s8_8{yA?Y}^5YE>!hKBc-AlUO%kr7VyZu|H=<VyI!5jTpoLcZHb~B1o35cU1uu#J=RY<GseO;+7DYJfkP7Q2a<7~q~gT@etbA`N(_R{LG;|=s|;^XJt)FL0Er}Dzcf~EC67^lP-1&B^&ImO3bOK>OrW>7S&xT#l>fw1Sa@HL~mri<uA`X`A=AV`z%(E3=%1~}9V8e9G}1-bHA_u2{DkN*!HlJ!Hk2dbF73-TvUoG>=g21&tsGe;aEC|vo{m#Bh<@tTuIe}f(=+@G!sdI${|{?Hp=mvmqZ2(v>yv#YTCx&)rUbSnzPUtTN=^B=qc;n0-}1I7q1E>4X^&i#(Tx-!SBj6mI7J$-1P*RX3{pWHt=zxZALLb2@KB%KMeH76cI9g7b+NEmgMkAB+HLU2<_^z8T3q%3nX>wk&1Y68G5m;{Ri?FucQ$=LHSHg3n2*2fOd<3tgwRU^gb$c5J1Sx&&mN#6MZ^*Rx4*s>2Yc>SG2W}QXP`lXD6>aNaAfKbP56UzB|CGR7n3RvJ{cEz|r4)DCqH9jhj5CHUja8XTDA!H;)3T~{0s~S8sY2zKOeTw1;6lUCXTWIJg$OMhob1I-v1kU^BCLOi|SA`fi#w5cKTGbMalDf(Q>T#S%b|{)=OG(6Q2E(cO?1+S}Qw|tZ);9|tUodcTh0!zvg<qTpz7b1vQl-PmuXY`S$$TB{p~f2<loUI5?&^tmb{{f#u;9S=ts~vu=*!>f4<g}yu);@)V;!4i*)PGC`g=Xwncn1{y40SHzm9xmLdS`y*PiKaZX3ta9~C5Q@L<G)^nJV>1UDsL+Z^>nJ9u@{8MhhmPNXyLkbtY^DxBN4!!4kxLKXoM%p>mlSgOiwr2X=>F8TfEjLG{;FS1`dk=$QRm`S#o)cc*22+Zw%O<Ykj(rfpYvL@@?0aTIXWz<$#0``Nji>@3^e$bq@>8WfUN^4@N%tV|QL6e4bGSD`5AAAvzn6L1^f^84qXnuTf)=BD3ZvpsFRd30+_3V9ERQo1LlFh#PbMidX1Tj5eGgu(GAwvX<Cq6|J`pwbR_Oj|#c2{RwBv*5Pnzo|fB$U|S7B&c;Q^|`owkUhAp_vBpr(X{D6?Y2C;ngO9d<zD1IP9E`4!IWWE_dh;R@k~%y6FM|r&EKfu5r(9BY%EJzblgtLdtZyRiM)?=QqMc=a`cUw9(vj$b5|-5^y%Z<_&u>P7u`5%^8jDIa`>N30~($>On8u()eH}h^~4-UQj4EeQem!gR)<SN^i8AxAPcWzrZ&gY}xTgMH8gUGO24q6So^%iLs!<1+xP;CG|O66l;gnm9S{g>^l$d#<_fRyzL6*>A#vn;3Ir&vg2v<Nj&gJLjV^E+B*JX{$721gTZuvZO2~2H(a0kmdjXW=eW;knCjs|Q=?R$+I%uOr)2x^@z6p8b|}aPh7N8uD&((AD1{aa{3Y^~vESzx;Dx`b^Nb{zNDq`Tp_~~x_4oJ93f6iv&Im}f?662g#!{A#c7y(P+*MP^Gq`Ruj<pIYnW;7*SrCy7y$CfX&_2YYrBUBpW3r_!bR2}vdej8Qv3D5kg~v;^I_h19rLN=$0>;Q(;bd17NgusSt5*_3<3b8*me;<V4c^jURL%M;zf}1;#Qhvck!p0QfL~dv(g41DHCQ)OH7)Sh`Pf{CU4`cJ+=<WS>T=Bb>qqeJ+GO@`+4rR%U#oqN<yXYjWN#aXRifD&AJf~kI~ZtHwwLE^v_z@caI#b#;L|Wj{XoC8T=6$dHcBAhO>~1>Q3_PBvAnFvtUVDb_ylPfQN9zL1AX_lV%z=jE(_7xNnP`I(R^k&0be!uh@INvN<~^wm?(oZT)1c2=FDQemn1PDi3Qc^8HZ&LUXBDjhPI37jnBlS{D{q*KGKCa%M6Ap3jdOA`*jWjus@F&t>3H^S2Pc63sNeCBtW|u)%1Ay@JiKO^i!(Nq+7@3W${FZ<->;k1XOXiL$|{z!=F?l;AQ&edrIiu{yK(ug-rtL!HDGO-H4deOyae`cIf#My8d$fbg#vwoTl@tZO->$J{MdtV1VtAV+B~8L&4hMOhkPM#)Oh$vZ`hJ0erpX>9qJ9=rj*q^D={=(|HuKC)(^x&}j{skQ^;FfXibVVd<f#y0033OacRGbYmn21$R+Yy9t>oxj~!2Q~bJNETOE^&-1!^8OJUvhoR}yk*ksnqtj5#@ST`sh(S74&?xY<3{{ISHugE<ry8SiYvfUHclTdLJ$S$ab<7o->@Fgian=8-k=XT;2~F7J*N5g`k&93jqryu+2Z5KVZ`0J`M(LXnW$D?4`AgN!Ov?>XIytZ&q9BSnFt@{^<dpwf;k+$qff+|{E(lU@vn(J90fw1i4dN-KvTWuMQK2i}R4-owri2ItD<$KLJ{<`%%mD?5jLZ?`pQ`j%HG=Qu96$Tm`X>>O$2ZlN#o7Y+HOhO;jxS~aS~1upWnD8D3UN)PL!z32kHu#ROjS1Q`~vFZ)=HHXa$)By=;}N;hCu^?Y|{MD1HC^*f$r*d*sziO={6^DSApRuGD9O7@3*$?KX-Teowo1%w-HCg-(khw>~+uo%_i$=&Y|H>VsUwnv`51})#b`K#H<u}b;%X{r4q@?n+9<nXr7py18RdZ&sf^Ebi!llxc+t~jsA%o=*YGVC7fC5(x8VBEBZKsk4Mg@adR?p%WgSTsbAtQf{*A2%aT?Tt}QhAJ3bAxpWVUGc#TyR%eNCoHfs@?AAxX_n=ZnkQs?liL2&+@O?2}Ik$15xT3tWoE&2=+Vly6#7_D%sp%^5CD2P4lbjTn=H2ow;&aL4jAD!(yOnePA=>Q>~F#}YAD#Cj$#0N8F)wwndxeR1R+X!X{DW!(1#da*0d$9}a0M*g7<Xnq4w8zk%Aj_c5d01d+P{XFGP>Y{>VOJ~4It)(lWH*766cKAem?rLRkvh<_wMQ+bJViCZ9YJarCZl4M#g0q9lf$hso|QzL>^y`45RuoCuv2xQpHQ>1^CiJ^-GdBbR<+9|JB42HPQ-7pHXQ4%=7c8uvdrH~V-UmL^Azv(V*ihWSygZpEIaU~ZLs(Rq5QG{ZGtmAGz|E(RoRpscZ$R;B#kPaY<8xyquq$0V*3wg<{&U3iaee@ml*uBR`T=G_w2fY({md1IXxp>c(C_bP2a12VK~XOCB)#ww^`d6_a3vHIl>LVF?{R{J6bk#QW@jL8I(CHmT&7)-5qMNrkz`$rWw4GV9SxVXSLcY0f_~n4#`ZK6}PUhEMfJ@%FquO@aGjAy|p>-fxBYo<fZOC9AN3!A!tv^oo3X2yl}pwY<ent^0o^f)qOb#k@9X<3b2`aBBdb?tLC@o*eirT$Wim+=0}Q&#&E@hB?<VjjRSt=l2P7c4X~a))a|nPh-j{ZLr6>Ed&A${_><CpvauSM*<)Ovh?z7orYwM{>YmvWuy_{CfRUp69&!uWo3Q#i!4m2^^f_9E7u5N%liT%XY|FwK=3*JTIfX=It}dzYGSZYn1M<TKAu^`-KxG7`6}6AQ>j7E-V_B(wsdvUIU_in6Dt4A*drJ0UyBScu1|PLU;SA&@qr#}QPl0J7z~fj<2F0F{&+3Oc<^V4#ljO?-Uy%eUWu#a(F-rGHzA}sxYrEex#}}zCF3}HZJ&+ji+L5g;p{kV4^+X{cXz}9{BPOgNI3tb)$ubSaU*y@Z!Cuh+{k$w|QfE|b3w1iZ%U`iWGbt$B@%xX>{XJn+4dP#eVHUKPGNhtNkgeTQ^tfsvRT%Pa@FRaQCu+`i5?l5$Q|&An2y2Rd2Y^o{*(NQSecA(x7gIl9N>Ua!YnfOc{}*Sjv<(*OWh-`1KdC${R$32!D|emq>JeB)6EsRUav5Ov{yliIGyGU$7eTzJ=HY+#ux^Y?fyy2PgZP0>12~dPnE+08X=P>9*kx|EF~uB!xu~iN7hGB2Qb_(%dCYJ5-x=5rdBdRfYc~%X3@ga+kUv1BkR?%6Q^+k(l!A}6_YbDZ(c<<580S$LS8Mu~zdiPD^LPm*`#YZ5%wLZf4~cC!Pr36kpa=)F$Z*O|(9@$kI}{5$ierBUE(bPQtxk8OOmsrid7civMd7es46op@geeYvE4VEp$Wz|rOTK%jZ9q8W11U1(SI!0!rsOA>cQ_z2J8sqfWB)y1-{)-V+SuoxsOQ11bWS?iIE+}~QptXfT(COTy->*7qK<q0h{qT$7Sdc%gCd7*SYuWRA4Kc$Ah(Uh(zW?ComdCUI+Q(OCJ!(XiY{UT>)(cExJ_Fme?-|9dL2CSkikoxeu4mGiJa4j-;nB$H;ib06F9JLN^QYNxGqM=T8UV1$gSAJyz?~1r0Cn)JQHltz%*KGLi+-9Hk>CiXnXVDN8ASxRZ|mTR5d79vU&|tgDx<M6($CmhhOsPGbD9&wmV#~Vx7E9--1kobGf{QytboUC$uAVldcnmMg#_<_O}_j?zgemv+U}vfJCrwNMvdt*-hC0esut+w9ub1GHj4q=d`0FvV4fIhsX(sW49kS5lm@6<T8jQP$8Uln=-!@<6|Wu3V+RF3-SbKn~R(jU%e0(vX-BoH0#pi=q-ld3?>zGMY#XT^dV-Xz`jaTg%(nxXUl=|3FH(XS=dRuAak?|KvY)-z}kA_;0HUicTQ(JCQLY$1pS;I(;Kj(UR?oI=dgTLxqJRK52dn?{co;zTVSBpx?S%EH$~urv@bQbHihM0<+Sa6b3?7gH9pv<hlzl@iB(}q%5O<-SQ+dh^!0F6q5+V*`qN`5K5+UWQix{M!i`wX`SU4m=0Qgb$sBa}esg;!r`(+DmMR)TB*z8TK6@PmMsGPWOkQX-w)l@C+4xgQIk`D1UiPbv73a!`?M=z3pL#F#NX~l|WhpO1YWpaOMArU@8g?OHH&KkLULfB@IBU+R6ay822w+swgLx?IpnezkUHISBu5iT-Ki`as0IO=GOjCpvC>S`|1klWR9F?I>gawJD-9Tb49Lp+Azy<_sxIbgEc~AW<t9sxM%%iO`JttMNxda8opju9<fuL6rVhh?^?;&yjV1=$Ph1|=z46=q;%Fl=X4E13=I;o{p_F_T!?puA0GQ#RE5l~rfPnNoidzNvKQiAf?9EnhpbVnjY=rtla=r0>dKcVSjfk5^(I`hJvXM8q)7BM$S^g1P_4$h;I=}FS-lH{PIu5Yt&dgCL;w>$;%HX_f{o1Hexj~@uX4ps(P88yU=f-+p$gW$G6v3uQPttIE@0c;+Upfe_bE{Nb;0GPuv0ge~hpbg+~9%%+R{Q#Jieoz7Scs}YkaJPG}^aMP*64}2*JMhmo$DAfCEm6CQ<pAnqJ3v?$^csM?fpJ-&-sS9`W4I|(4bw|~UVs9|f^->vR&85;iq~Z-e*~3e_OM_t{X6ezZ2d+75BhGUkt!vQCzJw*dFr33w3_z`tS30mLU<mL%QT`qC`sW>&uf2_QwuXNzjgz2PeiWty0Rt&Q69NR#iEkVGuP6HXy~3j*B~00zd(cx(m+`;Up|qUfTao;bDrEup`{7z#Wg!hsa`|h82mfq1!?ZD4C99?XCJi3H!SA0Isd?u_0n~g$zn(21RbCE|9ZUT8k*id%u$<f#jPG2XAGp>EB!$#hxG#06(@C|&B^tlsg^xhA&3E8Ul<npnGq05KSC&7Zt4=ywnh$CW~C7Cd|xmNzhAG^B}{8hv4XQ<*{Rnv0p4-KH++s{W@$~9rL;~&m=!oGE!$>KZIx16gakw~rd((ODwKcL{wSg*4t!3IfcXLFfmu5~uG2}qf9(qZDqy!5Oqu?eZlNNzyt?_vY99(^UrN=v7y2Pgz%_g4c4uu?2?gX_0lL^+B|i{rY&rly5dh!{z0AhPx?tf%mC4jYH39@sV7LMtgUA?)jW#B}4C41vQ}UdHOev+5QWES6qu$X50064s1|9-C0!IS>&8|MNN*JAMG0&Ra|Evv>KO22BKT1A8G@0p4T-WBoWzuThzN*apx6kfAQ-5<;WHb^n>26YGeK=J|f`rbeF)j1lzVEu-ySL^|sgaN}p3TQo<!W#<-JY3D9T_UJ_AJ?-H#^f=#2pEVc{>sn73L-Rl%;1k<|($%XS~i0j*ZZEb=)GTF4bz~&F}2q`0MStI<>xj=z8mh7N@$v<nmj*x!2$Q%^P!{HvS9gU!_myqPjK}79C7lR`bK-*4iuE?&jlcsUjgyyr?8R5@+MVWOOo?iy~rUUDid%Q>mn6CWCoQv(_}7do`aK|K2jNgFps&tF$EsFt9jQ1XDIKQ4=QYBZVR5uoY3iHyIOEv6*^5wtuQS;%9E_XaC9HxwU1c|Fh$D=IzM{v4t9wk-T%cETq;*r_!e)b9E@%Uhb=({=IkKA2)x+&Th@)cHdfO9{;zktj@4=cGFeO?(?ZtnNPQp9^=WWvn@24P9_3H2B%wUH}1^-X54jOY;8YV+ao_~H{$oBMKh1re^VPL>%Lwrbbfcnn!Zm#q{4y{g5{C=`U~l%{X|T3uIi$?d^VS>Lyd$eZp4XKH8~sS=S{l!+1ULZ&%5m>UTf;_s^3<<r{&I_x)0SS)#>$eJW(7BE81Y&Q?kR9#%$~vlooEEf&EPwVy+Z>#-9v^=5ui&?WR$xJ{wE}C4r(NQC%PFB9_FpsWczXE}mCdn9KT5Y&f0kQ&qgSU(D|l_6;8kj1|G!OjHpa=DkfDsH^6eol?rkd@`JlM1;;I*Lh-w&Dg+G#KphjxAw-R;U|<RtO*NFLq=J1?3FM&7v>T&h3+>gcFArVQtVnHg_Hsy4HT<TN{N){Qb?gp6DdkDr9znMF`JA{_mCrGB(M|lAGfi7$p-VL!XsVsEZ2wEnco^SYdhx@jtU|m6O#}ECoF}+1OJQbe#6rT0JTSJ7m%zWJF;Ut3c%xNE)W_jczs(_&i`ZHRGHh+5h_6Ykg=r>27`$?+}38r?_S2`-~N%4n^dYYstN0=ut>#ZF71NNk2}3L`w<_6DIQpRo&BxhwiNd5^|D))6Lq7)rjmI7s%3Vv^m^WH`yFSflAxu_`bsm+;>qIM_Sg3~Z(V(l`5k2=MB+q98BT?fQB5?<W;SfR?(4+u%aOweHdlq=s%bE@HB*)Stz!F6^w(zLgTe-;DK?twvff+!^|SYz4FHw2{!myE)&(!97fju3d`;|J_9}B-z2`P(WxL(_+Z(1w@>pD*iHgHs7u#*)M7`#Xnty15z=o951Q|@1&657Zu`VvF;{LYTw7a)cb+biG5I>#^E8^;WD5{IkTwb%CeC*wPd_SE(fBrUrfkaVVo2tsxzxZkM*7RmgGgtcz_^2>)PYWV85)yDTns>xb-d|K_`n}BBuZ!Or%CbunosY*NgQCJDR_$=w_D}t`y?dP-4j2Sb9Ss|#AQ&hxWFZ<8Dj^|;l#r{$0;_a<lvqrj4u_ADP-SCeqk@t~wNq|uzT5AO+5N4$s>V_~_g1%(4k3`9rJ&~Bvct`N^<2%ijTq8RZ&6v7N`=JY)AwGRIwx$+@j2zXQvrt7rqfJM<aqqVR>pjU-;|gnmANo@Z!ihTl6bR~t?!-JcKwp23+q(m0%$MYi|x1lyC-gz9#|kC?>|J{@11ZHcU41Sp?Ut_*G+G>tTn$^(r7G}n8y57%sQ2AFYDGzl{g;1mxj6J{{Ll`xvi%uO-xiF74wwR`HgXP%Jo!CK`d-+t30LnH%&vu15O7=DkLN%AtWRd$wcy+eA$eU2H${H*5_`lS^2X4nO^wdcu)|1Je&w1>+_ik*pQA3hz+PVp@wU;#`9@hhsGZ6vYu+|D>5`>_lp#}cBB|Pex#6M6jQ)KLpwSsJdEsjAJEakt?|>_hSRBNjLg_gIv(=?BS{?1JjLW!m&N&K?=7c>kdxq8TqY8=5vy#eYPp?^ogpJGSrZkN#47V|kcEmZ<XjEa=F^F=D7e#kbxl4n?P67WmW#jE+H{#8m^|gnH>cWgHspKOum+cX+dUgfg%QmrNmN`G6RDR?IrJg&@s(R0fwSpwHlNJe-t0Xe&*xe(e?>NO^YUHdbSiG=*V>t6FDq48R5VyXpy;%RfN?*Tt@$}HdYb&wM%au@=knpdw04Z!kGUy7n+fn%tJ#+*IuR8HM*kk(n;_7@GAp$BUaA7BpS}5>>c8vl_sw_uz0KKjGgYy3^H=pT9n)Ep^L4+U6{p1A*4l}wiKoBU+uE=Hrz5BDa_eo>Yx$h*UbFT7d$-Y16Te>{@y<7K6W5!ke9mr~KY8AJVz#^QyG=el&F<w*Z;7A#-guvnIV7b(C<hHl9PYh=hXZ4`kff`H1cFZ)NyWp$Qp6CV0tfVZE1nh93L{f>t_$dsJ^%VsRZLi`S7iagv*AjDrn3~4xi%7?zuaW1iI3304k^z~;G~iOJ88ghwU8uEJyOMm`OLtO@JJtzg`vsN@bO5wpUh^WGt!mOAWEBxqH{@=G+j|E2?EkV@iJ$|4Uvollu;uJL7`aC)pt(hb;P!PyiL!u;oUBBCw^<n4VBv&67d^qr>2EfQ8WF&DMPy-GGk^oHuIv~ZL?4*6ss^1#Ax)u9!4IP2Z+(ggrj02K*d5)4MNjL1&EId4Jt5-3b7Ex$4JG3XlZqzs1XxUaIi2cG@*<rN;Ek*l+g#JD6Enr2MUy^VsUs-kB5C=%R_EhOdfcG5a58zq#Ar=a#*ND2v$K0<-t0bl%jcZ!IBRr763k!0ttCk81o1ji9C!%AVeY$qR|CrVmYaRE=-_@lhFjSh(L@W99du@3+#XqglL0RL=GSTCQKIyl|TgrWkiiUm;fS5<N<mZL5LniqtV0>GGGL8*C>F<!Z=DqLL3!Uf)EYD08T3B;JO@25ZJJ=0CO0zxI!Vsh8rNEloSdgnBW47i2~GBp&W3oiz8i{sh4sP5|vn>7%D0>F3yC`34{_62#)|x0`N>I;3R;G2IrcfacL$5k8`M$vCgNhGXVes)3N|0Bn?SpLWv|uA+_=WL?n!oNRTB4*^nX`$BZ%xhztk}07eJ^00M1d3|f0u<0Z%_ZI+2u^EU)QodYas;QFSC0n&}m*h(M3&=Qh~nzpiULY46<4TqBg6s*4ZfpXyD3C{{lOta{*5+gme`sa-iyw%K7hiBd^LD0~ZZON>CngC#H)zS0x2RQIaraG;o(O~_tp1)SXlf>n&ehq+S#6Cr}X&Q!XFP?gWm$_AUA-iieAplDISc4S;kTEsb-pozxgY_tUipn`2@Xal>2vMAAm-P1da19n5&4)bK{@5LezOMxagDPER^is_jV;21V;+Q%A&fT*Kf}@7Fk49LM8AHGIkOi+jVfzK43V9Arqgj*DQG%QVt|DTm@SZ1W7%~Ft%Ew4dZw0ENHG~Z3E?H=oyMn490slMQJir5_d^~+x>1M+U+{>I&6W>CSKnHMMX6D>djULNpncovLS@YFemhOlkwCpn=Xrv8I2w1bqj6PdByq{&zZkLLq%d%STdov{>4<x)Tj9_r_xHHV3TW)z_Ejnz-qC8UNE3qIZ?;+OMk*sHb=c&yB;JhL|v3Uf}Zz~&pVZMb&-4viZtp7i$<Tw=@)+{>j9C)%BLM^+4046O5stH-}CHUcLFZIW;eV<?ST&_J}YwrM0`X-NK%+`$rv{*ws*6EE))D<}l^R=sy(P4UJE5h*<Ki`+m;rQ5hvh1rKlZ0>)T?*2~U)4VXXxPcf$1QkpP%QGM;M<s4hQb8=$!(Bnm$WmM{z6Vcl_L{~qW>4u-Ob~9=Kr#ZD!&UFLLim<aUz@q#}~O8yY~vvQncu1%KPZ>htiwFa6fdWGzKP>*HmF!i;a4QU`kICR3t$@?(MYDYHVDyr+#-Jbq)P1fXS<du~e?xq+X#ZzHl4q4;oc8HJa967<idU2`55>6P!$PSTtZ6a+;wGH<rz@fHucCq-9OCRiB+I;vkzl>QC1@DZ43%F}?6ozEM8Z9(YR(l{4F)2SHzii<^>q%;1N7qLA;JZqkC6Dx~Xn<A-A+tI*$sOGzjT>}**~A;oMqEa(%|apE$^bI@9RI>ma-)Giln$i(?H*moXV!(XA7fdmlCr2RGlkGH#rScDs(qX0Oj?6Po>)#Rw=LA+BM&9m*kvB|YdMzq}0RT)}8!^{U>9465)#i+k`x*0a<2W)$;1sP94rbFa$@PO~q_AajUQIfYKHL(Dq7}6h&MdFeLI#<a$fwaTS4_&j2?Cf#xG0#1fUxEO(kp=jqZjoP?T~+DZi)aUVv_6AI4dfd!No@b+PzqKH8lEW@yT`2*gVvFLTvWv>{Tm6ag40u*#E|kag5Q*T!j9M+xLrDX1VDz-{wh}OTdB|V43A1gHkP%q<1NnL4d5swVK4&^Dv%105f^ppwsRV-{~2Uh<#bp{PZsfnyZ0Iq4+iDt?qOKEXCY&l;MLj@8K&0k?d6^AgS!<%4|HF5Ndbt)J<xc>pJ)vgc2iYl5Vc^vXC1wvpYw`@VJG(9;xT-WZWHkJw9Y-Azt0Nx3^VP35ErWaUzRX@xN9^Z(*SE)fYTO+6G^OpI0lO14k;;US^F~!JhwQU+M<WUk}I|0f?}W-c7<X_hMZN2$i*tTL+LyP^BI&4h;vBSwbZenw74Tc<4N!m!~%~YHb%teG7ZdQ0Ch{;<+SKlRAJ;H)duuBc^S4#B~%Q;wu%o<L5UqsW{GS8*UxqET7Ha*dfc=&27DkkuyTUSe$$t@4-G0`T%REkJXW#gFR;kZ_jb_KSfkonT<(U29MeLZ%E>kNfIN<R8K#%(K;l?TYUCpWqLqC_jF*}`I{@g=pFfVBF^?u6tgrwj&7Y60{d|S8_dTMd*dv$hn_Qi3N)K}gKCKQ<nRq7!*#CfkH0aRyx)n`iCaBi1pz@q;{SzNxm#43Qc1Qb^=4o!?zQ>Z>#6@G-2*n6T2p&Tn>HBsC@?t407>gUpnx5d$_siJbd7PP3P0c{3n&g4g=;&DAvPO@|d9rq;wJS<YA;g6PUXcI2=r08G!yE7b@ep9n`kZ=&A>0o#`SCs(P1D;Cb_`R9YN$nEHrKWOuY0|zkrrkH&uiUj|M{U<8!!O)ucg4u0`D2wWccH}jX@=|w*5*a3~YO2=#S~wuj7)Cj{gkQQgnkfm^lSUtMAr&D~-siDcStA*q^Bms!w{9S9gDyf!75~{|Y71ceBwLj)g#vqf10?6)*bS=5=~t=`kb}x5*d?kc_I)7G*BxvGt6eF>P-vDg~J+a0gECa}u<Kkg0Oi>4w=cYIHL-!$>vy$u2o?cVKofqX`a!XbMRsVws~%-Gb9)rn?o=0SaL;)K1W~DS%<CknVE02Oc4vF{)_fdh4g`{9YC;|LacKrMhK?$J?zssY#rjnyJEESn)RegyhHUox#2~Mxn|$g01;s0@FfJYaeirDx;nImP-t1<jaiH!~oI`7LJ~DaVE(S{Gz=zTH88M%Yl*;l*8CYR<XikxPG}rrCE+&&&`RCzHEcx622ZHRfJ4S`kH9!QvvMfvK7>ujNnU{t1g8uzzjr8;wu{SxdtH1@wOeK@h9LNm7&OCNGSJF%OaTE4UDqj>co9$hKmYVTn1b0+2}}W28YCHoA79^N0v-SYK_qNZ=m7Cy=R586t!`Wiuh$_XcSR{$gixqvjVFjvibq)LTr|fb`kxG1?E76r622zCdg<00of9Jv2{GF999{*-G^JyV3i`G_L3@MGPx(ok%Jt9<EuxIvD*q<mlB6<49+(V00tf%fO>r2h|vj7;@Y#Zp_^ibOcJ4NWa*V}p|$7$-!eCptd)z*3-%3hg%w(xUMBPaU=qoyD53%k^NiK?YoVxVQp$X9nUcXgRw8w`i%)NwX((pnOer)Q@R%rV9tZ#m(b?CiLWE`v<|FCZ7GC{`v|1k=3*UD2ar!6aJY0N*!cOdX?`n}n4{)z>T|Xxo_7~rU$>F_y1^+2px16ylGB#%Qm|p7^>@X%g1-Dq{4eTnKmHJdcEq;q{Y+VLW?0o(;uZ_iwWl&YAOBhKtB}KF&Hv}H}V2RTaCyCQEG3h=)E2QxL;{)KSZSjx!NenaEOyl%xdMJF@vRDGkq9_fLDh?zZf>swz2*4TUS7itEu~cf6)YbKC>971Icq`B#LO^mYjx;S0PS;C0Le``6K7gJ#Rd1xF;*tU%_&bI1yoGDc)W&REr@%YZ1zN9bw!)~?X9&l%#<Y?-sh50&hAN^dyVh&JC0ayiBFUammwSGMxzO4F_X<c(3;+Ov?Ji9;5fwuA70hk19N5~K^r<0KDQT#yn6?d2ipvHiOKh+%3sCm@*M=aO#Y%_iV3k4Zj%2nUn`Na*#F32B#-!Ejzg#0$+9ly=%+ERv{g~C~!@7XEBo3Iy2>~NOjvPg<BS1u6B5UWOe#SPNUmxWcpDOv$N8`<q82&`wWl&MysEo`C;FG;sF@k_XoK@J19OqYa%lU?3QiE`hm-C`3(ahvCRs3JylrT(Vab&YZIeOx#azY-&*7=3=GAkRYYS6FB6J$HZK|V~03DU+&t|UAsu2btwoM#kh9}>Wz7Ha-$-jC6gG|DwGIOD-yc1*?$KJG3+B7ncj?uEHm<)eaTi-dm5I#QzH3+O|yFZ6#gTDQGIH4Y&Fj_26<@~%r4dKSW^I>U7~MvHrGkv&;PTKR2;Fayn{E$FZ2^KQKCgsdz8&eo->cLWCjFz#P+35*vFxyoml+#mHXlXUF408OPe;2xZb^n~)F3SqXWtB%W)((Pu)<-b;4U|Q%;?h`B<60-1)APH^vj2y~2uIV6LCWxr@ZfMOoDNR%uAN{%w!g3Ezx#F9X%)kYg2jM-+0d~&V8+bK!I%DFWa_K|}x|vhJB&rG>4L7$4;GVM^$s+XcY!j<#0YAWqV;lKaqj4OR7nCGqpMj}6S+Sqahn?TPt{L&&>sTlm?wNK_s0Mdfc;VA=0xu)rszo}WLk?;5l>F@_B7RF0eFRLH5~y7>B^b<|M!ocatNs9>MO{E(ddJoRFgy>YRvX~XnW}s;vRXbXtZnbHouv5`<4OdNgiJ;PqZh>6PeR8vf|m)b?fZc?2O@d4%)kw;Ot9$T2iYdV*)jD*6|?)To1IFH%8_{Kbyw3;L#MxjY0;OTE)EobZtS3am4t!D&ly{=F>hI9`viFf4fzaJ)ynM{_3Igm21CraQ?su)Uj%_qCw^s~+n@f*33>Jt)uC_5Ttj4F1f=?GDYA?E|JfKh1t(4PeC3J`z<N!-jY?t~<rz8=L`!~+LW2UP>7#XuQfkeA{$`f~Wa3C2=r^w<%}r0n9=RvpN>gLuPY?#hK6`W@Pme>w!4y@Gl{T2L-0+zt9skp?$Sx<M{_{7#0f3?xTilqXp3Pyjb&Hj{%3~JA@-K4fhS=KOAzKtb7}5^wk#VstaX{kVvLN&}1$D@ZcbkG@sjjaZp%$?1^lIQ2!Hq-y<guI}0f91impgcK`Z+-p^vi2aBbm!W(S{)lCl>6T6cmmUe8`B5P4lvvCe%`;xEgKQR>g&}6ei$JAgxM$E&4VT!Pb?neyg_c*%P?im)3Mad}@%8jxkyT*za95P&ehgRzW>&bpT?Hs^s|ty0lkAE_oZ9GnqGkS`w5<b{r=ogw~Z`BmWf)`A#6hk&d6p=VX*58d!0*G!*J>co&q7h^Q42l~=@EB^(<u2s1|@<n3@<uYN}tBca7Z4sbO=J4T>j+!pV7{ttmlxgb`vP78w5rNFL$E0=<XS%4uWBE*b>VG<Vlaha6w#AOZ0JPvPZD3xsyG|X^>0OJ|i`m)q|v|CyF`Wr9tCL(LyBnyd59_tMc1*b3FptcZHGB@syZkgKX37)-YHBqe*{@@^21E_TdeGI5&xGtRX#j0gPB%8~9C!Dm3T`FVLW(`|b??_E<8T0S45{<)%o<WW9anfcYS3o4|6wrW?_zR(l){lO3U`dt@g_=VhEF*}s_&agL7adi9->moAkXdtFhtSV=!G^lAinPSfLw+B-5Hd?n<Kbz<|AJf@3$~)S#oqfFu2MD&_@BoyT7s%V=%>Lsa_Te%KTbN8^q0G(`f`6A`bP!42-*l^Kl!?fd1T-XU;4VFb*RsFK%pezy}L_?s3#5HyxR5?2dd9LBX+_uUluGrFCPjFaPF==8~fKS9rNacLz11(IH0*(Zcw!e@7CIJ9}Krz9{s`}ltfPjrsvU2#=s-@8IanLcah}N{`F4ZMSn5!^A;%5BttIoQ0T-d{b_$s>*}cufhJNu?j4CfdQCE{!kb(!zCBw6XZR1b#-t-|UKTc;(o9kMoqB=Jrb@(<3}8e^q{{{L<?+L6`ve3QTE`29?5KgK#Ma<A)Ul**rsk6k|4Uv21{uBdXP7<jt0UNXf&sR{#!?Fi6eMWiV3^mcSyqU39N`w4B#h^QP_2>X!AfQp6ZQejZx?%8HEj;<VJ*)6DmE5b^ohXd@c=dmZx0%-%LtX;5*fducClctd_Es>S^YuC;Mi$HdBg&2>ntIVTd&QC468xALV@rvZEn^D`(dPgU`P;7x>j^fnrCXzjRAYXUgz;V4<z^E_KDe8iXOvs_x8mjC;o6)4DJywX_sA|WD2$@5s~R3lGmlBoT?52w!@!P^=+0_s2Fy8(zzd<^z3}QZF^!_Y>oV3S`@3d<OChAACBuoj1I+JwdG(6!>Z!@M1wtgTEBT9Eeo;Hax6Aiu`ueGu;56%@W5i^M|>qeqfSc5gKw|1ei0_$g*-WHuEOB_WI}yL7{Z7?41W5b-hepHmOLCx=}ag&G2Tv)xXBsH7L-C(wkA#~gKvG5+C|&Y!q5WcR0#KP*ErPq%n1Ux3u?mvF)4~F20(e8-VpxaY^ylh7A?GePqL$Q3DCXh!ZJGV9Y`w7JKPgS{9&i9Rf=J?4)C_)8Q^-{M@m4y&dx$FP@@oBKi((f<xiW>R5@0g(vkH93Uv)Zp>e&@bW|R)@D3-mkS{d95=ui@dgr=Ej7;5Mssf*isdW6SsjyQRxOc8^_RR!TC&k~qo>;iSawEL4S#X(f=qZ}RxOc)KL<VSS+M=1n?747{6ODYeJH^%TO{K`58ueP924K;v6@qGb%;B1uYqyT7bcd;OxvA-1`l4R!Ke^X|{!5ge+0wx*P11wPrl<*Jsd;yTuiavHyaikXsLTwp?jg2jAG^D^)b11v6!CD+cQEC8gcT=%YwL*Rh($30xsxk?fS{b11ID3`{(}jU_>i8|#;WYBNc{e=s}=YP8D~vD+Ekho(jgAEDrqgVO2&+T=eU|oa+L-2_oKLwuX+wd(o<|)`rIs(-=v42=+ZMlO=xjahU(|0lT3hT)ARbZ4~Nlu1l1}_Mb(p@+{DfFOF``q-WM-Bz-a7E!$UbOwPKMXqzbMGLcOSb3Ry6o;i2S3!<|8YihqMGP?>J`U)I^7bM2UJLRvm`=dQ6KL+6a}+Ycyrf0(kb#9x|HnH;Lc5XPZabg&17tvfXBfo^XXF|Uvcu^?Z0i51ZtMkC{#z={<REwu|+f-)qi_!(m2Nu5wgknUw5MsaIC_LGTlKhqNaO>4(b0~QT>|I{5j*UhW;sxfpuEX;6U`vxq34G-(FhG+3;(9yl#rrR3cjQ07WJvt7~mF-7SCW%(mqt8iP0zlcOt?X3D2%*-$akQ1qt4che7+hb}!OEYCY*VCO^GdK#RBPY0Z^bdk4kD^WgQ`VQ&!!R=2@0T_rbQt!rsp`7SB>qZjuc$cadjB95RBflY$mAEde|X)YJuiM`t0%$;l=U*6|@E>19gRrX06AbS+Rd6*?{DWcgYNJxf<F=RaGuO=D2Zo6}CyvWlPtN@|Q?wH+PzrqJZFs<H^}4<=sg&W~G0Vj-(h5x!p61M84eKVv~wMTX893e?LluJDpD5wkO1CqHZ#nW2bd*l2le4;b_2bw8zvfWdtU}X2uPF{w1QvMOQK^-vIHDpFQ9cTZ_?l6L!Zes+nxyZD|pO|MKA9#Gp|m!QkY0#-G=hfq%Ti*~v&0HoB8xVtYX5`%`~fa&UEfh5ZYVPBe-smu!U-knV^{<6$QRv%-YZ$zv;i`eISZS&V_(OpV#ZWlFe%Xu?{&Y|Pd3ue->KZ3sjlOddxyRgXBF%#TbXO)0)JXwQ&aS&TqXc84*MeWoUfKQSszg0M89I((bsBZGt7##VO}lgQi;t>b{Pv{g&js&EmIo;77iowq-?a@+FD=3`2j0AiBklca+FOqr2XER41uO%o1Kkg~JF-jDtCVh<jTOaqwT1M2wyiwgkIfQcwkd-zIkkdDX;m2Y1NG`g@C1{7M{gA$s5w?))1Z+UiR-4}1eF+#|`Ut%IZblb|98i{wp)(cYlY*LOwa%Nz?m&hmnXjp@T14<qE7m<62Z%oNH&^cUZwIVfeJJ*k3<x#^1sy?Vpk)t%H>J~*9XO~NNq_R&`fyl{5n`^KZ#|dU4#wcfz_E2E$4~_0&jsHS;c9G>w;S1Q@0GCTcSvGB2H4`iw{?TyBK=^JTz8?x_JkV~myUa=o<wOVUpyD4{cCYA~P=rDuq$mq5@42YBbn7_@VKuQ6iadMg#x4ec6+&MN2J9HaTAAO~6a|hDWqj^AhcCTjMVc!0jKn^y+#6dqB@QKSMX4{Xdiv?Hh2Q&+z7Y}H4HOA$J$hlu5$066!&pSl;h59q+1yvero5C7!Na{s$-RvG!Gr(IhwX#W9DkyzQl$kzQ<y;VK<EVI*BZXs`zQVYS{0;}@fhEs06af}B%QoYle-(k&@JF;Np?sFw7`fzGrOP*5~3i;e>0&yQ^A!2ql>q>f{bH(9c4rGwUjBsv&ze{j7QMksAS%4SrLQIE*m#sm(qNnqk-&(!9Jq~B&%uBB&ctwLZU2j$D&hvmCY-iRlPXuCsw+dPsTLU78Y!<0q<UGHd!{9jZq}n`_fPL{ZpCq&jEVU6=E=k4BZ;aJY@~Bo`dlC<-JU(E{U8tXb5yU&5O3`0!c`;tbTOTI2)zWFNQ2j&a#N3E0Cch+5YFdQ`jn&1HFegglO(WCwD<%jLH|coOwsAAWD{(VAB+lq%;mC<rIY@D7`eZ3*sEPl@H*{f5&_uqHj|cJ^R;{8~4l#$b)4sR<ZId(%+@ILN=?kMhDH%cZki`cDg$P$^~B2?Fohe`QuPmf1AoQy^aS8p`iiVl)q&SA%fq$FVj<n%!mWGmA3<)#}!-c?|`o^8CU50qj6p+oQ4d;ig&qECZsC@vbI_J4pWrv8Sw=(18-ZDHKUuCcet;61x|PaFLsj0lg7{#Y8oShI@;URM0w`5Rs6(W&ue%D;~2OG7LDh9n$R<=GTW=ghSnA8)pdw>gx2U8g5q9{p$vDOaW6f6alHEIT~r&R!G!t>h@+sZ{$N3%&9L)$uY$rs>7n`Ywo+>576D}n4fF<Hzw|IyL^n3lP9w&dO1X?A^=vCcc~rhh%#%aTi;v~Lpx1D#+Ld9DCqw4O8*ECoH`(<p)=1cn(WsHSvFrQ4^ngt2%FSDH=Cj6&Bdv;ejfHHZp7iBaAi2E07N(~?EPs)Cse={oj;Os2J6mplx}*MO{xZm_rfG%aY~WV?2i6N7`tRc%zJTba+6-7&IfZ};m(a@sl?B~><-yr|1|D--_*vaYJ~=Ij>IUz(=xl?kzM9+iM|FV1J#?#A+t7{&y>5-VE2<iXhQAZTXiNSSKdt@yraYb;re|_Eek)^-u4S<QaML3CvBl@{4GU{S9pSUhGzofDW}`m$aa)g!E4b4iKjAv3I+J}HplnN&G=ECme3CLOWp1h#%P;n6WEPun@LeRb!k$_I3a(mh0--F?>k@1cGLAFcN2;swO_s@uml>Du<}^-3Zv8hcmR>jVf^OWbmzmmxI73>tOkpb~*BSLvuPfY${Q|fiJ6OnaZ@faO0U&$82#Z2@%|)4bu?zHfh3oPSk@8Plw#1{na4$35z^qNJq}_X?K+*onDnMr#Zd~It9SQ{B!)~L~f^KKkk5`Ls-KWx$>KItaKwtelVymKPk4@bc`;2RqrNmk+m4enIun)lciX=h9*3=d2g|8%`Q>KR~OGyr(!P+nBfEk;=H;;jlQ^vscf#m$<<%(@n-;GUY;jY{W*#DNPpvG*MQ1TUaDo)M^gi?S+<?@E~)G8q9<%b!jD99@Ss|b94DTU@B5BrREcDh#T+Pc7qPF1qGTa8wpR8&jKLl3bA_`!aXi9#C&7dAC8No8Nv()TkV)^2h!rL&nR{;zz^3LPte0|8(yL~4;Y<clJq*`zCSz8;T2fZcJNkb!d$d!$<{A>Bm36A1RaU#?iz7m^a}_`(&esR)D*f8epMo;yGQ!W&~M00hK^epR<Aoc1^?vjM~cKGLeTI*eR3*2_z59$mq(a(P=q-I`)+s};3H)h%zKChJ6g3aJ+)Y4dF3ii~U;F)!9L0B&>r++uuvUoLItGO37!b^%z22$FJ*T|h%GBGv#z$RbMUJ_?nNBhKohUs7DAA*6-yY0q^xRKo;b?Eq~<RSy>IiUdC}X{g%8rO9by9Ju%v37yRohZoCv;#8H5z$v2YhEDOk&^|Sm7VMR`4|duL={?$6HeVb1IP8eb#fbWA`iN2{p9xcvL)B~BUp|kV!7zU(>OZ0$xF^3!v<A)aJ0&HgL0f^&mp)<-&A93ah&Cig%yK;z;`~F5A+f>vRb6xE6_&9KIl!_YQd;F)c(AZ1mcZ78*Z%3()@>IL@3)-afk;LS^^2MGdxV8H7HT^cW0C-K%TAmOykvmA5(nu3NstTgg1vU(0P<rVyfBzzr3(XU87mn<=e>zvpp-H`<+H&92RhX{Abo&s_h&E4vP?QDMLr)us#bArCPr1g-q*v8OWa8?U_{HUz%AL*P~w@zYb#BH=RQ{XdD5&!Rb9nSTF?Av4Q@Uk@G9Lh`{=|sneEPx*ZaQfAB`O8v$M=jt78NstKDVB0%c&+;!FtTiR&d{D*Newxus8*Ic!(<+JOI_^-X_1had~fOd-Qrb?>rpf&8jUEcp2z04Xl5SS4gq9eIaE&ZUveft%=-X-!eXR1qwS`V+w$5-PgpFriFJ+HIwPxCmebCuhkH+dd-)A2eK`{HzB{T;d9nBKuiMK@7j9T|^gd?bLb=(Yz@P^%2xp<@w(?gzcYEnz<6KxCE^hFum))MPhGK@g<I;$707dS<yQ|PAo%8>b=F-#TGxUFc>?;z$si6nu0SA3;~RjQR~cioWsL{En)ts+%tN%b<=}VUJo98p??(HQ~bI+Tyh-lPC>qHW4FoBOtH_K>p1-v)aqSs-@!6?cM$CrT7Z?~5|kl#Gz-2P<4&a?sLa=D;QTh~%^%cQ``F9u(V}wILH~FyLwp_~?n%9X`lP3m#|cSOe^k6G=<wI`n&!p(n#Z|I6p*36X5h`2@|-0qhyLQgGkAWgalM7NYxL@r8GJVH&*u0SJD8^A?m*tW<21wPXeI8hDgspJ{FPuT#K-KJkAU{Z1;6+Z;S#}>iT9m&l+mkqr3`X3k38-$^^mK4&(#GT>y!cCdEVC9GMyD9y0>QE=v`&12uW~qm^wPTPDG|!AUK=5{UGM<nCyG0xn^CJarcwwAH8?DoE;F&_0D~+AvvKxx_N}se7%Ksw}R3k?DVNcZ*0>E#v!joaGAkYD0Vo#@;A`F%?-m9ufXNk`Ce#D`6J!?vy)<QhnL4n0)Dc3=0-R+R{-zZ&H8G%ynaqjhONE8!_BP45?!x2`zD5hOPsq?5Q{-Bjs!^b2Fvr%#oVizi>obx_B=+2F}H84vca>N@4`n^7y~24s_S8*tjAeQitYZ1zGPD2B}fc%{&C;KVS)5n{LNxTuG_dnpEhC9ap_bXu8D8JXP(+f#ZpSS2QHc0O`uCM@)l=qQ=bYi(GLkVGil<NNWWunZ5L}zirKHXyW~Sw_!PO#JKwfUHOSg4VB8DT<j@MgV<p9cG47i2k_M}LS||-;)gM($Jg`A@?({p@pj(4c7E8TRI<j<aPS_wm+zVDWV(!}nRh;6m9|HBujO&4v7L|derCt-{T5Ac+c4Uep7;cPYlr3WF6xZ0@<@vVW0`5?EjkH^mpd3MuQ;aziJBs(lqHJu==dh36Nub?=R`z67pr))ijgZjtgA3vI3>P@7{Q_C|<BfWp>!w2AiV0!{@bx8a)+i^?74mG&3&a(cvmuRji#PAw!zzg~F_WWToKF1pbGDWqZq_~|Y5k|Ml0FsE<)@<*Z9Gbs2%DJb#QQBq>Uxm|lDKhD8GCN+Qd*}fI&;{Dc~#aiCmOgGz+zERf@t|WMpNjqI0O4@8;H_^>^R0Xwu&MW<?&DK#B0uGf(~op8Ek<7ic%m644@_HX-mSDfE@rhCy4-w0FeOI)#3I@>jv%1H1t*JOO#Ra4W7*DH}!5s-Vq|dkX&MLEkWsJ>Wal}dxdaNxQzE<=ye#rE13?Gk3&_otZvAZR}S+FC-aM5M4hRIuybPFXU)8D>r~Fnl;mHy#|Jjd(8kg9gi%iobrUfDnCJvb+lbpTpwd>4(75Ob$|V{O^4i!48A<!X3I(;%xJky%mzM1XUTPga>!C%Kf^#pbC<VEv#TALly?bGh_Z=0aMHcxhm8#M(uhg|gVwVzPn3$62+mMnr`Ct%5ejL#qH4R&`V9?#;Cf|8$H;k^YY5U;$_f@<k!|S9fUcdi>KMpV;PBl$>7(f1fyo#?sq2YTpP8qFX`<cdK2z{X30dA<(I9UyWIu;JaCO9?!j6<oov(1D=xx<76ZvRCcP(sm9W+IE=;~@|}{t)P4b<p8#CN>+2*MiuiRztmsAR>Y=V+bw|W(W4?9r<9U4iPaxe1xC47YAyqEB8`t<tT8c>k1?4@(Ll1uNd!mr(G<(1;aGLE$@|iqC?~G@bXVm_@D>Z!M_BHl(#Ekc-evW8WDojtWr_UCZ1(RHkoiQL4=G%*0M`9h^yHTw5$t0Q<@BNDN4Pygb?2Gg}?@&Kj#VmCP73QFAVOGR+gt19un^>5rIRc!LC;VWbsfqpk*Z=g)*7of)Q)+{N*8tEy4(i)d3;~L9&5@K6M1*89tENWh+NwrkV_rHY~#O#|Wf!d*#)5+MI3-7#buThq|b9YHFPagVG3KkYPBJ1VxJ4qyxhcQ)2KCl0;@mWJKh`q%e#De;f-`4XB1^kivZlNk6;VT*RVrE=sZ|So2MQU3Ow9j%<4&9mughFY%S;VaTw$nxs?WM(z-3aDu>Sev<}C$wkU#TNAdglH9y){QN5m$I{!}SOTILb#k$+$}lPLh}j1M1!@T^J+D!~@Ve<`;Ig?jaQ_W85k7$438uJJ)jqN!12^<7j}VB1vqV=ABwRnKOdo)d5gi4>=;<^-r78dZrj<hS{J(#8MkjKJgTJcEDGdtCl6ln!e`PNE8z@<nvez;XIpXVI-N&=;*NfL04~hs)#ZHw1udJk4+>`$(NyJL%GVaB#ZzAW(KUb&^Ba2i%27e%hXbxmvdw-NhiLjICl4b(d{ev7G16QOi1T}SiISUWGH2wE!?RcMV<9A9HIT?-Hzpzukj}IOFbQ2mrrL!r$HdmtKm>J_^u7C2314hgl!;!9qTI!2u&ai=N#~N$-0>7i2FZqq+;M&oK!1dS`y$oD8DR_az7QWhEsUyE>@jttIY3zKqQaQ67?Vws~tKFr|;Tc%w8~Oe&lF<ski@QLs9RhO(_8Z{P@?sbA_|xfR|49xTPyB_e5{)_~glyEe{Os^+DkBft`;t?oUY@)XAYpSz<%_qK8D+#JtoR=IXUFHCu<Kn#z|oMKAjr8S(MUs8z<OT6ZFx8dAww!`1PNac;%Wu2gLoc3|6jmB49s41@cK~vjG!ufX%u2vB2*z96DFShv&s)tKP{mftl7~U;Ijm>j#d6h=$!STDx^)wfFyvLiflv#=%^*|W~;^H+YAh+&%2GbAS~d6<g~9VM9p9Iz6J2xl_kQ`GJ<CPT6StrBxb*F4UHJ0{OO*w5nI9nrPStYutgtwjE;j(ItY}W+wOI5r$fACGwl~Nt%$PX7tV(|=sT3-%otnI86nA|Dm#Bt#lH^+B$Ny^19JmlBPSnYLCjnD7T;wUCL)F;ZcM1{$78CsHKUU0<L<HE33ym|fIBoBXneevl41rHOD^YMNe#%sS7S`5xn)M=^q<=Uh?sdGL4KN|=)?|1FBe|2!n&!$UG9IXEyz=|ZmkB@WGkUl$;TY0v4b-yybbfms0E#VLj@_tH8og3=Z*4@xeaS!ecTs=OW7O#D&Nlf{X?#XIwj!Bxydcm$Pzpe7%oW0@R^1->vQqD{gnhjilI{AW3${jP}ZC}4-v{SD5VGosZ7q(sef90z`Wy6Au0Qqyh?N$g5b89w1}*PKoH_57|pmCCWtXMrgoB+q*|QDgoN8C+ZRo5pJy2gIJn{2uE&rDtCuK$kI;w00TL2RVj8x{?|n9}Q)WsRB}te7fM^Y&8Ks0;FDaliiA7XdHeWV*X!7vK%+H1+K^6<l6f}e~hW14KrTqohk<$Fah&|Mz%8om9`2n0qWR--~5GHdI)R9vBHI<I)CpCMJ+lb1WA{OpeH~<(NoSfz2rZ-5Z+baxBR)PLYd%M=7g%}mk57SZ54x8ly8)mx38UeEl;?}Fjpy1GXC)OqmwgE|8hUoN<SQQTqzYGC=ANm#%^aT`gh$j&PrG$t*<(h{$^!ozW*gv0L{)1-hKk+v4KiT#7f3sPiK$T>;DjXdly_k!Fs%6A@BZH^e)!7Le!0Oi^y8jf9v+EJhc%K(RRM10y6ne@dqQ@ouiYVhU&JNMDTmuPW+oF}&Z%w)ITSvLxx7RB4&Hqd0+hhtU4D*cepB)Dd>M5ujoLw*4pk3I(()g+@seL~ItfvgO9`K8~-URjVdhPzNbi{q=joT-nf3?p)l{MMtwjP$Y2pggz(;Z6|oir;W72fs>`FQVL2!~URJmt04-jvoz66&n;nN3+YEtk^_PH`jO24&LjmTwORyn?oZ(o2}F9di!-2rgYpPe>mwy~|JdSU-<Mmi3GlcD7$TpW%31oc#K9tK52QCM3KK*)Kw#D}*7o2p0(w!1m%86PRd&J=5qyyGD(Lpsd}8zMW|}ta=k~!39jOcm)XZ_nExP^MC(kZ(5ie!k>X%dfP!Ni$@F<UvSsfdJT-aOaFn3!rhO~Uc=aJmVt9a8ml%Dut@Qcb9Wlr)7r!*C?lZ<Ja#9XmlA-$B4x1ujQZ84Pj7;OpE~tO1k3X9mzkrxJ9Nv+SOwryDRvxlip_~Q_tt?xRW!pkZunc*6Drw?1b|SvydhdLyqN&fDO5%L_pXs4!d_jK(Z<>@o;btGtDO5z8H7U?h5jTAH$YJIiEXNS4YqeI99^>j#UoV3E7w_?@T~;Zq!W@%d70jM*RXPLGFh}ob<WcAlZOK+KWt(3IQe8Hh_e4ZpmI3eqkn%_73h}FVI)n}<vPOfRzT?stg3NB2u0`((7q#UdNRmvqx2BBKulnW>G!)xc=rChc1&O41lG3W9f~h0+oOhO0Uwpb*)Gaq-iNSQ2C5+Y_8_=D6P=SsqtVL3m&tW<Z4%4PwW0hrNdo&Kf_(_G;TH3g#F=l^homkc(uIcn6v8(Fpq6`LUHIFIKJ|U4l;+n(P54g=k|6saMm}dnQotcxBTJrr9TbXcr4^MqAh6jW#$7+eA^ND-3{qfEn>DBJ04BKtP-p%;j`R|*AjPM-X}bYDo#!0K@C@4cyCFMh=j;pHK9+lU>lK}Vt({#r=ZBoty9ceW4ZvEQU(W=3t=p8bZn5@GuTYq|;;eb|FqX5QeiFhq2D}^%?4&~C*=vy4QFSG+yJZG<4QC=b?I;`R1Y2v?O)mY~2u%$+L0`L%5ueiKS;rbXT2?ayy^&A!1@4ln={s>lK$j9H$uHLZGZRAS^i8)=t7`C7<^KeDc*F-sOM8Mm6AA*!+-g#W(c54O$*Re><seBUqgDKNYZsxEk;iFZXB#N<cy$tU_o@%+Q4D1Y^KP-E;oEqubW24uW3X8<%#YGyD7AvYjHzpEdyE7r1Gi6w70z>qqa3`)?Y_tCmK`m5%59fMae8p4H6k3xNOw?<1!+US1m&@PnzGT+Kwe0_^309HzvFB4czt>2dPZ8a;bql++yQjqU|9~(F6A}_LQQd`b5vezK2SA`1##|+IyT+jMZ?Q41p!jIiazDb5vKjM=TT+hr%q<n;sFPBCC=*iCcDwPJEd%8u3tVH#I!t_cgt#TyAVv&Usf%(KSJNoI5%mJy`l9|gG<90@|P&?-s(PO-Jh=2s`nyWtA%T;)E5#65xzR_B74ub@+dGLPBE@`h*NnkAkRv$Z%D$DqG*@4aUIDIb%cT8wh{%y4a5`G{48OWbEAp%^FW`MMjz|=ohUqp8#Ve8zb9b?eCQm1Iy4zdegTC0Jy>?n+pKl>%5Im})G;iwc||J$OGsLe!+VHEj?;A@o-sYLlg@Nrm9$#fnE+??1`+%gH*6O!B{Op^&+3}rA`<l8hNB(K^l)?N2zRRJ8<XhTwO|l9h5Azq<ZAJgt*?O?B4i$FR3l2wR|TFP7{(t><0G`@6{mzEX(mnRg->e7&Uuc}m6N7D9Fd?$)1Eqpju}YnF2NK|18Nm_)wT?kt0?hr2{9+6@5aRHW9bY!N?T6ky~{Zc`ipA}xYvKs;8Spi0+NgeH=NTlLF>co<xRGGk|XB9Xf_b)loMwCeai9osLci<5V<UkrUWqn@{EaA!NC_b5i?fd{QJ@@Ox=1Y(;T`;GzyCKPYOd$Y(%-X>76j^jGYaWvhCJ|r|-CP(j>`jTAIpJiI@ThWJ;AL(P%xwvRzZ{ETcsWLK=OVY1_dSEP5`!>l;aym<dTzMnHCcER5X{qepWpB-i*pTutm1VLlVg2TvC0?E(n|z|5jrek*X&S=#5KZV5XqvX~8sJ57qhe(sCT=cY^6{O$}o>C#oLmSTjpMb%g{NYmzS$8w|~1_n~2n=5l<b^B$}8gfE;V>Ni!@=C$m1Qy@U4M!!W<)Zq~URF>vQAbEgU70?%*!+lugX&E9%&G5<E6?Ue8HL2J;YLHp%3k~Y9v;zJH{yusjI1Vw*JL9Ezj}!T|IWb&(6zyGJeT)g3M-IMI)v*Ao3DI7ICW-?5dv<t=jq4xjnln?hQxWLL0~U(0IIT;Qzm_xHI@vQwy-VCs*&K`tMSsqmJ6*QxHdJGGudTQS<ijV16a7RCYU%b3Yo-wBuUIKKm>irt7So?FIH8E6^Z02wJ{_PiN81Fi_p|CCPLTENS+%{2%5%yUYSnMw;HV|7e8MdA-p*BA8ZP&^q<6l%HS?Bkjb&l{$=vFji|pIj}-RIX_i7<x7h#L#@y%<)Hp6`p&KcW2tl(k$uNvsOZx@tZmL`WlMbMVr}}!-MbQ)H-@|HsVh%HqjoGeo%z-tTMrx$|mI|#;=kVBaCJaK?E2*e<KAJ18tC#QC(i9V4fR<aJOOTDnt{qCQH=EMOzp3UcZuTYxJ`iB(BWviSvB231G-RZ<5xZPqxx6T}=v_24uoo+Hr50us5zf0n7<Z)*EqnI`(xW-IpZ?(30H=qB^B`Vf;WY>cjI}&<Dp2u4T;cD_mG=<rRRD0B+&6TdxhD<PdV~(v!iE1q2#5^`JlAF_C@Fo_)HjhOyeX_+B<v2%YtMsp_U8Dr^sampVE|66K~<}vmrFybHk3;MXEa}50AB!H098y})Hl}l4Q~WP09g717w(46Mn#yvK|&j)aG`#lF~|l``imG5m0Zv;!$9((wbw580hA)^V(id0I4q22%jB~#i3p|}$OD&(;Q6sxLlAq=GD@9$m<C25@ma+WBA$g{6WvgR6Q8ak9$}Or5QoObg%v`O5<OTWK`B1b5X#^{91*Bd7jG&HZjeC&-LFL^EFmspYg+@MDheMV#aRvp*+vm;Mu!O}rPqEo5#osnUwz65zLqfod*KCKWeH1gG1lRnVH2u61cUIy_X_Ur%C{_pIu1!Q%!fZzj@xJM8K_1CwhxR-hGoKg7lDeH#1~f4$q@S;$g!Vl6vh#|=PxO_O@_2Aa3Kf@llw9a4GcO=*kS?PtidF`xIFgx<5ma;2gbQMCkkhd3DS+G0wv>i({TELxw6?_G<aeIBmT_Ch1r4OVF;S~o$v{ix#EM!gDo)<4FV7+PK@XCQD!?tuwULn@QOD=ke6f_JJuV6-KY{ADQ^NP0tDqql%|qgQfpGkU<pRpI5Q?yl61_#xUHq?%!?t_ix=QvuDhvl3A?2xPW51lVDlLP_=$_HC}2W8X{v6ye#LWs?iokx?)6I>>*%UKOQ*~N1T*RtVD;Y3Z~`D%)GbeGoKRMQaAqMUi*f^>{LJNWkI=Y}^hu|qe|qEst6wGx59=ZRqUgOmkU>}70IPNTeZlv@hun#}=8$Ormc@<TO>%4Dc`Ol29osLQ#217Wo(p$shfY9a7dp*TR(&ND`u$e(nwNzF0fGK<Laony&ydM<31m@Vr~tA@tCsEwfZBkqrXMOy<)1SnJI$I0!(G!Wqy(@hq_!eXRnu22;APKOgO!?XY{qRuQ}0+nh<#($?SHI<Hd!fU7Y+($SdG+ABbZ*SC>V!NE7i-zfoo6dU`x+q1S2t4+eh63w1%G>L@AH7c(<lE7jx2($65c0xN@<+Fq5lI7{k%r66;f$eRHB!-}iwP?VB4GbL^Q**ekJS^Eg{%=ptFtf8%7kJf7O+<Wj+QPLNW-8`gbq=l_D{6y~>xXwS7m()d04zkVk$Cf#(B+l<_zcukGH<++TdR9nnWe-HaTD^I&@d&H~@J*6>Y_~TubOZ39@5O-l5IwHOk{REmD_%#DyiRkFnXVK}nK;pYrb?7=ZSSda~jcx7J-;v-bt<QkuVmD<lC(jrI(Mw7K%b8@H!le0X(e5lIFtYSsuq1kvu`$)4h8CY$oWo^Bd5JEh&>A42bd^q_B<@UrW)wuSLBi4b;%&IS;xkv`jKyMn&Z<c7|Nmiz5_>f>7o2Rf+fp7kz+Ui?JkJk#<WaU<^ve6E=g#pcVOwxx-;yodOi91l<h=42(BmLNYYUO(Hl>EO*4`Ajgx}(NI2U;{gYYGnZD-+7OvI3iK&OeD+`8aE7+5;&d~5B<ETY-&%D1+lQB>0wfh4c%RpXEwuorp&)~(R2SjeoT?4kU#JdR5yD1h%6<RB?H_E4==y?28DR8iT3TuArlhyDwM(33jPkqXAu#-(~*Vti&FxNJ<U&4~<vB@I-T@;pYo&SJ)$5v=80BI_95YkUu=DajI#4qVh&y=x9-8d*%nx*$<<^i7YA52JoKgZ|ibA2_kI8eqbqz6H}8O4y?r=(lk>eom?JyQuj&#-7XDn-bao1}(&I^y}*gB07c611%nIf{EccaU;ww(P>bn0&@R*EOn^epH`YUY2$_A=r;0}hE*7WZ*AaB#rdKc?#cp7*=uNJb!1JDUs=TBp6S9AggLxw9R(Yl-PZdwXn0}f&hg$dX&mdt$?{eoa&<rG6O>oHYSK~#7?#>;Llz6EVo!lTP}{tt%^;zW<Dbi^?zrO9x&F!wkSLNyGz>Hzk2Fp5i+om-&+|vJn1kOO&A3QktGHGtEK}1Uy_W!(X7)Rrf0+)!=Hzi@3mlboqX~Qk=CfL?bI~-4jN5g7qtks^-7#8!C+ti|Y4-*)OyJ8bkbWWrz)uKA@KB!jY6?k}^%0WTl71W<Qo(>JT-}DUN_{2ax$Cea)wHWfDt1x5mbjt(t#5xRSw|%)LJ%Zl8O4SEvBL3QQFnCU4T)iI%HqK?LC|<4jRF|37|<YmgrCZuak4PwS_5Wdr>hxA(J+WMMNl_MQ;j^Trev!cBjUBJ#~^@GnTg}#;BDoHDi~caG2Vgg0Up*SrbHO-ETqwV;;_zCwL6UIS=!l%8Q+0EenCBwnvpeZK)kDnA%8zPh=AAS3~?>rxX1&z(k9I9`RoSG1)KN7-C7flhW)=}N^(~{x1>f8wgt4rV8L`tR%oetnw>AZ|Mv<&3bku+)i=3%Jy}Zn_l!`lDaw|5hh7#yT%78^PZ$;`F4$o@qreJYV8&3ndNoeUJuv`q88Nm<LlICH_2B@~R)T^kshQ`q#$Q`xMI(A$?ZWZsK-`>(orVKpJL7D*)WRGv+e!1GS+8qHLAVA1<N$(2D-S6f_;5YE=B)ZkIXl?_@Jk4^v=tAFlY6cl)^MZ$B|U~PIxWHhG2ca+GVH*K49YDw+SB@iKI=TrK6@lF`BU88HV79D(&iXA-D6|x@gD~}Aut%1$yFYg?!>rnA|C2*ex+0FJrdGlhWlqfRE%!mFC4*%b@cHAYo@*uyl*Wncj%{b*|Z~^4~?G+s!T)~+aRBuO}nYr{5J=;0H5_E`35-_E{j=Q!lO-y->AbQa5pbwcQ*iJjIBwDLO(5Gu7Nc{f86<Dc3c(?c^dE~GNR(~gr{##caG}G6yc~0Bi_3m>jV%zMq^~F-#o^C*Y_x`_pF$Ji%~Mw-Z0{bq1dkWSxg1OTL+hQo0lsl^poYeI4BpL#QMXHg*fC+G0rMzdnzaK*}V|US<PbPI}K7X85L31xYL~hQ=u-FaLss0yXo2#oBKnh^Q_fD+B~%=#uXpvYZFl8&8=P|0F9?|`!HE56e%_ku>+xrWw3(^I+L}P3Fn~J#&5q2k$BbTlkZmu?#Z7?H=*K&*?A1~jDL?`^696JUVw2rbkh|*?d@g=Rh!0qooCekU!1pdW)8usLzG<L8*Y7zb+|FXO0`>#LQ(76brn(LUiJkT+fMp?P3=zAVZl8I?zq;#LFx?k%?ENZsE5Mf`VzU-(c;Si?*1uulx1EaYYR*$0OsXK55N_2|L%xvSrNH;<9`4GLI6boK>+FqFu8}(GXa~1H!n<FXOCs%Y8c@=Vn<EM0SW+8tQm!j>nb4+4);ZU&vBGzL};Rp8NvlQg~%zp#G|K|kI!-s0k8@nOj$524IRK!qIV0===%^Y+f6UDa}i*v!eJCKE)0E*Cc~*1YI-*6JWgZ^s2mW?3nCbC<lxW+^4(#ghN55*OpS5erag>Ya|_z0#XSl4hM5JirKjW$Yw&PHCY0tOJ_r9+<M1ss6x2jlJcqD`YLsW{ZZU~!fpf8NzNuTlG*=(Qr;Ui5gjj=qw@2Lu#>MhX_s`5xcrFj3rjU%Z`mmOkh+kdc9^0o1-XG!cMc_4?L!h!G4`C*nL#|Nirj&$%?ySKv#xn+?jDSF+7=)~9(*a;zDruyx5_VOq`1D7OZ@RMIztof@hCOXj8#mJ=5|2l)XdzO}6TpzzU4Kww@4)itSM1;cL+fET^{x)21;{lr62<`5ISx*sH$x(R3`{vi9u0!;LtDfVSc<>tn_+>}p<vT+03_i^%5PUzB1w>khFSZWQfR|eYRCq8&&`p;Kld<|G>VqlzLJSTrvblYs)&7?*e>(gW8H?>V_}uhJ$uavo}f2Io)PJ66kgb=(C)lFa0^SDz5uJ=F1a1?oT0M{iRnkWoAzgFr3CP{$|PuhOVMQ5raou9yjR{d_mUGkt%~lq(8Cve+^n#`zI+YOB1WaNV~(eiq(2{VjtcO>;=AM8Y3flnloDU&ANFTI+{)O?hM$BRS}VB-W56Q++P!zuq=~TWzKX>U$h#_@%-Cu}JN$!!BU61BSOahv3~+(28iK#N|MjVfd3-#1HKE`f@jhQNzvS<(l<f&SCF-yVJ6)xoT<iegRHpQm8%vAaw!ihc30>v4^>cG(1EZm;3y!HG=Exwp@3$*}57d|DHmoA$QLU`TfpRDQG{GE)eD7=)#?qYw7fE6sNo;Tmud8&{>{%cpfq=qj$0`Z|z`(Bj0(uahAXo-=+9Z#dDg*&KwNs+l6XVVA^<!wv-qekXAPgF%ITpmBy+Qq)%vzbrtCN{a?Imtl{TKVuu@9a0gA6H>kJ5etF;UYiebCol<gnyrjY-r)jz?gk;efie0C?Y<by@i+lUP_h)GDVY8wb<g)1lJ!WC8CgYok^CuVYr83P$x9xl8TwI!0;XU~=J+M$ojQ4;{mXAmGf0cwFLqSsneZ4$U3nWY>2qBQnUbhUebZ-4G2&&l}0XUt5}sy(}PTcwi*>2d-bMnWD>EskzCV1Yxr80?C=`MOO|_c&VQzFro3rA&NS6uJQ#>m{@BR%JL)`QZvAaEnI>r#z{zIXaC3;or1{F&XhekM_ohw=>7O_MamaLT8Fgu^_AE?=(857Lvf%2O1};Ypsv{)VO_jMO|C+Z)fjKG*-syr@@H^m`at$=Gi^j4mp%|7=ih*&VIzbJ1l8DJ3WQ|?2kct=ZfSsLL`sf+s@=uHRY6x@ae%GRFYr~v{0}5{n0gQ(=f@Kw^K34$uK)pUasb#&HsI*<V9>ey^ap6LTppr4;o_;yAt|HrMAUlZQGq*xRmz(Y5%MH`S*B&CxHi(vmn|UVD>xN%b&d1Ek3nSO2ka(Ygy7upFp@9e<~y6@@BzFTaqWX}3W&6aH~x?MHVCjIbJ?B8)^2n#0Cti>C@^&!!qk7A+>l}!5fK6OD}Afc@cXKmA@nLWiR{gUn}ni4Xkd_mFgO4-05<?vmANR6B;uThu-FUsEw8_x>7b<((wZE+M4t1_k*I0I!9Y)Qf&ahGYLoL(en{dl9<*ezNLd3PHXLcHkUaja``1sNX96lJ&{QWNr~}MvvU_}-Ntk1G4#~}b<NTYC_btvh)7h?LH~E4)EfbgCFNnbeD2>j`VCb2i3SduP#hO3gZ_$?UDfQE*3S902rdXTnoXMA*22D~*bi`r)eFGp*V3F!<=KR~NI=MM1B{JYg!`N99Bj;SEa??5R*R*<y<bN;`;$H))qfp;u8}!;Lq>3!}i2;G{sIfAeENejs0bwZ2A%hSh#7TPM&}_&=(lA3LGE$ftg<%eJAunqe$Z*oJnFlMRJ`4#_pnr2jLqx&{7O-&l1U2auE24o$*IQ(>rIXuQ3xW>Wpa<^4W2}SUps^h>_Q$iF#nk?Imo|nZmr<B~dVkSN44;+-?TS)!IOQFgETy6REw*Y9lTPqI89Mbzv)M6P3t^3L9(1Pz5z=V-rD#zvunmGM-dUh{VwP60!eKqtA511pQGW+YJ8rldX!l4$Cb3H{xc~*Dvopr`A;`sH6Z{|`@GQ!-jukeN5RsKEtzJcs&BUU2Nde&pJsyB6@<LX;2ck7#f54pv&y<i>b0!%{ki&qP-uf{k^*JI8x2;4#N|NjFL;t`)ejC;K;LC<Y(2r6hPmbu#IYr$x7qJx#1QKUbU9QEL8%C{J1c)t6YGhbM4+~7IiBnpa<&?arVB4y=On9*{xc9gS5+@ZUQJFmaZ?=P!(E~5GS`YqW8A75*r(bNKA?+-AID#q7&$47xgDjCvslWw!jFhYWsoFZ~`*Apdi8n(sNJIO7KjPLG5+=XU^eZnfK?y>{d^&Ms5*rrI^jI_!!i<`ck|mUFlj&B_?#VDQT=<@S$)=Z^s+%J3=$z`s`ePtO*|6+OkB>g@NVs`J(qRhlZ*XVr71-d_ks&wAX=k2_O-Wbtf-RrDm)cpkE8eK31Ut&SAd~rw$RG_!NA}_G3=s?Q+F?Ub2%H%Rlka8aNH2{^dgO244D0jlv7tCW6jqQ*=tdWh?89pvr#<@gW(o|IV8uDMCurn69*|Mt&#C+-OTtG#W@YkG<#o$d_Jf$bLFD74(p=Rsf)eHFI$!yBKd%PBgJ)@fe=c_JL8NSy*K->};X$km;13Nwc#l(=)60SNQPG}H>Js%EqK*s9adOLis%)HM6)O&SK?@pV$g0)D;RYoP|JlTX^cL41jPsQ#9D3hi<2f991udN!E&{j}z^J(LQfG#l4Gasura<G&VQ@SPovG4O@`{#9aSBm;|JY~J_I5|0oCN@#(x6KD@!)_Rk9HnSh=r7D_f`n%2Q(26-xCHG%nOoWxth^<oj#{L5i&4Nu+x$N+#)nI#8n=+&{@hzAO5&WtRN6f449!3{6LaG1`(skgyC*7O<l-+AeVTxRrIy{iuoh}<RqjfL6={MW$Onn`TUKMYHvSq$Ez3-^<O1&*J8sfM9N7D;dP;Gh1X)7Rfm&Aqm^lFF^JC!#yiN-pBGhZ_GnNj0vMD7)ciw$EKSkr<;%lM2&@|^80dsD#1_mOD-wpN3-m4mHC*%4APSH)jlj_{UgtqK!3^YdXx8&HMcey}r0il&&A6DLB5I~($RC$mKBq0nML*Bhu`nNAy*?08*}{0MV3g1cAa(~3ySbME*}RhnH(L-`U0Vmz<02++B|NG*V3v7U<sF!J<x%k?>ydKhc=IE3ufq+sC54POr+86LxZ{HBx9uB}niXOqKW!F8{67@&rUb$-#x1;jF<%$85d?KoI`;JmfTo_F#q0&|;ymeW%^9ZVb<J`Wr1Ggy5uZ>PaPOX`1Yh5Xh3;TVJ2<p<-_|iiv|yq{<CtR;JU%u8r5zRm;)R&#n)6O{Nj|wNYo301`!avshtI{W7@~3ot{QnhaOYqfew7Wa%Al#f8Fm3=%K;kD;3Yc%Ylzzz09deK?GM0W4;vYQZygwprke%uzfC%uV3E15&9s=E^Sl6=vX@qNZ!T@gEhobdr2ilNhZ1rELIOGhm*xnN1SUiZRh8NJFpV%n<cOY>W-1=HOqSahu3^iTr>Yv94Kze$?O_z%s_N0vQXXP(<5%`JF^d?8Ii^8Wkmy*LR>5E}7>sK;M&ikNWAU=*8xa|WXErcn6pvqd;}QP<D%aPeT<3@ik>0qG_~s#}>|t1jffy#j@j&;T|Cp%Eq%%gCC;O2jB`Hzp_z4vKt*R4){HbTmQ_h^6AtHQ2Wej5q4}}7eYy$@o2@;7&0Z3N@>Gdc2x`TrVavNB1o58`gk^=`w<fQ{khrr<(xD$ZEM5R+>LMcsYMwdQ@chE@Yj9W6D3q@w~-t!4`j>G4hyjOXT^DxN-b|4305}!O1;#3h?tN<X<7M`^aR*13W7~$8_UWuhEA6xtHct8PzA-hg10TQ7+-I$mb;6p)%JN>UzS_|>Bd7s|<(B(sf1tN~8(qB9$1O*^K9DuC_h8i!$j{wA>!7)HI{iT#Dj*@lB%IhGZY4q|+(?)U5DnY`71~>j!NhwTID@`h8y%JA{gvbI9CUj0Zr?ej-x{{m@AUsqFgGMx6GC(jOvcNkw^3UpV_fF0^=Pd8#bTHoWN!4kHrfXb}@SR}mPf!PGB^;x#@*gBPNEqtlsLJU7ZR82b>aMd_DtwZyjRO@LhKU^)#EE}zFdHbuPKYGyP#f3=Qvm}a4iXwTL=K4{6*8fK1PovRB2{bgga!u!vcmb8Vv8Xl5&T-|4yIHi2Q>KihATzUOHcta;W53EOEXew!-K;D4jd5v6H9(Cu212lR9Z=j00O>|#598HWO$$eApyU$B2U=)E|75Koc{sfG@23@bhbw4@_Gh_jwG}fzTY}k;HzGFa>i$`d=pbhDX!5oE^bEIMebE(%$za5b|@&##&=EoP}9G0syvlUBj(W<+Gyia!I2tkLqjuhnf;=C%oj2h=5gtncPcQ|(@&k(Z+EFAWqcn+`&7pK`r=ibbfYV#_XV)1ipr(OiY&=7(&@}c#V}bP@5bme&ql0e?IYrZebw2AOCm0!Pg|hQH0a#~9d6Q~3)I}^;pO!=_hL0QbZL3xFcT;4c$rLuD0Q<V8s*%e441*7DsH72TVq#om}KLlD-u8S`Jq%C%Z^yJp3q0pN$q8vKXhA$d+wvV)+wT8OlZQc7ZAfSEdI5fDqK<--8iYe-WiSO-^H|gzck})&Q|0(Sv;P&UWnUzqblcjCiLbDzc@uw!3hhG5(}@mST2z;kYmJIIwFBWuJn6SSKGshIzc6FC-g}jw3WJU?KztEg<_LlXA~=rus$p<cjmvlIu-0p=_7=BdQWG<&I1;#Ia{)0Y0zEHuAv)0lTU^in`UrtS806r#&-_a2$BjDuVy7FKAyKjht+e}W<Dw^Q;cz7#<3(h<2;9PUVa+tYa=L&B84!_d)6oUyndl#MhmlNNgTcaNg7>e98QK^JlBnZ;n(}+$}>uSU=)~99J3g=$QO(jYzYoD8wrfiapf#u{&mH8Sr(^U7fgmt+2yj!b*F-Sx<DJJ%fw+-RaNfLskdoRV@WWq=HA8LD#h1v$#IP1mc%DuU?PRiP#6y?mIc6rBE#pY*U_Fgw)U(Psp~o~9Yy)=&|Rt#zJ-C6ip9P5@bl^1O4e%5Nd@eG?)p*m=CJ(ep7#4Z_tI@H<fhl@d);2lo;_={yn&7@&f@oJrH^cEE;gP}d(vkz@1CYIK3q1*u%~Okk+WFY(VsQ-ZV?a_HVzmC2<Vm;WRBubwH*%@#|MW)<D{Ya;yCq3F55F39ea;}G{#Ef)c0X?%dnBLKnEMvpWcJ*3`BC%NFl}nKq6`|QH)$(=v&rA%m`gWSa>q{vitxhyC*~iyR+<dSAJb&4(5-ywo-&Fuj1msaZ*%`E%%nZ&X0aQ&$dA8a#U<!TtrkE%NgcRmQ`b_>&l)y!CccRZ^o(dEMu2OgVQ6DVY56=$W&-LgHI(>D{Gt)J~;VV9F9_kZMm^tP?@@zIF$<<&6KSCYtnvAE*OjGClUz@v^-0z>ZD)&C-)46BdR%qqel6$gv}rwqz}n=*j#PIZ_21tVUCDMOoNG<F&L4*izWP0V52^jegX#n#|#zt#-wx3OV$(1x2`jB!zQmf8yjY9x=!ZsH>o8X-^A_Qo$*opZ1%6QFh}vcWNd^NXU$E}%j8PYIx8O;r(%~X`upbmC{F022gmB(bX{qya@J?(Kb2;ltmGI+8%bO;)wVZ&%enEKpQraUK3stn=_7^0B~KgkM0*mGh|7yx4IBM<_DarKVt+=-{)^Urw78{+MybY0gG$mxGd|!KMTe#6D)otLdm^uE^qa{tk*gDGH(mGR*fNp{1EWEmtEwBMks(i;94)uK(#w;L4Y>Aqr)N3m$jLC>T#=$t%Baq%TSIJ<8>}aB3FgYuZ=4c{*wW<+=fuiGQEe-YZXVE_UuaZ?R}HVBq2Xz)!pSNStHA7@Rh~t=g|l2`S#Y!2Y%Hg&jEqX-D$T2)G>+0VK>sd82=vYM`<5*#DpzwtGrpT27!SjM81}M^g1pLcuGo;X1{fi*!6B{k2-h_9@BqSq<aAxvGqcQ_*n61d(GqCAM@GiXV1`Gy1DRI=!`(6E$Hp}eot#Y4{RGMh)N%q{`-znBCt2pduIsuk$~)_Kr^yomE5M0ml(Q(wb>VW>%zR?*6m{Wpr~L9fO(vaP9(H-Us;Wu?tqb+qqFlCl63Ss52%Go>$|kU?6_rrXt!Ys?+c>tFTwvBR3Q`cODynj;atY-YrK%{@qfpMtPeq}smVv1_$;-UbFjpjQ&4>Eo!E_WJw3g=q6|}F?JfbE}O<>M&x9w3*Mfu@@Q+Pn5rI~@p<888R!*LeGG82?#9#H1`VXY5G+8kwF3Uc7aHyjS-cDgj)1ZYYvk9zs}Sut#xitnZrUEkZLRNu4T<cv~EH2$OiQ^w}+J^2pa$hBiB%8=eWh_P$f)!y531YMKCMwv2?loh(LTtNQu){EyHHfj3rB5EOz{Bf{dbC&#G+F9w-`W%hYi~jYcEu;Cb^-Ik~t=2qAGfOlQhM(Qj$w?AgQM2_e8a;gc^zTkkNCcFYs6>@(rO76M0>eN6EFzLhWishNPm?6q9>gPyRm)K1q}VLVQj!@(7#IK$5C8xG2m}B<*c7Nr-29kHL%3@ghTgd0_1GSx3^s3s)l1U3Sj<bhG3nXxlAdHudcxLJ6G+YLOMXHaL>!sH>!mi*Z~Fo1sae$XQwx9Eh5doWW8ioZm@;SdEEA~u6YgD<OZu4CF2slp!45v<-37{2)d?N;KxI-T+3>DB1Kx`@5i*v|Oow~p&9xt%mrB_Pg#3+#xf>t@{EQ#7&y+yu0qwOO(}C7D-pC1EMXCvM$ptOAFvgQv&9<`rk=MuFa_yCb<L4RbQl;bor;rgRMp(hrn_hsq&MOR6^?M3<?62XDaw<T3pMXel1>#?Dfi{27B?N^)Be8c)&h}B*p?l{7HCQvc+44SYi!W0YpkDHx>?Y$Jpoo<w8H%R61^`;SyG~_m<(A5+a$&?x_60`UVN53)hY(u=Mk`xU3egs8_c;v7M9P!TOG66?{qU+BD+V{)&7!0YuKR8TDgx>;?)=qWp^6yu@jQ80AuTGt=bwBFl8zML0q-KuQ4zwy3P0Hx^du|w;LAPXzE#FOyud$MOdV&J+0mbO99N(QX@;hDy1i%UbTPK-rA2f-OhL0*UeRf~Fk?QFSw4bLw`5z|k&`XjzO!E^Whu&mVn^P+X#~a?&WJn)-o&_aokWmrUw^}6k#pjxAuG(&lN3AwOd;wI4YLuS@6=?X13H;S>`$0#N|S@fNT5W9iDjozp_YQLMl{{yF{yA>!z0qJp;j995)}T+@}R*Jgi|*Xcs&I}hLh;^g7BWu;;Hxq;@Bz==6^Z=hQ8HtAd%6E&ki1ts&@6i%POBl;mmkJJDbq3-eh4kby@&V>fy7ULENX9xtqUqVqi%NLfdb&kiMZIrvq~!Y7bn(8xS1U0~T&I<>WsjcO}$h6i3!Edb92(?c1mcQpfS(;}bl8V9~?u|8$ed6VNzFyk#Z?|5~oTvNAAh!M2lwF7WwHb8iUe-wS2bTtB6%HHJ|x2|R=suu3{UlNdVWhfQTv4gs4%7bL;PP&WtS1QytYVa9Ade||RsNN6I##FLE~i@>P`!}g_@&*^D(zZvtmsxvpKlnB@Q`vy7_{%(6mN4t4a%b%D%Q~C8_@PkbL?k6eQdsu0@LFO6FKZo`26UP<29^2KGLIi1|m27#ooeF^mQ+4=DM{)RN*an!;a;!pba>Io)lx0)MYF;1E5c0hI+%%0K;|T+TJ)Y&F7Y-!wI|H#<zH>#bvXNIlLY65WQ)O3$L4o3%W<ku1c)#`|<Y4du^I%%6F@|=RhMv{=AyM7jTB;$qW&&XcCsd1!S#VcWt&?2hnTA&^&7tq&R&K<;d`Q3{3+7)%)Ux`RH*yHI|1j32GZ}D@*II94eO;a?hA#b_<f{x3Y*z}hvXrgh-HYHGj1|+tlyCnZ4Q095#8}_{`h$f+aU&;AYlgf;J`pgN9#W`Cu^A(J3g_OWNJl}HJKHIZ0BJ`OVMeHx;l%h{+>TlBl9umSUWOl%0FqnF-U358o2lyTp?|$1yCoAdZa}aLZw6ALa`x+TSZxDk(n+VAyS;vp3Jw5%VUuDcMglrJktOrgi|7T3?N^1ye9P8d-Q$+AQ+i`;MXxjEtV5<efd24<j#!KDeT!Xw-#>u7y?!k-Y?oN;xtrB{g<qN((3L!#N_Iy-jDuhUnZnc5roS=x6Jsm$OAv$|_0(q8CcR?_nG2BdU5fFXexB@F`~)es>;-no34}5;F4$ueySfxA){0aWVT`djC`uL&FGf?2s=wE09%#rI(@6<Uskr1Um&+eyxFARBf_$$Jc+Olvo|8Z(d6<&<6j1dcft)1<06p2oT{4FNQAx2Jl>#(@Rr#8Ug02LHd)H!75o3LN2-_p%JI-O4vts_y5IomIJ&Z1Y!XWzulMTB1n5sWnT1jG?ikU*@UDJD@zEKdg65=0^6)&cYj3pWIqjqB97^RclVEM#BNbfEn?Nc@&j&<^{3qcI9i*0y=kZ8;cPA=MFTSBG&hF_KXWq{{JU*oUT7l++KN~FG`9YiCH5AO2_oEu9#vUxVlJTrnFauCB#Fwm%hV-o*us(xquh9&RpmUkDIb81CqsEb#~Y_B_q>DT8%c&W2@+Ox`e8i4cokIlH0p|vcMMm4bt3^FbqY5(MM3@?X2O88*Lp#8mOnIFP13EDcvcoqvD{vpBdUt!Q|rnp~C&hPZktwSK4D^{GY;jsUCXotC!R>#6gyaMOa&{#V08TW$K_Y*IIFQ2J%OwbiOjuc51V%I|B$|}UN3iPyCUKR!&UBe}k7WPStKxLV`wSUS!+BB>l?~KA5xCblmxnEn_u3>9PT-U;!GwBb7V12j+;dEAfla4yG$Hpi`8EO`I5jmwA(=hV(b~$i$<}mMs`MkKOdC1e*J*LU+g=rCNdKt7(>0mKtXC=-T3p=${BpZ189Oc$^IX57PeoTrVB4Vgkm(+DQU0ext&?^?is(C%eYsi5G*!>mB3~xr+scF$eeqL{|KJM0U;_jktfbDtu=S*M=L1BMpAT(92`X^?$qmqM;zMPkEIpsWIY*}rh_!<$Og4TX<R5U`5z{qEuBP7a5!de*wM0qQn`kkZ1pIAniW}jDGiAhAjH5I&p(3>L9e?=q^UDsm~4(*G~91O0DA4NU14Q%mw;_=v+Ns$+$H$1)GV|bzQMHy9q7TU#aa$8{Gy(`TnRc=TgG-NRYs7@9VU~l%>1W0amgR_gowVo=y*l^b$m@_0OebMJrJ>5@Gj!|#roK(pMm*U{;uoroRm1tO*2L{Y>|8n{RS{*i6g>)XXBg^NC>V}J!rb6tvlZrrVS<7bDoigf&i2qIMvFJVdcx|KyYmWZavt|S|5)tN=u_*b(yw)lk!ejFHS4l&K=soyj3(v^v6a)aw4L?&(Rkakmky0K)F)2VdeWEs5&=gahWAV9Drz%OcB*MoIW?>nS^r-8ZkDiu>_N2*~=_5||CQw$X;f7Bt8aI=D%atSYF~a=9949vfAvs(m!$Go<k_pt&-f+e-XNnY=zni=B{<2WSlFIH|rSzX#jw2y-H{ElQF)nn~`rwxG8vi0+t~eN23nP*`@+_2m8-BpgJIaf4_$B5q2SF4=$8|#|K4X28gCjK-y2;ft*l<?}<1k<3r?~!5;cS<xC5=`x3_7}uEj;b&ijNhRToNTJ>q29)%AE?n3Y%1tyPLF2J3BgL^-vf>PCRg9?9kHl^)-Hp3|-kcZv(qj%63<@5at>y42Df&?B!@EjzK8=t?<f59H9nvs;r&TFZQ~43>f@4$voDdl{#uq;>Np5fBBTkdc;C9MWGBZW@KC?sr$v+JHG{Pg74tf2E{>B^ZmV53|MXoSY>JETI`NSHi4SgI~f<38CF(r<R)EjGR-W*fkhgDTogl%DkZ$0S$-_^#S|>yO!<*zP?LIB-w0`hN6>rS6Kg$pXQW2AQAu*c%9J?H=4iT~+84?f#j-bPqIp0!rbpYv>Ur4x`PdSd(yX<~Ho)WJ46FwP;QF8t$2z7|hEZR&hf4ggJ;zn)1pLQ=)x$Eh03#SMTQ{6xTl7*YKp;RRIz!wR>ln{Eogqh%Kkw~Q7z@$_%p)r`Tm!!W-%0~Z5G;)lf|yjs<Lc?o_@$mE7#>Yfqzw=iCATr;$R9Suq1l!_o_U!tdGfrA1xOodcj(;N9)gM%nOz;n9ippaG1_dfK<LMwfMOCnYU7h9Am2`O7#B>DbP&MaD2#<Vd8l|1v~?&E_Pb5)3_pwS5DgT1@-p2GqSeo%sM4V^B3TfTcBO9wMZk7-33`!WvEnZayHTuQy2ns6_`Y0x_jH*J<lh!Ks3a050qj8C&l%}?Er1Lv4^?MDn-JIwI*d+{U}|H|)h{(LAwWv^k3cXbP~4vZBuAj9@QN)zPjS2zU;LEw-;ey#|9GGiL6WNwsjWsG1IKc~g5!;p%Tu}jYQxDLkzK4s6tJA(uA6~?(*Pc*l&w#s_x?c*{ucQpe;wt41B!68Y@*KC%y3#@;wl0;PSamkTK11fh6T3Z$wf$pYI$Hqk78ltj#IDWEdLQGIzcnRC7+i#l8Zk-Uud2Pwxs4i34?zl+yMd0z$K42>BD=|E75TGbZWE4s|YXJ5LDwJxT^)UGLpIIab)OF=na6g$0H0!)l$hAZo{*-4h1DKZ1kRF(Q*rh;51?NI0L_Qujrd*Kv7=hpJPa#MNorU(OS&Xy*B6g^iLE<z11HGp)1mgZv0|vpGAy8#8DgS4mu15NDc=0688-rufLqY>N&7zB#oU;1DlJQ0bOmHzaVVvna#{TP`#RVra)3!rXCpB4**ocL5Vd_U-9-^WWl6_4r8RtXXPRwFht#Ytiq5#gbygqMr6K5@$NCJLSZ5K;|=`vb~D>rB;YPg7}_U#7H7x8IDzVb^+X+WsMP90ud$$gi>|=gFgZGp7IT6U%UIreR->tmV0vbBDkrpuxFkie<B4SQ#b3y#I1NuZ>3o<pGc5w_+Z6#PJvmR0MqbX_h@Pw`x0|L<01)<Oa#P$2wOInR!6(uV!$&z2ZeT;GJk=zw<_D!EG|l$+xC}CUG@M-`?Ij>(SrxlsxALm3z6@w}eBH9pD{nO>@&d8ZZO28@6+D&jx@SNoB}{K+`H+~hwkj&qIly0>um#e2dzsQT!o?GDE)5styltgW@(hBqgIcNEmVfEJa_ykEi);B<V;gOo(w$uQmC7l4y^#^?vNZ1|!BXfWr;%0nq{R#igw;I)7@H;cmo>4L3I0CtzTXfRr)I`K2u0dqs79)5tWD*A0xZ;fxf*45ch91rxp%v<+oV9n1}n3NU_U_dPSZ{)Wgd5q1YydaZov!2k19*^on{RC>Xw<_3wZ5RpTSJ3an!DWrsr(^jqK1s7!b?PzZC-*8r#U55o-Iy5oP2^U8-%X#Ol%Ezn<(c-<nvyxd>kX&6EiDq+6Wu!7yS9NBWAkauBEu21?_l2pucRE|Ur@8Q0<d=eA9Kbt24(xU9BVp|uA!`eCbBnx~v9;aSpAIz!0OQzY9b)RNb_L?_~{LYezA1e*b0Oj^ar8V6I=R$}5#9^*yXd4ec8>3~^0bByO(QoG!kyY5o8y0#)az@kuiU<lZCG~hU{uT+s>9Srfq6VeYCt$!0EnxM5~;xNz=zUADmM9U<2)M)t!2ah=zu+Yr(SWxrfgu#}zvU#$DlOZtR;n3~F2jv#sThnQ}3Xrsk!0S(Sg8;Ayti24VbAw%hH27clq<e?1lRRbybLl7q+I1vq9oP13PcYMn*8=!r0e2SjuK^4k)W+m2W~BKHvA5iY(dd&;)%4DFytm?owJK^PZd)g%(-K<a^wYt~KRc~@*8{#Spo++^k!b3fck80NB}n4Jac3^?t$tj0cqUII$z4i$=wq8)!hfm-PkofAO)T$Dz?6Xe$Y2wfr&emPW2MN7(7`y;a3U#8QB~^aBW_D{T#t1~33!r1dM2c_1nWZ!aj$!?6%o2vqrH(3{Y6*+r%}(^t}zCdsb4z}HG#qkK3|3E3SQ;{K{a5Y=;?*GH>k4PKBMF+5_{@&|BdM@m0gTkwmVXq87D$;GObv5HTgjcDS*0@9%__Gq@N!`V@Hoky>Z(C$dSxWZE9`?8ZYt*;ZQCGJ7^WfrdTHwAj@NFN=G?@K?OiK-|oi>P#2dPohJbF9}e)zI2s@H8hvJf2^n9iq0YFoOgf!D_Qy&|{XC873xw@}!UjCF>jBknxtN6#CP(PZ7<r9m_Xj)NFlTsM{NfaG5E=|yQQfv5KEa{(wO+}qZTIT-MQD+$F}#D8Rl7de97g<4cDQ0?Uh(W^?54Xv5&gsK1n;BZ7~9XFQ}pZKa1?!HlpWA0uncuRZ&<R=tVdGz!vO}G#b%sZ-${F6m7o$;Er*a0k{XJLlZKnzdmF@bfXQVP8gIq01JakL=Tfug?_o8#DVdP55{slaOvHN4uz=HRjM<rQPnLZU(!JN9Ch<S3+awym;a5`YtvsO-$j@$H%C!H^&#$}I_xB-ja+%Zex<H$e2+`;4HHgc3<?npm33(-hEIFi;tNUKO$>m53hAAn9Shl-5UQ*<4Y|vj;&>d_A+#RB4cG#6~&T8J2*}Ou}-ck@7L&LyIN`SSiI5+&*$NltMHVgyaBLr%Glvg&8#!ksjEa@q@eF7sGUIlE4CN=XQ<6^h16+|v3*G=o{4=60@S9-TSVa^tT5fi&;C*sur`ko+I89?BY8z)@njSi=Bkvw^*vIzOrwc^C;?}pyD$r);0k&>%1OD2$vximZWo2H6`D_315t0dt-j6VkeItVH0{Vv(jbCOdtG}=Gy8|H;#Z5k7{NH=7X^qbQ|piy3-fjvvDBfeO;DsgAO4nBddzePY|$C=}yH@67}-9{ALhmnKv8feXwxss1H$<Ap<vDk1ZlQ#ewBK5??aSOCGzH~EG<}FbNE}!42OcFdDF%Ze1Y-hejWy+HafmCx!bCAaHSq4_ybPe>Dr9=(VLfCW#yyrNGI2_ZBOn40Xqp*J)vc_k{g8c4YSnjZDfj4A<%-3j!R0}N!@~OA=1UCuWl-D9zCVMqh8@34ka?j`GF`gdn3HeVMlmTD>MO?szgAE#b3`0j5c>NQw<X{3U-pck-EXrp;M|rngcr^Va7(=Y5$EAib#jjhVU>cwYVeD=+XsJ-<kje-`h+%W*tR<qX4(2|hdahRSV+G<mfwqmhYCK(?(Qsuc;|V%m^n`Z8X&b8#xYe*HV4(O!YT0wNB5X^gknmEp7vb3|vrId8lxq~GAApj5W!&E7=x8%ag07UIcn@2@Od<kwvF#C6I9PKKJY5y*kMbrgGnOT)Nr40URmcRFfbYx1aeB7R2<h<P2F!j1**SXcrrt8hGO}q9k(FajK4dvQR+8Fm=gt9?w?K?hIB-^*oNdvFVdlj6JoaG&JcHVzRk?;?9hbNBxSK3Zo#Sh}&wj)Y?zdF62VW+)*-k^Kd<Z%ZiHS@PY~@f~%+F5J1!)Deq|yuYH|oUYMN9B}Vd!g6JKBqh>!Sf3gU^lgLNh~m8RZ?}GM453gA^JJjgt;aMIVZexx0Ft$||ai6DD5n)l=*ktRh=8L9N?1{04mtm&cF1OU(`ooS^8-*>j9AFb*L{*C*V>iJuP!u*B?65;?)COwzZvqZ9VLlsT7(1N1L~a~y{@u7m*lY)NXF<IbQ<4Pd-2RK=i~NDQUs1ZKRBYzjsgV#T;1&jn<I;}dSA*I`*%jdk%VUHuzcFxD>}pudaKTS5diQa)xFR^t?Cx{;_bMdib8kviD)Fbb!eO5TKSh$0RXOvh85*a<J~{`D2T1{-jkab7YBT+~E{-QQoQ0sFs8r#!3IlMLu;!ZsLt+7oV&RzV~bqrKmLFn_q6ZNujVri(n4#8W}LT4bvTKQ|Fns?S8%epESK_oGcuMDm+O;q=Ei%&-7W*wYVifP`Ivtm^FM3HIrJyEuf1tVh)%eqIkHIhCWmfWj%?DldEw1LGM~?uRus7jH}r5V75zJ-u3*$m7@a$BxZSFq>L;zeO@Wirk9<=CUTpW#DZ80|R9Ouu(8I@w9w8BlW66JatKqdDdee8AlKt3-v&T5@L-kJdc5stkYfSy`ecF4e-`lO9ev4FGnxoqp+(s`b7;RHCC4zJ6Mi>kg?I4dFwp@jr`dA`B~k<U>G5AL<o<<Gjz`!wSFKYa5>0Ik^QI+wWbhJZ(~Zlk_&YzCsv=FT@}KnP^Iv$6xn1~v(GfoWCoRlPPq3o-7Dyp_YKC<s<+vs3;D1x-*_hSdMm+em-Oa~QtVTn3TSCo#aZ6E5Tev9!5^1h_J&EpK@_+ag~aw8hwr&H!wz;^IF{0AdQU`~^*b~HLdRojlf9ogt%1x}KB31MlHfO9NGgXE9;iGgd!EJS$PXMk_X^E3ABb-1?Mq^$Cy1=IIluObnMm$A!tldE-SWi`ou*#|#<B304jc#wefu)Q>IsTl1uiwYB|{@GyCdQP$nhe)xn(U?`m)pFsNf8MN5G=mIL9CwX1pK8=jYV`A%YW_Pj|ru6)8Eadj6BA?mBTX7z1L3@(2wr%W_6x+_<@pGIzEl3W@Sa%)E;sA>J@c5abG5_vyV6DA(^uu_$>iB|Prw%}6xeAU8qu1t1$4mk(fGY9xKC?^W&lm_`fTF`rjLH*2ArQ^a5lWWj4pf2K9F$_80fa0P}w71c4tQrEO4dSA*pqqaLuzcjGw%I3?bk82mDpXecdNpC6UH<V0Jj(L<=dh4H!gDoWy0`3lgYPxO?VF50~NhnhrYHr7*Pbr7A5H)fc^B}BApM)CdsdG*}-V2gZH#xI0Z@*vr>2O8V*rm?Wcj|UlrsJ}DlK}*f1+UhORTlkWy?}fSjolAwHpJrnqtz7smMH#Mrj)g8sZbg8q4v)Z97XMMeQ)DldGkPh{%|Fi$LfxobVK)DCnQU;HU|x#Yk7<EL!g<9(*!RdV|fc)`7Y4&P6SI~!6x&yEiJkG$WYF>ZJ+ix1u3R%^PVa*r+C2I&LKSn6G*8M14UtS1%%kP;2+M|&he_mrEWr<cP>86a^1C0+;(sCe*y7FFt9zMDxt^h(5N!SY&*rD##J~2j96p>JVYAdJ&3bo1)Q*I;Ngj0<LCUbG?VCs|5~Qs7|S^-n?VOhbb72S7F<>_8x)~=S!@iuhBu8?`r2?Gs1r@u5Xu==qdN!{K}E4Lhi6B<mn;Pu>4@gO)b<lzqBeK|*dp^p2JLx>i`LFxqyaifG6!_^mZ9}`cE&tCZuQ`{p%$<WU?gj)^t{DzO1Yzh0&QcgvumE|ZlG!&<)SsR$j7{TQ`g*+UPRf6F5sU%-2OZMnci24*cFWD>_ANKh7Wp{iQbsk&V8mPoQp#Nr3~p~-jQ)5B~JyNSY(lKjDX{o`<fQLSjc-W#T!`$2?qosAF0sU(%s;B$Uel9HdW+c064zz8MX@6EiTo0p-{Al#~qIYHIaHacq`yTW9oM!W2B5~Z>kE1A|adH@}{#oM0W|Vl9<lcSdV$`yJ8PNz3u6c;k#~kf6o1@pnJy`$G&qN*I#7^>rgv|%z)_$Z2TVZV(4HatTcEgsKd&liY)JAofMf4$It+F@H*CpEG%$cQNd?35PDH>ffgTmhGVjsjVplOLQpv^1rCH(;H#TNEuN;@;iO?KxhRGoy+NuMK#Xg$jR|pnT2B?YCdEKXnWZlYxV4!Z;Rqg3X!vD}LZOQLUMb_oNu;5;+vj8|si8xn?n*#FNc3pOfd9$ZKZ%qy&1^1GV1b51dh{UYQ}p@4IwXG8dV0}|er92WH_gli8f(xE*J;gZqU26Bg;44ik<i;6h(|n9XCs$<iRIO}=8P~oi$Y#4bhs1gkNt5GSl6L%w$cN2NbW~qQhx~ei1vf?*i@yJ(xK;OAur@CSi;SzejUSM&11F;Q<5#twxjzg@rt@7!>SqJ3#Esy5ERY1(}{uJ5S$EcBmAf?{aT+rqXkOy_6=L}IHSv2wPXA*20>wRfBnvwnBGdsLoBP?<ZMtOCrEa6$BG_~Kd?CVIJu%^kkE=zBq<bb9O(U&yzN3CYjgVPBOlrxH|piV(E#7D$De!MRaFQRSiyvWpq#MT+SJtrH(Vy@!4zxGc{XlVw#%p36ej=-5bO_3KuNuNJPDW{yzYI>8sn9Kd||bScT#MV?D6vbb|+g+pgMEY0_3fK_`gU6@&panBxRV!XF+`qp1JZ?z+eC+dA8Qk1Da8a0}+j&bp@%Ssku=)-6+Wk6jC8y-{Cl5-Mg(^Gu2c-1@$NdpishJw^z&LDD&}K#FZq8AAPPEJFq>V(;;c;ERNW`u$pmP?-oHl`ia0epN{*#u$bTtkkeNzC`51`MH7rf;*HuAM>iV5C^}jRl^IKKl#n)ngPNBD*VwVB+OBh-di(D39j;&-Z3&S`>F~RqO1<upBiH*Pj*n5B!5LI#V^NneZ+M>5X7D&oGpdWe>KgWl6I!FFcyrj9<IgA)IZLgRsik9QtaGI9h16i;#Fz@M6W)RVc3426Q&AFwJY;s<sd$?z?<7gKWTcc>+Q&CMPk1Z|WMTzSsX0IDX(3|zB%gS*;BTY`EKqJKL%)aAg84RN%7hD_?WaRJVr)yXT-`hZnr-?NarLlXj~B#|orG4C-sMVI;F~7b8V{>K;RR6!0zvp89J?UjE_64jnB}WLQ0)$?CWu&p%rm@+^4Fk=TLXKlOMM6@ViKo|(v^$Qsl$>!Y*;KHLtuPkQ`rc_cS;y7{3cVdmmU(a?4XrP*HkL-vtdq7-Euo|Twka&xRip7qz+Hr)Ylj_IO!oC1^=rv_lM!tg^3$Geu}J7jLk6h)Hn#e{HOXL0a7p_h8f3hz3I8OqHQa<^lcG92#Cbb5uwU%PLDUxwH+F;ITNM0{1Ee_j8^A?nojfe%if6RR2-SE64zMLBltoKQ_47DfnoEV#|`cDU<=)zV9VJDM!bQ&yL8(Hv<8BL7y@-XXIRHhp;Ljm0^>1|JcI=<zH-=>?bNvZJ;H^#DCaBj6X2l}d-vs9c0E9@$K4(epbBrw7(hTF?}~$hq(QOkS&<S&m{8^!SC<HM<rJ`x@<F!=UHi)*0eV{Xr2p}D(MCcw#p5-MaR@2hxYe7*5lT{hO470X^?G+8Xcq{ZlV6TR+!2*&UKEYzh?Kr=3r4mM?|1NC0*Y8ANGVN870#GtWfEq}Ivk~euk+(2kMR{6*JjRYmQQ;#V3l4epk+^|nCiaFR~@VY)AN&B0}Z^UDT75YYrx$1w<U`2y+9?dRyGY$JoERZK8CA2IMtt2b<E_(FcL%Jm?_c#H|w>E%prr<l48X<M%pSO&VX8u33FoXh}r<legNL7fOPC17i}@AbW+)3HWoo;64BQY)&u_=I60TgZSTRfD4rLoJC%66(v#yr4cdAIhyYq#07ohH-BPi}4QT>Gc`hv4o}x6NK5Ll*y_0KeAf8Z6!0l3=e6!I2ou=i@67t0hhb1bPIf{t2N3W7yT;dNG&cPUn%ug^+DA@zhAGQkac@`-|QZ|mzSKOUdHdY#`Wo`-1C_kvXD@RtrfnqmkaHHGJc`;HvU4=+=!G>U`ilJQ{QO-I!s$ZNewDJe84H9F@FH83vY^gjvXv+E8p>YwfHX;|DA&jPa47uYi0&q+aYjXSEc;VNiC8HEXiVSEF@(`Dm!H6A4%nTfam|m8I29f_Y)<6I8?&bX_*i@w#$-v;VEsdSZqW{Z!w@-wqhQ!pfSXpYu9Ay-Xx`w~Sqt2WdDE?5fV&uahGEYVFrqejZK#MB=qNq7y1?64CLSiV6x`0880s%*uc~^v>bX|q6kyH+F0VT`Q=9CLVTTLAybhNcTYSf6dd>QmcFhF3`?0A+-MvZMyOllbiURi!M3&XDcs{4EbVpFmy-ujrtZlZHyZaGt>JT&C0)b^$|$-TyondRi)Vgz(vHN~*zTH6{|X>IoDmk}`v_7(S<qJm)G5YsITjdMzRZO|x~3h?DIdp!9{mD*Xi`1o!6Z;c&r#AkXW&V^g{%gLX-ad&V=zcIu#i65^hy??_;%P5L1km`s{1`|t;CI&X)QS@~}@WPo1Nl`org$9BjUcHMwwj#Y;ABN#t7QkovvXEW4?7~a9wh}(qZmNf_w*zTd*75eI9J637&##Vgr$_v>GK|&PuD{Ig1tZ2<Au9|2oK22)<wf&dgZ9?<t4#slKL~xN4(~{tm^U-<qZf)AU1A>9*rL{g5dD5f!-<5^4s|b49~*XA)u0CqRz5&wI*40lP`ZL@y9}P_F&B+F<bk?^Nv~yJ7X)GMxN&bVg^*T;(MOD_T>t*tl2Ao5L}5HAD6EvZJj&L^#A=Mg`Woc;;5hp#r1|y5pIfcMiG=b3c>NItA<ngJK|5zKDBZCBV0Jy=4qZJC2(WjSD>vXY!f6FnPC?}NltH2b82F`%A5{=8aqX<^itjzV&pDCYo)w^?9vSsO6{e)_CtBo`MIy5VLN#<JEvzzf+P_HoWxV7iX5N427G$1;$GPfWhc~c6u!6rJ_s--`3{^5P%3SDFb1j)r=-$d^^#q1{n*Zu0;~PP6YPLx6kdfD4m=o9%Jn*7Ts7_OfUsKx_Z1pP4ro|mZj|fvn5QU1ag+-{oc1FVbKG;XC76ry{tNVpr@oo+Yj?SvQWjnI24^X%`y^b%+wGJ>EXq0oG0G9aI&)SSax)<1lRjaT8uqkGz!#Y&DOi=hDiPtvN@+o&y6$kB3#c<5rLaO9b-tK?1?HYOzD-JY*y+CF)VsQ#OIPIC;VA<}w56WguYYdI*Ya+sL90SxbccZrC^GrJ`;3}n+xQ<tLEkPQ*8-}0zlZw3@6#3DijIk!JSFb$=N@JR~ag6G0IpiuT4O{So>nRR)#0vgpnTd21CQ(BQEC$8oUfWWYNANGanf>;_l0Ls%+%6kbN4fI_+U^}~CO%#H!-6o58z@|`QB+_#uJv=pMg#bHAXId;x8Pu;#T4GHl`(8;BiX>e$nGlRu1OenyCE~x5JZ4<&;8_qj~g&e`Tw8Hg~*8o?~=ZiO5}uB@F{ZZZdKO<JR)bO;wJi1e$v<NK<q~uk0NE;33_Mxg|hl)ED2Sc)d$aIB|4mtTgC4}^GaoV`W?Imb8$Bt7FbE*v9*&-(7hWKYb$watoK9M!+KakxJM5`ksw0@|LEe=M7rVSB6}kFF~ZSF$-Z&lMxhXWipJH#Kk14hCc7Bt))&xrC)`K`6$qD3ko|l%+kPXRQy5wL<Pag^M4@0&8NcNgm`IpX<jMHqeuO1*;|MMqNjw&S17Uw}z5{W2p$C9`USf08v++R^gfS9|D1H5YHr(Uek1a9<U-D|z<5MqPyox`(5!NL(#X0(1uL4cn30@e(6RC5ZUby#H-HTkzV1jN|ls%pE?!W=5Q%e9e09FA7U>Ew8B_x2o@TI$|JRmEIC?^2_{I}y*KZl1)m~pEQmG1eY&bq+Cs2o0cL}ebMFkU`-w?8A4)N%s*+=HOyzKW<+HN8W3Qt!SCwmC1R^_B<bKv*oZQ=>C)nYqK7CLE0=@$kdO3>hWYImT?4<T?rI8GFL><G{a`_{A;x__TIEKwP@IC2cfCGx4JW9ZTvEMl76~K)sH#g}Kok=(@w`CP4jx9?avV`XlD!Mpe!6mL1xyE!TRnbx1^v*KCv@seDu=%b6q$$|2Z@!PW$zNa<k({~p?K0~RtnCMbl@4o!&o<1rWbKGNB=Ljxwv<T(`ha0L-_z%ydsPmmFEJQdWZYsYZouyYuQc?{NFgsRzqQ5!`TBZFbr*ouoVvkct)Pa_%qaHKzf>Y|Zo2tDvR(&tAEG0$57V>hP(O9dBN`O8)YG8!IRl8gAWwpK2zm_4Jy1{>~t+wY29gvQQ-5Qy-)KtCa3imrvV3BekSi~fAY+mRVF7TLn%G8c&d4&qFY*D}eysf%6&Tx)20y31uP8AzAAZgJ~(kaU#MI7X$@KUR#*dpgHXNa7%<G<N(O9)Q-c<_iM((j>;(3POr+NTbZRS(8}rU*Jww8H$;qyD(@@e8^c~uGxtmz_4{dYq<hhU2#@3s~Pxlh1O7TbmpX2uElq3SSTKvF`NR5m0fD)F%A(aE6F9?LNREix`WMkOdPsqf~~TY)H~4G<Ms)H7yb91U6%O2uP<g)vDyj9m9+6AT`L}lwTG7#QmaCeC8g{c)>Q9#BhKsukj*K;+&3_KO4G9C{_+_9Pm21qVId1BflF>+jq@EgHUCE};q&V(bQelYn(&w(mEU%1M|K|TkEYvPk;P)O1+W?)XRh7lYT@(O)L-7(6D(j!)3TVBF1p#8nI+Z=FqOrgkU=(FeUdxY5%NOg2#I>Na4a-qMcGHn-4qC}oOw|vzD#J5R0Iwlv~xfIb`#ibK}yo{=rWn9!rIEJ%zmsEROeXfG|Hb1B4<i8I5(NN;k$w(PK$3xY#Ig6_Nea(y(^|zXR4*yhBM9j-Lt<~lW4HI0+}ZK!@*$z1^K5ui+EBaqU)w-gj)VzkKvj-<{mcHkVV1YY*+nWn*@_%A!H8#p@7ohhmgLx)<<!@8fR8FEI%Ur!x~kPD<Cmm?tyHgq)7(iz#rhIk_|z1tjo)Oe@|O!mj9gvPM|6u4t`68=M)T~EXXtu%5HR~@gkiMP^VPR)|%Nyt&b*gdO1lJxsdh{p3=JLCga1?VsC$Lk?_O#{QWUH5ZH|Ip5nc&ZuP_@i#d6_mrsLg1iEzzwz#dL*b9b>`Gaw*6oI>-NVdHI#aiGjo-b(G2fr`HS^B{za7t@|Gb<RmkiFAoj~{x%dtKmUSo2{h<!2stC`9v+INWIViwu#U0IeJ~nh_voZPxt$qlwxtv5mK@MXG+Ax@KfA6Jyd_8{5011tgfcDv;LJlJSoRvu$64DaX=lC&+6jzyi=Meuwj2Zq}QXugzxiF%kgt-;mp)+FjGTA-X?s6}Sc9J*v1EVO^|2N7!BpHhR)^ac=Zogq*q0Ued5O7uKehsj$$R)Liisp0i0ICvRP)P2Pe{*0MFeApzq3@$12<U1^}g)<bKq&{_jP&b=AgvTz*E)tFt0$0ipcY5{42?<D&E`HQb_{KkSB`~scR<<yA^P1c<pG?>x+BiwcdHM&k+rWqt%X792y`~;Po7BN;22|VOQ4fyn3G47bmGj(aC3<*mBT{+HAGZNnKgQq2P%!}enNWzfDh?q9bs%#4}t&|}ICXds*ckqGogjY>URkMK~<3%uto1<MhO{A3@5s?hAd8I2AiW{Y%2G3)s`nyCxDVHX$dN-Er{B@7XIgvN|9p(VYx~MY&IqC*k>>xtBKdc=HRoy3&6F46fM3nRwDVHWA11@DoVvg6dyP1x=013lV`CI5k0NH*>CXfV0q;siLh8sjqGL^j7E#xI!q7>gDC0Z97unTXQNK=E*&Zn8>l|Ky7O#oP^KjD|Ic_B?e*sS)+>3&vA%%1Uc{iZHrzW!LRcPrPl$6rJVJ@I0UQr}%SOymUi%Irh!@>r#%!^OrW&5BlA*-HN?Mg^%A<|9P=2oIs(a`<;tWaIm+qa-Q(or7cJkK0zuu7_j=@BV&g`72y4<R|5on@oosb_!FY$FsY73bQ+hc{Qaxg}CO@bc8El^nbHR-Q}H3*473#mgkl)ZP+A*Og>c1hdFa+XfFtDJ&a8N`1Bwk$);dPsGV1Vo+GR@4n{5qd8o<W$?_M|7A0zMbqj*qW7b&SX_<HX#n9JUiVTezh)zywB#MeM3_GGbm^O1r6vLoKy#9b`lnyRb5l4%fQuVu0iEKiZ(ufGMJ|a(KAb6e6hU8+H2!vXfguMW2Fr=$sxdgpLaPm2g;3cL&ym{n;DgRcaebi?ZD%**tLB`<!v>IG1M1y)!lw@E=GjL_;DR?hl^n*&*|1{P)#=LzgwBe)6qR*<4L7bw1+V$9XW2)s457zjr_0a^TN*7g}NpG^^%ZS9J`wZ@}mKPZBAIb*GWI6&vF#^{?4Sc~(3t!IJBMsAL>#dmCRop2Q{6n}wx6c<zU16(4uQ<JzZew6ftT8>Z{@5Ml?wdTz$}9^yE+Ard5J{veTWM|&vyOA<Pu3Y&7rV`93FcF^J7dn98pHxggR%WsvK7z6o(9_KsGnbyZJzW5_H0y)+?(kNq9zA5R<y8-a0g+YQRrqc^H)g^5SFt!(^m3l2IQkxqPiyGgc_?=UVUQZYgPwn>ytpj&|sEmkucM2u`yBra1v^o-JD)P>%-O%4Cpt3&2r+6-{8$HoZ()no4KQ$hR`nx2W3lwc#(%Ru+>@nNK`rrh)ipK72uD7PU-Q0=LpZoG0@{Q{Z?}7$V!1}zzJJt2(_@Bo~$4Prf<2ot&ZmyXF`*r<Yf?LmJIyJ0lKe<A1uHMO&h@B&r{!d_xWjrLFTm&RcQ4-2S9BjT3V8n$QG%ih6YWpt0-V73PAAz%>e)cks_jSQ)T)dW6I#ZM|Vul=0Zf_yf@~-o6k<tz4y)^^nV{6d?SkF%0z*jshFv80<f9zT)wEuB)xTq2~y%VtD9w`h$s#RfW;feb2=D+JzGRf!g22(t>NQia(Z)7mx4p5H6YMQWSSKWn1zQ^#~1lET$WG1$m@3Ddq4P~i~U^g?=I|S`0v5j58Ha&eK&G)?;CEr!`;|YE=vjhxhG|0Xz5md)97S`m}hYDSHU0llhLu`eNf8(_}G1XuI0lR6TDxhp_A~zPjD`}dnw%)oO{?_0mdiYo%HxFIw;@243DexF*7(kH*6zAl^T(%tHN+gr&P8;1Vp4FL_s*s)&$Y6fDC*VSclWv#AGAcxCl{HjIE^e0>H*?Yp{;rhk-JIE<&BpRjFLfm@);y;9#Z{MO|C=Vx-B}BzZvS=r!5JJe?2qTzYvr^kQA|;Mu8oL|URI2v(VL)0m~H!Kx5NX{ee2Hgj%dOy4eSahnu--!mliK}De4q7*eL%}JWzP_;~z1`SFxV{)d4;&=dfMjMF(>&blz#*|nb52SpySSp~Ufz=u)2OjonRWm|-4a(c5<-(TRr7hJ*fPkr{(s~Go2{Ogv^YW2Yra2?{NA-b3f>Fn0DtV(sRmR9{P*7eG#=JkFaS`_WhtfHL%!I_gw+!9Bm9gQ3d)@Xw=OFxuv53e_SoTU6opkwp6A(NkI0}cz26!E_91|iK7#yWp=U<2mnxOy{8^hi}jeMdLz=VRNZ2~cA3MLEY5unl&GjUK(5fKjz5e!qK+6bZ|1`?pMs7^9E?00Wvzl%;jyB8mX{P_9#YZ#-9P`caacL)2Se7}-i!uSuDUzGe%K6kIV_dA8&%`xwDv;X_(|M>Cxw%@p5kIni0UEF`q&!1#|yssa-!U!EY3Ew;XZp;17!4_rnKPMSR_*(P^-MI+aV}DzRQXB4fZ(R3Xj**{hMD7NaH!@sh_qG+4@Z<9H_S%CYdg}LWhQxIyhlmCTO#@pL%bS;Z=}30lsxBL`8&>lHqnPP-N!il5!RY7!eOP3(e%tJ4N~COlUff2@M_ZVKL^>H0)P-6&8@5ORCdHmB=~7il8#~*2luD(FI?(NM`};xn&pk35kgzy_VBtW6MZXxIpU3z9En)X_DAoJ9xUwIri?5~Q_acl8_VeLjQwLU8K-Ck#U;ySQPfF=sA+^PHmwiT-H-?QV6J2~WllJus9Q5S@KX~fxT!s1dD87>vT{K_+Fa4v{(X6QBO2uTF5HLP&XU9iks){sJRN6=>Ni!)^Q&sYiU=3WWV92x)rHxD`h|@!;;(JgyX(kj1j7)|E%u*qSZX5vt^&lZ_WHhLb1ct_eF`evE@3LKZbT~R%^ahRz&BSV8L>O?+A<A4A>x;*_uw3f}MVl8(C{`ILA&9TQJ%%A71qEEtI_7_H@AKIQav<mayg$a~bqLwb?ia#u*8IDF&9FHG;d9TYBiS)1y7l<(E_pro-q05^-pu^2U50|<{ljW_W4ps(KG!8L{t#d6d2T;CcE8Lo<GmeMLqvA{3Z7*7iN4Wa{sVlOd3eY$^gNU4htD<hTkyDZhRsfanY;~!TDo5M&KmcB{d4Rx(m9iHy&V=EL6SQSL;v1R{%78UT+4_50Q)Uq;$|`*cX=~M-{=$+6blp!yWRdEA#v^>JKF)tx33o>I&2Jviin8NL`-ye|9xTzI*jc2F=XbCZ!fQf0nGyg1Icp=2?@Ib7ts(bS0f>L>mVU{x3C!rjb=iDKm-KDgC+x^amYj{fY4+f5J=WxVnKn15eVOipmBKH9uE=ZxgL**33ZEI8am2B8OT(V$=q&J0s?J7I~C|p2i-YAp&ESyGqbQjK!Rd{F>_F`cxYJgrh-Y8KBlQ91Qj6}BAs~wsn99X$p~E&962OO=xQSh1Bo<Cq*41gshR}5H!nsxZ?07~q_K53r+fpaPrd1NS*(|WOI>zma5k~=bzRqM`j>;%g|qR#D!){&)<z@uoo(#nq4cMMV+R~?U}YweSYaoVYD5E3KoHbvF+`ry>`VxlJlr8P3^vK|keE&ypb-s_g2}**r>bX;c(@`G0`ln%P(VaPMM6R}1f+p@CK4m}i(!46lI{I%7W@6}xQ(qkGS<3Lb>(|dQ7Y~25@MA?&`R>&sFPdNWPu9lB+P4fuBw7qNh0C1(V;O>)>ifJcpFtiMx2&;Kuafum6l(zWuo0E751uG5>3}_!@6TNFHW|3si@heDYkAbK^6|#cU&gZi#hL=>cH~@^PU}S?!0V&EFpLMOOKKx2jlQaASsDb;kJyX#o=sPB`qoA1}myWZ8Yb{h_eYHXb<%wFV%Wd9?@%KZfr;*hn6GjFbGlSJnMXP;zfP##?IfAbw{4MQ!YZ?r6wKzl(EQMVasCrtd35%reZU5+PvH_CUfgjsjzfj`J(EYVtp0D+{f#>R$D-&Sp#`d63SNBbx9a=RmNOb6ao5e0&!i=@wulFikVK>WWqy~VJ7ONOtpY1nG{ExowNl|+Du{kVND1lb7SSN>k3VDgd#amuJJ5U7&Qu%mZ)_0I!+=20tF<~VHhMH5r{-0fiw-HERBBTLW|MIP=k~JDHc%?DZ??EVFm#L1OqZ60|^5HiZmx?|7t)n3z&k_L@K9{c&;{%xGRSYC-*eI>D0RPVTOATz@GUhp@zbI{FXEkzy@h#wo67IY3gUbxc~f>5zTDOxq|GiB1Nf+*9B0d5QlC7fp2OmJ+_u$*+fM`^(e<r3VP3GGRk@F$D+0$=fN1t5?COK`2vlc{>CV-a6w8RicS#_=R?x!Y?X2x7hbdw64>#)xManAGqG&`y<Cr$RP+)i{6OPF?=$9!hLmH6PR{HsTruxaH2%7bLfT`;?UB4{5(a9)Ea;qanPN&l2r(ybrQMDxG+PjvDj0h`^_vLNr8maV$(KeJDi*oEi+*^Kp<>5PGNUlzG+;h+AV!x-X0_3zN(?crWm~HRJOYb9k#FGKK*8REyXCe#OIhifXZ8wwG+c(N%o}zvOiet(5o`f&n6yevJqC}HpobtYElR>AazZaa?KcdVfpV++$(8-l+)pW{i6_pXG<CukvN;VJQEWWl64)kk`7&8Amb;iyoV19kDk_e2%SohJt&i#F2x_c6HrN1MGS%2*wwGeRrId_cc}-G2T&1x){OTf#m^anyd+V(a^T9#~0%s&JIf%VoDFoIsQ_<XUrps@t;vmRN!pwD2kti_2(BvO#fw*GmqX1Et8$8u6&1~uKR(&sztTaIbQ7XUPV)f8_*$h!WKxZYPOZ3k8mAwie%@%KdE0PMA6hp(U%GowGKt-c6kS#Gi6LNLpPn4VZk<@rmo`!32QTF95M^OK1OF5k-La!t%+3y79=BszBK;xe}9%z&xWR21zE1rk`OyI*BGXkLAf}iazj#C!Pj|gltshIZo?<1kms@{g9qwc)2yb(VEaloD+0n<cgkl;@?dnydSkQj@gQ+9E#@<LDfp~Mf<WH#Zo8XG|8{|X<XKm$08>!PglOY4DZSbe%IYjV3_p7AfbWhUu}_C^V{vR6Fud9A9fsrgz*Qw1vIfw5HM&+GJypCR@aiWY}Q;;Z`ES5m)n(g*>OOaO3XRMfG>o<iwomLA4*1!pneX<Y|T)*ZSK7z6TiA1zev$-ZQC$L{zG7nJp>R18EHYO^s?nLf<H!0}It$;=5c9X3qKLZlXml0S{nUP7Qi<`x1BPJ?cs2QAYNK<vClT(JVx+8GMnRSx8a%A%}hMFrhAI!R)alskmf6VYqb)sXx}Hqxkahe%_gzzCInhJx&ZD@P#&kFdWL6cV`3B`h4l*}*?xZdaW;+t=JPaEW*FuA3<bVG+EYv{%BAMJtywYi!#V*63z#kg}&DP=2d(KvmNUKIl<d=xh?ZMO^#|V{5Y6Wr)ndD4@YfBLDC4LM`YhL!Ln9|EJv<KPx4wKS=1`UaxTD9}N$odjFp^AN<#IXws<X71yS-V02xnwB4q=Vtx`qiP3YYz}|Mk6mTpth&YQO4X|pyd3^$FdiAjAsbO3}1o$B1WrYN_{Ko`_r`To~P!T-}Xl79=z3hirs?~e|H>}4}n)>%AYW$&r_;MZ<aHul{TmFMmQ=}xw19A}q06(svW7Q=mr%}zjs5;7wn2Iz;|Eiv`7Zfzc{zbfqe}^(KOah%)-IIK(kOsly@Rjwtbi+lwVVe?aba9P+!$3u+uf{h(>$s>VK|ED}2&3M>_@EZX30gmT13$guLR3wb0ZrR0_8irQeJ*`%^@#iR;>vDPOr_)ec!{V-eq+Q@mksHts$QNMn1apZ0>LFn6r^-oA!j45NDna7_?V7yB=Hy72%|DNN1P;xU3OKc7*BDoY#MfDBFvt6uSfY8U}dxET^F)l`iVg~;)Wy%pF@G-w1J6#k-`&Dqv8aKB>Eg~4@vqk0|LD0en$Q~>7zEw93{X~m3NH5WF!YZ8NbK-*ZEot_QP62A#p!0k|#)hGdl8v<a2)u4o1n^jpUbGo%4{KfiRr9_t0nYvvQMEL$Fkx{4gGSa#1*NP-E7jTwI(k7@hl`)<=a*2!O7F>w_9Ds`LHOWb4P`GwEfEkz;aY%YnAc$yX-g;AuG<G4e4AU+sxJlJdL?)tv9LE_~~$NB9a8NCN|_+Gt~?fwoL(E&GK*1S)D2ACT~ONWPeZStWs0iLrEiluU=vaAtb@SPFMzrG&_{3#F5!$8`gkvrNGefvo$}GAy8h-`J<%LoA&BV@c7n6-<QAC~>&P(@*N7#4A%ub?Hxljh@c&8Yyt%F46lMOV~~?!?_9gJ0YWd`J^wtn&A<d4mIQDRw~8SS^~f}a|U(BZn~5{lFwjKp)pPI&^KwYlzI0Ksm+4$0BS|YMd(d8^sEo7Z1G(-0KJH1J@t({6}_c*W1fPt+7VXPfsw3UX&J2krq->Q_Ff`w?y3;@I5^EJuqk$@PAV~79)y9ZRHCWHu4h-GQas)&N`@|1ImKn1q{tP`P0HO}$8-F)qBFLqZ^2BA(?qi#Ev-<N5GSQm#kckfKERCGG!pg2HvNpj$LCZ^#%o)@A5x=NQ9c2MFeh8UL3JH&3c)3Us2#iLRdYZHW$%>ztr&W$@C?Mame0rX?Zit#Pbb51048e)aKVexi=#CktsR~m9@m2Ia!!-%iSgkV5(5ClQRkEvJV-AMs}I<nlXH1&74W6~{ua!d;r{)=8J?w^HZM{4-j)cyopopHW3{9~`yn5+SDY0*)iDZwfA%MOQ!ALK(sM*6Vc9aX=XJPc@z-u!U}@EspB+Pq2tD>CwnG5h7e#EElzlHG(K|SKaIkLJ0eI_0fZ!^OQDoqHJdg)to<4*%^PvQ@jjv(h5uzDJ3BodHRx^}+4`qRRwPnKaPApz@zAyqM4vZDxJp30S`{4?*DTAi^Kx+h1I#5QDd@xWO<O~$9?wLAb=ys$wvhHqCxr7>@-LA(V(NfT3C=E`DkMmO+$2zS>M6sZ{dxO|hIiFJu-%4hp7*~<&-COYjD4SSs)_X)%`zzNF3JL9x3W0ui?M|JH4U1Z_i#Rbd!1!l?@pwRf6eh^n3Uc4xN&KgR>a9Pj_4X-p?xPvKa_rs(L>;>r+G)&69RacS)`#-RsT;;;ZKAqaD@`)_zkIdfCq!zhMzy@SA+zu!QERM<Q`kQl3E-pYNh-BJuZ&-|Vr(QY@ns%}gl9?PT;}*?^f?py%Y5CLyh$<U_p$Z+kr1Ur2i+8ra_4lD0Xk*+8usF(Xag)r^(V;x7D=Q$X3wYK0s&Gh%Xp@h>B)E!_02L3AZ@Ad?QTI4PEb$DFg|7G(B|2h5!eW4V(SbD*li4P92lLY#m~@5n1DlQ=rodQuN=Dlf(TD&99Nrm9VD>7Dno63BwwM%fId?7ft2IywizAdPiA+YK)qciL8-bZKGiXn6_>#Zw?(o5A|CP-BFrmo=LGIJU8YMkB};$3s#W`7(lpU??zS!6r__xHOF)q19u5#2<zNn0t*HKwc75beVZ2i|9`{1##LY{{^X_Jl+xY)V6+?U!Ef1pk5aBRBLZ4^X0oT?ADI0c7oV6AFcl2%8f%6mGaM8`iYGrdAgM9$v4IPP$(7b?WrXI8T*4_U;r<<R)ZTxE!FRV1S>X10eY7i9dk3dCVzGM?yYU*pT#C^f8(!5f;ssB@@U(JNyUe!MZJ3ezP6FIaqh0<uDGH=l#&u27ITQx*LR<XjCM#w?5V$Q}wiSg-4^;Xw{+2K_5fCwAFJ?gnc82z~XDS!qge0!5xFUu@ROOnlze6`EF$rnG(xRA%6;P`R|lx}Y|63BiGh$WgNzAe=dokp=L)g8H;aXEwRWzHfWQ-=F@DD}+WbDRS_c68NO(nyTi1>FKM8b$>&p^e#&Q{F31n=|!Nyymg4wBST}<|x{J=Z#aS-rE#vOJ@)In`k?r1UK!1LtO0Hq~;@p;+M4FQN|)~MOEA1z@x`t>ojIIwIv~7FF=4HIdv`GTvKNAR<S$d<w^}@Dd{Z{0K{iOeMqhMR|(9r7H9eibFQ<<v+peahE%~$SdK>8-i9$@Hb>a%_%Y}}bS?{GZ1)l#!9ot8MHiTKr@Q}DXatr{9HSVw<Upx<6wisoFrTOi&!?}d-S_hO5`Qzz)K$XpO`rrn%9u@xO~ljzTY-zD=+(>v0FwLg6he=!1L8q;g!)HCuCod<nKCzH!(`g2Uy>w7Kbp5HcUCTF0QW?SU<IsV_QK~ZhE(CU(G9mJS_ls+($Mc7*y-c`_*$AL3jBWG0t&V@?vlW9D!X^|;+@%y^CPBJiz}JDu?4u7Zy(3=1CqfYZ^I;qDy#ZJj;EUJDsPQVyRNG2w0`%{E!K-+7G8I@3iHy&g+U=^Haqy~o4%&T$|ZpPGz>kN??c?w<?S0$mKv2vJJ5YaAa(ksGY38Sj)GwS@sE~rF#%;Smq3y~L*#WD;y<bfjA}yNmrj1(+ieWxyd7uh$p<_SCqDSd>_3oqJ0<sDDutE%?^M7bB7Qoj$?po_V<3&g>t!q)2tvcrFcZi;r_F3Yf5<>GU&!2MAW1kI$4V^iFUsSARHjG|RSJ_bZ=-cGVS?Q5_-bgFTvmM^<u(`F&=vW=FDh^|bulsImjzG=-*Q$P6f9750efw<*#Ijb6-90U=`KZhY;np_l15>bc;N&0^Z+FF10wPN&32<n$*}AfNLnz$fg31fH5wmutK~?BqWeK6P7l)v^AqgjF8gzK_Q~f&`*7=9boOh!kIuO<mTMOiC3(mCx>d}Ln5Q^e8Sa9}PK}vi8oiK$P}F&y;i0(Z$LYIhDJLEpE3;E#`(Cp<chNKtOVf>YLxL%0Dc1B2d91NMr|oIZ^wSi(=Q=hs;B+Z-znW>znV^wvRu^n~da3`2KL($X(WZKJ>whF{?a7GhCxtw5!2yQKOPkq7bhvf9_DQR3BmCAtd~VxUf^?wJRRD_AnIWKS4=)xdi|wi26>tt7m|_t~p<<prh)yox-_hO`lq{lqcx%&Pio|-5_5dImC7m0Dx_JYGoZcf~U31wgUUTA5W7>1!JmqOkvSIR^bd;NUa;e+)dqzU}bKdD*W;{+|8y3-p20^_1@4#MkfUVNL2Aul>R^37s9zG3eN%}t?@tH|pCm638vEw;;KgBak=olfVA!EsjkJ_O=LF@3K06HsM>48SU>>mr!7`M2r1N=XB4XOig@tTsuUEMrWQ?{p?q(4dNY;u~Yzj7wJ0wA1<1SOWg?=C2!B3;@c<PqvIyP>C-=eNB^fd>g#gNs?}@mP9XBT3;Gd=sHMK)^{15211?3sS%&a@!0jl0yp`fC-DD^^vm5`&#;$!-lDv2tbY#op`{s;rR56Oxa}-Imb!Ljusjnp#cD=5IYgu^LFBvc2?46(>~NVbd0Xf?t`i7=DQUADoA`U4`lzElPLq_GD(YE;1|DS3>|7GX&QPQL--k5LCrG@T&D2)6z*x3N;FwvqI{XZ_C1wWyP?dOk3Cv92bK09-8XnzH1+<}vvlmqCubC(AOrXKoJOuDyQt_i5>%Qb(#Qf(JD?T%zm#+B>P882Kre!I?uHIb%<k`O$@IjkMAq9LDI#r9oH>J=4VB_WLQw@LyYD-E84w&%_5^oldVXyjrZlV}@!4lKax+P1p3!}C>@K^fu9}`IU1f@oX!6Cy;H7k5oF^{bZUa3^^eeZh6#os<@V6l2v(ST&XArplKh{h*qyu2z4+a<)#L7oN?)!SPuOCoXnp1WY!GoS;L-C^@0-V8}``(6UMwA=CXb-u2Hr*;+G|8oS{bwvOW1O3MKpjN#9ZKsXf!1CIm5y>>%pc0wFD_61%|YHLmWTd!bqNQxTTEqU4D2emv5bzr9z<%Y$X3d2Nixvn!@_b)L`AE5{|^>@H_baM&{C;EZ)G;?(~J2uZXF>TGc2SUD*ndJ4@v4=F2@FB6#c$XBMI834EvoS<9>!$oE9_7I3_4<y%4nO6KoiXRzbUZRcz2!IZmf-Hp8Y$weoxA=*VHFpSn-YwCm`fNZZz;SHUeTzU2;g#6)pfLA0(DU3*G6_{$)rC{JK47C2P$Q(>~;kIGN|%_273lPNRC6WPI1c&tPyr2XcoprnOj9g(Ente`L@I4+O(=zIqeQI^CZfCM=_-kbT*bgR?)^4ne#06<U`LNo}ZatmtyP=Bynp&as={8EJS3!B;Y6K(k8MY{!-n-mgv@VTqDlQv7WqZR2(*u=NV^n=Y~7EOlKybH9H;91@ob=){nQ$?fhMYQ`LZY%Ko`whj{8jBKrm#C0>9>=gKZXCn(cfr<;SpZhWt_K`l>V&h|_vM^jXj0dEY4eSXb51;ybT$S7)~M{uF@h%xqsZ=e*;P8zc_z1<a%JwH%P!#yj&Hls&RB6qV$zW4R!s0lyg$h-842&z#DDvF=6)WSxk{U)y#T+gQo~cRfRwtv)Df6%9yZ4{h2Y9*asmV>PQYp9F)3a0ppG(dJwg!+-W%2Wb7U2Z+nPqOVc}9oy36%sI#-9WN1$oo5L}MZw~^&}+6qr_)t}j->wFJ!@d~n6>BxOGqN9B#nC=nT^!*2Yivmwb6wH7wf~6s0DuAz<!cj|A)cC$8n<uN`VMA4%>*$uEaoJ(kSJga!=x}OzK!O+^`x|VQ4Y`vQ_!CxjfRr78vfF6x&oS|G%;-5rLW@ip)nZWG|J%HEnI&3QCv-RcfECVJI>9KX@vK7vFUn5&z>4<bgTdE$B6x{VF*Kjj5GJ;;m}{5<+UuRZjL2&bHqg$XVMh7-DY1k05Th%cQMg`sOpEF#%2Y`&`gxs^kRtW1)NnkkEQT=i^*+ds6GlRX2aV7+UZ@G%y5$&n6}sqxzpislKm=mbQ$I5Yw`SQb*3l8Q)REO}_IG5K?H(@Z;Pwi~tWYo+;5%pHf~so86M@j2iWi?srZuA<;jNDRc2ag0uBiyOWxCaO0<7OTUytWdiHZA|vlf=O4&sk<b%#c7{eM(^p6Ddm9oH@6ir989wkt!1fqEFa$%9JXg~|YiYK$^k`s9Hgg^oHKrR%vaH@~Z*G%B7*l6(M_5%kR6vCTv#4Quy<wP?k=KgUW@bzjbzv@VRklPHC}*I77661CoW+?T`?FN;YlhG=Iy4&^PbH1*eRBa)#hk-IbS=I$_D=MZ?sfGZ5;A6HntFB6kyxXD|wo?nu&F+kBJBF$y-V}lAUS5MTGoc(ErM<+YV{o-B{xa}8X@O*(b23ebId}ndo%ZAo_psz_9%!pj)FiH&N<q+;SJ1IIM+)7&-GT}${KiSW!74w6VpDiH7ye8qwd0-eO*Ot8+!SM}|bWTEbhyNGP+lL@|{TT0I$A(M1EL^Kb!?@&?WK`e~hLNi?d@j(Z0m*t>)&TnH@(coX)R_FEa=aVq%w@s}nYeIlfWCezjY*y%wTVYOcGuK)uk?nQSk@=?Q>S>#%MHl*6z-!DS^4o*|M{XbGabe;yasXzhtOz&+?bC!8bJ(9g?GoOfZ3g1L*H-=P)GGutk}Q|v@r!mXmDwD8Yw^*{GKKjbG58rvCdPIoOuBZs2BJ{CXJTv!brTr?0oJaehyS<{opD+pll4=mr!M^5(Zq|&EDN0Wywlb3-6d?E<bW}(##v>8u-D(X)hI_F@#8@l1zvdFgxvB9pApagGCyqg|U@m(sne~%RZ+X^};BbFbZk^uOVGLD${vNYN#09W0>-g&6dxC*aXe7E73F9fK(VhM2rh>f(ENw9Y3I=t^{~Mi&}sUX9YUBLWRYze6JqZ>4rq8&&~$FQ;+8*v#F?V9w*s1=a%Pw?K^I_^2xDscVY%==%s?u&o$~jE2gj9tKy8Qm%2YyufIVd9LihW3lLL4a~jG5F{Ymkv#9`5m>j{_x<k#4%d%a^HWQSgIsDOolXr#$`0Lql_w7<dc9?=YxFA&%F&?-A<a4C{IUB)T*vX~o=greC$`c?_wCGcSs6c;m0T4+IqTHbE9?vr<H}+h|l2ByZln+TiZJSZI4b8J<c_)@(`ynY0YA*+?wh{Wvv<LGqQ3Q8wAYHesy%c*YK+pi1>7XyiX8+y0jKW}SIc55%ppEgf#hSY`j@w>|ZL2VF`h~YLE(qe-WIY_F(HsZwHO>`rS|Iyk_sq%tt1bgS4L{!-bNE$QFNVA!)k-0ryfqU>;K~G|D6Z){V<+OvFCUUic$)AyFdHemg>b2TzJw<gw`dFErI!u>lOZf0Hq{c7eis8Ad*ZL5m=?s-*l$JL_tuvwTX|tE!-cpD3F)FQ%r?sR;u8(s%kDmT(hgDu#W!N9l0@g-!2-}Tf{yxaFbB4E;rp>wN<fK1J$9#jZC3S`)A%R~gW|duS7>Jn5ye#o^VNT)GJ*Ek0&4{Y&-g%K$(*r2Lp4~ZXHf<<YCC0Xejs6G?qM0c=zwA;uh{N0EKCN}U8p&N(`G=FTvUF%?}1j{-V1{{!mqgy@CL-dFJfx~<K9I{Q#2$0hX7hM=#=pvdP)>tI|d7^zYQs>)-kI{zoz-^coeZ23@@XxJBN}KF|&5?zEGh$QYHd5K=eK6QlplK5c&Y(m$Hz6tWuEG-PePuKLuD6fhcsm0gEcpXFUU&uL&3%_!(iG#bm)YK+;LdBvhE`uPXwuEhy{rv}}g*n9RK2eeM-hx<@WF9|K$S2eiO^2F`PGED=n(5bve{ThwGlxi5}g(s#f!Ar{EiG%V`Dv-ZqLV}rMxIMqCUD|zgv%FGK@vS!PvZ>Id5u-5?OzN}=!F9^Hay!(YQ>wmhwY9>x$+k#h@Gz+K}!;RBBTB~3ZF7XinKQiIZX$YXe0Nx?vd+=e9D)CcvdO$M*BN^r!xg!>VIMZt;->ihVz#4~crF+?W$NVenPMO_nJ!lxC=a=zw=GfiNgb4I{sj8yrcr@DDL#k@@l1n6+x#D-9<B=LMZTfkg>DC##hRBY?2p|-R6^9pnG6I`(cxV@K3~o#^DM{9UTTs1TiH3xy)2E-08GF|)_;5x7HN%nZT11+;@dCWx2(k#+*{Ag%4{Q&+Qk+8Tq%8geV7`QHMa<;L=p`S<26dX!GkVDz3cV-zuYo&UY%Vy|mgC`{ePDHjt1X%ug({*4EGYw{iyY+hA3xcXodvqKm1OOffgO|7;Tcn&1pQ7}K(*XHDpc<*_2j6?(R@7qpcQgo0CDCGksS#cx8#U)TkkC&T_P%yr;E>JuXpLU%UzCu)==AtXs4sgCr<YF>+0DMqyt@fKM;Y0-7r3?1kzt$Do!@w=2prb&r}3uu(c2VyV_|*=TjZ1Vo3($J*(O)u=m_DGyF%x!-{i}dU#aUBO|9#nw8k{yXQh%+mwH(d;^}5Tf}{5jIqO_7jekq@;L5uN{q;tvCBmY1niQ`;Xv&2eQhcKK3!~m3;?bF_xaW4$y=y9Zx96bO1aQHaZrgaZXcM=`_4k9Q%ms=1y18Qyfwvt0zT`Jn}dCFMX?qoUQN6*mt973Y11DuuGvGrWyp|J;khpVveNmqj4(Jd_$8?X+cPvEG>1IR`LbeiBnW#$ER>}*pu83D&j@p8WM-TEOS<`$As=DpuQQF*ERN=(D~*LqNJaV-%pH9SIuc#6`))R8@GOBKn1VxghycrJJfayW2i%qf?+iG-!^fkP^sb{^bv0DUh&=^nGl*z{mNV6^G%G<?sK?F@_O}gh&gmNaZ4gzlX!>`&3UpWrE_W!G6Mt?Mp@3?p7{Uc0fNWhVx=05Nq2$l^|8ZCvv}j=0uo)q=N0~pg|NqH;%BP7tn!H3zmZ#VX@}<V0&gG1e&&wc-y{7Ve+AN5VzMx>d*(FEa(ZWH5NqDm17@LeL@&4qnGX+Kx%`))?TxwVGGToN!>Q?N=g%67NUN1-<Tf3D{RD!TjuD=!QRcp=;xxf6ly@D}y?BLFi$~wf7Yn4tJ?;pZCm^4@kR$JHAhIN7NqqOc1O#fXT^J`h^E1Z>c{!AEY4nJ^twz3CaJU^~Vy9q?0=hIz97l|{x{XN=25+rTnPNDdzN)U-_DN@rgYC=yOK;bHunEh#7IhHK44eG(ZU>)(rChSbiB(QnSsM|)HHpcxN?oPkO+!&y`odusdaDWdu$L|F3%@u-*7t9U@#CWSnwl(f>_nLx4zc$F@(*kYK`6}_N=;!?RwlD!t1o)C>873?fVFu;LDJ^>KJ*Kr__>Yrw7cs%g%uRT*A3mHizT|U}d+%!5+fKr9StU!vgf913%1fH0sgfsWv3U^ZzRzIUV_eDc2Pbw|$v%3>Q$QALhlaPr4+u!@Py$eixR&*m{4U+#s*bB6r~vin9mhBfqaR5b+8icb#Xze^DCgVhfl2R!a>++*>`8Zen@cI0)JjxK`S{tbHceht8N)Dt51TTY`Vd=G1}~pR6Uv=9ZA!rmpSj+n{?g!jx`IEqeXjAr932#aU8!e({m$ZcG<usd^;4?p(;}%?nde=WEKkwpV_NG04a49T;cE`~$-cI2{p5hH34DKnPJZ-&0vyiHMh$#wuuUSCvo|^U{w5=(Cz%|v*U%{QW8#Bw13PUy?iK>7tji$SsSfwHo3{g^?{PmFS3Ea0{KXLzn(_?VvNP?qVE#sN2IfyP#s&jH!oZW{u#tIa`FjVdlEgiKI#g|1hQMTa?&7{x7&5xi0QR>Bz7nn;V6(`lBiNHn2wV2hTtO;Kp}}UIaA`(UO^M^ZxDW{ZQY(B#L|!MBkcEJGp8Et%BsA;-PtFA!gA?+Mgr5~R_j(W<mk>?UL6>>Jg<wvNhR#7?5dl@PZZeDF0E!!9gZ}#)M-(&U+`u&ia=2Qt;PSlECzrOZdlJi(i~(eFBuml3Zz#$Wpgsb2()TgBvJ*`k&G~7=0TV7hXV81x<K~i^5%j9n74%TQW7(5I8oK}KRO(e0C{|JT2=!O%m8QlNtwXJOM0yc>**q3f0z50-<Y+BMxd-E2gSs)?xP-x}r8)lmLP4?=I7k-~-=Mz(cL+#|NHy^+fCDa9n{wqlC$u`@YJ>kM?td4w;*3c?ki{vd)TZz!J|^S3*>Msvkfw=m1#^{ZAVlS{hVj?UA<6wvx6p$M)ff^CaR!ZI=k{Dw5(;dL7s`02WtrUdzZbbX?tn|H`#M3h&Qf~saVL&@ZZ13~)|azf2OA-86Pce(hbN@?GA34YPC_FM=b~&WjRbNPN=F{-<y#I{ZT!JtWD;rx3yWbUkD>^l0>zj|un57;=02StSU`Q2ndD*WeDAwxVn<jPsbzG!{IlwgmxtCiJDOsq4^4%y!0^)-?AO-u^>R^vx!PXmiIl|t6$bZf;BfhmjXb?SycnMDUJD%IY^x!dMf>F!(~mQCiBYUrs+?ZhdOQ%eTZJ@jP(lrm+Q}mcmS&c$HVVrsNYCKvr+kc>JBJ7Z0A!4lq*a^uxITDu+o<3f%=ORx0tyWs*Dmse5kl)IGCHBh!oSW%q`dJ}E4+FRZ4v>046sb99MYR~s4{L)PkNJY*}=Yk9=>WU<>p{1G#?h|Gp>VrQ{O(ZnbR~@1ZYA*OwSsaMwyoa(w#@0f0e&qAqUcb2}}l;H`_li9lsE$r~Uw%n?FoDABPHAmUt@+fkDfR(7}jmRAOo<pwB<aN<rO(pr9>V2@OCO4f#vZWV#qDj$3EhNq1KpIr1gAuO5NVHZ>ajI4Ik=BeHjKZGB!eD!yIRx1oh@TQYNnIssrQ3Vik4|APkV1eInn=Dmm2wk<Ps(D=O5zIY$ICN>*tLGiIh#ngi!z5kV)ZoKwV0#kqDGatt;meg?CYOjTdI(>ly&7pb@jAhE=C2N;VX3m2-=hXxi&QMxtMI>}8iNq_qU?0A?W3|3WovZK(4;Lbt01T4FOD`nozp-@Ph$I6jZQc#G_k4g?ItW~B5ygQ9zqKLmV@bAGd!axEa?})yGb`bfZn?w#7SdX>@3p3=kko<L^v_Z-npgg!Ka1em%F{?06DUu-G`%o4fD}`lm#<-aiEWYf+=wYcHTrWwWN_04`T|Wt(2V3w4Zxwse!C0NMhMoq-H;WZT}ju>u40EN-8#VNz>e!H<S_p@PR<F^Pf6gvCzW56RjjRSI#756ppiTjz#|&A2@_ltaZb6&(s0iRt4HKc{`4E~F(e*)$v=Eom6g`W+~FHcQ*4_p1`vL_W9f1iGJJ+!R6=rM=zrmkd1J?OPSCyfBadrkzm>lZ8RGs=#{4!;!3Q}fx65u@`{$aHP9eOf&^~f}ALgQiwt$n~L^7Zo#PRr79z?KVvP$z?2_np;B>TcSMZly_1sG84#%RE8DCf{SoCdVKI`rF><3-l}Hz0;{+T83-2X70^Kv|$po@Cu3d`5eKu=*!}^$^_%nv~fuC{S<qhq<po5^PivlD|S?@*-tlfb7`phZCysBTA;mFR()G2HXSRv^S$bG<X=l^H%07DERjT-0gz9s5X4PtF&H}Po_KNJ6CSKT1;%hsY9}`d_b$Sg55jCs^_mQU|$&CNI2TlH&Ud#H@@*_Npis4%i|@SC}Wl4Q!YE6W%diNRIFHEq^i?U=ctT>IpgzCp?s?1X=j4o+Gfn&PgYt!H_H;0oE8pGhsF_+rhQ6*?j%%@15V8~;IVNnzf)6$(=x?nlgN1HN@Xo~u*uvA!$x>yoYfi#k%?0<Xf-6LyLfNoE((LI^qz$-*hg}!n)9`nLkEdy_p)b(v{QTQYt?8z4c@N$4#;;P`Qiqair>Z5=SGPAJ{F5q0x<xMrW24joq^P3RT*fZD0b(G>yxIcSrGm1ahr%5VJe>4z#imqWjBD$r&J{ak~gpvz*J2X_DYfm+bZfM*N`4x3=w4%#)sLY*`?eqJELhLlz|&1lO6&nc*MKp&n?47q0$TW8(4|mNkX1c`N=I4`q?=zYEa5ouMNIB0v*{K$T)Yk%QtiMd|L7?I5Lb!5a&y8<j7!6%?7^j(FCKjHE3`o3me(sJV>tIr4UI>S@<rI2M8ddM+!*~wMpLP1uT)M%zdW_Le}d_((wy7!lQy0B0~~~ArfCEiZ+^0<V;{_*_I;Olv?!od0s<JI2lN!qOSe&hK956NnP%W?fv50($s^zEtjiTjq0l1L7PLvn>_T%sK6fWa=g~P9sTZ!L@$m<w~58!W~jFEqcl@UwPs~-zc+=w*&9#ZXC!;EpGc?uO6;59kE!N$-~gbz`5S_C@tI=h3LRbMR;Pl*eGY?x8bxIF^iot4D2==EV#Ia!>Yu|L%=1(uYl_}aw5JQMzx(Snw#e4e#2x;NoPpN#aOqK1y+|<_%=}aKFnQ!hx0DzCTs?{xAChV#62{4`LJAT?jAG`ZvOXZj7vw5I;CjJuuy~<+RU&_u%;>RumUPhLP8!-Ky!%Jg^(}r}*b+y7&Ad`dGC0?nuarlc)k4hzn7IoHCjr=UAH<#tDV<lmrR--%!>v>~E>{WV)@E9a_vo1rs~-(i16J?Fm<;!dv})--HW{q6L8_|(@1RtbE%ez>dl^fw#`MTZj0hksK$83wWL#vP`=7vD5qL}1wj8QE$(&Oum%4px@zRM-i#p_x0MR|E1?q-FDm`RMlEKS)d%2lS8V|e_T_TI4)49Sa-hZ=2XQ{$=rS0D-F<x3_WP47rEZ5DijGtLU1YW?^k;*fe%Z)(0`#v<V8k@vtV9ecF>a>wb`T=r>J4q4t0g9D)si3;BnP~<^;`EhoEVURMvQ840=H))PPz!w>Q@!ho^VA-STad}&O@Kvk$DHw86W~wSlw~#zlI_b*TfCS7LZDwkpsvV7J&1Kc`NSPbz-yBT=-MC<{-p0_p-*6wFg~jo<X03^MQs|*hZjMx_Wpd}AQjw!(N+)~@cginh~s+i>rAQ22QQm(%)$eM-{bb1$X<WZi(0JT+XRc^A)@;X%(0!XT8e+ia$cZzs%>R}PIH<0x1;+tqu|}VpjZDW=VgH$trRnoo{9||^9yah+<BdV7`!nNeo2!hc%Se`(M2b=-&VW7s77{e8#1jzDG~kT$!i%mGKYCy|3asn4yFN78%-C%aE-IMQHAt`h+XuEmKuzSKl2n#`GiYgdo$EbA)iO`a-70c<dQpZ<m_hC@2fgu6uLA)^`Y~mP7oCpe`_ws1?x43QcW)@%&`=f+ya-&K*}E70kxQ#Vk&^ZF>QkI;80zLH#gpyRHKp=!XGi{s|<ISTU*E~|0B<ytc7|E3EKT4mBP@2{XDf@-F>kKueyXX+oeWM+}T}<W}ic~+58;3g9$pjgL@`ZiENdf3rS&xyQVqKB{w02G@c!TIQ9hZt)P*~QxsA)rzYWGx2Zktp%Md9ee8Nx4BBdlgSR#oihmeMp+mVS2oupOw26gMJ2aNq;Il*RLmy@6OwfS%cmihNVeK|e0CD_<hXp|Rr$!KeTsygW_7ng7#(+$jiacgZh$Lz;^K5bsbI!`(i9)CMuZO!E6o<B+)tSMLIUfrW4CC8y<y!=-9gTs}gy)dv73<r8qdHu9`^dsIxe5csU`sPT42028J18r_m5N{l1Q+?NfXV2g3W$(MXxQluGVBJY+^N)_%1rRHF_iynvz3&Rexo5fdwP)xViL>i;abiiO>$o<8cdy7L4E_VC}4xtAm<q}a4pu9K7bVjvUBVePt%<r>DK-cOhWyDb;n%2sPH274!^h9-?@Dxr-5LjVWik#TTnTfiL%lGP+7&ml_iuhiMC={4Xajb{VpWut`BJlDnQ+vv6+v>oInJxLk^Q6-!_Q(*#3zo>!g>Uztqcv{N^ckT$9o~$|JwX%@pN<v6Y2A3pi$5eP6QRya||&P^Sy;CUqvot_J<6=nsc@96-<h78?z0Q%6(AvRL%xovkAE;4l86X(;~j8LF+b^<|tM;i{ZapHe7X{Gzv4^*{}&Qp=U}GCy-fp58;pob1ybP{h+1&~+E7Ti&rzT$vK;CRdyeNusl_?4=Q38IB287+83oh9B$R)|t2lrvXj!1r-8M<GlMjCwS8fzq69b#%6Eyk6>^g1wo2X&jYRNd)*C{6-~16=BcWe9tm0oCNb~XA^4`V%%a?NiAa!E>p8mRgqbM?i~Z+dI6qQyFbs6>D-NDFCpmyErY1aIyEeerT+k#h=NWJE9(vZ5Mm;K{EIevz(gwPWQF#@24z)@{>ytn4iaR6r(MbB0!f-S4JYz0ir{YswrG{^^R>bkR_3kbw&;qBbU`&XZy`Oh(&J~s-6C$MIQ!C4rHc;G5)QmATUt+MAJA>9_h)D(<J{49D|HHF1dNcC0{aWxz8sy)t#de^p@bmbRlc;#{7wX_HdI$gk{(&}IA{VikI{F`JH*R1{EkX)bpt2TbT859G=xV0giWY|05xAz{h@Ae+bPPY+kWn(0eI69<);me{m)&UfZDuu#Lq9b~rOJaFK`fQ!AR=gUJa)1SnL*6w=6fb2GAy&?%+Cq%TQubm7hOC0=vvB?uB~s^PZ)*2g-mCF$K#d0q66*<%l?GXVmdtjDZXfiMAP}pJLOWA3_M*YmT#hpT~F%EbbDG5+Wu6Z8jCE6^>kpi#FLBDvG)qEo|Ldhp+esyL-#mMolkE!M<E-0xmI@ybAWaZR8=_`H0_Q(wA&u^*+Kr`YBM=oHVFX$f!e;K#|(^T)b|YYCy(A!Od=r`!@y(#a>djdJ*%H=#t%83yxuZ}S=)z(9wj4Khq>>pB0`BZ?XZWm&@T_rcXVw?zIx0P^zRYgE}icH?$NbNa5H|RAU^7xMKNnabv^QMMIT_L&r%M{dch2?Vi4{~OKLu8My^W+qx~3Y?k}uhD|YK8UOb64nyj?pd@<SS1k!O^6Ps6X3#yP<fOL$}B*zJnj`SmG0R0ddZ^i(+V)E0B4GSp(;O_@==n9Ik&9o>s`-F9=cehMOOT<^t$amtOfbCpi6FzImb2Fa)Z7Tnz<86biNGWDFhN%Vm<wx&iHy>L|G>bN6d$#nh)#=?LR;~<_Le8o3sl|~mD+Q!7`O-eDf5N2n%gvP98Q;E7ne$ig3Y-&6v%wWkdHS)&1_u;*##2z!9`R=Qi+FcL$b6D$_Yc^OpAPalz{nfshvaJRH7hXz?q=+WTy`&&t{w`dVuOoruwF0;i=}~r(J*mXp~X_vjrmNnB2-Pk3DAH()G&v-Q0E9ilIdnhWJE3VMFX<OqNjUD$jR1nWV1gViiX}({4=Zo8qy2`Wy|YKVhHLKOu4;iu1V6_b1H~K_swM;ENs!oM~@$WBJ`b3uWe`pd-v&4CiR9dLct!q{{+9YE)l88AzSnh9pIqnomjMiE@dOqiu282cw~!q?s`BYVkAi0TxY7>ugxzGViAp<!2Wm9EakHF|4jp;yroL9cKqq7p2o2_x*fvtfxge%jY3`r>60kvj<Uj3v|G$b08@W(GEPAS9szZ1@M&XF8hPsCYE?O8Oh*8AR!SiN*A6ZKNdPNh<v<l^1!5>3Rh#VAWFt++oKgD!p)L;uKL9@fK>#i2K5e&Pr2JdpH8bDYJ=K#vS3Z4DYHgMU1|6w6XUqyNtonwu<4B?O#6gV*U(rJ8v5rEvq=fvG#JKYsGz5!t{J#CEJLlendV=Q{H%GXBZ*LlQ?c3aId_VtC-&Tjfo#!nQwY%9}c-xoAaEFo@+|@4b5+^B9QJ=C~it8qMHxuTXF1bcy0hOu&hG5uMBLv$D8zAa(F|@3lbFN;&4wy?Q<>J|Yiv0$_=qkPIvMuA<`+W1<)9~Fq3$-etSDKaCSJzw6YKpd0t#7#jfSGb^+5cwdN1{wAV$VlN>{BGb@;|3?QWB)9+S*S!61AqV90b3C(Z`5&5t9Ui61>vIM`<@&(FV&)Qp-G(av>*EJE!0S=$jTjs8t2l)+r&LcJ=`JKv~LNH3Plspl+>&#d>u36FYrxd+YTVIEGL0=6)uq)0A*pBj=MaWEZUl#Yb4=7~gV7Q{hrfDD2Ry5M`X3n>KPcRMjTaWEX&4=2TC3>GOg4@=g#7f`geQ&JuTtQ2;@}z%Db3cSz>8VXS~}P?_FOg!M}w_>Tw>P@utAnH&#t4hRI?b?g2p>c2I+rC!Zd456`HdC|L<Qh=e4M(=Jb^IjOeqa0TpK->#fd*BVmJ=hNaY!9PM`~T@>Nv=D8Tc^r|IlfzBl5~u<CipLi9V&RU65P+RlbZ%!`pc~~sgkc5L^u@y{EVC4JR~`T$YmgM2DuW<#m#b{+p_!3s5a<{5gTbH334oSYyPPgMYl#h!l?QzdMT2e?_owvd4&30B74u6wAK(-d|9rJhKXRSmD22Wgo|TpIEQ%D0lbe!`n#G0lcmw(tMVGnH6<=PspP82mo*MQ#6StcjTjsP@CBUQk*eLn5CnhjmON?-AQen#+B-zHb0LaTb~mcnwdqVv8%AjPTacF27)ZuF0#=orHFrEKS5x)tM6<_Exy&6z>53~!QBrk}*+usr5y;Ix;Wa2ajn7Q^LeyDRBZ4HW%8UzjQj#LV*u-ciw_o;?CVGcSCzxj|S?W5A*f4lwvET?nNiB{DW3Q;r**oxOZUIzrPG#ASAhw{}R0C-ANSij|T+WEDUWs{gT<(i8KW(wKU2mL1SuuN>yWWs_Fg*+vhkRlgoHowd(Lrgbpj>1iHXX@wx;i6(SikajJWN*rzD|VD^l^hZEH=jnnc;MWZci;l4)e3MLpW7^;*0B9#NbPjz7TxT(u^AwS!6n7@XQ(cA@XBO*}Fvrb59vDi+1DOSK_KRbF)rcz>3bUYE!f>9$e3nVxQVIG~}!05f}j;v`}5C#8_3Z2L+y8Xe6?ZW=c$c8iZ_49?`B!K~Pu1iTr$Hh~fQPIo>z=2KPj;A?(P{HnfSm1zXq{;b|_A8e~;nAN{QmCTb<6RLl$f5b0XXzNlDO8?z=U86r@rdNVmgw}ohKX?p9O_`t5akF!-dmv%s!{1v*PJ4T$pz@BUk6?#Vr5Kol=NZs~<lGe8Uq1g4Hy5N-2on0AnaBlyjf{e-pbSBd#I8cdY#`kJftTQ=DRaJXP!XE)izqPj42N!R&+7o%;oa?B-WWGhaQ#`;2%^m)@-O@#WL5;VX*wj*PoU>;Px?U2U#tZLT^dsLW6ua=rE!dD@ZqQZ$b8h;3)?v%bAMu_}wR4D};sNxa0kJIVOA%8n&GRvN0Gun|X7zvpT8A&=QsbT63-;+|D`@7xpOrq(Tq*@NgobrzEEmjZkdu<j=|8_`4F_9FTIHg98v!)bIlwNdxhj^uhIjxKS{V=HU`@|S9dBEcRt6e@foT9Xp*~#gz{D6qhSs`q_XeO<m#2FCrhn<8Q6Rtho+3*?NR9m$19<Fhh@&t$ab#sa4;YI725dmu&XJ6vvPB34lhSE622jA;@lDMFw~s^xUeci#c_NWi;_W<BdcvixMv1krKetYdbE%p_2_~mc^PY*K5Z|`i+fc{;-w?Hk;u`*;-uk?Tsx;3La&-z;t@^K51a{AmcTd_Swf<nt0L7!^MYhm7<f6LhEuRuuRCq%W4S(L4Bc@?xC~(V2yEaij)_qO}yiMg64`D2Hs@<4Pi^Ft1iaKxLhwKX8xMedR*x*pnfeu6(QBaJWq+Yek)a!TZb>+R!uvju=8$?#apfTfVHQ|QG)8HcZ+SgDLHOf(MOd|^Qi8=6ph%mTpvOStK^W(Y7zcTdpT1+v9*t=nbA(=boxOyW-2iC>qM7@dbVBYNm|2RA_G=Q)0&{YH!ZIMmz#Ej-->k3MdQb(Hd>sT0g-Feqrw8A1}T1IUEGulO^ISr^yG@o<^7y7L&HoRrh_lU|MFX--$M9X#ZZy76TN|d{jBuktu#35NhNXJ3!LO9+UFMm1QF9e}?<?G1q>2&&@(f$=;lC82x04BN!jTZ_2Y@MmWR{;u*iPhbl6pwp`hy%TCjnc#oBsK$RkeS(x7nQn2sSZv>^z!!r`OR;5(<s}`1V|hyM`cUENhMJO5TZ~f{`!uinBcWlj;w=ZcPqvXr-kY5F28sd-4Y^R2wYY0%J;H(=4LQ#ndjvQQdUuSSJa9v+;GNv@-xNg+#PVl@XL_ll>B;jROH(3!Exm<c>g%}$+j9kj{Ef6*tMN5YlZq~(f+0IX4l2HtI!Mp)CwZJ8qgIq%@Qhl$4isUbZdjZS;)tBJ})I&Zk1jzVya?xh!h$d4k(4>zO-y_sOCe+=n10Dt0ZeCKN^gR>5m#T{W#Vl<<^)-;%!#@6dY$1l>laZ5_$5Ls)#x+n=AvFAO{Em3IcP};eRjwicr*CV+HJtD>`)ZGWf2E6tkW<vl)=`M8pd$A401O>_MiN?;Q3Q3%V%4(<)x>={u?dY3mccIGB<*U?W=EOX3JpyD9CD<J7czW#S?Dz(c25lRK-%2(S{o1)ya4tHQP)k&y=sd{=`76eR%Sjw~H8aobQoTFsp1V!W&AVt3Fh+fAh1O8kC07_?9@o4>wD<N0<RB+c3(32DYJ=$r~z6~pl8INvuZoXN@9W8-+6_hFd1ZdHBVyNp}5*N1CnbPYb;Yw*m3O<Rn2ESdkllJ%LtY+o+7+sf?vwYK$i{0xI7BrHG<;#td)FjDw9qP75DdsYfl!hu1;NevDJg^r_ulm*b3;-i~9mkLEak>o)t3IGHXba@s_C&8ovfr-4qDw||DDDzi?RaU5mn*&EcP{-HKCSXRN)<A{g&k6M5V!tRPbY5h3x;vqyQ-w<ZRRACI5;`B`xY*^D4G8g+neG`_nWlyK4i`<^3`~UV6NQn?gbreNaqnD>(ikryWGPjc!*Cp430LmXij#=g#EJa4%~TFmS2nr}!PI{|w6>@%n30r%p{0b%a>JqT($V==NQCZsg?E`Bnxt;7k77SRV-3bK^iGPyrcqSd=pi1$MbN0=E~&U&5M*d5g5~Q|%0pp65HI-^q;`!<hXg@vSH?)FF1Ou>L);+n#G+GRqh_)!dhwA@wTmxhU#e%A4Jmm%OJo<6SDSZ?p1}$yvf8eS+ByO?CFL2RWR-NM#3U@E<OUK(b10)Hl}MeKyI6ml$+wWv;OKwE*MAf_s~-`x1RWHE@!2n|F-_)-$A&^RnWyrr!q@P~bCEBh2v0<V_JczgYpSBUtSTuRK(`4@f^6u{@(-7R5f!AUbTu?I%>CBNmLn<?LT+<I0U)@UH&SGFWh5|0W72}I`<~I7m2F4(N->ljm;`Si8f7O5=F}l<zM}C#>TqSE(=Kh!(9d#s*X_v}!PE`^O74Rwq2=H@BZoI>BS2+XJ>{eYJ}J&h0&xqC;=@V|p(!VGVB{CX%j&OyRbi^=<4~|h;jiMl4bEV6>0RozqhD+3H4zIbA~Qj`A~N}>VY686TJX*n7k30b+YHloH(<?IpBbu#F}dlc4ZMbiVmbjKf9HP!yuip$dc@MieOVQ4&2=z{2$yLqGBS|n++uX#iQMtWh79LMQ8Qe98>|zvzBjDuP1l&B3qG~1DkhRu!$R}h9xm7bG{U({^BS$OE1)wXLF%g=YgKe%LiE#nKdeDA))555S#TcY3zubX3cC>aaHcD(<5107o0k<qk;q>lZy+q>6@Sm`u_NEfD>lWZn|nU>HkSY*IQ$`*DiN%MJZxY+GK~`pg~LLWiWclfb<5vGoawU8KS8JEdp-?SOSWO5VX=gB{Z|q3=#JuorC5NBB229#<bWOiLVY|i-i4O<`DGzkhTB|<hHwQY3{@RJQv9rWuCrs2k}wdzwTqG`*mb}*Tc)WPIc~4&#NVVg5sDO6%e|y;Zr)2*${GZPbIyoxRc!*umxVzrz(H1vKG1XcUlFy24N%cCH^6nH2L=(;TzAR~jBFL}{3_$8lV@(0^l>9nJ6lXPoA=G^R1`05fM6FTDdpx;U$9xd@Sfp(SLwn+?AEBoVZn0I%4XYPKp|sMRR^SppKypq<v9m3alI8XMIJO3H*23=6bG)d&nI-k0lXssMj}TPuxU9*45B*^rkzSDlT0Zk-*1?zLI6PkK>!Jozy#mmplDMt3?>{P96>yRf*E9YNu-<z6`2g*Q1zcEF6&dorW=mvjO(nF^hPPPEB9$KJFzTM(8{sLy)Q$Z<2uUs&M4MI@p`8cuaV1X+B&|^YZkgxW`w>Nay5dns;Y`p)ht~7N3+_DIT103pcpImIvB|C{ljug1_ou25HFRqr+0DA{#A7V>e85R>>>`tniS#jclgNsRED!cqfcsrvKe)YqL_>gXAle+yqKr3f&hehc-Azn^)<;}cNGf@of;`bYMu96KfI%kA+d-=({Mv}vJBH1Au**`-B4uIjut+AbxHpc)kwxw%R|InN^FbL*7VCKc)DzXiLBAFmDL*25Ftnz!ze^SMDl35WTAnxYX?+h038^XB49geQ=(vBmvMe)0ho1fATa>M^Y1i9z;(m0towBO#DL|0G!IM(?7x&&A^eZwbBwk4l3FBa550K+$Lo2hQSKzvmQU-vx9QySm}qJeWTA4>eTcv(8$*Glc)X+dpwF1ti4uxT;jkalfII%rwtqWEB1E7CiG_=lJX-<8Yvrzq|0{WjE~@ntqsB?Jc9Pan<o|EElt=)R5*-Fp1pcM<FKR#7nnCre4^}BP8k5eQcp{OvZ-TgRYm{kKqo0MnUQ(tO!<~jRH2;63RRzcd7H?{D>5p4cmm=x-Pp$32#_0mfddmIjUo%&e#AEOqbY~W>F_lKl{pg`ZduG`T+1l{5UZ->r@kE!L5s{U28C<1=k|*w79)4XfYkukVySZg!6O>sbw<0&G>Amz@FkdMd?n(1yQbLgt6T-gIRiw!=eqC&Xy82|QXovb{oW%E2^JrGK74~+u)7w4}5HxL@&{VHa6TUC?cE}q_VF6DQYt6zby5lsgOUy8@4WcdCX@UXbL;!;tLJ$GPwv=4UbEAlu21!<nA}y}ds=b2b-7_*QJ*tdQAu@mh(*(V&zf(o#83^DrDUNt~fg*4OkwpAzdPa>Hi06sG0zz%<pD;W~GBOkfkokOo)ZFec|4t=hiAhJExP7wYCiZikvn*)a2fV^P2jdP7fJPP_KvWzk{D#DV8V+&8&R>dQM|EUzpP@qUy1SD}`r^S390?_^B|fmv(!LM3=K7TAi;vF<tjm%dq~99Og`vqfCDVvtzCDiTIZ8<Js{<+}X|%cIEuXS=@u1<!EPY4}b9GYBVDP~_n+GTC#6TCMsNuJiw(OugC`d?S`?R^g9C^yRu73p}JMY5S8!l`^H9H}LS$QH!6X_o!6c*>mzy?XxUyGLF)>SF?M)(GS`|P3FMEuB(d9cXxtyAwdjx7w?-bpV&5%$gaMV1c_s`5VGlu|yl8`+6Y=u$k$Q`}pzWNL2DTl^jbxR1wuqT5OzLuge5m=A6(h`oJki$uyi`Z{&cbgpN{N3oyzeFc+^!G!!)7OuCT#uKiU%~Nr3O#9K=Ie$+{iINfA$N*Z@=oc7pD@t;ZU>FDmG(V)IC+uAj5s9?^|9{?m0d)a%0aUrU9?F8X7)vPCb`cWJYbfCwQ8YW(zDBP2gI_-M5PFrYtQ&U;S9^q^yrVcJti|*XA<|0C&CI9V3O1{56Aymuhk2GLz;INPpf)II^$AS*>K?x>bg_^NC3zT4&=ug~lWkpMo{>e^9V(`QtOURY01#jR*QfxY05kzT05u6i1hFikQQ`H_`JhkQOka=f=)-J)xcw9C*gHkTo6E?<BHk)_u*_s+v`3>M@hS9kkr9Qy6&GfF$Hfl)3<m~(5CusfLKxAKFZP&?D|GK^?oY*bbL|v6h%X|&c{Bv01QiNFJ$!1x4y%OKkFdyM5#MLL$t57|BD4(!&u~^);J+AT_y|)>+RHS;3^D2)>^!=Z5ZvZ5o?VXcpdq*+cR~<{>s3HUjk!OnYy%exp~?edScEx(H8!*oIH2fkVfa|D2|cGLWrj--tq3At77f)sx>(1dpNWo?ns65+*bIJv0j*K#W+7r7CnM;)cofxLusj?hqYDjADe7lGyt~;{Ii?X4Y&}y{rfZAV@J#0!c`VEvqBR7?tP-sRg;QN9IQ@ijA(bbgp8XnXR!mq!$cXZo1WAgNt&HiA(C8CbKyuL@8khtk0-=%-M%sjTpJ@q4k5W2~@{=8GHG~R9L~eIvL_)aN$lnN@bYx_)!%e%y^~pHj%y9>Y*%q88@(>#DNEjQMdZf+$g^7u8L}kv%^=gC-r<>ho{a`j4tS%NCB&@Qt1%fn2kA=AehI&L<BN62gjg2pY46|m0rkz4i9EOE)V%IPJ+Q&xo5hWBS2|-H;rB@&*2^7Qp4+;xsE)qK^xb5R6136PCQ3Ip2EwbKs00TVl2xShuLS;6b!Da1lOT!Jy)Q1zAGnkAR7VM%t8zN!)0-;5=_18aYj>=+U0%h{D!chogad#JQI531Gpuj%32gEq6p{9btVXo{e7n2q*UFiJsuyLLN<XoU!?5nfFwjPS4K@DdR!$hcrkuMqv>m8)RPH_0}QHTc{df${y7<w6<VKY++S1iq)#O!Y$ad0jSvK+Z=|3@=tLC9laj~{*u@rZHAkk(!R0u&;C5b4LZIB^;{NmPc)Kbk)D$S@Xjs0@cV4E#!X_8ub-LOn)VpUL5{aitI%!b4z0XyNS0{)Y&|Ed+;B4?*igj}tl;<*_k@oys9D`HtYMqA|PAmCh&<|1TFvg%EQe6A6||ITJ#m4VpkAj!_^%W+Wy}D#s>Lh|$6xV?tQeyhxm6LWsps6Ebo_Sa~^Rq0Z577+!{3!S_fX7a{%<R9lS&H~if5aZooy%ME3aQ^apV+<cnF9K(bc57mPRO@^dbD1ys66cG*g`f!xhC6v~LDMuk$EGWZ=I2ER_9fLs)mcNLXu1Lf5G$;>RF#JWJFtc!j+z5&$IP#eb$9Fl3pv?IQMEn~Ivz1Q>Lc&~hTwHk(7m4W4iWwrJVVXz1v^SNfpkO<=#Ynyc{bn9(!oUs#-GvF05;?n=a63^9JB;yyTN(<Nirf``szhS&!#5M1Efa*@Y~;UmtV2AECsQ_muj*?6W0W&=Vi*{-MuDp!F8V`*ql0vj1TIIBH&~SjxvCZ6^R%MN5+9_?Bbbq182EoOMea>R0us|Wx=)R*4PsVTf7A{m6O0IDTkvXxB0TItCN~~pW{Cws6EYE5NqK8fjHh*Dvep_HLuK}cO*8`e;gT~%Nn0j@h>HoKU9%cuJhM@lhBfc76buug1&)pgi@<vl?&8f29tacq4N?_?n23$XSKNbqE;LV(gx~UwfT&!dJkLQd7xMslcsF6fKc~@&%{HN#v{8&)Z`Msu7<Pf*MWQhuF?@+A)bK!o4=NhS*~dJqxpG5P%#O@7G$aIrCg02*V>J<?4RZGR{`2ifBtn>pyLlLaA;Maaeg3IGVJ965rUb<)qtp%o<?XiF4huoq1AGZDIMX2(qMkYKBAWV-9}7Y|icF}4E3VGoBvY0NFi0SX!f~LAa#cE1!wr%N3#H?56by@k10f1QLjW)UAQ+M<A_N2g065xIaRT^wWJ&vUA;k${FM=9&ydtU|W?q@(nlWF2`5~%wP$b^Z|2i@bCg3bx@VVW4ncVzD!g8_Ad-pp}UQfFp1au1^)Iys+n85gYyYxRs%*$Pa7bY56B@#D}P%_-wTrRfjOTcsvc*)yVNT-MbYW!d|wG4ePV#mLxFhvwW3N4DcphSV##Fw*f=$Z^8D&p<NBZL55rYz<@p@Y@}4R+wUMk14eTB_vm8vudnof7cb*YDT|nZE)eOuZUSn6klXU=mv%tpR|T@Vis**5Pk?Chs3x#=`p%=C^!BE?MVX?PNxt(G9#ZuKg~gh1~k!q8A8J&JZ;5t6oqUFlBN?N%dpGT?gQ^AQLc7e@vpvp==ZDaPFq<Gn4q~;Q2l^<r)0bIiOd|<pNh^oR!sxEV!!m`k~52lUSoHy@-=7#bRC;=(sZ>3}TQ7SF&lFu7)H^6+IUiTDEn|YRga!lJ|rJJ~_Dt)L3mZGAuv`4+ix>-%J8&kR`L<2#F1wV!5&uw3L;=KW@1?tyLFFB^IHegGW4-7C<xa=l#QrkqPoLF$3UQcgmdoHaMWQu+P2FOL<t>COsN?v5s7Z@Q-Cm>~Ca$>4id=M9{fqeTU#_;|DrdYvd7A>QC}~1|qlJn~Poy5zoWd{hcL*gonKLUA`+Q9aRNPym<)hlNM`=0z4RNldyfG*R*~tT<>8%gBp(|pA))6=uov;_e41l^C2tbX(;uy`dhVZ{oZX`<zbIvF8;-FXKbM6PJ94|feWJ+ViTonh#lXm$@XJSfU0?clV$aRx3j-&PE|6=cgyIMtWmRz>j8aB)e3zB8xOAqWNJ!WNje;3G&&r27^7pY&r<zi95EJL-epy&7I(nC#T7&^U%?0(au%fiolNp7bWTD}RoTY>)2L#WFxG^lKso{}-qrA#!^pFT_ipD3`L=}t>~1DxWFAfekmO2pBv4AJ-x|`nt(XedK4P!S9D7;bSzut`d_v|oHvvQG^9Ogfd9r^s##s?g4V+25Kz$D<p9R+YRhbMn(O+Vg<sK4s?Z_Rcg;@ng(_+Za1KgCsY#W?f;1Fg*Z?5d!ak%mYWY2B-1n_V$rQ*SlZD25fbsFcP_HE5~<lvQ_prp7wP9SM^R;49iUos|ApP0vo%Q|76s8@EC0@vdOq?3qeycgVw3ufGcp;v)gHg9Hf(*U{jkW0rO&B7S<D2%F0G_rlkV7uvl5#iLJnmz72B1a@VM@2a1wsnUFXv-&rdm}2DoEe`XPsA9v*IgokxX+H*jCK%T&!)!Dlhp4N7*g4+nN40(wakUeDd@^UO^X+}KaMOIPMlv_iN(%DM5xy88wVn1KY)BIoh+kDcH`D<V-fp$d@m}_{UOOnr$P`}a<`?zL+Po*Z7QX8io#dZqTqB`0*G>#ivYU53>8U%Bz6GQKrT3}Aa&f10Hq<Tqp%9V{l90_9Q5RmVyqhFthz<em`1`bI9>`f3VUX<*gX0rZ+oHd^ecPGu@gnjBJqK*xH)SV_pWtI2u6>crL~u`=AWDhYKxgK1J+|@fF-M&^=IfhMXNn&TmxFIT)WDD(P3wV?IF(|rjDh^ZbFUP#Pf0mFUG|LYvS`DEpw&md!bt$zWde7t}SHi&;@QQ@NP%8EKei@naP2PR_FW9SRXAfFVcu?jZkk-Z)rW#8r@-o*B-{nI!{P1v!pWuP?+>6lGX)2J%EHyLYdR1>4x0p;dkaL$*F|#%zB9STXo|&I1ELzqm}lELPxE(m-#v&$=~H8&9{4tI@OlU4fCGN_XGWiObHOcET=wRkrSqL690VJHTV<=dRP-$dGFjsu>kmb$PPp04s;R|^fqCfD35;zWAd>q`R0L)0A)vH=Xr9zOes$TOIr%RgQUVTJi_jq7O&fL9fXwM0k(kAPpW9gn^q!%HDJ15HF2X90MKQ(^aT&)`SD#@KfL55coRtKdcqIlku$&vp<+Z$o-S*WygQ{I>GeRy=vK3B428CwPAt8&VvL*HAr~DTPl2<|_$pySlBB|BUx@pNA=V{c-JjiU+Qwkn{s^+(KTI|P<bGRC$Aks@v+Q}FGPGh-b>P)kIzi0la`_M{!%&lF8xl~+6JMDz1=SaIW9Q$bw<*>)nUm3r_cX@*2!*dHDlzUK<B&kVP0B-=+9~d_NeT88>eBtK-j$L<2V%OrZ|U7T$X|$8KeYSzxzyJzGzcYk>_qsCy4rWd^FcCX0|+@)VXEIJ^@A?8QZb9&j>XJJW8-BDrb1?*BgYsp484>i*6NYZhpdmA9;J>6<e5II;ld1tv@w)2k`!hKuZvnj>J;(AVJ~3%JIP}C?}D{i>jkr4uc+h#{BW^%ygSebXHfN*dNboNAZzR)UH6Mhx4oT13e<9Hw@Dm>+Qju`BU+5|&at~Y`v^EV{;gxREa`Vma2h`8OM<ESBgCf+)1${gx?h<^Sogkn(77G`<&Bz47Jt^}iW%v-Kg&2mi18<iD?XM&!W_}v7s(Vw>z4L7XY%%4je41#zwioe5YDw0Y_Ecqy~z%ZEE%xiO?^04m!>Q91`3wykBt4}f`PkplJSF1)Bl90DOMr-XVUf2#7+2raj-r<ZDIHX-mwk`(GNLcEOaRFMJYk3(xeLHL>-R(kM4ca_Z+WAM`fk_cWc3);zs`ZVFWx^E{oKKba&<^asLIo!bk1n`?MA<QOY)BzmCGaYOI~NjQNwo#~&QS0gcsM=>M4hdxWZ2L9PJ=%~LHu00Rt|fF90=XNSSg{=0=6RJIl5R!VF|4J8XjaJOzR^Z)-dTurod3hdi@j|n^r8p(L#VLh(!tQy|xOt>aem)0n?G~rSd#^`A3C_s$V!Q&F2zvkzJS3Tzopv+1FTK{%NzA{Mj)jt*ScUudm4cwP-8>txp!B@N7(DvR>L<4%3G6vNvgB#aX+Og{I*Be#KQd@}oH&u!_H^D?#eO(vZg+&jrJTRyKcxH%-d#eEVzlT3>$ofdIFdm`RYfAGIW`yJti+`pA>jMZ-jlT`ciJl=_LlA)mXeTwmU%;svZ3lo!w=@C?X=jEkM!vy>)YJ=wuKriv^c)J{RaXarz@W%#m)brfKWe|TqJ|=o@?1ddAIn2j0s2GoF3BHOEg<xr%s+6REbMDR(>i)un=rZ%SO_p58=G@%_!vZ~V?i1a>0%bBFkGwX%Uc2yd-qG+&#Q6OjuXq?E&$RIZ+N{y#j5-VR{OP97)}?&=jqs^BT+;6?=;Oe*wdl@Ni@rnbv4?rCT;%3(3~z{`q@p%K5NhD4X@rOr0*E_Qym2!Fy^z8*H_G2_=t&jdmKWZI-lCLOQRXq76|ZKCnup6QiSOup$;Ibg>b5l)KGxUy29JtlZ=VEehz+ifcjo*XkH%C^!+OF-YtovxlBt2NMePXgx-6lAt?_pSKAh1i)g$YNt2D?#kmn&Jj6guJl?lt4Po!njpBAQo9J#4)^{ylFO80|phMs*l9<|}8;#r+s>1+2Z3VzZZ>nzViR;ikW9<0+_SjLx-}`tuU+A8<An(~l3k2Zgm?@{XOfGrfIq`b;iH5md`XQkPAVCow)@3X&TBmh9VxyC<Z2A>SE_tHL@@Jk5d6m=}Fl<w0iGjp*D2P~A6&?^5MR>x)&$gKI_$4yA9sC-AYJvg{k1%~Fvu0!&&%sU89-~uG3MWr36_Xw%nFYyRt-~P$Z})j;%?n^7w{SY;ZMY~qgEKA-^qhu2FKnrobTCzmCNV4YaDEdJ&zvjKikoW~(N0BAeD;m6bG)du5nkq_%LhJl5L)4t0VIDzXs*XRE@xi+tcMf?BM?f2RGGQh{);QYuV}587361#ory*(S=3@!N{$C-49XEVKUB#P7HxK!_oE4$`x%j01UFh_mg#gM=K-|v<eKbgH6t?dK8lz@P+stsmHtDGFqvKW@nAWmMJxYbayiXr{x9;5U|zIvKro{}O4nFc%Yew}V^~Ikx@<xDj6WO6${B<!56X;NmXBEtE30@LA=Ve_AfD)%lQD&!c_+9Y?eV}FGcl(ND>6rTV0hgi+2M+|8--3xA6j!Z^PUSs$b!;&6Q*xmIk?E*G3y<jX`p8~*r0cbC$#s<3>LQY2xlmBgfcf{hniN|vajHTOoj$+n$8AW4{)MGjeO?&*9gaB$;glAwp9r^jVROv-=|#N@mUx$B2%|>P7n$F^#CpF8-*>KO*mf2PJhL4>PhIsZd`a3$;05mSdO&$*%(GSTub>UPa9YZ`qXZnO)UkG?Y(F1rN0xH*LixTW>IIkbx__tK(IkmY~H>TWv8i2x#>R8<-{_gc&8F4<s(~W0OgV(bnA3!eV=iDM62a;xwvE7k8-pIjX;QVa-xXg4^gA(MX1GNGhxiAmGE~aWP@3jiEi$?b2urnFFBqHQL+E&Ev57KnIg3>k|-Jp<Rm}FnN+JUT*9)CrtW(|u8KkYLLa*ef#?fU;X-4q5XYczjcwjK#bIL9?{N<|91Ku=944tXZKlB`r(tnBiJKm#McqDbkm91cY_)@SIbyQJ=B7lv-$6rlbyiCER?u!rF7Rl%n}hJhtx2&*%zEvN;|E#m-y>jIY|1HknY|ai4C_bUvX#kWJm0*tkT8K|ZAl{S=ZxVzzX6>qLRu3sIyV=+aRXi9_Z|;g2(m2*Rc>Y{2F<xcI$ddo&uIr~nHVAxXe~<9tlS9SA_?^2<0uvT1q%#_92?~$YIMbxF1NuSmc_jU(%*_I6?lqvU916G4Cr%j!IT$bqWi+7Hdmc!5XGF~Z`V@rdb#EnL!T)H2>Z!3k)mA6e*#Rk?PdAJ#|u8_?Ij_zA(r`9LLwN6c__I!OG9L<;nYbSZp0P|1c|$4c%3{T8QQa&`Oe)=7?0Sh&ETli)YnLA&pMV|P$6{^j;qQU$4dCc?b?(qUq7*v*OfpTc!_?RF@5*K`$+1FPwY-Lc9bKO@8n64b5VIH@n*mW&sgY>Z+gX3f>IIRrMzO4&R*>R{mb>1bS!42M2S;;rN=NtDLaxH#paa~z%iXyI)Ya_sfl#5d7RaBlX%~7FV3YvAuV?G_I?4Hy5-5*_D&sAmwcMt(TXQP=_dN5Q({x!)n0f1T*WRswvF1^w!l0R%eO%%kcwOXuvT<tEl*@31j~jgOt=MSd!zxC2LVrtwRpu$z6z~l5tvLR_y)%i9`3Xn07E}<DSv=+-$K_U>>#4|TV2eP;gvgcDa|Err@4&j<RDDWIzG?>%V=yl4qs>+?bQ<AXW}{(j(rJ%m=LfeCkH`YGk}(;on?~>{lzo@nhT4ar?&mfR$Kz97ny<0Nck{VpLiIB*BnJqncWSLy>w^*3X~@zh3%B|VihbR0u4?1P8BHzf*wN~C0wrAp(hNqvxOrpr|Hgh>lnLZG%SP9hDr$tpKf;})PpU(gF~SrS88$wA%)^?CI9p|Kp(%>t=a=_+E3Nw#TV1U7h)QA^Hp82TH+Kw_g)TLA<XX%3Kec=<*q^vR@#rKo`q`We|&P2`9_9PN*WFIWL6Y&xu)*~xa>(Q+U)CLaG5hPAaf%C58#ft2)$<1@&)Q39)X`G`r~jRkl3)}`$@yV{;<k)$*TmEHj``$4%Uo}xMpFi`pcl;4Wr-wLbi5~7?ReWIG4oEGpD8h;2n5s4EHiFz<0>oo|HhakWKF;l!b-DJC9ovZFMsTMEtFFlIHCfad^i?-TA53Hp|yBHlDjC#DKutXTc+Npe?I#LKTD`GEU8d{uu#QcG-K)1$Hb)A)<_?DB<V7-Lxhbl<`}-ws{zL2n~&pR;3%Cuz24A!Aw?QnM(L+4@D={{Z*I#kh_?2ti;7|L4V&Leq0#|SA=xU`eRoi1$Vb9r@NoX&s+11#q&!2i!Z2;7&6~}-J~Np-Oj%fDDlqUTlLL$6dlc%e>VX_2*>Mb1!UMmvK1kTLknU%L-b+_P>1i*6jMigxYsJ)`K)9{{k{&O`%g<20eQ=H#J;PQ%UGr?cj?O_fRBB>K#UoCX8=0m0pMp1Ea=sXc1~LO-R$NhLp|irCJ0n+WArO~0X4jc2Xm18Ltp?JQY`|04eGb3cT7;P%YXGl`)%Ch+EpkLAb8afA^4M7?MjY}0W%^-Z=xElmsHsd_=WsSv_AHwP|R)|Ng9OvG6d8Q8}Qx@&W?gS^I_BI3IfceB_P2vJYak})FLp80O1u-hTv2%pUc_c6);Vbz!Sm@xNtho5gY&5q6-4ad~1EAX#kK0!w3O8H);XCofH$4>{3q;T{5PuNIAa@*b#R`(@a+f<{Ot)_#yCDC^R$xRy1Z5z-Kx4!hovYn<|q`DJ3a+C)6L@TmW4FU;q`uPEHjRlPEndw}Gm<hK#M0J!6$1|3X2XX-#Gp#Eb3CJ&m4u%!L+C-uc{i7^{mPhpW>RFHwKNGjkI+#3iH;i63myF&f<^+ue2JQ1CEh8UNKWhAMV;ju;)^id9AvOK?FHo#|JTF%G-KXkN~SOsR2@hVpoFYnDff{=%Pb7_y?CkNV062oottJFZBULg^xSi?q%vAsWuawV$I-^u_w3w2R9RRcZ3aP-vEl*}0Kq^q~|dMwPEQbq0>Gihs!-QW_=^ZX)A>6f!at^r>s#N)t&V5>+(ZeGJu9D^+QxMj^W~ltM{rc3#6t%}S_aZ`+qeWnymN9P0n9WsvHGj7(91YV7)?lGn7oq{_33ypISgC=_O33IGQO0W&}#NT^0FXs{>SA)$t(H8UoWDOVT&jJk!4c7@J!xRJ?Q_@$D|x=B<KKK!qmIf_s6T?-Q7YOcojL-W(NqO-ahdmD?K#&yw%v{FSUN}wgJQdti4qL>1Llen@fyY8~kM2ljSQN|$RkSQ6FKmrLxf`TL|NTCB&V=<?TdFF7z6}pL<tGx@UiFw=%iW*Iq7x&kFS1hZ6<NNj8MLVb-RGB{Ax1iY~Xrt9y&d-I;9&F+w-(4j)or5mILWAyzq|XI_jk_GRL_EF!R3mtRT-##FKpD5?Ye9r=Rlrx^wq?+ty_noAGsGje?mb*J|1HdQ9kfpf1OlYUBR>RMQE{%J78C&qhU?^I0xOc?o}JXl$QpNE)e&Ad?lIeCjE>fIezkt{1GH1&lSP{XHu@V0(ftfLDjw)@-}@c#Xbi%YMQo&)FIj*be=cNxJmuNYvPIs{U55LSF1XQ?b+wR}6UJt!Cg*qF5B@#XYT|y1O`xM%%tAw@(wS8p<sT?-xC#evO#me1C&9{xW~+rE9AO)G4$q=`oHD;2JH^g$$e~H7wCpuZ$B>WuQRtOTKdki~7B5YU@HN5At3+f-xt2NG{DUxO%ls+Jrpell{E8^i9|%xLj_rCu?CW|DSa!GC{Cdo|maf<S&HCwK*M>ABRsWSbuZx^(FBc`|QN3+ndo@b!&%x<)^CJz{A>=nMuA8Nnpc~s00=~56GUr!v3S#~(esnmJ2Sq_L+Cl#ykS<FHW&on=W#2k$<%Nz7Rq?s_n{MS-V6X(Vj?0N5>}p$gg*7C6JzLJU?@B@m#gapThV`hbS-m)lMAiY1<{hfRMyn27Nl<g3*#oMPxWYa_F%W{9N_|mUTC1X$Nk?oQ8=sdy5}}!kLi8?-rVSDyDoapqr)7j*twyWNwI*2qnlHu<Wj^3`?${5MUX21LlONugVA<uYZk%$Q=HlMtV*hNh_>|uhpDE8jaU;%|RmH$1LsqcRI*G54Lp%p0NM=@6>X?toTTHZ>Sfj($Nr!9}$LE^0AXjTZC=XSRcL7cwLp>6M*RA)VsHw~|tOZw$AbFxD&&IgmJTXyh?>)68DDv@)(hC4L&da4e^LgBe|8un6FCle?{aeQZz-=|SLq$v+1(L4>T>^^#RZ5V^@D7XpRmI>n>f2o4srvIg{#}!E1u_&c7R<93z4zx3Qo~VIJq9mXZ$n=`1r@GBo)Ea|cqATGO|8;9O4Mort#+#nq)CG&I}b(jz!~-IPTYH)ZND?hEr6Q6>y%0UR?lyrcHMU^fJ8=gxxY)N9#cT%njxLKK@`JZkc}}!N(<ThY22xq_i*ByP)=}GMV6rPMd3d$ghMb)*uV3!dzp`_xZJp(M@GdlnC`cI?Y+_5W@32+jAWc=vyOH+ewNuezAG3(^e-~+wYNr>aSD_Ip3pj!z-zD->~7ai#}I%^^tcJl{NK#Sm;tC8i8|K5%>uyyAVm?aw$uCZ;#&qk0Em8-ZvCD&&1*3VmyhSWL@XMo;!6u4yVp*ozWnZfh(UL^zVz5(4c}X-_gQ+(uY(P)2&vF;0?RJ9d30#XpUeb*E*U?j+5<6K@*_4`j<UqM!agdtNxqR$pG<lPCA`x2HU<J6Q22>yMMwaHVvWpKk)pN8sE7O5Ie%#FPVjTkyh>&S3Yy@ZVbxvBraz&L++z;rOFlL9nSb&Cq3BCy1iiN6fV>)?-rl5qb}p|*h9##SDKe}*Fv>>^<fpT&+~&k9CgFk8x*c>p0A>|NAn+JHbX{A37p&{Am|kKb)eYj2BBYe7qW&0L92R|((>(w{05t%w-LZeTcx)l(W$RPps~v8f$I4_(##DSdt0=`hf8@FjXDXkje0sxHx_M2Q5RDQ9rwF%%^e{ZKN}53ec-HwJA_9@0%afq)lDa?-TCNZ(2kjQ#V9`YTGKDaTg%H@SM`5!+fVY5blOAj2WPI(YQqmNE^B&mM8CyJabVA*})|mRl58he-YMb%Zvx1*?f2-fG&H1{$_qto1slE6Eb9U_Rc{-)j{{t=kIzRu!0kYH48Q(2#_LuOo#ONxqv$Y!^uW61+5Cg-@ci9_5eG+vI2G<}fnf4{<xB+0|$S|2nWaS$<ne7^vlAa1Xf|IDi#WhJvh2g>wgdtfH1VN6Y2=Q1wa)2}lV<>|{3KEA15fTv*kw8R5K?;(j&;fQbW*SaAQY=fIN1g`z)u3waY2t!kc$L-z6JyP>Ej3`&JQYuD!oN@>Ejxh_QynBaaFQ$cJ(4dR_s~H(LvP8}ZhUPsd&4oqv|zv&tSOznAK~P*J*S?qFFMM+bB^Tl4mzU4a5HWK5=!0;yM^ix#mc@ZV|=iOX@F-lOtIpB<Ac>hM8}HZP`I+F6(ZgB6S<e5?!nc@K|%7W5Bmckt^b+wJ?Cc!sAuo%O!pd^23Eake%Gs>b~yca<WT5z#wGQvtim#;9@XPD(R9jkqQOR7N8(~LX5SY{iYtiR(Y9=Y6rCX|pZhh}K`l4?t7m=PeEeRMtlKnD)RUT;Fuza^5VfHhQOMc7Bs9S8-9ul#7k%r#`n<hlzw_v1s{sokJq-kYZAdka%fc)8?v_kqJ6cQ}GfRctCT)b+>|q!j)c^iUNfFjsiX*pv*7t~CZera*Zw?M(HTxfRx)bX~@xB+wOMIz7EK3rfYq)0Q$gg<Py<E8oyDhizn%uxl(~-8H!B(=E(WtruObpQSBF&2kDHza$t7vXb5(1K#H1Zlgk(}AUHTj2Q!?z1uE)z-WJkCzJD#xe~WRUtPCT7Kf<v`Ro<#Q1}!YTx^t_dc;HNv@QPSkNH>cVB5lGD{T1m;^&yW&vSG9Zh9?fUs_ngR>-)9-HqBtGo*IMyO`bbFTF?8@6Kl`qmeT=w1OaK}@D4I)wk(m*5R<%}8gh;^jWSez{Q?1%#Cu*`tk8iw|DT?Jf<_1Ne4U~Z|@rzd41d1ZiuS<l)?z3_nr<u}=0HxrCKY<HjNGb%UH80GWxwG#n|n`azGNcX+nu=!Z?h2=V9dt}Tu#G%e{VujwaG{+8{3<3R0F!Z``ENSvGD=3K-B|M<c2C399tW(!}F;fvB*(@&MC6^~dL<Q|df%c{++WU9okq~&^|6B`g5fV-C*%T9dC}&-%rieZchRuY2G|;e+{TAzkylw6ajX7CPSV;<BJ85S2FBK*yQ<V{?KWU5V@}(v%YJUr9Z}NOtqioQA9@wAn7Xg6q&}|W9>@Q0o+ClXLCe<5f@=U`?kTx%FDDvR<_QHC@?wEOPpl{yLz3-HrxhyBU9w!YTK0_ukkJ@(+h1=j|K`5{hDo6wVR4~^LvF4&k+V%lhIL7-US5A4w%sLSA7CLJN@{k>19cV{{C*6kdZ2C#tgEuYin+GEQ;;^f!%@WR5mNQv|bRNnr%=h8gLRzRQ<{8nQj&Q_Qp+d9*0dvFVofrvbY9a0QY|7w^ry2w$>`(bJi7Fk=c^_&3y@EkFM$_;Zf5HrE2tqE)v2tY7OQ6^Xc1B&b7Mg{uH7xNOVq_&}Ul{NvtYj_Hb?7QwfQS=x@M|@<>Z^sCixTo9Z|bP&nj^@{v!jHRT`(8Hc3}G!WSD9I3g@68+<ljY38rZz!8Se%V96zwMKd=-<)5gsah;!ulU9y@)Ij^VhVh{=94>c9Slr%l0fUMoKMeltN^mRpk1g2qKH6|qq+Dn9of09g5rF6FAHZhV1N1C-4WYy#aCS5m4UEA(1@^ueM5U=l6p;F+#I(qiKXgl60<_UE1YUvf0_vq8DT8ARrzMc=&zaxXe-7baLVEkx#v6~o%bn5J7+FDi{>z}iYA+)M%I+rs2T2^%$5p%@*sXQ8-j{-3-lW6+%$><lwjI?Hv0otPYIl^X+%l~@x#M|;uyghfrPmFWu9n}!PtF}qqPV_=K_ITV<nwg~&#%{%;u1?<iWpfb#(q)g&f*CcQm<peoVZCDbIZoc^Vo|QC%(%;1%UxFf@p|jnKs8@OorrS_(Kz0WEx)s|Bay16O+7ig~9inpO{f`P#y!Q?SrpYAL0TQSbIpM|Gq3h-Z@J12zadFxudb?5x{KZ1!83)x9TTt3?uocx;L7D#KoK}La2s;h6LjD0dS)mx1zJe0zt(>VGuOf0AV*0L9$MQRGhT>Yq$DQ%4U8jr~Bj~IZus;^90xzXQSJzh|~>P{g29zv>5-HJdvikk`08@Nqeq}L4=VuQh$hkN}NkH=pXE@V3ubN3;&eOGtaG5&@(*~oh|C)MYNp4fms0i_?2W#cmSp;f+66TZHTBgGFH=U=2j#B7+`*714-nzWRq+Fl)(&R7%v2T0DJ&+0OzJ;l<PdtQ&XI94r<;qpPd_frl`G;iA1DkSCE>hsWLCMT2hltQ76+BMO7xIP2-q~BI;F}Qa7P)Qkem=rZ8Kk;!KmOWTojvtEF$fcedC%9Y;~r1<Y2e-f36E?0r@DxMv*oaw`Kh^DQ83K?Xtq;NLvEyb2IT7M?Ly@4f!n#W*1p28ca1PCkw#qSw<Xnwo6OG92xqi!M4{*x!sV>ChZLj+++sh({=V{mIAncx2kc@p!K($FXG^m!h{2KtClpW<sBsRO*64m032})`HPIq~)S@NK2WxFqbkt-6NtY?`YKKzkO=t3D;KPSO`@qgC|y)`IRoMrww3NXn6{s${*l+xs2mA?+RR#NPFAsS5tL<`U!Fvf1f?`$Ke}ZFNgWV|A2q5!(Iq}-+g#+2%~cO58eHH!RNZ4RPVsgGD!A7Y{83h`g+dayXW1-ux!74z2_Dee0$$EJ{^aa9O!)@4wp%hvGuB5O9xiWh4?uKpYy!$<3Q_H?~D%Lx`TGhdanFqNtAgN@4r!Pc|y-2*8bfaYz()hD?nm846T_Nc=bRRzic&}Z3kAa`?^ZX9v2!iL)Vq`<{rzsWxabkoxF?v_wT(iu4d3L-q+rD16-Z`0);22BO8lGl0uEf6EP4VAQQ)95^*RR$&lcl4?|({iEt1RBRUR6c#bIJh#?{+5{QV1CP^|J)i?RA`9&Fhu~m5RFb)W^qa4?r%RL7KPMyh8^AZkahRkc9J;Q`5XZuoO>6I>a%4G64FCVRCWVnKt4;)@*A4p`Jr{MPoFKQLL{uim0+2a`gcy0+{U_^6rAclB7hWF>eza-wnvI)EWA0WH}8X5bu5fz(X1m%L`5KX^VZs;_vSbI9_{PrrS+x8_HOVC8qRABWv)roB4<TnWj-=yJrzQDfd+a(K5L=W0p<P+{kDq-5IKVL*P*ad0yjn9*++qB12Zy1|g7}d0e^huK7Jh`2_axpN@h<SLikl^cwSSiQgDgttfphGgvMWjoH#pQ>UJdS%TyXDY<s$!vVSnB%|3PnQF5ncdQ3CoPCLYX$Y=2KQpg7lWxDO7*2Lkqm#!X@iUrHau$RpromGt8<gwEm5L-cO1^=LhJtswx3=gfRIP=>}f7((jrj5$ooVPKVE8xg0>kIH^MRIm!&+8a@$Z&D`pp1M=@bLnh)*?rKI+AWHXAh+r{>%Vdk?(jZ0}y30x=kYN2wl7Y_+$BQ#KhFKrgN^g|B3&N?TU2zRt2Gc9nF56iX`tXP#;p?<37oXmF;Xg;?wYX#qLxBpj(1!0`RZs_GLyrH~GP?<a=!uxG>X7m_;Q)X5W}Zf%giA|54AK|@l*Fp4R%PXlyddA4C5})Ufkv#3l9^<$L0Kpwpzy1_-E8DG&~7Kf`s@Yp@j>$Hna0x2jw4JP=3EmJ1eWSRZgrp<NaN8LSmk%X^12*m(Rm2gbB;aUGUe?GbOUu87hta?h>4UPjE7`%GCe4yLVT?d=Dvej1{g|+xHB(W*@RGlaTk*Mi=Vk4ENPD{ddGGE=E&xZlU~Rrf`%M&daf{zW@j!)44Tr~;DkV~XYBBI4g#u&FgxlD));M3QlZK;)c@ob)&#1KZ`b3qUAU5bYKGznEjcMz;q*g@BbwO^Eiz^|SDN?;K6UcV1Vo(q_fAVuvPQ?Q!pNtwWy$Qz(uG1ZaRN?cyRog&@OtV6*lekns(}w&jD+S2f*Z#Rh38paJpgkwcTqdFC4uuf#wzliA(IG-MvCWxoXUTCXakvs9VnvCcxmLvx0VY&KQ@V>G^*Wr)FYbnA`7G6Ov3)`2xv^$1YjtZ&*vwB>T(+g2nu=3fx0AXe4O=(WvHE_QfO6F8^MZP4SdG^a|Rwog}5KXAqvynkHD$>u_*6{CLbPu%>QEG<Ez$>;QFzC9B7=Zy&4MY`5K|f^+*fEh{|PHLsMdi&MHRoLIO`C#_1a~@SHqtBls8*q3UlCB~<pbXy-YwbE})0K$+YQ#_G8qq{^dPPO5Q*&JeSHA^aJS55BnQa8Fuu_LGy+I<gPr9$+-eNyi@m*<N87mF?8(JJ;ed*Gg){$eR2aB;+FK1Lg=XZp8pL^Jqvn-i;mqXGf|@?%N&Nk&}veOpclY#ijx^xd1RVgWsolj5!8lOIw=#PX_0vfUjK@@oDg_osi6`!S>+O%^AleLDz1#fQXP%ER<FjD2u!#RL;vKw_?adzb;rt{$x^AD;F40h`Hs(rrA34c9w=(N5Gtu(9Nd@2mV%^W~OE)l1@NGe^)b50|vy18em-_p!hzIINH?QMUxF>d<>D6w(T#0JUW^nt>a^_5c6snIUB;+8Hp$ZJz@M19UI8o#XxXM<*M4zo@%U|I-%74Ueh&d@NMaJMFvk#k6s7az!6)a)E7gXcjBmC_meBUqqT4M46~bw>1C2C#(w)|rp`jCP$eCoTlc|3Psf-_I&=R?m{VI&p@Zb^?x<4i-92Nkx_4n>QWyfTfe2%274E;DzD}Dc>3{Rz(!5#BN{@Q4AQ~nUuExw|GW5bwQ0lyv15r>j2>|o?#qsL=ov=NmqO)UUnhW~HMv9Q;s2xq3X*5|*1dkK2dasc!4teR4b+IHbs4Z0Xog(l^$q@Y`DM!amy24ul31~!l5lJanx1k-XX|zQY4hl=EO?6)0pz(NXw8>3|*Ej&J25p)h4yxQ<B0Cl@VRsetQ)DcPtEhO2Ntcv3eMzz@K8wnQ2dV6TjU1eo{O3Yj8IvqdnNKY<*O<~e`Ah^$4mVe*+>%-9dXK^=5DAyS`H$R0i_2h`HgK=2N=EjDJ%#_l0)AipZjhx<XHJLe4bTZUIlv`_Rm|A@qndM5c?ApCRhYr-xc|8rLdHc;L_#6ms*TI3Ilh7EW5AL66Fe#xJNsBEbtc+LC1Ch`HWYtca7}BEg<Y7g1J{2s2G0xh^SJ&qiXMh)>)n{hvz>(aYCLV=UeU-Z6`P$*7XH)IlhVDAV^1$Ij!&nbfi*7Wcg)`me=~$)P@Y&;vy0Tpb7=?iD`0kb%s*6Tdz2ILi$ydJv6TZ(-Pm`3eflPD)E8$uyQ;ThN-~Lq(LOpEf^5%XR3M6}4XF+H%HWTG=Lu1voF{kNqDNvbc4`SFPXRud`g(G&)PQ;Y%O{40z>AR`+xdLdyj6Ijm6Yt-Lo7>XOz4^X?cu2;dlW9ae*S}TRF_qE7{DAQE!b*^T-Q29A?wY`iBWq8ElPweOGYkd2iYMbK;C0+Xe5agTANBmMHkUGAUY<4y{{mJAmV}tvsM5HHQE8r>7Rt4ub7?wqr4kGYvTrH;e3<YMbn>PrWwhxMv~gVppqac%ce|p;;m=>k?h)$gp+^Vu|_P|{$E1C?OoZAw}a*Llb3;gIfm6PS}TT|Xom!c9T~@0zV?a{16Oxy%@poffg5_eKByhRn!5mp_1XMS(Cm;|?9fzx1zPWSVj}5~y{ZPAE*>H@_h9Fu3oqdWYZ&R4Cma;7ETLahsZ(d}s!=#}u_nbcvOT_=L=HY0{0WC+cVg-cQFGH(Jst1YvW}QlYZS`l2x0c7q}KevD|?(hRu)q7<T?X~<1MBH%0oAR>;A}md*Zti(v=5aVYD1T&uWq|QrpOUAnRU?m5lk_-`vT5xs^HlwOhwWBI`C<+_*1fwzn>%k4xGB@g8@?GZ_n7r^bz6)a<!55ypN#1qj4b(xY>H%xmEG47(h8S2PP{c}=R-Vgz}OUo5R*91oBtjvT16pViaeDQDLUHIi9Riz-|e=UcukI@#rTQRoux^~3iCnL<NA`bn?a>`$RpW1G@MMm50F-k7*PUQ9DjMaaUh7EMO-d(69?Mv{6Xj5b(N+LhqHbS~k7z~w=Yz2ykZcr}M_o23q6_-O{i6T!Kjb{-~{>>h4Y10LkkbE4=2e;RF*5rJ{7;*q2wO@@!7T#GC`zlqyRWPyIKtN1~%!4y)nIxkt%FjP|>TH$lQgLBW>!GuUIRRQZ1riv@T3&=js0D+8<cy!W3lj`&B!fmM$7&iHp452aev<T&lSd%eAbe$1I;6zQadEvDTvsB>o@?nQEeH@g(-OL{$Hm<Jzpwa9ZY#Co>uo%D!VJz3d!Gdg0-aSpTUE_!a;SWUpEDrEShM&h4zGk~H_#xf9T~$N{GT6t~j0ab%mNYC`&fZzToB66%w7w8IIso}62G#C^VY9I<zmDH~JL>-0n+7jr(I6IfW~+@lN##LK8#}HECeX$={)c0$3f0%UQG#cZg^$bw3oYl6WbSXD=FS!wqMs{vc=`DX<~6|^AMzp&=b-#lG=8i0rRg=MA-91+0UUO}yC<ukaSJ&1FGKP5C3kF3`HExEUQpQ)s3h5AnIhvo0BE*|f_yos@j(jEfX$yul*N3j?@NG*VT19@yA}UVglc8=obDz2HJ0Gr5_C#Gn*KyUy!6aW$x=!xvSr>)5FJVX^n<`bHS-&%jHykT!0gf*Sa@ER5n+WSN)S!((2)wW_t%H5c+U45ru_kuLMm$_e-6$PVTt7{o)gLovxG*d<j`EjTj{mP9qA{myeiynvmG{pQD|g2P-iY#cFMkN{YR#@rSl^J-!1KEEId8IyAOEoad(3!Y#T#7G<P-3^-Oes`oTZwV+z9s+3d11vOHrf78PeiTO4#nF986Yv2*upi)Zc=a)GgXAk5C9E;B>yZoZ&?l7u(XqpeqhgvK@mD8hV3zv6rfhiaY|s02Yv%`P+5Ny*lii|))i_?7_l6Bj)J|4_4H(vo-6$;)%3Z<`NG7bbJc`*(@pxTC5pJZnCZ_%2uJM72A6^N>jMu+gfTn>UD2nsE9Y*fbWheyfu<cH8HnD03DxZOEzX4U+_&fQV0nmb!6|%lczWY9k-vk$g(Sn}>Dy3239-x0iGgRI?FE=pO)HQzZ=Z^!OJS;jPMxS7@{c!PhOa%K9Z8R0jhr(gDi2=pHZ7igI#;H0Cpj{yB=*w#f~Clp4ZH)kG{#E@q(>5fPDYy+jhSRvCd8Tw%I+00IaC!vU%R7)ci@&b&Aclg;$apUylLE^ADDXmCiF$@Z7)D(bVWxWwF_Rma0x(Ey<k4G-$D`3?;Wcs*;z$PfOo9w-`^0pm&3ram4Q;HAyf<eiHc41L+FL-hB4AIo67=<3?2sSnBiJ>xn#*`bDPKE;X&c3!BDn3&i~72Qfto=Bxte6Cg>ZPl@1K?DQ@HYze_zYnU~8G&pOVzCL0OeJ%ZlolAYT`Dyygi<LE+hjMZhlfV<(73objbq?klh(C{lKfD&)rnA~Z^jj_2pwo-<k8Ylm~3p6Bxv_>8#UGD+yn1Ft1v-GE?FoM4<Jk`Dyq<z=0ZbLQHdlZM^w3n<B}<8L^V*(aV~gJwJm_NDp~~kq-P<d&6`)4dD-B7D*aW?jmzlD7($VwU_qj34u!}9RRW}gz)9&BV^a_k(wY<!@`SVy5Qg-CMTL*1?TXaJ`JhAxLGjVFHj#lz5r_q9lvMx(W#O#IX(ro>0WDOsI1D5qLWB#bauHS9U7Ux5Mbesyi3F9AM2Z@y3)M_I7CI74xSLQ6+9^O`0yM!f8NgweYMYc?$y$xXty@ha9^3;<!UhgNc(Bq@CJA(eI?Vyv3UY3x|K_G&iMqvdjD)0F8idp&iIivnL83uOrh*bAsm$w76;aSs4W5ps<R}aHi=`&AS53spgpxaH78+av3i8|qOoNBA`fN1b(IpZlwmVZ@-p0V_W}9pkG1<c9K3>er-tz9e<WzQyYo%^4YM&=$?D3r$Hoy8JdusMlUajgJu}-G&H<>dL=7{a}$7jwoQ8C*Udn(6nygY<hwpJ=cbt=Mmus@9;?k3j=SJ$)EBvb3I)@c%MqsciFArL51w;45+L`Txl6KP#a2w^z)ty@}n@Q&QssM^ic0ir>v1<hP+{aoG2>TESRG2WvpWr}?#HmdsR@1s83UEK@QyE0yF3^3F8=x%gng{rO}KUq`ZpL>RXZ{dKo7H+LBE4FrppGkS~{~xo(8kf*Ao&6+Bm6A_aemAdGnVbI13MemCVTOyoMVS@X{nfS0I0vJdEMu`voC6roe=CT+2SwV2V3xScmi8umR$TV%#>j1C@G-zahwjFwwvB$Km{NBgEA(ioT)r4NT)HYZ+sa&wtkP8FhMU+GN4*a@DH-?Onry_2BgYmqTrx3MhlrV0`!zKxNHaaF$Z1MC+Lc^JMh65POMsE<xYp7_0{L*%aU7LkLIb&vmLOr+I@Owz))I)?)soh1P%fi!mV3B((75nnt-mh})%66YN=YpOOm6D3RcLiZnAn-Pk|OJTUeGS4-k8tt=db!|cXj#F%wK%>XZz>xN*B{LJ!K~!W6JQN89^?XGi6JyQZy(9U8(HpfQcB<%@{v+QdQq7I#g|j|IF>1$rvK{N~Zm(yxyOkz1+;1DOMFm&f_m}>w~Y`eb)Bf_kYi9MaHfxKlK&AIq}N>I8ILAp18AJ?wHh3VT6B_@5%%(KejLP?9A=^Vg>`*v({(a?y$?*u0&k!m8sV=?y}~eDUnQ_KvXfEDMM%iVyzy9j;TyBrwIpQh+QXOFt?YNo(|FMyPBmoDz7eWUJYw%Ruf_VYcXfKa4E=AnV_V;%;)81`rh5j6rXLfUF~#tN9|?{mHU+`bC#OPFdk*ZXN!-#(l%RP^yPidOwG=`b(I}Z1>2O5hllp|J5$!}D>rdhB_}V##esC!)4CFIk)f||FCF<4)wTs1nPvoJtlW_m4nX04n0A?9y>_8e#+8aOU0Frishn*f<Vjp1k275S{69iKEXk;L>B?0M)Xzlxw?ypHH11MdTvWXD5TQvKK2t5K)F6}%WuYn<zIrwS-fAirD4(cNMj!}UA~+&pq`^#tOhbV(w=xQ3LPbS|lk2Y-RsOB2Zd9Mg%y`{@J1RmxlAkkIyp;Cds#KL}Reqv2ZZww`Hk_k?QFjn|fP;Wuz$h5Fj<`Tv1MW4l)q0wbh$4%mSr(dAawJW192N*5PnR<}_7F;xyF7c&his@vh0+X{OUoRy*G8v80pfg6I?utxix?vZNk;Yl2?7A^CguZmK9D0Sdor$wz5px$A_+jsKxru$5R#m-*lf*tuuw=i3ldJlPzGoMCqfgHMFNY~lzcP^1`-YnILJ^SKptpfMX3o&o%2z7K3&mcc~Z~PL{WlL!HC78t&rhbED7<tN!qJwRSl{zxe8vPLQ35dqWcO>lvD*(p+P8pD_}~20(^8zlA*++M6YZOZe_Mx%>kMlq<s$*9}m2@#?cxF>ZZ#`TvQtSL`dz=>VeYZI8O`dc<`iqpjBDX(THU|Do7LuiYS?w3J1bW8U}*9Noyu;lF=mSFGZM;#HbMi(35tx%*IButh)r|K$C40&qOjn$)Zsfj>ScR3kMH}gQQRNoI|N#yPEj95K5Pef?j^4CnM)!R&-XA0z#7u0FyA-I1pIKV}KAfCLZpN<di0j9102zhxF`R&COO32Sfoum5xTaI1Ua>$c9Gc5?w1ufC!V8Cg~Uil$xjnmYQO>0dxT4Pyiepl1&5>c|;`0K`7S;bRvt=ijCyN_$(T!pbmmY8UzLq49I{$1`rScN)q6@4=nBjsNmUkxkZ*@4u}OmS<Nkaq#-(g;_d;C1mSleDrMzWIgXvvzY!&g1@g3A|J)r8EtV9bVGQd-a`TD;F7|TZh`tTM;R6+TZ6SD>yR#BuRN&)HcAdcj2k))=NR>%OFL6Az6=MwUERk5x$r5UemOOjJ_6@`Xe(}IRpima>uzJwTk4<gRc}43~CBvPyH1{pubK$DIyJkC6d<Qb87n8f6;<jwck`a~|_yY+toMxYVNj6cbHKURT#14T7OSSy#4uF~i_tjQWtKVaE_Z~9_R#d4ez^-uliF2TID&r#PBLx<^Xg#2l*?@C>^(|`oaQN^9hC2E<oki}pGbE&G21c&@vf1jkA&zN~E81DRHW|3&!x?C>RrWi#NU|$4FZY?}tg{*$o^1bb3!?M5+G{4_zrhw6n-dZwbyKKH<RI#dCU=P$1IJ+(_WLE;y2Q;cs*>u4YgZ|CHCV$XN-@IjTZ$0@SyJ_B|Al69PQBs15gv5ys%U3~T{%X(bXB`lEe2OHRw8I!Eo!W6Bm~FN;8t7Wa{McgHWj}>6ZAt5;;Q(S{Y|dB6YP6npenao)sl>!_d@kC*2*1N*GO4wQiO=GC$M%PF9fvRt#w@iPh6O#VrGIx3i9GpqC)_vt+D6?+!Toz^+f(6m$H$CEbR>Pl0Y0U4uQM>HH>u#GDbmj`@Hr41=|O7Ykx;VMVzS;cGsLc6|HmR1Ds<oNr34*^fi*68-SCmaYmrH2vEY$RYB|FBDl~n09*w8!MS{knB_w-OgdCg8*ufuz83SSW|T`~&8{MOL<|ddh-xw(YuolcnGj=@n!4#|k`p0~niJS3g(a*WX4ee1LMo<OqB_q<X*RJ}_ELP2B2dYdu~c{oS932=7+kRauNCbIJ|iLS0n*`e%KF7vNjTs)5r$=UU;MAj=l-cJlUkNUWc6!&4h|pV(t#9dXuwhem1>|<<HeNDRa**PXst&RIWVit6(4QH#s=5XnR!`H_t*@W6^x2u^ldMxO)E$`sYJzEct^uy9o7cJpoWLk7S0Vo;OMYIE|<jS4{}t*WA`5*jO0VQwjrXrmL(*nuB`ww1S^9<;6P5r6xokIU3Q?tma%(fFCvU&wGeWCH0w1xjeaXhk7x&Y<@;ol{a!y!r+Cy=p7s<<;vf0AY<pQ^?z}+L>&3;SKiJDp95|$8v|8f8OdG=P<i493Fbpw~r6^e1rGL9|NoygJS!0p6;;=6thZf^G@=`nwnkNT{po_Q+h!J@V6p^AE@bx$3y1ar3j0?YI<WDXOCf<o2@~<2;E6wJ>oSltWG}~JneA#SkB)bbbj1nqThJq7q4Fe03?A)>5ha?pELHVf3Z0gP>q6DebDb0<dF!_pYnf#md3tq=@(q1n4sL*e8jQ2D&rUU+m3FgeG5%dX)*hv7+yrjMV!Tknl{eED|9)Joe7Lb+hGQZ^uNc7<Yt<AzXl#+tz2rq5L0N70$_H6zI83@__OrEuEzK+MDrKPwnbo#}VoEq*FW%uCYOd}>~W629bt=f%1&!@~-^V^W8*eP;_P;Jcn$XCi0_Xd;_3pfBwF9ZBP-pXJ3vQpMM0<m5wC?y2;d-ED@iZj{)Zl#mxUh>8!Sg|Rb0B=cU%5n)NpRWKs(CAIL7@6jZa}3*iX2vTmp$|isudVG!1Wja#?Kb9A^(aoUwruWkVhtNk%esb`*9dK3dBht`A3(N=X%v@DUAf-{tr^WVfM1BLj+hsyz{Ex%%h%NJstz4Corm?Tkh31QC|4;U8rC;rT6xt^PX?!V9m@f7NX_rsg`$cjDwe#auE~@wx&#~4K84Au@BIG#piTD2|5;?UFyVN*564!l05(eWDEjzYv0(`<Z?a_vTX(L&P`L^<)i-SM7yf&SAfVg#vS}g(;Z0jdh}q!j#S;RCKk&#VRF4!u#VRbYJ$m*&z<#0Rh%su*YBQKB%1=Ycwx>0Ne6}aFkMs_l-C;WN+EWs&XopV3pq#O;7*VeZ^D;6ma|^7aT48Ci&`;>X0h*3u<T6pz1A!E}CCd8U5X+(c6Y^6buHzvf^j+K9N7Fd*69I*P*^vJ#B)RcRDVUGhRw(Zm2So5zKtw#+#aEJ$7N*bfk9t9bZ)WT_a!u-9I$xGMKBAj#Aml6<%ns*}VS0CVL)iyVowvtIus=d>HI0VBWtO&{ur5R~Avp?-!M*WEbRWu`sM^d25uPEl!H(mU)>gVK2xlhYc{uapwfX&>qp}Z615ja8wDZveyoTux2Z3^Q3hO9G<d#RJ5CW9wprb|<;t9)EYHRR4E~fK?io$({QVBA?UlW&_VD}f~zxB$4*ON$C>3n&c2vjo36UEb)!$OR*Mw%&HVbh>jijhz`*7V}V2s1okRe{ycG#)E;Sj7S+wpIQ-W=9yr3!xdpLW;hs!}s>bKRkGX3vJ2l_yF8?Otfj+R;ys5wlL`dA#Bhn4U-2DWEBsO*^;ax)P&Hap9l#fVimzz%dR-Mu$zL8Vw)nWo9@$0?DZ^_mZlCxS1LxA)lefpF5O`rlBmFCgordZZQpE-d0%@J-hhddWqeBa0D!Wf{WZ-d{Z}nkj^ALOKX;;d6ddRamYa(rLAm^($A9geeimo%KTBf&w<x{K0ERF(82-SmpMI<H{COK`Gc8nBQ=9Uq);YgVx=wa7K`e$b4@DN%aIAtNOKeAQs-!3!#p*a<U(`LFM~@0Gg>N4oDE;&e%*|W~6jBuB(zFxYp~=M_U^^duE;a31=0_Qi%~+x@5WB_)GZ_FfF|9iueB4cBm*%Q;H^@eaONCL91r-gWWY3%s)_{V@*#b3McTJneBV6GUwuIPfo@~W3L4tP;f(?J1FjYu?mIM(Y9>=2Xj|1S&(b5c{twAcdF-VgUlTeUj4G}@fJ&ibN=o%B$ES|d&4k{we?x)!VX45_1!Z6>Wb$-*DANBOMw-)H)8^zm(N{?9?$LPDv3>33`tRkaC0SF1F(%W+xW3%{PkvA(#o7a?pCr?6)x{P|R`BfMy-GXxqaRB0)PZ;p;v{ll>{+L*;t6Ep6!osEEMkJxqb5xM|qAw^m59ujo-onQWwas&-XUU*qDU)*0LI;m1(uPN_gGBg{uY{0CrwkZAMQUx<lU)TqZvOup+8GzH&@)|<@7iwVJq@gQ*J9NQ_L7Pg1c?9>H?-)x1o$aXQsJuP{`f3SouMB_iNjzzZ+Ckq{RlRxkin}xtu0L`P@1crpEoguz&YTcy<7<c$G(I6k9lN~JJw>Pqg+{6I*U4Y?iWBJCR!`e!YYzv6HDZ=Q5ng}PM!!^7Ob)N+{e$|UKN`Jo;#H0>^PY_2;Vf+iA%c~YpuYhvv3Teiv;MwNCtjJkO9wuU+@Ff1!*93xbm4RN7lPUG-J0X%a3rCxh1=bH_h|G8k{B?JNba%!?AkXjol)Qw=-2Yk-qY^izC>?j^VinX8b<EkRd#=?yu}cxlTyH&KWmAp5aSLH5RI_AW-Sm9SR0TL#CW2n*m|FYoS__hf*#fI@YMb?WLO@Pt<dkwm<E*0c&J?b+4(~;rIV&1PVQ(7dp-C4ht~$rEbb6ga48HkPERWVxj{>D-;Ac6lYC7uWmE+1tj~4ImpAjH-mdRpL!^awo|MB&vKqNM+=h3E`WWSw>c>cM>~&$NY~hF7Q>0bj8vBKX>DE<gOc#vwCZae6VE~YSeAmskj*&&Izj!Dvw_%02FRm%1d~)K>I7;D3~*A80sQgCi47ow?Eik><v!@W7n3>gAwb>SJ><CEa6cHG);SzOI3ggBe0*=JGXEhmQa<k+*TB#3TqTV5P8%jJSlD?C$UQ(GQR`l*3IWMFL;;h`VZQ-3au0ncJ|D3w!G5uzTpr1urxT6^5Gv{-`J!M4NEZ9by2?whu**v7TdWJm)RLKtWCxozpya`I9qy5_bH$GJ$=i|77ZJmAc~Kf%*C28A-(SM!1KVx@#K0{+xI*a6C2L(F@H)Rd$083X|8vQN3cBp{=J|`AHG)3axUh_CVZ!GQEGfi_?DQkx^#KLSde-?c(14UjkT2`9je3E-=n(ct!4QQqkPf6E%eY$6CC&V~&`bDSU5!D_<h)fQRqlN|RKjNxAMD?@{=R+3nc1Y+*x;^LgL<M~_|4f~2SlrvJfhL<O<KcSTi?8e*ht<AEQmuS7>ltD`<6Kc?9EWk9Ep?08Y9BT3m!t+-z_dOGs1j>*O$9`Be)9a4p9MUz)8AWbpR?@)~1vu;ph4<?cykI+}H!zlz#pZpulxvfhKtD9>oR;i8&S7L8deSK{DH=sNJdcu>Y!q?0~s?SZtQpkao)wmPwkjmO#NebeZI2+Z>TY%G%r88u$|P|Fl5-XvX1u9Dij9ZxK{s#6xNyD#E8n=ip0`;vI8t+Q79hMR|n2@&o)Oz{l@BFFKZnK-V$F0dzoNQnw_hGFg`3lD;Sg!J{cE3kg(|?o_ryoPlm7mgCX$m&gjC3jWWG@_+csvjY=ZQGFHnp_DT7X{>w5N(1PT$PUfQb&NN&Ry)olIoY|1Q#umo<bc4+wqnq<FPv%>Tk=|h7_-@BTiY;c0t4cf&*S8Av!DrkT&4RoV?^2IVq({>`d=J^L-hzW)c^rD4RE4<fVw&v2r`u4q^jyG)6-605wjG<ozU{0uU%SN$^o~W`kEuHjsfPYu``pLqo*`!LM2?k6OU=@9cWy&N=s*KHQhy=q!u$8-hQ}If@j^dDoey@q*wGHjlMjr75xh8kDguvy#@k2t||<iZKPCS+~gColl8t(p?`smYAx!D6S6C{gm;x3&sOMMO_;Iasn{U>ncW62wX%yQIQ9kCPq|dfY!J`U*GF%(tBMGtrxZXGvk;S^FS)|^G7b=b3dGjK(tx@<JP${EL<<n7so`NabaCIj5+T$Jb4(HIE&EH-Okv{C6f`a2NV_^YHl);aou_KpzpeL=B05NV;rUnnkbMQzandooNnEKL#$Sgg%sjM+_U&V62T~$GM*Y^`K&<DnbyZwo&saZx?hxy{szNoJ^!C-WbREd*cnd(yY5-VFKv6v(tYiEO(tC_QaZ;=3Fmj0c+9o)1)hA!{izRgzGv~>_&4!Yq%Y|Z7o_#(X=q`F{0orY~l=$TzoCMEAnV1T8+#FA;aj;!ZqGgtfWiR{652@?NUJrv1=S|E@5e)a_cV4W{1IcQb)~TK$QS@f8wo@5HsV>@uK&k%(|6_2)gtLN-wNpXK3#5f^gIg+AcyCGHyq+~2$Ic^{+#ScAvvl@CTu5i;e|S`l3uL1n2BE0E@`<UWs)isyDJ?tEmyA}6tXaEqsE)v_e*RPnGn})WVhD8-j~`j*GL`W5igNoZ>xvrb;~)$Lrt^Tq15P|>C=|k0CiuRHGI(5A*Bp&Rkmu{z=%n-bCJT)Z)*XVVXA74e_n^X3BMs3p1jen7Ze}dA%`k>pyV8ZHuvWqFZQGOwJb*s^W>B-xOoe_>`2-vuLAjwVn=yp`U#Vu;%>%(KFuV7b`bK3|u?BzhQgB3SF`#NgJgJTedX6nEq%~}nDDOQgomb{5Wz%-=CeTaG|8~}KIKV36nNhu~uf|!{PjVz4rAR#%TH((O${d8Lj7)$S$I6D5Y4U{{N&KC$eKIOLh=%2&129AkkY!y8EDB~T%wmIqfJYgbnfSOU&8Z|YD$1^2d<!qLr{Pxi0nBz(lw^_I2o&rWe+&rV1qh@O(ZToPAocR8pSr0^xwpM7AYq}&MH~Cxn6DW;Wo%@SLU^HD$Cye6`xn2}>t@JffqlB=MzZ$amz5I>`rG)L5E}|u9@lXn`6f9cUym~fb9m+rOsaq)2@iYUUIUt!TDTY{Pu*{i>VvZeEbxXelSYtB{SVG;JMYQc_st77{c~57B~8DzEjlSiGt88gY}X5^GBrW&r*7UbTvkU4`<^W4;YYrSS&RO(4h~NYPDw{WChrRxuj}q?*umy2OiFdJ;q-m~5HS!cRQ&t`1(INf3<7ul*HokPBR6MDxS0%T-Sz4Z*g*w17FDF}N@Lo-$Q7?yadSRc;YcncJ50wX#0F3LN^PD+IX>l4faMgpWqQLjiJ1pACc*VGnt%X8LRtYXT%b!>zNQg+Cs4^2qR(szImfba2y{{*UVh=!e7&0DO5SioZD2GrF63zqQWvVohsOIDaG{VU=6G6-%9+m*eTq`26%QG8;I{NB!hv^6+XZFy{taOFvQRhz;`MN_9w_#8+*^!6luHEw<Q^pA^@@fGChOY!c4S8m0>k5WS4(EjeIAoDc?rUzutc&xcQ5pghh{a2?5tHxP3Km_rt&RpOkY#~U6mfQCSn;02aV(;Wpaq03)os;Vd7$=<$$mcd#Y6FvOZO*s7L!CKYLrfXp#bZ`X|;~tk?)pJNCjSeTlq(FzQQmgAt6=X0Nx&MRp2bf0y{&r`c&6iYul57i!@oKq2751F7QK*d$D>CBAn4YMEaaO}d&$Vk8+H%C`O#9<&+bhpL^NvPYE&Q~NvAAAmqu?t}=qY@&!GL8vIeJt$8Q<aGB4lLCQ!wEBs#W}L%-;!D6D`Igk9fWm9VRpD5YSw_|t$l9vRpv5{*ah$2@+W-_r=Ba`zR|0BGnhP=Tx?0g*{Oo4-+o)E5HXrVk>$zeZ&dsdQk!<V~+4GgB-^#*vkI2mrfo#dHW&ZqFLpj!-#@eN829*+sofD=ZwU_(!h3c9M1YII*QTo_X|4~=3`aWruz5s7km7zSTa%8kLhde*EKp+H~4S~fG6To*ls#FNx0Mpes_>K%)04HSb#E+~AmhI=N(M=|7#pdSELi|WcExzH1j%Vgfvi6)whQ*oD<nf8$mN+Ycp?)P^hzsX}wmI@gU6-tJEzsY=lN9(O&su-*MZmLLJ&v7PS+y0rT5DM5u5rRs!d?UQR5<ObBLFvjz;3%7fYB9`(;2(ituhMg1Z@(19Ro7|=6O6z<lVK&AxALsdEMMI4P1bZ_^!E-OSTB-mrMt<gQ3iZE__$C;Y|)XV$oVY<NoKs#u;czVy=}-u3v#yUmt2<R{t`Evg?D9{5lj?SDSwg<ksrY9XL5cO3PE*WYre-Ne~B+Ip`jQM(9DOef;yN05Xpq?6<TGROKoH6uZ#6lcohKmy)Y!PWl7MSmS|R+}GACBugD5N6GoJBiThTtX3^IGe1|HsCOPeMbc4$YN3*AY)W4gSv;6>{#x-&zGb;!RPWFivf*zl`CmY6Ibf{<ekC(r0r80yy`(=A|G}ElR5IuqXr0qZ{yqW~k3&o!_-0OjscQf@Ue3=Jwfkt3n&STQ^P|$pyZvJo3S@Yv{fmVzeOzTEJ0m29GXa?i@v|&ABBT5S_gKJWEUSaGvZtHB!k$oB7|`KET>8-?8nN;7fe1zbN(B;hQl~Oq$nx%#QHPh4{`b@t2xl?Ohf>iG^)`Z_J^CIA-2jZcnj1^4^UbyOhw@+aiFieZB&CaB@jH&4DGfK9%dB*5kRt|sfPWc-9N$MHSt~|>5Vb*t=|B|@8ssml=73n&d2;t3*C5}M>yRcRW~}Yj9$cm@Zfi^Q_gnCa2%g#i7d5pzNOQN}EbQQK#r&0b62c6+q;uMaqgu~@Dp_Vz&7@Oays*V=JJ0^T(Xtez5I>~_p2atPX4fdaQYDPMp}^wtsQo_^BiKt76sul}k7;n<o~Uq9hd>iZ-3Af_Sc(huJTQTJNZ>0^wvbg|GbcbKJ{s-3pRSnyc40sdkLwMNmT7s{fKs-JMX+{~LAOzYv{|(=*&0LKDteCYr)7_FJ`bBtQU@-w7E6~9Ef`r8OFF~Gqz{jA`T_z?o}Sh!ia7+T?7*O163J5dF2hX0CO<XjM6fyFA#jcZ$@7-eQV=;oCDk5tMvVn$D|R!l43Xe)BScY_3?YZP*s*LlMRp*(FXw`ER1>t!#*=X)q<2Bn@$-}##LRew^H5V+*E!IP6{c#Phmdg9N#m~GUEwGIncnZ}vLn2E9J@LsLaTzj7GKveKsS0(`NsG$MRIP0$5HtgP3cUCVPRN`=d}`?U>(L%+=KNo*n&QnewT^bB4`vPCKUmZ2E1+_G@UT@j2HC<fnz7bs!Uleg&r3P34QRbJ|!#y4%B>5g!s-c)Xi#1UOY+r94qo5J~G882Q6~}0Qd*&eLCTaB!m!Yr%#IN0G8<I;8a*-kvPceiz^tU$3%R4mT6}m?f#K^Ed8!4-Xx-S?e1=>B$A$Sg|iI>i~1xq?}0@rBPzH!q@WRQ_bZBL#_>xgLSIR2KeI@ldI+h`JJ)(2q%VwIy)a~0i{EdsF`g)#x6w_euP7TqQv>1qYB5k$yj*zT#UN#j<l`3@&MgiLX~#Ole}$(h^a5o9vw9VCFUYY6d~$-^n%hlidIhx3=R%W+Bl6BfG=iV!mV1Gl8H)91ZL>{{C(pY_Wh1P8$o0fyqPK3;q;CK%w3kMQMs~489fC-92B>MxWJN>p21>6&WH}G{uD|#XWo&sJ(MOS}EWR)6yl&>DC*d8{h~l{tm)^xgbkAG*5Od`*fWc3C>B*TgL6B(?fIvnrJqo^(a2h5KtDMgZKE>pf!dSehMRCzu`o*MEy_F7rYS&l1ShFn=E>T*%)A{y|OA{}xYeSGSVGU6sJkbC!GROICyp_QLkHZKRcw)4XJ@2HAXI=&&4NYtO*?{SUmO8j)qsfSL<H)&qfmFWPPD`Z7sD@j;B1hUN(2y#XKm@rCX2B4xnju`D*=TY}vtpwXE}-p5)k;RB&$)WWV)sD85qc#cH5Eb(=SCP4DqV|0N}~wSO+enIr-C$$#0+V6JqNjS(!z<&oFQNB@%VZ(Vnak`kLO3)g0cIxBi-GDyni~|!_p9@H^WEUrstk86CN=<{QvAAf@5L2CFR=JndEN<93cL(&i_{1jOr>5)}c_d=##|{5kOOI_MSqf<xi#}s7OV`Yb?Sv`0xf69Q(+#Z;26Uf!fLlxmBaec8lwcDevI4Uh_Zyb`Thz=Z_yuIj6!gb8v_eKXS_=wShi=y!Id&(Hw#v>d(0WZh68t!Hj>;?9ghmT2tE~r!}gA;7H```+j*8Kpz;T%ygWd6kzqG?*c^rL@Oa1g$9%|%&4m-UsW9Ga5r0vVPN>|vzrLC@rFayi8geny{5u_3iqi?;q8h$)IsL==}@9(R2zjg=XdQYzvF;hCqeWJWHm~`6>a;O`PLtEf-chS9dAIYGM)R<j8HS4i#V1_U8b0QKxTnI&ABd_Q(tMv(a$~uW8QkRIZLkTZxLZHy{Om&sE&slL1xs{vQnT(;CNohfw95;ifMuNr3N|)SPVa<i(a)id?Y9gBZ`ds+_A7ik!~h)8{fWt`c_F7Q{Z74mB~8drdxN9WDG!i&*EGo=ZczUl#LSJT!#AMUP*<8I$2lJ%an)<tDGV?UVKI2A{M4BG0MQ`nD`-F?q#p32zvIHpP$tI0fSguMU7@ti7AMe3|>g70-({!mAhrIfqX`(2iZe%<qRnHUDn~3#zC=ZHCRz^Rb(%0Y0b2PO4P*TEeMAO`<0&8zXZTUG@4LURYmn6rgS#v#kFo2qBMj0&U!D~Dj9%D#H<9w1T|oWTZ~=TLZ{OjOh9x~`@_;<^rJY}Ezti;OKo9*G3coMB}J8;kAqKPT9?#W9&0%EE?F~9)8k6|yoib}<QCv#vGEayUTK_CpHboK5z)M=lh}&=;MZ|~(X&wyacmb+1Ra$?`I;Tll2miggI27H>S0R+p!G&;-U6n%bVzODxfh_es-fLcJYiHSS62+AElxOG26|!vhls6NWx;_=^YiMtN*KXiL<SJK`N)jD{}T1k4c%WN0|eM9>XbF5A*!2l55@9z`*Yg%Y$IhYq)k5(s<Bt7l`TjX0i(MiN+kTLtCKI>Q~N}xy2b?c7IsSg#k2%_SiMulX|I|A8J&wPuWLnoj!1zWzk3Oag0y05M)YMLQz+?m9`<xSn))*!O$|Mf=WTOC&WBy<I6|oG$%#dr_5tjN@Fl3N((@bPFY=vE30~5}7E4l?8&tGC;gv%BK!h%xsX%-%NDwxctVX6c#W{I#pY)tOx9q9qOFIo=n2ls&X>=R*gKtc;1i08M8{%Z*6eO+8z0v4VVi0^+fHW17p+y<heeY83iH%V@3pI-3Fay9wgOouy|KN5rRczPRwWWR>NN2SAXwq8tqe`{iBIAKOb-}vfl0whdsB@!k2s)QCBltfKC=>EGJ1S>*y=Zh8R6lbaCQ01sCh9wtWAPKDCJX#ccr{FilZu=O@#W&q_{{38GN;<o^e5%lP%g)b(Tfi|QW!Q1rpMjX0N)EsN@!~-QFQcCKe{;UC;NhkP$yuKmZ+2TyIhv$HW{xs;B5ie6b@KF)@Ax!%_{o2Y|!j%dxZdQ=kg`Y2XXiU7Y{Q(Rcxff^aH+arj^s}1jwyQ$Kea-TgxAIe28%2&ID`PuYwtB+_K_m^;tET;3jrxqLAzX&TCB-Zr-lbT0Ao@hP};{jS0rTZJwYbt08l*ut0bu<N(n49D`<PedLC_EL_m+)FyfLr1bX;xSmXp<UGgE3SM><OEDSbC&)BxZ&2KbO#O`P4b3!#1LDBku2X(KHX&Ei=@C-Gbdj)BMBWB(SVI$u)By1g|4((vr??BuK5|xO`ti9Adi*L8P2c#$1;G^dQ!7dnthk1@Y$@faxecvCRcBu)uRZZ12_F6q{7&L&;7P=`hCwIR>eh#3cRe8b?9;zF8zwFA<#2Hd2)j_@NbC^RS5u5T)~DPDQR27b3Fn6EV8S;hzA#q`ghp}}6_}?uGw%&YOL!K$lq2<5j|<k{>T8b}1`S|zYUZb{Tnzz*%ZDwaa-GEA;`M&)bYq##1~comj@vA`VDhR%rqYr2^)D_Gd^|uti-8QH?MI(jCFPCFOs}Z@i+YnZJ(P=1@5RI-<`-fSQa-di!2&Z71&`R?%tbg(;}0vClGC|=%&-ZYRlk{R34EHXLg)!4_Re*JUw@kiJ?VtEr`V~#n<qy^j2Ou4$irx%rif>IIJ~9*(Xkksn4k~NY_((M6ngsD)OF@tJn>2A9SbWqQkkg~DRrPiH0>?$LZvMb`(6O)g8Xy?OB%DMq|&j_7W=`#l#9PmJYB=TQZ7vX_;nkN4=}V2Ux8}XhlF49z6QXa=NCv=RQ*y&5AQ9;PeB4W9rrYjGDPjiLLNHJ(<U_%E(DN5hLz+dQk3Dn<Dm@I#xXM|_<}VS8yON34_%94r+!NRp!Bqs<SRv{`?KI$Q(KC!v)|v%=V57jqV}Y-XE9iG=#_2-V)K+owI2-l@>RL`twnp!RM%igZN}{>>n`b$C0!KWENAOy*Qo(i0y0#)AI}zqobvMMiXRR>fr4_v<9#nFy8z?2*XtlDB1}shLron9Y}Ov9NNlbY{AYCy7yX<A<JVxTCmahu`kFd6*73Y7jn}wIJYyb|Qml@Pa#;F6voodLh#Se#H9CAbVb_~wks;FwPisnC0zpv<>#L;GR{zyE%-G;lzg>4d$ui}L2tAQVz0F0VAec`h?Dai6=y@q%bYX}6EqL@Hnwm^VoQ|5|Mo3G%aTzNMcEcAQ6wc>YlH63!{kOoFru)|(i!R>_X}<+Yv|`|Cf(5|v8&69Oa>kP+92lpkHCm))!3KdtSD05<%Bpn|vEW+h@#rOww7M|lTj)$)saQn^iQx|pzCiroRB<PX>$|;)<2ma+CYw5lM>*l59jyNY5UT?9h|pKHGvT;^&U{m1;pq7Ys8}`QP0`RpioKqM7?kF4cePed465Z-y_#y<A1DH-dAq9YgUK`dP{@-!w#w~!kR|t+!5>7@mmx{tO8v%40SgJf0GZ%k@yvG|`&gMwq}`M!L-46Rk&5qm2BeVp6}XlZ)xX&|y=WY&L_@z`VcK4^af~>&qoM!IhAKvMZ^_j&0euE~WtM~jn)I4W98E9|e#TVn;lz|-S8f`gW^RB>qkE>4%rQ;C2ScSUESpz6t+l{0YUxAgN2p*>mD?qyjmqvDfO5!Ojv=1&27de=iljy=UGe5*LHa@SX;J5LHk1}g9Ff<i{-p1<SOgOFBLx(T0u#Ya%9bsM0#~WE1|2#CtmA?X1FpsAwuSDo6lX6srJRHZnZQKz6D?^r<PQ7Lkmt)0W}K{J^r%M4VFJb+E-0}FaXhL_t0HnuQmws!pai#nOt3naQdkY=_xyL%--B~Md9N`5Pk>Gkgq+_2S197|23#V=uU5dyiN77cA?^e8o4~C#tB+QK1Ulb48QmHIZXA47+)RFVg9pA-QaCcnHz5F+<v<-c8EY~A8&Q(v4u-bA0L*4V@{U|p*Wg<L8IhT?*0*7CfrpZ5k?HRcg4HCNNg?rI|BdCd#5Czais(zpTZI%7g;?N_AQ7#tEnby=)a!=`B*k)R5sd<j7i}$$;R*a9T`oqXMC9;0is)J4%GVlF^eZXU2_&j|V~R037CfMP_!y$$EbMr3Yk@!nZMM;@lVR^v7~)5H)6ry!RWM~;^cWLcQLO!mGzd8weaU;rpEUa{d{dZ^L6=W^MQXthNLok_G|EIzv;v~!0tBN5AU>$racHJQ6ML=xiiW6QMx%#gs3<bV^(?nh*>YE`qaoKsRZhwZ4K`bRJJ)M!AFh{;j-CZdn?u(pp}ox_aZ{kxrq(5(k^==hbP(*5v~-QypfcIEHIyjdlqflc66Y>Kb%SVv_1sG9zSzW_wMtIsG~JiWB8Z@Z9j4uq-gykT_1n+%#<y59ixo?rj@$IbPy7%aXFn;{(#x*WmK@EV&F>!CKtg|XAkr7(2rw~*3m2J}jN!fbWO4fH4GmS`CwG;+CYtdMG%DLO9~F47axFrVv<jwcKmK&79K#wC;r2YFp$w?NI_+ACO60fA9QG^+FlyAiUjt8Wi$i}7qYYG-@o0J77<@Q%B9NYDkW@Dd&Y<ZS;jk_^Obq%+VAF?Ch-M-W;c-P+buUI<k6CW6kObiE4p$pqJ=u5lERhydTAE3qawIBbpr+QBRCW=cLMRi79_A6zQ~$5rfW53TRyx0buLz7QzNUeAh2h}57j{Kv*f;F^11Pq*QnBvma|hJ;XgGtJp(BXITRF&K+LE6_lwUACjCFc&5r$#9?f<l&v%pgQ?s8hG1#pxM73fNmz{*>J{iyT<ilNpH8Tz)7k{vj9KZR=<2Fv`~{*I)wz~A4Qb}krp@^`AV9TP@ER~ioVTL(hC)U{L?DrD&K&0S6k0UWX|As)_2q|hM9FCQZ$n92K>#ouS)6XCA0cL)ZiW8jCt?U-ji1n4v6kc}Pf;iU$J2esGTX$qFC$j(;=;^Q8i=vn=}e7gwX$Z}3I^Nk8a5Rrk&u_#USfj}Dm_^X7Vh@ylbm$}Nu^)#V_fGl6(E)ODgJXx|b(J2N_UaYqWLEiT!F5*ZmIqi<D?lX{HLnACqbeG@A5enyl?1!dkqnsfX#KC1!01QGN(`04kQ;Nj@E}0Z60oEPB6|`nu*e_$8Cl&{Z*C2r*f%|lKrq^$E3x<uq|2two*q3&8Wo`5>x_{vrk`RB4a4@HXvtgZ*@&hD2q`A2|2_nd9&AAE*XpukVWl?U}*g>`-?Z4BY1b8D|Exjk7v=X8O%;+c!s^C5F?+Qb`sE~K*@(8H7gs<w9V(jPangiPeEPjXEbCo4OR?Dn3Njjr(OBt$|c#^<8Svf1i0h8*={dSqk2`bc~i~U1ox3QILa%~`Yhz{IzEHo3bIl%yiFP}b0i5jO+XX(F;C@rK75l@tBBQziMXccG(+9;ui*DE4q1Ey0jkN|^COw@J|0Ow^+3fso)G17D@jJ7o*z*>yHwRp@$#nWz3V7tyxCW#KAwpOI4+zsCAO*%SdqsH{#910tfc>Qz(GH{hcCE)Wp>-q`HYdtu(eyo#pu`YR0AumrgJ2bS0&OLOwQ}dT95{fhd4wkrIWY>9WLFw7pjuA%4g%GTp9Br0bG(<#QhyND5Z(@=4&OSpF%Z^S~a`;EVwgAgd*aYAN_v5hco<!?YHw>fiuaOY{j^jDJ=1Df#X6XaRr&UPIYev>|3}U!Mo6n;!Oi(A_OI#&5s1Li%g-@0Xde&)IUGa=`qK9Mjav{M3oQZ+@-d;<hO5%j%C$L*`8J?i>li-_Qf+q|)D*cB;y|Hq95yjQ}+bA-K9(l(;al%M2go`v&c?LstO#(a(`oMK9OOj}LStG=Zf3sM+cS=zPzej@I3OWUrLqjvq+RO9$&_;)__YfG{_)}t}b^VBY0yae#EP1?HUP5KPV9!a7Ko1aA0STbVATn{UO9zG%Mb#T#P|7|?+cgcn(~H3q|Dr3khJDEnJLP7isbi&hbXtp9WM$A0XC9%Nrci(j53ch4f-2BoQ!`*RO>9C9>THI?Wnd#v*Le>mfz`;MJS!{%`fR+CaU6~~d@|E9qgtggDLyM!L^p~VpT*?81Q&qTY4C3KSd4Bk;_wb7MC7}Eh42`PNOB0hG_2UkK`rX;HKmTQRc(^NArY))?1*Rc0gHgVoXojD4B0>0y8b|j$vq}QU^|X~wmsXdP?ow&6FolEMIG|_W-e+p8100?qDy<CwUll-9dzc2%>W81Mu5pgBDEm*BQyL+gHbli@wL_=dZKYNr=Ym%3$#lGHg#VNyCI<#9K9y!QeE_?51umW3bt!i<{a{)PBvM8%4=I6z0jZRI(wq%4YZV`h3~jGc64Ur*foD@jE<#xMVjtoh`1E&FRw$8o~}dW0j~%4ola!2n1OC+gvG54W$xP5wRv4{u($;d8XVk-*tGUmKltoD_pij0L=C&#--SC8f;BRn++{XfCkybf&r1I=rSs*YJhW?%JRt?^JuqLB9*z#Z*a=X3Noomz<}~P8vA=W5A~~>%PH?u~uMt%Sm`lJvlSOQHdhX;&$397fsYO`8=w`PnKt{l2^4oAVG@+l1%P9hXb3$TX(%UwQ-_11o>^w{i!~`LsSePXQY(pJfVV%k`NLp%#;&w%hpVr&`j4b6|veYI{TNU^)Ruzvdj=8U6eg(T<U~Wr*@~+XUycD%w4T<a?`mwi&-^1B2GVqSA0O5>WofZMI8(Kp>G^Q<Etw3vKIc?Z&JU`8DWUnvMqyiPme$tTS;lY5msb)ZB;dVbHst>@_czUw1^s5i&N9Utn{fVt;{{hsf9LQNNd+%S7*B@bt(qXR^PuU6Qkp(}~VRw(ro_V;D{okrti{+||G-285fhAG^&9XII$zG?*g5WVSMe(`~i3+4aC;rGf$^hNK(f)$hARbI4r8+`p4w6aMviypIMuqiX9|l2PKw<~uuaTpHh*|j0RlQ79SON$6MoA*rEA6h$GJU6HIkR&uc53v~{4}4`?=pF&k>JQ-#kmNvC6A%Pp12<#<A1-~Rq98E_cU1r%0&RG?UmGOOr@-fr2vr(DuG^KE)?bB#L2H&&{96?8jiLh6!MVgx~!;zVF&pYT5|s!P1@z^jc1Y=TN>YdJZdvsJtdS-j5Lvg|Ih$&OjeLz)Bu55q~sSi7$c`vp}}zWI?17_k2MPKl?#h6bSz0LFp!mw8E2s=a5p_Brn4bolgu#iqo{^(U*nVQCnB4b<0cw$tT6N3SXeNT8m9U-N5^>hBXLnC+>p2TDj9j42?GEHB<6!L!0o34PQRZX7Togtvygwt%Hk(-CC}*@^gb43uMFt?A-K!g+M+USH9NTYoO1+eWdv_35_Y?-G1>qIve{tc&7fe}6D{qjJidSVK=BHgk*luL3PL@VRhPiSDtm$+-g!DAI7oUSQjV}zOPVHI;b`!VNQo%|*XJ*#1CRafxYw&5@GU~??P-pi9M}X(QIV<>qJTn)($fP?5za}-#A+l72M}%l$@@&~1Yn)?Cd0}oYa_dpt*AoiW7m0^&+Io?Hi7nzPw?w3zoUGu5^t00`E6R1arPVNNlY{lYS?O>H_GKLmRdCe(%?|o5`9Bi+HWnZjC0~egBQ?s4{VJN6IyMo90{0NYCZ@sC$}}I3htsJCJ&P{Aj}5?@Kzj|r=u+F7A!XX{UCP{l29vFJ{Ze$8_U3!`f6quvU1%(?BPiH0-<Pr-hdRpCNUF6t}Og||3`Te++g;7v?A+y^pr4tMG~{hu327sgo5{)X_8;|vET@7itC)KsE=F#>`qQXm@o&bM*B2SoPa(&(fK*XU(+12nqw{NJoK$81mrx}aUibAke7PMGN;wj<&0l0=j`)qG_fH&Ap?xw&=8S$vb}*>iXpUt+51(`$5w(<&K3`G3U{6izgy;}w`AC=Q0VxP#1o^WCWHl=JX`(sPOJ3JBH<e4Tnl}6N%$Ljpf-iKJS0Ku-8z=l{C=PuJV)9@foI6MxIPl*A8@;e;R2lwW$x<I#nH!q4}>=EppVW1(QtVknP@QV1P~@Cb7nr5)(n1U_KkyacrCyXdPs+ivQhoxQ}HE~_l%g8Q8aCDC*~u%cuZ@24&H=yz~?JOlgMSus9DKflANgcXIDsr-WJ!S_*bG`1!f${K6~j9=zE_yiD+>3!b%w{KZWBU!YhHjxXLF^vzVshZX$X}z8>ze%YSq}zdVN=t5-$<dMfaDG4|CGDEGns>NRjkSeL9;|AbiHV{P`@4GwzfEYT=qBG1RDeC_r2ZKPjU3qWjOwxl}&snJDZ!-YI=Y1n;1C1k1sq}&;y%%e-)nE{IfS&Bb2V4b0{kgmFp5@qV<D!MwIc16H-lMyjffl6F_!vbpH{3k#lYesDV3;+yZ0wEGrI0Ar>o3Eh0@!hdaOrU=h@iBF#ff~=xe7Y{_d|`e0@A1m+O*<ohQ<4;Xh7SQkfIwk@0(b&v0;{T?i4cdXMy04rfGXOkt%43=)1I&=Y#uF%<yBYJwmce)L;&d2){R!xYKhPQ9lmUo>*(K`=OT~(4c#Mj>nU4%EhOcIX9GVcdwO)xYxF7QhvUPjBmpXxZ89*nOti77od*n2<Rlj@jZpGW7@F`!>HeF&=X-I|$Irp}pwCwuW;fI>_Pa-B*66f3BW>|HaDNZJch8|gv<?SH+H5vavb=ZB(fFc+9lQx2`aOwH+-Y+>^_M^2!7d}El*p9nq=O3wYzdAzXM7F@)<Mam_=SlBGHm!6CA7knN;AO{TSZh7)uBb$%?1pMY67TXkeE;>d@xjl3r+?D0|XKb6PXLl1cij701hWK<Ala3DX<}B0x9qNCk{?1-&de)=nrRn5{ZPu5APwJGgfA0(n<81MLWTX_yRjLi>g{}C2^s!fV82D1}~09;=-0HlgUt60K<dPsTQ??;AO{d9g>6j0#i6}fj}<2RgKz#4H`0-bxa^_Gv?)}Q8+|az2F{;BFQJR!#We2&-NdEO=c_&Bm3_#O4{!=wlqG7VtRw@^NPQplU}ffy6Mf}gQ}??8Baw=DbtH)b$vxF5fw;LL=lB{Y1Gyjie28!Qdgy*GBS;#QB*A9601wCMQcS_E-*uKDx>};q9XSo7OLHi>dEiVqIv>F=E4APx6~U0MGB73$>x)!4gSNYJ{W(~hKIAyK5cSYd@Sz_G|9)6CF2YNieJO^=Zt-_#Ru{SwecD>y?+w~|Fl)p$EmW2_$FU_(ODMTwN34;@Xz#FF@h?!!D3BBU?2pXb#s9!)|*`gssdwpFfN!?F))+_+jySG$1vxfe>9TO2-rw1&E)f+^Eq_}`@5&N_|%jzZdXuu-2g%N?=f`HIsF;sd%yQ~{{CvsSal=A(QZgal-(`ggR|jtGp@BhrVizypjhXTkr9FZ&W?`?@x(a6w%ooyntE@*Xv8B`HX$C$!}fdO<e}V8Af|Aa&7-%-v`yQD!C^xtNcF@YJ@2uUd+c6={VBsT8xDJHYho?64hD&i2D&P&HU4Z+v1_AAo{fb>20}^G8ZM+urxc)n07h-e6HRE0#?W{o)@U>u*Bp4}aDcfW(Hh}ccsRoZ@2WDp9nuJaAS^TxNV))NNLytj3W;^Ry`0JqTrO1tbLwBV3BJWBw$i!UsUXk2;jE7K#-kRKGFu~Cab0(|BHpPaO?B%Heyi9D-pqRt7^~yq#hGC9<}X`25XG3YFi~B$hIlwt;zS|%vw1^~p10=pZe1T99I!1TRij!C5faC-H&c%M-3%v$&;lEEV}t9o%i(Yjy0Wg+K9duRT_an!s}*V3R0k9)$%aF#RSB>ch(kn`6xc9pu!Aw0U_n6FN@AHSP%4L_Si~B#gRn|HI^JETqKnce#pbkBoWX!0gC|4gLbYIufyEx0W;qjcCZ{k~3ru?<J~j#5?vtDoqg*pH=6Is2M<T;~q8K;D7|In`)obsXmW3^j)*>|Z!%ZXYwAS@(5ErScbm6K}IJ1_G#Z4}%pS8G6(^QS6SE9RH<y0!v%#J7u@g{Ok`c%o%yq{1<I#or*X2Lb(BEeO475C*5WiWvA;L;aY)xNOf+7-Jh)GZ;w-5ahh!bQ}U9E6bM>PEw`G?SBPnn<%kk%L3*piEo{2$Y{Qf)fX{Cz8pV8X;PV6gn#t4bE<y(;0gE*yKz8Zj(wRbW))+R^pTIVWb#NhKURu&P+<vc1%be{QY7(KYN&&LSL5(Ta54j$#$2NLSIV=8#ef|xd|b^_xc;1(V<VL;FPg-Lw9HD&owAr!uXh<Gi=j3AUs4!;4%G|^f&q}xp}{S(b+xRC?CdWpWYsuqjOH0>)D+8^gnh!`&{6oFz~U<awOQI!myiCbPJEkzdMr{C12?``GMjtRB$Lnb|bFp3o+eBx@$4t$Lv;M=Pj}%*yc``Oy5FDp+?lY8i808rfX{BI<g@D)PJKCX8H4ae48h14-AaWB5_?_6zakTaxn<IA=IsgK)6npx=k$(*9{kuuyYncJho1->fzYj(~H+d8rT(K2r7~|O*!^-EV!~%BfAg~6!lnY@q?=eLVY3=mQDm;93r6fe=y26L7F$PS;lyA>IrqeMm1;h$56w0cT?57ve+J*kr6G%o6d9EH7PnCHZ2jgK}EGVX18TQqwo2cI$KDb<afwl)kH|b02W+O0bk$%fB}#Opp;r^W!PPcF}Ca38$Rl#s+5X*L=xeFIf@YXDlLZD42b3;u$w~=AdOB%sWrM#Dp!sA$neX`ktV8>q2sEAiBH{#5aCa81qdWCkwbu^<;#aPo~n8-np!mslmXf~p@8PXnu;-zLqyd?)C^~uLqy$mwpLuOX5xFr>|@<K1h&X}9jOjAn|Icx{<mh3txze@f^azR@9aW-+~Sq?j8CDz=k5O;-TV4ls}mXSi>GB3ixSx`$g4hi2C~e#QTF$XPwB_`TzZ_(ySv@rlk}&1^cQ_P7$tm;z9=OwHY_}mBzm9!qLbYbuj9d&|Lvso*fr8<igKvc;nH?<VGjHBATZA9pwEZxUUCd@L~zil;AqHDJY*&WM3qh`<tzR4%~~Vg4}^vY6V9T%YZGgWu__90U5N!$h}mLS3z+I6gFpcj9zb|dkx(QKngs}vL^kEY!2^Vj!V6zmfUr;6H=T<S3#~d(BkS+6*ygm(%?dSIH2{ty0A7c?o-RIi)3pK=z{lVxB}H6?KsaQkDh0)I_<1K1fm*Jv&2-jP*FbJBQEL*aR2^TKsKAci+)MX+9;1!Ui9B3qH{bn<d9~PV$hz1-fO>)RO=8Ym3^ltS-Vlszs>7XHtq@n<X|Ad|&I9gX+`kzi46y@k*x*hm;Zo$2Ja5`IKY6G?-sUb}d-17UZpi%(R2u}J>n5Fi(Pg`PpS1$)*L?a(E7-;J=N^0UqFZz?PU+AarSM62hmZEQ&-Z5-pHiVvJkr@d?r-~pg6!yI!da0Ir^F=_Ibo!-LHG5^oG|wLok$+Ob-%B8^lpc{1QBEqourb$0g?xj!{7AyQB5iLzZsimqAb2|Q1(hGp~#8sCb4Fk|NYGukM}g1#UP}U*Dl@DMxV3uge}|aZV8kfW%F+B-#o+Mo8Ilo*>mz?|74yY-{N|>*U$6l?Y&W_lZrER`0x<9<-Yd&oI#&ZLS<$}aKyl$nff)@%vwLYJ*DE^*yVJwT`w~ZbI$9nrN2$+N#dL^QY0;3PX3_-_bx^{37=J{<o6gln*k934TCTM92_VTi6jz%I1R%rlK1o>Nt23Cq|`V)9#b(P1c@Zd7(he-24FD20096}-?_XbK>pzU?+?=gfIe=yxGT0t$xX22U}V`n{|B*Dx|(i7OE}8Pr&(jbI-IcvSd-NO@6-S|_I={8U*5!@8xItKw%seS0bX!W->x7z>F+@(F2H~>Mys@m7lP@yg`~T>sE|Z`XLD<ED;)MC1@F9tY?7JC&!ZE&vtB#kV!&G-(gJ$$RS#kqW1LAMPN{$_BV&|is8LJ>YA_ri-3GR4ND1x5tyK^`nHpF=$q)-N(T)?Bj=6B?YJD2?v==J_TQqqF(ZNBVSL|f9e5oDmr;C5H&r6t0z<rr=Nc^BLTew!dOae7!jStlGN|){J8A{i64Jyx_#3SCt5Q2BF4jLFg&ekW;0dUJv>Wpkvp1!G$^*0)$eu<2i%>nK*MxM}*3%{NkukDQ6j>(`skL+!><pnT5b#S|XW5ZW3k<{9Txc6N=1j54iVxQ}FYc6Ltb@3>;B)UkkvC7d_;bnH~K;_xV7C)l;<Sv@v*us@kwT*@LIn*cX3K%SXziuYriSbHcTS$SsbHcTZK}^3Mex2b_peJV@`IYOPZ<6FA{5%{+o5GxPBsk4E$`@qyf&v-m+pj3w<~j)5s=*cB+6k0vOvy@LJ<Jz|`sMx%SQ4zF#>i7SK9*SXWiRUP!Sw5(ZapW>)QJHc_X46sqS14&Hg1~!@O4_lPotFrN9=ipVOn7r0OKivL(r1NVJ3gdzKhqG3E#?};7%`Bi?smS`SO6f6GSq^t#21%DAT~nZI&*M#M1S_kU879Upquz=*J{1rT6E^XN}^OW3PyYK#j&Ckln_NSzYXvE<@<`6)}q+C+q1ySEh-5ejR2k^T2?4B#W?{2UitIpfjQcS~n9-XlZrQu;B*hbYq}xyZPJUV`!ag1gxs`qs&%-qC@E%UE9eFv)#>;3efn}MGQpH<@$Z(GGa^>bV6evPuK{T10%xv0^-S|nY8Xw=Yk%B25Rg3=zv%q?nc3r5dM*pUmelJSJWmk9_mMYsPyHmiF4S<so2ZNGYacsjti=i>jF3&(Z)4=eis<#m1KTjX>ejbZo>3barOIn5~EU8>#Ie(OcNQ`0E!?U-7mq7^;w7lIPIYbz*!@K=#W-2#u{?Rhk`4q3`UZT2|~YP?~MFO|3ut^LWPWCy0MngS5HS!Y+V!)uu&rnYQ+Q&43)I$Ka?PMJ9Z+Zvn6TmEZ#>CeO((am?}Mlkw>6~B1UTBERdsC|D_R{gtn>@k@JX-rcLxUW+Md2Yb0vQzy~buOc@$#1kE6X<cCJfdF_)hxjXqiWIfuWl@zb01~cJAmVC}gp9VZ46abIA_Bvp{s-nXYL{@V#c9uH;^$cs?8!>aB21T!)UZF+c+mF0mKoM{9bpb5zc_WZZ&h6t;_y+m<qrW*WZO2Qdqdg!(L+-=Q2j`!JX*z`JsS}Y90Kp*j@6*9Q@6WtoX_wf;$J_r&DX2ou2PeHCqhTYfMOBi1oil<I^y>O#;3EP@S_tx{#%nHDn{nNBjXj7IP?}vcO5C&nqE+{|OuJNO^=aBioJBhn7Wa22EO81>MGWfd*(CpFe5msc1?me?kTkRnV?#wVpN=5N75|+Oq2R_)TN*&NVlthgKmCjmLcah=2hT4vVx={2N!{3?bsmoF1XCAae1j2&kP_J8zY<I6aw(eecsgqG;dnMZj8&<Fp_eEI8^qNRf~08!xY~!KjPT}Pck(~)AV1tt%oOS5O6shE(F5okK@lv_(O|R4#hUlC@NSgVF$1&uK%b@b@KxUvdHt>APeI}Qam_j0)=S_r^A|)zORcpA5HWywoU}YI+m}i4m|82bL(m2%h^zccfz?*^t5M8TJFf{GtD>NsMJGs{-mRhs&``nK_mLuHi&@r4#ZWXtvZg|mH+6_qZ1+CYT@d<7-Gjq3CsFkPa{t%Q<?aa_R9W8EJ(o^W9t*vCkBiPagiBO1mybsqzh>d6;;P69GHkROM+*^an-ycUc-|R*ZHs+>#PZ&5Q5rJ^fEx}W+t{=Q;w>(S@8^%88vAYK<TDEB#i2q)dTEmKCVC?@i?m4txt;JP{atgkj;^U3+K%VmM`-M5T9V7~c3)S>Nj=lDlf3z`mDtT-5-Yh;Yu?KXHYw`ou!4R%9|-P<Hkn9~)kqCWdn%+B&Y;BoH0$34xes&6Ne9(6FDw>Mc}@#B%Az*jlJ1n1%eklUCe!XbS4HnIL&awGt}_R;)y)zt)>a?Zrw;Pk|6b=8;OS=G(>yXcENj)Gii)pR;;C=^UxD6kS0szh6q&>usbnZLwZ6dp<b8$YF8-qZJHiv9q`IaLF4RN5&#_Xw%mjHykii9q(R7Nseq%X=Ae2*4!B5lTNIk*sGCL<%G(VE)<*a3ZBi^lQ;||1uxbW?iThc+tpnYf^Rh+nwfHU`w{w{c?&AthvT*I~AMAcS_%Wsw&R84;H3`V0J_W3AV$`gGfJ$8tApicsW%S^HL+5Zd)561oPTlA%M@>_z1&x%6-i_zNjwseqP7=Xil)gA`F5)O8RVnIcO(_6~G!;XRn;vbe+krmz!Q~jF`eS+aG2O^{AphsTgI!o8vuXI_D081Y4Q>WUHK|fMzpEytl$^si6<Su5>U4JYW<YQ&mWGI5g4Me&NStE^D2LW%)sloT>XHaDW+hhgQfeuVEdAr7N2X29LKcjClvMm$5B;oCvD`hL`BREL$Wx)2;?d{BryPcHO4DbxRv<HGF`6O!-W+74;;>omC0AZu|A>@-k)pBLR0{?i{pV*QL{6_*zDh#RXEtL_#MhUA42&k}0ays@zsm3NGLpuXJEgdBVhGY|so7idU2F%z$)w2OC{vOKd&P5#%GjZ<q3N9wq^n}r3flhzbzu;)dtOOPSSv_12ywREvP=PcR2q7L^2v*hKY8AJj!yT?h^G}|``W}<LJGQAR8|WmrX6fIh8~#6$ZVLQ@>9lh|7lFlu-l8tx*e&yW!8=_@fju|*ugCLy>?#URUaS06OQW(b*?lL1XXn??EzDIKV@k%MTI9C#8mn}KeWxBUMXHwY@5~IjjMTrw3%bwl3ry?xRu54o`lbr$-X7eNIl`gc5@?7DY1K{I^F59}1$iwYBriIEXjoRKev)VAfrI5wUENAwL(4(bt^ia1xykll);G__VQ_ciqm?Q##XWXL@jt0AT)O=ww2bHKTP1g+(~}=22DfhA#dYt>)TRlTCZ~uM#9S)g47L_dOE>%ha^qHUZc@}p_CZW-Jn;Xhg+A6!HTI*M<FJ)Ri5I7o)~7BPl-+O$>HI@e$_xB;#sQ$Eg~94z#YC*->4Hk=ZuXxyqoA`y3yxACEka{4KPQXZAfkHcU?6pThBal&F$kc}t_)mxO5MWR1Xm0SeqyXi#w%-G_Ng8%Bq1NJB%F-^ZBC}Pib|`Yd7gqq+Z@}Ho@-$$x&rG;=2PZwTx}b=!hi=N)&0i_NIf)R?i{o-ikFDu!ncP$8N;q_&SxK&13RQ$@;%pQ+gO$Hr_DAW*p(pQ`czd7OKV^zuAuAv)W^)w%FBIfBf|0WE>eB2Ccw2qfviJDz#!|`64VYb9o=dC;%R7Q0SbrX6s?>;vy5l~(@wsSM1>EdPy`_DRM+j2U7%=8;8<mIYn<IAxv-^P2u9o&HslfUo&F~#Tz0X05p{6Y)J7ONJ8J4jiD;iJGn0m^Wo18Z_rELj>~(@MnKp>&%+7{pAA4FscK*uEWqShyfvpF)pp@DkV<XE}SScatw>Mad|12!IR*8BIG-)6FxCvA+QanD?OC*02+9f|2H{mhk>f$ZYD_&L0SqjiYY*pd?twL90!E#<5sX0&PWX|_A2Ey6|S~9iD+EtXI<k}4_;fl6eL}dKHD+j_~!oYH>j7tG3*ORBW6C({yE|e~*EL4n--ZHWoM3`ophIT{4EI~X$EDr%h2&|dZ9>z&O(t>ErZv=RvZ8OcM34h;${WS;G9oz#vuAV}Vox>b-D+;&l!E6Rv6hRGw792=z3WThzin+G(iA>H4Zo?p?Uu{f+_9XeX&K?gEytSID3^nfIyfY*)LhjY7(IxJYR>zV^gt^ON_w)2(dpKJPhpedvR~B5d$P)>WY(`m6JJ2V&xItKAYC;nXv6jp`jA<fKk$|O<EQ?X-J+E97Zxla5VQa<--@T^xr**lH!ZYm|EMV@!fX9a{1oscEBd9CEeYmF=XE)H^;f{WJ;*WaZz^qPW0y^0tY$Xrq7m~(f+}qAkS+=&S_h;yE)g?3#Db}3zv?A}-kyEn}NJLOpgphQab5z-oZm<$Q;2IWYMiVIZ$^go}HhutUM`n0<ek)3mxF}KJHi3%(h#I_n*1l1H9FGfM?kDaXQJRpO(fO|tx`G_}hS-<QWndEG4m@}=;X!)x+!5;8AQO?vSGprRh5Be`OV)kW^m}f>@@Q#a2)jt<HHlnl2+Xn%!2r){Xy}yVwA58<UC&T4y?)^q=|=NKP5n~emaNg6m#{yW>lsbA3sEs5+^AClfZG4C?9&M|&AEF`Q*C7RhbEk!G|N60*tgYzg0F}p8-RIXyb|%yy73uCd*(-6B^*|{3ecI@wbI)|4JNlpk?8!WY1=IcL*pHe=oX4GD>R-o0XB`Yr-kf~pf4u)YJdw_YT$rWG#`!y05p>+0i}IM*wtGldEi=`S86%w7kFX=PyZQS|0MldK7=EuCf31hC5-Wbp7?VK^tK2?ipyj>+o7Dmh8Cb~n%;76+YnbkDuZ(`j@b?^%I7s6URTQ^?0XS7ku7DSMD5g1_7n!<|AM?4D)koOsGwACu~zUDV1)Ic7SO0F!66nD7;?{!1!%DH7|Q-a=aw7h3TWjwzBmQ-i!*-L=<tXlohy}f7>|mk(-k03lW9f5T~1w@PAI^KGrgN<9<I7)Bv3m#jZ$yUrf5Sw4I+82!ESVM%PRKO@*Sbk3Uo+<qezXlbhfrP3={z~`u&6emXSi0lC{8sJ0W&^(N$^~wlvP<v&`7Dy&^Px8><Kx>anB6cjDAEG$;T!-VBY#&jqvM?uUWru4U`tlLX|$4$(HwT=6&>F@vKY^t@130>st3YU}$IfaCUE-}G)>6#AjOxJ?Enu|UGPx<%_3bR(Tmsu;IA@Xt{*tkd?4M}XLyI?mSxDUh(M*n)z>6{}3=+PyyJJ4}G1D$LQG{`2k?V5tE`N+9{DgBoU^pn09#qk=LIyw3MSDV5{hR7LQovFaRjS5^@%Ra_vdoOy_kAz!cGC3w1Zw*s`<91GxN;iQ}qUMlc+Xn^>Laouv~*Dp-y<V0q%x`Bwac2tUMQu}j-LY033?nH8Tb}xd+31BCf6aWftJ_*7mF#}niw|Sv>!vA#Dr&7N*#G%)Qm^O@Sd@1!?7Yh8lL{V<Zf~%tq+7yM#p%n99XidVS)QX4EW>S3QeTy7;Cw|mFX&j&}m>Yd;He<9O2&NRWkF1q2b9e+u@pl|VRy;7~kHc)!-0<aEJSHZM#?Kjm;IDq<7LY^_yHJLPLG&YfFS}wQnc&(;-N*5;;Q2#Zu&@^Gfp1sN?y!$)tg{M6SbfE=n&gL^PGtU7dw?~s|LjjLGKkx!vZBu_%<OTl=TtJ3pN)jD4X|^lFi-_>lr5oF(V3<v5#qtyHX%+RZ#kuH3L?=BafNz!`F#shX#uv0d-&gQ`l1sABr{#b#XtdD3=v~<&UhMUpCp1cHa{O&$0NB}`I1<y0pjI(=+-eylLr)5wWeM=W@C_}(^xW77L3(9WRqK7XRZOh{yEUyZBT#>xz2?GEKf~UH$^xp%wEfFWbx}jlzO))cTPM|`W^zB|CZ+cg`<JAVZVX!btr*2{U6|`c^GFoqtE?Klp~zmz36V5uZz?%$GQh%4?sPZlo8J*NGgeV&cMPVmMjj{FK18Et7Ds<BEKHYUlDa+P%%nIeGk|1UWJz@=!wbNzXqjy!Y(Ikt)@1<C{oTM8G~DqMin1BB+G_=f}=WIQv3|+_t%$U8Qva81CMkfCeq{ziJ^y&Ub4w=1Qq|NTc7~*C_wgSzT5XG)QeJHv$QdI(tj-FW@g=Ek`mS#xktUqq~T$Fj^km(B|h{COm(C|L=Z<>a*cSP8}Q09f*D9Fe^@4IQLZbN0p7SDa5O4L=uCAgV|L0NkA|bOD%T*88i|cp?e48Pt`0I9^Rk~<mrAVCDH#GRWCi?VN+SuB?~L~jY?0-2s28k1R07(nvWGun7?B%6JX$o}$2`a@kso*CQYqqU14Zi{sVoo@K{=ibr5@suv;9s8pHsxYUa%3M8|~VVB1uu3$<8Z{s;de$zGiM)w;h-oGQ=^?>Qc6lRXFEMVuqRC4wzoov)|$K@gu6D9l1zRZ&gMaDuolV9<f~gGMPT}%=Apkv3N`Z>e<}GGx`9w8W(OK3-(iPJAzA#4ht%5lKs6tg6|J+H4DIbt*}RLC=M=#Fode9x2%{$;n?AlHH#LO()k}6p~pw*g&_Iz^_?Dj)0Jk_xk-$b@d0o5CG%mMz0Qu)))q?5%G>nr!iP)NY4guM)t4#6fAy!XzQPyN+p7@exdB9KWju_>aFIqS4+EAaTz$+eY&!o;>5PJ%^r<p2)x4LW$G|l#!2DXdRHHB038a$h1WTucj?OH{{ac;mn-8S8+TXA;aM&_n2&$8`I<Btdoef;hRBS5_Ch9!Y9(y>I3U&Saw(G{)zkB8cpViG)B(Yu21T&-oD5Av`*~%4pj%-c#fJ`dxMQu9TL}Zf-%AT!>SiR!0A}0kSIG32wfH({1+dnkc$bf7EG%Q^NX#N@cEeL7s$<3yPQL@5djBbhJ2H7`dtswG5j^!3IEaVd>QxF?vW$#9_?}rjDd-c|ahLQW1ec{2Zpo>jc4frlVzG0hJ6TtYLS|=_(&-zJBV|d$Pgz4*3Xb`oA`myp?%M8~<ny!h#+Hs{e`S}iWuYKJz2Q3q)fiFf}(kw6<zj%^IBH{&Cz{G~JzXJD&K6%LDU#y&vsYY*=mum_NyT;1tW0y1ULvx==M2?X^ldW-oeWY0sDS7qXUq!xK_h;vGxy1ws$9<>|A%Gz$v7NJ%nnoblTo&j-sUL^u+x{Aof?Sbpc-0+WWN-u7`d6`=784wpT<nZv!LU8n3_A_sAfY=ca}@S)kw2%={T9V0+9`T&-?Yb<>%pZV@_1|;h3+XMF~vNzl=$I3_93FxDFI@>MSJ5_vsk`Y-BC`SW8q#UDAkI*6Ee97PaIW}ABQ+wVdG=*T7wrwJr#ykaCB@1+NeAXL2@29aLj>M@V`FQ9#+O{l~6dw>x5{++Um<vta6WRLXJ!8jr{16OLcK1J*<WIpoMJFZSkq8S)sF9R=EWOl5i}RMI%ZN3QI86Mn<m@?p~e1?HDb$+c9<3WJG;P={g{rkoKpma-G0(6j&Z`vM5_dw5ZyZ?xU2^ppuNiW7uD&0|?MM9&Y}Yy+;hpZSTpA)tVR%J&@r*YcU5#DNS|9Qol%p(g9WBxR`dKORT_25OMC*pfh+#7b!BVW<K?sb5{(UZs;|K@7Z}fwQEQrluTT=EbBguhZrtds0#5fQ~9^{H+Miqig2yi`bPC@%-c}vsZl3I4z2pkXi>{kw06a?hl+JaZ?!SbIaGpTKaHsf?o#+yYKCLsW%Bj$*IYnM$J6dbXcpENTm}cB54{nlFL2yu4x(Z)<vt370obDQ5N$uXddlR%5Sy6?@R*H@5^iE8!W96pvr)1aY!P)iY>`whM@OUu9T>9|MeQ&p`Yxv#DRGz7m!vu+@c&VA*kBfqL=Gw$Cd_X=qRLzi>kB875*fysdnK52QK|Iz8KJXqK74F*X$o-C7kx#R_&dM=g9qbtP4!xWjg}t?-zZi3M2{bI)d%cnDK)f-aKkhEL6|K9XEZ(q4oUF~f0^NwBz4gaBdzC&(I8+4h1weLz1r4A9H{m@KDkt`iwY$Z3Fp`fSDcL2gHYM;JNoOx_w^CK34pba+a5j~2(I3Nac+n4@^1@_yMQ4W|I;O8ebuM7t6R#5Kz0g1jSMAh%N_^rmJI5`d(nc0qTBh|M*Mo89JzzU{NfKDBaU5SlxE^HDV#gw=st42LBZb~p;f=0>aU7cvq{KPhm+Ip{6)i$RKt(-GG+IOdZeVOJLqDG!S~eQTuw!jC%efG?)I!Co`c`JNz_qfK1Ii_x_@MCbNQBG%n5?)#}fLVP4hemA$UJObD9!b&5pAKSgnF0cabx-Ze?Kh8_cu&=a5<lCr0#E5@IUcN1qVAu^9Abcf#)W>jf^-Ejb=72okKHctC<($BNZ+)^7sXjTBB7gsh2tmu|FuIAvK<1Nz9S4Z<Nf{V2D!m$xskW<YzvK54Ch9apOT4Y-N3sb@BaA-oGOtwbFc>=t`;`|)pD$qo+bL_8c_hcm1jG5F;I4!^8TtUXX|n?JHY-ceWT2#9j>!Y(xSBuq>OjBZtNNVg@qW42Hd(zV=>1DaTHh$d~v^pN#V!H5?tym8Up>hGd<v+1=BB2+_xhB4}$t`G7_jw9uRkV-+``{wM^7Hsb)?1T(*ZTjlkX3|~M=c9xuhqx_eKPA@%J6(^WPDFl4H|Yw3ft-(8tqVsx1756dU<X663O*YMOAb3bV#ZO3GAz68f~X=ZF;mlZ@`rJ8zB|1CxPzkC1E9Htt$CX%l6K0}c?V~q>laG(9}8?*0CwdlxicL2L`~)U%zK?pDd!O`MO#xPF~yV_;_!)In!7;`Bzjyn(#tx)G&1`W;?kXr2ubnK0wjJpka#vWXi3$~U~a&t3C=q1*T!9XArEF@5BlURvZZnwDfXYjS+RSiEm5}`0opxW91$gakPp1Y-9C~~2TkX=xJuxLAJT#>yr66V!F}-Ba-T^y)r@p&<(?hKX(*4LBmQ2MNc-yhLhm?rPWl0ZvV`$raq7ubyiV(s9iq;XDNpyXu75}MZoW=ZI!m($6w5vgfm(!gDBX;{+a(5eFiiCmPN@DY6xx+J<hJnKJBomMF##^#Vwb2(Jwrlm&r}HByD#hrY{>kT;WwNGIsu%*ESB!Itabu4vbK<*>qEcyp({cFSUfMOQL*s~H?7#c9^AddmkJkM?_uaQvaH@uqbH|mJ~0*mZ`e13v=(b5Fn)1>3~r0%JC5U!R`<A%*E+`3tGNr90xl4YZ6CU})xJft7p^~-h9()5%?n>HfjUKWt7|4o5<m?(>q*0Fs>p<9Yo*_}^zQPNbaT5snJ?()4=;^7Kmgse?cm(JdpVMq_I6I06DgE~(m><jaI4FYR8Vtei3o9Ng$7L+-5a^j5O2sk6eBA1=2|!a4UPs!1C4Y+MJORP)Ce@x0XV@_I+@Mfoki?eHQuzA-~R8L$24-ySF}ay0GWtbV;dh0jd*^sd=TjifX+-UpTc`tzXtIBqK017w1mPyRdVfE(4S5J1P6vqL`A%`6ipeX+;d8Hvm$ZBu@t#0rj4~c!}0%Xt2gt}3B|p{f`X^`f%QM+BKRqR4MvEhMJj?5z=t$MIp9+7%wnHxr5YujGLH_zuystFD25(l46Kd}L*+qR!G$PQJwcfilB-9$NPKdq`r$M&<A?Jw*H<v)j8kp4ir5im)~u_~v3+Xn`jy@DgbNKR7A;Y~Rf3a-K@MwcqWcKjv>%X;s6ct5*b3tnGZ36{xhIjRqYQCE(6y6<lny{x`%KkMDnex=9FY)}^+5#!4V(tk*CuCz^?N2!<#>KaFH5r82QS#TQR<2A;@FX_6R09Nbz+v`XQ>loSaqc9K&DIfTh58*EiB@j{V-S|izlZl-m}fp;uW*iU`edkLd()H#$%OI-u1wb6;t-QEQ&N4c5zkI_h-aifHat@95nxZK%0yd@|8X_^at+zUUcN8zykXB#E@YuoST!+hn~Igh30K$aHQ4;Zp|^1`wErHk4Eps?(R!!qvv`FiXLjv+%ezQ*=?mSzqxunyrr=#&U!PVc~{x8HG2G+?LtgYr0RbP#2kr48}Kw)NTR!+2{)KIiVj$`Aq`2`&dQ|p>j(!1A5^EA5LTdQDHC>33b%XwhQ$jG09NfpHOvf0`;W;7%BSAwJm=5_pbY7ut3fVqqpSm$_}pk~O^wLlC6B<czC6I!7-ul%o~eQFVu}TH<w&9ba{1X(6pK!GhLU|Ei!D&9&d`5kKTZ+8DsIr&MSxnBxSlWm9S*Ny@M|`LKJALGp%Oq|%FFg#&>LqwZ)RcBly}q7W3a-<!}>!bF&!<NKYFTvF^*>#nCDZ~xL8coB56k#2#WBdC?RB{xK%h1RjO3W1zNMt7uN`&I|oTzIDrcQF8B$oPMaP8WEVUCo{?(oEZbKLY?UVy-h79kLj{hids32Tghy@WPdQ>q*o-8z@(j&BOQ@1IjsY2LA^>L+F2$<(1Ty&zPa{U8SKy4Z?E^;CBYHc?mWr$%`m#K6MKx&p;&S(yMJJ)-h<(xES78c@Yy8$?pVWlXa5vp5Tv;6d%aaPD489teOy|~3Sn_(B!M;US%w&tUO54MNEgrVwxE-?up#eECVCHK{ERlE_u|~pHFi2=%iy9JPNPt+x%U6<^8Jg<l5rBGy6IVbW5k0?)XehkpZPk33gSVT8W(>lo#2@YX&%gK)XeN9%UfJDE&x_|mzI;#Ft@)6EeSQosg9urK+|aK(NQm>*MZ>R!FLC$E^fNep$aT$#75;KS#U{SJ*#$81n*%X|m`&uI?#(cFzg_Ex8!2;_2mx5#>Zn`9Sf<)L-qNEQ7g$<FqcX7g#UKPaGxc%r4fi4Na1|g=BclkPm6Id*$uk{K6JnEY0oiq_1+@=#zy~lW#d7SVxw8XIBH4%<*r`4VG?HXIuInG*zc7g66^uc~iR5?jDt|1WuFJxe8-G8)+W8L4X!%%J0+9v}SoJmGP}?b4TZ>xmYUC5c9c#6IB0$C=lGTz5EQp87s;edT;;MD143!1@y+I7|JE6`G36ds-NY7t=DoU_}d?G0YK;WOD+XQfbP(^ST7ys1SSCxqK8~iP!FlHpxYo)n&G0(kj9!uI#y(oE3`EZ(#nUHfWkzTBUBJ(SK#qO=*8kLFdW8E+|GhebCcaV%dd0eCF=X4YtrrZkAojdB`04)B3Q-@hZjRusqQ-+U{DF2HrpyB|8Lo=&KD6D-o3arUjOH$kO<S)aBigShk@QD+B3Oo)%2-z{x^A9wrc|p+6rTBl9Jck2LOQ!{q-L)CfbVv-mHDlpS4Pv~Q(gW%wo2J<*PXHr0#*kRTE7h(EUK|2oa8>;HM;eb2q%q4uz@@{7@mOs_&2hwAsbW}2h7sU7IBrKdyFcJ4mx&~Vw42`$X1jK7_78@giRU)p73?+)`Bvb&l{qrT{iPrc41%-YCPP3e(wzvYlawhi^b%@;CouSl=KH8L*C$Po>t-CR6a<!=xA(AC3#HkHaI@~yx!<dqkL{07(-m{dmLXmp9ant0NEu^Ru1E8GzBDk6W+VCD$_^3;x;F$BuDwcTdh(TVY=ppcG+!Oy_s%oZT{jw?8n?0@0=j!Q(i>W2v;5yrezWe@!9EaceO<Pam4)pSZRXR%vm-fH`7@$R(PVw5RpCQ5+c>yQ+a=GFB|8TN@gvN3o_)RTKJnP6I=*1vChGIZ6vRLmQC;OcOC8FNm77sf-W;e;+rE*D;zQOZix!V%@UzT*gOO($Dhh+xqGDLZKh*^!6R`ShFt&TBxE)MBYE@9&K$=)N4M*G_C*}MHIm^l65>Wm&g-7s${?vGPRX4V22PbO{^}Fb_Qm0s|jMD&}kGmZY#RWg+<^wDZ*uc=<-s2c2m@-@p!oM0ZobS<b3ze%?u7X~s9>PW~;jxSy{=ml2!eLcAn?)Va={c)LY?%|6gR{wovMTMK1(qMl{q`97X=(`(zz|TnqgZRVsO)jDKmZmwUPy_ug8hsoTyoA0K<FdRefA7K+Thj2o+16oXmT5R205OCZ?dG(n*n`-=bAjGgrqu5`<9C~8}98*^!}>5)-yErkb4pb<ap@dO_ZBa_i=<90AQoi2KRBxxK#!)Ihm@#wW04%6x}{(SVbbKq`<?;S^uyZOE<7*5)x8bR0iV4nABl^LSZdeJ6OK41IG`nC+`3YN^%fb1vK7LJ5gjan;q{ZbmcLLa;U3|{c!I0QUy@J9MBikvPyi85}>FueVhiZ7|q5_U4%hnmTthdppe>`h=g?EAOrvw+Q#4_h0VNC8#b`q3KI#edn>%Gz(g{3aCuRMScW1HOSFO-;J`gQ&nk0L1Z)?=3(8G%G^j&peRzQ3Q1ftXQK(&O%VN3NW=Cby5D3LXZIk@fmjK4GDo}yQZGwpqe?zA-{nAmS*#TzLu0M3498Yy{hBMtjz6VmqATrGsM1<&+)C53X!!on@_b`0=G#>wjquF21MF}7V6^hH3b8T|kk=X@i$EI|#jSaAC{9Y6pUI#Z=Y+8_>h7j5*P;m*30?-yf3g<OO#-{xL1;q5m2bs~H8^}m+zPXF(TO(J!kSNZX&BElS`kygC;?4NDRy^&3k1}lDrAdNrx_9R{7?ZB?g_8lnDyJkxK9CB)9^_2LI`&sE6oo=AT8SJUr_mT)Z4U|S4a`UjPeNC9swlxQV9Wwn;#e9M31YvZscscVVr<{amGc&$_pnfY0UbW6VdVZiw4+WGVEGZYEACiu5S!eP9pPal3mkfp=M)9sXd*uD0*$Wv_BfeHOmpZas=8hNBX>jj>Ayjl!K47O@HlB=l&6EVxhGG@zuo#@vztLKN$szeU^)m$;V`8!kGhY4)i$M;YC4)4_<o?{j{r=m+}z>h=LLb(Ha2N>aLd{JiS#?-Sr`zi62jkC0*a!>AX3{?N(&6>&w}B`v=okiZZnzMIm)yt5-QOeztyx+B~K7f1S3x~1EHPWTOv7?N}>i7hg!eisehTTrU;n8LuCFw&Vy&_x>6JpzUn?VD5j#=%PfH?dZke((tA@hhXq(<UoF=ewg?{9!5>1a9|Uz)74!gU?8mC2`_p75N&#BZ1yWogbUaq9)$Vos@jUm9eYAO&3XK+X6CIr3SdDU^d7VT;0N_Myt~HuCrz>XR+eF_lihzM4goWqk?T4jStWv*&2L%zn@-fBPwM+j&_EE5o|5_fr>IIFsr*}&2s!PBpp9hW26<6Eqok`%Rmn%sRz9Z&Aw@4x4)rje{`2j#%vibP~@y+f2{(V##tVS>yl=;KySZj9K8|bNqG0N3KMeepZO&sR3yo#)MjBeyM4iYh?K=E*w&KLrcC%}(hgcB`BW13w%B$$n$g329t;z3OsxXHAOB~F-tz-~5W)I{o`Sy17}#VEmVUp9+7k^^|aF)Y>TXN)`f0dnvAmNZNHA7}JfS`XMPt0E}v8WZ``Gfs1Zf%*mqz^cw)6AfvgED(6n1S0a`7D$6tRy*80YPMn?CTUNb%(%QV$zUb1PRZB)PjrF}XBu~fq0V@09UhAHdy<mVD5kbI0@3wE(s_*gTSMYmoa$Hc#t!j-G3&v`?wkYwEWhsi=?L@dpY?R^CDKK?)@m}<cNau?g1|YYfUWyv%B+lF!l@PB$y-dP(YZE1Rb*R}GgE#yg2;+Ii9l8MNjU!;WsLlXkFW#94@Cp>C#~K0+gjEd7Cix{G|oqkFX^}?K6w1tCtJc)xNz4j)FmFnN`Y|iBGchiq}Oalwf_FU?b7WQy{DepbKy+tqtRp*+ntV){hHTen$|y-)Hl}i*NHxp)Qv%uLbLMegi|O-@SPS)TW1nZ>=GWI<sSuJW77lUzYH-o!ej)1m<A&PswPwGu#tRvxuT-@t|lo)fj$>+m6_2E^{dVYOQSRqABIVNgX|4tOB;e2J_K&GRFg5qLBrLt|7xI6lj0{n55PvyfyW+a#x;9C)INlq!IhjM{BN^B6eg%!^mY`9lH#|gk}QROQ${ZHB0w2}(11*3?`}Ud1{nk@ZXOVg*lDeh4*=k4mzo#aT+102wQ$uc^o*#*VytG8mMk+YFZ!o!@5U!vxOY)jC#HX=Ys1fJ?(VuDwE}BE1bBoq0#)*8ZptKxW?eW37xG8Z(Laued<EFa6Z=@<PS^mpsA3lR;lePDTy&Cj1w{zeR1NjIL`jvJZF5Lx2rtrmYzjRbQK_$g9EsK78~9FDjA7V)w1KC@*fQ24N<W10gyHiy+7m_H$MA$_gqDMFSx&U(x*0#zF@&Hp1hc>O0SKxfCQnk6FK+*GIb>WOoTdhQ+>C0bd)Lr$xl4ICG+cV2yCa%cjg|PC_|6HZRXMT89or(y0S<tPd!`(P$9&c$D(8tCQP}40XSXVA4Mth=!+sZi(M=svdv%!C8(9iVfNr(5v6yKIE^T;@ait=J29fJn<C0{&QmEzK#=M0bvZ_dd)|;*5*?x8~V(tbKYb?BoE;eR;FAm1W$Ms6Ud5XhQAA55PV}9vze6R2tnF`SmTSyeCDbicAVBh#`Tu)v1(xdcpnk*k(sYCm(n+%LvXRgyl12hjfSgZU;NkL1H@^lm!CGjoZ&%PSZerMfbpkq$I*II?e{n8}<FO+GKGV}w*%ro0v%vbKF5Sp;*<SKTV^*}-uh3suT1_jU6V=bP1bt2mgx18Dt-GheA7{LZr4vF%_#oRf1p?Sr;NlY7^Vc4_4zi0nTk81Bi*PXWVH14e<+2wPs4GWJsR4v{)E!nE?OcLxAklKr!jl;Ex3@p(R<pquQEpDepOZgFC&5{}l^*vsuqd8yAyA%KV7wb9t?TpwNc|S-%1~F5p)I_l<1Yz$&_eyV?Qe7ti%QzrTrufTh0z%;W+yB&I^vYo1AD!w&S{EZ4#)5BH;EOVGxl>V6H&>SHxd2dIhhfv{&tTTGE7MYe3xy^>J)?bzUdTQV3eETucu52{JWB82?Sou!!0LLyCTp<7(&JEe7bh{tkplvKGbdk~a2vb88h(Ce*(~2p`Xv)$w>;=OS=6INAr_5cis~d^7#wi`_03MDvc<!Oy!ZkNGL2*P3*#(m?&WN0{^l>Zc7$aY8#g&NY=@Ncv|%Oh2T<n>uqEV}@R!GB$&T2&;n-Q;LfM6TgU6v(L(Ha1X`MwtK#fjVM^XYd6AD6%$$pjx_KfRv@l4uAi+RWpm^k`X-Q3(eOnz25$Zes|l-xjf;Y0iudQ$go&8g8VealpwW*<pB`&+yRfOrwan12-il7j=nbZ&{3kB2WJnAwH|DXM7IC@dCCne)P$!$f+nGE35%SnnMf?v{3iOZ>#)tDUiT<vFxA*M*7sq}TEU`*4Cmp@w*7RP^#tKoDU8+cJTxZuJW#r28i0T(Yjuc&8;*iKC~9P|af<(&1iK-XTW=X6<)_uis(b2$o&<T;0IjuI2JL;-FOz!6#v?t)A9RR&i(Gg*vrQ1pjY^jd?oKt;7(&Z_vgcwt~GYcu&Qn8bTZ*TEavZtz)KgN}d$|OCW#;4hTcgtiQK%z*uaJy?X=v#lS_0dL~_yU`dz&$^0=dI$m5I3cFWv(FS_g8PRra+nGq4fMlHz*3*M!@)E$cy>cg67WVA={Q|0EnOt>K5hEX|heA-)0=rO5QH+D~T1et1_}p&Q{d^8VO@}Zm#GvD;dc6sm`tEz7dVA=kmu-CGZ=}%LbX%8m?%Y_Wp?_I#r_&PBeuopgOLQV#(wD$f8C<4NY^cj60OTHf0&@F-35eP;&&wby7aSQMIJ)VzR3R2nB4#K-Xj8U9f_LFu{4j^#ym;Um6;`YZ+@SDh#l!IX&MHm8XFxlEcl8N@_8*(OJ(FI2Xbac_WH)1Eoe4Htsbo&Q81J#wmrzCC6#{&){!BWa4MJ-|R_fk#0)v1b%xxf!ko~C>!rC-ODS+*AnV17Cez<39k{<1RF#SSG>(zvRF*4*!MHM}9K!!=V_NAbU%Rd(cFzp%g3Od-;0+ZBNYe#{@H2G63u14+&^Dy;cJ0~mW5{S&nicl2J;AB~31c*{<eK@UE7e!VH9oABOTAm5yU5quuI$(<rUfIOV+m|Mm*&lJbX^6l+bR4CuW0o`?QQj_;e8~qAJPjfq4Ek}szkZoH87=sP&MNpok`FNa72S}oq{7tG;(3)&;G0h1ZVCprKMhcnLjP&$n6fhpJ{rF6xMBV|&p6-vbsEil69}1j$$+oetbe5*4mg@YsD6RmdIaq3Aw!ByO_137De#gv)wECPN;!^FATZP~{$?=+9Yp{c*#$UetK1W)pH6*cAdU6~aIme$7mWWA;FAw=1s$h6;*n%pn#72?X%ESCn3fx~5+r@_ri+E3NMU{e5qcg&33+mZ588S^>L=D<Z<()-6wHKB7=w$4SR+?Z2w!aQrA7SD>cbiRAI!{*Nc?|)2<`OU4UJ#zP-s$nxy-|TP!mpcepo63BMfAPSP`ik+lGYwZ-<1LigQ~3m~w@y_bQ3g1-?}EoY`5a^jF!sAvV1b8Ti1;p<o{bP2%z<49dwy14IRrXt+qCl6PmcMh0b>MIeoibK-Z;Yx};g@n{{^KBVq;J!YA5zfZ)%q#4Tm=h!Z}%2?q{4C3XJ>O<A2#IPc^?R@uf@T=1?y6)}4)>N>T@3M4DiYf;1>^+CyT0LXE2{4^!U*|M7=;TB}qd#4Y38K>$OgIxIN7E920}D;!uz*Dkl{Sshq>L;$s*S3i_<4cwydy~_NSrF`X1+dXZ<R8OPnW{KZcF4sJ^D%ij)WLJ*lBPUZg7!g5=#4HWd{#L7e#dst>kGsjvxGIgWI3qU5#~NH{E00`MOOoy9LbDb``uS(!rtft$nU%^Q5TTUb(K7#ZMsU;Y2Bf8s_dD>B|pN`JJxuSzTOMkUOP?kbES=nu%eTq!WG@^zel<jPGU|-853Ux)g*Vvc3+46itbdA%jB!hoOL~)Jk2KCAtYelG<`%47L$jkPEb@?iS=>B-=^I6!GSMJ&pbd=F&FhM-K`}l@A%FzVwCh;&%<!eK@%q`WVh>0}`;L8RQWkn3cSq+P_a>RV#`)1#gR=j&7H}PI`A!P2SdiW>fT3g#e)g?VhDmzpCRturctfjcqT&(y>YcOded#HK1X-?Xzuvw#CZ==GdT3Tq^JF(MZC<A3U<Nmn^imsF06ss$@rEtC61@KPR+tz?=+o(Bxr5R<d9nNELKg`sc!?WBrn85eE2@IiDlaO9mUtF+tGo@xYNzUf3rp6(~N_@N3_v&gwH-X-IRMxA8Jv7>jxmQXnbsWVkkr-u)FgwvKXqULin<gzstOrnsBM!%A(<a>t$XCpXOX>{}jn(_=PJZg#nE@%#Xw!CrQM#$srNYnuQR6#wUut!1Xj9J=F<u3-By$MHPAI%aL5QkCN4WC>($ihy2zNLaa?f1=-tbk@byoGiph{><Zm_W5G%mYz$Chb2UW4QlTi@KTfxMc~WMkOky#%H6HQf(#C09F_eYfbU0^xtnpJ&xiD7xsCFyh9#{GaRNvV@IUuQtp<f=@Jg~XGrbDX`xk-g*GMW!1eP@Qe_^E{q*NJ!E`N&>H2mJhEi$1b%EAz6^!zo^$c{BWJ|4~&m4d7fd0nJn7)^;yo_vc_a5+3>7t!B^?6G=SUG)N%j>4_y&0y**j(<4erCpzSl@^#3Y7M}SgJK07C_3I!VaP!~tN{(HP8`MMICTKSS9d<Z=r~5@T!$r&wRc6)AS%Kop`wbO4a;z5AYdbu8Avhsd(ItKjB9*RX~|~?LVy^~gfl~?!?K<$#&0oEL2)1SnDX(3uvYwZ$c3xGy^H*eM*(C73&hi6zrTFBh-%o?twm{u$h<Br^0Rh8+Fps^VD|#nJn#f#EcW&v9yLYCr|d~;VJOIU(|BaHU&Fea4UH>0laG+%dG;U7{}5Hg)zJ3!vN*wt10cU;Bim!TNk*Oi$vuh#EF#FP`e-HorTQ3;^)+IdAd9Yt`EKGEV&Dzo^HVs6Mv&FvkUB3N2HMBoaLtb2Fw5@YH7F1u%#l@sm$MF{hve%b%VyZ<ivc{PYK~i_=+9;Rnagz#f~7K921>{xw;Ii{!2M6$LXc5>pLy1VN2ArQahk|OPUGnV<P%!M(`k%z&ehVOFd_F2Km<!UGGNH!d2(#tBq&<lb+&l5(ZKJ37B!pp{$Z-N>g`ijNk1*|8}y2L>=1B7Wj^F{)4@DcBJ!D>JJc481rag!e!VsifWO`(OV!80$EU%fc^IbE@^2(~j&T#IqQ`l}b(Xt+uom9!NtkUs1petAx;BLEay>NVwH}qQ<np5Wj$oNru?}Q0`8Nj?kzqrCm%S<EIawq#AUYX+WLFeYzyOQOw~wy+);Mn$Yrh2=SI13a>V!9}=~(Z;kTLNX9BZK<F9y6P<UXLy2MLq&<dcFS;megIY2+mx%CsoDJKbMmf{;ySEZ?PIuzyY1wOU|#vJn2c7uoT00rV#<?(_W2G0;M#poF-cogGx^Fl8Y~NCaahkf_j4w}>jb?hyy}3XN!qEaH@<o%n81xf)Oa_jMj=VmJ&iUNq%66|3reF`C5=e6985A^=`thGyQI#pV+)@9#&#W#cha*uB2HpfJuOrN8~f74<^NqxU4v7?qnJ>HpY_U!^kNXGxBFiTJ{XrB-As<(lI$3l0!EQB`PD$L24WMpsTYF>_im^&bBil(xN~K<N3^-XjXO2Mrb?Qg1J1<N`W65=s1;@dQdsF~!)%R&&0xT!L%bxll@!oATXD?~S`X7OH?G{5eUmfnIO}d&%5<z|H`3@!K;&D?|XJIo2HwpQgz5_sD9Yl-X2U@<S_N;D|yb+f^R#eK9G<3N#s%Ez6f#tYow5Dr4zL`_W}-CGcV0?Ufkbwik$=AHF-4vNxVCa#=+Hj5RBaG_vLX625kieqd;>Y(T6S+}!S1ba1rZI^u{HX30-i>F|c<?G1Mui+v~0cGpd>0AHO^<&U@~Kf)H*1o;aeJOn1q2CHLaxZ$V?7r7E3WUyP*2x^Ssx#qf-FUWCl8g)U(_dD@Mb*P-P04k)_zeNlz42RIQZrqh`aHXafpXPCofJk=xV-(@_CwYMidO48Mv0j!`^iVco&ORBr2j6w6N^RBm70uVOgtVzIFxkyF>2bE}ku`B0?%Gw>pn483wsH@R=5cA}lmpOEnTiL^5!-Hsr9_(&8<aiino!S{lb-k{vy^Bnr?EXsIvW&y^cG{3WWmG4OTJ8A$*us%VSCxq9huIQ|0Rr~A<y2aTD%|Nt=WLuf^cC1Zd+(&f`NGxp4(?m(hCZFA&&DISZNy5H@x28Z-V3_f}x|RRaP?%&)M*U!xJ6yJ1qBLF#mn7oF07folYupy@++=VH5K3Axt$QBS)=2Gmw`0CsvHh$BZEX!?LqKx++Ar(@^;(56bx6^QV|&&rNgB0g*?YDGS=cGU;9!rd|NX-UzpHY1jiy?PmNwFhh4RgB<0f(4i6zn5?;V1g1*7tYX!R#&M5SSW>3Y9H8<hu+|IMMTgILVu~aHZ<KLe{Ewxv(B#Z8fZ=N0jL@di>O#AFz352O*a<u!*!7<xjS)Xn3Rm*bp$VOBwS3024eKzB@aj{}RLZ4KxJz7r&mCAfSi)NXW|(3-X%6MtTJ9Wz>!v`OQ1|H3CrBG3DG2Ae)u!kAHoeK6Y9$$oxp?QmMqsEiq1eY2p1Rj-uG?Hvsae*D!3l3K=s_LeAQ2ex$mrHa-bdZaxWY?f?ptbcpML0MbqeKz1>PD0AK_Q$56PwUOW5@!I@mYcKgPFoo}=<uM!#eaJ_5JxG#*f?VwbT1trMszNvkd1`1psjqBJZ~%jO+-j)>|bpJCxh-S~&*AN`YcJUVr#!HxW&LsnS<Rv5u+xOts^RvqPJ%b|gO7%tYcNem}me8;Blb4%}*z-w0{PC$l3DUrp5K%wUv)7oM8RiXZ<1no}E438%&A3`%S<7Y2Mz#o!g<hJYORqVCha}E%K)^#8}h;VeNb8P%>1+KTNNoFy>{GcRBwq|~Y_JSGdr(7&m-5I$RbjcUeF5>pqS@O)BZo%N>ynQwqsJDeOAOILn_KmXe9qT*bm4!5ClDmt4cZ6~Y{$C9)i4*$jvP}{;mI?lBv5+#+Blx`hN3npSA1a>cW-QkpWA(uU+Z4UW>ou{(+T*<VmV`nw|MDEa*PZ{*e$wuDjnd2dR%DP%>4LN!aAn{bx+hmtD<rd=pyw68P@<(o#n>bgE^*>b@5}-fYW{X<jaXuTEvfTc;!JtI1=0S>BG%?Et*ijbQf)8%vSpzJitidbs4zpRg_eNPMTW&A!nQ;!^&XL`WWGCpEzBz5pi*bkI;TQ$a3j%RAgPZupkk@M&c+bu*)3}YZZ$lP0$$vdggXj5&+NwQ(c`H!5X;O7;EuwziDWfMBw1S9EYBE#!o`tKxFabn$b>t5k7zeg$-X3m>?=<Q&4vhG|MOtV@dQz&TZ&o%QW38WkE?eYF_hRi{Pw4gZG0nE0Ck5DXc&K#Zd;UC^d@HhJ~8swTi=8M-X=J;&aj0v?QPG|Ge-X1SmiNO2bkTg=x*QgOsI@od3ag`w{d_;bToc5<m~*d6p<P63>sWv-&J=|?YG}fUYJ6_H{y*SEG0#nomY^MaXt&vgk?;SO5GGNt{3+20*yXpWjm5v>tI63(%!IupwVQv-_w9#jY$X5#S5jDb63Z*F&*rh8BMCVLqBog{ibe$kvi%c(wJU)1YD#nB%?rBM<{RL8>Q$yxWXiE+#btP3-4RcOMR%8agb;4<g;m{$Ji<><3ABqQ;*ZNGoR{`5zRD4KPLik`qOJE?m_1rfv$g#F#o{$6s{K~C@RX-a10z!)yLv2S|R_M4t-#Jo^lXLEYoUs+#rf3_gO3zS(zmtFOj>erC6S2E$4R6$hmbndo?R-&jmPyv6x(q1;e&FU6pGy^}w>AV~N*-MkwMvfD=JqBUZ(=RUVM4Sj_Lq_-mSKD!>!IkpkM)hrT&)vJX|!+D7UXc^U3VLxWFSC(K1$@Gz{xi$C52<+&9ItglSXJ_LACf)o^AkU=MTckr!bGb_vK;!@Xr_NE&^ZYiH9DzhQ10)Z>8J?!sLPoE0(*=K=Au;SZ$QCvE849bFajnZeP`vOq+G;K3I=O6po1uYWf5_P%}2i4KBd{2d)`A@M4I5r*C2nvg5mFV%Oi3#Vi6d^yPu;x7$UG!*&;h`%v^DWHG)b)lQGgP(PH$Jls)omq(lJcM>A(cWe`~a(ybI2x|aHO%$DE9Z2(1$Pz5zV+r!NR)7p&LR&A&kz>X46|rY}X|!1>fk<o;_t6%KqY#|IJHR$&ku@nF}0A{w8jz5d?3;jLI7*!Jr1NURfPYdAZXi$bo{=w)i$^dZS;8@|U4QUZp9RV@||M<E;kgJ(u{COxSu!&Fu&z>_4keq2;xsD>OJ!h{ruz{AxR+!i5nARb#&-UK44!J-UOM#5Hx`Wj&F4&xJ%$cCeP;#eCLN+46v1-hA50dwe)jLWLmEt7V$rJ%k*0MBY0M_3j{Wq-F_maYVi^)9L=c2kqit2Rp6@%tijAtO(M6W!R7~CJDAxB&T=jOxwLAYOaMXR-Msym$-nk0$eK7h2HmUP?!A@m!y=q)WBhPYnn~$5&+y};}x(Fvi8vWBXgPP%<OE$!)Bwy68aW2utsVC4KT~brDpBWx~odGU0V5=C`)${rk497<*Th#gNBXV*`O+xG0QfB4YLJhFScn+x<Z!{xNPr}R2nC9qAT1-+>mBy(_Ifv0Nv6tn_$_M?~x<=Q0O-Gb8T?u*_Wa{liVgv!rr_`lG!97eBHN%YQBikDYHb6N0X#&k(<LSazL0(JayfT3Vji|nhv^>ssjIdnhsg91Sqb%lzA(koDE#l3Q+frJ>OQKIb{D#$D*VSc14=eRhpvNFp=inES)MY5rw#yzq&cbh=!7)t&fM|7Kc_Jj19EzCtrdkGpiX?M-Zfg&<-v6cBx?Dj}u0xd)C<Ny;P7zp~TX}EA&@vGU2yo#9%^>Fs{?fz2Kpi;t~+au}14de-Lzz%}7J4ye&A;V_^a9#UIRQ^YaOCmtDvkoKKLnDv<i|J<TG6$I*wcvtE1F5H$+*J0_9xH0p0!`ACct?*&5ba92SNSLL1z8b*n$rH0z#YqM0BT9TMv>!q|x!7@ik-C^YnH*6bsFaYWLwa111dJdyo{iU=$%Lwl6W*R96(MK0N?=3)vqJtj@0fCo2E@7Kkl{u7oR*VGgUFa~3v;H5;_Z0@=ZGbU>dX>~_^RJhVTp5E?z-zx!nmfi?Fv8j&fQjh_3R^TskJV$qn}}h=b_Z-$TR*I)#VE*-f_-hsNi;O27h^2k4pPhikk;?%ObYPXb8Q6$%c9TV=Fe?=fYKai1)M4cz|_b<8|1%IGauVP1Sbp371za?lyKb1a82|lxL4@9Pnr=_U=|WzIhh)YHHjH_`ADRvcy7iu*FsDLOT+Y?Kw)PsRBjIU0ARv1EwRK?D>}kYS~(%>n~J_0gQcdIGB(>G#@%ehId0-lx(J-|vEwY<HiOO%c1y?%S!8S5|8*nCVC0&r!O4^u(ZmcMB8{W7ptj0`TK&)Wq9pcAcAPSok<Z0mXFf2i(DGmqwas!=iMqs)(%yQ8Jy^G8(~~!!Uc?=tDxPkPY8vH<^2iX&3_+UhS~UsXbN#Q?Lq|H=l^{$W(Q6rM#TN-9Q?&*g`4vL{hING@MOznCel_S7bCOW-8@+Z+ouDw>ic1+3pK#o!>VlcCh?8>abVP&L%P*%Y(<5QOS6z_kYsB{D=ExF)PB4dDW7S0Zf^x!PE6SaY*6|hlQ(~=HMoe{OE@^)eJ|PxzP{tAx3a4)XIv|HSCM8+xq=I1-)tF5j=ip0E--(l34S9*<!lwS=Jm3|WS+Ew7{$$|F1U;ViW!Z*fwt%^{mi}W%#!qmJ#ow<S>!qfB+G|c2zMjMBl@`l05?r$@3Q?+<XiNb_-$L^Is%ASeL6t+d(LhK6kn!V|t{sP(yg#Sa5i*6{6x=s5$Wgat2e2r79tJ$-I_eFDFuvaL#L()HIIVI2r^CS_GEP}7MS(DDkN>LM26EACD+B`bXXM56MrempINMfg){PzanlR-tm#zZXkV_?rS%_pQ$be=gox+>c^7_OXv6R7j`Ct!$+Ft3zDjmY8*^Y>_5He*`R6jnutxcP$9R$2!`Aea)LbTq>yHF#5gPLO^A<goBWa|&~a?>vqW&JRWjfA?S$#&vuglYO3B8CoLof|?wt7A$V;N+vTm{l-sGTRvs+Z^$WF8Z@Mte&>s!je~S#zD)SCtD+cJdjQmiW=LTnrepJn-?($+RGC`%IwQ#MFB!RznQ45Y)_f>1x2Pj*NiO#Q^x!=FZfx$jidYg*yF&m8*w{vk8p?`i}%ka`Jn|9%;a05P(}<rAGh%{P`~<uuG*?{p}-KQ^n)S3ZyVvvpQzi&m452dZKRDs=JHPFRksaiPSY%BNP`>fqf+8nvH36>srn|F>@<d=KOFL?VKSup7}-G3yh<C+o2vX&Ee+YLQiT{Qm{b0eRYNaY#cAI%tfa3z8ac(2H%#yi72+`9dbr%ax;;QXi+bpYXFv{eFL{&+eRHKZBE@5yI_Q9dCbyVz&kUCDb7{yu%(2CS{U?r{;V#aNpc1j<FG9SOggJRT*P7eKUcWd&q0S@)4Z^g=dsmFe?kkB?{=bpfk^S_lE?XS8i|Cpum%(>00s|P#v<Ri+GjGiKQpShPmNGtlo*rdXyRgVJPQ5J0iHfRc*EzP{iSkBLqXGa@t9^~T;k|ObVM5y=#9?PQDq$=9`GVq`o(jYz<vwt71<?@^SXz6uG`!kQIVjauec3(lNG8Z>c(hPk&7?gb0o`hI;gvks4DO~`3P_Oo(3)7Or0IrhDV8fStZi`m!p4J}JN@OBML)H2r0P>U-0VlaosqD!{7wRN<LNi2OKLplo{a~lS`1vH0KpxI-Ol$5*4fKvqtA0(a2xuto=3-F<A%SZn+gfnLoA=gyA9rd{V4-Cj|9B}INXOV4C#P2Ui`s^l}yREWt>&1o{*!>lahR7saU`Bsy1cJ9!&$Bin@0xrT1wrljXA7LjD6w6Orl{A4s5lGZoy_O&*=c<p6HxW4wMUQa~67ptCBM$yOid=|>k7hmxf?aZV6ug^*gGWoYlAV4k#ZI{uuM!Y6MZK2Llmj9qd%N6pLjGX%a%Lk<_}W@S6GZ_-ykBh%OdBRc2b`buX)y4xksgfhQeN>6a22Ou85;yv(L4Og@*{|tHOfTB`x5TFPCy-*JXrt8FTf$e*$q!h8lxp3Uo!M>n}(@2{vM@0a$u1SC|Q#-22wH+(>ckZV3h3J1F^Wo)^mtOv01vmmXXkLd8-(xkeU2n?yEIyw&gUJWze;?LkZ?zId>mSVKv=k_7g<jTeyMT1Z=`e9TX7^;gF1<Fx9ERWDkCormA+L)VFyxeSm5771KpE~*`E)a;f8b#Z4G088=h{5&4cf5_gUrDAMwQuQ#}&(rY`nNzEWvMUm#=w)93#n5P#~KBy<<o@)$3#F$NNBJ9}48FOr%=#Pd=$sV28rPCtg-_z{lce5EYesib?X-({72)fkRi#u}I|LdA4CgjdO%05Fz{!qp=M4i)duQyV5Qdn-MFWl{8u0Z*J*VZQk8$J<L0J53IvN>j9Z~u^$I<)Q$!;KS63dDk=Pgn>oP>lHXN?73_d(0d6G;loBOhwoE?&qomLJ_|i=fD(UrD6FJ)aG9lXxbNVfV<EYZoj7e4j@n;hkYd&nt#S7{O%8Txdpr6^new!xc?+FBPn7UpWW~h`A*)k?0PBtno8#z2DSr78ahXcdK6$XEmutpTSwvFDj9BUy{HK~Bv<CzwvO6ot~;`7aIu-khQF`>V>VKW$;jN9JKJ6Nc&G1TpcX+7VIm5l|#Q?2m^H3RM{sU`GEvN(exBpNF`#dC43v<ry`Y5fM4(0+`)DzG=`KrQVr+}R>EAJ<xhPf-^01Q$qqjFKP2#?q!9R2J~eS5&)Q-_6Cft<zdc;PQk|pO`{gtXaNuJ9in^O&dd|tJ#8GJBnJu0<4t6Kvc-bYjEYJtlSVRVgd0*dbZWJvuC;;jLVMCG@(|=?6{^Yy?EKqMIw)nI`Dh?VQbs;_=Hs}UMXgom5(5M>EbB(j4SZc7|Sc}ASTdNiI5(6iFxV~)AGq}%^EB&(`HoJp*dn@L@9ss@GuN+m6gg!oY)5y``i{BH9L=?hq&$Zxk`EwEB!1hzh&kKM)BO8+e^u1$><XiQ~G|UKL4yNy{>V#ww3=2lKl((6?=zNh4e|c?%xweKd+_%;)O1CmPQ<mcW*M=xM#gSD~CW>UREiJ`yB2KOM?fJ2h&5+55QaqTAxk<4C{j>oX%gQ*@7a(d1Rrp;~6%9HlvoD*@~f8=h4^@K~=(KNXeuTUBqHvw{@&qL)6iR^&@k!2DT4JQGy1Y8rii~6#?P`5-0hb0UQXJ`!?iZY99*n_E(-Aj;2ERe*NTzsyS~}ZK%AIMWR76h|1#tchpH`$$En|$hlHL%9%S#?G%9FTluIQ({3Q57(?b>u*&LCu!4Il5~i`@u}q?UI<>mXhc+BTNcaSyRpv~L05$oX1_~2tSa4h-%LwzO3gwgKo|5EO-O};8-Ht>YHlW-d;5<;8ur*2dlEE@@Vn0&ASI>$R1oZcil%yxcFjG3(;Csh8TaBxP&tVyHw=FbM+H*2aRuuLIcRNTL1V|1bBBAX^2cIZ1?3bdgtr!aso{9yp?p;2z<lkq}fC53|3^MFICc{lr((Gmic`Z|SaqVclA0}r|fIK(#<Zu_uoJ2vHJ@zU?82#C}V^7!>S1<Fe63&msw+FE$%i4hB8}YsA1^R&%3l>WkpyA2~Sw(FG!i2+PxSXE^3je8g)^}XzLC#M2zG|fd&&GmPD^r%zFkrGgdM7{rJVjA-%r*sjfdMGh0rg0)Eq$DZA3w_t^%@7hS%prJdocr)Vyv4r@X=zJ;2WCFEj33Yl`%($MAJhRM{`v`k1HQEAKn;<;16(Z0!+~BS{5Pg^aDUo0aW1uTIOseIWUPRIglg_3=9mwfV>yBSzW`&@WCF`-hK8)7u6TdX|aE>)>;F=0LjeE%#{6?NJ4h-pc@SGQaMWkM*?619gzYqH78UGL57cKf#<UOczsKwjB<Tm+GV@Z=9biXHAcs8*Alb3g%F8(8_$yFz=3siFgGDV!02N@N5?Y(0zt&}a_z)zS62{e!G+N~I+nS7P4teXnv94hKB~bk47~C}3btuA(ptsYhS$8|-J-?(8daEdZK+xuYvYg!m8ytlvLTzVCu7%E3e~O4Q>W@tc`%D8(Renic%elFR@Z3AMJ7>ov90k#(e}>tGpB(<YCsJUR0;}+DK!{su+v}`5(5JRLmxs<F*v!p%C}RQ^w+90QF${S8vmn!fMv)AFj#mV3JV}E6o3U0FgWlbl2V2Q2WD+Tn2c&ehYcT*UNeoJ#O33f3;bZo3-f@PHO}%tbu1Q~$ay#^qdAYr@<<jUjgzs^$)M0?!UN*skuW@u1`P!~5!l5?h9v?PSU`MyNF5o-%N!;|VDKn_0RrZ$R32o|PzNx8TrLTFpTqzJ3v;wAFrk6*d}KTvI9OWBjhM~CyOr;Bh?oZt8jnT?#O8&lUIUK^G%^-H9aM^38hmhG@1ZaHX}hbRUj8E9LUmvEd@FJJ`scYLu65Xdy}0y`Pt$MLf3>bTA8z`y`%1-3yi|AZrOo(v_?_+x^Ksep)-M0W{(SC?Yu7LrJ5`t8)v@!J_ODLV#9oKW&#P^9G1DEdKi&P;F`JvOJ$14EQrG6wL`TlU)xUU`5#JXR@h|T(`SH@VojG--dio(F9=am4;@ajs)?JJ1H&^m|u54fEiN1TO-~X(R*~u8rS#pxR>l)9~Ud&X!*wOLWa>?&mhxKK+peI-5-I3$!?`4d4$h@QYcqm=%ZukKPl9FCfj*XnyeIZI`=Xb8@gmketO4Jwm7PIjzuRA>px4iLIuUSB?u$w|1QKHw2_*~OFem~9X#dr{oCDYyx=(v;u%wl9ttOGQdYanLq7%xUwczIdKws)#+DdnneBC;pX#<9;|XE-(`bRG*9mLVyX$t2-j(wp#j!L`Y$lx@G2-Dav*_Lyqfx8qi_n-d{QgnFIof<x`%V)4PvA$54z-Q|6-UllMEP|I%fv*S%F6O^p$B+pYs1Be3+oI|9gcX^JO^P2q>VxvJmy8~dOIkbe=&izKxS53w7jD{PU3!PZ!BrZkcue|ko>X0N-2{yNsNGCcuUOr5=)Hu>7!NJ<2mBK?Uw#&+Suq$41lDTYjs!KXXeYsV{Q?2FQ@4HG>e0$vc*OW*PBU%!cAO{DkrQ_hxr@Y0Xq+Vj{`o^}k(g#cLKK`dqJDc^%nI?VZ=fqlh6dDXJY!>U|@t*g#I;QFqzf6RV%{iFGXgH4rj#k}G<7eXg{%gIXFSKvUX;EVG<zX*R4TzbQ7ymID5UUUu)p0kE2R06tj)z@<Bn-3QGx2<U;9Xwl5gD;AN<9Dp#A9JWk!<5}C@#*~*l3=OiHQrmc<gdf04sbz6cLxFQ}-<0O9aS*NT?bIfxB}e7FY|i6N{G?8D<gRr@NSa+s}gr5CfA?Nx3eM*$hjLKW=c1<{QL|w#Xi!bh~?&j(LjI2ItHp>>^H+5qU77gvHilxQ}H(+*#mVSO8GKv*39sEP07D`$DQ-;pN?nJ*r3~3a!YYZ;B&yf6?NsB!!Wo#;BovUXVggQOfQwuvncFOW|SR1O%e}+n=8lxunNv0;S&{1#*e)LR0f^aut(j({^E4-Kx@a=HlQ6PFO0dJye;9XsfoXmm<S6AtZr_Pl<$o66vwa%*KxY_^TUL(#^M2A=s9hj+jc-SJ$Uy8;qvmQh9&TO3&n*a584#&+Us$jdoELqg;&=rKm*1)54NrG^L0#$zYR_NJ8a{Q>Y1o5(AP~$@(ym3MGV;g!WafqF%!Qq}+uP6OD%QojS=jgTd0aVwI5O0a|T_SR;SQPMoq(PWYjXBv3?I%>MY5Z%Hrcql6?(ftaC}q*i)W_FbcYZwQJw(p5T|O-2*3U%Bj<-g*sh+9ztp_qVQ^YijgeY%*B;+{tJBa~#uM8M)Up%wkJ#&-qWqSBUKDnh&<&Pg#1OeAKBS^3cJekrHhkee|A7Pgp2^IcFrLK6GDK`P;h}QJsOrK}CfUK~mA6A_7FAK!^YV0wsc^LIMN`3<_W%k)Q$rAP|T$p@M+~0yMyb2a$t_3I-7jhyWSDK?MY=m;gawLWKkf5CRg2K>-jBphzm9i3FQ~0tXQeAUt>w5g>sypr{8DNB|KKq#^<Yf>0#ruhMSi-|on)W>HgBsFc}QoUHh5mn+=*ocoN%o!e!*p7X8iHmgKh%&FJWy9OP|HuBR!A9QE+-CE*xx2M0x+<fRKh#Y*+k=Qh8?+)A3PMoD$XPwd!Gw)BLjcX48(xvKq=rtR*91m@y8~aP%MZHLq^h}v<u5nc60b76bJdV|nTO0E>X^$%()ol;cA}ZCS$4L=q0i19sJXp*_f`dO0NJzRWcXNV5FI@fTx~}{dx0{8MG0`1s<yPwK`sj;^JDGD}_L6ZiG19Z}B}cqk%@)%p-?z79D<017H6D?6RIOviSN)3ldK`Aocq*GCVrR|TXa7Zri5D`bokTxTigH|rc6Cp`SA<!?Y*de`UbitdQ}>lsl_ol4+1N>@E+)iNH=JLmX?w28F&NYELA~AQZ3$O44BdLyxzf8{>!b~)k1shGy~pO>I&5^<=4RE({WYbwItO#xr_P<ac0oGn?Q~to(?Zr=-gb{7op8T~pGMki{l)!0T+@vHJlkk&?B$X3ySa9R;~EtalSV3Nt3#~dXPRywp9nso_fwd6C-H`Us2sBj#(J%}tf#%WyV|J@Vps@^`FjM3&u^VIHDpd*x~T4x15+*baPXyVU#bhuDY~OBs0+v}Xzp>G1{zp!{p#ydFE^B~w-Y^HUVBpOsoun6c`z6c7?IVpRE~uL^Xn#1A}zaX_R#j&d0Fl_6N7zSH}fo$`ekaCh2?t}$<^19Szr<20CE820Ym};6v#wEgf;JTp?Ve{B1uhO@qIWdqGIJVp`>61ld%tT(-|RDeSqQ>S4whPW8-*w5eo#AU#KLNDwVY>5F`QPKmZsTlgZ=(c{Cmn^Dyl@1VYM`3y>qUNGZ@XP>2|Epvb_$00aOK01yDN74Bv{J7GYSo7fdaF@v%NJNz&UxsXz{vu*U_a1|x~c$~vN{I7x(jd{h_&hdy?fryPg-l01A&li`HUYvsHlCqWjkyDy<ww^*Eg_|qTP>TfhZN8obJ34<Zp}g;Uh4&#qc}81i>BCD-3lx(o`kwF$3D-;`!>~s<7Zfo_Q?SFaFRN5L*HVj4E9RE|$K=(!rJAG%(C8|7xezpT>%Y}TSE>ds+?lOXNGf3qt*<^1g**{&vk}j<k;({`=nnk!DTW_#KQV*gawC_=AvUW?5lmw_TZo$hU{uARH6LL}qJV+5afpH8;7sVO0*&^JZ-^$1rN<>Fi6I(Uq4tO{kZAd#r<H3VBvO6zn15nb&lUd{yUnH}AK^&Die^=|-$;b>#X>}EKBJT0dlQ!(ySk6dJeUd<SH?MXP73|t-+ZWSXAObbitU~-)Qs_3(>juOC&#z1xHhMXa20#?osk-eZ>5uqCyG4u)2kY+swUZi-?BO*=U3jkjdlR+u8Kzkxx|O6vtgqJJX3<31e32M3TF*~*-(wokQIAc;ej)ti4IHwYyo((Hu{O%(L)FSL}!Qs_lHPxJ^`-Hi#e>0q(C-MY%tHpVy%4j%v4Y0%?`~Z=Ts*0XC;kr=C)s$DsFBcm!V4JZAM_BKCjzUA?WJk{eg03cwOKH(r*9bX(GF-M@ecb0hQ-f0$V-Gh2F@k=)=>D42JX?dzDniki+3-DoIR+o@Vf#y2rW@woK&3Xr;!)NRdxrqG-|*)OdiYb#5ssZ9_X^OY3BCg#njJ_XF|Ckznje0m$&;z^=r~3V@ka9tNl(r%jo)uwdA7FWwSJo5Guc;hvk;yrAj>j1dQFJzb&br^K~Xil(iQ;4nmu(nZbvT09o1_MW9D<d%`kxvBHZEW1TNj|jsEINismdPraQUeP;{cYI2)G4f-Qr6U=cqvB;eRpuDE5)XQ+azoj+iOzrBmoP%AhU1*#OZb0%4WEn04h{-Lw}5--K7fhr7Cy^_o}5ZEfG~m8+5bc|fHi^2m8jtVrfiZqQ3QY^N3_RNSMt)Yz2lQL_dgh(@`bK@M)<JD?t(AcSO=m}C6ZbY7<mznliREUG}2nwjf&+S;fJD#kJchS@D?iUvXJKt#C^oG?(@Fk+FD(>I|gL;97k;k#AFZ{Cup0KovCacAsDxO2cn^dal+!Lj}mgh+@GFZO&Wl)r1H^YeZYKvohu+BYquT%=gTKC2>eg2pOu{=p4p-j@d-HVrkU(lU{P{?vYqSiC2WI6;G={!4Vy#XdX@f(Yu~Y6P4j#3%EFTrnPpWe!VT1P9tL?2v9Wi_1<2)s?`CP*hZdf2RK*az(Z&WWE1IobsW<5Vex}cXh%tA{h(;R6*{dw^Z_uDlzP^9>YMjvo16bg#j+ba(;s*#;*lq4(WP!<hzJ8MY4Y9Y&&=^I{hFAHS6M$%DN&QPyN+hm`x%R+^O{r@B+~YmrAQ)0uBFSUKa7gacpIj(@^fbNVgu**hl?E9DdS$D__=Xp%EDiu}*xbeCq3Vl8Gru@0ZHbd}xc4vKF?>o?fS#y9F=Rn>x<mVYvm^SP*Md`4mc@&>Yv{9_rT@gDN85cMsFINua|s{>y+`rHJ5Q+tgz#ZFa)=l-N;T%rHFgbWcKA(O`ONn{B>bg$iS^D}{fXi%A+q^}^;O_IayW$qr<Ad60x%=>4<wwhydDd0sOQ#=na|`C8HD0X6$UlF@B*e+&a}b<80!E7FOy9YTl~`lQ@RuQ@;P91Zs$5vtzqL~CguBnAB^XPIgn344Hw^EmNpF`(xLoW0EiR=+m3gd*aoPxUv>ZOi3~jf+30uTGjJF<mFRV7F&f62S1?PU``5^u#jlaV>b0;-f3|`dg0Q^{{#{VsY368OquR~#+hc)!T`}Hdo1OK4#z=vR@WHDjOJT{cw`Xjjf_JV$+bu`mJ%(!ccTA$azc)BT&0b@=S1K53$)6EhtQL!fOqSj9WA0#fRHOOu&D#1xpO+;BuGD#C*(BWU8MVM*y@^dhh^yYKkw#qLog;cWD_@7vjB1g8b<qHe<?;V2qdN^z5mJHL*@b88y8JN2cLDlSTcWMh+5Q>`W|&r{TmU2tEHu^sfZNIQ%fis|2}Bb2zifv9KIVH;DR`3M_h7BW8b}V@w$8(mq%8cze;F5&!97KKjAcav=36wEc$y-7`0($@p(}u!VgoS}`G88?9=~bdB$Gk4dDr<4tzXt7&NJyuXCBF(_ynHJMJu*hw2`y`_>gUe(I>FO>o3?;0CYfr?8CG5+91E{91=%AJ4Q-pxnDoX&EAlRC++b0I-~|W$&#n2jE%{iOxby@jS3R%7e3@Apw8PQ&?-;uKB~N71^^{nv6&}=H&ubtg82m37K5hPL+Q<JaTTp#SAU2<iBFcCq0+Nl1O>4>G;cJ+DBJse(I~DDa3Aa;(_rjTqxF+ruQn|_+&mShjq@L>{F`G0;$#I;Vs}=FXk>YYIeCTEE_C3@#5CP*x@IPfesBhh{P)yJ&>ewA6WjTUuW~AB8dBhHlDqkok1~f!hWXj7==9%{9G?;$$(3!g;w-<EYHePtagQ#_e2sL!O#h=V--YxBJ6~uor8seHrbhYI^fKBr$x#uHT+FWYd{`J$#x4k>hi9wv@qA~JG9xW8xnz*Ekj#PtN(l`Q2N*DBD97w&1GFo6Y_DU=SWh0j#xjpLNYGH+$j;CTlgb&AO$mK{LY_cqeYZMeZ%`?nV<d+f5S4p!Rmb}QbX(fA$hM+pGeqQ+P@rv0jjh_8?Otv!?-6@^BIxni{~SL*B7Q$AhaA)%HU`5H1id%(XUDvaSF*KIDP*j+O%bIN)Y=O&z(r9J$st9vYSdX!h7U%({)7gIxx9I`iO9b-TRMOgL;LVrvO2-f8p1@IpPAm_AZd&W_a<$F=)*Rs3H}s|JoB$Q#q1K$FWEPchM?M)-2MeyNocDjm!{q?!+?Q=7XesZg)(njHC!OWWr<}qVH_Hwfd7pJaxHQ`3A<5Js*y+2-O~KL8`Lb7UW-CpI_AVbrgo&_3l#+U&L10(rZ0eoy}3Zbt|tt@$z)YhCb!XRBX<5(Ta7~J^BQ1viIJ?|u%fPxHK!hFk}#LJ!K*D66k>XgS1_DII)B$dM-5Y0_?>KVVqrYO&G6djyKd}|^N9n*0pBFd8U4eBDWeu|tnyLOeh87f_v`R9)GIigsdrgaqKTSn&2J_a4>)b1FdR8I)`2FSSzy?U!X<hepAHHgc$HA+D<G$l=QI?}vSihUab4uXF<dU;R*RF_PyLK!W+^U9_wQd5<E-ed2d(7NLMbZc0$gy9?s1m}t<UXR>}zp%xP}CEuUCD#hbt)RyNytIeNvIIDJ_YGa+(8gH0?Fv(Vxf#c}J$_xJ<w{Q}zyY_WBDS#^{~`U$Uso)DrKw8hs442k;pnUY<bGlWuy%BdG(Y3~rcD1uzVsSgBX%`i?=(s&7abG&fS?Opz2|`hAJTxrn5y?(FP<cnC;ia<s_f9~=Pit25vUrMQCX@|FbzG%8yiDnevoE<aC)(ZoU#Y5tl11>um(m_X9n>k>gplhAo9iCWa|E^FA9?p(1{20}V7E(fn3)nNfR67$S`B)EaF%DtbYxyS@m4UPq_AdD5s``4e`(~RPsL75bmnmQT^7lDFDm8Z>lB}nvjb^$>cdI4|SSrwuGMN8!&(rQh;i!B9e+of{6Ys12wC7`l{o!y$s{oULBN0y?kJJzE4I3XUpy^p=_?90amdLYFMh3c4H8@aardcHB^`f)&5A(4xv1ArU_WrSkCcrvw;{zQ@(vRdYIz4BhgVqu@SY~8}IO4yTMZ0*PSe36g>{!ju0FaCg%7%;HIcksGLI1ZB%&PoF3v>)#Z;s(as?<Cdw(bE#(NzfaVIpXN;>0y>roB`?<ruT3GMx0AKd_-yvqaQEM8b|FGCKRqq(nN~ZE{Cp>%r>9D3ZPHtvWwAdadkx+UzAfjr=RiVocA50EA7}E6}Vt_aUV7Oy(opnY1k}F+E%KgZ0Xl+<(WU#XY>6GgTpgX1;W&1*ArlejSbI%sebUl=dR^?g~WxC^sA_>BJM|<4O&LXkAYEGKfp8y#)HybCt5stuBWo4M}x9+@ZUF<pyQ^q1(Zvq{Qt`hkRvY%#i*||(1khGC9Ijc6%oF~WSZ3g4cYOI?XRZS@q1uQ9wjubk_Vi6Up6aNP!?|`Cxog{R8mauf$;pBOd>+EF9QrHizVxh#r)#nA9=tp1<_jhv<N6VguzGYe!r2z3A$Z_+?$q?l}mkZ^@OE&h)MYv5Xd6~SA)WH{Ae_(mQ|G*8?aslJ;VnTu+=^qvyqcblXwo3Yn=ql7)XFI3k1b**ITB+5Dz~HE9R)>p4UDmW9ti+Gq#dN?<ePRF+RLoCy<EfXkHSf358K1_%Zuqv-p6l2J$0>Qdw%ZnR}wC_5di%W!vkIQ_@irnDyB^@kF{AF0)CcBBj>#FIX<ZZU6s5_pEms2e_LRzw=)cCS^{}0sjqcTG0L$;8!-<cGO*H%GJ#l3{_+d2gtkTNqMV@kE_GV_ZGn;w#5l~OHZHq9wH~dt}En-fN8Tq@L~$+AK6&%IVYXupQwy&QOS6svukH%ox^xulIzTh2k5H3Jk|BQRn#XFqizQK7q`xcY%D_9+C6Bm=-LyP{+P2E12YQ!ArItq#xBkcOS}>?^N@iOnn|-YersCvh9x-$47`U2k-n4ZbY$IezwgXR%Hc}~HD!F|;GSLVrcOtd7<?t*OTE%@lJH6Qfm_&Hi^PwlXdD{&<D3Ni<iF84z=Jun5^=+1Lr+EG(80{YZRha}G1X@>-0M86At$(z!w4d%Y4}?c2-G&BVJ*yxW?TIv9hNo}7Gw44+%1DDfzpP-F(wN49D@hV7w6NPxN^lt{P%&6rbNEVrHq+%=3F~>!$@y~?3U08%!Uv!A@wEk@G8wIbRITSdX?=RgNupP#SEoWja942s9ha_;j1l;ojsT&p9h2u7_raKI%~6HMwmKDQf|I-n4+J7?|=hB)ydwgiaBedykSLzExw`-t17~J1g7>1CJ697Qv(Vi(8zbiZ0<ip2aa2A$?owA1!pr0M;^^qLuQtxh*9AvRdG71B)Rg<&p;QSJtTyqX#J8BK3ul0HaD|mz^vi)uyT<&VD%oOE+;ehM@VCO*EGDyPckXY2%C}G%qd3!R$OX57783LI4O8>LOeEkp<1IRZq2DSxi+*U{~ZN&ARSHcFYndXYUT#1ZMep%%+bGcz6<_<EJp3lSVnwKlM`DsBP2^h@H2R0={INa!c&0Nk$_N9G!FE(ak)H7n0SPmZrEr}X|z|_+VRbuKv-&QqX3fG`IdWjZ&WL=hvtnjhn4EFk_|NKmreH-N=7hHs_AiP=jhSs&~JG1{^Zlm+G9XU<E}ZENkQVBGu#SyH~g#n@zwp}Hj>NiTAjc&4pWSJlJkwxo;91V3BCZZA-Spx`JI6<+-Acy7mZ*UP;4VO4WPy7xVaseVY)>r&dp|d-3Z(DKHdwxvGM;#41`nSVPz7@G9eJI$p({T;;+3aCjOv0|EKPD=fv(A(<mgb;8<M65#QZ~*X#~D=TL!qDH42!zE>Y1GQ1$VLzEZc<2)Bl#wV@HlDI4KBVZ@DfG&N+8o=l9>^Y6Rd1-!;v!#CC3=@%i!~gOMo=nZd=d0pobrQw}<Kxr~H86XO>O{j5saY{W#fiTxAR5aFE|it1N_U8jbnzZc75C7%MDVfFxd2;=7md3H!y2Wuns0n(oRE28Tywe&GC0Uth!NJWi%}1UmXEu&h~Bjg<QA1Vn<7mf8@0#_UMinAXze4zDb)KV)*-;w3ltfT!#)vX)<Jf4$iIcC<O%$Qt~@aJNgbdc{arPxy1*&^d67UI<D4f{{H)DUH;9(IoA`6F6LqkAu6askfFO*oI<Gybn-&47#WUpg;@;8;ara*$H)U632Vrp0$+<lx4xi*aKu%Y^iDUpM1y^fy8xZiomM>9<@CcUO2W;tT8jz+dtng9<`-%1<xTneiw!;mF^1>wVScZInBoIxiFE*p8#37JK?s*}+%mn#Y%aW%e15*5z-Q8G}goDpW8tdy?{(K3-T6F?u8Q^10HHIQK>DZmBv3#3;dYb`de;rmIM{hlJ3lG8lEi21VAfva$G~{JD0qF5;!5QAbOWp|V(Nj_r3O$J%)gZYjZ9*iv^S5x*{BKC+rcv4J<!s1Vh%I>3llh<NAPLKrgzpjJd+ft~E>Ox@gFENn+rR@L516fl>p;y<=7g*-*i!^7ZLby?1EU8bY{zf4k&zGY4aWk!fpgM7zEHGk{Oz3ku<;=Kj`T&`<EX8RzL~O7`|1LOyoQ+dR)<207<399m?h(q&xQ!KU^0Tk6duqf2ZO>bZ72Zrc@ga+%q0D~V=lOl2Em32^-e7WuLVC+nQ|vx?eERFnasE>s73a@w-afTQde;z)r;m(p@zJWjWRL^S#!lNwvRgn==0!a`c_ql>?gVsR!T$PwSv5^wttiP-<Dqi%zAzhwFs)e(Rq`N-EI&)MQs!4?qU+jkI3Y^{x`{ELW4Mj4cm4YRrfJ_kjf8pnQq1?3TARC7)~5O2UT#2L3&c5Vwblj1cN*q;)i-mJC&0=g#buD$q#U$eGi}D!mU!1=BGjZM!e4=&~mWn;=WZ7+2FFLedA%FX;dCbCM069qhMX@wxosT0*B7G?dtNEG%zGy1jCx;1h1&Mnt*#HCm%0?$&K2^cw679<5%;*sUc5`u>n04V-3XVj8WrsEV^~&14frzv8$|I@tO1p^IJf88{=j#z}k~G!6wFr4PlNTp%HBskiaJvYV0I`*%EP5yy|DEsjv}qv6A}_sKtRI9NS7reCg`2VTvm&bB%O7x83x$!0-3{tw98I#XsK0@c0K;!Hv|nr+yEL*uxlBB1xz!*^Td|oQ8#XVeiAU*<yDsXj|PU);Bg&$bmvN8Y=q(m><!Az!hp{qngacT1%)AC{6!dxMs;x94B7qyQS{7CGkWWr;XL)Vt%5%=k(Ne0!Ap+TIR!TPV-0@C#|GqzMruCE7i$_gafQm^x66gD46#mf`$unMvTE|9s`?fEjoQ-3Nji;0_204RpsP0HWo8iD0Dx<mPASSWi&c50J{e~NPWRr^vx-6<sFR(!Bs=bFRqtao$g8=6zCYKeDIjH*n~jnrmD&+G%6>+3ldK~jaLDS>c*L3mk6`GbxJ1poSwsZ<==^ooFoeiN(mLyg7ZUZ;weU5$nS20ct*V6*)8<oP2_G6_(TGNH$A3|9`1=bDj?iKj<gEVSC{%?AH?km#1iU&!0B*aH%Wo=z>nxVDiAXz-i%LDq75iLwrjr{jqEK{eCa>JQ6RG#rbeVDRFvP8p^d7m&<I>;6tzx%sVcMjyPLp^2@q(tSm#FCQM?a499#97JC2$>ilmLu;rN+@D1)82(3Oa~qP3(x;T!K56s^fbAG%xu2(3j(mAQ5?h1nzA>!^6j(3(K^8k>yscm@%YRc}Pc&EhDw^5V+Js<}Dir!zvB9|P!)&9wgt>%uZH;bdjG8|jd(uYe%UTfx8A+O^7HCIoa<fI`y>sIn@RBytJ4u(HS9Abkucx*<(`NT29x5?--m$wKs*27Lem@DK1De*odcOIMrS`vHi$g2G&;vSco(0A+e$dNtkae9oIq^R&zW$_HqJpsEP#SvlN&sLstF+}sOI3tzz$($9Yd)4{3|M7x|P;1*&fczb;1N6~3}o`|_E`oIdtCFewb%;^9STj*CS3|c4ZM}bZVe2^GLtWCSUecS#D0@Zb_%F0pbZ+^n)DYtIfHTpmWG*N>LYoR;LhaHp7htCAI_cwr>UI^rSDi%!c_tqlJOR^IX7<A7)VuRCT21pjzD5{nkmW+)f<xLiDk4u*4_u9v(AHB`V8^?w%C=^aT98J~DV%k2m2H}VzBJN8Ol~0l8MS)#`^d_5qCXd>6%&<gD#}27hTNrE8FdZEOc{BoKih{z)<C(~E5g72tMe~H<tSymGq={|DhfP~%<udjEEBQ+^2$IJcO~Jf$+1G3H(z&o&`q{1DBvRS24p$ZyR-IcXs#*S<j1X7&ZUAn;eSry}nYBK>7a`4{x?a@+)Gw!I1POtdB%phZwim4!xmjSi^IX3MnaFt_1(!r_bBV%@m9kJxF#v6Y+Q%8$RORj4as7zqEGEg-qj7!&eA8(gKv%Gp$t>h3gtcyMr+=HH%jnKS^obQQ&Wth+9yta#U^i8#eiRJ+t`W`}UY8?6z=ekKs!3Ct#(3ec5m3@5po`X~=80ptV%ypyANyD_ZAPy+N-|!j_~;`#^AYQ;xYfQFA;5(@4Vjd9M2B6`!exXmRwYYUFd|m;iAdI27*!d%s&0tuC$)wA_YcMR!b>`VK-@oohm>e9<^Whf+}7IAL~XXJ3y4A;=YLM0ll=p!R54z{CotSQ8-IDGCD}EUYG+_Nrtx5}2ezDgox%112f#R62B<)cqJxmYnS%KYQD-lQbaRRf@<1vqqy80i4Hrj^qh330RZqKT1MiKh=w85Qgov=h;_^_lc`L5e%&5k!Q>Zp%(^Vrxqh5kHNhhV9R(t7(>5_MoB@Y0c^#%D&J#YBfVu+<WSE;KC+N_@#SrW;lXTf~@fPesMp!Y35U>Q=<k);4!2>1s<qplC?6Y<G;&J`epC(A>=&L88^ksP#92qarc`nAmD$IK;~X<)?;d{1zaSGc9c7<Dz%>T3TH3v*I|k68pg<l|BSidTDQ#4ewV4hJ&Uo$Pkmw%#A&wPib2VyfIJCEVf*i!d;CG-BxgTRv2I$vz1*d!#;wQ3<a4Zt#<HjvQDL>F+C7zLKPkaV*vj>)ix-C}dDRvhFR=FyO?&SikpRPk(BlEq(g#t(}pVjW|Xn!gZX^07`ub(H^m;Fv#GDN-zb}l;*{au*R_Dgi<MV8dF`)K)<SwLy16`$ifd;8CR<f-szCe;+97lHsq?IB_By0>{@ekC64T`yJTd~C`PrByzj>Jcp9tstqBhG!f-|njdtW^Dxd<XTl@Q;;ms^QQD$*Vo!|ih{VQPkD)&H}G^(9(65G@;r29qbkrpHM4ddI5dX+3za#bkEH*WO3P&dqb+a#SfLZ*|NE7S?_mkU=IRd_;ixvcU$f@gwSbyE2a?ffh&G^bRJIK0tQc)OctJ6T1zfdeBmaOeiBDuxVRf)WNKcPbSHuaCB}eAyU!=PhK84^9k>J{(RtO8L#^6Az<u!=I6>=ShJkawcZQy`nT$Lt=P`vyZD|?GVV3rXi7)1X)bxXoqw)k}3nU2Y|Hbr3WlwB+PfTSz3?iWS74mz(75jQ@K%s_0y>6Zk48;9$nQgmT9V1ql_-1#TxF~TffSkV=|N?i4oaWIw!w)NTaukZb*j4hl1U&B+m{A%IGatk3cR>aUFK@-ckyZVNM+XUuPnQoL;phoUZacAx+J}mk4P2&?mi-)-ky%BTD}GMOs~tQiui#(A)_S;n+_eJJV)3-VtR`JYhVVda7oejs-nuaK3RRCt^WvKnFf#m+|1M$X7EjDJbwECW1u7Leg{A3a9TW?g;MJF<trK9d0Fp<KX{pzX{na`-wcRvLu)a2*e1!!a}_eZ{*fU@t49AZoNK_u)qYk=?do7KLbffciW8LE=x2b(zfpwB$m9x$h<{9FMbV28b};X=Dt~E?V4RI@%<vFv`eIj`@<3W{iSKL>^=<gD-C1k$ci&Oz!h^O4BjUPPYHxRpKB9m<%6`HvZCDXc};>EpfYhZY=P{pQVmBMh*woBO?aHAetk@A0~$zM2|S)(n7k$%<v&(`%!kcSG7EWLE+V@~2i{tvUO<MZf9}>K&Ec9#1}sS>#GNd1fwtXn)mX_Sn2%tH%u{<onw(xT4s@>H)Q8B+Tm7@p4zpD!SgC%w*;@UjV4kKqH1it*JQh_SzI9@KV9}mo(ox1#Dm*_wsvFj;#dVs7?d8SB&oE_vuXhZl947(JG?Y=?@%Vz{-#2g~U_XDe$iR{ZfE4~zP)ju25)?7JzS2`RZjRIQ<`OLzV>Gt=&a%BA2xH1h`junUU`A*n_8R%m@`U@ER70qNC>DFCiEMUoPYB{!*Sxhv*%QZl>jaC1O?-7{9gB~WnM$>`c!$ok8{=B3NP&D__^N~5mj@P20&mXu1BaMp<z&7xVQ~zkjLkzFq+<|w=QU5_^pvnI5n*6$RYoXRsrN^Yg;pe4HlmIlqwy(7k1NALm=|`Slu%!VQHPhzK`OKZf}G2!iV{-h3%C$;TIv=*?kAw`4dyV-)tk0dsHfCv>iCdRrQLUHhkpDgkw~R^xr^=J)+u!pZ3X4U7^DyZiMC@6Q^hS(dFW_A82Z?-4*TYL$o`Y$neGP9W2Kfw-okorVwg4_!`3N*Y~PU7szGOQdtRYzoKcax+ILnt+7z`N?ho+gMLXYi)Mb5GK;9ft;3?v+>oNfd>3<V2^2B<Qx45-t8ZljVmH_Js4eYS9kJ?Fj9bE0p$r~%m+%9g|o)?1cexfj`Mu@5&&UiI^ng&{zwv>_bO^n8sPJvKf4kkDcs`VtK;V^WB^+A%rLC~@2#8)JmQd=`YHtS#^zUJ3TH;N|%)AA(8Beh)yu!OjJGM!^~_x(U>s8T*fL737{hE9eChfBR(+_N|zM_k8pko11a1}0*<M}YC(%2DwkJViJi@Ud^2^FtH@a7(@bnwSFG*ejpEiGixS$~hF+>5mMt7)UajfzPA4@QCgSKF;44&RqM7N4aG+G&<_u2-mrksv0c{J?PA9A|kvh;!<~@eX`Q!4Ks$mbvUgr^;f#!=*@c+y_&q%i!&))efZ>BpW&O91Ytb}>C#k=&fmi+ROY0{+YB`TT!pBLa%itC>#xm1m{6|+rgyJ@LFd>E*1(St;hLF8uwi3g-oL9X0tBWv!qDT$&HeOH{pbb<m#s-$*F1SBcz^SKvk!}P1$or#+V0P5of&Ipu(Y>v%=0?gN|<Ja;>TFW_%I7AU8Y<=vaV2?x@Gxk7c^N{dv<0V8OZR7^UHVP5=%dpU*iZ4B#}v-pzd|cuVbsh5AYfrNxFwBKTbotf989ws83UE>$F=Awu~+fUBjR>v!!nnvWYplN4(H}Fc04o{9kcV`M=UFCl=2(%+_ZCk4^_8;2Xd1iZIjEajnoGIoRFp{aA70npQk5LE^P?wh3+~Tgve|9vDh7qb#PGduvhi$BP`u*!S7GRYx8*tm&k(dLggWU*Ye)=mc&OLkjqYO;M<2y1A%;j`ZF-28KAK5P=G!k6rJRtid%O49gO|93YVt1fXu)0|)!;2cTym5U0;G?P|SfrbUlWBA#8m?355qNL-omX`6qzZL&<zZCgZIm4L}ss9tTinUOCv3sBRs!wZ)etN`C~H%y2#@kcJ}LBjyuHzY?CQ8c=u3{8uX59ytVGgLcBi-Rj9w9lbOk9HCg-DnJaYW8=kTq-<<<cJSJ5Z)cSfKV=>P?L*#?%7(wWL~nmfqg5N)R`muNe;l|+qf<joWvwB9wcb_%c9d^n9}uZ?icuZt%eXIPTCmDq(2~GKDPr4VtK46ZKGRRg{C*9pED&3Ue1`$sqF3P9|R8r`KealPsyujZ7K&%9A9IUZs##&h|h-)fCh@fK%99XK0Y1qvYSWv_%`?{Z1{dVtv}m3C}?-~u-p}y-RNH2F!CuL^nBqCPYa~v%Qj2RAGy`RlI%jZ2u0vAE)#QT`jkqM4Qp$)uhnR^`x3N<W?Q4;RXV|_j|b<CPQw!|!x||^qGZzYNsYkP&;b-nCIyI+bmx`HL#REi6oOP<#WAKY&7|G*G_<B>0-{B&3BI&SBS%ftVBK3KZt38k{34tf!8#HVq(;1=&`df&da)u^nRtwkP@Zb-AZ(qrIkcaYmbxo8qI|oeX4TaFh{e$DJpoO={SL4NWj-ef@Wg&nOc+*7+d(5`k{E?6rP4IrZlHw%${)21{JXyqVxxe|WV|lyjcotOsN=t-w7htno`oLl>IDDIms<dJSX%)JVeg?NWcGA!umg+w5Uv4Sk6IV?DM%a3yA5wN<(n2#)xMlDar&-VTua$&CAXiZqRLp_nU*mofskhhS6V;15rZa+guRd`m=+KqCLge6nADO5+G~kh|1{*&RE%$ZT8+RYk0hV}Y^N06)9X_B920)N(Ud`n1lZ!dGvy5{5PMNEOxu>%ji*Csq~=~)V_Xu`uK%|EW-i)-VMx=E-w5WV&224r1S{4}qn(>{Z!%1{EK3^_m8|U=u94iK!rcu2^DYKaA8P>635y?2Z7!BL_2coMe@vwg#ph!ADa4#E{8zYJL>XXi4+`|7V-Tc@F)2ODj&mc*yYpZ^?bzWOwsm&+(e+$|P8{9*39ocS+Qt_u78Xo55sHBFRh)P%8og|}x(>}tv$^(^1{2i$6M>(p1ZajSF?eU!N3!_MAY}nHNM(HOhU8D%4K5W_dL+jg*&C$s|46n0*D$19M9daB)C@Lh3nB&t^F~l;s9prg<aVJ$wo?P4L~>1F>jreIVgLh{0hc!PB)ITs!&EQ_EE=AfMw(1f*ixr7ihPWK&-f&Z4Et@VTqFl~=eyPdMSHIZI+;ysEMH`XU;HM!;(a>h^tQqmSDwFS*F|Ia;LajhLfCAV$THfaM#lUHKGPNamSeyt*#o!8l#FQ6cLt)v!=*uwP_Y33$CnGa7|=Sw51;=_BsbRkLJ10-2MRgKP^Es2d-&S<xkA)yeorAvQ_-z&OcIpb-u*$_sLvqf^fVeNm#zNDk+ElcxX-42xTB)Y7kF9U<u^7bqf*DF$5cZ(BM*UqWVqn4!=QaM=yTiOJ3ciJZkiohw#e~KbmTc1e|S<fi|9e_<4afiqJY)QNGYuthB{|X$UV(*O31ckgJ76ZSXV|-WeY$$y;R<WMW3s*RlD5M@CF39o|F`2?7zMA*1upbmqVXhqsK7+j7Io@B+sET1waKRPNfKzRfh+-_UU)3I2Mzne=S$2^mD?TAN;YbDkp%PO#0j73kqL5poL=<+Jy;QZ}QabghDhw-j0Te@{REsw}P6BKqi-*nT;rQ2@S<BXEv9TBebl{k${R2yvQ|FQHvupC?M9hJN7V;T~S!?zKD;SRGw!(SfDJVJqko0$pm4b<3J$dzjMF50)(bWI*I(dh2q}JSDA)>R;)o5c`DEtI*@CWPI{ugfOG>CqIifpQm<6Fg8qj#Y}HK*sEewX8r^hpF;H=A9bz}(>U(?PeA=a~XGGX&)f{Mwwdf_+5BeMIKtf^+))9EEJkmzYKMvMbT%R;o{*68Ljz^oC58p6Uy`=n1_^Map<@k=lSF$)??;K*W`H7XFH{wTn_>ck&Sa({O^zHr>9%KSbK`z(ToM9qT1k@uP6QXRbkJF0_>ac90wxCAte5;7>I%7or3;fm1*7PK8Gv|q*DJ=}~ZnHrAe8v%y?7t(bN7S<CV}^))@<lhYKwl_`SATuZ+VUlr^cYU>)?y2hUgDgU?K2MvBZ*o?#y=?Si{_jmZdFqhJF@soib^16<fx!=#c|=+9uJr?77F=T_zlaZ<_OZ1^b*Bi)<Gd5a-~e_=9Ir`<sF7qIjfU><7^W5GI)x#g#HIA;@VmIyBN?aFfEWn)iaIIATl)edV|L*6Rd1hkR_y20`ZR@hYclGreHsOGia_J%egDpY60DM4FfYr(-TROA()0i4YgI>wp;^II93Qcj3Y}pBPdOr&g4OzCA^H3JMLjti4uB5zfQK5xhqRhTKdN<i&5y#V?BerWg44ztOsovB<zxrRZb8Lpz;K8+5U7y0ricylfc6oqf0x>XErZ`Trq1;kT2k;VUFj9xa-Xq<=hbkbvMxlIzPBL@hFRN6lGq<(qKD7e7=Tl<wrQvLx@3%T%>_5pR85fX7ZE>ebQO)PmNLJ)MW1MR2a9G=3t$=L8)Nw>Vv<&(Mzfr*tqDxH@zHZ6?)+$Z`PdFtRb{t4b_MtmmRebnClk;Xp12*e2EC4kBUq?I3<*x$QY^z*%7sPUeiB<E7)%NsgxxtHFulVid5dC52BIa>jU$M)$QQ0A&e#+t#l#HV@dS0tqD;;##9n(nW=)B8p!E_kLK7&<dbte`KX~yZjG|i5fzRHm6ELlQM}Ibk3}uBZq$_79!853RK8NkC;<v}Q)a`B1S4V8?H<G!FhxXuf&WEXQm<(i|4XPb3eGXbjImn=V^<`wG4bp;+ht}A_q<HW-({HInB)iwhKRDS>xEU7BoPyt-;pyT@$!$X>b0A&cJ_K40Vq7GuFv;nHg9^SHFw8J?0}c}YXg5%W&@EHBbF5k$s|<rzRX@%fd^C5f`U#}*~QeJ-(t`M&4cw)f#${s<emgNi1f!jjyHfi1!;Hjr_Ie^w?*JGX;9;yD6N0*%x5n@3u~o7iB;eD$-@S_k!nqOSkC_qqbje@p^fuJvc-DOLMTu-JP{Af3!1|&th&-E((-NAIjoc~78UJXGcjDF+R$d<=i8r+rQ~%o%mC~VN;bABVPXQ%rWI)+oB(ex0f1Xua~D$ORGaJ<Ip^rfbo<|*KWT_;Bvas6%B49%!|t*Xrk;9z0FgA0j5bPhUFg?NQ8mL;SD2o{IX4qaI%(CIAvarM9ZYq?sz?T{+7XJ@m2~SSX<ASjQ%~&5X$09N%xX?evI1@Bg&W80yNoK#9PG;{9Z*6;F#v1D6@{KTD(8ApBi>|V{mvrGFTGeR^kj07IK;a~8X&ugLS1~j9`pvU&mb~GzQu-Nai!kUFhHp^T%kU6HZ)l!KVqsO2i;@lwEjK#0tG*u8O54w#Kii}66)7<&w#9>tOEvuo{20|IvafGsXrd}*f&aQ<A-brW6R6Gz|Zm0D5_%N8jx{$y|mk*mvGRRFxsEs-&|+|<RuY2sPg??I{5QD|7$t<<&Pqvm0j7j`9C8IBqqx3c~!k(KuH7QV5BvhBeMGF2jKVLCT=!jn-2t}RC6slReAw0T79VC@upyM{=-2RI4_-lM|<cX`=^H24qaoFZam&!IHOr2XPGb0Y_J8GQ}*iE?+#_)qyZDZcoU0QItw?A-#|(KPd8kcaB$Ae!UANZ$5-H1p@CjslTvwpXCS&73w5cEKjb2YbqEu4)Saf7m)(L6^&IrI{I1`A!xCZz+DtDzOu`XQVutMVG#nDT!N&>}K_UckOADA$c|#CTQ;QmfUC*7hrFdL5!%SP^2evQl6i0+A$pvYxru)eOz*oulB!Vn-fVCQ`sy6ENqqU)i#265bmwk?MMUP%rR%l46_@Cqbvs+|ybc8-Oc1({K71b(tOvMRkCmTM&T3qKYHxLNBWmm%)%d0k56ss(8z`&|eey{EHDj;R0G<I~mQe!klp;|T2`4dP>z0XZFU|vFYypYvD*)p*`=x@<YUOgl2;mGKj<~S&0vkR~r(Unb^!$hujkGcO{0`_|L>Fr<xsz(hk2X@WT4Y24Pl;k7`Lml|dz#<Wp`VYq~$DqU$G*O8j%KX#~8Z@)VAex@urAmm9yMEXM4M5D>Liy?msqiT9HRKeHznUchS4_U8*Xv|~XAXyt#~#s^z-rU|9wz$7*wq@9&5Z?>`lcMf%Xm+yRKCUN#xYJZ3D`>Z_)zDaykxcovH%<z4rTj5#q3(}!2ot<(x(u0Z&2k=BI{h@x#2!g^FLB#%ydAS)cqq1?*BEq$yhaxYkux#fwQ!l>UxY9GujD;bjvT^pK&B(>tu&eCl6^d(tdks<pqs!_KY7Y$1r3F{@ULP5GSYItLsumLA>t<G_l9nOYTu8;TnO>`a9{rxE`k3TM+kFK0x;aPzd~HM-XB`iWB-Me{Z1Cg8d2wr{^Jt8$+jLq>F{eGjAhVIkUh#wL%jY%CWhNyeAl4tk)vJY>k$siQx6wj$5O8WDF47yz|0UoYj3*c9U&CPKL@26Vt$b<11hhK=M5UM+C^Rt#TD5zBxi3B(emcT-D9Rg<ysN621x{2ZZ6|FU>&Z)lb>_`rgcRfEHCqy<sOZ$^>iFfxHAC@~*<$H><IINwtVI=0ZHl=zxLKa28mKh^tHSVj@JXLB|ZS8SJ4C9Rh`<aVC*Vhb!Rqr$HTldOcq+jGE&~u1^jERikB+O8oYX{#R;U6=Fufh8L7p5g7gYZ}NVNKT^>8A`yvz{wr&+0LTCecZI<??Z}LP*Z+%JoWkBPi+O)utBZD<!3BN!Tug}a>OMYcmYZ@mAc~O|5E_N4E-EVwg(sS+o$g<QOfO(b;A4-L=s%9w;`21l_@~YdZWEra*pkkA^&ltM8^X>s%$+s3`7QGH8V8O{5Od#XWC{Y#tTa~jbqS>xaE$CJ>H!RhdtV;yQX)yr+_wte386A_EYz~dnnn)6tKPHYhX#WFtR<JKALl#MmdkMkxoGb6Y~0qCUJJ;tBfhK4R+{9(f_>CQV-3s2yzmY@#vViliH_27KCPG7K~<Np)5;0Jhd!b^nCHcO9R&j(Yy01!&(rb^=MYM#$P4T{C2NB@#Uy1D0`v}jz`7BH{%$q}^}NoxY~JYJe=Qp+ptptlf=kdaCk3h>ru+Bx3#e!Zvta~{?F7R!1W3vbtdOzl<j=x2kep8sV{!!T8QTO^ubnI$$q#je+K9baMnjHBR#Pzi*r$h?L$4~IXJ2IA{IO7zfoVZ-b8s0SM~gMz0U3p17a-_eYKF-%DBFh5Wgbkbo-M!(9R;jrVeux=lm9~n0j!gd>DB646op%~XC(BJK(0pyV*wX4t^(wk1lqfuN;UvbL~Z>4x=SCz1#K;csKc^hY9Sv&ryIy%gAFz;?!f={7y0g;Qc4;5y=h5}1<n8e(0?caTm+&7Z3NGMpX2nFAfW7RhJ|2Czo`1Dv+aBR_SLnv2AMVoB%<mMCk^s?zFyy=R{p`{|E;(N2p>LMh2X+{{+2>^SNfQnX|rnPy0*j*rfv7l|J$!OW!$sYgirl9pSo>q*YYzvo@~>kvRj!hp{DaecAByLnA6nF&6F-u6E|`InoNoWThktNtE!_g{lB2ob?#47t9uQ?Uy<if*2Ee?vD0Su)KBU6Nv~BCzRu^K-!Wv}XB|U^{hZn%MY$_*NFGp^3ATg+q38E<Dx;v<Xumw5NGPwJZae>mi5rt|7dsOfo-qBcK3><Zt#0$xPUrbFVhGV|<*g7Fgvo>}71d<uoVxyo{oXN@i1a@ps|5SDvvZisKbO(Z<vJ&Ulch-TWP4w~xpYncc^V5I&{)u*u^<AC1qEm<sE8Qe4eYepw>AG?C$Fv)P4Ke4C@Dw&yfQpI;8c;pWx3bp%ChFVR(Yj-L*+sE6X*@y{;cfUwYRS9e+HR|SH<<%FO`;4<rb?p$wcB<zGn9S-mX4<eMsrJQ@s;QsL<ALaQCf{TOxugkzQ4%_WfqbZ*_e+_g&P$_bVb+rM>W@*4#<k?~la_|40on3<Cy#dWMJhedMaEZNA`sp<B0)-&<>S@Ie#@1Qbxf;YdIM1qgUxVFJMc6o<nA2Oy|C;DDq7heJZq7SY_M-3S~iZu6gdS2}?L5O7r7QeXr0rK{dG?qw9obIH8<-|IE!pYATgVBlNHKDYb!+f5v!-Rl%8ckb<b@F&g_M^Bk|YewqzRs7Cc1X_(ixl<SGuXNuue_7uK@R{;_uA1(%v->SaU<-7gIOwW_z29Sr!$ji0nk~`A@xEavn43uj9h`$sk|}+aLW?CcqF$8|rGG$W>p@W~&G<*fy9nAFw!@cAHFb@>44VUHW7X$(kTB&@zM;P)SC#Ys={sJ^<JZ{}$Jxp0^dYmWd(TN)Q-hGw6#Z?$0YQVrfxtq-RQPVSU+TP=1yet7m`Gi{ef{|DJ}6P<&n<)8<6Qh_dM>|P-<>&Y-pRsm$@=@3XxqjVzMO$F>YL)QjhCDAIztJKM!w(o^!~YL<53ghgg4R3I|e#PBr>9Styw~;RDM}2r6o<_XZQ>yF!kU21O=^Q*gioaeD76Q?t8=I^-p*5l;y{GAIq82rQvq$c2^ZbzxHh%QzxlR6tgHP<Y-prLRDl_y25aimvf3Ez7_?i<QLGzMP?Foi9${Npa@#=bMEQ4x@E|1c^A7Uafjvzx*}wLDU``S!&UnHVN|i+b3EUEO;#D-)@t)o3}KS;rfMH4TSs2T%Aklq8SND5@xEe%0<Pr$Vqb&#SbLOl*Pl41t&`J7zQ(%kxjX7X#5(=`pS%e>=-!;HfUCX<I{XXusA}BXdLObf^Mi2d^6r$}ua2uiIIOPEDg4&2t*&KlyN~}Bv%01?$L#r#EjI<O<eNF+rfwJvsgooi5ui)JN|lo*s(?j^mZ6P@g@BwyOI&5@$}VlS*)`US1>zqd$;L7vr3cw>{DTit8~U`hh=E0`gzM3Wu@Ta73bWr+4j;OEnj_tJkDEb{OMJWxFPXrGM^V-ZFN9_;w{6M-goXtSMLy4ypv#5#iFiO^LLyOkutCNL@ik2v&8mnjAhn4k3(3+v6D5f`kw^$Pm;zElEF*an0|CLC@jMr?wTq>jb&;D?NlVHNvLd4*M8u^+vn~)Qg7`cP6)Zd+G{Xq+BnmMO05wCT?gvW*fkLH}k&%(1mk3Z=SSW-AMF@}7fhhI@k&kF24UGpexka)|D_uA)66#VWqH6?;0|vW5K*ZEKA)pNm$V8^rCKOUC<MTwG2!uCANCfgKu`a&v?$$jF56_AVR1l^16cS@3UbNTWK!Q<1S9~MJf)a!c+ms1!%s^O$Fa^N|e>JjVgyHE}V%$uZOD0Fk6dx!?1$i1t8XLu+1jv~3$qR*Kc!()4j%e}ZN~|y#h_ZAn6_n~gDJ6)axjZ-+9wG}%1k%w6#G$Q%HbHVyp-bd+GCex^U@R^Y6Ym=<#0m@p!Ubwz;{XE~siCh|x~(s7+l71z+nY@GSNALX?8{Bz*G|(%ndMEewYM#)=<{da)EB~KXQ$5jJtkT1=6;=W^T)22HHK9s4$SYl-&$pw*;U-Wg-sK54)3kxFqu4kklnB2_b)ZGjoPex237e15oh<|v-Yjb>FU!gaYZhL+w)|tb(4Rk4oL5r8s=LmUvf*yS%aFwsi_1|<bS{(kWoT{jFF9hl1F*(yqgjiDMHtGAHw12mq=VvS?!j<iof>BKl^^EYx(1@P_IIHuY|I4{QNIzR_7B7Joil^HFMzR;_L3ie5s%6GSkU~9Yvut+ed<Qmu}>_=YC1#?phR(r&}Ww-)ub?H36Cc;ZNf98LFc=e(d_s+dlWU_dRuW+p62n*XgTn(>=hs|9|#-<?U{Dc31zGFL7rlOl#her2N2r9TDH|g{Z4`s)FBa01}bnMBoUQt-^yi7$(WfO-EaQ6Gxd)`n8#5po~V9iI6yvZXcRVVu#m|%+}vS;*a^JQ)lfT^Y-TM{<c+P$R0-?U-p<biUs+>CYriOcbg{S1j8c}aVzs=9lx%!TVGvWNpa}z+^rv6NwasrhRUiZtgQL*Afk8=Ho|G!PbTWX%~tyL*HqVXj2mz@S=dD>+sND72{r;z8ySn!i8vh#>y4}qMT(0hX(Ep5Oi&Y|2@1Njjr4DoM{)d)S5kkbT<X*9hSq%x_glNd@4XlBRc_T>ZR=cd7(hn7%t{(0K52Lo*d!I{Uc=TULD}c_`muc!bqhI};&ml%-F*RqTzzj>hx>FBHtXG{>FmJkp8adL>8;x@D|{<Cjuq5KbKl5JW-zyqMw1kZR@GzZl$*WNMRAF<KZWeDySL>k`0`b!NRyfsCm2Uf(~8V=WRe2~c7%bjMH9($=!#6rcvZpW=Xw)LTE87|ICn^};ElI8f0Hh2*!LWmE#w5X*m-z*8Papl!CZbB$^DM0%guzUD;-R&9K03neyVLHl~##vXSsbP4cxrW-p;`&b}&-1x)P}B+^NGZ!?rMcH_5vhL#NM0#LAX}K3A_?Xa3I*A6td6+eY<SbvYn-AvP&1vt_A(%G7s1`?kERaOK({wK8w}>u%3rUrGs(-I>2L=Nfx2foW|gTEGO723AOcq04u)U<kfg;fZko3MdIk9G-1I(*Y7t;8iw=>y-7Wb0_C#F9j3MzYCvx__V(Z?*@kI!@@#@Xb%lNQ3rNdNO2PWcHB*=c%?zo)*1Fw$F2RfZ~CYN<j}=J!N6RWZTHiMjWOir`ySJG*VvO3nAZd7LS<oJ6+ZV1`Crq8NB{(Oxu{oo{<h`(x9R$tS#vwNL0$YX-|_gHyE+hPOTT^F00lHu90w>s;Q%VTS9NgRa|gf2`}CK$L+7ndX_z$UW%?}JtwWLSd+%6MXRlQp`e{1tmEP{p3{udcODVyOd;WLlUza$y^Oq^J&E8luQ+w{c9<g$%2oV~D`4Lj%)(1w6$pL3ixSyaW%znA-4&9u;|6N}1Rrz|ed9!Bj54}Mb9FFXKc>$^9u(8Ou$VI|^2T?8(I%CV_IrS1DGdY$3Mc*FW4~EV`zb&j#93`@E%>1iMCNKMy+E0yHBcz+Pn`lG5WpUGPlx{ATxSP~XQ(cI&?slZjUM}h0|H9_RnOc|g4rJ~l@2S!>WM0rchnmT?=}Md&gqp7&SsreCzqp9D)!X!(rmJ>?1BBeZ{0t@Az~B5LIm3)H8P)tI(7{0yF7$+tS3~6&RY3hD)m$!?=rvWaDQw&-^=|U37B%Y9e}X=7keP9&wK;w0@Lp4Iy(-gQN0@D@Ord70QY=3*6DLuAx~_?WWFe%u2~Sj#UQ?0!MbYlL$L+q{z3y?cYs=cqL8iW0FFF8KycGWVo4oVx2H3D4g-S&ooc~QEtwBO*c+TOw_C9=;w99_YQCL`YV4(p8Cf*$CuRUyK&xP*tL8sch+AjB*AFs#$-a99MF5R)G7Rf+QP1}2v;f1KkisN^6-w*v&xo>Vg&XS1`?Q$@hw3^K;gNdFe5FkKa)-Jh&&i<Pz!>#<7?(XJC7Ynvc$eI|Da$=-}eu=_nmko{U$fA%@B4!0c1HwiO3`@p?L&kU>=j)9E8yuR0Lp#8Q|6uckhP5blw_Fu$Ckj&XXRG~E85#ZQHxLA~i72*-k#s5AmGGozdG59MoThB-u+OTu!l7?fF#=+(?K0D*Zi3(trG6+u<|2*nPx50;-yox;-oJiQVrB~Br3~HTBh@UFN-T?DXe3ocPB9cIi=Q5=!~-Q<LPDZ~vF>xfIXfQ)2FAifdm)^-ZO|4e`*wYuWO?%?{-jX0;!KzSWFaf*sZxj$q$DX5IHZb-3MjHGlflFdBI2s1tETtW<VUni>H~2Rq0eJWhzbkNO@(NW6f7H9@_W5)dn}63WK=z=k1%B8>8o#YG73da1{ootBHb=1dZzjx#MP~ol4nzv6twz1qLm$quRxay&yygOQ9oVQhk^<^{%Pjj5xA-{SxcA4SUux^oy!iA{6W%kydVY1;Ih(Vu1%pO5hDyD_G1N0h5aZZB0kS_HIf*L4}w^{z}2eWLD<=YniWKo(!0{c2gwVGNRE!9;z`gWMOYJ0#6r!k%n~)WMjR8433ZsD$p*#fEx}?@s}T#-G^%YP6($@K*rJmPv4AKLF8dT2k7bfUv<;*MNsti5%@;|L=BiZ1jYk))J%wPTW|5R1X?9`ha#2teGgRmDR<27Y;(~F>loX_%6-Gu85i2obCn7OCBO;B01QxNeWNtPw;@NCAo0T02j>NMlQMhnA5)~?=pt>~U$nel?-P1CS)jExnBD4}l!(!}2P!Beqlqo$}7$|xQ3W^q$29!x-X?!-D&F0z2T-}X891st9_Uz&j$HX=yBeJPtk+3`zo|4GOV3ytqrqozsB!35ySgG0LRlR=X<CJV2?ual;d%D0<dL1=Z32nR~=@}G>6<A&zs`;OFJ=Pqj9ZshiB9UpWW1P(v(OPTGBYTjJhDHV?(li8>LA^Mtty|HCMnZ6^bXl6q=Ca<>V3*6p=5egTXAp{xMG{jiE_0AhCL+Ncj)$Ux!|{-<TSF2eDN_kHRjv!gN0XLRSr9;%>L?QeJ<rpu9fOe4XAU}BU-sD$4^KYvi5gUJi@~9WNl#t^VS_s8bL;?@r9<OtRk4DcfU>Zlk%@uRmYG5N_C|*zfoY8NDyV_9@HjFs5HP~oYsdvE^iV{?1YFr%YY?&!iQyr3dH|~|rc5cDLWx{Wu>r-45moh~<=g2o!Cug7c}$}X9#4ltguF**#Rm_Evq4fgs+azwBFa>e7=CoJtwtTki6rJKK|)jkqOd_Ukrtu@PiADsN)@%&suMIp<KB29d}hQ>Ms%IzzzpKEcE62qF7hH<rxS4?#mPr<Xh2v5gF`hmG6EB002&#V03aA1FbZ-)s7%+KQ-&Iwx<jJ$94{PCMzJT<pP-qbX=xt}1dR;Hk&-qBtrlS`A}$q?6A>#TMl=$nVH!X%aHrGhBy%FZsO3a^QOb$*61B^-owc1#T9uTub`>WE84;%jUve)?pFS!g22a}r#Z19rW++l{Mn(otNbV#@)mEDTfmF)0G>?ktLB@ZmTnd6|z(64;hI)X>ND!MMC`ueXWRIF1dR&T+Mx2Nm7lg)yg+)sXhXyMEg@FM<Y-%iNc_5LqL181)B7#gG?KgsWSf)%9Gu^cyk3}4bqo5TrELMyfNI1a4l4UJRCjg9eq~zN7?gR$Zd=U=~GQwFJL=hS|I*B7@q1HuPGCag+nb0r|Yca;=S{Eu@O(w5P%?*+rs#3#rU@XMQ@PJ7R8WN8PW|Nzw<b&C)Ov!S&SXPxs5WUIaJno+2r_j4HC5;5(1ToXi^S}@*<R%}BA`c)C6j4Z8Q8}7RU?@eJK@jLz-LP~zudxXijVkjrPI{oWtuPTR8wj&NULcJIm&>JtgyB4yaXS_4DksL+>7+iElgh!QrjZ7T6*_N1BN#|4*whJH#2`RGd!^(8lL(sDo(UGAE-MLxF0LF~%g5;MjzJa#!$VpCzz`BL9xzx)C_W4jDH4o{Oc%g=7kzQD*;qCjxtbFGYu&s7vcjme)+tU@1OO-kvoHW091;%X;dnG0PxLtPKD6No6b#S=#6T?`R8bit8EO<kV1xh$AP@im0Ceoq+kC$edWtQWRt4urJ<oQzg*O~Be$wk~d?76D$L#BMIRoZcBNXB`_*rH{p_Ku!iJgG)UCDs8+G|Or+M>kAB*BCxtV8os`~!lRN8qKP#_l3i#G~;kdT}k0Y75dpjf)u-^N(=SR0>cfrNkQ%0)U(}5fWCY^v?&GK9GI~hzzm!ZK62$BGa94-00<lKzdMpRbhR-chh16RMf^*^i(PwCjSbu+^!;fItFez8k;TkmZ5WJ22=kRVobcpN|^i=8(n1Lqe-CFMMW?>>)ih@)kL@x!o>*QZbwlumG*Om+xPI4ddJh>B*{9Rf9dz@8Kwz!OA0<`_kCozQNt?!PXx|sy+&5NVyUJ{9W=w1>PuvMHNd}@EJx_N(n3Ze!znRYwzGJdS<XGoMg!%39S&{zyi<BEvL6)lj^W{5irM9kU1EXCUzN}KN(*u0JQWJcR?fSHntBD0G5e7pi6!!GXd3>nnKe0qBwNhW8otGn=ehY=hfVCj3)#X=VD11XJF>odqKRI?rRziSP}#|LC&2C)y9kmvmT;tc$UMC%3stleI|W2K9HN0HAA7wj?&X#>N(qal(*jbh?H0_QTNXUDzTP?0eKkBB$wtZ;K&q@O9F8;KAb9}&G6h1lo=JdnOJ$1|z-s}Yt(9JVo9W{9Nf&tG^}_Z@ka1tr2E}^5R5;8Hj-Qj6#9SAwm*?W;Fv<+CO}1?<9Yt|J2mxL&!%%xMXod$u_S8QGcw>Ibw<1?60jrM`Sfs=dmYTQ@LnO%2@Ubx!%nHYI2ZtiR2cEDw{T=ZE%`sRLEE<TcunY&~gH>&BPFqDCHN#2^#uBpZ;#)8rC`XUwx{zrX9N~uJFU@)2&sZMEq6csSEku-10a49O>T^YU3tLThF52uXQj!PuC<l`mE?(s$t^SX|Sycf-WWjz_GHJ^G0HVz+&AgUXC1$0GK0dRlydvs}F<46Xfs{1sCQiBLT7w@m{yXY~YDPvsfxV<b_sm4rrZLOYK(Gh*3hN0;C-8OrnX{Lt+K|0v`qZxRNW!HwG|8lWTh9D*1DP)mX&|<jR&ZqHtI|WA$aZBlRYEuQ_P8GGtt1d9HR$2Up4J+8HGEkOF{XD?X=|33NkzX*cT~o_CQZ>cQ~1?s-xpQtJOJ@6X}My<pwbMR+x+->pqmHJ&2>aT46O+n2o9>pj#Jbs+*ob`0;QNZl9VZK*mSLx9!q?gN|~gu4F$B@t@a%GvBYkaZ-~A9Yv4o+yVbq`=>3LwV<t1;?mpS_T&jAw%`6b>HmYs?(sF31*?lgvi*wBLdluJu3o19b9=U8=F`7@HJ!K*P1>YSql#+O<RQ*gN5uSS9hg1X81l16f>L(y32;sgIJRG`Cr-xIy$kbD+38Qp`r;iIP(hf4oM@Of0d-=A5Bmso~72x5BkV-pzKs(~t7v+op<e^4{<OA<bvtEJj!m7D&9_lOnA?$CqldtVp_WW`w`+<kfr%>+Y7b+yFv;@hC5<Pdo9Q8YUN0ah49eG6>ZI~0S14z=*xY_<^X8&8Jh50fOFk`KTU?lW(3Z%~78>)&X?i8B_x`M!ct2?3OScRW+B&`NKt49)@68XN3k>nTgpUm|A)VtxzL!?XH#@S_vqV+Tf<5c1YskS}~^!nl-9CD9F?eYZI%;?y*-mP3&)czzcn*~z}HFde8Y}-c(gQpgbsfxRGy!<SjexP7gnFm7$N_%-PQ9La!#O|zAGpSgg-YYxWFd2<!j=PiHKt`UaS9RG-O;6o(|DE%T6+o$lxCP&Cm1=U82!J|_r5+xt&%{%C1@AkZHO1OCTbM2A)(HmY@AP$fh9pu*JhYuFmQ*>apCaEqtBe;8bn}4Y<uSCUoq>!~O4;agVH9K8IR69s==Xf@&7@ex!5i0H_{hrz4ryH_+bFZoe`!bylkssOdrj*%fR{m2uaHrXD4q`ALmIr1iW%*vK`3p+sOtn$v<+=@;t|ZWXA~8mBrEq%o;J3o8g2aq#AmD;nQ&3fH*j|99+0*{Sz{$sVQ-P;#%|BUgYBagUkZm9<r_6)h_UvKib>X<BUb1F3h|PTJ88(`#^EiTB7gum06}66j<3VtYG)B5khA{-E_!A99R%h2kkJv5AIt*AOZ!s3W+4365S2mw82cpe8qJcRQ|yEG543Cc9#4jo+7J3qr!r_<WB~A9+!p1}tu~ifMFtR!ZqJHn`YR*KvD`>7*a~J(b-iCBBG7yl)WD0A0m~RMBTB4q>Q!#v2mhM*{2~!|aC@*t9;%)>y<A!SO(b+mN#T>hKoFfj`ULL2MaZt)F#;U{3Mx2CV$lf*VNmY-3e0#f3`7yjy42X-%m1ZEVg09ftycKOTDBIXC@n3AiUK2QOsco}V#A;m{@h&(9!$;$-%pa-oLpRe`V68wU^Iv>?SDL+@u84ZRzPa>uB?L$^EN8DskH_<1P~4ifz0L$i+ju#EQzaLY@(#|Zi!&ewD5lrmIgUj^Io<<ablZgmRMGtwe_T^$Me3>=F=|ZuU>(18%4$B@~O#eqP#XQ1xR7dWl(CKQcYYKIhB*dxWxQrjNewmUcTs<PQFv4vQn@p0j<4`@4sx!&NOUIioHQMtue}452{q#?nVp@wMN>?WvP<QbLup7-Pj)>{~z7HoM}QCy2qd{U2o@S^is09leHZXNcD{qEf>jHtEKtv4(6xJ7)fHcOX^i2=ng3ojQ&JDiOA}pjAS$LCNKBXoq1a;!G;}fSTy|u>|?!cl>hMA=qP+bIuGU2ZP{t7E-<OASm-cpwQuRQd>L5I#S#o)Ie(a+j~5=~?quBYuowib(CRvsu`5e{FR1V=#o@2U5(Vjbud|SXf5VQuG_cJi$%;$v1lr{vsi23QNcA$YzFzYEcFV6W-?JenqBZY^oM5yA!_qjT%iU2voGjl`_)~;e>v6PtSWI+KVDQY9r0&tw{1<yK%5Z}Lj}&fR_NwlJQYYclIo`y8R*S8a?qsNBE@31X5_{Q$6FA>VUN>GXv!!{#usvM@+xMoF`7LgV>A?z`XZD?}SJmli4f#20xf?SUG=F<}61Li0YdKG4>odc)9cw;xazxfq#P^t{PeIZWwUM!m_KKD32OXNNn|(muY%RO6qjl$phHd3ZpH<TYklFDHdeR<2D}OSEC!nD1EVsY&ifPpl`kIWB{FA@@1&stGo2fT2+fo6h1Mj-(WUv4VhFI1rNwi@>No$4;3KAb8khieC38liuFy5n%(s=h(#~%NU>}Gc_(4u-+-zyc6ZA1}thF|S)r)^ReGb}WDCnv5sp^129Mt|Y6Db5FCi1)6VKVe9;ldw2RC1KE=?1A6(KA_f9z}Z)>LkgDtX6xa25{{&VmXbdYyBshSu{Uwmsf`YiV{liN!D0&wnGn|84vVc*HEKs}RY;OYMEWZRp^q6JWMB#n6IP*xnAbzJtA#<tn%#)Sj-T|ZSw%azMP6TUz0H@M*^JKL`|v2J=803$I}V-I1z@iN`2w&j_*Nwu0znN3WD{o)Red+}=GKE6*L$8~jdm|H&iC>{6-e)0Xn;l3cW)~y_UkJxTs!DlvRbd{WlGGG4I{=*NJ<-FXm>+}u=p5$7ds=`VrK+s5e1UP&ThyGlSkz8tJ~PwI-c$e%$K;OtN7NJxkfshuyMO+`Y2nrJ6<-dyuUr$3|6`0BiS)v^3PF9W!fMY&}Bc2B?p6bw`f;5y$J53S@}GT+Xx2Ry+7KJz+?9F%laAc@-qbzPah798@lvUY`pe1rgF`qGc}of_++x*=KHr30n0&~rM-J)3J@rSf$w&r$eaPb!fE-!)p{0tQ2Z|~W^LW0G4A_}H3Ptz(#99VG}K}kMU_D{#`N%7!YO*yDF=%)kY*PTg>Z6AkG`SZws1w!hwHp9<8OeDP~eU3pa0V2fExX7OA^hd10IJbA?!t{PZS+wzM(|+Xu34Gp8^I6#oxuyeG8-WK`DOG7)e103fEl<guE#B${cl~Ni;h@`A^EEnTAQ_0bt~T1cVtLBS{#}B&c~LA(l9g6@9e(I|>f8MKa<8k}DD`bFsoJbbdk(qqPqDWAAD~QDk3*^#JGR_NxKe7;TE~-dcLN|Db&wS=~M(qC*h?Yf2pHoZhZg2*ez@OG~69iU}64uT*a+HUkw|9I&#uWeBGX<Od)Nnk3?5<OHP-_=02JV|aWSt}gms$T+e;Z<U8NR|-k5e=Qg-*Sjdx-?`~I+|tsDyrZs3Z81eyx;(8E%VBNFoJ2#(Ni^brBwb*~9x$z7BAURYkbbe8DakLz;8-bW`b{x+D?OmtssX%+wHi5iH;z?mHwzH60slY-!Um4;O!IC8)vUT*u5Bt2Rvf@N?J(_#xsH_jd&$s|WY}xXLa)Zr3dNy*<FN5D=={0%cUpiT+7!sDZ;<!!_n$){mQpwd{3NZDO^z&+_DEIJ^e6W`Ir<S&kf#W42I+B%&0V8As7BDhQiGyJ-H?>deE=nLC@$dHg>)iJD;6?{<-&Pir5a9rHpx9~&58Ym;$BMO^3&H;o*=Q}5$}qk=add)KrvAr{IST{zZ_Yw)>5H-=gk!$ybN$~=1RUB=9p0Gbu&bvZ=B%0zIK|<K@Hy_%jF|kn@cexA3oWKS#dVyK9${!fvMhe11g3BWG&%g&uNAK*p^D!V~C%)Cf(P{sb<}_+?Nqy`Rnw+Y$kweAdSP{?oX&6TM;(M+C8_Mf7*k5f}}$*{35Sp@h%&!wBv{?w!zf1w#^oSIuPm;--&SqBdR}jOYuWR)k<Rod(fSRU5Cx{OQU_L%jR#FU?VYnGg+4aB<$m)UBd2|siG+@Yyw(MZvrkyBJ$C793T=*Alp--6kSOuA>s@-CqN5gEEt%R7033`0NlUNh1X;Z1WrtN?MX<<Z&w+e@;eDFQgt4fpa%LM7qHz#NeE%iXOpQ}=$}mt)V;S)=@Tex*)Ekg(b?axVU=RA@;%c5FnR(vz*3rzKYhZ)Z~<CeXhJgnDL7Gz6XL~ZcuVoq=%soLd8QY5@4KF0a|T^zq034&c=}S3kZ(3l!o>D~?$3{VWjcb({6{ttEJ*EDWN|YgHMwt&K4;l$8ZEjxucgNyD$SO$Uo&cpX9a%Rcj54&*@ES72Sj5Hd?=Om>%9o|N7h91ihR;dNkmaQ5t@E|2$AIs|L9+2xi+arWiERC^^iU5hdrg9<hFzb<3Wfs0}$*oMLgeh=0iq>y6|8`Zq^!7SfyJmmsd##KB+-6I(WvN3F9*AL-`&-@Ya-dKkFk?YsbB$B&MgC^iX9@1oE5eS22_NIWRJ~dsS_10Mm-BlmSlzz-6qwHFYj{qcTLHnDT<~5MUabB*IrkdP;TP^4-ZJWU2sFO&LvU>}rFnNF;0zMN-zYu;v$ziWGtxnn4v2Kki(gI((1}5Vm)xK<xhoT?LMUHgc(u{W4_DS^UL`H)p$8B-usB+*oG*=){J_y|g5=Dz&7^!IFq&0ijJR{_}$k=CTR*<jupz1u|`g!7pS@+=xwikglZJS%paJrH#Ri)}vv<ohBLOei+?iN(5PR#<Fp-s%5f`Qaz|TRYR%EEl;Vo!~7>G7D2^!0IC<yb2|{Kg8|bVqv!fmEG(h1n_Qz!TRov`4YKQUZ0vb>;Jdr<J4NeuU*}XLk0}P4)g%ZiL$vVkQjplM=qqd;{{B%3w!Wd5VCTJGgLk*IXeDO7W~w@si5KK~u8oNy>%1hCQ1`6R{I})64HlM|f7eCWj{)er-Z4)NO$UWedC4{Fyvk${R*kx8;nJi;PYR5UfJZl?_kp%pFLt62$?FuwSP-`&qCAfgve78erT6s-0C&dOEMzlftz352`Vg*92=Us39t&5Ou!mO!XYazbhzSqC<F~SALj$S9Fxi3W;jsTbEAf}8ZFl-!!W@*WYF-!Gq<zIcwJ)d&YmTRS`?S@hQ)Uqva0a?gdY8X}Rh2y~x`kT9vEQNeqM+-D&@0f=39aa9k~apqBv~wCUgWJY$Tj>E|DM^hX<0w?F_Yp;yYLi26ykDpg9JC)GZrt*K(eBv*C6rBjJV?y<c&P}QWP*`G+U><Akv=(#L3LrUh|X%)nh4tU}R+}<Z{5KeY)7tNH;~<Ejw%-GRG%h5W)qmg)$~~*fJ>RKlxkHI(?=hd~iCJwGCWdaP$TeKF;&*hyJ#Q4gf*7erBxi0NrR*EdEfy_Sh>$Vd`PJWb58s5jyThEA@|A==cNnTTnk+cIVbkYx1nB<}zjR7v;qgyX3kYk_#b}O`i%@C#@bqb)8O{=6xc4@#p4`UZdDyw@9Ub@8RAhs$!%$%94d8EHKGOs6;<4v+t6rcDq_AYTyYtLr-ukjSGB2RiZdLJljl;CQDSSH|jwvO0YDwK{3$Qn9L#-hZl+rFJQR@b^(+#+ZG*hxIVQ7evy_WYJR993dF4plVV4$1w8EC5*B*!HKz8cN_r3e0%0-ga%K{}pT8ezB&^(*Z$)%5kR3%G*;~H+Jr_xL5v!WVU^Y#9(h#s3*%!9bU$P!a8*(3M>K7^S8m?_Kn6fcJ=h_<O4Ah@Ogb$0T9%q0KiK@S#wn2<~SSkiz-j?r7i3GKX_2#MQUIP8uF%}^BjIHCEGPT<y1G;k^cjI&z2KuYOaI6$pxGYdN-0;JVVbAgtE;R<NBV-^PH7z-ciuoiJd*s0Zj7w%%$G#IW$)YtZ)|i&ZB#ZlJ42@q$k1(gSc=#fWTe6)wbN#v91@|y^W4xm~+8bDWjd@G2CWQ8OQjC3BcgaGNKeHHSoP8s9Y|OCsd4zVwHiW(csenCBe?~)b7P>j#zb{6#Hds9ITzM6>$E`4NT<v%k64Bf{7+TikJ;(f9$d++SCygbSy^i@IW_Srd&u!P}R+H?k>Vtgj&~D-{F9H~cL_7BK(2hM3EZ;M9Uz9lMOLdMC7JyWs#<IAT*0Gj_FP0lm-w+Jgwx0%j=EmNkg%K3JJtQj|UC_>ZtUM~*CxBfbRSU=PqPsQe1W4LBonuiWwH7liWn${6kIzF?u;waeH0@0P5p&$9syTsU9pP479>q@SLV;DRX0cZya3GLKI^MCgK+cCv{;Q}LJnSj^JPpgBY}+sp=Ch`A`xtUN@2}c*&W^zgoa;ZXaN5dZsd4bZ^&65G@-V1qcu&&INPo$)z|MmY@?=32Eq|Pv3Qq)u<wpIll|9Zi@_GLxRb)8#4na>7ieEt)8XjV^?s*x-6D0MVJ%Bno#i|$q5VTtprenDB53}Odf|oAG?Jx_f+TKFX$#Px2wXtGq|1qcEi5u<OF@5ukFwpy9f-MW@*Xz((f5xzds(yo$<uGDrtf>d#8T#J_yzwg}B1V%D%42*(80kIcm%}8rjt9Nu{31j}V=R;HOFSE_iZGR6B!UFS9s&u`T$%*8^2h*^AAC^`tkHR^DNc(*@dQM%Jfz%CKs#X=55zz71;slc34rxh!NTlOo*`fWDjK=kzzO!_X>uSC=Y)Z%WyzS~iHNl^<7-+KKYhl6>YisN!Cw$3fd5X&%uLdlDu~ecy^RNmT8oE!$^q{G+-<})x_s9nZiq-@a>=6=8pP5;KxaJl2%Dxvo_aw;M+QEqbjrK7KH7_-V))DnslgRKsUoibN@w>lOdHb&k_IR78LGeDF(mVDk1iI?bUgck33CMyQm+mi&L>GNjHEOh^k9o>n{zBAzY&Jp#1w&BH4UoJP?3e%pErGAmpW&m(QSb}hXNOgId`eeD>cE|wv)jq0aKWBG`QRXaA$F+9w!i5jz5jkUGgR>P>yY@mQP>HX>QJkIeIM5q8R0O=Ck%TE9bFfd1f3Yb%CYZA#1PvLoQkywPm)UAx$L}I2?MX{4tDrxS>beZ(~1QNZEE#e5yH?R$DV0A4ERZqYaS}m(!eN$0`b>Ll%tBXa##kJ0->I(UI;S!B6ou3wRqNN?pii4nQpX<}aM(oSGIT;N{&*yaYAT=&u5rF#_|D<<hveyPRGZi+MS+Sd%${uw(3;anu|#Za$_i@IYP<dq346AY_6GgT7wD0bYfpq>jZMO;|Zsf?bQ2I-T9D4Ir(Nxg(-)JRP<CR4S6H5qEW{a-i{CfKMW$W%+YOD8zBGYF9O^`iX4Gk4Xc!v%4EToFxtiN0~?*qtJFoj<aF}`DWBE=qnCsbx9kF;gy!wI49>G#TXlOQkqL%jv`WL&VIokQbGnn@o)$IutXc(7-8#?jN5Yd6toi!b%9sB1iT<V{LsY8N>9RTCx0ICXL$0r8Qu-gZ=^~_R&)r3InL&Wid?9ol1tF^WnhI#DMI@Qxnw&l(suoHjDVO8Nr>6jDUiDLs^8(mOt{B;?4a8iwG&Z5XrJ{i55?CAG`jv}q~>JW0u0)CuafVJ!^Z8iy73f9mV9(9qKe-#&G)D*uo2W}a}UfMaCI$B0}o_+`3XfBM6C*DL;Tc<<7^8dLJ3qlqzjG}rM)th3=rnBaD*J<m>Y#7={8AKtp($+Sq3&Ni-lMn94pmu%Gbn(8r9c)kH{8vUQXl7n9Y{EUMYniXy-nVX;}u)2JOwHmKnXS%S$-p$h`%7*U#hMK3q!eM^+Er*XKwHtbFbFYb<Qody=Q|K+u{cGa;%lZg-U8FjgP1AeLCHg$CaW)%z!g!n4;PeDPX@t4yy|D-%#L{0NJfSEvOSA^?mKwo6Of>AWhUC<=DdVdHuXys*^-l-b^gH0u&{9ofqJ%0PtvdYlqF=!^@dqz1}=Fzc;<<DQxUo61M6lT#QBG-0&wCR<5QyVSq#1M;B}+yWo?b5Cf;yiCH_a6&4Kr_$C~{k+yOHhcou{Tqm&cL99}3XO_JiL>xhMLk7=Er#o5i;nIr1`FqveZskV{<a<VFE=(dPqbI%?bx9~q2JGUH`GKkg5EA$ZKmp3UTx2|2WZPbDz{J_R<k;<MtqrX+}|b)n?mJe9`RpxC^iVVUoOV<3`v7VGGhb__p8#C)L~P95X%~gN(5?x&2tMr*m#pk2TJE;Laybk4g*`CX7D{21tHYP$pcqb+5L<*YsKl-!-HC_Rqku3D2%gn**><6qV2ZaH5dF_i<OF0u#aAfnL4?^J++o{qCwSVI;(Hcsm~N;?+jACJj0QDhW0v171>7z{8)yM1IYZ(r^bgJ9zF<igG}2v`!6F`E8NK)1i@%TJnYbs)~P6YDKt-?7j@}cK#)Y`Q3y(1TcPOC(vdA*j9-c1)@C)yw1wqTv}iIw$Z3)+T4GT6SWuvo8H?hL6s#1|;y=jI+lGJIQbF3b!|>Ky0#_33p9ejWeIlm#(D+qXO%GS+QEt4)t}C&c0&38Q15kGjJZ$<lh@Ib8Vw@0kX}}e~`)OAYR;5I86QItyC^^;Xc0Fx%PQ0zBtGpvJ(qS1C3l?FqG9QHOmWj-|ShBx({c0qtHlX}exn4Tga%d|Va+e5K13144lkSg(qbtcX?Vk*eXf6aODQR{f%@~drEGYc5%)#cY_jsgAHQ8onLF6My+qwbaTOrAU@CXq=Q5+mzc{*n5G&D{yI_U!>LJ^r{hB6ZgG_qfWDwEB!;;3s4r3kfV>y2z3Qs=)V34WaLWiiJav>Cmr7QT@_i&`)NxnkL{+DJ#-!{F3Cfa6g>-PKAk!)?|5sn|V{5IHQII{b80d?xZysw~4hdL*wyuMn4*kv=;A$fj-gG{sp5-mNMXZYc2U<<Ro948UF0_&L%-Bb;bRL^Xhs6nwEzACnxQv0zxKQt_!=;e=D}C<Y+()lgoZCICHs-W<vFRk7g-GZaydF|FqknEbUOAx_SzJ+)SR)=ro)nf{8Dd4q7tK|20W9yt3Phm1{!<cunY&~4559M@T57kQ<QbqOup%~X{f9az;;-1qUv9UNh}ggj%t&sxXy#VfRum<fj!o~fZ!&=^W&XuUEv<;DW)8>q@c-vMS1INrJ)($F<MiA1s2Q@7&}@saH}gk6NiAT|gwbw;>Whbow06|^isQJzu>nBHIxx*h!=6<27dWmmq3amyq3#7N5$POTc$>XfX10!5F4Y1g(|^rn2_oZt;A>aRyDHq9c{rb`#W!zs&i;`xNyJSa3Y`@)K)P(hD>a6;L~9GIl~W5(TBGGdh)7{x1vt+t3ntsl0^F6})PfV2KH@o`LeiUBRiz3KMb`)quUaV6+{C|uyz5CC<_(`TE!S6sc~_JgTXU8tpCqbJfMILbxX96HAZ2~a<mV!g8QCf!dp)M(_2Z!qetw=TRTvtt~k<<oa`cnEA&CSYbd$Ubnv9i7|{KJZ6rE+a1{h&Eq*r#`yGu0#sJ&%C1KiG^lwlI`y{(#&v;n&W`@P>V0WyK|=d563ZI;3+GqCV}RWyV9d#<9u}Fnhj$LH36|LqqAi4I@e7(&Sh~TZJjj1nf@biR#1U3h!t0Rj?EYYNb$!IjI!7YdiCfWGGCu$DEOsda~BsG=pf-<U@c1J2gWy4Mh;payPKkSF!Y<^*#9}&X-Nm=##}^uWvoDwZS4tH9HB6{?4%3W8aF8<W#+LV4Er1!Yn3z408&72L_KsXu5`hQOr8W`gFQXhrW}&L&-($CImsx4M&y>-fHQ5Zf)R>?@eqd@>9t(B&+LXGs}6<l^hT+Z1WpDr2TGQ=Z{!R3di^6Y2|QCpA*ph2bUeP){@wDDwDsJAhFzan11v)&f?tn<1^-B&QVQ6hgxt|JPl&C8P{t;hkYR*$8x>d~vH8<C71rSDCoSvm$6r?1P}4F~cfux-#l=VAw;6f`;U<^o?*(322|A1B_kr9o%ONBL8dlAJU=K~9)Y+j}Ek_>_CrwF#5tXU~v+Fc#4L7Mzn!ElcNNx8phGC9xE#Mm_NZihlfu6g3{5$AvKJievlL_Dn9J+h`Vq{7>46=)56I_*EA`&i_E4lb?fge$w_mxUL{@41j>{mS%87X<^#sTiPE)F6usKrE}Ke~x^4|HGrJPuNOAC%+{{$A@3x6xKh!yzmaux-c(!2HkDO1ph{TM87s?D|?{Z>q@r;-cXNMtgz#mjbiLeEexg1C2HzA;&e=!QXb8aq>%M=ki<vk2fqciV<!hLCvBV=~^PLR%`&V=g-bRe&09EISyR6U-N4uVDWB1i(WBknh>{~QhvYy_sj}*yQ(mhtB4kDxkMD{$VA0!Tfemi9UGslmS+}tSg|nI7ehL#!*5NXh__b}|M1PCNf&}cXD9Os{l;1i<Q^u6rU;Wk@K=T6wEMEJS~1O26tiAx2%iWS$_f`Ux~a>^H#roWE|Rb=+4;|(Ik9*fdvrPdZ~j3R3hh)*cDsbqG5_p7$uZ3v1!to~Z6Tjwg?t`cmejCt+8$^(0SXo-%eBh4k{QJ&Ykk$%K!p$v>pufZ0lctlF|bR-MxoOjC?|-_dvi%)NN)9{VcMMhyRRxz#kq#Sl+tdta9IZsz^GIaW~eC_b59^<k1^V`imCdaaSo?ApPWAdbQCrByfJL+bVjb|N!%r|t)=O2Adk@b_e{xNFuQ?cS|7z;lCVkUeS)0_O~5SUQN>q80JrED3gGIJ1SQcd%0@#h*$__AMR=Q+HscBnXE`=KnDazRuzNO2wv5jL6XG`mxOh&5nRsT?8!_c9Oi+TzC~`P-^r741Bg|4q=E_vziZHXpO9>7bSSPi+=45G59-r{_P=Q2Nc@0|tHoSTl2Lb@A7EH<f&!uA^G}tun=dcPTqB(#D_!rrNEBwA{XrnV9Gc^R$)C<(;diO|N<qu=Y(E*A~K=7N^ZKAk^sM5HMEwioOT?d`}F-MxZw0~j2+{;F^qjH4C*Eu5@^mZFux$^FcNDXCQovpG*84x}VURbu)(OwEAJ3fOyKpx1Pyi1Ek+lnpHp^P4ZT$r0VQ@NZ*oG(PMh|qu&#BW8=_&yr4Tm)n_Idd|Q2UASD-RkpvSz3jt{i2A?>7965P?~TvIg>Mjw!#GP(^vyhJ3n&}0d(?~{|<WZ{Yu##GT-|MK<G|YK=|xI0p{>8L}~Em;J~hKn=I$Ar}&jV2r5eOezz{!n@I$JAtZk>jh)7}E~J&d4D&V}TY;~t8ZOCh)f-ytxSUd1r)zhf-t~}CZrDd<BH6p3#mEC{=6<D{C6{Rr|1Go#&T|EB0Bi_9Frz0|aPTzWHLRVCFh-0yb+)S8z!$=|(H1SLiW`_@bPOCruq9x?sc3G@dfCHM&tz??h6dMIGW7X4X(fEs&OkKfT}9mH%ms<ior%+NO+0fNl~nhz9R!zh=|4AN_%us}`sT@wK0<=2Dqyzs-0yq=cW$G7VH{}_nb&7e&Tunq3<?OdqX33~9VSjW_a*uU6@djb0}j<<CcHkKWKlwRMWETdD7tYRMfj8c^6&a?NM2@Rh5VZf45BlkUi}x<DR^i~o|_jDD2~9rx6Hd0ht?`}Q$h{0?6F8SB8q#=+-_4jDR&>JeB45^81{79d`grC?zDl1j1qATkc&Udy-#)|iV8Je9+1>B{PWB$$Z%1%c4@JJV-O+zUs8miQ%7<y6jkJrdU%Z4v?_UE8MD{4790Sj+Zvy@t!Zhs>o%D;SUyA3@F8R+ey7a0t(a`p{mwR4mU9dCIm()fXg0bi>#N1D64tJX0F=!&;VeXUOk3ZL@SW6Ar@DU(;MOYXueFsL4QnU4+f{#A+Wp)q{hY(knRp|oI)=iU;Azysl%E!;c4k(qD***t^RWwS2Vkv5K_ma*tnzHnJ|-<d3*elV1~$A`&|BUT7Ol%KXJ7-;FtT$uIMEi=u3Bq!Wg_AR#=F2r%X;bl->Zu6oQkRkx`!km1we$WhCFR<oNm@6n$KUIvSfi&7270H+_s)3DK~rB<;Tbgcytrz0VW=qiibx03@+eDtY8-s2pmZzCj*Q%C=dh>DmQq7xP58_c1xyL&2SRNlbRQ*K1onih3^Uw9hIu3#l)D#`ch37^h+XmFy@nTR5h#BvI#SD0}l&HPS~+pLs)EQBehuP#?*N(?ZbKiJ0!!^ib=LDx>xJ68C8;DHIj#p+W%XZ)|k*9fT`!Jo~cfVS;yR`LJXuFjX_xB%{f>Tv=dc?WF`4<n}nbd+_0RnOxlEuOOH&go;|Cco7=o)ilK%-;4JY-{GkRc9D0?F$-%>MQ`d<T$Fe`%`@GTye4J(hq-Q-CCdhiS)~-}ih_GoBm0@S~Lu{@c?mUr>miXlq6U`@<8tiSOM5da&%KLh@rvwG{RbxkFitREd!%e6|L8Y1EtihORP=idezL6Za&vGmVOwNC;#(;40_MpJH;GuNkkgtM98tKnkq3n*Y4J7yuXXuQyfJ)*6Z<@o7cSX4x07q}`juGslbfHv)GV~y*E16ZQ+$@rtBSIE@d$A$8cO2%fjUfVdi5>(@C5UDy7%*^mQPiXrh-V_;^d+fYuzsrZQ9B5UR3c<Ld9pMiq<u}C114@e57Daf=l!2AWjMggkoGvRcZt|zg4hedze@5Lo`hHd5E$5Sp<4|HS*4x$kMx~)a>;|1^XnIjF7D&dU(1ao$=gl8Ber1K$_aFF0bvh&UM(cxxVq!1(Z!>acR06IHSk(UsIO`J&4bW9FQx8rZBo)@1%JQ8gm3wj|IuX6aP_HtVp=xQQM7EOZTu`YMELatjAc_li&=v*{lq8mI_n5f3!-;LP$wE4MYqvF9Z+K67#ns`zp<b37F8#rT>A9vG)KS1R4jyL#f3)WUf48~+kmZGgv@~1kZ0NDd%fX#PRU#Ft3=0fTEf#jw7u_l%@JZhRPIA)-S_=pO7zY~`)v{Jy5Rplz|b{+StTkgd?(Vd#_#B6SplhGR`9N-d_|%}Sw%U9R(5sOJv}kRr_*ik*VLf7x>tmMr3h@05vOC-*x2?0G6vb8+dMT9BhFot#+64#mw_%J+^VA`py_u6;#O@G<+B9S!n=<RZfFu1z=BgqqTV_2LoPq3mdKZW?sZvM<t%kwz{XMhc3H`Sbw(VC@^wkC2Kp{WI5o~^w#H4mi%YYTm}Iw&Jije>of2xfSBS|2u{l`ZxaLS*(0v`+|3B3&B1FK}r9qDY7OXepL&K|2L=150L;Nf2S_hbmj?K!*vC3!r8L+k^N=&^Y&HSctts2^Sgbae1QbJJ;zmqJ(30rR6zfi$t7qi1Zd{?AvwJ(YSUJRg-7SIk9MsXC@A^Zasg%X28;7k5Ab-hy}I<u{4f((?RJT5d^DuT2>Nj3(>Fto0kXD5oX?ezCUVJ*ab-7QQ7`xkc|E#vI+5i)H=TzN8qO$R1uVD`LN$;O-SE<O(Bq_RUI$)U+$p^Bu+kAQRxk;Ix~fDno8GAbxezB=jl%jLWTZe<v$95w#<DF%WoMcvC3T^GWL6*D)=kwZ7GRQW@Gy<R4|=1M4-BhI8Hs*>ggPG@iODB~tOxH2yA)`MAK)|Gx^x|4LlAg50h_HkOeBptBZLRB3Mn$aLZM+P|fZGeSc1jNj;df!4XVAHJ?q<Z&gOKGaO0#-N|Zy9qtEfura)-Cnb&NfTz4s07QV9_44=6IQ@e)h-hgD<RlERrCWuaA?NDf;qMgRU5{N}{lUL)3y@=r5JTa)Y-`s%)Obw(AnW96d<(h1mj+d%YGwQF^O^^;a|N!7ymc*$8_h7jJyP&g~C4-F53K1HhZ0Q-Kl?6H)Z9m6l-g9UBPdt+@%<`2uYOmPfJfg9AO0;4lJ!>Cuedec{N&m8`AWq*g?_HUORmvf=>PS#yWzB6u%kP|ztSDD`<4IBMmn+R1q$I5${V&{W;5(5eGyC3i9mzlr*Sc{>d4c8%xa@XAULvIxr-uon`gTlr@kCUnY6bKMt`5c|ew9SnDga{SO0I63`z1Wns#w+LOt)SI$ehD6!0-<APEIHNUm?}S~a%`nKA!S!Re1!Rz>v2koC!oPk}&J%JHxm}#4Pu`E}cd4faV<<6E_`MBt#MtMs>+*rQd?bO>rN~paF#FK;mk44|3sy!jt-2g5w;n~YOB!jRMq{=wHO>B#47+IHw)8E~f+`SIpN9TgWNl$|02jFUA|`tPnDd~6CkQMSg&1=uXRj7GOhGF}%j~$VHF3%5fF#MTfwdJG64^0yGpC^8G-odiq8&~MGopm}cNL|<r2+b^Q|~E~Y!ogi20z$3GxI8D+8&|l%(BxH2%$I+KcxmhbD=KD!q8{_RYz<A>Fc{?>qWBu)27N$-0!%ly7n`5Qc_jx>UER$S=sYeX_3q4-jPVws#~bE=sOP#p<E%CAJJ(Xe0Sp(@4FBE8fn2mFIR(2uWT#3)`X4!=)-%roC1jike{8mmw+N&&kW}N$?WysU+Q#AM3iA_PfoXddvJP}zLW7XSHdk=REOLh&eokQES^pG-ZZNY>0uM0FKh24L}@UT8Hj+YtY|DftvqIA3ln2NV4TbxXj`+R+SGt7BOXYrm@C2vj_Z!8;~@*|(Z2g8QRtpF!ngt;4GNQopMdJbu|pGxv~JdA*Mn#oTWbpn0WP*0vlG82rb8_R2u=3euZ$1(`2cNUo^3cZq9f`t_bVI)G7@jgLv&FJzmn#Vd%6V9hpgTTSj&G|T_#Pd<T{UpgnYup+62Z$bl@q{q`fx)HaPByMoj=4^M;YkonQL9-f7#R-)oaD^9f%=K4uJY!KYuj5_7!VuAeIPBKxAiAm6$**Xkjc+1xZW_>*#U{sLOSB-J&58mmXyo=KnlfT1?{+^_Zx0SQojD|S^)Epn*O@yG^5kd|L>U|YP_*oc|1hhLw!XRBF{@fBZ5aP9*T6gBjE@r{^ZEl=^7_3_9EjcK3t`QiUWmrrOOGAN3u2Jb|_K8+g_B-zqGyyWilhe8z!t#3Ky-?!2Qhq4<Ngm#@A!uzCAK{1gMY_A@V?3?MQQGjz(O@bdwb9{(~a&aa~Nmmi$_>etc)g1bqM%VDdjdL_YI;bX<r*WWJ*yq>_FQm<+Tr;Eo-V9h-B7xlF@fSb*;Z5Ey%05$FI$`pI;MJpD0tl^CyI|h;Qiv&4NxHgf^FE<q(A>W6UKpGOP*fmZkWU}_#SbHc=6$4>TDuGS$3ehms;$|3tva2gt4(=JcC>I9=-S+)jq<2MF$81hH@no&l^irneKdjzC~sMmz54xr>6oB$!<P1TlT$`0fA0S0l{r(a0bAxwI>}+dp6eYYyFV$Bz)%^sTQca+#2WIuK7kOPa#r#|Jx^ilJo9gC&a)^35l9ShGEuK6v1qiuIfejyV4*N_&#D{CH9X&00yif72d*x<QQl8haio-95u^wU0#o!SQN_g-DBh1pX|eMTs^}628*>l37hs^Y$#9y%B!_EIA!?Sz1q+34G}t#q+=G&oZ&KRNJXvSa2ixzf=nJeSPeigju3ffI%2+gJfz`?8W_xz;1nk%fL!TVeXC~m&;=%YDLE_ZUsn;n>ZxG@i@iQXTIfAwElBEFK8H1zP?Vl*qlzA)XDhqd$H;&7?>SIsz2wk;oe+HwYG>d|-j_Ez=Pu<5YKItRbiAY#7G_mWvA}i}A=5ZBaAdH<LCJ`}uNH|;xvjBB3rU$>pI;1-ZYPtqr8eiBT8U#e<srU6g4ZucdJqO=*Z<`*ZfV!E(ZGjDz@o^puM4c2o;uT0FP|9sJUq=cxXxxhB`xSMncT`!|bS2~BLIap}q<0~?xmvRB76ps_R_i+o!MeF^G8tzQ200XggjJWCp$B7M^3MK7AwDlHRs!l&8}Af#CukL5N#^_#`Ex1#Qd)_XRZC$l<`s;$*8Nz*KW6n#%JkqEv}WfXWHB;b+UZDfg$8ak#qzd5RCqZ{r;2d97=<%A=g#L<9-qwNPev9Zux;p%d*?WMWgtE@#(VT<woGxX>!0RmhxQtka4D<j0fXmf_qeix(j+{@P+~Q+I9mPki#lZ^XLoVTx?6m2C47}MR=eV0CGXh62*7=M!&3mV%Sky@IM9oij|oQ?S+S($lZ9frLm&rC5uHvZC*W;)U_X4V;BG}YfZa@>M5yAcMd)4aI)BmJbX=n^<hwX^5TMPz960eF|EwK6qmtB`=`k{m%%0%~!byM<(SdlcbOUc=A=s0^JSrtJA2AB{SH!-05X&wjuer{f$l(B6hZO;y#9;Lp%)Lrlm2FvNF4;nrsj3~5xdcf_R1<@yFG6;4(l;p!#qh*myhK=$Vy0f~#ZdY{js|XLa8t)702_vRi}i^_oSneX7>n7U<_VTS{$z}|4bJ?mHBADIA5ul-xA~;EG6#bE<o#w>piPX>Rse7BhLhG5i>Ad5`(8Dosfr0k-Jw6bTc{&vBa9x(SaAQ6py`DpfB|bEVv?lja!;RNbWlw_G`HkVo>w}m^l-tF(ki0ZCrU@NT}?6d6n7}AAQtZ@WJEW-GMbfu(H9#)UGayk2J*8tpp+@awpN{l+1Y5cM3LI$>rqqGxl08~rz9BpS88yw42e*EN)MHY=;>EINf20I3IBKDEJfRwdB?GSYF`nXx%=V=;z{V&7ZkL&gvf&=wX^ass8>(~VLs8?$qcwP5*ZX&#QEb?%0l-q=6WXAkFVwZpr_fJ^IlJKlfa5r2>X7%B$vu1>2c%K3aY>X`d300B$Hf}mc5?G`@nWGDsvcWJJX;Zf5?{iG0Cxw8w%!k>P*@IKG(K2$HKyn+@euQ!H12LAFWQdGIUD%EQN>mhsDvOn;+;#=meG<<)ZV$S~|S=7rs^&rnj4^Ei(?l93fCSf#{v~Ae?On44?v_ZgES&*w)i#!IZxja91qw2g<juTRLa$^%2-GhR<)uKJxIsXMqt5WT@4c4_5Q0RMwhETk`gE@bmRkb2)dr?H?&Z%n_l2A~)Yeie|N_C3Tx{oZ&R`XL=SSyqyQDgHYR_YopwTCUrS8@y5sFOm^4XE~*O4x&c$Y#0KnyE`l7#v<K=`@C1A0L`*-aqcu2|05ygs0CPFNvjqKcS<njsOB8WSDZ#O)rhR8NnJj|<`$yN42{4_e60%kI2*P5FY%xjdH9ytu{+kL0AThk&*yvNMJSB6<bHFzx=(Gei_>y5qOKTr!9<|=BxoKUl!MQ`^n5IF|cb!K`YL*j3u=0>Y1zLpAD$pzOEpuca+3Aa8=~aVfPJ94V;n_;Z-XF9j-uoHe#wgsys^gOZliohQxkR@ej2I(V@@|KdyuqsEnzn=D*t48uZuOKiaCuc8i|!)^0m)cxUB4D{WH`Z8cb$WyqpTg}iF**I_k?hM6qS_I-9g7206wr`CQ6<mb2)EI-r(}Cm4CpLYT&h1qRq{cIE5XH04v4tY<m=yGSa_>ujTdrbk45g@v~8K3r6dH!qVtCEVou;t{H2wVp1%z6XxZb7v;tr<MUVAKh+I{>X<lg@I2ayPy&_#L3_cyCaW47YbGgG4@~{xJtC-0Otp+00|V-pjXfRrYi7MXJ^7|EPKtvdpo;ltq17zuA>InGKm~+Tl{{vFH!3O&(`L&u{p+PYW{ly;0I>2KdG9rRGZoIt<U$Ic9Ir-%!{X+s5*@X<e~EJ;V$ad>#zsL$599z~2wY(%kro@WSk^<Fv$nw{5E{Npvu=vDeOc1to%q4F+P3Tk^q_&Jf$I&@xlirlxaH8CR@IyV*w#fER&maPa14~_%A!;v8wB~FRh;#L=^~Gtez4Swk+Pt@RW<5@@M7(9yt)wciARc<Q~_q`b0v}f45oShp&k(g<FT@6)*g#WOYB}-Qn9;nmLc{r?CC|J)AtMoF`(S391ew=p$h^>;T>(!SVN$XuB`D~!2Chbn{VNNnFh5;S=Zfg!2K0Ua?464#Dh*nEFV%>)~`eajkY*>0^G^w?d)3KS`*nQ<^KNG2!J|Zj@@_bqzt*2VMzQ?UA#iMK}qyR6r)}_y5>I?ai_2zauE&2=zCqo`hi4T42IH01}l_5IkQ_rz5z?b?LE4X|CEftHr(j-d3a-z;5VK{6=DMvLbjkuMSsb-{r}HO)hhP;-%6|!khZQl>1{$Mn$=x^)@8p=d}KVL)2V`}Gj<{$#ST4=S-p{QYKE->9aPRTIm?)a(%pI^<Ufp|YeU?Ob{i;%(<Y@G(H(_RqrseW5>d-hdPBDl{LyLhVP>w(pe@jO(d4eVx)DaDVVogRA|DnRXp0McKUJ^A_mN0r?R@8Xj36|-z}%jSRXM536=*iDH!uTlFg~uu+p;K|SZU<?3fpP6dRb$)MSF-3+jdba!NsE7<c|FKzl<bni&kW|P%yIr8{KeoYm&!Ym#6oQgQmZaj3kZOm7loiS*(v{ZYnS{jt|n?VZRY>Z9chaJTBQKkS+tMCpDtfjp<=2&sFhuFAg9b$wyzk8}{khxF!ebu<%kpE)*8VW09Au7XXw^`emo#AXD%73C_mFK!}?)bdKq-SLQ%WpO#KJG?;?3{rr5uIY3X}%@E?2+)2u2n2TRw33rt}?y$K-?_W~huc)K?(0y+PdZ44u?b<OH`tEkta)&prJskrJHz5;6hZ`D)pid~`kRkYasRr4@r7E+jq}p#>Fnuz*I$rE~mbmdgZiD;}Ll$fg9F!}1C_jlr(hp!G!Y0>94*bKe1>_g*2-$}JDR2E!RDcSR-7L8j78*}IE}(zWz|)r2s@=Ad+;q6(nf{unsV=VA1tcNH<sc%zy4?UcdcUpY7j>kYCT7AIMn~~~Fqi)JI|xZGcf_W@v3r0e%MUu07vW-zEM8;=A84>=S$DYx1<0VtglUR`&*<@tL0W!n?_|JjZqm&3atQxr1XO$qn+3hG?6V5Zz=EfJ@)s~{a(MPMgZ)?>tJhnk+!u@zZLRm0c~AhAk<e_YKN_Ge%!RJz1QoU(>oLWG>i6>B#YuG)$|a1|5h(d&|1}VaCjne?>LL;x5~O`L;Vc|L+{xh?b1p6qc<aQ0k!d417JAbJ^{vc*i>EkK2qOY(-?-@LX+bau7dRoXOe!}<2O&}D`zF`^5|dt%^rX^c)pr(k1zP6y6f%2M2~f=Z;|ca<v&w;cHCaH|4{^1`(p8hZi?d{=<#q%@<9qRQUUz!cT!@ip2AONzaLS1ovBmxQtlkzq2Wtgavk5AN*NKcDnO#cZ%n`Xc0(NniBC8R1jpBDHBL@^l6#J;?HPw{C1wDnSFHUMwod-0(tHc3(hW;_J0B!84=F4kpa@mgJKF{-lC2fgrSq@jzkPdwmr)rplTDYLP@l`sUTKz|j6q1=(W_SwHIMLahtk|48D!RYWDta7o(jdA5?^N<s&FM?yM6qSCW}8yFS)he2D;EjrByJjA!jb$A-mryq=WBvj4#Q-s%8gR64+fv+{I@P~PYrA`7cvwam&vPONG%0-(MqF}i&>qw+>o9j0Vn@opSkK)+q&_-5$5FDv&1;suXQ;|9)p7gDY!%h)%nV&YSg%;MINywwQ7w$@itCFb5;HaCBaJUO#l`^QQ|XiF<0|~9z`^n?40KBxU1gy$OT1>iQ0i+NfxOxM;p;(4+yvmJr()+c%M=YhmYm|Bnoznh;lY#2xH_N0>Ywy_#y*LHx@;)PZIB#ENjtY#Ml*l8KB5z6AKCH8{oiyF2_DxJP-`{5n1|TW^i(?V-11~n(%S!>Nw>#;Pu^O3{D6+1gl_}S;$$VCeG<wE&QWNa7>R<pHR5z;m$fk!02u78+=kkjVpkz*c;JB(wC&Hy02PfJV*AiT17&+=XLuwYqf*oi84t6m-U}OU(ycnd<4DIV`3A2Oj2AOoH^sO*7zMJ@i0igJGaNSIICyXLX?4QrIQ)1QQ!$bS*lpdMpIZIFumF}jOG`ZM$zdZW&1vCd7p;cDrkA`-fgvq%+}hH-%!ED`3e|Z=i0JS<Sm4K)CL-m&pAy<XgXc0DM>H>Zzod~M&;&6?+BQDe`JvUA|Gpkxxg6|(DiWGm9yVK{OWt0(zExi-BBwR$@e51(-jPJC$N-jDV1;xFkF_&&QMgo6+GhjxCsO9fF!!l(&tHV?&*XC0)QyMvb^`}B#Wn*BQOf`qh$3aH**N=^{W%@`mkz$Yf&L(|8N3sxhN8HbL=fB6>z($I1ty0$GXA;a%gRr@x%va=Diz%dvQMsc5C+~-|)Ema?I*YHGPFw6T6JV&EGk4M;Q#@iWm>{ggxYmI&S6!L^fZOk$w4aS%a}hdkzbRZGF<%Fth!$pXgY;iJxxzDj*x>Zd!u<%23_O8~BGj#VW#<gAV0TW=31h^YnXF7)=jTZLjRa?Ks>fhg@vFJ;S=o1)@ikHR7FITaLDI9V3Ty@$j!Igc!T-&pX>IL}W52r#b$W6Z>_SWK8@n2uX4aj4~A8)OIAsO=6y;HWIsFX)Dh>$({iZ-JdRr(ZE1UW&x%X3}3a7g<sF0jbi+VG>`gQGQ=8{I#?%~sfecdxwgutH{~wnbO&%+!S^(rjHmZ&VqHo36ybDudi^46iUL2J@@Cf=As`P5K1lw+e(ZSQZV`jDBe+61iiFZ$N{-)E_qRqqBFm#s;kBbFk`er*OF^G>Mze%D?=T>&Pjo~pI`!Fb96iGZNWkecUI-RMyJ9=gXCrog%R0JKHJD)wh07mrG{@mBkY2PbDwvZP;=+kfiT=P|uyKk18wK;J()(x_)!7p{3^fsH%|h^-oMBtKsF01;zGPWQ7bCQaAh|!p{@d#&TtX6DDtPMi%Z^@iV<#(ON9wX^hr*m1{G90%<#u~_mF>+zHvbMT7uc2=@%gxOT)6Z)vki)IA*<2}v@o(VsSrn8r#`!N%4rOyM<KJ!S%oz(>Xbr6bC_++S*K{`riNjB2O8go)Fj9s@4zKM^Y+zAqzBdZo;BXkN1kE+4j3JM1yLzt*UHpX`g^bUs9y}Ft(a<57Ep?ngcZZJr?#v(h70}1)-FVH$aTc226UQJRN7$&WvKN*Y-p7yywLRW&*;N@?<J&JtCkaww1wdiILoj{-4zBWEYZdUzv+e)pdNxW^;UXUpS-hUGG`po*3ziaKx)5N0GdKPTR#_W9m!E+sJ|s<ZAt-A`J0sWP{3p=(wBR5LJP5S&>y)s7$MxY^K|t6R_?yx6Svqzr0wP2wuqeI=eDagIUzfp8(aY<1)}bHUBuDLiMUc@A2@PzxZ`{43vSlhIhPV{QJeKBv$^f#>c|{Wz3Ox*SC~QRkj%>t_A#3A*ZVo#{E<^V_o6})99)And-RX!aO#9cb-(u*EATO%%F^k^K+(DO#B5UDq8`2d++qK)PGvSyie8!5Wg~&%iE3_+CmL~&C32r2Mvb}q#!F5u*2D>_U{?e$iijT%)#+U7f1!&zF(YO0sXRpg>>yy+9XeTQ^i~|S$~n*4Fq7(UE!)QL0s#?mMKm#CQ-ppQAPGir$|7RGgJ6r!>uxo~ZPnudouNaDEqGuWr?6AZ`CCHme-MRrHe4zUWv0CFh)ygG&8Evf68PS$z*I#e@vo-x$TTJamr-DlG3Ch7uI+t8qdIc=0;JyOLU%GG3Jhqdu?xz!9kVW3o3tpOf&-hhc(VA-1^_@AH4wU(oJ?KbHdh>*QTSk!RbLw0!fZGke9nKxw6=}nfb>>*6p{$O17=+|jgG_HPVh<Y?jQIz*&jk2I74E6z^a6+40mS_WQ}+g6W#NFdef8G^As#H=G|tMmAZqa{>S4~UeS<Nw+_cO8~{zK@%7m15I^lUh$rWFhAO$Y9@pIEz^SF`89-Lr7z6N^ylzbJn0U!yYf5oKpO^uPTut;iDr9dk`$Ndhp5HaNU#{mrH}INk>tSaO=U^wzXqLo5qRdofZ0`)ddY7A>b-8;7%%b=ZcE@YhwXsqb_a4*O5Ld07X^ruV9*L^#WHodJ0_Dg>POjR@H7uj!?G9DzrI5RD+rKB@&G`6he~Ja+)TjN?+@sx0@*<ci{k~y;fLhbO(z_MVJ89tw0BeT25*Kol<MA9itfteu$FZ9XdX<)?`<`*7Y1qJc&ifd7IvSZg6?*s=JO{c3&F}T%o=+hXy><Y$S!Z3AN<1R;VKUk`{2p|sWjN^ZR*BO{P(3tiu`dh?M-A|^H^lrAPu!a5Y939f51<QnU@040-jHT)<fCQLFi&rq<DvQC5nd_jH9KN}aW+B*h3B(Bcy^Y#u?iuEg|B<Lsw493{RN`RM$eyBhg+gvsCGJLj;oBsyr0gK?%I8{od{41gD@>5(VAr^o$<>6!qp4%2VBTtpsSM9iY@h`9-GyW?MzA-&5hwjXgAIBCwItVixa=D7L3@k5M1dY*C?wnNQjpF4O3atM%Lb@3yMRpjF>rhF5P^$DO@g`oHfBzI;M_P@8VmUu8*(w?0)oxoJDu*vfK^UcAdCoyO{Pl6wB5kg4<;mTpG{^X2&{gIq@7KO>Cq!+=}3ExV6Krv6T#n#S8xiqnA{K{W{kB{6EKbMUyxFYs-&pt3{9xcEmcWXk_rC+ApymR1>KkN131q{&;-d_VJzF<OvPFC9BS2V!B{ybJ66DWv2USO=whs&mSi@X{1RWmP=WeaIC(lIGTi2P>c_Pl4j+gnDZChk$SQw{oGQCCUCPdMEb#rG-pY4b;q8)J80<5nH-5?uDS%g*0@tdeCZBe0VWpV!p6|*%oh@{8u1<mu=KX;V+eWd5z*-+)bC%E872!F)T(v@As5~Y>1#7mcHX=RiiIG2mA+udIe<MWG13Y=NGb99EyR_STz0aS)EK^nJ<xP1UW}-+((#`yLkBEJ&g70wNs6mmWg0v7zF!aV(X|RexEe7Fe2H<`|9>M1csx>3#<R^>&5-Tv=+}A3BQu*)P*+$OTJ<3oOFVr7)W<F(;sVGbVS?oG%|Ibxd7!@Hu-eI63}Zv@v7Dj<9TfAi!bua86%%XRMO*<N5a~mHXhJDtVytY>xad9L{y>ryt1JK+C(5FX!Yl5b*yYgqdF56tQHBR70M#aXWZSLb*LDZLQYNKL=(|ofO&D`x3+|BXDU<p>W&1?0d|70;Eh0C>>6bL7IpSA4xDb`S^=bRs(O0dxSi+R~H@UV9&$Gc)mL(-j`1X^}YC{`Kz#fLA_^$BBLBGN_jeQ)BfWhCw1VW(4>~YjF<rYn0D%{!n5A}r`%RB<e$Fr1I`z??Tk8bfrZn#!aZD3blDT0GYVw|eM7*6-~e96>g?vDI}lQYS|;6+?~ge0JM>`e3jqm_H#fM1X;k8cw8tZ8j?w}5%XIbV*tiJ>gs`FYVC7F!tngVO6{bp=@mU=Mmn%Zv<N(g8tJl5(?P+EyyO4Ej2BQ)**3x|FeH19>mhZ=Y5^MN)p=e(-7v^z7a@OrlS@K;LQ#dgbk$-WLBQ<P<fha%%1!Xje1@>vEH2F9a-FP*bS2Ece=0^9bsAP<}-vQ|I1@FI4CF%8m)~94t>la)Zc@LH8gqI_jTKnZV|R0ipN|&d@^w#*`zWBIzRepQ!aPM0f^zc|9`;ZD{3~5{h>56y3x(SVP^tox?=no7i{6&GSn<TxAArcJ~JWgjH1<I_;g#D=OpT7UX%BLw$Ie4$r1AKTjDNSMUn83?kqpsa_`h`%sd&%iRbygnPvR^Y~JWwvay<p|Y2G3Ghj}Nt<d!ZcY*e*{q0#MgOYY5MrsTs(y|)_!n!a6;LhOLYbwH@veovZ46Chjn}aY?)u>ldp*y?siogxLG=pb7Od9B4LGYJQs!3#C({KndJld6%8;aMBi%f~LdRG_9cfv1+n+s*ai?71bJYrNOK{hF?Qd29YIB=POTJxo;QJ7H@}L+TVzzMDsw~EQAI`=3T^2b=Lf4*|3>pPUZ*hG9F+ucXWW7!Q9PGOT7*o>WgHu_tPg-13<exyHbBI&>p9F0eMqp06Gz|`>u^`BIrT|@820)9>J}C|31?n1+)UrW;6+DN67+6od!Yeo~%3825(%U$NbegwB7hr>`PG_P2O2LEPLp-=fS5=i!fWBmA=Illz=WWAIYHcmWc5=3KiUzTrYM@R}_8}OqF-}V5RArII6c#8QV8!?GMmCZiLKbE$i47#{$}3%1&bi2Ewa7QbL!blb_>k>VYSCzlWwCS@Q;Fh5uE6AVcVqRP#P^RyZ<xTV;<^c@7X>vvOQ7q+ZZ;cxWhlUu8EknGA)D#IG#YbLx4K2TSCn_flFf3=4Y-Sxi%5CeFBpYnOlE&Ji*^&g)3o85hHyu?;u+0iwpk>)piI!2QX(bOzM)i;%XOmrVka1Rp;a`wo)9B+dI`skA!}C9L?XBqI6@eB&b_;^IO*3a>{^#8$?onCJ&*{)3*}kAi98b}ERWv2NBQyBXe35Z5O0PtLW=^_T62^snk-1L`o!_uR*Zjug3_J8{yfD~L<=8Y#laXy)B&!g<VYS+md(hNI`&i}enP(sgj_pcrl8ry0gsu?)C1<V38<IG0G%S?$=+Zs)_g&xG4mswuw|SbJc~J0@e|I7raKuKACqD6DkCp9)s~~#A9iTy%N%UP9_lAT)iF$H+xqVa_XS1qLtq$f=M&k;C;GM{jL9L<Uh7Cy>MkO-%FMi?IKAZOYhWO^KFy^!Ax+};7lO*+URTKr>T+2@)%T@Yb0mx<nE&w7rakY2Y(n3_3KbV|Q+$3golA;|;+{!u4{VdliVuk(+K|+pqf>H;8Pz;QMWH-kHg#uJgzGe<z`1e|WY8>i=1u9K91;~h^eon!QtSU=D@U^OWHwd1M0zTg{)81}^#+#^6XGZpED`Du18^<nEagV)$DJjnBZ}RnHpKNZ;&z&%bmuLg3nOMSV6-f()?oA%4ASBPXf7O#8=b^DWi`bWRoM8~l-`uKp`6qxJ}@TSL6$C7OisB|{Z`k5A?iYDoEm*_^$Jav^MGQDmvdSrR7X{Vpn9g@Q{I89Z)prY{?-;_ZKa7OAe7KChwTl+MyIDaWYP4sCIPveYRUja{auax88^p8XwSW!6%X1=F=+@U*Mu0(nnCZ_IqO&zoOuRVlL-bZK`&nZz<9eBW<k4F!)9NSR6A|5*R=T#Ij)$g;+Y&_ncEub9I26pG(xdLD2fWM^7z4J<8@sao)qe(D&|$%=nd$618Edj_e&(A{4=4-=#PAq0V-Z9ZbC&l_ENCLmx5<s3eNpf2*tPG8V=$Nio#3&zefPLJ~dyelmB{#z6WTg$GTlS6pr!<xE086Bn8HKMdaH`jY{5Q3`{nqe!YrR!~G(#K;qB9;7ea`q<UEOiZy|Ce*)o!fxNDq;r=1|H!{ltp9999(eph|?}cXsfnU>@<&Vl05A%#Ee&)4tA$rL%zk4X4H~3L84g`N4{yE7`T2`!@nB9Qk6tB+V<nOiG;S^G)Qb=dzxc-!dQB)^Uiy;uxAq);qRgoB)DdgyVo;x~F_Yz7(;N6L<FZ;x9Pu7qfpK%61<SHEL%w70`R^D`<7E7|m-ewxi@><PXkZE+oT?V!AQqp(8N2Fh95Z@;7ViU4Z22s-C1^4hVYe|taa7<_;SdPb7ML149tD(PR5k8XgU{V}dMzx+{D&M}z19I_%YAi7KOtD7TrnYnm*?F4L%!}HN_Fx?MAR<mg7W70f1t-tNd?nCaI5k}qrHK~$_i%8IBDlZ`tgI&ptjVWjga+06QUS4#6^wIbrsG^fmhU6h^}wY2APz3@+ra-s(jvx&ZoIzUz-ntNtNq)AXd^Ky)>9RBla9uaY>(_WPf!5RKpH&u;Bx*fbcGumRscEm&dJyCyR!~J4aA<jC8nrGi|$JA5E%2`Qic;!VAxkoy+EM)LxnH&&WB~KQOnws7&a6s4$9Te{JsAp-<@n=<6sU#y#k=&C|0cCg`l4zJgjDY(!!mA!wb($hMT6}m~t2?51wx3T?nI8nf_!17D~czwU1BTx)y!`tTp|_zcY1Bht$pp#QBpnaM}RdJEH?(PlsdI<_+88I~@sBrqtz5Zajgz!XxA@9`x9Zk$^`2vm_G5msL+U|1&%t|Bw7-wp!&imZR95>F+1l?YOl?79#IYxX$NqpwyojJoLxXzC=cK6kxFSRWWMiDp-515%mm0_QnQSjW{(684n6!SOvAzvuS5cfk45AL@R)ur5CWq6RvlB1;_mV<pd<s6uq!NWZ~m09Y_lND(FiI8Pg5-wp33z#^x#K3snC#Ft=?9eomd^9W?hkbV$Gcdit<!k4JViG**wq9_KU&XJ0cZ9ySm-VI*hhIu$AubJ$$7${8<wg}b47?>Kn?2I6WrYQCUKEm{H7yZuah+iRKuoZoc%4_^%U<A=PT%bO-q^Ni_kz-ix2w5@`Yi&x&wlK8Z}AKgT;$ozVpI0I92y}BIGM)*ORsL|kC(=fnl`zy9GhDSsb3}_1VXy3@tv_VGf6#LsNy4<{VKxDc~%J)tzW4mP0MA(xw-b}Cb(d9)cu0mN5afep`nZ4k#33gGVPTTuGV0M5UGJ6S14PTM|DE9cV%g3u$?U)BfIjV&DV{*DERcnF;jAg~nKHO?Y>h(hj%yUC|CwO_&0GigM_S~n2NHM9IkU1)S7p$R)N48wcqh8}6Rk0h^qEU-3BW5Kg7l=eyw^4MZ9T`y1x~UxXqtmpjlL*U1M|QK|x*0AX@ht-DyA`hzHZiUPqDY=uVr2A(Xl`XZ5PU;}m@Gi#xMD_x$`M-X+WV*NaA2(0vkfd`D29I)GIwCk^O4aupYsvu+R97`_yq>6u*{3KOz6%|EDwu`AwZ{sg@%5`#ZCiJg^wdT)}B((4J&<sl?{DvNTDvT|108*`<F`Mm-p6a6x>xFPBYJCUyw4}r0vf^&}6R+<5URPohNH(uy4gw80eL0l)&eis1;|g2B)nHY&Xm62X20(J_h@_d}0@`6W~b@yZ=Y+i}hDG>APo1z$lA(-p8fdYEMK4AE=t<A68Q|O5wDnwQ*ktB0d`)86Sy-0dn*RquWTLs70d}E@vxfJlSct4i+lr@%m1AY}A12UTg~!D_V>Lxzux>0*aA>Yg+P9%8L0(W#006WKs~ULZiJ!M}@gJFdsSFO613Ub@C{l4v-;se*8X@v(J^x!b{m@eM5m|hrO^ds%q3zwoJom{X`FZ2#kXXQ#9S}?WBThE{FD=Xh{Lz3Y0+;nJnY@p?K?-jS)f(>!|nZ*gwk$Wv<>RsqP9>aT416JplR|X-qydJf0N0_Q`wG0=6DD9LuI2j{EqGE~5u-ps*d};BFf1BEhig%$L(~=a;jv$v~;Z3XAn-X?K?zgB@C+VhZO^Wbk7F0B(+t8j*^D!&Q7x<b1FoT@=Nn>Mm4HIro@L?+MXNR2B>wqjHxXvRAlU9MSu86a`>K<bO!gLA7?z!8$?Vr!x~G?orOoS$AEUM0;)CwcAsSM*T%E_T%0M@aUpQb%L_$Q*GdGce-{fyG0;^*)ldqS4A{dERPz|^G-i1p|~!S{!jXkM^6~Bua5uHiilIQQ?T)&msG(g(CEyxQh-WMk7V_C5Jy?DOCuO2tTONhZT&K7o9>m%M5IB;Uy!I!1GNRjJ~K_H)8KpiLM{+UfE=TQ^+l&=U`;#ZI%#)f-!G*}xPj~veI>XEA0+aU4$`2pE{0l^7mp3PRXConD5AjKTxurPBS@h?F!>AgMr_zXuHdB$HU%!2f+p*mHp4>nL=mfxF^vpnL}GTA!T|I7%fpwWG-|^n2vQbVlDeD+NC*@eDLFQzp>TflpJnRsX*7Uy3N!;y$)SKzkv6KDD>xDBb2m_L)2$%DR&!kre)y&6SK>dQ(g(d2MBG)t&n;p1k{L*-A%b}*!)!^c`E)voQ7kXU-JsaGve_!P?X+cjKTmlHW>&*ARPXVawrGH`lBGI{5Wv>d&xOY4P)I-VSu5`WP(CsSjDb)AcgBO+v&tRAhZCplX}hJo)hBEOuk)$^)xsM1G}Lo)>XJXua9GWsP5H+^Os&UXwfDSag~wi{L78(f?=^FZAhm2@CJ(yY!&2cDHFteUh}`8mNu)29`q!*CdN7kA;|`>=jsiPlUM!EfJeSf(4!SYL)9ttn?)7ejk$Y1BZdvu!!$d`^Pat-Dh+wQC))D|(vr)}1)v3*etH~8;$a+2o3ojo?DH6*MlwQ6sIH^^7*b)to$wlu-JQM{}kp@l#bKpK}+4%9gn1$P|AG!@WPLTD8Is`Eo3NQHDl)hG%H*(C-E>odKu6BCE6SQwBwYs&+3HYbO?GF*^6lP??zTtj|8c-JftVm}Qc?}lL%Y+4*ATCraX$wYx9W$RshW1s6e<L}Ysw`~X_kX$09c-iCX*R&_$PJxih_Npm`P3;$B>Yl3V#MtO{}uRn&ZKRX<M%2FC0`aVOnOxK$gEZD^I&sNtFF9hbq0BRL)cY(wLK1eN7!T<brEEfH3C9Bx{!AQqz}^qL6KofHD5PU&RxI~^k<FWdU5U<!3!b@yfZRgKMb2;Ffi*K6pDWZFL(}kkG#U*Z~4w&gJKw*8uCFYMNMozVhLx*@>HAwvCnBh>9853X(1e44m_45lZpJlI9M%DeG~33GgXhMztV`THigyM&C@Mn1*vKD^nx#&C7XGfKH5q;D;L&uRT4pSR-w)!`N-RMK-Vp8sz$L@A>)IB27dyvw;y>Df*!g=%-+n9b<8C2yHFA2V)UO;rOWT#honI`=cFwW01!}zc{Usk3>(Sjpor-@v1P;*KZ}TM-qh?AwH>L?oTQ$y87tfPFOA=N`T7I*9$+6x0tNkBAwZomW5KFAyK#i~w+mwySGnhf<^g2xpWZ(CBa>iG;0?ZWM~)x{n18q7JM4Jp>Red>zvOZ(EE%JB$vDLuuN!0~xWJL}=C862e0!&pJK2p^tM=ZePmu!Wtdw$xj<ejMcQqD4ytf0I$me+&_=*tTGW)8HF2jpknlGGw66T8)Wi-gdgywl&G>1OblJzdp09b9E!4l42C&JK-TC_e}-6!@jVNV*|#17_|2u(j<wGQ(xC$QJ7a0Zs`CNzCcc77Q1xK4ZTCT~@T$(IQBXg}_<KzHOux8IeJr+1Ej=;|cwN=g7*_VRB(9jf616-ux)Y&m%JcCF>i3b!nC6j?yp`NomxUlU}V<khQrXw5i12Gt^j?cDxrF}7T=IO}`qb(vBRKlY`1pJiq7N4JEk!;MaA#o7kYHyfN+ks{P1za6CuU|5HoX=tRR&Cpnb0>&DVGkvq{!M&xR-)CfN=$EP*&c)SR9&h0YJj}nITB+cvS~~1X$}|_Zfc|jwPa9&p$G&_kh>x^2-r@Vm+Nsc<9!>EoI6W5%l%$YEG=plWEBxOf7aLA-1+n{ye-kM05#po%7(RtxGzru{r_?x<=7f->!5LsQY!2e*ZEag*fF_J!wY%sS19uA8+bPaZ3fCCKi#$Cep@Vw9e@qFfXP!bT5!ze+z9yO)#aP<OYVy=K1YOU)B;6iiH+Cv-4)98u%{0#80a2D>Uqarz7}pKGGUbF@m2@FZZw{XleB_Q+zuR|H39+K-wgM_oUJ#mulNb5^-#Ah!aJ<KPYL)oV!~xzK6C%x}R`qL6(4+=`==t)%|8cq#$p;w1a~^aVZj($8glaZ7CCOJ*pipdnFw{Ki7Sr~fyByu&%Fh)XgeukH#5{a?S8Q8ZMNONYDt8fp1Qv+T%1GK&#pEh_aUiP3oOyty&A#PfkoBGU3L@eE{p|;Ik6)kR!jj0C3OEN6OfSCYFs<3SC;9gm9a&P1HO`%CsxiBqgB>1u%9}bj@IC(2MvsS5Ro;H)QsX)4ZPIFaszs4o&cdxf__sR_o>N&!U}G7Sh{{oaAs-*~S=srl1@ac+P`Ny-*7{1N40WDL=Dmq1vy)Jk8^e_6Mp_KMPg7yyM?$(DT<HlqVw{tL6aZ(%<YV5up5MxTr}|i#&Y=v0gOO=@&O}n>Gh~UUiPr%-Z`J<(wdZ5(R`3J@5D>U}1-~2#_ej|+o2PXc=93Zr!y=aKUdM2Osn&;<!G36X06s`I_8m9@pfVs)#<8DR=yq*t03r>PAv>fS?r=23+rcu<ec&pc$9@wG#`FnMz$pj9Vj6kcCr0@2Qui%l>9^`&t@4teHf<rMJDLV*;VqWCNbljGIC_JJNNAs~HDb6g{7Jt;ypaX_1HGkEbsJ`YCy+iJYQIUPzuqf7JP0VpwaSy1Gv^C?4Ky6(fP}3?nT}I{Y3LZX*r$7Z5)^AN80Y;ytVvSW%kT2GIup(7hD+lTq;Y%Sfr5L9i@V?9tq-LP5G1_jbxpHs#-`O{pF=enYL?#uYjNkg7b|wL+?x`G)5;MVf;G9|?<K@i)My1eNMWQNVLlSnIgl%9*_Cy;(_1-9gGkeTnUuod!-~3H!G}}*Xn7t)<5cq_^F~b%vc{*Niet!l$~@<Te<K|Ch@-AHbRo1miW_%y?;+1`2<Iv4`SZtKjywyd3~;#+l4<qCL%l&N>^oCGsX$K+(ZUJzX}=XpSYtXHzPA6D!|{^Gv$TUZ<8bvGX)beBGqt2QRu&5-Q??t%^Rdg2o7iIVENV8}oHLvEOTfJcJ={Rua|oP*QZQ$_Y#QxX9n<PeV<9WPYL%3YoX}Nt*lyrc@yT5d!)>4zFGtv<&lKh$Xg{vvm@Vs&Q+E~RxrQs~C^njztz24X;ToT(Q<U5tLq%=9iHr*jqD`<6RzCW+vCYA(yI+BcLg|$cEpZ%7+lDMTLFAn72rp=fqh_Jo4uFrvmJ!hGS;uC@_uR4vVD@Zpd4u~E({|+*Mczu7LzzX?<-o%01uhjEK%hW+WM@I^@gbE`q@Z~`ibaO_v-?f>Gq0C-W&j%7zrd44S_peY89E~)^o9L!6J<0;Oi*u#nITe|W@h)@Eq(RU+IzrILKi4Lp0*V^9viA{z;h(bf*qTA0O~<<f$S(z@CX`?0}ELE7C@ay{6_{wFn?Bnm%<ml{?iODSKV_jJ1^mdZN2D?EG|718s3ctgvd5vdkr&i{1UZlft+3N-UNn4jacW?VyAj=DN4!qwD@UzbNC-v5&Dg7Nz;^>xhiy40&A^oiG~6-7S+4Wcn;0<X1=m&kk4x-f|DrT+m09;t&-*ofySfc&XfCi>ftO5zX>|!QY1n`hu}uT_l&EYOVdgvYc54XGm&FQqCj)(MxnKC?Te$hF2#sXEOhZZ^b&c_ZM=h62m{wHcF{4B{~1Ut^>w(p4zZMDN83fqV#3{9O3MzSa>A!jkSrOdhGvloc866eU5E}m;DV@hs>9+XZaM4=P6=DAF9~-9Hsuuk5Fcx88>@3L9W3ljd2EV`_XPE10UQj*g8fHXS~TIUG44-P!Zu1`-9h7vBIVi(9m!)dSeUTl^4EvP7iaKiEPMf%P%O&yM&RMTLc@_X&it_y;czgSFH0L|Egak(>+%e;3Q@Sk4Csy{mJEDWTs>J}T{r`SrEFT$n3jEFQQ+G)M4zZ*!c(CoMqCYJci-BhMB}G|Tn}xFV53?{m!X_y6idT>MD%clsjnQ5B{CIGEi3{kv&*rn#4{T;5sm@Q5fZ_Ysx%S&wgVPHu=OuO-VzEhBRmYi$BtPh0OqjUNU~9}Wz=bc##OQoDl4qv-pdx^ri%78G8{F}M=D1dGRA{u9Gc|p72|YsYFCaj&KY|oN?D=czgXl8b@jzh?jaK!&TpooYf=7)D_9oiEW=_PHEshFL}Ry(65K5An_<d46uJ!Cx}uzz0|suWprv|iq1JSh+Y2WWSxJ@W_^LfRXTv#^G>y{m;c)5z6kS&dHj6|Tl~EI#Blu$DW>wNU0f(aeq;c^T9j*0bv;Rq7($3mqX2OzkX+J&<-Vl*k!h-IOpR<3Y_KP-bfk`T;wrUiOszBWm9dL%n*x8fe!B#FGeW<}@xh$X;;PkRJINj4cw!w%YjqkcEX<sbO<IblQIADhe%yC-}C5+~!jiaK>z$V~AWox{yhACw{e9@tq)mA}+?E&8#)cuNvwKatuk_G`KhmH5a9DmU-=gE<8%l}K+=0P1ATaRXO+?u~)y(JW*vA^Vh{USR~GkuwN6&F%Fm{yY?3`tJ@nZ=?#pxd%6G(eXhnZ=lGvMP?Le-9&<n##PI!WY|6FG)1%k^1kH8Mo@_bx61p%AbK^OKBNTh4fn%M8+$N@3Y###jim96w6`SH;j|QMK3yMqZ}Hl=_x=9Rb9#Z0GdvOpb|H48e=3SE@3V!(<PRP8?D#=CvZQp*zkuVcYZ+{$CL}{0((p&79Ds^XZTOv1JoFYzjXpcZ5;5i2G+ypIY=5zaJx7w`g`!#9I*QGWNWA+aj<@v^<jzYnSbfMJJzNYRCI!KzGwo8e1j;}b}T6u!$ZJgj9j2UD(-lZtA-)hAlUD8f<7`?h^R;631^`hm~5Nqz}>yp<GZ^9zCZ%8aoQ1Zg$whI+^P)Q7~M!bTVx}RksIz~i4*2N8QZpHF8+%UxV!GkX#QU)U!pVRH^k_!SpDM!CQYjzlfYkWz7sJ`cXYxWAcWp!dQWoAR^1fAELnQ1l%*u+SDn0^A?gbQ%hWd;R}kjC(F6y+Xaq?^s3i0J6(w+@R_y>z5tKlU3%)Xt-{~&YKteR>%S-?^><TRBx{gE2M?ush6E5_lrIibl47W}N1Kf#ZJjM%}s~y5n(&E);r`%h~E}_y(L8;+lU$jwO+6`k%!!G0o3Fg9e(=KuNy(slX5+k%gZ$4N8Lwzbe=!HR!s4k>^*fDq$1~;XPF<*G?XnFD1h0B8_bPg%djn5`MU9>ok(~}~xbR>7W7R?q&=XZIo`VbmP1z=8f4g@k3wM3-bSBDk53OOnP6Vem5RUR^f6B0Gx8L9owc%#g<F<*0vszF<r{l^A&UY-Q5H@AL8J^ryh!J2sIdNjzCt^gWg$T`vR#-bj>@Mc-GCx)pK%aPLJjyZ_atWWDb+ZOut6mtS%X=1a_S=B|bPAtz?v{GfP*^tRazSUUDFN%X<ED~ngRErgt=^Q&=n{YPu76nK?X$60;$T%;27<&!OUlp54)oRooipi+#O7)%nX?+jpyxkGJK^^(I7gj7V<{?O8TWXJ5Xl16-+xLtGFSED-7m4dGwrNgTLPN$E2EmAfDs8PzOPrESM|Bb!b)S=<kZ1ZMHWE+_trqBc7xZqJ;jkb&ck%{^As7_dgezln)$JZX*f^%E7r0j}@jP9xGe=Z=s8f2m=m1>TvLYM`@oiSg9f;+-`N~FuU!u)I85|C_M$XG&K9t#?b<H0EBKiLbV{>+J(Napej>#U-AAE)(0lSnL3s6=_(4&uP4~D&r6G#|0`XkKU9ezZ;g!RZZ3$PWZL_tKGYEaPkOU8q7n-Mip4J{XeoHVkmniFNZ1S5==q2J1j^roQ7%ij$$lm_hpn><IEfu8roezws8xG7g!(zRXw{>C1nmUZ?coP}{N^X?tTl61keEhABj$U8X(G^#Jhm2EOyprttoqppK2tpOeElk$=+(0Pf+%vrlZuGxL+CuKt-_;Rj>CvN>aR}QVURd-How)YNB{BLZ=$MK*kmP`Gwtq6;_F~eC-jvXSx$r>#>-N63C$leSFwTo$Om97IW3<VKn7brhwfgeyCr9Qk$x(jL(ifG9DC2%{(EYI4_NHv<o$u;~l$@^k_uq)J|7c?q6PDiBF_vJ^wA|R4h-fctkMi+jro5(GAPk_!vWwR0=V>yc|=xyb5xndTC6C-w4^mBDl>klv)tdg>4lX`Jy_}Jw(x$>$t_zk$z>FNvtkH$>A6+*Y5Ezu>*%%!LDjKh!u<<b;&GYqkd+y_wDC2nQjf8LMsW~Y43#T&%xed#V8#`N5?Q~~?=KaL|63cfhdB{r`=@ZMoBvnNUPyexZxQY#zT{h@U>=iW=GBf)~v^de^g1b5N|?z3keOfTAL77*TL%k}xTRcs$DwU}64=yXM@9YKlgWs>LyOPTOz2gwD`y+?Ua2W3~OSavL8!zCjH>BAs9uZ}5<5%TA{bnFaxoK;dZvr4M-(<sKW%Sql{V~}s`IY+*!xqBe8GvOUNqyeouNj<&;?&c_hj(<x`EkRxRf6DQKD?=?<>?|@s6p)E1GmV=*VIoqeN$gpYlBk*<rd4sL{`ro{HVqww;7Z#fq=oBgAAxc3ac=&1NbQhP)d`*z4*;Dm1hnV1OLQ`mRZ|UUF@#~<g3yD1U(72c`$Wf)w+lJa&<F(!$(J<Ar%lK(fNh=`YjVvQSl^AU&QC3t^HtCz^{I?YG*><JBs;)4F0Xyv=ya{Qs^GKcP+T9<h%97XbtT`u>m9@sWALMBRuanR&k}+Sa9C)B7;`5P5F56YWTLiotqA==n<Y5zUyap|FF;UTC<Bh;D*LtHt48^B_@*|PRwE6~igW&7x)#NE5xk?a1}xz=4fakn`!Ikcqu<EI?48B&CsApkzr!e6dYnkl3E385=%YkiclJgRt1Yb6p6&(rH0HfQd`g<sn#&^(nDQ!VYM#%sLChVbTm9p;w4M4CH)yK;`RU9wY0(3h>Il_iw<X77-8kmd+8uR4nHK&)PNar@+V+R1d%P9pFBs3d!J23Q3tcJr>f;B834y01EuECeqWRQ=M1}CVC_RAa(gXnKX^#Hf_0PI3n)_;oiLvl6dvQe^pydqUzHcjVoN2IbE_22fAzdBHG#Dkyr^ZEBE~3*~+^Ul$f#PO|)eV5fF!)O9npVU4Xf7&p3_3apfO5Mva76t8p5l45pR>SP@{{62tgLtc!LG2+4><$SA{+c$2T<KlYW59{aLNy`z=eG2Qf3!&Xdkf3Y}Uy!c3uGDm#8?)_R$JroNV}HTzW!qdtWL(GI&qj$20!xL^9bD9>*rQZ`+WklU3%N9YbUP|4qJyNm<gBB<GI%tGR{MWZn!oJw#-&UP=dB(}vthlj`h@3XGRWNn=^a*w*2B5)oz&KB6exH44UH%e@1KbDB8gorG=)vg=U+Dd{9$eDJiVfGSV3shE;0IXY)?z&bwGWfJf-4|z&+-QE^_<pAtb@EtN2H{xFs7S8;=y;d?0b;gH0+n*t`Ht4{$Q&k?wD}-4pJy%3Tr>F|-W26%u5sA|4tG*T0O#f5D6=I@-Y1yLa*5Lpop!gfQ?4VJxHBI1EK^`WpTAIWS?JtQyyP*Tn(=8{x)i=4ASk>tgZ+b=F#BStCcuc-A@zii*{5R;XREdVyqNcb&TLxdtY7yq^rCQ)Zm{KxqM^1*K2i7(S|LUHVH|b{|JjMTyI5kdZbF~*x<6>uUWUwe;_EZkv9+IzYN4Ddx6^LciP0g%pEQyEH-0DKh(ZV=H9FiWJESR=#tRU3W>guozh&OTu(m{8nG2~0XtDCkQf^iw>_T}+Z7PokvY__P8h@C|jnt}*PXXj1Oka|qNoax(ooV5S4*$w)VCYJIFkC0BM5KRnNxWBf+Nih$so}KSCvH|K%fiZ5o-&kBH#CF1V3YEWQ4{RoXs9~!?%Bq<&f^8;c*OG9UsJ=$^G`dvuGC($}+=1RoKG4;IEliU@v`Q8GBGUNKm5+lfeKZL$=UN8K*mDdv#2klcY2ZnNlr9f3@GRVy#2{K0hnTExVJ$UuYrmDrvK83d9x(`zx=VDb{i_P&ltzzdMJgzvZ)CevQ|_f9ALeCenPlVij`jr-FcIr)y&C66-=pw~??zu1IlB*HeT)6xW96uh|C_(Vf&2lBi8wFckpno#0sKCv9!pZh5(Tc>W6G=|SfLyRiKA<-safaLEbUOLJLPWVQqB)tJ3Q|$nLyBNo<G#7<nGPOXO17l2Fktt_@qn0-VC@xbl))42qu9Ts9HqYy3?y{u}xf%tUw~Qo0?FK14MC1PFTMM6^E7$OjQ(?c6fX8&N*JP>X1KU6DaPQ&gV6`97>$jy-(X>tzZR$omRhclEBS=VUgEHJ6b}`(}Zl*6xID(zLEV8TCI;__A6M2WExJ0(UAd|HG%Zg)&q?e{!vdYp9Q0`Kg#j5Q+VQo(L_v@p$JiM`7S<fyco!tDwX!*0uvC`Iz<a4ALL*rUZ-Fc0NzQ&o<9j2g<g!t0$gzfT5oaZ^?Ys6<->5l(Dh!E8V}|PCBA0x0zUXloSH}Ma6`yGG~R`9Tez)X(NTyiiA4$c-1hYJD)58Qs==fLBegOP<_oNuQOW<~$MM%V6Jhdsxq2pDr|S!@zBJV0O3cOxJv{`t`<ZrCj8$<grR?@HYpa!>0es{d%S>o)@j0w~(MOl|5QFue3v0qB1!8tb$q@>LN~uf#5U?9gl5kF|>athC^fasa=`k9fBQ&z0!tg%u?ZlshcWQ#C`DB~5$}c>46S}`E^h!V#aiSTp!FQ?@QgF`pa$eH*Xh!$Zdi!K8*)?e=m>NX087DmrWURvFu@^>Nfrh}-M@Y#u{p4hkEX%1DT8(fZrU2dS$pt>DX<Ve?>r6bZZ@EmmMGf{)#fN5c#~m7^3se&WT{o5~#lW^)4KFe}3+s+B-YHAa&Mt<F#QjpGH&Nm9Ykd?N@wJ6)-MPr)CSzzpTt!b?gV>UlZ53$!Iz-`TtHY1S`b%IV456j4z*cHRs*|RtcHr8jCTClFgi#P@sFg_-jXg`yoxAbk33+Y6g3Omx14}r~6Cba=h=qa1keh?S3aig5@VX9P?j2AO>jy*0AZPSz^71H_e`yDdC6W_V&1$%j%KaeNLlh#=XG98*G-H3j5d02id=UX*G&%5w;$-f6`WvSL65KUyYooj1P|(#r>2=!lNofhXfUN$|>>9t)C3zx-k-l?^sZncyUy(sO#Mm4Z(spIe?`F|YM<N1x-zwz^U>X#^vhIACZy~Z4!sY^96bBd1O!+dZ&n*_h@4U)D6lOSJHh%q{4n%?%x@PJEBN;_mIcI|U>*pb|IFdJz3Q2u-9Pva-!i#`-aS-@}7a>}i2>@7gNTT>vBe@SW&}<GXqs`bj74_(!yx`qLkeusnB0&M!%K%LoLuSKUJjbV4zK&M7T_~U=dD}sA14T*iXO(JudLXzgT4f#_69>4t1mXqg&0&B-T+64=@RE23ltp_Vwtctc3}$1w%GinET<`(4LrJr!l^3q>$2OwRVB8;F6I)+wrGo({ClBPGG3g68dr30?8p>#$i~zMQ3hRDtd-vgVbh~9?m<qr-;T{aDO^algo|sLT@N3OagT0}Vse5{G3*Z4g5W>Lh#_)v}JC##maSJD5DIyz<V!b4@7i#hl8$!g(jERUooLpxe?ET>ivbzBAtoF-@eAje!wRq<eZ@M6~=B!O?uI)b<lsNNx1~SqLuIO%eKUu_PV;7C)Ym_V$*1_3r74^1c=sNtt=yu%a`))_PtJglOl7A>r_FrPZ0oE`n4SjWcq_bnK!<%mR5AqIbl98E-mT<4zq=6`J2vY2_BTl%;lv%%GFs6;<tqS`@$|gAgV_Zg$VUk3F<HhJe@fwnF{Z4YcU<Qirn6(I+wO-LR<Y*`>`2>+stZ1zTKKKv}thv@o*{bs6<3{f<y*xDBqgOC%w$n~OmiVYm7uk>SPAhHDD7$BqZ|)bFGoOS&{wfFxGAA_v9_`iZ>pk^KEk&HRdHswhgw%pr#P<!Bc|F=JX#o<MMTgVDqoqc2$&<lAuC{F;0a{|S{uYswIN-JiU&gl?rcMVTQUH(r;%d?>z#v-U&I;z7y=dh-{@S*(+&^w*pKd2U&0ZR6>A(RE?El)wOX1|2T_<!J9++ky_|FcWoX{4`?*$tHJ6~Clf5XKUvJ5eeG5Bz)_>!5gbAo>h)XcMb(13UTvKia4HJ}-5neYmtx1}p9!2lYY@fJxua}*9#H#LJkHqV!22)jTdKR_5rK%@!)MK0PQ6@oy#DF8(E8f)Dxu>!2^?5DNhOC2C^?oB_4M|dj7&zI2>P+?d9Xq6C}5;kd^9U)Y@Eq1P2oKGH$U4V*a2Wd&g&7ny+#Jy9>P0*d<WW2;My;9b{ziXv7MQ4l)?-6}Rp8(fwS5fJ$cmdAq*Mq5CTP4m^`e@m3+FX>frR=W01f(baa5e!kC%^DB@LC!Lz~`01@V%T6*b3)a=6Ks$0?kci(2HlQpcJ^A+ql+;2*}>&i?HG(a0l8Y%`^S-cSWtcqJ?v~m;P?AI&@*T%ju&@<VW^2uxK2fN%IQouUp!HK+7&^uw`B>$1MqXCr(qk6nd*#$i&u^U<Xa3Mx3XpiOpngQmo-U9V9PvkC&_i38N?gK64l(3{d)c>>A|7wBY*qCJo*60AT0E+pN!1UCJ$LiW^{O+N!e(tY*nBN406)Po%R3*LqvCez`Ho;$!$7VaPc(ga`%rfQxj}>{@c!!BECYXsw<jY$+s*&7;>K^7a2cUqoac864$=UhLO|@c$9+hB@Xxy^H5{sq8D9J?<}?vRBcz{S%H%Y8n<np~ks^GBef#_n7~BfXSL%@)YeXc{y0sug_;_vIpUT88`THTF#QI^ZI63<SZ_^yu>t9pM^WO9}fLXr_GL84kUaL_pAvziz3VPZy~oVRP!hW+2{DcpeOS8q}iKFZin5vaDT}HiKek`Bo3Ms3%+cPUmX+f^PcvW0Mve&%WmnhjlZ1lx^}pzbx@q?-%D3Y7%W6~VhUzO1Kn<|`CHmnC)JAuEWb6thn^4<P=9=YS6RO-Md<d7{7yon{h4Hxf0F9QsdW#^dt>PeQv79Y#u)iLngg0(6sI^4YrLp94wPZz^f-=>!7n7GJhO?$*5+FpRF$KPuavTr8TO#aP-X%4EtFKzDSOvfwy`B84cJ~=(5w2Sk`IV`bW}kjP^z>61)*L@T<Dl4E2)B!R3>X>q$xM24bn>^UR~FC*JA@|&BRr(iAql+YGho;=IFRr!zK_0AVE7x^Jt3PSQeuulQ^!j<-tfRY!B!~S*9}y5{O?!S4hhgV}>Cvq!ER$_(UWJ4B;Typs!oLWTm8Rgduso4avG1GpL4H+Bhf`hG^L;0M)qxO*r97lma=e!(=mcPrEsKZxNu;;SdNsmsI8nCR!Bzs;cdh5#otC<WJ=<H_UR;kx&PmZPQZM>3(CqjiQ(ok+)j00Z9I6aSg;lvYD#@`@Bykf~&{GGS4&}gBt13ZnNV^C31K!Zx_=PA;2cB95m~K;!M|xDQmjk)G>X_f{ES-TUh#a3i2JdjZ0vuVegx?{G`rarx4HK;1(<|j;V$m46>I@z}5P5^{NNOCShmbuAt=ts)=X}uN=MrqU$mAXNFphH3zjV1Cv!GPBQ`Uod3>ER66+#ZHW4yen8}b<ANIdkTE!A@1{-ylaJ54b;Ce}O%b@~YLu45!hr$^&mjMp2|{vwJ&Li0PCMDU1JVa=j>%`e5zmg)fEa;DhepvhUn61ZtOQ&|;+VIJU3;dk=j;qA8F#18=fx`3p&#X<=2J4DjLTVM(;$~|i=j=e+~<CxGS72?q{Ia9Rw+P8nZ6^48@om~*PPm1tFM^-fUX$^2mB!wYx{d0Y?+Nvu~VsAkSAWpxL&C)+%CGSPRi%cr(EEJg(b(|-2jxyLB>@K!&rj|2WSskA^fv=V)a`a2<0L#5(`m#yoIc6>b1V+ql2L9djfK5o{r&$n-wVdr<j*h2?f7eIId4iUQ=?kdXMz9{MD={MF0h<faKy=)Nv{N0uCx@KotjHSVHn)G`$Rs|J?@7D~B|EAWCEI1#2m5DbuybA&9QF%RXc+`FogcFvzkI+wo&n3#woLC{u##7$9AIfORtWawx!kPeQCY+Tk#fK!I~sv%5E0iqGs)pM!)1^DElui3>L{P3@e^TqTQ#b29T3o^WYSlYRqaes54cMU*68(p0=e4(8oKkFLU3=63gn-I`&Nh)&~uqFmDHE53BcZ}w5yt~zO6l1d$si@C7h<CTzt&)T{|5O?S!)Y{gr?NjARtai}-v!908R(@%s{jhC#MFICYaavZt@lB!&-MyQO=q5OPC@+C%vlNLdm#2g=*~2zo)$I&5WhV5cX+hE<G0ylcvVBG`$j3p77tG*}dB*TlG0TRj5_P+PAuOlr0mTZFYJ!u5v9*|HRqg8zjX|?#szJ;yUWOHmz$<2fyld%o^1uSlqjkji1gt3BDR+j=-lN)nOEzeCp}?G&7bbqN`>4sAR;F2<jR~!v$u+=W=&rLk;5x3`K$%+Hi$#y+ixj6B$J(8$L0fJDcae4a((G3-Mxl=GawOyG?pyOAG=bG&@)&svNat8BW3-16ez276tp}#RhF>~{s%ogicV*B}gA?8cCnP23<#c8M)HyI1+6zv>--7aNV>933TNk3t%>*>)6o8Gs!dywi(y#g9IQM0Cw_(7-`{NwSVS=tKG;=?$)_Ikvp%Gh^*$mR1g>xWktc})`Af*nTbn=qYeceoH?u@8u%K}Fn*d8_lLX;Z3RutBwaJi{XZ4M5JV7F80X~vYa9cwP8jH!txS&L>^>$n2{yCYUT(fm0Cu1Eq#jO@S~UpsF=ztCi7SI>LVHPLrxxr93pToTR@eZL%abjVu;2}^sgWS{STLR@{-bAP)h_@v|IL-kqDaK|q90bG;vh<vzIobeQu%s}Lggx;OaUr(dJhXWbn#EtwTrl<4+NE0x>*@l?;MjQ<n#?=$3tONzvHavvnXjJd71F(_%2-5F%2D&U`)Tzl3-9vR?gyS;c?7XWa#!$^%*(35orV1zP;F@A0YODV(L}WFz3%S0->@ig-&19Y4vcXzGn{dJ<X;YRmcKLd}(*r9+&rOf06bv%a^7nF&>f>C}Q7#UqyzDCFXYYxZGObagmM!<m(yo!58(pDIJDzo<6Z#3vK77cER|j!tRmi%M>s!RjC;`T4!&?4%H(W)MEsbnCW}T%)T!}R=u{CS&&I3eV<xxexpmwvrEGYj?3gzlHXibR^xVU&D0JP>W-aN!0VFsyAFRAS583+#%bX@{uA2hcig|*;=CivOjLem=7tUzz}xB$ld?orh*6}-6QC8I5o8@diT%es;bbFevzbI{Fiee7Y#4<BUnw;F(-Z_$INj=Tiay?GSvofHV+664ose9AB)3Ky8z4(%CW=Msp~N_PF77cVWTDwSgj2$wA&`8r2+a?ym}z0nd*z(iohp8T2IAP+u=@Iyo)Lxnl?eYTgTA%grWpCCInQ}lki;#!dI_C2+etO82Dgg*gJa)>bi>z=#n;Phy~s;s$R6>`)>Cn*+OxB?5sVli_r))|F{<JcguT1VW~<&<8B)?(5jjVyZE;y}nB31&0&tHphgC6WvU1p+v*8!Ucdd#5qr4V;iCt0G*hVTMD~FH0i-9o<8md`!NJ-4EfNdaf;mRri9Gp2Jy7))c-$yJ8TJSD(3@Mwi`2;qX7z^iMXpgVX8*Z;gUM_v`Be`KgI<{83~zu56uVgDWpYN+DY@pyHPY1kgG1yZbKel(2wX4#I4wrXy#?eR$X{63Yg!Gd-66BTX;@phYqc#4s*6Fj?zNG|i2QVT{njf{g?V?Dnb(Ao2;%B~Or*5w`U9IxNWBN~7R)J_)3Xv3HC=Rj^&(g>dK<?uE`pcMm2VPTHal2lommj=~d%l0ExEMA}TOs}hG!q*QXJ^MZBrOG)t(jMi?$Y$#VjAzM<_1uRhbZTNJLzcv<{p`}Bl<6-Gr+zk7u$R%5V3jS17A9H$j(qGPU18Y_wJQR|&OpUxf6SkAuOUb37EIiGUU((~0D_lW>{U_tL{DJqM_DQvC!~MK^JRTrxzH0%D`=m2TRtSrT7Qk1DaIC&3;Dd7+I=@Ak#;il$Ry@JA^+}Yeojb?Wz!CMZ7{E?lLP+QUz);@_cg^N<{|NYaQFT2bOBkd8n&7CIPtGMP*sfohWBtbA9XxXcDqyKTM!-&rs0}C}MnZrB1I8)AhUtW9s1z;+*cbopCqIDx4dN9=Ga88JI4)dY|7}|Yh~3v^cW>G$sU=B7luhkyilQjc6dee-1H1z$1pXi4dw)lZJA9W9x2ZdfKmF%(>^Uj3bm=Uq$D)zay(5GU{)<eZgs~&Dg#Q0@#*aJcr0~7i^7;MS*B@E>v#*>`zWdK8+xclrrv5x%SLlS>v}wEf=$o)zbbs96+b^Y@+fqIb*@tq<_xeRBeQG!%)#tyve=+*&OFC}%pkW=pq3A&XA%7lc|Lf--q&{8Ot{;)a1bq&jzWM&>qmhgf#(&TG&6d?;v1;8~NgGi?Kpbf!Z6j?X4y1u-Y<x2H;=Hy#LL+(+QIas8aN1_Ai~4Ga$+=cPKsun$a~$Plx?Wz8#izr>7527F=4#ewgJNTM83@Sd0|HU4@-Vol3PM>mN;scelIG53kG{OMhH$BVF!q|%8k9^VjQNApO(HPK+cD^(Kp@aXHIGl~-%^d{t5a89?XD%8s-Ed4=z4nR&3*b*^(3p-U}ecft8FVgIw*0=Y^K_1pZB^{+vIW17^|h)#H@Wxv65atCe;MwQF$g)x*_q$o?LsyE2A>53<Tn37<D)LNi6uB#4_q<v<0k2T(KeM5d;VjR;T%I^ehxoL9A6lFjIc7TGok9vKF%k%lc-yos10F5!Sb)!&<v;a?+xkNQ}9J8xo_MRF~59wzFEhwW9f~rTBc;l<yE|ziO0SiHi2d27}z|)SUb};@>5{s@B`WoDq7TJgUTp<Q|}igYqoLRDrnK{-ueXiY>V=O-7rjY2ul#u@2R;%A#7<B5wI@$byCbBevOM@v&qHLbuJLTGWs2{$NSW6~xu!(X2+bN`0zNjG0VkPMM5T*Hp2rq)KhY#@4o%UCQOc8@j9&v8#Bq&w0Dv)JbC|m57G1a7-{AlB<_%Z<aTXT9A+pb%0bM6iU^>vO+-Bda5X$lqgblH!0C4t%^UfplGgkbx2fmN&9>{E+Lmo4RHxwqRZvNT#|f*u3gY|wN^Qakk;H)gVVlVIk8Zi`#?nP;s{9|sFl@5&Zsoib-7;lk-0jRvB#q35fRe#vTBS`t%IvqvjAbxx%4qX#4Yp-;t6SOJGjVgR8VCgTS1mJ5NJcHo{taCGH2Y<{92baMr)QbY;J17C3Lwk#*xT&ok){ZTheV)HTYb$t-}V6T`vySe4`BuQERWC&3<l)PZ&=o8*@JijT4Y0>2^-S!Ft-$C+_d639IH~|4vGpN0xY3yYACD)eS;AiIqi|P)=yXuUUB9_WS7CD+znVYGcWdB~z=UN%o8#`7xY0jO`|#5kEDbd^td#?EaR(o3v^3H=NL^D0;y2W-SuCp?uW^X7>WP+jk>;D!t`*e7N!X`;X1U?&SAhNk5SUu=EJbT1MpUzpec=g8wJFn$T`&Kl?p^@b&(8^<i+fkc7SsU;n#YO67XB@ck{vx}hSPAi5A)h&n`3#38c%_M<QK4$Vf2id2&kF5US|zH4T$CBv-j)(p~oY+5tSW*39WkT95wHO7op*b586NzlN6BZKDH$Fmx0h6)xQOgxki9aK<MOiVnG*bfv>&eyRdXz)N-HHk6x*AnLGJ<+%ad$yC@ZES5?4B1nhBx-`W&%x&^fzVAPZ5!K|AEi4;-TkARsMoN*^9bo&hGW34UX-Ya4R=(GGg1(VO-K=~+K?j3BH8H4hQnBJQ70QvsvDI>S`AS{gs7E7RYsfq={Y%F4N)mDrjUTpm6AFY5;_?2qSl^xqD<~2CQVi~LCL-+UrKvdTPVbFtrY7612Rn)+f`DcFk)92u=zyQsbz4hE-8%XRGT_gV>cBJo0{S6YF}Okm!W{{Tn3Xtsl-UjZ|&!F+nL_<j<TZq;lOQ(YUaa5E-YZk$jD%psUzqzEHSd};n88wj_=yjx6|!+_=7)t<Ac;0bPed!bJTy3EQ<5-bF}qn8CW58(|goW|Im?*8nLMq|4S3+7F>YnNNT5g*wA9Q)TTqHtWYTWlW$*2N8fxbn?|P3J$3IF8&WqVj4nRs{WwBLC%<oxP`-OWf9f1Z4db)BA&yuR`E&MW$vmGSe5X;q-2Ru7&hF_;A(j08vx5KAoiaWdV>hL!pdlooKZVeHZltnfWC%G*|9uihe*PyVE>JYc$Z!@M@Wmb;4&yPbpma6*I7-CgT!eA4>FUD=%>Jw*?q8&-$Jy>LX=IAwt92AS*hq#@$Wp4Lv#ruuaM59*K}N>zg$lzZ6DDXROl&wTRBHuMsa3;50RjjJ2bl`U0Z5H#5gE3YN?9ab>t>_|*{S&wvz!>tE3=vh18_iHgr*iSSb)){befB<CY;+&CG{9Vo|~w~=>7asdH%c~gp))5s{836-1mCUx0QDU_wqCBR4BhGI}Q0cezbIi?;CoLQI9b6@Krw{gzr)3u3yDaLLH~uNF?$WCc(mkamM)U%rA0BuD54MK7Af*L+IX5Z-3_<Y6$nqIiqYyKelXt4yW9HPMhKLa5^TH3!TpAxbQ`e?H@h*JLP^jW2F6FY>rcUcbYoyzsYm^@$=)zGDZpM3=KNsJi;~<!dmDxyKH~@&s_&wxJ{pP$aDFz{E$$ycLnX<Rmd&DMz0pm@-CEgB#0nvh@uJ%5*#KX3Ze`Xvo@W1!(Fq0M)VMY$$M)c&?aJ=3rz%@`dB4Qrv@iQhD`*+L~~DI(kK%YUqPotMe~Hegue=(FWtm5Q4j!Y6<YG)amQ+)#a7pa(V&wxy3V3aWi9fkNSA})JS^So|E}8V$6`1ZT!3H{b&ju!PPGop@c*O6Q$`Zw=`b1uI!Htgq6n}E6d(dtfB_rnfcFJOfyl>Vz}#>$_~_9!ORW|Rn|gMqGpEQx7_l7aK%@cS{esqbPOWOOk|HVw447MkVhX4q4cny<wGErT=!nkv+{Wb0TH-cX!_X=oyH?YXz!erIT$uPEfQCUw!+*gsCTO6bfkH&YMlcBAL2asPNFI!Y=7L$L67{(xpAY4^JXf7`_(;?S$410wB?;-FHwgPZmbBS_zNq1QXZF_i(YMkmNRJw&?ZIv6m8604(-(oZJGc0h#@6KQSUpP<2bL~9PTEW>ZW77}&W|l?%UXOgc5}=a0V1jE&QU7|NUe-@q)3!kIn^c*X|@FyyZd@}<7gWZ|4~Mb`B)R$M2j2%0c}IOA1o6M2tZ>9mc4wSM4QP_QShj6TpgJ0sAPz?L!%-=w3f$$CNP4J%mzlVfs?UtG)s@n#{;q=Uoaq+#wBw}kRXAA3g<)RqjFgnJ~T%Km`tT(f{SH=lc6wx0d$DaEL+3I`gAPn{hEy*0E7>R2ogN#@bKVpcrccw`Fvn9d@>loQqfFMVT0wuymiT7C>o6l85#`^jn~0};5u`5R5+01qtT&sqXCb_lcDh0?Jt0bxiAypd)RQnK}Ny?Wh{?&fOt5WP35XA%)|r_tAn{%910RH&PU^Y_{daTEFPH5rh<eD=~m{VaKXZZh@!$ng##2HH)Tr)lR^1(a6s0jf=dU;CPV44GM7pP>*8FN1vB-)TrwLPoDYX(LS<vAAj-@JL&#xyR4$kgj%8!fQ31kacwi_GKpWRCE6TArU<H)-o?9v)&J~r*CK9<w1R&T3A7BcKsCAf#C@7?e-FrkVq{FN@cJ6DS`!%}*{_V09`KuVcfvfw`0EFi*hkQ@KeQv+F+!(`njNdo%A2+_1Jzs=31hTt9I5~Q!IMvKTl#uH~aYxBuP-Awc;%^_^nE*NEbMJ5YdYRu!xZX7O+xYGNBApfG*!v&<Nh}oINOea|yYrO2H2Ow-<+Q;3h{qUrI%^WI=U3W{u+Vksl=AUV2<ybMO{r(8(|o7uhl)mvOm^(|;&cu}gAskc^s;`oCIb-$9PpmY_u1YLJ~;m^lyEW_W0boUE!(O4cThk!j7VV4SQ9hK=P$F-Q189S7aL8KNEi#QEHtJ@0sF~Kl++$cn$Wcx7GY!w>Ep*!KKGmO!8f0~qzt>~_QGyeSL&j2FgOmhIIIK`Ast1nfk1UaW4DWLGhvgOp;oQZ?1rPsaHLG;F%~WFdURavE!@Xs6{p7gj{*z1?Al1My+YJYwm~PiNgHXA)=~t#;MNk7VbOdz1TaZxz#2b<6bhqIy1f~s&wYIG^|vRf`+qFst{jmEegAsy{DxtXNW|^zntIiV)VhYKAr`Z8dgqcSwtJHLc^AE<3StwVEPAt6ov3{g`V^a5e@+4dwWeltlTYgk<dK}jRV+3G5E^%H(n41~m^X};&oY=MUDVp*_U;G9Uq$U#ti{<9gU#9`wFaSLYII#myR~ZX-FA?YajMFzwvNMz9wn{%EV!sFK%ezEo}5c(D|V;0?VMls`=oz;Z1T08%&rT%=nh8rleb;F+4dvt7U90RQF^pyLvTKRQqE?EQZ9q>z2mU9?czk!9nPjm2AO?oJlOur80k7-3Z7tDRn~*#c85;(>+Z+y?EpfD4K9bXoC>tnLj@H?m`!9Gh!0JQ?H+A4n&xohWl>P-qikarQKxp)IxD-=Y0x`t>u#-8qS!}Q%7yU?wYCsy{7LyZY?GAoArn~&7FBkk*4+zxp=lgWXj!B-tFpS#TazZ6%B!)lT*5<d=cH2G9!{-&Yf`H$Sc8<B8z^dNdq}x!)Vg(mu`MQk9N*NW&C;2%NYqN=Soj>1s0EpDq^*@?qACTHCosy5MrNwjk}?wnNgFgU76o=!wW^*v@hr=@Fun#S&BDVE!;vaO*=<shNS@7HOV!D8wo0OuCdyi?dXB@1M4aPjqEB3%IEusJxOO>dlB&s9iNyQhWcfxi+fB`?YFLs+l5Aq7KPpJ(sYEepVjCi=#X@OAv)D<85Q$e}%3wJ5lBVhk*{gjh5vvL<gOt0v7{`oiS87AdZGM%cjWji+iMYfn5`&a4l7|L{%p_3^N>oNVit8kG1nk%vQ<bU9n#OLuSXkq@%XYA~m<$H<{HF7@e0~Ze&q=-IM@k{2@AGHV^)RE1-tF+kIUj6FW3$KZiO3QDOE_;V91Z06h+-l_>7Xgz_mlYd^EI4!ehL_2d=FmY=_dlWvQomw?J`?wWR{XH+@`wCW@;$Yta`a{?jv&{v6nGQ>9Xnc4yi1J01q^P)#*P9f4Y`)W{}{3A^MH;O&K3X>4AMuqf392WppmP-=iL*Gw#?fVRZbwYS^6bH`=l_s08@<H4^~<005Iv02m-96A8rOXgHi^QJCom<Y7pY3lL@WSScb;Asxg*kT5`GWB>>N43Gdnk<r(CdYiB2=@dG?>cUMvi~CX-LIh6&4U!g98f>U!F#@{k<0z@{Nrd!S%@di@P~>L;umYS?Hh>-b8!w?ql779kd@eTki1#iO`+0j;TN@8~D*89=Q2*v9j6XltWRUM{LG&@(amric2!M?llT5mJX^+8vzgi1FB!oChb%;1uq|dAVP#ONN#w7sFQg!le?(7cKUZrbzX<K5>Le&c~J~8osnkUzG7~BDljPS=!6D6IF3m3piE_m)OD1jigfp4dtn-qE&$eaqSsdA!>WuA(dt}Tr6{a*|I4I0mC5wQL8Cm|g<o1?kyEfgP!Vc9P0OCc~bQH%`C91Lr#E3^^qr%i()grOD;f|YtpuhCDO>Ue>XWUkoz_!T)0QbHv;vogif;PBqTe5veF#J@vgY5|dW1;jXj5)IC4w-hjxjrZyp6*NR>Mr^mHvL{0%(8dvXBq6YrEe1^49YA2`5)*Gt(-3}%2Nf=7=`+|p8A$0F#C)TKYELfC_Z#Qe$C*kxX(bd`+IB0SgdmX;3hJr`oL}s~@cS*8{IHNtT?~U1nizxTgEO_d6{Nb(D6=u)zUxosbuJfN<j+*yCwL|NAr(pM{Ar|S&QMzI+pXVIuu7iLoD<2m8I_LnNK12FJi@|W1Vj6?)9*305Pw=OpG2wZKMRha^@pwSBj{Kl&qxv`TLnTiO-O-!622Mz{AyJ$Q{IshP46%W$`}7cyvEmPyD-JNp&aq}y-hro+01^n{wmRDc=RnO^Bf8~)k6VTe@al$y*~$6R<#;PU5MI$uYWL<fHk?%IyVKxoSPN(T-nwb`y&8sToteJ#D>=`;@(p+)axKg*COo1Xs{U^jv5BU2DiM{K}cw}-)+igb0X?0pd?#sDxv09+HKY;+yG(DmOCG`*RPN`rOg*MYFv21?lrlP?zF=XK(2%TUh86MY@pw&j|oZzQD9=B+1e9k6d_u3@3iZPwIP!`etfa}ehvosaG$;}vt+pQJFFT*jL3#LTe<7Me7In^U7y><jr{|=xP3gOjTVpWPU5#=kKg%#=(IbkwU%0paWBs??yb7pYQqqMtjE2vvv!@Co5b6yPnR6666+}Xzo@^2+!MJJ2eHc7?%EUbMq@695n2BwV&{!Ciorxer~l+^c0&Bo7#oAjS_;diqy3QoxsS8=Hxs|qI<>H_V&xB*P%8%A0ZKPJKfkl{sBK_Z4(J0q6TNBHuBA+hi^ZfX2BDJDf7A9!={Bhu{W_>1_qbv}e<~#%p2*aGJiVWednxO&p^aQNHwu0K_SBK@ZF-+5Z`GDy_oTU=mCzGx_pSSkM@`T)gmZ98`yM&yQZ!G4(u;UcP?&gC3F?lx0kqUc#h{4RcpiC1u+DL@ab*uXjCH!PhCQCmzN=n?K{0(E8U#j%qM7ix@`9kBa07$Im7I_e6s5@RzS_`q?fe7iWWwwVaI?eJJsC$+94~bCevz6U2EuK;$<}7e*Yz$rscJyyF39Y&<AMv#bpK3IhnABR=!6#9qB=fMXtszz6P-NlUsB!>khkA(>Mi-l=llMQALL2peb81+S3<To>tN@+M8)<%`nEVM?iQ0IY`hou+SO}f9$MEZd^o(;MKJMN4ya=og|%EpZEP{W>Ez*(B|xS%$t<h#sWCzoa0#_b4ThO6=?=#Kt#Z=Q#4EmUK}(|d6m4pf#`x@%YMx(A*=21&&B~4fKr$~NF*ycLXs|T_LoxVz2S~zmyUFqy;T9BpK=b?Ff-(kdpW<&?(a>ihwe9|Y+@Q>ycv!&x&qX>am~Ts`oYC)q)Uj4F#JeU<JhCAzkr1UiBzU-)*8mN1G|LiJIylGEL4H{W+I2=_7-Qq3?Z@(&yy*erf=wjAyou%o^qOT?@5R(V|HjhJ#hzberbV4tqeAV7KT3m~ls))<^RWUJ9vMc!hCQ2*fWEM+7O(2*Jj<zKW%iX=Aw24>&9;N;SqFj9m1aFFJ#H))PTO9*X*^CXzx8NEi`pm1^kbW41yE1zQkZQPw=h6^_cszsaGPJlU0De9K@r2ZnYlezrsI;*m2bsiT6OZXPS|hhbk4<w@!|hk=+yYNR=n5Dv2UxLi9lE$tXwIJ@dDss-&=67J<v@e(m#&u^l%}Cgf%2br{^(JirS22q%vwO!820X2GdBbi9s4$m5>IjgEvwwCrjBs_%Wn7X^2bqDBU;4i<G~^()g_@L$mxywGEKe3kq2WG;Iy6XM5n5H>^GTFg-fQSp<a+U7kQYQ>2;WRGTAP0_$EHH4{)Va4p7A5e14QM4E|`0Vj5@%S(1hG+SaDr9SB=wH@n5C}w4=q<RiV#L?QA5el9?PnM>>&up`aZaN-4!fJ9FJp&w1splRKl+uw-J8SuBPbqZrarCBGj}*AGvqP-BaJuw}{L=?kgRo>5+YdA&^L461WqyFxEF}3*=cwh(;3t)%z2Zm*{i8??bciZ;iFo?NlfcmX$Y*?IjVQ(1dLntOe<eJ<>x9fi+4q+|kv8-ljGF+bjo%XhWA2gH%~KH2X4}RB3!-C~-<Bq+%Clt@v?4^)&R8ni)@+Czi+vzzc}bdj#eEnfpL<hQNpriaUpTfhUc_Kau3ZZyZFg$p<ajSHHfU>A@#m7)NF&X=NgD)00CLL1bISZ~;_*?$)A6$iVC7G#k7S;S54Iq@q5DfRp1W#u;&E1<nN-`J_!~#0uX951eH+o}7yg@IBV?U(H(KbZ9rDm$a8`!ws7>!(xIrassJs}O^7l+<#YA21(w#PAHR?x5wXV;_t|pWnD?ACVLlVo<m$8>};|exXkpzXiSAKW$EgUyVm7xRhY!8=o5Xr-P83UQez;r2+tW9ndAXY0A5<lgI`eN%rj`>X784d}b%{<8z&h2)$o)^-w5G!mY;U=(Fz-Scnv_+75=$MAM?4-oIa?g-cAXYEL;mGjn?s4i<&z2HELUZgG*i!F2B5?bz&9LMZbgq@SVd4=Q!y3a?_TDn&1p~IANN70sPg#-Mvhr3KjER&KnCE$Lc%aE=pVJO6+yz{eo`^B37Lv`GA?ky>Ox^|#fqB|)x>R6(r8oul3$oM@>K(dWCp-)yqhM8iU7q?vbCufr1KUzA-SFnAJ&)o0mu9nbN_!^4$D>Y$)81<-2Rh^SF|~y+G`esL(tpB#1W)l%oTqBb9?9mv8@!I>MDts4$NW+4(K65499<l;k874#SD3JVnVwxta!DM-`|@_);hS6-6xj%g#MwNHoy+jcCZSk1NApmQG^y9K6Y=|h0hdz5rA7r)R`IsiIvNBGW^30%sR%$9^Q{R;Ndr1l{twC5<W8!_tE@n+p^AwlStQ5U<OYN?w<+oUaY_GR><N*ZkjxV@iV_|IgeOG0lPNo6I|M1p!4h_O4lCRbsu!(y2^8FuIBM~+T2(H=uWFQxG^$(54)?=H>q$O$WPhB|H~u}s%Y2md9pOQAfVlz8#xf2GN8$29N$AUZQ3;kS5@Vi@q9?YjOYEZ!co^~tKaQy_i8a=kc4TVE(QT!`XF@kaG|SvK7r~4sFoeq?$hGZ4kAZW?78)_zCCyAb6ZNwtYRZGkOGchjg=L>6IaTzF8kWGWlc}A$&IdQ7)NBW*ngGDni!5=De(YBd$nob3B7<jjULLwWpj=A;4+;|~PJN#Edm?&@AzF5T_!lmL=DWY;!v#%lhyw$Xz!2c5vHIvQ!Yl4|@D04uW(ECw#RW;^Cwr}G=Qb&Z-@dgLo-Es9J64o<sHnOUgSN%iXu3=!`1Arx^1Rn)346)~^9P>{D4XXRZOeKj&zS0J---+jEn|CQLqbGWKo1LVzbaQCU^$$DiXKNyVOToV69w{q)Sek37=Fgtq063Lp;Q@~tHKG{l}CV%^hBioF(r?#xozg88`X-Wu2H9ARO8^^neM$<lwBk#`N<+CWiJKT!XiS{BsN}8{zmb{If(*7+4$vvKgWqsV$U1#-w%4~oKIBG))-`wDQ+7angQ%g8FNc*r=}sLT(}mgCvo&aoH$o&4{ONJ3s!Bmb`u`-zVPWB>Uj%_*D`2}7+6p@^~YZRd$37n2dHpS<j{Hg)DMhXcVS%I!7ULXc!~R9YfKusT%r@IO}yn7Bq94DE{yujN&jQlM2&x9Yth<6I(B_zq-ewSB~$AhY$1#Sr$OkKw`pTZzLF6er7LA}!MIZDW8g89E0r%6u3DSCB_09Ve#qp%bB%Tu9iL6WAKx$NI1MD<^PP>}vI+4s;9Dey=Yxq^?Mn_}9HT}ljwq9Zbfyrs$qbzx$qj)|50caKDC~d&$%)?8Hi;$glq25@+vrk38P1+Rz2vFof$T_)mAB6SU-Mz7sv;zx0rYXyW)->yQ^w+{w)MrBxMsyIk-EOn7z=?{FvwFg<{fY321d*KV&Chk3Di;6%oOJx9Gq^9S6{ukJ%a7(%Qjp!q7`gL`mPBLcLqaZzF!&<`;%yU$U~D1S%2c{{C{cAt&y7e(KY+iCCA4Zu_WLGAVBc=<|+os8J3)bn{v$q?Px-yHoFx8p|-yZ{0vKl&a`kMPuOmGiN{MuRDJXX<4I)%$m*ejLGH=bJjvx{czRD+<~G&c6<+)9E10LC9c3^tJCL?3NHy#s)o`rKUL9IjvwDiUdg42c`urEY79|T448qIg9Px6x#z3F}HU>vCcX)(^U8Gak6`!I^001w3$y7?H>^|b-`q7#ofNkBy@kI*7-sZv@S=zd(@JpGMnV$X#et{~P$5H6VvyefsXM0fw|JAbl++s4z3RW*)S@)C$Db5!Tw{$mR+tQS!I!te^is=SRc@fe33&%3D`n?;ppgLbxZ2{E4?8VYVwQ6AM_$kuhYhc4X6Y=h$qud|a>%*<Ob@fOBWg!zhY3M7to?!}ld0vD;5S-%bD+o@5)M4q5ZG1R#6{;Vh9uvy%gM;u7==1Flh9PXVOl|fQi_wNWgG<yMl6Y{hX0Hl7>=k&<E0CQjmSjYF67JJWZ0*IlI&iNv>b_q4=-tyFbD=kH7w@~JPvp&c3s&xZV#c1Ka&5-i7P0%@#{hwTd_|oj%gq8*o%W}ISoC-H(GFJL^`&S4UU&{{8nJ0}AO<j4Ko|)q&#v6e0UVIkkRu95nYNivFz`^MW<Xu`s0;SBr!7LqM)iGv8EHFqs&+cd&dC^yiVga_RhvPlzWPT1n0;W3{y69eaavByAT5B>@~wVc?OTfwb`bgfs6as)L5y6z|D9G#sf9iVeX($q^>|sWmN5YY3BNru$JnJ+Cg}@3JXvZ+l}v~8F`Gc~*v^*ApG<QP>*c6LvMh}LO7O7A=2EhL+dsZoRct{1NV}LgU~9(&;I-~}&ES}l<p)j6lk`4sN!i(nS?tq;akC23x9B3WKkM_bdw{G8AioqAH6&3fUxInF1$7)8y-GU%zw@yp8+H?vEF(k=7#VLXG&z$c%0FlW4dAN*`g!RE+#eJRX>o2^e1bl{ZspQFzCk|37IGbYK${#dBNG_YPP@^#4d`QK{0pbt7u0e(3DpvWYrrY@r=m1!3m$?{T0ps*a)uF3d2XM34Ds*xL!xsQFq*x@eLAL<c$f8rZ(LGQbJKz>PMCW;3qeEA7n7xjShrQ3iSSThk(&Mev9$K`#oz0u@4vR#Few3fvfBc637NlFeNA+2#XZES{@wCyYD=fYH`2f(4Ac5LLq{BsIf$(&m*t&7&=C3~=52W=J(u@MrB;fpJ5bX<$(3PJ+1L$+^c|dN+3aiY`T6#=aAP%>KV|F0ae!842))GOLfp3ZQOT8kWh+HKW`3X#tr-MCS`DV=hE!><HNsn@c7K|DHEq7}t$16}fsLLWl7q4WJrn41S}#$kw-8mJ25aP2JPQ`@+V1Ie_?DS4@J<DA#gHuKM&FL*w<iR`4_1RJ)6H5^_d_a$pwVHUc1iGq$a)X2W!e#wMzOKUm&GP1NKCini&NnLgUFhEHAi8MmP*l~rOQ{%fEEyrcHWM=3(0jMsq3fz3S4t#fK5TPkpWiy6Ke}mxEV>pDkVs9mfap8Ql{$iq19&q#+<^~mdaO=s;FNMGXB=*)G|Ql{H}RuiGCdL3hdZhzSn}Hf8^f`>bhJ_TtUxV7|4C7Z^#8#lv#)Lmp<ig|DnfV)trQF0`Z9&L)fky-!d*{yh@vJgKT_STy}kqP~)6GwAV^F6&FTn;;qjMZJK*-1Di|M!lf&4P0w&(Q+b+3%y^35u^L`d6{6)<e4&^g7v9a@kPb(zL@bOp(kV5&MD!=Ad^MXIpfH5SDv?ZQsns$Brn@S0Mw@Tn{M7@+!6ZOQQOZ43`EzsC7B5k^7>1X95VjW<y|wU|W6W!xU~EQfm~?UVp1H+@1++l0%8@2l#YnR&@%$EBjeYS)o~)f<l+sRJZ`Yi)bb>)>g&eI1XMXhA83tm9QG(UdY!FuX5~`N|jMl-IgYf?q+@c>F@XJOruB&ZyskLf8v838tg6Fj|i44|lEL`MtJ}pq1c0aG7>BP@TGD|KtxUkeRd7p9GEE=w~COAn6m%3NGXb$oW>Yv~0kdgi<so21TIjG}@AR|))x>=^o`btK2@CYv*Pt-(Q%zk|QQL{6h-ed+?v$H>3=HXs+F6+v@XF|sQuguFA_8_r%sB9Fu)2UweX}Z%OBut}738hPvqTAWm7lvdV*{~{xIU3sVL?W|#A-90OEPO1*AxiDT`=OSXrBU->3#Kea%B(mkq-dohH4lKke+%%dWY;P=rpdKxAXw>=!HlhlQyXP|y^PV)a)W`und>Zoa41CP8V^~068vYB>cTEv5R*wu$KFCDf#xXCo&S!YnOjEo60BaVh6dSXL2=dkaWiw>wR7r$&#LH_sx}^?i^YR^8$8~d&%{h*DkDhfVz)WLzEqa$iyt2OS)u{3fO9y?fyP3rW)KWr8(CI?Zudv~bfKf#jZj-e%)zeY{M8Qy(Fa4Nd<B~GHdpsMr4c3ZC1nyH&{mJdy2ma-r3J?<=fT{DeM1B;>1=kwR#!qMY<3VNOrSlG)wdo-9{}=S2ymiQo{Ckor^JA-#f_=b#!k-MX31nB7=>P=xU~ze;4AxjTan0%K5xmHjNDxXeLM|35wEX*=9=%1^FRxN<lZ(}6!x>cWwGXLF{AZMX%lJy?MQ@LI$)vSWJojz>m3OlqCks{-yZl5cY%!H1y~?#BZ?F<Yl!dI>VKHQa%VPX{Vpz0{rY<ga&fA&e>-tNEF-9uSBG_(K@?370p=&dorH!{{g)N9SSh80@~Gt~e-H#<%fSADVmD7Y^c&<3f9U|1@1VN!1R-~enrB4ZNv*QG|0+3?$kJuXde&Jj-g{8^7b}1;v$_N@P7OjLJUwfm>ueIN#nsFp!M9sQuU&{{hNSn8aD`6RI0Fa_`I&f^1y^qXk>F<+m{zrD)uZ66X5YFTF%zaUTR&M3Pn!-JNIP)WIJJg;*inpoNTuUOFLhD|;>nW-Ee{6{?j+*fWq%y&Qcn{oI=*q|RB5ogyzD~YS3t5IF`ymz2nmz=Z`im?Moal)zSU6c5X{=)n7HOwA8G68c%!59B_<H@)<&7;F8Vd27d|7<2m>3sE>ZUJAmOQ83P5kUi@twEIyI$RU#XAPWZ|f*9bJKlL3LZPB)bG~7MhX+gx-ZKnM4v92%m-~4Xd%#G{x|dr=BqT<nHBHPMI5ke0`KW=q~{GWy$YNyxYtPx5vy1SHkmWA+r8?9h^j50*W29nyyYoV-f@t2ubOP%tjQ4LCWgJ_Z(UufO9t1dz!5PdX+(K(=`)i+*eOXY}GKP<E2qFUX1htKoN81TUU7qat@S7da{RukfdUeT9I4tSQe<0l$&NKDZ!Fh=Mvah+wR8^NY1yiOpw|!Pr(~k>`EnR7-*z|t-$2gFIIc1+(_aKUICPc&`pRj!(#4T2|U2_{m|}rO<`=~MuXY@0T;_r$S}ou0KgnJ<}*zGapoA`RW4)DR>!{iQU1l|9sJCn+ZZygdV0evu9+uOhJmR58S{nyP^8u30edTPm9y%-Y|At+Gx2bEmc4{L#lu!3{nt^aUrlqasKo{VyRBEV2+*9egQqnh@i`mrU3G4^g?C4iH5l+^l~)BToi<0;Jv;{KYfg(+;@EpJkH1aA3tM(mJU;qNy5E6TQMR0}nL4u*#C(Hf3TX*0==;SFvse`-rGBbMMaN?uz;;2iW^_VV76a5ihW+z_I}~KA_Bq5!P`@D<^#et-i5^~J*y@;$3?Dg8CAjk=CoDiAy(1wi;VHc=n$V4RS?y(ZvVvP@kz<vr?KtBwjCP#Ge_#uw9o&CQYdIr1AE3jzyGxP6XgzS28x=aTPip`XbF;jV22yCQF(U|aJpM<^{!ka`-Y(Te#3hFTc7^<~FxygYgxN09nT8VnT6QKlrra~c9WTFXiX#)_d~1x#;VI50BBDU4^77d`w&o$eM5v%fzoJvcI=2{=Nh##Lwr}F0w43u4&c`tpql9#)bkh4k6~7^-eDULkf2~ZjEt`@9RmN~Y&|eX#>)flO*xpw_#_oQ)EWv-hKZSM*JZg;boN)&6{hyws4yNX2&NRqkI8kH*?;J*?lp8azAQUiy>IZ^{Y8?V2qD0nEn7p4zqcw*bZrEj59{WAziC}H`qV1v$@>Znws8xPAO?(hVwF8m#qA>61whAAm=xNt!DVy&36AlY-U<&~R)3)XjdXsut=!-$)QT%g}J*g|5@QqV|l)xZ2M#DiznZ~s(mV$Q29Fp6>3UF<gjEZ86xaO2{-4;bI^Idow#Rnh*6E#xTv*ucy;bJ0@rKA%|gnw%gJc=zosu{(EeNDK}<IaAGDdW+jdG(mdu~dIel#X-WpMYLfgc(`6BziQI>s!JsPoeEaX$ibL6*{@VHf5fQt0AD)lGE$^A-MtcL<7rp8yF43q;RFP4ne=O8;-2B^1!paGD<1TlCJ2&Z$zZQ4ga)nM_z$VemoXs89kO;R!}2yO&4Om`OP60+9u)<0|!qsu0Uu~sScxIPk9icJtJdUA;{meZ_KmHm{=P)prBgUo{hv*Xb3BUZPSbxjScxcM3MBOElOvPj|X?uO^~eZjf_eCVoE^oY;tgMq%wjfVYzBLvIZ(F-dPnOx#9_R^MmQs*xjf|G(->Bg%SjM12z8{vBot;sLPf9&vQY@vgb?%&<nWiM6w}ri&SE+7UR&ol`yk^+I${v0R&;tv8gBMkePXRIBc)0!fbY^8m{d$39UVg*tQI@lcw)B!x?VkZho>G${Guvq;fW}^t4KTE&N_!0Y9BIz|yoCas?+UrPWuWo7Ji|qga@en?ob&r2?7`Wqr9x=m7!c)B;~lSYp%ZC%uD<76-QxBoQ9F3{vVB7wO;=@Q|5IlGYXPh({9K%sc3N!W;dLEj|i%%q54*r3xCo7UjZH8TDe>k&itU`xh;LXOtJ7455*-dm-@$-HpeOqvLc+bQ$vLc5MPcN(lpI7jC@_?Ltu79fozDknQpam&_Vq=BAoE^-Z3nVF$;bXq^IA`z%ct>^VmEY^SeQqzgzKa~s;#y_s=)tWK@T4GMdSy|4F@A*(1VgqrDGUcuAf#M$ArwC_{S6;S+NT$P&}F`o>19<3nuc5t#l+(w<I5TMX!M2z#3BEyYFmpCgZKFAq}8OkPpI$QTtSaq%Wx?a*Rrm|GwY-2xA4;Hk`LWSi%hiO+g$MD>EjFwS(#QJqt*;Tgh0dB6~Bly+eg%ai&N&ue23T}E#5*jJe5X^Q<CH{x$!vcgNku@jNR~O7zvQL1;qPtt=(<=Su^QDlYe_lUlWoKUsbXA{d!Ab$1(c1cC49$nEj)PSuXZ~Y+mT7f@6N_S|djD{kM3|nQzG5Y{!+TOek)cB1N790b*Oh?gSGN5*@Mf|VJh8KrbXmw|%E9-kE!uaWQ3x^`(OWG0iDFUwjS#8r%kZh_er%H(?nUYn@)PP^OE@TgoTvjM1VKbof#~^U@=!Yn4I_-A_w7Fh_7&edFY(1uu^T{1j%{1k--MK!Vb9wH+N0urhmyD9^PCN`YZyA=N6qx7xRX<b&d&h`$g}A$9?0q_{@HdWkE%Trl~XXvki6yav-g4<;o9O~bw{A&XFtYXI>`O1``?8SNWVHG(d1}td!mfQ9`ikSbiUX)pR;;lxjLfA6@UdJ4%h?>ts?BLMdUPOyT7^|fNv3^xuf`2>u^Httwxj@dcl$JQ0BbE_K37!YL4g-D^}UKN?b1^y<Qd}ZEWIah6MH=0p6BS+>vq0dqs)a4CS<=G|=M}CNo^{R0oS95HwyL2WzqALRN?$=tDBu-d8DU@sa7$>|6?<oTrhsQBN@XJm3ygRhN#F<)p`i=Z}}`Z6J}}?IK82D|`11tZ#stm-(uCLe{jrF|K#b4p?O?5Dmdn*4uF}>T7@tN`^A`+frV@uI>gKclVBzZ_+=99yf=%GT`D91@ljteBbh+e(F1Ia3{c7JqU^43=#@vHu6|{Hdy04ZjGtPPEjepz0-uSN!d-(p9i55|BIt|Fl1Af4eJ=<AWi-<sWshuWayxFIx0g8uhZ>eXLS6pAVX)HKP;Jh9(J_5<|)d>$1xW%=oJA^vQdRmE3VgCQ&7q@D^%~Um->x6Nk2c}yx4vvXyQT|8j&htOSs3F3i;c%hJ5GIrnASO$WjEBc$+|2h1;?eXE=<Kq)IK((WFI~Kf*Mb-xrLQBA*@%c5M=3p}OQw35xv)rw#VR1k|(P>D7t(%MF*ExkI;v%;Z&3h|m8{cV^u=0}zr5ZJqti>}Nl{YU1^Dle2|+V+=7pWOF4S>D@y_(r3L2gILN_w)s?;B>!Kt?j-<WwuyEvqJ+6z-K@Q#s*>))Ou$uAe#8IK1=1=My`%)?SFGM|a4(^77kvvWCH?v@UO{kcRh+$`E2RepTk*RpC1NdE6ZtS{zq;tUz#qF(vY3(x+>23-n^*^Rm9oZITq;<cXR~=WLdz^A+gL!R%r;SOGI&MHy>qC@)&lCGNo(=5dcPOX!1<`$rjtQI7`@WW11V4MbgTfx9U+~T4*C3;^wwH}H+F|JovrD_@r^Z$;!f4#&dlXQEIVqd$>O-32xm2sGz*N2?Ni&>>S_IFR%nO4H@R4)E1XF?6hJkIMHbEtp&ML%4~f==hM^>2@FbhM4{cZ_K#Unefh1Ofq-LrpYMqD8jEoS@9H(kn8V&Cx7DPE@ZQKDNOm=l1nN>*sw8ZzoWV!;t${n>NYr+{mN7?hRA2D4bu3@tGz-w)qo%!3ij#DZC2G`&X1(WmD<$#_(v^NQ0a)Heo4Df8!x6L7L1T=T<Qg)H<vR%p#-_c~mTKx&6eML*&-LJ`72C1P{Arl-zG5???h<Vf|mOq_DvX{PoRrsua$Y<fanq4CcGW?<UcJvfUaGqY8W+YV;LP(9>p+w}+Az4Al>hq&h9;ii$eb)}Nd4XmZ>J=~%D=UrJFsBq_RtU0xU|Vv;J_T<IA41nK*SKZw14mUw0s8emcc&^40#z4H<xxdxveDOMXFl6Wv|8eUf&}o^Cd>0k*&lJ0m$>GbvA_j{ir1M)HYArPe>BitvYBsE!%9KB#E7O@9QlgLniPOl7MbOGst`H?>p`pkAfRmvMEc!0XgZVhaUUyr3yWjx=$sjfRHDC+amJxrFoD(+AT^~Rv^__Zi-r)wSN~WyKf%DX2{xM{79k>5Fv1PYXP0NvHm?1LW>q9LZ?=z8aMYusk}lhSU%gsoD5l;ueZuy^Vf;(7E0;y-i!PkK;MC$X*2omJiwBV>=X2lG#%Gxw%L=Zk?~2|8Ln~;3o$=zs6;jYTXiljImcwZwcFXY6{`HQhEznS3G%10T1G&2h<kJ6@)=cL)ie-ZsYnBJSSv#`3lHt-BvcN`+=;;Cc`x6^>S_`4~BkETiF8)p1g+_mkl{%|1E@Y8$=!&r0Gt{+1r$55pTW_7okD6bbb`GzN)DC5_AI9P~Uuhu>>A8|Y0kq@)9ixIF@fVF(W1CO9GD0dUFPmj<zZYP@_8s9TOv6k)9c3JPGl3Ogzm*PYVkfu~S~a)7esv8LW4!7f03>T=&<k&{?L35CywiB{+S3sW0P?s7J|+2Z2IAIZ0*Q~nDMv$(aw=6H!<nihxTnU1-pnza;M`*tC;R9?M+2>Bjz9<4D)T1)lq#D@_)V1WXYvla<_Wo^8Tle@1j;yJ3L|_O*Qpi2A{%&KB2H0kT<$HT){%ERM6~txf=ODhBCKF#H8#C?z1P#dp7eU$=TqA;p0o@5Bp!XRYPPa10m>fE5pK8=^A|M#!(+Azd90F`(9l{(t8|i1>X7bc!s1l&pi1RM&zd-IS4R<s$)ZtBIPm0lDJrN7C}Rm(d`MTDt2nYHx;9dMpjDJ>;#L(9E32~P&bux!vsvk`dyJo*af{o4#dV-WEM7VsVfF*O6n5rO1YX5e;H7K%P}YIlhgaIG^qV5YZA%{EqB*4;vj^BY8RV#A1T4MKYNxZti`hc^0S7qP&51)bwsi~GT&XWb96*7Rf?A?z4rIOFLiuM(<Kxz+0($YfIU1`(-lNi#6N)<4X1umcaw=N1kHNRIHqci2*1VOI85W!{KIs3oe9SHI`x-ebLLCC^hFji18S|5x^w()yB}8d0#lS?;rHKQbXMTd?d|?f0g{U$H6D0E2|B8+|uA`nzFjcZ+cqmSAEBs1#9)+T50V@#x7PWLhC<=APX5?gE2p!TM4=AnH0v-lb2<f8%VZnA!FZf1In<LJFb7*B)*(1?3nNHm!MC6LhVzz$qFLl;1N&hCv0$Ys%#rrq;GA%u?0uBiQw1fsa8jB^XzG3y!*^<ttn=B^!!B8DvCQ#($cU`wgRp60zS6h8pGzZruC6dP=btG%1nAI6CGr4vo_>rDhZ_vAM{m+7HoYr00x!`OOj!{+Jj)ZN>l}J-rp@}q)aY@Csb?VDt?U!|q)*6#D^tSm@;*pWz4b0VoS8I^Fg*2QVSCfj_;K<R-Hj08XkdPI)IszQd>A;a%3S-bvTSF$PTMS_a^|un&7}sLckvu_yhk*$gT<lq`e+W}}gJBq*WS#?fJ0WcqSG+G07nEn_HGaTDXNaqWGaoW1EKaV7m{(dvgVRZT;WYBRGalcVt~6NH0C2cVv`$l})Wit(!uxy<uM1?p0r!ZvAwj>(pF-AjM`P(&w<KV6El5}t`GX4y@~ckC+@L6r)`K69cZ?8ON7ePp@EXM49v3BRzVEmjdcvrZo*p^N`dstz0j{A6UaKGyBstG_2C}nuUNl`7J-6}?1-?P@$`JXevEay=lrsvkp_%yH2^vVRP~fr0DEd_O)RbOeTq`9f%KVX*-_*^&+rotuzOI<k%#FXaR7a+T?Utx*AFLAw!9@#)GlTvV4HDU9^rjk*J;QFcRcgw`FElv>&zuRj#SBfugiSHv`~_kR?uVP-I}bAo<$YB#pF$9ukjh#cZ}(8Hm@^M6A`Zrt2<Gc0uy7mrM+t+2UF`CjWskOR>`4XDG}*HOmdp!|gl|S@+u((OTgO`Vgj2v;7M&pnjGU3QuFm$MiZRIb|5$OiA@57dq7NFTQ=5G65~ZKsMZtbgzk@_`FAI~nsf1*eArk!4M1k-MXw5D!&MW%1fapHdj;a!PG9H-wMYf(k5|^+k!Y_z0*Zveep^-j;DQoMM2uzeIrc?n*aK(mUXo`0=)50YMeJg>FH87H`zru1U{jnMpTjGirx-Vy&+THu<CN?TB)IhWVuX!u$g6}*E`AvZ7V^O6jt__Z*y$eV{#ks7Z8gb1}l&a>e#Uidz9sM&*g?9O>nCUqvW<N|8;yema%icXCo{wrj$d7T_K%Zc((kfo&=(F#vU}@k`cf$z}BiN`9$hnw=)sdakE#HwDOi^xdRQBE1055<!k72=_07WTGfG(@wS!v2Hq1f^7LCubd9j6ANV;ZQoU{qYSBW)Lj4N<eXa%T8#88fo9!9eV%hBFde_SU5~1?`yt$96gOH(zD5qfLzTlG&CseNXavtkVhifS+)aB~EJ+$!)@Nc={Fw`WHqGI`#r-Qt|Rr-&una%MxOiv?3kY5O5N!pj3>DItYkWt}%(b+64T}Rs0`$kVm6OOyX?XkkNnxp>E-@c0Q=qR5}#AsA$AG<4{LyRT9hJ5vfb=!Yhw?#KRp5l|TR$hQuAug>Mf*5zk{QBWJ|V!MobjD%p%0J>(&og^C%ZgsR5%Z%a*W{x1w4k_SN3lV^!!r3CFwkO7>AX7Q~-@ky~vXb(;tzMFU=*79}DI@G9T@;*9EV&6Z}%{ZV)JNvV`Q^e1Uig-&Va6(H<_zZfMmV!s=)^yOaQhI{I9Q3E0>=_1ElXL%D&bk^Oee3TTzkcl|GW5v~v+1eZ+GOrn1A^OdtDh&l#`L>+VEF?598XX+A1N42BUFhGwF_@tB89AQstP7d|6ZvTO&!)Qrf#;C;RSt{6%Vy~FwKI#Dmk^7|68fq37=C<YtQo*H4#DvIAnH|V3RulA=n2w4rotr5E_tMfCh=&8J2;cpLqw{vL<4dS)0^i^v;EQx^|x^lyHhdrC~>ZDEcb8Nu&i68rlqn240u2ykoFXFJl5+!97M^FJcf~hv_INtwWM8IQN)L2XdTLgVv+#5pJ=ww`&0F8tIe)6KZ4~hH!f7Y9fSH&_Dfg<>vR}Ykf}B9n((}!@MjAirB!90bowml-)5Q-Q+LEQrgG_@oO5!Zg+ND%=3owjj}zT_iePY-9@fvr{@0yCQUVC4q+Ope#~<{I$4iwmkI(J5fK|!_7dueth^5B<CczB?HGz#y0a&ip}DzdwKa5At8j5)PBk*&;0RwEZKRux1j@ZTj@b}>F0fCwR~GB<=B~f7+e&4_1INfC9_Aq&L-vr<%+ZwGBab+MN`u50tO??)ZpSvt6!VuN#zu6B6#^(Xg&+_IimtcXh6rWO*bPWwFp!36=s|7X_I<rGDc2JZaQTAjgF27#wOmRTOd2UZooMT(Szuz&Cjo@XcEx~Dw#alkzN7pmI&a9p94Wl6;)zN&Gd14mvsww>NGxY!X;_3)8dmrq!3rtvdgrk%meE>BTQxF_&*}@8DHd%$hj#DfUDOr0mC}UdgAMvRIR>aXeCeIN1lN}ceUjULJ!}|oZkrui$!SYw86?=$|36jkR31aPQf5pIE#!KwbMu>q!oc2w()rMrC7{Hts7oH!CFg=vpn-P-0I7<xfr-N+lx3r)HR_HbZteE+ieM#9ba>G!0cZuZ;gSRUW@o8STS=H~D_YALe(ZYS83AWn==F*RoZ&FrC;fC`ghMRaVe5P3_EmIu#JkA)+9iEkxK|%%>_KM}=D$#z-(fIVa(Cn|rWT?~Od~9?M>SkiJco_kAjciLW=exULB%zux6=X+BrwVniz(>Q0k7eD8jeCeHu!`B?TBjG=e}Rj=3k?jR<iJ|`VcC{vLVP#Ls~t8PCldW(X)Za%;;;W?gLp|vuBb7;DnvR(7@4Xz{go|-@_Z<APd59IeL_H$)9(Wi{uk<$BSuFHXjMSAqClXWLlU+z`ycLf)OW7Z@VoniXCle(7c<`9HhJU6dn~2C4TB^OMEeT_mv|-qd}QR#3R_5kJfPX)pAE?Kg1hW*K2MA5nUIpzCNEwCKR$609H~r=*UQ6q|?ePXfpy)1F+@JzNKGhpdug)ggp#5lnXP3jSQ!`XN4VOy15NchP2o*aL)nB{<+4{Uu!{A6jd@wpfHSc8T%<ZW^ukAXiWA~&UsvckdTQH4>E@Nr4Gwd1yjimEj}ZpWf<Wj3ImPceZr-px^XE2!<hF?Kw%-&{;-CUXcThkDnw7<#O@|-KN)9RG{@k_f7Sd0$+LKTMAVe(n|&HXq~+#1$HzI)h}!h|ZCib!lny>2`Nckjx<Siy35EZ+pSGjqbIZ0w)-T`$x`<=c5Vj1RPCam4eWia;4L8CmN96XVB^6}|)wCb_$v5PqDJ2VqD1$VRX&1pS<Z3^e&FDRS<8n_1$QJFv+jqg`^+xq3d|9cRnUd9H4p|kCB|XC`?sLHM$A;;N|N4GI4I^h!--FMX#*+?;xx{B#CWC@KLpnWmK{8dO_KUl>N!2Y}2T<g$#cNIL_7=|gGPdG9W4ER)J^p5nI=>_xQqwp<aSUeYz3=K3u>SzTKZlA_BIL0qQ2Bb05(LRW#(`0X<h}x$+LVXO;vwQH?_ry3x_hA9y7RBWw1(RVU_m>WG$UgKE~8jHr};NUij;R`_``q)_&+2*3s9i2Hpd#juq0CltOgTH2wXJWgqKGG$!?==)ftf03@FD;C}J$*&N<aQh@93L5hix6<H5t<&&9S<*t2tNpC?MW&dtJ8`u?zscOCy?XtPG5*5x$1bNL09?tQaeXD6Bvy!p|`DMl26mw1mmaXv5T<;cXJ5utD}qDoI#A_D~uPo6S(qFPH4gyMZ)!2a*h##oh(vwTi;j1v%ZDwu%RX+S=QG|)wpo}P;lkAB9KRGA61+6a^|--4Na)LrI3BSFyUkX9_@sZ<$}4oCPU2vA{*wYQJS2*3iI%HVlbk0{n)06?#NncDl5WI}wMZf5^og5>aRD7BvJ{nfyfHszAzbBYHFjP|t)4;v*F@J}WqO)Wj&l0(VBZ^RV?OV#SMq!l8-qWaKY;%tiwLiL!1zl~IfA%{=l1@j7pSf7mJ=fS~08iRlTnee0+Yq)-83^Littr5P=7MR|O{|ocOO%!37A)AA9CNf|O+j2S_hEdRr^NMq|dNjF&CIev11A_g`52G*QJQdJ9=66Wwx*(o$Lad|dbRT?vX+&u*_RxhGmmczX`ALBgG`qDXzYonqalJW^iX&wLJTckXl}a!r9t!8xtx5JiRPBU@H$<hQ2l$sDslnXywF0ehrYK?9bcd{3c@SbG&Wh<j7piQY%!&l<nW!bctYJ;Cqq2||gK^<A`He--Q;JiN)Ip|45s2ORV{vaUUN@&gsEDZK%oO5<)pI5>RkIU%Ws_OC&h4%2T_L5CbxBsc>(c&dy!4zK2PKEb9%<Z+a)2YI*Kaoa<BfAGQuBZSI53m!QCIRkg&N(5YS|W`b0$Kaa5~+~hp!^;r5C$73q|qR!N{W+lf^+v;WiJf0VM3p&EOW{1e;2SY`KapgG+Rp#R2L1NQvRj9QR@$Qf9S1@CvKoaSW}ZPmBGdK@kWXYL|dU3;;D@GIGk6cypeD-JN!9#|qK6*9VH3|2WzdXxL(7pD8-MstETx6VIwdyU>mV>9C=mqwd?lk>$n}UbRxFbTJi)zXq_o=jBO#Q4R4rC5K@y?dcbes12Ym0%`KEV7CxKp|TS96>!A@37R4N-%CYh$rV%LnM=83t!CLOf>6(>Vq!K_3AvT(<;}t}VMvl~ZE%mq$n9!O--dSLENLmEN<Wf{tf^2n>l3WubJ<Y1Ur1GUrYHhnefLQ@5O@-G`N?}=+@~~NEGa0gdu&jim_Tg<-RUg8i}Cj*k_)pew*TkbySPcF6{(|3AV-WrG8KEY&#yNiBr~*__>W2OW_hyb9zm04<zhUy%e$>V0N#NlBoPOs6(O{O(*bZqAXew!<-8$i#2Oi|vlYFhg+Z>_FC<7Zdf!880!Hug<<BqjJ7V4{K`_VZx^i4ziua@~Bmo#mIvQ(i>77xhoQMdE;x2U=^Q}mgz`j$u5EP!<L2iS7`1vh)z^CDx&ou}je2X+`a6*J`#>3{f@UFe9E&M3ELB@{?(E#pt{sRA6yE-WFTbFBzfnroH!PhWMZa1O!>i2sXsfL<8uEYwgY@H@q6LB)A%yX%nP9!s9#zHPjt+B(6E(0=T+`+UXiyO<mhtY?Sz@EW((~?!&l#ApE89K3@`9s+O&eZC0>-Uvf{j$jQD8@>e6~DnGz&p!K(%9OXNoB;eovra6oF%6(k+bermi7$1288&Awk;(^bCD4){~5wG?A9hrxjJT)-M;zin|xJM!z%KV#(1Xc$MO1Im{G+|u(Xp6{M?}9NXP|CgE2w*T8iY9DlQxR%f32K<_M)Z<PidoP_PN2rQY)=I|KzL=dy5saH5LFh)L%_36`f#(GPJT6Zrmh6&iPP#tD<C!bG03PzXOvq$Rh^Ur64N9(yRh9bNJ%L=>v%HnV=a236)Vj8Ih9W0sl47ix~5v#Z@Q5$fp~O#}_9kwQ#bX&S*Yk_WYhmsE6|y3IJaOuqEQQ@1LbDLt!HYN^OodSH0qnKqKAGwB0iilYHZ4e$d0fF^+SO))%yb5l%JfFLgdAQM=6Ge#rcc)3@}r1Q{9=@mK`Lsx)TPIxI=9pXrDGdV-jYDE=mY5`9ZHv1V9qIa1<?0rfUS9T(>?8~!b+?P<gN^M*xA87v%*22E9`iKBsh>LTi>0C1Ypa`i>T%OmQ0w(Ywz>Y%JI@G2N$fKZR<0dwJAqyri<a1cgxC;Qw(ebsaAaAEkQc#l*0$>Y@SW&z2aOKR>s~CQ8B?%2jCE*uw%9+oa>UZw`ZmqLDR9k<B%K&?h@w-;&L!+17HwVS(zw}O&+^e{SshibGvW-M7xeik-gH~U&=ZHm_%gBIrw^LaJxQn67z|?GzZeff|#R4i75w0Og=h!aVqLClDQguh}^!d)7&J)CRIlzPoz@#u~d?i;>jgkL$FUW#IyK&lC#VXirqFBg%;tt<xG3F%}<iL2?Va4d(iK8<%xv?``Mq3R~`q)dN!eR{KL&5};<Uiq15e|LTqI#QNdZ-h=z{N=LJb!q;vxB)_60^>*8n<QE4j=kPi2MWlt0Hfh=E}Q}p863&ktym8?>`ph<Qa9Hp(x(y-o@wLdgQjkNiQ4{=8^SY$_eJ)1U;z>&zq?Bp4WeSwb`Js51da&aQR5@O2wo8HTlos$ov$+=A;{8MX<0qKs&TIY7v*P&s0$jrrcm_oj*$3t>P(P^KxBl9?qrO+zt!{UPYwIhbW>}V0<l`Aq{x;+#qxqRzt<HC>V`^$P0R5echkb?-7rmTCzvEwnK+<3-Fwjs=;Le(5SV?v6h&uJ?jns{oyRT00HM6U_;*@*ryo?zNn}Q!HZdknVOpH`iJ6YR+ETjcIF0Fm<Uslm%yXv>MM&+Kp5-Muu2tt82V5I{bQE$C`a8^KynPpzqJf5a%{cSDyM)%?~0v^6og`Az*j2(0ZvrZ*V}at6%)6eHrLEHRm2p5FxdqT4gl~3bZqYt3$v0I#Wl|R6IF<L{6fnT0QtZ}&_pc9Iqww!;%bW%JFu-B%K~21Vu?TwtJ`A}`Nw9qhkr|qvW+1Z`%&~2cC!b4_TNT<ecRjUa7CW*ExF*%*gN#v#OK(vEP`9TyV?tLz`rA`4eP+#sf(UAmoVjxT<D9rIjwu_#p{+uie+P7f0J&mfY7vz5tuuT2sKG>4WIuKhqPP}t^?f~i4%F0MYx3!l$&n@YKj@oC%xWmgp=Mi!A|b)+Fgbo<b{T`BJ;M!Ak8ovS5mkivFZDc!3`o--s}fV=0XK>>iz@szkcoiyAOs{2;J+!)!Vp78Z}jkt<mc(vJ+-~5{JxC5r=Oq-j4E~`v!6*-0y)I{$?8$nKj9VB3fdb1(bIuz!6D9w-t~*d^UpCj}@)r(^0Re9}FX!6$lVhK@4Vphol4qeA)qo4CA0dRn<k4gAF8xB`4gPzg09Y9LD3K=9#$e6t$*hTxyZ1knu)HzoNg0fY{8!j>(x$0P&-TPyIpf?HDdM8+;c2VH2`WjTYn1iYqXNt{=UA1A)NK@kW5Z9I=|3b0dZYc9%{mR8#=PX@H-h#4#uO!}-&x##gZUvgF$ui>Pl(`Rsh@&8t{aSyoB|TKgrc%*%Zfq#W*>X_iG<7O+n?T%NCbZv>{2eL-9D>WnHemGQV9mGCZr57hgx5|h|ZN#1a-=_1Gu+t&Uw2?12d*iz?VS<(|2hCX-EGYu0}5G(~uC9uI0pnjyD49ug%oZqo*W=-%Be5WGjx;%Aw*F~s_pC|-QQaDa8??86SfA0}!No*`VM=zYW9CGJKZdchu2Z%Dib^;q=n?OMWlMs+nKp<=8h-%?M#bDYl1BKesLok)}?8TVr*u^*XH3%|;Yd{)!jG~fzhSzdJKe{q>^XOLArCLvHlZoqnH69LuipWjYeO&({jbr8<HoIx?7IPY#Wj;#AW`jq`1iyv+u?k<FwDXr5_oN<E*y+2&{~cZ+R-<^PHZTv7jW6*PLkLD$kDPs^SE+rDT+6b~E6y9=e?`|kcD7DWAuV(`ZNWFT#zf31Y;WF%;MniZI#zvK&}3P5OdBPdWW@Z?tsbYvBn6-kR<Bgqpn!cT28ZDhGHUbZ<~tARM6S=LHk3d?b-VY%HIduN`dH7QJ8K-Xe-nr5gV<uWH4mIs4j$^97e-+1R-F2}4VT$@0dqS+1HNKL2+j&rUJlxBU$;t<j#L^v@K!<GQUie$lQE1(qCFGUOn$+woOJ&D*rvJaCYT84u8g@6rI5sP9kY4n5{MsaZ#94f(bp9jxY@-~L^n2QZ`*z$|J7_n)n@}>;^0^I+C&Ma9Zk&hv5p6PQ@LO`=COIB)hX`|Kp{<O4Q%SEM#?zqJ1`4tt#V_^)U~Y`aT04Hv*qp&mG24lLDMRlxZ+~lzycqtosU}wBrODhVvl1=aEx-@WCdeBtW^KXTAu4%QovxWFO;XTx`L*ELe2e2;Q;HPjlEY^K1>C<9g)3{M4I^l#rqiWN|bk_{u$sKyW2V)o&O39;GIVSJy8zzmz+0PDQIh~bHu^8o`#XE3chmU9E`RTzH)fQX}F$pHMLE_nN>UyVIl*!2;nhH%I}H`Pu;Msc6<#s6YmwWZ5d|2VL`8pU5`vCP+<&()0||Y6@dqGQN;7pAa>Qm+;SFP2-|rw@B*%Yr+o>1UI9Uh>&U|Kpxy5}?vJI8yxdnq9mu^VBet?b4>1BF(?A3IrtnFJ1elr5OSGm1b?W0$cx{<=tgNl@lE1Ju?4%cu#T~!*rqJ-gpMhFAMwA((#%^q(?dR{wNtMDfF%z-M?pJaEaw3kGp`Z$1Moi8-ozbsZ0hN=X$j^H`pvKz?XDRqDoVN(6UL2+fx<awUJ;ZdwL@~HG1I{aoGZ#-?!31Lzh<WN*Gb}*$?17KY1lO&GL6QQpCr^Trujz&9&X$A}>p_0!E>Et~GyOMXDUt6tc4Fu8h|CggJsYr7bHO0%unDL39odT~3Ae<BdXr`7ad3d594sD>yGvQi-63SI${X=at??9Hy`i}pBvBl(GByVp96%+;F}Gi`gT`_-H1R^38d5HR5Jh!D@ZR@0;&K)=_UlaG{-T~@u`&<yn2{1T&6T%T=pLnW^}<wSt2^FAT)_t}!cu_&0Yf|yYiY%PueNfs1(>BTE7I_YTYR&d%QM-MyT9$52Jk0Q5O#9U4UhtcIc1?Tb4zwt?P$||Diq&wG_eM^sd%SSS&0jRofE%wHPhIoek1u!jbsOPn6j3yo}nE6hh@17eO2fUMxraR!L$>M1zDAgFRsX{TXl4zSxB|!$@q3sMt6g-?P)f?v6lb<(nmM5L-OFqMmuLp!x<VDLhC*HC7_>LQTZ#D%b2#0lLWZ`bO<t#?x&fu1p|E*Z`QXi1sSIvaa6D@6-2mjK)ZFO%sG`TbJ$xT2nS6tNAvmPVmL~j<xI>C+H40V=L5BoG+ZEr2ps_UK$O$7oaR0`uh7xzP+?mLcfZj6?MKDNJb}6;DR}t=0s=C17I+A!7p7VlZ*~l2q%y{g!Fj^cYMakAG6;cEyM)k~Ei8X_e=vQB(pomG@q+F5%|(+0zk@wFwq9Ll)3HpLlVWH<dI`vHAmypJvlc{MpI20kjzJWX_gF~tLx}V-VA&<KJ5|A9MPaPH(rQ8ggOnJS)ncFFd2!)@?lwG;=Azk^@Jla;Dp@Pz*TS0@3*!JzpH>oU@tNcj2-f5?e|fGR&hvgZOu81;!*}%gS8yT4*@Cb$_JL5y6>gFst=gr-lBBL}H~@R1IH{ad&p@iX)DU+MQO+AsHsef7RVQ!2_%Uou-AN=QMVKW`NEHzQbrnKOg9%Y>;lU+XR}LZRMuq*{Pe5z4VQ0-a1ZQ7-x<qc{_w4{u<~ILZjp?e+dQ0;3xo=-ZIyq*hOkXYGb_4e>`-<dbX<IVDZvIAjl|$tQABv8Yq#Q!FhS&b4#h~cuf*>nc7ZGY&M2=N$$T~h(@H>7ID`g=`>6a@IY$^BOKg6XdxY#bG12+?Am6Lqdi-yaXOr8A!I<h)6cv7z*nOpCKkxV|qB;nO@ddLQB4g%+96loP$@!8tte*R8fw&N)}ftNy|kRA7T7XfQd<}@GKZev(?veKCFy$wc)ZFT}=awS&=52f{1ZItDF$q{y$_@tpRcYJF#7Ax5erk*#a<%>WC>Pe-*Mm|x3@UPih!bT~sOclh0Vnc%LLI7WG?&dxk<Dm9w%c<9Ml%@S7*3aZ>Loe9DO^RSv%jnh@)BzXa=FsSTbxsHd(Fj+<d>iyRx{4)6C4(zKDJrc?;T^DjIN;tf7^UOu49E9ewO6d2je)Ud)NuCjJwi*5t=aC#eP86I4A@8?JF?%0pp8=SHH5#4B(RMyEfdUlM1P3z&0s@q=J3BOE0MNK!{&*2wD`fjjX_q-q@}(&^{YtTC~SOxc-VD^NE51(S~Pf{X&@2-DxqfktzFNwjOCx3kERYH>yg~Q*{~$Zy|VAm7B@tL>!&)MXB`^8*zba>`+j+qkyleZJJyelJCJbXG=0~4Q~TPT{j1b{`9}`c-JqXDmK02Mkb%w4bFXRC1hbqNm(dW%bSL5QjH-eLE^2bUkY}+VRrpxbHW!h1B$&3mQrqEcVR(zU4S%sWOjs|-t0ywJfs0~Qj(ttP&-0-Grv!vKR4#HJe16GuT$N>qPQ#u~%gb`$g{Yk5&OnqU$HRTzI)Fvyw^?zmp*!k0p{3Dj^d}IfQzf$E-!2I#6*)oVtTbHSRxLXwEDoGTfDRL0Vr`K$yroj*L8+ga4Js-=fYYkP^s7;G3cdwPreNd>QfDx)B=&36(!h#ew3v`Q%0>OvN<)cId9;DUMVJ`5=xeH6tWg71EUl<^?aU%<@LypVkE^vr%>5h=`y~$g$=z6N84^dBQbUiDXU?@x62TVO?U<<|*4QAwO|W>b(-0NQNd-05x2fbffM?LL^6Q^_c6*D91pQ?7SDZ09OQxsAR@NX_v~fcyZGRowM52O=-zA5<H)K=h11$D*z?(NJ>=5WKq*JDR*6QKY&c2Ti$QwS!l-&)>Qe`KA*3k4Nv7)qX)}R77i)`-np@`+lV+NMFRM$tHX(?+H{&pG;K?6y?E`DNDLM|p^%-*`4=2LZKr}=Rjy#FzdUk+rrkmR7gz8dz9`e4bCH4orZ^ptJygoRz*+ammEafl@#^BwSw#VmBL)sarpHes#a(S%wUVsSxagjE1ySS?Qn2H5~m+%54917!%DroMi-$tH&s3@ENjcVa?l{=K0>&gxt*LnI2o69#Rawkc{LmUD}{L%j`GMUZDGROt~XMtHf+CvL>#<U|I@)ov8c%z$!Y+y-h7K~&eAIkIO~>N5<VFcsN>On4$@-SzYtT9mHPXV`=MlUJcg9zd>P3#l11mC{?y*jzwAiL}eeAQi!q^tbX4Fmfb=JI#P01}S8<DGG7ZAj;iqh%AlJ2HH=?Cl3ydrCH9eH6{K%<`>w>N!K>meaocjxXLE&6B7>)VdOjL5IT<^6Uf~bC<2&m024+5v>+MxYiGtS>M?E;+|g*U|GGn^lnf~QxFTHM7$Rp<8i-LI+IruL=Fe}Oy7FcmuS&ge(rGToIv3%_P_i>$`J-uVv#3}H#9qYy>|)KTrI+SgVXn@kz*`%O+`2HBkHJf#4Pe-M7ek^VSeL+P-h;g{!b|OPf#AuJscuY*zwb>@?Lx4aM|b=U|4sfRzErK(t+@->>lMokW-~vj0{;7)I0_xZTK@`W*$tbHK-xeMA$M@xSmnPYM3Xt=-N&Qf#%Ski7AwJlsKAx8$L>#^Px^7nraW2IV&ME&!Fw*;ea#kyTlui^;K)yl%9>@>gvw83jJ5Ytgp=3}^i-cX_5WXSr4DPAR9addz|aKjJd@)!<9K;b#lED0B0&v3CxdLvj)@RbSfQ1JKuXPY94_gw+w!M%BG7xdM(znY<%%1QzO3Q85<RE%DieB@hV2qKMlDsgzRi|$de$Ntc(LPO`Gyz<NPjSs;(jy`vuUj86#4CC4=J>IyW|jRQTik*w3X;yy*VTr%r#1)_9RW@rHs&dzGWWp4>_aJ#a2(7i!p`~C@i#l7L<xyn6=0Qxi24)xD;71aw&G4ZYhZbHhJZn{l+_<O~f}1(^*rNK>Sf0<Aba)>*6KcEpet5Igxkg<s=DPzqJspWp)W{_I*P-ZeAvL55@3kwD&JobQz_7-DbYCLcX;)uu_Q!0(ahskq*u`0MoFFblwiFglv4^%zNUi^>sjJ!{eSPDf&q>a*#~eloSiRis&YR2-_I%GuOK*G9oP)i?3&Rgx@-PxTd4H!>J9rL|Ov&n1mQS=|B}hf1~CSA~ZU1T>K8yK<Xd8f=v`OAzv5rg9An)xDl9)dM@&;T;Xr_YPz)qOJ$A&4SK}3KILIT!*I=GT;(O>S1&ejFl7gjh1O6w`G1DVkJdeSR!I=~X_cP@8}uy<^v0^TV6p`h&#FM6K*VotE(I6(4(Dhxg)j=)0}>!NmL5VF=<Z<rCVi)P4g~9+vrtJ&3(E=g=M8AydW{Wi{@<0Xe`c|6#nfU6ByJn}VJP1&c8yVJ>_VFdn%dRbqBPq;#*n|BUkm6h={m(~#J?vNqJD^J<hj!n7UX*5OwN+l6B$sDs<@F1qLc(=bOF_+N6Rj2lzrfs2<);IarD%!cN*sCX_QrPY$swf#-Q_U!T?S0m|x=Yony-4yEL4=dg}<DO>`=543oXtV)PYt2$KXrdz<U+z=sb`Q+)L;kd?!2l-d`Mo#219*#|~KBAzg55lYAD?;jfV%DzBR?QNY#B<BRcom6D{^@oB>h7$QuN+JovT%rsV!AivF%4{f!0NbcU`al-OBB%8(=qQ0Ey((V>p#Oa}C78afES~BWp`fdKmWpAeQDmu0xPpMF<~&E!Ek=unIfA1@-NZMfyT}Q6zfX*I{7Pb_E4GSjPQY@<aN~+Doy0o?Jsj>1AA2D%slO{pAh{cLB?EvnJRuKv87CPfI4jAnrZMe5S7UafO^kOPSqYt$fG@WXwa8^9nm@tN{RwH30wDPLDsT$#6#(;xrI@)vE4f>L6_{arxBwa^*w&Q)$sbMvDoH`y`6R6)!52lAGxW&&2#H4B5>zLi7;XeKWaw(UpL4DwHnb<QAX%cj?Nj{q8M<+tUcWM2SfyqjhBXjm^cllP1nImqxujX{d4#!iK_shEqbB4aD@~3@a8^w?Lf~GG2`{`wj{P$GT_@N2p8m>|Rm~E;fHj_)1uA_h-QF<vl1K6*1W<OO%=B{dnz&vms5derXqsg~cp=(dQ)H=&gO}|P(9h`Hz<`sTUZBoe2$GWWRbu{E5ZmI021hb<Mq-^doUa75qveP~)571yd~u4@J5JY*(PmG!tHf(Eq?e#Zb;z(T*+o(+NrVik;N}CJsqQ(`ORUu635f814Al@=D00d01l$u$Gva~Ejc%m*AHeoVXo4x~iQmseUx)`&NXIjBcYd7Gt1aUFM`&{z*U0@JvKDA^`<nre=FoT+)uU+oZ04QVj#D~7dk9Zp+oH6A{3Dd)7KFhvT||<3{6IBH$)_6fNQ}4Y1Y~N}@nrE(FgPNX65POa6Um!sbL*aZ@c!^p&YN)T;8cK5cuyf_t);ccro_T>=>XjcTn5{!y#3j%x?SV)=fZ#EUceBnL?o{U0ssfdom^GxEJmP<BH{!snZ5F{xH-n}W?X3>UWCTs)gqH+QEX)8aFSEVgArKGVX91+m>iiucGy@rho^xI5PFK7azK|0>$U4bQ?+yD4$)M5!MWjxzhP%iwv_G=a3-E!R1}Q6Me3Y;%1<<GFnFSbbb+0ZZwf?xcJf^m_xbGJ>h(}deI?N2E)=9l$gLH_q;Dhk$Nl$x=NBxw&w*kv@LT#~E0}XPPI6Y~98IyOYcHRKimNJhF^o8_;lvT7UB@|rtVUlP2DyPWtq+mH^+h(7z8nw^V~0?j50f94A`3d|BCML^o-vEN9k;&aOaG!ZHdIc~)+t2a<-AIGUCHt2@hapX=P<Enj%hWut-mQ(igpK{6)MjH?0DslYw^+f>K=Oa6S^s&awd?_ZQQ6HDo7B?cEh@7tdRrc>>5k$5KshBRw^|ss(RU*-JYh@Ir;6C#h~Y~aPw49*&M;V4D;-|Cj0>JEIU!SAOPP}`P!#ah72f>L+%`y*qEjp+T$>$mvE=0(^52iaOOS!;jH(#eFCo7cg>x6P#H3qdd26Ln|>u9c*S#7?L4uJ<2%I3BJ+n?X#&W~Eg~io!+Jx|S4l3dx0xZ}|2r9~bcSna?Pu6oO)o5TVjW%rh}-1m3yHp3wZJC_+_fvq5Su|CeZaaqglIER-I9XclIAQCm#!Z4HNpU4MD!63oy=3J07EPA8HWJb9L!`W0~d)kM!s}tqI+4ou1a)tRCoiPHg{q}I-lA9PdlT4+8P8PpX*bO!qpN&gc5w&=|eHm8oo|I*Y`5DYem~NDQ=xpWAq+$AS8fA?+s#%6&=j*sL?7YQ<ytr-YcuxiDFa^5*mf=*Z^=r%ffCnq1(bPw+i-Tp;i+`VNp8@c}*UQr=Y34)IwikGS%+S26eAEBu_Aau~Qd{WAN{>9}osE3I~f%ZfFOKREJC{DrwjFN`Y?DlO{5#q_7<U`k}O&XM~LrU^_V`e`L~a?^o@b??YcY9r!Zpx>R)HQ-{B|LUbyi78MAIQ@r~}(GeZMkdn(1x1@8LbGwU3$;o{7FO>#xhzyaanWgIe`r(30IBQqDH7ireg-E6$^g`;K#XxC*&p>R_V-lnLf7M_W9Jo?KZJPDKLj4mk;MR<Yx)-L99@NgP{W_Av6@U_gdJ~PyZ{L<pRc`@PQ*LiE5DZ5KNZRm~3we=iQ1ZO~FqO-uFRV^mVPv$lWrA%MD-UZR;<_kguj}OXcpg&<r3J^tcLNELJmWTsE<&TWm0PbJ?<BTS8B;$n>CfXA0AL9gu_fEKd%hT>LkO-D%isEEg^FJaI@o8<A4}MYV25G)jQNBw!5Zv+g!?2F!e0wWq>IAkID^Cw7fxhi8EwvpHH4>-CzA<arw4jV-W`uz_tWl~^38+K6ycWx2+%rO72;DNFkCa;(dK{iq^R*RWb!4XEb+Cz4!Uz}v1H_YZCo*8Mye!{h!z$i2Lv+x-v~dNATTa0@@9TRWzZ+Vg#IhYQ+mixCTj$LMXuIARP=-L!+hK*6X0P-RcsBL#@|(h{E9PbGS!1!Q41wq6@mU<qr6Bfo1w@e0w5iJoQiH7qq$CF>w7jcv{Zu!HEqZM?@sBIh|1tL(A^c~Q$~g<DKX~*IzX^l1qY8?hsh^xl?c>hDz?f|^MEJ|t}-NYnGv<Z5n>2|U-#QyU{f-oQt}PzWE>q8-!vF<Bs7ZhgkX8gVc7coiRZ)@N2>U&71G-9r4b$DEBs;c$+Kd{wl$qq8^@^Az$`s8EYPj(P2*!&;7+zcW37gR)kTni{}Iv4F8R+j`;orRVSVHSD!C{o3ckA;WqlGkaHR+Gex0_Y=c!+1J|j8inW|S@jes`-fZV?4=}&yVSC<H4%&EAU-2P|NI}>pS$X+j>_SXBns4hxxg>WO=PEQ}+QJvGAEER=z-wNROVTNzhDu2R<&dPlYhkIzRR`8A5zUyj6(09Bw8!si}{#ANuT1%eGhz!55Y~#9y=fb_PMG7d_0ZZkBIbVj2t_rhil7ng6OI_^jFd5IOJmsAUM79MSrcq3i`Zy=Mj8n(N3>W!OSQ-Q*`&NU}<>R!7G?&<cJ8Nc8sa_1sdB+1i(trG>g{2_qfF$vaYK2opeufwz2h(iAZ7zP*Ldcb<8(b-8uwi0nJ}viUS6cRzw~Cf8uRTD^SG4-h^383+#AbVOSQ&3;T*c@eyUChiRkBtRU~z>!!qw3(PC|AZ+^!XlO<om->)wwqqp8?Luz%34t3!JG+_@J@__)H}OQ*2r9kUMMzdG8RAkAPG!4Dn)ou~_s0zZ7+<^@QK$^wB&3c+sVU$Vw?;m@@UT3V-bY&e6Ih{l}%>faIJcg%vJq(zBU;5aL3p#dRAES`Tmc>p73U42u3-)iKBf853HZt353)<i>f?4nA9Y@jbdjS!7KQe<x4bb2zCvu8UmsK5b;wW9Nt5U2HMFk+&ut$i)wntd$mi}_z2sxMUXZn}sS6(Z*Ammb7VG|EPdm;$%5Imu10kyC5+Fk!$1mJH+s;Ew7h&lTebM`7oww;SuSfVwslk8zF4(n4g&<{G3Z&C7|~5xpoU>tLP0jL&3Xln?@RLPvhH_J{7dUw9r!36#v>LO76L{hT))(^?=s<<Qs&*P}<KI|dm1hS?pK7MO?l)bcyc{owab@u)C?j9v`*xG>MmT-yAG@E5nI#I&aKsDxJnBr?MCwYDUVKVp2yCXwciye=2hJYnS})xX)_```?+aqa811A}xXK8bIc0cDD;#)x<FMPJxc60~E{`({`9jZ)`0b+a!7angmH(E(rfRJz3LGI(jK);9L&WMZB~RlijG?anri-M?-8?WnH|T>_ZskC|3?nVL0`9>~WnxRvlJD?^4dyXc^!07<IG<(VQ3^$S(^GtCj0ZhOVRjzh>NjZV@7%XV=hj&%Z0PRla~_Q!8GMCf5|{!yeC?ZiXiY3&=yU(em0FvO-ldWwO-(JEP^p;u2vX$KUwprd0Y2h?nv_=@76)cKD&9et{@*(CoyB1=X6j_dpyMJ8%*kjSI5$voO2@%TsDD-Q3bf^3W`=x|C2+5EEeyje`E@`J90s7eGk)0;ju@meUl3VHbg!NJRuy~A^&9b=RW#EjYB4Wr$s`PSoMYYNlGeUbdfI|NPvWgZGOm|vSvGY<*JG(W->G;8`cuLCk$O=bQvs=jkF<oNOLe2?77=4JLue}pAa{$7_Kre>BGTz6`M!4fCNcXVo18RH%_H6|=M{j8+QxkGcGkqh@WEg=uGV;Z_eCCkB3<{b?hc{QOQv7u9_(a3QSEWZ_qk6en=b067x;C@~bXdBJAaDgF{w6KAoClp3})riy9pyZ5uVJ(9$)Bvh_mgL{5fgdf^+;ljld?n(}F9HaHn;@WC!I_&1&`yvWAuGPkGPb}0W0Rn=;!E#-D5z(f|06nE=_tP3%cP3@gRBr{-Ny;FDasyx7tZ6Q`+;s{g7*|=lC76GVsQV|G09qz-|9C<tt0Wul>{J<p`O>1hf0+@7$S>UYZpO!RWb*A3QivX9_^?hHOlHDcL8z-BQaUI^ikVAGian)nB=}=BQUq-Eb>TmzS7tC>1&D%+6kWBBkkTA&Kb?ZmyqcZ(&g>d9VPoWJ7J}JJH^q`0+ukp?5W3&IPyx>)~3~rP7=LSgMN+@odY<H;%AfBKQ2c}GaGU`Z5^be<iCKNt*v0XRphS%>@kK{S#+<cEccx)gd-5xfwo7lad(x<>5!`QOt(+A%DW$5v*kxow2O1us9-k`N-K3LXS13ed9@l7jc@>-9S8-o=yvYLxG*Fh3J+J@s33yJj~v24MWT$<mXaYapdz#P@eK6Xz64Qv-*A>tiwnwBhW13itBe4eq)+~=^hknL^s`Z01jE(cNPG!alYCLo%2($y*pVMAEOnRcd$}#3R;g`_wsEFyRE-)K+p*dS`3fgt@2sr&Z>gQn76P{l-hpLQuK?Q!F`t)g)`*A+P?t>96jBE(=V}1VCqOkZi%!OoLXetde!)v_bDDwYt(3|L2hoN`4v!m3k-Ne4@Fk?_#J`hjra4-vS?YbjlHgqG#I7fPC2=kgVBNBh!oyII>B|%Xg`zjik}Z!<L6^irfRE&&G;OBe(L~SHVGkKNC)5^Bl*^;$U2j?BQlh23M<JPcQ<mFpZv9K1gzI+AS*ppP3NO}dB%d9^8pCKpSIT?>C8lN$1-CHf7xww$Ihs~&Ze((S&OkVWd5pipNl4F8Vo<#<<q<>1?F%<~t+u#BwO`8oQJ2#8%Q1`CXq9Kq&KUvJj6&xyWFCW%N|=1P9nKws$K7+sjdIU7U*U6EfULfZP}1o_&c>_OmH3j2`$+mR%75|H!>(@_7K;L--*%9thug==083v*D%opDikXN5H5FD6nOo+XGfxx73qqdNpb++exg;WIc1Py73UL7oL4oP_lYR2B=>BjaP?DpR8gPus_n1#iaBAcfnh}SShx}DUDV6y6$=y_BlX#jfgXoi49;h9bN1Pqbuia%(rOPI`JkxUW-mRQDZAR>?+XTXkD^Dks+siW&oG&3yF1=ZB*o9Oiep74(I>~IaXuh5vNO)0&Q;8*CGZ$64>Pu?3f^u6?GgZHXfm|H=*nv^}j2xO7w5j3t79H(b4IfoDGwQ;prCI+$uttW2b2EbLL92BE{ud}dyvS{vT}U8gC?}DPW)SNzr7Afow#3{e`K6Pkx=}7mU;)`y4xdjaU3*dcT=&$tSBj0Cx!kEHo`WqWdbrfQQ^zKr*j(vqRlXDYaE}IF)Y9Oqg(Ji>U8VDcbq3l9c@AB0g%)&sm{}}E(?>z5bxvrw3&_#M#->`>Eed+~l)LCu_J;wcZkCc0k~*aR(qo5>6R{+swuaE85lkMd3)_W=DeO4N{8DaH&p8H4GQU8;;h1|jV}6UpG#<c1j1~cgPx1*E(%1P4Hyj!w2TKsrOciTX*zTiHYP~MZpvuK-2)g2CAElo#DG_1nVf43chy*0|MRceYYJ^AAgRO*S3=h!$k<Bova5P=<8Rk5j)JXqDXNOs_1)<{WnH*_nz+Ai?Ubodh=|TKqh=)zPfWtt;AO-_Oeu$jPQ^x;>X?6T$vquJ}a=BdzGk)F3OReE+6gEgXgy}oMpK-@h4ZltG?F*8XDhu4rdr>elu1e{BgV^TdIGCu<qBYEP%SYo25OLaPzCnrSjbX|w#I3QOxG%mj6=&8OY#jg_L1;k%($i~5J_De~hzH}{oz+L$mU9O|gExk!^id~KZnQC;7B7o;|E3a@%?>Zc;F?f0T3{$6GCEdQB+Q9ec{NLK0_S$X1<0x_fyXzo9bkpM5Qx@5xX|$}Rco^=rz#OTC5C)w<JDuJwk<%YyWR!!U%z%TShG5q$ryM=u<P6ys2Q@mj-^T?A0CY4cu;oI_|MxMGc%qK8}?IB1;e@IA%U_$;)fsxKOuzBgFZ#A{XLhhRDsj}BRvSb;!*i>qD8E6>yw`_PzQ*KDVZI?N5W;A`;pR60Q3}uzC!fk0n$*S8em<w;7OXrD$@rXaj+|69YEhgEvyIj=hsg|VYA-eYvVHbtZMYwsmC~eXSgS=?oZ+C+h;$i{jC#Mgh4_kgES_hmC-Ag5OZP21MP)0nn*Of<N^*uQg{$d5ovdK<p3LTR;b=7P@jS^FV_sI%nUTbs;>kl*#rxL@O;S4u!2An?D%`A{|mz$f&|GCIq$Jy>Ir;9{C@$Hsl_As$XU=iLFim#9$0TWx0458<6ca!%?z_g36#HgU5bXYqT11(8&xH!&Rz-$r|kRBHnOtI8Rd`K)WX+)1*%p_E<f;_PZgw+ZN1!_1!2>F(1DPgdBqmm;R#!c;lgw%>>NuFhCGAx9SXS*+Bo_3X^F|eP4_`I2m*WLg4H{lAXyyEjaA`In@tzah36*yG(ewGufe#gO51{XL(*nMu^qAco@ClCZvBqW*$-W^gGPQaR)JJDtxzuFjT=7`(-;M7yak4XYLgo*gm>c1bPNlo%roe%aP$f!jcguCwY8}J3`PE}mS`-SeI=tGDLGnxfaMdbq1x#qh=MHjTZYGS!#D6yydT3HCPv9}t`ifJuw7-YhU4QnO6c7$qTFe1kpc}7h1$dn0md81<bA7IULO8U=HyooA<vt4e3{%PRiV+G0s8i(1>Wf4H`GRR_r#+LA?;biMKx76_F^9DNh;PJ*sMSqCtU3Ug?qLVnfR(K6etmnllpPyE}&*?TW>G66~TvxR-R;wVCp}8)$PD6h7I~!A^Ca9=Pjcn39DD00qo6D)g~9){J8g#@^gJ@-(X{otMF0a<_fej2R49o=bQ9#uUdjW5yLHx<`59juHAW<pGCz4s{QBxNg|uwTw&%;+|bnlPixLLN8=M=`iM*uRLl%5RO$heC26vqsfJN#sH1`lP-JQK1DkhZ?2MjNQ+~ER-Wf)(*aGP{YDtl;Fq}`?!VX$&XC`IfQ7#!&ua19W)(4>9xvTL?<P1G3C<L0%<tDbf0U55s`?I_&tYG{8*xi8(Gcb4%*7!wqR^;6Hra6nQ1kM-M8>&X-`$bTNUbp(u_*G7JW7b$cHt(DPN%_%I)<W}G*;SX>g6y6?W}rz28;WXxt)9x)!Ce=U<9=At@G89UQ3SD-$3DK<nQEcfLP4vw{HLye;=|OMlqR<WYi^0g&Gu}?C(GQat)ah5rE_A?atKKxFSEgsVyA3$Xu8;yX2FRS^$$rUG7w*ZcIhn(nd!j)ZzwO5GSZXiD?i=lHOS>>;AK2e*_>&b0EXtJE1!ebt0oJNDN$i{0-oyZeq&BB;Qys)Qz?+*>>6)&1;Kl?4ZGmlye|JH+yX={Lao@)o+JVSL)N?(T7DnmC0==uv1<2$Gp|ps_{sn})?_4W5whZG4f;-Ql}<fQq&l)^OX{t)S$$Z70mQ?J?BdgS!O^}6of)+SvFT7MV`%8g=C&OVF9@n{Bnd5XpRq%UQqaBrPm@?v)+<iBiJq2hbhyS9@nkOoG$LKX)y;|DT3Br~vbW_g>S@Td!-bp;W-N|kXF;XbF6DCGP_dInxU+OrdaZ$w(u6^bg*h@p5sYSs+U}|jz?~#_C>!picC%VXixIUu7nN#4c!O)y;d{YxzsZO2$!P{5j~z#YmW2``kX3Tt7b6xsX_us~cJYYdxo~&SqED)q1uZM;f%rEaedWt1jW=VChqogJaq2#t;9*ry=DW%qvx+T{`F?UNLN`7&-#3mvq|BV+E}YgXx6Oy+_)73dH~gM?e69ePIINDf$3}Ene|RVJLw_fIMFh-I*mlpp2aWTfL_AUrVmJ^`He7d+4}tcKQlib~Qwjz%SO$=~+>(V9sujXRn*WU@cLZ@GQ1KCRKr)>L5(IyrdV3#~t+%k*npEh7?n>~kDCfsExNGyUR=`ePm82N(gJ5(C2w{Oz-gX;!%NyKkl2T;Sc)<u3Eo{f~Y(s15Mb&_V9D6I#U(|n{1+lZ=ljH68qz~ZY|EWdqQf%|r#Q|OfWhY${l;?J;j8cjchn;o#=dH8up~b^1Sd?V$YNC>#!_U+?0Eg-t(7@i9M8S%ci-mg9co4eOSC~8q-+ZjbN}y5}<*302lU6rTZ0UOpi;E_aL0welSL+G(fYR{6d%a0fm&*>3Us18veSB@NEr`Tgb%S2@lDLgO2W~M242~a(_I7cz5v#z9s=t-r;-2J&HK&USm22k*_}~C3E)3Oj>OBlIqi{eK_!4UBARcAnMX)r-Oi(c%72H&?d3l06=T%XJCDs19-?)kc^Zt8}5*Y0d)>1K&4(F$+bTkl=w37!(`P|)z!&0gm42j{JnUHD>=M`2Qn?-I7HZHR?tQG?I1wS7TyW}4>7A~~tpx=gRv<jj`hw6Z%)w=$p#CwPkl<V&f=JPtlY!a|!J>H>5RUwK6tL7n8)rPz;2mT+;$f-r|7N;D2+omxH)$zJTYfR?!SW3H9QNN3rMdcz0FMV=uw<5kbB2L?bWQt}7UjwUBIn>W>qJJ1fCF3+|kH9iOvKi4U9v69MKT<vfWM)8etI8iT_dO3v0on2d+TaSlShRhsF4NxZN;aP@{Z1*M#`GN@#B5+|Ze!+}S64eScJt6+sgI>b;r;eUZx7T<>b2sadcWTz3c81^0@`=Sp`tQeT5R}yOk-P#NwzKv$AugCo$QY<#MdWLfIc9gAK;>7UL4l+T=K&r+4l!%P>0EE&^!s(<kiNq*G`KSJou5?av$=o9JWj%B<hWUE*ph{=#c_3yDAO|mtzRtFho~766p%Sk@A?*FarqvbB;z1)~?2J4^snlB#*xmwjj*>#h!(2s$@Rg1|lglQjdfA9Ux>3a!EPPA0xacQf#BtP>vjNaQwypxj71~AgHCHyrV{|S;l$bLSb@EHZR6eBRN1w9*=F2>-rQJf)^jV05BaR#9PA5XKx`LoW3^PW?5Kg3lkt4S<E~kzxCTqPt19H$rL8bn!@2<It0j*<M>UoS05nlqk&PiWphRD_A{PZhmHnTSo&rF9H+<HWA`M3L4zJVFK~D?>PmnW?s19optY$HS&+MiB{QX{TJ)QI`gr2Ff7#3f6h;&*9zjjcVqLrScb3Mm^+L|}P^2iQQjew0b9+fYH8<h^Ak>y*(^BY3Ad~pQWlJ}Dxm)e)sqyBUDlf|=pz$hxsaO%%BLX>tP=&9Qg);VlDY$<<#4rrDRle46)sBv*5PZ(AUxQsjCVQhC_l>J-6Y88kfICob`hdNb^SU9sSarfJR2FGdfBDz~!e4MiGrzR|_1B7>)MF3LM1nOjn~W;zHv9LXWB=1SErcg&x007nl8CWd$+!IWiZBrCmCWYV>248FowVKj>DnoZTm=4DE)LzM>!UkLo}B+C8goLC5)ecR+^DXdAn2xy5{d`{w!lh-o_5X9GJtqN#?LGHpbp?~rGs_i^z8?@78Vb~N{owd#tBbB^4<QZW%JUA<`hQ`^y>|mjST~?;z%e#N>iHcQFe~9O$UjlcFTBs@r5JX3fqiPaBQgBxFWtfPuUD9=0|D_h=*>XoH#J;0#PGzVTQ;t=ceP1!OVctW03d#jGen*hb8sr^S2=?{r04Zub}q762zz3_`gFK?pNHMzVnx?5gV)J#?}F)UJYC^0#4BR`yFuzj;+_+D~0Az8lA<~Z_^wy>6N81&JCthw^m3&_M=+qKM7zGC6zTtk#-bXz402NB&2nPFV}NQVRhajP=}3*@gjb5N6VQ|esJjWzCdM(7cQToDelQqPD@x84tGPgygoW@I<V=GMD!|JeLrflmrqPgcBP}yYxw9*+JRE{RQ?pJ(sT?npwx|I=8x&u$V-#&6mlcU>S?IEyld%jBG-`EixpI5th}hUJl5aAy2KK+^Z_Gb6j;IPb?#azpPrqgHtLMBol|lx;t2ri4<j@TLO+o2%k%(n6qh?M2hp?^U3t;Yr?++<1xI|ZEsAd(Fe7;KEJyHREy<ufy{aNH13}VueIs8LMwo^r4xOPk&1t|T>>W!*q3Hc3h?`I5krKdIjnCg3at+S9rS2v|rZz>mY`g^;??u)%T2f+Bkw_82MCS5}!SMibefare+FIZROBQz!shA)Iq#N@xHEm^i{}-u6gg+dl*@8XbWp6{&?cHxLQhQN$?n`W6CY*Ha%5Y*gLsWWL^DFJ`8Qs$9ikF$;ND+);)YQ;&49(?~yb}rHw_vXgbska%75-iTC#DoJ-xhvA&>t+#JAuM56ZhMmV8nnke%`Jf4|ZjR2t>x!`ipOXYes*+Zh67}OjwEHwe^e&@ZAK8R}(>Pf-St}vo|k!<Kztdj;p7=-M2DG18l8C*x!$R`9%dNLv~YKV9h^e_%idDzRERpwRR$h1TY0gngGNKcXp|!cjnj{RP_tk^Aa`kgp=3&oW@`{4mpkw4FToOPmbh*ui1(skN?bF#T&~k{pWPZU~q$LFea|C4w~3@?+2NgTK5(wKwo<6=?klOZ8;iW8|w4rF2<7e?^S-G<@Z^VyIIN%8<-2icKw{z+1Qu$HoV5uM^hbY(zB~1J-4m$@KF3?=+5w77|M^A62m!tRo^fTrg+?@a0P<Ionm&E#~z;j1KaIP-|CLN&*%shCB95YvQ;QjJj@AIAk~~;)fM%sPkkLZgv%OUjBw~R<qNiPISI3C)0@qV$wJyLrn1qBhcLdFAXP9A3@B1%)m<x(5rN*TkksCGtiloPlU{-nP>@N~!<(%KLT53TV}miR_Y3<$oML~5c8c@uXrf%2G%Xkmg4+aS;kk}g1Bz503n`&tZiBb+U#CtZrBj`_eYYP+v`6*2422$I5*utk#n1ih;I4_A<EcRuHwin?02fFDABi+q8C}7ROV1bCsi>JxrPKl$Wy+CUISJll^n`XjAHhQ+b%ScTEqy4rCWY5XdJL+pnf^FC^2Q2KRI#8?QHSWb0u|vgqI}Fv_;nUCNgYUmY}H2Z4B|GRDZq2K!*LsyjUfPuO>QL!b)_+;bKVawI%qB2o`o{&1N&DE<IqOr&e|2wKapa+z@j%MMw}IHnU{!}*Jv9_msQmFsp|au+Ft(RtGjNPgL4_gHd^OuGYx!K`uA32dduj+@)N}_RMmd(pEH_=6+zGm49eE#FW`2uxR439#J_h~ZtX_dboExcl45nT3yqXlC*`0Vtw5b~o~qY;?dK)9owF_u2zfITsqUOafk?GXvno0$jrdDOG*A^K0zf`GIXB=YTTR8GT7MM+w<tw>x22h?3LOX_2?D6s9^%s%51<+O;~*SM98^Irv(33X@OVbZEMQ)xREI5lG6~09uBMSYkR7lmJ0fa)u@_nUY48c_IIPDy(maOCm=O;K*Ct1?o{%C6Uymr_>o)6&6oUa+4uyN&f?Tezwz;_3{oPWpgjA-$F*9L`=VTy<B3x_7-;b`)Ds7_d7?(b%N8j-ZAw^vxI4d@=EG#orK6{X!((_6ka$&Dee_x|92=yZAjzu)a{H6+f$E42tdB;c8>BP+$hWFylX)6e^x?Y)dudz6J_a71ykXx{60j#!!fqakdH~%oMP;pgL6Iz;q>@?oUfbKdEqKm3;U!9;yL}%~Gu44y0+om1DC+_=nT6#GC6h;Z8pihn;-7LPvVMThk!|v2>&fjQdd-+i0D2Us31m@Ekw~h%7w7g?A2`u_upy>Sg|Dil9*4Sk7)Z3AN#g9AMKQ(2LRYLuB!LkvE8sS)V3>cLhQlV>3s7L+EkfFoLz2jWa?o-&&yuz4v$lODyDDdGPAM&Dr$EOSLmq>fHf-P8}R*QRbhfnAa`O?e!S^Z}}@hh&)V8*#dF(m(~N_wpeLWGeb@Dt<`6-LYr`X%Qtpu~>A82nksE%?fk2NCF=VmJ#iH@Y*M#D`r+Hl+8H;g4&`VOSBgi(CCtq04sHYSy2jJ`Oq^3}a2j%p4@i(-iLzNPEmgo<%Mb(=^`=wyTCRwh#>P(LH2024sb^fuN)r#pO(*4=rm}%pq?sGi~rpNMf}b<Fo|=_%j>dw`i+5kpF<f^r~+dheKqV5$7|)+erFs^I;@yiMdxKZ6qoRVwKHwBxH4MQT++F#W^^SFx(oMzJty1F9z9y+^?QQzRS<Ou<T-*A7`JZlNRNdqM<V1Nz%{;I*6)aFY;wnyE<ojuPT}qysRUA7PQ|O@T#(7HM>sMlEWK{=0nv|tw{(QHH@Vn48W5}yAuZiFc0+jMKQ3b#RKv|ngxB05NU+TNUM$n@vbbvG$#PnnF?`U=-~XmC#5fr!EY%IpHQ2sowKv5WHu6H=8KeWp!ZD*i!h5b4|`!*h0^0<m&NU}J7(s|a%eRi`X{<~mw?tv$7kCcT!B_v`2)<+y+DZ;c%k+kHv_3!39hdt)6aU6-XzniJ<4=J(qbIUrz}U_f^pRSS;?Pr)-S;Q@o<yDku`uZdQ_$h`-L|$F~$ZwEiGRnx;e~N*RTOwi{A2UsPWb@z!=47o*A!m@rehkU)g>>h~kmU{37qxmIC-1<5ddz`LxR_TA2k1YLM$gB@#Tb*8`Z9%N)fNAvUd4wIThQpJ(u($DX{$@yMT0#Vi@vsJ)W^IiSf8U$vv5ah^eBWyh`T;2|P-G}K)buTY_qE*7NC@HXh67ek4WYm4FVG|eyzm1^m5VlUB0b+B(20Hv10TxTtA8!fcT?XobH(>tWf@aS>}^*>o8gl=&3mlND<S?)~Y-K}oH;V(yC5XS&?6yhsluDr29J9Hci1mKg7_j<N`L4LMyboriFz{UOOfGhGyS+z9?49+an<NM{ygUp6!q2Z=Rg(Dj)#=#1s_4=c?KVbyczqtxw$V5JlU0AB!ziHV))s|`$9+7FF>yb^G+l!30LN*}`!iX|+8I{DzY_b*VFB}ZX6Eh<rqv=1ba7Z(LI1M?bEZtPcG^llG7)7y%n{_Xie?d5}*~S7yJ671_GBNXx7C?69Y}0xcP>SFfdDZolNS*&3-{N7#+Wf)4RYAfkidbwVXoetBrkmazxFGeS5F#vY1?>o{kqnE#1%S}RVx-N{93xKDjl3$J*mKC-+&0wFB4SI90cEyN;TkMY2@R34yHpz2Q&aShiAOuA>tvDfip2KqIfVi^FquYM_3c3n=Xt)hQ|i3{AX(1MFUxUYHji~1PO}T!jzhCN*%D5HtHKbraKuJY4Nn1GaBE=UH%a7m%qD4B@HrVYcfH?9cR=e2O~i{5(C*rJ*4@Un=&0Qg{wT!TWP&Y~)+s~TSKv1JcqTsRlsegfQ{rW#ZE!op6qy7y9rc_No$2YLgc+rIl*^=XBJ;m1|Lr|WY;2$pYg4G(HW#@;mPe#U+MWl{qJR#?!TC?EkRk)wv3L={PY7}oK4FIPMDsJx+T@7g2;V^!KSsz6VX~csqM7irfPq$%1RIE}PxOy>1n46iHOD$nz%lHhC%r#8$wvI*6bGM>$PO7#mW=;<Pjd#MtDIc#)SJIAkEEGwbqsN#xg)~XnNl&sk*x{Nwzy>*icM|u*WoGL73W@SW-$*a!z^|fpTF=$5P_n7l%_OAMQkdBDp;(WFy+M8SLgA=4*a#wu(!u0R8+-jGSLugL=csBu2eC)y8?6K+3isdL6k#ZOEApx_A7TRDihdj^M3)50Bo*>e+dq4m15Fj^TC*80gZ+`k3G35u}zlH#i59e?Nk0ZvRV*X!`yFLgHEDx=PuWoZoO=m1qmXI<@E6tyj$HoEAbBqT9NZZoIaZ?XRlcFnM*5Ho@d+jY}ue?^1YKZ9tpSm_FRGz;te_}mHq*j_s})E_jGxcTf25DOxO$nHB_r+t@Ml)Hcpj@YP;syIHIS72#?v7e~f*m>NgboIOot&|IR*0IphE7V9}jpO=_slzdxrDt6h*8k%wVgK=(6t?2Dm+Ea6WFb;qf((0e!~IxhU90Ieb(8Z?4B*zQenFgs|@=8CQ`5l9V?XoII-vJo1;zIl}x=+6<eHx6B~BbgC_eDQ-bC$|v8_Czxxy9h^r`i2Ep>WXNds44y`T9+f~5WtMvb4o_wU-Dlm<SuRUIZGlCbPxo^=6rOsh~P9k2=rhmn`nj$VfK7{3Y0%?S6~%SV!jEPX@jq!?^q;yew&cIeU+YsWvl$JCTIQA*fAq)Y~g{g+`CfW+ARi|zlIm=0@fpn1=N`y4JzBG`Y)_*SvbX66aHqySjml~@gDU&Gp!(<9}~#HqqC^l(rKAc`NAbSJ7mgj5R=C?n_{Y1rIZ%5>KK0FBTC*bi9pA}-v`3kKzl0qDtt1WG_<&<>qz%|rMV^LZx%Xzq(l7v{zkxZ0RnmyoDwe(N)PAQ=z2<c<Pg&hD$jMZB_Y!#0g_!O=xh8!7A&V{*iybf8$w1;|Bqz=KgG-H)rs;w5-{{_XB0}56K*~W5{s@v3QDxD#$_lL-eO_v5FPoU45I=&$S%<+f`_=y3E@y}$<-g%>?O5XfvUj7WUkHe0nUmO6g&jT$^{4kcIu;q5mH6{Pk2~1XPS0av*?fG#0B$eSI3=^Z*5rg!XlV?xkj1{W&!=BU5&-<Gke33)v`czoPrjh`f!#_+qLG266_G3S?#{AMLk!huR>q<`GkkqJ%EO|6frN+CIJZY_vdYKx(V#46A=siiO|Jy<31BOy={c9)%PqV=B5hvNg%Gq;vO}5(sf%x0@;0ND{7b{NZY<&zC8D54%RgR72;XZodj^8JN>Ib?uwThG*$*EmmkX@J#JpLFWp_Z%!q<h-;HY?Z|!WY-S3|uE(he4n~fA=*LUqDt7<f%#qVZWN5|OlW0A<0`HbTzSnITM@b_JSN@${8<h?9#$lWBaS*+ik&s!8@aP9qD7^2gk>ck2q)#r6dqq2hA+|+OVT)3;7t4r(~R*pTfGvSHXGgD|*9ae6{#XKvK7^46&e&Bk*y#CutT37{ICl*3T;l6148u4WW%DvGV=nutbpQ|7+>>%jgl|CtiQS7YIg|XHp5Qp3ZH!le`G(eV<7pks{+cUi09L{80C`fYLFK{oF*pgOhy~z>g7q*o21-L6+9t%&l<y4?-V1VUj1jCnT=>+e~L?U9_e+r|9qCrdG+`m^Ct&hZiaKC_CJC1t+HQb0{G!53!Lku^D&pLQUr%;xitu<J#TOWxGZbr@cv2a_P1EW9_iRjV%c@}u<*+(_weA?)wTrpqcZ=>#w&R!+KF}lHgmK1w3$G6u$Q-6f~)l-5HP$GoE2c@W_K7~@eQU3FVnhZ6Xl7tM#e|2MJ>OKVl5gQTE>cYVXqoa7F8j&cA6m=!mbBB%c(=<`hY}|AgcMMHlf;`s+IQ5-w?2URT<C#?fm<=^e6~XS)G-{R@P;>Na4^wR4viFUTWFmaE`-t)u0I*ZlvDJON=MJCpVs0^1xnHP?CwXl^y`fUVuK<-snv9g|h+W}EZ_Uv8ZIv7<D_oF)ja0?hj3RrDz{8md8m0F*<B^XHt8*Gf4YbOBzrWIp>{7jW0nqj7E&s@`;3HH{V8UEWx)dq;cWx?3pyLOXD}f~DYIQ^-Q0c2k@2#PfPf}_>GkW24X(pv+oW>6+-@RA{;k{g(vb7qk^c%PPu0LV&`xc%#s1%HfnG5r%+b88)Tcw($k^5cgCBC<>&UvYF!dkC0sS$1f#Wg4<XKG9|>&0kwiIOSJe+rtrXO8!-0-#v9eO#33$`tuILncGDsz3M$mwD@~QF*N&P?4?>X$K6ii>jl~*j2yKvYF`^Uk$)WJh~~9g;xyBRIJ?ozV&Y4oUEq7r&1j!!#$Yu{r4f;q!RPxtn=^hJ!_0G!A|Jj^@vvFtu^Zhmqjly8pA~@IH9PclBmm*@n!O6KtJTm{Vms&h8US(F9=PCmKCb?j$P2q=sgY@+tHPh!;k>G#R5>y?&A!@%EBe>5PL58{Bal|EIv;UGea*pZ&7|xR5|b+TT|LFVNOvy=Go4xzCdSBl#*DC!xkm+P3O$HOD8WxUl#36dSLfZgem9N5|QrL*p&?o2tU%F6ZqnD=5UUzeE;=#B9)s-`R+Vy!Twv3Z0bfx6}K%tWkzNgn{l>_I~;C_6eDu_2Cow&lE2%Ra}#J`wNT}19ub<X6%fMeG6fzy)k-=~BnM0mTO>F0vKMV;>zGOoSvlX9E%lLa@A!gvP*S*6R!Ms^<Z<8wY`?){l5hIv4h|9{2zf9^C?OwR>=l5{b2`<q7QEa>tcwUtNzg1ZCVA>X`3WcClD-+?a{UhL4-pl&`3sdHLYP4fhC5?lEn7LXFJ|Bl6PZ%<>qn8&qi4Ju4gM`BskDbC_W~h3(2!ak5Xh^^T23h<S)_m{$r$L_|EJpyH6M3bRMSR~4EIIE&xhf((wtZLn9aQC1f8(EbP}?-3s$U}vv@B(-=^nCfS5Y5ND4%(BIQg7l~53hNCks%ulW!Ph>8s=nc)Twv-TpS+7NGI%5&D&v4rBCnk9+MVOhNkDC^P#IA@?->FC&A<c`=&8ND6hz$#Gd9)bq=1>%`3Icx#v=}_<|dVDqyxuu43b3{v?1_b&3E9C?Zv8AiLw2SQC?@FicZvt8qH?`I=+!laxk8+x=AnoPN1$!I7k~9oVdr=#%N3~k7nf`)Wsg;FsZ4My?nv!ZKV6}Bt(NvMY{;4$9nc5aRu?w&u)lp?|7V{Bmvj2dD*eg2B{xJ;Xtph6DASq1Hk~nPuUz|a%W{|7pzJF!h-JiR=7uQq-7#PWNeT6>emp%hb!^~iBXaO_UJcswsgwzMn3i_t*?(W{1(px4XLhl60;sL()70L`<0;K|S0?|*V_Rf7%<ovFwh$$CwH^)T9e=Ubb@!Ba-+)s+-*Y{7H9~SCVO$~sh66OkTmDNHSqEuGf8y-$yLVrrBwXl=os&sv^W9s<{v&Yrxv&wge)r~66$GzW{_MEdifEqz*T3+gnUt_Ix`#(!9WyMUQYkaHI#<XfG-lz@jywl&}>y5p>(`IFL*uoXx`0;+ndC~c}vELcJ<Dzx?vW-}BgJKP)5}$BZjEsadnboF}r`rL~Ua?Z7ayp7Sbz76MXN%Z?vVAO6GyLV0_*9>S*Hi$KHaU9S)A#gohRB5&T6d>=^?oY5+S17f1SzSyxtyW!FBn7TF+)CZCD>g2>$ZNF{8aSrQMb$4Y83S>EX4EfQ#adPSEJmW4-~OF1&LMiwmoORgk63M(a|wCggtVjtd%sG18%ansimeno8Hr#Vw9%r<jI)}y>L3#XDsZKt)F(b{rXH<qrl1g`opyCwe`AtmV#rf?i7VS{0x%72ofO-FroR-=zuMn7-6!EO_q^CU(?u`^UmDUOzc;M<da6(%yZdYF4U5mBjsGeddIruIjpmt0vU@Bsl!og6crz&c{pdX?pNyW(E~pnN_pW6^UGcNKILsEx5R_{-8Ri&ODUa?dHA*O%{14a=lsGBu}h(KU8_;b!Jf%bIOG3APNq^t(;7LaP|HW5%ve(5bHvj#8Jr2pIcv>8%Su+ZG;+*NF>|~*%>SZQMQ#<CiVznPt!pJ?S-H0Fv<@X_G@_!1v-zHmAA5U?P$JkMfd|t@i6&)9B3X}wsh4v984HclT#vN(7o&4j{v}E*6QLf&;UEN2HN0psR}zHs`0^q$3yg4}hxI!jI{ki1Pay1vSSe@0s1O87H3dtUE+hmW0|pcYy^=5c^ZC>(+fj;gGg{b1-I5&~$&G`8jlhSiOjM#4d30O3^EgkoY$Fm;O>v-tvozRl)Tx=bVF4M{k~J4P33)!8a1d}OkJjC}JGai=BJu*=9=QNhqgsYqIZ+u@NJ&#U3%QdgyP_b54wY3>;hb<G4<*Atc`T*U>7>$>BWV-lzDjy&qhg-kuF@KP1?L0ThaLoczki!<XGiyU{kT^D^l?>bwEwF1znrsUhnkK0=hHqd$60Nh@NnJ&G|1E~l#*Et00Rmm7A&M63&x2UgQfgmpZ*EWkc(lNKKNWp$_w%_#_#{Av?UZFuVJ>Z52K-t9QEd@i0H+X5YXw^v8U}e_LUVC=To)brq}&bETUh7`%fx{tKn5iC6$j$s9dPsI|P90zHYtH;^l2DSyV|?PHmJh+>4=z)dVth<xU<U5+Jc*uU8-=NPtiQ(0>Q%00JFOj2Q7y-V=+aAPzEs$icEqJ%b94Y7i~@!~|@VNAP3n52^+kXsFsoe#@hrwWowdH##=r<=~!xfsBBK76Q`^2rQT!GibmfMBT6&cn~)_stPVXNP&YEEo=aTgbYj_9g(90v+$tS3P8}I-EhGOJDBpro=InCa{1u0ZYNXzdOc}#x$aS37w1T%4<{BU5?$QKgJl^Z7K$W0v8ceDE4iXyP^h@5kW^5lTvk$CO3KJY1?#_HeL|5Tg3?{$=k?yYP9BDR2#LhbnDt7hKmGk)zwUiHS&#MmGyQC$!<1>}IH4)=0m4zDW1JpSa?FnQnGlv+EbKa^xrIixVXph{J-f=0Ig@dW<0KNb2;`MOI!>HuBC=3duA5eC#w^siJBLh>(o3}(xGv{cy}0?oW7QE)hDfL_%AHD)`iQcd#q4Tt2rZjlYG>8onCggcsl@kb$7w3@;Q)$Kmg3RvkvpD>Lt}8L<v0@044ewW4GNqQ&ZHiua7vBiI3?HN{JW>9Zi+g|CmMi=(Ihb(MUqvnGI7HEw@6LOqIMmnQGQWE3m68S;Gwll<@Vp$#H96euWiV1b__)#a$QB~Twl6s3}cLQ5W8fV!5;42vQ|)(vnm)aGB2ovm=alnpUxTWzx-IKjInY!^l8HqgF5d(HPR<y&N<@*RXJ-{SMR?SZaTdWNAGC8V?F0r`FDQ(TyoC2C3_eU(F<Hny&Ckw=@wEAYhSwyyAW$s9nHf_da_;0rdcDcMuqi1VzWb-V%Vt8z8WFky{|Wo?{SFUM_WplZK<pGJ6_{D^*JYf`c6_9EA}Oh%joY}Lhf1`ltW4lwi;GrzSE%QYyLw#e>b1JCzRk~UfD^(G{k*tbBUalL(@Uqm5;AudE5DhZFj9P=Y;LC@I^6n|E??j+^*Y|VU-eQvW#&Qb&@?^@#}X;%Q}v*N$5JHFVuk-*RBdN`rbv=80(yAi`iq2-kDNEHP_?2YmG>x5*Z2-ms{`+X<8sC!j<bM79S|N-mAF!m9ggJ%TzEB@<J>X&ZDB@T1>2zW`1Vc!zTKj=#JlU^gGH<a~k2pvK@uGzZ{P>K#eluHYFA+R3@u=)A@34E`u19tg-s)%(8-6{};sptMWi^&Mgw9IUPA@eV-ieG&!N%5SC0R9VngNxJZj|1UPQ3)SalQYsIpw>4c3`tT*~jei0+}$Rt^ggrZ5<2s3(d#R^u+kJH+%WTK{4ud~XB`7>h)sl?4o2{ubmWc1{s@*q}WbI1o`X%!U}(1?wo=OZ8nKpjCANW0PlJ>Wfh9KAr30BMkG#RIueK(N6B-~lyK4NKo+h^eu`@gXBf9H1f58_h9-#N^lp+00+T!ZKlAVLu}u2Gk(A?L+DLBY_G*G6-zc%pjeNcK6t5wDFAPQHm=?iWDTO>Qoh&rUtFgM2Y$QA@3;<EzB)Bx(TdJt94n=<$+S0Q0}fRj@fm0MmjB_k<OE-9?99{)p%XkwV@3-hu!OvA{i7<PQO^WJ-MIrxbi%ncJ!%a-t)=RB-6xzqLWCVTCWq3<4GCCuilyWJM|Yz!z6^x;mm{Cbvn_=tWB(wNYOK?<Lay8Z14T0^hqlJQrq@@Pg(1%u&iG3obf4rt7#Jj(C49G*4!wisyH`#Xv@a0$y&dPp8sHy=U6=5`>*`Y=kvYdvC?+xKm2?o$;Vce$E&||_iB#J&IeCe>BFk?|051>BsB?}Bef@yw2y8Js;E%WFSJq*GMl>cHgn~*w&LN1hfjX+^U3Y>x8(=(admRwB44jslgo8tj3=auM5pQfGDGDSYHI5goigKj?j&bUa>ixSHQfK+%b1s4$4{SREAu8s#BE&43nsT@luxYvfeX$f2IL=WJ^@CHNaJHlttrQ3u3dE98>+c>Sk7SFFAEn|7In<l>C?a52`^8iG?VT}`An__Y6BH4OosD}mGVD~C_Ahf6Qy4=mZ_P^q7`7c05Ltf6P}As+5fi6DFLZAs5IG{B?S}-lP~}r8juLY;dn3@jHYQCsUM_4NRx_B#0cY+s6Yi|5DY=$2r~$j0RkBeG)Vvw8HAZ>4^GQ+QZyk_v5<q7o}Wij>OnD_wn^ej6yImjxiOd60Og@+lhKm?SR~@zRBBUz7_11J;?pzlQgN9B@%m?S<pP%;Rzk=_fbK=e^BEZ0#RcnZ1|lY>S=6E-lPxbFl*7S1Xn7;CH8(vb8##oX>Rg_&TI&A+hy}qg94#YaTu26~;5oDFkYcck6(9}I?Y6rywoXs4jewI~dKFxbK8I<I+b$%za7=Zs2E7|2z?BAB4Lj9MmKnHbr=I{eSuUlUwp)f!XvViqHf93iE|I9RMd2j*;DVyd{ff<~?nYa4!GER7Z`(w$8V|n4p*n<(<*irka``<?QgE4RL=AN+{6Xl}!jbku_t_#57HIyeai70UbaivC>4|SDUPCh3_~nzU@brXoCx;7Jdcb0K_UDNb0HyG|QvR~Ryd6Rox?#VIylu8UZ`JS`y1Gns0fPcUkP$c+*7DRZ01*m{y-X~t7Z@iczVAB_c@Dszn2`xAagCt^uRF*`G1-sGBgU>QJXp~#q#zeTp}u>n6;@INm^I;`%Q;_CF75bH{ER%=E8PFe^eaYP@EkPpZc%E1BmJ&?-zb*49D8ogz!~Dq1K43+p^d&h=(8RJbtv=i_WJ7HKjxajzoiN-iN2JJq@~7}Rdbn^MR9F+<+ZpqvKCUDBsL?}suRMkR}qA#U`InY6DAywONgHSUa=r%s`rbxQcwg0T)oScZQBkOtkqG5%~xgZked3u14hH2o}>DLWi{U5O#pb1YT=0SAA6tqYuL!hEq}^M4J=V|)%I#4m;A$6qi*I#IyO$lt8X#v5IX(X5qLgjb=hwXdD?-XLnsCy3iz?_68(--X`&Izw@-)4<~_krDmmki!?VxD?t|U~Zij&G6=RZxZAz}BML;hP+a@9;CI?|LSQo)bzU167Hf4^%+DPSDiSI;bkWmK$g{~^`u)|ooxe0_M725G%DHgfPZ{`M056Ar0dlKAcn?OaZS9Z%rC$=zyWJ|=9tIEdoSQRD)Zc7VRc{rN6KUPu3f%xKm+ZZ6iEMy&`5b@*P5!NAi^*|m((oP@r4v^;;obxrFhF;?Aa+gkd(&?k|lvxOTtTxU43@Dj1)B6b_xQ>SrBHP7OZ@_O5*A6c;(&(rO7-b513g*@ZL}OnoaMA7&{U+#c^Oj^?z7yfgfI<#<vDh*V`UrocB;HD85j-FI;`UEf7TY%Gg9$l*AUnPk<`wc!8`KEzq60DJEiv9+;zEreCyGrC9>a|z7~7^Z|H#3MJ)7%gG?zRI4k;j4*m$dB{AoNfK}`xF#}@zo@+`IRVi^D4OWDh%tZl2JI&Yx#&;)g(HF9YxwnwL`_!$_>zEVmkg=|-KZ{#Pv@YWGvdh@%N2rzSVkuMG?tiN@t{4pCEp&D(4C%`ElZ59pae{6VYBQWDVNv}5Mc&Q+XY>VkhT&3SJ=dM8$r1y|cFiCpkinY29P+C;hD~c5)9?6}A9qZjad;}?7{cLf&>m<*U!dFT>gopwi#rlvG*)PSVY*W|}E{qCHb;baLJ?Q;Z1P&E@z&8(wt`$)GF@aRXy=zsuQlJVCpAt@cp5X8?1q88{(z4JCG(wCo7*mz@XYAm<yA~1LEDWKvg9)}^=;6v;N8-#VZO^ak+Hd@jTW9i1HhFH#%^&%BPVfzd;1FE_2tSEcus98h^lcqDRjodG7^z|1Z=j%7TxnpxQRKVsQ50qNZ|B5v*Y=aPe~Yl_BD`kTBP6L@o)~82+=yJphs6H7LAJ~#i>PcD6W{6XJUu)|Sc=Iv`e7|2jX?dx2Y6zoXG7nP-I<RX!yHe_8q=_jW5rF<4+HrH!<uwaSa$%XB%3{j<2&CllW7as6z&UZy;uib8PdtJ(F@Uan)M+}Jx-K=pbc}!Xf#kn)LU=`X`B=1c>`;Auzp)|-%{8u4G?V?`~yHoBh7Z$+j<&F_NswI?`u?u7-Ob-&Pz@W2rYm1Ts2|c{r>}Ck-p#(ypu&{Q~?hfcj7M^%xJFf=@=Y7o!81Hd-93oc-yDHRy&<1kf0_RG_JhZHf1}&m4=vOZ&GYfv-HUy$#JB7@;D{SD@Dg!mHk}_8y9~Dtt*_~nQK`S8ptny(Hd1bv1$fuYdOR{tr1dXt7-URqB}&6dwPH50j{L~MAPn}#^YEPM||!>r}<hiVFp6eO@+*JlAQ`+*8<;cAqqaF(ug!k3A`L5ZZ+V@9n5n)IeGBMe?SxpsopzW2DU=tn-`ve!5YmYSL)geW|DM5n<Pa&-%y$IYLOo40@DbJLT7lia6S`Q2ep}yN1cDSMC3{dM+KrD({LUsMf(}Bv9x&A$%ASYX#7pT#T?tnAP`_1!;^v#Qz)(=a;JHkaa&HZV8FJ{kfOR(ppIW3fG?YzHK4DBA&U>$I8C-AMB$j4h9X_np-(MPv+8rk+CI)@7r8+<>kX$Ci5o>L{;L|{1$J#+5E2%BvCHx6CEmP~Dn?z?4^I%wz@&sr92Z4%G`oesH;Zst5?C^Z0-yI|bBBU6ri>~ao9(2ac(gmh6V4%t*EK58e)(%~WO+&lP#A>Z1S$3J!Nv#FB2d8{W{u*Y>gWs(g`aByEZvow4L9QQ_%dnLN~V|}`u{z3%shJ?OjT*m3Kmu~w({^XM?-S>&g&H)1DYEMBvYDSZ{C?-GB|^rM*O060i3iqxADEc@7i6d`)-hhJDFq-m*u56Ri!s(X*L(DnKdfY`ir;(eQPRPbuM2?LmSK}1Wt=<5U3#ZCl89Ywc4J@qlJvm8zCGFFd8(OLgySW5&oo0XThVVs8A*=_5Cu)1be^`ABt}ddA%|ottyo6Kb{G`h0Tp`gxv>RPl6m$a!5-zyYR-lo&noZOxi++2VLluN?&5*bAy$hSG#GIUTG%_-*O*d<R<UkS=aIf=3M@1k2Y=umk+ROGM&B%N@4}er7`y)M1UiU*edGtNYuuM&m@wuTg$v!%pbI}b;z5<&=8cP<neD0FUYZ8cR{a)g_CQ<b?6>o!D!2Ja83>9;8>as>9zZkGOLj}g8Ds7kT~9&Uhq_WLWfIa0BKv)I0unyJc^4LQ@LsSQ%MC{q#uZ|vNQ9OoZz!&g;1Thp1=YnuAqOJhmk(Eq}aC&h*XoD!6jD_5m)k6-{wp@)oBxn^<GHMRY}7XWh}hVPTiL(C{`UaP*7GJGQY`Q2V-d%p|e~ZzP@tT_TJ}_!FNU)u?LaTL=Fr8{5_9s3m=WyE+ZIG(Y{X*4h87&u-kACqoQ3N3c=P`sTkx@Eg+Ra4xyU0X&V&S=vsBJOt+FgWpPHFo$`4NI)Z*0muw6qn9x7sO8c{`?&1B}mvsq<(?b7$<6;vgzrfu5dQ{hHf9P2PS6iD>kpb|-T;bpccT$BP2MRFY0%8KhWEq>EsU<4!%cn<l{yx3OkPJ=(A+@+Nyuy3-PcIED(KI8kF!f<Sm(Uen)&!xz!i;UNIeb{N4fJZjRtb0W*n}chJ6!NT5w~0LMS#IzrrMskgm-pLK2Dz>aWj-VU^M2QvXdm(T6$IcQxU$<O9hJ&5e96~NPt66RSYhXV~2G$+E6Qux~swZ`f>(8`2Z*RfvBpQW%jV+GdB(}0@ppDCI&Qk(S6vQ+<r@|%&UD=Rcl<KD>6DPV!E%PfV-BW-cv)&a*+<70o9*V3)MZGpA0Zc@sEyrHq=+Ir4#DQ1VOV0Jn_O}UtGH5yZbEyipn7VL3w;zd3Ql)<0kSd!gF9Pq=b5n*NNcBno>MHG$xT~*+gaH|C(k;-<gtUjS=hRvjy3T3Ph=c`8g##VkJKzz!=7gXQ8{jsq=5D`}`U;RpcYJb#v782!mqVOcysJK9eOCV#v_8rkJB?O;H@o2Q321Ch(J9uQ++c&{%!zbWKlaY{Vx!i{C|J{f^O{2#pm*SQpQ!x{7X${?Z}bby9fw6XYK)4`>E9<HDbQisT5N<ir~lg>t0HXTeu_w09LWza@Ng^B>s>Av=AKDeDf%WEjGB$PnU^B3}kpOY&L>is%$8n$392`@@34RV}kh#e7t~)P+W<OY&QBH|ZfM@nl@>Nts(1dTur~V<y6_lkW(n`zNS`bV<pUGqo?Sx8_ibJ0L%lL_#n5_kt2;eWkS>&?=cDKb)B`j@o+pwDGW*%_d94*+)t=$g5;q>*xWB*bV-wM_s`VEli%Xu(>EvrrG>P+pdco9pGk}i-q2YyaXjS03PV(<?AlJ3EW;#UfaC_(=@)0If<z+#tS}z^Ph{-0J{MEE@Nu0o_OIimtUw@01WY~thU(Bqchlzh}Z)X+0hxmI|axSBARO0j>L0^%sxVd?r{;*MJoUi-5$a?(3y@R39dz6fR_~Z9r6N7{k9-&RQr0L&jS9=b;)zht$f#cYR{v8(xf&c`};MqF5z`;y>rw~1H(&yC1tLUFoT3m@l?p%x!t%n>(!e{n=+-^VQ_2NC{WULcx*l-5!-PVQ5C2$OEfkB);#&ihtS2au@5F3@h+lz8$mq~N;Z}mdwNDEpa!baIVo2(P-7f*PT0c<%16lAn_)~F0vr;@5qO=Jcs}H~a(RXh|4~mCzVY5UCXK!LZ@%J}YS~NSQBQ@6VYu)@uZEYaqq)=`5OGA4Vt&7!lsm>K%p!J?q)znU#FQi)KHR$g87VOBieSkRTm_12L6;ow_9?d@6j0r^@i@6H5&)OBa26w8GpcWSw0xurwiNh)q{b1_EPUF)%^R?Am^Vxt>@?QT7TsGJ3@WPQGFQM+bOB)13;MG@djZe<$Y6ul;ra}adVAT};L7XE0DuMESK)pUN>?2TGM|P~%aUMZ*k0S|K)mpiU$$+ZE5-ltuRknH_wbd&Q72aZ#%Lv)z7BYI?|w2#ZZoM(_4fS5>rNTa2)b_cO#zRK`9Dn|cF7US-7oI)*_9{26W)Y0j@()p#WE}spla&YYLq+-Q5~<Z?ra+z4*JcPXx^m6GV5xQG3d=E1C`yPaet@F1x>!?0?(F4gr_-R4tv!Ja^5p%k{l5U>JC9J-ep8Fcg4W8XBB|O3m{cM_)*8ah=|VHuWWZ<X4?il(7uj-n+trHpgAbotl*}qRh;`c7~`@b1%(;`6hN;F_P3|_EzcHGqeG`jZO1hDK;YYSK6l5(bOY#-$$P+sU3e~35NfSYu)q6vLvp3orwy(5@zWvY7A{W^<em?2Css#Yi?8m$?WA8Doo;uaX(=XF37vCh6sfki+ku(CFN2F4F7kCz3mM`%PBI3x_#ac0l@?4;2A_AYm?m-Z!V^#`2?6E&BJFpgbhnN1teeZql!X?Q$DQBhXFh25*PTsDh~~#Ys(s!u?O6Uepyjjl0-jHACQirBX?JnNCf|Mb_$PvslZbzIvCuO<0>Vw7$vWU3upxNeme&1XdHwz<AKrlaD<zhpFjjzGmt%|_Ea9HoaS1zc`sz5O)qe#={wwyyYRRd|Vp(gr0&Vp_iltXX=+cQSfypC2srt8HHm5!@qy8f`bnIXn8O@#gH3r?Q#bUyHG6_G5M=8})JPmb@1KXyOC1L?1yXH7rv$kYl(QU9L=_hQ^npYw>Y@oZw1gU0g70E7NYYEl3VcTi+?^uBqv+4LVXe*cd+K3bo(csNgAkBt*Zy$L8OOjT~o>M-d2vtktFU_fwb2W1{Jw30a_l+8vK5lP4rdtnMI8;g&1<qywLv>ayIe!hpEPvjB7EAxZR`+g~9-q@z5u$qL({148Q+~?wrZ65V+r6s%clug-;0D0{*OGjAJv&-<9p?vJ8}4VirC);x>-P@Y&BMgF<aO?aXuT9x^lh3S+90Ze+=DeiMPNc`f;iI4D6ZB<B~)B;Ugd}q%77uGf@*XPoG9qAI}brTF~>U)=K2f(t=%Q9h85s|lmz5lk8*-*!(dwM`g_;kAew`*vgZ~*as~-<bLdB7V>k8|y!Z$&D=3D9dgeDm)m!p>7>vfFt)jX42ez06h;~4{!468{5++cHhU_J@pD$50I9!S}mqtM#q!1+j6)1<7TPUk`(Yg=)QkWlCKsy1lh2=rl+yiAg$yCj-zGF*ysw5UqEAUF*j!YXDHAjiXPF&X?A^^{Qu7Fyzhl~}bWbFc5ahGnDlBs`yNNRau=c2<mYVmAXo}FO{GxRKC4s=*KB2v3@R8ulyu0tbUS~@i@y;Qa}WNL&|JkT*;2IeK=e-ZKKkFX9Xs#*<)2~6z56q^m=?^FZ+)4q}_7J_J^gu)ASp#$EeuWlbxju<gFe#%aMbK)SG?R=F8kgv8PKKJv-2r^QUwdf#j;S4plzZgRSZ&o<$YL20b;`xy?2Xw<?zGX)y0l+_+?E9D3@9cxkd@UON(@gAV8iFR5RRFS(o?kaJAu5k|SaRJ6H_7ANxEJm&MH9XtaO20p`rur7IUyRt0GucwA0mlI>Tfg5&9bP6=!w-O8rg)`bowc2cnO6O>^_X$D*Dec!HxiJLC;{v|G0y*8^T>r>GIs39@-%S)&PjD+(!PZ{dYszr?f6BrBCrH-G?~&-k}&P0I8NN4I)6&+R|p+k|BM%QJTZx&au5E`o@{vIBPux2CPZN%8rO%$_N7gVd$<#=Ybn0-dfe~Te|@DLCvYDK8ZSu^%6pgfOkq8h%6&#bcsIN1GE%Gm=?SEh&lwlKgO-gI1OHHQP6(|ZtI`mg9C_^|LU){5-vm(CooUKHyL3Wb<wjqLvArI`cLVK)x7L}>;bBM6Eux}g~mbJHag-~2YCvv8pi07SbRAjQ~4gzDxdF-!fw)`VQS{&TQ?$eDhAq?+Rl9IIykH59F3`dWd^ZyDowo;FT#Hl9g-{09dN1rPTyACc@Y`|40IfL#(pr){4C0@i{XS*rp~LOLd^0$HS7=Q7!M=0kz@7aN2R1*ZP6<da|qLpgW4=`8UTw5)VhN<-s#tPRrCo{$Q{kgd^VRkFYY~Yw^}IT*o+^b9ya^ueA0-+i%!0}w;T1ACN5Ke2t#$;aIjwqev(Vk>g-^M3MjkTBRZ}PVq6$_+>MO-B#%baQ-0cx<Wj&m0>S+&FB|!hsZlx=$wWUy4FOq?iaMp@C4(`U$><AsjE^uUl00Pv8E;0#CFu}$@Q9ae43G4vE)H?y_5y-PQN0xikm1;XNjmef#d$4*L!xx7z;PFrP$o4xa`8f79)+;LumKQ39Z>#q_c>PUQ6OG_QvBa%qayxaX{OWZkdOpox&P6CMdz$Wt%#m2-g09!$ieQ_>+|v+sm9p?=rC4R1SXg~qRDeiM#B!E&%wRg5Uk<l)L%Bx_oK6_9TT-7haFaIJv{=~R15tCBAob(17^gnE0WxXn;mW2WK51=&v#)W1}b(~{YRwIoK)4_05K(RC%hRPZc7dT;E-&v?DUGKOZ4teuh*oW0I;<+g@O9V9fS9$XuZA#b{_VaQOY9fra+Z4m@ium;qdc8-GE{ZToy2+NL7)#SZ!1V`V~#zzKLp<x`Jho?c$zMSu#nd(>8PC6+P|T^1S+`J?I+`*tvd9%E~Z+8_<-`zHx^IU#LF?J-p&y$H-EFrb<wh5^yZr?~=cZ^UZ01<#wWfwZ^1X(G}GyltWH9Or7C#kepoM@mD&A9T?u<qP<YP0WdghLS4f=+z{TzNkt~$q)o$fAwO&J>%wpI%v)mM{`P{nkgy7O!iSH_MjBDXF6?HNk9vlLPm`DH+Ba{MP1EFK&UDc>_?u@IzyK?1D{?Q7$UpC@Z~=IlbG=O;3<807un@YF=CteE@+xp_5?^+p2i(vI;%%791arjd5r)7y*LX<D5`K)1XV^U->;iq>&K2;`C)M|x5A5jT_2qD(YVm4+HtYnq`<5cIqy1xAo1~egT+geRa2o~{pTHE?EqXXwHl5dMrcd$CaeclL|17qwAt($`5A4wSqGYpf(l&*{O3^7>5I@R2X%l;YT~A&09qXA{o@vHEpS!4E%_x3&dT#N%Oej;>wDSMq*BZ>2UNFGFmlGE3RIh1m(br%F0UxP=%MWjB=q*C`E)}|yp@HlggjX=;P94FnNbBafJ67~~sWakI31M`9W!FYA2R%C$uMVGxfY1`KM~x+(b2694{0Zx}N!k^EV~si3o*EFmPB6PIMy<_4oL6vI2xu(*0C@u?1?gm*y93!#*m^dg77-lCRyJC88mwG46r&xXN)%5yl@)hTj^`FQ5=wb2Oip2kMzb~P6%&`C{Dez`_Ph36eSa}A;#IbWH53}<9tk}3nR5QAWH={zYEx7n1pzkx6lyJZ3Ou83z=PV&3h|(2(BDFhjGkdy^z>&{iDDRh1nG2T5Qsm*{r&?8nJjL8R*kialwj$b#%U@AzS0I$b#89PzY0+&9iU&25AF~e`-EutHt6-60vfF3qF-DrGPruU!N3xmIUSfMh_$>1oxU|K-_XG5YX_42<(D}zoR2NoBp&5KAmtq$)^k5e_YCsRIg&NzAY7h~D?IN~;BxY3LtzY2ouxgJiXlQKk{tixt;iJd{_yJdc<FQo_p#eh1n0T}A7EB|Rc*6T2gW!;5Kn!R`it;*>(An?&^o4=dd;4ER|Kj*K-i&l5+Y9M%S=H7-M-5j5CA{aSQ)PJY+i)d;JYg1FaYa*F3!WZC|`7gOC|z0Jer?JSxO$SkNIHgF#b<1En7J@?sk-*<;-1SHSu<mq3`<6A7UnY%4_A$<~=+W>mjOWJ%%1O2H4-3_jizv>_Y%^Ck9#(_ACqOg0I*KizyYAQJKQ#Q;7-#tkbZXULF%6JG|lG<$cTa!iNv?uFsU+BOHro3tppcwy7I3<utv;0?-v|b~3C1iD53ZR7b4a4acRlvYu~8V4gunNZE`=1GJENgEWKLLu3r;HbXm|j7aN(%|TEzfh47V_)Dwh8h;2=R>V4>8XQ}Z;Q{~FcFvKa9GycWJ#v(i^pcjO8#V0?V}2p`3A7*8Gn1Q}r8a(WjGqzg?s$-w;TzycdUIHd8u3^7TVDJ3e9Mb%tIxD7A6Hdqa;HCmf>Eqmf6Bw9!mIIkWP<q)-5WUHp-Ibh5Bz185c`9?+fV{RDP+dKa`wB{@H@J#K<+P>XOWD_z7PDa{zR8fVY*0`zo?w9ye-lRU8vgzohZ{E&_$79e)9TbULJ|nul^`e<m1(nJw86aaW))I(Q&{&or*lDFyJeWQ`pJH?h$en>!NN$e+ZBUM)|ng4v)F&R7^3w$kxE&V#nKGhb!L1B|>ZWZ)co!_3Okbe&Z0%#1BV2L$q&(uuC&M!#p<??8^HD5nV6)&|vM*)Ku=E#B6#Zt!51QJ81tsVU4e$FsAogV%Lm0Yl#e)5qPm1B*Uc35lmA(+~zd6ou8WB<hbqtQnPmu^(8E{p?6OM{LXZXVe2IZyEoRO4^^c@)ULYpF_PR`tWa4gV6bjik#h)9cUaHCEOhnf1n07G3pz~-xI!zsC9s$fZwQ5gSgLo<*5CYi+PD4TZ<@HtXYq2BUQ#XWq-kO<SLYJi!VX;GtyT9u^tzDJc3N(>y_4sX!vXIWQBTraa{3_}2+#(XXV&j&C%x6JwQ_q4+BiK*KqABg^G_E5gYhUUvB`G|6pedv2y0xcz*Q^G2b!vK@cH<e=29h8r>}6dtYDKQB25~x`Hg(&klBN!4thcmu`7v(HrW&Ez+F&!5Zh7a@_=kIl@?5SV&ON1Zuq!v4Jd}SQ22PqPuPbdYbk&}?vQ8esIyO(w+ng*9E*$@o~;^d8-T0BFUaKuvWhBxvB;9*{8x~+OBidwZGT|$1eN{mF87=t1!xdmzaDPdaK~up@)!5Od1GP*L#Yf3-i&K|+PA(|3Xc31Ym*RpKnGm>jibIs*JGS!k=af+iPcJyC&R~H7LgKZ@A~pR5w%7sd=f}5YnFdTJE5){2R&eyn!^GqxsPJml{WnyV-A{k5L(ccG>z3pOj`UzCJ3(io6@>k?yyBQ*xO}1Ue;|#-6u2$VR2UIn{%;e579qCOa;}C53?fWN4f(H-VFSrsl@8bGI^fu@SpVJhTk`w-I?V6yj~OKms(La82u?<5FotnhGu^I_F3kBQlLoSad4-Q#BkanNkO}}79d!9zw|$}aI)WbpluvovuA04O}6ZvI@q5iwfcLIsI=LCwI6>-a=2X=`Y&U5Q`<!9JvnEA;K@!rKTj{jH5ARA%ar-d?4;W*0|rnWJ%6%+@o(Y_+P&K&E;Bv93BRbxo&!$Oqvebu`{R;xvwGe;XW|2&qKH>Ij#A`vZ&uy{WE<q0GFxFa%*7mqLwycy_)ZeHIWseZ+FccRuw0MqtvEe=LvOb+$|AaHyPE3E8}4_!>!{)z>x^iOFU+u$`vu>SqHqrA%e0kEEAEU(Hu}%^ys(}TFeS5M*NS09myaKThZ8i3h21<P`~XgDOY^s(6Mti@tyZgYV)Qs}on`5$!<TeW4sP&ZoIs^zePC^+Rtg^tZ{qgb%8?@5BW787O!OLav0%*eMx4wB$Jh~;ktNce1X2~cznYNsoj=5ad=N{=H!9BFz%Yztnv-kAwt#ZV=|Nk=XqFRiYQYU~?VIh&P1B@wB<?bjwI^29QF?Al#cf*I02JssjcLr)KZ$rz1jQ_=q_(9J>i#@)rustvJ)+1Te;@Yrv-=GiG5sOBeGtD;QS&chh$-z75uq6Tw6DfzLT)d|&al~ml`z>L!UWj2T>ZSN#PAA4DXmwGU_aLq%7|JBNPt#0d^}@x4@qk3h&yRuV(#Hk<kKK#Mnn~a0VF7QQ$Zs-VxXFOi#ZjDZ4X>a#FhmeoBdyWB6G6KDn_JakeA<6_EUvsfbbc>A(*Y*$-L*ZxQpx`qR!iR1x#g;@Gy<-5?;8mltsK{A~(?qx^QcRp_;*!bt8HevAALUc~zO99xgZ-C)V~^;;f<&epub&(a&5~(v-`UjH@oOCZE6vo~0LR3Q&ru3l;_N@6@rDCsxgWxXn^|x54~jF#JNV(WEin1vkCav+Nk$Y&}$Wgzt0@iMxKGVKAYjJ+pgcB&%XZGL85zi2wgEF~j1poIKVs^XvEZ;;<-YaI|^Bq~~+z!jn0awba^YV0c}FF+lz#ii_8Slfp~rX(zz)Tl?@iE3_DpCzzez-gijUgA`LM-^Gd-&1>Zcry%v}YaEGDrVMNr0xkycZ!4pZ*^*>x(QVufPI5lp2tv>z1|JDM@>NE%iOJ9gcosQ{117n>w;DOt#*FXUI7No`U$aJTs7N1y7SkwSm6--Wc@dR;3LnuN-Pvyk3hYTr>E<s9?>&v9^T{fZozvGf<Oaj3dr<@QB+RKNJrWGSj_mY>(A^tM9k9S~JmV|O{%UB{MUE)EI0^DmkPSM7hl!umZBsu-b=RUYJ>oRuQS!4Llor7TcoBJ8zB63)bP7v^Du5Ki*`-jq2jYUvAfN5nGDmf|u5dnOA9Ply98?LX{y;$JBT}UAYM;wL_nfkH3k$J>DX=vk3^oESS9A=03`4Z9$K6r86>1VukhdyLb75ZWlk~W{3OoyQF62neT8VDx@zDNv>5Eq)t85y>1?cRMiLWxq!Xf?c?KTG!oo*mGUXQ;`9XwPCVT;puaUcMV7%VSLb^>9h1g^L(+%-QuRu5p;Ot-R={iyx$(4ACfZf)`q<JKZ2O$Ej$OZh=Aj`0MzT21R~KmJ-4Ockao7=VJ=Y1X1xn3R1Vqa3eDO)#~d6L1L$Je)Er{oP!<TjKSw?CSG-lOlnhh=oS<y!Q4?4+L6|rDTyv01)<*F2Hj6aW0{$NCztkh!a*c%*lULwxM?E9#d!*{4$PN_)LL?Y0RH(;u=u0Qnl=XC4#|F@B}q3;-DDSp5eEAi;t$GL0hohEZpT_m)(Es>lq^KeHTakN&TY9TeEmw=QPV3NZd5Iywq*~1o*n;3bgqR`ea-|8*>-NF65UZgjd!^M^oV@q%w1uQL-uvEh4m>QhrcD2K66O81H^_JzM%l0CQK?-p-`m&Cep3Gi)R||HT0P`FywUw3FlH>x$4!9&B(gpn)TyEnF3Yhh@SE{H^PR$8$}dO%lq=2>>n1WaES{J_fD8{nvbdLdR|Ek{GYCgl-{M&rN<&)Ml6v;_slSe@?%HJ-Ix_+1ZZPuSMpO_k2ggYMwux_#9A`nZz5|jX}9xE*pf9wQ4}CYZeJ;hVx<8KZA?t4qX6>Bf_)#Y$6ki0Dbn$Z8TpeYUi86+N@K4K%F2)?6dSLIZgde!6o%h@iqtk#+HKV>UqPtB)M$@3%6a40H9vb9zTep0t4LEN#QAx14qUUXWWwx9N`cz$*oqU4_Wxm%2w5#){?wrbCwJ9HgVBn$s6I{)1YSuk*7_T8%Z2(N`dEl_naT}^#>Fdhk)wU+BSY}Cy};lDp`*O`nE+)DyhUj=e7?B4zU$n=%zXFX>!1wmGc0e{BgwwT#f&C?!JH?wk(Ai?+dh;A1M;ODo8s^zSLjj1iSVx$U~TtRY{y-&(8HXx<k!Jg{|*!HaVrRrz>ve3eJJNINOQ_PKx0;KSfzH0nSgV=1F$^MI0YDv{Vw~N^yx%=9&yC;$|pl!o{>09tl)WRF*+2T-`#TvNIV-V<dg;`#}SoHTLSJd92D^ZvQo{K6K~{VRGyDzy#<H$*qfADFyQYP-?wm1VOU!0NP|450vj0nWE|j|JkEPP86^CxIqfGNJ5_1g48$wJ|&v<5DA_k`Jg-}A-fs~0D7eCrhHzKE>}Xiq#KDq(01kc6L+Por0%H-<tlBDyT~S>tU}Nz=4Q9;|9d#vkIa~5Z0`3^Y=dfM58)&&<?5p^W>Z%M=_a$iX!?4aTRT1eh}Q(_@z38{LvhGA>RZ2s>65n|2q!!J|CIUF?ON@BZtmxM?LVz03M<4+1R;#qdjbH(g3K1lnsX!YbGr@Ss4uLBpD{*CANI20iz1Oj!4e}>ep^;^R0csdn{MNn$(b~4d{9r2%BhCaOOnBroPg&iY-hY=UMnbz;wzcC(M7&Gko-Po3Mn?@U#*pk%u{wCs8=`HDCJ}Nvm;%S%rw7|Ho5E`qBK9pb<l<25CeRIp&ln@a9Fv+Dfs_Jbk#Aa;Z2F>Y`~(n2bmSytRgF0{q3AH9AeU3L2}9MDSuZS9piUTzkDOZ$y9QEW_ksbUU0pG)TKt;7f5BG6wlh3$<^H5l=uba1g?X)m_{~mqqQi*P(78&YQY>C$<)hpZwN^%0_fI@D{}n;hrx*sK!L8st}GGDzkJ<0|CX2Yref>H431!wI@3g&(?gNF(S;<rXoOi)EEvH@dI_&pLRc8YqpF;p(QC<zRD1~7!Wvx~`%?E*v4L+^VLDoT>h+;GD1#2POG@gjSGHRZsH5mzM)~{oR(sa9?(5$@lQ5AmOEp;$B^S%IK_Z0q_J?0+IlDhXK$Z!!EJY4Bae{-vUky>WV&D5?n`&q%$g<MbFaV6rU#>B@Wn*~~DxPyqw|}d<s6y%2L{*z*x}ScnHC(3JjmKJ^9;%IW?IRONAALhi*ES0(%MGf+Bxn3H);bCVdkSNE0RJed@l>d4617%fV;dG|mceg;zlYg)dpupcWaMuoQJUyEC3Rlt=+H3gcvTg*@^Gnm`shUl3di*n62`bJV-)f+VG?LpwTwUi9KU^(N=EK*KxnI->$L2oq@t-|=MZ*)DY+g>tI{W>-H2#9GL?H|NkXr5W+JovJ%d2Jq~THu8dDAoZ4-}^H2s-@(djurSV^);NixfE350N3BeH>$)M|Oc`~WPC%Cov$&qemQb_b!FEj<Ur2Nflm^xf^<I2}f#rGQ|k4!*^2Hqt=sASuPK+WT^FSHE#;;)+ZwX!a!64ZslLNNWL}cTxHr-$&<x@jg?#g@q#aw=iMsFP{)C09t9=0YbIYpeilBXD?|sD4GYiN(VToGAe2Sk@^sAneB8Tl99k#zkRKC!rPgFei*vNq`b5Q74_)sUMdujX}}XD(>Yne23E0HHLmb=GPLYiA*)gs+^OdUeZg2}XNmP#&5LlfwE~AxqTR8G`Ly-AOP#rCiMR~73Al%ZbkgK@8f??d5eGT)fSez|<uD{!(TYE9KM6iC;GjJ>LRbWEPCP0&RZDA<h#^malsN{a5o5HJ7Mc0ZNXO=z95(NA^?t7z;LprpAW6J->##5Q7IAjjO7nThbe(t>=e*vfydghSdtcWcjO5lASnR(?cQKJM7wp?j&QMk#uM}kcjbTR0Va{X@WVl>3(DJkzi$`Wl3vZBsq>6=FznbGtJ2gCkk5Uj$u!Rt<KL(J&l6OW$XMv(wT?ir#%vR=v1kYeSlh$e)iE#&1)DLn<!1WoLTm7Jvbe7a0f$QDu%vty*4=WeSEP^j>*D+sOYfOM8;w$N=4$vioC@5Mq`tJMUjBvwcXJA5%6K8=X(e9t@ouwJt5WsiCm-2_J0|gbS`tho4-?@VNR-mk>1FXv-(o^VgF*kP{E>AdxJ@yEVQu9EI6fgU)U-e`Vp#DO12DWlTPziaiE3Rm?=Voj9Sv5rm`ctl7krRkvk5D}JPM8<qnmyxW8K47YGYvoPEaN{NV#2auvyM(_RNXHLJ<e68BF2nGd*e+01t)A{AK3F*os)MJxKYj!r><1J8r1kLg7-}=;EPSQC;-u5VEgBCU)k`3d}zB71Au)*5ys0Yx$xK5uAyWu$GQv#n7iWa;)4Hxp9uILOcstZ0wGKY*^(;W7JbZBq0#+n?4VPJn`zuS8M#72^(wK&OPIahfmQ;VEA?(7xTpbA2u;}%g~A5CBYMOn;C@Y{8^}UEU{mEp6XF&oo5|zWQas}QDlrsG`snHqaK!^%eCAG^e$jARxdDHB_x)AjgQG1%JkAb&G#)ZH9rO`T6eNo51Ti#m1AVUH57xsv0?HD^=F~&5gCXHr33YXD$5#^bWbRPsS%5g7UH^qZaK>2D^g3P(fdw!oZVcZ@s3I$bQOgQok6&Qs^av`hq9FacT-0R4z)$?ymL~Qp5aKj|<JxJ<946C1M}`#WEcw37MWg93bU|MPRf~A|_>QXO#t*HsV4fUS{MZgf7ZGm~K;08f=_yF?8mDhfd3s~fQ4>}iM9D(rSZfN*hpu^TvmtKe460aP6$2pWHp^fRPurNy`1b0U#9y`M`QF|b^J>1Qho`84>w>(*lip|LoJKi-Mi{QkLCm~hL$|gtgWD~k`ZRPq1bRk|QsnO(tQR}XRx`>nX%sSsg0B?hQK$c?oF;i<M-^lqDI{UU05PNp=+=!*&fST9ON`#^f-^-7FVDVH>)XdEY>5U{t<&_5cR7P*g^)R;U#)Vx2J11g^$aZNmNV$?ah}cD(23_nC|XB}8s6hA0URTlu)*NyJ<5s((F4a_$n^x^%pkv4SMbv9Fjv(jZ1tvL&gWOP=Vr|v^~kq(WRU1(n+fUh`Lz`Q41CI0bqh&P>?=)*q<NA4ra@C2^U}caveV-J4XpkMi=l(wc>}34iH5!SR$VQ?4~33|ITY%^bX#?g4X$evI|g%J8fxVgx3mi=JnC*aJ=Ns6z6EuCOU8ba;K_3Weg-4WgrF#}UmjOGcrR+_SM?0$=&lj*3_v(k22MP+un(@73C4Pws~K56h)duFd_wc(>=CpuX${cx1Vq`oX@#xEV7D?4u!IzZgfN3uw?x@EKmUT}fuJp?|AOQu3jH@5zzRVTVQAeJ@{2pKz=dOMgTtOFmhF1K)JtUdy9zt^Bkf^%p+M~Yba7Ua9(tSQdC_-5`--2#YF-gXJwd<oGNKm$O5X7J=Qmks@seySFq1^(Jgwy&F*HUF_*+l;d#)O85e=baXZ|&XrfL5nJ4vTwyR_dH1qfTVMB$HZLF7bO!zZS7Q?3>F--25<6uS5-H!z=0HhfFwO{B*Rl*P9z2kE!$0IG2D@Zio{7Js{+7i7^0+S^`cM(eJ_k7sHA%4iWGI&H{QZ+>?6`L4Tm($+w}wz*_txPp--LVj8+1`TAdCX=m1n{1>U9j?mCN=MBCgH^@If(8+GUS*A(;m!{DkHez5>t=<62~**L_fF&W28H`J78B$}GEhS=_u#n>@y3&|4vs(gbdnrxR#s9&Ky^|nx^qMng5MyFod{p<l(F{D+L4ngRRCI`$>Kv1BPj!ikkNp^R}7s)v6J<oOHXYX`xw~_lnk^wdcPJRc|5gDHlyCto#k@Etz_&?GY{3K6b+f~!)}kCo4qvZmNPZjBoTpaVDt@j6dnGQPiKK|=Uyx=MHxpZ8OxL#vIn6vV<=08doY|&xq8_Jv4e7t^Mel=E_Oji#W9V>rvyKRfLjJU5RZ!=IyK;z(6h1GWg4E^VlX)y);see8N+Px`}N&IAG;YG36>Pb$J*BDHjIzQm~cw=8q8U64(vI3rZSK`2k#YqqQ-}ro;8`N1+;I{Pupe8Fs+2-L)>V~m^{$OPy%>fL7>x8^&x)Wm*nTT>P^e-4DMw;=xyGhX%<jKp&Qs;1{r3$q%_71>n=dV3L)+HMMdIo!D&S@Wc&{R6eD}JIfrxh=zeW~dWf&!N!leroIUQ^&cksh7w}^7FgI^RL7NxQ9vdkR^h#uJGsoGFSbdM8Spu;HGn92HSf%D2^o0m;e)0lOw1(X~SMhN(s<JR<ziRfII~4!%^&cRBwa~!*fZ0m|y@Kc}-y2<?Wl91uel8Lw%H+blczMW$k2UGa`ZdY};u3?d!9Y$3?BBFQXvyt{SA7)bTY@rM3v^?~9MlT~V%e*Cf?Oi+u|9Uy)B^d(u0HJ7+{nQz_3uVh{W671vL1_mWR8p;U#ZvdRGI}Xt<&mtHgis?x!(n(%w*tb1YYmA02bvFMgbC&ldzc$Sn5AjSnYu(>^)(2k6H9b4#(Fgrd7rwnkL(8`(JIf12%sGu^?+5hqMDct;U&bMy{tysdlfjC+c*kt6aqr#Usip>JRaEWv{%q=?ve9?dGtGb4O;@#0R6T!Z|}TMip&6g(|FcWA;Woy>q;s-v^kgiF3CEZ~|s84#i^+3PE}bX@`O^4xy5hs$Y%&j*0T|`$sPVX7NVJ21g4d+1gQA>+(gAULrvl9+-$YHCEB9pzW!0foI`%x#TDgrPv>JvB9J)&l=S~D4~xR@y{oVh2GQ)#<(E#gH%047|Tzu3B0ecejm?l@(qZGp$Mt!F)i`F$#J_1d0nNRIC+67&Km=1{=!_abXX)$F3y&?b+AQqqjCaA=kvIgFfdjE>nS-)#DHSm+y)f*Yzl8_Iww9SxC?_`ZH%TXKtP?!TQ%ZR$)Mz)m|^6CDel1RSP9?FMGIF|Lv~m-#+?{^=`VVQ28`b=*lmNkF#aaYoLJ+!*dYu}5#Gc^MfXIo7eTZ?N9s45<tsjo<>3OukZe*Z(=OPf&MZ9^!~7^{iVWAfYxS{7PUq222~M|d+vTDQQUVO0;80@gGs7lrrMQ~ok)1Cf@y+-t8z^AvW$a<pZnJTjItBwkq4=x?!(m)ZmDjchWKW(Pv15eghzU4o4nfvsYwy{`;1fuCE@1An$L{>~M>~gx_E7MbNbfb7df|?$IRb*zlVea6<6xeuFF4%jA%0_q3gdc80<~L1{PR2~J)B-dDJ^=v;loNRAsdiBY_Dhw9W&Xx?Tc3;{?14ODv$Uu`RmVZt6IMm3CJ0E0^ec)-Uf+Ge(Y;&^5w~`2AP%jbB^4R$kOkSmbK>u2#%yFf-|F{q5kO+^(a(<TYcOiDf&@{seSNBe$vGF0E=j5hV;UEtu&Kj6|B3_Fwa#x<6YNeLJWEX7H5e9i6Ztcli-UrLEyu8j=;0~NQ{F+Uwp7O>%nC@oyVP0jl>fO`cxQMPHTwHrlp<?IH;oX9x}wjIm|9w6(mWT6>+F#+Y6K0j-u+UM_t}$H#O<USih7IAqVi-0|v{G{s>jeN)idR==2<(o}EN^Xq4dj#8(z)$2Co2;%{_}DUnTC%S#i$Y7(I)gm3Z38mmCfoY6)LPKoa5B!T`6yq3JQs>fPNzM0Y4XP>7E`kpCb8AB$4k7Zh~+cPT4E3|FLd55o6)n^IqoPvI?z7&$^18p%vaDc>hjpjbjhO05*zt_eS_DK{Z!QihBQVL8Y02rIcz^0q@j*ftq&>}z5>{H?o-0c^H69FGnJjAcW&lyNcN@S;e)Qy`ohto;yNTjV(4o#w(|M76A)&^C#aj$UAXw_1FwGNgCQako(7`5l^HX+-f;>abp_)y6}s!`9KyILTZB*}c@Uh-v?&KwaF-3bjG^DMhR^v-Nty&_n78vPP5(m{i#Dy}5X!8W|;Hg2OPJ#>r>{~{ZK1y~LDvmU||@dyL1hZWm7;)w_81f4&az|sOejb4Sgp+EgpT1MS$7KMqgD20(88ye#i^;EF~K#3~RBl>1p*oP4=00Z*%Oaw}0mCF1(F~AET$&x)x1k&VnB#`l5Qkl8dXyPsNR!RwS4h6ZWK_ep=n!Qg#ItOiJkVlEHA=k+n7z#=q`F*T=-y0T_9JL$xBpr;F+zu?QI|xKKXCxb`8q3CUL?)M1M%+eHa0XJ=vEKvd4dwEKSwo9@HSevmR%;oAN$gPnv!#HLuYHihuQ!eQwVaPcskMNnbp(;g@}H9URFD02{%r3<n7#<#p`_zAq-v0v_iT3UvyPT4A0dH%8&O`(ouX{?m}J_u9KV?jHA{Vks;9u}TZ4mTnU=_C`YkvlX{K)C?KOZiOWl>03?M<^q4k%V*w;1)fg(~1*22~}24e?hP<%xRpO<|I6-qshuoOEtG9m1>@yYdk4RC*Y35t|~^KO};Zd*&Jk&)st6Lg5wuVRv_!$h_c|9*KPFge+p6|8VPtC7q+%s4gvUtl-9o%1&bz7j?7W=Dk6uVVHIqfkOBK=211t0q|-$jOmGwOI<y!tk|*3cb&(?DSJ1;vH2rBLJYo#-dur{j_md1n~st1ELqjze05jD1A4@RQ)QBRb&|y+lf+<!2%>!BVh)Np>nu)dZhX?ZLp@A&Q6WS#@L#*1l|+S&_%;WaVoJg8A&VcTX*bG{!gS|kZq&NJ-M5NA=PeAy|a-HogsWsRflX9?l}*qlf5(D!vYN^T$O+M{e7!jBM08R5@U`sh60;!V}Yb5rZ0kTNtGu+*tr*GdMlO)KG6*T=z=$i#*<?#Pu!?F?dkaPp;dC#Lh^&<Zq`!`CuRm6_J-~f^mM=r?XK;^8y!++Qtx;F*>r(By=f^e56|Zl-FDWV2jK8Wj{??_yxu)^j<@ARJVq)z)%0BXr8OPI3Hg&qS)Go%4IUg;1Au3pJX`{rhl7`7cW{zCA3x7Bp{8GW$613I$7rUPv}{MI032n=)DyWB-KgsVIN#vl9ICMXn{3U`#Ut|6z)f66W7OqBZ|Ra{fNnSmnl5X`6W;!blpZd40(k4b3S$B9<9Dn%l5ODG#PGEwk@F7F80!YJ=#UEeM6@}Rfzs=1#G(ocBljW`o-=8%PN7*Gwjx0XGqlf(Yt>UU%(O8#IhhfcU73wuCc#i4r|a>ag@oN`x)~*J;2;^LVE%wBHk30Oi3*Jtw{Hm`dgxBi%Zn6nt=rBn)PiQnKeBY?AkDf%!HUcSg4tZ)!>RMBbgkfF3q>i=y?%(1gvFE7X(9w_bsNOt#nz7(?SY9oOLz_>yWt5rJB}$0fK@9Fc*P-IcRlt^KTzQ^HveN+P~UZ$Iip74a<3^AA4hDCl3u`Ei3RPL{zSqiXr_0f&b>DS55-E)S=5B3LwU$!4@ZgR0bd1W3;DnW`90iFL9TpW1vx6@Gzm3;+bV>)Oaa`$)~5tak;dE0l`2O=A8i`?g3Iho@rkt03-@VYu^$4RhcNn*YtYGl!NUJ>vc5J9(X)nx^#(hK=Eyk7z`LI@lLXb`0USapHGO4ZA)GojTd=>fhHq5d!R5yq<A|bZReJ&Th2$b@g7G6b23iLa{-T{P%8O=j{23K~HT`zi5jjOv^#uZZP{0YRL&0H@6YfK5hkFxgh;3J$XLHc=cjm+^?Tw(2sXAA4JK~0|I``4VMLHyXO?{;0zQ0&wKai2xKQe1;$1%I~T;|7jFa7}(<6pLTtY%5t&)w&7XtH!RHKv#E>KcZ$RR42GX*y1!rVjH#`~WA|9zE6^%%R=+0Oo&5p)tY={>teDV94Pto3<b;ke^hO2UdIqG$oV)SFhNa9;Z-Ao7)@#6s=>k4DIlQvcb+UxHgBU&+g+gQ!Uy5y#)@>%|~qwv8qBp6q!1O?r2c)_qeOHraLVLZunjnI!u2^eGd9IAJmgFJy4Jcnx(BHk1J(MMrX?RvP!9KGHw>f9#Je!I$kc8qS*ep#aDoD5t?U*Bt*X2qe&otH8SU}F03P;<ta)|2V*(!jJyx7TU$QymsvLyl^&+xhODfcBDccE&+c29&g~xpmBk<;Egk{-r7p)}H(1v$&Qc+WVyF*Fs(N>%jO>w`I20v|U08|mn`#OG+{>MP<D)wJ>#t`=&1R@T66yoVe<^^mqr3^xjE;l8&Ch7Ma=xkUF_P8S>{gnR>*RybJl%(=pMaZcw`L}dJKNorK#cK`0Y_a#8@G7GvBL`ZXrJh2Kmv8F-tVB%-Ab?xB1dl+6|sS%=Llkes3t#C^NZ>6K@)&T?LC7o13k=uESLzePew>Mc?217gp*e6x@kFmlj8%9&;l=YBIpA$D<I*U^>$|?Zv`#S1oK#BdaXXxW4F^+aJS8I{!j9c&9LqAik7x)ICLEnG?SS~n3Vv(@%(*Lin^4zx3+%Bc4GurTCXva-nA#;yirgCI8+P>^<?JG{i-G1|8N#Ak*I1RgWh((jKPeKu`>k-d}_P7BQJ51{>4JOf?zFUQBt>Z3yb=7yP>%-ig`|{r(ilAuyQ8i`ze4jsoK-1I=3H*f>mK|Z?Y2JJKA`U+aLM>BQRz1UIVBf&Sy?V#Pw1h3g0Fn{<I7jju|#V8M!bDNc)Y9_v|lMtdMV>2c(n>t)q2=6(Et7dBst3ff}TIe9OEE=YM_v*j#Np`bfeDioBuphRI{UE2n1;AC~;LdNkn2!USPLbXubnF`K?T#FCtegEEt@u(NG?HCv%}V<uvA3CQ~U2FEjuVz<K1Sar`NNG!~7j&;7y;{@)lU0MbWUDB2Cd0FoqBD|Tq+SW_vpbqttT_*o>fR{TlqsTV&z={2_V`Us%i@>iJc7lnL@2nnL5vip5bC%`blI^7kbC2hh8%41iOgx>8;Wpi5V@cPEaF^cn7R|jT+@Y|hAZChp{hIRbnPH}AWvsfz;FN>+8`fHtc0t!GCU%VljMr#^<})-X#z7o-_eDL!3bK3I?3#c`EYMqBQ(mu3(YyrCVF7xCgpMW+-MHm)0pj*<_M6FL`ZBf|9%Tr3Q$MD!U8{8LuiX^#hrc;m*z6DnDS!&n%nG|-{k*W5yg(WM?bKUNPM5}0?``gP$C<M508QB_*3sFrN@rD~w-W7O*j}I^(RhEF_3U`aIZ!0u^5}f=TJ{aOL~YJvf8%GW1G?Sc=s7hxqn9NfXWLpuKdSAoubuo}`+F^rE(DR|l=gSBz=_OEF<TcxlOw;`xA}ecmroIa>?}yvOY;A}{!VY{8jYI?8(k&{rp|Zz*Wd6tK(}EmaLJ4YpW8@XLwAIaoN)N_(pxCMAO<%j%)GO~dlY<e)d#4{Si@Wut9+o8+{ZIGuGSRO80lPcn(bfGYiCu;drmIoqCp~PXNqc(7HL~>c8^;-FQ4G|`*^sjm1dI*%=+HCq3jg=M;@TDK1T2HBLVSj@Mxgd8qYmTNs}(0<F5%(ADD)~Q1Ckdz?^N92LV|lLi?Ag4b8Sv410=cfRx(E#yJbKZDr7(|HYka2)ej{`3H_d<4qvx*PO<5<IitA3%G~nM6|eg!_sVfkc@!pXfC#CbOaRhlT2A#jszQP1gUAkQWit_#a;c#n+2n7?n;fGtpNgFA^`&Pu+tg=w9q?p_Dw=OrRg@l-&+o9^5An?=&EJ)(TTmzb_FRwm3zh4NtK>Ng%b{e&5ya2c&JedNxikYe=DJpEtJ98S>j6HZ13@^YMuS(a<Xc&*TCk<v$%vm>v<JW=?W$(J5_oa4DN49<4(W``NARl=xowYTtDVvn^0V!j27?${K5dC=nVqhD8>DEBRTPXc?yxD)i6maG>*{7is18({_Jw#y-@UN=~jt*BoHVY#SINTevv^^_FPXe-kzx~xJ~PHZlP@yx|?MNn{Nk4<g@=Qwopka3qEbWSwTWn7wM)MB(#L?mP8}cHtNnd`qpDkT(%?5N+Xej6riLLC9)fxTM`Wtj0UO$-6Ge<Y?Gtq>MD}Y5AnM7%r<NN(GhqDMQGD7+^nDJ1G&Cp?=^z#EZ*$+d7qEm^jo1YP@KQIC}B~uy1UBf?PK_$hrS($LA3I@WtsStB{dN{T<v#q){@>sZe%39mEgiJq4o_F^u%?pze=Bn5)Y=KuD}pg3+o7s1=ngSqpsCXlkkZ2L>oZ0EsnyYiNFW{9Ma<_R_*9wj6$xGp)VrZ#>n659{Pzvs!6pY35>xMQ4EQ3OQg%M2!Msy0x(=heF=ls6b9|!4JBnNrEu0u+o@Jzk`|?-Z4Uw?CI?lJCB}Y`HgjzJHzdrWixWXKxLWxC)&3l`Ft5#;s{J@rD|&v2R{7|o)W{@9jQ~+SuaJOT1P)k=9JtG&3M<_#F~W9a>~YK}w!qJvd1V($BcyU9t3`P1zQ~YG?#X*QMgV__E_h-`6)2<kt}5&Chk=fkYwLuq5yxQL;s1^$gYjv~U>uq<B_%M>Wg*HX2SjB8LRm_*a7#<=SGhRc<m<~loaK@GFOt;h6Rty+Ht^ztjO1L%)7qZR8Tq#fZJHfmI6zk>^xnFWk$p_dNL@XMOoKJ@Fna+49>7JJ-V{EWy9{_wjCUv<BolW`aVAAT`Ue_-Xkrq{YIgRg9D4<k1N2aad|ykowOMAlQdB|wypP7AJp)>W!waHt?+IR%0|)liH7NI^W}8f$KGx3UJ`lqI>>(ccEduRmE|8n`q2n<1Dm^XKP>aA71i6&7)Bz8dq^H2E{5g>#HrqnSz!k+;toGVA@WEHH1tPkp`}N8KCl=~weurV#msp-4!5DZ#k>hYLs7luM=Y67~2zax8*QhfQddg%pwUr)0<P&QmO-sip({y`WX_>%?evc)2BZx){<flKisb@9YI0GMQ%R%YfC>EUCE`APoFsM5)It>m6mW4DPvtrny$CUIAsavBpCj22HVN5KG1fb|hs(Vb#mmTP4i2SDZAea1G#{jMn6v~*dZ@)MD@=0_2)~~^_HcLnS{ZlWc4^VVEM~F6{ywO*dh&Y5!HX3sJOM{F9z1(WlM#J%%3c`HN5#vpglZgl)zw!86UfM$sZi;c~q-DYARKMdyXEHY--jrYiO5thN_oY$<UOk@v&BsqtQSn)$z$SXV-s2^g5HSlHu6}JSed#ujK&3|^P~jvRYf=<ynzVR_sX@)!mh$qrv|k)v!I9yb?dEG5dh5m;+S$s=1G9FOW+dJNN^o_24pub)5yN@fV`1q&mY{E6k6Hf2;2uv><(_<sK>4AN=ZTor@9q_S(`-(;7anEDIw_HpbSL>1eJmr0iGg-ceh^aZf+`q*Q2PD|?K~u(dR)M{hV&aht(_uWMNFwyy+Uni0(OdWfYkIn)oX(G8XfkkLOQiRFd!~gN;lC+zRN5bGEk{8?~`hY3+N=UpfgSMo1jGpxwAxD-Hw%j^3AM8Fup)Y*@gv<Ew_YBN$3>W?baLitmlWORMocP3PDr1x}G=h1KQFC9D%NDB3BMn11+Pu{x;qu=gB$$lg-$gW$Cvr#DfB5X)8>kB}m0hGThTKOVkaV*#yE*MESDZbQTZ)IJ<Hb?>`j(fJ*?De|*C|j_7OFPY0a9_S-52bV;XC_$R(yq``-WV}zu*GVxa19YS-&RfeV-9%~y#4~ZaxWE{K1)U;`PcRei}pyYAYrW0ZTMnK!UPFn0A!)i=LlL$ogpk3pz7#Bc~s=L9TE`jUbFQDttn)!7^bn=LbSe0DTCt7tmz-yRSSNEqIcYk~W{#pGmZWs=zZ^0hmfg%A7H4DYxFw01XhaJ<HFZ&D6a-W4gUqy-A<Ne@Qz<CA4lii5-s#n)B_G(jgVY{ri@S_q2%05NOr9Ua)dMpaH`1_Rkztv&2LCzegN0v<T#D>8l47m?=rj;*Ah=47;IX9T2n|!sLF!J)PT-<!qL}eYcZxK@=kg(T;lmuyFsF6?GG;P&be>^kgi|!#8Qhcf0`D}(GkP@~={w3e%Zv17YcPOAM)X|uN<os_^+(bDgiyDNf)mVl>yE66ZMhJsU#L{uxJ`x=73OdfEYt740Zd@$j8~yx3f>v9|>En5zn(LQ@^fNDUaX2AD-T;#*#8BEKao0}&W+jF37SYJpb(xrEwb=z&tB)&;$JKk&7o}eJSvW>~`8|h)CpsTa(DX*Kz?jZYii<YlGIK(QD@}qJ1hlntNR9;8h*a$O#-WIJ;=>BI(R@U(MDDv0p8`;@-Aj;J@mLhd2Kh)5Jv=XyCKMfb5D<jWh!z<(>vW1?z-NAq;*ub#n#`ew4#ZvLqh$=B75!lXjp}j~iwC2$7z8fDd2ML&jYa&-yZQu(eZwYz<8Km4!4DWxneMWWS2R?(<49lT*@rm-S0a<R_*0*%+nBB54`AZSg!!0bs+?MDLDVD;2n)rzH>5EG=i$E{dMn~iJO=F~$tu+8>pk!c3$!#Lel`6+0CsGq@v@zj++Y}hTN@E^e`SGVGYz2n<jYCUOe#jDMI4luFXh}PhbG6K)^649xhiNjeSHL(DtV94E@5`?Ih*%5d1QPkcqvK4yd1n4x>q{u+OTpudA^MwnGb+nkzoM~cxUaz8R$um3DeqGA61SNh6d(048<Rxae_)xZfUFhS_XjFe%$qBPniKY`82*7`j}sGAw+ig9Y&+ZWvH@d25^fWP(15DhIdEg0S^MfY?!0nnf|u!QZ4ZE!cd?9SNhg~HAGg}<`s+DBHL4N)N05J{B8%wye^=TAzRl4%(R>8=#Z=B?MT1F^Q-dgQ+P2{5g(<OxhR3APL*2r2dftzem)d7-+1lO3oCL+ai8CVU^2_Es<RL%`bBXF73J1E(8&qa-NR^8dAFzj0_;ZYZF!I#F6^#Yu3ia%mY6hW%Zjl=ruVzPC*#W!zRt*`2EE9)p)T~vy^6}#+WVK#Im*x4u^EylCPEo-sb51m!46cbxg(06^go@ra|*8iI}eTWHG6FFHw04KOv2m9ILsy259z>6wst={Rm^W`RpQ!s*VK1xm5EVAnh(3ln`WDckON_O!E|1%(jgi|vBAm!GSDUlK`dZNK&kZZzF(#ITDZSeTPOwt|7B$e!wi^MKSe#ejS(Y*mm;gQc9S?UrK_;38))$0hT<c^%n6}6_6Sx&pE94+Nzd!Jh0+v-*g>+mH1sko^an$B=Ci1Q*bw(Zg|x>IfRtI{>$A_-3aiYScEI{?1#CYRCmj@d=3es9Hv8ndh+Xp9orB>Ir{i!g&7soq_>?P074{5c0m}%Y!P|!@Qq~_(we_O6g8SbJFcEK-n{A3k**WYYYN55TnBsd{4FpUxcxn_7K-mK3Hp@M#IyH&fqdYW?FSjPmA*<LRteVGHjbn&V>S;v)03iOz%7Uc$qf{<Iem}H`ezqo(2cvx9r>iOjOjZ0utt3~ITLmKWw~m_t%#wE;%I443p(~r8RF~tIDwv|~SfQqUXc{}O_Ou$T2)f&5oX8QGhu3&hGlH;voqC_k4kT9H(4i~#W!{IV@7i>!AGtoo_Y2Od3<d1C`w>t|j0vEc13o4pOYC;}7mYO6=bpYZ->|<KN@A|Fo1tNgx;Y7A{3k{ryc6_AZz-zUQ6eGd2og9{AsToo=;Zfm7I~RRQux9InyAV39=e;LvLs)#*Ws8a@w}G;?Kl9<nZ$Q4ttyB-fDUogSg?U6lFEs{lAV&lGs}x5o==dv(p&+DdZW`?>9NIi0*~K<9b+5&-~vKz9^3}7gaWlfP>}k`8CfqKs4wf?tl=w;*Tmc<u8Vc?D=WM20WA;PsZo4$#Ufe!v~%CURQ4<d)hwL`wGi^08`p7q+AC6($u>$bPkcsSIOQW_44B&g0onuQ9GJ6M`_W&mkg#-i7N+_`816+fp+L}162R~A*wET_Nk%DQhVzJO3l7TvfH_^*fkO^#8Y`-Yl)$UDt1HecHJ4_hVd$VnUZn{UQqY#oy-ul|P%ouQ21N)Sm_No2t%lvk5zld4Y5q$8GR>xRwUX59xQW3c$s>X7nu1v3ohSIc;P1_(E(L$SZDZ=BPge_CQbVDu@e1)$Nh}zQXTIP*CuyrRtfV)d%$4prC%zFySTG7L`K0t1lm+5>=zXe!XbYNUDLYox2c}CIPP7>!ys_~r9X?_7hPnNlfNDalE2x}1^Aste_(4|prUyCZ3jB=3R80z0cC3O^N-q-TH~S;Snn2S<=;F@vgXeEKvQ+*b3*XRB!@SMOq6wRpe#+6<_?_vwn9<Q%6q|XCvw(_g(Qx!A!XB;?2kLw}-wdCqBJSJq>@)(C=VNw#m18x(lkPeo=q4-T=Z<cN^xn+KhIEmmt=dJA?uE!9#$TRrR0Y8JpBS`9N4L&vw@03PWWK*tUXi7MDN8cJ!*|Mji<b-<RYSHIrX&NyfL#Lg#xC?Jyd$I+B6Z+LpVzu-R9ItQ&H8`)09w7lx)I1v|43mjS9*BrS1Pz)%~c*<jn>GagQva7lPr|rd!kpUho{K+8Nigz6Ob=y=gA(wmcH2)3r}V91Qsh7^w^VINfF8W_%`0T%kFX!!j|=>s#eYtcT7w*jm<R62Gwe(<YT`B35NIEPo=(%G25W10a&%sc)51be8jI)v7EFzn=ZOBf$4+z>GsyI$JKq2_=PpLdpXc9j+dbYE%yMJAHdkDt@c%gpnkvWCq1DO>e_HJlLWKhLs@VFiL~eULe30W1;~0}D6?V|J4pDanCd0kk)1&&&XG8wUX9z^{5Az2EuMAKLEr_=B~(j_i#`54nT_48(uBcp6-~uB)wcr9yWuses7RV{#iro1!BjMxmee=>v<3TdSXbD7VoelEzT=4H*a?zVYg%&MKYKMImq6^NGTxc!Ptue1KR0Kl7Yue0v+gpn-|%IE$p0&$<)Dphk_Y0$;_$I-G%NP@Dz<rO-wB|t#H#>WS}B34kks86!ZKn3R^eA<z-zuDnWS?3>YBn0#EE(Z=v@s;-0pk$g}mx8i!n6R)9Ft-Miix1($%5y0=mhp>6&v&@sbjMBYb-m3mzE`-af&L*t&5=2S{#({YIqVrJ$$*s_dHE@mcIT&#=i$mGKZDPI5)e<oG5A%t&9LdtVEFl?;}1AmHIm$<MO<lK!NJH{g*J1POO#NfLP2O!cm**407o)F~J5L5tW52>y=6BSBJuLOeNY8^Zd)GUyI5O#mWkeX9g-6<Ah*L`Lrjysx<ZzmsK=^`&kGt16?(-$Y}XC8N<J6jd5vF6Q}pu&IP&JpWY#JL%c*ZmPqDk35tCBYJ?70RLqR7{V!ovu&POI%Y3`MJB_L{*({X6KoO1JJ56@hUn{-f{=j`>;b{3suy+g1%zb6@K&o(o}@k?@*#)Ad&Tr1=R-fk0Z5hD4eqjVAuj(d{X5pcud0i=M~EGF;N9kWftf;)p;qUe_I>KiK{AQKe4HpQ#2u~-L+#7<&4;U;r_H>JxPaJFb#ZGrV()@l0hZA2J&TctDrCR{5kyK6rVH24sd`47MVZZIZ3OcKhMQPCV0hDO()*4`r6u+z_zgxyqp<@pgP04YC+?oWhoKM{+)kYe9yXCSS44|&jtF`i*GRm^Dp2UtH(X+l7`u8msZbOaM1ko&dVcd9^KW{bk3XFlD3n13Ickg@PJkLS)Z6|q%XI*(i?4kX!ec^&dSmQv2{((^qwtiBZ=t5@i}5qw0j@OrH}62JyAYX2GoYdKq&M=(Yy~0nXIZfwKdofWb!e)JZd&w>RYA&;9+%{|7s4FGE2r`R?JW3x9KGqndIdI+UiYAo)y}w0U=6Ka#%Nv8DPISu9_xQGOe8XdY{E)F79Nuni)~E+1ruy!Hh&AT;=riKUpk*$0_=3%2kmERT)BrmiI=$i&pMaxkn5AJudWE-44?7UC5WBzt>+wM)a#R;oyiafnc}#^rQaYEP|1h8;O5N6GRFMwnXF}KM#AZ<%^tW>h#Dn`Lot$o(AO}A6fK9EMc&<ley@MC3aBz8p*iFp@PzFWhwx2G);(LlOLYw79k+(kS(kA6&&3cUG|VRlKnvEHu9yy%Cqms`dCepP0QwDyuBS_i^ng%WE(+}wK!MFDL~zoXQeZJN2j0zZtYH?`_S&A%y_mwPZmMy?Hc#Vw7Mm0`9%*N0MoWL!4d8#TZ4WsL{c+WY1t0ksew3@rv}YG$stge6oT=XeBBkB6|NAFq3FceO)6)ZZV&K^~Z8@1iej5ZRU@<M_dyzh42+AL@4mXu-h&tTzO=(u%dvG7|J><CUJ(BTo4VA#874*I1*Nb>9o3JZd@!nk&PIjg5J(4ird)}r>7#j!ohzn+~hFWJ}K$<Y<S=$EO4bRf9|344@Ap_+~iaxl4pwM>WA$Su)sUw(bxP=545wP!tlMuUSw;tpZY1rKU(*D~Qj>M_C*m?_JdF*L?caU8)km#eCnmaA=0YsVkcD*PaN@La=**s}!H`0aF_YW4CUej}$(EGX?z4k-LQhn&XG7??wmqCbvI$l+9$7t3mCD!{l@)0!a9CG5ia;^_qt^5o?bYEIa*?6#18`ZWc1uzO_OecacT^z0AJpMhlJ6A>6Aot0bP(I@Y2q#1dW_dfSCWv|(2*RRB(<V~1*Q-tAR7M23IqXQm-3lonF^+VI1*ZH)5Ua@5Vq7l~u;r+a7MNHNcES2w!(<Zj!bkIyvDq-3;XoI8!28&pch5k*<=9tJT9@_5-~#yvJcHH^mAw+Qg(ZG$mq=ea<!1%%Id>=3;+Buf&#jphD&u@2boic?=*Ut?nXqR=F-YhQg#Gy5%93DO>_nL(bkjStus}?StB9Lo$w}OxK>q-mRsQ+3EJmNCDj6SpwPq)Hwyv)-Ah>L>x}UjcZ%2Z<bHPFj)+=S(lRzHlhA5NKrzUub%a&S#mt|%S(#lm;WrIv1LDmJo)3&iQ>}4Ww%5*4wtCM4nE3SFg7=l?){%QY{&$LY;VE&~Ij7Rbgs*u?OxC>M4(_^I$q&v-a#qs!clsD>DtGi0Vr+DPRiqeD}+f;#{u}%;-3vKc5K(g|0t;cbMn0NnaXM3ilc%=<#xL8DeJx|EVjd}$v5&?8oLu*&1{9x+ZXze!;w7<qA_AC|hg(QA;rr8i}I@QvS3%WsxDU-^EZpXloLw4rgk8_Il;Q^-Ft0H#;L8OCH!-g)EPgvc2Q=pi5fTfDS-0DUc`B<YyB{uKExjD!b$jK=H#km$^jL(%hnyfF!OeczCgZu$&#i7w?KCsTobGcDM)9!f+^hxb>c6X5}5<e`Stc?D+*Zd2>$UIGE-;L7@f00Y|a9<@{@KNn7_Gj+&^4PXO%yW+)g@(Pzlq&JeB`;WWFnA$LsHi-A=wQ$f(}o8_qnQ=7tCwF~BBW<N2>}Lfu}L7O@y*<&TgT0DCM?}hK!fNLM1ob15w8<`!&^ykEi+h1=*jG{OXKlVx}a6~%S_duD40?pS`h0{o8iV%dMI0SmJI_h1;)6;(=PCl$76Gv^({Y+ZUHXA&kj(A5W0!t)A?>Z$KRnNdG&1r7oR~TWzr{pt(e>lK8yw{I4PoT!Tj|9{%Lr)RzA8nhWxJxvDEp<L|ccwE*Cdy7`%vMuv`4eO0+D<tarUfRMJL9)7Wz?cOO<?vp?NTgM$bQ)3xqQ2XQ3D4;k<Z6dJnH)&16u=kuMy1sqx2R4BWJiO%5s!A_v-=I?koGfOC|hvQj(Mz$T60(yVCa{eK5nk$awIcBM?PEkkOHUF%#rvfISq)?-odtyem`Y^YKJ^OA8?CpiNkH<c*;Y$6Ct~O*DfO=n@W}&P~1LsAQhK9vL?r*kjiiHcNk0^KTtS0SS0HSTgaC~tP*QX5wWTWjvoCzkU_=JOM4CM(;JaMp@aF@-v!n#MKh-JJL3F8&);BVbb&1OSlaNh$cFm1Mx1sM%Q*c$Sd4*4DF(?|`!UeC_xP?DlfA>0x^CLl*OAb2VYKjNRPuo*UMfOT;|Pai$Qb7O-Eb?}ud<Ax-)gV*HQCqWkHUg(BF1@_=(x|1PmrDjAB<0Y*QGR5EM=^kS~;Hy4~=gwF|v$md@A~}N5vaNNtg{i=NhUR|S%SsZspNjke(tNb!755-7a}shW-tbfAiV~k~)*U%Ta2RP75}x%oTN{~E$u)r>)b+w@Kkb6tBnV=IO93a3hOB)-uwuT)B+tgj%M2@)m*avXEtG}RLa3Dlu-Eq6)Va>eB<y8)Z{FnK4kf!fzpKltCO0$A^=J!v@pnKOdI#`7w)#S}LFL+ZGdXQ~1(d6dSv_>9`h^ixqFL9bi!wERlN$&iW`%J^l$#FSddG`Ebev@WVjH7TA&NfP7L~fq^TUiJuYkdj1;<Q1$>GA*GvEW5-7l0EY|<skVrM*upG(;m_IlH-;+v>~`dT`0p*Xb><`gm9^s=(j>F%pt$NFt47d_@mj(-VwqEl>yK*AAjDA`kr4Ab79%(nn?Dg2Vm4sEMgPJ*EeNK5j>3BkV#211dwBH&yw2&LjmpO9f<lA{i?jm|2rDSE+WX(-T}fqbML4G9#0=zbOy&8pIRaLh(n9*z0HgAEtg=+N0fjUm$9)9%zDh=9_f>gin%u|14+&DIOFW?Q8eT$2+P7nhqsD}lz1YMP0nOQc;Cji7;}j4!9~1z|G+Z{r;#@oi|S+UiCRVd;PS2`$i!y!*YD9}Kb`p}5l~V|N~RXf-`YFci#ue}pqK1itYLkmDJ1A{u~N-cZ>(<_XbeO~CR|0)RH|R%PtTR%HujI)0@|?fIu|wd+{wu$VMXW^WYZqD#%pH`+^{`5EtCm|W|@ghi1aaoZCK8zByOB6Qav$*1Du8j+r}<>UHmUnnAm{2M%F;bcZ#<Z&J4aY4E9xE}8KH{=N(*KN$XFB)!EO?xwcOj1G*@D!aGHcp)FkTKhwxo3+)A$~AZAd|tG^g?DSRwkPIY{F=&wZpI3c3}-h67*z8P6yJWYF778(~l2omc1Sr&0{)qu~ZXYl4m0pt0AXUhKkZ9Gn#IA#!`Q=FwO#yy&&=~V%?auhU?g!D<L;V*=J)wt+#EdEMz;2`{r$|aj&w&fhpdA5{ARpWVvPIr}(e<jpVp>DtiDhM>mmgViCv5HqjI$L@iQdQVB$`MD7?0<JxluMN~F>!x`k<4g7Fv$yi)KIjvddmS>KNxA4|OBt|=`9KYIg%Ehw9*dc;S?!Kn+P)cq-^|keU`FsWhZ@GkDP_{?y!BLRhx)aLSm<`xPOLit+V}bR5<K?m`2mjRJY~vWRRIxp8BUbOSYDKh$67Pd^^6WKso3;kEXNP4`QUPfcWZ!`UG(Q}o2sK;`mfchIL&o5y7XpHP5NG8qgnG1)7Ftz=IQ|XzZaI+o?52Ol&F)p)96{D}F(e(7En7uRJ3<*+tPUJ5dB>0>*$gd(2Zf5Y9lm7bVnT%jjRN}&1L!KRynAn%Mc)|{w(AF2sOR&yx9YLa;Mj^0A3?NYd}(k3w26joBy1GH-E890W;GJPAqje0_7bN2hU%S>qGNGf&0IzX>)z@OzV>)a5>a)&A5NGZ;wu}fED3ryB7V9$WWTak#enRy-XaI4-vzO*TyhJo-cf5BFV4RP)Jg(RZdT7j4>nc-QB00c`FVE~8R$!I8mb@Aj0Mb!?fivnzZcz-f_?+7(ywiR>6db&5M_r2KOa!QPUo|dwH!|Y4KGg^<2jsFo(tHhne|7SO?}{kVTS>*ni?2lCriU;aB7FFjTcLUmGsQ~kW)PRME_D)JA%ECQ9hu?cCl*NVE|-HPK1ZQ|Cktl>!vYsb`P%@BcSQ1y47d*e6GoFDDCl6X7M0Fl)^Q6**x(DON1e~x8o20pI!}4B1QIpMAcRY*EXsp$?|ciiV^{4G~jf<>qL|I&7J)?58J;j?fw!@>)<~QXPia6bCZlpF;;BoP|R}#3RGkY5O-L~r6zoI%iE<q-Uk27H#`5Mv~NJHn)5&=cEa)_;M<sSlybMyY*Sy47SgZZNYEvxW1CwpXmWR#kCz+yp+B^I-;bF{czLg@pGxiO3SQd?!Bv2G*nF5-rsabJM#@hI@&k8ZO;)T+(K9FzR}Qm@rBy6cKXCBLWcG5W_wjnZ3ZTM~&OEA`IPjZ~F>9i!v&TG>N>CRmOMcD>IuH3{nWciWM3p~&(uW5$Rx+RtE9uz|%nRD%D7QF2W;Wlwwyh+=c5ac78o7d(k{nq(J>YeYx0AsGK8Z3`B$FL*m9%gsUL-lO7PPt?ylg+aw3swDNGb6pI92g5Ai-bZY(cn{gevc4YK)n|qb}njM*%FULcjCrSe|z@nhY%H3_JU(#>{8bnjUO5q6RJqE$_@zcog+HpPV`AC1RJ)(iAARBnz1Z<}L7SVZV(_9NlOY0zevfk2Ruo1Sgp<mvj{k%1krHfi5A8Dfi*>%S8SXk<9>%LonV#j#ZQ5TfL1T!Xi$cGJr^Fqk&^nKG#}9lbl#RWc9$~uUhgq0bzrqwrPRN4<NThss78nH@dB;Ei#lo$l`BhG@MbOA(_gv(op|odT*1)z|XRTTZk9^hrfZ<v$q1Y4uM5Ul#k1Y3w(A4Tf#5L22=Y;$(wa#=;p0|Sj80I^^$qgWj3af7wx+{Gxj57Pc)nID86YDzOvn074w`orFB+0Q3K`t3p1_J1L48Dbw$>o0z+Zj1vMk@Gx)JTgJadkm~H5XWNsK5Ji?<wNbj3~J<1s@!mT_jCYzRkiNtmNBuujOd`C4~o480kupoaTBk@ra;o(i<KK}VauUC{%)dk6QV!H1uho;xeNhQVh7eg?&z6J7P`XiV6JplWj%{b+WO{%#LSmp3YXfCwO!I@gfA$e!3<1Ggn;Bqbo?=On{uM%Mbo^}1oxFeG-v1wAXsqjG)3)p+HJMS<roh-1feGiH3D72;g$RmuBdA7R8PM~L{8`KB*T&B4!v8n$Qv08JFY9J){>!AxQjd@tL(-91$h*PPXObGT+ObN6>bf2YB1V9LXLIvC~wNk-yc^Dt@I97lzSZkMQrfdlXo^^|Hh)Usx!H>QWB1%swXfwdnSJ1&W_ykvCMOpQG9~1#oPuUt7>>3sr)euh88#R_Xa9#&V)a}tm@gaB45i#|vzHlus9?OEhKP$}ieTK{DSR+C#^ofeLKg9Rb2*!X6flxFAS4`cZU9{5m-~Ii5Mwo!3&HlFsVpUggqWv^sPBIZ1&06FyWCwVMI9y|jw+HB{oJ}}TyV18eX}K+IOqfWOnC#6Mpd}-a@!9>3fl_bzrffnj!YE69AD4OjmQte@z7!x%Hq3cIAyr(KjNf26ZPbwB(*72E4umN;PUnopg5PxpSs_N{6lO5^XwZI}Z9jJo&`f!C$KHb_$ILcAgWmw5bxTPqkx2S)smHMNLyEJFMfq{T-Jh)@x*sZ!#yB;;4vnM~sZZ2czg+kB=2-geehcTSm(#6_X^)>%icSjH(L&PMxn%}t%u@ZzvDY4b5Y;!%$pLT=`^FbY3kh{}0V6AY*?++RHqUwPq#Fa=X9NldsV{P4W|Oj$^@Xbvz*=#%5!@B@H_C$3WNc#KOjkmpKRojO*{c>vazF9klUqO4&;k$cCeZMVxBpGJOH&6KGkx<lp7d9rtreuQvG3efb1c4{n7JSCalGI*E+G*T&u@n>=!l$sX1kKh`z{aKfYtqS?Cv|PPY3GA=pK+KMz`(qHugmBdpDW}J|bXO^Sv%8oCbSnU<ojmeV@E+&w6|I2|j%jqz?-F7AJ<20F9N1#ZN;Qad!Q@jnsGHKz-ys91)iGj0WuFnx2pR@Sf@C@BkS^w0Ky=)@kS1Q`twq9SBL_^*0OCGgb#F2>GtBMahRGuVmFaaywn&MA2rcV30czlLOZSSq`sioeZ_Bq?4Cd6I%xK|AU-woZj#B{XW6En!yUUjUm7E5;~k@X?cY1nDoj2<LO0o;PB3LCl><i_Fxl7=h+3gd&AOKR90ITs&0Q26~hulV%0!RwE|=-sEuR}sp(Z1&KtZfDzOLpeU>5$l5&1j0w_43`iGeaE)<(=Y_=5+Xu=*f5IHdU<jXoBb}KV8l8P3MB9dXg?ZR<3B9z7pm|l97)Yq)@Q!eUeqCYob1U+X$4-WVv3zQ2qj-Jxy=}WHK4akYUrDz**(r;;Hv~0Exg^=%-ECvfbg^ba3`gjGNNnLa1$p~K<jp%|gNVk}EFJRi|JhHpz1}P_@^Rxb_q80<g?3+}16wRP2ROpHh$lil?*JD{p%*LJaDma3<yh79fyi2BC$!CWiRqBPTK;!qGya`B!fi`InpA@JD3I)be92Poz2Ky7E^CA0zXlKCVk#x*BnI%npEC68E+!=7eDsbgf2rmHcssakZZ1MFr$|QJG9}mzRhy^!LYJM&zf%G5?!BtAACGg(~KmZ{_!wmo+>GG9R7Herva7b64i%{jUXnB((`@U7=!bWjrjQP8Pu`2T>y0qD}d*P`e)(M5<JaiCd-NJstp6=i4!|%*9<2T&SNI&q~3(*D0lwsa|dxv1ZS;CnXwtzM7y<ogPXvIP>T{cSPRoaplP2U>GNGH_%fpN8<9IXXz+O`CX3%&BvzZ^WV)N0J;|3dRnj2QBgo_;ITsAJ~54837Hq0c#fZ6J{CST2Mr%yQULgQ0BBDXemG%CSuO0DtDKgr0M>Y=8iMrAJPXvOQX9%BZi4Y}(89cfLjtU!T7%Uu!pTr)ipoCVbSgXYmgR1kPeTZ<Tkw24ELB;+ehz*f_c%%>^4@tf4a~V6i!F!ts&W!kMRR0s)0cmkR8+Mo_}7?HdaN4^_1#2_M=rsb==$XCbEuuxqrrg=#E1ZW=IREe@@!Ng$P9W;y^FkwJ#nA!xQT&zmZ~3j;}3mv(QQxZH5gVRctpO<}yr^qzJ~Zcg5B^DfFWN2IF(Ti8orvKfvNO!Us0uh0{A$j01RxlGwZN#H96X%Y&ycSHz_kRp;<N&aL#>-+$qm5)z7+A_mjLwVI-Mg%>p>BIIN*j||qmIsw0)ad0Tg&dmrd(>y(cKd$t?daT!_tgQ`M08CFlV0L%x~7WF#!9>qq~&$EkTBwMfZqdbzmZ1S*ukpBDu3Em;^=1dF0hRH4Z5;(LVH(aOPQ#}Ta3$05@DA<_PtimaHv3PRF*HWZQTNVh<%&h%qE~7j7~p1%d?Avo4i2%fW2>hDHs9hW7d#uJt?=s@cnC)mi4>WDA(k56>!~R>K*IZR`3qRk2)ER%N!ihW&`=NqLgg0oHisErNZ3@NlG>YA!%5+AHb@IX2(R(AtX3h_27Yy^HUYRC*3-*GQeh<MP?`5{Rq=(WPDOTNT5d(5Xp^FgBbR7wWm*T2Q0z=-+3D!j4y{N2OLVO5UUPNQy=BXtXwzB{w_^BJrmgPTj)rVJp>(UVQjAhNgk5RNFMKC*ML<`QtTQ{4H2YZwQ%Ucxr702>J5yP0JgfMDo~F)Ff%hV6~$H#Du@6B1@k-V2|q}h8T)=+CYe%7DbmWFZR=N5{RB;o0G$A$0Le@-<h%YY+gJ7$M*yefojy!znCLX&M46OTr8H9tZ?0#5Hbu+?4U_lSr2k$zkU$<Jm)UabT4w3#+Vl64-P>+!b@`rdG6msWiIb&d?pS}Ntlci1vnAb8xuK`CX)!o(_Vki$FR^>`bvDiH*7wju?&<56-t4+_U0rDHB#;xG%(>0y=e;H{<TCz``9`89HO!R8;{GeGUa`Xk+TbR7kYsl@md&Jv=pgLKMDGsz4wY+h2ZT}W(`ip7lm~<opw);3ssf@xV0(}>427W@X8A{LeI<{nR|T(P#a)(>;3#OU1zcxOX)tT|ZL91+FW7sP^RjhFQI+L~d8}QFR{Gv;6M7aA1VDh1HLbTa%Y~itN~^R5Bj=vnsm=%6Tq~Hz71AtSd6(@m;Y?iPfC~XB0|SIj;-mbu+)1uC4SZZD0F0U>HS2L9P#@ZlHNg8!_a+F^p&AIJg#HG+oYm!W$+J<-ik8OXLCt1mHXxor9!ldurFb?IXoHzeP8^t0hoVZk?0Q~XIeC67_AD>+$ip%-g|teuX$3B=m6_`CK@dfOJiT}?`rZN)CE~Yaj$**}PvVn)#Y@u@(0%wTO_Ssrtr#oULri5?hTro^e(l9-{Azj5%));yv~9&t&=^x&yM<)A@?tr;mAwB~+?c72lU+B)oFb<(zU_iX&;;u)u8r<KmIcGE>f4W->GF`Es9Xvz&ReBY;aqP+LY_M9J3$qgpANo&om_OJrc%?_?6R?A-*2k@{VX|Gs@h*w-qBP?^{Rf>>P~U^TDJNE_Q?tjZ~}&ftfOk9NJ(qMU=Sn}lMJO2kwgt+Bu9b10onrin>jg};LKwVbF$>q8{PL=CCNow>BbGF$3JqC^uWy0qXd~5su`Au2>eUxo?O8v!h>MIV2l7)Kp)71&U$D&LBaC55Qui6<uwkv$aFoL=U_eFG`lbtMn^Pgb`ps#*AJhN3YU~fW9enEFC4`L6pLitx?<!?+@IVLrDY30jnXJM%-=U&m_oKsMqFPbbM6}wi17j;Kb6Ae=R*;8OhF^HzolJ7neu79QlP)!67kICh3iUOj~r6xRa&@|d`|J4I@@zdaN3nL0(6Hp_$a`2v0(pYGEz>hcs!cD(nAdUjQWK$R5BEh?+&{M!!5Gjw1Y$u1m}|4f{+sKg5#oZ_XRs3bQ2LSyT`cTaZe<FQ2HEM_~GM^B*~N)&Cdi$y75vVXql!v>Quh0|HyTy#oVtS+94S^BP00I(FEdm$;Ar*qT$`bc*bzf>*-b_N!7Ml4VcQ|;^(p-!r9?0XTw<tgLSIJS<F)=CPy#%nKf5#^(OOM!BZ}5?PLCHr9#Qx(7IP_$(RA7Dnw^LD(@FHP%a_}Q(7Nv0FYSivo`#vaAUN1;<F3fGgd`lMssXr1IWA@55S;Yvkg9Dt)qZ*GN=KfBgTl~%N(R~H4~~?AGX#=VG#44m6&aV`iZueyK>dhiPp#2XSixUpFS)OwjX%^UOf@qO`tyN-unRnzvhyrKi!E6<yc0OPV({VLiD(F!}GX?_5ml6O6J6bF4T~<vS>@xAqNafS%sl)444cH7k2IVGm2RC56y;1s6D@M$CUKhgxPl^r8rQ8Z#g$#2;fioorT1Jhb24=va*hEp*%sB9qp*j;S*C?)0qF%vSk`m<Wwh}j%7^Nw3J`yRIm<cJf$piR>@*1={$%Tt8QLq)e&rCExM?4sV!LqydA=w-aQu;Nk9U-n^(Wo(rn{oB02T$KNqGs`hSJ#JS*^(8HPP>uT|cc8!;2f8*f0t9Y`&iXOU%+-MjkxCQI?EevZJQ6EMNUBf?IWxFrb-%;!n^>OGkOEKxn*mn&(PKoK4J#mc~e)RGua<==@{$)>fHJ>ET*{1c`pow1xzbtv;k6h7g-$5X{cdryM4hIH!uZuv76+J#qlJ5-p3X78#|mPVGL-0~jp1yD^WJVOAr%3nG`hZHO-o7heRpwsu(2?Q!;UF3PrJvcH)_bHM=#Gn2Dz)HWDbDCzlbtK#>R`M18CDU>ieu}Vr!n+*NCf64dv9W0SdTflHxLfj_yoo2)*fbz9&SFgLbEq=Ak4CS#o<+Jhc7d<L?(v|ZOJHHPPdHP}iT@@Sh$xWeU)aWp4>`sMWX&<txf{Uq(8ni*yCSY&&3arD1ETK^20+oa^ed#tZsK5MbtR14prStXF8-uPt+M~_(K+Me*4w8iR*uOlVarVV3WxLV{a9@Cu^)PTT}K?yR`^B`wFX+Px(CEcuae+9VoqX9F_G~>sIClw0{R&N0DLi8a>_>&z>8LG7Krn;>FHp5{~n<~@j;z-rcBG3d<lU<A-2YsRzf)BRL}B`4sP!N;oDjanjuUfz8&}nle!t$g~Mt@-PLVlD@N8XAb=cRp79Gl-$q{=!T05f8gDl~K8njX8Z~ncfx<=*6VWu1n`w;CfN5a5e4__Z1_f_-*H)S?ZbR@!jm5QmtPvC)4#yktCCQ#XyLtI8kdh<Ji$uHIVJZ4h-eA5s<5nZlC0>0(!B@LQSaQCjgF8ASk%CrVagNk26&>Jox6Ln+K(o-M0~c$0ML&CAj+q*ypr3M@X0e3&COHQslsWzB`k<Mjn~DXSrueBt$0hxAvEc!_A*!@#cZ+)K`bG1BhTRr#ezN%(E6Sl45EI83KNm}ueS$oz0Q$3OkxRoMhj=2lw>GVZ6m)8dR4_;-WI$^+D3_clxEJ=Oe#4<vo*KU7@dhW`ymet^cuctt<KV5JRsnIj9cDh{6`EWM$NgVSI98?LWU|S}1U|#GHu^j=;U07?(E^#)d3!Umv>NZxPtZNhc)4CBt=TzSv4OI4tegJm1{d^~n9%ZOgi-#D55VfE?el)Z5s29S9wz2a1KtGqUAc9Vevmdv|Hf7EnQwU`zIe~`a^42EbJ)f>1x){`ohc_*Ok?6`%0wdXBoe^VsCU?6_Ya_BCW(%|r_GhnRXr3=6l{1a`L5X%th2dG3pnB0-rB}v&d3%YR8D0aVFNdQqsMdFwv?Oi!bSQOghZn+3X6T_pOq+kQ7oGQ3AyM3Xh1Tt)rxBYjlCTeI&jt%zD+6JnMG+*%E#RcYL2YL>GPXAn)0zGt7+u~=$%b#n;1vP(v1iK4`0-AvmKmVhnDSm(kSJZN+>t)%lE->3*NOkOloZ|JJ7}n>d-Sq$9u-WbH-;Q++{NdZ+bLH0-PK+`DlX^2xWen3D>=klUpq3)<+ykhBzJ$r^@vKuGH|cN+v$pY3)W-y9Py0<t(%HdFuN+DuPF-t7Kk#ux|g%1NBPtC&4_<XiwM$D1YHuvv^&8vF~H7)(}46_FZTVnh-gAG1~!8h{$+LicCNhy@=3bn6T7xXG=H|`vKCVRJw5|_|<Wx*>>odkajt?rbf+1Ku+Kd@N$HNK$288U%Cy~K!=Y8dsHRB@^3U*Aix%VqZ_42?kml&4$`bR@N*9C%D7b*UD%QnD_j8ui5Kx6&d9Z<@{oj51h^sMMqh1_U)PpqxZhbI5r+8rqcKb+eO3WDZ4PbO=87mPLx^Zfq51G{&)#O_n5NA?K|~k4qcrJwyVS<v*iB#<Xexdw{-vn~2xxSYVgX_HEy;pWEJ6gP7ovs0L>bn@MJPO+rPbE#xWQf$?AJU+pk3M8&K!wAsK^n>8<Zl%G*%VS<Jk-Z_?7tub1yYE0XTis77#1K?F%b*#EG(K==Q0jp{18FmOe&3uGQ#iqY{O+hD2MVHX=BFc`N(4w^GRIZMyA|AX#a|s7%fDqcf6y;`R#lP@#eC<_FCq$neHJr`G$JF?9R4oR!9RLJ)sOO0~DJi8?jb@^sGH&qx+_6mq}sv`-P~si5|~&umQiEh<olW%Hi#Hne7f!i9-#^Cs3?77i@iJ{S$1&e#)3IZVfs7E{Uyjie(+F71F#>kE6bpSiL&0s*E|W%m~uWV#LnbP|nx<dTS8rq6>r($15g2OT)VDzo<YEd`>Zp4kRU1!?{e*$zy==+apUxkT_6Is=7fM=|qb5}TnZ;8p3<pe7TeQytksCaC$?pnic^5Tgz(z^%J}c<$S3g?Lz#)8)FPHHxwt?%|i?$Baw~k5RE@5fi4x7%5jKLg@lAWS9I5bcadmXwkGv$v?dg2Kr&flI(G;NKlCEaZp2gYfqfUVIap{AqW)OUeJs3S$z;X;9spg81s^A&3KTNp*Mpjaf`4AfA1lI6CRTEZY3V)&;U^(_n^oYD12!OC3(Q&f}+@=rQV+Uu@8=84ILgxPIemaFQn1N&tAiYEFWu@oNy<iZfh6}^#^y|8t>Hi4C<8`!v+1Ujgr{4dq<2Qx6!ki7V!=v@()idpsD4S`l;CHR{RuQxPnNm49kIc(x54-P|+fV$mF`GohR7?cmn&YqZCR=Wq_LsD9#YS+Q6t_*-B5X?2cQNJwa}3rV9ehD9mKIB%dTSOuPy5iIHgN-K5dU+qk9S;Kv%ggHb8;QRh(#b3@j7udj;9m>ei`K+t$gB_7?-a;C=_oHy=YRFog%ckY&;wv-uLVNo_v$IEICWS1z{ou)u~RESJ?ym<>=LIgmUtOfsWOF&$ePzKiuE+13@082mziBC$a!XUra0}3IIplRdi7Auw1wnCRe-5mPNM|0Tm!;=J<GIV;WM=yt(gF=1WHXb6-QGN-L+ES)pR&JbEm;8&BR61UH%8x-N-$7~bJk)N*ws7i16a2(5al3D|qpArcT~k&hR^%70;SYa$K#WBUmPJk}x@do{9q>%%yoVfUrcQ4?qRU6qQe@Mn6^#oaPuLb9xA&CSIwELEViQsoSMrj)jEI}jIi#^AdgQs(GcxQ%k!)xIw;=G*Mg%Jh>3&P*^%F2j&Eoe;1kDMF6Ah%|B>Q;(TN>p+8$i5$H0ZbYM`}8S<GVd<s#*``Cjjh6Ao6w@Hm1z_rEK9AL8HncX-MrPt{Dk3XT`=~_ub!*8*`T6@w!&^u7=mO0afjAwcGZp@<R9Ml&y8g$_Pu8*}%;n;zMAK^=HR@f7Aw>7ZZ#@e6&F$Se1!<`o4H1=o%lO$ewz|x@Vfwo}z+mTd*m(#S)@7`^#gx94~Cha`u_e%`UWg2<Hgq{S?s>EJ>3==PC_?&pjBnyA&Ra@h*BF8;YghpKzsf^1s^p>IAeexMf~UIaJz1*~o+mqr#G<by2xo;|4!nNO|SFA)x9H$?2xqG6u-{<EpnVGuob)+<%|9LaTcSl{}M$=rT2N{=*0n7H%p}aG(}CtsA{#JKM&x=`~o8fdVd<FZ9Jc6Hc3}2HuG&TZVoT(=Ca!<0$TeHss7ygB@rj8|gJNc7VzzMxK7`bwnDoP0B-~z-sI)z8wLu{!it~{gK&P8XY(|gm5qAVQaBKmYNRT2^2v4gaNbBq?ocjc2HQCdEb>E$`O%Ts7s&0^!P4%W&E#~+QY{TtN=g^-*dd<$3@Yo&EO7S<5y@ppWccH(ft@53`PWKD6vkP>gjprUoGe=Gf4VVyLTFsS))QO-Pf#<dGnd?|AdPq?O(K0yGT(lbF?oeVaZSN);BA_AhtYuQr3M2b(Dxg+UU%dl%ed+=mva3CEQJ|U8i^lJ;WOzI4VIiR)u+CZd?n~xk>EKzrg>_dOQ`7x2->;d3&7d^RW=%R^ja3`Hp=kFpO)h!__q9HrC4p$0NGNg_20Q*VbXpnH+B0FN0g|?hWo=8{*0yxU2b^L)eN7YL8j`$%_8cxh07TY!?<RF!8C2f+7zk$T!?}18xDLBAv_`0gCZrh4zbO%uTn{X9O^mEirp_X+s~c9Uwo}PN8-CKM#pO19)r80)MrH$w5JXRICYYo)`kpAP#j<bLW5|B&&gf<G{k$>`UUT$#GdR_WDAK`V6KRPwIW;(hADC#(E|>e?^T6R@b=ikonS^1ZCu#)`BXzc>H|jS5GCAyqLMoQ{@<nnof^wxj4<mG*^jE-8A!&Y7(bxlx3iq3Gk%58>7ZZy*_##z~fbM^TL7;P))z%5!2Y3ZE*G$t;!qF>*P?oJhQ5=*L8+S{S`v{p2Mh_C}VjoqsnR2Muvjgl5BiL{HJ{KfX%e8S(LKDM2ri>fhP7ahnNR{tAJhgET-hp1t3IXXB-5b0!r{aC_5mHC>;P$0-XvE4Im5+fIPLbuk9<aR@)%iUZeH;;HlT<AA9d@Zgh)GGNqJKq?SAKJsAW7B)}>(0d)dx0&xP-|7zUv>jVhtF106?D`VD7vrKg98Fn%O-LC%ujtm?qiOsoZ;e5v;4$8h-!<BrMGlm(p8UAf78Rhza5;3D#uE+dA>dTwnnj9|!vxm|#zpCU~gQj+7=&PI6(%8J7olLTlC?BfvF{-g=4{eWKM9OkvSk)*fl-@IsZyepe;_Rtf)|rux4I5N<U?_7eJ1{b*Cbdt^#&D#{WDUZanopUNu$|rk)kK5f0VX-xsFOX_AbfNCjB9$!*O;2XodQ5-w6h%@V}8>$w(MPR$7{?T9iF+NuH6<7G=SU89yGw|KAc3w0%;nM<)mc_;NJxOQc!~4P136&++&@~boGO=cT)XjWf$#P`NtftlLF<UOVX!18d%xVk5(TYIxSG595@sP?66o3IB&CYHD;a67q5S2FWs3NesHMGQXgCXWypA8m%l8$oQetz1#;6U7p0VEs=6^r`FKiQfLK_X3uUnYS;)b%E-X$278d6M1TQRT0eQB1OGuMAO5dGqqmJ%1I(cqx+m;S!K3*3G8VB^Eacf5}_|0kNb7=COX&ZmY?I36nFn^tNbI%PgLu{t+g9EkSoCCGK<x*`Z7w57dlxmbV<)V!@4}2;0xZy7l1H%;qgJ03zh5B|bJT7$aGFD!86C}Dde7rjOFR!^>CrG%LDwlI9N653im3rcyNwqeWhl~rX`k>>3osVT5*o?9-TWod`Hzfl~nnmI`>0}3_z(H}mxItf^oWw>E$yRYu!TOM)?N+lU_Gid}MY(|dnfh2;T_4p3LCyE-pBhppy*tXoY8Qw~1ZRV{c`r)Aq+mrwg*8Kl?xNXA6PH+lp}JA^O~k{ZsspD2W14=l?SRwueovjz6G$0r&7WLq$yTkhDrJ&9ERSo;W^0SwWTKf;^q`mDjI5qfccDdW_J#L3#x1w;!{ztrc>0MVewN$3i5)8+NuRoQCS#}>-c`Q(`;dE9A^u!jhn%LG4`VcQYGynKmRpYAoxPK9^fBgVy&1~ox9n}x<=6ad1f6?Xn|pnfCDmqq8w6STnD-+&{`2k~|Fzfrt?bDy*X8rP4Nb%Yl<AXoeH6krZzM33rR)`-(zZctNM_vn*=#nej@hrnfP%0F^ImUv^Qd9d?#b~h>t;K3Y#XLZ91TxYUQE`k0aHlJ4K%<FZ_Kz&XM!HI-Q3RO)=9okdp7D=>O<#0x72j?NjGK}eQUbi%_tfBrGyBPgv1EdOqZ?|p+YRI1(m=FeK6rjSm#7A2@48HU`$KEBS90~Gig(u()Dx7QcmyE#HEKlH@Qja4<t$OXkU_&H8Y(!Bz1Ko{Rq;1oUWvh@;X1S$rwYpNv{k^E^?3ydGE0|@8CH3WMg5PAIa*>(lLdUsRu+x)C1kB{H)T;pT{v=WY(<fjtz{(C)2D+mK`0BxiXFuNtnP)@Cg(qD2J{&9L5=k9IBye8yFG^2L}iYjSbwmI20TUE+9CL2NY4Co=j6G0`)0pL_)0OhUu`tjfNY}Mg&Sju_z6L5FE{Asm79#p_D!t@Bs1LIE|c%4iR@Ej7+eibElD4GhlXbm=tpP$i*NRybL;s&Igm&yH0KIYIEtOHZ!*dJ$tX;ROy_#-0qZdS$FlHtwRDBCxb5i1#BZyOLR_Ya}T{LE~-BEt~yoyu6q7U$D^~+Nn_lN_%@c^Y~A$BR%SX>t-q+wpGE7kd0qAxDprr#e&=Jii5qb=AV49T%12Y}m`PmrwPEGTvlMhnNIq;jM3iw$yvnOXj+rw!W5;##vp-Y2EW*O>eFM5OkDwlvF>4nHqkJiE-Xm$E5w>9qy33R{NMBvus%ksK`0~y4@!@79lVN+teY$3~H7Jf|`ap#w?n;YhXr!gnIU;1BU3MC%!RpCanR+M*GOO}_>v(`%G@k!36kw<%5=$kbAyLYr&;JprkL~N&U_#bzYZI8+%(I#8Y7-a{ZJdS?*w#taWq)Sx+oe-!*CEbXg#nL4kVmflG__9mdUvPQ)aK^yCn07|{#AV@6Ud?8>07Ux=mbSAJ(9a=dei>$Lhf;OZ#!9uyLF#`P;=;i^3bolOQ{w2z0(1jIOusS?ox~d0|pEj6o(C{LYYuhs6bJn(TtD~x+e;L9uy*Ltp*y33Jg+I;79<Sfn=ZpHI<5^DiD^6S|1J`DyB-s1&GEKr=ld43l+s+@L<3I4Ul94`fS(gE}OD%Ius-ciKn711coURi4^e3IW<3?{ydfO<Ll{UJfwQ&!{@#lXmUMh+-kr9iAbVIh1MtKrZzfxw|4$Ihg-%Dhbr4mew_Y38s$olDgR}!R+&UUwk)W&DqECi6w0$)SDX03?F@p?vJ_o<)zpZBnwj&YC(d50gtNAwj<JR#(XkQYILd5N+jOZev3owd`aX=`(!?Kk)tx?qe1f3wiT~+++N5q9L!^g8zQfZW5*|dvZne0*`vH^)umb=E91e~QD)>ku$Y4;wl1LmU0%f7_L4Z~c9gc(Qfr1%S5OE?{EC>!Fh*WR^1x^4S8yPCZp(q8O4vh{)aU9k0Fu(*Sg0XNqEKozD7{wzbgQi2k#Dob@YwJ)b009C7sGuMr9T0%BMdfFD=sVY6BuSHqpZEM|V{H;uogc~l(+9T<`-9nIW45ZQp6q;|zvhxZ4pOI_P20Kt_PVoV`!H)d<0gI5-n)@L>NvC6MQ19jMikv=qy3DTS&G_gCReArLUzqgZcUw{*0$SOw`G%2<7V*prdoz<l&}dNMyU`D?q0SUP=mufFjxRU0S%j~&va8p<w%E+4$cL~fwFlwxQx47^LH8x@UJ8yL3|VB_a1XnPOhHrYK!XKm6I(N$!6?L#4~63p7pn`|K`H8#F4XxdEz0LqAzY*Gh`JDhYS%BPOywHCnB2rWRhIeElH2`thQ8Th~ZA%<dQZh<k@d8dI?qun5Mtw?967@)-7iG4Y~g08ZTW|O3J5EJ-(`}9oy8#wK~V;!f7<3KvB!E<wMQkmZTP8_18yw5)^IZQ?v|vUOc*K6pc15foAn;6ic;fmS!ffS^^JD#ARaQa*_fY1!e+Hs&%=jrp!(%#m({&ITr%)6H#a=&QcpEdK$8_dv<nb-ugH>Js-E~-aWhP)}D>yZ1SQmH2omqW#NXn<UGb6*o<{K6`7Z1xu|FtkSBtob?mK}p%N=|&YQY=K-K(b&pFqcF5SJIGHu*E=gf8Y<M*36w^VOek<JWt?A=+j_gJnbgp3W2DYH^rV^lVl3;l^trgzztleuxl)y5U)YCCrUofE7yR?Kw85%dBRQ2-PWkBsE;fIuJ;^`z7I0pv^K281Js<sK=F=k`1AXBBOA@T43A9J;G8`Lk9#BA_B+@|3%<&8gJcCNhgsp0xaCXs9F`+Ny<mm5VsxP2uMua4Z2i;+_o)TFM6hw_t*IX1oA4H%!=o!EK*rvH!ewI>^r{F0a{lRBDxYk*$$~4u1sjbAXm#pxRdf!A8VIqUPXG$H^yztDq%#fl2-cXs880@EHb4A|#OrjM4mbe?p&Zm~&RWRl_-P*64KYI-9c_St=cK%oj!xqZ}v!2k={o*_?2q+}+K(^Me^%oNQ$AOTJHbn*~eFx0~k7?16?oH32pWFgJq7Q}jUySd)9VIkHrP<+-e{u|4cr-X_EAts?dIs--mBCup-D@r{VRELuhb`8~J2B<t-9+=`O_4B!T0iA-Cj7Z`mjWWOW7V&HmEMI1$tQWOrI#J|pXXDNqEL<vR>@%F-<FV6hFLYkY^_+N@)O9N+v4+Q8QW(2{pX;3lwz;Rit$lUJyDJNG|D1}{~&J}V2+y;_TXCPz4_-H^U!}frN+pkiH?-OC2RowzGr&N0x<5_^?9w#G4eM8vhj~=p8d7y^VXTGmvByjIYw4o@zg%?_~Yh?xLl(9>|s~lwqMI^NTiM$2S=`5XJ<bGeux8jw7H-M%ZaE28Chj&~v2!i8I<ca_=!`Oc^lX{8mvjTKr%~PM`Y!4fV%HvyhA&Z8~1kQGhHtol_u_DYxxfWH{XH#sv@hxu&Uoea&FNhOko0Vcx67+hd_z?HQkd+wblT$HRxMZ9?&59bqn0JTML&VM17HpjgkmCL+TTUHIP-H?Y$we;04n4cm4sgQ8%Weoc|GbnlCAx<|sm&<b@T}j%1p5boD{#t>kZ~VlyBn)tPiDoIs;J6)Y?=S>M`*mY1&?==!#}Ak1LVl#t~|s`oXh@e8w!8cq@PK4X1U%Cu!6&Hf6WkZ=|`yPpLmGS=*Q(Y7U{-uZt0XSsysfRg*!eysl7Yye0O}fCwQ9~mN-l|GSp-hX>x<kXU(6X>X|9*9-)D3o!P{1xre$;L|Ny!E*sn@@Jx?XM!qYWch}ZI56K#>n?bi#0%U$aJEkwJCQuJs#jMJ*h!O)h2!Z`%fLtra{bk7^gP0QAM&v~JE=dcp=_1+P=C5Bde?-FCiz-EBp{W4a5d_qj<{r*oyg9h*9p}(<Pbs2})Lgf&id)#h0@3#HO5O?3z^sD!rWKr1r{W|;2DFWVQ?JF0ALcDHD{Nq$^lS+;jF;U!{$FDX_(Xrk_Tjg=K%al7jA*y6x4~8sYYcAfxP+)2ija+FI5L>sp|x&ZlXuW5G!#*@2BHwZC^=+n#1uF{0f<=_5><cz9O_qhH0-D*MhzRO(NAxIg8;}3oCcz?@(R&eDlLM}ejhjv`c#SHezKgxh}sZ*^@H?!o9rRq!hOd=!e>1B&l!?x6km9kFU!%++Y7$5ed^=+BJP3Vr0}zdYt{gRv;Q0us*?Nu{taEJ3t2D^r4m``9319-5eE(YM5=<1jFpF+17k(!$?a)Rpw(hcptIskj(rpxRQ0u7vW?eE=>K6W^Nh<)Y4IuGbGLhKWo}kdfpb{g6T@l~i}X2!L%B~Pw~VhKPcfivFJLw$4^H73X5Cs^`~mXkv5wc{OsqiKA5%nnyI}q%YeluAqV@eV{AC^vow(_h`kTf_M~AY@JE0Yi+}PuReBc1)p^XSnBpM-vZg)9+bDYdOZ-}1}MhF{BaRXymJ0zdg8%Jc$zvqs{th(bM!co`bWq|5m4ud_{cLF5A+F${S*6WRI0-dSLJu_e9GCbon+qnqy8=O79PAP7eFK12V^pr`=bep&E^>=x{DIk1U09&?x{jf0YpB<&SS^A5^Tj>Y!IS?e2mOR*kO<aRyu^gQj4=UMBG2jfFA8JW5Xqpm6j9&;LfovKe&YRuuL*6rHTR>O|+3ULzWlM}1=sMX@-s~}lRvj2d6HJ$_?GPwEsEs#~x3GOXN+5Pv{HO@w1nTu41byeb?VlZZ#of9_6AH8!Bk3V4*qHh(o{!Te7SeU6=VG)dnF2!nAcm><34DBjj=^1iQxqZSqEI50{8guMBnre6bOOKgX}`OUTV?_VD8h%<TEYDk4<lqW;ifl(**z;%Jfu_u54yWG+)B3<37uxRSg_qo75ges%e}saA+3gQT&6;xNO$0}46g1#_foeUJ_N>pd5cYGBh$@ALM6;cL3_7M(*q)Pj#1}&2YR%U_R>`$?;SW_OO^#0-v6t2K#$eHzC}@Zrgz{#na5kJ?|@2r9tlZGY4e*t2mgK6$7uS@(9rmDB~72Me(<u=^j$);Qp`+Fs)bDFb)-H@DFB3>2k~d4vS-JH#vo@e7K41(Xg<_6n$_MiogE9KULYXu53n~%LW-alD7)@<&q$Ez<TJ`b4I^k+N0yJC037zOQJC_!13LB42#4pBlVq8j>}w=zX#0!WxX;BHJQ9_%X_v<a6$fUSo-}tr;*Z#-z$z#2u?4MQy;q8la&RaJh1FvdB)CX<|GOCf2Rwx|2(o@XKY{UQNNN#*wGgQhRU-z4u&k4sJ3NReHJA~bylJ`PzYh5B3SxUDPVbvv+(RP74v^i}w%+3J!q=GC4re~^Bo;q;BmYFgtuu&G6MpT&HWl=0U5J<gG%ZL~x{|lBtChN{!PQtt8isb3yqu#fX^bWfK|hX}F^D9D>>+3h;>tW8M(rl%WYc<@DoX<+Qs~eC8*qar6gz4>oCX)jdA=43sQ=zNd0hC4>@FH4_@I`AOrE)0-+QP;SxNrXGILw6XRDk$c*+XiY(?ouR-lhFdX5XdrKNJvI1no13{03<ch<zsJ?WIUIYsibCG&7DFqt$CLFw|hj7X7_VIvJRNyd$nZzBZ)H6(!>H7ajRK#ARa0psh*MOcV*&*QiZ285wwF$?YL-!h3Uo9yBU5}a;2K;-x(Q*A!1W2!1X#}D6kL#=`FJa1_ilQI;nb=k5OBre$d*@6GVxPZ<=|1gU0!28%_F&pIKUe<}E2WuVDR#GmAd@U0?7%@^^%+`P_aN^d0uJub|n4w%#Hgi;@0TSpxjfnph3m!?ad^N3zZ{1+#50#C}j>i+%KN&B-h65seEacUJeRlhs1#$nwDbnfC@hOr*@tITx-g@-H0IZ)_7%|yhp@6E%b6tAQVS5ZQCZ;pqC;VFWB&ia_#_Ux=6asj|rK<vtl{|=qY0g&zLG5;FM+w+OX2yRWt~(dLS3(t*e5ecbo19mlsM0Iv+V#{<85;5j8EkdkU|x|_%!^1N9m>S|owuTnm}m!vOfklK^p6>EYAVKHE8GQwlHP6x<RH4J_2bE?ZXRqI1Em?IA`!NO2kts=q2~==b66GtT>0mtjqdr}0fd?fME~yyaH?*@<K!99kqky(1bo=!^~4lKbNQZA{HBbc8~1d7ziO?VnC^GZFp5sY{#;l0J^&0KE8w6wU7Nz4OUh563UhItOrnW?Jz}-|!`02;g~nP_=m<{EN@<OmjC5P&64Vkl^0oPEN)jRrS1zbLhUV$p23(K=pWTNT7WWmQ?@4J95OmOpqYFiV72)Xy5Rexud4+@9fIzBAY84K__Yd$Azk-O%A@N=6r$dEHQ6(t^1n3c%vvgZ7qySOL3xAoQKYlyT=`*F5oP^I7D3rY-fNiQjbb=Zpk}24%P%C5n;wfp5MRs8bN1~*5U@=*#02jO&YbmX^&P^V^>C<??owlP9OKY{fezT$zrMc@?WZZIH+~ks59=HoA_C3}u0<>(Dt2>(yGXr3_3=5NUnvuvyDuAG5bIhqh70pLweb1tZn+0xH5ODdRA{n@Ck{<IPhs!<;jV{P<{xhJ%LMbjW$p-O0FL8&aw!Kq}kVPupSOJ-Am~V~6m2?d3d9T>}y`qpKxlAvPLhGZVN=CZlfrEwX^q9oPo-+}=eIsOTJGd>3!Z8AsHO3sW76w4u5gvp)9!FmlV-IGtbQue$P_E>C;GSvzWwbFfj`5$EYw}@kP`ZGkTmKd1!v0Z0VGR&0#`y0nq`{@nW+7`G0rZqJqw;rR?%#Gvup*ql5>m#-d-ORr1y|!E!3A1#yfx0$b(ImQe?49I4{qQB7dTOIZu}g=P-W|%I^&oSzy&T0lTlk3QV#jvuJlENm3Ij+X?%UyU=Y6>`pa7)IQVDH&<7)6hvp|2lfWj)xPJ-`6l3w9%m_)>T6q#|2#pRPhym)?e*`NmqZHj*^k)i_dElq#JrAvPn;Lk}bcdK+9xNI@?d~O7oE0GeIedg-WQ2U!FNg}}a`LV~TZ5LTbwp|p`7`xHpG$0hvbR?$lv+od#F<C%%LH<M3|+KKNP=9ZB`qe1-4{rZ`)OHtekM7jOY&`o89gC5i>GZbu&gaNR7lreaGVqy`izM`DT(%j9zVvQstj*dzL~=~sv!I>PZ5$P=Q6uMkbdBUllm)+9Ye%jg6~|76{(C{q__S1*?72ePREu`e>{_$s1M4E*qwyy;#~3`R*9bwmEs@pz5IUC%z8j8&Q9mUiy17_hnGcE-eBE9pRWkEW+cRC2@mP>g$F+`1L%mU;u+V2ru-!-?0#gp(Wv=`dt$^KC9~NYVtpavs$Mrij0ib53x9lgW;)n|m*7Sb04G#<yNL%Ql>aXG+8RH|Z+Jy|v0P{l%4z91;oc|xr~l9PhfBaieKYCu7aVX%$z84s#7mGYi3IMT1mYn+2XGxmfCAfFi+@GD03TA_c}_@_!+@aMJbt1{N}nt62rhR&$f>Q)j)5b;Rh`X-AeTt+smjjB5i*1jqk`<aB4Jk;wu!w_e=$PXN0Ro!x9iB|!4v2=ymXT|ejO45v(WJe{#}!FRA@V_6hXzZ+XuNKT!>C*S>#AN8A!rA+tV3sX|yE4eU@L(psxj$0<;Y*q9fQNM|_1krrwDgvh!}BtZBpt=h{C7nl=JfEEQRx1N5t<<-rx;9{`)Coj1A*Ol2nm^so`Q<LBgIS-}T3zOKh$jr#L{@T=B)b<bJT`$}{6^J8dW>7FE>1^`tF=xudybqM%KmPv6Stj{@&4<v@F0(sLXJ4HU5&XSqshA=vr4?3qFB_aR-q%m#I7#b}J0rRY&im|hKQ_~05*Mz~4Nrlt4-a~0z30SYjv1PsQFVA{YXc~%ae3y4_F`mKwGryJyi%x{{1Qd0Sy-NEKS?ZS7bPp4paNRQTpQg$)w2UqyuRU;gk5%QOTpV1PXtv)RSSZmDITE+gBakLjTqlmC?2%K;!kN{XV&{XIu&Z@dKyevd_5-1`1H1Jr=P-Nk_{UtaUr)+;Q;Cyy+)hNcbIa|5YH^0%m*?ALV&*e~4P!JJ2*z7btg|%Lty{d}yu?TGdnU(-9}3Li*=(udcKo)q-_Ga2)U(Qvw>R^lu=q4j6?8rDsvjQ8f^m!?R?8~LXb_z7K2^NHzb#+oKCsSfj1NGtj@LL@y9cyZeUGa>mL2&cCU9m834P~x>+A+8l3%<c`uP<jTu{MTW=g2!yiaPtOQ4z&bCa&6^bbeCd?x>x4mfQvb<4X_Chlz1?3vxiJ(BO`quoNAlpPIh-7wc7r%1sb&^QG<YY$-NI=KjpBqfZS2X6g`7yqn!nvr-1a~ZB}2Gfyp^ca95STjwdT~og4ZAF>9Zg&asPH7V^e<K9L3)0RB2ba<vSb4C?*q$cdof7-h6#d$ZKNvpmH*$%I8-3Ur0I0qoT0{T1vql5zl-4reu%%VHK!fM?ko)l6b~j!#mP`^F4XP(p6YynHd39S=HZ^7w<z#*xPOOQd-H1h_?(xzs5E_oSmD7@SQpXc8Mku&}SdRVOQGf18GwuEs<(Yvb0&P)R{LkX~YM=qKVUQ#FkB!F1VXM68^S$a}R~jzlhhu0wSiy9e<B1!2v0>ZV;s??y6Bj{PxrDZny(mllx=1<}8?j?k7!Q#D^pyfIUVWeOgF+M8wlG%rod!+ifnYOHv?CcV#S#iHKO5HQpTyPF!{<HVm+kivpR5D*RgB#d(oREg_I&kZ&zScJfv<$%P<pXSmq&Xny_b6cpA^_Ts&#w%II>mhg(_INWLemwl+MFznH#A6qq%pKaxVrNn6`~t(Sf=c`5tz{OvlI;^Wz@jrkf*mr^qjW2VCJ{l7(7){q7-!tVGn4lVtv83G7D|vT+(K$x^fxR!lpfbD)ZTNnG}|jFJ2<R%jQJxA<fJ;!?$a_B5VruYdd~5gGGJQSEH+7g*iK=)(XnxS^{UIaJ1$w+MgFeaMpg*$rHtY2bT*WOgR9j6hXNfrWHxv$hRvUoa6+Yk*#^#XW1<5z9j%r?aic)ff#A^KOylgRZ||+(;}=FZ1-m#gQRQ2WK)u@&E(kpp7{=0kgJV<gUVz1bIZCmmo2!EVOAw>cb!m1M=k{?XX_Nki_oETtG9RopwE6z;6^tq^jzfCCqIA#P_)*0JwjXHvWIbk+#<+h~$7d7=bl6Ad;tm@3U=864K5_3Wr$)QO~v~;qPEptX*22WMfC7>1`)h5Y-K$6y1f~p!~Oio+G}TlS1((_#Y{!f!?z`$-*Q1nA<f4hcms6WR@h00Q^pSpz<mNhkR0`<yga%Eo@p*Hu=R|I}On)REkz}<(6kE%lC$9r<&?O&lC8baXiXrb(D?(h$DdwD2TU>s56J=Ii3aYUOwutP6ju{tG5#1PO<;zP<m!l3?7NIO|PK|)(aOQ)M4NqG7s-{Qw}D`6R>U{5Puad@tf3ZrNK$;cCjb(3kEVALLY9iKNxE2@lvl;?h|+T{`7+QmR>cTUMp@fpI#tFwEw?X@}6O*0p#J@eM=GZhXmUjhkI9DUTXC=b|{LXOKmTKVT9NkyTDEI%6J(fSC_zqEOD$hp)c}L{3wgsSxOz3;K$?GnC};B-mRv#7GxA=Nob|L{5k;TxzL~p_E0&+H1{rN47cb3i9ltM0Ns%^2=RoZfvzYPscK;wq+fT%ZY2MxN{o(*rCkz*+oavWc7>Jk2P;&sH-E|eN<N(xi}uYpJ6x<ZO_Z8nm4^JRU!d4Y?aze_vlr-Q#}h4do^lE0#Eh8J9@D7+dqH=g{U)U`i@X=eH8-W&>>X+6`lpVnyK>McmQU}>qQAg?6HIaE#B`(oIe-v<0&r5F11D$^^R%>=fGLIlvX_j4yYi%-RXyV$>Lr#b%HF)^+IvMkjfINIS?1)aV`0xAiKHn~0vUl|k<Rk3#lBhctEjB#n{qI)z;@P);eop=ya~lDl-EVScT;0}+YeqEyp0xjlBcq%iN`CitRx!YbDDV6z~%PRwSUAG&owU8A!`+J6vc9@rvKwtc|M_92+ZZId<CnZ1_gHO9l+C`3-LJ*+d`BX>Z<vzcOw09v~g6&;>reMc&uM<;=YuwzB`}a7C<w~um0-iT1L1k?v$#BS<d)TnViO%$DKsMk6U9}9RoGJPi4HDYM`7}^<7rgr$w6$(+>Np$!%yQd0k2$Pxbd6xx=KAO)if0rnQ!5_8<8tyIc#=a$SRe17QHbV^5NgrTcPE3Oh@8m2<*$%y_30B~J2ExIUT&j=y6m@ez~{4Pk8pisj?)PWhWnrDu1y)T|HhA0Rm-%tL{>3_-mp;efMp4Fezh1~aH52ZkaoC8ICOPES0VqlU<ia`diJdWtp~s^q-H@p(D8Uc%Z2?r5+Cg7!E?KlF-D<EzeuO^Gmyc=Q2kX@iCwl^+wRTtD@(%Iwel{xb=u<&UCB9p$J+EmDU5lfW<dR&%Qag8F=4`JZHL<&%7N2o($xmQlW=^ZX#E6U`YGXnGDDVa^3nRZ?Js&@ue!kOJ^|HXIo1w|w&g$-ZZ1C%0DM-8Tq3RD>VXLtnGUG;DDiIZ!&6g8#rSBfm6x3&>{iF+Q59>+X}u03lC{-(8lnxNvc;)A+mEYWHPd=_>XJj)2QP!*P8dN~sZYT@n;vx+mxRL@y>KIOKroqm7FuGKOT1IhUnADE@8f5B*Tq;_CPF<w_5xc1Il2s0ko49BlwOD~$<g0^UT}2m`ptN!H9|-c&^um8}tKCtbj~rtAP1Mp0C>(Q}mnQbpmA+m#K*E0~NVgX%}P<c9r$l44T;5W>)G=Z}bmpJn&yB^I}Yeg7#7%)I-;5L*^E#Qtx4$)t8F?+HFnZ>3#tSr`8eeOkJpHi8N5x>P+J&JWxRkBMY>X)uI#!F{joTL{|33pGWHrd$39<fS@O1~<XUKjPFOG9Wb1DKQLF$e1ON&5Sw1L=JERwa~e;&?p$8DNJvWGt^k(;Iab~Lkzddc5?B4^!NrbIg(9ovoKrtS4Bri$BzHJ)AXRL*)$llM@Sgowzxo2#>Vt3R8Zc-+gOEYM{sOjCk~Oj|4dj%X=YcVl|Mv$NtMN!h2zWId=&HCNwn_K9rP0<xUvBKJFe4nGl`4)m=Co>DlZ--0e=<P4?`g0zf+33MuH$M%ApCc!!>fAajPwaNNr+l3`5X}V&C@P<2x<8Tp071&hs<698P)E;nunR!_<7~NF`R1cxPR1$JGHgkMbO-Ad)l=jyRZw=7>n-5f(l2>iPuQ=laB{3x2e)RyLhmWlaHKSdpH;%jN2_GtLvO`Qdv#5yBX(MO&H*S>z*zIE#VbNTh)1Wdbb@-d#N>i`bf<cv{<=cvGb}SxYz<2lqh-4(phe&G#EhKlBY_S4B*Wv2hS325wGKA!+Y9{_inCm)QjqgHZzlJ4Tt|5Qry`1~Y?nmcN@_0aF*AR&+@ga7nih1BrJTTFx%8h_sg80*mGfpq6YaRKt+P2F!;wd&qa<NaVNz=5yUlD9A<+p%HO{!RG)`FQ$rgrp)VB4L%A3Obh~z`Lom4neXL``k|r!*Eb~kE+Y($9l)@;e&|nqH!GI!kbm#JI>NQ?1<qqubxoGCmcT?uRj4N|n_`u^Lqkv%e}qhS^gGfG;ZxmAe6s==rl>ca%9bB3DllR_%WChi^e#AyvNO+lmS^tN=oaWN9+7>mC>W`??{12pGh9gA-L^VsdfonFB+`kmLha_m#iBn#WK{cDh#53Apf8o>YuE(=qFsH%r5i|m%^T`Qqc3ZIqaepE)O>_HfHuy>fa6#0HxGi+pUa`9uR}}1lDyAP@{AdX3YrZEL-C<eqSGImq(>omu=L{}H41^+ELhBzM!*~M^FZr{x)m%*u!mDSc!wUbEc;Go!XmL8Dv-$&jY_FLie$4!LazEqw-ow<!Iqd&_LY1{1T-Me?l5^wvHwme{L<#gP1H$uD8dhTL+)htq|xD`BF{C!(MR-Nrtsjv&;b>5BI>EMC~{r6FEkm+P=RI6jad_wWYmcADGf=7QgDXDSgPeMDCjjCDoweqDXlUqK_rT%pnk|3xtFbkNanpnN{V_|j1lmfqE#EmDNyO-&UBdqAj@gqi&2c$FtuRtSIz8eg?9q1P&*WR??^~$6tHS1F(X?3T@t<cuGidqKx92cfPaK+0<BV0p+X27Ot8YOPzwrT=F?fh9A-9PTn{s!_rrJ4#!Ah({y1u!e;yPq->|ns`Fxkmz2+C57a`6RK3LAkdsdZ}p3E@?EG8)<;W1%JA=v$8h#ORCNOX!}i*vOFW!H^J5iAeN!!CiUL3$Y{F{eUJ%}IuWi_;tbcxa6YBKOq>B7)=?BFyl+H-$vJxeQN`$(vVZb)m3#(1*_UgCXMNPdMYQGUR%;lHHeI0IE1J<!-_H^?zYU+b7A6kQZ_$2RztbA-OWzMM7+<qG;RtLPIFA0H`X+mf-HbF%fYHB!c8DmO`l)3^1!B5m({Jl5!1Bp@WCCDr%JV2k0%R>y}L_WQ_Zot}771?bgU)2+%$EMFX&0lvTQ?HWQ?60x`$*D_ejZ7{ee@J#jv0p51<8s@J!-Mn>E+-9rPV>OHmq_?G>w{X3SCm1mN%;Y?$epmn-7CZchge4PztFgb6h=M<OU(JQ6OsmL&wwOSPf_4iL|%v;`t+?Mh1gk;8kl9JN2YMxQHh@@<}y<Zw%Hw67csIr%`7ZDu{fB;qX!?<?(8rR!hCWt<`RoVs{4*27eW2Y`bsJ(Sz2-OVEXPSV6Pi1STYbX|JG)C+_tKMQGWyXrHV_NE2?1z+$;wmIckyZWV+8}E!1OAnc%f_!mLT`NQ4n*48pJ^7G2RKkz)qB8=K#7Ws05eF=Qt@A<1U%QSiH;n_u^oNj(1Z3C^Gk>g@96$E7@=Wxlrjx(JmAw|y6M!OTSlxg=~?+$y0Z5OBf?@cH*9yt){_5pM#lv$pahCL@(#~39xFBhzs&y^+J>6MtpQ&^H3}XZJ&4HtULkpGjfQg6$&hj9Ye5ALKE$0!^%RxK;*yx~EuTx-N{?!li5U0)66_{~Bc5t~2(#4ekr`j_eN@x?Vsr*#s1E<Yi*ZgY!J}b7-h0K^781S`ErB(}wOEO=hzEp8ek9{jJi|Qyv=P1Ho=&wPWs*O?S=?>OW#(d?{p1PRPub03R~H)lj&hVraz@%hh?6bim9?4G(IP6z9)FjzE~4^+o|`q&tCaKU8$Dw4FPopI!cNb?4Kso93iysNheJLifL$YQfLp*-g{rTY^KA;geE-fKW<y9P#Z*DDa88HU+|aPOv2r`D#r_e1<w^b#8S298{s`c!KO&b`Z35QUsar}V_W{Z3aR^*$#K&ryW2LN0z(f4%5sm~7RA3W3@LUUJ8L<Nhc*5F7#m%Tb7K)1`OAs~ID!RQ%1|`1$3N99!{#%INE_opCOAMju6{k%K9-}Ip8g-s0zhE&nyQLlahbVasc8Pn4R74gufMcY_o_KTfQvXo3EF4jxg=42gv_gf%DX5<+0+MC1h!5q5q?tCv3BjNP_L-@g2}LD;-md>imrW57*eO!OQ(kSe5{<)#`r1tqRzAO8!JGP!=6<Ccv0?@cLcwA|@>E=5uVov)6am)aH;!^su&KKv?9Z+XS;NH{s$<^$*CrCDl25BF4neIiut|;v0oEPrg68ZRTd0{1yGg5laiC=b@<3KyiEigRGS`SAM-K_U>HPe_BXm>tvo@|yd%ja4QZAvQ>|v;nWiecG)tC=AqdoPFQc;U3fel07RnQjS5~oB|e@HEihvYRXZm>Cj07HTYfEO`uN7eLaAQfJ$iU*^;Wa^FHS14C1xO$S&r?o1&(Tcjr%}VkO-x*uE)xE8ATgjq5fB{rM?=mW!<qALBJqmN;;UFu`@C`<$*ueMB=`9?->qFHa3tisj4g?r@fpyy`lHTrsMYkMkWxW8CmNG&u`D5iWh`q;UOs3BDWa8n96#VvJS@%e&-i&Axn+T{AZ*BlJTe<0WNk2iYgtIuKh%%o;kLbb8bnMweufG!=QiXqggon^cp@Rl#)phQ*w>*sAM<v3)Wtn|4d<3j%jo$Ym9|fQPZ2j+JY0li*{&&M#WjH*WmcX4f2wI8&E~asE=vT=XU@cv^wCe2D7-_j%Gfp60T}^U>Os>{aB(LPE%5A*G?0nmjI97{QZtW9T?XxG)XxmF`e#RiCqugpPnB#r6N;Z`f;?NLd%DSR!x$h*CqVCdh$$l>$i7%#0tj}<|H0Zgi7wAr4Am=Iz2~xwR6}4e>dN>UM7DsEOvR7;{0=mAN5j;u(Rt#?|V|Mfg{OHa>`*Fno9%9AMndj4n@G%%QI9se={*`Pk-v>1|EvlRL-Jk&mhL9t%0_hsTFX|JzId}0ln>-@0@_z;zEZE9Q#?ezWGX(O&2UDckdHI_#q&fQ<rz`&An7}&O_{VJ;RXERRo$T4Jo~~ALE?$Bgs&WSiyV@=rh+#`JE4O-bY)A7nT9=-8A(%FCiv*X+OqZ#&YSC&r=ev0psGioo1Rj|EBN_?TG4Oi!TSpPHB>nPKN&xUkEIf9)|Fu_;5;B>12zga`QfWZ#3U#uxyaxptvgi8SX&<Jv4Zh+z_Ks+_V}>`8@*@pwMs$>yjM%^x5-jpH@_y~kP&j-DaAZ5dEB4wt)Wu7!EILfb&a@kN+L*)cQZK=1=G!w;N7WDn*6Xh_E$(gRlipyez9o`r&gd(nQ8@2}-OMMbs2Qg3jR`-NrL`ib!ih|FYEtwZgC-b)T-!^@%+-|Qik0I=pt@q^pe`U}rN&#98JV)(c?sSB3?4J<s(e4ykjRaJ7%TM1enWE><?NQ{Wv0cCi+CC0Q7vxd4}@Zgmwn9XHihvFl=}O7w#5Ph%$e3VETtKq`TKL4m?)hOxwIoy?IIbo9Dt!#^_(y_@yR)e(JD)g%ZvqI<EkX>VCyS13YkjgS#tj5YEdJi)~BAB)h4EdzBk1W4)32!m>%VIZ^=^=ZE)*$zk>V&RO{E2Od`;Y(k0f5;g>e^%*6!orAlt|G_&$)$ruj%sl<)PG%@uwQ_j*2zZ;+a_&4EEGq~bQZh}E<b!96Hu+Es!F#}!2hF_M(omqkAL*tdzL3VQSn<=ihgCgHNab=iX^NVEMWir`!oa>oyJrj4q^W)TSYTx-z!_4nEra5bS?Xh0<jLX}YJUiEymzJaIIHTjKs@*pWaZu?z5y7jIDU4)Q!=6+Q;ipazE0$B~2rgg`vuU_u7!E4`w6QgAv*+60W0jmAuK`MD<+P*{_qGq=qatl)NrH(dl%!ydoW3_bS;WNH-OUzpAuo!S8OYlD0?{4(*QMrz9n4o4B=()%Wo!VP9G(VRCbUWy`L{I?+MF%)>UcUQ;nJ1$ZLhvdD&nXwf;L9QYeg}r1`0)UKaS%e;%bK|%R1vVm54PS!l*xqUg1|+x{@AT`rSADhWZOg7{sTMtSY)5uim#BI#&@-4u%T;0sPx8;<(4g8+EgCfMwEer9&z}{V&&Sxf=ThasVJE8Z{4}e6i0G!$u>5=&=In4R+Sx%COIqb|}?uu%~RZL8!cZ2$BOb0(Td_s0_1s8c@c-H0C$8-l;bID_KPEikvUAth8n3g*f~&|B<5RivpU=T$Iu!7wwDQ4Qglh2mGeaxiGwsjr&Mye}iCN_T8(3W(kXdL6lHobfLsN)WXvtP;+C@+POp3Txdw!sYmO2;zjDNV6z|FCIz=Tt!}qGq8P@~T*hD!3C}fqW^LcT5La&VX7jLB8hJ&G=PkUYkK&BZqSzUszzDgEFJ$p7CehMW)dxw8{|E&-xz!yQ)*NM#j)=)vkqM-I;IeaT)QR+g1JlAhI6ZKaafHx%<w@@NObiuQq_dE4H;O~Jo9l@FGT}O;<)(2Y6#X3mB|~;3z9Mjj<8hh75w?T@-|28ay=?-k>(HE&Mk7!aXdpFA5M7Xe(dYmKUUN_Y)?h{x^kUA$H?!&1Moz`Z>Sko4fPuSK-g%?ciI&Kz?-5Ogm|9HwNjY#5ac@kZoBvJ!#P39(3DkM$L;wXt=2hgbr)$i~IvpF2YZuT{9LgV}FZ#Xzwe7j6%o!RRERbE6coWt5qz7_dWs}-7X?nwO)b!y)pDJ@xOa&cMbn=}Z$uAP4q5+_Ap;F@_%BCcLpl%#;s9bWL&~c9#z&BxTgO!zW0$8y0hCK9=TdedVZIY)H)fdh;toE!++!L*TrpJht7QnkxPejvK!b~U_h>f)kkTH>!;s2QVgt<a+1KK<pC+wevVEq*|pl=c+a#@3JV4o5BH3)f-<GeGirYmIMnSrUg65!7a@;rud5prr`bOdBs!@e@?`C>7w*jbHv9_iv1%zxTlQwWV|1Z{;letVMG!|-8!gRgQb#^VClpKplUey|121K&9Qf9F~A5rkPEi0;JKNw2;cetY%OkZ_HFF_s#~a-WdiP41klfvu+#8+4+o7Gw?h%Oi)T*!<FwB4`v0LFp6D-9a?$8~@_oxT;rCO>sOB-**NV9Flfg2}K5a<Qlw&%=5_QWb>#Q3NXI{5&&CvPy3T^wSjsOF#aqO*lIiaa%Yq&5pb*!9ehN>KG=wWS&h@<*aS>EijjNfbZA@ltxLovQ8So>dL~>`Zjs-i=fo=!bE_<Du4@e#sgp@AR?km3r2a7*e=2Yyc^eGhdc5r5$u>7S=#1H9?VIQza(TsYAO3x#w(`aME_5dw8|{%;R(d}wZNn>EY1J9D)1h?uOiWaC2Vlrf67ct&A*$E{H%zF<K8AeYcy&ap$nx>iMDAzN7jg!l8tM<Kq?A<sN_MrHt$sPzAh&Z`-==O?wnnbZ7o&06uVdOATyFp00q8AsaWe`;M%BjYi7F0g1r(MMNK)dUwO>te8`6J9ljeKEkNTzqtS4T)fH#B`WklCsAsr7zPs6J6UtZdbq;*||3sO<z0EhPTJ?k`skrg$7oV}wJk0j)gCV7rwJywPdYyhyL!Jfli0`&zD4F<-Cl*;QF-{b;ng7f?0mEeSWba)@n!0c$?KRSfn*h+NHTI)|RVv`(kX#LS>wa>l~hfl@dp~pv3pUs3*P!D~62nK4$h)NBbD{E>&h{;eKX`OJFs2m!~Bk{1lsdKpF8=~NLvH|f}N>0U_Yj<|~A^2<p4_Ll=)cibWUN<9^kq_fjNwxk`d6t3JM6d99VvA(3Ka{46cmRn61u#<4=9k3i=Of^L>xPKK05Ht@FzXe9HEpLvk$cMw^Feyy@~q;~weY!q6TeksP`TY}lb9a5onMbizO(HEmfiJIwvI*&au?lrjf(X4?Vgckbu|%_N27AVundJGGyy%jodjM>6WBaL24H_y{Y19^A7Zk9vTJ=I#QVXan-5QYbKS*sCyK*9ZK?4ZrG_4`tT=M2nCJ%DpJCDZ7KlTzh`f1&mU^`)q$jRD4%6GRF!So3ty?v-o-jVWpqLzO?D0H7z40Xw78wn+AQg{aAv{2(R<ut<d|H=;SQS<Z^k~o{GPkePvdEwp_8}AJfyq(Gv@Tfp-$l~VewBMCITyp$qp`Tb+M+@FC!r5yT@JwY0gz?+6|nw;4M5U=a#)oY8yAyWF#sWvJVP^E0{Pn1!^Y9=x;K$(lv+s&ebN;|(a$=V@gl=r+u=DP`%k(logY`P_UhrHGooQn4$F`i2;1cE6B5xeP1q4|c({ltU<|}nATT9eDV)v8G;*Z^d%~Fm111|AZNi3thxnA|_T)9l$sD$RrZO=3qUoVW{NR9&BOk^<b{nD9ERoG*6Uv=|6e&9cEOBZtnDc;AEq8jQApmctb46TmO{ge^1*ju*jkF2+F>6;iVenVhM^fpQcKator?it>m|{@Ez<k?a0UiuayI2}e=!*p3o*QWeDvR4A>^m{zG;NkwVp!EP{vWX?EZXCIURmp%&D$`djK7QI#k8E>8A+-fON)ed7@NALgUWYZzgHYXFTN49IvQalIa3_R4DTXMDQ!=f8nK8*H|6a7GS<HYQpeWCIeYfLqiOOzg9@wjo(`o8)Im+iQJbkA6XE&Lfmo|UO4Uaq<p2e`NNR&HYow!sTTpfuDlAk8@}R|ObWT5WQR%xkMEoxMI|{#T;FWU(!ty)9!wf8Vj)v!<c_asi>PK6z3fP0wZvvO78+2yM3lQMXMSVPBZD$w3jlRL4+tuv`bIOZL9o_nEk7Z&Q>i#zTPl%Z%R+V6)KC{vORMd4PhSXjO5U78|y9GYaau~z~(miu2^fH%iR##mqHj9YfiT}M^cwcUTM0?r*>k4k6cpQQfXC2y6i5?YHIcL=s_g3W%LlBkoamoe>yaNtnw+L?c-53Yn&p{BkCb%^l;VLzm655Nc-x8|~f;v~5C@+AuyZNg*07ZY`px_7E&_}01hx%s8AsG?6FifypJu>(Ukxg`~HH;hd^zP=2)N?7jLimd2_?crsfGI$p;z9|6kEx#Rta^%{efhuEQ`BDAY#^s$Z0{|@r#4wpTd8b!s1kQQ|0CDuRb6!&H42KkNp0g<(T6C+wygN>eUfX5$Z2=Qn&v3JJkp-D>pM?j>}i9G9M<aXQ&_vMPKFwA6q#;3okmO~^JAR_8fDMatdUcL8lqQq(r~^0sLOTWS#Wz_btyl_cvjE&mIjsG%;qyLAH80MK%CABBps_-KdV0y0bFj9+zvHS3gpVqv{|#JE3?%C_05^|k8$Zfk0$tu4c#qV!#x>Xm134*Eyc@|-YCN%&eG?Thbwr}5L(7#(T%N?njB+mxDSD4S_~cGwEm5cyKYptgG|r?$RmsF0n%r>$RI<8h9o-U8d3p|$5uWhW21{h=Q5&3L2izaawGkxH4Y$y*!UFxquA#M8$xu3fUTZPAazp8XQ*kusi5{PG(M!Wr#o0K5Jfev`@&g5uMgV7del2g){mrKBfr$A#j;|zd8cwV>vTUd9V*Z8O>p<)>F4p^(xjY`kEBxg+{T2Eeu8PHKzoz-C_~UJv!%O6EUVN4D33?=oK!fuog@T~V9O0++~==EnXEVOK}{>ia~lZgvVZJ4LsNyqv5;mN)pDQn_yf{0Y3_&MlGqUe88FW7#Q?Ucjokgvo+r|2Pk~yw09D^}4jbo?v<L`3{t^CXP3fYOMWK?<&>F29>43d0&8Y3!KnyzzkA%f3eDYv&;9=dGdASL0P?9UydA89G5E78Hr6GWoD8&JTwzr=Z+CaRP8+d&ACt1J<X{E}IH7Wb&sdNHJg_^Q0;gqu-y5=}-epYB51vAnN^bZ~@UsdTt&^b`0%<WFP+l5l+#&iH&IO&$O3@s(zgM?Ljr8i!FI1|e;aoPa;))fPd3{~JU5*{f|qRY0_m`F+ir2;XQdqnqr5I7ejER81a6|l%=N!SI$2nGdF0z#23MFuUx=2)0bu>34gPrjaouB9Sk=6zUiMDSD*n9}otcbl{IvC9cQ@LtEw?h}y@=MijMIi!W^Ex7;<NQX2ElH}l<?mZXx@VRfNG{f$XYmJYv0GWw*4u6q15%!e1yCsKE6$9cia4MIYN?giqbeIUAVKj<AQc0)6Apj#s4`a&mk;?r4$qzp6bed+4S&8AN%r@Jj-G9(l%vg-VOI6Dhj`$uQw(3IZDk61O_b=mDYUpk4X+N1d%DoU?dzCLrHwu$nQKf}R<Wc9!7!)clt6uLDi$4YH#(+&4Z_}`Dg`YxI%PHA3l39&U8dRKDAk{)5W{N9}w|tMQspc@peh%)S;0#F!lg@+Gr-dr-zB(*Xa24SaNaTqV;w|jtBosDh=1=b2+tvg?T^91Rh-;eV*Nq#Uom0EK@xlX-xtmfpd-HeR+8YC@2(vDAD>@(*O46(BW89MWJ_hKDd+HF#yQcYfS~pi-y_$e9L`(gR=?-mhoufj0$Kf4F?<vM{=Td?ru^dD1?ST9<dn|fg9(RJ1GMb>jq+=qzxS%d0U?%{iR9(*fEi+R6K9}C2ctD9W^IU(=4v=g?8c~KdHNQ;-6!x41>{in#rF`$}LPk&No~}CmeLB_xUG6t)+?h()AB&y0Q?m$)-3tO>e}0{}zy(kiSl)%up8-e##|C?wDjG51-J9Yw9H{;>a%Odm&nx!Z10t)PO<eHLn5^OT&sIEcevM|Jo6E}fSG-PkU0`D24!{l=iQ=%?Fk6!FdU)*$mC_HHr=H3GEe`5iu=mJA%He@PQnOLM-hrZpCy6t^>ml)d60ieMiwAZ?IxA5-K#-}=*NH~d2w7e{39G*99Lk_#(mS?<`+skCn^i88y$$G7sS?0kiy(?2mlle1Tl=LX?Y|*f6+E&Abs&~C=C;*LcS5~wEXA{Ux9j?~jw)*ZM6(AOQ!}pe6kG_6qAV#W2<`w1GX08N16vb)<D=8Gl8R63VP_)$0_fA#m>~Z+rS9Oagvf{FVbNTL^qscUttF%1^0+Zl$~nr>m$RF??tH+Vk*UvAPz3JkD^k8ULhZc9ETpZx@F&N`Eh~I(cn^y!gkPq701)Ds*W@r;+^0%GP8F>luN?@j%*#2W&HqjB^t%r=Gcg>h*U7LjC3_i=muoR!R0<qY<AfwFms(s>u6K;6+Bdq^u;-&KDaG7jrFK&F4~hMF;1NOa6OYP2u4-hNQKsLBUcj<2VJ7sgoF*3Mr{Cv+n21Z{n~&J;tn@_<`X9lkn{hSmqYQh^+D0l&mC&aZ$i!2?z|$j#5XZjBs1FQ5H5tZBmKo5YJ@B#Rc-c52M?BJ``$W)y2=$|;*5LiR+m-Ss)~4l%4(%;)S9oGwU)1`1$|HEO9l_-Cz~ZDDJ2f-dI$p!iX&c*LVfqV`j0pN_IM-B^>$Q2<6&m?BiK@r0%Os%|F`rzdBs}3KYIi&4kBnl{2VC1LiS<Iv+70cs9&-^GSeeIC$<ri;E*@dU<CvyTIs$CMH9pHe;aVU;Vf+Y4*<*iKrmppoCXGBozU=#Q5J~)Zao%#GM)20C=xe*klHR@T%!qhiEOwD*eDvRR;*eF2k4ql_6UUMXkdF(1$VW&05t@HyYLt9jKQ#Gh;JFp{P>}|;hW6#I{7ql3)Lj+Jk#sk$=e{CB$@poDZ633#-)}(=%g%UI(vw%<^N^PnM7@5oo{=gB_kG{@jPgOtE++2#9KF@gOe(_fyULXmRS!)B+Bt8gTq=riSyaHFg<}m)9Yw+KQA%oEKf@u9z&FX6)O{^88lG)b;7(b_W85s$>pCSVGe&b8Z`s=wmj^N~6oiNZ>_tWt?jCZ`qa>boq1($06ww6nS;bk1!g{7pM_u@&k6A^yQH$3|!Kxxfh`~0TLym_CUxktcO*({{d!(61DV1w{Y35+kx|3iLGV@-k8i2v-iJuAMhT!tG`{-E57&wK`U2n)2ylS(Ut>ZD|pR9vso+0R?$+vkU-R`q@>dcYKu1(Lmm0Iz|RgY)$lvZHz0uVr%GcMAUnb#spfb$j-+#>SC{{^Ts=;<qLcvy0>55g*IgpXN69b#_0VT9Um>I$N_nba$Mk6a8IaN=(Q?fZ()3_Yv%#3O)-?x{Pbuu#}(_hvg?=T2T~DCq45e*8R7-UuZNr0x}1d#A(Ga>A?fE08;ovQi`R*Al{iLQVlg-puX#NnnFw&V~?QEbTa0n-->ZFarT1ohI8Bh|m(8Qx$1f^%K~T5x!N<zGZc3xWQEcwURlMs}~`urSoC90#On^tzOP)cNAM<vA3CeW6;O`1WG`sj5pms)ftZol8-7S%9A}{-2|xHZ;~I{T+552dh-D`);@WvN>=58I32<;tG9K>Zd(rDtZ5>*>L5S!?iEeS!BLgY@0WwQdwK?4dzmEFkhJ^e0bLuW3!}dc|L+EA=i*^nlz2?{9>a*V>p~0x;7ml5!3u!w<`BfCRXGT~W3KPUfyL*yiVLX(J5qoE7$2OLXgnC`G1~%Xr(j2AX1WG|(xbe1LRy2Lp!btf>5pyw_6jsT6-LDQq8PGfu$G@uZ+e*#JKlp3oI==i(<1ioLAs%3e7MGm{f~aq;_NdT9Gpz+5OXau?wsTo)Hq;YbFZk_mI9;5>*W_hDW27Ms+PozTw=!LRe9$q3UeQqsciC8NttT%Hf1TrOG&XMh;3k89kyT3O(W?AV#*~uBX#g<?w&zF??rCL4<3w03C^+JQIy0-grB6>c`j}ItdhkO<!ul8l$3#jqW?!h@bEzP0=3WP$}vAtO_WbF%fp~9>F%Z$27Frd-*CK&**}pN3<F_j1q8P0W`QtDltO<Xcdp~#(i6RIp}R-ag2F>e4p|V;u$a;(TAsSDX>Q*@5B7AE9r!t<xCWZ<B#GP8)*Hy6DX9E9bos0UcMF$EP4k^~psj#M<-r;6#k$ZG;EuUfn8GzMQP!CPeGqkyJE8{2m1{31PA^L;13`;LG+L|j#wMbW$A<c0Y5wcGhjlPXR_d$s%PNQ_4u`+Nzwx74>%e~$mp34aKBbz&!5s!icFN!tSI{|ch=lZA>yl-s5*4VfT4hPeQD%CgW;~K<o*5m&$5hPST-+mJ)$;3bp`u0yX3+q=9%_2&#&1O|<!vCIF{56$4cJibN=Dw6=|j?Sryf+PDXAdeF_H;`9$PfB7c4?qxGCXEA;-(^n?2zL0q7p%Ypp05A^AejCjY+}peSh|aF6qY9Iqr84N?7w$Ot{sx?G47`JnwNpQ@mYD*gS15MCD%1<7lT-zOhzxrDw2w0w)18g@i{b3|L(Ot?!4|J%-;G5Vg7vj?OtBhsZ@W7X)a`ej1@?81fTAJ-3rM;d>JYfJWdJsPMkpUzYQceZuLBUz*UfN*F0LS{KI2Eu=$!~lm^kXm}!D_knAt{@=rjnjw@FwJwSK>i?3a+*KZzaW{RvjDS>jC7K%Ugk$OMzd+N>P^^~J!&oF`vvPJ!|vdqs4|a$k!8`2>*l1UD#SgY<nWHbkPlISX%*Lci^-6=*e7SA0u8mBJkpVM1o1H<WHeEA0^*ypLdLSIFT0E=x!%O`sF_|`lZ=yMd21XQvfrMbhWjgY4$Vq75K}Ru-RH`t_{I52f=B{bfDDU8?TjBJb-4?JnJ+m*&vs4}U7q_c)|WTLzqCy()&AFbKZK}-JVkY}A;E$S0gAyL<%j=prcj7PQ95iEfiqthC5%tprD_Q+hv!zm#j<16XdL-Ak=wz6ECas>`c7^a6V-V_>QakR%aDc8K=5kuzz$U^+JT81f-+e$-`2cz{#UE{MJ7*xP5LS%wZkR$Mo*tCLKUpc?Yq(ve?5s)>dkYTz28M_#w}QB4GpveK5R94=!HMlz+~$%r~JMs9N1P{yzl^3`fd?)Kp|q^B83w2-EPoObnG3hg3-zFTp?IJb&>~m$1Z5Eq)O;#&^!`uUPZS2*sn@t8a{axJ0_Jo3F`i3GcEYMG6^%qYE;85A*$v<6u@~<RE8Y2sB1VlzSWGt2H6VBFAl4bczw179ck7fSyT;9!1{-d@U);e@)-GyaM6Y`3R$z=0H}}ppl<^Hn*<6X>Dpx($}fmod;n6bLk_5(SBT{HEe~wImdIhI^!kT?3jgD1{&dvp=f_~0x(~whc(V(mDZcJivp8yeD>%kHuA!|mA0X7jXf`YO2E@JzPBcaX3KYF%VpSxlaB#E`*$^*tX4ySAmFL`Ij_`mwc%eyGHOgEG^(jHMkmT*e3O0yl0w2gu7g*BtM^N%h9sdBy85hjuYM>a@iqk|y^4G{&gaFW@UA;$xY}FEJSxQY1tyP}Ez%$Hf?*xrh`E#bxmHA@Lf6Hx`8hdllys&_E>)Y^E!nE%wWzx`oe5&eZw<NHs7m}bnWon#`kSwujeU1VMF&RxCv3r%(%%aJvP5<i}7K+v`e5U8*mzPmL1>nEvyfXeJ<CbNMNv)z6P9*?Fm3<}Jz}r{<E0OR45^Q?h0&@pkOy$*22l)cx-8Kik2s2G5#!m${O@Z))>D!D}FG0LV&CFSjHfMzIO=(!WPLC5>_@ly#CSbsvke@o5fCKh06B1ZTO&-D7aBagj((1{~)SO*~&vqd0uw|{td%MZrm`Z(*L-W0{NBmGs<^aUPyl!G_QR?R-X%QkI6G0GL^<NK!c-+U-02#seJ9nyXrzBo5O^?(y3n25|^_as(Kv%j$CwA9L__PDDQNo!3Kx4VxEYh-N8r=-QEx@co2b3>^5t*2IAtu=^XwETg<ho?U`_Mu~%=FKixNHdVlZm1ZP-y?aoDg_GbLzuF66wLZ98n=DG|b~J*zJKgSM>GeHr)aiDIanAR3JKQM%+`<T}ht>83t=!rCfInayTdZr&zGRY#H&OB$BvV@q#3IJ^-O~Kgw2*GH2sAw<=#`o?D)Le*aNGAm#}kzaJg@DWSIxx_EHeGE9po3pKOHrAu>)XcbH{_clqXr8;WNI*3(Fa5Yy!QzDIPnPCi6(F~FE5{NTN{EL`jUst?{Y;wayZwP(D+zi4LOd;x#b`eIEa>gE-Lr4fVw<rw{5+p#UW@<Ce&ybXkLHCr9E?~suM1U^fX$#JI{P(yFo>31G80D+GMw{TQNq{A;0s2Xr7JLEJMYxn%l^kg4Mbr{y=fN?YDlLq#H9_K3XFtXq03+=IL>0Fj%~!+}$J!>ZN1ss?s{pP-&HyorHL(VbHz`;<CTVKm@RS?YXieL*62ld+yz7nBVkybsZ9o1Jg<DAh2$PY`-1bRblnksk9#Z6v*vio;KA7zeP8Du%ko**q=*ck%_9NJ49JkLZkC5~wc8mPi>v<Kwo=W8LO#PwtpGi`k|0PPFo9O1aGfkqmBZ*i(#C{z?1|~(~f@<A73N5PH0T)GC^Jk71$!zV1kmIM~?^I6c)s$jsC3N*mE(@!{f&{E`#a5>TdGnHM1X)XwZmPzq#3Cwa$yD~~Y&u@+bNG!~uHh?WhSXvv@40Nv{)5`*)L5s%fZ1^?m8+;f-V+l4NeeUMuAc1_ogoKPT(Qdz(tyxzBXEQ7wke}F$x0IVl-Qc~S83E6fCI^|vpy^zFWscjop2l3fXzGske0hy#VxDD%3IDo<=0Nv)~@7~%(WI;-T(5s3Qft0tAULrKKV~A`;-!9D@UF4Ea`-74q3Ocnx2b<PcQ@)j`SqNy;hA0y6G%<lrgA2<1Y$N^=YQ))ZP-XsETciZ-=uAnR($<)82j-SMl^wU~Na|JdQD703qDwk<Mo@Cb|>9a+@Bk;#S_A2POQKV!aB-r~S+>p-{yCoE}W!TxDr9R&;bZ2xf>%Fr;2QpQ@@aDv8Bw^`d?WU@(hI88d_Fdqx442wNfW#kzt)K3JyytW1HFW+6TLPXllEP@8oYz!l*sI8Dr8+&DjmBAG|ThFvJ+%m^w6_drQhfeFRM9_sxu_{UBnWWV8yt1xiaN5C#pM^B*%f6PU8m9YnTP7*4W-zb{0y>3ybub+g*D=4Ed9>Kubhz_%K89$4!UyWUwAs?>kw!aKY`Q-;?#9|_$W8(j?CMMB>XU?43wZYe|#J(X;ZtsV3EHl&JO?;n(Y$!B-)b10;cm5Dhqrb{PmMJokyTAd5>Of#dg2&G8&p9?jDzpgY^5sWVL`RM6{<WfZ82_82lTG0k;*W9QRt`U_mCGn7uBQbpxt-vSNiS5Q-qqnJ7+3ZBf?3gf`lSVraf`;2BP86V4fq74M353L$NS>CG22m-X(Ml~VDUp%6`au72QO6tp1&1G3$3$u;GkD<*8Z~$Hpx~!t|&G1rc18p4;Do|kaNM+oa~Q0+jY<Z1Y@`x^>#o`M@S&kVY`(G(`}Fkjh(>#V#R|ALuPMn6O_JRh)RK@8=NZxvOB*3pa-7;_2XWA`fw=y@9~HdmT=HMNI-kZ_je+Y`86fISc-h~&&bhj$tZQ%LW2a3z}GcN>6v7kF8<IJn~-zcDivv)l>*IKA}GisVZ@wdF5)INOQ;n@<Gpk>5;%@#`kvA2o|2FNUPV5OV?pKvZ!0yH-fi{z<oq`=nD$CKH~!5n6W<e+`yNCTX}|?umN|2UA&axDvLOtd@IXT&+&1IsdeWgstdkPN5{~VN>mS3%g70K>9w<Emk4`U`<CAwtcRXPq?!Edk%+Sn>Q`la%LgWwn!L*RshpR8tVe(xMSF-(Zdw@~d-wmBbPmOj374kluJ_=j$pNtn!q-ksE5;pl<(_@GL^vm*luovp!HEmAbb(-G;o1hU=eoyW*o|0~0jNW2<?oVDn5q{RP`#VXg9)T$qUKwfq0CCWTQPVvrK&u`*<ENBH1ushX2vDMzzg5~x*~X5qFBogD;3Nj!ticpD%krN$!gj08v*kl%2=u**Q{JFGr=EpVu4jE*)WkPRR+Jx(7bkC&_L}t$#RGYpQ1l#Lg8x}chGF56yLN{@X5>#{g!pjoxwaE1>?GnKFvk9c1b%|^O%j&jO^yNC05RD4nT1j+TLIx~xO0#_4V09vaKLDdQ5giqzhA_>HD;j|E%uYa#E@(j=u#PY`eOq|pTKHQ$M%5t9ypbfOeWUtCM3W0r2aBN{=tP4ZdqUl7QfnUr@F5!Ofd6d^_3Uz#c;iSy!epMbNmDeN8RAy>&?Zr<3T!!e-FEO<;s9trOD8Yd|wH!V%g(LlB#NETl@wcwrS+@T1EWMY-;RcgQ&fVDsT52I*-KS$G1h~KU61Zzku|s#Vi`{!MsRITp6~eB`aNrq#R1J`+PIvXvpzCImBC2TI&VyXIFGGyyY}Y9*5G&^<4PvB=v<c+l0B9AXs+u4vHd}$VUD^AEXT!G1<8whioGytcNeqw4gRhf8SS72cJL`Hh|qz2?iXU0p?Lp-vcm;&<8D?xx-+--^By5AaBME->;75JO{oLA9rw+)6|SC4=<GN$Y&8vxH)1J_-w3sRXZ?BkwRzT)l>(CcBZ&g3`QXZwf+BAlNU|`3~~T&$p$xbAy8lwa03j@E5&b;kTf#f04j|TS&Gc=n=B{vi#E0Y&728s1;dDXJ--U~`RuxvnC-9|!QfT3uH5o|9hClZC}@^GkC07S>y0Jt`0JtB8Z|<7$psS#RUtFZ;rg#vBd<B5iox8va;#b6NsSPV02QKxihv?`4|Qte3v7^X%MC>9o%(MeY$V#3)@r*W|10a)6|A5kwoRDTL8fhsHV`A&|Cj8oE#VUJ%e9L<iK$=wSMFTt*L_b88o{Bf2QvlX5zI>g1}~K~K#z07=tF#oBcs^|Odo0ucLs*FkHj`=BEGr(wF3e_D-LZ@>qbJhXir+L7K)Od0fajfgaC#BhyeGZPMgr}T+T&EeDKWUI41j^kDlQlr4(m_PM`2#L8g<Or2Y>}ol!9omx}?xFZr+hBqfCyaurBx>F@6^y#N8?^Kn(a9E<9TnioIk|NFYG<}vqY?K@(y9jepnjQq65Ab5$o<jZDXM@4Y@`@6qNHmK`I>4OF(QXk0Hyt=6QhYObbf}bdTEMsh8nKi7<v>NJB7QfhU=`lu?CN+(EUFW6DuHBTq^0-b%+JNMHuV;6%zds*c^`n1Y${l<IJt#L%a@=MSF<AjIee&Pr1geOPlZP~~V52MA9%5PUXfmDWD2oTT_K;&=_;y-zB?$ySP*R$4S4SuG;Wd8?Ulk|JmkqyjVK}-=cT2GnJq!yjwqf*CP1V%2sZ^B;BJle<klRYFVWBWRG>9k5YCno{i>As)CaT+<cAF?4Ncj3cNi9l9%Fo`uvuT&h(cKr?X*Z=^ZT_wXnGBY%4ZfLDe@=s88Ov-oI8L;YwcMI#L+a5*!Z6RxH^VT-_cQ1J>cXW%UzxyqN`15fmy8MIOP1-5es$O|&Nv{$Tsq=kZ_h_!WOsh$*scC9*5NF)F2`VjE`81}KKa$kE?iw{BAofPby|2ByKuGHDB6pPg&Jog>zWviSY`oIsnLR(jtciI6tYk4$=QycL9HCIb!X*R8_#`BQI4{)hmyk?^Nc}Bx8^coJMwG9(OfOfDN7%Y=&W?x_6h)VFaR7hKpc+=<l%5Um_+%SecVZ42_!wqlv=CeR~Il4G$T$V<%)$+g>NlHz9K^Q2`85JApaP5*hD=4>&Dc$iJ!A<oJ^DpIdrwS84Ip3<gGA{Nmp*4yglxrdp-a$!xnqPRmSEV6nGNsBEc>=PO7HDXdKQpLw|S&4(jbI=K%1j6cl+xBWp<<2|)_Bn|i(iD~ly0GD}P9WzoMqM{A$zR_42Asw7yNAB?eavbL`UPBNK8ODjX@-FWWEhX&Uybv%PVqUX8aLom<G`ep@#%+}dEt2B%UN~qoB7>>8wi|gj@<)EA^Zw5X<9jn$Ut$25Q=N~HFS)jL2_@;BHUtT?ni9ZzT?_4+am8Q6i^T;Uk7#_re%VrNKZG<eRjO|>q^txTyH>HAnl^vjYUZ~^%;ey}K$L(t0?!AUgAsx&4!qlBFz>c<v8ZE0p)D9G_`?6sWFZN0!(6Y*A=tt*I5!cH4;v1^#-55yo63|{S1Co}u^0<o{(V^+gM5ae5-i?POIf(7otYyTHite8ZEi<~ctI3b~8R;rle~Q@t<p+HI2&PZPN+W9padA!3G>Jhe0krDZhJf@iw<2*hfRkkI^@YnV_4n_O9_Pxo3F0mJ*AlF`^vC6QJ6q-p94y<*=(z5D#x@~F5ejNdA-2_1@xKCpH1KzO7$$&zU0fJD{MQ)ocqmNDkK*vrju65r;4X=<3Z@askjzv^a-6SGP%b3MWVuVa5!-Ztb;oEDY=TNSn@_#q8~Vn}2p`aY@#H}tB?Z!kzlmqbWCd5egrbZ$(b8?IL+u-QsypUG&P2=MoIWIt`eZ(ps0a!kj}|7EV=zfosDW`XA%I2*oH<jQ=^I|o>*s%L;O9t%{vu=R>rY_hjCG(Dv)6RjGqNxyw-*stdg1X@rRNdG7}J}+ECa!F-a{Jf=@|2Gsx2FeT)+VUU}lmUV&#w95Rxs^-8p+9nOm_D13<@>wo{WY%r1=6)lt^)=tKskwi|>S1#-YAj^YpynB`uW9WXCkfUF0U`~c6$93i|4#EGR`1HVdVl<w7~ceh+@ubBRaEA5CCA}zMigfg~A<DM?dlpQfL<)!@fwheB7wXz3wDGAqI7n)#F{cn_CPsk-V5A{M#SuDoqWN{rW;e<rqIy@K<6xJv}x`p8t{c7B+(A&+cV8>t&1l~bDyqTQ_sRIB%5Le9H=Z$iX(wniLcyXjt+y{%4q8P&44lluh7V|-^X|3VXA^ILkg6G(8By+1MzhYH@dFnb3B$+Z{>3#fHRZ0(%`Bb&;%eIof8V~IwX&bp({dkA&7u2Yk0jjy(5q59mLm!%4mJimrbiIY4#$#BzBw+Cl5mq9O9eyrhiID(wRm$}s?PSc7lX~x-AhAroTq;8`xc3V{Q_^O+kv{w0gTW)q?``MrJeaMAh5i4!O&>Ceg15BgY!z`ESTTYER3Q1_2hNJOiCTDqm-W&xrAPjJW>gC_L=|Fqb3z>~=)+m<48-ehN5F9$x_d#ZJw14y$JaQ>!anE(O;h2GW(Sc4oZD2To7a;Xq}oeR5UQ@~0uavzig$yJcErD`DMM?V6Pxq>SF8#RJWWEI7}P;UGfT57#L8(6sEV@!mi_rS%&qkFpR|@ZH>a$+Y7ny-MnT`9pNMLse%GzJ*$w9A3~&43{<W7&eBO4zI0;6=PCMR4R>)ez0mWC6%+N*`@k+uTDCCo##98wHS6sxz5t45Q=xQvoF$W?GW(xqj*N<%RucBW$10L+*_=!mkPWylh$v$;w(+B~tRs#0UxJI|q|J`ip&AgV5tWqkbLRp28Y2}7wa#;kEs43i?<g9{s>;p9BJ_{lPG=QS}`oo}c8{wkDspQQ4i60{mBANA;)WS6rb;b~9rzw}MH$6@?@{=04is${douiaVz@6aR(A3(Kv=ot|c9Yx#NcEEwdTuvH{y;pPvg!=F_vTgNq?T=fd}`Mq8Hjb|Ga3lb#dBca(fPCagzV=~WYLRdP{iNkf8QfH{Tg<WfcHdjLb>LREBR*`hv<t11X?9zm{1`>A3nT<_=zELt2-}PtqM}=U+(qj3v|)eMYK`DNKp!_>zI&kWRy1bVM?<NwY7*OlmI4(3pOs)6|H5q_Q(RL+T`ap0(h<VD$76tc}YJV^taX`u#MEBek3$r1d_b3jzRYy(B2<k)*r4qEyGP!PP~<KD3?(X8rX*r%oX^48~z}yZ?%lIbYJmWTZ;26HODFuwcfx?8!v+z=u=zq?O^7a*)mU_l|xfkxVvV3C$FXX8f>4Sg%qFzLc$k+UrdVEofaO-Y)QFB6}QeZgjP-lYEO4O?d_Vc;xs>LM1H-Ipb)0CYlg?|;w>ehj_8FfY`FZ@OHp&$amq6ra6b#2fW4pty+*m~8Kwvb)$3qiycC=;X47-|)-8w4`!<5W9~k=XSoXAQB9)8m1|gzvu<qspk$w9w?*-htV&(OsRvaTLs*QN0fH>JAyUOv~2U>^r58WZ|JfUai4P&}mH2l?vx}^t_{P*w89IWT<!~h8NG%YG&kdv=s9vA%(f=gkX$1?9+c|$GEUT#$w>o6uJG;Nz{YZ0hL3h6=0-|+S=UQ)~{EmH7fbWyB&K}~cPwaA)waeoEpcV9(J#0wHGqJh~mq6h3s{MJ*%gGPD~hPX{`-P0k-`1vUv*3NXl1(T7M#Ew1tP1KT8X73GRuvSK=I}x%irVxVmImdSR#xz_s&daAkTlTuB7BlcqrUqG>6-{H!_t@t{v4L~I?JZOaZMDSapBEAbsmKOx-&r@=<A#u|r6C|9E$KA>C?ZF+a|81#$Q33}o){+!YE*;chet<j+H42X?OPb<b&LzYhuTIgpV|M@VVo3fT|Jl}Rr^*sh%mt8Ut0jk4GFAiputZ#16^oUuMX;CL*79&J|xezxhPVc_}4b!CUz_mS#0m{W6plxtO(Aw13MtPgLcEH7cA@J3uB3hz<+YlK}`c=+h$<4jeL#KbFa~%*xdFw=VX0!^vsPnAIub%D_QcAo;+?sm8UcxZ*j(13X432y8+<F!7Ng|lF6BApr_fH2XkwdK36~GRb_ZTg`2i4`o+&t0XZ}Sj!gdKI}sMHI4A#&1uY4K_;so?rm>uondBSfmj>(45TI0$wVhp`$p0UnM2BSO!a#=}Z4Ew|P2r$d`#^>F>0bnZ;Xfg5TI8;ShVWjOhWDq9ULf(VnK|*^JJI2}kXEzuoJj+moC$sOreQmWf1ZPDg)e`0V;X&8n16EO6GyZtj-ZHQC&kOBBtA_W&}5UIlx~@WbD|BBNd!cR20xu`6^k4ceNS+42BGp!$!MX7v{gV4tkp+PgKFn6v=H~1Tp0w<6I{xf`AYDgbk>I;gjiUJ_)v^!h@c}05#wrogowI+mSjSO`>3v;l()>#ycRVG6*8?F-r36Pj72KnW(AAr&o2?4%1->d1n}~EqB!TXfhMBieZ63ndZ=j5MyvQAPAt?9hs~0#ST(&|0mPNw!-(N5+*P=>Q1CBe0nM*0(*<D!Uua4uCEXUzyS-1R9F7n)a$o3>>N$>f!ZtTIX5=vW^O4)!>w=gW<7CntPGCM#wsV!rT1N`HTqL#R@+;|^I6ySmJ(^O<6^)4j4%HrQm#BworQD--2QbzITTUUJT}<2rch`fx06f&S51cFcq@S)*oi(6mQ5VD)buMon=aDXc7-ZSH?(+-kZIPU;)6VFAPCj&B<ohAG%ro;yVu5_fL+(bW9Ew1W*`!bi{u9XGJSDJ#1!gO&RcV*XsD~sdamH<ijGH<8KQ%m%t!EhQkq@2X^ejxCiTpI8z+$J=d6GsKpSnt5evj_AVi-^ta%SAhE%A4#W@sJ{(jOILDRNn5UhHKAhu=1Kv_e!&BY5$wK~5MeaGBA;*@zyihH$a{X?L+OIt#wAT6WgmW0#Ki?SUt>1V#MI7@IQ{92d<P#+@Y}YsaZ|q9(HKRuit15v+3nT~UH$D}ix-XM9wR%uniGfRJAo+%V~Ho?aM{&+bIOy141?$3X@{3gp0UCxClCG?0bLn|>n8k#rDY#t`U+fV5}iiikURJ8gv_W7~m@0j0!9atX6VuZiqH%(u94K`~^m$fyY>19?84)|fcT2hXebj$w3#)I-<cX=UsN&&j6j4fg{(_5s~&A~sDVghD`_l}ZIlB@)bV9lspTECGF_lvw3}JDQXDOD5Oi*z>Z^L;cb1w->~O_ViDp@-;;16tIv*_SqQfPt7J&$X<fUyJn4})*kOUx{ys*z3`5wQmRCTJ5$roHqMjraKFV+=wb<EL>hP+!TyqMwteY@J$6}G(?inEm)qGu=#Ohr%NPa##7TyU%6~zCawt73Uo|q&rf#@To<z2c@((BQPY_y}_+1s8k0mMgI3I4yRlpHoTWh%R2GIr&+}#NwlNFvYAUsIdQTmCOdo+cyg8jjxD=^^?gG5A#?Rlh5&(bgD2<9cG+<GwFzfDp(i^}o@NN1R?L${v)4EmxPLd~B=44ZPw5y&Gkc9dLuUTyy%WJ)YmCtE`&iA<CaAY)#ds)i}3jnVlzn*v?;MAjP!QBUFhfg|{nJJ72Nq;=s#SDg#S-ih>Y6;i5-w;vjrW4a6u!gNKTO;;TFO@fJG7t3TL^UTqm9fl4n>f7=lRiJ`F^|KHi&6K$jabk8oA=N2FRq2)%IyfTa&P#lhdG<0sS}^5O0LY<4AD;9loWN~9Y}60p8?-Nnu8>qAXyI4|PSCRo2A|o4pQ;fTSlEx3Boden5pn2kZ|JR0b3@Win-?!~6LLy>TN>^GBMb+Er$Ny#rlCmy1lJBZ2??ksH!r33v`zvEJs1h~!p7#LfK{)Y4JMTt`O05fq`FL@C=V&=#U{2~_%tpvZbPW9Yf<<-mNAOFL`PU-_0?l?FmyFON=%m5A0V9+6LcFK(M~L#g7pk+caH$|ae5z}E3ben?DH?e>nr#p|5tJ3b6fO@*|3^;dF^)VlOY0uS!j?V)H#%!aj*Zi>hapaiaWjWH|ziNe+u>|!Y0n&Ol1*6fVgw2qvs%SMZbjg4tH$uap57zXF0}h&E*YaNkKhclcS0s?~$^;jn#y^mXYt&tc%ik5Sg&x&{4qsK0>~gp4~H2DLMfeKRY3F>X$DQGr}Egdh0!-Z+(lv%g(1=5Mgtn?TDL*?cDV26$3Gvr3bhe#Yc)_$=#Q%K+Hh;I^>^!oXSjk_qgiVaC9!ieijeRrWTPKG!p+5mhv8B*OLB<q%P4%*N5OcS7;I^JvA)t=$)vel>{JqBr^o*3zdbv!FEZ}$Fbmbjq-Bt??We^b(~&2HjZC5D7ivSQLYVaYd+BtMRuslU9s<f=dW;ck^pN#96bTDLg;)3ds9}gP`$5p;;GR?gNTg{5=lfP_guB3FkW3%N;l7GN9l#pB2b7}IOC*AJNhm}P%CLQh03Qz&B0Ou$<(vuWOee*VLo`p?Kgh_%nL#e9U`B>$x{U&q*1U>!?bhuh8!KhZj(ek=Ml6+WisL-6l))K*<ppWFLIl)LRQH6RnhNZ<Z}GuozZPiEb+iOD+JbmCRXbgq3nJ!?s7o78&O~Q{zZkr{C*+X2JaaJ!3L{`X6Y)QJpIp{yYcuyInP76+CcP%&IrzF(Q@7n9l!5IT`o*}L7O;EH!5VG*=&-3S~YZJ2j<W^xjD5|A4C81TAZhM90?rFqPbzRS#`zbLbaBSpGhfUjeLBV=W3Wxg|IB{Kz%#mgCsQRa`T~2C=uL842b_MYg6-tV-%vPd1%$vi-lv0kxl*Ci)EO}U5{mq!J*8!nlrL<NC-7Jicut>{WCDI0kp@?mp(C;H4n81!bvQ?y<vq`d?S&NCT0H*?WNWATrR=IGKnr1-DZ2408fQy<F|GLK~a`TelxOix=8mk%^j>qiR_!iJ2^G<HcR5ZDpKlMN`VW{$vdl10=4IM#@yesCu^zPe3c=|Xhd=XMxe>opB@lbNd=9YJOWt<sfd6O{g1RyX^(u|y#uKtk_Yh-<|m4=bCCN;$zKr^8s|QPi`~r~#<L}xww#MNcMCvkQuL#npL^8yCgM1KC79n~3D-Ed2@LYN816#7iUyqkCP(Rx@W_MFfavpDW#Nde<HdPOSNG4I!JVAGY1xO;UK4OK*dV@O3Z^$j>tZ(!`hw^Cw*rFi#mSr3(V%H!M`a;{du(&_TBd|(35^c=*EeJ}w*B*<$;Hepg~)aw10?nZgZ;ZTOE>wELYH>Yu?67;$ewZ22C@T8ycb0TV-fg56zAF4?B-E9qrM8P`G)dfb2zuNRib+-0`QDTDzhzLRWr2S%7~5%1DQ#1s&pKn4c)9%i9s}oN$ju(R6*HsTlDrw{X|v{43i4(t|fO4Mrn<{%yB+1O@3IM-j6*-*~BG6Nti{$)5B&#j{E;Lg7WKdE~a;6Qry6H3>|H+0L~lSJ8?Rh>XeC0IaSVN!+1<a6(SR(H|CLiK7IniA=d{4xeJ&%!Yqfd3|*(s;|5xZi=Y9XUTd9XC$|b$vUw(NmnyWlxuFLB%L`l3bVVAQU=|h!;Bjj5p(Np7=3T=TIyV`0{e8S0Z@dI^O5$f=0RV_i_MWD%eeqa_2X=Y5@r`+)He%<j!UO$=*WK8C)VxCp`G^J@{+HTizaK$p`!5BNW3~^N!fHqR#edZ6fIB9D!307h1UZxsaSn8F93@FrnUP%5@N#Cl*<Zqo*We@=Q||EZE8NQq_k6jH$4*wk!Wu!yY17LWl`~+w|6XkB$+px<=SNKm>=gVKsF?>9Is>kY0ibA?JR6ON3?|lORLv!MyU{0k`nLGv@ESAZ6Jnr+e#kH^gwj7KO_K-6m44BRq1XU_)c=w|rCFUH%c^6G-_B8ET%rMo0tfWQoW@|Z8j@-0oA@-^ZwS4ZZ{9c0-^1=c{R>%uiYK7`lS{v}jPxfBrEp6fi`+^7qRNp*;eqafU48u;VWM#OPzaQD8=Q=B8?k-F?pHE}>Y&i>>5IvA3yp7Vqi2m!&2zvzWF4b3H0V1<6w83qzc*luv<!pZQsF+GYtMF`xGy@=r!xi}{vk#b%;r~kkpgOke!u?(l~nJ?hiy04?zR6$I7o1g`8~5F6jsvWGa^IfKmW)`9Z3|o+vP_ik~Thvd2%p7|K%d$7GeVM3Su$LX|5JGEnvb>gCJPSk85!UOY6ren2W<bgQwn;Y_gR&X_U;+w^Q+8D*gfa)v8V<y(uDZrA2mJS}Eaai=i3g?j{?A|2lJ`WjU`R7%%1!Ru2QFLQ!t@a`M7*3TY0p!Ouh0Opj$^eNPP5WVMrdRxj*bt!|G*Z;rWSz44Rz&`JU-hVC_1NobhP?<LgMa~RC~u)iFZUUfdCkjyi)VkH;@K1y4W!z@QNY;{CNbq&1q_?wS*_(6E6%rZMYh{2WGkyyoGz|QjWr>gCkUQT*kNC%16I8sA_QI)~DXSilrrJg=}1tNTmSx^Cn={z<KuW~X{rbHgP+Mg4tX=}?%BYu;Mscc0*RoAvXc!5f@ast7k0T1Dr#}b<W`HnD$E)vs-89fm9Aot(i6{nZq&NLjawTgg(-*IjQZTPM}`f{)%w(J<RV=gb)8dx4Yb67V}@e>ge&dGVb`QozPE%sBTu!stnu};&(=k@B8$CWbquw=!!Ylou1r7jLweGACdCNaw9mCB784N50<_&a0ZM>lwIt0-z3YKDVH8W5I{sd+t7VQmlPsP7|fT3(R2qFp^~%Oq99i*`4dphnvXz`jHdQimX?doXvaU@NhhauR(c`P!r#_9!Utq#DX3eH9Anodb}UyjP06cmL!qFyO9qoPjtq?T;D6P9^<ByfJKTAk`2>Gv4LMOR+25vKmXY-aQ(+qbLfWTapsP^kLsSZ)mfQ*cYV3fI6N>LzB*j{Iw6?&KyJQKa~`dIC>?Q+s9VsHg=9O(RmYrexwSIAJ_=Ybsu;=&{9*;R?wlrR|Mvbd@*rtEuGf8KFC-8mP8<4^kz?y?hUy{Yz5JzFc(i>#5K7p?Gj?gR2FJki8WA#LM&%n8(h5I1%)6%Gb5sO&Ni-9o1SKnM5HAcFgBu6TxN;No}fliIDDgqAjq%B7<y;cAHr_hi@MLJRFx{1uxkptS4K2h$Xir<M|p*wdnj;>r!_TCvOzE@a}AHeHiuTQY7JKpADejyrY2@@f$Z7}Gms<cH8B^|+Y*Sw0uK3$x)+5*alpd<&s3tezbiFsgRNV~>-iy@;cK<|B~bPV>8pY6j!Es%IDsSD3eXeoGp0ihU7$WZCs(rIt;V+rt}mV5Bh{M9`L<v^6=E2cW#|uzXAq&-a|aS)+oo?((o;l8t0X8uFcb;O%T+2cnl~`cFrmzIiOVhaKMV0ZhZVPb`z#$bKmpEAb!2{u!-z2beOG*ey3>ZO8pwPy=#HOI*RDdR<nvWJf5Qq}=Ih%U-Xuof(<i;0dxG5C5!Mzb0_xy7f;8bfTsQ*}l@x;KH~y}Yb6HnS`(#uMl`9{DBlNa681hLs!@WUwX|Q#3Ol`_T6&{Vzakz#OAhyEiL)D533tXLbRs`cWszLFubzGod9Q78J-){LHz1EbGM}b3!ZLswV23Sxv@!jOIn8*wLti`*%WWjntbk^ZqB?kXVKC_09Je!Nd6`1A<ry7-cN06F24dK6ks;P&P^1Gb}c_8p2TzX+SX~rdnX7_X9gQ5VWrc$I~iS`grjuN;%0O5q|8EyXUmqOW-8hoe`rsL>|YSID(beLew!tm#uzIQb{(necdZB_FCR*X3hRe<*GO8u(5BVD1dF@pj=+2$=O5lt^3CqM+2(v~5AV7j3-2|ngNDZg3+IRlSH)8Gb^iVoxvgAW;byTGVx4^ls=^zS51Q0NSvfN5RjCbEM>A<rJC)szMEzica!&|7igoYeSl$}taL<KK{6${VdZ*Qh~3ojNk2;cE%yUiFd)vzKdU^2Jt>riThfK)w|%;hQ}YtlgjR2ueVrFw+^0SCLDUEuAn3^zICZkqT0Xs5x-qJS*$nX=V@942kN^0;j<^Xz=7fz0e!YZLk#RgjPg<FRMvl9Z~=+c;Sf^=P4vA;VpXH<h_4`%=`D@T9R-ETE}<NDO94D)kA=;sQ;t4ieWUR1nL*rIIWnJ)k8GgIsYE;Nuf|<z(`T+hL!0O3|%r()ajYuHwD$KXnh<XTsdh)45iWlp`dn<k)dVeu;q2MkH6mlya04|)H|^RiCqQQyfbU%0+f^q3u7@;ZH{@h@SjCvmmHn~%_FD_s?U3X3ugpKi(xD_jVjj*d%(ut*We^ey1cA(uu)U8L#fKZY2XnYAuS@&{(Yy@NhuT&!=@D0kbjnC?g+$xGpRO$mfNdNnF~Nh*8^<8$XUqYCaS;C@fa#GFb2AO=JBAXRHyo2BrvxZgWMHEz{nGmoHK`Y;I;E@HYde=?3RL*qNYz&F=24uH-K93SQ4Nyk{vxm{gXc6?QHPdE$}mLdF{`vByB5>nLMQ1j2FS^W0sds4d@_mC%ZzCp1_ZQ)mX~_?5rVZ_7pV7ZZxyEQsLfztD+-2h>#@BaLgW%8L6T_#6jTbg>VMmdv3~s_=QX3Gn_q#(SM*G8Hu!No5}-4VMFh5=Ha-Leyn8&7B&|nxF+&nbyh<JD<fJB{6*=6rqXo_Hp$MDMi=Y$dB|ab(}o`cG@w3zzj1_#W|WO+jwFU>5IQXY!4yiuStmwUW@tPcOK8h-rJ#2P`m2;t{*({^s#=W7<Xx{6yW__LxZcHdJTyQ31^#!|D9?wT9_uE-C&2?~%2FA+*cUuR5km;60<rQ3FR<>ljxQ9*=na+s+B0n&01JjgoUgoH?%Q34QnA#N2v`-qsY=Ocwbe`?p3z<|c6u8Q0!-gz3(gZNDe6xB;<JhdeLyy2k}rBZm^SeMA+JHuC&gUPr`58~bpbeHai=pm>Uv*oiNmbGk=YJn4fqhTO%^&-IL|+XJv10K$Mn;G(kcIx0L^k`L{|nrXR$aLH_{cRTc0YHudGJz&d0tRWx&VhdxSF5oNXY5D6kvcnGo0xLVI3z^KO)&1qz&AZy*7X{z?)Muxk&m8SRRlqO7eUN%ryQj5IHr_P}+y-$Q2#*;M2(4)noMz#s14C(BKNB9D@irr4>uS*luX{Y7P4BIy^lQjoe?amGaWrDx^?5k}?-U;^5e{V5}VF-s+tJYd_V5;jk#8i+4zE=nuwF_e(a@5?F+8VjRcT-xmF6@cl8T+n=4fTuajF;}=6t)4Yfm@pv#id;f_APw4FpDL?M3lJ=GrweW|$3%q5?t9=xWOt^K>^>)<Il4y$tLT3(O#YYM)@R+g6t>$gg;PD{<TBMgw}ElhlZl)Ox=!S10!I=<wcYvx!J_-XCXp9G8$RcAW6ABz{0mXtln#`!2;k}&AT}H=(06}To!cJwSCvd_@OzlYxPRcD+6eIa4m2lS#NG7{w6olZkCJL6slp-eTmIP?0K9d<5iASim1;b~Kd5u9$3azNMVPPFbHe~qpn{hCvJTDqnIt`rL9CR~SU?JSY~nn?mHfkRN@#Y0LyWJ-!8h3Z(tB_2xGrHG?{Mf~VYL@%DYfHR`Jl)AF~n3HrQ+;6wOza>N`*Q^&Qlx?e)xcBS|Q<%gGzyNop4H4kKu_S9)v1m=k~HK=l(*8#f-t9RU_gIA_~0>MS1QTxWg~g80Gmg_e(ksCG2SG!bQ#x0)IVBKPu{Z;HbP^#x3h!Rx?wRvCbEk<)=ioTgi=Q%k0uQ?jc#6Zy@cKk*f>>Q#v$y*HM-7?*kt!>Nmj_{ct~z3?ZA4Z*lFZh{qJ^U_9>yChJ)hFXI}68b{?{-NaT+X*;o_7;Bk^J3W*gNk-WiyISt*kR61MpB|1YV^^%Z6!sd5krmNctf186qa#y0gNHKR(U&ed5~Q((9h+VaeG~YB=BG{BR2}sjV7lCiPdQ{RKA}|<1@Gsr4X$HCJ7i3<WtQzZ<}QWA``Z_m4*uzc^EvUfs^w|EVZ>O4s}ieEssvS(0GhwcJxjp~oi9Al7yjW}DdsK`%e&m^=381oid1U5-c^G5A{lkIxQC??F~-{J3blMMazVX-X#`g@U6(Br%Yk6R)F`rW@0GwZP*v;1#g6;rhl4-!&P?A}Q*uYV+tcQeD1XPO=whFqxsATleUzo_s5tQJqI@V9WUZCap}XHp(Pg8q%lw+Z@o$+QeHURV2mT4pl$5YIF70??@I%2KTg)mA!k008p5v*h#E-c)2ysQ2J10!MF_M3+l=Bml9ewM;D*bZL>d$TP1oHm?gnC@`-Zm^F>0s_Rw!A@tnX%5hi1d4_Zr?i`L*H6YFrMRfMb;$fDGYsl0{Q%)Stu_4c>vd*GZJp%Tr}QJNd1j7vW@BttH!+680x}&+k_LQLtAq(%lIAwA3&C{1^<mPU6jSkvwzjt&;_V7VU~LcIr;AC^^nrYOiGBAu_e)&B=m)|_jVpr7ia&Pe%LZLlw|+0$2Io2x+32^R}k3FMIXcg#id@>|D%W-Ul5#+poGnwYD|$3am3GTIGTR=e@Q6I<a(OWdakG=e>pozTPRawTI4oq%l4xmXd-`icv`djYS*{`m;5g0N9|xGzs#KLsfOOVahwNzi_LkXWR`(AP^|VN9W&p?GiAnE!em1Tfp?L}1c`?t(@;B~yH^ib1U0Q&a44a=C(QPO6;7!f?{;}`_*^mrh(=bBKD)$vXxAQM3%AO06zWq8DbTKDJ%jY7Ur}0zB9)`vjb)@BoC86RGaf7V@*25TpT`(QzTBvW<XBWsHdZ7lcwnIlZ8xjLhN4NEGmvy}hU9zxD1#<fN#|0*gNvsxxjry%{Ul~?lA4BmEWn_xwraUH<Y!sHkr7LTcm8ncm&kTB7u8X!rBU;V8)>0QhP(!R)9C8qornQF{z%0PmeZg}gF6R=PVx;<J!aU2dT-yRQMw36W5yB2n#kD?+Q-r@jCH81<Nqb7W)89RLMRM#ewLKv1Hi%~a4g?}74Bqu&+ZFkV&)EO8TcWs>6CzU$3up@`U>HdS?uq6=Mgs9?G<|sulO$*?@ZPL;4~+mdfgbW4Gih%U^SrsN}DGrqe1W$aea_Bzt3PF@T=l57;xQAkWf@{(E!E4-I6Tf&^25+ZB#5d0MT@E$&Ha&c+6_kvR72qTWj=ESZ@NF$9%H02bz#^9iIs*6Bz6Nggf1U<V3=%4?<hl<*Kh_tf_+*6^~$4-G0f4<oJ|E?my~rK<XA#TJZ$X<If6gB4oFIK+H@ZhTKd1e0*S`wJ+E9O@=o1W`mfOpzMq|)ID}302%@3x9XEK4(&6DDBfeBbcw$eNc14GNwm1Xhu?1+lY5HvC^=AnLW4g1t94Ru6Dc`jYv>rrp~ueLa0UrcE!j$|Nt-a>qW9sog<N}_X}UU(l|qFd9=6dxY{2z3{8wQI6eQNp5#WT-1BoF*qfuUPvA5GWG^O#%44(JTMcDtvC9&0`FKF=)p)Ly@v9^Sat9^z-`Rb%|5FTj&e@<Q;XMW$O24awa`oV*#>h^cRTmNop-;G?Ze38L*Rgh|p5QbFr{Z897`kb@nepk;VEz^RA#IY5U6%^zWpI%sIai$E}wveAR9nJ6(m9*;V!;S@Q_XqEi%*_v7!`Z@wL}iqM|3|UH2@9ma6?=`b%R=8sTM4@lUK5Yj$F)I>jgQ*~LJ?|1ZQXO=f)Yn3psCpODhWJP2^P@FkYKDX_^2tS)Hea>H&h$svf<pd%eYpu^?<o75Q;_n&Xh3b<D}q8-!;S9^Tu4t^Z_?h7Kv84)6d5imrhTF8AUwLORnd6!XZ2a+>Up`Flf&y_f^qFF1ZlsUPoP#Q+>~WBxFzao7{zwc4pCO1$`+QAf~XrH%*538u=V&9IgPRx-#Cw`+3iCRCuqkzYja#-`mGZt>nMobG5(kPcay~cb4O@l_GF{&$XXdbSx-6YS#Xx^KzjKJfX1Iy4Zog$jVMTO8Bck*9?Z%?FNO)b4a5Eu;u--0VI(CCcCUP0F#pgvwqj109757QaX}sXJ}=~AX3z@n5lx-#$1os{sS`#@7$D>l!S=Vp18KT^nd9;l#c+10J8v%@<5>TK@kA?m;i#H%#E`#XRV0IsqE;z%NQcJ>_&FK{Ga&vnySjp*)rd}_RWph)Sr<PH5q1(4JtGRFa|mzBN~zCX4TAOeE!xv^V|QXCi60Hp0{R0=51e{-E!OY*4ACy=4rb=vzEQA|1gY;m!d;OLsWq@mW40s$5h|ho;=9UvYt{oPZfjoxg2c~-<xkca$`;Bc#VT>s7{E4%>G4W%AB?5cA2c)5?}eV<3%UtzH2`-Z^sOmwY9PHH*RALoxLaPB5TGtbM$gZL^?hvCA+MQzMq#Y8FT-}7{8@&YyaJRw`IF-47<6lf4Ams>h`lX)yHJ?L<_&ghP>X#_`MbPkF~xgYQtpByU8x2n69D0dn{FRHQY3kuEBGL#1ys+Rh-HS5F$o+HXH5O@W(S9Ai<ne*-8rzeCesvbe~b>vp&*wU7cYoxpG0$oj_8ebQ4HZN<b7Qi&fEx6GbSNiUtcYDWz~0JW{5Tk7vUKbe;}!!{f2wdEfzXp%B1hc_NE}f+<l#m_uQVW={2~5M7uFIbzj?5^z<f3WEj#Oe~WMKcUcC1u&Zg2`~d9wAAl+WQ?)>)=Zt%bDNa~5yz@LCX^J6JIl%gosdjNL=r)QTT&ZLMF(N4jOl~YQ;o?0b-@y;UZx2Gg39BVK3M*ZE*IuWdrLU3bGMb0i4VA^sj8PrGg#Axk<+OR(KGJkx1@_EZq&+IP%0NJ4l51<K1Mp75e-R5=48Rif(k{5!#-B7uGj0NV^yXO5Q}tiUe{p-Lj}(#t}3;A-4?Z27E96y#F#8AbX}<8OnE690AyU3WpeC~0foD~vnw`3Ga{0dBq_88SCSXQB6XQ;I@P*_6FqExcM@VKAxIowYd#m^Gb-r)(RCcIp_>lsTXF=pzEI01fI7X}_=u^;aOtmZCU@mHOPwA5_Y9YK8BXta9&rZowL*YgJQ%Us(mvDt1f~BEV?-!jyfU(TB9SxxbIk{L0)ZnsVKc1|9~Dt(Cd(f&n&P=5`}TRd=TciQxx?AHO=j;+DRD!`9Q44FlPyS;MQ@{6#S5}CbI}1*ApUiLiYVEDc(7gl>rZ^rfrQC!I7P6YW6PB37rWwwGHMe-WGO>LVn0GHG$uw-%9l<BN_E-^JGc|}R1~_AahQg*>du3aW4h=;zG>8FvZlz+u_;}wSv)@odm${^K}zXMvAyKN=U)%CLb+-+rb?K<>?~IXg7bjaser1`PC^oBO;?=s@%sBoXxYms{zxH}(E#A2G1-h-^uU?i>~v?0bgyx`F8gZkf1r)Z70KDs1(u-;-`Z{!;aWobfDvQbU>~%pLJywGE(C>eGP71Xje?D>B%&s$QUQ+#d~aNBj|1@rXDCMOJy8gRVscifJwm{Cq+@kp%@dpNH=n(Qc}zFW+0j?hI5Ob!=o)Q^pw9h8ik1}C;cP%Q<l#%k#>sf}y!Y{ZC#&_+=g1HBm5OQHY0@Xqt`Ah(Qs=u-mIEZ<rffo>(eZ0YEZd99#+96rYkBJe6KEA_?wOkTVXi<w7h3LWPBjo+MMA%Yq2%{ufV@UwObv=SIEMG!0?==S_Bhw*r+x?7T&AZyhBkj^3UOP7NWtg_ZP;W&AUg_O(03S=u5*Hs3fX?qT#hG8cm>!fffPE&b=2^o38<8>7oa*nsU$<LCo;c^r{9T=j=u8&9s><9kD-wby~*gVgJ&iw#^7(_(Etr|cRB+2egQ~H<wg)(H{@|ksL-t!jRHi5vMG-(NY%)+)sh!h*BBm>lvU`U<ZD2<NKT6m#h%9BG8GpH<iy1tg$w8Dn}GkiU%8vmC+>ka52`gxHboW!&BD+lMD2!z7o|4bCaLCM6y3Lp3N0KqCuOb_?jtYJ0-l=i#P`p^EzioRLhMbnCM{Vr@K~6+2^(thxDYTjvi03Gw3AF<muMwj<b<SbcaLq-WkLqlF_7Z`9mAB7=JJC(hYy`YUKV@ACMZ_NJ3O~9LRoW;60tET#W4$4mM}#D512FxuB-{TFQF0?LpRcVD~GSrZ0iC!cj6BS-NY6H1VOjbsHrPJ7|SEx^g?HOBrvGQw+rx)Uah=iQ&nc3B6LU2Trx*V&kl;R>58bRE8X#ssFHikAcY?mtd>rYzmR;g6nY#AQ~yR3_W&lT3h^jxmc>CP<!)8XVE5Alnq9aF0eL$`s4FacDL{D5T0_i~yeX1KLwry?B5de_6($!6@f~aD04S6b1D+@y*iz7g;!<#>!0f{Ro(*c(?sH@$O-=AMgt6HAAo7G{z=lpYvaTVjqj#BROhv{wBPyvirkko<UN=(fY|mEdU5lpQ|2TsQGFBKOuX)AmJ2L`Ne;rfSR+ksE22?_sX>6^Udq%?Wd}*;m*YIB=1O_fis5(f@Zi1Vbk{xIrPltV%3|OS$e(Ox3&AI@0Mc|fdp;uMLST$}TE{G#|F3B|c;NN{_#xyyPN<Vx;T-+Hj;)^R58I;}*Mqr(#kfspaWg(8o5F8loVuf2(-;)b?0I5IhkJR^ZGx>^{hZ9vI%|Qz7{6WmkUE;L(x`>whh1=k#M@8@FY+_!628&jp#`@Lg#~`HEm36KzAK>4g(93B(9XFso)RhwoByuD46E0%Nc5ToqOo)l%ciz@?RSsuJAu{u9F+^d-Qw;>$z#%peGwY0s{@6%*Xza3Wf|BH9ddmlt>h4i9#G924I}P-=Sko?`JX7g0vn&Hhgw~6f5@mgBUxUEni)3JKIDMQp+0f2eGMOJW#OFq-ApJU2U()+>!Kt>y2m{{#p*CO#qnH@vFmyPH4Lb(EJW<Ge@j_WulZy?VN9^@`ee}2oTPE@Ra|?@N;y^pvEK#4Zd{Kr>5pXpHfmlY^K7xik4%@Z74UpdxICG4A1h=a3px@=2)KnlgR=LJVuF|lX<TkX-5~*HYY<bNWD9Z#3{Fnh|d~p|(9>Iy1Lig_jj46KF1TqZ3=zf5<9BT5v3fA;hvKE9FV3t2H@41f}+EX3xCKXAY?1;c;l==c<!t?9b;!LXNA7#=hms~5sC_y4S9|RB!5#05e5W+dO|9H~0T{z2Fl%o<!BpQK}DEZh{QX){I)NP$-J}s5vxa9Vsj5!IJcHteMfM+QAT8N~mJ<kIR@#FMb*m}aHqefC3?qlng1YD0dUJJ`#gGgUtL<PqEcaA{|HZ)vjoc?oDF|8UVeQ^%1cPw_>HGXA0Nd`%i)-=`m2>OC9MXM1+EC6r!q=Um|$Wn3)wJ8{a|GH1#wm%hn!jg%SDH#!EMtZn;CJD5(wJr01=QC6X7B@9hQpP@v3Zumjx};54w|O`x_iHAM%BPmNEeqnTVf(b~=2)4~!k1t%^!_n%dN#V13c`25?AGjR1K&OU0pDIT^%!=c-x#}bO3K)9&Z!vo{89Fc{)sqe9-;lKVuWl`DXyV_;C!ST)bXnMfL|2zGXQ~Vm&!ns`565jMal#aALNr%k(<&7rgMaH3Z}Em_j}p1heptm;)8nJP+ApWBtV(iKJqpSiE(Xfc8`66l|pNd!2C6HCQ`Mr*-FiIt#}c~$FFS6BVbVECU(JW*U@&kHN3i5L*iN0WIyH+F8Fh6dT41jz|U=keTwC7RHgGoX}9uFmqA5op|WTT)w3Y<6PQEcaGBN{e(lbpGcSyaDi`vHkR%&|x-V&z?bag7E_t!0*IGskm^Q7=7nz*mw0Hm}<dje4EQ(%}Y4f3&Y2lb@fS1D9|2`kA*{_UgNo;+wfBK!87H(S8-l=8NI!mZ98MHrVv@>szZTgkUN+V%m42^`na)Me6Ut^Z>CzK7tme#bYS3{iQ@_mHFWqE(}3?fhSBscLAr*HknwO`|40y+BfGmCEU{uw>H*(Q{+Z}@jl`y>?ux*4viS4swbqF*L`(#%>U#0CT%v=ETy^82H=lCEv|od|zu3g!tl19ly!Mg7JI-IhaC9gA>gXDvIg>oou`eS80AKwLvw+2sOT%d#4PJEVtuJ~)%45%7GB*z4wfyTvH;dm%0nD>9?O3WS!f)$J5qywoU^2V+%9cY0P_KoXfYaLuHtLOG7s-P}WE&^F%i&76@CEeUOZN+s23PH@<7Q3%jgYae?0d;)J1tz?<2I|52&biEobzo-d+_kGikgQzq%9fP$l-$yAHhjuBjM%}^l;>zKPLajf!_!5cW=P-TPbeWKwxu^U`EnP81>3}Id`E4|P_Ou}W$SKa5Ne17%)_dNPH*J=4my6#9NXE0Cv(c)U@+fjQ?jRhbK<Q8ZNA!OXw`)%t2s7?F+5o^9!A?-s$PM1sG1U?^&T`6Lv2m`6OtjZcmopt!z3p)AV`zrh*`X|Aa4yfj1Q6mDhq&JI@9(reZv@$M3T?Xz&54KwB=SuQaDWBt_bDCH`|nBm#91#_d<!V)8JU5Bdr44f?+RA?h~h&>VnOL%+7H}W#APns-mq1DPO>UKi&{N|k>u`voa}sL0_pL^mCVMo<R80ZoY@7{Kp~1ysvmv3U@Hb!u2#g+Je?OegR}EwD+5>3EL`l9A0~uYfcLI2Py3#iCeq2B<!ZCBT$YqQ6r1unDu4zTwVW-4UzG^w)=~%OSwU(4;%@%@Mh4+Uog3Bi`91WSDmHo7i%9vwrR3T<(y7EiQ?p=56<Kh;R2nhhF)pfR5OGexijue2kZhNw!pT@Jt}2Hez6ZC7AsP(0f|1X|X~vDlq=BJ%Qw|EY>4k_WG=Gy>*BvU&J$Z?Yb9?iBn@R_nV$gRqR?vpxRuE<Q;|96u$<rHTO)^9_^alI^0;M%{#PJm{c?r+lEtry*4EtCobJx}ISYj%NV7RTx)$pkP>H?xxAp-Rnh+ncE-9vUgfmSU9f4o}}u|J&AKXJ4$O0h;N{21gxn+unG1>`e4837gIrqd{D=<@3%5Z0V;(B~gxRAR)t=@7#A1Dq=Vb1ARu8w^}4YzdNnJ1zZ_`QyDP^8x+QZk_N|`WfOmFGGE~;y!#Q*sx(NiVJy}_AnbCpM@WwMYc9jknE7F>xmSzJ^%{^UL+f>v_c;*448)o&AmJHk3ybifjh!4pr@q@xRhU+MXa_6!7sP3FX-u3@@ruZCAQ7<%Bf0g92a;dm>v}9?#gR0rgX}6_|B8OpSPa6AwYUes=f5~x>)uzB5dpv>W6^b{Dq{9isNU^H`KH33JAnxhVOBU^nF7~OVLo#tyqgGOnFYh+Fy{$|LP+|*qI7j8-uGk6>*LKi>CvC5a+&-MnAtX4&;{=p$rWLjOT;;n<emi8h#pvH#7iq>azV0Po7PxEbNDB(CHYmmMpW9<nRNa(trfM%!u_X?UJRSXkncy#eBK&C^ySms`=}7mh@`iX|f58YQ<RK&}2AGiHqqr*VyYOSb}an4byf_t|7SR+P5Tb7;x;d8bH<6a??&bX&~0_<)8mp^W<)g`J^g$hI46X@`}l1Q5o^!)<=n4#qVvt_lbSUDQI7IP~CMkNX&sULT#vCInu1FeE3+F4b2f+?Z)$ZXBwa<4YuMH8kpgX)#00?UiZ&#PuO{G%R<kRfk^|qZ8qsbKTu6ShIybh^F80}lYQ{7Bf8E(KD4{2{QUTnWpC@Ia3>W1w#`00A67G;j>7v^P-$oN?%NH6*qJx>nRSE^>)iq_UqbK*FbALJl)OwanV{mlq?N;&*i}9oD*9Cc07g0olur15O~R^ifA;3h{Q$y7T)}-{VhCTD%d3t>u1Qyv?w@)bwoGcuW?F?bAD1$dW%{AyX&opS0a55Z{2Frvh;$FKH`ZrYUE0is$vOp)49$^ItRZla0ye6&e`oqLst$HWsYto*xr`-Xi{$i{7P`iA#)qgw3<Y|Jx`=~1<Z%J?2OU*V%6(@jFs1_9&}k!kep;{vTz^K>I92KdIZy~#C)bsX6HK~h=N5PgjM7nt6CsS0J{p#C_&QVYseADaXxMKn;sklCtX~tv(E55rT5e5HWAy+Vbo2unC)qVez;1}B4QPAjOXJ+FZVp}Y%TFFmk_Wvn*cYX3&)Nf8?f+^geVzh)kyVYXn)4n3tn4LHcK4>8k>5KJQRa~BuPBNFT*bLT12zLz1MZPyf7AY!a2X*bu`H8{Fdo>$1Aii<jF=VlE3D*7u7soUfC4_)Bmopfd4Qru;4E-#$e6fdrgS<uC=?N9@jwzDJfJKxPXr2L9yo%WP4Z%{s&Jcx0&W(|!n!Jb7M5hZ42F#HDkoLI-krL=jJiD1V9en**}65CmCw53vosOX>DL;sg-iMqB&C=U7cfXz_i{Mchx^_)RoAO?eq4$RiVWv)Ua(M~gg%b1PIuERq`nu+$nfjjjwp&k9?E1UBO9q~`Vo#~m5+jgoUosZ&>?*N{7D!g(OizJalbx@buAB#DW8YL9uftBjirL+T3T~B7H)sP?&hYiJ_-vmjth}Ta^7nBqw$C{SWuIS;0$Alkc=pbq9_UjgbIrKxEU<CV`1uaG9=#PyQ6^nyF}$kOh_c9lbO_xaEi$RpHWgZ5p_yxjF7XvBE$RRi1+}H&n-|h;DG&@V)|3>2Eioyl&JOtB27pBgq+etoL?pEgi^|9ssIy^sGuzT2sjns7=f%l00>aoa557JNg#oX#Zm~_!v@~s`=={_qoZRVYS8};s1u-gEVtWuUTo<b84i!roX~xK2rfXuWit(cp>V)ZfuaByh=CB)|Hu_ACddi}4`4CDV(M^oWSzc21`W{oR3?SeVl1^r4nYPND4eoG6)eP#|FymXJQL2OZkqy<W@%ro4~BrLh>a0NVQ4@G69hIR=pJW<JtJ*u<8=7#^=E`%Evyp4?r5i-9i`7HWyh~nQYo#h^c&8$UYkzYZ`<WZ_c(2I=`&VHrT?6Az6M6EyX>~MS_%JYbXyzxS8HjU5Jm{6x9xYQZYPA&qf^t$SttCCO=&}yuxEd)Zrk4{?aCCi-VZ<8DgAAg@}-^suraXmGJRYL6cZIDT-hD$jb_jPNQahE(Z;{~p-b3p-@=Tj!=arnoxY4-<*eV*t^EFvF5hFN)l#0;_IJcAgtbnmZR3nFwzpq0Y~hscl=`gmr)ywbeNLBdo7%QCwuH2$zxCLXI#%1hw{*Atl)k^D62|9D`*yyR4%@xuzt0QDJMETl-C?cNTJN^q|6bow*^s6Dh&nhbR8WBMDgv|`Ri2AQi6~L2hh?|q*d%(QEsb()mdI(a!f)R8Rm?DY_uJ4W$at+|HyC5X`QoeHFV6QcUezgov=T~>7RHxJD>Z-K&tq*vkCnCI1Gdd<&vZCnbzOFk3S-3|XIB(1<Ltkp)V{?!W1JLEYu?CM-kXdjlMLt%EX}3SOtVs%9>?Ptx#`j;g8ynh8%;Kkn2@N9O|zrYBoY!yXLR_cW-)@Y&5n>YPOt3sHBXBzC(GF)rPR8lU68MtPO?SF&23|<g5ptggAe*jN2{in@>#y?`cnnfN@h~=D$fQ3=YxX(r6Y6f8r0C162{irLB|S8@Y48<M&%JJJ_v8u4s2U${kMNy{9F#ntSqzK$3ItpAfJo-Se)j6mVa)X@mc-3K3yQ34$E&_3-&d=QjJD2T1$KSls(}$R|=>7*^_>EWjPzZtguEKsdaBlr?*!srPr5LP8y+wG0GZyM8%dfy7k(1Ql|Vk8%FC-Cu}JzW&gX@jz1-&8YGFNP4=2Nt|CQG%Z%=AA1aB&BbW>5IM6$jLAsR+GB-~ZiS#hIA0m#OyDABm@-OU8IPZl98J|m#+k~<D3P$!!oK`uEyRIrW`L1<glX-W8!3P_4bWFEHat_E*ouR#uK|<2a2%t0**Ow5ra$4cf$R5{$um<G?=LNL}sMy!#pt>I>z~F)mw+q1^5%=8qoBy)kSNp404$>U<#dE^cRnDba?>r`+znB42)iSaNhi{zHfjA!1I|u}t9t4szG6YeW-78Oa>#5!+bs#4v{|n0A+Zon&aneuH6dlHN_?_ah5SzR(ooY%q>(9TK+u5M1+{?+tYpF1>Y-p7Q&j&suNyahe2&IGF4u)lPV1w)Vd~~!s00Pp#r`yW4Y6;D&t3PXVBudk$jSYg49wL~F3zi&CyB!yrL;?ZoR@8JQ6vcC&q=JD3mPQe>0Qt}>O43RL2pc-YH3Uu?8v^Nu-|$fvG)Nmlb;P5R59{l}@%UmSPjX>G7w%#s)VMVa7GXlX5uzj?8ifH5p!!^x!!%i@`6`P$Jqr=E(OO?OIIZ)v(ORYOy+wa^vZN(@855T$G%is{!=TC)fhI!khD4M*aX@aQ(d+)Pq{mNd%Y_<*(?SVfHW%`+;$>ATmB|ur#vt28QS=TIM|W`Rf=Ou7sz{eBt1N(ks%hOTbg`@}gt0Cb=0p`qLglX|T#K`s6G^Z%?~7ZsG&go&@4($*-jIjG_mF!qz6T-8JtK6vp->0VKlk?)<Wfx{4BRG@3Fu;hFfav3tDFUp%7P8)aG**w!J!ETO-Q29Wr7JLTp<ea6;&n?``N_j+&&yZA0R-WTiqKmcwKDD*4!*Rt6dJ0J~e(~oYG?KeWuaBrkLVUydDcIkLZF#ZDIJB3&B)Ow0@tlSU@0913@ZDw`p*2=kB}ux(<<fVE1{;HlB^gGjTF*)kex@ydD=aL;!aKXM|1eW?~=aBA)88hgfDw+$KNErnd2R4L8hTnoyNpnUro_S#`PA;V?nR++YXF_&g8{*HtieuqaTtIw(-MM3cLyG&l<0AN@hdh;dhgnHp@zoeBWJSddD3;Hl~LG!KM&M>xCqzS|<zhe;%&IHrgwnyF%84P(qP*5NSgdRnWXf_r(WR4_TKRaeK=F}dcY@P$OdTC<RW!>X{O<KuC8a3Oc$zc?>zA`Fa+i^|e)Kc7#tuJgcLgIuD}n?M@lYQR{0O`HzOo7AV#%5Q3=gtY^k>qz+4%HRbx5mTJy!J-g*ur`#dRoB{#po|z1uIM6yr6B@*&Eo#rRIXY2W~FLp=ocdbUqoOH5hk}A3v0ryni#9ORn`SczZi3wt%X#>^^=uhzs=<$RhWW|$;JH1$I@$Lf0ci7eACk@y)hrmazA{tCYB0|Uvr|7PZN0??|E3#gxFcL(YgXFRY#>VHLPrqPQK6BR}*qP()frhyE)5R1)@33<Tki9h?}nEy~`Ecnh2YzyBujlr5WE+1<O7@C49HDn<Z1oAMbOHl=u77e`zIz6p|aI7UTQXUmeo#tEXkTeb+-;_iKA?aNuAywpb*rNt6wPS%Y*bg!Dl^Zbbc`-Q%f}+LAh-YkL+7hxbbAw=AFA$uAMnFCEU>^-bxV1^xZ{@Riy@lU34((J&{Gj5z+mB+kS5RzACwND2w*WS5qcP3i3YQQ1k7Zh0M7VxG_#+vt!u9ZaagC|EUtN0(N&R&R?|+hh)IKiz?)az7n>Y&v(-Hk(m<z7^~vU57;6<;et0f}7+}o6R(`6CiN3`!*SkqeeGvC`w`q6s}BJmR+u7ng;{YS5|o$MCDZ%x2$<IY1|L#XM7$Y99384!D+!R@Xj4Y8a@Z}gpB6XGEiWa8m8k>Yh=>kth`Rep)!%uv5A9W8OS(;G4esu$T0bnCX%_EX*e)2E-t2fJ#esx%7O|{R%MU!2MkJXYnlvak(QCYXK%u#WLcJFqYGDr_liuL>o%@U4l%XrYM%<^el$JNZ1A3=i=n!jO2GmI2^SbFOrWr^fH6p{h(emg?Y%v>Mx}deQxk<GHyH0^dZg$ZD1>1z=ueijGyKu}+DtdH^(LYr*&3+B(QSK-KP}v|MV980cp`%00R+by8WzNY&?x1+vmx;84Dgb$r}ihSCr;D!p>#~sB<o~8hiRH9C`^YjUQDp}#dz>2)vX|;_o?sAv<i`FkXo?1;^nV8DBZ$$XH(ymyEXF%x2--GFYs>M*j=!?A}Z<9s!sqU6x01c(L9%CX)WY#$f_VhR_NlQxyZwBVv2YoD8U9BQ2Fy=tlqS_^!e4*zN5RQ;WGA1Nt$&^>GCeLHJHyH`}0?WH&t4!P@b`0U-PZXJHBt;Wp@0r1WG{f^!IFuZ#G6mJ8OGesr3kVmuOod^zhl2!zNp;{ZFSy{Dh=d!agOoN@|Tv8%Bx<Cx7%=A*`@TX|1GERM;CF6cau{CE~jlGaV27+MY|ozd}Yz`Rk-!B|BvqB`A3Q1{PbYyv?Rvq<7&9Z;}xJcl7{!@IWMDsYS_?wMjN*tve18VUpG*M1#{E<vj34?2Wi4AL3%kYS2n}8Kk-98k7Lzl$E-RP0)iqa6<-+(0xYv=Ig$m{|g@%b2}K!l{nJWnx^Aw8#1aXqhn+i7MGetE=_)$jBF5f8~sPTkr9LnZWjVq@ZFGnc1DFMm_W<p*yFCpYFBHQ=tCD{Y0SwuvYU-IoF+{y)(76eQe=`m_`~hqOtTqrD5fG8#O?6LyU@@$a5j3IEF<%v$Up(Y$B05{9%>M`7DJ+m5s5O5P$=Vc;7|wWxD8px39JvO<k!h9ngIX+^Z?U902~|=$RzS`G#Cn!B#-1hWP%CQO3)<KI3bWiKt!PoGt4+*KmiO0U?4#N0HD7D{6A(H-i5Dh|6a)!2WX2V{$TR!tg<T>x;d>jL`;VVJxEXQ;de<_C<W@mEdZZTzSE$oEzoiA06Bo)@7A}&AKW$pZ_@>Q{rB;-Q29re1)KLBuPxRT(`Zb(hOa)b57v;UX8}4&{6v}{zv^G*c`7DOKYzmJLhI{2-Zs<8v?Jxc(y#lDv7##cQx%{>#qFXIvk=)$BYb3eG;?nTibzWo-R8d9q(ZF;e|WQR8d)Trpv&xUFFzsIzHzBZvT}T&pRfk&f>jM9Y%C$?VM8fV-&FBs9_x!?9llDn02BBjh1dfVV;QEPDwAIz%}Tyf4fG<Eqm>Ew-znJ`yQnsDSI@V;fzgn6caXQ0&ah9ch9_@E*(x(VIY_E@Vx?h^Dd>d&qf?xX=k2(usz(E?4qji>mN0r49}{B(3n!o^MvnS$?sKa=4nJ*eAh*VT{Bznx*V@0{QAEz;Ecswl+<sMjI#t=%NGeGU%6hKAyUHiANNi%1y(dy;G#lv6udK%upmR*DEYce&B->?_nuHYVZNdlK<%*^sZ%Rz*9t>2w1r(Q>XiZgrh!ojBA)!}1RKIIF7G^RrU6HOAy|7YRaS#TdE)M1Wb(#Isv3Ii#ozG&JJ}3wG$csCbf(l5bJUvU<gm9mm5RNBjRGQ;nz1C9G5QoW=cMdH4RTN$Vm(VHqa9ZFvs``r7tElI%=!&vtB~%tEOQ|B~0g=ox4OFi_P-I%Lc--ke*E=@iBn+r7SZuAc4wD9EW`#V3Zo8fG6v*AV%B{CMl{@pXQ9gA@WY{Pwv@}W+avL;7z0EX2jqSqVv$2&=cr{|Ax-D~>&(^Hu$r$dJJ-iq#qSOQi02(2QAI6ax77g$<e5leKf1{k6|4(%z{K_B>@Z3;rw8HTf<ct&-R|*hk=3}wyq+Cw*#^ubPbE^DSgi|kEUWoD+F}3+GOIRoaW;3`U&HXD}RV351e5AyZekdH-(0PC4FqzwMlj1Zvp9hl%1SU?{R`poz67QA;poGUj?v3;bZbtI->0(eWEQOQY;yAY=Uk&a5<2QIS(*b?jE!hvR@kpCcH_jg+KHF&IrViOF0(`hil0tXuUxH56@ed)2FM6M~Nsx(MBCKO_24L6ELx8d5`nw1)mZ^YEr^aG;js=%?FdB>{<o_IlK2^BLC&GOdQWrt*ratG5x^OSBTmU*}GtFSREuw5@)vL>Cf%z^NBxEgbzUedilw1ZML|Q%wSxJN|c{vIHBjMLEF(*8E1+6Tb*BVS~h;S}P^B6%io!l%>pVM+ipY=n=Q#6haE?&snb?VkcJ1C~Igr3!9HWMwi<<e_=gAAOq=bB-Dwm9hypB<k-iG%(UyhmplBqebVN6)(AyhY;coS*NS0woS}m=#yLIx-Cqz5n~sQRdkmhu+3`fKd2NxPOs^J$R#^uMSkq!c3=a?KhSD1{%lQ=b+OaV=lJ69mXJ44IzViVC)K)=l`!=;T8UakGHF}$cyCH+*ah(t&NJc&g1L0yRE>`3h=5enK~c7oHx3EAKlXj60XmM*F+=Z1>Lx4N2zx!t$H9%@Cvbr<9Jf|S4*ydumlhCVG@0I6IM5*!U=o>Qg)?n9To!xLK3fE0THvKCgfwcjkkN`23<dI{BjL_L!vFb;wrokl)J-!w?8cY;|{QMspkLsLS+|91u~($#*e~y63<rLkwT*PTj7Y7?z>~F<Itr%B>jq{1W5(Nzl5Fn<z%l5@^=>DhYmCv<{zS01We-MUlOuL^nZbb7+8ZH5wCaR9M4U1C3#+y?&>8K%{*GR9{_Gq6<MWky@@5KEQQ`DDPb8gEG&=RO&)pcD`f{*Ha~VSb?4Hh+-Ix;snm=bbhCLYtZ=$83o9;kMfn*YwS*tYH=WKCM8y$!aeRj5`1i=9LY+7$Lsu{-K@gxsZ{^+`zR4YAIFE#^>wr-3;7>wyBB#nB_*SP<?ALKKBvpDvWE^`vNV-SpX5l{NC`BzM0S9P<`ZK$1ZomrQ<It_DL`2Zw<tsN&*L&k%SmAb(w-2f{6J-A;g6Q@wCc!erf-p3)2JxB~02`+%_zx(2Ot4=+8F=Z^qiS?jg<IH3@;W$lW9WZxIJ#ff-H0>6ena%n@F3<$TzP&sch<q2j4ceyvsnRp_q6Av-J5h@{a*+{R3u}E314pK8oYJ^a8SoTLp}z`A2cS1Ca#TzMkOC!oON(IG)5nmk5dEK5msCOmCEZGkUfE>2?_(WP%RirG*rm9#${<(u(9R}w2d25Cho`oFiee~XJV%jzx;y+ditj(ahy@<xm=fTIVvq*7hYjb>}yZxfCbAY%p^t{{IS@U54}$d8=8~CQEarYkg!HZbr%=&;Hl$jSGu76VH&kgB$Fq*^cW)}X@3jyG$WsCU5g0SRF9gt!)-VXSfCz;6gxs53RL@M&auW3#$v~{Os4TY3?k6cjb!kT0;B}y`@Pzm(C2qgL+GaiLqG0&dv$iYmpMs~7++vi?1Eg2DX||azG~A{*Fo?;L&t5V#{C?vQIP-P%d8U^sx1f+`N3vSmx)y{({lqKJ&Crx0(R;66U=VoTBJ1`>hDJkvfD?@HxsZ9s4%<>E_(SQXZHILdxDO;H4zWia%WUOW+#o`o#-9S@Q#f|?RY}WwE+s}*1SnTt!tPJ;LI6v1_jv&T0v54Naw!Gz*L(3DoG<fDuMGT+Q>VnuiKePU@_*EGvNMD23XX>9XE}_xm8la6P9)mezChDBfXrogX>S%|A3_g4JMFodjflZk!?HuSYYFiCaZzKYcy(R(b0JWmJ=_Z20Qaf%=-#tpLcGBtu}JcFg@mex~*E55?pn97pdnps1@SohQjEp2nY508C_JEnBP0h2l3^i(p-6W9VzLR!D}6S^-cMqSQiIthLd&^<dE#PlvG+i{_cO7dEUVUZJ;MK+qKG@aMVHJGX4s(zp3d+n&BB(i*INZh6L`fio}di3+c?dzGc+>7ReS3`Eh`<7bOLxBfm3@wh5pA@uSz-f4xYp%@|D6J|+eI(~Mo!d+3A(TM-x*NlI86ZgG0v-c99FF^z)EN2%x{Pg;s4$sgkB-!!XIXpAb{WYGD}gIP>H7f1>tAEH%%hTpkEgWVIw6+(7&^|G{$IEL{SqtA4FSn^_^9{;g0ZcT8^sB3$L<eW@A=KJSCQ|^8ARt(Q|VTy-u%_|++K)y3hj!G?=JRpWeyL34s&Q}42Fs;J(@o4hQnWTPDLi3DhN9RwQoh^d!&c(*|Y``WFZ6N_;U8k#7QbDdnlU-0)>nzt~6B9ViTOQ&bOY=a_MD~YS5EeXHA3-{nvKYHLt~v#NtFKg9HtxP=e`eF1n2<P40dH?tYr5#eedvUP)U{-Qtw+tlJ354i%D|A%WHJOO`_TaL2zyl-3VR|9D&z)ZiVD~(V^En+Fd!*o_&OswQ~k;)Z~o<0aAR&YDBq^q@Q|sWLejFGAixDL+iz#GD7hIKvIc?XTUB*yQ#nEu?U5|}V`YG$Bj=DC4GSfSMOMuCE(D=;dLIC<RwatnQ&76~=W?sad{CNvdF%RH#&IR9j%C)wvg?!<*_%|cX@JA-ZDhw|TA?IgfDvTB2Q<4Y9)~os=O=`uPIRA+;M0g^PS1tF+?nqlQ}Q-j?u{WGi4Td}9_U}G6Det89ZPy*Yy?<cB>T>dCX>x#RUu9pWEBL2US91H1nb6WG?6S-e;|K?Aqv0P!#1skwjd0{F60_Id-Vv&6-M13VRqIYHt~8s9*OY=^Mv1c5b=@7e;CGgf!ARH#Foj45N6&00b(v-TZgn{l}1u_2b@BFtR#iH1n{?(f73nf_(-_Xc&?uz!iD$BDKY!e+frG<=A2>2h>B_3Ay3^(4mj+X9P|O{;Z0C&md2Kwy_1*~QdV;oi!kaDGx$gxY#`Iy#TV7W<`QY7z)W3|vhgDFSZ$-KCXx`0dVBpDn8tACt|j4@OL}fnfLsWy20SSzKy>$zyLRdVAEnudefUynJEntz$_A2OAL<eKxusT@jK!eh=GnkdCLADp(^1ODCyMlGW8*P)Nits0p%htWNT0}PVBz)%&S|%*cG!r#^xwvvA|y~m^W&<IY(xKr)R5yHp#o`Y%(rdV;}!M4qP(7QURpp8Lrk2RD4u#D3SQVqan&YwmTN<BoL%8RKmrToV_Ys?MC~}cZ3B)1L(FYo+L04rEbvNNr1Qmmclk~1#3N<r*{FWr0=YzKG$$$e;kikyeF#M`g}uOuwPY6HW3%s?Zdy{V_G`GlCO*j>mMc=em6Q&k7R3{zts~{JpzLZVNl@Sofr$o9Kcx=;gHv6Uo|Spd*~;(hDhP#+ykomoz{)@)E6LLe{@U?27eW8*Y;vO8z11m;64F#Ub>sgVj=Kuo>`Eq9VPQ_M=LP|YPaGiP-{8jDE8I0;{)LMOe7?`!q_GV)CW|)<YGw7fZjoB^>@>I7U3!5tGLN&+{`r|DWqS_mwpDy?#T`&rAD}zShe5|7M5lNXBD;Tp)@d&e+vS!)J1+Vz!JWGQ@cFM2fT`~YlCoEG04ilvc}*Fuj0aNEUrvI)!2|Y26W&)$A?$4%kQCoiBnbH%KjU%VOk58N?t!}mIR?j^_!gMTvIJLRnCjpL{>xcw@gX|1%oD{h|D<{oa;PtpXj*$^aM==;R(BzGUni9ARx%;x7Vta(j;5i#vzBGwNT`3i9fi%aO=)F~84-1b01Gob;K>I<6qjS2eL_0>$KTQRdao<HJRs~Ib=ckek}wq>j@=yg0wZ9Pq6HP+5Q7|`LO=!>%A?TDCPGjdnk)pA?uA%trDZ<UZK(@%7mAb(3hJhtr*|-P!Roe^rf5$dr2h~g*)cV#7_j*!bk%~okfbyklXMirz?i03_Hd=Bn#OpbzK2^^Ijo53_`lSSAYqd(0r>3nt;Zl~v}P4A7nzKkGyjj+Ho^J(D`ab~u^a_Rrr64y@b<kxLgG`4>c-XA7xas<DRj2G$@7nDH^)cM9rOO^R)!I)IhwS;zS+cy77t^Z6Ny=-8o<YUg2;DAxB-C8z6zLi05M%6W>#|0Al#=WjEfr4AqOt2<LHAGe62=L4_HC269#^im6B|h5yeVKlR@(C@kIEGaP02M6;%%rc9MQt0q~%}bYP0r<jt!8w;*H~*#SL{WpYMei*|gdq@NF?a*TPI1HwPU0;ID&Q2IT(Dw@{#FwhbV5|)|bZb~w#7oa<%JAve{FQ6t>=GJ40Vwyxi5Rvol;AzTYcKnw~m%=;vvj$N8dmlk@h?bwfFJX8jwg)y(?=$v&<xF5ZCo}=#_gPxUFqBETI9AnIGEpElU+beGTe(OI|Ma&Av}#Ctvyu{!3z5Znk&Q)h<vyKe2Q5!svaR5B)WYQlifSNt`~nWt3NArvtmFG+jFr9ii9Ho7zM3;<Y0Z_T8rkU(8LhXFD(w?FOds;RcTs^BsAGN`ZdaX>nIq)dKXCM!?1bmZ_gN%nMSL`qQKG;Rt{0B*1ld7#T_ZX~WFv$&I(@QB{dz^^WGhW5m$uv$uQ&bU+4L#S1T*7U-6O!u{wFtmqP>^lK_ie*0jmvU8fx}BdnZj0*ReFgJ)8ej_<4#K>XMEv__xl95XU;r<vJXopo!3xYA)Jve26t|$4mD@^okJiecel`WbK5{w^9lEFUHH7z%rr&riVHUnQyea!LPwik<}~lu8|)AnmEK6D77^mN+<i#*Fwik*!vf!$rjd;{6jTc3_tTGRqYIV%xQALCSQ^hk~}iHTTBgOuQR}jCwO80UVoC4i3Pbu@U<tEa+D;a9b#o>qWBz93vfJ$SPtmxWEWq5>+HBZ=q^?xM+5sM5@NoFHP#Sg-xfL-2k&edUBTgV7oOCt3`GswLkqyuhKRW$*t};9MI={v8Np5aGvY!^wKW$gC-xz&cEFZV;tS=Yz+ouvJjjlUR@9*arh=dWO(D?Jg;3V@GW8aeby4U0W>}(l0FoJXi8~c_?Qi4ImMx$p2dYQo-dcsJCtqz*!fS`u*#bnZ8F@sdLI;<STnlhoPb5sG?`6Btnw|JV@D_6prmrFvpe%?~>>6H>Rjr58tKvh1xuqa(PaK-{vYgEqa+*90=CDW1L)500I8RtXH-}q)4eX}ymZY*w3EM8~6@iF<f<wgKZwtS>qD(IUD>X}b_Kz+rj}B{GBy+A4ss=u8);Et;?Hq6rBI7~aA{8FONg@o(@P5gb=Hn&il-$EG$iTAnXZV_BmmN$4wyDSKa$lsed>d7vRt&r{Dv{~02^p!H_LOcPq|%gJe&OO1pN*QoFIfSNp=4bzq=+mVXop?nv|x}IcMbGZ8tzk)sp+FPiAwpstQn2D>dg#9Fm$f!v8(YQC46G~I!d0}nRCLW5<C?K)uvKs>f&DwwaGM$%hRTP!gzjYew6H3kPp6@5`6$a#3DpCm0?qX3&XzIpv$`%j*THk?*@yBDtcayYrap8n#8zQ+Y_rA>qT-?N-<3=q>GM&)i_(jBb)(|aX&e5hp3)RR(b-faKPzs(578J0x3KYMlLK{^18pf12kGZ24Yt%gWt3!2Gr$J@rIY&Mxr`UfcguBgO9Wro1)OouT^nZUu<G}<ET^GvmWnW^_u#%LhXCvUchP~s|+I<2ya5Y4r2fYAh)fjDnnfnudw$5UdM1YnHuQuar5uenywwvb&^n1`i~B3wkLm0(FQgaQe{5zT(yKR&IHA{YUVK;@y;09_4J_qKWc*@0##g;-2BqziJ;!;WFHl;Z7bsf>O|$5>c55>>BoI;LydlN#_#s`-aL@WU&sE4)p4X+i+i$ATOF3OLP-7x%1BwQ{!I_{G(fVn5gkQrj51KV)WLsUHPf(ia=@;bcFLtLX|J{=uxGWk!~_o|Pa;`Zru?5^!L2zZ#c)$e9e)_SuwrQC#Y$)ov#Ln8<7Uq!+>8+8eK#F;&pMRGd!WLg`;~QkP1lPO-2CQ^p`j_#c`nHeCfPVfs3Du7v;Z#D3j2OUKyi8O2Xj#TYQnOcW>_N{gROxi=ki0JY=7KKy~YKk03_^GSDymNNco&GZ(a<#e8jqC35Ldfj}n3j7?9CFITSXiXQzB6j(eJU$$u6_j;6W{dJ#|z*S(RcMS%-=hNoCfqO5SzA@MIMQa&cw4@zLydo02($~b@~utp@C{qT7nAePdoQW$Ullt6WDKo;7Cz3cjrE83-RppsPfvx|0rb}@EdzTxcIY+s>WqD<=E#x7ODRU{+?eyHN?^3kV~w3P52z#i7R`Dbe-Xm-uH`tt}zQ@h8S9U!0RzAFTB_KNy}I5wu#ruWA{leFbb$X^!&E4ueA6w!cz2V^Jsuqzc9K6@oww^*0PwP=?Mh&by$K_n&0kmBX>Q<GjoHh%M<O01UVMrfDQh2zg$mss!$F<2Hz2eGU1BC}*<Wu~}!GUR_3$6&6Ie?(|JJU*{IH){HAylt`h=uFLVc#+?#BK|p`k-*l*Y@UTU>AVdTrf3qp7p1KKnMkyX`Q;1Iwt>>_eik<NZdOL&(nRpo&~hXrZ*GIN{7(yG2U)zeyF^jtNaIv!wVS;v7>6gmy#IT?Up@oFrYKBZwMkzNCVcxc);)^`Z>fgyGEgadf_M5}p6PH;HgddsMWBhBAZx&!GGlY7TfXj4g0w+{jPP(UYKf9LP%1z0fIi_&rrZPyHRz6Z)Ue?bB)`o6_=A~7GQTkZy{<arim$Sip$jLdojredNI@>#z3#LWYE&P=4KK>d#aET7c?UCduvcyBXha9(%>~4MXe5qZcOB~3#Mp{64~ibejBx}#A2Ld#p-3*FyU<Zi<AUobqP`q&{lHSe4!Cq+mmd1Vw6sAW2kCVZ@3I;FjbE<zN}A}Yar_!J0h~kZ#sDPm9H_x}7Bakbs=vTRP@wg$W#gD2yLpJA#9_Yy)8BXvUPpPjR)f4`8U3^YAY2Qo`!<T~#BL7Bv*AlCkwo>AWk>^+pbzBqQ%DmopW#eF{_*RdB~*1-Fcu7wW1#0H*j)sjoWj06=p6cMRy?_K6PGuea*r80xQO8`)oVMH$3|hLD^FPGaGMu}-O=o;uxwOvZj59m1ve=6S9e%Gj+9E7?U$NsTEkvNTlofC36i?1nx*NHh;1x2<3FWP89ulDGbo&%xQy86F{JhPPr@4r8?A4o=Yg8Af_+b_vq(so|BT~E;wawINREJwXYQ9|ucItcYsf}&M8VKVBhs~SKe$&ez)FU88-dZ{im+RnJ9~fsAr{ctU>jk;L8S>z<x0#NZfJUaFAOy0O8Y&_^FVpK>p*mCoVm^cUjUfKAlzelRMwr)fQou#LX^mKLq;Y;+@1BTxp;%EZrPc!nko=Ti^e6?xEUkn27FFokAsvIhvk*gO+G=gq}C|Jh;@)2@3D`0pzI>+OGbw|NUaJ|Lg+cK9s?CD-OR!Rs>o#YeKe+piH4^mx%n^Eg^k1XEBP%4_J&^ebdgD6v}M~R_aH``GVF(l4$k}!HoIo)4{VTW=?UCd^Y!>vnePr@<~jB?1#G&uFGkGdC<*GnUe~`2i}^yb55_PO=S)|(kDq$;^)*)Sjp0$bfu^;A17rUhDX+#@n)uc1cjDTnq;ejXe)Vy!#S&~rW_NOd@;P1uP3eyPLDsZ2LfLAR*3pHjN?o;hm~Ba);i*uSA9C~V<jL~x7#k#@6cB0-PEoRgxv&S=`-j3p{xB>_aC$n9$&9lEk50ZChk2cTJWX6se}t^3u%3y5ZtcSQYi3S=;BW{S()z@>heO4a9@msQ<Nrm-skair15qyo4W1!pS!3f*QrvRIsK#caLQ`WC>l2)LaJ_1d4d1_9RsV~$rOCZVxn6B&qQ=H3$Da?y;k_QWc#klhUHl#`&iqz-B%tqiB2%f{a>-O+!A@$U>M<2}-AN*XiVGkNczXd$<g?PJ66;O>U%|x%byZ8?^aEkl3_Wz1w_%I*qF6HVz%eS8wZCXmL)a4MgZpf**YdMr(sgU7W9Y-}6DbPnJEJlQq`XCCDmLt7KD$M6K2g1cLW@`a01r6>-J!&5V9RV0cH<6fRSsS-4e?#AO}9*&PcPse>dGyr>ZkVPzbg8&2UHj$KH-lm7@9RTf}#lAN<?4?j9<a3N3eO#grfk@(BIT%peg4ldv8FMj4@7?^Y{sO+as38$0X<yB1FD{ue4_aCYr#<8FW5N+3uR6T$t2HVhsRv*4Gt^NCk~sqof8`4WH5HSFuI`HrI*ytp|S2CXgi#TraKB{cfomV$L@`g_X)*q+t`b@bG0TUZ^HwPL(rGj?7xgglN{AWbt3keKpJf9tn7}z<P}hv?rqi$|P?AdttwEThsa9%=H!-+M%pv9g#webu(W^K#6J(W6O4G6Qk$f8xv~8yO+tZEYsqzh4oFg<Hd(#@|wuNXd`J6Ka$|>azN&WwSfYeC}<8ZM0R5x(H!`Mp5ZtbzB3AeP|ej>j&s6m!+!Rz9LhycG>?mwLKzBaYXcE<>8`dG;LC_2{|*Putz6F}!S2aUte!whX{6dXFn2Cru6sPMZ<VgN349h;Kyb*)G5~Bmbn)c@)G(|`uF#Uzh{Eo<pdG-q;e~wOWVnjSb=HbCt{Z9Y9+@~mXp~Cgwe-Ep1LxGCU<cL}_2sxaNzG(aEP2SH3Hxcm&Sfv)v2aKiz|}NCUk{;DGxXhkjLWO_C4qBQ>QgixH(762$0bgbYm|TPXz3`aWjz~l^AuS8JwjB{gh%x}B(FC~W(D+*Saxu0yKi9YyAli&<WNWd=tLX1Wfz#<FDdjeYb`G%#Ch-!lCJJlia_A^<QtJN076FTM&Jt2mE>{OKht}pZ>%%K-sKty>VB!*#_|u@?^A;VX47neP#pi?e*TUEUj_2iCtyn+3vTh^mRY8=0p`$V-|fUMWp$0}x4#vSZym%fRnJ3P3MK&D!DnH-q7Dv;R`;)sti5D)eQlf^D_S)r^xbd*4sC<KB{b5G_#t`88?J7NX8$^~Qlf(vw+~vR$XeL)dw%)x>mMODs!kfvJU-wb5rFH<vy5bLO2yzFzn}@f=5FMpZOTZ-Qt#;-SVu)mpTz0J?vK8gqhBo$@?=>o+7m=ql>M9pvzlAJ#nI{%H+IgcSB`Am^@qJWaBohH?nGH9Z^1lY*=p3{g(D2SY^H(V`AfhHq~@jpC}{WN4(}{TsrfEufbgsZmMZxG4(RiP>bDHRCh=Aqg1sLLEF91r^1cr?>kemQ2b=Qfpc4`|5qta|7|1$gj037@DhDFLQjJN*Mn-4BiyM9w-3kH~cNA5=`ZpFUR0Jg$o5n@@sR|*H=eNo$LgDGfM&aP{P3&;C1|Qc7OkRb=2cZeLy)F$JtLVJKiQg$E8scqbOm!0p>+aNnHXe6?LwfUHd$|6q{*4a1zwY;!cm_VE;Qs5-H~*{j;r|LWK^<rQuX`=+In54wP>#_5{uHTTcL0V=Fb$eB)9Z30QP47j$mS(X4{@gPor>+}1yZy{osVqd&ayB%oeR7c_a!yaxzvF?I)7c>doMA%^Gk%j$B=X8_9Y5N;kyM&53B#(R7fx%vbCY7H<M)6^5lLz{rq9{566JA`JN==8z3TSq686OVvS%m6T{fCtOSm&9=?bYha|JAK0?b8e)UULL_=YeXo_bpl^1zvc00jaA_!j!<E#XFNjxTmNni-z#4_6gp@isXKe8sUVy;SMC$McTn4#g9t<tTY$dhnv!`kZ5#T4XlezM6%wo75*o8Ym!8BegKPMiykTv^tvh)5U!Vy)QKw3J1_dD=0sMB;nonB(iKm>-7|wiD!~S_ufO%9+InCJ;d{q<03|aC0_JNa92+B%vKJZgL%S_G0b#b~n}>`vBitBzP)+siyQgHT|zZNi<5Y!uR+ZR$2LW=LL%8-7Y;@Vs!Kl{Q&bKf-Rq4G<pY}bKZKPmd%NlQdP?*J~tPbq32L&#y>V8<<K&R^Sp>p8^7WvK(=Z)7hBV%;`2UPlDkZplEXaUcWt_r?aM~1{+!f1?norjOPl^-WWExzy@PE|T%vH_c~Uun1ShLEnqmXS$}URgE4USCSli*BFv$eSRIXQKRMfcr?mtjW7@Tq{Qx-*3WFs0$D}WV+gSI5pX(XKxR|ry%2Ap)pk{6SFpg@tOl`vv{V#6?oP-msE9XU(0VE;i-htFX?BUX8-KDnYY8OLqeHA+E-Uaw9OpIS9!|6PX#27a$;^uETfxjMMnY&?05=h+RqJDcO~6MC>|A+H&WPAs(ICY!$u-*Fpx1g}c%kg%uZd3<0wRan~%FBZd_TsN#h7v@1^N2FfYn<t2);w#tJW!aJ(5rnDW9+uf9_`(rDB=;^{udABG(8*DpU`Z9mJo7PMyU0QIW$xPq0Nr@bE;T=6uj*mXiSQNNmKqmRgF2f~uui)ds`qDRSZ`sSw332F4?U>f;rJSq`4q8Vt<NUT>mgr%?|xJ*3sO}H01)SK+e##=GgcF)?fjN;c$mpk{EijjNTq_m9Ae;ZJlDI|JmR07<uL!aHA*ckx?@_fU={v^GKevhILDu2pmrdB`ZiV$hYLx&qlJi8oh}i7l#~GmOD7NG<;`=FJb-YIl90RzG9Ha(JluyX<h9=(%7;VBvESo2U`ymg^^H?lv=>XSsP?{W$X4)Q?fW0NEOh6!HFhG>p>C%pAfE_E31Rs;4tZ^^2KO-RQ0wf`uGHJ0%kEG*-eV%r?nZXUO9#9w;%0tCSUwc_Z|BMn`D)<BJUl6w7JFiI-w-}U?T<pZNP%d{2VL$J*Mv~it(^YYG$Idf#?PU6Oqs`$)F>Yki_+3nz{=4-M&+dw`%*w;(SC|uPzn$2wYoo`9AAG}kpW;s%FDDM;TOdvB;R}6ap^2__PmE4sy*l*UNoPCSGfpF&`+u2`=(;~iR05mr=(#RDvR==DmF>Yds3T_R|HlqnQjO2EkiJYkx0Jn>cDz6z0hi#dCp(6T%`T>{F4!UmM14mXn9>059is(Gu3}MvNw+3DXBHW4vpLGAS%f6;-NR7azHG8HO|vQ`m$QnWKXOs{wsgp6_}#gWKHzKkq-~eG)d9}j<lBjQ*`>Ka3CZtETmt54=P0_R)OAvKb&GNWKvtHUIH7)`>U?0GUt0Beu$D0dV>vwiw`G^%tZ+a4=2%E-t*p|p$Qwl2ut3jj>c|!{aF-zQ-z0(j4-GCy^{W2`zbCcIfr>IR<UWlqBff@!0uuXvKY)qRue%A{I3{uo?*=Fs^w)+Dx`cn*!c)+SRW_u@b-$Pl|^U6443ggr#cYBrx-eaWX||tQ!^EDcvu|d!|pqZ8%}RmGKFa~n_T_~yLbJ5GX0~!A95vD!9fAcb{xHNGXv!&$Fkn(cJ#vbs-HNRL~#5+!n2GE*@0@6t4_hD^`QYBR$rAg2LW+SM}54DVa!L2#4t_zP5?w|TbgYo2&sNXVthiMqHy!4mY9(~K$|%bFiS(?G@yMvQMg@HY7Bjpp%aeFT069+LbL{tVBJ+_GD(4IW|z{tDr$+7=_ya!yFL&q{svc$ag*Ga@djo|4@q%=b~h0_OZUPNqUhm_3=^rW0W3nm_=H2@biMS&E9yG0q(wU^hu!|1{I3kTT1gtJ<6hhqCMESGPD>Xm0dtojj{(j%H2;cOhCpIa@SQd9%|i9F#4ne&aK}I!7Aoa1amVkGD}~(6v9qz?z`#87W7p3_g?28LAGEX_Bd(nt2*ZJc7OV;%s5~Z+#`^A%-?>3cuf3EEx;xV3pVgN0&3;iF&IiwJd4b5Qp1FBvWTcFesL1w+zY~hQ3+h_`V`6~m$!dG(f1!+p{9e>_)IFv-{YY6uuEgs6OOoc(+i+`@{4OdaVS%IfSrzx-+_4ER-zwMySkb{yH>CQIB?7e<WT{8n*J+9UjxPa<RSfz1)W2A4vGE~wo)V?J_8fJPz#skhQhmO=ttw#N%hzNV#1fEg{GFMsO@Vp-OmltfSyQ^QO5$oPUnGnpaenx#TY-(WlU&tLM}o_o9O+OEG+N;Khk}ztYn9^@mKxZ6$ZC>%M}u1EcwO0js-~WRx_{?4lAI-}f^b~z|8zqFpPrZq(qb7-g<nyj6LJ*y3y7V3YxvzE0&!K96?Yv3oXu445NSZ~XyB_h$zz^`|J5iWo{ywmt+lcW<>C3*Ka?ySvAonUp~KEi8Hq=$y9V$P++u|3t#1soBM?Ee)}I{%0vm3oKzc*oXbcaf&!G?&g6pPgupLq0di0{urx^Xllaa|psreMAy})!ai`jH-B<VQcKA_lpn=sq6$OB{O*^LB!$O?8!AADQXbSmQ!{ZmL7N)zuyHuD^`o%1I2SJL+(zK4oy<%bcP0*V0EvXB%Iz+b<e*kG#Rq4h;<b2{Jj|IlZCVsR<wjM*m*s&_przgq@tTI3Rc$P>KRi+VRvY0KqQ#%WsrRCk?3fmIkcRMYc;k5&^1i8N8hWXEIOQ?Eg@Fe=wLTfsu{;%o$wPhTVi*06{RjbRTw)`9MLnn|#m6I^n9b!KXV0yXfNN5?Cg(D!2pLdnPBtC;Dat_j+Uk!xfrURzLQ2=#($l9`#+qQjT*F#lLuswW#C2YS9^wm)QGxDI>{{+m?2`X3mn`ha9>LuDDl1!#-?@|OTCzwFaB#`h+ZI!W;iti$?qNDgecXEa0a=&H_}MMis`{X-V))*s`DTJE%$+xjC&)gYc)jh+LvJXO9U`=0xeL7|M#J<%?DFg!L;k^zBOj(Ly+f|keP-^so<JABB}xHudnMcsDJ41Gjc{fEWX65_f2uHQ=-0F9A6Oq=COpCxQ6Mn(;!qgJ|;##|X4M4Ji&H%?u)jY6GWN(*{B%jH{v`FAC};YFU%2%(Br@Tc#yZCGIgKj<0*zqwt&DuGsS))i$7(3J9V`!X=$>u3w8D!ur!2q8kDL1k>hTM{K_4E~tdcAg0FeAt2lb`%v$Em$B_p;9~bMhoQ3&WSI$3{8uvJ0bA*@gj_wH7fx=)-7s!0yi74f#~_JR|SnZ8|c!4E^3{k^PqbY;fyZ*RK4qTl;x`ohTW6eTocVEKODiu7=A%-r2__?C<t1y(d_i>rKTH3cgU^^&GR3*oVmO%fi*H$&LRTu5nfV;E%E4aV#u(O!0mw9QcGRZV{r)T%EpE@vgHS?EJ!R%nb-6Gsb(!>Q_CP8Ca<S>Giw<t_82DF+OV)gLp(voPbFRT6H*Xa{-PR<K0c=V5pxF%W4fqWY$E|dnUWe{_;0Ewrm#9=E`FJlL)xt0c>FfzPq;-QuK_C{Z*&whrM+&}Ilz=p^KGiGU^9nN!Zmrt`avL^M!`;$ay%IO4xE`mMA((MDB7)M*0YMu=Hj6yX_D4M(}{GjHf=9}^t=*(5i$7iVWLmJaB2Z5z8<%wm!9GWTNT6w(ead&GnYOh!!xg%D@^yzuAf~AoI@iV6hHPNKN*mq->@TpBfkho4vcL3%Z4aa7{73>e%k$=&wWG2%t%eNTup#u!I6ZTWSta7&*#uEl_*Z74xm@G0@3A!+zeu%+-3cXG#;b;WriP`KT)Ipc3+v3nG1z$&f7>v$xQY{J@S_lwm|3y51NsEyP(8@@&?pZ*ryCxaCORn%bqAsU8%$!&uWt~ADet_9@x{e00tpQf1m%@lzA(i+5B!Od;FtgN%KxXEDyd~fXMAJZc8d^0V`^XHdc4!Hi(21ZCctuPZyC=v%Zs&7hE_mmHC;2DvEI`r+1ATkxL;1;IQmzH(?uCQvD3yW@(W@_O*kA8kv9v**lt{^5{r+A=U|liz2`uN(l{SaElOa)}V5vu!(pqquq<TU`w<|Iu?eB@`BKL(VMU@)CVan_g~WnWkFA(T`8XFS?|Vz(@TWj$%LH@U~P-M5e*fHbe2P5ypaUE2#wHU@j38BjZd0lvVA}FQ1JAEyxxtAr=w%rB1EU57ii*346cud(ezRS`~eHoQlGmnOeqZ+)7@8;NwvFv25dhmv0|kD39V|@_i+<H3edC*Fg(n^g_59W!X>OJHeWLsQ`KGk(4eh<kQ3LHt@x?D=hR~nfV`AU#V3hj(=h`H-Sz=58U+E{fhXPe?tZQz00knqLG}LO9sW!|%UPrQ+<8aXvV|wmC*MWyf9w%Fm3$=@ir_8(6%x|$(7V7DT$M^zBX0&Ep(=xu5QTI$Kc~R(DWM;N@KRC{r^aWsvoL~^IMWosSwKN6X$vEkaz#3MnyA|MX+m8MOH`Po`d_0+`<Y1$$n7T$XDW{U8`0b2Q`D*dxL0CnhRf@bCgHXEnu2ixFyIP^b*&kh+4>K$X_s|IkD*>y8Yw-Bmq3$|A!=gnoVNU&fMO*@A$GQYT`daYznjMz2($8n2kWk<@l(8$-=Lq`Lb}wIO!W13-mvUT?={$~Ytf`;`DK@+cxaAYeE-4!4V-Gk7>2et+PK-!^^}S@s!2c=``Bm)TLix~GdRl>wAct4A@26_Ah}DCOqijymwAO8$?OmvK|smZi(lnk!qOF$S?VW@=6@Ab)$cBk`I3~8Voa<Yl!=Pd9B+*u_8L=Xc)$>+D?XUkVyg}v_BwCxv~1E2a;U<S*8`sk*KZup$kwU13qx=0a=3yA5IZQ>&P^sqZ$R^SRCYbF`^&*1B$9&)(poosG$bN7ScNp%xY_Q6!y0rCR(Ta~AWTDe;$b0;NZ@1M)}2LUqqb-!4J+k_SHtA-z^(<cbG->-S!^cjGIzMJurqxnUNPK@qip#Cou7Oa_C6DQ;iwM_04oa03gj-Y?cRRU_XQE{d+Hm#1d&zbu>?4xzU#dMa8QE8y5w;l5<%K+y8=7>&Ch+`#YFdIzMAY20$)O)ORf!bkR~x*@#Cao(N02ffz@A7E&%(JzAnKxyK~RvIPVE(&}Q!={D%Jq2QP}T$^!qC07?{`y`+eqzzR3Xg#DfwM!<)bi4l6>yKUf;l2=hbc;&)TW8p6PD!65UaFUiR7|>0DAG;Z^135`Hg7(9ZOhT}TxFL!p&_Qn6%#^#}L(B==1|tV8ylpTQdYX~1^HD2`;%cwrC5H13wZxK93*?Z}e9-XYu)E=W$@q%kGI#>aEyvCI(tt@!-V$Sj+|NTd;00s_R9){zGW<hPQ=SAtKux`3r)h~y5^D`y)j<+@4>lI%OysF2)G`saT?I47<*ctoWn}M6;RVMMK=l^|R=S{_Ol%n|U|i>F2=A!qhYvraGs(S!v^AVP`K5)wh#$UrN3*{XZbW|0+5VBdm`VHkEeh0f#~S89D}5!ukVp|$)TDnx&m#bDA%2?09>Wbm(0D{L;{3sc1bOB(Gzhe*ay1vFcE<P@!3J>uN-|C8%Rf$5TsN(LI?`Civ@!iIMx0F1S`cAqB*>bi_9QOItApHO@m#U2{*36q8w2x#KFt^R)lSCWhy_$GZVoT?D*=ByWW>p}3<uUE(9SN`nAk?6fO+~rbs+!&2LR)}Sswm*=vdNlx$;Hnj0{sH9nk~2qgfO1$SU5=_`qj9$T>7iys(eKJ4+vr!Sw3D1@oXqF8Ys7zF$2*V`b-g6A&O}0|D7+10aM-`I<yHRWU6eEP{9c`p*0o`Am;~Drt1-aK*6TbFzO#ZAeIVa`OecI?jxHBmB2c+l@Z#2lWd(IEoJn!ZH=k%31OohviHO{m_TBz5L#B6yS<yxH0&z#*VC(wOa3a7}x~r4bZu_IK(G!JuVpABPaQBdJGFNW^@kJM@xTl-ir9<LDc&VSt+tyxzK!D8_g4qB8-))H7|A6s=r!%4r0LpY%MfC%T(;cnM9UWjv{rw3Irf!S~`be*2RpH;!M(}`MFqwRRl>M{X5{P6vY_utZrT)u!VdKiPS4{f3)&`LTRrQ7^zY|OeI_pl6#9&9K;>cIW&y4a7eh&7XakY$`Nv|u)=FOVA+RmOnD&M3U=^3^vW+I2ytJdQZhpF<gS&|tw;NqCgj_Q1j&>r9J9b~IYj%GJ2g&AkqD6#r<=Oo!S6?$LVx-VvD`XGc7W^EYENFM<24p7$)H(S9bFI9rYWdh$^0VNb1U1@Be0L#20;)AqM?|GWDSj%7ZZmKcbu32)E~{*Q@$5`z}|F{AMpuhP=(GS&83eB*;3A9;ZbF`xUqZ-u3ij4e4OKQllL47q#y(!%<$sP`Cukwa9aJhE7)rOMUY@xoV3tO4NlDjOOclZ>rP&tr5km9ua?h;J}QR~{1w9Hwl{L|P$>$Y;|)zwzb@T$K!B_=M(IoCt?uWVNa4oD3uW8H5YmtwD*#XSLTWZ;yTw|`2f*eto+JGR4T)D}o#O_Am1H2Mm9riQV4~VcDZOCQf^a&dksR+BkxYqAlsc!!NQN51Whb|Q5`rF)bqiI1TQUu|UZf^Tj2t#mtqIpMFDymHn`X@z8DQJE2FJFO7vg@_bmWDQ`BpJfbn>OfW(2D=ZL2^O_(8uWa-GDS*jK=i1Frq2LJ~<31SvxO`ik!sYFIajH}Pp2hf%;F@a(9^r5;LIPv}nxjyY#qe8<Kc>EsSVmfwmc&zqy;W>S;G(~`4*e8+t27W#seuuotrX}rw;Q6v%v{{cL`7mhgm*!=dWsX}F2BV;<IxWlmm&L{ZyxYaU%jH3902+9kxAGX+$^B$sGI*{*WI)gGOR=OI=fmCCp`7DnVA0>Y(AlOd|(_4oo2i@tK)?r~%r~#nUbkC#bhIrs0vKYkj2HE!!l+*}g%b{bRcm({K`~xeYcr%`Fd9D=Mvgny^7J*w!_)87I*C|6fis3I*a8(Dk$}%=q$16sCRZ$6uSW=9fgigWXA?+F2COFHv5Q$Uo)Mv0PM&(T%MDw`5y?PFPB9sFJ;W*NdAbAt>2dOi-h2WH4S_CAAuUdJmCPQ{S#9OjMimEdgxQd&O-eP83AC%B?N62i^FMLQEzi;kJ^ZuXk8+NX`07;oQK2r%OCKHEKYQwOpufU*Q$wBm*OYzHySP6XBtVmKF)Vi7?zKeA(dYItaphF4yt=g+M=TCMbFtbHSxQgb$t{aa)h$j$e*5~v>FVHaTjw9eGtQkF_Royqt;0yV#!e3N2#>BAKYn@I?7nnCj&YIY}e2Uq3v1MoEGwQqqlyJgG$BnGC+MM><c(&>=hF@AptV8_`@Qhp@KN#XvxTj}i1fS_Njjp!A9y>B+lJi3nITgRoi&g`97X~(%0-M!iJ;R)X$AlDfl|-}WbX2wP7oxmIQ^m}6`K`QRNi+6_NN8>s=yb_bPRBygAW2ZrH<&D~g$e5%8)I}>wWF+2AX^gSCUv!4VgO5H5D4PIP9TAA;&)y;^hrqlhJrrgX3p~+&RiMGum#Q-=W@w^n@wH+I9cmo%Za4PRLWSWHCuPU=s#t5cSXS_$po3mA)YqDnc48x8y->EHa6t)WGy=REMN;hV6pn9iPaZcr4!n+h*#AzDF>2wui+4Xc;MNN9<$+0z;V6z=>}v2K?kOFt^7qf%l;10><E4xJ}A&Fjy15?{E!DAbcQRUf+&ZhKg9eAYvGferrAob53Wf)&D`Cgs5fdJ+$!XL9KlX3pm$6;`XDpOTQv{Udd6<7i8y{yf6rg{t%-szh4*JO(Q5Nd&EC&cEi~d}^UU5RuD9mEU}o3(8lWs$FZE&aO(vy9KnsT((Xaxi)#XULsR;B!;4Z&DL9;D8p@xnR09;Fc_h}tmHX_e7YEH*G9gVG=fg+k*M~cCyWnexb6wYXf;fOSiCng72>Zzphh<*7KXoPH|TWW+r;89YzmO5DoJ&ZBbsP?I+zU&l2I7+TI-IM}FmYNo4(I?FCADG~o9Gi|yj@njRJaDbBL0omaW~Xd|Fe+~JXwRg~9N8J{U{W8*1fH@Cf;es!^qHA~64V<GcD=<G4GBw2@HA+?8!}WEYlk2?*rQ*7M^B4b9Qpo5NGaJRcNzAu$_qn+c^$A^5X8Q4_v)+x26N=HpPp3fr3G^Vtj4~H3t^0ZCuF@<No`rIGJ&Seqx3_J-XH|-J-P=jwo|4XunGfY;}@k1Fx+-6o}yDg7d`TboD_vK)m_iBc+(Xa0Yfcp3ApTZesG*&2HxE4*BR9(+}d5l*i&CR__ta=^AS*WMEPm08jwqXTFg*fF~k*ffy+2wkpMD(u%WqiKx(qXa!-sckYCNbX_Zj6A~$}4pew90{u-iz!>XHszrxfB`2T)yY(o;Y#8*&0qsX9uvhf_AfOjPa8?E|+?0W(fj|&a=)ENCH^;bC8%sL$Ex3kxD6tepvh4;4GwD}4PRKDXTYuJ?xdMkh-eAuw{ny?{bgnJQ8330X7d~wa~B?;1A{lT-nC|QF3vRC&^s=fGvU`Uj`PJ2b}`^l5$F)h#DUddN`MM3nURmR<4Phm4Ap|QJiFrjAe6K{tt!lAa~+s;@A%$EMIyBB6zI##|WB(!n$=y*P{4nq?`mY8xK5=Uq9B)=3%^{yd0w6<UfkxjH?1X4N4ym!U_(TMet@>hx2Q*A9HVT)HnJw298?oG%_At7hQma(<xC<PAAJ??t`7%EEuDqNY~haq|zK%jWOntD?l?R?RkAdJ)A!$(H^nf<f5{OxfOV#gK&T`n7<BuH)V8nyAzN6wQDF{Q#f3wBAFO(A9c{BgcxrqY=FiCGCmj13#xmf?U+RIxPP3)Sy@tZ3vnVI#GVOS$w15rb(c;^%`QV~J%q?@bUCNsf^p@kGBcSw<yKNbuu_9oS2v3K$w!7pvQv^jsD<(?RvDCpZI69CEsT^SS1}^I4nE)5H2<T#RwH+q`Ol(?#dg&6`XYiTKn*HfxiTEmina&{E$3K5AgVvro|b+Bdzp<+y-B1m?`2&|G!{12+lm^#*Z9tb7cUHi@a!OHBpTpSwRq&nG>2*<eB|<+=sfHN}!_3fOU4`n&|W52X^O=k9tF9V>M7&V$xrfZ@PTp|=M=9BgC?gM@h||30kN#&tN516f7fSE^de=dnnTrC&3U)&KOzmQye@#Y#Gl_Nx5~wdlM(2*s)}AVp9JnvLi6;*)0b=%tGFY47ZYql<(8*1vrX4wBEt^J$0B&P0ZHiYKIZEf{GRRBpzj=<JesqEND^Y+(|62$q;6H8lOb9)T(6Ek%fEvUpJs$o-9VHB&ERpBj4*^<PP$0dDva9Me@-KQ2iu)rGZ$qL*2+``5r9gcq{dGB*PN)U#K13kMrw12O8yeF9m(5m4F@i?eJIpn~8b_d+0uIrWl;7OBEu6PFUYA@%Pl0n6uwab$VK+ZyvVrF;Z4WN2l^uFZ8c6B)-CQT<10US6}bUow)xbOl(Je#j`UW^jZ9p1H*LIDl$pZStg5>uzZzGfH#^orpFq4nE|qVhw8lbJwUA6AkCVug+pTiabpz1f&o0o0W`cE>kDIP{f8o&<iZ7>HbdwsYmbvtSEOHffOCpC*(_ED5st!*snD`|FSI5ud%Cgwx&mEMV|tGueWoV!04aFZqiJ@o~rMMbBTYz^c2z+Besio=7GK+pH4A=w5PiKZx5InoWVKHSE^@0Id9<TP+$QPoE17!-6PwE&N@^G9$tB{y>T^Lo`VB?^<KQ-e_2FYg4=bt+h2-wCYlog_GzxcL4<cakE&MP#T&8&#=FWsMxc0kg{OOBeiO_3TwW=DlBL{!?yM{1!Qw?!Bz))2f@%$;6gHOs90@=nkvDYvvC-wjA{Vd~J<w7zGG6g%ejyiD{{N0ZI;CjA$hJ}Sneuhy3d$=oujrssVNk_o<bsOiM57CaH_>2JOK|o+8T7?g0pBXkL+u6EKj|(STTPH8+ciE)v-2~Y=!-BrqjrqQCtXh?KK(!I#=HDy`FT>KQ%*e?HwNY-KA(<%t(ebVK4DXN#ZS&aA2hWi+%TM+S3ohLi9+KDsuDz%8S>j&6Mv@|-HBX(@Q0w_$5KUs_`u~`F3ezh(z1OD>Tn<yA!9;l9h3OtvJ8Z*Y+*)ovEH?B<ftHV1aP}r0NCJ|3p6X5$fmxM=7=GCVr-Akfq11hz7te3X~C7=+95!Kr=)Pt8j}Q1K24M0vEGoh5t-mYz1)#hzoe+HeAvw*D(&}rW|bo_yk|o<)T6{Z|4ffb8b+S}Czgz(o5js;iq!GSF^kD2Gs)>*YfhLD@JrnUK)*&MC(TMsLWmDuC_sHXTzs+(v*Wk?&+>2Mmket2bB}U6iq(m4e`9Rv$-ha;vLLkxc(%Yjo6&{QhAdf?=S6#w6b~OP+w|dv=t4Zum%6p}M!#(vSncoY_AbEqrp4(&mCcESrYRBF!h8;t%1t(tuN3kEy-dGe@44I#-ovQNQD1@ENzVEZQj(tKk!XY^9#lFcQ%)c%)~>G!`G|=sIm?;7Dk<5iGCxLm&ph&5-MvF(kILJ1xP>W!&X)ajPkl*@9!s1}>5!59JwIJOA51PU(9h96o^9!XxN!1~>a9l(RaZR8S&3!eJ09$zUOCeb7k_+po?mzwY4*e=Sq7%p`n+M+$@^z6uHghv1oZRV4=lkX{9Nj2x`~%15QyZ$4X!~||A25AuWw#g&$}^9_iLI;I^jvgP?3WcfDyrq=H@bsLxbj@CA-mz_>?K$VAzB$1-1jhZqu52K6qQG^o`I+%3r0%>Qt@|w690%l`ocj8(1M3WUq}ePl+UntL+epickYY#TF8c|CZzaTu7-ZO=rOdzj^%5fLX@{j1G|WF?n=*`>GZTVa!w_fA;s)j2vM!ud@|5=`N(q!9PEm)lVa34`~1NBi=d#w(kll1cQZBP-y)h!;V3&s`@tvcKr4~>)g;%$NQJ}_7LmceCC%Qd$>aPRh(p#Wl&|ENcRqn4my*HhcLKym{0vkDln*<)NtHitX4L33}g#1vSd?rFS#VC&cb3iDezkbIdXG>KGw*3DY97L*9<n#+>`z#8sh)(@m!#=G&qpu469uv-yP)0Ckp1vnf8KKv<fdrmR!L5Crm)fN*B;-qDoIYN#lt_x_tax5P^mNPFCqKH5+-qL&=%k1S!I$*<Y*%XE)r=;Z=-K|D*Dk&@ZKbZQ~ESbG&4OffV?cQRyY;4cEx-49eib!08_r!i2=huxSX`=%laiASbF{xt7ur*sCm+$3-bEB~WkwOKHq58gIInSmEy!8K~M2rfwF~UdlaEd+BOTm>+#m9S%r9UG;l#fv5wjh7j0(b*QlfHLAO+R7>X@K%sS8io)$iA~Z%UGL)DeT5VGcN|AM0_yGJ%3R{}5fyiO8e6Ih1u)AtO4}a_>GOV~W91oJwId&Ad+(Efiazy1zpic&IG~}i7K#Y=@p`V>y{tA9zWgFVpi@yaQckXK1gBv6twRxvU$v&p<bz~8oSbtj(B#*-XeTb)|_5-9iVfz+X09HnpzIi)vEYK|$m(#XhM;O7U2aav<WDw?v!U`W;6!4FY2zUo}y6k0FAV2ms8Ex0@QPR>ta-(LkM>e8wSdVE!-W4eP3>iFRM8yTX9y}R!@<r$SX_%4fbS~Bo@p&jiAgs;9e*NPU)*3LW4`nrG0{r{4pXt3vbggm4_PdgpkwgINjZ6xeA{HMKUyKYjSu!=H4$d9k+W1|i)|?DmNosoJo=>wrb@|!yiONpQ&)NnDW`DJD<n}2f$NX-fcH5$k4Yyv$G=(HK_;x9xBD+P1C=q@azYhFLBF^Bq!MDvX6SWS8mT>8KU~)+hTbMk$;&pvjb%$fsE9EH+K7Zl3&-K7h3UA#^ePNHh(TzLx_3w+`nX#{udt@yDSbD|M_ki&0NfQK%u7zkc*<*u9kFQsZ>xpdCtV4T+#>4-{l*095z_m~O$4cjePcYYH7w)4GSUA}x&BAb`8x(kv0Xj<%%!L8OPf&m^;CLUgBPf{Ht%A<32x<LJ@AQwUKrClbdj>A&wREQGOn3}i-k@~@&A?C%e9L{#6Tis~47uzw0xmz>0$IJt0KiWX2}V+z$5T2ECJaI1@|+nDYq|fs^_GZEf9|A(W-_Y=-8d84N^nOCB+_N4s{ltnB?BN{YJ^!V3RwA0X{%}1NAD@5+924|>(6ev_Tb6Av(1J6z_RIK_)!+&*QON9@h<{_**+-v7bNspN9d}+#h8JB&pZ=X!#54|I@ovo9*8pSrpO0Af0ziT7;B=#LfVMzugF1UI1O}7cVZtp$o~b3{_YP!88i350qCs6GJTX}d`YI%rzdUB@tg$NSYU&mwX^@>1?I*f*&2iPCZG^c<{tz9oZ;d;GOgw>{{>*$aF{Lyw8R|*MbF(lcCZh)B}6EsLG(tjo1w*)Ttn{;me=w?3TH?gpmt%&C9_Xp1<#7>g3%!GIW<r1s?*_7R4H`!vX)?OlQ42aCwvuVz6INaj3PJ|j&q~~`5_22KZlEfF|_yIv*TRSBcN+xW-lKuep()8(Iirdq=nD!fc@dRo-6*S6qHEGWEm>v#@}Q;bOs6b6aQD_SlRL*E&h9bR?S_-xWs(_zONMURlfXc6$dD+&9LGFdcEE!wG9{3$t|-Y>se5=N=!;5hd=6d#Y{x;-zZea%<WsrEcF+0JtSy2*D7%^v`=QyMG@bNqC-JN+#a50pLkItG4taeivI19L=@ROf1*d8Fjtg!6G4_yIN%`i7QNOCjlO9=qXL!es_!X1hQn;vAKVF+RqTtg0vq3bTgR#*`xk#Fy7*>qOG(#CAWra%gdS;j%tb>~4_4Hv>%ftd*UrGclT_g1nL4Gt^$-j+4Lt~h?m+4UVxsrAv5E#0pPf`$?i#nKJ8}mNf@|}PCsJI6a%h_5fTZHmY-18Ds4>db7<Y=04&>HiG;tn^0P{Kw{qoD)R2ZcyswfD{)^JQLtr2lMotQ;|{B6jMXaIyIkPi4572JB463quN_S^ZJ_n<tlnm=T#zusR(e!lY<8%`j41V6xq{q_9Ej>R`gNO~)E8v0lvb5<nriD@lc%e5ZUOTF@=meP1~l6}zdpocV|>`KiI$0NBOL8}!G`p%NDt%Y7)24UcrgXR)vBz#T&>~`H{r&?D`A(>>T*2J);nvF9VA;i_P-T!F+gQi>Q_PYZcYTku$+U4^<IFMKdmGD8UZRYm;pPwQQ7TKata<P4-&wH2Zc>?NrN*Rwe0n}4cnk7W}CCA2jy$0dSoC)Q4K5*13{@EmT%p4h<TVnz0zADb+?&(^t5bt?(LHMs496jCeF0+;;&B7@_*~;MdT$5Q02r<t@rZ`+S;TW`#Om$0<afyD(j8ae6H{;g4Z(8M+ZsKy!#Ge--L5#yrJ9huHKggyzk56UsH>U>aee_Z_^3PE=pV<8M_|Em^Ia>xK>a?%P%cQhcW<Wl%it3fH;499q2SZw3a>CrUIn01`_2GoE_+_WnaNcdgP`tMQoz?mYl8gv3T@k@b_yvrMU})2YbG9%Hev;k&?eA41^HU&AbP{EmlLQqpNS5Y1szjy^EdMEOtc}&`wz0X@#1QXlqdHC$V(ziESCN8o4evwM1gXSappjtp9rCpD0#cab%I`bhvg^R!I71Ml^}MK{ImrZqg|3S0Xuu0TSpudPoV=XFGb^qes~91(O4DycEo)EEGtPEOeu(W0mqK2YZD6}0afCLM-|z!j4cs9#bCjrZO(G74I<*V!N>V}{8ANl7qEdW;nO#9^T3!C*^@Qo!Iu&TuY7E5HMJ&mJN5jEW){A<A4uVhOy_~`m>-9ZBBgvqkcC%4;9zjwa1M`v@{FJIh;0m~|)t58$eVh=`45Kl&L?3pD_%Xbe94D8_25EK^^0hg2J2gf*4t4OgTx{IX-M4FgAf~F=4C2x8?#`79C=S-_OE^p1KH)F->I5!3^_ae^FzgV>8${cpV~Qv$u2%SxzMuhuDn?dhY5XN<So}|=WSlN?kI3(nYO^;Gy_l?Bu|P$d2mUNZY$9Q_iXBMLww`H)n|HVW=IT*o(m;1$$38MuW{)*Rx8A7|;~$zh(pDw^ZqC$|wFL$MHHy)C$)Z{^@c@e5to*OA+&YjbOGuTC<V7hoE@xbu^vDgRjsQBT=tN6ryn0Gp96|iGN_U%Z0&MF)k&~q@p~^O@6~}01%L{~}L)AF5_ua3@7PJO(X$ZhT!ng*a-?s*08d=bRF!1f0Hb<nOl{vg9B<A3d?E7QuZ>HBksvq?<C2{sI?nTd?96Desm^Kgwe1^uc>k~R+IlW8bq@oM4cVU%&TK*ya&W<wW@ntXlc^c3@6C-DDLJ+{`5N17p?UQpu-&4Zx>!eu5E=M&PBBOw0NgD<7@E%M=peL$eRly7=vOhPBOPJa(AOgDDh|$&<PNC@fq;}Nv^%sGnlv!cs0&x*jrN%;-V`oNi%1rVb^@x$gr1sy-a;2adBwGt<3|3$K$757PBv3d9U*V8A)ti{S!eiS4aw_V6XtoH0EJ_WisG~%MwNW{$Rs>usPH}hUFO2(cZK8Tbk?Y7Aov6(TW?59?BAvBI2iaF~xgxGQ{k<eZ<`N-jOV&2cqnvarSkjWL3^hFB7C08#UFR{rVsMl}<q}Pj5Ni|Wdu}b1h>!UrvqZ5^Q^`4`M3`O}JmXL66`QF6Dexhb4i(=4m1uV~0oNCXSOLQ@v}b@u;}+y-2)VXi(L54NI>8;WGl0T0m0l+dH8;^xXxXh=!MR}z2O2{MTI#xXe|Kg$OV~E>Ilx1JIl3T$ioW>+;NyM3%r5D$4hlVX*}KiQQM<=!G%KtjWQ?zd_<(<%;c~^HYTpEZL?zYrgjN>G;0!r5teG)bRu=v|1^tM|%uQU1-A~r0N`~{-ekdi$ms)7J;;k`}8wzbDKEShr|J(pCrpq0_z3FBmL;K!8FFVmUmCYRu<Bk{PAoC>Bl7aX*E~r5wUy6_Q6PCkd#m*fFaQ$jIGC{FngH8V3lc1}6oasd^@2++3g+^(IW|S4pM;HlYRYw(`9)H@1W(j06i{be`<x1fO|8($;x?s5YmKOH9A+&rLCPB;=#_s*B{pVo8NIiU^0<?yUk;Ni;mZpKcF8l9^>$?7fI{>m~U2Y%xaROhcn>GR2NKxBRA3G1;zPJLBAGOL6vEy^7mY2b*I`$d1MQiBQtI66YL8<phucxR8vyFyye6`_PLn&;$4HvlR;-h8U<rk9<M7I@5?QJ5Khu39`wQQ;9%@(YJ8gdIe1zy1EhlKz$yxSwDdK?=a2K>K2p}K$apSAfSn{^_7X}!a`EsroJpHLHWJ1Q7}<s&9~SfJzm&gnTBA<V=1EZ`Xw(C9j&jf@ON&ZhJ{d*B<gymsckQ9@yeFKzq~fHIxni0;9V(hc>Me2LfvEtJlylj5`zAdcR?WMh&w=RK-8;08*G=rW!Xdo*HE2vM4>5ky@qkIK5z;%)Lm-YhZ`5TEP5{Sjq8`)Uw`9~R)zO9ut%btR)PIv9Y+p|dhJYfw{5O8<>05{o-mEp_MwtrSqkOe(Mu(zx%!M*F3|c4n!W05J3~;mr?;UM0Y$?<qysM;*~1-`@{&>Y=3eq;e_}jT6G9=tF>Yv}4gwBN)NsQaidNxK^AmsqjEMjG+umOB^(d;3`n!SS=wUBotys+x6!`#=s5sh%~cG3lccmvU5rqD>DVs0r8Zoq_H`wN>nYGO2r~u_(!Xr6)ws(VHqsX#_=k}T4kHc<D8{aUfl}EV_lRAo>qM9jI2^4P77c?mgVOs@n2&p<z~2#MuZ0Op%4IK%C|jmOdmK4qP#GoM*L)j$0gHjc;$INhIAK$-WEwX#_BMhmeWXPG?@{oO0brL)ZHJvrfr}qs3R7}5ix~Xc$*O1AsT#V&jhZLrGxzu!-h*?%uB~9q>Z4-V=0(tzwM{VKnq>%IUkIUH5=D)_(x_aCN@oa3#ilY{!ih@Zn4xq?a4G5c>%(7hbX*R&%9kptHoaSrpRNVL_zkQYL4K=*z2?%IW^!z;pmY=MtsoUbSpFG4s&ZBp#phz)g1|Tc6`X26l(Sq#X56X3`Bp1X69AoEy(WzKiY7pjZ~7^zsPy;5(<%QT!)T5Q?F}?sTFp@Z@o2FGkM|qCAijq9n+){lU&U(%<-jH8x1$ax&|3yHtLl*N7#Z%67cKsq=GpN5NIDQclJdQ(9WfW0+GQav1O#LT`3P;X#pKNa96v>8F=p<g%zh(M$Si85EM_5x;l##3&G!On7FoHhcoY?vTCxjtw3mT=k-Zzy5)3rdyW|U$CLq=@GuuIehwUtivPa|aDjyQ^xCS$rXxKc6!UttyAD$C4g9eECV`my(Dqgx3tHhOtQ{!BpK0@irYQB4F@R|BD3~tW4uiwX!>~_+R!SOtXs5t@CD@xe9C@-V=xxQBvgF2-^3oXgM=a@y^xk$_d4jV#f3?^_{xn&|%2n`3b$AJBn$%rzLN=5Y;eK?X@IkE7)M!<g8qD7HtFwxilfmIHD4bl`+(EMBfY}A6lgW|J)03NSip7~AR$7wU8E=#el*sC#4UANf0WczP8%+G8v5!@K218l}g@_8AqQ&hnbTfz-*`;%Lgu4(jWwL$|qiIv?n5hyxCmlBz?eQ%HDHdgN7HSML5;D}Ii`OD_z$bxmR?Z#uu?sH!vyu=%s{_Aa;G(b5PRN7IEfoh|N*7T>skLVqJ+5FMd+e6WhQ?0cO)ASY0Mt$4q3J7Un3n5U+!!hqN~M_Nr@Bfu&T-D&!aMEjri4L(Nfv1MvqK6(IASLKJVxRJOc!3Ip<et7GETNDjN<PZA)@?#eYBEB&VZxI2nawVO1N%&8jdYp(t)!wQOFY>b!j>aO%aVfBb9SAkpscDnS;eydX*>9<FYhWC{M2p!=x76NV?_vtU#R_Ms3KX2p!G|vu@!rrl}l=g76dc&!*vkVEr5dbLlk28Sgj8Y6?#oAHfvkJ|RCwJv&91Iic4J*ylkc>4aS(cg-I42kocieo}v}N{7B$Xr)W=IRglj7600};f;w>&$*>SQv%!19^BrVXoI9w6u~%q&VwKTEdw~Q!`B&%=LxQZ0S)ON9mJxKXau8%7PAopCcfEjE8mPkR<^bYcp`d_f^@}c`P(tn-UNAfAMeaex?S$}QjMJQPOjlyv*Th0gcFO_!juS5Y3RwJuLhQ0OYktxx@}F*KC;%F9R5e**zl)<Y4hYt__ryofgm77El@7&{wr2VyT=iiQw?-ReFpnun@ONqX=<*(&y9U-qOEvz$NbahCRV~eq{9v@tZzLb7ybW1;_5ESkDlPM$p+-Ju&7_H0@2Dv4&&-Uz=b`YoQ6OWytl_V22ZgitbjTI12|(n7*L#d`vi)e^Id^rtB7d62?V$Ewe^_~@UN6Po`d~>#qRFLz-pHA!jwd&@CZ{!508{HLT?HaId_@@FgI~e5$Fqx;Mq}vU1&jZ4^o#xliQIg`<>AAItJG8%?A{fY>1`DU{`Cl50nL?{WJL39dq_Go|0c!tx_);JQ{y2D(Uw48mg|bXEECYvWCQcpRZP$iDUfGA#4>#mQurKDS6n+M@@ky4$JiIxz@UtlQV}WN80mRAQw!bLx6rVZP5G<C%R1KgJZIv)PSqJ01vzfx`Wh?KGCT{==`|}(DDrsQo)+2R^X5K@!Gz^)<pAX+x>XxyKK4iCgf81+%~AkBawYW!9RU$&M{phJ8Xi~d}dxKcXob&W5fV+-PP{+@|gc0!C=BWDd+&#u-a~vHv4JMnJe5RdFqD@`-j``p*mO~B(BX(n^0IZ-bC-j6E*1tUM`*+d?eY#J++rS=&eISf5Kld)X;SjS*ff?Ae!=dK#pgSsv$n$^;MG^I91!^_B|-btgtpn=UlbMRRK3l92HgE!Bk`rP8%n#z|0&GQfTzvzKiQki!z4=28%h@XMo6vR`GT!z9fBg1d#)a*cNB}xdRPGy}l+}2*O^UYX+H$P_y*HlDYF%0+<z$GX*hr_`e#9x5mejt1{Oeli^@cq<j#kM^gxlpp$Q5n$#k}3v(*cXsQBFe<u9w!lR3s5{TAg##7j*+$o{+wF=MFqL$w5u0^ZlrYWE=V6OwHGtLp@QJL7hr~aDn7r-SzvZ)`C7Xp#7HadvpTF#_pCiNgtWIIpkC7Rg@Od9j25q*~2GyG=F{~`*Xq+#H+fH6&_;_!Qay=G-${_+6q2tq`$LqKM;RwxKsZNmK>^<F<x*pvL|bzL93Jtr@lh#vQJ!VHWi<C?+6_5!=}*xjOja9d3;&@QOxnBb8eJ`Jm-GzNi&;z~V6Zp~r|9+b}wj1_FSXzcyI5#k0~{!{E9oQz=w8{S&`h{-%3IfZzr$bs!KOyZX`zYOQl=~6EFw9Dlysf`e@q>78KMgXRr97CFv9cpn_IA8^g<Te0tB+Dr`EJKSHx-ZE$Iq5%Ag^YN{Symeku=E$J6EDJ}HFdZ>kytN~kIPripnv*48&6}j@t<SK=(af`^@(d_Nb<DJ@TXP?ahL(|(-jL#Kmm~WXcK3hwE4?RB8NtaewlxyB*%OI?Q#qZUfRSf4C++~dY%~?2>V__jXQG~z@v7*Y=lmr4P%i)rOD1T;E2a4l#`?j|0GMXS)FY1r5-J-?HXDN>V&Vo2Db^Lcb+(6Kn^TAr(2R41-pi;b;6M<tl@rlc}O~>bz&ojqZ=IvW`y9rDJxF955EbpE`tI~|DLI9ium4?+ENcLab#?tK^qSOA7(NMmJ<CUbY@scOW=&+V~<PmDvHy8XveSzhmz}l{5x_<tAW0VPE6*{hc!%?SM}rFvd;}-Ek2iOTsENojW+-mCd=8K!GX@p*55j*N}p%O2KtPctPRrja3$~KsSu&48i;5AUk%|g4Td{PGmktv4LWF76OX!Gh>Y>GYUT~bMfCsoFV@f6bsK@*8jC5*E`o-w;5#uB!DSYaooeeQ%Pi~J7=XJwj(DO3c^(a$XXR>PmLv`MfA`E&RuJTy0oXkt>f{|rF&czh)l5c(5j;auS$n|BVAG<^z%YXuQ8O?ZP$R2<HMXEa2%zrmcl&CGtZ?fWMOCqkH)On9x9@PhfntZ#hw&FoeTRi0AD+bsI~iA`Y<RRkGP{5Q>mv_()#&@(=h*OdkE0s&loR1kGsB26n<4^K{ce!bBzvlIEapa@{kgY#hRkL&IZHq(lxq5e%S9w62XYmCz2ibxU5IV8uA#q~iMr1!A6d>Vd%H@|WS2#pnj{8H7ku2i_wCbNE*tO>)wxvQ(EduVu}1_>#63J)k{jks>Zv%oHgbQF^q!j#3p?#gtnq~q@9oiHNw%BlHRazM_3G?=xdtOS37+i=Y0c4lgyFI=03}F{oc+i-JNO%#TbXWPmQ+cJ<WNl0rG*eBK5%9(7<=(04uFv~+YLc?j6L$8KLP_#Mt(VjBw=KbE0~m&fQ9p%fa@z@U&!kRhu8g&P53=#;7~N-f1~6-BUi%gVrf2l>Ir&FTf}3?v0ZR_4$iRFzZtGZ)3t^$Co>OMS#Mv_sd7<LmneE}Pgy8hFD@XDGnQ$Fh&-_|(#*p*ja>zOxy@`N*+-8hev~N^dgz$dNz(+edf%6;iJ*m*mI?3)J|1Dn67?~z&v(QdzL{4vDcWczSUan{{Y5;ruMPjpURw?>r2!8M@G}6gC^Hio8IV$PLd2EZQ1c&6#0oY0_6pa5PQ1P%xnOAxkNtx<5lg_}P{e7n>VE?!5+}IH)^0D{3}}&H8eUaiuMk*x;sn3>UBp}G^d;o{YMXuj_Ly|j=KGYmfm{$>4c>D%Ks_|ag~eX5z4C!Xd4HS_RL;|%WQ}TQIUwIU(E(85|HUZ{*<G;+yD{$OsRcS%7{~mknNnEbGPq^?Ng`Q{x~s^8Y}g$%=z2BKSamTToEeb&=twX@QU=7%UA=Tn?-i=bD=4jeQUYAfp`CJoJI}xo3LO-nd!8`K%fkCY^R~KVqq0*mLCG@ylWxbkV2fIv@>(d9f4*s7*H>m{ZbBZ)>?2L2<4!BTTPLP?O7_Qeqnm!HdC1a%#q05qeO>IHZiz$EjUfjz+p7fOo^+C%wOH8_#==>o7<m577`I}U_mez|qoBLKf+J?Mrq+WAA@V^yK-cIkAQS0-mPry1&q2<C4o3E=1aT{ojS_DF@rb}zlZ?eg+dQ<p7QxmUasyZ5mpYK5yjmy32QEu?MxWK@&6_6mUasG{c^X_LoEa#f0AM2&kWioa#4+u5hMZQoqs{qu2pbsvG2d|ym;^bAO=Im4=EA6(8aHguWkk^@;L@tAZIO!X!p;EuIJCVuVo-pE6L~O)sEM81R(n#9P8pH2b-FwuqC29ox9oVvwzjDfneBbYF~F=eGu61N`_m!En`G~_hoTEGf)?B$Yh#>4dTSLB+R<t`K28II!~PQqb$aZ8BfUncHg<H#+Z@?AoJt|$a)MkV&#<*O^UU&9wKs!7{ktYF+&?PuAtPoGUS<1AB2g7Ggo(e*S_~SEqay*qN3)oBzf9nN@-C;53;H%O;r%0OvTK)?^b9z4l_*t33+XiemjNjlaMK7knMlU|j;-D3j0QZrm-t4Hc$1kPa%Ux)wEd{H;Ygrq;2pJP+_4Xox7sO4?dC<(KTjnKLJqffO1x{+N^%uGiu)+|{<hm(6uq~POOUr<uj#m6e0n-ca`$pV!<3H!7%8H)I)Biza!wwkM`1x?z1}`RK12SWo~#;rE_aPhL-3aIPA=o^cuj?d@#D7<FEf6Hecn;GI&X4F&N&+}K{~0Cu+|!Mr;9>}=WE+>`f@SVVhR`fD*d6wb<vFDlFh9{GM2M!WqiiOhs|=JC-2tM&^8l*#6Q!=fugI9F}KE#d+lMh2U|kuv)mxeFv?+p|8AVn_qmAi)xSq&r`!9y&YZ0aqDJ~cdF4}Zo>$740Ku_uoei>(4L2%DH^eyrZ!Vk=xCQCX%#98ReZaNAUROxOj5aQXdT}O;e+>^5*D1muVKwGeDa_Dt1iVpo&~iBdBES2m@n$13t!kSl8O_^<>@HL|R807;rfOmtDkeuHk|5<cp3hKyL1{FJnqmNw#6a$M&rrdlkkwwMkMxzt;1#0iSka9ZVmk-|9zip1^REW%N8cQnD7q_|#9)}Pw1X}fhI~Y`;hAoxFu$JUBo^&&MUZ!5<jP<78qd$%uz?%YXwAEC-P@L=>O}jbH^sz;pUL$HKF{n?Vy_So(*!ipx*3C9=zJoUkEdoiMbVn#ZndFsY8HpY*19|hMa-ChzZgz~3J1n|xD_2$%+@*e(~7ZjC@H^AlAE+gUh4I`{|s{r?(st3y$tqQ*7kyF?0_EQq?0O)v%5d4TPC1<nF-oj{GOw4TDrI40&l-}0&fr&8KlV<Ijmud9td@r@(X5UM4hc`v`_+U5%2^+zJlhly(U81upWRcxmyg!tB#Ndx)X;ib}|ZKm(-!^IZGOe=fK7wXNbjsQX=T2WdDO`Zxt9h_akNKZ&x0_UM}6zw1mXwrG8o8jy{UzvpM3BR%IAhjf$;b?IlWC(M*)<=S&yMb5x~({b!I|sn{=KA5!c~bD8*bRspx*tXEMd=&|-@U(ZOIf30*pTnL~H!(Xjqzum4K2KEY|p^XoyIMszkr}-vB_$4@WwnSZ^4&SFz9bfw(2K=ZS-yp1i;@)*3*g=&Dy^FEi>o2o3C9<tiih}$>2n7<1ViO$iI?eV=Yx5%=BE%@j!Bi4-r*3ut_of6QTu}lFI>>0Mh3*uJfEFN}NEZmgd<elX0wC7_-&F#ZmbI2pxQ7d7C2%+1A)jvbEF<BH7#qi*5!X8N@xi#nCqqo?{x(d_m|My&K7NEKQL)m@Xh;}^u8N+N&|H{d+AMyq=2Fw6NX*n6`)F&`iVW0oyx?A26WL;G4`Yi3Lc8~3Tjx$z1Yry!hvcDs(g4f;(uqj`&6y=w2aysWW`Zb1&sd;7JmmBwORA-bB$vEY@vHJkOiGF|G*49~B~bV&fb5F|T4*+FuH|Gj=SgiV%8aSXN;=_Egnck%JWcE12?;xVy~FOK2I7=V-+f9Aj}gt}1KRm0`1gCHd-L^W^JokjCJ7I;aC<-m;m`Uwv7JF*4rxw`jcaW4`29k~lFW};;Wy1b0PWm;D2(QMVu~B0C%FyAqJ!dq$s@wS&gXOFO0YBUyF|9Sfok#Hz9xI+SV)O`T8KRw%pFss@WY=M*IV3ss{5>UJg|5wEyieG(UX)y`!YkVLV9Kp?ZiP{(74Z2`<mJe^ir+5fcnPj)h<I`pRrgjLKKF#Y(t!?F~xj)nO=bqCiY(nXuSI|FdCXIBImNi=8JI~$nc0Y4-xiCdh#p9vOSO&Hz1acYZ{98o2LS^{~6u>J*H7SheHw{Qe+7D+@L``9y}oUj25Cc5Kzr{m?ihO9r??sbiBw*_|G8<IpGHug3M=#YGBP3?cTtDgW9B#rUm(!5(PzI{3H$=Co52GXI6^@oUgpMHZh|fmsW}O!OhE~E`isPLe)$PnrK}<$*BaSDV-4459C(GAl?6XZFWIpRaZ$`Ts&&9b>$1#>IOvZvOsp%Mn`~L7*+q-h6z+kBp<pAjdoQs`LDarMyqiBy`g|S1hl7++UB;OXv-IGav2n8kQ&ipEGDYq7CtwcEiM{>S*<eI+il2=IF=UtZ*@spm;|$5zY998$Uwba;f97tjA8^evD0&*#8D$m9WCSj|Gi0{MH9P7YbZGiT&k0k>(h}=_Va~0sVRgsx9x!ge5~Ir{u4oXk`uxE3!ai>fmTkGcz~2yJ>y(eo*vY4s&m)Thy{2$U~L)rOZysZ2yD|mjVLk!yO&IPl3|5-J=ha^qy$nuG|9Z^*N=@nBH*eelcrVlGVT&?VkBT;Lv=7&trvI|X;6e|JsG5|%Iu9NRnOI>!sc4?sl0z<$Oy9wCm5rG&^CAZGf8s-MtvX%7c#dv<zPLa{MhA*HsYI1{;i*9s<3pD%fIjBm{!?Q+0q)_r1?ngiCkoOK&GU2WaeY$LlxoD1NVi*d=|75n03O~6xQxMb_pT_fMbNFDOXexG6E$AAi>G|)qqDUM)?Dl+C({N5GVD<qOXAJx&0h)F?B+aSD>>ffa0vG00p`UfYSxBgR+@o0S3040U?t3Bo$nZLM(7xsjniHWc8Zx&X}qulo_~1&~B-0kc=Nv$JX<(pyZO)wb2($L(cn@0r<b1SD!Pm<2l)RuKo#LuuqE0(Oe|`?V-50t+~GI`wjoRcX3A<>c?JgK7Z$jL8bor;0;eT&uDUBTW2hpNrz!{6-;w(%RAnB^<Vr|D}#iKfszYXKOwNmW&myowt>|52h%j1FZPB>yX}LtT+sGnu^T1Nu63w1&+nwoyl@4?lBw_QObUe<XFlhB`3RJ{q;Dw7HqTd%UzNmo%*9#)#zgB9`IpG^c`TUgV;@fsloSHgj)9+?K9k_YkNn}}sn>sYop1I%0*(lQ7isP>fa0*egTv)$-ZND6SxvT0COd)?$!Qe3DkHD5r#h%7pW<&dg&u!g5F6m0s~`4%sCN646vbLfzdHORSph8xz`Vsa6-ippHIdh}6<wWI7C*Ghr@ZNJ6z%-s2hTc2o3$3S_n0sTLBWpgDv^#H4)Ce}X!5YEz0m-0E!KZj1!~k$?n!{|wncB@&FmK6#RyZb+Jd+<n>3JhOWEaEdga&9Ju_D3iMheAM(+3(EmNM;6R%ac$fM#Pvw^S5?C}pl{BAvYnDM{@>yi1TSuf+f`W-}0b>qbA)^k`jNU#{N-D*d5<Am-Q!WhY1GsN?r`MGHrA^Le!%}v&WWw3NCzQdNlD$!o#Tg?!1(!7-9ekn9tu3eLRqL|i1p~y#zx=fx{G+ok;1`vhB1j`cM!cXjI3_eRN>v^nEi!?p|(`J-je{5NTIjGk)XcI9Bs408E^*dn@;(31>LSPcwRm{e=<|DN=^mAQ9_)^9AA>6apq7KgNg9$&KkXP5zxRM|Ek=g*JL*9sUC*UGGB^5+Abp))o?6T|7<X)?_Xe#{8{o|KJ2n1R(GubQPJ}l_POLF4gVy_mk7pF@qLmbKERnU*(CczK#wisIJenB#VAzsws1{z3M2XtMA3_9rqD+?x8ljO-Fj(qk&o-duys*jxoy(oweRy`L7G=~RiZMCu)15&g9qsW5QdXA&_s2pM#)_Zq{B}U3Q#@8xA{iYE@#(U(<Q3+6$JpG@*O&n98i3A<uAUv%TXYq?ESrop>$kQo^eDotg<T<Nyvc+z1H;*Y`e<+RowTgCe!o0Wo3Fke1n4?FrYjDq)^3?$&84Vp?jO_mvpv7+^R7)%P7IJpcA#G2cWd9IWLbXz-X(=;z{_OqL00zubN6luDL&Tv9_sUX*<cgr)Ti^_DZuIuL|I|D^7-^g%5-tL>j*=%_a}7gaiK`A4U%8zaV()YcXgEh8O{MeZgaX2O|JU}(?^yMy|47G|BgY5z?0WS9>1RejX$1s=SSkUWo<JzT^b*=x+@p$ufUNZZP~ectjvGG+IjPGQb_pv(n)J~b7v;ebVJ1u>jQqI*B2k5m<~HWvO*BxX?uI*}u6BKyUG&znC!tu4pQizU(uLOhZ*To*i3(bI*XB}+NDi3jfu>BO0;&=4Ohi6Du4Vke6R{agFatN?=ef;EvZ2_=zQ4^5h4PUPFqKg0GQIRS2V?+be@Q6>_>m4I{8<4#vlB9B!`gOND1sz{y9Wf0&Rcg=p|mBs#97TKw9}eexvNA-8zp{72Vl66T)F#vD)oYIFw%;&t1vfdAft4|BWjIaeax{IA0G*)7*a9TU<;M-uO+P;EQZ^3isyfel-ifutx6Iro;2GSx;+kuq2C;6+-7W%0e=4kPr}AdJ6KOHV1#%ji{wY@Tuyu#UWH87o<PO>1-(x@#cuV0g)SM_#YY?sAfJ3qS3Q(f`AR3vvAQj2AS;mmctqg&y{SbBg;45mS4K0c+iPBdmoE9A`j{JK^QF{Y&aVeOxU;xUYa7-Lqb$S|xGez!|4({bC*o<pfX$2tKYv;FF|v8HP;*Dg$hSH1;cg81+sb50p78Q@0T;ReX$uZ1+!c4biwOm+tPV(h0I0ezYLzC{<v?sX3H0lezb0VN5q&MmmSKgyx_`u%Y2Kk08@(MgTgLQ%qAcj5{3Pvx61#ElwvTm+O5UgZvPJ$*n(y4$(hMA#O*~A!snA``l?Ht~Gw2`XKjNUImWQK7f=&}QD1xrN{l@q|!e5O=3G9R&U34(Ql%WoH>H?0s_~OV;X0f*!TO&qs=gkYglkX!VP99}t1(yRnzvhRjpPFQcT!@JX2mEa?P>L;6OdNFYq-Ej)T^S4x>G|d%K;CZKR1&c8Jx+2%AC@a6!=M3(^?Xccg{H~yH2t%e;%(qKij$=s&kW)c287hRfS)u(F}+5;XDBIIFVTwhCN7?B7Q^C3g1l9F$(ML|(mKf|sB*#l%D@1YC!AkdzDN|`tHaJbbAt2>uNfebL!2SYl3a0Y{!p%6XPMFhB258^ZObMXq-4!#U|Zw{$T`p5?_D0;1+5Y8=c!^OnVEWWQ%By~|4qZ{*<0EAfNBD~QSm}YNlm?SpgJZDrPwD;JD(7y=OQ{9IjI2HQN~z3y|EK~94YET6=S2E)r{ka*1=?g+iLV?^y26Ir5NT)nPlRPXXF2|ZY6@^UC*^Cb}O#wm2hCwBWW;DTZ6#6Gh7pWSIIOEMZ);jyZa-r#keo+X~2GUJ`5bx2JNPE<S!4<zs`>xf;R&wo>O6bqydnZzJI)dhOpZPHV^omEg#ZRq*_laK9ipaI+2{&kHzJQssKhK4d;^-)0~*z=V6GL2Z?~dP)pr`;s~HKB(l)AW!zC#qpV0^dBZw4d-#hgDXWMZJdC{*>*MKZSIE_rXUsv=LrHuPUziR1d6pTAb^!6<m3^+<#rft6j&G}}UDsV|^#)q)<aOwtYbI=WXh5BBLO~<Y7C$w>uB>9Zn5R)41dyJBZz(2qV^B&E_nf&t#+uRgc2V75dwsHGo4Bv@5PwEB-`$vi1mN~Bxyz5X;u}^I0$9TAow&UE8mHwgmZKIEBsGuJRsYthGttFu$B^Vti@y-$2{U9x!`JU_)l%U8VY^VGQpOYlMxX*6I!}cysdhToujeaQVN_mVG|)9R0lcSs#{%s8R3O-hLPaC<F^n4a1?c`ITn2~3`vG-Dh}e9@E?V&IV8QX+N`{gDnza1C`|BrGgzN`eb%Y{H3yZ$73e3<#7_4-%@Tic0)qbuiHzCiV8H&7C)^8}vym45&_xV^Wpvprvx8bS(KV<n00u#-SjpezaxoC3#Mtpjaj>32df0+RAb_Q}q3`=K({5y4lg=ZUs=c0H&+f9ZES{!Ef+?&}Q{1$Y2s5&V#Bu08veuJ1lGiDOR2-Fcls-<civkzUzP-XzT1e_e-u^;Qm_WBV`C@_|k<kWPWhXu-9&N%)!fyZ0l8*H-Q6Rxd6O&0&Ky4&`e&Z^5-weWgx6^)HFMVd%fQk1??d8Z7(hqJ8`mfzQ~P$Kw)w&Z8ZylN{Z{BNUziNo0(>c8!jcq!GR+4%g^D3sdVdg*8_!1C-BCG%uZcO_B7Yd!kb7i<GU&+*2HORZ^y7*8q59DA2qQMoMtjmm4un6piw!N3uF9}t4EYDjCc43~NG%^1G?OmJN+8cEMX{sEtT@+C3cP5K7n*56E;l%N;Jj(i>j8u%zJM(|FC)B*5{ukplczLpTOQ&hR$!?!Ik3#FD{T0k4|4>d4!G#CvVgSM(7@fps7<mSNfky6SeWlFMpXWPr=e&VqB&M?r+0>A>S0y_eIJZP90>Y{U+AKs+dD5m-PA!A1#bFq(UIhG8c%67J+9iaUvrJ`BD^C1*^xD{AXLFY$*c&cfEf}#!ds^&B&HYZiZCXZQF4?Y+PDwgAeV$Kex!eB6%IWaaC$^{JsxVVsfC>khriJzXA$KD&BFB<jN4IL59e&%R;V4X?d@dc?QttuCfIW15W864P0rNRUdstceAGFd=89%=yX@l?Pt3lwt#2oH8rsUV@?voY2x49D(%%()l~Ng+^^!emYdjyYL4u)|VD9+M(@4ZcLW4fyxPK{%hZYzEktQ6R*G0=^^f?<Zl~H&=m<?E)SG13W+h-<>%*SpdcaWZ(~%k}$P@3s?qdpuJ__ffv95J{Fbt4#5aA(709r2V5I5NklaG2~#}41(<!Jw!#!9pU4g-$__*Tf+AN0?w8sJU@DN)H_-$gaYzm{z#_R@5kQE$AP~TW0fx!Mfu$&kn!D~o>p0c#7623*Iu_z}#WPo_OdjQTD}a?&k-P~-;v^MHln~Ly2o*>){0Ria#8KKL`zLXTQOl%UmoS5bB`|vq#wYn5b4z}A?MV#!_jE8p0_dIe_bfa1r?q3~x*v0EtwDDIX<Y0Gev=Y%ueXmLzx|u@g^P?Rp>wzE7iHu3&hj<sGIKzAcJKdr_j9cyzsGR4*v>)M<n#zXI{%xnrIYVC@{97d*7KpecKl?=>D+70xz=FpZV<BM*3l(DzxdAFV)vyl-sHDyfA6J7?)JQ0bmy?S-DBqW5QF>2D8G5b2;;YXQO5Vr8Aix)bCG|6kt4!x$S(h5`zYPZb{AjDXXlU7y~r))QkVAn#RsE>BwNiyG!0dN3<eueO@+l~;4d|a%Jxb2tAfNP9r$5;F)eMEI=w0#tz$kvFpV^+Hj9ksQ{S4V2o8s%RW%(X36m~<m?pNkHyW!A%uu305pn^Tqfm$=9k087kNqbt*<>XiM35{52ND!SXplvWUSr53*BH9S@0`ci5;lwxe2^o5gR;N97aeReKKyPOp+9d3VgGZCi0~g>!WSWTblLyna~auVYY@8oZ_nSew-?*X=8&Ci?mbF(7vW2O&N)ixpoHGsb1d7v2isdejM8;%*g%*Gv)TMm3!9xVi+h#L2?XkFU>Rp>SfIc<GXv{j63>i{r8tOKi3-F6NrIAwloFE=nje-4LK%xJ8~z{~gnI`!P6<3a7TsZ?0m>*JtOBwT9X5DDkWh%1t486{eDn9Ta*Iac78W~#tsU~mm+S4dOV^$w))w|_m`A0uzJiv*s%rW(Qt5=ujYej7<0QgCCLv)VP%vR9c#u`_=DxYVZf@51o4W%E9up*x80{`aQPff%6O(+h6t+n=RcCkV3~2@DV|HUq+7W?;3(OBn8p)l~oOAbrwsX(GFs(qDE@jboYicMix_{tq3vzHQb9+RZpw2fw(CGZH$wzmg*|eHS7@>&!G`8O~zL)CFwTKO^Tw_2{&gHdgVbzq;Ke_Xq9)8HivNq3bt~a99+wgVECFtJPjA6DY6W>{)DP)O45JMyq=~{L_6zVRK&CMaOk<#bRt<TH1#A{BXl8}H}X?hiCz@ScITdB+jQc+PMVQ7GEeIoj`ajkLW1|!SN55bhm>?%cl009<B=AI&DlYE8p@->)MBohilP^445HP`MOl)MbGleo;g$#%9(7u_%}Y-o}<X&FUkUunN>^4hi94n~4fh-hLvK#`TMj#d+nWQ^ymHi$YlRMqsD9y20>gv7`Kg~uH2#RY|4_-9p`<{W)^Tu^8QMMZ|?;-YFWCtx3vhvuUfFC9o6SR7EmB&sS^89S0*I#eKj+mR;Vs0pM<omC3Mb}@FPF~%Lex3%A#gR{e|_>Xx+^e;{POp>~18LqpAoo6FjDQ|2L%}x-;NVM^8^=7ov&Sv$poYj1L=_aU}A8nJqv$jFZvP7K>*0x@a&7BOcZY`)+(runMl!Q)(l~y&huiXdBMR(mjR)LfPP1-;cn6<H0`qtF!`^d2+w$ewhg|lI0pNUx<qjovwYZ8`mTp%7mM9lR}9MQ(qU?!QR7ic<-%S57y>41SoAEV8{@Iz~<R=eeld+aad8~T{sO;6oCu7w5l6EC}6NMv51h(TUEJV5*-s_ScMc$VhJB84WlxI(YW(vK185bg=Cup|p6)`ATaA`Fj0r`ez=4`_AUg${v2eN`=nG(-WaM3+ad4(x)<!Xh(gCIg3el6-B{wdiwUTo{_E>#oUJlBCaB{9442+)oYAU#e);`;vV<Zyqgg+59^8{8W5KPQz_|YYsAH#BYk6>u~K)DaUkA>}Ru^&BtfX4V%fKDzZM1>cZF$<kFzQ_&99wy$6id4l0|nNo9R8EfA0XUR*#JF=RwcOgvUWl7MLC2>#qt^nG+@^-Eu~V&(k8vbpPlWfDUPZB71j4ov0ywP);{i;DWTeq7-Ux-Y|p?pxnQ>0R@07sRs}%&n7-!^vcx+Z%TLH$9u-$T+t=VWR%pPn<u_nQ=*@ap+>Vm)<tMw%q9PorJyYW^Z2`$<TIXmD?)6pD_upg@tSj=N9^2u25{BT0_!@`LlTr$07QUX_kJQ5Utgv%*d#(Us!OhAv#VN`h!?IzHp%!7#J8+R<-`bbxnRgA7+R(AG$db9TvJD{b_-zwAu>t9)_vJJ2@t2dcF@a3sR*VoCyQtX_|x4yk>F?CTesuv=hhP7)IQAhzB9jEb?C%$w&FBIiFIcqvEYI8H&=1!XogXx<TzOck5+d78k8jyEgO?atMW1b$L4%O@{wY2WxeZ4T~dsZ9HUn!yF(MfT<FuIZ4`A0Uq3()Pkz5Rut=W%r?foX<7^(FU!YndZuTo7-i^E0Z0G?5iH}G40KyO>~wv3GX1NWrKrs8U|>5LGHQXajNe{>@X>f&8e@fN3(>`3u8<`0)K+eUG0OcG-Nq*|CpM`Bja|yAP6le1`sfdH2xLmr1=9uCg?UZP&I>#|ICHcb)deGuST|4^v6qs%tzdW(lO_<zs%|O>zibXlys6lA(;Fa+E#%d^T^eJRP4;5dB?rACuBB@3ss*Y6OA;XF1fw<?uU)`!Squa5++@6twrOE5jw-{JOcklFhKMi{>kh;^8s=zfP|pRMBb%2F1skkqPa0~8LWMR-Cf9?OOcf?Pa0)aMYyz!(^ei9BaFbJMu0dh~3QH%-Ywi!vJvyN<0*TJS(vO&j!>KTiXM%Jv8zZeQb4nUjwb@V@(?K-BvEf{k^P%{NZ-+)#9jwi~t`$vFv5BpqAS{!>G7Q6THs%Hd*tF6JF}IOAXV%Tk$AgPBD@bJmMNu5Abh+G;sZ?GLl||}rZSLMpz(kpmvRj;st7;wbpnv3I_nvEjD0CVbS?YoG^*{nipT4V>A40aL_?FA}R36XE|5k4CG1S)<QD&h7771l&40_hF$G#l$9~-M;BxcBiUuAn)x*Oug`lEZ_u$H}#fw*Wz5Rg^Pj@9@GMb{CBSS~z6+n%X18X1il%B)^nnS@>?h`ZE-*#4~6<XHSDIVO3f(QfE>UMd|@jx0jcpp>6$KX`0wkj$9mz8#^r_zzz<$vRCAy|j-&{GcSc+O{|^J>#%zSJgSpp1R$z0RR*mMjjhlmXUvc(%PRhL)}dl99aWtX8fQLEvNdts@&o^rwy)hsPuShr4axC004tP02mx38wteGXfPILaU>`o1R}_h$qmH`<Ata&2&*WV;TQ*?K>z|EAb`Op0RSuGQ^Yi<ak~5;<A%(AmGIQ)vWgw-JR9MIzZB_xr*i*(J`<%AOgBNC0BFVrbY;ma=^oY9T<G!v0-{_L&rqyJx(+)mc8V*EWRFkJw_-f<#g(l>M4SBDuK}1Mti2}Go6hNK%MvSI_lh$2vFSR`dL?Xt%WQUM@%@Hs)7PlREl<?%aYe+E#|is~JP7e}h<K@#<>9eH30?SBm|eC`&r;pEtWf0ziv<WIaMCChsGv8<Lw7J$EFM9Y+U8PUSLsLvSo)~C32MAmJ<Ob7V#)sCPbSDtI;sW)ZfUenff+ZZ1Dd$|1agmX4F>M<`;s?#WjF~I-ZPVt4qaUO2&Qhg@b}=(X*A1+K%nJ)0U$=iF5{>;f|hbP;MRTvWo=E;DFF0|uRc$Orq1UL`mLu0Av=!Yr;=i#D&6fCl|lls%PW^1PM&CHuop@$|NW}oro6o8Qr*%xUwPS}@$O-mQu+r7T4Hx*m8t#dLFn*iCPs~?WK|qLeINVnN?SC}*};f%U-k36a;D^;198Ua(OXp0*-Qlp9%Ua?06vzj=m{Gb4_m9fM?v-Kzji=gNGGqyhM-b^PY;0?U~)UQXc-P!plvkqX@-E)gh=<Bj))%>jLu8<Bvkg055md#UU!WU!y5po0I|jb0wDilk;vVTV|wocXK%ItP=5{sgdu?+{%-0DMYlsF-XR-xRefrB;rc>^B`DUM&170vC7F3-*nKZZyfoTdks9d)MV15L<Pch#Rqxx##0u2bn@_{IZeX(qZvc&5@C#v`pW(jk<90&ZIvuuslH3BGj{+qjjPixzBJ&<foYd;l8s1w6x+w*16*({naZr-*F?&yI!kRVk%aZ?)xs@AZ@59Nq^=PLzEW3y*WieMouz}WmvS@mxJGyhzmBUqvxLeYgnPs7O1~2`rrF8-U!(onAO03&efZYDbyeHLq=ma*d2WB7@kSDtrc@&+Iu3_Kk=)hv}mRE5`y;Bz1)$3SzuKHHCl&wS%cMMQX=)L!f*PK5z;g<ECg>UYcm!^4_Bd`ZOSBZDRrG}obR7-JOLF5$hm){!(?)m)YgF?-Dom2mLmm(E{f0l|cUUCr5l31aOpq$FXBG4uUC)M&7qm=y#2<i7ik2bOCz{v{;WuZWqiM=w1^xeT~?-YCyI-d)2S0j{P1{sDhI{8uysx<il50rg9z(^Neu5T{v8uwy&EuX=7?KVMihA#NP@iEJ-&(*4#-uVVP;Vr=l=rV5~>Y5awT0W@^vVrjCOp_~<rgYGbk36y(Ir<SOu!RZ?+=$T~44VJRWUI8k;%QWiFWRKwOF*=YXYYz`E^2Os?hc-<0cxc*$(nXaEKA){pOq9rDT#_%n6*{SVm1=VEo~oTW+mo^#?O!t_Q8tCe6JFDHh96udJ10e%mh2)QP4WE;wq4$@h?=>U8D8x<Q|7OeVS6>5noM!MJ85y>f>mg>qnb2ZS8P8ZN-X>YEtn6{@Ohx0<8Biuj>GFB_7Zz!Jpij63=vRire=LRShtB-!qbOVyLlA>V!;X9}Hbr$jgcYDVi}hXzG!J@h|L68KmAF*8tH3x$F@|b7<F5v@4h=nsa0}ybe&2R)IcRJq2aG%eLhzeupKvBcMH-f|3V3p~7LTEA(S^<!<rITjt`{k|Xmc#8=lo*F)RiA3CMy?Y!#0KuM0q3bS3$q5vz8HL`@S=v}(z9Xx0OQ^$p$!0r<)gf4j;?9x@F;3e26Iwv4Hf{|2%#86&7og-A&DeEjRZK<>`2LsVMpcIZCRP|NSONHoZe{dp#0q*87P+{lFD$npD02O`%6qRGCV3=+x>E8+?E8$r^*ACU5--i_NT;c22b6X#E8(6r3<XqyWq_bAQHaa7D60jrdy>K20uH4r47WfhNYXSgPvO5(5WAETTW=IXBVqiT<&WR5ecB604-`H5kQl&L5F08e!FD<CwlK16qarQZXFUzt-ItQh7WSrJQJ+;_;EMbu(0mjik4_iA_D<a+j2ph~E)!em^A-puk*|{}*G;~uwAGTY-N~14TMmj0TH7v|aJ0nb+!Wd3mhBo9_F*C891x;;VJrC>jeG)Y_*IR#(loaV|rBFHKq5e>Kc)<&zUkq%0gB8+XPQ-W_p<`h3H!d$mOcF%^D3?Xg)$ILXs&6h_o=Q43oPsAl-SLyD)jIz;458afrJtt7ilL*$Ric@l-{PAtX;@dZC6WRKEXYNvB<Hg7i#s!<So0IbDAI3+U*pTjpuAC`z@c~xp1(3z$mKa8*<5@VqVpK5xr8c9qn~6aZoaAA^?na2=Sgt3Sz9-8JCg)NUG7Y_fiGW7`Z(87u&ZGN_$+4`K+08@$*x*Hc`o8(7}$s%uSm#aHtoPyaQup=>0KThMj%<-B%^#ou>$(!X&dOoj16=tA}$2gv%6GZ?JlDf+W%{cbV*?3pYw6Qjqbj+o*iFF8Omm?kp6XehPo=eqBuo%<!MKVps6uR<znxi&eKss#@(>GPm5-98gRp^i8)rUROo_;bY35orUEL)9|@eb=MLr8(F7+hv&J!An;48X1s}xA0;<PP=b^LoJAnD;7_+ZXMkg?ZilnUwKTn~E=~U&JT)awn#vK2zzl^x0)pf<P*S54uwc-{g#?$OVIl#ia4{YTf0hv!f#R$aX>nm2C>S!t?_Ai4j;t*F}28g}qZ8FQ4i9ZiB;lN}mM@B3u=A%QL0T+z>7oM!^Pnb;TbwwNxT8~t3{}N5mRJK}LRPs26gfaUwb7UZ14NDO!oAa^CL-_eKbk1DLNJ`sqo;jkNiue}v!a9mbk~61aLT6&)kzI0s{(JYfM5-##A8)#(m~9<0NMNdxK{-_(GN-gtM3Q#Oc5%Q>L@l!z%4V=r*B%d5ivo}jX>T-Zv6$hU+J&CA;VrPHP98=-k0S)?n+K_iH_Gd;hiLGN+7;6zOl(A`EkW|mjGp2Zurxy>P|Fpm!toW-j1PQF*-V7m^87R*f_Dm8q`UhTVF}x4th^^S!+_F%2HpK1Z)AGMQ4_?;Cz^@OIG5`Z23B#%0Jnz1d;FI-1T@SOm^ThGwju3KlZblAD^2sa(v9a@$ESfj$9GOJDI)pj`txER!NR0e2<;NLdfcFmP3?Znc9eSYP1N!q6PN$lB)N38l%sM2>;rGcO{po*7w*!AP)oS474&htD(Dv{u+)oeh~L@gf)XGBB>RXYwLU_5{5{nOZO~c`J)JGqMjNyit)X1-sPKKMYadRsGZf-8{G)y7beoQ+P4*4tX0E<F$oF?{vkkJ$bEY3)!~HrU`w(iB9t5t|P6nZaCbEwXiH3f(azyr7DbJxavd{4$9U;Wv8UtVX-E9>BeY!ns(ek-|=|re8>c^#bQ+fuDvjPqMtbmv_0pnZ)lq4;TB1cJ%j~r}PXrjttFJeJvUCd~6E30xCS=6~*6aAYON<FiY-~B~A2OHBO4FHhCh!RZE2(V<f&|;<CwIUK(QQq=;T<|q$XKNhxP3vGpn8Sji%u?^Kf;|()S?}g0_Z7EAtjr|`>c2rK1pEjRy#^?PZ+zGxN{^>KJDcX7DxqjZ!$=g5CVbMyO7M44DqDWw&c<HCsJe_v87{%xiR7>qc>q%!_Afwz3mEzgu7ht^1rQSKQ3OOQivQZBLJez5oknPIq}!TIl<@4H^O-^Z>)%OU!et;&5!bNr&7wnnms_FLRL0l`*TWl_cs!G<8dWtplIYd~;Dh9(1M;EUR^2eT0AzQVfnYRiW)@GPZfQ3vw1O=7x9QK2v4X^2MqywfDV0vMgc{J(j;fG!KU0&oGV}Md=!<nxp|l)n<h?Yx;jVoDAljRi4|b9A-KN}kFJ<k~<7+6xLttKbF<SeZxDFA_HQK_A0;yQp$MURR12Whgg^~RWmIrJthFwi`i9SG>lup7ZYhInFSbl$Kb%YiLXQ%1WUa-C|2y8+*IJRns_?dkCB#rB^?;0ju#MW{ker-{x6M<-!fZw(W1%s_ZWBjU7&h2=facbus3z(9eOokl~-l71ciELT9VK|uVz=p@NK&Z)u>e7>Qczl#xKNR`i(xzG7<*4G5`RV3Z8G^qr8FyKpm<Qq3Lch7R{MUv;jh<kW4L5o|PD5l**(>5AdpIk_%by&$yxl3M7a`6%3%9iw(vNDMyml1Xa*X5#jo;Nroy=s^#OwcCUN69L-So`M_9PUwEYLv}?2`T~RsT|a)Ybz9JEURYM~qUG8+S+gjO!D&w1Ou{Ub(;wg%&mDb`f#Pq}O>k8Wl54xU`^TeseY9#Ztj&xHBAG6XfD@`?zih#jNnFYg0^o7|+&pPAXmYw!%hTSqCob3TRtkV$k}8E9)R_aG_eejVraIRBrX7Iskan@AWXmF;ObwI!el~c1P{fb8a+3q}du-l_4f9{Fv?%1~U!q;krN;;4L=#rSy@YHBdZ*arKBgPq6Jn87|1)t$z5?JOO~pe)}x&VXsLos3k(dMRM4BaC!QoUE!VuaUqN#;P%9hjar+EH?a$Ac$l2mbn~{Wa9UAf3aHYk!yRcHOCb#KBgt`SCva-~aA>tuMjJ81cOmKaG;~0yn*x;8As(*V+98K}2el(Q(|wAZtym@mN5NgXqA1k;@8(2!p3?Dv87Q1%3w__2i{n?<V`i4HH6Kk{_Xm3F2M=uyjkuUa%>UNA@k;^<cg8T^1zv(=QNMsGGAvaE+o6A38lq|IHNgr;uqZakTyMbVzP{``J#C?t8(f3aPiYwWO;=zS6y38!_>9GOZ7d7V%}?FLy--F3Sy<M{JVx-}6LwO}Pa*gKJ~;?Y8X2)-y#aw`4GMgI5<R}EFas^}bk-2N({IV^Xu;KCw1Zc@x@I%<yv9A`b+9rFIl1vvSe1t4QX*MXaOu%t$E|ImwKEK+dk6+l3bgXLsOnRatNP6Ei_;e{HOeAjl}sp1-B|n&*}#QjGL~HD070)!S5KD9J>qJ`CrbbVP~yPY_3@HrnjXNsJjb2OV0*~zQvMz7!ZUz?vXrwVkWS~IYpfcWu7Lp+htC%Bd6w_Uu2@gO0#K3TY;+OWHpi?tbCQl?ncIJ$1E`^l(9QlijRwN~&2XP>_|SK`b+UW2)%bN&f0`Oo9ij&@`Xzg$lN43jvTrAOxSoP0SW3#<@B%x%mOh>d5)0O}P$iZ827-CF<nhlvKKttPM~<}b(_y88JqrFYAoMWhr#QkO`@1Ao63G;Z>RDi8G4cO_7gOe5%LWA82c-0izkm?rnCcb!lHkHD;f%cV52b%5Pq^TX>dJ`0>W%>ll@N#@syQ%rnSR*n!otz8o^hmsM1m$4T|&)tWO?mJO-4CeRRlbB=lSJzD9mFeb^SaFb*b1vbRBbb8H4cG>3#qH9RyX5Oxutj`h2w(PSYO`3YW(U5$O9ndNMhh4^hA|PQ)C&?ih)#JY;WrZs7KA`S?`+PNQ@gk&)wEIm3uq9-1;0lZyz(F*GT+TRjnLLhet14+`Z8*T6(+@V6o7yNc&-VY-V>$*R(0WFoDr<5=O&nB6m95|;(Rlz9%t=;W?u>%mFr;Uc`S6B%^m{iYTa9lEjAD9eolUkz8Rv{UA6UPRx3ak#eHe8StqK+>sRT=E)pSvFaU{X)B=y?v)5&W_td#7*ZYUCa(LYZ~TNcJLnbTIc1B>YRjUL@G(1b`{Eo0k)QqFU9O|b5@jPI!dGw)49?{nm<GmHO<BK2^;A3E6jr+pCcFPzo_gYsdyme|EV%g$4B^MA0ZFCN9(@?AQ|WYA{6oFVD(v%`*XXj9D<f$2s$?%f9*OX<8Km4{n59<c`K#^^6ABJChota2K^Wq#8-FSL9B!xi*MA!ul^^z4mSMKAN-eKS4&Lb@O|o&IBV)(&P?_*{LyF1LR4+ddHOqq{D_z{DPO>9EdG6W#lLZ@NLB>^HZQ|6c8oS;2dm&bK-0{4H4WDuw00DZ#$JK4u-tI$cjL1T-&O>A4Spz^`fo<%l|i3%073XG%}xl)j~>6^JJbTb(nt+j3`F8u)+^vphrz5L0~&o5AW<@J_Qe4&6|#zoy;I~EF7W#3-)z6em~er`pbX9Z`c?se(&8fH>tnuvGcVbn_MH8jB|=H~%NJ5{1u*0*<A7L5;o6SABIOxt7aLxL?->^h$(HJK^{M!P9Wag0g#CZA9wcAlWGZyeJVseiLgX;GNj1!*hX81<IR|H{3sQ#32+}164*yE=YePTdR%02^lp01C;Lu6<<#Vh%)wMiBbXEv%D-1UD46V<{06BzL<K}MiDFA8@80<K8(;qtxUSf2VH6~>CthNeXtUU~*P7QFWceRdF2uz}w&{l5!?-n<m9{xDYD-FwAxo^;%fdRsg=h#BGxiIazG)}gRSq3Bxq<#7id&B;=$*kv;yH-cNC9F<KTwcm@v1HnmXsa``r19+iJOvreKq=eU+iduwNBC2a?<d!k{WKbL;&qj<p-N1x#j2=PPF9O8Dr+X5+&#H@2L*{Rj~|SGp4hO4vIB06UWJZ&*No-P|Ei!M5&#r0qVLm=<(=o)8SP;l)6Yt!c}V0)LY#2cw>a@lYxip;%^$!A!BucY*#;)T8P$C?(~YG+LT>2S!-J6K^P913_h~@$ZMCBNDhr(QD{bFCNTPlLfPHI&+%(B&QoubL@ftm;lx<z&9Yu0sN7`D2gZ!h)(j$ZM+r4Jm#{2gdz1?1(Ma6QnNF}+^t_%<rYLE<7xu>0mAh}h-ITPani}_`q4y=uOY`#^^5sOVUl@f`n==`c{^aT%^$bDGV_`V<;MpRUSa#O%LC&f!SqsQF3=S(8o_1`l+Ox7Fb=s+~5>Z6k-34kYXz=d$kjoPEhe5LaKZV53y;V{!fasRo#@~o_jad)B4z5KG3H*a%*Y9YnT8}Ut%_ek|AuyAmoY)8LGmbpF|QM7JKkKG<7PL7O{rk(ymes*aQ;DS;DwAw4<6WBgtMKLEjQjZNjLuyEtgcl97b^kNy7GnAJQRn~=^RR|eCoL3__wYOsgfW5@xp0tFr}DH^*y2b+VN$4i-8h6$-BZt%LbU)W_FK!t7%k`u3b#%n9rGCca*EG0g7txA-#T;nU7o1!7W%-xky&H!Ip?*X2ZT{#`X8V`A<@dO5zbx+5ay8v3;~6<57TUAW#~ylkFD|oy0R~$;Gth$rm&Zi*ef?N2-dEH*y)rO6T3$6;jTbNUI`uW>aCxr*+p2ja<3@CU$>E{QpvkqK{?OGQzI$UPwPTm^{G(Tl2*2dgnAMn{bBOOi~B-lXgajx+7f%Vj~9FM*pps5R{kCUc&P-OE1iI|2LPoge(YFua!HK)AEI0;Clz#pc$Y~or%bbz*+_DSO9h0q^!(6izdw3}UMifBL9+pbp=DAu(g1w%nylU-CTCzym%<Do5;LqBtS?fvNF%b+#?t0=EV0-C!?Kn=>BQ}3=*f?gpaO|j{x%wzOg5DxrD`A;i_64*-Ev838FW|xhf0+BJ(&X=5af43mgsW{Lj;gw`}Z-di5XM@)nq%CvN$5<sMFic(@?_H=Ee^~!;Mv9lhu|m1!9Rt;s}l^-g*Y@PaNnETHut4SfkqDieP$+6v^u@u3_iCzob^vRl!`0a*rD-*)^yf?kCv_G0kP2tNnzfOdEE*V$j?#$SDV;+k`PTjBujF`NBf1P{|l|ft2D#B~Q79=5AlR*jcE!66m1OW%crt5&bd%jx0B4&9GKQ-QceioZh6Q*Q&%qB<gt!uGb>jBI8TmB|PK4l>6}BaMXrr+#R6!@wF<N+HBe`0}Jp3R>&sU1iaqjXl0RPbr$4Vg^S#L<9%x8kLG=3)O(dQnxyqp6meeGr~d7#17IvEb!8ZY-FGBwO^@@+QDf_@GCamUdPxisg91;;elw57_6orbL|{Efx#Ql$=>LhF7vs40`t7?ThgW@g$5l>cGeYe=j|URv{R48}Nyb9tuQR#ikqoF|9*h2e=|a@4xm=1@x~Q1h1<D|`OUi^dAIXjHP8RUp7pI-+CFY!OfgIL+0i-*7F3csS)nCY=^R5NO2ny@3|Np?_I5Q$s&tFeAbMV+&jJP1V#qFXuH$HAlG4Em2qXsI*zjOJ0k6Gc+&S}TDFfon<7y||%9Y6oB97ohlmD!cV^{<N|1!2eO)u_3SwkP>+t@yT<nK5@n#P3L77JH;Z7vB2Uja0i=!qJYMH2ADmjD0ZwBl9F4araPr2_r>EMeWcV-Zm=uYYC^0m%Fm0#kEajj!+ML8Tniv+Kk8Z^}o~x4fREU7C@}fV59&MG$y2|O%4l#0z%h^n{7?g9aCQ(y~{&{K;{zllm%YC|FH$WlwAm;MHoL|Id*uu-68)sF-Tw-4I4_YUK=ayTVT4uWprg&(z%7yJqg57^sAA+&^HHW2tDdfKOO@l8LElRY|h$qmkdz=yC|!2p)PNV-Hb>c{XdJm2KE_+%ZFbu+?*qygNjh%nTK>mREoniQXwpX;S>Xrku=R8ye7i7LD_-~6Nl^YNG%Ek98}_aCy21pd=_wAnR0n01ux5Tre1>hq~cLSKS#&`+H@J2nW^BGOUra;Lmn<Qy2B(6{S{aNMwm=N=Wyz*x)vey>xY>^hMhKq;FBY|+2Trwi+!>Oz+tZ5MKcXNHZZ~qz{>JRP0wmh^T<@qr#^)|0>Wv5@Tn9NOMORS>;NuqL%-*zujZr0=m2d&vl#~uJ-Hb8q!%XB)sfg7sycn{xlm*?m?Xxn7@p85eotT$pTj`xV*6jzrjD&q9zhX^IE75QT51rO=CTb*2Xtsp(nyKDO5O(N7`pc=vydq$WRtjeK-@8o2f48K{`$WDYfp`M`-~qhxAagPKBISL<-Wod!Oo6VxJadzrfqz}{SKR!;0s7laB~GPeIvK=AkjF8DYV^YjH_$`HqDLsnZw1-Bt`XBYJ?FzH4~c!fv+*K7mJ)CKR4Z+2IoI&74@Sql}krJf8mWP3<{EM)1dD=l`b$|bs_dCk+xgZy`aL)R6f9+RK!R2RRbucFcl8M${CKY43>7VKTQV6s1eqXh*D@UO!tz9O)hER;r^T3?`>0(>M?(0V-(95_ipcXGj0_YO15q=OE-|{B5SxqJiA+XlmQgmPDb4MFP>mS{YLWs@_6*l49c*(*xZ2qmF(8{QIN~zdJn6XZmnT(iqavRKm8y)_qbrCVNa2Ed4U-`8@uTm$$PBBrqFZ16b0v_@3J;9uzuAGRT@A+8a>^<R{xrQ$2qq4yn<i2eHc}Dbrv#J%%c#RJ%x#?80(tM3MCHM*km23cdXcC&U64+xfP#06UR1yd-f}mep+ICy<Dvk3up~+AK@yhm%zhjvJIN<3U0886SqJLn1TBnR0{_cdgXCBig@EB_?Ws%RzZO5+p75R#)Q`g=Y|ZM6Ac)7dsyX*lB$Uh48SWXwMBi6OeD%1HiTE>=U1Qf+p~6rIYKHn8WmNa9R08YkxxcO3;6chp{1+`?!3*TRdyaH2=L9=xc+DG8+9^U?#(+)kyQ`p#DKnXF2g{tq5_n%?v{}Nsq>arvL;qR)>f)%CVzP^?oOndayCWi9s!7m6oPhPh(~JWA5$W*XMjCSbv<krOPW`Q-3_b%FiPs`VaF=n`oo=_-6{&5$*MQ*EQ*idS5y3AINa9g(u`IZ5?#u%84`><J$7a}rngmX<w`b~eMGU+BzY!tsNLLhGfg(C;$%m=-3cl?)juJX?i;vp!7Yh3+U~Zj_{skgj8&&d?h-wzQ(7Fk0MX9Wt>$PxPc{8&W|P>8CYU49hV~y?igY0PPoVzh8Lq^OdX4xE3GwuCwO~R`f{x}i&6GFdrr)Jg2}iJB`sybM&kamBK2S3`u%w!Ih$Kg%F4ycW;>ar+o;f^iN5M#wgnW%rOmvvZc_qA8(u~xLJ*o8s_Xrw97I}*<$0K-hjz1-Hz!#aVrHMaw1pYUo6c(BdLXU^+Kba9;$^(%|p~ogM{HT2jP6#xKc9s%si~;%!A81EIE1=-EkLtpj0vK?&owLDd5CMCTh|%WXjh<Td2E@>^oP1~zai-ss_>YkUl(DePFBt2syIXa5e$~vr%9C`Je%lEN-bg39$CDezF8u=}-ByBiLSM2~sD$9A!dobO?T+FJ`oI>|Q|Dry4(p(YWO!E;ARALP2H{3qR|C6>fkJ!p4z#)%3ZRTQl!6oF>k!C1TMLu&t|om)O&isywTr0H{DyX-IU0!ONxOMX;Z2&P$)`ufs>%GstQ7+Y5K7zoK><GA!|jK=9U(Uz`VmRaqD0W5G;+^|7O1LBm44p&K&cY`M%~1!><@4NX6`3hrEA`Zh-U2p(s}GKhj~xpug~OY@#EJ}<3d`ti=rp|U5R_6JG*93Cu&AMn2?(=ZZb~7rSlu9)M7|aAkFBAumy$_fFY)WyeDdtVT1F7r)jnJoVB2MxhS-4iF5HR7EQuFyTLHy3G$1roz1D&4I5~ELpcLuU#8WHi+Z?N<J-Z9k3}&H%fd|ru~^TmEXs7#gCPheK+v^0E~E4{I4$hWDX>W>0Bi~dA4|xE6iW*s)|uVFMbcnknlg$VHx|rrFgXh#N)BO6ed~2&zO+F7OWx6fr6FOvj{<=fZ)R#-Cp7}-dUE#8R37_N<pTM(&jEOu%)e<IisgQ&jX*Be=PG?mlRRfmB{r)2mPtvC=al8ik^_a9uH8FGN&07EXesDt5h_RYc9DshHXFi<P_rBIa7@7pO;_>jC`dc>Yg6cq79io=K=@k*Ww>l~ZIObJ>R`f*caky2c@#mwnMe#NMsuR3c(ydlj*($;V4X!%wtjtZqKw_cH^`*LW=vvVW_S~>sD%eZz3}RZ^PL&^0t0L`vnm@MTT@vTpuv7KQ5Za>*ZE`x{<-K+K$ksp>VhalyOb$BtNQYH<5*4!G4joVgq|%GKUJ;rHC5lLo&iVeV3#uPD8aADH|fydD~&4&H`)h&>$q5qrT^<y97?GQE|fulTNKHl>#}=6#));XuzQhBAVj;4DpcTN5VBg3PpRcEWM%xQ;Uk}jF@nM1F!j@>91VOhCMDu&RY9P(UE)FTSLU*dfJYrLj=Z}pmAHTwDBXE!c!MPwSmnE)u$p=3m%a{LE)<C-qUjx!W}SCA=;U+_{x>pFwR_A`C*OF?g?73Wl;pS5FtxR(njOi0gjGZ@C=NRaS?+r?Nw@}9c5ziIMBFgk+gq%+WqfQ!<ep)X12scbFaeGBbT%T)mdI{=5|4@6jL(V8nG0FTZAqBxrmk%`oXpA{XS#j?X4ccjik?`Ga`_X@Ush*7%il0%I@w=6Sqbu|y0w$SHeFQirP)R6=anP!a*z$^H_Lj2U!rPJHf5C~2JBB6iVaj<MVk7$?%mvAi2#%C%uI5o86=%fZgI{|7I%-cBi`gdaCq=6{4T*79sd+5Fbdg`>>AW}7Fcv(<VsF9W6hqbf(YQu6=Y90(=Eg}`WhInZMC&(8H#gscVgHu*V7UIa1km-NR<WQ7<y<Yt)A&E$GY5sE42@KFGZXTc~efa^qeJlJ!fz#r=e<#W?uLZ&dx;3m}b9Vf+t*U3pW2MQLHhzPJ;N!nERFJA3g+DBH^e~+Qfw-oX~6ql2VTycHwrW*HsSA&ECj*1p~uFPi5{1P{B;d(qQ|#KFu3l$s}j)_o8b~mvhF+;Ic+Wu$%}3UDTh`UAJ<UD8zl|flmg#5@O43=?QX48V9IyTKHc<W#W%oF$1N>1-Ix8q~y-Gh#U|O+awBC9hdh_G6Qj?jn_X=W$c^nqg&=X49x99cxFs6dSoD)kH^0Awp{apUcdfkLA^L@)*{}caotmE6R9;{!W^wMCTO`H3pZ$t#)^!%h+YG+YfY>pd8|Nzlptb%YiWg-4=xqlg5?hk;pCH+t>PmIC+@q0E{uamNKMltBdhnDSnx{L^HBhXL!A4{ocux639I9;N;o;J8jq0rF4yoR#$A`E)M*zxM@hhnvtqMM@1PFq>=qhNbJ3761S9Y#sfZH0Y51a=OSMW%6pf8_{XdH%{lR0Et6mP<@{=X3eeDDk4_KbmILwDf&itzWVl=LN27DWY_}_^WNYqlH&j)=iGIAgTwxTHERCo6AQbrht!y~MaRM(sP{phMdyr-fCj&h126J#D*aK5k4ZviND`SbL#v!_leM$_EOx;?L4bkRxqRpKNisR)_dCFZta-~sFtthlb-;rRRxXsULPOCA}m5CSC#33Xxu8ZsgUQrEt?&gHI<G=T7yc-X&<*T4aLEkqph&-dZ*e9E;YyC;8j!6V@qV@@%?6kWtt(M=Q&C!RU-QWQX2LJuP?MLZX4YeW{QBYp8>9kL%$BYS6UQP*&x{BFXMygA{GOBi%Yl?p+54C@N`KhVWOyg0ap{IY{_Y-Cj=5T4=*W#0AM8-hA~WZ7MGF({D#F>zh{$O_tbOLdr*2ofK{4G8jCF8Zg%Flsmrkfv6hk}cX$Q{|dF(8p&&)K8nFJZq94vrq9T=^wBTF)a>4Uu(iu(FXDfIZB|}q+B@q#4Ur2mKKdbgbwj_4N%5fC5Yw@KFJOXsI=??G*m!8*@QSX2Hf~m5ZvMD$}u#uCS8XGzGJ486>bPp>2)AAW?-L_2$KmaY&2<8Pyi0&dqVb+YR{f0*{nTh(JoCx(Q37Cyv8LZWOGmbD~8xfxioi%Sb3tT_JS$PI@QsdT4vHeA}v3dy3|44F45PFj?Sdhyle}#XV0^uox_!{lWFWVMflc&nkeXCUbj1eeyF1WjB0A>ybZE`^x=~KdBR4Azkq-k)#5WzI-my{z>Bvz!tu=kg4p%8-up;lj82;}&gA3tj<GpWUYxD@xJYqivf)J<6d=>gm7{9>bU`>W>=T10-Bt$P)Fe_H$yMgVh0$@~$>t4!$JUn~-q^Z>IWf?r_ZV#g!wibjc7?4son9aHi?0nUZCmibWxOp;9_8xxnoJGms-ltjhcJg4RTRhzc$}?r4s>G(CfDsmORljcDWQGaCpeLCL8ek=BIhAdvuxwcZ(t#O$H)Uv`WIg7Zf+uK<&h~Nd<%6uK|*3_$ZYu#1!|>*m8O=!altt*prt?~?k`#I_uHG)5pT%X*}j{uvi-yrbSnR=x;lwz?K`T6XnPrH(+Ymgg<XaUpjV^{MlfKzsU4TVD3-PK`Ch@OSU8HusA!nW=KkNHQm*#^3w9d>&8Ad0>|L<NA+DUG)IlPiv#{W4g3G1eQv$$pQqhfs7G{wvfKtzAlP6v}1EJKXOnZ(JC$0QmryrEandG;LXd8=ea{aWe6AZeGz%3#gsCrI>4*z<qyVy`a54&32BIc{CH}}C%5lBiVPB$)3+#a5VNQ>3dARaOZ9$^fILhX70=HhfWOzDB>7aIPj0JzfdaMq3a%8DMMlYf_kVPkx@ZL|eGxJdwn24P7JXc|q<<LJ1Yhtzg`9lRDfL{SFOWmZxD%#c?aVSD<|B=JvS9UY#A;~zBO=gBX?jIH}FAU?=|_>w|^t24qEUh^~X^a+1gbDraGz!d+wUH1K5FqjMAhNOdlA^x{GT@=9Wkj&kFyN5uez738`s1?Ng=(A}m?W=#cF9cw9E&gBxAO{nV_6%t7(rF#mvhg%nUI3R89-OXXp8SoSJ8tUp-1vg|&WlFkd+f*kd<VIZrV~7H(nbk|&RgyrTosibPA&^AWleS8T+Fm~{NP^3acIxNlWjvu6B7a*wkFRG$H{H~GiYrkuBy6I>Ks;{wq#-Rtln7<zvccPU1eygs#N(kksj6cUrp;cB2b|1=n4x-GFfgg1{mgh2dV8=jXrP{KpU`7g9w$4eevZdXPgNFEfhd%*yQ6_Txrk#jbjGOiRw33jl^}xQ&{;GgW7-bHT81vg){36DApJHRn#Zknyv}Hsy8{Kba!k;VPXdV;%#%=(>zd#B#5D+ggvzcY6J#z!gew#h_?+|hYRu?BWg7?>M07LlHGaIsCbbFR?|TIEI<$CkR{CIYq)`&vMkvAxb)4KLL*O$ug+$v;b&uQ!8PFy0Z2@AOzd>+USnc@ep$~wRYi}lB^;^t)smUU$r2ecsh~FCkM)+6=B3su2r2gM_ac_B-n%UF6>D?Q-N?;?^GghAa%dzB8|f@M(Oxv5teA}VrS(=O{2YlYH(bu5?}rFJm^eS96I(&tYC|W{*q8duz@@&G2mR$lB_|hY5k-g>i*0w1I~~hcgK`XJ)hmUtS)1lz-qytfxf1R^0J>5$+(UTpV{XE(06Dm`E-fq&^W|JUvSG#7zJOY_DwSyf@KWaVn3Ebrjfk;LpVbh1(OH|8Pc6W^O(HxfzhfG{=-;-@CuTt>^ggB461OhT=r5cWTu6ef`jJ(qNe)j)lirpVK##7UZhkjCGNI{a)=rd*WMCguvI6tB=tKlcYOVqG9&Sv&g{iH#gSh}D$a(BFIO)?!2L*ket55lVE*1dS$HxGTeC~Z%ggJ{sz?yRxE1%zm_nb?HzsK5nD3h1rery8^lSSC*Qyh$Jt&bn{`95@A#u(HS&3<I{c02BGT4AHdap}xKzOLvaRa4F&QPLa5E4e$NN-y0OV0x-$<J#bUkjYgH%tIi)Ow1GkeNPIO{)dc7$apgFi}oB3wp^yZ003QI<x}4`Y|*#X3^yVyl6UPsH6!4f^01wKODYo)YJ}hf6>?M^)3k%x9?RYKhwhEG1%0_r-J1zC`<WtgWhQYvAR)d&<k-GnCUot9oz6$Ny3Z2mCy;{;kE(fQ`rN9B?(+0yqiU8R*bAZ|{4;}R2m8X4zddIwFEH_j2uZ^nYbCDh0*e9LkW~wH<((c$CrHaUvf9`UgWrRS*dP1?_o&^XUHwS0yeAW%9F+aV16(uhLX^<#_uT7cxcAsAjNp6OFwA6)Aki*OUb$D#AkT|5?L&f1>msJ36OOaZTc^_xd_Z-I+`ozww^OcdD@vHr&?YxfkM7hAOuHQUaZQ?V+M(1K=F%;(T;|v`-w`rnT}%ZMtiXv>5j8*haU9nnaMzva<i8}8s~h4DP`HN02Wq4<Ebh)?#Vccjd?WT5g?<}^c>TQr=p+<kOcFq+C)H8Cb`X8Z6U(acj+14q!v24Dd(5!9)do76=3iFuM&YfuMwF)d@@n}*4Ou+**1w?RaqJbB9sU<N&4G#s6}j6;6c{DoZ{=~o*%gNP<BDi!@qi1sLcM__R3_{gM>yd7>H@R5h5+)@M(x4!NtSPA=vitEN|XQxc^vXKc_S4jNiD*JDavJm{j$1gD|T(3zdu!6*9Wi<v0t^OB?T?J^J9XYOgD7ho<xo_5lEQpQsN*qs#sLel)(7o7!mX9Q~doA->FGR>V&X`Cmn^R3-P3t5``h)1cS@#@MtHKodLCB(b&#Zy!-@Y%0k~=ZzXD6W_qJ+l|1VeHYEIxkGVm#=$0R%f$(F-sH9Rl&@Q$e-W9v-2ybxoZ5RBEN)do>;B(Jj+TV;FIty_sFKV=911#0^j*FvRf7j6SZbSabkDBsl_$baW7<|KMmJ2h-*dp+z8)-@L0PhzNFAqHLck=-F@VV<$cXvUubMq$KQduiKr<hWKTL4jK<Qxl9OH6q?TkJQ(F#c`=$fc*F&;d6bRc4KfQ=k~3_*pPPULHzSp`tIxwgk*!f&ICZi;9?-p;uJe_0oB{i4brcMB3b2RQr0hn7CeXHS*-KLAkTe<(Wr9!k(DMEvBCxqCdh*BECUkBwZ%ue1M}?BnQ*y)aKG&cN!DStO3A5YXo4@@l;r;DFtI4Jwj#$khpncrh3EV2BB&(o<A}#p#y4&19><vrvm#7aax!1#SRz-ul~F()gCC_f>Phs1;wxuV{nx8IIC#9u?Nlrt?Pg_C4JOmWbQ$~3h+@ygWW>{KKhlea=!BwtmwM(9|YOJ@|4(aGv-t!GdAFP9ZLwVs?|&{MaavemUL>hq9!Kxi@Tzks~XISXPmvymN%;7C^2=`u@TFmD^>`K>KUUd?(b}EPjr8WNKTYNVG_=CfifIpg=^Gi9H*Hbj1OQ6xY1eodDpWI9ElWy|2>@G3y?vqq#tV=s!*#yINAwm5WNC+##Bi}U)mT)<lVEcI76lNRcMbd+Br31zPT3ZS~j8$15+XIs~0&vNc_oNlG)dLhP+Q2sb^ZuK#wyZ;{UNh{$Au-{vCrRggJIBR&Ke~LDMX;nGmojl)~IpxOj;*Qt)BJM!bf6f-L=?NvbVbza~gjY9Q_!CWSs~2V{wxP9`t06Vg>pC<ln$%7@OTueK;hfDHA>2L+S_ztSWcZdK<mOLE29f!4wgA}NT3shmA^47LHRH|$6YD*+oQoai~qkd=}Hc_mn?`vR7v38v(JWc9xFVKll!p$p3EhZcf$3{4R)&FthW%_65pM<_2kaeJZsZ!pvj3_`SnI=oxvn=A$xP-c9VdAK;nSTe{SGh~(w6#hpM=m~a%raSXsHbY2;aIP%<Kt?-mkCqi7J;8_DH@kaJIH3bY&z$>XfR;1X2B@tNnDG_E8g$m}9-7HG#v|zZ;%Js!IZ;n{K<?AP5R^i<V$NK$?C`2**yaVs70lN=hVd!f@&+M_`J5ZUa@eiH*CYr=jOAOL%(jTD-8&`Y?69|l)fRz}t**y`zo@h<^<-2|jer(mGk~Ng={J@jrf46AwnmP@h5#Do_QuQw0Spi&V=V8C+Y9_bV1)t3u|J246<0r?5+y9<9%;%TXkkD`gQ=o?#MZ;25)<UhK;e$z<r&=ZnPbiQ7tPNC&{+yAs5oiog`jMeNLgPf%=;6dRvFTjz2HL(x$hMZ^!GCRg|r)e{&aEWL@MidVTk?Z;SAjuG)}S2QX!CfzoC9{#pf)|(iR$GXhQjNyw!uSeWvM=v51aYbI@3qBuvXubBLRf#U4E<r_pGPK4@Ia5P~cW!?7h%yD3`0PQxs(qbPsUNA*m!;Rk+k74x?{iFIy{4r<o;`ZwwZhhyxf5i4q8l<clYCW~MQKz$+pi1nN`7maI*qp@h>ls09+a91s*stRFK@80X9138Bi1-pNb3?z-Md_0S0dOA|3HncmRVaSBUNAn9r#hvTdPND~xj{XlGj%7TcX5;+!W@aPm7ka$NAp=m5zcCPZwdD#-6T5syUpuDN8IUI>e_<9e&F#p1M)@!8hffeSV>(x!Zq4%;c6b>o3oqpkqx%sn(fbS@{Fl1^e)gEeU0Z;WA3Oe!i;OxU<VjjGZJ24Ec%kAc0VCs#QbBt+k+vnddU<~sKYb%4bJR}!`Fv0gvF7xYUMFgY_6joElA~#p=ZRz&>B=x*CB``G`~}{zV>$tq0Rcl=U~23L@0IM)<-kxR8_}$k^x*+74jT*JCG&=?R<Pwe*B-FE*EzL-=)6VXD9P7Upm?O-{>A<2>WCY5m;T1tzP7*qYhMTz^BvGrOH)@x@k?Pqpw=}EIS?OwC??G^#uKUKO=R1D;E6B=<8|Z17%JTPU|uV^XHBA<@oP_%uv|rBt^rP{O!X~CSf?$mB?~rzOVcBkLa~XIpg)5ku3PjOOnV$neUjKpYE-Bf1boDxu2c6+ZGCPEKqUhyK~fHaBqA!0&eK>NSREN-ZSgq6@F^1y2H&QMXkBpSqy+1<v)>GfdUW>#@QI2KOd-HzrL*oHNn^v6s&&mDfj3v(=-;<&5!v4vN%y>^!uTUTf3*uJ*ejP0Nmfwp10jPLr(hKeA^9k2xgG<`=%!bo1}nrdvOIe{55AspoY;q~wDr56Za-NgM0(cISlx<4R%9HOyw4h=j18>cp?=H5(43bU3ubfr9iNLWu*n84i;+ewgLKhXdc64GUe@s<^&*CzpcOqJZbMAtvWbD4wn8WB?F=rp7Y6}8$};SFe7rMI-2B}UVJ*D7EZg$39i=X|Ob(W0tz2^`UdnvIc+G<hkGn0sV-Vkw<@<Yt?_{0;kBK2v87Av^9CCx<AJ|+d`0)63i2UuQU<iWrB#=F?gLHXio@<vDk<3!g5?hStTsrFCE03Atj(BtJqy>QS0LHN|!{rBXN4CYmvh#m1_ja5MaR(lF=ko60etwl<hVA+T6m?+Y6i-7gMA}D(VEOavgcKV)rHKoUWl0bHWHFHhM>fR-G%gutS*U96?5kfn&`uWXQnE?Gr+dh_<dK8Fw@eNNL7b0;lGHPB;C=_FKvb}XXvhFb4ve-0rf#+vCeIjv&0!d&M!FNESbl)R;3PZNuvS0ce~DGh?XZv(ck308Q9DDW>nv`-EOp8}G@ii9^Ny1@WBK4fuLD0vD-bPFEq53yv^+N*9JrVz72zkxLwq0alVB^rqAfQL3T&dyVYJ4opsZYkUHppCN|OrN7L#(2E5R3pA4_OSQ<JkIb<ShJu^eq6%gYc{L-uoaD6*czMEYivwa1(=49Yh?_Sq2{?)*q;gQTq$G%%q2DFjLmwHN5zpV}u4QXmxctMN-Ghn+-3Z)9971h(74eYOBBgS|`v*zY|8w=zJ*nNW7)$|>vE3UR-}<J-pC7J}#Vbu!gR3`_WJNTrqGV?q;>SuRpi{Zpe_Wk@4%9qf-uO=6Yvs-Io*Yw~c(-{9c+)X&5nr$zjVQzQe9W{uJKRUbz&HKyE;Vk~`);FWJ)T~98YLFBK4j%QgMI>PS#wrK)87jHO1EZc)Sr~F5uc_j+E(u!ELtVu+YCh_qO9#{^u(od`{25W>|GPIN|^nwav#DH{0*G2kTna%h)Z^#sl@r^2YQGcISc>1YtFL>A8AV<iCCSB{4C|t}ow<HXup$-N_R=!}fdBe-rJwgJ#o<{N;trvbj87(Z`nva9&e9*rI1MtCTdHKPxSO^02y8h4DWrIEGl2KOpyqghlMv0jM<40%G$II^kkK@M-$0!Q{X4i)T{eLMQAg?dzT#iJ>M5JUKfjt^ty|j5$7Lh}ZcnVjUdUGXG3-pn1r~1U?o4*VNPJ35PvH&Sr-mTgsg}{VGW#T7KKUvd%l3nBl?K@JUrLY@1_9-~tA>)LXrM|LMLigbD+Ja&eje@Q7DmJ(T3qU%rwKGsO;!2LRS&K#Gi^f{++xy6iQunG0M9J?6hINE(8AuU@ns~o6``E=NJ_}+&@T=kjJXuxx4msD|xjxRY;~;SuVF#j1g(;_LFhl5E+}Oi;2(;=#iAce`qfSHE=S1v`UjvAo!fFO%RAVN+!{GsO`LJ!YLZ%KBFgo}Thu#V9_ZgtoUY$!Q&;VUtTmaZlo`=|F64<%!V(pochg!+gMIsWLG_6mlwhqt`B+*en7t9%E*YQ1v`H{5{%;{3BY$t&L*v?YKE<qEhw10_K&|mUd5blx~h2IY&2Y>--Gz)T7t<~3-@PZ+bx7nx)SQaQ2`r;_JOw0HD55lxXZbOj_B3kq!h$>alW3y2g3XH?Q18%y)i~zKW<T3!^Q>}G8%xzLEu9cm`F^(-}K#WjmaUBdctr(=a>A3>F9s9~UXE((E6yYVNTjjopC-Qm|sMmr->SV#%c@XltBCo)fZb6~=*h~5qQ9-_uVs^Hx^33ydb_rUqTTkQn;TZDf()&K=^fMS@V>=f_K0=oZ(QdD(OILwv?*<X0IsoAmxHz3pkp40k*w>FK&8eozrG)m9;=xrL?KZ*&Fmo75+F~mRuY^4lOU_)-Um3N|Dq98|jr?VNEho|vojj&VjK`!9nP9;;e`d{ylP5dT!M0pna&{7k3X1|&MJQ|l?V}Qg`#9#d1ctJ-Dz)kdqS<K}44mq|(8i7WRLa1JY#`C~mOtvGT?kSbsj{h7(6Hm?6@wV?BXTbW<1y1Is0eU1XmJ@%<=UJC=JFCeCFsnipUv`OvS(R3Z)i0C0-{Q<H7fa8RO!Fn%PcYWH0lBSJN+e+1;Tf#R;j%;p1lRSQ38PvbPRMTzYJ5#D6i;Hlx2YeS|Z<Blw>x*{)kqD1XFGh9eKg93QY*0vc)u^mYt7&P518YxsO|c5XKxMU(zVejCciA(`!K;P9<UbeZ$fFs4i=Ia0_Mi24es9OPcmo$Y}xy2^pyrgkKwyYU}xwp$f(3gt$Nb=aG%EJkg9UD;AVVdQxGG@T_(%0n2R>3fChQJT~Ne2x}MTTUcQz1Qwj!NYb0TdsG7<dWZGc3KW^zKrH2Oz1c;Uys(3tSp-4?i6Y6d9CbPPt4W*K0^4rUFNmP9MGy%w(R$<+a+o`_{DSHc@-##XLzs|})A;W2BefA<blc!IDub#sr}(-SrO%1tphqwNww^@L|3F(cQ!8*TVJI^D(GAB|s8|8&g_U!yEgb!Uni?>86kC#bBY#A&$J`&?^E|&Hx9xhFPrYL>=Q0hSfsa)>hfzr(IC}3I#~OPDO~&SkAmrT70H6^XBpJ#clo+(P3Zoj8|HgkCapoIEo$-gb2FzT~&uwW|mou{wM-T%TQB)Vz{p{vAUPzKBy`M_?B{EZqB!`SKrH$zdi>}@ba4}!0s~4tRy_x5heT29wI&rdQ@V!<EG42?Gz4%X2gD11h>*z>?Ro7W;1S@vrGurOG13;<ud<k=zObCb4JdhQ@Oa}#rB@@ZFV`ZgiL@2Dxto(z4D@^$x5_rEn5kxD^EpWxLB1qS@QM_is@E8kIZicHOV*GFPKzLlXE`xd6O|$H(Qho?zs8zv&Mi%WJ$z8t)R(>KEEP_i&{E83)%=kb=cFl+>OX_uC2=$v+%a?Vf%Mo)y)1SDhSEIx6o{+wGOi>!Lv}9NWMg|@k+ZHkX@j0#_9keHf3G}*Bhn4)033}AmRHZaQiRu0KkIVJHOrLO8#{s4Tp!7ESl2C&RjB+lDg&QuqwouGh0Ej4UJkn|+*YsHg7h-~SJaf%cpX--5edgnIL1+_lKWj}(>B8=E+Qx~!HpE3BUt=f0<p-p|v{D4Kad>)Hr(Ve@<mud917c9$*H7E<3O&Y2f?J|gSA+4g0oY+rqB!$9-c;j53z<!Iz@rh9zd!(09gqf#_KFzwez(X;c)^@o=j27pxg%6dB}-Lk+QINq@q{=v5t-?TXfahTv(ggZQ=kh7q$L;eK|onP+Ti$p-w-W8J_esI6t#}~jf>g=SwHJqD_ZyihQmtc*siAlp5fL{eRCW3uc!%qorQ5M+-8`0UT?Gr@E@sZvMhBPGGbn`0!fXJ2|aY-6l_jzSHKSVHbgQ*?roS$UdU*$kw@sbI=L};cj%p;v;p8ia>tF7<NWo)Q^KXD0^tOVEcNh-$Hdn?ff+9x0zWeYs6Y(W72e_cfZI`N0J2S|X!XXjY8BtAGCg$SUMF!Wy{<@5C?(9db|4+TKLWe2Fob^Tx9<Kkv*qGmV??_64JN_-{zU@F@W?RHR)A+l5M{{x3+83C7cHvbXUkvGJUz{W3hMwHr-V}gqc^QmrKqK;6BKz3V$Gm}UQ{l6{2qM_!^-P<jI@n=3KipyZRzOMj=${JL4X_?6PVBH{;%K-%xJ!o8D~(^XQci3iIpt6vg*Uq$I0UeFpWc0XJYjG{XMa2`J2(xH8H7m?(zN)i{tZn(f}zsP$hZudqZ%5_<00@*_sr)!9a0tRK$rukdag^fsE}gIUpH_YSF350sQw2H(O9Yj*#Y-Skx~t{NUO>`Z!u+JKHNpl}i{TC^0s<1j{|v!ue?RW<|@ffb=0jPE@t#$r;At%kiu!=7*A%;&%w5jHxj4&`-uB9?vcx%6<eU5#J31jVC|SJ)O^f9HqIwLR#P@LhuK7{riMLLh14*XC#QIw0GIxLi*XCIIF>Zk-5jX^}Zxl9ANUP(<!(zalg7~pzi;Z0J<;1M+)Z=*^|EUeqEr&Jo>;T4@}Ej?e25s{V;g?k<=_oR`NbTCwKQFi?ND&H?g541KaA=_QXXF6ItN}_vvKD`~7{dqA&Ji3Gy{|nR8wA$85>2Jv!?}0V{6sqRhs|UumH7x_SIv6P;A2;bK|)ST<=xB?#yioMW6Le|bk>Lc$hbW3c?ih=iqiu%lfI<p{Xf*`Z&6X_s6ge&^5QyBE}KfY@9y6Fx5>b$-N^B)mWZAnhqC1Ehve8N~jn3^c-$10o~bbQQG-8Nyl7Q%&vhRD$KpH=Co1o{9|g6~RcB3=m}#2pUrY#1>8mBQw7TNddn5t9;c8D5p8WC}WF`=0Zoo<RE>NF*|>)jmJv(z8Qo#P$Fy61Rvi%cpe=!)J>HRw=Q)oTjSFXqIO0t5=Or?7!RS<5nxWGZJOUL^N(HkSLr~e<FKdINEBVp6k@#Ekx@0Sfx@l+Pj3d&s#R)0#>9XiCV7kPIe^%}4!!z0>uKA0CFMH~PBA_2UudPc;08pE%Z}?zLH)Y&nyL=C&3_6v`29^xQF581x<=`aqtb%J;OOM5F=*J2;j9y_*ADbSv{G%KdjNM&8nQo?FFIueOI^_mtq^rsxvltYi1lIGG){y|NhTL9u?qK)1+f0%qy~4if(7wwChgQsVK=hcb^+e_7G`Y7F;kwb-K%Fv^maLU(*eq3j7K%hCo$f<n>nPJYgdJpq<LPV8ETiVWWTCjeH$t25?j2bDdwa7lodl;nX-lWj0f-9NXe|7CjqjLD!s8Fqttw{BB=y3CiviSSbeWL*5ZF1!_tMtV8uQrbafbl(VkgU#SY!?Tt(_G=uS>u)juf6-9Dl&3btii?WT4I-4q)xNTJ!0McDFRu5niZK&;feHWcu?u!_-C`JRpo`<eASq8b@g5mrLDKaj_O+X~l+b1Pdy2uneJg_v|p6hugNF$e_E@-FO$`PaC#_LcOVDTbmd1Z{z)eMq1z&<`<uUnn#xV^0QQB<-eP17v=3hv^fK;xZGn|EdWDOSSwW(7z0Z?HsaPyg@qmn98dI9rEsO%rR*Fcp;Oxv5R}Ffhfo}fxmXg=)8YSd93}x8|%jzn-U79soE?lYHg1k7dkMr%Gj%uf&mJ|uZUz#9XJpL7~%pZk_`#H&I@~T>STJ?w<1FoE>FzNT%^xRo$uPcaKlncKZ+<x=7|NW4ZOoyQN1u)^xTApGk4WLNn@z>SN&+^$#<aM(=fkd<pBZ!bDV}vKDFR|IPSOHNWgfU_S0IrcuEDvK+o$^4j1x`Py;sq)CFq$flEw392fS<3r5F5nQLXsC79y{<A(IrVtOBYkimWN@4<FBKopKJS%K?-0o{BpoVdgBQTc6?tW^EyIXS<_oLsV@AD_r$kX^Plzi&Qg;`LAz<G;3JT;#{qo%k)7A}<1TypoU%oW#V7<UPRGG(69<=~b8<qIJn3bD$`C$C#$F*tjKT@q;ExFRESY%;R@StAl`AeE=VriGaY(k$)bLtp60Eolbxy78Otg{6sONuR}TsAzGjNeKBys<~ayvWv<cJibJF}Nj-HFyM$cK6BOz&<aqMTwJS{X&=qF?1oMG{(h7jB78}76&V_|Kl3EzsgE@d-{BE4LWjEqJXb*>~_87#~JVYf_ghtxCKnBKCrVSf5Jl}~c9&wqlv<Ic52Sd*jb<(cfDoOF_B=Is#{+yH~`2+v>tnR!6|B8JD>=XPn94g{c8|SZjX$bzoA{8pw9vX0t?rP`hEh4%^2gF#dJ%C9GOeenSwj4<BAl}MCadAno$ZX9Y9#!*0ahz%EOj;V3sekUM)=L*$h%Kql-~MYitKf=4*Cq6Wq-*05dHQgSHk9nT+3j$B_0Tv_D&FQ}Pe~KuCaRJbh<QqmyyF|Y9iF@3W)9NnHZitB#`v-FOpJ}58GMuzQ6dPE&dh!*B3gvLxccH0sV=l-7xz^5PjmmV<T4;r$U>THT^MA9aI|Rkdj&SU0<j<00rT(6LbNsLAy6*(a_#vo-h%=bXzT$V{DyCGL-S+(ZUYTj`Mg7R*BD@t5Ckk4wTgDO?SB{zxsbW98kM4}>-@YDe#5)FlI_?iC2-oolu^wsx+DD!PHeP}7LQL0)r$|TV0GJ)bjsM0Fc21Y=8Z@L{02=1nS+8t^raRQwn$F0WWLvAi*9P*Qa(worc(;!p5w97;Kb9v#!GvCUZoV;=<NB?SwflNGXM+H>oQr=kKk}!NPhb8fUm`ZkoEtMpo#=KthMJK1rmj+A4E#tDMk^1)lGIN$fv;p$Mh~YO<-f0^QrccYc2~0uLA31EQu&cla1YSX!N5o**un*yv?nt6EdDu8@Qdea^2Zv*UDkXmk;ZvCY#fK1Mc3!<r`63^in~R+C-4+kA{UT-G0fCZh#_W8K$GT#Cdd<d@@JV#6Zx4rbx||Q9Zwj@cMWO`-*xOi3if;qVw{pJxOQhX>)&$jiSsB6)~!G`56PivJ>PAuk?n)jDQ|q8L{u6K(RJCjAm;$K<x^Vb8vX6bT8g=m)h*~4V(~csYMA6)cZr!eCI-*tW`}n>Uh$*>0aa7V<^tVG5vkalH#$;b<>Ci#s6v~fkY*JcyEC>UAQ^Tj#6tOpwWfR=E~K|Kn4Pm4>N$p2_OAvsgY?3C4Vy%6!}QV%g_d7na6qMAbBr?PgKVWWb?pUToMUfNFHr?L;C7~COpX6hG9XDizr6}vp$6VGJ4=ch2h0mJMX*Eq*Jqb06e1FfQQV=%+0IR1B~dHiKGm~lXS$>0}l(J(Ei3MPC49I%5ui+2Uf(XoIis-6!q{X(i#Kp271X0EMo||&V%(nkVh<dvfm;6MC{Lpv+s+$4*fmfL09ggfN&B`d6&=Wt@Ga5RXe*cvW^4&g4oAF940{nDou^inS;1m8kT|*S4;^1c&1x#7M<5WgFbCbdKE+`Nk60IKZ1U4OOX8^<re@A3;jqldIOBP%!zqT5g?Qnpm_VDyljhf>~YV@;>2sN3__($08i{B@no4G1oK$@JKaB#WD6oNg)zR5vU=6C4`Ly)iW)$VCg1<i86FNpDH~L>Z>P0(xIHQH%DCm59x!HAehbbQ5jR0AU91<x<&HSTU^}1~0LWa~`g8?InKA-At=*ZKCILksSaB}U44cRmIHXny2-O6Y#e)~}qS&Wr#$EWKx_)$P!^;`M{}awTX=kOVuvL7J8HL!k$~QU%U^V$Ru-^(y?z?KpNR*wQ&JF_l-&Z9w%U5E8M1RHC-iisryRS=|!^f`EiYXdv(B~eG<L7lDD5nfCnHO@(3&*~N*N9ssWWeMo3dM|wmPaN0EIDtXxIXOjPi*MkFpBC9tq)Rr5wfDLRjPZFG0pP|QCe;~X|FV^oFn2WOpCrKqRj!Iy2h!cu@SFs+*36+6OZ0V03E{OA=YpIXYXvAN4*h=&@DK%7!(aIjjn~PF^~)SiODXGc3nb~Bf0SyT#FKn{MY0)D0`OeBrfE#fqdAj!ih)>*BSTgB>sNZezwdQvOnu--7Fr}tSixPNSmQ~TxFxtXa6O~#;uXrvY4HtwK&8Df!+sR)F<Hy=Rs{9<|J;zxs&)r5V9m?E%Tb1QGu8?z<3Wgg@llfW?3pD+~EI+^IKL7Itv&;1~={bw6DsLTjBPhp%n}GCjCDYqR(E2kRO>v^-TrM4I-TurR@%T*N>b)f3Loq%+WeV0e;;oOx=2E7D2JfauDLqGa674D8%8ueB5U6y$@W?tag$Cv_mW&Q+&eu0JhN4PQ2$(icS$6I6bCME=0ucd9kxg0m*zyIGLQU99}(ZckT~37qK)_p(-cHf-X|DtC2Glh|tf_bKahG^v4ugh6agnVmf^^9aG@~gcD0S&z+)QAVwE0?)S59;I$i?uC=PNKm}Ue+BzPQPiP~z_DG49FSkh*Nx?hoL%S<yO>7b^pXm8wjK*n_d)#DYjZ>Dl=+OWPtg*i;)guE9LG!B%F0v9!%|8)Ho8vNh5b9uTZyqiMu1Dy!F>QO)D3}DWK1hgn)^~YaIE4W%h`*tZ6?hdS#@(<SzL~aKV>pScAK4kEaGHVSU0lkZki0>+O>$HmK4XmflPI!RjyT*AT`ZCBF>#*4A<HT3JCjmPaX{J(u7zt>xX1-0m~2TJ46jPd%;)m~9)I(_A5&1-jaS3z6k~u>L6^mAV+WR^dRcsitgwrxWS82C_0IP=<C;Kw8oOcmCCP$0)tdOUoLyftV9u$HkK0zkMp^Q2n-VydkvrittuGW8!s+k972YOUZBlY1wZu9Zjv5hO4yOi}dl|3vkF~QvO)Q@mRO9ac@TzNIvNyBPaW=p+7*59`&1BAtR(KrSF<?R+4Q^RM>LSn%eK3+1RCZ6=4T|}Gg$gTg%(H<CX(KSKBmq?;!tx#0iMs!0K%6377-J)0@satENHT<WeqX(v)1+uG)$n!s6>OB~f0{4OzD}az-4s-}fhD49;EvuJj3KKwA+*+hY_bIhOB2~L36nsuRcAIsAg9@xeg$E*KnB2q*<jVxO!0_n<D-)&9KOU@-H-CBX`*!1DSfh|P=EW3TnM;#cz`Ex>Z}H0O6!hPh8hG;qt6UAf@b={luL9uOP|>%-E*lLLpTLT)J}w}PSW)liH|x7tc&X6gU~_Uf1{=qh~xHBPN-ORz8a#9J!fXvkDze1E(6hmF<jVhz8^)i3o%Gk+ILmTdZi1>s)gGJGxkZ!Ug0mnSW_mQ%Pj0;GAw3M6UFz213;>EFWDRUa2s8zL%t$m%?AE+V-4JI!$YrnxDRtF>*_;l@Uwb;8r7khz(x<Vi{I}WEgK;nm{j^vdoi==Qc<$~H_`(QHbS^3?rW-S+z2x3;S^F;D-(E_xMX=r0t+^W03Wk&>6FbU{AUZaSbP6eUC$#%!QeG;bh=#)JMO~s0##UTH+>tRp(E?k?QC<{%O3QzoD{rWplinzCpr0XbVCdVr%{{~8vm=DL=W`T|E4kVz*ivS#@{p@cYy7n!f%DiyJ^afmr9hALq~cNR9IMwDX^Dl20#u|0NC1;GI5SG!e*gn_b>foU29oJU?AAnMYdEMzG;pL%gDtg{4lUSJ6#e}-OWu3UkAZRQH#}2N;QJ+7+fc?MaMHXwNW^eO6;^YHVFu4T1ZhHY&E0p*`buQ+KCwDBa<bVny_ZF1<D^y<s@ZMZ){GDG<NzGFJLVWzOF^QhB?~5>dDgpAiUj1inmi@=am<D8BhwFG}^63K?=&=5)`P6+g}oJgb1xR#pNn6(FUH#F^Qckp6R^em}n23ImiRe=f2YoV}$1A;PQ%((I%cU{@t;r&>8J`nc^=_(TB|U$WD~Ghoq6txc&tXR>o4XxS03&UjovZEYN0<4d}U%8(Bjo5(WW$y$Q97dMe3Ms1)#92__YO)l={q_OJyxUH5?|nW@AH!LuCwPrw20M#@Noz}y5Gw&xuc8yT&8z1m!KyPui6)3y`6hfoh9a=Y=foIBu*KGzY#zGsWc<Q(sF4?lXO4`Ds&0hg3IG$<rf6BE+T_+R5ba3lOvVuXX@O8EzT3!29a!Eb^!yc8+Dc@Dmv*tiR;--t`hZ{$4%+b-6C8c^<}(!(3wb!u87<x~k)>ek~P25Gd0ozs|8(&ni^z?uI2<IJ=|t78#z^U<DSuSQdDP!AKPd>sV|G!P`^6P{fK$CMZ)QhpSVj_%m(i2-YL(dl%8Vm(=D6TVj0;IVR+=_6@}VX7h>ip8x>b^-x>{;ygWM%Lmtg>=N1BBr~n=f6`xVD&T=x%ChofYCV!bb@YCcv`?G@_sv`1yAkHi7W?Uz*&6dOSNWR8%}KDDZ=TL*85f>(?-8GxMi3QtZMW$g*!IF0K1IsU*@R=s%6yATy$g_R^oaIa2UT~m*6x_v`_ttR)GVa5^c>`#`jI|KzzGDub{Lfj+f9Pb1z@eBZ1M*^b^GX^yNE2;jdEmgAxbOK#3PVRzi7uWj^&WYu{*!zL~ubMDMA5LG6W(0`w^qVPxpFHy|Puc6}FA@a7#Jy~CM{<oGgQotX0`!2U6%m4zaIer3U+b7YUUaQkz96p;)-p}(;v^-bliO*k%F4Tvm8PNK-b%nHG0H_=2<ne@2Bsn;t?wePW>drs}nhYnCHl#{@+B?_Gi$(U`0COiAcQEV%%E799n!6FluZOOs%pR^^A??i#%#6U0J2f+`cDL{RvhWY(m&oyB*)wFppTEPROL9~Mq`D^s4s)v(};^ORz+{oMH^Y~<Vo2-9KO^20dFPdYOI~gCKx|$AOOi((S#Y#*7`x<5vB0})ngw05-bPd#+sxIpGUNuPAfmF)A1hqQcOYq)`s^MFL!9WkL*4rfG6;2qu;Ddm=RjD5LL3aKX#bvcXyt~=weCd925nrv>>$)80FP~#H=GGP3HD3mAjIPA(4^NZ$w3dY9UY7h*(#d@r7Q>ymHbFWQ-%yS#F;kI_$t5c^Tk!I=lD4?xh$cAP%P+902xx7)h~Qg^EEmP~umS5^B1d34ocZz(g&ri)fXwns7!Qgqi{V0}FuO^%_zqIJF?~9`j*ezAT<rO<)g|2GnCq$)t&Sx1mRG^}pF6#VR!P3vW`6E16yP3PXbE>dJ7fO?S3b>V{_wFJ$+KAq0t)!pUKB4-r&AKE6{7f&)iA_LAFCh=ej5z&Qq_1Dg5+;gjhuAeBPK+Zd!n491c@SU?R<GKuMJeM_g9ewIxotMOwJ{w5EKds_iUI*y`9fdGgo0-@he7h#-8y?n6}}P{8Y7D#JG(LaAVXEusDx_$^AI*_RWY64MnAe)bNIVo1f6&HhXy!v3;D!0ivxB^Bhctqw<~MX*ywOkva7J?J3rUY$q8xMf82Cf?#l-tyBcLEuiweR|8N(lc@p~PV0%lxB1r6SVY14cpM-srkj3Jh4qUb#)5Jna{dC0Xox9MD`GGw8UR))0h%le-u-3E>vB2)Kzw7;>fw8p5q<<Sf)u7Zcp^VTqTicKcvZoc_hZ8}&4(i+qFAmR2L%L3LDng-P@)5<sxJt|*kaWiXM-T_CNflo7#K}82<kc}>s~ib<pv*uns0e1M_GtcS>~HW$xl(7Nw=TwU+o`UE&%3UUQC8Fm$nN6d<bR@>a2spdnw)U*csP%z;LJAWW;Z1Tyi;9sYCInrRU&PVN2>g4qpu?DCTIclOAQ)au{_dEdJ;VqsU&W<2s=1fh4OsSiQ9q1)07hD&KZQg8<J2dv(t9)FHY0dgI+*i=-oTLPC0C0oy87uY${F9jMchN?{Im#0`lRI{29Q?uEVswp;-A;XFoqbu5_xny>XKr1e6PU0EyGUG~X3F|t)anT#S7GdxG9S5BseUlh_US>z8iOpz@XRL{{JuC%aq!Z~J;nTL08GZbq|rE;n5o}M2SJkp;*c026(4Sq;o3p9AsD=#EKt%Kkmy}){@*%dHjA7Ilw^rydC3G0jZWxYImuzFFzUq0|=t)b(#(x5KehE4P@kap!I*<|ntg`|cB8v5Cnc;-Hgl3b4W4%(s1v{*GNXA~=D%@^ck_4S9%*e^Id2&LKoLqRcX0Ys?DmQ>Wo#sYg>y<|ah4L^hs68;``96B7{XC!#Spin-Cb1>(is@+<w7en>a`A|(^>jcrI^}yXX!ma(oN9|0)MLVFBF~y?T>TR5?go*)xX?%UDHVcN~+R<IP?c03HiBoTHS@2cn@Cdk1LM8@Tobb;t4^8f4Ttf`mC%7Ud`j<-o^;m!i0(%as`4^3<&p$)WRyBqJ-Bj`{c==SsWRNqqDY#4k-^Iz0a5Rw*FCoXFhQ&gwfN}F9B7pfy#ZH6|n|z`?6Nb7oH<=z3CecB#Gf#2<vwN$!O50OH8HGeS6d6iq7+7+mti{h$BwUQ-s*hq|F@Ifr4o#XXPlsE$DT5Ggv1b#$d4ETBsx!U+O_XI=?*@n|kXqhJ&CM63(?@yp#(te*m<{Rz&#%UXfRlgx8{X1~E={AH2`>!H2G4<C>V|!FYz~x7j$5fzTx7n<Pwe64bc}TUuXt!oxT94CK8v!B8e|PU=nKL;_kkCejpP6u!0Pt8+}J+?E0AK8y6~F{a+LxW1GoF<MHnG?fx_2BT0B)w15+i^up_A>OAtRY`B4wJ_o*Y-MvLN&59YjAY>3N<WtM9eW-{f}AwC@}RT&1)utJ>`R9E@_ZXvS%6?Kv#SXNL5gTw5T9T8U$XXn<EFuVe=dtQN%xe-P^l!=6D@7J-L7E7Ni>xoRaSod6Nj07%h&W-plA*WIJO{3I~O4gz|PG7`7(b=;-SXk5`mFEkb)MVpCbI=ekBeXocjPr6r=lDE_BT{0#+g)}hdCOl1e9tj19Sw&W8bZ@k3n27CUt&*Gh!FU|Xr&oiHu}X?xzKMP{SCynMHtVHLCi_k^Fdn?Iu|;!)^k+dS~K3@jSxra`I{T2G%!$U5x2eq!GPtIt9<OMMFZ?DTR2eC)x~LTE6y^g!KoIZ!@oRMD<Ye7RRBp_Ne6%=Ezg<NG1WP8mX0y{z~Vb6*I5A1o^w_UB0tTcPzfzRWktoOs+~kEOGC;egnO;VKTku~v`?y2bS4~fp3eL1EWRJyyDJ~O*$p&N+X$Xj=1<SS+JdCdn#wqBdRAX9t;~-wV^Yc6Ir$F;O_)!BlvsjRJWQ2p4=uQ=YDQ4>UvbnTT*{M%P8T^Unh)+^=(y<YgN7r7d0oUJi5bDit1{A1-{tIt9_6=)U9tF)%ta;w!$sSMT|VXiQyS2<&TIz-6|XSAQh8=%8{7=6^RE!$xnKyn2*lwWXdt4UWyUsfFlOU~kh2eyg@w#wLWs2)_%NWrkP_r5B8u56ScTerL86!m8&qwb1B#Ge>C}_)B9`*b<h|4>+}u&GvC+(vfOAofz_YSRV-X_$50Z)Ga3JYxVySFgMG#3krqhNvlG~fb4wkv;7^0nnwHTp-b;rh6=Z&+1lF-8q=OgVK%s*cb2B$fKA(=^$3^DEu06fW%#^06<5xNdC628O}4=aw~OEScZE?_eca4uF+f}B|Cqzutr7gL$j2c(0RA!p=*Nd82K_V5WF#t)8+HzGBw*(Bdc;`k30AtG%4`4Y3w2Ge9C_!A+l3&fu<*lq)1&9PN7cY$I>J8snwc`nD01ED#P&1%cwrurNz2+E}sD-=+Ai3vMd9XRg4cG2AcdeabA9UblUfz{HGxcm==jHWcCS6+znK`LOBhA>pKsudEWhL$$L>P1RyNfXH4qB+FA@Ob%n+L=Q%!DBzj5?MOu`u{B&4ghFoK4&6#)8x7cnCO_H3qrGyzNp1!7D8BGC_~ihUX+j@cGFMp8fTTSjvL|!Y)W#i^F40RMVqGR0`fniEiEJeV04r_X>H;pDKc8MI5kqM9)2eitHGc#at*9&JxUk3(}QmXHVl>>;S^xj_l&jVTQWDYP~%NllwfM$K&_9(3;hiFPHO@+%&%x)p><PBR?^k)3PH6=L<{C|B@!#fC`i4j?u4vvlE5d~manZBFfdKe?WPUPG9HWVOA<JkQEwEN!eZDwJ5EEC219Q3ysm17O2d;dA0?S_8UKfm2@#yD45evXV9POX<dp+Yl60x9Y6FT5Wn(uR?AqGzXa&$aCfH@bG^FDaw0eFbaRcmpJ%J<zP!d)}@WtPtaAk4~k(Q)Go9}T~IyIR02dc)<B67&*o4dGbA4r}B1aJxXTM+wli3^^!**Va*BP5uv2En;Vk?g6wF_%=2D^(kQgls>9+`E*9i@`Lc;uJb37?vH%pNI<W$p~{O3l(Qn9Z_ZIPDSyc;Q5MZ=ihv7VPZ{3x3(lmWqtteoRek|k)G~h0Go^igJ@+OI|ju#-JGo=YH5g}dM$WgUHQYVVx0oFrb%TdYER~`3W*n5Ec-(8St%{lae5_D`Ga!__~i+qV!sknol0RB<^H}SUUeaf)=+dWiQ;k!72Yom4g_0IK2?j(ppjKRTI6Bg`#FL^ob|q|G1LE___qEEs>G+R$iEPjk!gPQ!({upiBxyTB<4^RKK&z2?3`?zY^A&zbNINN(-ET?+ZCj_><BvX+4H#@%(~jQ9%AbG2%LkT;Hi&Y_kQ#5nTm^r6vmj*1H$*}!hKE`UfFD^Qd%o^@wAIK^l%!c1AVmoZ?#P35muAnxs*$fPSMNtu<&B_#D*aUCXd#fuey?n2J4qe-b)1;Lr7zw4W=a-*^>7w&tu%S-{NOSQM8`YSP&IoP9z^QSN$Z$JVl6?tmNWKOCB`jW+w&t9H)x<%s8!>79fA53p&E$m9#R!M))ujU{!{lL=RZXhnq-qV{9Ba1ti)5o=EPT(Ti6;uxu%b(>QyZqno!*PA$dNXmiAYelxjS<v}rTT_I`AjV*SD1TnZ=kNt@&?AX>$(roLayNex^3&RmZP}3G8SO_^KfN=*E_{$dXQ3yMHW_%4ULdi~Q3Qi1P1z>OT@^_rhkh~gD5)#LqGW&!}226GN{mI=m8uce0p35(U?l&o4xcnO39Pi-s##-HLN$Br-*7aC>)S!jl>IQboCUTyyU<ydkc|{E;CNXzI0ox<vFURn(<_jHk{huk!y<R>fAgZ$Ar}eKBIqitiCdHh}J;}5^o)CR>yE8h;=8oPQ99&Uq4P=!(kvR#6x)p2cX{5X2rImwpEUVXdLSUFFg*&s-bbxX8lj!Js0X?hgQvjB@p&3hQ$q6#e$?+Qx-mr|iJKa}pK*)qudYXoI5!d04A-0}QEj!G#fvspMAhB(VD6!@~5Ub9VLh25+hHd}r&=smY#DT*1Gv7j6JgWj~$Z5s5rJK3)!@P;Lf(p|j8fEO^OGq(o|8$}FZ{?pdkhx&p(?r3<e^ti^`%>JLYE#p$ID8NAo%S&-rkTi0x^-pQ4Zb|H0<`!jjQAoWERLSTuu9Ur;sZdkO-yS-(Jf!swA@HCzTEJ&y*{HNmaz;k>OKG|_cx1w#c==C%ND|vM(9Rd4x}GPD-{~#l>RP^?Y1h~f!-GB7{cQBn<ef%G`ZFOGd&}%PWr%F`THjXBTFc>9B-NQfzzu^o>|8~f{N@hTm3`CP+*V|$GArGUVG(SD1`;e*m$HE++CR>4ZapDLGUReDRcCQSnZZFTQq*1#r=SU(%x@b7k`ZBe+8iV7yb4)hI%0+Y3<-i=z57>mwkc&9{~#Wh(<aTe@#xLq})+5QqvoR?VI8%1~9xtAicp{FGSFsUvy)4ym@7dnwqJ>Q5*+qs>^y(BSk!<sDmnK0pHnM2i4TZF%cqQpn&TF<_8J={$_?lJy<=AhFYR?s6l3Q%wD_{CAaJY-|Q*QI05`Sn1@fgG{=U}0Ovx{N0eKW3Wsyc?}HKwTvJrP%PrqA_ds1DobYkWD?>Ux86SvS(~fW1Y)84vJ-er9%I>Qs99pFi;C-ruh{<9JB~HoEVRj?5dY|wZKJ=tw?Hf)IFSyD+K4eq}3#HTZ(VT9qV$S$(7Of(?lf%g_&I$97jB4Ys=Nmb6>gMQ}6?y0i{#O{_9>U%O{VnsDC(td{=(DV$o}@uCOW|RQjBMu7@73ok=Ix*|AU}2&p;ewmpbh#f4TeHlR;210qW%0%d)8hC69w{?loBu-{l@EBn+-;7p5zgak77&QlDC1==$S!uE9dzLt!oBhWVD-1NpQH;BU1NY-xk!xbJJxnXmzBv)Mx?}e{G&u9;eGp9-V6!i4jUkR4aUy#Rc3f1eS!|v&8V6^$7<hI?9r6vg#)}3(}`^i`~3i9^CSPXS&2SSh6WOWB}Dwk6ech4mGi5FNFpDZR8DQQ<&;Y;wPIF<{GI}@@i9oAWjaWpU)%qbO3KilLi=v@TcuDndb@U#>5T(jt+!;=89~JGR|zg{IBpyC^<|^UTi@?`R=f)x8JCJ4t0r-?YUm1)zZ;mBLp*LVI3R~`FN)>7`pM}B4}$-6j1lo%c1roKA|N(Hx9G>^?Vra3ZBFGvK^c98&!$*M-dsa>m#kew<5+8LDiJ91wwJR+Z?i30N})a1nAS}*z08B3y-@{NT)`=8=OI^8`a~;P1k#st)|_+SD8UCtU^n)3;%k-W0x&>-3pq0>`W0k)l?|fv>tgqLxpDO0v3x3s-kf;qg9TvtB274yXo4$GiigECoxiO$he0-4q^F<z#UGTzGXcKkH!;3lt2fcrsRq<xfRr*IwJ=_><GO0U(Tz`;zX}gl=4}n>vUa4?WkxE7{LbqC>33(1vX=&@lN@%7va)kj6h0?<2s^mJub29aE0-A1nBq~4H33l=@HJN&Avh5(jO7{?6*?4nu#$dPL6;Xhv<w70Ouhr@u$zKzX_+LR{K5SbK!3?>KQJ$**j<d1m9t@$AHc@qXPJ7RJTjXh645F69NmG#M_h^yGO+Lmrs-?Be-`?Tn-IZO1&h_0bzUKS(5=xTA4$QlAYCRj@opL36GGRt#<W##GVGoDZj}`c$!E2D}E8ls&nF4IeMKnJL-4t6LGM%hZN(X?aV(!0%;$b6x;FL8V-q2Y09>XEj`~6vv@km3z4k*{L{f;#dpi^W>^^4Ed>lSnd5r4+<v{C?dF=&>8=at{s|}uKPTXY559p43=~m#^*SY3WnH5ItSZVwlC}HgPzf|&L6z4<G0EL9^%f@?)7rKO&0o~Cw1f|keUIC+b6Gm0k0{FD@dC0O*b<H-9lBCG?~RN{d!3yWhT96iS1WpDM%mEf#yMC_aU3t68)>M5p|Bl5Z)ofsO=<>lU`?Yi0$yf*R!m_&Q%1&qCL+Lfc<3+h6J`M~on_cu73;#a93GL&2Du^$2833eeT8dKI2p9@3~HgO6aka~VBsA0X=x;&=P3c^ghLv6S!$&pCeX1%g8)!rMd>*JuI74!g{$n9*3E3(^zxi!kLMyV)tL~T+Q@rB39Qw@8@VQ}R+=`np^H3dnF6dp43qWGDS=(2`UrY3^Jga#9}|V!dFJr&FB=WP3ykKiqiZRUQ$aV)reuF~tVEGD_LcGNU!wyo;Cb_-vRgou)!AB4ZO?eHEN(m&<WMiw4vxQ!FwF+z>xH-Ht}X1X|7)nyZ0KXF$?2dO<<<h`IFfN~wxvxT-yXu@kr9zHB<lYQ9qmub>TEpAh<F)HXPFI<hE1js4c04)@7261&#kL4tcGvm6ZN&)CFYD(qz8znidqSyL;1tdC~pW&C!eq>QjWPv`W!cHTpsbN8k`REDrrkr;DT8SQ<P$EZ7cnc-r$ZpnylphW8P_gjLXB+aiXndDlZ`S8Hne*MaI${iKXkVnVTWVMqpN@sJ23uVsDFXsOAYgq=>T<TTKdc&NLVq?Q)CGWy5Ww8}xR`^kp-<-#_0DY@(4t0R7cvbpO@+vy+BwYF-&m^jXmgMIcJ8+~-&87CVEPdQi!U%HQ2y8^VH>gcX+PC~yARWd^*+-q~?Fr)A2OAj^1fbbX9jolb*I09<GS?e*Zg7#I*39~E6%J{+d%Ji$;3{~E1jrDTZqB0_;fa+6F_*Rzu0fzv1y&~knMmzWcP-Ul>m=FiZ9zd`f#6E8KLqAnxn*#kWtC6G}E+Jb`7vORQ|?YUMT4wUyK9BQ<o*uR)w$WEZyVIda?P(BMl44VB2%SOSa7(4`EvjaCQJ7eKG%c_n<`rm}G8vMNR=<Da~t=vAU)Qb*v(=p4g!yA!mB<*OIH?3RHyFZdAkS7M9QBL;c^9e1meHg3-R2H&XU?eXn7&@U01RojlRmP&;m)JoJ|F?yM8c}~EL`$l`6_gy{{;^_;jff&v_GGVNaI?|D=Yw1(@#Zr!-99lIdVMD{cx1lWE<(*O>rk3=Y$41s6OA+QA#YOR$<fi9Aq@Hu!RN#S9$)T57Bpw&eouS5o5?ZqyMcCJ1hM6hyTo!gD*q|6P-CnJ>lAVq$2>z~9^N5Zz^8|8iq4iz(KJBeJ63C~V@nH(Ty0khsQX#kyIsx71pz=jl2+h6S#$tYHc@-l=wQ*B6FjX2CY{#Q2)JFgy%7Le*r3$oQ^<EcqXX;-0l0FXbA_;)9V>#lKiE|@#G>y@B!+&L8Z*b{&8*gy#nwl2PylVb{Zdi(nTK93jC>UN(7^hAz?ZKko!NV>D|Bss4#oN;xE?IbWi*+NgVzq<Y&)K8n+PVzYWc&Cr^YaPCEa^f)g%L*iCa~ZXTTlL&Bz>v9!Ei@v8IFJ@zB^#e7S-871_d~N9bh@67QfwBBXJq9G&irq)PcKv_J?#%w-sIg0jU)X~ILsrVeHF_pTLuNc~V<br8Biy!%<oe;q4d@)Eb<?{LZFQl*IX2Uikwt%+h%tfy4SQzILl{pqvrIS?ElQfWgS2IZk>Y3GYqeh3VLN5wwD8}^<OX(U1!S8@k+l8Xw5Yw0j@%Oh|-9!`KM!5e<pv<WTbwIwR!?L6(e0TW=eZgW%w9Yduy)0h9;g{Y>N`%?3WBOGm<1GZ7T-MsE*lp_=<Sguz2ChXpNho$+ZZ-PlYk9qv-(g4ViP`4N;Lu;#)9-k<N)h0<>PLA%(`+j+rA9?+c;N;QxkrrE-mP&FcCjk4U0Znd>6Stj3bdHJfEjO%>aIhzYk|5eU$goc2Qw21wB*CMEh!4CT=x9m{i!>yFOJ@CQ=c3Q9C1E}?j?re5=i0r50;wbu5sQ#x(sINRk=MI(FXqi`7!B2@mKS9-R%}no`_`CiV!t?td$hE2J+IsK7JVQ93``HWn})4<_VHWMD1*^Uy;Xr8Uxiq|tqwi)<lRoen-SrVW-Nvn@O9&&>s!+%^eubt&_*{z5NhiVTvB={JWp0W+}|AW)T^DlZ{Pt1z8<$mpO$zK;9+)`zV(D0U%fauVS9+%CUNd|_Y=H{4OQW?k3oyvDcLGC+l9Kpt@}`RdYn86E{XM?kfsoSuLuQqUYir8TZdRc0}xm97$Ls8fQ0Q$Fh~*)x(`u|jJEv`d$gs>spi2SZ++3=r4{jDkJ|JJ*MqfVrIQ35HBZowGL#9F$WKY(^4d72&o@%YDPAl*`k1Xrzim^fuQxJXEJLg;*}xdSc<Bd5H|w+o?u1AXGDF>>tm+N_gcMvb$b|&+CPRDaT@8vJM`V(Sb=!pWuLpF;8mX}W4U97waIOdjA^mAEO~vq(+^X=g15TrP;io8pLCe-e^gZfWHy@_xEQ2%P6q_;dP^ut{t(;w#+%Cm;u;LLHwsDrShlpAsdM73M%*2bH=fARxqn!JoDSB{nts`w7(P}I3JI*UB;(;g_kJ*0SuVC3+@9HYctwNW)I58#vD8e>QUerWbvw<9`C>qkjw|@~jQ-I~eyDaoa*(rN2f+ujEv3^O(@ITzKm=k<(SXwlESjT_zEqD-LQEv6G_}0%qLiN>YFd(;Z9myI5KxCMKlV=+2vkXBWf=5F--gcF+%b#KvpIq(5m>d8t9p`bU3>(C%2l(rdRrbOrO@%vVZPRZ*?UMhzx2{SR7$+8gIXLm1=whRj#~uc9p7<CdXXO~u!`)^+7J7t-<k3)r_*kCUiH!}{{xG1eRap}rkJA-Jvw=M_L4gn-_GA=@@n!t^onNe(`;4OD1|rp+#OOq5Rne2v-v!$zTmx?O;Px6wXu1zAFdkYmxOyBBu*{>unRe<Wu9&%K$$Smtm~R|k#fA%+mpLZ246;n_E{$FZx*jgjrx=t#I4vAYR!Yaz6`l~2#YmkraavR~m=CFi5h1y>g1GaY5}q0WhXI5G)Cx4avjVH?X2;k%<#f-iqKq@<+bNSu+!41}f~lTWEYU2&6>xGDr$-A(rd@b+Tj;!O<pFzu9Mi8n(W3TH$yiGW++2HGQg!c3GB6bcA=9hsTMP+Zf#+-5(MeN@=JvMJz(;o!O0}s`*`tA}7M-qqTTwU=JsUiq8Nad2#U|uJ3ML@3u|SX9tuaMo%mD#WsGS(mP+tSluk;OA6J$}J#J9_lxv077Y-g68Diz*_A?E~u`1cqNt9GGKp;6^}pD3vYPKi3iU&W4Iiu7S*{z^zG-T}oXVXclOYm465n><6FgX^9aM3^T)l}NQ;mbQ^LgEN^uy7_vN>W&^X9yqI8?%Gfs&U29l5#TRCBwFIB7ytp0^W}|Ujo++7xpof_RvoenHabzhTHK`P>X;n78M}0V3*#B<K=>M0XflI=gh*i=ZH|udK8L;6fQrEGHa`4<2)Y5zvkJ+wzgD%k7s&lIdT7Lf25#i_`DOiC|LXIT%jb!_3!M^^`lJ24_;vG)e<c4WUPd&rD|ioEHtw{RU~~3D_}VHMatx3wf}ow(0JDgS)p&D|mnZN!2R&T*9m*`Sc-pOsd+3Q2a5Bi1_$eXuni4dMUGyV1SQWQFzQK>cK^xnGaRs{mEcIHHd$B$BZqWrEGY*)Aj1hLTmqsR}VMT>RaK5!mQlG!xOT^Ica{mL+i)|HT_gQH;Va-DrYMBL}XZ1drdt}1Ft`Z<`A=j0AJ6yWx`hsln)BoAgnq+tZ0Y8ANTe0!8>+G@khu$rY#yi{Xg~lh54j@0f41JKhb;5E+><KVFx)_fEC|iGgtu`tn!q9dEh0gcj48!Tg_Ou$2ThSL?{KUAH`V_;(Q-pb!0149W7P{dFNTy8=EF=1+wvQV@y`21G=F<Ed1Kz$@e1&DV{m!V+t$LuuTANuLyZ;rdy2P<L0Iit}$aSM(42+%ZKBXD>@o?pmn;8SggcmoTkx8M*^g>L0*3NNAo`EM^<k$d`K*Ul2$K$Z(VfIy&vzsnXfpzzy8?^iZdXh#cPTVYugL)uPLjfEeI*U2hg!o4~4i25t2nrg=wthu5!8bTxqqck!dQX%kZNJTLpEih#;H%RJiSegm;g6BwGFy243>%9cSS#~|V_5sF)ZfgHiypg=d)VJdnt+i;GLr3s9QWb%6$(w|r7TpOvkZg>cLL=g(Zk5F5#l)wLK6&rY6t7O%2se6(t}XVA(H}_4kqZ_#6}|)r}cxHs}5>Rl?f`}BVObhB^CK#zv;z%q?Y{2+0_loeI;lrdq=<FwE_vAZWHGvmX*d0(3e_O$J$a7txq?HV?0xA9(>`?XDT$ehA&*F7>zT)$>IM8NZKrhG#m!O<`$>V_&RKDH(7PW?wSU+8%TA#K_Cv`fkK38otwtpKuDFnm;uZ5RX&zMX-#49kXe*IxoS#{L1{<`oFp0MnrPZ^%%-|ogmz6j^39J_)b$BGExrcA7VUPaiw;xI(ZVUMUV(o!d*gcHdCFW@AZsXH0-dwL>2YUpy6{P&D~X~a%=sjVLx%Kzr?mB)YN6qRm+HyQ0x%!Mrx0#HQLFTGVYDaH@bx<i&44q1x4lAi5CM5i<E<eeynV-PnB7<=JMfICf|@KLtXWO5s$LyKlI0G}i4J~zd}v~tLe4Qe!S?5bL25@BsUd_ZuArZ@Eq_ku(1{Q)FFL-auMFa=1R`XR$63eC0Yv5jmv+;X@mJHl4aOTBI-=V`58g<(C~9$4;JOZ3D=kEywS9t06Z3%$&)zD6=Gi|zrq3JxM?~c+^@W(hI@)9x0nAEixM9@qyXzjg`z^bb*>DV$EGn)XAgsC8h)g|&;>tsIdBw~{ffIUlMnc6UN25Pht2VE~<e9vfGID6>E@dKAo-wTu<J4s)L`M#SmmC+w^KX0Xv5^RLc`6LJ0cmV<=*$1fZm>If1%*Yo2K)2}z)0Ym!`@X7iT~+Q(83*zY{xb~d^AwRQJq(%>pxlJwh0H=dy$efjm-)jIa-v&kZ*oc0tb(if#lmBN`5W2njf|NrN@i9+4_ov+x(C^P56=s5bKxUI&ikcV-$f%F<BU(l=_x2c?LuyZcx724d-$v4>1kC%s{1ze=zib@M7-=&!^yG1i`p7E0U%PO4F!#b7}l#KUy+5zn`EYYRQdsq+wdUS4{7u@1b)Cz-k`96;~^Ave3-K*Y$1F07%31a<+f|LCkM%0cC#r4wY_)*K@zdhHmd#;@3GNhM76eEiBvO6auS`bm3lg^YUVH1^%4M>h0#4^Y~bLEKa`K$(E@nN`z_2vVN6VWXnEN_W4q7rNp_O)DRvBkHZK(*Zx+4It5Ub=m<_Trp|j<ubkzjMP(k~q!&s+rOEcpLftOo<h_N}`9`sbIE_oGNX!oeWVjU80#yd-c2Mzs;yN_hPE_GWv&GRgB3O7RvMt(7q{`|ef6(A4_jH(U@|DUDa9SdZugY-Lz$#6iif)FvV65=Rsfh7`|M(@^rnp#>CYVhzZoTj1X>P<>s9g!GEG!G35k+^6q^Q><S42lnA}x<L-#dfo9Wn&869c-_+$BKpE(}o{tP+Qt6dP|{s~>)5TnuKa7IifRUco1-PwLp18+?G^4d*b?%+MA!VD9eTv{O>$PJ|@C9}J7bgGGfu0!IQ)0v8kotZg<7E*vlpzzl#{ppjH6v!ZzefX@{Q5V`kGg+UOefdMWoSR|Cm>c(PfOem%9kl7@0*N{yLm}W6MVK5N8=r)y!WERW?P&3z&j1;ld<<e_LMm0(GH+Lw1c1AOK)FWY`f?|G}eD_|1FnaT2f85}=79)m*b#5$Wd+j;b-Ie#p9xIXCxqdfkvGGTVPn^k#e94sf?9DE^OMjIrPQJnwNqqVI{kzEWy+?NGCNjpVLV4`CnnZ?_>M8G7gA7V0%~`_#Dn@=;>2~M{c@kMx@S%GSJ+jA?=DaycB`ekB!3jk|cNrh|W9D3C^6fbp{k8P>l=!$?Me?$8kdGfj@Aocxd*^nES5Z<Xm4j2BD;2wU2|c>3I0r|Ojm6hqH#cTx?i`EN<W+IP6(=9XIb_&gQecFYbLX7v=j>6cSVaeRerMR^dlM&_NLh75cF&S3QX;#2SiR`{DUDfwbMc@3eyX_<V}Cbp)mGftL~>zaC$3eFXXZjxO;#%iW(4*VO^B*Pcy;6eSarJ#=>sO>XlL}H(J_ozRi$|`^;=|!<FZ^5r3*^ZYo1i%eHr_Sz+m=POY7VrYwH=5R+7s=sq@U-iLqcnMBZV+Am6fJ5sT@t>$xYwF^CHa2D3vmrA}#5y`(iMmPTMq&nQS!bP+_ffmkVtVfBVIVPmoa3;@#Q*U*?K^`5iCqCR!RdzF8}#Jc>PFrkmKK+dqwQ)5vPr^az?2*k1&X}4mv0uyxtFk&Q{O-4!c-yNEfQ|vDV^{R@BifJ|GKCGHxdo|2RQ*1<q_izuYAreWvy;#M@IvtiELU&?EwQ_Ejth%?>>2#vYBtzRYKXmf!#N3$~)y>oFtOipRYm$srV6cy4oZXfxpw_Bc@$Vbo#ZJ*dCavep-2?@HxTh$Y`!NRAOJXmWgnN$<zDvsAkfBz#Y|f;s!t|s`RdT!OK)OmnlLn;{$C`9e9gid8(zJT=ID1Mp6r~@TW8UzYN)n`|3<uI_^5v|x*HSvWFli_SOcDjT_05`U?lCajX=7p<T{@}N(PBw+=hNrjiW(-2T<Vb8&{#BTJDg7Mbz9tPQB;hqpQ?@dO%_pP=`Ve6VG&XFpj4TKv^-PO**MrxXmxc%LPK*>7SWiHc1Y{lNc{tYqNI+^hB0`EfIwlvfx?0V^Y(Vn{J8~mkaa)S9l^cX0tx~)43yv008q{c7`K}lhJbhvn7(%(@90sC4uV|2Uz%8B^JkvnIE`@M`}aITLh_DG#?SkEZ<MZ<>A6ZPda+wVI3i6tfkFgv2|2pvoSWmQ0OIetJB0uoj)K|q!ykLyRB|%Xmniu48AZAsDHK6b)PXus=3{<Hh`^C%G$jhQQmI7ekau+Q$mX=lV6)T4yyfKJa$PZQK+r*sqFhtVMzzgJ0mLl2Dn+|(sm$md08^r<Bnvb1yT&v+vpDmJ8&s!201-pn76!eB*;qPugT`=nHWeaC(?Fw<CdBVWtO7*o;0R{n4P@Rq=Y);U4vE%M+|BW^X8;EH^^<HhKn5S<XzbX}np6hr_VN-HdAhGjX<A;1r&I2c?1mTdFyzndg?8+A5<F{Yx<IkL#?H^@=Oymra5#^($t}Wp{-(x$4i1SqO7)(s{8AiL4d#R(s)03FrC5y)5`B{zji#ggvP0i;L+B3wJvw*Y?fBX2Z<PLAw~Wp;*j#h)eQV7{=+0rw=BSf~#2_I-sQcF$m06N;Cd7$jQXcjFb?ZfsCu&@O2oPFp-foYNs((N32mi@^?pss{haeKc2qK_Q0jgNE5*sO`8<2vH0}iwS{ptiH0D%Nxf(4oYfk;({LexUWGCw%$UPhBclTsg+X=3K2i-Igf+s8u9h7JU_8s>*ZrDzg83TPl&4`g8X;X%Rxk@Qg6W~XZ{4L+Jpx*`NIi`3b0bT$*RxW%$8`mJNxmvb09F%~r$2T~Cc^KywK&WF?!7?uu)vK^hEFg51q!kiZ?;|%LF>(kP8rdCFk*SA$RHYG%$__^dAo8sX3dhs>ro`n40YYTes&G6L~<Dl#3m|@wT1Jl4UGwfj@2u+&oxc~;TBk;rtWUz+>5iUzT9?6rj>KA==vUy*agh~q{%f{v1Q-TNVm}Y>#8`F==-j`>$uW|I;-@E4SV{2uH%-0>5$@y32qkg6WH9I0}kQkh?+zFDz(P#G10lmO%HXDs*;<DNN$CYoR>j`F`==XM=ffgy;vv$ayGwhFgdlx9Mp9=8fkB;$RzO{#Jb{A-qCdm>+*jAw(1hGJ%Zn~I3k@KaMF2{0E7wNJnK$;P$^ngJ;V6flZwQh4bagbivUPD*6@3}iZ$Np*0++V1?qL|0}I}rO)785n^DOm@rVSpI7$q8Yy4<>Qdp<-E41W=zG0!*&Wy?^fhTUQ=Sc+~#$$iy^CvjB+cvAh5Zf?)7Sk#y}kI_F!(jtpCj@9{gx_7mt5Ir&)mc5#Zr(Dq*CCXL%`ACWdkQR)<j<}Ln15N(J(lp$6_tbQQ9*zm(~wl!PhNnE;c>yz&)FJ`UwW*f?Xol~z-64PeAo1Q{+G7rfp37*CAFs$XtkUCVynjMkH9$@_;PVL`wUlcl%(=4rn7=kvNwQM#Ffq4vT;#)MKkwqY+gm8iL@Yw3k>c|Cjp{aOq&)Ts9_TV5xHm$XZU=fB!^O$J4`8n<!4o73s(1?_2hQuM+qaOAq&_sZyG(WUGG+aJ&W-RGJV=+Du4nSZbA85cr9Pj`GKtKX>B^6{=5Fiu6K4?%40mztqx}UqgI8Kc5Mb&uGf4zCU4RJ6d$j@QnWWO(1U<1nkE&>rRP;4vmxv;*zqAP$wms6`1tD+tHO8CFX=MS4geRuMgN2DG&pgiqh<fri+be5x$+9x6LDkK!zv{~Sol<w@Gep-wZMWpSqe4#IF&ty8!Y(gLkYb!L=TAwO7I9QYsmugODv}Y-a4v9rUVmtO%m7;p>H)(?a36K3Lf_iHc>F|(<km!ieRD^`Y`ZMS+4rk?4i+YCnQ?F;(_yjP}sW}E)Mjw&A*thhyBq03E&~SBVMC>*+HZ<Of0itxQRCwtvk^lst0K-rK93T@3q~TyN63MbOPb5E)Is>iLbo>@tWi?sBYQHjIQwQ&F08_ajyuTWIxe1yth|00`G{5#rS{-lF8Wmoy>*-$A{ncra7?9#~tL|R_ia2O**d1D)3kho8`KqbRdRJCg9s7}fq#K+4TzwrmiiV7x$`K(3Y#N3$r3JwM4pGCUh=&Uz+CFKStJV!}fW(Ei+*nbgft_|O*kgf%|JzZ)FEglDZjmOAGFXLot0~2+o<zNne!7=M`-bG`ohMv6ililMvQPV6h8BWxW~TGGu*z(o@XO2z|IJE=W|{;{f48%<K;|SnoTzG6f%Xd=F}+e?2-6St7l4himff-9tn>ARBVzhg8@IX*B0~N#i4Ac!Q5!}>{Wj6T^uneDTAN-4Gwdzao(5nK+Y@igAFnaddI2-k6?X2gR{mhy<0v@mKu*e)UE>yE&UwFlD1Fw7dsz!gt*b&Xie}w?k?!h|`PdDjClg47Kb{r|&8NWeMcU_LEI>XyQfqjI64_VVw#u2b6eZUKw>u1b<F=wn$U#dQ9XbQ>4^VAlyQ{wycX>ApcP)pNUvSu0u~3G|mXQu?7O){CL$*896HPEfA)yd(W8p4z(Ab&eEIXeQv?z{5xX<PhGlXlDsM6=|qybTSA|wXrq@L=-|01f;GL+K%*tEBWc+fsksn=wi$rJO>L!8eF%w)7z?IpW#=$M8?rFbicoXO`mNG)y}L?b%g0BF3ghL+?hQ!k|hffIuo?fYM>6ezcLiy8*X<Q@MTWTPVDKv-L+WJV~*rtcAlnMLL`;}Ci<Ozrh)2DxDoKPU8!GyiTiA_zd}@ncDL`{Pb9GmCYmoB&COJO(vH8!twuVVQXf748*QN;DnK=tt-VKL>b)%9GhSeT8#c7vnn69tAc_m2Tv}$_U&775imP-ROAYSc#;w^GGxz9U3G_HP$H%a4vp+wa1Q-oW#7GsxTSrzp1!gJFQ^!^MnZn*IyN^J%1t2&k#!K^<fN9qP@Y_(w#cvVhAd+#fxm8@|$Kg^+Jvon|fub^j9%hEATgai)sl;u=TKECOv5r_Nr9a35FQqWSP|?!)oihPxMfDGj&H4_R<@Lt-hDsBT6)Rg@^<&!fd7gtQT60%#sN?snNE6tVDxT@qP0o9Z6x!6vow=7KvvZM)pg9!ch^5rBI&_0v7u1onq=-Uo!4lDrLie+1$Uw`D6q2XRZ+)#nhQJXC61>sbIG-s*c+xx;BnT^q02ddb~%z*~2d2t=;DCRUIBZhNCLDs=qmd*@)>8+WL7OV_4$2a(s%7MI$~LNts$fmcil3S7jpG#ity{u`o^WoPZ#3a%ntVY=olZCl@iLGI-h@`l1EW&q06Pc75Ri5w`!=E4I&co}yA7;4^fN%&_lsJ93QpOb6d72cX|6`>k-4NzYj~ZJE&Z@13L*vObr+#ocCzPe@yf8S;q+?_A`7u0UMOxWo@I1jCcEc-^Jv#KLBygD<GdwG4$A(moe3M>Rrp)#ssd%rR^>@a`w?P+}<WhC3I@8>c9y-KpuHPgl^*+kigpDW+7=zvw}nCcPR3RQUEG9x4*d5sBSQNCZiNYh9l*-Q7!nl{h@MiaRb?!RCI4kO3KRvW~KuHXQ3d-u-zx`aJz4WBbHAPUO9k>@&%+eQa+bjqTgQ%J#*>W&19w{m<-?{y0dL(%PolTdOA&NoeZp@D#t3BIQ0l<;P*sOnEIU+kWF|K0MqSZ$?8@g*!s1>|W?PhR)EWkS&(WuGqdoF6A_Ln)`8nWJtjgC+~Dlg5}8rrOJrZ$S9<8hR{xcwQ~5J&9SwWHOYpv2Zy@7vRr!JW+g7&@B=zT673bLHSk^w@nikUAF0*_9dfZAm<oH)zJr5&v`P_}Ua_C<%i<Sz94I)!*ma<re})*T%uMC)A*tMzU-M60Nq1n8-0F?!Yw4dvPXj=})ZthFI4GOZMmo@IIJQs)@H>G_%4@i~U%WfVtvw=_kJb~Yc|+z=T39cF?Md^OsU3`VU-;$~jmn&@!U6iBps9unEPz=c#<wCz3y${BBLK$2hfq)~z_e120(FF=-%kpO-H%jAbCk{AZ<yhU&1Jc)6^U|^Z$=Bl<oxaf*S3yllNBnwxdU*vv7~REhqB!O`8fCWv$|Nu!8mVrSiYfHpbEx9(ZJ5B_o&5B4Qlgx1gmp(IMG^)6CFNC-XX`{@BJjU(*#s6FiM&eA1Pu*@p7~NF)FPzMZIi^k8$P16xa~q;sc0*xIuy!d89NPcCTm^g`b3IncyGAZbK+MmK!1U?zPBn_>ZQ`M#ntP!Nd1DKsW*x;CKpn?Mh?e$_ES(6eNjCRTLI)4kSowqI%Jd`B>k5q2lXVbBDD;iBsudQ$r;V_)>)g<{T1)Dlu-E3Wg?OVm%%6+r>i!$J@O;iMinT9?&A;oRgd4Y^GX9;DOIr$u+1zKspcahnSu#iBgrf5l%0r?m1KoC^Q5vf6NA1kLq6Wdza-4tQK(Nn-Qpp4u%8$JEP`s|DS`Ould5Ml!=%Xv>zHHgPI!3T8sJ{;hHOP%8dsxYa<nkt2Wg?$$+q;NDefpxLV6P8$uN$0e7KLH1NEVW}Te4VXC)ZL3FM{+G2V(7FuoPn2Q^3{j+1+^%6mtPG1<m(qS(Ooe05wlY-#1(#i+=Ci7`1x{r?Iek_P<O-X6=TC~$i67U_cWQZT0b^z&kzyujA8w8x_I+Hu6GOo~a<bo=aLAZ%PKMTS#;G`m#23D(r+_S62Sd`gTC>^j9etd_0EeF-zpr!-_B>?X+9@kr-z7wrV_#pw%z4!jjE*on_l7(eHK$*SOV?G00l$_6XqMZjWLF2E*aJ2Bdsq_C=rZ{inMog>}aE)bxg_fgigO~}8*7`$xD3cL*nb)l)=d1ugCI&|krHc+KWChKWn)hMKaBSxCkOq8XEAs<?ynqRIwlpAJT4(jFL5g_SfoEL2Yg*ZxA*}<uqCrvU8dS^~LXm>`Agz%#Da>7|u%$_HhKD)FCVOdki5(bTpS{f!uqo&g2ZEH&jPSC688*<)z&nP!eyWopVVK96{rk=d>6s)bYT;!kexHRX4HOD2`8wsZ$yVHL?$JG@=k7%`-c}A+h#x%K<ihtf;M5qaj5(9PGAUa{PN75C#{m%^_=}4YxqECX9l3PcGOVR&Nn%K&XcNXw#-Nf6!7yXg#tDiF7u8x9Z<G0m*UIk)blcqv%)iu;igMM*bC1lvmp5r$GD?Tf5k)ozzRpZ5sSqenvamH)Y+9|T_Po7@i;uU5c3H2g$gbF~!?tA(H0B*6)h-;acJDmaoeZ|zA=`C253%9ihCj0w{#LVH!+}V?X&Qh(3X;9V!)DXMcHe8Os715gDHA{>1PT;3oTnPt6>WOqz!fGP<-WRhi^RB5On);m89Hdov@+W%Co)DJFiN@&!B?p+3Lle_zM1S6CoGBR+1`pP$bRVPkP_|aSSEF5^!Tt@LbXare&*SVcu^MuK=+9HFCnNf2x`hG!<ekMb9g<^v9I5Kff}R73r#Hk)cLZe=pd3mF+(Et8k-)own!2QIg9nQ{`qMod&3($3*#pnNw(C#5HxJ%R?>RGoLN*eI7e)NuPA8d%VDejNI~@>u^RJ^nM%>qm-OZ=2L0RAmv|Y0L4v<?3X-ky>h%nZoak*jpXv!N_tudIqwcAso=h0QHrak;NMAs^qB`;b3U3G!#uV)d_+t?fpRLaPMuV(0FyUV=MWLDAjtG25)86OGTI5_AVe-b6)&FRV3N2~hmD>#D4z37wo(vj2YvobXbeTG2q5w9k@)!DI;vt}wF(+2NjQgi8<PA^sQ2Kj(QXA2|`uy14T3ti<|6E}f9&o$*d$2cxu0e&R8OCQkxDL@R`7%uMX)>JvGS;|A{%8jnimck@y2uXPpwP;3y<$QCu4T=cS-W7S<;8n)K$xWKcJO3`M4}u{P#<`43>i|rznfNfFf*;_&o<Qj@C*C9TFmnAP8F%V&+l22#nvxeQD|PiR|Dy(1azzuU;+S94n3e@x7LP7S7GIZ6nh30&;1s>(mcvQEBv@E^`ot4?Bjdx!$E9`6KNkd-6hxlcTvv?zz?nmHOZ5=H1uXRqm_Zr?ii3!Cl^4<)ZT0ZF6mZ?JDVjfX7X?gyjqtH1o+`tz$^b$jsCl(>ojoKyV#fL!{pq&+F>itzP%q-XOT*u)+n@lc@713$beX&itQFuO)hEH=*8hygvq%hU~_gRSAr|rKFSmq^WZVVcTA(GX)hgI>na5dRsf0xy|V*v`lN<&0<!F>3e6Ps7XXR(13Q#FLaT+3@KKCF1hcX*HFbY;TOz{E7E^7fj34Y7)9uyyHzy?eRV%VuEL^L4n6PRakKOyh6?UJ~@&d*S`RCMEL4c>9>{d|(3e!uD+z;OrhiHItf??2Wb0<g*^n{pz?hirE{s>BN2}uf_U$`kYV{yMtFGAX~kjGd`Vof#B*lyi6wzhc!Qh<~{r9l_qNIZQs>IYHL`}x{zF}I^eeE@Jo>eTj&Hi1YSYrEYO(47V9ZdVLYX2J~8JTeoZKb=)DLvHFX`)XxltiPq2_i=AB-$H<m46{)fAFOL;S3UC10tka5M5(V>^h*%nTs<_sAv2_?>#VJ#i=Rgn?K#AWpXO(8-AmOItvG4Y??;M!g`X2MDdzO}lm9-Ks<jxg>v>_SCyKa?A8GekfboU|>S&%!BMlxD9idP-c2#!WNP!yL>AKSwF5DgmVVBqc_Yrhkx)}f@&31$gO3{eqRV@I?>f1Ep=IRULHq=UAnR=GVSI`Mt9qrQ(@Jq|ya)dqVd`2d?_S%l@I+Sg&QB0g6>Yc;ovTQt{T`ATs>aJgfSSuA3y3g+YJ2NOVspAse9+-|%E~t*3wsQA$znsROa8hd%Er6YX&EPPsWKP@twXr@AE+F$~_0p2dbV71bjL^fy@8NbO0WgJX2*~Qkw;`z7zY8vZM%O_|q+s-iR<LByQ5ItEPZ+byzAf*`xcn&%4E5VfiBX8zhQQau{{vIPPnZqy(|I(keXpFd81-qSx^5uM_*%ea)%8Fc5e>?2vYej)#(%bMQ=f15RBXNJQD-o^z!IPqcm@!3j-o(b71R+!$qgp3nE771Rpd7(5A_ZLREg>XP!eSO>Tc662q;7*J%Tx`Z!bpP!2$919|~>ipo*rG+Op)T+_dFDxJ89N;iK;OaB=i-dEX=Hj!Ba;vjVPmAy1*&SAr`_vQae++lk4>TrT^=R*UjMA~T)@xaqP=??4dHb0N-SE-v*dw{0^zia^T3=O1d(yss`@bz=GDcdUxhze;O;?z_5C|0^!$M`aX>AR+Uxw`-o1R7FsxH%B3tq<Ip_*lx_`CyjDXw|F8}%F=Z@KV#$h5!vn?$ztm<@umFa_X}M8C4?r6gwb>Nkg;10ET_cah)ta}f)dHKhGpkTmdp6^&$efj<<{NpS6u<);FuOZ%8u!GP%VfcK*eT@U-?~A-7?)5(zmOY4ogzmsI!94RZayQE1)9c93|n#gV=xtJ?RQGY@jE;<2WO3?vJvZpur&x{5`*Q=I03o-%MhK^}#>NS?Cd19|2C>;+xpi$?{m~6W=1Q-ZX;OvZ`J@r_(`{F8!ybgtkz;Q;IX_PPa^t&FlE$hW*rNDMF#Dr+msbQ|JtO2iml{Z6If-#?a}Dl#+CVsw-$mS}ES-JJvOJ>nL>eOt1E(a<??y#2)Gtm&-|s8trE+8gY2lg&C4yhKYC~4OLqh<T1U5R|;j{U_ju~&=^H=FvG>c(V2i|@KL9;-)nt#YKw|7BIP81?wLYoTkFfo(CtY;${<p*!EzNS*owsBJG@hdE3S_;&l#*cxK!dKMcSFyrwPLguV7boOlQ^EKbmI?NTm^OB<$e5OT|UsVKK2`mCI88QkR4mfS30*^t->%7AhC)-c78R;)^p>e0Oh^;#1tjuO;kDZ}>qt$+(mG;Z{7WAMT$uEUnSb=;Cl77dgIz#T0J>E8je$pA@sv=uR+1W_eKtXV`ZiOqieq?sWnym=L;;5@HQUmR>uc@=H)l&TipS1k}KZx#$-Fq%kKz8U?8oLK4l(TG2cp8es7)gU8RQRM{+g!9PAD8VzhKP7-&-PHgEV8G3+ks57)wa%omNW!ICZ6305xczU+DN2$tS>%B+BlUVyp@wA1by(mvC5~uyAnpmnFxd?XJ3?_tI;aLg-3iNnc!uDX%DpjJjUGlNvZrk~j27;~(p)~p0lFFOgS)U#C+0K{@FKQDN!=Do&z_--a5+Kjh&+D-L0Yf~rG=$X(mt*EvuK;t=0Zc7}7UJ9!Y{$pMuZM?szWXO*TwB_r7Hg5rE8O(LD=z>mL7`V#vh{5FiZNUVyGF%`_mSOrPqZ;cM0xL2MUqeIf*eA?jG<DMQgc0dN*d}^ZO2*C=~1U#EW#kgJ3f`}QVPKmm3Kj>XYk}~Kk$s}<1PCD>)i6|53VAWmX^YNA%iMQR)r1^zZYT?QN1@|M|W13wo*rHhh=rUszV8k<9d>*2jiJL!NEs}=NP6-m5Q}Evw1jYI~we&mX1ubgVyc1`jyu4IRvKn<a;H_y-%*1C$rN{sKGi+QOK?ZGEsXdb`3W8<g#@w;akK1I=*n`$nkMiRP%Ou#cgEsa#bHn^0+nL1$P`=Jq$oFXO+CBJfhyC&&APM2m>rHgEr22-f7^zC0^Bz(o&_t<GOJv;yysS9!iq0^05YE-6uv0L3?2}ydou80@d>QfCIh<5>as%A3)|}JR-T`Ob|IcxyZcB(eBUF2y);#Ybtn;p3bE>*Mr$U(d^|^p(Z3ct-E>SJ8(Z;{DS;Ys?>=g+y{OY^f&cDBH3dS2XQVdjB^9~&$i)OMM{#jpR!4C&r-|-S}w-;#EYvI4V_Fq3;48d)v|1a@`cT7-DjV6Pk8=Pn@;1T{V*Hm@c!y$R4QPcXu5{A3%W2G>%tOVBEd2=F@mQYy(MoYP{<zUCK~996!n3YUb9;vfJZ_k03ljB_4#D{9?uU?is*`zvNYF})uJ$b#!zG$yz~Wi8rZE#IVw)btcw){5liTn0)E0E%L`~F+?qyOt^?%}^Qo>+wYr<O=-_3Bc~yU5t3PiZ^OZwZa4C_2#k^dokwq~Su58-c7@stBxIKk+$puw8!%y)!?nfqz!{%_MctFtC9|5g5j@_?Rnhz?bA-b-X|KT5zu_?HN+|n%aVOiCvsAE-N(qJ5@-)ER{2x-v~+wmxxZ<f@V52|p#WEn=rQ&pCV@jv&7V7gb)02$5KI=lwL<Df?U7Cm2>gz(gk6d8>)WCr<!_kA!d$`yrs+(U^Vzf@q4K0g+az1m>XE^lG836{*ye(7m(P(pva5PR`u5<0;R+dW280&qk!N|@&IgcbrptxOO*T@VHkDPYtI*I6U51VNR7AR|K%V}MYnJ&*MWh7*W91+4D`Zhanjj(a=2u9oq(9KTg2PjV)q1uiHv2#F3e1ZmpCBkQ;Jr%2)q(wRC>q~@NWW4Z3)bjY0|yH1YSv`hfSyr4)kM~AQuU%wMt5dKa_R*<JG#%(cHE|760B%qL^45?2}%+-8fPEk+DyO8Kq@v!WZ-s{B>AJDZ}%<eO%_x6;%g6~o;w!PyJ!XvX@w8%o`w{6URR_;!@2)-QiTFK3(8f@fA{*LA3K&WlBgeA}(ENxa3mMGI3yvBwTIp{giop<%kzxJ<^_%SZ;i@GL>oodzY=Va9cYkD`H7K@SIr{8P0A_oMmpj!$IRC}@M5-8V8)6<hUC;yMg9_09}0*FO628{67skPb#B!2w1vG{q&W(bic_DBQN5=nSz8|Dq;exynufKeNA-I<z;2talBNgJP?)FT)%Q)+Ee;EF?Aa}4u@p{ytjWdReAg9mj6a|HUAF3H5%Ofg=8Y2M)#prTiR!%2!eU_mnsxb-Q5HS$Beqa$3D_bt@e!S`7fFckoeJl;kLGmWYs_>CN5{JecrXzkc%+<3MRmXmNG(1WoY%}{pRg$m60UqKz*0ASzM4<`j`N)~zPnRu?88=42W8=V`ljsXn45G}Kc7r`wzR%ejh(i{C^_<OS?&UAc$*F8COe#45x;Nqu~C3IW=4?y-;J*A+UH)OdZKY1;inz3$B-q+Av4#r~S89C~;_(ntm+Dv4g1y$@pQ`)1CMbuV+^GFh>6=gpMME)azO+?%G5EZ&jAJdT*Z1nOIC5;qR5;ql}cbAL&79`n0g6;kT&|+TRL4zGHT&^3lzVEgkOx|3~)SMjy%`a60Tk;^@sa@#j9Ge-w00s0IqTTr;8e*MD+gv*JT&=F^0{{5U&Gjq?M#YqbB-Za!s)Zerx=E{rJ=qYUa#4GNn_fBdX$@s526G4e(pN0eR=Ve|aq9fXvN6KPplTq#JVq4Ve!Ym%*G!UD;B?}%rOyF2-PMku{X`NT2apd`SP$Tq00rwA#|ey`2!xpf8-cnYN&AzofjF6Hm~+(`?PDYx1i$wl)2-A1c)0dj$r<tcZTR?vhMwOY(`VmhZf>+LNAg$iq8Aa}**5+lD~PC+6~r8Xn38gDMJXxdPO|_J4xD2bsM^rK!^iI!_e861cv)R}!&%)=gYjheoz)q2VPA&B`Z*yF>CI*+Wc3X36(cJ#_M>IpnXewu@wLH^L(<?2iL`@Cql>?NCACytb#gi!13)`0KB?e?)1tQU97k78j9z|3p<$>Xia&a5IqW_d=~e6=dMrM|S%&zYsd=ekwrf0lcGn$k-Bqt#$1Lg5#oideW(qbPeC}@?1{Z_%dZgHNVL4?$P8CgcE}Bn-(a3$^kf(i2-bgnKy{Y%XZzB8WO&8q-x+ZAd4ljY26}71zOuR!~(03{$z(+BXFjWW4b{>N1{m)C6oKnF0=2Pwi*GrJQGU(@xMivY-X?OyYTYkmjPGQCwn&{FQC@FQ6J3%zruTH0e0LU}@1Pxa43`=g|ZesjXk=cLT*I`CatC%8=?X|q~Lw5Md9XyIuQ(9H1`x;!d7?<r|oeLKp>nF^+;-WU{93(P}ALMi9g`tEVvdV-?&_e`>CGs(T-bus-wHEoVC37JwbEqW{619w=+Ji(%x?;)XOe@Tsix84XbjmxN{UH)!5oP*=MmxIqrsP0&t84<4*A>Wq`v3vdY$wH(cQ6Va>T)=xlFd#BEKfX(9Vf@9Sr^O`Ps~v`BuWOs((4=MX1LPCXjT3@&=vp($*+@<!j9tUdg*oWz5SKS@}Za};s=dD18-r#ZqRFROjhyB1<5%GCRvUR)aAA<##6J~`zv{p7tc}yRp3@h2fTa)-=Z9sn~XMLM4@*Nev;flUsCjbyFDzwu-Q6n2@{Gsk~krO_?MFo^5B{eE2y$kXB6THO&SACSEmkT5p1pfDhHbRk!PJHUBBAPpiL{VGvW2%rGpA!{+y_g8I$aDQzb-qjg_kUSQzrTVWKx#o`Fv)Rvh6f^dMF~>8M}_lCvQiF7yvLzH*gu06SRJ_g^iIb8=JTL;$UcnoK~lRg~L=)|J65vc(MvDzq~I6J97LFs5)B%wq;u4zX4C?H5)}bm+#-0AMnW6TK<{A|&y$kJ3)H{{m1|W_}hBr$IxXyR;i#K)c+zv^8fdtelq#RGj~7EU8?=w}VvtPxhw6LE7u}){>w&A1>VK;~UW0_zeWwFWN{(QVi@2uy5K5;aqA=(r57;3x&e>>$mi#8}15_&0wcu?yPh9^e0zD^eOay4`5Yv;l7>$av4I59$by5NfjcrenLGk->nk6k7!a3F934HOc~TW<&?Q=$ajQCmmf6V6=PHYGCY;yZUCLXGNklfSO14aC$|M67dI*@a$K|7da%uE%g8n3;F6-FN`rxgjYpSCky88wYHfsu52X4TOXMd`qjsF1KnTvOTg}8l2l<s&wwSa0A8#a(<%FlLsP}TdqI0?#2LwGZ2VJ-O33B6E=0FqCl4`1G$PVmD*55|yM#=7Z*X7LyEMRZXpfHfKi<CNLU{<~a-tmzgJU$Zs{IrVjPvJ8%Yw@--h;5pipMiX-E9SBo9*=`TYWY0~xJP;TkEQ2nem_rbX1I6Xj9-;YCgu$Q;w73gc8A-uzcn%R?|;~?yaHVBZff_11PewY3KQmjrV;uiYFGpBm1=vg8Q=$$paHGms)Du%b1Sc`ppHS-Jju;${N)Iofo}=#lztfMtj|$yzc-6kN%B1Gu{CW*7bWWvOS4b<(lp=|nI(@!Pq$lq*k#4Hg2$pD{x>OZyZ56Yx-LLTSlZ}SCpEn_gTNeo8$vQ3c8$pOlz$HQ6iX9Vs4#4h6o=3#OOHy=KrSv+7oOUcaBxrFC`B90EIr+K1}ws;VNHsWlx<gwEC^`yT#0h0Q$Z3G%O9dRzie>$Pluvf#s!rSz=zjxHi*KG+7Hw8l<;I$gZs21fz!IyV$v2kWq>7P+twk%M>fXP^k^afNDI!(8V|?iH~@P_<HPVS2tVC=%;f>rdqQ-lX)|n%_*U~dlw}|lP)7{|m<V%dzGJ<N>0D~f=4(n(aRjHZ3<@U;Xac2km7)O4@`f>dC(x#{N{^^_Ovyi3OJF{f3C@kaB@UvR>@#Fhxs2OdjPgF@s4^y*A?y?seuR8Zuc*qYhA=WVFeGUST{D<205(yTkP=y`Yk`y4BBXY>TQUd^U<iNek+vXlQ#$U13IiFJ!Vvw~T$YX2X|_@GvyWNaXFq{stx!<lR$$iM<E&+r|Lt3SHK1AQd>1d5Qdr@>Hk62)h2LT4@U#q<p7>YD5!@9uJItAXr!P1x#`F*DB9#5KDJio=lweAvr68y7YMQ|HASs!rxGum3H+wQ|aXffeNB@S#n>xd%bwXhgN*(@;DEhDwQsd)4l0=xDTkrH1Xad_0V8lbo2RX2H36hH)XkhB%i!ROBI)O<%C9l)|5$WI_LlR_F(B;?!QNk^O&&0S(1rE~7vw73p{oY!JM(4rJsKiw%d54dq-%*4civC#MwFY^1I&!)nFs~A<`xtmtNzO_{W=0!Ty>2*qr>Ov`C*DxcqCs^*&MQXhaLhLnBnkTYCuMQM%`PQ-03~O69jNDLs;Xg4V#DASwf`;c7Rb`cv4pzTL97fpJ;>!C!Vk+7yG;#fqr3-t_=<>F5bVXmXZ{82#>k#3hTTjbz(S1Tev|c+a29EN)Gmp<{K0+1pS#L<Lxm=uQf6ByuN#P`v&15cr$ta*_Wsz|2?0$bIHAgNi0TY_E~((ewV-%dym0762DG;ET&>OBx`qs*j3aU15r&t1l@oy>y;vZD;YRooL9Aa0l0ermDx7B4@nIl%FY!pmkG2>`72mMpU>G9=XU)ANJ6S(m6kH2B2LktHiE53-H7MeO)yAT^iJb;323?sNk-lZHrMKKBcKH$jN2Ox5LWcmm>2#ab23$Ci2$fa{c=w92ZV2QGwNi1$@+aUuqb-80Q8CMaatcC!TB}*^X4V9CRt3gp{x$af7LisDnbjMq0gYj@Xn8&B5ii&&$LN(Mar7d#0WUz-urGzDZ3mu6eZ?fkULKRGY~ua4y#G)jyVl+*Uf`{c@?McM)%7b$ut&9E9bID$F4tnjZ9JKn9w8jr+`vxV*tl~6GKy7F0dW0LKTe6qKv=DguLq)g6;A{!w)NR~ykM5A#%i=a*6b0BILPlQO4lYW&g_}ltPg3DM6UVM)CwIlb_k8q07T<dmuO0DO4LzHVZO2$Q;~>732nxHW7$@h({<Q^6EF8McqsTf5Qq_2@cJXl1XqdU4b&Iaj(&_P;kQ?yIsuEw*ub=OqYHDq3CF-<I~dv*AZ}>*5sO(os4Ibs(r8SeH{GOS47~Dvg#@};jR6+rfbU!kN8X~#Y-R}5rYI`$EAzy{$2-H*7FUsjFj13b>+*1w(b}%#11e(H^(}v9Z|2$Dyq#7&PpoyRg89EYcEPQBPh`>7AwUn-Y@NHpT~$BA;nM2ld$&Db`s}u<!nqXR<8m7^Y4Z$5><?U`dNqU%GeZUMky_2Ya@UOz{tUyg?_^gC-VMlC$lOE1ra#|ALcJ>~`GE4l8wEk4UPFXU5ay)X-Uu=TG2OE`5qX>;Zc$XSMOG{-)K~k^-kWEPl50_baExCQNDAO;7Ykr}Amv%SXXiyvrA#k3K(#b**X)_IaDqJ$^JJQzOy!bLM#=!oi$|bHeKlvln9E#qHi?)5(pZKqt1|1D^>zkF#pv3ak}FXrn1e63<Mo8tGeiW-;kxREWNtMUE-&3OnU{*!7x4Yf*jX-4S%YDYh*$*Xe@U&n??kmKHJ|DVK6V4N-}d&lEP{PyzHvW8M;X9(1dY6lK!&PDil`~%x1WUaM3060LbW!c0hq0YMcVEF?TDR@9noF`3ZV@3UKK_qHlWA4MkySUx@YC0$}t9`w9kNsez)|7Jr0UL`OC4ILju4nAv>DKcm+uZm@aRUR1`1P0INuO#~pY)n9uoHN~Qn0HKwfxZKNUdC56{(qFQ(8dMGb^#pVFVp4qyPIAz1X=j9C2D7d(vdxy2@C)HLZ<LvW6bgMj<g}GqYUM8u}6ebxL7l`2sY7O#TAY2fFbt)#~#3>88zTv;5tdlLhG4N%&_4xb-iIx}JUrY{}Oq|M1odPZ3DIlLV!Yq!$=l%k=_*J!+f@b<b+=)B^9h5YH=e+N#b|AvZo+LB}rZ<_Cq5}IqA)g%M0}|ykg4q@P{uJ>SRg{qCwjdL=MJGIZfhTQdso6TVtFa{(6G1I76-<AJiJ;X|sq(%t!(1>wR?T^)1oe^A&s3U|1`f5mHizDkSKk@1dX^B>YVzT`gU&NyP93WW?h<f@j2aUt50+||l%XC%ph~Vw3aOzY*wZq_+ZdUEyEAkG%`KS$4@AGDBYX=zV&TY-HFcGQ_4CNFJX{kgYYHhF_zCfm`1BqO!G3sd&;-@<l9gtOzr%ZSZ9mq|fO6(<je<S{@0pUdHuPuw2)0%3?x0t@e3ua}qc1k;VE!9JJPsd!T(hY3z3IrcR#gGctcK)dLG@+fdJ33x{@u<Q(-jWgUIs(W>fYMye<O_RLap}cItjt!wisd~N!rZA5%QSSziM2Y=9qE$78t=vUHO>n<>_QBA`n@2&}fjUG&aSm`u_c9#Uv`=iY*jhHs%RfhDX1CfeS27wy*pd*-TU{e<G~;X30ue_G(CCHXz-jb+`;EX;co5tx~xZE)d|IkNKV{ohB0d_@5NY;y^iN6$S^Y#I9fDxez!(Uw2k8BTc@ni9a=9eJ^N7F@W<SMpEIeUgirXyP&Y}=|<cpPn|@D+$pMZO4E4ARlBNVq9@nIMsv<HOXrd=&u|!{i1LXmJi(Q<a6!b}On6)E1*lc8N!bx}P>6;<BWobCNP@~|pPQ}HiCYHhfOea<7k=%`V+~MRXy$k?7X~x|DR4eME#p=AnVbi(q^o7F`A8tokTB7T;TXPakWvF1<diX0;VUO)quUWwg;RvR(*J_)&U!XH(Z7SQ0aXTx79zF?Ew}SVf34J`fb{?SHAQ@#&}_1J0ePDEQ#oyV+Y*qX+!)4m)Vu<PPie9|Xz>AI2gg(nm-E?W##b5ml|;@!dRd$ejbLJUuf5<IkV!Sk>e-q0jM++V{7sES6^N62=Ya_T{)a>zYP;iUsgM=OKmdnl?$QxD6RtB4ZY#5m31>OinhN3|5V6$msDtrE+L%cNDY|M6+Mac-V07t*NIe5tEW}2dZ;?*a)M$vBd!r3}fjy*G3R)<c|1GEBh1WATxv3x_g;JhTaC;odj3hPjNhcF1fpo5<-Xg>NtqUy>T>?1*Cq#-|Gmbxyd9p7N6|y7Kt)1~=cr>D5|7E7EQhnuAODszW$O#u%CTmweJqm!}Zxpd;nI6JZwE=6d=qy2{)pLrQ6bt^MjJkAXKoAIug2RCd6(c4a9!Tt-P%XDs+<WrcmPK_HSSphEwcQ8&e1W)2?A+v0DGW<YG`4t>MOR-d8RSt$_C&bGiO#6sw?yC?LI1geEb-g%07o;W8;Uv1Savvv!U^_iJ#Sw@H)&ZjRTWZd(z+(w0FCAj$PY>-h^~&!H0Ew8dJTgV(TH-dnU+wz!;)lfVPvF1L^8V$MD{`gc)91RV<BHWXxS68#2&-q2yH~quod6E`rd~FIxBr;XVwgUm%`)~6%_j>>uUfA{_ubK$l)2lsz@^}@K*m2tx14aEId-v)?Og*Ak{Q5{g@g8OPyY48stvUNXB>Ty7Zk8o_9lc3=|FZyUF4(vrF*8b{z0Kg7O|D4ZZ*zGrSD@J0uUdYE`gl1D6XnH$+NUHXiHBU9$ApkaIWHYWtKOat%4bcvvMV1%IKwUHqycRcq8S4AOx75t{GG)KuW#N4=rqRsmX0UBsSEr}h@y212wA#NRPzl@v*SD&u38eMCY^ekMh_Q+|>IsivC&a^YP?qg;hDP%xx)Y}r%NT3tuw4A^dyWgSH8@7NPX#AFKLE7Vxu%7#V~llP31h~;~HYV~kiu06^L>r6>F-eDzHz#TRfb|0{>vpS1h_}U@WniJX_bHyTRh{2b5qVSb=UYEduQlG|f63R5*>s<H>S-=j>b+b3h<G@$SJKhW)w}Z0B19=OeO-e!Sz@r~j7Df`z<n#IAN707Lxp2+AX<dyAh%AasD2T3s4SRGxI&En#)sa~hZ9)7adjgEcuk?pSzSaDjfnQqUo_=2pP5^Ih7BsbOG^7+no}?ut4joM9(uNg~ARj;J?T%M-A1Q-Bs_&B82qXwJAblGUKgKkdc!9ibEh7DdH8rqR{i!&3pVP}?4b`9eEw%ysJpc~@<UZ~+MZUvntP})zgj()GT@y-t4CdDd>X7h^BMn+$!sV^Yrhp=gB_(Mkyb3GR_qgN9{!Grmjw!E6-Fc3@aQyPQvk`JwHW+OM3`RzCUE#&<S^=X$JLQ_To`_s?q5T!LVD`TB9@*)ZW0U(Rzff$#R!Gf)0gJUG9(vK6sjmXtMa9@-;<#|5tr>Knk)LFfdNr>O1PhC<+P$KW!ahB}u`iN#p1H~NCVOHAMyuX&GGN>mKX4~11mb|n^-?_O`G|cUY{bArQRiv{H1Zv*UcKfzQVG%D9f2k)HH^@JQYYoKByw<)tsIeV*9*`|(PG5K^CN1L#9%an@FGk$(Wtn<#-_Z_m1Hea7c#ybBdx8ymgu7!i&aIpW^K1lVx<2sD6LHuK}usEglHM6SR>LY+TcxtH4e1>WXK%VYqUPYU_iDsdKj%1{_)eDg2U2skrZ!oOz&4x9!`j<b`tflT24u<<@8&9<!S;t-aAohVvG#pakF1~<%^bEXt=wm0ut=hMzot_034BSz5QNDkHMIUn4Tiq>llVY+p=Inp(Mh1SwcLc<gD?KHc8kjbUHUQ2$9u?U;LGC^U?M7PQCv{gr30@6m0x|Xw?6vp!-thz4ibw-fP(0d4tq$Z{HGeJ(zK!FmZw{w`kaZsczcx=@BsoEUrsq-*L3iQUt&2+=Y~aS0K?vhXj@{!6IZqKnZ)PA=UI#-PhN5@i?G{GvGYJjP`j+x8VnOP;oMy99yx}i-TgvBw2ene_aHZ)T@d}(a)FH0}>p#htxlF8u<(;9H{fmw=-WJ`k8-nq+Lvb{!h~K`g1eBWB=bgbV(qBkps~e7iRf>==?353D^8qpE{KJm75Usk9MBSkG#XjX?;7Fr}KpYCTjA1<Z*Ijou!V61|!ayVvF;V=4z<ptp~yq!U)baaO~Hb-&)_J(z1k=u9BUI?&a0&%VF^XDEX2ua{u)jmj7vvm3%ZQ26C@Ig=W%l^nn{3`bb=yY{o(prqe<5cD4|$(W2c4BbP~$5f5|)(YJLheR`*k0`}26P3B|#0*~MEuM&U%X}0=(eQiy}L_EuZ&EwR{eaRBd$Mi>8!~?^jpIo1zk5GzYu4G9J96y{0vAu&}MG?+nafrR{Wp&ocJdJQi;Y4i$foYx_(Qkly%LNrOBoB+C#DAtBPw=sF0XXwBbDs6w&YQn--P}ZFC>--Wzn%t2N0~noeZ6HoKp;Nf*Ort5Ya29%-Y!<VA9i1wJpb^{=-K|@QGW}-c08mbPAXjkbXIA029F}mGHtfV(oaB<55^?pLTYf4iKODzsE<YY0w*L+y687Q6^q2d3DcuKAL|`%-oc`DRuP+xIGqSvUmmp&?%|Q#&~bKpvG7`~M=AmD7ApIa2rfQ|?Cl9?`IqPTx=~r!h*w>CdzO{OH>ooE*pOTnIPXwin;>z>ZsTZsiC=!7r?aqEGB~$_uP?G0Hhf($q&ic7YHMZu>QQrRU->Ev;%Z+7er1h8G-YODtbcF*9BAOf<}3&vBE!|hfKoZU?EE=ZSdZCj9)4{?o)HGj`3c19Z~;+iB;KDdF!g|CR66y0Nv6(ZLmAyNq&-CXzkm24JJ2zJ)BI%)1k>-nSuSz0>PmaC=+@V$46?riM9&oICumEZm=lwC&X!?=t+9iIRKFW@;3N#`zOM*fwXLbIGTul88`(~rRi4ZhDCW>}ZT9V+OBIcw<INniH~Aa`niiIvxt<!58T9XfAww0C^`tMFpFFq?ER<^CIdMOdMxa5i-qq;Tym1zmLa|Ly(z>lW0hY~I#e6r_eExW1E<I$8<K#W9vr|@}6c1rF)u3}i^$QF%EvBT&mkc>s?ROCkuvPs>4O<ABSs)7U0W?-6Z<JD@vEhk2LIv<v(G2<)cR~L6vy-5fmH<uyctkAf(j(m^!QqX_gueqi-*W<|gX5`yhHiq3kr8r>8q3LSW3}d69RsmOe>jqZ8QNeRO>~>qkl+7feay#sJ2VS_U7=GW9t8$dVc~BWw`@?ID6`aMg8{NpoXQsXx{iU%16Ppry>dq&tpuI9Yy3~b8LFNXVb1{?NJH)x>oRv={dUF9s8r~mQ4&?xCP=y#$PVZ8nPS>LbRgPrm`r#yyqf^91M*?U07L_K9_l|;($_Van>G}sVS^gpYm=^6j{J9J_~ZaENyG8Q2i7HNi0YcTtO6e|%p6T~3cUH6T0c*h`au{CjW4JYqk!DW9q0*2{N%U#^IQGtXH{peTfKyEo~qW!OQr&Ki2c-rekc_Hpe(a4y6~@%;`W=4iFu>dr~08nT}J5`YUsZI5Ld@H^hFg^2*$HkYo!*>59elC(JR70wcPxA4fB({mtS}z!O}qqkOs_$P+I6rC3r{<7Cb`xzby+Q&1Cu0s#Yw4UQkvkQQ_{b=~xf-*MoRAGErnK!U0w}QdroqvSr}mVyM7CT^*X_O!6qv?DxUL-jI4A*)$u~6~JxyMA@`eoMU~EJ&pYO!vqq3LvXY78$fFAa_|ElKO7c-q4=q!WPW4#UE`U#m2?>@{RM1LmMrKSW~PXkwljwa-Q)j1Rv9NKjUYm)ZG1-ho9<2Q^`YBR(Ln{X#{NoKfJLt}$51X7-tE%<U(-wijx9Ic6;yA-qcp9feO+0R%2#c;=o8FPTjDMQqJ<`#mvyli%34}A`be&zhZrZE;M(ijr<fHg2TTQt5j)Y3a};q?fYSKVE;~p~pkeUsBEijeUn|r|F9iS_>zJRDyPPDVgd2fU?doG9cTRE2p2Qe^1lW9)Ig3KtHJJ`WTAO|pbeawhCoUEGN3?*ms{UIY+K8X!E5=tSOr!@8rsODJK-8*F^68iqknw?QjkDCFg3JHsELz1wr??v>tGF8oz%j8B>1zc75TP550sKRss0sWhF=8r-ldf0$AtXLN357+r0oH9IKLAkoY?^`~=?Q0>g)cWhbExV6XL<;|e|1zvc=byspD3@k8+g^82m@)Nk#VTeCKT&V0D`K(4|~(?Hn7Gge0$Sil@JUILch$dl2PCysp2B<IG^{MsJU=ibGxhqq{Qgw_rx@!MRw@sgWSR^_>j-QlpD@Qd-O+=4Zcxm=ZOswUzdXRK3rV+W%*LOW=>vXI%uOu!t^zX%8}u)gP!n(BlK9oTiY%|(vRcLGR+ixd2CG0`TB_pm4s!NJU-v<M-?1kw(hLHcRRZ5brrN^uNjy{qcUFGB}%1V6QcCvp)fQgh4dgC56;r%a3dDQU}SC!4g()2`-ckw^GK(FkQlEGXomg^ef;!TGr#&<yH&0mOb7M~wki(?#tWnYFzh+6y~J<ZEKmayN|U1etBt>DSJWobib3~Uh7?$OM>B?bvbq<rZHK2V@~uMi))!Tv=ss+lN7p_xZB4&jjB0g1T<VJ5N2v1AT1>2)GwYyGJ=Jmln>occb~Le~PCmRP#0eWDhNFj>3y%#ho<3v~YsNUB$7CFic5?gx0FeT*$k;5v@~vAb$QLLHcS8Nd$3a%>M8&_B|M8F!+9>co#Eh0)7{Wgv%55=@NZ$w;7RvGHKM1ual0&{Ahk0(`Q<^!J0G_TEG{+v+Mvt$&;y0NTb|ELg$IAdIt_>&b12+x;kVsMW%)x2KO;{&8mDY8gTXZKjZMvgiw;jv8nsZoBK)QYi@LhAnLHt}7qzWX{Ih7N+SH#tGI+sJ|T9L!`aWj95po*Fv*T9C8$U8g)1u3^L%QXeN07PC^z5IuA^XSz!hRu27Jb;!OCi_EQJ?m5up*DiTRxUNL^|RT{utOgJJMl)`fPu3<Gi007WJ;br1Zq+b%hed-BeT#0LNHGyOsu20_f?npyOb($qScF2nmqyj;MJp97NCy^CltAXERl}UXI{Q-Ke{8(_efG5<m~A8X-4#zEW6rU9>ixNNq!FFT?4DY+(#hHrDJjET1RRAh2xak;vTJ><63KN`dIH@B7hlJ*1aKi?e*^`#{$lz<6~Ho4%z?y3?(oD<;Iu+d>w%%I1VS{5UjENv=-()2YPohu(#{h*)UPvmRzq@$|VuNGjN5WvovM4;>-V9#87Dbn#CDN_aS2>Fr{b7t!9dmjL7*^R{x@mt5^vTAzwd?q!imA$4nDB$A7<n>PuFcEhDLkK!Rk(x2?tm(6L~UXysVz2qmdo;`##XuXBgCT8Ozm#QbASr#?31A9Qzprc67iQ-QClT@o0`K93#l$@ark>q(S`7J$+ah)Uyq4(I+Lb%D5XmIgqI;fS{90%ALlr!rPwhVOXwF=4y<>AD1HA`%NpWrsg^xJ56#%CCM(lP5MvLU`ange4N!qYW#NPqQb%{qZm=@t^}$w&D+Z>FZW2kj_%Wny*-*iN)M==>(YBuu~@H&E-AVBr$D2pIm>^EKuXzgHREl8g13@sRk$Gfmg!`fnp&SQQeY)L!pLpmxy*Hv&jrYCx66GES%H&Wzjt75%}j7e>G+MCH0!SIwZ}S{WpnxMrY6K*o7xf<`h{SRA+eg0$@o`H+c~tH%KDIt+NZhX?!%x$uig=g!fo9<-GdAqD$%ww`oE?SFx?@W@V@@#c-_MDS9qxG7xE5&s<m1645mlH*~^M!pXuhOw$<PA1J5#TS7}^J$Xu!`3*f+1&#|8zuFRRPr3D{Y=T_&gh1B>nX2jo%QKs$3@h2xH9XhZD7QwIcR4{(>?``Z+^c<s;r0gD{@tpFIu_LfNCSt$>-PD?vP0q4;0^PqUf(HHo82;3fY<DY-G{q{_C~IR*-2A#|LpgMxDdkjr)mo@U%y@wZ4OZ+Lz8kP1?zh^W!JW##)SUI0#?_8z?qNDYYg~G-rh>%kSe764Aw?pZbzc>YF;=JP1lIjX!s;8EWS+rNpGgu1or9AXE%jZ*<z+>;Z?2GLBXpZ2dep}6wft++R(i*(h?t^^JLGh6#96rEJU3MNX4kQl^FE|47Xl25})CH;V~L1IxZ?`Irfa^xCyNn@R?b+gLc^@CmY>+gU+(U+ri+VB+ApD<yd=`t6q$|{vM@-*HXNT&{_jT!SGmysS&gaUET#E5lTR>M1t-%0F6SI_W*dysiY%aiWuR=U$fv=o!Gqu1m!)h8NhL9?z?av?g%z0XL}D!_^Ta)Nw)p`OT1fb^N?@=<@-Yt%qci-!^V;a@<OB&5Y#0$p4Kgnf%TYQl}Ay4AvA>5w%eT|*m#Sku{pdQneRf&>~9jfa$xynXBDF=nwj(&P&rp{E#H=a{V10{v|v7EFRbxsV!Ck(QpGdCsAyUwTia%h^rR#qU9c;6_&9_*Vjm7i5lF!CC(}uX_X+%YanY@&_r*_ynfdw!I|2f-*!C#`^<J*{)ojIeRSBSEfBnSrgg|+vOBZGWDR6NOE$<t^@Wm)FUVBPZwZH&$%$=mu3qq0TEtYyFKO~W8kC6(w%AaY|Swra=m$mAc{R3GkQe<fUw(Y&e+{}VrPc2?VVU8!zwZT&CTD(qhYK+-)YZc5|2c)a1JikCgunw`wBDq!T{DX$sjf@PHsUS+sc*}|mA}jIyzq1PqRd05@la0%xcrxzQA;?^zPdW+Q4vr5z70cO}?6O*Zo_Rxn&=#}D6ZhC9$!!pg21D-%+gJaB#ApGK>!OB<HXl?yKctF5J#$X;*0NkWiypk8t76g2Bs##?0vMw-9BPJv5MV9)4oCD#btX)^E!%8_RE=wyf(M1g)a8d}Wftll<ncHnE|)ILK}lvg*Ke))<wK2=nZEMBr4ji=0e4CMt2m9URyI9y_ul}=<n$fm0=*2r>msf)h^_?o%Zl;HWuRLVf1g@@?v@eNnxVkN4r`C}9v<ro>NOeV`wEO~zPOsVP{~kUtU^e^qJ&=;E!qoa+ADk~4phUgm?}!_RX7#57oE$9jbEGLbKL#zUtW-S&YAhbDvgo$$P@!uPzP=6X4#buGSi|kjy;h_hdZum2^M_-MykZA!BBKbY!k32;=@^fJKR@jqy@Bp2&Np2%`kK&^d1(ve`2AK5f@4rP&FrF2q;V5#@lg{m_ANK9^@pV$O#~w;bbzcF}e}evPtbkHcKA_PKZM>di=4h_GEkyz0Z01!p)ZM<TkftEyg-5o>!U`$&dIb`!gJ2s`5@Cc(?-yl}8$BBIL_(cTo*;+;>|nw$VhT<P&o%QLA4ezOk|QtdO;!7;&>vr-X(^xW$)1I8A%2Y3ZX>n>yAugm<MLEK6M>-_jq{K9Y-X0kPx#8%$fmR76G%wbol8PQ~Mhy7^KUBcE1*q}joT=7pgTeebYy$32e_2JrE&GG3n?18(dn@+E~z?u#<-D{RnCMcYZVpTErgCnzG-d87>ge^*&)atxXjYY)ZdtPu3mU(4)J#m)~q{^#czm-6X<$y{Gk;sCK5@@fE=Zp>kY>w5PEjO|O-yCB9bNCk5!ml^?vn|<Lz4|0C+;s5}S3_Y#{Y1l!V6%`%35R5s8hO0m~XAY0Ti!uoKKS8MknS}Ki;NAH{Sjv$PzU*xWE7dkw$+--k_v#ClaC8M<^Mg@7odn`MPzZ|1EXKYtoj=dOs7zmP&la+-HEq}VQ(ev4iFJDy8h~`hFiksgB0hWQo0S8TSk=b?6W$+eh!=Vt5j%;#+^Gc4FcNggBVET)jDy;dR=3~?+J4blqQTj2c6|sIBv`}_!;5glDMJWr96`G&nFZn3UzORZN18&PAe(W35G0|!Hz@r;038h?qds+8L{;QvRIEM<4;bFiO|gMBfxx$nnile^;6%t8rYbe!&Y4!fqYFz-B1~<l%Ig!yuC*XNn$Qd)vLnIRw9%n26F1$q&5RfRaDz{(v<mm96vac+rmkVjm~Ac~kKnQiGrXG(Tuj(6DfO72$nU%jXVUr+NO~dkJnU8yx9dRfhrd;2d8bCdTiIo;=#@3G;j7wW5ZkQt&O~Eson9(`KkG*ElyD;*U<XK#7Ch{Z5+z>UHG}sqvzPgFD~xI#1lERa0m)vkP}q%Ld-%>K(0XU|PB3(g9v8+CGt}}vapj4$%ihp4fVXZc(p>Z%bk8Qc9)>|8!;dqbeW|eT3<Gig8hF%#J5erK9t#%lculTIBaAfY<{m-?>N`Z=36PWr15U6mhQqm8Ws1!x4yLWAY3Ow+JmN|`>7do_$`lhOUvZ%TmLgYDkUy8v0!an!iD6%io4haB=tYvaTQC!^2B6E(Go>yFVdaT0K*Xi(bfF%-*=|u!=VjQSU=_U44*oj~xAKaFl11_~F0ZSScj%z}uD-%932yBek6DTnvw1_lU>XxoN*GnY%a;2NF0Cfn6@!;$&bc$f@?*10_AtE3#fGBpX$G8r81(h}3!wB}^wRCIYh2p(CKh9tx{girU@F-`5qRcgIb`*iKJk1e&veZdX#>QIJW>e3aK-)wM#&H2loJ8vZaS5fZj*e4T68n{KQzS>TKI@|sk#9(Zw_He!`SjC$IOgn2#%VpaAVUy=O5mjYn4G{Ls&Ro`^j};W8jq(uTB=5n?ccr^PSxWKSaJyj%B-MT*5{~iEDj!H`pB+<X~T>Hg@;hqAV@0y(?NOlZoqQCPiM*P$w1=0Q8?q+^Kubq%%YEa<V)jt7OXU+{-wWTe*@W%v%*n(NU}CJxQ4{G&#w;>}S%P1MAlgvaFHrsHTpRrV9bMBMno8lpi@=f0@5oEq*?6jv&8AaoR}$Ph>3{-&mBigorvYijzPL3t!7p;z*m=4xQMDb@8hhS*5ecmzf4s#Iz;eHA@7}g(wh4$B3f^5q4HP|6V;oO5A<k2)rC8P>1|KWZW^*AJ5k6?2AY=Dvlm~^S2|vL$wp4Xcr>1;s|-R*As)hpwBN{$mEGN&+efuJt3sOxn8q@gQ^{NKiNaF0Z6`EUzz#CL^_<cduL-M>B7HDcZyOCFDXh@A0qB#MAtdUP|5vPES_dChumacY#KFL%7v6h%k{%)IFNET<y0j?y`eRQXb(CZjDMvD-|N19KSCe9S|Q@Y!1?4Vu$1iX1=k~!_0OOp!xnCu{r7YYD6EjXhvO<w+2jCGX90b_XY(|aUs?UccP?Wuz0-yz7zq&w04Q)F`q;@8JXvKIkXxOf5hLCe-oE9gEPC7BRot*xaZt$yC(EW7*pcK7*&NyhlbSlWxbga#skB`xpG6Eb(tJ&8P)6+l2jx;ZUJJJIWt)gwycQ~lFv}$=kU7q#)q^TSK?z>JZ5#g~r$oA;?H5cQ28P8?0Yagph^|@0G0b;nEr|m#0>K^XOcY)fXvVE-;1b*7kx8dl&518mY?nv<Jwkt^Nl<Ab%ARL_F$_rSz+tDE*~E6KC<>!|l*E41qGz)njF283RbZ2Uf>$MaW_7&47*>V1(eReE<5@?3<mp1TkNKj0@FJCeV<KnR8gT+ki;P<BmT9faoJ(_%8u1cN@&e`BnLeTIJ0Xlcn8N7bYY+F_2s-#HIli`k1*~ZX0cqqypiq6w>S8dzN0`%lhC}UugZe`JD}(7$e>lf{??K-G0uFXSSGPdqyWD?`O~ikBl^ze-ZoFLv>XwJ4FvOHEfu+R#?4wOpcGOT^dkg<D<GBrbO7@yPFeCK?(zAf}mU(#uh;D}4;1fdU1-P8QVIW9abo;4P)75M0Tx!KAW8E;m;WxOh=O6C#oNh$m_+vlK1;tD$J09@KG<L~ZngTuywM@@=waNUFzlxeeN#5T0gy1mh?!I=+Sm7l-%ES51A;-f2v<Wot&W>*j-gn$3hUSiBiWkM!AiSq1WEkE)Q5qsgtY^jHxtU`u($u_}S%q;y5cc2|!9Kjdv%dG$2^OMu0$CNTO^I2Twoyc!+fp*$Hh<W0&M6bru#}O5*S=jt7lNvoO?GrsAUS#pT?ap2bx$K|^GT;2Jkd3@gSZm9@D{jRr9}V6g9v#Te-0@5O=P>+2&8+gN~?+Ujs!Mk>EuN7^-e(s3{jTlx<ql*<YveJm^?+Xu=LyyX5b%m?Ffz`92<-Xw`^@GzN#^pClyy!S^{3hl>jjr8}WUB5G+0qdZbDsiU)D}b`KzFz49VNvg}mfbc`dyE2$~zVaMbqh0rya;jkjl%0orn+nWNG;a8@)aIXP~L=&WdcEwgwZ{BO!e2S_uyqGJ8ut@0fHv=1w)Y{SlZK8dH=Rt7ck$bmGSGRapDleYDFq7a1RZ38Kzz`n;<{l{7C(Btr5-IK(x((s1Q#7eIlExd2`q<*KdcO^~p(BA2a-rU^s=;zw1#vZ>IEAqI@+1SVgSVqqKld$GbGbHum3VReB!osXn7i3}Mk-p!5R}iRD=j0`@EfTc+3rxDFnNZBc&6HGF38I=f-^{g*a@!tp74<Rq|NryU!My7m2}qh)!Tzee=3`{3eC-t0yyiwZ{F{Yw~L?<cv8k)>6g(~C8qGhBzFQG8y8Mdwl2SHzMX97Bq=py_Df+hB1n^qCi|$qnWGIf{%m$?h3g}sD5&iB|5qrwfAdc48lD~>=YE8%m(N;4qHe<yM0KM7LVrkBtiiz=s{8v{9_*VS|0oP#2k>mihVJGRG!-|)WMJwa=~P@>t<%sBa{T0ju;;CLi5SL2reU1SjjdFZv>bOe=@rYb5?57Of*PeO*0)K>reItF4sZ#E+ovE`+?qd7ixL;wvJTwsrUYKI9ZUek5k~7=Jmh%Sv{Z+DMG=&Rf`TLj4MV05R?mf&*(hZG8ulk96WsG=cvFwe{B^-9yQfgV_2_jLi2rf`ri|b0?DXvMxWNUK=d>TDd@NUu&Fd2uvXkLHJz4=Qp8Syv(M^62aouEI;>!%9x>cAM3`1;H*F0Ao-dD$KW(AV&Y0sVnXt6`D<e9N)oBjz2))2HMu>o&OhtAOWkJq5G1SX9bxtTIevO;tq7F09qUFR|1cmWHf3=4R7#HCjj43jaTpywgnvsEHoqNJ%S2lLblSHR4bOOkc|!iXC4B1erM6rMm8UO9Lj&DTnrZfwsR4&ch7S)vq*uYyIF_-?tt7$!oej8M|BXdeky)vl`YdfOE<8RUdCK=K2RvZ7u=4N{AjGNG}IGo^)u1X&E@+rdq{%mF!UB{Xqu^W>%2I02{5!95p`#EYmtymnj)IA1y`^}Q~%zdmioGU0B|lndDt+0TjzPH+;`=Z4mz2T)bNNel%9!+kDDCpdKWFfnRHEKD2GF-|I+zlw$|=op&-WSHg2&r-MB(3mfV0~)qb>p09n<`0^2DP4*>VgT(cD{iTk1zM4kNQ*kFL&qC;MvgWWa=*WTr-}NRf(Jrxx*>FNlK~UdnxphJ*CtUb?PB%h7OV0|#QtFLf7-9<9U;te=6MbncX=)x#xxFo>bI;~n6@Wix#3;lC6!1RYeleXqFZEs7B}A}zxxwW<prgRfFBzrMtVw*4<ICMcSY3(sAWPRtSv)ul`n#}J3xG5%<_&W2K-fJoa|xmwSYV^Ya1Z7;s8CSu2nI_y(FPZUJS>Q0AOeXMvt7l^|mW6Pg|<phZSd8DPX?(15gK7b)LKi>T&W_7^ANc7Ka-j=6m0dWVs@v%3f5sroG{H#(d{9f^AJ8yT+I})Cuhc#kGMvb}lbA6~DrU^}Pn>l{Xmd%feTGKAiWWWZzeoDo0CPPo+nnN#)1l*0)(o0F&+mB}6{0N@XXW82GFou?(>(s=YAn!x)URTR&5%)7;<vr~_Bn%wH4AaGPzQM_QE!u7J4!59;>8d({?*R}BKOn$}67+ipS*rlt3l(VmshPv!`nKYjhC>LdH)_<YUE+ySYo1}pL%EMSVn4wb!tw`zct0C_L-Cw3Q!NOEPn*>|t;jm*9@Ujlm1zUCy6^=a5t_~9`A+hF|3>9BeqItYHJz@Sz7PwI|0Mcvcanvq`be)K>0GL7~#&CAh_v2^hC9r8LIn7W8y=>kn<x(y;P8$|)1<~py*^29vy!{j=GSWUBwZfI|m_b`Us%)Lkpr`>AJ3IZtzKEf1Esf9=HY?jW7oTb~e4RbBhWFd_LZ-8GCX&G&p6{a~YT$VsYU%<sY4D<bh9;c3lCUwcetiYEt<>AO6zYly-#JniLEjbb9t70GnpsTgAdbx^CjN$tf?OQ3bCWcrU9^vt+x_m%h9@SzT{x+?-EzRznjy6$sRyC(HP^>Wqr8PD)1y#Z_A$g)dfgX6kv%X2O<T+jR*5x<WbitD-F7(#nijFO%=bli&_Iqr>=T(jI3j91rO6_<+)I+Q1TY20|Jq;uX7eP(=NqqGQ+fWlC(_=NDLfexCPrd>dsKK?8m<L-glnB}NR7K3PfASSC=qglfMwC|IWahCDk0A4C*=td#cg-1h(iaa3ouVdK=<?;0T;(4ygyqd^7hHai6y2)2TJyMP^Y`p@wt3VBlk2Lu2ywhp7#}7DHCzceoq12`d{0TkN%YgWBW=hqCSe<iTR}Qu<bQO*jD0o9>;L(12XRep<IoHyjJ9rMFA6f_e&wVRz>X40gBOKG@htfpwBenQQR##FQJMvYsQK3a4CW=Eomr%h>g+ZN9OkAxsiS4YagZ2+Nf3li#!K%OKyc>*^vN?BNz%3=C}@<~^*n^nJNm9&B3jXdRJr$80T|N#Khs2J{EeA|mOH@JOUDqRuFY!M;5631+JbQU9#~RjQxvpe%Gz|Tq;ZWyjht9Q3OQqy1;27(@GC%VF?zB}zN=MCW@io*v7vN_G!ibO?L3x@w$Hc`&_!Smw(AbbW4m?P3!IW3srHpk$c!91)T9Yz!pg6Z_u{Pb?jS1C*N_Yxx{jQ`s0()8DT&0bPD!v^e7vvZ)SZB!Xru(L20mqb3sK6ljsNyz9tH6(FksqiA3^JjakOQV_kuc`or2E&@l)i@4tm`ZR7)BuMi-i7C#K(cLEtYSxRv<fu3s3B&-<RpT?DDq!5V|HQ7v}v)@c5d4mwio=<YKa6x|$(s`P3|7(In+ui(PuCC(}uCpLX}zXaK_5oQjIU?UqLb#u=TPF>0;=m6_6jOLf)uzAaCBfPQB!Y>doskK*`;a8hMdRT*0gq&Bm6m}67;L^jSJTPTkgdWYkR+nW91*;cRNDE~Vs}J%$i_*^LX<wbT6H6R3<e(h<5|*yX>>{E*4t}+!Fp~hLrWM(e#D5}Knk=hYp8wGC*rHE)w%f<2zc*2MixvSAV+#QI8yO}8GUZ7%ue9TXd%8R}#l75mC6Lo2Uph*u$)!kdY$F=NLe_E0=wP)*r1Fa4?AWPanAsIuvC9FpD#s9p=IB4xT$xWDI<d3-odYV^bd1x`>;R5a={8C|ZC=~Hz?;HB3U6G0wzd6BZBwJ)p8%Sq^deViq6A{|zQE<RyyGj^w+u-yR&*4B)Eu_PGCDvXD3uSak?uNBw~`o@kGV1%-<Xi{S$J!BTr|v~hzcXm^V>F`8XV`PWbwfLuIIug80)bks{zkD#qUrc7v3-+2vlYE29%Qs*K8aJ+_o_KJJKrznbu5xeJ0Qc;%O7@9?zuN+KwwNz=r+8Q*4?<h=6XX7bLCTj}K{#qOEM`9yc9XcXm1ZHIm$Wr1=Syln7YQ;?3Srd2|1K8B9ZiwqYxm1ipzzAZMa^Jq)3RF9Bmq0TnO|B_p-aduJ{T6j~)f#~O^cU#Uuss-;%UmJiL;ohsTaO7dk;nliZ-dmtTDhD`T#-b7QNw(I=wo={P%rBI@PuGV-({})W<bvxm!{#^6D{a~h}ES(w^d$%;zbI|+S<+M##&UL=|#m5&ayhSJ#TfS*!2&HvX2w1EK!i8{@Q11^)n=-V7__E!n8cs2q`P6^q(nh-a=x7`7it(#x`)$esF1jXuAU@5yJ`o*}UE>dXn>4YW8d?dhJ8M(dd4qjS_iZ_(C<sb(^zZstLHt|tl-784(-YMf{?Tmsf@hCQ=<XqG#Y=muS8X!~$UBG=QE?U8ELmQNwipF^@_xY}Xk}EU)S=TZ5QVANx>m7S0u?RD3hWfc1KK}-=plj>5uc@x_mUM@dDHzNw0}uOFA>v0a$->Gqn+2TaRhlZjs<ieZy{5XK9{}M-!-76xNQEgm8Bzxa~(GF5H1STAV;$BBqEC}+R`gKud`11!rkueIkiW?f{*5B4#sU}XkyW3G!2>6=l}{9z(6HX#LjcV^?*Q`H*C7M``&YWvFpgQ-K;?|MPE!H6Hj-Lv*bx;6JTSX7D=L17h<{f85Ae&6unk|Fmw`jz5wt6s)_~zISs^%2M5p)dvA|Crw>@Q*gnCJ8Lu$e_`=1^toGMw_M0E|)*C<{CCk^ZN2dop3PjH1_7N?QW?>Lc(z2tYiD93Hd%kpFQQfnNWteTZm<8^+HaMHW2A-=v_B71ZpjSh@@RTgXT#zlrXa7c78!+)prW~#N(z}p<%M>nbb5B>{ZT&v@=baznjfnX8?$M<BZ(zrx-ZFclt1>@Ph1c*9^9QAc&%CN_^+;{nFBYwU4Bvy2$(SXf)$Lpl;%M9#K^btuW>i6YLbcj4>+&mIv{7(2wWTV^O<Yug9Ht}jAq3B&v{6u4A+2nB4jlERxb-wsGoq?Q!Ppr12^`h>C5~ddCjU12-WR$Nk9+#_ZVfyOU5*b71BAoXqdW_)4y=F@_-nNIEb1@#BeM&@!kjLb)p0dLf@A8jzCkR4c4hR=Vr=}J?E%&{%u*mK#E1d$X|m~7-SMHYn<_L6EI$zP-9nC7lUeLX+fs%ckshhsFmUYKXli(LJD5TzM|SaVyi0ELZ(vCc8ca6-szDa3;(@K=^;Ey__!wVNV7NqSx>PuXUSFg_aBEHlPt7{)ybeP_PT>o5h9g6rDAnlTk51Ja*@ts3c&4oY`B2SmqYKn7+>6)s#eWfAF4}fVO?K_so3y9SY>G!m<N)kty2L!R<@rFw|B8&|zfulRJj;0uL7LK);JkG*HQE3{jcw&QmnxY~OPoXW>}C~d?@gAqAd=YrRgfx_4@U1UY;m9?b0u8F6Ea#mcJwC`<4mC=LjvzAL9d~(5_jZWIpg-kzECG=HzBm`#%%(cBP=87dX?*!i-4Hcl?dC_70#v_`p4pd^=ny;5o6A1MBQ=ilbeeR&zBAln)MN4X2pXwTfe=dxm7Z2O>r!GoO-^5Q145y$ELc^OMtUfVboJqBBs=0(YJBduDqAT%V2Zq-%9D3c(}7BL4kEV&c0`P%1c&4usYR7-^idBVq+IJ3_$u?ff>V!KO78=6UrG6bfFeGLlcnPhz*6?N54+OUJ$Kc;Z(u`sJ4TkCtOB@$VP}Xy=p)$7*H-8`R3jT@x;Dzdvg5Kf{W4Z4!==YKVF=gju+ZiIg#>Do;*JOq?RkzVyEY3N)Onp%Rg@=<W-;b*O9{&RVzPq#O=c&hu&J+xPySqc=<(urpJri_{ht1_1~NFJ9(*kMc+ps5~g5h#g0%+{3`LEey0EmlX`bGfEaLHKZLN|xi1510~u$gy{tck;&6IurF!Kf94nkQK#{O}Et8ysTD#eA3*v8CK|n>^U{`64$-r9auN}4-aW#(GvPs`jH0p?zgIA6^%H=o{!xF%8AOFg0dR>jVjn=Vi<iwB2HUeH+F|~u0A??&M!@-O%4Z20Ko<@9UuG*w-Npx9jNh>_238H+C3h0oAhEIi#ns=_1GU-P%tXpg!1hCXl9?@AOdM9s@&VSZuN)mD>jY@TnGH8MmcIL!xsoJX4jJ<I`ug%!ao>K{5VG3F_e0}gC$;GPu9+>@oeTKJicr{-_NPOHthV{pe;3OPgw<cwKV{Qi1c}}LuW&bEyTkIYcUz=Zix8vRK7t!^21(#H2l-fQ!IAVOTP}9Dk;?v<KPk5q5>GKQ>@6n|j%Y3R6Ox^(MwU`zk0G&(+Rj<@d_M^d`{2IF}rA#TwR90eb3U}$h{`Uf{0Zjo%0hIXI-f1o>i5Bya+R%}GjE?kvkx-2%O8$GRhcbyzW>uUleQ^_0k+OT2$k-BHGNk%xOhU8Nxu!jlA-ixzCWeJ;Z4Z&or1F?2WNc1iu_=baytvT93adq2(~dsmGmqcyy390Xi<bKSy-qEOr}pD~wHEUOH*_d;;RBjUhUjEY#<#DBnRuGu>kG=ew?wyCaiWrB<{sDRg{(-a8pDeX8>a6d8%k&*CQF}1`ZBJWOQ$BjAbO~xW2#w3o5(opuyLitGDVMY1*@D<6|E25paDzf^F3_vpr@)|#1377hLW5fW~3JHsj6cMWa@8CJYJr0XoW`{2=Pd!L=PKo+e5uuBRWI^A-q730fzd;43a?R;-H0=9ijz{P=Gf80}Lo&K?58ppa20CBv3&D1r8vff(AG^Fu+3s1enm_gxLTJREIzeqW}yd0MHj+cu0W;8B{<31!ll`cn$M#0Sf|P(18UI26#XK5L&_m9<&RT022%#AOQ)$0}lugdLZ&ifer>JfB+acBoM&~CX4|x9N<_776>2!fCK>G00RLWa428{4gnjI`~fLw9+Qk5r9Zn|J`q`8X=PJWANt0gEys~6u9<pS$>o7Y$XJ7CNFO$Qyb;d~yZT7gP<)ajE$_ND|Gig@9NbB+n23>>gh#%Ce<=^o*d*4}nNB@L$+Tpa@Qg>(SuF~ohFMdptlBq{%xF%nm9Jb6<v=whg7s)KE?W68k~C`NRh1PYtc%C8wvGwk<Z?O?VWf(~ew0h6eU^8JRCLO#8LpyD`(V^)RHM##a*z@^UPZ0CjO2qS!K!#zgoF+_oz2WhyYRydA4KKyY2I|3hjkB`xL#2e{@DExrwyth37WDTl$gaHq+`AEy=VPuH&JyjZYE{Cyw#k-QmauX4|>=T!31SFPt-w*;gYJBk?)-TB}A%;wz5bOuhndLlc`_2(WPXsye7B^AlR@uZJ^;JWr5%hMOqZ{9UHTw61~wfJL8kFfv!?{7=DSU+S-TaQC{K^B34NsY?O$lYbbKImXI+wl#a3^t|aFqUYK0>gYm#Yh(h*gqr^RjzX-c5ktAYl_bQsjQ%&)i7;)Ts=MIYSfkU;f5Uw2OzzHkXiqdOJa-=jtnKNc)c%WAj$^5d&nOQw=@@d&e=t25V<R4_!Nl}f6iB=-MA@s~CZ-sbhi_#U8>adk*W0Xv*918htE!Qt^nbeX;Y%z^3W#Jy|Oo@<#RO`vq=V=w!u~)O0?T)=u+&~ZcM7f^mrDD01t2v{3hEgUXDH1nGtO@cwkSzL&x~YS3AyxBFCIzkf{U(1@sRxzrNHZV0P{x*19w#KJo+f*y>Xt~OGo@FD!zv^tf7)kWeyvQUP-o@PF@zwmnI-XEiPOo@uszL<5F(3<<8o#bD@5s9n{Pjvhx#}+G!-OjRLUh;O1ksy@8LN#<mr|P(LZk~>S?+7KG_k*$V4`{GBb{%Q{!)O-W8>8*(2-6kv7C9lH}@N<(s~g$cIGK!QG37rw*?%i8OLYN;UJ1`F3lpy=Crr1(h>*>blS$geoO7OW55h)050PmZSHj+xE#kP&k<xClPJiOtxV%B5`Xnscmt8N!OZ57NRec6OpCqq>4r1Qnn2ublNSYf*tpN3woI-+|2MTE$GqQO2m}e2rH*Darx?0m6sve^Pe$~HpHP)O=+E1MBapq-Akota~p(aq=sfjh!cjVWt^pMifvyfqMWXp<$6Aocx?~O^czNoG(ywYQQs;=SIFuZuSKC#IiFcwh$S*fNY4omgIZPZ>$Ko%wP94RH5229cDKltqWMd<ZyK5@Psov&xKu7Y1%1AgQHnIE<W4N>w*do`0T3963IdUFBF8afkirLKAxM`Wnh3~oAv79=r7#$R0GOi000=-p03ZOODFg5tS=FgQ@ey=$qA%N6n3OD8kTMZ<0;`3}xBEkb>@qCK^};#&O0s%6?27byT25MX{<Rf*V7CsDJyp{ELQLH+VrV$TIlu1+VuC6o5+<%`Ki@vlFu;XELvDnk7CMf>?YV&>t)bU_rK5Ih`GyIF{PRqVP(xGNTt#uB>(ZjKsbQF$iTXvOUEU#C{VfUd-Y_GsVN)Nw(3-N^oUg?%%h5Urp>IEL0K%@2enG%cbXV*kq;xOEN_kQ5LdC&*<8PEZsc-Ww$rU4`;Wlwj7J>etMQH}NosFh9gGJD=PIv_ufGd9*Nc=jvc8}IMnkx>Td3JU30r{pRu)AwnlHHFAXT*`&%(9KsJ-f75B70oy@aSo16`V@PSA?~W{LatIpQ`{gvVt&z%MU=u)vd>vkRJXi`%Oi?U#LOQM)3D03^+JM$jvcv;8s%$LKd#JWTf1fSBMUwB>)T`Stp(%a7_!3jXr;tpeR~vnm!6L4XY$$a|v=)Q31^4KaQfOxZ~LVHVjWjFW1Y=uZ*gEt)eM2=yuJ+k8brjfTXDQ@M7uLpJC-Qy-eBIe|Ry0Tx$@tq0*KN)j=vD@Z$Biqf?SRV5BR+6L*AmWg=+Efs9U^iViQ?pGhtwjaa_bdn3A5S8IAxK1>BiyW?sWMPgw@428!C7ilYWwD%+N<7D6`2uM_A7W!q-cHbMtU(4($nliIBkpU9T5Y_KQxs?nF{>cshC$~WE3XG!HsLl>2R{zj<VzwcWx9XC#kSB17Hi>o=R%#?-u8Lws&jRrYFUqHc-w1fLhedIEYbD4A&2V>Dsi)%?ZHsuR(stj?=Q!zJ2ARsq!&Y=`_4ur0ba|AB`ct}X#56%eE1HhiNeSs)f%IJm(nrTvq0}i4lpq0y(qw)VBEE#C3^C;2<H$N-E9GX<vf)%>bMQkH90+SAU~AEnmEO=fxu~O06?{iD#pKB=D(~N1H(kOF+MtoPW4ZV5V7>{1#G1LCL!>bQjqk_sIrQOVgSi>`Sw>5*#M%)oyzRAncbL2l?CMi-T$)%3K+&%ADpBP|lQfQAl+Ru)5xcYfq0pB!i`+{vqTf4|rRs4s9N3#~Y)=qj>)Wlz_os`#Yt-cv|FQ8^nd=!`JmuY5W&i*Jt7v{@E0Blw&jP&xj6Qyp1aJ4HI`d4(ae6X|YQ&j=(oIYP)~Qj=)!s_{f?6iF%T|#tX9=>>bn(#w^f56$zL41sO(Il4WQ|!Vs~S))Y_P=Jz0E&B3HjbS`+`yr$eZxJY6VaqIVIVWcOb^6<?}#(hhp;&of%q*w1-KI44p#V{*rO+twcY2p7d&v^-f~=Ms4_&&_Hvt^*H_P7qMERznek_<_sz%gQHao3pQ#4U;#|)iXx4VKV<Y_B(Q#>>dIGk;I%)m$MJvr4H9x3;JSp7Os!+DXhS~P%8UPtI_p(Egct^x3Ra|kFh^ClDwTWY6Fx+R&fW?LE=Hz7Aj&}}=pH&gG%V4GYL3~8_S8Z1YzbYZHnP+a4G7*?G<kDWY)>FHUvNxf2_VCAxU_@D)(-E0ZYW3#Tu8U|9p9&I?Vza|2WF@$7Hk~E|8INXGayalWYji|yfW438`aNg_PUAr&rVjSco~Z$H+g!<NUf6WB_9WyXyzy(1Zpv>EU~w!t+vkrDl9Bq!eKNyyBV|O^*z)6&xkG)!H$f?qm?%S!zIJjY6HEph$L3UfUHjb)}x|3zFc2!un>uy`7hbGi1ZZK+n}V3y^DjXcr!lhK;SqtnaCP^Du5sV+i~gTy+h*k>f>ic?|(q19Y9N*Hd^Hzz_=3oFK3I*&rts9K0s}P(h_Ao9}%|?{Et5>G#LrrQD~QXtW#mUsqDt_?;FMDa;)8eKPEI<AaD7H3<I<)Di?Nbc+OzN1?0m2-la%1(!pTUD;9u|!5aW*rDTXMLGl6xl}zoy1||S30bNlXB$a)2z{*B~x*$RNS@bplXy2b%6~pk$g^y!OQxS5ERMNeTiv9o+l{?V3TS;*5$|hdx3uG1yO|g)pnw;5aCGBR40m}v7K%(?}bFxooIqE_TQs9|X_QS$L9jM?{nzwNQF71|qZ0|hJVk6x0$NBoRMvNXA?Ajc(I6pQa9lxlHvErOS#UH!71+C@l1~D8athtpOm!1H>5^g_n??xawZCHS7;N&2aH?Pk~3qVEMtU*5IUtJ^tODOYY5H}Rr{z%nF{H>GR2iB@WGAWmXiZB8d|Dibaa{$jX6$Up5pFjt;#Mpo3c|0V@47M)S=&(mc&|J!R888E(s{!0RM#!o*%-47<qy`S0JB80Oz|JX~miXrwjPQwmvy-LrA>IjD%P?KbVNvE)V^LZgb_IjwK0v}zHyY(vWjTct`gG&LF>V**ow6D4-gUR0zFzI2S7wD#;xL+4P=UzX%3QK2o(ns&#>@8Dvc@(E?#5uDZbNNRNz3M+g7?<%5gGmxaZ<Q6yUC;f_`9UCpp<Qw_hh>X959*in%FAawSYpI<abN(*el9J66N_$?l9P2Eq!8e_W?`9#DS>b_k@av>hS}ZBU9+o;_2FGhO?44>y1WalhGWlM=E+c>f1ClpBaOM(&gzjhaj;LNdo_rZf(axk2oD`PZ(|K=tk9;a%bzBmG{Y{tGihP?ugI2aIMUKr${@+fkt2X4^gyo|KX-bZP5rMU+lhbJTy{OTq=_fm@V^$evZ3vm!?y|_+Irw+q9s>N(LvZ#VrJ<v;wyE%<Q-0Ly4HCf!;BA;6r!goeD#?*P;RT`FD`;m?SHu#Vg$jFCmnT<amM9X#y}}1+XUPLH7r4;8;S|DavF?>11{vx!MtJ{baeTv$vPxq0GS9T4H`Za;`hd5O<FmOHs?MqG7xELMBW$FUPb75isL_-A0bG7Y93JR8Lnqm$7F>J8FkFqq28tFd%#}EPZ{Quhyo3Iju@_&H$3UKkHkPHffqDJxOsYg4!`Bc@!jx4_XrelOAbK!CzjN?>3-9GKLxoqa`;#QhGnD%8qK2ns!XI*@D`4vt?o<Lf!sJ1Eroy)Fok3?SxLC$Z`6Hn{x~Hg19H{8Jbj!IxRf3r;S4oQaHdI3;y32C@_nK{hVdj3|iHl@EpObo<(nI!bd1JJRcIASG1*}{ZrG%Ek5b{3BX#a=Av&!tQlq7uF-!XrD*Su=sVe~5r?nZy>(H!!ET|J!S&ejk_AwC1iq<Kgjd(vPX+jRlKo<nel|{tVT%-@|9_y`uFGO#SAE|uYypqdf-F+oC_L9+8-=On(xd`XtaX#JVcTp~krXHwA?7bx3!Ytq%D;@St({#i@3Ah<9F%u7yb%kMCs0gTp?k9WZ4&d3u^t{53fMGA@p#<6gWQSb_}TcbwJMhcl_z+eg_b!MlBjhezHwYcLLtBY^#=Usq9BY|y>)3PWtjy{P<*vjtz0mlAf<dWVt6f7*@mih@+D<=scz?^4L>rA$xkm}-zLYV365)cXmCG%rFNnRCjMt}r-ON1A{9Ts>(;(+@Hc1wZE*qISShPz0k{3oexkM)DhB`Vsz;GAeVLOi?;*)CzSt>5xJ>`*3zFL1RjFMfu{ERx<oBmdaZ$>ZPXt3sVw}UUSy(xlEEI4u=K?X~W+F7p+u|2>=$Hah@Xz9su)DbaF?BP>q@N?+%<Iw<1H5vVx2GwZZhP~1<RW;&D^IG4nE67`6k4rleZ=J>=V911hglyNIh&DZN+YElXa+(ruS}#v6BN?P0lagbYi$-sdB^>NU5c=%g!2uq{s+Y9beVPlBHh9qOa%a>Ga`AdM1^w-esZENRo^uBd?KjgfZuKFr7L8f=u_xd=w5Gy8vRlIv9wx|1b~tFhlP-+^{E2)Uny0daGx;ixmH5;Z6F&itzl-g?VdvufMG$X_s}1X`<XB!0`SZbMIfVc%PBiZ8!_C+`Vi7iEA{!<C>}P8H>5UiF11Di%hW6Os3ol$Qycf3+9y`{lpwvrMxtMJ%xAHsOg{Iy8@|l7YM)jzMUyJjt&C7%Ly6N<oc`F}w2jTgW>8m7SFdY^|1v4=`!4y*5CZUkk?O4!E1JB@2A}mPFiz!`{L5{>$?tICA3Y%6nG~f!%~931M#{gUSM|$6fQOOP_echF;JPeOIR3nCM(1?<xHO5>w|3bufg;|wZSa@7)sS<~>^@znj&eKjO0Fp9M6<C4d8oBjeTc(C2V*d<=&;M)L%$V^+a85{m78*0+TMsTj=@qttJlkQO7$D+gyBGbBtt&c04&bdDipVaJl;Z<OR|iw6e#8)HiAUl3y}N(nu}j21oP)0_R%jY_h|oA^_Ja>(#|37#pnux$^d#iaC5!Z;-Z!)2UD1&4j>`)hfz8MaRx&|i&eJ|X>@u_*G700rLPAbg*LP6Kkjfh`MEe<6p87v`^9wTwxS(DE_lC6b=K9Fg;95*zBi27vf4q5lk^eFv~9~z{K-XVx>5xd)2EF+19~wV$v&PS-LFy^x0ysb<>b-^PZ&jLTRb2MiX<`SB_b*vc$a9e4e*qRVha<5B`Hw~NEWB1c%X2M?1yZqR1nBVO|Vj9h4JdS#4bUh*CzU<;}dKfhQi?Do3slo@5_=<dat{b+Rlf$QNIS#mpF{9f}cB}eF*;@Lf%(g+myy85m<G!*jH;uk+><=IE1kt#WaRRyJrJ<du%M~k-+!n>;U-6nL1ka6Gf3f8$rwVa08ELVRS0*2WJF+UiCxktbdD&&w|`xD@4uJVzM!tog_*IXaSQ4lo@07D^c25?XALTSm%?pRT{qaMuJGKm6=!t&#jf@ZQ@aJ<CdZSL(Eu~qaM@FxO0vh<iE}F&>$V_3w5cm(Haq4qL9S3#C{8go4v85qm?An|I<Ek^|0a3$M5!twND=M4erLpaF4ZGmR)pKVS^s$R+$kOFN;RIjM`o*OFkXg(p9)haqNTpO;KY_H7XPk9PZV2sDenGnjIl_E>hB7QDWF?;OgInQl&O|W~;5WxM{%#M`&d+y?G>SsLs6;+J2cL6!Wr_)V~9b9NTeEKHXBK;Gpx@#CP1mv5G;dXLlfD1SMfoomCd_U!)&*ZiMB^D6%48myNXS*wjhr8)hfxlh=rdol30{MV;F0bFD^@Zsa3twxn$dSZ5J#9u56vqg<#dJT;rCYRiMP!rKPM(Rl6ou#kvtB_*v(c-=6Q?(gE}ovI2azn7OX!Vy2TbMGTZRx(g=K)s=)cMpyOR{o2ambV&c?ht{S?~5%K+PvplI})6K!Bv=zml4aQ%_8<4dbM8vAAxEf2oqBPp)DclTE9YAQ=nbj5*I}BbpChH79w**a>{Jt$dk6D_N2t8wS4NNM0D8}MtUFINz^tttyO}IHqE+xW(={KH1}~~`un2Ddit>Iwi)uwX!=Zi`tzXM<HmBrO?+PthZ4K1{)5*lk1ukZ#}f8P#o578-5R76^0u{W#C=W8f@{b2yEU@EmWt^|F<H((pJ#R^XgYs%+G9n?&KP+Lp(x){cCM7n>)Jo~wDb;K$>ftV(3I<V^ydDCCi_`gT2F}087VZt*6s{$#CQG(r|;aBOh3Y?ZEv!yLR@Hm&{;^70h_v7jw*Zw58PUXMS|MQcPc`)7{;d?RjlWj4!?giP75Be_|Pe9c?y=_@kyGnOe?BpnbZse1W6V0q%WtU7XQoezZAS=ws4q5>Kw)&cgiDc#8HWO6eD%irHw>8hV(6hKzf6QK~bmElQ+VFR~poI)os*Bm@1u7oX6iaD+O?oPzrzn5-aDHQG}fG;vNLW>MU=5(IvW=Cv6IUng7j$S0T}ERb6$B^-ap2WP~kL9zl{(dLuu6`epe~glYRC!l2o;IQc>X?+|J;x_tjlfUjcC)}R%aoVXXjPF%$ky+IXAgaRZ$lu&PGAYA`hJhpNIkb){Sea({MI<Co5_+sMm<@9Z9M%ei8!L*15?U=1ycjArCXcc{G0f3xE7gWCXtXM(5;6@f?8*_O{)V;0jh+e()z+1kGQDlZ!pLoa8mmcpif!$%wLcBqR@}UZ9A%Pw^Y&1d>FB*^-L5qo2G4uG{3B<Et)wCWz5jtUxfhD?dT~x62qHZqh^cMHCeTaP$E5H;2zQNH{pE<H$!yh3(FpZTQD7Ovy!uim}K&QI3N(y{6LQeeRm|Wl_g*RomF+x&<tJfCFbV~WDluSvk_yKVbaVX#)z&pj%h$7!Qg)9@$)xiie?Jy$O>uYHn(HGR-b>#wW>;Z2lFtwZi80WtU$ACU%$xOUPd5FpVl<ryHx$<sdU`FZfmc*3?mV^?$QfS<RY@4nB=~#n7NCkVGmC+u%UuAi>sfT+Q-?ps~(hm_<Cp;{!t`6;vV>uP}vb7Mj!Umb*Kr}H^<e;)_tYma4%`?c*>t73X-8A07dWU4X@&X?S?5+2+K_msh@uvJt9TxXuaoa+lByLh<wLDgPq5Jd(*#9tnLID0B6A67X^R9;{TY!K&3Cc?o**MMc^DAix`FpKuk=#{qyc)?3Ok|{rcJ<~wglx2Nx=0uhzA2|UFHM9kepj8Jtbd9gJJMaER2=^z4p4qr-Z$f{Z3z&H09r1k%@54RfHGa0kgg~zCX^;btugw^jB6*<N(8nFo^xLOP7Bd)$5enM*O?`<+?s&57{(#?IYM9%4f%Uq6<5owQvnLkop^zlub<@EfskE+MqUbSCPljb8Bc#+U<6o2VZIf;F@>#b4&v3GUu2Dy2QlSvZydv$HHJ;2_GT|ekyKBt_goG9#0SFn7{GU!D*Z3y8111~^iJT;Jyns_q9DaYJ|#h;@~G(DJ=TM{4d734lrW)b7opl2;c)E##KI*&6GhFBP_0nl3~IcL=LOj)$_?NO??jD;ncMlYBB2)-KBnr*p*i-@$1hMXW|^_`6R!PWCWQ1YBuSBP{&&3%Pc9C8>c2RJS^qxxhc;QRx=s-9B+&z&NASibq9aTCcOprNWy9GW8IPmaa-9vG!56)9sK6F*ohW#-3k!-VIaC54gbfQ5qb?bN%XC}#nCN?2R8?q*BaS0*c0@9Fq@F@flgecEqUPZjBm7*OoGaYU-_pc*_GfuaYQ41VKvQ`)@N{R;WMU1|g%^p|sSDs|Xk3d~(bx66?xSVQhEE_ARVI7l)QX~E2;{A?QoUw~m1AIJ)Q^Vg<9LaH{{IfEjg^@X?>d|LYV2*BI*$EaF18bu0+`_a>>1;5svm5)v%gFE9ntu<)XRk_R9fLxu|Ol>94Y4!znXX^=WGY4q4<pebov(k8f;@I0K@1Q>Hn;lkJu?3k+k>jfQ-#v9iAElEP?=9e?$%wu%(a#z;YO-vMDLkZsIMwFb4+S0N()G0I^OCK^(#pL4X5_hEoNzQ;JKLaVx$F6MyiH`9m_zCo_+W%%|Z5GDt?GoZ9oLrJrk%99<J8w<Qw_c_$PF=i=&IK&$N2?&fE3sPIwzlI#glC*u-gDC81^G2$62W)MN`HtXW=Xqgr|I&F$IC=vS{QHANnASfs2OMDRS+r(}Co|TmoKegx^lFUSfo{0iQaSbH8fT^=s9*!Y#U!vnfxWr~P9A2$y+Df>*(;?>+EA(n7rUW<%1t16RJoU%h=7xNb(@zY4&FHHkp7}DWJh6{rH5|a4&H|ee_8KFJj5!_}s%F~7hQq^vq2XYW_&e_87#lj42S+m!qRBIf!OR?<FZ3%Ho|X(AK=Vd4G=Ro8$igs;2-Ofx6@v&fP3$8Yz7a!w`w=1{or{xN604;@L<iwf{rDy#QAp)GW}cyfrUZv}upW|iZ=e|}6%j}Xc1WEFzsM>cN?eWZ6<IhDA~O*r?#WsoIKxYPurqq35-qx&pTyj&_%*wP)<1+9ED{UzGCZ35RU11|u4m=phPrq@p&kjm6qb;6QN!EN;An!3c;d<w{wdj5QYjLxI810HsS`4z!h3&d*XuXQTU6LZN{^2)g~DLu6&zmD5$~Jvo0SPx5V`4m@twIX=EFoJ9tLvu>7u7YI3zSC&SKo8K_cs~FrH_aycqFbnj2fr$~=gIh3oj>ZRXk$0%2yWRQvpU#7|LYglxzu!e=OPDX|2_5o3|W=lTobKH|+b`9jfy7iKtmV8`YjQRjxq?4qZ;-Y#L%o^)JkP}COEF$OnWS4i2Q*;7bDPDTh`)4fqmC5#-WVptfRP!#`X6529D>JuO2sHdQ$oqjy*Nm?cp0T8+;WO5<_6GDT41~3>|MQT<tv?ILNOrl-`C)8XgkBW!w6QP4Bgc|sa?atVse=fDdnSCOZ{*0gorHTmVg`uFZ7GW{6u_bI$$S~}Y(5R--j-D{IBDG3=$~txjZkomkl+bK(gUOd};;BbO*0Q~{GBfF=n&8lam?Cp+7)Bn;#3Xb^Kn9Xi8e$tq=pP?RGF=!1XL|M<Jql)b`QmUl^*kZJ<`P1)`k@vkdt8r<6GKaI^ow;>ASJ@+GlHl6Y!7Z!|EC*sHvb?2Ph75;X5g8Kh*%JAwZ8`S2zoZ_R66Ygh61b;hNHQDlZ6Q&Knx;8K|vhInwq2s#tO+HQdB1x3vGWLSN-kV8vMq6-jH?f^9t8W*j_NQyB;2o)Rs)pK$D5YK1<xeq9E4SxQ+G}Kq#iqxspZRx0&4$>lh0^HVWc)KY9444BChH0|&yWE;2ok->FP@<QZGVVwrY`5(qt`RxnbNitCu+L~|=yQJYlizm6#Q7%{ZMuQ(KO!e&{OoYAGkN9S({B^NPkUHy&XaL||~Y8DX6;7qgdJ-)0eOqlJU373QRS@|Ck{ECP}G`=zdr~g3z+6Ej8MM;M@Tty8);HAsh(rT<y@dW80pWW&p#t1D+dEVOTbXtmenAY?_4kN*8N`2(WXc1cgr9pNt4m%ui@w$-@TUY01magwcMF~pX`D$%k?A2~SzG$6{ow*JjB``VY{0OP=(?|e`KSSqsLU4lQT^@ajP}BZ;Srpw+%433>C<^S~q>hbZp4J2@nly*TI%q)d!W}iT{=DfMFlLO;KQP_US(IldxCjFT-EaeJtCDG!1_~0xufo?T4hrg)9K@T2($few)>V+X%`J`W2?=pvyxtep=;RlFAY^t#lhr8Om!d^vd9=0ONh_j6MtYQROHNPBF{yn_*II`^Q`Lxb{H3Gm9<~bDHJ`ndCUv}Id>n`+kGywFT_v0`{Ayljx}E<ktbDH^c@(VE$#e4zhIkzIH@&)VL*)8=vZSm6<0xsO<s>K9O-Y7)(x9-*L<hU;z3Bxf!O{`j=s&r?O#Hp=U8P-1B%(TqWaM5im8}r@ji6QkGY<A9D@^Xx^;dl*m0tp=hvY{NtROSbR8Iw<gC*-Q)Cl<wG~&i_pEDuC`2Ep#?E7?`q%-&VXLAHt0~_uUN_NQ)XhH+KI1ht9@G4WGF#Iebk7LF0D7#<CgR5%TXGi~`uv)6$5etb;4gIom(fytMZwm;eqiUNX;q7{TU41}tGY;m3LlL`_c?8K32RRsuKTH!Jj@@RJWReX>8E}`0l+=|`np};<AsdaQvMMrwO~96->`!V;lSUg(Ll=T{2(}p|Z1H&rDm=P(RRyyPKH7JypxB=d1uPxZ;Zj(?S63)BBZjKasx$UsXrN<ez|Xk9g=$zm0C)xtOn&10A#T|a%>4=-Lp}w~cKOg4jKoz(ZZJ>QXkc-w95oSX_E}vuH@AM?Apzn6OC#VT0qY|NKOVTf;&csm?$p<KYCN87t`>lsAJX|8&YEYAzZtsB+$cUf00U@t(m>iF+B%2ltP~4bM2DdU7<OYbztEcPF@Uu4K!bpvO?kFw=8(03=%L~LHR6ndSH(dR4BLw-B#k>Izp<zn_q?9q$D>e`GL5#WKdii>!;nz16I>g86Uuy}ZbJ63{T8|6SgfFZMgsdwQ$&{}GZY{Vf1H#ASu2=sjIT0C*Xj04`9L$h0r*ge*ZLJjL!{cdrRFU%b|c7P16Oq>wcicdVFNHT(F=cL#q$Kcl1K(QJD#y+w_Ra@;qQDRDrKr_8KD*r&G(vP)s;k70R&@f4ues)*s`F-t$uTQ)di<Sub<89HY%_(@Omm9|2Hodk8es0=RN4J*l&g|W-(#;K?p}NtSI~yLWG>S?-(><ghuD^>kKJ|;}|0v2&huILwzBohaYo(!XY4&T#TJVv;33*T9D2j$^K#zBTxRR;>Zcg-qEP5tz5Tt@L8C})(_KNAw{1_7`wLG^YJ}ErF6OOv4l*LgdE%_ZbU->`Tuu5WAytS$Z92*g?`k>=9NSoGR1MNN&mD2h3>-FB4i(n%>#c;L?Or)ENp@_4ggZb37m1DIvRMO9{#c_W*vLWR@wY8_z(b2pkAxjUXgf}1u0!glO8n~>On~>RNMAB5KYt$ZSYA(Apl09aCLUZ1oN=aB#5X!XeLFQci#_+bsd#NdWeAqBV%*8{=<%6pn#&Z<3nb$!4UuAQT#}kS4+UwY95Ny9-I6(uZND$eO3b`PlaxDzw3Xs%!X_ZavS0uHY4}dc`X7}>YLGD34M41#)vj~QXBy_FPiYy7?RH%2I6pfe^n#`qj-A18OQ-uFE2#2Gu!x_WLRhP(6kFGUx^%`g)4LkYLa#YuBZk?uR=wW`(#9-!T<J1Ai$WJCllNEZ2<BEDoYa|R|64`l^4oaAjsk4=vcd_zH@1M)w+SSdR<UDG@H9W%S04F2vee2L7AIlx}9rXyf;1KlrGM)gqq<QG&>x8)Yo#Dch9qL20hZEIoS2{HWUj+zou942^_WqdDK1a%3n;pGoFZ>$B(B+-v$`DR4;$FNEqmOZ($~O=l8&3;_8VpgEwf;IwPP`ut_z}5w#zQstyo4->X`&^(1r2{V_uy00;`?mdt8}(=?;!MvaJ5WkX)=OchCiXT)K$A5Sdkqx{?27`EnBn(sLn7^MG<1O2eXw;jw^`bSDZTYt0V@KxXcey+}p!Ko1#N#b?a!(3p$k|QuALD{W1<dd$aysz&vis=FpS7=Rsbj*mGn)h63c^N<-Hg&jRRE#`?c&WrjGuVNg%NzIebe~BRWpYQK;OSoXcoc7A^wRyFs@g-sjq1V#n>meLxrA=50;=LyTXpAN5$;ia1?mS|I=mmgGNM4Bk`yo*8KP&MeLAOy;kMfp_8xYu&Eae4^%TtY^c4lg$&IF<`-1i>*UvB@;>+Su`BjekQCZCOtI;`rJ|i_0k$5dM^fdx50^3xiH)cEn6pZWZ*c0-73Mvor7e*N*K(3s}mHt?B)Mf~RHf$xwpeSL)-K9fdydAD0;m(4B)O&x_m)tD~?C!ZOKZ1tfaF;9JbwpvPshs{VFET;lh}PVXgUzWKV}@oP^)+HjzLPyLw@cJwrjTmM0Rh%+qc#X?et>ZDpb79rhgClqvxG5>A6z=@PrhFe&kEzy=PFwXezXEVwbAP5-Y6>KTp*yB#^kdBNK5CbjsBH<V4oGnT%`9hAAnZf1A;TRg^|8WD%4Eu2^wI^O*>++QRLbcOS99=DE~U|91UpCN%>E47kQeg4>3pJ^5uk=BMFscl{-Y~dw<J9ofm#@J~z1Y$!&R!)ct%apm9V50Dz&oGQHLC>ND%d3(!be|3k>rLN#`Iqf%9!g3XNs`s~OlG<9a^d*;RGxP%0EwYmwHaNVH>tJXVKxQdC|U1OGRY0v-9DbA=LAQNddL~{6-l{5*e%`7A@9y5-$dzMi~EUf7}ZH<W8ksd(mHLtR9;x$NB8-gR!fC;iEp}kCdBmH)Rvud{^4`!l>$3`VI_vGhw%(6!ppQ5Z0_`d;r?|eV|vb3D4LzTw~7}HJG%O<+-e1oAmN79(u4`vGQO9m#Bh~W>#r_VKLie`#xA;2Y3Y~Ig0O*khqmBAXz=)Hvw2dwwQK2-wFS%{ftpTK*+Lcu?w!y)}NE<r`CUThGr9X?y)P=C{)#CG(BqG6G(9Tc%>J1sc5K$f_m$K*=^I1;P5uPPevVs}fR48C3ej;+xIx=I3E)3oRPXxNx<Bglt1Jh`i{gmlQK^MXI$%x>KA%OAA@j)a2J?`^h=wYE@^U(Wm$pa5F9xE_ZMtkwb+yoOnyg`E4EkM!l}KKRPqd9U08bnMJ>&ov}5!t6;kg5>Xekb1>;M}fBiwMX)5)ZhU1U{*SNUgJkKEFTXFw^df@Rb{f-fS_lEoLaC7lqVZlr|K(}Q{Jz#m;S7NLm2DbWNi;@A8U_Ax`~r0tHoVFGSg4@K$!($I6py{%%-a#ki*xLsQGXt*2J0}6&7X?6<>h;{ykZvb+(_b<_hfb9-|ieUL_Xj=35KkLo6;r<u3w-8+smsebh7uhq>~}nhj%Z*7zXo<NJqdVx=zh4bbbnZDzy1;6LZ~BPjNFP55j6HFco71rA`1Uyst22`pFWKXCW4pEzqo9G^g@ia^`P{FhuK&}T|y5)mpDvPdFB>))Xte`Q6yWP9#iJ`u`rwCh%Ui|$@@3>JcITw+$bJAi%N)QjDq&J0gsXLg->SnKkIA-5J&`Cz-G*bHcj?U&atly47ob<NIN>m)D4w6amktFibg7RUlnY|Vg!z+*Yo*=krL_UIOz>rw}|Dw<}EIA6`0)g>_vw(CP34}jtnYQlimJUf)Ebum`|X0S0dZc^wkysl-)n>83fFe3XMOPSlN_dkp<+FL$fy2Z>|*czcsQ_ciS?x=3y5R(yz^cL<BZm+`>ROuutsMLbUdHn7U7Eal&AYERmC2hiI=^t`s#R3<n9GnBXBV{v0;7*394e<7FpSd7`G?S!0;&{hs6JHC}<y%{awuT~54Nt0?p@bhdMe|bysN%doPGt9{osutiBBZI1`oIkHA&l?>?*bnKIRo$Qx#q=jQor!n{xyHiAsim!L#A?_bK}^XeAxXGs=SqM|J^Y&Y;amsqGZ^y@bzP0_a0w+`0pNUY<*ci_g$y4GP>3c`qRKb;FcFu4G$JHJVa1H1;WDw$j@jpXPe$L3Rp%WWK;RwbAVjnW=5s15Y?5oBAYw&s<(FEuls_B(m`e?-+SITzIV|fx_=6b4GL9$X^QYgmcg+F-TTPz(Vw&HzxN<(&*E66kG;G%<MDq(=7;XlzeR=&`x6^F=#aZ*zkY5XKezns%leu({kEU|bvPp)Xfzs4RP9G6I}sWGZE?nC-?Kyu#)1ZyHVSD-li;`nXHmF7nwxzv3e!?P7TLuJAG+84IL7z>bK-8YbU5bxrCB7!82cs7RM6}8vfsn!56M*V89w;#+<NV65EOTFZff6)%_DS$c(B{+Hd(}lvWNx}5s*H6w=ehjLD%sgSDbH<0zf{CV;xVMPxR$E=X;OrLoFQdY<54U^N6?&tu)lkFf}UY)Hp<TcZxha`{oK`yN=DUp=;g#B{%N==KdN41OSlNoNHW?xv4vgV*5MaenhCnRu-0st@ILIdeRI@FCR71U}`c`m+zVMk5PAa!Ri{vGiTTPTxvURtf$RVxNg?ccTBs@u_e;R`}#JEvw;|9BXvYs&6M|(4aPzwv1E{omA1XkDGcLW<mS@tbNkQV_iqJ@0fB*mQPJDGQHdu|1;p70zn>H?a1FkXE&%}#NMtBqb5g>EwDw+uEjrmTN>~Zdr-Fi-s6=RZSpg%3q~OG>IErN>**1qmAls^rhr|b&RaFH<0T2t{N!R3a?C`N{lAZgz`v;-Fg#O;;KiT@9V{_h-qw{C!61I-gJt^DUxo-C|HtFD#{QfS&{s!IqhWzV}^528b#pj&2eCJQTY=5$ybMnP@-~OaK2pyCk-FvQ`y9mEujIXsj38j03{QRLi<hdwYx7PgHzvuWK!k6$l{_7ZF^qf_VM6)KGj3l!xEWcT4w#sBSq8i)DtOj%TM6poGEJdQ#rrM3fr>Dm^$>zhmAI30!mO=vhP&*q)EVG{waz;3ah%SQM33KdF6Dp%Z#$%Fab)HKqmgmAX<7#GLuCd4NL44qk9k9c*U-YsfJfV7m9uSPhX0wR`pc*-z3xQM>U_9iECcVGv7+VcGm!@bww|+VM4NB687^k+aK@6>hfy8ljgn?vYEGSbnX9bCmMh<n52n%t5U_e<q9m=v98WXY=IVP>^J~((%P9*uX)G^7k<wVLfb8avOtFXR$vvcEuI#WQ@N}_U6!T@>zNc2F!Lj?t>9P9-c8dSKp8hJig2Na5Cpa9nCbUKet2bvHK8e!_&rYxpXjFN~Ti^s*qs;auJF6_c6s}yQh_#|L2)?wpV)ZicyVE_;fOKk;{<CtT@gM)8?kQDPfd%VXgF_eW9O{jak!#f%!kBNhV1T;uQnFq6;8MNC%beBIBb0wy>ueWCI8RUUR&$$M<W%E|o>s-V4){#Y2Az{%D*`XA59+~!-Sp`uQJR5k&)6tn8?@(63+ghQ`S;3qGXd8@@kf8G&{Eks&e}jtg_KyGmoLd<;zLUJpedA-;UTgi$J@~wR?2gg7bSGoG<R)Q1k1ic-?zP8|{iBQT{o`JfDbhLjeczm2AHKtn&(WKEobPt6r3DcP1c2Sk&!2N|u}SZTz{u8HJ7%u=wu?|<6=_BV4*K(BXUM(oyUBKj&^rPJ={&k~x5zGGyC<7llgtsq*X~96r2F{a64?9W?ae*N<a@Bmx1WuE*jkg#Ctv`9IOi}jb7Uu9bdW&V2>%G1eJX6i+51D->RzRtj#gC#TO5;))L|JNZPpaah&TqNjEVRD9osA1_x$|w-VMbF2jWDj7xZb3o$o%lPcFMZ_}-i9;_gtLjYnsLDZ|D#o>x|fq-h|b`kHp(uTj}?vGgM9cz1^vrf3_wzvgT&E|w!<EY5P1EU;A}YbjDy?RIB(*Uw#a&dTRF6L%I*j+32A&)YpewMdbjw>!rl(dzY(P7+zK*{8p?z9$>mN?t`44o7#JT-nom3v1Wpky|QyFw0eLe!+49=>^3Y1~cD8DffD+CY7X`7R*wxDT+qN)><^K_Ep`dEad7^`2i)(-<$BSNSdIR=>OxVPNJ6Veo>j_B)TGtj&-|zE@{$6XYCU=BcU>n_Gfan^|GZ&oktR_ez`3}*BhIJd+J5S_ZIv2swUpVP5!HFeiD||`j;GHmaA!7#-O{F%J4*_?9CIXS{RvCWiT)o)a~nCy&Zd!Hojf0(zr`Gn;MTMO}q6db9~c6AI~yF2_rIbXt*>rs+~xUty#VGbE=r#Qnac~k;=_VLt|2x%gkWG0=EWCD-okyqD;h!h|rAfopW_BZ=0H{-9Xy$Fl@=2crKUk%_dsw*_c?|H29}#pbs;{$z<7c`C*tF8xtK7dv~y%`MJ;RKyp<Wi-Sk0@B~Cc<lfw{Ow6fkTZd8!%T`H-3CDu7993ptk7se%CvM-(Qq*F3wwgNAbJ>pnJ{E1Hjc(?Il!3p=%+Ro`T6nUQv%&zJ3<`>e=kl4W4B3|ix-}`(CeF8KP4W?EZz(0=w%SCZSsaF$BGCrJER2O`-j-z2Z%ZRZER$xE6rG`Tf7QK=>7ZB&;`!l9qnQ*%X_VbX4~e48sVfFi-gkaJ)$BL9`O@gENktY6W3h9Zrbo1@RiVvWQSB6Y))Fx-8%?Y0YgJbx7p+h#8-4PK_IR2zafekpl?Z5RG?KYQv}bl_PVVf)FhM6w*wrcegf&sEX=x-HG+N73sZ2T>EE!}#fr12yRvLWMXgF5mzd;QRBpNzQ8>3;DsY!wb8BpL|32VV;KNuw6Cf=Ooq2R0zMWoSi<c(7lO{&UM(aV&nxSto*iibk+&hk_`6=`{PbsEOn3Y(!N6UTx=qge_~CIeL{6-fo1Rb?_k@$gWr<vww>zA6e`NkMU_XzEiCaYUb_iPE6Z&{&IxL}M+s@}Mw_IcKDR5x0)D_^fgys<AXO8qArd$D^9qRaK!mtHNMhsOC-(AZ#QM8erJwH-P{F!sStMwUwQe-JZN9?84D3W~w}%tumTP6OhTlU@X=F&yEBefe@5{Jr)Cx$BJNfAPzk~$Ur0k<QT?(;N(Mu_z`S?1A6XcgM$Snwszp~;I;RLhj0&I2RbSjRmFqDcMlliIrwuRDa%7^@V)rppfx}P7_Z}l`vXCSM&;qV!6BN24lg!H2+zP<DP=>14;%*4a5&2n;XT<w<A=xpfLj9?B6{QoW(vIMz+vz}2p)g|j0sKv;R-z5_QUr00A!^@+CT8%z`}0}L^pw!*!jflHq%)cYECj8N%zW#BnKyU%?^T4mb;Y2?6WCV92-pY&}b^%NJN3OnbceoyCcfnyfK(K(G>OrN;WZ(=EPiNZcR+j*2Icvv<_k-6{G00rL416F^H`gMCG2%XPsCCw2V_hwZTF(OuNR`OV+GX2n55#A|klLNK9YA#<UuI@JTm;_t^gK`<etk6u1C`=BHAruu8QX6_?%Z;P6Zd3a8b5X{ir&iDrgqGnsjTC=in@6d9qjdr=5LAZ%+8_KL;epOenneM1|0ckWw<g#dLP{y%=lP~L1!Tuq8m)kCc#!yl0H2g73qrG3q36u|*9KTZ@t0lM(bk+!H`dUUPsj)DfMLI%r$ga8a6fCC8Np$maTvu$iVYYuz)d*@c=Z&c*Z%s`oUh$U+0+P?S3>~5ld;s~lBQStSd#eXp9^B$R$?7{Zu|Mu>^Cr<imvyPesLNl9OzfT(bA;l{1C7sWlkI2fHp=8~@h2PpWrn5ngyQz1HI1V-N*K>EfDP$O$(XvL$k%W6p4n^NY2B@c-F2gBc6B!W$zOBk<*+Gi5U;#$7DHB5<N@b_Xj<x1k`~Ng7HFBbPO!FM;rwqA8apIJVE|-gDwqK96WUxqVCfc!H7)_C2P<pvdZS7)7^es|P2eg$+<$X?;GQ+uH$$U1N`U`zLvtv6hb85CHm&=7>@mLWAX-$-hEYAhX*mw(zNyow6aBFiDG0dZJcsv^m(zVs>T$rZ2<Z?msT#z~wdWOd?N1wcjdZZ=kWK3O1lDsGXXlg2;6lF7MLKhd%#nc$lk0@qBJr&8!Ux{>eY&@@29$J}GA{!G$5=PlzH=(=AaA{kn?wcfvCNC!%s5z)KS6aFgpa=r<Pyiqvkck5Vc{mzOLLklKebj-6)D4ZrNhGC!Km|k;4I#paBL)}%fB_(2003Df%V0RyOEy&=J9O;aOOpuyJdMV9qSz`M<P;XWn{EPt8b379LBX6}!q(txWhGhoZ4+Qj2<@y%akUX5zNqsw;TfBSz5BMOc^Wz{iL|;WayrO9!&f=kQ~n_`szrWQC_;1MG{*WX(<<Oom`~GClM2Jw41SYs1L3)D2f*0<?R^c%i>(60k%f2;vD*bN_O(Wq2-8HtWbmuG232~blh}@#%?xJwKR73Wc<HAnpnXEI!7jpnVNwK-M?aG*e3qDWVnRp7Z1sp@LJJnyxG(2PqA&)Fj4BT$8@kxs6yts=3@~9dBC?X`TkS0?W`@t|MwA)?p6*dc3rzIoG?6G%O~`YCY_-8edSAKa{Tw*Xo41t=x~P2Yz~EC*m-Ezhlp?ATj>}vHB8^?WkisQ2c>fq#B8A~rm{g`5UdPxtS)H3wh;%X=jCqS6j{k9!bh?0fKOFJ7T)xvNLF<JcAq{&|v$#*wclOWV=z#iy?!383^!t<c`wtqR3!JQL?&a7M$WBjN^d`F;M|(dse-$9-*|hH%+O;tJC~g-LcG}V8q9I45GN4i@FqfZ+4yV6DZ(b{L{AHgJx$JhU@y=j8Y7Q~3SkI(uC$x6f;C%N#2jLj<*Uy27CA7BF<`Rfc7{%U@a|4!Lxp_yK#q7Hz>K%wxX^{=@^D+AXyU1>~3vLitmg@g{p>+6t<tlseD5lK{W4II#;j|4u-2|R)0dV)jqGaP%k{I$EX0vgm+#?6{#}!YA2PnA94XbG*&+-0qj!;0<AZ&G)+yrjz9~&LtOURHpB3o^N!@BZNB9@-t9o@ezSmfMs(+Xw_K1CK#2$%A+97w!*5;dcd(hPk)V5l=~awI?75SJ-vX0<)#(lrO!OlRAwh?g2jNg6cXTFB$dHSjCyIP|=)c+U<e*@7$zzSMgYLe2>=T~LsR4h+M3)|KQv;M)J>TJtL$Ey+Li7G^~p*(+ezQN;3?Yv`^2)q8QjSwNT1%m^ODXPhhSgCLzO?zyY6vxJg^CR6rt&GQkj8FO;CY<}Op8!GlZd*6@V4T~HvFP6gI8~I8Yu9t5?dA)QgLsx0E;th)=RV}RyT(sA)aKPM5`v#m&Y|L{M-6e(&FTUlHG#}IYK<JVi<7h(O-RmE>g1pIy_El7^kDQiJRcvd~<mte$j666W$M`da_=-`3-O(HM8zd^kQ`p6@6FKX4Vw5P(NizooTo`73%tN+-nq<t6f@41*=sgF-jRmjL@|42WsW`0xY)g^L;skGD2OtR)PS291s)<*^>eIz;B+r*>@8Q6FN0j(Yr%S&&pL4SoS;1*?IO@}u``{FtF6j)zQ|$A%@GAUw44gvCq62_w!Mh$&sUNkXb~K3m{uD-ovldJ_4195iRWeY*95iGl?qw7xh>?O#DQO&R(7BfWD<12J@bWF=D<t1EoDq#0J+2eHQlxFJKn(oE3N_RWUF)Zk(WJqH{bOF{02$V1Z#4qIwy0lbP$VU+p)#Gjs&Iqd6#>%0Nc174cLs1b?n3IXZ9etKw0qH>y$}?LOWVY=4Y4qEG;uv4p<iL)3OmgGKk3T{rOkAqvIl!nJxz)Y#Yo|uJ7SiPrOO47{Ei7JZEJU_WnY?1qU^IuXL+Y=C`xAeBL~!NRnNkQ`AbaNdSF+WcK`D$AZo6~yY!*PCf~go@ZsQv>aG^b?(@W}OE|`NBI!xl?K#~g;wev%w9jXhLR!ekf|P?mDKEUbTqYQ_Cxm$!VE7yu77jsd)b_M?-HA36mSgV-8hV8)47#)E_wDfP8{NPsLU+teYzCm!{`&~yr_M@(ilu1>xd7^xgJz&rHHZFM?W|!uEI>x8{4aH)a&v*hRydwoZ~kNG1sIJ)2azBP6&0S<Wc^tb4ZbTyZ0L<4Seth!mUU4)C?p!BmIH^fIB9%Mkjr3aqP{h_5PW&aMqEiq4$qQL3ZRF+iy_EJl}&kN1-pm~4=*gvZ&6Wwm=GoNUqEzN&#y8;Ij#-;SHV?Z4`5T6A_94JX~l-GPwL3iCtw0g<6o5!vFpAmE(oAzy;7qJYZk!6%PB{OZ85LrCDwol%e&j0*75x4*nTRyT|5&OHnHPYcyI-=z;3#H-OzIZi}HpzCw;GYe3kTkCu7_`0H3-zj+j#f>O&+`6gw)4_W@0~k66%y4<aT;5P+6N<_)SEm5e}G1`%Dv>|Fpo&~aN;n0T(W`e0OaG~glA!=8p-@A9lx2|?4==@JEdwCsdd8ZAaUk-TqK>of&<UR6uvKaTCAODI31NIyUU*oGzMH$%sIvq$D!%rnixKm8%mbN76vC9%X#;kbfvM9YdCm$~20B{K(8N20Eh*18SFX*siOqI;z$_-zOoTGjgSY%N(|9mlL_=0DXL0Dl;7!`TrvqH;Yy#jt%H2K_-tbwb*uz^cCkuh8k@+%d!!JqN<W{h+EDo@2kRg$7EhflaejEE=qpb-A(;83Z)>=x_X@<TvFK4WAWmo6g~Y&h<<Wx2qQ;Qg<#EUZ5oeyBhcAU(`!fU>X_5jVBaq@cZ~1dt*X{^aevDc!?nD`|jJCKnmY$@O=N9^K5UWj=0%wUcvO@LUp`Gg#Ji-PMm|f!0iaHulu2>^l<6O2{z7@?DLvDXi44jd3`-950p)w%k>l2Q3EFDfnJ0S|ID|=opI+}q~LZOTHUAvYY+rI0LZKIn@g{?XdiJG62#2iw-DY+7?D;YE2irOFEQmA)nAlBb-VfCu~At+zOZC!gdc|hQY^v6|56TTBBGpy7PR7H0A^L2du)NA^`#t-Lvl~M=6XZx2qj`_?V?glmh{sMvs;Q8naWk+&JNh^4(j{y%taQINiL99a-(;6W7t6`s5!@?Md%XV`U?=e3_HRVKt`jMwGFTYczL3V<b08Z|36s`m0bxZ!)&9;*DG6f5KcnK35pM-vE}iu&YjS_V;(}ZpXFY{?yD371%6rGr9j%IVS4|FR*)G9l$GIO*&P~Wl~-^&d6XNWn@&u+Uf`?_omRthW-KxCM-pctUVE!l>DgerM1f3`Fu##KT&kyM(nwArW0|EB=6-L_Q))ddr>^lVaLuJk6OPVZESBUI%>O>NA%hRhd96CPtdP2l<4Pc5>M~2{Uzx4%{aO0;W;k4NbQ3he8q{QTgFVYGgMeu0u%>+HbhT3SRJK))?pI(((pf&MOJ{Ts13jFLUPUU(t(~>`K7ZlZ7F^k&=KpSJzOjYnDcD8(0~hgJYTVDy@OGk^H_{mWw-JG47>0zL1)@nnu5)5%V~Q_6lu$41Z#6oLHaGx6yyoFb=MWyxx&A2SzN;LyoP^fM4X;Gz#rAW|5<_6y*s!d1FW#5UI#_tneB7#Grw>|XgAAe_p5JdHb0{)Oa%!lV089w#!bO|{iPb@+NMg&?M$9FO@02U?=?+R+k(R<%db#~QZ2BJYu=pom`&lKQS5W<jM*B54pJ;4>I&8;FmK^f%=Cmb5`Ybj!TeeU#E;Gv$gseoprhoaKs5;)E%1qEfGP7RmnA-@IvvaMN4*oE6n|8xgvxcWSmCJT-9e_Q1L80w7z(~+NmqH_!B+omtTTM@9ay5~AjQCPsW<ZsP!QSg=3}uO@=SY^7qWs}qvTp%P_yrNP1E-$O$?&c^i0spuxxgfmHzxi?qEjzGRbL{yL>dNeR=<#{95vLNrBKuGJGeZ#-24gm)wMmqUdC$~k&9+hSj-h}p+tE5;5zt-#<d7nEhikmXbdYerf8<GBie$>;`tjO``TXx4e3@JO=z?tw<&jX^}ttU3+{t#c%C(vFUd?jADO$RM)9N%13FQFCb4rrO$zXmAqk3wip}fb$Gi$o_-~1hBlx&Rbj)dV`8$hd$(L+K^pa`3Mb+s!CiDaUeL8`D0P?Dt54Oj_i-9C<1!0Tnb7wMnQc<0~1TF{;&hmUhXvZ=>LXRHBLk%oHYDzPid8ALIbrT=Ov*|141J5sjiCL0>6zH514wACcr-c<DT$@Tq4H7T&n~`v**v4^1YCv5KV4IU!^Axt;O_kE1)17;9hE~D^HM&)Mo+Q=6#r*reR4BLH2^a;jWk+~uVS4A@2-OAAVCQlOd5G4YDziioA-AyYbf;#G))2_*Prr3knSP@VQt_LtaSG-`6`~^$Zy9{N^B-!laQob*kP>FwLf!@VKT}(ZruByXCHPQLd6t5Jzi6C10J~z*8eFekjX@?|Vyxj#$sqdM?J{^_4a9kB0DjgxyTx`*O#s_mAmIARzP!Z-5)cikSaWv}G=YSaAGEtonR==)=0b}fIvf=HsJJi~?G_CnnSKvCQcG~p4BPq1CpsV#cGGw{ih5W#ljdK!HD&w5OpsYT`7LO;z|HIm?L{p`XNKtM##+0aW>7=69?NpaK1?-zIN2I-Kb+(_BS_6!ZA9;dAc0#WaT%6r9{MzJV%*rfugnOA2gEV03ktka?jewBp#d?a6<I<C$LgBkKdVQ3ACZoeJQed&?-B8gM!8&-Mt7)Op3f9gh6alcr8JBZAUKU`=-WgI;XSnUbCCRZ(a9o7T$EWf5f%lkn;q6c=&<3i&7uh`8@R<ILD#`U%aH{Y;~D%96gaq(<)e7r{Mgw>NapM4H^(GVRSatB(&w81A(m8aoGy~h%_QC2IBu82c9t@bNjY`b(ZVk08T##7$Lol9mlJc{QS1*-?gbHBr1&41-e_jcx&^D;c`$-4hJXR&LK@`@X|83%>a>l(@M+ArSbZsy+3sa?apZTQ>=n>>!fW@Y6^5AhS&`suBNA=&HL-aWPh*nc5HJA0K2OZSfg?yZ#@>GR_XXU4W$^5<bqI1O<XeVXDO*4}@OPMCl*h-$dHe{{%ST+?4Y8?I1+wib{v2}#)su(+r|ai8bhyMg^fG%iPb{9NW3tK}U<G5C_j|BPZ;&%La#~x|bvKA*>DO#q(4}{WDkW5`{8Zi?&=~U-L+h@qI|W0&E3rMsOdX*S2gPWphC_5N&m_K6WCY-<Kn;t=^%o%vZsdAjlx)E&n&#)y0-NCYwY7X~b?VrdxPudda*?q+&O5KVRPptF?ERabieMldG4}85;tk}%<2{2=0t6IzP>WvG^v|G0KYCS%5YdgyLD4Kx465tf9dTj^%n`*DdBOtcOE2Luum~c9a}URNKvf@o3{REceQaLNk-m$i!=J+pW<P#eB4NFam#RN?owedX6;cc!?dWuQF#wKe2*A{qZK$O25dqUSK}9*~L-A9p9hw%sF~@px!gTfAib5!PyJX$S<`}%Sgi!|{2KNEvVDvZWdC}sX6~~N4jp0O{n*ya593s(|dK~Z9+si%Uq1FzpOqRN@gWp~@ew}s?1~l#zm!j`#4G6@Dbh(RO6{0Ft(%d|50^4h{9gG)Th1FT);V-=l9tHVISLsn;TS6<h1!v?bNOE%xUXx7aEt#jbf+u?i3SVgrq70o;ihAF;M|2Su$tEXcI&y_)Xn%_#?bV$m!pi$=be7Nbb7~d$I;q(Vl69>hh(uq!D98yojj>2Tn7#%=>?zo?)>SFwPCB3lOr%GcC7@1)-`y@ukz&+&wlMEK>Ix67vDDVF<b>Q>-kqtmdr-Ls2D;i>q&aWpL$Uj;YIgLFS+QxGrD}Fe0*aHr6%kNA96NRRh+q>(d>;FZt=gcUX(N+GVOL^g%_Ri`6Z8*!X}Eb2a%;H}+N$HcQ!1ch9WCib8%nMatnQg6LU4a1`{;z08b2w*$8CcLWJ#{Gx5IfQseEk$Qy@kTYIjSpyGCXHnANmgO!A5a1kflfgTX?@aHpUp6U#RPiM$ytlrf5%f0X`WzKh{sX{bvx46Z`Gk%UM!p;jn)U(ou@il|W#As<xX-)erbWasLS3Dj`R*x|_NsOa9hV9M`?e;09js1lkyxFP8<tkxC1lI-n#KB78h(SiJz2DynFjRY#qWp~xmU{g#ZwTN;-k#eEtBYU><Qw*Nu^-SopKQ2gBe|wz&79co#Szq5qUC!|^LxVWi13=P)w9d|1Km89D6}`N1;cv42z&L>7POqWjHcalcZI(<%e}ZPhlQg{VeT<X}o?vg|YCjw@%8CNawlP4>vTYmO{^m40!j>p{$exvCYsZ5CbEhEDtsOsDY0mp!0k8;ENpHZv1a(qsdoUjM%9PErNIj$Ai<Q`!3)a&ioI&gz;8REEH{9D>CvrLs1Eo(#AKxZ-x0!1}a?3KWBzMq0dR3gO=4ngUT%AkVTVet7aACV`l$(QA8&06+T3<vN;ZyZEEt~O&oFC_tgY?EvGIzxwK9om5R%<SxtYFWMu+7f039rkZ7zqI*#)Td+2ztL$*7%J-_A=2WQP8qc&!nm1S#Kzm#OI^^&X}~SrYTr)=)#HAonvQWl76;7?9jB}8URkDvwEW_TwZ6n+C~msD8F1zw*IS0PUiO|Jd@V#VLI9wF6aCuA;(8U(U6ML86;9{*u6E9$R)lm>hL3dKy@WZ_^IB>kyW9Mk%L|Wp&$|eP#&6$!pb1-JeSyONq5?;Z{Oe?vXEx-yIx>X&C<l}Fc~3H;F4U+{TaUq`~<6$?0y*o&2DMdcJZhsetHx`u6(}t)->tY1feiO1T<&ug&J?wNs)+}km+vxzeszJ$?vt<H5iqEB;PXhAWk!T>3K^hAEe9Q7YH8B9Ky!HKs;1pf~EJdh)3mWT)_q$*yKcR{@!(X0j8;q4vY~|7<`T3oSXWGVR;!6S<}xyy2MHh4>x#8W(RL^j=kw1MotEV7oDq1v<oj;B*;?0wdqvi`PQkScq=7xrB2Gq&T{}?yOI2TCENc79o<6Sa+H-^rAz&~aw``CN7tsLQHeexIj7%Ix8^Z9=rM6nlFpWGT;pS;P7!J9oF~4qdNl8UaM2cR|K!F&IKn(;1_J9-(iWqjfSKivWGvC2Q=*T;q0qbPZPWXo2Y_Y9?mOC!wBL5S$R#bBV#p-pvb@=H*C*h^@$n$2RgKnnK_Lq$MQiQ=V2=6ClA`|%{0})-*OzitBaJ0YdbRLBb6{952vn2uERN;}g_1d>A9p8=`fCn!DxSgVpX=jS&|%IKAWO`bT@aqMSHOo9Y|jA`j)Kk2z|$ha6;WQL1<1$eo46XDkx;C3nhyCKN8-kZ{AAr8x?kq0Cz)WbY+9OhuC*195g50}AD!pvD9!qnKz5GF3EJGE>l^Z+b_{N%js2s%9}@o@fU5%9WR~Z(7}~m+SCOb#EO=7N_~gpb0EaaL#3Z_Ds$W1&+#36mx!%Iov}DCv=3!U1D3l|Rk=*Si^1LIV>;e;!Ee+=0+DU9YJGDujZbA!`0AXJz_gk<lPQTvqMgc2o>Kp`3fb)&u^kb)lG#$11S$Y%Fex<^U7@AYyA`c-~Ssw~W6V~~B-k_t6)1YA-jJcEIx~eC9m*Z?%-7L`v!__R@YzoLFAZ-((t`wXj^o}BI8=K%k&py_Nk8)gDIOz|fa|)wAUn#|C4t$Li(oaIRn0kcF{3o5J#PsCCvgQ?+hxQ#m7@M;e$ox=lL43=oFbW$NmU+jmo^-l{vwmcxYL3&8?&I5D!nOgX)<wnbW1vxc$nsNVuitxP&%PjpHn)$;53=Es^9H^9)fo1kgwe?mG(O2Sex;NPI-pdF6hF((erGEn_~AV;B#BG+=0cwDL75EI4}!|D)g{|&XdxIK{`FBNT3b$yXV3|PXQ%n7+B8xQK38N4Q%gC4Ps>J@jg^lVyP=sqUQ~j&E5QMIlypf$WR}7Ak}<uXaR;}MIgY9Ui8QnPv+SRkRK7LcP<$S{RE<>N?TxGL!iKgNA6^n1*aSm!VzTlmy}uLW6BV&AqFcQ9Z%lAra@|ryUAJ+KRA1oSIEaD9nDnH<<+7htGyzpGohs%>Z7a;*1{*;aiejU-ER{dlj8`8v<oM7nA2If*R{sSu$Cqe{I1h%NZE%Rr%@a=B9F>@#$AvT;^9EMtgJ%?3|NS;rYzy*9qXCb;P(>@`P`Q?MJDGfDzpCXYg=^hCV0^;u)IAFr5X6#^2_kAspQk6xXCD&fFX&;+%2Y$~8{1K=aDmhEwstVd*jia)<XYT%m8<~fc^~AnxFMSTA%0ZfB$+<M)_h1KTnhsG3m~<{>!EzK@8>!sq5EtrsWT?T1T6D$UVT4p;hQ!i4-<zO6Qy}u`!XiI3-9BCZC%C$cac$oY)mCCw)l>XX}m(jbXOd`0P=&dy5I$SS23J>VZuCZOnNz;pYfD_mBJYsKZ>t_UXC19z~4!IH~(AJb<>n)HBdq2WLW&LXVoi^iGGos%A`D1!4&xn``mFoJ^I?Utn!RQA1r;ni`s-9co~3<Gjrm?Le$~pa1bvLa(|71CKprrMjjC_v7%q}y3LhAO(eId>Fay$nZfgl1gO`Gp{l+Y&;$#lQ_#5Y&b7~ygOHWcPORrsq}sCXbV@EiDk6X*ijEhi#|n<|qJF+`)OliZPtf6eN_(jytRm>@jt{^*;NR}A=}aP-qhheg%#p|U??+@hmLx!ZOC)v&&v20-&xKpxesHU89ZiijgPGL?W0Y~oag>s}EV|9bOk^JoB;Nns{MXEgb7!~#4F?-eR>X>W;3dJq`ZQ8!Fjj;K%0Q)(ix(y+?nYNNWP^#Ks3g+;wlev+jpAvmqJ2KoR=Ic;R>W0jlkmLN*|2C-P~hk9FL--7fv*4Ethtf28Sx0WuI+FA$$##7MrLGAS`oCho{A7mF5==b-aQR5R5o@a*=$t?x_(SpMWQ^iadY9HpXYrA*cJta6o|~f9S!Teqjty8P^Pma@Mus!x^!Oo<5QYc<u|H;yK<q@#9d_Z+e!+sW@inK=TL=d96Idu!pFX{!60O1OoX=FQZ#4yJj*VU>x1{Krhl*#oNuzn`63GgH+RXk*~xvz$|rxKdJ<UR2%f?-$G@DE-Xf7Jd{Uv+0dIkbzAmV-&k2i<5;!Y7APTvDQE12*Evyp~A0UA-9=+ahHbFew(GBAj&t}DVTBYJ_^)h?_lwY)ZQLR5B!Lx<m#0c3+v~=64V;e1sRk8IqIY~)ISCJHVtT)EVSnjrGK_-0`P6y7iYwj>VJdTi-5f|>{D-6UPU1B{7d8}716c~z%f-j)GL;Ey+wD0H|z}1T$Rki1S$UlkMj5pf1c!QEp2RCXv%$q!S6aAc`1;;0~>N>%P6R#~7^h{6`Tu%7v#iH0?R~YjqAa{K@BQfv^jpZ`1*ia3crx(_k#U62^w!ej6J$u@M64VvoJQT#bfyYO(whYG@gi!m)cF5293!tS;OITi>Lwp4unmqWRCS<6IMG4DD(vob^_zAHx)M;F?tWltq-cmo9NQMA&Efzbv7zG@dd&5RzE+hvLn+rE;YM;{lM0x9LTWfghd@?u*a{~lOt1x}z2Q>qG!fD8vQ4>H92DZ@=FPNCGfHX2xA7giUrkV#cv8j89FeEOO&2g!r9Ja~@ZD24KIJ(=^)cZemGI3jAo*E@CG~#up4q`MB)#%}rh-#@#DiKj#&Jmf)ZySvzHe-?^1yaL?g&`oSTP2_oRY6!_M75aMoPh99eJ<!4;)}~oM0FWPR7K@!O4krknBL+eZdgkErOBwGP$GBCs8>+(7ggVrqUzARs8*ATR)bX#WHohzVg$aWIHJ<HE}p6Klxi9S$$j%`QZ>)VjErA(|0I4u0zG!clQ^tik1i)Zds9(P**=HVHAs{axJlGF??|!Ru~C5pvzB;0?M=r-6gpB7uswEEBst2Ksg+XFhOUd8e*yx8{6y)~yvi&TZUJ=y2U2HpQ_^{2ID3Q`2Anoys?s0<yWps$APBTZq_itpX7(Kn@O9+vV@*QK@>X07N@>(qS8>BclJb^o$WSDW>-rE)il&0k$+lIYRcH3h0(43eVaWJ)%_tK*t}izN5YjCpgj)t&<}p}@iLE-{r7*7o;U}M8yn8@Js()LpJ%LEULr#Fk;`a`LfGPZT*Hc-k03y+u4_@qW2ze5H8HQA<W1XxAGO{6Y3l`j?W^Wp4k2)J<1VPyL3m%&^`Sb7!=U(mH{fkTyrx&1>-DoL*xBOir3edpZf<-_3)`E;I+d~0x%6V5ZQQE2R&jF5zEuN%lRdf{v`?%9Ya)eqOwVWfP@zJc;M-BO@R9RdECHwuc$&vC4OjTpbsY;xSSD%3L`dmR)XS1*|{enKd9iHE5+`!{P|IBl;EKU(5icKat9R^5sK3g|D&6AEi4Ty51o?Pvv(3Q6LD5M8VJD&{#4J@j(|CKE}?dcsE5J1jbJ8OyK)Il|C(zx=`2Rcmpm!vN4>*;gRx|66}pK3bE3nx6@62LK#G;{2Rl2m8Uy8_!0K+I#aM4!*L``f5U4H0__X{uvW=oj@DmhqHxNXHowPjlZ3k^SbDrXeu46_#57vLQ=@vL<>fe<k0^QgcX?MC^p4)5JIcDQF7t#x<_84Vov>9WRu36(x0^i;;y|kfAI0A3XS;Ak#XkIr`Ut&L4BtHjB5*fs{n)^k~BfwMf4KK_dl)!hDg>g2acg@!e(KACA4%%P$lFNmkxRxf?t#Q&sk75~V1pOg?*ByP&K704{64@1=oADmj93KMrp`LM@k`U^gYCiZ@rmA4!xojf}vBe>BaKRJm9qvM*F5*cnj-B`h%|*d@hKipK&Ow_(6$pDI3H4l)ppb3Cn#Qh^7Ss@^?q@?m8VG`V*%7VRW}&@Xr^B#%!l2xf(}YMCTMc}eFHYZIb=m!FlYduW)9*vJ;Cb;9^C7E^cRMTgX1;d&&VE3NVp|Ic_L48a7pam!SUIT7PP&<7!AFG8YeLH6>7{fw69(O&`Nj}nG8?@9O<or0o1@J-#Z6Sc;ocl_%ufh$F;me0F;>SPvNu)4=~C5~M(g_W?ONx`Y{Apw`&h`g2a-%-t4mc#HXIk=jEFP_MwrR5q0MM5o?a&k7~T)!>?=Gv||u4#e_Jt`v@?LZsi&6nIWC92Vd&DaPX>3L;4&i2VI#Ec3KDK?EEBgHIzKN7`OC()I)F?LH5Z+&2xfCmE_etnDvfMQ9Y%6%s?%1_hX7D{^hOQgR+cZ-CQ129~E?PN;_V+^A*7#^}w%9J#b_U?@N$HtO6gJ@{zKVPeHf^??ebilWOxXMzBAk7^a_X!g|3~nloU6=y_;^}INi^@)#HkeYJX1&CP2=Lj~p4fFTpNME6Ro-s5&r7<*5J6f>`BP1DrOcJDoSl6P%$Frb-K){kb>?0S9IAM|E;S|93R!cO(NQfBx$u!+l`e#_wI9#RIJ`r@kOo-c6k88<AW4r|c7JvhjW*_ZkcKNDW6^*NYz)L*IVy5?y@>jqun}QUu!C2hk^O8id;0>r*4M8cwyS`$8oDy8-=lbgwZ(@=>-Jzle*yLH0wn)JE|FV%xVk+9%wZA^R!WtBDC9zAlubdZ6Hi$M+hX@9QkdY6KNVmKrYqitZvlh1x{y73_cHj{O&{D+qkq4V`vy%24QX1BFZY%}j1V(bZKx&7m_E!7`YY1aYR{M|(j>AzgI?;zKHA0PmOb~vMH_a)0J*rd8K7s!qCT)5fmkkqM6)h2omzQoH*%=&&`eqLk*+N~fAzX4PW}s3<Te{P#=E!%Q0t`O0hA`B@bQGvLa6jlZf}bBIt2qn1)J>Kji8eyqwvd1z>S#w&7->)NUwHx*qQPBu+SnW40a9JkLb$d#Qi;^HjeAFc15BQ66I1%4j|TR>8BrBZsuh|F2}Vp1)|s^@UJ?=X_A(C2H@3&m&JTEv#{4hovU>hW32wPj)x+TG}ECnD>h@GlhFnIGv#K6a8Gq54Xjg!y`rWGr;zP1i(|{<(Ea`j_hya72{5ul*Q~z@%sftgE*O*ug$(|SJ((>vLOh|fDRd`jGB(hT6C~ncr`Tg)X~>ZkcNgt3ka$*weY~jiosOzOO;<(DLIk>q{^o^bIL1mXu(C^?09c|5opi_UQLSi0m)sjr1$xHVt@Nl<3sQIHF}f7)zf1?nTkJ$X%YjD?fU?Y-IC!aJ?;9BsZF{d)k+wr>gt~uy<Tsg!-X&Ie2jv3zp=Uw0pXxU%W2J}C>rb7OwK}E`i-cxFoWMkAA5Ptiw1&IHjcgM>%i$y2N2U<}FF=Y!+RG0-eNW4E!qZN+$SX3JRL7pLZ)#zCOtm`&nH)af$(ByCGX@eCzJ{nu?lqz4asCvFo-{5x)stLmlLYL+D?iz>^1|nxGZQ5lC}`)q0N*@Hgetdft$fh<)N)Y!-0(hs)(Y$KuI_xt{qRY(Vxj!xd-93L6H0C1!-K*`SDFiZ_n3SId@jRaZ5xbPXGtC6L|%d!KM<O`Yk5|ld$|J-x|245*J7&eBN8iyCdBex=BdjF9>%$!;BImz9(cQ;C<dKiW!5@u$H^8!<awk3;3)icz`Xb)hRo{i&3OWDg#hSHxvOrV2BTX%i_{Z2_9QNht3&b%RufKP_w%F16`k86PyR{yK@hJ3A9>e5FyIoxBmt#UMr))$_wSG=BKjR=tmTE}`WJ=4rU@Y)J<TjvWG*lSd+;gxB`xNFjegO>%KV5Le?(~@H7#SkpE!}#@My4FTiA6(yBQ@i7G&PU|3eL5XL=;vnE(!P`bO^A+HI|&(ZkDDYv^IDXQGC@eB&Z{PAqY`><gTrWK`uNhl*w0`3b0pDr_071yUdze>x`Az@GueNm3yOxVjez6@%vzfZHgh5+jaPu-87xSH5yK^Al>Y^Us`a%-mK}n(R8lpk(Q^irTdS<<Sm<)Z>gF5~(v3;1hBmPxoP^$f68{Iy6@^37XF{UkVhi&XhL%4E$=TUJa$eB{Av;;ILmnTY<e3i9|pdbhd(X){XDp&*z)4HfwkY(-79w^5e271@Q%-^HpNe6ld@ruW`~4fuiUPBhbzSX|aqL>#oRkAT@P?XtCUL>3kg;^}$*S7v94peRhJSL{9BtLO-U+s8`PxL9z#0Rw2GTT*ISYFf~_bn&06qr8NhEZ4`Nb^PB0u^iCBz+;E>P`NrMs0$R5-z2UE|q~nA2D?j>0)G_#q%`=wLXsL5b(Cp6%8q|AU{MJR*r6Fop)G0H+H606sH!Hx_FGLxBUn-DCZZFh8ojpFToyMus<;Q~xnfEh1dUOzDsOYGKG@@PTFrhmqC-1b+JPPE^lzozRhoMwFISM5<@}3pC=c5qAB9UtHRc~txKoQp;B6m(W_&jcGucn2H(URy?Bs2x_Vb3g=)dG&V`n)ng-%J1}c*C!8LRr+Oetir{8TxaQ%W8(;sbeRuGQ58SGB}ilCptLgOhGkRxH26U39u4e38!(A&ez)WyaKz<nbsNY(Jm%XX@F-8m&{_$Kgy82l_b|ooZ`O`<=aT4WBt0l;)H{wjR3rK`r8wVs1fASq=hZx1~<m<5tKGQR9=!A$ltNY#*oklAT5TnAj{a4?zyAC#&&Ox`rQ_SQq(K-7K*1Gt%nE~^_kwGx@)Btrn6qj7R;s=^BX!z*i{)MvZAeK0E&*_N8_776`T!DqGpWP>_YYxUTbcNx4_<GTTE7vOF<Z;WXBQw8*%G(99!l_6q1`iJEay}wUIYA0)h{Q?J0u7W|SD^WDV;fBF3d0VT6S3rZm1`d{P#~=A)*wpxEX9m3Jrn$-X{IClrJk^nAdO0^?LOE&UySnj{s`7fUI21acRb_&M{LwjUl5CGF;nBqY!fniKoy5_#mf-gmNKCdktQ{)QW3O1eqLQx02PlC?+jK;C$J@1_30R}L0We4waliGKmP40viA{7KFwr<y6?6Szu!*jh`Z)}LPUsI|mrEu?Tkd=FsLtOn0&tWH8YB-Be*-}!T>!d4UiVU?o<8C+WFG1qZm*~zgRF-{^$@!cR08sVex>w7~#Y_5%+<o?8z`A+x;A#Lfq2Y17*rfuPPgD(LBS82#f*maI<p?0ebdf<(^1*bgwS5pP-gnY~uKoj%JK%~Ex!#Cx7pjBcb<3TdfbT87A5HE->7DNQYvL3j?WR4S9U&->vZ8G?EP^bz!@G<=#4<7f_-ue(avS6p^_#HmdBJo3opf8z?ND)U3EAm^GE?5J|E{M4(Vz{~0%zw~W9(?i|DZ2@qnjykY;Srf>T2v8i-5q0+{1dv6n3w*L!<sD^ZDF@LH^vR*2e{WBp>S@r4QnA^EAqp9vqMLtOqh4h18!D_#rR$j?T|yf2;M#`Kcd3Nx2KMFJ2R-HIcq59#=e99;v)DUu7$=+bRC?ptwCU7$yXuKJEV*>kKGAUpgEw)Jt;QXO6*kkvSi5o;JPx{hUZa?j_J6zhA*DYkHG^Q$YlUwr&hUuO0Yq#W&p*$0YfX9r=cfW{yAPT)l*Aj91}J7K31FUYBM03<dpH8XNlamM&?rV{mfha!gl?6wqHDm6s?!U!sc!M<zKZEAj%=fO5`*RP+p}Rr-gIJ1^3gs@4-G7)=8QT<Hm|a=0AdSKgb8$$jhNEO7jfx;E>671vJk7@tc`tkKU^avLy~ZN{`&_>Etr4H(i11+WE)_f%Xi)W+Ux@0|y8Jmzh$e#*YP%1s-3awu9|@Ir72A4}xaE{U8#u!J;F7ob``&p<dkF5E9*k{R8K@ds?mLQD3`{Z=d!z1}h1#9_ss-WyIOM#VE7#-cle0TmW(LmdD(U&ls>baLWgk8ibD?&Q#Q!(J#L=mRLfSDZ40ueU_}mrR*!?^t_><9s$x9N@nD6pPbb|%c}4C1wIgez?Uxtvkd>Wg>;>sPElp%4fTY~&a0jZhLAA$8slEOM1Z?M^c_z*`(j!8bxD+vNE#*@Xc-XZJaUT3oJll3@f;7S{*BfHACA_`_HMLUd9K;P5@+sW_rNy72;n*72fsZlFQa^JkO&96Oa8UT;6Q<2maBAKM>T*rVcxRL^sNbb=&)Zh4-?M`rx8Jfj<9pIb(y5b#v9bQ+I}^8eI#Q5`rJvvjkpaZ{TCgc1O<CeiVW@oZKkwDXhx}HvDNQ$I>X~CPLS$6Sb8~UhCr?c<S1PsDE2~lSZ$o0hvPG@X}zuSHN6n)dT;~6*+O#Ra=n-yXWn|7N<6HGNqE^p?>TM_Wut5TfmkZUgEFHA3jO^RVEW!`$$Wm&D-QcCL+OXy4FQnh(>B!@dtPKNL_?Gz8e!%sNc*N{&pX)F%(OC0YVXqp0xCl+>*4jy?|O)q&XARu39V~C7YymLv;sEiao<MzfZZSfXaik#dpqI6kip3jyTB@4L5@mGG%OB1(<Lo3)S0S72Qkqde{ln>dw~?EiJZVHY@#)C5CGGegSsM^KJ*lo$F(~wb8TuKF0AR-N8UJ_ETIlZjD3f0$q-BbD<8_@uQwsYf7M@`+)KMvMWAw=vtJ;LvD&&y&=98K?98^b&m1U)?2USI0bN1jv1@VlOQ_z`FI(!A&cb&*51}Mq=wej10Qjw~p%2PpM3RoO(6jljH3MAeIq0>f6-geaD0?R8^E4(FsfvzD+n4S`Yi2{K-DwQhhRO1Wp{jB9-%MnZ(HmzZlx*V-Vxmi0^~VHzmWPu@(dwSYDOTePjk??Vf5h=Xy7NB`qTg;|DB!kmCAmtI{aatoOV3(?!JKhn^dBB{Ck%#7*u8~CL)?QMPonP_pjlG_^@$kgq9JVa!8T|}&A;M2m86|~^^{pU(m)y5M$yfV`A97;n?V`U^U?!^T%U3paX0YM8%Be)klezgF_QYI{gUyzmhnMValZ4e=f83?==Vt6@=&t7)M`bBxzV<CKXc<-sHg>yPq}_Q`^j9<S4bcg;5r=Y(@(M{Y*KWxkjF5{tln2i#gstOG)ta357nD-u)`^7cc{vDaqmB~Vp{l7<ywRi?!B=W`np4_paknm+7wwt9%kluDz)VRBu#DloHwTOjs+0XzuoQ8o29NDb+D<gI0G{Bm#NQ(DHxUjZai(BAO{JekxPOUij2cDP$u-}D%NXy1?oEVeb@kMYw51($M269cY+jcRC;*2YouKa>*BiYSyJ3D8v>pE|C_Pbn-ST4g1qZ?aQ8>nHB*p-%=!UZSTC2^V0-zy>hR8ysN^Zbnu|1M*LaxhmkN|+(5AS~c$CT(WlGIbh8PThTG~W_=FnT@NeFnFzR}lJ^~ol7rg<yQkM;O-cWia_X)xz%=^BRzf>z{iWtVWBLZAAY6Bn^e3sYTUpZ@8eWFVbLJl)Y_s4e%_-yIPWH?GoV&F_9yHTzHXto*A$i4{x!H+?o$;;?kI1IXa^W@GhT{CH`_6}rSS$lcLFZ40|n*|XrNTNWaT#<e-h4nPRX2!q#f>bWDje5yMw!M&wAGHzP#aO}gHSPd9_hzQ_zw*tw@VoRuTE)S1i+SOL+pkk<v49s3(&bX#EK=e=fT5DDA%5Q&0_622`xUKTHCyq1VD^?gUGLdNUma2|bdp}2txJVmp-9^w}AvReWh_-XE&^8VVPuO?Zr16;~%)jfjnmc-<=&!W2Pz{WLeAu!I<clbqn5>Mv(6HFf;bFg_0<VMgH&vv39+(~Na{$G*#Wc#}RcDp&wAK?$v0QsN?Sasc<ueR8O&nkUvvl^eks*AF3R;jj8&%jQ%Z3pSffcR1IFKVu*@p;^bt@A-&+L~!?!_z)M}>wGRAhogDp&<8E9%|V$&9g{yV=GpVFS=qoVEOhp&C*+U|bq|U-uhCbRwv%g29ocej*;<?o@EbIlfFlLn*R=>+f@yfWKbWAcB&XO<e)8@%wiDKTb<K4O5+53GO!$H%&$7AB|~2aQjrbuOxgqfO%Zk43uOHS>-sGfxwB&Hcs4L&wmJ6Dz33Z)xO8@cThJsRMkML3al-z!pc#OL0Hu&Bak1prILruti`LehY{kUM9@+Vy9ij1*tx#x*7Ko88C8mnMWlzrq)o9mh&j8gb`n^QlS5?2PxOT0NP9q?1KY0L0maIC390LnOV?d@2=dcGVxXVVWd>Q+Q9`E;CY9&K$=+<RMX3SJowtMvhnzZSx*#rn$4u5+rIFjJ0(NkMIm2rRrLLNDqL(MZrTv+W9XDm@A=%!;5`}nywt9-u*P5ZRYD|p~j;UCs_8^jn>Ar=Bk`vX%p5lDB6U^gX8KbU(PqFD($gJl4QS}W|P{;U{s;ZVK3kPftsRHxsN{Zkl5Z~p}SJ=0)ztE8+EkxsJOgxIFEt7Vr>VzBD1_`*bY!w+u*QiKu{n)NK))i-z9Eq_IR>Kil9ZyCi=j6!blF1fddH<+NH4Lq$&|}T+Xv4&C8#yFdQFT*?@b%ZPfI|s4HK%PJ8E1*-HG?*Eab*3YGPs^se2Og!@<*sB;Cp+BAWYm4eCbjiA&KPPN6CL22;Z>4_&A|rxI`x|_A7B7lZ>dqbyG)}7%kQ}Xc%`oZiPg|S=?H#0I%;mEKU{Y0HIDyuSUq|wX;~l48_Pkxg5FPRbFpp&11gP^#hM8gb0r@?JYL?2wA(XC%nh8c;Y~M{<C9qr}oM!xF~|U1gaJA=BX?em`2e43Wr`{;1JaXh=Xf|v@ekE8u9Hin)|I&og43<8*YhK2|<4kwR8B$kThV$AKgMO!+G@lQsJMq-CL{A?1e7^R*VEb*=3=|4u-6!@Eb#u^*vOzX0}D)vk-`cazH?_u~%D^xC!m|F=z<kxg7Z(Mdr{Q+~uZo7?Ap~;Zchz5S|3l9{sVg=9@Cj7=y#PE;TFA@$3L>z00F6>S0H6JgccxbC{d-*SSg>rKumHSe{AOmNP@c9yzRqnLx)bh1s;%(OzlI!NXsZC%*E9XE02pHI{5PvGm5b62CF*KNvW7dWrta+MXZjY(5qvOnKV=307YA0?lbk#}3=XG9iqMLLne{pki3$3siTG=vX^s>v@K?VxG;k;!NDb9*mXC8X4Qw;|q7qN_=CLPEfpyX7ET_r7&zywMxBTZDxX{&H%aG)RZffmA5T+2`~sCVewQpXZ(ABH?!LBJY%v+G1g7PTxkn-S4I)QoBs~URaWzE&e(P`uw%ln<dFJ0OOF89kl=zpOS-wc@;@;7Ss+RuC4&n^1-a=Sa={M|7^XO*TxRUEM&{Sb<Z4hk@@pVI(;b(^=M%0(4K!%5x<v4>P(gBv#H=ncph1uN6R-@1<<agf)WMOK6gH`fC+cttvYifEVA&oAgZFp$|C1$1{TR$*5pJr=xf9*iwO8S8eYvxhRV3p<m^?ADBb`_T#!IB8X2yId=GxHgEi=nY{B8Q+CE{{@iO&!295WbN@tKW0<gQfk{=?J&prE90sk88uZD7C8-*T#df5GAK+1{-)%cF;>kBFlsce_5)V0-++od04xgpCEksaly48X*#u*Qn)KxrEK!5F(k+7i%K$*Y!0n$wZQ2>klF)u_V<oIAD?;mK7paaj)5P;L$e(o;yaIvO(^^jB7QZ8)10s`yeD3v_-2*JVgwplHNT@;jU=n7l2z_Q>9N(6c}$p>@-iHCF+x|`ZqB{nkg2Y4Wl-SS40<pOI7x{Ng@cx*4F&@0+6f`Z00w@8J_xO4+$Mm*P4`!JWV*Oynwgywlj+n6)|;7SHv)Qx`?Hlh2cP?B^PHp6JKN%M!0{#icH?_G*D0J^z3Sr*CAe}FGgC^rpkq8_EP+@!@&}lW^JU$m+nh0;FQD_?6gw^qJaTBMe6xxr!`$8B9q2G(H0+Vy$PB2*m6ccvI*?|4(q7)nmKE@y4){9gw#E7uC#%V!JJ@o6Fx+AV}cpUjgaa@4e3t~5~6gb7iB9hfw2l8D)J3Mqw{7LN<xeZB20LM1|XnW#1j$*X;za${0aXx7#|F-Ak?dthcwt=dT@B^`Y8ewm=?(n&x(`NDyDu49z5=9tittEdPY1%8yc~n>c#=<Ud>^%Tyoo#!301O%;rmS@S*7DO$Abx5qYwz9VSw(q*b3QQ<bFtXP$pgFsXtEOXFwweo>}UZRQ=cUr8HDJBTy12jK`F?zJSIEHY`$8oYEWjT10*$Db8HFdxngZo(m$!5O|q7)wM(2XwldFq7siKLk&De=nuJC+K682O9PwyLg@wWd+4nD}!XHs@Ky5pW<2nH`A<tQgw14$H8ErSt8zPp_nYn=xdLa(U0b5V(uq5b=jh^(=9cnkvpj#)LCDA#q%QZM8z~uR3+4IaN9I;fI7$bFfds><}46l%}}E&LEEKadWc;utnh(L=dQ##!H?-J6HP1QW-g2*n3betZ8pi$7nf%IR_r5_=tqDcl-3JgMG|4!P?1*bNB2r(YLm_YpcpHB+bQ?UZVnr&#oA*NMY^1!ZJO>Ao?i?=;y0ecsLT(f5+P&G9f6G#fTY4!?m?fp@s%2;!j!sQwFa^Gny@2e3@&=aml<#RW-Ui+Gj<}BE?4L{QajG^bpK7~_LiHE0%kD>_E;f3x!|V*{zZamo#sgcvBJxykU}1X?E#}0?GuOX(>?`)Bjkgsn$H(8qFIbma9u0jTe5nWMu;wO$M2j|Am%0JnY=hkgj-oPHnPlqL>ieBBR$Th9@c|iOO3srfqM_#x^yN3^=hdnlcusAbSdn!X42~s{Vxd5K_ahh??b}X%aL5~kSZ8kn75hZO$Ze@lXnj?&U9O)P(!4Vc&VjYO#qI4(eG>F!;<4mAnXA2N4&GZ>#Tsh%LS~*&#Qk*5xs7ew8-ssBTa`fN_D8MQjt>&Fe7Uv3;rU=_USuqU8ZHJ(sQL!P$sdU7vLRZbd=+AR?B%#r=5Q*cT68~4PQM^e?wysTo+jyF<O!JbhUwErF1zn`)3APVy^+sl{BB01k!8RNI=Z~wn!j{D*V_C;l4#yzDnf;e1OZ*)5s(kx^f;@Y4ZHcQ&WQJj;MPT|L)xck;W+jz+UJbwo*NJ5bd5nTm9bumZ>heJ+{_J>F+ao%q4jslaVf1K~JXQH9`qfTohb$!jjnSB+rqftlQQEl_sD7@1v9=l}GG+k?Ndx#x6Vr_RR(#ECg*Jys*xEmiblJ219qsaa;NbkHvm!{hY>#83IpW^nt-g@)MAx*qFkw*={E}B*rG0vgb1HG{zB9`{!+JZUvL^$BO<&kNBywsT=J)vC8zqY1q5X+H_1rTmX}>lLgtdR@naM`Cm$$ff<!@0*9g{#DT8ALFCf`xH^Hw%)IVt`PD1dmvs&}3W>^|00X)p8y!qp3R4l(>ly^_q}s=0rzf>rGa%<=!*QOF?^ln9RZcl>LSl~;7Ls`qO7<YJYzp#S)3$bEqj5kj66{IjRP6u)db2NTR&`g#0*R+&&FZVW`*-4e==G=osEAbrP_tM)=V~rD>Q7Q++B&%QI>AYrQlNW#0KHMq-s%}`30|i^t1Ov>KFjI}m*o;PgB7lh+M`VAKka2`HF%Z{M8$v7@<|^NoQj&5i7su&{t5A8w~}Zbce~|i2I_L2EOynuB+T=cXl)9}XfY^wzyXHRbps>FQ}#~Qff(m*^s~}?ccB2|gX5}wv#1|xxTXZQ>7t*~#X_GWcB(c)j`0l!slpgMMz~OoB?oj|@I0O}>U9{_kG+K>+Z`sv8<|(mN~{@DXU2ggO$pXGsv3v58A%G}_N=V<aDtTv(f0UWK9H``NfvYV847L`+=m_Ka{9xqgT&`Wscc+RKJ6lo|AJt08N|-#qc+lPEh1?)|94~w!EnJ#p@~^!I6O~D=K0=UHtA7|5rpD6M5LtSg(MM)nAml3$I{`K|Gyq{R8dD~86i{=s-Z~<fVYcYC+!8fol-(iL^hIumQUMdW@mj9-&dsv%@^BRi=ITCfnIJEg@lh)!W)6`UP8D=LAsrR_1g3lOKI@?J-FP}p{ql5h5-SeqG;y-DJp6VH5kR>-q~@6$29eUV-y86Q?JuR)(t^q`S<5X=LtCgPPf95ACJ0voEg#Qrxj4P<8{%<XD%-7J3*bJj6A(e{aZH9$8A|m`kz&5WU9by0(NgMt!I!n?`V$<Xl9UYyw8cf{YvU0W}}lPf6bMaQ0DPn38`*YGXA;5XxiN|A%l(8z(xh9ZtkmHF`-2b3>z)ps3+jxU#RMEp9@v+$;_TP5X6w%+sWCG%oNCMa-a*sT@x~Fv>WIWE)JvZs1cx`{2%|OK<RWl%w`Cs3s8<UMfN&GvK)3=RCdpirf{R8IZNX$vK$3@je=1UMV-xju$=)~Cn(o#GQ?n;UxSKJ!qU}XwL^vXQj2H8=D5hC@`=TsI941&U^t2FQ?0l9bEfr+e2yl7ez#!pnQvESgz>x7fccR}Fn;*KZz-Z1wmHN!B$8+Yl3id&%$=Vhc1Dpd8#O2~`xYh(Nn}1QUy#JuWR#QYin_D_cq)bG^eh@Q=XJWnTUPe;Cs~PUfwP_Ca`K%7wjCg)ZLEpwIq-fYTobKMPB6<`6H9kErnfb5VJI~hyPSE31Pwb?2w`X!?E~W?CIwfX2?Xs@XvjEFopGV9y6B-MBAiX9N$zRjTdkbFcZdxqmWKvMdVZRlo)pw#8@kjdN})F0ZZ&x7d_U_4gF>wa<Zvy(qMbfZPvGbTmE%HDmzZ`9gze6Age0g9q9TgcUV^8Kfa>Itepa>iio@SObRZldI~En8u!Qjdnddv|0sVR4n!4PjnBD1)(#0>~-FeCW_^kDdo#i7sjpOnp6op1I$YD(ityu11P;HwDHIZo+w{=uA?NLb=^SR2rvrS8I4K_Py?tnYVT=j6Bq!n2!w=r-4{xY$T^jJEEC7qr%P*d1fvzOPOc(ve1)G8ST4J;L>SxBapJM=a5NsB)b;)an0PU^Pl(Ef{frX1lI%*G2EGsT(*R*r339}uF3Un3DDB&@s|8H@jT$P8UFxhS#r#qo@?w%XynOp2&`GmKJa6O(ZoQkY#j`tk!mFfym%)a6{wnvSU2O2!0{eUV7NwV%~k<3dGQOLJo}z0(qWvaRL;9Z>TjOxe&Z)nUuev-tZ6^+r#XPfk3vuYd=KMU}arO+kT6Por$C7y}dA@*AeYNa=37p=hbsGUx~lP+Mt;ic-ol-D>vfh`)kNI@gE8A1)U5Wb;irdKDQ5)c^R=idyRmI=-DEVS;B011)tm`c$?|vnov{!dzb09-Fces#S+aDIPk|u&xH{ScxH?BQw9)zYf`0SkIX4OPUSmMmc|BwH}1j_)#>?`*!Za_XCU0<_3FMNG*HKLseYY9f>gjvWv$0k9Ntz>wOdInL`<EP{i7+kJjv*Y&JJ-po0@cX>pK3GVY+P^v-xze`Jh`Cxx*-4}4K#>X}2C?jlPb5)nE=jt&k^e<W*D&W>GIKwISI_>p6zKJ<YKRMEdvmWU}_$&pt@EMdWol)0{K^lTiPM&|0m9wlBSIb;wKrqzO>q4Z|Va&cIihb=(?SZbs8)8RZUzKPxpdNe<5-F;Qu;)7tTf39xXRuwcy!9rDwErlG7DBQbCiP^lqhL%Y47dXr6Qj`YPE3*Y$0e`Yt`)MbhUs!F^pK&yl6Hn!j5y|Z*E;wR~k|3Qc2Vn*RMFhOsthq_6nYgk-FslIUbvF4LCJo^#LJD?~;-MS*4|;3dVHFEDo(Xx5h(UI@1TmlAQ(f3W>aiNCx{*Y>{3c3YV=2@-*e7IxGEJ2dG)wM0@2#5!1Sisg)t32rp?%MsnfU0ki)F)asB0<K0d)RpWT0-1McEYIT_ZVme_5@vsbOp?2%5@jJ@%@ER&O0O<L{?``x{2y?OHoUEM@-o(oh{O+o6{bG9gEucV0CUQPP#TM4nhvt8zRSD+WF5=RUJVzmA`bxk7)k*z1zcF^#mDLHEZvj5Ma4HG(cw_+>ht8&&a~nTGD}jNyZBt}5J>i%&8VR;1D&W1ZV|Cgz-F3C6C`!q({rGxod_6l6^4SVWoc<IlXx#>3@?D=;z^3LLR=&%$aK!*nq+80j8l;fTW$#4oES{P1Y``0%JKV-KHmc8At*-YzCxkIkjXg>p(5ch?9aZ3zZsBcV-d<eY`eWD#^Gwr3Szh=>pAF-4$fYS&WDhu<R5V9ZWsD6KRO4h#g}iA}<ZHpX<1$O#9lhP4rb4g5=C(0Ube7i-viJ6!^Z>K!~B3TlT5kMb5IL3g^jBixx_UzzHLqnopCgG0!-fmMp{Hw#qt|DgEI)HJ$;h-#?a-Y&eQ4`nIZRukIK6}tcqX-nH-U#e5$fgJ38PLY?Xxeg|iIV==2mG#FB;H#R!&A96G*{0lvG%KvcdU2V;R}81R(KNEqAEeYE5ha@!$~YpFWUH?E+Q$IP#U1rbTOfMY)i_GbtC#5sw*hhVktaET!OVvE%IOEJ+0M5;{#R9R<@z1SC~T#Su;{VpSI`MxTmU2wfn;50b1I{suXTqN3eP?^NmEb5?gC^c2=ho+yZNWkdxbMFf+j|kh^6J6KK$k}RUi1)z6SfU8zXVUk%|Vo-xSTnHhMS|;RLyL(VEK)9ErR3K?sEIT}~4b&9goPB4{h^cAo|}4N!!l{Y1h@3rU0%3re~&gw-I}xQhjlL=)gS%TuF-lCwyUZ966}^6?UVCn^KoBUl>CmAFuulquMcqW6Tlt+0Ba+t%{mg{z5KgoCg@1v^#LGS^uXF4xbf$*`B4^~}8zrcIO?Ap7_7|GLNPSUNG#%^kq~ZNocqfuT3%E#VfXX*et8sG+SqNrTj}8Z?#&+sBVr1V*fq#tG|Ts(6>50)rzNTDR>qf;O@%(D3sP5<xz*?CK4X+Ix4SSUc^Q2MS_01Vi*A?hhJS?AXmoHL8c>G<`2PA|LqXQtH|8BV25&fDFS1wk)I&Ep9ptIe?L&x%+4Y3pa#D{>X5f=gzCcA5X7KQNV~SaCJ1{gj{cR48pg}$d%2ifdJULsFUfr05MsWFF_nS|3Q_c%(Wa(xgJO5sO_Q&XF%0KJ9y|~<l_tvK`suo8g;?ga#5kKl*Ce7Bk}ExT0Qfv<HQkbdN<L(?n9Ay6GZi=c+08*ItelmRRimj0gIZaezNa6&D3oq%GK@1*<a22QMg;Hb)ecMK^R^2jg9!h!=zKwu^A%L<K>)*ozX6G;FI-pHoxQ4-M07qM!EYdfg6dcwG;4tQ8+emC~Vexuz-Oi))hJ?zA-`acMuefgd`5}wh6Kko>E-eSaL?g5QuXzyL66kxpB^KEL~%H(^`0649*fJCQ)D35-l)eQM12>dVSI8!EW-_T$fgVxVVwnbw{yg*d6|9z1Y|_DU-(AM<E^1Go8UZyQUg$$NwqM#YGP6`jRZH8;0r{!^L}H!{jfaP_eRMg(JRd-0(nx_TTvJ_t0c@m;>`fUTDntRE`#!B_0pE@P~!jp@%eU#k#QsW175=^}9a;Oa8cG2KK=(nsy30gUZ{UNhF3+rnw;Yo?)7wb1?C*cFSdK3^zAA?4tcG88Q?%0tV7C0lC2DSQC1M(F$^Na*;rF-HvRcdo!gPqas%1e+9;2TE--)b7H;{SZYcq$({1KZ5a|i_+nuvT_!BwP=f&@$|5dP{$gda0TCR9t8(raz3TVAcPpu}sE07Jsn-=xplOq)Z}9a#82(qAE*B?|011Oqd2I^nr_rjihU#?S(rgCOKlFMy9)ZsF@P{!k^eN{L`qsaX7e9+fHt+<Y(m8Cf@l-!b(Gdv~_V(rs6(W6LYA4bp+MpS18;zK^2KB0i=|}u$`w5ZbJUIHy%;qzZBfbVHDIxOVdgIPiX>VuDtYHAa)(CmoR5x}_wskZ1ehlB)lxh*Ttk2B4SqeQ!Y*5%lDL(ik+DAB&{h9>F$CF@K!glnLe|<kn{*3(L8owFjY9Ij5?(5Cv00hB<CJq=&SiDDQ`}avIl)s4z$>3{(JCa<h{nXI&LZ4nzlT-m(hlvmZjkREz4WdRy1fa8iEVq-7N&ykqP^Uhfvv#3L*dX~VqAS@M)AINT;J2}~=$2Q=&*ENI_|3JvAzRPKl%ZLpqd^*w%iAHy{N{zFBLcqtJ!yy^mf92OJ$?d@uS0OoiCS<3S>yI2;P^!2QF2lf8WrFpGBA#-_QOU`Rh1M`2M?q|Tfe@|Uk;;tC_XsGP*z?%;b8{!*r`}Hul7WqfgRJb^;lfprKv4qqGKQ<colsJqpdaC-2#qp<1Y&n#>1!eq(QGSnSaJ#c-63ZQS%9-EhACk4Fff9T}+l_$_9MGt$j_wuAfu}1m1@OKyEBfLud3|W7CQp9}ejTq;x_nRuQJh-m?vY<QQ=H+TwI%sW9Hnwf*8<%5w`M-GqRwKN;CASsp|9J&H)K&1F#UD+@U@<O&Gy-z@1w7FFqrX{2?S5{N)g#cX$!Oelc`)N5nE7|&r4*3TP0j0Xc4E$k)+G*jNqlEt9g9rSidk>9+ao^e$cT3cIAR#phZN`11<^Stg~EvM6@C;}MJU8uDz0dWaG1iiM24-3*)f~@fjh`;wKk#P18J<iK9EV*#7n7;d0CLpF*A>n^8`61BI^RUKC(8SefKdH`zVZppjz~rH`iCbC0GDS96OjMtyJKPoldhS2PhPoV<@;Db(lF6v1wo_pk<bA7*)H@JLa+&pGrFcRC7wHc3Vf_*m9CVxyO~J~3uZ(@I3t%_YC!w&hXMYw#4gd4O@0E<k*;l_3X_&u@Iae=DXM`KnG1EaST`fXW!pqsBVj8E{xjl9ifE^~VF`sCRz#e;ri$yFlUK|VC#X_!@KfaDgR^=|w;?FP(y&A#vi(_j?(DAwlzRN*s4I#FAIY`@zq{wB-_$pXOIehr#-viA4Tm{F1iB9xto!M*R3dP-0lkCr$wVH2yNC}yuFfHk2?^0susL5lsJ3GwG*0<EeB^1YHOVDhgG8$5eS{dX8u}wAkcT^BbunPP@uyMf<Zqd7BI;b;7E5g{?2CEiU!Z_;|gFF-V=P->58|0!_&^JPe$q019(+B}dq>?6+BDIOSq!i<)?U5vCv~b@!$Ro4|$QH**`fHHt1+kN@s&Jw}m|fD=9)!T@Hhu_c+m>CfqOnKcHHd+|F8+2UZxZLxGN{esm0)<XW?O}g$`Q_4VCQBusx<Ccm@(KoGQ;-fh-vdnM)#M!7GN52fXccu^s1Pn@8e=A^VhA7U5wv{ISv_kZ|*A0j$4-bD<|KV+GAi@UfwG%5K}f;J#3HWNfAYZ$h8xt3%Mb_0=5eJ&!p1u9~+HNUd)=0oeRe|h*q{7#0W)o^nqT1<ch6Z)2X=DEQwTnx3+|8?0!d+m!mk#hPTh>#q~xf3noB94R}7@zpT38R4fEb2Qhtc#{0w6WJs(WBZdT6=8U!C;YpF5$w7vr^!%}wuxm)RhBJXdg;IIM%^~b?pp<}0dWbk$%vgmvP^EmfpddlHQJnS)McTuQ_uPr8DDG>s1hb&9uTCHXu>s1)A1gmStKK{z$#4XEe8j~_5ouN^afvZP1`rp>TUywe1`TMIQIpVY6kGVS$)Mh+j1lkxxO&CH=IGmRpfJ)o#i_a(3IzG$rrnx54(g92-8zOrKA<%>(BrGKjNsFSl<m4E5Pp;{r5{RSMGSe>0&L-}rA#qKo%nqP7<50insva>&MfUd*=3AFL}_{23#JuTv=UoUC$B0X!qR_*$zU!^^2+=qC+&^dkh#$H)O4robemENe&-b|rvZ~aofgU7xb_ZAd>Kc1mjUhSjPZ)cN7z!M2g*Y<S9Mb+u9#WFNOPI*7{@=88|N9=DVVWqlNl_(=DA0!B8+9(42y}xuMa0CkQrb`RB&ow8tO<;9b;}TVCpes#PbjGAC6G)h>+V1{slc1k$2)ydTNgH<f9}BlB*sep8#zX0<IDm2yh1qH!HpIu$Bgmi%F+UC&7g2lyZQrl0mnPu1HNe)JLwonmDrkk$M(dojuBgq5(xTrxyU`J2vr@qdVOhMEud-6jZp*y|ij!Af{#Kx*$|V8%|J8R3HYgcIo|(nxuNUm72&oriGksI>YH~+H0ktE&gYrYO?rRl*h#zgj>7t0fGq^Nj{{F3mnO-Y`-z=P7CoGLtgyB4AEMgc5R=WcFsRMnAcW^wF(Di=%l+^hQ)pINt~LXU3^W*VX3Gjq@Kl(u9K!1aqc*q%K>W+s<3YUD1|&1lQHIrH)0|nrVkP#@C^aS7z7>)ld;$2GSAcjWFOQ^O$dIXM>l1HG*^9?2qhU9)u*#5lwK)H<_}Ncd_`-$mIqtvMZId%NXL9KSiq@)K;#z63OkY9s+O<^7d}&->_!s5LFjg>JgU40GFHjW))r_vjL8Z+^SBpUjP)h8!?HFD1s^sXl6oC~u$?w|^GIU|xcUvrRWsEwTev7qW>~#hCEWo=%-l3gUC#QXrcL$=SO}mBq8a!_5(!^Q$VBIeDk)E487W~=3ED%REVR5aMph#cZh_M+u0<-~$TBN+ML}?7Cit5g2qG;vSe@`wN6^wcZe9o+TE*OTRP%QrbUFRO^{HN2)JfCJ4lg?l&}Bj97x#1cU>FY|jDz(FG8R5U<v<AqoeeLW<hq+zySh!5u6Ps~#b@>l1c!oJT6xGoIO<#Xs7s&a1lUq$E2iSLP#EC1+A7jfroqX1L3nTqwrW^gj9fT}QkdWSNxN59i5NLCZivGHW^^36Hi=*UwGD7;8p%=AZ&3oGTyL~+^f)^I=VQ>~dL$JTvY~1+AQBcPRWeDVFN~^PL!u`}pTiihgVt+=EV7%-FuRZ7tCDHThv;Ag>ulpZ2y(IQ>dxPxo#A`}eDe(z;K#z~FM@^!9L7r(LnHSAE=TM^)wM<NydSZr%F5DA^~629OQG}zR`(udkJG;N0@UMmg0-R#rBhg4K}m}hQHD<$kk?i1L8@XlvC?-vVM(gnuqvU_8(&m-C;(-aRtXbkJG=^}SwH11c?CTdjis3hzu62FkJtlb;JLug(w7$ft9+H;chpJXZ1TpXUVrmxL>bs?=9J%apoWDaTP};Ctw?w}%)29#_)6TKvXeB`@05dq*A(~{V`D{EJA!Y*7&?4P6VwaQODq?+9ia8xm5gEQd70uNyC-tE0Zs1}gw3=ut|AAX8#kK?(ry~d7}vO|^)&N@!-zpzNHwv;QMAmZZy~ISx`QqC{=e4^QHHyJ)(7kSL2WYNpF(HQ-M0gDaL${L+9yA(kp~tfK#2KjT$z<zhV^xyu}t2QxAx{+i4EIsqe6+=8p2leeD|**KVa$VocaO##cmzCjHl$d@-|cfC>p8$5{W*qHyDd0*7A#CrIkUpY0GwgAFoMr>y{7iMOksCQkUVOM=$D5wnbA-1ZZR7M6L7)r83<itmzc>lfyfWLf7}b8C6ZJXFwKh2aoQd{48Ecfc(5JtLg#EATIpNwwUvvmlIQ7@{Ahzf(wy|=iL_;@TTqt1|*txsab{q1&08Ev+hU=hMp$%c3t3!aqB<u0aT=UE&%yq>bSJW;}G45XFA8nDx&ZFoL#0+{jL>o8ll_ALC=D61D^<?F7PbEqKl>MMwzqyL}?}bB3q^oICO~fP|pO6)3Cy7(8)lfkarT!H45H;UYiIyT?Z!TYF^G&0W*%2PTfj4fUiQ!!vdJ;AB@tj=XBq30n0SxVuX3DvcT(tVV=F-&;{)%^**FG;@7{7o0I_KMh`n>HyyHU`010Ni>|@afGi;Y{ckYQCY^!~<Rz11Fvq>TSxkMQzYq#Z2SdjqVzjba?n-$l3TTs-C(X6$4QjITPE4A@f~osFz7u``q|Msyhp)HE00z)<Ma(!YP>zPeaeI3S+lY^rcN<p6bfkZBSh1RRiFwlWt`k~V5~andJ!5uD=r_p!KDEJ)0l3+MC4gGULeHUX5o6IMtj7ZF;2L!f+OzAxy@I^fhSYgH{H<4dJ6Z5s@bvbi2#ZQhW3n0w_-`kbxVUR4A(9k=Uyl!CL13Mx3>$2ERfd~7vcYch1%@3Lry^zD6nI_~amPnqK=9pD<c1D(RGy}0Sl%>j%@~}&N@?Jl7-xWLa=--2C|l*l+c_**@v*pt2k0@wpu+keJ|hZyb0@a(<<5pazBxjn`$;`Pt16qbNNA&sLo%6J$vr}t>J#yqy2n(x@L6rs+5w)#>SZjw9=3~6O#4HCa9TGp+s$`%bt>zn?m#l3tOvb60r9C^)<@tu#5;Sg-T0<-CVxGvJ^!Xxp}-%ceTBX??Yday^jo=D?h49r7?XPP9TWH6cnQNuTe24tVRtHtqs@P@fPrp|2L|KNKJtYS)X;$wIJ=!sx|h5Up5P<MZ3s~dAUM*tFQjZGs=x7PR$X`CoMpHnW8ftEXo2(Wg&Ktaq_7Y^Ufz`vCM2xA6!kGIs+CX-W+Z4b<_HSS5)pve3KIW~45>Cvpu5_Oa3kFfSPsONPkareVhXJ(jY-~^b&|lSZrZG;T5oM3p2ccki~|Fn^0K-&g-8B{golc$(M;hN5Rw6NGvxkqSaqz+>PES#jbr^%5mVz6522+gGQZBzs!bhIZ0hvd@C5N2QUF|zvRzdz<^k3SrF6VqIa0pE5pCFcMo+CE^i(jMh{N0MBGrx~$OeNc+HhwV0703+(i*MSX*$B9+N=i&y|UC#{b|cC(x`0#3yUT-R6)ft!2tq?=%f1B`CeS-jDojxAT705scVOEIx+g#h<<&sqGtDlSU?5@qkt`Fju=z&{)wE=d-W4amtI}2!2phS$*phv1CmRr?0-Zb?paswJnnJn5-G3tCAgxcAE#~Ls*X|0wv0ss$QgR391=rF4YjJXdyYT>uyyFtBa+WD;+kvwll~L~MK;+xlv0S0cBH7fR{izF3_i~4P_P-h<(K<hZjBtn-?O&O2<2efE6@jQDUKY9{y!lD1ql?pAeuk}9Vyxz^s8)5R9Sa?WxnJ4F`=GDnYe*p#1Z|q<Yx(ExzTmEEsw;56nL!wm58b<K?Xvn=63&4zB-@NQmQCzs&SuZ_HLmVv<Y?_r1ZLC!ekN(wXn=+{_q&YD~3{dSbup_6Qm;(wjyoN$dHl8b{Y+v0VTUd82?2y@8)R$j!9qRx%zF>PJb|GhPBpv9VqX`Dv%c~F^xassb5UgZZvW^<#WUs-do-+0zIqMM$>i~b5|q_6N>PcD$aRNQ+{VgNE7Mm$CA$cl#pLgjJXmsUMxR^bi_%AJm?aoOANaU(GcI_9F@P%@Y!KcCW+UE1lK{e#VPskEPE(||4`%g=om8I^H>TTjP1Kr;)=<!w+`a1LN^BL9sZnqpy3^=7e+8dDfG3b;RW)ov!PKvr7a^(7Ngl0O?t3Q+|1?fGV9opud%-)e7dN%iLEIoEXWw~&A3M(aEBua3h>aT#6yo4?6K}wCQ$@ByX=oy4g&&jiXoNodB%?<{u*j8H`($4g)k&b#zZYxbL*mGRSoZpKmsBN!8;1eZnE5#s#i%$XJF6X#I&aI{2a`iB0(7aH5PzL*hB=T^2-iunGk97YzTM#RSHcm{p%Bq2uG957-N}M)uhT5+qJ;IFuT7WnwH>?zQ9zv_Bw==kX&99u?ZV!Uh9@Y3&0-@;Y&e4+J%G>wKT?iKxy2mGVU3p39}`+n~ol~C1djd4NVylwew^7)-#RWb1MWMA{4g=@pA@2FiboFYVtw!@M0uIqgi)+l)8~;g*M6+gM{0-u59Ro_-LmrED_g-mrU90sF;%FMHW&26;>-avqcj+s1<<U$goF<(*(K6yiSwZ2QRFB!4U$j;scv%z!1}Dz;vVR(DiV?wUxiTV#M};R-d#y>+l=iCrw}nV^bXvO0g>?Pw;z&rlYPl&(hB5Zl0<>OKnvx)iipc0sCi6g|>Usiu{*m;3jJbci3&rGNymd%Z{=`VzGqVMLZ+#e&`mZq|Rq(bKZb)LHn~~u8LNUZf==8z||WK#GVUx^@k{eH}sTYAR4;!hR8}<C)}E!)drLM(~mX5yiZrOn)_Z9fOh0i?0Yn!Inc^l=ak*+{eza99uivkjA)+*9u{>p7!t2dW!yL&_<hpIZLl+!T50hrEt+n|goCY(&FRxcjGP=bWJGN0J%#(Y@h$Yz%$;Nz_4^67{tzuGKRbc~)E_!872`g3^bm;}7+LbfR4&x-T!yI`&yos%!LW;fF1qAM3|drZ&`u1@l}|#$r&#@GX#)wpQXYw&BB)YJ4LK^Xmd(ffYyLr6`s*{TZqjd$0UlmV0e74jtWlmr5isgdP$WnW7p@;<Uk)h@qhE{w#L|6!PsJXM`V+8*(N~}3x0q@v9pB*oeRdm4;S{OS=+GcKZiZAJ7`i$<xm9m^>xxVW*mni0j^q>E!Cg@}ds11o2Gtgr4G<7~*>)MLD<Gx&Er}E%sBGkhG2?GGZiq;yZ94xA2kd%3k(byLNvSaQyFC%9t#fZxh1pU3TX#~!64T@`9U?J=p(w8{0+t}xkmE)d)ChF7ukl#K>&22-Sy&OvzlH;PQV+~{CSB2x1Q%>TH{r@9K#>4&a(zuAQXLu5DE~hL_`vDd4Lt09;iEbWkX*GmmcWF%td(Hf+cNLRg#OuvmA_VSZ2tj==x0LQ0vm!lcLDH5f#{^-r_t0<?qNjS=X+b=hj_6p3gxIbs#h05zj=J(`l^{Y5Zo2?nG3N>xFP3mo4C}uU~@(*$I`@IUQOF&hD(BY!Z~^KgZijYaGJh1Ig?@6h!uLxSr9bmUhw^qQ8y2meCTQ6s=RxkFI}6((necnD6QelYu5m62(%K2ru(pNGA`Dwsp&jXt&#AyJo1S-_}SiU*w1VLqo0;Q66aPgT81?mF)5Pop+HuTLH_ndpAS5cLfkAhwA=ACZYO}n12O7<k6$2|1MT`z;r?P3WI`E`Swu(>cZtc#j0lF|8Vk2{<1hwxlzlj;O+@7_2-zQ<441F@GkL3-KZt+h!6|NL9>x<j4PWvdBW65^<4#pYZ7%bPkFaa3F3Z1h&@uqT*ZG)n^063q`%RcQ&sebITRKv^6|(08w;bJM^|RwWh>D5l+L;$)2|dc<T3|tBjQ$bwF|kU#J0LOo@shi7S^&l%07F(I{7aB}4|%}<1Re)9J}@<(oY+C5vX!s04I}y622-08JbYorm^)Ifx2WC~GAlRd6~EMhe2hltx}Du-7EBhZr9}B+Z7c*2X={am7IfSv)ncv{VfzlT`<))dL3$Hl=&er#p?5#jdPlnXY;?t3DV^3f>cQD}Vu2C%o3`$C5Q>4dq;7BYltq`<4simB1pDb)f9jDOr^RdaKs9y>6m<V_javqnkHQdGg>@dr#ySK!qKw*VzNZ-EM`|Uwo{JaBI15q+?<37(#T-;vLLpfpUQ$}Nlu5zzgn<s4^6)Qx1(BDK06B)Tg*<&MUV3FgDsaMzn2I0ByA?HxWZW=}O@jge$}42TKMUje0Uw$`h`vvqaJU1#4y{t}CMW;7lhX1klH?<}GtHrMtH2lGCaa4Mh~Q9g9|-cjLj|0bGl5q{mEncDD-9j9`y<@xyt{<w9W07)uxt=T;JW;O3>}!#E7Z*~II)`n{{c7j=C^dg$V9D}tzWUrb;5)ly9N$X_cH;kTwduxo9W-qbR6XFn|^Cz0%dg14Mnfo6%666#S-Drmb}8$hP0OK$Mkpb1Mr$CcIRd9=dc#eNY85BJ|(@ONyK=~!^WzE@m!pyxKmZuG2W2}aF-__0`P+jVup=LENPUIO_HhKj+<TPxfn6$|4k^CC+5eBR70TcKTwAPWN~N;s68f*px`z|IXqos<<dt<FQa25GG4i}d__-LV@}qezx;R+dp8$&;55*x4=e^amS6$ubQYSiR1vYcr+{_5goay7C@P}Z2#6j{B@_d*d2$7fD_)WR6p*~7%Fp;`knsT=;D(?VtjlW;P+5Yjk-P=3z<>c{vkf`vKMt{v(kxhr7JMz3L3kZ^3{52j?2Zs(H&&wRW20M%rIuSCv6uz-HOPWEA*jM#=@G~_f0kr|E$khr=ggS_$qCi#1M>$II3EA~8_x^nnBh|mVg3K|+I)ajfQeqTjrQji_Gy#J!)`n{4G+y=P9*IJ)6Nqe28uCaoyfjhZB7$3kpSN&hU`~+`WupkrJ5<^K*bibDFYOMiee%=8%cSC6D!JRvl=wHrqw33I<0Tn>}y6vQ)3RF2(W_q;Ppqleg{9w`cTJet4$dY3J1`|o35f{{v)N$ZuTKC%A6O^=h($LeaacO_-%h8fLoTPmB{R)bnVhcfxT1!ccqap+=Q$&!UAdrm3uBO$mJIf@@vOik#Uu^wYc(4`Z8n%NifU@wWQ}@$!!va-f(ppMS`&5hJSGN2W0(iF+(dlx{k7h;WuILv#~5!_OP<99-_;EquK%T1?9?i6T@NVVj7bbcRaQnjqb)z%Pd$o7GUF9DNr%1EW0Ua07d@Gw!I<2<3IF4JBmG8HohXdlTy6ohxK@W7rC09t*q0#(E)K^W`5ePk%!+xfX(p9_sqjC+v<>{)cV=mF6k=73RzLw*JzdVN@cTXTrw!7Qz))ISt9lfD{+}O2^~l37j>U&=`2rf_HV9oKmrR4_;Lyu)X|E1kAZTxKzWEf7a9ck<rt9hR*&dPq#I%JqBSg<SIWUH**SpFyTIY_9)G*ERBy<pD8d{8k!4(@;G+V}SBZB^eJJlKk`VF)h|VgQ{k<x{n79Qe;X2_)%TwY>)1(I*2jPBGWuO7hzSQh=2J7M~O4@hw2J~sVMExi)2^Uz|Sks&*^uhP%hG~9pl|6ZzexNw?T>*aJwiv{mQ7RNBtgBxlpx)PLf1R9ICJje?q7l5$e*Fx+-u=v8<1LOFH3fj&f-8X`{$|XwqP#<&zkvfjDALL_T)6;3`14p}I8q@$XCdAi?Iax7mBi{qOU0i?oOz;m;V#kx6$g$O5;TEujJChk>OrKHl-oqsfu^9+<<|WYPxxTXRZ}N!p7d@99;G$Xj6HE4FYq|ij4@?c&YUZ93}!%UGMjoL%2^%8Eo!z3U91IcQq`m`Ie4um)$(N?p6GS}LY@gO>yMj+Q;^Q(rJl(uQ`$g&`Z^pwFK#8YOGc==#i=`O+{Z%Z1q2=I&z|i5Ab-HVbbo8bzkovcn8S^F_e`nDdl;R7C9u42e)_uI1zIJ^WQc*FaL1`q=@-*R!TdKV0tSn*ENPd5Y7uzl+_z!JMCQoN1>Sqt_W6Q#^tpM?ns%kSJP`!_NQy%LSM+Mx+-zI8EYeMPyNs7ZX&+P8`Q=QaHeT`7sY`*&DNBtDS=s@&E0KDp<oO6s+;6=RYS2GKAb%w_T0Uv~NCkX80d_8zGXUFk{J#(5Ml7Q|T-1rO8Ot)FL;+i!MlGQ%nIf*y3j<L0mQqS7Q<-vumkC|^zq`T%ivW!Pg#dR>nVY4SmOltDvTv*8D22YhnT?_stvR3&r}jN0<C3C3_LyzUKi{A9gBom3X=hFvudPTxMmcxR_qbWNXp~eeH)9E%z=+UuWif2pi{^pErfF75^iXwws?X&KwBD_}y{|e-lysqRO-N1i{+;@MI)yT7n2a$v-9Rc&9}AbKPux*9?OGgj_1U-DpR-DeW^uhLm94f%GGfPx?<UK&H|izDIyY~-^|uHNA|ylvx`C3|eFUrXC|KQ7bSo~^@+bDmBU$5QP1Y0o4$f*|x~3_NEAO$Uh1tKEE;$&@qIhDV<YuvMQHn-2)T&d>+3IuDu8#E+idAaqhX;|Ip?bPoR-0ch2*xZlTuBI_3<?4EwGY@{RsFC2su)XCTt7eB{z{{Fx>H)%7uK?Kos_0FWa|bJ5?+j_Qx6a&zm&^=L!=m1d{r7A93->8i^*o<8yg|cUW#8PqpB~{>t^lD)iW@FGLZ*<{u`Ydy?4e{BM6AEGhRAAt~3s1*5`WWwzYmD98QlfF5TR9k~047+jUrNt-A*h2@Uh3TTyyf6}94^pj!n9M08$BN1`y@R_b*tzJoSr7V8w_n0hzydEd}rc-YX`s;ln*SNXZ+o$1%v9i8X($Hayu!M??L2OuOshE13~;yD1sX{m(60-e;W&53WOUxnoR`wQo3=QmmTcQw)y7iaH`WfR}bSxhT9=?kp>UC;g=j}EA`duBC)0&^e$3=9Xwgp$EvJlX=raNq~jU<nqPB*_h8S3t~g#84nGKmafRfCL}_8i1K*Q}wW|JFp3;<|Ocno}Hc6reO`>vjnN1eTQ^=pp28P?JpGiG_1G&kIh4znj>$Ch)}8@wNKifnJ(@K{2Z6JV@<>Fg1?|9r;rVt^&SF8Ab_5mu}yX-w?uBfYZV5@@15cmWQVH#3`AiJhy&Xqbw4xEAKFCm+F~9`%NEhxG915Q-55(Qn$tyd<TE|&c1sSIWNAO5xenxOFmji`?w{iI#D0j&dIS?QE&k*4!4C+j?!Ah^qgdxTpv@+irwr=>0ttyn{=*1pl9Ez3FyiE$FHsOV>u$8OOZz??E?av!@BR6L>5-mp4d3g;*|YV7C%%_5C1Dl--?LLw0P0)MmWet&2r&|RFz}9PJ@5c~J@uR3?(X@%p)0)}#)Df5qg$O+!lMhE#7)T1-P$~StVKjTn9|%JhBq0wiV;E~7v#q?HP4)}qjwfgiht;6Mr0*54la#>Z)*B+{SUZCBDwnari-Fb#Fr)%E2HR8YFwK$X}a_w?(9QX{K}F2DE$i|$YB*>=&(`53wwe~0#{T|NrK@cM*Zmu+h_8nXzGsJEPh9=#KOrj3mWfw1SR)<c}8DYN-I~rUao|>ol?f4Ds4k8(`S>LlT)=uxA6dyvY2t3J`ztsh~SEg_w?RkeHw~5135s9sP&gQI}8{_D(Ye-tS&%d6>zu;q6&AJ#Uf_1u%8z$rL2W4L2&^z*L8Am$z+AJ!b@P4AeA=<xm(2`LLewcOJ1e)sADkA!xm)qSwuPu4y^63MNvq9nAMtU*xy$mfP{dWkk4Q*V<^i?Ij>?l5<+Tggv=?>hiuHE;z$!>XD$cGvonyH&H%LCn4Ba71q6&D=%-!53Sxb3j=c;BffjcS@EhYU(y*6d^+?0x3x8WumYTzw=Hzf6&2q@se>r5;N{yK-UtH&CM@M?-l(GEq>%^}xG-8a!SzzR;byVL>Y9(+XOsn7P9yi*2UQeL}_fs#O?=qG(MQzxd=vpfqf>j|>>y^b|Tduyu3hE-NIvTHJLPDZJURijk8k4N@VnBp+R?5HuR6hVjb;L;yc8`wlKPZvQS%qUHO=EfhHfs9xNk95_L55~t)Z^<1EYWn!u2DFwU$W!zvIs==6RZ5=w81Mb6K|bihCguk>A-20``IwtTBN3sznKr9W=hu$tpa0-)3i!btorqxSSQ+o<UsJIWu0;??<|!e;$%b1=g2r0S8mWq&T~*NrWpC$OZ*^cXDZSK&fOZXBfMxv>=sb`B6j8!b+FXnbWmxc)>5VksjiFj447PldDnC=|A=KhPIS~rD6fT`(AeINSSs%`@8$I5LvC)8E)fE|!v-F{-8(6wh>L(70GFfGsaUpC_ytYrxKXzoE)F^d4B(`MjHal)Ws$HF?b`lw_m!=`E{ZkIjL=y+Sfl9a4I;*m(!5yO8#%mqSX(wr2C;o!wsR`P7()y**J^60K_4wGEgMjn=1tJhk+d6MJY#!Zc=CjNljsVqy7w+-dH8i)@@M1LIScReSuDj6h6Ofn?457%)rN5x2ZA}REF>L|Cmqq~rTwO0N3-{byh2`s0G*w&U}Y_84F#?PdC8Mwd;xwo3c{dBb^#xi$I}|#rXf{3<9gj0W`W`pxsZmJG2wf>DzXXT-bAZ+?OYUmaoQhE8wY-{9vNRn|Ema!hCbP{7;AbD)Ko8sgxnojjFB(68ow(q&%HU~31*q`d&$H+pSPI<)LCf>mGL`LCiLQp%$^5|T^0hyu-pjb(Yj<dxFF2y((Fe}SQ1}=Q;atK<L&F%Bcrr9QqI($Twp)JsU;IFUaN`t%=w1m^Vk~o+8PtwLm}e1?FdT<Y>fDI2i4YGa#j=Am722HJ{WJz?J|=ZmMu8;0%%X5IodOiE_1G#>OlH_Frm@|{mu7jFPqpk)e{qaFd|MhI%+SAJnzVXZRL=NG@514siBrrRFZ*rVF3W#nW|ESoDQ2iHnb!>m14P?q`-6<;8Op3{NTp0+d9Q=swh`Q$Ecx+8i$PvbIY2}=v+s~)+2^+*UY;SczHue??h(a@=>r2@^NUZ4o38z34a)6MLQ>nlN7`Kdce_v)wVWHOUQ_^Y7%s(-XlXOFd8;EW?qMtT-z`z4%H9Z=h?#50vCg5uR;DrkN)HLiLDOGwF}y7O^DJZJU3AJ5ypR&PQ85#$x3WmLk{Ez+y{x$oTt|YC$>S=o(D5%FF&1ndzOFr%)<)?j@lPn*Y$uC0(P+;Pj<xAB@Xaw4?BZYrzTRx>y=fSAF=S2u@ZY@zlxNXA4@%$2GLHW4I|h8k#rsGb&+JEB?G@hQTY>U5wq%CNN!CsRdWMi_KvG4z8AMtV%phe8O8E`_-f!IFwA8Y=&NjhH>-~ceF9E0Gq{Nsw={EM3~IeRpVk6Zw01(kTVXWe>jlXLNKi==2Kt-fCXRPlm&F&`44);t)V|<usT;RZq<GyU<0%z1DbmF7oN@{F=hQ;F-wo5~I-PHEpXLD&PMRR)4yvW)%*RXd5eJ#H>fsSujW9!I67!fbqZ>-Zr47Ffl%ivEGm?m+%lcm?v)_v}<g}7Jao*rVICvDyg{Z$$S9*ACdMcz<%YOp}IM6U501ElA&K)0JTpDDEp2V_q((#Z_eTH|XEkR82jR8YNxLJ@nXB<RbLGBz1O3iou{sdj4>)k=!r>GuGepX7!LW_#6Ppe7BiEEPLb1Bd;bfs8YNV|ed7g^x~sS--cX|{vx3yMq<komOOe}CIDLZYOQS7p7}0fse!Q(Q)=PI&E=f}ZV`$`<{6WE?w}Cp+Y?^Prvfo$oXHi~e6LWDC&`*R3UC`J#~Z?SUde?_OJHlH(}>5il}=2ILc$&JtP2?1*-Q@eqV|exdnp_-4j1-iyWfiSxm-#fhdVJ8AEWV#Doh9_@(<#*6buK>R&pMC$^#@F7|`vRFFp;rvwCk-t=HH@cyB5HE#%GPuA4;WMQO40m6{Mwst96%aC!@rq~Uu?*vS8TP9fr7GvI;|rOzc-tWaeoK%acBaS88%CXS1p*KdB&b3n7-Nc~kqyXTaw|+VL0?ZOt<DhMBB^E%44lQlL-;By%?71io0-8%yG48x1MRJsBiqshDPdhBN2t>V3sckb^1ay>Wvpl{)cs<r8}0?1?Eop9&R3v8a$r9#F8?G(o=*bj={RYpDk5<GyR?<VyvqzbKe6&|u04_5pK=r0(VwE5C>}|DtE&11@D#c^y-r2>2_FIgO(bq1l99~JQS`v*V0&1%R~5C9#nk?zmc{OR>AHQsO%hdH9v>l9Q^}{VAd4-l{d7Q7FY7>H8;sr%3+Fq^fB)mA!=p+4v}8_7l4m+6DH8Vs9Vo?%_!YRt-?S`&9f95~1t;&E6!S{2%;Ybr)yFe3%n>U0Kx8g6F3;hKf-||e2D(Q!!Z_B=USZ$3Go|NIYsXNcGC0ooHr7QB8zH#W7)$SB*(2_BDMdKzo@RF~r+5`=6GR5>4hk^j>?CXstX%l0o;@z*%94QPFLW96BI5{oPOLR4xeO1~AJZ^3Nk4fP`TdQz9EQ;)jt;SEq=IHae?Ln-W|8Q=jz(fyD^OV^<7q-SAziP{Wv!4t?`6cHMS>!;ya;4%Hof3chuQr<lEjfPObe#k(KBWp7nD#Wsqqn5hMt9_eq1J#ywJrKTOc-oXn1~Vh=(vkK`txyE;noz2P^lZZw^>5FwN$BxkTBuzpnVSCB*GLOel>OVH2>Z)iwE|gPx}IHfM(sJ-F<sSQbQhIydBFk*R-M-O?obA()rUgHj@SMggn{sFvU*d%~9YcW#Rh&D?+SyAeJ8y5zyChu6#nRy!V&a!Wy4#SMuHT~}LH22m~YETM_ko?&+3Ro+fFmrX|Y%)ZmkLVupAy7b^%@c0+%ItZBLqEVU{QgX8fHaj>&w`JgAezCb>7xYd4twqp=C{ZxCy6i?feG1M<EF08xqzU#YEb@3*P_{FCLBD`wVSH_lAP=djq~H@uiLI*jyK|B9EmCZ!T2ixXsAAS2336z>?48S&b4!V1`$R9S2y3wmK;KVa)VKwh1mM?#MvR@Yujju@L<LZ<kqBN+d38Z(jFoJKUuXd5C#v^>na`MAgRJw;Lo0CgM00zp?^B1h5t2t^*~Do>@VR>-LFrP|Mldipjnr~#ztRk-kg$@U&J)*FDHJ05@fabgh&&)eF}KwJqu3&Mn{akPN5%Oe+TF$#+Y?Tb&V|{tOT-H&DUroTO1pRr`M*?j<d|UodVG^QG(Fy=Ic{fW8754)?$gl+>88Gc+W;TrxBe0%;io5cS%aDo){=K+Ed@9XygFNgj+jOgQb-71@OT$xx(ANwUE?@eY5FxXuBwh%hXDtN(J(ze6k*QCPw-OM8+RT9YDxqVd(M{j^+4_|YX<=al^_au+S-cE+=J%b|FT)PfY9C;UYO2Uwy_pypR0z<7P73bcEzTtl67O406Dx)IB{6;XvK)ix4BUf=r2iLl$XI4@E3#2L7pf^3%mwqDNq4mT|WIMT&?tgxx}<k7aSknoHLVAL?g$J*_HqWPIw_M`iPWWUaAPG)X6ffF+!}|ZRdVCes#VZzZc<PQF3==2)ZV9kzXbTaMX&;iuCU*y#8W&Zb-x*9LgX)Z8*0PE@t2VPTK+8t&yVyjmpfP`~U}%I~N`peNdh0z$j{bFby`@=*Tru-bF9NMck3LbtNcGS+c44Q%42+AIItq2q(MT#8BRLdqb(NS*=>a;n9Cn=S;(cHgK|;n#2*CoN>k=@^it3*N;ZKTxbRFQ<&X^46yeEARBHYu8p`Fxyro;7_dN?B?Q+p_|>CSW(;s?-P-nN75LI|?Y5)I-JD{e4b#ag3|H-xF%mTeLYRPj6&KiG4cA(7r5NN<=Y9`iB>pvAsuR8PSm~DqhITtX4*hC}v2;7#LPp7S{lnIAJ+f(E1?ZKdnyiccu@|nj4HJZXk7(RfGuDbLB;EWn8_k!Lx&A1#q@>@MwjY$#@`j*}7&bwzR$g6d9#HcQu{m@py2vZqi_vckuABpyw>uZwNTULJRVs!FYSu7xli)|^28)ojqq-d;y8W}SNwuP7a!oNPgbKhh3RQB<xLSZZnaf;zyz-{xII*cmu?)r|gQ~$vD5lXNQ#R(~G>6U>El%TCWnpBj%8^Q2Fg@-$yow69>_qIVNC!h5*fZ;|g)zaW)R?b;`O+E@;ye$n9`)YRD)`%$)B7l`ljQkuUhN1!^{}JxQh()D<VZ8_`N@UF?OG)Q<YKYAzs|TM3UqQ6IBKidVt{=qAToR7$wl5ILAoHDT#ZYhvJ=hhTB@B&7rX!(eWMu;#fVFjk`z`@1tkEvgp=k$`{=&rSHq>CUU+HAr6#&gxAL6RadNkvcWifwdH)I-Yb5|{kvQ$Qzlt$j@v1j8M2uwHM%*e94H$zcQt~&{)!n)9a?>mysG!ryUH9YCfjqWm1UE&mnD242Lhhk;yN8r&tnH3T_fp_T26@uIkj~z}J;yWKwLKS%-W)G~as9wVmb0z>-3CYxc(CSVPOTfUT1t0-hR1FVHR%=i-)xiso(`L^7!;4(*z9^Uqj-i-@NV1rKF4g&T<y+?LM8y}vJ<v&Gc!Oar1Ht@N;{vM9n+gC?88{uLU=bD*+WrL7+5*C>7k<sC`(o0=}7_Vo`B<~J$X1S@%G(ILScDCLlV2`<>NI$oeJqa?=Lt7PXGDkR2AY~{jqwS^Wh4}lc&ShQ|4vZN7qLv35<5d;pV#%kSFww0lPYydLFICi+<a4V=i==ZE~zJZKa%aW}pUwF2G<fhQlYrIw2T#?3ajDdd2-c&STQH&cGu+jMy5Fq>=_dTpgoOiG$6iezAmItZ4G#8v8(HMoQ!GY9(4tmXv6(>J)CV!mt$gTRC_MbUGr?ZCq`kOU=tbLsOxK8y(MxVEc!I=;AJ4(+JGxEXUi$>0{|h*uUZ&33$lIP_m5%)1nAqyfvO9eO`+IhGV3Swi6UUWVTR3_LoW!f=$`qV{N%$(P^k9bW4=G0`1}$)oyn=IIO|SrnSL__gsvc)#iGG-BFU?w%c`uxf~3Fj(4v2&36J=SRrW<G2|qRYfw^R|HgTeqzOjt>*2VuFW9g~*pkB!Kb+3VGg!pq|GrQ_2hIBy49K087@ctQCJ~s0ZiR2V5*n%`65{yW8Zn4}Wh<j-Icc}VzRMLZQ9csH0RD?cx#-oZCu02C@mExph^@jsZRfD_0h(6cCtShz>jX+m6w%vjz{<g`PSg1UCgpr3qg*Bc+*fRoo0Cxk4X<EHhmL~d=XuLRM4cMasjn*U=O6uEUrsF)8Tc+2r-JD52OPm|B)JGfmf*$NhSBa>?{5eFrht&gsZ@gGZZ+m%`XcDHt%EX<Q&63#+NZW$io8(?^s+(iR3>=#WTi)aV#?4=%cgtO&%(r<2w&w91=EoIxwliR)vw;igCWRI?4yZnnM7)5U1&uzHdQ&vLki@u%8PJ8Mv=S$APGTG(&`Idv#)PN?mZ!i5OMe`X?rQRp^!$*$WMCnMTaa>AAjE5!J}|w-sD^Rlt^A;%IH_0vvtfYRC#d>+SO3sO`J-qZ@?$e&wZsL@;<hZ$v#9hVSeUMiZYHgAQ08?@%@Bd?wCdZ)WPbAkHa8Q<)Hk;6SOJREcJcr!rY)h8)f@H6@ZJU>oWu7+f{d0IxWtonm6g~xCaM466?i>*VIs7341%vI1W6R&i`InqC?(gUIOnRlv8(}+PtH}>x7K1xfns3#ZBs}GPSfEW^3c4on_vZ+^uhhN2C03)32}+&|gh?hb<b0fT$WtsV9rnn1XH#HWKosv~xO?q9uN1n-51#1evR$!s`&HP&7(C3Klkf1<7Pj16*yYkxW9Qw?7r`zZny9AlG$&l$Q?l6B`(DVF;St3l@PN9T!Ow=LtxQAia8`lO%XyR|{g_pP${*&00K#kNSW)?TU<~!q>wGwNgGDAk_t~?(nP9<|*8b_rlQ%ql;<Rx5@sEQ}ga;RDo4^l6u$0j}nou;iT-Js_511&*xMf{uHU^y0te;>N~SPK@`niA#lu{W0Hed>}Uc7n+>OTKE3Hz)<%~681Rh|d490*#{Cft!3b1txm#c!X;JN?-46}~eD^K)kl+?;wdh|@WheUB!5gR|<Y($H!lhKC!Pf5cc7t%tI7tW+cE*?lVUf<nEhV(5ONSSPf>MY+$TAO%M?WeBG*ULojciSbELQ3<6Z|?rls02FV1+nDUOHtpId^nV7fAioBi?~hxQWBy<#@mj>T}aSiAgui*9+&QJ*LhE0!@e#UF1YXnGMLe4xpX&bk=W*d_e(sS;i0i?y*xR4|`>7J#r^vVQ+KbB5O>^1KHyAyRhXHk3V*HsNzbcxrg$FgeYIqEF(iFEX+VQUObFGR^~S^O{&-gYg{-0`~n*kd<|yaYaaATNjB-TxHt8RJXwuk?r}k4>k5!ic7eY9C*CJ>F)HY%2otYz9QfO;w@Ff@o)w0dJ}yoF(nN@?vDE<qIqzwi`E^+BK-cAkgvU9fK!93<9>uV^dt1*l1f@H14s<wSxs4rsJ&v`J;BbU=LI5LSps5mH-3yf98*om|0}ux{Q=kb}2=@UmbUxC_|NKdC<S`q1xub^HBnT)k8fZ}vCpwBIHX8-@8gv45<S-mF1_L;{)LCGlc^Yg*00lKs&~ie6p4YZ8%IByOtDmW}=@K0Er)?sF$_8wN7@ounhu7X_v**K#dTRm+<^1pI5MlEuU>+Sbc(~tszlR#O@`55B2hRJS-4b4J3*fj$Sy)C(90}^lI&B~<t;+f8nPOucBXp4KiKypefT=edBG($!CaY^cMV70$ng?R>e>7Zj39F9e!umGTV~hoh%}A>E5N5XZmeH|WtNWIfeOA4Aqpc0AUp{CS-WAm$=0)*NpPSxtRA#q|i2s0H>rVIgh=YR<msAk$rbgp_Z{9%A@l*NF+P#p=!tY&PO%Tx*<V2XE$7h==M1&uNUZOxhMAG5rHdM<_In+!S(^p$6<MU|src`iw#Xc(VHFsiIfHO}^5PUZm@#4gN@qSpbur;JAwo*!H+Pg%+$<`^Bp|qZ#!c)3#3s}C5;$(PCs}F8TZ3sJSu@xa>K_m}Vw}HLf!mC-LxR0yW;JE2T6RApwEvT^t$=i;e`jU<99%xQQh~iiPoV#tbca>wnbYBiJg8xu^G6Uc!9syn!bII}MuJ;aIgn}xPM}m>gS58Nq(XglO(`2$jgGY`>U^bO@F52X35bWcb@L>v%NL-B7n^Z_^t-pH$y*=5`mvb(sFvQ*Sd9^e?K)~~EP$pL+jH()OJrSkQa#itHS_NMFP2#^}TD^S{r7&jTm9SXt&D$jSPziAi;Iqs#{iV(tW3hq)21{&#-(;>99U*zcfFx@va^e~}?P5FvmNHJ|#>HNQO%DS=&8%!BoN3V3M_3X^s1icJs~>Ai{LWw=sG!RQ$RnI_kGd_<n7R|%l<D-er(s69M_)w^*wyGRAwLelB^L;1YBFtj<}Ma#QoMI6Ozt&MDZKTU9nxMH))}3m+OxDnw=@^l--J0u%qCsStNB+9p=cY2Rr)J`<3qYOdLx?3_SGK_mT`z<rJaKnElmXhvOZ*#3mdM+B0U!szbIrDr&hyar<g8|-gIS7Pl6f$Q&8_zgd<&=Si`%aEs=Wc6`NebYX_;aTkA_9m=fhTlK~o`C{;~F8z+CU*6d<d#0UMkeNX>HpN~(XFON=*iW+dTFXC!|9Y`F~EvMqcf$k}qd$UC@D)is3rYri(rOW`5f#D;9e<sKviF;Xoi<kZhc+@s445+`odAe)B;Rn6|?0lU)eNE|qQ^(kyr&?{1lAf+-bXqFxYb^m|MsYb7On6-`HA0JFWkjpmn~eaAkt|&B5$;R(us%Of!-xSK0gvdnrjE6pt9A3Y&7fFXkw`mxN%O3^+~H??sQJ-mBMzf{x+yp#1hVu&-%Tr#Qb|vE%zfJ5wd#O`?IU4!go?g*GcNJa;9VnPuq&3$)iV1P9KVzMq}${cRh)5y264h1^-9PHha|*(Hl8iphnj3afa+1F+M%b-ZCg`FFJ-Lg1*{vE?^YR;=2fe0Q1|>xIiL4f6C>;9cPuRuwd7hS<t>D5zwq>)3`et1?QOn7xpLuaQ*t}#^=f>|M`9$uP~>f`c4`7#v@yW}o0KZ|in9Pf7U5=lBqzUzm*9sveSDqZ@3MpIRt|2r62Fd8`?7UNpSH?m#N>$^Wjb*Pfahg=6$+T1TerT^h3uV0=-ykmQeW~>?6(`>u9m+sIk;+oE0R>;ALha2vXY<{G3n6D4EB`v0}QP&$^Z(OAZ|$^Y(R*Mek%a*a_*ueqoOIUO#SFt0P_k=KWfw!h?9D7G$djyYXFkMUX!se)tTEG!*luzd5yU>EEUa&$bC5T`jpzFab!>#9~p(iY=Rc}JPI*1bD4p%a+pSeXW0y>m>>k04E$x@+>MBDaW9cX2m=&O(MBVXqpBMHIVhBnT{g6r4G<+3QYJ<CLodAjdUg`L>_`ba5Y^r>#NoOx$%)$-WrV3^k>9qw)u^`buD*6cU2uby0v5f5PB9N}a;xkyG_qsuJ2DNb38U+Pe(uqLUj;fpEn|E%_pQTJlEqr2cdRz=4eq13hH(99@XeX8&@RaR$DxQ*^M$sceZ=U(>>(XOKn^La=XRWgZFW|)c4<>BG0zfx8<!{aztq0Js_Xh$Q!;v-_5|`IhZ$z%rvgvn3eigD21blwq#5|=pVhm+QsZG2_w>ekc(|OKJM`o)uM&VTSq<0m$J7)ZElguEcY=St=i@HiHd%ejTza8f;5ra3%u*TgKiXfxBQI5X%l0xHC5FB*-MZW&Y?PS*Sl|Bi)Z(E8AI5dqL>22t_l@erqt-2l5zqyn;OO5%X$1EEeqqY!07Ni$DiMwMv+>ftfgzv8Er6wpSMEU+z8JL!dxDjzYYsMHv@J+?`t8zz_OFEj5LDA^5AOUXuBcf8pQHL`O*$|hM57yA;P~a1c#x7x$KRvZ)5z0k;3a}#Dey#z9)a-C5N%*pal$n{3A6$dJZfvbj-K1hbHlOsw3Bd-Xd8VK(l3F@y$li+YJVP&o7O``JhxlKx%2|ydjeV$A@wJ=UL;(VV%TxNq=0wOm8IYEm^1l;1P$kKNybP?Zs*<^0@~JrjyN)?i8htkG_UF4(HtWy(M6*=lbMAC_dcL+DIW*|DC)@+>wu3n9FhCtAzz586Tgn4`7M=T?V_Ydjj}&tTm~g<Q;~@vH}I-BM7j2GFK?H(Fe#f<K<43^2m^AdHzixnwoH`!bT3pHD{bk9k<w&~j_VZ|65fOnxxH1oBIA#dD9Siq1&J4p9le9T(-xoCp^Rt`S&DIrXhpYgL9`}KPp`3h)|>gsLYQ%fYri_V&~P6<iKNUCPQ#+h5PpbQyYf}@D8GSr;igH;6#UUDd4>A})&ax2z-W5ER;d}TtirH|s}=oY**x0Kz|5UI4J-5z$sqa>2eYHzSg6+CqeV4>Y46%Ab5MC5MVlgTF3GL@34$~}hPzWnF~!~^FswL#KNl++WQ?VA4({I%@`ZI3ARBGgb_ZG)rN}#*n*<s0Z(rt>>hlOxZ+mur{Y^5jC~{HUqS)uLrV0ZInMg8dOsVlZl;SGxO8Z0!icS$bkiA86yz=`qe=J56?ZJ%C5lkXP6(|^oNBfFv`Jqb`r4S_C?MSacuMIafWY`JeTC}(}I8+<T1I4o<pl_F=UrMH01&M!cT?^b`+Y5V{1MZt!N@H5l4RY@$rfs(s<&pY`giKCRXRSm5PEjn+shN<4!W&-y5vre#FZbQ&8>mS+i*MMU3JtJ_rHj=t$K??vaH$hu)XYd1a2uk?nJKy!EhAKj>$NgoYtjX2K5yAc2=fY{3A^@dQ|=gcJu4rj@*vEW2uSP)3VtAz9EK{G`qza^QFv|2oR)`n%(u+c{Dgbs{3lc71OuD?=U@vd5l4&~XaMYmN|$gH3isrnl8prn<S&Xu;0)Vd3=s3EIMwED+JdnqJZlp+c^=th6FGrNm1e8}0BS<ftir=SB4{JCr}QWEii1oJ_A9aZNdfRsxM?>gwjxPW4HSLxl{h6m?z_jR08%QWJFLRkF3V3{lfc4K6pbUjW3-FrxNdSsc+^r0Kx;&$09ZB^tb5_RG(?jC_-Ype-32>W*vD2kky5%bxk;CPCbPF)DdX9-6_4x(SPZ-!cri3$d*?G-(ShAou)7cgP>n1R$0b6p9bEpzHa8r!r|W8?1375gDJp02#EyEI1(=E5^!)nJPTLTiHCS>{PmtEQrc#F{5}}Lg#=|61u$+D?vgS9aTDAz@4^UqkPO=<5DeHFUlq>m`e|+inJ=*|S>NV`uZS*fgyY4`Fz$2;Y4UZ!tUjcBqVl#q*SXt~3+OUXf4jDju?mkvlhxqcFPuVQ<!+E$dWl``sR%9a&(+f)BFTh2)_d1`&Fz1C>7ChL2168K!^x}8+va~(G-iTB(TKOyWczsPqh0CIHGecoL$A50%cvf5_gKp()`!~keGn<N|qz!+Vvy5jv>}IM#w24@>$JvmcQu+pg{4zHFm%N>o$09%on+)*@lQ785t<gxrNicSMkNMMa9=1^fSCGF4qz)9w?fBS`qfTgeHgWSzpWoRC>DmPqO<5mpg$sx7E>3LA$v^Q`EE>JE%udRvvRhzgYjYhzO6JT)($)mVJT1}t2R=@Z>}Y7dEp3SmBh_}6X};Y3Wg>1tD1F1%2w?Thm2F#X1sj#3R0SGAt4t;b1LFx`;AhT8&JZXN+D7+XWxJ>rxowyxD`es+u5|!Wwp<xeMJ;h=AdRg}7*2vdm4HKK&n+9({jDuxlQgFpmi%X?6(Bm|@kO(IM1D|UvteF9u79#)J8@$C%;q{>)Yz(C31HGc`wZJp3XkN|&M#T80d-YljK?=>S=TrUX~D*luJglAeDU7fpJB+CB})1EF8dhf#0IwuwlLHif1iw@H>{jG^9=C49=li6O7Qea`BcY*VTy%nZKnWCFFu$rlu7TOi>Cy$waf+)@c0BCPXu?_UA`7Zbx-#>I7&qKDLI<|m29IrKFUmsWwzEsQH1Jw2HM%Q)Z;r2Bi<zTsx%~~^JjlsvT%UFa{4gOwfe>GLaG5OgP@`*F<j|{ztP0vQDf%~dWxck^7cDb0$WS(LAaMK*5^Rpvn;jGr|QagHQS=hSS9V}J10qvVTGq$cY0rhS~W)$br1Jw*+i56jYT}63lV1Emi^5%W0Y#Cec?Z^oZoQoxp`z3=~tGR(C>`-i@wCvh&aL$mh2l3Z4HTRb8M(f(b*AFkp0y8o8!hn!|cJM8g&=gK37n6mEFw9cwQ3bk7E<ZU8Oht!F&ZS6#W7^lAszz5O3QY00000tc*6+RA4^vK<LzqADyli0rkc1o0+}r78SMMYX0@cD{6NSYi0s1IwsF(Nu*3NWj3KCogiGE001fgaH#>D0f7O{QPZ|Vp*f{&UNTDb8&8E=ZVLR10`u~f&k&0P84hf0R69W^swG^@Sj}u^Gl~@kEkns@5>V!bE|~?zV%U`CgqE{Sk4HIMp;3^=+}-7HefYw#?5YmJ3<fiqUd4)7-cxtOOlUN2I~cpV+!QlQvja0H%|-KmQrfd3aX3Pf%d9xeX-P(kyiX`wse9cur%Ld5v4~=BQw%#XX;t6C>H>r{D;rH2&!>#uG+XDkXJvx6$O37FD_Es{CWTTiePz+4R5&*J)EQD~T->FM%4s-^jW`^SswYHy!p!wx*3C)Ns>(2&iCHa*=1xk6rWkfr6iP6~On707ZErl-bZtBvj|$-7dTvgH))BeYXf%}v)r>G1iJ47RDYH8#2@j}!o^J%%_?I`*u2!*2Lz``BQ`0cC=%Z~=uxCz>=i=FDJaaoQ^a~KoFQIg2hRfd^p@Zm2MbfnrVg@Sc(l(=s#?;KYyP3|EXoiHq;F9Sk5}^bQA`l#;o&~8a7Hlo65Je-zG%+?0pHyjzM)a|fh&*OUreO+%xNI~~An;K@W;y%}{_U0r#G&$IJ%CRN8$n?NS4B<;VS@dL9u^@T{<jj`a<Thyzoqe4HU}6H%M!OC!C`uIZH5xLQ9h?~>U1XOR<rh_Yg#PJ&n3z$op)?9ffUrk>7#;O!37s876h1DPfpTtpFA>stgEXskk)!n9(++cHQCSLAuZX<=<Z+p2AX!Tse@%CDk+Qh9-r0Hk+KS>VMKOaCU$jjZe|~}j!4qxIyXTUBeAPt0T{LI($0sCA_%0Z8iHAA*As2qwr$&f-nPDNZ_^_?zW2UON~Qum!|&rNw_7ab197tYo}@+Cdj1mK4-plOQThB%rno<OT$K~5;~^5Q=$mJYTvKnku|dhnIVSD6#g$!}<b&1ZK{Ma49nQ&LQt2ah%P5(^`QahLP?NxmybJ7my9J}%-h_aV>R;EF-V3)qMEEbgA6(y}*g*mtajmtzOU|A>x|HgTSr1FTLyg3N4MF-nsE}WGUfZjVC2@2%uI)@FT7{vVRgdmS*rN{gdc<QGwjoI!7H2Z5QPnKS22F<v=|<>-EteGyk>X&ym7IOZ5hO<bsdMWvsdC|F#ICZX`+HPwK@?bUg1<8ft3reu*SW8^q(DR;--~2(jQ(+?yE~MSql6LZ?<0v(A`WL?v?72yI3PNgRLkBO5lMgSzZ`Hs|Aw4njBXvql`%%z-762}>3;=Zxf+G4|MV~tIYP<LC-$Ad^$4W3-6Oo`!MLOM_HGTIIp^+zOo{`>&nG^^e);}0PjpvN@bWL(K!O+i>3ioED#(Zsva82`mJUsAt%mOWU}ISUE$2m3=TME@uP>G4gQ$X%lGZ+)rgIVPx9;zvaXBs!e*b<x9Jd!|J-Tx^Qh(R2!k<*I!dw0rBF7}H{C|h9Blhool0IpjXi?DIJeGJDIOd0PQ-}a&$uA`of=^bX)DRI)ounT9>Xuwaek=Y&3HRO$-*S~5owLF9)%^LjU1m2`C90~>pE`i}Br3Nj0isG;r})L^0Z?=5UY9JCz47an?48P2)>dU6`X;`S`uJ#lht{L(K%v&70u@u+-Ho(ap%oKKqzIZ2^ei%QX73~$<91)gE=qzZlTVXpdJQOsk}4C!aRRB7Q8ru`JEc<JB%!pL+Nk<RoI0P_Jz>B6-~rl@IY~GZF6oLis2~P(Wn7;NcFhS4<=qD<7D*dVW&$G<g<RDD5r<@881|V^1Vva>?N+gFd%ey<kz=dlMf9oKt*7zcX9Fw@@@0m0iUM>*=AMC}Z&}wT7|B#R*>Z_;f%x(qV`V+xKpg<M$==c70m1LY4V+X@!p)}2c)OqNsw7m$S)uStFgEi?)=3bK;Gh|8A52fTC6P!=Xk{at;FuO#es(~>^63fbCj(2>j$RoU><m>-Rwo|5ALRT;$jxz%!Wh4b*5q*1q3b{C{POj$Ltk!nDN(*y#HLRhE<RlNn{1Hy`7idv1qi>`?aeVt?DeEAj<50EA4d7i%KLLE-)Egg1F^XHKj-J8PO)5lZ^}vhAUjVaN;B7xFT>oZ8D%jsEj&gnCb~7M*d;N(Dm5$b7I4C_5W%6ktmSSea+PDbPI@_^v#2zBhjRo3b1(oD79tOb<KcKX9?r5DQTqY(;Kq@YoCuf&&cOmHGR5(XV;r!+00S^EFc@eE0OpF|<kPm`m#Ho=?9aKbOSVj$#2(`x<L?7hH=1lRkUC?dM^<O_W_4@No#<0iW|^7_U;>xUf(lyR)8tuPQdLao^frW0Kvjti?oFOJHr2&Xgjfn$gf#`3Og`vjDcE8_DF7YZ;xoU50gX@zv32k(vs2n}G+jwX(Ir=YrV8O-gAzp$qEX%tg9mU+uCi&B_wE#RV;B*(S<kR{eq~auDZ%u`ydflpEZ>eIU{pqnQc2NO9p9`NcOWLv-DBrXG#h<k&9Z$ERiwlZ9lnT`5`u)M>xrVth}k~!M#}lR8}~&GZtT;{Hk=MjpzRWX-_g25n=io0p~$E}JMGS?o6U*UHEcCrM|r7<^|I&{%L?%lDf7i8OFvu8gH?fm(e+eQL-m4ZTn6xUj7)+wQLi(uJskOCOH8dT`E1%~WgYEr%dbo@*LG2@v@;LPkTj(-x>dS=wnlLpvgpYMOONZLW4YBcRhusas);7Te$IV3qEI-9>T`6~06Vcbu3kXB@EVg{p-EpWp>Inkp}23W$uyn*9vU`wCg7Afm;kMTA;$?mhcf9sw%jwp=t0S3cy@s-wWC(U3>~lJos%9L%g*zi<o#cZ^&koN@u>R`#p>pUF!?de@H1(>CJJ&~y2_j%yY`cW6UuG$hcHRe8DL7fhmRJLPR^8^t3oMVO&h^OAvm*))1a$$LWu<Z!^udQ{ykSm-kYTO2V>x^xGXF~-q}gqn}jm9y_f(VaTNujKtoYoj3Wg)y;4h@#>#(tf{96PXrFZ_)u@ItjTVsCC<FnzJv_$lSD@7*uzw5yx<c`z@by6*<H`HPi?S(8$%<tJ=x#JDdP)C_mW!k|KX0Zes5zGrOGk~syTXCFkN2(OY9+jskS#3qw(P@5lU#2_d$<IGxYGFU`vLC6C%v>5e>iRM?gY7{I2E0`3lPpQMHDIsVBct>>1xa6cs^pW7l!N7gL{wYErwb%{@~oQgW+$SWDre~z)4IIAVO>+<#@+cB38A`!gNV)tXJ3yrDwaYlWc1&UCJC7HO2mNsHe!bI6~eVaLCOwV5Gk{25KXx7h?dVT>xPlO&$K!Xf&usR}HunibhUQ<nt(*Gs5~K0Q(VWa^3<D*te(JRs@+4OP|)K%6pEgYcarZL97j_0ujy<`^~J67h`<rw9BQL&YNh5Y;{{%2+x-)c56ROX+D39=Z+<<IU`XA#ba<nh0_u`pMUkxzbmalL7pKNqGS<UvpPK~h&8vSXfi4xlM<s|8l%EMZ)Msk%L;Cx#xsS1!4K)z-HiJ7p@uTW1way?NYZ7X_9bB~3j@DQ#uv*V)DiYP9{=uGwcW(CTEA|ja&hTRV;+GEDg46iA`QLf1J^Y8$O(sk2+AUhJ)T60B7A0RdLe&IW^S{tz_9rdi9{a{Puxhs9zsGu8cHso#pTMemfgfK6`3OzninuMgZ_1G<HI8|1={L2j-Yb*U2JN(`>sEZ71{irsP8_6vK!zw^Id77K$d*R;h~z5p(ATVL&_#Qk#kL`h=){!CR55>SD0}sxc?HoEVID_gk}ZBl3+*uhIT9rhSoH*vA;VeUxHE&SnJiSa#xI?Kv&|X`P98_Es=xpc4k&knM9do%4ypuoEy_^FB(mX(tBNic(^^4_uGa@1_SY8@7%M0HZ25ug@^oWqH;_Gtt*r}V&~mFuOV3mSF2VErjKeI?UxU&p$p+Hskb6JjYi*wJEp@r@7<5KPk!75i}SqWPPkaf5`*wo^n}<oM_bUhI~~#L=@P)Dw8U9s^9{|aM)J5Qn|3dD7A#DGl$zoATPg+=zEi9u=Kcb5dM3phu7m6sg&wUbj8;C!F$f_O_4+E_d1Gs!NLE7gMfvdgTiUVU2hlXrqkq#v3q|x8xO(!2g4US~T*(&z{W#6h0H9OaaytVpDW%l<aVvq~`{Q9J($25<I27I|4=uJ#Kt323{z{2~&;M79mmEjoRazJ3Y|vOkqg^sdb5cdDY?$yg2mHrcBd;sTUi8vKV{rDFjK_v|{8}=MgrR50eBEjP@G5)d;HQ#7&)dPybF*?C)*9T=AgEIa2ceVzqw?8vL%d@s<pu)pv;ro!x)cK9^VKQK3BgoM*(8GaC<jB|GtTH-3Y>s+rSS`^iI0+@VMRH-uK(9$9WDtjzQSvEGHWv{MGVD8J;3gTk5%g3zT@SI>!xaI)jI%S>1rFnciHg-MO6Jp9(QPfplije(UkC40rjuwvbRbZ?s58Q@x@|k{{?^<u$Xa)rtG9Ib{*DepS<sF+_JQf@fEt3k+F9BfGe9iC!i{R>@vM!o*K8+T(&`N6EPJbK`TdOR{Uf^g5V8%f$s+H#F;%WVdba04OI6J5aB*)n$V`v`pW?v$6Q=pSPpR&D6uxY3dy|IZ!1!l2blWX3&6@+oZqo$3D}yKM?VX9{;fX^*eY;Gd)R&~%CDZK+<U57sB)Z=khAmFGqg%Y1W<~I38>x%x|+S}@eA!pH+uig87tilc~}v>Qg&l;n-@I6ysVpc#)5irb*!Xsb~$R<8)>C4<vAh>tUZ|6BuZOKku!L+tVEJ<msq5^1OCESJqVuG0$;OP+b+j(a;@S1mTeCrmVxD7<Z8Mtrw?w^h^d>bI$tyt!?_j737WzvTPIc1G4a8Fb)FAR!fkQGic&|I$Oa&F>SZlvqU_UHei?_{2%dn+dizm0E)bS8c%N>P&IiPqi5+1V4-{WDRsi*pTie3K{c>6vmaz6SL#Ll}&0x8iR(y8^q7Jh(+#oHhj{}^cyB;w;Wq{^26-wQ;M4Usmbp6~QtZuJ8#}|wW?j<I$IJ<&0K2x%hgT+zEwv|jl2K0SSf0I*w>Sqf-RDVLhlUfxzx1H@al_RUHW9MHRvzw-UP9LHQjHNZ1{hz#dp)k6MYTF$??tp$sCqP~DZx5Zx(}_i)Xx;SS5Xk0#HTkObo-SK*vsfBALKJf(WFiD|-Nc~e1asg_*#7bsp82#}8OQoRR7G1H?M)7{<bJJ54`1H2(`-uxh&`A&z0q)i|D<Dxlfg{hL~q9o8#BM^@Hz$gKE-B2Whl66UT4-O0*mC-Mko`CoK%@rIgbf3ySnS=J;I9MOAqe6{^B#Is0dFraYWWnQhoxgggY=ndk`jF2sL9;j;Oh^O&Obl1KenZ0=|yWSIP3tY>mZ3j`fc+nvPbK_1Vtoy!8Ad=-4nEh+_u8W`LD02eH+cgr)PwuBvCQBzy~jSzaxPm2=G#T|&OVUJ7<fT857<LZ09cs4JZ7dt-uUsVUK;EXCA1hL_-~Bo(;9PViXA2El<JID)KuWIITRV$2oZ5_>u@y3YUfYS7t{xfL!*o%CYpEYG8F4=EpVkhh3k^j@q~K$%9UAHyeCM<6gau5_2KJ_5vjHFvt#U$!QqCQfz#-5|#LEHE}t%A<AfTBohSa{$$bG;}AtQ<giU2!03q;8@@z@=WiWUwfila~}Q#>TRKdZQ_nP8n5PjgBhCtGe*V^r>c}CovPj?Ouv`n7)W{ssHVecA3Vznr?ibj3`|1Rq?{{Dk{sd?|M2ZBZl`9o%?G~GAt(sgpX~6gs6PbBH#M0p*N9IoXK0bBLCj<+T2N_rB(SFIS;}aR%84~aWOy6&GMP?z5hOOBy+3t^#Au$`2qhXU{L_CnPG2<}TQL21-RzY==iu|oD6X{yKS?Zys^e+~-xp%-K|heT%z2H5u){I($j7FNI8IRAZA<H(kmoGc?f|sU?@l9HqXDT)kM8iZ=!3S#7mN80^1n7cR%dol>bf#_Zof2RvC>sVt{Nu(F9P*tlxdYcE@m1GIpqW*mTpA>p1{r~E3%+X28r+Tc0Ce&?(!gL*>5wvbz<&fL^g(-MtGGkP-V_(Gh>FYs{t?aiCKTCgA2~@?ejd`L{6)nayUz@-R#y8P<u*<sZhVV^XszvWnPz%mPOXV3DiUbH~#_+-zW4_FEXu{%665XD>t9K<VY)un9b714mBtyuEe5iV7&1@<1@rmcv0yOAyWEO7FJKmwpr333+%MLa5TP@qdrH#@wRZE&D|<xXBqW8pi;)ME$D6l{WZyPbS>z*27jr1F)r5CEB5OI<YoqXT3Pd@(k#93FU)C-?sS;DOqf+-a!OYu!r2n{GGY(gc%p2>A{}<PY<4R-il5QwqL2HkzY9S$53QTbx>yZNGtAzeh~(Ir0)k?n=CKP2*^s25VJ)oC<F_9Ojp7v@-aiByHiO@N&e3YhkhwmuR1q{9?v*N(L8K|dM4;XKSq(I$fF?Q*9g&mPBbSOw0)cCN<t)8a7fcXsg#YoEUJ(StN8Jn+l29(I)hn3kx~PI(trV(%lAV+PraHd5RWuzei?Y>orhmZZi7+U%FSP=+s=xo7@6yRVGb)~C{c2^SEdc!lr$cMJOqT?=VE?f9ftvnNkpL*cRD3$@2#JV>0PQogPr8y5swK1AZ}4C<FyJO9pKM0_DM316J6PaxzoI`cHszTohcjCIZ~d?pHOEuOJYAc@B2OEepf?_A*Bivhv#SR%v%b)ji+TI8^|S{r<DD|Xpp>Ff9mftW9D(F-GB`|3kKis=#01uzlQ62c`27v)9LSQfjOYX?QKuKp1zlLY)CBrl3SvY7$9$vZr=J~S`Yj)K7~ZR=vCEHuFuS1B79?E&ODCr6EKV-gj7a;_ur^JrM5V|ncC72J!5H8Xru#RUeLL3uSuQK73fNn3EiJam?V$u>g5Xk^^mXWRy99r&UjE37_n^SqQ@y@+Kwgshl@UtaIMB8y$DOLk3<DHFPF|wn4a4z@jDGJJU|c&0=r*ocWaNp2ybnoE!DP4L4G@MK@WWKb7i#6sJMsKmew++e&Ab?VKtEE2?BUnbxjfwCH>nMF`=r(B004{ppdGrHc|f&R?I1tJRt)5u+#%v%Je3L9%dx}U%wEcAuf&CRtcw2YC6v8Mt6wW>7|iBnV^c))htTKrCuWeO6e|F=ub={BNb+#HC`Qnul>yei)rHaYXx&{-maWC3NRWL4_^4#sK>4om+z3!~;fEQN3!X@Sr)LI~DJEfJ=khS@yIa*HXB9f(CLUp&C5V-61ED!LjiCJi#5&}qb!yZN?OvaEeS8`#Yb(3w<DYsT9mq&N&x5#bgDW(?2V2JRpB1KGTaM=a@V(gt8Eb8TEutvZYt0f{I-^-LA9l=f*v)(Zed+RZ>5_c<m3%J47vJ{rzg7EMQ3yfzBIjJ9prhuP?~kqrv^~Xg2(o<`umc?qU?CN3g8iA=!3PsP2`8k^1(&*2%8k3pwq>vPupFF%SO}7&t>9~OBlZozXpM4nh9%(wZnOS)0ykNkOJrgafVoMQ-bEa`ATAE&8pTL(NY&xb3yG$8@frqbEN+35dlK64Fc}{;5p3Sv-3CgT0}+&(Op-2q9GcgQRVBeRO9Vjx&GQ^0HPpsTma`tUae#;LF(_An`*$9?&_Ysn!9=BrM>BIn3aiR0W&Py9Yw^oT>~I4*0?76lsDG7WKuvF%Yt(C=w~XZ+CZyxNm$$qtbyR`cu~Xu5WrY8LUd2_#Nf2^~F!?V8P^!<$gsu;C8hR}%I9u$#2`b3N%?Gk>C0eYyEyVw2KdZzuwARn@q({f13jP8bwuR;wKE)rD?yf_S3KhY~ajJ~!qx-^r1*$4BV4*VE6hadvCzGtQK5?WX4iMi0ovA|!;5^xGYEqI&_To{UVm;rQu##e(8gzma^&*i=f@UxnJmBF{Hpd)k2$`)K$Q{n0ll<jNXDMo$CEh0S%ajwzGZ!qqRv^Nr6kS}kC?y{pii>$wG7@#Y@Yaq~vf*AEYkUI55VV8K6Vk+zLupYPMWXhCY*ObMjJn>g(h)swBR>qTrnP~mH;3_5#?&+){B0SQPH_zR=X`KuWQwLmN%M%sTA!-bXukvI8VWk>z~h7bPEwwi8LUX1@=N0guhc-b$Q}d^1LSoF_}W}C8jmUj{zio@cyuj@N3{=u17mhb7ZB~3T0GPwf{qRe<m6_GdU5!8g;T^0zrbVE{>ccG2(hzF4F%{L<F#6?XGIZgNKeRe7~T+#7|FshNq|jKO-lA|KH`e#<g&74O5vf~hL>4rT}h1B7fgLrlXwvTmAGdDqaMpM`HQJuEk8{oh->Rk%62GP_!$S=iqs9#CPZu+Bl~X!xgU{m8EitGZy0xFM`PE`&=V_8&jfe9f$Ul}^zvOQEcRuFmt}pq$x($wm?Kyc>%C7|1?-ulDv_Kb=v=+tL<NU#(quRJmcQLNoo-bukk?k|h2a?`%CYu(BY0WkDo3E=>ci!p8&K(a52LH*go^*BD7V+E*{seWw1TLg0R$cJ8utv~QDblJfY+NfbgNVUa0)QeyJ66BtYT0Y_YzkFqZ!iX>%vu#B#^DF{hj02!UOXTi8wP)w7C%$z$kK(y^1ns1kl{1xnV<{^uk*C61XsugfPpH0{kuO)8upx(Nh~tY<4*1pfU-C!@c{}6DNquY~k>RHKw=L2D=BKMHu~nNx)1XuLC;c_0jlL*c)g%e$;1J<&`CXVbLsQ+~+C1<0>!tP#@yXOG}ew5QRO))uv$I0n}C=gtZz;bR-F&wUnIPI1-$YNvG}L$M@#TK?dW&=^ZHlFkAF8KLV=BM-~p}k(LF!1uXvWdJF^5r9Ig-h4$<CdYb#w3BcqY2GQ+CdMISlJTn5t4@i1hW(35F{9L$DL&5n=N{VpqUJ;4*cNeQ&J1-_dRN;=|Mhliq#zj75BOQwskC49A2M%T@5`v&`sWUS&{g8axm)<pxpK8c(an)nJQ4mpSUXL9RQW50F>bWjHMf`GG0KMZ%|H(EQA#$Kvl77X;0UOmz$M9Bj9hluGpN`qALph2;AIV4@t!Z7FUUgF8I+fB*$dwNv6HqzTHJD#8q7G#hWHbr;Wen5><@-k=0YH2Ds&mN1_f4VDA$&qIv5Act+BBFp#DdPiyRD(~z@^Vqz$)J=#Y^)Wo;&Q1DOyojM}fA3uW>u`q+*`2Q%oUKNg6wWSlrS}8Lcp56;}5rS*io*9#<Z55m7iGJk4c+5v^{Jt^yneC87-K2Vmi4Ep9V02=w=aMrA{hyicQ(eEi$%o$OC<e68@9$UH+vU9fLN`60qGEN`JQ;s#edSq%e9_MjMo-_u5A_=s%y!<aXlTPs|%p~4n(ndAFRgeEEq4Y!>}85h6<rA3nbw`#KcrE8h8Rh?=U{@1MQI)d*mN*3PkhrF=_)Y`~v%0DvUG&y@^WYsK6nSvU*AP)dJg6cmIl@}I6@mud%8L0HNfZ6Sgle}^8EM(G?`cZC07l0N>py`9iuzOB+N+d974I-H`BB|=+23Z=wDw}D+#$Pg-n8~cGKxaDMuN<29%^H)L`5jt=i##<0gA;g*3W9a#Ex)%AD5TyFZu(nNdEvrfMwujxnxS&?Qo8;qyQ74cjLE)BrW;xwrVhxFA*>cKVKBfaP2=qh-3bw^P!C(%n@IuZ3#%t;r8ecPOBtGI;77)K{cO(GP@^uKi0$%;;HHI6^hyGL`7Mh`>$My~b%@?h6SB6}fdA2#!af=@$oetRjxP4_niz)N^~JX*wk_t-LL~VUUEDS?iPoaIuB8d!wCAUy4u1q6Z??8}=S8g9*sZAmOhK|NsG4U1d^bQ+BY67}9$4}~){B>?{5zJ!Pd1qc7fAEFLJg0)6Jpl4TM<5OnovNt=7O78t1aAlh$?30F~PCKSDASij2*F>`I;L&D`1TJuuj-n{{`c)(`q}Z9XW6YPcoc^Am}+gg6*}f3EXYZbzlqOr3zfa<tt0?1(w@N<&azfS3|NoT$RM{ORa|+0pUL+9<nJBO^TEkc0wop#)m1Tub2{#Dp6-T==wsUA2>bfREz8$>I#UCv_9m2`Hq`AkplB}t5Chy^4cyozG`Uzz@i#IH7=Z`Fd8H{2R4s{N|&yZ^afVl#Dit3mWM+sBzGcLu+5+EG&Sd2rq#)y7MDlVRd4pi>LXQD4taopHN)nue>13`lh<{p9Uf0OfqLpxy~x<){31Ueh!7&~jwJ7FI@9Nw+Y6*-3_$e0e#tdq+L@;DZjVP0_<*W)=7HMTa>h_IiWwP4D*&pxw8=SO9guQ|TsC4rW8*s0^5fP~N$x?-M#i+PlM7OaUFc6F_4(yxb3nF4fTW^$dPLggaFrS~hoQ51{_R4Op|cloWULVtiS;eygkzB<zj-sYjwMK~u64DdMVw=p9o^`~w`^M48JWX{ec?uodRmjH0-KkRm^4eND6bZ{gAT&c11b)WK*leVr~03h>cSTxQ2==w4=v*$oobd7!x|9QBE?EbOB32m)`k*FPB4lj`Vt9m7hBIDc+arB>^NGWI!9>$?7F&HS!uL5J#SK&P%e8Y%KTWQ@G7>2q-+yqDGWzNx~3Ivy%u#gU`S|$ZJ}H~iP^w<0F9}1EMwZH-EUimI?H$hd(Pw;*m7_?4RL6zKzB1_1nj+Fn%e#0vNAgJ9u;G@n_UgM)T!m%{n&)~kAl=I^mr>4yebT{lPlXU2}Pn&>j(wUt=nkb2KM|mP;&PLshA8qmSx-ZWutC@vJ_vNhX4kv*<GliSpCYDT$@`<>~s8X*fNIv9Tav>P){*a?fE~BYC}X^G<;dvErI{L(o$FKnrpX2`~hV_KBcVSdXpc2VwC6JmW6q?O7UoDdZ)z`(~o#KH7if!ArGUIc25M7LgyiJ)VeE1^ZLg&sT~bp`W%rq<va&Qwwjy-G7{$K7PH}&xoQS17=9xRb(M?w4rj|<%VmRY-mPj|9^=^Wn@CoSV5#?*aV)LZMn4eoVd>!dAJyS{Hs>%afssIoria<n)TdI=t_^Hwh49a<URA^I5`LE3zsg!PV+E6TL17T0b;44oZ6JB6_B3R|0~!<YEv^j0eO@#*3-l3su#xOr*Uu1^(GG1I`=zA8WQWmuq?@wLOYmM<dwPSS4IA{_&OB&04o9a~%@<9{Lu;CMvUa?L;tSM((oy2N3_hkHCfGxfcE=u%m<-y^2-d+|kvbYj1iyMV;YT1wEi826Z{_YjJsuIEarvwvY#ipJca7k@K3cMoP->=q10xJe^CDsZ4e0&aVyJc}n9P`W`SBWHCW)-q?VvI00f#506q${`)Y828wK0)2g|e_DBd(G!L{o~AEwsNWIurR49Ev(5a$q=5aKBPV!X5T8dCn+VrAr@TXrCB-rQJJMjz=&&SD$1W=Zs^L@cu0~v->KCr!L<eeL^_HGfR8C#5Q$4aOATZLTDg$b}K4kOtFmsXURW%v2HI#XJb~!$zP!+PC6#vny?I-@it4VNY-OkmcA3@q!Y#sEiq3E&FL$S$cl>%{;9569~*>w0P$h7wg(=ExCEe)e%{0mTEUJK4coLtXjDoVp&dt7vuciz4jsz0nZZqgeN5~kYm@7cXUAKuDMwMyN=IEcbK%FhZDyGp0}8Nx@okp8FcD};JPf~{<Cp>EV)z>1`~586ak6YpIn@0@XIhw`$)Bz14&OP2n}I(iBUm|+bN73qCE_;8DZj>AfjE&a*bwQKJ!T1e3_K{Vb|vJrL40kT-_DF2{@ww^bQ07X**F=IUnv5Fln%n5jk?O~@+zD&juUS);6So)>LnRKK@8r=B~H<RuNd!me+SthwcaBtrGap+7;u_Di1|xRNWpoDr!Tng%Zl<|5d8D7xEyPjcyrFoLAUKj15iB_ugu%Zw6;UTt7bUy(LxkQ-rv-h+Bi3=P5Pk<)scXtE~6|oa&h`j3)C=gTBld}#%<^+c+8t89a<>&yx;rvTcQRf&#`=ibmo0Uw!y8?@N9Cu>$OM+t~lXupl5Teqq>fSJiI{wKCnND%)9RldgnH3&>qsfpCVbzG^W?d$w=6}A1LvN44Di{k6QnN)+q~WYOI~*aJb~NC72+_llo4eXoD?SyB14K=t6}|n~FGT!Jb1|7>T+J#H=lFZ;E}kTU#1ef4eUNhKZwWo*#{E3E70*)hW>(VZ``Anc2fL^k)Co6uERGm=VttvwZbZw@sxZT!I>|50R0Ut>3A_qKWVjqBI@?H$xT;*7AF)IXJ;=?Bq@RXh;5A!3uGT(FNJJ2BS4(@2by}OxA~a@K>h<nv8%YPa|D?Vu(yD^{YFKWxilKiUSH{<DGfQCM>46UHUg9gxeq$35>7RIpC1X5Scea@etAz@^e=a2nZ&F-~|j+JAKsXVK}^E5hB{KBq>9KzQln=SgwJO#FgB>P9BCiuoHt<9lzxTrT9c4wuQNWu*vaRc*!fqH(uZ@eap+#aP!g2=Sk@LUc640dc66^LzYnTeai?&PY$V`g+>&t+3v;3&ar~YA)igjmWU3-A0r$2MK1qY9in3#4Xt4Z7m8zLO>EgYo?&36SfpzmFpM8uU;=W882Azg4gjLBFzY{R)g7Rl)qefwL!6%5NldNV>Z)l2=gf0@aHLl4OnsJpNr++h!~ea<d3V;-<zZ?mABmFQIRw9JYd=6Gky%dSS^T!liNsyF{w&Wq8-bo*Ft+4m`{Dp5fR0FN7#v?9URFDWQ=^wqeWQFBb)Q_dGA#}uLVa!=C!j;oND%oKN^Ky*D)QN&6I2EqlvghpF5*sp9Cn)E@SF$2lae>tgJI~;%CxhLW#b0+Azs;gA@`LCYi$?;lwvSEf>nSgFe}-7HS78w9pYeWk@avV;cKJ3@w_rxwLsixsEz5=gQkelx*5iaz6Gpw<mjKYFlQW5?z+tjtm|Ah6%a_O3k7qWz*$oFC8w3WqWmnez%Es`KqjuW`*R55^6pzwC=RG28U4H1%1^Pe5m;W9wpc?irw)ZHQUSAR20UMLQx#WF59=>lhE<82M&)wK``^BD<4us9GDh8&B_*S>+NXK;KqV~-uzu5J>dP5@#3qV*6@wt^QvJ?>CE-<RE$$HtkgG$Y+pcTcUPFg=c($cgQ+Ho-kvLc?^cpff%W&MTz`#yw_SuXRjbs7HobS?Ym=z{`q)iT$i&lq`mvi7!Wu2y+F^4kqQ5mz7&M)pmaff;s;yaEf8d&}7(!wxDHpsHP{`LS#p`S!X3(F%w5;Q77h#};kOI;r>eZXqxSzd2$CdhD>wvfqB7@1?JAE&gdL}ZCktZ2E1>e`rwhj<2dnO@pH4$Xuc7_=vUq9xIN4Hl>q-px7?(JZ|B(U&!E06Y|qCT1uB>o<;(q!>bMonxSy-^*u7l=`+N#YYQLObMZ@vsCOkbb647L`#_1B7XW}B#(|>(aT1;iQFe7RgPGbh-5o_bpM<VEs1jrIt19b)$wF^=m>mmQuS<;oOCNx7>ob8)~cPJ=tzo0Db_SL$SjoRN9;VR#uK$j4Oi^T6O%gSwat~S2oY0(m>f37Z3g}<QtS)=o?nPfJ!9bd@s7`MfRPKCtyq}(<;aWf5-<stI%!s4AfNN825q3vfdfTGgYW@0<gje@6TRSRDXF1ZCz71C1cMbhkq)SZJ<vS6nL&2X7i;t+NO%+CD9vK73+x=1Gb%XxV{|!Uq7pfXW&@8dwGg<XQIJ8n>oqr^8fBby)W&F4C11i>5d$~S>k?A718=Nqh88p>!$OprQrEe|FKjRNK;Knxx!|3-OWE}UY6)hm9tg*My4eh!&grC}(%8_MxFretV?=dK=Ck6Ys7BD1T`_+F<}hwA$^`s;1otS?lndy;tz1=$JOvOUXahbbN-ywBAv`tgB}!xIV=*^QA<dv9B<R4|KZX8L5+wzrCnJSjCSi~8n7gXnl@RwZoS?KO$0AbEW&35Lg-$l-T+N+CY#i5sa-<!7?p|4#r?w(8!BudEpV-UfW~}|7bCJI2fm+d?3%8&_%6$%yFqeaV-4Fj^BFHu=z<e%6tZ5U5Hed}mGZ2LIZI3`eF2`|K4qaKa*wFkw#igh&az_t4nE66{M-z`xdqlH)>V0jgZaOE3buk<RmR4<aw&D5g^K@1IZ9E|p=5RS$FsadP_xmp01q->VrqF|hwYo!9-~UE|P!;E8j7&Rz`yCQVOf5**!xG&##4`O(-QcVFHjoW<n?uH(wgERhntu6M@kG8la}+Ek7pO1erDc0&0xC2256P9J))HI^L9f1nwtr03Y51-z)=(!e3<Sz0rc>%3pJYQK$=UkYu&Q@wkEa2&ZyU78RQ(1(nI<+^z@9}80uIm=dz606ZXM0wqzU3_49V`Pq)u?^>C}+ze|Ibwjm9)G2pJNV_1K!XrhaamxMZTDSVf!+T&?2mBP7OiCoMo8$m}o_Z2SgED_SWDphSR;w=~l}=gha0>2j-cFQA<CIXU=+U5Zhz7&z*Xrm^5<NW)I*WYk^YSq#tcRX)VMH~=7Zb|kR?W5Kcf@N`kju?igDODlZG<`Psr1cv;qhB55pKbsIv$Yb@!*s}Wh6v(4A!8a^fB0hj9+!!A)XoHHi^=9VGcpd^Zx)RtUE#53NLCx@`D;Q8etyPZ;e0jo;nn$xew+LlLFh@u>yOyl>{7JdTKh!JRxw06ZzYpZax`xUZv6`qXNq3H(`p1M*X%pI>w#M9{?9R_huFp^IsygezxsKSG8AQzPOHETO$I6j`Lz+`dOWtDsl)2;9&_P6hbE9dN0p%Dd8ePUS-HTFmAAIxJY<Q_RXwf5(mY#iMG(w%2Vu$+%mmK|HI9gA)DhX4POCX5WtuzD!A;@Dg;;A|^JT+>kbGl`JW*Zp08oEJ_q}mofK+5$Ig=q%Gz-J*Dl1I9QO!kLmm620j93t8-8VmTn9<hN^mjRjjA^0aV;ej`rIvU!UzbP20z{hvk5*Ca{L^;8AO*4obUh@cT7j#l)5RsLL*F#D*Xo1HDg<VZrb=eNsg?M+}RaAf|qtq*V+&+n@cz$k6$Fq>r@KFhq%5vqBjAqpD4T8wgPqz(WwbMxW&MdnW?Ie^N!!5(-(2B2U?ia>{v<0hFLYK7S#kE2CDPI%IB6-zM_~snrX(v-N7CX|zm9ani69J)$L@XTXIO$o#?upz&X}+N%H*Y}OcWc4B?e7b=dF~%`f@N}K>awG4r5D+v4f+?$kZrVmm&ZKBtru_3%T%y&D|RL}*MIk-#}@R!QsRcGZraeUA?tS^+E_BPq~`++e4>>E@cSqb#-mD#6;9cmrRuq^GI`RP%K|bg(>fs?f<g<y8<fswsH75W3mmtGb!g`l9x=&BW(s38I9NlNY>;*wpz0P)Q7_x^e8JZ!B~+}X(Q>IYs#@JSrDOR}m_d61#4bpisi{gGBFKfqHhu6frJ#~90aGsjb~*UikG_c-)hnr!hi4l3&d6GkoYbT+rA+$p6;o$SicG|_!Sw#DRtXXWi+N-YH!%lR_*`Vv)t8v_erCpxVU-!-77`4z&cZj>LnHdtcgQ~`qvs@Z_0X;a3(B_k2(;w!+&~USy8m@S4+#)arR#}0KabdPDh%}B+Gu#FO!S>Pq=0Kq!7mDxD#rXn7xp|vdt;ZT^d14)Vb|XfB#Rx3@(4sM?%qUjFgPzVXDoN1y<AZue*l-b`Oa~I)C?~5Am@GLT^H4f@nC22xMx1Q8!-;q0e9LG@~9QLHK@WX?kiDZCT?OGpy+x89xJ}Rz#mgksOI(->YzX<G7>;TRBxw~@F&&AQ&Y4zT-qh{CpCq;lkg$7g8v#@8UjQ_6di&QDaf>M(b6VaVz>}OXI6nfnX=%V<Wu(u|3+V5!2ywHN1yIrwE|XZSrVLkG$rNQTOtXfbr=IqOL>SYoCQe$nN7aVhS%^dsiB?bF|LA;j2Hu1`W=r)b;#AayV+hKpZ+nS?)D#c*G?#VM&hEl_-1-&DQ^*}g_p(0a~{AGaBPI;+uo+{MyS<Yn5F9m_U-$JsM^<du{B)865e@8nK@pEGYk7_x%N=2(UP+3_pBSzZ~ZbHdTJ|i=&g*kfUV#G4o4LdJpRCg*lQA4i***xeG?gDIt{64kPs*Iyequxenxa-Mp-rwp~@RQ5!<djuO?TSSQ{9#apf|}eT>P-7Evw`G#QeYh`l{o4aZyK(G}??xM`>4I?S6I3eFu{Tq-ujf1@7C9ChUyiaVy?nS)3~@@lG%(;6Qnitv~1UbW0H^!zaPxck91i{c3wFh)foeiYS`GO!>~QTK_c29fh!K6a^sj7kgRF1!-tKG-7(cdNZS5w2$B1KTW*<;lkF(ee>RQ)#|-T}QMuoG`UZDSDcO324{3`T~+WKW@%5%Xm&_G~7f6mphUzl4?kB8~x8N${y5&?Jb`=5v={6B_l-=S>dpzep?eOFNv)c9!5%1gp;P=7J-4fHuQjqc){@9@fUMlG(H>_nB>PuV#_J444lpJwLN%U{0I-C0e%?F+FV9#klzxsjQmt7mqz@hw}&9Z2=VURH(q44$0v*(J*AQQVN5#Vq8bu0<Med($&&)7wLu&WwX%cOQf|34H6Ihs(q*cUB{je-F$E$Lb4bTYqV?!M{B-gc?=H#Og;DFKJ$14E;Dh;4p~wKy(<8|70Ll?SJtsw)<V?LeV!;|&Leine8;x?{DVKUhx|wmUXNF!wJB%=Lj6n7#?dWmV4BctNy`~$mF&>iOf1<mqu=2Cyq1K;)a3_mRH3^mzPVNT_DnH@vm$m`7aaRr%$}mbcAZF1fi|{24nJVIoQmkZ4)$;$H<bwgM(Uo54)%*UK_~AIkMII)Ti1J2WKL`P}5wT>5@Vu_a2}z8*%sqW9W4iLW+~TLl%!tU2j+A$WTSz%`wx-Jl!mjQ@c2VD$uA1Tl@@|p_Hyts(M$%eGV%D=yymTXq29@+>^oCO-(H@!5!$o8mDDJLVmNA%{WGJq4G9Y9sQ)>&QNIuXJuTkKz+p`z&Eu5`h&zo`jyQ+zya9aLRHz?`7^9Bl5EjO*?+FC^^uN+8X8iGh1l<Zs%wW!5aJ2IMfiI{dJ`DFqiOx7zO&#rnktURJYHw(11qX`^+AGalh#YjfF9A?WZy(LY0$+#g2q);+>p|Q2i;WTG?_N%vt)om`jL90^;>^a@0zt-*3#0TftlHQS0Gl)}{aUHmH5b?OJA4sscu;?EW_suePQ%sXBBz<OvAQv^{TNC!!0gctebK>>)f;0(HHO<D0Vl6ccn0nf#*7n9kG^&LAmlr3+Tg;>4Rj$;UYtlZibzBm5Q>a7$1ZkZYH&c-;k7^B0Y8is)DEZJynL8rPwv_nxe=ISd;><&xBn+c3L`A?@w#VM28tg(l2+05R>BRImPiMEFz@DaiqSm*k6tndx69jU3!{lb??ov`UT(k8<2_!(U1Hi6VYUV*;YNXu4mQhEdSdu9Cd&bkq1~Lm;K`o5*9-L$dJouw6lYKH!Tg7`)K$V!nhj5ytHJRYYH$#Xi7ZU}V%iUK=Ug%yhHodWE4IW&Rn*RdnQlY|t(!zlnw#q6c<Rq%bC2f`a6+79ETsHMzmoaJC;>kct1A!&lGT&jMVDJPK<`Rq<Rjstj)d&zkvMrE^n7{Hb50>(nL=LEg(uGsbJ8TXJ>_Qx^>54%Csu+&;p$ODDRY+jkuj_-lUhR&?pf~WXYm{SnyUpm;Lkt0W8#ju@&I`ql@de+WyJG2-@fXZe4+^HU#ry}0!UcJQgkVnU^2{~u^=@rU4pC^`G8$Hiy8OZZ7{<0jwop6F)9xi}cNUA(tsyaBL<xdNHS<oGLF*(h^56`$f*0iWn26&%|702`BpZ!Avay(w)GE83`w$S}r)4QYfnA0xy5xH1o&l~<65G)=Nq&7i!jOt8$=e})uMth+s0jjmgyW<iHx<w(s#ppDjZsj9ff)xsy&f0BU}~ou+0J(OySgD6$n-cw0s)QR35De|tB=+>;%P^1f@FCOhn2oG^Cj!XCcW-xg_4Iij715r$#Q@WK!CK1q{sc|u@kfdI=Rk$B<{!x=a|Lg^zGBYClqPH#DYjRXw@V=7q$CfIsxX>&^urrRdq-O5hJLzDt!NO8G3AnnAPk1?4hr#?z3*O73RvA<3nt6nCI!anE_qupNNB@d7iNJ=WSw_6D1Ae_X@^gss*t$@A_ggWJBMJ3lI>n!YgV7k4|SE0FmJ^yBY}O;!T$fg@mS-NcO!KYS)kfmp5aNlYeMKr3!6`CWmdCirT{RrN=;9=u_bw4dudNk_?(!JsrNj1my9DcD7zLd=lYIKKQ}79yYxP14%~tqzar+h8#}>pw4s&Zn=>XOqVSFa&|<>nH~CXlWa|vMjXKBbk2$r@ZEXQR|dj*jq&U%XBYn;5RB>mscFZzD-umWwklzhTUveebfzNPPF@h<GDI#VWNFBM`~#<69WuqK^*U8lpeZ$YMpB0;0+KH+WS!wDmZZOs5n5ZZQIka6i|(VI%}#IVvH~vU?ntUj0sG-B3&gdYtNXbuag}78kiLFU)vMWs^w+azF?sQesA0Zj7_C`9D^)>o-{#=M+Oe;K{{(|}CnXkR>WP)~^Ay>7ud?9P+&MgcJ%YmSE>eH&L6v|iqpI^xi#>VmKXU3BeR>y^rk4l=S;>o=261o0NHzq}@^81pMfO03oLM21>939uAqIvS)7h1QSPUOD<T@Gs$%uMG>30;0u&#0$6Bm99SZw9Twy*ktAJDa|gs={jEsNDhw~|*2HiGZN^;YsXgVKAv#qZYU_Lb`1Ld7~6*<=@Fd?k*dk%+*?R9y6o;LB@ycLqm7ok$)5f^39<DOjmnA#X@5T^C`hKE6dBdr-QXC86sQyHmRu7g@T_^7qG{5ZB1twq?koBy);-C5vkdi->4O9ev*!1(V4nFopQ!iN6a>ngqjzSHVa_77Y&>9B6>II92#PXfvZkh^de_-dCbjhU6$F+R>YA7c?1{G`Q#@fgD@n3>0CCp4V#lXALr`^SwG^L~XOt(ikoUKPbH&DJu}M)HM3zk%ZBc+gdz9PFTC1h|5iaaq<x^zfKRnYBpgM1$+X6jqtHyF9gQ(Q}#CrkRT;#R*#KRE=D&Kjdw@SY|C_;{NUWqSYndx?^9c*W23ThnfqH2RetOXCfYj%iKzl=-tBYUX&{p9)!YUU&B5{$3IH%UCGtz(oTmLLz~jK~ASDGw+)_dJ7nurR&KCiH?^SDs7*VhQASZF_H?-0JG}ebQ*WoeihKKeHQrywgX}D#fNl95|E>%6n)G0ca(c9t#vPj#aA?Mpk*$sPJSiF9|EryJ{)rpNfw85jh+p=+Vofl2Od+DX&tuHyOIx!is#KmRcO`np9`ydw?xI!)WB3vu^o@<(mdC`U4ydg%@|GA2eRI@V#{`sPdMI=a-e{@zP0TffPb<0EhBkZQ>yTCUh3Lv8IDhN6D*xXH*OLm2^oQ|VrS=}(Ep9v%0R@OFaHb9dpO&?#1x0*uq%mkktYn{30rYhu#HR>JPvi5@$l6=IZ;Lu^}%h;ML#P%lo-<P1hGfvg=iUDbnz50mqtm3v}Q`f7(05e%jj>Zz8D^(O6AsJ$~K9g7K9c#)bh#EHIm4*6ym=W2-L_OL4I#(Fc#<bxh+w|lu+D&bb_82SflGC?OUzt7qis<FIJ2ReS7cP+rwGNw4=JQxgETI;ozya*6ygfJZH)c%Lgik<M_FW`2Q)1LrgTxpe%jdgL@4K}asn@rZhrgvtdXrE(yNXm0X9*MwLq8j!WJe$!YrMfmksF$vM4X`2iwww5uS;yyIin+^)4~8H;jWOHYxh0yc1<?R1Vr;C6*vpNQjsDjPi-|8v^f4S%~AMc!=#9TsF*kTvH^S#cim4)t=X=}sq8l?7Lq#42-pyrYq3IsIvho7Pel(FEPL7N*{T+TO6?PpY7sW&uxile%#{_RYEo6ZK^c*{Jv&J)#`)BL5Ug)luTnV2T<Mj&s#A@~Jf{p(-dV)V@t=b^M3m*38eU+<4=>j#;pJ`c8X+?(YUamix)!x<5~lui!IMFLL{rIREuDCJj^0h7T(1=;*J(mR!@fse#VI@aZNdBiVq1bTyrAxC13l$?xj(;b#Z8`gIN4Y}0yba~<Jw(tgZ8T<BP<ug*tmWMjB8bZ#dXo0Sz6+H(ane}7>23@SFstm0-%5^?<0azu&l#nwpKaFW#($Q9wBl1k-wt|tUi>-Qw-F@o`L&_E)xOOd|6LB9@*z`k&{{~nBe44%_+L3_(FqIDNIq%r50YUt`Rcv5J<9p_FD>fQ2+Qx%YvLBETNS!#N-(<!)Q`(CJ11!5>)vS&!zAPMR)YA21sw6p77J8(+I@*#xlggK2SkcROv`lytDTX$iAtpoOqgnf(q6zFv0~i#YVBR3i}qbY)Ui}s{REF4PDDIyC^oq)C{qK4jMYdeA(ZuTZpXB_Tn#8K4~l_9&7*^`1$Y{sBXMD5-=vFelhv>s!gPypwB53w#2@#!qoUFeE^w&VZQ&!2|8Wu7y+Y=lPgXPu;ZpYZ1|ZAK*EWbK7#z2n>OKv>)wa9sxhpD|E3Z_mnQ_m3uJVz`HD;EX#d=3hD_QLZ*k(P{Y_vP&B9-Inq9wEP`V)6E4B^A+lb;3T}d@)L$zU*`O|>i86sWN4X7!eFKTrpOgAwoK!y<>6gj11!xYu_nxSA86zyU~o7&`5m-AcaNi>;Us2bqdq>o$CQ%wyAPSaXur9=Qau)~MC@8)pSPL&2IT<dT11HIG{g=0-<Gnjom?ooMmjGDlc6#y=tZR`=3ohtDs0q!?DWWI3l^+%Yp9REvVA&0!r9k!yJ$ep~Rm~cZ_9j=n{75~RWa7}(&VL(%Yx6=oFbV>+7*G2LY6UOHn<?SOKN{rwvJA|d?0w;jb&{xTpK3&O_A80Gayc_cyrHG8g(5!p{1qB~-7JYxnBCdkw6)>~#U2Q$7DN5k-I-UN9LbZ3`D{vbIrHv;d->AI5Ig>}Vn;c>a1(U{&q5!-*;}6Tggr0&gLbj@!6MP*NOJT{k-wGbr2$jRk&l78`3^A7x72mG2RBd1FTc>Dcu`s8%6J>Gv^!Qndsn)cIfi#YpycEgBJ@a6M1E$5H8qqCZNg%=_(2#gUOjbeQcXfIc!tfrWzF}WzZILn~e=zeOJ}wr~$WZ~Q5^&#llvs$N{<b{qKo3IslI?+2Aw+kOVjXVQmlZ?ZN*5C4ZkUKnX>Hg;9jS!Tj|L1IexV%=d0y0c(FKE$SGIooyQ*}J@dUB7F(zA)B^T|HP!arn65PCGiN#nz^gA*v?Zj}7hu2B1i@3GzD|4a2?zHlWljfHMArxVOP_2#+&!&G6@v4oAN)}I{JTI=WrKQ!a%bzQh<h0L*;hV#hAAsHgitS;i)-sOwdySRd-pba($&FVo+-=C-BG}7tC@0H{Nw~rP8gX`mMx00-;5N}%F0t~BWl%yssFpvquw8t_9<?jLd^t>UTRv${<tzWYsu+UhGNSVQ=(VsRb;~t+A{kM=)FJvg#h@!zd|LL5c%V2%Pd%XI-&NYVGw*clDYkh>QP#4-_<<@J06wC&B(^&gCSTxNui^U$G1T|KqEo+bD#v6gqYI=Z1Hhj;9bcB5SmZZ5bZG{L3onAWDm}y8E*F0mwq!D9nejm@MsT5^fVbN|P)pN8q}XBfLo<kljr6~IlSjNJ6Nm3bF%1oHpo{b!TSpX1OGM{k(ttAgkg!bY{$+mp#L<0B0WN~YC3UijQ}JrH+uRnSc^3T$_u!$;V%Tt}<=)d<h4sDS#L<48IsW6lyZPACnleSh#{*ja05P(48>vrDEp!!*w%yvrr1<RvBEu+FvF!`45}B%M>$ke~UIT~qW-Fm91Wi0LKT+W6Q@(lwTbP$^#4CcETbOCke&(8B1^~JLKfMiA@`&pJJ@&#l5yT!Uy^t^LO-k+XY=V8w^3f=0b49FK;-zG2MNrxZ&~Vd`=iTF1GrjnNx|z^~{v2i*<9bN2JgV<#Vr>B!z~IoJn?u9z{q4oo1kuikU}#+E`Xl5Q)y%y<os1H-86Z;^1v(eBv@q5Hcncq{pE55M_Bo2IzYVw!dyKN}Kr|N|mL^yxgIVe@9jdnBBC_#mAaEX71Ux2@RG!e@^>%jE?rrf&+}zv#Q^uIq9e>iX8Qg9<r&9J~4iEx0^19F_BbUaUe%T`NC^X1n3;vW*4T%zbnvaBifSBAeX(MA=e_*`8^M=Ous(2lkq9?Pmo6*80eFoDpCl9pKI=Wd$X6kCpKRfLYAAr51VgMxsFU8(%LJcc<*=120Ef;LLHtyUWvM;~%&{YiEOSE4ZSO>&!4&Lq_V)acLyZV)cV*VUaV-HcQ*w8J@608ei7M^-=bUk3GzEh9mhlx5jOskeT20ZZWUZlq#X;OXQc#C}5h6#e>H%JvB@M|m^>c^N9IGgDuG6|31cDEqW@dyXRKYd#gCpWDA7yTue#O7BriP0~U2x5x?98v2##wwE$zhf#RTCc`2iJ4F7-<Za%Uz`B}8!*!CFIJj5%Y8bNjNqdO`gNoaR+_nQBYD5E1FsL6brx{4N>eAI<-v3>fJ+4Y`Xb_6>4E8lv2eRI)8aAAGSXL%4ztNOS)1`FfUQbHR>rR0<%0WTWfV4t;gch9fiGb=UbPNv&`R}7#Fxh!u9+rk?NYq9#wdd?iNZ(huX3mJgT-^6UwYlv1slup@y!Bl8y%tE%!nzL8PYVCGa@c(3qwZ&Ge=914fHGnawQ|$Mvm5GBt{-~hMraI{k|U$*OEy@!KckC?`5{d;@{&>-GoyK6QkY@Ta))5av9`B#rRkmT;(FrEqW5_hfEwoyN{3c-4X_-IV<Yp+PrC0H~=%Ip#Jva&1$BBRsnV0>vjWxZBqZ9Skya?B$m@T8}<U5X_Lol#Tn2D$`>S|P&3WaZ(EhZf#krOo;A9_L%1*-`7%RSUEX$5JNU6b?bBK(xR<Qn|Jg=eFQ%Wh1r8VH?}I~Om0-_gWoa%z@Dv;IurxPe!1Gg_{WPjPg=T~%J&r^Z1d2rrI&O-fw<zrODGjSGMHn(U1cQ7)@TP)pQqt0jnm}rC*?W;1;>K4WBvUFKbY5Z7{bTeH&nllP%`qkWO9xyCsEvfws5xpQKpSMEoW}R;Ig?Oq-fj|`=FwQbB|IWZFzb!Bva&K&f_+0Uk4Yu%T2Rnkl}pyr?QWLjhL})+ykW|rt~7tV3Dto(7FX&ErLBh*USmHrGwB>t`>0v7Jy@mO^)e(Vl*z8O@Pt+jRyf_{qOMn*aiTJL0zKi#%PsNBZyM=3HNaOC<-Ccb!b$gyTBQm<l7Z<%pnm{B5ZWEkdal-a%B<`V&ElwXfpW<%8NQrnLP@5j(O}#6y%Pv+go-)Rf*p|^sU#dm%MuVu`D?5kb*@=C5m{-~pWtEx21S3p)=Aaa7MMsB%hx*mg55}La_ESQj&e)k;DW?9gqKzPnt$PX1LMCU<fOd15omDn;1f|o5ga1%TfjvUkE>ntaEx*mSir_{c6kJ@r4Km|chpx}fhd9n+9m8UX51-X_yfFgE77)(M>k>DSNr>=Jk0*9VRymQ4i7j^6^RSCS4G8@u=U}n01hnYbJ_<k)!BKuP6mk%{eboq0~cdWyg|4eDK!^^FT(0_Kw(C=t4$FS^mCm9CMDbr_YGk*u??U%ry)T#kV!Wz4FujGLL^}|LK_1VXJ&VUa(OiK4G|doFZXywt`dYmhm7_&CCDg`>~CjbS=>9q)fgS3+U@QZZd~6V3guR@0fs~`dFB0Y#WAtTIdQST4><)><h)ilug@q{E6q#B1Kg(c@1u>x<c%DEjG1!hSiM6wwPBEVfSYu>SujZFTWL8^VmA02bp&>;`K%E-|KXp8NXvXt?|NsKgjCkP*k~9^2<Iv_y&)K0mR`}hr$jMol24(&u~_Mi3PcV|qraZ5|GOi#XKv^s1K+b&THMwXlaFP0W-6u#vD;!<woNk2R!bdGrSFZ)03(R>7G-sT&c+SDxE3yHbkpz`m&UR>ZE=Dx9t3bC!;(qebl^C?<j}&w%Rp~R_z3=0Q*VQJpa}SINF^DZAMl)C^{6PqS?&S`Y7c)}IL5ePD4@dfV)>bIjUCg_&O3ns`V1NdZKu(>d}|In=y2|Y0d1Zk-adYlyfAT<j&%zQ^EP(*xPJ`e)Kuob->y9@Mhpd${{+O6lqd0Po*orlUGl{s4q}!6d6&2;Tokh;Xy8<hwlMaeXWsFTfGFvrEAwqP+W%z-7qxACy*MSFl!$8P`Hb*<+am)a<B{Z;<|evY2_Styx?I0YCS{BD^&~lUZ^ObWz8#DfX*f3t9RccsEo)pH134)GyGD~R`%BZzGccZ(WG0~VZgydJO86o+!_N0hn>CPgR&Ou9&B!2bHK7x>is@BpE$z;G&f<nJ58$)x2`x$b_^Jq7+<V4eY0Z0!uC;~xSgPVg=7QjLt#2&p=ksLEBN0bgL!}rRx|Hmr;ycSZzOGg6=z5TMe|<k1hxX&IhAck*IJcH#Z49jXs{G{|5z_>Y%E3Fs&gPTAvG^lF$gW4~lHUP+0ovQchG=eiThl;-&P`k|5`!4!I<j5DoNpL)M|6K>2}W)lMlP+GiDIC_Yc9Sa>Jm(q-gWgkXC-%A-3XE{?x7KePkIIiMp}|MwkrZka5z@^`1IaWH&V0+;FJ}bvvhBP?81_fNxBG>eH0DY>mF!8bEy13Bg)dQ4qRQrBw(WI%jqO7H|Mr6sC#c)wGEr#dd<|W^!Fl>nLQN9ro>v?5;#2Vpt!2J3-5?OL(NqfCVkO>?V@sr(*I#MkWoStO*~NDgGnT#I8q=CwZrCB4!69)0+oMaYbZw|*E`ttW8h4P9e|n^vS8Ea2t1rkyRwEDrx#V{bdgLnUsYfQX1+^3h1>&!!;m<L3P_F!FI&!XBF9S`)hu3GFVlQvyM^1bhe?&!21lqMJ!n0x(++aRmv%UH7z*1Z%$QVm*a-SJD6uRCq{2rMNOin1n{=#0F+lb#*<Fk-X@>x*h?pg}j#V=uoztTfNUn7X=QJUL*!CmABUkTv#=;$H{O6v^D;&_F%?O9VYnMsit@^JA$u!e@K*E_sCP*P&f9Ar)s*ob3X<)J}4r+DqBk=0HFpcFLREpa#Kt<1dFJS<f@3V<AM+25Zjo&9IoGYGCE&5+#5+LiSnf@i^n7b>Ac<65Zr94v2%?9RP_MiOd-V7Qq>+;hAk01So9W4;<e*?EhnHluX!(xK-oRFc%czw(NmA`Nm025u=Qnzn@q~5*-4Oqd-6u;fm{>Q9qwu*_o5vUYH5<JuO4heffU}z`qg8y1nG2w;GT*5Dr-{VT;aRv&+t&%Xosr<bqYe%nhr^;(d=(!OMiyqM2Ny~-#(DGHTCkk~<16lwal(R;3{s;t;SI)gm&)^LG9k_S@JKC3$$>Ksj#+K=y;KR#2l|*FBg2A@Y61zJ4*Rse+9b0vZiT5qTLTc`QXj}+l^{P3=Vb!)B75|6GLa?{!MhB3e0zwy5GTJFWiqLwoQO>WyGFMGMW`w+i1|tJUXf7mg2AdHc?#2t`as>|zeurw5Zc~~rbjyu|+WWQN@*ThIu?7`3mN>q3Zc9{R)bqsjVYKq+GgjH_A2c#%MnN4)EEb&=;7<vVH<L0_K}@45DY3JZgcxHJ96*$n{M7_XX&##l_pu`~)za9LmTB{bq6$j!Y6ufHkutu0h(A|VjtwbXs_^WVa3uF$0>ReXzhOudq*SMlm{SY^8^Kc1v3-C?e$BemKgWn6EA!*a$@jlW&`1JE1w=jpNxWv7Wbhx_;P%myUmucRkW7Mn)3-z_jfpNv`N$TSOqB_cAhbaMCZ4HHP{Xwe^t$5y<+gQ&7TBpzDa?P=FqBR4Pk0`3lkSpEoltzX2%BwwU2vJz)Aa3xUf-mJbNQi=qrZ_Py$)UdIT(Jg7aYy{iXRPmZYF(W<+`T|ZCNXBZf&lZojZdJ>w?|Ur<w-kIBto-YL1Q>?EyW(mlGppE8hpbp_EdVMHHfB95Y8mz}8Un@yJ-;WHYIkMK6`)BiM$)oL)Z1O$^jF(mr|#%BIgpioz6OTSeT78JC(b28Hv*5eD(AJdULe`b)Do*DpQ0nt^}~fog4~lz`(d^b*kwQ}QcUKPRt+O+A^n;8(ELP|=eV*4&Mn*f*R6?7$t^&7EF6R@GCdx!4zX7tW^*naO5Xc?6|8IyXUXYVOm|QVfu|tYKSv55COLb7{!GnUluI@;+~I@-~AUVE9YFG%eVNtMYqL`TV_Rh`<aZ!sDO^t|q?=;s#z_&Dkr(mCcw2)FD|k;1NjnV0%|j)Jf{o7HyM0quFztlps{4SG3|aS8FG+6YDOUZ}J%IKAm=L+f376MCUuR07XBx7jiN_=wYIOj+4iyoO`D2$F3ENl>S8{A~gL5*-R2Tp@4>FX+zn@KexMV2S4r5<jHI@2P%$DU<ZG3TugeM2c)9uN=MIf+D(EGRL#KX$+G%N`d9ng7(UTkIWK6FzX{Pu8`6Gz-c>tFe%1Y;hAby!0rV{VugBZcEmn)r5`HR+iWAY3U|~@z!Gb_V^^To#2983do{e8X-Mzwrsw4A+#=+TT(y$!jVQHIyk`rF_8=#ELQ~<x`h4G|{S*BK7PL1WHSYZsxy+1$OmXb=0?9Rj+OQnzB&G~l{YS&%Jv^a&{M^`d9$vPd%^~{+Tc{&o<lR?pE)d}9i3X<IgC|7a-96qpz%hW5r_Da8SPl|N+ItN$m0-k3BsE-L<lBG?n$LV6<<kZ(^BOs&jrP=UJf~HND(zV@%Q+mDYGt|;}`7hu;(bhN@$PZ)r$Bqd7*e)~F@lZSk(%%JiI=&LDfE%S^kAY;PpkP?bYt9p0kKoH{u%^_Nn2PQ9XKsL9<CzQ&t{^83a#T<mwedB4SSSYDXq%(29=6&kL&Xhz78+)QO{3M@<57;1UL71CV6Hiky`KGq3>)N4Suk^<zv7{)%bDdy`icYQfnN8(%N8uOCi1YYRRep&4`N&$xra-VTl^d3WKMW2{A?<Xc~?pGpuN?TTh(DGXbMJ-FTHw*aY>kIYyEk)b`@(}v1`eCVF6~$$dQOa<~BMa>^U32ndlgTkfF_j+*nirSaEz#hkjqL!u?$_)2l3kLqaykr-hZmG_C;77WT_{WRY>`VuhFrFV+OuyKVAIH14i%JZ0*^>JFl^;xKTu7ShcqwrLK>+UrR>2OIE@haw0>E*?5P48!1a@CS_naNX&)8r)APg<x+A*?O`@fIw?l-s^QKxIoc5Cm8Oc*Q?RQa5-&tLW!iQ@nodMfG_BnZlO?YeMJ^WG)=;<mG82V*Tp{Ytpz+;4ZYmwFI^V1Ghe8o<FNuW_-l}J;}CexnAH13{&*J?XmkUr)`htlTFT5g)m{$O1@?$Q-hD<#7f`ho2cDLdQ0jDJWuQ`Wg!l_SMZ*}>DAgsJN&@vWJOA|w1Qs^|J6DroRNIPfeYGmT2|pB%u2?Uu>Jv4h(>IKw%pTjbnW1Fw|74C5sO<9@b8Q7<QIbwtYlycsY_%26nL=V2Bp;-8PzH2{u6QpMDks@|47Y2^NYx{BOxb+7XcWJdY4pf|i7?Qd#tyG#t;=P#oU3+-hAK6k3wVf^DLq2@_=1zN^#Z)bbSTi_j^t7S*B`VJARTo&KMi*ci~LcW&k$j66YQk7RBslt9V3&?q84u@gk-aBUl_l9Q$qZ%H{XR@kiZPV{TN{SCK0#D5|g$(X>NN!pz+)CmUgOx9COn9;5WQeFLFfAr<`k_Enm>|vD#^(R#ZOQT5fX30l?#FN&Kf~^-^8g(WJLQY60I~N?h7*PH_|G(A77h@|asi(2`9=2reci<##BA=pkI#q;VcZXLXG#&rYf$0!RRk^(3StW46M__=OYVJqbU_8GDnPDTDo+&Yz1XjW-LW1q>^X7>1um&wHDo-D8TID!MH;K(XRv9O8gNIyzG|_`hzB0%<@IDGui{F+yaB%5gHS<V&XMS9&P0OPHW9kNc8@6r~u3Ye2Kn!OLaCz5BHfq6GBG@7IdFoAI*jA3XBI1o<Ct)&RX4uwQ-~`((j98C^c0s1xi)p${iV*_W<0WFTY6Pq)o0QR+OMd3(XPQ2`NnWk?Q#b!CrgIlZ{WyLy^-;d$D{5aCtlt@ni7B;b5Y6@6iWm-5npyKK=1Q8W}asnxgV?B1;pEAfU>BXcttEpv02jAS7~dLoV9Vld7)C742&?BrlZ4Qmz|XT>>1y2XNY;q3*-W&Fu;)OB2TULm4EA<(eWw`Bl+abAzez%50=#SV_0{=}Ik@qB3FopV;`Ro_PUZV!&=fQmR1NU$`R5l>9yphTNsE74z~VaO<|-&FSX#ME*Rp@Z*mFM1*Q#+U$1$}Oy_9CRcd61c3f6oVYaYk~c0EAEBWT7;6;ltMjH^y8r)X8LQci8+>T(VFv(;Tj)vmzucbTt;T~nr_~099L+SL=^G*8xc_)k<#p3&MCqU!n%#j8ln*YBzVA1u+FsLxTlaa798|_=&R;>F;vWlk~jm#(qZi?1nIPbJ%czfD8q*IB303MEj6oSLD^m|UFJmQf>WdmEKip1LB>G%WL88N$c#(0>8qkU(pxtL{`u>r*u)f$86%t%QGBx_0{9$?_XPungUYT%;;RPIbI;p>r>Q=T@mnD@T??_R2=Y#e)l+?irDo_Y(h}f|;c$2ut(k=}R>>Zi!L9&IUe=7~xEk`hqEAR&jV>$edyc5=2CaZizz)^47-m+%I`fLALFp)!TmdYJD>eW#({F&kT^)c<@Rj{gGBR9NO)6>Uqx`|<I*<r9l6CY{7d-7b=7@Y6;Wm)!L35%HCRP)rFTL>ukqR%MU~*!10|~yW$udE&4Wg_)uj6EDzT!`@TCnE&i6i*Jn3_huNyaXAN;Do7&9{V~5GR1V2+w1Kd&ZwK<qy6-Y=dZszK&E(Czq3OQmBAU%9Er(N6+8@fJXNBrmG5Yj1l0gSb*b@3*&F3F@NKoC!hhM(NRaC%XfiuC^;?|4uso|+4+F*2QUeHn<82W=LvZj0f7O@T=pftO_sl`q<s|ZwqC{I$iwIRy$lt}bl1KVIZ7{tg!y&W2~q;0|I89Re<z>BK~Bp(+K6IZPMYu<UWqc&$7CTwveVR?TKXGF(`ugZYP<4(nUAO-+i=J<x579)_M&Xw)dP8-vfIrts-u*XhYFIyVZC!NQIwt_*Sl#H_lyYgJl~+4H;cBBdc@;>6C#zuEwqPRXOZ>h<4bF7aKHXMLWsl>qE^+d&1c(pS!{0VghGpu%>kpS*aQm}^03+gv<w49D<e~LiWJ^Zo-RZu3AjLa5{yWBeiC_##scOr#+DUB+6lazoKkIevSIGmk@jrL(dcK}Kqqy6nPXHW^-T^{TU(-#%Rz-)(W`P5VESuMz3@Wc)vbvS$_#+jwBrrp|6+bDk|<T$_=tT6IIZj`!JEoEYi>=07ETKUt(uI4;1_~GpbOC+9^7TLnpuZ_c$y|EN-YKRhF0D+W|WO}u0;7@h&Y4{hZ6BUxAM;qPoU1NU@FDJIHPR}ltp7{cjs;eq;zUOb+>Zw(_Fws%Q7ZA)@mtM0nP1Nn-OftJ1H^=B90d^R%_}X;gl*UHiTyY{D0o1WDJi)t$C*oR~gF>Nahtxc~E&r*(xoHtVhS;)eF>jqbV9(Sh0Ptuw|H*+HpKl3zR{(Do~a^oIrsF`)aL4W7|z2ZfQqd#!K$Y=>9G-UewMw`{Zi4bT?8T8C-!{$w<*Mdlg5;$(z$Veu0=qay2GK|3n=dto=K7*-3QQ2Uq#j;96oi`*YU6rb^S|1ZEIDS{&1L_ps%K3!`<L;qt8@M7?D76EMd})aYa9DwHvUgs72zGVgSg3;36jV`)Dy_8H#hu{h+qcPRgNvt8umG5Un-1zjAaI2sEh4!&gDZ+88PB@$lOz(84c<_#a{&+t*Y;z;*5#2%gR(v-cb6}(~tvYEksrQ%z|Ud9dhJ(v+p(x@*nTN2bLx&;D6jOh=I@2dE02{Uj!l>tQ~`d!<lERzP0$x$}T7|b6(;>AHTpSS|3f_xZ|`Ylz!pZ{ig<}bFmT!TIt!p@Ty3ec`+XhtbD`y^I?ruG`Ct3~moQLyo+9ck(9_N-PPDjoGgGy%tJv%=KEn8ztX)`%G9WKsB`#%J)7`zT{GTV!+Xu9`O<n-?|UCygj;vQFj1h5)1urvn9q-5vB7i|<e=DBvWGWb;EhI3Acjm^foHPq?hzx&5cxcPk!2{z5<mQA$n#jij;zY?2}8FfCCCFpTkv-fEndF<pw-s%eCVOp=eS207!Ah(k43qh4z6d~a}2l?|ghQh8M;Yu5p*Rh0S_!(t@2<mzRO6c{_r;I4vzRZkYrbpl5ZI+qtc0NIU!veAg7-%+iWn4A<st*|sgehP1>vrL-22%v95qylknx?)own1_8rl0{*??JgBxot5buJuoIi#Qjn-Q69y~7l3(@dd-a|*1$|_kcnhLz{`r-_!VG{r5K5_>X;YkJ+fzZ;Vf%n567!mK?uGdCphDtM%XaczcK%mr->NECfSUK(G#eMlmZP;BQciNxy-SwcamiY7`(@~10-f<Et=~!v!Fypb_K!mbU4rjVDq<PUfLcqL<?6{;uRg3PsnBRk~YfSZPGQ;23#SAPz{p8XA}*6!P%@!^`t==($F%%Zj=0vZc7oJXGNoU+FwyYfkXfi)CC#LAIo+FtqWLVEVk*;LqA688<8BNf;$gSW~!>@Zj75W;Uav<y)gSmNr$3$Ety4>A17S0`xKE?NW`rNLyCl)t$l^O2D8)4z54fhRP)2llkxaQbhEYN86IeJS24E2NTGlLrRf^<IZZS@zKwkShRE}@ztw4)R{*jwK?olTS<4Ye(n8O1`uZew)<}0!$jB`8NEwAo4xLyb<{*UG+~#sKl7+Pl!Kv4X(?4)yWnU$!cnvlb=OqcieZ>^bC3M+i<LRhJSSLIgnX?dRVyD3GQC-)I2H2F+r7?&R3l)}c-F`S~T-0x3ZE_{Xa(8<Q4ZGU80|xaQTi;yP%5W)zy-6Kx46@DM)T5mgarz`VQol+YUD&bosN_4SR-BoUrTWxos))<qyKlPvI%I!0dW@bR8PHacgotG$!!u(OARL%cg9S<7BFHaVTEV$(DNxbb7x!EmENfO?$}`&f{>%sV_xH6I87L&I86Y>+?*K_lYo(P}v+9cA%|7BH1~wz3<&T_oNN84m4bYOf$p$UaUSq9j*rf6w$wNwV(d~GdUh<X(AW~+15xEL@D3FWg#zP4;E3!MnOt>g@;ChuXY45T=l<wjV{6u2qk=L#~U{^~=3Q-zKPa^whX)?T`r5lvcDn(6SClpYzeU1eemwh{y#vol2x#`HolWO44i6H+a2Ynorz!aYLHOK#=kA}fD_HK~6x*Cg|6N9W&bFm)WR`b=dZ+w?~^2t@u;Qz$$JxmUS(hqptJ(!0Y-z;0&K7L<8oNdKKfG_Kq*ayxsJ5iYf*($igYcx@48)ILHgur$(o1jd0beUS1y)#@kk$%0?Op6wV|C6vJjc6gk!f2oXI{gyk)j+wTS!l3qd(5Eh96x=nH&D%iWCiu5m@3LIJ1jeW2(*F$YD!=ZIRLS!101wfEM<RHY<#dMU@XR{{r30&Kb(yz#z@F+S|Eb|fB7zwAW}-1Qi=@8Gz08zg{mqjRD{(4*Z|xBviE8TDO>+CD6W?pDyd}6q?*~%{b_Vap`;5!7j)J{DB+}Zb}}?NI0|e_AU4KC;Cdhc_E(euOn{a_z|cGuhlg?+0L<2HdX&yu9W{K7VOT$gVc1j3u_1rFlai7Wi@@o$olL5V65)WXC{M@u&r-&v&JO=MTdaoC!nsTsm#vvp<HKa6v|MCaYuBqM5Kg@3Ie9D#BtGaFY4P1@lndvpA6qLqnOA0>$u3PL<{lGa9h(?-!76qkA~n{MKyP*~yS!uiGZLernaSERH6`K`DbH}!UIHnRG$iOCJ$fpi?(?(5*s)7Z`uWjBO<t0v=g6f|9Fa7#Brhvu#Pd0&QZ)gmv{AXYyQKwnHWn26aJY=oqo=klesnMZ{jXQ=?p|g#!AHTl(Q<|bW=pk4_R>bS8&MHyq7QpG5Ph&q3jekfxqL`6jilmWc~!Q4;zO=Y;c8Mpn}2#Qr|M_(HK0OvkS#QTpipACCdBUyGonmLc)Y+XHuMAmcZ7)$QARqU)Wo<GK7?Q?U$X>jE65bESze(28)zoRcw#Sj_@0kTSm=k;0~iP8Yo&cqi7MAtbjw+ssgR`F+(};|A{J(qh*l~R6w1o1vrrxiip8>$Qa8>9h=WtBb=xSbw$@sEFB<)`Bkbp3SR8$qly!6;NEl_mqp<xz$Vu2CTG6Tz1P3;TIFAGaLqp@z@j#qbHOmVL34Qq27*iY_8Jmav+nNYx!<Ty!X{Xg9?}suF#Fj3f?l1N9%cWEDWOov$qb{h+gmCtYvzENOG<?$EMdrkEadMGApSJPwg0>2BT}3W@0Y_Fusd{~UWK<!Lhr_@}!AAqmhDoH+gil953YZMry)qADR8mwtQbZ{o6Gvy`ZBR-bSqQ9e6ToE#yiHdS=woT^B*+Lc*mNl9K*;s8;l$2Hs)}&VLSN-bqit)or!}3j%9%{Hx~&@tCd<~sv3;s6?s{*4FXX20Fw9X4oI^1&L0Kz=vvhbzC)#pZ+-h2_s_KzpbY|I+rSocLYBGCVr|bS38}{>ih_iXbcaPpUwY`7G{g=~I+Xmt-dGp7nb5WC7_S1z~vv)U1!wo0p7Sp}NIj+1&Ekk&#=78ihQ1;hRRo}M;ks+*9x;IS%2nYb9KmZgNk_aWjcr+A=k}OPfez7goJ2gc0DeTLw91!~XaL27$OD4wc+i}F?41H+(Ti%tr`X26Z707c1*<In}(jjk7=O-+UmzM`B#q-y#8bLtwm#Ll{EBjKF^i*+pPBcXmMyCe^NRulKKF&?g$50?a)u03a*(#ry6DaEs^RPs*TYHV_C;0fWu8>6x*kdB=jc7wjCY+8^NWkK5l#dDA7#N_??S80k`V27rG?|sF^D%+4bn!Bbw8I&Mi{>=Km0cBdmI4daf{8Q)3Fw)Tnu<r{P`B3rwgb2yc?!jtVnHo?C9mSyp!08k=-7Fv;|O^yt$<VPuvS2d+h3BD0ClXB+;M)DD(Ub$IJx`IvetQkk-4oq@5Z>3;HY|mccGbw>!8Jh2W26O(`M}b0M;V7E{rYu>7@Txe=>-9(-3|YqqfMeufRV%jO)K79t{}x&rToO*6S4GkIT*41%b471>!x`Pgh(k9AW6p^+qLdwXt$suV!<!Bdt~sGlTE`_GP0F{+TM`ri^GA2N1<4j-e-k)gxt?lnlv<_XYJ42W_n97j{9GA_)(<`;I^N$z4S3dLS1@Z%90tto-N{B;_=(I{#-AVURo#kYsIk$EZq70unyfz3NX&0ho`NahefCFuI)Rqb!3L76EGmI#1}>{?4&wg~_3ozTO`+Ng2Q$Fl$`|tR)`&(EhWY^n}-K@ii^uzmMfDv;tNuAuIs?dmtG1b`6#$Q*&EmRIcS0qUNJ*r!?S<)%rHho*_6F5^h!8Ns3a8)oA{r%p)c8>?F^6Kf5&gu?zY5vDCPJ*YRVV!l?<cEw`kp78;t92;Ku{Tdq>-&5f@=qtGcH8r?~n^?GF{Dd5*rh3_2^3+qgN9cKW$PEo=aH%U-ai7ED!c1F#{zY1J5mv~vt_YpW?xyegiDURXx-XCoThrRt40EXv{pft~8+Ws<N?^y2$GZ|hRP?@Yc@we+>wCg$MYr5ei>*S169?J2M^auT9{H~{E7~&*#1P35a$ntHBWif<Ka*-uRTt~0HJ*{gXS6k*h*J8+IeMk#qKavt-6crOEkCzv+X?yS)cz&T~5o;7Tf`JS^*&8S$9erfi2D||2?6ZsXG?;D^Q=5a2k{x-}KN4nnSANI2Q+f~%b&~gd=w^O$*)B)Dg^F$pVUw|(K@%&fi9ltoY`$&B9_iPT$I$T<<vumos!LSpu<o(RL#Iyons&`8R8Vz;&#u-yhJ$!buq<hZJ;P)P4da?*8*D1UmMcW%NADYh?ARR$--(!XmxV)Axh^b=Dl0pNUfHD42Z{#?RCJKuiamxlDvSjoqqzQdzNxd5koEx$w$H|WOAdPKYZ;c2ci9F*^YTdGHCo*BC5IAzY_CHr+@Yfd-E<yJ60$=2leCNY5QOU+g$nvQ0s@r(|F)S+D;x+);ucVmBASH=xFLwNAgZO`C4IAK&%siAW*^YbuY7}m%drdjC;)f>(r*B`E)+a4Ot3kY`-6U7nz)oRrGTNSb8|vGzqcDCLnX?Gvqra;`T-J>WJ}BxuULSu5?xzgw|yJEKel$Y8gpF?gQU3R&X3k7Y~Sij;~4~pm6W$5aN&xIEqtYh>zqY=5Ee7(lSfwt<VZ7gcK(UpvJjNx;BhB~ukksSVuw6LU+&(jP0m_CfL@Db6!wg%E$QDDKb$93{rIqk&1JB=q`4Hu_&+!Oy2Ce&Up1o;Ex0MI!qER-OyP0E$2gNRtJ2Er@r!5sv15lZ35x^R5EW<%yu|H69LQ1}l^$L041%ad@x_Gk71<_U_N}k6I%UAPnif_SgG<GBV#w@Xjhx~T1He#!GGsYChn7uF4&=9FYzIv6R?H1vV@b?S5<M?ruc?=pYb}r&A;x^gO8W)F*phN*;x3MsNhrbSLYs953f(|Tm8xmV5>n>#r{{R;$BN!{FebyXzQLABq7+)hcWyf?&CL%Mz3TRi0W}cLNQAI?v$Io>)r2zm-;TMTHcggL?_DlXt%uI-*3SPaD6!pvwf)4XIgBkJPX>x%HXa;usn6e<qFd!^zAvj^%rE}kc?NFTMzra9>Ks<FgMp{e7XVChzSCW8C_|S4O>(+dX)P`7l!kb!uSrEBL!blH476T(dy=21YvzXWEPaUz77uLnFpYVL=LO1Je6xP$B+y{E*o{3fMt<xxPO!|lF#Iwsn_v#CAPVz>V09ipn6p_75-^A1OCOv}z_Sfd53*ToTu^Y?H)@UgwU0>f4z%$?Ql46dHQiGF)@9r~QOeRC<8{p{)C2>6Z^W7PT;Np)Bg7Tyst!k*?@@nHHMSvCpC{q9xeO4rz#ECzr89X#>8Y}-VB$88MM>mepf@8;N&8!oKA9;)k{%XIBEAq4G<8BKQH#jlSI$ds!T>LMLL^xo;79tnlEj$~gCoT@0eaTg^XGO(PH)pk&EMELI)YOX{&0M@zUdqdX%+kgJNb_508GUJtPT`b0M9R1nm6xv3oE+<tC>;i1Mzzs#}gcOfYa9Sr_8Ldf?vvfAEQXWdZ;Thpu`iaU)-rJ<~Xi7hO6O=GH~?=(FCvwv|Et4@TE;}0E&l-uLhjiEcF9EMbki`>QoP@PKjQm9>qh;b~9`hM9)lF^r!F)^3)9H>7dgjRso|)^rO&Gvyvd^#*s2P$M17nOSNV9jo9JQnDa65$vGw~28|)a-sbIA2bDO5-<In|(wc3lJSzXf*=*}D{sU}7aWWN@R*+Hg=Bu+<1s}}3rvkQlKhO7bW1TEz<ADmu!%tIEI|(_M*76@iE*nxt`S|@8ni;7`3Xd~YWtXqMG)8zxty|JRy26U+>Rh0hp=7!Y(^Q~7kzH`<B6}XCvd2nW=W$JS0wc)T?t3huStkm6h{G+0($;se^p7xlptD~c4>o)|q5dL}-B;rLszHvzo?YzrqI5X$*_sQs@R8#zY{z1iT*qXp36L+V#&Oq}(wsg6I5g}jqB59;MKzOGDF#GQ64Wk2K?S<%zkWF~kM>e{gz9=CtVTx(grO*gaBw2mx}u${ea-M<*O{H7HCmcLMv!jV*M|Lxv~AJDjwnh-!dI*e>>vUXD1&Ncc5*0vv-Nm09jtE$rk)6-1rmNAh(cl6{fVPJT8a9$Rz4&-ov`<WBi%dovc*%Gosa=C#}c2D!h2+imnQa))|Vvvo09|*aqESvNEqLz0!Kz%x~WFSPT7Nai~GY1nt)|Ysy0I}?7qN7AZ@`^%cLbO;CBSd6qEY9XyEAO2~=R2TAgcW;r#y9`N}Wc<_*Gx>4F5Dayw}L`;&R7*XS!jGYdIU0zHqxg1Sn!p1~w#bVrMI)wvV+ND|dmR${ezO7rQo0_SnIcvIT<{=NoV$WuiiPEcTVi%F7`)UbF+2fVbnVJEKX#`yD-kmf3D`Xv-FK9I_ZyG_{q)I<ADF*kk6ngJ#IG*&kgqV7@(A8NH*nBvMm-X(d^cbMG9`j;40;hamm0g^?niN&SxyG7oi>w~$C{Dfd+&U5AY^4@~~Vn?G+H@7IMo*?80`|&Vn<5~I~^>vyGU5AJ5E^=EZw$#^qo||2{3lQYd`YPY+`%KGkvsgYq!CQ|@j)y{;sYSaH11t+0&Cm6Y9o}Q{u*h*0XgW&?P9n90Nlv_3Z|d?<aUSdzDpw+gxy;}f1<x1Iv)#6G6jX{&sKwkk5IF-XgXl&1v!C{VpQ9901zN@oDIo=5m@gvMau7*<oiHKc!Ty@M7A9L^&Rq_^2q0~Mjx~pFqFv|d<P~!lNi7E!Jv;o?lj)POspO*Hq_5!9i>;Dz$n)|PoJF&{Aiw5uOJZcr99&c&qLyv+6MvUynGJ)`W&^r~8OTSHZjkS9b7rHL^*Zzm3j<+NPj`eb0&O@oUkwj<Q8re?bdg&!K*oE3oTuB|4)2koaWJ?^2`|OzVgp1L$0#=>fX{X5H4gzaB749oMv7|!rpJtl6-}%(C!wxQAfi-810HpW>f+Wneomm26yZKN8qpBSUe5($0;5&1g>fB)j_u#UdReKPto>Hx^yy`E%MZ|?2nk@_oA^gf+^xn9+zLLol2VVre{VhY6z4f%CxQw_{a6{YaTu4QZwtK~zL0J8&`Gn?#e*F{k;O$=$x!r>WCHg;M^^=l+p^R&_(sB>l~nX-b!H;K-!R!Z;MpmO5VduUGPoC`EseKwld+YCZ(HUhEi;{pykI=i`B(d|Aj9NXCDKSE>;PmKXeRGH>!%B(dUj?2d%fdSnIr|`<T2s?8z9_Gd@}mn5p|HT^!vq-TKrMb(0b-+R4ilicM~}WCMY+XnW!K_4wvxe96!(Du=i9@18*^l><78y{K!VC&0{ol*yhpI3%zY#R9ty|cy?lB%Qm>F)(?|CjsLaM6d$0xMV~D&%DawZfTs&`e)6%y*w0o(d3D@{;=Aj$+p`C6c|mV+krLvULy8h`Nr@w`)X#Nde*7RvE8XCkhi#mcT0@UW;DtqlS1wuPI=7}GvR?kTf`jZnz%R!W+Gyp!nAS)Hu~UOp8uxU8g<@<h+Bt5pfl}a3x?<jaaBeX3F!PL~O*3lMyFqZZXhE{w8i!cu+8N9MS5up&z+5qYC2ouXwq{ugMpyAqe{g^(qH<x^Ks_0vRUnPtb$xU_FG9HkX+|Of5DAh!fwGgNilqON>@>Z;q<n7PU1rB{6|&1j$<rde?9h`-+bBy}B?)n*IgF=eK$}146O$^PAGRel1502Zc-_bd*$Ir+F$?@dx9dFx)zFMQO<l$YLw$z$2xBXLLmhROpOi>a%|IV}Vs@GV)gx5H#tzAa>wIJ7T7%S{AabyC8p75DGG8V1Qcr$cm|mO23g{Nmt+LOJ4Z>~fu#Ip{pE|J&_fS+AT$;51dv3>sc*CQQlcOW*N}D?MRg-Mhh8?cr=2#ZW*%%MSVyQ)-Ck`tRF=kwJz^GGtII4ncfmHB){U8xbg3+@zYG|Sq9OT=xp~u;1SXOoKsoj@C^OmxGC1d9>ILX$%*ZNpf66qlLO*)kH8PXO|0{V(lZ^7JymnBE1!uU6?Rhl^+=ap@%$%X@!TmQ;d_Gi8JQFj<qaUPJ0jLFmn!~x|~@EA*|0Wd@ut3;EPVx-1O2F3a^#uVzCj`bS(C`x^gG?b@*N`-D_akySN8@K8@>6u89{)?46CURSSuRS4J;83Gx62WZ!gd=hlw447i*nC43Ow{GYBsG&MB7;pITM4j0Ixa|N=rcAOqWs*N<l%^FV6n3a(M(Y6H8-`DO9kX~v=z)}8>1X6BS8m*I(K0QYEDx*iE`Nq!^$Dv2X9AAl5o}sor+woP-Y+)p}?<?H^{qIq<D$1?`B~<oF&ZKG;=&|TO#&itHYI;o#i>%#M4MvePe)2H`CP`-Y%AKJdU{h`6}SYDM7h=-0a$(F&dbUx))o9opdTt-nG6r*%H6UwE(VYpft#k<Lpr$b@UWOJt{|rzWu1NH2k-gM2;Vih%&Ar+2s$r6r2(oUl?L!LfE>1#`aF|@!oY&fI7P6Kj*qbhiyul`<I4B(TlG@!cB~5C=p?mJ^3eG<;z<*NF5>5ChMANs8wBBPy&Vd9T1^V_=PPY<~gH57Q23d#me2@JBOQlQ?;^2pOI;P{zr;G(MXv})aTq<2O(mHI-ZLEkFxRwq|lmVoH5mN0_;omGOx9Z=z@DAv<I*EmyxEBS%%AQXg-9jhM46*CW;R>c#$JikOuV^K+hq*jKx9Oc~r)%ZWeX1os59;3)*M57OWRy8vt!m`V+y}Z-G(=81P)wJyPQWi-!4kFr$zdG{+PHU=f6ez0k!iq7P(9wPR`ZElKC8s;`D{q|%|QFoe?(-vqmy(cjBuz6<EB4;yin^Kyo|1W#wBA}?F2*E8q8Ja3$=eUrb3+bGB0TxOG5F{hYHJ?{Us<f@hBTy%5n{^BircURn!V&_E}K+|OHd!OJpp2e8>5*^^#P^>>o3?J0+Oaj%Na~QQ!v5$`=qEkMxH))^AIfSIWap0DC`Lrmrvc2OwF%=<mis6ZG7ErXwYV^3hD68avimufrMmRnh<gpBymcUx89bLAt6eUU-DqmuFqUaG07p&y=LitME^IvejvYO$E$%$;9@w#uPS+_<A&Rwz|hvA@!Lr=)Pzf>)Es|Y;dh}iEvXFRQJGy=(x5>c{4x1{!C@`^WC2Pzm*bT^3y;hf&cg&v+M+oiPVyB*<0fgsK(1aP#B%t=@i2agLxkt^63E!T>EZP^!7s<GewjxWosIl?tC4x>i^vF45kid8qMB;GAI8&^WCx-8I_y0c6n-BY(4LS}p~>wPd!;1PlAeqJF*i)gbjXf|TXF1irR5JVbaSc4J3ncWTxhcjcs$s4FNeHit@zIt3+#9!4j&kmHEy56oV>OE*{=V|*29f7*go6ba13Ce+_tbiz-II#53bp~5<$|)RMd{1(8_S2%20#6J8VriGLNSF#A)0uyrJRdmJG5>I!djga_u@7*#azN&smmIMPc4+tm+dZZ9*Ns03N(}guKYS^-Nl#rYRB)s+{VXP%*t~&ia`jiY|ImFgTM!SZnSpE74M8dr;*wfSGJcxC-m+~X*S@71?P}-6hT&j+!fa`G-90VPjP|D9tI_5!O^>Ek1#w!Q1>AO4C`$TMM}1jEZ)ezn{7|BJ+zy}6FF%0U^eiBn=}cMMkz#Ku7wXp95M?hnRx#x9ld&<u964RY9wr)oZT4P?sM`@X2jLfWqO6npq}T<i;2vi#x`(2HY>Ls`t$k1W=g#kQg1*NWr92(Zg`M3YJr$<&E#yfzTklJEK>y-*`Y4upaR+T@*xm?{6w-F|3NvyWfe^uf_=s@|-xFty79PJ9)=6|^HseA6Mvr#Sd4#guE(OF;d9a8CQek|IJCNI;<nNti;NXeEY(;z^{64ecs>ZOeF2LX&E634@JQL?mu;WJkfLp3@@B2O({VB$ia|Kxq*pwzm3>TbY)i@g@Y?T&X7CrR|;s2o_vYYGwhErr#NqSOQvLZa-0S*0HhhD@nt!p0=c^R8o+re0>>VG3gUsIdzR)w@%W2J81Yr%tqu{;7El?-1=B?~jm*RuqS@Ur0eM{y(R>&>MnWD9!D0Z%vo<aOH%!jygJbsHb}0bg)RFD}o2c)cKcnB}6$dogKj%R3jvtP*mpBw~;)-q+9}n+xbp#Urg4h79s|XQnZlk+8#lujKJ;^@|VKcr7~QcdV5&dDCGRrqK3>r&b!nLw=OJPv=gsR8<h+Y;B)^vfG<Inyyw~+Bfn^H(@7obgIu+t>*F{(THaM=<-*@9Ru{^i3%FZ1k{n|G4aBT5?M?!7?|vldc9S$T38VLHVNjP_`h3f?KAiRnCD|`A4oOjMY8ASZGN0KDh2$v`E(94vAqJt^2?fsDWjN8l59zPIn2mSao?R5Vwt5ZduR&DU={=VFNhx9GE8yVH=eu0Iuw2!zBIm8JwWl4Nj9zpjp{T7p&0M_@;#?-Kb2X<7?`bHZB^yqsZL?9zD$}@7Uu9pJQN~?Ac7FNo)k&FjHH&Ga#l>{#g=?>!%QYfi7&>+KRc5<D>QPmoG%{Sx$S7S2(dSY51?8KEy<UFIaLf9b3AW=5Okfk&3;3ZDaGy^IumJ)gWF4CV&8&?CIe*L3}3b{7nfvg90d?;-4nqEFJ5}(risCOM9p!GuV+l>WytL0Y}i%AJi`cRp72<MkTdCS^r8)H+oZ*NxrV5RQ&>cVUtJI67LgpGZ$*=kK~nDXSJa9_(T%ZD;E&`4Bl3eY3hWyNRSZ6?m()4iA<dNaJ-CU!`@(+KiqPREhC+7Vd|eQ~$|A54&f@{MSRo)n)c#o7N&ANq85TcfEnus%4^44Fa8($oz(Cl8&y2brk5Bw5YCf-zher@vkcd>%!LAN)Qybk$#^0PVkDwN4w?!Ini|NjyfA0Dwj0>4(#l$VUhH_u94TX|Ks=(Br^ww0<yeklx@sB#amX{&%VLPeYxXo?aOa`(UK6timU+XuM`?0!Vn1fgGfr$b}+<_+yKyrP7xlEG#|Dt}kI)f2V8B5@cN@>&OqeU^VmY&RFcFfK9!T;e)a-knBHDSHK`vW#UD<T9HDgdQIB|u(gr&dOxKT(VZbfQX9>MdbjbknLm4#PF2(RSiw-Q06}&)yDWwJRTUi8jU}g!0W(a^8@SMn5cJDq?ao!*FD$UR$V@WgLtNMA{6Or3AcQSG5=D8g3950Gj#kLLCcE6Vu}pND8N#s7>EkC|qYQ;pQ*{rEGGq#WJqh(z(U#7VQuKFBKb<zyonRkSk(2O&YmCDbx!awCagn&|*Q8QG!QDHQa9EZ&Uyqxw$O9!%aOE2}HNrswkQt+5w{{==SYVd;;gw6(MW+nl335ERjVOpaNx|x3stkqAjpFS}$2`!kpGnVx=%EAXM|&dY!S4WLBaZFa<PXj5o4dtC~m5MA4Tp_lu-`K%HUg7X69>v^T}97Fo3>or=!4c+Zw+cYS}q;F-7#_PT$ELPK%-3X?IH7>qx~@YNXMJje=&JJZwe(kqIzG1we51&?Rqp;WCuK74$@0g!V3_9yJv@^E3Iq&{XS<)OTbWd+cnrGZl#Vz9AwBhrGc!?Fc9@6`2lHOW#!Uzi>NE_rr6OX<HowU<CajkE{<9vLEg+S9dYUXN3eOZkc>NwyRDPiAwuFgM7pO*Mp+QANWyY93x8(84#Q59OEaJ%`9w+u2Ezb;CX1YpJcxb<=2YAUN8#for2Xi_(Iy2la8#-{;HygcI)cf?T=WCOSqPq;|ON4s2=n@MYdV%xgUYl%90Q0Mh?VAlS_$2Ve8qhX5{lb{Rm1zRyql2Q2+Mu@P!8(EktJxq@GiDV>;WuUwE%!#l$3ub)P7BUPcRk3KKmRIJFSoq-0zu#hPcY*_*q3Ey*;hQ$#HLJQl8g&?4{UC8C|Ox~!3Cym<FM_`I3!#w4@o-@&4XZ?kEgjl3wpQC2SD{}4LYM#e6?hw4|l;@8ZuCe&JRKHd$sC;tEsi9l&Yv{tCv;5P*&_w!mjyQ&3r$SqgE}=AW&j%Fw6(1ddg&`%H68!>5JWbKi7deefYj@%xni~w6$tmY|Z2A`;U(h84Pn+3BS7<QiC8l(lH7cT5x`nkC*UHY|^1*<0*iMR?!?A@r^_LA@ICO>`!pjyaeR&zt2S($>0^+(Z45X44yu5%KKw!GAUn@A<V);#hW(|~Z0KBuMrg{TO(yRye8c9iPU?T}Z;}=iRMUf)C$N@OWMv#TA`sLB+p_fE{6gH9|&25c-A|<+mw-=Wfvi+`Y3vN}F<gwxEPPk)h)o@4v7|k!~)wWVxQ!DURlGqRha64*8Y?$CjIKXNbvlbo0*7?h03~a`2R~7mG-(VOmDOEf|NMA1I7PK-cv=<^OOl*=#m&y>PGpPfyu;>j5{1nh031YQS>MSu^W((z=<=FS=#<UTJGV{FD^N-v~w0#H~CNXi^Z$d!?*uOtacZF8n7g#75Nz~qh^waDo#TS`#hzmS^h{Z>#90P@DQ0!h6sF`)^ris~4RX!*4ApE5mf-fC_6XDlqCwmNuN_pe)o@C6KtS;8!%Y>p8j~Pc=%z?|91p-RZIDL$|F6yZdDhlNCytTniAaeYEJa3(U`Ea_Aj6$Zz{<^|}J=>(#akHK?;Zh?)NpV4^%7LOc;mjKw9Q5T4)jxJEbI(=_Lg17d*p^c&(M!_Slo|RO%3N24WLrYX9DW)sE7*9>7ZLGsdOKJ4vPk};ieYc$wax-au}1$5e7Kb3kZOFiYFbf3;d2&6#SdWA8Y-PFqk#^9TGq%;_iyRxJSmZ51$B>@ACU(;BpugnKF8?4&*`nfqv0SB0}!+u&3YX#h{0AhIIox5-#&mk3iVX0_k?$Og@h#A2Df%hds)|v&d^f2iF>{5mB}F#K2_KS0r7Umv>Ib?A`B3x?Wi3Y($S-IQH<{NSW?eDYm29?yL)fx8HUTO-&>#nd<zBzjJT6U($G-_oVvzrL$1syF1X5Q1}Z?TtngV2i4q+e6->?n&=!Y4{0GWd{g?@$tW*Qq_HeymXbSQ#y#uG}JgxjAnMOpCUk^EHvoX6)HyYFrthy+*uulmbh}E2zsr;L=TCgg+4gTW*u?(riF6Jdhcw9=TThU}e8um2Pl430pkNMr0^>`3}>_Q8Jvm+j0%L>azl)DnmE~GjH(YIvEtrq^Abyxcu2rW+0;tlBFW<Jah1^qBZq-~j?beq}>;qUP9B^JsRU~XmQ@s}wB9e#Q1EAv@|)>tL8LA$jeV5VGz5~TLTvKHK@H4=UhO|mT<bkT`@Wy!0)`4mif^fUN;@p-{{O&m*$JcBur!e#br>~_JZSkGI^y}Q?;$?-=<shZ3rUjj+KPc$Hy-?T*1d~-LF4QHJnjzmrf3UazYRlsT`<2-y0xYPH@3KLTh`scsuWoFa_h!+@VlkW^BPNp+dTfHYf6{(CNgRQ)l6-^h8ZsL#_QOpG&BHj$Ke=T!Th_KA*hVNu_a2fXW6gzco#&6{LjhqZb+PCbF^ASFCXbazgIQyo-YXuaLGl?LuMHw{q8Wwi+FtBUEH{@2rQaSl|9bz3}f(GrR88%}tuomw>ESZ=6uoi!Zr=QXZR~|yM&6X}Jci4>Rrj<`5oZU!X*X)ajntW?`#39<t#TC;@iq%;bcpn$iB9WQtvEa^Ul|0_v=c~6m*Km9@r)LmIlFJVkO6*b8kSg);6)s`GEvLMk9W1cl*GNkl_w*nhJrFwaHdaPjHS-kD1e^dm^7BRE{t;J<sMijxqG2#*i3bX-n^)NYh{kIoz;%$hg*(|1)}&n%G_pL<etp1`8ko~)a8F?sfL*UpX>6ii>+snvu`}Y%lj3rKBDUnsWDIrDbC7<!-dAnYgET!8uO%cV&6}Y6E5IVDnO$O|O$J_nGQ}`!hux8W0etpZB-)78Vgje0HVFl6sLQ->8A?1GwFHX?+A*MxRbhc0HVC{){IoYTcTo}K>AueN?n)aH+Li-l;<K3eS!t)7S1w)>$PUYnPYMynOYak+9YY&-lHap}F05}M9g4zJ3b(q8;7RlBWWGe?P%njP<u`rU>|>T>nddVIpvLv@g^DiLeERVNK)P9GFIDnx$|-<FPra!Clz;)3r&2xCMCFt*g!_b(h6(L{S-<lK4PPKknIqpo4FwMYMAqQ%gBiICfCe22&7Ppj_XW@=z+-X#v>Yg^6DX1z&l=YReY2I({QD5&odT~_@r~y#7HcI2-%3G+AD|QmhT|f7i^fbyr2@?~?@Ee3J5<^zqW}OKH}9I<<0pmJ_3;4o$pqvCuHf|-*BS21lI!iWq%lb?uHIS_rr2FQJhwY?pd+qEioXtMUt4J$)PP=skJS-knde)zi#_r?YzKUN74YlnF+e#t8tw5)0yw@=JMWDWE*lh2z$H$aP>r6LADQ#&Q4js3=)c;^8*a1SS1;~#>Te7@RS!|$VG=rU4f-^<E~6I`o3-ht07N3-U7$kSv;`V>=RBqh3;<|8n0WMt<*Umr^cr^0oKo(4%7NaV{fr{L^<s7Y>vMxp4In&s4>@p6!K2n&f}+e~A(#aMseQjdc1Q@j+f%+7eGedjwHqZK945|pf~oXtz?>uvC_vnu;on)#CWG*J*2Xd}{AL;Av5SN8zZ99~`-{v3wQ1<8ZZ|lB@3TT3;OzLJN#q?CE_tb1G8ri%GVX-Re<Z#}cMr$<I+j=`c$y5!sn?i2++-&y2w-IgPxa^F8BbTK3I^dNd9SKGe8usfgCOzN(gLhiS<d+{QW7ryz~6V#kq-93qxgM6KGSf~6~;;rzP5>mQ}{>eO%6VN${HO5lvLj{!%y##F?0v~euM`sLeQpzO<%{0OaZ*La<TI*w11}Z+3J=(yqXx43ls~$-5>uUv@SX35F93~ilPb@8XR#Hk{jo9!-(M74YqnD+6#IphnSP&V(pIu79IDDT{MiDFkuk45Nv5IvtbfulaXI01lF2MowpFSYfDA>ORvk~t5+LLb#;)Ia)y2;M&zymWS5HuUHS<hpOy+)EmUJ?HQiviSar3}DP$s8WTjMF=^vtG`HO*m_4IFf%}?tOIjVnW8Rcgl>ny2U9iV!9)jN|^@(C$?9Qf=4=iwXa?lu@OKD2jwU1V*lSKutJUag%6!2e=$P3bK@x4S#|tU8JQocf_@r=RRfXin%vSKBp|at6_nDxPH99<NCyk>^ae9Z0B8DQg;1m6iZKZ$X7J-Dw+CRMhN^C~&H%`#}u%rIW$iVG_yXP{EG*AP$6AkSl1e32FS38o}rcn!Aa|`>ad%D>P_7VVj1}UQ*N~X=I>pix%4yyjTnj<qlRlZ|nMEVXo|J=08N?-M3Z-4`%O4u~vfA2vI7(R7xk^hKG%H6d5N>EEPP@gH$-0#;-{^y|xs-4IJud%d_sM&7A+Q+vPO-^yXY!k)6mG@goFn+2(DaK9c0j%C?gJ10oI}t>sPJAxI20e&$!Vy7tUx&OY=}i*K0GQ5~Zn-t09$Kq<=ER_ImTC~ttBh>TXXGb#w!ThdbGM7_{IdyzU7kf4e)OYVR;#hSRU+=N)wD>XRKPZy;kYSYa>bu|g-)uH?4Sw8bK0-U0Zn`I6rP*@NNXf(uTCiXC<2_u`OMXAw#r6P5EwADBCef9Z^B6_<q@6hN~I-2i!08c1qKilZ-{8&sZC~JQ4PR#Y)n86s3{XqcKl*_|W$c}Lo*>>)MgyU5JPtF?QAD)1tzlf!x`P)j4j6a;}L%`z0sdV_*d%~cHp|tU{S=qpC6iMP9D6V7TLOJ-q^q)iQA0%op^FD|tmloNbkF&+6cH3~dDZ0w4ueA4uu0Vhj*Ok$VOqj*5^Kq`Q`|UYA522g}88PxFj<Cz%E{I_!wR}sQ<$E0=%*d1jv_m1LA{>BKI%*P9rG;)X!(V!6p#oNlH!%(9)>r+3s(FU?iA|L`f=eAua3K8wn9ga{Y6=wG={qVuQkr0xgqS%&I6rW*ta+F;fkNe~y@J0q!%Odzb_#IeAms+6Jr2<|uZ*k1M4qLacPV-|n}zjvIgEEZoQC8RsA?Ia-?S(vrp=95-FB8kZ(e7^ox0h6=WR(WbTI9DaMs&xYaWu%FtEQU;Aq>lIu)Rct}5MKR7kzD>(7A*Smfk_)c0<)*!P^CoQSYt?romf?EJGRW}y=`0`gq-yZZCpRi3E1(h!ZS+v~T;Pj%1I{mvxvzxkWR;SBW@UVuocKVLHyoT3!;X8VlbdBlZ<kN$&X)ekhoM##mHUby@Fln+B3H7os75xKoG!A$*ALD|`7D&h-k4A6WTUjo3m%3;+7te>d?2yxzsA!C-qRmT(L&}>#RyK~7Y5DE`8mrwK(ghZB6muT%^DnqPn5pl!L{#AMD^tO6K*-x6BQ&VVcKz=3WQMJe5Dc;x0tV~X^pRmQ%y+h6*q7v|0(N=A5fq;gPE&?>LCehz5snRRgk-z9A#-so|NR>LbS=SInCytYTg)NW&yAaBsi~X0Z7N=NtI3YmLphK7IM`MYC%zV#+H1T!kpC0h*>|r{%ye%{aALm%<POvi}xol@o82p}CCRW?~?Hp~-NR%`GRp2y04p^AvRg>z`W)O&=PVkWZ07eHq!hUun`jb6;rvrgOh{1v^won>6bI(9kQmU96y0ShPl7=t&d3Say0AiuXPcXZAak;Xo=<Vnt1t}F&pP%uQYkr5Y5CdO;N9KpgIT0Q%>gvVpCJ}JXFc3U-NyEf20X07%vJzgRFg(1|{GK^w;zIkVppvtd5HZ@$)s5FoV>Z{ps^FKfNr2%ubSo(kn|g`Mb5~m1WBc`y%F?!NsyB+Scs25U>yK@K)`%%^%~lc})`0g)QTEUjcnxxk#JV?N;W;(AL@17FzO0eWNRmL^_Pcl=M0+1opWHi0f>JWC`>W~811YAR2)|v=Z0fxeN6V}<pC;}B1JgvBzm{th5IRj%0!&oN2887rs+?VGpBDk&kn>vO-xJXd>*WF$gm2PceByBf$tTuHg@8fJ_AAFH>cIu}iM?^+K5_J221Rg(B=@-C>l@BQ5peq2Zz!P48;XY^lDa##10Tb`u46lo;a`O$hbF@q`nUgN7?A<ktRoC#OjWl(FpRvRVi>Wjdk{_d)l!6zi4u2z3t&*RPO(A57<a1S!>N;135Br}i+gnPT{u{bvME@MN8Te${Ey&YbgXB(2^M1@KO~OJeZ|-wUop;CP#7^VRSIM2=1;Q_8#Bw3X3|$o!cN#J2UBW4HqpXZR;N%;&WD<GqD$>d)=+N|YnD>>jedvRm0Gil&M@}=z%VYKEf##@5A@<-4H*bxR1hwtdWty<b2uDMgVJF`;9<PBV5|Cg7`FtMD!%c1XpxMyjzGNs!f=^BL3lK*9Q{|YaM~U3>TGEHdA^?m$mC!tt0{A;MH{qO^Z0@=n~~!O!Y-e~D)3<mRji<Lr)W9-vSs7ZW$gwH+6r*;Dmlrh8#<g})w7Q0jdTcwu7!<ly9p>_cC!j!MT1uQakJ^EAXiyMG1Zi0GJh6f(6WoCQ3Hm@hqLvn`sHV^iB6?03jnVr)WjrS^J@Nz6OHZk_ZIK#&WgK8qGLwxj-V2QIYS}vPR(&Y!sBx>u01Y9RiYh5Skab14ill^27!F<V#TdBo_U!<ca+m8pB9VAqQdz8S=)u@a4MZUNXZxE-lmVH0y21Ft*PbKyTeo#MD~mZb=fY^69-93>Z7LeT`Kgp2#hI=iw$N|<kBDy{U^_|T-4I}q);rQD`+DV6}(~VmC56t$x~IBnv$y)Y8khkl7h8Si*B6Ba`<AzaBQp1AeRqgC+YYE#8b5tTBy?!=2^WLo4OD+94Kuc+qGm|0MZI29AMi4Fnk#%luZJ6?0Pd4VZ5hiR$5e}t)nGa0$FEmobkU_!VZM65!^VIL#-sEa+)Qf+?j6{Nl=QypY3k8{=#;_(blUn%zzL6g~<rE8db%n9Dq<%0x1RC>)`k7+xLE&b$|#Sbu;Au10E1C4Sao%S9&@D2(V+C8-MFmu*pbFy}dY5a6o%3e<&p4{bgD9gh;$Ier+{hsIuiIJ+1xZ3SWx1i-Fx4eSOO5ZGhiy93IQkO)iA$n2Fx(r=2`(?87e;#-d)H!zLrpQ$7!edDPkM&!3~p_Jn|<C@$XS0X`xKJ$H@M-U15F*u~W{O^c`(482u)BKpvkRd26^Iq0;_XF#yrY}DslEGAEAIR#VB7{GcD0<jh_YjvbtGRvKkqsJWqLh(VS$)`7)B8&ivcd9`FV>8Wq;s3h_VpPc!7fqppY3s8lZrtAb(+p`4osWshMP|AW0Vsx52u%7PT+gRc$B_Jxc~TzH8@ctjur38YF1ziLju=^=0Un}z*~7pypHv96s%7mszAZXO@qj69#645@BwtT+E(;LhHRDVW;sc@Z5fVn5{!Y>z5272binVI%nz{LuS6q|gH6aAU`R(j%_5VyJhvIEQjH!N661k$);;G)g*1)6a=47&xI=g*}mywZ84rv;+5JPFuVE;!<3ZR=w;n>)GA^LtCLd(;3mUi<e#8kqLhrzFYl|o(6O%Mlt%^vh8KGa6Dx7twHNHnFOCCt|NIil~bT(M7`9H9kzIIjI#aqh{XK5Wx`hEwovgu*3|2`lXzb*}ho8T0H@iXGsdeeR6V(#CA7>I!zRV$XX@C;R?3C)T?Kq)h3jRQ8^ih2rHZh_aX1$51XzVMv^}cpM5dI($y~K&;b7d*Fbh;6?9rSEL<EnpkLz_9V)mb6HMlWIc?J(?}Pn-+#piYTx4@nJuvaU7T=fxq7;wrYBP*a*=TTmyP#vJ_^dDKfM%}A?i&W_m!6=tTQ?g_pn5XF=nW_nmf5Be=pFB1|s_Uhm_3e;t(AC+C}AUoVTqE3w5K(nW`6QU=I-BNX$oMpD|ms>99n7&HK&=Iud4}=st5p+IDWm&?~<Sh^I!BxSQIr6K>+}ZiOB|>!xNPUb*OLrbZh|%pdQCvFK|bhN9U<Hn;o8H)g^~)w>G;e!@xpjKagDP7Ix!Zj(*P<{>{{%Z#uaGq-jYG|6zV*Mb4bbz6GXe5I?!hM*!}#hPAbN+8kJbqcYy3X7#YAfe0WCfekMme|&vx+$P6cR(?oZIHpqu%-EyOxHu8y46Y=2~eqQQFCr+gO%67P9=BRNMy)IiO@ZaS#l1z@MQt?2lajN^T@c9`ZzAtgmYv0s@K5^CNKguCn*!V;m^cQ1(zwJGHJo9<IZiS60-Z#OELbmakNF7#oD`SJ)z)-EvBm{5(&yyr9ky|tF>Dx5x?PygEOu#Tk)H6Y!`eH0hEpQ5In?qL5KmxH&0s%t9vK8d7=&Jh&r4Dz}Tq>kb!p4@Om*3!mF4-7A~TE_SZ>n_=0mEzktr#CRV%wSRq1FgRXLYQzO|Mnx{$C%>l&k-*iu;$#FYSfg(E&lM$LWMRsp8*SB&x#IS>&TqqB#Ac@y2D~<ZX0pk7EvB4yPNvUyQSwvrWQLl?h#y}H0Lsu>8Q~JIj1&IpLwj2pC*0m|*+E|>r3Og47-v}`(-m*JnM<r+U*q&=gUL=f6(5Cv1B#D2>qUu6hv75o7DAP)bjha|c)QD-y&~9`F3?W6+V90_ga!Vr1mf4tp26%OM(j-~M5cSvN(6MfDaZiZlE0ol0UOe@_sP2_yl`?`+LX306OGn|4f#YHQWfGQ$`e~u}h)lvhvyCl=&Ris54<)C>`lIujG5mhQPKF7Mtxbg5p@$OafQXJ-OICs17Bbg-Q6NFUXz&>t-0$M^?o1}k{~h`gCX@n<93kD!6T?q>)eqCj(sQ@)azQ}lpbBk%aRB;i3yWw8uBgrAb`q66+!zTP>4f+ukAuB?haYV*U)pR*-od6<={)Tyk5Nn-XSkggCI|SN@j=naaG>kptq%Rt)FC3VJq^T!hc8kh`*K9y)#VW4Q9B`CVI?}`JSC)nTuwsOej7wV!*rlhqs~T-IZO7*zIAJg1y26cF#>OAPXCXJ&wj|#t#E8Ly4&FCy#CJ{Yf&y}p#U)N0x)qs$pyYd7!`G-Cytja{*Ny$PTB+L-!6B9(UisbM8HT-2d_th(}&=|IiKDejI_Bo8!)4_Vc*%dbO6_(J*Ca*Y&gjH{4+?vE=&WX8>tTrz?UX@bW!ctePvlczE)Pt^iEtN*mT_jb}&~sDDbmcfPj72?D2(1)e^JLQ7Z-wrK~|#n0rZGz@!U;?<VxXHSK}RwhM8EWLa>-?qP28dAK~cBCh#ByRNLvQ3Il)-=vise(v!W^s|YoR{D1DEkBpj>l)({wg=>E`SzuyLlsrioT|P`l%W_U4y!v5Cg(~CBYkZBOT0^93Qv<l>BHGNpVX<2sH9p!9ldn!kE<6AEj1#rYm5Ro9e+jUU0LPIGS<%2yE(Wjc!0d9DSbw%jMkiV3s%CfYhoY+#M8Eaf0Dt{zP~ZX5=~n}ll+msFFAjC-2K=U7?K;`%Y$S^Kgy?6b)2jAN(kb*iG;M+ho4&-hg)ye6R##U(M=F2_6%1$yzGGRaD)e#)Y8hf*>Lo?Gpn>J4<I$EO3%FNpX@w_GLN=CVm1hnBojz2Wv7H1tRE`~VHKq#!5Ap<f}kMf*qB5@NaI^Q^XEg40ogP{GtEMJ=K(J;gO<?>^+6iOtDP;saQXKmj2OsJu2wq?OA#yH{lF7N;qN7X_1=flCoT$i01vl$)eVRzZwo1$62pfADr@!3W19*f(UMvb&zV!=4`mpIzRm-~@%DZ7Hpc{*iHJc*=Ek>x^PtAv;aTaz>bWbW;i#|}<Q0;T+KiMA`<Lr`Y&fj4)dh<hZ)9K3FT-y0?ZaLj?qskQUC$^y%gqiZ@zYL^t44k_AopzZ{~uG!o<~bsBH$SIm$b#8yqlmt0qS%;a)}}zsr|#W+39=Jf&gW<WQbC`ns8qgjP4oHa}k3>@T`@L(^6dWCY|0<&hck-ALza7a}5Yr2E!PRA^KbngtK*i4z+AdUuHUOB{F17*z(9j@v`wQ)Nu-<;sax!L(2Gha_{ZHTn<8z!L9LpkZgeiqKX41D~rqF^c1BW-4YpmxolGVVR`XvHlFj2yzxhazkxCE^3<N@yD-Rzjw=PL*}u9UYk8LXvNelT^m`Hw-W^o<PM&OGV7<XYLoNJg%DFxY09#9fwSdRw3ZF8t((slo7C~%}&9Aum%0P`IhEqoj`1(|HV6W=|1Wc&8kd^skfYH^U!T{0**a!v{7Y-1R31QFpy7D{_>PqH=>aW<a`6I)WpiymL$^n+CBIO}ZEsZ=3LlN;9cU7TB?U(~t8R8aUnz%ki`3lS-=*{ujNU{8<5m>a;a;kzeioVn>#{Vn5xA_5X)5PzE2aw0QOQ`3?%;lULEBnDLk{Hx=X{N)xzpSO`#Ot@t)%(eU{}AI{#m<Wgfc~+H)Agx`aiJ(D#Pi;0@90{(K3No+-2-v!(NMHF%$X6m!%)wpuy7(r{2j4U!_cQfeK{L4r`p`plM;Zx&9UVO_GLO~H;0<1z5QPy*g+dsZ^Z)$G_uBz$J}vWSVQpfUHgB=fT3&TK_tyXtIlfz*M7!31uJsS;HYCly*Fcz6tiYa>Ns@1rIcSAc){j|RDG53D%IAxbTyc64UOCyvK5j~1x9mA1uOoC5m2h<cx7aHIQSjAzb%MN(4s2hhz->qGq4u&6Bt6n{xczA1FS9pf=C(}u<I;1SMmY@?l@^h#+0l~DJ9JcGpOQ7jQzNYCEVE+?LIZTt>(IV@AJD=ZTct(<|H9W0*C`chhfWgVNeWFLj_iqe7CamcYD=#%)6S~-rXM?|C+JiaXA}X=7aG&JN@0}gy%shf+W1sW;N|+5<RK{Zqk?Rk?t2;1WCrv`{n0%=)*nxx{}B6#Q^YQsv+4{&byx9nj%vTk)eBfMP^7ehg<;_^=_Z8%%N8E7K6bVe4x|Fg3RZ>3a4HbDyj-|end{4@0s|LsxX4Tu~iPWru`EJjVQoaHK`apY4T`Di3+$5xN>T+2gUbz*w;M<2K0J_iB15dvv_N?brGA*pj$uhr__-#$o5O=b=1n$TUOw6OKCii)S(OFmVL%iJwd{w{ZK{9tF#iTOL5R>HjELmwkRgKkRU^9_p>^j_)>9`!KL%5{!um3`X7yGOLVNEafIULlqNS=tNA~Y8NcZCdm=bdEI0Z0yfMjS^}q0G8UQ#Xnm;5;<z&1~;xwenRgMiKzO#I%&{Rg5t@eE+nTVESF%reADBcrUBu-WmBRo%=NWSiEDASw~p=GGgJ=7!rii^jLCc#DGy#j$Ca6%1Tub{GI?5OO7c<28|neC>Hj#{%}%AlrK%ad9*Z|lHAs?tqLCDn$L<1IP?t&;Iq43FILNpgWz>9C12zXn5?hAhO8-eiT%AaI&9=>C|CGQ6rgW8j65=8pqH^O6Rx-yj5`h2TpZhX}EchlL!DjVnOStKWYLeqjuP2Bb_j=E)s3>*!H?q2fe97TH`Yyej`eyCX0QR||7;vxGUUoM_HtiMV>cdOu?b%(Gi~B54QKrl7x{1;wti2n|xde{98_rmL~KPk%Txy0NtABQ768WiqZ0^|L=TfPv`l{QcW`h6!Grfdf_fFz!?QFb3}AZ5A!JN3|6(RK(}ifUjbE1;dt-Xjj`)mxtPt<tYur%;!^}XTgukC=75b|E(ZPB;4oaU@==-*S?wwcxvT<>Uy!lVWVh*iD(lD3`iE3fT50C+KVw7Xz^uJ|L2t$+9huASz_C0R9{C+!}#?pr~TR>VzRXo_@~8q$!Y+CjTvm#hX(WTZlXWuY~GfUP|=MXbX%jyRFa(QnkLE(8T#Y*#s+yi)E=xM@1lBl9jO?qcs!H9hs>mxo@r&F`fpfw)J^N#GPX2IP5&FHv?q0=`g69|I&TSsVv3EQ#Af{xSGn2h@rY&Hj;+^oac7*_rU(a3HdnB>vCD~ZjiW|9x}evqPAU4MI9FC%u1@ywZ}Igx<I}PUZsY>H1wDeVHTANFpA+Wmc<>vwoiQb3OM`%LGebA}u#Povdn(UbQ_(fYQpLhiqGz?bX;TLMWD<I$vGi#tDId!86ijWxL(zBdQMjC~!jnfss%0)h^#Kq!d@fNLiJ0u`UQ7E#bWqcOM;0RBvX|vtHY!zVF()i@4{MfNW2JvsN>O$Ydf0OK=xx}C6b7T_D<2VAlR*_ldtce4zjYJ-9suYrkz*@#rvqIbcA2yCTETAmmDE)MH@*q>CL)Z@QywSTq879M^c;7v$5GSf)!KRbw#9Fr`6zeKq=kqsDKV5j+m(BTn7}~|H|4a_d;jB;*<E&C_T0p(68+jPUNEF<?>$l3i}2ju6G$2fN8z@y(nbS>pa9(0`ME_LiR)vKBpu}!KZcb-P@pETAZ<HWk%x&9_P`rU5jP{k5tk1*G~Rhw#-EUSvEIV3vPgwUg``Y9NY&)Yq0@!VW#Rvgix<e)z8nsXMmJ4KS2q-XA&Ge-F9Tr1TBF1PP>=N2=*~qe_JzT3qMffa7JA*aFzkYfw`$FU-t-czXz|pENFg;Ff3Ai?cpG_gtxx2cW1fJ|q!IyU!*zNZw-(M!`#{@7G-}DBg-JZ6XSp-9<ZI6pGb!5Y$7>C03<R6+f?Tgvk$(U|!iNGLMC303_LejgpsCpH&k7JScK1#xlLUlY6^sEd051S70M;o6f<poY0F7XH-TAYxy1KR{51n(=0|sGP=7#apie8Icu{azmiac+fVruLThmjG90}p1N^IAlY-5d!CXSvd*_R1u4s~Z18Ivs;HE2LwDtJw~AAOlr8Vnh`D(5E59vm2bTi;-*1d_0zgqdsyxlO2AMe6GHPoo^j=^sdb$O^ad>+dv2lMJ&h)-q4`SrAykZ$fue+qzNWmiQNc)CQM9Zg?Ww>f)0j4i(IMGT^0+uO@bw;GUd=FrRCx{1YvL%Wsz1gA|i5na+pX?Qyc;Xgb+mt5)vXX0wG020ud1rW6c2u5BP|kW?{pVF07#f-4@EFNrVfZ!uFST`53lOl$L9SOmF%VDSH-bi$p>{2Qf^FuyAMiUTuof<=kuI2AL5QA@-^pw0!{UsTPMVnPU~piq7HnF;;^kg-S*M+Y#EfU3K1tkH4AsGTc>ru_Mz7t(l2bbFP5J4W;e;u+jCv1Bu;}XlJfa$bTj@)P7rVGv5iK{F96z!6ho(ZC2aV>05L3QD!jR!TP%NSB;L#7R$IYD9%HH;ZJn?0{{UwAR%-x7w>MLNwzx@!*yA6mqXbmCKNRf<XBWhh&lo`!;7BkYAa3y%+42F2YTQ$*<go1$xQ6(x}^5sWW4s30>h%&)bZnknNOmhe^#W9zy;fvlAbeno8o|>^Cx~$7~B&#Y6>PXNhLF`T3Ir*B-Xh~4x-4GTSVz>1g;$<pGHCausAjK;Wv0Q(^ECHAHs)9Xl;rZ0ZwG|0Vo&VwdBQ4p!LyuPe%BT;OTK)ZK-G8Uc4enI`=wIiDM7udt%t_h{P(jVA3lC1$sA_U)&>Ctb(HKT5a~G_<T$3efmVB_17mUDx&Tv@qb^n=+%0d8F)ykoEP^s_xb_k=;V$-pdb<g*Ye<=eKDeMR8dQUB7Y+k&>szs@k%KU76xPZ0)z$UO4{0^pZ4l`f)q0+M9J_7Dag1oX%vMc(nbVZSLAaW9}K9gC5XT>231H{JG}Jk$ac*EvNJyIEH?Z9i(bv1d51Yz{!Y3e!n6gi4iH=qNfwwkgwLh)h)d;`FZPBA*RyB64tIjTiBLPDYN~`T44KxmEeDlymR@5g{z`^}%hrMQq~f{?(k?2Ohc6|Pa#79+a-BmX{J<$I^gigXobpH23A>n|n~6`PLcm}<k)I$s$Y=wR-u~DULNdrhrry7Az@#ZF>PxX<A&TV-d6)`+Buk7$)SmEn0)_6Q=ItvOc`)JT6G_s3r(>t3^kUvYi)du!jeW7Z3mo|}7%$p$efprJPT#VF8%3t{@b!<3B!khkdGY2fp3p2=bH4S4+@WZaXP2|+6OfjS7-79<n?6++PWfcR1l{8#KlvD;i=iG)_L6I!nHi|#6L9p{?F%D#k6IHBF^9t{PN7=i91HA;kYmzT>lYySRtUI8MLbd(6RqoI>o-RV%#tQi5SDaq=kwb}Q?A9$D)*Pmt(%XF2UsXRheKc3iWdf>N`uwyx&J(71+&9=w*eHOALN@)bOQYQV?&>~grXaE8+*GDu5Ln7cJJbTJI7=5*^FeAXy|K~eCqmQ5o@Rp!xOANFtiULbwuX^Q1s@agg8`XS&liJ$@kf%A_@fZDIz}g#bstMA`b+$8d-7L84N=HFtf-C{z)~>6S;UbqHMl6Ox3c+GL~>!wpMUw<nACav-f^R(pz*0ma|PJk6A@=W}R3@(+$7L8k~zDlo12m^r~P~GeXO>h-hwAZN5QgzZw*t6`CtEciUN+Sd-$}8OOv?v=7^TkZBe)M#@pi#4T!|T;~J=6$(MOxXGn4M=()F7Io-kx!d|-9@(ZHb3--`H6JjrlCha%rUYe7it3PWZwUc%wDrE~Z%<XQ0-|Dj#;xMHoB_HAAOX*ZX%6X7&b)_dEe|w6i|3u0zz0u1j=sSDVD0V+()-XM6xbvHv|_Xg>{<(r9qOU=C-(zAeX;;nzla@BO_DZH37|9of0sZ;ry*LGT)Amy30hZT#VlKEfB<&@bO7Y(ED%7m6joKgV7`F?Ljz^RG^(pymHA!KjJt{|37eQX1yzb$;TBSqEX+QyxY#<y|H6uHy8gs6F<ewJt-@p)`@KGLrC8A$5HV(`!xat-zOg!ZJY#cIJKZ~TMkCi|2a9f<->)jYlT1yEAdaZKEh(<l*K_Njx!#zFVH3q-dgQxxh@Pn!d&KxSc8G?iT=oX%&R#>azt%6xb+?Y<plhMek?ENU3T2yO&o_K1gVhd)AAae{ed@9-Xl`VvH>_bK`P%9YnngQ023>eXmX6(-XhojsaAf#bcvHe5Pg_=cH=9bEN(%2*R+v1!-}1*>1$GMSbfMNo6f>uGA2Ss*#p(9Vn0UIQUC%D#siU5sY0u@eI9|)Te!E*`ltgC8Ud7s5BpD?ed9S}2D>6&6^}J42<mrfT>R#c=SbthM<qWA3#$(+u{fNpCr(wNOBECrG&&bs}vtnL^sN&~n)k)blEfE|jNMLX%1PoB%;n89t!h?l{00KY;gpq)NJb19+Zbcpp3<MY!aDak^0tOHmI8ey6=p0TE#7x!E=V<<86>$t0jG@7!$8uTxl2BhYigt0|SCz21>4hjlfqEJGRL@a0cqImHI*}<%dKbG)T7*-h$rOE9kOndOiHnlHs#rCI^d>*cYTB_<s<g<^-N<7Bh>@sNHcndu0to;^!T<~kp9-U~pkNuq2AR_X#J~rY4wi(D1C@d!QOFDk3jqN@07L*_fQaM}6o3$r6FEEtK9~3Z*`Qhb=dE}uJs~Y&hMRWVu4Rx5e0@Qxag@an??_63RR8ZLtmAe}x5wUnk_Fn&YPwvaOkDlKLT8WiEhV~YnBxYgO-CKai_DF{z{^H2)cC%QovKg{$rZ}HfyklR>`+WW;$b`?K{j^#dY!*&-M(JA(gSZ_<Y9$|Fk6k$RCHNkql7(j4w`<#jpyl9I8OZx01O|Xy_~OAiL8}qtVrcgK~@=agfaw|gZAM=1qL{6WGvdjsA={0mLJE&;ZBzUa(E)I$|I!4+F!e~Zm2^co6EK*^{R)O8njnZnCG1{F9hX7^<<lmvqCYqd)a3p%ue4mNvc6VomnV}dx7mtLdv~BFGaNVY3hEa`nU?aO%47{TSW$Q-UJoh51h*LwE9x~tJUnZ<Uhr}a?k6$pB5=9Cz#cX5(;11?(2BLV*YNl6R;p1ykz<AbLhf%G|Z&RCF72GF@??Jc~{gh;+5mY=TFKksF%n+z?~g!a)&Yw=YXN4<&KcpLV!y~g-Yc_{@ss@Xiy0=sNCq|ab`%3C}%^u!Y8a2R-s`puRoxtcw~vxOBA*ZkTfA*NqNiE&cm-1JOWA~g5vD*OpIXqaUrc(m+x!M*?%0dyVCNDp^3&r*kpDncn|s@sq<sd%_$~Wo`;65st*p@K-w~d7A6rH&sRk!Gb*&Ddktx1XuUr)<o+iI67))|TeQe4N$kkah|2-<#--KZYV}tUB<0TFxD2>U=sTtGPU+fd3NyKKSWXZsf<@cIR4MlTeoJzCg3|etRI!f$-6BK6QDPNn-r)AV?YdDwE3?mPun}-VH8|{t!cCM1rN$oiLs&=2v658G_VcUg1a-2Jocsh0q840!U&=*tyCdLlg7gU1t5-Mx&DH3HjZ;qYc@~_WV1IR8_J}jxlll;IAsFD)3E2;x`gE2k$Yv>Xi$wyYH><nMDrE&5>rLY^unxN)XpRWf{3;#%a_HqsfT9us#9QcDYV441@{VTeF%lf<PiIL6+4KN>b^+^l+k7jMnuAK<94#9HU`eUmAS1A4m&B!MV~iWEKS%7tcpGnq`xfRdg(~y{8jOLpPqHdU$&<){Obve0N&FxRI;JCEt!-@fU?lFg60yp@9d1Dadv_)7foY|sn{$&b;vB?mvRh32D9%ePfpZerGG$B|kPg$(doG8~a8Y@)wV#$V6*L10CS!jg>i-XJc2s(ws5zI(b5)o#SG9hXv;+ca97aOcVMAEBPmu;3^G^Qx({z?Vnt9~er<=QOrwj;yF+I+aOiaG51TgM)3`BiH$%AHUxI4$9EQ8pJham<xfzT8O%h9lsZ%F-TqfRWuM&rI#&9jEvOc840Y*;_#L(sVYuKw>a;$7J--axVa_^A|}8_B|C=UZVJu_L=O7AK9t%v9vDRkEA_=gYUH2534-X4FQvEbB%R%Aw@e-H#`|_3@45*O0JbzHC&8eU}>7F*g6o-uB{%>lzk0Exm`WTD+ggLYRS1P1=21_mg4#B5Q|n3&=ev*hXo83lP}{D6!}bihQ(SJcXpRBLfYsBo+N;Fv&U?F(eVUQrg}S;C~|tOS{g&8yrqzd@{b8_0&#_CV)Fj|AmhR6@g}mq4Oe45fKKtaS?f8!p<^U1M$gE?#$RiWzP~R!-(^q)ZhECBk1abXH)}`6Uw*$qdG<X30R==*A`sX{|^3Ual!_O;9ZWc5xexgHj;DuSa~`$0Y|;Qr97T-(pTgv_5YDb&$${6u>{75h!&yZG?arp3Uy&af6`GDT>+$42-W3~;xlAwtS2UlD=SK%5)(IWbaUlK$-JZc#Z-A4F(CWfav>(}_8cG@;dkV`-sHFxSn|^T=2g%^q8hG;oO3Nc$Ym!3j2^c@X3<yF5*@qt*j5Syf0$j>IU6cYO`kzR_Z5cC2dza4^$^9y5ldyrhIaLU9uh||4Pj?ynrU8|z;`3Xd@sd3U;iPBrv=kc`Oao?5%#s#L1LAc3Ec%y9hJ<5ma>L$cszY05;2z_7lI2wa8!bQ6X(Y&8ois(uGW`Ah&irmW>uk1QPQvEaqhAyy9y;P^&Z6`_2$)LKX?obKDp|>p#Ye}90+sX`ju=4j<~Ax`tz-uYU7o>7IZwEQcYK1@(Sen335`9X=6WWA<I2z{F?q#Sk%tyWD0#6FJwpk<fiB(XFY+SKCdPE57>O(=CU?ftvem&%qVk@i5D=cMKB#-Fp?)8tvvAhDh*S9qOu}_y0PUSGm=Z=eUaa{A!07EYyEJH=WdpN>=C%uj+2CGZjxfX^~y{}ITWgBf??S2oX5`jlJycez0G^ik(vsSs~KA;pR*|u;%h|rBXLHcgQU+3J<9*olA?PJ$VjiBL<79ISs{WGY_cnA!Me>$ogqbC2^vWjEoppV|1}Vh&qWdW!4^|BGBt&1fjBAm2WCrtbGU2$l;X8@0$WDw(OrtMk0IADm?5F_wnVw^E#$TwU4-$k&A-f18V$w=31Z-2r%ke#?mRV|$R@WGw6Fzbx}7~+6clyd*@%oRfEH~F*I-7L%8osP*ctCXdK(hYZWcbG`9Bk0GVUbvo{Hf^pYbX9dk-an2DrxvSO~2V=_TtG_2^i1S8@>&M)FRjqmRrrKo8yzRyAVVvu_&t5d~8ksJDF?up2C7xgQHH0e$hy1=xoXWK-(68ZC8p+f3BI?bnTii%-A2F^4P9VLv>yUqjPYv`%&Q*x3n{D1r~L9MxVowr;qxKv+JJh#V>EO6r;wWZ6bT_XRg_W@O)<h|_j}@89A9)lRr7LF`Q@1woL3h=1^ufY>Hr0m)<7wrm?n<&fjQh?AoalaUi)T)ZxF$9|Ge@lx?9aDNccXoa^Oag~1;@-(}U7gix>pyI5X6&piUbxZa7f{HeJ5R52Scg<y@er&9%Mj-|qw>3<!QV5KLj4&!0TT)yk15Q`?&PGz*Dz&}pl4#g~?az@`!hr-R!!(D1#z+y~$tLaU)~4Vuc6Pe)$#0>@x5_7t4pKE}ckQ{-<_oqL<gOCJD+}J7Z*Q(a0agMq92H||0@vKyJP|I;xZ^}QY1cCkEGM2_dnFO%DAM>u9oZ7V>_H=$FAH;S>1K4?QW2t;M@^FnvG{`?5lhy9ItZ+4a-~zp&L}^0OFpaUASES|P9k&^FkV>&=Wapl%G)>?LzkbZa|?Vg0M`FG7SsbE;O$T9LLs<+5k41)xn_0XWlk*Kj3`~j(9Gj$ciEzarAKOf)}<)0h~e)QD8VYOEIF0xw||T?Cy2pdWV^jl2EpI;b4l);2j{SoGTNp^X6VwtCT~ieL4iaM-FxNF2qdX3@n$mt{yT8+g^>58Bk(H5<7Mp!QM}cn1l3XPcni#n_9ir*i9W=BQxqbnm4ONrNbZI@yVMZe*0#6^zGdmWC`WVw)-YJ*me9YTx-EL$xMbNiqge=UsZTsF)NJHy6<srd#>BkrNKs@4whyuzLSp98$=@&)9*>ogCPnSD!I&W1g6J>&N*@n1I}Bf$;KEsp&>5?U^pb*A$Fb#o65s&aSyN8#atYM#NyYZ?{>?-!<rWY_<j^W3fAy$q8L;gcEkdOB_D34=OHQ@*mxphTI^05TRMZv)a{v$&AGg3ey(!%wi?clE&~?)MKU>NeKG1zk!H#+zbt`+ZZ#2EgJHBj^AD1%#l74SlXD}#nhMnV@Ue;fq0q{1FcY#0N-T?Q={c1Lu&-0iDxizg!^3BC9qetJ%W$tj}nM7Y%I-^pNwl5-w)~wfhmKUGhSa6-sZ@kPo#EEW)^Ka05An9)RWozSaO&+)AHvqoWMn4OGutx@z1C^ML3FzQI<pYsJ013R#aybik1h5`cDBGfx_}JaSi;xr#tp<I5KbHKte#b!*tzL3i(_Eu4ObJA&e{(cYqLmKJ!N5#R3EYO9mQZC>PKyVwO5{ti7wmgtNlRO!FTq<FtyQKpY{~^Q?TPGkv?9wYS^-y=Id!g?VZwH}EmV86<U@*hG@%Q3iSv-6Io;CC2(c*D4q2ykK~$li<_+FcJK|;emeN!uaMZFnMuURknWl4x`ml$0Y4en$0z-N@-#Hnz!rDV_HyF1!OKJl@I$awp6*fU~f>O&;2_U1XlK@Ig1#90`A4Oi0Pb`R;^d0q1x@vq+txW_gGn$B#%>X%C9wdL0P6Y|#vYMqXvH3`@R^l?TA94ZIsOu1?5J<7_L#oerPMGvyNbqDle}zRRI6PrmR!Y!w6FBg=qR2-<54gRzy@Qe!jQllr8RO?ZU};+^cWmRALaLnG3<&l?WpzuENjPyne)+)iy7R56_3dZ5ye^z#c)jrWv2n8Co2w{OfUa$O>9{ETx`FgqxH&NOT8#7Bx-sPnKdeF5%tS%ZpXWK^S>4f?uvWHoHS5<PkM{}+P5m2}zvL0Oen5O6b8KX?mnA<BBk1FZyHsY9H4{dYE_`4eu_(xFTjbh|<Dwl5)7}y9-dxF$50e?u7C@Y%FR6hVp8m;~qvjoXGfKIqp?f=6BpfTZ?77k|;eZvTUU^Pyfx5<%{U{%cBgh+@eI2di0tvNB<<-tEyINVS`<EC-@bxX|#CXuaj?K^Y=D;~!^i~V-1WhEyN?_dUt6HeUGow+8DKWdh?$FEET+N{zrQWdo27q-8<a`k6F1wH^7Kf9`AJR?HW{Hp`HJ5B2Jd78&=J}2kMvIfk=QSHC$~=8WI}+ksN?8Bl;M3?PcH<YLMIKRAT|hVmL+fK9bQ|m2;okm?6dAl$qy{yxzR-69&lnG5S^}P?O+iZC)HD@Qx&3_(FK$7bF=vlC?ypoa@8WN{CRu1*YaHh64#07P(#f0Y0=0q~At1Cs09PIy6geB7kPL7Jb@t+L@Ei9z{QXTx%=5}|l<J_yN_bgEo*O%r_#Wb{WWFU^XttDEE0J!YNG?5F_(X#&`;uHIun$F5KP1ne4bg`UTy%{nL!(lpuLn+YuoEFNJ`TWvDc4C?e68i%t$J*q-CB1N8s}UL*$`cjCuy}o4qu6Q2n)7Jw<{dQP-&YeFI{`;;~AJZM%x30lT)>B)ftzX5mKNMl+9>QVCQW_idtK%3F)f1FPX2&GIceYf@OvUk;TuYz)B1eSQe8kVD(BYqIe`&_hL!Pu8kOUgzeZ%(jJLXDaNy5tyP7_f|CAr$)(9<X^L2~<Ir9a1tnRrfTUpnr4sc=SQ|Sp2~(timpXm5=MKv|&8F`l`F$}hJbDg?XR&fzEL0(p?tmI@EGWHyuzcSKx*b5!GwJu)CndnBla8TRhMyIo@ymya2{t8Zyh`e8jb14Xh}X_CIeUUzz5$Z9OH&h_>LWoI$|5m7YS-&L7a8rYAqM|6Fp~<9`2{WAZUt6PS$YZ3KSX0AY#5A0B7=lzM8nA{Z43-_H7^2Gc?C=n)aJDwT~MTLdZp60k~e!Ga7|ab0eFo)!73i_rik5y`{Q?kdmi_>$%LMV-X{2-t@d;aKBFFZEW(*Y#U6c+h99lu_4}i$nxB)0WEPG$lNneo6sAhT=muc-<rCd(ltg$f(D2B1Ii!{_)RMXEtV8o2)YL$Oehl$f{v2qY_x!jl?woBvBRgJQ3g!+Rw)~XSJj#{XIU*a?6M8S#CnbUdprETO^z-Lb$_?2bn6fbp$PRzI?uWR1<;u1IN(cQzkKI^peN<})7qs}k+?6E0)MW*mVz>XEb&n#xwftW6|8JTX_B5y~sMF|(Tb(m{sNk$^K(TA8?Tr+rSpc9AsR7p-t50LKdeca`xrWxjR__JCzJrf>KlRB`7Uccb<Fv(^f$`*^3wPTUI0u1X;$0i!r(nN3I_jM=KPCiV5mHoqc*}f@2ckxs9UJAlk1s4p8!6YR)&eDe(AC(JJyR#xF2V3oqE!7hk>}4<*&Z71vU}69>{`~NEmjP!$KYui)bPc#@;9I&{L-Xv_-lVw?kpH;Hpc49hC$l3gbX(6fJzMX^>_}g2M8r208fhMWc;^nG>Eq+A!zOGT3)zjutG#zU)YwlNKr<&(*hb>>8~4V$|PsdB6Gaf8WVZ>ArZM|tt}gWx&fT~+CwS-p_O%NJU81!++q?=XV#{-nVX5n@Ft)@HLNR0N?SVuEU=}QkxM@DQ&}rKEl0=(%BE$b#I<3WguDnY>LEu`?HH#VEGO`gU;KSf0YAXd7-sw9`9MW4CQb+sWU?j62nvH2f7|4NyW6M(8wmeYb+)$!dzl-64D<z;tQeM06_ZsO_7B{9F{cQ>{iOcYWUAp4tTekk0xiqxGIVsT2J7o=6=?Y$*^nmx5Q6RVSEDOQM^&kq*FL~Q@nRm_W8*Y`S+dx@9<py<0pmNCer}O}7Tzz6_!$KK-;CO%)G;>nxINSe4;X!JT(`O_S_K6Y@UeG`-Evn+S0<kTT#^P`HsK47^Xn`NqWWPl8J#T+hclN(JlINAjE4ZcL#MSf)a*H(mTZk}be#mNv$1!Vh||)v>S??y0$OK8!7GI)G(E3Y%~aGl%{hqB!0(;MUxPsR_o7{(lIwr6c)DhkkGO&Jy`t<IXCS2nwfM2LHW{*Hd5?y_o8i`X>_LR-gsY08C6-dZrK&JK&~Nwm)~jgjnu$(fPOTOOl1<QO*Ubc>dQ7F5t&px!QEaB3I%}IK=mx<=DGUGr",563422),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",47618},{"Guards",16821},{"Convoy",11461},{"Atlas",25206},{"Heist",44655},{"Showroom",20155},{"Yard",14136},{"Market",33938},{"Gang",35085},{"Perks",14514},{"Aurora",9288},{"Winter",15045},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",24388},{"Region",57655},{"Dynamics",27658},{"Geometry",151880},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",100057},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",89910},{"Mix",24138},{"Display",29408},{"Force",31563},{"Cops",25333},{"Teller",19676},{"Life",49895},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",114361},{"Radio",14955},{"Guns",39183},{"Boom",14919},{"Lamps",6068},{"Roll",6068},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",92446},{"Skies",16472},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10349},{"CabinData",56666},{"Cabin",46393},{"Chase",50296},{"Rivals",3109},{"Career",67473},{"Phone",67502},{"Rise",10341},{"Works",39053},{"Auction",20758},{"RoomsData",44402},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
guard("taxipolish",function()
local LF=module("Life")local L=G.life local lifeNet=remote("LifeNet")
assert(L and G.taxiExit and G.taxiExitPath and G.taxiBoard and G.taxiReserve,"taxi visual API missing")
local P=module("Peds")
local pr=H.profile[me]local econ=_G.NYDEconomy local orig=econ.add local writes=0
econ.add=function(p,a,r)if r=="taxi"or r=="parcel"then writes+=1 end return orig(p,a,r)end
local oldQ,oldP,oldA,oldEnabled=G.quality,G.pedestrians,G.automatic,flow.enabled
G.quality=4 G.pedestrians=1 G.automatic=false flow.enabled=false flow.protect=flow.time+200
G.limbo=false player:SetAttribute("OnFoot",false)player:SetAttribute("NoCar",false)player:SetAttribute("Wanted",0)
local stops={}local by={}for _,s in ipairs(LF.spots(R))do if s.kind=="taxi"then stops[#stops+1]=s by[s.id]=s end end
assert(#stops==8,"real curb stops missing")
for _,stop in ipairs(stops)do
local curb=stop.curb+Vector3.new(0,.32,0)
local track,at,phase=G.taxiExitPath(curb)
assert(track and at and phase and track.len>0 and(at-curb).Magnitude<=22.01,"no real sidewalk exit on "..stop.id)
for i=0,6 do assert(P.clear(curb:Lerp(at,i/6),.6),"exit path crossed road/wall "..stop.id)end
local cf=P.exitWalk(track,phase)
assert((cf.Position-at).Magnitude<.02,"exit phase spatial gap "..stop.id)
local previous=cf.Position local jump=0
for i=1,120 do local next=P.exitWalk(track,phase+i/30)jump=math.max(jump,(next.Position-previous).Magnitude)previous=next.Position end
assert(jump<.2,"noncontinuous real sidewalk walk "..stop.id)
report("taxi real curb",stop.id,"track",track.id,"join",(at-curb).Magnitude,"max walking step",jump)
end
local shelf=game:GetService("ReplicatedStorage"):FindFirstChild("MidtownPeople")local began=os.clock()
while(not shelf or#shelf:GetChildren()<3)and os.clock()-began<18 do task.wait(.25)shelf=game:GetService("ReplicatedStorage"):FindFirstChild("MidtownPeople")end
assert(shelf and#shelf:GetChildren()>0,"actual existing Midtown R15 stock never became available")
report("taxi genuine R15 stock",#shelf:GetChildren())
local function step(n,yield_)
for i=1,n do crowds(v,1/30,false)if yield_ and i%30==0 then task.wait()end end
end
local function put(s)
place({x=s.p.X,y=0,z=s.p.Z,yaw=math.atan2(s.axis.X,-s.axis.Z)})v.speed=0
step(60,true)
end
local function countVisible()
local n=0 for _,m in ipairs(ny:GetChildren())do if m:IsA("Model")and m:GetAttribute("Pedestrian")and m.PrimaryPart and m:GetPivot().Position.Y>-100 then n+=1 end end
return n
end
local function findPick(exclude)
for _,s in ipairs(stops)do
if s.id==exclude then continue end
put(s)local nearest=1e9
for _=1,9 do
local ticket=G.taxiReserve(s.curb+Vector3.new(0,.32,0),s.p+Vector3.new(0,.32,0),s.axis,0,true)
if ticket then local m=ticket.track.model G.taxiCancel(ticket)report("real pickup",s.id,m.Name,countVisible())return s,m end
for _,m in ipairs(ny:GetChildren())do if m:IsA("Model")and m:GetAttribute("Pedestrian")and m.PrimaryPart and m:GetPivot().Position.Y>-100 then
nearest=math.min(nearest,(m:GetPivot().Position-Vector3.new(0,m:GetAttribute("Lift"),0)-s.curb).Magnitude)
end end
step(40,true)
end
report("pickup availability",s.id,"visible",countVisible(),"nearest",nearest)
end
end
local pick,walker=findPick("taxi8")assert(pick and walker,"no actual pooled sidewalk walker reached real pickup")
local drop=by.taxi8 assert(drop and drop~=pick,"long actual curb fixture needs distinct taxi8 destination")
assert(drop and drop~=pick,"distinct real destination missing")
local function startVisual(id,a,b)
local before={}for _,m in ipairs(ny:GetChildren())do if m:IsA("Model")and m:GetAttribute("Pedestrian")then before[m]=true end end
lifeNet.OnClientEvent:Fire("cityJob",{kind="taxi",id=id,phase="ride",pick=a.id,drop=b.id,fare=1200})
task.wait(.05)
local ticket=L.jobTicket assert(ticket and ticket.keep,"existing actor not retained for visual-only fixture")
assert(ticket.track.model and before[ticket.track.model],"visual job did not reuse an existing actual actor")
assert(L.jobNav and L.jobNav.id==b.id and L.nav==L.jobNav,"actual Life job navigation wrong")
return ticket,ticket.track.model
end
local function board(ticket,m)
for _=1,190 do step(1)end
assert(ticket.done and ticket.model==m and not ticket.track.model and m.Parent and m:GetPivot().Position.Y<-100,"same actual passenger not retained after board")
assert(countVisible()+1<=32,"retained passenger exceeded ultra crowd cap")
end
local beforeNav={kind="story",name="PREVIOUS MANUAL",icon="◆",p=stops[1].p}L.go(beforeNav,true)
local far=stops[1]for _,stop in ipairs(stops)do if(stop.p-pick.p).Magnitude>(far.p-pick.p).Magnitude then far=stop end end
assert((far.p-pick.p).Magnitude>500 and not G.taxiReserve(far.curb,far.p,far.axis,0,true),"remote curb incorrectly manufactured a passenger despite real stock elsewhere")
local ticket,actual=startVisual(7101,pick,drop)board(ticket,actual)
G.quality=1 step(24)assert(ticket.valid and ticket.model==actual and countVisible()+1<=5,"LOW budget lost or duplicated retained passenger")
put(drop)assert(ticket.valid and ticket.model==actual and actual:GetPivot().Position.Y<-100,"same passenger lost at distinct destination")
G.quality=4 step(60,true)
local nav=pg.NYDLife:FindFirstChild("NavigationText",true)assert(nav,"existing navigation text absent")
local shot,pics=shooter()
for _,q in ipairs({{"phone",Vector2.new(844,390)},{"tablet",Vector2.new(1180,820)},{"portrait",Vector2.new(390,844)}})do
VIEW=q[2]v.speed=15 task.wait(.12)L.tick(.1)
assert(nav.Text:find("ОСТАНОВИТЕСЬ У ТРОТУАРА",1,true),"arrival approach hint missing "..q[1]..":"..nav.Text)
v.speed=0 task.wait(.12)L.tick(.1)
assert(nav.Text:find("ПРИБЫЛИ",1,true)and nav.Text:find(drop.name,1,true),"arrival destination hint missing "..q[1])
local action=pg.NYDLife:FindFirstChild("PlaceAction",true)assert(action.Visible and action.Text:find("ВЫСАДИТЬ",1,true),"arrival action missing "..q[1])
local sc=action.Parent:FindFirstChildOfClass("UIScale").Scale assert(action.Size.Y.Offset*sc>=39.9,"arrival touch target too small")
local width=game:GetService("TextService"):GetTextSize(nav.Text,nav.TextSize,nav.Font,Vector2.new(10000,10000)).X
assert(width<=nav.Size.X.Offset+2,"arrival hint text clipped "..q[1])
report("taxi arrival HUD",q[1],math.floor(action.Size.Y.Offset*sc),nav.Text,"text",width,nav.Size.X.Offset)shot("taxiarrival_"..q[1])
end
local finalDoor=Vector3.new(v.x,.32,v.z)
lifeNet.OnClientEvent:Fire("cityJob",nil,"ПОЕЗДКА ЗАВЕРШЕНА",1200)task.wait(.04)
assert(L.nav==beforeNav,"paid taxi exit failed to restore prior route")
assert(not L.job and not L.jobTicket and L.jobExit==ticket and ticket.model==actual and ticket.exitAt,"paid event did not show same passenger exiting at real curb")
local start=actual:GetPivot().Position-Vector3.new(0,actual:GetAttribute("Lift"),0)
assert((start-finalDoor).Magnitude<=3.1,"passenger appeared away from actual vehicle doorway")
local second,secondModel
for _,m in ipairs(ny:GetChildren())do
if m~=actual and m:IsA("Model")and m:GetAttribute("Pedestrian")and m.PrimaryPart and m:GetPivot().Position.Y>-100 then
local at=m:GetPivot().Position-Vector3.new(0,m:GetAttribute("Lift"),0)
local candidate=G.taxiReserve(at,at+Vector3.new(0,0,1),nil,0,true)
if candidate and candidate.track.model~=actual then second=candidate secondModel=candidate.track.model break
elseif candidate then G.taxiCancel(candidate)end
end
end
assert(second and secondModel and not second.keep and ticket.model==actual and ticket.valid,"second consecutive reservation did not preserve first exit/one retained slot")
G.taxiBoard(second,second.door)
local previous=start local maxJump=0 local reached,trackReached=false,false local n,onTrack=0,0
assert((ticket.exitPoint-ticket.exitCurb).Magnitude>10,"long curb-to-sidewalk transfer fixture not exercised")
for _=1,330 do
step(1)
if not actual.Parent or actual:GetPivot().Position.Y<-100 then break end
local at=actual:GetPivot().Position-Vector3.new(0,actual:GetAttribute("Lift"),0)
maxJump=math.max(maxJump,(at-previous).Magnitude)previous=at n+=1
if(at-ticket.exitCurb).Magnitude<.8 then reached=true end
if(at-ticket.exitPoint).Magnitude<.4 then trackReached=true end
local q=ticket.exitTrack.cf:PointToObjectSpace(at)
if trackReached and math.abs(q.X)<.15 and math.abs(q.Y)<.15 and math.abs(q.Z)<=ticket.exitTrack.len*.5+.15 then onTrack+=1 end
assert(countVisible()<=32,"exit duplicated model beyond tier cap")
end
assert(reached and trackReached and onTrack>=10 and n>90 and maxJump<.85,"actual full curb-to-sidewalk continuity failed; samples="..n.." jump="..maxJump.." reached="..tostring(reached).." track="..tostring(trackReached).." along="..onTrack)
if not second.done then step(150)end
assert(second.done and not second.model and secondModel~=actual,"consecutive boarding retained two passengers")
report("taxi passenger same actor",pick.id,drop.id,"walk samples",n,"max position step",maxJump,"reached curb",reached,"walked to actual sidewalk",trackReached,"on track samples",onTrack,"handed to free ambient slot",ticket.joined==true,"consecutive one retained PASS")
G.quality=1 step(24)assert(countVisible()<=5,"post-exit low crowd cap")
G.pedestrians=0 step(25)assert(not ticket.valid and countVisible()==0,"zero crowd retained visible passenger")
assert(not G.taxiReserve(drop.curb,drop.p,drop.axis,0,true),"zero crowd created fake passenger")
L.tick(.1)assert(not L.jobExit,"zero crowd retained stale client reference")
G.quality=4 G.pedestrians=1
pick,walker=findPick()assert(pick and walker,"no second existing walker")
local other=pick==drop and stops[1]or drop if other==pick then other=stops[2]end
ticket,actual=startVisual(7102,pick,other)board(ticket,actual)
lifeNet.OnClientEvent:Fire("cityJob",nil,"ЗАКАЗ ОТМЕНЕН")task.wait(.04)
assert(not L.job and not L.jobTicket and not ticket.valid and not ticket.model and(not actual.Parent or actual:GetPivot().Position.Y<-100),"cancel left hidden owner or fake exit")
assert(not G.taxiExit(ticket,other.p,other.curb),"cancelled actor exited after stale paid event")
pick,walker=findPick()assert(pick and walker,"no third existing walker")
other=pick==drop and stops[1]or drop if other==pick then other=stops[2]end
ticket,actual=startVisual(7103,pick,other)board(ticket,actual)
lifeNet.OnClientEvent:Fire("cityJob",{kind="parcel",phase="offer",id=7104,pick="parcel1",drop="parcel2",fare=900,bonus=100})task.wait(.04)
assert(L.job and L.job.id==7104 and not L.jobTicket and not ticket.valid and not ticket.model,"replacement context retained old passenger")
lifeNet.OnClientEvent:Fire("cityJob",nil,"ЗАКАЗ ОТМЕНЕН")task.wait(.04)
pick,walker=findPick()assert(pick and walker,"no fourth existing walker")
other=pick==drop and stops[1]or drop if other==pick then other=stops[2]end
ticket,actual=startVisual(7105,pick,other)board(ticket,actual)
local oldGarage=garage garage=true L.tick(.1)garage=oldGarage
assert(not L.jobTicket and not ticket.valid and not ticket.model,"garage transition retained hidden rider")
lifeNet.OnClientEvent:Fire("cityJob",nil,"ЗАКАЗ ОТМЕНЕН")task.wait(.04)
G.pedestrians=0 step(24)
lifeNet.OnClientEvent:Fire("cityJob",{kind="taxi",id=7106,phase="ride",pick=pick.id,drop=other.id,fare=1200})task.wait(.04)
assert(L.job and not L.jobTicket and L.nav==L.jobNav,"no-actor fallback blocked route")
lifeNet.OnClientEvent:Fire("cityJob",nil,"ПОЕЗДКА ЗАВЕРШЕНА",1200)task.wait(.04)
assert(not L.job and not L.jobTicket and not L.jobExit,"no-actor fallback spawned a passenger")
assert(countVisible()==0 and writes==0,"cosmetics modified wallet or crowd budget")
econ.add=orig G.quality,G.pedestrians,G.automatic,flow.enabled=oldQ,oldP,oldA,oldEnabled
_G.DUMP=table.concat(pics,"\n")
report("taxipolish","eight real exit paths, same pooled model, consecutive one retained, no forced wait, low/ultra budget, zero crowd, cancel, replacement, garage, no-actor, no wallet transactions, 3 arrival layouts")
end)
guard("leakpool64",function()
local Peds=module("Peds")local oldQ,oldA,oldP,oldEnabled=G.quality,G.automatic,G.pedestrians,flow.enabled
G.automatic=false G.pedestrians=1 flow.enabled=true flow.protect=flow.time+500 v.speed=0
assert(flow.parkingIndexCheck,"actual active parking tracker unavailable")
local function sceneryPool()
local seen,nActive,nPool,nPark={},0,0,0
local function add(m,where)
assert(m and m:IsA("Model")and m.PrimaryPart and not seen[m],"duplicate/destroyed traffic owner "..where)
seen[m]=where
end
for _,a in ipairs(flow.cars)do if a.obj then add(a.obj,"active")assert(a.obj.Parent==vehicles,"active street car not in scene")nActive+=1 end end
for _,list in pairs(flow.pool)do for _,m in ipairs(list)do add(m,"spare")assert(not m.Parent or m.Parent==vehicles,"traffic pool wrong parent")nPool+=1 end end
for _,m in ipairs(vehicles:GetChildren())do if m:IsA("Model")and m:GetAttribute("TrafficStyle")~=nil and not seen[m]then add(m,"parked")nPark+=1 end end
local _,_,expected=flow:parkingIndexCheck(v,G.quality)assert(nPark==expected,"unowned/duplicate parked body "..nPark.." expected "..expected)
if flow._epochState then local generated,limit,_,fixed=flow._epochState()if fixed then
local actualParked,ids=flow._epochParking(true)assert(actualParked==nPark,"actual parking registry count disagrees")
for model in pairs(ids)do assert(seen[model]=="parked"and model.Parent==vehicles,"actual parking registry identity not exclusively owned")end
local total=nActive+nPool+nPark assert(generated>=total and generated-total<=1 and total<=limit and generated<=limit,string.format("ordinary epoch pool accounting generated=%d active=%d spare=%d parked=%d limit=%d",generated,nActive,nPool,nPark,limit))
end end
return seen,nActive,nPool,nPark
end
local function crowdCount()
local active,spare=0,0
for _,m in ipairs(ny:GetChildren())do if m:IsA("Model")and m:GetAttribute("Pedestrian")and m.PrimaryPart then
if m:GetPivot().Position.Y< -100 then spare+=1 else active+=1 end
end end
assert(spare<=10,"pedestrian spare pool exceeded actual cap")
return active,spare
end
local function heap(label)
for p in pairs(prompts)do if not p.Parent then prompts[p]=nil end end
local ok,h=pcall(gcinfo)local ok2,m=pcall(function()return REAL:GetService("Stats"):GetTotalMemoryUsageMb()end)
report("LEAKPOOL64 heap",label,"Lua KiB",ok and h or "n/a","engine total MB",ok2 and m or "n/a")
end
local function at(p)place({x=R.origin+p[1],y=0,z=p[2],yaw=0})v.speed=0 frames(30,1/30,5)end
local function fill()local t=os.clock()repeat frames(12,1/30,4)task.wait(.15)local _,a,b,c=sceneryPool()if a+b+c>=10 then return end until os.clock()-t>8 error("real traffic pool failed to warm")end
local oldActor=Peds.actor local created={}local otherActors=0
Peds.actor=function(parent,...)local m=oldActor(parent,...)if m then if parent==ny then created[#created+1]=m else otherActors+=1 end end return m end
local spots={{-640,1300},{810,1912},{2908,900},{-1380,2600}}
local checks=0 local ok,err=xpcall(function()
G.quality=1 flow.quality=1 at(spots[1])fill()heap("warm")
for cycle=1,4 do
for _,q in ipairs({4,1})do
local before=sceneryPool()local nOld=0 for _ in pairs(before)do nOld+=1 end
G.quality=q flow.quality=q frames(2,1/30,1)
for m in pairs(before)do assert(not m.Parent and#m:GetDescendants()==0,"quality reset retained old actual traffic root")checks+=1 end
at(spots[(cycle-1)%#spots+1])fill()
at(spots[cycle%#spots+1])frames(45,1/30,5)
local _,a,b,c=sceneryPool()local p,s=crowdCount()local cap=({5,11,21,32})[q]
assert(p<=cap,"settled crowd exceeded actual tier cap")
for _,m in ipairs(created)do assert(m.Parent==ny or(not m.Parent and#m:GetDescendants()==0),"unparented live R15 clone escaped crowd pool")end
created={}
report("LEAKPOOL64 phase",cycle,"q",q,"destroyed old traffic",nOld,"active",a,"spare",b,"parked",c,"peds live/spares",p,s)
if flow._epochState then local generated,limit=flow._epochState()report("TRAFFICEPOCH64 pool phase",cycle,q,"generated",generated,"stock",a+b+c,"parked",c,"limit",limit)end
G.pedestrians=0 frames(30,1/30,5)local p0,s0=crowdCount()assert(p0==0 and s0<=10,"zero crowd retained visible actors")
G.pedestrians=1 frames(30,1/30,5)local p1,s1=crowdCount()assert(p1<=cap and s1<=10,"crowd restore exceeded actual cap")
end
heap(cycle)
end
assert(checks>=70,"multiple real traffic rebuilds were not exercised")
report("LEAKPOOL64 PASS","8 real quality resets + far teleports",checks,"destroyed old traffic models, exact active/spare/parked ownership, real R15 spare and zero caps")
end,function(e)return debug.traceback(tostring(e),2)end)
Peds.actor=oldActor G.quality=oldQ flow.quality=oldQ G.automatic=oldA G.pedestrians=oldP flow.enabled=oldEnabled assert(ok,err)
end)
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
